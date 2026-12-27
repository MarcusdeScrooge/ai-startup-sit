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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BppdQ}05op_YBGU4OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxC3<N{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR{tckj`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aW+qlWjw9jn9kRQ?d5?02*!XCBOIq|pVvbVHsnCV4m~*V;)jwC54@OOhY|%Zd?@L#!wGd;uPe6Lo)o(_(^~UX;?kiZv2h?T<2vY1s2U*Pq4YxpFDP)}1r8-3N|OaIc$j?Pp)^AYhtdtxgy4k(FD`gdLutyPH0e;vp|nHEhSCKuLZCdBdgf}4x@WB8Yc7VkEepADgulg{1A5EFG3(-UA^4P?5-`BS<6@$BBR6&`?DZjMLIKTx(EszxWBvsAVPqvK7f=<kA)v?&!HColkOMb(g(Bs)&|6hDxGH0dtEi?GSDikFI9xc6mp6Ip(`6;pSCePe!nvve014CcO1&>j?+t8LLe{10by*rAPLddY3|lWl7KW|8?z9+NYta=hXDUMtoinham)`&XlF}P~wpvPS{>n0-Vd3=Byg@I%oycW7`9{9%hG^V4g)~VXg(aFKa@?Lo<4lw<95XnPBl&6yS*i`eWvIf0bSU!5S=S3gDNdA)mC~K@#jtBL#r9v-W>Cn3VXYs<2!y$ogKDVO>~(3*a9|t_rnz>$eFe9c2?~9lm%XMm=UsQz_Tm{hL0_NRuz#`+QhJB$y3FeyZ4^In0(poCD)|lvWl6Pd*_<A{0p96&iPrH#ym#Q&!HyfBdfJm@CLF}Yt()LFtyU}pGUHk4V@qeYl7%duZJKGVSH1SWzN)oCmCjgZ`nyhR&x$2f303gK7Ky7BdRmDxP#3Ay2+?XWMjq;jvKnQGvx7q2cjB_M;&GHt#{iEJlbe$Y5h7#bG7%^2nBjxp*Zsylw}mpfc`$wc2hvGC5}z)_k-<f{kRD2{iyk+#F&jURS&^TLv^eprDh%&5kq}XvJ{7IQWPqGE0D8nuf~qcJM+PWmm1$znfPd2YPUm~^V}`I(KDE(!@J<g^Y#nkfq{Oj{;w7U%iE*>ZklDuu_8#_+v5Uyyoxb8EW3{DLgvdt@{AeHMZRUc(aB<{64v^nz>pl)pCSs1>w~_U0)juqV%OLR72$0U9SaU8T%1DH$DsRP%<fCOAAam>JGEn%H06)H&BNQ$qqH9?v41J7<x|sE>Tok((a`4P!c2g(8r$&78zdAt*dpE*NkPcq8ciOyq&dl>MikC(T1u7^e2QidU*h2?&uo}Z`>d4Biy*O7N$oP?PCNe|-_*6X1G%f-F#>Y}a_(xu?k*jHEET(Go#lexU-Be5_!;!&8?<2`V4n&fDJR_Hd0Tkz8f6x0c8L}J25Qpla3i-K1c?$Hgn8Yj;;RG2pm`+lln3ZxZ1?H6JRoN_@3%}ON_8FY#Q&q4<W}yKeNXFZ$>!8>@PBhQdX(G)Wfppwvf}s>a*(he(DD&W8C_g8Z$4CD>=;C!ypGl75^m$%uTJuT{tk?=;cIZ7JyR8F(2|kM_St%?OGh`7;YF)5J8(&t7G!o6uQxoNUqjJl*J?A?ey`e#(m<7cKwoqt@vbAiCFiT@}LgFG5&cSqQ%#I~3?v*sEI^lERgCqrWLOCxh@#Eu<I0u<X5d`!Q$k0F!RtVt*59SLPfZ&1&bb>ZyrtJm^TSoKy2DpZ2?6OY4_k}*rS6<0S91{>TC~2^P3k)>s#R<|F`^X%DKF!o5)xifBOj8CIr5H*ws4$&S`rw4p<iV)(3;-z<g;PXA<la9DamFv~q<$jIy2p(ebsW%d#!Sq*#tAN|jb}i|fbR=2qZE-9W2CTP!J>mK=yM%Op#Z~AC`=qsotgj$Q89{K2WBNAmw0ZKMTBo3o@c5kiXs3E>7dUuKT;_0Tm*oS>BFHZNGPWDeJuC~@&;JQiiJ0VCiwiYp!k0Z-*Fs8p88CCO8m$GDW5p03~J7e10dvN+e~=Xuo&BFVeDQ@*B7x@(kz?Lx6eE!-&b<Z`QZ0`;@nm(6(<2l&zv6am3$uV;WGp$5iq3lg<uF)Cj5gMb(_#bK%>T9LQ*6eQ1=+SXF?1+_#RW^DBeS}l3GjFkfRZ<mT{}tI%@^QHAp1U<YW~ev#!JW>_H>FlO)p1(deZ}^xw!qQ~)9qW5Wm;z}he>0i-3vs2HGLtUMa0#A?fW_*CcGPMsJ6Y#0KF7*sV&veCwIjmhKO3vmgKM(#(><2oD{fw%}L1hjRGIJ@c$)cGadSj|S6=?U)9aWSFs(3%&3(PXCg`W9v*zbUS{UX!eIcBQtC7}H;`kOM*ePfoO^_rATII0`-5pJYr;xV`wJuS-*mUF&_~7V`WF#w>PWyNjXE17>W;&ewImVzvII_AiSq6F!QR=E_BMXfT&*FPDum7^WKyw!s;UVu~+!^FFPMn!5GQaByK4iy`4&aOQyyEY?7CWvo5GGNoLkP|Dz{b%Y1#CPRHta$$oL%<h}9jW2tv#<*I&FH38^`R;mQd+mGGs_VU2Us+=&)D5K{CU{Z7i|@V<6fOPK)?BI1wQ4jRACB|X_i3Vvx;tm|;hF+EI8JiFp@tbsI7~mo4igSF<S-$4@c<10j$WwraO~zyEfLL(0003X03%@-C>|I~C36XJ);^R*4H5}XqCu$SSV$sc5HkY;00IC21ONyCs|M6@qMDG9=tf~dGwd{NSt-nU_BBQ{uq=G9G>ZI0;$y*E{kGG#$)6h3iwwnqP*&cwh-;bQx~rYhy?t*%eRMo;{kvuW0C18@kzWN({>y?HJjf9vce|jjD_Uoek$%O$F0vh<FZN`)2pSMuc5Hzc6>f}evKuk_kldEBbKtIx4%S^rfrtcK9^|!_2D&PusH^R1{$E_=N5tb~kEsVjx!Vf%K#7x_QWH^xQ440)z}F-|Iv2|AJidF1)(3WQ6iuz6ApxP>kEtpow`5-jGd0l^bho~mjZU6-VH%_HfUKQS%rg|gyBv%za7-@*ULKBzBznfG#9`j_r;<NfT^fQlgX-&An%K5}aq-Or$wP<(Y*{d6wJ+W3U^yV`L4E=j%4)=|JI~Ch&Q?3T7KV%gjz-81tdikzMS)xvK3N|s;2kWz7Ae&R<Pse=Iw4m$t1}G0%+Ob2WJy$m*V|c)x3(D;UTrehpmE|c#dhI}O~x3oygTB}xU6<(bX}oa>x6B<K^Jiz!~xNKHh4g8>~V(m#4ea440IRAJ)b&4kQ<!xy5`qLcurF?xlvt9xJU52lm%7wHK!-oGEBG0(5!c|j-Vl;0)NAyyfp&2VK(Lw6tzJQoAG*d%S1*hI`w@gy2jL5Eo*Y)FjG-JaWlfn<zrX@-A`K78&p$TBDdrmY|w%L$7X;Bc~xqi8hgcNkL*fMlWh&0%i@!Cv_O5_$i4qS-r;};A2muG3)tG{=T%s>dq)<CoYokZRj#!MCq0!O-$C9VagEl=dQ`bbg2D>ZK^fUxY1+*3L~_foA{jM}pAdS$m*gZm&;BGp+!es5OJQIOoCR3pC?QbgSx?9PVK&gEG=psKJcR?(O{Osl$KY%Z6(pFfZoOx;9~q!8K@$pT*aBb*F=<J${abe~ojWeTto1*-c83b&`}F~);2`KkH=aJuU9`#~O_h{`SHcr2kp^U=uJZXyn_xeamuSZz6B5JhNRA$&My0*lM!@o7S&S5E#EAx)GuP0&L@m8V1znRwi;<&p%));chbJ+A1rLV09q%b(g=qK<Vj`bK64d)WLK43G4Wg}a&vkRUhLAkgq^4OR>>SkvTdO9bUD~!&&l#p)LyB}DlDXV}Zd@hcXIXF_B$QH9g#Agm?pc`*jG2*Go5Q=`3%Ylou&DJ1c`{vy!+jwrTUwS16%|cj7D~bWiu`(A$!6C;9+dIHP~)O~=2W?@o&D56+2JO?!n9Wisk|8T{&{rLT!bf^T$eleXn<IDxGTPHjMA4kl<vfd-*_oXD9*=7y^?0ve_5#LvBfg2OTCP#0T`j1_=*?bhlrLeC+KP|D`W3C;|{ygms)8AI!pdQav-qQA<!9cHcP|?w^v5zqV`{`90qD6?(&<WwZ_B^ip<|cnmiF5!E=@v;D1|NGEEhMjty_^1&ft)qWXENvDieCEPxl_)Fj7ao*mC^245d9%2<Z2X!;0`K1XmZog(J&;NEBA7v(xiL>SHmZkKhP?f}p^0hC=~tH86i`F|4by}Hl9@ejtKQT?~UnTA$BdV3+-zVds2g%HlxSk6*b3}-$>QKQ+efN#O&G9xBv&tmlTya~4^33a1cG+jV)|C{(*nVbd1h)j#l*SwUL4~?3km<6seGBUd7$)wIT;777?<R%F+_hfEtqmZGMm~+!$M%fwVRT1(~;k6!L-x0tk^%U@oj&|05gyhmyT`pBY^A$24{-PvuxsMdG8yhCZiCs#wp8?d*$w2Xgm6Yh`EF87^N-l>uVN_R?L&w~VYP^=}<!Vc^w9(ZXG~r$C^(V5zDx_uCRW22)n(<(Ep5>yw@`Z3X9!!;)807}z0`l}x1~b^+9VaSx^+vXi7gQjY<PBX1DtE9O0&xK&2h#i~`8NObT4Yn2jllM)3cJLTLO?ZUHUe%GwL_fQUx+xlBMR3(hGi}qn&_T1^{X9C1>6J|1-Bh@-34plXENMIL#dAq__}C!#)1}5cLzO$ed$Skf&L&O^Lmw<<4#>6OCf{}cA!ah(Mbfl)r`J|_XV}ur<tE3ZYB{Nv1%w`2AvS1jZroeWp-;iXvi}{k_9QP^^J(C_^4$2X(AwVUKhw)a`e!uo{XjN%`(XvDqLfb%vx0TM3MggT-D%3X(+GqM5V}4eZF6M*LE%uk=V$;0rR)Jrgqs8eDu}Ikj)*Ta_ok8u<i$Wa!e{#P1jAqnKV|EdZ%#&bgq=GO;Ea4Vw)dkx=PJLOmLT#I4K9t^cuHWqX3UjLJG)1q~^)U`;PrmPCwS;sXWM}R7Ks=mvaX=C)l>3-OA+0-y2K&1OB^bt)F{u5%^ukp);&CPK5Hxj=CkIRZNln0YNIhL1S3FBCAsJbV$-?Zt>9mHm7A*a~_A(DH#CeE~&HUu_|z91ASv|dP{{m)}0h^#SoSAO>OD!xD8tJWod*6-6LYG-&I&kmChMT<2e>(zC<;>z~;Iy))p2T@fD3!xzy8N!z>Rv7*xNPa1#(1wY@IGD?tYk3V@KotXbMh;*Nr%2C9LsQt?Df(3R`h7viwOvZhHvl;(<o|1b8dK(ds`G?aAiFo;4xzmIZ(`*3<OVroPB0BO&>&*zp0-=cU#06jK{eid0j6NEv<6kzvFsKmdC$WQX6UB#QV2g70dm%!yyvKSgo7WoCv9X4^wyM+LU5n{B#ErK)645625!(EI=iGHwr+}{?rY0_6)7lwf$6f9e(yaCGi(sXh(s&NDRTalF%h-foLX=WH{z9W7LRbLoIA|Nwh2u;%`JP0b+^B<Dz1(-p{UqU&9&5>8jlwp71iM&4G=nT8N_Uo}e839}Hz~6W=hxF}!vSU-ViPoqW?29nG>R2ajTKwR>LgBqzq*qO-jihv0w!oflPwn%Nlxs8~qm6+h7-*LSq_bWK?sAY2-40%U=MAAh(3}h3y~j1d^!HC6bJ<SrT!MewOn?CqwnvaQbp$HKZzS59&spTbQ#>MzSBW<rT`#3Ty9i9gLja9jW;h4d@hYURV<D}r1V%tlq{jd5noQPa#$+n@fE%pMu8q=60CLz_2+y!f9c;-h2v_n)N12r)bRl1@@C~;jA9`U#n=0e=QDwylGdcsjf0fR*&<J48ww|sc=tECmj4cUwHf5#toKZi>=)cj4U<ab!JwM8kkv`aj*0{eu7zTvMN;TI#kFhXsIKIB$v5G)T=sN1+ElU2gn1&8R8ZfF`9T!?4a2UgYAy}t%5zs402%tk4wT~Y7TQ)1uY)iffzr(e!^dJl_R<&uhPAiE^dH57EWYq3qF@T(>0L2mk5yu?%bJ`2=#7_zYm^=viBF68@VJrh<1+Pp!zQC$P@G5l6c^6t6`UQ)HFW+DN!zd-$z21d2wqni71Kep)?#+r9l-v#?tzerC)<zt?9P-_R1^8n*c%=lYu9`khpPWnvtQ+@1N@)gdM@1c8`og&e`*ESL{B#ZN*ltDffU^q~L&PhN3a9mAIPaH;95pAIN)rGyWRKc#J-l>=Q-~kHGF%v&RCTU?ug(R1w9e-fbCettiL&Vfr*u2l79#O1E;8M5M^{Z;6o_rVuG(t~i0fi2RUPeIdaAK=DIA^`r+7&T6P{Ypu{4MhCQY4Ou(lIGX<~enJQVBEm}k+r;^{`L%S}HGO6HCxM}-qsAN9}n?bDFR*+)c~oyqSKH2H4;s2oi|K%I5Zat`a@f^eiW0SwTzw;qM85AYq#U4Yp8=+q}H4-?H3DS`IoD$lityTF(NOoD_rY<!avdc~B80TO?SqrjE%#X_|}Gc2_e^A10EUBlwA5LBEOdl$l<MDGT8DyUNQuey3a78`hJ-ap-WfQDIgxj(M>1qDH<$S|tY_E$uoVcH?4kd5kBSb}rJ!Ti}%!ro)cvbCA{>Q?B~R_9eRzu7nOOQbj{w?);lU$!zH)b;n&*h9RZFN23!1i&`^*2wB^732_<12LgvgQaSbHjS(t7Y9H%UE3VFDJ3Z7iSTjzfhYcx-|s>tIJBT3jADofHp~RD6Lme2ae`;BxUvBNVeS{TaBu$@TJN;!v)vB+q>PG}9FWxJvbwKyY;e{)r)8K}C|Rtp=r$rA3hHrGu}=7_pLQld7XW34#@Y*%@aLipn3@cCD|GsGS-vgIWKo=0vk2`m0Qy7-9DXd6Qp41z`6ewz;5#}OeVJgMVkgzEVWN2N28_k;0!kW(OZq^C>kZ2I!*s{&w(d9-_7>k6Uo96SO87yZJp4|0Z<RV`%lR>i08PON;s$X+&hU76j((Hps6)Q4MgFeA<JSOc@SdFT#@CfRZc!dyJ2hXOS;cP$|4>7xFsQ|zP@Llmtu6{Iw?iTd>}m@dp4ov%L?d`@@bqbK;6U`AZBgLF5rYYNWnlr#yV72-ZkOQqapOttKo7Z^uBniV=3?Pch!NESZyL!%p2$Haer=(@3*$*0=Ka9>AqowQf;??>Gzo!?k%V6(<&w0wTUY_2(wRdWLgf^mC+oi%1D{w8NoH!q(BWFD0$5EZ5OS{z{I_npHXhY|=VavyZIdNc6hZ;0zgg=z2O_3C+9w%epX6*%<VX$ZlX0qL^!uvqo-;1sb`ZuS#UUccmVB64ykfQhySz#)+qkbQnl&Jd4R``wfkW%g3=A=OdU(K&ZxCqVGzX^K9ZNw8`P@ywOVlu>=zIyvWtNmj%+qD3_}69s%Oi9Ar5yX-XhfT&-%@OLK?Y}Bf64M^usTXep+EbSyzPyWdHJ#H7N(1TbK^A7yw1^XxmnKcgy*iNJb75ly67xn)lYp50Uanq*AJx?c4=*wW}wN!HB(00P??T$hgBowk0JnC#vWe3Sz9<G5ie4cM3pe^1`GSCF>@|57d~0r*`ZLjhWllhYsSAwG`4rS2kP1L-?OY*-GO@tdWc17ST7Bh&ve2os~dwHoDN7whK`O)WhEX3^q<OYDHh^{FmzHOcGzXSWo(u<%4R#f+RIuIYWemr%YCvLQxVv&Rv1{Bt{_ciz)(z`cn-@!bm?}8R~z%Gx}npZ?h_WpG|JAf#7Qo3d&4ohct3M9`&m)!3YX%Wj<6E7iR@p+MO;lNAcc<pd0eTuyr^SyRQw{Of6K`hG|3+c`dny6GX{#rhGpT>hKOYKZ$<u7W|)b*-cEn8kk-BKQaEQ?-54q+?}-`3M9FK`q;Qr4sS3)#ZNJ^O4Z+5ebe;Z|Kb6XpG3ZSfS-qBADp_a;aLO;+YYe2_8x@NzN+fGH+IhM8hv!4RU7tzZamwtt?Y_AkSE`FkOeC$g3L?b%!gw8_eIEVbhIu){(GOm}tb$MlAR)xIdJ2J<lC8Zy%i}&0H^W&;r-DUKk_-~R;{9uOzQnoQ11-(D)SJTptr{@1Y4EIvN8(Edl)O{rXR?_W>&5Z6Bb~{iUwi<aV5N;!DVvc=V9J@1!>W@u&1-^5f9J~52cRVN*o4?@W-UqBdR|0haxs^7e8TWZ%(iv>z68*$Xwy;lqFME0Y~+uXzCKpi!Mgt;G$Q%3GJKw4uUxKfkytd-EBX*Li0o)93DBE{2_*@tAC;{t@--<S>+|s&r&Oa6jD7L;E*v)~0%>w8I@qdSVHfHBQjocoSbGH~x_K9cX`oLm_|1@`4nt5|A*PyR3H7)#8@M!`wujQY-N)FU)#+n|?u_{<Uo@7!%HNHS?J26su>gm!gOdQd9>6gj{dHZ({G9ab+qhjJMXuQA5b%#A0<9&GPghccHU$!uX$b{wxo&x+o>MJvxEPVX^%-u)IcdWQwGLeQNdcM!>*wEd&Zw`24O+r_1k=_1)|+VSb)h}X1?fZvX1+(!d!~0aK5^~NenG2}&*Z>vrtk6Vs#jKWKq+)fYo5b}L2<yZeze7v%ZHSi@iwk>lb311-TBkd%|6_3ZnyAmXYjIEyf;0?zN(BAJe+$*p?1v630~{&tpwufLfTesuTHscr{;XmtkJ7<#;M3RX$H)cV%Z<{PqPI9X5^EhM*ZyehjD=u50+#OXW%$_LB9+liG;rU?{*(2Gsi*lCg!@uE;VBzHGxD<;_wtSfNu;<YA>nO)0nrBj-{vqATh)0S}uD(0oFrOFk|7U-K=<Dl$ESP-;m*r!GV1%9O!RciTTo)J2VCEHxfx6ZkRl4b=eNR55+Ge4TuVjx!@dfyiKAp^BpK!d_2@|bJELr{#dVXj3*V_ZMn)`JPCQ=tuiY@Yh9XPB<60@s#n-=i2kB=dDI8vpG`N$rC8q)RXrK?U6O?8(yUQEqwr)EZFom2gZxpF+&_NJ=gMqAlrr7)!`y<JV3|`+G2RgHBSnBa(1^l!vN<Rb7vbowb0B@S_z8Spv78SI#E@rHG~l9>)vgO=`06;QxfNR{yrIm~4(m`&Va_gxsv@=EwsaWOG8$$aBKm=N__|xBrKo8L2(Y~-b_T3aYgCq08^z0R^gmcicq5J8ZYBolKj_Yl{~<0^t4XK9U*mTRF^ZW6Wq=4uaT)$*vSLkT{3cEvnY_=2h-w7GBL4lQO>u(IhY&;-eptetikj1JKe1WGvfbD&GsRV=D)I)1N80?NBiphKe!jCEkh&saB$Zi|<oWDM3eeCPR&FWH2iQoS93^i8i@VRs4i+n?K~UH!ELUQ*y-;^n=Ddjl3`8h53!SpD4R~r!8E@;k!<mP<DiOHa(){Gd)=*`*Rl2D<tD2LSj+GT+(7|0+8ay0lhyq{F#EvI&r+xi6uN3!nmtbA3lL^gdTm~oXF}N=Q2~iVn2YgQ<ck27(3Bxhp4S;SE<gMpaF6ZTminKG}S0#b2mX5ywa5wy`zstT^*km>^B5@>rp6`P+cFzWtT&=mZ9OBo_EZ7eS{?IQ1GR~Riy3)ydw@}FoQUsBK#-31#!m)?F+{WB)KQM>JT?xbL-Zo}DiE0I;%lGg)edxlWK;Z3bcw^{2P|(0s02pl2I1cxb)(z`o&2%6{Pdz+>=U&JKfKvtm0uwD49-+XIZl)$gf@$g4I39Pa4z}6jHnqGluGTKS61;dw=Bp1zyMDr|J(7^cS&C!#2_utd6YR*>Cn7@9f3JvwjZ+gb0#N~GBTbjQtS4hR88d{^BBE?`WrDHTh6%C&S&SS{m?qw`aE+i?SUUpvd9IvNsnIK!mEjz>OeU_w#dkc|KEoj5BosSTC4@{SR|t=8c04CEtQE6WwO*aFT?%Zr;KDGB*A}T2PkPl#o$fhg_DLI7jmB6-kl|J$?B~98TBqcgx=Nh0Sb~sXYERJ~xX=W!1C~UMYpbG$4hO(?RErgr3sI)!-4vB0W~B+7CG|vLhbXvKt^nEnm<{$quMw`WhHReS@fBcg(I(Y?XFe|0r=&UZ*>;~JLqL<{X}X+E5*r+_ifFB2ck#81$*|O%rd2|Spe>&*n}7yxb@b?v?{Qah2z5wJgF_<LMK)A<`-UWD^$xt=I=nzullw*<3;G81Z1oMOSii{mNK~746&&)5yec||u3mkyn6Xfv;tSvkhcGqF$+)1sUwoPN{5BLs`@P!Xh<@W3nj-<L3d_v@o>1dZT8<9zH~S()YD~2GwuBL(J(y+=p76COKd+C=C8OFO0VXNcYw4|)Y9w-%J~@5-G|jfgA7whs(dln#b5c0}mxZ%ux)-HnYh3)WilLE!#%>~HuzBP|Jygx1{DaO+-zi5=n}uySOI$jDrwR|->Mgq<VWX<=VzvvrP<PIQwyIgRUk7^1HwMbHUsSnsIAEMLE&KyygsoWG##UZZwa<!Mx|KnM9{QTWr8BYw6OzDDie8ph23a*m9`Q4^h=v^N`5k<0Sd~rY)gXOi)R)r&$JTjK;23T`Hy-BjtAqOupq!qL0TbOvs(T~8(n56`OmuV7jzf@!FRYdz3Nql_m!JG=cfHgG*BGEYpsC`$-J)dAv2;USF&hClEz=S+{MCP{hvrRGW%h84#Aj&8yi8vS%H-YAq;rsj^SK?P7mGC0TrHN#^II_&1TN|1he3@Qc?mMKw?()zRK8M#8S)9PuY)mws<x(hL2&}3O|Ti-R<(nFN6b=YPbK4VwZwxJFE*V78DCR1-Ho~nh1Oi@2Cz3}gV6!D*v4}(=_`78;WHq~p24%&cKJ4T6Q&RVGwV3Rjn6!b%f>VIdiW!OJsn$}BU0<=+p$t_6{$wHv|5XFpbAfvQ((d+^NPO59w)7?_9969Vkl_|j_$(Hl&&it*!0b87kTo}2A?9ZtPTp20oqaWq^)J{deTl9R)u$_p4EG^@D-#8FBf?Qkc`R8Eq<4PD1(N_xrkp4Jp{}bXUDufeceS63mr-XpPr)%!9YCSNVaM6Kz&_V`%ch~{eTFN_XR=|8H!*9XeS^72=Typ;lN=3W8DJ2dyGVG#^2ppBo}_vBlA0FL=YrRl7lpTIV0%NIUoQDMSSe1*S@xOy>^@mr1h7#yTnzr*AxGnMo?LWE=pg9_ISmZ3Wq&q9rsaDK~L*Q!Xjig;X~`tvdRw0l*(=yJ_8?P85+KCZKtwS6RX9ql88S9Q^!|M=AU7y*|~0e9WCqSuMwLav^D7ySjM2R3!Qm<BXH-vo;D7wf_hN$fW!#z4M@KBhDS#c9>RVF2&ZT7!kSt^?e;R|50wPgIn2UX)=K|CAjYE{$SW`UbF_d|16meV1r~TXWqVMPX4REUT5AjZzF5&ron^mPBXFJ7#|zm#+@hM4x(bB-tja6KY8F&XRa(Ug*90o3xd!xn2-aJ!V0W>aQbiZaw=83hsj3rR=fkE06FUvoP0SXo!|GN2LiC+;1A^j-Az7l$H?$!jwV`S5f@E@>kugF75N79WQNuj}u!h~vM;Md|Q_((J6l;R{_GCMopaldIklYtVWpLBQuSyiXZv2D_=VW<hoJ5G_yHc%Ee~EHW?e`rgzz0+jc0e_Li61*GWlhw4d4Fo4AK`KSoh?gn8KfLY`R7>v!`@0&A%JCv?GcCW(D7G46R|X97eZmv5O+b7{ASDwHQ8_i&#naoh(o*b+<AIZxz4Oo5&Xk!B34VObhUWx80ifJP&3!6HVx7En(s&xHhp_OVk#(;SPP3&2?O*|l5)d~qFq;^yJz6fix@-D79w#IKlEM2`XgpqIeY#8n{ZJ7X}9My?i%WBEtAqn<p0tOHRTAQnKMno8b1YiLNI3>k$bzUJ+r_^LqB1XCW&h;aIJd2u>o6gQ0%Yg38LNLVCi{kEDgQC8>S2XB?*uLTT169j_H1>V{pgZpK^K{Eihyj7r?rCtk}_r-!k9G_!8E%tS7N#OAmW$GmfYy8p4L=u{^Qj;)UU^)1n)=4WDrf(J1R=S3GO=Qn1{Zv(iy?nZ}Kt5Q3OEmW^Tw13bWriP<yg$)~wWM=M!CmBOavj-;O`VBMZn($oG>@tS}M(FUcw2_q-6S8=7Tx$N&#5`;v&x04WcAb=XefL?<^5|Bxe&KFZgSIA6iq(g?o$-E27XfC23-q}4t9+;<9ws6=8yan{J7NR43wp`uGMS-akUP%{{>1g0th&EY>a4GO7H_|NhhKJ!XJNY$^gaiAr^?q@T0!`4u;Y1R~cX|!5CIDKFD9|%+1avQD@Xj(QMbu9$<0@PSna2xGQ3xwqi=jn0JCF{b(7DK6P%n#>8oGqTLVIZXDc>PgKYT{hk|RA8_wpyZMHC^{9rHACb#0HfMMx_oTh^6AH-Io@(<n3KimTB%A(f#pS`ttLvx6SiRS9uo-5#}>m+p`L^HNp7X<thwslqNs4ijIPcJ{~WQUCvnW~=CsgB{=nrCFv`Y4WlFFV(nB)9)kW+n^8K-yNU!TOQ;QN`?$)b1hReyvP^35Vkpmh6nm%^~=c@66)k6{AVEHf_9nSn;7ZL=S}6qN7g0&hR2?uYfk{VfQfFC9FGLC;%U__a)ji>EbIuf>beRU$smc<q$pz=(gdjSf_-C2E&lup2k++5svg&-)?v;H=Dw8X*7)o^1Rjw_8@Bmw@L!}C$syZ1hx!zzi(#XwGVkP{U-Nm`><C%A<al{LOi%DM1c=$?wwAx1n5|7H*H=u~d(6@m`N2c)O5Snk{d3hTK<kB;6g8kFSex?qdKn(I7md;HVtd<1LOFJKI9*LlTxyT%YJ9_V|7e6CwLHHw5g5l&)IGOJ%nBi7%l!t?@pIcpZouK`X16_+J~#S(HXn4#8cCvURlDN8O)7cEZJz#+lTjA8ut4f4%WnVoVZH<xmEE<Atdo3Chx85e;a(fufrTiqE?!+}?a^EGPOFlf9lyc3hW$iF0qUP{A4%YjwmLA(hyyUpVLd(^Cm`XId*QKO&}7IwOjR}h^=;eJY&DBt>F?E)6FRTZoN{GjQ}OTPAavjN?3N;xmR<XW0Aq~d8OA2!0p9`I0hwo>*5nmIRDV_1k$T_n<V8N{>)Fjpt<mSHrPK3X^!P}N6V+y_F?7fQu}QUL#S*FqkaP*{Vyj_U-sFAjs^^w)PSEo%OgkH8$J$dbQc@VE9unx@=9WO19ERgWpGKOEF#Hj|8T<6cMFMMd*rhwO^Umbn`%}|x9zpVSF%>tYBO%CT_Hws7*&CYZo(|Y$f^u3TxtHrB8Gqj{b}_6-=Afa`LDRwE27I5d*-t3Qf!yqQ7tIHf=>=n2c0KiB-TP5te=#sv!*r-kyoBdqBmhnhoLG@LM(Owk0RfRL@IV5IK&no|Z_Kb*HZ=$k*oo@oUe{i~u6dnMGR|Ny8vf0%zpzQ&p5pdq4%!~d^0<bn&SP;McPq=atD4-Zn^hgdtgZ5L5`i7#?X~OpW_8POCMkA;vCpDSgI2GLi?mClA_rzN+NDvl%v!jbZpBsRYS<z}l@fNju*~)&_<)KCMb@1TSU29K6Dv$$U<D~f11h+HNgeFPYQWm%TlSX4+r^gM$1w1QvG>f<YGf3k`83Xrdq4QInPvpon2_e6ad|U3Q_P1URP!K0plz1+hV+M*=(cn2fs)&!Idh`e1*skvIbD`zS&AD)_eJ)UWm%Tn^Km2rbPWYnrIxvB6?RKh9R`qE?@Xo`Hi2@Uad+Gcwa3XcD$5QLldqUm0hN;)%5&>=gmgTJbL3i?)kIC2%?^=ajIIR=L$;+O#7*n8Dk#h$+d=+u{H#<Kj*!qnj-vYGP9LweZ<*d{mWO+|b@X!T?l(xeVhPW;Dx1jkTAdrr=1du#zTa#}@Z%IkN%S-yUc!7DzTts;<U}!hw%&+3Wi$__20t)7PZQ;kq0uLI;fbDyV_rU=S@e(1d3Fd!Bi9FRqgm_X$zK;nhJoxZ#JJm~yhzqq{CebI`A8;`Nl<_dksKmJlh#^yy?(ovNPDdk;_C<On*O^fqhKh}?pH9yeg*%<a3>V?ru;$Ktg_ghkY57JGW?cyrPbMS)OM??`K3H=qNq*#3SVEZMaB26kLkWdGLavVPfmAe0^7HISWI0^ePl_klWSG{7N}QQax|G1oiHYqLGY6E$050zO{A$iWZ*&<oJ+~wF_&XLt%f!1qHOn?xSe=*QLJ_+7URuQuAB9Ueylb_=+Bt(pU>yReeU5LaDOP;<=BNO*Q}JuIJ#=UXAR4&YR8Qo*SGA|s!DO`N-nP`XE~0siwh18jtcbD+R@SBF?X1~e|X%K9Q62z&e}!LFB6&nn5JqvIp#*xkwe^p!>gA=o)Fmmal~dbbZbuyigNZwjFIdpCz30!lm2iz)Q~-w)LTWGwVy4Cmn(6DzdfKiOUg`QM^+{=dL#U%BTDZ!n6HQ5;K+6KMFxl4j7mp~!|{F3%hysdHd$1wa!lAF+-G;Gly{ra%SVGE{9_a|q!IpWs_Hp~xbr!LphQx|6!f$QuNMpqYe=EPMhJ`oDG*qZi7qL$V1g#vNM13<XQ*N>+yQoRcF~jtdyV#TDFp>DNWN{3S$wUVuXn9WGi<vo$Evw8BEDu7b4;_Fa$S-<bDO=c)4Fb>=>>n+b=}3dQ520(6h+7VVV?cQr=z(s88+{4s?K@HFvK~CbJ8m%+b|QanX92AhSf|BRBLmOoea&Wfoh2Zrkl(mZ$9^&?!F-<N6@dbR($`lXVt6qRTKM^h2P?|Cu3jL>{2#YvfHX*7R55<N@ZqJOuLRKyQo}&ux1%2E7wqEHH%7FG%NGWs#uvLBqCF&ZSoTpX&v`xF00Q=>dP)EYt4SEllzA$P{?O_$VY)bDwkf*9P&9RV_q$`>qY9%5YQ*W9tur4<e>AZi3I68QPrBNoo&XHuaLj-)5VF@=!RnPj*gB=E(LI6MT##$#R4a&KtaWc6(dO8Mc*zLWV5a~(=5xg$J}-03|m=`T<F)mIpY}Pyz$OmLNB?K0LV~w&Pf#sKVZb!@$~sG0U-GSl3xtf!!Suxm!6#rb<$=Abl2<=O{8Svw_-^unmwjnqx-pHc{z$cXA=)d8-A*0U!52*-~a>_78pbxW#JuQfB*%G2R;i$sm_$MHB{>rd!byFP0-6S5!heWG;!ePOw3C}3&TI<im}I*2{MS>Qmfmus%W>n`=3R=U;+&;(6a7$+EShJ?nNMJRgknMcd{&;Gs^^Llj~1O-MGg+*{T+^xSl;04dPWW2FzlidrukkG&zn)$gb8S$RM*|umK4oL?|N2=zr;`#jkdvK@A<L0u&j90D_9hKZt+=3AUuu8FNS49uO{_qB+)$vQZX>;cdev6f*VEyR7TjrD0pI$l|Pmnw$JOdAR%rj|?(;CphU4jzof<?jfPir!33TcitkohJ>61nn7Qy(jlFRz)-cC`qN&$s)rMD<A{i7uT=zdHpz*cT;z!bR-|C=k|ZTEleSJCa=Y`pZYVwP5mEHL>zCPt2bN_BAAnt;ucZkx>+v~Ma^j4kGyOf0+w^oM8n-7zzt+hla~N_^nJWS?tQ=-EWC5EH$Hl570*+p&#8k|r6xNU+C;+oS5F{cK3PmEJP_heu<b(^;2o435$S6reFoukR1`z}Z1^{3n3;+NLG5~{!EkC27dK}tB@JKgk(?F{fn^r+Dq@D^ow1CPmKs|Pr8cQm5#GPUPhfRg8?%F>6`+cH%?js|L-aMn3Ant&$pj1GENkjAl5olFj*iWV@yd9NX({;C)>pSVXb4b!K{$wTk_dOK8<g@b*o`s14pxtZ}gR!3ir<8HeO(h&7e)|z9g4jrv;3o#tw>(y(g0GmtgDvIx94+1(3#9pYSEf_l|Hf$m*7DC?l{xt`6O>f#>G0RqG+W7-W&WwQ1X_B*bb+PAssruTo19)1gva#!B(lo`N4*I5I`9A*aZe6R0OE16$}&w#17J0V+plqQNyq&M60~-8oLc%hReD{d;ndedugiN&MF-91v`eGAPTnw-mCqjr@8sV{_<#s%Ia|`r3DWR-Jnt6NYm2AFfev%~^;0j+Q=Ze>wF}*@r%jEr72F}*ZGM5yiY6qcMApy`k{s7JnI?QVq3B>?$arPb+HD#w!cG<tR|rxA;hpTOr~k(=t`!)4JxFh$Q*W19{A*<@&Cl3|?F5&s2h^0CsiEG22<@Ytd4%LN?K2b?6bcRn+@0`u`%g>-98Lwn$ZahXOTtF>eWR$~X7B*OgMfy~T-Mo!k|IiKHEf?9G?$?7gCzvCLk0r~J;6G=Ul)x0nB0b%Qh#s2J>K`&De;;d2CK-`f7#fcjgethe~Mbahmx7q3TP7TsQzlE`}DXn@{~o;b!{{wa`w2l-Hf+R&#hTsT>mi6NSV!OE10bGrXZ+k=4E;m=pa|zD4Ax06DpH0dEQ_tdwFrM`~8Lu&V+5=Bxn?_h+AD@;8N3LOnF?205!Oc$#X??Zl|y(nJ7Vad5dxv@;5!>+zo_vj=%jy)sRs>vi~;mdV+OE1hi)4n>y`<JX+I{Kco03SVX>aPdivwxU!~MTJsddvnp+s!0~|>@2gCuT!|ynXg#C(0Rmo^OVLvNiakZG-jQ`Nz<^n>5$i%Jj`F-z(}3U%`ggS-a$1$`;OE3ZF@E~45;awmJo6~={wd%ce;6h#<s7T0rCr@Tl0D+yo4C~vDZ&C94=3XKWA0D5An7BsFk~F+LijW|3v&!zZCEU0W6E0jrYokVVNj}81a-HVcgfIU9|Pg!>3~PpLZM3`r$x$3i-ykLN=Hv?6;1+Cln7aGg-YaZrIFK>8-|$6T!XV%uSAtm5QI>_V!e`s{L(aZXyB#7pDxf;@_ZA8lx1fcsB@X#lXON}Y8fqeVECdRQ7@4XeAhBKWm9-r=F;LkYn*e_`$#V4GR@0_BsXtDYa@nhhP1GsqF~f_*pkRsF&sP_f;H;Te%MfdJTBq=>GQxi?g|wzy<o{1FLx$S%WmfpNXuy7G9gQn#sI_<v8^0fUE){-MYP<^<RwvXeFDXui4v2;Na1KKcF$Ebo&uK>p3>i1%fYS2PMRASm_f;I6N*|{adb%^;m)=Xd)WG{WLheMp%_1%^RS~y^zd2o6W(~ww~)sY-N&_uP``{P!ikj}PguZOUY@4zxk>E`?-iG4@o-DjZ6BFVU9Yl8z=ZdKFZd9QiE2=#UiFPbVwNi%apQ__c~0GHQDq&82qBk4fI15P!(_u~hrvU~1auay^#2K~PeKk!LGD5_RDB5ndKu&l#I<^JIa%|-8K#9j=nH95V7-C#Ftu>t_#`T+6vB2F!lrrV$p`K)WmSq*QwMt>2ptF6=<TF`uzB<20-&Uy{NbesH86$hfR{X{y{Ndd2L-wz-(4<X`H#H8NniH_nbuh>O;=-}x#O=bEafyfwX=oCF);IJ68xstW8zKtX!NEJe*FYI`RtU}(x220lJki%fjN(?B-vBU0~Mid3}9K3l7}miR6>>b5B~@}5=r9mP|}q|XfE^^WF5+D)<%|)dNqdik*K1juZD2a?=21(kEzO-h)6nZAjat?0&z5Sp@*N2MiowEIu`xqxor5#)h-Ujg)MBJ^v0y2dE_*HBho_3!#W#2$P_8=)W9|a6L$7X0qh*3(XjF=_a=byafl7WPVuK#tblXPiMm*2_Ar0f2~61coCBgpgd-5D3o?K=e)NSM?K4dcuw%AmuH9wQTr;LmhlbdEf`+-EU@$<u9v_MdF0)m0ug8agA9%<X0s`Nbw9w}+OJMSiy7LHK*C8^Kni?Nn?;yzvx`<rxg($O0eFUZ}rkDs!4gNfvqmhw-p<Jz}fy(T+{c=~5UuHz%GzhMWfrE69doDUGoUV+#Fo%ni)!q)^<yOF^h{X-X)EL0La95EV8JRhDj<yYf64y7qbb$aV<Q5x$yV(CG%2rwvbRYr%>-z#gb2_{Jn)p~xde?cfhKYUi3-8zT;*mFxV9s1dNU1rStgtB$0M&`!T1mxMhf0>*4l3cBdZ;94uo5OMJQjZ3@0^bE%*^xVHRow|Kc;8xBY+j9NyN|&+qY-Zf~~6eidI|%xTu1-*r45Yl2U=VI=qekJ1y~*t0<#%zhmW-3&I#(_s4B`YCr;KX#*;fkP<6`#+w*R)kD=Iv*gbaAf_KI1;~%R^1NgMzD4(n&)5X|P;+3UQa=uzsPtBya15Wn!caF?rOnv3%#Ds$eZ24_iWYmgO+unX<AvIUf>-ZInWdDkQvB)lSxF^dCfjH|G_2tIIQ(9Le?askP-}ji({7yLk;QJAWHV1vMrtF-<0oSvIjb6KzO3IVnvWODbLOKIQ^f9H^hFQk;fYo275aLfEV<Z{?ZF<7ee)zwMNB0rwr7qa_V0~j{5=LQSbVw$cu#%Pf-0NP<Jy)9A-$Ou*VT_?>1aHzzVqjgN=xWK86hc1r&a&!a3E?FcOI?8BOZOG&ksgYO=hn+q*AsIo1S1PR`O3)wjzLJC!<~-4EN`3H9F)}w-1iN*}}BWmX`qz=-=#moj`GPd~k-%bwTQqW02O-`MSQf`xf;BO_lEY2XOAxli$`n+=#ec2((!5Df!^-4K6;qE=e2$)HhvToz+|wK~jDw!?DohW>@Z3^0NOx-p3fRx8E+Ela{xEQZ}T__d<h7!wTpkp5V<)Aoifr%Wfl;w4)<JL-F|hz*7JY6YpDDXTJcdX`P%WR>o(_pzt<st-&0uQwh@{^L;g8>cuKyt4wGy;zu7A*2Z=mvTt{{w&tq#fSL+qNmJwx3`bV0D((>&{`NjnkOWcj!M`n8pK3mSeH;@|tRJh4RwL{MVcv3&wTKDPg`tmhkl@FR5T7rD+O!7R7^~7>m1W%4m)W_DRSkO0Yv%8si4cGTP^6$%oS9ahK4XonGiuB^q|nX?e=bBe^xjcTLZ|bkk|Dk_<|xOb4=9XI>?7~M`U>H@Zb-BaX%CpgTmKiSHZZN!dNqB+Q20qO{mK{W@$l8KdK8^6le1L0pLj{!1ow|b47VBwOKgk5E)fq^hExtvkJX6ul=67B1{@}`cY}znRD}{JhS0gR843_8;E@UR_#tBM)byX^;#06nz)Gci+tDFF#u)wk2w0mjnn#QlQD7^jfCaJO=gif348@u3rx<CQ@#Q)Gx6BM5zsp9oKquWQvnnf1q0|a2-|jJhDSQ$UmrY9MNS&pF@^PGgI2ihzP1j4Tw%)2r5Zi7s;~=ji+SPq+0=aNtluc?R8d~)|3QUFPUDKUgO$1qTDk{D5MTbG{CW>KkNIde)B<57|)^{ritJFK6pk?BjK5YWR06zmUG))EnPalV`p6u?!Mb25F(eoXyxu<#&Ltr{>c}oMHE|j3!jQ3&Yz|VoiH8Qzdlb<`rVH$=tYX>*&ux{H`wbPM%ge5^^Zlw-3a6<4qU7<=%6n>lTHz*%^BZ#8X%V_tpxczMQs8u|~nD|`rv+wZM(!_`!mu*gW(P5mkZ_B#hUHewpTZjhS;yo7>bS&%?D-xfEf}~*dg$GqTtWkNdT@Lu7#?kfPeic!{`;gh^(SdzgryIU7)jHt%P?A#91=Bv!1R<8yRUlm`3X0DuhQ$3BtB*7pkp5#zJXO+iO@RW0Z1SvB>Z5|2&+rrV<A2}*7L=A#E`kOk@g~VeN<(u0u5EVU0y&t$TI&Xf!jB(#>8{Pl`9lr5#Rs760W<-wx3`IaT*CIjVrW;c2I+B<g^yp9Rrp;es4e3&?#DhWZ}yb*FPoCibDwP~*T<`aTSO<Ap@A0^KKZOrF|13=LyhMf!BgCMGxfkg5P;B&sE}vhXLVMfs?CQ179c|G!Fes1O+Ai@V>A=>t5d5GLfuks+f`pZ$FJJa8IO3VynIjUtu+PW{A?5~4}ZvGL#Z{Q7E76;3W;H?!L!B#zt8x>uo_#W$st7<BK#KGCBU=Ii!2ZW@c}|sJUO2dtIxi<)WLoVpc@V|PI&079z(6j7vO}<qWkcJNJ~^0mIykTKO#KG2CIiyt-n2@ChB=v;|0&w3NNNxfsrBS=%_={n(HfK>;-Ur)_gtmk@?CX9J3$rl^`p5<6aRY+xWl#U)Rr<1>~R!qORKF@3J9BSV2+-4d&kM6ViQg_8QD5QB!&Uu-aK!3V};uveutB2Z0P)(pw*TJa|{)1t*wp)#tav$Y|)3mZn|tQjUzRA*Z(v5F3u`gj7BM1>(A)XkvlW{*<Z44{2LaC|!eN`f{brIx`00O5BtfyD_hwG<HN2>VUv8!Cw-sr9H0*qqGyZSJpTuKC@ZV<NN3ErfbLn$L`)F>NOTYJBq6971aeC3C0%;9i+!)0s-W>`IA3>H4?;UZgZJMqBy~n+870s!_964^=Mhne<(nvu+enP3W(+aX*es0Ch98;>d0r4vP0I%4_@Gy_z|S}m`5E*W>Z&Mh@eX>+Uk4~os(Sx_cMa5Bt4NS8zP@tys4a%bUPeN8xJJnDNm#coG$*h#e|hR%`CCSzOg_xbT;uHO_<!cO<C}*+yg#vp~^icUtm@Ou@nB^sKO_rGtnHHa-j>Wf<RU>fJ}eZzv0#gz40GSYQm?sWUpX-#raIWU8CeQ@9gSO-)RU5UPr!?ZYRuh-lvlhQ+PX4HpT<C{Ao{-4BU+KO}aOsKjaPZi!S=<IO$!04Eh>7aX&d!Wi&ejAZK=kjpV%?34U>VpapN@1i3+x1XTtVMimO13zT3a(Yb5eoV9O2tT^-BV}6c9bRUoASn@K)B2`l_-xObzqIIHyd-*B^+hw&$@bC=g8&}eFRFCHFJ(PU0fqw*$I>OdUm$op90uy9j8QxLK$Mwj_M1GI~h{n!d3%khQt|>rb=<Dp_#5kfME1IwamK0+mjRn*8{eM6sXIPh!^HeXizERT>8qbsI5Vw;{x}N&Y1y=`66Qo+l!-<J#mI!=QNyHr{vQMu#<$L*B_ox~WsMhFLOL@Z!WuM|Cu$Gms3Ss}I%xNm$RYO1pSe5+TT*qw)8x{ZSw){jausR_@pO=ZQ{iM{oS~#4-BfG#?2(sX9kRY9QQ>&OD2Ngk<*s2aL)6fze;mqKn1jtAbCi@nkhzeOe+g&dGt|Y(dA_9;YLl4GzQeT@y1a^?n7Dxu>lRvUg&^=0(sVBVLrt+Q=cu$F0Fi$RWTZ=v_{kWAe(Qx5a?28`(O=6NNH6gbbkx^*6qFmd0P6Cxu%l13mtMQ0qaQ3fm2kQ_-B)EVeE)Aduep1UPPx7F2mPxP6WA#&m4Q*y106EHI)DOr8giRD6Bb(U|YO?rEm?4U;_-cwRt1x4c;gk#Km$5K@I>|5?%7PqWb5Wgney7(8v)?GE^pun;WCE|_fsj%QwQW00WJ82e6og?X_0dMdK$?}t6mXbdD;&bxk;@Lp%V{L$$YX)0q!i3%ma|O2*e9SDDWDT9P)T;~K<)Vt!EGm9m}6t)ejcx$qUjaKh~$Vr@0G>qI`D%|>2qtPU{n4@<ehMs(+7ZL6(~>(-CJX%vGE#vQ58q-amDSNZ$lz3MFISYTw8T(Uy5%kQgtUokQ0#itXdTN9FRHd`{J6=s=RbJ*{NDi3zG^5`{C2V>7gUr6)6dM!tcsFFC`tmwz<{t1UR>mOzEEwB1U{%HTr9pf{0qCZNz|wZYVev&HA|-L=h%QD3C<I1dBI)SFUe_JxxDkaTvQC8%4!puj<eqE}7aLyejepUSu?t12gCltCD)HssYolA77wS8}y?3UCXtb5?mW+7liJoM2IP61a~^U=0A7eP7~Y_QPP~WA^BUW*_5qL_1~}a>!+KB4jzQ8JR@9h+zTaW%bW5_(BhKutoH;hGIMMtZ)l18#pepq(6qX#pw!NTs|$0AGw$1jaF%W0?6F~)4o?B_Co|?OO{gn)7r;PR6^?h700glj`H=)zRL7W|_tspjiMcN!9irezePy~yQeo>#JmfdS+d5lt(_Vl<9t~Ri=)*AC43L~610+o(=f9c#Zt*c6;PjO?AK+yoje9?5J$hP+=+E-7LfR@A=hCpf8bK(O#t3<<*Vng~1&;5B-n|W^C6~j8%G&?^?$-FwK~HA7xR9Mx={Djka!YYpAUJ`DYWBWk3q-=7#fdcLp&XZ!tcb8V+pX0Kn3owl_vDuKg3NmsV^0~?CihBc>OQivHEuc(%=K>|dlA~!cA#S6D#$+|vCK+3dimC42t#@lh?_>65#_yTI3Uz6H|lNEulsqon9&>&j`s8fj7%e5)?EnD0+Zl0PZ>etWf<%#r(Y3u@o9W3h81DkG&3eTIp6R%7wIOuW9qap5GB*BO)y&rVSCJCIZHC=a*zblAMvOrv6!@FK|}$8ow;nFG{!vcUsPyQD1#__M_NcvMRL&~04ej_dEMvq7H)?>fCHl`d`)~Mkf`db8z%%9qe#GZ5>C*$8I-|IfC=S{RjZ?u93-pi<(eF@;C2L4h;ITCjAeBM(_kfXU)Jw@)?M#F7!V(XtN<CB;r|?Qp7Xv040A5-oxD!u-x>qBqu?H@1ld~%#|*r9iE6?e^qMh_hf2e?GqX315<V&tG`M2oKk)P=Z~!)4-I=kphs7q(Ob;(BZ;U@w0pFJr4wNM1KEhh3IB<!w@)J3${-q^!t{(uTvbmJ(Hz72r22aYqF4A`xWCq!Cil_A#j@f-`w2=_Bn9a$Woll8;&U+37i<GAXl~z!s6`=BEnho>64InZIBl9Q+z1dbbR_Yhm=Ixr*tXWS9%rU0`7Z>8x?C})iboy*!EwY5bHC@BRjdmHQ2C!s}O{Hh5em-~MkXVr!34ra`T5%<Ff=PW2gH-S);bZr^VF2WkVNB(3?A1Ad=C-aZg;*fE1(*heqp=Da1)o?=0PKUxT=U5fSV{zSM*~ZQCE|UV+G1~e*etX%Sr~)vMturhG?`VZju3}^l5I>f>PNVL1zs`VM=REVJ6tdgy*OJ7+Eur>N0jg6$jo0l)y*IgmuCzxDKXF2@QkvfGiB&fcjnTf^sL}N|M5A7HVjNtWL1;!6uz{0d*X<OriWgTLtB@@O~B?Cz1Zmx{^Fsu#VnT9Diti<^m##k)2U;-?Bsk^e;NT@UR=O?3Tj*_Z}dcfFMRyR!L3JnVUbA)`2OjOqw&6+^;_c2xmHdt{v26g&M@#i^|lHWqe(tt8!{v5xaLL>NvnR$2Shia%#OjCso+ObKUmEv*?0MtV}ha?xvZw#c9<d3dif%ZE?^OF|I7a6v2-j?7U3Xm&AQH0Ry4Bu1GKUNvVz2ZClHj%fa7^gsfvM4OdVrJ33CXz^tzjns_y;H0Q*|-*vp@!U>8*DAr#}&$hr|XWz#inRK_9)2530N@+I;0qoIn}A;;3kyYo4ybP8xA?kp4%RXHbKACK`|eG#FL;~cL+S9YxPUu(hnqooiuDA&u2T;svO^f__`(9u=7!l-ufrrOazAVq_~e#!AqQGWM+TkK-m)|=`FAMQ#I<%Bb%HHKr(Fqs_;80r+c7tg4yOW>S4Nw3xSQQ!vE2gFy`m#R~j+*Qs&f<?J7<jn}?I1fLjnjNto)m^|6#ziT>3VAe8m7O$NdT-(o%V~%TT7&3UQX8#XxQ^{a;_1TN4EmJ#S&6|lM~VLJjO3g&^joMTGlaBXT<6KSeU>}p@W%rqL*#Jez&_jmM&F&DiYRhK6~X~eU4>o^OEnUU)GPj|U3G)DZ;jQcFPeUK+3H=nF1)%`23NIiV>7No-T$T0nT0*-(Pm4EZKfxCta6X=Iibst6>maTuQJEtISGg@56P6r2R>4p(P&KqEm#al(#1NL$UFo+mR+*IVH<<%O0WE|5@F_}l-Z91qbw0o>X{CE5@GB4#Y-xN6*Ltui2Kj!dqi(6=v=WpNf?So3I?IK!fiKLYnl(8?jnl(sP*axhw5d3!le-32Zxb3pm^q%DO}@6(aC!W%c7~}u~X}{@?~TwjK(M#@9t~;AZ*gL)YB)TPX|x@Nfh}3XgO%wos`1Xz8nnP-{{;l^-PBK!&y?b^<$MIs{~-rp^F6Ndg#Vmzo4Pm`w*fAFdZi5elZRESqwjoipX7f>l0dqt@sH}WHUyhWd%30<Wp<3Z}dh31A?m-tBQMyhP<?SY#w;gYUs4@_H}?39VqyOtaHVz!P!+}kH6|?fyoR3b6D5_j~knJl=GKLJC16hkMOjc;K6bu63PbQ^h6Q4O)_a*Vw<@wTWDbp7YR)n<gz8YMAsCm9B1T9g}$Md+hQI@a4Qt~d6yvKS*5LAN~<ow5~0~^5`Ul`RU|@Sg<;$JpLqD{@GO>YAL87ST{>^bO>KdxfHzJzW-{6gVo;fhIpDyUFAX~LgjD!SXz1*53MgkJfm&bZIVo?IAH$pA?=gQkdBAcQnq)HajB+B$A=o$fC6NK^oq-vK`SHnVBxV#l)eqO)sur}ln2RNyTiE2QCchF$Ii{S}Yiw60FZ&xKezONbVs*}uGf>lkC5gl}2$A?nXk%7S*`jAO$Y05SmLvvf%mBwX6#>ym`NF=z!bVnd9QQAXil~qR?_X>b$9LVBWD9@Y1G2?3tj_-ezKp7pS5gtI^zEdj$bLdev&J{kksE8UiahLbV~zcfROIZ!{NN?p-XCtK7gbngwiS)4-cvsSWn+}0Dg0hw9w54<y+<`C9RadX>$#%V3~?%?PepWdTJRKN`<)Uf4mBxI4}2qt2(DZNnrQ_dmQF4bpiJ#H5w$a>eAd*keMP1kgq@WewE~;@uVW01rBQks-dAz11b1ykOt{L3D8O)q42jdwi?xzJ*GeD(#5bW{TiGzkJqLUv_W5wx8d5^^e%}7_<CO*7+{aHDX=G{zn+=0K+nIAw-R7lo0@n}QktGRGoNdr+o(-@-&XF$i_HU_Z3wDV$6g`^Kr@d{F!TOhd?e!lyJ|Yuq)qdi_#R`J5C&(4+%9BXeqy#$(9p0xelB!)L2jbI~ICIUbekV8BDn6Bhcyt|7b=K9c)<ibzJQ@VR^=AS)^yJc7w~UkKt<rBvy%A&@)Mi8yOP6lc(J#>YYD0@ZeYBzI50Xq5TY9}@_~iCx^k!wj)tG*51~48bGI$`eJ-w5Yk1derkSN7P%W>4FJIzo19iD8H6ZH`A&a;zPB652?BFm^~3m;|%kb~e>@C~Gz#fLK%w<pOL+*~AP^S*vo0K~UQ47PNA+FbLn-!h<S3U1<F5bgMnDe3J-#fQ5Dq6~tui8w1BmoaIz#mKz-q2w*|@_9Dq*kJbyi;iglM5_;tC5tyHzB&uGUGUWc(n{JfqlK_qq;WV6j$?7`Zb11>(0Qt}voxCE$Q37*L+%qtpKEW#HQ_9mC@XT^=m?Y~M0U<cXh|JBJTx%qC*{kAoE_L*9M>M85YgUQCmg}?DaH8@i<9V+KUNV>$7Ggin#~bcmXt%H<$d#_rc1!M9d7STQT!B;$tPV3YZG)$nOG)V6T{leKuUtJZUJY+?D)#MGg-)MQkZ!GD#PfEblQ79bFejnzG0$S1>$FLwUr_Qm{QD|KNPcR%U?EcjcX_)S(?*k^v9kYs%^w{8SpO)gBoLF56uQ#<w>)kCy=ano(=2UFLtg@I||jHlV5p!bqG)HhQq0+K)m87d0~12Mt>cAkn+=SIrneocGvY~90Aa#a(m|dd!3D!D-CbrEI6sNhy^W--TRcn)0N*OqRXP5Fw4q7m4fgJxxT!NEZFOY*Sz=;B0A1{L+OoD!ctNXusZ~M@W^AC#OujLGm9-1Q6k?Lf(+0mNT5*P&RmNzupeAGMs)f}Z1zYUp%~N<%vykaGAdu=!Om6o0eHMLLfC2>)d;7W9@VGR`E7$C6N<XUpC}Sgx5btPYYm5@UNpEc;(k%y`@%Z`=LQ*c`b|kQv4UEh<(jfj#H_sU)K+WkC1TqqhF?iFpaL078i@R^_W(!!l-c$TdZ#Nal_oV7Gh?rPgcRUfHmf=Er<t53L46rSLI<br`W<a!#w1eZ6NsPL2IJOICQN4Jo(e5ocE}ZDZB33<mHIYWE&)yTVaxB`Hjz<8<RbRv)U6=o>JxfX3;D$yf`LRd;!l_iR%D4N7y&lk4wVH#$|zpOEwvcoz;P_baI{T6UT9Fd%eHE@-BGTQap7eMn75;SP1qs3E{jpmjh0H`979sf8v83n#})dz^1WvngUMtRAhFhHa|nBu_9t$8OT7NIsN_Yn8`kRVCTkrLXJ6<Z0^zo>iG@Br)%ZN1h)?f)Q14I*&2_&i25;WxjSV}pc`o%3t1}#;Wc3kr9jt**Vvbr<4Sox=_3EFj1(ac}*o7q&QYUBBJ!{`n$Z<Hrx20^PwgLp^-l0+7_>0wD?z$M`6ez@$;Qe822%}kp%xXBlkefE9#3Ql>kzYdy<Fx+k6l3?-)ot~PArky+b@I2Ovw&c53@eB<%uk`FBeWK1#tV_JP`OULTr6XCy39K1C}t-4eK=(8u`(1?K|u#y*i(sGvJNXGCyy%@`a9(681?>^V~ukW5|+K58AE(LT>2I)jaSFhsNfzp5K{*E9^8cj+7Bf)OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<OX!g<J2pE+{99v}xks?(x?ez{wEP@~i1cC|#E(19OKm*$qO%w)^NJK>&O^5ZEB$%OP-MKbL9k+8TbD$ckSho1J-LmWJ8*xO!Zu~QP{w%#vSf=n~o3r&y+B#-kdp1sR88$O^WGel&e&JQP@=ul+)$BNCI&%kBZ-SIr*(!E{*s3BTR{<Q(vZebVXDh-Q*pi(BkO2uTuoa2EbYFB6(VJdn0yLIR?r8$|lsSemYKYFRJBgv!@oeVLkdI?Ej%5mJ^UhVS(NkWG%DIO|j<a?AA66L3TUF$Qt>A*Z0#n!ffMS8700gqiU~IsW-z=MuQ>8z;)_Diw>(?*#l9wp;YC`^BjeUsaBU8GUeu6AY8>iT>t{Bm<Z`h;?c^MxfJhfKaJ7MC~Dd%RaQbjg%VUAszs?}vW=I2PG;Vh-XY`$5h^sC>VyXjtiIr3DdeP()d#6}a&ELLGImPm%R45O+jHNz^(bv%|BjJ2(V)t?^jtoN43pfapw)RP`aa>Bj$RmI!5h;GZ70`lZsjv^wS(@<!^nuYR}9Nm1`4aBJ1Q$22aCCkftj31<vyW<wq5(>4Y)G9QVmPhXG;zc(bkGhwzBsNnKJrLWe^=8xWWLBQCR0#4qVF!z%mOp#yZXVm2?goFXzN*9y%MZ+$KGV#=E_oBO-tB&K`2zYr&-0FpW5(5U(<?Wncf!(ca@0&DW<wBJAw83a$}-3z+~TM~{N?yT@+Q;!Ye8En$TK}N<6Vp`trsdizrQ{F(BIv%@bWz(Nk?fjA*!4*#Evb%#d@aqXhIK&`QC@wp*B>RA;*#(r(}qJh|{|a-8<EYf>x8qLxLKQ=0#ByE0VT-3JnbtC3-i`481t&m`<@J<AkNt4O5`e+#z}5qr}JCiOPU{S4sj&%Py;3?oH{9NSH9+Z_X}ib(y!GmvH1=KQj(ArxXSmWU#^mzy%BF))sTGdd>ljI2f_RS`+>gg&O@-!_eqYF7L_GBa#R!5hTZVr~5yliSTRapQ;>3^HY^dSZ49X#nc4{XMjM~7Zm}DbFEVrx_r?95EnYQ_f1YMwUug>%GxsI^&(@7<02uJG(D5I(+m`61r9y|ml!abWurlatX(kM3nNBk3&nv-0rb%eESp9SKhWT%++i{>Fquq*;z&k>7?w;l=*T%iB@57_0f`<9>a)Ml_=zLxQ<9@ef<~XcM<+;u;hDp*97#<`^1{&QfYRG|CCH)36ZDW^r&Er=&qsOShN75jpUIr)z?8P`W-ZfM&M-{tG?qK9w@qVO=I-S(F6Vr8rg2!eVOf`Dn#;Ow<FKnQce|XimbL9}H`5ryGK^^%r*T-*S7Qy|F2k7HFvjwxU92~JamHN^V;RFZjbYo>8kcq1IS%J;>o(oxY|HppP>kuwiQH)|Zx`z{y<Pk_XPvw3Vi{*z_Zbu&m=amDVDF*vVZk(}FUGFl01@%4!aCiA4hlhydoI8U@Ia=8G9Tl@6>Yspz~p64TcAWx-~xuPKk>Xto6gdDlozU%2ryJVLgyZR?zMv!9*ht|3l%oNzyfzFqJ<B<g>U~jE(|05OTik&f+`CFU2lPZQq}$by97yNXvDuw<GK!$fnmu_xNOtf##yXki+Pu?u=?*!yk;!Kh~4#ayUX3}cJv~0iIjNANn+t(NivR_y*rCx@0BJ`;&}Cnax67eQKKa>Ru4y(qeNN2z>W+Z^h)PY9A0zPHVllbZq|JIp;cuc|8->=uASYJ=g&{W9w!;g@^>}E?YnO3bVI$`V6}TBO>*>PKruAh7^a6U%TZNIDyjMt4dROEUqn_M+cZE!9eb5k?5-nLj(<W{|Nn_z4d<-etda9ub>_OlRHX58shD+^CU;$Kazf7@O>dk^qK>~<j-S_xIr%2tl+Eyf1@wjq5ZIyP(hL#xeY6~nC9VD9JoC==mceM{Xq=i;=_g3i%%*<VZEmL+%V9Y>>$BijDhjyq%8muC(|Q*47(osKS@;D<8<XeIOr`JgE=-|D^Ad?b8S^N4cI@))`p9&YN>$&?aZGFLf(KrzoX#|^?R#hjMTbX;5t#lD6s4Q9Ukq!mWt0C<p@HHfgZ(#1l-O{PjuZB*ln83Y2(3OZOR#E~;&7#+I!2|F)_eLSqqzw=G6wup<Bw!#>}2c_MHRco7$w()cq9qU1~pF_57WwFuhn&eu8rUDd)8Wk@SCbxYjd%2dM|#AjdMEaTkCBK!w*)2LINKZG+Q(6{dDZ?J$Cm0Hwu8_e`CM#fbAnNhcisVmR}rFg4FBcvURg&<$PHfrqs3N8eb&y>YQYLfMn){mGjnAjc*NyWmK&6zDzMGs`e{)ccb2WVHZis*XB7N?q*<1{&1>S9dI*osEos@nTw8Dr*+TDG0D25D*t)m6O&%V7Cs%5_YC29n<NN{isGM$qBzy5l-+yN&ok%kRqa^SoYVZQ#EZ`i`zVfz;pj1LzA5a?EK~oi=70Zo|Nb-4Y>oc*H@S=0{o86R-K4dx)9&G)Jauxit@*7Oc}jXAd*WA&g#TgTiEmH5=S!dee5ZdX-j(s^L)A~G`V)@U*@|c!ji<IMEQj;Kp06(ObA%@qq&lsAK^iX?QGW8%bJdWCu8T@?eTC#n<8(8M2*@`}aV}RAl&fJ~U0_+~jGi7y#pmbqF*Ph}Y+`10&Qitfm{?s6%NoOImocXrjNm~DCSaG#nF9{P;Nr3@U*5t54({D9>H!5Ph~-zl;@6C0Nv7gWh9C?rfVwV_4NkL^jg1PDb-ow{@*o-|Jr0qQ>mpSoi!s->PWWY6Rz(*VS2^1^u~7ke)2hgrd%=w0v`k;}%^b!U^P!LgfuculfQWp<K~9|59{Tr9Ijk70aohLdrcMw^S~TnV(C~<Rxw}(qhFyE7Q<CU_lzzJtrudW4svNVH35r+lS+m5$@RWR&5)XsKnilD+kgRD^RbPua<F+X(j3@W!q|Zxs3eQtY>q{sa>)$iUo*iFRglje~-eWomEpeNIqDqK(UddIt3DQ-SOg=@4Uy_40ED=^=n8Qk`9EA%&wC`NTRraWF!?46;N8WyX#C|^1Hp310zbi`LDSfB(>C^ud9UGaA#xyS7MPDy@X~YP9@e(#7Lu1pxaGHkpk|oQSKTS41Iy6cUFhIzq6pp?^hqkZK91HzNJ|UMW!@!`g1_>FKj7$O`YA_*RpfOm+hzF=8yBRo`khKQKU9_fQ1I}_YHthx(Kq$wp)3`JM#0xb<0E9+H#s~{`10i+cY8b<u$c<0zHejM|#u(HEDtw-UMji_TsBb*0xe$R?(F%<=$wG_DH|3EO4Lyk90)=^ifatAkFN`a;PPDyVGtF+6V^cSkYT3%{W>H$dtfE9-Glxs6$}OodL^fQ>7e+{incj;qSy4_16pFQ0ln`&)T}2vvbwq!G2NjIF)~hcnia-V}MAZkB=x&#&n((+{g_H(gN30Oguhy^frf=W({dr$~H5|{3b9Rks_Hs-iZP{9{I$zJ%-U{PYB!}1%$FRjERRL283I1!6fRKndG#m{@!~sL69As6uw;@Ly6Or>(ucCc`)tL1=zi$Mw@OB7u+=Lvznnu|o-&W+JiTw9UCNFX*>eYW+GBG{Vqu%2ljYx=P0kR&y0Xd_amsl_U!>73X*Go>Z<!@E&{z^6fvX1Yy*JD)t0(*>#(z4ZD=jX5pknzz`!XpDCpreByt_<72w+_3g7M$+1#<B~w!!*t&8(a6GVZy`0@!<#z5=_uS>rg=rGiaHz;cg0C5b_S70RkXmpeA78UM*ul!wEc$kg*OX+_1n7j)M+1crqLsA0<9A8XlPI5ApD@U_3*@a-m8Zdq)a8{YIs#)`3;C!;_JPkH#;3Hre^6y3LU!Il@sZO%(yba)hyFShc5wm>Y@;cWveKB#|if`dHnc_(r9o0z-u*-?SJc^&+YJ|AsykFN78HY{m`nkDFc!&mhQ4NY4$>GF$nRkdTd~!cL}>@Aabl_h`oOf0`^u{qPUd;@<JfsZ^1!!wa?s2N>8O2)cm}6qNy`0(C_!6BlIV7Y0z;MFVSS7L3qB1MCv(t-fL5IuRUHt%W48q_|r{uUuu77n#M><WCKSr1?<XN$&ZlIxqE}Tvc0HMrP!U43jgb6a*>o)BycrI)vS;uQqKs0?XKzUz=v7&RLmqu?Q-Ft0@mw$Zpnr6ury6_{|nZ$zu&+HQHO}3NwV~DgSAfm9O%7^}clSbI+_M2xJjaLm}Vbdo#YAM0C$y>Wd^_o9jtpsI*41x!714mz$*2^5x2~pT0e^2N@Z$U9^P?u~b%im(5*Q#;$d?%CUo~=ZAu$Y8AHfC9_SC!x`fzD0L3ANZ?#!51hTIB=#!8WCQ>d6aa%T03<+2CX$GRa>1yodsHM#lF3iyqu3~kQ#7X#Vn!JQ0|Ov15CjMS_Aeq)A2Mgn;2|x@2?+x}9b3?lrug0!#$v#Q<L!WWE7g*$lawDC>#G#I5rBA*bd+oUk1=7Ju*}D7%{cipES6T|`wkZD!$|7;|01PDp8|lsK%=0GpwS3)b&=};_>vUw8e_ASG+%3kR*T$!nc;ANZ503TcT!P=sGqdb$W19W5hR2JhZV4eg1hljfgFCvlf4RasXhG~cOG1Pc66m@T)bonpNS1?4HC|DvMK~p(gQv(0MKZ6GJJ>r*)l`L-*0I26lKasSVxhfj~w3LCGvom@HJ4UK6|Hk!DoeL*hJ#JEtJEm#c4D0D3^dbkwV7XbvwCpJ8R}^#k5)TaRg5VZA>Fm)?R@UGySp&!5~IL9L>fsx{zUDt+yeDuFllit_1y6{%3_@;pV}A1g#daAhrBHN6d`B<D}4QD>?@a!LbClC$bxEbQ!y763V6W2}u*eynJPwErqr8P1f>28&p=8)=&Zfwu#j9DIJ}O$tXahI$z>c69Pq4p?nsGk8}tiFS#;*k`_lol)Lc#ilgY>%K9+>VL?e$x|dhb22D|kYlJ7u+du`{6*wMrDB9=|86N^(|2_`@#+uerxac0E+=Kzc=J0Ll^EiQxg17}4t~`8>j3#cWWI!5p-lr<ra+!Q2BKm7yUC+%2V>r{yg?I<ZkO9yMVSHn%M$=m)L7C-YfKa0j&yT3DEunBi&o_}1?<%(6<8eI^z@E4DgRSmQbH&VQ<{{%~9jlzNvmls<BQuMuv#JgFh7%;~1wmbzLBR90R0yX}3b4!sy{)+{<mf#W$FhY(Ru+`Zs9TqB#H!S#BT08uGzfVwWfKUP_~Hh7qx>#~Lqe=?ngHr^ptOA`lBU1n3)9%u;H%(d6zO8%TCH@^C3v7Qq1S47%~^J#n2>H(v*(0JJ|QuJRF^xJu-AlmdD5BV(azp=uSN<RH^drbCjzS+NHrt%A-0-x<8|J6L7Nu@X#0Qy%sQA8Fa+v+Pbe|v@QBG+hbaRUI2^g^p%37(gwNtlmn-F=`dfxdMD+)vcPnuuY9)zQ3(D#{95Rh{*ct#N`m|ZRgDcBX{Z^-+iIE_8ye}oO>e!oP3>_%+8Nw2o=R0q0>bT4$e{%8ljKFnYG`+R&*TezQgiol>Q04<79_*>>r1DU|Q=E7N`G1TUFeFNZJoLwhW=z2AmX6w%fUtzY^q}KJW@*y=E6)@>G8Oisc&V~Hssk!WqRxIoPbktsm*h1sFnYw<0r4I;pYS@P0L75tbVoMd-N2D#YB`HUTCdJqPw}VVSLRI;uI^hK-E+DB_^=OWtk~lT`!YP-?OInx0F#4`^<gL=79S8{o&@m>4<;%+npB8ZFW$^YCc-lbnb|qdSuiDR1Hc6kyV;12U2K)f|Jf3jF3bS%a{GDq=xiPZngj!h)FN?~P91`CkJayNTj7Y5Dk8_1n-@HDATq>r?)uPVil_5b(uUxewPfc;y-GazR97?Z=|6#Kpmr^2{K>w1ZVuv+^q~#wAk6}Ap43|)=6%m^VLSF0AhtJ%ncJdj7BvU1#c9DHPlQ%_tk>m!UU=x71_91bPl)HmaM1iGrKQ4ZNom>6v!fOeYw6G-<l9WVFT$k&z=PpHGjvsr#4QJO@To}r=V2Wb-NyPEdWh>I!sDr%1|uh#a5&>qSksdSUO;0rd^SEv0LiX`IKxzof}ED*<155r^$F-EoYX^y&NR{ogr)i`c|`WOlPo=iN6{4p9@`dQTl{4R3}J!|Hk|2hA_2al^prpllLa&?f1PmFrtisQ8E<V5H)<CAv}g@iXtT9t%il=IHxpjasY&f+KG6wTIKy8%u=0W;)cB$2H<|Ap#$+4JrHu!_m;?nTOol{4_KH;%IbFLc6rK{J^IMejyWbO=7@qUg9t8D9r|;AC^JWJAt9=AxYaX3U9|${-*EixUeyfczT=PxkPx04k(kxz?x{|A8R;`7E#;sjZB~Aes(%qk96(r~d<kv~jATQd)HkX+E^Sr-AzHoUUzy)q_W;L@UqaSS-Ub_yXWTl{{I>~#f5W^#8_ZAS7cmVFm1Iajzw0{awLA-Ej!{&Gyv=hQG9z4TpyRJu*XrfTnyP(gPh`MgSwjh1b@QkE-1AWHRljFvt-cM-{h+cqz+Wf%e1w1yh1noEH7$V025P?1&Wj=IO$K}6%Y66V6)2q%_7g{9jHV!xJK;bf(i?8D<NnW<8k?0wfar`phm3e&z3oUk~Z*1|C+%vymP7H2)ShOck4kBhVpehbqjRvl*jRKWd1pqi;*p%uzDf}b@Af)(r5L2if$c1Mx4jZ9?yc@-amXJ|Rk^5AmeX@s_Cs8n>LTPfH^&=P-qnShI4~of|HhPB=oFOC8yogxBpwi;7Hxy`XH^cky2V-nzh2ZE4qbLMapgH>i*DO-fv>>mKOBDY*0wA)<kXWRT8?2~TccOiVRxgE6di95t@6{w)s8PrRYl|toPi4Otem$HWnPE9MSk6#!$+WFAjC|@9-lfS}<HQ7p+EM~%<e`<=N0KF4>jN|#Nr&u{!zo&|!fhI@&mWg(RbZ>oy$Gh^wu+w)=B%!|5Y&fu9)7_<)@d)<s+Co`!Ct<W@8*?kMaD(!I>^8DVS?(rjkFy5|9^a#*RNfk3g;W@or2xakg0pKopY5WvD;`7$Bv!RVa@{58qPKE`NAnd^GLT&3Hq+YKOGO@>1V(0A^i1u0#5W%InYI9iFuRmyE44Y-IvFANi)*8TJq1pvrh7QlI-=Bm#`R{I2^Ll#SPzPnoNEq-%T<w%6qreDIsZ?Rvn*N1OIDgth%N*2=ih#zOGg9S}qwUs1TWM1GxnvP4n8aEy;XofQX#8v4@4H!p1}N--trM;4xZTz@M;jq=w+50;iS)D(DQAvjbh5+Xr;T8l+(dZuR6}9f9pgO8`h#%UOX!J$|GMc?~D4K!CB(r~K;cQA8%-Xp%Qkfr=;Ujl?RX5BDh)$_=Q|tHLC5p-eZ4Q6kXe)fxs`Ns<PE4h6WML69mIx_s|!iRd{UoDz24%0VOKWI=1EP0x@ktY#!?PLz?P(cEwf8SQmKP^NPMc&?0b0+Ppr){>%j4s1lyaRHqkA>D#I@@4=$h@!!6gxzIm2Ga0DF60`-nM1dh$DjH&tX|5r&W=<Ak#UO!m(C*6eedewpf5VV8Rl;KOpfDZ?H|O&sP4^`h@U%KXr`0CWiOlC#HYx`Of&T3`xnS7Gt6<DB;V7!4l+WBU*4-Y1loj@tL6R2x%(;!s@wbi-To=hbFm0T^dm^<LF6~v(q5}o@OU95dN@Fw5qE4aCz9NY=jkQn45~@&Pw+;8!5|R6LsXa;MK;8ucKntFjFp@d_XL;ex2Fk;B?0NlZSa2DHk3y2I>X<DXCuQd+pjGYid;IF95PPOrSm(9(;(2?S$t$K+)9YR^irLE7=;Gau8=~){(XeR+wcseVb~==ew$?FLiEYe$s_)loBDnG*KM@CVH;ATtQG3#E+OcE_(J^d2sW1y@!-(!B#&nsHcklkK5V`V!OXI@8TY}Dd(73u!2j&%oWd_BdNtuc{+XAdRNS*##}dKJvsW=F%4vkO4cG$ai6A8}Q?f>b+yzeiQN;3v-Vq?ewW$CTp?g6P^WeL}QaKj_2ug2Qvyq_MOq~bT=9+sbxvw5r>;$o4+a#RemHwh;@L;h~bi$JeWwaPaG5_FkAwGy3OsED!Zu9hW!f1njqk1|g(0)4jx66;V34>4+qJn*CKex&PYTL-k_3Q%RL$pg*msgzw`vZN6p}wfn9&3|9oS=)A>}MAccn%P*{ld%gZhg{|8U%}(fyegcy2L&lPFpIJESs|j4w~p)$#2xVMc9(5m$9W62|s8zaxsa0ss{u#FBiEcj++12D1gaHBwh@&Uc_wr*5FpS&ErVU!>+Ad0hB4c^^HgetuT$t2mMhaG4JC=y-=n0NP)e|lG0)wcXl>6A}nd8z*uZOi222H8Dt}s;-QX%P}7!rNVX?se9*cMO}^US0b@R>7bySJ+RJ072#;C!T6M!GoDeh_S9FvoluS@jt?W9x7ut#i%GWo7<|N%ldEJ>-!OT$Q8q1uL2)^1tzbN`{u4!Z9wV?#|J&0pCeM)Uu4k+zsK|`7zj$+>${?55$*idK|Az*SIt{FpUF$uR<z?HbXLws0AjT@oHhl^znGAvA<nio8+11h#o+n_uu=Q8F$kKQA1raPLyPvLqG2{B4QTh8jKsgs>E07RE6ON0fM3i7qNl<enpZt-7UwXmYLkP^Tux5$7|f0gtNwlx-9M6|3+QV)iY`IsvS6=WdA3|0rR<aNBV^C|Uyz{~sJ*k&?w*LbE{xUXhNrS90cxLQLqUaTl%0Kh=DG9yLc0_K5oxLV@^+6C3R^${*0f5dgG<bdh94!ak|g+7x|I0m+rQERtm?i}m&l>#+b=+2!_ncs0?VF;mo5*^2k({1^oSN{q$2LbYd{(Y0!?}~;Nf0w8)0mc3`xd`YFPT1GyDOw#<#TYUG8;eLaL$_0W(H3I<uyrrpio=U1E`szULC^-;79-#KhBXD&zHR}CxO@U!`4W|niMD6i|4HH*zqx;msC#OcU`ScfI%4H~B+^h<d!4C>AO|>;4*wMrUn_Wlw*jZUddDyh(k)fgJY+pih@sx+E7Y@@6Xk#v<t1?)uio7>EybV=<AwyM>@irxXi!vbK@*}8925^OI4snTV6)$RPPX%mNn@_-%wCX(%!{o624vD7>MRdPRq_Pu6{qFtlC3lo71Ely^=FFW`6sq-KExEVU4Tuw$R`pU=6p~k{&NhM09(~MGnNP^=OUdb11HWP64>$SY^ZYEq2gCP5#pgY<*4eryZzFuUbk``?b&D7#o6&Hq|wLi+zH~$qDR-JOt}`c%=gPx@2NA1^^#9dN5)+PeUT5TA}8THNEEArWA$KDn4C%})-*(g+Y(hrA+`*Q0^n)JoweIVL=@E$K=;84TGO^Q%DwEaR0*3R$&j%Xt%?I^yqpN*w+>3(2G!so#eDVIC6JPT5*Md}sJZoiOwoL>9C~4Yf0tXnta;?gQWiaWN^T(xq)Qa|_K-nWj|uR5u^Q8CN2491^ZxWH(vuDb7weX(#&s_Dd`VQ`GwZm@_;J$roqYPSxL|JlpzBPTB9#wjwNK6r-wixQok6xKXL_U?3drLsEg9VAz#55D#S`7xp^c=YagB9U_tFewQyUnID%B7xl7P!T(y9UR8!~qD#Kr-HU#cCsUV6F6k3JA%o_jQ>wtqbFlm$Mdpcd6moEoI15MmW&f`34`ZqA))ioeY?i4t9P$!?Zm>WZSC<wLiXcXEId!YHXCKRfYWKu_qroa8-uQa82q9T}9Pb9dC^BC34dd#FYsfusON1RA>*j#|m0dW<74r<s%T354QFJnILqd5Os{K*$ZP0Prw)c6lDoH*5%x##o>`2T8|eTY=J_Yq<rkpTsh}RCyfvYG}D0SVwOs(-8e)A6J$qkU`TEpGBw7pnQ}D`QY@pDl-1(62+V4@C3ifBIiz<W$Gt&IxM;~!UK_R^uU9`{qBdc;D9}bA`7DYp*0b2d-50`4>OwdN_r;a{5%%z3aC=zU)<@uEVj6D0|>s9feKsA)i#>2%)XS;{O)2|D)inxnvFAolZ`O?+#RQoj5M}Tarv>bRG_F(+9mSB!E3mL`-Z!O_rzsfJ(yW$D@s?XzXsld@$KzjxVOX8&*l#6vZ^b!Y-f;c3lef9HhB!}!`n*>-?><GeK3!`Ohw+me6Qm;r7K^=X20%}TjOtkl(aE3)dNKOF@<!uPwRtj(|pyqJj&l@nA8v+MS)_PXQ^3c+Txf!e<!*(fbrch-`?ac!k-${kzZ}|O~tY00}FVscO4Cy4A#m3J{6obUW7EUB3ouIvc!gouWbUdgblg7H&LC6ZgiA{8x~?viBphr-fg_@%pgG@h+rx|g>`ia4uEjw;?gl;^D0XF>jW5(s5=hQOca}ZvsnX9(-v{VNI_Pm;y>Y2bmr!%%i!CuH~u||vri*S{!i_QWJ=)*H6Q|X#J9UBiZMrwock=6Z_56bC`o6Eq>!d3mq;aE+bryIt~hH9&OfUcyV+euD7g-l>;_uHb*gZOs_5*kWd^WU$|KB`2M5T4zA^8l`7A7<*HuHz5Z9D^skX3cs<^$6?_pi$6^EvALv?TOx5OKsgdw9vC`yd-iTB_q#kdgX^&3w9@o=W?cWL@aBegGlYwU6y!Z-Q%5%H^05$c*A+3AIY;9IRobad=vpsLXQVA^z6!e=ER!x7qbM{zffJJOQfY3e*tQL5vGOCc6C>dFX+ckZ|z@>`?iN?=^(TCj@^69z=PRfWSob1~-$PJBZqKz|sdGNMarf#L#$cuL8}HkH!=ma*buiy#6oVa1i9%Z0Zhu`QN>Et%oMN9tK~+-YA3de}^&i*;9vY>w5n8YEvZOcQbAWAL^ptqmxE1`D&cD4D$Xku|`o&tODl9WsNl3C>^)CBbPE8QEr*6WO&~$pZpf8A6_(tdBUwXzM7%sh}l?4x8_^r}9<o?Xcv|bUHp~Od~rOwDz#>>eMg887V`D8plmJtn?k<`IX-za&|7f{iexa_NGTlZ-Pu<^O&5Jp?&B%UKl@e#xw1@^FpmzN_2fsW6wsOLT%Y{@R|eXBCH&(n^pz1pR?EzY>fgx>i{c9YM*|QF;{6rX2GmNu67^&WFtSzOH6LK3vqkCZ}e;Lv9p#_4vA_m{-kde4&;$@YCw{prHzOL99o9}Q-#&Ra#i%5T}%ee&V{z>9BlCD8={a!upP0szf{*$;0zYXlq<4}POTgJw^-m>z?5{Z-S<SwnVYM5L|hkCqWXZQr|t-;eO$_zVxtZ|ND=*55YL*lQOoOlOQ1@4n`zG93?)qACjgRcVNKc8$}%Fx%<uqpV{pqHJqv6|b;;DdI{w33(vBEceFlEwQGsk^=M5D*oU{S_rV*ZY#XXr?y_F524vd+_hLp?YJlrm^d_!s2R?Kzm`Ssc!W4-~@_DuVudie|xQYfA2Bb|bVA9ku2|G!+4?=M@5nCe<u>sdr_N&%y4{{+7%<_uusijqz0Je7vJ`~D{hI(}R=`A0My&u>t}`kNp=$>-Y%BrYy8-{{KM^~rbEfrbpPdhcA5y>*1h^oe849q3ES%k@|jZYM8_3R!?1`5gN?I8YLUXQ{6n)nG6h>}6mVRn72zU<z<EO`V$y2KVM2k^KSz=Q?SgcikdO<G{rEvLgc9X`6mGtQ)mn%RS*x1uC22VnV-W`1k|I73WTNP9<!;&rCuCS=+QJ^`@F5;u-1E0>D;AU#clo)M8&#g}nah%@@Gxg`a)QHlypAJ<0WaQdy#u$ntGQd0OQIh!hWbT^$^GEVZHc%oOqqe9b<n%`hjvBu@v^C5tIU6efLi^^Au5pA3Rek11L+Quii1JmW^0`p<|F5I<LON94NSyB#%xK7C*R3B+q@l%C|aOuPMReHsy{#N%d3mZ!1*5EvLamle$I1SZ}LJWlM)OHeEgt;O}_CrL=w*`&Cu*=fIohDI2sGl7<^dwX!hQ6gXUdy?xzHfOy$NhzOht5t)3WECbvYKIqvL*pOnzDUMob36BgP=ka~!VzZZS+L>%EAejukR*oEh(6`jp#cR&3`kR8X!Y&bVK2#c6`?E)nnkDyl^I+l^uY`xXftAXhtu@6d=dWqM}ujGbRvRWKscRAWU}Cp#!Yd#Jz*^4e`q*~aVpkuG_vc>wz3hTjl&YTCI_AkY>Q#SL(WfPuW=r_2K6M(VW8QQa^1_!&#4UZy&$+R%V|iK!<9t<%?+q%l*mLy6eF@wlx>gJjS)CaX%m2OC@?h<O&+2!_3Urp*RwjdXjf&eYsQM~l{h8mGk)-lVRKiq9^FVk@1rfdyXM<}?Omsh%lMuW1KWyC6G0f34P5_r*h9*UKt;KdawCZxn*F-+*Rrd0AT@yatg3x?2x1{H*W68hKNLu$&;+@`q{N7W2`{1X-1oM8SeVaPPS}suWX<K%fZRD&n6AyK;_Gcb$?sfg8rhDocLkKh4rCC7j!rwVCR{l~jWUiY1dc$yicD=5f7Muo0(C0?H5y<EVl6^H1=90q4MnEq|CA<O3eUeE{NV1eoL%y&7WU_zt|62zPWtZ}%|fCm0bJ~cWj<6k&CmV%7aokuU?WPIK=})G!T&3;dKRsb^o)l-u$N?~1d;)3M$~6cdL<&ig5G|>HK&d@jR=m9zg8?R`k}cJ5$QY*)4|S9`NsA<4;FqwqbIAoiUzZPo4v&es;WHkfb&(?%w!*JGc9kfQHx=XQNpCmt@W>Aw?OhH_yvhT0Q&ASjHDS?b|Iz3$2c2TJ6Kv5KxGK$j{AUbU_V#g6hS{5dHk0z&*vg@$;)`Rl+VOm_a5f8O^qCe{EI1jD0uyH%Zp^8qKD`zxtgpK@=4zi#G4GLA3&(1=j4e(Xzqz3_b>^&m0$JUD7HQxGv9Z`zMoABvm!qVfL<IjSFQj?k9+>sB!^PBHElkoJ@?iP?c5lb52=Sff@IQ%lh0Cp(u5Iq5e_WfzwtU<qXUf1!B@3coDF7I*1C&pLlfv7bN2D-E}@y>)=_JIsUvBa%Il_Ms}%Zt&`Y5rvZaa|g%BM@)fpll{3lltj`|u$(WE;KDRp?&>59>^q3UrG6he4PG~i7giA{|+79Q+E94ydXa7z4~q<NT5zK*<`3~48PJmqJ~VJ5Q)A<$r92E-HN*XZM%cefok2PWuy%k2vs!hobVU&oM4xV*uTN=fZ>ZF~jW6d7i4<);Woli|@A7`sjv{gU<R;DQ#X2ZoF9=th^7qzzb*Tw&5!g=TL5Jdrt#j$jL&jcvIsnlJSDb0ryPrVxHgbhCO0h?9N(rRQn7gPdvVLuCXHVtEqcKx@%qPpcMOVkeTvQe<X!v31i0w`C#%Uo(B!yanat!|}Jr7naKa)k*wHF4KiY#kqNeYHWnOMm^yX#3F<S_Yd=H1He31l8hPPu*z$>&H#m9k#oOX)p7M)2r$5vFSpz|iB?D(^psb!Y%FkkXqu=lY%YG(<%K4k0}+#>5nKj2ZMRtgpd}$tqpt<FUPu+N9-0Gq4M}^OSA-Oqf>LYQKn=6G{c!K_VQ29ytW;v?o3#x|?`yd(EZ3Wyfagewd)mMugdWJXjB;p5vL68M+~cHs3o4?+u?$b5E1hITZh-mvdJuOczS<`i;?HQ0B&E5o(D_ohln^8=(|f2s&v73GpXh>(1?s4h*r6LYod7`siV@-uC!rUAK{SW{lgy@s$Ey9aGt^nqTj7*KzC`j$W62Dw{V}7FD9nx4iIZ)V!STy~=7dLP4|TlyqYHrv^h@!weJ<Bm8y@~xh5ZrGs^1{U*9nWjt72x5(SX3x83_avjU3Iho%;DErlW5Zp)OY-uH{o+=#Y7ajA9WA<jLZH`C@Ijc{e!zIbSW<t~w(#@(FIE5mkBxXY4Z&QkSs=r{sq78|0Vx1rledX@rDG=UF-dFiYW0S+Rj(7=e-{3e_0VF{ZiDoG$Pjb4MhQ6Q^U>Ns;>7+4~D)_i3f-ZPMY<MFLnl$gs$RzNCcKG1N!#98SpK|A~@O1z8Q01?z&H&pEuLhng$qFeD(Jm2n6wUD)}df$dBOC1&vhiLhP`;u{W+HzZZ-D}M}8h2yt84VrLUC|K7Wv_|lk3+~q$WApsJ5dPVX{^@(Y0=D%UWFoU2z(Tx5g0x#VR(v%vO#%ubD6&;SUkNMuS-at=<5x}6Z*1h4;~3*$p6SxDrhH~xlI=}(*8pAk46UM2e_C9o<Q7Xe)UOU2-vqm8>N1#p>zl4av!_}FZFJx+1K|sx?yUTvwfN{t-ToUX;N<8(0b~|G)ba>RF0Ax@-#R*q^&c4U1!2~l@lHKqaM!@w>bP^hZ3i(bxqvPe4MUtEjC@Lf12LZ%$^Xn!q%faD&S3S)gI(!`b$95RqBmc!2uBAo`IwmFNc~*IYu?eAooK?I2v>7uaJcHb)N?=p5_5ugCg7D1Ep+0@VrT(A3QAZDF-rve)pYxs-7}ACbYO;&WMN8`O9oLURRj|&FN00!Hv|MYs=J}$H*{bOp1V<34)JQ{)emd|G>C}v5Q;#wUXC%c9=Jw5ulSxjM8yX2pq(&}|Ask2{zaUGUZMk3b>JQ{&>N{p_9N?E_W+p${0snT^Eab>(8f7ztK`_Bmba^Sjw?)kw}gxxgJ?g1>ux9eM{XeMuR<u@j!pYeZn?aZ!Lie%m0fh(oetecH1?eN%m$sC&bUZOo+UvR*2B{!todFTpCQt-4+dta#gbbm{Z#?*U}$5Isyh6;xWl#CoejjUIwk;v7v5a}F=i+}5nST3-j@$)`k>rfG~wp|q2I83Gu)B%Syq=<*zK&c2OCUlb@h_ogQ`&j@Y+H(WWL_ZcTJg+{PAA=VSlI&#Lb@@a0ycg0eBg6C%jO=ky>HjD)pv%K_C=q2Kxr7G!Z4pebsWml~8W`0Ri+kA|sRW6G1V;6t~4aF{|s=$|Pti!FqhVQ;{#jPdwaVMgE8l*gHo>UdrD3rZ^aY?yHeM34<1Z@cjm+Y>4y#ufdRAT)8b05O~0h$CNK4ncWf@dkp<1Yh6Z**Do?P!~EO0>~${&sTii^UMPAN$#KhWpUV$;qBq>Gl<lurNlIS%Dm)n<p_A?`UoQB|4~ONhLYpp6PtF6M^GVt_-TcJMc5SqCm$x`Ij$OJAe2fqraw0Q$wqrbqp5}xF78ZXLX-M6WGm({6J#?0ltS20Snu(AkQeMK_3~-l_r-lKzPzob)A&Vwpyk2;Pr$t&9b#h3{Lsmnsy@m=fxNTf>&GDTuUxWCGDfyrg(6<eWLGS_i;$HNr5Vc51!aZMB9GQlLFc4nR&0*gRFY?Fyv`6e{o(OH4osaisj6rNkfD{O9_MV<6e^4%K?e+t{8$NhrDibF#OiuNdO|AQd`$pNC;3jv;h?bfvy_r8E(IB{Rz16pt%091##E(`Y({0hh2{)K(<?R{ak$39mh(0JmUGZAmtt7#c;2X8rgtGoC)4&&eU$ljSwvIS($@b%d>!s{lbm|mcpqz<faBd=cJd!c0g1eMN?(k&i;9Mjuq}WLM_*?BmwGi3}h+2W=s5kgYLi40$Sb@+&l`Ot|FnJ5Zl^jf2uWSuKFPmt~4vZUx-3IvcEtCr+mFS5Itvv_S!&`z17GTHNb(4icD9Y!K>;sb3;)w%+5~ukY*zQ&wM*j&(-Qh+98#Y*DHeKYR6hW-Ao+6bGZ6#gChk5Z|hLn);DF%U|rP_NUSATNd|GDrWGut#BWPyZP`T$tq1a<6MM*l#rNbo@i+3DX$0j};@X!zIkb^q}VtxewFUuu%lPQzfh1uU^Ee*jv>Ln_e{UJvCr`V$>y!OGN%OFHuib4Ci-9L1uGvVL<w4Sxq{5fShVouObfBqoPeUpc}!klTiW*WkDALanW0Y!;b!H9DQdg#<p@!`>S-=1KsM@FwF%Usopc+neYO<t-dC-EA=z5kbW+Lhw#*1Xz(0lENxI?5<GJd8lrYE0lwbS`E6hcyOfVDnjWYG4Tnpo1;1(UFplEZv%S!M7MVkac<HQ_I#>32$rT;C}mvr1#r8U1TNS7ixU)^rlsyTN(^!>Erh}B=<729*TUS2<w=da@N$lB#`|7yMei7(SerUsIC+bQ1<JmUE!7UkV5v9(ZvmBICO4YyAbH0-qylNJq-3Pzd}B^I8wO|FH&^5Ne^-vK9!m+)nMrkc3r%uu$};0Daa%{qVD-krDQ?5lqDw@{C;VxLeJRl3sJ*IV?~#tLhKjN2CtIP-fquV|dWi4kR5HZFgdyePr81kKxE+G{zfPQ0ZBRQOq7j@Ul;&#iTzDJ19)HR{wLi2x2`*C<fbcpu(ebF}kO|)Wgp!D<Kq21ycPXAU^#kk!dKgXC&0RfmBPln|9jBC}kQ&x0tJAm}*c_?Wx4z|}6nf&;y(0Fm@p?TUD@DK58^QY{XT(tOahJtPbywvNwsL3t(tx!GPu@5d#|srw1FpyNHK2YXSr;jvt^YbWF~@neHO;;Vnp#J?)Ad|gx4_`g{B5KG%EcPhDcq_hBJ>PF1<JSonfEym;qQR#DDt_n07qs&BJl)F$|%U02fTcWsffPLQ0bYJ^4vlFX~Wn<&d%<=PMYCD9-<|=nP;CsQ@mU|78{%%Bgf`v+X!&@REoqyEH=2PE~Sy8Td=iZ1upjCP`im<CC*x&Hx<>I0SrfrW6m75bGNQa-cy*6vICuJmrA95i0|vVkBr6&M5K=2!?;zu#G2oT#|5R39b90NsXCI%1NYn~oGHgPR?+?|!->}Bz9@9rzOQa};nUsq!5t0H@G;+k!!)UVtTKC|VNh6(x}6{ioV`S~5knM&H3WC%S-+!1u?R6Tjid(T3uIhH4w*j`N-%=vLXHjSHq|Z>1KG>G+C10Ss1g)xQ9R4{FT};@pg2QX>KMq=fv7YmF+9oKuN!?UrZnCbfm&>ECC_}7ue%tEHRap!Ziv}M(vak=zrwCF<SH+r*Sv>d4eS|7jZ_!5cbk2$x``EgQ+SUjWGRLW1G$<Bx#k$K<?&GT$H3|{^09aKZ9-Z<9H%l|Y3UHEJ2wpk!a)AU{W95M+f?p=BoZjd*1K?rcqo-vWn<#E{C@siHT#RxY6=nwaOB4^m_+>eG)s*G!XIYJ8bu!!iAbz3Pz2mKNbM3I54S8rg=BiUBhfLAH50&yM{nQ(!D#sc%{ya$I%mm1|F;;QWS}8bd{i_m8+j#-D3{7oR_|6FIED$bIy^APl^$}BGQE>2g+UGci|<_r`HWc$mYo`RUD4hhimk=%<4)xXB&pey-%(^ocyN6RabB`#d$-Dx7aY6p`HiTR%~IBs&Y%!x`6gcu;rw1`DX~RNyR55I1h`!>)!INY;jz`mw#|3agH#0)nQB%Ceoen@u$>+Ms<`WbgF=2{HI#`bZ!6LQSG<-pV95$!7E<rp+-lKL1`T#4Pc2ZUEE9dMA~qJM*cngI_y`DRJI%gB%f^tL_rbO7F-#6o*ofWOi-EvH6w020c^i<n_?b2$eKQ-@wNcE)40$3vgdH^3&e$n!6R5aIXCC9?3l7yX56#e)lbQrm0${l~U^94ismmHMD=yK?PCes?hnHQIyJ(UnYU1LV?wuVfj5c~QjKJyVehcfXv|PaW-ig*R${-CLpsow4=|3&H7KMu)J~LE<2V*2OnqedfAwQe&Y}A86*PgbzL*J5_;tBXyf@oEcQ0*l0AYi07NcL6B<FG^|Bj~IyUX=#lrDrJMMUY!w9PzBuw8llt7fnjC%x<{UwsS%mEGbh2=A&a2+(tmUtE;S<3S^AW#8REFpzs@Zv5DlW&c5phxKdoYS;m^IRJAM7hIMFyjT$NL&>~OhF#VUECEqyR)t*}TocnB_JrDxUB$d#}WHZF@7LcsN@*#_;Ujo!kc%y-TG!8m>tZ5p{DABYWx|X?2z6jcv6dIoHjrR|px@$;!sFN6;S8Ox8-84EhdOlbCTd09uQWAxt--D;6weAAP4g=F08GbAwAVFN~OT8gW-M5D;482!mP!(ol{R2KTQDuE`EN6dD6J|AZ{&Hhqgb;~f6UWP3V1vj1$if$34P7grerkeF+<ib_gEF_Iw;Pq)c1KrB7TS{WC$7Afpeqc}(*K=!_XuW1t0q&OE^jx4v@43t9U4z9iU`dsn@jUL8l8OG7Qt;z{$xj>h@tUXbe*Ib$0Fb))6!M&Xf3T0QWULQWmkLB)szTD7EW(%hh~OxpO|ra6EY`>@UjeZH$mn;O@*5Jz~2zTZ>8R^<U60n0s;*j&e9|RnZoG6bovnA7;t!<q$}?~R2rein^)BxL-62+Pgw|BUUId%1jOsJbv9>a5Ih?^f(7N6oOGT((5K5~xa+3Cf(evF;Xn{sA;1xdMuDx`@mpsQOf744v!A~3rFWbIfl1Z59n`tkUvOAZf3B6i<c(M$Vi?d?d<NiW(|AjtrhNQ%CfAf|reCF^&;D~@s<=7xguCqitkPDD&hXNzSDyQ^fSqY&0h3e;0&=lRiqK+`6<P^?)R(|k?h0nZ9td@evR3?c@N5$1CaEd3BsWsg1QDL3Q#jMyIHjtz3pDk@OW%~(xMvYdL)7FVqRQGQYj)qr6cDF0*VNRYd4!p&*Lgsa>Q%wR_n$?yU&z7a&{GyQUZXA4z#ONaLPxni3qq{q_tfo{6Vd^tD4;~JL2AnitWOuwu5+}H<5+uba+>(^eM_N`9wY1#k~i6h<im(<tmn1w&ycb?kIhCpd{$QQ_yw`ig^&(Ve!=IVUX=Up*f>Is7qX`ZD_gDb?VbsjqoxYUnC+SxnmmKZ{i{v?sE5!lpgj@A9@a0Cqwa$CpDBgJ`a#?i#(6ve696hen*R|Yn4q{$Sf4*}ZOS^#A%MT@I#I^?vIGAryE6f+#c^Um*&4$amk%ZNz7H#<p1E*}KU($`dNfp~upB7L^h!5L3;|-Xx&ew-QHH(t<UqVO>8{2i6dc#qAx1KUn8@$DNV>|}DTOZM0o;cu9O`;n!$mH|_J30;pGk;NMLNq3njw4LNaXONSQX*CNxBxHvl9V2gP#yU#U};~VuU^ty26ik-@!;aR}GW2kQ#Utk2+CKdcQ_5lPFwMx;7GHm!Tl7Ki%!7u6>u37aYp3hYUw`3|lZ=NA$!WtjkE}Gtw(`X~Jjx2)9K3M*OG)BM*p(RC4sQCqIDRYbo19-(XXrLv2cfudbW)ht1_Ih#h^JlAMX$g|xRyOSEut8L9tC%T7r^nhDB&G?Qu4tHA>n58iJ7s`iT1l1)h%i)za=igNb`&Dl7Y5eyd-5q~yx(jvoCjrG}<!JB-(wIKl(++n3$mhx<5e6lHGv5f@AWIC8otFc8qgr!i1CBpck>x98(WX*2fRiT*gsFynzcq~Q$9pp&UnEIQhQ;){;%`cHjqdoIv1;?wOG+uBng29(_{kVSU?~vWtV{gb}CqribI!=$ztFHeW-zXLs^6+_^S20EzgXV3bj#izzryjDl^4@J6hMym2CPo51g7im%B767jjU+xj7^Y%jA`Po7)xxWMSq6#IrLcjt)c2JO=S4tTnKp^67E^?jO`af-lQIJ1U?jae#7fF@faGsU_0E@5-BJ1EF1Qm5#xDC6`TPJO4^ccX#f&B7)Ll8`ql{2w>uhlGhjrH#P^z<F(y_jLWUhP}ReqZ*30<xDC=WN+_PWB0=pBVuB1BdJ#5+VE(l1B?9ncBds}XMo3RJbHbb0(@R?f(ou=w^8+nPPJrl*#x@uy9zi{=`Rz7nH~2XL=0Xk<_l2#=aqa2~+q_flfRhEPcF5Z?9<<xtkuN+E{1Ouhvsllc@$l9?>Gliel|-J9^>@ltqPiVn5`Kar<lRnEO{>tSDP3eDxN>pAjYdx&+>+{|@1E+OZC0Vb&tS&NJm(xDXf*iKM)%=(-MPFzfxvPYDp4l7MuT#IaYpe!9@TP(QG;Pouvf)vCn*-acP){>#=ND6&7wfT1<v1o7@%b?pXhfx_T<2E<y56aP{jK43MIx81J{0KuaIEL{PE-3}ZG5W^Avb)m}@FoXG&Fj<FUw@_IZc=#cNmvTU&T{bB>YIPx?Z#b=%)l&HshY0VCn?!V1FZsAaWPR1Yy>!rDC}fz07eZ(NInrky<$@Ohx~1=a4)UHr}VUZ1h}9YdW|sZn#Nhlu#mpRkg<phFc+~93Xq9Z0v%=FQn=!+5Z61CB1nc%_Y<xYtf#~0Uud~f-<_}KpS`)lC`f9?h#TV)?{^m5%2fX07O6T&<h}Nx+1lK0+P`M|GS;#~>93@^e;vpr_ENQ?<VOgk=H3oW2hN->xhkp)S1z-Zpm+5BRy!m*H8(bc?xx1EPc`?EG@V3K_g}g}Q9sVo1VSYn7qCVc8CvN+_AM6_ZbtO%v9ACUZh!;5;~+)x|Irybc2<AI1=xk^>Ma=x5w}1n)eIb>a&M{lvjCs@e)HP;&)s-zjgra;Rjk~Kl~H~zn0erNOEU2)3>Kv@cykvsEet)N9b(rJKt#%S@0Hoo<KxzRH(0u`iCFB_nq7U!r7<9ya%eb1(Fbvfb*y8-a9neEEDmsk6*e>=erg~HAnG-pB~}K41OTqpFQ9dde*vNQl3^0TGZme$E#L-05LjIwC%Grkg>I--Wr-RH@`<ITLGyjv&heR1j_x&WB~S;tCT{7C2te|1U0O!a?I+BxJuNPll3H<bZiJI?)m#M#YHl-D)JC70{A=;Hy3xu##$?%jpc-+b@*%@c1>t#g*eL#x9N;jGO7~$Y06mU)syU@TFmpKtq9g4wqh0qCWU5S^wE?^s-!W+ZwqY;Yu_cF)(B3AZcBh~zffyN``CI_+4eyAaZINjs401=LdDd}>6+xs0!0dw>UHYvwQPX8`@ao@{Yi>c$o$81Qepv}jwdA9+!1Q=+Et<2=z$Bi#%S(kOwAGhbJKGh?1qe%_1a*9Jv3w^-gh)C@+2*Ty$;EG!tz?4NLZNjB+dutDCzZ=>JP{sY&53AO@9TQBAfBX%wo(%#NU@$FO=u{)x;U8&mpwLlV2AAeq}?NGN^2WVCtc_2Bw<&3qctFM=t_43i3<)Uu;}7o8+CpH4`m8QT*V4T9%jJd!6<Oue~h^ledR$9_lFvf68Ec6^nRbmd=ABfUp1#v^7N=sRAFsYotxyh?`NONI6##}8Cf0SQ<5e=y&%;zsVa|XuX3C9Xp6=0pH43E-#h)QqBJ|PTY_RSNNy*2azNXcaZF~k%YH16%J~Ggm{Iq$OBtmw-TeWZ>2+DhP&SMJEjjGE+PCToLid0}p<4c&#!f3i?}&f@!;}*o83@0A_`tVYeQC>|)cG_<KsX>8p^v263G=6Aft=-qyI^{Wjqjmf6EF$RRy`=0PVE5Zczo2<>OqhP2YGh`#_*?JK)E3=7SNvyG*!9^HK<|Y%p5kMOA}Qmqg>q@gZ_|xs@^;?ubp{|GtLFEwA%rU44QqFgo?UtzEHkUT%_yINnA~d8UG!dE^}D|B^c43gS?>)+fw2NA+kQ_Ws$fVp!CN*2bY)dqc1>RsJzUU9Ddr0@FpFm_VGdje_?3@c-={v7~#+hpw?UYk;_#Li%q-FV5(`Da5hP=CQ5O(!qpdXolmut!tcmUWE>=MfQl<GjRj(^L@=~0(}GQQwzqK;P9-Z=5@zG9Es~5MBCgNJ_uAkdkIdj<P@A*7_##sV%?H^E1?|A%GpNf}r$-;n?S8~PJ-CQIjs@L)0WXlH5Vd+Mxx0Rf&hOM&iSb+jTmRpXp;zo*a<JDacSO=~5bY0ol}nlFR|^^2pl?!7@2#2c#G3yR^j&NG@a`!uySV&Llcb9|ssCeyitXPhJeB%5Orh@*^He|664j6-^0#1E8q`#a!rsoHi*Zp6`!XlZ1f4IabEfM~-%AEaCa^39x?T^dm^Fc_(|%w;x^8-Uhqm`q#gL>8Cs=aUFB?Z3aDcLuG<K(>7Nxkz!KUNF^a7GZaa#iuyUR!c?)sm?Jj|ZVISY>*mNXW?Ug~8kbQNBp9ifciQ(HpaPz36PbWCOsMc5RDy!6<!;IePBBw>XZC1P7KgIFy96ZJ?b^lnD<(oMXLOuLjW$`L$)2cz@3Uhj9%KNNMtNOUTdre4w7cpT(7sckb_D>?I#p>F7Gw}t_P(;AVq<Lsz6`juThl#q=<WJrJE;&roTn|X9Lk83vULeQ6|hJ6MQkOTQ?rH(B8EaC7LrR26JoU4wWMh=9PeEuF(UfE%3J=aylHUMQSc%5#kr4S}J$IZy%_s|KEwzRClxCXqzO}4r~xf+_$|NfpCeMSoGJwWAsM-#{~{g0}+i}XQ}Xb`mQTTb2+z)}l^<Z7GpBi!?-!9m6sWRvD3mfDCH(+|tCs$cDT0PRtPoySGUwe!X%1uHTQw&W!Z&x8x?4ARr;kS6#E7?MO?(NT-Pi7>gwixL6=7%;nrFlKu(#R&|k6F`x>XDu%IFSz_EX35|i!yWn=FgBdm!jwAybqbO#dS77*GYERb05cxHpCmt9^hPH0$5lCpe4WZM>g-QdXW4@?1<{Zat^Aik`l1#npgPi29Gx7+a=^IL0^(33y7Jisi_)gd98KU>ZiwTf1z^g}>SGekqP(|PE*oO2cL+#9IWQN!0)`f61~QCM&){5(?akAXJUd;k_97a_@>Y)HpzgZ;>47Yz>pnP0@Ai2T2s={Hfsp>zm?%f4#U^Wv#k1tgR&=7O_5RamG6Eqc{QEpxKHL}P5?k_Kx6`Cp-Y~W>3#i7sQlhM=@QDl(BT#%JJ4!nFeFRwyn6SPRvgAf6D5;IJ5o0N*iT!ir95LM^mP9jSs0aSc@GXudmtoYG#Ymw5VewjL5y#;TAaNaNCh~Lf3?@d#(1<t@YMxP0WB-_XyrnDm1YT9>KFN_k?$8466Lx~nb}mnEY=aO?L*!lOhK&lLWk4Sb^mKhj_yZb(d}^aMs(YJ8L>mR_t*>~Wnski8sm=06{5(8!a}=Yj*;XXkq9sK5jjHTZQ7t7ifZvsfz`Q>1!f_T#AfNj&>~`I>O=a&kivrek2y{RrqJ;EAA(7E!eit~Yy2so}aj;ekAigo9R1&VDkJbP5l9U*+sUb0MP~TIHOF|m4|5iuBLsPdGRb0giSmi3m*X`G(+3<1u(NKT8NroUe28Rlw51t-ShY~|ck-==D%Um%!BiPdMQ{m9*q?#VuGBMJ6)e&N(n$VdZx{vp6qykd)*m~gA@GMC`ymCur$S3pYdXm{9&Shq(TWHmlF$rfErARN4mI6@M7k%a`KRd3?6R4>iuG7TrvvAStQL?%;8)uCPc2#$h-LHO^kuPervT=isBfH*VXbA)^Lo>sBh3Q*#*&v{nbZP}KM3UH~`M$i0^0jJQwVg3RAwnonF$ey<8YSZs7Dw$aT?U?2YmaY&&d4rJ6xl|(*9iO<wzH&x$^{F+N7<L<c~r%R4MZ!*lG+p=3XUFXlB?(QHXE)g87g_|jQ+c|&xWf)?CYUb8l(;w(92kuz%jb7frtoYuQ0YtK}}lVbQtW&IhYfV#HoQQ{MBmx-yX_aQ%a942%PblXrOKESSuL3;xF=Yv2xkdalNyg3bvvHojKZr_(mKt<K;)VHlp40>U8dMN_|<Ds9c(?UoWhEx=qf@W+`kn-3!gc=*6jfk~SuV`cAXi`-YK*Iq<`QwY!eM%~?TBsObii#)qofFWqx2Og8G3r;?;Yi#<9cUyp@@=5z^gP~<Z8?N<u1=q0KC_ckE)q=o|KUb!mW(5#Q_8DJCRGx=>9prJYFGK(pG61$x;RSx6X8E<_3q=NNc{1C{CJ?~pcc4lymm^fkJICopB-?e1YX64W^1ux;V65CN=2<M%6N#4n8J8>RDXCm^8`k+R*dJisTLjkgrPLeFfFIwk%x7X4uwBE>bhCVw`L6kosB6vfq$mDA6P5V|ax=LX=Loil1tSsEb;pG$iaJ9=#5EEOoSOQ_{mx!NJ%go1^z|$S5Iu~16^lj%xMnkM&_gI>z^o$sCuk$t{jyY0Rh5clog<0Iu-X@r&@%nT-E2gQqe%|^~asqySh|Bo$3E55)X<_G}%p7$LU122EQl__PS^+@8>bK<1k>@!$x=&EG$%~J6H;8k>&eUh$9DXpA^Tcb3Ywx|b(84DA?Gf$w#r;x|y*w$#pjT1y>!6k-A&KiA%F&8fEp=^GP1>F*oLu4L9M4LDZ0s26#v?s6Px;b`rvRow1GaQ_tW(C72;VqTbmgfEz`ClGOv${7YkYxW4sH>6gp%OVV(u1}6|mS$a2^ac!yEprT5Welvc&<b=@b+MdfJh09>u)dHbJT;3!*27Ldzl@9%1M(A1kt^-F0!~affR(@z>>NHa&NQA<=oChx+@1c;bW6WF~yeE|Y13=jqpgO6a67Y*^YsI|}f79=gJS7Av;~n>7vth&n&x+zoeeQ5k-kU4VXvf#5@;WCo$s#fxt;4o4CqW0yhAjNnWr$A?Ff#%neLBf(VHrUl@gQ4$oJ1weHu2JbDm(;PM7GdseC>_b*oBvbMjc4GFLP&}lx;eMD#p)C@bYDj@XF1JHI`(-Px^z^>|=aaoO9kuV!lLlGSaYtO)x)N*X=Q}`|18S|Zl*xh6fDUuTM5H_UqAFTB$2U<)xd!@LqiTd)y0fFg6*bMAJASG3@@mNFQO8y@#EDL!N9tf&2VX^ji6opntTNVjqVMO>X8=hA&!AU>aHi&k;1D4+`#^>~n#Rl&j^R^$)lGxL!6iFM)p(G1CQ99h1+8*IGv|-#5uf?vUmudlZ|$tWvcfo1Oy(=@3!sVzT&idi#j4i8kd+Ji0nVjeJ+Z{iiqkqV$KxT|XqB8rL!1RquCDsA@0HrCk8Q8$XXJzB6HTYOc6h+#5m9pE5$^g=9iCkWCTIvrG>lX~<qzG-Wz6(u2c(_+Rd#^pvyYx<rD&LbI3Uzevc(^6BOd0=qu<{NS0seB)7$tZ%l^8Ite`d5{GnT6sL;8<L@-zQ*Ki1vQwZkFB@3_FS*FmRKJ*e?%-;QTgOWGsY)&}cM)lUw1X+nGt5U{%`mB4041Ii7w-8Bji*W7}Ife0MILHo5lmnry$GO4Q@=s=_SrG>~ES^fJr{XoE9H@s8vDvz|B17A*DfYvAM=`kpDKZW4q6BhP|2VStbIZm?ZDyqz4KSK^pNJwXXi|9&a0##_R60)1yf?BbrO6Bk7B$S%aOB27V%}GH(<<Z*<53+D_`N{g;=zjd`OI44c#)(RfuAh);S;-$=dNk{llCvn6Bq#3+0#`!W1DZ1-<YEl=KZE~_lXkeX^k0MlJNLnP==FXD6HW)_&UxTbcHQ^GDZ{B!Xg@_ZQkN(H)Lqt9yG4+lcM1mgPqhq2rS?YREbWc{h9B;1Do%+=-tCn-p2WEc%=F5{6AS4A#51;RqM`*#B)6<Z2k-D28t4ir<Nq_$Jr)g-?<*O)2_F0lM~REJ{HJoGJSmI!eNG;Ggpphtm2=7nrlEhB$^E~Ov>CU0cg((RPgUPw+5KLq#Yx`JeHKMIKpGZv?bqvqTGl2;Q?)<pZ->N6Nj6u48)x{LpS^!LXJh|@+Y913GKgVcEt(;jzxdjg$Gr+Sbm@Lek?<h#BvTO^>c#^vCmU;og=|Scg{X_;C0OGa|Ail1cPmz6m`4<TN2n#k2k5>FpI(o4Sndp(W;+{4t?{b!)ib#X;s6VZajiJ7Eat6=`1K7Cy2;nOPXkCKdFVbdn6|rps^#hk$ov_%AcD;rv=t}Vv>qM@4HHLveGUM+6N7O1xUukXiW4ma78C_b@yN8{n~FUO~7kD%p59eed~1wmr}}2lOn1$<hXI(G^nM8oIOYq6Dat&-N%i-?iMoeM@pWAkho^tD-L$LN&R+qZ>3PnOj(R_xV*<X*O&z`zD}R-o&KFQVg#WyEJN*FHf<Dpxq`uJ^OwdoywXfL3)4vnIi_{mf*pg~+*y)51fT}zk|%pz)kiTl_{S<81t>|df~*A@LOA({qR?rmMVMk2<O7toqL*^`-<RQzAs|hKg(Wyi=cr8^_g};j7hteC3>;ob@ACcG<yPRML!G39TcF$o+HokEdD=9`CP2Os40HfOlw(j2GYYgZNh~UH?q$7+L=)zR@ZmJ>Zi&JG%yQs;5FfUWFg7BU-wPLYv}z+^%~-gbGJObT1%Ez%fb-=9R{~^&uQ%VegPxe9l?lh1trR?L!$E<Fnh{<mP^5lL>cH4btf;Le+RRcefa&j=b7FOBUfzP^d#W-?k<!K2gj8X_l|lY%ajgzatt}$O2qMiVjj5&;^d?^A!_~yx&`TVCSj2?OTLoUxE*j-(qVE~dB^kQU<T^Y{BhNugq!;uR1s;n+=Tp9DAxJdaeQqZah9ox$(I+d^e3i;7L}w5ZxZ2k1g@<tX5_<~Ppow5S>wu~;`q6nD5H=wBVB}pNZ4SHnDPNhFs;lfqT~Ujoe(NzMEsQva(9==nYhYEKIvBY^soi^)umqauFh;oGD-zAnhvJ+Mul7lyYaH$=DOcS!bxZz|i;mX(QYAY_2*D@;MNkF?lV?JtF46xX^*w~>;H{<fMI9u%5NZ?y478RA6p;2I_r<`CMAljhQs>29z9JQYjm#}Omciu>jKE>{+eF|f{}K79BskqQX#c6k&^CgN4Cy=wWmFuqwnFNs8G5guk;Ss5oa&S8ivaRGl3%QO1FL8SpH%7wRnik?QW+!4S^*;iL<H5mZEe%VJGtbyh+QyDZ3Oyoc}Gj2*sOEF>+tAn0j~k&QkWw7dLHS#p6R?#yf^Cq>+f#A|Ihb*-`Dgs^C;xUX39kLzt5Aej3kj#$|O?dX1A=lNPySjb?{!A!U1RmP6S{CrEX&EuO5mR;sxvlL!^K$A|honcsAOj90ClNxI_&mY}gs5f(`ld33+`!Ee^)XFb|NxV01dr(=$hMG?``6o0SJRFZp4gbSp>8Pi+~q(LYV~LQQHT(T+qp5`TXmW@39t9F9r^1ToY1r5Jg%Rw|s@>y<+XDJ;)RM2$+mne(`+=cebi+e?b)f6B&FX8=6zbk1+xdd2iNkMrjH%Q-;7zU02!b8b2Ob6P?vE3pUeE=!ijnCt51ZlZz?!<=I5-`$J7>s-bJNPO1#zV$q>zg|K3(1VOAL5&UYOi8gWKXdN+y*u-t8Iy0SCYMr{yi<}WU&!C&)uhdRLd1ZNow3Gdj4`*vctb$YAp<iZ<91*UBiogFp>8F1sWX`m$$yu%lbMsErtPir7-nSrNErL=jr#KEs`d5J6xn*pV0_3wqus6{ue9U;TlH4UXJF1l5k6!c;O<2;4v`eg5B$+>JiKl9HWBw$;bN=Y<~sIR5pimkMRJNb*&#KZmaT;860^k3lJ;ey6)48t9!Z}hSunNer<40x>Rf0mkH%g>2e*lf63~V03_xLGn?RnF&U)OB-)=>3*wP9$M_DbDW#!paW{+soOD~5<U$iSP-%fAdtmf%1<7>YKiv?CFkU$C)CqzOH04d;Oqse%Hq+lUZKyIl#c88?e>8qo%_OO_birz+{=;LH=wI7Q?4IMsUVF=7IxcAf5%YDar&wckC+GgSk|MyYoE0MQE&Ju+(b4YE$oX)G(w*6*_T9qtWpQ-bys38aWiH;fh#1CuX@6CV)jfp{U{dz5|Bw{iYB-nxBUpc3{)v}p<kq)li^hnlf$nYK<Gl5}~gN!-Xw{k6R<bvcw$jq}W^A4kJ&Xq$w-})Ji0o_{t^jVwFw47E=V?USxqxe2%g6f*<cdjw#T7S3k%XgWx&PFcWzw_P7VLNh>J<d~-K1*g7v;2D1R?mVkVg?5_7*VxN0lV2#lHQP43eNi8ow9Ult~rR0Ruv4bV0)&p)J|zDZ6(VtXq$;37P6~%rTOiy5EVEPPCcNJ->>FY-)ZaG{*zEp2FO+A-qpU`=wtTq&DmwA!;!dtwjQtF-@DZ@v_4LGNS>jDOdbv~g@<Ge5XoE@YnGf)6zX6h7j+!7w@5sJAP9nBskBQRG+&OAc&T8W@FRgdG@c<Ksc{UTg}E5)eqscrqd5NId?KTVpDN2;NAWz7P^OcV@+)WONd=xb9&&mvbfljiG#?*?AYr6sumCdpMDk`KC@>x*I=tu2CjzCA9+m?SHRPS1XLOgO<=jrs(-q1A$1wb)3lj8{6hSQqMHC2rkV-kd`va2T-dIZ{0TWfJx@{53BV)ioGWp=|zC+u&<0HfoC`>Ut<@Z3fLY=lkS@KyRD%c?gHlkEJb1B!bI;-B5k#*T9?W<km4d#2Z8Z%}l$34YNh#xZ5R&{9HsNvh8aqM3>PKe^Hrz{o<)k5MjzCUZ0-zB#CF|}9EmDbp<^Jea<2s7>N@_)RC?VRORJG=Um!}#NRTwK4)-AD0<DT)D6Tj}ae`}Z^ED}Ilw6K^9&enon%_D<SOZSCf3{kpM7?`E^9)n3mwp_reYNz&QOU9Gt>uns-|!DTl)mn0Q$KA!kBn#{&~Og~}xap_k(ZLQtZ_vOnc{c3IHr}q}pbJ{C5=PWg?mvhs%y4tdCac$J4tBa*c`CY|OdAqq&s7D5qF{b+adi3q|IxmWYL_3?U93~Fe(XgNQ&hIX0`N@f!m#53DE4s^QGQJ+?p1ok+!>hWwhqDE&S7R~Oes!s>_6mI|<0P3RF11Y}HQ2{RcUR%z7^`)M=`#NsZ(~2I{?D-J4nbjn$cBZJ_=${bHd<?$tzwfwfvM!{HE#{I^v+xNYg(*WfOgyHf~9f?R=E#zk9(GBpb!V7Vj^%y9up?ns$|5l%P9Ol+b+qECN)gT{X!&i)l2l!E@68#@>1O<_|t-3!M-hi;x`guIOOpr2<Kg$mdzq*o^_8PQOJ3W@g`-SZ(-rmV&TB@wA%ukMYH^O5`=@kOAfihLcQrLw2$cbZjPfoi%$cE8ybl3vJ{oO@7WIyB!NBSZBuEdxxOxNF*uL}3iC^0zsk2<s{`(iipDCE&ymJ+9Oufl?6%d&Vd=Qc#DohmbUd20j=MVk-&$)1^VM1Yw_4}hW!apcw$nqaKlZqr>O5NJK<MB1U~Rje9bw<u()_R$`#X`8Vm~rw*riFXn8=a1x2RRz(^yPuF_ABD<wTaupYPxnQ=Ik@ea^09mpb4`1C8Veqte8oS$?a&FQyOe*w`OUgDZ`5uEoZAINNffMS66UuW*I5;9EgqaK}Ba;A%B#?VWOEIr+(A!;YlySr0oJN5e=|*l|Dka~+O#kVSHzNZTy21lyu^5i$6BXpPOhre;85*6#9``2*AG+MC$vbFg?0?zK^ZjYg7G0v_zUa>PPD!Ow@2BJ`oqt)T^`r{;U}b=tj1bkVU?h1L-T8A&RYnjUgCog>oTqgSQ^V?A2C`E~Wv)~^$H*wR@!|C>_5vT)>s$<c@hAa-bBjxrcbNK@*mEiL5g;f$bd#$gdl%#(H!L8oqNxAVQTY$`r9(w-%XcfMQWwOherdRDmnxQhAFzA-;8PLH-3#i_z0zei_90B8syK@Z!pS)&!ECRV92!-Nfx;DAOZIv2qYC~&X=1eggODyR^E2{9v>kxdMM87W%@0xLR|PKU+hxB_@~)DGve!nhXRtlG$-)TL(89OWf0?~%<31VHfoy+MHy!MZ$i-5?|>HX2W{8QCvV6}iDXrQD#@i;<HW$xs{xPAA8{g-f#%wb?Jgt$9Ei6bOtQU}EnVD~|uqM`7aU*-bISpRuK$_Y`YutJT_RS82xhDJcBFj<NRt?qv*jvIZajG;=E)XCKTqg{oSeq{;m1jQ-7MJT~6pkCc&o>ybGKx0Ng_IBaFD8tNlig?cXOV=rxavE`7Q=J#sLkwO_+q)<pgL=xyEPT#4^aU3&?@^ZX6tG)7+U72(1ml=nr&SZ4vW;&<LCrOqf3*98dJS5*IPHA>7rOy29&kmVi7@7#_pgJ84yHx~*LX(7rLXD(O`1yF!KJtFOR8D14r?mtMrI|P(iqt~M8@tJL*h6nV)7|bPd;a>Gn#mfC2K8;cp*!W8?^3dlh%Yx{e1mS3-X<j<F2z)8jz}0VXwWcLrPAtbQg)<QE^MG`T<x%0+TPpcsuRpkPB<HYIRg483d67>xfCv8h=BzsA34GOA-O07nPRb8Eq|8Gvdmwef=N)gQzz0Z%Tm0~T^ikAn(DPZl~HaKI}`!ZNYdyt>9E5E9XC)K5ljGMdb0fjv@x-xnw~lx^`&H=3&kmACJ@ASYH!fV$I;{QaRfndqXa`i*>jFERr*|#+~naldCCsK4T91mdM0ia$m?`+56T^dRjee(J>nXr*?!#~&P38_**;IrLh@{X8~(N9+xYx@WhIV^Gh%^A;a!<*l;q20b73jm;T+k}PC!tN6HL(Hg&IG65QB#xj?e%J3<?$r2_)`Us}o8st7m(hj-!)sAGJ}gQhCZp9iQnUx1Tm>zfh$@>_gfnB_<^@G(EM1qqbCazEH(Eoj|5-5*^zkCe9r3I^r^`t?-1&#GyB9%TBSt<~1>l?vE#ha@pyaoDi2NKS9|juAxHv#8Dwn05n5cz-yyy4$5baq-5ENG{bN-DRB{dd3&!sJGIxNn*@_ZKmq2of;&S~%!fL6$Ikd-kKVa2p*HeJDJ_~<!6`p^YD|5;!bNQ~TJo-7I`?MtLG2!4VfO-+eXV`@bdEyX_}klQNn3}Jnu+How1zsHW8z}7qK2iox!CT;c~iQu{M_oST1eY4?E<f?1>8(@-CKOoQybH%O;Sr&x4gHz{p>0pM@j+9XSB%9TBJ8q7w@UnIyeoJElhNt?32%G1a;)grR-9+oLe5I?;eKYoB(xHBo!%d_FGM<5V%{fE!HbVz(A<8Uajx#uI)^$<?d`%kH=PH-u~ZvNgdAi-Fmmf+(z1PEkV+_la{<9Ni}pn#&_y}j=uIR=2ExBNvWjcsf(1Uts+N`6VBy0d6Ro@cKg_C3f(6!jj=iBl<iqAS39?yx%fFAW7Bs-&TG#317mPVv(_6WJO5AY^3IlD+HoCzN(0C!210sTTziMyR{FL&O;PD%97+hK=$UWI6~jfIe}`-JEZ~N*8vOAtm$Rk@lfuP{>`)A_ATb~_5jeq#nMdt%z5jK*l^Z$P>t~AhKmub#IlkFGmL*Bwsh2Aj^YCzsvvma1Y)0yQ&)9PEy`?H(6xnDp0w=JINCrg$dDbrH>?5B$%Z+5uFE9PK-skVmjBD2QP8-`~`lf1Eq)NoW11W@LB_W-S3b81Q#bW(^%wl!*Z?+#&=C(TM**97t>ARkw$%UPmx;Ism38jT$MgC*7=akwKzBUx17|$!^9PF(^Vbt>tx-*6dC=$lpMVGdB=GU=o?(Nd_d=OTc4xLiTIhyvN<0iQb4+{0&JMxfJywur_BX~ok5Zm$MY?R1xfDVp}i2xm!5>!Vvz?=hQmjN_!flNzmut1|uN0u_qi`glCqL;KzbKM+wjE$(&Kp#x4o=B8+bVU0_#^q>+j9I3G4p=4_K6s%ramYMI=BVv*X?Qjuwfzabg^T3?NK&ZHIfEv8_WmYTnJ(!H!BV{HMoDh;>|?H&d%IpKceztA^+ruSlTwd%_ob&)(Ke=Ru4@PVzetl3lxDGW+h&RL^@ZJ_x4KWwRWe(&m@93Cxo?!*)2Vau+{?zSY||dCeB5wwW25yV!wcI%A<DCCda#Rbkw`TfseYQB)_ZZDS9954+}<crvS}7=#MPDOhT@Rbef;+Lxi-ZXNioMRu~?!RN)xHm@ziwfFNL(?lsr?NGOr-j2L;sGq~;?VrH_H2wl_9Q7S(8az;SO-YvkaE#1TDGGJpkuU{(U?p1s8?a*-N_xe2EhGhr{%^EeO)mNr15hz)+A+MtJ2qE7_%Hf>w*qJ}C03t~tS2;kPhL`L}0z?{Yi8R)|~iT0~RV~0{{#^^x`rIb|T=%{fcV~UC^bctN95v=1?+5j&laF;;R2-2|w1h;DXreny(jZtKhB2RgEGAI<%GfWh}PDdn~Bb^H-+8gwg$bF80Kq^8cR7sSnS6__5djw%N^F%OLL}r;RV=+2&yq}c_6GkABSeG?(B+h7CS@4RpL6G~aY5j@o&ka`YW?rK;C3IvBGm$r2{#1HIM_rre3j1_+Sp|o^#iC#Ti{l}XNaBQ(BR>^aD3qCa!d%w6?sJGlnyW-q;j$a#1LL_#R3rfMx&~0XeQ!cABr3A~K=p}Ut=R+^91!&`%3s|5J;JI5mf0gBm<$3U*W<sVm=Ee{YDY8nT8~W5JVs;dT@?tta%ceu7$xLj!wfErkb-utE|QbdSqhkV7b&MD^w1);?e1m7u>x7-Yn_gEzf07DK(r7fin8>jMoB$x%B06XVkkl6_*FPkiy?Q%rfc4|?F2_Zbdl#)p@y+S&tBQh3Q;PkZ4{JOXXoe5Y_Xh{(lCqVmX(!bl^6G`pE%dS4JRk;qUq|kt1nX`lE?k8+gBf@T)UQ<(_ELz7rR(qkT^2Q_nT)7u>s~Ai_;3O_cOWT;Ofj^Sdc`v!2_ACG*`~$zXZwPLHf-W1$I>`oyp#LkY|j_+#~L=f<2-~q?TKmXx&z(jb+NUvnI_+jRP5ZHW2H2tJ_B=UzvP|TWZ@|nPp%7Lz8v=s2fk_ZN(a8<}8PXJ)P@n^w#LF(}{$vL&FFRwc&K1P~NFuxo<O(%x{OQt)6cd0t(%xmYh6H;rLD*$P{)rvYV)cH~KA`0U&??lRy9%8W2cC@{mj-lJ(&SG($_#N6^Eh040)%XpX`#(jcP@0s}KJ0x-Y;08B6ZgR~M7$?cz#6D^4*P29{vls?nR1k|zR2oVhVc0coZA!s*|UgiTt^BpHoSwd)$biOJ(1RxpaojX}W_rZ&ss@VIDlE_0P?b$vhi8f^!_mRWCx<^ThZ87JV$%G_nlnc*%QPF3VmK<gC-q776#h>`{PD+i>G_I{$O_Ec(bUTi{I7m2b0nH*4T9J;!`B}Rs7pBM+lHP%C(#T&xi@JDE>LH$8(pK&w`ckmc(}Hf!QmUas@{w`shhfG*EQ|-}i68KMEd<nV@qYq*AXfrz(8_AmI-!PTT^fjIKx`VJz=)@&p7P&NT5;`2ieSi!ldKCRTkOdDO@X7IHd@rgOh@4s7tK~MmaJtsGVPEU=SXhZ0S>2${?g=z6XBK9@8J6ZBO+b^cRD#kF{D+=A^T3uI;MS`1juVQn%x=x*Tn&&HM4%)xGm%-!eyqBXBgl=3a~9<Udcnd0V9&U1}sLT70N;Pn#yGjq0sP8Uh)t^yVfB1-tv`=w=OLE;GnTpaqD<XBsGi;TIgD`iYk4l5!KP+nyy|-bUzBR>>@?z`JtAfgow1Phe$#J<oILBhChxJez1?_-8%CqejP3P5%J2`E_VY#!J=g&zV!dK|0p0Fqs3%Pe^ZcDWe@lvHyjL_O~Gtd9mi$`y6W(Q6FKAtU<^RiXU15}_+(aq^S+y04P?=YSwu`!1?MejwE3z%v|9ko^GNU%Tmi*=<F9DB(D=yJQu9kh?U2h5oRdss16`e|#k8_VjZ=!ALh-(aX8!!33<pL+k7FKr(j<bkBEb~!eiLYgrZBwh=P8qSuJK^E*yq~I@*%g7rTYU*4wucq<GExCTnJ%ukPH9pxrPe14$jzqqd0YVI2C=iHkzo%;M=xN8v4)-U(B#fLgW18m14t*^q@0{TcZ}t1I*JlDKf$qUiA3H@{02E@=eER20y#<7j;OlKW^<2gx9^IybQO3zeXJ%w_$kDp8nStoyl+JNZY?3>uKS*KOmw5PND?l-v`VVAT;s)Jr2fO#I}VH-?K;Q*PexYo~xFE72b%@PAvL9zHRxbyg1e1SLu_m7anpj29r=a++5Q47&{E*Wek|$wC)j{r-w57$s5<i8hLB38s1>E{}=j^7L)uR%@cNjR1<HJYD)Bv-KCR)+6)x<;bn|lUgmH1A1<W0>mB^m;I$zBrlF!5OduBjJGiGWT_dKu*fsXIvz#eA{|gj>+M(WU;(iXM@&=trqtgfxZ@lh3lGRT~>d}g229{2OakE7lQ3sBM4n&uOK#K7<M@EGWc4ZrBuCoC)7s_3iUzjD)VrEVm3>6%yn$b|U*;*(*^>!S76<fq%$}ExkmBxx_<pq2Pz^<Sp%Pof+WV1}vUx744{=ZRZ<H7iv{)Os_gj3F1t?kX`MMY>35=Ur{T!td(frX<mB|djDlpz<ZuMBytM$3?c33Z{SJ!WCwoFTWmcYD|kO+Ywl6Ud4T^YprY!>?cB%jD;iD%xx-^A*TcVzW~99octRm967C%wh*gYhM09Hy(6xvZaM`ceXyAC&y7Fx>3deuaK<9sIIr)n0(^%P!<-}#DnVX=q6gR1Ty=hEN^_^kl(c*XScN#p;>xNOF?tK4~kxDr$j>r@Ch5Mq7WGiN+9Rjak>9d`iG4=LWA}_%=cg9M}xz;4$khH++YRue59{Ud4vWvui?(B3Yzyo<uuAwS5kNN!}RGv$%yE*Lg!U4Vo`Iulo7%01?mK{I%ujbSJeMP6Vz+6vCU+r5nZuFLbnn|9uPH~-Dh|@BFbo_mE1IJ$YN_Ms##oQ8awr&R`Qv{M&6tjOHxfZn=OQaU*`!QlVDxB<{sS_S^1;Vw@dSRf=V{bYl5WLhzgbq&Y?BZjkjiqmZs^%NX>8!-prU1<*R6Sy_guc7W@EAxV^yRejQbsnIEVMhVOcQwqF_MD;>@&73?0gl3rLiYM;8qs>Dssi+YP3uX}Fyb7;S?(ZjNEmF0WxbP?CuL|#aYTU}#}tB`I4LN=sb3iJm9Any$W`7=>Rl0`aNu0jX&I-j!n2f)qTcJJVLg{9$Ti*398IGgfmBxRc_TJru;2bTe8OrLo)$0%Ha7$MAJODOuu*LKtN3({{mW5)|i1575ZT}1VAx4)jv1D}(N+Y{bb=31PiVH#Y5?=}f}t`YO%y$1r0p_$T;k+V3kk;&WQ>t_!LhOFkZtBDhLn=B05*qO~Vtuqxp%Gf4)XNcz{<A47G3+_e@>>B7G#%et78PjZaACL5KwZ_ohW#t?FoSegf!(O?1<bG4pjK*4$W!s52Q9MXXIk6gGcm-_@`gQSu8bhV|M?)zF5Y9t^zs{TAQ>hrc;Jx>g*gN`b9k=zLlF<0VlfYs5+Xjovtt%A<RW|qL<pQlh?b^1GBCKs}{&Ltp%N~H(e{VRjCYs=yDnI}SuZ{l7?XNx`;+_6=K}2UH4_9O{cbY8WGPw@92WopyDO52NfJwJ}>j38V|CJD7D(1{*!{j^v*4^cnMjM8m;JZN#^}d%14=tr9Vr}I<Y|_Q%7Xwbh{#?+gQ7VSmFXVj+Z@m5v{PcPGH2GHkd+rjL&aJl#Nbmy9;U>U~vOwU47lrvZW(gR~Fr5JM?7{do9k7ln@`%5Q(o&#*W#W$T2)l3h<P0q#zY!=zgT(__oIIe>Y6SM@#j&@A%t+1iHf08GJdKPi%h38yp;jy3eOyVuevBz;h<zxho%1QFc`3nIcC&6A$s<eDKt^H5ozzhtKOb%X<63~wf2tfXpXE;FjS?aC8`FNVR_btHIDnx$Ux>k0?$TQ%9t<@zFnX%Y#~dD&i;om!)9~v5R5SvZ<`)DP6KE4^F~R$cQRQ?z5p*A7*_<CWtyHzneFSG=OY|_4vHJ&;U^PC;eJOH(9}6t^2jYwNi2PM&0=Z}p6uLSXemowq0l!Ihs@c)9bmfbw?2lULBT8?|Tnu9uQP1fyMF@i_1R{^{op@jL09mg}6vuI7#ClSC*Q*6(4%ifzN10lGJW81%1nWp%?o>fhAY0ih*5MtN)i#EhAs1li+WQ@pMQp%~^*HHyryr)|Ejg%KRXp|#jWMkUHiofTTtOZc&>tPe1NahTuK5ZS3$H^u7q`*xL8|xDwXIfvT06mV(<n%dD!^S!m<4%66RJTr|JwXNvueJM&g5xbuYj-P`c|406BuG-yuZ_B2LGvP?4eR~$%7z+7`9b0=0&(B@-Hwf9?1A7k5J5s@B4P2>8EH6PCsW8<Mgr}u5++MJt8iVX9AIik8T65^X|TEv26Twf-rPKQP2O#;>B>PMb9&#|DEp&mFN4h%x`u$rO0j}&G7*3wBqC!r3vub>-!~#olm#N)^lxZvR|s``jlHb(c?kY6cHhDCY)m!`jv(tf7SoQed)?!u7}ww-yx*8fEjh|sUfiUX^r;mvs#w*K+5sST>6tzXJ9njPG=8x{^&DV)1fNy1dWn)T{9`6VU;O02Z<-#VPHc*JB)Gc5TL0l#t`v216a-M4?F}87B<bOi`F+YE4T4IiwDbz+kbloW0`spNy)61UDc5{P&rmtR1Fe~Kdvf2-NvBRX94J@0q8*xG|d+(TB~sSEM-$TNlxgp_e~h=1#7u_`$+F6!)Y}+i9^WXdKuHyKDfWQwM5Caw2(^$Z=An=U|ms!GO-XHj_(>`sjK4ez-G2DdGtpVa-r`=hh0U6f|XyUzTD>|!~5{}tAd{yJ%FOxR?*N)laVCf+We)S1Du#eVt7h<$c{qWG~9?@bU1deoehu~VtiJm9N5Rfd<B8i$Da+r17z)UyICxS3(yvEC+YZX&$0LqtXuRB3>-=Kb}!r8CO!-`U5V#5YBoR&Wzrb|6?Z^Z=LU{ZT6wah!H(}4(I}SQFla9cy+n5HCqXnx?btB^&kG{92WqAR0-6lA3rYm+VdV;POa+pkB<j|~#Nyb^Se#w$23&;<pcQRlh}DrY>TxzY0B7!^dwWaAZQVO>?wsV}5gy>^Et<2BF-vkkltx2c^Kg#oHm_4`=0Hiuf<XTdH%u8he6fKa@RIztU%30SmGlt{Q<{r<KuLhj-E}a++4hi1GFj$26+#|D4UF&)sUvvt@19;lI&A}vfBdYj@F@+$;rA~-fgy4$35f=gN1tQU7J!)N_JOm4Nen(e3B(@y?*T}0MGggH;^EO^wfJ%;7siO1OBbCt1t8zgNpqWR_aivvjjC2hf@P|o+EXXRs}eE%G46Ogt-vQwOM9QJrP$9T&SJ15<Y`e^j6qx7dQ9pLaCo}7<9M~h=(m*G+uJi8X;Bxsj^;;EW18Mj5F>skD&6va2PqtK-`mPq=s~zex|Qbs{zra=Y+GB`iLx@^8SpnZ%sM7Sa0(hr%b-mF8+*c|xJs*aSAM~{`Gfa@nZ5Je^xjvV|JU@(j=bG*)L$k#tXf9UEhCxp;L4l`Xy}HYaHBWZZOd6gi;@D}f_L;;0pjeX=hjOdz*-1hBwDXG%nni%h|Zvx*C%{RTB3!w>yKVy$t9ho;K}iWyuS$NoD0pXBpe@gNS#B6zXC(zQvJP3?WVjJ>kPHcG7sHZ0%9?EI>EU+>mGJf3aM+PE^x(NP3=!@ujFr*AIu}24jnkUjCBy5TepXyUeICdL1!`(+%J~RixwN~JzamPJ84u*DBwN0kOHu|e5}Mp<uZA9qeM^E*s~$B<Eb|Y6;C>1iE~JP8?0k?`H`;fz~%gW*Ep#Ux#_+3LW@+7+J^RU5_LPwg8)`Fty0rZcs<Z!UG=vBx{#66fU@faqjsg;R{U+^*4v?za76?pw<$NHX>~4Dno@~m+3ii6b_=Lr!C}*A3*}&IXyG?KGyxCm?4GB<u}Wt5Cx6F|MD9olI&*sS&Bi=y2AXNb7@m8@6f@XIb8>R(E@lf&EQe_27#5lUM}arGW&6S|<I{#y%|69u3}LqC$?tJav@=6yR~_<=I?Ew(+|MUap(m(($Auj#3PUXXTtNc55;?$Bm$bYv5JXCgD+iiEaWz&V9h>>!tzbATq-9Gln>4sok1b?{-sE4w55rt!ur-<ClEh7#I{Qw`(_O<s2vv6R7=(j8PPDY71TawqmKL?({K4ePx{zh|2RUmQle%48!P%XO2Rr(O^LIU<c4X<>YoWCKf9)OB<yzaH`om13slMP+BL1+8V}j1Mq$`D;6oxrwjVv^NkNuIp%fh;8k*X6}0d2GcD*&=#>8>1ebpcw`k_icg<Q)|Nh%73oYayRofdnWOWSFW#=(+u*+BI@BQG8Sag}l*(oc1ILdemx|fw`{=fnYM#dQ(q=l?rz}xi{FCyas_lQj*;Tfv|g_y`eDdgDS_vx|vc;5d?~aAQ-B#^mE4^;Yu=H(IF!pxSFCZyeJ6}y;9kq&Or`aYv<E%b-`|LGrz;FsG|J8)XgV;neboixY8Q#D>!9%Xe&6JMHv;avQL7b3zhP?0|QEQMH_0k30w|Wp4V#CrvjfZZ!v{#zIYZcR_q-Dl}2SvA~!a+k5=OUUhW>p7PQ6jh8?b5Ce-wmwNK-3>aB++52IOKDg&6(`V&fU(}S6n?%x|-b^4TlutF9n9m%AYOq%N6^n#uwvHH*b43{8%98ZcBOG%3$jW$LkzME^Uj~q(D@w#@B{}enKQ~HT_LPNj=>p1%r`I-h<GPYU|?w9m@FJG&?Ms}bpVQFMaX}iAr4#LA@7aNd)bAz>Iq`t-FmF!(OeKvs?5%%cgT6hqdW*3oMBjI$>jt6pjqC$2NB|XX-#azrcd$(21aBliu9>mCquD=PaL$Je{YAd7lmNxpAkp&t&V@9GyQT|*39!jHck3X;lGrj%WODF;16r@rL8P!T9n%BlkHKH?Qs76A$7`F+`$A62)^UK>;v<gc#_-SNrEkA<mj?q#9<B6~mtsI_iUji)=h&8*R%>WVuw@mmI=Cg3|lfADY1D1o1%=^6v_Tjs|MM+5Y;Wve?@aQ)YItYn-31Do0X7STFynSf{=}Ai;{mgI)!SB1a5d<iDmyEiZ@X-q8q}!=xE-vmvhpKzY;ksevskhWCKEP1rj^>c&fMMJceYOA8sGV#piVHh)7kx}@eiD(QpU9-ktx`}rs{T6Y2;oHu7M`$K(5dnMAN+taU*8h?xV3kppx^+Plf;Qg6?Zf;i3w$)+ln<P#YcunTg4&RqRM@`+Pe&PNlV2O>iQ?OWorv*K9^Z#{J!^1F9MKc<63*t<)4(1pLr;%a?FqPcmT|qt%@FOPg^E9Tri>V+!@In@V@BR;TUjVg+$u7A}Db<0nmrdg$8pvX}N4V-k6VVbK4B*?)Y~jgzx2ki^_APq`#QuQ~QiH^No)CC*!C(*$9;BD1s@h+_-vfY;MrN(NF1%PIuJQo3r>Y5k1g)BF;x%q5X@wd0WpkOgF!!Cd-+6mCrmLL*Pn}T?{%GuX8Q+zU&WlzjvExL^^2SP@AyMhPOm$%$u1CEm*&9G*M4SS!Eu3+t1F0aod0;Bo)4U?%MmDF#npbX(oFleuf$z-nrXLrnA;~Fb4^x>H@2Kdev!tabjCI0rx=z;uR^#J5p`k*re)tBgqmZ(@>t$To7R6{dGCLEn&3|$ElL$#eTG!8T&Rt{#SHzWu(?o+K+tW-N~K$5CA87O&HY_7xH#t@C5VVv0y*e?dCT7b?sp(OnB!3@MD{#*n_DCI9jqg8*80lN<-$8PB4tkGI{Ko!Y%L?FV@W*U%NE{Z;N$q?eqs_BI&OQQ(||FJ-K{QPK7G<$+cP%4k<u?xT%~lUNtuxO_x84OG4qLYvQCaS@dR>DJ5(iKCd&iutAl>2mMlO@bsfh)^x;gSxqa*pQj%ya%vuzGa&`Bd@BG(x8fOftggY(_h>Gy2QtG^7jty*=F-x=tl~mok(R9Qt<{pRG|T%e>uNTT#kRf#MZ4aG+GE6IU#|JA6wptsgWgu3voq8~&3n%qylI(0p;QZCY&b`YOnYrdksiLH#~MnU@twj8g8RKX#eCJS$&*MGb8uNV=TY3QY>`O2UzBIf6%@@&w$|(I<0E5_lCEwR(RWlWhAc<RjlV5g*ZvFGUjC924gO?H{Mwd$LSq%(5ODNZbs(GwG{xEc`cL&7x~BS)=QYjaDe94={2Ij?@Y{oBbshBj9%#$QSn}&8T$%LS=ba4K#W_#6FR5@bWAbBp_e<E3sX|=zDAC+ZkQoU0WgA0l%z3xIsoi81*Ogw`FL?~GC7;(`%Tgq@j{q1Dtrh<f5!aW3#`;8N(kLNTRPU*+cfJ7IT=cSM&jNf>WN8c~VBhs;Rn2&=;j3I8R^;>&x`b0^^Ah>62La`S-osOd?=^sZd%MzecE+jK7q|sBqM8i<TCvYSB?5?%lb3isLRiuaIh41>n0E<X9VkXz5H(YE`Om{J*4#z+u_Qz93^h0zSBM!XFaa=V+;m)yy+IC;LNirYD#{V;WsOC&{}(=~4HzQf;Dspea!kTX2u94msEPnKE3+&g#a>q|g&j`g+QJEm)gL=SX3};7E7l2;Qh9jTw-5`vQZgGLdIACCPLo6>J{nF0@lMcU3bH{)0ni8C$47)?@aV<Ad@oV$=%fI>I!L1JI5$#EAA-UMd-toPP#k=akUXu3D51n$rJd*F_2#`jzj@%rsE3{s(i%e+8Z5D($Y+Y*dLivo$fU21{!d+EHLK^N^s}P`WeteTS^j1?sM}&O6Upq!;LL*OK|03zzCuz%uwXa`uP1s;Pv7XhI*JHy-)5jy+9S}ANXfHe>nXmQvDj)vJDlP)J(e9pNB&T5CdHjQ2;`f!47<5Q-{%C78nLS_H5N!)a5>~)<6*ZWJql&y*c>K_<O7#v>?r;|{I4yQ1Sf`3Y_CDUv`;QWmpT$=EP#y#?vy1IK}Yks&plaXjdK%_wveH<#F-?Y0*@+<nHT$GJz==CfIs(z>H?gIB(y~_&lk5vof)$S;`}?LU5o-3O>Jc6q*;kYHboRbdolbBQ!$=o-+%HJP>t?8lL>hGiNO(J!K7JaQe>O~TyvIwbkJZ}HoO*evSqOCqQvxKccWG5h)+ndeI;cV7-ia^KgJ176pLBPd{FS|*zTT88TgyIB!@QZMmpNfdn_%J(TwQNOkc3v^U+L94q`F}5WspHhQskzcpB8GMnJHNU_eOKTLy^fszFvVuUYhT01uuFhXO^KQ+{`DhJVWnY|F<xt(n49<!1osp(K~}CD&pLww*{DqV*$@uvsY3wF{q$1DzipAB*q?*_5RDfy=0&&Jd0ma9kK1Ym*Gbw(k4!IiQL8qC&P1)K=q%4SpDrj^b&D_eK&K_J$LnEU5+YjI2ouGTMz4S~^mF`T#2YA`9~`=$~J9;8MZh6MV6w2oulzeLGCTZmb2%d=MAwJ`tI<$mC&#09N^DPd%Q&7~>e~OE!DPyGQ+kkKUk^$))Ad+DUkHzn6kmbe~IfJM^H=2TG7C?^rj`{@2Q+9AB~Ka}9E>!`ydqx#W{6LVcPT+)XR;Tl5w56r^Qp^o+%B8b1W1lI4oRR~5SaB8-TQJ1I|wlSakSO4o0(d10~Q^1`)k)3J6`U<FE)j#CiMOL567l$Z#sR;Xw$%tu+<7x%&j{mPEnXc5F(#yO3C`MePfKY<|{%V15KLN0wLWwv}K)`AjbG#yivu%t8_CIP|pX{bC&5Rwu7)8!ALI&s3~9epKbb;yb%*Cjbf>m1mX5dc+*pLMt8VFs5Tl;y78P9|<g_hts0C+zyvJSuPNZxK%?9ZN}(Nx!dDpGx|xbwEW|@r)_r>ew#&@agdrLf8Infst*<rHd5kL|WI7R$z4)$o$IK*L~A{<H^?H<ZvdC@SEnVp|g+ZBG)6W<6i|?)qm_E#jzZ~qJCvA{N2R>hqPoI6`y~>e(C^=QLG@v(-(m6M%eybR_@f@u>8^-DF^SGnQXfUF`ANX5HTzK(uqiSPsMyj&w7euLD`JHey;CR)Bk4|+l7;gXEYkP<QfLE-7OZwtUC4*DMGQTE>N`&jU062$F0Kv9T!b$QBNXe_9PKF#C|#=nzw%*5@tXqOjqQaV0-1rHE^=R>Oqah*$@!vK{fv^;~+h~C(JY2-P3Lt<em{0$L+b@K;dV$nmtY}L+o*<3zm?@Mq*Vf>P+N-TliUvgpR(W<VH3Gr=Y0n@^gm3PzzjANMSI~zf^;aQF@>(>lIU`O}OcXqj{B;<Yits_Fjk>5014Y0cA1_vCR5F1tz|3bU!@3IhJU(g5FD@CZW?oSnN*(;CZojqnObH9I@G@PaxDxwo)hsK6y&FK#7>^|5QaV2NDcvzL^E})Uv&~HUOuumU7U}w8hBuX;Tb!xBAiXbZnl_o%T@>659IAe%z)kfMxxcjz&I03R%U;DZW&BCL%+5G1q^BRRyz$Lh;fmK<XELj!l~Vb|j}4NLM8d@!0puD14=9XeFrkbA7J*-mBKit8g4YC3W3Z=Vu1~W~J+|$w5fpnjfutgCbYMwdBFF=W2#i5p}zmcci6-LBiI*Z?P6!1w%WKb2Zl!x{bRUwd38m4|#DPp)qnFF@OkD5>3J8;u?*hr~gj$aY29t%Ms+#O~F9+%<Adv3&Pf}!G+xPd@f-S8u$WR641kwo)<T;X1qN0l`i$(S|;*<tBR_tU4ZvWqQ}3oC6mV}?B*UjVRW7+!erm&)992=A;}a3RCGpJxmW((uIU!nLKDOQOtu`jR8aD6UuKxqFAlgRnxQhR)TR=v@+gxOs>e%u5a^4~y1c+1($CUzmNal>yz*}dI1|Y4^iB|Z6?<=mwx{&HgC$mMou&89gcyc8)yC8nl|tIF#+SVpXXB8uD|?#VgELNnyCDwNOoNM00fdG+VSGFSE-0$VEg5dvpF>HOmMiJMY8}*4mhT^Dbw~30HO!x@RX3)i?f!e15mwR$0@)+Am;ow33=p|;5Fv}uF$!;-ZBb40oRX-LE`9XO5e+SL;9dYLAFn$I6#(Vk&z$$_=`$uDChlQW#q8iZ$qD``UDX7jE*xF>{W)u>Y3GN&RI+5?UC+DLx`JUU&+(3`Aq|S}Z?`HszbnK>dh52YNE*}a{AAGo<VO;Vn0WvnV;vAh39rGaJasxzrG1XwfjodCb_}kOQP-l>eyf!bDLX<~d#gs&!N+XxA}qAJk_#p1wY246OIi{~y1|)lI9wZHA5Ae@@gg%fNBuGU=@q@zSuT;la%7Ra)W*7Y%k?`ncDh$BRS&0(Q3+pWd(xh-Y}ku=we2yGCz22@W5B9^DLUamp>%-kvWx#qSP#~EG$$IX!^B1&uXfFFAd4k{|IC3boGo6A1fmH{RK4Mx2G4Zl|DlNpI{&@uaeG&&Ifv`tc<WTbJGl)PU>9fyiqC;18-!>Zfbd^}1Szl9GRYp_Zw?F79-`Ks!gm8()o|0{`CSG`2swkoOU@b_4k%@{FE{0s+UR9>m1I9o_eU?ELVdBN;7ZsY?Rs-i&+HY-jhYMv&rKV?GqU7?mkK+)Fq;InCJr=1UK%(DcM@N%GQ4KP?raHXh4m`U7>C{m-JGH^9Ygx1Pvl7>rl)5@`{GoP3nce2fdFH434n+v?eX|;I$aMRn><%(<_+Dm#(jT4!N+sYMjCN$A$RcEL86m>liZc?*bbWq$z*Isj%|T6{EgIGpb3XKh*Zmhd2)ssL*&KKt(F|5@rY%ULa)ZrJMeSh*B<hpb{jZ>5|;Awl=lH>V~y;ZlcT@A9$#VclyVeTcuFOtgIY4N3X4~O19chFHo>aK=>*t)kB1jb_;laRi|ZvJ_W_(-<Ds0e%-IdX*fdp?7~)2GdPzr%G=IA*K7Abv6B5HO8pV0^K8D<Ik&lbP<#ewgjky72{Ln(etESrK94ryy&3smutzkECza`n35Al?1HoX1kOpoF>z!K7h!6xtxsiozyUz?5dZRKfKzZ@^|n6rINhzyUIR}$zYeKnhc8S*W)3}6!MlmC`gXMjU$ivvXOeHmJDF=cXrn=NdRUb<B>rc%jVE*H8#=SU}H(7`>zB{w4?nxKGXy0P%IElwc{!#MT93t3HFPgklhomy^on6o-T!;0z|St+4MTaV(WhEeJ{<{?Q_HIQ*@J`dS@*hSpH=#;}j*~BQaaf)MS6ds&!@%oG@0yWJpjriuaTlY+&0)(85r&ZP&J}HS`KTNm_+SQxWg|Hv?Hgn$>PWc5|_p}WZ{T5RjajUUagvvkNpB@pw>+I+Uly_iLchwpn8$jzu2~+#kZMBUYM)%7t`>3|Sg1PbzYh`jXUx<uka7to0FNv`*H<b3O!?)>c{P_lY34XG3w}lQ*cIPzTv|KN7S7pja0<c#-lcjVitxqTOVg8Lrid}{7`C{<e&2E=lDdCIns~u$V4#|O0&V7I2wySUdIUd{D*r}y!;!w(W_2LC(#+H7UYTqulbfJH+7Hcgn`dXs9PU%UcPJ{`oxWZ2#U?6P68z8}S>Cts-JFLt&B~J<rZy3(-QW~A;#U5fX*DS~_SC?_5Ktq3;iH3!;n$yTttIQZpq^W5Qd`-eru<)?USg!?J4vw&cXyaW<Y>F1r3tCBWfv9k)Gi|rzx(PWBAQH4ZViDchZZy*F0pMgJO7wxvxHfdkv=%%I?zpM;AC1Ku<|pi~q|Mjb8MB#G-uCU(rX$x@_^tyMK%#|zZ3aVnR{nYSulZKPOW?B1+9Kw+HpR#tA2Nd`qni0V#brL(RhLfA)gyKJRx?cu&xgt^yNW{Xetb=2)7)R%X5j|ff+4F_gPv%DL%>_cvp-3@m`ZgaJq8<C&@~}By<)N0L9xfP$)j809W-p1EVX|7L)H*Vm|j=&7Eam8GQj4TyJdGlAv31UoUBak_se#wUsE;YX_hjrBN+e^Xa~KbobT#rKsp4(ppAtk6}G6JSnl<X!t81b@UT~{B0qwO2m2Ud?u)B7N`-{ZAxR8@dgSCo%mkCSDnp=U6B1u5fdqMP@f9&3PhJ&aDiEF?)-H0T`P7)_)Y9~pvs{i1TY6G-dCG%W?3~vw&iFI-F+jJwfOSAB+#)TJc0M-<!wB5{n;r-ipI?fflZe2V1eT|ylRFJ{n)DPbjdUaBW<S$4wgVX#brc;CH1siQ4&V$YqU^{Ga6Ow=2yC_JD?My@Nv7n|AjyqJz$1X~vG4&W!<0}sk=F+5$RE}2qJ{utgC^RjmwJ2KNwvXUkTR+pSdeFznt3%O6k?OAF%wPjxlfq1joKw3cJ@=^LDN?cF<B`OMV3fHA2^NC01Pkkt2ql$P5>kkwL?xO01JBByA?Mw-`(QygkpUz(nOSF@N!aQlh&M6+MCIuz~OA6L0x1<=MnWxI0t*qOR~i#c&LXkL`0_rj^6*(uv4KMO_~}6;2$Utu9n%OOa!ewHkP%FfgZVz#ck*lvt#DEx@|)ZtxEo;*@3svbx?!r$>VpxwyJVvtJ;=Jz_;9~SVZ1$pq0o^Pewjt3_(G7x-CsZ>pOLC=9-t6GyrT8Q)S^5JeI?-z*o<&t*Za8c4fzHs|(~8wQC9VRGKCzhB@C>^AHLE6Js@{-oC!Y-QYj`{>7@84w^Ib6Y4RGd<=Ik^_<{W5u*vY%LLlW@%il6bOSfg&eLyz?t{P&dp5bP6xze{s8{tuv{sLk&X>Aw))RG5Ay1hjrQ5Z~&H|VH*4U(t4dmz0M!~r=NGN)s6f*Qjud%w07F0H%d`!KG;1(62*CCW!)zF@;QM>>R$;E;fn%WV*xNio*oGI514~33B6DSOlll5U>lS~pwiu-h<O#f_f0vL-A(fL&!91z%Sg-(wLnJJ7hwQrn+hkJ%ZHdyG$^_@Ugo8E5n;PiDt#x)x#m<x)(Hf789tFy1L`k+5WE^{Iu;KXCSG=|s<;*#WxI%x<-ujk3k4dLyRYF_*=CL+qhzGy@vjGqZ#wFpy+R4y~?HQG083p8(0$h5F_KnUt9LT=}|0kq-w{3jtX*y`N8deuI>BQe=^qy~Gkn)o!d-L}k{v$jcha34b{ksvyZ|HMi6x;XKUhR>OD{)1Zt`!S@JS?0?*rs$@tPAO#ye(gxyLf@NV#$?PT+?q333=++MnW9ETFMBJW!0V!9>=_k`ueX_Ku;puV57+4~+B3#>EpQUJnP~YXb2fHv_&KXIBRlV)sPb#@SB8S1QdTPmI{d+PE5|kXkLW={hD0BaJCE_1yq}0Z!q<-B?esL*Rh}P7zXba>_O*Ww1iyz-IRZ>;l!Fz~rsc;m(XV}|K1g+|@8gzdUpXQHpI-K@Wwa}@WfQ9|MUZO%oXmPtLJHsR%XL@-E~$!WG$KSmG-&?QPKSY!O`{eu0ujwi>EBz#K4-&;9w{z^85e;cq|l#<W<@`l{)KeW%lz`~R*o-1+eH}RP<fX}PA;cnT=xbfHC2p5V{9S`_w<USWZ#}~`Q*MAry=2VcWPIW<DlwBOQb5ry=|IlcADt#LPeO8Wh3<i32D7o7ZVR1`qm)P6Wv2=BjfT!#}$e`f-xRIosX9?V|p@~EYZEC$4er`L7Mk>k9&OLF$>Q#hlm6p7&F4{*rP~-1MJDLF?0%wP#nu#Cm$qc@G{(EEL@^!xuxD~771rknWCg;l>}@89{P`s2mHx2ZR{DCe2P(_7&h}$JoQu%Z5@yVmU(UhPQPf$l(9yevgnJtx&c&ygrF#igkRk3hgS#n!p~B;8cSv`F2NEUZ0U6_gnDpVN$f@6n?1jZpf3!lnCTO!Q>}YC6Kg8CjuMk>rnCVSt5UjCf_&~oX+xTdeTe%2#0e<+-R_UvgmRv8v>$;F%Xb#`;i;Ssr1GIO$c+To;d^+9ZPL}sJW25c+*ut(U`BwbOAZj}zjFepv(X3<g0Qoaa;vPCg@d2Oib_<8d9Kdk;!UAOYZUowCLtvua6HBLn@>S}=;xrFItVZoylZtlllfZT0@4~bF1}?CcJlBh3WAqMcb$w26l|$n4T|<x<yM9TnpcTT+q#N9957q$5B@nVOby!oeJzms`U2g2To!(4;z~saw;-%iWiM1GJ@bGN^45`vAT6V^f0M!5hR*mS0N%DJ+l*#VvEV6a$MjNs<C$`;+wYEv?vDBlN9T@%|M93<-Mq1TzDj=y&O;a!Y^URHkTgPJgIuUK2M`$KwVW$QXdS4vue5s^cr^qV`RxRuw&!OO{AS!&c?+)zAJeJ#9=21Y(Ua9$J}UcEg=a&a4nz7s_2d<4NO658sv<J037hJk?K9K|H9k99=k#bXgre7b*i*4cz>Gb1XEQU+@*25k`X+i*oDc>Rmv17!pePH}u3Q{6ZG5qA-ZGFcHqR1eV8d^L!ky40$zES0+JKg1)=&P#>;RC0*%Ma5tW|7H{W-cWMK+TsX~k#2TM3v0{#2Pc-U(pCqJ`ldP(OV#tswax-xbDgIyfkE`E3hdH4*z%Mt(to0*Fmp*rX^_4B%wZ%guYsx3;{<=xPq4A7H@SK7^w#4`!|(>zd{!&LFS2B{sWYDNh$MgEavu=n4(UZkHE)o5H}{2WTi`92Qg15Cl{5N75)J+#)MuX3<=V^SV;>Yp!*RaXx4^Xq7Uy4o%#WT21p-B$^@c-Ns?L{~6^IJ=u7$zfy@25%#{G&zF*P6V6#A$}Du2q&f;w8<P*XILX}qyfKq|@#c9rp-%JVvgR3aA}Rd!3_6k-({%p;j~r2dST)a5_tal#%Ir{e5@y11htSjl?-`TYA&l1+E%y(ws^?oME2e`zrQ6(EIi}kw7a1wsF}+-{dPG#NZ7_?jSY54J;ra4oh0()dzA`LqH&?~|0!aH-tpkCpj!I@Aar1^Zv^iP)y72)?eJ3p2sf7ha^?};{NTtkO&|sF^Z$;^-UX8)r-6Sf}c561~2@`XPj=3x1zB|B4yfJ5#n6n>l8jhQ7xk$x9|8@5A0GI;5eT|`|DwS<vxx+PZ4oSFX4ijsPu@$h>re)}1*^=gc<n9;^#c_w$y3E&Vlc^ta_9#^eiMh#VZ!C8}@W)zMOgL>DF>*9L$k#?fY0K(q;7&5L5v-1bEG1$u4XLRVg%_z)`DysJnKV@y2X}az2?{P2FXVW3L-hi0Jk-=|iqb9qQ$1|b`k<(0XEVox%i#ut5k{IPXmu$$3|5sZYt05(!+DHgok~Nh*=00JXZB4eg*IdFIx`$wj5QaiWo>qLejckl+5g6-0aok3lQ}Pu6T9vHMDMDC8XNgbDkcMYmN|5nQX)j_?G3>Upok%b$uel+-zoNlx!E@YSia%@)9YUUDL-~t+cmqXpk;-C-%*{uWd5bbM4}+*$oC5ZL@YWX0on9SY|;w3ILB#Lk<+3qj$lgupwuWiE7RGFb^>|~d$t;q*s1;MU^i~k@$?(|X>*ikxG=SME2_2}wG~iX{dHulOeJ6p-}tYIP|pQHNM}6mNcs;-mw~X>|9Jqia+J-4(`YZ}VU#A6to2!`Stff!GYNC}OL`|<{d*3@$X;sj)(4T_2V@4w^I@Ocp>CgbJHn00SX)moZgAx=jMsmRnPW9vVzvA6-N3T1tF36=;esQA;x!-NbiiUVO$|V^?ho|a<7ekHHa{~#2&ARf{Hu_SzdL~xBJnbB-rs<ww)Ji*E)gp@UDW!#PlpyBA_~y_m+e1KhRT<pa}1WGe)wgm={jH$!3{d&)yNh}bgK^$oICbEM|C(2*<=o~Er!kJ!rV|ayH=T=I&rk+^hnXEt1?4!xyoCw9*gXzzUX6C*B=_=+3~w%u#$Z(uxkOI&;iluP4x+^7Ne<VkEPzG((Wc8lLWpTCYp${1MW;yTvK8~QB(Sowb`s!dfql;jVZKVW3851h--qOfI7En05@F4UB!ChBHfDD(f3diT<4rvAPa6&Iey#)N|VOB*uXo8DoRXl(e<jvR4{plIwPZ>Vp(N<qYyn1!AzPD4?a2qtFJ(@?G^f*k(|UURgkfQ3StMjgo4SlNw|=vxT>M*p@9ZaUx^HO<ya1Ej-|9wxs?9oP)v{GJzkT$L-EADfWjtNU^(fkn)r?oIlc?JL~zBSK#Uaw9_;@Ci^CP0hwz=YZ}&g(A_StA-TH1eOa1+{k%4(>f>-K4&ufj$;P*WRb0zc<sr4D!ONwjZ%3#?BzN&=C>^SVpo|PH4p>B_rQRj?)!m^~Rq#3k<64x&HS~5KiO%p1%sCr~|B-$w7a<YXwfT1*?;;hD+e$_&pQ?5KAoSAwgw4Wll4waW%=Lpgn!O^|vqsoOHjztSvSGq+Ji|;kna1^YI7=~J-tVTB-z8S%gGP;2Yy<}S~Rp+5Pag1YxTZ{Q(FfhmVDi+pI{|^AcA3FBg2&=uSQ~FiFL-lhgJ!!c$^X(y~HbU=%@(j*tMifw~cVtm&*6m6=8tOs<=a}Efm1JrvKnD3v0sFJ!&0u_#t!-R=Z}vY~5{Eilk%iP`?7b4cKAbgLwtRBq{W;$_^Dk1yK_F^?7Wi$(>{aETKPfoO`PELUFMV%5`akV%bhYW$PGzkq^48LO>!RZ1B0AX3_d%ANwz~qy*_I8It;esgRzQNsrJQPRT=Jd^+S3PvSZvVbxanV37)Gla)tsebJIBvk)ip?}j|M!I#hF7q9x&oIiro6Jm(^oQx}e1B+Iys=L4=W<upx@<+a9_zr~ajI!IA4lt3qz7-3E)xuMJa9*4rylfV@y<^dUeN)DT$#8U^{l`Ln?Vrq_Zl$|BVO%o7Er4i7v)>9pG!+l<j+4sU{V$S_0y15m~wO^F}$_;nT>!T6FMN_ql)NWD2D0SdD-md6u#@&OXoDUXL!C>uK)hEi_VKJz8<W6^h4?Syp7NT92s70HTrfSVDd3D2s%UTN!>`%zK63H`RWWh#<7ow@Vrh~^qA;o*3qa7#yuWhiD(aL@2}x5UO2OLveG9^wa8j8aI{@rH_sQldJ+29CrHCfOV5ib<^issBvO9wlfTT!HMp|LN`+8l)Ik)8~-8HNl03cv0eMc1Bg@j5%A<VVl{JsGcpvj;egT%+I?vmlt-(&AWg9ILkIQ(1EZfX;+y($?kaG0Of(TxRdIj9LlgI5#{JK0VtJ`1kWh9rJ&C?0~CM+5V|K-cT2Ig%Q|ZvJQL%_PhoD^zT%YR*ppNMHd<$?SRtQ}!1cix1PT7-&ex2a3=SFX1aMmTQ;RG#GYBbJtbIM$-=)M5WuJ__kaZyJ*Rz2pliA#pA@S4hwYFX%9fnuf!&7V4VrHlCcBqdGTtqQNCPxvt`8!T!&(RC%E#GYMH>VUHW&r^OBo$s4<VGdO_U!Ui(YnY75CProkGC$coLd(gC{M*0PtuF!I{aYu%c@|}e2Qd%j4!qbw<ChzHiQaaW)%#__1!cToiaFD=Pk`c{GRucT|VedNAx8}v!@vLnzJ1-A3yx(%xa<q&W|(r*}uu>QejLRYDNOg+j2)OQVv$ohOkPjj39+T&!D6uw+PZDw0^<~^JxI@uSo*Koc7p`gy>}~%5`{jDjdRe(qOhL&jyhNQg6H#me1ngVex-MB%Vk0gpSY)QABnz5A`l8sl5pwQYt|zN@_5_pT+`EC{lq&TOT(A1YsHIZwDs_Od(>DUXqd`=R=^53+Evl3!L04Qw`dh2kv$t^a%MGic9fmn3I{>8GQ?M;K$g&$QTM592^Og#&ZC}0o3SSgEH0{A`38c-LVYf#EI$vDL*||^jD>&IHV{tK-K>%60uX9M?kF{fdGw-fo}i<q~Th{SEK}37?19tFg{io^GQIUwzJQ-^fFJ{o^D3K%B63)i~d;-v3+A)H~JO{uL-~r@RevO6h%jIK!vwBW%W36S;`v~5O#LxQ;X<rDE0de8G<G9RYVM!XZjZslkej0k_y!a%E}@zV-ik?c0Cg7)3OI9RQ63UHcPfm3|Tpg2#5|g+*UdJiBta<drBXSB#d=2ai*kJ8H^zsItWGvOE{QK{HZyTaps0T!UuV>e@G;UIaV{UIo8!t?I0YaV7j9~dy)HvQo)smZcb7>F`EQ>$hhAPzp6U>J^Pw&;9LP+eMRt273NCV4a2oEdpksf9Pgi4`V?pFUKy?xhIF=4ZH546am9ResI)?kS?tlqVweiH*0dphnjxnRvnMuXGn){x9xm)1qOx06nrDIw$ef8ZKag3B{QG}BxTr$8s4$BC=8e*L;CziT(&jD2;C_&u+8()NQV;ZoX=B<=#iG8Ow<s=hOWuJRSi$=n8O71lWpS1ttwwzw6d>zpIUPabycF?Ie**k~jp(@%1)$8v6ocU+96cMmC=4RKQ=%>L>B-?Wl3($fYMMy*osh4Y+*<<t=U`=BQX-s)`N5rm@vsEPh3Fe#yr>vojq^wW4p1ZZf$N?W$%GYRPMz)KYmXkXFLTyl<SHD$LcF;ozgx@18%LCwNDY1>$N}6taQ04@j<2Mi7eN`3?mSFc@9Qaipbp$T%8?M?eaVOGoG$KXb;mNUeqtOqishHgIh5T<QOlAoUIhgQk={2WKzkQ<m>RRk+65Zd+=hrhZDfRpjU$3~eA~O@oEdxM4mX`%MTdIX44%=ya<7V~qy<2}brFH69129EDOsJD@zAsDF`2FtZ$nm0zICE81W;(M^mvvJZ#<exvVVHEtz;|lWkxI!rpF3XiG2Uuyx`moWV1edL{RSTbY>0{Ns3oHzEWE+Yl!LdaZX&+2s3+&vGM}N#GnpzIeSM?jP>aNBkzt`YP*N!pAqkO_<HrpR8*tc9$Hf$6xjsE$RKf}2WsW|)e60?kHTx~nlkM3t`8iOqsXZkMW+hH^<|U*aCeWacZif0Z1}|R-fp}sxP+K6ghg9No7K|c9vH;WoxCzd0X6;}A#6-s6_Ep|qeglPBoEgqTZ#x?_O3=heh@PxfGFG3T(5BCVs?X7BG8NgPbN?o@ggoqscg74{gxemyvA6R3lVdlKW+@5k!$r;<Od7ee@{O-`hH8|P_deEgoEBakLG;1$CeePde^TcGFk^f@Me|7cnK{fY}n-|+Hk^}__25*{Ie{O^xuzjsBqk$()WnjWZ;x^tO#f9?D2ahVo~{_J;y@Uh`Nj=Nt>1GMKaUtn1&@K<_EYmUKV(Xzl%X!CT8AY!}$YEhe4xSg;a*$7sc>i&|*%z=WwXm9yv+>{dXv-YM>3Azro$x1@4M+3hD@<c|}ri0Vd$e&kFdlxylP4H2ygB+4l~6)#2@}xN*cp=i~492lg6k4&w?f2E2(Gsq{4q!w9qU6aWVTG6ERf?aJ`Uehcl?kSEVjeE?%8O`eNBk=_@LFq4;6dRZqK)BdDe4PFS1Oohm_d<!MI`m9%82h3KOHXlPPsXo`12e$nI5SU3<{0H#kZ&*$GCHlCqKc5disZXIbTKO<F5;<m(lu5r2F(JaHFG#0bCnwoYH=HZ@Q`NE}ma)}wv-`&<KDYYjCBnFU(it{ixpe<hWvS@U1nd*08j!TFR2Mj?Q}SRg<@W-NG}Z=sZUHCH_S;G?ig#|8_fSO~8d4MiiZ;S|1B`(E`e-$5_nb*m+--{O4wEpZMAh=(CpTSv;40k3iP4_jjLEkZ`7U7vzWM6>7tWw;Ie&JPj}tl;2#vT7b(+t81&SSut_uD&BwPplMLdLnoa8q$Z&aQ($g!%6@j96h92y%<v|k~Tl_vsi&YV<O74NA`uknL%!WEis3|Ip+hPWXI%JEx<tRb1IsAlBQ+@tMx!a!v6)S`~`cb#_t6DW}Nj1j^V>Q)w`E9z2O(Vzj;FEc`xURJ_wsQ$d#J|8m>cE0IqYrU2Z=<h~ZfUL75jUiH=E>O&LKGls>$EHdx-gET1*$k}zy-hQ4WmdeMVxas1NL)u&->sS<y@sFlumQin6kN>m{%|HV9;={rbCj5$ArfMn?Zp)+a_L_7no6|3>W`f94>h7u+gM4OrU09J38)s3NRsJOa!1D_nvZ-g2})wPM!9jJ6&l76VAlfYgb~{NXrSFq0$`z0!FBw!Nb3>OI~zDO_W6~-P{cl{{U3p5$m;m=iO`<A%y&~a?^z9i^y1yfceSa~7IPOeAb|YpVJ3K=a!$5?y#GtvE($4hKLwf)MnsUDb*CGuxbk<SLlGRQs>bQt$I28F-b49NlSA5Dk!0jM;xFtDHUq@Kp|Ge9g1`MP8P+Tld4Q}B@xercc@N{et=|-Vv_S*7zd|tUCZPSb-~yOM(8Oq-YH1L{leyGqjWk(1(A0W#`Qtwsk&6vS(6|#`=55fN0#=kH8PgHR?1a9_<hqKzK0FVcOu&jI9ac1GGn$buAYqIi1}eCF2(WIs=F?BU%S}|d>F*|4CXjsn&Kx9KGKymN<#g(*LRRdibn3M99FI1sN&~lL=zQsx(}2Bk?3}4ZT|p&x`+GUQFP`BVM--K2IBF8)Xs8-iXkfZjsjVMaK~5+Zze|vHu&t6r53__^f%1uk)x2*u{zYh{{{)SMt)qaIRj;axrK)Nkox$M_!4CY*USjPEMq@5utwkeF-sr=Abz$Yr6H*1BB7BvHpj*?EV70Tv1Og~GYfrxa1}3=6yB*@)ptnlV-<LB+A52*_4FH`dC<>g|bb8?NA~O=(64ilF0Oqd+=g5JJ#G!UBxwAsbU4?Zy7;1bx7x68-`&!Bk4@iZ^lGdCCFt;us_5~a$JU3Fz@1|D29>ateJ-{%TY(p@lZEJZr2b_wYV^{Lcy3aESBL|3+wyHcnPvO1I;zY3rXx#WSDP0LdCD04J-s!5M@K&{2XjV4qN_2P!R<^G7Qg+szTliCLL8}i^SycR@Z&sBorLdZG`Cnmd1fot$6RlCmSSvmjo?s&oiwgA(aZW-jaWm1~Kgvt*K|t96b7s<=Yoipnc!NfDyAiuWr`0T7J=~1$4brbm=>~#YRHIQ%KP0*IxCzjzu(^H$<wqL$a>J?LfEKGvm&1RIWgT>NTke0^1+%Tb$l+(E$#Ra9u0kuJ3g&=@dqJ;wf(q_yuj%B!a|XK}-3E!wy5vIIHSf~uZ`N-E#Ot>X;b3;}$~uLZxX;%==LMdqz*N+7KYR4ImplsIBu!~e&k~Lz7Snoh^E((@ffHmJW^2@+WR1$s2FM0zDZ-u^06?nMP~tB5L&MAUmlQ<fWO9u4?|NRmbHq2tyPJp+Ij(rCOl5T8pDKZZ^hIKiGU~?{VVwiW>Mn&K;^#k;X$+8uUK>Z%c1Nd88OC?F7C-p@z7yG{pI(<6+oY0QB8tHzG~g<F%hZYj?QUqY!yZgmH|h~G1PC26ZzcUlSOMH<O3**trg1&8<s1S8>>&6bJR|%J+YPyT!4#n~7bgM<>P7m4IUzy!0~k(9$YSwbcmIs0DP!RTk#Mx|)dCtTdN71Fv`;W!*!;kbpPt}Gn<S-)Hwu~ee$7>jV{+$8al9mbbIT34_ZKL52U9^5Ll*6z;kj~=Q%3ozYLz(YuT7Pqvn@ex5d*T{kpm)N;%IsTa-iA@O<tz4D6y3e9wB%J(LoBM_EuP1XJ*?!wxUR0!PR&=soKnC?G88<yL^%;%TnAqmHq4TW^AE|0AA)Kz$uaZ|36;fJ;I>9h`?xw3fw>=R0iqN308Be8rN#Os?D`1gWz`*s!?(Nl85_67-np`enjIa5;2WRez{y+sO4-$bByH-2B<Hg@_7_Mx+7loA?coUB{@ArTa(~X;(F6@^XX*CZ;?V$@5sfsJBoBD)J*EdnQ*dScL$u3Bh!+qF@yc3{SXHCjK`h4bL+i28^;+pQ74cAV&3ge<E+L7r)Q;;uweGqb()lJcvH7i=hyzt<9E|cttd?}wfy59NvY>GX-rHyBo6}vriEB5Gb#C&c(g|Sr`r-BIKoNe6%1SNY+N*>HhDS9&a$Ypqs%3*#UfBpBA%tiT$ZcoiT}-e^d{cGG1=BQW3p$+iVmD(^fHdwoEc{rnuAIIvaIRYDpf>?_Fg#bdl`aTy8Lfj(}r;K-Rnw@I~NpXukwY^YS>iZ)7eWt_GivUtda-upY9X2&!JCB7s6EE<Uy%;W_1G;pwF*>3N`OvciVxYaR4NJhXJNmj7vBq!w7O_xT@)>5xhy!Rfl)~)oKftCjBIVUPO_ol4Ty^5yJ)KMR?vhmL}_MPW}|Ze+{keC$3%+>H-v6441Fv<&<4zz4Fbk74C)YCy}tz)^S|&Jxydk#Gq+#bkaZ$=~!YziKoR8b0oJtYuvso2b7-)Nqjbhv=UbFQscg>oU$4eue`E|t(A%~X5XcRad0%L9h<srklZWa_wCM$fPul@t*P|s)Q(z{%>y2jPAIE6mwQzzi5L`o$-?JZ3-Jmv$+z;AJsAZ3#OtOp_|7zngIGNG9e|L;(mrd8FRCeFHOLziT`wyaPer2T&f^onLuTzE9|f1Cdyq~w-l4_d{fV{>)E+oV{80r}oQSU#0fc%?+SEw#osRgLAb-0riRNgUGJ%%QV@;t6;-?A;v~0#-xOftfVh7hh9~vIC{Fs+bO{QiyxrZ*~#Qp)~YU~&V=65(mlkv9vsf0jf))OqK`@8zWtcL_oo|k?TAwW0r>5bX}oVvS|=lia@)p?ylcd(;(*>{u<5}8%?o$SQcvgATluI{w$lY&eWV%+R9*w@V!+iw%Gv<c3LheOPv7Iz--kg0rzZ2ZWVxjI;NQeK_?o?@?vnL+x#9>UOWNKzM+alh5M2dQH#uO4<E86m7XO}Ny=&V_g{v?d*eb4Mn6haHCX3uEH%{zkYGVNEXqYSiVUrcdMCLe6>Y#f^7-nY+63&I?+=WnPgeO^QFk8^RCbo<tBCJG-j<k2gb_19ni5D$<z4aHO|;SE^94lbn)3`>tQlQvK>2Gl5|@oMe<qC5sG>WgOVWmqIKCqfyLD#O~I^Hc|URCC1&_Ubm`C6i~n{cbb2rOjeh&?GNJrtUfnA@Teae8975zK13ybiZhWLJb+O!p;7^5ZUCNEV;EFCT78M907E-96{C_MiP6u=S;D=>y5w1-TQ{m>))HuaQ4U^b^QYnkf?Az!`r$F2i2U<`H6cR+0YUgqROS6Z+7*cN4VP}5!==T~6Py?4g8i)Oy5+|)w>8wl4FA}RwH5Q9#L=cy8~vejlt!p(ev3x2ie1mNnyjWc(bS+1ub!sctY*wPdk-hZx+_G^rW9o2RyME;wN0+6nD?B=Si8azj!Dt6F2MmgXzvupCHyJt_X3$?0;hqZ^$3nyWn!WXMM>Y~cI6k^SQoo4pYt<dE2H2~NXuUgwhqI11LTREUu%1nWrI+@%#a@bgR4@QCl$=}@BqoaQ7|z;{m!8ws?LbJ>N#02P+#&WokVLpbptnk2mcWIm^PHs^|Co<UivCBKF8ln3AX6nq|Ud=fS^`4SSW21F>ine8La`OIq0Wzbh2M1eGp#c?a9Dgj*7jUYQ{mPJmmNAZs@#!n>e~xtjk;Q=1k4C=u`L<YMw}HhbJ5Vi6i3Y4_E7bdu-&`Yu%U<%_1M#AziYfgd{|I_LfnTrI><h&9E9ic=4i#7(8n4MR#EcrJFyv2W|>+_-($yuM@p<?0b#5C8gkSBDw6NeO~iHyc@UpF!;E+vbhD<yCt$yw(<eO!w1*nwc3bfK`HStI)}b?zDN^Y6KnY;XC5<@c!>wmPXF5$THJ^atvW=iYYcLN8@>|^fCbumK)ot-s;+1)8Pw^#^=q%|Gh5{ewc70-lCq|?y9x(WGRVPt(P9PbGz5@R2Ta9fRVxVlr>u5fG_Sl`h4*ej-{?$Mx#dZ+?^>tWjNwzuski0?S7i?it)FqUzKb3m46QaPU0tSj28U4V)zSE?zX<k9^pH*mg|(3ALd#!e)#fQbAEDR|@q6XxDv;$LtA?JSWrh=EZF`9Z;fw46m~x4@zIztCMbB*$t=vljjsPZEc7;Z3c2wq5pD^gBYq}qfk`9cfc1*iT9V`_DtLNegi$+|du+BV|CN(G@2>Nlgma>|%MIf5zk}moNIt+x9Oh6b##PgxM)LCebat5}-F$>S|Jx6XP8WtuI)do6CznVYCp!++#+W&hRsE_H-B_bh;wWF%gBbA=eRraTW9P1lmsevIL`+TnK2-?*@VA<A#hQ1gg{j!+SBbO<S4ml8qiZ*$^;zDb~n(8QNW2flU4jQFfobj)v#0uiR&h?Uk{dLAnRRJ5*1WEA`NQCCqvT~9Hwt}tNzR#mvSrZjU=BO^Ff%E}vjXJq~E_@qR_9F**$1wna*AScO;bTo0Uw^2eQL%G`+nwd#(5w(Xb(Xj;&Iv(u6wpW*1^4pBE9GBnnglG>H#n6dwoX#dfFerMkoxiW8x>Tevw`l$d|y+c7?Ma6&HGW}uVMHdK|Tk#4LTaE{t)0vjf9UbdZvo8uSmc>@77;`uLDPM2aj{QYp5ka<-)a*6PVM@U}qA16TpF(b3jjH6Td+9l{!6EkOMq3cHDPtcPH+Zuzmv+rlE94Nio&(_rcs@ktrR@Xk6lZp)VB)#bbD@f9^D=VF=bQDno8%=(m@-nuG_ut?n3HkgJdLi11&z@s^SF0nYhq&{h?k11!qL=SC4CkfY^nmDmI;x7TSj(}eLUM!QYzQl6}|VpiaRnX#I%?#c76EK9m*Ws`IQWxTLBL0mlws$f-&EFcIVJWK6u<yBk;(wd-_<l_Es*mH39dA<jBfv?pul1>(&me`1!043^oOSqUp*W<w&#3nTa?e!~r&D4?ZXm8Ty=8w>((nD?79!m#bD_B^w2~zd%C_?c&?(r@k4J^&pVh3?<u}J0l5OHXozD0;L2H?{DSD+(Vvta)Fw7ceagF&KSmJFt(CPZEF)j6<R@yd?dWwFx}=Gh7?URF<Bg$gsn-1LQ_H3E29DX=x+7UTMd1ByG#RH8`CcC}oA7foLnw<yu5)mLP+V4OMS+^Y*440qV~E?&SrSvhu}BT>n})W`gb0}oL}DrPFEz=to7tZb5#t`IAgOG}NARk&EVamnCFIsC1jo{F3yEj8;G7!EoACc4Mxo*c6pC_`?odob{{&@AF&#KUG}&b#!$<cOV^|JCihe0z1?Be4CUf0Pm=HW(-4hKz^fidW@FVSZ4UIk{g=5l|sZtPe0HBsl})7d{_=xqy56sr+Be(8LzV4^1ssi9t);)-PjaJrnQnqt;ozIFN7y>h)lZZ+r)T+Tg6b*GHDpOyh1w?8k0)br<qUP1{jtadyo<@0im|K@N*~aSrlPfoF4$r){VIgiEjlOUE=mN=!XuWS;>-O&_IsQ2=o+)Gz1uW`axD-g!~O6(&SxfJpu5k(XRidl4GOK3*vl8UAq(8ngiux0Skr8pbLE7<0UV&W}zhsjHVVr|`8}x0NF?DOo26x4TQq8Vfi%L8Hl30|AT~!*Mu*cDYp$*(?S^gIF%rsF&`UKb8Wa$Sjc*-?ycYGYja2vU_>~o!0)0;=(JjvW0mN$34h(HW+FddcNatcim*gD`RfyGikD7ysf&C<Lo&-9I1VsJFC>mJ?~{Qf<G6CI|_~Q-0Q`<NV>beJOiA>^|V#b$54iGbQIO#B;&%YcsNmomjo+>Ao*7kxQQ&gNNg7~8ZN6AbXD&j9WA;BW-4S998ul{mZvNRJIk8<8%(g28(<gSU&w4RfVA4)*wK;Dr^0?xtCzc^Ow#y^_5+BBg1BAszjj-s$@Xt>L(am-8-zk{iWh(L5>Ko+Z>mu=>~QxI{a1UGcmZ&{1^jLyC9XuWxQvcV=GV_L7O4pnXecEisH-s<WU*M+b}+M&JAFh|2LR^NboOGRifhF>I;O?fAC@-^KPCM@v*C0F794}H5>;Y{XFVEn-RXfW3|;gsxTp?dBV4EaGtwYIX7hm1dL7;%`bx+}wtY+ouLNF0*)rnijC4U3SxWC|vnhPU)B!f=G;`bYl_ZM3{ZvW^bfp3R_8Ls!K=K{zBVs+j7U;imD^wrI=lA;{Mk3r`1Ckx~F5iA=-JmC~I0gFRWQqyFiZIj1OEGQVpxYU<KN23i3^K+Xp15p|SPLd-{3FZa%R-(50-dOv5cvi3Gd^pY;*=vXxG|)|wO0Qi%q8~oL45ziC=J)2EW40NikM$BNX{X!X2{p5Eh86<dt1sq2+cp;6?hGvx);U`9^-r<gfQL6PS}UQ|8qeloOXKV!?L;S6{-1s_;Si~c{g9OX*GnA7Uqr~2cLY%c7zze{22~ck4X;`fL9=AsO6y(xSkVJ6N<Zjs9xbuh{&@8W3Z97rOtKwzE@t6So&<+BtN}|f1q^euw`yV=wME;109$qm|_ERhvFc3Rtp>1-axH)A-RpNZEBg>UiJjvBiKoqjS2Q62r=yX2&|)^$MArj--{&KN#3VtI>(O!XlJ4V8+iQ37X%S?&1s0Ccf(ZpEP@zO>l8nP-;j%N7m|Vr{ooNN5e0YzbSUD9KTP+0;7X+&hE{_d6&O*&+LB(63F}@?Gq(~GBHLI<R<$AkahLv&8sN_4vMmEiz|tj6w3w7GNQ&KT0Cjv9gAY7mm4=1XVnK;Jp({)0>1BTLxYkGRYx@xXO8m5&2=*cLZpz7YA+Vr9Y8eaBKcuygygwqO*8_c_=ke*UxF-V1y7o*jRFB2;@2*9n#3L}p1j*Lc4_V`WqkXB<q|8?{$P4t<Rg<J*&<W@hr=;!861m?Eb+B5t;9GyvVU$y=aK_Um4oXSZ<oC?ZyMnmehIgoik$n3*xtM4E$!`FFzjU_Dl1EDs;0P)r_d`u@2CTD$SHhbqMA`}~DAWT5G!hm*Y&jdC6b#TorRN>Lo58K@WoME5@+5)&GaLz%W`D6FBQ_A#;S94Ihl(l=WpMc^39AlIbwCHY{OU}Q`|yLgMu?F235#L9i!ps?Oa6glot+#$lHgA2+vp*&-Hap#Byd)J&MlB(0NMFy*2R^pAj@B;PihM4yrhsy=$l@!eM<$!5{ZQnr(>iAIRGNs$|IH<ACa;)dXsy5ECDmjPvvzhg(ub01#|W;HH&J|FwD*|q3qr>5_vD3c<Ny1KiW)^EKY50PB*N5IguI=X5AAswoXF3Xki|&E4|?9)nuq8jSff#ZL=daOt~875qy&<+XLX+ebOym2p1O<txVMm94KVpaPT_vK1uHOnxSKqB+FoJrGRWIK`?EA4*L$CoB0QHzDZ!!^H>CQ(!b-gX}k%+9|_h90KEs5qkcgjJH0}%S<kzn63CPZKr+%RDcQ!#N@NyOOKdTC4v<HMsJH~<lleN8k5$)m{+6xIQE4L6bz0R#5H<6iPXdIprstcFUsUUvdYVJG#|6C>w51G{YkX0A*pfTzXEZLDe$z5}d~?ZjJWbY;faA+9mmrv274mi6N!(6cCrR&Y@t~`we)Bk^Qw;}%v>R3c;0)Pe9*$eWnYw)vfz2Q0CM;p)bW*F`zD}AQFigkSWe}Fzv`>Xy$?ab$DxmXXDY|`hL<W>AX@6&jS+=pd{S*D-f;X<4VDdy}>8hmFg&ClM1l`hj*G+r%4dNOD`1WExb`~vY3gywT7dT&Wk{6(1%u0vM<kTCJMUk3V|2)l%$SS}!1fl(KX3Jw7=~eD8d$n#d-7Pl-dN#6^WRK32P5>w@hEd@5Idg_Rx8z2su7KxjABubL?l$<8TnbiP1$0)-yx$|MYU%hYayEbIPUmd=sUH;oM0_AB3~K!jUTKeJ3}p3q6zcOQKLihcK!%$10Eg=u;%b+C!P|Q{(*T*cQ4|mx%(%i|n=kxLuTOc%LTMO3(r`F!fR{iQgD*iv)_#7vHwS9GH&2x=z5s;Z@``b-bWFRC1h80;Da1^l@-NqMog37z<YHPC?E3cWa~lhHVA0O*$6@+zt1qva!TCJ72Vk5fNquJvezTSO5&F{6r>X;*!GCoj{Hvk;=Y@#Z=c)8*oy3G%^D-8}%&bf&qu%_E3=E<&+){~<r=sL-pi8QiZGHT~P)6cy^kstz{n*_Q(DA)<As8p6Oxo&6;IF#qq`RVNOJ$=%f{FtO#-Mfy2v!`f-{T@99f}aAF6aURYWDB6i08Mq*A|%?W9n(j#UE~)d|JzNuP9Q)TwEUhU^@ow{H3V8C}Re9ZU5(jO2DiuIFX74aMa>2NJqHEVD=$)4`>aX$lxlY!OpTIc{z|*Z1HtljGNcsESGH#6>8=K>CuNqO1Q-Z<NeOr$d3|1ESt_m_@BKBJcD_%9Kt@F87XtxWV6Q3N!EbtCuD%Np-~SB|G*6(jh1zDbTo#c7*5+QF5tqP9sp<&%;I5FHT+1+-6RGIli6Ogc4!05(SdD}VXiaO{mT|mp6;T?#}Woo2C=j&3Wsy3ZzSUOlzs^q?ZD!RHHfH5Y;EhI`kRdlgKtd#ne@w~!8t`3l#%}!lTk8250*|J?XrSORIK1BbRt;DBR&*nhzcEbajJLKzS<=S>IEs@EQi&5jUKK|5qXfj%GsH-A7-utp|uR$IjRe^Gm8`d2;d?8yIi~9&f|DP_D53#hX<mA@LoI=)P(TZLJ4;I;dhN88nbLz&zK);`pNZ1isKC7IlY+{!9Ya_Qb@{yxQ#F9@&Gh5Fgkk2Z4ft*{cQ7EX5K)Sz=7sHa3*g%|8;G5X4tC+L(IzpM*gGoOxo$Yt<MW3NU-hsyqs=_M!AePbOa8g%)a44)<6d+@!0jVHGFch7h*4P{KZ1K67oh08=*OD(d!iqDk2uOD3j2;IXdy9f*9AlC10p!|F-mnDGZsfg@y*j79&MFd$7;&VTuSMMx#5xK<JURMN_$c8k*huYQ@Lq!eCtNH!>o*-+{S5pc08M9A^HpFvEC-RtWd{%Lc$Sc9G`t&wz!wthW*0b&^H9q3YcC4pH?qePh#>m^B&W@OV1_pZ{3EPdVYUF2Y2;3PN-TyN9~wTLixF>aNwZ+JRZ#aqz4^WiZNkm|oYiNOFMqWrNZ~<+$5F_ZA4PL?G}yg?ng5I!UwJurUC`2=%YAK?2asV#8mING3ss(^cx9H22MA20CXExsWbNfJn{OKB>GpIjqL=a5xJYsRnKL{a4?}ujAO~;3djx5KGKdZH;yD@_eFNuC<%)9UA${NjA%~S1v5>HBiJQk<k<&U2VZ(LoVOP{*opiNcXEyXfS7lz+gfkLMVwk38hIpN#_$%NAvjIsAcW7vP|~P$0CRcYCo9Q9*?e*^D|LiDu$g47v9ImmuQwH^yQ?-!&L)~N%MuEpNzhMvR`Xei0A+80Y+0m$S1>=@6sg=4F*ap1B5?t2$Um7DBE68H6E7JXzi7+*Ko}t$g}^ohC(RMa@aFIxRoJcU|>M`Nk5h@moQVD#%COgZDa@NE~{SuDZ?pdy<w(+zz+*^^MK0t!2zf1R-d=gIvz#JRLW9D`J;LpbUP(eYH#1FKUAMGUNsX$2dFwkk4@oOo>f%l&sM(lZ#ms2q7@O+$EFw$t6{Tso5sJVD5??M7zEFL_4F}VXCGEqJF!MqjPsLd&sbd<PpyITrK8d)<VIT9V+DETb17f#+8c!fOti#bjV*Y#eTg35B9q1;2%L*XGT|Fj?Ubfn&6x`dacmP`oVsXJ@sL?JfPDXszw+E%2QKJcT{<of4j2Xd-2PSYiJ5QG#A*U+qGgh_UHYP6-^&G9@j!WMGf*?Axnab+K!dBm?72awMDs5P*PbGzimTh17c!dPhdZ5T;Bb#(4MoHYzyew*Ctu^+XfTMakWk6S3|UoP=3&)r;t_tiKN|M&?JMwZI($jdGa)FtEda^M)x$y(qpux9@<Qs?Vdw;gH77v`$sx3q)qllEyo#C;=^_Uo*OxUnjWO~vCx@xjKuuIDaej~{qaxnosxm*t6nNBvGu=NkU2ux<d&bmC%Rh3n(BW6ZbCbpcl2$GIfY&DKv5Qj#_x;&A#Mj#xjq{_EN(VInx<-EKm#Z*2==xHvEBg|m)&JLHf&}8&v=A*sEzxpBYi-?gPy3~{B@jthKKzSta6Zk~1$kSfu5GfGHLYR1O||?O&@?LYF_8%dL|o=@)#Cw<_<^vwPZGST4B5u8eSBZ}EuMSjw)m3c=feleF0$^u5n#{YlG5YP&npRt?oiAn(}&`P!VHSTK@iNoN8AYK*?|_<6IR*^C~xFVtH|$&*^9AZLPAoZfFRewZpSPCWo(h?*NA4<T@8yuA{`S}=6>#y6OML3tVn9%8kue;q3ETOKg<zVhnjtu3DGf{2+WGQtLDAr*Sm`eHOyYkj|Sbf(S<GnYzH(&+#rgm`#)UH6{REW*7so7-uDBR4>fU0*KZxGPs@9Gnk<HZl2axKq*NlB_@dx=fgSZdnD>QhCNJ1?RE`Ax=W0g~R0v_L8MB<muJuMXjg6*99@yWV$B#u}hCkf|+UxbzLr$+p>Dnxs=k7Dza?U!-zE~oQzFw&@Ml(}Q=^^k@CKKuT0)@rA0~{74MA>Vjo~1$f*2+c-OH4cA437)+@6qFW^%9wAmr~P(0D~?B5PFKe(HXz?Y0FC8fMs4Xut%wk80oPp_s+7{4tYT7u8G2JI_1tznWM8eYin%$y{R0T7m1Vs1~G?agx5rRT|V3`gya|YiKNY3tS{pz^_}4nE7pPK->sG{djzSHZZvhWAsff|K7_l53j6i&-a(W;;}*|Rs;Z9%Ck^i<b%Rcm!5pPglCVC`{Pu#0?BBKvsNb%ZFcdwokCqt<vu!bTqpZtHkEr6#WU8m%Hz187^HK1filD62E%<jM+YDxOa`YC^d)u%uSB0uTBH|Rt3ln^SZD0dUW>2QAh8fjf62y!`U=nTW%`$#47aEbw1P<euLk5dDhJ$2hI1Er*7#_)#4YHChyM&le^=Cy}opx2Oe$$e$t_3Q5WTzwkL{0b`N$u0qTThIEeaflz6A^V-`&ESf1&cO<iKY5xzEJEThf_xoJ|#NXzBvb1oTt`Fg}0VdLx@SSC#d0y2XJU(vjEm$cSzm@B-6*O1DLR^8ZKDzI5b{C^!}<B4d~Iuy-)gcS)DQBCUU77Kh9qKGl>5fS?>`CkTEyj5s)o!B$;yZA)5R$y8f=oe?^s#3x|80rx~`zIp++7U#yYY_=pvcIiy~EWh(T*G^LcU8mc{FW-A*(qCn^HjP=#wUe`K2@i64r;rcbQXFG;v4GYHW-E<CDaVwD~Woxb~-W#)A6Li2a_6H)s@gnqoDf>^G!{d~xm^V{M0DR#VDJFxbk%IDGPvgbPJ4KGY+AVzwTi&>+ATSt4T=U8%gYC(8GsOHdKkHgr`MFaKN-jgxglE^Y%2N3mbQH+KQ1Hi}#oqTaaGu2L?@<;r@t?o2)l0ZxIIgo{n~nMV^N_!eGG7@jI>$9pl8$XH-ZCxU=%fqs^1<gXq4pDnMB=4QF?$_j3;DCx)vSS;y=1;1#y8ZM&E;5|>|h%OYocmN1Mkrsm%FVXv#->rNfh{#ewr`9&@%8cPk=6-CqFLWuW*+pY&*d|yv1&gU&zW2bK_x*M3d$brI%W9p?GWlcl*mP+9X{yB;~>8gBaJSV_KW9I|MVJSPw|)?pr~ztZtjeyZ!eOR$Vz?9bfi$2Ddb+TuXvN9Qy-<z{98$bjWx11Au;)F>QY1Hgy-j7jrkESHXn6wf}shgrJ!Kcmpv~jtqRbm<1mmgCA%HyZunK!O3kTq&%DrDK5CA{-US7HMhIw=PbDWtsWRC=}CRDphN~~pu7RHI0H$z+8cqhUF~l!$AbCyR<_v6RJdOCr7Camm2qNJiYYxnu#6b%7n5s>1zPJ<Yvw!CV)A_$y$26UMlKoIYs&$!MdLgGEB+%DqHii;s)F3p$-4_B_fg99oM)tH6bbl;S)156CD}*r({<wj_$o^@Q1KFeVm*}w?dx0C6>J*TsGL`n?&<C^g*AZQVuaP}CV`5<9<m}53lz_Y<DUp>+^`8Hq0N{AZPcZnmsR7H@Oz)KXgc(B*?EUKmk*pyuK|6=aYI+~9CzruOY39<xkOu4PuffVG29AyN#R#*0NHB(<jCUoKfnUm`ity9S`#%uo__$TRhqD$`GgN<rin_HK|r_Py&BS%UMHQryu84kalvZe8yTaki>>)>;(1IwI$dI%jl2!;nDj8-0*0p?i}-J6a;fw76Z<M}-ndvV3`AFy1CUk@v_T+~+$Cx=_Qv|S+Q{#gF=n*IG236zs8b8E_y@k+)rd6bMnsLgR1sL;ChR))H{y&?fPW)=4Tx^FyiUXul-kQ(Q5s=1mn?iH2JKJjMI4d?5q8LOuLb|v8Vw~NMmMueYgJd-$>s^c7ee`)Mv4qMF!!~zn2+Vx0zOjT=ByQ(Z0PFf@th>7zhtO#a1U!C{Dxu(TYm7-=?0Rz7_ffBj#QuZRtpUQPm7m)Iw%L11xT(_oYV#)l5}OY3Q}=Wa?yK}$b!eV?g!uf^Oz)zJ@-r-4yu=0etZSI8cMl4L`%^2U$4!=X4H3~iS^{49jU(0TQn`=fEM_}a%(!DHJ#hG)V5VY6ciqsmC_sNYxjk)$S=`;DoyxH@octDCC?fyC6<7vs4$dNVjoRVNRUSo$<yM`kXC{gIM~N@j6H}{B#A0pu*`UhaVc0-V<@IO<hyL?=Bn@-Q0>-F3k*6(!D|epYH7Gg0(kZ#p&1r<f8M5&zzgN+e~PM2$i<$9VrJ546qK;3t8{S_GDKO0V*&>7vL4_y7VvJU&ylmW8jj48S_Q8u|8Y^!K-pRvy6$|x9j3xnbG^Ag!LRsiDa?b0-C*|DIrild>S9vN)LId2^kk%_wL%l2qO}<b8AlAgQak;G_Uk&au{%(<s@icZ)!aXemBs2Q7FgPw)ii<&ATnmC)@XnvMMPCv;<%a<yula*s!uH!!rp>9mQ~(sE>Y}^kCA|MK^5l&AZr@B9bV0O_54E5ebISzOu2S8M_s<<GAx{Dc&lGmv{^sxbC4MvBW<x+g}705U6aZHA?%KJ?+R@i!|^@r%W&PYS&FFEZXh+yU{oY}1+zC1s<Z8_`EFsjFF7%^p>I)%e(2b#au>(vxHVcpU<!XgfRh^p@I!Op$oSbjD_vm`GnU<PUEXPWD{+H^1J}vBPY*D`i`6KIPVRfKy7I%~iTsuJjpPl^!{|JgGAn5h=!lTV5E+>0LI(C6BrnRedD`S)rAXlEMzLjwEz8o3mR++dPCOVfLbXga56{?1a)Mn{!U?>z6E2QCeSJ-P`mRrU0kk&X<1Ah1heEC#Ik1#E_aj5#-osrFx*@kqr8{M}v~W_k>eyk6h=GokD2R-0gI^|xdNca`{d~;fbz8*rwl(i4h^!B&ku>PyGsA+!LV+tEYx`EL8xH9y_F199h`1+Is^J})<1q33L)q^rK=~rgYxlt9@vJ+TjJ#Y(!B-?$tifycZKR(LS7MYdv4`18rq*xUS9Y+b9LEwIshepE59~vQ{rFv~K0OSjNL-&SCPfvoMCX!0d&h^z@M&zV3Y<Xfy&Ou!0+D{FpVsEEaV<ZB9yqDLz^ZYX9AYjK0HJoLi-sY-fy6nBgKy2S7BM!$j1-{nO!2i*m+QjZ=*9oG>n^ZbBquWPYEg5q%&k(b8Gr<!`K6dA2f!;(k7N8|+z{)Du7yKPzj(3t<0H}MUc{ek!7|mSNYmCLmMS%Wm4eYRPy^NQh;Np|!?Pk*o@iM=u!4wwWt1=G^k{dhnrVa8qBe<iBigY<q!);=_&2aAioA7x^V_8kG<9t&REqq<Q?p4-A4jfZo!9;-u->k?A2hiA1%Z7CdQn<V<Q4NIcBJO_6xT)ui!N>PbT{BpBjgI^i5AM4NYEVef+_`1Yrsq*#ljVeuqF^7s{aa_;6tT6q{1-Dva2Bj`g?k=Dk}Rfx`MT02ryC~vn*qzIbBm`wD{`EgCS18!F@b%;B2551hqRzKsnROEE428Fjhc{>=xe-wz+gS+H<{08Pn6F(^T<CmY6o1yZeqyZ8p;aEAPHcAY%(qy>0E7yI>P9&=#_!duVe$l*m?IV_J6m=6**MLIPpg73GCAh!m5Cx8Mb*+qiHp97g9z8qkctA+GBswTr{pi;(!*UI!Z##4yuuK7*kIO7~uN%M6`l7`iB1prcywT-ZcnEJ*c0`wYqb5#P9b06$A(^veInxY)YdDiIz#Wx!CxWOhz?G4+KKiMHJDW*!)OuF2(ml8$90{NX#+uhG&d%p8VKGNL1TrI8h|4`BER^E6VnOLO5``&;S+<%u~-!{s2;bQizHixOTIPk9yDVe3mDaI{qPxnx@t4kTp&;7;cR;Kj)lTPnI;6m2nQ20M8o_8ah6z<GnSCEIwLe^boBVVrf95I-wR8sKhJ-SCm`ParS1HpVBG|C0Wmb%aRG%kQjj$MS6TVYoDSq0al%WMOoU7qJOPH9_n;YA@6<CiWt^umKdu{;$R>@!@ifqo0`ndW7&=2wtI|iD2wgSkB5kk7bZ7+uqPzc@@fScUIuDLp+9uNLEN#VE6&1vGMWK0R-9ySqD^;I8xLR!U=6;q+soa!1D{rK?)H|=bZ3-R`|vuyjaJ;BHfq>uQdiW%{xgw7CkxII4YX5V}OLT7(T1RCd1ss<UDx=QkklWMlHgjv`<sRlB0#@DNlxU($f)F7PgU^3pQAyoY8&*mjVM+;#GBu#_DCWlK6cB;thG+Cey{DeeOzPn1=xM6&(dJ;>1~kWxUh6gDvNl=cB5rxYZe|#1;tWElSgVk1To1XWqLO#(64C-rO+5cDyH3f95#26_7H5*9`x;%$*H^Le?04i%Z$y>^v6k-SL=EiYpNh6<68NGF&3qmqQnODa6mAg`aBj%BOsY8P}+Tf|YV9!e8NU$O^EVW701|1DFg}8w@@V;gvo|MvT-~CZJt_GnUz$|4Ew0gW<O_xQWZBm0)97@9jW-d3Uo9l4`LD-=mG(-@OqwRS|NG(8|03`Li?vdCZg44?|;0Xn2*QnXUmnfc%ok1AVaW6eC86!R+-W-nHn~7slvt#Ufiz9wj0$;7ul?0{^;%OF&5j9svM56*2QYK*Ytw;3UAqzV|+G%4{rQyDAr@WiG!F<X?vMc<S!<Zb}-)665PIgWKrV`HfCs<%-n_6kR1-9}jE|7<{dn#SBrrFG<Eko+ABuKjN(Qt$U2Du?;l}_GqalBm#!?RK<~kH_Iy*&>~QKO{A8!S=B!<O4t))bOZMFtG9e|L!=qPi$q16nH6bYAK`X}3_{n47rjT6@|IxL_(yj>xXVHnTH1Q;=uK&!ouI<y#xdzpeia6$+)l{aKFWkA=Q*L;e_4|UevXN+X!M07W6NX6<c7HUPGUavLC1AQpwdeq$}u;zf8tGUlBmDC?5TEC-HxDi2pd4ctgetKtSTq!148sDY5NLWl=|A@e@-wfYmn&AG0d-dB^31u^H;1F`pB;*efD~cB1zYrUbaO~<4w3<FqjTPo6(~kq93*IB+Y=NKQsoJP^d>up8)6G9{eN6Gp^_YxeY<LJVmvsvHaFw034<atl-oT2^}C!%$6py7saDg6mc2cyMUA$k+RB1dQJw*0I*+QhO)vI*#Xf^(|%+UuiwM4zLC_?W`u?X;WZu=Q{m4f!r+6%`rv_aLzpr}tO;9cr^Zn-)`-KDXyvT+am0-Qyju~y)@lrepkS!y4aIaOc0j+qO^-3kR`9w<NWer42u}om*DjnQ@$<WA0M5C~4_9(kLk=9r*;ca23O2X$_=}KoGrB@T3W0Rkb>|y?$8)fpb;jWvI0X+(WOtDL3!s-EC&weyGqI{mJoSbN$u4Ch<IlilkN{<5Il}`-dr6YzE`buno_Hng>qQ5c3lJSbO6pNxvY922!vxVGjbDc%6NB*KZyMq2x&cmo{@W1sh>1r!W(WWLt)Rx1&LzWH3$Oy=2pM3x!KP&Ux|)Um;;dZ(jEcFNK`MC&Xb+%4npV)toQ_cuoZ)lT`>s?J$O4^tjZiO0puFsbI)iaYGPcP<BOolynE9CzjyJp!M-pKh`P_5$33U+tNJ4Y8irU}MKLH3nxC6cqfH`tTCA$EZ7sVV%%6)O*-7aE}8+Pb-uj%fMO=5iL+JKW-LdA!L?`a5=L!1>}FCYaN6j?e$%ZpH>tY`Az2~20L#$#8gq<0~$6m<mdFEa=5P@SW<Q|o#0CyqDZC<#<a2$)?-L(M@6gHq+J)-|uOafEq;i^hc*f1DXZE&Su}d&#$vQiH)4^Q+=^KA(gH(Tx{-u&4ta^Y#8iB0d-TA%tBomp@#(zIe!gnb`g@COA8e@FGkeC8Dyv`i{B^NyGBg3Zy{uGs?eMb21d>=#WREr!qUv-{3n8t`Z{D-~d?rd&^o!v7lHQ?L>$^ER?mNcc>lB54Ix*9a#f`54rm&qN%c}@w@7bc$gL!soo%BvDwGeITrO1=M;yt%3r`h6vBr?WCO^pzGVlOJEJ<}j2i?{k>jh-<jMnrRGx+Z$etPd9(|OqQ-DeSD$5uNk@!_9cy3$4-u!3B(Hg6zTOT}i@iodwbbQOe#;Q`~tg6A)0Weh*A@kCWi0hkW{Od7oRs>Wfu{Y3IiHx<Y#s~a<ge<aa-q6>s1|aBf&^R*@17bz^pQ{+ze!0L3JeR`B22-7z6u<r}FH5MIzl*Xh(G+#t(|ou8H3}%?(pIPA*NjuB3Dnbfz}U17eC=V9CC89TZ+i&wJh?s}_<XGnK!$Z_q_VExmw1YNLkxrL(hK|y2m6#AG&o6r@##W1@9UU@x!H?hVaYtvX70wWhgn^ar9bq<rRAdLHVPU%2)`+7F#JToU`;$~8P@W!_)-{vhHQxqpQe=(<rXqbakA)4onhKO$NGNv>rrs;l3=h?{5tB+O*FIwS1=OOiXqNz7w%U^$t)0i&BEZoOfkYHJ|dS?u$=LGn1LHG`VJl^8oP%|1c`*3aM~`pgtNdqwPoH1kjaLs88CIqFovONiu$imuENG){TGJ{zt1W-wz^g3jSvE?6^;aXXz@UpeLGbhPBJt0CyK*+{7T<x5Yz^-;Jxm9noaNt3&kJLpvYLmLi_`1Qay?vdCLibGZMv|ywcn&BXiW?6e#87w<C83UWdD5AYnX8JDsPY*o{T{NwtsS6jD|Vv$kw-oCbHN`BaQLQoY=lXemWpq6p(An5^{QViGWK_x<$DNEeQHSAK{@Q+<Kuu;#vT6blK;JPo0}!!ECD4y^egQ=DMsB&C%H#r$_)UL2P&6J2^8;$u*Ph9eus<E|D5ogrBC)L5-Y?E5HBt#{IZC%nM0&mvvR(vSCefk*+19CA7;L+mDMrP;(mjVj>Mwiw@iC)1T7eBU)p<L6qB6mm__nah+z7C7;_crh}^e~-3+3iLl?r>m}cfmP3w?De7<G2c_)1PQ&m@C{JX!ADT}PU$_ma`&7vaRWy<AZo7<51#(MQI!aoSV2Zy`yqnJE4czn-NR}ZT|7|sNTY=ts0ySa!!FKy!cwcnYvT*0@6!82vXyURSU&UeDP~<vO^YPk30vg(B=119+KV6XT7SgZ_n_URuPv0+6_ZH2D(qF|+3h0<>;s_j=EoFc^11#7lUh18p6xaE-TypT->tx-i6mzx2PSug8siE@^GgV&`<nt>9D4U|9S**Q9&ruK-Ay2v>Td|YCw3h9N`WFC{@UN!-m;|uPNt#&Ihpbp;_y<+b~CCo$ujpviT55F9PvA=%si4;yCza5Y5UkAK}Uu#KSnL7gwHNCQR<TdBJ-a*RA!lnqZ<iJKbIiUGV~4#?t$=FRS(EX87(*zXqF3N(%IOBz<%OKCxt?WhH8hZl~gQF4>AM;kzElLCX>d)z|zM<>uR5~L=NvP`tZ9JjWP3Tvp_ARJn{zUAtO9$C2o;uqL~+?YrEB;3@+j}$pK33{YogsLX@}7=<ZP_EIc-DjM<xpa99rg2Elt32*>d-ft!2Z2LSv~mJ+hH`Hs$wL@@s1<<eQJaDKXGOr8Q?s3iDMQ3lR~!{bh1$5_e#IJGwU!LOJH801qbQAObjg;E<}u9y!_Hk5&e0k>$lq9K4_*`1MtP1Vdo1dTWJQH~qM2s^{~<L=6zM%;HGl$~!2{VQ;&d8=$281zZ3bRpno?#&O~=}dk<L5cx2<GI1;H}tcD_84m(X6-x0v4A9Fku9IbiX$|X6nL%a_?AvZ=eZJfvd#^bJ@#(M8vlDE=<6F9S(ym?F_w27O2kp)p{Y3mu$2|2!mhsbxXQID)A3kueUxTcwz21PDk%AOs*eIkd5l`0vH`tfjI(UnfRH5}5TV%EFU<ZK$_NP#4yJnY4VPT(WF1RVSm#shH)RC0U){nq8sq??o<oS&W2pyLvByqA0Gxk)_9QHMEF1EGnHhQqNy(t)&(FW*U;uCpnRpTbVEKWMJSP!((_WXpTCBnlT-pWkcKl7F1{y>)%;5t?4+GEEANx86JY?R-^(I_FG0ruM*k#Jlg+GlVVcj#oHR&C37h*!tQqMK7*22e}i*F+j9#A-n3%tV}Qnu(bmRKRkXJ?5iy+sJDWQOuLixHTFEf&MCPzyG&qTz}@>yOL_jAiMBNA1bZK~FUy<ZoUEauNB99*{Kz*2rjXWrucb?zdB!{`Y)ZFCu95AqBdsnlzBpHi6XwE=V(EOi?xcGBWnR@KV;TvudtB|7odl3r6L@V8J?Q1F3>nW3YTDC<fE#a}Y@k7FLM^AS$mKwDjB)UqW5y-r|Ex0lWYbtN%6Dl22J>)XN0tgK43iRW5aRJ}=2r<rPppm=|CMPgvZqu3zbH;8QwJgW-XBRNsrq#vA8@vxY!|=!fnxx|28XwMWlM5+BLhH2xOzcN50#lY@}Z4xF8E!kgFqa1RWYI$Cv~MQ))NtX^$Yx{{KH@T*8a#)ml&SDZsF;W?xr1nmzQ6ZoAyX1$wmA&W{j+g*54FETU#A<^>2F$KXENPh_UlIANCW+Hi~DN!IsRK?)bfGQ5UDE^z{`Y!AfF|l=6D;hvDqg`nmgD_@U$PY$5s_}XgtD`QvbDQ|}r-YL~?5~6>;<1AX5Y=+!(=-Ca7y-ihxo(LVNrm?(Md5HSyK{QSF*}*M6v#xAHr6;(i<dume__^S{c>g$JW!=N+^okUX;2u7%-U579yImvJr4QfK6Z3&9=YjM9O*74&jUJm#K0g@tE*CGj2HZt7xD2)3Y3CSH{WDk2a(B!enw*kpl<pvEI5o1(g%Q!7qpbD*<l6(n(+|2(?5v>Yk5@Ln=Zj`hm#!0#Z@=j#rS%K)xC=N`8P^1+!>k`ra9(HkwVk`#@0Ep5=D-pE4#Jq_(dB+Q>3oKmjDO=Fk_YjfOtYd2cX6STh`{@hAkId5{9Sz;qQ=#4*-6gwfb~MUfQv7*@tN+2*rA7dO{&|oO_r}P}V2VJ;QJ#Rj)D$wME+sYrawfn^~&HuK3BQ)7M&rl6ykQnogC3FcF@|85(SEVGx=|79-(U#w(owYxjr=L+x^zhWYo*efPxavHO04r>0>sCcDiBMlrnWjO*2GIcd0)tPUwYZMKE9!g-=^%Pj#s6^Ra1Kp;HM7a^_IRLVAJQJ3E&pAyCTo51>;Vnffq289xjZ3U{O(;=iNL*)?e!`pIVt&O-5yDaBACodGEy>iNoVkUM(3|lI<bWL-L#jQPc?VOj*+A~8{p_gH(6)d5q`r8$cVZ!6B$B!fp%qyRzM`W~DZA66<l2gE`m54FzfD_sRCmxJM_`AVWivv^LC^VBE>3Jgf19P(Cd(Du1jF8?i1LgFZrIrg)VRu%Lau^O&P;C*HQx*Km*sadmAwsYSnLja+3<5MxZUR;-fbEf;kRWjblE~8IqXgc;96FQQn-Vg&&(VfNLY@;)(E~!RkTlfQc|6W3>WhsZQ)n2}8ky4+JpOD>awx)${;6JVBexN=A`G@lRh%1Sp4^lv=C2<^G?BG-Tmf>ug%rU1soS-q=<<RX58+zSC*YOY$TzztvyVMi9)p3OQCG0ssCLwiDH02gdp%!B$I-85updkbgD9)#wAZ26as_^tE%%hazKqBTze^7z*%JEhb{dy6Sk`c4GBHcs|0RVpV0QT79tzeI82D?w@GDr4{DhelU>;2wUmD3|^E=9AfGnr3_6fDDYLl*B34M8kf=WCT9UBj9JgPSb13-3uuM%ZORnC*)7_~eZY9vV>`@N%D`pz}J@bj)@8`V%;!a1_RfuX+$wl`1@00*<i%=twA)52pUDL-Z@>AqQ6kbXY>3wT{NI3mSC63tPZWB|5SwNVEZcUrX)H%yZiOy3I}2o&y&swUPwr7|?cG@?`BILd<OS*hgBSr4+blj18YF;CDp<@oBhn~wbH>D~`%^}y{6`fB6b^mUti5m%`g9cj4T0sBOe;QZlrHr6@c`#5v<uFgil(*t5U`3<q+*2*@-VgQg;f*NfAZhEFr<M!PSA}~_8*^tv)lY+uY-1)u8I6`@+&QxxHEH^DwGdm2$$z*mNHa`3sHkyFF_yw<ZvE{s66n*C<2FB`|sJ`Wed=G{ioLyAAm*@U^*)M1JlkRMVO0D-Xo&gP{Mm17c{iYd&ZTYppJ@cS(&G1s+IClVYUUyn(1S%|qWXK+&#F{A*!+~)QPB}<}-wGw}HJDLiFXd@#logCtetql(SV0hphKaZrWkJj#!RIw7gaj~UZ!!B8%Zn6cRjZF)tdRT8l{AG?uuV_+J25Ej!fS{&eLc<wNGf+sOrY8l8BovkB>F=x{PD-0A<d3-PGpca(=Uar>yrYHkLM+pTCHxTNM<SR-OCcf6DKYUa<B<SLfK2MR(mD33052#wg2|_s>tLab=ey_Ra{2|)sj=%qysa2TS-#FVN;5W2FN2ramK0!9f-5KZ!6SjGZB7_77>1AHr%>+Me3gzTq)2-(oLGvf)n#k?50Q!QEXJOC)8nFo|cY!?x&R+6B+6*_CjrvR}9zwv-NGlUd2aM?Vsq08|FJ!Bte690sRfrwX2d;S}otE@*WJrAw<XRQU~cpeQ*HQxbNhU(~)FGt;cv|(C>N8=X*~iTfCXErvFzQyeyJ`4S#y(B74q}wkCNV>60=vc_mpdnWuDfKFYEyCP7Nv=@ufAf4D->+{2Y*_64d-1u^q~c|@yn{9!D?4wiD3>Ma&~;#5n+c(0WgMI~L}hU<26=ne9J$c)R;f}R`OqRi=fKxLzO%TN52Q%lA15}IS|<%FGp4+>KtV4)(80@nmwfC8H3G$}y95*2l#M2ex>hV@A?Rn><=)E|=y2J-cM%+yf)!gEgw+IdWN3jrAAvVJq9lqsc@BBR{d)+1kQ{$EivZPS6e0%Zbe0_q7Hgov7^1z>g%IZ3~`(MKoM8wiAP7YY$kv|L5X6Ot59X08jPs%Ej7i_1w!Ml@Fgo)(sjWvWc-2Z@%>Wjvn}*U{v8!VBBD{eUH(F|DI%+5rs&X~dz~*jU}-)zKh9B18f0VS|GQ4<R@@IyO8wd~oX*0h|_;bgQ0px*{-ec?dB;!vJ7n(p=Rd207D{$i%3RrsK5zV04-uOaL4vtY*fhH&N5-zpBugc%19y`Df7DibQ2HP$F38^?fsc`nL%1P5ApDv*vEzDXU<?W_*1DCey8UDD)FwY(oeWtT469GjfeI(TMZWl^J21>*M2N#Ift0ro@OwBO(M^LMljCC_@FCb$LV&vfaAV&*^O7W}7v;CLmVf)RULR*OobJdgGlIXW{lbZ(G+R)?w$bb(GKFot2Z7lhP<zFr10Ck#@pH5<`ueCTX`>A`wdwOQAX$Ou&t%3=<_zQa()VYU%+9B|O*FKqN34c|MFxuv`<nG69psBntDCXd#JAa)lE($N+9Qa-MUmQ%3NC#nI`&;m`qc?7$T^xBx^4$3}*$b8zDs5~Ro!GUy-$2`Rh)zZ0V(CXNvVeCUv9aVIG0L>~~B4<#SEd7KDWU9ql2NF!vhf%LIRpNsUFI$9weT1#1eUI)`fQEoEqOft5f>O|g~+)_&Ux%na4=t$8Zl}M#Dks_M>BJE!+Q*;|a2B?m&>SKcMX?G*++X`8A4pI5Nj3ly`P2_vhs;d#Ddpc2@97vHH+-HV4Pv=^f^eCJhfegBOK1?Kp!F7pP`=6{DRj^Tp<eRkxSzYMm<djJ(W>TreOg>WBMr$=apaPb)1k0d-s`R=<X>yrlK;Yx5SR4Zai8>OKP%luyh3CDbv=0`T;K7G)C#i(7u&}&^$VdB-t=5N@(ozDu@!q^mv^d`hOIfHo;msY_?#)=uTgDQ!5u_K0@pCfPrK3<}J{b=qC5ll9zxJJXaQC`guZETPP@(T;WF)V$-Dd0<j0-i{%Y>}YxUd(xha$$qU^YP)eYLTsGnBVCc0YT1HK(W9wy;FiZe0Uo?qWn$A&N7YA7<<ZYBC%{dtrCnT<G4}uWRF)z1IGXS+kwiw)^XLqsw8f;Tu+bWI`X-gBcl+^D!1<<32J$V6q5#-{ZnT!?)?~DW9mIQf?LQwrh;97JJFmLoqtrt{qz_@-1X5LaOD-!aMsiaa%vnV9vk8sHEgp;r5!QkMLKaLk#A@r@8{;N^}?JRegmF#^>f|Oe4R0bl`)W$Bjh}a~w8fuN5DS-ckG8zI^Mv)8VwJ&dSR9j!>g5vl`fmN`%@*`3b5|SSK<#7#s+rXJ6ZW-^&epEFtE%=0NRju7i=xnNQ`3+g^il-{v*fdV#jJ7-q626DAA}Bc=`JKVxj%FPSHw12MQ=b=n5mXxlDEa?IDgq((=wZ7jsY(mFbHtN-oE_uW>i6<?};{Hx8{j=Mcw3tsZubLC?z&XvS;wc<EBRnC1XGlI}*JHO=>R~2Ptsevj;4P>n}P_^zI|I?O`8Dtdf6y|z&!sgo=x_9<fz$-GVRk!Dr579}}&~6Sow0>h_)3SY$)~!#kTjRp6aeYYCpAScjNQgQ%WEiFFS=3cg*Od*VN{U44$(9fkDl8sueO)9eo72_rEJtNBtYW2HX&(y|8Bgd#S+ETr<_i=jp(*1*c_W;Wm{P@EP#_RU3D9LT&+<*T-%_N=2s)RYw&fbe{q9F0S+E`up@J!f7H3WW)^xY7aFi)FjPNI-lM|7V))<{P*RAejZgf^F1#C~<W7qshL@1a9Kmi5`QfSL3Tkbt0d?IhW?b;PY(B797<9frp=<c({WyG{F*S>G{Ek~pAVcKthafF~$GHWpvqC`qGoMR+Llw?RG*a&uws7ze0rDAe5>3|YUJ^S&?2qC=i5NsLCWiBq$^VecaMwLn>m5ank6)jelS+G)x2+dMSt~6hSexw$R^5|ZUIkYaK#brgsx=gGVjLMjpXfQRkEJ`Z<T~e`DR2Y>Rm8&$Ok}KE6J-sNo$QLV^SCN=-S6*Ptmz=HCw@W2eRMfj7k$k3+5!-H>u|AEhl?k=aXEcpkhmqx(##&U<>mz59AP|Uw3>O&`nS9zl6G;Vx4RULyjD6eJOdP|E7|Zr)pATor{yG#-$uzY%4fko1(ZXc%zSyx|q=-Z=PO^Hf^y=-$Ej3T&fBNp8J9J-$Zr%53bl(|cH~2hRbdYr~y^&cj)yJTem_LTh%zkr~MKYM(H|;pw(d5_Dy8zSs?v2&4u9jpd(;go#dsE1oY8*Pd>%_4>YCXQDySi!lCgVBlvGY8i>$8>Wo!2@8g9EvDVtw3<#Wie&(}`?m{`^hn8FGG;y<dJ+7rV33+k=kbF#cNBz!EuGa$0z?#N^L5e~aY4IQ9Cz{#(Ydbx+V6x9-~(j8n)_m&5)W$EXIA|Eut=@^ZA5H2L@?i~sJtP}?@v(SBEI=!_$`=B?9<&&p-^&$iuy-Wfsv8t9ZU0xisKo1ug6-$Cc`LDt`Y-soVAzv~>r*qY8``1Ae9&Ak8awP$vB{E2DJ1UVqK{eFlHj13GC9!6+<Tz>!EckO<!HO7Yf9HBaN{#S)+@vifJu$QB+b3@*A^f`Plo%b~a5rwpgHJ}4xdJgC@xz-&66tKae@z88KIBYmJu9DH^uiCts*LUH%#;tIpzXzYX_p#xsi;*96hOzm5Yya)`@067r<c;%oeJ;J?$^N$Kv}F~#i6wCjF9}`KQ9iyBrgs!DImQ7Q9UdN2b9kLJ9UM5Ai-d;_0yG>Q9S;<}D%V8J>0Ts|*M-P5<&+nOVMdph>AFl#)N-k)O&83?T^H4!=~n%>3T7#Yjz$QMX~V;`p##Upi0Ocihf4+ot_C^-%gW`#KrSMhd)5%6)Za05?G@7@<f$<I=CQSN&T;!)*x)Anwp>U$W-(H)RjCr95&|upH@`rks%nI@qyz;e^D?=*r##p;*zPnTiK21njM|{R*(xIY5~31>F%*lsY}1jWrVv|LCl(hX*a#0uiTKr1R#K%>9DusWR$`k&r5bQaT~wRcsDZE)VNCNvLRNM0-l|;}2z7BHP>MhxB^MFsqYZ$NBuJuAAlXFOMAJxjLQn|1sFbK&Dk2{Jm$<L)QZXPJ^LE+)wOtISUp~qziO5Ll0;d)~*ZH<U&uyb-{&rE@icOchDaQ)7K5c7uZ_rzRYQwIuP$-6NBaD@(0wq~=ea+v!619l+TU1wWJt_zlx^LM3%^pm~nb!<T<uWMNKIWiG7|Z3tWlWTW+Nh$VBC{q}sG}kzLgB~&!3hzh@PMED-CbKPtS~hT-r#<mN366q8#XHfpaa7|02~;R2m~^DNE}T=QTYLSFQ=bk!`>yh-6b@)Xt7CJO<f+g!#gm;@ON4ocLx>qKIh1aZ)*Ej;(3l(^_GWed@9h;glkMn-jPP}b_%ahL3~Rj?^2kHc4bO2eGWp1W5wBO-+_6XX8R1QAd!08^f!X6(W<mbB)4grPkW1{e*v|KS9abVe8bGmVJ;4YnhWb{e2(KB*XZ3XD|g=J=6amNS@R63+`0g|a=Mtx{y#0Y)j7|AZL0#td3zWQjzV3i9E9_!{JC1+4hc9`H$Z`-2Z-i-L_dne(r<dEE%Q5)JjxYN6TE@<nI7Rxu3)ib{F9z!L)x`fI#9;no@}_mwLAl~Cy0Y?0}@X}R2K~eju;1VSJ9Y)f-5Vbfl`86MI0p(n@VhZ&|=!0vZb(HU_0y5P*DhWL!5Qdd0@T>GOiY1v8O+U`#mYBRaSpbE<MaWk}a583aLKjGdc2(^QqIPS+`_fiCaBg8*u+++ORB%p#j{5fvwdI?~;rJrh{^m#ob34Ye=Z8NmEyep*HS#?RwS@OlD%Y@|lLL92MuLa4WP8yBcrWgJ5h4RN0W4-*FO(r+a9}gjX2M(UVRIk|8x!!-yL!htP#hQ#MO`@K{SHioKEq(9t@!=8kRosa=q|5kIzxAaR@Gdn_=%aj*ndHLZ+ZN=lOn`dI6jEp<yyF=Rg!j|S{bAq7PSQ0j{F)T0$X7M!w#ktE=N%u(K_P7voEX<(iEivlq)kzs?7lfWw-RC<GCGr$q!G>A9G!!r|CFC|H_n^gN@Gjp9ULNvPvgua~#LM?#gZ`W~GISnt8Wj_;l5X`b6XSzE)dZF4MZkp5^WqO3tq1#s-hjcP$oi$09wC~c%7#|)Dwd^2<vV@qBgmwS=V&?pD^h~6CDdI+kzc55McqrDKWYACWSXZoYfffVC<0FsHG8u68SURcGEZC}aOyU?4jJ<NOc>J?Hn}+1!bLq;x7<0(=xEV%VMB=Bo#w60za?@ql(e5LJ=F@G-EK=*%&mHx>FUbNq=o!W664SVaDICHa1V2FJFehz1vLsqAB`w9%?O<)WD$kBnr$@?3{OJeExlc!fMY{<_<CT5^>4@wmey9PihsG6>(<GRqQDniBlFB55n(%6R&L}T*BNSVr?vD1WT-1>SnIB313z{H=*{F|dk-m8|ggmhal~muCTyZe2aGKY$hiMDSQgi|#Y-xpT050=ua<D=;^SL;nH+2xmLq(hMel~uZgcCJcjqh=G4~h?N@5D>L%x9mdlxLo#;Z!%bOAErL;4|#8Q#`oZ!Lo$kVZ`gC$vH<@*vA0?9?};fb2k<$ikyE;0k+p7gMG<`m-SP>4cNB6*p=L`g4@$Sw{RF8ZXnvakgX{PP=|Y~-i+*%a1RuGNGAV1WfzQ$o4VJ0g-@UGOxx6u5>LBbtgJw2c?X-e4~l^e^+EKZ+5kq;dz;5TY%r-u<0Pkn3TrP93lIr4AOtUe*2PCw3`Ru&jI0F)$E?AdFfn2&5rQI5hv-fnqNKArL>!`o50+mCwIFl9EzXO^n;pX{V4?&Sp(hH1X7XV&3GThE{+#Gg>+h4W8FB|pvPRKrNO5$;m<C1lfYBl87?ldx22(oaq^B73_;fF$Dc*&i?0<)kd3wAWi#^_eC3*Va5)BDY$`ye#QP6ZM30+!Lh63!@%@VX`%N{Eam)i!EM7IuM<R~zmAL;^<xQ#<Ykb54?FlOl)BZ0^<-O!i@KbH{0bT@6|<!&)SyULbx8D-f#U>hx0c4+{9SZJ!{dK?z?2PdYoP@7ua&q|;N@)6k_1m~#UOGS9*Bq&!b)fl>$-@eEA%KqA*Y4DG)y|jZ2XXrr!OCKSAvZB-yyAdAH;mj462-f+1L^6k8QZ7fiXntxk3}if{vz?$E`L!o#9NyD{xDp`EQXUA5g+spxNt&%zS3H8@P2KKW<l%gt{sEzDA4E<4{D9KL32;?Ij=WYy24+z&`xa;C+=LJ3O3qv1TDI^#@5*7Nz{8`^fImn4W&Zmp<{s<QJBI%tVN!e78ahztACdg+8oE_#O703*H%>?m2E&7*?`*K0^>k|Vn7SJR!>Ld{gOpKY^JcrjS1y848Ra*#*QsJCSDD%N*yvB%et?Fwdf3Ym&XU(J$Lg)Tl)auUH4!aFNfR6`yPJg1h9-MZJj7yQdS&u0J4cp+t_fYW%MSu)<Be~K18hJXy_2d_0Xa<L3Z@qF{N5e!LK;>dt(JxN8kYMd55Q$l`_%BLmnMEj|6Hj&&mha0lMXMc4mC$zKnVC2r7B(T(~V_0|3O&A-F^J~!V&NIDQyCgdN~Uy6ym!rLM3f=xzw*f&ew}{mRA*Mr#s(#2p54~xJp^7)6*ZE=CmS6ySxbG0FZ?BtMsNA_NbvScEl8Q+JTEzl5#TA#%4zG({+b-FK9E94cUX@OOU&KF%nDfIwd@^Kd2sS3*bKt2I?zG&~3|~nhgtCwA|UZe9uugogNgTR!<l$1;Y)@p=H+i$n3CAADy9HRG&K1@<4WXj3nxiq*7!cy4D^0HLgrN(kqiJYi@aK)zp<UO1$-2SiVpxRCx|?^U_0c#Y|wmc#ccYP@&d4_%ajeTmv7%ZJ(e)c4MbeMe$+#AzkIT@nf^<$rwe773Qa_YSD^P5mSO^oEi3ov1E0^=nbGDuz`n2{sf9V{`vul;8w<MbAi)&SX=ZhMwCc27RO0k)T5vq*>I9y<eN#h;8W319%tz=$O4RVjxiikc9a6GbN7bMNP%W0S3dMN8iR5a8$6zc%8xNF-kuwo>p!EkfY>Z7`4&*#HJ|-cKt`kHaA+P;rAJ^+T9aS^z6)jIhXe!&WL|;%Px&4qQ{lx@Mu7R`fT*yoAx^Bqd4ISu9!`@tQRuV)`bKT1-@%7T7ukh29ph*BwqBkt4Um+5r22AE8J6q`BujIsvLl0EP8Or1u5#QJED3VpYDpIE{Z+NF$ZuTUD6UKU&Udb<#u#GU6Agnxy1Z7I9*DL(rS`8<1UnZwvbvR)1!?M|J8vnh&2t+CI;nVf=~Tw#z3@KKWLPPz@K}I@fAMlx3ADBp{%-*>itSOyh2+TS?d-_PVp#MA*H*?8_1f-#V(%3fkfOv~2di0`DvmyUIq7&}Iz=~y|JwyA0|rnXpd$r^VhiMa?0x^M`g8cciWp8aG3<2Lgh!oVdE;SZ0}b9YDR?DNAzH@Nk8R@dMU!yVVX!>I8~T^*JkHbLcGe2vS~dj{tITSS#&K|Y>N=!-Wy;X$LyMht;ccq<SZe152GJ^=vgm_RS@gRt5IK2|vI1UgeFwA+XSO<Mi^-a{k!zfho@~6!`f!>Uoy>}NELm9t;DvF@ErV54QBJmcAdGMW{GTHpk|3ZYOHTereM2YZ&Lt7!zgELEMHv5NBj$W&%n=D9zXotq&8a677fN=-2+-lMLdwC6tTbYt5jcfnW{zj?-gs#+2;nV(RmJdN!Qsv$%ZeEQE{+b8)Jl`WX}+YjjN{$2k(DHT?h+)_`5X&^xq0fN^>|H+@vLicv}nE*;eTR8!ui2X-@#4|2uu=N9+jE?-(DNcmn?{)VKUa@ilh;nqguY-_NtVYM4@!t&;$T5u#&dCuTAemdEV0I2hbexK~o_^%5e?&{_~tqds4~7ewZLoF{32t|EmPZvwruZP=lhhZln{ppP+>bM0cTVL7D-W+_>FiPKeR2-@HJ-&H`JBi>1AhzTgBZ0i=5v;3DaAp(Wuqgqfi&8Z_7jK2htdk`z@ABV1(>8Ir1%kFu*$A_OcpvyByqs-&ojNoK6i1ugDD)st?~K5i&jO@Blh?1l!554zIAYR;zWQBXr7mMYFjg1%;g92P1?8K0jY1<cOBp=^=h*jFa+r<4+rF!iMqbrQY${gUPJi<17txvSl*prZqE9GMJIksz}ZP-jz84oUn9Y#fr<5fTnbghYPbkc45bYC{sy5Xs)RiDZ<CWJXjSlt@B@iDcd)Ba5LwxfNkh)FqK5llmiP3^?jA@uUi8C0xOdCkx4chWQa&oll+FeKDGymo?nCt2!=}Q~496eep@Z2b|Zhp(;k(Bas*SC%MObLK}?7g$^H*I!W;mz<Qa{GSxTK`CQa^GV}rLL-~dp7W+|5yTm@6w%>DkLf>CSG?XFT$QF#`Mq)%}ZlpquxiN20^RIu(!Y~+YqkTV9sA3sbmY1{|Lp6CQFPyS1$&als<_3#21Ql6K;{-eut?yzt8ym}x+8p?B{O8jF1C>-7idno*>rNRgOG|MB{5djGn|@15^8Arh5e2`g`mt){ld;3XEynT+`+I#WL3^=*(j%$2SU;1dnnU~}P#_C=a3*v;^tiCs&&9gu$b3TA5C7h_`a2cXdj$`(MXdhFP_uDOt~J7mKhWwlemGHB6ysY#xXOEvA93IA^%x3HEqK)6K(FKB33u6+t-H<W2rb45lz{pQdbMi(9KI}Eh^l7ff|~3)7mdfhwph?uH(qhB*Ki9}Bo<ffD2mCl>Hsh}e{78TpnyGk4%rk|n|<z@ch|v%Wz(bT4(O%OJ#j>6>ugcPGWYxkb_SYrphVGh=!#7}A1l)_B+%HufMCN?{>&o5e4P~#l|+?8>}nQD$~G?%%;B~WgeT-1APAIhgI$J$IpaB+;G>J$6x6Cue`9>25FwKoKQegQ;esg2%Ek1>CQ?q;Hob1gc#}YS$T3e7<DRn-1DQe&8e#6r&8}u)+kL}8^N(#+;gYfo=~yoMWZ20=X5V2?z4CPA|IgNdlrI@jY#E?NncjZOOe8DE1LaO0(1%u{gNP)mMCCNrqi}2Fk)^rJbT@UG+vThbMo4PSf$%YXtTDrwTJghWq!RWHfnMC()7+{6$?X};p-I8gomweW$18{c#Dk}nQ=VF*IlZdhmcpUPM7U$y5`>HXi6W_pmApA?lZ!`VpQa@rvH<+u@Oh-!_CyxRZRjj9^P)5E%KL*Sc%fH|*|Ojkw0#Sj)dYD#+w!7kNWZto+uzhD<|=IPGfxj_Y1$`Qk(zEP_Rb5gh0D|Uey+K97FCgzswsTP$H|K-*Sv-I$<dBPv&iETKb5SALEnVpm@6drlXnao7i$kP?88R*9`vo1u)wUSfd<qY%1xx?2>WeLhC%U?Lxc1<F;*yJ?!!vnJ`6V1-b7JxUnxxxYpM&ICS!c)(}(+(RS&Hm3Df|LUV#QiFG7y9yD&^_(G?4RW?b62+XEMP1OK7R2GzyHI4b|Z`QO}~SdZlAdBIPWcyE{2jHlvgAu~mB{k@1$Q4K@6<(v5mVsi+Hwf1U@dLK|ba7)-k!Jv1x+=OT4oAI|5onap1CEj(^VMgFh?>u6H<YyX?WOC%UHaTSEUB*+e0Sb;^DM{*1m`rx=?h}agr#6He#Y+n$oVj#ABYh7qE$To|bh3`!KpSwoU?ZNu`jMx0tH(+8#*`C-^>$wNePNS>%#E(iGxrg<PR-Wr)&4(x+QUcjRkNa-W1!==*Wy%QNBox3(SkjS=bq#l=T{55pKnA-#iv>ELJ0A>qC^fC1T^NG;occ>LxJLiZo?b}R7RXILZI(qxvm)LfU$)=+pJS+K2fcQC*j%lM)jY@s$v%%NXirgB_s9Y6f%U`S+O#lMk>7;X_6zk*|Q$R1dH|Z<p&PM1gZc<E<l6d*7#lp1^&D@VccYOG*%@(s!jA?RL>XP1ZPBT$1y~vd4=tetcb5y$=svg@8k;<0~DvbOayzigkIleEQ4qD=aw3Z$1|)mLL$-R1;p1VLYGX$EiB8$hL*uR4!_$mdLcJC8%5k<@F)>{sPis5k<v!Djtl}O*I@0IV}JqMURtQWSV@`1es`jxUnjqc<Q{zIauE85fZ2^?q8#ag!6K?3LpLl#HUFq!J4lRXp2bwh92a@nRpKc@#w7}BpnO^cNZTVp?bk>~Cqc!)6*xR@larz|=zrK5NN2R^W`LL@szZ;a&1`K2_JJP?6wVK1ihi2{LEPii26RBYnVjY<@kSEVFs9&Y0^<Bncn2`XTS1N<CDQ%&=mO~(H)hBlvxh_GM2*z)V8e(N4i|j?qF0P5Ex~ZGrOYlv)Al2*<T}PLRyV@XQ0$<=Q8KsaTj3re=ZpZQ==c5ih|ua6F_UEf_<n+QMm^L{Xr4cis?U)`^s=v4`L-*<##IB52gxX&gN07}oTf`uQdCqilpG;RtzyE$LihCU4tv;R+44ZwdN_==etMCQ!7pg6Lu8^M++PNMSsk|HeG-O~xRu;mQ8L80iXYc(M72|zAT8l4#}*YMwY$VEFor0=G9Nm5Iut=j=@=B{Pz>Or)QYhh*4dRS2zyXHV7TCc(9e2wn9rYBfUqLlddtSd^7*miExQ921mt)~P9gzTZtBcs^;q-kN+RialvMgnjbb%SFJYr4|5y1SAFPYBb+9&)(AumAqJ+F>$@On{8jJ&Qjc5i#1;t2y5k10!F1+C<_K_g_t&1<bRkmU9Is``~ZeZ~(k65pyCPX?0bumqahmzOTE5YX?Fs6|cvshNqjAo8ZS!sFy#h1E7XMD^^1unzZ<Zgx`LE%oJ!Ldoe)=@7^Y$W73*Nm>ARMuD%uEb7({0l3<sA-Mfyyj(^bjE4&U?To0K2J)J`rAJvMSunm;VO|A9s0-HU2Z|S-VbN!hX%KILG7|q&8fIL;<d`aO)u@28CKyf1rTzOUB*!Q-Wj5T5+U)0LlPfvsgPFQ_aK`WywN)trZbk+2`_9+?>v3DwQFa?>r8#g2{}ajKfdfw%*j}P#;5p!@Fm#~4(wY%qp8?zov$F^9>;qpMQ=jrft(PSJ|R%oypm#nMYF*G?wRi%?jFromQ&^l@%ezGB=ZcvT)eGbOT_D&#3&OJ9EgED>I}$Z{RO4VnJowF4h)39rx2Q@u23gQ=mvyS0`{&1gdp$jg<jRYjdRNswtqPLn-n!58>Q$k((1B|Ica}|t8tH!iv%R%S1>C=^EI;eDkVbj!q6oGsdi_;iwXb&vw^|jvJH5bk#I`ivRU|4+KMUGYCB|uTveWik4SrUpSA$>wYT76D5)T2`0n*^Km+&XHi>EU*4^r$Ob~}b=N5s=55yETt=+j>=*T^#+cNIWWV=;9+^5`4I+{A(xi3ciHUg!JCe%2sn}b@?IPiGKzq^^B3}Bq98XNkoA%cdAwsTD54YXQ<ot6I&5u#}|K&qe#+p(~DFiwb?-)5~9Zh_Y+W9W{=D|&bEHUB_ct-LwmPDY{dyX>7ABW4*kP4+QwgC5C*Y{b!7uZvYuT4$QLFqd`)+EtE1z)0!ll*VA;53Za%2EAO*1Wyy9$6PNKz8H|;B^DTkT?*MiamJqk?5MhO7t(UXl`CM7IIC*_DJl47N_Rv=+zk=qn0Q<xLoJ1<;o9-+LvUsNn!;BDQ{KmJ*18}trvWDOg(O~?^)#;&p<N6<zCqmYs6jxr_5Rc+4HeUrawBlOYa#q1&nk(h*x~9U2AWqnVzCq_eQW{o=eJlX-7S}c0$P=z{^pz6o~{8{6s8C-<X-J>&lxQSP5puVMRqXCCi-p8>m?7K3bpvnrO&^eLx^h-hXL-;$5`-2H!c!qZqRTfWT`7YlBWyJ@elmBOi7(}0&v^zM7eQRoQ68hwdjw%@7%x~n7%{r`<Br3m$E!(XEglP>Tqj(fecW{kqJRls4;OV&w!D2SyY98(U7P82ZNX$N&C-28N9&}^a}LiE||hPQ&IC7dCRT#vD0?XQ_{OxXY$TdxrL3n+QnjMevf$=K!L^l&7h1~2Oe=Wh#$H{!b8g{E4eN!He~X|yjW6$p9I4IS{4iH-U|P=K7KDzM-H^~gy;u8C^kOClCFjUz*1d357FN-L?SxTb5bAkFJU3XdYKaiE8ao5vdm#m*g)0{G{(Xs(P`f$4BTcIiM9qAvJqL!tw5oAbSsi-b;owv7V-6=W2(Me0emFLy5dsApqxF{s-w9f1nzHHL(mPDUyvw)Gvfuxqy4!namlCiz`o1!LKn(d$4T5Z#cjFN&7fSW2|PibeEs1sIJe*Xk8X@{V6%)9m9tl9J~a|_z}?kN%yj3|K|Nf(@u92N1RoqGxfe7sto)qF9pWbsvwk?rGyV^2ed9yuBkKr%a!#K{x8OIGl*YKDkNk7<&n)yy<kfZnZq5=c`DlBx{7%L>;}6h$M74eZgITTzduqoa)a&FcZfC%P7W%Qv4=Xb<g`u=BL*NB8r(?+aIWi8^V4~NwQ3Cz4W$c`i6(Vyh7`Zw6J83P}evi3ECdxw@05J@X^yJD;{Q{WhHnm`}agR=xs6dk!9~!a3jQI<Rkjc7$YdEmUHIH2@tQnfLM%7~~%EuTl8HU%Yd}tJs)!Y(ZGU}$L>~?A{5nvpQDC9RJ5{f=4T~K-0jCqWPftwDDDwz+PU=8p_K+H)AIyJo7AQ((tbu^z#RAW%$0#AUG2ld(YkcA$?8X~1?)6GMj%$<H-3CHi6+qn}H%5Bbmds=FQ=>y61_V;w3djhH~<f}j;oQUqDsH^Fp6(k&fq$5GW&tnhR?n7u0iIj5OCeg3a;BC992*@}#iyy0885+9RFIO?&MjZTrg$e-+h<B7@@587XUa>7}8FjE^9hppCMs|@OF0;_wYNDX2naFy#k=PEa+xh0$@Q;+}7<_11CITqSw5}YjQjP0xc%ljs>Pe6x+Z3;K9y%8Aj^ah^4a^!m=tN^%f<C~?-9b*_e|@&Syzz{p71Rl%+kGG~qpHl1Z(2j`uWH`|kmPhI@twSgB}#<r(v}56Rxnhc;s-$)w$VGfyr+g*VR!XRIdV!xfFlw8s>06w?bHTGHu=#sO?_Rw9FA#;Zm&B5aHSpPL-)u4Qk@ildGk1Ri2rTKa7&=C1jo~fbz`7Ehh`TYT0(g@cF*04@AoRM*6gHJ-M#|r5VopANtx*ND1C*)eHud|eUrx1q_4T-w|m8&{0*Ld1k*E3on|iyjBeyPO6^251xU0`<PQ=MAKkc>T5pj^1S|II6SoySQ#025^$~pYgHKL$d$!NIG@iOsG<UkCm9TJh;kDR=q-=^EM!;XccujZ-4ImryXH?2aJ;Ggp#jC4+2#3r9raBBZev^mWLGFZ3_ZQ_<VOEKYH-gYjOgn~*h<K6Ea26*=en*wMVX8ax;Xw(pJ#_enVf$=mEs5H5=;8yZP7^Ub^RM%T519lIl00SZ18Q2bK`kmu@7&DtCDVQ=2hO!B`R<!yYP~7no=CM;rV&MkDEp6gJ5A-p@GRx>T(@?Pc|?NGBzr1Z-bMDgkapS0F^Ja5Og9>3EkKsvIO?6`QICsbUtpf=%`b}T*x>S;VN)CsZDYz^{kMRiD(PMHu9pha#U<)!P8*6i<>F6LzV-9Jsrn*C+sH?&MXDp>f5lUELT24q-Bf*q7C5hb4F2(8IqsR9$#e_39em7)ob_X|fT%CNGVcTW`ma^@H4lvciqO;rfe~lp;@V6V=5M}K_X;jk0ptHV)yq<Jz?a8Z{DJ&%U2*B7rv-FY?Fz$<D5VUzhp8^U)=GmCpp0*)DC3EQ#=10>YrB(cviW1>q#BZqSyWA3<$zYS#5N$3EtdraR2huJ!Yk1>l9m8R*hoL%#exWE8CjDRO0jKGwar9xVzwaN1KK3$gM@Tg$zZ>t(3K3oU-_XC_J4-aUe8MUiZm_>nMj4o3vh`!oE}0ClZ(7snHJ6OQpIJuGtNDbS#)?9HuX*5DrI*_a7SfN;u<R=qTd=4y77PAaW-Q|`SuBs{NBZg!OkqZULl5_?Ls#!XNd2$=#&%hz(bo8eb^5L7s;64i%{4fi+#vR8>(SZABdQcrI<Wx6+ggX4Dydd7HSaXacdsPRD(Dk1#+nc^IC%(oJ?p&+aK`q43C)j_EXVN4NF5pMjA0Ql1MSOD5>2L?1e0$weWFH-*9ceY44{G%fci~<**A$^8zG{oNP_yB}OZXhLU?@d0VOq3o3ttrIw3C@p<BLQ+!L}4P(tF^_r?~tk#<lchNBufmC}D;~!Vqu8NC|Uvfkan|xJbegtwMui}2M^s$hX4A?i_D?X?+rq(k~?K7Vg9D2EO5xvQQ@jx@;#2ALlEJ`!{rRw2raEmtx=b?ena+_!Yt_cXv1WO^lR{9GXNDnIHOOMFqyU>*QAZRKX3``0joFZgF=rRXwRESFPr_9}5jdFTHj-&b*(~}5UN{`_4X6<(HDdlNQ^4%Gbr5Jo9g^igpDwMb{?E+p$g7hNT@S-i-cwPZ@xNAAd5xFLDG5}GbV;PhQM$_9Fc<=pz3Y4vGdq-EppZ)LwR}vT;Vj46q_r}%+{l~1V%A5Hm*0%D9fF`V1hJDKGy-BdRX@a=#L_H>51qN)-!9JDe(nyH8DKPVrECEbYk~J|weT2$o_jZ`Jj>|pcOxI=>z9i)I1j=+acEUjay=8asjO%bC8VIq~$2EAap7Wu&7wUz22ZT22Pu@NIBZy#K)X}dcG~|!IW>I6(JCKOi{i@F6?T`^$n?S0L@&gp^e0xv$N9yX<HQdZU*+g$zxkSBT81t^L(iSa%lGy6R@^h<$YD{dDht%-ipAI*4idH%)#<}*KY(@Gzh8tfSCMzIVY_x+{tBQKBh3-J6tUA|*0hfSGX&bTVz+HpAG>|(%sAw_EuNG~BL)t<PFF6B=_x2dmCFmMF*qsXW%IBRfNWYk=7j|8lTOW0L*1ZXlrbwYCkXhoG77ZVprX{Rqixyc*2|}qSm~D#5jh)c>Hilc|c&ZY4Wuqai!9>m;g?-%*^@P-_D__ve#qP4_u*@t^t{BWoiu8TMK;bOzY)%B(N#!x9B!al4$IUXYL|ms6_>uz0uiAmeX{zNq*QPaX^J?G>9{<L1@w!fR{WYPN*B&vt3;w4vF1ZmjY&K7FltCO$I`RO$QA+T^8u|ZAU+`)CPEXbZgXFXKVbc5bu<R8zW4L3c%?>-XhO{$$5BJiHg?r&h8s<2*3bqWa+iI0DFJ52Spkn+iB-P<SEkoL81)4U)EE3rqRsO85LghL`Am<S8q|I@A<ky+{bn?&_7?A%JHb!fc*n|DzY-UrR5!B$lS8`~r$Q_iZZN9a@;{f|o%_XQE$MrUZ=<#ktLC8jNBAi12E0Uq-E>|nRu%?Kf=SM0V&F_jJOQO24b`*XE@>t(vCS^UR^;~yZgklepUW(CnuZLrQ0qu1%^KM-{Hvd79&2WM#kC-~#(Om+JGDF-I>W#klY7z5>0JVEq0IyN{3q9f0cRuapPJJKu%!0Z??q}V!^S-2Lmn7_FZD>yeMB&2X;$HP&YXmA4rLCW7{cr)tSy^_elqZrUK%n_5J(i98!1e@zZUMY@9=$@)0OTMemeZjO2;(8(O;{{zvMC_;?-ZIV_0SiYbbtyuo|*=fRmEz=pesk3m0>Zgor_NsqG;)&nEsM)R@5Ntj_l3)=tDqVi+KT+DbTVWV_+5ItiYSWT7gs!EZwF9n?C=ohNsd<eP4xI)SXVQLPKo96S$gq=KkH05rX5dYhV_kWEmt$Q6s98r#R-S?o?%&yaJC@i#f)e&`DMKC`3gR9lL=dr05R-EWPB@caqT_TR4j_qHPt@ws8(uCl<wjuCt3T5{G&N16|W!70Zgn*F(}uTj$JP(tVot;LP%BtKGjkZn*G&tZWytK2gPbrS+2Cx;-w<RCW;zqK5aE0I*z&0Qjm)`x564^Kt&mQVan&Ox4kFwv`bM0To#Ki7CHtTith&H!9l+jr47U(GL|G9^kJOTqL?^N}}a!DQFgyfk=)6if<1s-aP&;9!J#jZ4V6FY*jF|MU)!q`N1P@A#F|i(e!-K6nRE1YK*dpd6H7jhQ-3t?kI#&D}pWlTSwg~!zWPrE<;Ij6(sA$_GLNP(!~jM1#J+ft#X)r^>wfN8Zd)=%$c^K<=~)Z${Pf`9Zp|nIazs-VonO!0i4}6H+K0u>Vklb;(;yOjb#<SB?Fzi+*OQnD+&=U;N!k1ViG5bl_ysOpeVczDIC;h4kAnZn-j#QI$fK&JL`9;NiFTuWis_HtVQo4RsfS*^wfS5rF5crAy$4I8q89Q!whXFk)s~by8;pRUW(wn9+5ReCKu+8g)nYd7BA0(yv}r1Lhi)OW;<Mq?_d?|g$GO_0dwIq4!?E23WxuwizSF&Qnz8%8<bmG*#U<kTpY;=QzjCIAHnGq-tX!pE4R3@I^-2W`bgB6-{N@K5lx+_4Z5EQjUN%-y!S8Cx<OA=VE5sGF3d4^Hl(^VnC*t{e>VNyDeLKP19>(`T`)~S8Cg$^r4BHw!d18bA7HF%rC0$3h(WDb+C|Ec-)ZjlYX$yjMabtd&Q4c!ie+FSDzvO%det11jYC|?Q3^~Z35tyWGwnmbNCAD7wiaAS60JUnf=ztd5piMX{~%-8imRSqnUZU3(El6kRPXFowtKI>d&RaG9)O$beHOs(Xe-YuqwRm@p&t82&hv_5t2x>8M3cRL>`)BSdbG`67j}M?J5%rSeYa|>i2!*IUyJPKLKWQgMpJUbkF!D1_h?Wl27rc}qx|8q>Eoz0-p<Tb8+|k<ofg}S!_Hmkfb3Az&HBuY8G^W5rqK=}sa%l!?5pi8kC&!nIu%XJ7V@EJB>ls}(A-*zPcS9TD*sjReJa%tamDw@>w_u^{dbJi)MJTe*#4;0X`qC11V-p>)DNZ)XU^baAf_XFhsv((W@u&yW_NMY%e02p)u(J5&%;nr2NfY@bC2)^Wi}^#0rWes=5DIP8jH!<HbRA;>?LhpL>k-2{e6c5;0PRzT7lU!x;Aq4xOa(uiG)bn^uVU1v~V7%eal-=@8VkSLrPz`L;@ikWP(_rT!{YJ>W6{*0RzoB#iEG$H^?=Luv-t&q_U(wS&RwyY=@%)!l}>Bh|O9ec6gZ@VvWlQ{=!MB0dI>12c)mjDKEl#==YA<*jmv32(h+;Qr>o8b3$Af?T;z7Ne^Wr^Z*fhG*f(#B9aO{d`j5xF-iEgc{gGE>q~xzD|UQ5oISR;wTfjGtaPX3A)aURu@m%00;q}@atOeF#7h9;opgBvz_b7s18_Y+-Elalfcrdm{|)c~RiZz^gJ#4%Dp6qmw=8_8nMwc9{=8wKq+bVEtSb`@P*~`vh|)t<t*3^fWyIqv!eJYAV`GLoSPvGY?Kh2^(aBDK6s>-o1_Iaa{6@nJ3kpD{ABLL6;$_6A6dc^3K9@l&MW3qt1eNR%&y#TJz$l+@Dn#i~e#5w6h6tCy?*HB+Ju2F61^|rp4u6(dboe|Qcp3<XW3!9@4W#@QMmkiGnmgX$p;4mvP)w1#;BAmSM6d%ZIS{gX2OVsB-cuBpxm0Cm-w$R|-jUL<1g(wwK^brOs}IskcSI(rN|ov9k#j7t;j~i)?~qVw$>8Ih5~6v~=4i(|>y`5ZsC&@aiSr@wDm!C;yAE8y{Ot=+;llFkR%L|6+_|>?2`su9#;;S-(hl0H*ht$WadIO2CvkiIez`hIQrK+DX^29Zm@*^Yu+1Zj{`*_>1lTgtTzCVOpf;(uQGnMvFkloeW)46B=FutSI{e*>1nd|@l-|TyiW|k@5Q_P|x5$5~eN;31R&Bx!(c>in2>~dS&P<Erl^+VZIG%4h&FZI~guI-heXLk;)C4ncCKPXWLqBl(eQ(_osmswJ)Mx<A>chX7fjGdKdhL0gf;>?TexX*aOimI^V;wGm3z83G&aThOxe*#_Ssh6~Z{gn!Lx*l+7EJs1XWOs|YYMFgzJqFAoHzA2(RdKKV|bVhGyg)TPn|T5nL5>w4BBvX_6#y+ij26Tvol{Vt-)1gz3_H`vgc=B1EIR;0lo?sNN{9zC+WyVZ{nv`LvvNN)w*2njDp0p5n-NBOkoLZaEpcdimlVW?#_k-EEer%%m-~}L^?)r(w4*s{?dk9_*zQ@%qv50Ky6eq(9+r66prAXA$iu~WN2LH-cUJn^&ewrqb*G$b{^+pkr?PFTpEM+A*C>fnS2hH-Ns<1_XApS09f0&e|q?EC-2v<AkhOWveS^ibYTG)o5nn!#l}i9Tms1%cz!hEx(DzQaDa29z?I{*-rV&aXW82YWghs{^o=zz&sh<CMg&4m5Jiuvfzj!hy~gV^X5a|L#?v`A)IUs@q2JZL!XJn0UVtDJzBq<PaT!?e54#{bvV<+bnb|dpv}5@}z%#wX32qI4YWBM|Xp$-|6{%IVog3Z#*lH`TBwQw6w-edqgH1`ePFY=ptdI&oC&Hj;%6W(du5))DDra5SQKcOe`r)pX;Ne75(soNT0HGT`P4eO2$EY2FP>Z?bEkI}KoIyYBQliX22JL{y#5uJ*WQ6x3lxaDrEF$zWEFeH)VLme!<6v2Z3)n;Mr2acbmX*=IX^<HX<3?w%Pc5cFIBkeF<Oh&#$(SVlOLj4XcMxwsBA%O%&^H;5=f3{jw=4q+6IOZI1uMJpK^?o8#zWl=G2O9<L>-c+$LDVC>pJ<6L-X(mo_p9Un+Y6n01!h3H2-%`XoH$kE;)=A)M|;q7pIbxi5p#KLod56prgSmn`yGBszHuR*Z^&tPS2t`)#Ttq>=72de>{Y71HcGrWR8}SKZCk{o<^HgV-ci()F?`gTlqpM#X;-1#u8KsuIIZtVR#6k3mVSiq@qCjNv_*4hCMABBep3OAY$oB0~A+b1eVslKCpf~oN0ubJroE6c4qyPk6VFL*yC|<*zfdO1qq})Gw5Ge{+dI4<sRVEq*mVT1i@{L#?g_@QPrCE7cgQ;?UD>1OMfj0Q#GwGdY8PVK^jpEsbg$(nJf;+#(kGGx)zfejt&+ZX2??Ie5AN-ItJ@SGWN+8njuZ)1i2Ooy2YjYO-Cm?$YbByuaFDg@%kr!KRGW=IgH6JXGkwevVYx^i$SnGyizImgI4%=_LBihqdhqAr1^t!Ypu9dL&Arf)r)|D9m;aXdB;j$ydAVPMNTpAj&}{}Sd1H^Q9s6A<2SrtIoVHJE#H1#$+lACgp#>Q*YQK6$>V{0$pQfxml!;<8BX}ZN=^bX{rgQ%cpd|@wpsJ4URrF5hk}SX0|$(DONCyvCDaLd^ULA5IcP8AxB3^oqfIqbvCU6)7_u?wfplfh0^r8=3Ep!3?ijC-dqBdP(?yEAuV}v`A6YYVt9W|9>vS1(x_IhD9>j#v+!E;5g)JdpV5)JSP`){#WvQ|o<NHeIJGA5oXhvpv?btyA8?+CY*9y=kbIj|-UqCGfON3S{+((JL&;KrCM?izUP*s0eK3`&yz?{QJpaIqlY80QS8GSfy*ef9r576xmePUEt@@Uw(f1?p<Q(EpRUNCAxUf>anT-A|K0U#X^Gbm{Rx{NN)=mv~bKXBOYq^2Qllh_kh*m%hqe_G-MxzI?!6N8v{>4)C(_etkCCqX2R536DzfDU}`63C}OANjzybyrvSYUZI;EH?@w*WC))DTHw#?{J^E7of}qM(`uFuLDY9X-VS!lf_2{#^|;S1#Ya%!+78f54hU0BqZUVJr$7>s1V;LY360S>;-Ufx>deqHt}}|37*q8%t#T**e8MOWVhlD^V^a!uKB#KGr384JhDU|5*a2m^iCsJJWpieF;5nTd%m+I+NOyBKZ(e=>n!43r}2KOeVA##Fvo&IIgeJ2OJnM!=b=VryNe%Myphq2m{3T$;wzJ=*f6TYu>O@Le$uG1`zU2?=9J}#;7%O_!80ZqjMNz%%L<1f=uzpO#*5`hHJpu6{;h~M!ssnuh#!~hOF2IOak_jE7x}S{o}k`DVtL}dE&KD>g0WJvLa^R2WQSCxfN~Lux<M(T?iL<IFGVEUqY_1)Jz>!nj}?b*Q6}CU`iC@HHVwMYMbMo#S=T}-AXr8;vfxEb)>iF|W2V{dV<X#&F|{EEOz78v`1fy;XfmSpK!F6<y_`Y$zUA&?F;}uen>BY%AoC%=weR3bspiBGT{qR(GJB)u=v0qFncM$fFftjKUZLlfL6Z&1bJ=K{bMOoaDfmmA9ktJAM+^$1U=qppHCyMA_I5t}Gjjj=++2waSyOu&G3!^{t)zsyvd(uM8lBnd4<DOQ8NwBwA7UYr59lE|Bzjn&b!>SA*WX*|5#VI<+?>Ls5keb-@CUzC;<_G1mh(#rYNS8SsIZmJH3{Ta0<SgapeciQ4JaXl<Twj9Nf;xB?-JZ!Twif*Zrnq;i8<I%nCG|$EG*ceAoFGZCdU(kNLhD7Cd?^`l1eBN2RDRtC7_PpTkHotA?QsrZUQ%uodxrGwC7=-?pF|Kd-ya_M5-8)-ieVpN<5ACF59xkW9H9}$3~nDAlJC1yS>R?_gZQ~4aJc2z*iFl76nQWnihmWpAPHi)=7{OU>6Z=hM4yJuJhj)X1hx@VwCD4T;_Zh!U)}dNfE3k(EH|O(pqn}k3(bScU98VSY2V27GgcIHax)?&M@k^`Gdz}bHu7MIaxx`mD02|5T<>v4+2?%>;Yn|dbRk3gY!MLT%&}{r8Du7v>f3Y+0z;gBo0ZQh<3}|c^N+ODV{j2o3hhoInfNpZq_yg&8nUWr}-+1WnN)Y-kr<Gf?eh}(L|Sj|C$K<7fIiWRY|1xPK<R>xR0{9vPJ#WnWhalC0*yzs0Hn*&Z2hqp~h4@33QK#MfqS55M1D9`-O`ZE!L6ZbFE8cIPs3vB$+hg0{<Nb*Tc;z9W-KtM!V8BIXOC<37zP5Neh_fuCV`JckUO1R!daS{`VIsxdg@xd<FBrl6;;y-oyW-P(G4Kpw4wGv1lhU-4Jz2mUu|KysUr3WEE{W{=7`yS`NA#4h)I=Di!aSOvg{jva-S4g_e4&dlKhPv=~@jPi|gL9JpxCt@g_3MAg22f;*omGxu7!-?jE<vgri5ncD~P^4ZFRYrd?r^J<i0v`k*56L1G=)?@kFO^v!6Ff$EUN`sqAEW!qOcQ^6*J60xmqaMb?fTA7S-}pb~>}h^Wapm(-g_^j51@KR~&FfuzjfqH-FAV#D`){R`O|mgFJVCDeFmr1>q-6u|vWrHo8>$Y>X5Wx7LYp%ZzFeDHK&Zk#+ZbKXu$gq=Z-7o7TojUG|Ca_QL4X|h#S)C{dW9EP`~D6Q5j$qU)9U+e@sm8}t{O_~H`zPEhnNMy9t_k|WeVsDdSRJH-lp3|Ca%PBCgewzS{!U5qp_$`PX%oP^wsGa1JQEf6kni2r&6}il4xbd9>k%eqoUPCSe|9_pNOksep7oDGSXY2Wf;sT-M&@PZWjtn_;#968uyD~eidT(yo&eiN-2wYnWrHJ>?)%)-Kt^sDjW!}zI1>qRoGNP1BGG-@d-bYI(`4`V&=_AfPK8Q^J9k8kY#>k>qT(=>ta4&%zRiJ0%d~v-r6Pe1>yYI$IB+<GQ_Xj|KAi`0#)<Dh4|Vk8!rgbHIi*p%Vyo+Cc{sQe8DZ=D2=(J7Gl^ZEA+<4lYccG<t@<5Q~lK=G4IBHpsSnXXj}gG9KY+PLg>)gsH@W&P0%X*J+_B1WedttHm6|{jT<8rS)vIdN8Fb#hfjRj^3lO^h(A0EO2<eGhsDiEtJT29-<0^|X!JYhzTNqaFE6H%+g6vQ{?(Xho#Z$buwBI9b_37Ce(%sxlKg3iEWvTkiMG3Q>vayGM8?@DQK(N(a4)T~)Wj?0P?7?zTvb7JpviT_PvpY}?Y(s>TP!2?Jc1nOT(FV-Bx9z+Pz(;7WOU)-kiS!|2##VGdXo(9MR(T9(dIzsU|0U4J{Ard^1d?>X_SI7QIs}kCbf(W<Et(lN_x=LII)M|_k>Fi{!-NVZ3?Xi(w7?aIlcJha$A;s7&Wi}&U}gU1+bW??qO-k7<DqK)ai@*Sfc54N1flw`a{!~jB%QC-r{EslyDNWaD;iuITQe3Gt~<-qtj)*{;(~r0N2pIGDj!pUt+yR#m|etC!7O3goZ-hK#a=9_jojeKsv&Ql;9!Lai)2$3mcH9w?t}D3$$_G5qZkiN2m{(^OFsOqAy8HQc(>5m~Wf&L?B!CMGDA{cg9)QV!-B6FEDNw(gW4j1*dn#68Gfjx2!Z2LD2S$LTmR^>o-xyzQ-E-W@7`SZR=S1SIO2n#v;t<RrWMPBbzoaVp@zozxK;wY#J(Nsy-o677zdq0sbS1otEt{Gnwa(Sfp)s(a^P|@dZ3>xp-3;HzJR6Pb#ey4Uw4*7Q<05!~T3M3=IQus-=A1wcC=Zm$UMyl}K8<YWKQKZJ|&6q2g`0k9}5-<E%b8O}Mh{%1L?w&<qXzKnsr&?Jr@MNl0ypbVtzA3b(It1NNQacGYq@_)k~*w(%*q@}S#y?{MqH#?!6fEvnr%dLMQBh;y@<)NQOWh=7T_ICu$X&yqJ(Dx20AmnRdQ?=t7$OfDz|Z%kWR%m}02Va~#I7L(e#?9Lm-mdBf=ZqMLf7d$)4jLbXaWWFxyq|Ihw$jotg<_#G%C|&GR7>i)u@sxxZtmK!uks&MZet=-ZP%;o4?Mywo-HCF5=eD14wsMG;frJia>SLG%ze*1hErW7(GOlsF1e*bNc|gc1r1CV%ok*nx=Ij0~?!p0TP5E=uPuazE`fefhXOMd2G(+7*v&=5lq^~R;JUOAr%5n7oZ7lQUC|oTUAECaLi&@3nA{8%a$}z_cu)p>&y4W`bK7f%nU#M7DCc>9gcxT<OJCfD0y+*Z}0IYdTJA{321ZJG@jSV9mt7NzF>7tt^V~a=opU4xGn=j1PS;ca~O^+SxNH%#i3e<NC1d1nXnwEVK+zO;zDhCc1Ih_xyxMVhtBJc0%?B#s1CI9k80bcFkSFD6R_hN@p_t1PTt2Gc+tCeY4SjT8-%PceoQd)~lMuC|M;t_*GKxK4U`Hv-2yR(ahp%@9vzlh)*AyB=jn;qsE0S&)wGP;{=5m1Y~-2{(fs=sb)37rOgAx<AiWaojU@O^OXfamGl?~Xf-^6QyyR%9w))rvX*gy4?`1y!u%$DRtz*q|F8?>fH}BPLw9$_>9%9H~Z;_NXA4HMGZ3?qV73;K}(8@b43#C(BttA;<KP221gsTu2<H5dqG!Y80DO;q>a8S)yENPU^crK{jyiDu~QFg{4%&lh*lk@QQS>x^f_7T~Bj$`ANbCy$7A=b&#1&07i1wl->{FcfXW`aE`AkcFw^koF^|)7Sf9&v*6SM>X-D}B$@Xs6xl<ot*n>zp(8TC0>W~-tSRP1Q%ZPgE;u@F-Tcrls!*6ybfg5$<Kw*!0{v13|Jn|!mbtRIVgBayr@`Pe@sN=SnuJj<GSAmZ{kjw0Ojt0f3vG=ZJO{0mPOwILf(s%$TwXX|GhR5$(E1i>y~)XvuJ3V9CKaZ?BW@F_S0E9YChV@RFv$N1Mx2z{ty3PsqpYYB(_o=yyZgKcpC#NKK@8H!lzAc{DK+e`w+(g83SD}TQdQ=5@!Pt|mx*xOb^g;iBRYQufh1yQ)o^G#@0VLM5nQbG_+P#&HB@(=JwvJ7pJpaA8^Ce`>yt(JC9$KhQeZl)wU1bD&|<OXROXCLYOzv%Jw(=`pQ&U$I*#?<6e9n=G{m}W%;U3=d$ci|rCpMbB!zpuRFtaH{MxJ7tAnp<pU1HDe&P4ESXIu&Qc7t4l#b12L<n^(<DquOYr1o=G8`Yc*j_Fj!wX1$fSMJWMjwPv12MjTU6SlHxEGds4~%NdOCzAlZG^k#0^OOtDEM&1UGIU~>$&Ft7bA0dd1=A?GB3BAaJHYqL?R(W*)YZx!mRj!xBLpP`(3x!WE04NLfFyhn#8*$HZ*xFQR+grCG}^Unfh?MO(AaV6vVz&5SzP;p+ezKXR+WhOjOi7z)%_k^I}^rDkCDEuMc*yh5$as$JR+;w+N52QBGqfoSd1=rh`6(g$VaCbHQvQU1%m(_IXK72j}b}`z99oKRz{h;uwU#@u~;-ayKDe4ZdvAOWE(Ob|w>MUe@Y~vGf<@!(J<;(PKf6zwtK^i;Rb>L|3F1Sh~U8nB%~N=^L?UUV|E42V~%I>;tmBWYlS%QV!t3oAiat9&^<9iKt!fEAas7+YFAQHp+jK;)uG#NVp>Wlj4nZ3}l!)_YEyA{dZ3y&@ehR-qMg*s=Zv|n<<OD)Z*8^GE7J9sj8IGrh|N4xBen9Ax)CN;BjApR3L~|)>d-NJ<h<aD2p?&&d7FmkV|-ks~Jf0m;h&kp^hZt$5*i6a}KWvjc7E}iiZIcIKYp%c}x4#p!DAc?AilnjD5I#M4K{+i<)gu17Z)#IypVX2cPF0#A%zBG+!@3m3OlGCObz8`3)*lR3`o9G)GH&$<25`tbv1|p{3U@DF$G2X%*m1s>qk#8y1HFh9bgJqNSOcho<N%u$~@^!rh&hBf+ZbcVLZV!Ij7ii)l)*PU9-MX{}Rx%O#n}>g#SnNuMp;<nE*kaJq6fcmy0KRg~Zz4orsy)ManC42>|C`8!^*CClA8eeO_sJeVz9H7a$~mB@Lj8}%sd))s}AisP3BUeB#DQSdavkT9gXfRY0u9Rmnmlx-7A?2uRmGbS@*w2{OJy@*uH(4g`ln30+&vpjhnQ1jyXD1$38by5@H?FP@LFp-cE=4Yalt^Bf!^CA=5+EMfNmQkh!CWJo&={1(8wH27%J$d}`2-#w`m3ep{vtJs4VQp#Zrcbb$053cW3(6S=VLv_rJ=usOsv+mciwD+A8)bd!$tMAHY$3@T)=9a7M;;d3T&O?HHQ*#nNJT=(+~U2>f<O3}E^_J(e56Td3)rPot%<eM^3$U?Eil`G=MJ|k(P%W+yp#IJ!^(FdRK;UxrW5n>L-_q@QyOwgC4>R)H5fT~#@j0dfZi!b$O9l8LLaUQVvO|c7eSt;fv(mS7<)18k4tGGuuABAuQ&mL2$MSVNLg>!JUPCGE5SEeAa$K70U=6rh)R-z{6zw|x@9m9xgbH(?m4bsC>Y#b0ri0N3z#C2-(T!(`29DuA+N`!u;CC1-CJO{oNT4^v4vPKx@EsGoaM-9=;GhVyS)E2c1O%v#S^d*ZnfULt^7F-8XkR1YBp7kH{*x-3=HnKGhVr}+vgX@%VurtXnM1ZTz{m7q3=xQu)~(Fi26FXy-au*sHfUJUjT+X0IZ!=tqmxz(GSr+(_5~5prReces|nnb&1ZD^Pbw#2gsXCToUDJ5%PQ{y_H)0=y6JoH`QU*X)+H95dv&>>QhZ$J8%q9>GvQFnJf=!NM6aOL7+TEZ8e!BrEw?AHahV)wCdAQ`8oTmP+5sgaIkLqK!RQvS<Lb6-nWsR0|Br-W~Ewvr7APErZr!}oO^E_gq#l0eN^&<$x(-5D6cDhg&O&WFXKPwZm&9PN0N4jHMxCm?%gnp3wOWj`97dZy|WO2XsC<TXq(NH*d)hG+#jLg3cLrwXERW~_yH?S9a6Q8ZIBpvFKu(y0;qqTfg=;(lGV%f!oPqwNuoQ(!x+=`=WHmLT;s!F>HQ>ld=wrrS_vk?usf-+BQw$Z{3Uo6?YBrhS3@9Y*Wq9+c#Rn>CY+9DR-90@iAMWds;;~%a{>r(jZIfc&}(Sdm>ghZiA)x#6b511_AwVK{*JjDQco@__4=aNxZFeEC7*re2Xnq22vC=*uTiQR=S9$i$VWyX^9{qu+omX@4g<~;)DyFTCb2mMIw-Xp<y;=+CR*LXD<$cKDZ>b;sJ^{NCIJJU@{z~c;LM;JMh8s$LQ9*h3+ZrF7zAe6`%DpO<Tv)0zgtmuUZYn3HP(B5@&Pt=F5NS5paQeN?L^#FqY+rrI4~>1gn&zh<qNQIacRUJ*8fJpiZBapns<dv<uyVsw{PxQf9wbaA9+l+qpD6N>1eH8FVT+9{sv9W;zuv`@^g}iB+C;?yL^5eK+Uc$V|Ed6S292S_QZ8)(WSWPaw~*5FG+OpZvm^ZA<W-RsgV(tZCO<rM%Z|8Vt~#+IneA7(gdUT4=ptuzw7cAalzEibA3ndoZCs+#${7=_+pJogIIQ_zMd>2QFy5J|Af)eZA0lL-VzlO@(-Qc7Li>cH^bKlO9b&YMqzUhBn@Sjv}%%P!<07XSKQ}fkIf~dmwMQH93^-M->Y)NDF!|y;h!e`o!c%5ZE0KaViNLpm1_U*r3!&it12`K3WlKCDjb$F=j8VoQ+mY7Xn}PScb?rXg$~j|3@2~1;m7H`)S?y=w)Z6Y?9_92-l2(#Vh9jZf8PFewe!aW_nJgWkWVbYW`c2#-$`Ld8DcuaA0hW7-%c^qJVk{6QVD&#C{SGz*;(nqU~Y`$nq66U4oo}<Rz&LBDXJXedr))w<WL+P7uwEuA$XSRompHIGia63<&Beuz}k=ic$#szwAC~PXo%ESA>RU#b9CdqOQ_Y3`ZGI_pMDMs5J`L(k?^r6ns-90nL4)vuALMqPbFpxr9bh)=oq=kG&3{}`lGw!j_i{PdqKndT}+{I{ZXGQX^7YN7h;F|jBf#OGa`qFG%bEmY5Ypl5i=5~D|i{rZU)3M0d2)4Bd?5tucmB`iRBx1BtT?_>w^U=GN7AC?3TSatsH{Tp#hsQ6tRBsK{sRE<8ZMIqJsU417v2mURM}`R<+HOtDcju5}5XlB)SyzPG2iBhF)}dY8+EWZdIY!M9EZ2tSYShUsEWYB7REjtb!_ZonYboibNF6!0)4o0t6cbIn2a^r>}JojyML#kwO4oJGqF-Zw$<)j*SUsE_MW~-|F&|VH~O`SeF{bC(=FaQ0+DKE*MtT#jC})E-8w{r4DxyVUp32g8zvI;K;Jb(4^3hEHa@H_ER^Dq{#Gu^A+t%T;v^+?i}c7ZH7Wak-=_FaaP6^YfBx1o6HNx8!K`4?Sepp7l$j-xisN`!SvKfzD7I7)<#ZKXir%J<;cPh5kr5c0~^YqxJCLFwITvT?QnR)93y}tAe$2o8;2LEUd0!+FSo)!5~R{{j~niXh2N1m#eng|N$YDQ$VG^s8z2O@ZMs#Evc9$Fy^IPwo+m;idn%~xkl9G;?}-kKQm{^ahQh6WxW%rCwgjs7i~lR>#c4$}km;}?KkhlY#TTG280R9gTW|M>M=Gm6TKH2ufdYIeC5$whHJ_7BY?bu`NtXf*+xkk&{l9Ki?&fE`BwK90Ev7qBf^aY_MQGaKmH!N)0+S;4#x3pu6g{dgTT>E_9gp9#N#-0Og@<690=z8&O1{J)KOkv}Isj%MU|b9%M|O=I5HbQZAGrVn4QpS-TM@~FImQCDw0&u%{hC|CJic3Hk}0K>l6+H;^Q?6Rz_i!|>H+xy^8xS8rGBPQ#pU6=4g2ME$gVXPUGrRh%n=KrNvQ`apirGPJ!oTDT-IxU$LiMI*>#uIKQLs1J{Fe5<pFh`#bYd=Vb{iP?v1StpThS2`kVj-Q|Dcp_f+>S4c9eaZO+`P@;Xu&RVcNl5=dw!AS7cl-!fgBzp;Ji?)6{Jcg}>nO&kyCQ-RTW7tQA|Dfafd@7S4@|GnEbs&~5ZTzvUnb^q^mnf>b7Sal>a>c}X@!?`X^1H`E1+#Bz9_ai?;eARtc=8sb8W5nG}&jM|p2Lc2S$S)4_?cNdH;kV|iNNHwb!hAHK&r{AMW89l+vV5l9zFA$hbxF5pV(Mm1$MQ^2yi|)eF4Ly&skrH0zY|?U8X*$<!*&fk%j12``&+l>`P{rIFXj6?T5ir=TAOEaQSP^zmC@h*U31-z>-sIG|D8Y{i+5=#Dm)jpEY~oxopZm8-Mz8Z=~5VpK1fZ|;!S*}jplQ~@L(z*&2@DoG}dKVcs>-$iT=fzbE~bLH}#wKGjc;Wk%&TbZ+$|5f{q2j+E@~78HcJkBW!fiaDwTZ$=a#8o6ffRr?=N_E%Q~``FDG&eQRH*s_nm9qN^f{CQKkHWjc~yFjMnbu8PSs6Yg|b9S{ZP@^l=d@;Cnn+P&VKJqUeMpFcv%iu!HZcwRef=)83ZTX>?Vpm3;g(DAr;aA^&hI`7xGEUxxX{D3hq9t)`7;v9Ce{{<-pv1Vv~oZ+839*K8x;m?@(BNiN(>PxHfr)N!EnwJ4>m=ha?b-ApK=K?*7U-z8)PV(UZs<>DWEDh&LcwU>cTlXPCBJ$^&g(;mdFd)pvGx5M<QEp8&OYd}OO2XoQ^L;(UEDlfQ)Uh}f8wboX*V1{qSUjkTwPMIFD~3+9%Ibg)hl)|Etv*DStE@~WigU6R+lq8~e_`#W`O4ffW<S78q-*AXvg>`3P`8HSGg%ZZO<@Hc6J7P4>+W^f`b49`hiGJkWPya8OlZ*F;=&I#Z3Kv%LxM5~-Ovr*kdU~^SR6P|G&go`TmP|J^Hh0bgCt=cv(qQf<&t{AZ1(ldcjr#-XMYe9q;`53k7HdF6}lIU#aYrdY}e+j{+Zv=ody=8tG{!}?&KHMeYZ6?R6+A5zWs9;c5aHu-Vj?!&jFt<>)&FW)l{Xi<LAcMirls_c7HPoc}yFL3A1?@7?0yBtm@Je-BFVr6$Enu&Gjx8#p~xXsp_k`%bV_Bv;DdYqY0slcQl!IS>Js9_tp8mDTqXzgF2RkWl2k}C3RUn|5wwMyFCp0`=;z#FJpG+0V1SO2qZ+wDdRDv?D)~2{hOz{zkAnXWXE(}8F|q$zX_9p>DfuHB0e+2WaZzcyz1EV;wzqIp-@69je08886D+HrEB?pg6?`igIh=8sy0oH&)4+r%RhLH$cR=LOGAb>4|Pa}<B;YZLLsr#_uIO=R&>nm8MP-13-<$qh%N4%?%CUWbE>_k23Cit`CFgM&fl3z)@0sHry}$H&%dnA88csf=P8r1m|pzy_?o%?GInO}i@MW><Jsaa$j$%%+)R~yadqNwp2zE^PF|m}GS=mFoxGIt=dtau(se%_Z&N4jUB-c;!N!vyl#q}RkB|^5gbKm`)wVDO=X#_}J_X+1@5b(!_cp4xXNzI9;h0bY`fMJEED(s2z#AAc7gUbQjF#aU-<W|cqca$jxfgd)-S;<hatYcn^p+K4*q>EatYQabXvS`AOn?C4cQ;^Tqn+n#bJj((@ld$VHnQ=T2A65ttSatB|6SJRpM7&mIanak@W9TS*i=|Jn(LWQeY!lS?Aqz-0n*xJaVXvdFKh239~49vUR$}j9G(W`k+3@L+8A<sULF};oW**J6$_B2^XSZ-a}=tME{fZh_s!F^x@`Q;bSAkQdu!@UDu7s?zUrn4imQU7i|V#XqmR+QX8D7S#<S6U+PJvt&du7KdcN{Ebj{z`8q-!C6@vvK5BO~X#{=tD3DLHdkch@*Ary`Z;|O7>B`hN%P+-xS(v*_R95CJm=6Nnlg$>bbH+}S~0zC?j#e2O92Omv82pJEv=Bf%|F3kjpA60{Socsq446|y=8AvD@7zsLDw5^yXKp740XQH?+uNW5-p9%D_E>;^HK%Yq&gwb#uGhLWW=A?NYk41M{ZJSHcj*f>a!$#H2T6cy%FfuHwK(NZ#%H+cGe#_QuZkdi9o84klmx#>SuKCVwyWIBHpqcM-T~{l;o2%OX-8Oh@nBA$Wp5DzSi0mrWNyR9vB%)Me92JO&QfWkkG9mz_GL5Qg0f`z_h!|B^P=QqyiIE~kAe2gG#rL7AN~~l;rD7F{GAUJ63B@1-O-iF`O&CQ>4-={qO637!IUpFKD-as0j6gIMA%Fp>S}ho<YE&L7%?L)xO2xr8*mSZ=f}x@iBozQgTU8w-4hmx&9;FY6(nmze2Sf=5Hc}y>h%ith2$B*ds+5S3b&9fdft6ff%z#ovNr+LtRVXD7A^;*#S4WkBVq(I<1SqLWI7ASoh!TjBQi;+aQ7A<qdJ0fdVI+-LiDZO}G60861!Qnt4<V3+5C!%CQgLaJTp)RnGF^r`AZXwL2PUYD98g`9ioxc(Hq(`%oGS*T5)Y9J6$r=!sX`4D6dBhhf``O`$VUW603-o?B1j+!fReGfB4k{d2oDzpR2vSOtRfmFupEGSWJI8NkQz=rE|Ck2vM~~=pgtQ9qm2NlRB`UdF?0d|1OVfr04N#_2ct5fRMJ9A=>f!~ijjzrh9$`$MKY2@3@HFY0x$qTLI3~|0A`l$jyX8j(ve*765Es^Q@U#QT_EAwMLur943%QRGPP!LunhaT_e-~4)9!nSrJ4)Yt&Av^K%hjwo0gdvoB7M_`|sVQ$=Q?&cpPPo@Ij$mjV*IRIkIZFJ>_k1*r@cb7>+f85SbE_)kdnBje=P_LC9X)XSECaCv#LNtrc!uv$g(kAU%23FM!F#0e=L#Vw=PmrgML!>h>g&RdtDO_DBipgob$Bx^Pl7bPd%w8vyE%&9O<FGd$ADn&efaPHnc3O$+v8>_N(&gT}z)+;0oqO<K=yfF=+&?9aF{zw*jchK)0PEKd|rUgR)`+>e9wqAp@+Ld-0Li+c<Q!U7NXEV-@X38QhD$kcsK+ZLZ@Q8uxTM`VF~n&3N+*3I14Ye_=gGWWla$35-B5I<n+;Aa4$=~{s~xXqkY{UBZimLXYo^<n|*Z21;cTShB6%-rK*(}7YW*ZPi5mls8d`?*OcKza)H0V1CZ9th4x>?)*%lKcWv6EMH=6(#yy)NwQ~Iw0{dy)R2<#cs9%>!Xj?$S>#ra4UGKj&hbRPp{Hf7okGsg?$F?806cAp5*;wLLFAC(Vk43tXXLZ47?Nt6$L6|6Ti7#kt@x?gi6ZS4}M7Ri5g;4>2^K#`0DDP?<!X9<2h?Y36HQvLdz)GuPxrvO+^$UA$9`NGi3P}RdKr^jnzK~GNqC~R??k{!0#?AoAusQa>njsxpc#Y5A|-z{Gchf*E-v$SX2mo4d2B6-i4TVpz)JA(Qrg88&{P<^m6jlI>MWNo)8IFOYD=x<F=!E7RggOu46nYdtfvc_6TDLY^v1CWXW6uN*DmrBAp%Q`;w49m>KB79Y{p_Wv$9A$=q^usun*A$DY*o3yQ+=IuG9jG)i&_371#NudfSCr2zwu4#;uH&{~Y*icRjwYdhhsf*9^mVq=EbOe-Hf4PcXtyI{F`k!OxPFz#tx=cl;F7V+j3I5<KekPfH*AloVR!d+c9zq3*3=G=!bID9B^fT5|S;Ja6589n`8^Ug3YFwQ&mBDv5l+EA*FWAw4Kw=Hj&yJHt7*Xe_n(<-!ZyY$0Sjm1#wL|R~0la26X@v(TF=H>G9$0gD1uI7UzcCe&T>Q&&c?Q!;*2FMDNZ0&!O7ujajuxEl#viX!KJE@nx4gZH$fqzkyC1!~Rs>~{=l(o5e#uwNH04We=()MP)YK)*4?f!_|aAPT=Zn>dO!pFf=R!0hf8bBnn0?x+_ku1Rp!hILOkXQU?&oxQP+h8UIP%zy)Hl(b<nCMl@!<r|0G$P<Yp<wtM@U)@q0%Pz1H3VGn<D9Bs$n!cf@%BCeSJTB~cMOw6O{GPUYkN|cAL(bBLl;f}-qu>uz4OCat2qGw&q)Evg??wGiRZ_5dryhX3h$Mw8W?&*CCsKzd!5qdTeleq&D0}G5H|%$s*lm(GsBQo{Mnqa=teK=h8TKMSJ%8*$E*uAJuCR4_|3vKN00lxM;A+OKwiIYFKPexiqcdhc&@wAAwU2r)^4&|MUiZojbxjsA_mB1fgLzvKX|m8VoN1|9XQT#W*M@pxujHMgOY=>j4wT95Dnwxi@GD%M00c4vzFC!S6DBODO}JwJh-l17*xIO%Pv=u0Z>>l9t;cFtj3h#pU?!$|Jr3fclt0J_D0Q4YNAlkwN-!$D-Mh%A;%ck8D!=*D^&Hu8dX^|0DlQ|MFY)el-IQC8v+Il`9gh~Fkhitc%qfghUp?)9c!!_tbLuU<>uW9Af0&T$BI#9B#k19N|4q$<m=evEH_8IUrfL360T*Ze+y++!IAiOGD)un^My?7N&_#k1F`)W08Rcy3f-1Jv4o?6Kp-_W#>DeMVYx0Xi&_(SU<3*G5Z$$ptX4q`#u6}f1{mQvxFORSd0P2MY=b-Gs~bVc-ypraOLs5NGRUeV4dS<+p<`AJf-PmGZULA|kwFSj;}(V>IFXSymYM?-NQ$$PZ~k;<NI)BQQGZs_89L3_hHfX-{T!^)BGg{G5^N@S_8d97L*Upc3<4SqHAge73C57!3Gx_Nn6-~<#LdgOVNbF;Ylct|>jI$==$_iuf>gQuu5U=bR=!480FuZHBV<*(bYQgegrN#yRslw87Jp$WdTBwZ$~x}PRtxEZEDqH)GrO3jlHN7b*cCVpIgoDhF6i&IatqDs47Q+sDhz{&+20H}*P}L$5g+?F=~Naw-$!%A-YnfdlRGJmrjuNhIpwgwDlbetE>9C}ZR#-2o}hTyWpck+P~O7wj0x=Hvz0ReIzkf#wQ{R1Z}9<H{{h!^9eHVJV;1uaGE_Pd;sbUPYqu7k_We*Xip$~fIpRDVO{<fH29uD&evkL+labc<)8=Mf972;kiAVL%rNxro5ykk>{q|01!W&(KhCj}}LK?f+u+$POskA6Yp%a0`A(Rf#13_`ntVUs>c3rP)5i;q*!AE-VRIxUnh+_<tYHM*r%2kD=L)w0dg7g1!>-WZ8G3LBUu@xa!Ys^rY69|&8Vb8-5;%YsmqC`tEP2}y<=o&bmC%#X+|6X6tiAe)MupgHC5d~YV90BZirk|*xqt@l1p1c~%-edhwu$0HzU_C29!R=qu%7j&0xB)^T0E|r&eeza&0Zk@X9+`BMRw%JANPNg4FjRhk6jJ2JSD#6c7@+b+Fl`>9=0a<zjqv-KBPr<-iAYf80-N86^NSTQe)KK4_40Z>b+yb4s-BhctT_KBm%|9(^~3@SN0L8wC)_e#gH0+HUFys>OG@}NT~5XIFAm8YL$^3(V?=pmOdvCncgDW_sPw{}%>f$Bs-hLy&S|C)N@+VV<c6FREGMp0>r|XU6t)ft21N^!@&n#?(Q@1v?GTm({A_@X8Mshg0A4Wt&aRxf+A6bu9>+}eA|eDbZv-Z<Mb!^O2Vxdr#686BSNva$R^P9%`A{;z>YQs{JXJ3O!_hjRW@O6d7OtI|wVkY_7QtqN$<VrOKiez(-i<yfhk}CUCYq^=vx5VWkBFOG5Uv5ksmp9G_b+)AFj3M|#$~8)FnuuK(i1&JwIyGN^xWNSr`K(|DAx<EQI$!5q+a-&U#qNR!A58oGjfpi<5o{dgV+fjbnR-^N5C+w`Z|}5))M}lwB!$y%*8d27c8ipRqdQxJ2ysgI_Jb;ed!DghGsqtZxGErP={>sf?(~N$y%gakC)x*M3dd9wYEaH8pY>mQcw&P`wZ;e$s&K+R<7XGAD4<5@T`e5dhP~@rP|<P(<u--PVDp-0^vvAe#qgWT_79qs)pY#q6`4|rUY$)A0k0wYNNh#`<LM7mVnm|;qbEs0AtUCMBYKyK6?y_iqaTHCcSUM{KE9zQl@HnlrkBqMCgI)pR^}y^pi<!=KC2kN1=JP^T1)P+^h2N2UY^%flNK*`okM>5H(6FNASexu0LjtS${=4eX`#U4isc=+(of#35&;%G+UlpZ@thB2_gp?Oc`RNm9s#mPAwJdIGAyV3Y|Q;c&DFceC1oWh5vdFIY%Nv<@E~P!``q|hXb;U*Z%W$IRRhEN}#BAQZT77l}sAp8u}N^VAH7pDgs6@e9wiJdTpG)#*5mLSgmfH1g8#~>k4@SYY23uQSLZhk|w7gUGCGzp}1j+x_zaUu#{|^F_KQgY0r|%iD!BK+B86gAUs7hwpOfi7?Aj#_P}V9wf`?R16PtZov_MXm_<<(Q}&#?j7#5K2Z)uHg_qittE{En+7uv8bq%`lZQ0vSGX(A^$fE)VauI<1ZjW~dyaoS$pgriHOf{T}+CUXO9tv_|HOWb#<i^1jjL0Hs-a%<XB-$r^(MWC6Z5Y#IGr++r$zSo}4aMo}%cFiPrMckfw-+vD=>o9SK#q>OTH`*|cr-*mwOniVJ^Xb5x*TOn`NN8|a6?YQ^VFJ*ZmC)#9FU%vF7Hm$m9ruLjWE21kia5dKI!FTM3FUY^kQickhR_}mR01@3Q(0wB)Uir8!@hAjtIz8?Y6#tupNXf;_p&AT%Bl)fXX;^ypKH}qLXr1t>&o~D5*<<x`I}@6x+yxFqsJTGU~?U5tPH_CBGVNjRmktV~HbHpn->12u#liszcXikEWGHTnFxg-sH-+o2Ws__kP|est9)74StJYZMebj=!vV1o?yjlRui{1#Hw&L@LCt!$5vWC=-!m_Cj>UB**xRkaB`~fQX67MW2@^OIiK5SIUhh)V^iXB7CaLY;d}GVIIE$H3N4_qBTKFc3GqXOtP~YW4*|4{QqE$ty$}Eev#@WLH0Oj`^X`YheD4CrhlU4z;)f0dAJ+(4O3t0(2iboK<BU~5BDTevjSx=s3s?dgAMXWuRYI9OcvExQd+5D{wUlwKao+0?9wp*s&c@{WdDm5mBe^$xV5$<@Awu54j*>#FFe(la#us>F@w_~ag+3i02@>v`vhd@)NGbN|{JRn#>`8T6=CZsGIW?bPKy$R*Al9bRZ4KL~DcpE@x`993i5_lzjLa%D@Fsjfsl5{MV0PLI?^LbmqlEl?J&GLY&{C!jQ8_`4jO>}UdZ3|>`YSz_bi^H+q7kh0awX0ykvzjUsHGw)VZ%Z*a43x=r46eWG;B&rJcR%wf)6FqS_mJskMja3<p#c=tsBQP0L0(yg9`!ve_kU7>2&FfX7)o@M}+dETAprNYB_>}G#L)Y``Yq#PpktTZa&UmcpivZjbv%JnTcXT){$uyz4u7ZDnLC<y%erOUt~f~RK>^pY%s^o1CU(C%X-Vz{EEuOqOb<@*oe#frN542&x4#GR+%l;#0|He&WH@BL4O87NLM$voCEuK*#1Bm3pb=zZXnG9Y6#6ddBHXJc%Ba=Kf>h`>t0<=dgq&82P}rwhcvZIFHZJ+wzyv+>kvs(X=<n1f`FgqC&7OGXVrtlZf!a@jXC`l-@;l`q>1gr9|(%#_mUiU;d+@inN+^3_8CoK4pv$3Xb_7x_=*qYmHBWt$6}8x7GWj`3ka#XII#HWkx|G`4oivD_;z^h7r*iu?a7elDg=^Frne8cKp5AD!Q=nj1X<~9)!`r&op}-x<H{(q`3KIoNGkraRzxK=hpmsNT^*a>k;?lgnYh2><hnAS;UKHKP-EB`lUm4PNKyCH4Cy#_WT{v@KcEe|?~(6nECJ0IeHla(J>!ez`4)LZzd6<0XO${ityY5;Ll3y-2ncaOh=6ZV0H~1(ZcSe^!16=S`kxQZHl-dw-GiqVd^p@b<2gwkWZVt|T394B?}ajTmTpcxBPLzvOD$sgGxg99oBA*926uViQQw?`JjVR$^(e!wWKh5C2EMz@g_njga8jA+v-;9x{>*4cUnt{fjNpPh%EkSr28(*rax4e?yXq7C4z(PQnW}B~Q6b}+D)yWHY*=p@^?FO9cNz4}<1UUmUFV+#d7>x`uFTtQw00x6+~P=Ki)RB&WnZlS#O5}a?gTB>BMSD52-4FIn6(~-alCNNjrd(@l(_07o}&}gQJ;;}cjP}9Q{oG$Yy|Gr38KZ#8g?a^e6&^G^i!+SoXvgkV6P%0loD3Vf;vZaW|9jN5Qav%pOyr5;JBaO6zRh?P*O6IZlASHIC7KfR58>0jx(MXXR{Xlu7A4GnuzMf@{TggncV2iR7yeTuMK%tL%`^UZ6yyyuV^GeDofa05rptjzi-F_^T9L9@tLu)Cr{Cu31!Sonspe5pOCMZ>Uq`pks)+OBJ1bY?oa#gYyYKhs7wKc-JESjCdCri82PRqsM>Z8^U9-eDqayWnKi?$esnG!!peJ*+8x#eSzU~Z#p-000NZ6EM?r1eVZ5$tw($KP0w7?@ptn%n2)VFaHL;6mI_}pd`5*l9zbVP^V7Q}uZFBP)Rx8Q=;(XE!&Vkxb9-rJW%02#6BLzd5%p*}KjNL*H{>E798Lk?!fZ{8>us_v6g1=Xu67@-Y+G|}lYRvV7h#i|a(X=dXKn6t!1Q?zxE2KvC99gNUu6pDnrG5}zMFnNJQ|qLcIxOn}UwwZ`QdN`Fgl5W|46R*kqM$$rz{*lr?y(uaI**=w#UwwFZt&8X0X^5EHqdz$myfyDxT?xDM;(4kYe%?CkYp`)qorv8_=C4&?31PLWTK_jqGZlRv1WH;)1+R$xL~me6N>F|8PV&%ig3$fr>0v^a7uir8T8n>*qbVYm1EltEDZNJW=nCjXxM|S!Qww|^iK2&%4GxbTJ*D!e96EV`rQC;^+Gj&4cw3zqwpUQ{hJtcs|9nuk7ot7FU9k<BR=u06MWjS+9)XFnXT$U&n5Mz)pVEZm4d$@@<dWh8_BniiOs7;>K*@qS+VJG4@%7KoQ1|dM23Y^T*~1%UCp3PW@BV${sp8|Y=%M9&nyG<ruxVi2lKh2p3p0?Y4CA7Ok{z;)Ez-0`VWUucVc9f1VL%S`FzW@;2gaXdJsJxB2z3eai-8p4mg*#w%vW(@KB0amkOyLDAYL^%H1T@+m+9x9fJy=ND5l$lsQUA!g}kOgm5WH3TxOi527E_T(Q@XMuG_#+yS-a!^W`$H0UR!s9K0wH(rR(;VGa#6XL|{b_Rsub2J88|9+mrUf$bO1L|GYfe^%o`+o9?)akayF|9uD%(55E>9ch0Lh><Tz1he&;%JBf2UAKN`xlWzh_6=3c7^%0&MHtw2pK6QWz&rv;4Q@ZX{b<spj+lKjx86VNTr4aK;%~i%{3J+<OF|+Rpcy2JXEgzEi7oO(bsA;1YIl>r{)ViF5Odom^O7xC2PZX3YV?VcWCi7ns5dXQiBngm}KtB$N52WZ)E9S(_`EdGD8S?6ne&UQ7PlCS|fy4q8k)xd*`N$Y1vW;Zw;xkLVi;!Drbmlkx`b2OW&p<{hWG&<e{~xnI{{|of22Fh(aTU-uc;r$o@&`!?A5I-BOz#0kP!hbAi!eL?h>C*CZBT?$6iUuf->R0L<rd+JhLQvDyL+EW!36dwzc&s8YoxKwFpq_IxM<<b^f-p7*ctfbN!|6tx(~M>RaZcqP4Br_tsclT`~vwxp(_`zYXn&)gF9))5qRe43e+Or_C~E9?gb>K8YB84LBRe5y=QGONz)evgp<#bjEw3=1E!TwXe0Kh=C`-9SyBu@8GlXT2(KF!jyl&{v=Co>T25gQtY8Vv4JNBGk=XH>ORmu%Uvj+`W*o$pC0JK#>r$-%ken(`o<b11)I{G3r5lw)Q1YuPdPkTAP-4G$^(tg19!6nEL=aEfEGS1$qUw90rHTbT;z)uNKr$&fem%@@42*+Y9<Sk8S86zYVYZ#v7Wc^F;X68KZ*Y?y}xBA&6&rr+z3?bxLzN-cJFRV5g;rToC6_sTSJ1{7&i)xx<PRlzUBkHtro0B7x<{Zn5=P>f@yy^|M(jrK3HY9V)}xPTG#hhrm0j!eWT^I1VZG`BNEOE_Wae4It2`JPy(jXz@)Y(_*YmDnW2t5u++RuCJ>N8ly9Tal2H15b8#F4#;pD<RC%H#IMY_sBL9mZHm?v2EI@)vJGPInywqe9a~=~241{YFRq<8g=1(YHO&l52uRvOM49!vyF9X&jx`*&!ZFEYUd7w<e%aL3zz?k-^+F58<!Fru13E*1uvg=l;fu4gOTU{KOk?gm(-`TPaH)V888i8Z1EMa&w#FM%6rNN=Gx5zPGH4gUAPP<Q0Ix=RC{sjc8mSJ50WhVUfg}~Sl^PzkgCgeXnsbe$V*}`=$y7@_48zHEy}g>vOSYR`W5r%qw?i7@uoJuPhC?sN_-=|Lg|oFawqV$*T*zem%Sq4G0_jFYu`@mA!;p#Wst(zWc*Np1@OZhw<sAu!&dbcbnz<E~*|_k>A6zeZ$p6PVg@7=ykYX(KI)#b5OIT=ulY(yf(r&FevxJit|5II_PyPU6y3zkFI~ymWuh4J&Q5@jF6y3VBZRF#T*ZG&btg1n3xM5<L{zW$go6omzVQl<i>L_>Y2Q&6ZRz^*S9Hy<ZT$^lbXkJ^v0R!8(PtXr-HqE&YrlL^k>8?M1BK5Y;G7qgbmn9lQD<y8AG}4YTkA1Vz)HM#7<z%=RK}9C8r!?Nfb*nNUk0shzf`>sSbR+r>@M;uNGTEUXH(G7Z{88n$D&jRvU6~5HA7)8s3LH5jK(=0CPJmprx$OokME#}K;Mz22Aysg^?xF^2<?nlYS0Rst7miE5E1|`qJI*_;2=<CY2p?ru>I4*)Fb)Y93UJN8dKBQfS%51u)4ARFJ-L@-t)Ohya=e0ft5%hkS<66z=fCQfpsluBB{ru4Y>q3BMgLk3KaExjFrO3pYC(b~Y8i-eLtaZvo>-yFl6(|nSgukH4vYJ&`Lz~zS%q<RQ${*E7g#3vJJzMBY|?XGXd`g&EmPr%*(MEpWwMJ`=YwBj4Wq(%9lf=FBfW%|ycOjk0vLZW%`e3s9Mnz_9$Y!hw36OdCX9hq4P@7<@l%XRC@Bx!V!8TYVA8lXs!gsgKWi*y?`7#zsEZZ4-|4tSuJH2J*(@O?ommMGb0PA#@?xQqg!-|rTq7L-0xq9moM4!9Q1$+LD^}ganL$Xl$&`dxFJ+aY3JfHN)gnS;&L8-<D?}c^4?wao1>ku<Fs_E00$~)hDuqA`jF#45OUiv!P%pc}R&{l<aHWH0ALnT+9xJj_RchW6D=Sof2C5h1X^X?b)r%E2DlbAhz_Ga;ZsDiWUt>0Nz$&7TU*MiYlu@qM3z+Xkz9F#0W*mWgx1pkS%vp{4Ws5Rh=V>MPT&$-hsS=1W)8}wqC3b)iQhDa;qp&y$YzbI(O*MIKj2S=?$q-Ljyx<I&!l}V%-0pOoXZGE&;1#bRm!(tkNin0{;h1va)L~;XPwKRIxf5kM2I2aZLx!6Oe!h+bY??pf>z}9|Xpk=?x(_yG6_;V85T`(=O9%c1E@}$|mW}gK+qoY7a-QTIV;cy$3LDtGvVE*f4onv$x#g@L9t6Q|3Ep*h{U^WJe!2j`Z>#+u_ocy-U+fSm4Op1VRLli1rjxK&c9KPn7a17W+B6-ejGQCJY(>}I(jOD#B|>|ih%kWv&(o1|k6jiF<*;5U&#s6p4^QjxP$ApoKVRg?(kzfh{x{r9ZS^`QimDpiSL%%`#z{Z`MXL_WZS8yJ;<>eKYu^eyjG}ODWuiP1FskOeYw*YU1+!9eY@Uqx75=?%c^{3B=tXuXJ?XUBoj(RAa&^BMdrD4%Elwo?a+6-#rK+EB3+kd@?=Y(b&MMuWAGaT$6Wt99VP?a|b-$o+dM)t`aO!7_Jt_{Nt>QURHcoTcZoH9(9!+cP8RmiDUEbRFW=O!*b#RKy(&XeFU7QcYa)VX2`8w@m=w{2!Ka*sVuwm6DlNFf`FhN{t!FG+VOSIdpjac$9J54d75AU!Q9@e!n-_DKF10Zo$LeM1uX5_lM$n#A~zX&3lS?qk15p5y}QnZj(bjow=CYGFJus6HQ$jLr+9ff5tkOt^C=A}8`vz;0kZV6Fu<XYD=VaN}*<x#-G7YqYXdy1^PvX`)MeG2Mr<GYm`B948aj4p-0_;>H@{2c;;r@gj!&PrFB%Or#7x>>-TnY)}fFeu+#2ELDk75=-3fJggtxk}N$bax$}F#NscB%p^pHuBntpV72X(I!>GYK^yPfpcsW+|R$r@ODW;ks+3brjL6Y^i(pP$Bq(oX8?x3ZVjNNumhoGWK*^S0Otg20BHbf03jHE1~$y3EqPl8RNCsC@|wxXJz-gHSHwz*ZT97xyU#dp$D>;$-nA^O8`<dBz2svP8{uSU?+YVXw88XZT!^pS5dLpMHmwBLL4{owbk5Z8)-l1weLg~(F1qMgf?ejo1z`Ft7NlEh<?Ku7^i}5zJ9c}=Ause1>fLI)No@~GE^S;3C%uHaVsYDELyzc=@8@Eeqha)2$@9pZJQk*EmZ(d4^2!r_S;%{^7g57gXW|QNJgo38i)g3|Av{U`m^&7ql^zwbnCFnO4yx1`jpAmJMgGd9QdK$%uhb&3JE1lqo`ii%>1J=|M$`6K(A=0pX-k6RENh(i_J+51C+7MJZO?swU-9j?(b149zJC9hzX&X#g(?)%C;0s1LDgPAOy_ZypTw-N_8}Ck&Ga+5tE*uV4{05Hh<ou&ji@X45+k~xS$wW5BkS%OehX6Y#oc^Ew85YwxC!Ola=a1_p_vM%!!G~ZWFLK8kK13yBHisuHt#BG)Uv#{@!mVjcFZodroTGOqJ?cNap7K6O&YnM#T8-Y-o0$(jlQvlfT)vdg0~KX;s{XC$%v+>amjHy)6g<v=#bUHN=8IMYA%ccaOmBjb_IjcfZ0w&v)-3M58w#D7<~MF!McblOj1N$h(r_$0V2w2V{wS~?<>u^{o_dFKLVZohu%;BL-sBFU(sYtAVr{e=t}NS5dI((WOX9OgCD%2uV{UUbW;8kgFXkvQ_4cb%lFSSZ3{q8Ct~PHB8i@prYm2@<@}V29=RAu0;;X8{QZVE1Ha+o4D4HKo9SEb<>p&vDWrST%+Fsv2M7O2gBxr&o!elLCunIzR#tFtPeInBQEEN@PINuMg!6h3{jLa>`#xv4?}1#PeMPCmWKSYJgmn>S@J8;MQO#x2Y!$-$f9h?#>q7XOsphD=)*N-ynu+Vq8oIyA+TwD{iosb&hi}_6@2Mq<@lM`o3nN7*W^2Wq&w*N{i{^>w$fc3xhdve*!j?Y`agF6+=*FyU9tpFpUAh&=U5qmcUc<<XeDeyz5D2rY4-#a!FL(qc*YIb0aCUc7P01;9<)J?_aYtb9wNeZern_(+DDd!1zAD!L{x%N~cT&)`+fnKzR*er|bAWHPHhXmHl76pv<l1rGiyrL8wR4W&AjbWQ!oZCW`)R{ZZTTO2rURXJZcgYgI>rV|8}qQI^|OJPRf0YDTf#>Kd&uMZ>=wE^*UA#D3xcNhb|#h!A5S?`>y*H2G`Iy~Nbd&EBR5+4F%&BM;fic_>w)wWJu#wgBNW7sSF06XSl{g|&s)Oly+4zWa3I9!6Nc~x5l(qp4e4uBZxM{cY}Q#(HVVYc{g}+R)S`FO$auKkF=(v}1CYF#%aG4vapdQ~4k5O%AU+w&6U1Ww_PIMw4w%?VL4_5~X9*rtj6aV!+EGpPWr+G+Gz0)xqgt(~k4Cn)yPG_01Bq3V!WGwN5rp%WH;E}sBfyY)?lAQ4B|Qp-EPva$i00wM?f0=J#t76P`pBrbI<uy8r=3wpNoDdlnNHTVPc4-*Xvv!$qr%tk-(XKZcwdL9><|gQ2L1W9HvzmB^Z+fWqedT_zQfe!w|-svxdJyq_GLn^vodcjAe@w@A9#@{M76SNu^6EI(m<XboOwg&@ugWM!7tk*m)=28@&}igc@a6Xi@buXKBZKCF?yWCdBd>yW#eC=In@nw5Ozc)XL!^VPJz62U&rSWReJ_4RQo73oJw8{BC5X42Xtm@kNn!A;O2I{nTJTvEpgUEk^z--6$<G`JQIu<a?@_W>+UAKz6%kS+E$9BlT$6nkx2TQkE!8wFkHFeYhAqTn!(Dt|FNtMYyFTLMUrl17qOZKC!hq>Py!)M;@;m8p^ENoSA<%&CXPJuufV4xa5yqewP#pRxX!dz+cJsnLzER(1Ai?0Ne-D%YuGJMgn-NgE{7FqjNIeZZw%bKyc0YybOcPkPKnRnrn=HwgWef6W~H8d)-1Mb3k<fO`ts+;knqxpzb<g$=y%x7ffugbIC1DQEJxmD+g>-Ee*LtMJ+9vf5e=0U(#BdA<pGtNa@MzP@~TB>G|q~Sv%|ms!=G!}_|2}Co#Sx_2sr12oxaJ+)d`E})Th_jSnOk<z!|#_-*<Lwrk&^vo;3;xxPBE1v}uSi3wVQ#^9@psWIlKS2i>xG`u0iEv}B#`hA4X#L_nB1ld}w?8yg}8hgS;pg~e26vDwD7ZV1wra-572@32&yvJZNjueh$V>cge2AdB=?kzIv`;PGWo0O_9hzymG}0jd(*LGG%PuR`W2C!su-6dg0VKkImZ+Y<(gZT-m>ZoR@&`e#83EleubqkFzuVf&aWaZcv8Y}7NCh(8ZA)n8}6{I<F1%K`w2f7J3u9@=vshS-*?)l`OAWN;Oj4VESLi(4&NL~hb_Y)3nP?3j~{SCgl4cX+@@y`Ko6yBwwwSLJRl+C93yurP%FdKGvB?sVT(^v%QyHjTunwohREh>HEG0=a?s3)V+L3<YE!1E1L>+A6|N7z`!uOdT=Td4+I7Vdy7LsOHR@$KE)S(QRuDQ~wZwNT1F*KpZcKYi}axd;|Itr|@l8w4wO;iH4YMq=_GPj<YlfBua-~^A4Mzh|WaXCd=y=G<XthpbV1w03obeVxIa)-LJ8`n7EwCi0DE3QHEUg!>b2c_cN<UBXU*hO(--F;2|Ha$ki^+$TfPQ|BHrM<{CYefH|~C@S}R;l>{kIcxWYT!*oJD8S{;l%I(xeO1wCGmt;f@M__#u7=4LBbt=EQH=hQva#x`FV6wbGNTu0)u>qXJjq_N#Q<Fl*G&Q+N0Qux-(p?}9-@}rUvwR1ynD+Xky$QAhmozGx(#Lt&w$qvkcHGznhLl$LK!@C|$AA^5P9=7#%{OR}URwAQrwNamTc*UUppUL(+}6l_4>%i<3<$ugn^G74_Bsq`djf`Hmnindisx2=eWSD-DzOw|WvXlphd8BH<dCMb4C|keaq`3bIr+)p%NX|AYbZ;xihjIj%$V;}oEO4_C3?a05%>LS0%dLJA>?Y>k?`v|y#XX^KmZTzT?Zi8>M0jM*nvX$hW3YOEZz?)RJNx)&2QJ^^ipWhvELhH=^_U~KifY^rJti(USnzE?Sc6Xhi$l;;4Tbu(FFU~rbu&%&E+<0uB{%#G7T?*%kd}3)A4zemC?Z>9m5N;0HR+~<(<`p<hiyn9mgr(nSqzkR_>|(x)_1y>>b_`;%;uSN>8C0rIAg~F-{4LP7;Tif+71RGomse<^D1mtdoB&cS{a(jTLbAP&KQKKwd2MEFlhECaF!q_40!s1Y1YJQyDddHjC3-_goZ{x`Bp=`a-B{^Cz=?58JlHC~hGYBV0>dKWi=Rm#5N~g$$;naMhF$>eSVK>by6NwutMxByOqn(JU&}(jw#u;M*n9y~u^~Li#nMZa%~9(40Vp@_l<m6%7>@D5^kl@K*@^8w51VkU*sO)&K$AZI+fM*bYSC;u2DH80c5-84B)EGPnQuoa)#ENyCv5A7SrphJc6(2OAZRL|y#F-@1VyZ8FKhQE56nJczOktBxTmYtfmXISA>70Q@e@>dsuGFO0fsvN5}CZ6m!4^R2B62-&;wW%(U=lViZn?jTX!r3&Scgf-#gu%camw_tQ7YgC6fLkk>atYo{oYX|@=GwY!OXt%`W;z<j-X;pby4ZWn02J>R^bLr@GgvS*aLS}X7CPvz|D)4HC;C(VXi>&ot(SioV_fe(BX%Jvv6gol&Kx8Kq(B3qr*8fTzr)rRtHFv27R0_2pR;^0I`b{`ZVTwUu+L=ZH;Je2S3R*UE7&j=N*mkE2MMfRP1DDS&=pfW))0Y(Wc%~u4_3$D0y38Sfx}1PdVByV-ur9{J%9k2j%^8|~%_g+t2K=djp_pOS^G6XvZ`&k506>^H&*NsnlfW<u9}%&wn415KHUy;U%FiPbo;0Y+ZO8y?1PhqRUEvD=kS^5>IB?Df_|nyZ7%ETuKu13LLXqmg4a*pudK*#8zvcZd6E-i1RZ1|ZBNdz-7?`m(a<hSU*Gz7U2PV%{Vl3wox4etKeM+CSAiS~T1oNZ37@=E~^FmP^zJZVO@n8?f0$vP$hy|BQRM_9I)AnA~^_&J81%T{+JK{i^!j_ZXw$HkrMCpc49}s$khXY!hBJ2mpeZyrU)Lw=QLGsm+T71aAr_q1kwa)Pv0Ne4|Ha`+$t{WEkYO}XP#vom0aH2u!I8GnTm1D5S%jEWEGJ|vm9DV?+StJUi0HFY(0DNB|15c%6*U<qacxn!4SIJ{C2?_M3S-jQS_seI*78xn6IzY65+Zt%}P%{vRum=+2643==2-Vw2+6mI~V+$Jb%B$FCFEnDorX#dVwTgwTPM~Jc6k`g1h=obT4G|$wn%om8f!jY=2NQ~YNC=VP&QBnF0PqR)i8?5Qun-|ILWF5o1dOv*r;fmYWH2E%!Noz?f&K8t_8^3MNCtop674(Em(<JvEd8^XyVDRcIl|wOY1zqwdLIt4kqCg!k1L3%(Jg{bm=HGGKCK;XFdhJ%NHiGiX>`UD6BM?DJj8^M<GF!6a3_w#Cp!V-K|6N(;uAXKLsa~c*->)1DXeZ{6(Yo82|*$x(7gnt1Zk@!F6^8DaTWGwmS_YI!NK;COPt<XhO(QFnU#S43y1k5WJHtLWx-7;y6$t#DFI=d(EI#U7mIiZ_nWEYtbHJ;qb1Ps24^Be_?W2Z+c1957VAS5G_fFdzhBZVA|z~<n8gH?3Arz!(;4Rp6TuL1hzTOF5hk+0hekylWb7soPa_tzX1Gc8Q4mhz13S|V9f--9;^GLE7?<1JuO-kjyojxcXdqKX^B`MT=0+ld7(|G9LKf0F+J^|FI55IqJ@nCzAz%j`6$3AQ162f7%{U+efE33}NXB&)$%DgviN5DprRS6sljxYTa3U8HIb{#==;`I-v)ns#@N&k(&s)QdXZ#|3p~*s+VWbiBG?N6k5$XfNl?dCxjzeo8h#$gZG2s~<HZz6#4f8OQaJ7%f#})=*M?wn>4iAq>*d7M)%Mrs}d^scUwuv?9T~roYf@_S1g>NFT^5I7ISlD}w8+YYfVyMOfhJmPa$SbeuladHPxGW@;O^CZ-Qaba%;)2YMsd!3B1Ko_6q~-gZ7Cv_1n@|Wr1Owmj4(*JX6{r)O2Q#FZ7%<$frQ()mcrH-(d#QdZ)+^e*s~e8dL-Y%LIx$}>lGSoO)XB?H43T;^s%sey@Rr1E#ya5pJOb#XCTbdKfLzfiA-QgEbG*wK!H5qJjl#T>tBP(08>c5B;5Pl3GKV>hp^Ti6ui#v)NR5rkG6oR^KgKp`xCHOudBBABn}_@RFbude%HspZ6e-%*H$EC_F$k7ZxctmF?Y|<1^7C5?5a>5CdcE@nMHnM%SYATz(w&z%-69eEOoD#iVt1u>Ks`}Z<FUkp=a`G<8%<W#C2ea4l)6y51G^!ZTa5;*{hPraUb47bTtb*asZ|bqr?q``V~Wg}3vgFzWM$Hc%TE8PmCLQ~tSBtk=Oc|Gct@iL<86<$L?{ROCm$Y1*)<TYSr&_l(FWw^;`3O-5{?}N_F^-Mw;)72mpiL5oj{FUl-Z};{VQRW%(ueF{5BL24fGfaVf`X|5<(_yAle5W1zLOTX(=p#f(<xohN1Eqd=j>ncwPBmm9E(esRGzn#(l;4Y6Xc+e%W8uC8uU~r*!zKw<{po-<ZMnDi$SGtae#$2W`&qTIzQZY&BL|GSNwc?qP^yT*&w~CeNb;LwhWnjJ^dR6euT%au4w0T^Gy+%Lk@3aN*?tfT~=xzLAoUNAHMgzCM+ylx_{tK<s-)igx-966T_rQ~gQ=X*!+Vc2KxvX`JPp?c=F#b;B?P*qky-Aq`m<znxYK1E%oPBHn#mE0o3oPyg4@g#Jh;$i_BEw|HGw#4e3x%vcH-ZYRFPAkG=tmF!?K`@m1>iDCGyP~}J7LRTFFd^au}5&T*|AM6B6?FoQMM0%wTOfpbZ`0_Iy$YAiS9G_prHYwBxmyjr>oIyT}Rb`weA7gZBEDf2#{wNu%G5Ne&vNJ`=9N@e+yChMRNopKL>%}Z|nX;U`{TEWz22SX`>Y)%wTtPsQC<1c>^3mz)ZRB}HNv`?k{)#=1QY8I<NQFV=*x#8~;k-oMBJv<Ho)2Hp^9B-%9AGatU3oBi${ZgOZU!EQNAexV&2sviCSWWtnI0rW)V74!3sP!O>;KK5mn1-3oBMs<bOAgYWm{w6z#<|AfIz8<n=HFfjWB3BWbiHJ$bu1#&ZF>Yql=1?=n#1R8e26ras%OoXlKXzoZ7OG`lM_b$G7#sc~6kQ>kV9y#1`x!A*;>rMSuCC0;#%?(4H?qFA&^bf`5*rVq6oHVpL+kn3ZfWCf2tTMY|>LRQ7jZE_B_fS#XAPJ9LSNVsNiGKA?Rli&HwsqKbOQ4U~|wSh(6yTypzO3*8+JVmKl`-xNJ_F{~PLzyVteA~!U$hrq;dx4nm+Qq$?8^SLxG?$Bch<9|CK1c&tI>tH~1LOR!jeR#2F!*+?E5vW8Sq2;xg#pp5bLydk)($oc$*QcYm<be#+VW7ILfrnV;H)=R66j<I~>{j^>^aN?cMO?LKf;i$Z2U9Jrz-FG^R`V2=_ku;G<0)X$+tvi<lc~0H#eSv)5h|YEsd2R&_Dv_sS;eHXoC@|By7@QEphu8}Jcq7s--?5Co0a8249{ttvq9szY16PT5VPWF&NGtWaahb@8J9uUCzr;A`P(!o+zSh0n*E$UpJRo9by~UZ1*SENP4e@$X&%$AIFH0ptap2g&pTZy>n~&Um%YxJIdc#8Fabv9;5vd304^d3f+zS~IZO$w$VL=W8p-)PaIcaRQ}cB@vL;j|{Btv5ajPbwVtv`>>I0djd@<ir9qvZb8UzI~kWtd=H&iUpE8rbF-h@NAI%SuzfH@kvNfQ7El*T!jhxifxRXDS^Fl9L`_OjEr8E{9#5!)1Q#l%V_;S8H#R|FyvBB-HkWr(4adE%akLtL|ZNDCttvA7<v@zevn#3U^{&YJDyBWE?Rs-?Sx&rD_km|Y%N3Jhw4^o}fMCGpONfc!<lfhkexWQaNPji*5miA&%FZT!N{&s;25U)ZhCgzMs8Ud@x-R8K289fJM<>Nwyt-69fRY7W-Uokw)%f4fkhMsIx;FYBSDIKRjY{g$G8rMRGP2I$7Q>{klI`uqhtP3JB^nya&7$dEf`z-KRVa2<^>w$Pwzzb=Vza4ZGcum@6<t(h~kdJMA&K?CdcKD6UOL;Ng>yN1}L9XssA)gmb{>yajc;9f)Ef}NfL$O{YWCXWCc9%nSHe%A&cHX!cVm^4)-UWyZ6PCi)4^x}k(v<Lx$yVG=Wc!d+21ot!8N+^h8(SsNA$LUEL@qF8LxUi5m#(*XtD_xIs_*f@C_PF}4QnhH~$AJ?itmfsHa1}F{1ooM~{evFb={7Gmka6HJee}+w+*b)CTly~n^c%R`JJIMv6P(J$B8shz|4B({H-4?mX2=o1w{AIa@{TobG4ty@+Fkia>oD)6NcF3oFaR;b##IT_2JRLZB`6Wkj(*26adgvma3Tv7-?A#h>9D606aETkh&9)Ioif(b(+IHoUq_~PGmqGM)ha2t+LcVv+eG|v=!vV}7WY7Kh{ff^X4Vzi`sDJTIHyZ0(Y?`$HTdwE;;v9ZJV|$nk=@alKPw^cj*XO?Y=bCq-0SB*sepwgco;9?Np#I(#QmS?l-FWUnmn~-afKPY-3X|}hA^yqRL6MOK1=Qk9T!;^F|g3=GY~<|!;EZYz`d&h@}n$6Ww?s?B>M5go#4+zN~lo7+!FI8^AFW$<ug;4UBbA0^z-UCw%z8kszWQ^7eT$P<;$41Z#vsbo*~y=_{X@+g9X3&#)`Uw8KoQRTV53!#HsEJceamo*bS1gsu2T!RV1U&gLJ9((YF$Wb_i2|YZ0mLiInRI<Np8}e(HEiiWmP!ENWdjRC5mk(4B<@n7u0JOBQEMlI@Y^@hvT5F+j-X0j9%_<qRYqI**<;9-`{`(XzWY^nxJR|5?l<Srig@+V&5hS2!+O`|(hf&2x!gt`#H@AUYx}L1Cnjjix`0@&g^)D}O6kbH#oUx=h@fKHl(6eE9JWs-{^@J1&dawMlRJC=f;;uuh4RNdEfxg&d#J9R`KX0D)=hv(<{1*l_qi&qh5tXbSEeT#ZZNZZa?XFj@bMB9COz_Re`8T86KMxBn95;lj7ZPi%CX!s{shlub%LH&$+w_)$45XI!|wpUA`f^Q-#QvezYS@Ng8GaJ-PV_=kR!JWke>Y!Hb02gN&nU8gLVBAC9k!fP%~;=aa@h`+6Xj=U~<*5cb7^i-PhMa1J9Z}8W0$l+qLBsGqM<Oh2=DSJ!f46~6+*LiEI@gTVl_^dOHo8(bEM5*@@e<vEQEC2|u#?<MxUF8N$LV|BFuU&u<xoHt)*Q8n|zDkud1l}>I>|2^HGz*Kc40fu&WinO6k3^LCtKd&H_JK7lxRW%bGHL!N2{v?fF1AJd#VI+kVJ`e#pC(NG#=~O?GL6*Bm4^ldTn}k<i7u1gh*ny>9=P4{_5bcdRYcNg=EekTz+{*7SXHYJ@wr5gaUv+B-xeV;_Fy^Tdv(BbP5-EY`7{2va`2U*IE^T280AP)nft4x8^e#c?u_7%wB<&_6Viguj#dG=5bznR&~t@Om!TJ7DFmAq1e{ddc0^!<zi2x<u?XAd3%EG17;Pah{EQ?xu3xQ&=YU%tzg;WQEw8{E{!89e|0NcBtHN+gW1A@%cffR3r!j{rbMskP6@ngJBqI+2K+)een!0<TK1`;)|M6ZFQC|FjKJcTybdJne;#vk<V2_~uf#(#R>O1RF%pfw*2Vm+;ecbu8`nPb!(85F!kguViSKk*?&BS<;L^61fb=m;}Z*46@7u6`^jU{3R2iA7yAF*Z<Fm)I|Ft^D7)Mx8B2aFhiAi?knsOUyTW!mnG2i8r-C2_|qO=aP?Zm0(Po^6`0hYwwR+YY>8@iz88OD#R?Hz}m#H#Oi^=Z%_`x%FE(r}<*=D*L-vlb&^`kV{RkC1^l%lPzJ-(&VJea4Ma~Go_iePyAxPk_3n!l_EX0+`DC8kACW0Tx$3or;P(Lz?2a_y_%=R2pCcR<Vl1SlcgnEkU$tRAE+WkOuzu=A&(m5<S=C@Fp&h_sgWo|$kClfLBc4%bYD~tyLq0(6CAwTZrAODD6C#3c+4aC5c`pkOeo}G+q{<)Wvmd#<l#Wt32|TpA$1@iqnE~G{|^R$Mv5pzh_h+3W&FT-D2Sb(-QuOQxU8n2Z4i5Cs|JIleGjRR(&VJ}d8ln=sW@2TKrBQO6Y5M@ya}?B@}Q<3qn)BAEV&LUrvnS?hl8NO;oMoyZCZy)x_!>jE)`hw&~4WbdO}PYB|mHtuVjZ+VJI8+m>N6PirpGobbb0HeFMa~0;)|BJV)Sarl<`t%rF-s&4hp=EDjO_X(YrmlW0mvu>PT7AAM+x|JIP-Ohi>3MS8X3;BAu3+&^4)clXZ7@6DA9-{K5ojE`X63#bFD1G57Z8O$YWQl<r`u!otFb0}L}bd|A4$kx3QFc=0*9U>ku!@~mx0In5Q?R;p62+L3%9#GjrM5Q<ag5kkqr5geZETA&wgZ#rEwXM=EFpo$Zv!^wl4^D>1IoFrhp-96D{qEwbI~Q`6<?=pW=vkJ&yd*?jT$zkJN?lWb^UD7A81cLi)5bJbhzSgn)?>v_E&QJo6Ac_Hbe~a99VRJ$8RM)mGVwq`gNyu^|B?Cxw&M5^5G1B$0mOdC1qcy5L_Cs-gk*mz>h6!6bIv)|8VY@M`lBz@M}z$ascmni6m)t;LPUx$v_7LtOh8x`re8awb$228C2@9REq7+q9!#!26*e9Ve<Kxu758@d2FXAv?4%IWfjWFe1P>4s4iL5(EW>1=h`@j+rI(^1;y?o8y<d6hy?_P71YK$Dh{y9m0tfeQsMuOZzyt;gzp~=S|1f2P1Ox>U5sUV}xNE)B<pc!`?_0`9F*X2%TW!43O6D&}NPzI5>u+*}zN^3jMkME)-8s-aq=>{vW3twl0m+zFkB^Rq_!O9M20%m_+`3=@5JP4YQGZ4t0%7q#1#~d@$52End}iQ+%tS{rKmi9(L^?3=EUjQ@P+@XzNKul-gXSc3_u#J3i^N&K(yvT5;rQgxyQE&2FccU3pmj=#KLSL<#1;$_H@bY<?++kURMZIXiBD&KIpo|!bP<^VJ2`r25To~_^oSZZrDIy3M)|bfeimh48fzOy@k`oT=vZo<Iag1#nZmyE^W{r#GOTPu=EM*jz*Z?UK!6J%C?XXPAUK$Sc#w$yA1QzaARvJYAUKFjfS7>c-D4pFV}yVJ8<@Za3ZQ@?a;JFT-%^+IDULs*tatw3IP08P#!IVLYv<o<zs_l`$7(OV*ynq6`chV(7yq2H(irdc`B?sq|JP2(_3w@GBbL|gf5mTlb*C3&`_#WidL2(X-%jZi&-n7?zyHP7>#Xu0`~UmLTi>btD<`)0F|C!(E1lkof8r@ErB9{1jq*;n_&%P|qx5%KC#_#G{)wl*^lI&_^FKa~(;rKFE0uQs+ga!AcY7W8Puj6c`ccM8XY||hN_ScRRw}QI^UfPxR{DRdtdHlk*JW2qr^kw|$N2KGmG!#yr&ikO63;5Dee3h<%cs=No?ajP`j|rN(t3@4A-#VqewS_~bzCX5K3{f~^5U2EtL(Qk*8lqWUH<%9ZKal8pV(4)r=>PF`;Ct+#P+01qDN?+6kbQUB%Uu{Jj9MeW#$ftZC5WwgDOI%OY8|)X!pC&fJlctrsMx}F7`Ki`}iwa7dIP)>}BiQ$JMS&m|+UtU)EZE=;U?ua`&j(h0bd7KF34htM`&xMRG0`L)vJZT%l=kDEMH#x_`IuU$fDLv$=0<N@>QQj=sCZpD7emo3o`Yl*wq7a%T76GsU@t?q*&FJH$xf<fkxKB!_W%=*a1+A%sPpJCkz;$<!ZW>JC!skY0wZgm^*<h{UnkhZ5IW*e-@`%C1z(Dj1;G=!C5!$QKrvjgQtx$vihZ<Kja{Yjl6*lk!g39h~+yH{0B%<8#ORjPoM{BhdzW>JlcMl8G`|!p?-<M{Nja6N(;H2#Cj}V{Q<}VW!}rI#I{obf}2AY(1T|Dsha^xrH*q>=>sh_%ejeE2}?HO&h9X!%eni`0(-ZlWAFTPBbJ}p>>a=(2_36FJOhb+32J#56#MmX(Y@eNxV7Ai?oX*;Yg(R@yBt@rRE?-VG@p%Km9!L(h*H_9+ybjo>^&gmLwgmBQ#|mO6;~wvoOuX>k`iqrZa8j2&5#5TiCGVJgr?)rH&TW31f3oE~Ji^{9|+DaWsd9J4Pv+jxyQ`U((vl15&S?%^W{`snHEZ!|&f&8Jf;&XMF#-$eK5r(-;diRWuq}G<w6S+G2^2;X~7~hY1OJN@p+Il>Aj@MOvEv>wk30#w5u_m}FG~rP%W=oEN@1(X{;W?hW)oJ%{gQii<w}eOM4xZ{}RZ4~_J?<=mL0Lcd~^^W*rig>Kent<YP$a{>$1fgp)u3@5HxzkZZ!pwCaJDNA~-(7QsFC0`-etdPqQldwvy<nnfjWi|WhaDQzIn}_sWuClaCK@ufw><Wc0Yr{3hI5@gCbD8Q3lP4DDU6{6Lr!_L@v55$ekLAG^0p%P$ItT<IsM0hB#OYiX<pQ+})Yu0lX$t32Na0+XMNt&h{d#gA>3LKZj!J5dL+ixQeRK@96>3&lnu4PPB{0v#F`25&6EHlWfD$O`qR?FlU$)2>?4|T<qSjC}m2EWkq^yZ3N_sy4CYdhDSs6^yP}GD$it%T?PlGP^ffwvNt2>g#gi7TxKB|tC>2x|&M?$ATy3)aja{g#++~qpt;>zgH%T`9zp#15J57ijRO^xM?2~bw}vGm8^BvPDZU7crjE+Q7N`aYpdo|g~d%M|J`6mi7zMLcc3gtc#s`Gu0lLgC<$BrH=DlO!OSA(AK&DKlEJ%M=O+&{(_redU~C=(_R)f|G<X+W8bFv1fg9L**=O>40+V3g2P@S!{XJp-^8iGfmUP=#;R%1X61X(zI!+!8J5AM9j*BuFSJCFLz%Vr@>mIRgJ2u_xXH2RZmq%2j$Ty54V{-+T_t7aYq3%NL*^nxs)}iDO3NFhpy%chqE}IWx4B`7#!6?AlQ(vh6fp5Lo-NJU$h64NHmaeNFoIUivIGrx16&q6J~jpn{;&i^*Z{ZD|p-lj_wF0Pd@G8uf+=`Hov@hk+67qP4Y{O&o4QCvV%Y%5NK+4F;^*<=;BRyZ(UQXCJTrHs8xUUTiw${0n|M;s59kqVHd|)oQP2rMOj|OnH;O8c72>>YF0>MUHT%qE{~d&v`nw7ucrKI>vQ3}OS+~vJ&U3ysw=83Q&$*@!b}b`btp#^W}>7`rdiz88TN9<(pBVL!Xz4elh8nt@=HKH>M~MWc$qFeU0&|!rjna_nowqm1}&k1gjD7TlZpFW*C*7fXL%@+%QKN&jrp7NLMgSWs?!U-Pk%z8sVN2I(b5A<N{yRbj{N6+Ql6l<$FQ+lrN`4b>e9m)v4rlV`$s6Xb1r&&)i%}_+Yao!y?YybY|>h#Z2Psx^&||%6XTR@Xf`D6u+9zFnss5)z1fPSlC~YS$C}hM*?FWtrOWB8gsn-4opr~mWYNAmi8+><mFCP8{Mq7x@AKSTQW}o0vJ#zMN$YRo6n7bw42-IBV3Ltv6wTTs`wAt=H8!8aER4?jwS{?JbzUZ;X-;z2^|z*&R#I!Rg1Tom-NKgIjSgGHx_acA$M&I+nXE0HW0Hfpb7v4Ke_qQpdcB`ww-ibZvilOrVfT2vMNCFGY1bt`_KkJ5O;hCv^NY!5(uKu@4@9Q|0>)wmQp^@QWwM9_y>Jo=Nl5XKxn4+NZacERC~T`;JPF~HkW&3gO&3Bun%5qC(<#n9))5{ulTbb@RGreX(6$t-#HH+U@$fZfQ9*P)cV!E#$k<y@kFo1=j8P4O4;wjTb<`507;ZR`3qOOpRX4*u-(lC5pJ`t9s6dfT2*<_+m92bP9py-|4g~^TQNDCQ4dWiZM_<_jfk=-sdB{(y8d7*R9_)HiCQBM8eE24z>@@8{oFCIvI5(y|ZBRlP3LlThG&<<Q8g$`wG^}4N7@DVX8j14Emp<Dm-JXnyoq2-D4Dn%(U@#aMkC-XwnIq_!D<-rAJso5Rko*7wq5;JOhze&hf`<wu7+fOMOhJx3mnv_%JrFEDt|?P2i_X`Su~hi=YroEEF_jG*Dkx&D(JhTN;`?^NKhpTKQflqI3>8c`EI9s%>7`iWDq{l#i3U0$g6j@EN`~mSVIm@eMiN8`k{x_P+z1~LfapGhO9s(~T<Gk;!UT?9m|y`uR28t#15$^us-uNWOh`mbMC1t+ERf>0TEnadqza@Ee5L(KYs5e4rFizG!>PAg>(!@MS>N7^uf>wa=~Ghs)8aZKc8Tqs(?+is`?QkQmhvZUD<4w#IQ?DDI<K77tH(};%L}DXIq8kFPOq|J_v*2Jb=me>X(_gKN;@A$|4FHZ7r)O+vD<4ayb@YT>9sEJPZ*`e{Wi}3c%zgt`n_Hyh3gM(d%SLAyOc1##&+K5Rl*9Zy*lLUg!$t}T17CyAX8LCAOQn+ZBjEOQ>I9a?<7jDI``j7xdOv@d~eqAA3AeSyX%b6o6w|T=w^iZr?=ZMW~R`1CqH4*QW0hJq=Hd#$MHavWpljrDvnOfFn&B9j}$%lmpK0XYU!*}UUvr+6+D0d@qj@EU+<k><*ifB$M(NUi(7uBH{zeR>8+2c*Lv-h5HBB2i0VcyYz_AhBUK5r4=~y=mj5{3vD(owvde~(&@E)mG#T?*)o+;*H2x_Syn^(UJ|-=-$(T8=?54@H=d|>^P1789H|ts%Yi8s8G)=BxXj+D*Rc1y0w+dC0Ckw%})=8z6b=HlBU8<UGm5p<Z+zd^j(u(nocuXUnurI~eGRz2iXMB*;e#MtM^;j*&bKdH7-bx=&dvAmM>hP9gTkUM1^h!E0mJ))}Y2kdZw_+(NmX}&wXXSh>Qz&yPo-tU5(;a<eHaH}Uw2`heZWiIPE{l)0D(@~^{SV{d0s#S=DiAJIEMRz~laYy{d!eUuh65NK4;tY`q+Tx(QATFESl+WdW6j!{960N!S(^SNS{TKV-I6&zk*O`2Sr|2inzFQo@@NZt&&RW-J<$S$*sL8=$ev7rNtq~WPj&z!=Z-@)A;q1;99a;_Nk>t%;K`YzqNCeY@8ZIfIk}Rls6u6G10$m0Dvq;la>R91z<By(VllaJkijO3G^i-^Y&VfIr9Hwtp|I$Xf`1}iB$C{fXL5;1Rn8X3OLqkd0c=cF<&iMbNF0#N;GsQUEQHCQ4bUB%u&d|t*q*znWHhXmr5XVU015L@04O4nPeme`I1Q61_#V^)i`9xyWW?Ag%2F(5lwn|C0AK(B06+i$vbr5r!iI>Xwqy?<xAOH<V_{rnoG4jE)ms_XLUrTg0SrC7%ROPEI4VP=?=h6?^L?ChWJ}zveK814vRn*w8qOD)!ISku+vu8K`|>BVOF_X6Ty?KTIcUT%YE1OKihDuUx-^Rf8K%dTjrmEFn`7zHegvs2U-NP;SMvuB&9blos1tJyJs1&yL}x>dzzYzo*P~QA{*n&%I#=%UyKY0GC|SKdD0c-zK@{$KNi?NvVs=bMCXSpmJyr8DeoW0_ig%uBkT9fzr|GO$rC(h`BVA&3-77SR1r%g9r~3Pm-_*N_5*sZ<ixAAs+C(;0!7^5{FqL_&*9vtCif?ng-@KD5KrompjItsv(747l4jL>ic+?~Fh(|099}U83aPgz6n`<cE{TvLkt<9?Mj;mwYniZmJ<KX^y=G1<yd@cCDn?`@0T0=Ahg{LNOZu<-TT1&szv<7k`>V!f@8|F-D=!F_cF-sSlcBncG3TfDsD=+L2#Z6D7VAgc^C5z)>AxegC%!tj?hAL!d^e2M1Xc0vdCx0w*`d!nJeSWnCGx|1~&pEi@lQ^wDM|?7M4Dp55kzL%->M-hlu$0+d!Xa*kqq~7v2VDggfm(5-MKdT(AWNu?1W<-0D>FjC*5gUl`lhL-fn>x@a=ME$V?|MKc`6?PryLZ8i1X!LwJ{cgFkxQ{>L8+p$RRr|jU|H|q3OYfD;&>$`vQ6sLTd?(3$e0%NU9T+#ZEv&L-LaYay!wR6xJ`~s|WtgTCLG2Ylb~x$cN%w983sC@;GV-q`Pcp;!30{oL~Ef<)0uQk6rDFxxt??I2$RwQ8764oTQcrL^*q}bR{0Cgqr?$V)}M6Xds%O%YUZQ(IrAS3OxluBIN3d{#d4vVi3Ce8*0~8$<{lPEHN}r-x*B&6#UcbxHISmw^7-aTR|8KRrUdeFhlQ-A3s_rvs*tKv3=B(5deaWl2(9&huH`KziZ5a8)>!!#oc$HW*Na4iFYL4C}n7_0n87~$SiFF16Pw=Mt;lY|L=Q}?ml(*ag*6DWEk$h_yNUWt1pgAn~I9|-)P_Pa|+S)X;42>Y(Pfm2l4Pe=wm%eV)MVFzH37U*X-=2I~8T?&J#tw&l<3r@bPfbBFqjbC4o5X{E%~Hl!;M7GgUKFYU&;H=i(?Z9IZ-X9rB%@Jy-1bJWs41OsJ+N;uvZ+DjeLC2qn5~c6x6`%QTub?=5GUi?|>~ww?vQ5}BK@8&eYXy`lkbjM$}S+)U8-S-FwRlF0Gses<ndN*kB4Wj7wVmQ)92dchu2_Km8tFlLXE9qS6j89Of$svPe~lrpQ+X`G4sJ)09Z=)a60TYa|Gq+|wv&qow;%Q5Zbku%7r0eZ|V&H6%XPDQuScgl-$v@a~vu**5G1>v}p3d7z)!7orktUtFnB&3|La!H<sC?C*18qMDC`Ygyp`cN5KT{$3RvszXnoSXw*tJmYP`;>u3b!?yx1alhd2nnT%3-b9l%t;amV2vO8|4UtGy+gL<f#1v36C=e=s5|NsA#dkTT7j;nV+*qEkTKr<Ax4!lZMB?7=bAd4<0cHvmtt;i*>5W|6q6=oQyrjOUHw7E?jx{x&_1(6a)+-dE~OOhV)Q922?Q3($vi;wTHaGOSsI5e3HpM+^9!C#iU?jYRFcGN8G^uq%#Y<M0F+(p8cZKQwF|)5VU-5Q_-`L3SV+f;se&)tc$%c4GI1De&-U+lL8*Ux`R#^;6vkN5-zGz$<X;!gz#nDg^=EDu^?7icp9xWm1c4*k&#_)QPmV=mHDPMCd#{?u``aiKk_M*|THJA*#sPs$;=}WkohEE!vd_}x3@rA?M_NaB8~3QGk^Ov_`<3H_TjlIN3+MB-jfrOsu6ObmI5PlfwyqM>v^yW60-qsWhZ-s9@pbK>vU?Z6QKj~4aBpm&Njt);wWBoahO`=oAhfhp`S@h?_#z4pSBJV4uY7)3{AsiZ^u*{(YHQI(2~yUDM{&PQSF~$6u-;vLZDq`O4nw|3{$0k5Q9uY}oq$OZ-7~OdL8n{*G4z><zZTpyIv9{>=-f{O5lIg+5zLolqQh_DM1Hv;1DfdDBmMsNF!tH*2DCv*HYZh$5h%C0-NB&_la5P+?0brM&WoU8*|;1t0L9M-k*~}W;v_3T1ylgP@<0!uRv4oq_aG)my@iflK9$rLmt#8a#RK)L_^44a;2Ru|{AGO@mNchDAI@m8<%;h?Ev%ukwY656x&wjJd_nn&@b_3_fTe(6WJFNd>_P<WJ(E?XBOa2en1x?yPpQHJTVN-;atB3;hg3e$@CgY6_<$=S4x`0(e4eZ12w}u`=$t8@%ejbjt`g&t+!XsblawFgYE0dROq6>CRIZtlGki0ACBSe-1};%p1)mp@x?tEy&(e+@?C)z*keNy#D@g)}Rl@}OzgfdU(j@ep{(B~}Qw!sblqT1{aijLV=yKfCiu)x-%ntClbx^EJGIR@&X1PqC^%}oLlLb04x}=^g@aWtzH*K{mbE>@UJwa3|-?aq3n@s7K-<mWfJ+-6G;1@`^0`**knv4320EOH10YGolpv*f^G)l<hsVKOop8dOC6o-*KF7wul8_AQ3ZLI{WY~!3ZeBhtQxA;&-Hh%uEl?^pSXy3^^)$y~lJk_ws<P{-UF9PDXu@MSpV6d$0bOn@aB~$s=#R_ppR0)b_%@qwodEu)|J^f;L^HY0Fg{t`M^RMG)GY)eN`@aCxf-zLMHRV-rF1@|PGSTl?#@(p9y@4p)lyLV?y1W3s6lPH}TMV7LWENyHK*Xc&-R(sxgmYvFFQmB=Feh)IgIZ`I=311{U1ZwtkBB-u&xuw1-p+*V1uLkS;Au1=4bk*X$W}OmX?n62U$<)YgwuA-uVa}XN7W6z`M#Dqx9=zP&vWr*&Zu9y%+jtQ!h+9n`awoZ4($bVUvd4h=NP1ecZYjzwg?rk^Zm%sW#Q%VN(?Ep4w1nApcjaNrlsQ5Sri^ux^$kz2}9YRt~{3(bCg8pfn+>szLDot28%OpL^ytCJvD?=Qj*`m8Wshw=Fp2u4{7O*L(Qew1Y>zLRhWp2XMF(eDZ?j1n5q%FyM6cav+?H7*Q|qpqYz1}W?oN)c#?gT$nOviTS0j><4;rL<<$!ZOm_r$I-l!kj?u_0rHNr*O{rxS(%nC2Z}lK>ViNk~5r@d_9z(t$L_SFYpno_opbHK>Vfwc6*6T^Oq=Y1Zd-POJxPpsYkBMEP2D5F}a`Fy7&O}}=M?V%NMF()jPs|(pd!0JVAi#M2C9uxTElyRiMV9t~pAXqyVMOl!OikG1oF<mOb5qN^wRy<rvxCnsP|}H;6J~v&EyPPzX|by{K5sNPYv*EC@8>PtsT>hegdo<sC=0I;m+XR0G5fH8-d4A#y3V#dDA4Gk5rD+(-?@}42MSY3lwk)kLO;D7CPAOUd6<J;qE_EE2y{cu61>c-q&U8<P=mHU!K;{c6Qr2raUbvlY!!tgP1bg}ll2!}K!7eAfVl>II1M%GOJfs(a5xpjkhe{X@24$Sa6y2ju9lQ{dVfGd9#c?WklT3CyxdXcf84m_9T`iHAGLBBkNKP=xrXX)h`BeTZ!ZU2ur=|CpI&VySoe4;B`obP<^r?{7X0o!AP@PFWFWco!{KVS0d4hycyo>3-FzQ3Lk!TW#H&nYt6GpEbL$yK7eX5T_{IXmd`-A2>A=N{qM4U1iQr(1cVa=h!*u<Yv}3fDD@|r1L?FqN?NRE-DD<xkyo*KU5G(jaEur}r=w;EW*^Y~Nf@1;F%3cgzG_JWz8Nn$xFt%G*Cwt}yI5P505y{R|<>X|aRAr)(f5Gf*HS$GbBfDaOpC_VFmNm2(Q=iwR9A%C3qO$Z~P}B2X*65I^sk@vWg8Cc@C`5WP>=3+{Ag5xaR?xDu;^WQriu#!oP?<-dJ(~^o*hkELI~Ul`nNoNv8GtVAJJWu*)}UBueoJ)-EpG1qEWk*rvS_Bd*QA+x>m9!`FSrupVzKq$Aj@NmDTHL;CvEAHw8DyJq27<#$I?xv9A$E@eg+M<xf^e+14LYWGOe&`P^fz%^7t7>vQ=s`qBXFWWPYBDPlfsMqTD=@@{}^zOjrBRXcwVx+jw0!rhJdsg6V!~sFOb`T-w?DF<|57Df7&z5`LFYD)3_AY)YzX%mOgtD7PH}<aIZF+=Bo6TNkw$y;&&6u)&6qL}0G%0BAW9?`}|b12BJt{B;#!e^Z{4tx}w3p_&!r#5~s-l<+YXRL2E~&wDB0%v?EvA|AyIgM6E1cR5uYHR6QDe9j_62~&DI#w6|=n`4j~a;k^bw}3ok<wBEY53dQli3ra`U^o`{v^_>c{|v-s#SF;5-vnW&$YnpIT9;^Ty$^cqkbrYPo*S_9dM<vn7*NXjatG|75}36MY)>x`J6i@@@l=DH@F3cul(K6nG9(|s7SQHYpny`|k?=z)pSOTDL8!6oc#4aQ3!M9<7*68lWG1hcamZ0vT9ylkIL<;!Og>L|!8!9#hEY)N^xW_`D%q%F8FnC7BEq*jv&v<hGb9TFwjKY>aNA^<{krs*x!MG{>o0Dp=wt^%L-g-jnSC}C6tY2vye(RY5{C+5HmNCa(FwGGg;pH)J3lKOQIeJGUkGDbtZ>fhKkPY0WEq{~=bigx*dbo(nizh42zk!$@L?`u2S^he{qTL?^S}}o;Aubsi#21ojQ%f_C^)DJY=RwUbkAmR0lg<Z(t_r5m;*7s7-h6t3Oq?8tm}t{!pTl^@-_KDs!ih}fySiPkc;@t9BEZ}7nax@r@+tNA@oOrSjbf<7Sof-lxCKRpGiAoxt|AA(p#y=xSx+OX$kWYF*UM^-jcmd9jR;78eqR-B33)o8|g=*{~4^Zf}ekLitno~lp-ZL<WMa40&WFu+~%i!Ipu8g>JDEqT-RiPcvd(#Vo;jhl?NKdGyDmv@S0buAL+(|nMyS+V}=*vp-+gEIMT&2Lx@WYq3zq+icT#4+!B2dR^|0qEilsx_-lQ_2p@?U%Vx%%wEtpjWB#wXI=*xO;sJ47Nm!?Uo@1l%dvU{YW{Ac*s-I#hE(FW%m4h2eFUJx)YEdgZ>{$aD(~7f2Qc$pp{vuUpgbW+;)o{>WcSfn*8CbnLyDNc)_TK9pD+hun!r8_I5SfHzJNfM@KZExcO-(cDnMH%ggD$050O{f+GrE!HYt23-!1yPFMkRDX2ohW8F=`nz_mbls2ChDyy8bGshiYR)MtgkR{|$TG8+hr4`Wgml<Qf1>Xw+7jVBbQ@zVR`D10b3E7?P4BcH&14Hr)s8X8Ov56=K#X(LB$sicTYUqX`2zuFQ&HIQq%PM!XA*FIz3@7?re|P@_;)@vhC1+m|DI@YDi(lTLvJcd*-Nq*)y}Q1ZoPsLYmB5f*W6%TjO3D#>?6t6q#vC#5txrw-OvFGNrX;_K3P5A}HJfo_{Fc0(#z?#zhb9KkXC9Bx;&6*~-zG&Y!X0eHucQfodRn3Tm008IaN$)bf150Ht@N3P1S!2wA5mnrTC6ih@N?k2tD{r{DzerhQUtOh5Wh`iL&*>9fQ#-mA~4{L$PM6CQny0GV9)8svURG#*$v8jO~EqlWC<q>JdjVQDuizgycynn_1=yc%E%0?oYdPG#V(i}`-xI1V^<OENIu8`<Rha7$+D0GyU64JKkD6>8_$%<ua9P@*i5T*Io1PIoLV*cD|sI?HJlK-nb*V8h`h3fSFi=Qr_&n${UUpV^gp&8Ju-o#U7ObEN;Rl7^4;CuE+tkKn<5#ea@;Z&U5zXh>PQBH4zJh=yX2BGhQ-HMequ%4YBKvI_S;%^p@k2bWXXGNuob!duqLt`HVt&`9VWKuS~Td|Wt;ecBtXMqEe5!;fqO?_2mUweIT5IZ-X0j!saZO7-*_ipe4(Nenj5j^rK>Bd2hz7Ap6K&^Q@2l(os%o6R}Q6HGfb_-Jy6Y39jMzm3384(^E|6H)pM+Pc!wS*oF$uYBKdCf^f4Dv9Hw{fHNm=4t$#M1~@Rg<8Dn5So9($)Wxu3k;L1T#b`{b)ds5`?gi@o$Fe8`{ja?X^lt6YS2<)%<A;>}(!S7H30X?>U=(F~JKzVSO>yq}#l9`ig2n?BIsFEi5pTlKI{PodlLr+hEUm;FH%xIxLdR0k{`zuGRBAw3K-><Px|rrUx?c&!~8Io(c%#K_hI=>54U;o7JHk&R2qDaX~M*7z6x0#<o=caMR<q?HZW`ET1pcrF_Y@mO_S+808A)+62W0p=V;Kug|IIgY(+xQqA<Wd?rNoP#`V^$7|EmE+ILDcoKmANOlpfYoVH2pgQ+=ZZHqJZNXv+2Ed?PE~^l64kS8&N$zQKbVgolcc_#GqEhLdswEf^$@YMetf>Mbje{okFx1axrNrE`dcSIjfpRuQ20Ju)8MQvkSV1bYCo4*b;obMXaMS!T+zSE07R4>@h@B*<71|m8-DkoiNIQ6LEwRfP_Jk17OZYj=zFD$v2>!_v9)|X-NRRqZbLvRCEI|DELy-f@u*@uLueVoiPL`Qf4R?#~o+%*dEE`9eZcohTc3vI<+$}YfHi$jlaaE==np293kz(fzIJ$tbw`bHU12qAhO&<&r_q7lT75lfaC&a?MLPCGipCc*_b%@U8R~m$9>515$wi2e`10~!MP1L*R$sOOa*K|c%_(ocmmYk;{b_sw09_I8vaHA(Erns?mJ#`kOz3}S=?0unCSCz7B2zb5o%fkMSB!ga53Wwj{1P7)V`*Gj>!@02x^M25Q7CP_cR2a=w7l12zz-(vmEOcK^#1=a7NtoKy_S-I~GvMQNHdGLbFD9#z2W-7d2twT^uQO#=yhIO8@13$YN_yGQhEts)9Fn*%@w7`thqP;=TL4Z#(qUaKQ%2eZI{!-fQM>{J1d+D%pL-?BkS_l=&*Fk2o{nS=3}aFrv@cgRcP@t51w#f+S(H~nHsf%RCWJy(AjRb?APK`9*t~oJ2AQ|e1S=Ch8!hHfQi}!~Ze9-R@8S`y%)@zS+(<Q8nG^Gbje9220S&N2K)s}bd<?h^P-vDx0mZ+=pQ5yJYNhQaq-PYy)7WiKYTW5mwws;`8l}lRvPS_r^$ibf)zOp=-1A&o|2WTT+g-VN7Z>HBaGFA)W=0bq?B;Mx9K(aVVi6v#$KN7)u|v|{(Gz{;I}Pg(fHdL@WC0>E4Z21f5ELPr6&Z0v>P3R$W5tKgYtz%E0j;<PXo$-X@#wbc<uc|n2MlL{A{4>#IJc>+xK5T!FLKPmiOlIn-4h>v4er!p0D<J0zWRcVyu8{6Z>*KG3J(4Ipqmt4q-Pw%pnh)i_2w$o>41D$n^f4{3-lYrx+%c#hwoni?~#v-N8fq<k&QwsBOy-s7*dQ3DjwOSBV8z<WWx|WuXe91Qv0R)tC9me0p}=LW}LcmhIl{ea{Af=*0i{6?{tlRKWh4F3@{Wsrz7&O(bX&TMwW83QB1pZv*#y5w_kA&i=T33Ub(n-$L!|_;M(A~Tv8a?OrXyNVTqh72fbfn`!$5R(Iq+rccd~lJh26h0g7h1b!=Q7S{eKa#}(q+K8xKKv3~=3vHF|u)K#h0`F<8`6?|b9Ko_AsUVmxxa5;keaENE584(TUPqs_ROVB`b`b?A{pmWDCWEW5n57iM<e=DR%_e9AA<p(;z0BSL_X4ufSso2_<Et<FA6d@YTc2M*a57L^ZtnR-Tl1b6BGNO~Bo>DdUB?L7^R#;8Wss-u2$CrtnjVHm73m$gKVq<!538r%)VbJ4gG-u{mB6>BJ16JyTiX_xHhv!tnz};FjETSMmPsa2o`F!V?%>iKk`?ev=MC9nc{3&IhM4H-*v^G7rKczb;nWlP=LXS=Jdo(xdzp)Y?jwfYayoU_G2lz=lv2l!2W!<1##6f81DkAN;cjzNQaTbDbv63)L$4x>3I<B6z#g&8*>Gzs{wV%(6XxC8H7vJCLFG0RyKIkZS1vl9dp4)@Cy3I92|L3lUXpavim;)vII69ZjsL}%-&$9w=^B2L<eG+`QX*M#`7EDTQ^u6_7qIEf)Y^hJ9<#h353Y=z+F4nGU&Ru_CX6Y%*g5P2|1Rs|8;&%ke@9j$FBMJ}G`6=u9SdiTx5_JDUG`@{f-N~!7Q+w_eH2F%gn%x42Ju8rlU8=Od8R+#`w*>s(k~|&oc|pzl$?k(MOR9rIWGU9%iE-;zdl7YI@ncy;^jtcZg@lZ*`+=nGebP3}x5oqWPg)7JE3)gECElC)!3sH*FX}?R#%l<x`C;NzCAFzo>u*8AbeXN0(eH<HW3*E?^+>NEPj_RWhGxBu3!eU<=RGl>zY4RC`aL_bH1J-8E__ZYNi7f|4?u8Ms`>7+jrP#8qb}ztV_hHTc7q9wNq8Y5eZ;*5PA=0cDS@-P?Qw)7$`j>lG_WwUi9#~Hn{7PNwZacYxtn4Re7FBlcl+ChN3Ew|XJU<r)%zpYcUe`A^+KQ&i*nF4&-wYbRL)~w$yzGPK;!E<Ozp!#xrki^1~B9J5R}4O#p+Bzj`QI}XlE4m<H~4`_6gPHF$q3ky{a20dIQ6Go%sUKRf#{lx?W_-!9a3xTojA8AxK|JJg^^3QUnXeTl7jCqqmk6rl|tr&@8tVY{3>D;c02!H^s+6gS;6~W!Oam4rHG%4>uJUxLssQbF0Qm@U;Kx!Ll&ytKK4&=za=Eb0e0TAtgnK6!&i6g;rYi0>8x_4fswYT`2&}zA$)r(h=r^Y&nrr2fj>N70AIlH33?oS~jJ6zSK7mPB*FCmiPSCYe*l&So$x?x~B<?I2aVl(!>e7)>}4wh{^fyF}*27se{iA@nTS?@Bv^Yl;aevs)bpN6mAK{PyvAS$#4^YQykQK)>oaX>WcbA)?%mGHx3j>YIf!WsijJLt>nb+vyvSu5NUbCEyPsR#0+ZNq;m9PT<Zwq<NCzQZa5@32YK3(xs;>XhtqUUX;SdwL1EqdtAM#fEIZw*hW`C>@(3e#GcdP+IijnU2aY2z2~Omv3L4_Ia3twS9?}w+%Uy(fN4=WMp&x`#Q14b33;Brdn`G0+5PXwKQ`96|A&0S+>{HYYs94zrqa`_*J4G;h%oah$)j5v=EOE=Ns{M{G#LE8*y&9Y(62-mT?avN>vUG}OhbA6=F?MXR@g2>$6faj8&QO4LYDIe$286of1VeI3jNdsb`D1_t{z`aCqi&)0eyc2((+BtZ^$cwB*u*@TD=Ycea>B=J;YS%QrND?KYDEo=dziUhCG_BnLEb4B7-Vy_<uZsFnjT5Q<lJO=TX>XPGuN}?MbHTVyXOgpUb1E7@CId~rzz@tMGdycv|QDJ8Pax?H<!QaRx!s2WTs+dp``GsPussVf+JO4caKTWuV=)f$!HvLl4Z&WXO}dseExE%7d30m)67%bgl3QSFjg$Xh_z#j$~4Prflt>>67XnU9A*_$0E!2(b}TVfHH@&Sol4^8_7b$}KTtfwtc)eV61t%5`}sMA+CHOHDuEm>`g2huOg7kGAn2v;aq_n>#W}S?z<Fd6;Ch0ZyjJ?)1fhL|(EX5XJZ3#bFn+R=OJ{@$s<Z)Gk%tYc99cF)+%p^2yE!kWlSkk0VghMuw09u4DG%YHk!G>S!7b5&%Tt*pSO~QkysGdwAWBBbMZ~uWI#30pOJE9MAt;RTIU!U%5qUh6sPv}9CevHT{Z69<-n_8z2H~;)vPuFLh{J;T?MmC^$N;tXFKka%MwGu;>@Z{DneA-3N&4~(MmTCV$o@)Vz>-KD0zhy79WLTUEyx&DE~x4-HX&>7(}8pX4Q2$xRQ+WG(+g6x@dzB8<{<eQybsN}glF+G@2T7CQR34$e-e@Z^O|=5)YiLI7^bb5p?YR=!3Yjk$}vghZqx=OJ9c+*M1+^+BwB37$C?I*M&)|F9KA;kX!u)6nEbVr_Xdo^MSK&r$uq;QDyScEoa1Btb*=SyL~U5B1&>wGFG`;WhIKcVk3)}f9p`3`Ab40Z5nPdn7)RRtk?adU6G8i^p-ckNxd_*QU}5~G#{2W(?N^Fuh&ujez2a4v|7{2?vp76!ZnS#LTx4-nekeo&R7#I6js2=E${4<f2VxznL*k;*5<QDB5lp?)WYi-Y`2BoEcaj15<zB`#4)PF!H)`+8(l6b24~{DTG&3ZzdQc&OBAVzn7F*!6GuRz*0E1))xyBTdV*tMRePxbU$RV&p53FCwzNa&W&FZasB~6nf2q8RAXNDSiuO>WG7nmwjZTzYSfVaY}$eKs4c<WoRhe<BQ$1-<Ljl1Z_s&G6`A$=UK4+tVHGJ=vg?FCkW!YES5Tjke-W+P9AfV+7_esSbkARk*~LViQ?L=6Dq{tAH`i><L}4}_U+E_xW5JC|6Egx2?}K2;AAE^?=)1%=RAQsZ^J6l<OCrCZ7@5Mjg4=dBs<CcwB|NpNPl<@o5C?$kz*#d@pbf5FoO!mpT8c4MLzaeV2CA{j~C$J6%)w}9dx!)s^vpqhk0c~I$YghG>+<K@Uj3HVq__5UXvd8%Sx4q6>Uo`xI6TlG<1@Vftcmj!iBfE%aAGv<*Js&r53kboYK3@wvDanI7Q1@s({%(bi5#S?v22LO3<{A+-+n_W=$?46z45-+`c{yJ!uC)qq!l}0<PUmj8Sr6GuYA6NK3tgE}`_`gBPwCk#i&|=5}Yu3e~$YzN9NUf@6RQ~#SS7S{JP&2<A^J1(p)J3Z69+rwGS}a~doIh&s-jXq;xx=Nh+fxBB4Pui$uzi(^H<xxxsp4^PBm}MOeA{QRwNxR2!$D=(qkf6=UNCB1`x!i$whD4JH$i0U&%}iWk)aX(^s5+%qOtB4nNPp-@ESOlX$<hQbnW+JU|U|}Pe#uCS6JTSCa&Pjlz8n4w#d;(nBg{|OEl?0Kx#197bivRGH2|%tTiO#p4wk-SJh5ueXf(shA75gdp!pvc!DMEDf=a4B$X7xaBPz)Wci7jL~Ab539_pwEa=<EM$Q-G(|bsdQ?0s>>)vgT)q>$Xd=w6eVf6Q|n238iwUrwKR4!G^#t}=cJzl}Bt#Wmv*~byTLU(PFiip2+!sZZTI<DYtN(g7x%O7a?X1HA^Sb~g4OUvFn`0)fmqu(Q8yPJ<M40h&<1>m)0)PupO$rGKvR_HCGG!-8-DGwO>GqFK9ErO=KJW@CKKOi_{*S$}9U(^8`V#Qn@DHPE4PTh^}HdzlaT13x{^x*rwTYhMD{92I0k=*#7T_YeOiiWriQlmqkYS$}1cf^V{%dgVRNexNLc*|ss8Bd2z{xL7r**qY#1-uL9(2}m|@gVD(nk9htByrYUCbv3LSNu#y)Ftth>0I259Ev@46P~b8B1|k)Jb~Z^ba_zJ%3`LVXD0PRIYQ5gt%kQs<CH}L-U{3n=w^@L&<h8>bLbg&(gM<l&GNb^v{vcB#G1Q}u+ra<0%~m}%NRKGkzb>yD#Z-%X>@j|g@@j_pgKgL0{nhO>kTp3zBb|tOqppNe2mF1tX(|R`;98+HBOUXGGPDG2J-V6iiNrz8Ph5iJH(s>t8m`DQOeC;P)rt?8XPyv4ql{`)}eCtb`To1Da<gewzS7YO~+cqG1qnIzoE|@m<2Ivx;X;)&rBg?88oh$8tg_bCiuU^ftpl&6cGke>^7CMsQi6*e@$I16f(eTaFqx$m2@eTLvk+8=tN%Gng6PX85W)W3o1{MD#C!LR+Qg_gKuMdaL85i#d5v+5DO=fn`3&163fT>=rfG4J!#DqopHrOo3X<o93IgWUPgF-au#D@j52AVJ{1nB4;`@sND3?ujwJ#NdYP4!gnu~mfNXJ&i`5rnKaX!=9~JNr5~?_2G5I&`xcl=4A*_LeSPHONF=qh@+LLp6u_o3-rTCJPT4*>XGltn+4*(XdeT7Q)E%p?xcabtu4JVVYo~fk&lu2I8meuOMF@X%{mXJ&j74Pc02|n9?A|}V3mI0S}Lgb5X_oJ%L!Yh;Kkq9W1-m>zrTU1n{cp8`UrG_cC0<n(Q>Ln74yK%$kvI21wO57NVoTml3cg|>D%Yu4nN?~abJGNnHN*CDNowQpm{G&aYYInKWra#LQ2lOqPbXsH?B+`27s-CbHhP{ecq)8e$sDH6y>Juo<$)#%@F$IMzJ<{*S<|x>n9|5tyVn*W(`olAo$fFEg{^LaONMd9vXJSMm1^;b?Q5}g9z4pGHN6ql2YEZ6M*_l9$Tq&w`H0%`>r(8uxRyE@#@MO-l*n|FZ`d#{Z|9v`0(g^L-3@`~5i*2mmBJ^!uj=TvIViWMP8~DJUUc@Jbf;;Y<>fl~9#t=Fr_9`4tLv!;>bV;N4{Kn=dw06_!I3-_jk{W5pc7c*vCUpU7A{C0%II60+wr-QJeAAl%Zb^RqO%nHEuaU_h$NR8|uEH~PP|<hm`O9|k3<HaX;rItmMb8##g_>#s$MPS<MGp5?C_EH?R+PRSv<9nEm8}RrN|h-3{w!Gl^Vu9jasiY_`_#hP{(A>2T5EBNueUAKO>BXqO6Mj$68DO}mHmey)Zb)@d<p_^>!7!778E=Dq<=ok6cf)A*1MgFL&|#NRu06;M(2(d%v(LRq8JnodhLo37(PSIrtAJoD6vE-lhAS4%!o_IZVo*faC}7b+(*O~Hq{cpQF5a`a|^OKUC>U|r#3>C97q)(8zycNB$(q~N%7$*J?N)Cy?ISxRkBQFvmtRX%iCO}4C-LM0GRQmej|>f(C$PsMxliU9&x)&%7p*0Cm`zkSmY2qtAz0LdsnNpV2BIpt-x;wfp7uvcA1uyV>V4itIT_V>MN$q(7x{HzW*$9i6*Fc4OPeC$yKiOQm>(PE{UH42#>aRTeY~vGzcq99{bP$UR&*@wd4)MjOy!R+&|Z%{>ZhRXK%|7!n72%dRiu-@EIS{ryUv(?TO42Y^79O*bWdfVQB?+k}4-qpE1_2n~<RW(V=%i&GBBYd^c@<W)8FZIL!oi*9`AyEMo=!A0^j$HZI|L--@6}Snkf}C-aiRgo2az6c`zdn$}!Xd)l_Y2K5mT!4J(#^#{_P@W+?tx9wpZ9d?$x{<n!Ze1}6qXx%j=^69fXNfO>tTs2_Hy19f~w4n)3ag?=@b_m#q!ZkKocG+F@1ODB=TEq8=1St3Cb8J!Nro@C{vHUB~xj>Lw&DeeVb-q;QcoU+Ay(&%l<T)@_SMseP>M#^ZO`8uAhWJbVnXVivUN_HHZfJwa9^`>(Q|X#dhKR!95>xdhA{vC3bcBG>i^t@+-Orf4v`QTJBaht-TxSLrs4pG1S^fBAP^g)+*#~95a#OylkZ=_C{;mhxfm;hq$lpL0>8m90hITtfd?RwgZUL#T6uLS`?b5OOsK^PSeq|{DexQfJm`XGDbS(Ia!h%^-b@S%!{`6wI9vmMCx@v)ZUU4O1C<kT%#ayO9p33(Y48T*V=CA;}jQBFpip{dK+gAV}LjpEkWyiINvgQ?%H;s%3j?BlvZCNMDZ^pngY%yAr2{cB5!UTud>3-CXD%Pjo;($nm?3dzbyOG2mh@zyp5dhB_;6DCs9S(G0TDX+Fg+r-u;NuHWuO>T3`;F$uCn5o;mB1jhj&tXkz#4VUWd#~V>|FBm+@i}c%gsmzq=b7FBvAm2VPwEFG7F5tQG2~edWnW6RAv<}w3``xel+Y>BSs75w!vPXU2`?#RruUAu#*Pyd|!4y1*J#dS1j{)Ihqm3^u-5^XOW}6(pRnV-geQR;pIu`#bZjZUf$zEtj@6P^0EO;k+5(q1HPm{-3UB<2fAhmfVG{obW7S=eTr@(0gC~N!y~iLMSL11qUI~Tp^h_Z!H+I)9BWrKP`z~MrWPj=DR>><s~lf-KwG4*mC}*!LDZ+F==GbKt@WMUlM)&loT|%rUl7m5CL71X(-Uq7xN+;2g}JAAcM+7;!k1PXxu%Gg7(v6OVcW+fO7^L%i#~#%9v#I++E9*RJifR!iVK}r41~NVIiHRQ%4tujP|~Bn;#%v(mLoGOs&PmFvtCAd-*2k~EpP6O&?v-mn?CbE)=a!=Sr(9+*}9J(A0Tmk1uc1V6~qHZsEtJQR_HdtFKDt6g#9A(*T!8%P^)#{kpJQ`FMP1pug-dND5AuWVvMygy=L^YwI&ipAUV`DIf)@!1>vFC+yu!Y#++v*-|krW(kB{SkuTr+01KCXL=LI-^ltFiP-_JxmFI;eftGN1mQ@l}h7|Jw>H2j(9_d5qPcF1k;PyTKY}JsQS7U*ZcXTy*DH&5bMRH<odXjn1p)(u7fKHS!`>zNWw@GyFX0e+UBV68YG9*gOFDrIb$|AT>Ua`Kwv65!L3S4E9tzMC`HpKsR=6pn2Drn0axg-p9cYbQF*?ZeN*$h#|F`~GlLwcBlE0Fq53CZ*ic)&xJY|Ww&XhqCbl&QPYJ-%Bs9aM9=d=ck1FKw!+_N|HdcDGcOJ8rMUWc4^&2|nXUkGwcO>gaiz2OGhhH9~vhXIvp#9rgZ0u&jn*t}3^w8_>?HK$)*jx8^hyI4U5gf&7sSSp7t;j&t*&!4-wr9IVp>dMdRoWs&vu?^?8rHd(0)it5pA4ETub!L@O9lV}b<4p26HdJ|E(<1h{P_N3fg_>eIN1)mv~CE>VC?&LUq(RCkih(^sUY6`ET@rL3AZMYYrkGP?2@<AX>$Kvh*E<||S)u8Yl_cBKY)uD(hs|m-VOi~$+(5^#cVHT<R8J{B9XhSLF0%R1(1MA*mbV&J=1_EhghLH3T)4c(q8Zks`j4|p9v~$$cYKzYiRTlfxdd~ic@Ub2YiI7q)r2Zy-93lfviI3j+qMgFbw-<{kdIS<XU>tDbkwT*)OjHh{M-ISQ%hk*vUX93)E+VH~4h0$n&K%Lx#Q+pdH^fTBM70&<AOUb-KtC)j7^v_Zmdi>}fjELIjys{j5x-4~7}kA_GUm=v`^K(eRWsQ%HSa9TfeIHb6)GxgTl6Z=Tg!CfPe}&F5I&@)T>jh|6?o|g;#735<$CEkMkCakNa65!)s2S-f2<me2+IkM1d(B7wDO<#?<bYN!?7LZ*?2AZL(N$rt|&fdw;;+C+F#2jpHa%TpKLUl4k2h+QOa;|icMP1PdJjvyAvd|bnS#!6(U@h0Tj6=+DL$KWO53eYnzYGqgj%W0Jye_BT@E)6b!$Uqac9-FQqcbIEmCyWHjecl-3Lp+$L(e1@QVqv_-du|7U3_!3k-q52xMU1OWuh%7A<VISL-kn^+eW={(ygFPbn5!|+=E7F)5#&fzvTvSrErH-!xWcw1a=_l?<$oq8L{SdO9>B%9MN<Twif=1Gk4M7WXPa@uw|hHSfU;T(idcr)r@|G`55w68gbM+Hn89q;xY!a_WQEof-z*F79wJqo(;Z>XBKQtpEmUP(~0_`=LDL@Tt5=KVq;M+}sKsfpICbPaU#3y2T7eNp(^)GLBu6CLGvBSpV32Or$_<C%+bKs$N~4_I_f{y4j{jzjm^&WB}>Ai|>RNiGhbdDn(U=}wn%NcRy3eHIN;kkb^7T)1o(Q4@yy1~3jIrpBv_$~8-b7!#rf)h~(q0i)u8AI;YLW!AC90fhQc&(moHArl1<@((82WvJbqPZQ7cxgCDT0228G+Tp-S>e{%VuHX8)$y&)gSAEpjv|_T0{Nz2VP<2`*ne-UGnMY8-gD+IR3>ZO591&LQe8!xE+^&GDY3LFC_Q^^iB9{^<KPze!fIFI3UrIwdc=av%un~artIDf2<i*oTKgr4;^EIb^rSTLnZ#e@yxQUKF7W&e~&=UUZioaC^+JW$Z=+bQ5k**)DPvNk0tMeF2sB-)}z>Rl1IppXb<7}p*j&D9Lt~8Ko18%J#W@QbX6leah^wB3=!|RGk1GptS1A?R16~c>#jJLzFZ#;}lK>69CDw9Rq8M7G+jw-UFU|!fz+%O=OFC6~8*^p-{Pi}-EP}o+&PNL#js*D<4KSG^mgA?t7c#~EM_DHkKNV=Q33@9^h<>}$}fzZI2JmG(;)$OP`-i{x~GRD6d3O92{p(_NHN-G<86bPb}i3LC_HuU+?scdbCJr!Mo??3HyX-9ke2qhrObl01WG!d#h5Iww@9nndx<Ol}Vo!8cJLan*MTF;`6paP*N{4`iD%u<uw4R2;Kq6A1`C)t!Bc9n53yp~*;VI<#_pQ2Hf!nygZ>E?cQBgA!-5)a#1i_cK806ZdFi5HMFqq$U)T<JB6jiKl5T%w_jh3C(F`s=oc6L+20T<U6;R$;(eD%3pl{KoWb?jJTUp)8bb(A54HK(m3597Gy9|9HG7N)sLZ6ZLWeFl80L19xHlt#R@0QUCbb7k84l@c*hp$ZidoxBFu|6kro4%HjlvkO2iYooCVBG}C?A5`pFU2+o4=2iutzqWo8v*G@<nwk^*Cu5b~#rDP#&SH{EiVG0!?d+VZO2I3$%*s}%<cH<CAtiZVf<uEW;Cz}1AGt`&Oaa^N60$6iVM71q^fVaPlB2PaSX0pm0zmCUh3ddmS0Is0BO@sR0AWro}N!byMCS#8)P-fh*ERZeSK>(AR!NV}|CRF#P{-@#2OF1WS=zSmh6|!(+W^I<Zs5JaGq_gsOs=<LUxRBfY%kAt<8m8<mq^Mk8k`i*GXJmAEi~FOq%`sD|VH5dRcqz+0E|_Z85mTPC%>Jr1)mJE8t6T&=pN7gnUV4gkhSg0zc=vSP<hTtOE&sGJ(r|cM+#<ew)^r3paqnqV#PAtZjIM=DMr=1<Aupn9&Q%q)h^CS1-3_BOWPaXY0N|{8+akMVR6}IN;J6hXOgX}WQbuMlehpfsvX=m0I2D1qjgbW;?hl<jwg8Lut3*L`bTssMB3Kp1HAfLPPSS?ni=>>x)3trFPEc3wTEbGuGd96!3PZQBtO1k<G^IR+>JVO8O(Hfex`7C(MD0$9Y7Um&)@aX58dwbP9So_RHTu-@^71F9^y%np-yfej0)CjF_%6w#=XEa&Pft48u}Hb3hCx|9LQiq)W?~aNT8^=bK-v5T@YXw7)iermlg74QZkEQ#<9RDYqXRR<-c-l>r6a{DKS#V4t;PLAs|rE7;30rsa7_a_iWZubf*ut3-8Yq3q|Gcv8$As9BO{lOKM0cCZ||$P;k-!>1-e8AK(NR`N>mtQ$92qHTug*7n;Zo~{=e!g@CSP(^K+x6^b?6wmcK?<PZaz3Szljg#~X&9JQb_E9ziPQEW>LM?VsjMBm=mpe01_l8;*({<i!>t9OSEZP!L6pA{H>}8W#lq;y@qJA%hW&1&cu;42nlps2UG)oE4lhAf=`>z6ONss18R@gE~AL4$A`U8=5e|S7Y)-WNWPS8?CDr((aXDq~?3r8NC8N=jFd4blqE>iS13~m*iGHmHw%Po+-7=+ZdPB*nwte9;#%a;@42(X^|h*z4GZP)9<fmT4%H7k6%5+Apmll$BQ5gcG`2eua<8tQsPT7TVO>Nz8*fa?Ei-S)?g<i;!=95o*USH<v1T^j0-Xx;6GG233hzw?}y}LM1x`%kwp|7g8?&ffCa{4UiF1&^8$}SF6YUt^#lTZURjE@x1M@;KI-5!Sb))V$fB~at&3rLY#~{<fn`24Bbea7?c1BWFu(V-ZS1Mo9a`d<E9PKlX+bp%F83HkL0OFIr=NTdl`)NEjlNkAA+0(1jf*u_f4YHDF4ok)g-#$fUdFKd%ABJX7To<62<-%6JD8x9J@&Q>)COglX6FE^gz2>v7>W(*ab>Wgp|~(+T@M&1Cffaq9R(0Lz{|CkQ&{6?p!$i?km>&=L95sLg%Emz8gt+lxrSp_qqt(D{(v<;@QhKXfurg_ol<l-IUrR0ujr4M3f)F1;4ty!gBx9v7|VO_IMrjA0nqeh`7Dm2iSS7|Td?0@2Gj+lOe_PnSu(gp8iSWeaH}RCaH9D=qd-l8=HvlijHdRd*kHg+?t=(Jn~uz>P)&$L)AhEl=w$(svEe%rf&9R|{AwIJet?h1O8#@Xoo%dQFqO$b8N;78%}VAJu5Q>&x`KCpa+;2FeQPjXXNx%>LiG3-MiN^c1Dv&S!$2zjV=62cpc@jHR=i{DoIqmHNmblh@NyzSAMRM@;Qf58%M8B@ZV-6>n>eI<bP^SIEsYiU@SBZ;M=z8#GVJT+h$R3)%<x;2kXn&fPA|K5I05J_CI&%{qA$Y{4k=v9%e%uWc$2Hk1JfE}RW=nW>Tpjps%P@CuX~oik03Z>jMdlA5t}Il7H1=MbY=qk&*R-&`qil@4-U6?!zsM0pd32<^-ue#u0D473wCyi+u<~3D1}J{ZB-a^*0`43+Kg|C&1(Hrm7mq=yr^PjGQSC0io&X51R63W#0KcwT#6z~^s0a6eb&EHG;`6EJt7LhowaGt^W*5;>`!U8@m<Tg7R-tF+^?%ekHT45VSi75)D__Vlxi#^aLYX-$Q|{EpLe!C^~Ii3RJK$pc3pnZ+J)>z1S#)@EQ&!g`ry1sC7@K#AV^1Khaz|BEr%sC)s^{)tU0y%=ZGhf@mbs<_h387!OB64mD5F5;+-IUc@o6vum?@}OCqK6fMqq&(fi2n#N&PTIwnqW02>Cg-Axvpmc}`hvaS5j-yfq>c*M>IfW+u*8DfnwHeI1b#yzD@+o#mcTHd5Kdqfu2(K*X_*x_TRIWVu<Sl>JwoJPdp<^s`L2jq658zf)>$!pTR{Zq}NZ%FO7<FIp57$H83mW<0LS1xTLf0g1Yi#hWE@d$sTPf;?#K;RB+Ul-ze`FL}t)S;vVb>rJ?A!);UObN=M&&z)9Jr@eT1xA{nuAHN5g<H{iv(8#q2u$rt2r#EfOxbXQr^i%I<6<jR>1*2u#Y5d&QB;Pqd*WSCUKx)$0_KNBjOtW|Q=!@S0am8mO_Xd+DkfahQOS@hd~70GI{ELImW9sIlADVPl86ks_c9;kD^F0EY~pioa<YKRh<izxS)w8?=P7zbb6Nv+PWubsFsM~-K*Y%~;Mr=eqAU>92FoE}GlBkIfmG%N<+{9UdU2OADVqF7#u$QPbntE^{BTE(Yw}kH3g)f~^*wujOxUX_&BBBjXo}CiGf4syPv)7zua@xy+Vgxz!d~Fc<qe<MD^N(Wb5oB0<f1M`7?#AqE%K)V7P=*q>Aakk8=^H{qjyF^<}!Q<RoZcg(@ZIg!^RjpJ!Y$J#b?pk2oOi-O)?ONw9WXIlxE1{G~S#;<&J12ry-OpKYx3p;SmC3c}l#b2auHU5-)#c{4eW8GAIEFu<+?i&7WP>=LC%Ha}|aCw6R^Z-Ds6U?hqYdzT0z}6@w1F?$6@D^&$mP5XRX{dD(D&OAcE>`?}l~jIsyE-asUXi_VP1px%#JMc@&2xp#G1X?ys8@Ym6!a0C+Et`}?|#NSMcu_+uui?(L`a!tBrdL7@wJ7k+ej0i)a2nc}-s6(Gnr=lcVihb!&NYW5gf6SY@ZQ7?q3!VsS&i>b`wrm-Au<l<QHrW-ipxwT%Dhjz7e92rfrPHaNyXf(^U3Vn(O*GkFq@4A*_h2iGvE#Kz?E#j-8RZ+qmvIi(y9nMWzK#nFZ}aUiS+m^~SaOi4{rFcBO%T+iH<Dt+Mof!I#mya|C%2)oJ%WXwP+hSQ9#t^UUJ&^D5)?p2&<h*skITmDrZJR?;yr3Y^kr|{g6=^^(m?8}X=L)|q42|iR7ZRQVg}DV7eGjNUisrc(xR_zSFHcEVEZ%#RRSbru#@vCHx>P=Rl>IXDI|;s-nh)fp%dCE1^P+*)PD*g1M2*wQ4OV0mm<hpFCW)IdFhN0WX)*vQeo6QPB1O0!nC!|I7QZj&$i9YmfDS4&fA-TanLm+>jQrXYB0uyGejC!!onNE!T<o#`O~P?tO3bDCjydRP7=|Rp=$UY7QqgC=F!b7TuHHZiGsR3Cprr%@)L#ApuU;!e6B5i4zZK&h~Y>F1iIet-)nb#(LVW*H$=`zAl=QGhsG}6P~LMW$7q3QpUXSHp>(}Sx>QNV!^W8;`$f-@95F$I*B*+gJj&pbRMSgu{*lFW;tV`EoBspF)^V@e`b4@74kh_RBfFDdgt7$YmYm-a(4RWIsVuy%x&14zWhb_nErzQs6J6<p(n%Fm-D3{POEN?nzbTqw{IJ$|tMrOsCcdpA5k#Z|mDL+y%_q7@gi?^y?Rl#!j>yrj1N9}E9&cDW>^24Xs?2IN&NR7p!Lu)c6$@SmRuirCu_T*8Wv%vMAFg^1E0dAm(!eBQO8%5kcNy1Q9)Cam7RqL5rGA;y5YYyF+q3`W;$4!CAat$W<Q!cen^wlM$V+M{Gt9ZZaxCa<2+uDn2a<i`C@GTvqIw+W18T4K>Nv8vGX6$pu{K$?f0ABoP2eO6MuAKD6L!>_P;KY%m*#*c3u{)pAhZa^cL0mjeO|_7&{x2g<y!?yn{ANd0Kh4m#hkgbZ82PL86Mjrz|zxTl5iuC8$TBUA4gO-q7GJm`<^z{z5f+REjGf{5U8Dpk7LcI#iM{<?w#20m(fg~d7-Z~ce!D~NMzZ6R}oMN7}R@&xjl`T1ckD7Xt5yGk#2;M9rC0sM2y(r0gZ?E1?PJvNgc?6n^uq@{F|H(aa$`nES8u<HbWp_f-Mc)JUo(=Y;VzI^|}fjjs!R-yWb`nje*lci3qamqAdxpw5VO8?3xV!>P6e2v~H8tFh^omUral?=%9j9(w;C9R&I$4e^}OK#M2tOTI3YOPgU{4(xfHOBL5_Jb+-vxCJ&2Ex(!Sw-4OsArhNxl6$Y%%dkSzKJB;h0Z(??(#4j|e$#cVRpD@xn_%cIJdZWv3V05KbB_B!?bjRH7pCp=Q)B=0-hlOE74rgD%HP^@x3`#V~I!`QPY#CaDHL8lN&z#1DMw%7pu&!Bo;Ae6@T(cy;1#Dj0uc;Mt>&*mMLw8gvHdnAl;%K@PP~fUBRg@$-AS$n^fhGBu`U8~XaaUJn!k5*Aysk9{tgQQ|-=|gr;NsLlm9Xubt1%G3QBq(UmN_}UOu9>VwI}w)<=CUxL?abWgI)s=C_+r^&_{(v>5%we%7>I>XbX%h9UBx~n#zjzBj<nh;BsD3yJm()4BEl#ImBu8#GIcZ)<KY4{dJSmrEqi%*-9}Yk**m$nJ9M|3WRvNd2OO;SCb^~4YZSZ7+~Q9<jwXa9H#(ZVMa(#;;>XkPJ`1~I*ToAXdnxIOy?$XH|*L_uI_%IH4Ne*C>|cqr3Ayv92&k_jJ$hyb1o7)h7MqEsoI%y-f^0`gqpSpGX<G+33N6C%t@-x>hNXz^3Tw1<a<pUX2dW+k)GFr6{OH|NB&3Q^4i5^;Um@dW*<XwMBgLt@Uj}2Fn$*D$4;o}N+)!cUWO$Kxh{m$yDs$hRur&)R~TA9ln%*iB?;7V!BMVd1;Wkf2rVgBZfvFpxUzLWujbpRH<0Rd+C~#`s5Idl8}l20QCMnkN5mn>ab#ul;~H{?(v7KCM3Rcu3=)tS!K03KkAkp|P^0FyqyS=m!o&Z^T9L^vV7!vOJl*^dMY^ufnj<swnwr(yjR7#>`Y)dTa#3_9gkX<=y=S-kon~SrDpa(yl1At}ay8^kV}iMNPQ8S^OiB`EYexHdc-2|3#zdm8emFEQDh1e(WBb>PVGNEE<Ij!XO9I0!j3!#%v;<HIGI)5;8Z$O#Jd;k*R+?mF6O-sNox0p^@o}9DO}B;Z8LnonwkCl11a$tHvQ*y36(XXmvVa~_`u0e0d-W{BJfOz#3o9Tr_}^h3pN^A98~Hv3^KA+B^;D)BVLByvs^#zO6TC=vXy25988Sq}6#-ww5dH-3CBTKO_z;W$T`yL)WFaQ6A(`DXU+23o;n|FoSFKmlgr*+!0d`GK=K<DIubVBRiUw@IVPuF0%O)LYcGAWS@~8Avw<cPATG7qFxogFPUGEh2L8&vDk|1PPE@cM$2Ri^7c`J>PWo6)h;8}sPyLrIz^}Ah#@v#htJY`Y=2PuH<YbujZk9}X>0L3h*1K&7bK0k26n5)u>?QX9CnOj8ay&*{T<``^P#bQ5dMXBy>Q9tHFz-`GN*tfHfcRx_E79po#@oKtdG7<)qThc35w&m1chkw(Z6~BX0sZd0vvQCp_$3Hk+Qod7=1@keZ2?y~iWft6;W22T~1My&`(@d+pI0N+l-s}N(k_<TjhiaQ4PrBL+1p-h=7{>+T<bw8tWD34L5mKs2Hy0bBfjHTF)&NIi51jQ6i-<ANW@N`Cuz$7nASx}UN$EcHt!Z%p#>pUQzOK+k7M=Hy2VcPxUWWHQoRUTbxU6O<(P3&n#vAQSl(Y}2D5)#Wp%8MqW+QecG>mR50C1ikG5yzf0&|MQzzmr1yAnBV?T^d<I*L&gqY|FZ+v-t8%Y)0O7Bj49_OC#yJB3;THa(yovJ;5TuDbZlXva$MBdUnLvYGY=Yw&Fl7i8m;H!f<XU_ir&fJb{XQp$RL*_2@8-EVQC!KRY}^Li*3AQ<=asjWl(&*wI1hP_pDAgTY#JBqRkCva695AhP6ca^=2l;FrDDNhB~4k{2IV2XRw!y&h=E>SW^-s9}VvFjxNcxdDc<gsO({W^0F9#y_h;Bsqhwu@r&B><xJ^swp&SZ_R{nV7jpYP!Y&HQ)B#5kw$9W%lr&rUoRgZ@lg*mZsu$9ce@{n<$}J%#p(=unkpW`ffaRRTdMynaTzzWbXZx?g;NX%IfiR$wjjZX@G>u^HF%Oy5UzWK&xg?^(ZaZ4_v;3n;s<pr#~b^hX{OMqNa=-wu~*)wq`(y%E>(z*CDpZy9^%^o9@p#CK@a_@%t6*VGAut-FEL;K?1BAab%DfTcvX>@PZyNiCD<6V$M3p(zIXN(9O|57=QEM3|(MG@NDQCk~l#LYGn;#k_6DmYd>QOvzTHUt`_AUZ`(ec6y#x6(o|lec9)pM(!pmb(<-jsrVy8hWKXpXw1jJ6Ede|XH6u%c6gYCcYcR)%l?%O~qsD!7b_=`Xv}q^64Q>~TBPI<-Rwk|gt8Utt)W37aJ5<K0`SV3*aGNH6#*5IcWIEM`iRrL9<&&m|5qwn03O=?TYS<NuEuFY2aZ1v!PcBYPh<G6X+IP*Mwr0Z;^<_fXWA<aJvM$*OvsX#sN!mn&09O6ik!dHi+@!X3Kfq?4@OQ-VrjcsH0pTAY4rY~^(o*F#Fn|#>95#RH{*#58qYeTOSpgc83LnJG&)yFQuI5@Y05zs2-90O07#gRz`W!H~Jjypd#&8BLo+{&EgV=p|IGpklt-tgeFjr2>2Od^bmny(<MbxlCD6%<Sb#c&!kU8nxb@iiA*H-gIxue1~sRbUr_ti!@7H}>p5%at=30lse>x-QtxddXGZP_z=Ix0nJ3-jQZ=%FX&xOZz<N1tBAOlCoTPi<mCOfKW`Qqv#DV)lS-RLF3JQBBOqLGuR39Br)aM6nl*MCwXhPt{+59}Vzfc~dikS|TSca!8oiITthotz3v(@}9?}$eiO>0n`E?;Ep2zrEs%#y85Gx<iawic8Kbs#{uy7bSTo*R;<9(d86=O^I)#Qzc};jlyAfILuz(lMe5)-JRDB*nl`-}4o975k4{jn5@6ji`@O^N+#JnG#?;*nxRq6WV5f!V?&ZFxAPuFL-H3yiG~t*wog@{=Y7_*c@*kbipspd}glG*nkD@sS3zL19RR}=mKvx<~Sd`yA#Y&GiE229mK&#-IOh}1suuvY(GbEA#BhIdVFyuH{lgQatHJ)fCWiWlpzRBsSA@=B1ygNIsJZ~VCk&f(lM?&DCN<l=b1zl9o>(>Sgd@1{DvhH^4k({C)`x<#jzdui@gD?l8Y_|=C1<d~ddsXNU3IPHE?*KH;OP$W>ULE8|56e$*o&KbtV#k*&<CPOn2|KX^!?bQQRXRBQw3WVlg`gyrZr|kuhJ_k4naA`aozf+sb6RGlP93mx2M7Amqk_K}?9<!KobqYJb2>QGiJ_0Dof7sd1jCIE4i3F=p%(e>SH>$ROqc*M0V2i;FC{1<RLXg$IAL&&_2UFr+Gk*hCMG5%n5dXM&U(2SEA4ga)vdc<Wc=u{0tXUEL`aBKIe{YLk^(yM6F80%P(*5sfFd#}M0B8#K!S>g1``uZAR&Rn1QJBxFhRit5;#aeh{OmgA_RZ|$ON)ufdmoM_|!*ZJxA&@Q6Z&c6b4gcA_orA!a{zCz{3^-QNK6VA(ufQ@xE!XSTYL@5^+QjQRvyzShTSbdt)QNrv6@4xeVG|JTCc)X!>Gc@!&>B5m+_rO7eUt*ad}>MT7&~XmF#NAY_81TO}SsB&c|30Fomb7-E!(c<2^Dh$JE$9R~{0M6r<|@-YI&dLhPWN(?>YGeHK};Q_B?&`}{lMWnEqa6lzS<6yC{r%*1#(eI22Fk3tlG0A}k!krY*$>0;*2@`C@L`vOhy<B3&Pz;r_%AfbXM>zrhcRHiB^J#Pm=A^T}+jj?RtE4UycIuc*qr6j63$|1`<y#5iAm805ed;h_LY;F;L<v0Jmz06wVzFS0&x~7~ssZq!V@w6ovbjLXtSzh~@El@z_&s6jboxF`{IWW>{x2t%7yIpC9iIk{=4j7<vXNbfWZ8K-+SAN0qDIodjhsUp6^smor=oge^c~U;(w0u{bRyR?(eFY}EMgL>jm7ZMvNBnoE?rS?Pk-prCv5KsQd`Qd5sm2W7^7$*@{qL|yYA1OV_luc^zftm{?Rhp@6q8VGwCSLVlp+SbklEcN*|hv(P^<*;(N*aj+0$rOB88QdK<}Nu|yb?t@7QBQJ0#e=fVUQi>$~TLqH;@V7<T=Dk2&ORz)H0(Mxh9N0ojyVJMFdj!#IxB$n6lU=fv&!WT1r;XjmZUeK;BVOuPYeT-~hj}awiP6gvaw^%He3VT|pl_(Vq`4&l1o&|1f%qc>4q1wamco!BO5rPL1c(dz17E*OjKup6-u+dPSJS{Y+K2n0<hAnU+RR{$P2n7rUIYK)0+)ZT=%HQ>2T|Pb#fa~h(<D)+;Xi=GBgU+~d6XuQ>XM}FX87JC_QWXC(_8o6`#MLWE?Y)GQ43j`DMW%#N2=!39XaOSnm>RMrPBF*s#xM^>!=>XvVWGXhr$_Bb3^+GW@`Ii{Asi93eUGQ)lZAfR9;;IJXfnm{X8%{p6pCS{NKuBlx&e#4s6-e0*=^7OV`3N}7!F5dGLbk9vn&jLRAPz`2NEMBkxD2chD8~W!5L<tAw&T(Fe6igCI}rbY(jW)qLrwdpQ`I&J&nF#gxB2o5b=x=BDHc1>ty*IW-8{19#9|FObTi5uBsp%C~X#!M`YV^N}Gh3c5n4>M?Y9CU=k^KZcgQ*U%JVd9KiJ@4Hf`LTpwG%QmoMj<V}~pLRcFxdK~(k%S2M4oF|D7v5~Sdv;;s+JDxk|x6`ShM#g+=Xn1U<-XPCRD11w}vZ9ek?I1uAy225n@w$uYAD}%3qLa2m>;S!=$dbg+%O_(UKqkma&O6p7f211w5hm6g<WP7x!H!0pMqc39QQw;FCV%URcvWpKs47mE#F#)T9(GF}NW)qmW0oWES>ZPrd*YHEkM(B8tx%Rrf@D^--u#q~ITkI4rTaLj?tFLA>M{6W!GXXj5|R!^IN5IND`?ZpOqvCVWe(yX+xJ9z!pDFsT*8p77cV76?chOYWD>s%!)4_yA>FE*=8=UacqS6)x1&tRm`B^A<O9Z6l1_=R3}Eb)mZRBnns2)DgU)Eoz*bFb`|q@)5xkoq6dYl=I`=2iU`-Kjz*-*2^_?iIG8HqJ|8}O;<SdDK<@(}&jGTM0cRK>lpUSD-c*1aDPkKn=xi<4gR9NSxQ}IfOub^duJ_H$+Q|-*bKq$!Bkqui_8N(q>{KPkJZ*&zX%=rgknmrgKApvJgKe3nTu!!fB{mxasP%78Am~BK@P3=53J66cHC?w&Xt{GRPv>v~MvUVUMn-r4L({*`_{7rm~l2IA$*?mu5ooeiA9$3Lsv~Q+(yi`f5^D3m`Cn;TYsKlv}78TmS+!?mIG$Kf(Isinn<DuVMr^N6(FP66K+EthD<E)=%A_N@?7z6Dof|m5Q$3o7#llb_J9~}Qw{072`s)&9XU0t7B?~P9u#LNjwJ204%VkC$bCED+{S4*hj#;q2B0Xf6)$D*R?XNVQjyK28my4x@kwaR5r3bKguW)%Uk8&D*<D@i)AtEY9ht<NBB7JsDC^rXmw;?)Wb9sq?u3$7T4=y-%+E0_hrH83G&RKAw}q1iI!al%09mEdySbu<+ra>F8KyZ=iGqYX_dW!2fFEv!jrJ~m|!SWp7pIpD}22BfDOWg(?WoDiS5<pSnx_~gLY-_p-RRiHt9kpIrmR-|N<p&|j~|0la4B)0^qJ&D?$(G};cE<HR`_5Sy_2=H0YWzMk6T5+|`jv=K=PwQG&)l5ezO3dMw!s-ov3Yv6@VZ2*^IPA+B^YS#@|K*yZ!KQx&$J?3{lKb$n<tEM<Ai}mK;C<1F9|21y#gTf5g-kUcv#|19mMLDfeL}YnK4FFNAzOcLUm(-Jv#TCRM~cW55Ww$*z>6YGa3cq#>-Z2+r&If$uPYOU9AQApF?RB{QSLr^U{tNrQx#deNqiav#^GmbeC<V&1C=AB{n16+p#gzP9J}f>aP?aRqoj*dfpE^vz&Us9!KH)!H3PACj11y|68m393E7hO0_SpUX{*0yzo4!b3}<aQ&SD<AIq-|kc@u0%=fAe2-T*|*6f+5|#96PxQ6DSyg|)_rI0|SG!?K)*+W5;8F^4f)eZONZy8Tur$5WkSn$E0D7`R7IFPAl2w2Ll0FU1JGZXf@|NjpuqkS7(rF17f|)bTK=SfP2lB%%o_zd_nT{A4Jwh4B4*w4=H>dfKYK?uanQ6RpqK&jlWmubIN%F{u^g^07pq-Bx)WuXMK+4SZ&OWo>zi$05&ofzF_X;D<KtTKuBHB)jN1#qlRMml!#%4&T6-%^3pY=PDj(k)Mr-*T4#N4aD;Fp~sBs&}V3p<gsWdMDdBN>rLWgO%vhdK~miC6e~AJc+6dq9y^Oja?-0{b3U57Xx%wZ4X!W{4czBqXgLcjTM%qD^^49T5YU2iz$M=y$zl$hN<zdatdaN;TI;4O|5@3rBzL1V3E{X4K~K{7^)~!UKH~@)m=R3Z_7|G@RQx#>Q}}^WklBiop{Lmls0q$~^#M4P0YW-yWl!1}4O5LVaU!_M=lLuV`?N|}N~ICXJtvdx+D2+K8j*>iG<Z}|r4(8Vwrn#cy)0FkfKC9g@Awmi_RtP*KB2{M%R_p}HfzcQ)apte%=)L{FqOY}>w4K;D}_5ulXT<YS)TH8n9&rgO_#|&yewCbr3~1-DxodBG&Tt_xPYTz<4U_<P>;HC(R3ULV~B!)7_p_<IAXCdMRZ!zTCGYV=j<dot>|DR%k6hOi;Pedj7jVW=E`zRbkIAYNhIb7qOd(EmDBzsCS!8mn=fYQ&6s9<9Li=wyZD46H6TdB0u+O(b_@Kfz0Ib~*v;2iU$2^iMJU8mcAR2SQ&s5*lhV9@VD;Uh77pb+R5w?f7y<>*%=FT*UX1LAtDfyzVqeb8(w8_1{NiWHC+8<iY0(C~rJ?2de<^e>fsFyaHtFAjz8R12y;mx;^hLjfc?N>ZK6`4;CdZ2227Nkw7;8dgfK)FR_+glzcuOrl4%g51%&KK`$JXm2&LWZBz^Iv_E=io15~BRl86QLN%a=W!`xZPUWdQ<a{PW<G-M|94*~>g0(W)qHoyY082m7QxnAZ8A7I%ZMOyQSvF8U||n3hu7f|&lR5)X^E%olhN+lq=Ww@`vVu=>C|QW1@PaQp8e)YS@f&O(#`Xt#I;l)P;d0}&VcY=Ba79?;r~rf2I-wQ+VvCq3pVpvQ6=Y>7Tj<UNe$XbmG_=KI$*$tjj%k*9|R1UDgadwBCJtYfm{9u!8wnt|gQIFisYsNmz{1F9%w3*4*;UqmL#fK!@b?D4>8{p7x*1NijUNnn@5O{Cta))}Ijv%$@%v}1dYfY#jNdFG7kPn^GF$TBIsGxy+l>YHdqwDKS;JJ!!KP>2?hkWic#(8wEpY&8H@ITemZCc|a;)nunO)yV)xgv<R_M6Wo<lE@8pNxxhU{5tXJ5&CZU><Lbj;)i`>tCul#Q4c{U*f3`#O<u{eLSoxXh*lfmcA$N(=IKmAUz7CM1jz(^V<U^ZD|4H%QxrNU8<N|WS)w)v8k~Toann4q%t^$Fnkfhfr>R$G5MWlS8{C^Aw<U^)OTtheH#nx0a}HwacKwLKLch7nB?5uV-TJXB$OHM(v^eFmx=N%xZ#M$%Am7ZTEE09()s~d1oeUoiMt*VGPN5cigmgsc>LjfWpDI2kiw2xE*@)dYrLq1L)+%W*nO5`$v2F2txVg9%Y9L6jhl2&J(_jvIQOy0<dgAz_Fzl4Yf(I@oa`URo^KsG)N$bVjia|As{DZK4h<?KuAM}PWMM$tk9Nz^F=HZTxrl<|VCNS|e!M5*>%n6jf@8P<XkjN>>_}0d6y{QUFd%1na^nSWecZU=2zmQRqTB#5e>JYd|l%0toDaflxJvSv$A(Dz~K$1JYjq_JS`t5T4;}J~=w`DwsR(&dM^HSyrLC<UKq03ek5)d#6Rm<|1%Gj6@#f=iPD5Y|6+Y|{<QTtzDCF%oGMkVH?h0A+8rMT@YB|wU8pT~(Zumw<xmhevo)l3=9bV4XND#Bo4R|tlqYO?}@3=J>VEDpaT$BbUIkKARj9F*@Bw3|<Ifi~k45;*i6*#ou|{A~te`x>-YXhHt}Xlh8P-{`5W?A6!Ii#?I)O8=$Q902i-Ek@$@G;i3h&fJD<i^?9On@G(-$!GKghhmxAXTe8JMXF^#Og3cICJxv)5Z4$mT%)XC$xC~O7X~jer|N>IXi=h<t2mfs!e9d+1kt=J0NwWdHb3?LJ%M#(R8>DArZ}Q;{+LE9q4%QMqiD1(c;6!c<%FkN{oW3D=OPS#|A?J(z%(+3IXYF1f5UH}c;d{;2$cic*2YVVt;vsf1;_<y?-<K15(hHvnpFbPqD)TRYYYmyM7Y!e+yZ(jYOR?uHlC;Ow2foa!D#qfHwtaWSY*WBIvmJ|aO-C$^6B^WR;xpxqZRDkog%%oDyWUxR>h%caNEEU?)X-3h>ErP$AhCjHjOX(^HZYm_jN-7K(;;4mL}_^R1aEw)C*}Et){A6jwkyF?r%e9Vi+suvd)qCI`<zukewA(GptI2gNNJ$NhsobJI9Sc6bj$It@7Epas0!60U_4$bG5##{^wKBPl=q#&R-gi*Oj+SlNxZXD5uFFi2XF$U$XF1?7J*{-`|>UlwSm-H(UZuZwAKocH}=!(WBW#g=~oXe?8jF(fdn_)IH&x117Hb$Q%r)6(igGDYZVWzdMz;B*t(Ec{yIkp{^jf63tjBx&L%5Apt1G<^d?9K>-xWd`xHpDAOo|olnLGhs)|@dgE|s-<n!zaNc3N`oxH}s!xiHxC}r>Ph8n4Zr*~^B#q1J<6>mKA~6hUddN&&O$=_d_!7ctoK=Hf$;^ZkTo-Lfh!v0@QXRY8*1;*nE5X-_+ukaDkM@0fs3qfkQvF||o8^mPe(Z`j`I$?=KdziT<CyUZC=zVqWbf9%!^E7QcRlX<$Fmc`bur~<X5Y*2*GNB|GiJ2VJ`yEl$Fg**KuI&<VwLG1C<nSdb->;37Aoo1+4{Vbj7Yv4VROQ-F@_=l0@~gsQ7xM3kznNG0FXzDD2qjUgB;7T&xJ9~$@)lycJbCyGAuQK_fS$3LI-8|w6+N{W_R^JUmk;HWFw+lX#guuMvqBG2MP5g9M1qaV8!zCG6x?%)oIs;-u75wB`x=3_a>%*6BOYp079LO<>;F0V#~GIGVCsY;If6?A}{rV&Fn$2*tm3u)UM|#Nae>_n3&ZYUrh=186BA$l8EsR<3G}eORcOLLRVIWqE@mm&RGd0X~}c)^6iVt{e%Ozt;&qt_>$b|po~YX5f(InSE!I=CQq#eY(+<YKR18>f*T!=WgfdoevhXoLp)F9)glAij9OTee3yC^F*=NOU#QZScm)jn2l51)GG9-%pJMi&O~In_AG*(Z>AObhkag^6azt32=@`pA>5aIwgV-ikGfH*PPk{y4id109U{+Ts;``%u2xkxc7<8`fYng?utIP#+sLo+y>S0iN;J2RAkGkr|rRt9p(*#!zQ+^^$H3UPFL{MmR1XzuvsgK}Pg#SLDrEi0)Q8MT3y6ZFR4acTm^px>4kprWoG*}sS#rC<w3j3%<xY@6Q)o$UN#Wk+cOOB$+m~*I9pNrOqt9bC<22k+prije>Wg^h-@>Ix>2(;Huk}`n1g5X@Vg4Hu~GgGMh6y9l;el*!Jz`{z>_TIW;rh+np1n6k1Im+&VtZ%rt$i@8`Yw3vYhux*X?+lRhX&a3um8jS>a=7*+s?5SzW0(~zzu0r-VxgkucE669K#)E|uXepAo$<sf^H~pk7)3rupE+Y@x(`vO3Pp|hzc&zsEHaPi_u%&+V!sxLDNma}+U)C=&AC(dCA^v@=rH&Zm-OJM|Mgw62_KQ(Cf&)@`w;qz3*e>UR<xom-Pnd|1Xrt64JG!^eg=OFeWpIW?|Kef*vP(Vsv1v2gQ7hTSh4{&kuQfCiq|__{o13`--qk|e&W^~!tZ#esDn{N<hvL0$V*X2Pt<*gQ)&g~l{~%v0ZXiS)$|Xj1doS#nASR+c(*xf#}F^-VYS7{7@=_MmpT~fTbq%*JsjRa_!er}jLEtx8cRK~m!PJm>b8Oe_Mo-qj6~`9+`22`YjOJM=V+QEyw;lrkXH7yO6B)!>{cRVBf{9IF*$o=WXHU7?{nP2uE@U&t4SIGYT1tkiTXi`;%H`;aeP*ap@4+5bj=~Es4;fKs@Tv9*tHu57KQ!3$zfk5-=mM5$k7FF<j%w$?)ofXpRtazKv!ehA~p3~g4{ra!$yZY19|C1O7lt6!YBuD#$C`Za8kjkTUj9vzh$g!>IAH?Oojyr1)ARjC@2Y3q0XSVlU~r7k~FUM`>C)={*+PU5RD+`40y{Lj(pY;x%_T`1S4Rerh@#B^A2Te;sOl!ZrHFjNl;Xa)m&*OyE!q!hcBZKv2IZm41|z;%Gk-4xE_r_Un0)+Ix7@@R$4;(drV{S)=J)yN-;s(EL!PlB?+A-g0r7<p8?E2-jRa#u}|O0+o`g^;}96JjRPk;&w4tmC&#L!`gtKhA(VeP82oHior+%PGT%U-9nKSe9WAnA4IsS*MvG)y6q%;N(3DKN8s#2KF_~GJx>mjmj+Q%%%C_R-_9O;zz<cnecvzeIRp7;-dd0WU49w1-u;P}%y)z<?B%wPpnuX<12GP(aW=p)&39e*KPL&w#&>2TwIcJYddN>84noztYKwWP-<vi!tYG8=Lf@*Rpbp*MRkJ7<+ST6!y<_}TkK7BjbR&TA)0^!W5cR=#KB@#?+mwH;utRtEzCfkfWqJxTj(4xRevoPxnn^GQ$QP#d`7AG$JA|B}aibU1pwo)a;q@B6#E=5gehn}zHhAhB;Hn;zgeW-O7{PM25D-p7101B`|KY&}eVQ|@JB6CmnD2n%8FxW$7P-47D*14IHiyk@At^2`LI0@-+(4yd(770@XIRVrPm!;LL*{l@Zm^pUP_T@7sxgi7GM$2{a9i8k8)%P{foKa#%TDsBOLF*7B7|ttPrHW~F^^=pTq=0_zYiy)Cd}~>6EHLZa&V1eH*&CuCT6G|F*zm^k!<1Vbn|2J!L~z4)4EO*{Fow3}YnHJu=GY?&*OB9Fz;L9AJtAyrw6o)mwOB9-;Ci%I!&I#7i2zxnA;S3j>DFy!gp`h~<vehf9HzQ%7<H?X#WXiBeDMEJp)CcOTL=`P$SO;q)g9p9`XV9we3taVVh(LtJT4jL{ctNWtY;5fv8-Zu2zP;CG#aA)<`MjdQ2R6%cdCR|!sboJqU!;_3jS14ZBsl>l92&gBsiwKLq&-U<XP*Z1<@p)f9@sa^Jn&r)Vd%yO|mh;%`==Mxqg#8UAqLtOLejf0{*1MAto$tXob{i1a)3xX^92&+_0KUZPXbL(3H*#)0DRFOS-$i9YBC>aRoYWL~^o2M9t;Mn}ts-(f$_n{P~&0A9hQ7t`A-kAoh|mxPL!3hCoH_HB)}v>j=#5**?Z;umU-V2_|_Yi%E*QS;o;%(q@`CfRp}LUex1e>52)IbnUvpeKiRb=OMzdX61damXUAJQS&gkJGj0=Z*N}mYUOzUHa3>x2V-*#KI76elTiVi);^&#AfsN$r5g7(#{fe4%H!nfXf*kCIdVL8=Az;R%Ul35v);~1v*j_yHa3Z4xog1Yl|2R%hoVXKbxL%w!r#Qleq!UhEUY-HW<_uvNr%XiB8MD`3pe@&{W~=hq+lvM05Uknbd}%R0lu=M?!@xd@F_FrW9kUe;Bs|LDMWYb$0T~ZZ}TRZZ`9_-+-u~~8{b19?3VgqM4&<~c8-cK4U`2mxKtk~P$T7nqHMD=VB|h~sRnaOj&c(4?ioY&md2iE9vs*37pl|lR;f=8A`K$(C^lv`(78Lgt#Vu=5zoU|tYbp|!*)#ANq=D<N|;(2={2W|)%xodr3T_5DRxU9sy5Ip{HE3%mRWhmDCFSUCfzN(xd&_2Ed0=ji4wp?J0LuPX64_x!iPOy-%UP{=Jw3>d3NVF9p+L@HmmaH-9hYhw>;{prh4g>-_%M971PN-FZJ$?*r;Hwn2vKVS*5DCHh=21zjH^J#U~pABT0G}N#-j9)Z1gG!^s>USkh#5!Kf`M*HxWJWri2uv68?$R{_MI&Czd;MC8|M+-QEOn(8>>id)a|Hafdvxd7%%(wi9vSm-$5ZMSHilvJRV+~g493Q^`Ln6K~*`Z6XpU@2?10bp)Q(zeC~+fYHa>vbB-zYNKP&}|H<TDhngRQy|vAZHrPb!+}h7ExiE1}3J1{EqPoySLf#;Hq(|U5TOf$C*LqE|z<8fW-8Q+`yiAYd{CG$ArwCl%p|>RV?RH%cVmLg7E_6&apn|NEkEk&1ttvFsPyGkm^QZo!+VdBU_jptQP|PChA02S=7?#l2sAD0-;2I+~~PTe<<N;MSj|Iyxh{IX)=QaZaFMC)9<#;G3?kHO1eS3<9%5K$qsU*vP6lsw*%rTX9cjnf5a#)6JM2dpLJ#MBplKci<d4^<z2Ho^hY9Lh!6T52sE}M_*!I@ywd1Fh;6xF2P-r$9fO*XZMkcT>u{N}1&S(yx%NM!J~o?mkF*NFb2*S|vOVmnSHo<2MP<lWJ5niDM+sTrev_`v56C!~#<!b^P%)TJ!z6-=w~MIvIQgyLA7sl+R|qXEe&Sli`BDa>ELtmWd=yli3NxZ23$&vADfjWv{N5A+tOZy?%Xm~dxgd~mS9QL4%5fcLz84`mDI~>^ucdx8)HaM1?`1P&WKT=gXtaW3y#ZQUnFMW5fljv)(Bz*sxWb6qKM3?x<vM9ER!p2=BaVy+|16@!Z19FA*_n(VQ}?w*b1etjdtN;}pCq68LVE9WMTKsbADJJp<->q1@q5>JbQ~=lDYMX96f29pdTISkRBL^&7#Ghp&543_tDfzi*%bQ&mNo1T|92k~TxD9J6+Uu8{1hN3Mgv>MQnG-*2uwuby$0{rKH7Y&NgM|6gRv)gQTdB)hQ{|>Kr!Kwm`>m>Ojv;k0gzM85St#+VTc%D%L9xf0LqZwIO7rL7v2&{076k9<}j^_?spTIv9dbk@y(HQ&yJ#Cf1jhw&XOHu&EQE@^+UyrQCA+mU1Jc4B*}pa;C<2}1i;kBPw|>+gEbYn$DuhP6l#EDiN5v2cjY__bi6{pi9afp`1O{dCasKwl(DI%&n$~wb-Q)gDlE-&LB1}Y27`${&x<?gQzIJgBa%7b+$yFWIxa!~@KX_W$pG<a`j>=pEMjM)ANBfsV{crM|C_y23+_@?&G&%0r3~!bb8k7j><|>S0orHcpfd=**AdU;LXuD7(tB)rq(NKr!f_@k$pqm1a{-}q>*-FJ1*moIV{h1f4A>Mwj{vmKi)0&;Kd$B{x?a`nK3d;Y^0&)07o0wndtJDWn6FT(-twi1N`NQq^E$QAxZw;HD<1NK@C74tm!u?riI_j;60CY!Fp?3X(4uktS#BC7ss{)i{DDksw*9JMwvw_HQ<<6%u@x;<%05-@9@#n#l(D{CH-D6^mrnw3s6I|a)um4)V%G%W@f&c==K@A_<37n9a%00()&WsVkAoWV<~udb+z)K9bvXdu)%$_ph8FK}L*O9njInJ%f5uTGs?{)DVe429(J8@vr2^^WCbXrXOL1{(ZjRBqo87Hlp67<|Aq5{$gxHY8J)J#sU1y9El|yDD9JYd}!gyo2$`<q*&bl4XfY69qzvxnwGhB%PCi|x<(6CGnFfI&4&>$*{Tml>EOUF_yIr7d?l9_T-QmLC`F*Rs3gIs+Ie;}^_xd4U$olYlO4juzAAXo^k3XN)-3e^N?I53O(_L%Zt>&rE9*R`~^ZBV>e(*SDi3sbSig{W3@sY?9ypr$02L?pW#kcb!$4Y&&FzQiSOHV!aUOqS4WNJO9(npQz5rJ0n1xUgtVieQG)RA*&G8J*^78J=mndw{4()ai5{6NKXtEeV$C;=;m0HCPo?LRz#5fXSFB0(7Pb7)$e5GAD3aWfR$KHjT5Xus$KBJP_vCjja5qjM=lBA#22dp$t5V;vr2OYe^o}CgrHK<){~9|I$gFM@1-5pD98zF)2xE@R&H!D$_VNo5|5K|CriC1o>F3{6Ibl5jlK58;9pG*Bl(}!6wRNI2($h_5dFMWIUG%qgu;Qng)mRnM|5XV4*^3I1rCcYnSNa*;wG<pi$FA0i(gu0un_pe7IN_lWA2v7~slSa5X$uMSWJKG68VlFcFbNBubi)M3f|%h=3fcLLx~47Pfa_a=Yw!)fv+~#{4~TS^YD!CtFQjPR4d~6&F#v_c@hmIxA|j+*QWQeyoo@H9sBwG<&yKd6~6q^C9Nm-d`wq=oLxEb<uJb$3P9mSVB7Uf+|$3?~!kFeX0>atl69YLMwC6%y(zj-rIKx=3T=L>XUJU!tM!BD73#!uNxoNsR!wZ+sn7OnO!fH`8gl^#$?y$dWX+?6(>p%s6D*B3^yTQxzzR6KV@BK$GUpotBb$9$BCc1?#R#D%8<VqGxk>1MLur+TjtD^b+h(;MNGW^|3~)!KHOL4^S;0C%|=AW%g5ti$`v1T=dY?$C{MXu*d;H^l*;?{q!aT}v2cantmE2}%eK%OGeHm_8k2{^F_ADLjS{B%>ysatNreVnkg}pGsWe`ionS&LlAV}qzIG&Zir9Ct(=5HUNRJ;k6y1&pq);WM=-!}j0?GK#7)R6EnXwB_E!S<CSMZ=|?Ir}RO2?7UzSf(Q|4RwL3}(A0jx!5jQ8QRr7bL?Wx<Rfb8%^(^igqxRgrM;0#Ke+yLtWxYNh5KmMS&}5rc5eGYaRZu^i`j(a0XDgG{LL>z^wF5k-{kmFK4<BGMNgDU^0SS3|EslYrdckD-jHVP~p($5Dwx1GM)uMZQ*tUkh4P+{#+#@B`XRhFxXsSOzk_kZL}ypec&oHef;b&FO)#6LtGRGZFhrgpc-_~Ju<i=JTihKKYaZ3MmT8vsJpREGmF(Tu)I}bnTk(u&l-Jio%-2`(bq3d-dqaRl|jT?t-eek8K+QmKN%^rdtSKh22Hy#cR(8<jb2mo*?&s1ikA*gU9rL<%va~$GhBL*sm+BsGN?eWHW5f~iF*46_ZJFY21B+F(Y5W!qgN>ywH^b@v-)J0?grSQx)bQlw#<=ah5jL-4VEA&ZfdS?ntMypaw7)2E_lb_9z`IS0C*T;!F7#;K}2PA0Vx7JY6oEpP}GnaZ4C{GWegqU6z_d=O6Uco5|!@cWrcK!9GG#>v1FET`@-h(7cC}yhCTab_WC+!ywwN)!KLnneR*-(2SJ2v&WqLg5|Bb!-`z)I&-rhsFqXr%7;qM+IoC%iE=yd$dkl{1wLe%Prg=&#94+@Elorp4#FEF6jlja+=Ql88sXyo(3gCoOyWa2SKxtUW4dXPY|Is>`@FBC~-$3~1H&(9?2otK0r)Xw3u>x6TkbgoEu*w;jpsL)$bkKDY?#&HFiRDEkN~t<I3@f~HS4pO)Fc<2g9I3%JzDZQ*Bz|6!LjQ5)wH+2uATCuy%czybm#@0Pq1&RN;u7(wJuJ}tm@@&n6bfqsls`IF^-iLWZLOo1-a|N+Bb>(I6zHD421nnZ3(M`4vWB!Ewim(*5-tJvfCOP}nT9>iGv{`a4Z8tlpb8aWBVlG$_=O1RT^jJEo2NjakuC5FG!ocq<~jRiKpcD8id+(e)y@V0l#)_iDA_-EN?Wju)+B-E977rT7EkP8YR^n=+{O9#hShr3*hu;x%lnTvXRRS+T{yj*!PNI--Po`>_+wL1&CU~6)78G`4a${oy(pr;7AB&FSu~ZnI?XDHZ9u1@Onz&4SpK1DAhxnqRP7CkL*q(n)$fQn3W*z(L!k~h=#7&y%M*!kr|q+#D>nh37B(=k<4QS^9WeLsw^3vyZ`_z;wGs`nML3I#jHVBB28>JTt{ainHYN@C6dWJ$Lksdcr@|(Em$(dz;v{azS4vlsLt9ph4}tJt)}9n8fVz<}RH*_q3TLCwLamX$;w*#K0B^}zYOjamw5BwXH!B*>tGVJep`?*kjOqsO)>4)Udp6Ui?UZ0q=VvTd^Fuk;rbWDV$>JSh&))?}04lKSNzY80{KzV%Hl#zFi7@L{B&0wR@#^RxtlV+lhP=rAtr<<d4MM4i{{VYf;U%G=k1qIHR>Pd*s-ZCx*}bM10U4V9(mK%^krE7w$gzIySc5`gqCp3K{jgy&HhB>6Wx)*Oi&JG_>_XU$z)e|gh=r{adRZF=i2Nkp08o$@pPskCGW3i(l@;6AoY3(%o&m&p{2_HKk)|E_AFy7K#wqv0Q6x$V3-(p5fGr4dP2@jeHlroczB_qRwYnM>eqsrK^jC5GC`fTZ)(Ga-3sW-+Z8r^n(DCF<ArO5w_abV)e7?;&8mKt?_p458WM=tpJF)|ba%!Nk?=DV1Wa{YKZ1I5@(cFyM#|xP1A{<;;qdRK8q1g*;DQ^Rc(=j8-6=xH2zT^?r08E%#4r`r5%tb`U2AIjt4Y0R?CdS3lT*Kw0Y=F$w)|H{FQ#8YM^W_u27GQR7-YHe(pRLRg#c`c))R~05<bC($8@LOvKF&A&$QHZ~V!qQBL|u5W*?^$_(2J@JNROIu-=cCY-L?fQ0Pcqjp(L<QK=7b+1p6Ffil&V-Kzr%yOuS~e*Pep6(KlUsh^i{5Z8{+i+SyF{Rt&Dj5kcsc1{K_rfWLMYe}e1#+4T3f^ccPcwy>K{okBv&-f~_;LpE#mDIYGu#Q2#zTMECJ5Y$1Y(3b|KY>So~NGouu!;94t@d!Nu&4<3s6Of=^5d1J;f{(<NVxWp6c+q_~9eWuwS{MtB!cm#DC!F_7efbYWAUL3vuChN4$Z;SRxG%5yqX+~x6G^4!Dss{=Q+yB{i5{yY3BftK8l^!9COVelUx;lM(zpL{+@9^CpJBs%(>|rUx6TptZ>zmbM#m*E*fF{n#l&n4YEQxA(w2ITnKmtn?$yjtQU#ypemOM|>=wVXd9KOK-ID30>5V6d^BYS+vB?NmOIfw2PAsF9NI*+XA2GNl(%u@C@l92$P_gJd-wTdd?=m<kWb!<aptbc5LT_6w;<-?$Rk`Q@oSc)hiv&3~C|#kAe4j^pLfL#2(Qe27_fWg+<gT>8EIRyDj1m+WF=7JL5P33>RP6({D3@&Rl9xn*iU|o#Hiz*$cUEz(yE%_38Ke|m!uZyDi`MY^m}FvrI96F=&27&F&o?r465G}$NOPA?x-^o>5Tx!g?4p+=y6)0XShkd|@ySuH5Y>vRpfO~s0%)OZm$ch>b5t|~+%H{*&l+yhY09&;JGH?eR18AOODY1pQX`MR&eo}hzQ-pqxBO@+c@pUkD9&QxC#K*>VJ>aH&t(@~=TFRT#}zcjjJ17nVisb(!(-ITp}QsX9Q<HQyyjwohc;Udr|mTqaR4B41UC8#w$cbFgv@#yn!9xcu<PI*O$2E$fx+f7#I^LwxU@ec^6!2&pM;|qC4YlFHW>62l?%bz#$6*+N|E`IL4YOQCdj+9gQHFBkuMohi>Tnv^`>BYV4jVDC>g(hDN>_#>ky_n@<0Mp90u$Bhv%mc@D=n2Cah`mIlzT){E9AYfGsO?v)y$s5IKrfkqTW(FkM}*G$*b3Mi`@oeyPKF>p7}#h5f@)5cU{s0L;_7NKK(?Xr2DHKy#x&?2CESE5W7W?2#2qz~GPMB9kF4CIsf8(5(<9u{2_Yc>Dm@9n@8gMWx+Q2k(kWfC{rLDzHP^iAQT^AtRnA0siak!AV-<os)W9t<}ZgG7?yvVN8x-avGdKTUsy@ibFUmA)2ub&2%V}(`lFa8WO$`1QE`}UK=hR#5p9AhZR^mH66iP({;gvevtZMzcWp`m>1M$R}PzD&y6$OOiec=(OtgigM~KajLNesLvBe&MnHoWFQIZ{jK1etPAnkhS)y7wLr}3kiqIdlAuH)D0bfmer#yhl(_q`GxGW5y-RwD8oXi@~=?=Bf$T2roD$ZQc2OBDPD=^Ci0ldvpa?$mMFduQ?oJ=arx&wnsE$9rlOI}8X7O#08z(cE`5H4ub(^IE&TL)@Rj6lvBApD_US9@q;G{tr^K5Ab!XcA~u3&J;+Dq{+Ru-MbjG<(6Kmq43P>^q!7nY=(&8z*`*jO}TJfuOdlu(&MaBBA)r5Sq;r;G1^%2@!F!4_l0VQ!6u1<Rz8Dz8>)o;VV>hrIMU{BRRd!CAdQAz$Z^aLFYplSaXQv4Sf~-j*+Ek1{HPaO3yI*iDvc?dtHeSoqVa=#0){O<1q46LGFen0kE!w5=msiB!xiDVoMOn&$ukE8DzgGqU>y3u#tHHFZMv!{O9*q$Wn=o^kTcSQjaMFValAsY0P!vF#V2+&b#~}1JQZh+MCaMCPITihk`}~icu3pY%JKSzQf??7VOf43*WMWr<2A^cQt*n=}CLhEA3M~M8V=maP*46ePWX0pJ?wJxJ9+jJca!0N!pb?Gv@#WtBf!!IMWA}V2|gpF51f@n1i{2ml$iud0@_&Z^=35;fc1`An;^F=3y`jQX~8&-cN!F1bB&gHQ%CM7kxEG3IT|!i&EDKpqgnTK|SOA-&#qFY);=JDxEN%zpgQg>m;oTapV0&;8&7r2|&wDaP%MG!-#*JP}euKY9DkK0w6!5o5;@EIr<Ty>LUi9#TfHj-Rzo&%zt3<!be|S>3W8Md^RT~@4l*Air6WpFcJ3T=paLo-E4Y_3JjvuB)KB${ymO<tIBuIqqFG#K-`3*ddg^fIMEca5>R!1eXKyFpkL*(&Z5J2O17zDYWjpPSG$`4&)TX`hDU+B61+-YmJBze@0@tvTbQzv-`!~|X7S+}>mQ$~$*#JY2-;69LlpH(rJ#*_?Ez8cP~aA610%kpUk7U4%oim7e6JYNQ>{!rP-K!*7<XMRyDEeD_C^3A3<>B=vP6mEbGa9y40T6F4l^GdBR?;`w4SAx2Ux!%!y<u!4GNSvIf)*0dKABq><p}Mg*B!;kmU{5S+l3<B|QK&sY%a5lf6xQ`vV>%iZp?F*8A+KKNTXq@JN>COvp6$pF?22JLO;7zZTv+*Hr-GFCI$Aw`_Jz=$J8tGu<I}9*7s6{oeuhVNVcoEw07QkWE8kTBTNL*3w#_YJF6e@F`{kf<PDx5gkL?<E3qxc)N5hsK$0M(Q9rbXO#*8=zG|)pO#lEY})`DX)^%s)?EbeitrG7|B6j9walq$>`UJpF3?BJ!yy}!QLJLFTQ_QW<I9XO&dic#b7A&=Yc<osFe+rWgphc^S;u@W|M5SQhE+1SA}eniisHPi<t-``houA37Hd3DmlF-q33D#{rN<Wv!f!Ky%09}lo9M?&0ozd)ERdDr%~EZ~rEpdVAw3IlDHK2;Ps<`t8Rak)r<jG%fCtKCasVo65DXWfsnP)ezkb!Sn%!VSN||IzNfMc=ViUUnzyP)Y6WoyOQ+Y-jLz$Ywic2vi>r+zvWa0;o5YNOV@!bks^VH?+Tsz8H%uEk!aDp-+V;wdfNZ7c@sD9|L!f*L4#VVu8C$#F!k2!Qn_*LT~cVY&GNJAbPMw`sy&}x~t6FX1B(ku?4j|@?5Do7Kl=)8~Uhxh6YiA5xu&Yi@`3ey=OF{N0Ip-5006!XEOF6m#Q3X)({%N`NqQes<_wx(Y`<LR<5m9(cfc24|J9RPLd<`Hac2gEw8`Ag(Mp^O$fGTu<sXvYrhMY;Db>`8_>96EKQN3CLCC?_I24W)`WBjW0&9IZE?jsOJ+d^H0z0Zw299Y+nBP?-9C_C9uQMyc{GB_iXGl)*~=6(Yl%8;`I~MHkYehftA<YW#RSH0Q#v6BR9ddu3F~Wlkcqza!CuKWH%u6H%*-&f%w6VygJU)#c^YW_^4~BuGwch4pb9urz&4NqNT*37UeI&j=BRGv}*>q*I^?mpu!qDrNDnLDdJ*HR^wCgj#hPiNr!|e=Z@~;>^(;9alt%=*t@{kh+UXl;{_p)N!Kyi;zb=opi6(tWLECrykb~LloRAM5Mo;ql}5OBHcB$7E!YDV$MAhjgeW@pK?Yd+|5Yo`lge#vYyOv{q!J9;Q@LXrLVp>d2N<PX3Sq7HDNkCmy{|)#wnq2XPYw=?^mVxYF(wKSY$=t{2_NA;m@sUvOJA={6v*%^U}yT<v+$`DXS<iT^1ts%<iUW8k=JA&YVrluW&i!x=>h(|B4>cv@MZqQ%PlLR(l18(P<2%Fmt0eR@^+LGHUJPlFQ?s6A6)psUj|-81Yy1d!i&)%w%<y<7ua~&Z5jEB#PveBhe!~cLnQNS!!cl&Zyyf&v?>eOMjkVwans0YWYZQPrVamGqW@@nd=tmg&<Gu!>ChCYMrb`>ttBZIk9Qo4A-)<xtOliV6fj$a@rr(>Z^^qauidcp_0Ea9R-EosI!){=`{zlWeHGFBnpNIHCgir>H*UcbDCU|21y3O7|$7H6cG^-kw8YINkJjQ7zqG&aO=`pIEK+5YVan1s8fI`I+>?5PrCHAn*k>agf?N47|GQs=4COiR~x>VL)8_+09`Ks{Yvlw`tv#SAVG?Gf8c5tH3Sl3Wz68vK*S1CH%yF|#aZ*~S|r_bMx+p%Kww31iv-K*f+q7ca&*!+gukfNT*7WF3*Y>?RW8eTs8N(P(f*4?bIfPP*TN-yEoF3^K;{hTdy4p}R{<g{K3i~I0+YJLfqydRmenR6Lh7QQ{`q!o&}&%;@K8TFN3{qm3=0u;JVmuuj^W781*omN&XzRkd1Lz%$fN^ed^NgxOG(q$5y8EG5a;tU69<^J!qw#y826S2DS4=<P+$L`{j`O_z|6BNVhu^GSpes5*?3_7OgTear7?snOIMnYW`>x)Md;|-ZZFxv2*1a_h$I%(Rvl|Y*uoQbllQd%QKPq1K0Wb2Y{s0MC~Vb}w6Hn~sFsu9_k1&XfBv<=1S40foM6cmDl7RD_Pf<EOg2)fGKO0KAv=-^&=zRjvxcOsE^HK)TZ776LZ+2viA+|hO6nvETja`eIg&kKE0%#(a)@&cJoCJtJ;O(%EMIb~7GzvT3<_R&#Q8h3?PH4Z9GYn{2f8_zU9w&=BruW<wr?swMmCFvMy|o>RE}8@#Y%7Nwr?V*>m@d(s`xaR;pyQhL^GVtl`@5@!3tV+(Nc+JPK^ZTLWZ{y2<JoePn!7zTHR&H=3-TvP%xLu8MYRj3cOu@jzHuB;n*xIl!~qKCl!#HCR*e^Q<w#7w6NW%4t9P#v&R6-Zl0(TLqYnIa^CX@3Xd;mW--kF&Rn+B#Z0%>T904$ywuEA;+^$7RSAejMPVRq$qM)RnIl$RMtF>!n`jIF->ID5j2|yD2ADVPA5f;~uh=!%)o(G$5PS?R!^V-L|6Hhzly&~p%HO*K-ud1Muo)K`npl9Mj)`B-b2T%|nVa+LX_W_zGXS$8!os-G2bQZmK^@+vXGX#0Oz!|a28isQGr)n`86#$QRpFrak#nvL;q3gMgMtkJZarUfx$|I|qvekdmV}ELpZC;cvv9~q9Aug#-P2?mY-fPP%}Wo(+_=7D!OW62BX9Kbx@7A#PN;#SQJIs+J7Wl9rWPhBL6l7Eskj^(HH*!Si(m1bTKpATEYOoYh7D(}(|r^?G{)?1-w)ns|JI{)Nq%Ca6PDH*rt6$x8YvPZ2tJH$8U2YcC-k(6X3jY!i09(wx-2vZRKCo<6BsyeQX9(>CH^&xtT-?%Lu8JU5=!|dBl=CbdJuZ?U0Mah?HSRhb2<9BvGC@(bq6eC59XXWQM6&B!nz!S!uq|Lez<QX4-qWRf+jDWq0)qM^u@1T6BH(oE2_8{c}v0hDWphBFA}+Eq`Q-h56(FCSi*&z{Z)0%gK$+W;@f@<MhKt?w-YXxVue-%ea~t00<*`&>i+o>+Z6Ive3S~}Puu(B5|4OsV);K8rNxwwdDz{Rinm%Py9~)rp;?jC3VO#Ku=q0Fx{a|b-K0vz9j>z1q2~#{Y>FtRM}-8;uX?k%>$Uup?DZBpc3$q9Md9A8m&r!a_SpDoK&^~DC#~Ci=%AGeET<Cq2)yM$naguXl(~$hHB{-m%A&_mX@$QZAG8n+tMSHSbGqcwopGc~5@sm2*4*Z!Ap*eH8WWzR8!frW493M)`6z4Y3(nwBLp58GVEXSzJBR%6hiPvl3$+AR!v|HGC`QLrECM=yGbFvXFfPhLmsllW(nYEtTnVH()99`t=H{iEo3AEQatV8XU=p(26@Knj{=5vgC!_+VT<{bV=eQvE?UuzVIgf&vg^_CzXnCQXU^u0>hD*N{E{ElH8E%jVmOAzfEZ<x2gyA>lVcKWLms;IP?X_sh9TOT*$+!sK!mju35#NwD&up9LI3$qFNoX^ss)!cim3Aug$^TT2NBJP~a-PKHFA5J`wW;;N_CbFJr?X25LRkDu3u6>r^8A6}<vf{tl^aQ;B$l+wJZ2zDnN3Pc3#0VU>~z$3M2yP>FH%vTIp%G@=}PwQ_Fi(tSBLcApf|`TxKOV^tZiZzk(SRV%A+{VIYJ}4DJ`+pWwk5d$EsL?j#b~C&HBx~!&(+d6jkXHFs4Ii)^Q>e1vbg=V$>E~L=Zz%K2JO&(BkBrd_k@ghO-<3{sj@KZFUC>m#p(v2;t|sR=z~aSqNS7Veu(loa$Q6;(|B{Mp+=52EgH`+d3X<#bk8o9A_yMMte1X_x;|6;;|<n-~s}GcRL7*oB<Y5?Yt9G=wIFda8_7T!9VdcJFFAvRDcW=*hR9s91>aYe|LnSZ4wPYxbzDE1M*`i`1>JMT;U0kK<{E#s(L6@9x)-v!)PtSWy>9MVpuv`Ltv{W((5voZAxX3TGd^iK7_FPcFdtxq3#_*3dUcl%@`E15v-MrgXsX3J~mr3+HMNC3|dFgYCFthjdg9VZg9uz6pHG-2=ffJ9$7jJM6!BcMQ?`=NlA33xZ?ll9hZ4I40lUf=z3C1MbosVB?o9B5gYAgJwz^XCVXZ4nbHG#B93LRnN_|FB<3IeB%nXUf&~1A9Y>7m3+zu@79WU{K$LOde-5%gt*$iIR85(W6yDGV_Me8K9e6ZclgjC^*|@7%|K{ue&IMw*KZmmKoWqZn#ih*F9qr2Xgfc71Q0Fmh864~!FoD0`PyS`Ua+h}uDao&*Hs@Z)sdBr<jDZQT?+5G4pA3mpL)G{R5Nqb>-yX1%y=8UAE1w)uLCq5kFhLOJt4-ens)*lZ*Jy=(L+E@Y_VNK_PxxN(+Wf?c;y!COKl}(l5yWi&#L}O07qyR-7}_>tVEFqI@gr&hb47X_sPDQ8UAUlCf!zJ1Wx~s*wX~}Gdmgbqr)cwju}NJxF~G0Nm$2kdrRZjuiY6wB|Njtb#z7~oD1sg;n-QK7C=kL%*7g*h4`=_X+B0dwy{UK__ov8W4+5POYliLp8GBT~G?*yvyHa+R<r&M3qU_IfJe+l=n56VM08(lIXtJVw_^#@fLrojaQ9;|bY5Dd(0ysNHzeWqB^0EaC735dN08}Bh2=oc{I}1-r5scrF^{agZZ*tF!WCUOW#;h6+4+Fjr$gDpk<TIccMEFLS(Thq_mt3p?jm<K&q&SAwZFc38x{CS;Gt~SIbpDpgbm7PRk2L8GueqQUkgOT582<~m2{aObYz3<bx&+fy?q8&itLcjX{@cVuw@-M^`G7@qI1<6&B%qLQE&DVA$T`?ZvdPH#Dd0Mif?|maUD;@%a_n)_B4HT(yc9vqCe376D5ffdrV60yl7+mGPHvtN0NPF(0ee{S*Rk0Oou2@Q=-x(s08E7c*>eJ#ii~BJ)G4EA+JD>m8KTcFL$m;}|3`9LFt;&Tc&F8G!2!k-r^F~HuRzu`7Wd9KEf<64YJ#lWNS6+2f$RkZhqAJR;-5ZZW|x?TkGE=#I3SJxsoQ0Do~R+97l{Rur=c+f_}Pw%{r~PE$kI_O7*&x(>x2Yk$ogN*j6w7%z93Q=#)13qpnv=Qjbz2tBAzZuO8C?iM=ufw@LVOLs_~W{Lx#O9;k(C>PxBBc{$Hmx;nh_Z;dF}W&ntCQ=+fOkB#jKDl+LqcNqI1TXXa`g`ij=Poh@+%rF1u!VW+4~nXQU}tqnV+*K9hec)Xfiuf-2?xIhnbT~bW<bK&LETWh}IVJRG+0NR{P5*Tp1acXcIsw!fAb|nL(lqsc@xNrslz#<a?69E?il+P%Z*Tmykxgrt4nUTfWqWzDF;uhg3<uSCp=&`~BEE5i~RdLKke9utK?sKU%l92z9u*}@gh{9AVt73!_Z3vO4f~u%Q?oq|FkxY4<shB9)yyi({LJ_mE)X>O^Sa~9Cr1SKQmvKw@E|HI$5&jfXTdK3+R}LxBWzb3dYJ{K6WR6kejXa2Ga)f#rnQ&Q;%uM56Kc2F3iqcY1BeEeCA9Ko>#C9BpG%Wt+L)5ux*Q!H$$mnksRU0?Nogs<T44^u(T$ap`&I`|XHY|N8>Yh`%JJC#kmdu!$#$+DlrM;?nAz^#?Alc3mQ^?OnhgAyYXJ5R#+N9#C&eX7VO{QYHHpx1!>P)1l)k6}N#+0j85|d)hdn_`Hnvn(P;lw6p<|o9RynR57=r=^lnpt^#g&QFBI?+5yD1M9Y2~%;2;&~2vxhW6ycvn&5zgRV^tww4hE1444o8_h}ie2zK(RAu19AAiJr19W~G7XZo7jKy>Zq$^_p>m@`F$@`fRridQnwWOT+Uxtzw<SaqQ6qPAae^^pS<qg8)vwq|kAz7fbJ9q)>Fu`Jj>VAX!Kd*#(=m&wXO26OO!}8U3!*JWvED%?wuZ&WOJY83^u9?OF?uRFV^viemn<@OG_$|G$iq5u$g=3P{V$md41G5C_~N&i&x}P5we}GCLDZLR;e^%TL`cdg{UwtZJ)3!?9M9*$@=Ifn9uyR!SY>#rkxGU~*mLkyNKK)sn4pA*f`ndRs!WHlwz#GSEiosOiSg#5Y>X+%fAXebzfp{&mr}?h-u4>wtHiD>nw2DqXu!vplsn`l9oon#>gt2Tp_h<!(_}YM4x3AjC8FP`@Wxf|q;k5K5Q8l#-sCQ7ObXH2O^w@;OtHl&ufR=ZsYL(l5<jVs2*Z!BYC4-Lh+VDdKXt5Q9_5KitG}1Z$ALpSqcKH^p(#~*Px42HqeJ8*RKVp(^oFH0Bd*jk@wr-(i|`_+7xl#8|A|R-Z$vbJW>TK+(%ISqQ>%)6{-~mD!%Jsm;;{#fo+7S>Mno&OhD>>~u1wal4j7}<*zB^;7kUM0Q%#U?Q!%p30t_BJ7~%k7hgd9dX+bJTIG_Oo1Op5bNI-Dlf`SVJI)DKhkivigbFcvb1Z2n%fEG4H_)v~ww7^dxIee&%xVC*nRxdM%#xWVf{+6LqS8_fl<K*$&EqW)yL{!C>l~d>RVvI=Xm&KB4Gom3`LoKuRle-B0HJlDT6<!npm$*E2;V@K{4^5+7s?nGQI;kp==dCzCA|*vw4xNz6CWdAb>3-T-MO6#XO|khDJ>}VomH8d34Dg8SQLU63OUA6}|4A5@#i&5Xp@?X76_D~mCaW1Rwcn>s3Hc+HRDHAvnIg=RgBA|u5@pPUHxvCf*wy5~8M));mD-~%P-kgwzx7G=#5m1dLs(-fMG@;3Hc(`M*et7crD8^uF5;qA$;|3g{9=h(4r5Hzq87tMQreU!hz6*HE6^=p0+VJ5Fi0Q@0#X(yqE?XuR6`Asii$;}h!_qFqVpULK?Q&z27mwvKoJlSFl+!-9r#y0{634&TwA=bwsQIuKQN0y&=2hO@%{`AkQd++H<ESBIxUfkW9qLBO;0ags7REPtwa!=e^9&o^90bl-~&>*K9S;XNG|J#kAI1az1`(Jkv4Rg>hgx@{2wSA_5ToIiYzj<g=`oF-#B%Ig9F%Q1yitW@-6%vuz7|8Em#lqY;ns0L@B@653T}63YM-Tt|o*z&G}PR1y^%tG_9~uNL8k*DvBEOz$o*Bx;x8acyveeV$vI6)GV_?5i~=K2+?X4?&so#O7Ni3cNdpTQqV;}7p?)3G%E&R(^-x~BOWfMY2#w+t!)6-L0#Jww7>&zm9VQeZ*QDkGW9Ua!1Ks;g@~&j%Lg;EkwDC5vj9*$=!_jIljaOD-yH2=c*(OISp5k%kn`Yhoqgx5t0JX})j-^Sf3yJNm)>^k16o}8M4~BB8-LE?;J1MT2^jJOHb<=wa4|&T%5OGD<~ucn<DV;?$5W3DiS3BkU1@}!S3zdk>*{e_&IN4bnjB-8XJ0Z^alD_R5AFyCiR?dAx;7Qxu#E8;N^Ai@4&Fe1T5c~ieXVAU^=sUj$G|-BiORaAtQ5^~$PJS$X&*RzVRlvis3&II4r>LM#Ve~tgH3SkN(3hQf0?u5tAa_M$7eE|+O&uE6)`b?fTO4|ww{^Tmj@C~cA2#aJuy>Itydb9^>Jf|aD&G~{K4cPIK8Po_Ik{t&iP91ebxqoCJdjGpz0xpJ|QPiTo+o6{cema78A7PLgp9#C^3%#KQbrD%Sn9rwVN7TAgu=m%p@Y~#dSL#SdbSoI_2@N=Z_VzUw|0^w06!(HtZ6EyAl<WgW9gL(!NW961zyw{+f@Y3FC1&?8(#tX69`?TaHz!|KcyQ$=?Gs0TDSqARY+&qL+%Gbh=j2_t!;i&Ks`<f5Eqz3+}y3={)#E{n!$Kw$l>O3(>Tq+m1IROErfo^qNR2o;#ZYj01_3^^{$&m|!{Ttj=cacw=$zMzi;^SVZMb#Bb&GuU8WHZB?6J9fRa2nXK~_qRex!$|Yvys~lquaJoc$6eR^lN@}y&iz(kc|6EN{zdQ{5ocK;&QG@_6cs<^SluaFCEia6HbBS|XsT{#L2D6eV$>yILUb=Jcz<fdZ2F}aTOXkP3fFr8iZf(3f13zeNJ%FIqK&y&CZvu%h_nj`qPkueo_Q61a{kxt+8m%1{h;@J7{lAMmqiHrcWI-kKd7ZzH(HbtM@MDR|dXV_a=f(aiWIUj<>dQ0uO|2B*i&}|)s|AZRaQT2%ao)Dg2hQGSw}gHV+j8gpS^y(`*Oy75Sg&j!fue?r7I2;sJ+HB*1ERh7(ZG;$_y#0HyRU{_VAF!cz-frmOxBqAp5p`)&`JD|@M(FT#_8A@h{mmVG-`1uWeELQmh;N7;#rVxj{8y!NAtxb;R<K?9t~1;dr5mknPD9`SR(H&>@r`w)@T}6A9f8trV}xE^?Nk~k*(Ju0dNB|ZUfmyA&44pKpkVo*t%-^S=0)EL%(=WZx>D4)lDc76lSdrq9kt&2Ew2CcjHQLsZ9MB3LwX*ojyhVDnG=dySpU)8w~vSr}ZZ>3;dU`;L57}9PWB6SexhA2L8!J`?){?yU62-&>Mb{NRXrK_*WR@zD=J&MwKJjDH6ZHmYW9b;ltM*b5#G6F=*lM5JM3Ar;O6pt<9%bY#YUZ9yG5eGarIRo-^EhEg$iOKy*(*F>l-J)F+J21|Y95Ni!pQ)B{Ndy{(RX_QEUbkpjjKjjkuBO{A>~o^Ga#-eU|~i5c%I$dcAL#YvunX7_0+BxB}|=&cz9T$pd7z2-~84S#nx0U_XAZ-rdwJu1VQNNiS8zsq^&6ZOIGuUhW{JP4tU$DdZDGVMLu`Y@#qybuMIek2~Hp+tZ|yIi2xfxwbE@JwEe6FkoXP-h4>{4ylkV~zhqVKM|XDg47hL5brS)3&=#h(0rnfm4%UWUn&lZy2eW`=_V{(CxspS0Z~wEy&s7766Lv-5c;gUcX%aZFK_XPC$f}xC0YzeKo*V|8(;w)fJ3vUfFW_tv5!se36M)lo^ndJvpNb|CLSJc}NSP?@5dyh?g^CjJLo#;MM_0lT+?x$He_`$+K7vi`IZiG?v2`6ziyV({*Q_suzI<YWJyy$ki^BN3oOO&(QLEprnvyB^{6>Tmg7>V&x*9*eI59;)FC~v4#>6TxA!msQp`!tW8N*f+Xr7dQKQxve~kpH7tWfA|cH+nN2_qR4X|X3eZc#AcQ0~la>Z~()Sz9rD125`CZ|ltag*&;3U(UpZSkvz+@Bew7riQFbJFeps#r^$ip%`yiD7zOC+2$vH7gKsfgE&`;7xi4Eo%ey%fh1{;Z?R895Z(vmeV&F)7G?ogzY*o1pv*^8_hcE`k>SLnm7mL6&AnUU~i)CXq|`u@PN>h`_?Z3Nwj@?!%J-ga-krNmh6+)g3Kr9?bb+hjqRMh>f*=tw`d8qCOT<b_|}8?Xf85YE5-a)lkElB2Y}^mK~zh(+UlD6QEay|M!RAYy4$k30*7_xif*~EF4!DhaX<E(6jMO*A7|QD#Z&aO|03xIFqZKkoy1iWzDwE4&T2eR5H*t8(&J(O;s)0N4zo5E#UQ*#MK>#V_N8NTU{e!tYwpUeK<?T(*0dth)}SSlF9N~Qj5o97-`9J@SL1>t+i&<rYe`l13ST__~d0}+ZqgoBS67j1vqnBVYw3;wiyMk4z*DX(ClWa0Os*%1W*1n2h*pNniNv!Ub+*D_OUNIzGE+njIaha*v*UZ*#w}P=dbK+b)kQ$RI?J48U(}b0vFREIyA5ftjf1Mjy8riH1}?*YstSl%N*Jw)L(xC(?S~vfDsL+o__)T?AI$Ne*!HY>YKjw2RODIq$*{_KQ$m2&GOegx_IDo!bI>YK2|QIJnnC0b`g0yozm`|M}6>2jLBvT#n@iHXn0pm*+E%n-Vz{T$64?lP4bnJWgQS3V?Q3oGKFP;o62?RJK@G3L6jxc12W8<=(Jx(QthVh_bmXmSJQjdh99|bj=Hw6+m;Kh+buH+YPKMEGHZOMH_OcVUT>ijNZ2)AGsc5Jrp(mh+mZ^+x}ldfe>ov*&dvPUd{S2V#pdS)qP8Q+_YSwMl_-)#+`-G*ID>7r^>@hV>SXFra$M(SjTXP_aZyw<CzS3UfZf-a7)#vU`-7aPr$ukm84OMoo|u+<r^Df+=*aScVh>a@G%47{j*BhQE(nX(pzjW#I>;)|9tm>#@9ArnJozYlEY{_WghB?9CSj?X9S$=js#dZx>R&H<GuU@xi1Gf_i8IW4?!d(YERQ0i2NGS&CX=1zyd$hRzy#vRqLRxCWUTDslEqS1`=J9vs|yJwQfPE=4Zr{Loqro^jjjz(-Ip!912M=v)Mx}Rm5Irlhs}#Ob5-bOFY@e6h02!;Sv%H=ZMc1lzEu~nT#+n8W~?Y$t&F7{d)p$Ul{LqgF_|a?E>2ZiV;AG7fz^Ltyka`<p_iVeD+1tzuTE60!*nZv#F9|fU@YGtt%fA~Hov>BBrGKoGt=+1Uo;zsx1QZK^$F5Gi_neMwtK_VW<>%us0pXLL4ugayfp6-e7`=A;3>g>M?cqAj-2iR5LrKU-+Ju7e2Rm9#OAifJEbxu0J$D+o<n7TP69&qV}KS?uQxZ0KQ!J#zS8H(<z5G7vX^Q9X-Hj=o;%1-JV5@3x7yw71pM|mfROTk078I$f%aFYO&#GRU?%B4k~6u^?Ujp}0XWZo@dzIN+wrx(e)!A<;0-OQp}l<K!4$?4NLiIKINd1~Tx3Xp+v`Cu&w~)rG?b8tJU7n`F-HBjdqa9Tp4qg`>Vj)0Bt6Cj??ou1<;zD4UR`F`^!&OVohfqMBZzqY$+0%*;C}1im>`;c1NC{^R9LjM-A%iIH_vo}bTY?kolqZ!8V$aT>_?v9?^!6lz6tD^f6~3}Vtrp4S*T>sk$jk!e@$i0|8M~X5%yw8;J?j&aYm%T#XT_4#<rAY1x-+^52vKUGPBgoTZZW!>>tH@eQ0+UW~s+72Vg!qvBm+La(2@9&7{ix1bCjenEaxRe_!q~bOYj-S)bTFVO9Hrz<yE)SN>tN$yh4Up!d}W!Sm^b2YL+NdL#D{-A$io!UXovN9_J9h>(_;^b~^p*50-vtl^lG@Oxn|iSRc}P5bYObvEmz#C~c-8CKxu0^M<qpast#Lrx~uGzNj%xBBLMpSg{S2RSd5O0QmHg^o#p1hw|{We<GEu-ii*y7IvQN4X1^5B`VBc=ItX;!~TP`inF3Pa6NT%~1T}UHY)gHM*xB4<p;rCl{c(bMcE>KN~A%>0*B@!%>#P-y}-;$rX}+gz#OYbQ;J)(XpjLaf>s&s{whS^B-TK5dyN-?)OUAxA+x~kqrqfI8uFj$dl>nL4hJ${n2Ir;9<<&Ssp)SY5I;3Hs{X6-ePL{z=!w!A3s>rn^q)z^5!sS`(AfC{eaQ%&2b4`_%5~(${jB<du8`_`#+BRT<3EfpQdG{9^TlFKctP^?U&6sUb#Sg1kWwvCee2Dwc);V;4h$cEV8*Hntuq|W^z#RrdOS|^R89F$g(T<%Yg(+Dk7Am_38gXsJr98$bjHMy055qGDzBf2Nv)&3&XRg0dT=CqPrmsDk}+6x|DQqC`#sb(c-*}CR>*+4_8>LI8(r9-zs$n6amJ9o@kr}zVM9NTY-#T^M^Q(D<@>vF#c-dc$}c$p>gBCE($?LB;e6HJ~qs|F|Q&S&W8kWZKpDwf0xWxj_kMT|A+h|tc8MsBNVvLvlM`ChRW?B^Vv_2cfurPB%xQbA+GD?y6P{o{KK+1D2U9PDo#7cY@!QgOd>x61EfH4vHrz5oW`yj;psO>^vF<-SkdZuO1ltdRN)f)Z-=Fr2FO{>e;Y(>bpyACg`x~F-TQ!z%ypP%IY6LpY0M9#O|C4SyRkv4$O~0+{Y)Ix$q7&%SI>|8XEfDD4CNW83wY-1iRuNB&lZcpY{**|BzXf$H_bLS0BMZcJl&=LBYo)K_;%w0n+=R-LxlCpUcQxI;1lw$1)d(D+}*uX%E;K1gw!=?{Qtl7|4N?&EdwzFn?Zd{>_M&!olcEdr$cpWhoitCTzEG1U*#~<#;W$=vWaS~WN28$xmvYe0Sw&5R7KK9$1W74i+Zt|RzX1#T8w7Fs4TTIsf)1-UPz59QibbEf>jX?!$nd@q@$8B*{u}?1Gofr8&D>#!XXLZ@Xx(Up$)wkt;D|S2@{Bkow!)U0tQU5wWI_hginzIk8Wy|e^IFA{Qj03a(P`#Lqh6R8L)^+^hP3rfkZ^7+qLE}*RG;?y9lZy3au4Ics|<ROs9J@OOn+uMUe<hv`OG@S!)WMj`^d`Zzo5V@=dp{UYAPQ?QUEVGNR`S4+v9y5Ls$igbcb*y)kd3s)%(SQNl#3lse3XTBnfjn!kgSJt!gT`1mNp!~mg3y&g+nBSf(|98PRszWBN>>9L>Nenr>SRV0E=azgaNA=PrRGEBG-VLvil<K6GFAmSGLz}AkA>vBys5V)T8%;zqp^SpfCwBys4&KzNm&?B9aA=3i{Xjq8|_MRJHbNA#2xdB@^d730XPIt4VSEGN)8yB`Dy_4UO9|5!38K42*$9gl$>H99R?p~fEhXf1~j$^<CClc8TO#&3lI29CDHC-_3QY@>WSO}a*;(qVRg0^5QDym9RD_rBfJVBsB0D-9?ut0+VF9TsLsHXNnpI%7#Fld5-K~O!GkB>^HV@(rvIf|uaOemF>nNTbQk)>jRJexuB`PfYDRLd2|0){^{i(souuo6dyIiNfaCI^wn<MC7nbrn1m`|84z=fZhFA6J<mK)`@aeE@{{U_dYx#wZ}n1oYVn2=w`YV5GXKr~pw=e3sP>Xg8nTfM60P?88z`AP=*dLLgA3F>9}ST@wLU1yxi~P}BuW<-r!VZkFqc*k<fr_On)HC9r9)0}9uHi-bbNxyrb#Xh9-kn%Ikr3p!=2l}nve$;2eVyiY{}z63@AxAr88L|H(Ai2}8HChNIGj74nXbZP{EL<Ea8AYhVqVz3kwjD@9MZ`VIu^#=YRQ!4$nWJ>JkNa37NCiFdqlwX8%#s_1J??E~pMmeF(`Q&?V_H*yY6AE<x=E*H(fAgea!2!DwO)Q5*wA496n-moVLyL|VDw>8us!<1m^q`_js1XoAaBT|QrEWwRMkWXjh@A*wET)Xm<9*W=hL}(wMLH#vJ(<2IAJ>Ng7D%7~Vu6T>3143?q%HsvF%hy%Yf7)M_gA(un=t`R!O*b)7b#a$F%=qL1@dbLxuru_d2Bbm0v)RPbttKTiRPxmxguou&tJc1*k?EMoL5B|6Gi^#{QT^^OakG|6=t`4cI~doh^E1#BiE9p1mor?C3S!JF_VdrKD#qFef%&kd~VF|lQH%-Y^TfbwSV-;n9|7-QjT!Ce1@{U<8%0;yMz^u^P7S|2=Vdd<Vhv<W@pJU^7it>)A!mjyLDBDYH>DDWFY2$CcWbKH|dL7vZ+?o{Yu)Y(qV9E{|MPxsM?T*3VX{U#w|1Ltg*7l#FPwUM|O{qy2C?*a}n>3KKsSk&?S9u$RN9;Gd4$dpFi0r{eLk&W>Y$a@AUzsK0RV&>Cmyejgx0XpDX1D&R+%ZMfSZvbgof4p3Qv1Ip;$9XjD-@u_M*A9c%b{#t2`3%L!ovw?GAq&&wfnez|oscG7q^&8TW+7sya^M%U={xUl~RNSpuZ^Z1M>bbd<xvJKE~7_gwje`B`SjX0?@YyY><v8<l!hZvyc=kNNvz7GcI-C^ZtP&!z}pKW3=?mp=&_)H&Ez)*}rx6IruPG{b1LRU>usH1LZGcrCp-U4VlwpJEloXzCZ<Ps*8vzwa0H1u8TY80xKaon>|jW(?PXk077n27vX@_x#faeq{X`C|vWF;j!|Y(_X+QrV85MsAigI56&}KcDn>_DS1f8I^KE*FizIXn63428la-PlpBs@XbgeLy43;$)y1*WT<AZZnNyWoypkWREDyAI$b`*8Gpv58T6l}OONdBlBRRYjExN&%GS^kuCql2O8D3(b2IwdRr?s#3u37jvtM+Z`YyQv0mQ=tM|P%?&X>4*YzU^$506$fK9<i)j72=G1ofX|ksY^o%i$y0F+%t7(AesMfw3B!VA_biooZw;x$Ga^f?QhuM>>8LPYnc`ym3VoX=5XlP<OLmRrfkc*gNKgEW0cS2o@Xz>@>lkawZr^78d!uBMp(Is%VbNvJuBNbq(Yq+_bO}NZfr~cosFngksd==Fz1_(mhPay&Xlovz^a(5=MT=(kbOuO$-r<s7@CU1nw3BQ@@-JvTJuS&Rz&9d@1L5Sadc_I{2K&-*@e<*}G=nh?Ye*rln|HI)Fgn7$72`mj@dmFb~_n|Dvz=WM+^TQm;rvBzmC@iP%mK4g%=)hus{%+?cf(>UWx*4fn8EQ2~RgpN*9uogR6zbSl%vikqEyYO{GO$d%+YWS4PDe4za|H`QWOO)@*BJ`_lk&eW%|`~!agqz|x9WAC}hG!9vJ@m=dAxh@h@L}IELS7;O1+$QcK;i5*NO_fL>;oxAw$9mvQc=J*+oSQhe)5bF4`m3mmYTqlWD%P3-bX^qXzb?jHh1BUTx~t72tw(x1jKx?{?es(ya~|i3xUm@-sAFK@$y2B)OFT=&*EM2acis0EAi~;wS8~}vn6g%mS~=LCZASC6(|C%4McEiNO;qi4Oi*m8_O5HJm^D$9Zk5%ov6z}hs+x~osYX)Gh*+D;JSt6xLH6oFqu9Ut+1RMpOIhKjCVjn7m8%sRyNKMybb)Drv4G-Oz?`b6oh%Fb@6EFxH@5vKzD;#CQ4l&$?@i$*Z2%gk;mUD9<%smY#;hUP-H>(8yqYc-4TqK;`@O%Tt2o-FHA_deFqVTu)7j9lV5*I-El^06X_iTB6Rf+%Y6Pe0@2BtW{Z-r?yZJF^8hgUm{!y1P?ws!LPd@LS&r`}tf3BR;`EyHe$vQS%N}V!Bgv`NMMx#H!G&sdyJCyCf%?uGEr3_Av%-zlCs%7^`c}@tU{B9Z<#@E#2Y=<x7?AY;Pq!Loc>;bLETn3{{<lFxVJ<9(n=ae0tDU|+twom67A%m|c+bnF@@}ndr{U;?eu6V9Bqoo2LPLA@a>^SA~C&P5o=##=I9sWuBubCgl*DSsX`JYB0%_8Htb4%)!Tcy$HD3;uiRi*|Tls?gDDBPBk`R#4l@*zU`FVgnN4&R?g_#)^mdKHAq`5u-0T)Qk4i}i#ZsZSZ5I#2pd|2?*pQnJTLA3KcGsZ&YYyJ?1U$jp=BV;||uXZjO%w|DH`?`RhESyLV!9zRY=oyI6%e=}_O3Ye++KPvib=4XYtaerGfoYg_39+M5(2V*p$k$|gZsS?|LAgP<GYEfgjZ=qG%@hxL)tN5bqS+zMS)?zR)HaZ)ai>k3zG&Km9VH;{UR8tr$#ZqP!ADzT<Hzg<4s>i#nQC00&FjQ-*YRlDPu2(gKsdi;HQ4?h;5$7hE>RFdri7{$=Jl(=$u&Pv9t4bEbC>qM6UQ|7d@-!|}GZbbPW_EQ`s}S!-A}I>3<~_+%B?>R|gqVS2Z8B<x=JI%<Vp*#`Yq?U1HVW7bP~pn6Dp&SZwz9R)l0wWD%Q9=WzR8<ZmY#x;^lAi$F=eP{ahWJHg`&uYHX^xH5=>U@TtXYFAsCfXE$S426-B79A!N!EGV7ljC|;jc-PFlk4FSNeSdHMUS}79;L8E~!UG+Hjv&LW4v7cf00(Ly5bM8V?a&$b_pXAx`!LG5Vl%9?LVMzh7rojl{Fffs(av(6G=t(bPG(s7g(4&0+yv@@+PC6a-^y)6gLi{3scii0&j+>Lg7ac*jJM@2^a3Erl$VSp=G*P1XzxQbL7+C~9A%uHFJ9JYQdD<_3eq>ulN+ofhM8FY&ED@P=Mvpk~=h%Y{F6oO)#D>Su*gzjvVr4GUT9`Gd%q?IVj}HxN0>oihChCOest#~$FdrD728;`)atW~6gl2T0aY_kfC~<%ie}0DtCzSpVP%`X?GkQZqgJdE6A)PZm%!f%GBIg#d%O={3P2d(;)nb-Pg9IcNs)X#cu~e2~VKA5m34C-urb<(>Y~MZ>ks`YnYq0>UEG$%(SvBGXJRo2$7GXeQ+;-VU&LV+fsu#~&6iMwMIgLZL#@?wriJ>rLVE+xHr0nh*qwzs3X1fLE{m}k%QjX2gH=7%L5Q}03&{y$Mx|D-kWj!%aCJjiDMHFHaUm<L2Zj?Gziwd;P!dgp9t+HyGXr)*cr2;`xS0L&&Q58L3ps*N=V7YwuOchU9U^ohBevGzjAkktgP5r~KJXbq4DRlENIcaz(-wlM4z7_@3?NhBYWc>?bE?smGcCAoFa0a3Lo%;M!XHg$1OJj09CEa;^l&P_aam8kahw@A@g4D`GW4cT(SOI6%T&x9a-uIwl6z;)(bUrHAR6nlD(lj0K_*Z++`zcRHJq531Uu40wrmAXzT5Au4K^35gKNO$HYM*@{$C+4ISOlkQsFao}#+m^D0002vKmZ&b6bU2(c|e|KQNGv*L?Q}O%8i87KrJ3oVI3nGX%JC>fB+DP2nLe`03hg}1n~KPL6e$VzZs-5xRE&4cX6`N{=q29$>%F;W}+slb-~?y!q>_8-|=Pi?xf<0r~*TnpHXREG}$0!f<uuG(})tNjXSnfK@_Et_$U`wWE;*!TLCgTsUROiY>z#Wfkrr4J<sp}V6PSYZ%`mc`S3MamGLoNtZ$xb2q)U1FJ-pg7?GaySr_61MUp4i{(%d$kb(c|jGsi@-g7+>$HbZl*AB4F<5UF)0tremtEb|ncH}5AXRVHGn-!GaRuWTr{A#fT>P*+nwprScmmQkp+)(1OkGDtBB;b8?&R(fH(B8redD~Q`j)Z4Ge)j#mB~B|uVLJmL4`H&B&UFS=(;?eG5H_{JFPWGOoi7>XtOUJed}v-1^xxwpMLH5;e-$M~@mt0-eV>gLmT?FHGI!I*x0c)BZKi&TG*aZHxMyhgJB(v;l%wxeIZC7n&j8$%ziDQyl-4YME_24`22jub%ERh<%nIfHmisOkK7cLQ%W8hC@b-1v#1KIN5^O4A-W2wZ?lq!|y8Xa$Pl^A|ppaBfQY`LN4?>7N1>o|LjLN<FPJK%YXXT>iq(%_=${q)(9TyQ{Ghs^0ETJq|P|MeVpQE%T1PYlUTSop|?rxD0P;eOIuI$%1d_Qd&-JA~{ckC+5YZT0CSnbLXZoq~C{tZ8;)_(Fkjl4EG(-$~;e?L&&BB^u|SQ5za3+v8EI+(ENKyP0_Gxn~$N2WfaEMh<xoNFf<JK~*>c?{>U3bEH`=8Lph?5@P-SbtfD^wC0Uae{S6>@iJOwP6P=D}q}^HiK!fI0hHJ>!UufRl>!jN^1lKanNwUK}Vk=RUdLzhBY&x?8ISK4rK=@B6VQ_G$Y4;9^?p#V>!FRY36`gCB3L3&juCZvG1^i{8>jaYwRIHoEz8JqN_ER0|x@+03sX+nFAK=xe9%Yp$Y_d7>^=8z65Y}rw+TZ^4*D*-)PjGtV4mn9Jx~Wk66T}I{gxAnQ168`HJU!-JMAHN?3-HFCgrjN<C$ONB=`8O*pyL_aq3wa9pjmWK|DL3rkC*YwEtg*iAMALMB9nc5%hgr7C-TvO+`1{Vb~O8{Bk4<?|;uy){<#45A^;MjKG{*Aaa^IVSks^{~X54r9NFA|U?n%5W4IcX(3QNt;6ZuLHp>Z*h?E=OV2O1o=1ym9lfRAbM=SBwr1H`C1IrHih}P9+LUo92_#gF0)wZlOd#p9OMSc=qPYSiHizii|>QV8r^_vHO!0UnJbN*>{H*ehDz68Etb8u1WJKi!@S@2b4LO!x}t&XS;z@QxDRcwX`|)eJt#wMn*K9dwbf{!bR}c)eh137Fu@KLj$|Q-c>(4XeIQJ*F)Hpz(>)gC5>sWMN+g#uJb&bwANAvd_hMTa{8jx|TfEq`iMQ%;bjEdPdrk#bt>fc<Z9H(v0c~^H2HSOHFz`C~S{ym-MS*)alC^IEXvYMkIebPkcf^6LRgsm+BFF)8lK~^a+)NelWJ&fP(N*vo=lGU_^FY5lPL`)mD~-mPTm>+=3U$s&5ook8GI*Xy=|If~=~#x9XA^AHmn(77td?{Tr9~m{j0MA_Cm9)kev-sfFOo*r^4le1LWbN66Jg{+%AZ{n=i$w<{56t-+ANrCaR3Kl28H1A6})HCL<Nv8*;lmjh=VqTPPb$l@s?>fGH+2^4JrVKhD|M0xEfG<HYp_)tE_!7xP_K|?dJIs1IF<5X2gw0pp%w&ibbdL?J;kdFnw2nLMe~7{`QN*sfvlpddujE3Or5px3rnIrRu#;W{p~&_&WAd2Q%f1l}gNlTM)W_721(A`pcm|{)R8+W38A@k71@XKU34$lfT;AIq>$NgoRuq_ELKuXho+a6R%+$3Z(^!Y;7a5M%BxAe{S}<+(^z2<-3^P+gp3+R{;tA=U6TA*ch<|H<$*TBr<ynaE4d{ra4|m!*)~P^gVGc)7oq*vHVgNU|_I78tW>d7k+g*#sw}}!j|oqNm$7?_0wRnp_gB15>&mqnB80zgUMbXfBm`E@vd0u2^wE2GjHq{qTxy=!LQwGjr$Rb=FaO+s)y_Ajy(_@rCPTYk)KJjr)y@PYOeQ&pfQML+H==c=?XA~GpZ%xTI#PC*ANVkc<pH6E&jZYgW(2C$OlC)F*ycZLyh_pTting*YeVG>`R|L&{6wN>7qIxYg#}{(n@ZjF-uiM=v`-U<=ar{rVsw~p$*}m>}g|Rfu<i*O{Y!714NJYSgGjYw;@G##Q3J~I!Q}S)O8h!tz}QMsU>2v6SsN5-%jjJv+cG>oieR$@nQ`2P;F*Ps|4ln7#hmMRnp4dUcn>LTVex}XLL@eMXR7seBLaDx|P#AK1%v~0!gWWXOtWRBaN5nHQ-8!;zUmCd6X{0M5Y8RVage0OitB8KLAh7n(9Xg7p&kmLF)hp<_!hhKHu_fSbC-<xmW?SGGivf>*Z#Xh=ywrR-9^;5vG-KHg51MqMQ4DgZp8?>HUOVG*T$NPsK+s4!cp4guEHZTO%@i)R_(g39tW$6m9ib41PBgyX{d*;fP;4lb?Q2fj>WQf@C-s@;wJ{DC&w?gadmaenmQYk&F=%)`H7WXYt1n<BL|Zz^P*>Eeh0><`_4lkMLh5#H#rAq5;_>IhNuUnivq@6Rc}*yHNM(*gNq_l{axk7aZxi(1u}TB!S`1mQDVsVsxRpU%wuKFwqgPM9>9(ir{0PQ43cl(1A~#ZSm`PwnaM(qg#DqV=6U#P<x5{>bXPaV4-a_X`cLayF{sQ3CmqLxbCV-6HI%e!)$E&OH$Adw$)17^=*HX8?==QBn0td16E<Ec1<y;SD3ih>+u{bQf;%k5QEd1y)qBefU_AGaiHDW_zkFAxpfgGW`(5|<DU%|IkC}{f<>yfj63<|>x;@I?@_v*hz|C8LxsIVI(Y-(Tt*2otH#wHa~fIuzil~FxGqK16pW<@Kly7%qKYXs5-$r7D{-T$4*3sT^K!2pCkOgv)?~8Os!cP}gbofb0Y(YIXPD3;{g>jgkVyq&>!_}&X9w&8oc<AcuH6Ro##J12E?B}Rt`do1ZUTM287&4~+E;RAQHfBOo*q1Al@DHKq~s?rTZ|nn3R1v23ox^%b>}=lJTi4I^&m<#dppd=*eKEUtS0S~{6dzJ<fCSu7utODwVzrbin<f$R(L|BPb3ixpUe{GnA1m6m473%$w2a)&&C8$7KMC+jlM(54tPK_%^Cdcg1_~%ifQwg4ldRSk9BJl2?NLkU$$lljtr0RUE@D6LlOxhW9Y|(Ypadb2OZlZ_5IcBffj3TulQ!&Ark-k9N4cr>p#<`-Mjq5O#2s+F;2v+({^B*?N6dSl%HDsX_lY+Ug6vjTBR{XH(?JKi_vCkClOd9`3tSq$Q3Nt5}MySXUcrmK=QAwSFpKJD*F{+=^?3&Q{@{PWU<D1RQOWgp*=jhNRP;faGYqx^<kJ3s})A1yEGlaDg>!gCyn*IP`qU$k<mbc9x1pO(6!D+ob!CTiwSPr@Y9lUoK~IHge;et46mohYth)qTijB1mTR-lK@*XvY4v6aVt^1X_8cs`7g2bCWye#z+#Rakmoa8vfr9WfL~ueiLE?lbGgftF+kzx*Gc08YzB8Jk)<gc^J~=k_EWGX~P>wSTq8+!T+ar}&UK2C2+5%GY)+FI1-UXbt(oi62%ly=}8DrgLukv67FU%GzS~-JmGlUVhetC3NV`~7_(ZOMtBvX;I2K$gD={LhNZ;h9dJ2?HeoFAu6ap4=`tY;Y~>TbL~JjC{VW`XE6F#&tk9%^pA(49>xX_<T6k+|v{<}3N@Jp%};OP=;;j2_q-)j_!$Uur$wA53if7cHjIB<fw}6GtiEYI9(Ujitgh<^5lZN0o)SIS|%q%aZ#>T)s+Ie4wDMp9fU+dw=s%Pv_R*9&S0xmm(CEw$GTevcxBhn7K#Y+Sx{^u2NRv68u>pScLQ(u!Z6q34X>sQXbq3o6lK2j#p7p<%ZVJ($pcw0a_u)BR%uL^q?CONi3u*$lM^xkb6{`V%k!bBwnJYi<#nn5?bn9p+q9<XOn9p^`6UE;rK9ElZG3{(_E^5HlwGS#Sf`suF(jQxCe-QJhU4%kG6Umq-qfSJ<<ARBu553iNh72PJIaUd6N*gN`sA*U-I(fNJBhITPJw~2xRmsyx1cUD5hFbzxB%0>_LE+Uy!)K3)1d{i;hW2sAe|--ChcHetlu%ftIqe<S={HY9|oJC`bH@==qt>U>Y)kVyq|ua=%OclcB1}SR=OP)GN$qW=z{c%y|q&VL=OLYithPAUbtS$oHJs*^LmZ9geZ0ikZT+trB1Ac{4@Frw}5OhZN+!$C6FzQHdZ=w+49hWvQZ}h1sKa`(RR@>;m)n3prCB^pucV=fV#zIpGPijV7hjxK*I_?^<XcH3)7r(?134bdTE`La2B}+D4fi#YJ4JxX@Vv6)sdS+qgiLpN30z8ZZ6shD0`>>9UT;Z=%#Rj`B8yUU};zcx!wLzEyE7?`Aqn^1-Jx7ybw|iD8)H+{>g8uM#TEaXxjWAskBVS?RZ#Ix{109kb{*Ro|U&goJT$7jm||Jif$$9SX>BhUTi;bg7IH3ihd1U*^NaJGEyRsB7I79W<@A;Pl~<O3NP5<lCL!Tq>VGV8xq{AMqYjL6`y+t}rrXW%gVk_lLdr&dJ`WXbN3n3CcJS{zKF0&U{bm-dqO>;^J_I|0GldTf8!4C2U^;JORmx+ii(!z9b)is}@t7(Fl{60!ndpDK4w!0hD%M_A5rYuW?g$=1kaAOqYOKA`q`el|mE{-CJaUNsIAwmt@#1`mn^Fg5V=dLZHniws1HH7aGvU78^?|0!p$%9dc?3UtY8t%Fd<K0%bOtibYbh4Pt|NS(ZgexoYEdsZnKo^$A}pPJW=P8zXK@jrc^b2R9JiLZJzCI%{Dtu4n~GCRbkw(;2j1hc(4eca#M!iO^3q6wpnQ<-a_|sAe<CHPm+IiLgoQS^;RhA|8d`H$=1aI|q0#-mzRQ1)Z6yicr-x^w(59pZN)xk`ZT3W1j<7{o8#L%)=N?4V_77P?xk(MTB+3%~&)Wf~JPEWToO#aOi32Dpj)_(Y&n6xuuP+6!uXSEVDQ^oWM|*tX56J6G8e8M5K@?lu8A0|E`%wbkE{m>q~UvAH-Oig@rnbjg^paGlg*{<`CWK<;CEM5JW+Q<bpZ^IVV3pz7VCKJP?|+<N;nZ0arDCK9QmcD9Q}=)hDslm%B0KX5obN=<C;6B+we-xM63LqNHo!;G4F7WnfR<laMjE%K~Zc^;jbU|8@pt<{rJHmkp(sl&~{9Q1VV+?Hq?)QLiL+FZHG)0HwGzfvQixJdEL?GNDYKWv<Sl$qeuGI4UByx5|4<;RoP2gI18}&8|t<2I|_!29jJx!mhedJ`79ue}+FsNC(*iH3iDbsaC&rb#=tc7z~}K+c2dmF;)ccDUxrlDBo(sHqY&04Gy<UxIw(#_4c;b1g)prD0EWkUsH1up_$r?F@J8$pXGl@>-Qm(0_EBB7=VIWbn0Tchuc;|+1^>FtWrP-jjRCx+`gij&-fsMm<4_Z7eABAIqqb%$+hwR+O^K8xvB~rCJ87nqWJ-7h~JivXz!`c4a4VJ&~+40?QiYJ=Cy{(c_G69<|)(H5|5zhD4jUvgwi*u+;Z5H>;YwLP9GF-TLTP|9q}*L8Rut&G!5LAYG()V37H)&5B~M&$}o`>LQT~QT}qCqz@t>OaU?0IMS0NS|M|**x?U^pGjsAst~BU)^JK)#hlENkFS?@Ek&h}jv9`GCt?TP)uV_^U)5E>Uy$EcE<p8Q_K|B%chFGc!X||~=h!uDJMd-JM&~X3)9pur>kA&{NNJC|i)np^SLe#%~-5e3ItP7$c%8c#DaYgz~RWDC{LgA;CQW>bC;hv22g{7~HhtuTO5e=R$zi(kBqN4Ts$IIq@jd;KOCIW@MZ`~AY-!-znY&+o)nsV5qg>}U~DbX3r@KaryOVSfTJhbGtWX2M_3sG-lXxqj*Fa}viQlVrN-M>v73;9y&-^r`3N_2^1(WZ28Ua3kZl5#&#ASoTvL<vtVk7b!)wiNc*TJ`Uj;GE!~mIc3R@KQ_K)Bct)NqPaMcdb~S33i)NMHi)pMB@n{`5+{|Usc-+CWy&q;f@qO0M>ny(%Iz@XYbFpI)YSSGKHOl4C3szTLl<k&f^CDb{+khLU@cpP(HWxQQddr_J<4yBl54Zv;l>;tUafzh32;9(ku}~kUzta=S@G(1>~%KsWYg@`R+Ya9>dbLfem%nn8<v7wrUK>Gt>2|RX?u}nKkGpLz)jw18&QePEb`-n2op7<19pt*c3&Nf@-9r%q1AI`9kFX3jGy&v_O)Qn<xrG<>bdSpx|iwxw=0Gu8CyzG$cf>c1iZ_Bukjvchs`xp*n@4cGu6U*T}KW?5M?HfoWqbizP&cLu+(V5H{0tYwH0^0P4*;G--J<Uj*=3>C|3W3yjl&nqhyRCgwPN`QPYO@MXWEhENZUC#p!cZ#wWaN5;$tC)Tm$#?UejzzcO)nl{+|A@cgL+$FBWxJNdyV-Ao-vvwF8vL%O^2mxY%?RsgiNBG<q$ji*j1rtL|rE67ug>3pTKRZnG@Ays@rg;^E%ojKVgP2y7ISttyF2HG`PbbkO0S#(oS@q*!vP~HJ`k29^hIo*Y&d3G|8o|-#O;rU|8&meMq!7d0e;B=*X{cyB{jFPidZ%P2jl2ZS8-MZ*u5lQo^eEe&V0%7CE<~y$=72bmVe;S;BD0^4;ERXsY&~%NV!6G?{T{FcISR&N8g<xD5W*9AYq$%e5u`-y<su|XNxDbD(XoHKeBzgTC{#9)hrSbSar=r96Z;jG`}lwJXgVHxmAt_fHwlQb37zhCFES38$&Hax`sQkm^L2<JHk$~a9)wD>fVwaoGtTNQ_d&(UGaf#U*hK9|Qo~39p#XX|(C{u%FCEb~_!$S;sj$!F{ybjsjp9F<eL4ekLI=T%pee0gt^9el_vT)zt$ibV-Z%4#>+r8aExc*=0G7Sg?uv}$`8~KcXDOTkC=IPSl1i?fb2h@_CJbwMoW2-#o^Z#@-Lm|rwkVQ5wH28CZL~8gWtuxBQ2C(2%~bpb+BSciXHK<juF+qD`#sWb@6?W0%U7Y#2fv`U;ie~#I46}$Px>;M%R(Mf^ei_bB=Gack*w(>AqcFzOkz=Z2NY`YR}CwRCg1#cz)Okb3Spj<B#~uC7BVkZA!805MBV2F5lLfuD$QjpHLLC1Kd{u;)40wD3n>3@1vhaclg@)40N402o=HVD8^-a)S@lJ+)pezRv;@V`vh;k;)dH>X*Y&3i<#6eXq$a52mZcPBbD8)&1(~p|<Xkyw-muS*Q(PMUT&R32TYml~f0D<I^t7;oPWCo(#F;GWc7ZdYfcGiRo#28GKzRJ-Jy@C4a7VJAWr%18d`Q88g=W)}g&&|;{Vj%X{=Qd@Pq-(X3;SDhf6F{hbJ}D-stGW2Cy#vD#!-*l+SnTOZcDemfaDi03NID&0$!jf@;RV-R2=mo!O~<}9pPw=vKv9;!K5njzYl)(#jBOLS$WTFYfFu?QRv0o?hHuB-_y)-Y)<pRX{k`N3~qSt{a{30tzH*KKrg41dRYi*A!WErkx;*x{R10g;DkV4I@jq*V$gmNwxViRubiBw=L_>Ui)DN^4!v7ADH<!EuXcf)FUes%X7rJIS1rqvI3J5`(g$Mmp#ZL`bJd#e<oiPfPI!s?@EQKch7PV?L{y;dDSFDcl6Gxv4wp7FxgwGC&TncB1sA35kS8oCMzIWEeaKEh0FqQHLZezGDk)iP<J_cIn>@TXKbSA@R<Ys=VL6#FBaMUbD*XT&kLb&Ys-(aUEjhue*M3)?`z!9Xz_nn$)-cNZD-GkIpY=ompZwrwu^?fk0ay^`$p4pu^2>Fo>KGTLgG>67Xa%W9TQAlQjG)B}+5pOu?u?Rt*3)!~6e&j#Scrq_;&njl&5C@D8kmt&RW>%V_D(V?$0J(~m5M76`0CIaNx5<g+xNoCLZmc_0QC^u+-3KlOSrAkN%3sqNd!Pc<_0hE=EJzn<h%poD>ep){UGewy~SnYYM`byhoEN2`s^(+yqZ3Qy?e(7!gKIXRX8BvA(hvz2FhzcVpLVtTTGxv^cVhYF`18RkZh+q3ov33ZtocNi+`|QzbpqEe85puUR__dJT}vcwVavD6Tp2YXirwnk^{qB$ci^@Aw*q^73>NWwG=Y22n&N!mB(u&<R+Qi5MFr!(M!51SDQ!Alsk@q9e;7UcgVwB(t%IBtnMPK$0!|vdHP|hZu0r$RqH^ha%R<~Q>!%lsK!Z7P)fri-vE`#FZc&den287KT2OUpHyov0e_)wM$_(AAXZ*TdBVd3&31c#sW)-L2|yUFg$VQ)rM)=w7k80ff$9nGfqa&gV&<~(Xp>VsYA4yH`7*8QS7M5Mo~eJIm49zNu3$UJ|MhDRfxl?4SG1?%XhHk8iIKyuX>5Dpb)Dsw6>pQ?F|=XJ8GKF;5wH-H((-8au*1EnXrQ?AP;^LIF31vso=39*W&02WPw)jYET~jmu6!AMyru#1vk{(yN(}K__m7P)lr3Dsl+kJAh#1ocvpK@nkj`iWa{O8RW>&)wjnS|UBUD;dFSxo~<?zcjuRtJX--aj4@li=~r}7Rs;ssj#kta9EX{q6Z-le!oGz@{3dK_F&om4J&!lwChPm0~t|D#Z&s5N|pn#xh82DXSff9x2u%qDKtM<PVR7$_c+pJ;!f=J|Q^Xb5YcfNHgy37S-rUrzUMDOCY72`7klr|{@*lMj)ctLo+yR}$?G?684k_W)prO77-f)4e`O6esz+04wcT=mG)tA7Vy&>cU|`i8eSQaL#|Y$~<>i%DFoqjr^<@xh2a5`!L-O1{VYX)nt(UK*h07$aZWCU~51aOJPpM#GCiCA+q?%=WjqEZJa>^@5W?EkECqFD3x4QKI>L;);SB4Gblj5(4M10OQ7720wB8QC4?~VPpYn-up6g(`KL+-9E)E?2McCx0HYA`t;LJwp7Mqy%;<TpJepOqHYKQWTnDR17NLa?IC*Lk7qD=AC&Iq!#?-h3Nt!TT8)Nb4P0^xsEM(nbY*In^$fs1pZJ@5YYzPg%K+6qn%L>^0MA!myAJ<k!7<6lY4$z{LZ#y=TYfdBFFvA)W!G|geC8`WMP-eXeZ9_(|A9XD{kh)hyS>%e-k#E&NP)ahD>($uf4@BX|l_F(Yii2&I|5eo7QA5h0^Y8Corgf0orXrYBUS;UmtMtn#QhHc5+J)v8qw31uKtAijaub;Xt|)SV5Pi3Y!%r(#nojVTx(kUgq5!~~{04H-3^uvyT`CjWmBjI*R?t?n*l?n=la19_CWmV<+qanqD%=DA;D!8ot>$tGvZ?LpyyB@+CQq94CE6C#B`@P!8aH%Ec(p^cy4LSC(zdH3OSVdc><^^KDl}*o%6f^)+zje#1-%MKSlZ9uJ5YHJWJ#eKro~mY%&lrmup&iG#n{@HFL4w~rw}f}y8^C=3o=GAnGK!miEq@FPx(g#n6D$2)7hW&XU~Z}nn9Ta32Y$5hJa;)sM>PV55C&m0+QECzO9$7+i!fK1RTsfi7&ust<d0lve~{ZO0r;q*L>=KGZ@a;yo(?i4MY{f_KvPI`Ov}GKMty}f?wjwG2bj(RnjbQt%0S^MAq;{2_o#8N;0C`>HU8h5gLM_*@M&Hkb8vRn|IYy7-2D-jfZsAyHhO$Re>K8B;sme(aHuQI4*!&70)gQr}}8~`3tl>)-88wanG-|<mA}S+T*rE4ygKVRWEGxyo@}Bu}1S^H%6nnoUC{pIhYj`#35+5k5yfnfu%aRG|Eg!UXT|eB`OYpiW*;=fcy6vsZb&hnP#kAgO%+JpOPLIFLFVt{}opVBB#5~EBcb|^E&?*-W@P#f44y*6`T^*XwEJ6*14YOt)%x7q`w~I5=hUq!O2fJcPgO)*(Us|5gI1YfC8aGVDKgn8gTR>kVuEBSqEIkSYJ>ta1n56?Ch#8kI1;r4uK@eO_dx$SSHk56R4XQ2Y4a`Yi{%6*I<P#f~Cv77T~SMXsPpBOH*1BGL8xdDS}w8fR_pd#A_Fccos_i$9C)rzA5SK35R-J`e?_K5m%u1B8&wmx0E^aC;y2|3@55&^i8wCpng2C=s-#}0Z%OlN|nKB7i^CxRNGY&j2&<g)^DCWv(xT|$ynz5;{IxF2Eql>b1sUumvpBU$Ve&)SPRwWQ7SLnKnT<@klF&<%mK%GE94*vYjL2hBA&c*V3Ls!$+6AH8dCDTzv_id7%Kci;6N}HDzYE*x$L|~R~GqBE+PhJwY+kE!qjV9n$1>ZjCM3LmDXeh{9Zeqj1XH_BMpQQ$|%{^iKOi$vZmL|i&cCKU+Qt@kO<uhh~t~HhTVC7Zy7LPpoDaxSW-4S>;{>(&|@+)WJm`(bWuKP%bq!WS$r#pCK)2njv`q>t6g|Qu9;IXHMzjI3@V=MIzky@2--S>rs|vp?q#R?d3QGb;W*q~lU;_byLprkg$r$74ZJ3K;ttNfkYMB|!M_t@&pL^Sl1d>0+(r*!l}bz*j+^wZdELXDg0yB`GTz%UF4W#l(xifh%sEgaPzu7cd7pgVeV^Rmdz`m^zve3)W=StY$cg|;j(rEct-~kOehO6BE1%MLUy6;PwBa-yZMX#)?Ac<Dh_%g%9WF)79S~XQ<vEdT6L-^~-uYxv{-ir&g9_eG?S`=D!^v1V+c34*eepC?MZ^0MS75-LAW~wQ97v~zZ*JbTY14d-vf9%9nk}BF?*^;5c?LJrGrC4TrGSG;Qe%ImyEUi%pHF4n9RI`ptOF(ndMB|^VwjqC408x)<CV^$m(b-YZk-8=xzwPvaJgUH0=?EYWs}3MkPN54ZUg3#R~u#?A%MXJ5G<h?xq?@(G=?CR(WV8~gkx8TtqW8@S+$X+-|Jm5J}yls)2bOtSx-3S$}?br^$D1=9@0l3<J0>)Y-6=nix=n^s2hn25-%QW5`XLV!Om(=!lZ<+n*aWOOqF19Wn}fMaHQUcGgjCD%T}U?=~Hs+jnSG4MyKpxbO#g+JuKAZ2N=_fV<n$319X=ed$I6MJjxBH1sh{9EvAQCnEg~T+9!VD>}`uv_W}6}y@eQw8cmzwWg&c;La=mbQp0C^#!5w>!P)WGkq<wmKoRXcofynd*5M%QrNX@Gre!N}8>@_#E*84<9RLu;aqLy5f_ey&>SPIAA27s4XnzyERco%^kZhHCI?zY-cw@Yhj9iiBjHNRs^0gG>Tbwy4kB9@<<K@(ID%-^_%busw$J^TtA;P1X87+7cP+dd*fa~M<uy3A5$PO5|59i3X$wTZ<*<w(gS;yMDKN3n!qs@kx)wm|C=UXy|%UADC<ENr+C~K(VW|kuSe-Z!-9}joM16r7tnPgA+uocsc?6+n88XTld5ql!>PX&G$9`oH6K}~cPR#qOdE)OO_%}~;OT^FKAPuQYoroiuEfSsQ!3jYa9<yG;uBHA`(-d`won^Yd0Pa;vKb3vO3R|}0s#Usn*LyS$0<Z4!78^LHaf0W1t`gk=k!@08xS1b`&1IdB~d)9NWQX6DA$?#DKSbgeT_Nu<EH?e1g;4vD!Nk+#N>$WfErtMj+PKnx1{R0wd&<G9u0|+7&k2@zNserTrp?Yr)i5Jo<!tVA=;=p3}5*^U34$-$Qp9it0%A~Z?hY9^tv7qFrHDR3e4r`*K(p-iqRK5Ma*&6bh_NbTw(|;%-nC$^z$inaEXg1fs#&BbaAY<b*MikpM5>3F^=CUbeOM~?IZ*jx38keUg?kesOujUSb3r%gDHK$;jz{a1N`AezN{$_R9EIxG+XM48+9wrmoGtiyf;uSV`+^~S&9WgODr|#2@j|q0Tx+gGtr1ElS`><CjZ!!)TWr0A-N}WqXB4H0r{%(MMIC@o?_y=}J8AoX>;gt|2BboWCfX3wLj#k{<&4EjE2s(MPg%(GIQGf-pj9g^gXpXkw7l_M?L*y#-r2#J!3m4BMT0~?jk!8Y8{5%No^2gP>!t=8PF=63YuP^q8ZJ7aFoWE&iKwI-|pQF;3@g<=jUlzp!ihD?Lo@*ec-7bW-5zZ(unNUxqEoIZa?ZqzdLVJAERHc+@tOu7Tqt+6^KwppJG9dJMnX!!~@Az{v>K0y0A(d(yz20Uq+lrr-%%OQvaFQ{nm2G|!BK9>Y^M?VTi3|tkTHvn1HLnZcpRV0V5BJ7cmDkY3LQ=(zEJUT(A&_~^$r6rqlPURc;W0#QJG{~fKd9)D6+iF*n1>z7z*FJb9n{wGR8hEJOyK~(y|$1H7qSoK%J($1=WB1pGo_l$Q}oKaO;A#*#YTUY#U2xfj{y=kIY#cF%b%(P73xYjh)<lUQ~iui>;{v5yBjj;W7q_Q49ZC|OWt2wX(D=(ggGxnw*g0Q5f)&;>pL9&Kp-N$12aankjuQeXMPjBeo-O9h?Nvua6SN)#3ynXe8oS68H$kgvj)O*|BSokRcwc!JFe5&f#w}nZvtsi_M^&Jiwd3&gky-8an*xC2Ka%1jJ|<itPjiu0|H^2<xiU2Vzm+t#%^&e<HT6<7RxGLYMw0CfODdGa)$vt0G9Nz(O|??JCo~n$=9(Cwn2nQXn4vHh~N4^iNTy${?}`vT)(YQ(i!*ukHC4LT2fWlC84U;P6dNjb6s(aoQ#ZBtJ2nzum!rLJzQ1~w^t!O5<*KnwEI)LQAv#qjeAXl55Lt%Gspz(P&0d2)`Bne>n12Nctw5RHiB4Yp6C<OBLUKBrC8Hs7T*k!C1k(29)(cd(LroF`*f(9?OTKRXK}tZ$HJjQAx8V;?I09}aOY7yqie4Ki(&0B8R|X#w7QOBcqTlftG-a3crNzCvHl%Vxy*IxbnCySCSuPE7_oWuLUJf72B^=Oj425W&<$^UEZsO#fBdIj<VWo<k!d@3f~MuVpQ7!C!^6mL4eba55&<DH<D*wKhmXT!|M}baZ~4jf*x88j<on_ng`LHU98T{TD!PxW5MZfWJs>iNr9H6q*4|NhHpH=Kd8<K<(ZO3tISmNvXgQbLgAKPD7I36Tu9>kDqfBshOK@R`YWycjEWg`^i2mTV4)cex6JiI$VqJ%`C}NnB7weu+VzE~J+nCL0z^VZd8z`iPOp~-NStAvV=lYk2Sp0$V@8yHQaoK4Jx)12IlgXjfeJZqw_t)FjsQ3I{o<5?`k4@;WXPpfL^GpCH_h~QN0x$p4I(pdj4HU|`>a{{tp_}w@(bR84e(H0T9)l{&M)U-u_p5LO!siq|*cSTaePKH>v#GE{2lrczG)Y$}G&kqA0=i$aQbu)U(m~$Z$IaVcB$85KF%I&Jv6}5LG?ELjH-c(rB~B1)j8Z-3V>r@&0&t-i#p#>&zVzzHaMk}i7~w>Lb9lEl0Mx+v1<^?I`1<;6!ci}%56@R=g;9`D0*;Zy<KUIRK$M6N9<J6b2a^Z+_6W5*)gCZaI+U-Ii#3aF@;9_wvcNK8Bg{W3SO6W5oopcy38g%=y_A7h3%*YaqmLkRJ|Ce!WPO^%)nQ&C3Ka}K8^BdVA7#0Bj8@NqYs8B3^n8U0_#5en!Vq56T^en#GYOV;K+2@<O=o1Hl;A>SG9O>?Xb5E`(-h@WaZzE&Ky3-6I(h~VgAr~9C^Mn_pI;JoGEZ<+A;fhnrNKT-qY-2y;K4}5NR!Cb3!COHA<mneET2eI@FX6DXoHn4QK&T3Uo~*US@R(bY<2nE)}<2Kw{gpp_>j7pY^YtRvQF)cXf|;%v8!SI&V2$q^(Zvz0s$7HW{LU}9+jqWCqlnBiPTr4yDxpcCep<nh{Zi$v(T87Gr@AQ(;UG&-ptqhokPEkX4Kvj<e2N{@q#p%QN^oOno{4>L}vv1B#A^j+YiebMGQ(-1&SMuAt@P&7GJwrD~<}wAAN-6PXh#$R~0U16fzV5H@Vf>$&@D<H2gWCZ9!cjknF0O=3V==XV-SFf6Q2(t=M?~%!dJ9X2-i7O!gtyFM4SzgP#te)<*}~Rk<HV-&8^r^PV-LPn^OhGj1aE6pZL$T~uWoo<oZEuap8#qsGIwbL1YXk{(pW_<}&?Eh~U1gJ{cW5Uz`GB&4cs3oNg9o!3p+C%4`|MVy`V0?n^$HT%aXrlq5FS9Yc58{aFOtS}2A+S^2Eb(1>(rhZGsK<#<-#>vgUSHXiH81(ULsy%IRy){ogXx)whPy-AA{u2C3&p+)L8bW$;`xA$3b>?g^(PX#3MVR%;GJdL~?g6m{8ok-5m!d9EY(C`Ahn{dJJhkTNw(NY-+5jg(m?$es!7f0KC;tVue}ZTkq{@_+ebPf3&d2_Xalh^DwoicycRzQYHJ#_tY8aSQPb3swlwi<QrbekgccEug7wLc0PcgwQ$k_E%IFfNbXxi*c#Tx7LkkFz%j~Zj$Y5m3VAw1|sA#UeP-h@Y^51ZPkcSj@z9M&iFC%=avR8Cqvq6r!8J6S7lO{NaQEc*P86gnwq8M>k5laO`Ex-_Q}Ze7uKAIWq*QzCHJPJtmFtl_>rC1%S_@~}Y#R7+NXD3WJq%<`%Oi8bKzyu`vyIvh{3<nzIvLx%KrMV-gJ{aTDVL$nToY^y&tb6nVlJj3O?vLT-9Y6C-^wrLl5{Q5M9K{8`Al_gMBAe?f9p$(<o96{*jN{|kvejqjrNPBPB0lu1UM{{I(i7+Dd2B0q?E}xE}j2v^^q)l&?J6{@9PE<}?%5GS{o8F7t|8^uNZbdw794VCa4P{v=tJUvwQIXG53l&diCN&3fmN5ZPBToBKrpaYhtMDVoMwh?YQ4f1N2l|knK+?KYo+#9eFiQ)D#}#EK4>!m~;Yuqhs3=JFj%=ZCjxaaMPHiWSN<vxWl(Bml2r{6;8z0D8L>K$T(d+e!I9OSh(&P8mp!Aw1)o<(rD142`DB~96E(8zV3`HVlIG*_}9fnLE?6nVSZYXIl99g+*;Jr5XNr>fn!D9uvk8HLbGa5{Mt>#MO%|NQ)L)#=WzUdACdup{~*?f1uEt(J8U|fMW|ClsYxU>HdX&duB>-8G(0>=D|CR2l^U15uE^<R!Q{gCY;M{2Ad!~O4>pLZ!s#?H?ZX*@h|-^5-q4|6&=ASeBP9W6E)ViUZ6q_dd{_A;Tp^rRZj!H)}T<e@@G$p4_Q1~bG~7;&kYd~^)t!bAyY^1-A#ydh&!Ucn=a)@(c9O)+0&b8E(_nh(Y`e!x=M)G@bXV^#VzH))4*Udn@w<res|db5P(WFFQ!344{Z0_qHseg^1swdM(9Xd1hBB9*)pUFnv5z*uv91Vk^C$1h0De_PXBx7q|0V~~LvGw`(4P8Z(EPa)n}feX`4Ou4oii844N5-3VLxOlKpCAX8GB6!{@+fuVtT-%^xFEzrSH(nhqJ4r@hW<Q~OqcK!7h6swBiX_r|HFSctbrt>gbxQ^<NP2e5HO~#5>*Z|2G(S;6BY7S7iS^8eW-=jrp(+NZ^NWO!vsT#p-1Og-N|?Ep>_n)H#E_9X)8#b8qzxR?uS8A==NJIg2bwBeT{cZsHPp-cV1vErzOYH5G9xDYExp(X5<5hN4{?c7*I+n4(G8=9)7Y=;lZ&tg68@^}bC<KbDJoeMw3i|a4?rj>7sg14Zgxzf_hRB}<yh^=%kHFrhUiERP0Ahf@QQW{uh@d{kfR;Ovd5A1qjpv54-i0@DJKyuHc>7`0#_8^e^7WtkdN;nT?#nzz4sFdvvUq0_;S|<{Np8?6p-y&L342IQ-(ZSz9$ywzty>dmgqdCanAa!5ebgWrHk!cH>fcpEJWmM9*g#Z>uG*J-CBLbd`PWqV4!mYWwgKHRBOM!l`nR6&CL&~Mahy3|NU6DI<||(_R%$n$`HgV25BR;C3oFIbIlEc-3Uu9?D41!sH#_KuC=OGe6Z?&NK&arGy0N)R5kU&KnO4!@(W(I1%5M7MYh2sF<p29-;&|vK;xOKrjgyp;*YT}v?c?gs&#X)kkHDemW?@D;+a8+tUa}o!Avt+H2i9{D(Cwq)SrtEzi=d^ZGQM8)Fm@X8x-#_3JO<{Kh3mn1feJnn5T8#v6WRyv2(R!8I?6I9474Ss2`rw{wSC)k_C2KYygyy49tbl*<S3H90gSvuMr%#(-*m(#Fb}7snT$5Pqg?QEnYX4niC{o!|Ikf$R!U5=NBCZ$yjGu7pZ^OM#GyP(!?UQe5U4~bC2_XiaK3SD7iofFWLoafIr}Cbd+rc{NkrnVVP-ZRmZn>FP(hGs%EfDYQs=%>z|}?#G?Z>2cbpuwjCe$rdu>mORnKm)Tm_*m5_o^F(O(|KmDO#r{tV}KwBkaRVsEsX7#ns3++;$<*0OAijy5C41(2<$V?wsZ1lax?{d;rK=n$JFHN)}imX4F?B4+r<s~U!vIHY)wRewM6wQ!-N5qB$Mzg?wGMl-?1ABJQ|F6X#_Qs|Hi~vDvI-NN7ku7-~eD#4+jNt<Gm%#H<%*@ZaPt%Gk+#o-4ROTk7e`<h&K<}jU-JnZ;t1?tZRIk(t4srn!5W>N5N)X`Xuj5sL!B|2MV&sTs{@Ne{%ELq+J`Z%iFhzsp_$m;$D2+k_^0yRM!$kynNh`B~7c<@9wO1f5V%QEPKz_)y9}&f%Z%gQIc;o{9(aEv!JAL}NsnB2n<O$thOZ;ON`a;QBoZa#5N<%sHGV^x<a>Ubr&Rfc|dAVrRuMG(ZOsxwuS)i*0x&CF5D6p(gpY_YyQUq(TkCThkSX%VGzV@K`pr99st28hEETa3Vx%`)@r9sWRjpxBeeD#lY<edgEQ%l-QL-?px^i&csb`~3K$%&m8+Zd<wjEs3tBLU;3ldkft4Ch~?Md|G#L7yAq4?<2Q0Or!hl9el9iUqtL8PV?Fb|m2@P~vKV`}JT^YZ5LHzOStIy{J5S<U&S_jF(3vm;GvIhU^MFZ+A~}Jt(a;=+W{PU6d*#*7CK>4|+Z!$WK+<Gp(=6tfc2C`V`wE=ObrxAU&={gs<KPz}!?8+5OJgexz^xPoF--st-obFfLLIf!6HkYG;6C+4*Hk>y7b9&GPTY3_L_4$6@7`S}B5C6jV;oT7kCsp~k9;n<V<}m8B=iC<<9G)>M*c<zm?-7Ze!|^uExI_3@aXu~t7Ke34TmP3P@t8W1H7W4KT-ndv&L&2D6l)<I852K1+K7w)e41t6yX4w-EIjeXdzyD01tCQ9qhH4@ZKps0))KT040Hp2T+gA2Imro|xTu=J7hDHaXX$5@VkF!1JhC7uf_m$$X2eiUXW6^lxm1)ayxXlUvgacX7+a`G874dtK}dg3G`^WfX>N;L%Fx7ob1#V2<Op(|6!;wiVYSb-@*ZBw9F(3%Vw!9O6suP$7Sggw$G|3CnP3&#F)u~$x5myl2$!1awodYr<y2bo&Pqx-wszqTrJeO}&#*zTIy`~*shL(y($Qx&ZLleoMGn4oG@y5qP&Bdmh~6OfMYA!R|CrO^IUlg#KLTYc=P;VnulmH_o+$f7L_eYbLcV(q+jZmPZ#d_*#(%lB<-ps#pI_;a2?Sg9qqn1oj@@l;WUV~V<n`#qmqz!*vcX4?$x9=)JMs!HgM-0`qYU%h-<N6H-{(MDWnI(u|g&#e{Q=@Azk6<1&_AfTxzE#-a^tweEHDCD}^V|8O4tLa}sTHr2?O^sAy2`C5A>;6;I%8?aC@oU*@Shu5p$a($!Hn@o`6OBw2)3T<1IriEzFTI5~xkiAGyf{f-Y^UeGl}wjTFdhtQtd{^@*91YpBIgA8C-BJ0S2{p;+_1eFQk<k>i^Vgv<Xu!vKY(-^dab~(hkCac6V>%IB~oU0iqO__Ipd|}+7NUvEYDZjPc%)8Y~wugDeo3MPWBq`M8QU0{14jrT!uA)xIE!vX#rr^qNUbdXJs%VyXR0YQy`_8?J7xYsD=%`)Q;OI^N=c3z*OD9Ld00DToA7IY|3{@R_deP3+<&S5K<t0$*UL^8wX0BP!|EIJ9b%u8v!n%^0p{;8x^f?Mdl4NQxvk~$mY!jchEd1z&H^bGVs+@Y8@yBY+{j-?EK(S2<m?BNM82^Z#EUnYMT?70<w>`#~n3d5?*J)c0<!umX4j<X2{jKv-$rhb^!s|0dKXPvC~9WohoTDkgOB1&otFEL}_wbiNn-j9m$9gg*9RbJ}=<{XOH{rn`1<!z-?vW+$z=Mc9p7Xxg2nso)v>;c2Fhx3Cf$KrkuFpux&^WfqPuas%s-~{&CX-RgA6!x<-Ds2CU_Y)`R)-_w;EsR>p%{gFya{Gek=v03FH8zV9cG|M`Epv`eeKq-#h2!YCR62!s#m63CHfNhylVxax3JjTjv~6QrmBLp=E)66xG{Lq}_iwyIMDqQWp`=0?8YjEZ;&a+I*ZP@XgDCKokNxpt4^$UwrAAO`tyYyJ(3<7UZBvHr(Oq#|0sWAmgc4Y{mG6pD)9Fi(mZ3%^V)_W?7lu{B$D=}qlLJ3zARiz}yie!Y^O?tpzdk)+bofj$4;$-GT;V3Ywj$y5qBb>4d5GRG~6Xc53G1RxR613$$Z6e3$NY%HkHqNo&1?%1%RmfkLN_q_T1(xH-AOo0~hVu1C4JF)K8%u0ZEWX0Jo=WhJ``eWlI7OSAUxUH$Efk*4gP<ep?V3PCeh2krgD`aBIdQz4e>WUvq;uiL5{7B@r`Jqi6Ju&FAiupz1XO(1t95N_FN)LchPX^s-kqzcE(Y2Aic+MgqD?9owtK$d7{n@ncSP=--$`>491-618so9PX1XBbj=^>}Vt(92I5mDwms&_G?woOS*#o~GzW>;fExnn(@ZTlIpWW<65qAY4~?z-$)X9&D=Wfs6@A34k-lhTO1E0x3o`hRRGYZ%BKlwp5YugYHHETn+fWxOsAI!;EHSu#%TVT$yyx`YT=k$+V9*hgH%ifK!qMd3~_W60x4oZJAzyKsLYKBnQtONGdh_L2mDbscGiJ?RCZ9a5F=u*_aJtBNDM#X|!(Az8z-1%S#~jd5otlV{0gb<IHf#EHcPi6_3}V8t3w7CI0;Kh2y230t`s&p=HAhmi&PzeKZfcl+~ZPy|*xT|yGV+?`Pq;X1H<CNgcOJabY>BDM5Pqgrc)jN6jIB2={73lj;V+INb#E-F=mIbB16qH^UFeZ{nds%>nm5>(%q0a+avcU@P3e48SEJI?K}GTPEoq4CR?zoa0Hz%xBgo@wg!OH8!wN$s;W4ms2GjE4lJx}L)w@q?4d>C;TrOw!8Y<7mjq+Cd6Q4{8?q*(Wm43_MaChwe08I!_t#Q5`|(rZ|aF=OtR3>IWNCdJaCfdTL2bJF;OCD4D`N`n3A<d(jLGK5{Hu(SPD!s1fP$qA`+aFzBv(sSz?{OJg$Aed|^2QHP0PYEj<ebO3;R&1J@e{*~MLS8>zdw51++IQ`OUP3a2gdkbAD;dUSV>~U2UEzMhc{#rE`w?kE2YOvh@elZ(Sc6QqEsc(m3MW!L=GqW|xX8Id(!aS8UmCyL8F-1P}>w14kM?r|3tzq`^;3&i_Ots8!Dfv&zLr$N2jL|X`c2pWR^qAgBpayG+F<=JEmcpQ;<NfH8uqhup0wO|l3KyB9I$_%7dd}{NbG>nBix^EI08TFk=yQeD>*q?KgV`b}BBGs(obaZ$r*EhK**ROQ+z#mm_!f}{O@|6_S0f*PEu3f#BOFn6M1ng>u;x0IDbw}8t97f&tH!rCAwd(J*B(H8*Qp}2AIzaAzyx9#;e5~@u>V(c5ho9&WHOhR1#U?~UIDG>@z6}2+|g=RrHjAK(aijlX8pYgSB5~5+j86d#n&#DrkH@t=X9O93(t)xI*&MeLwSIHEgCG|b?fK<CZHts4v{F!KerS)w>US90003!3)D*A!FfH!4aL9`Z4!e&evhRBuI{2CjZc7llV~-6XY|Vsx>J@cK^*b6RjxGS$t{$!9yK7D58n?wr(s%gl9|T3yRcTZJVLb2jOepae-onzK{q=^{-GVaP;TeitDm(Q<DvEG0mAl>H=bzSP!>#BvEmzhr7ECR&w|1)GasABGD}shPA-ikvDM=)>u+xD@uN-yo}<Q9k<L{RlDmA&pQo#L)LZb(o=}di<E&ohyw*@oCl@kabtMZmQhEOZ6v0Oi0A?`|BHHrkO{qu`x#{%6g+WkH6M?x$sbqxRk3|gL32q#JXuv7*8;>TQ+ujL9I1YK7M;|5Ay7IeU6HZkB2eJozni+*G6>EjDz)zKaYX@C9VQkB0T>kg0bByad8G#%*GF7N4qGQVs5A3hI%0m;@=qmv%GpwAJsSlucDG|GsD{y}&pNi_M{4qruzSV}7WN$C8|8L>mmn@JPWZ|w3N#ixCQ9e~@&dzDLoJ()$i!SuPQ7%q?_;c%<7+@)$cOqhb7S8>%>+b^)e=ZuSqm9c>(>?a>_}L&aOy3&XCYz$}VjBycwx62-$g=beH(@(#Tp}*IOL_pg+L$xAg6G;}@jJ`zNC4G!6ZVj3`X@|JQHVkLKEs|%*J;{P*k*IbbUv?VlZx8YU%bn}ufwL0C@9YFKPDqLn#)%=<2MepEmQpu24AzQ4mRt}E1u=Lia+#}u^jskWTzoy1#*3rdD^xhWkQVyY5ZvX1hWYepY~pIsWTXldQAp<79r4N={-3_18kOz#v>M2isJ!j!`1@p<<(b%VoyGOD8wn%XiT8|ap|-5l0D=6QPPzEc)z1$+0C%06%B5Z9WA{Lz9s5&QW_DnsLg9)b|_Iu;S>;7t9$JW*+-R50%rHR#>GupdLN>bCXz_W=7%CGG=Ia??>#%P@p6GRxQP5MD5o7fnsP`ig!-{Fhc4bY4)+M%x}BcP`CKhY&eo{MEdwn0{Xd=e>fjr)-xed<Gw`%w0YtTpCut{|@g#tAaeA_%rDg?i9Fb`KxKPn?wB{Y{Vs3f^diZwYULtM~df-e}YsDC0SfhgmxE8|y-0mPWtp{TL&no<!@%YP;dDqF{=O2KD6_`W>!&TdT#syI083$&A(>7(}FrWoEExV~D*RnK(7!dF$I33q(PsrV`wq3+SKr3%^*Q{VGvx5&Q$&*$&o9CvapBYGWkz_6;iD;?cOC%6Lf|VgDkL*|T-G3iz%E^#!8p;sJ%bv*HJx@$2OuC|t1n`lsW9V{-VbgKt*HH-2pJQnBfV1WYK8~Rqv)*BI9VaB8FAs3ma2`zy&BTU|F{_`kV{CY0in=Q{eXNEX^TTMZRyDI@`v9X<E8)Ce_&ghdxsiAYU5?nmERge;t$Sq|Tn(T(nM<A#kH3LWH$9Y5BXC{HaIz-N;PX}q;d4@?Mf;S<YiWY`HzWbYhaB@juu!E$^HXs$`cOEQf+R5BA<R53Y-4=77}K`Mp7V1azlrT6Hm16{=sx{HN(AmOBQ@l|9ARdWg{wyeSIz`*;&9Q3a}mK&C3!{3L6P$J0y-ABwZ;T&aw(<jasGC*qyDv+<>mGo_jrPg6XcEc@RCjZvctGc@vADJX6e?)FBNqGT4os6nyJ0YVgdu9KN-6<0*->OrUsIqV&j42DXATqoVy5MHbbdXlCem}|5{3t;KFeF1(Mn<op<C}bx~fn$%y>2jN67qS_~!9Mc&`trfL!ikB~Tq{vq;7Vw&V2IqHietBh2qzF1H!ArYb0hNZ%IAn-%Pm5Lc!M7#l}NMnnO;gtT7kVEb$5oLZq?B1&(`FenaJ0)dS0*R1$`>^cCf*NS3d<-9)g}_~WbP<TG85i-H3{aek`u-?lIkzqODwqOpyljwl6>E0@4#G<&ZVB%l$8}lC*aab?%MV4GN$m%j+NTG1C=*T$3Pia81bTKdK8Wd<ct)m4Zmm+KF}Rq~QsWrPMZUA1^{nMY?)Hv`Iw6W<Qr1~8aQ$|o*VH~wZ=*)bLLCQU`XscsIX^dLUv0X81Z#Lsydw@&`Xu}=T^p!Pw<QWCzH1OA7(*$%OSt?Yngl!su9ZAC;l)~YQqDe85iEiPp(w+&he#40<8l4+GnxAqm(HMJ$s^-7<?@p>#E^AA@uiW<u4<DUrac>t4{e~|8y)Dz#V`Xbj3I@)<x9r!Uif6$yE+9x6$rvbB@beP*NF6o?Q2IRh`dT6b@8<d_UjfGcBy#!_t1@VF1}U<RMMTeqC~}4+GaL;?h2%9lD!{XP7MU*p4mnlR+phjc^wFRkmW?!k!I*p9X&YXh-0*=b$M!H*heC$K2$}t9P-dzSA<o18S;9fxVaLfnzuWdBD{Lib@fEZ2~}FYmO-saBP6p^tJO_eqpuGLR-&i#BYNz^%1sfGQDY@G|M${+uK0=uwrz%kNzcTJOzpmL;Ljm%0bnRZ=JQujUyL=JIWu&hA@Sx6K&I_06rxhHT9(aCV>4LwFUwE8E?TFku!P^8PXnW^n$QiEcqJKc<(z?Ct4y7AsP0IjEG*8TFlC>oFe>X5u}qBUsAZhBp7RYt=l_2flfq(#zewn$b`#GX<l;qk&(h71y$$;}U*ZRhG3Ou|$r3Sc5VXtHXVkzT|FYoM_4-7&o8sv|#w-BW|DFSeWc?>*$}u)}n#a`o|FY3ECRzi!V96q~Gh`qzy9d9XwI5PGO9Wafrfg=cjw1gT8JH9%e@9RM)#B$xz5k*}@1OZcm;Fsh*ZgS`F9I}otGhfR1--x*Ic+m0Lq6y+2tcjwM1@B4;Kh*HmW|FHE2gbS$#A2o4E2yr6cgjvPgBV&#mW~%0+(?B45oSW$zlqha<Am+$r3~-p*tH_P-(j0E@O@!i*s1WaYm`YWj%M(tD>5E17zOMAJq@GAp2(W1>qDL%R|~B>A6`1n;A7Sr`6<@%24W|8vv^b5#j0-jj52-k^HEaO^KGl&NvK-{PoxgKqqd)<n{!r%@CL`0=gTH#(PxG3cE@NQ36|Z&>MbIANZt7z9qVcfmmw%*2Hs_4o(8d%u4Tg6cI2}MHVe^w3C(n5Du6HuawKmR02}j#j%w?RHm92eaW?Vj4$!+a^XS^E!_VTVE8ikAtfd<g)+)sFGkaXPegnQxwhAQ0H;+zBWMRi53fvdGgzghg8Eg3nwW|9P6}in?h4xq7Lm?t3fQ+b6+q=iOLy_uD8)m>sK9<?C`&zUs<x@fyxc+F>o)~b^iyMKZVumr3O%IXfF_7y*b*@CoQ(R3>t$i=&N=sRzbRtM93Q7>)lA``HpfK``~Ly=>kk^h#1h|#OjA!Cbo-OpvP-bIaPzw_ug!~SN{Mbw+vHi`eVfZ+?yMQC@3bhTvd}-u9SAJ{YZKOyj34Kul4w?+K*TV>!LkICdz?$g!KPpXkMS87pH?z12isZGXoDXFjlRt)PC<&G)S?IBpoOtR7Z$qQ=~+)}yCN~t2{Df1%TR(jGl{4A_8>42P$f7i_^IulUM5>mSx)eBFE1wixjSKiW3#cOxHXEa^(_a19eRYpZ0v;L8NxGpiSqmq(M`I38hYTmZcNg~@^T`?$$zI<fYpMO1cf6bV-|!Tv_lE`Lv5#-@zC~Z7-zQ<8UG_|qyy*?+yR@23Kmh{EW9F?y$H+6kEj6<HJ}7=y3uBiy>t%n{hNt4FTi*Ea-3_LeAoWK3jac*T9Lkx&rW$b(sbo#jK5Zqc|-!i<SZwY%oHlS7{k>SFR17IG@H?N)8re}AOe$w%dkdLU57n90IQ*3nH84(`bfMI5r+dYd_o<}s79$qCNL{nq#HpQJ~u~~0xkfrbC-83usEL9j+{GIiDI*Ug{D`Ev&4}B(~aUF0xRln%k&zf8&8tKP$Hmak`X%0H+w){Zqj`JW)U21Z9T?BQZD8opuEXHXFgk5an4PzNsq+OE>3-pG#6hqSl1MF5kNoDT5v4~H+0sOW&k0GOtD$7?-3R#9J$308GLH<0Jp%DcMfbgy99r6uS9#hRK2nKVi*Y}b9)QLg4S9nL=bi5!>%39@1S5M>ANd7-1?+`2OYuTd!p<#a3o19?2U^Z71cPZ&2!`ESe&j%!R!O`q;P@#?KS}X<AU$nv15a!u;`1QV4;0F=)xEPCe7;pT=HK!P=Fbl2Y0d*tz3VOH}?AUzd{83=>1vH70VaV14qRr1K^QFIRqmze5I9x?b@a$q`-R*k<=s|LJUWx1gL!^wV-?FCvg0S9cCy?ig_AzKb?*Go+z1#Igb4^r--rBU)DV7*^`tvH9iH*V(eBfGQveBHxq7$<`Lhyoc6&B&O<e?61I)tZl+Yv?O}qSnBWiw3bR{$890U%Fsc0Ud(p`#UQooOwI1V_Z)pn2QX`(W((vu?ofTX6y)Sh6<!-;Y_LgjfE#GD&zobnKbK5<SVsDY(M^jy7ARJpsF^F8k{hI6souS@`6}Qz2@!`B`!S2rCz#=Gnu_!u~3sd)t!jLC}Pt2R!g6cK<g;9b4Q~WuaLj0?Lh@EW}wL2l1x$u`YFIwSOv9X7}+FbWxiCS5pU%jb@^Ph2^>0W!-ht9O$;{I7!f3OlRnv4^u2Q!htG|S!L+F_jv6asr>%HY)w68+Mk<Q#@IK<VXr1<k@<gKlJ)l*$Py^7<^imWrDyAxi&z&0Emu0#tT}UKH6k#07-(Tpi9p7M9f@-+)0hzLFJcn9X;pC1<vKu~SK(W{&x!u$S{Ujb8_NDAz=BEiD`t_k#TJB>tXmkJYya?`gB5mFxhz!j%;Bn96z-ODS?P5Cir88Bmn&B+Rc_+@(h9n$otRdm(UbURIP~yd&`n(6~n#P1xl!lxNZq+YndvAg#>~c}fJK7@mogg9rH-n4BWj*8q81q~0rRGBG(JLIJbRha~50oh-$8si{p2f)1y&G9Ov7n!O7}-C%l5TwR{<CP}79^tSUpevMDkOGK7dj&n5PL4|4G!M9+l7_#d&ypA!)xpPtf+@`Yk7#Q`-gi#3s5`~X38f<^{Abme+DN7CMykuOUZ1EG#62kNhnco8KSB6j8go&D|wef6Ufnhd-{&SEPao|l#aOpt}FArt5Z1&*I@)aOuPbz6o`C*F=0A(mfh1j~zVuX5vsxDz+l|8kGclI0z9Rgc~gxjoFB?pq;aJ;-DF1QhJ^(>vm1tGUNYXR;ew9uc-SM^;^pxi1_oFNLlE>V;oXobSbgiK_MBq;!!+kXbm#0P-mq_-qi#<Xs-J26HT11H<G%dBF*WMvaS5yzo?b?}XpUzWU0Sozx&Z=4+>Awv6mWCu)aHFd8(Wt%@DAwYUB3tQqB%JS0IV%~5}jvHixE@*&^2`R*K8&i~k=|H7UfN3H*^H{(`)L!!7W~PUUZNLBqP6}T;7RD#oZ2I|gcM+r6wh12$Z{@Zduw}w(ra@LBw~M_JU8Fw<nr{KnQ`aO&Y2-@HUvC}dNq`&7A@&v7yYD6vE)_|LSa!|KsaNRzYbI^{XJx?=>lD`!t4JW$_p2u-g-i>>q>%|Fs~xrmlMV!<XgJMbm^qfB&VwrBsfa$njwo@>0(m7xmN|n%mor{2XKI1MtgvAg!X2YGy+&r}X<Ja6-^b90tcTz;iWy39_H8c$YH;Tyi6Jv;yfpTfU{$n&Ug#G%Z!kt1x-9+tmu-8z3rPeH!fPQy1P$z=N0p|4j?@{9@V>>e=BFP{2cBavk-{@1j-2-h^AFlSF<e;4a>=_0==M?8-&KUKaPVDcVQDP3j@VBS_ym+9-{=PaISU8hGuz6+$bU`4PU}lYralAi(YhbIyfL$B5XcI*&PTNOm<ll`I2P8Q&sS0;_`_h-ERw4_9kTdI3gM!6nrkZh=V<)rzHuac?Fb$ktXJ9CnsB0FwZ|d~Iw36R0h&rZz0FE9ac~KbzIik0!O%QU1H-6L|NqVNKVE*B0??vdy!Y*^y$j@ZYO3`}!kS`b`=G4&9_!WDZu8Nj6E|t<1fUUV$cRhavrE4&O+aj?ahH>Y)L4g{c9afD8unPAQb<+AlRJ}x`I~iTyNMjZ{6!W6iUn2Cs4j4nC?}!n(bbvkiqx!|oMUFObcdm9a~5S6g^+acU^pP|M>!1PT&Nk}1f+}3sd-t2a!uytQ+M9P!r68tAqh69hD-ze-^s_4MFuLp9Kqqp`hcZy9{2AV(Vs%P`Ub{p;>@pNps;gG2|LH_<^g1g*JoI_9{f2mept4h+ZP#x7xs~nH;Yrl`$h267$PA1_iA)Hbru^(XLPq$u$u(0|3eAPOwBOx;YrYuZGz|55fBPY!{Pbz{i2jTC&Gx1M+M|ooK&HOL3@4vW@Ru$($M#LlUdz{F;lt0z{-V*sJ2j`B*}m$w~tpYFN`y8eoO=;-uVUt%`qSqp^_pjkTcDN=#qw!I<T6@0oTcH?YOI}GNiwagv2P3-6(`B`tcd<n-HqX#6aM&axR~#mfk`-)g0Jo&_Y^o0iJb*T*U{Us+uc`zs{-(rvOI3?}u9;(+37oRh0+bnwUgIO9x(%rr$*c60!V;ba3!l`XUEl8YfjQ_7$0dv#uiW&X&6^yu-vzT6zd!Tn=0fE6Pmi_6iAD%ye6|<-6Q~kt!}rsZI-zH<D;2JgtJjh2zZnxLBS=jMxTBEbYe0z-};L#M)u+tYLk4B@m$Pv}3XO^lm->IZdzNC5bQ;jBpRl^WCdW(m{OX_=}d6HbHP{B1XIFFnOEg1OCXGc^c&Jb6Gwt3&se(i5?!!QI-PF3;M}fIzp%QMPz|814%5x?@(l*Sdm3Hi**}(w^NRNmOOm?m;N39Ib*P6SK73lYXXVvP#tKk4w9FcI{0NOey5z*#nA|3Lty9TxYsQcfE`{cQKz~9!%7f-k{ymivUr~!DN~_2S|Rv%HhfrqUd}8U7MT~#wh2*>agQvd3J)-iLG2Orx2^|(Ct|>mp%>a4SW4S2cMWmh(;UEYpeZGx5%eLrvDkd)98fJ7(j%0?&e|fW?bOml|C15RnxO8O{w6(}(vQfyW*&{uHfA*<B7L~-h$h9*NXG2%m8N9D!&hz$Km;Ok%->s-%>P(Un9=#wvV<k%Nii9rIwcTUPQ2S__?!BY|E)__b^ig$<u8(9p*?!1F+Xdt2O!2QU$Wa%5*VLnX_2omnPe$i&pjdJ_WlnKZNRGqLzO3&?T!3sYMC#R2LS_8=35r<JvLJ>GM-9Ye606uK|}E-K<C5qk@i$h=QW<iE@W4S^mkw56Zlo{aP1*Wn-)3|ofO$O@JaBW4s1kxaX<D$6x6w&I!bjv($D+R^UlW~8K2w0M?~u<<-V|fFw(HC$r@@pqg4n+q>-X+;o^-c0x(|i=qza_RVeU8>#~CzMLeev3jlb*_AIWE6D45oX;pS}0H&>O;uI*`R>4@x&4+2x_m)$bxJs>X2HHQK@!<L50uA>FHPOG0ph{So)y6%$6_JyMKVW!)!tnO&7^v@v3~;WMYhonKwOI%9A}9qRgu|^&0#zO@*KNZXT#wm-)g;vKWq0JL7<zw)O!UFK3RGmle^WEBj>&s4H2^E`(x5QOnR^vqW0C}Du%X#S!q>_k;F{bSN1l#umliAtZQx&|oL7WHBB4^UKyoXdndlv;M>>j33gVx5dcD=X*c7u)OS?eSS|GIn!O5m)xb5Zy6N(lxQ{(6Ueow^ruEwfX1%eTEtJI|c;z#L;qs?u*Xg^7H!TXbzx`tQZEZSR?)<Xy@LtgV3Ia}1_Y%a>wOw7BC`oj$D3ih1p=6SWF((-R>4+DlzThk;?c#vefy2e-2qi=BlHT0!W8jt>lRN`pMbkt9~^=LEIuEB4LKrb_wTCp46%!Do!amr*H)B-|yy3kdDnufFgM7&e0g+d2Ps5*_xWuoe<?WH~}Ow5x8jH)2Q@Ym{GG)-S;$9T7k8nTVlES8lXy}W{+=MZG+=;k)`vWJ4Evo{h%L6I${6hVd$joIJHN)Ksd_9R$V&Ur$b$luZId>TzB6XAL2w32FMwRc;13EY<S42njDi&ONeD8WX4^s}HmC*6g&vNbpdDkJ)v!4?~OqJ}dS(GjRZ(`<TK-ruKqB$<!6ndLQ(k5*ZmCWK=*w^hi5(o6fMz4R%z7o9>>^<u)5@~2-CpCHOcSVH2d6u6=QfBXH<wcW=w6)&DoXQLR#+06bO0W3c^^-%XtX1U69WCnnoQVDPPkuzH44M?@Y+`8&$WK3)uTq_m`eD$G%vOckPI?Ojb0m02G2=gzl0A@4RHJ78x5m36W7lS~({bzm%!B~1<5>^nlNeG=X;>WN)%PmoX#bA2uYzRt`nW2rdz@O{R?Xc9u*So#w?6SEIxZsx`Jg>#B5JBNN(|i!AcI?K8Yc4Fvf31QIs#iR-Du$Wo?Bf3PBt!`>bhJNA9%~_;?19BX`C9WZhHn)@k;vXv?yeot`LEQm^Aj;Edh9Wru$7b+@hc*hj@Wt%7dIZcAHzCLH|i~ypSA0)I0c-fDbOxD8H=z*&;AF=q%x_+_8jnsaOcTM5jjts!j(8_W^memPLme&h(Fi^u3!ewbHT<wi@@iAgzY-<<ui(0G~hyI->Ahb)>&EKrrESJqB`y<Y+e5ex#+FV+U{^0bJV|Jdx6Mx*(vJidb69xQW^lQFG4O@Mn>xKuVS_LxKe238!0q5l}Z^GQ9K|LlEDpM>4T=k1?Ka#*r|DmGhX&DN1V;9?6yBsoq=;IH*g`XF_hg{qzJ_|BWc%2`VUNjoI?3LW%5|wdhCx>xV6N&_f*{eZ}e&L7J|%oWk=~7rc&rH9qelxdbp9PEgXu78E7EB@pQ0&?avXLt5XY;P-}<H<SoyjS`KgA#oJ4wi(j=+VP9C%RPHURmW8aXSz|R=Lxir-;^CiW(8>*R;gy%Dg#o<s-v(t=m{90cWY?Lba}1m3@Oj%F!<qjZTuSp=hGUVh05b#wxK`Ds&R{Z^G5<|>;Lrg#gPOCXvISfASZQNr2dWe-7&ruVL61Wn1WV7jEdd7-ULxs9c+jkazXbCDwr=%Z;!8J+g-qEcTS@eZ6Du|OpoGAYk;n0Iio8H<aO{L;+;$Z5F}Aigc#r(Rqw3-EGXDQpopt}v!NBvEQIN$$>vYzEnPId3XRElmdWgsrTT+EA@W`YmB~K2Gw}1o$<WR}+uCnxAHhX{co^!CdJq%^76Yzq=L55vyG_*-Uv)5D_24_MQ(II`rq;OuV@Rf5${HD{Sw^H8N?j=+A7RcRqu=d2ulVw-+9iP91jW&3u)FOC=^q+7+&MAb!uWWo53U)*t0pX`{3eTx?+3q}UO6gwQ)Q#vb*mEM_GdSu|vm?}apLl4h2TcZLh`D*YFh(b4nnV^l_P*5*TLx2bas&k$(0mlt6rWar-y7!KQSFY5_*klv%c+a13+`cI_IuV08KDD@)y9*M=97SfQzQ7l<*yFH9Hut_$~CfrElFBjCy3)}8AbDgp<=`M4gw5%8T9R<?rqKd1^ajFcTXG5ticxG{^Q00_I1WGJ^&<t-|}8(Znn!lV&UC&D@=+5{3cOHpv7Nv42u%drKDYzSFtk%PiP<p2M_B>KR?XfA*43-iGnz}5EDe){5>&H+-HmB#kSCU{MPEI>&0K@Uff5^?gz+T8_A?P_f8vJcr}<ntgrfm&8Pyu>#aj-E}X)b_CUyo;E>vezEN>!t_;M_6%kDJ^A$l$`5T$#Z-%2+W-PLJ>vvnh^h@7-jA1Z2>Uj6gihc%j;aIhdL9dU_v5WG>mx0+ZJ#`0+0Gh8lWY7Zu@fJXYuW~iyP&&@H?kB2&DZkLy1NbV~Ab(P7#jl9qw(^2|5z>4E(Yvh#og^P2jPZsLu@+opp`;rv^VFtu1-a=u0t71h$>Viu!Tx$Cu;JV45nk61?$vlAHPOT(=*ThTy>=M3o^v$9v|$EGQF8-M&+#mbSz^%(&q>Y;Gqxi{a@bJuo_KAhCT$68lL{kFw;m3GwT^0d{pL2|27t{|V`Lm!I>iuU4K|KWT)rD!?na|Wzp>znF&Yj&<|f13!6x^op5q@lC57c7o0nS|zD|#cMfER&UL4dtTG#;YF{b-ngJ)hDa?rGUD06qE9*kdS*e_^j37-cC`Nux20(~1|1+g|(Vm6<mP|b5Z!aNQs*vd?S+BxS=I6a0Rm`gy*T)}J#|B$N!afxT^gi=av?DN5q|H+)V|AsVdHBI6!WX);^?}C*<RNGf?9`a4|aH>z5w;ROgBb?p^wuFSNe|0X+cl*5bG7Ge(4KHe3!#n6s9Vmm;x)=AdSa^dccC$D>W~V$piLee$1WovR`zkHxl?jh=|A<yh_5B@^tRHz>!4}VGp9I1GEgJHhlIM1)3>6g{S}ZdAyqpGiH9Vv}t+?O?yvp(e(^buzTDo=A7$x3uq9sF(C+&*4u1Hr*9_9LulYk=_@ldX;$1c%scH1g7y2dLzA^+ZI?d91UZ6{~C=LDENvFGL_=g80Rpb$EY*~U#*@tt?0B*frQf6RA$43DKttL|LMNa_D2^1WI!Ifxtz<%^;!P+UKKzl64jc6;?u^2$iMKY%0qpXBbj%fOrX>_y{4*=Txe)l2`~oAz|swCM`OaMr86q&7(+Ovcoc>#*}+CTj*nlS;h=iP|-DdtY}_NDCu(T!BrnRtKaYhps*g)Ut3-^DLs71J!V{;HH76^<+l^&LWh9rrOYcQEYZ~Qv~d4^x-vpc5U686SlYdS)$bcb}TR{P6NU04PC@>>Ak`#(`F#HYZ;PbPE>*0q{ncHC5$11u<w=4O2O0kjKXg>x2@q!m?FZ8o^tRD$Y&F>qiYbwbRCXo_NC(CK85QeN!`dXD4r6YD~IuB=f$~Z4)EO5kw{LsR`ATusPe%E1A@FrcSYoF@Pr3invuE#L2@TEy?iEeFdN>d?g?t3{JJogX;5m3uoI=q0kwe)m9BwruDJ0+XX2ZG4#U@2g;-VB6p(iZ;oK=F>SZVD%QC1WXB8R_(zl{`i$iIi0lDLB*NC4@CGY}$dHYX1X$1SRMz4b(+)mfsr1Hf|#Y@_~L%aJ97oJqCLPW}fw3rbxP6l8&t2*jnEPNJx*hrnG!=i_hHEiQ=W|ikURdgrcgRLgwr}~Dr#Jx#yu!5ZqsVNQ~sPhc-!Z5*>!Sbs^%~81-CKo%M51txOrg^qznRMT~n_6EVUHrSw@>jwPhB(v{hl%i&^>!E{=#cNP#7SQp#*)0h%)F#LMM>h=*@nvJ7uF}ae{SkglCL0VSR$SLLam@ZcR+itK(trVjYnJ{=Krh-ZSNBW`RsHPd$b#{!cDpLaawI~TAPUwIA$y!3HiH}2_=z<?gxov_4T36oMb5=Ik~$FH^fQzUGk1ocwI}jkW5WP!XuRpwV#K_a~Kh@Av}Z@L5b1cBJFiC@6s~%#_7k%)E}bFQwvL;vbH9n9L8bhk-q4gCv`h>%8o=fkM+k%dx-H&CNU4nfj$&&3TPID_KjCTda<7h2Q&jKP812LcmM@DsQ&gUr@ms%At2-#-C1)hkB~5t{lyXaM7P5YQ(ULXn<3c4cUrWddGI7%=HHFKpC#<}v%Dh<fn{49G2h%243@mQbH|7`&Xnf1!WN=A7ch7Id1n#8EUVOeJ%p0@;t?$n6y8sF@?{bo&SeQd271v%{$Moqw@}2OuLcBbFXbpWrQZm#=e3;WimhuGbZaDt*K|$$@p@sX*0CS$c$j%~GQdd;h=YdJ9G|{tLd{V>&6OQ<*W7}zjx#hGR*(92^b59w^q{x@)TT|C_1+c4S0FO47lg{p^8cxqT=u`w%msAvPh9ggmHU~vt^#74@9!zKq7MZMh0E!uZo0e$q7^%z;>qO?B4bG|f?mtlY{NAo<!+b0v#P(^f{7!;=S<=XMH5P#70#}<qJpHSUm(Codf-51Mgie$uS^=4Zia{yci++kR^*6R7|P&r$G;YH`Cfr!Dx|v){-4wTC(YKwjq#G!R9P2v@jmf96Z}iB8?`eLkoWyFj1H1G*?DkodtTgHDAEghww}9n*f~tStUZSmI73;<pE`nyIi1bSn&(jF=p1^)W;8ccWSIUQ*EGiUVQ2%bFPvQfC83?CxUii|EIB=Xo_=I_v9BYeJ7XkcP4rA24J;getURd%FiX$(F}xyf4>Ib?5Xn!sc|2{(kh%?j9%kFrHNJ*&-v}2vG0E=~gO^f2F{uE4@C_*cVmpo_;9uPHt$(NR`xm#lS+WRy01bcPU>_yO_DyDAULcZ53RSXL-Z0W{{RaWm6#-gG%ndIvb92Cxf)QO97~$XdvEFWdRoC8oQ`05?nyK+TMUaRHNs>}FDN~YsqtH-+;1bdR&j8W@CZA8@&*$@@Go!`;g-*w$J?DXZ8@#ad?6yjZN+@$NL!n6|lrnASnK(3-^7eYqB_8J^qRU#bNp&oYGA>5xgSxG9@2q<6sn(-P!Z>;Mx$XGZJwmQT;~jU?=jr;i>ipObUQbnJOd#lE=uy`6=@pwOkJ2&H3vc5co4tMBPoAV=)oglOELF_wJ^K?F8n!WxKc#~Ln#rTg-mLM(wH+Q*C`LaT@ly*yT|fY3=#Tw!Ys9E{^>h2%9h62$UZJ8hAn~*gb_C1W1T;TQkZ|tVHd3l_qPeh_CN~|i%4?QYu6eY&c4t04Rc4rVZGWiyM<I*Ws$z>;)U}#jSoN-|H}&e(zX<+FM78csbYb0%Rh5->3U}oH$50^oamWb5h(r)t-K;OnZ{KxM)`WDcV;ZyGvid;OxNrKHZJ+$&)?SPHB&}44Ioz@7mrst`)+XiQR&SIgo8o$X6=o%^m{tQ@DNpo}c<k4NRP4zb@X!E_Xz;E7t7Zcq3spvQ`ba=DJd-tjdPHR80dvgd$;gCO8%(~ZPm*Yp4)8SzB&%3+t{?^!;~Icf*lnmp6tuX!u&@gQOe>lucY-0iD`SicD|=g*=X8I7;LaI9Brr?Y=Kd3mofTy!<*aU2$%Ils-NC=aIe7k*$9T9-kXi`>(U15MgvP66iw%lKN1_faEptxz^L77mKL4K>5`{L~nD}t`({V=<(ELa99`;ND&F^}I@PhO`7sdmte`hgEt8doiK(Ojdf@C%w1WCTu*>PKomm#=$o>#qk<j51>_-F3z?X~trtNPWP--+BIQyV|v!4(&7)jJg;mqEe-?fCF2xE)>aeKQ$dZ6S=lwX<uHnGPpwW}8)Jty&AKcu6jOE(0qv+LDBJf8^j+tE_cuvID(RpXB{~8`H6_x#3@i6~ER12BT$lZyJTYZT!^cw<YxWN0c*Q>QTyI_BY~xd`<rvGNl~GLXKxfN|V==KM)8%PtWaUGE!nzLdNian>^tjHZ~v)a|AS&*UGxENo~_HNR~~ii)x9_swvx}ykaYbdUwnB{&-EyibT?yR8!_K;{bgz+h~5^<2M0W&y0<%#5k%s0swO`02m@95{d)@aYUR(QJnmL?o#mzL$ZSiQy8NLm~by(KIrC9_Z>bu?3buU<Ig}(H3mE(Z_p`HoL&b;@^$S8yZWXpaIW)AxXt(oGj8(Waoe4oooifMT#c`{L+;qJ<fq6~&}X-+uL$#>>{H!eg%s0Mt1z;H0YrXf1dD`lkxnU30G2Pgp3E$OasZh8j6$Ilt))<|c^HL9g2PzQ=C#uMHa&+;fKWS4u>5i;cF!{7yTiE=J{ZOQ{+J=WJ<fn>qPkG41?fthVc_7TV%u>rQRboF*F&jN!Qk(>ZE(oIuR}e7_|C9{BI*xk0vytOio|#=Y-K`jBwHJMDr+hzQX4^UdgZx^vX$#aSFbs&e_lZ-G)GG6AkLm%?wM;Nh1rA<meSk2grs+d<`!}-CBvttl_+7s@JAnbc7x@)O7CG2(_)*2+_#&EVim+lvPw0+lZ3$fdp$jAL(nMoOZ#~+5J0b<s`S3g^Ur6+N(77-lkCJrmvJtM0Snh1+RT4^3Ke2DlyO$hnW-2R3N<QR({`RZmfw4*xUzf8On7BB*}e#Tp;TbhZt-L@iAWDz;T20@|0nlp`sDWJ(rfd`Seb}APtp|>cHZha$1cOX4><cwp4puKOm4va_2brxF667cbyVcj++V@Z<<d>a9e+f9Km$ygM%$5SB54HrscWSNL&bE6(Y!a62+I|F?o}FnQSH(swZFcnY4Nv#wbTxA%g*odKFl=G2U+5zZlkG&i|RSqz_+Nz%+5_UOY!A+NNR{{9-CyL`^!k&E)SJ1Km3w?NL?MOmF8Q^G~P0cfcx)F+-^_t?7s*~r6Pw38AybtPf~|EI4)AS;Hh}`gCU`QJ;SQud~Exz78?)c$1y|lSI>82)=+?~eM*24Jx<6QMEJ7!Qw%98a}R<9`<Gk>Db6LJx(FgY^a;<}lh|Sm@mQ&eqw_SYIt9BA0XHoRI7$qKrB&<#wXN5aqi|1%O)n39#yo{B8EF<$Bp$#eC=cVR@|nP{3M`X2dXzOGtW#n-foVcfb(9R=-_X~m0|n4Re9GcmZv(9!z-sRjtCGq;)XKmAV$Kq!w4ys1{319d3aa(Bm{OqYbAhTLO83;k0C=#Av~QLqpH4TIG-eImcr=F&*m(f8H<dz=<X3%Ic0DQqdM+Q_71b}J-nT5bZ9#R7u%?)ujjGp}xFPG0&{2zARfWx)Q|G);b)shvoz|{@YB0{3`vf0;vZWKa)vzAajQA#_h0VvmJpolY9-<Z@$AZ2PcyI##A_PoamD21?3rQ?S-=Z*dAaE*A>Fp^AE$=xogk$DgctGQ33A<2<G~yDl15oxt2}F$sTOO6H7$*LMjt4A-b2}WRZ*eqPM%*p-HJwR``G1rQ4byr@;=&7tmGC5w3}~{#3WQvyL;`E~jt%B)oT~o$nAb7RwU3irD(Z@;vlfX<<sG(w!QA+Ab5u)^XyYN_<D`q980ilZ^nvsVH>HgT9fYU)L0C+pGE#pB4k36yzJ_)Xgkvd&;nVYcWRNhjNO6UnwDUlt@IY<-_DQCkEGiUyNI1deTyZQ~jU=^xFUl(&1V<X9o8aBP!0Z{|fN|Xf#(`)JFW<HR&}9vRF@G-U>tp+jvAU^`colS<pA;ngZjbApJA-=0+qED~(V+bNB;GQY;aopy{h|(DCLDt|N=KlXjL(W3x<_(vnBg~|p}yZywUR{(^(3;X!?nRX(qQ$i1+(4lG6^EM@B5mjF3gK1RvzRawwxLvS<aFj9HgxkVmX^}B~j2wQu$+-Jbk1-I`Ak%%!wFOn<X4iDL^tzbMS7PIYlKVMvrF+tgHe)cOj0{c*gG^E$kfdbC|4y^M87al$fOZ2*IKkqY>5ZF5zy+ToNGNU&n|;&~5b-gCp4Wd9eza6HG!J-s=V#ojAxpt8UaNoDw9-0liMu26G7R(2?6f&)Y3_yWfM|k#R!6b|%%G0Y&2I^qJU(TkqnPE49J}>!-feCitdu+3k?dTjBVAc(!#P(_O!Ux@#(IErn8-{x$ucj#{}R%~g{Z!0>^iLoOCDoQj<w-IflGa$x~X*03}Onoxp6;k1*~L!*0w-7GRtwNbm7zXR*$+ZzQUyk;J`G2Z-6>yWXWo#o@9zNb7I<=UsAS94EH2pK=y=}&6pS&37BjuO5m<YAP3At^7|>3VFn#qk5wgsKn>$jxuHojDQ-cw${Nc1!?DFx)`T7}K;6(~dk1Ptx2Dgz8cPn3@i<e{2=!W<wXz9q7Ie0nNU)#;HPyr<R|QHjnP)d#6dARXF{+e!qBJ#95XF!z;(GnTTISO|b7<^}NkY&XX&}?5Wl=<>Cx|_`!bR6$V*Lu1}o8^@V|2$uK4q(QX-8PVuY?kmzzy|Gs2!EtfJQE&{$oK;ChijJr)kd@#m0JVd_8j;qO2EP&LvVtZp)BB&~s4)URJG)llKAKt_x{z&W}wVmU-Dw7*_(t?EYg6sf681ve+It31>8KiA;V;9HCC{JM{8NDjw;H&Qp%?9e6gbx_8O7w_8GI+E|FQ~GxLr`Dd<a7seKp$l9mab_;=+f-Tqq6Pu90*P1&Gy@Of5FQRtf_u)LJiO2phuWvpbSrpqa7d@ljCCM3KP24GybmazG~#XbHa0M!>C^jeZ!xi)BTe*vD~tjv9r68wM`O~grt27v5T(%)90lNYIR;g)r#TPgRymmTH#`Do%#?(mUH@PXfk~MgJLl9hOKFW=xTNY#$PlrhudO)$5Ai-3>^L7wXT_ZwO>uO69cZX4Q;b+nQxKEgv!n(H|GH2eIZRtAh?LKVlER(#Vot=dU9}06>;j=T0x)~JF9%<&D_H$I|TIehl^$Q$?3&>z2;8b1I+{4%bF4xc3BLS2A79o!oABC%GsiXkXz(Auu|YmxP&$O-XM1fER<hVK~Jus5*pm1P82jMhH6!{i9rP+sZVsNPTBkJa?Td91=U}swS;qVfq$k^seDz=&5WK6Cjc2K^9CCT@i!2766R6iKLsBPW?$i1)^}!k+C%CPb_#Edi!}BahW{(`|IkjrMclCV65T9axnC}B!|zwbm_MXOeJ?>Sk0t)Uiq-ojI$_R~Sfk*Xi-3d#PD8xQ8G~CXUS`L}1d~IWdzOo;cZx09wvq+bU7d>q`@1p|XOH<wjG==g<G^s!?T(^ka$t~^8k|O?i+97xE-~uF3=hsxm>Cg*GtPFiRS}NCl9=@y)x?w(TC$?Yhzn?>9~zFH<83H~GzX^}!)c`KwEV^sJ<b#9RHV{a<`vQR;h<A3*m8vEMEQoz{PIT6-7t^Q2J>}U0<9e1$o#!!cIa83+kyO2g(o^Vkhy@3I|c#8^Y9)Nekt3(vS(ZbX2`pMA>#<&`0figFzdkHl3fevA-8J;xUvd(cc?T;Z^SN?`m7hRQ3bdomn<iY2A3I*J>^Q?FqP{17KT9$?DFe$F}cI?wQ~9sZx1lJ@~LK|um$8G!{xUUS9XZ`etS~CFq2_GpM&D)LyA8P(%?2TJA`9$%gFZ>wz{QqL8Euto|xw7(bJ~{=MPn9?nn=<v(2QBzPU=&VJ}dIvrfop{v}(+Cp{i$3ltM{sWv+iV9r1w$EPbSmuT?LlmuoZZ3j(kzAK5?5l%|?_uz2Aj;cPB->PgAat9w2zBY^B=;aCpAZI%;4Kw~+{qf$g|J2%@2Niq))PIoiWKe_Ii0`l^KKE+fSSv7$$vZ){mmY8cb|1#ec`)!ihU-CvTrPC5T!bx};<Qt7P}_~N7!Rd!h8~IRmoDMkL^N8qh|OAw;Pb^_kHfQu=VbF|*L(gHQNo&+vTjcV-Ered;dpF5-c4nWkqdqf^E@kO*6lF=RH%P;91lt`Pg|vPIU`E`Xn&CqROV43Lw%!?tL6|TU8;2gE#(u<RRU;@B$Bw|!-ccgc3Y~xMvC=^7E6EhLn`j<_g4>us$C)O`3|>-3QhGL42h$O#cgJ-azx)@3nkeP3C%pq8jfw89^7&-0M|)ME!J!a%x5>O9x(#mI@6wO-w9F0=zX)aR1DX<Eh`20`=+!nqzlSf1d~7<gO?P3C8hv*#BZtY0}9E9Q|exDv%%T0JkS`${ckl{1>4=QtoGysdxWgyk~FPt8><Cd#%#(7H^My903_gJZmO6@PK=AkcDaZdL^OaBv=R{|zD+-*q+<q+ReDGW@V#n=_nmM6o|r{YDxBeMm3sI$2QyV$4HBiEPNVsIUQ7q~;XJ<Y|IVc6mE=On&r^2Me8`$Uw+k*G4?)x|p?ud%XnyrK!*8E2QGW%!XG8>Y9?XdS@$R5PO?-000GL=eR~TM18@9a|jQ8~I>3+-I4+&E0>Jq(J&#Ju+z)hHHPml4JGO43eq)?>}`V48vW(Emtf8;~cWAza4)NKgg%E=;rG9(?Z5Mm7yki}A1YWvuS3ho0qpYm#Q!e;3JluojVZs-)AxQ*mKwAVE_h<>38=_|A#?S#_1I1@jXo^J2LRh@c2rrO93J6`!G=ma=}Q@G>t>QKdjsI8S)?&|XC+8wKU{R|*O63Mru#|tK*a@;lBb`$OO0Fw2>%YrX&ABTAQB;^RQCkWxC=dZk*?(YyfxtgNY(7>T8!J|Lu5nNW|AAI!m9f$H8R?CnPGhUT@Y4U2CCEnU|Gi`_^x&nt+MfbFukk*&T5Lp9z{L02OFO4f@Qt+w7Fm{5gJIHsC(3~c&QT*;SGYnIQs?o_D^$Y+_f1#?Q5mCbjrM(rF=9Q4+MG9MS80^qm>JfsqHyM5-+P_`wZ6CG;ZA3){wMCG|DNqWq1W}p1JkoO%8Vq=m=)_adzc%M8L(<dD0V3g8HzI8?54=sp0;>k6zhK0JDko!`#voY-Bkjgav9v4UE*@VTf*b*ab5sZQ79%E-$k=cxJbZqoEvdH7zp7P{Ub{sV@G3Y?A~_SiCK;EP6C%Bvm8wujbdK*ItTU!T0Ql5FGZk?wh{5zhKXFrukw!Oyb8c-6J$A<<hG<DZ0d*Ld3Slt-@`O!xrD#Ckt&nRixTVwv05-PVJd&0E*@ot3Yty;R8_qW`AMewt(3HhA9;S|Kq+A3)h8EYs!QLqi=0@2BaUWn?1A)J0Lj`_S_fe9A$~c=*v5opz4}27P@<w+<hB%E^!+|k6J{Ap!7Wr-T{}Udjo)zOgh_xUjrX=2ihh>-<UYpELyj7lDK&LgCnrUZ{OyLayuCeW7#gX`OKTK>{-?76O1|EK@)df2|QMZgJ-D~9xtE(^%^#RLxy8jdC;X`BDFpF;jZuPZI5W_E*1(sPfL~`a5wE%|sCk9lC6D2_Ml+b7Uqn%HdQG?0DsRA6#fHBW$wZ&K|XVFB<*bYUBa=9sFt(WqrVE4>)W5ae>yw)bZjM2(IHGITaRi<?(tg(&9`xqqjZ(&oX`Cf95BSo<5aG}A!VH4W>LzosC=Z3Hpd-;+QmP-kh6>#`%H-_;JD||LR=YY1uSv7!V)?P5qs5V@VI+VR-XcYPd&uW~HYm2~!_|hHRtldOq+?T}{u;9)@!j)6iOFIsUkqqzY>uenNVvaWOF~Ys1l=)w#KiUhmJO}@OsCWplax2e8H83Sq>M-neJ=$y-7ckLVs$<<=Sl9zyM-U9C`GZ_iUo+%AGoW<s^5P#z6P*hv*zFFJsUppK-0>`GutBm_q**+HY#gfe4+F|{vwH`uPldiLJDAi{2ek<WxSFTH0XV+#13hb0DAsuFYgGUmx71z~Il*Sodl_9qOiLWffdzgu|1zOQ0^;ylP-^w_tZ9*=r<HOetOGP#*whQ=hS`V$KB9F$B@74`2@`c|$ptV^7MqS&l69tdRAnfUsGdlGUlp-e#S_W+0eg)M^w?$?LT(eXjJn5&qk&BW;bgy%P1~x5-ynRU)#8C3u{(#OM}c16Ds0Kk)}5r8Dhb7VVMM5Sga9PRrcDK1ZJjYUjSRiS>2HAo$_^Hq{Qi*UbGa(SnbGOY{Jl%T4$_HieM?xHk`Of1H6TCRz7NBy=L7m`o$CIi?2tfYmQk=)oa+QmyS6&0XKW&kjcYJc#>%6P;dLT_KkEnSQ3+v4fd-e5c)&?nsnAH<a7VIc3Lw$K__#5L^Zqi@5c{dLe7WQj`xD)9dYmQU@M{!8_GWy4s9$YBj}Um?rCC6y-8JGwS^p_Dn3VzXcFspcKBg5g3*x`}7@XqyAU!g;xneJVmGv<c(;kY_!(c|Xv^tk>LL{>=pv+QLZneG^34VS=rVlC(TL`^GD>n&dDQjtd6&(Z+!)qD9OmP}gpvgvH)|GL9K@Ori-UxzXy>KYk{y~&-ZwF9u3m>{s7q)TQm}Z1cRE4<w8bJu@)2YWb?FnjP;r&#O%g-t@O|*dM^sdKmd<?Tw!vFUuqB<!^K`2UN2AY0*cRQ83a_l$+%R@xR6MTqW<mC=|pEuLHRdZw-{VkXOPej^?kJbU<K?ooHXE~w1G&Q7d1*71QmMD3XQIzeZvX?8Ev{8lvidIR$_-&^J6Jmjafc$d&Sp^-@Y9`2oQ%OLBf~57kJnhR6(HDRQlI(b3qHqx(=Z$9&^Ht=zML|YlLwN}sOs^#8B-GQaDK9eubv44C@kj8mPV^8DN(wl$y8j2_(P38IR=lY}R8_a+HVA!$?(&$j7Vg&rz%%ZfhiEh3kqcgPqarw=SPbPrE}c4r<AEiyx$o#6rvubNavybGOo{PBO$%4%f{&$3tjgYZ4<aC}?Td-<>jwY9+@N61L7Tk4?gveXr#odxt9#>lo>O3F0C#8xI+H%Ar^euto_nLT^C>}$%BIi)#>k`mPtq-Cp!<%8)hx4ukpY+=fi6x_1H7d@6C|cwEm6d?LB@m`E}Ltm(ojeUZsWX^c?Glz?gAeZbnpatREu!I#cmCdt5kBZZX=70xWDiF=)v))y`A>L?3mrM8Ai>m2fjjg(+u1T-xal$8HI%LJ&xg_);{AN;RoP&FIdv5khr3td!$;x_F1W+Txd*GBcAb^n+>Q}5$~xK|9U8rec51r4|WX0ZQ3SUUs>&*>`}{h6ESCaT5l+MW#Yh41k{~pJ9@I7Hr(MO4H}*BFnP8a^TQ&u^mzwsZ)8Z<b3||o@odeI=jNkd1yhS81eSJh1t!GF7l7qs--bhpBm69-bD0(|0#!(FU65W7^+TOOa05~bP{K0eVB%IQ%$$ClPJ`sS{M2AU62FUxx}j2epF=n%;1DyfTsGl5&_|ep!nBr#`Fq=5`;;$hd%Kmk*&64A-m>UBiH}f#OfuZn5~jKueTAA`Vr5vN7Vh0+I^1#63v^UVQ_CeAxSgQ)Ffe-$&VoN04Io^e^t1KXTtS@H!fQO%ngfCi2$FgXWKbw|KBqW82?M^<l+w16B6w}W(^-DLa52GI?2s!qJc&?809xJ%M8MLR%#(G3PhU$^G_$Me%)+%#$XjLL=n@dBGt<)GPsFD%Io%{aHjhIO24=Jj+^DTh#xsM)!0o+VsM*~oJ|<uI9`M+A6y|cH$L4+r_JJ}_5t7tqx%x%T5cE6Zi_)muQ|Bz*Ri_M?W*MVJ9oYbt&(6|5HU=?QpyFL@%T~y80IL*7^~+kP>;CZGHP{(ZEy0jBlU=fO@VC)Fu|!X`^X>ngT|5yz-MbqeriHl#esl?}p-8|ZR7gi@{hqZ>C5&A-c?dFt&gnmnh&6jx_a^q0g$H2+>}JVmMz9Ox9PpyU+7+&aPzPO8kB>;JoW?fCFhdwzZ*WtFap0Fa=LZB>f^U#<s=^J6yN@btC5E%9+uZ#S>Jlj(o;HC>x{8w=Vn#S)m&<}<64y=Tt&1TT$!ORK)&~kx1)1J-lP~!Gr5NOOJ~)GhWjq`~AMCCH!i7q2*k>G90qw%kyf9Vz#rw{WoSyVzUm~^&7AysTX_EH$5FY)Hb=c>LO`@>;?yp>xIRz_*eoHYUnVU-;$?eriZxo^z78~8-&}MI@yvr+I9ZaC@d#?vf1H$JiNkEkfEU(E-E77E-@F<h;btTj6XSc=8HV|@?8Q*1YEbdM?JN7<qDS7g=4(q^5%`IU4C1&e;wb!R$OGAAyQQE(jvm3#_%x8W*VDBY%=q2{-uDH_D=kH2}TURiT%8SO72PMW6|2gGM1Z_Rt4@_MUmdwwlj_1&?`$?cN$8W)}uq?eaQTqKmdzl|fYcTUhV;47-#wmn`VPaRsv}1LUGEm6juvY?syn4jTUznVTnfsQvOVWE$kQsI?Umd8VG4unymY!~2u{mjd(jEw_&wJ(a{}N6miBPAYkmhjD_9bXVd}YHj=>{E%ciBs}u&qXD+@3^1&9gNqI%hfP#t{u9jn+YPY(z^F<oeChNq*f0R;GiLXE)aio$;?hJNj)HF}QiiK|n^IvEtNZr6>ef?}ghHX`1%0U(B--#3erdlTAPYaCP?&AdLGk81WO4y)f0qXo>0M$s2r8zAmdOTD}QnWeflSs<R6=0sUOgj<_;`6=G6ox}$fyFO`k#15zQJFYm-fn!*DH1j!z_0|&`>*5QuS(!TV_f!~H4$@MH9n3;zUYT!0t!b1NWn;byynPdn`u{$?<no96!Bczkah5{)q6?!5L;t|)qGVS5C0V^PVr%cvY{d@6RH9*l;LveFtu6aU17n?~rK-)m&QY})c4+C~(90bLj1(?bH7Dc`H9y?2aC}ZQ^Xtk-;sFzdGt+RZ{N23$!c;%|TKtWP5*-NEQJaip59%d_aJAVuThoe{3gw4H^zzrNkSvK^Umd$t<!st>V7Fz6EBT0Itbj|;s?IUfH{VlWy02TtV+COHxWL0!wvQmk*j0ZS^hTVoLDnm4g6_yyLOyh+$+Qc^}eI?Ta*1#@<OP1+mFka+fsZ(w5Dm^rvTZPGLqF{MKpaa3cvmx$`iXsFQF!)*EnoPLXm)F99)?VZ6T=L)Vd4QtUO~pwy^f+W;HBfH{^Q8l|wHt=<4kP)>Ij~9f8H1_J_TL9at2PFQX;h}3z7Lw_%D|I4^$Dhs-{leWRwCVAh5UVp01HsB>=)o7;d0?8r8RLBhV0RzGufo%QT6|E0#RpxFzRMKpM(aCOmh%DSn6LU#zkW?RW=DafeD7pCw$TTBG3@=f3<#Xbk0Ruc-FQZI;gQFUZfa3-HuGV^C1~XSLCg*C&llVPdcXls!hcuX7g+pgf&Lk6=I6QC{A9lBsK$|Y*vovGa3r%5N0e4I$u?{I0uq?-+@%oDkJG-m~T9~6gn!_)}_InOV2bEv(%fooq-cmI-hgmC%m6)%<LFku25|J%q6I2cKRFV_93ykGkk`ZK{FS8@l-W<>vfpgC#s+_1Vm^A+hBEvz~NzbbMs=DYvg9JF5tmcPZ|!xMvWtqsCX)M&<<P;<0CTsnsQT!7DyveA0Tmz#U;VBd7%P8k}TAo;O={j@*WBB(uJ9PdN#VPT&A8$rl$r0dC1bl9zx>yPRMRrn63b-C(4oo%#xs8p_BBy(!&A>sdcv){;2El9W8M2<b(3j(^Yu1gqebT+>&`Dz>qh|p>(51OIfX50Q6CRpJG}yGJZ{cg!Wn;aR3+SWWKMc5Qq(>ED7T(LT~OS)|w2W_?J*{ErrwKWtClKKpNpxi;*6j#BV5jau%5%g}K~kZl6(zQW)b;#0OEzFKYJ^DWYu}i5DUC%aU5xn2Fdee8rvx|G+#m!0=ailb(eNo1n$>au9)Kod|Ck3~Wi7`zQhaX+Ts@KKKeeT+g^K{)^9;L+U9ewB?&X&UEMycf~c<qfr(zw15DU{k9p{Zaof2h77}sO@&B={EXp}K2@_%nVL|B5`J*yi?@_c5k|3}JkEk=vqiVzVer)R@T4)m00!Hp_|W(P!JB*tE|uXl4KrS*{YlI;Wj5ocKUw0ZmB93a#aBduqGI`ZM(BBM5t6mbAlZ(fL4(8^*mP;O*b1s(oCO|G3}rzH(qfx0P5s7Dzi6Yq#)?UWgcA3MMobUY;_GTBg(lzS4ld3cZ9dC+p{WRukU=Zcg(yqf)<kIk^s`8X9<Ala6gXVD9SPdXc~R=AY-h>fzZ%gCvB@5hK}JCx3aXG-5)YfuQTH1SkQGeWhKu1Zr+;WE8VKCjfSf!|{lB}&@B6Ch0+LhhW4b;5n6t<|DI)iYM<`XF!;$14#yQ<@I+y=-CoHArA+8X&LpzQ`P@SI46>1H+rt)dNlf2v2s0e_E@}zmI{+#PS!SsW_4)2&CNkgLFylvx65FuK~=ok`)la`1V5}w2<1r{~xNrGsT2D0EKIjY#;_aft&s>~!vUn`a^WBStGzsi3cDk}WCkoV*ki<7n=Wn=0?=g}<4;6)Cndh5%|9UivVhI$fOt;uvcJ2)B@ZeKrJjkSWWcaKs3>vG`PEiBYFu6t870{z4u`^?Sel2W(5^Sf3SOSTjOgu4T}vcX0~Kxa7V!!Ya)==nERcYbgo&k9CsYaGpvsn%hMx*w#iigArEg+Am1RT&W@gzN!YgEgg;Qc5XhlUwdBRIoPfnR9>~bOe0_Fa+9+A-i^Y?36t+k7f~BgyZQf<F=6EfyL|`jkQgpYU8zwp^0AaO@DJ57E%K>B&ZV>5LId{)L5snEG#T6ls@D%<H^-!zMa~rzh<2chLefRyZLbZ&q9T@aS~)?fFKJH5C{nx6&xf=T|{s+Z8O4TWE&kD9VESO9KDE4hjT6<2TNue4QnmuX&#nGavqPmaLz;0Jn*?__*_h=BjJ(pP#Fh+APo%&PzCEkhYPg;1O=o62esh>nJGwM099mAz<ia;g9$FI0S1vwMqw|cAc#P*94#0mE*4M+h=XIPrre0>wEU+-vOYd8mJY<`RluWy%SB_TgDFWyfexJ4x`)2#r|o{Hm%oVDP~F>lzLwa0{qx)rTRZH(UTpfur|Gxr-&%J$Z~C(<X5yuKbJJ%0_fGeQ`M7PHf8*!#civp=R9${o$Ifr6iOQ`p^ZV2N*D;%$uRXPKQ^!2~JZ$}qcNy`0F%kdrE-zi1Q(LMhGUB0ozanGX<~-JI+mhe2WqU(U^xaGS{%3W}PR8VB{a5zHM)t(JJM>dWWK2eH%e|@Xfs6_wpa2pnh@xw9>pRF&54qZ^*Se7pf^fL!fq)<g3#KNpSeb=QN-Vp#Mc2Kiok`#ULS+LZbAU?*jfrxR1^|Ix`bj4TL6D_5EF1uWl#xu@SmUq_l8Ow-Zo&*83(okU3YLnD%K{7}G;q+MVgSk{nxYD;-~bZ!9i>9qZNC<)f&-NimEIapRA7(+pb3TPF!P205JWNn2^4_LLjaa~z;@m^SMzog7_flV1~@?diA*#|!UFDE50oK;%B;kV2?&p*K@z30p&A5jShO*XrYs<gMS$9Z0K;StlCCW7GLa#QArvggkD*f9I9MTZ{3KN41p=^4KoDe<MOMa@<?*`+JPAwRv!T`oR3YiGprsm@KrPc?ZCIM~ZifZ&w``SfubMg|O5#aWCCX%%!eq(%tuVVzTL*L<o9$S)PR2fLiVhKAPhm969>d8<%$81a#xZWm-nhvA5pnZR9lD~fWt}F|gv?6S!iZ;Ad&$=)t?Lm+Qsm3uY!MYo?t7^SQBp)vc9%Lq#=8eZ1t1^-+@i??1)>I#2fSSQ-2XaFXNGCs;Z(MLsymumIu==&##K*mWkh6RAdJM>eJKyS>9bE<xO|)C-5uLLZidGWmEpzNbd)$Qx*{YIh!962BU5CLFHLYQE``GD+Et>n=o|G#Lb3Sbo=bDNKwTsf^<z3s@Yurk#@9|QC*!n5PS7DEc3+;NYi&t&D@_~oOB1R)WTncV6iMkEI{bvE_ld+IqZGU2T4dT>B+OcS=`sH(dTH{`6V6UueoICI3=(A4#i#p=MD`z+HXkls6s)y=QDOlt<5bN)#Qy2?dRLn@-(8uf?9uVLMa1=(Z5w+z*GgQ=8uj3S0^vbKB-g7(r|fn0YP`H;TuoPT>#{C%JY?41U1IH=;lptnp<Epfi_K@#u~3<c<`p6u)C-^67cy1aMOBotH7Z4?i*h_ERyK_)CDA4ubW$Qw3Y9M$Lsd}(!SpOyAqY~VjF6JizOq%+b9jNuZ5ScpT$JzFP1_B7m}NwLM61matK>iJ#3>u)gg;toiX=*7_Q$V$Pu-%IGMbnYF-Je8R=QR8U8R5TD3UPJSw4B1&V?gc-*VY8UC-go^@)1%{jICZRW<r9Iv1?xPd?+{<CyNs$i05CEUW45J^zQu&d%YmHvZUJ>V5K3r-t;=VY#TpwU0svWh5*U-&8ls`9d+)Azgo>`?|{C-o1$G3?>H+DijG*0|gpLh$xf@5+X#POqd!>h|nMsfdK>tQvx6`fJh{wP-wtliV!96;DO}ep#cL43`mG1kbr{*5h76o3XuvF8cc`~RhS|M5F#`{nHofsXn_c2!g9a^96UIP@Zf>8z!Xt{!X8W!06avI1`;AsgfhVa1N~*%&HURPnRQuosrG7vX`IaX*DhDM^*Q&O%bl;wc0K1?*KO7a)tFW9BcYn!Irv1jk)aNS(4W?Kdn@s}+tpuVZhrI=M1IbaljLpZc%JrRCiA6mal-~^HJ^TOZCHI1WOM<#a%J8vIkx_8i}4PdkGM!4MaYBcYInmLn$;poX#|WPS0g8OM<AuM^FMdYX%=Z?Z=BQ@`C5a4mfM|PhHKt<t#@TWt*|eRTB1m=C-J$eU+?%0IjtMxK_Kc`YH4o=R#-S|0cA>PXboJNb0TXs#>_P2wRZ|>FQsx-6Omm(c=%h+vp#=4qQO|DPy%J3m>?;Y$wc9u(xdR0!M4fCwAs4NWX;xNvbMe*x02nQh!I6Xy-s!kL)V22MF(yUwZUWET^@(^?E#Alwd^)OJKm%+!D(G5d9EH5h#WwIbJg@R&k}Q9v!6mR4)U$L1sLaWDZGB}F-l*TVmxC=u+h%BCvhhlzomLKNjjl(OObS<lWUEa57lbASkf24vD%|`!b8=vc9}g8cEu}CHW`f5$ujC1_2p&~Pqr%$qV882-yZk=HAT|1klMr(Vql;ybr=}>l(*<ZNlk2R-`J})#bKp)A3xNmolbk@jg#K;Q=+xJiA#eGoyPijyyv~G&r<b?UnWM!%Q2ePTplO`Myu}TVrb&~{;j>EZ?wOZb4iKGmxtXvFA+2Avl{<37sxWiMRwc{^udc`<>T=YQ5MUBkOb6$1MhM>*9QvELxVDmX`lcCQBX{%g@K-l3-@3!4up}AxPTX+mC01#105oYh|QUWI^B$fNP{S3&Qsy;o(BxAMOI?*lHy{mhwsx}%)V{tfdUbOHKCI2@+{3>EcN)~hF_d_5HB=EZjeAY)vOdu0AYZjfHJ#}*Vj}^Dck3%-31s-FJDUk@rm1AimxF=F>m8payf9Yq756Gqo62g6k=e*28cq0f`{wo+KJn)&L9dR!{{3}Y;*aV=o=byE+m==sm97c@X8G>tW|qatrwp23-1<{q0(JV)$*)f9I22glc;C%LSDYU)M5`fdAcr@I@fN~m8*|GbFbYy(o5C;C!LNlLWBWI6j|V&`)T~#CSIOb>f0{Ot*fUa`bQfT>y1p(-l2gR71LFZciA#cl<-+2T<7Q-w!BzOj0EGbP8Dp4**0<WEg2LnXXI7R-VhFm<I+udFJFl)t7%5lWWv3ZM#}k|A00cdha<tx*Y$Wk_X%6bOYwZz4<(*3oh3#*%ba^MQac+FPrY%&X4la~a*{Rbz9ZwoXmBu=PCCiQl~1>m6VG#zO05Qo1`P|Nexv(S>Jkd-q<8zVUSob{d$bizje9gOjMF4>K04>i-(WoM5nqT}>1=R&@H8JMB^TvvI|n1w@{MQXVnVW^d!ZtnF*q(TnKhs{Ki6$AyT{U_sxM-B%frU0A5Mk`u#b^B`**ctVLUcezt0*R$T=+)n<9T+X5O=^N;N+p9eI1+_uSMQ-h+7!(UaN9yj}bZQ>Vu$Su@w;I^=tdM8{Ekci660;+9idV&?scgt_)upe|M4L(e(PYL15s)6V)!-bFo$qndWkanwe`TL0yF7_B4cb+qN9`r1Ra=z)wm3VM{}!GIFa#D`^hL~uAn!33qtayKO`bi>w<uItQiaogD_858|kt=vqVT_1f>ajWGV&0?aYXW?UsTkBd>o7~=$y5-^V?4IKx>4&+!V!j^6x@SC=jUidLoL!&&Cm||s$gFlE{X{9uFL62A)jj>jtY9{>M`f?un3}2k%9`kn1+$Y(UCfB5VxDiOs@#Gx7or}tJ8=cG?VRadw|x|*X$PY@zQkzs9-YYj>cDhtb2Dq^{;E=29izGJQ|C@?+ajIxcDnB4sv+wxZ@Wu6VZV#oYyHLjzP#wqTbRbiZv4x&B^cMJh^SPe%?|MazoqK-5vt%bdOwDFcM-qP581QU152+pm-Vz4cUL>r!Hk7imcLh^`26<Sr3;x;n=Z2Z#K2U`f-v}UZC|nooI`&$SOnNWI0tEnJQI%u5<pzPdOOw29i{8-M30wuL9M5H5|9P5Xg(|?$sUV^=G#eNglg-~*~7KR&dsvNnHCnluA6x)mHMS}T88Eql&h~}13~fNAkskOL1e-Ll*nYl!@AJC&;`|_;2=@Dl<{?NR7AweX+}xG3MOM8=B6`7sH%bD6<11fu13f4^d2yLMCx|;RzAy>#5SH={;*E+I2RHKAzWx(K<+5+0>uId5CjBKc>2kieIr$`aP#iQE>)&Uqb7OuO>vCwPimZ%M2<Sz=N2hNDZ39r(K;n|;-jHN1k(QP&ybR2)T1<s((f<wX>G%$%iqaWRGv<+jGi}{2QetIa@iiTTrClCt*&jo6BnKeBL#T)j8OO&ksiEQIsW6fZq%upuc=0`S2|)anX0e0S8ZV$&4s*ie^N`&<eP9ZPQU@%(A!bb{q`F5v={sM4%?vuz2LIT+`QEJ5>@p!cW>F3tJJ0Hq7&*e!!AZ97FAK=*3ot>@C3NP(l{L&`9QA*Rp1hlSCKDVk%sG1Ptp{fCc{WD2RRr>0>ZHRqQR&<6|J+y)wis%v(;_8yN>F#eC9a;S!B+xT|A!=?RKGUR2U!(5D}Or^)e;w<ipFx#lvZTcT=1CW2B5Dr+?|Fl$sG4nhVc>6ABwk(p6H~qZrpQA&BGgR0Xqej$yOSkpMU$;c#p`9Uo1{M+H-a@>T*}SX4-w4(G$e@n}38iACdB%WdLQCwD&TmYLJ*{7@-+==jKbI!WhM2#c3`x9}QnPWBgI91KR3XeEkA-y)3FuCMo4Cgg0c&d{f8{9Jj#hf(A1J}|KGnC+t<u2-gr?bc=`(Y0}H)5e(RkLrXfa5&m7$HJ@))+ouyQ0I7lUn=9iXWD3U{XX|q6`l9Rj;bbOWjqiDmhCXsS`mz@Os~!5zco_i6~$QUSmHU4>CxRsdaM#6y^#hUwk0YqMs>(2=w8WGk_LTHKolXAxA!khU%rgqxwfeblBK8+cp)cs=+03WrK_R4I`Xx)XV)SU6L-rmwNKpT`f!78!u~6nanh83er9-*$46g(?sL~U&s27rcWdEZQ|Yfzn>CqHT~T40ncjN8Wn6xZn4H-uVar&T{jAmNGc@})FrD?S!-Y#J4J!jeC>La`b)jA}8qfJ~F3S9TANH=F(ra)3{7iV{@>FX$*{8W6cO5I$5`-w%J6+zK-1&J3!OqWDPNn<PrCNwY6HcS)e;4c14#s(hL)Rk16iwdR%k2VjNURNgVA$C8iV@EfTl?^^Ene^Pi=c6JRxg4l0!hlrB)|JwSznzy-_jiOS#nV~yDt{(y`kRGOE_6lLPb7qy}BJkJi~zr84ge~9H5ZlK!XeiFrdsTCHpiN*>xq}qZ$JEYTl^JW+8kK6d6(iqc9+_c$!ahf_V$ugl}TX#Q$0PrKm3FWozp;oghPiX%ZdiQBR-KPu{giiaHsyJL38AQK;3a3tLrgz&JgoY_r~{TADwL;&YbLMRq(~%!S<00Tvmf$#YKexoMgo3YFIxQ~^gQm9Ps$CRs5A1usS{yme6FJ~ZPuHhR<Rcga+tvcQ7}k%)r_4;V~%kQh*4ibN8Sz`$gJgeXEJ5>3}0XpIVyLS^E&I#CA=7Klt5pYr=0I@~R%$a`htV%Eo7FR$HhE|+(V&>PW_wWYnBD)zmz-Hz_hQm@L!kKKk+Ty&C`wF!wug@nSTu6y#D+bu>8&&=87d$*dGE>*{rWX11FmBYwIa@9SfiWDtBniY*j#93d}FT^b8E74L*VVXtfzM^7nG>Xnfqd4M^JuYd~xeboM;HIFfuluXQX}1R{=C?@RadIWf$tTudj(p*<A9n_*OQ;l;YLz7`002P{B*Q=e7#5RB<Pmu|91sLK%sbQ}3YW`{#Iq<RBoA>Fk_Hk(3J?f@00IC20VG4F3-)0=L#9Y26IDFm1i+5c#GQ-R)VM0F+}lJNgFT&{aLw%|8bQ}YhpjFCJwTicv+qH14LR=wX_{hG7m_elV?rb(dCv+sksEkL2MJW5;uy$kE-RdglVtP0Ks0Fb%;zELCh?w$b554b2v?~Z79GwiM3Om#@Vyy>AofOTNevB;E_2S1%!(N=krBJ`D@2Al?esHbW;PsLkazKX8AB4QCqq6Fq`a)F2gI2_5+j8|Hu`JeL<wx<R|w8L6nQ%kYWTR13e}KY1$w$6#)vOhQ(F?AsQ%ld-Cz%ISQ=wSG5vExB0Z@Hv&G-&fpN@;Qe}5AAHZUSk(wZXY+_as*hZxhpk}|@gakN)>zMl$<i?pC?Svvo%Zm*7BM0ijia4xHBTVp^DGdLKhiUtit_(7nt7w;GQ3v8S;5gi`^go-dvuxeH>|OtQqOyd*EuG%+%DY&-;m{EmqMOJA$acHgu+q{`3cpC1g5`x7tw;OJ=3H>Z6q}b1=$QpZ4K=|0SClaeU$_-zqnQQx(tMN870s7v7F2b%zB!>F2yP`ZemWU<WyO?T-3K6m51z3wn<kkSzTe)C5LB~HK1(%~vHN}e&_asvzdcfX3k*v*A@We?e7=k@ier55D|%!GZ1^6_S`sWldMMmajt6-ZB?De0OVDED*-C8sRDifanvALrPUBxznzxtT0+|op^EELH;QD*N&E;;RIChwWhkA}MXcj)E<%EA5IM8ode;G;y`-!R>SXp^-xDKlHb!iQKYlnWmY8fQ`Ki4eNsxGyEkhbi^nj+A||FK(;^_rRXUh<h}ReT?x65-#T<wWi`TNgTl(18QF-^3e34~0#mBQAYxLM*GR7XzmaybS~h6<idORddBu;m7sd7A9b~l7>32jWAdp)wt}gf+{&b*3f?=R<}!*9JEVQOUEg@xB&xM;@SS}Ny)D(IdwTOYA@xGBi$HMpsW7lmITLWlsj&yL<K}AN}8*i76JDaNIZ?FFG+m0kO~9^K{T2iyTT?uYMMm16Q$d(7xW%Nbp3F(@~LIRi>Y&zJFQH*t(S?zL3l{o5c2G#^<A>;t`t{N+L8H|G`g=lFxE5YN*jkbuCkGaiw@6-mA|N9q*fZ{14oFFNgX+CA>_#Yg%pAvBcOz#M9alDUvQ=#P<#)a^*25Z(1}PPKRyQ`ZK2t5Vjx9-J!9;`xamsC#N=dY)j$46s&O!%9XTKoQLQ88%IeUtYh+OgIweJQTc;^AnUI?To?fB9IBK-HDonRI1$xkA&u%zX=hd3z1oqa?NyZ;$Rj)+1;A5b-Oj^3MQ}RU46UQ5;s}6(WvH(wPO(N<brS%7GfU;SUTB){emQP1!XNaANEj-Vo4#PTmJ6~IuR<Wi)&L4X$7?5A#9gI*ZSmdNyqPwQ;*V&wd$<%EMz;dcy@G}|0Y_dtLb08ko<V-bIMs%2(d}J>+r_6Hb69@7Jj~lOX&C#fP+?@igE(Gz=Qjc%-Buo|2TlW+*ml@xHT9wvg@6rY^Lc_t=1nrCa=bKtDBit;W@jV@uLW`5=<TG819TU*j*$U8UF2rhh@c?4MZL%n4xcI1c5Tpr%!+Q2tCw(w*y#5kUUo6co<u)G52_K4^t~EMbvugo`gPBxYz1)p)Ej#;aq<$qjbe-vOSQ~j>j&wjwZL_Xba36sCf@|5V58PQPFI=^_2A~7)ctmJvQf4qX8W9K}7wrxdwM;EU5V8Uh$l?BDM5h7_7L#T6@@WP^!B)yZP#NuVY3i1=z$n$DiP$iWNlNCzSs_CAqOE$Y9O|8^Jmuo=X0Lb7Hrgf=)x^NGewkmkLCo52gf{cq-e7r)*q~f^`mh*nr4sA<{7*-Un4<bX3i)(p>Zf5y@0uw~*><0k_rL*euy1REQ+r1Na1V$=StN;Ha}d_-V`ZP}EAlGPCNmYmf5_m-O_!Q|V5>*9ye##NYH$c|iCvl2e_PjJsN<K-@4ab8M2M{M>!-Vee+1dPO(_latIN{`B6gt{K?eTp#~kG0EYtPRUDN$h)u0F>LS3BQ16t|a2_tW55-;~MT1WJW@u74YT?GLIWR2*^z`nN%<`pZ_rt*4jSm!xo@7o;R+C8=Svg*&CJI0PZO7PK&yUi+C^(KiFUx8hd3pamY_h3b3q8nz5`%GGQZ?Z)(Fk&Ha531>c#3zjzQ0qy0KeMWPfs?ZgqO&-SmB_=`=?QP5B65GVj;Ytqc@LMH!`r2NXn$9is_}I9cq^s#tn`3U`oF{V3b<eV(<T0^Jn<e?OJaKr@&8s@gYYcXJh#*(v0Sj5$2SN}`PQY&f?s2j`Oinq9FnfIx<!EH%Vy;>U7?5otbB7$6?XSTuQsqn>eXcK77|RjQ5OkPTI8a-B!S{gp9(vzxeOQG0R&pabxN*_U@=ubUDB}>py;fk2gS;uIyaZNn;mO<3kyFEwdYxwrs3Ula}(JG;E+^$!`1(Ih#M)69v!DiOi-XV<(DMFn=eM8FostEvCxJI!}#;>ta3P5AUzkQH!8-UA`u9!V@!JUy)fJKJqU$?b`MmG!)ZAZ`QYVZ{y$aryy;C53Z5xeG4tU}A^;iH7SUovQ>81QW(Xs4YgG@d+PAC_Ic5cs3EUv^zO)##T|lS_Gey0Gi*2(u){%)Wz~QwREc%pK?#n?B1ygxhKEy8cJb-?~A#HZi+bR8Is6xM#OX3xf=93u<^<D9;K<`M37&|hGijZ)`6VvMB{;^?9BpSEE?FRypvQ~j5YUy}^Kmpnuk~;rqRNuY;lT$<)VH1jjM(91iIY8*pL7P}HEySBp4&{8fbR~(y6I`xHY1UJxiQ8_oRKi8F;tknv@5J4{hLxtZzOW#S3pMZlP^p~gxWe#9iGSTSHcIlb014;Rcjt7+>&MY4A*uBniA1#GZL_B_b{07gw$W|@%(P^<tJ6(KQsdQ5T@pAz564YYrYfD4T%L71l7;PT&JAN#@JBh(8vAhFKZ*|D8w$lwqN_J+tp^w@nj#wjA2Eyvnv$D^BoT?WtR1ZB=F)=G02H?Zz&7rJ`URwquG=7UU#_-cOY#zuJda_>VgOtCT!GV+{JQH=7Hs>I561|i4OM<>?EJW;dI*9Wm{^O>+Wy!YP^$o6lAcysJuOE{M-_CbS(=PcxVP$~P(K<dN(DaS(L<3Rgav`+w%vueo;*KRoPVI4$=@PEi=WF>ZRk;jpI?FB(xs!VQ#jMURAx5d3F%P0Hz@$XOK#j4@lk^q=P`VFpTQ+wqqm$iZt(cx#$EoavS%V!G!DODzdaMDs)J0G>&C{aJ>Mk}%CQ6(BuFFnPkPwZ<Gos-cL)G=`jpg>hK^{Hl<I~06d4M41Y{vcS{w2HQyNSRW_9Q=EsP(6i4o>o7gwV2XOcsdVUvv-BZ-i-|G%@G0#rYlXJB-#Om(iS;;NchCoA8XJN8VJyY*ObFEh5}t%sC{hT<lxg=NA&q-nB3oh8jP5Qi<7bK}%R0?FksVcm0uQv(r|z}Q%Q;K`A!*GTkM0WI{R7_HcGt(RmfqLWP>8-d3!P-kEaXevBRfAXq!!Yr+3=Wmbx$|2;J^Ts@t@z48JlL5)8BNc|47V72Rj203Y^KVQHm2AY*6S{{gzB`6^niX`G?H4Ua;d8xIiEWS>%A<C~z1Z>C=z;t{xyS2<oY{w1ne7Mf6cdm{4OePJI~l~EZ3R{xO~)Fif4P#j9XD40tn;Q~V(yqpA~=mMm)jkb#^c>s;uo0#?Etrdf+5rC8U3eH1pA$%9;K1&FQw9Xbwz?fr+WI1=tP*b7&vn>fR)&f#XAhe)@8uX_|fp`EV`Vh+jt7uk8(_{Nj>uw@_@|9T<&rcFRbv#+)toT0sGIw^=h%g^qjvi!O<lSQIcWZPZP!ETS9uuI1p-owTa4-<jPc42Gey;ICahsqZ)cvs${{V7#-zC-6~BG*M%(?kT#UbZmJ^UdCo~dzlHp0TqfeW4JEM#VM7ea^48IZ#vJP}FzccFJ!MK?UP2)r$GcdSZ1vX5mH$>jX?5(qpJ9w3-Av$A4Og}LkS4EZg@bVWvE=I5mUhKioY%QTYm<#_IuGhxcoSo!#OAMTHUt%l1tn>8c5q_bI?{X7p1n1Nbi_XZ>YLHOw2sK+nGqrYUJ$^5&r|@+01;c!qW067)ecrNN6EJ5;x1{zH)#+&%Vs6?NQ8WsqIb+{9CCl>gaEO5>^z(Dd`mAY<v1yoCiksF^IEpEWtvuE_XVQ;lL#T;Ya+rD$*n+@Yx;t`0*#sV(A0ewsQQC=qJ9)Cafz`2&pBQZ(a{r)5AwyzLFy2gEFGt*-cA!lXK)sHUpHLODfsmbxqNbxz{q*!Qq~|xSOyDs$w|7Me@i;gkG8S&Ni&uPeTZEwB>XIMoF<Xl+I(PFmGAJWE@h!w_2o4C#k8{SpE?k+X$%DTt-9v^{oC~7PZmRVxv%DB#i+6tBXEv{zhbXLZ4j_cq&2!U;TYRqN}Jzo)<?2Kee&+U&bIb22@Z43YWhHdv8KcmGPp3|zFMbtJm#7v_R*1}>Zon2!@3#`sS$J|iE0g?sp>@28vDV|rBS2ePt(R6$aPl}q>Aq)QmKb`8zJPW-E;{q&FiJAcr(Dd%E3MkI9<frKC5Q}X1FtIkZjj=wQov)3jDzk<xkLp%h{k-^ilMMT^k^wDcscv-+x1K=LI+v`thc-R}vr=C*7k1I?~<MTK$=K{ApSaJ}!xPwI<XPq+DX^g7=siOndJ5w51nXFfF9MYpImn6;bvn(1YbPE2NrpcCpuIb`uV*I>+RhE7{I!M`EgDW13HT%VJFk%RLuQy|{d!(mtq}pK3{{AdxlW!aSZ>qbY8fJzS!SMGFQqYj_=5M_CZT8NMBW2A)&kc^uq(bNw+Qtb|eL)fQ93k44*9y)nsf7S=m+_*<4_&Q9<yg7_s;kA$Hg){IbSDc7RSahC;?n{+`QQAYo@HgR1-#?L@=*R&N0TlKnkGAIO5gnK&d#a^3pg|}chL3)@6*ZJ#_8Gnti3i|@Jv{2dOUm5JVxV<~3RRq>%HbWu6sI7F`f(ad)RMitc_e}5z^G_`bhT+G1^KFOSgE3Or-e(+jy4(2qo`0bU#afn=QOKg<iK_h#%uIa<3%wtQ<;!YJ7j(Ec({>O#?<H8u;G1+%r9&9LksOg%kNePN2lW;hlP%z>m^{=$Q6TR!NLS;9x}uv37V_@7Ch0*9fGV`31n3qAPIbBBNVCi^m61mQHCreV6TlEHzd-281>WjfOe=ydb7R~d$921WxiX51EC`iumSKPg%OG%#qW)pW^WSks^fF&Z=CiC}XQ=w?<{w)OEgGf@aD75Wd>ym_MbLWT5ICO`33iq76}IUVU;KhjLW+?<J99usTR39@^-$q<R~tn9V#hsDVII*gi!|H}IU8+}e-=gSHQM8rF+eo(P#Ks@m05}ZQ@LC~01NJnmi=qa#_f$0vit%gM_&LV9>kS>U`G#&rgT`OEm1O^S++vFTbB#`Blu1lT^yx^KU?vvs4r;ayV!_u2da|LDr*x2G@hNQbCf#wlm6~*(NspD+}6C<>v$auFnITt{25#&w-jZZiiB#CrO_ED%&))pT0sy&&vlG0es%B!h>1Fs5a3EfPlrPA>FYC*gvfy|SmV}q9LUY|pveMF2*UK3O-TIE(9A9@p&XSD{{}335){MgKQoBY(DBzDPwt(hlR|@Ep;tzE{W-le`Mm*Xkbdk6NwEi2BerkL&?=z`2ralzpbu7DN~i?&!o!=tv0Gi0Z}>{%or=yW?t)N+c>9fcV_UNt540>0;2==g;I0h=a1bxlaD$Ma&QmrIR{=4*iLs#@QJhdEljUl~B-;8vu1cel(@dr!7}C=tJ2m2vc%?hWW(TQr6?}4xr(p)+j(G?=KmE)#%x@@Y<l~o6a5EZQ`tRT-)>O6U;*6rtL%26qz39qqA4Uh2lR2iW&3S-e6M6DxtgD+aY;61I7K@e%S!C?x<OKRrz!T|`R5I@5FU`?2R!VXkaD<n2IgAId1tXyAyOA(@Z&@OThOa6Py#soX8q<as34geF*<7=;#%8Y-!W1@0ug<%-XA{|84zf#qy(pxMKVLb5>xMs}*OSXG!P6D8&41lU)yjOjOqDFO)YGCs287f6LuVgF$TcPkV)i;F@x-COvoczuJL0Sfwlu%LesKEs0~K`)@t<HM#Zr*BD5ee-@-tTh%)~)M-B_1qPGge*oYo|v42191Uw-8Rc(qq_13H0H4f{6XfKD`{jEX_r3WuB$0Fb>KQZx-*JhD?rgeb1?2ZJ^GVV|@zNt>6X@jjMlE1P%HdXOTVCubjJr&6=#fH*f5quanrZ90YxCV^-iC70ESFV@Ai((FJQM0m5BM7ppa6Jvt4c%0GB3$dznBJlUNCNLAmY;rqLcfy12W?o;7e4$6ruCu={q6?qM8(%%I^JTCdnZ~jj&I`IKBbJbUZ>HpLh+o7Myl9~p0Km}S1iGLCkQU;vGV03Ea>QPO0e|$gJT}3`0f1<MetNtnyhv9mq4tgj!Hn%<<SikkBzUXc6GwaJ(2Dt7Q5(D?D2kp-gevh3O#GlEnIvnivlZbmIc3Q1+KRC<y_EkJd@^Q3KU(FX4j>HH>6xRl8dD-k870uYp<lXAmenxUuV^A*q8ub%lI~vyBUl2?u8H42xRIUU=7W7!FObf<0EFeImWH~Zb&Wnv)Ch@PAU@A5b6lkZ9n<#H%qX{U&Vis7Ud{vuIgTPvKzlc8IzhFTx(B1=BrHxtYL3yM>vt1a6S{4Y^KyAuksvlNlrIP^!LI=#xDbXMhEcA`n@)F3p(|~6t-p<wR2yl+?>SPYY4A3mn%MH;WN(<Gz`e@>Sw6T31XHsSdk`ut7|UlP4xqFT?}jSc!YnFT3`|Z41j&{!22ZKpB)frJ4Uwg~5FOTJsj+~&T6pSCVU@WKB&p-nH$}Phft(f8Icf3SHY?e2tKJ;IUp7EyWT_2GM3ca>j?18X-9*Z;pC)7faLJ`)SQ?Fy&6azaZYo4SyNw+e&<Vb)0W73vVrqZEvmCR^bt_8~CYHpC!LO}jU<d>gC}tMGu`DomBCCBz`kBv|p+go5{i74`xk3ur^k~PbMF3}fD8S>2<#)4)hBIV6rG|qTI&7d<qjNy66OBl?jXl;LZPV>(8}v2WsWD2X-%MRaXDAqe3<>Ez&GcgJYwH6f56&>F9W2)NsJr2ppF2MobXpja3@94w3gXB?c&+*@h=es%t9(GV=iwg-5ao+A!embqsDv%t<O$LUnNTcdIe@%|duC+vx<GUwnKNU%=nl0G)x)B2hA7KTS$R7^MvCE*iAjduYUtRkMTY5<KQ_NVpLs4I)38w7!5KX?<XbFRn)x84v9f8cL%M(rVVRZ9GzcM;90j3rJfELFSm8c^E^|ig9XMD)@U+PvA)G9?13k!GaYP4%hYATVVW7M4hv+G|<PM)4I^Swp9Gfa7k<D-XjZBYrg!=2Z4Faa6N^THYE9MKz9~gdQzWMSt7VH!KM;gsyR8K%R#=;0Z0FO($KTxS{C>j`d!SJS>#086e1yAy#{b6bM@pu}%VOcin@HURxmAV?#8Lw&TweM)oD@JjBXFLL}3<v__fEBXk=Am+g<;$+22GGo<yPt@-bYpa3n|VhoU`Cp%C=U29{;hS$!Hgx&!FP);)Hj;Xv|;M3JrHHmrh%Ro+}s+whXdz_YT<onNCx?^PeIs}j{<1Qof!-~UWx}>%R#|^l8c@@j$e9=kRxq5A49hB-eof~7{cS^(<VD>HX0ax)8a6O)xj8wBJwgCr_n`hWPr!hq4#vH{-XL8a{=42N+%c*2S<Ol4^8eP1VJR4eK8}>P=PICB-l%>dTij7%(9!s`~!F~SP%ZlxVE9cg=I8^22Qh!KyrAU%`Ng8I8XqfqTXl(B*ORptNDoWZ?++P(S~swz_3tLME$xRp%9ohbZm9G4g|;{qtFsj)aUHPj2fskbBKdb&NsA*A{=`++_Zx9U*f#Hg!?Wnoa0S5uPHXd-lML|^99#wD4)y|_$>&FN0R65Hsep1l``{CH1>rgGCx7n_j9**v5+@DEb_t38b1lFe-3ooR*S=FmTT=eU6wcj!~S630H&Zue3~E2C7|Dm)S;@bLya`&0alQ)RA>Oud!n*jF&%zu2DCQ^aE^=^3jrc7nQ}&m^S}R_@C-Lf+wAV)s8Z&Hvpe$vN9dN*bH6T%yq8-&+?QlkFzRIXf;ln-ZB%rNKPktl1N@vubV?TLGSOk}EQ;U4LqmA1G~+mpUL+qKHO6$YWRF*7`DM4S5F4391Z}TfvAU`hjO7#ENabkOx6+9D_gcwT<)Pp|XVWM%Vtltkp?!C&01*kcJ(SCP+9Vy|l_!!ApX~3(4{;|$)yRZ`LQ^2_5PfHqh-}*K3P^B}^cC1;M`L1{Nz4*FkqZS~z))IKbttg#KWSo<gsWIgV<CHM_AnSwk19IFhAMo6mQILi>*wrP-TPS1d9=Y9pF}*P+_4j}*F9Qxc6exZ3ktM}eZJo>t&gL$S*(wUV>1XLCg*+Tbbtsm`a7h<mLuIVhsFYCEdG&Nqzt-Ztm>)G6mf}LVY~YR({Diqe0a+0$b&o*XYN}0J;Z&lqM{vxPXPfD(T^}@nC|ORvfgqt{mJ{|Ajz!+FSB2mK?Bw|UP~{hNHryC%AIC_%J~R!KEz5(A*ZAZiez&-XkizsvQjxGP66urfXr2|+ufN0B)+dv#~PjVF8xpr$TvX*5R}r7|Ik6KhF(t%fNf*x2EzFv{nkeNw8KO0_%zv+Ueek;jp2+6uvYDfT}~CYFyNi287nREz>~u7r*D9lA+37UFq+?zKxobQmdUs52y6Ka={M3qK0AjF2EfhNeF&^5(i!S8(>H!VX8}I#l2`wi_d;WC*}b}C^_~`$$&0vO@Bw-NTZI#)_N%OzF@5H_==2;Tb*E7RrQ=5(yk`i;klPWoOF2#d%1xY^l9YVX?50qk%k$d_BlZD>1XM_^fD~cWRjz6_JvX0@nOv&S26s4p$Jd`707t@u#&HI8f0Tj^*b)7|vkx4K7-KRfBe92ofmP(nFihU=PmJ%5xrs->g8W`MI)*c8N>q{mJL#wpvVXN^4SO?nSen>OZ}e(bkybbyS7=|Oj5X4{$TYa*;}s<`s1#+5dWi>dWRIG1$|ih&3)NuaOGi?|O%FKe*$gN8Xql{(kgmo0xdM0MVu_^l+(W;5+mJzu1%vBfAzeo<Jp3+g><}+Pv>bR35IyztN{yRN3~R4QSi)q9p@W}zA8_K0JW2P3@yy#YzWZi=;Ks}b*U+|NU|UEC5Ng{hksOBZm7W5;fwCJpeOOS?tr7tEAR#r?UrUy1Vt<?a&R&h1)p;-h(*oL8u2H0)29V0Vm)tjzTe@LB>v#nWL*Oxr-L>0T&A309Umj%pw}{m~v*`zGpS-f`MqCZ8NGr3J#Q6=uC@mXNiUl^RLk|PEiiFxo-)>N6G4@JGQv#Uc!dA&LzMOY|RLS%Vk=bjI-~^^KE1L5ca)UAO<wQNiire+eRNo)y>|6-sFZl$Eax>DS<oXSIWVvsio!D3N<0RP6T9Uw<%pZ6EszF|$F{7}}?NMlkO-NFtD%?r}6qOC;K~lMBaD>>^xXcj@<2>#lDdS_Jb;TjUvLFrE4OVlh9JJnvs-X)wEIa9`J|GJ6q$xTJt82upZJ^B_$bTFg2^4;?($rWH_g{7YgP%pcJO?um4LO_fRtQoT4y%5Lb6fI<>Gc5>S0f&y=JEnv*c-K2{b|XcyzI`TRs7fI0{jip-Ya;Snz#@T?nPLQfoXPKIU*v>!)ky+>?A+XmyeA*t5Sr-CQ!q3K<MO}M;7fzkOhRq!BBRl2dICv7e<hmNeqGneGJ?b1<p`R`=-fu(JvqHUQ5A_UKP5fdy)XjdTyn~5oJ5oo(sCGyH2Cvb3O?=1@LMt4!wY>-^#3^%qVZFmW3mio-4YE`i;#<wHQGr4$8BCqZ+I~gj*{c@=#Q$xv%EjMqe!Z<F~V5#`3sb1=?2%y9*Eo*{o|Ss{EoGgg8q^_3h43y~(hNttetGmQ1WHcqX`hh}0FhznA1%*2a&Z7^#l&M>|79)oMa%eo-_>dXYt^l#G_V53kLDp=ghjZH!y&7bB9KiB7@!#UsLxol@4ikb>joX)z&{bASjl9^Qu)<&0QfTBl#Yg5p?<KW6B#(K1dM^_&t%0hK38Z$#v!rTHwy;X0bX`YZaLb~h=P5c0pIhf%``3DjT!XzfpXzT(<fsdW8hjAa$EE!_1ryXybM>#Zw56fU)eNd6F8%qHGwctiA+GOJjI4>-O~`>(kaf#KdE&tW<)0ePpL`k`|&!WTtlC2@9W_oo$Jk;jHOX=tGGg}Z;y7`eo>8NJ@K6LX8o+YcHOp5eN8{X?|p8Ruqw0xw4_<b70>e8O!BCNd3x0bEpWM#eyS!LpAHTqWrwORc(8?4@*ol85P*+cS?;=ss}&hK9D|-}u_`zJaw@OsmKs)ks1zD+S2Vo-{Y>%o%D@|AQrobUtK?fC{`$U<hqF<xUa8Vc{DM6O?Rz&!jA)k{DI<^UR2+w@{l{7&sJGfo-YXik^OqmbzePa`rguL5?OGy*GL=^&*M^<ncWs2317g{^s8}=0Sn~+S1&i$V)hpwpv(4rj$Hijvdgi<#Q`u<4qNzT&Fvc*4s(D|4ti~k2&NiUH>~?u7d4#41{^32K0^)mSoC3HDgCF5&7-=vb6D51ShY@r#7;Y+4@8-RVY%zrwi61sx-|82FhxaOuy1YHYx*Gcc~ujg$D$ax|yljYBH4vBv^grv=FC=*_Ia0O6duT$1(t8J1zm_1cqc)7dT2)8nyorfJp_E56#XEMSixsjb8>Dglw}|!u-7;Ui+_kJt&de8w7#PiJmAiiG~NO$A0!&v$=7vROLWs(@E9bjv1z1ox4igC+8?5Q22gCA^SDcne4j24@t*`PfydN=jl<i^?v_O4$skG@TAw%8{}^+IUH&Ikx04a-FxhCmD9yB-F;jLoiq(bvQP>ptR^Kb+?j0u46q-eN8S7VwVnjI$8J;5eKt)_R>qn>0ErhHNRkW<kv^ibgEc)KHl?9eBEz10&=x;#%2Wns0BRcKC6!1R40fOmYK42BvQJOhN42~aoU<be5;dD^8G^{;drR3uEhC2^PKP(Mn!$Y7A?$cGO~#Wd4SYZ5iZ)x`)hq!!rSHY%O&fBCisa~Q2P3^4{&^lL1EuIDXFj&iW`tw{jV;ACF_MwbWn42)hG!su77r|Z%eWyP9qT{Ja-}D!P!wP`UuE<7398{umUG1`IEgTpkDNGx$dK}OFzUL6JDcbolv$I_1#P%m)qIt*^@}9kg)f@i18r2nOEe^lw!+zQo9b?6llGiJMX(%fu0(^)wpN3dzcn^1SO_#jD__s7aGB2-SS|eO`XmqclG`-69vOTPd`J$Bzzr8n2f|NexrQ8oEmTApzP3dedpdEwseuNf+xoQ=j-AK0ABpFZ6Asi>S-m;S7?<-FRNoPdi(OMJf^Su#ynz3>6_Y*U!CJe1Y!k`#dfJo_c$-kGWwVz&Zm%%`u4C13X>uMOxo-j_KSNYGqJV&+ehZ<76`x&TgS4ga^|&hu(L%=pRlty^v$0=a^@Ej5=*?-|-}z`0S>&c3qKS{2Rmu|7W!yCNRq4ZQzZ@?MECK@j+Z16b5bz*OS5zOLWnYc&cQM>Ry*-F_7HO4uX^I&MM8TyvS0aCqa7|3D1B2{(9l3eV>4_r!kKjVez(a**aHvGlL((U@^=z)f17$ixA_-{+y^hc!#D*7DHx8V(Q!WeOE!EAUi@re3Xz{Lc-uPv6m_oBDBhqOX3=)aR+?kZS>@2b-f8fUzODSS&V{$?xMmXJk^gnd&vq%9qX#0zh5Low%KlkxkJ4XmQIL1N7@E)pI1eZwsTLI{c<NY$<gOGzR_4=kaq>h+VVHZ53y}zOg0*Nyy6t1BV!6oXAsF-E2NaDg)mL_SpN)34XJaN=itp8vdqh_2ah)M695?26smq36d{`hbtf)Z)+f{4Sepc%Y;jKFnwRzOjFOzR)^rAa#!8`$U6$8cmnz1ebusGjoFf?*^OaCUm#MAM&B9vyW*vaQT3PO_g+Cd9)Y0B+u@N#tIq4sJB`ZJudM<i}qdMPB%L1-95f3RcEEZV$2FZAy3IiM6jE?B&u^r@*f+{u0U5T)M#wqp+d5-t#2Ipo^P(1hy<5lUF7+H~MLq9**B*68-IYb1PIn)pC5P&+|$O#jhh<EV0JG?9y^*Cl&{vCXTeMP8aRGMnWj$S8LOiglU|S1xn(bWB5Z&&J7mn%f*EpA)+(LH4<z~Ra8}b00=7&6ejrUC|MO3D9T+fNLJSn07Ky=BnMSmZ`Evjfk3FjARSf#mv%levv32JP7dkhyHP1TsE+=y9n_mKV_{mcB0<o))x>!(LQZDqTpSIx;|GPuG@AO<Gq2unoome~1ncw7!oJAUWijdDi5yPoEGUZ3?uN*w&J=fGDZT?t%CAjW=b-+6ArC6gIB3ky$)puc{9(kgyb^tjGm@yZ@ixecQ0N^@lJIx^BM2rRis=x8Wo^-4{#4`8+*QT+XW@hV<27%rw2gv84=B*Q?n*Z~2s%?+#+WDOZOdIX%6>45cY`++bq<Mtk@3dRoWA!l-*G%Q%`Vt`dj-se$<6y57`Va<HMZK+ufP$z{Qtfu!|oy1Owvr*>)LRB5zlT+6zluduO{$E6nE*dmr<2n#>vyE{#RLw%}Xo37X$E3)<IsxZUhHW$nK&S3f(d$r@X{!0wUiB@iX0YUBEIHZ3tf?q$cVHbdrTA9UGFxqw-X*fv9dMWRo?)=EJp~T^}7q>aGm5)&V1&O-qO&Ag|OdIkhS6KxlF(#xn+Hm@kGOQ7mM!=b)TW8tQD{Q3~Wop2&vZB3pdBAw^$)@_o5URci|j;dqjSgVdd|$Bfg!YVx1jppSpLLJ>+w1xQfaP)KdK`|s+jHa<XQzTpnl0t?56lN;2#Oc-?bK1G+LaDkXSN!x&SsaA0AH!ACyaVoeBv9yKDCfdtGMM|ZLk{`twLf3Y%3np<?GC4a;LLtp)9r=FK^`5*PN7AQ5!>W1;76-S7tYP9vJLn<(gADC@oYlg#<_enzUue)d&HBu2Ruc*?IqV}=HkOs>|4|8r&no%=SWwS7A2czu9<D}*H7^u4R*S=IsMls;rKSYVb>g23`H7v+5>tY(?@wIFBl4n3Y*u1~gk_1>E-3zzkza93cduS{sT})H)0Yop5xjEUj`_b;`~~MN;4K_7-O#}R2pL{5p^yKm<PA~xGqO$ymh#K5)9jH=mc#%DI+oQJP$=f--aB=Utbj+$Cx>94h<1-aOs-8f<6rG4rFk>y)qtV=Ag_EVB3Ecp!jul!yY=SkL~CUFLkmV~ivt4p&Pa+$j&t7k{?Z6y(n7uUMVrWW2bm@awcT!D4^m*Tc^k(o5b<Nwx6gXC#yD#2H>7}|y*aErWy3iHL?Ug;hNcAfh9(*zG{p?35-ZWslE&~ol6|%d1W^8e_Y{**%OQvNgl&bkgw$>goT@pV#NKYElP}2N0qj8ERH)Qd5V;;DnRA$m>(IDLG(1iTARXP|N$pv+rpeuoZpYGvvjQU=Zi&Q2<UPHDrmMOd;vcts0Om%B;?2=Cr(vK$lT3@=`0?)*rwL$=*ss=%p9T<RcQ@^62-Fk#Gl?70aS<E8J7c7+cs|C7FbBZeE{-Z9Cq?Y^%>*H$O>BFIrq(HHhcO8I_uab$l#(<c7Z6~S(enI`hw5{)OPMbbYw#2YzRTG(9c7Qo{Toyf*EVh41yE-zQAIJzUd$4CrP7Pd^Mpy<Bhtnv#^-qu<fX)pH*je;P=O?XCpWQXiL6`iwPrN8owU?|Sp6(63HDaffBg<Yd88-gf~{D~PQSNlrt_y~N#s>Qj1!z&ERp{r3?czMDVLGjUxCRnRl=hN4_ZMZx}S7Vs(=NR02eb<(W3vWDZZh(?}qiO^|8nn)QFEVG8$gd1LsI+qaQTe>|Cp$z{Z=<9dTTT$HSw=yLj$N!wCd<kwxY8Xiv4(&;AfYS$cm5$CPnP1E^nCHUTi}@FS|`p_?2A%c;c7PyBu8CQ{fHuHi-4MV7whv(`zt_apbH<PR05b2GQoU@+6@Ymuik>R~FiUE~2>RWkQ^p@)>fx!tXZ*YER$4sS)m8_rO1A7$Egz!4BNy&vRj5FLfjt`7G1urE=QE9JZC3Wb-1tq3ahO0?{tH+*^9cb}okc(k1g(q0l&FIt(d$dO%Bb*0<+XOkkrApdep2<5vp;JmMiE$wY975US7hCN6aoNFfPD!7p>_yR7>7-Q%P)c*-mK1Xp+DkN1#I#t!jDqZq!Gf2yH+F$_l^Y>3<W7MC>Rqt9#D0=v#E~>^9Bb}1o5^%%xBk1I76yGk}q~qcRCFXLaw!bj@q~z;V4IzS$jhWK{U=X|W*aR@WuirbvFD40SLsGrj?$-?be}b>AVjj%70^?yoX$P^cEqWhBdK+LC0W8^cC)l%A{(^#MDJBe~Psl*cv4Xa$ct1b9P4|?{bZH1An>PAZQ`bsJ5R;r^u$D)*p(b8uJilrq7dw`<+rHk5;SkZozP@uvr9+NGGa7`U(ZC79{|^c!O9W;3b^b{u5r=-#Q*b<CJnfGqo5%%sfGsmo6bJHPWek6q0|X8s8n;B+24N%wAZ7>D%u$fX*nGe!dG_!2$=*O}z5r!G*`mHM$uty#nX*z<W-rS?K#)aL7{59gR+x)<+tOYPL3+pLKy<Uv;{VHo2}Vcd?uP$@C!-YDT2S~d-Y5sT?x+oz&t(#VwE!~EBIQ7Eo;a4<76h82<73c5+1%1%#7KBG-Wt)CcT19qOHWHUBYk3a=}D6;$Va}1Jv1{{;+m;EL6h>1%fXTvvCchKUakmp_mO+50w7g9;t5F$$P(u!{QhExj1-D)$QIGV=tnsM$x_^NAJgCqo8MCrpAOc^TyC8!IWY&@Plk?kd$zYpxH|-}aah2cdFHWn67i#Bjr;0nUJcY-OIlNsE5y=?_!h}@1pYGjPJH1f1Sd#Yy1TiSLI#zvjA)V4fuz@eug1fap9215W3&*}QBP9>5ib3KsIEAqRVTPL7^gr`>6gJ>582d$HH>g!L5ze}s|vMydR=PmxuB9KlP8!1(1v6KxU78gmVpSBl%j2@Gs39HV4}?n<b+HRFfnONeF=?}%>72GeNY`R(Zii6Qo|s^CFI!|tw<V3lceHra}sm*n!Tok_mUlJaNlF~l%eqbVUiUoOjJi-c-f^Xrw16x!vQt~qwDxgvuc;|f0WKc+A)+&>C$2F9kisq#fXPh)jh&e)gh}~-Xy^XFDn#|jf#M@>{2-I5^{R`Rv#_^WCKYQLv{J{KIpe^6D#4<;k+SCCHmM4%$SwRmxQyc>ggz8Y1uz$2KV*)A+d`joJ&{jU`1VMZYBf9?PrW!aV^f}uz3;0$;?|J!T_q&v<~tIx!+&J52N;u6j!)boEV8U7{|Ys<nWIWnhj2!7Suxeai@N)7XV3*BTEj)p$j6vx0*mr{M>1K3^-@(h1Y-V$~K@JOyh21tl%`=v5Nsh@-#?7gVU9;sg@Vy1S|`8K(Q>~!0G9hFtMJXHbP6T-#iiEla?2=+d0bn*5y=ik08nNQ40gn8&EIS0sF_sfeO3U`t4cP7szCVW)B$Vu2D*%<}_f-5uG-v`FI`6)M9AthC~^z2nCFH3E;qwX$VpO4-vc<hmbCx)}RLFaxgIXCS5}eFN;>Zpo?&#16ZxX9p5Mr`&MW8;Bv~3;XGl4z3182PZiIBOmtg>XK+&<>&(|6*$?+((ll1Hh!4R^ymgs?+F=Oa+jC!%xcGYuidYS(_VgLc#|gH}W15~hDwv3C%Lp&O8z(~>)*qn|b%{y*6A@O|h+zKp#||Z4^isK6<5Ql3lqKu#hmQCiXaRBWXdWwuZ^PzKc^{&EuV#CF&9hGo=nWR`+sZLS1Y^jG=L0khD;DXG)Eh&0?Rq1LU`mAWUx<IRVD&%3&5=M{+BS0ZL56s<rlxr4jT`KR^r+ODk<0lzOklCl5+C2alRt#{{d~Eulgxq*vWl<|ZYp;h8a&!2MP808;77bOFr|O;kJWc1_*mX_pJI<JybzLQ*rDfIC~`TWmb2nHF$;QwPy|w#(5J~D^SqaM2;6U3hM35|&_Gp#p%_E-{3s@mip{_6lI*5{)K+wR2E}%)4q~3;iOl)Ozj?7d8e`|M{l{jVk-S4987C--rV{xUa7Ca9J1u<^?fEXlk<KF<^r{}od;mxb6N7_#fGw+>K#ganR~u7%2S|&7gxNLq4jnij|K^8zj{ntw(jjoZ*ufDbZ7h8rl@T@?As6vE2f=|C(to#Lj3I$Y730LaL_K;#XH?gray`AnSeL4?SjGRuhggC+vMwcQa7p1AO>3LW+$zfs1-ryWsdzO?|Ej-S9BEVg$Tf#9EumRHuB$;PYtLmxf%iYv?Voo$R$ZR9v?0{+(kTDgLYfd{*G+pHPUp3)TBlLF^1|CPh_G1@RS(AM(L5xUBZ*a{sCZNjygmy(<%=<#$LTj&QXpjOT4~aO%16z)3mG_e#B2?Il`-@t!&Yr&)<~kR?@Ew&P62cE9QwmY;Td`~)%_+xJlTReg!KwI4C{z*PTCMYr-02^!=$?3V?qpuv%*vY$*AUozEb1rKtS)oRGvXoDF0*AHegT`5jOzs<D*;2r8TsshRX}q)Y`Q+#2AHM#>1~YHKN>M->vWt7S2V7`NfH~kP>+~delY8<3BlH2SlM11gS5-4~oIPV<>SrIU1%Kg$U4twy)CdN)^=8z0bG**xIfEPFXNJ41_?BGl(}$5$(d#M=2$Cp3NlDi(y~PsCq3pc+^2d+g3e+@wcCR0wQxb)3^<?PY}jPmSqBuXHZ}$$$%LfF+HNtAiltCY~O;I>%=;zlym+`NE?7-tg15vbGniOfnR6!(C;A&kcMm6#{W6SU?64$KoX5@SY+M!tK^ysu&&*!Fe8l!09%YL16PlebxQMtfN&*O8ZVn$8)FFW)_ccsCUzhYkC&mU0TPOY)x*ceC|Vwt&gLB-b+6FdMbG5nj=wcl%1|&&1?XGS9AzR}*gzf#5=7XhI0d?9(K#&I&nDC_*?IKP@Bw7Y5kCRhL#_yXTPG<e9fhTj%n}F9zbiMba>Ac6`sw~Q0EE;Vd(`OXrm&l@30+@r(n35EFqSH{orGQg2FY(>&FqwZAZtG8r=@!<nTha!Z7r+sokp0N^dpH~Gq3MMBe2DaAV#!Hm>F{+?d(clEp&ktN5J1GLaAvnPo#Fw=dsLQ!Wq^N)Z`kirCZy^TM`~FZ$`Ll^)n}X*7wMCyRD_~7r<=cMK}hR|NSs_W%9~3`FNu{F=#UIjfB~qH4P<yuZ@_~T(O{gLtC{aj*ih3`~XqX$uWVi=N0<qCfSPGID|tCA?4>qjal{LB}oN}8*41DuG1PJ3#C*Y=rp6x0U1m2T&BSmqd0D~yLMln<%v?lm<JzoxM2RB+z3Keo>ofo**Q1^1s<QGz^C&F<WDR2dy(DV`A!{a1LbQHFL{$QW$<uEkfRUbBzInPhpv~Xi>@I~sX!4;2ZEy$@Pbc@))G|YwULU%OPxDPI;&*H#`miuE4)R=7xy<C1$NiJ1fX2{mvR&Pv1x9_^udK`)Aq_bQ#J*rg5HH*545|ix3SDLP6Q6cHcz}Trh_#~aB`MwH_PFte|;H+Mn<}#G^zRd#*GbOD`HTOSziKybwkc8uy(pl*Seg#$Zl%-O#1K|2JtYS%{K(qFru~V;gnl4apml)!IiP@#@MGA14{?Yw0sMQ@Hv#UWVK#y0w>!rwsEocy`k3H6Hd6IoB)L46HvV>VFDuiIGr*VXR~}@B!PicX<59mMIhwq!?J^fGUDC<+ie^m7;ymmFP0Z+MuY>PaD|7vOw0-{o&#!jz|;oTYXbt_1O*?X_+7vaRZnD{fW6(Dn$r9UZ@m!3^onEY{KW07H-S`w+b0Lx+Cr}cgBV}IbvrNwPXu6#B=BC<5}lDB70Umczx~RJ3F|_|D0dkF3)?O@Wjk(fbK4Jvz_AV<mRY%x*p!I33^8G>!ZF!j6t^(tlrJKaPN&Y0qNmX9*JL4(Z7Nt4?(0mH)E%-DK=Yv1pV1|!)-ec=u;Hm99G1|HpxQ7}xP=R-PKLS+t}Z9uoYcCuv{XVj4A~alxm4-vLym&26jA5C#)CHR?zGBFqF3DPH=E1CVyY3U9b2#KXpGjzU^+%h@B{_yW<Y6Q-~orYc;Sot5i6N+)^tRcu1pj2qXuxyN<8(<EBWB{>X)yj6rC1h3BO#0eouw_*|^8VOFLDh`w6R1#RVr?UVf;B5XSf2l{XOD<`Pz6YQK2L!j=KXK-WF;g*-^55(2)LV7L9*@EovJqsQ#Yb7XBYP4nc?bV*v{@)T|oR7XnF3AE~w4=}Q+N;tP2I%?yrcam$5#`(fmFf~g&*ve!U^5umEhPJkLo0f@@fY@A{j4jR&UYr$j4CjDOn2U-&7_@6gIEPZbTz?V)opn+fqw!l9(<w?|iCEFzt`XzHu4s9BgvU+=Nh-2LOyGh?t)%D-+F>A;o^JZyFBZ<jG=n#`9WDGRO7bfrnpKce(~Srfv`q9Rvhmq-3?~Z(&gC8i+goG*XsQ>l2m}JKf1n1beO~MUoHMd%#b_{u+V@dXh~PgxR?h);;BBLrGTIX*f0-k`X3>(0G-_2urDRQU<^CM_pA6m%wnHj_>(a7C1+qLkLd?zBAPnf(wdHXzC!gUSox;EC2OgbDt28;S*OjV(@&Z_DF9u!$m1Ok--Sr?}g#}eb?-3p<c;%#Khick6#kB>S;j2{?<4U^;u*%fQqf1?Nmufc=^r}G9zl`5B8XNXns-C4<b)FKq3_lGliR5Clo0$8si2{@B9`rs)9&%C@OaTQTq5e$BV9<Bv37kLAV}W*f271b`vjsdw-9cYMjDJt$wQalns4gKwBf{uFu4Y+?loX2YRJgKJL(1~(0h?K}cE}=c1KOyDX~a*S{OFc3sCo0_ybA9};I$C@OoGX{pM7GMMQ$+x4I*o)=fIZMlPwNr^9Y~}(-&NxyP09-G(<m9=I@2J_lf?#27{wvgR3A9wMyed2Q0dWfMXwH{d*a<_YVE>70Fe)^-A4q1ZL1k(Aw4zqXZ#D)`m6qV=~N-8%zcFn@G4s)*6;7D2;+bHYM%n{R_~916v?C0j&|R5!VH6VC#_aj4cagAOKhE**$`O#tmG}xgK#}*F?o$cS@O&MJ|5R`f2h`Z{5LNyhroz&ZymF2cnc_LC6TSFaMiwJ>#=vMz-8JmlE)q5v)>sN65}=+FK{FS&d3QT!d^HsHg-`bvsZ%j=0ongLAU}8~Q7xm+xK*ZPAF3iEJ%Ea~k-4s0v9Vd_wt|tnfV1DN<!koxP!`8juP#Qlr;He?8qx+MK0kt7SJdU}Sb6*5GZakTix8sYRkrwX2HtVOF{(d!OE)ZkfZO8dKDH!!Cg*ueA;DaY^{;2eEqWP0u`6q2$CDoRh>O>pN8Qu{szH$sB1MMyckFv+V&kpCw744ZwO5cJUJ}l!Ogac}MER`pWJqaJ2wP(l>ER;v~3!+LYN1GT-#ptlDthl$Ls~=ZG!^Vmj>!yCrLttm7l$IuY%+=WDV>s8MMz$izMFsOCz-S_jcB!YcL4l1r3a$J)Brwt{%(#18q-nTU&O=P3g3D!ENSP;+#R0VB2#!=!nshshQCp_s45Nd3@53?U)}<XphjK9b4T(UcZm`8CGUCydjSN)e0OSeTFn4<t@WQf$li(fN<XW$)ir@NSkl{0Zp6hhPiQ7xDa0;h^&qi^Kh{PrsACZ1hn$4)MP?G?9Z|Zz9Ki7wVgU1A*WlKFyn}ulq7mdZ?EtT(Evi!UE7As@^L?agc-ux1IPcSHc7lY5THdVUwl<xKN%xH3_CWszTFt6_R+nxo>`!-g(4<rB2^V<PE>9Le$SytLfDxbC7!(W>=tOS8HFu@ZhE3&=tPVC_EI1349+V{?{*P6iUsKD|r2rsDozfqD9$F%!K1^s!k1*e(`bIa6NcZEHtD`5;)ggl<kt8_uof<t-}`AVg>n7KC)aCB;o9U4n~F&s34pfC>UqU(JUgGAXxCa1-8w`ET=D(U~&dCnDZDs(&U@SAfkhQlc+%6{A&DzW|)^c@sb~nU`5u9jnCZ7@kqHL^75vB|1CoHhY~FurZi=fr55zGL0w_p9n@WGro6P=!?Tji!|ojklp8|7+iefZC>FS2SkoKE?AMROEPNpH<DP|g6-4%oX9PQDS61m)8;{4?vvG;R#a80lrRlX&5yUJ{>U3BK={BQ^i7`R`XFO=X;-X6SgD3}kPmZ*6w&xZhO`<eZq9O^U!n!K0@TT9{`IUuc$?`_7wvJOaB?pfDpt=bpT*;kY>}GPt>x7+hc0DA;c<V`QyAra&@b+su>W~UPOo!K;BwkFpAVK8CT5YPF2IYhP;FT-OXu3^}l9LFpqK8IS<}$(<<3I>TjLH&q&(da%&`lBCE^k$o6!jM<2*G-(C$UgJWlJ}3gbhxPCQJLkN!h24u%D_bquL?*ajQgnC(Vyq{E?_mckkCHN|?pMu?Q?;Gg7mv{1p<SLli6!fem~1WU~Co?)20S4axJ-#EK7W!a^o7#>E`0%enS3Oj*((hN*{pzN4hE6*n&6?|i1QOte5#xkAw<h=)Bb{FQ}O=X+yW5Cs#=sa_%`Nkp4}72xy4H}G6vff?_C;Ox`^#t<ynbJdPQpuDi0+H#UtSDe1x%d{OSV%mL6dykDUbUYCBig9miS6x@oHbg)q8Yq35Ff1IPxg5msghs>d6A;c8>49IOhlUfQNMhV+O|FvcLq8AA;`PYjvDtvW2f)M7!xvyZYGqfPtEKkEfy3dTq(ygO(m$3?dVIs3!yed^g2P6pN4Yu$IQl5?aB`3Q!Bvw_2J@ckoOz<7Z#Bptoq-ffDTGOkKPdH;&)>Gd>AvOs4mSTGLa;=T+=Jiow2tOZYy@A%>*knA-ssEr^yEUcMj3F(EG6N{B2i6&naao%;2?f*2lU)k!>}(EG%ts}elyB`OAfwyiO;K?5luKF!{+DXFT)J@O-XV)wjANE&p<Rfo!iOIwt&6s26X%!rloAOXM+4ypb$8$mqLSZZ@e&=Z08@KfH3szod}LB1f<(XN%;u+^)@fu!0yW}+>iF?R?c}>d$^9R+0U`?=8@)wS?SPfvy*!1(bdxGs9BkwwSd(b694y^`?tTh-i~9a8KjjM(^0#pQ&1Y#{ZO_XrB5dsw9KrT!az~;tastY^!y<HkQF$n3?`L>AFnVTHdL(yAV0QE>C8y?2nFqa=9AW;j@8=uuv<`S+1CwshoH!5E7k`3i9m7?Jkb6oug()WzXDR@W2I3}6zgo*&*znuoeq|;=xr)1#NAG_&z-@<$oA$P(&7d*O+0;0yaT!Uh|LI>a(zdDp;E|EU;2nIGu?C^H!Yto(a+ftPVs8Zbe}Cmgu_=@_)<EdIw><Z`S-@1Db>XUT*dYdHSl9(fCv;be4EfG*8N95SS3qOaJmL59YAQI4#uJL?vC!p9L}4;w8QGlYzJSSt$4=bWwjw|58_l2vw<IOEHtxplNS6|UE>goyIu-y*XSuUPEf|1r_YwI`uu2dn~nNK8*;yfF2=!L(*#`L9p?%i_9Be@i0y)$p@I@^99Oc&?=1^y?Tp{%C^8ICtG|+R5wQe|YkLqvNOtHTGUIl_4i`avIBUF<xpf1~A{bq1=N8#3n}$qW#9gggC9VOuASuVR$WRW3iGR+bHocFL>Sg?JP1d7q=YSH#Iy;~u?W>C3jf9dadO}n2jwxSoDU+N{*=%<|#q1R6PW{B+DS+DZPnj3P0T`)RyW>+G4L<G))Q~0o>?ou6T<B;5ZO+Z;PT*a>hLV2MSfG}B3P+a|<?ihpMG7_ssz~9oI!njUw~Ufdzbvpw(&C;Kn&qqoq$AlGB|3;*4HbwD)vVALx>_~n9%z_mnTU!Dmjrhd9!s_`4Q!?i$fZOKk4f$zb%_ni7Yg;5xD&M&pGhVdQM)O<aP7LnZE(CT6G_vPp)oF#ofbew`La@rz+I8(*&CmmrLDhDn(ri*4sAx*icVm3KD}&-ybkK99ol)bp|#^11pGO=yzH4$hD=^l6gn%mA!fL@YvJP@YQhAF(E%UK>B~7WFz`mJdBbYfw(HH61P18xm^YuEX(3Gjs*JjH?z=e%DWh0L5xna6G`21xH}Uvd(Yv6)&=@}K8eIA}noB%ASkC|&;bRq&1ow2=BJtXsuS*7aA6G|>_#;WSdw#*tsV^`5Z9q%;-t?<Blq_YEO3wTd_miZV(?A(K(1UjPol>FqDk?}{lq)kw+pT~A!T6FT&6O(D$-FwwdWISYOGSpSPeI9?-I49*zwAC|?keCDn>tK*h9=T5dE#wr^=W35-ITwWaxhv-7c;^_05)^WequaQv2%IbfDA;-%j{?!5*uMUO>?6`ypkede|Vs#EH?$jP0EVBO-VqzX3EGdDk~|&gZaeZ#HU>OH{ip(N%aCcoXQG(?3e4(!FM83ZWb%k`F{uZ2qgn;)rVXFl;m(sWSkh2(%oza$er6f4^|(60M5U<`#-?qBlYF%RWq!4KYM5!X%b6Q9KN}2YL)#&^x*dTMo(b)rmKE-X_;ATLdtPs(y53Xzo51PhvIrfeIE{T-%(cx3uJDP{?y!1Q(1`zRk)CyM%u?m7a`W*h!Uum#{#I~U<|@#G+>rr75of#3&kQ=LIPx`nR%8WbOaDKK-dw(W}pi2Wdl;uVJjPomU0NX+1+QPP!$DD?bD*IW19H*uQe30)0V0Wxv?*Ah%GT|cS%^LMCrsbMrJj{aWkUYXV^-YktnWgIv99O=)x78?@lE`%|gwxm_Uu;{sYX?J^Z9n-(&6kL!t$UZ7`u;Fz;+6I3BJ_m3hYhwtU}^`{7vz4*mWA)NaptHI%s1DRsvOn@o8wn7TbfJK-yCg=YHF&ewcy*+wfua<#!9^hN^);jIO<=t%4tkEDLh*+Zp=eaan(v@xLxm59TrZ8A=<wdvWmCBfei(2xw9<#qT(A{y@46ZbC36~L)fqLrZvIgD;R$K$V3x&R?c((QPn6|9q$>g7~Q@b`(Zyn;1Q6F!2~B%1_Se<Z8xtfu4!$np!^18i|TxomLlZ4(>>K)6o6KSP4ImxQ$+tn<QveA56kOf8%dEQo;T0CT6JVp;{QWaTRR%SiSMaNc%Ar$v8R+{V$r0(0YvV?mk(00_hA$0iEu-*wQUjb5sf57yH#Ylg`sP?;4s=(?3RwFmkNTdrQN7+GO<Uh4JzljCIBJ9tKKmeOWoOd-;~e>lYzn`S6stDR-#VHNu&N4(!1A5!EU>_OGPtdK7F=QXwn($Wr}-Uq3i5qH&OZJO^Sb?;!N_Flh&Ir)9A{wfJlfkw>%tmirD8TW$bSFQx%VS`)m06F0JcQ!C_DQ$Td-7n=0feSOUZP}87HsSI1ext}%cv+ZaP4ZPFp$o3)xnD2gZ=n3Z8!lKxa8w-lLtVU@F^*%i_3(xAU}RO`9Xj<Eh*n;Q)EJUKQe*dUgivD4_%?`FMtEA?cT>vdGEWX{4Ab;HPZS_x{Wg{C)oFk=1*0Gx6B8IKxtK$$O}@@<uD4@`$N*(-PUpgcinpsREXY2UBcHnyiWv9e+PUn3PSU~5j8tqYh=THLvZGc`aAZnGX6`gO_0iemIEZF^Jsw#ucXEKcFEB^__<FT%3fJR(Yr|_U3Cy<jokGgZn6&!+7SB4a%o*W8`dr*Sg#X8y1o9$9sc2IS7k=7!5X=x!z=19GyD18(iJz360PqqOl=MZ5BN%R*Kv1Qbj>XAw7G#gOiMGAzdUl4qk6{&>A}cMz5sqR$3$&=hpGH)GzrW`u7ppf3+dl=npaDDN4ET8ell(EI`CtoTay=w-l7Uv0bwz5>unMg+qEjq)@lSJqDjX+%5=saO!I5fYXim22SWb`W5u^H)h|zQ^nNzyGIviz3@yH$GoOuYeMD=C>EeYnhz8P25DlnnI>Ht^v#uZ|0KNA-{*s}mrMnso-*9n@8@N{_d^meve!y+xl*#k-AUS5XOAoQJp+Pu$NQq9y=caX37tGAbgqugWR3{?flBTvQEl%mR`Ed_?`7#g)z1n#1TvnQToxdXS;h}^*SSQr&J)y(=OPgEk5TDj$Vqeh|3-UnFX`ZiXj7nsW<eswE!?50Gb>_J-^%JmRi67+b}a4}*MK>hlsmd0AhJAweeCJ4l*g1|_FLg0BEvP}`>z;SiE4DMZm%D0G-?XVcI`oSj_hZ-)q+e1Sf^oarpbUwcDvB^p8@(l&;FbTxUO$iWK>Y9uJvBUZ^bZyIuRF0^ly$&RP$Q-?iDA3FyL+Mb25%~GUrly1uL7h2YxlATz9By4b)CdY_5!jtBc<+a-IZ(WfJhS-Fof3LsDhXSqAmiFSojyWQUp@REX$E(|y{0l2>ylb$G<2-dYx|q#GGqUi?4>tnFAQ8onl}<5t<#q|!D*E`2%Ellbw{er;<|t$G!l?Gd)9$`0>o5q_HN->_cpaqb)XZ62h{=MT5LjnC$PM+5wCB@@6Fd{!u1Lr<x>U7i9kUvEjfxQ9@i>RsB8r*Cd*1Gu#3?PL}XAS{uuPQb~-lt>eGu}Dtv?+7(FfL_fmRzM?Fd8lb?O_ft&TIZZ0-wn!M8FZObKZRjY<?j?)MvDxqaJDOsYE=|qR6yeynbc<Lul$v>%?$h$({+l^-+#-_n(mE1I2D{pcBl|-Cb@dbd=P8NAh!9x*%a7{_O!UAwP5rB!K!qF}x8oy-E<2^4;sJ4Ie6oPrCy@j%iB`M9ZHw>kQF!t1l)F0Y7$0a5z>%wWB84t5#qzKlqt;|M5OLy|wrTA{%Ru?M1O{f?1O>16@P@%5WeFX$+9GTB`dCusHyaI?)6bnaYHdbWcQ2|$ylMbR~j=Sd~2c&DoeF>7eTFw<x<AMo|`kRrZ0(uu#?2XCNfQ~Xvz{bT-7^}Y{_Mo#9`l9{}*@+E?#Z0}og5B)ca3%ULWTf&c`6p8~ILN}Bu;QN!r1@XXD8AMsCMG@$fWM{%0<w6q&iDc#CbB$qHX(Ec{~q?J8b#yAv)K>`k}rGG%kh#qs-?p<2BPwMso$X?I?$Iy+dsm;x!MKfr6pNp<m0>a@#i-qT<x{{7A=J?u{&qbzg8AfcvZMVO7+yhrUr!WNNem<sg8;tfPjA_(wx#-iwOa_pKK6ZrL%Zxw)jx7dxNHO{@bB&2&*#x1kKPv98V2b8oGv6xbcwu@^=O(IW@i`x2M&PQzqI`xZ|@ykr-PS=^XX1TB_-c$8Th%|K|^vZ790s%|a9t=F%x}E2DvU1c{O77yQ*;L4}2STqo2~Am2I!C$`&RDdx60S$-t}eVuZbfqz(H2L<Z>7aqvw5HK-A;&~dJ6T0CmLLouIcCpe0u2$Yw45-mnje>R0?XsmFteU6!D*Xv;0mCWIaw5qE7g$Ymmn$A$B|}XjWYAPD!$=xkiN`0aUkxeh7-V(wbnq2D`fQX!15ovE9`7IcBFpOt-Knr+BEP77tDG$rXNz_!*aWKso$r@m#g!HDXmNpGwYh*;<*Nh6t45jm+NM|2l=IS>qnkc8h9nV+v_YDl3|#8n9$SW}65e9AtWIUi@E-vDMA!4~8)=&$<7<k$uZ*-SRv;m<1Z>L4m@pYgTbi#+fDK-eo2Dr14})CyoT7Ql&mRq9^qxoZjk1Cc0>1^i;epnFP!O<1RD9)#N;e`gMVj%k#%&un<wISQ-lYoCKyS&g1{xp+V#R?KwDV%VCu25KG@@!&HAa-bmqG+_?<0ppgs?}tRi}J*GRK1c$#&<YqQ)Evg>O^ZPr9@qA}QaCbK{(oOc-n>)cELlCyzSYf_nhW8?L>@Q02Sse-JD?--JhroNwUw;7COlPgME~ny)C;jDO9VNj5&V;9#HDJQ=Uc<IE+SRG@FGiLG6{pq_VMVxkSMc%Q+ejy20tpoJZB+kNsgMN=6_4f+5-3h}WdBUrD0rwb4v?Z%>@HJUbk2|%-#7<=I!T{H^_z?RTX%a>e*Y5Nv%zGVxDel-^2*{n`Nj7@PsALI{sbTm=#O;J~#R^j01U^#<W?)@YJjw~ku&{!)mF`?Ai*oOCnL^sd1KS7e9$x=X=`7EDX`Fd0$hyi`{g;73Jd{K52>wX-&7W#5b1c7<Rv%qdbe?CutPz#(5rL`RPiw_~gPYD?e7^3Pj#058~m+X?T7n0UTXYM%%u3SxH{$EHkOA?C(b5sfSwz)`I#RLzCJi(UsY8de?P0T=2DS&F})FN3rkT?GW2A<qgDZ>3yT%iK;+VG)<fDpE!D>}?V(fAe-Cl8VNE7O!5`g_``h}8%Pp7{64t5HU}OwxZq!sFR^fvBvnmLcn5wF|PUFh)uJNqNM@AyU}-BGdc6J}pCCVPs=Ec3}WX?bvarNB)ZvIAzk9i1SQ5X&2zV!-d##{{#ejQByu?koQ0e(Sc%9xfs*{{^-g<CL1l4El_}V%)-&NA-sm$0%RE*-D!SmMv?R<M-0_m{AZGP$mOt!*L8$6IXx}JxL9B@A?nC^3$m8MWWcEwFD%b1k0AEiXj3U$t*o5t$B7I@^x$CPo*Dr-Ammm!Ge%3&G;*fZe%T16S!C&v>DHVxjQ4*c7TvfBLHGsPi%c##x<GPle$qXoA?}jP_Yp~oC?8_d`?<ykpLFP1M%SQbeZ;bzljzRj;sF0KLl{=>k7OK!I!ksJ@1nO_5y0V~t6+nLWO1T9Yk*<R{(E70GWo-~HC1P<Lh??LiC|$M^Rh`nyOBKz*$AbJ8S_lAmw6+bm(ID*)C%v-b7;0@4sf>;HXR9-YpodPjdd3guwAlYqRrX4!uJall}D^eV&=*DgKIn9?(UKe!VW`F#-_`WEDu|9q_(&=A?%h2d&uQ2Y!s3|>3MSIGNei(mBNb!|6KjF5T;xgF@!P)7kwOvX49YlQIW*}v^bZWKo<tau@P`_3SX#kOFE&<BB$Yqzu{yn@O4wh3nsMp7Bj9z`v!L~n5!&+>s1C`m(pC8bYvC+mk;lqd@>7~lsR|je$_U5WiXP1yhSR=&o$58348O@d)P8@UDFdV92!7h30A$Ad;|7T?S=;RmzmP@KTwd=-VIUF`aY9Ossf>jck(7}d{cyi6=@h_fk<1iLa<YAA-Y|oDw?9Evx07#T>$Jy#@Q(aq?VbG&7+RpS@0bYFe<$~EE;;Sug}3ShQ3K6Hi}7>fi|TXEGdu%YA78beV(>y9CdP#E32UFnHs=9$!HxE*lnjRT`q+~SE|WisXa>>i-l=1h(<uLJfuqN?3>!*O*KWu69*LvjZvy758_?>R=}0Dm$X355AaEOTIjM3Wrpv%_JZ$pCqcM(F)+b9^Opwk$Jy2kvdM2bY84~f?9n&n3I0a0?k|z|vN<-5evv1iamHUyan;dr8*v;i`%|$wY<WH`OC1ExnXzHHM&v^4Qk;g12U0i|-fGWv;mzgzq%O`0lt&kpZLE^nDx}TUIgnxE-^q_iJ`EHtq_=Q2ph8<{lR)&z;)QpJcqm^Bc!Fsq@P2~V2Jc4}U=YKvhp(O?4fM2Gk39ADPKhM>gyEx>Xj2;b*}!S?LBRr9J-%|s`4ZRith)|Ev#Mc*H&p^{8&iUHt{%t<pW$*J1T3Xi5zNSQ86R=heEr%C{AT@i(6ciqY3_*u?Dqn-ih4+DmVSnaN&N8VR0BqdR1rpC?qof!P&a@z5+@~8MSd8i!5V+@24-5fl22&loU0K`h58Yf-R?xl*?#Lgg&5RpMWTzP3wO434cJ*l)9%-V+6z%*!k&)c?^%%}|BKO1GQXDEf{ey`lVzV5v)M2V>H{~{0E^Y-NOq=wDcMJk^Q%8t=2b!eE*0CZ1Y5q&fbfVHwDoh3?9%$BVTKnrCkX?6%WVROVZ#Gn^<k3=j@C{=yxTFt4yV?BhM8KkXvM^ydWwMv+@jo%TxP+zpwlY9c*cgMa$q*4FTkP<n@Qm=EH3Cp;AghJ#Rm|pd+xT-zpEpH{E7~`^`ZRxPDfvkn9-^17+-VV+(zNb=D2Vx`Ru8ME84ii{H|}{zzqQU|MdqArS1jxWdkk0k0(i#Dy_b{y)w-#{sctaHmz|AHyE-|uyf!K1%SJY1oB8L9bs$xkcW_0`ZE|2n}kKbVZ1ZZC-aN)USR}nQkrgjA_BBg97*a4nSzUO3tPOxf&(+3v;kx&QQB#4o7Ra_ys8dmvuI-P;r!b0hp7TLjK>H7BZNq0&Vpk!=`S795z*F>2sF<NWGhnJ<wQ0Qtukhtcijg?x2Q2~2Gk_aHQI#NEFEUM6U;-1M^9Es0o(MTNc%+OAA95Ie-HGS?;#dg>SUix=5xfJ)!dO?=MH%2P%uC6XAUqyQ9zm<oEP{-V+mLPL=SIgu@Y$<2*i+6iU{L88Cl6>Qs|e|<C#XtUMx~O_hreKN=l@OJB0VuiJ1s2v7dUDa!}&kWlkY#*V+NcYx$ERu?j&UuA`ubi;cXC_9S^alnPR<S2>UY*%JV_5Wp51JLQ1dZLgbQyxWdI>)AC>;+9j0<}+qWneljn=A&ZKB;^0-|A#YH98PP-c;*_i@hr#);^Bym*HP%iwKwBfii$tgg5Wumr+}&9H+rpoK-kK`JQ9oa_lPI@QNf&ke)CbDWWfz<y=#Z_@E=aFngEs3+Ch+1X}eImu%_d%R0QKGgNMQ|e32SHw+Y9HVqVnNBorREX{6P@68=gt;{k(`7fcD~cl?p(=v>JpYXG@)d?SdGB!LJ#f*eETJ{a%D{Q4%C`3NYol@9LLmulXlR-#)_D8>Zk9L#%pv&;(%BBmvOO8~?gkUwPK@_d;U)7E2AEt5>EBEK=N;+1Ar+k0Q%#lW^>jew`hilg)Dx5S6HB1ypJD0mw=2OGXF%Rf@(FhPjZRGfa3Ayu*Q>eudquZ7b)aX8T=ehwgiy?&nF-Nr$)8~o>_1d<Mv{Oi4tbQTQPMg>duRJ1v3M#l?RMI?~_h+*i1kZ)CCxxE&Tg*j0JSg~icyf-d&W4HmV!y)iilUDh>#qzzxpOB|sdT4a=4h5OwBv9p9I+x54J%py++LR8tL0AIyZgD7e)rvd|=51$iEk!lX+jJpF;>^CXl9MW#23kX781lEEXVBEu0)Kf6Cx!OeQ_$~hv4A5HINzpN%}prjg4QPVGYGW(^wx+WK@4-*rDLRPgG>9`;GKytG&v?@u(LMYZhl)Y?TCx>T+8%<^01s(y{?(CEK;i&)<;tu&ZZ74%l~lZ7qFT$bs7`S<nX!GwOjfUBM4n7$jA3}w<|)&N~eDxZ3FP@3xow{A589Y^qBT;#W$SsQxsfP54Ao8Jkd52<hwzJupCBTDC%_0g)o&+z7HMFPlF@#L|T_w>As?yBZ(Nt<P5-Y;K)$!Bo4%iZ>ORqHFP#P1kFKDiBb`4bLaba0fw~nO`JHNn|p>k_|osx@7kP-)#RRMKwzus0Usr#JkmE3sv#oJkp}nN$CMXN7g`QDAYAvp-M+3#SVFMyLjj;~8(JDasU-Ms2H@bh>bdczNRGT24QS|gnGKt@F>&!gEoP4#fkc#}TL0!J@X1~vVfv?;!(-<Xr&?)7cX+6w^x=tpBQ&`Zqiv*Ac))==DEr-A9JjwMKJA7<91pz|J0ceeCqfvX)n&<sb@;}>vR{;iav;S?leu)}q=5Q8!i1Zm9O*p=p-<YcanRay%2)`1%n2tyvq&e7EjEqd5XILEwxv7DU2xp3^pP6MBY>qX5j6TIR2#Y$B4;3m9J`<Jp6W)(AO3c7WfmO%`tf?i@g&9{l*^MCQrDR%qlh(1$R;>beUk(QON7@ows4s<LlgmO7$X=e$Y7xmPh)aC$I+?YCZNS%B&Yi(YIlMX^Uh!3_JKPmj7O|ar%(Pb*gi_tp#?;IkM9GIS|Q}GK~04LLOe{jkGi9+g#LE;mFAxf1?vnahsj*%3X{rKJi5S@{O`O3JTa{{hit(_*&EQsO=3d#stYjoHahRcPZy?N7l-b3A^9!ubPA+ii+ieZqe8tiOUudF`PJxDyGpf8$--2e+;&)FX&qr5p2zZ&szv;rkx9)PZ|tF;$KyDm==TN<eGmE;09;=YAUtz~LmOBCNe;E$GHG`AxY`v2V{DZW>N%nhu&VWwO|vo_%sX{mRZ<&T9?7u+^ZAFUBUvS4Hi?07ccRo<ykNth?1bZ8Rk#*hx@RqPvF8d{CD+^269p!gKFWC}*S(T-0D&BFH_PHrgJpA<S~G(!6m!!J|4tscjm}L=8_9r*sr-S%Q;JZ>?X-M9YQv?>HI2M@hqS)ZWty^EjF7q%3++g#yUzH?2n=?RwbexYwLEoK3Ej;srVn6xxj<^>1r<{u6=u`L{s?+}Ktjik4g+c7ciM)F=^S@&{3{p7S5kX%HNl}I1y9T)$$1K^WlE&@L<bq}mE>$}NX@B}RoN5?a_9XedgRzr?z!z#Wh?4eGDk%2-D}&t6$VQX5Hx<AGzYVJ{-0SC`y==g{zM<>qKb07z{0RxVJ9V|u;;knHj<2;`miN6Zo76A;F($whov;|21n45d+NJ^S1TkZf~_D<sdw?Ff6W8e>IYe;jbO~^*c=NI%yzn?#cFNK(-yi5{3&)0n<Yd_Yuc#<%Oom|s9S;=F?4EP>IcPTQCKQdZewS|l8Z`mxKX<M;<lzS;q<>S;hKrvqt(4FJvKLp+EH0Nyojc1>7Kk)EouD`js9&(W3S^m83k`%({b;zeeCrL7xS;$G_@N*32Zx{DJcucyho0+kW@ly+1O#1`dLF#E{RMIbRhk3kx^s85a9Trln}oI%#n|#Hle@Qp*vq*@j6>di+qF@J!|D*N<g7UgJwBLJ2JZnR%eRrQ4XxN$$}PIIsB?QlpJIY1<-F>Rz%c4aLNKg+OWGEGRCDe<$A#6?bO7h?LyxY&V)4K=uNZ40E%gT7~1V*skTE(+641?2ogdPm`R^7W$-t}gSLKefG2HR6uvQGP$1~P%-=}i9y;JccHQWW)|J|B58=ulZZXg{k<0p1A80lORx5|ZM9BqHWuO+T2eV%t46n;3cxCE59?<gE3W+jg+{qb8=%A7Q@b(;CoD%73Sf)nU(k%@?GZx!nEC$rDW+z<yaG7Pg-jGkW$kvz2@RNLC5MY^N&_qY9CBUX$I3bafKwhK-i}RX>S1ttJf)<2uYK911dwuUu$8?k;|G4~_1UKLrNv(taqmG~rCCI@&jVf+n4NYCa1{?wmzeE^9<<g4`z{3#23V2|MkbEASWE<j!-P!`{XXu*MC1es0m1GGkaUyEqNTCB2jZ#*gkTfIbCs5SrU<fS_c*8ZUgupkr@@m{`OtMZJ%3Mw5t*8KrqA=RGQMd?w#PiC@_6=@PI8IDDt=akDusM1sxm!f&O7e)B#U?GM1EUakV9Qk{f9S8B2y1TP(G$_*DBW>Ag=@4kOlyW}I#6!Ed$f!e(j+AET2-!Gx3+AE;Ff3gFf@vCS_djZZ!cm@RSlQvq|w<#=6>bfhGm>Buhtp8?~Y76@Qwk%M*X`0)OH`1K_%QHj=G~+HK@TqC6pw2!LHf4@1+A>yqF^!cqcIIPF$>d*=tN)&%BBr<PB6l*U>@R1;eMoGE7KFhG-*E*|J^I2SW@l&aQ=6uaMR$-zzTOCoTAAp+O105kOg%hK`n}8xLavyK{r`r~J)iHc_h{3*gk|ycRz8%Q{JYwg2$t{z|`A{*w<0Qt!qc!R8&mWF`%zr|HZ@R;E}(I%u+055yyoGojngURGgcUQFW^f3*V26`VadX6V*7%}^`HOIVJK)}{cbL`#{xP)mrCJ&i^D2jAx=m1@NwR4S7QZ2wR%Z$xjX1*CNq9AJV1RmSXC&Yz=}p<o$0x3@u704^_y#o<Z6Xi<=$!+bpBjJ7g0<5AXBngYTzITi`Ra;h>@DaHR#&AaDq5RzgUp=g&Ai=D}uZBo6=DMN?0at%gAPb)L&*T_4Pt5yFY$x@L*(juGMN@q|^$ZC6s)jq_?kBnq3>A)e0b-f^@hJh)KgZV6R$Y`(7%?Gs#DJU#>5kmx|jGzesxVb+2{RkIRQJP`k+hn}15yC!k7$#cDnad%LMiy||20eQeJHe;kEL4?mJ~-O%-%aJMF`^$r7}{i*iM0pL{$8!`(z((RRg5)g!7T6t+HXQ#X^QrKIYN$!C-{5=!1>I(0*)n+NZFClT<8OM=bQjZQlz8l{PO`w2DMqp6b5D0Y{RUG{PL}i3cdp6Wgi^s2YWUm#NyjT>a4erjc6?GE^yM%e$2;6)(gcFMs0PhkXli-0hExRl+&M=!u|a@K!n7&=1J#Q7^cVMxQV0M01(jHN2(YnFI0mR;BzFg&PF5?*AaHiN#&|A&1Wev38x{G@-`~$;I8;0`jEt~ja=xp3Zo6n$CtU^8eYbp4i&P!)~b}vYEu-<p$gS6v^L@rwc=K^nVJWA-x7thEgK=f&iI=Zpz0b~Hw0K4Bh&tajnOEHJ3MZXfk!<Qb__D+&&0F|CNoI$_#t)|iGRq5z&_IBHXz9h&O#Zg20@LOU3S%5WVdUcw9vNz!40EhusDkL5N#JMJnV~Cb0R;zt6SL3k;HaN9Eooty)ZBB|9U-RP(fDTqG~EE5CD+C&s;53R!ac)21@4v&A=w%$SjGjf-22PBINDc97CMs+VZb$+GC<)?h18`()K${-U5>*?xlX?;rC7;l{{A{E?yScVhg;<xk#sC?J*!otU2>f*YTJ=m0L8ihMHf_TV8$Ht36aE9+qa9ZUPwLAQe{F6eLXj{luhDzN~8irfH6C_Z*b7mF|2mppzL>bqa^WXGU@3Tx68FXzu{M%D;H$JQz^OJ#Zj>oA&;aOhctDy++9w=z%!hzvrg~6KDCQPyS7+qd@>C!Ec(6h#ez>>ne$P0LWNU#`<bOl!yU`w5ec$y{|)D$l0@XtFTSy5?li#&<dZ3;xMQf%F6m4nQ^ZQKyS*Epfy}WXpewRn&Y)%&1$jK>bTW+*r5e@BQm)VVCT!SF--8GnwM1Epk@C?8HM1~aopoEGsRt+!iHyO9gyRq<$1zJ!nJOJ2yBReil0edct_}76!Myg92b+PV`0Z-qC376z|Md<##d$mY1h-vBl}A{!V?azq(RjBK<7AP--s!#3QQjr{Ne1$+PS88#+u;GxlzRlI@41noxR|0&~S<t!g@Z93Qe`@N^IExWK3*qDR+V^mB3C?CKy#0I>DHdC!Ejk;@E)=Vb=y4{pcE+fVL<0a1mRCx1ZRfq1N)40}BNPQ*|gPrCcp2+6|SiO?dk#IT`Y>4I*bz{r+i-j!QexqgSWuO>ju2iTWqkl>3zg2%^1aHj%d-QiNutzl-w|6E0+34SVC2GijH~S)Kg-voAzRi0pO*V64*qOomFHCm<MaHWKPCUnz<&A2SAhCZ$0<CJx1E?qN5u0n<4y++s2Jo=y*S!qDS35eT{roWgw@A^;h&N^S;(GXe_0Bq2E<Ye*dc3=j|uK!EK}sewB5PY)uDIK!e>e%255eQ!WbOKawqUzJj(lv0ZPa;LrhS&<q5s4Fl55dsJT;Q<jDDOMb+T$YHbazG2j=UH%|zyLvG1b9|Pj0>RV%Ia>gNI*zySy)(DR25YPlp2jnOi+}lAcoa}AhxO`L$uL@2N1;Nnq;@8MbV&0s2h2Rt`!yvhgFqIT&=SLU2q%^xmtTrNRl!>&*OPGcw=-tDj3J>WqN$y-K~2T8lEX0;2>J<sUyZmq-d`{fdxH6Xo+v+OwfXGvK@i&#*D<OgGmr<@K+!4vG8;(F>bD^%GFr8;seDfIi5b&gN?Kx36OE+lT}78G{luvBWj*ZO`aA@7>q-*bSx7jsROOGph$$OYG^DpL>kM((b0#aq0K>SATd&*Dt2-)bn?Mys>{Rs#tCr(<49Cc0viPo;H-weZGCy$D&$kx9t5(#`u@3OpMAL_{MzaID6_l^w)VCui9Ub!O?@F;c6RDKf?Dq8ew}jj$F7$(hE*vFbF_HR{nk>Zd2$lBZ(-8~9p$}gQ6P|~53>7p{Qj+GwvjgL7*xp{L>RjdpS5pgPFJ61iz9L)+@2xRv<~twNe$L}u7>%hl`pw9s3Xh(6!|yU1{p65WPDuwqh93oQ<PJZ)ozON*A7|#?E9rolRxeV=|xC>QI;G(vpRn`;JI&?)r`W;#n;_^2lK6ds>@6v5EoJC%$8w6x|8nXx#xbmOc0I-;sNoRO%Fzj07a<yqntiNbrHvpUH=8D&8zKlpZW3h*x!5S<<F%%_SGI4=&Naak20*lRw7d3_+8!iLw}W={-(L<ah6O)w2Oh6SgYAQWwLilO!N$qkbu0b-Es$={Wn);Qr_MCh+=}Q$%&MclMwnTh0Usq3D=J)BjY8eg!4dRBZp(LXmH4!=W)K?B9H<X{)5dA6RfqI9BeNKpas_QXH)x0vasl1zkwW>%|l|F_(->+T?o&5mgio3&*{p>lzo<ZBOLlxDLO!`wO!`g)LjykX!S!2G8bv|C;3UpXi5Dr3F1i^y5=LPX(YWYdvNp-5jkb?*JFhjzg#X7&T`!6esgv{4u_)v(Ow84ZYSzmjO^R>b=30aTl|rgIMc~rk`Wh3DkBY0RzySu^w=qr!9)oTaaGe**Zbx>v?}$fP&nxG*s>C#;oQ_pd(5y%u;ll8+m=!FCAELB<LRq!Vq_K+Cz7*}3P}cwfi8n7rGz|@16C0&Ll+Dd1__ClsIIJPtIe*lR+h>)K-9((Vg1EF_#o**U!<+Y2oGplN;o|lIU5}vr!f0H$>BqHPjjUE?m-Mye7p-!K{BGO5Z;PrF1PK7g2Y4t1Ch`3EU2n@9|s6B9xf{b0tp!*h_C6In3y6W4J2(IOG8bXd>|4P6Oz;=A>3dFSP3zU<V{Sa!fWw76tOjmNjDQkZk8l1DIo*y7xKTR3Xy?C#VYj(&)>G3|2AD;Giz?ALY??we%$akcWn^RCjItp3kH}-8VwAHOaPVLt2(&ud4u2MefpEPL+7m?nLwKJGJTfq)}cuEy?1P>v)3e)e%e!dyFW8Xf)3qU3uba<IOs_=<=oC+uFN)jW6fOcx%avQPm@$p(ICvPSdCj5I592-oIT<Gf}Sw@<+4+{Ie-7VyxuG2^Jf0gC#uk>ppl&~DIjS%Z0zv~_Z<|WNa&0$)pKf9k(0@C3;~M1F>o_5bQJxzP!e&G$i6Z2uTDW;_Dj<KYRnoT-AucIq6_IQi@SCs>87&8-K1`s>N=ctcVlg~s?xpxh0U##^A2S0AMdHuka>dcr^U-bsQK!V<>B;BK@n|BulG4kSM3P}LT+E)34e2n<qWeEWinFpgFp&J6E5_GkEe#pFN%QpSvpZwmguzwo5IE|t=>(3N!|Ki&>;>oGtRU&rw=LbHH_9PW!mcqvrUyL)NECVWrhsIQOZx(b!AWsVZ=cgqSSg#ilhmm-E)uIeYtzx<7C&CwV8uV`evo*094}5c#wDAJ%J7TWk@7SasCIP+JuTso^$xFy$_$=wd>bhhQg`>3I;&DHPl~w*vg&@-Q|NWz5Bp{n$Lkjf_z|15=0IXG&+kTrje#9Lt8F1#AtbVm|!i&xKQCvWb(Syl#tv|X*J9SM<K?A2Fy};aAA00Ho3`2KA6pvYgwvQSs-aus`MrX#^dfu{29GduJvF!ctOl`^E52P3AxF~A_oLL)Ul=(rABiI46R2q$N?Lx7nV-vH5Q@LC}}oN!&nd0wk1r3WdmUj$O@W}psFfo6s!k>@npvBIM`K;7-Of?No81!R1C~&`e=?gq4OT}fq~S)rZ&(bh5!cbHIfHFDkfTc9$19BY(X)oa>=o^#7=&U?vP_zXh_WhfGZFz8XizcC^l#`3u5Gw8jACf=>m9<qA4gg8_VWFuC9dtS~qWUzhmlBGok8gslhAJ?x)(8lC)B~9j4N9`%)8LXK&|V6g!-xR+oaR&Ye<r8McMlyIJ1N7&?6@B33p@(C3?a%5~=d{P3|=2)k`mpH-(ug}1UxS(#0i2&hc@?q}bYcNI=KNm#AS+y1)SBiOeR0zbbq=Nfw!6@S6B0UCH#qb95{gQ4m>Y8ZkqPKa@V1CatK%Cqffx}X39o<u@ir>sw%JM**Gfd}VZ_}s&%{Z+gd9MuK|g;;3~lSxCA!jy#(NAb7g?uf)C6RNE<?5B=f`)l9y(F^2IWr=Vw)w1n=`miyE+<f0-`tBNoz`S0d3KE5VRrms!z^HV$8OGay9<x9IARZLT<k4_2lthUr?mnae36;x`#luJ?CQe}yvWz4M6c`zR0fYbm2mn@gxdLYK)3i9l3l4Uxb~wNeuVqrM^#wQbsTiJKZpBbk&f~87_u`fC1l*skmPO+EA9yE+?l@V9pHHt1h$agUgbK2yd;1lXtVb2y#ynEYuGBKUyYGkWkp;$FV}T+fD+Hf~EhXB5%ni>9BWI?y>3HD0lbo&T-s9x}Chi*1>MZw;n&S`+5aFBKMdT?^ZRtNfRNuI?*2iN-FSoXqhQoxNcbvxmi>}{XbeBdv+Ws_{4kLN^<N{%SPCa%M!vG6#b5zmq#VtyYO$WzqmS;c;8klDT8J$RL@AaRjQ{&Uq^owvemsAC$&FY++{dQ$OtpeFkxN&$813G|YT9%fuE42K_6`Y@4%Ktz(iH~4?A3e)ur;VbYhCh?BLG?lC9oT}Za(*zy7wdzdzRr&PrfS<nKllkw@|OzfAV#B&5POFl+CoLXg^ESjqYSIQWi5+yWPv&@Fj_@hNj8vkKB^0n?a3`hFhLEjM`}gnGE(qglonxvlW^*#es%<AHZ=+Or{k(k+R*^x0Aq>>s0J|tO}`s$|091<DzhAkKw*UX1e`Y&GPYQdxH^Mu@;a*DxvH8;n}Z~5B3LL;QM2%>-I&vqNEHMo5;U%HFma-gd41Y^qm<M@vyIKCWcBi`J-hiM38Pd2J?^+)wE|{t7kF_T15<|A4-CtAGEjp8RM=7K!;2**&z$)bT^toTHTwPx5Gx;{U!M_bGrUq-HqZN(8wD}`Fn|0TzF#Ad1F#5zz)gH^?mVykLv`980+H<Jm24C<;ogNqZ6wE9F>p%iW0z+rQtF6eZu_?*7EdbU_f!62BH0;xDK<VGrEPB|p(G=4@CJy;A9S5mI{?*qHRn7a8)Yo@c)gx+A+Y4eJ$aw_EPeN>H|SMI@xLCa$Ry=}EUYk(K7@5fDGbcvirKbHYujEXZ9}(d*?2a~8fCLcw`W51yymt&KiR&0%NFQ~<M#Buyn;p?56ki@ND!-0Ywr><g05QR>?ymbS&u}Fsd6DYx}Sf*T^Qp~uE6RkSjlTOs;FOvJ<Tb3IH!{{BOF2@84BOoDO`hL1tdwEZK+~{&;-zKuJ)d?f5@26VAr=Xcj2MOM1%WZk$oo@=LOkhv8v!KU1K*n?U=y?r|{rZS5Pdk$M23|%M>Vk)fE-eOCW!Hx3y){wtCzh622(tL|8Fk+Kh7|Z{N|9{%Yb$j*@S-(um^69W-TfGoLO1318>Y@f9;Lv6M+nXx(QN41Ww9P)av&#FjZ3eB6bAPkB&3;0amfB_go6L|tCWtxi8`Ua{)I(x8}qe_M3^=v`+K#dNG%6=r0w1TnzlPtc;O>0S#YOfN4T9rO}mTGc{pvCdoYTODJJGU7A&wfkNqz;YE6W@q$rfAZ<df?+lyb%6E+{z*Azum^4{;1$A@R>S~eMpJ1FH!s81vc`6psJD^#3=zqS^5J^MnN8eM&a7lEW7@>C#$a{>O4MrM1G!D`N>TU3pE?UW#C{lIy6-yWhb{2JIo8#u#IfZsc^i{#12dvogwsm{1`JvEu08nm@j(~%Ut?!+PwXiGY&VfM+8|}pL?b$2+QOy8u@Yup6@2ZbJti9UHE0#GN!#VD?F&T0ZiR*`x82t?2!X@Y?lr&fW;u2UmiVByI$r*A%o66CBQIwic`{(wEx)9_up4-+kgfwd>740$*1a>nNLM*N6=h=p20bp<4pE3C4Ve<m&<N?6E3?%adRbr5<Rf?vS_Um#988-VMFSWTu>znWJoavkyDNCtEA6$k@Q^SxGf@}KNPXV)jzA-T@TnM{Q%%S^IEg$!;$`P0{sz7u|8I&6c6c_@o(R}0JlR88*oS)WnH)+a;yu4ufm0V&V|cZlv;eN?jCXrVb2+*x%;)MK2f0<Y+ay`qR2yLf3oR$`As5JZb>z*XXA@A_e4t6VX!1_)rdSOP@&g&Vw82lHoIxq>Ms6LcpHG1BnRa^GufZREW%1Ka6(`uT3?0RGV^iyAae?gZ6Ob`m|5?)hlV&tt1~1NzAN7>&o<UPIj4NxU@C<Q%;27w22lL)XHIO1BB9MuT^`4c_HWj|Y1kuy$GL#ck<z`?5gD@l@y36`<)%Jeyty7BCU5xTmT1ZGT4>BZv^j1>b6w6lxw044hlM;SU-`09tJJ<Z*&@i-~*{`HEqrZ`0sQ-7;yQH$TMi!S39-tyoj<UpZu2#2-KDNH5qOFOS*EBK<UG-`-J|_f5Pnj{I(R9D<-7f@v!Y!VU$dIH?V%HHM>W)8(<|;~}$yoj<IEwk~kYTF(bb=bhq)%Wxr?54DHg%z@X_GDwaKA7(f`xF_>X|EgEc_G&5;)%@(Xv2LPD8JVff!BjSIuy%&hFfiq?GI=6IJ|`qopKQt}Z+ge>A7oGN3tV7pPc=TmI|rn6DzB>C*OQU<NBT@L^un?G&TG^pXb~*Dhn<_qbsgXjU7uv2a+XiS(zYuR$!+X=SVPfodWjMe;<Aij(`c1-36u-pI-2eD>BJQWm-89+act2MnNs1x<tIsCg4P`X92P1WdPrrQLI^c;69W`KdOeO&Us--dZ$EP_;j@Y|I#g*q&-l+)cDL?B7rE`U7)Rno}y6Rc!gR%-Q0H)!K+RnKb&@5EDK3P5HHv@kUvzqlLtpp2yiaU{W?YA*ieokl+xBnaK?Zaqx+8egXT{0kmVNcSdhB!00pdeb#%$R8{1D$hKY_LVu6URT4V}1Qq@4Lw;rX(%Cb{Ly$cu*pgKN_e0Q`prt|-GkP+UJ0A9fd9~e|p%;~=Ff_;j=5=(EmY)<Ewl-S91DW+55)gHOgM~H#X%B}ZYuDr-_v)(>VtAf-bOyGjIyowZKpDtZ;!er;&fKYlr*@RG#O^`c7%UbQ{xe0c=<2s3m+iz$&kuwlm>o<QMn%E?=Zq~8X!YZ^qJvg~y3jk7#L!LG)~c|%p08zA0Gy~C*>|T0_~6j%)*D&7H(1*@ql>k`=?df2TL7?0!q(jN=dHT|pkm_rqk;fGiq9T%?zP?^B3($$JpN*rnrvmHO`@LCg~&-e!zjoWv4S<+v%2KOL?~XYdZAVXy8ebkh|voi?wsc1Aw&lM#8$^5pQQv*3viKE6nIx&P61cx5*mN(o-F793Hyvq_}@hR-+(w;;xo9I<l%5w7U9+i{u6<O#k^v}q_hasN(@nA!j9{8XP}dY&Vk`z8l4%xPib*pqN%2}v$~1Gus+!OXx_?lKWYj?2P46T#q~3b>bXj0kB#SF)o4>G<OJ(><*Y~zzfixUtn7S!9}^k$Yz~P0T)>y*gLT|i^huWtrA`Ixp}BO4eBvo)Glry9{lz?MBv~$tNXsR}U$LZ5%cgbZl7iAJRWJw*vVBis*nMhJp^{J)(GG{D9SvA+r2lkS6nVm&dtv&N2(a|IQUrYIYt|i0fdleIb~8-H!BCAIL&af)Z%Z2&#~`xF3Hj#RuZc4{8i)+%vu#mB`LwZYL2~e9?$jToVoEhhOy`E3R^Uv9&-v*efv5}RhSjn@$3GaNkUUFWRjVIN)`x8`6bgJ@FjeqQ$WD$`?^><jq<JduU}j74<(l37;Jp^&W+v9>wL>o9$;TW17dqlnzn1m!I_yJQM@3lDZ$B_2oehm)N_G3+&{v{G=|Q48hVu-)G*!5IE}nv)f)91yQkk=4p_ndv(iI{th>cyv-HivgggRhRRq{<ZkWZ!{!i^5cN>3=DQe(-wlZ;4JkQw4|*VO0JoHnRt<P#F93Sy}2%G11svYOn0fSGd~O{^$YY!M6=#L(|y3p`|3-pyTbjiiWe1*jhsnui$yg##mo8ExeBx@F20XsN$mMt)fCPW7zj*R|;&)aUEu{g|)X^TT`~me%?mizK$O`2iq&8l;S{eDArgFAKdS0m!XJ0-Qh({)4ys*O`zJwl$7Npo5Y|Vqe?4aqL|zR6nUxjR9R1JJ2ZZ5XDSb&0_4;wELP2!eCpy?h&8B8m42U!n*7K;f9!?<-HoJ6ovNHid2EMy8m>4lv#*qO7rjX`1~DWXgRVq05$spojW^WDnLe^;i?T9NTe6+{!LYA${%k14GA$QL3n=s8zx=`#gdu&O1Z-Bp0j3o$GZX;QQe0tP>{i@>E4Jz;d6@T8NoZt7z3%JN7Mh1Ks-NM;cqC^CIINbBOQ_M0o2lpUuufr!=WBw;}>&<^-t^Ig|b<hcBU~Mg6pJc!CXt>F}XFCFyr?<D?pP@lVHM^bOxd^u{cv-Co7E+JzUSDZ4T9(n&SZy9!D#Ll(|ZiJ&m8{=RT)qU2((pbiJ+gF%UAH9_}-h$D90(p9}Mu+Fsge=}aL%kWoFV8S}B7wh7>~Sqhm!Z9;2T-S5^&4c+7~oiAY6v1$ke>fX$%L@d(CU|~8Mxn;V=e~zit7_7DPs#UEDX&orA^k$#NaF24hZIl2j6f@%bg8v14dBwq$)EAz1p0^vJW7U=faKp2~1{c{0yJjmwx~KGSu4T4fuwu*Xa8jxT+oN{??EYuT?^EzabFL29uN)j!r3`kbB9)tGj~CA~-#!)7-SC0GNC`_w>}@gusD(&`NV?q%0b<*qi-_^46EVsa+Infe{3%FoT&QKLCDc4G8>FNN$|ySV?<9?&x*4ZGfNHcv^8lX;a7$(sge#0CINEP|#;itq5jEcw7lnd33VJ*r0+OT(Z;}Q6&gm>bfSC8i=LOc5e^uffR~w;E?tC_W07RplczeQH;&^PskyQ@488)@CKJB`Bpp%iaXx%=gw_?05HsyD8!1k(NrWUY`F=$lY&Lg6lLb_K@a*Erem=mxL$Jh?SG{>CMN3qc<4hq=htX_rvDe{<mPvXLNj{ZG{Bzg|*Gm^l<@3SIGd}#wC5*g5gwnI{&8}ft*V9q&eQ{Rc)v<=)UGPFk~6{DNa@k6^Ez%Slk?)|naH=b1zq-!o^%dryc3|=L-TB+GcEA&U8E7z{ElKCmzOcj&%GwQ_ss7hQlm2j?Wwq~}Oz9O^3vjlo&6f4K5n*tZ^L=)<0S($^7I2AdYyFB#J1DiOx$@qqV-4TM7mhPT|_ba!Tn_dOI$RLl9XYvb5`73u&MlGkQMWaWEK*W!7zs}JVvIUyQJx{cRHc6U}R5yk-E~5lrQ>2stDix<h-||sgIe11K^5(`TXV9lzfl$6>oUB&%iU6BtHbdRJexB=m(<KEOM?0LEXa}tX9uiN<Aj9bTAWWdm5SfyNokfG_o8ROq+qtm2VD{iT+n-j`pV3S?M>m;aiveKvD|_Pt@9UWI{oz_K+jEeo(im4VH&hlBHVxCyrt=7g&4kRYvj>vlHwd(?;01)8d%TB{dDcS_cowM_h~x_z(V;!Wx`$#Ca=rmg!BJFmfQ}SGad3yqL^+<W9)%}Ah2;EbDW!(jMUaA%J<aQdC|-aRpNBvvAnsg=u(^78uyVL}OQWb^kSJEP@#2uAq;gfv^duE33u(tna4RgLp-TWv%0%?XM6G{@CRY<nENR_}l!oR+ES^AF1r0Twt*JV_iFW-3pUgONyd2ueFv|0Ol2?=ZPGcC+Hal0Trco2DY-NnP&i==)l?XHpM7EInrq&S14ztek4;?B*s1%4%Ud<@>rQ(+BG^l==$>xOsB33||y%O(ZoRDoA@PW=<mn6TvWX&hSIw<*%!i#3bV?Tyr*_*+VHc~_}OFUYA9lDrfs=>F3bO!Zt0?`F8xONp2^i}}U0rG^^xIXd#l<}lk3Dc5YJ2^619@3Be&Dc0Cx#pnsnt*{*Ib#^hKndDQ>0xCAnY5%HK%6VK<o(m)EXUcFOfoldT0i6EcRbt+@+8vg#Q>?=K=L5Nr(3uYSeOPmR6Ghg&S~Jl=*VRjqI*mgl3}zOIJYVDm9H@e2&450AQSI)3xSq4hLSI88?T>1%2%8tJk%g`4F{N#67ulW^h46}G41eyrOC)WYt!`hKWl!|dzZ{8)z#O;oA_~Mog{MWR+p}vmg67TsdVsRLyM0l<JAj_0wXKOLz@a0O9_Uls~M9N$4y2zx%&;DSJ5Fa{JkuEj%R7JHw0Hz5bRE<Ugb42&fGf$Pzo=t(<P9!Kco#GbHB4AsNldKhM$-HCq`{aqsv!=rL$BSIg6Rka{MUBRCAw?7h$7vUCmHGRpsX($J3vNvMBO4%?>|;K!(O+xx3;*3b@+tmsBhP?$*=ybsE-^fM;Q}bMjC~ETy+zaRPGxjhmz<6T5qC8$b{6PDw>Y5N;YEc>!{_qzRH(@Qm!ih|GVIO9fOczcsd^k9K)=XVEUtWx_8+N9DtevXybMv!p$PWzr7<ZjHJb6Z&=g<+iChPDF+55Jdc{-+s2*t?Dv`4=}u$kp;e1oQ+I-&%xicb*!4&P+5kiUfOe@n7X@i=2o?}1`{x_K{S%j;B=m0R7xkC(((8X6$&Cmz2JZ1yU39eBynGmN*@@s=&_LSZAa8PHnkvGqPa7eB(~=+er`UA9Q^v2ep1wSwaG{#kQYq^iHe=#W11fn(R(==l9MP^PrZSgs!{@sw;Tk7#41r!!4snTh(O18!`zj8wk#KJfw&w+ggbXpk%8`2>v&TwKRa`7^0?6(^fyWCE?*`(!<w%~Tw4{iH;K1Z?AQXtLqJ$#lBkP?ly<z~22NlF<}&}|eL=}nroYb|q9J@eP97y&NA%y0M*)Ol-Ebu@T8(JRm}(WBY7Rno?5$l^?e0Xz05XIuzBGjcR`qHp_Wt<(nm-s`Z}sdbK+B_m2a5X}iyc2V!<3<U#ir0DiaV@;;C)&_x><@}$^^893SgaSl{Jy1s8}}4XT4SVGm2J~@v0;1lS;`*-d`hyabBBD5~tkfNg9D47C1L2VH(Y~TV{)F^uR3Mpz!C)Y!>htf+NgTpxx%|T38`6($q|fUx)AeX065gsImma^ZJ8r$!3-V<ah{8jj#7@0Z&DXZbVOrRC!dTcPxr}qzfbAigu1;MRk}%B%F;fm|IPI<NKg}2TvqZgDC37X3Hmq;!)kk8dulAy9*Vb`%4jLDlm4&qnixo@cs;^3Ea3Uxo9TdpUTk<4-!$VPe7JQ-0#`a9r)Ah8DVllIm1f^<!Ub8EhKhlr`!00RSiD$8D-7iVnGKn-;8trgE1&YO3G=4gx}vcDP5%aAexF3*Y{CoWxtuo4s9rTI&e=%(6P1LTXUDuAvhxo4`3b}&+hy>t@ND6Q(O4G<3w_~!Hdcv{iFUjmGjGi*6LVUSVX8|s41D^Lk=Za-hVCxvsEbXI-Uz53kOsX*ZAntOe<}G0~ceM+wci>zX$y{DpmMNV5NzbMZe2<{lCCdxK;8Myp_l$_RZ?hq+1s(XC^EHwJrhcq-DLhkWMie!&E98C%R=hM*0W~w40gJI@mJH0m5~OmxjTnmP<%TD-Hn|eHIWO7kSF<fpM{RLw$A5QN;U$<DXg?Mg}t6U~W#C1=&q@=aXyesYZ8|{n<Z^QezUjT4xn&YC*a&9YuZG?Hjz5J~6z36Ht!|qtcgk5UQ2E0HF^UQKSWvu(w&QG-Ajrw8K>aWsQw5*iaAq`Fa=H;(GrwJ`#mbG(KEaQ3Pi{ML7F3#lS7>X9HBfGW3jtCi{u(CAnxVw%=K-+ZD~sR0Pf__>c~YK3~7N`DD}axR+fO{RNDKR1-~0UOA1WYyE9#&)q>JAAM~!e<x1kVm67nLQ4Joy|82)%iMBB1KhO39?mSj&fO$WP%vK%F-}!Vd8oh3wZwJBKqyc)XCIo7!WgH0D&RatPwl}2CZ*j$)Mj(CJ@LZ@^o`ra+yY20pXx7C${^@Y$`HjjIAWJRaHm1rdyDm4L5ExOL3q=it^*a}8ps&u5M84T^i0f;>LUM^5+M{gm6GS=$zfAi(I>`h-la^N#+`-2ZKnUq69pUeByVBz<nBb$wF96f{_+#L;tyucf^z*@r#$X)=C`lsN^cNJ+O>r=|Ic<8B>+1SCPO-$>gumNC=j+izV9K5s25oT*@d88IcY<rIPrrdxzAQIJW?lc^^!--R=<OQz&}o0y1WixZCu{b3cZe?O)`A3R4NMUF~WO+@S0!OXeEgX4S7uAf7|+vV*bYAAA_*q*xsd;Hf~aXUv<zTs<<P*C%*z|tm-qMlVN6g?c%Q(rZW1l4F(@$(GjQ@IB%b`3o7S^@A5<E`#MbHSHtz=%%2No$*{reDzZNX@@n$(aX&-RN)sjM+D<_7>G2h0maC3ja)KbzIrl_vZ5G`Xu(OV+fP1`O1MGHUhk@7#w??;mBK_8s{ecG5)IN=Ut!^Ig=)_1D^X6&<&gttyw$=tjgC0H+7C9LSg0xL3=B2*0FiDzHJSfF>@DYDJnXdUG@cPu`^u+#epE)EDJ2hjU3g&miPojzI`+!O9j`-YTo!&B+>6NVL#x;qRm>-*-1>dB%?UNp~7{C>5>?82$#HG~9p3QbcDD|8F&aG(_w8yR?4#+dEEGWV;$jVkt^FPSZAlkOLviWm$SaBB{2ekV74^!vhvXZJUKhs#GYpmdhvzsw`0*H0yd1m(0Amo>-GAUxM+_aUgq;aZHQyYO0J+ZdeCbjWF&QP<OXVz%%!{etET!x%Lt@g~RsQAp$O2%o=GHWfKa_Z(<^IA&R)O9IrVh6&p^Mmx#qrnAfJFf{t+{}p?P~rY+Jo&lr*4By)cdZrK2-eDkLE+b0`s^YX7W0<e7O@y2jqFM7E53ey)n`y^t@oXsqYTfQ<8b?e5-PC=&HWO)1Oe4??lvj(xV7;GSw}6-%KT*;rlAXcS8A~zC;Jni-_uXQr-K!}no+x&7%|)Dw0r+q^;SDZ058<FHG@SSWY|3zptBFGD}q49`aa&LyJ0=n=CcGg9N{?<l#xP=%Po2$_7}dSfXn&RaK|NG%!tHXNHl`~3hp+jeVOsL#3~Ii;}xH^?<^0>2men>AFv2yRBx!HF`s{*dgBdt?gVb?YW-GnnnV0mThbxxj4FW`j|cEwf7<^%eL2tQrdtP9z#rN+;08}nOEL{~dULWe8PRQS5S|9!PqybgFY*yeMT2tlF#CqiczEy_<0-VQjgoPb(0&U|OG*e@Y)Fj4+NmCFFi6(A|3eUWrG3+P=v6t1G?AnNhVF*9$QW{%+^|-`CyeDc+P86~8!-cp*jHF>)0N$tg={-H$M2~~vyy)*Fni6E`sz>j*C*`uJTauN-C#3GlTEO{AK2b7?tmCRM>PWTNzhP98!@qNs%qVdJ)c>)1IvRy{`7eGh!VQJK3{>o*9m7PTf{Fbu0u=dldO3iRaBVoZ+KKOK|fkhE_#Jn!XNu_Ssk0cSUcj=hEdPOZ|qAdYkq--0)o@IPa|Cbz5y0avdGa2{D~`pOduPjwI{t^xYfU~XWzn6dZtYmeF<>G(ygsXV(;AoM3jJ&v&?B<dp*|4qk>a(yAUAj!1?mmoNBw4;C{5M6(<c<T0fcDZM4oidNpihr|eYv+52WNApAMZVTHcY9%md^nbofw-LCO5vj$E_PLciHLl`2zVOCl<_p;Oau`@1emE{O=UAF|Hm7xSPntg#?-71-10qAqch$f(x`36U-g|o{G*(<}Yw6*{khkL-gs|~~nDORehuI-w<PaPM$v&hS@GquIWa-cry-RdzaER5+JoqF5lcE%<7l7K{S3s64!##`Ejir7kSMR4{OI7>>wT*z$bVeq~QTXDevTwWRq2nN^^LXTgh(=<AWJJ=q@wor>jU+VORqlP#<P3*@|Y8DmP#JYs?a-gJNzTe?sKi#i~=i1H(TvPpq0@<!JWfN~*{+peCf^j9tW5~zQsPet|@>|UKN0A2q{W<j%d?eer1n3N`fflhrp|9XWgfJVrd+OVNv(6YaVKOp@U%}b$XweXysWsK3&v1hU&U%5Il)0Xi9W_QBbFv9Ep~@Vu5|x#&HJWej5}+p97j@TJvJ&2oH$<6%L{I{WM-&qqzrG%vIQ5#p+gPn(?lSuWhV%B7ZpN35SnQ}3#j6}t*hqLe9P8VBCK(FJ`6f8wGnO4GFz-!U^wLnrrX?HZESPkhF;Q&m;jC;&9Fz(uZzj&GWNG6mMWC=F#$-S#M&&G-HQmApYd0~k`bQZt|7c}AB#(5Yzm05u^5GQO0dQDizhRB>Z#u&ODGeOF-DO=s4UPj>PVfL(X2$_OI_pfL)V*gp`zMy8eUZ!8MpFUNG$54^rpW@Mj~Z?YD?12NQYnu$#ijznIPG~F2s?2?J0NH=7TU=5y#Bw8IY+=9b}fh6Ifz)R0)SUm?GEg13+)@Gtsa5mRVz6j*+g*)Sz<nV_S-y&Pn4xluXy<XLnzrfvy#11n4cW_XkxXQXbqDJMefN0NhySYGh8E=WeioZ<i$=D=v?E*td9dnqe(R$ojom`4IqQ#-pB~bLKm0OQQbHBo|+FyTiz;6;8h~xH$Nr1=hKP$mUYDy7`8yvSj5E6cwi15)$X$~oWvbiviN~x{Zk5)_C@EcXCaG_0g;*hgFnG=h3<QhJYS97?SLUhySzyCZG*+-Bt_qfItOQWQ5&v4+$}%%XdG@@3h>K&#M<5Mjja$JxSz`F5EO5uqSwM8+?&2~rvCj`?)J3<UQ%UlN>B8UBPHqvAgm`?cXmgKmaT~es9@#@Pl^rC>uzW6^nc|Tca<abV4S>mUiKgk&K)>d3F1HOWtBlkrC~@EGr2S=-}M6GS{LMQGzU$jY(auj`u-jY028n^?GqpyWA+0y#(8wYcC!>!Mt6dCs?-V!h?hQ_pbzAgPoAJdLT}e{=Q(}`;&mplOf;8IY3<fz;$m(g2x!bEXWa3c@5znY$<Qm#ub<Q5U}gh&;L{k1SJRK(R=cJT%9DRcJNTa9z^nm1B18oenuXg38@ANP5xMeeKvq|FuPIQ&wNb~*?id5Mg(2}mdLshr*8nhT0FB$LEmw>r$UPeTl<gZJtU5zNeYilp@)O+WgrVk9i;?f-mts8R{=C=Ni1DgS2}oV)QeS$!L0$z+AFpfS+9rUF>Z*Kc!e^STisRgeOvsfB?FkQ84xAd9dRAdPtF9^zh(V=$U)mLJH@)GAKKVW<kez6wqZ-!16fdMb&VB>@xBV9LK_b+0V-F)x0FE)~yIIw%!!B7s6q7}R(w{gtX06<*b@fon)LYM*%PqL{4(U=!KzuudEr@fvu>gpNS8eX9jjnl6##!6lOe#spR*tIsKwmG2x<oAf68s6nd{Fv<i?^R;a+SF-?J|&|0tD-n7CX^@;uYCqMN~>3S0I9<P-*eottRpl*$Lee=3;}MQiYly@g#t<nT$64yY0tNJ95J1Bfgb^RH0>f<}qVI^96X1?&8jn8d~EmXl$mFu^Ns?s`_vx!Z&Ojw9uMn=3(N<PIS%>vb10d<56#BgN+JrfsT`$O++3#ljj4rlRBQ2&72(cuM+Y`NkU~{qtZAX5)LJgMU&b6hLo<NFH$f8W<eeZt&QzJA%@J`&{k1IMSon#M%jf9SCb=&_I57kX&vpjoH;5PKgDlfP^G{5%=WqH+2KaPqxf#G?qlsX!Mq*J?9W_CTj9DeJ(1SE@Fopu&ivClMPTt?vexI@PUC+{Gd6y;^)KpUo-zWm7@@~QU@K5ncl{n|BU0GP`oO^>Lx13C1*cYVoY6F38#6vQT<-3bKzc1$AD^Iy;&(QX0Td^+ufkc&!)N6ajK4zcXjO;fLyr{zr0-pXM#)nRHWeAO)2oxAHY#~UZQcO+At42mzJhUHb%UO{ch9f`gLaem0{>>F_h&#3+YVk>mD0f%tZ&8(OjU3)m?8Zy#$pX;#SuMN(c>v0AFm86M+$iV)H%-N5rOw9%ScKIc3ky*{HmTJsGlNIW+eIsDOY$=PG6V)6^T`F8>-Tf);Yq?(XY5e{WKZ9`k*sU>~b%NK?5WwP^oNp^F#LKvI;N?acTjs{uQbg+_j8|8EDxbvtUNlXB^XV+zmj14d)B}SozxYb-nN)h$;(WT?l2tO47KzZj4{(+K@HU4+#ntsk%O6<=xzhvIQ0%gn97>=iq{R;m+nI>xIB6TOHS=)?wl6eKehkz!t+7ov2nZ^7!6{Hb@QjShpd(Jt1Gps`qcEVYiKmKGL^l6a>mO!g}9J1||JZ3pBu`NCkH@)XE<e3n`<FtRW-K2BMK${BhN)^(`|Y^%X}S^Ngqwkk1nnpvJd+e2u*``d5HK)v$2K1|Lp&{{wau6Sv}$2~5^Xtf3Yu1?r#SLt3`iys*2K1IW0UGvL$ExE0%5kd33=Y%IbJ?&6z#2mRv7PH1dQ2ml%PgfNyws^JH@feU&zZ!FBa4kb-qh9VUF+&7M$?s1G{BIz6}9BzBa_rLG*#-m1swVpHO*!ey^le74BXl{kTv7wDK%dpUFK(%rcX(_&KHehS`w5sZB;1K^-COD%`(L#;jI3h>`6RaKrHt2y%lMa`}3X`CnD*gZx&efR@z&l=Gj4oT6I-J*v&fG|?cH9tEtx&XRE5x9#seztu_{qq;_S`7_)*z>tLm+?ann*69&J&THcT{kzFkuYf+H3&64PsBK)tcL4h$DcVE$$R>hj^*yDd%-ez90qbt9|tu`U9*q0{upbTO5P8K_&<EQzvaN3tRGjt#DI(W5fMA$SnNK8fx@NyRsq+R5@Ln2nuv|H!>7CPKh#cbxf~WJGHl+cr@AzjPgn<cz2+RkW*$cVUu2ARjiDl)oKy2C9dj2)B&1u9obBcz2Op8o&GCUI<$pR7K2n>Q4N`o+2`qD^xVxK2BG0ehvOy$_OREe8iNK?1|Y7cAJU(^dK~?iJbvo0O(=$_gihDX3Vy=gn%|_abPL%&$P>hkB^u5vTyfQhZr`Ffh#+yhtp7YLw-(itk-LSVJ`0-qFib~2^2c?iq%2n&1@;Vz^@LO@tNk4{yZC-L-a72ASW@Iz;cj*Dfqu{d$F4+uhTf!H6CZAl04yz(!eG&3+0J8K>cSSut%~sqWKTl2udk)DG}-&kutDRI=r#R1+5)ZL#?Omy{VJX3w-HFFK5kiSXO_QFt>?u}E;ws0{EI^vV0H{!;SC|{2^ac75L(;_vS|OxFmy1*G0`8(d}xAeZ|8e0QL?f%jh5!Q&SCF^zsb3te<S>bFjxJHxfjQ!vxW^TIdV?I(hi*rRLVs&B6{>-0`UA~jm)l1D!YRY6X$h<YF4~jFMbuW*R6Ek%IBXX)$#>?jI`b0;8Gecg4|t*^L2U5>1!BI!3Zyy5`}Eb6P*M)(-m%sdxA<Jz=1cYLV5|k?xtX;rltJ?hPVWsIQnz?2K+8dItN$N?+lt)5ubW2`3)lfOe4oS0}tRFwsj-`=sVS1P&`>*Fpk71l8UD)<Bn-S;pOaAOHB;1k}RPgi3Erp`Pg+b$48z_#1R(arioN^VXVG97amB{q?T^y>!;OTENHTpF1lJL+8Tp*(7xwCXT5=!WVW?Fx5m+z1iU^SXOrO&g91`{)52TLbEXW_z^6<3V637oAv-1K$}vB#7No<|>uCDgc@hCxN!UfS3;)CYLcti`j=VC6#%gLT-MfG*_>Lk;$nF7D+b*$~c;EeG!QRHol#|}lK1r*3+~TCB+b4Sj7z6)>o9B#chX+IVT-mjBqiNTDT+D|!fjavh>&uXbqU27Y!wcEHz?wj|=Y8<zWQ;)21hp>CE`_UWFF%hSKT=Y0gl|XTrTCds0t#CS2T4?DAyPAt8kOQi8_EKvVo?uU;z*5{ZUGLS`IS`sEUemofy_sUU6D$nbiTKB2x_B(W3(8cK-snNwa^B1{zlu{yi%&5tpAvbyW&2yFd6t2+pi`>(XztE4x^>AL3@B<SfyzLVFHDT_5g4(4GIjQ*r*)`kw!Bp>^p*kC_&M-t}Mr`iM(n<8bV$C>VCt(ZgFDT-0no9R<Y%}<4iLj<)Z$X#u^AjJVcE?mB6HesSJ&fd{@TJ>_p+0dUE`hEW>X)TM#e>ZbP<&D*NT8db*bGs!>mHG;ym~yzej;3grf~8SYaQPtbP5Y^5c}XRr9!B|a!F=|yjI{(7^L9S4>rTryqFCbljMFPS9{)2SQ1u@N3ZNSX4>^>t_&o<v2Zyu|uVvUFp5BL32S;WZKwH_d%ID3I|P(N~@#roSA!h$aZiS>y67>qYF)i4NMPQIV)l@L;3NUcV-A5^aG{n*c1JbZ9>wH8dbLOpjGmwCs+uY~wNrv6iTSsztSvOeM%i;|7x=qTqMoOUhd5Y(ZA`7{+=9iOLH>NZ{~xs#d?Lj0tWr;<blpE$7wpK;ylw5`dgt`c>@{!o-2iQPdt9UgSm^!&w<LhaIY8z2Ha+zyTVFxW6=`;LNJGAE!YUC8<khGio54P?|Q~L&|lPpyG9o+@6W8N)d{~LI9@NBZR$7%X|c<wb2Lfq)<<)!fu+49FFCwfHka2zt9k6bQ9w1vGS1sIVkFVDg$?;D0?MEZMzf|ms1o>Mam}$XF-N`643wJ?A^YPQi=+^O~h*TfJo>0v?~IIeM4DRG5U|Bj%wbAx5u7Q^F0=iu15QbJ$JIeJnAYeW)MwJ07V19!}ZM4r0>UR>S~er_RUm;yPHP*DiLV|lb`+Ef~UU2ih{7z1oHlIDJUUu8S{JwLxUpDhJQCjj94EpN*O&6oH{IwCLM2JR?!@7RGbo|-adxQwi;z}_LUBcVBO+z+7T%ROGLsD_;@fk)X}$WYch2uqSs(Y8FjjJkzn5SjKxJx@Eot~?Iatn0tYwgEf;~S3vmroS{~S4C9o{Dpfpr*or!q^!z_lu(Wa1d$2X=`XzZLLj^IcNWgixD$F^4cWQLMLlXRHM#s&a(6v7;d3d>FA;TX;?`YukQN={au0Y39ux?s2n=#(r!6XfvfsVzN2Qg?E`jd6A;{H}@(zZ{c_1&FwYdLrk3j>wX+t(`tmCzl9+q>h;b3h`fHC?pr^s?=jG%??_5wR8XL#cFP$Z}ucnyl9}~APkZ&VPBx$i$)nv(x~+hufGUnKf7sR%bs~M!Ownj%+kVZNZcGzn@0z+sX{2T_1({eRzzn1D+pbq3VzR(eT#nltO6TLLc-*vWNi$-r9arwyHf9MMjfd!tS(FqPSE}MHMnaAmKAL5R<Qi$B->?zK9ySqsrj35za~m~H5PHSJdhurN~<ck#9=0O8!-lY<kNNqEj4{B0WA^?qv1n8r<n!IDA}M7L|~T;9x$-YgoDxpg1u@5e8G0g>w2lFz}HE$(VYi)b^QcPNBpA}XL4q<^hn$%FgVJUaNT{v;m;71es7sasgk|h{&d2^C(|bJp_A6Q{}nn)6BGYmjs)+J_rPl79MRTb9=dqO+qrudm3Su8?;b1Y7|ap9pAz)jxzXxWig-0%Buuz~a;n9O@SAlR2gNRIi;Am9SL>NNp@<UUwU*t}gRb?7J}nskFDRY~l?W@fRU3~pY)EmFBtWl<7L<TIjdwpqY7n&QMVv2zg@aRZLC5+rs&jUHbMM|EF!jXgqiuEwmP1`yoYdJGYk!(kGtb*Heqrj)R`5FYD<#a93A4G>IXVT8!L^Y%0RRbcY94*iq*9NjyosD0_Nxtn6acueGx@`Z;ZAoH-rF~0WGTXQYYozMXfD}Jyjvx0Xuy(Y<4ZsT=YvU7o$zg=tPQ!_xFIp&&d~7pIpGW@wUYRnpTnm42iPbna4|^lF#OUA6H`9cM=Pke(nQ}#82P>3GK@7JO(^T|FdymEbmaLt&2O|8RZebDNU|Bf`Uqq2>z!WwD1-zTN^(||$MCwbM70TtFFk(mI#!;-5?qz|NfXZUR6v{+;$le_p0?@Z%1(6~J%iBoIye~9_Dx$n<HcPUMGVSEMv!eYm{>j8_$sS;C{*05?A-d>L~XR0Vim8h4d$sp2kz%dMk1t*sC%M$2aVDHp7a}W88*m9Uf1yAqC1Ec))y9E6DJ3<-~@s6za*#aRqtR?1(2SB7?HJrME(qHY?b4SJ<C1(bxJu+=i?CD1SQu0l`g$NRZ7RY>&^K_vu=D@LlOA0aMghLlqCFlQ#Q|J!XI=ib#<*0#k!Im&-+^upF}2Gqe8*JT$K~yR9EBpo?Oi=5BiifSndG4`kRh5JeNEdpRnXplTJPdSa*303{TNyA3>%_gkYBxJJ6uXFCcX@qBgR;aK~83+`e3fHSqa+=dtV`Dm;3a4mh3|pLxGm)>ueAbK;N>`NkIeCXXzrtF<74jak)%{Q%^K_AI6+v?hb)^S0mSU)4kUg(tJq7uhKWmn3S}zAEC*aM&GT(Ca(k^LhV?nnI>aWFfI)8ZKjy@=r6MXrv&p?>^R8!F}?$Hs&K{^~vVInZI-pQm}>M;a%Q6XJC)hjAm<V@X<F0I}=*I0;LgnsQ61KD8SJmi)%meIby<l$quHcvjHFbYQaL0njW-=L!`Ry()lK07r-q8HEB7XMG&tnUTc!ULOoH7`d$I^Fr}u%HLdgfbN=}%`s2>TaQ1kTHOXJz!<SX1;z=v$+Ep&07mbvA8kta&2i%>(8Ax_+W}Xm2J=G`C={?q~3DKmWD5Qf0`ma>xie3;eEJ+z2XdH@s+J92~25`HLM$!)XddesQY>*U%p&q?rc@*nbyACt3zznR7h<B(>auE)}n+3%6!J$llwik#w5`b`@wf6JngVWnFkp5pY^GHxuYN)E)i<`yH$^(>_pZ)?LY_vzii|S&2NjK|^{Hr0KW^~n-R>C5psCe$AI>kS@g6MzNi}@0R3GJl#OmDt{0$IVx%<g&=hZ?3qW*L^;A-)Z#8=#ZMeD(D#GMH;8fVRC7T2+_+WhR^qXeTBpIr4vn599Mf-!ys^WRU}M#)9)bQ7X7>G09{Ctk7Jq^@l=nX^7e%1gngT0SV$8X2)_KxrPiU-20hiVQ+8e;qh?Oy#!6GS{gr6A6}rAOC5Ka;-C>6P_O3sFF3DO-BFwEk`@Dv36QCCIHfd~&ZM!vW+O}Out=@ilmtfDcGX||@?|7|W}wGfLw5`Kqy6Ny0%e)AEMCnFjO~^bn5k(SP`-2}f7Iw9_+d72?Q&-FqtpLwews>-*4cRuS2lVs@&wF&;_fz*U#B4>(WcQ{f(!GYk2%yTfpASwoKUqhgB$3W7!n{$5nQpc0atBSEvi&dO2`uSOG^xk2I9uVAwj-^#~fKEL+JbMh;3~kCU~KwFS1tQ9_tu8#X+lrDOGI`3*5zPd^u|{keFBGbdkcUpGoda)23+(5Ny|@ST(9#0s@b9t-%9w6yEE`d_i(<R@Dn!@6%M_ASU5Pd_tyvoj8(bT>lG(H|~33KIbmOA(u&Z5igI99p0MqCf~SG<Dq;Ug!^)L!l1lVRJSzw%4cFA<@U`z46}`C-x6UbV}3g9F2{>5+(6PmBi4Ii5P$KE)Q!+9fjY?b5l(j@y;ZV0V$!mA#!sUpvYi=<x(qmG4b5sD8f$fP>h!f`9uQ<Pq6sMlW9?NN$5HXBBUXlR!euFJ$!+`BFzb(fp5_vI(w*Smu=OND|B4Xd7px!<l2w!?J*(U|B05Q!eS~`;<yi%28NFahsH@m{v`9Ew<+svFS+Df#J_3RCIeNxJx9a04QU+DYh9{zQxK~p=NX&{fR>TcApBZQZ=YD%e*lbe?f1p(!EPYV$L)&LS%m?08R~02)J&)Y>LeedK?T$dc8fenaLxFJhnZb#~$L6)L&KWH{Q-biMA}`YE&)r-g^*!?>oh>(uk!&TwCZkyNDNxce0$(<yDC*ocBMkuPNfg~1pDq3xD`6n7=5wxQXptaLiS#DiQk=VL$mz%@v3b{$5ZFr)&_q%FkX5mUuj#1g#GiDL7GdSpQ!Y|fKL<P7-NtGYVY?-BRvN8Zm})^H1F~8bVSTeogifvGfF>M|WIOtsr++EY{p$1GW~cEjY*kSn&>mvgd)u^-eQ(86E!<?J#`7Swn1HkOkSU*o<~D^7nhMDAJS(~AT0;WKd~oBPARS>YX##B<*P6L3ZMX0tl@xA3!QdV3oyLd3zCnS^{Z509kzwey0ep~OY|pAvKlwfL|6x2u{r11mJW?j-v<(e^Fgr5`9;WJZw1jMj(wlp2!2V5cjZmiWw_@qf9xg>5btYa)$g95RNi{{8F^SgeB{sM73yrwysFG$-|5&auBRt(}gs1g9La+C(lpnk>j{(;_gt5#eL+xVleYa)^U>?e5l@vmRoKV^iOElp=X*c8wOH=@zCS+o;FuUO|;zq}@9l@RO9kxpm87S*=0ak*eyC2}f9Fzez-3jG^3a|vHDYI|6$~<boQ@iFa3$T}^pzJBy`Mwvbas<?I<=qJ%MHY2@pSjj{eGj92$4|anEk89T>Ub@?esu1G?W~%dOnQapUrsz54ld+9HB`1+B`5x!68?`XHQ>y?MD?kj1zq;cI~UbdKJ1#2aUf(B(Iw7zifXQ2HRsBmm^uauk%XL35iK}aV_u}U`zQ4NTgh|qC?WQOE(~sN{evyvB|Rxj#zb|>Vc+a1;6n?kR>DGDsE-QExqzpP>;h%V9#=gkK1o*1{3c*0{&ML0a<RsbP+u!-O~;CTXcI4zCaqAcCu!XU(VZ`KOZ-!!d185&AQ&(bn>=BXMh9<%UL>ZQ8}`rX_<=rDgP_7FyVx0AGvxJFv&}OY+gN}Q_qXMCLI>vULsRz-tr#@4m(-2)3PXPnP6VW11_4xZuZ}(V<(G<ZsnIWWezCB}LWpLil5Zek>!-aE0H&1w3vl&G59}@Tw`;@G!S(23pnsc`WM8TcbJCO*d1(KsqkYezx2w%81yG>%3i8RO+<J@T+qM9YUk)jdJhZeLPpt%aB}eZ_z<-9T<r7roV?$UD8|crbyN13PmqX)%E$;SpZv1Frt0S8B8zJ&!#xD;g@k$rjrU!24XbD)dgR4O^q(dqrjO0kHQc?zBc}`V(jxqtcVcJEx5Gk&Ukh!YrJ!<V`HYI#90fRf?QAF^{^d@SPo2fEh?7k71*9>S4KGu32yh@n|hcw=3dmYQvvM|G@=2JW`FQdyt91^IXa&7RBUBBocHNP!CW4(VCmmWsNn8+P{@)3(0AGrbS6jxtA>6Kp}!TFU!0%XiUBlZg*ax-?(0&MZ`C3!ws3WW~v;Ga)q-cBa!UKQ6K7S_7Ig_u`yC^(>X%PCg#MT9`;56b?eRCHTEu6iB}k0y#2<-C6dA}4FpQI>stQzK6D_3?=YRlfSe1vh7auIz5m+MV$+$OwFer4i*Ax-2(=FyYnR_sG$Trhl*afpGJpBPLgT93Fqr<?2;)KGS8eij1f~(sHLQWWYwqyM`J<lnGQic#Mc<`te{Up;af#2-JV&#JFMV7&g*4zFho?k6rnEQ$@QDcFdDK649m#M)r^u4G8cSfaMcb<8UfPlPXH^9#2K+sNda4B?zgDP|703vI67+b!)%SacY#YW2)Z8lBu+<GFPwN+Y^Kl&I~fUm@mpr^H1Fnp~%4**TsLQUMKPs^&w(=))}2UbcwQxx}l=H(Y%R1Gctl-e2Uul-%c0)s;&4nqO!lC8;c6m5}a082)Q!q0>e?)0K9}9!cD-;8@S&@)xuH)GNfTTLVwJ_R>C{uJym;t>+N`3W<V6TZ$W=F37iOM@%w5pZ4K<_@B@(JT56%yHT2cy5u*toLktEu`JrJ`N_U~QD_#Th1lnb2yF@ENpz9hxj*XjWisY{n{3Q2)LZrqNplvpZyC7(79?4ZbXsoF|t?(zrPWaoLJL}N;^x`pGxlz0Po3h+^m}tA48}Yr5ILfp7b&gS`P{b+WUug2oA`T!QQ$K04GkgM$?-a%I#HdmGbK=4R%V_UGNEII^*)Ztf!>*4Mphp|Y|AIAesa;Zb4`J|FmtGN`<V$0{DtDk33tVHBbSgv59tHBJ2Tq5l`5+C8k5XII(gos9CGhjBD|<s$0Q~>=Vnzw%8NL3+vkSUY#}DGUvMKDyfI5T8d^#&##-Cv4;>TjGIqB`Fd*p!8Rn)<U3*IB@%`%<zQCH}>C7V@4&np{$GBp>n9Vcvl{MZfRlXXcS28^0wtSlLoOHe~?`!>fZ1t2j(k0!tE#|DaY1pOi{a#>3CdAImt;=g8~!6lwPX)gF{0|8sCec%>Kgp89BiMUO+Yr&zf_Lhsj757GkP&K)nl@5pOEB4)g5dAfX@#idCH)XmGrV*YR3;9?Xve2C4!FP@w>K5`UbaT-JzHHJ^KuR(oX$6<tulyN8jS<vMJ)LIj4sy7K)_>e#nupvF`MAgFoNgxwNTl!zTJV{nENnpu@0jL9R%J?yc|taJj)26m(ZXRwRlyv(*H>u%yX?l4k*6-7AK-2Y!UUhwzLUKjI?)68AE5?)vZ24zRk58<Mlm6~_b{_k?J+;vK32_d6cmY@e0zbXB?FQLs0$Epr}(h&@g74Xe<=Mg*6f785(Xj)poi_5tu02!UT8h)lqBmD8O#YZ!s4i3hu%Jyvh=7kmOYF<qTnMo!0OQ|hlE11=0t|^V?7|NVARJT(+e?+5cmD|v<jihWQ#1AyF$uqh!?@4Knd~~p-4O81UqbvVoBavbPl#GefCAsz|tcZhE@-N9f9*=uqj(8jaT;+k`5TC9fVIEYb^oGIp%zajea5?33Z;e*9)2#9mIIRZsyAC72@Po0LZi@0@{^u8Y|##iXH<R3IGT`izA3btN&Xk@62Bd^(Wjm-u{+bLdXr-Mo`_v7$eaHhou3Z0h9p_J@r6DWjFrO;X5=00*`lvigu{IWSB+zPnJU0fEijtfnY?IBOxnQk-O_AOCyRspE)CmGPps)+jam@m(R`I)1!xu_8%S;59lX%2)*b~%L@o}f~C~tF~y=~nU|nN7T?h@jG_r(&_=%tNHe4%>LTk&{bdg}@jGs@yb710XfVS&XiaHKZ1^T*p=F1OIL@q8a+~rQ<)5svsKVds)<P3D(Gxwh?6HGbFSw~l6KORxUa7PN@eiOvp#U%%BtXEZHUoA)^Le~R{?i>tdVK3oGz|-|Ivx4NL@<%bv_V{`P+Y_8Q@S`O8Lf}d>V_46s<4Yl2}VQBvMlS0y;?zvJz7D>o>y;Hjb@Q%8B@rPMM`093Y1s7Qmdv_bjTNwrvUlHz*-+zt=0XbQYe&)>6&$YIOD`f4svshEFjO(e;2SLWJrmI%=aXN4hRaR{M_UEZd9FTtK-_k-zwjD|H!B`A|hr-G!hX2oJ<^pc7$qb;;~ES(jD=9!H__u%jYURMhTKr!x(h&ClT>q!lHnZ7gI4(8GuPQ%+I_5k#}^Z5;s``Y3vpZk;F!`sI%2^Nxi@IscAF~KY)q!bpMXEP>}jWxfy};nkpKNrAB1!QiLOLp`!OeY1DuUk8*St%X`|;#M5*fI%Ia<#GH^z6Si{VzLS-e<f?-1Jq2bJ6gyU#RZXg9h7R5eC;cod_T;UeIBiWcW0BTHbzj$8?YgcjcJ_chT=_UtVc7!&T7VI(8YEar9fzr`#F<Tu-$jnd|LpNF33OZ<H?t!`xOX3qHy>79b0zw>>$<LX>88$5@CvTHvT~-T@fFlcl!<Zy>Vaw*=-~uDP$*TlV>x1;vM21^M|y~C<>ESo?4qH{EotL4lcXdQat6r^**7a}cR5z#E8Wz-qN@hldT;dzNsB$6VVSMcLvy5$#Ar`z&N-*^5|Xk?g(AI(by4*$osF1-aMCBfOQjjLAy+X{T~&mts&O^y(Up<=M@|goQ~5}lh3P>y&7-1eB=oe?O3h%GkfZ6)aq7M`#Sp+Fw69xotu<>O89C@zJ`R<)Eki<M(7wGy#S<GGXJCLGa0Nt>0Y4DZ<vrgiJt-3Qg`zVTE|H?DG8WaC7=fa)*jT)ed|c(8N~pSY;&|=kfVpaN@pZvLrV?W?7a$Z3@)eK_q=7&njXEikxw^CKVvbS(1^e{KPFL^eWf<x@(eU-iI0~?z*mqiS60b{oOD@Z|)*7aZg?sji3^{`Qiybb_MG{QT*uG#C%pE~C((x_(cIm%#<1BNy$0CeKr5kP2T?VrM-JIc*j;6x~NCpCFlYycAC->aD<V=a|R2iEiJZMT{UjOUSn0Dh>&@flG4RSkOqEnktdw5Q-Qgof<E~WI8jU1vArB=qNMW{Aw<s&h@Q=%TbDTO43&W<zPZwMggnWAP^cEDtNwO2ZgQq!L2^LW-NJ&x`@4qd;qPG_RdbvapWSs?w;=-!pkUPyBMiOlTubji>~3oRbU&K_<7S5>sek?Ut6r_~oQf>Cpum5#MjL>+d^$rU8)g>2JDVh55qJ~cWhRj49E((&moKK!F_zk;f`&$7N<>C`8#?jh&oS5dSM?;}-rwn8bwd>t4KB)w;64wwjUzT?dj$;A}LLBP@7?Q+3jvJ7&>09^1d7Y0&)9|yA2orC()p8a1z-A7tw$LvUx)Ecc0Bqs#TQJ2{Tvn;zHI|@bAy88yI|2%r^Zt8LP7$lz~{aHzwQi#6jZ$6RP`6<09HuvLKI&QM0C9#{X)SJ5JM=u238#_XNvvK6z_|T6`ampeh2F)m<4d<r4K3#p?%lbAyn+zBdzP(D6BVDuJS`F=+S)enG-ie6`%EHukV_SyeCz|?+Iip!?>}I)AYHCgj6lHxrZLuuJ7uF?9W0%g)#8*zPHTpOX*C4xZIPrE#vCF0!s8U@~$V#uQXR@}Dt8M`?a)+Zi)0;vFn$;K9QUNx`rVcTum9g|iI2>8TMP$tbV*Pl}w%Ru-bS_=j#Nr3vgmH@yyG4iCjTt)QuxOuDyLCR(IgV_0c!!U)dj-nP`PqDoDTe$I6EXKnBogRJBotmR&L_HuUBJ=L4XLWGAduO!GmxgKX397zT_tttl%HH;YAjd+;xS2F2$;aAlo-mbl7JqQFaRJP5J}_#fjlA+_at{8biv0FO3y?|B*vgP46PWLv4jx@$Os653?K~x0JZo$x#gqrZOO?!+zSiWEVdaY>1};<&9|mduUMtTZ9S&*?99h^t^UNGd9m`T3b+xhCi)^jdvHBsos6V=DksPgrpXq~1wBIv0Z~WnEsB@Ro-v2g*_saND70t{3XnmLusRx)l&Sf$Bu5qzgz&bM$(%~83lnc`lxn!G<|eA+_>h)qd&BON`3tg3{my1SK;*HH7g2@9W*nHTRO&}qd>8%>cX8}_QYlh^S4}~=Uf~ItVtcQrOrAd6KY|ixHHHJln0mptYRQ9YFHq`!2O>g8pSGu<8_z6WN%0T5D5@^@03o+xJr@3J8JNfw2s6jZoq4zp$#UJ~xC2cD(ms(jo8KbN9-xHp-WqfGHYneLT^6tIN<IQ8GbM@Cnu}ZZb-siz1BoJutga-6XPx|eG?#c>CRT(A$w`>@$~^Y&Dp+5?%ll2Lxh4*hXx<Sf7fY4`I!z98$HN<{jKoS0LcvPf@DbjREp1;t++6Du8^sXSMMzQPv)lUM3kA)^eAIz_Y6{JGM{i(Jb@^?SyGgy*50ZG@kQSx{r-=#T?pJFpSr^Is1G~D%6?VsPlDetm)Sl^pX~0XqNzeN5p=<;2j$Tb_6MB0N#jqL(gl4uXD=X7C6<__dZul+Dr(`Cps?gWDvH_*|$Z0{!q_zA{1d0`t%y}-d$d7d?3$iV&%Gz!rDNw~I5&A}9z|G>)UEWxRz2mldcoAcMu6+{?J%Qj4eGInD&cP~7&2*XfC96g37W0<acDRfjp<DeUF<JbT6R%kq8SnAZ-IwX)h=?tNwP+ChXdlXIPVw0UrIQmLu`Jw#xD?U9bJnQzhHg!3k~?T!&_LywBsede2*)CH5j63SQqRVQIGLxsM5wdDrH02i@2j_n*F$ziG*rI~9Se0&;I{`y-KxHZi3=hcwE8a`Q2`vGs{Z8MS~EY91ci9uDn0cc?!`lNrtnJXFVhaU!UJm@6A(JplUxW3@%^bDVm@KtEM)zXN!_Y-VW?Ki$9Lih-{yLGoe)CtvIle`DS%Be%TOUhZ7|L_hTmP_RUGFgfhF5dL7@;nFL{)|0=if<ZkqV$RhChRhEtAKYBu`|Je}{OE&-9`G(1C57DLaql4X}4L_hMtqbpf?!Z*xkbP%8)Zy8U2Ud=N(9R;+}XcV|7)~ITp_EGyo_7ZXnJEBMW_uqn{iHWs-k8Y{h%n|`|?uX$r5-Pv%6`2d-Qa;&`Cy13#@&p<n;2bzbIr28>J0_8Pi00dohS!vEMy!u76m{`po2AkEdIs}T)!PBes-@wPjAoZ3=&TaJL~h({Zv`-5_QoDOGz49@u}v005dVsDr~ik>neBCBdFMPHgUJWolkvk96@-?rb1pcb+u-TP3L_*bJq~pXh^v;k!&h_g2$4jtY={*`@%ekAuW|pR$a=*9CH0}d%$u4|yapxI3CSe7l8Or=!5Ck>p&Mi5BBZ6;H5Pf1>K=woLWmpI5>SY@M*p%ABFqk;-yxHff(X|XWn-mpFnX@UXJah!8ke5*MHGC0RJc|*(8eDDSM_+QARM$$2QXdy2-bMCz=+;=VB2Sj8>w>y`Eosw9$-0>0NOxf!F4tf7a@k+m?$Zgn%4q6`OKh#Ggq%Q{2$0cSFA!>{E4|Wi(7W6SoABo?ojGcRyGgqM#50iQ(EiMzr@re5otN2Nmzr0@a|HdVT7zi>WsTXuF9Tq3uU~(m*OEp+9x|k1r$<ih=trYxX|sF)a7i9vL$G1!fGSZ8N`pXmQ!txvXhBXF0<k2uRucPQ@W#m10hhgQkGMy=tgxA2O2*w`iEydAX>oLpBWb}>h~kAHy*v+@x$N}rJSI&KV`2OE1s!CLmuMN&c1N6BS!B<p#{y?g$equ{F|ju??FK0Tz2x6rYRyS5cgYoZn$SzITpM-6&_6kEX2`7Lx+lT8eN|Nc+J=wgaN|5P(>~tBbv>&FpmKBFV~si8eoOK0Ue5S%7;eVo_V1UyuCRweqTVt20a2}0qGTUNFD=9UbEa^b8k}2L?cEfN@KlKLR8oSkT|ZD5I48E0HjS}+!zu^gHPP*);_%P7h>|`6a|2Rt}ITVn_hvIK&4$=$(Yk!(U1FP>u4K^(<0-C>=%3K{F@C5qQ2OEWBAAP@&l`Gs@(w>rqe3{Q@3Ly>HJ1opzQ7-?ZW3k05HAfC3j>(!J(S@ZZC}NOmruk|E1(EQmg+kBrE8fBP);wPf-i@m;h|KM@_^g#H2w#8-q2}Ks+5hVm)7aPrNOuaY*BZyVVaQ(XoSfJPZ?b<Ge`lj}bZ{n*B&jW(Ul6WPF0j-NTNA*OzpYLT|fbu9gx8<$)rS-0-Y=PrVvPxwzb(<eo~9NpHw}ZF<d@Kd!!U)FvozX;gAX|9^*qbzX5?;n3RyQ%pCrI-2(DQRl!dL~_2ua<Na$bZ~<@tFH&sN1<)NPw)~)kgZpzIg3~{D<(U82M(g_QvO8*saJ3Kq`%?T1-)^oCGZ?^klLzg0vQe_*&rvz0N=a17v4RrDiSLIik9ND301(uek|<*?5SeE`bP8Gc8EZat|su_Xt1Nia?zkpsubFYjns2@+=*|c8^{)s0QPprIW#{?LL+1q!Q{fps!MqUdi_WWxcM$?IHb#vSfCCFm3s(-D`*TYzxdb(;rk5La^Xt3wX=Sh)97r+QALRv_6mAfP7rNfx+%2bjCA+qR&=aKcu=g25U;hu0f;ccq^Z)qskv~e&b5Ltt@?vM%b}B*L!b}g<hn!@*usGfTF}z@e^VtVZnr&O&wv2|zP+GMIu<<JOky-mp@7dkbN_Yp!;6qlY^Ccyi!pjg!R9g^tO!yHTJeHXo*BuTked9C&(kI}VPyd0K%<Ce>}RL>#WeFJ-5_N(7eG1M_<TwEDnIE;7L^<d+;9xt?VAy<eyNyOb8HbRw~O_8y)$+4J}Za9@~iM6`c{&Op~U#fEjo6@4qqJcjXCxI9ikE>Dg&aqXlULpF$w8GGa=%hBx5>=`<)JQncaHY0^E}2Xjo*-{d^arFVDbRJ&BUQh#a{$C>#?o?<Jg8&^nFwrJ~zsj&xOuASYcv5Xn`oY65<e!cTRJ`Q75qoKj9Q4t13WCa8!nn!@80EINUisgk~N>m+b(^IeN~R6RpSc&u!N4$$3K<YBD}Q~%T^>O;5d5x3^L*bqEx&{%~}Eh!?nw&m<b7uQ-|BoJGqjUY=KeIf|j<v?h^xZAq^h_$NSA*YJa-a|-fZ{HPazV=CVFotn>gXu#y+bWRB7Wls^koP-!!&d20m_mn<!T~{9B^st_1B0s4c6yne(8i3BBGq~^B+?1Bxo`X@r%sPms*~;M_9;ZWRPXr|+CWQeTUH7S@pY<59gMoEg6?2cU(Z<D<pnnqiJ*FNqilP428oV9{XO?yY{&B6ziB4tqmdYekfJXmjD<)@4kXuVAM)1Wv0q3}R#gJ3j(-QqtRUcy1tL>A_VMa>@y2NNWA5p%vd~HDh61swb=(u~G?EsA=d|T_+TDx6Wny`s!HupnV!Dm@GgJr5b?p&RY8O7RTD8fAHsZTj+JF2+VS1sWH>{4B5ApcnvW#z3OX#W>HLg`TnZCZ1*uEOJo~4bxn%F+i++)VzJJR2)GJ>^Oy^x=@O-4EOo7vCEvlV%w7bs@DHGaTp+T->UT*KY(pg4n#(%n_-XeAfK#9P|Q0G&W)Ilw@Noag5?@A8QRXLQzzdKPJcM6&MOC?N8}X;ws^hY@{cnFG;LFaYM!$&rnl1f|s5-V{>dE-i-U*H|T6lo}A1Bn}}#T!`~`bTz~FSMn%Hv8ftert92wjRX<3>L0ICyTe(39^D9&jTrI(vVuLaY|~(?ypT*xBXDhqRB#$WD~3yi5oH<7(oy`BkUGM*JPMF?A3ZTM7<w*}C|Fmu%av*a)z$8g9=sB8nexGiVT#A7BPTip9gi0hU0Gb(Y<A3wK4={)szZUIa}u0`jio!w+?i4ZQmK2H50tb)?9;|+6ev)yWp0=N!c=X%%^SAtn}#=R3iTjvEgl~J_n58F@&{|>&txKWviE<bAP~#5X@l5+Y(ZR_?$hQW+@W^Wj3boJK<u{M#F||vk-JY_QG^BbFFHFXyV|<t;8D+<OU3=^HF_($DP|;4JxVvpH;YC&tY`1G|E<!^%^TfesYsyi3J$mL1^Z|ZwoG9g2z?cc2|Tw8{MV00K2#>Z3I`>_iJjP8{J_)rMq!5TN1*E~;93NG0|2OoqoWcqs}Dtodai$r*bjKL`OXE7J-GrpuEZhgh&N-JvElmGBd!ftg{0?9d&PqLOn{z<6LI$;5DtmyW#+R6v|qW?K+g&Wj&)Q<0+`xzS9%mB7*I{~D3b^q2zOHq1<0^7Yj|^2lmrc>gCXcEvWFvZFvUy@;Wf0)Z2tU|hV+tTYz({`=P+srmf=>YrNWh(e#G=;gM1uFL@1XTnX5u(Pa(XYkam`jJ9IAXrfJv>MWzj9R4`&n2H-Jo3@unLMg*jpfF*A72~E(fvO|_#CT(~g9S!w}I6Wc3+!4k1blR$N{5x15AtL-i5aXDv1;qFv8L7y*W<ex!CJjR#avpx_WU`8bU&Ok%w$yrpr#r{wBi>x&%Xgdw{{eA^kSoTM8g_Bo3kf^qpE;~nbIzN4Db-au_dYDFMl=v!Ulp8-JU$HE#+7Mt(^o_bCnwmwp6DF+fX<I<NLKUNvessJZ|F5ttp}5?Y;;nVyR%R<;yg(lp@9K(5-!2Yq@QCR2WKl<ef@AQ4C8D(TPW34*{*2_s8aifa^Io-mnP|KcU)1Wb1gx3PCI$PDm5D=WJ~?%JcK9d3gaz<2RNuO;6dk+v3ud>)*a!fhn)Eg9OgCkzUv@posZo12UxGHb1m}6o4toCTEkEtSDV6`cUc4$lIKEQpI;--HM89EFiA@U$~NDL>Q;#-?{DEh-Jt)1oBhX`t^o;v1#dJ~(N<v`VqV3*-bxSnJ};)#VZ2AtjFWA)mC_UjCtT1(ds?OLndvU~?sTxV$_n|Q31-u(A!2H9(vjlRN52H|{EExKt%U-(8YH(+xdix#^B~J^@8f1R9!s;hs=xgDK$0OhNhEE#Plgi0qgir<{F<qpZDC!05LyWToLH~QwfMD1RPczb>}>inivkO!Y3Tw~U2MXGVipd{6yFX^Wo)4t(?W)p2AH@#DE|$T%7O?haEj|%>a&4DE2WeLCp^<3y@m(V9W?zDkh9wh0Vz!lDV_v46PLbKIsU&)99<HR;;Fugwk_wEvF(Nq+JIm)>4-zXD!2dY&yTh=BecpNOlXmZl#^T2#R!oF_PE~$J~FWllY_FMtJwIoCsGZqtKScX5F-!{$W?$xR--v~M<KdyX=4XKZ9hJec6J)PZf8`bUW_y$L>pmHVwstbQ3+OJVqqZJkSv(yYdL?grJpo#fsa9WGZF{N5>${S1FiGZD01fjtouHBB)G^H4JI&p&BB@p6hrDI`G+NEb8D`Kene*QQvVsE7lDa2hgDrmkgzZ#){00p60z!hEPQiw41!ejcfnx02uRp`wqddEhYKT?RSwvZ7v-+(pz7|Fk|SP2hR_xi+Wg0hO0zwQ|5y9A2ZbZwvQVpwPEKDmc(WW_C!<zZFqFi+b$$X0lLHQe>W9I09`9VKSwKZuDwQwW39z~@%Nk?3N_38MDNl7|Y-u$pXf||XYYxK$QJWmCSeTovW`Bu?8ByReT|nuoAB6gbP7Q4a*)(1B#t6+#$F;fB?5PrVK-sn)LMhQ*$1wsW*oqnd#Gg*qBwNh)wxnr;0wKYXNlv==Ggov1s)S^2gd-tUn#0EhR#!elNys8w^fJ#WP2q@Aa=exo^jUDC&jb7@P#E1XNT|?}fv66r=oZrgo*|o4RC%EZz!GdBVje1TFjC55exuYLCZYr+6wrYH@yvtgVd#+RKn~eJFJn)z${po^<=dcl%Sj@rui%KxF9iLt3$i@^e?EJI&4)4Bjo2>*T^^A$UhCNF!ZISh1a8eQzZIeBtsai0#>*K5`IX=48wkfX0%ouw1hx#O&uF@Ugm@6wK3`fzCAvl9Q3ZN+GvJ4=-aBsu6p+$7Psuw=2Rs!Z$+W7M*m!C-Q7txdqXniXx=$*{xOnGLp+{Wa{6@y&!6Y~q{+9s|XI$#!KQWnFN=yW7>Kc>Opt<n&@sq?MHXI3EW)Z3Lf68%1mJ6ay8(SN)(nWbiaEH}LmgUeanB;BBAUv;NLBJ+JOZ87=Mar*aRLaO!<h?(>96?o<2HUinY!HcjzfXZjE8E?5w4mYtETqXw|6my<G)?G9Te)*H(XJmAnaaB(sZuM2G7rNrwaE9i=_H-7zNWq>^lJ^SxSqPYTyQ-UPBMVG<AdaNM?w;;cn8LlH#U$ppCWPp#S?1y66P>qi>+8_te2yPFo-sUcn3}fLK8Eza}L~mj6ti63lxoC9q1A@40H!8nHQx?)BNlu54tS`8i_d^FSN$`1&_%?^o<{{SjJ>TOA+0$$+;}VbM&WbWLEc1J|*@@QF@8!ArbGr3h?DrU<mBS?Rk<>|4YGF-tV%T%*t#Zcp(d%%uYXAZHQ1zJ7nnrzfF3K_h9NscpmbnbO-1+BAqVn<#Rbu+F7z0PKt8?zCFL4L=qr=mx{B;and0ei}d_HqTE}sTgG}Fvnh!;R6xQA?0$+nAOX}VYPuqfZWm5ARxJu;nTC}r>8GR5W&XdTaybD+8<knj%)eps%1r;Ea{Vi}kAJW(lg$zA<tH<=R@sK%@Iu91N}>kPdj|C$v_k2;N`aD1)6k8L6G+$f|J>t9J4>OAM?Moj-QT{kmVkgq3Mb^nh3SE1o1+F6&jZATQON5+LJ2aGCH}C-YEnI0_=J(dw>tk@c&>bOgj-Zu>XVSIv1^PP;d&gyKysbt>a$C@A&&79WpV;4Idrpcz>pSR!h+?Hfc);mjS>cmGu1SJUEIs_*P&|VV;@*k<Y{tvs)JF3XHBjGxK$J>bSB_ep(3O6mjo+Ik!mnL$znNKCcChbCx4bt;4#l(b-G5r=R6bMKs7bBMx*Eja`|o2ZrjYwY#PE)tMzL?Hth@P(s$;WS7r2&NJ%f|A#JS+x@7WMBd<?tN(W0{JbD~LPNE@+YRBElw)KMv+Sv;S7Z8qz<KRm_1~*;Y*i+lZD#sX6L}h<)94CB7$g9>V6Y|It;Hn5fZXXor{i>!u#rb4iLZ~o5==NW32qL{}Q?8FoJ{tqmKFc)z5hs9r=>ig3_8QY-UMiw7jY}3Me(H8HHEEeB-P}xOK(lrPSEh6($(o;4wmK@MFRj!Ef5vwdsB3Mx_=y#Kf+Wc-*ev@ba?iy**z*(kn5fJGFu4!kA)Tn0^Arjqn{ElW@_qSXmVd-#u=8y?`y9dbOW}dIq6TJqR50yQgD~}ugCYzSAde5*i%6}G)tfT}`I8|a%`T$ni{Qs+mbgaK0WQ>yL{@Y#d`2j9e@6MFeWe&F`prDO1ha;45Dot3gP?8(zyo>fGiFH?qZPs7j)*<+HkO{MUc7ooo=d9^<=ea%iOCD|mZ&5v6>K|)oiCpN)D?S-FAviR%VAO?jr<;Q8uP3J2<F?vB7E^9O+;@I=$TTS4IIY$H@sh?36A#Y7L@q!_^y|5f40^xXx(TjGHXM7M$n6G<4!h*<tx#yv1EQG%gjdbu$&N1e@wZ3{q4a$)_I&8VTauaf~W*fW)<zJgO!f^qk0)3ca&|I(RZv#qL(P;H%(u`DWvH5=tGDw2EPP4z22v4kC>phmp;0CFY+59k;QX@0wGoySx~*9GKE&t?~E;Te24SBX4>tiC8J(BqSATlj%j~U_8Oc*OHWfUg?5J}rkBWo_O}JpmMvOwyu{zA%7N&O3ji?a<1)vCLNF7uYU*?S!#)<_MF#~Tlf+p0uV|!&i~e8ee0{BR2l?ADekQJ57J>O~P(%Z0gqS;QggSbKTH;tjk7IE_oKpXX6%?<b4(G}w)k~Ux!cXu0$<6`ySveiYT>5mmS2Et*q?aPX<LqAy5~H-^?S+7Sb=rGnk~+1djx)pB<@q87qqu5$lu<8TQh0;MDLmGz(fxutH|`13rT5|ggUS$8>=?{hZ;yw$#otsrjqL8;lz1AxS{<bPVGVqETls7Pi+3nCVQMs*WycHk3iQ2yeBgT08FPIi4VrebE`8cR7N5^hn==j+s;vINmnt*dSyJOjKL8<JfoW$1;nugGRk5RfXj0}FjNu@^ynRN?72!by=5Z_5cPc*`IA^jM^;BfS$y-Y~QGdh!C2jPE^oo4{-?}^93U&hJ<}2MW@LFR!OOf^$wz!Z>1?rVLI0-p0LD@mi3if_jF1cKXKB{R1_p)mX%(6RbZCIb1nG2UJBblz)-oamYD-lqt?eho*dzjFycR3fsew?WgRLsNL%+L~;1~d^RY2meFgDHKVFi)u+7DA9~nH2+@TdIc|CmE8Krjr%i)dhJmg)H`g^uQ0OFKkWJ5iu05OE(upHs#?MHo~_daPY0H`}w{$r<%z#cXm?HXe*@6`Y}&^Y{^%CF;mwBk{z};s@jNXL;r^C=&&LK8-H0b0b?EuYkAyB4pJXI!Spanye!pd5b4no41ga}z<G&BTj`Qhxg{IMn7hK=oAws~ge{)HZ)JxBdU1UmR2sI?pk?wk4Ar&iFk>MLhJd<X*@mycY97}q&$YnwUUIec7lJ`+B$M;@K}ZRQ%wmR%aBF;|df<4%H~uoS1<1Rox9~IgshujP_RbjE*&@GAUY;VQ<<FpPl>CWLa<*P3^@}Gxa3qBe2rktGq-0CP__%<o7lu>z4=t~7>SL9S>U2!WkX;nm5ysCoabD2l3VD$)oQxxJf+^fZE!NH1&?_y&CoS}T6&;y48WAw-XPycSxRnn{0Pu+KhSWz)*kF(uGC1V67mt5KY~}gt%+<!OXUJSq(lhTu@dP*#q;Kdo(~Whi+6%9v2&D=io29QmLq_Y8(E<o`SXSh>1cGy5m+<%SYBpcTQloMrqL)n@Z{ZsrZ4ujj(WU!hMILXR$tx4nnwqJlnZreagP=U7Tn|HO5XJ4+HfAZGu+6k;!{F#p>-%THkoKjrLJs8+F_%y*<>aUig8z#u4mW@DTRNj+ivn=qLvN~d8QY!@E={%q1hc=RBR6}S%a>lKczL5LBfB}X`gSY_(%=YBdb!K>U|mo0)(27l4d6rw{;-vpnE-{>2XNn;@R`rBZ**#ImC6G}iGaz*$wTlJEuP}X1Wu1!4|evvqgxRNqNmEmbQq&8S^`zCC-g-;THRn0AY(?7;SfMTE)qLpA?oaEt!1BF?Laj{7Q8Jf=eA2(RpUnR2;#*;HFm}2b#Sp^^C9XpwR*}ihec0<Y!&!}_8g_r^1efCCqjUqxmEQDf#KWRjxeoEH9F;gg_!;afgYu-NZtNNwg=&Tfl(6l8F^@2-}FOO9{=@}Bpn5NlaQRgYvT82DTS$1AxO4i`hE1&=%s_d4j*TxT9A`hyw$V@I-9Z>`jT`H`2s+IV}!2PfFnMn<rorlJB=?z%jv<4U=i7bhxYcAcWCFL%^;Xx3=i*e%i=;DAQtqcRdIM%TD$?l6X28~0`DzHb)78cRUW_K3u%HN{r|oW3C=M^k655J#KkJI+$Yw!O>_Db=;o$Ma9}o$EF*L(Luuf0^`UlCRa_&-{klVQ)v@>~;6^<tdFc~CR39fo6rn5}PD5*}_0}8j#O*dJQ4>q8L=ddi<+NT~CPql$b#u`%Z}^LfRvU{zvea3(xw#J~{Q;Drqg>ic8#o~>Mzzdd3*^1o*7)IySU0<rmNR`|=k;IjAvN6j2^!Syd<l2F8+?*eAPh<L-DNB_4iUoEVqufFXUT#TuMZ(HNiFVZUzW_)z`9NQATTk(Y3nqys4hyqhO(l9!AM0?DO2<Bwc$DD|5F>za%Bs7{tK+crU38A2eV_eFe{)_>{kwgf;v^V`)=#CuBEX43h1^|2J(%TUCg)_>!yX)4?*jiX6R^s0lw36(pXsKrgI^xLOuv&o=MrN-9T%55qn9CrpO5c*ph=-ki5olkRtMo|L|m0=M*HagscDclYL!=x{{aKbD3QxhmzoPXcu)A*_N2equ{<c(l~4;;yP*#KW13gsgG(FLK5ZP-er(jn<$Y3psJY3HRQY^Gm*zgdWD|Zc>%)BKX2P4i)$bgJt&RZv<<=BO#ODC{Y94xx4dx8WmT!ozJs}B(VgiV>bU^mL$($kQ$|4Y;oh&*imj5qs6Jm^dQ@H7<Fbd-y6LFS_^zue8qU<-UCQ&mD+LdT#!E7OYf?!TwZ`2;*Sb%D13(_#5j`~#6@sR~xgs8?G|VQ=o4TPC6%k}$R;Dub*`vcHd+D>Om1zUG+}`HjNOR>qjt)ep_Iu6KL3pZN`*!vAu1hhQ16JU}R3Ur4*rYNStaJ@%`{X_uF&=DoE<d&#p!Yhs<C%rZ6n5OwQl(-}pLlpbhkWCZ6>K%itqzoNTTZn*wq0eY1hgQgtWe6WBL)+2rkBt@M&IWSjGgkAa>X2DL%a!GSN<r>4_BM8ZFF#1%IgS`fTI!x;U3G;-hV$D9if-b>ku<!qC-M~Co#QNCfp=%Md5laCfqt$7g2{<M!uma*AE9e4CT+$o||#)5jK;EIK^}2juIyk&Mo}WHpS8XMjPjqXx`PMs=h?+AHMG|rB&DF9?--Wcp!9=Hk<knyGf!23>PAox4{-5;qVRI8VNzz;5*VxPfa?4QX*@eg#Eb_%a@)}tN0MFg`KQ@=%Z&qJr^bi!%XuFn&Ny!lFa+$n<d0~qR7d_%;lM&UWr^UXzgT>&4cN+9cq`1hKHv?)yWN`s(RQ>FH0bz6)x91|6^<}Fg=NTGU+>DarcT&K9LHz{LG`97H33Dhn>vreBjY!6fB6*gWMhwciR(<M50<CChv9_=~}D3s-IcI^zY6-=2EL`VLvB3DUY^=LZgC|`A}H>M8-!O?T|9tQFT=&+iGq;x%`b}#9iaSZ<l`Bhi{rn%rO}?Bd~kQC{JAI5(89pmTU6Zq}+{ke%@RT3vZwBRNZJ8lqLHsktybsObQ3eYuXM3BoE|-LJs!Aep!7wc%X~%B}ys=l~IJFD@UTd|J-hdW5a}>SsrF28t=u~@nZlBY5qj1vsg_kTpA0CFLByVH7BYW))*DqDHd}0d1P*;wb;1$_CdsJyc?6Jr!U+{cD`JtCRbB>Pb?(LJ+!`yr{9cM0m@tbF&wdaoi3Mtpat-gf7005N%@>IWT%5f=pi?-qZDTvn_9Fr;2I>@#$_&^sPt)Ld01!b7}*-Az2F_@giTz}-k+F|Ai_oLKe|{AlOKS2tdTU*KN~rg3RAZCLo9y1fDhIfoM$n)>qzN!Pk`_nR2@(n@Ds*|wTwzB7ZY8Zk8X(!1P5N5Df)qfGm9%BgGRsuFDcOwVYnmc6Asm^&s)X0>*b=#$hbJ;lh6(jz?wvY_u4PrA11jP)4&tqy>~|N<HPSGMwOTAIm%KNf}ogLnrmX4BAW02wj#w&n@$!vA=a}dQ~3trZFub#+&C<;VX2#9!=nFx65@ZXE$n-T0=^5J0TXL@h-PnNftCyO=5_sZ+s^~3XFhNw$kv3DFmpcB7tYa%JF}g6IVGX82t{q|$pARnUC3kbq|9@|Pns$*9BJU{mxmHHDvz6dyy*F8YYB9{;+T>6Jar^a7&%!<Rl^T?O!1a$0dZF;gL%*<W&XzAqJCRD%y7Q4&CaB4&G?EzZJ!)nbL0al((gA7tfdQ)n=7#raH7xev1Vg)2>$<$&M2mh&e#V-R1tp1I|-JOMV>2}4uDkOIAIfPV#U0tX0bk&^{zB&C9*(LMI`;1GPliJSD#88t(?&e2~xJUz3q+uEfp)!4J$0hJ{tQx-ssEcu%t;BwnN+pm*}qSVpTVhbTAe>2wTZprUSkVSK6s8_FKjrh?}^r&v2&=Giu4vTVGD=B$+W&$@l*ho=dUjt*xctsj6_+iNd$;h$s!1nI+ej%56e>_NbG<u!2#!EvZS9gRdX(+sS8aQnUcCB{L^=!Gg7zL+No<C4)~6!U8s^u&Qj_o4Y>%O#)Zqv%ToZU%;v4eVAnUtg*E^lwpK=1=5)4)hapCXgtVlt?Se0e3eY6>$`}$muH-SeJ8Z3-(oDgu@}Fo#N60MUnS{pac!b!DhzQiKayFiyP!3cb2K~hr7UEgQTd^^Vpt?ejmy*m!^HIP`M2+is68isGtIR&(l)ho;i0zB%0Z3}O#qxP04lLUF6>X;32#_2!<ZG59RhahAk-sUm^1&0WB5qOJmkTCt8q-r0MD6|ZAF{GBD}v~z@!}b3<8jvybpXY)c}DU3f5Vo3MaH-<#aQ{!Xlp!zxfu1o3Kzew(#CCpT>n=b&387vS+NW5Rs|_w7m9&WXly-<8LVtOz(NF7-gYB?YwdOwn9KuQpA6hrmCMj1NrZ1fFK3Kojiq;%qPs;#yuD?(&WT?vRS)IzW}5qJvVsWNRqV_;K_gU-Q}F2j{RRMuQ_yuoa}dK4ve8&41!%|V`)siRSjyzRFIQ@)(u(Z56QzJ4^K@+9ZZ#8h_M}_NUcf{)+8aeJT7spn-TKC^q_e~e6C(*T(kBJ<fl+j0soOQ_6#7X8;GqI8DK4?2}Vq~>0o@RF@X6mZf5<m-_|iV%KXG^MO16gu6G*f?Z`~x*51YMf+ZdIR+M7TJs~^i!C@J0f6Z#9RQh9#>~Q3Vp&<u*Hwp^Xy;Lb3j`E|!xw`+7ayy4JsZOOOl2}LZcsSO3W&D+iWDng6^bU}9=I!hrFTAIUlClMT*$eXg<7_8b@5Zqz^57>4v|2aGqM<FVoZhYo=a5~Q7CjH-izHr*z2`ZjpN>i7J~W5qA!gWK)kelDzoWnd)&sRY{X~8E#Hef}a_@nna|w!Ww5tBS5diycCcV8HG6|~d<PdF)P?=)~urDKj9P0t$Yp@o*ug+!sKQG4j8-)Z8T^d>v@mW72)*^}UAQNSC4K3Joj6;H?M4x#Vk6s^f?4ZiHhaLbxi-(51s*h2ymeAMj+Bbe%6NGxo7qSYShHps?6w>SklwyD%jDI&O4Ahcb?H7dzFq2-w+<)`v+=K>QnDiN}aXobwM&8=Vh^adJf)KK*o4@oAa(4p;5`BY1pd{HZEC$tVI;JKJf)~)oSgTZma{za81iA8;ya=*oE+RZ{#Z_w9De&Jle@}~wf^-$7#PMZ?%qNZ2(Xb<mK0Jkb%zjAvu-LVhF;YWO0P%|+X`61WQ>it7@J_Jok1fGA>M6q-D&p0iywsc^YXF%^Sz7+CL138p7`7gL1wP5@y<^AM;jBg94B1|VY#|Re$BUD0{=u(=TpIN<ef3}pbK6aplwY+5v8I@*QWFwu;3*>*r9qO6ChtGz_$%x&p$SZ|B*rACrOScF2~tcBbwv~27;8y=2g0w0OjgoO26=PItD@a3UCajk15L=%IUd(}ZUL&4x_++FlpsY+z7c~=8=$v_6$%|U$ee`3qtHxh5`L#6kZZqq?u2yy3qOH8TlE8@HXvCLdA~!hDS$o}q>&yn<u{Hr*vt^lByYrhDu3iZI2GX^38;u>6V|{UR{nIo6IB$EOGIe&-KE5UG#NWTM8OG1X1IvN^kPmNNHLuJXp)<lnp*0w-Jy{SbC9W#((!Y(g9xb1o@?1u)Y>vdqYp89=1r)@tWt&Z@4qbuUSfQV%_+Xfm~W8rnn6t!x2CKs^IMX#E*VPSSUrYl8!JX^Y5(Ru&w10vRGu~lUESXzPz?k?JPTGor!8E|Q^vCw6KA>}*%t$0fZHiI)RiwhhQl-G)DQk3IAU~uasBC+Uy$#JU7CB^n{qwfbABTKNo()uh_W-17tu9jXr>p94qyWD8u5LkWj&$v%zv$Hq)1A22YB0E)psQY=VOqf@!}+(8i7f${zg_88Az<~qsu}MU^<axi9JD~4KSu5o41p>F$WF_BnY)O5H7CRO+FuwJDQKyA%Fx03U}{&4hX!xt<QS<&4csQuoXuk+5M!#c_KQYK%#Cam|6hBa4BzTrH5s3BbyTa(Q`BU9JjHT;teVw=B+mwY1Hg*sY7DGKB1y#WD@%D#TBx6!NcWwP&nk)-Gg6$*Ch#?hLU{o?m)>#v)L(C{g6qH9dtR!9_RPVgbE%V3V#~&Ix;N-3O`XE?E7m$pejb-bjLAP0)nU*5OrG-OgpzDv~RV*Ch90!3tD;3U8-v<Kqwkzs|)9x^c4%dpU@u4-a}4wMnX+Ze*L(D4tZVDjDS!0Hi#7Jq+Ptn3W2~f<sTeh)NHG#vKB9o^EzM?-F#0~Q$jok4;}!e*I!2V_1g2u9p5`^U0BF`G{=@bn58={Gh1n~4;b(X*mjxDapKxbDD;S!zO^1hoCT4IgZsJ$&E0In_bi4NHT^|bzQjsB&^B6@ZyF%VKEgcdzu;&EsGF5<+dm11R4jKYqKXVw0v|;4d176Go=o%Z6YYpa?%N<MDW=!m;yPg}mP->z9oAWRo=sR6pf$}d)X$$*NsTH#lMeVMx)X!Y^A}lGOWEcZ;C_%{{VM-p&mmHq);$c|aD|oY$@)nR!KKdPkxCyaV=#Zq8ZJD}Kn$jn(uEqG;p{hh^Z{!Xnv8*i?2TdH!Dyu)TpygG*9B8&q(plU7fjhn_<&ufVH;!?x@8~hCZ!c{R8FmeUPYyGSGZ9DN|J!IpifGna}rm1GU?>kQ#7fAKB;l~=Fdb_jHgLrnm89%=k_xJkFmzm$onl%siuQ{vz-~{-C<HWl(ndjr~5&QVU_f&6f+#|)5;ljckf<Zl7<mQ3pCOloSE1Z|JLxvLejqE*ChXg!qh~<je}-EhzM9lIJigo;~fWK*@d&_$>P@2qAfL;oc8S%q#>?E)oz~=erV>8Kt>%%0%t+=D3FxzlCKNt_ZFHQn?5PO0|R)GBRHwutOUv?U3o}ekh;7Rx$YlU(vombM<N8o5eW~$hZQ4!N+S>edT9<^_F$lLc>WGKH1+)-u!5~8J%97*1?Ca6+BFvS+H1MHEx&LVmWohnJvpW!N=d;m2$Ina&aLX<Ub&y-YCDB#=bOR`Qpv1KQ@Xr7eYJV~B1Me;S3Kz2h~|xt$>08cw|;H0Li+G|3|W?-)#!PBG(}mg8$g-Yksk}yuR8AD#On4fj;$z367+xW)gF8_NSAv+?o;Fs%dslHEBu$BzQ}|@9(2JTw=%T7OT8c9m-pmt|6MnP-Bv;kWnC1w!#w@F1!kDL-AskmNl*7+bG8B7E9yE|{)B=--2C*0?lDbzgIHp*%c1sw<k+M$z9j=*iPF*q1b|oJNW(v=G_WGNppHmeYDOQsgfaaW933S<&od!d01a%1R8^=Lcf$Qct9m>=qwXZnmt8u+la{#Z;s&#Tw>LO8&xAHHLHiXb0XCM4(IPk@TY`ni0Do=a2ii=Qnkc0Tf~|*66yT)Cg5vZGEqO~SlT67(8JxT!WY8B*tv@;jP8w4ScQl31H~*qB5^;NBUE!d{0;9dl(*8G?X2%|M$%cW*zds*o+}Yto>z+qsYl;MjS>y8xd3ir)_!iXD-9#u7!~}R)K#?Y(G?=Hx%zMLoDuqjuSk6bv-iQQ!;e-x2uX|!D&Vks`Mo8HdQdY3Y&GZ+XLjXdcN3Sxm3WXB>l7$N82OpxuhZoB5V=gURBJP93?>x<Li%BzmmHj;cRO;YTrej#rr%5<6E-E!kC2>pr7Gun&(TGtsAUTmKWMIlG7Vnmq)4KNe?G-v|r^lYqeN`9bJm)2&_*EVL5kphiK~H3|NqdFIg+_~Ep}md{zbzF8yxTbp-@GFrm&%Vvg4Z5Me+Vn2vH>N8IuN>Y#6tD4fd|Ezlje46&{!WNsZeI@W&DJRlE-sp(zowbNY=SNi@_HQ@*`owTsR}zLUz{m(Jlm6LYw{p;!Vy8+Zi-pVlb>JTY2ng=cPUmd6-inp;;hqG%Tjo<W$;HW!40qPq_maPX<4)x-2NQK9UQ_)dQo-ASkzzST9Os@SNAq&zIbjBgK}ERJ<?kfwiEdaFI}dPSh)6;aZ|Iy=6%djg)nKXT>ls=7;m{s5rdWZ(@R*c{hRbuxSxq=*ccW89U5)ryOlF4+S22FDb60-e0sNazq_3fUB&XLM5O04=rSXr&FRCDo~57qC*Qhy8KnVD+t<Cb1`I+fm8@YqJ^4Vx?EmVP91A&96h?__`Ef+K6QURPOQl~F|mEqK!|uBj9}~h{O0PiGLKneVS&Hlwj8bOK%X*!Fpd7ZHqUu(B*tj!Lt3e5^&`;&gW|Q4TKvI7=wJo&)R^(ekV29T91zLbuJw?>+(X<@;H5=zE45GLM1W`wMqN6OH91<mhzA3TJ|P8v0wiUUXq)ZP2+AKs5^(B=k>2x+sD}W1C?|Z{0DW7@Npir!@c__ny+Dnv32xcNVyyj$51&D+qU4!Y0Z;n`FxrU$GgFgUf&T369r`PRaBqB=9FX|;2zAf<@UG?U>qtYB=g~F#h^2#s%zkQ$7NgDj{3;7a3~E+sop)kBI!z<RH*xFKV*6a^C9a>Rvqu=RmO;Z=qhA3Tk6&9Cl125l#a6HV-G6{`t_C3)cHqIDq-CK`=@{FCEsf3XE+irmCKV$SjB?40R%jq%zWYC{2ypzqmHO#+y2no7)R?nkLVw|?N~3p8Hnt`3mn$^*YykkvxI^8!f>ukCwu`^JYa3o88mi@uP~rwRlfynZwssqg+CcN!g)ddIlq{pk#3Y$(=}!EzHUC7IpoZR-+R(SA;t~jl{3(BJQICJ=kr!~7aw~3aSARcFW9hIlFzx~4Xm|LcapJPl-*=2{;c=o%{jr08?n0+LxE{5>`y6~bzF>m4_imIBcIJSjvbXz3VTq4v@gYz=21qcdQMczVph*iJ1}_)qrA2QylRXhCy|UG?#wG+ZD!a>tcT<KRn0IlumRdct3}P*TG7}6g^mQ0sn5hlBI^iBTaGMSSt|nLBI=cg3XjxMN=ONyV)QtpZRV2Y7?f{S^h#rQOy+dIEqfmAUDm+@Px=@3TYr}*+EHs8OyEo*3<Nmus?RF5Q5ybf7<5|%|W|Zm-#4W0&2x)t_LR*TMNb!bwF}4FFr7=yup)z%3?N{_6j>e!U5lw&&`)e<a5edPBk(Ogn&~8^W1MxNp;!WT~O}{E@sf2GP|Lyp9!}bs`AcbcsQq{i!O^JdtY*@o27hqL>LrouBQ_E+xq$5-;NxN50X=V{pnK31m*>!=9P}|<<s7(JK-<d(T&|*e#h$e96(a_V32EOP$k%eohr-eJ6C735cC(HK0nbh$Vxt3ITEK;y@vflRyDG)V&GY+Z|8*ooge}LZBU+IJj4x-S4891NvTJ5r>5mE^VU*~9I1vMt7(*A@qJD;GjL~@I8<WZB2(wdxkmq}nFLAC;wf)`02$8?u@P*~Vq1|lFu)%KuaO6w)DF6J!%2Fh?BHmVE*v@J|)Hk26!)8&Y;95Q$Tz1+`aNfRUyT?d<GbG11zWq#xf<wJ4TiS7a2iGe59j82Dm+o;aJwT3S&LcpGAiAgFn#T6PreiXH2ulob!>W)4juliY;CeYYNXR@wVFDMI~F@oJL{UEq@l^c#uppy>QUdF%&p!vA_=HH-|mmpwdqxS2CE&A(DxwU!ZtOviGvrGnH$Gk$)xGc-EmsU@Xikp+?cD|c!<Z8#yzfTI+!QMF`3cR$>S;rh}fB-m56+W75YXoO*EE2OAAgc|oKp6V&Z-B9;Vy!p?FLNv-D)S>eLAGe;&N9lgtF})$m7$~^!XLC;Q@}!#E^kvfgewG{=^+Ua3C-v^uCy3T)vJ8xo^2V>cDsCS{&uGL>xkOqDgFwcYLv3-kVvw%ld`pW9jyOlxb#Zt14XjI$ezX3`J<lUQ723)H7i{X8o|hOD>%q?lko%+eHS5EIfKv;Tvsxv9;0aoGjhTs#Nv4*V}nr|d->I1m%Ed9HoggAD!745i80w+Du2hsc+0|~fPZYrN9RgKF68j3A&F=J>h5RNKXme+q8?^|M_aSOTt{rMCZUK7MCXI?6hAc}b<}+pKJ2denJ*Vew2jyLT-BdyexMI)GkPP`Kj`RAQiLr92$bRrE|W|ma198PFQ{uZs6z?nXpI--FL`i9drfkiKIuwG9kKd?)bK2ZJfnC{sGy3BT+yoJKef&%GrptE)5TfCsxtsb>g}`yTqNud6ZDGkjkNc$L3iuT4)@IiaJ)LZGO`*3l<9*F(76U$QazBxT)9^oI(4};tO_=#S$Gf$Z_>9qsFQys2XE!oVIsLa5*_A|uesN1wk2&yu%e1}0YC*ex@cCErF@8&t6`ft^h{Z3Rn55$KurjH2MFTAK<Wps6K)}J#g`<IPVbFJ8>a(M*zu~|X$%(`AXzN&I)I_pbUbKZH96~Te^>+#g-eB7e@N{Q-XMa8#DTt*y<!QS5NVCVAbkK4$sVN#CBKt8$>`%#WwwkLM-&Vt52*EAZ%@WX{Qnjb{BXj%W6nG1WqS=|-Ijp+WW?-_lca{#5_HsVnJ-TP93h2zuB&Ke0Os5#70?qAm&2b^b5BP)Pb^bPoiY4GN1PlwLR<w#LTiyD+jF~GwPVu*hWdNnCa|BEjnQdYdPA#mpN>KpccQQomk7oeesVSSMbQIj3T&^bRDJTwIT0a;C1VYQ7fL>-L7=bi?r+HyR<RNF8R8kRkm?Z{CRa>!4h4l;Cqh+x&Ro=DG4KhAdE@rqi_CjB52pF$y<*e+M_+SAx+;Nl@sFL0zsJ;dJE1*FGX>6oK3BDH+(-QJ0v#{G#~danRH8<1i`TQV8F3B^LpbB4piPyyY`r#b%08X>jg!iPcYr$s&VO#l+=!5y3xWzfsF0wWVZo?3gg~ssAf5@MACtdU2Nxo+Id~SJ%}c2`Pfs=nMd$mE3Oe+;>~`D3eR%*9G15}P=|zLe<kI^mCv_^AQXYk`;pM7x3NTpVDX$A`vO{{l!rWXBClSwC$O)}@&^<g;!a`H*(6=8Xt!%gso>jeAanE0}P+b{}ViG`Av7NcJn9a7YdV2+2TK|=Pj2ixAI0RxQy)<#0s6b%sgU+MEl>iL^BwgV|X{!WP%NZB^`c<qfAYJgrgbjiKxwy#}=OB^l>zAe8D^%ZW`{4-WMr!*8-p=0ir`w%9m10Y`eG8rNI2WV@=e`Gg13TQQ$>mgY_}ZDq$P18^$`{`S%K$=@NMPVKugFEp+ekGH*^#>av@c+U%i557;l-OE*Y)k}4<wRD^pucP6Tuqc4D*;;m5%{lbCo<oT;Nz4izPcx(898gS3KxQ51c_1r~eFzRd64F>bqHsgE!+3kmHvkK!Fhx=#9HQNV{fFbJ-WXV=n6fLq<yQ(g*33c3|NOrV%5q=O7X-ow=2mDB|ygE~G&R?zwNI%)4L(+GlJ!KxHMm0rZ`8nG@sYg(S7GIv`*;?53%5%`*ZafG->G;lHsA5?Kjrd$2sgSA0Zg$!+pJ&@hgQ%2Xs+NZBZxpeuER)CJ?PhCPVka5X<uLlfQWQ1h<dC^{r?7j3f`0DhZQd{?hma3v<5<(Cu&RI&_}0>37G#;-+l>rDo2r#?>&f(Ag$Yds1)>?3{N6_Dzp9C_;{uB{?F<0ed)Fz=~_46zDC;q@R+u!j&Eu_S+ocnoE}WeyQ(Xq|+IO<Q!k%}5c13AlW*7ZSSASm~;N0J;F?V}_J6_ekvz1B2VBSMZMI|E{ykTrDt_QZ+rh)x1`AGxemyb;{zdO)La31|xA}4${qFDpM$ak_nOcp8>SJ=y;Od$(}r$khuQAtQb!n&gCL(f(Pc1bcE~;NUL5(_*of+_g0If{AuOGd`FcaGNt6r8i#(2brFg4p%yDz@X^oLz59K3L^q=CQC|{w$a$?7X1E@()QxD6z+1-op8|h_qHKp*29}J2*OXr~=M4*)KcNlh7K;fqpcJq+rph0H8<1y04jkyQ!2T{Yaq_iHgMv{4G2d%3>Jui>pgp3P;eSLh+g_k3&d-P!_`db?!^Y7AuSYQTVv%vo0o`s#+j(qxRhEE3gqXgj=UQU6uN1WA6Y2FNXC*4`wchehV>j_m1GsHw!AE`NU;VUor}Fx_8gq@?5_g}naaQNnaL5!Id-CQzYl_gRheW7XY8`A`YU0v;-K!rV;eQDpl?TW-a2fN(mb{<UTgZz<Jz)oA=dx(kFQM%3sX@cdffq7+7r_0O8LDUw7TZ7;5*MK3%%i%`7^azC!4*n$FW_BR0Zo@>OB){!?nu)y0fq!7KUxlqO|n4?tbYpDKzj?%>z4~;1Ew&7Z4wxJ1wa#BQQ9N_Z^Q8$7!tH6sjte6!yZzJHnT;|vHG;Y7K(O&IT%&oFs<Bcd3^%IdknW}t5eB8qsWOzo>wJC$qk;YCmNNS?ao-pL26$T7MeuIEzS{aI02aa_OeBx&T*E<TyT_rpCF>cEuiN9+=vu0$1SJ}1v?jEfw*U$-e?{%Zr-l+dfU9a%xFO4MULl#@t(j09iM^{(AXzAd1TS7y*;PXB$!5j15*yyB=`Y~%i==E-F)_3aRgdYQ9MTAPN=2>aI;~G_`+ZB_5&*6pazGR41$48XlY0wVnswdl<+?qRT~N4i2STL;pb9CQKghJrIaG0+-YxjTZj*1j1A8aLV*M31Hc2YH4V=AwfapJ#0IzOz4)Za6irMJ%-WcwDig7>8!dwY#-wcgG&g26Ve`X>X-(CPB!f<MgR#vIb3)`OBp~dprq4A$R7Ch>K#Vz;a+HPQHboOvv8acUZ->>wyiFD=X>LwSB}5}a#kOyo1*a<Gt(EbNscKS8!?76|Ru@-{`pk=VFcx&C#(Fe{#-VuE8b_mH!Mw>rXUt=4`k}fa%@7AogEToIjbnmQ;R0*b(9no7)JoqpGH(LHkALGnZ_H(DZ0aA}?{W3@OOBo|&s4X{8;qnE+j$355XSlWvQgc#N#@we#)Rn1$|p)|3@|)=BIaju(2!>E#G>QpsuBu4ZrJJ&HrcTqT=|^r=8}2)?aLNnH{N#dn~bh~`8{+7d3M>_bP~&8pbJvfkdxdcg_<3&lhOM@=c2oRXZfH*U3VB|+>NaAC3ManDe%5@&|PYTui<;Ul7d2p5PWv|&l~kgxbL}t_aM7A{O8<xLkSCti-tz4;NWr~9*~lZc5gjwQvx-MNv1U^1EaGR2Zx4(M{Cl&CoB2IWp*f^lNa35cEJOkU<j3{Wk!6IVLl8nJ}OY4p`mJFWpIQ930H)PjwcGuIXz(JyksUo5b@xEgCTJsG9efQC(_KUG7&qcawhhUtLT$+ka8dOdQbodvQ1ktXuu$YMF!i2u~z)3%Mwa{(!1D^=7W#7*#pzuy!{_th<i4V?O(e$##W0L!eZ6A`wvFCj_|YZ-1*DwduI)GN0Q%%{M+*Q|J|~2+nyRrXkTnPnM^zrMX1pK;(PAcxs}@L#t?Mb{O10*_Q=cLctiWI4P$(8U;10P-24&hHp_M2Bc6{ap+3u~-_N~efBe{4`uq5v-0ru$pOxHBy`zh|?cBA4@4=Um-QPQ}@5?a1GxXP$%>O*HM|W>yl+Hnh?4TUUTo5wv`)}|4oP79ipL6ip-DQ0KG|DKy`>ktl?e*s%yJLm%p)-4YaM`(B=p;Kv%9Yz<%Z|V8F}GV^U55}xT?pHis6ULbd;2})czH@DNALHzcf%a6=z}%%I9LdA^NZ`f-TEcRwsU8QBrzeIpJhkqmMtat;6LwX*Ky$-$yDalX-x_-MMyl8PMA)ZPMQc4nJyb3&fIu<D-Lmy8sbe6k)wE6M=KLDFlNsWRBLR8h<r#u-Q0te8i~t8qb#Qiw21(Ls*%meW>PkQrfOuPV*>)Dlf>lD?0>r*l<U}IOZ)BY95bdZTOm(?EHNorzwWa&WsuHgS0I<!vFB1g#$eoMxtk~p9AwBZ%5~Cm3_h%YT}K)*jo54Wc01yO5Q&(|+%ac|$edBM&oWtBxnh*a6d3~yRqc(-I@kt;yR;fmMFN{(lLRP$X-JhLGXVhsFb5%{9vl`)IT)-7AefHLhekgz7$p6;U<M#zK$PSHCkWwu-~<{xoU3CU1mS>2NGi{HXeyUT<>JBFM2HaK0*r?P6N1@PEI78K!v|)A`5=HtrGkeup#TNgP{BI589Eivr_zDfuMIB%1ds(44B){B2#BX+L{q6;pb!lP5C#NfFqekRM&lI^j>d9bC}>=lj!S=dAhb`69~jSffG!^?J02LxjBqG8?y_5G%|;{Por4Ao2ONnC2`AI?LuACm>0mZiMKd7*r1H^tR6G+Ra6B8&b-{ox%@M+>@W_B@I2{TRDj-)ln+X;b9!L}wAr%h}m=2QHZl%k7G#VDrhlix%(ZS<Gq{Fd%R5%_O3YCp#Q@L<Xf@nNA8y62~q|%X*fazp9JjmH_{~Z+&jE5$~lj&T1RFG&iKs1&IB%QVlE$OLrd<RQ+a|R>At^(uHnMh4i5-0^Da1<00+b|(fP)w3*4kAS*8=}>rQQZT(y^bT`t?DM{)_W7CpiK>-K*U8=SK@mC=BV3G9n0v*IqSsz>Fb3Xd*ZYNaF_k7l$<SGt&2jIk`2hh&7u+gB`ycUt^FDo03&SX^@Y9aTq}I#m2X?0FLOT`E$QB>`}2;-R8n8H`>thn5w6O|I$?!T1M3rh?`h<SN%Tg?un3Wn%8;c6G$Q{eC8H~=&P*ygSCa#CVK0LFw)@4_F0hwmv&v1y<6a$*I1qtuhR$($`}?D}KKvN{dk?BsEL@h%{*i&7L~t%X*xa1XC3#^x#h7C45NWvUJE=fNxpJNFV<0|Pk|crVjo9SvK5T0Pakl|(msQ`pguKxA`Ri+L59v&(M(6AbC1|pM3L>U4Y4z5*E+L#dCG`ra2Dbg+zgOMY0!1HL2tMn6uRBAP5-MBz&aLiE4HXgrBnzp6v_X<23nsd){#c(sE`3$?DhA)H)acOLx~LaM8imW&kz64iwvnczs?lgn8qFqRk&7Y<YM~HXgbWSbYrt9r8qo|B1BD6?Cj6nlg9?g@iHQdi%0baE_NNjd!^pqIrpQU|ji6kuf8(}^n?A-U&45ciYN`kjwcER!5g);nMbRJR_L7;s>iy}BAp+4R^tk<N9-VI67Mc2!%icc-vX_QFwrdFEI`<IjzxL*dn6iyW`pEooEiiiLI9?!;y2JOR14rQ|9JDaX0lH=W2Df+ja?I=CpP&7^=j!pO$0E_mp+g5r)0r?29Bg{aAWW}|@$1`EC@ixr$|4NuGgo3Ch5Pxi=TD?lb<T-GTPlS5ZxeEDrvDc=gl&O^gELWPF;PU)j4b9<wNQ-9!#tjlMw7`ZGn)F$*hJ|}r<YEJCHM-paw26``V?c%*u<=hh`p?$hN@D@{H5C|v1J?n?FHr9y{6dIQ5iWIiD^w8`rV?bQW1)0(rHCd)x1DD%0Jk-aHu&e6Nh?|Ny9}`vHY$ztvNC&BkJH&$)3V4MqFz=({vA)Q7{qHh;lYsO^SMSMm#uCRYh6F>gMrGCK;`HuE&%%DXsE&JdJJIL`@dOXT;>RpQ^A<IJ#R!YhEhTHAQqDW<#b3$K_N-6Qu!SUg%F6E|jvNWO6D&aWoyenJ8;hq8kRXOe$7LqnB>2P1F&kxwF!cb1eFtrp{F9nxSjLQ-qnKm(F7X>B|KUHC546abT<5q^5=VeS4vvIa4DxT~sH_M9kAX^dn-b;bb@$eP!&0?p*$JF-l(OPs)Gk96hd74)MXqzjBwqUyS`L<y*&ZcjCGC?h@=e8PE03S)!PD4;?H;`?iF)$KIcC=M?|`^#hl137WiO6vFRq9JMYSttO1tnXRLo8RD?Y^uTB>go80f4&Q^2;mXKcGNX_JL_on$mfrF`wuLcbkg(u_<oaSq`1~Iffws%XkUKi~8pGXg$?tLG_ASGI%{9*}im`p8l2Wjf#*;`xB@qktI)=+Gy}5lv`ns|kzl-YHK`#ld<L$7`+kCeJ(8n|5QK$M5p8-e^G)Pj#1qll#qzfbrl#5to=Qg-84P2hYfdUj~#z;syQq;k?q~FTlj9^Yu>>~w+&g8<xy1f8}StcmFLPm*-brb9o+!Y)hHp&P!!9v6+Yy?NU554|Et<6SrkuhRYIg&b)fncUhYY-Yp=6997H<MY+5Y==r!0-@NlHF_Tam6;Mdv}+Zi*RzWWv~fskdPcm6o@F`0EmYmJwPWR;KisiFlpf2er({6Ut^g$Gn$CnxSvm?Ci)MdAPB*P1)!Y)V=hw6V$Yf&tOgC7+e;NOV1lklb%Mk+bQWVJ8QTWMF4~B;5wQyl1EN}Cmk6$+f&_~R3n2!$8hkG27M#IC5;9E4FaZKWCl@R{m|M-uG!mH*iK*nI#GF*Elt_-PXl6Dp!sc)o`^)CXyWxC;gd>Gsi3R|ExA|Ip{b1|Ne?O=d685><a{GS>o8==^_nK*xEC0gYBJaGg=j*R|w>`GeiG&6B2>~Pul7x2rRml<%!iBIy#op<Dm4{<0<J(vHPvXgne%hc%Uxsp3?qhY5TSu@TlaqWhI(CuOIrYv`<wkeA%5Rw*+~?MqrmlD?A-`ov1*D;ok+>!;>0DGf?A%v%+_yXXjqTL6f)5!T6LOXDcnp@?TZW$1jq>IpW4a6Dx7b;qB?FAuWP>dF?px(=eXtW^p<UpZXv8Mv8$(Fhm;}F=0PD1fIi@BtQY&Jz<W_Z~%I2IRNwTKu;$lU9=DJKLo2izKhM^#siGyKeF~}Xc&C$dIbyHi@4F=m>k<^j6IBW@w`tVDl>qpsK;#`+pq06K|JVeDZF=eVY=EM$NAwR2RN@xhJ#<k=tjPS+Xy*$#nxBHyu#`8i33Kb?IV34pt@t{Qx!zSWlka00!pdEcn-|59xFMf(sYjQC|A_-b-G6;x=9wO#pP75~iR{Fu(_FS2USvhXMZ8JrYBsuPou;ip%s#Zr;HyZYB-IS!NrC4lU?-+$dj*C=Ys85mb|D7Ya@zWS7k#1N_ZmZ(AiHcM7Uy)0pd~?e&bF0knkN$I&P)6I5IPN$s*hyasMN%&2ydu3Ix;oRGD5kqYZdNwp-)HKl`dqLJH&G)O$w-769d7H&W+S;vC4<$SWVsm_k_Aj~005L!Sg42g;9;^V4-qdmmKgJ_Ce4MjE-n<iAabfv)wC>4S7@VG^!_>cvR%6f-EGJ3@7T;xy5Ehu`pc}H6~^>jXr8ZFpaYO7VM$_)gk)0W+ikCPC@i8(4AWxPr5(@3nK+z|Bz3AF9~;*C+7YxK#hiLyZ~=AGk<d+ON@d@mvPmaw!ghjqi>8-MiALrEby%PvGDSt8z`4Z|SuDG}(aUcB`g@%<l*}HYk=xlJfynmW$TZPpBDrP9*W66X#CCp|A5^1|^2XE1+tv{i<n8fJlO&=rHC2`AVmn%yRHgl%skfDKw+IpvwpDzM0%B{Cj7%+}y=~y(VrDk!w+Rw4%UI|UN5dwJIoZ=y4bgC0mAVzN7kB!N7&S2lVQS{%Np)Jf0m8^*S!}W9@jQMJ%mQU>#Q?*)AOYz}bJ64R(F#?H={9x_*Evex_+zk{Mi;Uis6^Q4wGsgU005If02m%9lnBJ}Xf&E7S(@nw<bjBj3lK%rNGT*uAr-|k&@jNj7y=-G0R#a6-x2|?{4B6U0%n*p-&8c^Kq5}RmEStX8k!nM7l%4Od7_IVOXy#}@J++miz==idRZFjCvlCH%K3^rs*bi=Y@D^;0@~7|9WhTR_@%1J+i$Ua2Ka>GaUb2Y(+kXZ;)?XKF;-LDx^rNH^s>65tHRVEBpWC;^fPj#E^`sEM<R0K<K(F!RS`e`&jbr7b^Dn%bmWc2g#8uuiW~-?iazl?!c(rdc)id-GUUpmk`XWrnI*)3(88xYB1L(Wl<<xkUMo<A)pjsgv-F|U8d&eMvJ#d*M@wqGsz|7gR!WkznlO13o?3T?4hsB5wn9*<*%ND_w>-uB=LM5jp4i^7sOnq%Iy+3AhyZe$4$d;%>SKF*CGCs;sJXGzU-nqm0tezvJ=&HfXrE>pG&c1tJG<5HZ5~_Q1Pp_*DP?<VOkRT;X;f)I$BT_N@@QPABIV#PvuWdx35d*wpAvojLjJAr929G;rptjZjxi1`_{IT%JV0-!lN#%#UY&E-&rw1y)OF!RkUnCcctt>X67}ce(r*T|W;@qA)TtOuAU670^utZ*kz7N!+f2S=uV&6^e!Jw)D{+r~K+8dM%l^s3cFd<&(maz@*~kK|3a+Ad?pY<?yE0Lrh_EKQV(sEHI~DY%BHKw@=MwIMS|^C(uYS~?uQX~=odoBvRdw0VtJ@mi(j8WPy4xlnxkv7Qj!~v<I^nuaO))XB53YZBGp+<5<l1nyNVR<9?jlYq*7gs!;m|(exKBw}QRVnjasi7^Nnscf5pS&W`;-B???Tkc@(oq1p3ZVJ`@;0xYPdYEA0D|O+l6~5Zh&873;{~LOj3tRgh`kAt&j^hy<wNx$nahj!bgF@JD@udpgmT!3W=iAn;1RKHqMYPE>*JzePwlTZ}!54IBY{rmGS(HOJt>KU3fepW2A4;?XSh1m2y5eC=l=`X`d5*efv?YDBxkw#-^}Z&<)-Rn|aMtQRxtmpza7!jbf?4=Xf-dvQv0MLjljNZslY5bTfg1@c67sdt-$qPe`)sOM+Ggvp!$)YPIe+X-a{k$)V8P&61(fxdciFSX*%r9o%x>49rK-a8Ey#y@l#n!k_vt9HrxP65)d(?9xUW(8M+ktQ;^Ej*E5Ykl*bjDltriI3I$ZL*ivgD`-MwbpReL>qU8H09cz4&nK#;Cs_s{6IAJNnI9Z@^nhY`kO-@$afnP$UTX~Bc5~2xKkv^8`(r<Etkw1uxFw)qhc#a>b?=~y#|ZJ@$+g7cZ><=&#(6*&)zCvU?+kRbS@*wa!G@Sx$eV)^=~q(`q5g?YBR<wkXuqsR;}H-s2zjBWHDs89@tI^v_YZeDxhC?W5c^n;P$FD1sm&-3D-+t5qn5Xj0Zwxcrnu!gQ8>G#gKUg-B_r-WNNoKbC>VQH7Swr~)A0|`Qk?}MEBr#au=gCBI(o2@_*MINRVT;;<<5bkt9_%=8_`^CEf&_r_5KOrfe{zHF_Je7+=su7@X$e`=8X9-##OwN$a`!Ilg-lY&i817FLc`Ijp)xjn+2g*?WW_WmCwR0WGm$U7H!d`-lPD}OayxU@5WynNoj{AYf~XmPRXCXi%nzZp20H8DJ2tRwd&<RYB_0g(*eEz{a?J1B9F+8CMC*9z>{E!Z5pr>%<c^2*!Pg~0Y+ker89GLz}M@_*?v}gMMKa@z!R6x>_6!a;XY{Br&S8hIneZJb*VBw)Dt0BO!dj(4$JExx7-tci8aVYM5zZT!OJOtWqkP^S5nLH_vF0SFnhL9h*C=sZDM2uLXDa-kfC+XB*4G#71?j_fa+T$@*d5HFkxrIA&dj1cRX8<sZRoV;i>7mk4^ECT}-?PUHA;>fP&RbrzXPXDOR5@%S@_Z06`$px6-8}Jq(J1MFFr&^vM|oGOqis6p{qISq0>m>43tm(INL9DXfu`PqW&*oanREu<&V=ok@aX9{B7RM(|d<im&Lvl}1ps>W|^I+;qk?yEKvv0nPS>`fXi;_EL8Qm(nG$-(tROUxN35joq{#Q4@#)DHVtbOz|)7kFouRy1XJvg%dD)D78#5XeiYvZk}@$+ItZAP+`#_;ZbV9R;AP43a1Z(ycw(^Nl_gnpfxIFLOpSroLI3y5(J^bywfsG_79R6*<|=_JgFyX&^Vw_xxCqpIc>{-ZcFb?crI8L91$r`aJ__*@x-&{A%#+j;qh`23O8a|I+-;hhVc<d5otunPbGufQ5@N{<~ZxEtMb^l;H|ND(JB&;W{8(D;v0c7KHJ49oiE4wG_n<GA#J2VQs0)8Z;~54r(JK?)u6wXz=gCA<thvBYEuW{MFN30(Vrb*VaB<F=|)ErVI4z`OINb>A<I_&D~K+O)-q~~c8aW;bCg7gLiyrXE2yeir)qo-+S+*I3Q-Hqfzs(kaVj_?oH5I5-YS7t`9RR=McUSc%bJ$-l7=$=r09p8K8{K&6T4!dA!5PGi%3Y1Y{ibNFGyW<G0bop0C6)wH5?Pew#_We5&}WDkfv{7Qf6p!cPGxXRO>j^c4pR_Z-*S-{|w!3J2z{4Lp!JKSf~;<2{;fDzv027Idp*FM%35V%3Xel_e-ecf;H1&zm+J-(wj00W`j9MEDc0Iz7EflD6`m^*?rMX-_4uJmHbuOn?lP;EOMeg3Td1F%(Beb=b`eAt^Gn10z8vwQbi+E$5QD}mvF~nj0#w>LQ6>;PE$b8-Z=LIr}cy5GF>gRGLxBo3EBK9O|SoBV*9=QW}vnb6HWv;m(5Dw+2k1f3S*dadKlD|4i0r%{%q<!%)ftN48A{0C8Ez?Uzji~jyxSYpG?{qT=Cjb-c`0*wrZJvK=chO1{3dKd&>3<>I6HtBOU3Ba6oi)zP3h0h(7m+;%pRKiifo!Wr$_Rt_Lj_saY#=AuzxM>G_MlZVv9<3T=Cdzz!gmTqUi%6hwhO6BL?G6|*Bt-DKi2CAZ;pgaqU~XIKByL(y0pU}3o^3U4hoI_!+iAWZR@(oOvVZHEUar3k*Q^dWQ4epDf4^cv2$PE)ucB^MO;dy65vDq|-hz4Q&8TE~Xd144?_B$FvXl+LOeqhy7h+cw=>@0`Oa=3dl?El!CkMQYR8g&lMC^3isUEEhTEYUxpR1ykS^(Kzh&tpX(5p|+jOJwjBv7;_J*&NGK%FTQ$$7ve!h0ntGPqyF!0_^=xB4hYu6jML&mLhgG3F}y{$f{wzMElHss_ry#V>4qCLa3%;F-8Dw}PEZ&lEy0D@f`!ySnf+ZV4nKAZ;s})NLw$~dS&CwP;5xk-09mR*eKp^xVf2y^#-VMUwr+M-eo}sKc~a=+>k@?QO*4dtW>fN#9!h|>mmg?{UeCSoZF3)=5r02e)k7LQ(oAng%Vm8rMjgkT&HNre2pmK{GBjO&y@j+$<Xolgc6VJZH|T|01i`SYmy-pxOvx<Z-n(TIMO0{P3GC2Uu)SvALy>+h5x0>#9-Yp~k&_xSP_m~Zjj*}>yqw09rBnWQ&Bb*ph-@jLV>AAMDG+q?dVDc+8kB{F<M}WQ8y}WVAWo}j{~=nc-789=UV2*}M5Ve>{;b=cN<%_`f=J0+-W!?1hqpKEtGiWcZ=1CJEBE;ku9RzZ@k87Il%uyh_M&cB@@0su3|CO{9*kU5Fjc{n9%aj(wTY%vJ)9e{#IGG>(P{Vx*|<ok#KFWRKK#nNfHC>Pfe%VdxGOTQcyi`QZJ9`sc=E~|T(h1_m_!_%?mJ5W*9iI{Lzt0&|3UE5Asa^8G17?E_thvuF3EyZa9M)FMD3`6M$)2QNBm%g&CtKbZ@`B0bgb)8Dy6G|OX0^>)(l!T0gvgKSb~gGN|Ks~BtFK?S*NoOOW6lK#&xY8Fy)$QZr0g6P*TN>PYze3HnvV264}EExvkZ$#i__X<uNz?YM>Fpv9SKZ>4`+u#s+1#h=Vvj-ayA(x|2^#VHMOlV4}bYst-MzHH?{4(wZx$>ZP!nPHUB$Fd^CCQ{&|C5Q5eO)`IWh@xO$?7^%W{`A=|UfS5Quguav$daU0<Iv3a@!UhlR&A<Hlp`@z=BHmb4q6)*G7Hm>40tPssht<k}gHJBv$%(O<!Q1L*go3g$QI+v2Di|S`!q=gK;3P(_<`9BWTGt|(=4s*9vK%xARN=@Z=tas#$3`^Jvh~K=uJb!!Fmu34Py|QrD##&hC=4jJ#_pB+&mEt}pkR!+-zifz`}x>7jLNoKb-tE@UokDvkV{XzO?UOFK<Tax5y#3zLv@mIS$zJ8%S0!91iaQFf}t^|Dj8w`m5en3ozT)hcN6b59!rG#$ohWn{e+-jz8C9|ePyXxW)MBa$(%rE|Ibzb)K>&rTn0LfGsK{fDg$6E?Kq`60AMgufgO&j``{dA;dkB2l7r1LW~)Ofj_KZnT(@`U5Q2y-TGW%i!-459kzCMk@}Mg(wO=$jy*!0QJ5!0Vs83Psrp&H>L=FfvaGuh)L{Z?=BS0IcpxL({Dpyu?*Wx7t15UQYA$gI#iXYy!og^?%`#1D=ST=@-U?|$1{ZTV=+kfTj4u9&u6DfV2GhU7An5>hwLJ`ZSAOI*sp-!wS=5%7DT<@6gd_2%yY70GhyO|Vku4xM6N-Aaq8*M=e*Y1nBj6CO=HQgal71}vrAMr75a$c-MzE9ism^#Jz-u8HY?j{mLe^#3^0W^sv&!$!N6oh&0v7y{fApfpCwvmBvsEVj=?3wa^l2STAcl74STdg~Is~HO)J$_~hP(YCaoABG4t__wlKb+Kz^?XHGJInUVh^b+u-Ai`l+JS_TnvneS%?H*4y!Re2&AaYDF9C{G$+N{1`(jh77M+;rn6EV}gYv&v7H8qw4v{hz8Eu$u<2qJ?m4S?T<K}my)}u};E;6ObcQq3`g2X-|0SsTIGJ^|Rs+eOF(d~boK5-Z(81@5T#y4wcU&OV~HrG!Lw<=bHsVqdWm^u^+<ANDy=~BwNN|{9N*KW30q!u|vcGWDo$Cq`*Tk_UXOpF3_#rE5|x+-YNIniKxI$MW57s<iLa<)u7pRZ6bBG)yF)IL;p9nSM_zS|gA!y5rjx>-$P#)f+Tk;~F0r4uYczwu=>ske)MjkL@97|3xQkkfG~xs{mPA{g}iGQ>ei&C$R{Ws!UoLxNx?b2S#(y(^D~uxvgHQX~1`Cne$dHwm$@rp}#=pE=P_{DJ)b>VjQy-YA+QubVE(tb;PoR+SAMp<IpCoDUbrV>c3?fpOvCv#Mp}FByBBP?m`Hubsg>x@wnqMbug?(__+f{p$Eo&!gD&8MZtakrSs@IF|<I6+Y2mLXJlI%*(bci1^L_LBD}9+bAoQO^n{TYYhu7_`_vnxki1m!Qmb^G%tzDI0Pene~9hbP<ctPpb-gC)FCUC>3acU&v+R*qWLcBwsN^Hw6cvdLcF;6#zSjl+HUiz4)u0p<$%u1k;}ci<AC8D;Y@`ecE%KAtFh-V#s7OTTv9AP$dUBR*Vcd?4N-`8Q-Vh>Ct#;3{SI3$Z?Jd>%d+9UR8(2<0yZ;e{s^qW61X5|hf%MxAIdNrmj*64?}sd(7oJsB?#z%ru&v{~^{-271iO$?UGp2j_5WvwU1dwo7arXDF`@i6n#yGQo&+&vK$~B6n};3sbFFPd*;YTL+3N_pFkJJvWeLYv;*{gkuYWk}bu|=<?XsUB>bqX_6r);OmV*sNgAiaq4i4h?v}k(Y@r!+c^RP{q031!f11Js)Ig8|-n?9A&r*2T$nC}aeQsgsm=$PlJINHmhvP)TPL;so3?97dF?E&F#egXOHguplBIy7Tr%KesRt$jVoXtsWDqK-z#0B;|-CMUUc0giEkT+woZzc!JG$Gwc6GsTySj~3(htZL5#`kiKNmk*xv6F)4FPaXwJQz4fEut5!7EX<}5t-`NJT$P$k%8M}Ng}3%<#q`EA6Uvn2bkRg?R@Pa+6mfnh=_wK<5ht!NI*`X;IlkKf_r94YeZEO9gowI~O3%(PM`=y7++u+-vzV@{F@j{Aa|=P#U@o{AIqYgRLq}y?RhXf5qEHl@Xc>AcO^`=dQQfL_t^5Tqyl0mrERF5y75S2*D)=0bXu3GtCT=B16;d+w9?UpemuV$i0nGVAPUh1!pVw+#unV6LJM~p><6x*Y)NWm(#=HnU>g%ScC^~aKK6BzDCNCc^GpM6O7T9nJS>@S^{WiLGbXD8|Xlz{NTrDdh7s;q6bSv84Oy|tj5d+42E8veT6aFQbDglrnIOVm8D3cJgdh6AOb)=4SqEND@fvTw_*U+I|CIj49ow@j{oxnC8uxqMq&Ww5jaA`}_7WU3o11dSs_H+ozX<Cg8CqJ|SYV#HusuWK~HpLG-gT<N;QT+ec`*FSD7UAnm&{KpBx!gz4>3EP1esvuT+((4o45i6AZ>o*M$Pp^X@C+^kHI0zBZ<{kiRYF#Re@hS1H#ea&TdmPBy?No^BP~yS(1w3mxc)po9ejVTtP51ADe`nmT}%5by1f94Zr8>fZ|I~lD-2B}!kZ@~fSXml<rFWnR@x9#rIyT7OV|D!7W?!dqmrjgUM>Am01Pv0X<QQ-@aDokdTbjHLzIZrjqF+nbmMD7ORvy$nxgm%=$AQ=1vW7)q)VnAv%V)ma7uTRNv?yfa+nj2GqgCunLhFwc?+vcBL@`Way<s`OcZfdiQq$7(xLCTL%V-4ce0zQUWG<7rk7*P?^;JXDPra1m8iQ>d2RFYk!x++NrBEztj@}TsL%O0PPee^lgt#MydICrk9&UuUPul!=5r}TM?g;vqf$*L;^SSbFwnepAEguT?4mY-0*hcesP%;2Fb>qgRq)latd(B!Q6>~U*Db7ssFrV&f2zqCV$ex}L)*K)IUPuVPXr~lR;zB)2Nh)M09(TkBwR)9UvrxAqlQNZv^!1OsJ&j)7W$kH35$?<KFyYw5n@3}9w|rB_i2*PPa3hK&?73!`5`tIMv%W`2>GBPYNCP;4bj@I-}Mvp-5FcxjKhC>7gpuD6HT8^{>@S<W2Z$PU)u_;TH39oc&C(lS$+@#A=GT;UEfHzMJP^KJayCeX5^uzB9Kw&+?7Fo_&%R&LR8@^OPzgOUi+5NN<UgqfH*N6^MKq{ac6Q}KXckMLyANDYwS7VZMY$vGa?1Ftuy`#sGAeE!S0F%o!0;Re0oGR)ftobp4d2M1o1QHk`R<{soEiu?R|?gO-z4W&nBz=ed~?c_K%)Im7ox=>|Fz5l+x%ET5G1RTOWOEpyAiUIi>G(X!y`$Gt`R72>U5Gp24?n;8yvkUu$}>%m;@W17sY4{P1g(g13;J!#!$P-pe_c4<JF#e?DDvNCqR=JCwe_8Z&!LjaW_NikMXZqm6}spufE)IEAwbQD<5*s(Pp+Uy*&R{?YIgzmVLV&`%dA!rgEhzV!S5hPzmFj489qUz4i88o0G&DH|J~yEYy>+l5&3F|iu|-v%WlhU5aR&xHXZXI9xBi3!jg%rh*rU+O%7mi>GI`7`<j^04dJX1z{j5`b1c+DIQ!gKAaJF%(WCG<cc>6_#z^y1Yo8=k613`v%bm&Hjs*!AStcLd4=Epo>#h`Q(xKv!_Ho1wLX6EQc8lt;x0d2J*K6d*3RQUZBx-T?|V;bFeD9k3M*Csll25x|GZciEVWBW<DI{0+K|io#Tbu$<Y%<H$4T??f{+K?lKTbcolGbZM$lAUS2U5!Wp*p&k%Y;MrFsakB}WzJutg>4Ec>O=@_I8m*0px$bE90cyj1Aw$@?q1eD=nUIN6?ot<Rh-njaT*lKgAsmqf=g`5PFjN9-}EhD)MGLnvyr=C#5*^*aDwf4eYXZcS>DNl)tcc}%i=rC8(<!-NrV_V5Vnb@Nmn2l8@Q8@w--^#GXl%j2-@FB=sOE~@(LBR1s&W3Ul{V6@~z(P(UK9vZTQqqLb0|`IG0*wHTxMJEoQzh3b0p#eMN(3w#(q5_Hu&lTp%04RtvKYIxPBI4NdDNYdkh-E7RYh@881YsU)6?QQwSbv?-;hxuXV?ho9FX;gnOdw5{g<t(C<22sCP<SoAfE!UT}u0pP97)Z3pieJ$-<g|xl7hs$#TKYRqCazY~vbF9)hhfWScLDw+MuZZh^}Zu|sDOA#aFqaa=xh<Y8!mCmm(3ZrKAJ4FQ<#_b@a!3LN+pD1m=ORpCc4>#gVTBoA(eZ}eymG?P0^&Hsx@oLY?4aFyQP5->~x02RN&5Cs6Gzx>Pyhsn&o4jDu3LfsfpbcU5R*{~HKhi{83bDF<9!m2ViVM^Ny?gi!wV6h-xRTzhBhGp1KJJ%1o)7y8(%2yL^XF8t%nYEq!ujIx%XZNOp{caG>&ay=+J?{Ezm{WIAt#yPo$i{rG3Y28c(|4VW)R#3sp8zaWqp<}S<Ub%~fkmFgm(V9dTWUl3hhZL)kD)J7(U-$SI-2Ii-nX|CB6tp>3jWcKp@q<$mmCVfZATR4lV!O<Il88Nhu>=}&!^9N4FH!F?9mVCOpAg}ZmVG7PC2p!PChBa)${K*OM54Cm}=0_)PP!URj&h5m2p_Lx2o3H@Y)q)49TRRYS2-n8PmpB(Fcrvq}cq@Zp^E;;LkHtAiyKiC6~arFR-*}i{xxzJPgcYjeZ_(Su;QFanJ_>gh^`6dBzYS5%?DZ6b{pBs$_~IOgn&OL<ZQbW6Qo|W-y?-v4IS&E?qSaw79_$OhruEa05H{<WoB}jNZ<b^AJ)9XW9WJw!og)Y$n!)*x=jgUYdoSEj7KJG%<S|6-L7#rG$z*n$yr4QdDTxf}bpxIz9HrOkAp-f6stI$x>Cz#Vp(j8~~xbig9BMv^*#jjm`syJB?85qmIwGQ@1Zet{d^h*lp@G>n{e=s!8vJjtr*RgT_q!QJ>^BY9ZC)a;o2pS=^CET(QGfE5o0(tl<z^^e(!L(G9xkXRqQ<BpQmI%XF@^ghXI{WpcKs9sp1Q?KdmUJ)Y9A(X4NGgJw1nITt$o!_&`Um@)Bqd&965^<p3n^rDA`r}dO{bPM<|-=UR!J^2<)YO6rN7E>lCB?V+w$tzK(y<ZkwI?`+E$5YA*Dz<b(LbBuA0zuLZ%R)$C5`MSirc3jcMDTk;)Y`G-c%V5SKYy=|ZU2^m8tW;pIw2k-jZes0NTniykxjtmSU>$`D8p}@QbHYDg7X_4U}i9Wix-L@n%^Ckrz@uZU`LY|&Hh`O_!`mU8_S@VybduHYCX4S14#)PcqC`n!L|U4L`LU2NqrCmZ?!oddANkZlm9^zW43onyXo&Kmhs-th1+9`8%cpekc$ynE=Htg-cb7DknvBhEa2It^c<Tfl;u<8R{~fMdveoFD#nc0aiz_U3itG6maco3ALcN4i+@`?R(YHJH(iSBF0j-*k;P=t|7=kagqP_e?`l#0T4GEXbx~2<gZ<{WA1ys-Vtu-hx|~m+1Np;}G`2z)@ns^Zwrz7)cZ7Qt+6zzHs*4J*9e@GgiT@WoFQ&stP4dWK|LioO{p&$Rf!0QWZ|}4Th^MVgOX#^lpuRv>RA6N)C(b7Gq_26)xs=o4wOIY&daf2F?bknF=*ZHbp^ey5<AVsMY1Ok-yoi#4#K7TMK&}#rKy`htY0wb{GGIU*)Xy=Deh5_oDjm{X!=KI}hGMw{P@2Fhf0hP4_6`Uob&n$UnIH-QP>V|}j{TSTbH1o0j-k4|SMqpDLnI!t<$cQW5agDYx;&%Az{+h|XUgqh13NTKGi!Q6vX!{kw%kCU-i}c4Lo-n3jZ(Sxq&_jcakfABo4lD+$1&OIR{3NDX<E0Y0(0y9(;bey-vT;83!2v@HN0WJ08(*qW<s}Cr|WD_#FEdu_RGBBibc(*ta8v7c-0%2Bx!M@dpvU%gps}i^&1VqpG&a9BKKfMwQ(?Lu}p=7S<*@1&_Z=Q`yLC0XW0t}k=al)ZyQSYj0-&g4HmbD9>V4BD(I@7l9VTLIisJV7u7I#TpQ8!j)9=!IZbfXP#jH3p0Guz1|C1+8lv`8#;vX2IQl>seVr|y*}=G)S?Kp?7B03zxxd1ypaaGaW4XigjwYppCO51TrU1+{yu#wyCqn!~3;gt3yoO2}3cTU+PBo|3v9gcRF`v-@UvL197cd_J{8YtHLZ{j3={%dOYb_xz`%l|LhB#MNGQkdybt235B@m3hLNAILhsdb8`9(&GDlKYy2Pyzcy#L+;h!r40cQk3;ARWXY%2BMSyY_qx;Ly{wo_0gGHs-j)yC}8?=O~FYGxqn*dxpW04l^ahf*I4Il@mR!(+A8v`fxil>4mm4x3u*c0|MEkDzy=d-}%}Imf7WHjdtdlo8Nh6Fd|s>^AHkOXhvlx3XQUZSoG|qOIDd5N?rY5zG;f)ELdWn6$V<@MIvvH<`9jD_Aili-ss~PpvRWHj!)}`Juw=yQms_iw|=<Q8s)4?5TpNj^u5+85Og0*bf71-67mudhWl&hyuSu*GrEA!9q~-q$fAZSSsyNzN_#FMoFvYlwoOmBgIcJ8@7Z6ruRzzQ6LJCfa>Gv19dX<}@`n7z;>%_==(~uo5BWZ7n~7@HeC6G9tLw=&-y)Cnv1fM>f_8*(=F`35k&ph-Jjj%!3T6VQ+g7xa?(YrIklJ_wg-0#JBNqsYIW9sjm~Vpd4%b)%)?8VId1`j}(#HdHfg#pB6Gx^P2q+W&NU)R=Y!aeX3eTQDHZ*ihr~s`I;b+suK{i|+6yv1D_>y5IFJh%dkfouZwB-`LANL|BgA5?tp-($oSS}%yZB`_GX!())RcOf?5u*QMl;b1B!SZ3Z6yk=K+=-4Wt~*EZ*7w6)+fFLUfp*B}P?+si1JiR*i|qlvtyMZ95A+uM4I34VguKigW)G=03M=3Ni>B8D*6#3N62R}a%5tzQZ+gxU!?rrUF6oy{`BWT3Rb4pSrMN9bmq-N6|1fd_ki>&U!$?eZdiEAbBf*GvOlp2DrnH7)(6xNCe!tu!AefA;CluJ4hN2jtZ~T?yxxHukOu{Wld>>Pp!NAf4nZ#zFaj_HMisBceex>BiEIRxHf-fUo2$=5@EZ$oT5ygu(8RD-=BkpX-#K9%0?vNPV%-{rx8*H_1lMT=D1jwPP1LVt{#fuTRV0-jtCM=qRB)=)B9DvRq!c>mH0Xj{p)3>p-D~V$lnZ?i&)=1EeDvc~dPSp?oKl!8pZ%2u7Mykv_B;;)Cs`~|*1(``L%g{gtM5t?*N@E+Zb28&PO_W)yanpq}G#wNSZ3rFkOGYco%W?w4PhVL^h`#QI^0)bF^8tO&UdX|MJBjLr7*J%?+stYmD+2;Vjl6YF&}F7q`=L5v7E741mOkua|5ad&7t|qJV?qv%Vn@|UJQUWQc16wFTk77rkD_z$i7XQL42v=EMY~WTtc6Hw`qx-P0i0{7tbi7w4?|6*jz>0><;;$OU)zoWr{`^`oS4GGk98zk`53nj2?gK@G!3OJ4rGkiR48xbP*6t>mBRGE5nMA5>so%R<$3H=R>q?nzB+*B5F;v;?@zw9G&MaEsnP7DaRMPT_1Dd$3SywhN93;2SW==zOSfn-8Rd#yYq`<M#`ZyC61~zYAwGu^>z$M!CgIvX`K77wb+NmnyHy@t$!@_KJp?$q)RR7ptx|Bj+1K*LoJ95H#?e!;y2erQ;7%CRzQM*kT>1&DLm{1AR6uZrOvNdwB=YE@$+R}ZY~+9wz|R1W!HR<l;vGd3c+DsgQG%0(J%Zr{jTQaoG-4^Hu2tc&;7XW&*LvL%-rb#4K-xq+xKu=j_WQ1>S2Bno@1G*6Otl)#Er`jcMb)sR`u@J1&?L&4jX;~u5M@IH5#&cCk0_rxN<=US_1Znh^O+SK^-5<eUm*s{jhY>xWJQOO+wmTW`~!!KDZW?5N#*DF3_9<=Z4e+DWS0+5j2ZC61K5a%)~^#5lRwQq!j6a!(?|HpjwOXT52`1KN2|%0IcxEZ7K-?Ycz<ZU8c|;_oI7Pvgnlg>5>`jc{dGl^+$h2FRo-shupXALd~cNa`Ap#<tW}W*O!8PW>c7cZSI-44M&UcwbIGkks)nTlZSxiC3aq?y*3?{05A|m)d^bsT-IL(M4~B8@`-**%fD~A}@Da(`);~%B$X3R>e|@1)sx@bh0w(STJA{yio(zL?let6Ym7!UP7h7@VCiQb&RPJ&&7L>+y%#XNirNsCl&VVZrXk3VyH^VdE6V<1_S&E{BE`bBErONY#NbLhP!(mhiReFdxfkQm|V!*0$z4ntApl_WaZC2?kVKuGQ>a9R;;!|`B<w|kDx07Fb4j&LW0k}4MtKmp3KquzKLTcEtYK&1>1QubVZ)9?7fG@LG8+t}quclW!JwP2Y^1td!98(`7S24LiA|B47<nX4YrcBH#ol_n&0Y<`eG9=4>3tPpRn~w!w_#D*bM5<0X{I~Gu6UDu%PVMnG6Wt)1B-oqrgwOOJ)E+H6u`ST<g#6H8i4_CH3exBK3}m&$5k0h~4@7)ZYd?_9AWD40!_~PAy=*EJ4s>jnxhNBKHama^{llA5ig?B?Cmj{{ezjsju0FNu^g(9;&LRZdYUB^Pk>Y!hjZV!3%vm>CT3vii&D%6;KuT_?ID<gW{73D~XF)k1dm|EYJ{U;b(Eo2fa<MXH$9#t%Evd;uH9J_N|DY;T|85|a4ct+SNwO5&61-l6Z<N<^I~m^#A4>~QR=VK!qV;}Igtz*5hZEt&bWExpVW1f-RG<*|LNOgE@X85TD9Fc59R+jNjg_>?UGU`FC)gbmzlHUwF~!Oh;n4*{Y1oWzI?ZglH#3DQ%`t>aQkHF-gucSJ1Y7K4zKiKh<V-BimPE-1qY0)w4aUkorTP6(EX1moU8fa3RmIP9n6BxEoPK~vS1(v1938P=8UW|d6G1l2Y6PvNe1O{M{|*Y|n3<lQTlY-$;6kAI0Qb+lgbczhmOm{j&GZ8_3Hg)HwAHqxzsNl9D&&h~n#2kw-z%~uX+P?<sx<RbINb3hT0gR^7#mUNC5-avPYn7HE2|B!Qo-jEc$DXbK0>&&>n;-b6hcM3JP}zABKg{sseR8c!LGF0dlwR}TEW+tI^$8fD1qfziABsC4`pe*r)*WA@}tYlh)(!#=nEe4Y=qJeqj5eZWHedCY1b1GTFb&_YWKggV|~;b!diGb6<vDR-g=3?n^=%yFng25xhcCiVC#;?Q0W?R`ux>LC-x``soaS34}OHx<da5kBxU00$0cY|J*i{BL9V+UagYYEm7N}~=}vP&s<jaJsV8MIfq-|ex1LKwJ_M`^*jo1?u=ika+(7Xy*j&rlU4UH!>`gw4G|Ka;heH=;I5n<OvG@k#79EO<8*n>7WSOPL*{YXDE|zG^RC6e!g>Xpu&<J~vJ81!ZG|fgnaki-N(1`9CO|**&KGU>0g>BnF)U!vuPc~QRW3ND6rSLvB7#Mj<@v2O&YDTSjiNw{aM`7W^U5Hg3n`cm==q#-VT=untPV7LcC*N6_w{-G;_IxXF!hFCBN90mC<a=W$W|mg9zq4pj3%T7$Bu@x9?LrE^2qkXN(n^&7cA=nZ&#=Dtv8)f(oK5LwH>alR(&Z96U)hXrdPmoue5m;-s#_w@o3#mn2nv$(cp~O;(alR^nVlohF1p9U-IYXx&v+QuaEdS=^97c*1ygZV{-qA8GgB6?aRfTZ)^Ra(x1x`ATy=1#h(?xCAbd@TwhKgJfcy|e<WG_fBmYWv&bo+K5B#I^Y#z_(N7wP6jJ!hXqciHV`y>Da@;BsVqFS-?kJ$|SUMh=AXmqwSu^bfpyGG8yP3TVxW#nn>mYaA=^+l?Bv9D6<d4Q}EMlk5DQ&S)Z=UOMQP^P+;j-&88v&X;;1rX)zc$x#T&#aMsW)d!Y@-XRYfKyCPmFkKF$p6NrfMcOjBgM-+Qt=ul@9_$-B{-72D2<r#WmAQH<EJA8!0}YBUZoUDZSZ=9!=AQ2{(ZeT-cmu(nVe!lNHD^Ua^3$@w8t+{E@^n?VLSHtx`ziRvK55!Ukgh~9cCDqxl4nPndEXI!Pvr(Tk=M1Z@2xZlAVcCO~1V4EmQA19E;FuOKu2*kiLku6hZ9Llvq=e5xXeRPxu)WyV^b~VjX2X`9EaMs|=}U`&cDfIYaPt`(tB_X&7mV*gqYpNKme&gBbzjSniK`fq?4qo-+K`gsxJr4wG4)d;6nd2-|t4_IOM;bRN%;8Ks|9JZ#?;rq1qmp`K$pWR<NN5eZ(z`soF;_JUj;peC|D@7F$b?&;rLXkGA|9(~JWbiTX-R@!|rnGieqF*@AS)p!3H04_DL(B{>aZ)~}xkR)4qrD`c(J7+RqSOxx#7sd@R17DoNidd_1sufJrW^DNq9@5B4bspD3nU?B#7tc`AGO#FnVD{tM+@|vw2oSj();6`BzQU<H#;0rO>xMse>uM8s92a#2*k$Lq6shmZT+?P^hO~f4mhaP#>wC))zDHA2CjgY+`xIsiLE*?ksbviC&L_^GqTdtaZgL11U-&J(IYydjSI1xI;pA-++6Xzqud#`YPe|I8qGN?Cum+Fbg$}&|LM40fQM)ozx79O>rYitJ*i@F7Lm;GMLeXkz-1i#uR$Go-Gl=y151?$!bQZhpVX&FQbXxRv;m((>?ExTvj>cZ(i1!#+1wMWyyoEz;h^S3Nef+rSjA<qU#Z?Jn1xEJULM+B(dHLt*K*Ob$pTD<h07y<z5u5g0-*by=z}8o7)D#v2qtg!8d4;zpr*A{zyU1BFwf@q*q)g5sS2N~-Q<(5gf-o86YMMw#n_KYKvr7vq;ZPNkL#}T6-0&PE1E(W8Z-HlhOYhS$zQjw?NH|ZDN*FIJxZ?BxfLOmV^dwK@J)rQm>Jj#M>k@Bq;J~GI`*;Sv*jIEl)+hOH?=81csEMnABRxOo*y1%<_dIZ#vng~)5#^*|Utv4y>!&(m#JxJS996O3q~X-!j~JKiw-dA9o+ec_*nc~D`bm-&=SEv^Ev3Ws&(RuHw_vaB?ZS<txpd7|=o|+Y*gJHbU#sf&Vph(USvN!!!$0@~$&k4q2x-;OVXoRv^+yoC-_~8uYwERok5@|KiUMtP{~V5(5vCbdm-Fos`Q?686#!0`XccIYC5FA>r0A#0@`3fJjVlYOHAVWSmB?OZDViR5174-OeMff>Wh$Z3F)<y3fG6YhOs|D}0!EEsXtG|6O|Kwfjit+xzz(@#N0QW;Kb^ZsnS&ujOck~2LJ`H@G8{+!c+d-Gr!HVz#je363Asi8&ahlEBB6&kh>jyA3oagPSW^jqXb3aV+@J11Yx@I^KjbC{JW4wx^&#@|=+`{Rd@JrYy*aL`VWxAFA9M6wx-M<j;antFhF>fh8&Zve9jFmh(Wg*s^-Y`+|IB6=5+$C{G4MoX<d!__noHeuJjmeDLNzgVmRNWGaOgG|s86SFl-QYgp{cnb+pg+rKf0GfQ<Cof<Hrj(iom~e6+P^7P@&zo;trMa1Nm*_4cX_&Mntet#XE%~O8AXNieEo|fhj}pxB<ykOO@d*@L#MlSNP+0&8Iw2IFQ8lP@h~y<u^9K;&CKGunX?ShgKN4vc<n0LX1-Ov7}yOJtj@A1Ud%;L(ps>f62lpdV^8>WD=jnPGWsRd>38$wewg~4d|Lvtw*psw8CP&;MO+!j)3v{VItY7C=J3I;>eVhCxdqY%s>2FiY92o%~n~3%+YEap0cWfCw5nRB_g&~h9rl$1uK`9<hK#?(#8r1m3`=|O7f)Gua=utMBWFRk&CUR1&IPm)>7H-M>InEgL+B({WxAe5*8a+!vbU<py2oqMEVjLgYv2lNayG~jZ;<-elrH5xM{_|qI*;GeF&0vP0#VY<hdX`Vb6qwk6)daFWP+%6;i^UNg^)4bcagB#UxcD-W0<;g@W7p*%!*NQ`A=7G_)Qx-~^(snL*x$(6O9XSy`fD;QgQMz&g{*FW62L`)>lj30h$llX4FR_YejMRx)dq=)7evjj>WiC6^pq=}5btTyzp+wB<v?Qkf&KZ%}gR<cPnit~U6C8~$7{o`Q&usc$FQ8#HnRGb!}aR~T6DRgpmh8d{aXBLntut9rwC^@^@3L_HJ`C{TxLa|Cp;38sJop1%UDU*o9YZV!ibdzA@GW!4=t=rebgXcZmd9KLHHPD>SPqJmK)BPxU*=n<e&aFe=;g78BiGBv)5{EiVFbUBYBpTR>D)F#Xsq%F<V+|o^PDXZHDqB!bQFyK_^&<f(^IdEI&Q(UvW5V|$fgRle+yB8cGYhxDxsaShZcJAY|P&CF$48DZbL}m@6Mfnzb$lDzNc1*LzGK!LB0rCGaR`h8rXA;J_3cJVZPZG*n9x2aPe>@LS3A1d>X+%=#Sir~}rLg9ly2e^`&nzG~I{3ZX7sS_08w0j6y$PK07kI46-he>uE@A~w3r@dEsl;(bL(GOtUkojGJF~I%yTm;T`g)n1Y<Ue7kd+Z4MOJ^!a36}MhfG3~N|l6~^Yq77SuBC11NRU)nr<=zQe~i5A4KctNBee(!;R^HUUg8)3VlSo#mX`w<*5nTeSD>*ux)9HWzD|R;of^V_}|`YK+rL<ZU%QFH2I4GD6=N8a@H!7+PBF?Z=@t<#*?-mFAAB~f)*GU>ND{tVpmJUm6*yd+>)=f)}xrNwmsEyT%Jt7UVZo;&TbxPzj0s~xYBa{_*ECjkqVfN-a_&NL^@BTS{{B3`6S}M%Mv=&Qo}$8ZRp0z;m{x>d8t7lZ`)=&WBPDl8WPUqzkTB$)Rno9*<{kI8JG>^!fT;leblZay+-%oRmmZOR2%x5pNPkY{>B;p7Y6Q>Q}XH9LEou-2|yTfaK5z=^J>a>{}dy;aE4G+{zxSx27PRml#&mKu+SI|y1f-vnrQ7}9l!+YcFc~|q8-CWn|eO-rFkO1Gu3MXvfWF?6TSZU@%DUg+U;h}*gb|)pc4jRDF~yVrvqBV#k{;?vz@9|P$n5L0kcF!lr>^!7{uZZS@NOE14hp#6Aw}f=*<m;GhNjv<K{1m1fqit9SXR{%adLX6)|T%PL+b-;XoELlg&2>O)7_}NqJt!PJoysrfIs660yV@E@{Ks-g+DY$;kweihZ5+nYjtWuAU^CfpSYI22AGOG}WP^kR+(!4MBOMZqY2Z6+T8|2?O}}ACKl;Di}$)Z<r+oJh7C5<WhQMK^zu_$=mk|Q@00Xh3_&h4q7XW-W8Nbv6(yk@W*X%7?%^h<!9H}B-4%nq5d#~6a9los|7{iMg)_R3T0WK>f&|dxou8x5kB>mR<rbu1FK&ia;`RrB>=X}UUd|*_lO7jxj=epcHx*fc4JFuvn7id@NgAI3g%SplZBrEFUMD$p0DMxe`7-b9SJJ5u1-M=8fBEA{FyXYU}{agw{>LEHHo4~%hHM5!@Vfm_@I!2_MVV#I{Ee+AHi$dC%iHOt{SfM)9LHFrb;DT#E>8*Ho2M~7u_oQhfD>__lvwTW{yg*>vv6@0R_R13U|Ac<L)#)H{RLpS*B$LExw@!D#f_$%VMT2`=WpdR`Pe=e{pN!v3=j5Te@3#k+#};?lQL@YH1%8Ffs44kCYZtD8BI~2*N%7MAPmL7i-k6(;~vchXH?ucw%kY5;FP-II^XO(w?=PNpKkdD2xtX9zlz<P~+qp1Et})#O4rDO)c^=`;H;Yzg}Xgphch3p}}IY43?i0ViH?k@#Nes^6H9Lhf}Boa8IeReV`4#;X{1E$TjuaNV9-lCkKv=!5Ja8i($IdR&KVruVBp8ep;~vGk;#H-YFz%K;hYT9^<c1(jYQt=#9)Yol7uDmkCImMRihDlda&f{pG~+jwaFCfkB`|y8a<ypK6TwhZ=Zot6&Tx)AWfX+i;<)o(uU~rS4Io^dWqFSVbx#K+<nv-qKAJ3zVkO&T-OMT6G8<|FqT}0q$5Wk4KLt6=)$QhWtW-2G02s*O2fvr^Kj)XKmyOhh}B)r!B$+J$yMNMFT0ql~3}GavdoFP|ESGkX*oc=`_j>VA_Eh+aIx7wOHZeJCRS)A;AcD#0N5E4n9(VBHo@V+yVd2#>KSth`)In`e&@TQIpVLuEEkkVwF!uMwXylhT?WRo8@ytzauOOai^Y5uCPtVOK^3&roH7<lU-;tuuajx@-+myM4}YAgyRr&e|E#2VwoH~AG|e^i8+8(2K)wgX#({>)ZN%Cz|I$Bk+Yzm<r)=iq=CaA;TyRa1nql23tFtfO=LXQrA^fVBJ5R!85~e#Tv7s;d!`(Df`*^<jnWcG=0}-AObkb91(_1XNN8-q#vvU^@VBgV`uI-V$);`uZFI=ULKlkyEnN?T7LbxFl}x3dzsM)3n7kyJY9yLVDEJ5_-6;N`xv(2{P9({0A_cuHH7^gb#^*Aj3rCKct0FwHp-ebvkEC;!o}tqsd*0YA5Gm^<cJ59<MM`Z4!Ao@Q_W(MayKHxYUG1uh%8vOBS6whg*5M;IZPwWNY<g#y2e+_W-Gi+fH90)+r!>KyPJ>TEy@w>=(x?ac1#X7W&xvaEJk{Xl+R`Qi|Kfz`CX9OAfGUJC@yG)SB@H;W-OmN8z3X0Nm;l0lDKv_tmt)I7m2YrW96V8;zJxNmxj=q)V1xVe4hD7Gjo-=UwjdL8HAz>}R!o;oo|pOo{)RL8l<G|1q~*I$SfPBe42Iq662j|u%Y6<%oXf5&kwI%W1m9>jK(MMH;jvg1iok9Z*3*CpVh1iYYj`p@v+h)jBVl(}4n7fMbb-=rneLY7bP3hYr<Su0l3?fKv`YbHi%oEy*z*yT&81{hk4}cF;zKYs>Xdi|vep@o38*r&<DDz`IOVuFXY7o8?hYrjs@{u$!vo0H<TUTVoF+b^sZ6vCg0iUu;uUdu#{~x3Y;wR=ItPU@V3ZrXWd$*n?XG1}`@Q+WR-~*etj=?0n^Wc(%mKtu0gQ)SK}oe$h50?8%ndd$POLAY${N+$z|M<errAkLNSOst)~X5eJ*L+e@Q;kE>F`|~!F<cM#<|K}yPco7@S6>jLZ<ThR2u=Uy`@l6eW;8wtQw<5;zMai{(p5(NEwte4yhYHHI_#gpG-^E`;I~0bb6BOR$I0AOkE(L?zhiqgU1U@l=A~}`;7rGc?*UBwIn%uxS1D$czR&_j%fIR3{mu(6MRHil(Qme)%F#9YMXbvNzwO=<`Pp0<y~S9N|mmr&k*7(p;ry`8M5S1JN*i8My+^q>jb`-?<O&Kftl(SrX--SEx*Hro@V&aZH)RTQNJVH8)BISq~R*RPBNnceRl3-O`+UugU13Ey8MHZ7+o;iUfUx^k8)BF$ZJTlT<qB&;MQGx=Bx^5pkgaNPcL0SzsmhPNC>2b$cVjetZ0T#a-qeBmmLc$%FYxmg{ihus%Yb@Fdq|WLJQ>(_p3#08lu(@-3tIE5#qR?W$SPti~6NTB!<4sM7Ouf+2;0N?e$7SQ;3hfQ9&d=f$?9j?6-Yy8F>N(XphR>mS%j&@bF#<uGst-?Z6C_6blP4mjTon{s=4{Lz{zJY=$7q&9D8Lo4OOrQ3?P$x->*k3MBMnxt&)xFM00l1q!%JN0{a0^V;#x6hteP2tK-qY|3^K`nJ|LdRS%7Z9U2Rv_ziQt7-?dj;jOzR0-50ycbOx9*2^rvFvPc7lr5UuEdqhYu)S1WO?G|tSk(@>LjG-xu3T|exRRI$C~OyoU{XL;)J21;I|R6OTPmE&V%AFb$p5*=T{|-al3VSNV2OS5aRbZ`3F<%xl*}8brmEEs3Qkdt>-1#wCv^_1R+(M?PjNsg9$QY=6YNO;Ti`C?S?~FS5K4{X9Dh$3X+jtgtZiTW(g59sSquy-nCEkdp~{WQy@rS@Fwv{<>KceHASQxx7F@Hr2bVe-uWQuS23s|6fsFWRrsj>x1@vd8&~O(#*46R(irBCTbh*rMWvPkTny&P-^jjDona<Kwtj?bqu&1zE~DMmNkSA08~SS7+{V@2PEkxxhY*NGzT>wLN)K&5gIM;hU0#4AbSBB!#XS8DwK@p7_K!sGu>)zmUWK_VB|6)D>&qlR8Cmq@_mH{?d|^bETvpopx1j>cU8mVhDw6Mpw}T7ZQ}FI$7Bp9jF32E+QOj$#{H3;jogA;=%S0)1_boMPl*X5c;As-Ovd*1-u(gX{-0rcKpJ5MpBtT&y&%cs1BngB}R@2)_w>+NBr=)i+uC!Y#*`^jE6JpNl-GtAf^r*EyqWVtg<uyTrUZ>@+GS6CNlb76Ly@k|GaC$2M2oEEjf&uyb|69*~ttje-gN~_5(-}pT!e-}R;;WbCgUIDmN0(Mx5*bW^OMHQONre@Px_1dZIZzFf;gaJqU+P<|L&2&B0nF4_5+v!0E1n}+s1!<?-A}Rw+fcd_BuT?S5`EFB5&`?^2~W0ll{E-SoD-)SF>li7YCz;cDghTL3f<0wxeZ5hWK*1w(8cW;)Z0;`v>0b7DXN-peq{B3WeeS6AGwU$&*N{KhjCB=m9oA@R0-X?I*ibcL=d_eH*Yh8Wuu}mhXte1@_oCmjznzSu6s!@-N&i*oBlas{M?>?iK}INkl?Hs&|sMPS~8{9u`s}j&WTF)ujt35IYo*X#sR46#$h7nYmfZKYeGz^TZ6oY{5(8D3ir2Uxgvw$10g7vkKBVhNmq2dWnS|FO+pB2X+-<f8Z_p;SOTZ!x#!UwwH~@1oYcrN)m5pX%-pB4%83G0)*J3Fs6-0=$ThAH8m-C4Ke|adt&?cwg(n38<H%dh*m_F3!;m311u(O?s0zBS%OfcDEsy;X#DGP;ifrA2z)N+}xQpW$<2I&9N|kG-DNj{fM>;&B;2#U<;`9(^w^AB5l5}M1^!1|bw38z<qR2@h%fuZX-~zz}RG!GtHiw5QSt`9~IN`D)ZhSq*-qw!T9nw@tuIRB#>WBo~nWeWe{cp;uANjv2KElTlUq#gfY?Axx233X@8mmfD*jt97Q<BwsXe3WM`VfMn2p@JM+0bI47{0L&Mm!>hXPEA)paHfgx)Lykpd}}64e32Up00umWoVQfMOJJA<DK+%CQrMTlRiw&fo=yP$xvKW|CP*4t2qh*AG65_0DD<vWY?qur5Wl|BNPEDtn=lYI35MBGUweZ0vdDB7RndDQaOm#Vh6C~Ke-~~mKpxq@>8O)+po7~&qqm1s8#3|BdL-A+&FfeJl$Hd2BCc=@*EKd?HkI}pnP!LZs*7_Z>3yrl4xUP0;3lQAcP%V8BFu2dgWxUdNW}tz|KzORFbdUD%vP+pT4@A6bp>1%nOubWzmJV-1eGWpWOO3Jxcu)g{wcEMih>dVRbUa()4g@(J)!}2<PK;YzcGGI>gkQ#esL=?k@~hj3NlYNGy3{Ujn6VO%LL!Bu*s76FZ=o91N_RM>3=da#>{AF=Gm2LYj%OG%m1!dC&<&KbR9s+0LUC62=Z%nB1VSXbDqh00<O6s&@eP0<jl}UO<XLY9b7^cFQreamh|bblZ}R;-uGw+4jL!1sag+tTY#XFAT98R&@hQLEcGKT_sFdT1wEZWY_)$6G!&{ob1|zkfNIE;L+LzyFda^rj2BEEOcG0K)93`V<bN&Rr&3wc~Z+PrAM4f=emG}&5FemZYvw%)?@=5*U=t+3FH8bg`ReW-$8DHd*#e(w*XDNV#TMht|Ch4H+d2vTX+{b%>{C(wc}3NI7X?gYiUUw5P*^B2`vIxHQZ*`PRgXAL|f?TXg#pS;fW|Qh^UO_^sap^RH9KVphLYKl9zf9uW>Vhogk7Uaj_#im0T-fq2@~smwYqo2yGSc=HWTJVe!($xBgR=d)xZm;=oAl5fwmb_>3C_XI@d0NIXB;VLM7V5jX3)@Z&&lnTOIirIz$qQ8I)Xg7Ut$wcA9-I*f_@`m_?0Lh<h-cjMPt$GxI=SUuY<RFVVY34l#kOiR7uN1FC9VzlO?c_20=r141tl|1pJS8Vh<GD`K>ofE?nHf$fhgzMR;3R37)ZfgktLOmx@4dF=8vXvQddH;}4y5+s}YiLUP2G&DBW7%bSKCD_gTWi_mktsyFuFu7n^^TmZrRx@{4m{@B6^lwvo&m3ggCLffhHpqm(r}WcaR8?p<)qBGbjzV^Bv}zOuLW0jP&d&EqpT`!N6hHOeVu=+Ly2WkE@^M)onpTh`^AGt&Ki>!y)AtyW<=*4L(A1J6Rz+jqJhTC)ufi~KPvK~OirSiCuFhVpXvywNWo!Pa`-Rog!Csx05zC}`qSpcww&U!NPZ!~ZXn(zOjHz4p#j^RidlhfN5TtIBwDvtEY0&Q&nj9semOi?1*HL41ZwNbU3EcjGQ1%F>9pa03`Z6&_HXPXnz-5iZQUj2$(|F}NRH+5bXJSFN`@ci^oQf(pTcvOfS+!6DrsP_B;}*_NE9XdeAlmc^--WZ2!;ovb$Wl~RfyK3_4+n?#`N-v!Il*7an8b?pg>7+5^+Tnukt|vOhmP)^->X|11s?YowCddwbbK2S$i!IzOiL;H+k%}CdqdoP{w*5^LdkU1VEK#;9+VMJ-6zqZ&=z^KuI8oeh#?QoOgb=p$aK*PfO-DY`fTmV(B}1OEjww-hIW~)s4fNLHHYuFxheRCKHTpVVCz+sw%`>hPVW0Zd7jTI$m=YN)Gs&lwn-_hqhl8t=xAhm{man@Ob4A*jfc|IwPW(OAl)y2NMhh^Ock0aGS3~2a9r5H1!&whpunzNd<VCtP)mcQwz4#XNGgz$a=voudx=Ip-iq1Hev`s&j9<EDRWoFY>=z<Sdp78U&53n8Ny6woA7N(l*xHlD&|Kj4wAtgKPHJ&z;DIsB!#E7z{3@gTXvUtefsuD^XF4Hq7DSgI018u<~l8(F5X6muRw%Z?em5SFT4rjEZ<ThQj|<_bQO?-yDS_-E8ZCrDIh4Q|I(X1InkNFl3bz}i#DN4YC56!yoNDscb0DX_2pS;$P1b^1&XqO9lAnRidFgqSALdwGqVyE<6h0YUSX)FskuPtYIT+>#Ajp*fBZOTSVjNk6+@!S1J0G~q9AF<-FIk0rtUvQ7NNEH1t6=g#LLzl%AFNXnm_7)IH76$865!0HYR0sc;`I4RnW~Tr``zFI`uUs0#uwwKk#h;bSVhJ;`}?4ty+VFh#l^b?&VJGOf_hYA3&7^qY4~d+@2CP8k>!v!?Oz4^Ac&}6tQ~!WL}D7t8UOV!VrQaBVMz=2`-y`Z9>5(!?v*KJJ8f451p*Qb^3$6IK)=Sq84iLxVJFSzc5eeSgM+&4$IHO$r~qG7MZeS73sKm0F0mnr5fJVIsjNZ3_QTq6meog#CN|RzC9Jd;!Vni-1`(GFq5de=}4`!>QD?aA@u!DD@svRkRrDqgqK_zuk7X#2zP?8KBA(lb;ncD+w*C}BVi@g%kJl-tTvq0R{b)1#^yW)?HMsb1<dvPOikhUFFb;b1^~$uXGzIQsqFR1>bSn<LfRSN?MEJfGN7CP%~2G6SLvFgbNDVAEig6P_f_c{9W<r=|5;@V;-^iu|4t^P=a1z}x#5om<Hw|}>0#+-ZTZ{_`KQS8zyhwWbrX&}($kDOn1fG<-EVp#6P&DO*O-cnbbXpNSV%RD+Vh0wnBK|<mSI6Z69z@KBc-vk!SMJvg7h6JIvDEhoZmtF*OFQZVRj{a)E(LxzO|`6a~xj}_O&3Wk`om(ycKg;;H$Dp&vIU2P2|V-)L>6kYC_8}2GW4UncRCDIQ;D?Ei}kzP#3DUSl3{i*+e)pl%#l#UNYadPksb$k_+7A(Hor|MPH(uf8Ye+>%~v<2@QlYI|gSc3aSIw=BwO!1ychYy9d7TH)}L!+-UGT;=sQR2vAa|H(<A}78dY}CD^4VaAaL|O00X##1!D%d9or}U4O-+-l%DWN%@$mR@^)fpvKQk9nLb!qA^Kq$ShK%NXRbn8(rBw>#A97frj#(;62^GZ9=l$SuS<ArvCvZ2F0Kp0x42?o98lnkq$Qp3gU_;jT*Lk393o@ELzT=EJM)Y6d$urWzYWS{f}N~Yv`|5s$-{|YG#1J8%I-Fe3$nP<zBihU`C!VD1Wwhi|@q%4c>qsH6@g_Uo*%Y^T=yL_9`oGBd!5O#&bh@0oXCd$v0HDs;12_784!+*eEzB1v%x$Bk=me_a<>}v5A*+O9S#43~~Qm=%@{Vji3UswN0Y(T)sK_f|6H@8Ul^iEPijc))fIv)N;`3kWCN~hHZ^OK>niGly!H-(YZd)wLB+8u5!m?l=*V*C}p+#+(?*MOX(OQ+@qxn9`hsOu9wLUU;SH)bjCbF`D{2@NyQ+WPjB>ILc79&n?_<xKGL8;mJOJK!<S&Gm)P_rd?2|M)5;hI7j3;0JUNAAk%NS<dcPQDb1{VL5{h+UHrp;bR3>79(Ahd?knT+9b5Bf+6v3fEUOV@x4GL`$j&Be)s6Pu4V%g}A_TbFmRzUAqSyAF;3~wG2{b68~3S^D&`Zdrgd<iqMNVXh1pQ`@mh`Vqk{TDreG485;D)w_nEF_#A#syq%16g-ago{4@#u~Mqs0S#9J(Qd<gUhUe`v(Lhw~oSNYALFuBi;fVw?>@w7x&0ba;hPlh`;UChp(8T=TyUtu-comL?03!3E=gVr-86ga}A$xpk2?(+-i&vmHbGGv1Jx6TOTo3lo$=Ui43caNcS^FK1vD~w-$6Q)d<j#YpP5V4mj8I9tK<=6hI9KQsyD=cY<*!{2s-fF$qFOg&p!aW1(;~DGZ8)j4B04)4FsED9ZEFCc%`r<&)he@7|0pUO>&wNW5=9MJhZM5G}R)92K2ndv%nfXpIKPBZ5spFc7T)=&KixlKr?h&Ri*A2}Dx5T&MalqN|{gMbIDmGXK##E|FQo<0SduNgDceXWQsW*HLjm7?x!mH;fnTf)7!rnY7}PXS#|FDJHEbGmz#0Z+F+2vc9#jXVj(jk$kY_b>s%@TIJsB8DdB68t=pvMTEB4_V8jzm9!}E73@rQP0XLmp#=@UYSGbf?-MB$*l|m)@e)gI78d;}^7mkXMI-2Cp9%hC6N6T3`?;)nEjey|{9DEwRG+2eBQ~bhZ+>WWBWam>jyIDf=DE|WhF)+Hu}tg7NLKbC_zk*GmvH?9{eK=M(={87s>ncgpsOiHF$2fYJnD74MOT6!j3}!qlKXBZFOqa*OXSpQn#ucm9x~XVB7oA2K{IsQMKCpTwcmGTu%5<xnkxY|i@q$)w<LR>Q~e6atkg}WL~lBWpmnj5Ub}Abfmit>Sn;G|H`MfwkuhD&z->*7L<jv@9$C&&p`6e4PJcJ5YA(}$;p*>B-Ga#ge&Sj%((I$RNbE0z0q-5xtrYKZAoI2J6Lersy8(h@NC`bEpGPVE!v%LeRIm>rCo4PUmsV>5C_;qOiaMI=0*q-CXD@08P;GgSeXcFn110ayy$(8>0Y<<zC?ujOaz+n4s&r1uzg%P$9wO}i0}!G2us~UC6N(Bp7U0V>na0FwRI!AAq9M_zED(nOc37*D0m02cu*`(;!Ln!Wy9s{uVqHKa6&o`iVE*^7xZO`vkZeX<y#=n@u<-CSa%iUu$IlsZw^40fO%-UGU)nFp7ut0(=@IS!2>N7-^JV3-P*(L+=Nn9$MA$R43kqsh=^?viK*tP`PXu?WwHnw^OU@50AQK81&84Fp!w4PY^ed^~(;1D7v*+LhJ?Z>_w^P*UZ<snwg@E&J&?U^e!pt66t&qz|tav08EQNVhRJrtjQ3nkI{IQ#+^c6A!FpyIjBd=;Ci**kGK<xqs2j|g0Q6Vpx*$kIp96mita&vuhHDJajsk++H@F)ktc7DJ?zbOI0KkFl<mLgmFQ8Ksyn=*H)`{Mgq^(0TE9!i%u3!sA5TQ!Zhv2~cg^r^03z@#SelL7n`a37E6y?<+F^3Dsvu$p0je3qD=l$R-frCclhjr@2_6l`V)T*3(r4jhMV2=GdQ`+~VNi);YHqL?ttim<;FLMeQhXl*WLF)Fwk9g<uZWcZK$HJ5+7!~?86jc8~t&F4ZEM{h`H++YC(8sAz=zn{-WG1JUK-6A}&b(uW%*(0WjhbNKDipgFQ!d^nd2%yrz0p1OW!(fiwT7ZU_$tWRmjaBC%d5~am<zoMz3+2WI#T|jRTwhClC@?a!v0D(F1CrLi^kg&QIpgS!)bQ&e9|Xc<s@K&N+08k470HI@Qi^z?Tgr$qt+^OL-=7)Ubc6~Cx()I^c5^LWTEfPgDaROB)c{af*WnXVIATTgE@OY7eOb*lkNg7;h!N9#jW$Egc?p)ZI90DeDLQ1UQQ36?m1qUNr9r<zAP-l(ciUHA%~E_A^{@vF-F$J`ogx%(L*raqt^rguROX|?UZ3Em7;fwGv#ndoh;I+q<R2irthL#v`o44dgQIjF5b#~Qq1HJWA+iPeVOld>d&|{vrT2I8q2B3z$h8O3*v*K^&NyckVb=b`vz}uzv}2DxtW3{gdA|d`LMI6)WV00f)x_ya5O?{->t)(QgKt~1X1}Q;{ldU2h@-MV+CUUs6>=q1d<J|4Xjx<uX2_NIL{S;Jf`J^lwkU=<hk>Ga)U#b|86#yto?q360q0$U!9_2*%%PXWa^nN!!D?<6t5T*s3*mEit7PT!v!_p@K`GoR1ho`Q^#ORDFOy3oY#Z@7TAfv#pq%>+PeoW@)+IhDA!)00k||D`ns+3^1$r%t{txi3vWY+xc}JJ5ju`yU_5>6ufAA5D04XWiXeY7V9?5J!YI~T839Q^iU#R{83kP%%>o}lg1P=-e4xkaV*iM!tMTS62tr3?E9MQK?7;Jhwg^VcEvmz+_zgZsG<9v?%Cni)$0uxT}?egWZ@*crLHX4B>=WDU4AHH)#6Hy8=gVGvfO^T59u{XhmwZ6L{R38+EpRFZ!KK<T=ss?#uOXNt*CPctyiOqc*)_qg9MUArIWw@wjUg3_;|NQTDSJwdDx?Bku38T1yat*=cQZBqMeku+tVMxtmsgQ1U>r9j_5aE;-6w=gjQHYs~EW}-E_w5wAY9fii)lAYXZgcb<5fdbP?hAtuEzQd&D@tAy6N$mjAJE?JOu5{5zR$P)lcijb*zL=#pc_JXLgP(dV~bN3A|p-P8JrprOxpQO?&X<`X{W)VAOwqwZD;vtd~<Pm+7MoRw;t}?#6XhK&AUh69H+_{<|TtiHC!pc2A^CU2deDrMN65dJ+Q7U3cGOIm_ktPO37QK-ee>BT0tw(y?*C<<Pm%rDy#+2lBVYmJ%j{i{j&Li5ThRYz(nZ4IAdtjJBN74gcf7;35^*!yo9Ezc9G{;K#m_M>JK;adn7@Uo;DOX93AKs62d`|n@9b2`zz10Sg7t7Bt6G+6sp0`5tOG)G=0Vm{DX$hh!K-}HO)*jk`uLum(&{d-6ocKseDPuFSe>1(~=U+L{ia{c)<VUFU8uV6Y1msj-v+o4X6bF0sR86YEx;EOKr+Nz^QWV#|pZAGXX?gak-0Ok$f6j$K0knpd7j?ewf5d(drOKmXWB5`Nrp3SJJtwmVn>Sj1oiqaJ-^ViH~HC6U+W`_Njsj>O{Kl_trHmf1gU$zfm7L!i6|vj%=MvKo;`={~5fL+F*cpAe7uu$n?h9l&E>M@W$L^%mkURPS$_K^3i7u1c0FwF-(ZEtTSADC$tU$Ko7pLqUii6$DVS#;%}dY)saVK^bh2e0F%L}xk{unU1fX1wmvYIw^pB;yQR<*p%;vAHX`}{@68OYauSvo-fSAlpk%TD4y4cunvRV9ofZ`tFXM=}Wm&58#1V)TN4uPENDLnU#=RU7WkbT=FL`5X`&iIXL9o&B`wnM03HlT}3B(YvPWMVcok4=caKWVqV1mM*0l71LRlx7Av6w%`o;lJf%JRvKemS~hWfm}r2b-?mm=G=*tw#5L$rz$CLCGP}0^zmfCE$SbJ5a6Y`KI?G)H!BwVHu20ABeZ?%3N;`ScgY(TQX}00u3Ylw!<J*k#Cl};@wD3Pf?z<+V&RzV_~moiUP|$<&sDGK@MKn@x2sILE(3{M4d7gwwT`uLZ`lh-bB;&#z|-tv%#<J@KYT@@*`D0i<gZ5n%oaRsi7jNTo_dP6`QbxTvct(N8y8CWCa<I&8MT&X@jbZ&X<wb5#}KbsUFn8gXF3}HhC09>Iwq(pV;?fPMi@B$7;BLOrp_>7y09QBiH?b*gaZbA+kqKn8P5rzc`wZszKidfRoyz?d{cV&&!5n`C%zLvIfHrP~G1f&CJZTzF<TOLD@Qo)|y(s6&MRLuBm}|ltUI$Fo8!5p5%CO0tIwi+?74y1$cA9f}S+w-i`(v6~SgjfgEk>Zqa}nzh0GMD1NJ?2(hUvCYn;Xe<R}`a{K{DR8&+?(71vMZV+w9J#4&*DM>;!3!EVUK;-Dyp+`(}CG8g1Ql~;Q0c>G$mZc_S+71EWV?_?NTK}!pf+)7hZA%sPyJ?H&Y)e%x^7vwLp7}$fEc=x0K)Iohy04%%%lA2ke#t|yXK{gRMuwk%$7f@A_i7_Cc}1}x$kV%2y)Xy59YO!F4m6%x2VVL2sTIjZt(a%-x*A^m(8^>`V!QQE>rOEN&0hhUq0_h+i*qy|<VafTC&9FeMEHyFh9fqcO9Du{8Er~>$?*;+KD`Ncgt=Syt}}s_EE-5*p*08zGP{c6;@G+NSIYSR$bLY2&r42@z<*5sFU|fx;lVIHS@%9TQa62wG-uAj<tNupta}tj=YdST^qH#`V=ZSJrK)iM0W*{^4_J1z<{d5Tg{|)>-_68{$O{iU<4Z7bfNVfj*cK#*qcUzVh;CL+AtsqD82gVRrP1-}uMzx>gJw<C_h|XlK;ACtE!KQ}T{PY7F)sJzNENoEluHCsE54XkZUh3<@!-MkW=4G+X1Z;N-)8yLHuf(23~LSDZSv7+ftX%P=XU`e;89h%k))x>M6B1d7ElnT7^RW<89XpynMp0<J|g&o_EaAnJ#0Y3v(Je9qBsj#K3oLHW%Te-E+!t$#wFtTdc$(l!$f`)hCcK%LYBXJ)OsozrME7jP89LUAqFv##Dj-0WOg$@^fRR-&b%)o;edLLzL~7~l#mCd`U^qUvTa^H9{Fq+s5u^fdd6C6m;u?TOr2EqqN0@j3yr@apbJWOe+fP*9KOmxMM@M8+uuI~_VS+o<`iB{NJP~*;o(LP%;(rEAhY)%T@eP7{tWqMfqc;)z3qviY%^lJECd}jY~nLIq82CBkB-vB5w(a1t<3CX2Hto{CpfAk(|a(Lv14rt%P@@@_?R>bH$r^(j5RF;KSNf#W^1h6fwUgei0N_mRcKHE{jE184|Z(|zUIXNe%=lC%uCW26?y#Ui_Q<%7aRz0wo1TwK4SFpdOl766x!tOsPP>>=)@0&DcOioQ^N|$6(>3_f#+%&)*IKv@up?%&Oeeg-_HXzk4LvoyS``$PLtvrGRBe=C)6CmhVWy={`xVMqphsA4s)9zZ12BmEpVlxnFT-;ERbT<^lggR2M*hdd1c|j<~x?s2}6gR!p|(l?n3BfD<Zc~34%J@I?@y=1|yg1#Vk_W)^#|sYI#Jed@#Q+t?+N#cB!JnaEf*FL#kqvjXR}XUXD7t-QOzvj8sKY`U_v&sQ&B;lsfCb(Ov*mOPAm#)DDjZ*f!=+6KoaEB^k2;N0F)II_62rolrZ}=QMzKMy?|Eaj=s;QRZgQ*|7Z-bzDS+yrW5cxCtwJ`b4=aWlZPHSeoJ3gjDE;;odcl&I|VpfKn#y)EX>TRE-ro?z;pP=bGkbp~z`0PwRo*qc=_1AA0r#YE|npni~nC?7-sPs#Wk=2PQ4nKE)nRX}}&3zu4N8Z5yfn%LkbsE;ZwhSQwPMAocmrY{DA%hgXNfM1I%4HArj)DSJe@|3^k|h)ny*dYI_73-!J6Mr%|siOOG*61;OAFaWTX{QGB;S6DT=<sEtRe3<0~W&9eNUIs_S`Za{C#Dw`U?<R*)u*@ptML3%QDT3mdDZ}s0U0828c8xs<T7lyfa=r}r-LL{SU|p!lXGj46iqrB5s+J5l1;c6Sr$O?YaOvb!weYq(li?{lo007=4D&(`>5n4>2cmYd>Uj=_Zg~Hxpb$uAHE(Qna17@Hzf)`jSW)<DD#6kS@_bqgT52lh=Xlqee#^}EBFWRznq5VSb>t4(do$4RF_%WsFVV;Wg5Vm7qE!BS#vDmufdz_VWsl7p;5^WdbB$37mf$@1bSAk%1w<i&GCFVYXc&J%oEfpagdz>($<UdS-ksD|-9u;^FpHu1G3;L5xnN=G3K|s{Wj+7uwf_Z3oIUgmnP|Ol7*w_N+OJ7MJ_P2Wx|xa?2zs#Id6%a~&~rEnQ^xakD|Vunu}A31?G7C5zS>pzNqB-Y;~jCwbM7tKy(SY6<u?PX9$ZC_ikIc8g-XBCqLPU?U+qHUx)Qy)GF)KTx~F8FXbpTNCXlwgFt!+SpnM{+G;@w94kJSCgn+q2B=})eXo%L4z<pbLN@`)AjALdl`YDg<U9Q5!>iRxYg<B1@Nukopqz?5{l{n-?ex(&#y<*>Tmf*U+PmpfnkAiJ?vCfH!{Qb6PTKg}Hf-)I5eB=m4&9MnpijUZ&>am)}r$S|JpRen*klNs?)zz9H*go-h(OZg1_qLH=AIN+|9UQtoPL^BTTd<aPA<7e;tA;cb`YSfUkRYCbxWy2&7`r!)c1x*dJQ?#OT2p)kY;eZy8w)(VdASpIzRzf6GcKmolIK|vxt;(Yu283AmM@laS=h8UTt?_mgdmN*{z?3`5**Ny#%UFf&n(;{L&f$!;MNP=ah_<&@TvSP6?;m86KKi!laDK|8O?Kzk8Ez}gPkPRJ6=slqn}}S82{X%Ncm<x%#U-@P+987qOS0C?@(onDRufzNw<;_c##HZfc&Eha)jJZnn;Ui#tEelHDeOvR9tA4-KP?nnZTo6YFEtDS2vf+U|2*6F&mcnuzvbxtR(F&U=Lp_x6<#`aYD@AFbfafJ>*M}c%XD-^02pS6+~m{3^iviR;0NGBH|1k>_VD?D){HCV6^v)(j`QpsWnEm@L|<ne79M;3K*nO1iae60DFJQa=ln9bTvi_T=<G;#jX^elnW0izahMwq=yH|0G+S0UQ}<~5&AE}@+rz2gbLU<L^GA3iE}Az6&&`GdZA#zBSiYwD0lQ4sX9<&5EceFwMgZRv+W8#U4ZW6wN1K{C^&`N!c0Z?;y_jvsHH()Dob&&1uZLQNXlF3f#H*5F@?Pr%FP|{11X+|L-W8rZvaGdH*fK<#7;AM1@`LFldJ++DyfjX-5k*)!%W!60mtB#?1eUHjB|4(bXN)8EBFcwl9$s<btzw?G^J#8^UmZQWlUtCY@sVu8j;?C=aqj1+)$;3VW%mtOlWzCMweBN=sgI|50`$HyUtl%lAcu+zU4r2un!AkEEv+9#PUbZuTsKjyU#$5kSEZZv_Sxa0ECmE+7i^ghwah_yOY=|C!I)mpb%8Z=6wo|*g}d71d&b~pLJlBhK5sE=@4BWVgp)J@*lj|td43BmQPl)Y*pfFzQp`F51|1Ut09;)XHWGjqCCbVXTT4@M9BqIv-6mEg3ahgg#shF2OMOV#9LY#b%YXgvFGN>Ir`Id5^HBjdRJ)cycsN*rEPsN0Ck+ZXX|TFzTOeCmuTA}u|zhQc5}zf5XnFWFpuKNQYY42>=<BrbcjM#429Y~m)|?5_@Oq`G#X-c$jsDXNxI85V7`2IC<6&u$PUE2cpFMP-WU=}{52O~VqStS4jjPy)m&ECU~?QFLqA-0#l&bLjuw7!<Hqn563NuJC<C4S2yn|19FZ3`YR_*~j$MO%GmRVw7<U%s>xBl`(zra58sNEO_?RK&7Zk?C;#V^EU&cKfT-`XD6V>*@2f)&Y-!77<OrLC0-2vm%Dq%NQqxQR2R1xUrX|SCp5Of&Ta(4FM%1z)6#R0%(9wrk^K?rT4Z0k<qtV)hSnPJaVQI3FGtH(XF7a4N7tulKvC*nea=-V5!j<2P|w`hY(3o-PN5Eey#u?B4L8mv{^?^SwvPzE?kz^seiw-fvGISMtw?Ni|LCB^}7wE;q*ctgv*tG2$PA84ILBNHl7x9I;J^{Ar~=bZR6;^|b08S!75bd<^-SX5qK%bQd~#XNf@LfwexanVc2f01UQW>efy>bJ5XgLJQOim+&6by#8(w|vMH*oSkfPVl1yy<U1WYH_7pL?IP_;Y+Y6%j>Wm&RxY<O@Z<G1u{N=Y2b7{tNj5w0r(i0P#7hFwN@HsCRbbg<x2ej`t%J66lZ%RL#dKW)bJ9rz<GGEn8}c__0o?%m_Jw75VFh3OAP@SPq=lp*~z2)`Z1>r(L!r7o$TofDkkVK5WKK+jK!+8*$P?H-r{ESQ)Kye0|D#th#Y*k_ArS8WRoWfG1IZ&D3L?F#~nNOKWZQ}-sm7%<g1lZZUI~l>^961yJ@ioVnazR;h&erh@LPL@G51JJ|<K2*py(u-@bzbBnL9wO6~)B+_bCSEM?{+$RqKZg}URfW0FN|-Ws#nFuYDZOph9r5`xJeWlysi*&-7Pc(QLsP?0vsvPVWdorr-y<Cv>Ss$^lp7+o0?@>a-Ij&KMA5#T&8ZXS%V*;CX&LM#l)%|GV#+`ST79HF{HIK^F%Se}D)9vAyMsmpMuf{2k_e(uQKYhqlq8Qpz$2GYBa?qYKawLk$}w{kT)T#I<cV6ae;%i=MZh7dLs?VUh%YBOv0<`bCio(IWr8LX6VTHt+t=}tlw-b;6>_K~;*%G&{hHSF0wFl09XQZ9=DC@PW6>>Uyaq*eim^FZOW6Yy#L6%g4Q2P`4PPKYJ$`j4Pvdbd#<AxM0z`Z)$nXx2ID;2;#F5#OGFUu_+c4)2FX52&hz5W=w5=|P5YzG`KVTT~AsSAc}f-w9o7HdER)8v?A^+}Sh2LihA1I}#bzq_TT;GPpBNP>%(dIzssYQV~pJa30;`cTAPO%jBkf7eO9;$HG}#x-!#nyl|*vcLkdXJFtgCR2EzwUq#L1(gfgkj5+T95o_V)(QstAb`hdvnoyTOfUxIwU&0H@vN<NS;Vgj;Z+LcXvsZ?&*<W|Og0{nPK(1$*o#`U_Y%u-!{h`V$67$1VM!%1mqtJ9%hF^j5*&x>urU*1qat)578>kb8v}GW@UwN>^7<Dc}!{&6LEpp|mkL%0x>F9CRDX*_;A2?^!i9JWq6|e<s%NZ;6I$B1HRL$s{9P&%Qm|6%^geR^S=*B0G;eW)uGN7gVD6RWvBwKi$%oKQyK%P)i5drD^NZ?ElrV*C?t?i}>w!umw{L=wCj^T6&wES_sg)lo%lg}hQwPWq0k=Af)X`!d|Gm}h8Lk*cAMpsqV*k&DIdMhUk0Jrm?TY~|E;+@n@ArLg+&@^n}6o&JjgcKXQ<#2RwY20KfH5H}3N;~v6G;8`rg=9u#8(gFdl;H{FZu9SWl%o5peqJs%40CXpu=KB#^jv6HQ3jH&e6(sOM0ZqP<ToKeDhaIfY#Mu%%)(|O(`l=+8cPJcSK{zk$HGDv=Xv-X&OA(%Yj>6-Btdqz1LzB*hvQ~zH)MY2#p~|D3EQjnLd2Sh(X)M}6j|ryl_l(yOUV>Li50vg24x)pSU5;FZTHKBJ{Bo|mh?IKF>gh~@YqTaJ<A9tFsw?wH3epf_aBx&5aFRKd%%15eVC(`V6o&99`3hlK%?O|?hI-Umt@xb9-AR<C7%r?04xCkL2s3}Ta-filcGQuMRual5V>10I}R`e)&{*0@n{h8@`8P{s_B9*BH^)QW#X>CJRgG~uVL9^m5C%#sjfHBvSbI73+_+^1}O$~U*3Cw^^zd}xg(j>HgpSvc_U(P0lfwAXXR5+pkMX|ryws*wEC5!!i^StSYPC}>mkqvdKqMH(km2EK}gy;29?-R3p1e0Z-D151@i#p|6Nh~XO?ekTrFNef~tI%<mc)tEUe)cVF|QFpjOPz?nJYdGJ5~B{2EnXN7ql5BGP$MirL{wBOOjtVIAx7GI<Sjo_Rp|QpFuPh$0q{c?+mak7spRuI$@jB(U!*a?|H-y>*zwR)cWS&0ZJ=ofXgb^$eK(Eb~c?Z-AU3z6FNK-r4A_en0X|TV^&;sde#<b=8<;?Ap63Y<y2koM!RWDOAhhN9B}n67m7iY4h2Pgnm3h(xNxnh9`JPyj<!%XYK8rMwHJ9${${2!S#lMkPMpt-OCZ$g^fg16u|)2k&2ZW332Vja=?K<G)2HOTg1^9LE)agHS+$>ZsuS*RauPDLqZD<%-2+tm7CF{{&I!^k&N>oB@~KoZ0-z1>jR!dWrb2^(jfzT9}A1T3$a($;Z3eNiAx;gI&+@Gdf!)%t>Cc4Zts&<{&o+fz)y4j1Q3VE{h!W(<f;kI#9fyeq`dU2-n~gHpFLj)p#$#Z%ig0_)Uw?9XSL9gAbwI{5q_WqP62uaIDv)*w)sV$ug<Ru%uu~t9eqcveoB;+tDU@3^Mb~F99l=TUpJOx;IZ%#qlr2+P<lKojujBl(9P|>!#N#npiRU==0wMiPZ>;g$)nJ0{nc?HMa{$*;YF5X$7B!C&3Aw0l4qf3qvn!ErmjkzpUe$eSvi{MS+(<bfxax#RRE?7^C$bJPHtm61we?#6#@5MlKCoqL4SK`WaS>zBM6|>z}Qi0?txYPx8N@$UMohThp_r+S2y@G=>TtC(n3GHb4xwKb`qsdhcL9wwISPlOu>Z@R|Gzy&|xBQN^_1<0v*jp6rL8YVOth<wBF4+BC4AkvdjLv$QWLTTA@RjxO5kzQ0WO73z{3jbv|?JqPJls#S=h8;kZddRW{#n#R%A)TzmT$Z$#7~@jk3BPH55;=}D@rnBiOpUfAIo@*h7nX}v9x_(yIlH3j6Zr$igQ3G>@2kBQT46^c1n1Gex^vg527;BqKQU`27VY5&1$avi}|vpk|CctoNa&?Hn1xg;iAb)dOybe^<$s5^~LrOeVbiW$^PvE90~9xOD^68oEQ9dL)s6Ml%16)q}GiA~*wpR4%L3AmYUk-zoZL){MFu9nJbY)?33M<U`>1F0CMa525ks#`(VTM(C8^5U8ui{<!@+iay?4v3$tkjTa?dojt1drF3*^M|ln)hU+3pv+l5+qJP!M0uJsKon+d*a1ZpR@9&iJJr0)-CYw71LsNi`PubCQq;x<zGpIXQR}A06{mXtrG!YsM7a|Zqzl~nD5gLF3?|meMW43UkzKfz?<Z&;W#kGaz}hk!W)S|gQ%0t@8+>CFai0_AA0W0k#Qr?zqMqdH$$&>)aq(R~4n6%*T4HdyN5kn+5WJ4lB&i;K`5fey{8<eK3O67tR6senuo%ljaib?cKZ*>SW<@e-5(;A$*sZ66Vc`2&>qe+dZB)mSd@FoYka8s#;c;llmWac+l=;|dq+6E_G6~EK`yQyO9lN^}v}=J>ClVy|GNV8I*ns>=#URhO&B8QOVTwrh?fZ}7(53WdZfy$uBq1EJ%&GP{<^A8xS>BSc$=8=dMrQ^J#+O88&k4quVeIoOl@yr{QYY#agcV9j9V#W!$N+I2NASQ`GiKeOR{%!Bqv$}L*0zQslf#Srm-Bd7)sz)=R|5k4gd;PBW+Z;0>(}rAPd%rlZNH^=-4#VF_#h@rn=rFw3t%j<vo~=2T7}2zJ?GpT{O%}7j~3{3e+dpoGK0%5?m{IA<2JEXJFkqZT9TjrbP1L9%w|wVAF}Q`LW~(yf7@=}9h9faEY<X-0`6Oy|I>`<M8G()hEOpxDT`(_iA(Ol>@4#z68m68=@6p}R=Tbzb(B?-0V1}rXH^+PGS-JTmqD!tf|fVx2Zznn5?DehXy#a@7_l6_YI4^Gg|vwmZC(@VoRgZE9Z@w%fT1FB(3n*Cj3HhlaH6GYkAc)K@U@dWQDqXskd|2d;NlZIV|=1>!>%SPxMU%QCbq?T0SdDm54)tG#=OM&zGP%p-SCF5Uy(+h*+582One8b@4h1$sLDwes(cb;uzVR-iclj!3xl^w0UBv=n!+{`u7`4Eo}V|y?(KxkPGgEC^hRqpxD%H<G&`5E=@3zjPtE>bbk`|f`YW&zr+%Ts9!7L?ASEnIoThUK=KG7hBB$~7Z$<}jOPz}lQA!uLGDr&%C~3s}AUJrU$})!1DfG5whF&3}3PwEd*-Nd4f8fAUld{m&9xT+J4g?I(h@$(KBG#tx%r=qSbgrOWLU=T}7B=v$P)zZ`U;}pXDld7_`r82&7M*e>H+=oezrsHZ2B>Kc<I&a>8Fe4c+^EC~UlkBJT%5O4b-D3&c)3DeK~l2#D5ZGKkek}^fhOC^*3HLz5R+7<tGi5Av{3~-S+tAf<7e9oA3t=216Rg6Y<*hn#eo7e7(VC7CGbUAhbjI{c48z!T<*R9-O@V9AEqYqk>FaRAT1+zA6LQVZ2`Tg2o@T`?Pgle2t1USb+BMvvt2W#jRu=}!oF@dl2$mXanH=J@T!T9_W#XugA?zOM_iG)TQseop-GQb&NV*U->SHV!IOj^;Y@@u5kUoi?TU})2n`Dkc@rL)7VwpjsNVYcmL6Cq=o<gOA`R<`ii)6zFwcL-Y-!lRB?N=SLpQs!xq1?BEXulWsl~Pa0sua~ahGGox-Mt{`BRY-E`Srp7%m{G@w1yAirK#*O#2}~M5lZHUCLbBdFf)+`?4iSD8J<n86wzxq3BOtWsvVdi3ux1K2v0&;1QFV=o1=$BZ%sZBUK1rqT!ost}(rUH2+{VDt<+EHpc}y*fff7f_GXn`e*y;jc0mba7x^>F433{mmWiX(JM>Iw$3^jYsFkv)g4#<0gw1hU4X1MKaC|}h>Mg3CJGA<eoM6ksK$6+rpzy`dE3|phozM#)8u+5^nLful+6(g!3Br){kHa2&yC*%myln)dq)a~sW}4P30$wu$HYJRf1l<lh>@aFGeY~{rXD8#7EoXBB<&^n+NCb%xD^;qws!sjI3?<|Ajv(^O(EttHyAy4gKtMLr=ykLoPG~Asg)T|w!n1-M$l;9y2o$G;CYoWl(SXh7#zcsm-iUfz@)GMHkT60LybsP#EU3gAxLhanDjEuOQ@T?bVNlO9Iv1=3z5wS5Yt>FpJvW6L*f*eSft&1{wsgh_1XGTlF>*PeR8Rni%l<dqTXwQ&~`kjN4_B1e6$pOomV8H0K;rvXlE#H4mhT_Y<6*)wY%ueq;X3Qml|ff#!qq?EIP^0`C(0RWFv=37Q!S1P8yvV4sPNanG?Dm_Jl&Z*zK){huA8?Ia<K$wsVK#iHujW$@O7u-m1d=k^2Fv9u?Fz_YZZl>Mg%MmtMPu+mFb-Dle>tL(&=k#V(SmC1UB2_;~{$D|O+h>xakNXMl3j#WRiMC#emz3&dx?_RUK8#hRSL<qlL>Q0e5Cp4)2q_LRPkL}afK3q&b|8IY)DVZ5z20h00R&9;2ETNAMIkB-$%E|BFiwTBuSU>b_VKeS;C5+p<@Qx}XAGl7mPZrZe@g%1?~%BGiS>qpP^Z@i1(*R^(hOF)o)ob`ovUTtO)ZqO{Z&Vr!)`aF;)Z(NF&BF4A_H%=ge*6Tn=mpbMdF)<<o8EzbmDot1_b_>UZowwp{P$~kFhyRQbN-b%zA%<yG-hGIAOw8qEZ0Mb)X-f}G0hge#A`#`K9hy7B7f=Ai14SmB5Ov&Ecjw&+pLS11Ib&?JwP(U~rvV1tFi(eN3*`--npp=cJXqZ+#(6*>V;`RYk>+{YRD9WF<~1m?qL?ebTk85F*P5ry_vCFc(#8j1lKc*lh7~2vT40RK9n5dj?d!ExCvyS@l6;)0%BVQrp~N+VK+ii!W)s_0L8-JO2GF>4qPiJ1{AR^UyUtq-oC?O6YG><i@Nt|RF#3R+>+37}!d%`C-rcBw4E+F&*?2i?z)a!Ib!Wx$4ajQv(^MH>8BKKH<(7}55r9N-hq_iE`jz3^{54rI;5&_5#K?){;nhx*$YR~cv?+W<z6SaM4ywVt(d0+wRef|E*-;N8d75u^=evuPyCSA;jvMRjn}LL>9S`MmOgu|Gd2QAo-(mO7uK4f1gAP)f#R@<25Sd<HUkXo}iTOfr<`6$Gjtqq!ynH5yp!6{L4?Y$i&~Zb-kaeZ=%t4%{27|8)QDOusGnpQfgk70&kM_9)8g0tIz0=d5Rh{MvzmV7ot3@7=Hd_y@t*O>c@kOu~5VJxb;2-{V8eOdDQ@MeRSqX=WkD~(e5Pjf#0Ku$T3;uzlA2b;Q{P5j;kMqH1r=iIbWh;pOy=}iwWOfK#H`4@{UhX`N%Aiyc<9=(Z7=Ce@>Y_@z1KDDbE>HF$88sjJ8Z2b-Vb>nY*+=6C-oifoYGDdP{<sHX;>Q88(%0zIj5hUs#LttTwriPuTx_IC3o^*!glUM69_iZ}QJ4i-sA8Rj!aymSh5Unh`k__L{0^ipUsN6W(*dt=JCv%G)cjM;>@+%PR$<*th6<#hSO_SP@xi!T!twv-y~w>*os~~?8LdV1pz{Os{BcF?YOcNOBKDt$O<<m6pf$xUu4!f*sgR-Hn6#GC&uug>Esgl6${di#DB<ZCT<Qb@7_ansC8Zs;l6Xoz7PQ6>8h`45Ose7+qyWdEU`#CTtdRk|7WXvV#xd`15I9Y9x&jkyzTV#R^+ic0niH<w1LS}TNG9mem5>%A^5x>y8VC8v0^vZsCB;<2ij(kP{;9{Oczz`XwHnpjr>@SYS3ZsG`orLjS`rb@Kdupw^!M0CTK;tlwoxFy);?m$sv@BNKr-6V6+35Is(F8gEP?>Wpb;R+xVTEha0*n^hS;mS;+>3m+43iC#09>rmasdy*b#fWv(rt!O1fp5jS!+-cTO)YmV$fFP~Z_vcgG}<x&ngNMpnY8MrOa1t70J7@JQA9AO>b^pM(4w-uNZKLT*%w@%H=gHA$xW954E^e!#(M^JG(b#JuQkP@=*rGYC|%ZdFM!cA@G20y<L?z068S(g*#(tu_b!>cU{P>x_Mu2Ef}3ZDMEZ57tgF>wI70`%t2(Yhk<mXs$zDmA1tx4tPH4da9-F?V8xV?^H}f71>xAqFZI=hj@QzoB(QGQY90aXbPq$;wL}$lJ=2ACCLUq-0u<E3CAokOCR1FNnjGyWBgUT5_cD<t8V#BpfH5U({(N0f@XTQvda?y=}6*#(vD4TDs_5tL?G9~+v5UEp0ofGB`q-T!fkfkXaI$|QIU+l^#$yTu;&ZQgg$pN9#y+R)hkwF#A;YTN8V9%AXOkKSfIo)ZUgpPG}TfyUrI*Peo$geBG5-0W(zwSu)a?Has(WDAfuQfFb~~SG-NqdX{cZKrrDpq(a(01$KPnDM#{owB&?B@&QX4Lf(Xzq(E|6s5I?Gq0_u~;aCcQ7WMO@q7FDEk4k8=RT8}YDvBCrCCm^$LCm~C(YOu~W4P9G@gI=2xPWoTKESh8kTcXc63WRJ}$H}ymEBfdR46kbWi}pmA14SbdvDuBzk6Xp>*mMN`>c{tF$s(;oA2Cjzmc5WO4&FmNdqnqwxRA3u984s)$nR7h{U;xzU^l7ciWbCAfaS5+VH$Hxj|eL*7}QlYE??6?dC@k?P?fp%YcPZY#UY&&-tucQfw3=OpPHPE9I@dlI(-_po;o?1O!TjBmL<HaimN2Xl`Pr-Jn)@%QyrYXBpEqh1d!K5GR3>FKCL@4B5VO}-o<8nl7nx_MaH-^wcM%0^L??C&{{;0P+gzP<i8gBFiE0GFoXG!om?$zf@j!g-KQu)#c6D146K=%-3^i~2u-pka<F)0io!)Df?M9cT{cG`97Rf`YBJNq%C0-1!fY99v5k!fu7nJX(;4!#0g<`_>?*cy_)uTwd{L)BGd_6XC9ZAZ-yAdhPSN@(7pjE`?Q?)TXxTKK2sw*_CF<Y)o~!mRI_mLPqAAITB;EJOU(ZCNi#69krpl=BFFal<R1UdjN5CGJwM9JPfR@DY9%7Xt@NSDDEGDyB0EjVK1mHJGD(r5bCo-J0XeMPTGeh-P{E~Ee?@r0RN64RQe&Zp@3WlAMPw)0a;8QrGt8H#1#)+}RSj|*vJpLabBwRCmhsp}t!ePTNeuY<9??}=Jc^8iz2*d|CidzHV_>XwedE-}cRd>?8{MQhL{rgA;++oC$0z~>@J0+f<jtuhZ@5)4p>c746yXx|F(a2{mq+TYwq#nK}9Dz0rj}?I2?d7ZMs}&Dc_RX<)g0WD2*N_1;_7Ogysbf(HhOi~3{RT)b*(AtF;91_K4HWg(tjt;jWI%=U?9CVs&ZePMa7^gPRWx2G39kKVdG~QMA!AF<LG(9<*$J8)M}i7Tnz4h6-EO+Y23@m5%@Jt^I|)`yp+4G3G721U@h06y%Cz!tMTa{21E@&Z#q;+<dyEyX2EoEW*w5%Lm5rz)qe_JHqmCg4K?_u%u+7o*bx<GN9=9UY?s7{cCf(tgm5#~UPqPtz9YA$e)`K!BBrJKjZJ#6?OKCj#NAhiK9z(a(hc(Kb#NvV=-&RnNOclk_{7J)v%mqmL_q;$bh9*^>6EYtdGMqHT$tJZ;4f-vgTqXe;*)hJmkupO7;9R6UZ6wBTh98g=R1AQ#Y~59e#VLyeSgo%XiX2o{angGPEWwX=Lpc8UtCQyIF2j>|jSxHaP)8sQ^}y5`5A0UIHkLF7>NZcAeCPs9ja2g-s46CaQrMs_nFaeyuqIv~FE>LYdArEMzjS%ZMuF;k$u22iG6jB?jV_)%1pZnoeiFFkM=nf9Ge&y#3VkuK#qFW^7ljnAml^V!oxgBJ?C8P34gde;imbC`0F93VV-CWA3Eqss<15dv<V)86IRJ3q1MGP{q39@2<^M)lMnPHRyPk(yRmbVyi^bon{YTf3xz`d#y$TQzK_d6u&M4W&Bz|JzO@YFz(tk^6<RvBw08J+8086*f#RX+!_D2uf4*B`lq|iTLE(f-G2NY3$_0ta}6{d-|$+)p?_v2AE{kAVHzt_)9V<lu%$6PE3yG_Q<7PyQ6Ob}REr6y=vz0`x1<^a%7BAPMHw*5rTJhy{6^1TOiuERH~M|wNh4ER})(kL|zAFJ?ID){|8R_5+RMwIA_&3)PjC&e-nkj3$M)o1D>6|vh|8;wiZEi#%&|E1+CS$?9L<jVdu>SQV8Dtnt7!~srm=NL>dK}t~OhR6nN&X0C#EFWidJMVT8uDvu<BP10Wj2#pd#NHTd-DAxPp7)s$O}2y(+IZj(l}~LeCj`q7Xm3nfY&txgHM{8jo+mXClAbk=ZbQm0EtW!mLa%{=fdge;!*vS`oHSQ58Lt6F!5)GG_k^==^6|&^e|vFK5j;Fx<k?z890v~QZcmPO48cu_!qbymRyC0!0JQ(BKctpsy=8N-&mFWzzf)89&3>o(d-7IWYZDkb75}9SnUbW_6_V8^1ae6uRpJ8L#Nu(;!c3P=wFpl?i)Eup&bv4UYL*_bKIW{(v3#QbKGLFTE7O!hg?)fpB&D|#LyYRl@$`9tDT{n>+eG&fv%I7PcgkQR^JD#KB%u5ajuaV1)%oO>)*$zTFt_J!d?{viDTyE^BQWVYVXLVSOTg!=A+6<c9fx-25W`<_Ba(G}tJ}VLT<y5bybL^)8WJOR{z(=MWMl~!`o7CVPU<St`EV5iKPJyK#>qR5#io{OFKc`%$wbjk*6utO;_AqZjLQalxTA>-Rm6N`RUYLUQ(de=F)tR$uMr;eAb~r$j$izREM0;aw;+df^yjUA;;~e=VM{)f0Ac0FW%d-n|72)8EvKieQqQ82CUp(Tl}S>Oi{oZcP%hO8;;{KMsjmyU6RWiJ9-+(>&F?iRs-TvNChU|SKX)+b1X=L1D~X&^ow()=eQo$L=W{I{#@I6v^i76wd(GLDKgQiu8oX&jMqZzl8o!)DIWHgQ)Wv0Y8UY4?<s!F=2@1LI7Z@_y`@*HZ=tyJ8b5S##3l5b&BL6?p==_rDtfGrb*%}O{0H;n?J#pyBhg+Jit0iDcN(2}e<<a#H1oTGx*p+3y_lJek$W>xy1Z1!Rx}gvsP0)~t+5lgf;0iCe!jJsuE5tKV-^T0*-af5a7-Nd{9?)Oy(XURUeJx%`QmbHhE(V31dl>2~W^<9HmA$#rTP8vR9t<kM6<&%9E+Fy&(gD!{E00HiK$9H51XEI}R%_+2MXoC9ztm!TJ(=tDzV^zA;_2w_#|;AT|NN`2Os=||^4q_=*uVV_!!-Zc^?zEc%g?J<D0GFgtXPJ}Mo$;OMJykwvWWpw5W$qPeK<_nJhHoNs((D|42|js-nMLEgsoDcK>xq%x}Og%<x(Z1*`l7{;ATf1YVyuo5E6<?OV~QQxxMwtNyij>vi`dlyT$!)JCgktbAEj)+FQU&Ew%JJ5U?J3|BL`UcRVu`o?`E)iA&$KoTMpWY)d5efMcE79lC05U?jki!QqK<JaBMc0QP@!Feo8|hX)TIDQ>m!7hza|LkwBQqV58V6W*c}!e+{*7-D(HYq3HL*oErQ&!&uW(1*-sXk<uy0bVfyb)bX`qq7+$B&Zt}Dlma@Gq?&ekQo{*Ry5%12p60%!GaVYP_WVHOl07}3^#%eWPlqa@g}isXp~<qR{pE~sbj%&N~&49Pp1v7lqQiZ9Rh8ri&4rGLA6p+NNn9Ba#~7ASXQT1iOO=KYL)6uB&*HevU#iI0>s4q!&mJytpvAi!w5wBMZK6#`*r@rc;Y#|)#9eS@1N~w5E`tUvDtKRY~FZeK6G$4A6&}1QR${?T#p%TStZ->v^I}S_qyPIIa@5Bo*j$GUlP<g+ZVsaYw)zQ)@t8=Qyb;oKINHIPWUOK#+k-$D9v=7hSSt<&8wgJ$AI&@LW);_uu?Jos5*;*pX2fft#^~r$gr4xhi6BzcbplV&vs3%H99EkG~2~~|Lxa)_V!E5@lqO5`O@!|@|2qV`~GpET#}6Nj24bQ+KroqztU<9yDjHS<|(tBpGq?}gQxt)ndx-GKqEe&N<?bxtkU68MkR`5Jkh>RIbuYE@OF1<O(BZJ0w3@rBhjE$6lD^ayU1%T<}2oc9SDaW{`t71pKDqfVMl$M*nYhE4%3L-q_gg%R#;%H?3!*X%(+qVVv;kNYo1e1w(K99WS9nvb5@}y?s2)X_h;R7t9nM+V@$D3+)b|bkn1OuvfI+PNV;`UAn!$+j#2blptxklsL13y%Xh$p2=T-XZsPiJ+V{7XLkHXjd0%HKZrs2=e-VVbLQA{~6TBBEMxS~p6uOvt+xNPw%(~femE18TUz-;lfsV#NU?eAPxM%qTJ&<0gt3x6^e;2UmEYoorw`S_oXz)g(Jr;m^DySZnMxYHP4+7oVxZFLv=gZwY<Ph!~xd7JnF8NMc@8b2xh`)>)bqP|(AW$I#mZdTl5atWa?K1RohJhg6nU+gd$tEFrU4s*P%8O`<fL`9bBE<=5FQU}tZ(dOCE!(~G+I!2G%beK6N|s43GdJzqx8NEzkhC_-C;XB^R-5oFV3A!edgd*aA6`g#ij>5gFOp76-tx+;m`oxe#R`Wh+XJN8O8uY1vI_nL_4Uw<v7EVWS|pN_I2;WRkLyZ}=ztnI*6#LZRiZ|o-Sdbgt+m{Y0Zr?vT}#&upzMZ#E<i?}y+*ZC@^wh+Zle0-@J|jpr*5(3D(3Iq(~!?u+Tph@>qi46DU@o%eItV~k5%EZoTo)VEO@XOJ0f^OJn!R2l_zz1QvLD#_doadO1bo21sqhkh>Ct9D6BCME9!rC@>3>xYotsW1qdc=ooI!I>&h=*|K1%5$>p%2zkurUygU(7J0_`H9P_Q~F5PjnP)xVcKeG(wiFlo1DONBjERB~DI?}zZRdWCI<+W7G>+#sPS4TV1r$zNG>`-g1vi=oaTCd-}_#sNyX)%=9&&_N7OCQ(2Axq9Vt7Omu9XtfiT&%G;*2zWdvpEiWYg?zmKADgB1gTF--R2DCG&kOVxm6!^cH6A!R>vBQ$J6n2E8%w|i=lN&XWMBrT})7-oNTEKJ(u?hMrQ7vw_f_O%8}DZSIfv&M@mq(WLd$u-RK(%MJc{otwbT56u}uHT0rDdlySUMP&C5b1UDYSIXKSIP#{M$5ydMW5D&Q0YB>8-VpL7W=07}e9FXDg4BvR**nlvgL-laZ>C{I_NvScTaF3zzB63c4?jxPKBY_(^nG>&9Gv{;Rvwt(0Ix}zCBtjD*LIekfwXOoJm_0_)%jf_2srtyptdiv<iP!DTG!A4Lk#dr2&UUVox!pe@pHax?PtQYgCV^LKnx=Iu1Kk_eGzx+#fwWFbmK~HGHUxpZEnH!K<`&3Lta=g2c{+*i)jXmHq%z6B6XU4)UNgBi8e?~dff1#(N*RiB5^kR4%%@LZh{<|E_}E%V?LW4hbMW5F!a92A?P`^8?Q<F5D8NF{i>RyLHK{PngC)p1y&b&z-p3^9L!HQbxb89iPbl<$0^%t5x&JW~q9P#<!$9-Sr*lrMhSX1}tMS^8pZ^b;5zEs>W1p@+iCi5m_bjefPfm-yHUmuOp1@8$f!B4S0fmN8hA|Y%SL?CU&?VHjmR7QMIacRey9?-pL~7OPPcbj6SeA41*-9}W*rkjqWlW=JU!6Y;o(ila*@`6%C=#PE02~^R2*lBFEEJ3e^Ei<YjcDLs;PI>OJZ1Z_D%z}j={GR0KbcqgrSB?TdeUTXlnYt&o>;ZW@N|di!uME4ooqd*GeKi+I9XAmVZ*~sP%c(ge~YebS3FYszzs^-cz!jqp~(%)>MEzeNDF-XJ_iEl;H@X}HSZ;uV(7ZNQ~Et7dn!i6nVZE6E6Ps_qDW9ZzR%tq6^}zQ_zcdRL*lx19XX23$ewH?>!3~nWb^>vqfJJOk~KK^ccoD%yu$hjDSOWu{BSh$W_D}Wg+siDQE^>p2})yx?t7N|soWdsf2mEX8rI1<X{o`sT3V)UpyV<qz_=HeOoAptwwl#n&tbP>Ri>k<Xd}WaYzfY&rJo+Zt9b}1^!(~j0!s9dc*X^=gSm+Bn@S|ZW@}yQK221sLDk{Q<fy-Zfr*!RqtgYXqUXaAmD|()wWm?{xjt5Z1AYlEVE#CSvdA#Xb1iRVCX=dootuPM;!kUGM!YK-MfN*XUiP3*5QiJc0c)}o36E)0spzL0>dT_C@u#ba+Rsqj4&iOt@VI_jV0j@FubbUvSS8T%k^C+*iI4&ipklBcMoBEcmS47ESzGX;%Ck}(iO$>!4FDR&tE8usD5{VMgqi>W_pJo|NHkWaxTlB1e#<e*Fjp?n1|y2~v$5w(%%J!ZVVyli1%|0K17ny$1+x5(ajlP4=;Oc({1#?Dq<Kvggg_&HEB6SCn;^aG2hq*x@BZ-E`Qo-%x(m`fmSwKdBlEGlGu)GcwA#&v%ce_Qa~QFo5C`>id>&JmV0su1yE+ks85E7;#|UOolnV-oin5@vK{JX!FObtGY&)J*uG)(xaSj2g)szPOV0X>rpxR|5pARL|_Gu`$DO;>Bc-(SB_9Q8cLprlIPz&!8589T_V#lm+1&s(NN=XGNNR7H8+Aue3cw>r{!si*UNs_jD#4b({^2j04be%N(r6^3}=JR%Ks#xk6#!dC5_u?yodEQy?8`J<dL0n3qT25hYS5+0)VKr1k!QSb}^KU&*crRWE><BO|`n!|^7}s)+BMww)$aF%tl;w^j7%faL&?{m$o74YCWq3#<FfsN-k1e)HR}hiimT5`+xZfKtp+R(C@58@^0DXQ%@45~kTC`ztf*(k}5O>r&*Z}u56U0;nF~ogaCr~`ulTsY-KpgKV<@2N<(Ne_8wt)@dBci<&XJimchYp`~@Sr9gSnjdK!2=k1P<-2QQ{AS-98~-#SP4DGBM{x;0Hmpu{;uhy*%>37PASa%nH?-)hfNMPQ6c0UOj1%Z4&ZU_ehDG=X<xyra<+R<8u#r6B%8ldt59}qmJ`sdKFIM70!lK(f-N2)igZ34pelTueA>*wP5Mt=qOCvqfl;ozZtDm$5mo`NVK+1NY4;Y7&_xMien(gOc6q89!6{xU!*O5uvmAp=S&OJ=mk7Mm?|G7Xj$%jacdf(v?H6$}&PUzEnrC3?jeCrQ8ZCQ*xiuQ;HYygU+8?`;1+$lQ|65mZ$wyRrI?fZk;U=@lNohMPNb9gnzv81#O34%ID>_!i_~8{#I(?1Hl<~5`^ss{Of2Wrm!?|rFQU!apfqVJPI_!X)ctK$S+KV(&h4ruJ+GKAVhtH5iU5p*TsnB=#sqsAD%SiG@AV1|_6i|j9*q!&D`GBg*HN(>JcZ6}x^$I#5%%^;12_~cS`2oC%rEj7$6%a_P2`m~6-P)E$i;6qba`)V+;gBum_Z@{fI+<2~y-Jg!<JNLqRhD;;AxQKk*O+}c$zBFD#`U7rS>@!ZVg4=`h{Q2PT*^tMA-EMS5cn_VZjOieURx!a%%a+i!!4v1y&+Dlzh51T!Tp=6pXby#1YttyzIQQ1aEhu;jq##;zyNLqkm_w~xk9XWSn=Qf*2J%GqjgU_VXda12aCsxF4irg>LSOaUeZ>qC|C}?+Dt5!hR!nk;AH4rC*}<};^rWd2IElx?KXr&Bi=wjtljj?qv~V2yL7fz%mCPd|0K=q8+OUKd|y7~!!|-Le851NQ+!CW3Jqy{md0MFR*`X(>e--<DK7xHw-{>%UIhmiU$VJvR7dJZF<uRI@ST%Pt;Dn9^UbxLAKomWL6_T)Me!|@8~D9iF;IaeEt(^z-_!-c2~{H!kVp@A*C41*cjBv3>0?q}f>?gdOWRj`Ivj)>kihO33ezYCix>(EGc0QA2qAg`<K=az;|B*p;MS-{`_*ZK@@gq7f;zwon??y>57sjvIe}^MUtTU&)y&QvHhT~Y@+qBs=s*xr#24aL9Xc4jU<a?O44|U-539<VCSq6L*0{p&jykXJg{D``i6d_M{gy@(uIXWZ$yGZl=rFX_1t@8>Q^rsFNa5`UEzuCdhvbCWUaWQLtSH^^*w|_@W&u-$XeORtwx&j_!tqHqG{_M`S+v9lWz|rBlGN1=)qGQ3v;eS*k-sfKCDyzopBi`)K$Xnl#C<&!1(wOW2w3)>K*kY17g)@X$4|?^ssk_o^XOqE?B*m8x_;nK5(tr!XR|!nO)=iA9@v%y1*$nZ@D#n$^hY~uTy+_;37)I<^f{BUw|oyYxk<j=bGCC|<L-_R?nxIDfH%=39kBt$3Snq5##h5-a*5hSn@LF)pdNSU5t_G_HEFRQkYLLLnIM6WQ;ztI0sd;B#gHzzZs2KZbI%%9qB%J)81=XseyjJI9ZUI!F;W*2uo@*Lz%~CvB|fOqf+uDj<>*CfNOX(lXh80{^LGJtmrV{@N>b1`8)bx*ADSA$iFY(B!XU6^9!4l~8yiYpfi%~W((tx1Mm1vwdGIMqxNlzooeD6glxil{13*;Via?^AjPBO^Kd+fav1*#&0N^+0nEmh#4qn0D9m_>K*VVR$?fpdv{$cG6J$XBD&ZGd#-nqXma%nU+@$$qu_92206e#zGUEVz(6{F>U1e^Bq&LUonfV3`hh`igS>7an~zv(^=W`*@MS{|`N3gVfSPpCD?%!4Eo{i9qxes<N{`;){X2h>mQSdjPcMPL#k#cjSXl#+5}hOlCA-Tlavu>pP<Jv8`<*ID@SOaUELgp@M`y0Q5I3Rwzyp&|;tfB)GqhzF<8q7Z+?e9${lp;v%Q)bKYS^!acSq=yeeS0xhO2cx%;xxdD|1ax`2RQ}y)+=Locvl-`4bc5UbDWFf77Sv6ihC6M*9#zbbIux`%vQ_V%)l)svu!Jb^6Kq}K=A{p}ksxiRNG_9`VvOcP=Z=%=GR{^hbsYxzx;X~_v4y8x(5za_7<SqL_-68hHTWYA6YCpa6Z$8Bp{}8e@@M(2*72wazE>O&WXn>>^jqVjma#2T=ani)djHeubw3Dw?_vArv&lq-EP>lqa!Z#Y8(>RUF@oy0tM-FUZx0=X&-n#HZ5P%_b3Q0=ypX7yWs`Eb@Z_KtLS?;{bt2~6YD(6F8D~rsn~LhiqD}dZHX*@tmWSABvMUrfTA*h+nDb)c>3H$^Amie#cyz?|_-B4=s+;^^zK8V0LXmI2)*k6lxRZJJWDYc03hMSH@OP=%Qofy>8O^p<929^i31_4GhTcn@C2>MdeRX&;VDQ-JOLn06SBZ7I5VtTiycAcwXg^i|_}Jl^lbGz(kXa_EKjNhB5!8=S?kS$U>E#q@AvxjXGVm0+^3e7qb;_MX^A-u$D3x*i6|#%zHf6y9ki|kCY3>6z*^=i$Fdk>$QM-SVOA4#fW+*@FV9WPvvaA@r-IFeL+!yLt{kC^Ua!Z0fFExGAaVv)Ymrbq06u2SvT?iDreJWvTQhI%+ZmR2@ChIeY<_EL?;SC<cpoEUQ=G)T9&!~tV&ap70SXlX(IUstrxlrPB^it%wi6tzH)|`W&CxTSr)OO`t$kbPHa8ZhqW;c^<yXw!}@TLfV8gTt94%_IikHhr7+`g+Hpt)NA6~86$50}jGCzWb?yf7C$qr`|EU>A&k1@rRL7cZEb@(Zz707Ie`TSf~fXomR^t?___67o!W=ck=Q3BJA12FdWk6l+j|@5e>h2yEjdnEp+?Z#PGgTNoiAG$jSCuehis>=s2E4w%%&*#*_aa1!<PdHNl+CyjpA$tEKE@in}C^3W9c%*r0$Lz>?qk*Xz_4T4Si7f5yA#?;9@7y-<70&ON45PPcMqH~REdP;;{D>GUZ$T7RMNeZjs2t6jjAH#-mFrn976mr{$&_E2>$eZ5NQaS+%spgzhenlDC82eIdJuYER2{{8cC4vUk1D`?x&2W-b?+sus>(DJ4&Wqt24RsE%anAnli(hSp4lXZ9Cuk>(41RU3dASY_LnQ(cPc}}?iiK0Vp^VL&M-Q12tl`?{LgMk^`s-gv*<tpdL@veUwt0Ui^LJU3+d?JN+!pk4jI~G*F>QetE=}yH)_%0|NEK))=nRq?K}fRzlK);eIAj&ycy6%JSU+2IY-Ok@_>U{0V)5W|yM8NB&VKF%<%ThXJYI)BIN+V_mo`BVZ}K()e7euhePzX>dK$##+{J}Kf{|cbWT#)`1(DWSJcSwq|I;x4&<fqt8*{+Hc_KuMXyW?y-7RV+$p!XEXcN&+-y9pg=O<U`S2hI$TuT4RgxHWiLgs!rQ5S$_0Q~i)0`BP|V5clg00J2P_B8(@jcHIz>#M^pG)XPH*OD(S@#YgtR9EYTX)aVkEC23rfBCFMhkZ*D&z3-hXLHv2msBTpf;sGweL@22!a%ML4Qk@v75fxP(RKWjAr%JvXoD1`1mAAo#BS|O`m0ZGx-aW~69ztJ(0o_gbU{<yR@~<hB;(B@1%euJH$d+l_ID@sJIl6|MrQ>{Eo5mhS>PKx`P{~e+{Os^dwYP-x$4lhP<^B?F+c5t{qY2>KTuBX&F@1>tXxVY$hiuBj!%xde7?0qR3}&_>NH-Trv1$-tuqrEGNdZK*}lBuzS~_)w8-;8t#62Fn+F(8#pJA1Rw-~mX+Ce%F(JhH2=Yp)rUS4H6uG=Lq&tp?vs*qf^M@O!jRB2VUYlUAAH{5TgmeA$H%;H2K`@rH6gc~)gjt@gHv}JI54N~CViVmx`TP^n<>|EF!dU3}&mQ3>%|te!12{gsPVm+hvb;yrl))Zfjg)DEIvsMED1$B59yC>!dZ%Wa$$tC3${KnF%V_+nYbMEJmtPMfTeECAG>Wa?M5xh;q=CUormoK0I%;S>F~+|DWOJ&)sm_PyWc<31w(35jZ(tf#pUTXr%P$y4oa4FLe9m~$Pv_rJ_@R#&97#Vcc3Kk%Q_!L{e<CN$KvRtvqVCpzldWvwiKz!erKfSzu?w4E)Ad{+reyTJ6KyA=E~sROQ*fKC>?3$clBCtTOQ}r`LhY&ei;r2!L(P1kkB(QW`P@bdj3=vyiP76Et<}Le)~i8c4$f+r+*^at5p#E+;L@k3B~{FImrk>Kgh=%BnG)c=D23&3Q&}G><6l*5cGg=6Ah>w_cb9x<F?*BjTFno#EZpUFOLBwlZhAWyHV^#p!}a16e(j?$^{Vdu;{fT-=pM=imFx*w{r2@o5-h`2O75}lqiOkQ5musp855<Lp!SY%lK|3WkcS{$iQ^sKlPfg<ZM~8<#}#M`smw{NUAF?4VLOFuJ^I$azncSb+w;m^Cxf8559$YWv2$|^EaeEt5fe)b#fII2(l^+B_!n~fq~Oa1rNO(1UN`U&cI22zwt>P!$S$FULWw%$a7k+}MFIl-A`$TgI-E(|62zOUV|V2nbdA^7S+Dc58{f=XG}&d%NL(|^g(|A;Ma%rFzn%AXDJDm`ryXiuKY%3Zs$7Aw3WJPAOo^ClO+POk;S8qgkVR_QkL`hG*Jxm^F?>4%OPE2m=mr#g<uG(q1wPHQ5tAnk?M!xRZ1obK)^KulvgVPzOc|M%#GfMKHDZMIW=u+kST2x~$0?QolHiXFoF@ad3BWt)FA=<jcXF@lya{q$#BGX1E#mzkPktc!AXe?5zi4r<Hxxd=`lmlqu0H6ZD7=M1)R=rShIZU6KJGy|pb*7>Sz0dX?kjxj7@2GY{t<HMU%>saAKa<E%FTagQhI23G?z{VMi=Vw>o^lCx8n_rtQ!#uc-#%#d%CCAJWwC#<8!d;P^dgyNZsK%PL$R|YRr4>n-6oiSrkH~wU3D=Dd9Cu)G6g&;xz<&50~4wf4}9HIuI+WC*tt`?jS(Ran}%Cvpco(m^6TOcVj!VkrqPoYoL!QZBG>lPcf428gTNGVcYHoY3tYqZEp;38<)C8Q0(LV#vC>71be6?W1N<abB8l8w@vEn>;U;CR1g95?W(<Op6-TpTWjdPl_-#Q(4E?$C!x&ZS+qzIC@uUQE2_(N=}%e=<N^hrja~3W!!Dr@#p-3O0rQqk=o~+`1(4u#4@AS)?NzsuULt(GjHCgQ5x6NXkW@b8{6W_K@j8o|d|eg2gF4;&d_}%OEda_k0{G5@>;v;2_IBIu-4~5@d>gdV&-X;(Gij7z22eDaH-a82BDJkJqVY<&`&Q9B8j^lZ1hVQv`o42OgeWAcB~Uzf;85o)Ndx2Bu25=VKr*>g@WSzqVNn`g=$)MMW?ntUVisy;!&a=0qQXdCdaHh1t&}jLPxMMeI0Uximo@{PhT5g^1Id9u-)Y*=O&$SL<U2~W`Au790Pd}OcZ4qDw-|3g{UW2yIlhRUjV|CIx9e~#UR>>{1iMO)a9E>KlbNO5>WE>;JIdaJBl>V{Xt~hV33=q=lL$BbO!=u$B=-W|BM{eL@UpOv1c?&EMW*(vM+mLy5!5M0UUH+5+5Eo<6Y;2ZBGIN)#rra95lQl}!(Nb*w(xM3@Woj+E&*yfB?f_gcp7dhP?DIBwm5$I36j9>9=IG~na(6^M{Z-Pm-P^a8M5^~FaYFI?xv2pOXi_fnUqF6<P#*tm!1`|Koa5`euLxjCl>(lZB;R_#YXOt294Nvz4;g3qaQhw(u2g1id0px!(;N?z!TWf_QTq%hu<||3hsLs-_GbP_x(4m)6<3(noo~9YuX`G|4bvsh)>Tb%PVNy@NE{!R>7F#g9YDpgcxMWS#o}&D{`{0?rw;s=b6}CKo}2lbQFgaME$0D%)LaP==4fW-XH*&Uf%{MTik~9{y42iwt%!pO%zIgN4?{vMoRN#tsq>>cT7%DGz_pCW|UMdoB*}Fs-s^?)6%6;9A%~8_6DY38a<QgB05bn4PKFCjawdx6ww2}jl<wcpQ>#aT729t<J(trSoRC?C_oSQ|K*7UC?HLVL#5PXG8;PchiJYU4d~x`@a?THwF;@CE(-FH376KXa!w#;CCoZP>$mlWckr}3Dt`bBjSZ}8c!qGhdX4qR^ycxz(Suqib^$8$>}g;yOLi11jH!ae;2)z*O&Z~37a>{Y2LN9wMC3T_8;T0z$$T8uBB~QE94rGHV2sZ}?G1h32O0D22M@i&wdnw5rEf0_yq(CKc3B>ej33?WP!9C~Ni~8RgIcmbqgegH5XH_t4;8T_!J=cHIM22?0bRG_Y<<a*Gg**_(p|?*x-R61J4;{o1JB!#8!e5e{d47Ns-~QB4F&+SwO2K~6k|+GBu*<CCgUngs;m3h<GaWeXB1;XmKEbQ-@vPv|5CadU=)q3%BIwU_*CvENweqc-BP?qy66AAco_NK=?_^N$@vrM+1l^2Bk(opQwhVBJ=k&sj=%IcKFK?3#7Fc6bm@MiX1e0PN)pQHAn&sjArc|+o1ns%5e7#cC0mgg;I;26TJOSZM72C%kNT5YFt+){7Hy<%NVI4P0EJpGo;izI#&bvd*wp6gURkdmnC%pJ*AL)fM}2F<kiQ~R4}mP39iS-HQ5l>}YPz3Csantm6m;eArW&B-g~8Ix29~s=#{rkkS?nt1WG80C5<PTTFh~h7OlXw0mIzz2TB{G?jSD}(0#)Gcwe-JgQCJg#M&)#Q$0t)spPCv@Tu*Tm6{>>37oW0N%LGx15zx(GS+nAM*cNSXJ55pI(f1sCgYfqZe7774uBaa3k3>K1dSiavz!@=h6kcKfOScm07Bov{Q?<}|MGMBz@(w_5AAdKYx!pd|+qXfKTF==^p76^aivg>WiWXSH0H?P@{Sdg<K$LD+x*FCQY)w*e5OlmC_~+wL>~lOIE|cZ2Q^{jrl7Il@T~xAD%*nV0Yd80$AdZ8{Mr2G5QI!6thz(nM_!L)K)*{pHRa(AecVuajEo?W@hvRdp9CoyLZPpycpGI6lZd2X$_G(KU`pLGVq7LSyUh{3=1%c`tj48q#_=*!Yo2eL3us0m%h#AO@u!Ys(<{iG);I691pP%lB!aPM6@ERHL#}MF#rbO(}QwTSjJ07r+@Yt!PI_2Q+grFpY%8&>JleRh<jS5RWwV5*OUH5lJ?}4dO$Wq0a5Gv;Z!CnKNPlI5xFWNNQKyRI(=i>GQrVTJizo}r^!W8I7^(5d}A=hYL8kO8Ob;2p9;^ru%NAbzKEIT$!IEG{gZ2zk=@Hb@m(|{lfWmPoTDW(B~R&pV(9nPQbTn^IOI#uCxoUK6}>4*SL28l6(9G!K?qwP4{GdqWj!0H0&gY0HH{*}sb!qu{c{16}(hjyG6$X(_`i7iLm&D{c`T~rhD1&UgwR$52bO&T3u@5biIAE)#(sX3gb*4jeFysYK6TM*abm&9@K60P}7aJKkZ9OsYmic84W3KJslCZIUw&IJNZL@^`%DQa9=QRAuo&d412+t0}y_-gsdAkfz&elEn*YzD9`V3NAK&A!{uzAtxxu6>T<JdwHF_ri4Q8)v{a{+35mHwJ*?A?8y7KMvpvoGoVfeJL_7r(;Jk?~y0BiytMAJhmEjv%?c~qojc>%|t}U2~xgb=O%VD>pa^W_&!RZtFlu*FklE6WdOB>I1;A^F-5QfdD5+kf@e;81EG9l+qZ6e%XUju_Qc8l=p@Ws0kQpsIBA2BaW8<wd>a{dolX5vs3%i3*5SZw)0#<28TE>^8ZYFpmNj<@UB8A%aRatw$d8!0q_;IAFvgBZwn=3$m?l<WozpOzeZuZqG#x0A8rC4ngTpGr>7FJ!f7u*^Hd@%g&aI^%s<3V{kvgkulicE1&v?+>U;?ied?==FWuC)X=<#d>%@R{9I$e6<uT{QrTMUCAJc7~&?_Hp+<@_4${_*M*O9sk%A>^pb!~_-@u_TuRHVKhy2A*f(^=f%qPSb%&H{1Tn+qCLyp(&)x$Se5=$dpJO-Gni_Cy?OEc~-kN)|_#~C~--^2kJ4&`NcDe9A|z6CJ1e6ogo}{tum-q(t|72a*)@ul{h705c$Z#8%9*1Wrj4h+nFoI-_2nUG>JSyM0UHQ-oZ-vXbi_4(ax$pINl}Q5Ujr@r2hn%RYaQp8cBUxgRfvM7(d?iJobS&rbOPmI|R73X7*|0wFNy?#v+UvF31`!|34_wn;y>IO@#mtQRFso9w=Tp1jgjx&VN9?g7Wxwq4xZm0x1xEXdW`J;jY}y<S&gR^472nv5PCix)YuDdV+ht6kz$$*Cw^J08VfS`|>{x+Q)d4MFwFo&r>UTPF9G$JRZd=+4Y5GBK|T;EcB6F5HhHW`wKp0P(5H5Xbx*h!XU+#Rlpjx2Qp|rPMFXYzZ%ApnDY3^gAtshY7)^cYs$%K|5eMh^Rj9u^a#*bki}U%ZFt0~{I362GvKP<?=VA@q4@^OL|^!vriQB?ldl-5#{H!84E103?fPCyOn5H;m5U~-vmx#0$vM!KtCLNF{_De-;Rtq#f1zbgJ)YsQ>FPJ|H~^y9Z#@1h7jE@_Z*3gUuv<O7JQ?ks0N5WSwJm$Vwq(luHP=OnZn$k1mS4sSrUmH__JGa;)KA9v1D3y#P$*h_E^FpHvir9W2pEAlddSGeuO^5!((YS(#N18KUhuO*W=E#ou&1=*1d^jMu4(&T&(2li>&=*_DaQr$qd%;{GQpjzN%F(Y_OA}-qNT#oJ|`W%y_4D>nVG%TIC(z=yB=ekz%<3ct#dZYh6k|`Jk{CN^R2C$nKg)Yt~A`0U)VXMz5h9zde6qRA()1y*;|?H@6Vw^03OHUvWeX}h7~ESeuN%7HsuPFeMlI=q+^SiZ-Z0b4X#@qN0qfu<M=Ji(pwH+Lq{##V9>@1f@|JyV2lc+1UdiIq>)jT!$fq^n8aTU*)?N_SB3z}7c*iX6DJv?wm9?zlq<omwj(Eedt3&ojF--8RJ^^RBSXlJlho=?r+3Pv2d%@PDJQ}97hGe*hPZV3vK<LqMv}i1n2ORp772Scf$aW-YfeLrxeQJ+voJ%Mm1LU@m7rReJjNh;A$!kc<gardEBaZU2CX^$>DVF_k5->RC{e|#ltd)H8059@@(DmLKB^=4Y%`ViZQwFN-nX3IKly~T;->6QIz|znXkd9VjiET;AsYb?CR##vK<YkEXId}^HT1xTBNm3}mqvj%P&7*r5P-&Twd+l}Ho(iS=kJh$7O*Vkzv~^Cg)R#rk;3gxPO-Az6%qj=8HNqgZ_9e7mD8f7$V7WNGU8R;DTv&J8CEC};ku$M7+S`ni9TpZ9XRG|=IORQ!S^CuW|$~DQzjaR#Dc*eyxuUP6h-z2?^~4mz-ddy?#|jhiJZ3#7*VwJkecG7h(UKz{{LB=eB-?1{G;1Sl2@NuG*!c|@5?ml&AYW`TIMV}?$=8X<c^TB?3D+)5O_4$UsA>Fra+T*G$Wt>=sWlQr<g#(I$f?ktW)x9&mBu0(W6dhnBv*9%}1;A7%5kD?DB7Tw~J!fiv+qZA3+uK(a>`hVChy{r*q=8yDh~O#aOg05i)(4VLZ(D`x2x1&isNuq`p7ZjX@~mL^ca46AP*B=~KExLb7L5OPh^a;G_cM^*|6w4dLoSBl2aW{+NtEfWL)}Aj4$2H_nLb+L(D-TPU)@%CP0+<Xy{u8;_eWHqQ;1xyF>9Oc{Z*?wGR!L3XMn>sBPeYbQOFa4ajEY<S3J>a>SbY*BsjBzfx&=}T0B#k126geGG!i~<IRL+Yonl|@2N-W(C>;;<=?wv0hnJ`86`U1s)k$nRPPrbnq}l#=|W2PKYRBN<MeyRXmAH=W`Z$%-x|I=g{tc0X8<Cq$K-TOJ@s+Z9e@_TgrL$xW5$>hE#rm`Mttu6Ehnbo=GLfSW*E(83)b#H9Q!M4Y&uXT9$0NABoO2{ps%94zH#BpgS|89A=jY0kp`7dDbOw!3avJvW5Aee9I#T)oTsQ}PYz;bjI);eUU(-Pu6`neJ5*ujg;S29Hz1+2XXi_!~I229~!c^Acea0$$vfimORF;Scz}nHGMXKu0x(k=;qLH7i6R7)PxsbZJBaP%j1(!zEJF)nd!Ow)xkp$CO~I_!JVb&NzmT0opF`5#@MV>b2HNi~w5btU9AY>8~5!e$SQgOILh+MrmSRqRoudOH-PE#2+*)<*HQxTx6Sgp>i^g|EE2*x12;vPuS^!N+yn>ty1WlMp;?mmp^73p0d7ZaY)-_TCi263dVyq>cURJBSD|YP?uRG!;SbBhK4hP>4LafI9-ig+vlCsGcQIk@GJ4HRsI}TvjWT_Fe`XVgX`s`Q1p-1*G&^>`#kuUxB+S@Y8l48gtO#{WzeWJ^*f{jSmS=$(-e@<qTWI@<#R5uPoGaQt}8LOZ|TE*<at?p)+&3qFOI&=uokDhg@t@tAZt&-PC(DsA)p!VHh2ct;7^*<8~6fqR!+=&_eIy?cbl|L62i*q(hgPT<3uA!1!v$cBz&KMj=zla(u~Gml@b3)H(62CNHFb)KS`*+{#|kQWO+O}UR$i++w6GISq_r|t^Jfq=UOfI8D3%^hKF_mH6Vo6s_~Yt**hRz6ke;oCoUqMHo>fpXnTQL>P)CGz}sVQBYK_ahxCb%vhM$YLJZS!&3Y7J`r&;x_qBEEveWt!E2x%hr|1o)<hBW%UN1R9fO-LYj6sl(3st~PkfcPSr&qk3zE65}%HqAU*g`3NYT_DJMo~ACmee^mM~N_J6c_25ThTu~%?EanO*%$#lf>1kiE+L;0a#qQJ~AO11O%PtNaJUNOZ0-ei0DGP0qJeqnUB!G&x+e#0uE(1xM;+4%GqK7x+>>e9#rFpSvb9aR-@UsU`r^+(d_BwM+$FxRizEGFw8~$rDd>Ne*sX!6hv@o{(IIgOOYY!NS@8-q<MBI#f~`KJSdte<TOu2?%UE5YPOBC+83IwUd&Wn@XZM({sc|JiIf6xqpV{xq`Z9ah9(xHb$nc?#!Fd-DNu3CJMj4wmd2QV?)6o&aQc!r1<Xzr3FYVyOV>>YqtF<%^6*$ehRoX|=jc%e<MYxq6t;*=U&K@c!n6hyPm#G$zn*d=Mn7%#TGLSmY0Vn0NIo{w_h5pB8TrlmPi2M{62K}0F+fk5E;sL*B(#3tMYo+PhXy{>ue^(SC1p-%DTmgsUV~%;mMzc*^eXDW{x=6Htz^+#dggwH<%{m3(GeQeQo>WB%A~2Fn0bUeXI&53e}!gT4&a{vF@a|MYfNvh7dTeBy)R@Od*)q<Ih{_s)cXhYH@k9>JuSKXbG1ZW<$2#gKjig_-I{1B=O(`B^o{#B-`!tzs_5<;<1NyMM!WmN!uWMLf<o<mm=|San3M*@H67PEympfh;>ts*Y1Y5)APB|1Wyy&pZbwVvT4hl%B^3AOsb@a8+c#!YMr3Z+a2L*$-TBe+s<3buc85QNr;F*ChHsF_mF@vX^BJyjsQ@M!;BE|c;z0|1S)K&~UEhFc3&ufnD2{aodr=`<=EL%p$0~%6x7%Uq=qlI}gxhKV^|%Ma!_RVwL8kIk$@$FV2q=4jy@NZKx}3gXoS}Q3wQVopE^rgf7w8c12XT8EdDA_|Fc=0_DwEWL?Z`k=PkLA30VD{z^Zx`ZEov~v0MNk!CUm{#m4%t*XSsS6q4M%3R5Z?*Fc543XIh=+RGg(Y@I_K}jj-}53L(&=e&W7LXoU>uWK#yMA2rP)U0()@um(R3W>h@M7}1ASsJbK_Rl%%6l*OA#_ef#aHkz*oa8Wd_d3g23l;&xdZ;;}^rbZ!4OVvdY$1Z5H))PV=!2};`IYu8zM%KP&u|fh~=A>T%pC}<NnZKq#@<_takEMO>Aev4My0lxOC2YCA4?NUO$60n<nR4#e7xlol{r7y?ag~F#c;l-q)uXXB)zb%Jj{ZTEz?us>%N@F971#A=02>K}Fba3+ft*oNz|*{{$-){xHmcfRSOB#F`1xkCTfg-Bq6lC4keS<CInqFAmZ9_7aZD|3CBMFOV73*ZmA95IB!}#Bn=m;|sNbl%f&clm)jsApeWdMd=w&<E3zcc2++^v_G2sA;Tz^ij!q2;kq^UF1;Sx-e1hj(ATpt#`YXilL8f>IJcg_LQVl7xm?>~nGo7)C8K1X9LGxlFJ5EchNOc?MhC{`U+O^_Ka>Refe-~pPOfBhh{v-NHmT$du`Nn_RC`oFzAwzO0G=>TQ>038ZsS&FLoc<V?GGV1HrK)l6`K%bxQS+4xxQ(%iiP=9yd$@|s30qSJ1Q7D+zOb8i_FXe|h1&~e9)=Owz_s7PeY1<z!0~{o`+Ef7CjTyBzIHbO;?S?Qd_*@cJYd6<tL|E<<@Gp;U_2B$WMuk1{BWB8`R66%WOX2C2z9m$wRE^6lOw?j7mLBXAm~rRBFaM9qEM{UJY<U5=i;2F`ln!ocTxSfu1HXS}Eb%S^bw*Gxl30M(pK-CNB}70`{=aqw3JwDWEAsyXh9MsV*9{Wf7Dx#Mo6Mv9)7!S%5E<yy7biMVl*n;5ZVS%0kre8DUa)r3tlndrfg+hC%OMlSu^gj?+|s_8TX8T-Oe|Mq$<)`oznkBlZ2LF$`H5;iKe;`gIy6GKc_ULae1-ybJ0&XXNnR_u5d(kOPeG>83uL74=M(u*Dp-^xJ}3&tIQopsc7PV8KGgZ!-y=r!^vLtX(rdgNo$f=eULYJAUZmdC`xf{dDP6{X2~tPksE*{&8rOM?w+cX2Wu<FDy+AFLef?U8=Fz%k#{?lDO(<<WYmrDOnY>@t2E7YhmVleqL$~>Q##}BjWKt7gWQfn;qvLul!Y&vL4FSl1<BZ0@0RvS)N>=AWFW|ZQmDZ^??FY-UV0wxcFJ{F!K9UcNV2eF^%Fy)GLhOyr#|1b+!k_8`fCK9W$ilw`iX#E;7&g2=_#-#;QE`8AkU(sDf%GVMy}SDM?~IeB_Uy+T4fa4%i~0H-4%Cv|J345b>N@$`QSKFT!AHkrH>#iD7@|?nHJ+2x5S{8{(A%_Gih5U+>Pw5@6_d6v9qsIeKuR{VDKPeKn(L6X;38t*pI*h`UqK4JJbL2G4w;We9myi+#1=Ed?#Dq48KbGC%298Dzyr~UOv25264S*bN^6=q&gpGqQL4^QUU9y#0?pYHvA1T>%91I^18q1~Xt?i>%#Jwwe)dRhJ!{mzUCasul~u1WQ#gx-2Sx~BhuB;lh4(7WDwa^_>SW!k13q@)Hf(-q=$*;{UB{xyOYk$4Op}P4Gq=w=NN6|MqueOSQo0F*Ea^E6)SL$}t#QnU&52czdl1zsB0AQbMd(LqKx`f3$lB8rpzQA1e`z{egyvc0eAdEXNyfzeE0i)+J-GX*xDT(8v|sWJ0BYz(LB@hrl<LHIkub3&CcP?tqFRU>*o71Lm#;xURvXwYNm7UlP3H`9H38(UcJe@b$9~K2AE=nXU-A<7uN?6%;-3kDIj5-t22ZmZC1ipqcsk~aiB4DwFvvn&&)_J@3SAYoEscb9XHZ7H>Xia6npqGtKiOL5{~|v3P7JHn#COZa7*_s#`V1w-Sr-T;UZQ|ib?(SV#lIXoh?y1)+^j7nxP9NLzFg?|-$sqzjd9AMmqN{xc}AhrC~{79R}H+_L+~gBO`~+x>M$kOy&xfVS@;BWH-~+myIp;22IkdO(lZOmpPb|MrOnU=J%dxNY<j2GX2!@o!kM!csrtJSieEnI#dqVDjnLi6FrAs=#48{`TSu|#yHiub2dJ2a3&QBnjI}+)dly#N&iYrb!5d3c@o7iJ0gjdf)apqFxaF_D*9e{c?!7Da$biyo8Vk^V?Y}hu_<!Ja!4)!{Oh0FDQ|@oCgucXgVxE_FW`E-U>X%l<rzb}{us&ZPS(B)+MIzC<2mG%<mw5vZ9RONOuF|&ZWRfG@Ub>i2URiRhP-Y*}{l-7-t^ZrLhT9?%mhd=vN&w9^v#33&6;`dYwL|+gLcc26ggMk}G=GLP4p@PkMm1`Kv!AEv@d`CF_HH2bSBa-!Pv3Dus2eW!0d3NhCp9UNu&;8$FuQPvBH9@&w18s;b?`}_Wvyh@b_s#a&hmdY@E5^4s?<6hx$fpXyo=E6klD=-$AX!1Bc2{<OBd=Ae-8kxBF4ww+>M$P=@rjnK5xp?MsC$%37cm*TtvXH(=OJEo3iTRO<J~qE?(VLe3s3!#teMT&GrPw#nqc!e7ufDAB-i?;HCYymLY0=o0lLAKe((@4i!I6&KAkvZkgOJT+;X^IMck!(`1*B5pIxs_6Uhi6O%5>kqXiiW6QW#G$7GJCJt3BrfA#un#Jd#EqjOdBq#Hhx#f`JWVv=NSd4h5#b&f^&p3Ay(p{6ZmGQ2vk329CI57!s-a8pR0Mw^R9{Nn{*?3%B@nUDlQOrIDYa+?Q194Wodf$|x)eejl0E^(RYuEz;n+i&8kC`o^p|BaLn9MJd-wnaiRDWv|-!@cLVEikIrfks0F`OBYF^-dpn;e9ot|D;eiP0s=XrBJy?RV0){#lm(B=%7J;*5byNE#*<afZ*E)g4o{@}0H>e2W7Bg9c^}Y^e1opGUFi)h##hv)S(Lb>BYJOm{V~P@9?CP1%wCoL7nLe5D90HA$?^EPDa1=lIX^%|7(T_6xAq6fFK3Ms{1VIs@C<Z>X-W_}x>(0ZDhoD{vfG^|RS`;Ok;>#dqH|UwldlC=QFvU;5@ktWDj5y3CuINJG){)ud3yjjfrRW}l=VG3^R2S!<)nN@lwc1Bgb8l-fScsM*<n!9arSU=OM@WnJR^7~i_AlnYLF?qy~_(EKLTwp|#4DYkGv`%qe9C7a&N%db<4fXzkHReig<OyA`?#CJ<jl$FtrUiJoblafLRK60uuTv^W}v7(km?(#*fP>WPw`Wnu*j;-tk+s6lBp8)D4$1s1!LU_Gz+y_M`QI|5~Y&3p3OQJbx3&Ji#Vss)3171K1)1r@TK)$f(G3qZ~s@E!rC|6kVw_LzUw<^u==C7sk<03A|%Nm9Twrsj5i<OYT_DkD-%Ek8O)_Ve?hgNj*|7c%|0jv0Jt&fRYI~Zn!9BNxB<7KD9sCcWU!c$RhN&NcpmiC>2>wu6|`O3%lQ0#wj14nyohQ4T(k10Sfd$_U|7GmG)DEe8laR_;AoJyC1<aSkUBFhA397_sP;!{I1f_WhlW4=wCjds_mdhlvE^2yaQb&S9oC({V5f)wTs@p1vXKAFG{D3f9Se045$4ic1KHbd{lo6u8*nG$4Ff2-HMzhJ5M!AWXW$X0Z*)#~2$^v9ZY93hG3oYjmk_?>ToyGXtPsw&ht>C&NACs8o8H%e7LI)a1I(DHa)w`iR@u*ycKXV$PTpW_Ajr5Mu<)nd9gtSHAU`Q6>}e%;u8@}=1=wi@6BFkT16ML$SD%BgH|dvF|19f$cqt)Yb#k8zbxF^W|1ILIbV8zkA(@lb2tG_ZSOA&d{`qsPis__b)`)Ua@*kvuAIOa=pNMFBUM%fhpGN<U_x%nQ0FfQ`dX?|-u_81P`%tB`~BOvp^>OHa^u?L|he&S3;<rhF?U7d>x8)IL5|DJW9k=KXO&AiXT})*dI7q*G42C%m=>!t}(9-}`*(+Y1c#62E<2&LCoTvF6+ctVmjhdp2DV-_@*zgu=8@bAE^sM#ZiQ%c3{Slp$IhGiQppfI1U{DZ`1Sg*FrBZL@xz|B*CTiUI0!+P14;gAe5FCN9)D>sSmsoKKOt#5_Z{OR9?nw7+kOGTek7UyXw(?<g>$X%nM7>|P#*%nD=G@WUmrCMU3tr9P31>38(F$2saYui+CWC2;zX!^~KKlxxzw=BiP6r10GgGG^wez;dlb?0+csH5;*O!KeV};^4LD8b}KIJ8g1g^W<nt9cox^@%MsE5kMe->m07VT0oH=V_|M~-knf=ePqwr=SqA@w>k_*hs5X^FsMF#dg%r6-UY#9A&*ACTh}s9F)rXPPs4R%lg@DB>E)r3*hDfLZd?H+*!$%>lUi1%<0GTowa6bNb}j@c^N6^~ul(|q)0!Q{!4INC_6Jw!Qc)z#qh6=UD;<aUGfm!ibKGtscXnr1hL09XZ_$TH(HZRb>N4rXL!@A^z@h}{(~``4`)$JMX%WLI63I<8=7nuo;U(Jopu(caoH{wS3$K`i7~Y04tNAp@m0JG**CYl0i|2fYX+E)sSN#}=wfSGQdepz)a;CQDK^2WBtRPW;jzL=|Q6*LQ$$+dOSjdnFPPyv^`6bDAwxwBIZE6Fv3D~0Z7~qYa9u(1*Vuw>gH5`Dkqc7+qzig!7Sl4i*94u!J^xw&K@kx5-PkcQbqZT$IvAbDpOl~Y`&44t;RMVE)Bz&_!Gqu#K%83_kNlFy1vkf35MR=s&ss^>h<;~m;M;DK}_EYi2YMjqxoIz;)>XE3)>&UhvXQQ>cLZtYqIdS}4*c2$yhbvp0!CEfsdd`B+Xf8~oe#u5I?h_VJcTAR^Oi4I7U~L!YiA|3q4krN}L7{p_3rM>^u->nss}Fqq1rGxzJz>FW3Q?z$(g8PbI-^4Dz)8FL{dpty5$DlvzVaZwnm$kWj5bc8(=oU)z*CVAYlM$5MQhx16mzQI&xU0KsX=+@TG0Vgk~&vBw^awyT;^|s$!#n2u$S!nx7u0S)vNRRE7YPc@SkJ==s;XM<P5JU#%fojhc(zRO=K_K|B9P>lwwL?+?7$77u1&QVDgA`g1rhR5oDiZ13BG0^uJF`D~iX>(J;XZwIZ`8Y7%=+yw2<q02xE;#AL)YoV13DUk6{>m3bzsi@AOyfVYF(_xHH)yHbQ-l0f5+1QZjap=4R+!Eqn19L47tt9=|`ezZ509uQ3P9GAV!`VsO3DlhW0WqiKD&lG>Or})QkxGT8@-As4?6X$9qWwQ%JB?I#Rhu9+SdP3R0=wzEOg!9I7c|I&BeJi!A*Rp}!4DKX7l=B!a0QuLJp-|*akCw82Mz~TMKq-JlkS+s1L;#5~MTR}w%n(yAP#snID0Z4<W#+lztkWzhEukPQ;GZqZhwe%wj-HZN8p#J*X`4k6R;X_Z6jV5njBHYYj85M7xdv^lE5^KcI5@<;O7#=v%^g|o4-h#}2l}C&a*4GbB*u~M9Ro>(O_M?Fouq?)kAI`gostQW!i$xzX9s)Z>qlrZeAkZ7II*2tO&nZ`&mnc7y<MR(0U&w|C*z2?ZNNx>H4r>YJcA(RK%4)J`M*$Xz$_5z9A-X6@lF;g(5Sk$ES5;<D-hK{={!oCV;aX9yfDk1eFR_oP$BmDCzmrSM4h9mZO8(Du&9{BxX8N=C{+U|ABybn{ZXfW|E}`Bn4?}4c_nAQ#8W6W`|#9)a*}Wc#;P#vkB(DiOk1T1cc&wxQ8FUE8p2<hGRoDyI7XHHOh!75{W>2zRQ?Bd&hep9LMO52PfNYF$#)~9G-E*zGS}s6@r%7NQ<%S?3rnYgimt*hpTA%1Euf1wwPH+-jDGC17ZUC$WRw%wN>WnDolP^OjQDnk;3>KX4xPl&Z2TsM?@9En6Vh~)`f!{CwP<l1xv=)AfMY8YhozElOL`S};k3h=;r7p|Ju2|yb+$?f(5=~v&Ecu(iI~n@^CEMAvIm~^Coj3DemU0iVW@&qrx8$9plOXdGCfX0`0TXtAgJTRYRK@!jf78}k}!FB)nizZM1eLt#s;-QYH=pFY`g?3hQ@y^6`QLMS)v|OsApVl7MaN$mGck`PG#B-a5<uY?o-?S&rf`5Csg`bMkE=e<+<fAgT*nahhbj-?g0MlnNZB(_4NZ~*)xK6N*3P0sd2pF7++{DSse+G4>sJzM7?s<H)`jLpqh5_jRexLK&2QO1|3f>#nAp3m;Q)olf7PUK(eTXb!8}hnOuf~9H__gEDvkK(s2|-$<2}0g!D76gk{X&8dbM6J|)g@&_wAKSlURCMfMU1@9%{Zk>%ddQCLHiae_{P+&9-~VfOhttSkB*h3*P$q#yc7y7gpw!a-2?-EiVC8}rw3O<*$3@FdRWX5<NNn8B1jz(y;I$pXnuy8!!^EM>f}5<3Ue?0$~ofT@`-wj5CJC0tb15>H(M2{)Tk%yg7EY%c@(=One+Swy8-S8^r~cZX$%)`8Xv14EbE8EU|#mPi;bH3^Z$SiR7k+#R_(z%|AbC?P2laV%!tvRqX6cu~FJGOhFc#<4=V`e^3Mk3h$wmoAwY_Rmw?^Rt|GM-I1CTO$j7guZBRh#xYOtsZ<QS2HEBtxUpAb(c!Gm)p5ErJ`KYpTskoJ~7dD6wN4s0?Ws{F3KKk9>KQ)c5x5`m()oZ2?YmSSTl>~S*^8_(@s@2h%x_GX-9{mt%)THPHKej3ULujJ6{tw+y#16(l2e-fyg*tkF0%C=XJg&?_$0>FTD5SSq2ctaJILK2pwk(S}j91Ai9P5Om+v7{>lc+)D5S}HRsRw$*5>%oHB~1m%(Z`j3O1>fk`nOLa1!<(<gu9j<wZZ3J2T44im9*zE@~Wy6*qg=mf#!be6%E$qH~d755|XR#q{N0{rj_AG>3rguS3}Mf}mLu&zwS;rBN|J22y#Olj8x;u@t|_=H{o_}zaedK{w28CxR~%Z#1SprWl(YYj{nDPCr2IauPx)<aSipm*s|j|lUCK+*R0Z5@3)l&vmxP;Q8Vl$el*an2tR9!#@wc^jHy=dUh)Q-(uO5i$k{2~FW#CM42=nAr9st$7>gn-D7?4H+kOJ^)3zzMd>cZiKjS<Y;<=t*4vp(ZVNZteP&X9Tdq>P(&gh9r`7!u_s#c)o$gA!NQ`@AB(3d%t+%+K?ZYH6tZ<<CC-DWEedbeo$|2@tm{>d4s$JWsE%XeQ)MiWeqcw{2`Pq)1ARN=W{BZ;JJXhtW3J>ZL@Ic?r_6&52otG)BHbRoG;NgZI3|J_3ZZd%1x;vd&FAld6_wi`ZZ-}H|GRmA1fz7-L3<aDI1fdrDWjp!KuK^4_@u=WSR;^4U~raa2ne(FfSLpn3i>oeN0&vg2$-XX#SWJsUsK#@Sn!jciyXH8;_B@ZbY4xPPsJ0E!&`xSU>L*qTGg=(B~Vh@;C}uG?ze97I@A(Kw+QKZj{=K{n@B|Eq{&eBEy;uWlwJp~ITU7N;*_)qhEs*h8+1y~NmLyXz<=y()Gq4v%%;S8l|v*Q{o?|JJIPZ3_R&{fo&61K#@Jt8JrO2fiP7x9klp0MgSAuQ`ErhYhEQWIS9V0;v+=B2hZXyV7$|k4=csDlA5G4crBClvWY()3T94wNdytoYby^RPPK=OeXc6xw=}v-IQPMqP2Bcx;POt>I`U0A67qp(TUsha+g~z*BSdEssbv?P3q-Bl72?PRrNTiY$vOe5B>-n=j+Pmp#LJW!|h3I+W2H$qMsi8dw2zzaQi^ZJFQHjXZM248|>_&yh4#}h^X1&`^b)vDX0ac5&6E`DR>iT-aH7`J$mHRc%E3%6$&W6+0xp5vNP~uBb9bhp3qnd*WCLvOkqw4o~L_}k1JBA`V%=D(RUpg&=`|T-{R8JUp;?Fh$7jyZuj%}|r_y?(S`{$SQTNZ0>u{tu(D_XJS8FF}289Gaw$TlIp6Y-0h={PAQ&EG-6E+cS>;{K%-rgH-31j|Wv^usBI_vzQ7N=eAvZMa{7%^FLvY;Ux*tsNj5jdjSLxdp-S8g$u^1=jAiQ0vOyQW1>d*?<JSXh*?@hj|;ZToUnHF+MYdd*d7DBke-YIrNcU#ZRR||8l;Fe_RI60<uF9qTtkIGYd>$duM7h^#Ej0wsUN0xsy+4`ryZ%y;sV?FK~qtV)xEWL4&Ft9KE#LS?Ldr4o<!9Rh(#H$l0CLLletQvti~y?P_-qgOy=ZmD<)|ug{yRv(8a+YTE+m=hqB&*Dt3+^JTDA!LneDOk&Ak(*-ImTqVj{U`QN+lyi~)G1ycp#lblWB>IHE{|ol|(o4Aa2_~$(5~a*~`Y+hxTYFZ+UiKI}UUycjJq-pg0pvAD0^h(A?GP>6Ld{wSg}hEsq)g9{gRqfUl8wSng}inqs99-+*|6MWQ2LxB0BC)4$9p?lC?}`&hFxoj1hcv8A_zUWc8v|xNrS7YVSSd(dMGpdaQ=2tb)PYq+h>Qy+e!V@E3K~ZEj&^6t`e-AOmt(ADvehNF{8~30EbgeUH1bzC*h8h)|ROz!9p)beZZbux|mci)#y<5&^hgdfoQtgEq@S7Cg=mo1I-o8wdwqpWXwHJPsC;xY`0B>2YJ?}h@K)|qIPpo#K?^<)~?)6BOAH#HEwahhvro$gtK72EkCo+vp+yRD^h?4`{+O;$1FCYI@S|)4=fVy^EClA^$c~JI(K!jI!I!nXY?_uGF)D(vPWUg3x$b1q0d6;i2%VV8*9n!Irl`=o{%eGDJxuMa`q`!>ODrF0*BM|1w*iT!Yn?$8*>==O@><*N;3>z6iLl@pgj{6n0kJcr9vJVbf$Oq2+ZSl4aSrGbzuHD5|2R~1PX)y&QeW(FIJ{8wR)656>0*~sR`J_QAt@2D18+8Epb6N7xSOPy1c#97ArAm@|t!L^-s<`daCA~+uB7v3eL?y-Dgi*C=`)p1Fs^8mPMAJJ&#mCD27~X89LG^Hx4QgjSaW17}aCCb9nV3jva>}goLQ3B`MgA=avO!=ZXfAz%>poBMFn|xjG%mXU2Ci3I`OgUUVSeSMk{LkI|<8?mBYT)Xg7utS<*UZ;-=5_P0#%^YqO>21PZKrW%vj!%p;0_aU&+px6_8cd|@AaG0O04(Iz>o3AW*=!qO4{-7n{@f)om3>%00Kt4tED|rpe0a<b{3KHoPgs1gJW3C;Kgh~>IPz%-bCxx;T&xbBJ9QG?#PaI+!%6ldb=)-Z?XD!VHjOUNCDHJ2&#%sx;|Npp1(&H8NU=h+eBCbd(xyX6Gp!Iu$yv)-m%yzVts#Omp&V8^YlmMg~AaxKUu@bskE|cv+=PV-Uhm(6Di=aAsPec(s4LMXTU!&m<^Ze-l5|46$L^V+aBZ3K9!u$eS6(f{Ymnv1j^k9Y|{_&D+Rx`FBFVk_=|1l9i64F#f&}41*hbA?M9dI#(v577{AxHT8E}to8dOUu8&2nV0uB@ckB+~rpjCL4q69KV7NyP7gmS+DXE59C053CzY!qaZA)84Lp;U;ihr>Tfuhkf3VB7K5BkmXvuB$08<O{6q6=BALOKp@kyyPr1<10xI^lv@&xWhcuH7EL{~DVSd+R2I`k-gAofWS(khP>oLu2x!Pu%x56V@5e^&!JF9WblOw)PA7;x9nhBgQFvjLO|2`7SOx%@zlt=T^`y}?dn{;vVG?zsg5LKu4xqgs?((rNf7opfeUy;Dv`3HeSfsw9ZlyL0K<n#tDIr?O!mLH@e=<3xl_X0#nXV|Svgg!Hm@NhCi`sP8DnzwvHNQ(~8VG`$l;Ntr&8p)LbJ4nTE~|#q{0i%A>ItpM4=-$^x9>#e-s}|Wh%s{?0%Nh*fPJndxmGJqS4y9816JEvVMMfu8b=tEVLX$EoNkYH=@AYv+*S>#8KlhS&=$;YM-0h%`)qSeZ=*fKz>+D`SlE7{b4FY5*fTFWV*;=e4s3WO#KKXF3bRf0tYs3}Int%+(n!el)>z+(0|nXcS%D+T<&{)^uCXRqfjQV9StH#qFD*8hNqX2IM>TV=ldPmve$;IeB+0K@CMbK2V5DXX$1Zhc^%|+2nUGwVNE!VfYRW-058<2DQi+uJYnG!iPBBIQEb9<q%G|evr;Be~PGJ)Rn67y}B$0$Fam?m@$r(UVm+DJy&SC{?`T|{J`A!K5U~kY@>>ij19U83U-)yM{W@_%zL!I)6_Ev3uIHcT%jEeq)aT`RlCi&%UU%R(=D!=ly3jWEu2YA|$Lx7C8eZ~O$z)7#tTWWkw)bgnyS?&8AzJ!(Vs5$C%L`7R^V&h%;A4c%apvY9&P3orrxhOGlvSI_-pj3DBR^$)oLq7u4K<sDX4)pVNct8EzBie0+I@Djy)GFeX2BFtuvg8qwj^aevg2f5+p@5usAFcFgycT_FDj-y&D<IMgg~M4I4`;W~4q@pV-kKz^B7GBq;&T!Iu>FZ2D{`f+Xs+oOW?RtF{aHGo|Hm5|@<nH%foO)+QuN1245%DeR-$LEgAQO!u{08<{dhZ*+?Jc8&$OxKyC@3(WAWTnrL|#D6&=%n+!aE}NZ+8G4BF+JM1Nx0)!LvvCx`WcYa0;l;ntneBU_$5?7V3?Nvv*mqE402g`|p~J!FpF8yyJl@{;unP0(cr9{2Nn6*l4b_Fg=490p;bb6TTbco9bTpe2@Y#QJZ3mm_=Yo(CxVQs}@`w#s2|%ym&u$Vk{$#wAJ>sDbq;96Tjrqzz%!B+;fqbg%|7%#D;68SrMA>j7q~O#-gRtYC81(L7YOc)Qh#g4?&U&9Zcu^ZX<?y5GePm;U6yJ+M}1)8JFonpJL7`|L?P9bK84iR}g}JcyOkS+9Wb2?_wak+^XnLfs&UUJOz_+%)t?%olTcbf1_o0fk)i7&gefFpZ(LHg4D2vB&9OT%dVv=}$}R?rIHx^ZKL}dAsRqIc$BH!hi<4$x)VZ!%<XjPsQRy2C`4u-7SU{{g<Yz)lXhSq%$!%toi*ydSMjS4lU7U&4NZ!`1J6?NmKpQ`28@3+Eu``pPt*twnta+C0yr|;YLiiadg>zxwwM>7LVC=q1BX2yt5K@tnMkUzLNf~;<~BA(dX4wHRLH#gElE9eoBB;w&l^-0THyx16#Nt*;5oDT{eic3rMg7826)12#04f?7W?wy@M+9qq6jF02S?bGtBNBr$9sEN8LSXiHodO<hJSg={Bp@c!&}!zrzC2DGVhX|7F%KC+#$)`^$Glm5PD>;?A4a3zShlG%N;>o?18q&>0zjrN;@TJQI>f*U<*7FpbiyCaiE_VICdC;_Tyl0LhpKevI@PV-g)cc{X=LtJ1@D>AoP;dmyS*Vl|t_mgeC%+hisH0CSg7d``~b9*sucR$As<R2m&)FeK;_hP#Z%u0lc811pb|QAlp!h6_@R<nw}RgJYA8M14TzBnoUCBkM*S#RglBy3sBx$IsJPA8%1nn$61}PK?a%9!*i$9o`+nn@?skc81*rX(wK&z2WYa`0+aZ9XV6S);=;PaI_i>-y#0b4q)upyIc&utwFgNCF1lmrZn4O`%wWuPm*$gM#-;j1BgYA^PR*lgM>Sul~>S@jV>2aWGcRcku+|CDxZc8j_~EgCH}PWHW5mRgT!GlWSz6Y-w^q%1?C(X)UmwPf*P>zkri$nXHlzmB#KG0nu__;t>-e<f?E8dbC-dy_oJkQbE=$%>^()kE6+KF-|+(CcY2YF1~hS2$wPl|;OsH|qhWX&>kYMtVe%9`{&4<~5yC(HV&JFO=|54T>7zljilTBjBQN7G8u1H&jnH?|z%00wV#E4=69INGX%L`}wP<?JbS=5MO!brupqdCUdt1srf8XP%Y=hpigigzU*NqJVo|vRE(2aub1auuKYin+jo^-0qYabAdWC}cVVY2Ka;v=LCZXbsin*_65Hza^r5!?L@52V@BGSSjt(j2>&D&NM6za8Rh?Zj2<He?VOjtd9SkKs(lEs!xGKLLJ1GmlE_sNt1>ZeSh(ZzWY#Oj#mHkVoTwp3AX+D9w{+0*3l&Awqa6kN80NO;uHxhQ<+Gdc#>_J@X`e&J#gT=(Ay>I=PSzRAxis78^wVkU(CBzhSmhmwi@rv>6r~M5Xz&1asYful%@yc3HdCbO6>yOR)W760M*}g3e0_t?pK?Tj}-wxi}W<*^my`;;X3Xj_+#ZA!E<@E5@iGn!#qwAO-bZNz;pr2=2LmD6Rw@h-lNRwvsda4$Dm~4kn5tRc64zY7UR$0d_)gWpmbLQad8)dz3}>?P9ONIYSi<fNFX8)NG6i?eII%1c>fir${iIQwoCgxC>Bxxw7>Z!DBQoG@7O|gG|*-7|TxOgRKlr4%nwe#>JiOMm9f&4_!e&O7$?WQkM{Q^9y*lIyma<7R~^^9k}_DZ3;(Z)U??do+4h-2IWOA1AtZ+4h~&;JM;dwo);fLxdi$I;Zy)NE_(rW`F7%_2VTR+*zC|8Potq|<}%6BcZT}wH#3EpwYr(?YynDVE9$#G1VSS*Sd@M?K06u-bPkV@>=e1^HX%;*fx?2Dd4&`Lm;eZB(z@q!6Syo%*xW^0_Z>-?CAoGyK*>zv>y|bxnp&<RTq=z2RZFT8kBwj|jfE`lytuP0_o?;@K<e}FvIf8?u3J283V#e5?4t$<6$eF|-+Gd$is6F%jtykJ{Xoa8H+aoYI38|uQt>gX3%E_NVGr;;?DLJno-4A*Vma@wS?*&Q$gA{TSvu=#Atbd}+|X&I@-pRQ)J}w+nDx9EmT$!vW`3kUI*`l(`|3(Bnv4pGBmA%gP=D~H+cE(P#K(yZ%${cut?gB3)N*DRG<I#ogR(SW{vuZUS(<k=eJMG1M=G`(BQsYXOS2l1!6bx%%FJ0$aD$tx{iJe8y-$^K6d};?{fHb|Jh@F)bTO!Do=*RRH2HEQBz@Zb6$6AI&ldhTLQxAQKjN{GPBtel1+wwA6x7#0fUj8a1DWgoilo%}aIav@w!z&VSSzU;eZjl-uH@P|DMS<xq1!x3Dy4UD9O-MpeoH}=6S%TG<keJ2Xt#h96*EM#v7zfu_o?U&m-IIg%7h?en3_x66JCDh#V-X546y+kqNp1*Fpbm!00~1J3=Guv6SbjF^jGW?Ka}%HP46pyO}^)r{K>ORDN{-*MSdwGjbX}RP+kfLtO2h9r~w1I)%QMCYH=_YqacOha1w)|E*PF>9!`Ye<UVjPm<J;-7|J$Mm*!#j!NSamPATI+mYT!O?IDhZ3-fRi2E$Q)DW$5*(MeAfc{r|`EgPYP3P>}d)AphR>0pFBTX+E%i<0HYi?Q_!sfV$>h9*Wa-4SMb5LSG>y^^GEER_c%F`xwybysgoWxgjj7YP1)pe9nKTGP=Y2Z=bI%y@VmNJJM6T!VBAAg&^+h+Ktw2swU+#Ewn9M2S*wGPg@6qre4aAUV3w&3~KjQ|Nu?&4}v!v$@;U(^ls~F;6Qke0Lb1n30Sqrr_izOMmngSMe#K_pj}`-x2J7D-|%6hd1rE&k9ENiOP^9(`MFbi(;~Dk^!kc@IH9khh|l<A2tScLr_d&Y;0kKD`IuP4sGA&6nE3t=i<kx{qLBa@6#BUwQWZ$uhw4L{xyfv_PRfP-_w6?JN?GgfdsA2AVgi%2hHx$Rn>iC%>TT&5juVE=dS$wK8l${EnM4stgz#|vdGWVjL-s~pWwf%kALKU<ou7%(r_e9vzW-&MrL|LqBbgEfCO(<<5M7_WMTF(+g}Dqt;^6JE`+-Wn>F`@Ri7mQ6hrp_s0E#_&44V+cp}f5D8<ye%6OJNd-$ak%ngXii;Lfji-w#3FbaBv;mF`{XKuaC{U#{fxs1JB8+xL*|4vZ6s7kqYsZYwQi#$2RlPt=YSx7K4diP<&I301gT{h{^_P@xD)B8>BnF<+kok$dEq#s$K$-G|8^7$>1rfUFE2LS`2SAwzr7F(8n*pvxt%4B3i)s4NrztXOwP#E;(3R;}9Z-W0alI1)T3jvWvvp0J-lM2D2w?YM_DrQB6)urL9MhH|)LAi!I#qTEJAxl`tQbP#Wsq6eDK-6!mrtI+q0v|%DJyqBBbJyD2Y~9Yt%qbDVA^2H-J^x`)Q-$P0|LU{H_O=z72o(#(^4?V{l~xrsE><?vIOyuRNbP7c0^kV+&2qckM(?MtUq3^)>(F7ZZ)tZOO44sU+DK7y*nIz^jpvCaNa>$ssE>dQufV6yG0B)b*8nI;mW2wQbQuU~$0<)#MFtVj`DKwvI*4LmDgqIP_1HWTp}xLo0iiE<fJ9e549UH`FAcO-D4%|;K)BeyhC2~J|G9$o+qyaAO@D$dUE6^BbBIAxp(CT|-ph!c)~|GI|8g#QdRE_{?p%i&vTF*d=MX|v8d6PHY#%B6+^p}bnpmM5r0DC0yVG+Ni&OSP^2@!q)BNfRX{#y2QJ&FVgUzwd!JLr?@7zj(m8(!WMc6o?)3}2c-{LA&$Yx_h`R3wnE>taUa!^+tq*0~X+@n{c1iSu6Dg`bB2B<4sac%LNasi-w4543rr_nW~AlWh?A6i%cd<}xE&ozF|5VeUe)4kces>c4hUoc2W_HJ&wJxFMMoJRp+c`)X&BJEfPz-XbsOh)qEMSS_>#pcRwc{!cVmR-ob4dbsCFt%nB;kjlg%K6g-^&<<tZ7s(Y=fm}qk?qiIE=xkRiL9Q>b@PrM+J5zduv^ssZq|~Q>rFQ{ZpbY=J^d7}POk_8g9h2mWjty#u&r_jX$Ce<R0`v9=`f7yTs&5GbQY!)X}EMEj7MTRd7-?zf}M|>x}whv!E8TYWa_h)S5}VL>4eqT%QGR_gvGda9<3*#3*T5o!swzm^zGMn%1<RJZm<XmMfD;0SK0vVo=HHNwGB4RIChf_?bg0f87t#`-Cz`9J^BI^qqDoOxOD4oc@4Lh)!)9xE_EZ(h1cBX)W#Tr`lpeWh<==Q;E);(J=VxVi4=BkkEF+MdY1f^<+plGSK<m`J6-*K2zTAD0)6!{vsSdzqe=*<NN7gv+O;Co=K()hid3)<3L*)9Q54ZA9yp-5u&@DXqD(x=vToO+&*R&k)B=Bk_(|$l)^?M=M42SM!f=|jdAGInN0*l?3oDdm=`Bx7+2(HvuC~rky9sVnrdN5C_lYs~yZ?wHm6UbbDo1<&wWVxZj)}VOHf$EYUXor*&TfpKZ#FJay)kXNiR~APqKd=>H1QJ^6YAyj)zC!Hr$)I{PU9jH(R55ME@-5N#uHUU8!!Q)hy$XazCv!Jh}^iX5jt7g4BA{$!=*-~At1vfE5o3iXqaay*1^C~Y9$CH6WHu+B~tJK`KXc*1)ukkXY*D_{fOH1@o;o?gfhyEIFP0@KgG_x?x$FBy58N+QDDDAR;Ayn+#dgJ2a_SFbkz-QwLt;%Pyief5{^Uykw_qjNsxJcG-8U^NY5mcKpD?MKm?HxGYlxe2n`It$P54g-YW(5G?~fAJ7f&JXULsO!v3!#AQ>zddO5jqwV=xZqwTV#J0xlA-|$8ozKKb8iU7Vf7s9bFb=cmKbx*KpTWGvEjdB)+1#m$-#q{Xe`5fTMZe<SI9%r2yt2A!f*Sk*6Y*2tOT<_3?<Jp6(MK^>-!2QeUejwk?OiARAVObC>L&7A8AcSre0WTGjG(1A-lROhW0Rr+vq};!dwZ4ydXmGmuz}X5G?e%FBN-dxE@eUQMyHV&jblsI$tjG6aSfIWIc<?K_9jHO9_lU~&;Odt+`s=~%amUQo+!~-Kdi|~?vIvu&kvj0lXIb9joPiFgauS;7oy(<ew9kRAtkIpTzAD^A(ejUYdS6>rjA0kGUd(y@rF$;sdBG>RT2LKrHPjy+-F41-+uH3En-XU}N|XZG%dWT5-=$1m!LC0Lb4BtdSlyhcKP~~VMg#F7iZ?CYPmxu+hh?Yhe{b#%WXe9NO^~aMMc>{E>-u@Rx@KQQ@cZ*tq5;=fWAvbLDI%DE8#aL!3r3O`CJmtlO=cqvs>k9K;4GG^OqeF+DGbkv8aGq;elxo>YzaN%Nw1K3A@q1WC!DOsz~6A~Jt|YglSmI<#9t4HIr26GSpwu#O`2@wo40r5nMmC^v)ocUk9x7C^F`^!Lsq>xPVTn7szm_fA9$7kE>bO6DYLzO!c$l=*F%zQ+FqS76qp2C>xx+ogKlu&3Kju7#bH673@n0=eg~=YB(K{__K)k~<lB&JVyM-#$R7cxcyOVd+gDn2&3`~n@mbf>8?k`aW*;gQI|>q-#+&{kL5W>^?=|Ho5m)D@?ucM#WfYP^dpqQ$6n5Oli%%?jJ{Z|~R<b{HGsgCcv$O1xN0aA)!<^N9Phh8;p`SpKLwTy#YIr(JAcn1u;`;!X(xV_nB=H5aB;sgY8TsaFb$(ma>Odhd=l#i)yQ5dRS^u&ejCRQ9U)4oN)GC3919Q2Kb4)!<6QZky3NBbgS(pgGJ31Pk0s%L;>c)47PGUGilwAPMuB^13mo|rys(-5y=s<AW$jr9*p<`pe(L)$a#r&;vA;S>jmi$%4Z^Uw@c&aJWt`(OgV`VhZZ4X-u9H=YfoLjJXDqJvq!Ud~OrDlkW{{LSvUJWjHFN1>w$Vvbq_RR<HCIwk%Z%$A75%K8>r~?)Gw(yNLXwsP)p#hjzgP(>i6xvOPBLe|*ONf-(Y88!;rOaP?#!5?dJ$nYgtWaZ?$A{&vk4k?0KZnmx<At-@uO&nIQ;m(`8=`=)#bAp)E=-r0_qNR@3>!T~y~GqinEU2oXGrVOnBH!bDi8G#0;OB2_B&ey9I&|1Kgi9o#c!I=DP^K~^9-Fuzo;set%d4Dr^WrZD4wdTP7_2yXx@Oafl<+Y2}3rr?=>tPz0x6pf#ph4k67^J7OPp{BQi0M4a(%OV76Vs!C7dcM>UT)OrKI@obxfx!72V%=hgHyl+$F+ht;Kkk6tOX;L`9^9*b}D0Kcg|S)v)A_$dKC;7hjvJfgXPSUT~IEe5>qA`kK!Ts+=mL7EVPpwa++*AWI)TO&|7$fU7DOdIWIEmZNNKZL1|n%gO2Rca^$RVDrD5)nzD)kX5cf@>IEf)>@ya$~`~CZEx0P;!0^bI~~cMyn?7_;vS@%45+3u;LBK&_Nml3uG7|gCS4PSe0&u$LgSwV2@)+%qOynQeZie5mV@I6QO=|Io&C^QKaMt=}>dV{Z@;`Al2B_ZHOaaIfZ6hs6VXoty`7cnTlk(9#@+@u@8A+V8b=`$Bm?A!?YCKuC-z>F;BOU0QugsIt5IrGRfKxkljWdW#&ZD7;UAHQ>-PS5&*uWSd_^Lq-|%c0!!ADVs+)5rxX-=!&6jkDi$Kvzb<5<yW$r_Tn2CH6H4dTV^<pxQ2Ml5$tL^Z#@Uu1(SEt-Ie3j%`oO2+ZZQaqdx0VwK{{ZY+e|4wc)%6?^=PU2s1EBL&2r+%V;5oOXZi-~EGxT+LS0XzIZ$=ZCR>}?V!kkSOK!qK<3^6|6x=qIHS^tC!H&eFGwj{5B&mEH1m?F#j2Z~z5ZX6^@x6|p3~f$pmO&G~&`Ht{n^wR;WBq1dX_cD1x`O(?j3CZ`U9)DA_C_lsM*}(lhT=BlC67{-`aS;B%J68Dv`t9rcHDBkPqeos!keNOQy^VRd((||rcyEild8$oZM2d+%N2q?&|sN5B4o%)nS>+^x~Akd<UUZT%FIFHx?oIX1Ui-AO_s>rf60_WF%qC4D~d+me9;pKv12g}0XMUx+527=60FKT7XrhE7lDz704JI!v2SME!s7bh;_fRoa~C5rOj~fRddp|i)glB|Nk;}N>|=d74`r_E@H)aE+VK11aazw_fHukQhwrnNgcx9=%g85`!$2xAc$HJ8KoZ!#3d0hX7i;miKGUU}51?qH{d#03QgWuS$X_0Lm$YWVsrtCLNfyDQjQTJGC&S?zuddd9HoA8S7ix257a(f0ntI`)vbStzonmLA|6A0Ict^3JuE#WFjw(m}uzK>w%IoQP0dmLkv`o!SUSNbfAZP}0VU+^6t|mo{gs_HA2*QBTIN$W8mO;8gG{u9EYJvR7&7FhEPhd`(>7<lFb5(^r@7@k(lqe}r>TEBOCLXZEkW6eilKyB)9|AJXv^qW~k`OdX|3TN7e5`sx#=8ibL+(g&K$#};xVDK`k!NuS5-OhxYM=Mnkhta7{x1ppdT}-u?|3}HYuh}%6*bdQFbHd;u=R@eO@O==jzaPM20-tG?n*|x^7PG;w#I}mmQtQ}V;`ilC|ppY#Fj*fFy_K61=>b1w+SwkxPA>KE<CDxH0Pmr{gY7yBMWWVCEHs^WnEIH(m(7^pZ7J157nQ(UJQV;AqPe1R=HCg(G;c2SwN}^f{Fe~>iHnCQ{Lu8)JcWz^cQ-jltI7)5S~L`LM~PSu!cj2@zk6XA;P=$VT(1W4a4IAv;KbW>_^cR((R1dh0MoXJ+p?$irC3sz8FZljIh7mYpkW>OK`J+>w%@S8?JBNOE5eGpY3cC><|)z8QtGfPX0J76YZW9W)U(o4~N$2C<4>daO}I56Fet4JBn+?J=|dRO{l&5^Q{Dw5wm#Mcqcchs6Nw`l;*HJN^XRbt=>laxwqq94sc|4($M_Y8+9`}87_Qyd_D~rg3oAW-@r=V7(2SKi%i3@iDRNM;dMovUDA&f5<@LasC^cg1Yq!^WvyVHKv}&$iMIR`4Ev&_yLL=!1u+;|VHo-8I}($CGHwoq6?30xkQSHi)!T2M<{Z!{{CFPH$5l<EuEo$85A`)Nm&=>ve=IfNw-S}lUrvbZ6+Ed!2b9{-)q)foPfQt*+Y(jyxnVunoXL7Y$^74khmh52KY5lUaFz-i9b{|L+0=1d3(`MHx7u6jFH`nowl8NDn6O^r&&xy1030S*P1(MfM$1v$MK8iVLvS2~vg6D*Mayyx--30XtolRFebisS`p*@k6&Sq~mq%TF*Nwi&SMpcL#wKfxB`DbOrMyXG8Sv&6O?D7^L5*!aikKdC#b{18y9`^bN}3YewDLBw3Osmh=A~S$pZD+a67Cs8{Ki`Uc(+w#sDok{NBUVV)N@Cop9^tN8mBd1YTq$8$jRbZfPy~Tokv%UoH`TJnqOyrP+LBl1OP4st+4xgz}y1p`V_M0rPtBVzf}JM6#%-lJLPir6nZi92GEE~ljhR9tUbrK=pMawaKdTLTECw|;yH9I?`t`=admWPnyKJshyu*aQwqW_N=^$woaBh@i1T#2D%w9~*`9pq8EEytuC{I@4Ysr#9l1(Hl1na|#1rJxEiNh?xuikGYCc``x6&_J3MiPm=-yLZblsu=;%9yV)`f1ptP2g#<%$f7$Yp87L+<Jy>5j^QhuTt(?oBJ!`U+`i!nH$Y9y1TEY_-RrqaNhh$tw+#?CS_(t*`8{C5zX4)We=<+*{vtF{0=4oA<z^()m`5awVm!=%-h4c{9b+qKGp^cE7c^8^+M1DC>Kyn6Pg%ME%r*kXL3Q$1!kx`wGvNK5$3al^r)~{c}#S2oR$gf-VBO{3AieWi+G*8a)%M-)coVc7w*#F3MiGLH11$M5`<cL5FANbyV9Y{hyVbn~`{3S6CI`5n|Z}a0u!Vd2uLv(C#5SxrfbwH>J*ur_DR2(KQVg>H*l#Uso^~GATA;ffC%EcK<lm;Rk2@E7fcWhKrmhSw=tgFgu9mUx7Z&_u!%F7Q&uv$AeT>G@Tx;e8dA<^*S3_Y1@bwMF13rV+E&X`Fe%J2yYz07V{;ZF2KIwPape*hcyQ>NLcD%kD0|fI&BujcC}aB6*6rG6!*sW@E3ytC&fEOeQEJ>NAH@R`~e>73cF7rEXN%wH+L8$?n6>!fqrW?AE3#cPzDeAufU<Foy}N|zba%?SpWe@{mU;)+Q{jS00zUEgR~2aFX(p`N#J^Eu^KE&S{TW+A!eMz2&WZoK_6PMIdPKqM4w>f8PRW*^IPVY20QqGq}DDDmD(eO-@U*XuKpz<&}u&?YEg93Bx)Ny#Z4LepvuMeO1wS(REBtL(|#+4mS<JKE{1f+9+M0^=K4Z>wh<06=-Q{R`m*YF4byRkSv}RA+Hm3Mv#g1fh=UC7cQa!W0|x*Cjg}!;=Fa2{^7c9g%Gk4e>$I=Jg)^~#hW{mlm2+{{Eoys=dilgC&~+3cfbJ!3QWC=f0B-YsamiT@Y46zdIXQsY`A)c~l~j?+1jhALC5eW>z`Cq@Iy=)HB|#YtxI~Xa^2D0<KLN;39_b5h{qpWP{XIkFyneA)^IFf(NFXK6$c=XwryXhj<0YPb`3|j{L8f2V$YTF)r&_%_qq^WQormaYKoD?}YoKw!L#Taz7Z}+HD#PpJFN7<`RmYP{ib5`UV`{7NPAH0RADdOSU#h&EYJWGqE5!qo;-3+Y$+#ug9|#*o(vFBJuxmh)@G4t!cHpdvyd!<^Sl%f4i0hq-<N?vkNy??ODCYqT8D5kL^`M!gGBj%RDJjr|2IL6T$&CQFd&DqNG8vYCfVvE}dl?2US>AqOyhDI_Dv9hscv)ird%6iDj6-R)4P;pRe5~{<kuB7u5j8A44v<4E0-!C1JQ18zuje!;ZGen@b(REgz%SIm%AG{BC2f6^8~hHH@k2m5>jd2*Vgkf4#|20!+=UWkMgXy{oC4s-$O=1lt#6fe7oi|>ovx24faR*+8%H|II?F&H&LWCqtHR7CYVLVJT`X<!h3CRLoF5ZKT=NTBMEBtcEBQ(J5wUeFj}n9@8de*>in)j5?>lA@;@TB2XovUA5Q&Icvf)$$*3(b@E%^*;fu529gG9|U6Ng3_1cP|EN8@%%gdBU>g(Vst$)bVvdJyp?mVe9Un72`MGDp2I9WZY0_eL^Q=F^gnNIe_Xr=+32W0Ls=4V&I}?@EL%+MjmCH(vN|X{tM3#DZ=r-{+dhwsdix75@J#z<Z^+g?qFfSYAoJYlyBQA|254$mN<Xk%smgY$}#AY8Vd^BKCDHN*AYS+&V{G3il!(T2_PE^Xnrn3K@c)GP<5$VgA1@-3iieTA48xJxNZNb#<!I<f<RI`scSEoUn22tnd#b85A}!<LO04W%KD%Dd$YLGak$uwFrdN>?>SLv27m~5he9+RuSsbLtmk(47(Brp&w^fIv{cHC<t;YoHS_uQ-3kHLM{T-Ix?$CCUEtRY^Y_*%&KK_w_em#$N>c-Pxin;fO;^=0Y*|H-PcV>O+|@M!o&f$zyeW-IHt+9rl%^vq*X4Olk*0GYS?3Zu_Ma|#K$jVVzPzx!^>rbwDr-Kfsc67n+S3DzGm(458oekiYYQUWRS-(Jx%ftvL%|86oDAxj7p!&nqrma=ZhW(urVK&DupsQ=;jawf-|>jAEtgzoYp#b5?9b~yyReO^O_B<k#l2F3v*gQ#U_rOPuBn_xCkgeHo=WXB(j6jk+BE@xkr=$5T_t8Yn6kR_A~ZxW4B|BYmodX$hE?OunT^D`fd!1ajTw?IMjM-DYB3&1ceql>hA<8Dqu1XK@yT4-*9#r{#9G*&4>v=r?3}tfx{VlSf_s+TGe<nH`CGsbMDcDt!!?~cM%+$i8+ssQFSH{9~LYRkwm~+580pJl=mKmi0zuQ7jmK%Lo5~?Q0Cb8xe&g5$0}$j2YU!r*gKh;(*~<Vr^evD*hG8sRPu{&hB0>v<<gO3TcyGDdfbd09<?ovbH8Dx{{$D~VPDwnYA|BhT~=H{mZ$qNQkf;SBJ%lIRRrHiZunoBRuEG9H^iGMXh1(y4O`Im57n?%3=BVwC4(dOp{$0}Vle?)Q6HDj@#hZE)ieU=+QKqaB%qpO1gX`10mn{Sh`joiI&2!d$jMN8{Z(8=3CEEHr=#B7TAVn`KHzN5H5W%0u6rkW#)FTO9gpjtDvu6qIE+Tm3WGl2wq*Q`5xBylZ<)B@d%^)09Fq<CGC0fraDVmm7N^3!)q#U1d5}@8OUR)TRFO%*4>zz~Z#L)y9d$7xO_KzXZt9;0sNQj*J2wavbF2|f6p24~&ZY(6HRg6zyUHD5{b_<UDFXw>J<JH*33x|oQNGLd{%XzYezt!b{Cuq`=>jIJZ_rENx9>U5q6z+Z5w`2xlA5D3CIR;hL1UaXvq41b6AnP`WNSWRdzG26p($0-{|bdW;%p61+BW>hHR`8H{>T^2fmhKe)&S$Lz!wfB00t}j3eISrfcZfrj{r$B8f^02gO2HRdQ<MDfc~~klwJf*6VF80XzFBIizg_&&9cY@2_19D-2G^iHFzjC4L8?GAcT$*W3-|~4wxVQUl2`TDtkNx8<wicgNbZdDzJ*7JvnP?zN&D2J03f1DX?;DG&S^+=qWgK8a5aaNyYrqK&;uT6221wd_IX5g*hcb0b->;8{qSCs7MWvz_~}#J2i6x<RypmLd~-XGv7ZSGuwnXq<`qV(6w?T?0_0dN`(Wsk_*j(POVW-X8@`KOi?;T_ho35DTEi2D7#(7nHd`iXBltjWtEz5{c~fb8i4#GQIs<%6dNEdAPs1$df0$O`noPQ8j^*Eb6mip9r(VYLElu<SzwXpao4A|(KQyuR3+a=Ni-X7^*U;rL5x}2KllVI$JQ_pRwBu*#g-(F@L35Z{()5V0(}PJ=2nA-B<ypOr~0u31QuI@Z|=Oe{d7o=AzwVMwmoRUHz6hLF;Pi5MK%Qu&3%bdlBnJivy_p?CDodFqp7&Ywc%lmOwqWIQ%WEXZ1NPz%vD!Okn-g=f!Yw-TyygiP8hZ7cVN9X)hQ`Xj-yqH(OZ><J4*tH%DQ#><)>1lSG96nH47nPzzE|6gf2+ZmL&1O@3ED(MO#EbuU%beZGsL>g4A-{k)<dN{V!?=DrGWKS}om<S_at?IG(Law=e<pHo)pIV$9)UqzMR7rxnr68*$?p_T=@MXGp{<6?u*ONsRI^u|~KUsN6?D<aQBZO|fn>%Nxph%X{ZQX$#d1rsmO;L@5#}ps!AHT*tkyvzBTK$U_#&7KM@X#iwTBpb6m?ES)ih1kBeAVEU1l8CUVMx}``>h=WW1le}6r(o+$5Ox9!A`hSyB=RY0LA0_$^0roI46p#??4eGsKa9?JVkWRH!WV8v9$p9sz-t)JJS8SHCLnQB0p+y=H&{gV?wo<CJ+KcJB#~=Y&T&dA1K_<H_HzYmNN;k-HM(jd0txWw*XUTn;Z_a15Z9QLU7rgOVe-mH`=ldkC!DO`;176mxh_9kJFSbS^&lTp2yAr=sH~Kf|I%b!jAO-e6r62^I+NL_%B$FiI6oRH2|D<|%7)(okvHIZ1g2XnL5riNcJWQ<;XgTIpaqvDIAKbZz>DNwwFYSYrGIuTP@TFkgs#7v%ZO*#HHvZpOFIU1GbO1JbDV;FUB$gAG&2u603B|y=$g72$wRKGP=5&FN$Ims2cd76Kr_`&Z?3d7p9^0;Mm$Gs&^X^oMr2X`+LiVp@*n-km9GSr2B8=B2ov$=#yATI*+pzC&D$lQL6TZBNM}<$hpVgF5kX$Awq$ywWQVPMUxLHe;9gMKR^5ii&zvLAQ71MvVBuIb>K-$O|G=J=CR*q&X`1R*MZvGen6O_IG#VpsOXf%McPq7Ii0OA@R>eR%jo*TcCq2z=0VOl7NU;*jFZT>V@AS`gP%6h+4fn&=FS#S8lSr~ZfN3awr_ouI#Kg!ZwxZ+@+H-)PD_wY^moBMOk>tC&L28A`|O)#8EMCrGDf1gMi92jTKxWAqWDFhjj{KAx%h5sTEd*UdtHuXdc4NyHbFS4WCioHhiZfCM`oSNa^Ai}~eW*i!gHvHV_*ngNQ!`DxceJ4NlR7Va-!;x)b`SzEpnqfB@gm9<lryv4ge_Lg(@E%53bHHR%tQO8lv=z#$vx0aTR5MhxotbW@#xX)~K7_6=!HI=cr@uTYS_QupgvTG|)0qtk=4tb6085C_gV*k+T<g0XMW-83ivo)=Sygw&Vjn)Ef`!);DH>?F+QBq^MYrppS=i!TA+@m7QlDBi_nmip2V^lm+5g&XcRmLYfWa`-`*5X>5G7b)zRMibZOun8M#9`hTJLq<W&dm2v$VjvD+os`wQhz;Y8Y)wgBj47&Ml`8_|kti9w9(<6to891CZ>@A_#cDg00OTMLBvPWY@J|l&WN*VaptWdz!2<qQ**m`l0=7O>J#USCaW6!}3`g&=m);Lr$k3and!ayc5Lb|GS^@Y|tM19_dvJB2@vY@z)CbAUmSBb%afK8;SblgiVHGB#{#TzX8wM=0u%rk0>UExd0{0oDg6*dX}ytfo&2VY^0czW{h4X5#oNGhyYZ=nT^QzG0FD+9uMaMz!6Y0J&+!?x)9xQrB&SBkX;~Ta9!3XSmpmlK|k09;J#d)Qiu8Q5&mnd(mI(@cNQ7CjhO;f6x!4kSUf1qiQh9`H)W9(G!1O)xyJht8j8*G1lWV?AbxF5psS|e2TZ68QNEkRjP|4<GP)q6&hsVbKJuM}h0e|-=~{qhF)d5hZyX%MF(!78%xhj@eflcZnSyU_JpxnoZnU|3smiGQ>t|qD*GFEU;}B`0L|Xn6M(vEOc`C17fL<Ty*YQU2(CS$xwZ7o-pox86D^b3~4;y%+>@{m91)Irjlwkw@f<JXB`Pi}?=!&Dl5zK#@B7kSAC#WZ87Ue+{4P&-lNTm^+9Z9noN-;(S29(7-AEp$5u}RO1gX;(RWO_)26;8_{JJphUgR~;i8g`%+LGqKEiNPZ*xLBDE>CZ(lu*-?ZcE|3$!3sBK2kVJ3B#C>CdjaUwqu{!-T&n{Qe6>lnUCPBUCaJr7@TG>MBiDU^R(B)kC>)BwVeZYV>s}kmB;HHd#p{)mZxywn8Tc96t#3e$<Jv?jV$|;~y1!|Vc#<Q2GaC-WUqD7BPAP1=LnoV9b&**(|0B!=8yER#wS-9XC<bEE0$6sSX$k(+A#D1PTE2Ehv>WouC!g}xmfe&9p3_y0hqpwXe)?oC(VxqBCs}dJUlZ|>ae+lU-8=1<hxq;jtUww_5Q88baxhX-^?C^ZB?I`5(gXh`>Hz+y0y(f7c7g%P&hW0NXCDJX3->$<6?d4<+q+n#0q|xRt9e}{_j4#UN$RFYJ5A<DByyfCBj228vgJTOfYTQmReq^W4k{EA-VU3{rQftmj6xe~1OHu=7ef&&3;+((25VnNyk`p7TW@yx@>2szy9_@>MHF&K8?(#9COMBtI`&8AjMlawjBx5&33dH5K6{C@(QDBLkEsNq^oU2oKzb@MiSh_)%KkUzZ^xPkkk$r->N?2fA1EQmofkhR7b~xaV`#vFUNYa6uuvnUvI~yTUq#RnQimD>vrDH)|E2^Y7Ki=<SQClvlq+p#<Qwt!Ex;8zVxa{XI!J<T`71Jl|63~y`k{ICAY8WY@-QIJ4d@rjmD^IPT+?Hgh6ehqVEwd3{$G%j%LFWVnu{q;!nvjULsAe*vjf!jz_aqDnwlPDvx+D`Gs6vG2_{~85k7ls@XB_w4XEZsUr^{v^Wb$KiXfTtr514K1u`!FWswZ~z~{jdPSZSLuE2h4;CJ&9`_mt`^YW%J5&pY3>b{T^8%0>;Q|tIGC~-NtTLzle!ZiL-RI1)^IG`x9%^Go$Tj<>BC(zrAMR6*Pj;|XEi<wjna2%I5r<w8uyyT|7MQ8da@zRnjAwIIS%<H`Haq{`!b11eaw&1iM8c|e-ZG04jx~TDgA%b*?75zao80pHvIB&l+8SD=Qz`JA70~`QwhhOXfZgA;qb)T{!O!d&u{cT+)G2%0oF#)tVYWh<9JFn-5^@WAqsPUQ~G|mL;yLl-PfTr?0Qc1p?Nu+V0VWvvolS4!~2dUuI(aPXIZCDrF(eTzH=v8>aq$e2N(yU4wf#}^-(Zw%oKZKCOS%HRgoD5b`NrK2*XoT;5vu`w`%ifKxZ-of}c2+%WyOudZzXz-r2FVzKM^y+q%iCefW3XJ56H7FzY=DY^&S$OsH|NHFQKnHM?)ifvNToSWvq8aVjHVDCdYQG!SV4~<GYo3f(iyOEq{TiLX5^dYVf%|*d6@UT#2hachA2$#f{?hDxb)51|Mtaf0X7wds51HgJ_b(;G71qK+CNkTl*EHEc9=g#y@wF3&T)&#ottFV$9GT;uLt59^^;7>r_6&1MVn<--pKcxVC!Wpp~4yq{Q*tBWv&hXZV}r4KXWE(;>=&Tog#6nzyi9KN~lr9$#*t81&}>{pGeHaVR1Nuun3%29&(gI`{z$Q#{}Vg`AWpAp0RFDb?P-dm#i75exY_CHi$N*NVz6_vC!$wV5OMdyp&Xrm2D+RiZs{lKg<Ds*r0mdT@g|yADCNmK?;L|@_!~`q}R{xT!N$eE9xh!2?C~;58EDAc0_LQn)uEp1KM>Ume-!eyGb^i?n{8BnD$>T@elzZMO#2jJlU8EBspI=ZRtDwWDeU{y_A2IG(>|QCtw%fAx^?$@bU0})_AQttwnCV(lbc|LWR<)7iatrdz>23op`MnopQZ?Gups~Q#C<{sG1X&>Ze;c5X=(OZ##`F6P;{H%TT=6`@B?mTkJmD{>}^?%HSJz51t0SukQmeuOkdCmgiY_aJ{4RA`F9wW%}Qp7oU8&OJ6s1YS22Wd4>0rm9?pV>V%%Klq0<))`clHjz7qCjiR#(=-%Kj?yibWYZc=xEuDRim)UnVdU5o8X~pl7rV10{A*w6(!VI5<Q>_tyz!C^wkS2a?W5o~o&4&_=f$91NcqQnuA>ghq6s%V#X=1)9zF`1<Z7WeBf4xfwbJJIH(r3s#^xtj&DD95^?upZ<f!7<QC(Rs(wW@}v^tFd`@cr1g`J?!otgegODda}bfQN||8_`~AuJXipKD2i%RByu1L=`iHj_dA)&3N%YnX9KUv8*J>u^>5hnOxm2-@qd{CxxhAw`{UBYj2=kC|7G(C`!noYEf9k*5Sar2>kmY_TRVchh7*M6ho`Xv#ZC5R9&!bV^#dat`~4PUh-in5O^DJH44}l5hc<t+W5?eZ=8QHE-x9KPC9gsyrv@ie*5k<<dZvyW+*sZ!nUY%^M`^Ql{jA3)<=bCe2{HG3`utN+2muqMM^8ORus@X8;kmv^0vaoBeq(oOFZ)lov-PO@TF&s`*diwkb*kyH@(#Li}<}kceIz1)x>EdOlKOx>Y?u_ooPp6a-OG|Dt1$Su&^XdNu@t+k7uKf6F32;AwNZQBwr{8VR(QKc~i6-OI2IAs5zibTZ^A2GaRt0F`%~{fA1JiFfL`9LEhkj_E=+)qSiSU*iVmyd=?-DbuIE53~y1lOD&`9QI{F@*uKsaMp@HA^djhu>_Qcd|0!dV*)Grx0V1j?h>P6)Jt6P($bsb1;9G=Km-5d%)kN$Ba@Vr5`#R#$({3u=oLd(6-C9)rH6A`=l8VZBF4m+qIZi;ZF{GYX+DYNI2b4(|Pv0hBuv_6{+lUVP-#>e_0{c+IY!h9uHx|E#Z`INja$bht2n{~7&8R~@zKnP?t%2<h#7mH}b`iD1EaY6f{wUO%2ht}&DlLup9eRrp0uipHzRcgGxhVK>o{x^eB)ic**Q_trS>H=HG>1{%E5pTO;99SrJ75gv;v{~-*``x_lKW2B;$QdK)2!~Vx@UiunpW9bi4bMzM3-`7bL(1dr${q&>t5)<fGg~8tpPd<VI?M&+5WGq=1TO4fq8b62sI&`sRRk}BQG@|20tSdk{R%rqcYjfAZoSyY!AteQf{fFh{I&b2YFkd);9a3TXWgaHWaA%pQ&GWsetFiXP3Ln>JHv(G<5^)J2qKr!zl=*Dw+Z}pA(c@Yv+bUj0A>FK6La;>|nSQ%>je#0)7*WMuv7iMYiSa<{BFHtj-(3GvTT+uW+{BpNyf5?frHzkDs*Z`jV3<`a>YI_?g_l@2^?y5jOIMQ0TQaZNT=T=zu#AQBW8P0YId#h^S&X0JW??6OIgiz@cJHcTRk11zPEK9y%6MD2H%rYo-Bq2bzGl4~q**Yzn6Hx4~RG>Mv8OS{d!JtWc4KljyTl4#(-PO!Xx6W=9T_&#V+Opw~wXZLf5A#rIG~u{FgVNl}6@LLN%?trz*hlQOSik%IED;ZIPbeCq32oon+rI_SVnf(n@5{S>pL>^{`nLAjL)Y-j_6j)<G9zKulRPWyP9v<aBsNFB;>Kbq`<gkfS(6glj^Wf9Jcr(iEeA;^7xNCD((;fAAqblAWif3Vk)C4<v#xU#%jUqQCr6f6R9Dvm%FQHs_P)vAa#1X>USu1qFe)>l_d3mu=@W(r3<RxU*g=b+>US)RHyF1=(?$Ys<6E{|SjrL2NAq|6E)<3xued*_5xK8n%brkbMy`AQ>p6}AkRojvV8^E#;83l(oSHApgw4sRfGYAIWHMlpZO+ERYDgZLTnRl^3GS*J$)oeod?scmsgA<31Y<q?rq56Wr#?i(`;@(BF3g^D4j%tc)B=Iiqs3qTt?Rxm$eQ%;ya64pD+Qb>!Z%3>Kw4<eT^AnJ@^Pv{YmwPSXZIYoAV9D|m1An4yRBkNogWEWDIn^D?SzvesjguApkLDVw!mQ>mCr_584C%xX1?ac(tg=R{CWz63P4HVKVI_+c9e3=50yzyw!xTJrvL}uzeN5xv2_cuIVASx5}fMuDH*T3h<ta#$kL@%dgU2=w_qaCEQY?Pm3!oyR{#mLEs_)RX787p1B7+eauKMoT_kLA*#kl%G00SMND62lD=iGhgW3L0ym*eNp)2HMTlWI-Wl1r^i+D@{UsoWx23nU~?#!UkbLyuH{YqMJQ<i-)Y7*W=4*&Altu`8p_|4P|SOOzB7-(V(EHcBs3zw|Dz#eAXc1fpv1U@fIP=H~!5U!e?2j*>8f?5Ouqp{`qJfck^X}5S{uSf9b2Y>%o@!-R<|VG~s<ah)na1>5Lu^rXslg|Lq^7<u*cXqJ9iD4H~S1Kvnd~tuwKK?KRZUE5-haINLezEX;Bp>c<`>Bhf5_Zo*NlLi}%o<?&!^omzp98@-BFZj+@8l4fxLOi1>IWI(WXzKSQlzg#|Pu<<s|st#spz0Qt02Q}2$7v-AmKegvqrC`iS6di!mX7U*>=Fr>h)v?MIZ%$N~56u@2z92$McAa9eC_sYC&s=hs7^wqN0Q6u)nIbGj?Wf=vwj~P@XQ>Yyt_qo{VAZxB6aoMnKxN`jQ0XrTueE&zZ(GhRnxdtR3N3ey%ak9>dCS{&*eQg^0EjXky!2ktLOlSnKCa%KzNP#!Ftw|Seu+EdJS60gqok;K#gQK&85{<%?7)b1QEynHHnj0KPubelrpC%qyf2VWlT;+4j38Psr}BCUb;S#K5}8oEXb+~1^_<FafIQw&r>~CXj>*hPH--_sCo1`n1^n(#Q7kLLb`)Dg)nCcpN@)j^Z3NYJxZ5BQoqdkzX*VoI>0~Q`RzMr{KLWjl;JK)w#1kK(vjA6q14;y!(hLHc7M8xxwoPOfbuv23$Nl%=nOIFFJbr~kZ4vaOc?!d#4SHwsu(AEDAF(Cb`e=dqE^TbbYds_|PZk*edEjz2mLO+a1HRX0$vu`2t#PW|PfeKNSFg}39by~Kp3i8|AU`Do<$TcA!Fx3C_e~ox8A7mF;(ZO?kClDw<m*dHqM@--iQK5B<Gz_r`J?E_+tz7vQ?W@F+cDWA#~E}J-fxJZ_GQn@E@bhLhb+uf9^v3765SsiTr>dP_Q0Io5%4->G}D_yzQujR@@~i=wI$Yp(RRVfKAM8ZwC#^|q=TQ<lcmaB`LTWnt8^>n{7feRF%LOvX|t392*tapOHRPpHkR!Fc12QFeu(a@o-ewkojm@J2uPM(C@)SBF*{9oGh^v~HH8UZaE93gbp0>9%RC1M=k9?Pk*DqW=ObMNnQ|QVp}<2qdN{4g5Siw@M%&K3*aXhY6?=vv4Qx|?XcXCx-IuR$z~lU)TxmY`TT|AFCl2ZCMcm*P)}_7aiXGzsk_#80eH!pN&ijLwbxwCa^He!#p$m7Z5is4fi#})NM?bxku^k7f(75*q-a*4fX6a34hSxYGXEZ7IW)ji=F)Dl+7u#rbKWW1@K8LXv%(%)ziF)d$roo$4U09_7F-v85eRk!Ra8_-W-V)l+U2xdTYW^?T9`F=({htE*!j47H$5Q8E_c;#gL92kt6D3okyXpp|u?Mw8g#s4z>o+bjS8i_XbOZmwB<U}$8`SQbp!c&>k1l}64B#^mW4%mqq>!Z+&3J1<WqNcV!ROm>HQc$yF7<VSW>7@qG5`r&n?#tKba8xd_2}Rh)#mzXr40{d>-ZLUD-XsMQq`uke7p7JZ|8{RF3~O>5YDt*cLXPgvfvkMyAN)~sQf4EoG`^exWqfl;?_s8q=5(+o*Oc6bsJ+APTiV%)*9rC`<#bxo9c9Zt%^CSWM^}PKQgGv%uXJH?4aZ_C}Ia?5C+yz&rvh>S5`s(<|S65L)7k#pwH%uJ1+3|ba58+zjJyfJAaQjKS`HQA0e@%b_l-?ZUzQ5=*6qa<xfwgd%k>eyJ{tVirRjB<m94vB(pFi7IpublvpD@<qxJ#jfeo`s<mxG|EQslJ_lhuHJoMP#lxmX_wmpq6a(0->g}{D39NA*!<{#?{g;CJC=~u{A#g7!sFv24Y#pecrDwSc1h%s6yA^#YiQ64a;6GV3cjFmZ%O!y(tzZa!1kNTxJ9S)4$<KvrYO+g-SHe<k%A#e3lz}iN<k-%O+TqDfNDx~rZDzQ7ftYpao4_=F;CC>lMJVeb7KvWaJ$(U0_$XA$r$^^U?J{55`2SV!lG9RVMWcHGaz!X@AI$ac+3#p+C<Q>{6t^Lm5?YS>=N?1pa<vGX+wT0>lqAVgYnNwEQkTcNzX~u6P|9qK9+DPS_=n^=L=Dzx9?GP^+s5=yOUuiHt;2aiT0gi{pLCig_~n!%V)|}epd07%SDJXWbV8eeZIq`QpCaf)e1X-QZVh2@M%<=ffP=bA3Rd=}EG0fB*!(j6?qbCDat&W0VF?$pP7{W297Hb*sS~!lY~}{=PoC1$9%^G2@dHlxo*vRPb!0;eiMTWo#76;&c61XiAdi{@089Yjcz^mIKl@KONNvN<{M2s<!QDjcNac!%h)C_RckSQv0svW5pa>!XI{_mB`tm`A97`R2(qzXL2brA77K~>Y7|&2UDJqZU-VMr0mQ)RWCZ>`cUe?=i)68*BG-C(pY%647FcTRpOne{21~o-b$iZxAyYaWP^{sk_ntttcrbhob9XZZ(wEtLNi_(?V1bRDp_1MF}Q%Wi3q)Hk60k_6cU1TI)nSMz`sLBk$Tx3MiH_8DPo%K0l4d%v4#yHXWsG){Tljde(Jb%s-Mb7qk(<CDFILG1hs!b0`-)Itw{IQR7whgtdQ@Y=g;qlAo*=MM{iYmi`kD+wg$%t$nhOBC8ZTb3+|E5VhZwj@;v`l=P!Mm8K;Up}+v}$H#ZGNR=yHA_fL0zZJX-i$l`&3cAteee0UoPZiE^S?E!{S);gIfK2{|>rrfMDt+_4<CGCJX3V2dT<ZHYY#Z)3q~`o9)MQJ}T(QRC|a&vM){MNX&A;B9SJjbU{g?gi*Cs+l+*|@TkTznlhNF+rP{`J2DY=o_Mnh1g{;ZA8#K;jnN&eYNUzD%gg-G*<IY%%-1wdJFiXDSiQ-}c^G<7dlb1yUsoM}o!w0vg_b$>y>nVS|IItE-Hs5aQuho8r*X%1sL~}tASO(hFd=EM;6yMQi;4=1ij`OZ2{1<%>pCcuWmzIDiwcOcsJO5|H3WnZaaJV4q=*1XBrP5RA}*rH#fE^k5hju#A{!AVbwEJC;Xo*G9@#nDvE{ZRLjg@pyo(koigMs_G2(rV?HZHqYi(pSA}|}#Dc8M3Shx&WzC>U)C=icQ!Ra8><&i6+W=_V}zTle4RB@l@2Wu^fxL|1uA{0kds1^n-RI^aHVEOn+Eq57AX`963ai2K*9*Tw040AEhYie_Ud%Ib)TU=~>uIcZ;-Oi00eQ{yhSR4VVk45REp~g729g5lJ!dxJJERqKo?PJ699_P_*W{re4nLBsOj!>ES&z!q+qGNZnXWQkxS*NPU>oe<Zn9ZG()<|dH&6qjIPzh*YaF&n-vo%P<C3%qFbQ8T}%f;Q*sWeybVzRe0RiK8-J!SKEK65i2`%a9RUNxK9J9NMRS2k^xs?w;9Av05tUfF_(t`g^~O7CZn`lm9-l3S+F=++gLDhx*g3S1G7me`j~eCX%e+{jam2?wWKcy^J`jyS%%6q+sL%=_EVk}8vstbb!rovaI_SIHntx!H;9t;)4)4fS&;Jr`TDcfN9JH!^*@iOqIlH{7iH<V#;fe!z&Eo2lgEN`AJx3q8#-E{xe}n{hcYqo*}x?rjYhKCF~Nf49^qAS(#wLHY0?DNQOcE7R`9p*R@UF~I=<1{{i+58<Y8m~db=7{<ZYyp*zKZmr)dG}u=N1wtv;sCCXUhcN2oQkSMGb>|{mn9|I)mqat=p7C=o|7+tH+NastRS<zos$O;}WTqq<C`dd?0mDb30*Th$M36ts5cHs@*)Wr-jP~@Xp={1%qc$-~o2mnLI$dN$UT^BlvV3+rKk~Lq>ZSzYW0hWOCSzxcxty~vd^})QJ`@;9nQHh>W0oPPDVzQIAO|^*J{>&@Y5eHm)ht%7wqPy1G>auyjvlB)_DeP^5_BXZVE_;ejY_1^a6BB8&q}8G0mOj`QOVE*3FC#JEQB-^$#9ed3@Cz-p_v&WX(0hiua^LzSnHTa(~)*WA+;hx9Bxcs%Bu;I{6i2hynY{s1hJ`U^dN@P2=6)dl~Ut=My4s*V&p;yBgw|0V0+A9W$jHl-g!@H*&EF0$Ap7n!?Ac)-i)6EhdLW&oljbkA-=EJs9lt?j`YrAhroJRwW!d`2}z~-pX>RqfhXR4#M%;<u&uqNlFo(#Xw|2RDLHLYL$0+iMl+Jp9U(y5yrof*Hyk`;&@F#tHn|yv>RcASG>;=u0BS)uu+Go*KMx=>lS}XVJI`;pFQa%O*hv9BdIKNB4BC??D++ux?fh_)8si0MbS`*M_H6_8RdCt;nWkmMY#jD76@EV0UY(j2wimsNZHgts0Q_ud!g^$|UbrCsm*3ECEz>Rtl*SpdLbg|GrC?kae3I=?ucb&;d!GZ@p7C-oXHneL$M#ptSc0yyJ$IV>fg#v$Gmsd7$v=~Eshn_VrdVYqO|7hcWLZ(^i)>ay9CCv(OAUmikqly#vU#}noJ{EMAT~QIG!}ARZsY-`J8@&_4wimPofJdK=OFNkxb^4p@k)4cU{{ox?I3$QXFG9nPy=W<+8Z?W>xXcsATH3ZJ@o4xKwnFXKZ<N3;4x-*vi<R?Et@v@Mk3~J?eg46g5axllJ(A%C=Z*qu)5$qY^W8oo3;3;d=7>1a_GNSbsyz6;M&_VwSC*|tyt)*_X!Lf!{!eHyN%eKf*KVre8=gLrEXU&ZXAo)(of4<|2oFq?8KJp=*`Q$EDWg;I|x>JEsD0Kio?l<T?Tt~fCuqX^fbITT9)agKT4z~12&^Tga~ec<_D>kGPtP0S0<1e)R?+qK4_-N+^JD>v9V~soBOe+1-W!mm3|GHIgk%LFxyR%$>!nd0f7V!To$0$DsLfKSpD11Jboc+&)0bY@w@lEnr&MFsoh@v4|<c3KCQ3;L9I$eQDv6$Fqim`;55l;gcL6~e<;UTv}b!p1HgUn|9C>cYEsBE+0Q_R_NwQexN=o&aFEFtSHpptaAFcI2d&80a*-M(tDH34K{B44d=4pK$9q1Jik>Lwx!BDY5U)=juQ{1>?-u0XWRb>Unv+eb%A{BB$i0#b2Q47ahxt=_*X>x5R0El}9rU+rg2(GBQ9>CQ+2qT}dR2)4K69FOeRfXaWD$ymF2b0$0};bx*3}6Oa}(!Dp=WUzdAe|pV^Ru|MzcIo<+%$TRld+wNWhDyt0qa)C+;BtB&Sh#=yCxPl2tq!x6ydt&-w-_CG&VG{>$R-7~_Uedn4pHsQ^Uz)5o18{I91Nr)SeQX9{HCq4mi+LMQzeS6I2-IeSsSz~s>WdInf~Nf~pyGq_K<33iK6RhW$ts2Zpp@aoH>dX{hU>Js|lY>tYnJ&|U-;B0!8Wz??3Q&DV0v*)9cPzI@*av{nG4{5Oy=XJitspJZ0*aeGNYP*cn=t>bq<NC3!Uv#U0a44zwlv4!HcA!7`qc9yXSmD+~PtxSg*bbsiazFB+j~yPC!MHT@5!`z%A2?Us7JzDS5W+xp{GxmufoZ7E?;sGafryDCz_u&-B`5=kMpG~qo0?Ba^_&DnD>;vPIxKqWRvpI2YYy}b_3m3RtVLYvA-DED3II@a(q9B;x1GDQ6#Xbv0d{m~DeCrX;6cD#U3HXcq#!jlQl`6ED6kdDNardss5N7M?&Pnzp1#0o^9uLKJ@2?SB?Tz9y*##*vc3pS&*%MrDw&kLqa**HKzNRUhHAk|QN?l5fY9%pbSq9^p00U`Z9%jJdpAY((@BMCR2g0Y0V9Y&%DW-AE0mo)f*}Opx3S~OKEsXeBpPgCG1<uicBVq36VOBMOaX6&E}$mBK+h~>7hwb<@#)7aoeWXI1+il-X%N)ZOweEL6Z3Z3>cSP;$~VX^C=F$qyDTk}N|G>Oc9*R2kWc{B*qM?NaM~z*fUv924+EB=8C!qC?97KWrUHK6{kD{PzM{!KOB+D{b~dV}PrFD3u&jsJzKN3OV1y@v^dj!jLqV>Gd5RIKlTDMJu>D}2wx4GJ$V7;~fHP&hw?^O4iVK2_H`!j<?az3jYlE}b7vb4FMh@Fi?q3Px>gqA~#+PR!aQislnmv4{oxILy&v+4!HPZW(H<BXUP}-zFf~U7zZq>wk5nah?1HCEh%eD2GV2nQ*T>H;4@Q?ZxxBf$_g#BY82$#zIZ`qeDkiw;>ZV=aZ0D7rFrt<em&c4k=uwps?mENN9_GFBnbMu?EL5KS50fG#I|Lb=i^)tZh{@!3X)T5@Nn&D;15We->#9LO@P)}f(MU_h(a!42|^u9URKuJDaGu^m)o&aX3*9fR+5LP`9Va&jGZBGGp0Na4EbN>+Q1K?Tm9fDqqLseo+WS)XCcjVVh1dA!J6ulkBlNA}0T^fn&CjXa&f;PT%xtJYg6=7Oy49(2ciiC;?MZ7?RJN4H+Q<sO><PE^Ma>UWXb`SS+xLB^x;5!9pW7a%{PpzWlH6)SCM3QD+@$RA(I+%@#YzWjk%mSf$%M=RD2C>XM2#IKBM;x<Ft02a`@gnrKqioMYgic#@UZw4`+Tm_73$RQI_^t2Nh<*VgEC<&!d3+Dgm3-zjj>->ze7A=_ESLEzh#+^LK-8D?PJ-XLL-L)LTQPJ89TJrTTI2b~?d}-pbI0pJMA<pHs0wJ9T)dmybQtjF+)wlYzo6NR@W?zIF1|P~9yifBU$96`BF#*G)QQyTWjRu2z*`<CJNQX+-9<|h!Z=l&%U{pK|0AcFa7_x~M2tE>NtCTsRDQqgbQt1DL^yb}vW}M_)4{%%c@c=<pTN4epdpZi@;~Y$(tHT3T&~3}E`|0*MMO1i|9b9~H}N~YEYT!{`;M-EB>^Ytel=fvSwZ3?W>7|IFV|8$7B~ce_qMm_{<5e(ykY{8%YAVrkQMup{f!oKcm0&fTt1d>Sq-+vL%_Oa=arZ8BPUAGSuVf`u?ZnsL4vzBVk5_i8{g=#VjSK__x1u4CLz-?bMJ3hXa*Zp2T+N9p^GF?(3+N3f#k4cEM7IM4`#;t5aCWBBFCN_i}ZEi=MK2i=xxD$h+faEZ~Cd1Rt*f-5k?}Fe6>Cth!!{GP{=i#k1MNQ;`NLNMBcon`s|3mv&w6S@~gB1*u)T7{VgzRr~K+6!5F1!<UuJOuK}$d8RSc+=i@{q=yY=rdec|dH%AHhQ8=h{cgFaPB~w5+P_@>0DjtbnDIRHSv<Z`aM1B+~GA;OyA!@^WH?sl*2Ca5Lc<Qq&#0D@zCgho>2_@t}jaiSPK&Fg}@eT`jnY4SP-#Zx0)&mv57Q+>O|DOEvmLV$v|IJQBFHNwFr|t#SC;8Guo8PB_qSvvP;RHpNzg1`o)nt09ZfD?ksh%0gL^o$DKX;iDSLJfKINF6`EVK?Vfp{o;BqI8TpiCqIX3i+iQ?Y2eBSXy~&1B`7#XpO?Dz|YNL~sLP=~hZ&`s|p!k@>&hQ#L<6t<f$Ic54(#(z$V%7oVc$yoBe1WW1O0-k&kmxy$uiwy!7DeM4Ei0$yUTc!My4J;Mbqdv;*2H6Fjc@Avp~ShTFlq=COPlK9${!|4~@3kT}qhz2lzaYSobNM_ND`ylMYDoHssq2CI7PoFQM9NtbH2XaL2zFPnH9aN`Smi@0Wp)%hW`tsflvx83&s9}-lkyY$?g6_C}I3L9-E@~A^0GI_T;%z?mRU<&C=iCp{F2Zp?FoU~FiVM*ajApkXZz#=JXrZG$X*ckjGv?ZplZPdOMSVTU{40>t=$y(_4n7#f6<J;e!-LxLqN_oqn@jCu$w@nUE*hh-C@nm|#DC~yDlC4@q0K%hAC3Sr<@Wz-0}cTaL-1}c)yO0JDQwW0*lNNc%k^lTZ4mkV-{e=2l1&L)1`z!lx2BwK3*m;Rb~=_23Eu*wo|4E+b<8Ki-Grj`g_ik_wtdML1l+#?nID$F`HMnWh(O!-970%dqYxT_h9{C6D<b@-O7YjIDCdJw8E&%(-OMo9YM&#Ei>EJ?XSO63JhUvf`v66$TSzff!$nwljNm71s|bK{yuyPa@E0PW9^?URpKGkKh(@w^TH4@inAJ@#@msmNZH<z^7^CkPnQoy6DZ;E6Z22oEMIeL|+vi<E%o-an2-U<SZB_|emEaZaBM;YQ3B@`<d-?Y-L*Qgo^DeG8Zk~flR&jq7DJqTARJTOH_w6YNB0aS?=d;2i6IGNw>OF?JYXgv?X*{JO6eY)wt?p%hvvP9%Hl8x?=QP{s<NF7D@4|BLLul+aN@}&F`r5w>yV@+-85hHtg|NWQadhXPR39DA`XG6!F~G!#$Jsd-7iY#nyOkwBwfTBFhEhi;VwDS&pdEBdSTKjjRk)$|F`ESignc%}3Z`SlWx-H3>?OH>{Fa*akR4guD+&y2jMjma;%-1xjIvbI#4RS;b0*7@!5YN5B)CS3JK%Og0%5(iD!f8*)ScOuuszt1^sUoC945ZmbyaRYq&N+sj=9b68;<sZyL`dyS$!iqaKhM0DFS0HR}~y4hYWlS@J?<V$Z6D3$W^;anFBkb$5m7b3ZRHXJcmddrq*CUB}`^ks3KlWAHvj<H0gGT)$@42ot3#K+>z*3o*>3wh*s|!*`<wEH9Vwte}Ya9-H^qqXbGY(239`ZYMR@MCV)mvM9k`moy=Suyko?dmPAIGm*bM{oD)Qo6cajNtKn?bAY4X>FaM<MpncOvfYW{Vj0<An+i1aYOd-OVeQ35O$*iay2jWptembD_5UK60fy?G=T6~pU=p2`_ABvdUJ=^5lWPPhk7?+ny$wJzn8!3Jw@=4~(mJ}D#u*0XBh9M>$_$FO@R{qP&_toOS{dx7I%kD7jGY_C=@)0v8al8SpQ*2FSC+2$re#vP>uQ6iwX7sk`R<baMYgxM0Bv4IQ@mWGMqTi}JAv*Qlh&|<{^>a4#kcPM~uw#@C30c^X2y;k~+<bIM&5DpIHPW~phSRk9AT>l95x$YY%ERII-3(Hu-qKv9qKrjt*Q=$}Y@J^Ad?4jN)R1YfGa)lktnT`&c?4TZ1?<qS^NOJNxRo;_e_`M2@jc#b4OK@=@$w-QiBSPtJS2-&s&0I*=EnYuGLfjMvUn7+%%ZGj0vMn2J@uu-6RlgJre<0cfk+CHBt&h1+&h}56&}qQ9(gE}=#Ztu{|>Zq!NyqNMFTUE4rEIKL->tXOhaf<t@U*y_%mmIMy&|}+?5NVJtbw@NR0W0*jx%;EQmi;u#p%WTInhy9LM7!?l_y;$&XiE`Y}H(m6E=n6PK7u9V3R4QlZm-;7eQ{K)rq7otTJd)AE%BR8X{$e<k)&P$orP%`J2Z>Ho>VdGpY`;1w|CWPv4%f~7}ph`l^bX1++ZXGAxYfwY>4HegDH(yi#5e=rbdTZF}qOn0k#e-XdQJM8uSaMFfv=w|@djD*KRGnuq+qYcWt!oy?c@VSqM!bAVi4P;a*77S80=qhwEy?K`w{FnHj4<GI4(n1`$>YzbOif1@yjcA$YomVrLF|Y{Vr%4d{YZtF*M|{qmuL@%wP!lGe9u|*<1X&X2c&yd6Xh}K9yR}((J?``zS^`CYNA2bXtQ#nS2cPnF1Ii0j`yAc5u2K!;fGAj1ZbX2%8TvRe)w5zprrS}fRXl~y7?QJ>qBR!>za-jN*7Y~kE)t9-x76nngKfwFE~-1JhF;BdILRS;p$1@jHGZ*I`ih-uUDOX67l<ivVn0xcKn2pkw<?kO;)ei^2BSsR&_;RskNO!84P(tzv!dz-tL2c2C&#9Kzm<IG$A@oD+MF46QuNob&(k-=1mxuFyL>wccnF~Ls43V6zhIaE7f@lt%Y!ATmF}zzBj=8?7YZGq)Rnk#pjL&P2X8Nq1!yu2s3i^{&AHD!&Y2-+**c1XZmJW1E-$_J5ugE`1E7feP)5aI(4{S6rOX!e9Sx7@xTU`}3?)9*06{9rEa<Vn*aC9Ye%1NeE6tF9*fCau>A>y>w2(8c{W%4t)rW9pRab&|K`5+}ty=S#>3rB0OqxoA`(*DC_g)aL0I&jg>@G9H1*`SP*`N}J!vDZ-n@-(Vr7#e;NqFNo{E)<c_E4*WvH3nrT<E<1gy&LCb$R7}DhKU-BnXt~OUxyIPiS_tYX4##x=)b@Y#E9Yj8V3x|G11EGER(cw3j0tDmtU4)0#?svPhZlbfq;uu)-bElL>HXnvKWiHJZ}53DR~J5gHJ}@bEI$d%G&lGg6bWY)S!<i}%1`bdhREFPdA=6JaZSaWk-?tcqNbEUXF@F1)dS;D1q?JQ9j%KKw?ohlM{A`+P=QQY8J<yvXRj;EA0UXvJ)hvFxW9XL;nWUDnhv+NFy;gMKYL>lL{4$-3`AeEhOp6dP*hDUFoyx@}xQ_w8i8lfj-)5rUU~9@|&L9luJYn;=ZxWrGa!!f0wxiP3g5c3QF2T>5~2B7&#Gt+0QR{5Rf1j}o;+j3x5s`BB}fk5gd8DYjSG+1U`64Ns{Q(#(B544VzTgJ7*i4a3T6mC!3|2iQRwJJPQTg{~fMcZ%9pLJYb|x;>?RmhJTW#8`B34H<@fALm>s&{qC?C<wlzYTc}dix3)P1orJasuuOD?>X*E4iyWwMc|F<K~0qP4G?ggUT8mr4M<g_52!e7(~}&y#5;h{7Nf`uu)um(g|iigoi94?aZ4!h{x&Cgi7_yo#%pBS?;VL#GOX8l;4C0P&}%Gu1@io!vpSZ@`dlWW=!x#+LO7@}1z97|o+FCPIJl2F>-45!EAFg<!SHwjU92mY{XnNgTte`Au_jQrHfou}g=(DyL~{niM*n8Ty$9k?W%{@uF$CEY5hcr(Zz>&e-)?f_5`O7X*|@a!I9H+0Qn_S2fC*tItZc&M(%}U{DU(cpEaUA*utsm=&<3fhWYJ%=B7#@d5YbV8{E+OMD_!vliIelLtCD#Ex|X;KMNpn^)fUYUi%#}M93;h5-<T|fE_xgct(N@X{HZp&jTOisf~lO|VGfY@-Uk=alb^cWR8=iDBzi52sh<j*F067U%W4_fhbkxXUJ1)0fp7h{SJmN(Pg-&+F_6<B9EO`1y!MqUkz+cjGums05*0M0#%k~bL#88+7~b&!kT`oB!;m8DMpUF;C?I0Up%@kuB7U;+#JgmWEA>StFP#La<^XBD1q)|fwbN^Vl&y!nKFw;pVLPO8IxRH#wO3Ke=zEkV@+&E-3aw3M#;%aGGDM~zK`KjvPwfRWpNg;`j%2O^PT7PEt&3`O9Z7g>r^VwR6|%-zrYjB*S>GGyS^zCV^-|xJTOsTR9!r{PtJ`+9y|stKH)5PMcj@OtFYNZxM`d-ZH9F$DVV*NeRV=nRWXl=}{h%zP!!yaz9<6mZpie5>U)4ATeBFRDR3>k;N{Z=sJiVrRH!|>Ltty3}%z;Ji_X@jE+2I|sv0IcUsftbO%wuw8Bt@DbJI#E<5iecg6zVAprJTXv`N#bnHpxyCv!2)X08TktWydpc(x-|ysJh^a?puhBVl|t$Hm&&yn2dJ%c^W~wzM|@N)koNnlX1w`-j?7m@<U26vZ@tDe!~Vx_o2O80zy~5mie%8e!3x$FCeb9|4VaR9y%mcHNqZjqYJZR1WzHUN@ac(to}f*)_pl#u^s!pLXXfFXRr{t-?7V=@lS>uB0iPwl2pwNmT8(6K^alhqzSzf<&LEZ%qWa$-OVl=r)mGTjOM#DL22|B^~!t>9;)znd&$dpq9oCT(i*9A&Oq(E(J2naiz}o|y{LxEbXGHVrdkl-6oPn7DLn!SS&`WI?Q2}ztn^ofn+V0sm)YG2rr*i;9x$3_QJQh7-H%4SH=$;LfNJ+6W)ak2CB6d(m=dJkRl%uVpEu?Rp$buA(~<pd_k~0vN-*zi59**F@9A(1DNg7)Qf$AbgwIsgH%=~>9h}`o+Ujo8-H#X^$(a-_;5aEFUTT|fOA|ps<bHqE!y+g_3boCRoCYYD>YKec%>_quPS|w<zBQB<rf=_F7oTlZWHhiV9-%imu7Hyo&VXWL?aSyp;$eQmHc&#9#}-(0;LPP%)a`|M&UZpfgn0Z!mI%6P`~;SW4sj*oNNCsC>a#H|Q=1=>o)j44#9D1*U=p;YkY&U}3=CWwK?jP(LK@Jog^nDg0q0}F_~Z2E`Um_;ab(OGO;~wQcC!^qaB)amTMPfqsyqT|eV~@G6LJ@;bwcOiI)UDa`gHZn6jN76T9y+>9R+}09u5(2-+{t#zNs0++u-^@F#5UHMm^fv@Rx|6kNe)VEK)^a)mDt?M`<4^32JW~z}<ilrB36&-UC=S%Kt$%B{~+C{%hYUaRjqUR;k9VlS*A|GpK%88%JosO}-lu#Lk77-{K`-r~9WX4t`#0&{gc)Q-WUbYB~@)yY!Y*&2OBj<9~i3h>S4blYOlQ^7E0BOmYW6*3EopoF=f4d~cz*?#cEWLTP}36j2AG%Y0WfGeWJbko#W~5FaE9iOT9)JD}6mV47k}h=eFW-{r7E5XpaBQ(Inv;Y;+;6($0oDvrz67JeH}2^VmY2$vwTWmxTEs0|R4BD8<6S75d|R(f%vu5+qrOcdHtZ&+S+@`+h%4vM}QRiixXDv*mqWLD+O3vGF$b)AqzH3Q5~0<w#u-`ZC6L-&byOqX?58D(Se`Kks^?`%e)gI%Lse++JU*En#-%LU*r9iH;KyY80R<T0ok@ujcTqzpg<bF8`yzcbD{Vy=agX&)S?U>ER|?@%yRTgeBo>7~wL!)Y~8xue^KKbcgCU?~m`N(|+^Jm=h8U*{UM`0huNDhKo*JcK5NCD|97>dcD0RWpV^ri7!G5qf|jeprXdmK-eeI5Kv&hN5CYU~b)Kb(>=`z~7nH!c}DmD*FAI8A0;JmB=|@?S8m4gQaS=_wCk{G_1;0JG!|~sx`{TE3>{36Q{|NWFE;nwXAZxSZ`{^JtaeXv(y+62Fd=usCEn!wPI^=Q^TXrvl2G5t|IJnoE<4Tjb4$gei1cyks)1eY(H8<TvthfjsZ5uk<UVh)GKI(ix}<*SRty!>y2a}D>gqzmp{#LKu91y)@L0@DEz~Z&*!i@9=ur-%ZEbhOqU^)4Aw5r)J)*RiLGqFfh(rnI<yBi+XMrd<<M4SbxrasWeHsfT}aF(v<Teu8G-kGuM(O+=Ny|kp>eK<0A!ST*#iv8^HVhn=?d@9N~r#E5&T}wGju~p*65%W$E8Jj5Fw__0MV+BWCP>2#w?RzZjSB9pNqK&y^9~Q#D5bcvi^J^phfZnaw^O<#`W@5?H6=LY>K?dkcNTlbuWzixFijQJ2~2IWDJ36vb($m5IC5WfI;RN0)y%>Q+1%*dpJ*K=?9n^WDoUcseLhG4F<(?;hn~8XB*EVrDwUI8Bv3bG0K5rNW|CIT>5nu1Ker~KsVb_U{$o)D7{j<NOVY!9ba1De<x>D>VHHbt}}avn5Y>6SGZPTrq;a;ep1hyD)K~<#)oz`jiUe3WWzlHqJ}stZ$kVWmb#2`DoteO)PjmhCf0gS+z7d%CHYFVoG{jkw-K*2v3RJLA+nRklvEP2X}Wxw?->n(nWLmQ9`HfMtrKZ0Fpoy0G05O-i}__d#0eMR$6>5m{DvPGX^Bm~*Ate)AhQSe;dZSSZOfDwS?5Fw$qVjRJLJ@1V7}eUMv@D6CsAc`4Vmh0VnRN<a8L3w*r_416|XcVxX<1)UlW6DD}Q0+kVt5Os%^^LWWln>GG(B92|sLwWgZ=QM5vv){IsI&#1r~M*`H`YPn41$7~PnIztS4OX|r`TmkSzH<u>nm@~4$BZh++wxBnN#oHU%QO>w<M|M>7XVXqmLMey7PY|KuHRS_%9_|Z42u8NISOA|Bm!4nc+l*U3<YWU3tA8kV?+jsfOOasGjEJAswzV90BkImVFr^%_4ecv@Z6MBA^G0k<dm-j;3wz|Bln#XOtJf9ym%W);15>UHY3ON)g23pg-EadL3LGq|#<WJjeDq;;~J{6XDHaAzpgafPSUTqM<tTX@u#^C%G4rD(@R3+K?$mkGegMH_;Y#fF?4ea(*c{?&hOx#}`GJp$V)WQpBHu!+S!E4Z#)CAXH-ZLcexXmqZ_YdT-CeVgt+cJZB;ln_zyaU}k4nUq~sbl^B!Mk9To&~)Nu~xCW4r1^Q6vF3D9|1`TJ@h~ouQR-;L~LyW^B*R(4ol@I@bl6Og}&h!Vz7WXBm5eP^*~E;^uDE0zlwBQv<W@X`b1%U_>*(?of~$`Hb`qC&HzvI=@YL8do>_NOBOqTR77m6Q4?la^Y5?WnbXzKLx6iKY>i-;cUvWx&$Ro@>~=ck1)E29j+@XufB{H#MvGdR#i9X329h({Qr>2rxmQ7pAIe?uU^CfZOS{BvXk-dAML8G+t(`^W5~zvhkB^OxE~^7Dd8c%Som<E`!g4Hv6W(g|C3j#Ce7_#~CpQZys}}}w)B0rY8RYYIaM<Q~Et{TVE+^Ok?s&QWqcJhqayDq6E%UGmd^uxb)(D;*?YRe|861JT$U`2bN<Lko@u1&=HUAtO13S+P5GB?4B2MgOid1%0=)s!ehmQj1S=IZ1HSV)WDdK6Z2qCu5JNzhW=whXpAOma`hvgoZAjp`9Q2q+nxVyRu9nq04PSMv=#*Lb57WOa0=>XxjUXqu)ACaUMc95)yI@?{jr2&PlcT;dW;Gg-=I!AQkIl0FOBo`XUm<dcS$VfED1HsX5ELk<E)&vcZFc+p-Z)-tLhe-TpC{e%xcZ;+0+~v8JIP13peR^>+N77OpZ2sEg*FYDO+(X#oZJ!NHp6P=@L3;C6a^tu#)}YRDc?VzwoGK3DYs(jXzkk&(E3}Bki5U>+2us|F%54UV(N1Lm+T&@|iQjO~qlP{!uu3Zxq(jklvkY=65*Lm^E3-hBc5!c0{2#7jJb$Q&!~xE|DuPzubhhpLLB^(}T4O7N;b3koOt1cvJl3<d(BokRc)cJcN~nqkVg;5j==8z{WgWpm1=Ol51^kMBn22J=i_W)|$PEwDDUbl72x*8^5E<=1hL}MJf{^uOVODjapp^68woD#KB~B;FQzHX^*B~Mq;XUVwIdnwGPAI%GHmBHP;Lx)g#&ZCOC;;~j^&3M0`X@OneBIkK!~Vb>aOV5T#2PPcLKnWF_<EHVTv}DejsELrS`SEQRT|v_F%&dx#)e+4en^B&^4MWE4#p3VM;&*{z6PF`#`VzTK`r=L|LsLoq8PBdh1TED83M%zI4TBFbg%!#-Q$W}MU0K3V8^d>29CoT)%ZdN!#MMugUoxF*xb~S9@PEX1N3{9Q-*31`SK_4?1Jmw1H-$lf!R%&Rty}$&s{|%v6&57azq2@I9&rHi(<T<hdyY_8t-Oghcf^yW)_p;^IB5x&;jG^oLTomhN~0-qw#9!=8(L!IEef-#&5y&ySUsnZ#iCOF;g2EnRJ?CG8wjV#&h{%cypJ&F<bE>-4eRHX(&~mptUAHnyX!FqBN-)B=k@weMVYT%K<Q1r8)gQiON;FK)h!~zwg9?2I@M0A?L=O(ewgl(Hi;A$KaM1R}znO=l{Ao0k*#wT}S39P}fLZ09Mnp%ygsSZD)>=`E3>T2LXr*Zvn1Dp;h(J>1WvuD@tqY0&gbW5XM&eLL$w#EoqJiKYq4dTF(#T#hFMTbkIEdBH3}3x50wXFY?7~(poP)R8oO5D1$IJs&$TKn0gpMBDQ5eMZ!V>UpyU7A3Cmq8k6i7v_No(AXi_|Bfw;X_>RDj#4SjGx-U%n5K^#*I}^k1jxaxB1>fc!(I(bRIDd6W<e#Jr7;RRbYz5&J75N>IXM}<$*fVhM9$NBv1zm?xa2tHC9J+#dJTcQ=$l3<}I9a5Q$Af^JPVkQEM{#R?gLadY{KKx+?Q-1?QS}n^Tmc5SvNRx*a{#Qs07VQ;NmN;b@Lhw9W2Ak{$@;bX-a!BefbjpiYHe9J60*g<{H@eiNdbXFVS%Usp#Y!&t4+@AMp@zX_ji9+H<ew{l|<=>2dLAi5jd~T;#}l?FM!dnRxY52=yVD5u%Yz-)$KJQ;|}rPyM7*HvNC_5+mL_)UUQ`d<wY!2smC9M#FW_Ie~VSYp~pv%-FKd%Z9mp{!uK0092^QTEPIIuiiQLXi3n~&gl*<n3mte0Jo#qZ$AIGq47AY4qlGYrGXf2Bu4BAuA+F>3;M&P-E4MW3aZKX`9B9zd7i|}{Ef07)ALuKM54#qLkz;4_6o#ab(u}`qf}s)5b&viSzAjMCtoWVpU8z19ci@6HGFTD5fgUJjAN0{T{G*ht*%hi^h_DqYm7J&k7g60&IToAC3ByPEzw+yoa@2LOGTc?+E&cudWi?2c5Q*IN`GV|<({(j3e$a3Czq9OmKFc`Ixj5u!?bH7?IoQsq6YGv7am^8W8T}+lt<1^H&+Z30E^|4$dqX?zZc4k_{9O+^9W7@cd^4r~o=4NN*7<yRUg;xq*|&_Kxq{EBP1#A)3U0oehB3aPIsadsONh>L2zyF>#4z^;S5f*Hme~XQOv?fI#ePxGF}gU8qu}>}GZ3@uH(xJ){XhkT!q5k2f3m+xKDz5iCxI=8@DE9{1EuG604XjtB`FfN|0xf-C^}T05%N248?s{C#;Y&xOL+6ks#62RT869LMwZ=Zk5?_D@n*uZ3)84=HVkOBMjLuM1j9iTz(}^L3v#xjcQ{ZhM~vNBLD*-GuJ_2DO_m&GV;7}|d0F$$0ZX?hOPM?~fwWgq6E!93MR9bO?%j6uda+y-4L0^+^j2-v*0ilww<<#^B$2)_^g2{~0E|)*4=fdCxgSfpOOs|~E7fjJ+s%~=ERX_^tf&NAXH8H5b1(oLG&~*<iUjgtI7`w{?K@<_MH7%92$4k1VZu0Mh@%-2;u(r4qYyYEBx2g807tO`uK6Bt@*UHZyD=gef#8SA3Yz;E^2+S-p8GM%y^Lx;P^1*d5YPxBL<l79)Oe?PvvUpY4@YowDjEi2Z8kBtuxcM^rXj5-ENM9YURB;hg2r^FWN|E{r=Ew_6Q5$qNoiLWet|Oy+N?&=9V_)V@LU~3Qa*6wkq`1U91jh55m9-EN>+jfc1X)keO&=a4^!?v?PMnqLWNH8J@9bElIn6nOjdB`7CddO*0@mz^FBs`M<(B~oVZDf)w?^*;OuN1vSsNu*#5KxnHBJkAOPu*-0cS+(ZLt}675#TS_${rzb%evM?sz$o{!v_RbjcBn(c&x;|!iELKEkIh187-%Jpf(5vxoqd7Ji0c*JZbh$Q19BkXQlVRvJ%tI^inzVT3YRX_v7(?But=w7PryHdrUn(L_L{j6A&A9!q^k;oD#1^y9dMT!0qJXA$xfCUXlG_;jiC-eDUV{=N@H3Q|Fp)~aE@(CWNAl)@FC-|fcJ8`>@95KcEfDZ{fKOTzbuoL^zp>D`p!;0mvl<d&~2r?rA3dmAQe1}uezg=7^@k&JQ0CP`4Tr<jtYqpZVxE894`%4V4@#A2}t559L;L>1e=R{1on`SFg|CJxW);78e{;OZ}G;=SVR!OOt<j51KjESTrk;|AtM9sxtl7}g^?mn6^CK>QDbrH}7AGQp7+XDT4U)*T~Rq88!E|#nfaSNymYc?8Us?)^Ed(H2*6NhBf8IKR>czcp0lj~kkEQB?ZlEQGHcLKBr;OHF-rj0809jK*F5eWwItFBA9y<f&Qgj%;Dtd&RNi!dE2Q1H<nC+$ZVt&5qVNb?=XI6vl1nVAp~1BA73B{YcbxhP%p>)2S)hTwZQWBq_oZ32CQ4tyM-kjH>c3z?ck$J~#p1G!g2FM7ubSCJ1IXJpJj7{;Y5Ww@6UwlqTYfVVo<CS+0Y1*8{rh1QBqRm}aZwz@e+z`v}$^3*|qZ_>C9qM1?QEn3uEKY|1ydP?TBu1}jSgxx|?EGIr%1-C+#9#`{Nj7uE|k=YM^e*W6q9zLj^c@@5v;x~LPbVD1e+N^p?R4nL3*qppKuGBGC1h1PsD-@*aB9_y`U72+xLy7#9qICr=ra}k6hAVXWP|Dh3$?2;3ZOK<=zSy>WjEF1|CFLPzd}))5;#7pqgyf5!q4X=rERDemDjFcsBN`K7$TPKT8b!Ykvj`K#8f^T`a}axx1^Ss;h^Mh4Hmcr(uX_O%^XQVEd%p!BN)O}O|2W|KPH9ggCVrjoB5$G@4uUVa5bd|uv=@z29aXX}>MzGQj4CP<iK9~tlSdA?A<*i^%wa#Zp`($kG(YUc?qGcAa~#1C!iF7!kp%`fup_I&mCr4LG+!=5T+X-snTz|Ia(>sZ{s<HIo@#UplNcunjo>!>*(~ni<&<7||8yTsqX=&%Jt_M!qxGFSSB+=+0W3q_#orXn5+5|&^}|oMLNqH7$k?h&p5_i>bS%d%V5^@IJSN88gID92DF*e;z+Pgrc=&F=twJS=^S#kMq7u`lCJwFN9AWEIF>e46$yjpN9s2lWX3HP@kx+ax46?TUG~XUYz80=2K(P}#;5Q=~23IY?bpyd;I)Se!H&{VDNY?TrfRq+f8atGNqu#l>g^H>|k$IM_pH$oT)s?yr9oV$x;tw?N!#Mt9Tuu+i^i(cmKZ0Y>BjWGsa)N6Mry4<(0Hb|vJPi!Dp3KanFp*iF7)Y-gyn1HU{Tg?YH?oN+I!=t%CI^Ws7CVb=HZskbfoBx8%$DDfDJQj?PrVL9eRMLC5O;<oA9rS}s{M+Z$7USScK8{4_(Qby`4*q3Z&8WKqi=(4V}!&Ba!9;3*#8bRo=+l0Ap?{n`ZM9ofg9_Egzr)xN1V+(Pp0?rt!esQsAEY%@K6VLZF}{L&&W;9GlCqM$ZbIK!BHykJsTz^&c1Rx!qp;MJCwfi4aAq<WHW?^t}8fH-5*f??c~fT**Tq}Ly?JCJ`8dzwosQ*xtZkTUzg!+_TjP^$Ikb*50@u13q>t$6qL6Ef87=cv-V+=grPK@W>K*~VhSgd3eI!5<eO?Y_A7a?_Z^g(xUm+pkL$iG=7LvvjM0{YoD%d<OqU<p&Zi(2n+Zya_5kh;7>suF5!Cw6wp$M0R6x6$Aky^<o@dJWoWOFyY=9AF?Bq!%Y}1?_WCOT+&&(F7zLv8RaU|V&LTh3~Lj)O9p3tiD$rGZKUM4&qH(Ke(VK=$!S_m8T(wSuqZ<JpS*vR5<Q;>*A+kdcxHimyuKvS+Ix*N0nQ4syQt{=r?DBkgrR>}x51owMlsFM>|RWD~koTDeCFc-^H1$E0Q=_rJiNVT7iz!6Z<Oiaq7jl%Qvu2Oza*f3XL9q8uJg4TVXEfvfUZ}RBT%NmM_lR1qesCna#IUcohWlOxHc_<K)=0o91v#CMwOneWQR3_2g7+6%@+xF+=qtUjAHW-koj|hQsAy8Pl`K#7&q6N3Q_S5@Ag!Q{Gg)~BN85Bg+XRbRR+Ncvh9kRVH{)qzTUL_|T`msJg`jJ?7iX#Br-euU3)P=Z}*uJ`NP>{$<v7|NbpDeKufe}w;G+!Z6m32`WsZin}j`Xm&ag!CYsxAYq@eGqa1%Gs#Jd4AD7LZ2xEQ(+`9n!esBSHz7S#YDR7%N=V#*>@E;!-zs5TtS_>}F1oLwoRv<Gj4!DBGS*^SGWQD(C0q6NNE)^lPr14S0cLs3>NIwgwzVvHX3@%m&>+QgYrf1IUf`pQp>^z}pdl-bE7ynJ&t~({a#r$Pfj^Y64uz2-ryjBh3jiB4a?6vvNLG&fL1`|4uRCWromA#{)H6-mo`BB$wzz`|_CzM;fGC!2Q!4#7o*}gpaB0GdIv8QbmJ8g<u*CDPCKeR;mzVcf2ANo_LAvEN&B{HCR-7`Bzg*(-W}c4@WcbYF2ibNJ{e2@ll23*IHiN7*VY`d8pNzE~Yxo(0tETL9$zP+ZD7T#Yav!J_HU}$lI`wIiWUqfY_E&x%vM;lsj<}N0y~y-{6`a6^_>%k6dlSf^J3MjX_72aMmc81JwwJH(u3~fo!M5qC}>P^_SsIFE(p6rE{_2Y}9`tFsti-%lQB<+;6JYkyxKQPy+lhDL<jIw4|nCZwfiqpS!cUu2xF_Cb$PFQ!MXYm@FSN58Z3%#Tc(V2QraoF#eV=WL_DFv)xY<<Xk5FRz;VCjGl7aALr&Gb0ArpuM;kVp#x>Pdo<+!3nv&*ZdDpeUux<w0K!f|COE&MS%)L)HapziEglCr=^&lMTw<AR9K+=eq*>-(3_-v&M(G0Rh>~YBmqDSy)5{O6DLrsxWmbimgPrdDJC0#C!}>XC6_#Xd%Wk}k*(h}oKhXKE&1fmncW+A8`zpjWALMZj=4$~=p#tNt-0<F+ZETykhh0CpsxbTMlxd!O0ZAAaS<-bA#&#l_oT1itx$c>8Ayc>SAhy0_LVW-P3>5bV3@|CC2F(mAiw07AY&!~s8qoII$Bu7QLHi%tsvts&$j_+p0iC=@*XWUM%qI-R9W58VO@srd%8?#0tAr9XO>}>n4Xe*cbO7ahSfPN}H9XEb3ET4;i>tYz`b`w#_n#f%+AjI`yB5O4SaC|KKkR9Z0}Nc3$;sbC-4NAE8n$(wNT^pNEV&Eyp<Fid7CsCO{}4+SE2a8OgDB@nDryFq(w_;pdZ-CJZSn=WlJbM1sdPketcH3B2j(fMMZBX{8SBMpJ%Q8PP=nJWY$&=Mo7OR(4bJMBX+t?6Hv5mN<7%ITchjDYd?BbT{x_5bZv;Dm`ujxan+XS!M%{(dmtaYbR=;I!XmD^1yDZ^-<GTb%GOMR}@#J@?fm93RAnw>HH8=;Ju7YMEEh1$iaUfI}9}@BUP#w^hLPpK0imq0i{rU-meRDPrQn4;5<#x310ngVy5K}ucL7sIOX%(zx^d)x(O!ZS4e8|`X@zL%cY}y^^aE60ECh=jjd^F&iNM-nOo{E7Ij58caMdTwR(AUsuR@7%8SBJbdt`V5o;<rZfC~)sG+@;qXY3pRyYDZQ*1s?e~|EW4&J?j=`5j{sMH7RU?LT9!e9c^70XeERuvxpg?tDMNNBL#$v<HHfIJ`Qqu+9z1g{u}O_f#&(?g;8Jdwjs5^Pw1r`V1s&~yt6d#KL6z%P7tZD!~W;PAAKq<d*A~!;`Bq6eogtM(kj1@A`wi8Yn{~!3UekD?<dV2?4c935EJ|(793%yp&d^bvQaC6r3_i7h1yPS03{MGx#I3*b32D!uHj`INcO=1NB`$*SNu+3YB@^q*db|!*2EOj<ZS7g=R8C^ecV62Br@P5CHpTAGKwCIMXd@kf6Ohmj0&5$yxX-$69-h7y9%G;f+VqC#3{Qz#<`l4eZZO*ivK}rVK}lMBKLR^2h)q_Cv(nTPD(X{*<9mnf@&cs;WVl6smUCd(*xvkVYAZN*<eDaCL2zk!8c-B9uhbpZyEJgWJ~66pe5NXg%7j@{)@A?1^NMSEb1Cc>xLyv4oZiU+gyZzu%!sxflVDZoet*5@K$9M9$&hlnJtn5z4pk!UJM(DMHWByDOlt{olbcRg;vj-T5<uCX@)yDV}Q+|&nkCz655C1SWmp>D9dNTfIwMpB2wIzk&$s)OCk~UI)b2pc^y$=E#<JI2ZGQ>lE)=cYn<BSlAf;ao<L3I+Xx1dzwoMM0$Yq+&@3W+=FdjOQ(|G0n4}~N?Cc8a5sKR^lQ!Wd_`3zGO=!zU@jTabda{%8E0(yiESE?oAeSaNSDAn?ih4QKW))l?2xT=wcDb~iih_JlH+o2yI2$~5TMzy#&ieb7@s0?g$pJ-w^~%ivhReh(evXGYYlCRX5A$^W&j1wCv4R-Ax(fIIkS6u>r$T@`F4HBn4S`1Hk)v>o&{?5ofOnq$Z84VD0hUM4Ay8W$b;qW!ryVV=-2%xB2?PN=#;lp3y10a6K?6Apru-LtC;eW8cCv2gVd;wgL6qBR`6c=h<~eBN(POK<`@8|8FB4&5*k!Vq-?C3L#c`-KI)|?cnh)R<-~#jjzouHQb?L#|q(fks2KbQ2RE{qO227$Y<bvTN_&}~34vKrg(!c`^fM=x65%q2L&qV4*rf#Xcn4}b^9VFA%2hgB=q=BFCj@vP0QnW4jCZf^gK;m<bZkjI#5`@5qdXX6q7Ge^{3_B!q@<q6eS(w_L44#__BoTGRl{H>tf-&l7Ep&|*;X5clNTaXh@!<*_T&j-ocee<buCyFAQE!orlSi4qZI~{`SpC`vNBR(%T)NbAs}Nv1eP|6S(eHgJ`N{HxfNm{w7B4fczdc?xhI!ypN|0v04b=s~Z^@uKQ|*qorQd`>5g)X&vXi+#yw@TKRE@DH7kzhG7J874d>)(w4FqjlNSHAW>P#${Be(0Av)hsHMJWv~v0pD)AI@C(&?Q9fhgrALBkF_-OaGHo@-ocQknGG*d?>ImL#~WBsV@s%X4dUs{-rU8ZqT)|Uu(ugYf4t7#B{>M<o}gi`_Sc2P?>sze~NHeOkBJRQsbU!Wo;r4$dwrN79&ma5dKOfpf%<Wj&{Aer2O`r7ZAn@@g{lYy~b<KS5Bf=5Hzh6^D3&9qu9EYGjZ~}mH<#ve%A~f>jy4OLwLyFB^(Xu%41&&4-yZ!y#6eSP#VhlOV(g|)@_1txu^`Nsg#EhcYeTsFN<3Mg@8*O&o|Q6jI*HT8{(d$=&vi(WuZwX0IlNu>w}m}!etk@7)HF!aCzxH2&BjAN%wc%CUlSDOGph2z5~&}C+pU>VoI)6|NK;bg=K6XYrfIWiI(6BgaHRixncajsiL8`)h16;<ij&|euJ9&<fb-9#ECAzW>#d~AxiawegQ-=Q4xPigW12ARk?lP7z2+7KYmb5R4`FgPREaNk#BS#M$FSZ`ln_ZFwhq!O7Vd^xk@pXxQeM7I@pwg3s<P$hZFh?RWA6o=v@p4+;-H`e(TFDW8dBi2Rlsqb|csR%c18mTvr5mpG!(#owX0mNRLwqz9}p&p~`Yf9T*y>gncpXt)PVEa_?j>j5h}3uLz*XZw7Oo=nC>xKUpFkQIFbvIgAfFWf>ho-8-3{yx02VjK3y2%oFsLzAXl<vV>?>*0z7prF(%op#MPpv4Z>!W!eL=f~%;_HZJKfFmTAN=^B(HiV2Lt6=5=w{sYa$77#X0R5a#v(sK#1qSEld{S#h8XL`ZwmrZb71u%Y+ZH$gmq@k#8KKdtnO8Lx=-hr3-DBHrcyNh<v4^N#_Kz3eu+IH1ZIM1<q?`Pd@GBS`yM$ls#R>EJj>xoXmEz$Ga=gcpc5GydzYa?aFoWdA@KAG<m)o8{er;vfABlp5Ii5vaPj+4VPBb^q&$89;HWG+gMl*qZD$sleuw!+4t6#j?_JmdmDrM{xzo;{O7fRP{N{C0g09DH(o57`SYQdZ$oQ()bQcuXAk=OIfmV47NP=Uq=g`~`=)%YQ<3+~z>V6oe?msr)o+TWfcUG-o=&$K91x>n$H$+Kmz%p5G)%fE!$cZ+iTEO#G3JxG=Ktdcp)_Jakdo<7@Xh5OH(d>;2R0RCkN6t>Ff|AUTkQ>mwgcDkQPaGv;q<$jRTG&qY_rAmKi_+56jwh;nV}8_|Af3RgW_2!)jwmGaT0oFCC&V&&g+Fxu&;sn60YF7<i5@{;B7?15VZiG*w{i}*GIXfa2AUGO!_&UUE_fr9Y2M2}fl=Ahsc%b^;BntyhY6EL$(D^XCSjYHLl(--JpT4r=?MvYzDTAH&bY@>*{r`;m7Z6B}XIJ14%HQ;8`9Ffqg9JzE{-8n(};UnFCEhMjPyaFEp)4E#AF+qW69AYD_f_=`ZVAz>Rk60!7>B}P33K3yYK`~21<^*#w`W8>s6$Ip<5o)P9AeiOrZ6T2)`vcdkA6|Dqr_(DLgKjA#A`RC8A(fwD7^t~PZSM*X(TxdrA4~Dj9gfe43&&UhZi8mRhB1xwShc=7pC7R73vs<;0Y(fOJ1`<9-2;;9P!pgi@h%WFlqeVGF!al4n@Yh1J@$P-km(|q=4_Gpv$hlLPy>S9XLM?<XGB-!XU;HT;WB9E8(sV+o!;Q8s>62tkT{@(y^nyc$Y+q-c&HRMir%+1+C+vy<lNt!w4<0#h%Srs3hD?mqo~g}TR5R3iX!rjFBCkU9QA5ucOE2$Lz#!HRNhtrUq9Jjt~Bkt418=36a#n&m4wGwIL3yC(Y->yq&46{h5?;*pvcCrDs?U&$+89(HIi`3xiW_y;8)2=)^dZ5e>mT7HjtLC`1*@jgn5QFvGV&~`p{$03!2^!z<U=WA8HL#0vjOVQg@32Ej3#EX}D2Bn{fZbW$+D1x};m7`vAsXq@=ekVNJC}JP_U-J}M9ZeNr8=C}9q{Q2V?#0PzXGvmyD{*h@a0%WR<H1aA>1I^F{a;;6MR2g9RsihD{4USDn1vFnBh6gMVIEcy|PXZ9;9>)pD(=E_~)#oCloWCd^F;(-P%&jmv|$*A#OZizI*l2_KiMTVn{X?|hSh3|5m_+VnJBTlf|I=lq6yiT%)ctb(cX@JLXqB2Mf@;;4OO@{dWmfco%&Y%k65ScrvMqpMlcl>g>Y&3vfqw@V^#GEkmMV(hYj}@=$CPZdppRLw16#_6odh>)h$VZgv^CvzY{Ig+VvZCm9{PGbKPuK)HaBvU{1)-#)l!@RpD~73&!P_XG3N-=&p+TG*ZF0Q4P~i>q%Tk??{`L2E#Zc+t$P1%aE=eZ-PN(z-f;v{(drviSAFn@4iqAe4a7|DT+305V$tUk0UA~YQ%4aU$PGqaUV!}`llo_JY9LguLkeH#8q7^rD`r^+G8V1oPU;cV@993emG6esaIPC)jePgfZ5By~1yAZ+gj0af!Rq;(9sgeDxI%5ngzO52__l|hq`iHb37IJB(a(Z*R;jd2P?#IqRZU@vK)WJ7!LPtn@49H!&#i)<~0X8pOGZU-&Nvt8T!B&dBQ`bimGZFlf78jx|ueGwd6cV{?LV5$)E6cJKs^|ZNRJwwm@v5OrP>|7b9UIVnetbOf^kpo^Ap7_j)KY`UP5p5bzdI5Tu`h<`Dzhzbe3YE;n=atd*?eoMseQaKh1BpMCy7ct@N)@&FL-@`qPUW4M$1mb6R^$`tZJXU(w2Ym%-xxG#mKB$8ZzDT$z54iJ|Lh&uZ4!y3QzEx{#C~s2-uO+{{>Qnj~yu{C!Dt}H9*4wZy=yS&1TJBC$kT990as8?9BcJ#~*HdfsnWy=$mKXWz=mVA9^5@wlT8xqPyW#1jX;7iBrrTkd-+aK-`DHKYmu^9V*+|+ZPl>g&Yb=Pf5rwvy8<w=Cb7A#>x2j{@shOw1_8AsBiK+H~xmtu7)p^didfPhtp(5o>v${M+L3{cq!bi**Pze#Y8&Oo+&kqN_@DUoqgb!D;R+YW7c(ah6Q-&Ou2Q=&z(L*>NY-2aVk4rTnK*`F=AdHh2ekmLL<7C@fB4jeHZ!XKMP=KM!3y{yU@K0;@wRtMTU9=!5QJ(RT7SFTUo9RBk09Krx*Ic<G8Cfy&c8wnT!;ttnb-D;~FSOhTB6F2249c8|2d;^w%<1FT3r3TV2G!T|K%tRr;teR02~DK<@K`@B(g#Tv`Y+DyyOUv_0;BH2>+`@gPM$K$BbYvY5kFd#>#8k~0D<oL-;sG0W??-eEULeA4F~let@f<I&9ml0*820>&ik7Bw?1Hp_YyaNTOxKnj2~TddLm21z-9KMxPQ>cvDuM(B9G!c@{{s)dJ35O0w+%gT#&@u1+JI``N|p9#_ib;v>_N!UT$gbP^h<ZG~ne9X6`rRMZcsziB^f99R}gh851fYKNmPbuGYF=v%ApN4i+W!1b#JUiJer9fH7qCzH&iB3*zD_x-!;f9B8Q~{N$NR4t^L79GEvcRH>plFStwAK(+gK|&G&lZD(a}p8Kr4Q-f*=sh{=9Y6XviM#;M6k}J$d2KZ!=Xo;FJ<ReQzCuUZY@~L%Dbh7ZbO7k)49)GmiI#e?eb)f&zq`t{F%uGwYm!B{GZJN3Y7uA1w8o0W9blW=@xJjO8dvZevI&F+ycL8{b=j6yBW-~)Ls>zWQk|M{I_~*49u~8$+d-XCAOD7viX<=Z8{<YyS~3k!G_PgiNPr>5654`N3<oMHuWJMRF*4Jt5()FTNZZ6EN4=k#%z|%dK5##bo^p*5c0|`Xi#lsU0t7OkxmB#jf=>d|4x}%y73RvgH?F?RRg-oj?b!f$15eS3hlBIJAEY8v5&P}ywU^{YBYHaiEwl-fj6CkqfZ?KaEPc4btRhJ!GY#;tL*W%A=F0yMiblqv(LP7kqy!fr!30&HzBh2W>DtYuJZoH9*4P3C_xN3vZ*upj65eXb|V}AL#gI8!&Fm4rcRL^!vYqR(cMzkaNV*(IuI)`DhK2DcuO-HMrQg7MsE!SE>FwkgXLaLu+zKO>z$n9b-tmhr#=Wpr#|8uS7Zz>BPNRH7z|vD)d$T=Fm3PpXry&euvS4~8)B?AX_YRPg4af;Riq*A(mKjAnNp-g#HO9r*fTl@7>>s_>~-SqX!`W|pPtq`{nirmCEI|_#Yk#06ty%QSH2}VVdwn^er3jKf0WOrRQ3A`t>UqLNXUI68PKx5xMW8gbc$McPRy<f<0Em`Nc7g|O`@LmOyP@q1JZb8fmz1Q3REZ*=*##EE$Hr%!ovqouGyr`U!29*B&}Ycu4x`%w*+`rfg{%MFw~-YqYLN(eiOxh;?QF3b(d&}N2BY4FJi>Qh*Tlm#m#Z$rh&m6GgI-c*i9^+Q*22R^>u8>hS;Q^yFRB&C^Okn6TtORvQ&YR-4;Iw2K*G1$BaU8CB}q=xTQb9z63{v?C3cAlw7gT%N=5P(UWp@&6*6}vdf3d-L4ATBfB5ZuuUk)9|*h|2j32L<4-^SZtJfNJ;O5(YirT1egZv}%|~xyS|J(Dv+3Lw2-NRpa6KM~nsob2-n9*F2E5j_3=OW0CODH(h9@xehndjS4bOD6obC^35vQ0wBRX_p&fqc%H#I4_zP+R3w04jGpH;hcQRwaSgDZYbB2xZ0t#p>6Rfp%wx?u*$eIjpD{9xwB-4i20#Py`_C*I*WA3Mmm`2?HwQodcoW<E6;jqRM$f%!B3ZcW(9^c?_sA_OHpN0+xq>9G;&R~*KEO-s#HFb|DTHt<JgR#}hfCl*q!Is(fVo7duaX5)6!4$*s-Xbc+RO%6J$Q;*@rQ9v%PK%>CAVglA(ODP}r5U@`3$!r%1fnvqbb;B-`p;ZRzoP?ugL)0-YAtMrE<fWnBJ(pQMrVu){_`vb$(w(H+Xe+$wOEcT%Met=kg9A0cz=eeybkYz3#kRn(exg^Oj=X>^B?!-uu&NkqbRg4>kvfh;w-g7Fj-`B1jXdGRaff!X737ouA)YOtRg4^R7X6dhcxo_@WvI6vpJ#<E@#XsCUv91?Eth%+SE6F%{8T|pBX-c5!r$p-koMVYymBQgKP3UJaXcpgXl@Ubd`bWG*rtR;uVp2AUy~O7GEgiRH###7oVu@`=Z_Gx$a4NWjLAD2K{rXYcV;S?L~I6+W|Sf3?QT0>1$(;7pqeRKez7-+>L4{g_Vj=A*GbVl=d|ph<sTLv3I{!VPd&o1o4d0?5Hlz?fZvKOu~SYF!>=`A0jh~%RmkUR@fub}_gbwn7oXdhHVg;AYX)iXavRSmh2QC58&H%=KPPCFiSd=N`e4_5u7F)PmDpiw;LcCTO_4o!T}RlI_DUwuT~GxyXGP;gKvVK1Sya3NVoXW<)gmx%nUbZjd*YVINnz_%(^J>kU^2tIF83e3({CXp+*#GC7CERPyFjengrAB{MLDENAR4CFt4#_8_4&eLS)QJPb5|2ya9|VRztsbd&ipZSSSsfO+kmMi_D&Zq+$`F81d-oAM^|rt+uGMRG(EpnedTc*Iem|lu|$_8#!ZqCOQbYwJ>Vg*h#+`Rkc(2!<ur_B8>-kbj!TB<%Kc6Uif<i~yl^MVesU11>zHPWC61HX#)44Wu06m+PJUl041>{&jAw93KHaT(Y5~v{V96ceB`*NOK}0g%ImatB_EOW7dYGDg`_kh3-78Ll*+YKNV&zawdN~MesZ;UoowvAuj$5#Ek?ZnSYB`RjxEyI5MZ!JlgKu@o0SyN4H`jZ&XlfjXltIEi+j2Lbp@ooYyc^P39EtteF}WbtFg68BMyG8dvaTT;`Iy9GW?N6uwaxt`is*;8HPRLbBX-2&O|9GxCo9!^rDs5d9Nwa7WCdLz6XrZLbr@H)Zov<sn+$6Zr6JP1q%8{BrOURF{YMmC%Y$?*iHy?|LPuS#%#vD27DtE`g&T?9R+NmRH$F)7x)as1%fhYn=FRw6znGE#wl?59xC33*Jh2uXpmKUc8Gerp`1t*h_)Wn3P9Q=)U->xqh6iDb;~1a69OJ8*I4{ImG87-~fu5CKm&xwUUvc^>k|-lrH?-HFX|p?bH|2#AQGhRnBgYgG_l_=(eJK{xsEsJ^yRPU}j=k)~Pr<PRU5wk!s;s5en+?=vH-xjVX~qR1iwg|5mBuE`4$*XM=%%~~{Y5&;;&Kr~qA!eYU2cs74%}(e6X4Z|H$$ho&HE#D7=h%2P*6lGLRA3arXfImdwbq3g|Pjm^9vWBI%b&sN1KcY8>A~b<)K=_4+u;Oa(M)Jyl#0EXhM?BSk)rB$~a9JRtRncQ2GhO?wR49hHEU-=c`pc$BqrLH>AO5K<$Igm&+$9>HSHqyvEm&8a!}niiXD>j-$RKfs6}ua+PS97imFMwXbmKe3D+pbpkd_iYyc#FQCE)Ye-(8$$$}~^V97LeY7^X;d-o=wfd#;z8w?F`N7gF=HtJ{c8sQ{OTau<D=^I&8j0hex@+Q$6-&}<F#}GjY|INrmYaLwjQ&tFpN7*%G6|wKeo6pR#Jc|7$Re8pJIp!0=GU-i-%K8Ww2G>~cNg?#Ae;+2615`g7uuZz>3cg3g4cQ-97m~pE(IT#<7wKz;7VI@V8bp@-IGBDrWAnyy9H5>Govv9D!?W7g%N;zeIdPdk-txpY$FN(8!=2XkQKfnfbkG21a4M?xy$#xi&jPcM00+*Q__`r0ac{)crJ8p=&LD=AT|<?x^%*}ms)t+GC>RZJ%uzv7baI*TN@yjPgaHpL~?EL*qBj1;O`g&Kj@is_HG>)02EKSXF|{xB1&o(w-U$sP?wvAg<W>MNHYEr9<=$S8$G}8{Y)(1$jbv0(B;&Jc6A~-Hl{6kcie%~Eq|V#=^G+*Tx<o%lfZThI<cL^214ZlE_;?Lg1rfd&ojpCu^cW64XNBIMp>PvjPPUtULm41d7@FpP2vl)4`$eS=i+Ab?+jxKu~*5-V9qioY#5X*QeJ7`9y7XxLN5m;_OS8+W$Aji1RCZNNuHaFCE?SKAYG;F=F;oseFUv_H!sTXvEA^l|G)&CGCs?F!H;OT4^{i?JI{BS`cf}dm}gL|s%V0g1wk8joAbZsn|>K`pXs^5tFU(A?c@D>EG=?#dV{L>7Qod$Y*JAHKxl&bI7b&zl?$EYq;Yu`?_%><i1qmF3v}!4tc~n@(MovP&}M0D0-k4OiRt{4$to@s91pFWbaj;pad6z3X#B!`t{auOENJPr0m}k^^gOt?_teZ}T?X2c!71sNE?N$Mqjvqg=_^y^TQ)^<W&e<XkFtUN&ET|^C-`SJhvYLw+b(E{z)s#4A3GwE(%K_maqwVZc~My+7O@3to?a1jmKskB*AwU1Moqz)Aa_%R!AK)^-m2IcW3(4LVolz&P$?@+eB~9KaZYW*FOx@LAoM$xGzrd0I91)NmwBupDi-duYmi@q1pxl}m5kSKbWD#E`^{``T)hjG1CmU4osFm=T@OfAlxiTaCyd^bn6X#sz#1sm@@Gjv!<Dd1%whu+m2qQXzdMAbP<5TY)y`misy2;=j^3)c1iWSJ5uD~N$GAhzwLGPBt{dwQj}P5+789Y3%UoMf@7_H&%Z1<aymbuLxDopQMc%%wFXHZ|+9g+`=W`NK9Lq%<&}kE4nm<Ze&WB!rdN6KtT+!uSLQ`MUrNrsY!#sWt()Pe&o=Dzy6}AJ6-X{<7-9-m+|3maxi$lUm#rRGID3+?ai@l@^Uf<Dw4Op33LagV)B+aJ^_x5F;$tD#BIMVCM-0@yk|LIx?H1}o06Sh)sK4HKeQ76@AuWxj-NRH+Kk`}EOmK1L21=3$^C(@fwG?_sxs%lh}--Em!m*MNFb2~u7$_P*!+YOX^33&|09?0^K0~nBCMC>QN5`w_#PSG{Q?$L80;Lb?ozDiWw$QahS0$=M>m^)d&b8EC&=kxd6<-J);#jhiR1Ir{M1+S+CEC4him;d+&ox0?yH}fx{&Uh<3k7M3&xvH<j<NovIW2#=BvYP3zBr#U%Z~1-$;1wW9glPdPfgBe<uoMyHf(K3ay?1;!9wor|@TmJ6w6us;m0D_4S3zFq>;WE_!DlF{Uqcc{=BA{iq!HT&6BH8YKj^=x{TK&10fYfJ0ewyVxn*xQDsQ&eJMVAhzWv=er$1m|Iv^xKWY@cvt=s!PL)_fQ^IXS^95x-sL-kJfZT)Q9=_coIuk-1*cHO*jQ?K!6dN-^c9U09uz_jt<xd<T%p}M)(4O{E>Z+rgO`tQ!)s*lh3+cEEJJ98@g=4X0Flg;%0R-4zG^VC`6^u)_QY`m)2m?kri*?^;?f#LX|VG<h2-Cz9Hjq?r{bNiZATf5sw=4;G#-SPZ9F*EnydHLG+7LTLZ-CQ68CxMIt9ghdc<I9_gh<m>N--!P1iix|rtH_!Y|60F#c4NA)+W*>}ugH=+eOVhj%k1f~7&M?zRICu^vg{?BwM_4(Bp|F@8&{Z1!Q^=1?ZB6Al?YXts>|Z}WTr)9E(Kf_T*#_TMg>!;3b-m@m+TmX+W|d7wAm1OKl9w%e<D8OZu(*xV=1MCsDpvP2W#W9GAfi30E}H1F3<s?>3F6T(+5?xj~D_L^A;OX%c9c2qyiWdmdw0V)d&Mt25Sk@b*)@3yH&Ef(5Jo37h+!E;FKk1=B3ILSB0^+*q9R)Z_B)XO{`KaQ_O;5;b4OY4UbO8gYyAGL*f950~QPuJ7$|}jXXyror|h2K3JyF;%LN<qM*db@w71$qso{qX}PYQCKC>T>bgiHMzS_4WF-^<Sd2#3G>O=@Uw7!R${J>(a`tm#BEA;WV(yV-ZBR3Wkivuy21Z_BY{;it;3LB(N^PK2EW^gED(0HZWmm{F8jV=97cOODO0BBUgg3D&l%)`%lge^YS=p$dSnd#$Cls3?qf~_m`4Auqu|^R{z~?i;2lNTxaw5Rz`c$q5Dnub=7|H^`yJ3ZtsEjhzR+@Feco<O?^?--~qDy352#KUu0vU|=R^;qo-9KFA<3H9O7rlW7G6tlid?I*EXAh}U_ht63U?F2fNoO!3BEqA?8Mzi#_^z^!XM;mf=h^T~BoT?dQ^k}51QIAAx*h)r$X(fr6dmoF@kED1QFq-jSPxD@OuFSG3L0emmb-N;7?qKrL{T+R9w4NcMkpy=rna{>Y_FZSn7*y+f6jM^`u&Z{+0Bf)-ncP8dt1E5Psi4b`<T3%nVhYDjdQ!Xm&B)iCL{j)?>5bE+INbNo7uAOI5nw$Ztq)EYz;3PS3Mtdvl}|2zB%`udHH+y5Q66s6N(E2=c2Q5F_s#8Q8@2gODW04z2rmu{R^d($oo#twyf#gzR3B!xU0#V>dn8g{>MfA{GEGe!`D_-Ow17>_ScNrTDJFglK3#s?&N%IkKYve8glNZBDas@Zz5+tZfl#%jZfF4f4`SG4>OT>Ga^Wcl#n{0C~5|Z!U4k}5<LJiF$-fNq!J<#k(7_eq5y=32IV<9fV$7gm5xn(eK3~JRcSI<1+ws1T)bHzrU9`)*s%sI3#QWfSl5J=HKHz7BKa^8SH+iS%i^Mz1xbdpxn7>+wj10yo$2t{SX`Hh$%o-}S(D{rc{hrS!vF^alh+*_ZfTmu)bi;nsXP_Dt`A6vrD)2DJP`_olwKQSTfGuHTO0(q4=s#d-dSj+#h1~Lh(s5OYu)N#aaouk(QKKhFcTLE<)Nem)B#<f3OO!BWY{dXI0}qJ9m-1Fmp?;Mu@d|6P|YYR!$u>ZjHX0U6h%=UA228i#r5G~B#wzh0@-ZpCI*Gf&5fIEE;M|D2q_fem`P5@kgXag$#`pAGu)UMADb4-s0gW6uHY#|XfaObwnVHUM6);kG^CJ_crUoQM0<VneayTnPS{{j9E*bqQ-LW7BVP{|geWlyh1}&(!U)i}J2t_3Hn-CQQ3=v-3b?BR1Q$7ZhM1BQOOaE8kSLF=sKi&<sUi{p00Mv@0n<<b7#a@=r~-K`&axcF<n9B6LW)(24@J~49g#vngPd`O0R;v`fB;4qfB<)yZ4vV_)J41abb}UkugD{uWh`i@bQNgeb@7(x4st}W;ibz!wa}8QoFCI=p<Z(sX;l=Z|6vaG1V6bm;y5PI;qY=9gsGYrelAqkBujReo%#<-@CY@5_T++L(&}Vu!A;opO;B-kGgI&;s#2yGX>N==uim^uV&N&-G}B!Z^aD=)jZ`hx?FZ<(c#%;@+@u?x98i#^k%@Z}IK1lvgpO_$&iac1%xBUCnG(uRI?GIcb$z^)?r?2iwGcv@tv3K_%(F0n2PHA57=QQ{IXt}B_$1h#rK+SaVT>cDFZCJzcT~i&y0pChLPm4AlrzU5k&?0wJ)fN{wU6_n&E+>wb+xj*Z)|fAkI@IncSvBxtZXFiA%?c}Dr)kGFrf|ccL*CGN3SN}{v{Fw9Ui}-Ynk6D<)|nESSqgB9Y2(IW_%x6vr_wz?E{90ug#+{4UG!G2$U_i!a>YoJZ=srb5j&UCew2a$d5(7KHj;?=H1742<-uf7+^eWTS`o&I;NAI`(JxQgfb8C3iWPeX=4CNdc!35+K~tx43>rhha687N7*3@j9=%XRtHRp*6+)3;!24EWBm5y`JUv=l5ueZk~3WnYH9pEPdQA;{yPRqv2OjIcUmes<d(mdSTWdE=f#>-^>t$Sel3^&#G84C{vvMESHrG^sF3N(^7=x6y3nkZLSc>eJqki5G?+NT{W7eccFopWIyjs{I&k3QM5~EcFA-TuiVS+R4~(Ch^l%Q(t3#Qy+y1TN%%KKpu7{ITQXBjwT&XD){lkomCA>;Iq+mB&pI+fr{s>G&dwZ>>gMMKxY}4JKcB40%{40RWi(aX5pw;C<9umsdL`A$UzbQ;aZe@BzT1W!0f(vIL*K&>5LVb@dNeoYl|B6*~r0U?=FD=D67h^PpMPND9J`K~WtvFnRUzFjwcRQX}F5E<nYJpUx4?P?nP5d&$Br_agkz}XwSCcL=OM6#!bZKV>@WD}^>>8iYsg{npV|`4wvuI_k?K_Q44Is*dy992t(L-PUA}n3V9?=~I{@@h_xbDY9f{bm;8mV}~gx0}uFoa1ply9gYr5c;<F9!f0CJtJaAvQJ5c)!rcuP@H!T0yK~JEcsRz6kug{{Xfg61s;a5Kt-dfpI(V{B?LmxBEnYpPTz83o<#}HY3S|T^V{(V>olEy91+snPp7z)g3g7Owj)O0VzN+{5JWrKq6759iGV#D0lIyIA_Ec`zupwSmvu*qBpL-P7j2hh9&Oh@6oBxusI4;y{j-uZy24q1lbN3$3{kTCZnD{7o_Ce8||r5(H?Htd|tI=OdcnxhGuW0sPBd@8QDO$6T2pBN{KDbWu&<)=E6sVU4;M;C#Z|dxeoVnokX!;;r2=@8au^+tBu-iuiO$_6#bx&Wn1<C#cGX&AOf@DGIrG5Z087AEBf=6dVif)Zp9qgw%57-XOdfrj}xTu-q_B9aKm`CVc}3pHzPU8GB)V$@n}#1SZ}ES!6*e1^i2kh*gb~V%jvse2L#YENW5f>RH3TqxVrfA1<zna{_EO88~|Pf@BrwO$8eb5o+L5aaKg;DgbaCj_^}7q7l+QDNC-Iyv|#FK5sGMNuin$XBmeD3hJZ<#bx@yy2>{!dC8|9`+@^cd%l&l^57H=&9fV%Xas2*cRj6<nYMgR+UMij&NpyvYmx%F%p8V=*O@3STC%T_EiD;ZM2n2tO;|jeU=&C?Ove2FO*^Dn`?c-gu0w~)$6i+vrQUc17DVtwSQ<PbjD<EPOY>${oTZP8cHo3%Hls_*e8QHV>K9TnLY7HU2WHl+b40osdE(^gNO8e+1!S1AgdO1q~){~5a97_n#5)3*CEly7x$;Y5m;sg;IHg7{J2`8sAIzWP_fm&SQLP3nkG-}~qP7xdf<`S(7{+mfB*l$4OTKb(1rV?Ijk;5x<VeV^ZBMlkJZfAKgPDAfIUZA+7I1{c85I#8tE9@F2Z^l$nb^z-~s6<7JW_Fk`LeiC)<pa4;2QyhLx)r4(XDTs>VTPkMa_TQ8#N)H{O8AmZYL5X+Hu6Dmz;scVD<gzrh+^jx^I^l&{%8{i=<CKxumyfIN=yJ@fu6CzdwA&SSx%`IgFf2ek{5DeY_B94qiHIvEEPfy^9b2J^0$z-6s}chH@g1Vw!o07Mw3Rs1BB>dJkl7e<iQe#eD%QYc?W-#tna?(WXc5R&R;%Od!`tN`D*hsAZ@{u@k3E56W-<prf@V;&N|2CyQ%6cVSrFDu0fiU=TZ+!QnfRK+-oKPsC@UqXf%x?ofs88<Cb9zLYzTh9?NPdN1P+yGnCQa#jDWe!NhllW!W><j3wUFa#9z8H8Bt^(9#S!@JSmw#b&)<!CJ($ED#l<M^usW%fQsC!!scI7rfXm_i%IVFADOY=a}l~)%Vd}%?X)w^J1CTR7Ggn7vlWJw0!&QdPT!0_BRwrdWSZ63QgtWHF#o9#rOdjrq~UN@rSJ0&{vR3TG$d3GCs|(E(2z6>;jYg8ISx+rh(JLamVi@W&|W}${<FknJ-`lkf?1vHZfjxA^c5}Gb>7h=%^b!)ekvQDGc5_XUH|cLw)Sb5Vb+`<Y1=lc0h^zOKhK0h>cqo-E3#df&tEHFS=>XFHX{4Zl7-MJ1&w+rz2)&UEt(*k-V)DnCy1~MSBu*bb~fn-yKz}6@<F7(S_nk87XV0fZ04C5=9uIk45WyX<<y%+c4}UrJ>-^wb4jV$uh!VtvIda`U8-{G=$(^0&B52^1)0VyXlRG|B=q4LoFR@Ld)fiR;oDFt<5Z_N~`(f*Odz*St&gH;KsgN9utZh$Uu2qfzL>g62HQ^GdP0Z7cBg3jK8iQYEp|VCThTGh(1*fW!UrnjBf~dtIhako<ewco9!MS{Cmh6r573{`F;4&0Bji)=sML50%+6?AUn}-ga@ibwYs3p6o3JGn@tcWseQm^q04m9ABBcgYvK?NWT1dsq=n}FBVn;eaT&$qIX%)uN4OR(XC^@73D52ou^-@l0|WZHX+7C-417#}EV454OaXT`rzU+m#P0;|8t4SPi)b(j52Vr`DcH9}d3VYrMicTh20^=a3mC-!&apU){h0kE7miOWzu(WrDpwl9MWsDC=9=vuYbk_ILLasb_-+X9WXcxTKt2XMbO@Imz-=UoCXgXytSt~Edc&&+oFK>mTmdxgw?Z*2Bd%mp5>k&qNqaQK%^kJWN|y5`!O<3r#sf;W#pfWfV<-5%Lf7ivfXVs-G_qzGI4(>_X{%uY+9?;q+9cUYPFy>2UXWKl`BFmV_B42BlpYpDrgjm;E+$4MgHpO|YkpYrTp~)FT7}b)dY{Tc;jdjFU=H?p%68@`Z-NH)`Bpj16<H11A4qI8uEP5YpgS(Q_-}?}2bY_apV}~}ynmMFhF#`3nl9vA#=11=ZARzAw8eHR;~B3Wn6ED#Braf1E;Kz>V0VN7Scs#`(2K+O^sy~_Ysc<EgIO+Ed*pRt$p4x<6~Hr-H0TQl(kN+n-_;}!QakgR`f@}mFiFoD6ndU;d+-{Plhli)^uzqSOnohRo^T8H`?%ui6#*&Q7?8#34g($iC_zrHv<|oHSGeB_XpNAtwDURv;lYmM&viHN%_{y@kuA%lVREvNr&y{2ycC~!sSbfqTGTV~`0)Zp1iDvG>T#Ir_OdF0brn1P@L%KyEf5HHi>(#0bkA8oub(Np4?9%@&|Z@gqJOot^BE6t*7<Ih$e>NilyDFob`n<s(XllwPpw&I55IdrIpFL*-kA~9rbkg2HPzd{);ppcCFm}0pGvV6guy5`gRDvvhGX3?pKVxT=m8(flD8UwMDl3Kd{NI;i`ja8zZ-6ITqPmg7Q#hDd}o;3z|y_%r5a4_adQH;Wn9<g6QWvnfm?$~*=iUpC4PoGD6F{535Sr~Q_fAX(M;}5WuExK?efw&3~GV*fS~`;Yz%`-_IOdlt<nHn2(E86nlh_FZib&<mC5B)G+AlKEmT8dlpA$3_^BU_(vy#6DULH76zusuZP~QzC+ia8I^mCVof7N;RlY~;pX+ZmwYx4#0b4M~kP*C@Th#W#=N_ftOC=jQGw+RL0S21)@c=(!f%VvGtB^aJL6w00gUp1W6Srt_$x(h&XE_4Kg?&0?N~dW}HkIt=H7y<z+@aVl$(*J6_l=;JyxX>xk`;{_-sDRcFt7<wGGWZW1tLEIZ~l`Uayfkc;ypS|5ws&3V&V0s)frcqkNC|6e+lHc!8}{kcpx7xZF_&Sp2gjM8V=_D{q+tOIt_LWaRvjam;Xu`GKY%dnl9O2F`NW#yDd?aONtk&nml{qTr=zD%$*W&aJ4f${j1<b8BHdXG=ng-)|`JAi`=?=yUf#PgXk=Zkjho70U3qFb)m%=vOnh--wH*2oWS?)c<@J0Un}%|+2!op1!gL4O{49F$4DZ16|}%@2yU5z-;%?ej@<WTB%2~(@~Ra$?MZo-Gwb`qz$~CqM;2%C1rhEF$;VQOvWw7tub^f3ZxHr&_!NYmN@+VsL@W8`heeP~iw&!?q+_C3=CW|2F@%RH6B+50V3S8WIe{C(IsQ-f2^-AjdH-1HYo5aN*stk=0V$b!I8Bojf@tC;P2*RnI<Mh#5OJ&y3})o6KS6g$#Y(YTAajxf+kbH?L*OzVU0lTOM8M8s4npiPL_!3aSsPOggR5uNNiBfTw@*oYSGN{N+UI5UE}G94AikW^ZtV3xTCbo#|1c+4tT;RpJpcl83Sdoood`Yp=(WfVJp^@4R0crwf8q2=^sJ$kR<HLD-Xwm%5R-U)c>?;KiWT75Ut0=Izp3jHQ}z;gb{cYA8K+fK^b1FDchKetm<4MIl$LepT~syVd{*f-It+q&qJ%;^@Xv*nbn9p9uNHqpv?c<oa5kyVD6YWpg+IjJE@Bp;`0{Kxg?|*)24^VwUx&1A@C`+mk4ZQ!%J!GuS|vNd+Za7i_7EM>hPHAbc?6<`u4J(Ua^zV%oGN@cz>xFUBaI)Nc~kgM3po?teu>J@3*4Xoo7v(#ObO`{d#|&oSpkIdVxwTeR{5ANA;+F~zQ8UJ2IfO(CUX*Ok$?@}(X&r^%-UM}^C~<W4NbEV7tE@Za$15+4`y)(+_tvs<vzIOMb&$`zT*E*K-a?;#OW(D#*vc~t8Zq1n5{q!?MD9p0iEfF$)A+r$Mhk=#fHCIda(=QE^6@AS(JoW*2;m8k22L`m`wL1M~+n>ZUP3Kj5UpchWYG6>W_7V+TzAqUIZL-^%hWZGBnQq*0eN5PJYq~s;Wg;r<Xb|B$qf{nX8*$8hHB_Y+Hs;CreW`T2o);RP#$Bc*4!ykMEJ0893F@0{MiukyzyC;xn-$sjEvAq(Nx$P22LPKy_bt>7Rb&^{}0g`8xTbu-@zjU#s`VOl61+uZ#VtR-3chg@b<X+KQIAh>jZ$IKND9y(E%)#D`kR$yNF=XS)fBxo`;dYjs*M34j{=Jgz|>Rxc$1+0+AjYES3aMB*0>bC%#51*?OOzcTd9xJopAbp#1KO)Wft*PuN!hSH=R*fzF;*U4jX#kz)g#Fh8@5**0RFm3Xd&XySx)9(@q4Q*H?+EnO#sQrtUaO4Ce?nKtIENBW|lQA2@3X&^{{|sh8KpVM?y&-MAf6_BEm8`>@jk}m~L<7?g$5QV|+GI-R#wM)2L7Eoo<<TyjRlm@9qa&5=ETK90zyK4<7q4ELwmBh;;^MlR954dzpg>VEl5ArMjv?LNL(>@NvsD2OMLIl#Zc8swf4(SlCW#F5D9wIX>xlAeBwNuMS;n)Q;-|<po-zR{dBjC1dT4~1Ks@ex*YM6kH0`91Fm2q{<*3Th&j99lZ@|2|qXxR*-515ChN7L9yA97<#7x7V^EV#C?sWdz63+?il?DthY5sX64Z*#Qc|G?yTRt)wCBMLTqP=~_PjVOGs?@WNORC^IML5rqB@qA#)Q6M8{BM;HWRJGj8)7CTbLEHN1mKQ9hQzY1MQm|i85$T_K}LAPwl}!=3rQ&pPB)~C^(#&o^eR@Uamo|pAo?3V7ew`F`>+(VxLV2*2q{;!c48pTiLa!8otkdc-Ay@}(D*)3cMA~N8+(H|>YHT>3W1yXfdFb*7mRA*N0nbdy%${On36ecl=$+QZ9QY5owT+@-PRtDEVIk{_1fZfc{phtOUVGX5beAi(-z0Wgh$CTkUc|=R=VRHBw`5E?@80`rdAzNLwGh9u^mK<dr|PZpuNtJRb8)N*?Ofw0<it+Unx%txg=0Py|~!JHs}_)$*t0=eKtx@New&uR{(^hV6`xneew}#qR^Pf`CM6!^`z1MAui9ueLc*5Vj_q%qW!J+_WKSCv)K9zzLi$HcadmqWo~{zSHDt(G%WGHDsVuXX4qoNx>_MYE73Kipdod4UMjm@mLU`wc4;_z*{i$OnhG7OYvDw6xz1we0>6&RYA|zmTbl1uDZb>6zeq}R@nZ=<nSq=S$HK0R5T2$kT9|_|d(N`Zvma&GL(&Ye<2TQB<rUEBeci${<xC1XE|B2PE|{7QBw$1<*GEak*o&B($VgPpA$4$<S<rHLy~0J03Jj8JtU}H>QNQDtOP{at@lZ<{gBUh58?ma`@uCA88k=Emwz(X2Lm#eTIPS3&VUq5-V)Z`lmvWg8TP?QA9T?%rwY|A4vzI;Iv{N&&w`?$c9Cp(E7F|D068FBl;v<7nxpi&TqSOFwXO%&ZANHw#A%Ouk<XL@S$+Y8$%O0Iy2cv40k*4J72$Oc?)FmdLQY7s%rVFDH9;TmBd(_PUt4d^AymRCDBe0yC^hu`eS6PuOFZow$8YR`kxwQjtqMIs{NGgHD<fZG=yB&U^+7H48hV{2JsfzsZ)A)_tFL0hwBoB@*WOy0ew6MPAvVkdscGL!_j;j|&%s7S%Zt8~e4uiAsvO{C&%@((Ir;$c2Oz=UxEhr+kCsgVr^u;tr1EujFZbxWCyn<znk*unJ2X`K038WBo60PaawQJCV<ovl<*R&fq<2rxVDytIb>=Bz^umXZ!yPA^UhTg=wd61m^q=eE&!Nw~>-tc~dvgLa20M+qM;r7^7_4;$3<U&GdHz1BiZ(|Eaj@eoXjno7d-N=FwLcACi;%U`PlazCHD%`b`L+SEwfm1=u&BgI%NL{<7F*uLSmcvE$c85#JPN;GZ_!sXA;cgf~?O>+#*V&%5E3wx@2_sf()l=1!e@1pAW8lDuz#rhwh|3jwSZyaop7XlMWU(4z=>Jh7hiU^E<uHkinmappSaw4gN&4D`fVGCiJP<koxnerocpV6+{l?mDyw_@H1~B*R3btFJL%zd(ddw*689fA|rtFx0B94D@K%*{7$oxrhkr?W_FA&}4r&J)r?MgwlAnl?sCk0?JHbe?&7%1<q^O+*dQPfR6I8l@|LoqH>)W{kS&uR4^$dT(W;L@Uw6sA@Y+agBKS3RDfuUenwIj#d6L9fIsO!`2#TIX)-+rcx+G#rlbLl@;?VvGjtKII_pxV|x>UbF&mfW9Iwdqz41nil8~l(P3Z+l%OyC3HuaaP)^5kb@`;MW^9#%s0pJ=wn=)w3|(_Z=eH9-(-WKf7clo*Hy@vfn$cS*@TQKQ5d0b%A~P8VN!v#ZMJm+!o$15Mj}TsbErU#c22-Bv9-O}c@9M~<hiuv&t=OxA$XA2chY)*=D;2xV?wpq=x&v~yMOCCBd-jdUw`#e93Y7d&u2B7#9b?ozNV<<S0<QA^MMGa6tdvByR|Wu;a9ye+>)eCl99Tz;J+07OZ59q`~H+^u7aQ@*3M`S-ls3BXWWc(b3<>qImm;&`4=6T0eQ>vtkr*Mz0DYRAlt$=$x~l|xWm&z9Fb^qHFHJ7eZ76r*KYcx9iGFMdoH6Mv$v$%Ku2d2gJNd&*vKr2g$_egtrtR#xMlhPa?G(fMUp!(z1hTMBtfJ%k>95Kg)9xm-H&??5L!Ziia9n&s)c$o9slA-=ZjxdL~$MS&=n6<+Bs&rzkk1BG~-K&cU-*E$?!suwlfRTc48Qa=3}4R|4l4+Xb^QPv6|AX(TzO@n{F9%L+si-&X2wf+!ThjpGCJbBZ$M!L|*1OkFj5r%_l;FDCv$0iE0K*EJWc2I-}ZzYv22wf_s>72ms)3n7B{HlEM&grerA=WE0%aeufi7$_E<ZR%HZBI(S`S<E1F!#cotFleR8(BaC!(#t2BqD~3oe+Mx5yot@N3dWAH+@!=Z-`aq6>b^~TFdhS{H4aRJoPfOPd1OmX)`$65rIuM;^1hX2fM2YS)6&wm1ADF0ktdWBj6%<)0q4OnMlN3;hl6ohuH3mU=tW5tYUVoa#v+(P){7~J*&w5o!Z8kt>^;|P<iNlv@9s1&aO5h9{D_4{pqRmN_SPx(Zo*W$)k5{jT=SJ*-5Ndoy5vY{Ps#lFbtLD*#m3V}$7!OHt@LYXI4oT=}1$+w7ggcHGdAP%bO=&t<11ef`z4WqdS&S~VBQm4mLCNg7?;`-txZ$1u%l6H@H@q>q&7*O|V30g+{%P}8AefAn*>GDm(4`vwqV2jA)2q&FQ5Sz9D<I;F31Ocu+ShmMG`ReLkSk!{Q@rzKa9=@FWe*Z^Px%Q1Vv^QSfE>2RM0kYRY}FIaJ?w&<;Y5PqS~6<K+W2M026vt&!q*>BNy}JQO>JVvjl{eq16{ofGX&ix^aWjPuoH#v)f{-H{572{0D4WE#>-Nz@4VF@+nB)&OetF(%nBtayygJEj&JaZRVtppL}?Ncj2bu>94Q04`*HY;(DP7C038Kq3mTi=)6F0XA$SZB7S;6b>+mdN`(9(=#lMJ2=(J_jRW?*!Fv5zFY}FYeCtz+0a7aiX?)?L;^7KO9*bKGvwXESzL+_InP7hcfURBm6k^}0gm4;cMTDgr&*?KL}awNR~WM-D3F=^AWm~bf9GzpMY3@}HtJ^x4utlprI`_a3&fAXJgOK+8grGR}V=#Ml{p^ugJma=XVPqIsbdD-?NKR+kTMlY@_*;f3d&1}Z|TRi|Wa+fm0j|%w%?hcahxJ?YL^0EUxO8-HZ7#V1kaEY?ch;x<#rK9^b@deoGV)x`$3o;SM&X>7OQCLXswpZX+czs%80#|?O6}S$<ZkGo(Y*lYog<4#@gLwt?xIjp{LS#=vxsde0M&(XEl3TWunTl35ocS(HaJ}GxonpOR>u-3-9D+e3Hw&P>?y&(j!iNR47!K+(%q2@oWBLiLM<`>k^K|iT(p;NlM2S>}yv&1sh{uvB!ay68VUg5dsN34jmyuLzW1vE_v<_9Ia)pD(19ExhN>nV>QZ~t+7859E5KUTJ;V`-ev6e*-!F=P{tw<p9NoL2(HiYQ-><`9(Fj0?XmJb_S+xMn{@eDxeLa;1}{E1H@DDn7xa?2IoLtwUf^-w$qv7E7~wA$33zXoBxPc%idebvhL`BI$0`DZZX22~+4rJ1_b=rR9gc7*+M-OE7|^k_`1N1I~109%ySzp@#>Vk5Dnt!NO>$%~p$b5_XuTy>)Qzs1LE5w#-6j?43^wvV8t%;yW8)yzitAkn;f!%y8=b>u@2j0-q?xN)pFv3nr40wyJK_dzG8HLLpX<YCM;E1V_ro9qV4KOtxo=9B@udFiVgZsiNpr^>-H32xek&TtYZacQwcOpRcf<*r&LGPpx)%!{lQE?QybB;+*TL^p(9__LON2Wa*GfQ$^PA$zOJFpIOU&nh=+hU`aw39W{2q1AD~hE}L8A1oho2Zs5_GhmXEYPDo_RtUs_*F;V$gKscj+dZTP{)~lI-g`rAZpxSY6IZT#&6wI5Mi<BV6|59TL^aopaUmOd*<g2j({_2^xO0m#A?D6@EqRb?jOap{|8qkHOSpZ?FMv;=tp>@`fb5|P9%*5Q&pj?(TNA*Tx5zrYgaYi!Iur0=vQO(}F2PzMA|id1cy3s)k-gaLfy`vN&YN7;;aefH4on_Wmwpf|O}+vy9l5>gfFk>%tiTD~MYu3$fUQ9YSlw};5lm<l!qOnMVasrtrFoVkhS;mrIl2fH62Cae0g{B+@!41<S_aJNAf$4vbQ+~XtHsK*MqLTAL=hL7xyq1@t(lNXn%RXPtZ?GyZ@Ec^Hm?ufT07lgm5J<8+6XR|vWxDS54;Q%TMn}_oNMF8TB3HrvRmB)71%KUo6AmLU5?Ue?y!MaKE1EqbZPby%TEJxR5;?sUVev6naN$Ia~q3i!p|@%jlp@U&B$lOji-{8U4iyTZ)9Bd?_z&xQnvK94I0TG6}W?AYe%GDxlkwDK?^{_4@TMJ;v17<6w`h%#uv_luOSD-nK&_pdu=$wIaUbK=e6Y>nDr43sjSRqP`*-1Y9F9TiO8gH#AJm;SAgLTRYxK}5LF#Q>?|cMe@oDmL=}1kAv4_D7Y?F>l&yWY#cx0&80%A3G{mc>mT#udk)je^P?V*D+cz*IU)M$N10cS6&b)k~uO&75VzIk$605R$!;ONLAKG@U6WszDX+-dO*D7UR0&kM?4y?W=V4a+_A4OV17i%g#Gaj-J^(OY<v~|hS)|=R){CG1TA{R|f=5Id$6NbR)FJp)PdMbThWF%H?KqO3@YSy8yYRAn^YVseMLp*o@#2c-q8YLW!9zT|G6Z=@>!n<R`r@JUg5EVITWDh5;p{qtQhWl88Z&A-fpKW+55tgFCyEs;fOu2I!@t_T9`s)_eSosTKZWf1|^u3d7bLT`NHSU9Q_SuvIQUTT3ydH5t6jvjAV$L1ruNhp<jcYo}2lR&aQwO4U5Z8Al@SIuBIevg70;Su%iG%*WF2{=1w*6pGPrNS2hO1*X1xhu_gfEUJu>K9|FbSZwa0KJ^mqO0MkoL*5t*C+?$Z!T_6<9cIeKpw8<<tQxw1F+hCVk^9=7WdcO{&`7F`5Wrd6(*cYUf6hX#d&4@vjlCYxS4!=?7)$5F+i{MIqf>)ogNht8%D=Ic0oNef-+UawL>*)6cvk<UxfA^*c1T$~P$t1rAy=edsLpJ+lKm=Nv1+O-Z|dM(SKR4R3xie@F;kCcLp8_e%8sf&RRHK5wk-K>ywB+VDlDAc(9kY8Lx#b@&fOU_(exrQ$?j=RGoxX?RhKT%EU}G0!+@`kpsN9{hDswK`-f87WxDrqFZNb}HB9nVSppJ@?Uz)~MJe$AwupJQ_qAUT+dI-;eRnC@D4*GYHo;SKe2XP2<g1uR-tECG3Zr-lV@AjqaZy$FD|`7j>Stg@J)guTw<nVWZ<|EhN;p5v1SA^s4g96>&<Vu!IG#x2eR-<8-b-k^K7F+qd2inFQ0;^7TdCS_ipn8QYw53SZ@mG)&Dn@2d}4L=LUnDaQdIRZheziCMn9>7*3(_G*)@zhi3}Cm%J=h4IpRO5eNA-tNirLl>acY<FHI$@Ew|=i*}nsbAbYUO99fOEl%Z%Y*cwCy4q7H{G)xnK8fAN&8G2SV)cJD5A#TWNTkSS81Nv_I$jo#Dd0TCmFXV=q?VtaxYKr`L)en;)~5%!hOKJ0zPslETduL5?i-LXwM*V_1AVFQhljouh`xMWV)K2wj<-L_c>0iRq~(mbpm%}L`5wX`^+&KLHWwmdiwEJLI07_@RNS>#9e*DDO=a)lBs<5BR^Vbn3^~)sfu^-9@STXd?zobzJ@fRlY8l<YfMba$BGC4g>l=!DEQstLk#9~iAwZ3xO`_KxtDmoq)jCtPcsOl)tNP#eD)ywdh^Jn0ICnE7d7*{Pb5YSBOD}CDB=6ao;%_lGbt_9Q>Szb5}65{RyA?R6xUdLE?nf*@$7f%WGN+GFkI}va2g+`)+GX!9!@XYj{TcWv<WsWb;B7YHY&wDcV;|Ui8;;7GX~9geD%pq%#NjZ0E~|Hct<a-iwak!IA$LmyV_3;B>pNrR{Ws!yU)#j5L0D*=>>Z(?qr!(d=_m~)%fK!QwK(7nIgkv>g1g-5I1-EJdbn)1jYn$%xCK~K=m!n9A;3E2GRNE%%rWF2U!w|%ohq@b9(;TUT1W1{zgF80B?LrK-kIRn@k|BBe}(~+!C%Pn4{_023Kn_I3dfN5jBW`PUff|;GqNPGY#aD_92e;1xw{9{qZc9(ulqHTu_Hxp1E_Jw?4P^0H53-xjxMa1N%T}+?d3Axb_pN#A8u`W}!c+xI8vDf}^8^RD<bP$5H^q;<!*aB*x?o+Ycz4Bq`q3^m|WJB4?CLV^q?Zw(25+dASndW9{aV$p>jvYD0iCr6?a2`}egoiDo^mgyv+~$mzV$<5}}N`tjBzhO5c-ovq2StX@$Yk=0B|QS2TxALBaZK<DJruL_-G>RW}H=Z;`P7ch+8sC^o~$i<tMhU`X68ODmCELsCtR<fH7!nPkMjiM@nlf94-89J;AJ_u0~A<F(s&I7q$1zwk7doW~3ZNB{{Cx<rA(EX714_bs8{s>9vDB~Fqpc2fl#|no;=^qP!L~G%%k97&54`wXh4D%aB0f4T;W+E!7j-%1lA3R}J5yiBN=?a2o6gt;IJqTjP){cu3IpHUFMD@`?6JfK&W|L)0z6;hvm_m<sRmTS%0;N95!>zo6>%+=tbIq?r?l8>Y8Qsq_Pq6xxfCN}di!1%Ihu@ZrSi#ke^7I*wLJi^WAk9~7Y6Ra!?$kRH(7GJ2wR|pnm6=dnp}4f$BAy1W9$PaWqCa&$gYvIrzCZF$IZUIba9Ye}9H8DCSe!L+jom_gl&$Vq7Ks7Pla>4{=bYjXChfrso#pMQ=3H8X|Nigd!;+07meGQ~+}Z*KP!Ew>7AFao7dWWf)2S7uWFS#*!)S;pnO%crYKatY{H-?$mtjSG`05^ggBwUEXmE>PqzxnX0W}4taXK9c0~|zgzsQ)$E-*n~%nixJVuQz(jX%3>d_U_0oIIs5ha(yCWNzC)dWTVir(uu^B@FY96VIb&=N5y?9f~oW-`|YlVt(XTb}(^GkkhHy|4CO7$Po~n=?|-J1giuzPz1UkH8n`UZicuGz<>fM+Aur;2$a{-W(-Lrj=jNPzl!z~_M70|P>+b=6gtIzMYVRA`Iy%Lmi9eBwpaGf$nQ=<;U3K}O@iPs3FQJR13m*q0}knnue!fTpM<fhf3=Ku!uip{__Apw{`dYgYuVw)iL&s3JaLD*Mjz5QRejxeR2Zk0k-CHU8L7)EN-Q}((2K_28W@@PEF+7h0{#RPr{ZuN#bDgqcpD>&zJxK_9$H?`roof{p+c#RVR%BB%!|f{&oPA&oJ{>;)=0nh*T))1pR_0CcwLwM30IiU`*M>bY<|lPiGcLTopUpkAc^7N$;mloPic+3N>@P@gJFqylh(1|@sN0_;mEAE7;-M36GmpAz@r5vSY=3zjOix{6`#Yq<r7@gZ&uu@k7QJqQNCH*Z<TM6O=E48$6G$?w;O%C?=%q)2ldx2eati(#c1v2^y&0^L24y+dP(=%lRA{M!WwP7?7!QKzJI;u{3>Ui^or2J7-x+>f<&J*zWwTzUg(sOI*j(^MWN4GAy!JS)#HUh!thKc>}=&c7DkF1V~p;-6aJVclb38JEDwCgut2()33hus%*4Hm`ysK~vZ{&FbIJ<46w*6^;U(D26vjzTQF9)itc_JwQ{?$BRiT6NE;ek$!Qn24^c!%aenVTq0?I@I5RU6Ar$e3os!-C{9oGV33@b=4$Ta}TAbM3zFx?LcE-=7oz7Fjnv1D^gZ&_LC70aqlR)imVH8r*LWmS)+Qqt<MXjMDFO+I6Hc=|><Es&?f$p?WzPJ$+l4MCUg|Jt<QYLk2mWKH+-f-?F34XazxGI5AcZ$2&mqD_cAtIcPk)1p;Uc{lf?!GyWjgAs3Ly2w~ec$%PnU>i*^9_yA|KG^+WSVadkxZ38y(d_?#4Ccp{PT$6^5%{ZBC9M+lNDvO>%SMiD<_5`TVxp(V!<VB1PbL{a?gVjn0=a1SO)wV|S{lVj1Ez#OLFP4C078c!u{;9l6+Pn4P&#}N3>aP>fw-h&nh*2avGMwDCT~)0LKD`6Mu?l4qD5~LYK;(N^5GbA(FB+_r|Fx)xs0QaCkofS3EmIaQ~0XSklJsj!CWsWpW{DECqDcCV@H>Mxpd0U2q6<HLod;0Lw9WG?P1Ob8ga=8JGqlP@o*ThVU{iQ{%_R$xUo}Kh#{mFPADf^p$;lm6b6H#J!x+X)2%3qufc7&hNm=G1fCQ|(p1@WAp)8xb*qquqN>n_(omQs!blOOe;(mxEQ&2rgbcq|&5`2VsG(m&y9Rng9S`M)tjF;=2vPqPA<YeiG=SuLwsMMSCMUAcY_V8C8VY2gB_cdo7a|h{J;GsuCQ+qBl?GKLQAi_!1e1;sh5Cvx7Kz<D@qP2w5%l2z0^RA}h{5V&bh0<wwkWPFOxkMPVx$vm>}_r&AEYIjJBnAkKxv{263NYtY$7V`Phw;;AP|T_@RFp<85!QPChNY+tDALT_dRDFt)pqqlQmBrDWmarT-cEdu7zjRmfNw|hglL$n<OS7mQj?;Q)Zdt&iiwkF$?2_rmV{5Q`uBm{K?>;)y?n&XM9@3!nG=J8Yl^gibF!85;<#P!eB|f%SfO9bC_{sU5>N*BLDzwsK_)owDap~tVOPONoQ5xcUdxhIFaaL^+j~yI1Gg`)|k~8hlNpBW3HfrTW!Ep;4F%#ilgGNRP@pl(gkClV8I4eAqU6SQEjk7mZoLpc^Qi+C?+N*3d7yDjj3yOU=~LzQRrDBPH{18sIHuc<MJ$3UeQkJmz@*V4`k~zp|n&6FNj5bv8av~g?a<kxl}w|sxyK!Qb4$(2?!Jh2=H;nVp(-2i|zF&X7X?NmjXghKxhmQ+}n=ZC`<E1H<UL|lm^bPdULzsm0|gt^<m(zqtP@46_$(ro3H2B+LAhX(fPh%nfoD`vScDMUr`HZK91yRyr;Fq3H3KegB=4g92ksqh_RTKoAPPAoRHNSaFpQ@d%Aa)F~)(djk7eGIbyk+d9Ne-<H%dGs8@w_34>+Z(+TBU>fTev`@SROT|R`E+$eF3@++5@^vWq!$q2hYx0ObQ3>0@JL!m5jGDSBA=~fnm?s}2U8eK1Czoykm^-1OVGM5bUC&{IKOIuPNT+WB|(P>!}eEHSZSE69dns`Q@-!KWIv{Uxa$%L5jqW#l)GCIHCJtphs|22&!?P8G<DfQBNy3dYG@rq~o>c|<7hbxp?!}#vcf+eVU?9my<7#lTOt^<KcEpc&Kmfgl+utpK_D#N_Y0rRG+IrAR5jO!su8s7#8M^lA)kY+Fp{&PnXhw=f_5->O$TOiRb@x`a3R*8in#klvGGGHuoKIS}~VOR#T&R~>$NEulLHl^c8GV5lX4GM~h33u;?jovU_h|sbrdsly8aB`VB7@bMDB9osz3Af{tWm%SGqY9Oa@KzGnxmL&G3FF?u@l^4KiQJ9j7LLU`9bF64<y46Y4<bxhm>>ay!iBalv7#%&QnP%P&3w&&X2+t?Y=)67RGT8npb&+fxR@pFNgbnQe6Kq0a@%Lo6`IVTPsg|ZF-n?gr!Jy6mDH672nP?W&d8u5ROE_t(o6k8Q?~$C6T0(%vue>fw_P}#bF*5g%;21Zkf0A^oOp-;QR(+f;ox1SJ2^=5o!^VW)d7RyMZu|x)xT=N`4+xQ9g=~|KzePD(CpnGZ@E4zV(`w*ZB=lp9wte{(*|Jx69{)dAXw9IhB;*25H&f3sL;d&zewv>aSty9BhWyDYf1`ZeZTnUQ#n;EJ-)>mKcmYj(aKO-IyFyoxdlG@ChyZ&;5iIO%+)md!>I6zN@{wK@;gsMKmU3HDeyloojOIbjStb%%F@=${=@%M+*SxXo_h6=C)esyUi2SiWnOmDPbaq4*q6fy5g~0EpH>Jf<T<UKREP>)V*{e{m5U-Rju;vZ%IaE0c^NU|B`dwY&i<=sq(C&48d!7*^Ew^YNKexho(1EA_Q?U}z=22viJpzu5=TkPG|ZM}EOQzA=N%xpX@5E}q;Eki4PJ@85{svFm|CJ3+6XU;u*DX`2r$xFFY96scC-d9Dlh;e{HJj~`rNN3Wd)DBxu4DEZcbyn8Xn0pb2uutsF>)CPmxiea3N0glKab3Vj*%KNso9XqX!Yq_d!SW)sUWg1*R#mTtI17Yu42$u9z#44BZX4C)>!jJL-5?vSg@_wrEKrDWuuaTl2jcr!(?E8X~D2?x!^-FmQ&>Mz51qWE~I|NIdYkqsxUq<e+AbA<>9#M54@-5ej7<4IR?(9?K%jJQbA-;&dgW5`{Po!dwxk60)v8hmh!U-A3d}oUfnF#+uifC3o-W!(+qvQgOkkpwUbeTng_)^1x`UnfAftL4^kwya_W)6Go3b7$QB$v<}k-X~Xw!Pj4iIa#gOUdDOQz-BORX4~e}P<bv<tkB`!g6%co+OE7xmar?t{rvir-(Vq4&Xlsotkpf=Hh7I%T3yuN<-w*%DrfX4AxtA$mYr5{<cO5f7=W(Ygf`&P`R9yP=QE{&an=lN+ZbpSlhK>p}nn?u(47sS9-wO)gMH60N_$P}%nAYy-dffXw9>-Hci<%^!A}&1cwSZJ$eBMU{1_%;UhRsnfLuDBx02zk&EGjMpi3m-Jz%aSsQat`f_~L|py8Gi^EF-Z5<X%9z*Wq(r#sNB1Mjp2^q4Am%D>v{{N*fK(@u6}-P$cj@dY?`wbetZDaspms1wI4@a6kg4`-8NO0#`-A20yQcOmJ~h1@r<g;2$^ezy!bnv`oZ&55WjFz{psD23Re@S&%R(xO#vJI7mmp3*1wz2dlON5P+!I7J-}%Y3zb^GlnSe=wms+fC|#f7J)?V1_1z^2E}opArJ|2yJd#xd5BNh5>$vl4M9EPA7n%Xg;r+wg)1UPOem!?k&}o@wGdTS0bH=)*Q7u|P-G=i9wr^d2W$K7#W8`C>w(IvQVXYq(BHo6r{4z@CTvsMrxRMQu0@ydlI|437-PKT#kQe|)?U#2<E&q&Kg^)PsCIsYv_~?|w{IUFR3?;kPNx!53a=ZhOL@s?@7HVAhm+pRt+Z3Z3h8_rqu+VGbP1{TdZnZ>N*Uu--Q#sZ3!~S!a6($=L%;Bgcj-^*v|ph|`Y!9szZ|-x5JEaHjsIDzo$>vuSDmqGwUti#@TwQA85ee5T=i2g_Y1zAv&LDioYr5~Y3+m$XSI@6=+-vmB2uT7UNtj$XtqeeKnh@qzy=s|$@B(4r3iUwYT;WGRikx)^mQEU*4&Dt#geUwNB!^b$HPdDIc6~EU!Ik75;~m@Pd{A;=}8upI0q}}8C<8{a9pWdf<;?!V;USz@_aU-3A;FKlF*}jO}Ex}3S61?Mzf^+6J#b!(g{2|pWES1XT-8E2HWmOB-ZD)MFK`?o*N!Wr{hM}!)@?=oeB=G&!}YBnJF3o2mn9>qd)){9Fj=n@n|?0N}?>!G(R+=NE1pAMToINM3`bC3Wgkk#t~(VKmm+kBmn?}lcbf51<0BhahlD)5E3{4Y-rZGF<#$EzP8{I?H7_KXXW+;uRoygYvGG}S)S42Mp?sTp^<=jj~GzK{EymPgb$#6f{MwcdV#qsJ!X-+Hr*NLhrL;Mt5~J~9BdjXyYl$tJ8$gA>qNP;`9C5}VLV`c$*jOA)s&H3)x#;%57#~j`7hq%;1lZaC{Vpv{e!eJC+jDO7%)?N;M7_0B3+rvF0N@_*A%nRUE=XZTqJ-}$G;)4G^bnPC}|>VGqA#J;PvRfesx+LyG(wg6oUIwy~s`E;g`!X^6uN??Xc#HGm(6<-^nsZjR5c%gkARuiOc#*)%}}w;w!n*!2FnYL1a!Zph{B?G^8);I*b<{5P~-q&RL{Iutut(ir)i_?~W8R{@dioGMFGJ9XWLD7+!$j;JsX>v5Y2Wflrw0E%zm=YdEjU5MvH2JF<eSR6Z29Ad>%TUQ%R5E9eD<VFryOj}=gR?<bFN{Q+;uD`@VTt{`V?l9=lKAfbR*T25K}F)ZWy=lwA{yU1WJVWou(iMBgkI9`$o?m2uVRKB&?vywc$PX1Kqt0Sptj8ov8LcEMn7V$Eym!pPCXC8)=n&RDHv7O|Y{5k~nsNu5F1Y?F~Z8F@#hu-WZW{hzV79QkS$<aoLesyZ;^xFq<_6g7?f+svQb3*hg&{m>47mO0)<4QxV9<PASNY0t(Z$2j_lcs!kxb_tVgU+f^AM<M{y5TQI;x?o=))DO@oK6tcG`xc=|GxBb5!oaU`E|N{ZUjj_&)uS98XP&BkS2Io@txr7yb+VnKc{^rpXQZRf+HdArNdFRSBQy;qud5?KezF<XYyJD2V_t!ox$hnTr?XH;pyR10wvz01p2mi4W1*jgq{)M%B3bX6>i#0u6T1=={15J(;?H($#oFmGu{N+g(ZN-i7d)yWWg(w8Qt>#3ImJqc)|(dLF6Ef4+8pkNl)oNbA-9Sgh|ilVDxWxEaGQI!XQz`Sn*UYak`_MEF!}e|9d4Dg<7g@)16Q0?o;Z%wXS0aZ6IE8LZ#yNk<Do{@Z?)16XB8C1>$>ipfp%Z*tK2;*9bFhjh+%P%mK-MnyhL>aJvch$!d-$z!N_?Dm4we0IZU%k&j3Sx&)%+I<Ho6ubS`429Z-9W_Um|A)9hk6iinDqX%5nV(2JRAZHCa@4;*QeGJ(HyAUr8Lu8)=_ud;Y40F{Hv_q6drB)guk<?vz+U;*=`?hESc3w^3#Fd%B;FFEsVq8Y>uk!{zgOa$%^d?vmHv|S}Ck#vl!5^Xs?+3YJB!qLEcc^lgyzlH^^^Tos<5fvyUI*2IFR6Qqc0rYek^EN#AZ?UR7hB|kQ^MZuQS<mCj{}=OB9<s%qNH1CP?G_7+Qj67;QAABCTJ0wRXbmN+!Sfe299VHl1cX9-lDrE+l&^Lu>p^41UiY}*2F@aow41{Pl~%!s_&X>8EXPH0PdS}M3nf25sZL}H6R7nmX3X}na$v9tWL4VfbzPS)V1Egd}z$+p$aS~`w411>$8@K%{|z+E>M&64`qonuvo#PisgkSJ*ljMWQ6{WUh5-YnI)Svj}%pe4qHvfxJ>sXP^fhhN14Fuq9TmETk0e=fxt(^0fo|wB4O)}1BGa2JTp=42i<&NTzv2M&Frj*NJ>OsVMvroBgne-LzXJzKo3B4fXHp+W9Sk2nVWv{=&((34|I}>gS%3NPI9yMxSVp{v_)T-|FIWo0YSH(o7_n&2&ZGWSlZ&Fv8sC5a5C`OZpAg%XkYfx<l-m2{jES{l9T&KLF@+|*p?WM3?d66ya`-ymE;$QBRgW4&dL8~G4WI>BO+I5yCZ$&-eGfvcp6gC`gu$pi44R;k<&w!_=Z$YcrZ&RTd?MYU@>UQ-Xue+s0b|dUkHH58wW;KrZAS6eI14%3OV^p!Io0ZP-?Uk_M>WMAhY2I2||zO)rPXR<+0nL&*YSYSdvVBs{#aAO(*OxUGa*-oALN?Ctc6!z^FP<K}&$2YBZ>ruT&OG0C526f}7-w_f`tnwAPZN(5o(N{ZWJNe(-5L@U8xg{#eCt2P(-#pcq%7zCnx(7jVJr#&GS_b2ve!00uo>^bvg@2as#6r<p<yKaxv7BZp@z4I>7oA&nbrf#ACtIe!M!<rwZ7#Gx<^zN$abk4fp`LAkBZP@1>zYYPTz54yF5R^I0q;Lb+U21zrS8cHgs;MPfIlY?W{>xY}$jzXOwmS#%P`|6t?W(U?Of$a6EGNSguP^t*wk&z)d5T12y$96%lXxB~fO3+Ek<rLVjP+mZ+>MeT<mZ!L>)g`)*qD!cXYv@ps{`A4t+1mG~D!PeGgPxm(9tMS<;~Hdbyzdxea9=xK2ms*X_|%A43_-z6qrIIW0~$9GP<LEn4*86-7izBm$%b2tc6waO$AhFJpIDzP9QADkK>QHXc%qkCzkDGXHhPpYAyf5r6oc6I&IzDwjDHQW-mr`<g6~0e(@Gbnw%M|(<BAlrIaRLELpDIpeNi!QwS@B&T$2E<l#9?hWsa9*8F92bGX^`tCR$U!>e5a$*uA=NYb7WF;q(MMm=;&a)}kniCVt!GaupH)S$#^wbX1(2!h8hpnn;Mjg<39IxlSwfG|<R;PHOUV17+-)jaV@m0rCVFbVZ9f(aPil!q-n=hAVVGJ)jeDa}hQ-b~5n1PuqqCi#3-sa#486BSV#|bP8k<b4livNQbi;J3en9%bey`InDmq3Z^Ej)`e$?ir(F`^sBLg*T)|6l(s6lyIn!KRFDlq7=Wy>AU-11D|6P^vSk8M*c(36(mu}_(jics#3I%Yl%T%?STlmG$GcJ=<@on|8AEr;cvPvr9JxEzM8HH%Qa#L|YFqk+QN2mH-0z^nSPyU7k}&FMoc}`el-44=HYQGL6Tv56>I!&(Ve`~a$}l%&QQFVP7I1RrocDiN^b@W+fUB)4IlX+GvwPnIe+yY^=bw`*rs8&%gW*TFrlYm70c!SwdljV)f<(}h(CBNXZLO!Cl5}r)@eK$ByX^Ig4e7pAAh4qd@VXYCZ{i1ja#eW7?+x6V##*#Ag$zVJXk&v7E2Q3Q_n8q{`eAvu)sRQx%G|MIS6@y|GHPxsIgE-1_%TIwtbY!~2H$E3b~XHjmizVe3Kb6FpMv3;2GAD7RkQG(Q9>!CTP5OiJP&(8CE8ywY_Xshk*KA-xx@Q!7ko;i<bu{s6Mqw^s6~7*&q+C`E0b0j=;h0IlwQhWnpO(KSCD0;=M_0C;K3?k1TH>jaYh`*rHAL03j_|ch#7Heru&U^BlK~oZH|TY85R+VWqfGb!7CBJL5z!q$-neWf^p|9plvJu5ZgVvXa?aF9Jgn?*flSZjdMnWO8hGzfwQu4jpTnOV9f8Nz!@l~-z{Kd2+Ax$t)u?8^m>x#beIn|0`(bH|L-~I_k4^s9?^U(y|O!$LXDr|8#RM?C2yqh(6SZ81VyA`j;<n-yk*Xo+}}dt{(iExm$DoUeyH>R1fXvl=e~!9yAbkRyYd+7PDj6!-LAkd!q`0d5i*LG#EA$}z9|{QNDOKBP3?+N3EmO7YB1aj5J>0u!`RK-gckoqp(*VsQ$01<*=16Y;s|Nu1%gm(fY9wN&~lWOBRC=?M?tX!%nuXZS#RaglLU7S8md9}0{c@*GJDZtqEtzXd%P!{Mo!@0fd>BFX|A_J0}>0hbU9jHD~y&~eo#Ho<qE(0C~hx~%bS(j9;dG|a(Q2S0=GJ*i(}!A@@d#J-1HR@ua0vFjY8GeRu#m6i$th!T89p}7V+HsG{R74C$(#&;k<dlj`+lfgmkb7<q1BTq@9WR<J%i`O3*F959Vu52p!4U)P95ilF;EYM>`<oISBY)bHhCxdru%+=ANDmYN&Q#Swlk;0q-mrhb<&pGY>`Y&4m~41{G!fq3$B&?2luYV5q8RjU+KgvR)+GfPT1Vy~yAV+U}LA0cOv-F;uHXLX59^JO9a36cS>S#^8im_J#;kVb@gWvo~Zk+Ks3rXs$JnQYT;E77&+9(*;)?^*s!&CWi<`$g!T)jD3m3i10@P*+n)CrB<sIYn260&JbZGS?@u_z?@YR>=$yMF4eO3BW?+jBFBc^USk|M^1x87p&2Y`(KKXTbvue&#19VL;f7Z&|4s}$khnLP>ZIb$H!T^X;iqTuP#~5fNf=XS4r4gb)ug!t45{W(-q^wu2?AwuhFgxT1p6?Ez83|g*|?vtz==>gJ1w~d^>4;;zf}95QhQFIYBqE?XEmeR9m)_Cca2Z9dV#?E8}EV|RyBxrQQ=g_Q>+)OmsD*Dexjn-UL1yWqZ?}Q%|e_YFGFEtzac5H=qke46FP1Ry!hM_I;{FATc{x}ahF4uR{$KxkKj4=9DDL9?7{&7#?aG;EOgVG>R#(nbknW<m7=KU@0D`U>v_cNy3^D9HNIiNyHTL!$BrQLq<KSglV{|3%tbU?0AQ_ZrPRaGoJ!9BEM*D(*k_-&yV5kf>h5<cZRCbUK8mo6imx1RGkr_>oS!lIB5W@_K)-W8m?7}Ie9-Atpsz$AsAf1vWsA?f(NPM<O75o%QY{gl_JB!J0R74+7dinpgWq^J@WDm6c+%HqxOHcLq`Mw(xSJme<L@u%3LXt1mJcPP;-b(Vh{B}>5m;TnMU!YI20wv;CSn)Sb+AC0udql?qkQTGFPkpS>*>3Ulew{HSfOT%UHhm1KnK4B(%Ov9;-k%O1tlBmZWAv8Ry|!Ol^JhLfDtENYnqIt8<h7ED5->65?SH4$wAs=kpVqYnK9_FwuvTdx68-GyO2n%c2s+$vIdAEm1Hb@-IDokQbaaQH8Nr6EqiAN>zx&dIQ;i8V8pUX`e*CbC<4ud-TH0_Z>dpfHf!fBLPsMt@qCjPPVCPY6*&{2vSmnHS|I9%1oLK&Ys0*_{kl2c-{z^4enpJ?C#-<=W7E9QTC;CmypUY7mPO%B{xX1r7$u=vFwK=dR01+z^%t8S5pp;3BlNrQwQbCQG?cYa%G(#;V|m$;Q#xbg6cFF>I<w5TIT}W~z0)-Xhb&JkojHB7?FkWAZ)q?q-X;jVaW~9x9Os>*cO}JTVSB~id@*%2aZg~lj6*L>U1ri&?67<$83;ZCM*!C0Q51O}(|?()kugA-RyWsl;oBWWP+RFPDzu%4cRvQKCWV%6!w_l}IziU}ES!fy6Ko9aJOyS>lmj*fNUaUa*vVs^Lx{?s1IJr&HU~MS#4IQh3FC8(Zd?u9IMFcWd5CFm*)3H9%{B1~g-Ppj+f=x(>_Reaa>GoJYR-uq+oJ;-&|?}pJ1jU%6t?xjNkc&d3n^SdX3<ec6^MKR#t)N#9zvpq9MV{EHr>Cy4h-?tOK{501d&FkrJjv|Z@l>{3?;~+Us0o*c}6Hj!L1MrZ{e=-u5$mwP={=A!B+9a8{*Sv`i40$b2+ycC7XpB7*37mLd-}E{3cL4hxo(Sarc;tjBRI`c0e-~(MAmxawxvtJiR@)x*)7h3cRLQwbCXgi&gH`n!Ghx3ZvkJc<-2G4%)3uuxY9|a8r(Q+<x3j@nlrel8LZ>N}4GvKu%c-JCWiuZ404RkDw4iSq8~{prB^9G|q(7_eEPnKG;DjKd8M^`)oP&c~biAu`*Z7gMg|^fvT+O+KY-$=%6Z?VX?L`<eX8^aWv}I1D9a8tqF;rs_O;K$^ZF++=LSinI!gC-|Xl!u8~X{v6P1Sv(T`zD`-Jv%QAqvnnvt3W}ZR$nW%j3_AVi0T1if7JcaUHq1|a53cMYyQ(*)Zax8`t^&5G`>6FK@7)QW`64izpY!w5yTWV~o+5*BsIK1;jREzl}Y0Jv#65{cMnL}}tB5Bq$aK{5@YZSn=`lj!s004j8WkK`Dv;%pvA-Vvs)90m8mh-rv7xfnKvcs-mYPhjy{5tlipgzGJJ;9+RZ742dOfUQhH0PzK6h6vl)f8d9U4~lA<Jy|=WWYvE9#QMmhqtP<XRx$ojfCppyg}dvq+qG*?^O4z!|FdEqpCv{3OAB}(JdNt6*4)f2#U$hjc4<lsw`S}GT_8mG6SojMGl+EY6FN4oj@-OMJ{|*iKsVCav_F$w&DXLLKLabnEMmSO5W%GP{!0!I37lO@~L4UtpSG5VJ;Ju!DnQ4o}^g|`c8=PR`bET_#VGgAO1Q=kT4@A8qSao`G-QBOhs?@G${B4?-LK9DBXuZ(A>%HpWWMxO<pMJ27&v$3{vK}OOSK`oF`929mmS5Q;s$)<{3WMU4=9lKY19<b+%~i$t5IAWVH@pY$?ezsQXLt>waE%_ueeyAOJCE+=^f)%L$O2O^lv3m1vD5<s($J7PwC0SOep!E*mXu-KbzJh-7cpEZDn>?CLVB;|f`4-38cY6^dYo!n;*CI(xbPn&gG7F&(Vu%xGP<*m5*+0npy*Rkej~@=!k(&>!Oug&2P)(+{qZ&5Qr3OLuMfLcMen55|Rais}0*o5TONOJO|`(*~KR{1W1+?HQ#=LA+{MlHupX!xh~b@C2D%91cU%0?7K^>Gm*m)U>)U_i$gWYz<oh4sEOEjoJtT^v<ND_0JtaD&Lx95pqzXf+BuF*=8%vX$aW#R2eD1tE>j3IjJio3q<NNCK=wWrBE+*rA6k%1ptEC@Kj3DSfA}Og03e~Y=^ZhEAn>4eaGVrQTMz+aECD3Q2GYdIcK*Q;+<^74Z-OJB|#bXO44Rb<*bW%1M`FkD%{o5lkt=kU^5<WoRq@bW!5x+mdDzzm7!#w^lktaV6&@@P&1A(Q`_hx^4-QwzNPr3W``q_Hl&b0tOTJ05ab^MwP2uSbLEV1-7RR~Gya_)CMxonLs*xlM25sVi-81aElhbepiEdXNyu_?#SI%5QD4O)x4%=ITsl7rMXfAKCHXNY0b6dMl&i^!bmuRfCB*nfWx{J5YzpDHQ1}kA`xbRm0pXXF>L|eR0mdOVVWx$zhK9wZ{9hHjC}ht`m;)Hc=(7!RUmc0!q+}UUj*wN-vZL^j*FxtO(A(ND6V+#+{a}`?*p`;FSz`vA&EQ<;qaEe4IoNKdpa%ljz_j1H>Cl=d34RZNFr1uI?kdoZRj{c)ThGSriS1;$86oYRzO0D>104+Mvg?ou=oim2b2g2Zgu>DREtE1+evitB?Z>4vUbVAIo5)ZIUk`g_(5W-jc<bmcZGS?tQ!j3%=wW*(`Au@VE8S1CiEWAsL903~GO4vyb2e6WicQ{w@zN98fK|fNK^1!%_}wV1i_}V&2;L>c0-u1ena3#c)k-ADHu(%th-_CzG3B&#{@6tCG=;ki)OhP}4ED@RhD=eLrf`1!{DnAiSg)9WFVh}nL<K15XLQ3=)ZFj8(;2#2-jTjORz*^L-yHB7?HZNB5V<7@@a7~fbOTO!amj@{(a`|Rvs;MEa6_Mvb(b)9fhgYOJzmQC2GN5JGJ(aq4<Wsm$8xs?>Ra#_V-*-SAn`$XJ_!u<$C*YaB77VI2dwkir#6*AsxLq+9vG}s47)nB?+nx()E8(dM&e#pX9JR)r~5H<ORz-CNXYIXb}bb>a!Fd|=mog)5wXpq&OB%abm_7+*T!h~iH5c(FgRA3dJpC;8?XEFy?rRY16S>`nks9_Yr|6P=+ZUebbu$yXxdFVZK@$n27&AUBn4Q8gX_Pl2}St<a5Kt_e4QlK#q@9#GAH4{uC&nc5pMs;w`i(tJ>Kd|;#>FpIbNQsAa7(ZOv;upgR~>^3bjOQM*Jls??*gRuA^+vmPta_tLW3n?PZe#V8wC10k2&lSml6n!ih+Pu@tFm$AmMndTdoXcv>w(q+eh3(vBRQGD9yZrWeq_D=C0f8X~uG*+>r`)HqNp!UkVass=I0JV9$vGQs^}7(^jLPk4Oku1W6m_y~dmGmzVp;l9ikf!C3(*7MD6`rajy?Cm6;-Nqvo8*G*RU4TB}x!^|IZm)p|P0wjz#nBRri|6c~k9$te22)@?y}|?>cRqG;C!>{KNzb^q$E0Tl+2Pz>ez6j26_~dXY-JE!3kM*9EIBy=E?yyy$<<D-(jCLSSDi(~>Ank;p05|s)7W$MlRbhL;N5lsl}gKjFMDdG8n1XMV$5HbGU<tst+9#5de*s`$7qLSi<PZMt9_lE%VJqfC6O}qz6%uTS0pExeXOLcC3wHP?r=ih`+g!I*-sLB7pxXT0xR%!P5pIHM1J}EM+hY8V8Z2FYFXB0n$&N0K6`sSeH-f7&3u}EbK_0Tk_#a=U?fcmaB^2_?8*_2R<y7-77*?68n;eqU)430K&?05&Ok=pv(hHzSpagXmzj@MdZ5d6@?%wct?I=hb%~a+7lPtK@zh^&7MqTIVdA&H;aokK*cHiq`o$uE#I);8@FtTA++eA-AQZAWOGT>oo(aR(BD>h^!S<~ZiSFo&e9Giv!rBfT-b0b53s4qdy7tC-3?M4P=p!9N!2F2To)Xj%R<-Rd=OJcYMW0UevDV)7f{CGIT>(2BV2&|N9C($ZMbVhSI6|c6k%hyySYPDcYfDA2>o)FgK?6kqIV?rw*gxL(iVU4PU0O_CD2fHJdN;8Ft77*AISez6a4MvjO8uFFHyYgsHfUt{aU`o<trKNeqTlm$jmpr#Y&C?<Ii{($J{dp-sT%~f?Yz(v1K*b)?F1_<@;3(}JOTWZ|2X!=!x&?Vj>U;%N{-s|g2{&*pE~eW;xgw&<_8j5L%g`ZXBiPlJJSkIoFFq2t91L%O1(vF7TdXDizo45?3(T`rl?Km9GQUk0ZJu;6`_DA7XGA4LSkhv{bvq6PF1m|&o{$iD(PXYwi4lhx94y=PiC~2*pF<2n$-dRb&hteKHZd<om>GHzw0;7)+~gVOYrFN`t>@$ttLsrUv6wcEph}|qQ#XW9c243O?pz}+vRe`85b@E-QHus_*TSE)B|Qj(6b!@MW3K@hMm~3cm<oumA6S=_cy29k`+mwF!XdR$%}})g6Mow4uj2s{C;bpX<=v2%inU$Y=`{D0G?l!m{{LZo+I<SRS$u<cg?I1r}Ao5UA5I5SgoNP<m#gtBd?Yvn_33GydZMPrdeu;Rf=1x$Yc`{Uv)mvPTV~l*hkz%oG2p4ElDa(<N_R?9B4Sq4T|pVre;v!&%Wq1EoHcxWD|<#GfPK2EXq?uLDan%vK%Xf_`_PLUW^$1#BrRR>xwpnTPgJ(wkjz^E(v>W(9I7kJ%=+9QKv_eBse<~14f84`>*;rV=O3)CRQGe)$FsZzY{-Z98`VaVTiF}@@^1hU$&Y#x5LBghAWqs)1YG0Vv`#;)EvTCH;l|D1&R?XfLzul7!wzqq>@z`8xXv6NUQ*M2(%a>4Pgwk#v>Aw)sPrj#0K@MsSq}3tL16YR0X{4E7{2z;v2LF4N$2UN52p~eV~<GE6GbJN|sto-#ny_`-9TTxVqGV?kOd0*E(zal>W(mtFWG4hSrxy)BgvsZ!-nFJ`DEF^$yFpb)fu8Gr8L`Q|)k}9f%8U&%G|zB2?_T>FW)|556i!vP?T6hzk~LzI{Uem22>Xl%|6c*CD_x1)A%8&+Z{&IwlglnoY_#n^I9d64hz%8VG%~?CTI6zC9ln4dV0)oU54<!%(Fe`Fw%ggt8#enHdPd+z}LmKP5W-7$m}6m!v4jkjHO2<;(3Ph^*jcdroCBnh$Pv>2^U;bt|zi%qPQo^-2oGV}Bud3jz5+jW_H@n&$1c;fSYXxB3-!h4NCMx~wL{>_r!XNlOFFu?c=^z|h1hMa*?{fADc2gGAjLa*Kp{sHDe%=N{MT)TjcQs-3Sphr<mE6@=7vKI>H2>LZio(uSKn{MBRIAYg;tlGh%7Ml1XYk@&9ou4{(1GEV4ox{Kh-SP8&}65a}g#;O09nb>T&UX04$sd1GE*3qP0gl4PYBB4!i@2;86-SoJuE(*jQ9gA4Y0mwC##VAsx9d0n#(!7{)t>Xk)nFjboY1ZV3)mQ_sUWg%h@oMCw(4}OBzy~7LZME(k8<TE-NF?V3F|Bu_gcwKyt)@Z&pb&W;4yEotH85BAub@Qc*6^SH0Mtl-NsV{en$eqa6qIoPjLQpwivC$p#CH_?GtJ8ncjXDzJjwc!W{+9nEyukAJf_8O6TxMVQ+)Hy=QMn~Y8C(G{N)4|b@P2qtE;r>I!$}6*C00P)%h^ym*6P;O4?Y6f~55=%*oRhE!<%F%|4OKEc;y{`!a`moP!z+A*4IsBs^tsp%THAF)P8Z-YME3y%9A|B{>vgo%2gjpKCcwI<Jm$YNG(}Xt9Tu<R29IRhwi#M9veM*D5?8ZW;xd1--o5%lRSmOL<Kf*7%M@w>?6sn`uL5yQ7$|!^1E^k(lra%cZcsz-dIf08w3%OjUALe~!-TJ@K6SYFUCSPMX^>V3I~*yws4gHi%dx1^W?6<V(Z+iBmZ2X>F((p<?uO{(Xq)2(%>L5ya-0I%l!wE6dA^7(GlRy{5Y%M{uj1y3UN@_*O!TFeI_dG=`PuV}5{Bd={{4frcPmaTvVuT?Y`H@;qi-;V&6hfQDy<toCd$TrFLC92MA{paYLatRh+f33p_1Z5ak)u%T=f!4*pr?vxm&BA|TWHGcGL(*)KmiDgTtT=rtrC3+9>WxGr*C#?l{7v;kjCZSvtQsiejiRF*R3@4+{NpCl}U`54s;VV^Cj1<M32#r8J*ws3l&5}U;xJiSKX`0ghC(}K`h@|VGpe~S1^C^(;v=mfomX{xa^=&T7o$ctqJ%Mn$d=o!dJxxach)E-9>(VzuR{^aSqzSldi5KL^EI{ZVKdUATs{T*8Zxdqa`NOMMS1i=fmN7-V9i9J`Bl@h2s}PY`RiFvtZ!#WTxgc~(?2{?4f_$loD3da}p&o7aRjrjeOtY35sVE%`5$=Wb8PRP2e`z7fR(SKrhQZAMT_zehMCjKrvrL8452<7->x+F3-&i+%|5Ja!kb#MM83xn<5-X6#lCKnTCi%QNMhcQ)tlN!J_T{d|Z%u+xp*O}s9ab7}pBOt#-s_Sg^9)fyuXayL8=Wb>7Xfk=&H(auSXEV)gTyX0JoG`BH5fmDF;`I58?S>L<#E~PmT4T}l4PIAx$?9;^PS$>U&^5XIU9_5H&cx23bT1k4X1zPGQ0#hSHMJ-*|SukAIe{J#Q8uL$eVAr$K;_SPhd2r`$CdQHR_!d6{}}ZlibV2ypAbKEV_3epi!HOOH6>Esy7hhoGDSG1D12o!ej&i1Ml`9IT0meA&V5s)GmkO?N0SIyyhIKrUG4>8L$u>%<b9eK|bwCCd(fx5hR4Gh<~t&pOH`k?!e0^x{nN;guH7Y?BB2OiExS8_za=~N22<ys#u2ne?DJv9aaKR5lqSyVl)bpQPM#9>BBV>8p{xz3(qyjjYNtIDk{dJ+N=|e^oTtnPrlo(CrJRhvs>lMt){A>CLXE1BQJnQip|N9>c};Rrh>Mft4IW+(vu}J@skiEMj8MW)4#Ts5T2NWi?)aVze7(Iz#@PzND}xk!iV+KVGWvJsX8;*$nxmFR2R~&2ymvROD0E)TwfofbzD*L!<#tgV|L@>b~)6t5)(qsiFIcHH{#Zv9Oa>6YTfQRP%7gp2QY!mwK9DA59{S~qsCG{6hN$Q=kw?^wl?4<MKxxhpd=686(@jh^;GS0b)AIU0%0KTjr{c7AQ*AFjZk<O4oS8O7~6=04LO^)3H<DIKr7<r+<Obaj`4sv8<vtr9xql0)eHNSR~d~_*wB}Tu8K8yfX3lcHr!HUD}L~4KXGAo7sQ0EsAv7?2*3zCasR)M#lDY4K0U9{r3FSM#jJr)g`G@GkQw3vQBdL%#kgTETpdh?E5@N7yb<(`E}Ogb%6~2J+=b)#RLjx$M44DhgzuD-Ko5hW5Coy54~X6|<W7c|ChWGaqx|AF0Wr=Bp1{qiaXjWu?)3(r6KqD^^$z}aMdm9mUf7d4^}=>15T+OjK)7=ZX<8KNysPVNZtWz~nz{UJI_Z?39V(zCRe!WEH?t0sJi+e7oxaliUd6XB9~7Gc#~EgqN+P^3z6#iQFLKo>GAuTBFntXO;w0GL{Y8E~$VR{A242g;x~XmboJ!sR4RZJS*LaVaC<bkZhsGWWFC%y*?*CH2=k)%sPd>uN+fOZW0I_KZJDRGsjrOGTI9Q?sfWxBd(C_uBLd>po(s8LwK7Jfa(W8)$><nxwm+%`O!FYVPLRJRiG+qLNW?LOje6^fJ&4I;0Z{<Fu*Wc+6{CvQ-kg_eeb*K$MaX!04ZZyDPd%&CAmb_iz8twYs!cVK?8}u02hpX@iq1<}>-8#Iul^55}ysG{~S*Mz*3eq6uB`0gpoQ!P|b_7(fkJTcn9d*vlr_d#6NI}m)2T3ase+lE~S7)zl?|0VFR0{UAGVJmu20@bY2a;4d@PBbb49Ms8aQygRD6^Y{L2^rs?5eD$dY*H(`S{6-Met1cxB90IhhVo)QWPD+r?4u!3worEuW%h;U_Ev)>(14s`edwbs#Hp%y4mW^ZQ!WY38GZiLj4)vv9S-b??>lpmg1l!E<NLAobUF(dif+^mInw5+})qi`z;d{B5lAZbW6@GHZn)(w*o<Gk&}I`Ug4KJo=a~=?<zfUnTWkG({vAeHgIp<N-$IUU$hNsHgoqse@A9XJ6~0fi8dcEAJV&r4K-OIoOg+seIV9+8uIwcJM*Qa6w7dNgrO@Vow39NY86CP^MKMH{XAjRe)IqjrN@k3IDoE^cPW!CY3T8C_kIaqu7kwCH$Z=e7SZ_}-M703SqBqk%pKF+^9mT8q<tan&cc25Eg6TdUrJ4CT5&r`@Y)(s`bzj=<YPeo3dUauH^wKHm4xVNV+y#3g5H-~lpDY>TWyi9RC7E-1;Z;POa%a>PI@R&YXe^)u#3Qx#+p))vx|(5xGVhsJvH{uJf1E?k{yxK6A#sz;EaOiSd3jqfnfb-`G3d0wnpoIBONt>$ax)Zv-;NFr%x-M+K}f(;KTZQz)rS+tE=VFs<u~Lh2*@$0BV(lP@bpKFvdtk`clu+dN#vy8xg9g9(CgWP;gpkN&Qj~-Xs<lRr?&B10<hIwHE%6%*^)$G=ng$5$PYZt^{iAk=h$Z<##JXaAyNUZQf^lHBpI*`Rebrs(>wSa4*0D%!7oe+BEVDCi$5o<~Gc6zdNmcLftfNs<}rsf;Q6m&0tSVVbo@)xj8mXQhBeCh;M!$OZvDLj0Zlg*2^F}ptSwGfU-b^fLOs0gsCYbeb3mBg|MZCHj$=%Mo#{VvP#{_@~B5PCFuLK1EgvLh{`RZNkEm-CxyoOFv)`=MfNJeTT2SxzLCH_o1Ju$uRR(9caLZ%GbbOjvq4~<?vz*5{?7@p(!#K#g~HQiEnzEbu^~KGUI96GId=!QnapzY*$TfW7;C#QK!1g;aQ_&n>5p!yp_$-fF~r<D@91)5q0=a0H91EPI1$RmuCbv-LNgGK5T633q>BJoecnZc@fyJjacV$eD%8Potwr}rTqmCL4*EjOAu2^z+FnPJcx6vo2kpKYe8|Ex*&4C5sR?rE#Lh`Yr4OO*$21J~`vg@=_L-Muy@94~3G~J3x8o+rBfW-Xu;%S}%Jj6;t-mg2Wi2E&)clq?^HX^yZOF&4l0_3LI33xXOR`ODoRObKW_g1mW+^cGehvvez|6Fk^}MbHvk@7h!Ah7hobq0@t7G~y>1lqIk5YrHBfnzt8j8+T?uu2hVMqzc8g#fLkLtC-1t`xzi>-QL@#0L~5boHnixER4dpW(KIHh>$q0hKOGcs!|D10@Hs3!nrc-?w2@|D#Y2lv)P^L%Ie{BZ`+XY35ynuOt2qWp42nK~SD3&p#M2FYbfoWBHJ_+SJ^^JoH?-wxP7gzkP(naEL)xm$$sJH}?~8566eu>r=hE>*37f=I0<D^>UdM+qj+GVs)hC_^+B^=O93@5Aw;bTirQkOq|6ZR!k~NMd?xVtg$dB%a(LQ#NmTsE#+GMQ`BH#xFiwh}!2cYsu)Jv%3-J=!zx)fsD^d89*K1gcT5dfK!$Ej__O~I}!3lyxyHwKqYB1AomOJ>8!^byBkh<bDUe@$)1sDy$un&e_SYGBxpN;z=e<7&*mXOL^3jl1j5X>I=;0T+CsqgNDX{{sgWU84#`bgVj|bBM%esa$g*^58Q>FEo0OzeNMCg7w8qf<^&x@whPB5itq7Jq8_+Wp^p#pczN62^9~>vQk$R7*P$hq1+mKBj5Up2(Ske>}Cxn~Ui2e<k(})<?%m0M4@o+!5WOCM?8`B)@A5-yr;5(&W1dQb9Af(aL2(V$2r5QC%9Cpe~93TZlJNSgRe5fI>zXKyg0uQO;JoWq`vK%>w5G#Vv+a85*s4~EB^{BEq3Q^7vv8@kHXRkKQ5gV2HgLl6k!jZ^r*eB?Nm7$vukBMC&Ro#I3mL_ythbaEd!fAsAXy7~qg|$px`-^B?6F8*51AN2pDf5Qa*_KKAwhpX5N-mW_*uFEuSZk4o_hg<H=_Q+ts+kV09<UeHrh+jcg9SsI3TB(Lb;76?|DMA^GUNy*l0E}sipy@K*h#Jt9-bhMlWK(8K!-vV4VGfEnOsFLE!l5tG>m-xN}}vQd+kXsbT;YOCwZ(^nR@65bj}&w4MWV1KeP?#Gv?T`Rx8&7VUM3tYoiUa;Xp<aTchQEukp5`b7_!UX+4(Dh+gkC<&fV3^TOU^af-(wq(u5J`G#l(3kiByiXXnvf59}gc!y7cNi=K+VeogJnpdf*XAFp>uCO(=sb4%5Tl`uIl%&5+?v(2Z+c$y1S3m+KAjg;=oJdi}N!td>2#g50nKgz=5ME!4bVHr*Gry@4@c_SIJ>|zK5J!}K=28VecunyB1D6GERtXSu3<0>G<V@ED(vl-JH^a4UVKaAFiU<>DobnR2zn&Po$9ks1x~nyuu;&B-yf7?9D|NQ+NYz4CR^D^gQ?f9oVpGVF8-le0Fb-l_JUtHZ*YVpT<ngn!p>0I-hb2{|C@Fx{4ZRf{114g*i%cxh!bY!WWj+v3%^)J(5YO7{#T)QJ`AYUa-zzA}So0M2Y!pVaggRVL$<sbC=}3QeG2o0W#|at!crHnb5wlv29w#kQCa9|gac5DPjbQ50IqduKfFJtlbdDaq(ayRsscl{B5)$9#Zx7ukk9k2-bIwNzl>$|6R7Pv)f&9ZGk<c=@Y#-7D=~cfFH(MG=^k8WU!u*YMXLy(ZtKXR}e~W^U07Lbp6hX3_#QNos>OfYPEN}hCKomojV=$OMsc8}l);mZlI<_+S*YZ+pwGeJ=CxU(}{|i5HAa(%s4TAw^L6hBksJ|O8LCspBrc`+<IQ@Tk9Oj|mod@C&PJf-VggEqrydx;rd%t<HmsI9t9DG9yuRnHX>?XSChd%2z6LjMZTC%u806$<OM#;w%@>W@4S%hoH6}dXNir%N>|C}1#TamI$@!UT0h<Io2vQe$CwUxYR6o-K4j@wl+eDW=9T#DucnQHn{-cXmJd2Qji%#BuMQe&?g6*gMMXi=u)=29UF&K}>R0H?%q=*xitX&77N#${Cb*JOuj&{wa{2vtXIB*-`q6zQSW7Yp4;*8RdQ=2(01ipE}I5aBmosr_1ok4EDd@zF6E7MSLUN*k**n*d{IXx;q9s^dz7?5aCxeb@aNu=VdlkzHtb*dN8{B{wXD`PO+YT}&k4bnx-bb8Lr8=!@wA>*eUhq@RhT9y4EIp%S)GVRqF(`?V#^-o0N=;;W9Gobv47@(ZvBP`u9Wx%!I)L511B>}ZJ!74&tH)CFbwM_^RT(Jl5Md`B!^Q_-W2Rf8g}y&A&|6l1~WvGtnG$4x3Q$FUX?Na+1gZ%OxF>lfr#Kzta-F7F=1=6`lt{)ciZyvKfygzE1yB1kGw|L!sphFNcX5=QMl1LG@kw~B)XY#aQej|HT@xY=zHN5)d*@UHV($0pf|ID-I$e+z$AL$~K;L_pli(>u(5YO5{mC7m7gS+pd#T$bl7=N@@f12f}Sw@@oDf(*hoFCj5jNaOn@6)P@$%Uo`n{H1c9#PB+Dekk=WXyoFgy~8HR5IJzk{5GYoKulYn0eJerhOfA!5f`5Uc$by(k(>-GXnTOv+k>WR#vyDyC>Qj4nB2%VGgWGjXU3l(Bt^KT+*t`RG*Pk8wlEjA9JactK<~JaJgpY{{?dbXlF$z#8_1-t^+|?f(+#d;)|Ku)PXVJY=|F_NN=6KvH{_BP!|B&oSo0;h#0keo<7+zx{^&cc2+3}zy+Fz_N@!BAlo0RYuY3=ZA}BEZn6pUvMqAB@3)C1^-4QPnVIiT3Xi;Ed>(rs8-}=5|bf9FPe{ra`e$$hiJZY~3@m-G9BBPh5;TUYP%{kGU8}@q#Xo&PuI@~$7B?Rd8A15AKzbg2}$O%so;6S-UDm*!)%ve7{c^7mqe|a_eh_8xumRl%vX~`0gz^4)cnrHjhS#qFq4sI>4J6o8N!tnWlC&}GJQJe1p0?2Da*IZLL<Yh-Onk(7=XC-|$Ib>_?BUuV&9}>Z_nc|ZuAuAQQ7>fM{(RZ4&HAvw@bZC%_|1#rZo^_o~2}oAG9;K@yEVXL@(wDn*4pnt=6Qyv@7N{iU9XBi3T8-4xf3`@%L-!;j!9}@@5^09!4LTv02Qapt7@KVFb9TLVnWDz_IdcxC7ZXtn2>*}@D-sW7QN@0E@U5G0XV$N(M>&8ml-bY$LeUnVhNemiEuFA&Zw9V0E@0r>Pe>;jhi%*G6&c09utV?OSApLZqgY-*A=Q%d7$vHTtttCx|D4bi_>M=pE%m7mg@1_Ley`>GPX>>7E@h*{B|9-6%bELfiG@MtO2=AR?kt;=ARi!2J={jM!heOQs0zacM3+%n<gJ$EGSLN333fY}rd0pJ)lLL8*|)Yf17}Q~MX``XXW1ITP0IlV!&oV54X4uNUNWC}|F<Vm{bE%~XpE^qM__<M3s#RG`+G(}c&6<_$@PxJ6HY_mX#=Gb6{E2$SU}H-sPIIa6IBz&*av<!Rr7&-5}7F(n^qYY;P_Yw?F~Itj%`9Azs9i2C^334*fFD`F>?Hu`Op;8SUGhdVkNX*d`xNJnpomC;Dyx~5-oR?UVJ}&9iBNK+T(OqR6=k%YqLqS=R^uO-og{bR?6<ri|a+<#}MB6lL5NcM1eB({@rq}Z6taF2*`b^aB!ODGLatL9K-4hkYyrAkE1$8y%A&gYE`KpDN2Hu$pSWjtfQEX1X6_THL!uFfH-MAl@U5Y%&OiCXg!9?WFkxFk6Y?RC6aQG)Ao!7xv?%|;eGQZ(rRD}kgS>L!?Gp(Xs#<pP_v!cxOT?q>nRxR|6rTw5U5O1L*SPdC)UO~Cg-U3S6|s4P~TK8RdQfsi9H6@#Kux1XI|a@f*S?m^|g#Y&2<vdXGC6#pKR(#nrL19fo3Vo&1gx}mj)^@S0sv#x?`;6ECKf(n9VdpvHOeR(wbz<o5oDba@bj|v@!K0GNaO2xO~~0f?!n1D<x2bpboaUI#w5x60XHEyQ~P6?PHwXQDBo#Vm*r1-DU$|K@5#B=!s<=Z9D6n8K8di0-Ts(C^IGn26ORx8W9yDqOdG0$P4?z5;7Mwty4&?_|+w{n^aQiN;%?r($D4pCmYo7rKq*zc?}Y76?P{5OM_H=%%2x#mknYeQp>G@!50`p5GIwyo3#p?(FeHib$z7W%u)Pj*%3R{wPpV|(F*xH&fVKvXlwA34L8bn9itN>Cm;FpfiqhI1-Y7>;KIf!1%4{rT-YYZKLB!KMuAdPd9%gUwe_SIlW5y4q`USP6HYQ06D`lh#2=;dvS_+^@p&;RFxiQfn4mah533N^Ld#;J@%K@%C}BJF9NM$_M`D3BSDJSUV+3<0r^Ztq;0@A!M*={$oK_Q;EeuJ}TV4B+EBjf@-w#1nbTIO?y@6<Fh}c7yfQYRM7C-w&dk5Gg2dfY)91tC-TLakFYP@`cOw~(#rz|9x>rb%ssCYR&J9GrYq#$e)gE7t{49;m*^ekmohL0OLoBFSC4ANHJFN^+z@ez$k^P%77ofalzBw6Bzxc%B!Or2vE$rQIS=Cd2RgU1+cizk9dpNlz2CUT1xo~$G)Iy$;>j4dQfD^Q!*IW_qr2(h0Nf_0v0ckDnv-m*8RM;vKL1g++r*#Gp&k(W37g7?|Zz~m|VT35~LOK$>PU*^8|*nUbFMw`?{%HGSP-qFqU%F0GAb{&><oQt&|!kY;}u4+r%Wz5JnINiFv6+m1xsSZrd4<P6hA5oF}N8xz@qn>a0SV^KBMrr)18n?~YIzL=En$n7`jl%B>H;9wHEq9$k>$qF`f*(kzc>;l6Vyo0|vtRCl%*^KAZt7@W=idnfsCvqz%iX;WB|TBxy5owZK1G2cfu08lY{aFQ)k$YqM>!0$se@a&7FY6vxPqTx@7R|f6H_O7L7)=6`@&{raWs<BoMb?Ho2juZ8XbX>L#WLJa@nb&L24F`IWg0Bl|tlcrvCG7Cz0$=hf7?CqQmUL=DLCL1gW{>6p;1x8wJ31I%v1s{0eCNa6z6DUkVC}U|aKG5kA_D(D)Dicc+x4%LciLXMJW<)s1|FA^7%kPg0z8Q#1(_vot4hx1>4iv7c*LUhw^ENb0rH%v<_-ZM77eMBEj5Zl6hv;~(o~shwK>E8QmaG3v<LikA44hJIjdA4zU1*(jLy418=j(Qf_Q(m&azu9j0hs`f1;1SFvZd5<pQe+yh_Pq2pI^U?wK&zyV*7!a*4^}OH2W)XiAjdLa#B>!TD5eZ;HmJKNcD~7dSAln*c=*j>a$qDlUp*5%{gqwp2mf|(cTBO#2cm1fazqH8Qp7cXdU5@}7k-<qv$b4g%+z)KZdwphki7wX9&QTuOCaT0(_ZC*2&VdD^CJ$IUFX2e7f&hGB<)rk7q~y>grPg;jk}O2rwN|$HqA;m94!&maDWFD2gbvJ96uFJsWk6KWOnF5bl9@^<-8XL<tRc~AkNr_$vDc|4IbGs|+yQ_jz^eO|KuoMt#4O=;CUWEUZ(z1U>=<<ncK@K)wQv=fJ1Ex7KJ;>Gi%SZzmTe=s7MjA@U>`zMG^%Ip*qtymYhlXQ6VOe~caR^;d=0<}=GcG|*1|P?)&U}hBxL^en*Nj&%olQgcr}fXGwe3dd+P<MTB6=IhEh>%E8Zs<0$#<ic%8>GVw_|xWVY@ibmt^g92k{em|#aUJ96e_91m<O6;E|xq@R>{vo&1;i(tSe8-1~Y#e1}(=TJ2=f3`8>K5fh_84w~N3!)Ej_@SX>8^_*udO^4U4of>ZO`GFC#z|rz%-!ulM1oxert-5tVzjqO8VN&g?JWM9DyKihIE3Utdxi*080jA8YYK+&f9Q$g)Wa$|DB<}oCzLJLx|7{dSWmXBS&b)K4!;H<1=Q<cwxIpX5RKmjO56eI(X!Dy(`qR5a=fu}9R6>(#RHl_?BWNyTlNxODRTvXnl63T1vG7u{#9NXc65s#3My!Knd+tns>7x2HR7_u{~rYh5~#5(K|>3qvc9ZSI-!-5oL;PYhzirGSOoi{cE#c(XJ5tLLcKY63nE=tXH!EhV*W8goYDdMP`(uQ=R@7XPHMATrr<N<9VeZ46lJ83G6*_~;r#)b?E*KnfXH%?G|G>*+ZMPjW%+auL_mQ!r%qE!nEa2R(nkJdU)j>vco;)tBt^gw(XabRQGxa-4Dv`auX4Do#7zHJuo=;0ca(seIVJg6qLK&$1hh?yN8?Z>fD)oMGvU~1ItJi0j@`zgI$K+uCS|z*(w@Xx1c=txcN7V-sqR=1jYD;`3`?SP7O^lsGQjgOs1q~VEWy!DK+XC`qfl=!Zt8)lROT~9EyIF{6*z@MVG$!x$>8J&;?zSVQ};<8NmUN14gc>Y!ka8^H1MK5K~|6&vJS8ZHAmCz^t@GE#8e2dBki_EL^{@uV1a}Z<ywd>byJ&bT?cl{x^d-RPH0&o7(^C9Hx1n~$-WX*BZHnB$zwT(^kAl853R;P$7P}zWwVdy#(?f==<CCBPZsXKzu>ia+8!P6lHUY9d&#Y5-q@odE@ov@CP8!&kgU6AwKV~#Mpk7k;Ja7_J`)8-x9wM21qP)-$k9I58Em=4$4tHzHI|bgyInYBrKp#W9lEH?QM&?OPa?9$eg#8$i-R}-*}{ngH>dCvlg-wOKX^d#+65Y7?1wN)fW^8D8b>2v1BOM{6<O*oWR%+zrdUjnMVG=FVZmkR;j!F~w?3A~qP_{C@^N;FeT>bkH6|(46Z0?;h%+;9Q^^|Ali#EKMA8gW)_|4kwhxsE!$TH5B(o<;iUCnI#|}2Xe?K$ck3c^7M11|RG`(MiE(p1ArJ^)dMJr@vs-`rkhwdj90mg6Bje0QXP)7F6GzEx9^27hL^p0=Nau}!b&C%bikjg|vf3U`HYBWI-T?mzkLyD0<)Di5f{5SPYwurMvC@)hoi!vKlPW|wu&DfMtoGQNWR?;bC5NN4qAkS_v$#qBh3u6`aOG>F4Qtfy5@-Lg&s5n-fWSZ#PfPm!^oLn|$sT}b!At`*&I?#-1ooV2+E4KevtS6D5JK(R!(CF{GA@-}@B*lD2z@Vx7O516-gt6+wfI5EO^sHtS@`w9mKvsS4!k8_Em*y&oh$q}fk$Be%Yas8*u42e1M6PiEe3EVn*Neq*`n<N&yeF29Y_02uOF}JPDvaU9Q!{SCIp2VIPO5sH*bm6f{c7=bi0j8km<DY@g2x$FSpcT_x=8`{UG=k@_y89Y_JiXe3PF|mD*GVzFbX>kv~lpC576ljUceW^<b@!d5bIRxlMrm+Hqa3qKn1KE)N(+yXP!6pnFTyM<_gz~{Iqt=&xO4g%=M$I5}-_D9s0$ENU`U)ke)HA>E%sN;KG}9^12~+C$FGmE5v_l_X&oV2Dv3VTsVR+2b2d@TdACVLlbrX>MidTw!(RdPHWz6r*&t8KfSc(qU!HxpJ#!mmE5YQ)h>NnO)#lbcb`@%r4{RWz!#Ve#MMtx+3E^-!34sLIXcF|?x}zb28hhMn8{KS8tG|)el?K#FLG_=4c|);*9oaGSO;YK5%?02<k4w$Nlm<lKJIJyGrz$z$niBiH3|v~Y9Cev{GJG4q?^JezTc5ztkwAnxAXa{->l&~lt-WRoKIFn;?lmsU}G4i!yy>>16VJQN|C*YrtbhI(6XDCE6|FqDny_lSjf{TF4YxEIHle3)vy61Kv}rrT|s3CT@($fJE6n29x4`^<wWMJmB`i6e%2b~j~6V#VJ){ZYwtkph9E+RGSbq~k9Q}FvgG!$H;S8zquyObo;dityy9PlBRLSEi=~l=w_hF65e1_+PM<dl(nXM0v79?6jG^hJu3`&r^2_32Cs3eQ-nfG~jdONV6meo7(z+!Yx5|2Yd(r>BQA-;fTZC`dq+oi#8dqcu%k`FxgkD9~M?{i_GOXEx&*(6^+l1^O%o&j(J-FN0pU8)U*xv~A`JcZ~_2!XDt-6wlFY*gS@C_tARi9eE7{i%EI{9X1ol%^FJ4Tt$5IFN6PQP<W@?jGuca!`ZwYF+y>%eH3KhE;bv?LPT(%${>>Y1EY?-0(9O$qv!?h|xJLTvRCoD4rHbulU5gjPKJt%UDklFn@)QZdklit+R43&4b9^iqZzB2{hnSTrvM5K=hQW{N$<^ona^QtYR}5EF6qIOPNWRIn7=72&@l{Ja>`qZGz2FLYw)|ETfsO&n4LR1S3S8=YF)7;RfcBCy4F<reU%s>O`HipxVmSR{;*`6`+MJD|U2i_KNsZVN~vbYe@Ctb)zO3e9>Nm_QIWC-}rs!@K1{&C--@qDjg5t)bwYENm;mU=;i-)%=AR#13Kv(Pdq4_7O+NR0_Q=OHFbVCcZ$bQ)Xv^3dhyDvFhC${Ds0%^A5GRcuHcnE-7AKhM$%g)|I)?4abLs9&PM(9s^_Ne9T>fZVpMHGz6pSY<;f0KVM}1*6n7~ljk>XKsXL3r$H2}a_zJ}kgLO^jd1LWpij$&K5a34cJkaaGubH>oyASLpfa)!19^%OvLY^fV<64540Hh3#s?-JS{Pqm(ErP!X)%cz(+Y!C+|h2)rO@5F_&BrNu;u9`K{*euD6QnI&y4MaM)4I<Mn72dsJ;mVZV)*Ty@--;CW1NHQCRkJ6uy$K9r;u!EKLq*U%XRWav*)zkmBFoSo_7bon*6GSw9Qjo)cuv)pu39Mf2n7s6xMkQ3Yrq9~d@4+FD+GLQt4bDed95)eySFpm<Zcly?8@4i>uqooJiZma#4+q0dy6{e;G<iw$=>*kCl+QQj)PakXEDWJ3zglEp@vd$UPEwQiYNY^#f8y68d$VLOzMC0WloH(ZvM{sAM%`6$vK=P!Ie-Puz5%taGC?6n&HfDC@}&5QF3c)?xMaNt03-xx5vzZh~B9QUS)6A~|+&qA7GXssE<E9fYy_P#-x&xA<QlGnanD7xVEmS%Xscm;}u1XYJrT|Tath)}x&n4pjewfs82%Jx>ew#}x;cdv`|$evG?`<)bUa`85m#KEXMBYLJy7aLaj@r!}LCg@2qtWFT+Oig(xRH&>62CWI4=H|R&HFi%PFX)Ru?~H6T8;;rXv+>}e(SY@Lz(c0y`SRW-!3zPToux!;Gf+*)A}WwC`~ghoLZI~{0ZL%&Kw(;``IGYrtIY>ELL0CuAs+H95qac~QaKKWboanEXilL3*M^VaR4r?h41d;iDWWvh5g`e9U`Y?K1^-}Y^`J3ee#%Z-vr>Odx3Sw{<W!aB<J3SQMgF;rInE}Td3Hg$)42Gy@0=di^cyEWgs=USmBGV+{145SW%(_D)MXTSsfuhbn`yhGV%<9?7&}`baD42nKEx&$jW6*$Slb|)BmEn^5Cdh97&&E;#o00Stec#dslQ07HojM3<6;sa7wZEKO)3WiP)o+8#OHk`j^fDrs*E`ZlyfiWhCYOgnPME{o2c!CE=g@|v+ad&f__7mSx@@@eF?`OM&B7!0=}|k=<u75KMS|{m5HI;PiGmks4Taly&5XckLL=jO&*Gfd5*>#7)^s+ixnYH>*iW+2tO=QaPF<bFOxD*?s{m7-`mR^akX{VYav$;Lth9xmDHd!1PmxtD?GTDzF(pqIyVLJB(;bTf9U*kmjo@O#^%8ucM}t;dg`dnWt6rP!?5s5ofpvzA?6nYtvcsAsj`!O>i-ePSZd+;0X2Z1Q#>nv$GoxW(K*LgUwDKCCQgqfeI_z!52+eK@8p<S+lt-=x`6SbGQbCZN5Rq<yK~IIk;d9<6G-8nBvL;JH2fSE7yuKC3y-{TVcoGF{_pIYJ1(eDZhNZAtw9Qbbv5~8;>LHf@_dxOUpjorEP*<z0@bC&L)H*kVr{=9Nq_BaK(aD_7ax)cZ=ZP|i+ldhkmPe~71$jpXLV~YsrL2ge>0p@u+ir_y4Wv;N@QLFBfP%MpBKB=_K+RBchHo4=t&@4LjRSw!hSA05zGPG)$FJzC9-U`>n&d+1?JkZXZ18+L^)-fMbNlyk<>>5eqbn=igVyj+f!c_={}yMOotKBD65Y-<Twq4Rvmp@>7yL_ph@a)BB+5*xC7&SeyO34zC~_|WLm-rS$&uN!`$~w>&`QR9ARowu~$^ug{;Q?Hn7tR&GmALfJgmhom><6)v73SF!UVn==W<zn0QIT4$dn<zK9f?O|&Np<=OejewZShOnaVbqeILE&loSPyQcj~f}DY)t(P>+UR)`_S}8jp1Xpk7A@VFLgFHMG>q4PW?$VvA(S}jK_qb6=b}{x1fORIDqUMRG?Zvb|E4}FgvhSAzeNeUc=xx)X*biLPor?{olog_t{?=RFpF!!g@+%>)Tt)0sPQ%T-?Hn4Rzx}~n%RxTmI9n*xFm$*qfXcD}V*F{_33UGo=U5+PYL?5Ue}{9_Q<{`FoTUJ_>2#%(rB@<POX42RpC$Qvy$0<bP1=Et4mQ<6KPQbS31LO@duX*EfFI2SS&mM)`>|9$)+`ww8Cn|^E~fOMM{t`3ji)=_0{@wF5*mXjCem`xDa<t}p3`-5+A_0ESb@qu^LpTw9_UCJcQ6fi_*>7^cAA5*o5V%?m#&tSa}tSx2qSNry`nRiM*#Y0X(`G~!3cBA&MN=cK$sEeQTSb}db~f@q)LFK(+1B(uh{<@cJ)VXxPEa?FRYwvPbxr4DzMvDlEd`?zCF`ZyrVEX{gtxJd$SLjp!a`Jd{l`CRxS36xS!eL-ONG!Wq=vVjA4lB&4XSWpDEWa0y9L}5i;L~h_!}}Q8H{L(dbydMjSpr#c==}5>>42gpT?MR{snX@D9z{s@-LHS&_wV?vd(NJ}#TYK+!g8tPB>}Hur9y>J=u3$@};3I6@z4(K;e#oVDX|vS~i?yb8BrUwS8xbe}iEV07Md1LgGot6deC%<bPm<rBJPQG!6nSw3<vgTcpQX6A{Vs2N9C4FN61#wOV%S^RrodWj^gWPpngrl8=4PGG6~0*NQmRKL^a<>OX)iCD*KTHM@BBhA~Ee+ZTA1o)8lPxPpXnk#Bh$L5bpG}lyM&IT|dX877s+&1YwB*^0Hy)<%Iu9~45H+lE;a(Ba;wrB&ci8YBiVk;%)@smh(zh?bs@cu1y$51pzjG$`+ohkNYgnGRf;W9<CGZ&=H!o`E<#2$c!9j+NIEmg>(2<e(X+pnfLx%BVfr2KF%jZ33OOC{}QW@iww9xly?C}~S7whzpobu1`<8GA@{{5Us0*#+I^FJ2n!#{*g$k{!%>x<v!UHl7ZNB&ng5zm~Hp6fhd|w^>~9a=`l1hcm4CFj^#(aB=!!1?(@!v>S$}2F>#Z&n8Cdc`+$UI1rerN(rIjw4#*ipfg2Yum-_lSK|_77eX(~pf(~G=Z&Ppw|+t!u0z<;b`z+6ig)XXVdM;xet67h35APdL~i>RAcaJMlZp(X^6{UZkp(#5wUL!)1qsNm7SFElpe?Hp3Iux%;1m$Aht&~$qxe}SE=6|i%|g^H?z&#xGj93#3ZP*Z7=V^((M=%c;8X+knJqf2=PPKmOO&u{{gsJEE&?V-dCW&@+>KB3<Pj>+G5sm}iGu16If=MSYe#?{PBUC3GhPw(S`46X4Wb{+iTCVrfl|df`A2ZjBM>v&ipT(nJ!;CGru}z7WkLoEn*g-=Xb-DO0YaF2OZr{PaCustNogoU`y<(smQMy)vU#k;lF-K(sHwchToJzMU0X}j$P!KoC#3njSc#PU`%YS3*zyJ%--TW&2m|7rvNbkFE^7-AeY2<C1_oeJqT)9?+ZP9MvSvT0X3mpFcVp<En}$ahP;CtjicJ4dX=p~p7ec5P55*l#gq*LOoLzAQE9VpEeoPV*Sb>Wz9QqPheMhjIUuF@A1$rjSl0c?M&L|0XF$TgRlRNp$T0nBen6$_ILJpPQWxHYpD>kkW`+Q%?bW#Ww+4sX_tIz)WdjEfY?m8CyuzJv2m$~d8)_gn~;UE&<P>C>Zv)&O=RINnXUeS9|Hh~+ZWu@C3f(RzWR5QPIiJ<oVGRi^Q@a!%01O)w@@1rPn&ETE#=pq_9Z8E`$+zGb$Q{^Lfa2*nwQX>_eB-TX75JAM+NW7?=L}?^kVy%_`Tz>#1k=vcf{1Y<B)(>FTkoUQL&#m0T%hXfcMYC+ohrdp!f(b=vpom|ZG;>%7z(^iKDQh^-fD%Y_RCK5-nFpAN>SoyI|FXX&)42wc&x$<e0Y>5`hp$N_M1~tO4<v9!2qG-h=j&)f)m8=1S9iQe6lvc#i6OXfn}#{3D4vDv*Xc*yYlwRr*SjoZcPE(P)wWdqset3}yy)Xcg2XC)2)XT|wTzVMq0(3@%$aDz7^)x9>i4PRWOym4Z3@v+PUqvA0=2P+3-o=A$i>r$%xJmbR02NFVh(1D#CKH8@Z0KJ6VO}CS5O{X4M}&s$S!d?RF7R${?YXfh}KL1`#LRTvDt9){lrk{;DChp8^89V1y40WIEzqdsoyffg!Tj>dACI}tb=F@BVb2@bck3ppyYs}tBNpI*+pgNIswD_FLg@v+~ry3jB(G#BpiORKn}^c)~MsJp^S$Iu5o(vM|Q5Tu<?YaN1r}xC)C0Se}!i|u%58F#u2-;J(wNI`bE7z-Rw`+L1$N!jEoiy4UjzJvc#g4gPZUZ3mb$-qrk5%M8by?@_u9ecDI?@iqk&ib^HcPCxn<i{5CRKmPowZl!aq_>#}JuO*f1+k~;+)0{}Y-={MMy!eTpfA6k8b=sV#9h8NX>t7?V$F|6eG!NXU%`V0Vkpr9K!cTu)m_eoF}wyAEU`Q*Arr-j%OLy)CiZ)t$TXQ+M^6UA{L-h%cDD8et<t2;lPudWZvVgzUB{>7^}xtQxa3Ej#bI926#5sC{my8@E|E^PkMk|vH%<T&<8`k;5q$M%+bH21QOn{u?cj2N>7*k4Nq0RbsDa0w%KhK_){T0SE5iSG^pnMg0B{gUJ|h7#ZF#OgCeeC|9k)6xVx*tpLzjN^qGoGpUPU?(kmVxILH<P65!#soyum?z^w0X`1T3<fD$(rmDFV-QhE)kX^Hz>=flg;QMr(1YbeWiY~Y`=ALh!uvGRJ>;*!#pDSFvRo?XE1QHU^>W4r;XkjyU=U|32n59XXiSG188gz+YO)M$p%N<OAzlwr*+dc;XlV|0`!U$=`ZLjR69zLD`B0uzTH<DAY(ZrS@GT{INxI;mOizy$bS%r&@b#$oJHnl+b7ju?7Kj@pX}R#;RB=A(p}xPe-w`Wv=CF~(e<+juwsGAU^cu`S+mU_U0h$PF&!%HQHxytX5mTK?m@>In^aJEFV(5X7q#Ivq=zwc;Wnow3ZPNUkdHG$PlHN=>njcfvBsW1h?I5^Jabw!KtSp(rFg1elNZy=e)_9{VFI<#;T{*+z)M5TVZM?C!ed++XNNuzGE?=PMhJYZ+EG6I&M$DWnR(&9yE%b3}dqLUTJe;QrX$jZ`FWiKln{mz`4Glp0c^2LD5P=D+1QU~?dk;0i!^1?o<qEux=pisTE^)*@c9H8WLxWY>^Ipz?^LVNmTKUciKbbmF&#XZ`DV^I-BMh(#w&c*<vOuJI?%qv#cj3G8TPYOynbSFYkB_^C1*?+kQ-T07n#o-Opf}@`*P_ATb()FlxU%ltw;Q99Y7G0Ua1F##yRt23F6w-8q`k#lms@-G?JR!F<Xkv_wQL{su7zP)C^f*Zdy|18c{{-+^WKf5DUrj*eqLa6U<0qS(f(Gt)~=oSH)O&h<&sM_5Yw(QWm*kV_=jP5U#sW_$L2z2+y0Loer#Jpv!A%uFm^LXWy~O9K&0k;*fnosLGfaSH`vp!dLUy(fRKXxrsbGl{ALCE0iU%s(xRYx(Xwg^_ETR{vvJF_>%!BrV+e5^5#4~M<3aK&-AOufPcN8|^OvAbh(iS(_i#4raVup7%NXeUd3k$$8HFBp8Okt(bx%sIT;PYYvu=pxBg9Fjm2k}JP1aZeWla*Eiyjb~Y2U@!+E>vmFD?D&H^6c0HrXAjXRAHUI>Y8nG21y$pqh7ws4I5{yOQQb7?!1NOQi@8PY%);5QNz!%upGUKJQEP8{If90mz~1SC(@ZfBsc?$WsAL>?0&xk-&VrP-uyAAQ{Q3Y@e&u)~`IR0Ag|c6(zfGJiwGdenku=2#tfJlD7FHU|hIXgpYuPgXEc6T#f7Wk8nyQNnD)~Ci*zhZte25xabEy?D@9<vDo?xb38PIf@jA3N@UTcJq!x4gsd!GHp8^jxgNCQmmjj+wnT(BB*&Or$q$3YqEf>_HS~jKbHbfn`h!k4n_kbcZv<J|Pu<Gt8v+{Ivj|ddHFSe;IE<he*cfrBlIA=rA2Co2iIqmDchzKoIA{(FC5T%hlmkyj0ZSA*YznLL)sF0|go^JHq@!W9eB(lK1y?dC7TQrK8C<X#CFD$rwQAb&9M8zq@iQ=X{Q{%%Cx_Yz*QU6w|5`x8o}4%jol4!pbL;#<1fpQ%ue)E0H1hLw5U#k$oZ1mX7Q*FBh?d_e5DIzASBMR?a;ER*Xxz}O@0VA4Vw*1K6SGLUAhmBzB;_{Vw*RQIJNe*%XK(&_!NlJ2N(iY=qd@mVZymycIo=Y?2Up7h1ZygQ-0BmPr;MP^_B}@3AWO-|@5)vhS;dtx8we&RzL{|2by&uiIRp6AonFFey3w8G8NQ1xg&#>WN$30dP3RT`BUuEo>(F{aLFbhO);o0VLg)k08ma%tmEdFv>&4`jxG6~TnQjq*H6YdHoEl#@z5&f&V0bB~ev0Gq1K-Hkw*2gb2Q*PgAS2T+pbQ_U=$oG9?9F5--a4IowI{gR4v!UDH)D^FQF-P8!8+&J5!7`u^8;y3YsQFIEgCXIWHlsvc$tpJp}CQV4q1n&u0X&rhg^A!*`poLzLkJr`pbKghl*nVwn#n})>n2nTGjm|%-+oA(pjuR9MM!OL!^BGE<HnoOf|2HpUhnI8}4gQM=ZKrPJ!!URT&^pl-r>DgygMst2fG)gvxJ_RgZS#TJflh7U46%1*{MVo_y5p;-B%*7o`sZpPu>|%OP}|$LmxElQ*nd9sDi_g%UdE6(;I(`d?n@?1Rr<FMwmd{n>1MO1XsuOqfgDsIFrU-=3^DeDBV#O#s0TRB0<VM6MzahSV2s-5DTBVrYMlcTDUo!II0Fu&5NRh26`&XgrYap<Qu2)`C9Ppf4xDnv#}#Nhd*(E318{t3n!lD>f~9Z|{Z$sIj6*EGszBSxr83x|W6aAwzuK@N4ObOxXQ~7~f$w4?E2d;Y|!OsR8UV1^~Uh0c;)`au5I}ROe4zf2F)V0O@CeG0;F?%@w_@u2yMG>fDlFvL(|nN6YzFx|LXtM~U@Ma=ijUYcmnSgY=su!VD6Vfv(i%OvhW#4Wh(vY~|0BG<8y2?5wc3dHUvqm0h$Xm~hX^S=HG$=OI&9-4KuWgo8*lWfFn7Cz$g@7#%^cgG2jMC~G6f8V3RF$i5Cf$kDA%HJC2&;0zw<c&h-6C>iQj#_Ge?B4m9E>F+J#wY%x5+OUXG?F_~$q=V0eU8F&82Gm-!+9ofelfYr~(1ht!f4^L#Dmi}oao0`sb}4k|CUJ|Cx0GbRqaiXU4wH=RXa;-24^n2qyRR4&wlXS@c8nnE3~YH`Yis)_9*cQsXK%YrZ2?dKl(TTQcy?D9`GChg<WnDtBi}pXyZPkasUxoO4jZ7zGz%fP4%OHKOV%Vb02Ut#&_m4u2=&dMHiS?66yW_c<b;jT)%_@~UR`e(gATJCSgL)vQ;P*@7~yi|Enl(=3Qn~TXJIDf<v+V&l=SSER)y~Q89cpK7P+*!zeW$$a#XB7`V7sa_Z;C5cA&Tqq-C7ThV(6MF7}SKpnUAzg`J1+8S`psGM-US;C=_U)#t}(JNG%QW7xeIUz1YU3>3h&&ab_ut9(6Vw%-KjigYm(w9$;cqLD1Fh@~f)wX~qNhBRH{Xvr46A3#Q46}mA)^t=SEL?}hV=&vh+MMw95A6A9e16FZl`8;g8##y{x@uby&)9`Z+$VnkVVB2Drg>(WE7~X|yRxf`|M=g%ymEoTp_@wG4LvIlx597FP%d^04$%^Njv=!1NeQ9t%XVvr-U4$IhybENQ+PVs;+4g<qf;S*BGLvMt={Ocqxv7^T)7groVdx!GJ0$oPi3bj!(6GJztYhCtd)xU#5}ax)xk9c61#kT1TyzX3j||4Ai6!a_`1j;MsRwNDW!Ag>@K?M7MEkAq)@P4CrKs1`;8)msA46?>7$liF%o?_z48$KhSv(xfdM)P+2@4-0xYA2okNg_qUMu>sYw-inYtOP&g}D~R%igu81zkxn-`ll0;(ppq^LkXe)=M$)+TKL9LS-CArBO>-M_8pEd^%9G0x!E|6<WwNzSuF24Q9*#>+T>Fc*u(hKcsM6-FbAT$iN!f?i>tI`=iwPJdXh;>f1G7qJsQn%#1{M?{%1jUc<J6hI5JaV)Iuac#2iwCK!coFAFbsaYUHh2<4wZ;Y_tszKZAgAV3Uf?0VjWu?vWlwFN#3OLiZir?lE$*P9xx+Fm8UjMFt}1T}3PWgkAW&@)?`&4szVmHN)J0fc-iB$SZa{e@{8hHhjQ9fF7ouv*eJBl!)czp?6|jGmjO(*NJ3tRJJmR*_fRe=wOSg_z5p;KRj^arc|xS85YpF13J&Cl23NC}otyhYSvu*SyFgf;)43Xu!GTNzOCs`qH<J{nn{mlC!`NqPj>MawG=}Gou?)`HA2j@ysyLHF95s`;Lz6Ku;R?$Klxe(NyM951e^h#cqHNZqY*n0fIT56=zqAqslqFj_{9xpI3E~?wdH9yn}Ri67VGH|E;-Bx_!3h*jo%@g1zlJ6E7#GT+5NkfOWTojGo@;Z%0@#&v4!1(ls?On?mgwEswldS@UI9erD6V+q9{R(fbKaz+k9x--{lg_Ai5x*^ysq8He_-)f<PPUYz#o>aMElZ{7>0;9dHa2|*7S|Hix@mQw6LG-kh=agkZY^;jRb0Ony|?Nn!f9Rbis78ozZwNDAlZpF!7DEbw&By@yWwx7=i(uSdjZw16gs$M;5d@p1wrlUOP(+75o!pQeofnXU+QXBFn+7A>(zj8n&qB|GWVwW;H)Jzi{TZdNx8~%L`$1vQFG?<?z>`js+Q7?}rlqk#+alHZlCcTh^mOL1M#F}a{7`xJJ1|KLv_i1_feL>kLE&i)Bz}3_S(c4o&47oQNTG)(QB0ZG2^hL<3`iL&T`!o|r8f6F)7T<)O2nLu>%1lM22GPtX15&W+&&EhgFhBl6unYzfz{-|wYl40Tvk&;wWz%B~o+=xXCpDy`8__@&<5rwVH7yw?WQ$_ua?``ls@B&H357pg#rUp#y66$GALNHcGKjkTl9-_7^oF3*to-V}xg12_=i@C4D+<tzfT?ot3ZW&gf2fFz{ZyxWOcooCIdH9<==9)xfwvIf=nYE(z<o<HmdNkdqv|_-E_tvpL60cKpuDNWP@r$^=uA}N81Ph2^vT~=gI^bFQE2EvL9MKi&skt0B`8(snA{_kgPwJE2v*N|FvmE<=io3z`+5faAojAnX_;snYo%|N@JzHqgo&_NFoKi6w0Yn_d9EJ%{&Q$I_O_yUi}0tP|G5>IaxRs^`O(ekyhf9WqpWnoItfYlEWideTD@nIn|*6QJm;;qLm+zjfW`%pU*uIMc(MyfTQ88pVE$iBMAA76HfkHm%urlMvrzFPDIIMg*Im(<K17i+2|Wb+d6Q%eSP*z*4Eg%L5${qEL%+!%a1W1b@9!VcEe<X{kYv?8653}$xaJ`hp?WZV63h|BkHb6%1;+M@{L(lY(U#OmeXj>IkCJnhVkKlF$LN;!7_BY+Gh_u#4?nl9<czWJWvU>0sR$Bbp@E!|i5ykY1jHC?oH%}BKOqz!F%nfEhPaH%1(ziFaB{#h>acuxB(f0qAUgVl%>vO3*;;#Z1>a-M;CzFh{GW?1{sM6*!Dw7Lt%@q_t*H<nXzuaq7q83&&azO|`QcZ}TUkd@Go1?e#0;Zm^dQuz8Q+FHs4=M--{(#~{tuN)`50+7XLkLEX9N8IeVjdZe3w4npfk}6%<7>(9e9N(y6Ep$Ri^Y-&fN+&AwOco_4Y8S;+O6a0Cy28QG1q}L_Qwd6aNxBIDN8I+R=x7bo{q9nGA&aky$xui~WvoCivKi^xrb=Q#3~c9;4u%CtX;S&?2ilXNcF4dg6o1<~rRFCQ}NynYT8S;oC~e#k!5UHHRF1hqs}iQS2bSFBmI?1+Rig`7KLkQz;}8e2!{e?`i#B9cB0$v|_BBT*G@9i8D7u5@Gs+8O6@D3CNP2#2`dD0zIUYl0`wFD$i8%X@9oP#Y^HT>pq`|+O4Dq#sg|0b_2l9&Ss(}q;%<e2wXoYm670{ue$=`S#&zkv!D%a(vixNFBL}h<VsGwo9}yBmzT?bmMouOfPxEmQ*@hNo#jB%?2=2iI-W9ZtXZ~`&{tRZ!(jUXvgiCC>jbkCedyKH7%yc&C?z)_xK=^ipyDX|@w|qc-o0gdAewe{R=EkB-f9{EE<#<$zRN6-3<Up7;bB%iL{FH(&J#2XY&SQ~vg!8p4S)_Q8#yI0VwFOrL#rAf|Gp(qz7&6KcoWGYd#xBV2@7Rzvd2Aaw;O&ciaingHy(G`g;!N^b{cG$T#jT7&C-rdzmO7>v)c`0RtK&YpQ$axif>fS+6c2(E(9Kd9zvBk7xbfOeGn<G`Sx!i5;*Da@J^Mwvx}kiazF6#=9q6yBEWFfr{De;C^y6^cB&$<*1_d89}e;p4p$HbI*)A#+neMu6z*KoCPu3A(5BT+TvLBtfhc`vD$Vo9YNbTSn$Y|&OBLU9&1Htl5#Gb_61w|<ZgZVI5@Xh8V)5qJXrI4?BJ}CSB|mN0bU0_-JymiB4F(kBE{w=caN!m6u8$=DgY%)l*N0<#B~8G51K{pPif%ip&Xc@!Q~aF4tOzwvR$c`&+DX3?f}xQK=ECL0-~9$BB01}as4_w(htbKr^Hu-X<AL+&3cM1*$P|bu%}5IViC=Al$@mZ8p)*1~0sc&|6@*T7;>k=77EMf*-U`SIloWl&XUb+`<y`&OyI87dEV<Va7w6LqVrvM+8p5(C-efG@N#7!NP9D8d28nOybQ?H<W&)~aNUdgHwdjbTiFz2Q1^f-a8e1&0`*N7X7OOAFk^2f+ZTqYq(OXu1KsP+1H;v#aVqh+Bk3Wl`wrWF$m$Y>=QZgq)y^^6nN*DxgtEc_`bE2ZPT(P<{6)v^!1Sr7@{rC{)S0O`K*3hpx)tj9#WyhvCIBxZ*LW~^OyIT4J)5~Cn_0L1VgcS0IC_TotpHp#>M>7=xfPiL=$c+NZkl27Zmr(RNsR}azI5q-L3e6!CD;SV#G0!~$xGyBL%w9BW>94rHC?l5Fl-A~@iQA8T6)C;tdVUkKU4c#QTV^rK$(S&B_91<XJ)5;dz>(n7ximOriFt|)jJYS_`WH{A8$U8j)OxH0ko{%*4d36<72fGhW}})}WD)?6Kncj8PING6F_)={W@^t28Ru~5BXz=BIfAC>qr)T5=!o6kOfT6>)GYLsja->mDPrOa5TM;ThR{IeY&rdSej1r|3R1K>5S~dy57HR|w*ZHkOAw}J<O#A3CT#Q8qrm=`3k|2E?-1w)XB4kP`wnkdZ9<Yi0a@zHIrr5W=8|<W`DM%4fR4^;Fk5}#?$G~ieai1OX~ewK1y93lzRwIkP_#&7dn7R%1h4U51W?06W7hoItxmuAjq?;PhG8fOm_KnK4|PJ<GkMmJ!h4W!JQlo{p`1`)1_S&pfoQtHFF3&k$}9X%(~e82;r0w2n7gxn7p-+Z5bv`fuqaM#Hh6VjL1)^I&!Ic=@-{!vJqcI9x0eScc;aRl^ySJ3uh={mq?g5H0yJe97)N8m&)+fT5CU1qbDcgwmy@kG7whT_=T5P0q~BkVlp1Qomkq;S+>jlX1%-U5-hGMb2WAksbeu(!-{f}Tb)2MAdj*_&jrW!mKM-u0;W+LC#%44N=t>ovXr2SXm?Bs+Z6wJ3x`d8(Ls<+!idE3X%(LN|;G{gfs*-)t;Uv)$|G<G?IXnbIMzTZZ!Zc#Itl&WuY)zwqZ_tJRdG_Bb&ys~iboa)DiJk)h4%}i~gwi{{gDF``>5Sen9R$sp{swKdGW*j7EW6yO?1ir-&PqOs9b*0I;fZ<DEoR~MQ)33BxHrTF1ve0cSLFNn&ODnHk5fomA3Qjlv8yc_L{CMJSnbw@<Ln!tI8`oHA#mUXKTWs3$<W{Q&?Trk%gE><!e?)2N5tyo9z3~ZwgRH(N1t#eS|nhY=a0n(L2lMH7z~{9?>$w+YXXme>x7vX%9l46dyS<|g}!sXymMy#xcO3LazZ_6c|KKHugedd%+$Z>aZWV9JlU14k)XW&rxq@WttjC>_X~JRxJGWpBQ`WZS)>L|H7aiRjiOTE>8+?CUStjcl!z3FvVic%Gf;3xiv$e1-7z6MrlrcewL1eC!tI#K<2UWMq+=63*t@W*qIUa)r`t+D__scmHix3MKkX7Qg)<U8!e4PkTEB@{tCRy>lD8;AGmOv$Yn2I9lAyj7YOGC2xZ4~T7PB*lv<S<q*S3sRrHU#vObiGQFQ#PYD?1GRMM4+ps~Ve_tCueR&h^yD_3w;m-*F?jXoNk{y50!w9CrD=J3o5b@|cL?Fs!29iO=gQOHhx4b=~fuR>0jn9D49RH04(cI3^!2xoVuPh@{O$A%&A85HDJ$7`?TS0Zrf;>Ui{;Zs2mDiOUp`C9Z8OUMuazW??i7V#zBwLJ0>bxxfs_+fa|-+uT?iM%hp2-M*8PS}g#>eBayuX=u96RfZd6Bnuvq_565GC-QijSR|uTr@-HoCPP9JzaH{3omJ~acs(jV7*ig*A`<CTd0$!<z6N_jh_RptsHhBk6kMImkGtCfr)Gxz?DXY$xf2#7Tqot-ZXW;qsw1XQ*4;~;P0bVHN0de<ttg2NzLNt79DAHGo7^KCZ)n3=HcngqiJ(zi;R3%7Hac$;rI!cm=}fT!EJgmBp|G;|@tph0?T%e)+6k!COv<>Ey#E;oISh$-OAcw>>zN2BbFPkd+ks=S_}7|31~+sRD;!JFeZQWgx~F^d;=0@rmSX^DG3q?4hh;`jsaE1n0*3%9R0hYVCc`x3KY5BE-7jrmE4X<`#*C1;Vx=1RQr<kOafwW!TiglCJtKZzMha!Iowl$3sUOI^Tg63ZG1Wqi*MGF7YUWBuSUwQ#dYteAWc-uf&}i`29JfiOnx!|pu-emkipVNbRSzaGJ=s6G$fQGArv^D4E=}25${22-e<FHs0hw0o2m&!8(k&8#Df$I16Tt{P6(-iEGWbx{cVNEv1K>|qH9>iyBPdNL9U%RiGa#X867==Ytg-a3)>dw8fU^=P_NntiaG?h62L(Eeh48|rCfFioSc?~e?QkRB#*0oVu3+Ewf3m=gG@$(AZoO$J=pBuK*D@SO+Uf?3{>f?z<v{HvE}mImGgiM!W);KigyXC|_Ln5l+^dY_Hz%asjYG;%A#p5jv{(CnRzoZjT6QIBdX|TSS(@4<_Dq&gRvSFIoU2T@T%}!RP5T%BIQtfw9#f&a+R;Fe992XXGJIPzSN%>;)Ft?#suiqwqVTdOI!^|FbygcC^a!2q7$E6^0LE06_*bCd+RvO}>!Y@qX3!gB)B3Pu;W4qnjvdhn8I(IsNZNAM&5xOINT?6j*+}gocD~+iyqksuw&8dt=Z6*F6^LcBMmP(c2dL!$X?Ti9JSIJA1;Z2a%9q-|!Srgv(Uv6_)+2!3G_sSWxmH5>;%5f@ql)%;#6=%F+BaXEik&V34P?7{`6b6_>|}-1QeR}c-*m1FOPh2v4jl7L0^C(^cq?8C$1jPsiyZP8U69V1ghTJQIAdMSFED#rGcK*?tE<VxI?zg8(|ZvVqQ2<2gzDLP{umXy9Eg74&1*J>2(Z?U)9otPNkewA6)=D{(y>D&z^#4_a#9g3D5)m~<L;)0^IjA<lvmE6+IGGfEWCE|g&0GOgDDQ>3#Ooap-&@~zHlU2w;i04R*O?oA#o_jvo|POe{xg4;9=a8q$K3AU8k+(<FoA0ATM9!0j>k_J7*_!EG^!*K%Df;kQiM6N~4wppKrb+F?l4}R~VnQsB&Ti{`Ch(kT|=GyMu(9T&w$*pgC8Pl(Fw|mn{2HBhgAv0xRks%p#oUS=g&!3@1G3FN~8xEC!zaP&Pu_)~sA8ay+TMajb4mi<~lbdX_v9i0P~eRM~Hg2yV@f=~2RwY+?;DZxgXaUt)$)Hgnl#6DysQ!mEgiDEy(XP+X&yCuqE4#<oS{ZOWM~*`ni(j9;kwk==^6=fXs-s9%CjMS^xGB`)?eQQ=epc#$I{!4QpAzx+emdT7f0wC}>{g53<)cgc^S)rY7|soLhxU?RyZ5}K@B7cxZB_*h6Qo=<*NK~|1um&j3}+$QwuDbrcuyZECfPCXyAk}*pXp+XIGP@Y!4%6akv@k0Q^>(!|e)yOIzZBo4VVR3yQZtoe+Xr%;s4njVqS5?!q4nA_Fb{4>v!_s>TBc94J$ZmG)Rj?r2!n?+hg0^Gau}U#BlO!auJ%0br2%t=Hpjz0h03&!GinGf()`4&hvbtD{hHMozjizQ8fIaaw59j;W6AY=CpJYQi?^O9*kK7tRGRV3^LqHgVIVA{`VyKMh%$$i!r~OQ6s$y&Y#2G{Q8e;`+S3GY_{Dy{hPwH3qkDC?nbWPUZFFIKX5~%+g<2If#yFBK;c`9&Lv_sp$toagSvRNU6guT?(DMQ#i$yz#h5<nN#a*RXqWy4@KSWo6x_im?~MBduzVqM+;M@!}NeL!F!a0-KfPmhIcEVq<n3XS2Td>nHQCkX?*-=#3WWZ+X3uyHts1Ws2EX^<&hJqO8=((VOpz8DE3BNd5RUILj)_H>MEfHmq4e6W02uGbplEFINbVXCrSrfvQ|Ca$dWR|63mYKanq*e6}jym*^*1j;}x`dS*kGYgc2O6*79{Y}w?jXp$w3I(@=IsxN-X}OEae>KKkB{>uvy?`Y$!vQbVM3!3DS|#EzRs*+Zro_ktb@;{)@fT*akcL;tIOY0M_&0F5b$`@9$L6ar>g3Xb;|{YI3Bs5Kp%P{C8y2Y9@FILzZI_WsX@iVF<stCc?K5zt5n`i_NuEFsxb$?2(GTJ9Nmja1s1(g>Ml&CD-#KuItice@HtAxqfxiV+C><&j<;EXgg#M`G!v9muu~$i<DCRe!wtEUm_Jk852(;x!_>DO}FUwYob?G!^TkR8G<XwN=CVb$t*+gJ!Gvf8Xq@dJQ_cC(PF9Spj%2mUj1r@MFCC5kTAlQ`R5FeaSPk{iHiv);}1|z+&Ge3Kyov|^u0R}84F&K%WcbrwT(;1@KOoL{B*^ogWsI?!<*@|0E2%_=~GSbnH1!qN21npn!=-PfdaIYlklRCSZH+Gzj;S2^$(Fu#&4Co5}5HX|U(mIG8(8vxXZuWYOaPG5gOete}reIk>Pf}SlHe;&nUD;C!Y79&6W@Upw>6j(_^WvFk7^PSv+17guPT7OGP+w4tHnISN(e|~cpwzbg`(tBS#iL;dXKaAn>>*HeUqPG?I}nZd?E%NMec>Jm2qT7wpBl$dfzyU_-~307NDj6zSX$~>uN}iedkK{$7X~UE45el?o(swoG_#8R5o=CB^}`%GO$hB-jWVNW@F9ZXbexdsw_xZF`v@@*ARGy!6ppr}?x!L0h0gb!$wo)StiK=ybU_0J6HT<YQDF7^ycpQMTX$5$8ZkYX7eHP}bitE9B(Ie;JK5_^AGWBd3(dcio9i}=UD|dDR|otkz&pdoAiwlG&(<{7udF50Cjken8Y5L^H&G~$B?6prQssS4?%SP}zGk*_b@ruqK^{A{&qs<N&d(S%$Yc^pHjhImJDD(65Xri~;>q4@R|~$-!$MqZLfGcCN5}3qOwstp*2a??)_M4Vn6Cg-9APVc4f1<H0ZTrhsSJmchL*e1MG_bYNnJpNf%mXwwbw41hdQ^w4;|zy8wX*%AnS#*bX7*M=$7#9r%3voMdUh}))1!Xx1NwQL!eo;kJ<Knw8YWz2?gEaT6Gdf{QZL^2p0A56t5ivH$l<=+XE33L6pA+q}WL8rbUsQ8=yYlRO1G$*nV1rSbb>ou6_%xc&;=CeNDbVnLIj^Q3?~-sG0%koR{mw0p5DJVZtvZB))o6)Kdv6${aMDk{`(SaBN^n@}!R~blJ^nv_yJ|pH?;@T)pWtm0Bi@q1iH3dR2#rA<dw=c8U&D1(ac5BczSED$=^E{Za#EvwqRJcoi74_HYKMl}!?~Ne+foC1F_437JFOwDK&p3rgCOIiqkhI1q{C4oqMqO{Nqha@rMLqZ0e*_%mEZ8dOF<af&cMxuM%7FY>z19TMDa%amR9i@U+35ip@jtX;~unfo)FGNp`$iJ4GC+enC_9(}JCp$Y687z2VQ_}^w<evc#kXLW!Xd?>QDFG%X>xurj94bm@auugJJ4Ym`4WAA3U?9w*!6q8E627tSH9hySz;DT|EMI7gRz*WlO_<5@c)j94DTL{ul{Y?80F6?rzYl{>b;mw)!2rwoNu&+3uy_%5vLd0)ZP!E7I%|u!M--+f7-^2}|z&E9s6F$3bWmpDubO9*JWF=~x+ohY>9z7yXN8;j21wJSzoAE6U&!uC&j?1SB81}RV9wu<fyx}a@?*!V{Fz^%-gde2Tdh(}J!)HjNAPjz*^P_%&XF1{j2wP6{&`vTbMqnVS&j|MD=>pR+2JVz>4nE))U3{L`OGuwY)`bZVS~bV>;021>8+K|>W*VUH%$qQ=;lHJUH$h}2Zm)skZXBF{!K~J9*&j$|Mc5$s{TKwmP3Yyqu$3^amc@1GVMs@)K~#M+lpw-^T20GyGRk(Z`J=bOmk!k|L^Uc%2Q<ZU3zoY!xR;yfDVr(qEO+}vK~8<jHNdTzIx+(aH<Br0N_<qN^zQwu@hj0ipu^&!%uI~}ob8>%A0#&$|G8}1B`C<3_s^qL0CK6l<uo21s}%m_kFPM7iP87sHFnzLM*;|4Y1&hQcVp@A=vInDFzrR{CRPGRyLJU#ixk!@kX5drn?itJ5oW<>Nd_cXhK&VY1zwaJJGx1u4~l90IsNDmq@Ttgj}cb}KnY@Jh5MWP2NXm2bOMFVNiR@<QAApI8prHwZ5>TG^r7X0=afo*qVg*Dt+Rx4m{Q2}H-RO3_$6=mShJ4E3C{~aVWWBKa#q)_^9uY7eU&J`BXtY>Y2CZ{9Sh7j_qPJ2j!t01a2RyoUc3Ijj~0U}P51LF)1Xe5Wvk1c)N4#>#lOvAJ`Gu;_U=nu{O$7}5hc5~s}(~xX9u{+SBb{l{W3dh1@(M%J<z10Oxvy#tuLvV2CCd%V8KHV{RW&5u**!}UbI=3WT%sIESJdua8+q=wMNkT6e;739eUITV7wc}o%j(_(Q5vD$VdQQWAscxG(#%hPp!TK%w?DCw-TqO!GL&_+&3o<b1Ni{Vh%jT(~o2szM!zNa~(1&2GVd>ubD5^>VG4cB)laAJuQ6-7*r>$zk;LK$nOxzm_+8M{&8-vVwdr2mYbi|s5y>mV$`a63$<$~NC>_V(6YI}R4WAiUV?914Q$sy)D0*S?Ug??b?{gLS2U}jf>bz5NHX4{Z8|NT{AxtAfgr{@Hi{Eep#^zH3kz~`Li98wao```-VrZGujm^>({H#M#_Su-Tc3bbpxE_bBHbi>=!n^}hFEt?`JaDXQ?FN(O)Y`Aew;zJBGftabIC_}E0rAeo1-8$i2p+4J<GFja@AY9W90k@rX~P*s6yxP@H_b}re|%3B;PcOv~`LW1k55><omWrT|$eEr3nQu$usfYuE4|9wEPYzp|Dh1x-ANI3+Tt!v+oe3>;NP86tdd>7e*2webs3rHG*TY8gm$c)n=V#X5j_rD0UC%87L=1%O>svMz;CM8~)}o?Zu4F(d?P5L@~7rp*r)GdLd}}<b{#mFdX57ls+&-?qd-$L393h&rURcO64Hai+{CQteqM(Da1RhCJ;6-Jk*J=JXn28piaLx)oVmt^_`-$m@^oYp^-*PUs|L<9$XZ!$&iFZ;S5cDgOFMq`Zf?UUl?;BEkAW`{|YlwAnQ=gjF_GCu|h&_X#sdLhUty*vW4+}2wh5`J=yJml93!@O9otebphaH&@iq?>`?zhf%D{7?4Ieyu~<$Edm!j*!Sj+}le>--5kt%+s?ttf!2f7SaFHQlTJr`ph{OV$e4M#+MuF1zyR2x)#@;!?jDF@csZXScA-$#J!~?`jK!d|4epSdC6O`mNZ`HI}wcA?egHesfPCmY)g%l`&JMZG03=V2iR@6JL132Xt1cmtwA;mrNF+gV$JTxU~u4PBvU6Z}<LqT|RsUe9crpYwLXgL|<%Vqy6dmh@5)JdGZ65J*qcaA^ea-2hSDiR|zc)LbBE*l^)tN{<;xaG=>8ptei*x2ZRG9ygmk|ol-K74^la-CN&^na1Mh=`BrQC6;=qro=tsWl$9eVFQGIwf_Aa*<&|Ekbj8Y&m!iFUT2xO!7(y4j~tT|291oD<*9lo#5uLi`H(QjJmG7)IB%YwJ0Vvd)Yw7`)CJOO}evno}ry5z9?p*rO%Fx7WB2k7??;`yhXT@phDhG{0-jS%_=MXgu!>T7tc`Nps2fAd({1egoQz?=5g>78xicB@N(9Qw-Fy}>|3t4)HQ5be<c+tHM8h#s(rjUSFUfi;cicsjSS~?1%s7XnOpW{b=iDwd)=IMaBQIfqYs=lVtqjqn9*nOXRn`ZZ)hOS;bS~%zA<(uo_T}1*_{wgaEA$YkwOuv&5sM%W{M3?4KT$6wb%yf9N|?}WPP9*iPODNd7i3h5sW3XS&R%;W;dj3bmTbIjL9G}xc9{N)sHo#t9~^z=8<!lI9-B=Jc7=^32q8iY3h#+M4Wj!7KZttSQQHr+hDvr#k&jw1g8uocM^!US6^bPEVTVJ-_X&?JEIq)KXWTf2f}GVNGciy<^qE~oi1qIbu@~tPAXj>bnaK!vO|nx&Jlsc%EcW6k1l+p4)$W!i5MWO)cGo|vds}@F%1xapIn43i5**V2>E}bzR$NSAz&nx1-h_>3IzCyAf>qlrxu6-6FU0!Xr8EzCx8mfg8c~*?rLe)!48sy*DIi^BUoJN1=tLW_l4@2qnBZK=N;sr=bMifsjwziEMVPM5XB)1cJ=wj(51zbYpeUiF(Of^;1H)U&X~9l(Jry<9xr?BT25Ug(c`sID;(x3&*jn;u<Zt;RRLhl=UgTS%_~e|S|m6^CU(8(Q3GD#lLa(9r{O@O?;d2P8>MV}*5;>nn-vOMF9cuwH1IX3L2wp34Hme|iy$15mL1Z~6)+g^F&eNaQLB2qW(+QPZDqtuT=)kui-D@_FJhW`Z9HBUOLkh(98gRA?*IV79Lzyv0A1o0ycf+bXnVWcO;n!JNxc_Ha`>_2T!ZoTAIRnk_iA%Ngq9`C-kRciu26NM<psWCk6q<<3rkt?yBB@v3eXSm*;2)1Hp}@mZB+hJcvDEZXMouSk|5j-UYPv=&@bKAnbse@?q(w~bDZl?&NYxp1u!&)NP@v*B>&QvfxFfK<56rLiHLEwjoNc5m>5tO95e*V7s)X^0Bfk)oU1DC?t*1+0kEtcqxuzANdMn(#gxShUEcHDaX~p5R4*($6o`CxclS=oCP^Zc;4S?BU-}Ov5d#DR90R?SeJOO<O_H3+P|v)_@>#+PP5;R^Bz?L+n@;Dch4A94g|1Q@?^9ZV+2^O2@SIb8PFjAH&0klbSdB)bnJ(u1Gx<6C`Fy&msz%&94;z`~&%&Cyuw~4sww>nMshuf4L)j)sY$uH-PI%`s0Vk&K-Igww>Dl>eh$pY#Ek^Bult_{6H5*nK(bxc)dtW_LWux-GwLb?$gkAu36bg0dYyRhugJGnWYr+o>5F}iHg9ig3G`Jp&qHEcs=UP73@V%drN~amgNFBNu=aY_3D4{!@^5gph2oTPvGEUh(pE`^)KArv3IS5_+2>V@}4pR5BA9WA@r2lV9NISmoN#&DNzI*XC^%tY`cMj#G&w(z}g|FJN6F?cBn&qEebpnAr+pbQ%m=IAbnx{!!D>&TX-~m5WC=QY&rOaj+rL;u|)eZ{*p{qp}&PR%)JoqHf8lkHv;~SX^(ADs16e!MQ;537%P^h_?JHVQN?mot4pK%eN$?!-zf7x(C%I~5-eQvgQEIqo$QDGHivRcWQTUa4%D^)ia7-pW62M(@>2wZ>x5|{vo3xQZUR)+lQhM%GPcMyR?!T=8=W_~;#4}NgeCjEpDU?<ry4|ClbS_++x>Y8ai8BCa<c08mJ<to)$nJcVw{MMF%uH}bi;a7E{;mrpl?Ow@@4DR-aND}rvPluiFp*4Z?U#Ple6G;<-ypK1AZfAsa-#zz$v+TJ9kN4E#ts0vu98UjTD@H?#!@Ulpy5|g8W;KhP=dXSM_c}f2ZBbo>nebJjDO8EPYD6N@vW58*vHue4?H&T2^s({zs|56i=-vZ+7~sLu6cMmsvG0L>F&l~k1qzbJf_(fC^R3Nuu4g+5;qHc1+Xseu9}f&1ut=^48z^-WSZRPXI(bzjlZK`=&~JF>p8tDN5--_L@~(GB{o688xYJa);3RS4t_FI+ii7MX(SI3xE)S2TL=e0Ig0N(HC=sY`>_e7KI<#BY$}WgDF4W3cU5?68A3%6`fG{C~qmGz@Vu}b14HDAuCNcQ+Pq&_eaJt^TNZnMFkX>w5%N%NN4kL8UsWZG#FJch|s#x9Ni;fUzK8HMIk?0y?e+<K1U@mG1!)tM65`sIxWPUhIf7n}1-zJ>WH`*+Xm_uA8DjwR53xd0NY{%aTZYMmCR4_+Nc4|XepxsUSXP@%jgiuCzw0Ei*E8#x^d6Ui9s}7`(dCg+peJ`)Lk1t#RAmYM^gG1aD0%1p5F|4&>|4kY7>d3`bZ#O<;Uv;e$&pCMn-z$dhF?_#PO|KP%jRUgKnwXzS+Q;CQ{6EnTgCWZ*#x_q!O>hAfr19{@NW___oH5JRvtfz7B)G#9&_Vhth}F-!Y2mBb$yTvfB9BJJ&UvS|N8|VLgnhQn^jUahH?TL42>bA8u*7?@ZZStJ606~5{s$Wa?E^He13|Qkr(+ANI>8ano=zJ}9nO{xr@B71S-w4(Gir2FyD}s$3dMo)pfbkP5pn9oWwJrJs<l8h@+Mwm09_&xL}h58QOAfYE*)`Bw*oPL+?W^pW9T^x8|95p?tXG6^MF%xKV}M2Es)o0HYz$pL<4#V+2!Z802_b^38}V^MG8$_HHEcUwQxe{Q|%BCO`(z$fM5kKK!_kTz4A?P9uJHO1H{X&f`>qlkXy{n(1s#FOk_R8+Gq?|nGB{@j7Fz<qHS&Vx#(kQEX_n+e%ACVN!s|Tj_#*MdazoM59x|{-!1A^eD||@r{2+P{ZROfp4U3jUP0%c?1oXD;Eq-F-p2Ef`}m7H1b;T0h2YJm<5TN}3!9p;6V0=t>O(P0!yn4BFroRpbTh_?hIiv}O;>$fPEjo^6vjfPppbG}R6KxyfGq*(f#TZ`KE7tyuo2Gh-nTZoYO?oMyS6fOv`cFFu+C8!KjTt?9{sQW4n<|3oyV^9CI7i4%Ljeon-YBPp|dCq#<a(ezD@^&f$i_oCyW(?F`a>VkGCaE_M?N7Z#Zkk{KUk|H{C({jwf8FJb%JRrE|aP>=r{R)_((&u0R?o@MTN)C`C?r!G{of{1z$Kyk<jxzi;Vij1wrCP<pw`hOZ^pq|AQ$<P|6UM{(W!IXK^Ik4IMx&F8M&*Nd-qZ6e`l@C3RGcGYlfEY~%$d@raE@Mx-!-G8*@(+9u{nOWKhnW-nPQ^!u&a_Ze>l~eb**-}q#YO!i9$yoHJmNiEV9$h@$qUDTt;lFIodQCEBlp)o^*Ho?<i${U!MHdhnt&0}9s10nz_!}446yQ`msLdkURJxVb$}MKq3TrPO>a__*O*knqb)?>kK`ak3iBN3?IFOe6Wn@s*zSk<U>{A|j=j|s!VPRgCpx9Vh_;uY}Sj@VCJ^k^paE38k@LFUrkH@k{iy*Sgc`$RkuSB&n6uy$PI1~vngr-mp@h&&7#DoTf9#8Xq6sKy)TAWD5yT%|}0Cgiwb&{N6-D)86>a+?l$IBkQ^)Kv~eQ}ytg4o<N_Ny2bV;}sO)(SuYq+uRYfqN!GgzIw)1LKev!;c51dMIFz24*WzyE<}(0zMNQ*3QW;j;ZC##R^G1Ii@`2oRp!954E;wBU~^)-fPu7JQ@$?2b>?<Q`E%3#6YW1t$N|g00u{=j`)HxF#6fN!P40vmG*JPBGM*JD2jJCjA}^TlTx*?VVnNlu*J|XP~Dh<`|hlrlU)<0;C+c<Ey#0;O_g~kJQ}nVfl?>!v8jlzf`tUP2I{)0h@N$|x>!>NYYT=!nB|n{LYsSJ^H`{(YGE-f=@(a(@EEXZUVYk-O9v$2CdtHdaLJT_1cx_ZLedCW_M>Qlp^8^K755e%2#Bb5YKZPX5+7qBRzj%x7^;P{VRSmIbucE%bK#7ZNz^K_&E}!03?hh(O~<O8PXvTKZ%iyNL$#@v#iFThgWv=f)UJniwRY)1POY2*q+50o>UN|3#&GmkF&z#PQe{*{!sF540K+UvSZ~3wr4|FTNDh77Klmgx5oWagRfoc2&L2ei5MuR<@hwm*-$F*!Vo+{53?OY>_!u{o6#Fz`^%P<-3=Bvi^ldj|%Z+XkVOR#B20(;^CTREi_LlJeI|l-RKoe$yL9L@|$5I<iwg2u`xi>X|IHM~Ii?(LrX(QM^%+4$%=c)yVsR?CcR{ZvmqM}Fb)TG@W8>G2KfjNyr2ELzBzGvHyK~phx>K|&iy;|s21u8OXmqG4;q~)z7Dx+Fv!J^ixMA1Uz8D%-O@$FT+sj6-7^0j45R+Q!=Ek(Wc&AI55e&e7v)dCc&BxqF*#)n9zLR8zVwY9Q*URbPhjT>RKCI%`)t$kUAHW#j95nL)pcUHS)Rn?4GukJdlBXu!FtbNwTcX1Kfy-@A83ubN94XE=FT8Wo8G{L3HwnZ|kv?9hE+|zzXRWVVg(;h^)KvZZnRA@A`_jefoLPFWxV{?!A_f{P!2XwY0<pJ!+f(EOG^Pb|~>Hf9Xd|=!uImYQxbeT29=}sRVVN`?awc}%p?v_Ccy-m}yPb*E*G=V^prlWS$sY)7frBa#jr3WqbvsH?>NpHBWy;BNG>(`nyBuOa2?+Uujbaq{(8c5aBEX;1H)aiWyl~r8K(%t=_YdgPLzWvlrE^IKs)Ka^pNzr9G7M~8mP1&-7Iu$0ifv{m!>KLb1L86HI(k$JP-CS#x2yrM4n(K5Pa2h-YGzl4pjigekl}&UYUsot#g6~0<CP^6x5;z(b31!0Dxu_WwTkTVlhgJLyXPC-lq=s4cN)ypIR0jsSNZz1FH0;6^2IE$pt#Y*T=l&&q)ioPxV>c*hSX9)JqYrlMkL~1hZcdK|f4ipCMHeA-_saX&KP$5xLVs}Lrt3E)Klw%{^wFlw*YES6eym(`@+w`C%tzzL_uy<A-_L#uCv?uMLWvFgn#`7z>rozTPBtl-xNj=oyXNdiEA9<GWlv_)OFjwX%bzVa#ld$_a?#2)iE=`r@}JJw9=kzUnLHOEogbZke3Tj6T}ATf)j(s%mhbVw`R;xDOa7XaGPxR_^15<0d{5=irxn-$Db%$YU372P-R&W4^P0qK2CsLhWZ1c_5dZ`L1hY^892^@71mb8k7Nuz#$<YTi0!Y$HPK65Ng^(}>RS?WD!w57C%mBd%Fq!}WX@8TvPmc<Nfu++EN5TtvSa?=XM!DT7Df=|y6R-}x)}S~M{W?JL*d&gS@XDXX7kAurO;)1x_v4_>zm%$;ZL<s4Ehsm*p(__(=4$lZea0ZIJ`4Qgl<2vlTch_3-K}NyLsJX#8J5!aZwLK)qdVN8hD~z)J@Px$#~v-|^`XtxXmK#^(yMq=1;ANvH1o$q8S80KnnD+C`{Y2fpid92CgBElqt02jB>GOmM_tjJi_;=>)>}9*7$eoRAYZYAI6#Yo@K`x?P@7kAjCD6Z&1}Df8Up6pdFIiDAQvCu&%gbtga=KnxJ>WLoG%+(G$<14xVs=YYq#B8spM&JjANYC8|GRe1RC=oS-L{s*dGsmV{F$A_O|!!&~IVpX0}2iNUcxh&ZubNlVj1?X=%+)YR*6#_#$vqFD{}<ornJBjZ>JA13)KIw&02|1MTl>;kQm>cN2(ynYUVKh91rcDfy0uWx3Wc3r---Tcs*3&(lrOD0LI|x%io>QEgn|y(19XURPrrELiI*L;U5(sv<)QG~SEP9<Z~BE^(%2-F5<cA-d^lmic`<$7FR7tOqeyRF_WqJ}zb<FgQUQt5wXYa8VHtT9jm6fbL*7%-Mq=+3)(hL8v2-*IX^DaeLhszyry*;e_3!dS1(`_+Q<Ll~8KjjtEOW`WNvm2vr$q9yWNBdA;#@(;=2fAE{Vhj60$~bSb<-FhPfBU6Lx}<*-&fhTraIKT-l9m2%?Vf!xK-r;|wN_osw@5T57g2_lNl+*tJx<xl~EgnmBeb44LW^(`)-5^*+=bE0aL(7c!1DhGQ#7fq)0nEs0(Sr^gnvjHUQvx5MTa{p?qK|`b2Eg06Vs0zZ7;?=2!z4RPhIr42JC!l4yT@e`62WW0-kf*8IVEk#=vrYNO-e?OL`CO|HCc|Dn6HXeTajxfNmdkb<m_UJ9#5f^8>!xb(ZDQRpl+^ve+R3vtp1FR;bl{~^WZY!eow_xs5RUdU&Kt#_EHL%v68Jt+3XFVDe+0CsRLhp-bjG6oAQm&PIrtcld@wpp1g1l~Im7LpF_2J}0av^=*|mCO!?VZL1e0H#n$|#p+V{Y<2pO569)l_AOmN|~Ezu09HO8dCXABg9w2t%-Gn%z8s<5MCY63!p<<WR+p<(LZ8o3usZ^s&_GiJrD&SqM+?z+h<v7t$$7UC@98qXNgb^saO^$#eMp*|-mkA7Hg>!<_>%Uf;HTI(fa{<r-%^SR2y7nCL@N!%-p`ZOkTH$KThS;zJzlok{Z*NHbbHNncLMVT`j42}!BggoS8&`I?$FpL4cH*(T<#jJwQo^F_(W&AlBk&A}DzpT%*DTAdp-8>q`Iw=OPT)wAa>Ri9U#?2h29*I(5Wrp}DMxV(i^aR<1dcjLIjHYc81)o661?Eh)O>&Ub^YuYQ6_TC?O5M=`DIvi)9)o%>5KtFeaSSN;RMm>T&Wq@oBQs&ZBieKBW|$kc(-iYz^?o-dfwRy1kjJ}*e7NDjQ^Z80dv$k?*`;yN<sP+%)@2cQN*we7R*2=XtxhqTZkX?+Jm`7t^la@2+U^ZBe%0TmfVN!{q~xs7N^kRo123oDnO+=c^SsUYkPv&%u&Y7Ly%V75iJ9B?45vu*;(uymliBGdXb~kmS}v&~E6Ntsl*T~0XSyoUm@`}HI9)itC7d#<?krm>Wv>98!pF+obV@~?EGAPmikB@ZLza=ZVCO*Nl)nc}T_jy?)XnMJ<0IfcG#I{*Rfov=H%bY}9-qaV#K=5WIavNvn1;A+hC)$9^`gYj0c2T|P|ZqxUnX!x2%+NM3@prBy&Zuab?mp&-^t2OlOXhI=FL0dV<k{pP24&2aLP0@6m9M(GLx~y=TNg`=T*(QXAeU|j~wT=qQ?$6-O0#SJ^D_@$8x{u)%@^S6>1sEAnLy)fa)TN4Og99c|14da<9W&tJ3D%|I^L4u>>Vw<W(R!@P8;z0g4=E(P9=1MyGG7sI*(Ipb-j6;%CAYV$?egZC=rc1QmHExKYPqs7+3eEQ@1MuI;0h#fH4`;=b<a(?`YD#8IamF_pYO@bTpJ1!5Ud{@(NCWWgONPj)O^Iakzak;ry?0Cb3rNpP`!X~BG0^?g0lIzXstFRb%0Ii4eQZ9Hhe#|9_>(NGE3$hnGP-t8<AEKDBHc2c|z%TK*~`SWR)RH4h>gi^5RkKo2B&lM1fcxJ^=JTKQ>$iVP!ke{j^vZ1kG8w(m1llc+OGQqCLVgY{m?;S8#ApK<_VH+?o;owIz7o!;n6dpmo=7r@!HWnaq!^ZVgYS$~BN$KtV-%ix+9x?-(@UAwZm;+cwXko#Ke54C|UT6H&qlrI0UO|nDud^Ou^@eP&+JP7^qf}Kphc_9<?LyVk{|#NFmmhpcA>qIl-~*XQtb)uuqZRi0#W7BuZb&p2OkkSk`iwge<M%XpwFOWP3|<23bA3-<t|(qcpmMUQ*AI=t?^RvUR>J~!d2G5WBXPPKa&i$CH^dNAc($+@109LqNqTN71_CoeKDpsJwpqm*j<n)=GW1DgKy(nD$)8Gl7;*V_)!~V=N^N+&HCMY+!*1j{0~UmA$nC!22{vlaA!?43V1`l@4zdH&a`PH!pdyZiCj(K;jwOaN84JHOwMipF3SX?kEAJivPta{w1lJyr7&?&H3Jg@PEbYXSb|u=X3s!a`LjuC!6586B#2v0WIT@B}v_mPK_D==G4gstMFfg-i9^#gkn#mmOFxc>Oase?ts7Lpi#ehs1$=3i_8+iMn(m)gl2007zb$Uz-$66K*#yXD=YxxjW5ul+OgHhwOdy{|@v)Hn_s`TzeC8ystD<PjK#xE{oJu3c0hT@$|<G1v*6JwP5_1??y<<uX81&_&>;FXJkW@sNVLzntD_%bU5)22L;t~FEwe#Dp<%!yKWJ-wr2sK8$HQ|3o1GS^kjyz+I;C>1Ie3s?G-gwUp4vmUsPAHttP<Zogt$o*kjiFd8oxODu=EvaDEe+JD+*zKIc554ya&Znxh018{}V6(mcX&a+NyD6g-4;tQr9_mP98&e=XKxsZe3!NHRH2e>~Sa4K5WsyA~Jwv#|rcm0M5Xs-}NgDE=%*FOeTL#6LlozG?x(&~*k(JUlvZTF6_6%%fC7?toEIwV{;4JGRtq1JO1t%2pCz6;l1}U_x1*Q!geyko0aWaJ$fg4P&L(W-PxiA)R1Zze4n~xo^74hVxS1m=z&W0b=d7BqQ@@OCqOHJnifgz}mA`nbZhtB+gT4&AE4r?{%*{aQVgam%5*oFZrm&?*6!r{#<=Z6>~%HGW45HVyE=o!0mc0i|b&N)YsgH@7pzE00asZvgSCnd#$6z5~MB}bO*UDAq+za^P;2~|&ISYw|Nw>!c8`--@~2k7N_g-s7GACKWsF&2=QY%$Y=A?OPC&C~;ulhj1Svqz{!uUn$iUlN0ThTqx2<osqQYJRiLfjEJ#17|$DVZM94;b2-9$jIj0Fan!<l+S?wzFBl{5WxJmWl5_w8tRw^9XcLiM*T<PBDiHIiToS{rw*NPjIZdKMXxw<ghIku&*jCtha9xt?H4+D71vJg2q|}b*ci39_Nt%v+A)8<`36f!-_%|8`9&d({oR0Vf>0zXwLMhFz<8nA?^`gGQiMGo?aoLwlKB|^)I=41`k7D95;2Jt+Y8UVmW^#{LAO+1@mWWuN<K3}LmZm>((I67d9&~l;1(AfQy1ZAW|w5zmC*Lp!oYiH4(gOhgN%^a-#}dEgq>vI6IdloK$tyQ#hGYCjY?D6<xertTZ`$6hg39<5aS_HCV5&Jt)=G+UDu-f#dH24O1W|g-+ta&7%eU&_KDh4lo)e6iM6D3W617`%`!Ld!_{-dvhAOe=hosL*sPvj9>qA$<__wYr2nqyy<12*<W@xo#6nSQWK{zc)+eTtjKa6^ia_2qN9z1Z>-~N>5`iT0mXQX$kb3Ue=6fv_ZAA_vKS&5BEv^KuJu*)_e>$8+L4=H+tI|p5vz<X3bO}}2L%UW|Ex7u;Nvr~Utb0|SA)R&9^=A%9L?cjzf7zl_<@7hFD8ga4f225=#5|%t94VU=6?d*t3JG#wOkTM)h--2TuB3X}3Y!uIw8N%LetW*RpkqFAH)u*Gvl?pMcYav%9iUF<C8SFyDxCygeo||?F1dSCxmG+KJ_14EworWJGwPZ;pPd#AYpV$C_DJBF_8M~7SeFV*+dr^mcN5gaXHpO}Q_!IbdLa1U(mcHMitig$-l$y!(aQNwPtehX6Kf|2iPic|K2%sLq$YYrcdeHsT*1OVdW|zZja<<rY@P4&b7avJ8KmD3Jk(n*fgK!Nsv_A#AnyEdN$E%3!jFt#T|k20YBv~Iwe<mxdStTE$6*Xh>*IfNbH3l|8d@Zc#L5iw2PzgwaL^8jn}wlRzOIB5$D1GpT844g=a{ZEY~(8+!|sJTvbr*=6{8D(CPN*I)K#>~m31$L=yMkfU+)ACC1u3=g7MZiU=z~o)ZTYAE#*@e^c^W|$i0Ya-uZjMzK+&RqZX-Ii8=&BFcoI0qXaHXirX$fp6n`S$a6v$tXE#;W$A^f3LGHfh*6`)>!?fkLFnP=wD~mRE}o;_E~|hefM79>tM<P;V;T0ahgYF}x)s%cGbUSc8R3@b!$e|mdWV#x&K7o-{1F0+yP_H_+^g&sp+^nR?qw9=t4Y7dz>r2w{3;IlqVm{=nZt^_@sCfu^<t<OESL~r>eOzXIU>FyBz_G{T38dR4|8cU{rO@KYs{N52g}#rKoIm|_!H`d`qf}zbK54<;7+`-cYwIvZ#+B@?_Kxe@?JKAg;(=fr(xC-DypJi1^M`PSANY~w*kY`7gkxVNUj|nt?O9C8Q4FrYbTLb*ss8|1F4)>u4%%<%C5O-IIuN4Z2j!GDdQa8rh>dPv9I_}6exn&vvq#Vi1BJHy+=g?p?J11e-g7Db(f!ZjVZ#@8_LW5>#@hn1nes`?|HVG3tlv~A^6zceTqEM*bttm4dMuhNt7Yj)Woc)rqE1`-GjED#>_Z2mh&6*L}zdGM;5o1H?bvZe2P^>u?75-rJDpEr=>uZ6rn%(J959q%lP^9yKA0!7+CBo8%z#)h$9<3H&^dAu7q4>M9-7cVths#FaEV^`u?w~-5ZJ40uKk0OnD9^jd19NzfwXkE0vDzIm7+|v^2GF?5ij}W&}H)<Y@_q7$Rm9n#i4q;&ODleIDnBf5wCJ6&$Y#2L*OX?(`em<aVhFhEF!J`~<Cn5fk|vx@C8Uj_4Xhaho?EegiPrUicCOwwD$K{8Ep1H#R#IaMr4WQ2DxG;ei)$@&+v5u1v3R&jS#t07%j2+RZ)^$fgHX{!bV+h8uZjN{S@^kx78~K5G=3_A}Vj@SI<lp}F^*baj_ArSjrP2oo!Qa8iOGxsT{G<9j+1DtEW+(JDqb=e8mFI#0Mz#uIqk*eh0)9E)vvZ6K@WhrHDreKnwQ(!iGHB`zphu{`I&hyV7|)!TfFZZ2okuM)<wesZRftj&#8V@5GThS2>~T?wQamVE|AIomnriIs;E#0iz8<|0#;5e$L{yiahM=!6F|p9$Mb`wpPoUP(VrUqRBPD$|XTQOIwO1jBjtW}`eB09!+aph!_`o!;ylp6cO;;Vv0;E^a8LxURWXd^_~h6b85L>{G)WiO?VyHTO{+m)F&FJ!Cr53gjc9*r^3>?{71@->{SI8Xnq?M4Km9F9Vmk8Kn+OIF---*VrLhS%XP!oyxBlDLSnOrHR5IKF3)5l+jAkfDGQx@BkQ6d@^0GtpIBH0mwah9`-ziEf~zm3+bGbV<Rv1-Zo-IO{N@Wi+q(vmS7{&bk?^VWN+c&`5M-eVR&X7Wv*x;codThZJZ!ySA8Q#V3gZIEa_$jc^b(vvMH)VCah?{5-SDyf(AaFA*W4+mLaI9e;wxt!!iW&9^N2EcYblON<vd84v5!T$&maH1v^vz8Y~A54ycJTa$0b-`}3x%8o7bS$8z|_;G*h6b~*m0M?-}*$p4uW-ROAN%@^55`kovKtqNhtFoconnkU40uWWk(thmrUt(isvZmjJqhcY&`LSuo?8bYy@SUAMOqBEqpLx58xb!ciZCufy-vO*v<7Sx(qq~U#UpcyQb;D}33Q6x-;VuQp(&x5qYVa)dd#jN=it5pq2%1ifk|6ukSTO(KFN);aGg|OSXocwD&ml_?;9(T9a4_TBF^R=+(w7$a&jCP682vJ|Y8_N})ipo`01y7AjkHww{2Cu<SQhyW~Y9NsQ(DA~$h*MhlOOUrPzEEyL2?tbUR|Iz(p08SN6GzINZE(-bNIU`RD7-Z)Nts52LSwJ12rz&~(M4{mXUaeCiR8j!f+L;;UB01B#nUw9w<d$hBXBDq<+_LUPi;|a9nZ8_Q{S5!_~dE40`sweuMAlhyf10GC}#U|997{{vWR{5WL^lFS3OhIaRX>Cs@Poc7Eb|{04(ZE2^|kfMvj~jDK*6EhuqK&`QS}s`I$Q&=xbm@AhF4ikEu1s_HC|BT9UR$+3i-3@(Tn;FcO-!fAcQPGB@URR?<g2R|sQjwO#6es#>bOKeODRxxf)CDF%*}FAh@x!8`(bG+)v7V(N9M*)K0L{x--NVB|hlfTCsHIcS@rwoH?*&7~MMUk9)5RQ&Fk>Ybw)%O{l;teib5s%hr{-C-J|1AFYbSH%E6WXxT8|Ay}Z+@ndt8{|aNyPbJ?@lEZnoH)xtf=b8V#K55j=YNa^<2k0naQ#$a)j#=psYZMroQMqP3b=@n-y4*R+IP?ugpQg?0hbj)3)dc!Nt=sb-tuBhSXT?Do$C1js^`&Ob$q$=4|(i2bRdbr8+ag(toeY>KwkWS{=`QGFijYW7Ws5T9PWW8PEb9JjL(?%wn^(gjKQcw^-a=&2LAmIow&ki&5(138{j8B<j8teJowLD!$>3i|L_gB1?PduNF6HVPmM^?H1)VC-S091%G}(1w)oey43tA;G>}trz>%3RAY(q>07DJukijwhH`h??;_v3}QGAU^qT4=lK>ttPUB4B1o=+WY-)xaMrT1Yelm=|`sS?DRb|CfI)<z0+NGdXt%|vE=2GCVUwcYq{@Pl{qzNc}yY_plNdp_L>O@+K%3y>~GhK7Djsbh_ZmW^idY4SVD{=Mai3Pgv=<$$nrstS5jv=K(lg79YUf%Y1K6kbhMweq08KS>J@^Vxu%Vmm;Gu{Jz(k!F-M3KHORCDPLIFsrF^S`gDh80vwGWip|+7|LNwD_jwkNSf+rDpM|9>Fq)A3Jgsa1<2$Oz04Q%bhTFYZi$^K4;y{KzLg>=LZVfM6+Syvw|&S@q*~bB-zMpBMQw|;j(V!%s2b-mRjd(kX$?Iyg<M!hLY{ysK#x-3`Pqb#Jhx)Eboo{_Nx?Iyi_5xJuCuIEk!=)em%c4<uW}f>wU^Tk#hO+NdK`G1n7;Q1(#*k%RFvs?5-*tWD>Z66<ah&eyFK;CsP9G=IK*t^n*(uPLIg`aRat!MU;e~wPz7g(I)#xsnLYb~LoV}D_S#zys|Lo05*{37cYh`%bYVF8sm>1=PRk{<$0$!mifXD|yth?ze0yLz+iSE6|F&AKOU}9^--K;ZW=#SvW!}^~-~Be6E&env(#Gt~AlyjY(xg)*O<yTAFiewh{LhEpd?s=+4sF6=MC{J5n&@_!uAKBwn<U+7Fg`Gv%_@GY39pb0`c5MKxUjH^nmzhwSS^8$*{gh1-@i$yoJe`WI!fu|nEVW`K@dQDO|mI~sF@1@A<xiR617!S$THI{)zBfI9vJLt=@30Y$^DlieSdiTnLe5Ox7Hk7Xn-qJ$8Mmm!D|8GdiAThK$t5JQYj7;1>+)RZPHrOe&cY5PAubvl4E5-$4(gZt5sXgpRD)0@L_yu+5vPcs5_I<cp05C{bW>o#{C2+VQYw`JHn5-tQ#=!Iq9+1SNB71(9i)}6aEW;zCsv;lij<6g^|9n4IDT;GUuqv=eoa)irchm;kf;rzWP&l0<?-ofmjXDA3GM_UCVax8_GPY@`Gd8w2FPCj2lGS`n31%{${b0&VBqTa%l$*r37`5{@mz3P9lNnm-7nzB?i7<Kb+PUrbKDq6M#dIjy<41?9U)}-qwiVlYw-^c9itJ8x%PXlvR39BvPEhd#=Dqd6COS<1nW$r!T=Co94_J3AV}+9%LkLU<*3;8!ZTL$0Gcr^{O*FZI9VRWZ}{POe)vE%mCeHC_b#Miy-F--F>P!5jZ@D6B?LO|3dHKUMtJX7HP+hDFg^@gw;3RPXimo^Hifw)e}pGGdNO?eu>9xs2C$6qmW(wQdmj=Pt!^l5^JASl&Pg+goixodDhZrfDQSvpYNDR-6G0`Yt!-wpC#)vT+`X~aYZ{mI1j5Mr)8sdMgnjg%}T)3nLZS$dK)1(7P4KXX%1F>9J5spGYO|Y#xO88xC@hOHO25i6ySbCTq#Z+s;fH2(}@*q?8b@0?7$bNI-36<pZ7;!pitoe#~XQPTZ{iD+f=&y6A_b?1G%z{?vRW3MMJz}2R>2XGS3`v!dB!{bAn*Ys6GA0Ivp@C>6SnpNNOWI<}et%Kk?+VShqR8;FENE3r3#fPiKlH!H}1d{sY&>o*SQF#3Od(@)Ogj384U&OT$i9u%F!{;4KmE#N$A;ZGq!=1W-RfTC?)!L(}IE=c^F+fh>U?V_YrFHFThdzFCftv0Y6El;FG{+tO5pFDdmXdDzfEBFB&|Ne@m2?xv(*!FoKmtD)lH{s{)0g`u{g4bK6PI^saia`U=5LW_|c#xe#fh&0SzCI#(IN-_|`N-);Aci;Z8m0DCwtu*jo{4|<O8nYxwzKjo*$$hs#a-123Y_&6irh1yu*W7)3xrR9LL;<FjZx!bk0OWQ1@KtN9`4ZMrqXYIx5-IC$3GG=^{<d`5>MPGVEUE?%6&)`%5Ggjk8LJS=vMFRNss+L!I!Z{!27)0lT7~$s?^A-O*ke8|h;V7sSbYSsjTgh{QnU@7WTAdb5fb>nW^E_pvdFGuPuV9;n5dzIwzyu7)Ai|CZ#xc){#gVKFdx4||H|Ng$y1H*Ywov@=c2Mm2EkKmA`M-QU=o+3ICcFsbKKv-gqY^5Ab!a@g=pK?1dN>v20=|rnNp2Tn-mIOul2Fgh6IXFU<~XNg9nsj_=*z+=`23W?Dukw81WbTL#lr^MK3$r`1C_#g_;YExlr~o9t$k>ZH=WQt(WqvjvKpC(Baq96b`0%fyO@JB6O`72_llHE?M-~D<ZxQoANb*uPaw=k0=9Qm$$=BYowvc+Ko{fCaduS3Ra6XB~Uob)1T=9U*?ToU+q5ld|&K3b#FIED2CJ*6L#YI9fy=se^Ug6-;Yna@P%btsD1{;bI~?jvpA^sC1V(H$E2FdK;TRh_~H-%BE)X(*`s0O;QDF;K!mU-j%<8u9}`^Tb(-|%N9^l7&_{TA{Cboionct&JdVCN%cDe$vEyBK^b9dn)NpTV8ceEZHkS-@WecCcz29k6Yii&Tt<Mh)a~VW#$PJznm6$iPrN2aM^jrf5uaeTEb&J*u`NQlT!Zv$!xY~Z)=T6?gdaGII_sbp)+EERNJk(p@D!O9)iH`8%4KeGNwCL|O)#_Pj(>$<fsXH`<BPL_IlvTG~2x1PoFNzy*YGzbD?es?BaPaaP9aaknHnpBq2Aa47g&}lAzT1O6YTAgEu;O3YSPdK>3EujHsfkCGh#DIyHUdXsMdE12Ez@tKYQ7MWx484ni!gvM<TAbooC=4lS>@R^btvM5`dp)iWKrb8AK@$jS#`Rsx{lZk$*I(1!v%3I?R)5TV!-&z#*4FU7(yUkfD!X?MY3rm$E^{uo3e}{7Z5n~qmax~;OsHuWIKk+(RiucVmS63Xv#0T0ZgG7|HL4QWt8zUVKht){!BJIszLBosl!%bJr(^sPQ~dcFsM;Dm&%M}|88a>7&)iH^s|mHud_gqVmpcX?x@rWDm6Oh(di!}`@iR6D{X~iMq%8xNzsmlL$j{`|B-O=l9o<6wFah<34DU;JMXcG9)R6Uy8(EXo)5J6U%^=aRT5;_1I|7gX*O44@hQyIDh3EwwN)!z=H-H05|8MWlS9<pA1oyVk(@@F;tHq*4C-yLm_R20o3~!4<<VLQ=u*S)VWlGl0*`c3^&~J6cO<Z!UBij(UMFqUFIIHpHi5-6%SeI`h1cb3kSFVkL%VvCvoS+IA?{kg`py_R>>0DF+uNR;zP#|B=~AQljBv9WPI9l?uEWSS1y<~-&$Y*0k1yfsz65q|3gx^6v-c{Dh^pe-|5@J}^v~KUijBA%5)RK7?0_W=+*xr@V5N$)e;GIBrM3|4Lv1wW>)$DRSjYxDNVisCa9Hue2BSEp5p#+DLoZ@Bf*}AvMlAPeJyVqIb{f}<O85h+ohIl>mGO3v36WY>jgbWr%8k)CcdHQz_PTpzj{gh*BD$t<jRNxVil9k5hj89RkM7je`1lk5pi0a^^xS;v0snPD>8;dK^`L$oLGG_v`QcaVC>Z>4v?TKHgMVRfj|gk>)?YZjvCa1KYz}cQZJm4{yrR8hg@h^2*<M7W5x<1;NWbGJg<;=apr9aJ*FPc8J2$?7n(^k4v6qP=!Z@7lqoL4$gk^=}jw=#Re=YmXJ+0kPtc9UBudq%9HQ_3)Xc@>O{q^H!C9eKbTPF15NTcFhIZWlKmM+hkm~H`Cd>}Hf6KLJ#Hb}>=smwn@)d;xviunvSVcNN2Hn16b4SKa6ahX`o)3HfFljtUEmX;^VAz5<H3MfTG?L(DFjXBqvnDiqx%Rz((;4L*{kH`^8dc#|!xz8gqC0&b?M%GUD44OH@M!{Hos+OwYQt#`}WOLE%dR9V26y_E^)MqR4^NCB^Bil<_pIjD>{^qMeO!Ez7o+wt9lMq+v)@-E{25Xma6!MTnsehQPf!q_}Fa8(n?Ku291bSay0Ywg8?AmA7kID~RYT8GrJ~2G!3758^&Uw}kkBrpVw=@^1JdGpEy~A9{kXH$jjjpUXx1Hx4AE8RYw8vQP@62a1#N@;xpObIQkcO_SdnHw$>iP=BcmS*@=EC>5f=|R@7mN9?$YS#Nl-HJwhyA$9tC04PU+ZQ7hJm$bgu15sE|~M(geTaZQ~I9dMN#1rh`>2Et73J0!;8|_kVda)W*<^TgvjGWDh_!jk#LB;QYpaUFG8uWaG{u8Hg+d$y+l^}jsC=|P?~XC$tYB9802AdbX5c#L4LGRnPoLOU<EivQPm4V+p3_L8If)cZ;0(jT(>$b4G6fkXFmnnHl{NVto;PeMs}Mu_js)|a|^*Z2*%tqCn7}`7kCLo=Uw>2<u>VZCWt`L!}}s2Ml4CD71zVL&NsDFZ;rUNwXM4npo?knMKuGAhZp_E)P<295AjobWuks^yX8nacO13r%RbFHH1oy_C4tvnCA2AK-gC1rM0Ph98;pIc7^ZX`0Fam1$TDG6zj_dK-t4npVJ%sf@e?@5k43g6jFVb0Gu&wXw6~mb{pX0xH+uJ8>U6fafOSXu)6&1urxQ|P107+9G_gc|^6Fpg@D$SbU+IQ0uNEYSU?JRbtJskr4xOQkq5NYH0dEr`9ky=}*QsD~DBW`rBYXI}q3R4XuPiX208wZG`B)6$B(J<To_cSiv-g4s2REz(JR#+WzkYRjqYD&?vyj?#a3(Bjy#pWj5<oV0Tm+fwVz)X5cHg2UUJ!aKA|neg#ta3{!SQc6tDf9wtQ9n^#~j1BW?=IP-q;(vR1t*rOT+zHAE%Wfi@$CAe1Zi$umXiEeA$I!EAxI%oLqTn%}AU9VRY8Fip?0Li~vb^Q16K{VZ|JzlJOtHDSuuZgbc|SPRoeSU^Y>0EC!7TQqY>0;Z05PjtU-JN#Ul5!6kQ*j~3N4_}33zT33P@4!2oprEZr8OZG4Go;y~o6Rcbe%s`94JRX;XP;!+>P4-5cfyKDDM8gpEj+4mZE*s;nVq-;Iei{{gc9If8|Gk%x&Do|2H(1{f-U*JS94y*$R6vlp5c5uCF7({^u@ujR%AtU#sgGf3=JUG_N-?0!MEVaqDG5R?v$U}dSI%u1n-xqGOjFrG8#z*@UpqzuN?AJrg?=+=eG`)uaV(fno(g1}`utueLU2$QoTe2a&v9Y=YDW1zNX}S(bbG8Cyc!RbR~}%7i<&&SD{Qb9h4Hn(B(qA+<ieS&Ad>!UxoK?)tK#;K-Hs8Z3QoQ|x)t^Aag}QMf*E86;jI}-cBaKCp2?5gPwCP)BN#%fDj4{)A{H3b{HFw4rO4yy7+<Pj?wA!a(P|&&O1?Uyg9xc%@XQ6M=+ZiEn%;qD>Tv&fq6j1sp@q8CT2++!OP*Rf_xL!=0XKAwSb%&48-i5j2}vv{7L0A781hL>*tecetCKeraAKHmUiIlUfZ!J!hT(|^D<u)Rt(j}lcL8`G?x}ONYK2UlI~-GLtT_E=B^U4xMl`ySbr|!SWR|a-WAM*r0slnmvo{AZ{JoB~KOTRtb>%$N*tpaQYRbMVcb#0F6$`18jB$>sMSje`_TMrCYAd_eqD<^$r&G*BySj-yA$!J{qpt%qZ@6jMn3LLHIPD#|EjP#rr}Vpr^NL_jDuH7t=BisKF4H=pvRpe*p`vNYY5fyITvzzlo7(gr%A_ak{^iPkWWwGGscxlF@F9<dA>vy+OQ}3+0a^g?<Ieoam5qh9Np+!=mqjKhfslA{qSGUUyt*cqnliT>!Mxg-tzu?NfPLW-h^}~(?k=DzW2tB+4pXIFtCr44@NpJ)7J7IlTmqKB&!OmNjfvsu7G3>982J<e*K@5NlH+7Z0sbo*{dy1uv2G&*H&GT&+?YCRjo<ef$ua>Gv>C<TgQXnZz50XcfC72Z{tCd#FP&=7*nV;!Pg4V#KUk}fb8$mRy5x%iv}`QB;}oP8r?s{1Ni8UNvPY%W;*c8vm5*bIgb}5sLO88}9oL}TH(`;Dy1i#V56gF`mPC9B5d5D1Tygi7A>K9CbLXezv$>lhs9@&<RvbDXswb0lz?-sUb|6gOVrt84m{}Y{8^l-KGj8LDUbc^&cL!NE&NT7s?J!8f5u5hN#2v4Y(3>-);01XMzQVtJ6>>6fGhU7{!dH=whHqRQ2u1+RWe6zlwdcX3XRZspU%(ow!Q(jH(ZnRAb@n+8bH^z}5AA=@YD3di($m6!PRowY$)so`n%v<hc%mF8=knyjdih1MX8lkS%Eaq7=8I%do)kiP(Aa*B3(YCWB@84EdwYVIGPZ0klu8U^1@(@bCyjLDH!~b$Zc^r8OiViyfG9~fC>!DLEn@LF*TAU^3y8dv(2ng!mXzkMT4X#I1!EYDyRj1=Wi01AKqVacg6g`I{tP41Yh|dTC)QB)XP659xWa!wetG{CN!V>E^MKq^CNInXlUzCw7~hY!tW(CrzI8%=EA+nfW~}J^>z;+W0P1)$SzHx39U+vahJ9tu_C1{+po+%z`aN$Q4QU!My;XtkIMo$SuNOg3^5TjnAw}wG)kodB!#!IQ(adG$bsW$}iScFd!8kNSHS#%?k_j3dUb^87>?^hjY&sL>4Vs>tfKkNsQypor_fELWUi_1JL0o;4_7%&CR^KFy6)mP15AKCR3p-Wfhm&)Y!ZiXEBaFtz+!bgvqtVy6WDAIkL$Sjaxc#2%Xi>)O&Zf+S7Uxlpd{dR@qmKo_eLdViGqUcTFqNa%*MB_tk5uRNIYbYV;<Q1pqsdSa)9Tw5o%gF^B3*E0?QeQJI`My@bD)&*GVSnr=3Mlt=-mSdOHqPJ_A>PZd5PgqN?H8*|GVtAud1N`bEM2LBs3cMAx<SjyGhw;Q)#Ctl6FSN;s9Ml`m;#MrZ=gpPQihc6JRCM-depu!ElnjCqe7YZ91ob8AhL%+dy#xg$RrG)TU8TaQUWk!OFDB^g&`s7vYa!C-Vw<&CuX<az&Dee1!)qvl=xcgyFN5zCj3vZ$lRAJEcX4kDWbMUN^=T9p#{_?mm8rU?{*<qR5a#^c0y<n8`K!O>szpJ42xjm*)+!HOOOW983(h;bV^^NOOuxbNO4_<2lgyph=#)Pa;fm1nh79c~OsGL6i#9a7~uSm5g7rANUeprCwNGVK~9WrC@9lV53o5KsmYGU{C6%wv<~NcMVU-BBW~teUzpOisb}0#VDIpY_ZYDgK7erCpOFaxJM`(zo0il^MqGJt@@`;SVPu0)=*F$6?RDL+&RCT;T)ggs`jC4{%n}^xNbOa=F0A%ZC`Smot9-D3?Smd`V+*7jV}P<(co&~HuAKgoY<_9h-Zv0ke*hY*!ar8Id)=m|DR4BV(`{1W+wMksbEUM=Mhyfm!_r*rI?_2_jjUHYD`8la)1R0-VEJ}>9~?)MlRq(hxW)}%L*B*a+o0o_M-|VX>JQu4p<d+lWPKM6Zq6KdGo1XL^yku=xL-={S6hy;O@xjEmx+|ijm05zh(SZpzm=ziE#ofS_dQoY!-r;jk%ANjMOkbY&S2IFF_fHE3+d|zk7w+k4>O{ls9{P`G+=`@OfIv&KBvZmV`z;B~i?+;WBNk%2G99W#-L?#r8sAVvC>3B+SE!NruM%dvrNTzd-j9P?0sQHs1~xz%JM$c8FHUeypQ~b66rlikQNQ|G0P#LZ3ZnN(N^y@HwQYaT=uwGjR<=-z>ZcaQhe9SYwPM|9Z@Ui3Vp<zM9w)#f?~12|frEx?;Y_mZ=+JRS4PHA0HA15(DnE;QzaEt`#=IIiKj97b^(t<rE_)l5*%Y%gBJ9*i?nM{7l8H%W{W8wH}w=&{NhuiD#G08}9DMBcGZ@e6U;Vkh~;Ge^b_GcYF<HFb?LGBun+glrre%vb(;|DA4?a`wiWam6gF}ZvVFr-AUg1BKW}r3~}LV);tNbuX&X?M(wZtmphCpI4_<@R#Em|__7F@=&Twh#81u<iI~+vW7n`I$*N3|pp~ZxhMf>CVRteK7l&0DsX;62oLgf&<3N=bW<-+wt_(E>z169t(YpX#b2yl>Zs9RY0O{v;G;`D9JwBh;cSI()WWy|LavZ`*QtGC+@`As2Gj2CQnP+9Ask^yr{A&xOMghXM#XDpUiH2!Uz0?AlJ)Drm11%10{`ZsWg{iZq-nQ04`dQ=2io~MZo2i_J@vHSwwr0?pr~a#DsTW|HTg&q`J=sGoSUNZe1mt2R;GeZ(C(Tu`?`ybfL?D&5af#^dTvgbDMRZYHyOn1yln8keMa02LZ}h^^QJCSi9QWwB_sfLek-*WOIm2C{2`*m=FIKs{QeNG2CFR4m)An*G2VMyZQ|(bYaH}h<02VmRy=!GyAsMrEt@Xem*wNNnTYwU_ic4D<2c-h9(<;A!cGMU>XGkMfny9&1nJomTk9kY6ub<!=v?j=cMAh#8lg<gW>WOtW1{~ot<Xatbb)S280K<<U1gK*68^Z!mye7d`Ei{ER<m&g;TGoelmAqB(YgrC(i*%3lo~*<WViyANaAQy8nrxTnw9<152-B!rwh0{TKp5YXWIVK!faKY9X|-NP|D7Rk5pR9EE*sdG{^eijsdamCw19JvXhbxfC(GIL!ZhP`yQ{+mLdXA(dyi+P9S@Kr#5r!Kmz}xV`zm-dpCsjTeC?#Adu~M+O_)ZTn04L%j;oFT7f>KGhB#2j2O=H#0^G^)pbAz)|JrGlrai<7Hadc%*nXI69A$9#<=E*e50|WyH9&uARS_g}1<EM8)q9eUF1{;wEIix6brWm!4?UD(sU<UuVBYTO1d`tkafto=6c#VytipGLuk{Ej`TT@4d_rLk+V-HXp<$&-@@zwzt4(8u&MMb6($MqaJ;V~=9Sk|YS*Vas1Gx@m+ip>K(O|=@aiZ;KSgrdBK2WA;r61_`DM4EMy6Htz3Lt7ULU54`P%wPs_dg^OdL3F(a)mXI+`z7$=_|BkR0NMC+TNjP(17*TsmnB9KDc;|B4x1c<93PiPHce`a6rkGvn`O;0P*TJ$Kh){0E+3>LT)RII=K}~Q!)EDM18#%fx}EK>m;1y`S{@Y8fXyoBYSnT8BX_uaPNQs6%(lEt8X3YblGaAb*rAHuMq;#L!N%g8MddK1moM+cJ!=iQ4>%u<;@MrsUOP6nM|Y7Zx-mJkKPQN*<n21-s2FhzG;LaLp}qpdz)O@4G2{l5$QfqD|x;AK|%)viuNp|Pfq-|!95{!*B%K1{RepYW#`d-tr^K{MGDZb^d;QkJ6~Yw2X*~db{m^Y=2ztghpN302x!9^wp}J8*ouDPbVQqTq^}*}#+8>)bsbqy{U|0XXPXTHkM=yhyrl(ttW(#kpxQ1)F-_K9fmyhs`rKUK|H0;s+L=AO!J#j$+#&{Nw`0S4VMPh_os*u-0aZX0kRB#t5<V}?Ojj-$Z+e5kh<2|^rOaKYbeS?ElW^r22(>&E`&48vB2UK94Q$sT1!%&_KQRM}&l4^f6YWFHMu6|CpHu1b8e^(f6+gy^bea;!>S)Ip6Sm-27PC<1DMm&o3N~9N-{jlWKxGqT(6Q&6vg>OQO<Ii~GoJEl_*!XiR<e2Hh9D8Ng$Qi-LvTt%*=D(v*SFM$t`qwUP0`w0Gb`c@000z&N5#^L*&ef|JEF?|@MvCZq1_1MBn~1{B=)p_QJBT2m4tj*mE*hov?^Lr-(p#LSU1whZKX^7a&d7W^>?be<N~-VXqfqTz&1!Q51e?}RN2b-1hW1iv(S6=nM>f_K*wc65$YVl%!=Wdp*zd$Y9@wYdD9Qosv{X!DBH;&N(|12NH-vv7vz~i|7$Dg-^XA;+;#I|4tgxUkqEzfxOp8uxuHMUP%@g9c*5ZW)b|S3)Fv{eEZi`lCznT8wFy|ZUpo1*Va|N{!mY-NA-R;EyE3A($SPoQG91Q~Z-Z(SGtTinjX1A~zqVX!t(ssA7bCIdTt+`27Yj_8PJCndKs1FBW#o;6qPvA4e4>sLLi>A<pJomjgE2JHro{kUJPP%SE$R%S{uuDCub7X|Jp2|Paj9Js6~0d4KU_c^WuDkR9%CdJ#i06`^7^I#Xl~K#;_GjJ0iToqPkYHi$l|jkn&7L)xB~X%E7E`nO~KhNq(p`o>s1>=Defd@);f%m<`TE~z!A_jo+f)DWIfp4Q-e$_IP+jrP&@ToDpSftNBJ?H9*?I&sS68DrHgb)BnuoV5UJ|SmGvnDn)rs%lqhI|v3%}$r+QG1jSd1@uoaf^KBhbT2*P`-Ldx7lpDbDJ0cXdgZu&61R<)wTg~oVi#%h#SrK^WdYO**jC8XAI2(eGpBXDwoerLStUHD_-2xw%!mE8u-4F-70JjZ6c&Esf4Q{!YiG|Sd#H0nlgz<RwuSuJZDa@X*pw<)X8iA&D1Y?q{-5-ZcRt2nOr(4e5Nttpt->Y5#c^azp^`TY!eVomS2B%QCaBdQQ6B3Oa3N>0(@MTK&SM|w}kc!!2W$j6VsKTm8>hq8&>m{kiMkx|<^%>QjJD<<{NE~5I=8p~U9><pMNj*3q~rKP*m@K&5is_!20O!WP3(rgT1d2kipuWU0)a8`KV=yYWWNXRYT^$>@8uG(fy<$4Tg5L-*zO=D*wKi<E`MwsjuAn~`B)TZ&>um#kk0bd)EN-3+1nY;5!U!kpC93(uAlO9nSx9%lhTd9A)&0Egp*%Q_Wi+pk;hRTprI3FqPU_S9QgXLCh%b9Q;u)oWEJ76{HG4A^`2OXH=12hs~@%dF<bO4VYk^3O!{?0-+kQY<};pWdd%c|@okB40AvOkHO?|(EQC$|~u+krQykw;Z(Vt*Yt5DekGU06{^e5HoT8N^C(&2ZL3G5uUW=UL$tpSlo*eW`6L2UAJG*+NPSZ^TDM9+4_GV4>eYdB^h}`FVZPr)Uk*JPzHOxR#9OG%fPw=<FhlbjE29Xtm6Y|Fa*%>2M=PrxqJV52=St!Ympd$Np#U7Gme?qW}O9rC`kx8o^7B@8PjVjJ$*Ya^Zl~uR=H#F7HTU0V#C7Zaj%l{iefEy1sBwcw5U^`X+7##kLjF=)xM#t|hecqvEtaFvMF28NMcu&KXS~co#C!j6G-m?8yNOC^5(fC<aJWE@K0c3xUi$(gQ<amiJ-M45)^lU@X{{2VhjSGXFyM-yaEkhW1Jk6ti%29YlA)s>o!GZj?NUdRBu0yERo?rrCWF)ym;ff|Ahza;}oc0tT{U=r5gBrlq$Fr7D_Gs`y$_jtTWXf%K!v2N$vn5TWVFO|+Kii#{p#=2Xyhvsn3)6X5$Em~EYa#9S=st@vTsq6?8&`u`AJtL7iK2z~SHaG&LK3~i%gI9$FE65>;3o)>A674$-L9s~+wn#PmOqD%3ls*-HK6eed5JeI;l7+rZl8La=U8C0cNz^b%?DwddGfH~;D9cFls$#S4ZsnkIFw1NzdkW3AcBe)vKAH`)ZzS!%EOUn=t-WSY8nP=!6I52^3khTz2buExpWT1b?bDEfQ6>wg*9qo%Fxi}qryBQ57-fnJO!gZ51A<k88X_k|PSSOcl<9o-sTso@UKWLFtM#Pe8Wlo+lZHTeFb|<TE?R$fqWx6`Ji^=bgp%R}#wd(yOcp=uatkZ#?KuRNFXG#-Ga|0da<Z_#~wl|DC1z#Gtv0?%zP!dh}8^m}@HM(>A`n{bmBBvEJ`mbyNGNSF&Fr%u+6ANKr2r_sb1jk!(@Cqxj5{ZJ}f-ALQ_Qses@3O<FE9D+}pBrIg8n6#g%=o)2nm#t~Izt6|0xR1lAQ4{w<7lN@5S{ojtio}&NeX|I;D3bokp=HTq0tHpNPEONSl?aD8wVi70(NEg)Jsu_k4+Et6@%T#6lQp&`RFZ%`HM+C7JnSXVoOayIZgyN<+!&?*MFAtvU3zYZ~N}Zd3y;QzL*1pj1Y+D!AM2CUp4og46%?Tbf#;0gr3^_$Ksj4<W#g`{QJ!+-Q?b~sAkaUl9Kz)aH-<m*$SNO1;=XobmknPfF*0Q0Fuu>^yU)D>yzcs-P}UydRE$%{x9urd7+T0O+_xgc~Thpn6Dra;soi>vc2c_W{$<c$A?r52Tl)1JkY`c=rXR3#l&Ee0O#%BJS6p9*`a_+fwF5H%XlO~YQ*X)=$pCD5a{7MS`ln5o2w2CocfndSSpa<tNz-Yd-t+VM;QM>y1Lzn4d(MR1L%Rd_kw){iFFj~3z`XRF#?rtu7=;CRaSi@jHE9Y>Vq#6=aquZ_>jJi&D$_jUj%={_y7j<6kxTl`lH!oQQ>`o5aZ!mw#alxmhV#Ua!<6Lxis5KK`$@#PzF!PrjG!X->aKj?7-b_cOGaWO9EjuLn#j18Pnd^iBaSJ=t@nbn<b^n2oNpnS66tnpKsb%^f=o5=^aR>RFi7fpLG>30-~6gUl#mgJa03<838=|KZAJ1_Cb|P2|At%37U=q^`}I#mGrpCsf{RzXE`Ea`&-w@f9?lbrav2BZ7_iGJMB=QO%vFATDte18#Owo9z?8?axBZiMCK!#mmo5zh^RsE5#j`Gii}K26?BR<N1@$NOS_CTn&keU11n?1z?6y0m3Y;)NIiPiFoS#8(_~nE;H3i$zXT>0?mVmxxoR&IbNm>!jMo6AtV&ee^T`PknJs<#PC4JrT?`113NuCYcN3-&;Bqj;^Zemzep+ifFfQ6R0|5}GVZj`|yCi)z1gik`G;z&^E<RT&eQrd0H~;>fk;m{B0I}KH{bEgzXnphKiUxoekn1YnAQ0R0Ha`bw8DX@_Cwmph1-wygFZtXZ-v`f;s5>AG2IK)MJj*}dSO1!&Mr=EC7MFW)c*sY4o>{r+;fmN}Hxe$gSxf#JpPa#A(>XW<s1-b*K2OP%+f<Mi2Q(E5Y~uyhMu1B)VY&}Ac#@<Le5J;ZL_=`kvmlHL(`K=VVaP?K_tI*4ky>^C{7mJhJE9@Q$YuovOBgL!`<~KDz*NV}&OYM0MO)koOh)A|yG)As2zk}*lv0!vCfs>ze+*cP#KO?rKt`=FVxpn;yk2xKRc>-F0}tPC-psd6m^#D!(Uy_2UnIM|Tg&!vUZ^8@#^~JhWL(6?{oxt?p&A2nY>BZ&=Vu}!7&V9l>*aCD8zu;~cb~ZdF<*vD>7O8%q4gg8$jCN>e2S`2ls|oMSnjo9Ey$kwa@k#ca42@uUncohhX>cwEfWOPqwn@^U@XC_7osGBfqin)e=X-VefN@=jSYBaSd`8qs|u*Ikd$T!C4GJsqg@KtHF}ELT%}RTDx)c|3rGp*NZVX1J}DDcZ2*w$uwhOZYV4zfS|ePcb0)k2eeB!8l^@7LTGG`{y!9u)@D7+E&VQ+5l(Rbju{nxZaT1QH8l@c|K>L<XOS;?R^&y+I!{+M)bgzP}GDT98q9}%YC1wAJx>F{4@CG5$Q1BB(pQ|?Ww!s)7wHl3)vrkS=Sht;vJ5LL+rQxX0RHxkLaaS@9<$QBytf!|k_)$e>>)b%r1LX8@tr*ZlK~*^4tLT+dZrd^wkmOv!bX;N;9@m-~M)DW$#g;B+Az(u$?h)z`DIh3)nBH28=uwG72QT)p!}TzjuR>ObH8jM8$b-4n!z5G+@xzl0oLxdX+^SnV@#Gc3Z=x#LE^g0|RI^qXlD|~PW~l${^sSjilinyhOY5gdMs`SOsCjleQTpt1GtM+sMZvn=z5y5+v!6&R{WZWtqD35Q7Is@veDMDzm8ni8yGtCUPQ4wujH8|D#+qyY1Oxlkj69r_9|dUwGwsl|6cGc-qu}W~#CQ`gxogB{NT}gszXcOE2__z6(L{L)zxNn)YUOz2B~<MZdANZ=qZ2A12Uc7YA8E;v-fKNOi8zvn$})#jj1-JQdCD^yMRv!y)>OiHWoRTylzgo*q({&(vfwQ0%7($MbNhtEVE{5)98GRB3J|U_Tfu2Ih%RuDzNhs$p(YK|EL7Aa#sF$2ru0!+w8y)0Z8$)m;RCJHkOK<xG^V<kQve0-c9(3N3?g^~67kxcyV28=dRuy9sLTGEq{!rVh4|k{0<l<Ff(ph`s=G_#c;4B}?kp$ikiPA3p591Tdyl7lvP&cuNIDn^LyvYQnF@s++~kB7YJ<L`z6bz8yXvU~n5P4EhLL1S%ZmBNn2JG2NLyFOt|Fi^hIa=VJ0%O05oe{)%ks4s1Z8VcrcVtC>ZlpsG-{oYdo(ZVPIO6Az2uRV*R(h%lcaHa6z^g2Fqm}<p8%mcem|(l@y^H!?shbB(@`}dnHO~qElO84E+`9AGSyn^hgZoe;c3)0R)svkaZctQZWYA)Mw)1#2i%lnXF5Ff+~R<f1I!1Mv5Q<_ob99N2}|qgO>{SDU+PR|Jb_Vm6NYB&Ntk1{5RIDmp+YJb4pCzOLLxdsOjKHi8G`|3Kt3p147A)4t%OS4L?YpW=LOBjlL1_e3pUs?FNlZMm(3a2>{6~)ZR(}B8cz+rV_T3}Sh;NKI0f~v<mPR^A-}v2^|ERQ*rjKuB799W?;xRIa#Mi*w1w}nj<oPtWA-v$4h93`6v@~@Zy|w!IS>IOI|yUUU#|=0rSVj1^3uFa8HU|%n1MjR+tnNQynB8yl^g{!1>9*ApFqxQZ}hCq;QfaEO!JkcD9!bwDF!l?Je35c?tAVfHDtM$4(;$C#6YXQFQs6A=I5mVj75@wd$tumX3k>It=0g$A&0>fp+l2<ypFoJLw#)uS!{s`PAiCd%V76qqa(Qs3&{!-u7s0}Kh7HkTh7GO?Gm(WJ$6P(v*Q>wDK;_{Ql;BpA3o&XQt_QKiAruwLX{aO$H8Th%}{W>3PE_iT)&(Ht_M#P(GDk)><*SPAWf7;JT1hT`YiU7{ZJNF@t@3LEyQpszc$fa;dhU(J$a?_Eu`HXW|DR?UDNlzzPWk^bk;G|l+jVXo+ICJ#f&EytpMx-5B#1sR3uYC^ZH=&91~CmPiGj(V7|&8j*J}3`@-)1o0@O!x=d7f!T^YVeSZZl|1K*xx`xjWtb0g&y;R>XK{+pO@g*fbtqQXkWoU-LZF>IIBgP(j2zLAsgQL-}+sOu6$jF!<s{@PDfmNw~BFRjhq|;4eN<iqZRhs^-0u?spERX{|{Qu2Fm3=X5!29Od7us|wNQr?@!^74dYj$P}aHNO^5N+%%GIyWskTBHq*;RC@0@|@|vp7?amH?v_{e6ZAPL4K2(Fx$%(?=88Zi!-Jo_oxt=3P!4iMbFXNkJ3lm{Z5+AUJN~jx!Ly0QF_fv7&Fw(M0(Es)?0lsP@85RdD-bVcc8!LyWMzP*WW$_j=~}`iYPuavbDF^qZmI!IvWyl&$s3rvW=DL-z)%`c1RN7rT%*VT8p>I5XA>-z;cql7pSI6UBYU*~v9I6v96|3*a9TTf`sY^%#ZcNOtP>=LrB+8kxXzW~_y$8Y0TeT$%B7(|ikYqj+I;tw63-BTSrJ?<L&TqrNrqpNmj25{WHb4wQ#>HQLLdbn)qT-~#s{wfDk+Ax_FEOFd5rl;N2kl}J?m-<cNziD6b8Gj`iAc+?XvoCO=9(uOrw)JZ6Risl|obip11gYY?Odf6bMa1Gb21(MQ*?=o;Zs&#{d4`y#*yMndg`De{IB5yDw=Ns5~T_33TYGiUg_#@Ia1<E<o6;N2iC0L4uA>*UR9k6cYH&Mv_o`6r@yT!uo?&EjolCVjk%7L`MLd1j=YS-U%QV*_yQBx5neM7E*u(?SjTy-bBFVPHumNt%m;3ykvwg<4xr8h7)BjK50!RV1kG=La;9^&@_6j}26UzYnJXqX7wfc1ExwnfCI`4aL+8q-oQP~P?f0M^dbSUM3G(XUU#shXvkJY%7-mLTt2%Y9WmjQV*MT;rZ@762o){Lv!AJ}PwrzrX*&ba~{qX_7bcrNK8jX%<aAUx6_nx3)4z|4?;?Z#k(ZY+kA*5(XXA9XU14l;v3J0>{qiK3tow*d)_CU}wm83(2Or7?3cU6Zmtv&>Fo-dgGVzuu6+}7#oXzLpC)0;maztUOx89=P#_iS^|0%SbfwMOoY)+-l|_!8kgBoe&#Cvhlv}76`?S?3A7S7a-0l9<x>Kzx~fCjjIcQ45%xi<3)2@Ar6?5dS=0jcr@+&YPABX*-{gy3(9$ZrygGyt<Fm(T?6qGw;xS$yL?-`P-0P6aD|20920sk(!ETEc=j=o9-fjV<YH8$h{DFI1SArm}6C+2p7m<+i?2Cg`ZgGdu690Vo?qmF6PczN+UTq)l*;TF`*ga{z3)>Km(ab4k!019;MOQ5s+K8d|Ze9R5^7Z-60m68(mJc#>I4!h)Yz^76C}L==jnuUxtiM~71~w<?$R%N1B1|6?k+3di|ABBX<hcg7GFf(iV57B)V8T<}$m+X3d_$1vDgpaRHxxzqZcMly_MtSO2^QprFQ6b-l`<^xLA3$0G0SDfwHQzhrxNnsB2lu1j(Zx>&<dQnS%|LE#&bPMV21uv{2Tw<)*%7nAS`K3dz&}dd%%|mnhndP;5FSc$0)F91R^`cN7$G$r>7p3yS5~wS3q?K7to;s+^3WaQ|Z9Xl!CY&u&$gyBZ|^>Q1iWD5@7`bVPJY4Tw|u=lM!KZ0nH5!ZWbwk_I&@EEpK%SKGYWC=g`{QqpJw^D+MdYbr(5CPcaou>>6={?}Y|fBC9q9Q_jq%qZQs_OCyQ29AN6RgGy4sKEa$nb8_?W7n+gmdDc0gRI=RCJlWgotBLA7m=|*=_}<h}lP_YHvAAtaWpC~2KTm_vI}4~hM)f5Vr8=2Fi&Zg$q!uwO9c9%}Eg%&#iYG%EAL9r1%a#~1wOv}1xUu3IW5d+7wm>G2Rk7;kDM!u8unvI-udR$rQ??Kuq^RN`TK4=1-wmLLR4&!h*cyBovFOSPW84a!*`GppZML3W)>!q&*N02HErlt#_)%`$ew8V6uBt2Met_oGr&>F30EuT?ZUMUq!Q?ugXxTZS>@Bp94}6&AYL(yAM39r8sPO|ZvgYOo{WZt~as>>pgT9%FR`rOpAerLaPOM2RkN+5sSlNwhVanA09G8F2d*~DF#eJD8X~=k2u<H^Xob4ZzLAGCZYs4gURhJrKS{su-wbaT+dPBj-dy!JZYA@DVOXJ&>@6;XzSXg8Y=}bk%qgZ(gZao|;wvDXcNKq2<s07!B(8)k1f!*4%Kje@$v7jN(nV!V0d1bM^r^vS`$<js|6TDv&7WrI>HmY^tt@;!(rA^Wb=-&6DViL-txECVYLbq`;e%i*2pxXn9foOzcpRqt=zTQF?tMs`GAxtrlqE*(ioniP4Bt_uUjUOd$MTHHn6@O`j9y0hSG7o?7upVr=Fyiqf8JPFx#{bj~l+rZZaie&Z0tliLOgqM~0e!YYND2<yB!C0gVaWyg8qK_kYFsXn)YiNX{)rrNkT*qjOdo${hBu3Vd#c_faYgF|9Z554T+F2Npci03tfLkX9s758nuWkqdqOt9=Gc1r#J{hJKND%3ia&2%wEiw<%mqk$*Fmf&{!e{kGN2yP?LR!}G~nC7rcgR3rJko-Qz?k}UHKr5_k5`%wlsppDB4TXDVC~q7|MnKZqX8Zlx1)O6!T1A3@Y%{(`-`*vrk@H!uNK4`}u@$6`&L3cG5<K6bfwBI=FpADQI!3XvsPmdv!2VB|CwUS;b+(sK`wDi`z3PH+&0p987lX9moFt&#|@Ln5z0F#~6xO#$bhQZ^>TZa1gTpvA$+#;b}vn2LiaGTRM)A6llJ#ebPQ8IWy=WXeH%A1$L_-9#{sTU7RI>0F{lG_@gs@oQcQ_6+&tkiH{?RtP1(Pz;gWR!6iR&U9~Bc+{l24zXF(gA%5Z9dpiTuTC``liCr0*Rc`{Lw&~c8!lZNl#oOk_rFpQ1Nf0bWQG069*9fGC@@=tc5CI!~RoPQYNA5I~##0Owq%iWNJF!b1$VdYti7pK%BulW>*EG89NxAU!<5)MT3*DR+&`?I8(-jL~u6aN+LOjtn#!iR5#$@^PAC-pGta{9xa71sGeoGoBOI*S+f|@ITEKQ``iCVWo(6aCBi|Btf;_~E4G0h>mk!=M}EHTO?O{2SR^k)%__8NoUL~7Vg>xD68<Veii@NF0UM@2v;I5}1)P62U$vrb|{Uz%dnm-=)w`*tTTx#vJyl(q9QBX`GG<XB!pKsmnHF=M-$)!}*9&ZAukPYVEykNCwvns_Xs3f&)Oo|4`X7HIx*UWz<n#dNEbdaPs4G<>)Yb3DwsGDJOzu~qP4hwi+yhn8PHz{*WN;XsCmiD=ciZICBs=}sy79OGnVVm;$Tm?Jnf5<KfiFYZhxz7o!KkF+3((ChL(g3-h?Og9Rg#QRTyU<hPIZ`eX_1g@&62KXKYvv@rbMsJ5!0XNCb!)suWPwxi>)xRhl74Nwk0VM9U0p#+zuwjwhEYbiQ?~d<$e#7oL3OTtwZRgRCym<Yw&1D&$VI!Hj67w<jI`ZdxGk1AeP){NI5v_ON;CZ8pCpbJyXC~xZh93dVqacNZ11uik*9kYfvMulI1uZ%ydsSHVZS_ybRV=L$q6qZBQc*MtWDtgHCR4Sw=OEN>neqq#Zhw`A_I>0R{aZ5}CyI_|*V{K|AFx^kws~ktLy1r?S)6S{Y!&}*clzvsiLW}?-p;n5M%SqWIz8CWghDLah+~<A2m^uo?R<u?YX|JgT-uL&c0o0PJ~qr%^MX(;Rz<y+=WB^^undtDv|}Hg8R8C>rI=LPbBy;wAa7W(G<YcL3fFWU0)WZ(tHlB3V@KW+xP%q1#W~D_cL8<m4<;bo@7)3h_k(8n4X{+=L-woJ%4V9?Pt4r!iRC46?-?}ed1rtzR?u1_e`IdF*22ybt*yWi)Sq{77p0EQr=6{pJDnP<lL$)){S$Cf&flWR&#;gKZSn@{i5jZBQI?}0(WINCt$+Z{T->sLGdGlGNy;*(E~ZEu)ZKT2E%?(|${~2V$t*5rx1nXeA;tvAHzDfjU!9q<)C;~|nF02V651$qWYGQVFE}9B*6cCy03ML6j6z+OJ{cv8RpTE{m|ulS|Jj3@kLso&Xf&NqRq$@0N;8F&d+6mA{6im><>~aepksHdl97JCVPY6M%eTbRZNvn|E&OqL8xBMK<LWzKa0mxnX|92|V6*hyhHyXx^_Zz#kOAbdYt8}YVwP{Ey9c#CGRSid^7wk2z$g{6Q;WuhDY{{SH(1@*UU*_w%)hG7%?I&)XhAp6#3KbRbX2g@>K3;#1xa#V2cx;J{e6f?-DM5$7+;5h)NK3w-yhIUO_`!jZTwG=RtfhC6hxCKa0X;?7`b9R!c;YlwHZ3W?UJlmwGEh3K|e`vwi;b$dUkE~U-b%$1%Btm>_`lKpI^&U;H}?xpfT8X$5$ilaBe_~Viv!Q8oR(ZB(6h0(S6eZH-U*FwTV(1L7;l>SG3v5@9KEk1|6S$)ENA`k7BOD;NOjA(=l_VCW0tk9ti~R_5P)#^8oUG7Y%?{pSzEByP|?JwQe$rV7St~sgz1%3(a+!&QUA1#L4I<<$!G$&R^C9ql9=AI&efx$=3K5g}xEeoCR;g%R>k&REfwvFvuKk2-kV61I0HU>NZiH^LC2w;L=wboNw6m_0q5$Hz6$YOv-WayRP80RYF#un4T6>g59{kZzr*WK@pMeka8=;QQNk|uyAVg^bIo#Fie;NKvC<7$-;qGSji9Tfbu_L%nFaCd8@6ujkiI3IUt@totJn4HMEaB#+TUw`v@V^CHi9LIIJE0JSx>*H{F7=AM1kTK^Y=kbm2G~HF9i-X8Ww`Oq#-fXc$@0!K?y&c#PYQ8v!5JN&`5b;0hRY!6Fv}=8@VlW4DpkRP_QjP+G^*3a;*ue3~M%FY-wZHSVZs1NQS@Q3Cgg((yA+(6dEV)uFI>t7*q>|Dn}6go5gvfh6uPY|RY1Kg>wp#h~OkW{kqN9Cc+mYLhW8nL!2!um<4iUifs^zYVlJDJK7goZydaW;n?_%5N1+IMhNGkx(@~`K!9*1lmXBnHFlAi%KgUv;&HE0vk;|N3}>BWDOpMl8h#|=qnw-OcwRX{H*smdA}5?hhH&E2vb3XM0x!v$WEj@ckE-uVfe6EO>Bh>ZL@?&4p0C$wL4z=K?>^Gu*9z+E086tGYR#Q^=g7lrLyUP!CUA<`5*yt3dm%G?Szb|X3qhZT=^_D)f^CN2{ceLe|SLI`EZc*!L1VbOH{6<M(|o5A@qR=VyZh$#{dujNCPG6TLs`;!AaZAaa(RAod;*BZp*MF$-2t81Ffexhtb$(g)X2hk-{89GkgnH1?LnB5i{-x34~7hUWkhu45(CMu;PEi3g@_-g#iYXs?!|z5x_}UzmTmGYsWNzq$W!vlR)2{8RBmT7(=*pmJ<*PJ8mEQ9!?IoKXD$OaA^mMvpM(Xz%Xae-Y}#2Hscq^8o*XBpQh16muz7>NwIr!CC2XUvPGC(M^H**#pK;b*jB3Nutf;QRo!?sOb20T0}mn5FrUAe-Rc~gq&3D^IG>X_G=8(ViF8DL^h;QI0vIl?k74<Tdap}8zjA5=_esLc4@o~ZQhugn!$+0``C>!B2lu`)TY&&+RPh+Y8?tzLeGnkolz5aFjaVA>10_%bPwr7E1}29AIW;tF<pXU6FLU5|Wc#Rp;BIf+#53EPgDa$GPv|VAM76dcfb};)B~oYqJmT`nBdZK`l)XR-h8(9~3i_K;_QTqZq5Nqv#EHtSj>3?l<*^QQzW|-0@vB0B^L_{V1-8$5=AZ<kiFH7lawvKb;yzPqWVA)c)GKuFk`bik7M$Q@WWk|h#c7lb=)M)PWjJM*fEW5>VW<?XsHI^R(J#s+Wp%knv^~I|vVr**P2xEhvq6JAlJ1kgMKd;b6XJ^Mu98vfYRL4=PP8ZDzuBYZ=I(I$!%kH)PRU=`EfSff^hY6p4=#H~kr1#s8Nu%L0mjrr79A&%K~HySYIC(welH9#d;;sirT$TVB&9ow>6;JM^|gb8KN~;aexXKO;LuY=&VK;yhll`8S0lx|XkzAP32R5QdXdP<VcS<MKHgQM>HPlmquNBxhY%az!Mkx%c6bu1k4T;J4%)3s0zPx7e%fp1?{|~HY_%}xjw9>i2<|utkR+`?Y$}RRv9RI|EzlNBa6vo3NlqlW=D&9nAEst(#?v6)I&yHBi82k@s~Z)deKHyCx-@MvZX=PA4jBe0#tx<d@c!Dd@s7r`f`EWn0)o*ceAJUqse_osbU3oMrmrNx=P*iUx?5n#$=sIgKC8jUdx=y3yUywXM++xJ`Hm<2CQw{|w7Q_z?oK~ez3=<if1>3=%A@DRoh|v|mqd&J{#s!UG!NV>+RQTgliji!vc*0CO_;#|bVF&3JKg#6UQgXK8luebhbHRNfX1C113U=8G-?*+MSHEaS`Ew+(n~BwLE?|RvBSc%sLJ$EMOmVeX`Dc>i$13In3)_>vp--|XC(u=P?u9i+8&i>>&12_SoKUmiX-hL{M`JCmAAP>Y%EmMqyRzMwQiQb9(iLx-m=YsX}FvW$l7rg+R3BxP&QBBsiq%t+2whf<9Uxvs@3=-vb+}yjMyuw8j?O+wGVhARwUSw2>EKsm!leidfjxnsbMJn78D|nvcdN!j?<?htG;;iyM=Mqh;Q#*+7~wz>l6jU>*FWpBV(SmLB{I^!kL*WXLAMNM5_^-jKMBui&!44BGDgs^WRz5@%j*rLP)o1CJZJ+r0Us(%T2CAH-W4QZnYOvqMzSlmU?{nGp8%*15FmD5bm;+<YkMc1#7`Vjz%nU%}cp)t&W+1|0Jh`&j_!G@5JR>PvJX-1^Y&B2+hW7>q<27L;rd<7ZQEATlk}UyJ<)wqIC&`PaqjxM0j7&rNxrf$yw5i@m$U8vQM;UQ{36zm)%Lb!gv_wr0;pp1-K)C#ozp5pNe}sf*9hCY`k-F?%=m@!T5xI_>mTMY{F>^Lv9=Ci<3Qdcx5(<Y;;Nk4UUzqiP}_Z_DG6sN)$-Boh6ybq4L)AK&rQBMYfbIN?eo;8CN%wKjm#Ehh`Gohd~*2U<^<{1yYYQSSJk`)5z^mTcWI+t;-Ch6Ec8as6BUr0G1P>?wZGrIMzb7)<@C_b2}2GZ*ca6m1<|ty83}mW7wxmWBhEzA~c+Qek^MbTk3#H^j?S-P|FP_s;JeQz7<}e@Cpfmzd<J-Zy@0nWUsG-7y?t;RuvbD6{ITx5CzY1OBDTL(xS1BC?il5>0^G{&Gh7~NH{y#l$E2#PzGYOr7cSAaD}XWh%kM-1&=W&5rY>U_aBBr+MqvCA?W>CLDLG9vjtMvf^vY&l@g;zrPPQ5Vl~v$whuV5IB~|O5|DShfLkwsIXo;=$cJ->1rYvmNE6DgTsbL6F(4kV8ob(A`$7mle1I$*i6O;e<1sNC06l0*=_2hFa%|K-BSHkVQ&CI;NyIj<5Uoo-{Zc0J28T;d{h&B%a?!(Z=E*R|MIU6Q)35$ONb$?V)E7d{te0;OT|X3#Tg)oOtZEB6bb{TgWHSpAHC{oITef98r~Hh<B9R|Zx4m$`tVwR4Bp7&(9$4<PQa~}(;({TUG+j!L4;x1=>nO%QdTl@5T&z5g44G0De4{+0hexFqzWvnB7NkRZ#|fKVk2`dR2$!9;SA!TS^bQ8TUcLxb(9P@D#3MaljU)L-tdoB~$Sp)VGa12B_+fJj#*2f<<=qE!#R3MX_RR;dn+Iu-){jENF#*CqLCGiycRxD6bKRT&M9lxbLzQ{MK~2M|K9djqr@a@DEVq$MVI3LLAS1d2ULsxRc?3dDMI4aKe6~QSCGW^LkxFXvO-t4Qr|G67*(%8-$Ex<0LL;I^WiU@RB)P(TZ+R;X^f?Nn-|QBnhRIgEFXKcW>$@*1ruG)+e)8EVd%36`@q|n&VvrtpEikwO;-)UUSxY+kmW|c#Tk$PdPWSK(M83=fO6tDg2(XMocX+?uJ~b=-_}J5vBTwQ7Ah)W%0XeFx-<%)7?popvOA4@b#33H0(Fk92F^*oEhoGuBN)3kXurm!hpOctp{Ghrx5xz-B17Hcg!sP<u@ViZEg^V>6j5=7v{zi%PR}4^(pU$;9@PV!e%qZZW%gg98o9&)f(e1qGi&iOcAYO5`FlZA^wx!GUiP?njePh0v$>2R7q%?~o7y<@1-A#fA@XbOIujEumsPZK#0pm`_f;b{^0DgMJ33LKUt^jh0{p!0*sDL5S+sv$rUE(nou0nP5qLtgg(1YW0CPYrY$XR*{og}vO5H@OTBZd4&0A0(a8KBK3A6XDSC#~a2H05$w;Hw&>J?#6+5@bDS=Z3*DBfVMKK1(vkK5(70=cr$;Y(x=U$1kP>zeR%AT2QY}MwMY4nY(U)-B(Bq(or7+5c$>(h@;sR4rUXHKPX3nR>PI)<$o5c&Rlxs#`u1oLhR~+0on>(LJ6t80!z9IG%6@RIMe~iPT8(9?uQgPv%qfav7?+aHaR4;6!rawpwWg$*uVmZ5fWRRAK`i0rJ?Bl$<0$~kgJiA@uQKZjEByImI&2jpG44-4%~7lB$ML`g%Ek|CsOeChzoP)fGFA1D7$Tq{a}q&Bu<>3+j3y#tghVU1Ri%zGhkqm><f*lX`wO;jEDvj-H??%+3G@cp-q)BT0x!@_p-4+K#w#%_at&kM9@I@YW`v(9Llv*a>eBt91_r(u!qU==GkXix`xmw{sOM#gY^daSz!EqT#8x3=`>O%`?d$?_<7-&3hi{=_Ggcfg95_q<K_b$LNCL1X7Ve#m2NFqL5le4OqGBQ4hH6?f6|HzdS|P|riLrIS8ASypdI6yo6x;`IxE9%&`7Ui)#p(mEGeS()D#t)hpR~4-#21<LDl6#eHx2P3Gj@M|0T_R1>_6^gru&`5CmS^WhCQ=>5m9x&8fXV=g$Mbs5@FCpiLH(%KqqNjOcaka>o)M`GD$aYU~*Ay{^_?=q;hckR2A-Zp7|UbEyb{;G44+ZbE=!?V5;knEH7Hl2)<ACbI}S3C3=n^N)&p{P(F%%qeiUU@nN`++vS1Wzc#=3n`u(<?{i?O&bjn%n&+qPMY+^vFM@o;w$*q6q$oMbH~>qDzZ$JeLZ^g-ESV8ej05!jiUf^;i$;>Bg9QVU_Swrey*I0wH)a`H}&^mz1VU{jPDbPj(7dYO*z<h<nlA_%cpO|UyOOUPCicJKr|^lN0FGqE=i8?AY&6i(1*(!D6|HHgn<0U$H09XVPr-LZ~VzZoav4N{=JXvpo2U5Nmj;{hvX5F3&eCr6juZ2E~_2aOR0JCJOicnMCH`CWs6C`v@u{HitEi<D&60)%3|ZGH*;i3gAlJDWe+S54p%)Pq}z<(CH~{;Abc(;9Ub^lu?s#nXlpv)8PQ>_4@@CB_ef_jUAPI+N&(9;qqy3eq2?gy*K}9Wh*((JpTdEGi`4Qze(;F^PWO;x+d;*Ir9fKeg5njghR1}oa<i|>1JasNL*YT%y3C8yZnd%<erUsz=|3e$?#K@Vk<^BhfE)mfa^(Kigj|HcT)lTaQm;KUtf#&tMq0n^wJ2B%N1{?vN_vz6H(7`bjR~pRM>$G^-1Bv0k^R6U8@Grn94E&T#DaTLcA(ezP?jCZGQmB1j;a*W1j&t?`lAf^Uj{Cm+i^4|3n-&R>%=Dgswk6OSdRTg_JZra7D0Rg<%SZ}1S*^BaBCCb<=O0gc_Nd3^IIXD--NK`ed1S{l%bSi*EZJKdW9|C_!{ZQCqFcU%rg1vs6@`)uDfDNNzP^M8oI%HUw7K@!VpjmfrG@EH-J~Q2B4O0M^PEMYo${TPcvKUK#N``%%dZ!Is)(~m=!VXewmGHl_bXBMrm$Q+D?jkJ4mYFrCpJa3O|VQi7!KwGQ}WWT8EZQJq11>+AL|xM<yM0w9E1R2!#;T`vu64H)`GVH!h$9vhu9kw~nHQOoRs6-gYGe_$s%kbTH59e|011e>O8i$n1nRxi1j`=s2e~Qo(iZyNIp#If}9$6M*W%$=9Ucu0Yhh*N4jt`Pn9syim(vquQn8nxm{-&974`&v2WG+KRJw<6}Dhszsd8c2hIq1SpnU`NYG?$_B}tj+*k3e;~<t9E=9u-}@JlP&WY5hF{SZ5*f!>beyUOz1-m%NJ-0;VJeBT^R33EL+6hG?-j=Cll=bfUpbp0ZvZd~x4x|>m<L@XY8v$$!owW!3=4AH7Q=!$OZGw&RT$Com%I>-SRiK|O5%CoBft<%D~1$7Z))lz?|YtxfKR6=*XMu+eN1(gM0=mBjR_Pg@b2!?apBH<DcnK8mI$eyPTHoT;O!8Uhs%MFEa{W*0wl)s7hQZcjN-gS-cdMhlT?#ALa65ZeIIZm>xJi!nn-?~%Xe4hGWZeU!VE5Ibz-9J|1F*aL|NG<d)GF!8w?t>pai${ff_m05_S}~r{2V<R!2{YD!_lr(6WW|#~~r9(28qSLMXV>O!(1yVi*1era?SM^15P^N3q-!2<N{lo@MLD0=5n*XX5mlCr6k@!Ums^u71R=q-od3?^n5aQoj&Qu!-+<lJit`iFj}(FtBNew+LfgWk|D!9ZD$fFyLjxxO;wT5s|k;rupnMTiR3W@6HfdPm!;yHGX{-OMESfIqHRc%D5t5x!h{v6VBp)NPvi<6$StK#2X*NiN%~pw}WS1BfQnO2e;hAWolv%C>PKpxkh1kc1>&&!3r+?=A!TjoV#AlCywZ!Rt4s~BCf!2zyEL*-D0O_;XG(%IntvK+%L`*)mi@xpx=kBxSXDsCk85qJ1LAaR7(V7CenL`$P*J3k$^rmIc9|Z@jC*;J2&%;!}7lw5EeqfegZVpKG|L`WBLWUkt?Hk+fwRbK=*=?fd57fHN)oxa^skr&B6;r0MfsrGC)Rn%0T)%l|i6ba_t$pk=n4Fkn}@0#A@4}F_p-Dp$$k>xoeTZQ<2?dX@s0Nfk^8dWVdkeZz(d?Nen2rzX~3W5Nji_7`2<BQ{%*JVZd%49y4aAo~5HMa^r0fAP_YqM>4EY$^{&wBffRh3Q!C~=jtZ7@&2l)ed5{gmyR~ESS!Mo722lxX@&n7obRgxp$|7aO^$$ZFt3UGympI8P6@W&>Q{L)P{|%U(b@$BSTH{c21`Lr7@POn?G)GMFO~4Odho|!p%1B*o(o&uSZFp}XY}tE{MS@<#BD-SoXPJGW4w|}mFn7OJE=+t#Nb%e>N`+gbn0We+&acU!$m8-fKUrUlQblTCu+=tq(m2Hp$vHT{w8c)rn18tR3-a@X4+)s2||+0r&xNUHk?8I#Bx1z;D;+ZHMsbbX&};UV2s=pW^&)Q3u=yU8Oer=nbw(=%X?s;x65Cg4v@u0iPkXT6y8J$y!UlZkmkT!AgqR)LMm#g^>B6bRW0k!MsZl__?D(M{~E2VWZKFE65^8?B<hVUnwW_cmsM3P#)6Wi$ct66&!B&Tk1UQ?=~c*Q{?Zy&0$c>EZ2Vr^^G7gdpGDTwuT9TYtP8z1Io(w;^>@8)0%D{dks*!MTC5f=yDv6HJ3mtJxatl!_z!8!RR9pI>J3r~@LSkMG_|Rx!<N0j^&?nKu&B`ckoF&F5}<9>Z7aTYST<!UPV9x)xgipm5Op!E51{>iLyY;?kTm<Nu{({+;(W*eHG6oV?8et+`1UHKh;cx|FkZ_U7`+nu@>#tnD#bM~X5SU~0mA<CCDPw0%-9?%6*i+K_t@xHa2-18!I*=26Y4@rZ92uN)fBm8yQ)05$kE}A326BLPaErr83zRlSgHCiDQd7!CKp;|3M9A|soucd@+;ymS6sdgZA093Q^|&er1N4=-q-xV;8>B15H5o<Gg?ySN*(yxpSWR83QNi)NiK^8CQ_1vxj%uR`AE+>30m28eStLwUn9|vZciT<)SC|u3Mkw>(D;P8jiDu1xrfJne;gJJJwJS-xEJ4bgE1hzuE2rpfDNn)6V#~4Pf4cjVu1sY&CtZP5kKc!*>wrVFR!9rF@SMaw%}uh@Rsyo`>!nu2S)D1Q)fVTMR}8Y(Eg}B$apu{`ky|}pZ<&^biSg;GLVczmO^i6XGNTe`=JQrnKf)&MACR)7&)0DFOqh=5}S-@)5MERKERh4_u1HbB}@*9dy+#U841b4Ep_l~itc8&F!cS}CH-OiF5Nv!rqyZtk}WI_+?n_10XcVE9Gv?J_+n835dporc4&4;Um>FPyWewD3Bt<YVAlB>{j3hr_at?yi|mp&#G#;&(~v`e7jsT5&4q_gc2BseL*PCEC9bvtPk0k}bVOxgz6Emtyvf~oVB};7@*u+ar6_%Y_8x~&sHi~NV??l%lAbn@exdRU>pkMqV$%Pu4;Y3X?9@qI6sshKr<3G&m>e)EiA47M$XT7%_4}*#bxPsyjW|>qN^JmK^>*9ubBj~}wLO%?o?~lgJ{#JwM7LL&s_$x&vZ-dj=|<@VA3gfYLd}#!fD_r8B_<GSLUA^<b&(WPm+3usa4*poTwKb158eKoXjWB6QEc1$kJ77tcs|pBWAu?^m)O03>njDu0bVgTHCiPr2%5kk1weTV+~w0UT<?BE&dq$L$n^&<g+-=4Ma-tZ5wor+K}1OmNP3Z7)kL(~`{L%}3}2yTk6hd%_I{ook`Lp5Ho7FuwNe;l%s5*7R(nDocXynm>o@uLz2L+K84!SgY@v?>mcgK*3p6-@PkE#FS2Ngg=6;!oSmBC>sL~j~RQ-Q9qiVtrgFU~e3&(*zYrY~nT`I4%1pSJg`Z{zVloC+3cx6;|i_XlyfGY6AQQOy?sdTm3CWcNgAO|3gB#X`G=)6+4i)BP|WQ>A944mvOj7f6Hl3%WgZ^jIUBqQUu@23>0J+~pdAx+Ny`!B`(Ji_9u4YKEtv}7}5dPo+e8@bG}omm`JkOTTgfUi5_W8LV-5r!j#we|@Ga1Q6z7fVSH#3;f6D5`IF;AaxxJ-kc*_^CxHpPD)6rcM<24`9?lBxwa{GJ(FtSU;M8=E-+QV{Z8yP|lz(fXC4c!JUn=r~v8sg4e$33K?uEz@JwYzJ;(wFLUU#O@#FRXyP_!?Z<_5qY^9DZaSJ^^js84Z;l2`rAmuwnt@aWCKB^K^w!5qjc_D;{tu-2$S31rdur3p)5UQg8_{PXl`gtJxvzp+X%plqUg;&nj4;tR(zuv8Cn72NDKuMQh5Kb;P4RMV(VhAIF09zloqnok9TnX<tyloT;?9K$@hN^c!0AaBv}?w-ccdVHo9x4tHLgf0>wYklp#PPYEkZ5>#qNtYeN5AuNbYvQNu!G-%~hh8a<&IB4?Svd!qXmX@gUQpmA{PvMQB3T%Mb*zO!T~R0;bpdJ<{TRQxBFTEg%9H?w{T}4D9<7S_znl&0f1%HXP6_s1Lyohnab^Fud}qoDVl@-&DQ|evi!Be-cpUBHwT)Ye_NlmzML$ZqRhlV`&(GKaa|#?!P6zoG~8n)%f{Z-?g16Mh9V3@liGqW8YyJ^V4-cX!Ssz$e@$`PVnb4Od8_80Niy*?_dnNepd>8lN9AWhWj?>z3fzt?!FM61o{P%sCgh#ID#uqjcGjxG32fZ#Y<c<68`y=^1WH4uYZJMxsL8CNIpqF;>&-c;=6`Z`#&Bn0J;?Vfjl(;jOm*bQ(_UIS1mvXBsw&4Z`W3Qo^ys1A6(@A*s;BgRwaoK@wGpuLfU1t+;h$?h|jp(c6nv>^s|0K_vjlnz<4uR$3wT*gu}cqZx6<Inv#6uR}!CzTZZHTLsTWG!TI5FQ(M18y^}8cz$pd~!aGGE&dRp2D*#?0BTduL2FuzI{CUobxdDyYM1qK6vU)tz84kG#-r2W~-8?hk5+YO=^aNY9oT17ur}#zME5(&<_6ONRh`-f3qr*0%<z~Yk1+U`NQw<*^E>mgjNU$V!h!mFm2PTy5uW-;?v1}Z<)z2LM{Bk#;L&h2(XRPD+tZtreX4HT4;@Np$DBNoJysIJzK@yvy$upXGT;<Q7^B0=+Azc1Bjk;eU9=fabVR;~Qo2VO=%GPAeqj|+;)@%AQR@xrUQKV6j8GS*9_JV-wl2aSoMtr!tr;@--{97YI4+x8A^!iP9YDkz2clCxWLVEGkVrn$l%OETD>>?Ku6_eRr{<^6R0o~xS+Z%O`{Fjl1H`PpPCmYBG=$7TGhU1)!>y-MWoOaukKP%6e;-9tI-7Mg0cE85_8Ntw+Uu7HBXa6O~>S|;eLLI*v`%u~_v);#f)Ti>q;6ZIZ%pbSGlasiLaM%Y%u1+yEqhK*@g7Fn@2nnHOlVzz+xZ&rB1N>zyHp?AArakTXFrY-8kOFq1Iy`o0n<U{P3t4*^t{>S)XI@B}8`9~b=%aURjeZmWJ#_V5Q^CkwIx_HxEbZ1Cz6dZ^t3i5po+E;6pb&Fc?0z!$_A+ots@f?B&<WM`a7@|-KClH7eIW{m3v!Ae!FVvEcK_j>KN`D2r9au{e@($7m#eiG+rj;b{X8on^+weM+1Eyj@djSS6%isII`7+ay8a`OWe815?y?Y@=xr6wf{IoI^4tr3b0SF7;*m>~jrex6(zSKS1>l2NtTJ;X;5eoGTY;p6GZMLwKqQ5{`q1>eW=%Q?!A*HnYd**6aaZTbN;c|e-lBH}B(ECDsvI!ZR?6Gey5OOUSZe+gfTSIlVL?QXu{~2=^0^*ar_H48k>2nKU~Z5QU&{4hv(-QQxAOW8m5)y==-=Hq#@Z@^YRzyGmn8Zz@Zi=$uGIC2$BU#AMezR@3TWk$^=D$4Jws@BB6R$;=`kdD%I+-Vu8tM2+T*9=4sa#hlW<`gkbujQd^Eh)FE8iw*?GL@d;cV~vPoSHlEgv4?gXjJnvFtQDZ7{SGv9_-ucw`;$(wHh+*L#$1H@Lk%`XWHj*r$vK1;v!r8siv+Du$=6)egkV%xNbWBrf(vqD$Xq&T!k#O}cCz-d!sBVAKe|8<Ozpm10*IPQhLQa#pw0vc=irQjO>kA_#Nk+{ki1>rJDp1q*-7YQooyrMyRw)4P<#~w&T1?5Aa%jg`E*k&R--cAur;cE+)(WXelCQBQHv71;ECJ|OvI8)TMR}AE-_l4zjk`5oKhYTh|sOI<K_?~7>8)uE2mS1(Fq{$~ApXT}#m3I@q-KLg#Tn(C0!v?`+l>m}`9pOJwTq;+DpMhg?n<dQ^Vv2Q|U58)6s}?H_ED}wlc@I+|Q5`)6d1m8FjI=&U)vCUJH!7u^9T9O(%sA8D>Bt9MH%^sHATVd$mRVz=b4sVR#?tz-DiEI|AO1%xkx3($UVVsd;0WAtZ`EP0Zo|w`hkuVpQ5+u{wfje@(SkT-Rjmht%Z_(Lw2jZ%iy<N?+N^Vt8fFa7cGvIcuG!-l*_3vFq2+q5!fe$7fx#?+lCqOWhv46o5d-!K-w>dXK5-K`=cd7fZpX{)8+mrCNG?gfme`zy|BzS^_uC>)QV-K^YFJlwLJiJBO_D}+Mke;?3+&>JySmG}P^^+l&#t{FTIo~<vHd>ip+}fw&Bwi_vWOc&em$JIplbC75A?S{UJ_xQ8~C3%`*xyiTf(2GK>WD(q1W}C7`0Yj13<^w)sW=qP1mnfsqM^fgRZmG_JW;lslEK3eip!j?*=-oE2u{)?-*&yNkU1W9{s~Ss2+sDXQK~Gk3YOqm}2F_;_2|cag!9ckB^6?=y+LO>cJn$d?#d`Q$hE?j&lIOVhV%(KBY9!u0m%{jM@D}4<@P9UB<MTesv)Ts#aJK<0Bz(<RttrtY1c##MIAn9u(IB22$Ck`XRv{VL1lW=ZfekW@pbjuEG;6v5k%@#Z`DnH61iP^VGb8C^QcU?1><gJ@9|qs;mzve|*$I5FbR3&B0_E`w{g3aGNXdkRGk^O!cpB<P{VURc^)i8@k-^%Imr;TZ$u{<wtKI1?6lB5<Gy1>>xQ<LerljMPhb{H&5i8s;x!vRe&T#_yAT)`EldFFPgjtu5>%9ymmD3T&IizcVzd!${k*`n6G)sqq4oS6H45L;R~$r(t<sdQ<ZaE9DV$EQeZ`wt?Veni8Gkna)P2R42*p3u)b?Gs*<J9N%e1Xb{zSEPr<X<iywr)E+(259ls={XE`E?{zS1G*xLiE$t{L?&Q2^n@~mF|&~DQ$VdmkED3|Ens-8ji+pStW{k~Ny)+vX5Pf?~^&hfB&xai<(95&4kv8dIdJCGbEyD_oC>ly~&Ch0UJMwfn{BrZUL$Gg%ArxjzM^hP+C#l&7kxcqw6aZdl+V<2|XhSY#kC6x|u^v|iO7wP_LVln9+cT!O1^r~pZ6G@)p_*Ox%cw){gXU)@~jHB3S`8*)RI|484UEYu>b^E5I&gI#S5|>}C3iIRG)6LQJ!dwG-(M2Dm6NK?(C6w?l9izwSSEhfq9R_(<G6;A#$k-_d_$*Zpt~AWZk5tjzuYpLrfHD6)faL0FE-UM)bUj9)P}vhSY~k?)Tuori#Q^ZE(j>zuhk_(`l<&+MdpKPA!*iC?PlDvDg)E9HHq}w79(a7R1L)9fsZJ%8D3p_rR5_z^f8=uVX`2#}B~D%Q=7o2Y10Eg9tW?n-@{|F@lc=y>0t*)GgdJomiHTLP*uB@sV{v`7zx{+jfBKl6KxOU9{z^$3Xh8Q7?kgz7q0$Ba`kmFjF^InT{XQ0b;Q6Gq7pPP4jeJ&E1cdYqMGuhbji3UOzC#AgRj`xslkip-qbk-`SIR}XPedZGTxV*I>>VxKVG0hFeg+_MY^+J!n(f-Rk|SGCkrnTRg^<Cl5PU=fO%%NH+zx52S9sFC51tD!H9sGMp;kB~9%4(>UxnM$vPf5_`xHS}7U8T8H&#d@VRAF6!#_<AI+NHzWAU>k1N|kR&OqRmBYAd`Uf@NoZ2nz|1RI&7354GjAv@Z&2lg7i$>@QGk=s<w4Q_eh_QIgHJjj0-O@}<K-W7qL>%94(y6k&jOmICK!zU&<7M@K)81KyG;Ty^Oat&mm3>T@uVHsn%&k+6ZcvK4RB?xat-N0J{4Je84{Fa9kE8J&v!3VrLT4`Cag3$aBZDBcOSi3}~#$uUr5mb4kn--4q4gyQMc5@JR&65OD^`OJ+ho=eNla80c{GdlsgOJBGECzL|ZG!9}w(3Gb$I%n%D2niZO94gxIk>9)J}~5cFYjWrpQvh(Cqi9UyB6v0aRk=aY>v4AaOSTC>Adobk~7O=qiq<QS`3#ig!DJbaa#Zu7B$rWI5V16b+yq`Sl6Z&r(FD3v{dKRgRg?%|15hAT$SW=v1tcup#TuFsdp&pvw8MEaOG2R<qspvv8BBoCtul*9f1S|>VlG(^g{IZtcDC$`b>Z*xYl53cU7}r2yy~VHBae$Wx<JnZhp+at~vP{1W+xITi@(u`0kH4heuhJ$vL8eZmQqo!8MVlcXCY4yn$JN)z`-AUa~&Ab>BXp1V0wHw3_*LpXUJ=k|blEM#YU2_jG7{GA*PIH0%#MmjsRO<u=5|CmsiJw+6_9045jS=kuq5`2jR!%>Ij~>I?Z{Kcse`P^p6StoA~m1iAkoWK~kbZkp6oLEjd2g}`T8Ye|-cUpYSx*jV%k>Ei_J7ZDf>(Saxs0M_G4Y>vYbHN2o9p{9i5WLZ$zuduv^hfY9Deq$2q@co4melQapDZFv?MV{Bhbq`d{rfE>`O-#geFAkUz#nN#c9ODawOeazzKmBuux`SMuB*?Fsp!;l=yzxWDz(>^}AfDq`_uw*_7<@O;e33^vhK48s^Uu?ieu{2lW&7>_YU0Bs1lZK`waKOC(s>}jIFQFDU62EYWfOr!&q+xG5O%Luc2Gm3k*lsc5WxTCJ1Srb5~dmlLw>FsRVT`Br?B`Tz7Xu}C25quMYmeg<iV;(ohU&BF+2wX!xQwpm1HG&V>suHrSHw$)4xhDl7{F;Iu^cFQ4S&W-ib8k`y^TzT|44PegdPOKfZg(-El2G02(;YT4(Xv{xoMLw$HJAKxitT+C`NpvYrd_AfV0C39Pb^G3b?RB$0-Gcas(x?1I9<7E9f8v_mzmutcv#_KXs`bzwD;p3*W$x2c_V37)q2JU$P1_uf7^t_bL`ca;}4+}2HS8!52NoZ01vIG&>X-U1$13G0maMSFSnvU<?UyjtMB)SKY8@KBewfeisDIB@mEo$%77@NAJmlMyCzQXPfJkdPB4UH_utBI-+iDpv41jOb*+Yzm1nH~w6N&<Ic=c1fV2!n*mD)PBc?+kafuu^<<PQ=Kgzs)8y4I2==FFnR(&p?rq(L{B`2xkY0}*U8uQfl~phiBE^=0p8yTX6i3Ls&BGRN?QqrloJSq#YsO?F`wy#eJ*3o&M_PZx+{YIm5=De8Dj|x9!Pz7B<7kB6S?U;R>|)I4fNxKAqLzhICkpm)CANJ0t$_689xwhIBkFcAQBsG$mXs(J`Do9vj_v8X2%@FA7gB=e+t!r21oO}pTM(;;(GH|ZrZdn@_Q#jq9F+Z000CB0+#`R0g(X|=%WE-CaTBdnd_?)NDxH;XsBq2B54AmkuHEynIEcsE}^NPNvRK&4b#NTNf#Auq^?t;W@JObR%Cvts3ZYB1<-bo!7hbzxd2HN3d`;3+R6YQm`%Fk^RSAv$$V@w^Qm;DvMTBhWLvNII_zB3WEG=8%EDq=ERa-vkeEY<%BGsI8|82@HM8Sk&I|{mER2p=j<G#0-EP#v(Cy`UKnALPOOdIMs@KPN626!H@7D9)pld7U!N=YrMw8AzFp-am!6^GsIB7P{1(;|<;KT_!7zHAOWhsXvaXMDpqOMQ6W(&KhQ~|1NT+KW|U}%qN2F=+q^|-Cs;;lj7{r>iObgZqT`5c!o43Fv<8>q-4Qbe;RSA!%~>Wxu2P!3EclhM%NV98|M<4WexT617;ew=}e8P6FvWZw;PN87yz3bs>0`{uDR9E>~XQD(P-I%$#&BEz~3{GO;1c|ctlF&Ac&QPOnpo=|73ZwB>~jg5_IIrcCasu0U7G9{d`78^XIL#T)ZiZF>3CMu<48y39>xLewxQ>flg`U;5@h6#$p561QyePXkfMr!|Z`Hcvx7jDYTOohj!>}LMjaWPIAkaEcCg}sm|GzP}T8=KK{v35g)THDjc#|MKt;!<332XmIXfLzwaWkJ?gm7;j9J1JAZC1icFpnhc}AR!lv3rGg0EH0OAk5FG#wbH3YdBpTdmq&QG0Sf5k9)m0)mq=dBS+-l3sCkQExIi>edmb7O&9B(4BWNwvm|J}23}DcnU$PbXid7nUBeF9m)q=jYxI{@__nnj`4`$i6QkzY6LlMc5mv9<vj<FmHvb%wB#?NGVqI1p8PRFMu?pIay%rz&ezJF?D|M-yDn=tv86nrO4Oa_?qd8ml;0IM0R@kNk3siC2<(dH6Fe;Y&C4c$Awe$368Ye)7!W*HxJ&pr6=oO=;A%hn!s(nt{(X)zD8Z!-#GNmgly)5oMZ+UxrkCvrGZ<F->!ILB?7LprL<-}s@wyQop4d;ozELImm;&xApHStzY<-y3uM*Sh1JJ@=rPXY8A&^-fp}<eF!MomkC<7}v>3A+Z=F;;Mv6lM_k+?O6#hwYvBI{oEZ>_;$ck>)(=zag;^^6*FX80#ro=M}j!M*E@+E8+0-LH<uutOThL>!JVZks)M@!$&+x+z54(`>K;XDPf%V7u3dD0BIOpMtzvP-VhqwphMg9tTaz^(p{3_|+f(mqTg+PA%raE_zNX$$mnpOS>1(8ug-Avnz*!Y1Vl7UGw4p%O1W_nt3D~B@$@zcxy4cK$o3!s~&y&e)C6mdt3d~0=4(=ch8kyuGLMx=C@IZOCc(Yi-@o;EtP@Xe>jZq$KkWFi4EEv>5Lqh{{jBexRRd-cYnn|O9lxc_bA=y(7c_B11Jkgv}njh3rB9=Kjen}L~cIeQFHh^Fw4;t9Wfd?)?Ai>-SlW0yTqDiq74HW^PLqan<I?UgXE!C@Hj2~5_Mg2MRZ8@5Nb3(Aam#|P`ojq8ffj0Lisfd;*x+Up&*xp{T5s1*$)au6C;D!M(Hjf1=_UEtPYyQnW<j4KY|KvM<?XsVf&;R`LqkD7@`u9th-1u!r4%@ZIhR82E7~{v+?6}|k<?@UD5w?E$+}geKyT^VmTegqUJ30ve!6&&NH^;KuNy*(Fw<v=C%tg{gcJ6h1zi-+7-oYm!eCJTY_S|AW7-e(#qU7f|GCRi&nK69sq<ap^_^mzJT6#l{QbzXmNJC2pA3j?y{G;^uGB)$7<I#Ow2%Y5i{!vPY?}CH!AGU8VALQk-xeCoajt+W^%dnYOzB7AktWAuM_#hnl?_Rff!SR!p1>7f%>9G_cf`me1O-w{I7c>_n5sE=#RgiWn2g^vLa|A@f$$0$ZV>>z_nn;I6pyB=pxD^|S3~YmuEI?pf0Sg!I6ITvOr-Lpo)WwbQeUx0JNjYm$G8~W!iFl1wpZP3~TGnK-bT#%sua{1AKlX#NNS1Y>9UT~01qKW2t{>~Vh7vF0h3**!mdUJSc=@#gKmfx~0305Z354-rC=dxnVIT_rLYm0SeNFp^Xj^YEtU(hhKM8FHs$(`B<=S<{c_9-H^?^3R^i|b~+fshElfBdnuk_9ocMw4JzoiQ=(xz73lRG@!%!fPrPY>??KX3b5QwbLFBz43r4<bX-ZsX$CKxl&AI~0LxNCvH5LwGXnf%ZI-1zk|uO|cubm2-JX_RYs*ZL64RGJ3(eBaPBF0k0s~Yh6=U5Nmr|L3-KYo<-aGL>xps+DzS0A&hJ>YX1{M?e`+QF2a2aeO<~(`BZq_?7U(NA|Gh$7Rq)`Ss=c#d~Pi#BK(CIUQ_d=-x_1#SQ*b%1Fh5<gx51*w_hoP`Swum!NcJ~Q4Wre`^vVz$i!@C-xy$X&U#*<XG*5?N2eEEF|e}&XwBg+A0c)wX@l^(XC1y9E`y&qjHeX;M4?m6sVbim)9tqcq#0rB2_@knGoh@4z7GlfQ2)*hep&}gw^j2{%ET$nHdnMCl7N*}t1RDtg*RS%50@&w@lhmhap|XFLu1XtUi7CJGFD?a*GYblQ!VIeL=NtHay2AYmGhpcj!BpbOGH*l#oc45EAovROn+}5&=?C6d}wAuoGld%9~wcaxAwQnBSURk%=$nTTqvj_17nb&ms-M?QT6L551mr`k!-5OMkf%U7OcRjFez`BqjbuRf9SK*Ow^ww=>sS{R8)Rms3Qpfa#moh5Q@x&!S`Du{6@{j2M0Ol(iHK?<vkhEE>u_Ff4em-sOjE{Q6DPa?*9ZyYGdLUlKwFcGi&>HGj*h4!{|C*D*>YV)+b_jw)#fGr4pkEDXRz~(!@d<RCi&&;{zUgp#gB^RRI4M21N+I4lm)qPXzk7xlnDL`O)$3L84kAe#}Bi&;?Es$B$*g6K&OFB*ZB`Wsw{}b5O|sZJzQ)BpqKkTUS$(I^8X2gB72CJY@2**-QsG$h`Lsc<*bSE%IO@NPcl@)bc{!d>2}=Ced>i{LIH4<`nIYhn}-etgQdS8B0e9p;rz#8LRQ#C@*wb2+?am-gsvvRMUCE6wxak(ENc@%FM-L0B%&e^3w#@7et{gQ*5r#s`@>tZ!VqRc9N+!^`>Q5Fp2g<dmDbc>?1SrhC#D@!D2JNN}jfdyq94AxAUvnwDk=_B9<OvMZ8)!Z)?T%3D=;0gQ$RflExh3qKY7>1F9`E$B;x6Z)}sYSw?WBzEBub`eLbi=SOlDqR|z41dpecEZtuV1hMwP+RH3nR~)#a)lFA$Qb2FRRujDfARh0R;kb36xHXmvy`%Mb9gHFq1FZXyss+NfxMuX0sslCj#B1_Fb1*7vH^A8oZUCZ;s|$lS31vhSMQUT*O~BUhwMd`jDRhmd3=>^0$RNVbEd^No*pT~$IRE9giV3&BJo2)WWk^i;D@c`i_=j(9JxFaMQ`nu`%^G|@yb?*y>qa)n(dOU9?e-p|X%L_k0Fq3#>!Z^|-^Ruc-4KPkox;d#>w{)IdwSUJM>1ky<B!dR&ME_atqDskS!BGZ%2!8g4lOAIY$v#ZjlKXwgm!iVG->mCfwin=Gdr4G`J6P9<u%2^S_9dvv%)6&w=DtgQwjxX?J!}7^a-wDav+@;Ej8iBc|E7h7C9RiEP0rwW@jk=f;Dr(Fr(uZ8Oo_tP%W%xxi3N@wywFM>Czd8RrQbMLaIm&8^Nbb;#S)OQNzpmW?1_J<Pl8rUrF2s2h-zBF#c8BPGXXaK3Hr$<kCF?pI9q`3Wfl$q?-s-QPsD0GCyu|1+Y+2fo07MF7*?0eH>u<M*@G&BJfXa_VDA@M?FxMT)!iv&n>V=80<>w7!_;3cD>l4sn_jgC&xHZyhqVVmlxbiduB@M5z|NlrFPIdz0*9*FHzGdE0}IKs3}l|PqqsdOH$ETc5r=}K(TfeESTmCU;7aA%Q5(L<oSUxQ#k~jlQM6Dx|M(WV1~@NbeZ7*JZZ;QrH<W7jKp^Kn&M<B%iuAew$lwIULm)Qltm$~PP|o|;IJlVa%#_R#z<y_Du8Pt9C>JJ;%to^K&8{)isL@wNlj})odsf6pzqD}kwckH76FX2KHd#AZ~Rktf^r=UF{i@MU47XpU>KzSqqJ|XLyy~s(i$T!)<KwSKKPonz&9sXwBst%2@?~ew!oVl><yk`S=WwG4xud#aCOtl`2op$Nw64pQy$A|5wHBRLbPH{DS-KymRTV=0tqSX9zj4aL}%9{6icsUGK#U1TDCGguGolUr(DPcwS(Qi|4KwTku?HPK<SHhzI~O#?2^{J-(F~`qKhEfcX0J_rSP+j7-e$XQwu76tRbf*+kOpc_4wKee^NxD=|ZlVHT~48z-4qoi`ZypJ%c?VC`U=I(U=xa0Yr*!U~Hn!QlFlzs2f-D?hpB@-~F)3lsF_IF@{Fl>5=f-Y4+eeyCSH^6*S*LXI7b3;s1^jZQhs0aB3s4g+!0fhjW>_Ot1@KQ%|oMAky>$`~|?Up`&oRymfv+$!sj%stsV>762jt41xwbW2p_=Svw<$G}*gJJ$D}N#Pl`3yriz^xcsPYO97iO(W0Ok<kC9##tNRv$1xO~C$J&KlpVRnZ(9UkRh=M)i+$+8OD?0(lA=$?$m#AAa2qnc=7bKp`QuWNvYMQZX#(~8$gv3WVXnuA5Q$>hjh$YpVJMCW*zWW!ptpr5fdwr|#v^8c`9Osi0bhR=KbnPDuwkpYA*bW#SPT6yk?%8J%>`ZvW>_Q6^jZj1DI^qvjhLpB4Vt@_oMgvv4he(n4tI8A1A^F@GOin`4U{d)bi|T;l~}s^gcjp0p^R;8Tx7fsTWJgVOe#M$V0`o36p!;d!Gz5*-S5Je$&pYQ??YUt_{k@y+Ih>QCO^@j{Z6L~G%Qx#2ziRSk5UZa^sPpV{vnl!$}OHn4Jc*201r(eT#aM;tou?XM_~TpVB~^kplebwRz2#2n9p%RZYTy`rN+idVx{Ex2|#!qSdzf~m-Fkg#p=B<fiyIEh6rr^UyL@w3K$Bt<Q1mBH2<XScqtxTF}z>pxfe6;!Z}n2WE;~S)i+B_HwkGg%H0k%_6w%i=nP&<J@o|GeKG$u8JTfPl%<Og0ORJQn2nJ`MxpqtFpl+xsY9tisvH5~q6`HytO_oE{*pRbLa5=^hYg`T^9D=m;5b%K@Tkt<!|a+#nvt5rDusl_|ExkH{7F2M)h5m6Okog!{VnRGx7s}|EctY@ApkiIpLJvS@L<X9J=oh+^g#HupN3DnJh6EFeGHEZY=KK*#m4b|haU=H37m7%fxDz#$$*=R-Q-EHOR)J$5D~_iFb+6JiZ1pF^+Bhqb8c?hfB9dXT&Q#7KA|#JTLG2JJ9d~!Hab2mUBFR{h)K({_7Z~y>~5oZ8ZW3<BM~|TrgDZ(sZI)~s=%_bR~m&{=*99L9Z<vuc-99p7|i1M6vrN-uAh!3at6XDCl0Y28cP!vno@K!0(MBG<j?oE1j{<|4j7*&oe|_GV#|P;MaY=E)1sf(3hiI<ZNosEzPc~tFBUD39iY@#<%dh=O3|r{DS<wOguOkt|C#ZRyQrDbILT(l{zCkW*;X$9is9}AU+oIlXFN-^4vf=p(t=uRxYJ;4VPXmgg!UJ$7=!50@Wd^8`lKmEG-mc!pv*E6>Y-Sh-8LmAy6R}m6LS)_4B+q+Y{a!4cLU4+_l;+jHQi~J=QAO)Y{V@utBWZi;6$uNPBUMF)H@1Y>_P>mbVLvq783DNpkc>crboMUVD*bfrsKH9D_HCoJZ8XHod!{A2{}R#-Fklxfj);ZF%CL0-xLDB^v|gz2OYq}dK`3$iXC*&YzG~>y#Lp|lgELClzy^Idn4aRL8MK6N=r${O;JNPS%-Ed`IOg%wwpA_%m>^Q+_$l|MqF<QBJBuWRZz7%DWpcvW!J%HBqoU-iwi9)30kG#vX2N2lX#u;;H=UrDPgc8pCOK>SgMya4B(7<#B;)vSj$$ky{gxRZu4at9NshbWszY$s)LUjNQh*=?@y|Wg1!S-cUNJI+HlHUu9&xM)omtm1TX2>3?YI|jh%uCxZ4JeK%D9SJ(F5msWRLYnUsNL$B9{lW|H+0B(?&ifV<d56EpkRHu{(ytcyd=uhF9}imoxBcW7?_@BiT=bKD;_afi%lO7$#Solcs6h6L#g{X#`W{)rlF)fO;F0!;;Lfi`?>W;xV58hw~y-WTvSK0SiQ0Dn@VQ>;TJg)oUuzI-&Nwkybc-}5kH^KEi|{-e{OGc#IZk+XzzRdYJB4eV!8otSG(kVzk^4|SWBLBpJ|V~S+w^K89&<46U?=QmhjHu0Wg@uSv&8g$_GKBcoO=J#v-MP(=<gbg`tPw~@;NBD<ad^0g4aA8Fr(tBbkKZ^bJs7D@17k%zIpo^EFFBlkzC`n{5H$$i)SrSYipeLarTXZ_r+z<-h;6}LmwflH%XI3b1uVd*D;DL7?FjIj7VW0&y6{WGn%7@7-gq}nhK1$j*S37ihDSL1V94&MGp`z_OxkI}`K}b4T*GMK#N2!tpOevv+D%Ee<1yIOMFI63LC5DFx$Gf;ZWphD~ctHMw&*s?C#!NpckagXvvKp(Pcyrxx*VYPGiGtB^3QoNk2ISBNka-Bi`+SVdJXv~S*i9B**a={y%VN`m4y?h2!zN)t8aW3R3G*dcDSF1N?EV564mEVrE@jbQqBBoU?RGn)$VL*^Ty;ns5^M-tQC~uX)S$J@1%aUklAa3#V1x6@<<3Oq5{q2-hGedjM0}>3Wuf)#fVpc!(@=S@*M`#J(kWG%6D9V7t`kwZol}sG6&hL6-xvQdh%B8j-A{+O!-NdR;y}HfmH_wyy#+exsjm?J>MIC>MUC)AFN>xzx>OVz9XW)&%Vy8V>8!g+j3Z8I2kJ4<Uv{+_kFV+pKT}i!?{ADR{ob=Wlo|m|Ag0yv5a`<k?Zj@0CX^AnrzOwvVk@agyI`4y8hwj&<bS|<CDFJtb90zYkih|D<rPMHdWPfPC*^^&A<)Bsa!7pWiz6j#weexc_3S8j$nOmq$ely)aS6e?r%6#k5cxpriLxeZ7sD1W9um*?>pMRL!wX_S@s<X*3CP7|4R)Q*s`o7FEE1K~G=LniOQ)#UVt|U+KOp40zK_<B%?JsqZW%Itn6}`}u_+3cmRTJ}ZO795sy77}4L3XsGGilIkPRE!;yu??RU}E*IUvFVxcz5yHvUNXYf|Z=kIs%D81R-WVjVNBAOxn2E&OyG7j%DL5;<*+FQWW?=APdU9h+5=2h7UU)GQB)albNI*Ec?)0<(_`PZ;jXBujF8Kk<ivb?7*o$7qpi=#Q-s<_3{L%MAS}NWRVq{@E?6rTl7-4oI(+=?@UN_4t(+;9(Btst*cf$NLZ3>^ioV4vAv}yehtJN$!#Orisgn!3Xc+`l8wqY}*4jXkFW;wJK>Bd)pT3l`VSEbp_CE(_TBr_3ySZt9SR_Hu*^6j~W=lu|3dN^lkGRBKca*+a@aL;IRvkEi>{wZyzY9gkJI-xPV9U$hI);*ll2KVQ|}oD<S9*9T~B@9ok}fl4kMg(8J4!l|8eZI4bhM=*4X~r5bW^<uP&iFT%R7f-@q~$~`HH0l%Aa`*JxFmXM6*;_Hb<bWaE}fq7#Hb;9|>_k2zW^Bkzq3pBjFVQi@9t>G*1^Yt4gPvRf(A_{^eu}B_O9W~@ngCUU>VgMSt=nA)@IA2NfS*~&vXdKxXrrL03M19}f5Jklhe)<FEj3W7hiM;FcX#QSIRzhk-3YsL1D)A=<z6P;d>Sd)We4N_tJ2L{b9)AxDIJCt5iWZtznw&i!I*3V)swPdpmscU~3X=CoPlDQxzh;V}4A3AiZx9ovt?g-!u{0iWlz#knfh@2v0WT=uqce37DUl~<=em_e%XBj=@<wjV<WQ`toV35s!2=S@Ra9F~!lOJ}^Xql3JUEPppE98^5l~vkq0;JsCss`&|ECnlhnzH}^v&G*0(O7peB`_RTw{5YwM8rt;i<0h8gDOMgB3PXimnlG7qWdcNr;0G6FM<KKoOBVQ$-Yma4MI%BCc4tu+(`CMeqJy0Gd#$Tj5UIf<DMae@LhPK(ILzl?kqb<!8YdI%#-aLo53KB0K05Z8)m%J7^0T)q>aUQB_~2<z1`{%aw5^SVI=z@e(j!7kr`zqGEVJ*KVrqM^|lK3#r2ln%A7u;Yo8|sr7Gi+vL$&V=UeKrSH97D;NY0#O|iX$OkrK*};!!W-dfqssGe~j&mscV<raZi%I#X(Xl7Cz%SFz<WOc|k)b-=a*8YKCvGdiMW2=U9d-Es7U@^*ul4_l5DKw=Gk-fD&VQWRlhjXB00EOz?ZVDlfEO}I9@t|$ylNOW@uOc<sF=CcEd5YqoNtZAT5oA(ioQI;y}JFhQS@A!h4xuTQL@ytwm_onSjks|v5vqRhpUO4i+%$HaAhC`Qr$=M{jj<ndo_^K;^{m(N_S0h=VeN(febM4l9jE`k{^?HxEya|L^=v1N}unDRa5xLeiu!x>715SPQOUJEDY(>{uEk8H0V`12K0K{r2e7-w=)Za{)0hIYAP$G$eW&qec%T0;)y}#*v9@zRqBE3%{lwZy9}OBp|J|opiP3}l=S-Dmy`n7)TtKjho9qJQD8ql#m-MJ>sYZ4(fJ;KGjj4gR+j{*aBNuZa6qv+>o(R=#_J0v5f7pt2-*k+h55X_t+wyVhG#pcD!kXS$+Y^)Nma;0Vd}FgjGgK+LKf5*ET);e5N|OuyWw0;Jf!GxCUdCV^N9O@j-})CR7-R=eP(?AiZpZY6t%t<^FBuNZa669e|{ldr_#&PP;W^Q)u=X$fEz48yOCigv12w3cGR{W8XftUOsRp)G<dDE-d8RhkEX-1Yw8yY23lG%u0#vx2pY7a5wNG)E0NtZTuZInmrLEDb&xWv5mQOt9d<H#BoM^=%Q)tcVvH$uCfM})pJdm9X`LM?;yICQd@fgP;|Fa>vHnr_ELGqGQuiU_uyOlY+nSj$+)%d^VT+?2s!M}=?pE!WszBAh)Y_015KN0?aO6!AudV&mcV;dN@EAq8@^fD#O0u4jV88Nj;C9w#n8eu#$n~d7@io}LdkMWlbr4Lr5XF=EYj;5iJn)wGy_B<WMmn!BY^BSNnsOQiG(TF3_&W9`Zc5M;W_NY*Z41Cci35wa2WF(=4TRZE)ysprhU~(fjw0)-(w)I@o2|u>v03DiP5C@(JmnLp1Nb?=%KgH;88uWvZDA<WwKeYp$_m7k2c~`>>>#&bf@+z-=qTq*>w-Z<5#;!#40@cnTYxt{<s`J|B*KVepV8dikIbyfFt8Pg-KKYDG^_M^xFg=b>9C&<aVO+zckoFC`4>pC!xxmzSVgg()pNlgmdzJC5#hEA!cLb3S_gvIoqKs6&%D$LyBF?PNNc479?UOG^XdS}s*L5uzvJM@jzJl*g22hh6FNDO|6#Be0Y{nno+tCvR2AFo+Jk%IK<jRjk;gYmi?qa@`b9)=&0bsL9K=Q?zL-ap47Rxdfgq_V65sv`C<Sv>gr1&xkEMKPC>`$0Rw^yYR3`GqITXPzu@{i#SIU6tu5h{0SgpA8fIV6uKPhG7m`d6(fQo9-=Fxdg#a3A?^AKbvN_m|2VEd3>T~0;oNK(aeIiQFC4P%ELo-_hz<gTr^$nhgL?uH4YkO57NH9e>NV%p6MWkU7}(|f}t&QJx<Fa)z<5woqSEqSezhRh;mAVNUPXVnw_xFaM=tNnEo3@t`%FW<m}P9IE`4g1Kp!}!fj&mbGs`zwSQxafZQl5Mai+JM*Y#Gvb4D<#QsTPWg0T1_~~EWBTBs%C=d+%bosmyZR~sG424m%@tf65YI4q;SO%7(aEfaS4{@g)~(yYaqkb8d4~K@N~^)E~8#l$XtSBgVV4lFcHUSPmKriiEN90K&_6C^i)H{j&1)V9~JDG0x47HQCWPNAo>ys26JlpB*=>5v(R?4H>!I0dF8Vg?zsu43WwmPdQQG{@$zR~pT8!n-$<a~cI%Xj9M6eau@P!|z+YF<<AoD>pOSgUuCpMr#<tu3i{4w0_<L=TLEekS5%6m|y!#EmhLewNGEMFyVin8Ad4|(8_qHnq-G!33eW!XaBrsXWNJ$-%?z1s4(oEzW#-{E&*o`m%*8c>em=@YctHdfqOfmtIcP_hS@+#YK5yIqCe4t$A;pr+nxH*JHJnKx;v(A7<wXW9A)97@-qtCSn!xqRy4dxvajveKOB+0vxGMtF$Kl+mu6;Jw1D(qjH(qCi0C)_&7;tX)=mAb3mbACa~P0B=idLL2miGL7=Qbi>fpr_Vvx44~Vc^Qy0hr$KOjTBA%5SLAqjqu`1<h?cY@*spJ$+wx*M{ZZ)qzDHaVluoKOjI8JoP+?{;%*Z2M8$En(pCaEaGj~qQ9rH)^9?=N0(zEXAof}SqQ<w3FL)^@8}Af455(%*a+d08#1=H+*@d6OXthIXj<tm9v&king46|!jidAV*|I-KA~51rKcJb{ihII>V_cr$SBTE(O_hh>K>Mn4UP{)y6-uQ72`O;nbH?(dD3<ViIoUa4T27*cS5N&tE&^=el5$Gokx*$#NyFP1v=_~E;WG^_h`o&N^p)y$+rbBvrR~O>)m@U@M<^cW2}uvs{5^vRK4+e#u+ta?Jgv;?@!obQFz_wKqRmgO^Qovi)<J%lOxGh%DKDl!hKcc_)?p`E;D%D{FVK@s8R(1J6Z~;YnyIj^!QgdU(iY@x>=GBC>citak|Z&iO(8$o5s!nL4rd-BUJ;kkPsJWYH{Nl`c*>!jg{_aoZrt!=xc|hT5~OALGu6?l)b{v;hrOZL@z8FpVa2+nK-th<)nzxVEn|>eUY{6yk^u}p=Erwl90DTJPdMpdGZKf-yCCayk~<<d&W$<hZF@EpY_4La)<ooLCh>}Lg4t{<+W+TwbUg%uBoL|n+SF?KDqJ<AJr@k$1p7EQ2#mAs2FGA&tYM0-z01{Q>dhub5*3H7J_+C!qG5)no?yS>Gf`%b!u_1hfv%69k|r9go~FTZayrjy_-n32V<HvMr|9mu8v!*|hAUYCyHWAcu-M=yNAJs9!4;|gDvb?wfdwz%lk4GDl5SWB4v-YS62zBr-|6{L#UN1-1a|!98C6-K``dFOv|Zm+dz7i%#8dr3#$3YCP=Letoc_zk*&Dj2(?FqGmyiGFyQMg;YAq<!T4yK;OH@^*OuMRT&i99Eo@t~^YTs>x*CN`_ZqU)oWbS;(gR<Ssx`q=!bK0VtdmAAUhvmpwh75qBKe`l`8$GPkpc63kIJ$u8e}pqEvXNvz$4nu*9y{={$v%;a);A7=2H9rrV_q~_0?e3Z<`QdnF$FR;__~MW#~;J}jBcBIxb_4~e1HzviW~gD>D$eXi<W2r%Sd{z=tMs7hR!1&Eb4uJEN&8oJ?=jV2H#6)jX50))vcren=Isyox~x@X1~1BD-#D5UkZD{Wl{`aisx;rDf@p!$PcEu>~;$wrB=QTgC6Z-8Wd2{1nb-gRRTr-S<b5v1`F=3#FNiHEJ6chFaz#e0Jjd0h~vc_=R3x>cn&NylNmWXXulVd4GKiZ=z?DC;gySY8%sPaj%a1wf_}M6Or&1z;!ZSA!T8R?HXx=PV}DRAaYGleU)9diq4+yXt}Adw350ym5;0g{?*q2zUX<wQPGvQ%P9@U|<c&^`WiRTON$=HS0K?8dYow{#(>pziMiHu%aI(FNgewh9NjiI>)v6bJJe~GZE&}}uY)AZN<It^r!dQZw;3E_nttAsWdrPa-gypJ;Mj&5jJ_cW;xO06voD6!&E-~~s1V{xf_V!q{VE;(zKpL*fqs5}zyWMxbALOvJ6~Gn@F%nZlFIx2ht?Z!T7!&*C|J=w;sOwoJ0@s!U#CdY=mS;U;ZT#5<3FjUd!u<jmrf)n#B+AmjN+?)}u7BgJl!Gig@^7epn%m33+S*CrL>xQne@sEI;UgTYbi%nd1-Y__^Tpu(sjl36?2TSBc{T&<D-+~CZ2g;X{hdw=j1U$Xrb5|{4y>sk;_<t{;Q`<BZBxkrwg2$}gmQoz6~fF@1&L*JFk9fIn?l`s{!}9z`J$3xmvC{|{xq}hwijVC<Gi~@UCmm~OMy*UBabK(0Q9WZOk~^;hX<6u8Ur<A$aG*8_THSwxr(j3BU1?TPEqW5Ij(Huk5DMql_Dk-?^Lq=Dd+P6hxe%L6xSi7Djj)*vvnO?H4=4v4L%@Um?)2d8>It_$P*j&@|h5)dtt3D{e~)Z1w3CV+O*>2%+?THq}~g*eg-ya%f5j$5`iom^F>KCgUaAWQs!MwkzbdzI!G6uld#i2m()MLo-2<<Fva&R{^Rm773p}BGom_A4B#gghdZ?d9hCPg3@QLGapBFKiZu<4N8HRX<(DvZMNnXhzm8neaxlmU(dSeB1VXilw=`=g-5;3^7%DS!=hu^wik;eCc_vMFfUSg5>Alinb`=zx84Upe5ps;t`4o*PaV6T#i*a{6UIB^gOJF_#iSDlolfi-u{KSh79J(Gbd<_M=7{~vOg%}9aAG4&cJKoJCCqb`%OSrfPMk7sFJ(D8^huBUN&f*g7962MRzZ(FdSpw%@bg|ywrF%Ep-&?Fhd2!60b&L`*E4hOam)tRr&-Sgl4x!H=+}6`}jR5C!#l#Gr7nR#|^Ko+Zp;YQCl5tjqr+MQf@}}roA-B-sp!k&_=5!HN@?*oawyOq5uOwh?-<fp|z<rq$A13YWa(}0w(#*u(tP*vK^YdUFcFUEXyUoc^*rnL_0XNZAfrPIkP^J;!0r5xkT`tey8R?z!0l`_O$F6Sa=Tni~iFdxPT~X8&ZJih=5r>!b@MUjlusJ7m7S#7Q<NXdxIT7(?pV&$nex{;{8W)Xj!DwbYrsWZlCT}9W3%$|ks-J-U^F}X?0p~+51!vVfv8vJ3NEN^-6-;WtpR%z)=pbKjT@@U!srt|HE;%z)deP^~6VZFD@#x8qLx2lLMY^VdW|y6gd^1=1B_7wb36lajn#=Z??EBL`K?ryyt%GLHS5!&N%*O7)|2!S?ehT%lCIcEbd-4uH(sc9<-408)DX*r+L+Zf^fa~pL<ANKfyNSR{G@BO~nqg-aj}~mF`V2K^P?_)<=OChD3HlhWJIRMyhat3UA*Yb2v6cwLNS#RydyFV1uJWH8ZuKB%9z&8m&2*0{e~25XLfL+SWhV5V6L$%pjWTr6P9mJ&B5)5iP=GAblqPILc^NJ}q}l22r5~qbb35T&J+A4;S-cC^*i@jdFR(XahC>u8tFFF3{4KvG-Mld^RR811JtuEqxZgO-GMSj>?}PRq=K_(7(9A+ukQHY&0T2w%l4++7>Yj}&hu;}IteUhF{27S>U%0l!3{M7%w`|RAIzvtx6w)gi&6?PC5L+qk-wqm!5-w?bI=!Qyl|YTe5X{L)2P9I3on~jOHx(K3|4^kfglmaYlAJ5~h7iTejb;o%)`QZVBZRT^OFiwJH@l$iq6ml~N2fDmxQkJ?iUKRwCB0?|1Lht|^J`xIZdL;WD=lq+l+ZL-IeuQQ<U5$A5q@Z3a_}M`!{?T*CkXZ!ofK1Y48ukEk>!XM__B7ir2uS7H8^RuToR~4D@+jP3j^W+Rmnr1EcR=!&4^Eo@7Tn*D2kHoeygB{_LaC*sjMbO$MWy{6f=`BanQ3hz%z?uY6$9d?>7B6v|$NG=bJ_S7{fVN>@HlRTz!IYjq^dY>q6`bp?yHc?HeU%+6X(i5ZuiY`xrpx*vj5C13^!8l;@O1r4<U_?^hlt#}nKQzZYt%H_n~b)cFJ(Wd5z`t<AWo&hpGWgS9-cl}-JGjH?RcYkw%@-KpMau{q3UIZ-Ccc)cQejcTtz9!VVM?OA%29bzj7M;S%kD~ylT{uPIA3$2TXg-tDl-xDSZS715NW}uzTo0SKoQ)()C?D7**!Hk-H=@DJ3nxou^@;CdU3rJORCAtyS0l?S$Ay~s#H|LS66=5*JrDB8o5)!6I#KM!2<r+3s4>OC6gNzSibCW781HAESY)~h3Xf@@o&KCGL4a!_WI<rw6C-1ucWy1$RsywZa-KDQC=OyHItK%+$J#ORS>7rGS^(jcfk#XUQ;jsO%-ofGNCifPIuim_jn&pcukQ*go7%u&%Ip%t5M~l7f77}GoG7~odh^szj5;^=U{T*m`ynl7O=nCldN2yZiMiOHp`k1}n&<OctoIr#Zk*ayi4EO~E(GV-RwZdA2N|cu_1YIaCJ?ADLzEcX!KYS9RHwcFElhTHHDKIOBr0Gy6)dYvG+pO%dZoQd_>2^~oOSlD=TWU{fs)E=Go<%{t)8ua4-w!Tyof0KsvGI2#v1!iE_eNrWA9V=RVyg_f9`e+^nnG?;g^I!(5_IUx&Vr~r4aCXMc=J@J$3d>;o#ool(-qm>VZZ^t?AAc}YKW9RH3U>Sh4cQEU@~Uo!*ui8B@Td)VYp;`P(1*!I4YfeQ&>Rv!$=>wldg1~BW*2kIjA};z0WiJgE4;V<V1Kt#~65fQye}b^t=|djrsYm!X96K`i7U`CzWmnd9cz?6u2|P3?D|UuKA4$qCg5P^8^P>1UNKFS?}=^D^On8<Wjgr1f{L@voQu#wE{P>;GR;Y!<g2&(Tt=Zqg)IfdM8-Rj|bZY`9?qFAj+3O^lluYzOPigsXoGd)WpLt;g3wZ2k@rZin5#n^mftykkFNeHltL|?gn&+b;ycqElv9-&$)$SjYV)kGQyj(So@hirG6e%9LS>At*432Roe)$W}9X|s4*q`3{kN1&H}Kg-&O7)&Z3Jb*{n&@NiWamQ5A7^#SOpe$%q{8gDqsrBLCpdslE1rpsLWZ<F5IzdBOXmmowZ6LUz35UCavHLQK<M3cBtoi3v;L+zg(Mv!EupLAiciMQ2ozDl*jSQcxgDGYTst1qy*4Rj4V*x29e#xi*JsQKtV(6F7Z<K-5Vb=v{4{fh{?s3{uBB$EAT%r*w(CaaDrwNu=Mjq9*nU0v($#3cE!2kQ`U2z#*8>!V=o4PnRlz=dAyNXmC|yzI7Y;@2zlyKyfLZ#K7lIM@#b#dFxElrV(35w=+^AqfmWxC~vq#$~mN{1U~H`%AM-qTng<9I$qJW!vwMXQzDs(yq9u)Jte2;I{@crR#gp!XU?!yqO#L!X2y~ee*rbSgOY`uN{|ad1mAvSU9AQ*p&YDw+7neVQ`>V7{|~m@$W~trbC`Bu5!md!`TAjWmS0e(T}1gp@O#I7aPv5l1p|&k;!S8r_t9oC<zgjIi-o!@XaTTwa!u27LaPP{>)d)Si{R9<pgJT&Fu&}yZ2N8wmh+PihzyEvw>YLSB2~VE7l8}Ccp<^vMm!b4onJgm!mVMv2hA+v19-uMx9#AEyzj8J>=KC?v5Gg`Bcm${I@|=2Cn>}U`0pQq3Ci0wI^hD-=GeLHoxTu4Jf;HCdTVZLW+w)B?F|3{N`kf`HUgAiFlyBX`*VV5RF(>1Sso&62+I}fa6UsE2{?h$?o+zaF#F^y1IC`Cg)di`n$<qj7E_tOAp3O|kk$VN>d(w&<XBErWPN%QuXbKIdR@wQ^gwNB33W9<l=2?7l<Num6;(0y!kmobWM{Hv;D=K|c2|IkBe-9PpR01dxVuqG^(Z3NL5^4(z<m}q5eLFTrL`l88d&cv3K?v<tGE!AR97}c?)8t{_FJf9@qXuwa(@H&Ee{PoOD8pB$Vy&E7%HezfG0~)gv_I@v`V@<o57Ark%`XXQ>VV+z%yyKm3%|Sdn?@eHYsvckucC%OkX6DM&&mnrE#V0<+2NlpA#M-Fgq~#Ixe7n?24Ylkl<?Du`+eL8oM2%06b18&;w9f>x)dvpK&cYP(;yzZ#y*2UW_R+{?Gvo>2nq!$W}DA()VXrLF~)=dKqS-*Cc>d#qM<(S0Gok`Q-;%mFuxd+iEAZbmO+la-cS3Obc8R$yvFea!UcOAi#ReT3Qk^Q(Mibw7o9lAfZ}Pa^5lXxe#D=?12%)Y=X!BQnJn!=&ri_q)-&ayWeeeuUURoCGcFz_qbdN*V?>FA=C;k-70bb0Oq8Exty5Bw*O7<x$d9CH|(6P^$wo<<|_hdBf`=fYa|M-^@Q+%g<~1VAaPFLiRw=Gq)u;m3PH-+b1wuhG>oaBtMnqv8x{Qvxq#7<OrCZBAb<&v&w1ws6rEj^!;b*EeVm>h14?Gmzt9Jy(Eb+ilh_AS>49iH3DL>4781m2D51X?4eb<`=D=63Y;(RQ5ji|sx_W)8%sv&D#^<PbjX^oQ-okbmjCjvnHxS!F6mNMS6*Um&7_l((keA7Ssa(E*aciv31mZjz*0~qK0s+rS`lGkGs80EHM|Zkth0@m8de}e&h=8P`8`tI}fWHj1aDI1-tAY^=xR7_=17)xtQ}$D1g@%<Uu7E|7-MiHzl8@a(ug@L2GMS^46exf0AnPVe;U(T}`xh-6V>D!K?uzTDn)fyz-m0aoSnXVryTycT#Ov+j6z69xA*rO|xPb>)?A!v?%wsowP60~~Pqtg5ZhewQnlxWD{Jz$9x`U|~?h}ZN$5()1&V|iq6hK_^rSM;yMe(_Jq)q?$FjdlyPPIgnNt??^KbGW|NxelzZY}wsgI$)PBXxm?Bb>#mSgjK$uQLgVPL!lhmhO#^&QBdlmbWB&Tzo;1aOz~@VFW}K2Y!BZyxib#IT8$OayRBzJUIu5>+7$V3hrWnIAxq=-f6XEMkD&Bz~&Qt@l!=n*!O@!4y|k8QRfr0pQ(8w@Y7?^1HU(w*ybh-G79HC?rf?a-W)xYwUsP@=;Ek0`p7WeD33UEi~T&zI7B&0;?c$1#DO}&PLIwul-czl9IbcOlVaRz9o)3U6Mm;NFQFJSsshX{ceXPC%Lfm#*Nv3fzK7tJ>?1v2hI$m0KI#$_W0c+UUp_>zsaZqaK|fdKbS-_{VGdYp%GP;NXOh);;-)SZ3b{0l?NMk}&D_2TnFAv@eGH{UMd}5cyXxzEw#>WgWNT&f@#!;CT2GK2VT!jOx<bc-+JcuroSV>>+9v65koa*``~i!N6Kg<+T`9T=NM@y+Hp&~T{RUST8>s#)dnSm!c{7Uha&O|N0FxNuZ3juS_oumpP@D7-VOJC>qY3Ccgp5ebuVzLj?!*ExLWR2hP%Q(Pty!l1x=@+WpO|q~5Oe5GKN$;E#AA27j@EVofKsM3ner)fagQ1I$sUc(=LTg@mekt=BiiX+4Y}k8l>J|44sqj@l{>JRRtks91@O*`*~@fKOT-oNgg7W;Q10v=$}xFym#BIWIuKIph~vf~=51uqp6gd`q!p1U5FUz4a+-9gdBLtroC-g>9Jk_kEch)R*`&8k8YWJE@A*wh;pT6+yh8@jmGWg343PY6qybXQ8RZUkNTCB+-483@VYM-(?p&{9;?xt#X8n>oEZcz78jCgBWn>SUa&rsa&%Xwqn5TTA^9z<g7b^B4|DqE&#d|&MA-^_qk9&>H{V+qCiAvN^Xp~t@4FX+P-qkS)yVPznNN^<3Y&d-nlZ8W<CH43|%Gbb3#7H)7!GV#H=kooL?F}^gf27zOV?-7+u$UAqPAI3v_VI1W4-q|vi=59YQeF2|FO8_2d_c@-F;I<@_g<em{hA^>kVY2MLjBl`_v_6%gY>8`8E?vC9uzmSl{iYr!~sNXcYP285j=sNH_QHG{8Ovx@j&PR=dH*OxD8houBzfJ!;4^@HA!8$)(2SH3hFby_8W6jvGcByfF@yGm^E7ZUrT9078EK=?3hG;Y31ACGAob7_XUGV$};d9TRSJIX2au*^F;opBtj~87(@4-bIcjNbh4AkNAvJ5H)EVUbiV&&hxo~`CJaUpI4M&5H8a+MkH)o<D}X!~Wh;hFGd*F0o-aj(n5y%q+GAO;fTmrR_kij&<W~R)AUg>u$W%SyC8Xl2vfC1{Z3XYB8b@lORGg)*u1o;}^P)1&pn{P&&JqtsuP18HTG6>kbZkL1>{PA6g)$ZK!^<te*`6fm$)_*_#l-Mp;BwhouOw8pgduZFxL2Yl)CgL09LUh`Rbf*cHDbV2#%oo5CNnm*N)Nq*RDEem`S$|X^0QWzq+++y6MV~CS?yalN>wX)R6W!f*d)<4<QRlmz2G%8M)@5U($k`$v4n_o<sSguPdx344R7OnV&FlFr^Ax}g<$dy3Plj<YTxsrdffy7q%y9aV2$-VFKkr{LZ>%(R|78bOXh?i7^mhSGR$BJ((ID8VY#xQ%s?`$v0SQ;lFYaNV|LPWv>mlv5Jy<<QeoG*t4@E<x}h_E!G_}9jBtPvbND8=2IM-Y4BgVXs~;NFUZ!Ae5G}ZsYWa!*?MsFma;G8Plyw<j@}Ag`14P0uN01)BhETwOYr3-y9?sJm8~xLzhw93zOTtYTIjXQ7DzR@2%^JaR@c2@Lu}IhH=)|->k7yrlYJgd7H?bXRyt+yaTabtY*pK3r=j4DF5i5YC{!P#-Ppex<f5jME7Am2wuG)x!PH(cxg9O(h=MJ$fCq<YG`Sd@rp|*Or$aOIs=GGR<8%gV|UtIihC<)t}#@N%lqxdZ!QR(kjrx2no6jKG&PM+gOLNy)s*=oCmwq}giH9ByzJAn>raD#LkojNrD<hA#jvptqLaJ^fgD#5^N3v=`sRHay5G@Bh5o~O^!my{6uJH9xD8rS?j?OJW*yF5RNIFYplv})k(UeEJG`@f?&iN%`CgbRs|%A))g@nPv!H^gDCDVHeFZx16BV7T4FilqLn0|*MS)3V-Rqb(9<c%<Owg5-%tnaAp&Jks}TLwsAD0Q2z7rB&dcojnmAXDI%~+MkN10XWtTD~7lCI~(%0x+)iRH;ila^9mH;;f$g4JKl4psKgCs#S3_f8loAdwj;np!WxGuXvOgfRR=nME9Vrcw%+$3So`Nzpr*spwOi>zD0|7cMA&}uD-pgB@Tnb3!5}bdM0ZmNjI3A+)DKe6podn~3}iUXYVZeUY0J*YPI|e#e4p|Nc`qo1lyy64L3NB?FRo|j{*s?*%rRCT3;0jj;?5k+8ER5N?^TH4L_t?UufdHkJsr4-C+>D$y;+Ik0)iQ=R^4f|{-F&2bD#3X@PNs4senU!&VAY?EO2m;a8KpO0n64|q2@ZN?5q45h;NMiC<jTY+<lCj1B+O}$pIsR5gu1Bk!yX82~iZ_GMhm8$Hw~-ZNy~aDH6)OQeNC8VGIM~2ODWSQXUj9-Q4o=#KT5U?f<p%Zve`MCIacqaOzJ`995{%<}}LS?_hm{%ms`wZC-QZonaU5TM!%Y>JrLP%I)2!O8B9}f6ZHU5FzwxVyaJxjuf?~q@&gdd;A?W2V3aJDb?fK8hGHf@3S_D)*>`SD8mBsG4djuo9P9N5lba<Zighn&_rmT!u+cr)`P*BOR6mK-q>COMZy@E<*+DW>ngNxuBuV?qd#5>9-yYnO8CjR_&AXQ5t1y_x~CVclbE9OMOhz81q1p}hqkCS5w9(%B|5$)Zc;&Z<W*QgxBYG6NJX~>Vhli|O^d&v(q5H<@_yY#O;Hry(!HoF&r2gATCx{?5k^7)Ol>iSG{s--=*_z}4`iD&-PVwzHGjFBX#j~<E#^0xy?Eipglc1rtbh17iy$5KNyTiC&GGa^6%LHy_1<s(J|jF1=<|MEGuMj#^q*Wt+fs6;C$_p}1#vf)|6?cei{eaujn)Zx>;U?mtNr3-&5V@Ee_cOQ4ux;s40-fle+b{2+`2KgzU^wne2%kY4Ks1gnAB8fcVMELk@?)Ld^nfv`hL+BI^Ovz{BjLLKCx2%AK{bJOjl#4`gJ>*^8W4LN4)aJusn-Hc61MnGJHlaADwJ5x57^eU?NWu3Kq^@xQ+G~q<&Q`h4W3lVj7m_?<zeGC3<VefuQ>ACtZ}T_y$~|x#64CH<GE~5*~Nreb|fioBWXz16+Xvum4|z9P?`}WN;)M^HNmmh|!u$&P*&Ogg$$}*iP$kgAagZNn2DzgylC8A_#W^`8zlydBu@40h<TMa!9rGbE>#R54{;OlR?S@xuTBI_|$Si!`Xh8Rkh;wj2Sg&+)?>F$F!br&j6_-F+sLoKQ3fHG#aq-wDexQLDKN(k~P?~dtZ{dPd$TJ<QE|>ZgCcf`D3QpAHjJ?DPD#MabBVpyCCYPV^)KJZqX`-fgaaE7;$b~Bg(`5InyBZwx$!WXPO(*-q;(}K2Px<EH48|WLu_L;tH>-j1h2;n!CG?&+KJMCc&D6^qdBQx+OD;-4WbxkmV}_dHL4`iONv3Tnn|mzHE4_iNCW-ZMR>t%XC)49&g?t97ia!%MVtT-z>8UI2nZ44Zd$@^HJI3!aI*0HiAm__p7vsB}>9rArLS1RhqYcO#gsprWYx8{L_(vtUZTATu3zjClCn9_hpQ3+PytiY_q4w4Qhxmo&$f+tT(`Er9xmm-zZ8ENM73Zdrdok;Xv=*x_uP%jejyA2^nNf7hjA^4}8+7KELcFsIy0K*ycJ4()@eK1ER+Y3bMeGZi?Nmdq)vr$qT7;@Qo6OJD%lTY7Q=Cx(fa%|L}@|8On7=o^GD>3HH*^duk|lU-%Vu53%+<s+IaVhPU>UoOGT=Co}f@fPslB-bGkPe={genfocnT+sA>Op3q)x!Th5VHV>oQ3|LskfC*3;%TpqRf@@x>Yx5G+!7b;f#WJ!?gp&lf;Rj3gwv(EX4*@R$0DW&iZ7{iOn6*W2vBT2OCL03TH+vejR2FClHoavptgL4F}V!>hNc3?^;4X8Znr3ds>^_t0dKd9D*E?JC@cS58Mm)KjL~7}q0^KrS)r%kVr}@S?Y~#BFLH-jN0Bb`+&OIbXAk3kb`zaz)%Ku1M#TI8@Ey(oeq8_5?~j{c@lfa*VvPl>V`n=WUjTy^TDfAt9;fNx(R37+{PEo3idUj37CMJb!U$B6i-Sv#3$$Y3-e|%ddOL7-hYH8p<ta%62l`jmR8@uJdFkN2-zX$@*QhT%Bg$<87)V%2G*%If{fls(tvq$fs}y;Yp;vf?p2WKD7J7=<`CEt`8L)`i70#awy)L_gXstTn$?W2MeuH5%Pd3%}BeHC98KkI1<GYkMDl9+ntC)N}z8|9Y9wZN1N*s3VRLw*LT>i!3*2@jdF8@dhzvBX-%N)(uLj?W2N#plf&j{)sTXPndQ^MX_sFP-!<0%P!5d}VukcrgVv;gyPxmlozL|ChqJuhy<e3J{}mv3ya*h0*Ec<N9J&>5Vc5B;0MHQ4iiV+cZ?sXy6j*iIk{S(U|?^_onq>@^`fC}9sKwo%)yVo4HLidj~020m^K{|~y>Y4=FtoTi)oE`*~s7!Nc=qhnlftOhyC+D5hmULuMtWdu(>;C-dk9>jl6(RWt^>kAy`_(7;zD7oDB8_+=s&V@ahKQMe}Zedw^K`Asy8mbJxFGT1%LWWNl97ky+Ayj80KBU)Kpn;--r)S9lDrUwNLWStTp|X$hT&Szd1^i!0OiT|YzHQ@bkGhMKyJ1yVx7=_G>#AH(%s`ewFLRqhlfRYvzL*g$m4+r;t`U%+aaV{#l?zqOC#q|VbK{1IEBGfBA*paD?TDEj*gepwg;tSY)|%J;D%lH9fb~AK)buWA5>e_cFmH@!S4!>>GLzQu+Z^*3J#wT(5R3#B0iJp_jZ>s70-ln>$?@o{elZw*@F~ZFd3x?O3{Btjg-5)up@mm7;#9e5B-|7sWp5Xj7ega#e4{c<hQ=XUM&}{g(=@ilEEbuZ#Q;jYNEI4zD@h>-5D#z!8X4?0z`=W0L_{LP+PDAzhExGe0Y?E_u-#pE;=lD7iNo}XCj^5S9K2wE#|KB)lhsmLF1>_dbSN`8!kXoqjs!}BSC7-p=+cCtc`<5vjb~5+smBmjOBCUe%iTZ|HjKua=>i#Zo@(n5!MC^z0w6%MAI6o>{>HikCp5;Y7d#`1_F-Wpl94pDPk<G1_>6Ss)V6`eu$l0INd*uf6cNEz!GnlBh>XV<Sy3qlsvanMK4B*KVRw@@WYGqh5C(~E9L5j|8n9Ze?!803Mz_dRpDDyHd@N0PG?I!BG7tnn0Aqfi1$QzvgVz`Rhcc-}q;4i5d{nQ&5@UW=5)Sq96JZJf00fGQ-~kVIV*rz#QGAE+DyhuU%+MDuj^SZj7kQ);QHTeQpg~;=4fg&BWx^4L|1AxD@n%l5pD99=?meW|dKi=WB`lm*sXWnMwm_ZJh-JZ?I?@B#5X%RNiVIC!!U6(v@D+mHRVEBUYsJ}2mgpmbBs{M_afgu`2u$k<oW|h-6E{JfQ29i+1uIm9F}@JtfWfRzgz~%DLf-Vd#h<AM<zez)whySOI5I(6M52o94V)uBz7yyWDRiDN&VV!)X<-<hE+p_Fbv!@c@uU?8ZCb+SnA5`=A#wto)?&=%=*-lxHK7pF9rVUbAP;<maUG#&X`Y?xg`|!c$0EWJx?!@3AdZ1XLWO<;=avCZfiv<io&?eK`YpbsoCoP#O(Gt0j#|5zjcZMuke=3`Cx}Cin7TtYG@|nHKmsa--G0#{KK^Jd9i^cz<^~*qA9<bZRb^2zB-UQ!hCmV1vv3!(Wu=T&Ywsm{F$VK+P)Lko6Bl3-L=6ii4xJz3DU#~TR!YUhJmk{)wJ}YT(j!Yx4L{;Qf?H6-zQ7Iy4=d=1STzsM#ON>L=|AIpK8L)-L}b9#M`D+OPk1tsxWURqT;aWy8r0sFxWgw%7jmPXQ~C{jKq-eIGuYL~=!Kzb<Iwx8BwdWbI8k2sL`0H;lt7dS-C8_pJJUa`I`YJn`4lhHR*8x;8wu_x2}p5UdYrIo`Y#1JXDs6s5qm2Nv*t-ddW?w@pe{<$-KR0roncSx_`e`a6ta-YL}e1HtP!yyFzlY?%$@|4MR4|r2+G6-N4xM<s+hI?Tx9$_^~QBP#PHe<iRcBvm;@zW2Zp&+$~=LpLs*?rE?qoAbIK}WVPL-qjs@w=yq}B0G#Y`VRww*L&>o_@BQ8hcuh_mNBw{RX!4Tmr&t1a8_3Q5yB|$JxWgH8BMP%C1Lu8E~Iw-Ok_F)YbS?7t75&YMhf#C^el~DGeZ;K19VDa1!3j+blD7Hiz!yRKyG$w{2Vk{|X!6_sU!asZ-P2e!fIID$-#ZE}N$^DEl(@4^1edQ1sVKEB>whX}3c&-rs+>G1zBsA%SnaC{Ph)k?T${CrEBh`3<9mF|#&m%_WA&I!3?U86gDG}mKqkN_@K-`HwGN4`&;)u%~5pO}`u_$mfz!=zsB9bCzvc#Tn@-zwqy<yB)8^MD9c0zO_uS4N+gO0swwSMMSX>8ZR(FtaX-4MwV=t^70KO(H$6A4y#`6SNlbWEvWY9aymenf9D6ytiFgmAAV1mW7y7mGer&3^`=d_MMw83Q2{F8a%`23&>@Y(cy+52+<0+_7c$TxMetO&y|-F%9A9irG7rnxO|7gy)Tc&O{o@aVO@m`riJIeIc=3Zi+JhyE)R&Jbiy_a3LsC;4&f{MlQNE{GG+C8S9Q6RIdfwKwq{6iD0M%&Fn192@2E12>?(KC<a5*Op!zYF!bc$M;0I%NatZGG#Uj=aX17qFa{(H7y}Rh00@9i$^)4@Ch4QzW}pg@Y#UdAiAeSVgdgY3J>EzSbp-1i!ia58i1D9xUF7Sj2N*{PnmWcL5aAJC8>@1tg<yTlBs#A^Z{9E5d9<J{2B9OwR8ky~Wj9jjF{aE5ud-WTAaISe=&OQDIJg&loKYXpDFivGgFYV3DW+r*`o@Ruj|(A%dbP3?E|=p44{J$9Kcb55=)T5jx`psR$H3L&zQA8;MSLg^U^Ag~$86^6^5TSCt^H&f09#mdE1nn#Z%3s-O5*4neX6Q~BiEV<5;CFVm-bG7>_e;7UIS|}QSE0t8JbaE8d!)rqpLs&%Cr7w$ltr^0RGaglI^q7I5Ahe$!?fQ;hkG7G;<bnruNgDn${%)6G@K1AN;eb_Rv>Q`FV7zJBhmJev;Rza{@ss#Asgc&2TuZ^M3F&$xUN64W@JnymvyELNJ>E^2PwM($kCiiM8{Cn;6vJu_^J-^&Ph;vY_)u6lvg_P=r5%GJ=A{U>ya%t^eT#qVHn9mH-R}oBDUJ+bZ&vwM-Gx-j$(YPyN=R3K3kB`%<MDpKCh*8o{)Q>|AKJyvjVS8fspg{Mw<w!i8(H;IPGfvj7W0nbyZDAOE2Pwd3eS_)0q3dnJ+3p}KX?WF;|5$;7!JJ^LO94I|z2Ata&pOou28B4H2aL$GHl^bCXHF~7S@+?vM|FyDYM5Qi2QuwEsPrq-waYJZZS$LwYJ<mWbHZ3kIBfn3{>jz}KWYAY3x7yGDtK#mE*Pz^!&$=IzR@F;w}*qYlwJp9m!S8yx_K?V!3Z!H@!9Er5kg~ow>c-V|WRj*}2=;lKU;Fz(vpl6u`at(UcGQV1R!NEd*s}0@>o3#}X_6^rxnnbA+$^bf69Me`HK<0Kl6t2ua-W!+U4gH!JQwPdf;L&Jvs8e#qN~jBU+ui3OIuc_yd=grfw6<@P7%B#y&sH-@3zb4qq>9kq^I$^GyftAesc29p%2uOQz_1T@5sxESjEaaQX4;|$IPguG+zmgkLHy^2F{K_t*M*ai^~+SlDO^&0f0_vW%PR$Y+9j{<cUD@9UZF^NSy((dT(XonaTlE&^;mX_9tP)P!EW_>*MYb-a)-p2a}{U5x}*fyvHqFBm5CHW-2t!OHqB(Mm7DrsQxQ^r!Jz*?U5%IbZ8?BdL`nur$l7b@@6F2!`sA2zi<wYin+(b%))Fj1jnajTK<r(3f^b6}Nv)CwT2P}3$sK;f{289$rXa;=sU>v_%MuzdYr-q+fFKNGrz05AMBmz2zS6SvrUcvo##`l;d^s(&3CpliZytW>E92_rxCqkEoq)6r{5d#6Aw`EstQu*~?PT=xf`(<mDKOiM3IAv9LLXYs;gDz;m7sKCH$wG=jt2<bb17?IdOZ>CwQKM<tS9%+IVg}Yc4>3xO0c?aVr(xA|Kzdl7Y(%X4qN#<0L`}!6_i|^f23?Y_3_Y=`K5!%O#G8l6prWld9v~FH|wCzlPYbce$=~sad5;m4i8T1G)E(ur)D(JCYY)t3m7d*KyYo?Xb1}ymBTvU2rfuv3t^D-72v37o1;0OP*+x71;!vhH-SB`mO}_U4xs{$<Yx{{2i@*Sn+x7QV~5YL84Nv@LU9Od^Zo9&nLpD2&zEok!HGAu<{VIu2`R;&AkLqrr&NO*CE|ONI~X{e%01CIaQ9L(AsL($vsOMW2GKif3H(<`Eb9yek4;%Q39&I+zm6~pq>5FBd#Vt6Qd8JmrNqZSRdGk_|2AgsDNtP1Gry8%oi*Z!bz#?a0z5Ar!%R{P)FvV1^mDW1Go2`#D6J1H$+d=gVoqDAs1DK(fr((h9raK06iC;l5qFeHQb0(NFc{Shi$*g^i6o~gjf`(~EEBD|t5up6{3h$KJ2IQGKe(-kF>*{kBIiP7Tm~RiIE((22t+k@q2Geu;u}IRpySMV%COKs+9TN$)s2F3$#8By;s4u{OGuD@;+c&qX4~x#y{uC*YIdV9BQY5Zm;N!)UjItbk2pp}gLnH^X^w3z2Jt|TM{&I9hFKoO<e(_om+mT+bmB=xWUU^1*!{XZ=g?i}$TWyTc+r*hc(W&Ud0RDoDj2$(T=4eOa|JV`7Z%c69jG)qYC@?qgO(>3hRVp_C{)*k<^~x{D7m)|UPXMSsM%Dl2K@Yh1D(qOwtzix`WtG*MIGzI2fSZpcLlVf1pY{*VTJ%21>SU!9*hYh>(SQ4Fz^vy0nmu5L*Y)g)y)H6m;#S-S;uqm)}LaQVnPb8qkm`tn3xcJ(QdmOgu_P1G>%Yo&1513wG+~zjhHkWb69-6U<6v!QU~&M!#P3d71#fq&9xiWXB64jfAW1jCiRS?Fiwqq2CNdWd+%2q`A}&8jROWS)j%sC=G&J_w^v(lg@mZJKmYserc@EE<55MW?LkCLMkZQdE1e6H5L!wr^`l+lG5`KE0qTVOiO_eBO|IoapAaC~uvdxI1wUZ4gWihS%vJ&0mVPh$0JVIu8Cvpvc9|&O-SizQ%|B<%P$Em)Q-To!lotFii`RaM_Uxu4T!Vqwt;09%TtNt*o0Epe_-FlUG9m1{!z}P!1L$UOl-J6DZ3JUj0MlJjbnu%AS;zoS6{|bhp}l9ZKFEIqL2?KO04l*O6Spx%j3=KTF@{`Gcdcq=pCHeUpiipc^(=C$|L@tq{2m?pwrV7xsW>MS;kMHoLWD(?liBKK>Z)ZY1iw<)Y^kjQTVFW{C!m3B0?(<BmrX1}`LN)ScJTj{K?_h5h3<w6?z?QYP!QD)Ez&r)jA*e4sh9npwg)~y@%Sf$vpF`*G`;)C`l;E4&I-XUx|~i;*diJ9RCK~1)UP?ohZICls3>WU5W%AItNlEn8c~!&xQ&iDZU)U>lQx2=X)=M@p9V!Lf&(tkW-7G%c%Z`%Kr^YrRb2;norvjP52o)8*yoX}{|ni7#AE~THV_$2eXYTKdo#)8K%msNDuD@pDk>j8(h}hEC+u_j>G+xM_unyZ$Et~Nqcu<g47IlZd0T8RkMhd!0jhzqggEE<^|`CXzm!cR16aW$9g66&EBh@mBtu&AJ_l_dKZzQ!a|%%d<f(Je_mgn1k!M=g5TDEEeAO@RLkUj&e!+U+5?BHNw9y+7k);H$U2^vVjgbuc;E)FZSYZAr{E@8JJYbpv#0ODJ`xe~}fEMUymQc}gx#U4i>A#Q%luBA^YR(fzq^ySwla(BV=W^;FG7H?M?DIT?z!+mCDbcL}KMkL0C@p{-%BB?`b$%5ofEc3cPXj{^Isq(Apt%6l?o7<mRH9#ONRz!B-)Yva-XkB=$p#SV*j8BpY%Al~<MdKb?%qVOl&^NnN}4d)R<gs%4}6lS#N@7!_dynrdz|dV49ydb(gN~Kn*osg`6qFriVG#R2f>{pK^{pH6My-Mbzp71WU^rna;7$_WEcEPzopRhSQqPtG%G|OmKbGM{?>;MigcS$ih6s5jpnL>D$DyM5MWavFW-}tL;H2c0=VYD6H@riv*&meX^Dm1Gs2Pjr`bNEhcGKdtb>wOQI9gDJFT=k*DR%D`Y`cPcX0D;Wl@CV!Rgk4gFP-_&IZbN@3yzLY<<gOKujr|vEM=9^EJv~<|-Njwy?(+FB|Wn#)hp6wNO0u0^Oq3YV)=6KE|I1?i@q{)*Q{I3i3xjL^W=qY#H9si-XAk43XDJzv_?(s2v)2x8(3>iM(l+D`niJwo@4XMESZ;W&TqqP&`}2pD?}(a})?IiTM9^&|>l@e4{RZG8)W!)Qm0}>IiDSW}-6D^_F?<V^B8&BJhyWExr#uYFO8<zuMaB#zrx9m8~B>z`Ygb>SA-i!FySkD_O>q7GWA4s9@ZPh@uDs3^(oFqESBmKe)$cq4ALlgv$8T&=}zjf=}E(DlTxzJS{1iot^cTr5@C;h2LBb1u~WhdgtKX4IN+JDT8dWS^!Sv@3`P`!&WkqS9kc=y(}oi3qUXvfGZBb+MR#9*KnO)Yg(s>PreJC49Y=zhS2g)rd1ex0`^1MFK26s8Kf~6Z<K*1=ETz4mMIr4`*kif53J@prfoI@P=a6A$<a9DK=m1ocyY%ZbPv&<X-D!IvWMj;4OhzmKdz2WNK;_N0;M?__mJz8dRrWl=4#OcM`?@Ht~AL|%_LPAJIiKzDSryD^5MQa`<JUh)J(va<mi#jM_->}n4zh0XQJPBQ*D_pL?yQl)qx_6!j6*Qs@>lNe(u=0Vfo*J0HAvun;~SioqJ~n6VeWgM-tnbWAXpnlfunnrxNKf5dm8rt+^aAWY5Amns7~v4PEaMcrm2i3SV85c1wTZ{lxn!nWHeb;=meWn6>{581{U;iR_^+?koUTx!c!n&8xy~+c8o8P#(c`xn##H9AvROd<^3Iw71~21#bKi$gYx#91#g7D5c4yl?-^SSdhoA7zzJ45+i|2bA7465}XpQuwL6>Rgv<PLu2<oE7Q(Sh2LW;s4><fml?3G-<<q@bE3|;<T0-PSae^g%S}l8d(CM^R@h5A6&Me0M#xnyr<wZG%B}LFsa%d%o3-0H0|;N2h%p2faZtpXzgpnmOuUB?SMzh1t29@bj)Dj$Uk3~C6nl{&DK?DwA^yU!mMSdtrD}I?B*+f)p)m`&9#25}SyZNJb8DS%uq^*bMaYJU+|b$PU=)D4gxyb5D}HIP1=QcUxXaR~AV4bMbkyw!dV2(B@YAju2R#*P*d&-m5>CD#9P%|&Yy09Azq^gmu0kdNBK7l|55%UxN#mwqkdM!oX<=Ke8X<cdXxg~|VvNs_81q+CY{)h+b+e534@MB^NXTPcVk}=zvUtI*mK|{BE7ti0nu@-SFprA<%&I)HCXY9BubX%gE~nOWEg88FqquPr)=x%4{``EC1;fYEbeYiF?mTFWCc}@MPhTfdaeV!fuMV~a$AOU*HpKL-h_-l{PiqxMi$j=0xq!_aW0K5+c;>tyy^3I-wZEseR0Od<;H<)aN{`9xLtMOYxw+;pVQ?L%Olh8GB52|NQaXnYD*jo(vAwBd`d--cvQLcZpV<4zHgT&c-61oaQXmd7z*i88tmvqXe(QdpyW*oCrPxKV60}1^EY%U#Pc0c0ssCjHn_*j=<&q}ia(pD|s$G_&Hmqu!Z0u<2E8u&7!sIIGh~CwSpT%;KgzobZeC>hiKLHvgVzp3RL?8nj>YrZOzJLjs{<OLHgGy7>Y3-)6udw3Erb~^>G6BSkNYS2NQbBEp0CWr<ozO2&aXZuG+92mwu=Yn5NNJz2JqY2b>S&MUW8TjrWf4VWJt=i;1JeO5i{#RCZ=1-8c`vpgk&4~UPtzO`WNk?+Iy(ElQ6248aY_h!b4-X*wlhNoSJhx2mZ1*b#EDbB>=iM2pK!;cBC1T_S99)J{DQwIke&5)xg}7)X-+r<8X(!XuM?!hW-VFcmImRCeYuE*__si;QRTb$xOhdftDD4sB0L;`UkpUNXt~V#L#n0ncoK0=&eTKKA=QcKXy4q%HcK>Z3WeP<n3njITN|R;j1mNb=(79lp)NMW+4S^wJij9WU;ex!;S{?=#l1J7cTi840x{VLX1>aE!JsXvT%lxDweso>7?pwxNn17ifCJs^a{?V4!hP7@Hd?+|2oKzDqYBd*scjkrh{r6~J|2wPt#BIqgP!TV3?+*vHlJyGmG37_5=MWC*qaWTCa-H7f5nykFOsbEfReC4lJpHu1I1!w9Y`2T#UyG)#QinK-V1+;2?Tif5@9L59@vL8xS$INC<NorTY&f}-NZex^kUD24f?f&ULyRS2~vlkMQzuhRv%udo37gO4{f5KRVm>8U+)Om(o{LKCF>EE=`X@j4@!UnqyTW22|ZHaBZQ~O=%|lB5h47n6YZ6UFE%`Dty2-M{2hTctYJnwh5iBopA}>Ws}cEV6}6cy(TP<6T0_X`WtSw|YRj}RwIr1%hNK*cEGOJh`wzF&E+9-MNMUW>UTi)#ZbC?Rs=UOO{Rd#$BEEHTyW-oAzD8_Ded(wHHhOtTA*f1RIMTB|TuaYk5bcyo?D$oSd&h<te`U8q$bB2ps=-`i)Sk=@S9pPMa}oV269N06O<pWVnDqdCR%Fzs#aL3KmWxX%@Kgovha}-Xs5-4&8Yu^a*5=ikv&bJ-x}*C||Ak&jn;Lz)AWmG-VcZyKZe>>aa5~H_V^doJWjX%wfRWiaZ}r#yGJK_b$|m>!9SG&94<3mh3so{xIfO<(Yp!GYgwl`hde1+yK~LLP*1><p`0alRd*o5Fg>{!*rL1GefjD?($@CvB(2f+B2B$40C$%$Eac9zz*`a;ZiFZ3w2}V2npAc6Ft}OrbrGyo;Lsi8da$4su%Ei%mg)RWhv>avtN@$=95wH~`2ONf#Y)Z<so3QjqG7Pr>umH3Gj)#V-nRc<^@DMOG94rzc{*F62#)gjN!O@I_T=e+lnM5!%hvy6Z%7v#Tg9p&O5e*HX@eQ&t3?o7{L{mi&VWx?FM8h{?h;KhaM5J?ZQcGgB^oM9L9@UR;A`*pEzGLPYDrib@Xb0;dS@#B-p;FO+gkXo%iSUc8;-SRV=w1m<ctQw~nFtd1WUUXJ;U#Jw?2I0%M2l|cCo%Ube$6hS^$%eNi^Rgb43Fl1)y7Vg>sdMbbkWlx91<E6XEAQlAd&S~7|%0IUW|Az&5bQ*WgbMq!gYM`HgoNWnSGUNpMQ_IcZxbAWJ697K0}F1i6tnG7>gu6*Ix+t5pTB17m6OdFvHP-9h-YZof{^zi|*Y^^Xw8P?N!oor9n|!NXHo5a9tr~gJw@52{{=dcun_4HI*=OoQh##bV5=5pGj!T45?3ikfWZ0l6Ly>uqSDmP{h=FYlTcsBy6oQlE_$-FWtmbkBF>gd+91OlU}L`4lRf&GS`M-6lQpAQe<KhIujs)DsoCgY-8ykmysmXg&;W7v)|}ZFuThahr6lg3Hddb5SrDQeyD}X9@it|#LyBP{bF4eNQp4|jNoZM+k+d`|LMk@&7Y3T71IQsiHL{=;a2-=ka`3?n{_Ik_A;Zwdw*%y>o>_;RM<sIkB=~gLNM|Q4ln75_s#gt$^<Kj+;qP9&fFIBVImR_133ZF#jGRR!iDi5e{3X7j71-IMj=w-<}!3AEXG?Cvs182pS31mGBjg!Hj0i&PA^W;3EK4RY$*osseeVm@kEG2V~z;Qk4QwJvM#){H(vN!=@B#`unhqkKrph3)U0A?M|iK9M7;)1sJTua6%X4dLI+U@CGZ*Bov}gxTxy3i`$Q=H89@z76%ot}LqTCJ!eV4&OW354Vb~*~QB9*AJz;1?YL)twb?gq@G>sD|q1obsgs`XsR*SJ8qqPYjKoBAXQAwI+k}OFNg8(x6R1yk9A&_K%h+-i^n1Mu*kw5|oBoHB!Zcy>SChpQt(q&%MhDe}Q)21M%K4R{{dikTrOE!IkGAxF3MLdkzIz2PYB%V$km;?vT1MyZ(3R^9FT!S%lb#~uI1LRX(j-@ep*CUt0dW2PGX9F4hI*|20h8syNSzdss6W8yHFCe_cu08PwolkZ@#t|RK(MyFpqwhw^dl4To-IrY`Js=d4q%#mQ>BLIEnobx{Ni>)tmRYHREkcT)43#z-nWN|wc*3rI5shp^SvU2VcJ<#UqWyRBqC)-ULy?x$n*|q+hCIwIBU=D#%Hoc4F0_q>yysFSrz~6uECt1__7MpZ^m5cGaaM2VIY@z!`xIgVt1j$x2+?(d36L?gp}*hiq(R4+p|_GS7Q6Cm&e01->fFOH5LI&)G!#pnq8GEfAdS-nXWZr<0DwH4&!x*EbvCn9F^SW{2V0Z4olzbxCxejSv9LfGVX=h`1W`$=rXIGk!ZK|a<q~?Ss9?k!)NCXSJi*q#sI5k-FzwtC8WEDhe_a}J$ih>V<hDz7rDFCErKqOmEiR*CF5j5d*cZ?(IFqU)-mB6YCQ6i!%*)|!RsNp_A7(g2?JmuS{sT<cHrH6lgcXQJRJ<GMy7fSP5pNau1Ed3e_OY>N@lBM<(y!VKxfGd`R!V~8f(MePgCiZH#m)>$`(Q8r?TDcpOn0tG-8GWTukVDjzcV}kuC+1TJ6P{uG;jAX<}w4648Ms&iFt*;Aps=i4V_6+iW7v^WfUgop7xshXLRGKJigY1H9F54HZEh9{fRL&S?^6YVus8r9W}DkyeTk@nbIQ=u8esk`)4PiMJ|H&4o=#tnxCa17@UPa|Dibe=+1KRT+Uff?0!I3K^`@?$Yf7k8BO;*2h~Ugia#wkX(+N9<tLI84;EWc5@df6A7rYf_WMX{1)ZX*k)3m1<5>?u3e?MIjk+2(sASj#V#)D)w}>v`oXW4)Fw<%KzrzK6KiTT9bgbQMzYre}z3Fvo8#?%a$a*uO2zW)bXkV0*7iJnJpBRD-dmU`4aMQ~w{I2n6aGy?plO+xNT+O>WeWJP-$Vl=3RknhUt9G~l=BXwpEBxTp0l4_IJhotshf8QIRsf^}a3oIeC^{cQjep;PA1ge%j}%B$kEql8ST{*$_WTq6J&4gS1_&iM%1=f@Lj#;5g;eosF`*)SQL)&^`tf*xUMN3OHE_D4KgjYe(SvXyk(fijwz8uqpZJLtuv|waK#KfD`s<gHO|aiz$h=?+u^qw#_)*+=7<%X^Nb2^+$17UBXx9oTCAd8T(WNUhU#>>weg4JCtUBh-9S}%y^)n3)ff0q1J2OBX;-|A?{9!*R^yoHAl<@zi3Tvq#IltEcs3d62OktsNk8o253Im@UR<Mt%g4bg36Oh0CY?w2E=h0|^NTMPTHya4jNs%-NYe7qE@e4$tvn}O@_@n#_`Zx`uChDGjtc&KR@4qrcjd&fXV|*kh8PfNU$EPOD@|3tc^?p)qwHhyO0lxEhexHnywiReO4sk*x^2r8Z0Eak>M?9pviL_fN^EOV7F?2;b+JtIF9YP)hjFy%!n)KPRf%eQ4SzTbnFYaC=J|4U_DUuEVE0d8lfFf_P=vnf(G?+i0$o`axQr!PC`HIr)x#EQ2wp7?re*A66%G$_pF;zGgD{mN;sQ9Im@+AojxQN(~|0b3RC}5$IAP4E*bQ@qk7;A6XokG0ur`Rw0ZO-ih0FtqOf?O-GRAf@bwp&C|f|-e)d?_&R4PNomy1n=TWmi&RnN1KrVJ%%%!8RZ*9^hf0V`=CTlmT#sVSd4=qD`yF@vTlFdes@Gh+d(ZH~0#y7UHXl=PA24c#y5cz{4S#0=ydr`C@|e1Bgd4(B<@3NQay(u0UV7Oryf<H-;&OPk_xYkf3VhQ+(m=cQI&OzW^eH<Yev~rv3*8ptW8pg!UJ!MQ|+PBLT)p2#Nf(Fdb>;xCcaE+^%qm(}uBAJ$v5V!o5lt;>8l;1Om;M`!_2ZQvbr+?S+y@Wsx<)k=2<cjb-vg9Abjwnu;%{1QqeZ%^I>p$z)}}8hjCC&4QMoWUqjvrmM|8P_wCis7KOS{Se2xYpcw581mu81nO1w=ZeG$6{OBznpot6kvfG1Q*G-Zbu_8sQG+>}D#jQE#$)G2a%Zxk$)|lg=PiSlllL>vYk5kd{bRwxA!Exy?*D~fWC%sMwLv)9*o^ni2zFsptR(}~Dno)(s<r;F*F%fmEd_2%4h&8;)NRT^s|4>Dc%gGO`fy2;W>-d=e&48B`Ik;;Z-}rqiyq!ei{!&iV0h?%xa!Sd^e8fT;Q;8{@`Bs!3_71K$e9<9G^MWc1&RO^QC(KhXltiOXZEWw);gbk8___gq6q}7GV^SJ+Wi|vctEvP@gi^_;%1A4$`l~T{f%_2cTeqenqIA-6s=x721khJPFw)AAq_t)=C((-S17}_>6yE9@yGqzMF`ORIl-fSEx>tK>j_@yARW)Cp`R}3Suk8Rb>3zn*p3zo>z5O=m&7|^hqzIg@!|As=q{Ib%%{a9l{2)rm^`WedjK}QdIziE4K(u`0d)w>RH^t;!${1^0AU5Bs&c2d!kN#hi^vBMs*!V@)lElg7mFF?7pLkS@_bAcEi_`pb-ynVAnYSgocKs-%8N6F6@M>C#WW6iRTpX7A))DiWEBneTfH2<U}ooC1yWE4<3p3g%ddwKlRl{<bnh9nl@)p9^^|Ah&P6;*K$-`wDjcbcFsCx&T2UE5=1Nou#i)k=zhPZJnVTU1@)zD957U0!^OWcvy~NWclgr1IM(0bHz!fNei_O(lK%71uS4j?CmjI&qWq9&SDQaj1avB?M>2UKaa-lPU3Q52$Y>19v_N6)PZf&$F(cbN#`Yuxl*i#aly5GQFd5k8hc@?y<IR8-rP38%Y%0vG|^!OFx-f%c*e2%9|D-B7goO}Xq7YSJHXp99Jg*oRswh!`6kjex7al*xa$TIU7hadC&g)D?58;<6<ED0lyEZq#_ZN*hW_Rmp}a?^391uJs*lGUd%!D@F&#qWCbplaH&&yDXa9gS!$<8!W_nx#f0;i!LTzS7>w+<NVDrI^X2Iy(R??QNs%2+8;Z#L1aUMmsu8a}Jqx)<oL9bWj}4R*-Xg>*<@tRyL20*H1ZG?c7sDy~S4w@ujh4h7{L_O?}Vb#|~_5!*~<vz1RnUI#U4%Y83&rYyigVdL$6B<_JfRmiXJT*ilGno@v_bv_kA%5fPEJt;9ZjmI(lW2taiJZUArqkVY(#rsZ3J(ojU8eC*-wfl<-d!ZhwKd7tAu_U~(>0aj2dDk?CFiqwKq;DLE?5R%^#!{glEWox$z3kB@a!9-jj9uf%pVVaA0mj>|<ZkedZP&M{Jt~mN}-;z}o=AmF~f6nhcw|zc->ASt&-`e(T0n(;mf{2ny=d$Kq&8e%?Y}%ZayI*puHt#-D9)RcBce&_g^4et)r`x`$l_i0d#8j<JB%_jL0j*5C6~V}hlx*$$W>B|g?Xrnn&Kk`&UGeuV^<<_J3L{*VDbySiME0B_ixYc26>+Es(@+7g`MJ(@N&@SW$&=F=Wf90Zrwy%(>ha3`^t=7`b5Xg@_N{l5HNt1gC6zbzg8z=!wOy2N%C9W3%EV%ofQHIrb*}10{`t+-^=HLt?nD~sDWN)UF(pa*-U&k1q|wVH)z)l4CZ4gX%|+_itS1Ewn!x;a+3WT<clG}_#y@#3sGUZuXz|&tEwkIM+h&(7n|7QwZ`)G!>FYawzGHSS=6YUU&Dg=lZBk`mv)ODS{x&KW-5jL_h5wVAGzSC=QR~siVRCNZYy&4^K!79)A?%{j_nx_Q=UO)pgs`YXddslV8Z%-LAQ+KJBvOeu2_Xzo)93>;5yIMNkSCFf!x(80BSe6R5eh^^L{gX}jRD>K3P?BUIL~>QO)K;hO!`{<e)CaoFE(DeEm0ucjdw_5qVS^u<uq*|Z|b`}@#(?iZ73+h2y}@z%m`r*DnMNAIUP9jDIt;WV6(8`r)()Q5jj_c;>A3$=o?YgArCuDx|PB1HUPw14m1T%GQ2%PfeTApq1L&G7=DQVl9fZ@MMDkF)p(RyR!)F3zc@V>@zNQ0vb!>L1d5xVM-n!aL2=9nL%>g8_S8TxUy==Rifw3awBmJ}@Ly~P!>k-Gl`ex1JF=THw%Dhy8a4Ze?1XzRhu}5t(;%pY$OL~qNN3_fpahoQRuxvof7UOfxut4Ao+%_)I-umviTWMot*~cIu?VQ7xMYgFFye(o@J-*hRJ6Jv0`$sJu6A&CURCyDg>nWQ_Hf{<uRJafVrG&+KmSq-pc9@15qRwv;m0c@r52~RTdyNZXEN8nhhSQ9T4ZFcAg#Jd>eA0H4t!Y#_<JK-cv#QHnHmP@2F?Cs<((*8We<|qs&iTRbH<1-L7Y@VF+^dSgL(h}fr_L=j=pCchU%*`-4q+w7Qh|rPaH#qwB`YJwZ3lbvs(axhxg*DA>QvGXdV*;re-$S8Q72%<Xi{+aJZ2YUZZmMK<Z+urw&|3n2Me9NFq#2*;1#TD#B?Z!Qw<;VV*r8k7Mx_Dtq}eXoFlnf;^aa@MNmx1v6i0M9?aIII9OW#2#cYcZO}EvhEvg5yl)ZH~-K0lVY?Ep#V8cYUV}@!0qDzk7#}8(kTl`PO&nY$=Ybt^6y3_oiV|;tgx%>+kEu<&)2Kvx8UYv2$yyvC~xG%Bg9UC`+-V?+x^d2bU%9wH0j70NSvf`TrfI2246%p8qYGQM)8{-@opoh)k9sxpS(I)YeOC0uM^BWg?l7c36Q5h;(d<i@}0-Dp?flbbdaNA$<eFkjaD}1w1`*sH=CQ}aF$??L@$vZEH%sT;~^^BfpF>JT~&+D?}cNTnOmHs7V%<Z;={6LQ>%##V@(bU8O56lK|w!m9N~?##*R9DGOE)PtoyJhrPbC@2vU5^Jd9s6lK-b6%qbpt(kK@$JrV=Ukd(y&G+sz9JolMr9EnzonR}s|ka;N9Q+!uXuc-EkzGNQ9h9XxOF9|yiz;d%QL-i;CKfN7r?Oe|t&w)IYq5|AT3^G!lv&braXm4<n46F~|?z<4)(!Z?00JVB3qlKCh)N^c2rq|#kBdK)NJo$O=?HArF3iV0<qLYTmX62C1&?Kt(<kHhrR4S%LfK?n-y-yOA;O3rYtUhJYTx(;X4ZsL^Z#x<*ju*~3Ek8w~T{ca_CO(*4AVlP#ZMs*XO=(1XVo1*sxp<hiw%~W=D~!HH!|b{K_TgSh)0xfMVTIxAjmL4;0ZVi@q?yQ`q^4P&)`JJ?q+V7~>grBoDtLKQLY)N5q@LA=sk{!`WY8tWA~$yO`r2HpZX|D%A)YUisj0Sm;-7ugw2>tsjao9YPE2B4OR+t_<wCGp{w^Zo$W^G-01g-`>4RfnW1h+TkI4kmDk~L>ha++0zW<>Q1>D5L&YD>c|6}z@uKfZ`_>;yqc~wZ%H8u>)Pl=cu+*>D|P4rbRkjjvglT1s?^T9e>+&NHKID&j5zkO1KQ`|lyOJL-KOEpk)NCm68tM@LI?Y{5@c#HNrza1X!to>k--tLuWn9?wBdd*EXdbwE?{)3dshFBNIxQ#lO(nZL0Au7y|CUUWwkLlnF?=FF%Wu_9b3>#=fDR1BNNF|#r%=Pi^Bg!0&W>_ihR!WV!PQE5$M7{Z{0_YARlA&UWjp~RA>3o?VB=mIAB2SE*3<C%Y9hV>1_Gh<kIM|r5tHt_j<u2t;YMRUhG}AjA@By3GjQ+y>InC#n+#mMFS)R)<iX=|+ci=mB2tZ5=IY!0_5P7{8SvhgBl$ZgV3Uu3`D|6S%pokQrE}$A(H^H^Yf;vdYm2;7U!}Q>_qJIqNfC?~1olOVMD#*JR$<^=s+*um{B!__S=)~KX7K=}^EAIsJ3^D$HDqh05frIr}ZLu>{^}uFWC>t&>DyTNXjpqq^Q#zPRro*WsfVu-0%>lf*KM=^O^I%kI6+bCGVJ1+j6$F&YvwN!@G`NBR%nX0>)y0fh2Y@d1hP&=s!u{=dI@bXu#8@e_t-a*cTNfs93ctCv;!X|1f~oQCu_<lnlC$HyGpIpw0TM8+9!#F}BZqlh=?#M}zRL{C{~By-Sj{Eb__>C|u)~(_TVEi2f=%%EQCuW1X-E~lpMd~HVpGteJT;+s!NXR*9bH+W(agTpFUS3Fg_mG7l^FYGnUX4R7_g%FIHZl36Am_)_UC>Zi4Oz6u`SRZT>~4we#=?|WG3dx7Dh{^D<{4@D+=8}S4yG&%OIs3S47Jr%BSprPUpbnaMe{;$B4aov~MNYaa#h;mrNuHd|}+%o9hhx@Ai?@Hg~UR<T(wLcUT4ALrh(MU8NJDR6^+=0}y*2bR1fzN0hY#V_MXb0Wzx1+;F7RAlG=J^w|)Y16fLa?&wS`i-)ia$L#i+*dq%`xU1+kjddd64$KlrXqi0qRQ`<Qd1nD>A(bo5GQWAxvmXUaF%O>i)Hnf3fB2<<)f$^i-NeVX+#t8|)7{tk1W*9-63(_~q{M)91R1q}rY(}`|NCt_qg4z9PkwZmBqVLb;{PEN?R(0w=BqE1ZKjPWBZy|_G3QE0+fkd7!F4-_(2Wz(({9nrFtEAyXA-2X5WJ2HlyG)P#SY{GloI^BE}XtuwkoAo_QYVB7D6d;f=NM9j0JRxCKx8ptX{<ZbcomGKLaRj@$wUY_9Hhs1;{6ekESj*2HLZafVjHEMh9?9W=PgX<RR~C_f3U2muAz1Z5I^S#sn+nVYfs)t3g3g4nODyo;0WDDDix5^9~g(LO#Aq$*cyNA%D`oExTZ_dge8ZjZS~)?np72=EO7SNAx^_%IL1*o4SltGlQQif2Oaj8-1M0QQ4Wo=&r{6P;ZY4^&$hlDlFTDwSeR}R*~S;?XzM;cjCooZ%|$9oKVATNFk8@!+B#<?Fa%opm9&)Bs*S_LoHUy@3e|)Nz()Q=~eBBS(ckQqrrHr|G*+ti?erL59?rd;eXEPG}o<if+BMWBB-8?C~YdFaSH>{-tSZ_34e;^!Ljb?uQsLMzW0qvuki}w^db$Ka=I`2+BEnsHP1ZR3?E~B;v<(DGTDb8Snce+6jX<`q8>gt%~{J2tqBK*`2jzyv(8Pz1G+?Ntv0a^>MbG*K)|9d!8lAi{2Dm8=cYY*4cMWC+F>Ai2vtdAu;a{K>)}}0rg5Kqp4E$IJYSwV=?A!(3Wr<T8j^EAF}G0;Baix6hV;JX8Q+28!a*NLm19@jl1Yn5A3kJ|c5@X+y0$zVx(aeU7qGuO7PZp}#)d=^oft@-N*GvHh*ZAtEsDQ_<M+=*7lufpZj!Q<UWTOO$Yw>Kw|p#c+Yz<URyrtr1)l_MJU1ZUZI%FwjfAo~;z&zhI5}KFwS7QS(;ak@4F>XL0>>I5ye;%)<fRP&d;_`(z*4^I3qE@!>v<?$?(~26{$zybGJK;V+232V+Yq-++XW+RZ#UX|X*W3EG-VgIYkV0Z1)>a)GDH9w4W-bBddxH031gh9OadW>)rRH7=rg_y-u^FtU94tWd`8TG52(@wb(i+lIRjFq)&i+gIgPYH63yR?6iErPkurG!PK3=P3mwZxHo8R<*%p)lRHC!yjJv-PZ}r$RG|T|dm8+z(G|LMMI%~;efMK~IS7&eZJvark`ju1=iIxj~JKRIrJ#<m`rR@U;g!vQL&R%^Ct_qAI6ubiZ$cQ61@QR4rki3G2MgEznoCT^6s1vSRSdT%{87GtUqYMlHAT@Wdcq_X%?UYoxX}>#K<P1Cw78L^j0aF4h0{{P<TNyXLlf2G-<73!fYyHhV_`H4Wj?uYvCu6(hCSgC1E*)&{wa1YCql@qT<6e^`(mD5i-<(|^zQd2t(VKgi?{=+a0S^%ebT2=D&b`GZz2CuGJ7%uAw~J6A_2`9z{`}Y(a<BVtvZFJE-VrEB=h2<JMRp0>y>{H1WR4KNb}z~&-9y=2jQ=fxy*J+N%{|EEd$7s3n@m4!t;yyS8gOuM&S7Nc$WFfKK!Ri;T=wE0VY7|IB%HlJgstvTT2)F>6KrWfsz=2xDs9#iyLfO6J}%~k#C!ja?G^5OeolGscH#rZ!Nf-|XVV%x-+j>AJ_(oIAAIjkb?tXoQ<ZU48Kw*y%RHCX#^bUeqWYIs;eS!NQL(h*d3T2yAoXVOY(w|goNYzLVjdWlHfFg!EMTiX>Rwg5-Pzssa~B=6@;MB|)#Ax<veU=&cF#{O9+925JO20fT=U`xd4<RJulZ{}fP)9|0p&`;oEVP1$%ox99qFxf`|pmKVS`aJ+*tU$v3?Eg-s5Wz|J{R)tuM>xzUwkp#^zc#=r5xZ!7UY_ARZI|@gTwjQpAG^4nH5roDF)<7_fYZkWJ-x&w+yiZeCF8>Y%!hm1J{wjCs{tyYJVnz(eUEvy<;VZyevd=pefP2}Ne2%Kv~Oe35N%Y(aN1oAKWqhy@XdifLnj*yRb5P(X!?2nF7iumx;(qrn@qG!x9KCeP)<kvBrmLs1$@DUd~SKPjq`Mk4WQX{1VeEX}T}^;!$Np(6-GF}YlJa<Nz(Ng_oSbW##TV&c$D)^dlKT3^&eS579(^h|vQk4ALp0Zkc`jEuF&h%$C1hlEkg87J`Jwy_kORZOHAE5nk(7-(uVdWlU@78*lUFl3<SLJ<)dQN#ib+x#FA5fKyz#nehWCA$rIM~s5GYz3k;nx!lk=z>|jM3)7@SR%{1u>2-<S;}JB2hG^ZvKGwQkmQ17SxKZ62DKQGO+$`v5ypmhH>?5L>?GoBrkx8S%k1X>azbbTA-V{XS_pHjCdhPQ;o`A}W>wFliB(m&W;{1A*Vt=pu@fK);Ex-ygJ-8GWj!!tx}YG(;ZUK#U>FYos*mHj4h|Fn4wpS2Nbj#Y##V#QAMTmYt!EEEXP=oKIvr(~IWvrbSy+FJotX^k?189MgmN*GfG+Sj7<hmH)nFCSuwcTq)yPwTZ6J|og$G#0RpqEEjR;fU_CzstVpHUCC>#|PtE%djqA&`RtV$-UF-;2_2ex7zU^w<bIEX|rU;v1nmVk+ItTEw1gNGPEPR#Gj@gA$JOct0&LS5q<UTKURkOl(>AR>>&!K~*7?Y0iO%bSV0k*V$Lt(kk~Ab>v4xdypq^H$gET*LR)55+SPp=gKf@bOd*OQW1=g69ISG#k~__=d6x-c}23P6FmMpk>$;k)ZP({Eks&e}h`__KpD%o!o1Pf>04PEh;;~o+KI_TWg_lwXf>FWF1$RFlzoDgnvB`$oWYB9X}QFv}E^dvMd+riYz+T?e=-p9vhvtO<YSfSsd-p<ZA0>KOlAfL`wZ~TZXPTHt!X2L%pW>-eUh=l*EI$$$yp2FJeip|A#xway4zs8g$oA7M6IFy&2+A3xj1*mWtcgyLvk|^w{`zHA>^|<ZNCXy0lx3GRFt4vw;r`50FNNKV}BCkVj){Qg8i)C}y{lMm6YRDL1K%j5$##bHjxT+?YxalTaQDgarYDUTp82t9yAH)EJId8ipM`h=xM>#=v-%CL^)9W$;hEI2&e$kjb*=^3yOg8HtUj*}H@7%+GCR<;X=<EE+tC#1ak?9`|NOVoqJ#s!1c3t<eSuh61w~Rc2p}W?|SNZeNO}SqiGAhO(9aK8EqYP>d<zj|%=E^CH7y)xzP)QqGA4Fc*`FLqpljRfg;<f^I?TGzjzUS&RO`*;_hA+*X4`mxW;!NXmyN!z!zC;hDD;LHcc79uF4K1(K7tNV=cu<;uonCx_>Tsmo<f({xdG=Xgw#2{pwW$@|XDhMN5*H(&a^H8Be_Jros+rI-)|Ii5wW32oj9YN1E77Azo4i+!Ng^|h+24-}Oo(ng28HJZjiTrsJVAUN})4;Bi9)=bTuT<z2_K_^VuRVey|B|$A{T_O<rtfi48NGF6vg$fiXNQhKg@a=NZ2+nTYdu)IAeNBSR1Qjr6ZX`)!(q<+oySt&GnGzthy8qZ|Gf|$o;aQ7iQXGjRX&Ir~rDy~W5!;#r`@}Zz&q?R(zMYM{JNK=Fjc}@m|Bv4*lQ&xsQ*&Yy^-kNkaEGH6-e`Et;A3C&`9yHwFh4>bppfC4A8k*+^ypgM9RrAmg$k=dB!C10SReq0u7krfTPE|YIqc={om-W^O_4X#;#l4tES`3*?R#&`?x5+L@#9#CNWLDk_zvc5-XoKeJ=p&I-`>49#7SRm){jI)GlN{eLmK-bWMb0$sM^fwh^&kmM(g%1{MN29oy~FFJw3{U@df^R?rt{)3p?{!)<^k?ILE|D^hs>!>85iAOyc5!;M=z)ZI&IB$O{+XgSG_XjYL{#vSY0^*8aZ>%Zr3u9=klp`YA(hPlWj79twqWneCTjEnc#XU`VuMy)d*S!XWA82DP<|qvzYBnhj?qNqV1<rOa?<ESr6%{yH1Y+}Mq62!%qCP&n2T@mLU@9+rmUTx6bt0#Z4+7~I;#cv!{JG&GvbT1(9;12o+uN`{9f!=sweH#l}VI^;oAGgnkyOkL;U|IEt-d_*~&iVCM<YJAXt(29g=B+1M#J-RkB&m~EvIV0JX=ZTmk!%jkXmEqF1Ox?HWB}AXq%OPF#uwJuIe`|e1HnM#<^;lpqy4&Q+hTdOTyC8quPLG3Gu5$AX78P1CF;=O}7oNqa6nL376VL$DKmZ^hkck5Vc|06WLKx1|eZ+xBlg&(piX@ewJVitl4JpEiBMOKBfxuvZ0RT}u1Qrt1sp?sKTNy}J)+JT<*lib$dp40?VHggbMoM*JY<%QFiJK@!`<X%G<j9H~Cp$|?nS~YnT~fzNS2`gh;0){0U2p6wB8%EKL8KUbd!&jR0hp6q(Uf&4`#saDvyZD^T4zce@e}#Vl_Uiya{238Y}mg<i2b!C7n$gKDsFPw(*cSU6SZF#0C}1)9Nuk_joRp|!)`%WcX&Zk7|ZGcHM)L2<WiG$K0z5_=fh}hp=QK_%tl0se|J*Jh}HFE-0g3xnG80{aNcBTBhK|UkkxFxHbQ+F=9iG9z%mL*uG6<mP_5@f1L{NWSEDCrgGRfC$2@%MoG;9Cnm-=%sA)m~!u?cm6P8GCVjd?m1D3<Wwer-v3s`mM1(Y8&u()VUFZ(H1B7^V=Y1=EJHWa-BhZfp3hSPz{B~s|&UA;ySz^hczA!dnk@BEc0y7t7=Lrb}p9&c_9mDxgsE$GRa;-?AnitS~I%l2yxe7y12Yc7cxT;$85jDrEP?udG9w!Ls47pTGV0T5T8Ww^@BXdDud;N<J`H|aNQ$-ZI<NTjBg@iSaaO?NF17MOEHNtw$v`zd2Dw7lI?{O*jnpkm|$6J`&(H9Z;0RByTesN>8<gP=J$Ry={mF9>M*JC~>V%m2Us?sPEk=UJdOP+8I!7P@l6?~b6E^Gk$mI5yX*PQ4LAcl)#pX|Njr!gcbG8uG39P~$P)UoI<0vrh4N0p6?F#A}x2q7^B;Tj3K>BCI|5G;K}__qB?Rlh8*^e87yWohWV}YzNNP`6+ix>AT~<iW#z!X|u+Y-ytfk2QXI_;eIho4yZ}`5(KmJkxOc-6a(U1XbrtNqAU01ARpI*^`Te*Y&{2+%-;yaFY!EBj&qaFgTpFp9<h|hK8QonLHv-nJo%(!(j)MXq!UYzdYhM-u&oAtmrc^P6ZWjn;F6&(nMpcJ@QQM9^7IdpEts)5^!SkNQRLUCCYVXn^S_<zS`>#MG{Q|QdwjyOnAHV(3f%&8-y@;EH&Zj5sUvhgK~Nc4qcR)8o?9Idbw)#)H)hS}o{}oMDU1xd=%x`n(TV^Q#JL9K3$QI)ha5duXkSKOz|0P6qLH^3;6C>zQ2E<g3tkSXfoK)@qDMtBe9O_`>r~KH2Xo8e^y5dSWd;E=DGz>)r!f;yl&U-IyasQ)OVsFu+vaCGv@zR`vd~^H>B<O^)_>ltIX)Bd0T2XErm1lw$m<oM`1RUF05!rWzBJ@87DV4lcg2Uyy(Xa44i#_4w^wlx*&Ex~7@_p{B{4|kp_nj>H6IB<T?kJ3L0fG~7h-YsR~`w&;n0xNUFCSw_bv;Y>FSLgssvGIz|C)+Xlr_cjZ+?(0$?=(iu)uj)CF<W0Re><NI<N`ACMC`E)3{8x;`Q=z3-F>3NZWi-o<DHz|Pl!aC$&a;-el>NMPdDMhu~3s4wc2m|b23&=&@J^fw*miwj(@I+Q81ARr2KEger|`pDEISh6GN!7Q(s#FSpa2kH58V}zH=JrZ`OJ{KCJ-cIH2%-Q5+sIDw4CECxlsQaqnj!k3)PfY(Nn+un-B-w?VA-@GuxME{hESBYUqpQRmi$4HJ@x}zMZfOrK&6EBJeef-!z-a37j=irN7vrMrZn#$I0#nsXw{++Vh<Ft%S8Gp~nbqH<^EV#1W3wG83~<In<2p~U<9pi7X%>3jgYE%mt|Lq1xaC$y#BG@WQR)qK!U+D<(yJgmv{&)p1K1N@zDje+Ds{1KY&tiq*mX9O$c9iOe~QU_!|^?H?Z&QcsH3gsv=hb7W=Bb2BAp4qD@Kg@n)W*c_zgZuq)_wxmd1~>pNqV(^{;#W5XCS%Gqf3wAx5cPPp<o&mh=$wY!ySR9WD59)h_rA(Ir0s#+1kK88om@cSCT$+(6Lhw*-ACC-2E)CA`g{D1;77-|+JL-JO~x$dHI7ZEj`x+W59+CYAt;%>jlszC|SUuwF_w714_M3v4G9#tM5^WcityI!~jQpWdYhLzn%=#JKJ<3UJkmnq<SuFCJCn2yWkeCAg|_=4VU?p4bFgN4t;GNjbzi{Zztoq0-J4cS~=f<8u4ZQN)>55+e*{Lf`3`H}Hnv$jqSxCaq~m7Hif1T+fM4Nc46W!Hpn;zAu35@+NtGwAs9~ML=IPL-}LY$B`3WxFmy%2qSg_RSRklPm$j}_1NZ|t!T}Ue~xtneSN)^RlSYFqAYKNl{9gE5e5K+E=}20>oiGOcT;m}s6_Np-c6W6O@aY$^iyYP-kdrp#Jj_Ja~cXjyGk_5$y(b^ck}7fptj+<-WReZ#nvZX=B~ktB`$*;QR$6=0!2}6j{Z$2j#vE0*`#|%=#WMU%;B$tPwgvAXI2jeAiVC3Mt4<d1a6KsTjO5sqW&!@*d3=LD-%?%wgnW+s*FqD@>fz{fbd}v=vjz!c;~c5d*r;Qh2dG~6@{}m3SpxvgKA2T{J{1sDJ2mJ`Mtr7C?S&N=5q0=>)P5-@}?g2t5H|Pg8I)gsOPG*q++-%`DJq$TK=H1F<HN;z6Ni<lrSH3Rf$!vN3iYy3uwp%+TA6vdkxGCjmhmm@izhFxrfB#{2UBX#5k67VSh6hes=PIcb;9ZgNq*-P%Dp$wzlNm6N_)?MQp<){1f?pIncyc2+wIN;UY5GnW@8!uff(O7D<zlH4v?$#6}!=Gv&vqZ4L~0P<bFq3&Eo?!(<e3mgW`1&IRVsr<2i`xuh!w+|5M`61E>DlX;VE51)C{qtBxR+a<A$tJPSIZcuTcs4F15v%9aVrq~k33mwguQ{-&k5ztsl;j_TXhiiPv{N$qmCA~v)Wi{gKA1%Mw!D2D53_bf<HMR$bB%!vQUsO<qR{Ww=9JB_21Gw~DA8I3KCU2*ViNdgNo^WJ9S@Z<E;DdET^o}PzybVnV(;NZyoYgD*J1NUkK4N9c@qy=8mE3X9S%E&SW#_mC*d(e|6wx%;<S#^Pvd1Mq$>}6-XZ|W1sYD|Ai;wwN0D^M{HSZWPH{o4#PQMqg0#N24joI1Qb^ZadN!Ac9uuq0tu3S#oqU|L@hDnjza+Jx-CrBeaIm27ZF_fur1lEmI3H-oQS*1b3Hon!I*tV(LsHZhq^ikhK09k5VT^<2EodQm`Zhm|fWq5xF7fK*My&=>k%rF^|p^4ZBQ4N%ZRxsL@uS-X{yzB<W+V6gtTJhCz=eJHUugbN64jqHPP2Fx0YJt?tLbY3QV0biAsnlfCGTdBUYNg-ALd9^2q4&y7KEmQQ=fhR)Lm6hN_qvwt`)`#u`2-Sj<bB$@V2zJ$1ii?byVaZ32^O~Xm1<})?8(a{TSK~_5rgRWo0~=+<%wD*0}uu6%x2kuYMuIRt|S~E^>&z&OEo&tXaPuOrX)B<j9B`3-1h=w8*9Lo*08#PqRHnvEw8QU7+d)@LbA2BC7Ho*<j@~6wvVG@Zb;Yp?Z-J%3!Fo^mmE+6uwiEq1VT~xy5z%8$N@1GO2SY5P7Zm;FSh}crLhDF%Ez`bHp+o6`t987HDfPI<YD`!ZfHK5X$yM6AodgqO~XlSM*%voSwLpQBM>I6*2Dcmc{Swa$rb=(Dsp)gz8tcAPYGz!U<q<##B4OD*bC8bE6v@HguE24c(I~8k|EC4hDle^%Kp+e(F3by3e~g0@m@;He>4ELH35iHg%0u1$aywVV-eVwD|@*DpkgzL+-XR}TQm?-diM*VMi2PfvUBLUDqXE$NVKM(KC1N)2H|h}Wo9R+Ime!K5F<_od>^{;MYKzpEK+p!K93>}A$=r}&tzW+DQ&UTch=3sv>OcFSNQtLw^2(kP~x&6>nl>UtG7;Z8MSZ6_z18hQjGI5Azg-I6VH%&i09Tpmeh?Ro5TasdCvKk>qB+_J3^bX{f8R|3j}1DIS8yQ2<q$+#gxm1o5RRCs}enrfkLNS$Y$~>+KrTau)NF-(oEZ3uO&|OvG`g9M0peBG#_8z@#>18T%Q21r~(9<lF{zq*m(ZUj?>p1{`$}N_N6y<^A`0CpWcyE1{sz}fsk~KWz5(XLGm|gxX5}GW@>LzMF}_~aIdivokFJ+k!j@{Bd`LrmtRAQkLTbWNAYkooVAFIBI;IQBKf?36IWS3MaQd*W(l7`xWss7<)Mc{KFR!Ya2}&gr{zET5w`p|8skR)=-j0v+157zc|0g5xpSS?A<0M4k(5<G`~RR8<oz5@r$Vv`G=sF*y)l^=dy!G>^W;|l+uC!WjXMKiA4@geC?M~)TKc?PHGONOS@DBmva3)A<t9QT2U-%D(UAnZ@LOd2fvH>D5YeAji^54r*n^VKeI0Gg@pFbi)ae9oz^!QKQ{^M>VI%g_>&XbxchC=G=_WdF_Nlz&AMN=59Bo~|eh5g|t?pRIFnGI<pvfOZuSbYLhKwcdFrIBSj15j{IFwzjO$WKj;3AFm?9RT7Q@*%!r2R#_uURoZmTVpZ+D3jBmJG%D`zX%&@U!BVboSUXyHxsvS<~lwU}0x*#mtfH4v&j%ss#=_6ujWe!W)hB05%0PDynZN-NCKj_*Bi-8K2T@Y+v+*fxC6lxD6XL0)b?EPlp>xpR89MI69@Ek^gaO=y8IePrMq*vnTEP0fI)=xW)h|;e-xMF<|6o*#Xnpd@B}|0SwV`X^>n9hkIWqL;iyx7g%Q*=^9cK#+J5s@<eMo-ToGW51&+XK3dzsNTYBeWB_FRwt49qQkVGky<%zTnt_Z;YIP-5utcGqr3{zxMKAHzLYa013sd6gi*{rJYd_0&iO1p!#|=f{fmv}w>)!q)(JLir%VznKAZh~H^48fFue@KKpbB#sf7Wq5i+?)7t$dFx5!6SP$kD$9pv2b+w1&-7moBUBJQ)Ynr^85Pf6!iUIGQ*RumI?dnQEyF!M3~l!kXh8w@lt3Tw@vxWZBj7O5i-bdQRZbX$t#~Rx}fRet;IzE$5B(1pV|>vwoX4<at!XO=Aa-PEdtRz)@l?6K(6I;Cy}ZAcbqKK42-by}>&+4OpPrVTZ+>?ZuoPPhOlyX1vdQ;p2u42^ZVpU2q|5d9*v6--cQ*F`FnTy}p(d=6O)_*?uf>^}p}YUXV;y3U4{;2!1jv9T-Z>McSW_oT72Tk&rVR0_rsquU$92hF2d}Bl0b)ABUmL8i{yPQ;;=MWJrG6|6Q?0sxLC_H#ZWwdoLJsBSnQ?F0}oovA|z6MwmaplLLW3!e4B$8%bNGy3Y$$B~k7PB^*WJ5IY0C+if^f(dNghxE5@&;dI8$lnESu$Czn|c%tFMUdaS_o`4k@@ga_0)4IBhuKs!8qCc}Oj<WBB5?-bQ<2;tQ)*uV^K1}A-M!Kw<UQ!&^%t$mu4^}c4r4pQA7!%R+ig#MJJ7$*pA=R_%&{P$Gq!&TjQ>Rt!+osGBM4)J+*H3!%FS?qrJ26P^GlU@En9~u#^r&z(S-sEKB<fKntv@GrjieRmk(FB~+++b52^i7+M>$g=8j~xZn)x5>;ME9|ml6Bx8jBYlko~;$x#Q)}-odSuIx0i@mK=TRqbmah2df)0h6vVnma-^n>>u`B=wjuXYd9D87toL(g=7~i9>VL8ES$;EZi5v>7zKl!N)(?kjdfSGI_eut3{5<db})=a{gw<P3FY^WK@w`_?YvU(+RP8|d~K##;~oWsykAT&3ng@2qvy*9(RGNY^>y8@^*6V;=RGo`!qQ4;OZHTpde4j4?|1h=FW+&%8U?>q`RV$y9)E~HcXomcUw&@5fKPUANFoY;!YPJNglcoU%PdfutqHx8;*U}K(cJ&aA5}v}FR@X-U$tSBCN9Y0Q4K2|Ho{B|7Hk!!!MP?VCVMUAo<U%g!5i9>2w$7BOEnEB-#Xk=(^;h1|A>TzmnmvXF$<T$vQr<%iW|R+dj3K@z;7}Y$KOxRZ?Ta=cAn7Ift80tzwTw2&jHztqAvmZozrJ22zKAfBS=xv1IYSj3~JeMZc!c$MTUizM~lXI?+volPYe`rW(SS6sMa3QI)Cr98zCTx=33-X+2)5Vsbs+|CvieTQ#r;Rbcb;!Y}hPQpJdU(G2tw+QYUkX;|P}8wVWujP#`>f5J}e?V*v3*@`@H6oP*lz!L#WP-r)ZX^C`|$@4M3p$MdZxTR(WY8<cs7HJZhyBX!wL)Fq16>OD=>ecM+<FsL*i$^t-fiGk_1F&1k{!`Oa;*7^w<e1FMntU?&<7U=6aDp;%52&INnziBTxQsw7#D8m8-*N1{vH`n+?t!bjdf+uQd*`EF5>5{yTK?$XOs1HkuIZ01w)PyQERhP*;c+1lIarr>=KO;(r$-w+J|MmwEoRcBlTw}#PB{O?X=HA4g(M(h(LW-k?I2{4KWzmKD%G7q-I&L#Z!c08@P!)~e@V!620yw*I<`)4><Juh^Lq&nMcUB`m>NALo4zqbUk4+mL-bg9Z_)L+$<=B_0rqF#E{HRy^YVm)Gj}h|O_{Gq;g=jB)o(QfyP)Z<T9VkuM_~Srnu^cg3d9=|ey_qd3FA&6St^y1wJ-7%ZD3yrJ2uicX=!Ls~(yfEuU5^-z2TE~9Q0kLJrf)0{$@P|LBkVZiU-v{Q*CpZ)vwA8;l&(JlN^wtx(sv0_N}&OM+Nz*|jHL2d`X^90w54%DeX=T3iZ2EZ_Pt64Y7o9~5x&;#Qv5(CEbMBQ#8~|x>M$uM{v?w*9C9MpAc0CC+H~=&D7sczY`?6K$fl$YQ%aE{k-QbC6=l>uQjyB}H1ozrtQ=}4^7tBf)nd2ATcatnvxc;r031-vWS~i?<a(M7A@FiWA=_Cg&bXjmSRnjbBcZe_wt1j^-}&`F{--2SC-GJ)#wQpmT34xKA}~6NZ-@qx$n}*;80Gfm=hV}xtg6czq`)eygQ@&Bfm`Sf5D-T`0G$72A?~T-f95T)W)k1J{IzW6(0_jf>D+_pph?G85j}yQ;8!O=qxg-RKu`uV4sX{vx&c{n!-O|Ghe4j#)S(`5fw{_6Nk$Gx?C6I=r24@&2@yeqOcR8me!-bZBYqxJ;Y_Ms=f81MB=_FxYyGJdx^r}eMd1dR`}NJA<?W5H1?uHLrwer@^Cimo9$O%1ghgRMtJtTr*R+p6nRtfE0!mAmGujWje?&y%4@d14<QX;e&59o>&C4t0hhHhVxd7vdP1i?;Wwk@h8?j&Dx{RRMJ0%7Vo&D3ald3p!P7*h%QIIg0<K^5Iny8uc)(5g(dD2GO3!~W_T!?&=q$t%O2*aXA=vjk?y>%MNz;?(v*<pgQr$<z?NeOKmpAO*{ffh}24+$*_(VecIYf=$O{-1DHmQ1p_BB*0QW<bgzmWlTT0WZFrC5~%u&O@7x%uXTwAIrA>MlCbfRXGl9gB@Q)49|Tp#P^$9nua8{9bTfzuuIE~@+_Q{j7rv2Qe!9SL_+LxYlZO^q|61_<~PLduZ5GM+f&}tract|2H;F0TigO4Sv98MO?uLs*2n6crvl>tmsCRlPTwc)3<HhmHq2p*K`tdw(L%_<=SH1GR!Ej_r)K^r$W+Y#MH-A{IsfP%!TUGOvi}+}mVtcYphMVjdUGCbSqlA{7<dQCZ7LUWIOl8eRC+{9A~9BcJ{63Ju|R410xSPfR!fyD##w&COCEyHAS3)@0hd4<DWWQ#+kBuCfQ^?UE9BxJ{Q7w&EqnL9ob|TsI<@3*WLui7{mH~dk|1=^(lJr)CuXoUCPG(=aX2qUmYgy`<aU?EuD@0lo)o^#BIP(?EcKLZHS#W?+gGezg@`=o*tr*CU`Nj}5w*>F^r?;ZaX`sk1VxLm!?f_!yfMoWzIwzffXo-nume#N&V)|kM;|1qE8B^_UG&ZQC@cT$yhC(aZV&w?1XHcHh_+T^+b2<tJMe0-=@=w%Zg)JldH(052TO5Mf2EDCPJ7`H9k<HcDWEjcGAYN?4V$ZQH#oU=^~O9+kgP`|N|=kVA-*U#QG4-{XII&S7IZYqq->>}(Po}0QE(z9m5GcRxb#gD1uvo@0<<wi6@a8TZcN}h1G2e3Yz9D56R7pR(*xyaK(>WIul|ztaL{p)II+qM$EBTS=pcwX6mNCjm``=k15NikL;v4cZpRU3jq%sE8vWqH^i=^=c92+A4hWL<JGd)j;9*ecP1nt=<QPwhp}606(#ZjmA|oRkLWxjh+j(-8FmMVe`6!RO-EbE3AYQ}}vbYw}?q=y%1@-5%j1bd^V5>VHDfCIZ%0Njg&gfEGvqt?kr$>2|2YzG{@+*&k7mf5IcHz1(XIiZExGy1=whlao#cXZ&?^V4#Z)*?ISh?Vc#{0lzB;VCp5ph>;WY(}7e|+>=di4S9PtEK-B(Ns6@=)633EVDZT~_ryitGY2?%zC$4BgN#AoK2H-znV5j?>;28AQNL!5-i^SL0qzbHqX|1%aM;B`Vken3*@i1mSMd&nlQ(ZuNF97`*Z9p3&j`z;_g4Yth>K{mkCS{3MZ*LxJNaodmWKF*|9Fda~5l-@QLymM$3ljLCHA9DNA%-d^IP^O~P$zb>5AP)j(;)ub)Up2Z5BfMy7|6yq1PaVc`Dx8m#&18!wjqq(ZhiyETvyw~fk1o@v((LH?8G4AU8O|8x0d#z&~!U*l1y-KY*N_soq>k|wRUD5dN9zlCAxy<lhA{sH-8<Os}Kt652Lv6;i0)ZAd0I_K>LZ0>R64&;4dUh>7oCmo;h}ort4wSmr9S2U3oa!Zbxzn}q3cLV{poQsp&PlL&LW0fmm_?Q~X+T)pAGkVksm<y~YmE`lK@$#jLC5+Ex_l1+jcNTc3`C2m#GXxJHRLG9O8!_{W{FdJjVX^^feWnhU<nv^hBYf+@s}Z~A_ZNEU6z3}S@X>D=6nxvbA{-M6evqm&ne{0R}={tGb#OBa@UWz!aQE(KtFg-vUNUto!y+w5pnJa*EgTy)DBp~Z;QRW;lh$H>!^$69v8fss)V`6R8-I4!%FGZPbeQVU1Ovm(IdP7<usgt4{_JB03?=K6Gx0X>|sM9i*3P1{y=sl#n8tGl^hofFT1Q8-Wgs1%<wF<CRGEC4eaBvu>N^-M5{ma??~ty)YmvEZM9^(F4th2)i7)<v-&<-lOzK|NOnYI<cs#P>mGbty2BVT$)qTW#`c}o)W}NQ);X>-MSOxLTO8#?Dn20K)8J^qW=zoo>9HbuX58{eg}9Us(I4rlWX+Ze59>JYAWC51mPGDGdk#qSLT-~;6}0hJO-}Di#P9oA$gM}`Xygh+atGd2ta9aX2S?Bipezm^ye%_Sw0Ua79|uU?PT&Ys+YT&YhNx>Ek!PFtXfH#MwLIR=UG9wc;#rdTMJ2W9bJDnkMq=^qDb$4;qDk(5a#M1yKhtRH;}nS?VrC7@u*p7~C(bGIb|!*!q<N7j2FbdXiL(4V5doT0wbgx=vD_B3Bb6#saUw}=`?&#OZ`Iw?lKtqcqVgv4DCLxw*?=V|uh~)q10@X&k*PEwqCLdv{@KW@K^;*ASzeaw1DRKET6EyUqkbdD6(I)(2@^T|z9fk`uF*-U>g@aZXwjc6&M&KF>~olE192@G*2iuvKfR8Zw^kzNT%<n#Z)o|;sYkTk<I_s4HUxL(xEm^1_+%+Vg%Y#OTsh>Br4?hxiN&1DX>-blTVXeHQdriLd3+OCMaaO^K@MfdO-D%$6dDlsiEPFib9!VnU^e#vaB~*g2Z*u4zt%u}<&?9gbsWW8JQEvZcA+*U>%(zhk`>qbvugy(1Csn@gfpruKVe#2B5~vkjibffqI-t)ZmNp^Z-2@cA$;L}b>KhKTrI<SK<vIGH}gw4NrN49WwkeUB;hDCvj91_OMT1UA>M>D*^P&t4B@PnZI?wN99Gvnr4sCgW(sv<#W;;h6UBQdMv0KKc^V%39VZz=>H-pA`XP`-*cj3U_YK{H1u0y05C7RU>6CIz>=VP1h04^cTWtm)JMpsOeK~4t)pIZ=+H0okbMKdS+jePN$Qzd7OqtW`r_fu&CH`O9z1eR|B#!v{_*`*-53*E#^cP`clpmYP|3WsQij=^1KO@BqcTd(<60HlWZj+*RroA-@3z<Ik57#f9T)Zy?u#!mXeGrljG=52ArgSKW2`eF(8m=%pB2g|nEkcr996H-^=N$7+sm!xR-jIKhcNf6MuG2vPc;9>edG}Q9=f#iI8XnxNt&>MwWmfe+oLX<&DY2*JYJEu)RJ1C+_!we#mlXqr82a4O3Dv^n5@qkxUZGy{sa2x}rMy*%%%GaCDE;lk2ZT3*0>93%=wu;Vgs)d4rX^L|-f`12k4J7!m{TNsKB>U|ILp2Txe=2Cx~ygmmzWH6`CK9Snj}AL?1(fS<u$THW&OIdw55YUivXC&`tKGBst6KkZNfmgg1D*IjG&EYm4{KT@~88$jWhA}X-lF+o;`EQPsd25vG6x`{reWbR0I=}POp^B{u>mEd^;QguzwSz*;oTC7V4=B^1BNgDO3{u3@F=d!9|DfqnqY|s$}Des8NH3#*^!ZmpEInXfm(C7N&m3D^SANaeOp4JP=-ox8>;wrh!9`^<43eQ0je|L7IaVJ5kWH1=27ZjvxW-Vq6D@BXFy!f+4cULzD$Bxj1SM<$u<?Id5h{2<%4}bhJ3&)H8<=lJl7jM%!Qb%X&dS-DP~TQ`mN$iC+ssGJBchu$<oPnOO1IQtA6QF=Nr(qHnn1s9*(|=M_5&r-dh3I^Uar*isAR@ipTu-^+u8YaJ>-@kOELkY5PF1^9ZK6q8`4gf%--B{XWGutmu?t!>c)5j_}Z1xP7EiXQN$*%qEhherJF3ls&c*7=uF6=M@agVokKl%Q{qG0(DL6NONTIZgoH?uL02+T)}BmG=fL>{1{*S$<+#a3?gqS8U(i<GJCJR#jWx7>VHOY8s-I$etEWT0m+);k{9E!C4a6YSqC?=X13H97=lb-U@Kd)5n2tl{@(jG{Vorcn5*^9!B1WK#>6)La>15<L^ff6fnFlw=PSd?}*+Hvtm#!!7dL$TKCMfKC-t-twwZaPD7j^e<mQvqR0_{#L>j4{3fZh)ezYQf)vD<{cl>8AIwvg9S9?3Hi2w22r!gC;sc(R7IU_jW8}_+aM}?gFa~{9GqM>W>=kui&e3$e8;HgAI7-`;6y$hCq@Az!?g2H2+2K5e4m>Ob_wth_nxni&`^5dR3d;}mQ^kqkyirPyoF2jR*8dxgU^{Uv>@TA3;7qN~`DI;uVj+lw_?mXjoQ<(M8qKUpQIQR0r&RCb>@|v{sOfZWXp!)r#>R@#LyH&Vks;7$L~x>AyirEbS9v;v?yny~fJ}NgmSqI&O*o@PP-<v>*0%?`Eg7_)2FfVqdO5|&MGcX2CB*;P*1cGj@;qnW!9ugc#ftzQ*-rVmW&sFc+H?+trpbsO=SezoDSZlO6~Jk<C9ozx{$n(2!!`8YGw<g?a8_g4ZVN!pCCnWp_$>kfRerM#G0XF<rqXXI)Jt~nS2#msCL|kqP(670?B!@n(R2x^s&c?!A*cteC^~z=z=B@`5wD0E9MrE<lsUXt=mVV(iExA)CY8fh-;sX7nU_USF@vu~x4xQ9yV!i%)gKte6Mq`Ol5jx*C+D_|j_OuPMWyAcfHpt{aF?xe8jNTN!X%Sq8TZQYL)W`{N3V_Fq9hJzecFsMaOXQW$%;$z$tKAm1~)qbB<wC>igBAcD{jSd2K;G0;5lkf*5s`$dsXl2GCcXd`n-+FhPtIibPtR|>tJw<tZmhxYToFZJ|#`XgWww>xurik7%Nye5aT%eD;C3eD%&`o$01b;32<7$z8-7eK)07?h7Dm#W`uT6qX$`Oax&f{Gp5Sb#B25=a_n~-&t({EiH$WsmGjkjV?mYOV)>G{3X~byk;<?#T)m&n7GT)V0|w}%?Q~^YQ}oWAw-s7y$xBn>f$_N%5H~9|lzNwG4FAijOH!7(%T(ewuav4FC-<D;w^dz^zr(hrN**K`lL?DJnYuVn&V@?{;|IEO0Xp@oV%@VnQ8{Xkt9uv4>wE`dxk#W($FvVRx|o4BM&UrbwBg1*BNwrE+WH6q7vkR1p{XlKxyf|got77mbW2|!ev&~^TSF1}!Fy0FkuMPGH__-tY@?Tplu}2pjw&xa*X<gzV@v|h8pT!>!j&~H#B5JuG|tL?N?eC%Ji7?-%K$P21}E*^)8;^6h^04`miKFsaxEDmIj$C~LW!qIbwuFu5~GBvT4C#^ey~utZp))Q9~B$OV|<{sb-@5#iv+&g;1bxg+C;C|Djxx_*n3Fzh)=%zT=?*eie!F{mzvnpe4yV>kt8GUPHN(3d1{@B%V1%&HPR>pSA0Kvmuk0CLoiWhr%pELI8Bsx=&Og;hfU^kg2Y;Tdp$T_m>kK`Im5nLc0W-{hK2{o(Vul-c0-Cq9wKf6h!O?!%aRF*@?5{{OywBeP-ag4t62%_tGa4KCL$e7Yswa7>_r$xhq5IDN!@dmP*EpSQm;b{GpQ!;!~oUVQmUy5Y%&gkJE)#aOuH3d^)F<@DIm@&`75_OAUxd%Zg@WdP6!^d+Ut@XvM$($*yhP8AoCZ5-e+ig!fau(2ZJ8PgXxU-+Q5pj<!&EA%{d0LT^z(Fa`~TpqtrE5`pmwWoXb$Q?cI#UXKEMjx|z@K4k7_ZU)#n6QTK4X5ie*fZEX<|tET4slpD9SG;7(b?(m`7=`8CIUO(eTPmwLBSgSIn9pq2@pex;Sf~bC*YXqhU4dd8K0S0mg@-!5@2$nE6Z-<V3kZpo;=TzNO%+lx5rsP@8=lqn#0gH8fK`FtV>G&GWR>E&uZY5M^Ul#j}p4`d72ZZOGZ-~<&J7#7%mELmF64G%xBFIsBjs=E=ZDV^%%%qpS8YsnAl6~s=2leJ59SwHmA5T6{P*Pyg@F1S_eL23-CIj{I6|J1<gGC)GBxis;weYXu>BN7Co1K7EDu1K2H4^t_wc%oSzm0bmL%O+BepP)tMY_!eXVQ7%B8|_81UpS!9b)po;k+IkGtTZI7J{?RC8Efwp$wW3rlMJ4l1~X@Rso%eS~|JP2x1y@NgJWNUnc4GO97~U2R3Xx?Y`sKiK*!D>v+Szg*sUJFI~>oRz`)pwTygl(c=xOiJWT**17ws9PL=SW5O^>c6R_)zJ#8kjr<846+pqed-<FZEq>p;O?CH+2gTJtE>s;#tOyn?$sg&vv&8viI&u%lqJ-SLoMb}G1~Ph3AY|V!*IEk#RV~yj{eHEAR~Mg73{tM`C(|YLwW>+a6sPNkW^6=;N4Sou_G+qy^~gZvDc-ec=NwM<M_v3<_Nb*sbxj_?4Aqg9-TTjh8LI-~I4s3!KKZE3^ju^)pc08SE1STsNOt);neiwf{XW#<)v49qZ|cMXX@jKD`!y8e$j+`38~#vYp`n;BBNg`19*j)+YaLZ{FZYt3s510Jcb-pI9v|--KNOM;0l}_{I;+EYg+snVG`)iX-PvJsHSgUU7B4;?7$rPg@J;9eb^KtO!U+PM5OBlTIErplt<4g+pK(U>U?eO-V)ab!?3e9^F6h2R_29t7NI?QiPnwP!LZ4l(6wX&<gjpp^$-G}}A_(jt#dq`q++zlVXJ`&NLs|hvR3H<uA$|!oX`Eg9&3^lHpJ+|cHQtJ=NpAXka>Zfbw12#??U)Fse6{Rh``^0$iXh@iH|C(gvXlB=d<q5L{C5LCPR89%OI{r$gZ7`;ydzxu^zWwxUrxjd8lxtKIebE8lR6{bXExB!EP&ov$StPX_~E7HGnX@I5lbpc{o0Canpj=!C>9{R6rZ5|XzGEo#1>PP_gBF||Gf26af1*#zY*K3bNYAR+J4CaE!c=~!<nGgBvUe=f3<c?A;7K9IBFt$d_%+sbmy~C<$)<uwgcW8T((Pf@#-_*LHbqgZ|fA+kf<^jo77C(N6g7@#?anHfCvD$*4_hWbZYC8*}%>aE2C0uGE_WF_9<qDUUW(26)r@sOv*=FzASP4<ASsUZ6AtO@DE|60%U&JhJn(Zq}aD3w^S|+hJtNIRGG*=iBfW?GFL{@%R8dc=9>9kX)O)gRXa#&hA^w2*evn^f)-IGj&o1pKwusSCLANYucZ5q=dI=&-p>O`$Dn!skYc18>yB3)@Xp*j5u3e)@&;M-P?1r^w}S{!l^M8#^syca68m~$@UWue6~u^9tg#oMg+%cVVumRgtP{c+Lv<#C7)jLSdRrL|`uQLL#Q(E{WLU}uPew^=E(~E8{JC>l^%P1*2_uSoG~|ig+4q1Ncz<P`H53q?MG-@PNW)yZ8JZa~uPzTOMa7nkNErX@WofzUDRm}BmnU0VI5KLo{&Z06MJf&<%Maca2@KEBp(28ICF6L4qQ@p4=4dp_sL5MK1yovlw!itv8M<8ZNW#T*yZS8rg~Ly?8FJCwbYb;GZogh4s1p_bgzTGyn;j*Z-sL|WZ>}+7!gnab1k5ZFV>@G+>V{c5^}v-CXH9!DST7ZSx7-3VP_kr0wtdov2!+TZcEf_l=B7(2hmF6Pq*hSoVZRLDDPJ+*?C7zNTJiVQzbYRRd!Ipi6h<{?dIt|d=fj43e`b7UhxX7iY(aR9?!~8xP?lwkN$-Z_&+>;qx~xeZ%+o4HVTZUpo4HgRo0;_2AhhLQXji5v<}<G+I9CJS!Q#3|p#v?2akYPyVKkx4{nyl`b<gsQ+bnWQnyf%9qGJA!9{{1ho;qK~it#<Za}hN`U)mu+Igw<_6?#wFEa22FoGdFDe@{wAAt67IW++H$Gy5EWqG^PhnknOT`Gb7d72QMW0C_5GKO%eW{?FQAbw)lYxhPm;Ie6+;DHpjXNgc@VHy^42=N~UGX_^qY$_tCW1QZ02klCsdQ%^ywmVVnmI|JF|>lUA4qCyL%BfohV%V&peina5SjPcJWUo*S*%1wP`&`$$)-#>o2A1x=S{Lm%8U5PYD@p#0rfVjDbUa&G`BK(|9xS2Uc&v-*&q6b%Fe~qrckK+#bwBdQfcd~neyX2W`t1L1iw5w3tP-sJa)n0BzXBO9a11U)PWiuI+IGQSfY6EDiwpRXxIV6I_PRE)=4J(}c1~)k#$Z52#S*u<Lw60^tAzp@Dj{X46AEHUZfn}toUMSos-mg&iFB_wDr|j7&Z~$5n>E@FEInH5tMezn(kRP~ld^~o17|Z=+O_Ss&J;1V`<NQ_T|HZ=5H&A4Gvh`$(J`rw_ob&3TQNf1`Q2fj4!95lbvDGiK*r!O;u7>Ur&2?<!>FvHq-E>r&pmXOIex)p9?i&<5v8`7}3N`%Fwh+Yj;(*^pAcB6j*{cY|#m9KJC$5}|$&6tI;QK&o(3sG5B2zJ1Nv?-BBA(#?Ho&TA?n{%D6<{|T7WA^-VBo%luKo-GDHCrN8s$V$3f8v^Zi^|qOp-?HyP6CAbV5nWrU1{irZ7O8;WLzC0GpV893I*>V8v5@NlWuMS}q6Ag}-v|!Htf+U;j3a!Vh-9#>Rv|9{@jn{7sN)cqdu)6urX|H*>w=y*XWMm{yM70JCUppk@zN51Xm*I6lmZ0f&=0m14dM8)Yp{+fh(ITIOpaLJ^jOA~rVcgDYPT;vR&v;3H#X$9uJoLvFzdhW+J6!l)s~v2!UIatuI%6_3z9ksF)*N#YwobEl!~<PbB8)+Mi3Z6PoKt&R5dkTOSPXW)7p^DDB$^XT2N(L!jI#&%Cr3XV_pf5iZ0@P+_MCcG=&RJBx^Ay<JX?7uMWiIe-SPDnq<{U=6no~q*;;eT>Z+;d}1<bTqORje35av9{{xSaS9z$NJM^cOSm=WR<WB;<A>P-QrT(UH*W^~XHvfqHtc`3DzCMKl>SYJ`tRXej>CwgLYx8<o_7*jfinUl4D%M*_#PAK9FNmxTg6%>dQ{R=o!>qY_XMP}*9ZF?R%TUsmf#$UzfX>16GNAWH-0GE7+l$crdLFKnLSlU6)d2oh?A5tE|oJyS4*gG~LaH`I&H&TJ=tE3|0p_R#zn>+{3RO*<fF#{7uOZAJ*}A2mLBvYxy`nWRM+JdCWjU*f8ux?~kpi5iUbkQxZs^ca#G%r}Eu7~H*(GyO9(94}lG#1e!leBPtTg}MC$(lp2VXiVJ9#E6t_3}G^lO#=FSNe+@=Il2)dMrwg2`qH3qx?UDfr!D=Pd)Z8S*=m-k!{w^?DbMAavlW_gm)|ME4$gVC{>ww?|MtoC4PqP~;zwX>Nk*y<0>}x3^p~_PyiYT;HnB^7(}sai0cNj*Xdh&Z_iKegGqzJ)aZgz_X(ACI;ie)~YN{h?AT3PuaobJ@aH}26w}NS9ut007?PI_7B(wv)SC;wzle-K<0;<KqN=1$ubhTxMgeFyVf1-E^c5zATAnaykC0craYFI#Wc+ys&(Bmg)>_{GSog9qBE<h41?m>~1D6pTcO=beqO?9PcEQ^oa%mw@OIM-|0;5hvdnL-pWDTzVA{8=;@T%8ccJ{&_%D$_+XASGD8l)^K?7z<kqlcEPA$@oxK1cXh+t=fhy`UKiL1z@D}8v2|tj<iRJJ!GHlj1&F%&h{G0oV^23(U1ykWXac_$;c$>bxMWeY(lll0&)be2wra6VVR~<>}bzz0<BsUBjr%UDu4yuFgplOQZ4f26WUYWjK@?l%1|myY_$c(rK?6gOd+qm&aVA`%<JyCs2_T;7dJPTclAVAi{U71Sa_h=Hn+tdH&TiaCilQC?%91fHYkwd2nWfbAIibsBC^>2e6X6uJQ*2_Hxln3HU>f#K=6fv=M~yfuG1DnKJy6}C=|hj#<vyu7bfzPu#3%uvb3yV1bY3&We6Dkj3Gy@y!3FjzR%_mYr2G0<)|=J18$0(>DeY<jm_#UD^EF1qNOJSrWrz!3wgZf8M6`k8XLMF$8PCC9te(HNr4rsb;F-vF)aow>G!9TI{05Y#H9S~ULL1E226UFjdA~HRC-E}J%20Up)uU0FN~=2HmLU8UrkVwgdcuR8@nlX)-68oqTkpQ(Bl3R@4E?cxRh;YgDZVTS3R5@ZFsb>IJFQv${X!d^^OQSJzoQWDWnTUDFZ+Pl$eMI<4?t^8yqf(uy**s?6^=nD+T1XSXywAXU#pb{AESECTkrjrL1ETZi%cIO~}4wt+=T0MihY4Bj7JR`B4W^gsNx5_qLH*mU8n}Fak3|x`m{Ae!zjDelS7Qo4cTf0yPW1A|l5rV^44LU<-T$*J&h$KHYBw3`8~IYkEdNf?9o;PibZC4MoPHFK8wv>+~uZchrEk(vZ2UQfXFCE$2HG0p3xOQ}9WVbY^i3HUzJiS((Y1*%~iZc)DHs&jLPDpa^xUM;`xZ?d8zIYK|Hq!ruZ#K)(c_6Ymwq`lkhwD4+pdw31~lTEgMMXL=D-`XEx=&`#xq7&iW#HYNZN4$WLZjb)ab>yte_GXCIR)(aBLBiPVqzz;Ai7;Z(b56_ha?x+kr$oe@ou4=w8e*a}%n{kI!0-$!6{*02PkXEMshoaL`WMK`tRlWZ?JlYBGSy409R%cN<=9hwNp%7D^rRcsHRkv%hUkHTNR{X@P+X}}BXPwX7N|SH#mSu~NR{+!go=2kNUfYF;V>BES(&h-TAC&HOgHipLlKL~D^Ok{0s|HL1OcCv*BEvEX1H@XfhQ^ODqS9Ub4mMX2dx`^T)MI4GV1bftK~jC4vNoP*j!5e)ac|v0mx;y59hmQ3UvaTqzsr4z+(A?T5D1M604)He-VMQf@+23zLBE|nVnGE9MV{f9JH-X^zAtwenCmR^1tej7&t-iyU0?TgU7*@a+hw-T5fJsoBXKk1l&Rc_qbNPr^09T6QH9U38;$VH5W>-C3#F8&GjU5gEM%}M4s#0>BESRGM=VlZ@!U!?kCJV7V29$;$n;OtvJ?Q2m4h>1B4+|!aMoR|BH2RrjBgn)jXCWsIvKDBWXUR%7#dqE>UQ|p@HL+Gh!_IQ0tXsMSSy8w3Z8++!9`%K5Vf@hOsJIpS+G@CTZEGyngD=&1bCzCz3oK1r&jAZGzkc=$gtGCr510G!)VKdponIR4^n?6D+T4c?I#UW_d9S2lHy(llGRgSD-?UR=24&$N+vfulei<mlfe@;fLZ^mYKF73z2L!8Xl*T1WD-hHD0t@aIT=<V(l&_8Aopap1#`!D`1MsuYPB5(`sZNsnFE?`yqwI88)r!qobzi4hV(s~!ARVcu4z_TSn(fggw=3i&zcgfWs7T0Z^b1A&U;>)mUjc4L}eLI9)z+fV@-g35Vb~~O$r|baV?G6dk_N1Dz50wK~<z?W81p9#IK;WwSfd8jvkb%@GFd?C=%HWoJDHIL8#kXG#N%vPk|s-ybT}zU{*WK9Bh9C;qr|5QLczE8he0%+UVG?poc>nOc-$cVWD+7C+inK6wwsD-$@slQcCQ0Wy1X_APNhaNm6~;#KUF$0@+)T*#HTiP{9L&T2|FVn**24b5VTh?HbX(v_nSsQ=)mE&SX~{J!)S|)mkXxPkM0hzp`$jQ`HqmxIp#pr+fX!BShDd<OQzj3Z-cOq7<$;ex$)nWcC4t@SbtgimIjNK)wt0PmA2jQj^oL;~Y0V6+3MBB+<D72)Om%NQ6Ach?j9!OC*=^7axL^6;UmQ8i1;SDN+$f#Zsr?$NMQD6BDDfY$~<uV^M@Ui0aZR8O{O(4<4#UoE`E|o`1MGBEN81MKsgvfr%C4AFOFVXJg&=x>JhQaT-7v`z?R^jY>W@uFa_S-)5`FhM*U)p}aCNCbHpS6+?cl+M-<{j$xD(&sy55HhV%TM7I!i`QztS`-6kTMZhtASzZNuqOJV7iO%a(p*`kFANQL>*V7@!p?++~7`Zp_l(B~3xMjE_K8?kQB>!*%>`6=qM!RG1fY|W>Z04JVH{}0VA&O26UMlxc1cSH>u6{u@L`CFq-{Thj3bdf}(XC(V1Hg2%+xSp1`fN%0b%Tw&sQWOG9Da0?`^Sd6S@pMU<j5qy-j}FNv_=x3K`>V{wFN3(f}~aY#l!m`u*&U?NXqs``pu$jp-HH92j`EcNaxsLDgIxjA-SYIdnh1~8e<eu87q6NB`XgZg6aDP@y8Bb_gEzYY+_H~v_g4Rh-h}QWhPjO26aKD=U%Db<gfWchs=aj2_qpT)Y1K<&^7$>O(zcq{4m97Ra`!aihurZf|N~vz9ZuYbyfKhWn3YM4c!xKZT6OmocM*Y`ih8H7+NZzQHZ#V8pSgwTUuR^M1N|mz~|Tst~rL%A=Vs*cnG)K&IaC%7Lj!kWlG*)uwol~1NJHga#LMZEs&{<k(l*S0G_x!Q7;3mZi40z#MlR7khl`7i)$RYqG3W0zFrl;if~6a4hVr7>}nqM<mzQYuIf7)b_7WdBs5bGU#;K)E9d!2iT~=?Te((Hpd_>+CM+J<6D#QCE-nYj!$DbB_S`1r`HG0c7R0msoFwb%LPS1v17QuM)7kVX_Fk#?J}|@xr&-#LSgLPc{|JG+nQQ+qE0scR@{mNJN&i)h+nDwN57fvl8EaNIFsc|d8A5w>i5&I<%4YjLaPAc-+t3@lsO|*1mia^NQV?jhEB3Wj)~VU+P!<}@h%o~-T#Mo`p|qV)<Rv$Y*N>1jHw!w&XGzY@lI`!XrawYKNTKd>gWzgSYE`-xW<me!Iw4r)n+~I$rGD`=Y?=68@~{6VX;%=Ugae?x1;4wtS`5h=1FO#eliLc1RC#Jdop(#oaq@G>%!I*TEt3W^W4>rW2(8B|;^zu&#pl@6d$y@Vn4aMHURulj8UACqE97W$@kgct7+L2=kXqPX32wOzc!P=9Rf9nuHF@kt8Z*1WTa8FQROaRdg9whlIc@hbe1(g56&oYCfhC08d1@MOAhJc`pSuwZiAbIhwI5*?^wX=W@WXMxB}o`Zc^VszII$y*4QB9-V34F&HLwGl3u-ofup`n8@I47L;Wqe?s<{fbc+=%5j@tfPKNXx<!n}t<%+SH!5YLvNsi<2xI93O_c4@w;d?Y<f=1Le`Hq;z3=-?k_N6XJx{6jQZ3P<M)IFnd0j4x3BB~GzDmqn~Sq!rz^!K9wei2kd&8sarhtpQZ1{IAGuUj&p69@w8MjmsEg9V+MR*a54IGoNe?rSe+t+vi5d@0F=D1>{K1(oWysui+RqL#<gfg@y1e(QHj)uQ>XNX^!8G!Ng#S7nG2VtfdGif5}nVRp6{fTG*tW<py?_^eKk=O>5yjp>jNMn1mb2N}OF0mS`Dk)Z-N$YO)bb&E}Wv3F4-<D>tBATW;h>i(;c(R9IV{b7JIko&l6S)rgzgjuhWG6kZ-#Ap5ZJV;K4%MjA_q<B|*sjg6Jr;q}K%(^2_IP#;AY%@-%SH#mGnq}@v_39@G`Ji6nm0K*`dlxN+5TB{u^{k@5oQ|ON2avq2Ipn`w+ePX!<<EC=4=UR!;Ew?X-re`?d%xV1kw>oWFQHE=RqjoWU<A4lwUwDZLC0rSgM`u@y!GuxUoKqyAn~AeWbakSkNT>)kHHmxhD~KwkBPSGAx=mAzkbIOAwk_3ndvQziq!_}oG9cI!qR5dm<r(Y^_uo0nQg%5RdUd0>h__OYg+#*G0Grh&2(+5yyD?j4|5p?IU3KzLCF#7?_uHk~{WNE)B;ZL;bl<K3``;eN?Smyej+QXcCNGYZn2Y_wXp^!Sqk)Ow@QK8LAxG=jbY&yMurF4LJ+FgF8AwwSTKL77IHQla(Wr6;$vWsi-yjN(B2?NeOR!mPlgH8nL?AdvmIk<(Ap6vqF_Zy%Md7d&P1F?nyc)*ubxcVtCN;gbc9eioBQ7a3F(3|%6%4RL^9&qfvg3Irb9vq%c-wFmU-~+(-siBxG=3N4nlFG+#jS>NfP>)A7YA(z7UyfM^eiM{>|dT$$^uZqd61m#{&SA=BIYisODYwv`#1;#^{c?i&Zv$Mk<o!Omc$9cm~P-`sK;IB)L76Pl7ZBee7BoK+Ci$nTMU+*Z+Z9A4n@-n?`+STnl(qs6e1bD7o<~Nv%O`xPe?>MFtGENlt%uA?9lpvb6THo9Wv&e)?zUUG9c(Iinnk%ZJ@ej%Kb_~y$SJLhsHgnprm3oVbKAK_gV(myl%czuIm@3wV2{zh=E)y=U~PLeGl;!cwiRMV_Mc_NN&XF589Rft*{qEsS<<lmeHdpR$+!h+@8dh25F5+;Kx-Mq=fULI&U04jZ_I2G77NOA6arR8vqN5?Q1ulVN$gac&ODk9_H;#XI$=g%ZhY3hm8H^U~)pk&q)uYm(hjA7@PQVwT!rykXxB$`%x{9)ar&q079()N&2@8b+};AQPy&8ABI-fEM!gT(?bwRn}tg(s7lJTBJE*{2N4)IuJs_2OyCc|MjJKaSq^_$mp3(_aKRN(v6~lsOky{S7T?fr(ButjX>(fjj2@P~I_Gi{6^Y^nSyTg}tMO)PBAmjB<QI$ij$;<a;0iyq3!XI880t=mtnm$au;^N}YlMfUbhYtve`=?kYQ?(~@K8{el^BXUgs43^<8i(PY2zx4D8j>}jVc!~%b#+6ma;8@Q0<c0DOS}-2|VpZz)G&N7w@m1tu7jFJxDgHM^qCQMtR`sjFbh0y4+9TN(G)eIYI-sY8Wj3@jAO!LnT<^2l2)&hJrinVoJyY#j<2Hp{M>ZO@4_<H?G>k(|M*_qT(ekSss28P%(joR%-c@VNh}Ne>_??Ul$T%Gz+_wQC#F`-7pH7`huTWbh|jEVYY!%3D5bX##PM-kD(ubtb1hf;umAq)g-xV9*UNO9W@#!a%rl$wNkFKG%*C`gyek);Q@CAKUdmMsIIeo@Q&J=sA#dZ5DIVP=&kP-A25MD#k)!b&?8e8M!UdaRgDa;nTy{u@r$k2jA?dhsPu*`&~(LrnX<meWYH917z#l^&{5edBA3vvDBp9a;X!amZLs2FIT<W1J=8E^rSZgEW5XYMV=*QN^c0`j7%v)VqQPdPT-2GUO_pqav^r8>qr~u?qmS@?faN%zoj+4XC>&3)RwWh@WcI_YsvH8lTl{eS+m@vqmDpnfREKA@4^8bVHG;^a^s5Pf<pmB-$5z;Iap-aiv2y?ogNr+e(ilZfG()aA*mQ4_G38?S2(YI*0I4erUL_W7`tTjeY$&wxHJ_!p9J>cz=kKb+oR;JL%JB^&wlA_QW$)e9XUcNJGi-%<Qm;i@1hF&Ig%OD919lYM!65PQ=9;D_>6f+S&qdxi=q(%Eb%Y22-jKvVin5M(I!C`2)UUjx!VGoJ{pgZPhV_?Cb=Y!5MQg@TO#znj$@8cFWu*p(z93j=#*lSpEL{zDh7`CEN%Rj3_R6ej3rpB!a<)F|?hiZ_yJppQkf`^^3NP<(JLI@=nqyu~aEPu%Gq}Viv89L7G?HM_6DQF^2=(w8djP^@{7Sd(HM7w0!kR!BVhxFnRaTQeYu<Q5j=>kSMiITc353Bw38%scyIx%IQE9<P8XVCq!4{zh3AW(3pMUR?G75OrZjBcU<H21UslsT_U7*e_6iD&nlfaBM3`!WO&pN0<V#b==^zf|^M)0eJn6B$KA$&&%5xkv)EMi=iIRG1uTKFl3T8W>9FRn+bfTm2~C!O)zwNx#|4q~M>WUq)OQqkvcVVRV#mK~Pn7CU3Q4Cz<%XGq)I_8@ApJ2WeYx=vn7sqp>da-xb@70mv$Pm;Z6K{R1veFD_GG-#KA;1vTpLZ-%=P#*DI^--B=V(x9EsbTPhBD<5y-i(1Y$AEurVP@CIcJA4Tf8iz@q?kBV{sLbDB`XTOj#G2hetUv)5%XJyG6e(`UUh)09HGE5!EGP%1qBrme2IhiSf&d>D%Xn*FNY6`5Gq0;I4p5M`fWIk?u^0KOmFG_^pdb<-Eo;PdMIDBQEycXbW1MnLWAUp74Q9#)@D!CnL}BL%}<$@Lc!b|sS_APY?;?YV=u}(i{KWt?^TTs(w#dyg?H78*dB7JfJV~UcmF?X;@C^01O>?<T282CH%grzdR-Gb+y5+Dy~wC~Dgs4E7HD8QVba2W$l;DL@QVCb78dq`aE<p@H#QS%O(?Y5(5Jc!4-e{DM`expgJ4)H<Lu7Tr={M!-&xh+389_qsg1<<<}-83Cq@;7XKQoNiu4q+n;$eWza<@U?xT;c6hIvN_CS8=Cow|YbM_>qX-@A*5&;Pf^(;125Bo+PAy4uySC}XyQAgPkUP|(P%!H;xyhW@*gg&^#0Rk*0<zGJEpNvD4)P3xv5qi%xkt2jg2nCnYb59pTk+LsnSSL8@yeA#2Y%-M;x&OB;UYBq{*yJUT^K4^740VN3p<eS`XD8g@F+QoNSo%luoTj2r{)Z@6)ap)Pk@;)>l12X|&1ci;w8;$PM1gAoN2aG>iq9@v*>mA2D*2-j7bzX41Qo2GUs<R!rd_uao{Q6)uA!gS_<dGVp&)cQ!$ry}5E6@`L}BqGH$W)CEzA(Oqk4YSq$TY@eHeq@HK11(jmN~qvHl$XG?n=HWsHz0FoGu(18&DSf`>kc>sSh~CG0n>rzMAUd!d&c1ls(pWhOHSm^KnO<gG)NEj_NPrvh^iRTRv%+(@dm*r9BbRc#(eFf2I-hX>YRd)$c@7<G$H*LWhGQSjW94@Q>w2mzRYIYZOej!+6aIP#xpG&ur`eI)whgr+ZPkLG~=e77qOY?3mH^*|LD5HAD&sbretDv?n!1BZ6x!>-MU*f#?6%0{&9l#fAF*_0zc-oo8jsLwpGFWBuPe(GSpVIrCB#$Kp^ivD}XY7MC8)2JqT>0@3_*8rpBB_iz3#_p?;#h%a>H%UPRnf;TB$4DYm`(~I`E~1k)ISRAm!Wu>;g^FU>M#_+Ta%gc<Rno-DkL#IyE>6sfyl76-NQL?Wn77m%CM0H)An-ErDT-kcv|hBjG?&Pw&VXCQc9DiD)62e_nD<{%0Xe<qJsW2$+!JvO$=KqWaZfYvH9QA=FV<<fZyC--qB6`EeUfrl#bE`6i6e?+s&*RKz<(e7^)O<^@;EYYVtzL?t7)qjmPBSV)-^BXN}bsIwuF1ZD2p=Cb%jc}p-%ydcF)Xuq!T2}J!9|F)gzfD&2}M`@=f@v*3d*GwR{5H5CU{0M~pf#(d0>}o3ngh5EtVQN+A-ZE5zOJI&T21?el8r51Zfzu38_5i|SOS`cbH2km1miM&zxn`L@JZw%hj5gb1WTD0&$B7Z|6kbhW19fPG<igsx;#@`F4T9Qkxd8pRhez$+zAffH*bF@&|a&(_lwO?pE!q8>zqyC7@w+$fOf^Cs`0hac*0uf<zyJj`pb$;T+!6nzK2jvyINJCCqnmeBXLs@mLVScTREGxWH?d*%%qQoM^z^Z;Ur8UB}Bd<>eqH7PuvIU9J*fJpz?{ck~ejbH){Nk0$CM~DE$gdRUxmqP@@ks`Tv#p5AycU1GRNoj8PES{O{$ZN-kD94dq`kIf)*Y~{7n^R)WuF7yjp^JR{nrd=4Z3nYl07t^o>NRL<fWrVbV!EA0JOux*IJN0+fqFFBV8zgYMMg%?eyb_aZlyoG^(f!2!}&Fi(z`Pt;O&tzk*yf`+?B^Z%+-kRi;+TPHZvO+fQPf%@@YJRDKO6(M)F<{=@M~tf1lEx1mgAPxZM-5L-dF$TfiaffS*}`$vRZ-n6e1}e=G8T#_ptXplf{yw%W1FjN4`!^j9Myx;W@*A`(>=;I1L@#G?(*NZwq?|JbOB0mKecSmf=Smk*KxfNyK-P~xMNwCdpY!B=D!CkD#vP<U<c++(vi+QA*OfQ3S0T0nsm_*r<TLcLZnl|>@S4rqTExm49&{E6pL)-ifF6IchR*dqNL$`&COw}dMeKnudv*{$7h9YW|O)P0lhz*`UKWwL;8QR`MY{*^57zKm)p`#)VO=*G{ChA72zUYiiVPJ`t5+m*7ZSc}{wvZ&o))&12Yj(n@x{L8$6GYN+K0TsSyof=9oDx0QyBHpeI)EI7F$+V(0183O5WLE*ouWjzdC>(fX#l!J{&*agCQGypz3wA>k=9%*E_(B_+d~=v`_p`zVZQr@8(#d%a&E-q_Oqo>LMk1$xT?8kl%Ft(b`7LMfBo^L#g!>^Y`w8wIrFG1`!rg9eOsd$9hkFOc5g0RQz}g)~Aqo=&f`TAGC6_C`DM8d9oN=wgtkrSeBkLM%g;Vr`<%_DgTN1Z}g-e*gdddMSuHBNrxuCc~BqAkH%6_>%hvf7i`^5u=p$)9%pv_Ij_HfESpX7}YJ~&M(g3pLn5I0!1Z8!au`mevqK1f{;;%s}kJyD3MkMaQ|J4!HjW~BLDY3}4)G`J`Ca~seaxYlg_zF%>r<(PMs*hhh&oiGq<w;T`})0EsDUV$@0Z=^lOOLL;v>m8JsHDjcQ_gJSmstFW&IzC)b7X4|jhQzV4b17$5z~4V~+HP_Nn260B|1d(EW||q?MQ7@l-C7MorkN%dbEU`GF5wXRn;QD{>0i3uh?VP&o(<9wf5STs+ALn2V*?%}c%jtcAI_!|S{u5tkY0ABwxOekfoSYI4u{vwD8Y~NB1If=q&sq^2CM+XV;yaeYt0V#sOf!|#_ErNtm?}Q2{4MjGvgN&@$B0-D5E}qiIKot>fG|c+YOJIMb+T+c^oEqKv@JLIc%Ol{R}pW0UnXJ1*9X!aNb`p%hHaDOoE{o;5CQ_M|*_!)jvLe8q2PaaE^gz?Ulz4kwRE`&CiglGo8q7Gbn)@aF{Zt5&*2h`jnS8)JEk>&+e4C!t7H)M=Ss1Av<jd{PzM3nT6r+pid!(2Ssvr&C?GJGY*MkmrI&4MYvR_QfqJu_YN?>j3Nizy+VdzS1+6_bDS*XY>@IW7PzO%p@RebfzOqpqAEs5VkGnUQA23_l#LU~lsHl^Em=hvm-(;TJ=Ho0RDpL9(0^2r5*XGUX=W$JWL1kg?Kq1vKQ4eg19v%!wJiy?K}4@B_7k5S6vRh^cdm~?M7&!H!x{;VlW-lGmxHyz`)PhCwo`&PgJ>L!wctlv1k~688dT^IK+y820{~z8P@$Pcgh+o4Ng7b}Rh0@x1jZM>5DT`$F|mO-jTkXEi1=fTN7-9SDWyy$EjOa;JxPEs9>NRf3;qBH0rUV><SPhQld>`*rLFajfXE3j2i5P$e|_;F24!S=$e$!<Md}UVPR~<8SSgO<LasH@mFR`V+Ez&3y#|pzQhS<OPUzG9+acXK^@30u6+tX2Dl#`as~L?^zaV9wRzjc=b5GwN2%cDBXOEA#6vsK5eyN)>V3*eB32<q7xNi?g9MqPYdQ;I!YmPa^E1uEg_+%i&7x?n>Y1~0di8PNK@;$D5ht@6MSF5X%nssQos1m^8l_I^7ZmQCZn`-OONKEaj<BKWHBd7S|_MQ0q=#1WMtrST_99brs27pg;<y6LPa?#_bjYc%3NJ7%z3gx{52&7HgYAZ)^0^LrGk^q{;P6&uE3_%vMjS+Wr@^BBs`T7Bxl1dg#invjNnPvU6!eBruEH*(OGY%UcJ1_g%%|V7U;{wN?j|`Eki>3tysq^a4qCzLeozE;s_Kd<s7X<yS!%JQMw|>hv!7%QIMs!P9>8yF-!y-iO{+h27VwZ=Z3bYftnbCm3j|yiT(}{gCkU510!fed1?S-KRj5@n6_YNa0+SGJ1*u(qt=+(oc4c>`xLk@FIg&MD$?zXpO7&%s{g?G9NTbNCU_(PB^Lf(OpVR)_4+rK8BJ0zlQ?=(?v<ep~CM@Ceiel=Y#M1(==N(T`!RXIOoo~X&Dm_cdqEf{$_si{u^)obxdwb%LDw)J+@$_Z<!1DpP;e*N9jy3POTziptBg3b3s%0GX`WNmjDn{nOY$al8%AVWbX7Xx87RIP27Ffl_M=T&z1>+A)bO<Ok>nAJ?rw}}CwEr_3vR%xHZHZ!zOj?%u<R~q=-6d&yG<A{*ST7|mFqNL=-D;XHRow2T_=Xczf>6|Z_6^*wGs^r{*u6^!%YS=}jFs1H(otymkRv5*oopsyjq}*D84BJ-D#huK_F9^=&oGHie(n=;LG67H|8i;z66x4^3f_fB`*Nr&#0KH<Abx{`Q1o;m8pn*TAm_ZBwr8M24kJBClsTS{Z$>&PLf^q4|%~12m8cIs_x&6HFLw(S-Vtorly5)JTR!Yl7HM{+r=^H5No|oSLZpuBqEBzApHb_#X_=-9~q)%dbkW+ap&trD+zCEB9L8XJI?Z6+P9N04wX)UISCnqR;!kWlKrBd=xE|W@<fEV{rL6{j<421C_tb8a1R8m|<L<r27z6X3@HVfrRSv}QMb#S0O00B%;9}Q~8)J~`T*ahEV^xhll(porrm%#Jh!ZH9s3kx@WtN%aaU*BBLSN?oKeIK(@bjCUdyOOjHQb`o8P>|-<cR&Q2%98^p+47Th+j`~CpZNZ+V{g-b8b6h$sKgovj{pLLAOH{&3WkKjp-?E3G7v^&eFQ;?l^7yPO@dZT3jvXV#1I1v2mrtU000005e7Vq{du;rnFvr?9cU`h|3p)LT|dl<i<>%W*V`jkNV)>q13=}8;}$%{9PxZPu8zzRDSu&1Bb$&l9%pi!pAj8#6sEKa9IwP!px1D=wcE)B0SDkZ?Cp9Io3Kwv@US6JQNqeT?ORkDFQp(1+@0iA8D1k8xsc1yDCwBmry#%WLQt51S@)T^;O|e8ar!%)NgjB#UQ2%*b!q9Ci`X_tpbx{s3zD5~a=_O5tqQ3G5ne^V+%JUv9SCo88P!7)kjI_@Vq6~P8z=L214c3O<D?>NlEN4oxvixrIfeH6{>9iB5vW%~6Mu<Pb^|;}Zkb+TmP$f}Z$722qo;Q-4lT~jc+hEE6ebSH!XzK+hIQdOHdA$ihDE5}+(m6|i@C@q<=5`P=`v6#jH`sRq+pVnb3ZjE;HrLAP$A8ydsrCB>p>kxkXO%)aJ*ZK#7nhxB`>{N>O3?|s6d~@I3R|HzThDVZ}O~r7*da1XA+&7YxPwyz_FB2!m;<&Zg~s-duDYdqpIk7Yd9P-^&^YXkDHr|X(&xfzbQ#~=(x8{p!?fE%{<COLMjA#tk$23tiavn9?ClF#8dj&Q<d?!&bPOk77G@h(oL>>$K=Li9M<*thW1I+k8YO3gmZHxm^Y|gErAqNPuKR>eG+lul}(-9C(lnqIs?w_v1C6hyD48w+nJ>`+y?6@ft&;_>P_y|S@jW2JQY*`*BSu)M{obIL>wWpdH)JmCzgM8+bx*lMim%ko=rdCrYVV<gn`LA4?I+>fImyCnHu`c?TC#9nx^N6FEgH?fAS6SK6{JGQ>ArurCnXbEbD^>1-t5cCwAr<C*S*;5!?a4_)lYW(0VBYS5drQyO4B(cl9d}seKJy=1vV(_zn;|txRaYDts!AUR{CGN<FH8KBwZO8$ooum`5%u!wBO;kf2)>?r%jzB?Gk_#<>Ne=4*rH09I|UU$zVYMxdK<*MKnOS#}2|pW)y=xkDY=JB)lcs9dx+6FnJ&M<kr5tkSV!vCa%wsr9jbwnV+eFDonKXU6e?=nO?lSJ0sR4bd~4c#S=L5y_*H1OFn1^9o0>e36+O_j_C(OwfCYSXC06Y430Z7`hN&weJS|taGD#JcRB(ue2N5#diXP6v%*WLl~G7;SdB4b*q>gG`A5M^Mif^2^jTXC(qo(=Bz*yO+K=17Kj40-5ChztQp0`h0q{ggIYC@x17<&d^=2}H|?@lryn7nfxC$queE}d9i7KD-q1h>IL@M&ppD7E+$#1c)NEPJHCi>Nd(SVt#!njIN%@U70Y3n(A6^c?5cE4-FDT!^DxiRjX%L_Xi1H)76AQB$^Zv+(%#J>Pp=u=5VqME%L6H0AguwVKmJbSfI|s6)LYgGF=VL6}lxq(g!LRsyz%0ZH+-~%}8`+tN$iC)3A)roJeT)sN!hq~te088<)Xgf|y5~aF;()eAbwXnrUP8kfuWG@nEDML_0S6MDS&Mpuj1YlP3VH<Zz_o?WmPmmP>7@~Jr?jEY9f)`=8&Um?bdF=lm2m9?;xK&tnG_X=waY>mST`3P0!9L*HQuvK(THy30O-Cfz8>^vPWw#P&P2u1^}JpPv>O#1CYSW824ie|e_tGb@x4r14~>Bq?cn+TQ-U)AH(mzu`ZobgIT8~1_54EPf!6j;2c_D%Pzm(a&Qu@?R&iK@;o=21SkCCgOlCHv-e&$Ts>N4W#F<P94GG4L${R<tM=ls(s7kW34#r+kM7-OFR&I41f1qZryfDzkQqC>H@M0h_>#69*5JS3WdZWjdtcU#|hxLRSC6Qq$A{D9v2tmOR1=fMgNR*KQmJArJGwKox(CD_uW>7H1kz|go2f4z~cBlrAN3K)FegbLu3vovFK4}#KJqb-?Sp`RQ8^pqEe0KB|%AJRqFGuRr7HbWM6Nhw{2T8Mid?$~$`Ok?h0E9}wLE&KG`;by6gImQ|Kia_S^d1UT-Ff{1Pze3udPOa0NSgILcNt!TRR=Oxs&I7bfP72=HS-s-f<+*-rOj<Ggnm@;5#T<NckueGIoK7h2;ucA#G!D!(_O?Kha#WUpG-l9<b_?i22nB^uuwnoTZDV?y4NG`SjF4F5@eGCE##Xk%^D}JuIrfga`pdTagc?U3CGamsHg|y${{IRLds@ry{Us^kegK<ZLKFFK$^x$s@FFeUEIg=B4{@+TGr+ciS$Y4sW+l6^iHi8#fUuX7<tuO_u!tozY)v1A)+yszLdHb8l|z@i}ZEDNJTRRIM^tqS$d_9GsQOqTjY1i6Jf>$fDa@)<`IT?Py3_WM1#)HHjtacL^k^>TC}>VRv<HfIQu-(7)U^LelRL9e1b^P?<$DkdqDc`u)7Bhq$l3gmUTJ@V->)*{vv8}V6uxCTHh~7a=|0V3o&mul4~*yX<#lN#&J9m9+)hgl0LzFs+URwLRZAX?FQrkn41ptB+olq1_dXu84V3sORK|oLxC6Dw==E;?H|VtrXz(QS1Mc(>MHWLBUZwQ_56S(xa@Ytibrz;4{wwP%NzZVgKm;jp?!oYT*m}={Cqfe5Edlt^>y*sy7N%aJ;W(Zd=q#M8ylStyrd2K@i3nd;~gecU9xV769MT!61}0x66^W{f)<utaLN}V1lT@gQ~Y#4<~RiLhq%&-#L#zIa6w>Kb|MvQI_yeVltPx|u5LwRB1_&7COB9M(-wZc5Tf9{t0Mn_2D#iR0R1R4O*OM=AWmtnYag@`3~c8#TlT2&?<{NWL~B3{C5AKeD1vAAKF+yPHM5R=8c%O6$HD=e#F3*X<u5b8jU(-z=~eECbA)Ek0E+_ULZm*;rBI1kWmou5*|BHl*yfQVn8+=0tg;i6xu%~4A>W)1SS0vhp?Dn?WSlS-n2)l|PZ&PUG&T3tk=G|-3@Sv+r8Gy;W|nSASPUcfdTBL9fTzJIV1(UaZ=}4s?TaiDv`k9`cs_)~h3ZgNF^8EH!=HO_Z5?K~0t7Q6`urzV098t2^C3upcXWvY%vsV#J6_oC!zr`16ApQQE100tQ@$qa^=|e+_(5r>mohJ58h{U;r&B=Fw<w5-T67T3Na)PK3qdmgj@YZ9?||K%{Q(SJS?Yl#xI`G_?xZ+)Wb8@lwdM_X9Q#09UFo+F(S|#`N#g#I2nAn|v!AJE){0fS6X>Lv8Ap0mC#kW>n*YkC2Fukz;2P$TG47}?7KKiHNw!!?h>lf_HRjyfE?t}*K2$WXxHYddj{)1jN+#bzcZga`2A2vv@bC~-42Ll4%4G|Miq=1=m~C|Y4&(3ke8%iztV0p;a_<q4P=M0g$JVV;sdIa@jD=NcbZXf<n}Bolb9vMo5BbGJcxhAZcnXffD?WLT`de&DLx(cvzga<Ee|=?#(Nm;2xIBOX0<?1h2l)E4m!B;b4kk-Mj}LibEkap{c&aHXLW3ExE1A-*)tZ4+#96gl#UkHq0@In-gSJNorkRMP*q9S44rQUkzZnk-P!F?F(-`~m3Y3QcewK1tdv%7ghLoZzLXnV!Mn-g-vJJlI4;7-vhUsy&A<w))W;y~$c822nQnh|<-F$FoG(f(w@pMW8EpZK-AMTc2Ae%8sLt*$P=$6RP5d4W?5LDX;L3T5RU}ApC=fAw8T}|B>p$H>}Nr%}_gRXQq*%;}Jo8TAXcu&=t+ttUkcptU~zHQXzFrnd$=1=f<^ksAr_O)w`%DaK#bh39oKQOu!E_7|8qv6HQ-(<2%bc!Ht`M{18H%0XM-9iqlS?PL!BQp2F>xfcWa9a&G6)3UcteVw?jQWuK-K1wiXkyl1VTCi3=u{fTpx7zlA_NEgBs)(32;U94te4ktizJH3TA(#XPk*22QuGFMK|ix$PLm&HGHfkbX6!XH2dQ^XwduoA*wPfUH_ah3kb&zjS&PJR^^qTK!rTis<Q@eYQYG%qRVFJ5oa=w;5Pxa+aiYH9TXte$q?cyIO_8usY%)Yq2WJLzu;3V5jh-gVxwj21D7hBEZe<eYl>&RsvVw<2p6gB3*gouEROgcILm6^#N}&-dLIUqFfQM7_PVP|zxqvMKZWyT(Y1qmL@B2vyVZKeck)Y#qaE4iIvWOq07U4$PwM=rSrA_5ooEqmlp@BM>1n5Z!V&+FkUUlsSov|A@4x3GaGyA-4zbix&LoC4j*A!ay3b~lV1;8@(n?OegRzS8i?0Z}0<{bEBrz;}rX1iG7wbgOke<o<172!;o#gG`}>DaOkIBa8!MlFODR6nO&9?8uk^$~r%Onp<%<L-SwoQmy(Af27%;AAa|HmqL<3d=}!Y%%=oyEiSR*`+rs`2Db#Q)VjLjO({EKMP#X*@Zrzn+b@=GXSCjM<1<DYkx3di{AcR${v<QXK9_yIX36zxjxfog)FA(0RfHT3wk|w7cB<o3s@R|M~9ETHyu_KsrJ3Y#895+JO|)e2nqG$cfH)^#VwmX5GX2TA)Xi(Ado@rkDuL^L#F;>Kh_9m;@fcwh|SOKUH3aamX`5S7V@~{t`PO9$tG|TlU4C~<}G0*@geH9V@%G6VvpxeGOPz|Zr~v@=q}A&u{DfcnNwD`4<p7bLD`*4uzJS|fTj?7(>?R<vZ!l@vq)bRCW;=a&GPbnLJJekLiKx*K2#B#8~xQD#Y5$)z>9K3ARUlp*_6JP8CQ}b?;imf?i8wG3^@_(No>$tjwl6s<%K#ZLL`wJ<IAvjVelH6-E=5-4ILwbCOx^6>CDa7bh~r4brg@V72eD|zZEZQ2%VUb*m4{Z#2YeZZMQX;-bCRK`61tAEpg6axcQz1PE=v7*r^_52rTxn$f@fib8tx7Wm7e+ge=WuFiJx;0rh&e(bYl)BOBU*k_(0NMEOZuO(NH5Xg_R1*q88m1I8Z@z^gFo?d;W7V%r*WfXX2s%#?=k^o0h`11zc}NCEAUTR#!c(hMH~Jez@I_XX|(gX)B+bjw+j9Uyh0L)gdMJCMIqb5zAslogsw7}u3863JuUili)mDD~7aXf43DD+vB0=CF-YmsE+CEd2$A|6|o6w5oF<xp$J-<_4I7ChSHbw7Asl#`2q;P%KMvT(UjFoDX|}GqOEULm3D337BWzagQu6ZN`K#F!u8Ev<%$a+Drs&g#j17CK}CefT~PFp}!e+dB3|FTzo=mPAPvEOhZ*}+VCPpHeYwjcufT(i!`$E)V>z`BkGxS?+=raIz?<D*5~ZUBTc~czPqU1B9CK=PakB0SP!4j3J>!&lcY<i7Q><BT5@1D@Dar~H#ZSca9RJtWZ?252)S5EJ~<cmP+(Nb#Yapcsq6Q7Xv!4oD$T$7)%nhyP#cA}u#Pc)k+{;3QTHSs{#B<-k^;xQi?XyZtu}@pQ-p(p>^P%w)Wx4WsUXpO)E|U^)?nV9s@p(R1(RRNNC{k}6t9)wc-VS#r`!f;Idn}d?N7UQmrkf6idBghWdrp@Mg%dE6f*s3*8l6HhOvm_l^nNP-vJt$kbjbb{!V4>B|-lc>9bn&?U8Hj1b(t%{<;r5X<r)q46o?3royx^VB^|o2?s70vgSROCn(cv`ZEdi6od#unX3lG6IaR-m(Jn_?1sTZ4($w9XgQQf>Cm<Jh|%Cy=W$xRXjKdt?2C*IN73f_G$vYJ=i~@LKN@3K7eE*Oxs?VMi|rnrpXWOAmTH@g1olD`FXTR1MPRr%HKn{5)?OchFyVE2Aa4T9E2)v^BYEWkd{)Jbs~lt<e`Es3TU;Ojv&8PI^V>JKV3d_BPy&LWf~sW%A51gR2m<n6_Jj#W@YjQrmL!U`$X0WH2Cg#@OZX^Fnzhn{o@+qRJ5szShUD$u1KH9C8DiyYjyP(cg|GI~YTImS<~_JrDC%PBKL7<B<X|YAqOWg*5GpmpUp|GH<$M6g+(D0>Dv99W-;ymcm=`ne=EpAYglZ2X_qn-I5}T0i5SXdNDog!BVba|ETW3}K$ql)JCeq@IU%6%$6B!zr*L&DG@q$cZ`M!T#3&yUrbhZ7nF-gO?2cIF;YspYwep#$>s9ia4?m(acJbi=SXgN^1>aWvLkFNTuJM9$rPTU*;jN1==pwvF%OTq>EKFd<!2)xa5aPrg1eqQ?(%l?v}b9_KTK0;MBHq6OP_2`~tM00c3An;ZrD8!21tJ)ij$KUpQ?PBZM{6kE>?Q@ZyjU3r(%;>wU_SSbghEX_AY>VqTE?VntLU9HFA@UI@JHda^$`Kx-hjn#xWjtW}m%NODBkR}~j?>y8x!eo%IHp*dbV5@Lnfr@w84Tk~Ts}l&BZHdD{QDW?aaP#k2^-1d&L$uTHOmuEZx&-bj+Ip*q3^-RnTZ7I%yJ=+-E3e|J*sFdKb0hog`H3^oE`Tvs~+|AV3HbRft}Exlhk(0<ZBOD=Eji{^B2YED-8(<V_y(th1qq3oq>aGr_nD3mJLkN=7V#|t!w{X9n%(u+s-gCY}9j`h`(3XI>AMbLMrQm3c=CAmsd&!7s0EBkq>1S^KBuMCb2)nh48hlEakopZD2L>`Gm(*HAnI0=hWjvrT0Gkd_=@w7Xz@A?G+RDHE!soYBeZ}dIL~_*dNR4XH*+`?$eyLXMJ|z9#o=`%P>Z^54_Xr0)#vhS<<Cjeoy3UxS`&}3ZpzzNcrXiwm&#ex7>mK{CwvlPWsLMDd(An&?-f29bIIcP6ubcE_*dyvkBzI&S6VffNp1(1pxtPj`7ZUF7oi2YK1c><-jVe-#8Z{_!co;RSOArQ<X4IY`~Uc#<^eHEniCHvrm-4iq+`@K=WPn_>KDklMjCT(9U8VcEj`ch-d)l+eq>WQM2ko8sC)c5x<N8;1gNwgT#E6+VxbO$7QVus0%bxQr#GJI2a*YH45bSYG)<x3MnOB1=?1?yl4zvPT*HLgE<l_<j3Xt>l#w1jSg>`kb6X?LUu-OS<FHxAV+Ni-sOwMH6Yp54(p1CNFtrP*<)n2g#amW#z%yiatxh+xpq98VC>uS4fbf{c=v1H#^B~Nkl_|*M@6K!`UcnrQjkH(`V+YFD7ni#)a2NfTvt|7fMdX>vl!Kamq=1kjQ|FZNJN>zfoHmToHJIweoZpSf-A}}VEO~OwQ&5unKSqVsuW`2UdMpF5>bei%$D!#Z`@O92TTm^f_lKSb{w03&s?(nuV$?R!n}d|!U~L3+y2jb98DzFtS>b*LTnnBU`xY<ox_Dr3EhI9Co2fOF%=add`T#2=(1%2^~E4b@BM3}1&{{ji*zg)Ed9kWSoJg)u)*P>j&*z)=0NR(FfNB4^H~D20JmaZbZt_WpH!N+z!hN?ZiMtLn}kA=!mo@M(sv<DFG}5=7y>jH3`9RIp%<0JW=wk9O3{B2JU3kQ2UN;yy~e|BP>LC1GEr3lmef{qv!tgfWyFAk39aP<D1RV0)1ll^Xf<s(iQvewD0OMx!D7+T*H#cdi6q&y{%}Xd{YQM&D~_>t<%u8S?PfzeT~oDc5)R+~o{;k;9`pm(<*5~po2QMjlMj%!Ae4W!-}Qu6JUyl8g~$+j4=$hEC*j(foSiG^HDGlM#G`&2ECVTcbeRr7WKHhYwK7UagWps+j^pO;7{#dezeEq_T?Gy!eQF9Q{0#YITwsPZwAPVV3bHmbw{Af@;A_CCj`K=<OFz`&->u5Z`O@xUSC_N+H$EUO+>J-ZndiPlNl=q_v2XT*y4AtpBHzW)%jwe*S6gylw#<-5N+CZA+9GjJoVK-;#CtQWG{$wH?`(#iJ&(NRd$B3Ihq}nQv|yt{7=WAynKwW#3?TgpAXVvn4yvnRj7?&Qz8WkY){s-}DCicFeM+k7cPADegPKr*!Z@L*95d&>JF(`156#xsgzOVh>XFE>Jl3dOzzs#<L<yz19>3-oZIRYi_K7S;NSEvwXS=2cdk(Wjg+_KM_79}KH6uEn->$|cl$2<|A0WOkM**XQW0i9)3cB|n?VUa&h9;Rj87XGm?x&u1bhs2+d7uenBsNe*kt-FgQU&B*v5W9$s>J+-Vm(Hb(6u<WcnXu5XcfhxZT29IFF&ycm*8Wk#q0vBN?N)o18nIVS2(PUuqH5>eFb?ar<T;aG!LmYHfFTyujbNFPxaD(WxRTS>)+~cM-%C#!M0jF(!qtyu`&Q_CFoJRRty+Ud<8HXB8*IQix=jv3;02lO1C#uue&Dza?|Lx9^Ur0S9kKhk>6XfY)J2}ozLR5LhecHMh_`dW9?4PH$Mf+Y=g4<3vbzbZ110@UF(nw@SAVtpQ(P3N0zJ2wK4$o?g&^f7TnqfmPF&OS$wP{r>I`B{+nCb2u~mt`$jRC8&`IHnGp$Tg*UWA`L4%oXATc%WQ9!O*TqTL&CQ$w!4Bb*v}F!GKU<+U$yJk};PP$Te-6)}qQOI6Vh!}h7@#**1yYKCf_q}^qV<&K(4XQPEQtrpr#cLNr<X>I@IX@``}1bxqJZXqeu1t+qJVgV*3&+lBjf?61L&#6GUF}m&RfC>x2(|g?IK5-^i6RiRYKwSrNY4D??fB~Bof!AFeYLtCzOm}aI^PCzhW<0i>6gpr%~qv9k0(TKU`tRLA*9x@__2%*^)H4_r?_^GHy3}RkyJ`p{L1T7sX%#kWcLJS}(@y(=!?iU1D#_m43y)mqHUf&fo%u^D^8BDXl?>i%mo^YI(+C8p;i#QSqswaWuCya<t3xP~&gEYZZ0lYbNl5sNH<CD*~9*b|qd~Dzt2=LaQ<{sgsT&gVNOx_P_6IO8>5C)4cUoM=ese1luLsF6g7WcQ?kvnpv5!Hfwmy#oSpf{x(=t|Lh69;ap*}!6?(w<O;p{BLO(pCuAH{IPu0cFqKTcxd=%rH>0w93Yn$%v8dN#dk??7;e<>M1xxz)f0jEML$@B59Xk2OC^~MYNd&?|PoZrWfQBxKFmW)qR)CXVd@E<QTy(pLMf#NuSw2LF0sbY8rf9p>Y!TIK)nA1=k(A2jDV{^L&l(zipD;MSA16eV31He@gRC3?2Rv^n0XCr$CgLNPC;;G!&2WQYS)lw%uymwRu=vrvWsmq#<Ikv}#QPa#+W`hA3&jYZ5(TUv@bZ2$xCVeIxWN+q!q#Bh?Z=(gif;<@@#rhnmU3%HK1`1Uz1h}C+0iMv&aJlawva_0sRUY?irN+vgzl(MqSj!(&`jW_t5n9nEOYw0N+CtPA@iMkR$(=Dbv;Hi#L0=xHIbG{7TWI%?Yumsf|F5`au>d0NGLie@_x`j!V$D|^`zG<(Yr=hnUH9RIQu)^@g_$NpX|-(Pm0c$8d;SZTB&k}kz$|u!roF)BD@5yyOd^q&DMcg#LN3-(EJ;c-n`ZJ`a;qK!gG_W2q@1j1Y{p&nvg$pQHmlQi9#W-<i&nVyL@9BbSnFj5uYQ1#L8N&aTB!9P;bWfMG13jKpT?nuZaRIm+or@sBg!*JI`qWY%1v{U6E~`L65|}Ff$&#$X@C(lw>_l0VdyncReD2e3N;#-$6%CVR^3SeG;DB3T{T+W8}pww$xQ3lhkscwx)RWTw7UvyNhNGY7{rzL=~<K^g~V2!ZxaaUr~D~Nts1htAN(UfP}D85No}p(>DG}Tpyl15i-}33c-dvreL9Tr(hdEbC9fP9oS$^O?VRaW>>evU7hhjPTZ8@6$y4QpNn@S7v@1zbO9r9P?ruHuJHg)5wlkz8bsVLGCA-w|If2qcH=1JZ>w)Jr+1X?DSUPKAbjFOGHG?dq@G{()9i$ky$3iNIVmym`kU|9G}OHLAyg1@!A}UUi?-Hsuc3Lyl@_;z+@CL=n0$(;CTZK<NcuP*KfxA#+9GVHJ14k<4nd6EJ#E&7-mQ9^m!LKddA{Roj7a7OHyalMFh7g{TXiQK3%n!k$)3>;hXZ}SRZ1{`U$_XR{MSadk3QI-0IHDkYW276rDRCQH%19=Y{<!m2}y*#NK8dolx7l2Cyng_;e`YvaKkFdp7VG@5h^%ZL)n1aZH-+bMXB3NaCF%C3kK3q6=JPNm{e-?+!fT*9mg$&aR=Vy3J!y*<Jn3ol}7#zN*2by-WCDjed{cLtZgvS1)Zq$X9Fm%3A9r^U7F{^obTo?X*PjjccoLSVGA;jjw~mlqU{*0$#$kpgK%-m8nAUhC3RbNtm5F5HV>`k{9s!Gd9utUS1>c&_~pabaRpL3q!h{~D8@wv^e+skkdI^5yoRTrPm)v23Dzb;kx8l%kbBOvxKaZYx$MZF_zC@U{bJ<mr{b@-XdL3Ud7(^Wz0N7j4>hZLHwUs9Sq;C|6XcMoW!2a57~*kV8Zv&q2D$6iI^<D289A%*yhy;^i3o!ZhFGr8j%olg1L^gHl%3r#5`(n5#P9YP@SXji6Z&Dh3t;x61Y3t&jh8fE>9+a&ByY&W_kEj@8Y+6z^IUX13ix?m0mu~_L)e?y37(OIAokaxXLrfN0_&S6Y^xa*XhzYN6EJ%&ZyBR}0#zFQY&)At<!S!Jlg3oGvk~m{=_yR}qjCMiJs*{*cOVd1PR~8*5#c_HKtuNJ-0rnmzf(2b^HNbf5+(09yJL8XxiCYGa(5Z+@kr<=kC*vi>8+eUsQ?Dc>8Hc1G6Il~TbQ~R7_UHp)JVE!mus(zs~JFi|8<5qxztq0cVWRdvq95@KQ=p6`w$_VYt5l!(+%(1Fq^N^=1p$xM*SH<Q|H}M9m>3gcRO>_Th5)?QAI>i!1i@N_ihAT@2@=yBDncztVK6ZLD1l-d}-afAdrRWyKqeqQ2U7!4Gni6Z7Ob+f3SM7Fa0pHuNlzrmj!g_=yS3p-6yQ|IQOQ);bS2mnenxDGFi}=S(l*W-Js&dnD(MQu_C|LXsQ@q@n#pJ{@f=ir`V%3`22XMoV(><ep6yoz~hr%DCrY0QQoySyCU3GkS!?4Hpnga<g58nyvLOpw;B;96GUYY9?J60lC?G}@0!NG2UW>QA!37{7wI-=FAcPMYfR`H>qNtw$uxkY;RqmA%tW0~+jXe$YbZu0H6-}!d@6&ml?>ZXpG-<tJa}w>4wyC>%SA^n2!erlmTka69EmrydV@!6tKydrNN-O>`ZAkK+z)J|`C9hH#|juS6~N3kkSZv|sCT85;wPv`r5Pq`%_Hy^Ot-h6hElW{3QE`<_~zv%h|m9R5n!*(bNxMzh@oGB0E190%<qSoz;i8GYX!+{DR$yY$Y~Pe;bAF9R*K!@C9>)10emqFLvTKNHFNx$n?f%E19;tOT}iyNdI~Dq`2zZgEyms6mZUNGPP~-?U4-YtOynM5i@LCj@Vk`!*#$1Sz4-`-k%Dx*AxN_!KU3i$&b_syzVCME^TOz!(L%MU3dmdCnXM<-5y}j#)~>4ntQfTDeNJliS6*vCdTcBsdX$x^zUE-nhp?V@2v$Pc@d!}uLz+_9ay53OCqQu%g{H-~nJY+&&*JD!56#(-5P~0IFFQM$gGcsO@@l^2O|N?;CnxpVBEqbu=A{&@WUvr;IFL;!(5vv#rrkQ%gFPmzZF>9geG~t5&kvqNt2{_GYH9#7`xI1U=di^2Z(S=ag|`;Me3@mrib5mps=UCxR?2RG1i~-~!G}x`A?f$Bc8jn4^TlJ{tYsSUB{Jyl^Fa=L6*}90d5S9oteM8Ju%}+y0+L!?-=FrbsBm7Z1%?1A<}5Ja_2N=I^mtYVS=HdNkvR&`svGRX8QDD$p1xZ#Vg-)lllP6!m-vy=RK(kcq^B|>+C?#uj^*kce#67UkB@A`z$i@j9p?&xtQg$C)8wL*;u9*&eZ)tC)<nYSBc<>Nzsgs8EjiiX6GnvdrquTmJsMXK`Q6_t)t;?m7qUrjL-Ob7TEa6pc0%}Pm+U0_U}jAQm_8I$?e?_Y+Eyy0NdW~!WUN}#H={C^<~6PEX#M;xISK6v+&lB;)w%Q)wZ)oS%Igrg_RFJJ#c&6E)ZPUuG*}kDkU(zpTz>#Y_D{?TFHEhiZB4lt25tXxj4DNx`yN@;_!Qt~dod?xE}!5>Ic}^X&9l$VRZBg$UdA6$>TB85BuHB|GIGJ5gL|AfK>MXU{;vY*a*DoB5nozrgd%%4esc$Xl>JJAoh$Qqi5!X=@QBpXqx<@pa=`?kCYf|`T!URo961gviJWKj5#diE0zm5i$6I^=E4Ch!)GCQ$YB<GiN}#`Ie-zafLRa_TXw?}JWq?HPwMm?EL<SfT!=ZF(d4_pxk0g$x&vR?@0v)vl#=8S$&Ew4Qq!C*CJiBFM66FzPy)caip4w(8yh;$YGO$R7#@$JLVZ9qkpfKi?00|nwG^$vmdj^dR0R=Z!*|7I38uCezcBlvsS`R%5067Z9&GAbs_&i)cmZagfa#kj*;Mr6Eh9a-Qea=Bs=&Ax_Wtw6)q0>4;^=k8-jUhXpefOgoySnH)e6#puz*pr_xn|5Mnp0ZziDqFL=@hIc>B5_zBp+S<;lXSfiqbB8{UNr9lZ-}I!9H^60=376QZHl@@u_)2!r<%#1WJ-$t%{!o^ld<1$InY_b)>Fy&u+<HcIs;7athO6WYq+oj>km1<{FHc2_t4;M9)EHbw?Uoy{q##c7TWabMxbjUFRyH2oqSt0sM81a|aJog_xI+tS$No@S{jupZAfz|J!LDcqmrEj3{%o(s)P~!+8sT8Q4uTQ5ed)8sasml>m^u>ZYi*a-$xthz=PMn?=_=Ym6sB<M_d*MCU5k-;&b^`TLvLrszsUO6=B5>uy72du`0{b5UzjifX|+2ZWD8t#Dt)iqJI#i&Cb>aI1S4uEu-JVPJ;(bfe(<zeyJLeZZ$116HEZ#e+)GO&2(zxU%jjDc=2kwg?%&b#QEYFsu?7ON5=BMggKdR;4H0xqv%+5QkeHrt4lBEoL6c_FgziMv_=#p71=DO73Zp&Y`yH_o#t-s7z0}g*P`j_jD<6wJP!_GU`Rwj3Y#LL_|vL4x6%tZz&LD{w~3Yb1;&T&Pr-??Tk%Y>w)w*K0`eskJ%Wn3Bt1xBP!7q4d=|OO$6ukfQhB9K;XEei!k#-d~9&U12F)8A%34Y<0##45fcm|F;ZBlJ!NponXogKG=l0tGDTjLE9vTj$*6I$s9XX9hMh#1AenlHvSrm)jWSNRi=R%ZEu~<r?UNlYtXF9-M#M_5jVmVoVI=jE#w&n?-f@>Fr|*(=`|gz?^+eT1oDsPUs@9s;0MOI6tdx2)d`bv!x`UfvwHHoZO`dj=<OrmYKh3F=L?j*h%elet`CT{D1dO756eVckDS=bKdKV3J(sh+v4ClP>mBN*02dY%6q}0HqCr={?ov0q~Gz3C6ARcskRJXL?j6h}Y@B=PDEi!_cqP=sGCItnlaSU+8WYQXYQv$;u?R1Jwks$lX`BE0{bXVh(&p?LST(dhcR+K?jL~03R#BhJRQ|kRAd~wya{_B$QKh=?w;4Z>4f1RoiamnySEvr)F?_i3{Whb$ZmbXhPY_#ky62Yr}In;p=5xWaVr}a0cgdBiJFS*25NS4dH<f9bj|NJGn2&}ca(XI^O>Y?*4m*%KyL-Rl=SuqjMCrqS%s5(G^kJ2>{5@}JmDT~2*xW#I$5RIb9Slu~yTIVz>FOdW$A6B5uBFOu1dO95wx=_f2m;ZWa>A1ye@dyQKG{-lIIUS1z8p9G`xzF))$O}Z&sJe3Ur5&7Rza~!3(z<1Yb?3T_9M^J)zl_IDVny5>Hk#lnz%<Dn;I6<b<IkK>d>;Y4zfrIfp%4j0;HZAxu@uK+HA!htxC8kWR$1G_ujjuZqg?BDpwB|Ru%%4I9pc^QbuL0drE0i`S6xqtc_snO`WHbWI5iwzVi#sSP?e@>TG(MbvWAASZw>Wi60N<_Omoa<*NqIMRUa!Bu9#97K{_dvk`w1U=KN*;>kuB!=S?#;9TGX!gQCb-X{02|-HsTgK=L;eH!57)ef;FnvRLRBRZx*}4B8D$G>sXJoL=fWp!=et0IU`Y*1enUW*pk+S7v!En;&#4gnpL+_u{#pYq)iw$)n)ASBkq^GvXSh%Oa)~1b#7$*xreit^2^6mcF})0r{agk(5hn*9%U%#Wbr2$IWVW0g69Q%}a^`Q0&a0y+kq=@k1KjlF;UK2woWM?RSWycA{a#{bNIDV9$2O<TVU78<K&xba}S@AZOXFja4L>MUMzJ+%6@QJi?EW^?RLK`gVH1W2Qa%Wk{ts6!_y(H3@KAb>wT+hod&@H=tG3|43;XndaC4l4r|lRfQvtAiW=30q$Fd!Vypjo?=Bd@_Kqvsp<nZlwMxvLCo`cF=ffchCV2m(~SKbml6yb4Ni^NCvVF4smGO9)Tr#NY;J7Gy@&G?2i#}5*knyNN7MTT$X<G-xM$kQLyK6Z(5o<88X0k<x>Pw@$5XrS@hWiX;NQv%F85TUlAO&4AJMYwU7)@~(;E$Ljx-MQ$KpJvd4lEfK(3uSgpohviy$33!R7S{>eFQNQfbokQ4iB`gQR6Hv~m{=Ekr2t_0^rx*GPvQb*jMB*o+qBT8Sw987*d8s2^okrT0#Jk@(Eb(Nr!y`31o)g@Q4^?Ei(exNQ}8WnVeKXxo9sb!Y1S-YgBl1A@>pp$8tQ0K5MG9L+leP$r~F_k}WBi2*InwguE@Z^l!(R(MO#U>Ph`TNKQM3^=sbYO`EaB1JWPanXEtqO_n$GE6hu^vsN5fQaH@SPOUzez4J2fw%xgbWlx2kxc#BLBeXZnOvm=Fgnj7h9SCgxKfGy)#o;xbqDi=PvzhnKmp7k8*^QTkDNyxr)LBI$dGTBsA%4}=!49O__@8aHK3l%|1X19usS4&GWZbU=v?8AJLZ-`ND0;RHCD3?ov(*q$ZM-gq1~V5?|jY8jOGt`k+=!xq11SlOMoqryZH)TW84neE+4o{v_@f%?;@Iogbf5}DUKX<-QZIB77lxFq%cMb(S};deFbXBK=M!LLDWpDL|rT%Fw#Y-WeR1}P0kUJs||HE-kPV4S_#FlQ$^T6J#3&~G<=`2;GXiXRRg_EZN3Hc$XK=6&y6P8F@`oo>3`UBeLcDf%sB7%SP}s8SX}h$que6Ca1r~LHRqIqRKUUoC@-gQRF6e1&9^a(!|ERr_^E$cSvU57Tn6;uKwFQ=wgL6s9(7hl%BuJVjB>j1AjdFVE=aV%?1Vt6>%T#VjQf%Ue{*Oif0KFcyTSAMaOMvjh7f|kgflb8oZC&uOo2RacVlO&v#QW8v7Iuqlfb9(g?`&Ox#OeS4{|=<Dg0cK05w7BtSv4=0~tD%LOkhb?QFB=xi~Y|zzDg<lUUM`&e~`AGsj`KI!YarBCAu;(@Gy&kmfuFZA&W3(`;*^NZHwXooKm;fY@*m#v+44wtN0UbEtG*uWa%g(q^F7-M%u_`iGmCh}X}7vR*xfU?0hrPA)rWHHGY6e>>x+5mIPvi@Q%JWw5unDiK0fLPuU8Uh)iF$1e~~P++xl^c)Z+>#eWKW+2%t-f@uGd-M<ogm;uJ5rXSMGdBDTXR0A6jY+-L8w=$DahGG4$0MB(JHeK<{~Mk=Dl=UNpho(k1t0z+`xuyB3NE4M1Z|l^0O4omWFpeP>SY1dU$_0kG8C!w!Z><N=~%~&&`Q~+Mimr~bG#VI-t2#-Bn@HPT!Kev%$;|(iY%tGixf1jZ1s>=kZg9Ao5icTCfq6I@u$x6)c2ez03b%{M^knNH4y2H`r(OMXHfT=HzObL(r(FAnS)C)h7{L^w7KqN-EqK{FEqdkWdd2=AF-q#V6Qw%yzB%18#yBtUN+7?*r$ywPN2t(YavwK{kI&op^;7cJgzT*WciLvF205HDV>>(pEgC5r(~{7Oj1@SZCKUj_SI6lv0@&+z{0mnW{~>{13&$j@&2o94DX|Eo7)vIE~Sh>+0>lL<R@ypD-{LPEL{4C$13y{Hoi2E&Jlp$Uz37_Ls6;Us0fTO#CziT=mbnCY<<P&!)jKk+UW2S<O~?UEG7uY%CIDAG+eY~ds{sEAso?U1(O4wLTymo&h7has)~0QRO-XlcxO^|FGIQSgz%<kwm2-Kv&@-JB9_l6<`pGto6Cge;1&KTTm8U~)#=wS5_-94Lb1~h?_ohuu921L!22@IM^dUNl5z6|8_R2odJ}%_Gv@NYByg5)1Eoo#s~D$WE^7PSohDlIF;Uv!z>2)aPYm}{KPH*Jr>7CwNbLFOEb`=%gG}D$hIvDtT{$!GRS@6D+NetZoLcglI~wMWe^UGqogLtnSP<R(N^+NW<I5)0WQ8{)MAR6$9uJ;%4aWhA7>avwLbEr&LH8HouDiLjov?k3{7*9S*}#q#=B>>BA>@M16VFowN+mNHj}X{zosS;JfW?G!aVEVmF$HubVuIEN+vwqQ@V{xoo>CLRC(lNr#GcFE4pi$QT;MV1PGWO&rXDpR{m`S?3!vncV=Lreh2qY+6aXa4*ivieE!6=?^dd=Y)F@iQRhhXqHbGOeGJBkZ!Vsnso@^%dYY@7PTBImJ25}6fGevOu8UW1_z&7DaHbK!#ufI<&opi0%&sgb9|1M<+H?SXm;?X}IQph%twl=e3yUXPBMo}VOqu_;@P_IP3SzeijX8$?m*w?AEkwF%-Y0a$h0(D@n>%0<7YzTilNG5YhX3nqoDH*3&sgKSAzW!#yuJxrF0Oa+_3r~@n{*r%;S`TX3V1E%lqA?cbZrQFN)!6O@`Z~-LEygEWrKCpz>LW|UQ#b_0xX8pTgrS6Wm9o<pwzG`4GoTb&_f8zGv+6}tNE8EdaWak~Z#t_hnB$Ygm&k;_u(E|=9RKx6nz1NNv`tYaMM?<B(iAwj#8a`NX~_No^cE)Pxb6}A@Zu~7X%OvW0|apX2SJsMPa!3=ck0KNQ7|4P+xo%RsBqdG5;BZTfxY$-{Qe#yfdWf$s&(m&m#fO;V1T1XbSh^B*+dB`4HYALCaj^qxB(%;+NBVjW%Q+ty63$NMjw@;*TO~+Xwa8-JbR$o&jpo$!ZfWE2zEEidIJV)xIm~`)mb!!=o~LG>7N@3_nXBNz@y4eMe{F1U4fCcT0?pkt}32TQs|F`JFJ!vurbVuTN0uBFY}_V4dC5$;OY=nHVX=_u|^q;ib$-%Qh=8ZsEF%}Y&KfrNyGYS7n>j~)sd2BRV$*y?Gw{^PFryk6(^bbQm(@kzuJMKiahGS=zdgvP`%!W2yzb$5@x>QscKI@PXv-L$v;(kxs3js;=+Aj5Xhrv)HR6Kaf_4lTM7Jo^W<tkA9)uMmUWE5f2-e`eo~0+RL$<-3_E7mU{%HGlH#U28dyi$@0UOMDrNqo<BiK<I8T6V6+y!!G^s->sB4PyqM`*JLlc~?XlcM;&&UFSk>GM1WvYffBhff5XpzK}6+j%DaJ^ShajA7Hd*__4wLjC>pTdORwOF$fnr^c6M*-TJGvUyq#Spb1nrKnc$^S#8dL;5io(IPnp-j8X90xnFt(q8vhP0BeDlCcO%rry%D}pl9jn`@y*aIsEs8Rh!z(bPbJIb8gDpcf|#wBj)){qS-ss3EnD&Gr^*8e2gQ=|0Zq1-!Fp@h~Hn0MH|0LVgy0&w<ZT`5ktMtBCUk`W$os&2_l7*hi~S1xgSVwKKPM-WCm>FNei%?b{jS9E!N;<klv9blRQ9BNXP_17Q}$Nzr=h?hJXj~ZTaa>poYH3;UwmYv}&72%Uuv{SjfU<owiv8xzV*LsL@_r?vAvw;eJ3hX>QWjYuyhucGltR`fG`m+6^E@#AfeZ^tx?mU|BM`u4(OX)gp3Fs5g#-U22nQ5ib_UWo4ONC)ODf991Cy}YVFsEePBA)+g>b<Go>!gI(Cda+F{^{ht%pdr!M;K@Le7P(j&c%x?5wnVryD7q`hp4!34Pua<qctqSf<59tBvS$wPkMT(94ep=!)+#t#fS+;RBfURu2b2b6dS?)sDYxX(b5FHugKZ1bZ>QW?t=nj?{<pf9z)Q&ZEn8~A=8~mo}r69va4ZS;!$CyaQZIu>Di3*0>gAnu`pEGD%_bFBulWq2Lvoe#JTi>lmn*ASl*!TFbk^Mo5oU^`AMr!;Vp8u|LNvn^jtT5Y_Y+*86!ZQKUrJ&PpF{_3@VZFDk|M*0oG+eC8rr@b0lwFGoB_t<gn)YJjB=ji6jZ;uFCkle^X%dE@E(zup_B5!2`7T0xFcy8bbha+Z_D=|G%4R8(L-NahWi4SJaHR@%K!X78k8QOMCrTwA!~YOih0bLUJ^yhjkbxx0Fey%qEniBXF06swz+wC87bE0fYgNIYP<g{fCFhzRdy-t~#LJ+|`3onInStCU))g*sM?41AOkWIX-<E1UE)lA}m^E-f=O$4Linc&S*y!z27Ff9zPIv?&Vv@98YeFQ$-q_42yCm6O6h@j%EjQB-;?@aV)|u%gTtNjcPTT++=PPWYZyi`JYtyd{k~dM5H7y#4z2+=Rd;y1v3FThX-ZS<%#DP2L9qye@I0F3<)waD1DHL%nuqzNIm8;4?!verkT)e7RX(GE|?0ntdIVm)F*onkGzxuo1RxyZNSo5O9tJ}Z0~6@8UBgnC{?6t{?sfZvDq}`T&SilPrDoaM&_l>W#jy(<flZ}!bfs>>e`DXn#lVfj7H4bEdTjj)rzFmvdo}wMfxa<2dbwiBw@IgFgQz$wx;|P>B*qVla!@c6xMkTIdNeN2Kot#hAQmO51~L@x+4s#foK;BU6)6uM@X`idG*L>dkIU5!ep+`C<Z~VKY@XzWmzcsB$<C{vD8xL@USEchX;p84$#r~vlar|fSPVLn+)p8C=sZKGMEvM`OHY8`ah!M1sR}*6lrw#evYB#&RdEtVH{XZ&u0xk*r4tDi&;Je?8fyNN$80tj2RN5Ws9<5TbQGcaJ_;q@j>%ueO`4&hJ8J4#oE^~)!p`)(L_<COB?`nl8nmI01y>vPwSxT0H&8(qAzl`jx}y`C{9%w)sb$}3a5_`PVXnRVe7ylD>t=sR~?T=#t-cPIxA>Ig%TPSxj;W)M@2{n_w0nO8f12D*{g)EkwM6W(3Lcf5e<C9PTnVp3ZrWoB@RbwO|eQHvV5hY8%<5&cw3Xn<1qP?J~Gf2V4z$W;4zk(gwri`MEX$e<RDhsJaNy#*waLPLr1J&Ji>17xIKW@VH`{1SQ<&jse*Y!->h&V3`H~G@|LATYmfPWZ9ozB+S-GtHA2+@2OhM*GD~tkC<IXueP&1|QiU|jvh3+-$7R}?a`qmPp>y8ZPiQEwHR~K|E_bytP5>vG&PBeJYnP;cgrMLHO2>5~L3OF2W}HkM4-r_w&O9=xvpHsDOi^kLDLGx~+>WH^9wm85jkDu^FSSciMjru}JABJmU-=+(3RZtz*{{=G?Dgo_wO{LUc8sQ03tHb&0u~=E+D#IO*4HicgGB>b2br4}!e}|3aJA4AdbhJCI#2O-9i!`Lt6(6N2HpQVo$RS&qoy}cZQa}6Ni-#<K}5IV6*jDp_=<*+3JK<fsBH;^o;f|myW&X~6(Jg+E?RZdNz}Zm&I#+n>AG+lFZH(&1V-FtYuc=c@)qr(?Tj3|o$BhrK!X(8dreRl;8UorTbtwb0OZg)DDpzc-4(mLUwjMWi^O&gMQZ}O)WNEPCj<mwYYC;>91&1#x9tkTvTNt37ed&yAJhn8gu9#S$d%k%XpM?-$ZVJVMc_Joaa~K>I(ga^#7db<aISe+%aAuWvjLs|S5=UoG#>19pzmXk&K=_cyHV4-xPv^fAcl77y!V9+FyMRJ+0cDsKaaicb&oBK29AHhvNbZ{vf~RS83CeRoMNT^zO_iQ({6W3s2Z2|oLxJetEuJEhTYc{(^Z@1^GOCRc-0;uEE@_m4FR_OIRab)WY`D|S;aF^oXjL7{m!f0gO0Pe^iq9Y*L&^PbzK`gMt;3qp*S=e4aLH2zT<-eenr3M&d{-2ryNI6FN`)c5gH<$X6qj%O%O&Btg}Wv$A}6{1q6Y3)K*xs=g!3kbt~#C`VXv_6=H6}A|2tCE`6xGs_Tkee@QZM0_n!O=1eT&PHLZ^G{G{O0d=Max!{b<%7_4?cuZ9l!k*$QN%2n-LC-(0F%ju{Rw=Tz+^uO@rs$cFT9P~@2SH}0i1L|d;pE8(Gm(JBvOQ%?C&d>lo;Wi514^97@9~3&M??NcG!!h61?u2kJQfT~=VDo2;v!eoJ!x4FMI0U)i3<%BLJ<IM2!>@@od<d#3!*fm(3UyY)*h&B#n1xkP~4T<G^_6cRfhQD25t@-QUs<O<074IYD+Joq4KxtXD_}GQk83tX9Ixt+Z!7l&vOpscoWLS$H75iIMq&Op(GQ-r%bFz5Av=@v_<cg(4L2~5hRz&k_eO^BqakQp&{w3_;*mC(&5j}hK-q=v|wCp@5?yRoOp0{FQH4QBzl+S2nd5P01y@=4@l$DcsL#pvltQk0R%xulM<T<m<7(^;xMqnXow*PC{X|e3IqlN4FUTacuissrznd}lQpaPM1$n<JE33OGyO)X3T%rRpgs7GJQU{00_>lb@lR*hcS+$hM(MtQpxO2#|AZk)6HIaR#P7AtA7|wrt%X2>;`=*zgr!_Fl9!uWKI)@`nlQD74*WJ~DgC;i#^CHAv_Mm4fEg!MVN~_)A)k=xza}^F77(NYgb1cYYQ#C=cHm;zSZ7j@m{l1|od;;6OGD3R4D+w(yZ=YHja+#U-;hICSCk*uo3R}-<4}+4A@20$8w9xb6>n)(YBHfxn{Lnjme>DEM@c<)R~pU@qtWA%cL(dc^i8~7YBo^~WZ^?QDj8^jcji0Pz^sYfOAv%c%>xY^f$YcGZ>^ONeh%IO_>yCU7;tYL739hG!)0UMGQx0*6p+Wx(9>ZM{)G2oNaT4Q41uDq^Kc=G0bruyxH(`x%wdn3fvGeoLczPg@k(oVnb>={-qw`%&W!o-d=7k}!3~I4rG4T+$+F@UdJ!&;JddHXH9=_=uUUS+@OKE6#XFt=fcL*HmQFv^ZxhD!GLA9@!o32WEI@fHLCBRx02+^}r&7`MDa$(v{^Rg;@?sUoQ0v1sd-S#~*i48;b^w}ITanX208(ctgArZUDF9%<oO!{;am5eWvqR3TkvoFNu+uc#e9GO_jk7Z>V*|VxEY@%cuD6k~JgnoXWOY|W8zZy8X_hbet^&hnRMJ~Tg*-?-c^pXLBD!_svqXJkyoJl^W+udDJbJ{dH28{5nJujX#Gbl<f5A6}MBnl)`-_Qw(q&iAY0iTBhFzfklQ`0CpvN}WRdV;F0))hgug}p*<I-vIZdbsQ4}62n1SH$p#f<0Pm(o_}W6|`tq>{Ph4)|q4_%G!=?r7>$7yloXjE4t50vu7u-S&NEL^Nvu_Ei6!)AX<|#mkZ;%^WkoMdb_O2$GQn%6w&;vhvAH1q5WgJqw&!a8*5w*d$(XU<SL&YFpLJb~3Q(pzDA&{;KgI<U$*t;S8{bldAO=yw}SBM#x|mBP`d%0<sL=9xx_5L_f^nKaeA3y+6BQ_Y#K@(o_q^y-A5Zx_?{@qh+%jz2Ox51UrODv_~0q?4zx=P0%(CxM%F<-g05J7Gm3e9(2Pxoa+#TPfJFJckmG_N0T7NR$1<>+H)vISITwx)y8VoVH>6-orEBUVg(HS`5$)8!beBBo=5?;^>9M_JRmu%2eCiO?&Ayi00)IrUQ@>CK<!Lo<Tr%m$m&aFr#N3ka`KVBttF=;3Ul9@R97F^(?JASaVM2RS~!Fc8-r8#I=LV&8uE%l%XVgh!aH+=FV=1SCJCF;g7-m}e5$+5k`plcpXz%^a%Q`Ys}(g3iMxPqMbIIf_;)`b;g<##9LV}T!U!b={EDFl)*v5CP{L5Dz6a=0+M;3O)pUih6Ab9r+#9+xHMt<l!j<i}f=q5AO^}8KBb$JX+o(f@Re@{R8%c&gOsEmO{__ei?z9QJVcXgw<-)anm^Qi>e2rYr+T9XJS0pqxv5mDKn($qs^37)*Sz|ottgaa-v6!0l0*P(IlC{UAL$1hnO1=9<r1+T0)86p|pcCF%TnfQbW9N6k<mcB!#<M@XC(~zDl%CR*=P)ZRRQhX8pm<f&!c4b<+<m^wq5(&C3FLTDqm4MeJL<g<y?=U@_d@LLdczl9rf7WOf{hArBv}+ld?7VjR$oXrp0h7}eS^Ue#89J;dxx@VEM-9hjs5!fdD<GcH3D%yPsb<-w~2Y$kitI{1R!t>V)pO+9fP<hU}4o?5NWDU`g}p$n-&JKxS0h3ML*Ug1PfiPA5!mvqjpQ)3}R0E)eO^1*18D%_}W#)$lE5b5U(j-A+FrWpoDG&fJIadR~ud-a%)4GR6JLR+{+bWYv2hY`k+NY+@AQs5MK3A^3jz|>VgVJoOn$A%5(Hs5ZlNUD#E-=WJXu?e);y~F=EuAT;J#)GhL*vd%z4L;m;RDIw;}L5~Eyq6>Fv&5Ta>XX~R-;5ytFY77a}Yl59JO*N<xe=pDo^Y&#g4{w^^jV$(h#@w$bTWj<_XW^$#~UFqS}I;&UGq3N#NOac)6j%86<^JHryC<)%7Iu(^Jw_5=>K7%WA_&rbZpe|cc-9iN0tD&>2j~HmJWwAqE5|JoWnfY{2gWxd&be3>xYHK51qgef>)_M-DB1ChmD&@%$p{kAFO+Z`Z9fGrwH56NEHy$6(HA%r!o0X#Di5wD)v1_3Akg$&BbtYZe>13lR4%ZMg<U-~9BWJ5Egc!&V`PuIYRXRv+78hb4x&flZtBP=^S5=mO=U)hte7IKY|LL&0fnNK>PNSl!fGCd6;dTV>p-&HH(#w^Kse6*4^8UP$GZxhIYGe%(RgclhLW}%~+K?*zQC{9SS-pkr#iGaOH*@F$1H5t3$-FGJ1~A1*nrP9CRwIZ8-0kGEWOlgZ?^WK9WS^dLA<{`#8LG3$7)q9b?bP(zUg06YHgUx3lCTmlxG6QZpJau67nTsWh<O8v3ecVleET`0=Q0eWlA*^~g8Y3z?LiK6AYMl#^oPWbNc8g0HefdnR3dxOMqwZcFHaxyDo1X`C5Q>az1~KtxIY`&;Bw}Pd!P#(BKTyHL$XtlA)`U3*@+tl+y~yljX5i&0nwwBKv)ODFgpyfGUrOt6<tz>L7u?*Yq(NWlbZ_Zq5Ocv(o*I{dA}7=w=E+;%^I7%vmui}O(dqT{tf+RNZxHnO*cxA)pS>dpIticf+m!?$J$%|)4SiAg?$h{QUb?`-7YO9UJyl<B+8iic*MqHg!@7q_a!gxujkozoDNK<?R0_P5!)f14<*T=(@EeQ?aHZ}%O4IHy&8$5e4501DSBnGLjH}kh31XLo~`o1I)#!WD_W_c^8y$40=|eXkWiYa(Tpn&cl)C%rZy@0Y*m<J9a*<AtAC}cm8xdhNlRx)JW(0$s@-_D9`PZXQvD1z8W(~dEm1M38Zw0RR-_0}yLVe2m2ghfH>0zG>_ja!^#V0}&1)~CGH>L5x|B1Lao?fH^l|zFsV7eDR3);g#b#WkW{~)~*;wB|R`3Qh4+@Imna7<oFl;qExEJMv&*|7WEV_Us??f70wvcz9rn>()Sy47rlpn(dPbMvQq9&(KrRTKCCzc_?P^{4pQj$?;_>^QCepg6%;7kw|Cr+o7^@XO5>!fCZ^H<SM#-~nSI(d(2#UJ22c$0kpSrQ+r5LOYObc&IC4b@s!-S+{CrG$3P4Y0LO*f<|8Ugk((F!2B1{==<E=l3s=L`Yv5;7A7#3SN}R4xdEiB^cA<dQ1ZlS)mP5_zt0tZSs!9D%7BVSnV0?_wlC`W=7^?%8jThKPWV(+zP-<ne`l}y8@gpd*@S8rtr^D4@)GaRJSlq6(mhPo?dqk1c{{ab;joCz)l|1`t#wS!MhgZLU*dRDgTckQ|Q_lp!shEx#sJ@3-kO&VY3g{%cJ*H-8-aE!&?G1<hA)`ptHWbn7}cRB0!DjAf@pYqCp&FY4p>Q`1<s_+<taSPV%IIa4Fki)ahH~P?ZDVZZuP4g!H(~plkAs4AdqZs(=Bkz5ql;hW_LK!VdrpryB6NH5yr=$apB3o)I3$7&=9f<QEIPa)zC+ExIzHk3QX&DryZ?tH1yq<LOLRft<q<>YGWK7vperdYPqCCYkbo+3MS}5LRERb!-1^(j2-m9uK{X4nd-Z5|7oaQY~xfd`a5NmFh(|3VG}-1oPINf@qSYT;*?Ssg!kk8{Ljc`dWo4g^GH|m=)|(H>V5_3=RsvF8jQ)XzQ4FD>0XX;EW;ywObL!;uiS*Hoi>7EO{uEc_O$|(VnKd0(i)v0Q{xbLA(Gb5?Tw7)*5<;Jcld|Fk$=91(Ak|6?78alsak+fT8m0W}dc&1<SoJ<UWv)-p2!;!l%SALWcQOvQL1qmOzGCGXdy7QglY;xEq!Ge?4z}7(b?BHrA#UL<D~KNd$4<^<&2(&yUIat~;Tu+6QG;ttdG@Fh{(HMj9+yR|ry5h9mwsoNxl?@)VU(Qf8!jUNhu=V-aeZ&Abzp%@nJb9W@!^fX_!!<G2xc`A5z(s5oFvq0*6S!w59uN;T(GcQpru8106mMFM1-D5FzObE0r4_qS-H(VX0*gM!V&?O)$-bMUuu#0#}x$=<UxK(Li7<Ufewz(l}Zp{&5F?jpJ-&oc0-+8~(DbCvlYAKI5Lq*_vck{%i@DFk$XhINd;AIY8k__C3tao1D0c)lfu&8;C5;-{RMpyhWu?dtr6yZbo8tXt|2M5#vmaS@lMN$o5i_!TK7lkveTRv~;cu^r~lmA+;~9cDsox9j~N$90O5_0J6ygt!=&wCazZIFB!ib)nRvT>n`Aix}?jG=1?XyXhxNhdBmoJ-I@`eM19l@CA)B1#>iVv=lbDoq-zZD9!o>mAJvs^Zyem=j1(L!w!^(4zj!<X2%PSCUUvA|JCM8j<@hCjfHs;G!~~(l}uY!vLcpoO?d7y|5)jE<#oBFhlS!GKFY?kX|FUU1cdCKAm;0X{bMbAO<+IEf(o_+PtT&vb);%QM1vhoA<}vt@qwU{)Xn1^Pl*Yny%S-W<m%Ge*_5M1St5ez4qG+@s7E;-yl1e{<rF5tfDPGQS<OC*oxsXzczyj3N7ffdJpBs4#*QH<Bi&foij7@>ogI99K`#2p%eStpQj^W)eZSMyemASd&=XXuK#e@URs)2h70;k+;ZGRq$BwvJdYKiD1EuxG!fpSfOfq0W=AzHoI%4T6S?MHsufVhAXba<C$R9>h@AkQtnev<fQt|VZ>YD--C(Wyij)aW^nvJ5YhRmVjCle9`IqU_tJ5VRY^t`zkmTP1n**|0n_v~rtHjNxn4tN{868<tdU{vYowO}_Sjaq+gB54i+6W?COtSsR3`)?Lw#QZ$<Gqa<%{?j;DVbo~v{bQ~Ea4+TFQ{AS@Axh#ro44NI)ixp^FQULe^@_6bM!)ZI19PMc-G5_kDc$Y5>w#udcH7qG#S>#*H1<1V`Mq#;Rp}dsJZh;ME!1auRG}Aa8hj%X1+0|!58ifMiJ0&}EW*3Fe=)35f~WC?uUV^YC;YcrvwDB)(t}6`dT|3uJ>4GFM+q7+;4ZJ7FWtm&3HezvPGS75GaWjnYvkiP-iNZd$lfRc)sY~^`ZX(ch!)+e6f~B8##!rW(>fV=|4~r7aybJt#B<DX@i-&bxmDo9Ggo~HpaA4@TOr@G^jyRx+E`lb>cciC)NQ6M?vCHB!&(P7b}s5Th#0ytMP#fD0C9~9DLk$fIml;CKm3%6>$QjR1y#WTqdY2pRFD{gDf#4JXB4u5+!W*ua<{S4<kX7#8SaN_Pw4%o)&}P`w%yV<vWj^Uwbs?_rr-b4j;P6Lza}&F!v`LyByJ+BB9l)yswwFNhUKbj+v8|3MaT|YH#u?$Jn-Cd)NhlA#RS}N3(ZE}#gr(77$VnGJFtpuj-IK#zdVy?{&$saSo4&s+{DqgkAv)`=QRc1(#Sk$^s@%h3p2qmn(GaCj02-1n#nur?cm79j2|7^PmysS&CHDqbKk>g_}VJ`i+I4vqfu&1l`-X<$EVD$_4+vhVaoWDgFDOj>5nriLP$)&koEPJpCotO;jhphOwzSLGS0{A`d_xzu_*<>XmNJXTOun^x_pCIQ5jHT8hq5Iqj<7T$umkx&kF<{Rt*P*n1S33r1<6VTK<hs=sc?ny{7{;s?l<mYpy7j_Dx}So-eSJ1)C+UphsgKM}#Ns3gIrjF=hVM6gtDv5?VIoC3sg;<Tv&mb->34!IK|YoXT`>b@*qQu}$@saW~dRJYVS*oSRTb6lHKEDck%k$)j)Xcpdm4m%|vdPb_TW)&*uyox%>TK|fh`?kbw{13OMD7qyQuMtdL=M;Q4-AToQpFgBBC09Ej3$=DIIg+6Ji>SSGysNWGyJnG4?IN;+{hG{NuKcQTMcTU1+7myHEN@yCH`x5*B4&h%Mi!x`81zHj`s;H;QwwJQn(sZ_?mGqpX3-WtVyQ&*}pZS#;Fc-^t-JsUZpY1HH(8^he36{|z5R`HCxa4@j8RmkYm0Gl1gP~GnSVpD>{N!$0FrscoV@>0^ltGHBw5SPgGBHL$g@#-g6w=S$AF_lztQM&emS}Y0i+(E3tXD8Zt6|5I%Exuahi@Ml>FN(_jLfji!KprYF2rL~Jw{pqCw?^49geKPe9BD3ftZ;7z%u=N23`Ml$M-(Scbd`K2#78jxkI@{AI}<kY^9GT_u%kp7P4bTU-c-wb|kIEN}nro#~@uU|6&LAg&?w4t~Ls|a)?*}U6<Y@S%HL5TISe`(5;lcdY5<}nJJLAAKx6`3E#z%mZ;mE@QOBoR5>Rf#th<_2fUP&n+1T7p>AAo%K;W3;ArF3s^__kwRV}TBNW_I!WAdxA<VDQ7La)t1-wOexf3`cn%(@%HhfQ|A9h@z&X?`>|J`J}YZ4<NDe@JYoypgmGQ7fr-hiV7zg;lu=}8sU<AIiFAZji>rEg}*tl65R@WMrZDczb{Kui?SthBirL9GYw&Vz<2gDqNMGXTE_w*CXUnOuW$Q<))%*1?`^=^4oJ13j9_mW9&%6^Ap&?M+;kTU{pAU72jW7xN)!S@1Hlj$n2S)$StQeYljrm3+i0X>@sD`qm*r8XNMuN7-H68;gMlO8&UIz}_l|-6kG0n*@a5tOc$E>-w-W58%$?6+O2T=sIleZ&K%|E2)wBvk~b!G-7r{x@jAl1d&K++E_{{Ole6IRd_2VY5iq>C;?`>)O0!9?|uaWq7~==M7mNa+3<12p#npdOFj1r+Pmn?!--I83KQF8wuaOo*tCj{iDgkki!)tGoJ-AaRAz!l`!u-i8z8`Rl0o1JsH}k+pd9mmPB5cri0Rz=@VIw#VLVVvzC6l793xGn!{(HT$QPC|PKxMC8>d?G)qW`ln@0gRRoP-Q;;$sq3GI24ll$%Wyf{TqOyXyNbav>(BuA&g>!C#7wk_VuzJgBv@$EW0>K#-%DampI%393mKbXl}Fgo7tNf^XbPx&N9r^)_7MkWK<3Hr#^_{vS--}z-mb*b+}P`L>bYb>@-wjYh{MUV`sqonV^6(u#e5Znmg=ze`u1DYb`-kssI^fat^=dR}~Q`*o+FT}cwd278T(KXG|9v>=pwL$W7q!ZCUMYlH$w-M>g9ZEBfw(u;pZ7cwMX+;(5Q`_P>)tKnzx<2%Ew2za#=B|>5X6W{e(%9GgyPCWFj``IEN>LnWPbbHzt4JRL6gf^l!sr9N@^T%mI=rq5>l9EiZnG%q^DlY(pPV_#MMDN~svB_Al=BzrWP_NN@hQegI*ABuFnB{hB7=M&(UQ2l+2c2i4Qa<evFQM1i%c)f=^FC@3^?eUAL*7P$^>OW3{O0@2G|QQx>?=+NkY@a#r#%7wPpP&J*Lo>{jvSf8vIGw$Nc%|=OolKMpcUVL-$>0K^L@eIOX&aR0A1onQrxJ_;=)d7e>qS;*T$6|2G&<f^DG99eF+g@GLxI1_}N_5s0&o!)N;K8k<~y*s=9qrKefH;@rX&j7b3PwOSeg`967rN4}7s8B|P-MwEK$c`uJo!_h))_niOx?n5e?)#uxguYI}(2gc&au|LjY!|lk+zaN~NOD17kOJnN*rNxde!dseYWyQlzf6uJh8h77R3rWsPcHV!G<fi!Wc>Gti&${;S%~clS%?4{SO}_sJd))DmxwL)~{b8UFbT|kL@vsrZXR-`IFay?`)-_Qy(oKKRgqsLfOi7>0K`U4!U?T0bpB5Uv-vA6KMdb{88yBYw_~UnO?raX3=}7?Qk}NMStL_B2kia#HB*DSmA;b$Mp5Cn(0Z>%>0w*`3w5c)DI(4PkRx(q3M8@&*5uHr34W~~}#S-?DV5~g|2t<9Es-%WV`xYZZj~)(-Abj}w0=CBHJuU>36f~I5Hj!*hxS@TiqYyDU{}_Dy@)@(!s3b>N1V%Z|j{vX+8jnUDodg=YoP$z2u6hBD+^WjvMhz+@9<+?mD$G)GtvC^32@%SJg}_n`S(#)tdrqN~qQYH^CDWh+-5YlDmuR9TwOhc_vxK!u1VL+MxvY8QSd`db;7%N;-mjqvgO=V|p+gN5j6$#N?RUDwvD*JQOB^iJCYyRlTgicu{ini`=2{cFZDeQ8^V*Sm+wM#fBSKd^Wm8aww=vNzRuX|ia759BaZb<)hJq(G@RUu+(UVYItDf_r4xKb!UgRwG4lE4_iA+r4kvukGX)OdIOlt1Jszpiiy`k9EOWjVy#ZEVSzkU_&+DgGE@GOrwkUWtlW^ySOwJ8!UFDMK>u7S&qyGp$apS7)Fa2ikuC|h@nHW*Xb_u;Q)s7!ZVE;{Es4kGK(ifN}u9BX}&RK<M<-re92*nuqtc~40pS!PHpb*lMSMlz`Zykh;8n&^?2P4K05HE48D2s{}TM&Y{!9|6@K4+o;|fDAx%hicKbk_lR|CXn^nFM{c?wzTHN#eJz}s2-2<HvqBY9c~FHRi2bbZe|FoA2f+bL=5klM!aNUKuWYFS=stkHl1;!d2)w&BBe0ft)^4?tO}SoX?{#isxZIUg60sf|FOp&o_r6yhBi)5bc&Vk&Uw3;7e0Z8ZN+<oY_MWM0UoS}gOH-AD&Uab1})@W*^&6Z2Jgg*(KDe+G9VWvBmDOji6zHe^*5}~f^no^4d%!mqOSK@stn(Alra3KZ~ewbhPao|y-ZF>KES;+8Q@k$4Dz}ddR29OIFtQ2V=UhqCtsW(F4x$MaszhKa<6aIsZdF33begOuh`yflF|y%k>vy^sC(vl)cBh-?e$9z-8fV41p*8RHw>B_%NZ0FUXsSRC6!cswYiGiM7`nuKSul%KDgaM7-#mpHaEK_;~ppJ$U(6N`_dJkn`o7dnXLCOZHjx6vi!p{yl)~uO|NE-9{FH0Do45p6-Q`2oZ36BI6*kTrbNXmB0Vl`w3Kgg8}#r@^qvX0Iyf4YFTtl0&f3uNoBmN1^9J?7MRPdg9+4bQlRVUiJ%mTd9t|khC_pkUP0aG05w-H9*0Ca%Ut9mdjdJqLF@c1v+p0#OSe`r_WFC|WTw}@~CJom0BVz4h<U#~R&e=dIVV`4{*>C|}vXJFhh@%}}Z@C{;giYK90DCo55QR+=+ze*k{Zk3Q^aF|`ms<K69S$%K5s~Dc>o6kkjc&Coe2a!iO2~+%Ojse4QGGnrhM2{$N2+hFvlk=&sD{gS;S5YoJvvIwBS&mQY8x_AA-X}lQK6^}UXOQht_aq#dLjO~36I<swYX(_|J^wf=^UsaLBGNP)0qRmVWb71B4#%-4?FTH%#2t;UtA<^*S79BuKKia#guBpK}v_93Q+m#8bvP{vqD)PfK9?v5P{SMo&Qn9le;#5)m1RTYE48a@ERe$Y+|=VzZ;DW@z!1PZaaOf?ZJ5piI{ISdueocTjS?r3M~21Tp!@jG;ZRa{JUrD(U3cyTgJ{J3rCRwd?w8Fgw?H;EZt?h$NnRvMb-wStGNU-Vyq3jJO0A}{6{U93=Aw^5jPVlfd19ch-oN1FeOvX#}R{E(n;)%7xeHr^81JCq<xr?A5tO15)=w_-fZH@YIUGw9*Uvy4?mS;th2v1^QMdMO8~G@vBkv85%FzDBbq|vZ#N=k74Sf{F-hUAwt0T3M@`v1P8C1@ruD0?h53p<fcMGgZmdpfaq=4QADnPloxQ#cAsthuRDfKl1ZIvbk?eWk1ui_NHGP%<RK6?Vm3BrpZ#JIYvsW0WtIaXG0CzMFYWe^rSpwO;DnTUc5y_m0Bo`;QXDYfa#`FczdC8P_CR4itiRgIjJ7M29?@iiZJ@5w0dX@usB=AC28`m8P{dpnKLA}Me>7SDFLO4ZOu#y;SuJx1Gy~?DN{q2QO(@u5}X|M^$Mw%rDJx;I85=H~Q2{>!Das9W#3iY<SyqTbOp0RpzDryt|pP*>McJL0J^s_UYu6<Vs<EG2!h69Eqc?}7B<+mR%t?lOe(GLxuCVX$LH42Zuu6;CWI_sxdJ35WSJ2B064;L#h7Ea7lg{bFgzPROf#8&6Iu4EG+Y7C~tfk=d~tQ)m`=e4*Q>DI3RnCw{gMVe;^z6&9#0k!=^4(xiMa*M|!{@p6^Q;)3H<>vgZM8w;?UXHX|3Bso$O=ywrc)>l^Y837_L=~%f`fx1UkjJxvJ0liszM4XG3Z<+*+!ChMe||Wu2ii`UcMep|0o(;)di0!-U?19^A^FUp{oKNEJV5|lUdqyYf#qmZxx6b9(vYy8tD?}wJsaUh7XOEbu(VOINvVelBs8m6H^@c<M>bMXq12fgGT9I80~eKas$n8ub_Swzx`+HRUUKC^<iPyg5GpxIUcdK%mOBm5RaA?nM%S_w!$Fdl!`2`n^~GyIKFq4adk{}Mep{f6<hpZ_YyEPkiE=*Tv>GRB@x`&Ok~U7P4pv1y(t?J788+eiHz)f!ZC-bR@p#S|)YG7FI2J8VN!oU4J|R-#4D-%-j?TN>UO?*30My^t_jN|3ooSkPyU4^)&?A~`2ufhf<KjDt!7+3#7pcAJ=jo5GaQ#7#Zx7H^@`;leyY*I*lTMg<lUk<CWhPP*`Y}n2eV5rV);0o=^at8ZrCs2zQf+r|ZB*C4)zahI<k2kLHKM+>zF@f1MEN-FIaAwfsif5-J*#M2IR~>7RSjqhnFKSAIUKMr+{>tkXA&*Ac}dnu6Nw58-T1-<`I9uDqU?c}*iSswc{-_9zQ~9Iou_!{8wbOw2A>#cfPzNKc}=;zpThKHg{haw3I0fmYz*)3Lg^U<Xoj_9M+pnKbI1hn)zyHN!b^+0?k1uRwYP_I;Kx#gS7}K|XA3Nwk>Qxq^{!afYXRASnb8^P64m-A5d~5LSo})IE~gFue$_a+5nKVL)R^$V)&Vz;L!4iQv0Is~m%0n4sqGJsmBA<PQ8%;w$z{|1VcbjB$ENasYzw|X{aZ0>t1xj<M0xd+B`3m__czJhZ7p$oq)luiFZUay643B7P1|lPn*j!>i+I~y3m61`-Hi@a>sL~?ulX%GLoI;ArgZa{QP{a3zrvVk&!eDu)i2^E!nfXT3I272jFMv40J{~H1{7kut74(rmRtXcu|4;qER1TacqgXXF@c`oe#FzMnY}cg_b^hkdpa2|I?uGDwyqe7*Gsm^Uwrsz=SaDs@*=puHL_#_h%Mo|#g^mkUg2P2;WuKaSGgeHowj;d&O@-bcYoiK5{H$2)7`cQOS{E3j-}WZ^noZhEcw0v;S1M`IaJO{-=sIuCT{j-`;@7@d;`C;V*a_OS5@$`xS!?rR~ZFHtHUITP#AD%Lf~?=4J}W{pOzJTbkQ4E;7_>LB}IE@fVWwRjqu#M42BMk=G8_m<s~g(c1Y-<5!^EM#Cu2WnMOsGdkDEjk>1=ow9U6-zOpt8Rnokhvg3g&>!Bf(PA#s>gE9pXu^vjcU+{Rn^~Q7RB!%N3G~GB~7#h+7ewi0VIHXhimIe1+NLROX#%B=WahOYa7Y64k(~_N#QgECp80lE87dZ_;0Ckfsy4&#%WX6K8A9Vn8naC<`->XsQNYxsR^K8tnmYLw!m&EoVY>Xv&ca^*+bX}Azt=Tqd4a_kZj6q1`<lk+7o*#(+^X%0WCDx7X)^^v=xUBqKys}&rNCd-l^;xDpXD5?{;{UlBg!eUkdGcN66T-L8%)7Kj9uULPT0W~8LIhIxv!eFEL~R6qGV4?&>kHi_v!``D`pR{C(gEK#YEnzPms0X0IT^Dj={xt5PL#JR#;j2^XT3P$f)^VKsjjs*Hh47N+|y@m@y8l<2|y+Nq?r#igPkcFY14?%+7uaN#u`~=qd5*8I+T8o-)o`jITppAE!o|k&4OCPjzue#j=FB<$B+8k3^zAN?o%Jfx1D@pI8{T^eyXbJn8|ao1cf35Af6-<#7z6KQuoWtv;a$!#9HIcl`PpbGf+wvxLV>Xy`~%_f}wFuYK>LzG2w$?tqU_+oh9|5^WjyEpHL|TUz+g`rgCdA{tiN>=pWHc$0@4VQY5OS6bo6~D2m_xPf=M_CS;J6hFiI&UCEXZ?8zH*+yy~SaP5xG-P#5@^e&?wg45JsrQw=?3nwucnZ`vFHweS*7SnDJ-0iV>In0;X$~k6H4LeRHTs@Sm%!JD9X@{0qRXFhvg(%e4z6nQqHK&x%0q+jeksO5svn`CVYFti{$}IqCeK$3lG0@9<ui3o!(6+JXvE_HA65o{+!Tt-kIp-BqYuyU6XJvh9W+laOg@V6rJKD4R+A<OuOni*<`TZnc+I=<ij;|6vSxDlR2H}KLia^*iBiCf`aO#mE$apH9Q#{2pQ5McpGk3P_aIMc4PJ*B$GDfjfLu>_(oft}Z&*R{<@na%vdyWQSr1P5JO60&@tCZcsGOD=qO|+my6K9{fel&kj(chGzT#2&m;IhB#@g>i6n2m!eMC(Q*M!YwEnRTU$pXQG)fduZ&9+272@6_0$d7@8<NDpCsT=p&2vb)q1tvBk?sZ=FcBmb>n1#yam3+Y>fB{W;_8s#ZSQiXZ&5+m}PjDt#AAkAN5Hl_vi)xB9Bo5A#x0}6YGQyOK9BBqm<e!&vL6_AP!#<A)g=8)?dnbV{=niz}RS?fpyn?eD8aZIXxC8F8GP$~0!M*ZT|q%x#&foU}vzer5VldXfg#Af_DcnRW<mXxfW=w(~TBwMvKJ_rV0@ul$xnuS@mO@y09@+mX0YkzSL*~P>6kH;*bVyhW-&UytJ7IQh~V^ZlCD>%m%vt_WUh{qzH5Wl*t<`=pCL1`!(<!AtcZCsFzm7Tn0M+t`kqX<9NFf<!KAca%NA<#e~3phYsUr^Q`)vEg6GZ_7v%ZH#jw<kTdY^!Vc1}2#2>%>T{$TjshTM!|J;fMeC9v5$$=7PV8EPN!yy>p)YE+yty`XiNzz85Q(v2lr`zpE)5$KCUsyg;bA2KU9eIDn3kR2>{DFk}fk08Z5}!Iq==h1UEo;bKA#gi@)baE|y`(vdLnFZ62zJ69Rn;9hJEHicLJC`AZM{`Au+!Lc|GY$vyCGLVLEmf$@_e+>p_AM%yG47s~Pe2mN%Oeu!>L*fdsJ#NvKate!>&|!w06Y6X_36a)LwzMmQ^U-rphFWi(y44i-R-a++|6zbXZ;c9*#^P3!{2gUp;IN&`P645=N<lEk?VTm%n!*tnP1M8E?|b737l>n?ap(pwT;3Ux|M}xEh);hPa?O;}CIXB3rN&r8z|?WCWJs7Z%~1VtYBgXoQ^=Y{OTwxzrw=auk@4-=Zp`MOKR)A@k)Jsrqx+PYJ&L3SsmG?YT7NmCi`cADFWcVoWJWwWuq1@)+lzZY1}@zQbmEmAdK=-;WG`P@-R<ssCZ;B|LJuI*1sIOh3Q*dHX1~92!nG{utn+0G&rzF%N!p~rERYu(VFM08@U7X$8uMNU{*_C1*qgBlDE?LvM8wzeOaiN$UD5#D@TE)4>wgcB4D^#ATiC?|B%M)9L5w2*6zcj8>EjG{oe}ireL-YqX<N4<;+&gG{rFq4JVaK2l!~f*wyvFcc&H(;>-5d<<E<s!Ag`T)#~3f}H?yD-;hhy&jy~?y6>u5U0pz|&Oo`zXm~TfiGS3t8I>&_G{6yMC!o`=?F&r*5Yziq|{kyTJ9rd6CFcq3~QH4o^lf1i?J6?iXhcPfAs&dH;5vl&+qy00owIq%fbO6A{K*!VD&`|=ZLpmhW1_`H7R!kxGjIJ+FB1kBrqGFbX@AXp}G6MNgOHWi&Dx+e<LW~xaSJO_lB1I-WVsx`Hw5eHn#*$XOd*UHA^^^iDkiA#}Ln{|DTe&b3?X-*TD;)#Oc+yn7IzAUk4WwY0Lnmb|0OW&=<N&!PQi9<5sq8{CERvA&64aAHGI>yo4bbenS(SHx3~Rg+#J5@1Pz;94;{(RuGdejmWAp+Mp{_IFZj+1@SSVeM0*)&>4feVKXDFq-xQ^Y8BPi)5UezgZczVSl1?E6b%1TO96%k&PQg(H{9{$CxY7ancg})01Hg_+7e?DHpj3EFaoeyi>(Z<}D6x@yVx?vk4L3oTfU|ua4NL<#4X3QoG7hp(?|5BO2z5T6vZ<=xs{a3guoyao>h=FF&F`@BAeks&b%wGEOmOgg;><EJx6dwB-ny-)8Jxb2k&2bM6heZ<hbRIpUXt4+8{=x~HYjPJMl}(wq9#t!n&32}wC$XHK-<(G>O1W5S4s)-qh*KP8&hQCUjWjh@{^(r%FX~+@y18(hG)P&@0RltG94orcEJjGRNim#*O^TW}3uyy6;buC*P2aXr0-}9f#sSlHM*9kF@Kf=O2M-PCxivlB#CHJsF}gwuZ;y`EHoo9Qlpv0a#26586eIr|c4D889#hZy3F(_dIE89?5Pi1aw~x^f@KlBNI|K~$3ZxYNw+*CU6ewdCYVg}{h-G39mBSvj2(=-e=$AxYrOMvGa2C*rrLIj&cEhvfOW2D4pVjfBDvgB2CtUZ%_R<rulex+kT{KxsQT~KwyBnxdUP@NNcaE_pD|yBoxHB=`z5CM4fl124*4-xU-d%X(i;lkSN0BLQM(jZ}u@C`k(JY8(0Cw!V^)Gho_XicdYJ8z#b`K;)g0D^IL$>GLF<P|#rjcr8_@%7()VvHeXyYPde*|F_;U2gj#q&lE7$2GwfD4e=X(QMOg&wV5MQ*8Lf{mAGrW@z1hm)mrD_0boVZJYM@Czus{!1Bn=aAM$!DC3nQFVssU7!-|H+<0_;$7MRc1b6$QGj;AQP(i}gk@5NQ+%oFAsqD*{(7_n`2pr(*qH7h$)%7%$YOzHbtEZJW@++hSmH>0@Gaa#AFxY<;(6C`=B#i|0t)1+JV&zIEC)=GQBPNvLVdhdPdVemg&#c2;W<8&N6|o>kSJ9u0=401SdVKTUR3K!xoatp3yZZmlpV1LsOXcf5IpreA+hKYx|(WDtuWK9Khr{=pXaNh@9~6m5?3{d8r|iBlT#9mAewD=PVJPur0*&7@2%my2sO<;&-OB(WAuxNFWC?(a3|cn+8rA`64DJ7J?d#Gw3lQ1i##*xaA|P);Q#$b>(5ms;pwl)zi8b?L)ah$Hzq@$s%saTcLiSqo@P7O6RaR1(LzMX>;n?HzKv1kSTST0lF4<8EZ<0MQ_(V7sY^OEU@fz7IuYMAxBvuDd=5cM$%IOHqhqqk?EFoJDh1AFhmWy%*ImkKBy0L6a>F$bbGrbrXz@i>k$90)>L>|3o^-)a&CUgRz*fY?)a4?Tpp1D3eS`QUis%1uTWC8AReKqwL;lzb8f#!ii8UCY!+c$K2#1XZVqYiNq^JjBy)p5IkJ}aiqG`;@2zD$8NhNsFO0#QI@kUuq>~~G6XyF6q7@sxvW(@!ML8RMq)t>-|DrsjV=6}-1lCdN&)tbLT1;z7*0>0Zg?}ocC3Z3U~Ob^TIMzYHEF0E>jG1#D@BtxFjw?X7VgXgG}Jwi8Gl02>0h1gvG<%^zP&~sda8>T#HL;u0*?|y9KXw8y^4@~BXem&r~fj~gbrKj(3%KRn-UU!uzl6+<W07(h60L;)(_<m+2_@p@^2wkn<xV3b(u_VuRL*i#9=t052I>KZjdt<mNJJA$CamH2zu&)Y$*R966+8rJo<&Y)y|8UxwGo#R<3Q{Z8bYK}GEbW^5e-NHgiAESn#M%0JUHpDW-*=6NzhL4b&oriIWXcaHHFr)alQOwt8W|ISiFihsx}81x(2HQfx(w-!;J}KTV~e^J6O_20s^Mb{KRSel#Kx^N@r}G)X!HB-_Yd(wa}td`r21bXKCM0R0pyU~0D+PIzf{nBc>blL&8MAS8g{f12I6{c93G$rL5>tG*xJZ7g)&NYH~;($d(E-lxIt4nk8l*&?k{%9B~_s{0ujxy-j5^(NA}VT9|!u9E1TjE%-qcjtLuA~!PN)3yGI~Xa!NCv832QE$Emv^=MdfDPG>?)wYX~yCYY=EN|cz%lUNR9#jebkjqfjjD3?jnoOF#ks0jsX0=W>C;;DsnVuO)siX28q2Jz`cl5m3!K4HuGUt)VgfZ9dTql}2lqOVO=yuS}oL8!&E_vplx&F&DCdxVi~^okX>f{4!^J>3X1-=Ur?3G`+4W82!hLJ|aIi~-X^`6*TYTK@EJGpor4uK^;d;icxEs(`+Xe0XNuAC70VYN5{Lv%Sfjjc>yI%@B5%DIcY@z@oTTZ^M^7-aecQ50XFpkNZd}%WO4=jS28Gt5tXNOV=UnJBkm1+bg=<*Ki{x#9LsJ3Wo`5mps*y*`b;j>gnkBbT>4&btpJ=cq{pvt{m5!9cx1hK1i-MVBJIR*Q8o=gaX!n6X8S=4gDN=$T1YO3oq+6RCJR@2-AEF${Q;Z+d*!xCQ6xj8yLLf%4W&IjOjLhDDoH|2mFO$ZO^slg4%PX6=~jP(Dd>fracZl=l*pr6+6Yx#)V>@y0SC>*wJ9-VAL)eI!GbZ7!pK-{sp1ezh>y>NyY%@DcHoKVEE`9R#D6z30P9<l7&=MGZ9sat6ZbUk)SNEbg2vHTV@t2>tJ=s#;u|1Bz0<#9c-~YY_JX81J9=#P4|6mO-J-~I8nPBsA%vABjH`=EOJEW`9PLumc0{`g5dq2E*p_-cJ?wjXw;rrvfq=5*h@>9jJ1Y*7O9KWW2Hh@{2ELwy+lQ*2KHn_SfZdneFBluM`JN|;`#SY+%L9S$QjiFY&%CWI<{35*2zAGHkvNGKR%`hKLJ4&vv`&fW6675+e10U2WiCT=q(gvLlNSwxSuQx^=Qg#)%uts{{?`_5>!LDH<ETsoJdgMw$}Ozd1`drLCW(kGRR>tlr)x#DB=N_UMgHcG(kFopsO4SkRc}@%E*ZRU21sU^jnuRiexJ|D`csYo{fVXLsSI8n{zOVHp#0bLC9O<CE|E$FhK(bp2A6Dj9?g707FOV^nDJYW%j~x8m$Vcm@z(W*sp13GlnG<{8uz#6=GgJd8jQj5UyphGA2Rfgk|_(VH)$;=4l&>Hn5pEMN{@j1H>3@v<ObH5~hdPFGX0Ht~1Dgr~I(%(P*WYfA!MS`g*f@T@EoY^l4b`_5;eMHUim)4}!02CPG?rmrYNv+?eijF6aJflg)?@qXWl@=JgknFX8&EX}RmXw~9U5)JH*A<@G^>a*e4?Q=tTbNUkGB(K8({eRQl^b|QQz<cJ{AzB&%WEVLF<cSoD;VFtNIaTQD6BAP1GR2&>7&*wNxi4W#>5)<xTfo@&jUb<|!D#k<MS^j}8(29zd0c=)nR7XU<`(hHWI7q&o)3Bo{`5bgq9?w;@XS6|yo_0C;y(A&(*DEcalX}%GGonRq3$)w|+4Gs?+rlCP$V9qAv*lF88<QGpT-yYaL5%BCYz^jcQdl1D*XL2|HpOmvq{svOISK2p(er7L!HH=}C6$sMVw0Eg4K6V|WLIVW4(Kiv)O+B>27<kdNumNtp=PGbMThgP`8f9JJm;`+@vszI3`0oQ+abdI=RcvT+BRLjHxgDkz29a#3JJ5AW=1Wur?#sp`K<GL5!3yqQqrMCyex~HKBpT7q${y(kjhc|M<*WRkTTm`@lE!z^wJwD48vChZug5*CS!T-REh21g`*FUIqOv(>PY1gBlJYXm{%g@x3?)~a~ZQI?(zVFfttITrol^6Z`$*Z3WBW^4HA(VA%W=^<+fSajzoOvR>7|Zdn3DQmP$eWFVdNDQb&5g;SLfT0{vA#-V;<4EDH+6X`<Go43BSDh$%Tv_L|GFW*cA7C4gCa!>=`{yC!Oz0G#qh3Iq4TOM-=Rs;&?aE`i}XrrcNQ#2y)?snUr~=eF|XK}xfeCHg(@xT4^o2?Fy4-kC8a3H8yCiDQeaT!9uI=Zmc06fQLfolvTmm$MFnYSDTnS0SBa1CSHn5@_J}uq3&>Hz`_b%QwAG2tnv2TX~2>Ow=FgjK{Bn0vSU>v08Zn<oj44*u_@N3k)Se!Qj5$wBT~{hEe$aZ;fBCSzpOq<-A_fXT8(ZgwCL?DDk>~a4d#(u8@^@bAh>gx!S$nkpf^yei)-q@GuNGQVwbLHp+kRcunX`kZzA9iCkx#Oj3kov$041pDEEJKdp{GH9-K4qY{+x<?#t4I%n>van&Rd{a1u&*2f!xR3wzVmEWqgHxdWEAiPXC#`M!)0Xb12Q}7ia`(z&}#KA>OQ4kDPF3c+iv_{6&Fiiuqas;Ei_;@0aQPPXAx*W;2FlsYI0rEIkZHx!Ygj6*)nRLNdD5)IgDfr>FXU>Q|gWvuSmGFPwEI}*L$#w1{Q;)1vt1$$nuc0kIp&~8dEl4G}s50r<qZY&Q*a?;U7`?IIz{X7k0U>%th&ooK^0E2IyqJ#%Phpa_o=u8Zm=?@N9~Q`AHBWDt=?Yr)c4%kZ<w>pIZ`HeunvpxCl_A?!EuEsd)0bNyul~JTwCETXeIX(Ee7c|mpo7CK!9c(WZ;Cpli>%&dcc<Pjk6%>b@*A<omK@rsR|SqlKh#*iI1@pH^lvW_3Y0%W#J*G{scoxL;*iq&`l6V}FT1nF(eR<a<9PF<@?Bp%j;~|lzKKjA#G~MdAOJAaesGUQ@-ZD`Va~H#2RZ4$h;3dqr1X^GFsJh>GKy`Bi@y61CZs&Kt$5hd{<<(mRM#fI<C2;~cVW^LR^3H4W6~87xoJ~1+`3`;50BErCT5Lg?MW@OV>G4L-^kf$4X6(>MG<vy58-r;!6)LZR)R1>T8#mh-<_`76JItYL)TkJDfePe)vp!rrqmv?<qrEv_FzyZy?8Kc`lp!RF2r6^Dcj^lS)vB(Aj1G={dTDe-hG=1nQlUw3jT`>+5v-D%&%Y((cq0{Yof}+Uvq-+h}{lKqo_lMf~JJo^Nhft<;Vm3NJ7u({axU6k`OGal2->on*|L6X7!o2GSmz2d|t*f^t~pJ8+dq3?FE~V&oTv$48(Z&jzBJlzL^8o`&B=?@LATsOBtEtj{++x|MvTEkNH`?c15UupeVnxzTHYdIEA52`J)0a9of$MhN^Tl47kthJMICvwnMD39pzSH8Vx5vVO&Oe4TA52omP++c2OKQdE%wfbT+|s4TYj1zjVulsrvYa;k%)Lm4d9M|LxAsXQb3nutwZp81_f|>`4yhSwYMd_1YHK78Y5IhiQ1f2a^wuLSViQqDw!3n)C^ni;;1-jT{XnWh@zXSaiPf8;u$2L@4}_TW$bH=HlciCrpuqN+}d8m*jITAtCIvk_@a@ay{Q_?q>y}+~{{i*ShLuBUA^T3qOEl3sP2iupBnp;;(-hWtTc9f>0Pu9UT`_s+P$DeqF5}gx)D9O;FfQNs$s@Oc*L`h0xhd6WPr(5Ne3q)+0emJwQ2Vsdoow7J6vC*x=lSvC@sIj}srJV{6%*$bD)N9pBg&8QOcP!~`DPuZ$z8z&gmGtA!&xnVRKy79(I%<v=&gISmM=0LJTq;Vda2qVd6n;~f{cg<gbpJt@rx)$3NlM#GzJQD`JKDf0&z7Zx|`#v{ClsbuIzU`*xGJWA&r_o`jglt6T7nM*|%+C-(|F&Ef*8G*V~?)Y}RR5Xv&+8#@Bs)4w+r9$ZFmrh5*aed`yn^?^2U|M7Jz=gsf12rOY$KY)qxPpxP0<JalBiB3^^P~&WqvW=uVohr(jQ*cN;qPc&EG2@pd5d(RK<O4qt<|2*n_%YXY->s@Q0ZH<ZJRNH=lP|y*j6ux(djroB)-m}>Y4Kvx|NTCg55j}n+=TG)rwSzlA5rRNzuuNRtM^=wL(m&Ds6r^Alc55NZ+wHrZToEeQ$5s|Lqf4LZF|0T`^gmocj||{wi)2Z7Owx73n7AyE5qc2ZiV!9wdXa)erL4^p5zD3&IX-cV+8vm7`bou#!DlOY10MHCJu;{|VR83>`uAMq!L|9+~ve)2?PuF~zsIo8N*QnZ9DW)U0vyYymva3D~byF9LV5sH2aYc>QLbATa1X**ap2X8NxzjY+nlNMS&_By#s3<K4QKf}3kViEk2O7UZU?l<837845L8h>C>(iG~d(ihO7SBVq(eT_h15dR$@?<&1yy9UBQy5O?#`_mj6PwBGSju%H*8ElZ{<S{F>BO?j1ILE-WL?AQ%@2R{{BMa3>AUv_V>ptk5k>6$IAoysCd9)%t=i;N95xn4FA;J8s0)l{@ermbPEo=}l>%?wpT1hfq!4YibM=i<s1EDxVer76WCZYj}-*I^mdKiSbYthA&6W|}C~Hfb&djQghe)*VyEm}6;!g=nHe9IY$omai+`k-Fkd-b1vO0itF+qG?vau%IFD(*=(WvJQtulC*S$dJabP7IAZ}c5)38G9i9a4;);qbn=eDT-immIAs_?s2!+h@x3HGzyFFAGAtx5T|SyN>&Lig1Dm4S(N)!E8jfN1ykf(txBp-+u8DPK{u5V66GL3V7?>1X#Y^Cdj0aquj|lR@vQ%ug3Tjkm{AhHKpF``2uCY3wJor46AodL1N4QK3ROw}9j@dxIM;C&@O%lOL>=jbCZMxkDCoLsK$@nxF30i}hM!|)Yi0n5O1~&fO5Sm3@9uXOqF!+g#7);RZxImP^-YyjPks4+7xG5U%krJdgFdq48qyvbAws8fH^gmDqU3B|sDDHsd2-w+KQ8PSs3qf&87%N2q7ySR%kLk~@vH&@B{eJ(YnG2UADe?bS!c+>`;1jhT0#U}<@GV5(RCTSW(#}gPDV}A3?*Dv)A6OWhCJdTW^EjOp+@?@oo*q#;r!f<V4_}!YWYH7>$^b*e{;58Xvz!0^=y80zI51?)nsM0hV|qElCH!;+`IBzieG`bA9kkVMST_G%rwCr3P%cq;c(9yr#$JNrb1)e)84j|6iIY_D-!ef2t?qAKzq92_aod|m`QN9Aw<EQ`YULrU0y<-)+wTm`m8S4qQ>PzzuZPz6{K+?C!WjfGO|zC1OZLh_;Y)O?ivkU|Db0X0RGnvu)o=A{hJ#LjeMR7E5FB=<ug%Ju05qxJ6i~TM*@BU78*{k!uuUMEnnnc$n$WD0*~vL+xk$jcCc~A9g&US{c8E*qDv~FG@0A7fUGcb?*Ec5}-ys1dhdag^v!aDKT4q9saJiEEQSbQ+Nyihobns9x=vRd|(ZgQ!U#M!tKS~li?6b7U<>^1<k~?3A&}lij39zy=Phz!4PBIZyv5Gm7viOc_Bl9sR7@0su!Dh}z`;MHD6?(h`W*U+ptIFGo{x4&@RaO;FwFBV|?pq{mzy{Mg_wSoSF#}x_h;>jV>9+`{9o;^^-+eZyjv7y~tZJ3O?kMmx>=0Xlz`-U?jr_XZ3t3oYQLB;|bzO1nA8YHBs(KTw)M7p-Y&|WcQ1B?Kgi24m<9U`G_At*pSokxA*HeUUohjF_7ep{*^7=-$2YEDg=71CXorH&|l|yPY*^5pf>RlYyy4uJcm!bxH-*-_sWJ3P7i~#WjHWw%r?W)nDxy)FP6Ykq!=)8*3@|ZLPI03C$-oqCW$is{I0|H)V$L2R%vO{z^S}Llog?=ERT@#t08%oi{Nu=~7ejBWjen-qbm$0z2lsdf8gLRqM=y>Wlm9-K+*!~^IGDuEqP8_;((IY$%Z3x`z2*r2*<0+M_Uz8<p2cf9g+b$7R$S;3DC<)6x9ft1q6T1iiD=1_LN4yqcso9C{XLT}D3vq7>aC{FwQ*+7|?5|JG9`?aC{1b;NMuep9f&7mw*WdBm7-}PdZ?ooIKQVmS5qmVHU-G5HL0J`{DUeos(V3iZl`x1Z-Uru0CMmtltCvV1D<O?hyem|&_C)4_FrsWpCzJ0Nan&tXX#@ifGhbib8YHT=LPl~*+avcOv(*``;Y(nE_2gQ|M})!r4h)0+@>P!0p(rUBTG@WVsSilBScsL4vzM0dPc92V4sQSkMrv95^T+0dCFF|_!nSQs2hq7{eO3d=MMr=iP!BU8qTXou<FrTWeN3FEiwGJ%(1uEXa_AmWgf5|-^GdtQyumb8Oijt$=?nI~+acV~&MOnsL_^);+*CB$_2r55$M3=Ow#Bdn8P#tOw+xJX>xtui_W}J^8MX3jf@Qow;{cbae4=GvyEcNUpca4>j(fZBi;wYJ+XRNGl;X@UP-tXpanS<m{(Ft)ZH-wUeF4DS!dMWfw9~)p1X~#Le$O!>pH{2s+(vdyfD8cCzs^NolJltW02h0KHW6tL&X&Ck1cbypgjhn11?f)tuJ<vpAUmckf3L^i8(c!09jE`zl!3nZHl0Oi0znS4=pizMjEU(#q+DB|D&TXRp=?3pB0kV4L)vNzBN$+=;qwkG1a#9_%3JFLOb5o~+6@tUmlo7EZr;Y6^`DMO;@ox}#lHq{6?fS$$&RXq*m(o6Ns$>Z7-aYve4-hjT0PDKW(GXEnFt5v9dBnw?Y?EXhrzwYI}L;uBj*DhOReoDDl1=*1_8jak*E07ESX@;*)=VNA(gEwkks2|Uc54?4B|s24G`_CIc>zi_1}ya2ybZK{e!F#n<dOG8e~Q!F$30g19EtCW<pjnP#ID*xQkA2gs)^TKMy^RfY05k8LzgMd~+EOnRaWlniVC^_Su_EboeTUjltATb$dI4bp~qdZ!jJ<6`=DFSvkLnJlAg!P<)Hp>P6da`NB^RdRAk5IS=p>a?}WdDvZK1uUHe$;dZQJX{Hf_jEl9Ag`W*Fe6z9symA-8uzw7a!2V2f6%$+DsxOl1_Jmash4P9a4C%EV(Du(~2%+EC5JFEILhLKxV}Pw409I)$XzlY>us1ZTAw2!wd5kY6_gak^>>*D-%)dY;@0I4qYx=BGYF-oYet|5`>H{%CO<sQJ)>&cBULdPK+7!w6s&j;y&+!CNmkW}37z?16Mq(Z_7h`>uCNL}cs<jcJ9+wa_C>87~j8d>XsUYlW73HYx_CM5n*h3{eg*f3(C@9@TF3ePqQC-Drh>X%RLpXB8_9%DsA8eg-GIWkskz|?Bwnnz6sX)l}I#=*xK?kHqE@bDT?XQ-2nx7}+Qe?dwLvj>MLzwZx9E66W&cNGAxxWA1H9G)M@S3u=lYC|SPwR5)GYlc69EDWpOp46OhMXi?qGF>=17_q3&=rw{ra~hPp?}B9^7@3NX?psIL$|`&Uk(_I*Fiki^m;ne{C(Io6x9RGb*mQFJ%OqNjwGAY(lt;7Hc)^<UmZ7~CCV3SQTQ}1>bLnq;mktxP4`(kTfG;#!I4axg(8nzey+U$oj$Fqw~ZqU$v%5g*RJXZv)~H?@H^w5uuHILS%jnmd0qaq{4Sp}zBJci`R&`im6M-F9G1(4AjI){I1_2sO^FrIg}Z5Q4oW9n!gWsIAm2Tp(}0MMGO}_2hESZB{_vvQ^m1jmD)r>-4mSt00F}dWWjJ#+K$k1S7I{xhEtMr$Fp#0+Vt>%*4A|lzK(;y7KV>|c?APnn$Mj0Ladd{FL>1$dLxgfjbh|cBmXtcm+8lb6qL~rXEJ#pH$<tZaAA?XD#2M#Gg7zEL>cZ=+wCj&bp3m+K?K6p099_dlLWweI{HULhJHg7)Pc9U+ynuaHK2NX|jubcu$_wB|^-d3gX-PJ3(w}g$yg|3}zy#R<>=sdipRjLNG0^i|ZFtJK>`={eLFKA)34{#izhx&$rAM?H>HClyC}JocbHocf!Y-th_!$)!1DVgGSuOnB<8mw{%IYIgfN>Z-{d!@iU}NJmrYHtq>##33L)e^wey$bBEwzISQdSR2RyhWq;$$ex&o!}=VC&>TgSvxHo6-@%3W?1Dmx6d)?+S-wP#LsxGzQs)M&KIdQ2yOfw|~(R5nHe<VMPb>PFa&5lby80dh~dJ#$BJ>y<f}2Fur2FizV!I00%&kKzDm7RPYjF#OU^&mOTAd8OD0NIGO4MlEBgr0G)QaR+N`F=$bGBd@)ENY-bK=(})b!7lKPa0}i58;qlPvkcTGbfF(^a0;(aJbOXW|@P?3xoEk=$<smkG&m<I}0h$p*WZC{}KVAzI10irBBm4~sGUSoP-Bl=y3rDy%Mj$G1+vP*V_1!_Cj_NS*mWzyj)CpFcHa5*oMlJB4PId~jtI%{!807?|QNUP}$HMhHz%zs(ll2ezQtr1_UdWaiQs-MSU#FXiK}G}oSO@-Q22Dltnxf%z+2Q=z_-`TCYE-1rPmI{BVOX7moI=(5lb@_N(5Ypa6`fy;A?BG|`NJ~OmR>U@cyUrC-7_2z((-?!nw@Z^Ph|?+m8jaV&ySEQ6d`uo&h{(@+nx#Op6LC1;Lf_mBE_Pt+d$h=m=~?ZN1B%f^H`<bRHuLq%X<U?dSzJNS7RO6QO_AdbnIt9nbHu0S9dG5<(nt6eDG7I4rf?Q$**ix6pn}*0E3EjImwDK$cC|;j9x4tC*%fa8s2#*5WDX(!=&x>ulH_$!AD!pjTm(EOdyLvN@B&ruhKDZ;f319u0C$q#%D~wnDQkRwtZURW74PqHp%NGk3GKQNY_ffkOXXy+VSd=Xvz!rFGU*cs)jP!`t>u9@P{bNI>NQA+s*2KwBX`L8(c5@D{FeKw@*I{!(RN-fJ%9+J*Lr#V^)I14|tr{ufx=Bvc94ON8PKtaI$Y-L@ON59U$w1x`kzp0FFUw3PAD+8mu^uQ}7IIc>j+2=|1ghXHDH-#LG<X<wVEq==lE=f$bzuU;|B@2@8#pftitmY%@1u4KWhUt?5K*=6yU=#GFw14_RrY4gJ;C{Clh`#EE>N;GiLItnTM?rkZjQzknKDDiSMHI4<my&p9|Ewk+t8Wf%MUK@pe!V?z=JAO1MEwqPv;R@wOZ^%~JS)Q!k~2ZV*@)5meQqx-#G;#eak08Ij%zsCyM7Na))0Zp5mxGvHvv99$Ct;{*!FzSxzva&KOIk<&PptcvqJpOAgz9H(`OchsM&n;=SZP*gqr0Z@%co*!q1q+CiefeKo0ZJeUyt8(4?hhC#$OC+GfgpL;uPnO&WFL?&S7#cE#^I3$8X!9`{uxEkogSKl<4f2wOH`$3Iw``<iY-*io%&d98^dNgRK!ZKxk&MB77ECw#N%xz9iDnnT-DyGZ<&9_Zovmrzi3F!7<s?+*|3{ul)grjdQ`T-6k?Qy=cY2yv3ZKajUT~sDgVW_DhZKX57vw@)F;Fp1Z4>^`bm!c>Fi&at#EK6P<44npUL(`5G#22&c`Y6A22vT2zKy6WQdT^a<fiJOdlj=|D|r3ctF-lfO{%Oj>K!YEugbB5t-2@Qxu9@&EbRyEN6gg9+6OFab?^-i?RT48y|r}n&ypX&@lpvU39)I-bG?b(FUMwo6I>l7Ul_w9F9_bevNaQ(*P2Q$2;tg+^_Zu#((Pa|Lh>F>wvy!Mz$22{U4dmxc~T%(@f!aa!olh;077+Gk*(vUkEjmqRH?%DCJ!f&m>&|8%t22(rLo@#Gm>82t!f~&*r5$QnnQ8{XVB~S@Cvi(eL}l;4Du(-*45XVo4Mc9u@Fi^3au!3X+|{M>kLH#>YwS^R4wEf7BZ`wZ6pvx>Z$~Im<f}#pvf*K_&`UR!#1&glCh#s&u7otRgx_iD*|XX&?nF6L!FgDH{jbhTazAKKQI4#BFC<$RW=vNF(h&=A%pJ>san{xsmXD`aRnSCc8Qp-s&qPIFP?LYub@`?yzlDNFtYuPE3lLyTEcWAKHJF>xlZ7X#fxaM|0NN90mdN@@h6OV=*|d^Jncy|0nIsX)<Be##nIYA#A+GQ%|RtS<`q6T70V$rdn~bVs6VsvCMwUvyk4~;Tb23$`Y%sIDxgTVTk`!A%y(CZ%`tnI3V=YkP?xiXxTF!E`AM!xm?OI!^}&V7}+?3=9Ih{*bF7W<KltLDtPkC@25`O?P3V3ZlRG-wqL<*bK^xk*3NBV35d52l7UK)7W;QP812fmJ7su%BxisfC|Hi7i$!8J=_#2>b18Evh`ltW8h3q3ZH2K#G;vFrzO5a)P>)R#huo31y2#iK>w$TRKm{c`HH-=STS4C#xPes_&W3%LD%C18fLln;08HyG{0JNeDZNu?el3BZjW>hbbUpZ-Uo*t2p3Py1&HN^F@+n`hknsWm0y3RgCthpKru{#~vE8&(>~!9A@`vDT_?9$E%d3mYzTXcfBqaelyeo8qn>7svO+`O3y{<ZcDPmPu1!k&GH0IT77+s~fI3)bs^mR$TRcroUgm8B{Ez30PJk)AVuP4sMLerPoae|S|UWZiQE`YLM4M%uI{y&yxK0{R#@VKW+N7hn4R|&3QoQ-jM`OsP@JBAL+x7!y3=zI);S9JWgmn8<e6=)Bt){>1ZLs{U%IA&5ruyFA_<3Uf{pd=h6mtHD?E7(R0jFKFR`+d?KDceg18zye_k;*SeP*>6BBzqBTU_TEVxP`ZJD2-|0hQ4B!&Gk6WnrGl|z{zi{wv-^bix-V!>qz8+oYWDWu)$>0Cw?NXD;$&|)Bf3tH?5j10RiHk>}EzU8EXn+lg;fbCfwYx8<NdpV-Di4>6{@!f+v0G=aL49P_SGkc`vlg&~y0`P%0yh;qb<HajHft=fFOf8k81e?|Sm@;Pq*^_CjP)M`Y?D1za$#7uv?|x>~(gif`hc222A;G~fqBwZIzpj1%FgRc*FO<)VS)h84!xRKwgmsdsDPV5FWJV{h)TB|bf<OP#bSh>jCy=)68ag;xpYpy3$+)Y~<nPS+_m<XjggQ)~`x3!(N~+@(fHi69zEm^S()?W<#ZcIZE~sL54Raf4c%3?UB4WHw;b!GD(d)isYE0oq_>5wxBiu!Y5pN#Q~}&YoOF0x^0Jr}|EKmNo+YP42gB=YBz}K@H}e+=6AZa8El&lPkGwXUndstXob5zQN+5oOrpT5>-+3W9ZOq(t7$$pd|KIc?zy$sWDQ{rZ&BDVtb`*f)<D~)L?)@Gjjp|5-$v|@{3IMY&otir*&0XC>MABcl^_&9pN1SuPDkL!y)Uu6X{<~lw_Pb&F8EP3`;maEZ4Mi7If4xu+%Ur&UyyC2Pneb1un1TP#nG^M-`{fD{lA6O26-(ke$}~Zzl8rp7$zHzs@z5ZlP=A6Kd6*)yJn1EN0<bXJZ`77;U<gTk$T?2<lzOLoNTke+hckwv+=WCyjR=XGD?XqRcFeht5;5_;{fE$aera$osP@2#gs?!EEZnft{i82-K@Vn^NhBagV=0XwrNe&iL@GYTFOrQ6M)WQ=s@TWHA<3B1^V<t+XE*`g)*?Fe+-W%w`mZX6jIU)!ujolbgfp?dlnb^@86}f|<$23!5ZOo$GH1VDX<g6uoDk{j$(9ncpe5Z1F@nI&lKzUWL>gfnboMXaa<Cv8gnD9&V}^SF2yl)xr1?4``3CSv^4FlAwUsO1Ny*E8MxFc(!!-2h97pX%It9Wbr=i(P}^p(cuETRkixAv8BRTiTPX*{kmU8Enl&&S5XOvbeiLufK?DQjziDZ`Og>?$lP?X8m3|wYm~uUIm|x*x9ba&?&e_m4&o-_xCVu+CdLJ8mW^TD+Mivc0QtwR5y}z$=UNZQaKUlulVHG>?&z+@_`g&}uq#3u&!-~@jx0>ZDJ8}yP{61=U|WS#N+<4!JeA%;q8&A~PFhr&zzuW@PxemzGq%CgBp_P(OIxPS{t;dkws~qm=RU^2UvG<TLJguz$$$0F=D7PrqDXd`djIsNT_8j6Hft(5NX)>LrQk>Hp|Jy?K!kbSXLP!N^1axQ^lb^ntXqwg2nnJ7FKv@8Frfx+m!hQyM6U^Y?{py0tBByhTZh52t(NB3Dm+f)P=Graz2Lg%Z9J!MUZ+ebhFr%Yp`+*YK6(k+{kh?427kAbkreELcf_!zPn=UteQ`=Y$VWjL)`l4IUcDzL`FsrP;F6KFm6oW0H;XL;^pi~lgY9>g9Gu1=CTbNUZL6G$y$1oLUd?SCf&kKIf_{AGRJ`?e(!w?rm}__3sNaDH5k&oHE@k}hrh{h>*kT<bq;7)iX$@#|g~SnUf_gH<aJD7+YhBy!SJF!)+G5Jzayt}s7~F{gUN(tei{xxl<w^UtCj=5-)}7LFevq7#h9{^7IrW?)UWLgg_NVTJl#kV$rea0GIj<#db|ipA9%m_HYTA^b>n57U8>EKr^H{F)mBMK>kq=!RC+f#s&jN$2)<tV|E0L3lSeuIAWHHZX5CzvYUY!bqfE^(Lpw=NVN5+>Iddu%uh~f$5l3OSZJq)SnpKyKz&t&|eiW5Lq9;7h*Fskj1$84_`Z_1KiR=c`+COZ?S8SLQ5Dk%STxfOVT*kr~U8e6b&zSP;Nm_(K_I=S5<R&{5Boq6{?N#dw&8&13TLv(}QGm^1yMs_RqJ-KfNgm(ar;&j2ZG=FgT_{}x4#{(YoJ8#=4IDgR<1;ce3Y}D{@qMkMCT2T!|Lv(0pdnKK_&5*el|333?0Y-&{=hj#`qcW1pZV{zkZC5@|^vGbmzR-Gc#*NO;$9abv2)tU3(+`r(Kh9Em`P5|Dk6SUN9_vHJzTwme<8N}M*#N%Tm&PspM;cTP&$|=|Uytmx?~F2Qayi86IYe%)K6T+8WR<}t$#ElH8O+)ZqCqjxxa`})1pG^0XUKS~B*A6fEDgMD3?>0N>DZc_Pc;;6qsvbEU=~pG&P+0qA;Q?voi8Oc+P@;}FQivHe5p?oBodO;5)zdM-=bcWk$ef5V3%}TSQ`$O!c`%+tk3yFT%TXR(`t9D#j1S2s7mkNy~Bmr$BH@rx-~q6>XHbRnl)}8XG|;FUm_fX2<x>(ACnl4)oe`xg$l%p3*Dp;3~Q^*u?~EL8mi?3R~3|9?8(4!>}|r^t2Fh(S55Vbs9071WL6q<1KCw<;7$ps7$r!w#x1{vMhEYHQA0w@vW+!ehWX5&Q=|#&Jek*nEP423CA0!Sw>YlIE1vGC!Qe2Dk9xfa?5Dyp#s~@-7T@4&G5l>dhY&;0iolXY;*AH^x$6}>reQgawfh|^UBji)&o{~k3>XR}rsL-O)AG(4^WyL$4YJj(aEN;#ssFxTZ}j80NE%|C(i2*zMq!nO5}N0Mc_8Q|2!?9(zaG70crvAP2t*vrjsp6`7aJfmQ$3E;jtlaKYt(0uE3z-gLnq<Rnf$;|WXAz_k#RXVik9}A@rb-O(i#!>#5ma;O!SCiGHUV!3N;c?y{Kk(LyCiHW>}Ra1T>~S??tq-_+q8-Em$M@2^vV(tgN0U8I}}#3wnzprE3200$KsQ0Rd)noh}f0I<}~%N}LGFrc`&gr(r{hC1@PjyS6jJK`-asQp%K4D&6Fv5(oqU00l4(kpPtdlmH&36Nm}7O4-oW6rHE{x0B^lt>ux|W3z5+p1M{AAXo#3W^m+#F)Z&a6CXunrypj6XgK0L)iKd>9=?nZYX8b|ld}+JyelGgfj^HI%61wV@c%suW8)mN<#}O$vLWk;-;*oyEWl^vP?J!?)uPlQ!)}+~Pd+FoQlr<a{ev$`84V5+A|Mbt9e4)N7{~}1Pmj_Hyq+H_s@5D`TpU~}R0D*<N#dfyM6j#X7N5(_H{Z8$voKgIZS@+1H<!?*`ug^JerEB?qrcQ>7G(MUvbNt=8uZ74BT>djLr1GMA55%;3(HiMr6_|1MWs#<4gdSQ)pg$&5fmtQ?b*!Cy1N=LYr(KhH$VuWYsuHY%_4w|eWa*3)oCp@R40<s$+|KYB$CR>>`V(N2-Cbi6zevVOXr-EwUoe-|FN42NSMq@CyGhsfbSvJ?U;Pr3@L2R2$c$VeN4_lKV`~53JMYuN)Z_b#!YS`Wf>W%i=O{2h=>CMf9uLm`xp5+)D9KL{i>%99G+oAm(o=>utSv*Zd`2SW22N%O7XqO*~b~;SczW-I}->PAqhZ_8K<AEqPmF+Od?^*ar3%n|Gw{C$iJ{xwb+Wg{n}EyU7sKOdZ$dC#d}+Dx7?k#^Q$|I-Re5jHm^S`O5BC)QlDzNQWIXSnR%rxzbJPoc8B!7!qJLh#_HrYRu9u2WS`qLy>$X$4?4$Ej!Si6Ec(Vo8!#Wp)nOw%^6(Imh^~+e1Vt2}n5ZNxDG7_9tYlhOZz3oH!$1%e7?en5!gw?kM}ja-V|~sW+p6y@z%5QbM(I&hkM(5Pl}^I}juR+LL9*~xO<e`#5M&%4oQYcMS@@ynf<mDgk_ZS;qIObGqoJjeGd4w4^dv9(^Pc<hH#_ol;Dw~qgR{~9tH4p0lc~)OcV)7LnZ6d&n%JcMQ`wP;^YJ&NIc_PI13`!t-Kdp~Dj8x1mc)y`W{%Z*RJ?Ta_FKoNm!bX1$-^#M86?F`r_S685Hd3zouSq8;R<stfCOEPEmHU<7n<8DD?(klw)Yk0GK_^{ATC;xY^2h2+AX){oULlv7&Vcw+){JI53fuoaO5O{GT0dgF`>Q*To&oC_dJs_;!3_lYOPzL(jwZn{aifDT46PDNQJPr`fgAvS>%p&_9O6^f^T<qH~&z3751+h)Trr9G`Aup!h!3Sc(CQy8fO6qD@-Fe#z%$Z_ChrGH;P%v>E(b!kC;EGybL5M>3l=ifiyiyZ8HRw>IU)F20|Wfz3m;K)I&t0i?GB{#Cs*UuwbRr&Ncr*cyZbHImMMlnizO{Jlq*D`9xe})yhr=6Goy{jgZ&t10=|^n8vJ$L4c{Xc#ZlYQ~`1d2m}Qr1T+2!g%tBA!g90{^-bHm6^UiS<`ZW$?zI!Oo>}Pup52WlmrjabPnPs*VhxhMO0d5rBtZ+eZd`Uzfr}B`xV3ca#J)W=6AyUqkNcYx6Ts^vQQMIQb`Xvcl(hhdW0HRYcpRZHp{M>J8W+{=|GvtuZq=&^#B1t@Ka=?%ZlzRq!P5mVV7R@DtN8g;rU&6GVONB=oAf!dYgbY+SI_Vvw|3X#N%gz{F6TLuDzRB`xC}~=e!?6cMqQg$`j3}i18-Ld5Q7yM%Razx5ebGbK30wsK6ew=xlTy%Nb?;ODR976iS8|!>HTH)D}TN3pEe`Y<Bpe-wAkcA%^GUoT0v#DD=e0F7Wo;m!WuyowPhHT(^gJaYtyFF0qUj~cdbi}|K(G7QCaLF@;9Q<M9Yf)Zl<|uV0zRGA6U-eZy*}qE9%UN!D7zNYHfF0Lu{?8U-uW)yb6FQDCW-jUO?`G=+R@^&T*jZ;qJPH&8JCIyO#Wl%ud`FBdqiG=4pq>apbP_7bUoX6gXC!Zogj4<tdJB+_+Gkh!_=Q2C^s~9-pR?+iudAe1hmnOh^Ds3}j?>hbGKIVERM;ASOMukK<tmSCzNBh(J`?Je?EXK;Sh(G8}l6&Qsd`dIx&W04dJK(jlJXE=eQiL}YgkRCk-^F{-}v#?ySm{w7U<YcH1iQlLo}9>LiJyZ5Nx?x#8)G-bt{)&{q1gCYC7pPt!xcQx0kTMz+xLH68H4z6al2@jsdTbeehTxvAm)(gzArryiDUfmVBXTmO$NKVaX57+WEa@*k*FB%J@Nhxhw9K1GwwxAAW1O8W~E?M~JzaWAqPcc~Z3NY?7BKByxmo_>Of24&{Lo`p|%~QCpK1FjvDJ=qI@bHKeBv1Ws0ubI7)eGZwnHaXm4wjKh<W#_4B&WA5a}I5Op|lI&Wba8gYT}2QF=DIi1eDmWfJuL$!&AZo&9nUpjQX)M$mlRGXT29f?<s-JZVNhrc3Q~D1kh95G*-Mx0um+QzBTC@qH^ulDP{~%-H%K9Ia)sti{BGYFl%{&(|THBVNrj}OJO(h*xhVmwYt|9k{U9GsctV5@o?DQ>Mh8>gJTUkC2Rr<2dl=jO9z7b3;{5cB>)>FZ~P1aNN(iBw@*0iXpWBOz3e+Z6&>kqP;K=&KPtntGb2Q?rb<p9`@|p89?lSliW=m8_-;T~=yWw!VuBd*mRfXukTl6}<h#C|k7e(^olRxf`0ZE)MJSG@<92^wk+EM5!=$9C2y0AT1C+o)h=oacVaMp`kn?sAV_vEgVqui#kKKq64c-G>@ibjt>s_@-F4j5NMu5p2vEs!bPbBTS2@HmerfW28{-k3ysN^Cqrx85*l7(-VHRO<Wt=<t>ulITWcVOa0Re$(YR3fhZhF73FhYU=s44EY%$Mp=D7hX6EW?~nM3C6hFj_j-Hq$XTEF#0MTDA>&@1cmNq<M9ig2=cStm#U%~ZTt#m3%)*^-k7s9T?0{K+t$9Gj3{xB$_~0lPArzT+yQfCn*fUQNCt^_NdzU*3bwl>zdF!Z=?gn%jDB@iHU;VeNk^pye&6l3`XDP$hqzk2cgr%4-M{G`lg&=KZMmok2eJFSSuJ=d42;5<73`qD>Aib0lWFo4J;Yu-eKJef1y-z*4(UFf$T#Uc<7F9Q5s86;Bj~}#I>{9PzbV|cre=mH|6p9pbxjN0UmJKzAooA&m{m_>`fl#EC1dti*4!q(UnA@^JSOOz9@)eoHS<+?@9t-vPJM8J{c77#&&kv2tK(W`)#-5U>cUdBoR@eY?~xjgJn$cbh}I0`=7Wl-*-?L${I}Eat)+=xb(5NktRPGngReS+4B}A?E#o8YYcB3BvYBlqy=B(XcxBo8XV&U>r^JIj3GiJpC~?zgVNhc6E8ptqau1I*0hdIAvT+4u-xN+Sti2`>CgB==VU0Uc;gdKc-Iww_W2z`aVO2T@M0Yy)Rg#9o?7FCtYtM+0>hTsLqQl>py0B@TUKNk1>U*t2h1jR?bWw}La~Zb)HK2i+hD2ag_T~So4-JxD`_sse;c88!c{z;}7!h*OIWNSF^3%{uX<~ipl$mhj(skX|3U%k=E>RVeobl8A>cNjkZl9Pe1f1R)PGZ7d=s2F{01&fxsj#V}jk(_0Jvaq8a~*LFpFv$!5uGy%tA<FK8jheqLI{sK%UliQGD~ANA+bJgBQLMWeT&cc%`5frLp#f99_R5Q(J$ND|Emh_Bq80}e(`IOF@j5X8P#Gu3TtpDz>Kxw1alm6p}d;zd}_~Os@6xfSzaJ^I;Bh=TPNd(1dn4_P_C*|A~8_oFp4_LyU74!(J(6V%VroW;Tw5rHa2ejYSc!uJAZTW93?!h_j#=fVF3nA_t@>Ri____k|>n@ePa%>1Da;hWd<@JR=lkUH^s2gG}0|^<<G?05$~u$+Rf@(cn?*BX10{3aw(9AMZ^H)dn5wQa~4U7aEB*aeUUwke6-_ZYL$V~b7#)|#<MlqAb0`gFmBbD5LZJH4x_)dOQjA7rh&MS1n3xX>;O9a_U9~pj+Q|!hKXro8q3Ep<}}AN9~)A`LAg063IZDhcCaLLgT5!D2c=YgkwGbqAHQn<fqGaoBcOH&dah(PN}pgQKyy;ZL+|xzLbl^Ecuwj9Q6qx&koPFy0oV&%Gld|q0N9jYxVQD_!xpkTGOwvMT6lx{{fLb`61ohBkQxL{;GaKwdbxnV08Lw7pIyaY&f~+!=NvV1-fnoS=Y-?Y!^zw?Ie4m!(t_+Oc0cQIif^*xcP=eY6~X1CxiYrI62pG6`&-G-z)*goY0`EBO{jXN(oB2}4sf?~bpJIx2C4`n^XjrJj6|vA;E&YqlpOM#)S5{SKvMTu==ggJEp{}vr1p2)Rm|rUq7!Q@a?##ZgaN=J4a*^m?nPLPfN^5=F%mK@v9=Z_y|BVk@CZ9p<q1g>#Y3ceu!h<Tc~@E?f93WSR`Ey#<z|M9m-t|MzaoRY4S?JBZn!~lViF+guTaY|T9Y;5El13Andb(06zvjZN_s0TxqeJyc#~r&k|UaaN4#>B(+x8CgN(9^3ZFuv5#}05$zKHkX3Hp%ggsC2<{&b;g4faVh3L<gg_uB%{lv~v6lM}2^y=V{$pT2N++pmHv^7csXlIDQ8Ddkit{_+|VCs5<v?R;eV#BzaIMWEah%)W$r5*BmTIzvZb5k~=3)u`KX#{eRH&M=$)}Rl^&cJ%w2_)Y>Y4u?-{p_z+OvN&f?~73Lzbg+jLe##?(_+Q_TJ4!l8$_@M<wMY~KnX_(T}r1#1B*1}mW;i(CxmqZ#-fG_&saci=f!|_R}{2##@T7CGsbdI88&vWDc9K}hRbhLSK@cI=9a3P>)j9R;2A|%jrNHLV!Aka{a0X{Nz`3J#cwL-WjwObMh*y&E2DKI2oVaiFKU2_9D7T$fbAk-4Ad$j<2>i<Cj|z7?W;0^REl2A#=%JvA-ty90HZR|lD8T4-4AH#Mjlp{PN_uqE$f$Vl=i2lB(jm*zy?d`z<NZ-m{V}V0Y>3f0Y^LqwS`$RwrZOl*}EqS&~hr3)49xSLVb=Ch(e%a%bGNZaV4Vi({48MFG8Vw1^=XW2%<nZWE6D&6E@RA{D18kBh;U#et3P9=VCpWZ|2mxR+Ao%m~sVqXrEU6WCeiVqBRK>OV+saaA#}5LXMm$0NQ{VD;g<9cq2YDnbP*G*|&w4Z@hKNj?YHhHM9lCtTP?7S?)vuWzQW9NrH+NA8iLG8((sJ%b68Ey+>BU2SmQ79<GiIBkKj&|5f5R8}T#Yia5amu=*#Wo6z?wC!(sP6jj@5Xj9sm7&Ks(RsL*%@M<$C9s1`90sF7^@U`TAn^WZ_5yhnKg^Czp0yKPMonk@nY%Pf;)4EHZPcR_ntjc%lTvz2E-Gov?JNMal?E)>ZyKj~-Af6HrCEc?v!{<E~!07Kh$KMOsO{X_Gm1mmlt7f}ho4<OE?gNvy%zDiW9S3O0P$^$t{|Vj#gW=Z|O!M;DSe-Xq8~p_0SWg^hTDY$<!!i>zoW3K47?>C&>DJSDWEI{ZV_Oa5+21d%u;E*>$X_Y;W0q!KONW!{h_|dXs)h`3y>AFRp|+|ZvLC~q{zS(^R&UT2Ys0?Sfvt^cF5F_pV!fh;cF=@nx~QdH#6bfT<K+z+aRQJep7F%6Eh;&xAAD=nM!DVwv00|@aT!czdH)|fXpIm&KFRaDwt}VF^+Xc7fzG8CHVO&;pnPHmEwNo=cz>&m2bobCR+MabUmf=1rmEIXbFmDutS~g?FcGOHJ>_8m&>!ViaALG`^%O4ITDl!h9g;cL@up}=yE^59P>i>Z2+vV{Ke;!>l!ghZq+Mm_)I}pKZz+AgNAe8-Z%jm4tnZ`I7n7ZMzn+?>M0?m}s$*^>=r42eC$VFmK?VouW`*Vx<8w=DkZZM=C?f0|Rqv05L2F&qpTsIkfb(8^0Ihj+rU+|0WjF%;*5^O%d6jx;Myy7-XzLE_GvBf|<<RTW45_jL?u!z<WFt32w`>@k6VUwHC@W&}2!<?xL%bT-j!zjt%@?vwDh%>wY3;iRMM6y+U0h<rF)<P*%-~1Z%W-!a2Ph-Jq&SxxbzY6s+kCn)DvD7^+e@OwI0Kjno}>;J3gNCgXK|PXMSTy1k)qU9JqQeNu)>gJo$xh>GNm8`5(Ieo=GQ3w0p#!HrF&|8Gt8si?5E{3`}UA4R&Q2;@5ea2N_ReNmQU|bN0It@+vGfgf}=Z6tTHb2;7zI-2?>sN#+HO*`XdXW<XG}|{j6#AH(|)+dB&f$<f=g%!d7RLL@!8~8hz6$S%+7Y`6Mr%>RRbC(CuLb=qB{mr~ih%#LSN9va#qRz+uDny%qX`5@tGq#)t<n2-_p26h`VH(qCZppL@ZI!pMk|n-iO;cJU?+0+#P^hv=9d&WC>OBWZ=+Ui!((`|et`bWp})HS`bV2W3IJX0arzq>m_x1F*=Q!sjH5u*{$ibm+EgYNnijx9+%cw_nhT)R?=~R|Jq@41vup@d%430%Pz|QGX_3(sbOWn{cCkr!B-glo9+TALWM2ygNGXI2Q|pHlZ;KM8Y@LwjRtTf0Oi(_bP*LpolMa6yLFl<=m?<@tU-2v3e~#THWILH#pOumrRCHgn>~99<P<$Cu^J`s_VkqTJ<t7kSaXlqu|Uy&A+GaJ1QW0eU?JG-*#snVWLut0}zcwi(T*BRG~`5OG@YQ0myQ2GwYZMhKUvmV2QG@vNXvtRK<1mc_J+S7@AP|seE}&wLRO0<#_?fYTf|i(Vkp^XlrdY9<ewICBjTA1lkd*fuuX!proK+ib+buvJ&acJ0HuNFY0>MduyqBVqvfwKU)-p7p+%SBV58w`Wb|;<cWqsbs(BM&nqqst@tT%L#R^lJv)!BZJ=@V1%a&t5puhsU3ugh2$LoCK?f)Y*{?<`z!EKkTxrloGP6V@jnCRdB|z^kG`m!Ip~v+Ch=F~~2ecL`MYo?l7)=k!#fz#8Ys~${Pq$!}-^`(fxWu}ew&2#pam46VvPHBCpHa*LJ9r^HD3y;E!b18Ge%a`G2=UaEPllFZdX6obng*_qL<6D0VXzGgHu6T4cHccnDE3@q&ZFNoVZI&+wM!MzVN`52^<lSc<102k%=2MB?GfPB6EiRniq1rH)eJ>^@^xJ<fIVlUgXCi6vC=L=5%f_0L46f^uA!H%$P)6S3vC)K7Yr0@dH5Y=CRW@~Rfyta>X|pk6)$c_(hL}?VoJcWML@;Id)m=tftXR)v)x|~!mI6r+$SE%Mrl0lYU?{<C0eht)Czj3#Ed%wgSX+i0)T6dS}Rr+ZKI`-sA%B<dDo>*TrWjq@w@7f)+=Z}V#}%9ya{Q|Li=933qY`&cM*3rUbFv)!Mi3l299?P3F?{`+23IRsVPnG9kS8d$Mnw&CquI!LWz!%lNmzE`=;PuB=9K}p_~S8TYxaNf_980CbR_dbt!JPq-bWHd`8JCRB5z|q)k?REg?IN5S(g;VXRK$O4AEL5Uis&`I(~D(*lNsq6=9H1)+Tpn1{5Bl`9~Vm4enhN!~$;jW02M2osHe&}(=@x=Gq6c*lFVqQy^Dx85zznbw$%L(C-wKsa?mmQY$AFRSTKoDn;_-`bS^ni{8am>tBRWEzGZX^?68Mi4c+0$qIrS|O1%%^NOJEbW}6=SBuglLbJm=}NGe`JJUS7JnV%W2UtbL}btWhQ)9aDq%FC_k`!6sM)P6RESXuG03(y)nYRrQ=i3eP%=h&sIYiIiR?wRW`zNk5(@rSOAo%7-qD!Ap4k^ZI*O4=ymwQe!7n>sylyaXRXnw)gMu{O!73c67mSA!l}ho0ORL8jT$0N<#N0<3c`Je+lrgVGsL1NSro8BLC(k7rEWfOr&`Lt7IN%|DX`4O{HD@EIC(G`G$~0EXCAaA3tK!xi<9aD%ff`e&nJU7}<@Id@r@y!a&vh^yYCfy(lTpt1e~jMjQ6+Sozc_I9o>3d$)Lt(Z2omhTK3Y%*1pd95K+66x_@tTzvLD+hp+~FryWfxcQJg9G=q0rEW}>PFGMjIq+cpxx$B_eiH8^RbMZ%4nnyi&<Clq`fo8cM|@K&)?tfP8>2aB9|DN$2FPZ`AzQOTl8r2NH=;re+Ht?1ySWq{a;o2nL*r_^wQN**kgcu*&OahA>Z81O#*z4hW1P6sjApv^u07HI|1p;Te;RRk*GsfSGnK%;s`c*swYnH+YVu<CG^vzwuku8GX1wafQ0LDWV_QNjblW)Rt_!g&h`fQgxwbw74TGZ#E!M6<^m8MPBm7d3a12uo{^*QToo3qUQxn#jvJ@R>y!>KGPIOZA<R^=gPOkY{lQ%z*S9?$Hn8fE_anM$a+OHiuCCWlGt6aSFH|)X;f*ro7IuV1(<*yfd<IE8)@pM(hzz=QYt>wc`dhXCN6Oxd=N@-@_$_D2vLpgZha=vw{=v_I%-ksYBvL63HcoxRg_EJ4I|V5Qo`n&RTUmHZd0E!|$h0s|r_y9hv)z%Dz|7?F!R|L%q2#4dM|&Lt;wigKn{)!$?i<=0hfO7xM;=4oP!qPD(tgrPkKrc5qPL1Pj1=rKBv_y?WL4hL-t`w+Y_<NuhK48kPSS9T#CifTmgAi2*D|BLS&MzDp6#@hO)RUe(JN`sO2C$oE5cFGs2@Sz4>oy{S|xvnR(l3tT>W`lZsKYi3BAA8A950dwk7;Q4bm$-sV|rLC}ho#OG;e*QTUWekkynLd?C(Fz#zkPu~K@9h)9i`FtwZbpX8s4JotxSY*MH{*kh0Bm6OhExiTjQk^2PE-aRQt)oO(Q%Yxtv5IGLj2IpHzpteZ>(Wq=6+j(rZ+k5-vz@P<;B59_$<~;`s1`vJxR8OaKiAuJx_}guB?*`5d1*#Q$X4pBWbT|E5N7MA1&&d4AzEli@`~?S7P-5bi7OK-YopKFol=<cjUGu{aEGE9on3GM&N|a04F8zMFywUlAo>mPLd_}k`<8&cNw@osUQWW!h(9Ne-@FnVfw(=c}69G<E!KoZ^S1YXT+%p0+`8FfQ33eTd)BNV_V^V26*O}E_V;XzSND1_}(t<;u(xU*EwJHgj1`0;894$KbHM4qucStRnc~|2`TD!#%Se11$gtc8@xz(rQvm*5T@`;jCuLV>r#!p^G|IaHBz0q=`V%IgiSg%rQxvFL`~{|v@2m}q|GxWu=`a?$ySqH^3i`K)JDE9-=;}vKk-JhD$bqRKpxTl@n%R>ay2z7uaO9dq0|nIBMq5zcD^_C*QUjlEWHf@3UO#qw6t%QXfnPDqz3dYJbk(_+B<!1r!)KP7?>0C%k=bCR(g9~w1n4~@?`L-oY*ocCZ$(eFC4cHK$A~uB*bg)(}0R;4@c!`S=oOa?b{t{1fP^8_U_^X@Peb%BVrY-6fdn!G9z<wvtMrx!XTL%W7msW+Axuzejm?dVCg?OT}~g<O<+RIHYsozMc4az5U3RerR=Egi7pKTxcy`O(hMrHK!nST*}$*`03kS<0q%qGa(5Bx1>*9YF3OLUpl`&dm%siGT-Pa$CTnF)k^ud@gc0jL_x3IVTd&WyNd)?#nAkkae*FoP&SoDgA}Tt}jX||J#80bKH@d^SA))+#6ST6L^m=c{uBT+JpA`~N+nHOL7b6kexTOfWtPa_d9<AOFg)LC(s)uaT>^zP(hLpsUt$nLXODqGa3H*s8bnedEX$xxO=M9c+aRl&C(mUwlj2yJZrV}9jg08X=O60jhITx)hB|~lc5+5njcn)mkRndRgs2k3sW?Ckt-3(P2aH(1WdB@Kt)?+G2Y^|k}ZDB>Yrf7)<z{|Qqv~EkfUWxxp7bgH7)kRX%gU~MjTFBXs``1A^`IKU?_HRX$6O=loj>hNEe;NP{obGpkwCRY>TbR$Uf;<3=fs^$;3cD`bOn=j?L56xi-wie|JRv5+?p6=!KmT5SQ5nB<r<yy?Fl+3;<CL$QQ}mLrH$%!h9J<n#B1*i^4?|1MhE`j-L1gFt6PlE=h>7+?a!}v`Fx&FSXvT~&5mPc9gL8D2{F4f->Xx6=*(sEI7t@bPR+qjPv={|bn=3r$=~b$tKn|5`n~$hp4rt%t#a^tEfNxdj1?F#2gnRq%8^FxD!FzZpoWu7<HoTZr(c6QpiZBnPIuTisV?&?vafkvX_4bT%E$`X(WFvYvU<FJg`spZ-*U7x4^4>I-fI~wqzFpJQi-J75D-3#J0}JWhRl1=VU=VW%K=G8~sRj6bj_@?e$6aK?B<hE)NE;B{fF1vE?6`4*RdHp&ahpfWSq~Gy$=#;xSlU-LB-e}<;Y(&f@=@v7)>jsm0ziJJ^*Meb`v$hI$d{gGxjyT-wiT$k;Nl;b4Y5b7jVP|7s%(d3AGife5AL}F5n;hZNu8+B!LSG4+vE45{*gEILCx<q)Q)VT7<_)^A{J8a=J_zb!em#Y7zG{Wy)STc(j>YE`vmZ3Y&IPxVuD4rFcSB7CY<Bx|7Zj?2_jaSGCYLrL}^aWLvL;2&ypgg!Y{q}?+dDoKr4q)Cq&yK4&O+mdFssgeD%rGb%aU<DxmT0HxWwal-<;o>3U<4nHsYE0Jd96#Ll*w4Dw1;K;|MvgJ{)v{hR0>cAiRO9T<ZmH_NdS>s}@R%5O2*=HOX72g?0kWarwV*ZsgM)&Pdnf(@nF`pWh#FLDJtGDHfqtwCXjcJ{BUl}wtb6R#LW0VOB__WrXhKy^BYhhe(k9KFTe?j~^TZMOq-Okf*Y2dKW)kV&Q_Q!0a;R%YItqDI!Z$^fGPlK^uvgEvte1svzlDlx}lmu8|G%rvP+HOgh8=E_K_rYQnh*f}wzDKUkHPDrDygbj^WNsOc^G=P}Qk9IIoSHWk)gX4m7SuiO9Wre1I(^Rv~lanSe>S&D`EvUdq$jC*AMaTx!ut{(lj}Yr&bU94`s|cKCCj<mW`?+D@L{MlRBsTBqbkH31CZS}uFqU~IF;B;&O{s+%C^V872sBxnCK>{xQF9)dhPELo!zkwnxINv6tfPZPCK&VB*zjl*3(IV@bzVjR@M%|7_kQ$d_@0a#S698o-QIrIrcu8klnkq_y4fA{Z`$BnZQI&#pWj#Ysi<MHcG6)o3);k3Mq(k4WDyg?D3=+zP^grGhfuls;d@o+%)8q5^?i3sjxQlI_|2Bvla`r4;%{cm^>?2Kh(v5-Ap*f+Qh|7Lc5oOqG0(I1)Rlvyc^vu92d%~Vu3_z58=zXt_-K<+jWy9n<Agj5(wqYD?WdjW{@?#t(E50kCCBxvA@tp<`p2?2e#>8%QKM?qb_k(v<xO2-eE9OEx5veHxf1$2*wJ6BWGF$uz0Gl><Aw|$?z(c^_jwS0{CbBM$XcuY>$})1Ir>6<soeeD?Xj{}3;)|={f^{^Z@uLo=g05e{aM?Eg?rOO?RP#MWpDR#$0(y@W_GB(>SE8&+ZZgfk>TO!d>jQ}0oyujL&LJBC%q<W6&e@vqc?2V#jfc>0W7SkiO_7^<8{lgRaI40RWZA3e6jf-s(U3nSG+({89s&&w|C#Y!;KpM!To)Af6D9C^Ys4Xt@Qn~_q&VURPI*IqkNBDgm2|P2py`z_Z0GOR2kc2*QXV<9w_#+ln=g#-CMakSFhv#t4HTuj;qgC{Z|xfz5<PbtmOF{ZvbcjvtR%a78Z*nBB3-G1wj}@nI8xUZ~qkuyw$mK4Afc3E3X;c@Ko;b$$&J+-hbG3^pIeeH)ngKWD9Rky1Qm$Y{9Y$z>!Nft#8#45;xsf4S9TW6OAHRh%h10wZUC9cC;N*OEeT6LTE?Sd~y3BG8}$R6Jq4eDH*t}@=*L1Voo4Q1OV+h_Z$EiET1q2faYencOaga!C7EIl8{ntjI1M0nMz?3wWXdv@WKc!|DwuTPpN;uz=|jSq-Ny-dL$7ER6R>orSRUnbxwR>iOi@{DEOfe*K#_fbJGAdsf4<)_F}i05gQ4_9zundFt^H#ozy<Ws3s$B<S2QOCfZz#H$sv=Kou&p5PC4Er)Xg47R<(RdcVXvN%yMB3n<c39Q{V3WyDep4ngUJ>b9G7zO$HZ+W0)E#*Z+nW2YYmh7D9~Lu}e1BnU8EuYQMhD3sZhy&e{xUKS6H+gG(zSN0p}TCwi2&I9_fj{HCuTa=dV9(`gbS`vWc8e$^k@5xbR7XxdpU}Q>zu4FM56YX4vub_LRn(%9FCF_7j$5u7JpD7xh-!P!?ai4EDn7>$WlfO%A{VFlTPB~YQzN(6QL5YHfB_b9L0y$-dL1nwasI=jQuC68+`Vf11NySfJzGZX6JswjL0<DWl3l7^gbNd!ruHkK;;T}^{y3Ur_L9$`hWSL;XS4)5o<~6y}ho~Y08$sp%b#zK9Sd4rwWw#*WuH$>7rExSXaXj+(nfGTAvT@>VZ>LCWFp@HXqiqT7f!PGF)iluUlt_8N6|41MGR@RBR<{VT6^<f3`%)&2ExXRP!HwDz`7m7~vymToXoDj3L;B#L^I(cS6MLt#WpcdKKa{tMKN{Exu>YVVgqR@YhPi%u4z88niV3|-z(hb@9ijui<2&Z2PW_zPr?}wY2!PgM$R4Cgg-Ipd{96$>RdD(N@|;23DqV2u{x&v6Jrtbt;UZ&)<&1Zy>Y56M^wXq9cK|=|0i-5bmL@vIP0CurTqS`)yxr?8rCw*fi4|Ri4^jd7kF^}9GBd|0!G{7k6g_HJj)zVf+V5-`he=&BX_#3^HCb^}#c?a>I<SXPhnq|{M$4OTvY;#yCLfH2gc}xG@7GB2Z49E*H`XegVY|9r1yMe6sYCMbUmIF+=)Dp_XWK3(Z|C2}`oPSc%2L3#&4LS+wvyjBHVYuICJh$oP=!?iCT`1lY@Ei2g=PMl!WERs>ZuCE6eY)Iz+=dokNs5Lzhl*AkYFNS=eiyLAho)@gmDgt3R%rrp6yK!1k#L6e?=t%8I9vq$3pt9%d^3;33DwV4X_EMSvSP;ot$s|!O5TmqW<w}GD9&OyT)o)3>R}8>f<4YRX<>;Q38sXn*ABXAZW&Hx95uqZ@$mZs#Vy@|7?M_S{Eq^oINXHk;c*+lBu86Mg$MNL<j;|!ObE6J{nC@aTJ~FH?&FtZiy3nctYJka4wMY4z~%73}=m7nQEj)*N`NGKKzn$OVHY^WMWW#o}g8OTagl*7$DtCJEr$%I5o*HoSfoQpGg#^aSUxb-S2H)83wTPJm`swZkTRPD>sDQjq%!z$l`}XU<lDP+NM7tu7QHi)-gPE&DL`XIE^yFnd46?jRF$T;7a-y!-vMbC=8=0$P@B-oDc)@QH<ru`S`2^P)50NnWMou5ByNN6H9%GXVCiTP{5EP2K#&~JB^FdiPtK)bH-p1Bawoii5nh&8U&h3p~*ik5%+lA!1MQW_nz#P{8>`ws&)cDSNVGUN-ei!Yit4BQ$p)7Hl~!%nSb9<+rzj!R7vKZ=Dwe4KDV8@_R58HT%MRsn6wQZJhwdYQy*sGVYgb-BjoVInAfCl;75=0xWyBTbD%5%W5j9Dp^YN-pZJFpMs19U7YYB&>clMN*9Jy1()jGd1dL*e6u{Z$TLM=uD-1rf$EMHit5-~(k;zR{7O8ap+jH}ydzC0jyf1laXvaECo+q4;#T#9Y#;I*yiQBbfmDxm=>98|R_-}Y41K^y-70H<X=D`Z{f0oUCn2iH+@*&zx^;OrTB@)6woyNM6h}unAfPft-8S@8&gy!Vi`sLa8^A$?j$<L@(rNBR1j+xvBfda}6RXxZik8jHo1=78gJ0H)L9Q;je@|-McOe#Q_Pj;8CC?Q61Rm@jbfC#{Tc8ykv!4oP{#bvo`w~Hs*XN{1;g>RJtJD-_26GnJ^Te;Qo2FJnYfJ<@V3p^ylG_arYHpI8R(JEchREuk=Df4QmlB=%@37})x<NBv@K0u)ibkV-tZ5JYX6-$}F&7zFI_9kMvy3jU|7pj}~#3^%ew=}`eyu3qY7}$nP;I>+Sk_<9<O3(G`+kgf`bNAtCIA)q$wHm#!6^PUz(*??4Kp%e0gv8~YkFWQ%W=_sUQk&Calv+Ic{(TeQ=g1mS|D#02=1>cmF--P~rYy$dY;*PI0i{PLxIup-phaSmxS=UC$6_|Fx;{Y?$wdXJ!!rPNthiZXcK|Wql<c(uZQk(|1ByAW)a^AUWZ1em@Ft5kzi4__W=*AXlwc!KwoMUB?;t81kuO@;RxavLSi8|n<+xm$2QvEbiSHM~Hrj+;rNMqjvkH|sXM+}oDe(G`mvcz1q9r$EtF+pTYtUC0WGAE7CKF_!c-?9BZm>JB`goSvl{oX6Cw}ad?tdzg;mBaH<f14^ODn|AgVIab!rtw#a;8)Tg1&Lgj{Cta!^pQYdb-;eFdvUEi9B@T&9tmRXvn9vO%X&R#sX?)aOLVi02b@jz*!;Z#j6I*sA=_TP-TphJZH`+Z2~5t<`^{T*}gh<m1)x90OPNI(h(!%(gDyk&{UiZC2)(GuuAC+#=`GmnO|N4H`f}*ff{Z>af%idHnGOYfzJrHb*y2Jek&sGb_hogyU>`c&AQQ%7*8<CPJzqG#iU+eX#6T#h7_kZW%HXi-;Kw&NFLl^9oeGbw*0=p^s9Pq9x9QSy-c?u)bAsaYzRT%r0p_v?+fOTVSVf!p6|-bknByvzq8Kq&!0`(iTo6l_c}fGbzz3wRAZ>v^Z`TTV&!)v&SQm;`DVLM$ZjjcIa(z#dFMLP!jcW-C=p)tfAJn>r2~2N@(_ldc6Mfx3|U_ALP7Z<mGgP{-m?tBBcBncFV!wXo#e8wo)j}$XO;%MYY|_VjG8w*hE_GQ84I+UmgkH$9(kDnJARmTfI}z|dqp!dX;d>aBeN}0(<%_=mwV$Mpyaet{tuIz!<ptdA_Zp5Je!Cj?RQH?lO1#Ze%efD&P_LH(i^{?1IVEpggR1?ktWLOlp0kJd$nxdiC~M5#|Xl4zpiDF#2Fe>HbD#Ns7HRZnQ-$OwcIOfTuC`y1JEGsTt_AI$H0ZF4vgn;YEE`2WHJ-a`W)Fv8=`5DxbdLV<=(sN0F&?cM@lo)QPP;K9({;hE0L?#NgE;rQAtb^HOSyMHM+Y&APYcLV(?XaJNY*I{{VV~ggO!sQa$tp)i4UBKkr?c;=&+Qw1jR!FsE<>5SkEgDif3(B29`5@Is+{H_J#2%jf=qLui7UlXP-Mh?m>lDJ9!K2?2iz1U6?UrA3fA2tBbDQ*)rgilW~4P82%e)`0ApAxmI3jtyyrGxybbX}$h`uH~)i*`?R4Buwk(Wr_}rL9$<^J>Zq29t#XbVinB;H7ll;YrI7`ez`A*{M)JG@+zG$EqXY#%?4^jA+}Xv77#Lm%jbZamtTta2gKX?_xw;}sZr4gwt%rx6vr(Fr>b+Kqnf|XBu{Bv<0n7|ilrU@)|VPfMTIRu0R{jj$>|RZQ<*jB5u1j@>newBIPNU*<xlDsRV&wz#2wMaSd6dvDr(o75}_?CwF{TiE;SSOHb*q)AruV<xnJ6yzbzhUHSJ!6@0A?{2Nu-zixrfRn|+*}nAymG(b?D(^z1dttTRwU(H(}oTcSJ+Ed8xyzD}E8-og(4Q8MBfO1cA7$puNG14k8`ni;}Lqz&!qCaYUgfN1W&`{oub;pOZ^C@*x(Uk->o7Z}t%{Ama+l-<@HqO>v)u6)a~+hPT_`urHRLyr^)fRuG(>TqrLCAOJq5S)C-_I7DCc;zo_cjlXtq3-n7fbhMQ6Ngjy*;4PSBNeyd^c;0hT%>VHQ_$gOL9I(!^agLzKaO_Sx6^pDPn*1BHwl_)#HB(2N;{`RVIOn`P!ru5zL%dT`QN}1<1m&Na6k0p8Mt!>i(B@5X}hMc=&BH7Qswh<mUfD07uP#1X)04+n^cCe<WnDCh#w0SK67G&Tj5M33G)Jcv8+gF0nI#dT2MZ<qS(|!u+U{<Ye4}eBo|Cz-{X(=dW|kxKi;b!X(Z;M4mW)sy)fX_*UrJP%>2c|sx|1^^40BHt2%kfTEpx<4Bo(o=JD{9E`3gldE2*`;xal2TBF(2p`3G{W^Th*`eS~+21GkFp4SjPA>LU*3x*PKm>B%C8u_BvT3N8d62fMAy!BbeR)JEJ`(^-HQY2I*XWN=n_D`5tr~#K4;Frj1!|Du<SU+Y@-G43`8E5V(E}@U+3Uzx^3L4kUYoyN$_x7p}BY(D@*J3d4<PPqZOP@1qq3ne_L15?9WAWBxoHa22o6j(ga@0!Wi(v-XrnWeYnvrLZHeIZF3#!8wy92E{mh_RMCW*DDqAeD}&6M~|VENHb*nFt4oP!G9@=qbXhq`pu2}2^sQFDrrgJ9>%=A^U{!cD%frb^pHwB&TABSRE$TV=VLZAkSj!PHd2y*5y5_T={^r$`rs1zY1jeH*rKEq<JTr6YPb{Znbf-B(ZW7cjBkkpMa%qTBTDWENA$<9D+vXkbBHB{TKw=GPLusSw82Az#sDp(rEd>0S3mxtUg4D!LvJtfi0T?$PZi)AEQp@+2%t#lYG^R$yu)PvWh}%YT3JWf!iOJr`JXxnH5h0YjeuQg@XrhQIf3fxIYWLpn#H4u=~-x>VQg9Yh@Z`uV$;WBJ-K<k<uT8ayn_3Pz|Q#)*NQi)DW+Zi6cy#u*1XRyu^jr*JmEt5R0*&PN)H7Zr;}j(ab+APD7dO;15nefc9=y7EkiXB!;))CqG#oQ$uny~ZSCUzPOVbh9p^Hv$%%6ODf9gR733rn(i~0w4|=e}h{#dM5=M{Gr(BQuYtx-kB$tDF&2(mA$cZS~{HFNmM!)ISWyw{nQ?8Wg2m*!d#8f)4lN-@w?BpgFHI*qjFyfc7-i!99IKX+%te?`1t7;VtKpq6c95obg%BW+hoPaN<+=*L5|-52d{~^4h*^Nm;tr!TTV8cixEYG!@wHMSCbI*se}$n@L2dTD714)B@?bHD02JX0Y3U8Y$h#VpAv6pG@_biN=7gcU7jf=5r@XgW?gHa=>_fk3|tX7)&Ospj>&i9IIW>(oB;<f24NpawYt+tp>>dwm*38iChOVL@*u|w55_UY`(<m`#U(du0Q`6V#i)K0+e`uSv{igfENnObIl`$Mf{%%TjLd*Kd@@y4b(mBk$R62K#voZz?%I$@6w>$Sr%wlbI(DvojJPs+28AHNYljXpAs50IEx`ip*=p;>6Q$|ej8LQ=ndP2PFAJQ7l#R2V;zNO`6YeT&qpfV!Okg(I0j=6;8~ms9XltRM2`VU7+inpc@Z1my6g(!6&fw1wZ56FYuX3y7^_?q(L#nJMH{~mAa<Y$>6$MQO+z2!o?g!{|0DAa2I6Y|I1N|O+lg(+H+NkEEfK<Bc&mi^&>7ZQD4O)M`$NcljKhzedx4K5SgjjT-(1pl+7j`=<Yv#OSN3^T#!*N_%cK_kn>64o#!q~yv4;&Z{GvJ)PEAJ7~Wx;o6kl4>DGKf5!4D(%n$|w5VQ#XE3>3rY4=6=2Vu#_o{D3#SL1OeT0Rg|%p*fHD-GbkLiB{sSgCd6w^iMPg?$@V}8sNj}A>8Yj<?aEkag!`o8N4jjWG-zAL$4bO9)W_e}LBQ{Evdn-sxYH(LTd!V{sAOCGC@T|Ohs);uxG@E#=(U&2nz~((gGj>5Ix9a-{?aJLVzdoqU(Eup8PN;u(Lk&Q@#!bSzJLz3PJU4}H?APRjIY}0=uEJM7}#41hEKc^c`{}+`w}d9Z*_lppsgZ}3tcB}NVU)H9@5h-0Of>*baPc3cE#1r)xERpNZaHU`0E?p_0;gs60_O6VJtY_hoMx~i0thl`8ZB~rZ#rL&ri~*pH4hXY;_m$o@i=@L}5^`*HRLyW2S0nF2_Q~G(a$L&7;;{g_m=c?hrhfugE$sQzbaj7QsRc(1aDDysp&cxe3{XD(l>Ji*E{4)E%(Hvp8kIF)S@fAT9V1I#aKjCIKp;-t5~S+LZD-blvhUay}M+w0UL>t*(Yw2cKqz{wCi?G*8DJtRHXdnqVAlhb|pDVS+=UUsoZ@G5;aTsc;qr224jCmCU*Ixh-4-*h}^Hwm5=wTo!-bRZrss0j%+>hgqc1R<I$}*Dap4J`u<F6W6oU*X<~B%7+#C!UHrn%5G^7Ye60ZhOV`i153V>fjxzW*@#YA15~9_K}Hi^Xk+tIu0b@T1Rh*`=h+{^B=|5mA7z0SB;iYW)2v5Z){YQwK%oZXJ7Cv>)y%c=lfN8m(j<fqaG=nS;~YRxJ(ATh`QT3}M^LNfQzxx^SdxIf_GpAJs6rmMjyRJnMX;F<Yg+V972&#`WJ;K9Gjw$#6{S!8p>S3)ZWEJ0&bqPkj-@J@FwlwLfdxU7RWbeS0ZGZNKf&La8#odsCvnrJBdNxpWO8-FE&0tLRy4CiBuXu=6ja4fwnps9{Yy6vG;T?>bnM}>%4XVl_%v|E4NiOC1}ti#$Lq2F<LVX=-&H}W*Y0>4Z}ImEW|hhfl%zb)84fJ#UnW$?h+ZC79tO39w{~Q<`G+mWVxL?hk>R00+DspHuF>jKMC@c(8&cXVRC`j$BbJV;qSm`rB+>SB)d~dy1d7-XN#WjE_w5!l&CiV?+J_0ifl)7<uCiRjB)vjn=R|e_7;w2DPC9Xf*0nfgzS{JPsDX8AuW-_d<Q_j>g?QR#-?aB&{oW0-)61tPTJjEKlka<{Cdp5}p0+==;{w^`SPMT6_tNJ2XItxr*vzIJREG8gZfvjbQ6T$0Qhuhlv*HlnoNk3S?4g?aa=EOXP|v>&PM|6-#3&Y%jB_cZ`y!J?cRrG>f1hK4uJdjD2TNbON6~#qrp{@N{nJ@x=^E-&{V)EH?MH!_AQ2r!A5<AqawbPqw_5xxzQQ1BPppmSe+_L-8PF#*5J7ZoLfCD58Q<kb(Z{>RSK^x^$gFMbZ&OM-$X)%c+-Cb6Bq(_BGkUg#hr)me`tWG^NasA-n<jQI*P9<T&1!qR+olM}F2vc+_G%wx|5FQI$A@`)f=~f8>RQ7I^(EK*DwBtp+fVNQ$njEB4NTC3Uv3XiX%oJUA-5Xab&q+w!qd<hbyAX#s&(z<QcW*PLl&$g=64*kne219sa8s<tE?@eUn6`LDgo|VcD=N0WumkyS4vd7LYeh+1+P17?{rZglJ!{YUfzZ9H!^Ec`dGFW7t}2jQ9)^(j;fUV(^xOE5E2m&C_}dp=lN=Yx6(a`;f=)9OkqAM<N+8^)0<UBo3!SjTChxCKf^%!5RW1IZcUPr&MidywP4z^6~`~~{krH&diQIbzgXWm4}JTJ>&G5Sm94SU_6@;8H;F;9nVHzgjAK1&(4@D1y~3>$$l45Vi`3XacnabDCv9oP*ezJ_lgH}v>j{uds^+sXw$;&HLzzqilVbLfmXuA9UCQj>KlQx|2y+(&{%4GeSb>Op$!wyNz-fnVA^vQ!B``OM&`1`*R7AiMZqVYjs5X-3YQ?SPy;!IHs1l1E?P~VI&=A4mQ$IJN8@^tOs$%zP`qW3M9%9?rFtWip?p953?i&6GP`~hJI()gjgDSPd%GPGn0Ez)9!aBtn=C{k$4O>Rc7;D!eYToz@s16>!37AzgHrlQx{6_1=Hm;CwO)D+tVaZk6!^5Etn^sVx37Ks4JZIQ6s4^6<Q<4mDVtWw<+}><rGOx_$WL3Ez?SGqXBJoFPDes3!s|4IbB_L(5%Xy^H=}M=2v&0heNbLSn8|UgN3+5EUlFg$M+ljl8V9%F8PoS7?_<%2&hU#<8-Xzrqvx(|w1po5xy|o4fFn(S`z`CYJ8$R7S$->L{XI@zb!m4Jlx_`x}4%%9k56|d>M{#}-zd>sMoQ(G_;EjVyy=3ihJ}550Ka+{ulJ(L@ZH30RqG+KEuU1aY%uu{WHX9rzg#4<K!L?Ee20V?VS$Y_hL<e2rteLEUk1b&)eO5e+s_cX$h5#LG;hYS$RH%}Hg$=cEXaTc=6*#b_gB9BT$9?-^fJKTIys-%T3_xz}L<Zq&0x_iQ!@yY~FyF1jls~}e%{^Qh6N6Ul{yEd)xP2c;Sd>opCsHLy89$4M(?V1ce0IHsy)}>T%xR_1#xgh`O;vPXU1%f7^JE4NJzcl7CrZM^CMyHLA_6k*%axA_yWx&`K$gqd{?2mWAn~1A=ZFj6V39NXN>7;cyOqP_0*c<>=G^^gb}cqs=E5*rBt`{G#$K8ynzj5wJkir`Pc#rf<_B*mJ9!q5uMw*gUBOJ)7VK`?Jv$ybq@$5%>|)W>?ucNI4N4Wbw~_EX2=Yw(3r2*L-w+EM3N=_L$af&CTw94ALhv`97@PLH&&r*?=G0K$u=6QF4Wevy<-cK|k{aEJIR;)zgecRx4*X67hMrgp34mv&K99}MY8g+e7e}9IL||)hJggt*&ue$j3u$j!8pj29+l@3*fmEVQY*u+Zoel7e24EbIYx!WQfwl{>R5akcuri{1f=n1G5y#vV?{AIB#5AhLI4Dq`VYD-Czf@E*-VZ8A|5FC1hx%LD^Q<udr0-$D+o6_Euu-@7#Nrv}&@EfWO8DApcb*G$t^m`3aLVM-n`8Ki@L}-(fs$0?@;Rr^T;X5($Bn^XswZVt+9xFp0mApR9ieNo)1=&Z^=u4*64Ven31TV@2pf51l{acdDEEY(rux<z-^#U1iUB`N^!x+rrY*LQS*i<I^fq5Hp-Kb?3JH9D`%29K&j)Un3!P6clojck@RA*%dRl}_5#>=;zn0r4tQN4`AOL~I@{#F2qWihH<=c)4oG3BWF-7<q<Tw1j$AXSxhxutTH=<$k$hgv13<sM0liOV-qCoA4CPDMR@=V&-OFg-NXBh_uh=;k^&2*o5o?NNg!rM$K%C)U|<x=9WqiIaG`&6<caCeMd^V6(P*XSm5KJ-5&qsC0@65!)`zw0azLo#-I&3OlXf_O2;f2JRLoJd8x^7qK!rZcaY)7UUmkdeLU%(ecZSFKC{;S{XHym9zGyRkh$6;c{!vQ<vBWC9dxiBt7V;$LDK)1*8o@!*m>0{zA~v)}<?zQT75^AdLY+pXtam#DXrb_;-mJrL_A9#wvAr)T^u3>O?}`s0Yem9WP%9Kpy>cX;l#q(CT-7$M83*oW@LgpO6@g;`J+0ObkATngfBWQEB^n{QG2m~0Lsn2jnh0`fxV?;!qXz4Qd=N_LAzj(;ELTZjWz`!Xy{{wqOHd$Sy@Qt{^EX;ib+mkYSSHnV@V<zP2f&7NAy{`u=|+ntK$t<<#sYT)H*a8}to??hS0l=c1*@R^{o^B(b=O2N{sZp&d(FAiGsgdjgh5(UdBMa{-{DbpW;`7>@vnuXOX_ERwRMXJy{%vaX=27_Z(y3Qj)-d*fw2EtC9z4I6wVx4Mr(Olwob)J}i9@9%^*J0zBwR87qJ#ZL-WC4IYBNC;d9#cJ+2fX7&2Pw&HZ$LeADTY6<!Pu_nz)HI730FsiQ$v&G@aeev)8}2e79Ye3m+uRZPRP-aTZJ)%#pK#bHl8>)ukjZaCs(d!eAlXHvN5F9mmeX;7>#NPeq%Qg%5Qrl1#VghXAv3262m}dBv}JwG2qVg+D@;e&VD+Tr-A1qO|pz#9XXUo*?EKMXL{Lr?sOiW{+u*DU%n{Z8@A;ruA!o+{?{}IwX^PPAKl5bT34=6i9Nzq3$6WAY4IOhK~yqPBg37JO@DQFB8s(Z)}?*V8;Gx2(_tK>SdenN(SpoSOGt=YwmcA331P0dlpoK}qJY34px7p&+0}+aTwT*#7VB0#2CSSl4hPYF2(&u<vvLkYO$$q~pi`4S7~gYc@X;V3|8^`*#G-+o^ViqIfT!9rZ8#j6U-LKjP<4#~3G+_Y(E9|U_Fg(ylT%rB{><DVqCvPjw@}lsBOrkO{D1qz(pns$gy#alzmtVK!pYE(MWR~vb%#4<^xQ4Y)|mn6`9XB&FZXew7zHg3QvD6fZNTmWbOMCfhd(H0X#}O50tIeO#j+a3g2jzt`0}C9=<zagaL*+9ika=JTJX`Lt5;5KEd%eRuU!>kKC>tlEhf1wW$TSZtdtC_49aIEb(kSg@QUFq+*3oXoHag}iCOq0LqPHm{*_;L9*f%b_k0&P+)05_Rvag<b2~(*bRRO-QuRTAQVVA!HV|io(rYj3J5NaccxH`1WFWkBT*~H~E^gb};Vq{>%0@LQ*p`wCZ?8T|L9^kLp*lb+SGlGm6rSdD20FiLW(^Qw7041ss_U`v#qwbsI?;88t0>B-hsoqCDkUv@<;QlN!Z7*M!WHELny=H7kIEhsrqGFjX{<l4siimVE=A5yaQg2}0KL4GuS{(Whv`z$0|_fl-H;rrGt6Le<(HceUxbWBf@UUF5x-1A9vlPNj2<YwG)L-I%~+Pe2iH}~(Xby2_pSpv8SeXH-V|x2&;rmk=`1v7FYtb~!4(IDDV$e?mw9yObr4}u-tSGi4Nr4TmIdWE1At(Gi`s>pPf@U9yMclGQBg?@Za|xcs^JYD%mK`uXk~e$k*h&^S#>Z2`Jd-qGs8;aIM2!FI&4`d;tEaxGN~}58<bFnl7ES$|EW%E*qSB!@KmHyxabUlp*Jy*Umo%#!_cM7+2mOw674P?6F#^I<`TCqq-x$K|Cvi50`r`I^+;9l>@?1On#0lcBy2aI91w%TqXwD|48CVByg0X>9PTM5KoEbKdIR;rL^0uq8mqh!>E-ucLb7l;8(CueBs0i$3-k?yaqk{CkWdJ&OKVKiL-2Q8XO_w*R~^=aD^jX98)=?p{4&(=g_LWZR0WsI3V|>_zImyRNo9hA)TxT*vT-Qz_%sU6Gt#HEzfEA1sX;~p3js-!FBgR>a|jh=7dhr?rC%BW&n0`hBasx~pZmDo!fXwB>mQro@~nxj=W<3a=9n(JtFZIKyyHpWi}Qxhp<5i)Dd&>_l0jTB@DTS{c_^v|c(%SOC|~@>jORa?mdKR5F<)5+V%hq9oEEnA6wDQt^h;UsSvBd`0f_||C}ik5",548784),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16821},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",13636},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89382},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local has,dead_={},false local Fake={UserOwnsGamePassAsync=function(_,id,pass)if dead_ then error("no answer")end return has[id..":"..pass]==true end}
local profile,notes,guns,called={},{},{},{}local function person(id)local at={}local p={UserId=id,Parent=true}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end profile[p]={owned={},life={}}return p end
for i,q in ipairs(P.ITEMS)do P.PASS[q.id]=900+i end
local S=P.server({players=function()return{}end,profile=profile,publish=function()end,owner=function(p)return p.UserId==1 end,service=Fake,note=function(p,t)notes[#notes+1]=t end,gun=function(p,k,on)profile[p].owned[k]=on or nil end,calls={scooter=function(p)called[#called+1]=p end}})
local boss,a=person(1),person(2)S.check(boss)for _,q in ipairs(P.ITEMS)do assert(S.has(boss,q.id),"the owner lacks "..q.id)end assert(profile[boss].owned.r91_bolide and profile[boss].owned.minigun)
S.check(a)assert(a:GetAttribute("Perks")==""and not profile[a].owned.r91_ramp)S.call(a,"scooter")assert(#called==0 and#notes==1,"called without paying")
S.bought(a,904,false)assert(not S.has(a,"ramp"))S.bought(a,904,true)assert(S.has(a,"ramp")and profile[a].owned.r91_ramp and not profile[a].owned.r91_bolide)
has["2:904"]=true has["2:902"]=true S.own[a]=nil S.check(a)assert(S.has(a,"scooter")and S.has(a,"ramp"))wait_(1.6)S.call(a,"scooter")assert(#called==1)S.call(a,"nonsense")S.call(a,5)
dead_=true S.own[a]=nil S.check(a)assert(profile[a].owned.r91_ramp and S.has(a,"ramp"),"Roblox did not answer and his car is gone")dead_=false has["2:904"]=nil S.own[a]=nil S.check(a)assert(not profile[a].owned.r91_ramp,"a pass he does not have")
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
index=pick("r91_bolide")spawn()straight(0,X-640+4.6,2000,0)flow.protect=flow.time+99 flow.enabled=false report("PERKS91 state","street",street.on,"menu",street.menu,"limbo",G.limbo,"failed",v.failed,"NoCar",player:GetAttribute("NoCar"),"OnFoot",player:GetAttribute("OnFoot"),"flying",player:GetAttribute("Flying"),"park",player:GetAttribute("InParking"),"copter",G.copter.flying~=nil)street.menu=false G.limbo=false down[Enum.KeyCode.W]=true local x0=v.x local best=0 for i=1,900 do v.x=x0 v.yaw=0 v.travel=0 if v.z<-1500 then v.z=2600 end frames(1,1/60)best=math.max(best,v.speed)end down={}report("PERKS91 hypercar after 15 s",string.format("%.0f studs/s, top %s",best,tostring(spec.top)))assert(best>150)flow.enabled=true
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
