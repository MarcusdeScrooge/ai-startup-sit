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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpk1yW05op_YBGU4OTg5O+bD|S{vZfKRY0LtK%p7UKq7#EfmnxCSPd}(n`nq+gd+=Fw$uoh8-_xSX}HJukLbu)OSfBOcXxR+_GfB3S5XuN)l~oji35fMxC3<N{1@wM<9%TjW1q2ValY4<m`ka(G;dw!I#_4YTT8EOZ3qsup1MGSAf{=`jL>v!CIvt|G#nixsK5Tg^p2g$SIk8-^J92hspsG4bYn<MR8h_^eQU0qOH$5s=4;syBO4d?``5MheOslj)~Ko$+n7!}lQSERE3Fr87Loi^BBz3_Y)??IUHNbkZ{Ys5yswwISLgiq*1x#^we!A~lQPBj>c_AP+b3P~KFru<9#FhYp@`mb!i@5Lv%wngi#6uLIg`O;c1A=`y#Mg7>mJc$@{D+W+c*L~eDkO-W*mz1(8zfsl4E5RM{+D#RgIUAXWY1w=X_RmkLyl2H+hX4#jG>o8NUzoF-h1vwI4-&^hP+@Wn(8XNmLY>{YW;xCi*xb?<19D;nuZJ_?1xP)5pC0P`2*djCfRGCkeYq;owyHNE5v*1nFXzb+|_heIQ;I3P-;6@bhTirK55FF~K=06`K(hFEPQ9sx;B-;1c{!+PLnc!feEQjah16L@~`+6!wx2gxZf?d^Mi)nmXTi?RD|2yVAQYwzux9c3nmQHa|a}pDWhX;-~vkn=!4n<V%41`nEo;*}kqdXKZ6y>v}P*@x54T(q~-}b;h=)xsqhQvp#-1>8;@Vw&OB+QcWr`<T8+(JZ|b6C%y`=d&Y@wi#0^qMDezKLo{``IxTXvQM#)!WFgWDQ|V|QVzgCWHfHo`1yYfDRz{m;^toDiM;lp^Udtx3c-#mVe$%5Gwa}JvB-4YB=zWS^{4`^hizKyWp9l5ydi$1EZNFNWogVvNQK@}wJy)UhRtwD=ub94Vs!usrop_0PYV$&0D1w^8Z>lJA^SIA%@A;A^{pdv%C+kExa-jYm)ko{wyihi;OV8_UF{HjZ>kytQ{JySJaft8$ePO5jFw#?TM#6~$r)SJSoC7bW*XDvRdEd)*>6$kgO=jZ^$7ZuHW^WbIzi2QTtr1baeP79oV%Cj(*ZZh(56b@2N6u5yWn9?DjKl<mJPjuy_HM+x-0&N<e&S2IH^U8vgZzodNJ&xE)^Q$8_-#fmOCV$PdYGA*6(5aZ=WruVO!#H$GVSXq6j@DD?4OUs<6a{o)8WDKnGziwFQUT(<VTFSXgoSLf5PMAMX31B*TK>FJ>)_xdiW#Ag_`&sl#Nv0$Bmj7>P%i38haQe+DN~4_km#_@w%pQr=Gf_3XLP-G|GgFx9i(SLgPA}?5{j)#y0ofY^AO!R@<Dl#w^xXrqyyQ8H2NEtLF|aw`Lyhedkqe#XDcBv&LIntto~z=6$Ug@~U{11zXyw<P?E7y%q_>8X6>QHKb^2KrSLY=@~tY?yK?E*V<Y&31@1ry}Ew38efSkjJKK1o}?>RZlPTFFC2MG@kx}6ASmmwdM~}$df#rH^;c~*#j4iZZcL@vUi4ZEz1O1n?rcY|gE~oOVqYo;=D_y4d_#^#uFFC!rihArWam9zMCJ7!j?9eJ>t22FeQhVE_1gQAp{5N=DS%L-Y|i!0Yg!Aome$$YY;m<PzO>$vOr%;a#)=Sm!eKX;!=(EAdEOO#>^jE;ldp`ymxX<`*Mb?eD6vo}bye#*aBpla%_xLWJ1BW@L9Q9Q#R(-`+QNhu6lY-6Tfl`<hz(r0_3wUrQuWpMH?}k->HIoxFbtNl3r1rp)pcVQ1It#PwAKw-RlrqqU^EyEMnvnbn4MdgeVlB`T$qbF^u}Uf|5DpoD=e-Fv#^>=vnS1%q?Hwxt@d78(~y&GIIewLAG_X4?5Zjv7ugmi4ob+?UfE*&`p$VRt{A_~k73r|4N5J%P{Jg_2rghKsUSjW(xB90BB6A_2qkJM0w&E=V(OSiObSc|OdnLOHtXtD@yy_f#uwxBSfeF2ZJl*nY;~>r*1EBqy3u!6yV)9fCze?$zFrH?xLP_>H`XE(z^tA4T1=wb;w0>HFPDAkq>uNk)_RRKmSjm`K_S5ukD}uCW6V+*xNv0+Ovs>x1VPknuLmHw(0ISj)7rZsEm5W!Ydiny*OsMN#X@(5vrvmGFZn`xFV3I$MYG0u=ejZ2#WdYGYrUz)S=)Ob%eG>hk+Ke?T7>n*=(RJp`(D`Bi_WX!Yu|qIS6a2kR{tckj`QlYcGfC>+MO@6%Hu?fEw+AmmhF73;as_hash;r3l|Px@Bj%V7bO!)8<a38O(T>@D1~rBiTX?>WofNU$e=VrsYR({goc1gQ=(&p0tI|f7*?<QBE9F!Y^@cQg>J|ddTM;{Uo+QgA?*+)<LBYW_qV0u63#_@^b!Bs7oGLmY^%*TYf4>~+LY1|AN(p}#xM+iELT=stM`;YTeW7LueO-Bm|Bf9owi!6aW+qlWjw9jn9kRQ?d5?02*!XCBOIq|pVvbVHsnCV4m~*V;)jwC54@OOhY|%Zd?@L#!wGd;uPe6Lo)o(_(^~UX;?kiZv2h?T<2vY1s2U*Pq4YxpFDP)}1r8-3N|OaIc$j?Pp)^AYhtdtxgy4k(FD`gdLutyPH0e;vp|nHEhSCKuLZCdBdgf}4x@WB8Yc7VkEepADgulg{1A5EFG3(-UA^4P?5-`BS<6@$BBR6&`?DZjMLIKTx(EszxWBvsAVPqvK7f=<kA)v?&!HColkOMb(g(Bs)&|6hDxGH0dtEi?GSDikFI9xc6mp6Ip(`6;pSCePe!nvve014CcO1&>j?+t8LLe{10by*rAPLddY3|lWl7KW|8?z9+NYta=hXDUMtoinham)`&XlF}P~wpvPS{>n0-Vd3=Byg@I%oycW7`9{9%hG^V4g)~VXg(aFKa@?Lo<4lw<95XnPBl&6yS*i`eWvIf0bSU!5S=S3gDNdA)mC~K@#jtBL#r9v-W>Cn3VXYs<2!y$ogKDVO>~(3*a9|t_rnz>$eFe9c2?~9lm%XMm=UsQz_Tm{hL0_NRuz#`+QhJB$y3FeyZ4^In0(poCD)|lvWl6Pd*_<A{0p96&iPrH#ym#Q&!HyfBdfJm@CLF}Yt()LFtyU}pGUHk4V@qeYl7%duZJKGVSH1SWzN)oCmCjgZ`nyhR&x$2f303gK7Ky7BdRmDxP#3Ay2+?XWMjq;jvKnQGvx7q2cjB_M;&GHt#{iEJlbe$Y5h7#bG7%^2nBjxp*Zsylw}mpfc`$wc2hvGC5}z)_k-<f{kRD2{iyk+#F&jURS&^TLv^eprDh%&5kq}XvJ{7IQWPqGE0D8nuf~qcJM+PWmm1$znfPd2YPUm~^V}`I(KDE(!@J<g^Y#nkfq{Oj{;w7U%iE*>ZklDuu_8#_+v5Uyyoxb8EW3{DLgvdt@{AeHMZRUc(aB<{64v^nz>pl)pCSs1>w~_U0)juqV%OLR72$0U9SaU8T%1DH$DsRP%<fCOAAam>JGEn%H06)H&BNQ$qqH9?v41J7<x|sE>Tok((a`4P!c2g(8r$&78zdAt*dpE*NkPcq8ciOyq&dl>MikC(T1u7^e2QidU*h2?&uo}Z`>d4Biy*O7N$oP?PCNe|-_*6X1G%f-F#>Y}a_(xu?k*jHEET(Go#lexU-Be5_!;!&8?<2`V4n&fDJR_Hd0Tkz8f6x0c8L}J25Qpla3i-K1c?$Hgn8Yj;;RG2pm`+lln3ZxZ1?H6JRoN_@3%}ON_8FY#Q&q4<W}yKeNXFZ$>!8>@PBhQdX(G)Wfppwvf}s>a*(he(DD&W8C_g8Z$4CD>=;C!ypGl75^m$%uTJuT{tk?=;cIZ7JyR8F(2|kM_St%?OGh`7;YF)5J8(&t7G!o6uQxoNUqjJl*J?A?ey`e#(m<7cKwoqt@vbAiCFiT@}LgFG5&cSqQ%#I~3?v*sEI^lERgCqrWLOCxh@#Eu<I0u<X5d`!Q$k0F!RtVt*59SLPfZ&1&bb>ZyrtJm^TSoKy2DpZ2?6OY4_k}*rS6<0S91{>TC~2^P3k)>s#R<|F`^X%DKF!o5)xifBOj8CIr5H*ws4$&S`rw4p<iV)(3;-z<g;PXA<la9DamFv~q<$jIy2p(ebsW%d#!Sq*#tAN|jb}i|fbR=2qZE-9W2CTP!J>mK=yM%Op#Z~AC`=qsotgj$Q89{K2WBNAmw0ZKMTBo3o@c5kiXs3E>7dUuKT;_0Tm*oS>BFHZNGPWDeJuC~@&;JQiiJ0VCiwiYp!k0Z-*Fs8p88CCO8m$GDW5p03~J7e10dvN+e~=Xuo&BFVeDQ@*B7x@(kz?Lx6eE!-&b<Z`QZ0`;@nm(6(<2l&zv6am3$uV;WGp$5iq3lg<uF)Cj5gMb(_#bK%>T9LQ*6eQ1=+SXF?1+_#RW^DBeS}l3GjFkfRZ<mT{}tI%@^QHAp1U<YW~ev#!JW>_H>FlO)p1(deZ}^xw!qQ~)9qW5Wm;z}he>0i-3vs2HGLtUMa0#A?fW_*CcGPMsJ6Y#0KF7*sV&veCwIjmhKO3vmgKM(#(><2oD{fw%}L1hjRGIJ@c$)cGadSj|S6=?U)9aWSFs(3%&3(PXCg`W9v*zbUS{UX!eIcBQtC7}H;`kOM*ePfoO^_rATII0`-5pJYr;xV`wJuS-*mUF&_~7V`WF#w>PWyNjXE17>W;&ewImVzvII_AiSq6F!QR=E_BMXfT&*FPDum7^WKyw!s;UVu~+!^FFPMn!5GQaByK4iy`4&aOQyyEY?7CWvo5GGNoLkP|Dz{b%Y1#CPRHta$$oL%<h}9jW2tv#<*I&FH38^`R;mQd+mGGs_VU2Us+=&)D5K{CU{Z7i|@V<6fOPK)?BI1wQ4jRACB|X_i3Vvx;tm|;hF+EI8JiFp@tbsI7~mo4igSF<S-$4@c<10j$WwraO~zyEfLL(0003X03%@-C>|I~C36XJ);^R*4H5}XqCu$SSV$sc5HkY;00IC21ONyCs|M6@qMDG9=tf~dGwd{NSt-nU_BBQ{uq=G9G>ZI0;$y*E{kGG#$)6h3iwwnqP*&cwh-;bQx~rYhy?t*%eRMo;{kvuW0C18@kzWN({>y?HJjf9vce|jjD_Uoek$%O$F0vh<FZN`)2pSMuc5Hzc6>f}evKuk_kldEBbKtIx4%S^rfrtcK9^|!_2D&PusH^R1{$E_=N5tb~kEsVjx!Vf%K#7x_QWH^xQ440)z}F-|Iv2|AJidF1)(3WQ6iuz6ApxP>kEtpow`5-jGd0l^bho~mjZU6-VH%_HfUKQS%rg|gyBv%za7-@*ULKBzBznfG#9`j_r;<NfT^fQlgX-&An%K5}aq-Or$wP<(Y*{d6wJ+W3U^yV`L4E=j%4)=|JI~Ch&Q?3T7KV%gjz-81tdikzMS)xvK3N|s;2kWz7Ae&R<Pse=Iw4m$t1}G0%+Ob2WJy$m*V|c)x3(D;UTrehpmE|c#dhI}O~x3oygTB}xU6<(bX}oa>x6B<K^Jiz!~xNKHh4g8>~V(m#4ea440IRAJ)b&4kQ<!xy5`qLcurF?xlvt9xJU52lm%7wHK!-oGEBG0(5!c|j-Vl;0)NAyyfp&2VK(Lw6tzJQoAG*d%S1*hI`w@gy2jL5Eo*Y)FjG-JaWlfn<zrX@-A`K78&p$TBDdrmY|w%L$7X;Bc~xqi8hgcNkL*fMlWh&0%i@!Cv_O5_$i4qS-r;};A2muG3)tG{=T%s>dq)<CoYokZRj#!MCq0!O-$C9VagEl=dQ`bbg2D>ZK^fUxY1+*3L~_foA{jM}pAdS$m*gZm&;BGp+!es5OJQIOoCR3pC?QbgSx?9PVK&gEG=psKJcR?(O{Osl$KY%Z6(pFfZoOx;9~q!8K@$pT*aBb*F=<J${abe~ojWeTto1*-c83b&`}F~);2`KkH=aJuU9`#~O_h{`SHcr2kp^U=uJZXyn_xeamuSZz6B5JhNRA$&My0*lM!@o7S&S5E#EAx)GuP0&L@m8V1znRwi;<&p%));chbJ+A1rLV09q%b(g=qK<Vj`bK64d)WLK43G4Wg}a&vkRUhLAkgq^4OR>>SkvTdO9bUD~!&&l#p)LyB}DlDXV}Zd@hcXIXF_B$QH9g#Agm?pc`*jG2*Go5Q=`3%Ylou&DJ1c`{vy!+jwrTUwS16%|cj7D~bWiu`(A$!6C;9+dIHP~)O~=2W?@o&D56+2JO?!n9Wisk|8T{&{rLT!bf^T$eleXn<IDxGTPHjMA4kl<vfd-*_oXD9*=7y^?0ve_5#LvBfg2OTCP#0T`j1_=*?bhlrLeC+KP|D`W3C;|{ygms)8AI!pdQav-qQA<!9cHcP|?w^v5zqV`{`90qD6?(&<WwZ_B^ip<|cnmiF5!E=@v;D1|NGEEhMjty_^1&ft)qWXENvDieCEPxl_)Fj7ao*mC^245d9%2<Z2X!;0`K1XmZog(J&;NEBA7v(xiL>SHmZkKhP?f}p^0hC=~tH86i`F|4by}Hl9@ejtKQT?~UnTA$BdV3+-zVds2g%HlxSk6*b3}-$>QKQ+efN#O&G9xBv&tmlTya~4^33a1cG+jV)|C{(*nVbd1h)j#l*SwUL4~?3km<6seGBUd7$)wIT;777?<R%F+_hfEtqmZGMm~+!$M%fwVRT1(~;k6!L-x0tk^%U@oj&|05gyhmyT`pBY^A$24{-PvuxsMdG8yhCZiCs#wp8?d*$w2Xgm6Yh`EF87^N-l>uVN_R?L&w~VYP^=}<!Vc^w9(ZXG~r$C^(V5zDx_uCRW22)n(<(Ep5>yw@`Z3X9!!;)807}z0`l}x1~b^+9VaSx^+vXi7gQjY<PBX1DtE9O0&xK&2h#i~`8NObT4Yn2jllM)3cJLTLO?ZUHUe%GwL_fQUx+xlBMR3(hGi}qn&_T1^{X9C1>6J|1-Bh@-34plXENMIL#dAq__}C!#)1}5cLzO$ed$Skf&L&O^Lmw<<4#>6OCf{}cA!ah(Mbfl)r`J|_XV}ur<tE3ZYB{Nv1%w`2AvS1jZroeWp-;iXvi}{k_9QP^^J(C_^4$2X(AwVUKhw)a`e!uo{XjN%`(XvDqLfb%vx0TM3MggT-D%3X(+GqM5V}4eZF6M*LE%uk=V$;0rR)Jrgqs8eDu}Ikj)*Ta_ok8u<i$Wa!e{#P1jAqnKV|EdZ%#&bgq=GO;Ea4Vw)dkx=PJLOmLT#I4K9t^cuHWqX3UjLJG)1q~^)U`;PrmPCwS;sXWM}R7Ks=mvaX=C)l>3-OA+0-y2K&1OB^bt)F{u5%^ukp);&CPK5Hxj=CkIRZNln0YNIhL1S3FBCAsJbV$-?Zt>9mHm7A*a~_A(DH#CeE~&HUu_|z91ASv|dP{{m)}0h^#SoSAO>OD!xD8tJWod*6-6LYG-&I&kmChMT<2e>(zC<;>z~;Iy))p2T@fD3!xzy8N!z>Rv7*xNPa1#(1wY@IGD?tYk3V@KotXbMh;*Nr%2C9LsQt?Df(3R`h7viwOvZhHvl;(<o|1b8dK(ds`G?aAiFo;4xzmIZ(`*3<OVroPB0BO&>&*zp0-=cU#06jK{eid0j6NEv<6kzvFsKmdC$WQX6UB#QV2g70dm%!yyvKSgo7WoCv9X4^wyM+LU5n{B#ErK)645625!(EI=iGHwr+}{?rY0_6)7lwf$6f9e(yaCGi(sXh(s&NDRTalF%h-foLX=WH{z9W7LRbLoIA|Nwh2u;%`JP0b+^B<Dz1(-p{UqU&9&5>8jlwp71iM&4G=nT8N_Uo}e839}Hz~6W=hxF}!vSU-ViPoqW?29nG>R2ajTKwR>LgBqzq*qO-jihv0w!oflPwn%Nlxs8~qm6+h7-*LSq_bWK?sAY2-40%U=MAAh(3}h3y~j1d^!HC6bJ<SrT!MewOn?CqwnvaQbp$HKZzS59&spTbQ#>MzSBW<rT`#3Ty9i9gLja9jW;h4d@hYURV<D}r1V%tlq{jd5noQPa#$+n@fE%pMu8q=60CLz_2+y!f9c;-h2v_n)N12r)bRl1@@C~;jA9`U#n=0e=QDwylGdcsjf0fR*&<J48ww|sc=tECmj4cUwHf5#toKZi>=)cj4U<ab!JwM8kkv`aj*0{eu7zTvMN;TI#kFhXsIKIB$v5G)T=sN1+ElU2gn1&8R8ZfF`9T!?4a2UgYAy}t%5zs402%tk4wT~Y7TQ)1uY)iffzr(e!^dJl_R<&uhPAiE^dH57EWYq3qF@T(>0L2mk5yu?%bJ`2=#7_zYm^=viBF68@VJrh<1+Pp!zQC$P@G5l6c^6t6`UQ)HFW+DN!zd-$z21d2wqni71Kep)?#+r9l-v#?tzerC)<zt?9P-_R1^8n*c%=lYu9`khpPWnvtQ+@1N@)gdM@1c8`og&e`*ESL{B#ZN*ltDffU^q~L&PhN3a9mAIPaH;95pAIN)rGyWRKc#J-l>=Q-~kHGF%v&RCTU?ug(R1w9e-fbCettiL&Vfr*u2l79#O1E;8M5M^{Z;6o_rVuG(t~i0fi2RUPeIdaAK=DIA^`r+7&T6P{Ypu{4MhCQY4Ou(lIGX<~enJQVBEm}k+r;^{`L%S}HGO6HCxM}-qsAN9}n?bDFR*+)c~oyqSKH2H4;s2oi|K%I5Zat`a@f^eiW0SwTzw;qM85AYq#U4Yp8=+q}H4-?H3DS`IoD$lityTF(NOoD_rY<!avdc~B80TO?SqrjE%#X_|}Gc2_e^A10EUBlwA5LBEOdl$l<MDGT8DyUNQuey3a78`hJ-ap-WfQDIgxj(M>1qDH<$S|tY_E$uoVcH?4kd5kBSb}rJ!Ti}%!ro)cvbCA{>Q?B~R_9eRzu7nOOQbj{w?);lU$!zH)b;n&*h9RZFN23!1i&`^*2wB^732_<12LgvgQaSbHjS(t7Y9H%UE3VFDJ3Z7iSTjzfhYcx-|s>tIJBT3jADofHp~RD6Lme2ae`;BxUvBNVeS{TaBu$@TJN;!v)vB+q>PG}9FWxJvbwKyY;e{)r)8K}C|Rtp=r$rA3hHrGu}=7_pLQld7XW34#@Y*%@aLipn3@cCD|GsGS-vgIWKo=0vk2`m0Qy7-9DXd6Qp41z`6ewz;5#}OeVJgMVkgzEVWN2N28_k;0!kW(OZq^C>kZ2I!*s{&w(d9-_7>k6Uo96SO87yZJp4|0Z<RV`%lR>i08PON;s$X+&hU76j((Hps6)Q4MgFeA<JSOc@SdFT#@CfRZc!dyJ2hXOS;cP$|4>7xFsQ|zP@Llmtu6{Iw?iTd>}m@dp4ov%L?d`@@bqbK;6U`AZBgLF5rYYNWnlr#yV72-ZkOQqapOttKo7Z^uBniV=3?Pch!NESZyL!%p2$Haer=(@3*$*0=Ka9>AqowQf;??>Gzo!?k%V6(<&w0wTUY_2(wRdWLgf^mC+oi%1D{w8NoH!q(BWFD0$5EZ5OS{z{I_npHXhY|=VavyZIdNc6hZ;0zgg=z2O_3C+9w%epX6*%<VX$ZlX0qL^!uvqo-;1sb`ZuS#UUccmVB64ykfQhySz#)+qkbQnl&Jd4R``wfkW%g3=A=OdU(K&ZxCqVGzX^K9ZNw8`P@ywOVlu>=zIyvWtNmj%+qD3_}69s%Oi9Ar5yX-XhfT&-%@OLK?Y}Bf64M^usTXep+EbSyzPyWdHJ#H7N(1TbK^A7yw1^XxmnKcgy*iNJb75ly67xn)lYp50Uanq*AJx?c4=*wW}wN!HB(00P??T$hgBowk0JnC#vWe3Sz9<G5ie4cM3pe^1`GSCF>@|57d~0r*`ZLjhWllhYsSAwG`4rS2kP1L-?OY*-GO@tdWc17ST7Bh&ve2os~dwHoDN7whK`O)WhEX3^q<OYDHh^{FmzHOcGzXSWo(u<%4R#f+RIuIYWemr%YCvLQxVv&Rv1{Bt{_ciz)(z`cn-@!bm?}8R~z%Gx}npZ?h_WpG|JAf#7Qo3d&4ohct3M9`&m)!3YX%Wj<6E7iR@p+MO;lNAcc<pd0eTuyr^SyRQw{Of6K`hG|3+c`dny6GX{#rhGpT>hKOYKZ$<u7W|)b*-cEn8kk-BKQaEQ?-54q+?}-`3M9FK`q;Qr4sS3)#ZNJ^O4Z+5ebe;Z|Kb6XpG3ZSfS-qBADp_a;aLO;+YYe2_8x@NzN+fGH+IhM8hv!4RU7tzZamwtt?Y_AkSE`FkOeC$g3L?b%!gw8_eIEVbhIu){(GOm}tb$MlAR)xIdJ2J<lC8Zy%i}&0H^W&;r-DUKk_-~R;{9uOzQnoQ11-(D)SJTptr{@1Y4EIvN8(Edl)O{rXR?_W>&5Z6Bb~{iUwi<aV5N;!DVvc=V9J@1!>W@u&1-^5f9J~52cRVN*o4?@W-UqBdR|0haxs^7e8TWZ%(iv>z68*$Xwy;lqFME0Y~+uXzCKpi!Mgt;G$Q%3GJKw4uUxKfkytd-EBX*Li0o)93DBE{2_*@tAC;{t@--<S>+|s&r&Oa6jD7L;E*v)~0%>w8I@qdSVHfHBQjocoSbGH~x_K9cX`oLm_|1@`4nt5|A*PyR3H7)#8@M!`wujQY-N)FU)#+n|?u_{<Uo@7!%HNHS?J26su>gm!gOdQd9>6gj{dHZ({G9ab+qhjJMXuQA5b%#A0<9&GPghccHU$!uX$b{wxo&x+o>MJvxEPVX^%-u)IcdWQwGLeQNdcM!>*wEd&Zw`24O+r_1k=_1)|+VSb)h}X1?fZvX1+(!d!~0aK5^~NenG2}&*Z>vrtk6Vs#jKWKq+)fYo5b}L2<yZeze7v%ZHSi@iwk>lb311-TBkd%|6_3ZnyAmXYjIEyf;0?zN(BAJe+$*p?1v630~{&tpwufLfTesuTHscr{;XmtkJ7<#;M3RX$H)cV%Z<{PqPI9X5^EhM*ZyehjD=u50+#OXW%$_LB9+liG;rU?{*(2Gsi*lCg!@uE;VBzHGxD<;_wtSfNu;<YA>nO)0nrBj-{vqATh)0S}uD(0oFrOFk|7U-K=<Dl$ESP-;m*r!GV1%9O!RciTTo)J2VCEHxfx6ZkRl4b=eNR55+Ge4TuVjx!@dfyiKAp^BpK!d_2@|bJELr{#dVXj3*V_ZMn)`JPCQ=tuiY@Yh9XPB<60@s#n-=i2kB=dDI8vpG`N$rC8q)RXrK?U6O?8(yUQEqwr)EZFom2gZxpF+&_NJ=gMqAlrr7)!`y<JV3|`+G2RgHBSnBa(1^l!vN<Rb7vbowb0B@S_z8Spv78SI#E@rHG~l9>)vgO=`06;QxfNR{yrIm~4(m`&Va_gxsv@=EwsaWOG8$$aBKm=N__|xBrKo8L2(Y~-b_T3aYgCq08^z0R^gmcicq5J8ZYBolKj_Yl{~<0^t4XK9U*mTRF^ZW6Wq=4uaT)$*vSLkT{3cEvnY_=2h-w7GBL4lQO>u(IhY&;-eptetikj1JKe1WGvfbD&GsRV=D)I)1N80?NBiphKe!jCEkh&saB$Zi|<oWDM3eeCPR&FWH2iQoS93^i8i@VRs4i+n?K~UH!ELUQ*y-;^n=Ddjl3`8h53!SpD4R~r!8E@;k!<mP<DiOHa(){Gd)=*`*Rl2D<tD2LSj+GT+(7|0+8ay0lhyq{F#EvI&r+xi6uN3!nmtbA3lL^gdTm~oXF}N=Q2~iVn2YgQ<ck27(3Bxhp4S;SE<gMpaF6ZTminKG}S0#b2mX5ywa5wy`zstT^*km>^B5@>rp6`P+cFzWtT&=mZ9OBo_EZ7eS{?IQ1GR~Riy3)ydw@}FoQUsBK#-31#!m)?F+{WB)KQM>JT?xbL-Zo}DiE0I;%lGg)edxlWK;Z3bcw^{2P|(0s02pl2I1cxb)(z`o&2%6{Pdz+>=U&JKfKvtm0uwD49-+XIZl)$gf@$g4I39Pa4z}6jHnqGluGTKS61;dw=Bp1zyMDr|J(7^cS&C!#2_utd6YR*>Cn7@9f3JvwjZ+gb0#N~GBTbjQtS4hR88d{^BBE?`WrDHTh6%C&S&SS{m?qw`aE+i?SUUpvd9IvNsnIK!mEjz>OeU_w#dkc|KEoj5BosSTC4@{SR|t=8c04CEtQE6WwO*aFT?%Zr;KDGB*A}T2PkPl#o$fhg_DLI7jmB6-kl|J$?B~98TBqcgx=Nh0Sb~sXYERJ~xX=W!1C~UMYpbG$4hO(?RErgr3sI)!-4vB0W~B+7CG|vLhbXvKt^nEnm<{$quMw`WhHReS@fBcg(I(Y?XFe|0r=&UZ*>;~JLqL<{X}X+E5*r+_ifFB2ck#81$*|O%rd2|Spe>&*n}7yxb@b?v?{Qah2z5wJgF_<LMK)A<`-UWD^$xt=I=nzullw*<3;G81Z1oMOSii{mNK~746&&)5yec||u3mkyn6Xfv;tSvkhcGqF$+)1sUwoPN{5BLs`@P!Xh<@W3nj-<L3d_v@o>1dZT8<9zH~S()YD~2GwuBL(J(y+=p76COKd+C=C8OFO0VXNcYw4|)Y9w-%J~@5-G|jfgA7whs(dln#b5c0}mxZ%ux)-HnYh3)WilLE!#%>~HuzBP|Jygx1{DaO+-zi5=n}uySOI$jDrwR|->Mgq<VWX<=VzvvrP<PIQwyIgRUk7^1HwMbHUsSnsIAEMLE&KyygsoWG##UZZwa<!Mx|KnM9{QTWr8BYw6OzDDie8ph23a*m9`Q4^h=v^N`5k<0Sd~rY)gXOi)R)r&$JTjK;23T`Hy-BjtAqOupq!qL0TbOvs(T~8(n56`OmuV7jzf@!FRYdz3Nql_m!JG=cfHgG*BGEYpsC`$-J)dAv2;USF&hClEz=S+{MCP{hvrRGW%h84#Aj&8yi8vS%H-YAq;rsj^SK?P7mGC0TrHN#^II_&1TN|1he3@Qc?mMKw?()zRK8M#8S)9PuY)mws<x(hL2&}3O|Ti-R<(nFN6b=YPbK4VwZwxJFE*V78DCR1-Ho~nh1Oi@2Cz3}gV6!D*v4}(=_`78;WHq~p24%&cKJ4T6Q&RVGwV3Rjn6!b%f>VIdiW!OJsn$}BU0<=+p$t_6{$wHv|5XFpbAfvQ((d+^NPO59w)7?_9969Vkl_|j_$(Hl&&it*!0b87kTo}2A?9ZtPTp20oqaWq^)J{deTl9R)u$_p4EG^@D-#8FBf?Qkc`R8Eq<4PD1(N_xrkp4Jp{}bXUDufeceS63mr-XpPr)%!9YCSNVaM6Kz&_V`%ch~{eTFN_XR=|8H!*9XeS^72=Typ;lN=3W8DJ2dyGVG#^2ppBo}_vBlA0FL=YrRl7lpTIV0%NIUoQDMSSe1*S@xOy>^@mr1h7#yTnzr*AxGnMo?LWE=pg9_ISmZ3Wq&q9rsaDK~L*Q!Xjig;X~`tvdRw0l*(=yJ_8?P85+KCZKtwS6RX9ql88S9Q^!|M=AU7y*|~0e9WCqSuMwLav^D7ySjM2R3!Qm<BXH-vo;D7wf_hN$fW!#z4M@KBhDS#c9>RVF2&ZT7!kSt^?e;R|50wPgIn2UX)=K|CAjYE{$SW`UbF_d|16meV1r~TXWqVMPX4REUT5AjZzF5&ron^mPBXFJ7#|zm#+@hM4x(bB-tja6KY8F&XRa(Ug*90o3xd!xn2-aJ!V0W>aQbiZaw=83hsj3rR=fkE06FUvoP0SXo!|GN2LiC+;1A^j-Az7l$H?$!jwV`S5f@E@>kugF75N79WQNuj}u!h~vM;Md|Q_((J6l;R{_GCMopaldIklYtVWpLBQuSyiXZv2D_=VW<hoJ5G_yHc%Ee~EHW?e`rgzz0+jc0e_Li61*GWlhw4d4Fo4AK`KSoh?gn8KfLY`R7>v!`@0&A%JCv?GcCW(D7G46R|X97eZmv5O+b7{ASDwHQ8_i&#naoh(o*b+<AIZxz4Oo5&Xk!B34VObhUWx80ifJP&3!6HVx7En(s&xHhp_OVk#(;SPP3&2?O*|l5)d~qFq;^yJz6fix@-D79w#IKlEM2`XgpqIeY#8n{ZJ7X}9My?i%WBEtAqn<p0tOHRTAQnKMno8b1YiLNI3>k$bzUJ+r_^LqB1XCW&h;aIJd2u>o6gQ0%Yg38LNLVCi{kEDgQC8>S2XB?*uLTT169j_H1>V{pgZpK^K{Eihyj7r?rCtk}_r-!k9G_!8E%tS7N#OAmW$GmfYy8p4L=u{^Qj;)UU^)1n)=4WDrf(J1R=S3GO=Qn1{Zv(iy?nZ}Kt5Q3OEmW^Tw13bWriP<yg$)~wWM=M!CmBOavj-;O`VBMZn($oG>@tS}M(FUcw2_q-6S8=7Tx$N&#5`;v&x04WcAb=XefL?<^5|Bxe&KFZgSIA6iq(g?o$-E27XfC23-q}4t9+;<9ws6=8yan{J7NR43wp`uGMS-akUP%{{>1g0th&EY>a4GO7H_|NhhKJ!XJNY$^gaiAr^?q@T0!`4u;Y1R~cX|!5CIDKFD9|%+1avQD@Xj(QMbu9$<0@PSna2xGQ3xwqi=jn0JCF{b(7DK6P%n#>8oGqTLVIZXDc>PgKYT{hk|RA8_wpyZMHC^{9rHACb#0HfMMx_oTh^6AH-Io@(<n3KimTB%A(f#pS`ttLvx6SiRS9uo-5#}>m+p`L^HNp7X<thwslqNs4ijIPcJ{~WQUCvnW~=CsgB{=nrCFv`Y4WlFFV(nB)9)kW+n^8K-yNU!TOQ;QN`?$)b1hReyvP^35Vkpmh6nm%^~=c@66)k6{AVEHf_9nSn;7ZL=S}6qN7g0&hR2?uYfk{VfQfFC9FGLC;%U__a)ji>EbIuf>beRU$smc<q$pz=(gdjSf_-C2E&lup2k++5svg&-)?v;H=Dw8X*7)o^1Rjw_8@Bmw@L!}C$syZ1hx!zzi(#XwGVkP{U-Nm`><C%A<al{LOi%DM1c=$?wwAx1n5|7H*H=u~d(6@m`N2c)O5Snk{d3hTK<kB;6g8kFSex?qdKn(I7md;HVtd<1LOFJKI9*LlTxyT%YJ9_V|7e6CwLHHw5g5l&)IGOJ%nBi7%l!t?@pIcpZouK`X16_+J~#S(HXn4#8cCvURlDN8O)7cEZJz#+lTjA8ut4f4%WnVoVZH<xmEE<Atdo3Chx85e;a(fufrTiqE?!+}?a^EGPOFlf9lyc3hW$iF0qUP{A4%YjwmLA(hyyUpVLd(^Cm`XId*QKO&}7IwOjR}h^=;eJY&DBt>F?E)6FRTZoN{GjQ}OTPAavjN?3N;xmR<XW0Aq~d8OA2!0p9`I0hwo>*5nmIRDV_1k$T_n<V8N{>)Fjpt<mSHrPK3X^!P}N6V+y_F?7fQu}QUL#S*FqkaP*{Vyj_U-sFAjs^^w)PSEo%OgkH8$J$dbQc@VE9unx@=9WO19ERgWpGKOEF#Hj|8T<6cMFMMd*rhwO^Umbn`%}|x9zpVSF%>tYBO%CT_Hws7*&CYZo(|Y$f^u3TxtHrB8Gqj{b}_6-=Afa`LDRwE27I5d*-t3Qf!yqQ7tIHf=>=n2c0KiB-TP5te=#sv!*r-kyoBdqBmhnhoLG@LM(Owk0RfRL@IV5IK&no|Z_Kb*HZ=$k*oo@oUe{i~u6dnMGR|Ny8vf0%zpzQ&p5pdq4%!~d^0<bn&SP;McPq=atD4-Zn^hgdtgZ5L5`i7#?X~OpW_8POCMkA;vCpDSgI2GLi?mClA_rzN+NDvl%v!jbZpBsRYS<z}l@fNju*~)&_<)KCMb@1TSU29K6Dv$$U<D~f11h+HNgeFPYQWm%TlSX4+r^gM$1w1QvG>f<YGf3k`83Xrdq4QInPvpon2_e6ad|U3Q_P1URP!K0plz1+hV+M*=(cn2fs)&!Idh`e1*skvIbD`zS&AD)_eJ)UWm%Tn^Km2rbPWYnrIxvB6?RKh9R`qE?@Xo`Hi2@Uad+Gcwa3XcD$5QLldqUm0hN;)%5&>=gmgTJbL3i?)kIC2%?^=ajIIR=L$;+O#7*n8Dk#h$+d=+u{H#<Kj*!qnj-vYGP9LweZ<*d{mWO+|b@X!T?l(xeVhPW;Dx1jkTAdrr=1du#zTa#}@Z%IkN%S-yUc!7DzTts;<U}!hw%&+3Wi$__20t)7PZQ;kq0uLI;fbDyV_rU=S@e(1d3Fd!Bi9FRqgm_X$zK;nhJoxZ#JJm~yhzqq{CebI`A8;`Nl<_dksKmJlh#^yy?(ovNPDdk;_C<On*O^fqhKh}?pH9yeg*%<a3>V?ru;$Ktg_ghkY57JGW?cyrPbMS)OM??`K3H=qNq*#3SVEZMaB26kLkWdGLavVPfmAe0^7HISWI0^ePl_klWSG{7N}QQax|G1oiHYqLGY6E$050zO{A$iWZ*&<oJ+~wF_&XLt%f!1qHOn?xSe=*QLJ_+7URuQuAB9Ueylb_=+Bt(pU>yReeU5LaDOP;<=BNO*Q}JuIJ#=UXAR4&YR8Qo*SGA|s!DO`N-nP`XE~0siwh18jtcbD+R@SBF?X1~e|X%K9Q62z&e}!LFB6&nn5JqvIp#*xkwe^p!>gA=o)Fmmal~dbbZbuyigNZwjFIdpCz30!lm2iz)Q~-w)LTWGwVy4Cmn(6DzdfKiOUg`QM^+{=dL#U%BTDZ!n6HQ5;K+6KMFxl4j7mp~!|{F3%hysdHd$1wa!lAF+-G;Gly{ra%SVGE{9_a|q!IpWs_Hp~xbr!LphQx|6!f$QuNMpqYe=EPMhJ`oDG*qZi7qL$V1g#vNM13<XQ*N>+yQoRcF~jtdyV#TDFp>DNWN{3S$wUVuXn9WGi<vo$Evw8BEDu7b4;_Fa$S-<bDO=c)4Fb>=>>n+b=}3dQ520(6h+7VVV?cQr=z(s88+{4s?K@HFvK~CbJ8m%+b|QanX92AhSf|BRBLmOoea&Wfoh2Zrkl(mZ$9^&?!F-<N6@dbR($`lXVt6qRTKM^h2P?|Cu3jL>{2#YvfHX*7R55<N@ZqJOuLRKyQo}&ux1%2E7wqEHH%7FG%NGWs#uvLBqCF&ZSoTpX&v`xF00Q=>dP)EYt4SEllzA$P{?O_$VY)bDwkf*9P&9RV_q$`>qY9%5YQ*W9tur4<e>AZi3I68QPrBNoo&XHuaLj-)5VF@=!RnPj*gB=E(LI6MT##$#R4a&KtaWc6(dO8Mc*zLWV5a~(=5xg$J}-03|m=`T<F)mIpY}Pyz$OmLNB?K0LV~w&Pf#sKVZb!@$~sG0U-GSl3xtf!!Suxm!6#rb<$=Abl2<=O{8Svw_-^unmwjnqx-pHc{z$cXA=)d8-A*0U!52*-~a>_78pbxW#JuQfB*%G2R;i$sm_$MHB{>rd!byFP0-6S5!heWG;!ePOw3C}3&TI<im}I*2{MS>Qmfmus%W>n`=3R=U;+&;(6a7$+EShJ?nNMJRgknMcd{&;Gs^^Llj~1O-MGg+*{T+^xSl;04dPWW2FzlidrukkG&zn)$gb8S$RM*|umK4oL?|N2=zr;`#jkdvK@A<L0u&j90D_9hKZt+=3AUuu8FNS49uO{_qB+)$vQZX>;cdev6f*VEyR7TjrD0pI$l|Pmnw$JOdAR%rj|?(;CphU4jzof<?jfPir!33TcitkohJ>61nn7Qy(jlFRz)-cC`qN&$s)rMD<A{i7uT=zdHpz*cT;z!bR-|C=k|ZTEleSJCa=Y`pZYVwP5mEHL>zCPt2bN_BAAnt;ucZkx>+v~Ma^j4kGyOf0+w^oM8n-7zzt+hla~N_^nJWS?tQ=-EWC5EH$Hl570*+p&#8k|r6xNU+C;+oS5F{cK3PmEJP_heu<b(^;2o435$S6reFoukR1`z}Z1^{3n3;+NLG5~{!EkC27dK}tB@JKgk(?F{fn^r+Dq@D^ow1CPmKs|Pr8cQm5#GPUPhfRg8?%F>6`+cH%?js|L-aMn3Ant&$pj1GENkjAl5olFj*iWV@yd9NX({;C)>pSVXb4b!K{$wTk_dOK8<g@b*o`s14pxtZ}gR!3ir<8HeO(h&7e)|z9g4jrv;3o#tw>(y(g0GmtgDvIx94+1(3#9pYSEf_l|Hf$m*7DC?l{xt`6O>f#>G0RqG+W7-W&WwQ1X_B*bb+PAssruTo19)1gva#!B(lo`N4*I5I`9A*aZe6R0OE16$}&w#17J0V+plqQNyq&M60~-8oLc%hReD{d;ndedugiN&MF-91v`eGAPTnw-mCqjr@8sV{_<#s%Ia|`r3DWR-Jnt6NYm2AFfev%~^;0j+Q=Ze>wF}*@r%jEr72F}*ZGM5yiY6qcMApy`k{s7JnI?QVq3B>?$arPb+HD#w!cG<tR|rxA;hpTOr~k(=t`!)4JxFh$Q*W19{A*<@&Cl3|?F5&s2h^0CsiEG22<@Ytd4%LN?K2b?6bcRn+@0`u`%g>-98Lwn$ZahXOTtF>eWR$~X7B*OgMfy~T-Mo!k|IiKHEf?9G?$?7gCzvCLk0r~J;6G=Ul)x0nB0b%Qh#s2J>K`&De;;d2CK-`f7#fcjgethe~Mbahmx7q3TP7TsQzlE`}DXn@{~o;b!{{wa`w2l-Hf+R&#hTsT>mi6NSV!OE10bGrXZ+k=4E;m=pa|zD4Ax06DpH0dEQ_tdwFrM`~8Lu&V+5=Bxn?_h+AD@;8N3LOnF?205!Oc$#X??Zl|y(nJ7Vad5dxv@;5!>+zo_vj=%jy)sRs>vi~;mdV+OE1hi)4n>y`<JX+I{Kco03SVX>aPdivwxU!~MTJsddvnp+s!0~|>@2gCuT!|ynXg#C(0Rmo^OVLvNiakZG-jQ`Nz<^n>5$i%Jj`F-z(}3U%`ggS-a$1$`;OE3ZF@E~45;awmJo6~={wd%ce;6h#<s7T0rCr@Tl0D+yo4C~vDZ&C94=3XKWA0D5An7BsFk~F+LijW|3v&!zZCEU0W6E0jrYokVVNj}81a-HVcgfIU9|Pg!>3~PpLZM3`r$x$3i-ykLN=Hv?6;1+Cln7aGg-YaZrIFK>8-|$6T!XV%uSAtm5QI>_V!e`s{L(aZXyB#7pDxf;@_ZA8lx1fcsB@X#lXON}Y8fqeVECdRQ7@4XeAhBKWm9-r=F;LkYn*e_`$#V4GR@0_BsXtDYa@nhhP1GsqF~f_*pkRsF&sP_f;H;Te%MfdJTBq=>GQxi?g|wzy<o{1FLx$S%WmfpNXuy7G9gQn#sI_<v8^0fUE){-MYP<^<RwvXeFDXui4v2;Na1KKcF$Ebo&uK>p3>i1%fYS2PMRASm_f;I6N*|{adb%^;m)=Xd)WG{WLheMp%_1%^RS~y^zd2o6W(~ww~)sY-N&_uP``{P!ikj}PguZOUY@4zxk>E`?-iG4@o-DjZ6BFVU9Yl8z=ZdKFZd9QiE2=#UiFPbVwNi%apQ__c~0GHQDq&82qBk4fI15P!(_u~hrvU~1auay^#2K~PeKk!LGD5_RDB5ndKu&l#I<^JIa%|-8K#9j=nH95V7-C#Ftu>t_#`T+6vB2F!lrrV$p`K)WmSq*QwMt>2ptF6=<TF`uzB<20-&Uy{NbesH86$hfR{X{y{Ndd2L-wz-(4<X`H#H8NniH_nbuh>O;=-}x#O=bEafyfwX=oCF);IJ68xstW8zKtX!NEJe*FYI`RtU}(x220lJki%fjN(?B-vBU0~Mid3}9K3l7}miR6>>b5B~@}5=r9mP|}q|XfE^^WF5+D)<%|)dNqdik*K1juZD2a?=21(kEzO-h)6nZAjat?0&z5Sp@*N2MiowEIu`xqxor5#)h-Ujg)MBJ^v0y2dE_*HBho_3!#W#2$P_8=)W9|a6L$7X0qh*3(XjF=_a=byafl7WPVuK#tblXPiMm*2_Ar0f2~61coCBgpgd-5D3o?K=e)NSM?K4dcuw%AmuH9wQTr;LmhlbdEf`+-EU@$<u9v_MdF0)m0ug8agA9%<X0s`Nbw9w}+OJMSiy7LHK*C8^Kni?Nn?;yzvx`<rxg($O0eFUZ}rkDs!4gNfvqmhw-p<Jz}fy(T+{c=~5UuHz%GzhMWfrE69doDUGoUV+#Fo%ni)!q)^<yOF^h{X-X)EL0La95EV8JRhDj<yYf64y7qbb$aV<Q5x$yV(CG%2rwvbRYr%>-z#gb2_{Jn)p~xde?cfhKYUi3-8zT;*mFxV9s1dNU1rStgtB$0M&`!T1mxMhf0>*4l3cBdZ;94uo5OMJQjZ3@0^bE%*^xVHRow|Kc;8xBY+j9NyN|&+qY-Zf~~6eidI|%xTu1-*r45Yl2U=VI=qekJ1y~*t0<#%zhmW-3&I#(_s4B`YCr;KX#*;fkP<6`#+w*R)kD=Iv*gbaAf_KI1;~%R^1NgMzD4(n&)5X|P;+3UQa=uzsPtBya15Wn!caF?rOnv3%#Ds$eZ24_iWYmgO+unX<AvIUf>-ZInWdDkQvB)lSxF^dCfjH|G_2tIIQ(9Le?askP-}ji({7yLk;QJAWHV1vMrtF-<0oSvIjb6KzO3IVnvWODbLOKIQ^f9H^hFQk;fYo275aLfEV<Z{?ZF<7ee)zwMNB0rwr7qa_V0~j{5=LQSbVw$cu#%Pf-0NP<Jy)9A-$Ou*VT_?>1aHzzVqjgN=xWK86hc1r&a&!a3E?FcOI?8BOZOG&ksgYO=hn+q*AsIo1S1PR`O3)wjzLJC!<~-4EN`3H9F)}w-1iN*}}BWmX`qz=-=#moj`GPd~k-%bwTQqW02O-`MSQf`xf;BO_lEY2XOAxli$`n+=#ec2((!5Df!^-4K6;qE=e2$)HhvToz+|wK~jDw!?DohW>@Z3^0NOx-p3fRx8E+Ela{xEQZ}T__d<h7!wTpkp5V<)Aoifr%Wfl;w4)<JL-F|hz*7JY6YpDDXTJcdX`P%WR>o(_pzt<st-&0uQwh@{^L;g8>cuKyt4wGy;zu7A*2Z=mvTt{{w&tq#fSL+qNmJwx3`bV0D((>&{`NjnkOWcj!M`n8pK3mSeH;@|tRJh4RwL{MVcv3&wTKDPg`tmhkl@FR5T7rD+O!7R7^~7>m1W%4m)W_DRSkO0Yv%8si4cGTP^6$%oS9ahK4XonGiuB^q|nX?e=bBe^xjcTLZ|bkk|Dk_<|xOb4=9XI>?7~M`U>H@Zb-BaX%CpgTmKiSHZZN!dNqB+Q20qO{mK{W@$l8KdK8^6le1L0pLj{!1ow|b47VBwOKgk5E)fq^hExtvkJX6ul=67B1{@}`cY}znRD}{JhS0gR843_8;E@UR_#tBM)byX^;#06nz)Gci+tDFF#u)wk2w0mjnn#QlQD7^jfCaJO=gif348@u3rx<CQ@#Q)Gx6BM5zsp9oKquWQvnnf1q0|a2-|jJhDSQ$UmrY9MNS&pF@^PGgI2ihzP1j4Tw%)2r5Zi7s;~=ji+SPq+0=aNtluc?R8d~)|3QUFPUDKUgO$1qTDk{D5MTbG{CW>KkNIde)B<57|)^{ritJFK6pk?BjK5YWR06zmUG))EnPalV`p6u?!Mb25F(eoXyxu<#&Ltr{>c}oMHE|j3!jQ3&Yz|VoiH8Qzdlb<`rVH$=tYX>*&ux{H`wbPM%ge5^^Zlw-3a6<4qU7<=%6n>lTHz*%^BZ#8X%V_tpxczMQs8u|~nD|`rv+wZM(!_`!mu*gW(P5mkZ_B#hUHewpTZjhS;yo7>bS&%?D-xfEf}~*dg$GqTtWkNdT@Lu7#?kfPeic!{`;gh^(SdzgryIU7)jHt%P?A#91=Bv!1R<8yRUlm`3X0DuhQ$3BtB*7pkp5#zJXO+iO@RW0Z1SvB>Z5|2&+rrV<A2}*7L=A#E`kOk@g~VeN<(u0u5EVU0y&t$TI&Xf!jB(#>8{Pl`9lr5#Rs760W<-wx3`IaT*CIjVrW;c2I+B<g^yp9Rrp;es4e3&?#DhWZ}yb*FPoCibDwP~*T<`aTSO<Ap@A0^KKZOrF|13=LyhMf!BgCMGxfkg5P;B&sE}vhXLVMfs?CQ179c|G!Fes1O+Ai@V>A=>t5d5GLfuks+f`pZ$FJJa8IO3VynIjUtu+PW{A?5~4}ZvGL#Z{Q7E76;3W;H?!L!B#zt8x>uo_#W$st7<BK#KGCBU=Ii!2ZW@c}|sJUO2dtIxi<)WLoVpc@V|PI&079z(6j7vO}<qWkcJNJ~^0mIykTKO#KG2CIiyt-n2@ChB=v;|0&w3NNNxfsrBS=%_={n(HfK>;-Ur)_gtmk@?CX9J3$rl^`p5<6aRY+xWl#U)Rr<1>~R!qORKF@3J9BSV2+-4d&kM6ViQg_8QD5QB!&Uu-aK!3V};uveutB2Z0P)(pw*TJa|{)1t*wp)#tav$Y|)3mZn|tQjUzRA*Z(v5F3u`gj7BM1>(A)XkvlW{*<Z44{2LaC|!eN`f{brIx`00O5BtfyD_hwG<HN2>VUv8!Cw-sr9H0*qqGyZSJpTuKC@ZV<NN3ErfbLn$L`)F>NOTYJBq6971aeC3C0%;9i+!)0s-W>`IA3>H4?;UZgZJMqBy~n+870s!_964^=Mhne<(nvu+enP3W(+aX*es0Ch98;>d0r4vP0I%4_@Gy_z|S}m`5E*W>Z&Mh@eX>+Uk4~os(Sx_cMa5Bt4NS8zP@tys4a%bUPeN8xJJnDNm#coG$*h#e|hR%`CCSzOg_xbT;uHO_<!cO<C}*+yg#vp~^icUtm@Ou@nB^sKO_rGtnHHa-j>Wf<RU>fJ}eZzv0#gz40GSYQm?sWUpX-#raIWU8CeQ@9gSO-)RU5UPr!?ZYRuh-lvlhQ+PX4HpT<C{Ao{-4BU+KO}aOsKjaPZi!S=<IO$!04Eh>7aX&d!Wi&ejAZK=kjpV%?34U>VpapN@1i3+x1XTtVMimO13zT3a(Yb5eoV9O2tT^-BV}6c9bRUoASn@K)B2`l_-xObzqIIHyd-*B^+hw&$@bC=g8&}eFRFCHFJ(PU0fqw*$I>OdUm$op90uy9j8QxLK$Mwj_M1GI~h{n!d3%khQt|>rb=<Dp_#5kfME1IwamK0+mjRn*8{eM6sXIPh!^HeXizERT>8qbsI5Vw;{x}N&Y1y=`66Qo+l!-<J#mI!=QNyHr{vQMu#<$L*B_ox~WsMhFLOL@Z!WuM|Cu$Gms3Ss}I%xNm$RYO1pSe5+TT*qw)8x{ZSw){jausR_@pO=ZQ{iM{oS~#4-BfG#?2(sX9kRY9QQ>&OD2Ngk<*s2aL)6fze;mqKn1jtAbCi@nkhzeOe+g&dGt|Y(dA_9;YLl4GzQeT@y1a^?n7Dxu>lRvUg&^=0(sVBVLrt+Q=cu$F0Fi$RWTZ=v_{kWAe(Qx5a?28`(O=6NNH6gbbkx^*6qFmd0P6Cxu%l13mtMQ0qaQ3fm2kQ_-B)EVeE)Aduep1UPPx7F2mPxP6WA#&m4Q*y106EHI)DOr8giRD6Bb(U|YO?rEm?4U;_-cwRt1x4c;gk#Km$5K@I>|5?%7PqWb5Wgney7(8v)?GE^pun;WCE|_fsj%QwQW00WJ82e6og?X_0dMdK$?}t6mXbdD;&bxk;@Lp%V{L$$YX)0q!i3%ma|O2*e9SDDWDT9P)T;~K<)Vt!EGm9m}6t)ejcx$qUjaKh~$Vr@0G>qI`D%|>2qtPU{n4@<ehMs(+7ZL6(~>(-CJX%vGE#vQ58q-amDSNZ$lz3MFISYTw8T(Uy5%kQgtUokQ0#itXdTN9FRHd`{J6=s=RbJ*{NDi3zG^5`{C2V>7gUr6)6dM!tcsFFC`tmwz<{t1UR>mOzEEwB1U{%HTr9pf{0qCZNz|wZYVev&HA|-L=h%QD3C<I1dBI)SFUe_JxxDkaTvQC8%4!puj<eqE}7aLyejepUSu?t12gCltCD)HssYolA77wS8}y?3UCXtb5?mW+7liJoM2IP61a~^U=0A7eP7~Y_QPP~WA^BUW*_5qL_1~}a>!+KB4jzQ8JR@9h+zTaW%bW5_(BhKutoH;hGIMMtZ)l18#pepq(6qX#pw!NTs|$0AGw$1jaF%W0?6F~)4o?B_Co|?OO{gn)7r;PR6^?h700glj`H=)zRL7W|_tspjiMcN!9irezePy~yQeo>#JmfdS+d5lt(_Vl<9t~Ri=)*AC43L~610+o(=f9c#Zt*c6;PjO?AK+yoje9?5J$hP+=+E-7LfR@A=hCpf8bK(O#t3<<*Vng~1&;5B-n|W^C6~j8%G&?^?$-FwK~HA7xR9Mx={Djka!YYpAUJ`DYWBWk3q-=7#fdcLp&XZ!tcb8V+pX0Kn3owl_vDuKg3NmsV^0~?CihBc>OQivHEuc(%=K>|dlA~!cA#S6D#$+|vCK+3dimC42t#@lh?_>65#_yTI3Uz6H|lNEulsqon9&>&j`s8fj7%e5)?EnD0+Zl0PZ>etWf<%#r(Y3u@o9W3h81DkG&3eTIp6R%7wIOuW9qap5GB*BO)y&rVSCJCIZHC=a*zblAMvOrv6!@FK|}$8ow;nFG{!vcUsPyQD1#__M_NcvMRL&~04ej_dEMvq7H)?>fCHl`d`)~Mkf`db8z%%9qe#GZ5>C*$8I-|IfC=S{RjZ?u93-pi<(eF@;C2L4h;ITCjAeBM(_kfXU)Jw@)?M#F7!V(XtN<CB;r|?Qp7Xv040A5-oxD!u-x>qBqu?H@1ld~%#|*r9iE6?e^qMh_hf2e?GqX315<V&tG`M2oKk)P=Z~!)4-I=kphs7q(Ob;(BZ;U@w0pFJr4wNM1KEhh3IB<!w@)J3${-q^!t{(uTvbmJ(Hz72r22aYqF4A`xWCq!Cil_A#j@f-`w2=_Bn9a$Woll8;&U+37i<GAXl~z!s6`=BEnho>64InZIBl9Q+z1dbbR_Yhm=Ixr*tXWS9%rU0`7Z>8x?C})iboy*!EwY5bHC@BRjdmHQ2C!s}O{Hh5em-~MkXVr!34ra`T5%<Ff=PW2gH-S);bZr^VF2WkVNB(3?A1Ad=C-aZg;*fE1(*heqp=Da1)o?=0PKUxT=U5fSV{zSM*~ZQCE|UV+G1~e*etX%Sr~)vMturhG?`VZju3}^l5I>f>PNVL1zs`VM=REVJ6tdgy*OJ7+Eur>N0jg6$jo0l)y*IgmuCzxDKXF2@QkvfGiB&fcjnTf^sL}N|M5A7HVjNtWL1;!6uz{0d*X<OriWgTLtB@@O~B?Cz1Zmx{^Fsu#VnT9Diti<^m##k)2U;-?Bsk^e;NT@UR=O?3Tj*_Z}dcfFMRyR!L3JnVUbA)`2OjOqw&6+^;_c2xmHdt{v26g&M@#i^|lHWqe(tt8!{v5xaLL>NvnR$2Shia%#OjCso+ObKUmEv*?0MtV}ha?xvZw#c9<d3dif%ZE?^OF|I7a6v2-j?7U3Xm&AQH0Ry4Bu1GKUNvVz2ZClHj%fa7^gsfvM4OdVrJ33CXz^tzjns_y;H0Q*|-*vp@!U>8*DAr#}&$hr|XWz#inRK_9)2530N@+I;0qoIn}A;;3kyYo4ybP8xA?kp4%RXHbKACK`|eG#FL;~cL+S9YxPUu(hnqooiuDA&u2T;svO^f__`(9u=7!l-ufrrOazAVq_~e#!AqQGWM+TkK-m)|=`FAMQ#I<%Bb%HHKr(Fqs_;80r+c7tg4yOW>S4Nw3xSQQ!vE2gFy`m#R~j+*Qs&f<?J7<jn}?I1fLjnjNto)m^|6#ziT>3VAe8m7O$NdT-(o%V~%TT7&3UQX8#XxQ^{a;_1TN4EmJ#S&6|lM~VLJjO3g&^joMTGlaBXT<6KSeU>}p@W%rqL*#Jez&_jmM&F&DiYRhK6~X~eU4>o^OEnUU)GPj|U3G)DZ;jQcFPeUK+3H=nF1)%`23NIiV>7No-T$T0nT0*-(Pm4EZKfxCta6X=Iibst6>maTuQJEtISGg@56P6r2R>4p(P&KqEm#al(#1NL$UFo+mR+*IVH<<%O0WE|5@F_}l-Z91qbw0o>X{CE5@GB4#Y-xN6*Ltui2Kj!dqi(6=v=WpNf?So3I?IK!fiKLYnl(8?jnl(sP*axhw5d3!le-32Zxb3pm^q%DO}@6(aC!W%c7~}u~X}{@?~TwjK(M#@9t~;AZ*gL)YB)TPX|x@Nfh}3XgO%wos`1Xz8nnP-{{;l^-PBK!&y?b^<$MIs{~-rp^F6Ndg#Vmzo4Pm`w*fAFdZi5elZRESqwjoipX7f>l0dqt@sH}WHUyhWd%30<Wp<3Z}dh31A?m-tBQMyhP<?SY#w;gYUs4@_H}?39VqyOtaHVz!P!+}kH6|?fyoR3b6D5_j~knJl=GKLJC16hkMOjc;K6bu63PbQ^h6Q4O)_a*Vw<@wTWDbp7YR)n<gz8YMAsCm9B1T9g}$Md+hQI@a4Qt~d6yvKS*5LAN~<ow5~0~^5`Ul`RU|@Sg<;$JpLqD{@GO>YAL87ST{>^bO>KdxfHzJzW-{6gVo;fhIpDyUFAX~LgjD!SXz1*53MgkJfm&bZIVo?IAH$pA?=gQkdBAcQnq)HajB+B$A=o$fC6NK^oq-vK`SHnVBxV#l)eqO)sur}ln2RNyTiE2QCchF$Ii{S}Yiw60FZ&xKezONbVs*}uGf>lkC5gl}2$A?nXk%7S*`jAO$Y05SmLvvf%mBwX6#>ym`NF=z!bVnd9QQAXil~qR?_X>b$9LVBWD9@Y1G2?3tj_-ezKp7pS5gtI^zEdj$bLdev&J{kksE8UiahLbV~zcfROIZ!{NN?p-XCtK7gbngwiS)4-cvsSWn+}0Dg0hw9w54<y+<`C9RadX>$#%V3~?%?PepWdTJRKN`<)Uf4mBxI4}2qt2(DZNnrQ_dmQF4bpiJ#H5w$a>eAd*keMP1kgq@WewE~;@uVW01rBQks-dAz11b1ykOt{L3D8O)q42jdwi?xzJ*GeD(#5bW{TiGzkJqLUv_W5wx8d5^^e%}7_<CO*7+{aHDX=G{zn+=0K+nIAw-R7lo0@n}QktGRGoNdr+o(-@-&XF$i_HU_Z3wDV$6g`^Kr@d{F!TOhd?e!lyJ|Yuq)qdi_#R`J5C&(4+%9BXeqy#$(9p0xelB!)L2jbI~ICIUbekV8BDn6Bhcyt|7b=K9c)<ibzJQ@VR^=AS)^yJc7w~UkKt<rBvy%A&@)Mi8yOP6lc(J#>YYD0@ZeYBzI50Xq5TY9}@_~iCx^k!wj)tG*51~48bGI$`eJ-w5Yk1derkSN7P%W>4FJIzo19iD8H6ZH`A&a;zPB652?BFm^~3m;|%kb~e>@C~Gz#fLK%w<pOL+*~AP^S*vo0K~UQ47PNA+FbLn-!h<S3U1<F5bgMnDe3J-#fQ5Dq6~tui8w1BmoaIz#mKz-q2w*|@_9Dq*kJbyi;iglM5_;tC5tyHzB&uGUGUWc(n{JfqlK_qq;WV6j$?7`Zb11>(0Qt}voxCE$Q37*L+%qtpKEW#HQ_9mC@XT^=m?Y~M0U<cXh|JBJTx%qC*{kAoE_L*9M>M85YgUQCmg}?DaH8@i<9V+KUNV>$7Ggin#~bcmXt%H<$d#_rc1!M9d7STQT!B;$tPV3YZG)$nOG)V6T{leKuUtJZUJY+?D)#MGg-)MQkZ!GD#PfEblQ79bFejnzG0$S1>$FLwUr_Qm{QD|KNPcR%U?EcjcX_)S(?*k^v9kYs%^w{8SpO)gBoLF56uQ#<w>)kCy=ano(=2UFLtg@I||jHlV5p!bqG)HhQq0+K)m87d0~12Mt>cAkn+=SIrneocGvY~90Aa#a(m|dd!3D!D-CbrEI6sNhy^W--TRcn)0N*OqRXP5Fw4q7m4fgJxxT!NEZFOY*Sz=;B0A1{L+OoD!ctNXusZ~M@W^AC#OujLGm9-1Q6k?Lf(+0mNT5*P&RmNzupeAGMs)f}Z1zYUp%~N<%vykaGAdu=!Om6o0eHMLLfC2>)d;7W9@VGR`E7$C6N<XUpC}Sgx5btPYYm5@UNpEc;(k%y`@%Z`=LQ*c`b|kQv4UEh<(jfj#H_sU)K+WkC1TqqhF?iFpaL078i@R^_W(!!l-c$TdZ#Nal_oV7Gh?rPgcRUfHmf=Er<t53L46rSLI<br`W<a!#w1eZ6NsPL2IJOICQN4Jo(e5ocE}ZDZB33<mHIYWE&)yTVaxB`Hjz<8<RbRv)U6=o>JxfX3;D$yf`LRd;!l_iR%D4N7y&lk4wVH#$|zpOEwvcoz;P_baI{T6UT9Fd%eHE@-BGTQap7eMn75;SP1qs3E{jpmjh0H`979sf8v83n#})dz^1WvngUMtRAhFhHa|nBu_9t$8OT7NIsN_Yn8`kRVCTkrLXJ6<Z0^zo>iG@Br)%ZN1h)?f)Q14I*&2_&i25;WxjSV}pc`o%3t1}#;Wc3kr9jt**Vvbr<4Sox=_3EFj1(ac}*o7q&QYUBBJ!{`n$Z<Hrx20^PwgLp^-l0+7_>0wD?z$M`6ez@$;Qe822%}kp%xXBlkefE9#3Ql>kzYdy<Fx+k6l3?-)ot~PArky+b@I2Ovw&c53@eB<%uk`FBeWK1#tV_JP`OULTr6XCy39K1C}t-4eK=(8u`(1?K|u#y*i(sGvJNXGCyy%@`a9(681?>^V~ukW5|+K58AE(LT>2I)jaSFhsNfzp5K{*E9^8cj+7Bf)OTg5ObtsCW0{|$?z>-8z?5$x25&-}J6l%L_ra>4(l?Au>ldvaj$WsxDTY(<OX!g<J2pE+{99v}xks?(x?ez{wEP@~i1cC|#E(19OKm*$qO%w)^NJK>&O^5ZEB$%OP-MKbL9k+8TbD$ckSho1J-LmWJ8*xO!Zu~QP{w%#vSf=n~o3r&y+B#-kdp1sR88$O^WGel&e&JQP@=ul+)$BNCI&%kBZ-SIr*(!E{*s3BTR{<Q(vZebVXDh-Q*pi(BkO2uTuoa2EbYFB6(VJdn0yLIR?r8$|lsSemYKYFRJBgv!@oeVLkdI?Ej%5mJ^UhVS(NkWG%DIO|j<a?AA66L3TUF$Qt>A*Z0#n!ffMS8700gqiU~IsW-z=MuQ>8z;)_Diw>(?*#l9wp;YC`^BjeUsaBU8GUeu6AY8>iT>t{Bm<Z`h;?c^MxfJhfKaJ7MC~Dd%RaQbjg%VUAszs?}vW=I2PG;Vh-XY`$5h^sC>VyXjtiIr3DdeP()d#6}a&ELLGImPm%R45O+jHNz^(bv%|BjJ2(V)t?^jtoN43pfapw)RP`aa>Bj$RmI!5h;GZ70`lZsjv^wS(@<!^nuYR}9Nm1`4aBJ1Q$22aCCkftj31<vyW<wq5(>4Y)G9QVmPhXG;zc(bkGhwzBsNnKJrLWe^=8xWWLBQCR0#4qVF!z%mOp#yZXVm2?goFXzN*9y%MZ+$KGV#=E_oBO-tB&K`2zYr&-0FpW5(5U(<?Wncf!(ca@0&DW<wBJAw83a$}-3z+~TM~{N?yT@+Q;!Ye8En$TK}N<6Vp`trsdizrQ{F(BIv%@bWz(Nk?fjA*!4*#Evb%#d@aqXhIK&`QC@wp*B>RA;*#(r(}qJh|{|a-8<EYf>x8qLxLKQ=0#ByE0VT-3JnbtC3-i`481t&m`<@J<AkNt4O5`e+#z}5qr}JCiOPU{S4sj&%Py;3?oH{9NSH9+Z_X}ib(y!GmvH1=KQj(ArxXSmWU#^mzy%BF))sTGdd>ljI2f_RS`+>gg&O@-!_eqYF7L_GBa#R!5hTZVr~5yliSTRapQ;>3^HY^dSZ49X#nc4{XMjM~7Zm}DbFEVrx_r?95EnYQ_f1YMwUug>%GxsI^&(@7<02uJG(D5I(+m`61r9y|ml!abWurlatX(kM3nNBk3&nv-0rb%eESp9SKhWT%++i{>Fquq*;z&k>7?w;l=*T%iB@57_0f`<9>a)Ml_=zLxQ<9@ef<~XcM<+;u;hDp*97#<`^1{&QfYRG|CCH)36ZDW^r&Er=&qsOShN75jpUIr)z?8P`W-ZfM&M-{tG?qK9w@qVO=I-S(F6Vr8rg2!eVOf`Dn#;Ow<FKnQce|XimbL9}H`5ryGK^^%r*T-*S7Qy|F2k7HFvjwxU92~JamHN^V;RFZjbYo>8kcq1IS%J;>o(oxY|HppP>kuwiQH)|Zx`z{y<Pk_XPvw3Vi{*z_Zbu&m=amDVDF*vVZk(}FUGFl01@%4!aCiA4hlhydoI8U@Ia=8G9Tl@6>Yspz~p64TcAWx-~xuPKk>Xto6gdDlozU%2ryJVLgyZR?zMv!9*ht|3l%oNzyfzFqJ<B<g>U~jE(|05OTik&f+`CFU2lPZQq}$by97yNXvDuw<GK!$fnmu_xNOtf##yXki+Pu?u=?*!yk;!Kh~4#ayUX3}cJv~0iIjNANn+t(NivR_y*rCx@0BJ`;&}Cnax67eQKKa>Ru4y(qeNN2z>W+Z^h)PY9A0zPHVllbZq|JIp;cuc|8->=uASYJ=g&{W9w!;g@^>}E?YnO3bVI$`V6}TBO>*>PKruAh7^a6U%TZNIDyjMt4dROEUqn_M+cZE!9eb5k?5-nLj(<W{|Nn_z4d<-etda9ub>_OlRHX58shD+^CU;$Kazf7@O>dk^qK>~<j-S_xIr%2tl+Eyf1@wjq5ZIyP(hL#xeY6~nC9VD9JoC==mceM{Xq=i;=_g3i%%*<VZEmL+%V9Y>>$BijDhjyq%8muC(|Q*47(osKS@;D<8<XeIOr`JgE=-|D^Ad?b8S^N4cI@))`p9&YN>$&?aZGFLf(KrzoX#|^?R#hjMTbX;5t#lD6s4Q9Ukq!mWt0C<p@HHfgZ(#1l-O{PjuZB*ln83Y2(3OZOR#E~;&7#+I!2|F)_eLSqqzw=G6wup<Bw!#>}2c_MHRco7$w()cq9qU1~pF_57WwFuhn&eu8rUDd)8Wk@SCbxYjd%2dM|#AjdMEaTkCBK!w*)2LINKZG+Q(6{dDZ?J$Cm0Hwu8_e`CM#fbAnNhcisVmR}rFg4FBcvURg&<$PHfrqs3N8eb&y>YQYLfMn){mGjnAjc*NyWmK&6zDzMGs`e{)ccb2WVHZis*XB7N?q*<1{&1>S9dI*osEos@nTw8Dr*+TDG0D25D*t)m6O&%V7Cs%5_YC29n<NN{isGM$qBzy5l-+yN&ok%kRqa^SoYVZQ#EZ`i`zVfz;pj1LzA5a?EK~oi=70Zo|Nb-4Y>oc*H@S=0{o86R-K4dx)9&G)Jauxit@*7Oc}jXAd*WA&g#TgTiEmH5=S!dee5ZdX-j(s^L)A~G`V)@U*@|c!ji<IMEQj;Kp06(ObA%@qq&lsAK^iX?QGW8%bJdWCu8T@?eTC#n<8(8M2*@`}aV}RAl&fJ~U0_+~jGi7y#pmbqF*Ph}Y+`10&Qitfm{?s6%NoOImocXrjNm~DCSaG#nF9{P;Nr3@U*5t54({D9>H!5Ph~-zl;@6C0Nv7gWh9C?rfVwV_4NkL^jg1PDb-ow{@*o-|Jr0qQ>mpSoi!s->PWWY6Rz(*VS2^1^u~7ke)2hgrd%=w0v`k;}%^b!U^P!LgfuculfQWp<K~9|59{Tr9Ijk70aohLdrcMw^S~TnV(C~<Rxw}(qhFyE7Q<CU_lzzJtrudW4svNVH35r+lS+m5$@RWR&5)XsKnilD+kgRD^RbPua<F+X(j3@W!q|Zxs3eQtY>q{sa>)$iUo*iFRglje~-eWomEpeNIqDqK(UddIt3DQ-SOg=@4Uy_40ED=^=n8Qk`9EA%&wC`NTRraWF!?46;N8WyX#C|^1Hp310zbi`LDSfB(>C^ud9UGaA#xyS7MPDy@X~YP9@e(#7Lu1pxaGHkpk|oQSKTS41Iy6cUFhIzq6pp?^hqkZK91HzNJ|UMW!@!`g1_>FKj7$O`YA_*RpfOm+hzF=8yBRo`khKQKU9_fQ1I}_YHthx(Kq$wp)3`JM#0xb<0E9+H#s~{`10i+cY8b<u$c<0zHejM|#u(HEDtw-UMji_TsBb*0xe$R?(F%<=$wG_DH|3EO4Lyk90)=^ifatAkFN`a;PPDyVGtF+6V^cSkYT3%{W>H$dtfE9-Glxs6$}OodL^fQ>7e+{incj;qSy4_16pFQ0ln`&)T}2vvbwq!G2NjIF)~hcnia-V}MAZkB=x&#&n((+{g_H(gN30Oguhy^frf=W({dr$~H5|{3b9Rks_Hs-iZP{9{I$zJ%-U{PYB!}1%$FRjERRL283I1!6fRKndG#m{@!~sL69As6uw;@Ly6Or>(ucCc`)tL1=zi$Mw@OB7u+=Lvznnu|o-&W+JiTw9UCNFX*>eYW+GBG{Vqu%2ljYx=P0kR&y0Xd_amsl_U!>73X*Go>Z<!@E&{z^6fvX1Yy*JD)t0(*>#(z4ZD=jX5pknzz`!XpDCpreByt_<72w+_3g7M$+1#<B~w!!*t&8(a6GVZy`0@!<#z5=_uS>rg=rGiaHz;cg0C5b_S70RkXmpeA78UM*ul!wEc$kg*OX+_1n7j)M+1crqLsA0<9A8XlPI5ApD@U_3*@a-m8Zdq)a8{YIs#)`3;C!;_JPkH#;3Hre^6y3LU!Il@sZO%(yba)hyFShc5wm>Y@;cWveKB#|if`dHnc_(r9o0z-u*-?SJc^&+YJ|AsykFN78HY{m`nkDFc!&mhQ4NY4$>GF$nRkdTd~!cL}>@Aabl_h`oOf0`^u{qPUd;@<JfsZ^1!!wa?s2N>8O2)cm}6qNy`0(C_!6BlIV7Y0z;MFVSS7L3qB1MCv(t-fL5IuRUHt%W48q_|r{uUuu77n#M><WCKSr1?<XN$&ZlIxqE}Tvc0HMrP!U43jgb6a*>o)BycrI)vS;uQqKs0?XKzUz=v7&RLmqu?Q-Ft0@mw$Zpnr6ury6_{|nZ$zu&+HQHO}3NwV~DgSAfm9O%7^}clSbI+_M2xJjaLm}Vbdo#YAM0C$y>Wd^_o9jtpsI*41x!714mz$*2^5x2~pT0e^2N@Z$U9^P?u~b%im(5*Q#;$d?%CUo~=ZAu$Y8AHfC9_SC!x`fzD0L3ANZ?#!51hTIB=#!8WCQ>d6aa%T03<+2CX$GRa>1yodsHM#lF3iyqu3~kQ#7X#Vn!JQ0|Ov15CjMS_Aeq)A2Mgn;2|x@2?+x}9b3?lrug0!#$v#Q<L!WWE7g*$lawDC>#G#I5rBA*bd+oUk1=7Ju*}D7%{cipES6T|`wkZD!$|7;|01PDp8|lsK%=0GpwS3)b&=};_>vUw8e_ASG+%3kR*T$!nc;ANZ503TcT!P=sGqdb$W19W5hR2JhZV4eg1hljfgFCvlf4RasXhG~cOG1Pc66m@T)bonpNS1?4HC|DvMK~p(gQv(0MKZ6GJJ>r*)l`L-*0I26lKasSVxhfj~w3LCGvom@HJ4UK6|Hk!DoeL*hJ#JEtJEm#c4D0D3^dbkwV7XbvwCpJ8R}^#k5)TaRg5VZA>Fm)?R@UGySp&!5~IL9L>fsx{zUDt+yeDuFllit_1y6{%3_@;pV}A1g#daAhrBHN6d`B<D}4QD>?@a!LbClC$bxEbQ!y763V6W2}u*eynJPwErqr8P1f>28&p=8)=&Zfwu#j9DIJ}O$tXahI$z>c69Pq4p?nsGk8}tiFS#;*k`_lol)Lc#ilgY>%K9+>VL?e$x|dhb22D|kYlJ7u+du`{6*wMrDB9=|86N^(|2_`@#+uerxac0E+=Kzc=J0Ll^EiQxg17}4t~`8>j3#cWWI!5p-lr<ra+!Q2BKm7yUC+%2V>r{yg?I<ZkO9yMVSHn%M$=m)L7C-YfKa0j&yT3DEunBi&o_}1?<%(6<8eI^z@E4DgRSmQbH&VQ<{{%~9jlzNvmls<BQuMuv#JgFh7%;~1wmbzLBR90R0yX}3b4!sy{)+{<mf#W$FhY(Ru+`Zs9TqB#H!S#BT08uGzfVwWfKUP_~Hh7qx>#~Lqe=?ngHr^ptOA`lBU1n3)9%u;H%(d6zO8%TCH@^C3v7Qq1S47%~^J#n2>H(v*(0JJ|QuJRF^xJu-AlmdD5BV(azp=uSN<RH^drbCjzS+NHrt%A-0-x<8|J6L7Nu@X#0Qy%sQA8Fa+v+Pbe|v@QBG+hbaRUI2^g^p%37(gwNtlmn-F=`dfxdMD+)vcPnuuY9)zQ3(D#{95Rh{*ct#N`m|ZRgDcBX{Z^-+iIE_8ye}oO>e!oP3>_%+8Nw2o=R0q0>bT4$e{%8ljKFnYG`+R&*TezQgiol>Q04<79_*>>r1DU|Q=E7N`G1TUFeFNZJoLwhW=z2AmX6w%fUtzY^q}KJW@*y=E6)@>G8Oisc&V~Hssk!WqRxIoPbktsm*h1sFnYw<0r4I;pYS@P0L75tbVoMd-N2D#YB`HUTCdJqPw}VVSLRI;uI^hK-E+DB_^=OWtk~lT`!YP-?OInx0F#4`^<gL=79S8{o&@m>4<;%+npB8ZFW$^YCc-lbnb|qdSuiDR1Hc6kyV;12U2K)f|Jf3jF3bS%a{GDq=xiPZngj!h)FN?~P91`CkJayNTj7Y5Dk8_1n-@HDATq>r?)uPVil_5b(uUxewPfc;y-GazR97?Z=|6#Kpmr^2{K>w1ZVuv+^q~#wAk6}Ap43|)=6%m^VLSF0AhtJ%ncJdj7BvU1#c9DHPlQ%_tk>m!UU=x71_91bPl)HmaM1iGrKQ4ZNom>6v!fOeYw6G-<l9WVFT$k&z=PpHGjvsr#4QJO@To}r=V2Wb-NyPEdWh>I!sDr%1|uh#a5&>qSksdSUO;0rd^SEv0LiX`IKxzof}ED*<155r^$F-EoYX^y&NR{ogr)i`c|`WOlPo=iN6{4p9@`dQTl{4R3}J!|Hk|2hA_2al^prpllLa&?f1PmFrtisQ8E<V5H)<CAv}g@iXtT9t%il=IHxpjasY&f+KG6wTIKy8%u=0W;)cB$2H<|Ap#$+4JrHu!_m;?nTOol{4_KH;%IbFLc6rK{J^IMejyWbO=7@qUg9t8D9r|;AC^JWJAt9=AxYaX3U9|${-*EixUeyfczT=PxkPx04k(kxz?x{|A8R;`7E#;sjZB~Aes(%qk96(r~d<kv~jATQd)HkX+E^Sr-AzHoUUzy)q_W;L@UqaSS-Ub_yXWTl{{I>~#f5W^#8_ZAS7cmVFm1Iajzw0{awLA-Ej!{&Gyv=hQG9z4TpyRJu*XrfTnyP(gPh`MgSwjh1b@QkE-1AWHRljFvt-cM-{h+cqz+Wf%e1w1yh1noEH7$V025P?1&Wj=IO$K}6%Y66V6)2q%_7g{9jHV!xJK;bf(i?8D<NnW<8k?0wfar`phm3e&z3oUk~Z*1|C+%vymP7H2)ShOck4kBhVpehbqjRvl*jRKWd1pqi;*p%uzDf}b@Af)(r5L2if$c1Mx4jZ9?yc@-amXJ|Rk^5AmeX@s_Cs8n>LTPfH^&=P-qnShI4~of|HhPB=oFOC8yogxBpwi;7Hxy`XH^cky2V-nzh2ZE4qbLMapgH>i*DO-fv>>mKOBDY*0wA)<kXWRT8?2~TccOiVRxgE6di95t@6{w)s8PrRYl|toPi4Otem$HWnPE9MSk6#!$+WFAjC|@9-lfS}<HQ7p+EM~%<e`<=N0KF4>jN|#Nr&u{!zo&|!fhI@&mWg(RbZ>oy$Gh^wu+w)=B%!|5Y&fu9)7_<)@d)<s+Co`!Ct<W@8*?kMaD(!I>^8DVS?(rjkFy5|9^a#*RNfk3g;W@or2xakg0pKopY5WvD;`7$Bv!RVa@{58qPKE`NAnd^GLT&3Hq+YKOGO@>1V(0A^i1u0#5W%InYI9iFuRmyE44Y-IvFANi)*8TJq1pvrh7QlI-=Bm#`R{I2^Ll#SPzPnoNEq-%T<w%6qreDIsZ?Rvn*N1OIDgth%N*2=ih#zOGg9S}qwUs1TWM1GxnvP4n8aEy;XofQX#8v4@4H!p1}N--trM;4xZTz@M;jq=w+50;iS)D(DQAvjbh5+Xr;T8l+(dZuR6}9f9pgO8`h#%UOX!J$|GMc?~D4K!CB(r~K;cQA8%-Xp%Qkfr=;Ujl?RX5BDh)$_=Q|tHLC5p-eZ4Q6kXe)fxs`Ns<PE4h6WML69mIx_s|!iRd{UoDz24%0VOKWI=1EP0x@ktY#!?PLz?P(cEwf8SQmKP^NPMc&?0b0+Ppr){>%j4s1lyaRHqkA>D#I@@4=$h@!!6gxzIm2Ga0DF60`-nM1dh$DjH&tX|5r&W=<Ak#UO!m(C*6eedewpf5VV8Rl;KOpfDZ?H|O&sP4^`h@U%KXr`0CWiOlC#HYx`Of&T3`xnS7Gt6<DB;V7!4l+WBU*4-Y1loj@tL6R2x%(;!s@wbi-To=hbFm0T^dm^<LF6~v(q5}o@OU95dN@Fw5qE4aCz9NY=jkQn45~@&Pw+;8!5|R6LsXa;MK;8ucKntFjFp@d_XL;ex2Fk;B?0NlZSa2DHk3y2I>X<DXCuQd+pjGYid;IF95PPOrSm(9(;(2?S$t$K+)9YR^irLE7=;Gau8=~){(XeR+wcseVb~==ew$?FLiEYe$s_)loBDnG*KM@CVH;ATtQG3#E+OcE_(J^d2sW1y@!-(!B#&nsHcklkK5V`V!OXI@8TY}Dd(73u!2j&%oWd_BdNtuc{+XAdRNS*##}dKJvsW=F%4vkO4cG$ai6A8}Q?f>b+yzeiQN;3v-Vq?ewW$CTp?g6P^WeL}QaKj_2ug2Qvyq_MOq~bT=9+sbxvw5r>;$o4+a#RemHwh;@L;h~bi$JeWwaPaG5_FkAwGy3OsED!Zu9hW!f1njqk1|g(0)4jx66;V34>4+qJn*CKex&PYTL-k_3Q%RL$pg*msgzw`vZN6p}wfn9&3|9oS=)A>}MAccn%P*{ld%gZhg{|8U%}(fyegcy2L&lPFpIJESs|j4w~p)$#2xVMc9(5m$9W62|s8zaxsa0ss{u#FBiEcj++12D1gaHBwh@&Uc_wr*5FpS&ErVU!>+Ad0hB4c^^HgetuT$t2mMhaG4JC=y-=n0NP)e|lG0)wcXl>6A}nd8z*uZOi222H8Dt}s;-QX%P}7!rNVX?se9*cMO}^US0b@R>7bySJ+RJ072#;C!T6M!GoDeh_S9FvoluS@jt?W9x7ut#i%GWo7<|N%ldEJ>-!OT$Q8q1uL2)^1tzbN`{u4!Z9wV?#|J&0pCeM)Uu4k+zsK|`7zj$+>${?55$*idK|Az*SIt{FpUF$uR<z?HbXLws0AjT@oHhl^znGAvA<nio8+11h#o+n_uu=Q8F$kKQA1raPLyPvLqG2{B4QTh8jKsgs>E07RE6ON0fM3i7qNl<enpZt-7UwXmYLkP^Tux5$7|f0gtNwlx-9M6|3+QV)iY`IsvS6=WdA3|0rR<aNBV^C|Uyz{~sJ*k&?w*LbE{xUXhNrS90cxLQLqUaTl%0Kh=DG9yLc0_K5oxLV@^+6C3R^${*0f5dgG<bdh94!ak|g+7x|I0m+rQERtm?i}m&l>#+b=+2!_ncs0?VF;mo5*^2k({1^oSN{q$2LbYd{(Y0!?}~;Nf0w8)0mc3`xd`YFPT1GyDOw#<#TYUG8;eLaL$_0W(H3I<uyrrpio=U1E`szULC^-;79-#KhBXD&zHR}CxO@U!`4W|niMD6i|4HH*zqx;msC#OcU`ScfI%4H~B+^h<d!4C>AO|>;4*wMrUn_Wlw*jZUddDyh(k)fgJY+pih@sx+E7Y@@6Xk#v<t1?)uio7>EybV=<AwyM>@irxXi!vbK@*}8925^OI4snTV6)$RPPX%mNn@_-%wCX(%!{o624vD7>MRdPRq_Pu6{qFtlC3lo71Ely^=FFW`6sq-KExEVU4Tuw$R`pU=6p~k{&NhM09(~MGnNP^=OUdb11HWP64>$SY^ZYEq2gCP5#pgY<*4eryZzFuUbk``?b&D7#o6&Hq|wLi+zH~$qDR-JOt}`c%=gPx@2NA1^^#9dN5)+PeUT5TA}8THNEEArWA$KDn4C%})-*(g+Y(hrA+`*Q0^n)JoweIVL=@E$K=;84TGO^Q%DwEaR0*3R$&j%Xt%?I^yqpN*w+>3(2G!so#eDVIC6JPT5*Md}sJZoiOwoL>9C~4Yf0tXnta;?gQWiaWN^T(xq)Qa|_K-nWj|uR5u^Q8CN2491^ZxWH(vuDb7weX(#&s_Dd`VQ`GwZm@_;J$roqYPSxL|JlpzBPTB9#wjwNK6r-wixQok6xKXL_U?3drLsEg9VAz#55D#S`7xp^c=YagB9U_tFewQyUnID%B7xl7P!T(y9UR8!~qD#Kr-HU#cCsUV6F6k3JA%o_jQ>wtqbFlm$Mdpcd6moEoI15MmW&f`34`ZqA))ioeY?i4t9P$!?Zm>WZSC<wLiXcXEId!YHXCKRfYWKu_qroa8-uQa82q9T}9Pb9dC^BC34dd#FYsfusON1RA>*j#|m0dW<74r<s%T354QFJnILqd5Os{K*$ZP0Prw)c6lDoH*5%x##o>`2T8|eTY=J_Yq<rkpTsh}RCyfvYG}D0SVwOs(-8e)A6J$qkU`TEpGBw7pnQ}D`QY@pDl-1(62+V4@C3ifBIiz<W$Gt&IxM;~!UK_R^uU9`{qBdc;D9}bA`7DYp*0b2d-50`4>OwdN_r;a{5%%z3aC=zU)<@uEVj6D0|>s9feKsA)i#>2%)XS;{O)2|D)inxnvFAolZ`O?+#RQoj5M}Tarv>bRG_F(+9mSB!E3mL`-Z!O_rzsfJ(yW$D@s?XzXsld@$KzjxVOX8&*l#6vZ^b!Y-f;c3lef9HhB!}!`n*>-?><GeK3!`Ohw+me6Qm;r7K^=X20%}TjOtkl(aE3)dNKOF@<!uPwRtj(|pyqJj&l@nA8v+MS)_PXQ^3c+Txf!e<!*(fbrch-`?ac!k-${kzZ}|O~tY00}FVscO4Cy4A#m3J{6obUW7EUB3ouIvc!gouWbUdgblg7H&LC6ZgiA{8x~?viBphr-fg_@%pgG@h+rx|g>`ia4uEjw;?gl;^D0XF>jW5(s5=hQOca}ZvsnX9(-v{VNI_Pm;y>Y2bmr!%%i!CuH~u||vri*S{!i_QWJ=)*H6Q|X#J9UBiZMrwock=6Z_56bC`o6Eq>!d3mq;aE+bryIt~hH9&OfUcyV+euD7g-l>;_uHb*gZOs_5*kWd^WU$|KB`2M5T4zA^8l`7A7<*HuHz5Z9D^skX3cs<^$6?_pi$6^EvALv?TOx5OKsgdw9vC`yd-iTB_q#kdgX^&3w9@o=W?cWL@aBegGlYwU6y!Z-Q%5%H^05$c*A+3AIY;9IRobad=vpsLXQVA^z6!e=ER!x7qbM{zffJJOQfY3e*tQL5vGOCc6C>dFX+ckZ|z@>`?iN?=^(TCj@^69z=PRfWSob1~-$PJBZqKz|sdGNMarf#L#$cuL8}HkH!=ma*buiy#6oVa1i9%Z0Zhu`QN>Et%oMN9tK~+-YA3de}^&i*;9vY>w5n8YEvZOcQbAWAL^ptqmxE1`D&cD4D$Xku|`o&tODl9WsNl3C>^)CBbPE8QEr*6WO&~$pZpf8A6_(tdBUwXzM7%sh}l?4x8_^r}9<o?Xcv|bUHp~Od~rOwDz#>>eMg887V`D8plmJtn?k<`IX-za&|7f{iexa_NGTlZ-Pu<^O&5Jp?&B%UKl@e#xw1@^FpmzN_2fsW6wsOLT%Y{@R|eXBCH&(n^pz1pR?EzY>fgx>i{c9YM*|QF;{6rX2GmNu67^&WFtSzOH6LK3vqkCZ}e;Lv9p#_4vA_m{-kde4&;$@YCw{prHzOL99o9}Q-#&Ra#i%5T}%ee&V{z>9BlCD8={a!upP0szf{*$;0zYXlq<4}POTgJw^-m>z?5{Z-S<SwnVYM5L|hkCqWXZQr|t-;eO$_zVxtZ|ND=*55YL*lQOoOlOQ1@4n`zG93?)qACjgRcVNKc8$}%Fx%<uqpV{pqHJqv6|b;;DdI{w33(vBEceFlEwQGsk^=M5D*oU{S_rV*ZY#XXr?y_F524vd+_hLp?YJlrm^d_!s2R?Kzm`Ssc!W4-~@_DuVudie|xQYfA2Bb|bVA9ku2|G!+4?=M@5nCe<u>sdr_N&%y4{{+7%<_uusijqz0Je7vJ`~D{hI(}R=`A0My&u>t}`kNp=$>-Y%BrYy8-{{KM^~rbEfrbpPdhcA5y>*1h^oe849q3ES%k@|jZYM8_3R!?1`5gN?I8YLUXQ{6n)nG6h>}6mVRn72zU<z<EO`V$y2KVM2k^KSz=Q?SgcikdO<G{rEvLgc9X`6mGtQ)mn%RS*x1uC22VnV-W`1k|I73WTNP9<!;&rCuCS=+QJ^`@F5;u-1E0>D;AU#clo)M8&#g}nah%@@Gxg`a)QHlypAJ<0WaQdy#u$ntGQd0OQIh!hWbT^$^GEVZHc%oOqqe9b<n%`hjvBu@v^C5tIU6efLi^^Au5pA3Rek11L+Quii1JmW^0`p<|F5I<LON94NSyB#%xK7C*R3B+q@l%C|aOuPMReHsy{#N%d3mZ!1*5EvLamle$I1SZ}LJWlM)OHeEgt;O}_CrL=w*`&Cu*=fIohDI2sGl7<^dwX!hQ6gXUdy?xzHfOy$NhzOht5t)3WECbvYKIqvL*pOnzDUMob36BgP=ka~!VzZZS+L>%EAejukR*oEh(6`jp#cR&3`kR8X!Y&bVK2#c6`?E)nnkDyl^I+l^uY`xXftAXhtu@6d=dWqM}ujGbRvRWKscRAWU}Cp#!Yd#Jz*^4e`q*~aVpkuG_vc>wz3hTjl&YTCI_AkY>Q#SL(WfPuW=r_2K6M(VW8QQa^1_!&#4UZy&$+R%V|iK!<9t<%?+q%l*mLy6eF@wlx>gJjS)CaX%m2OC@?h<O&+2!_3Urp*RwjdXjf&eYsQM~l{h8mGk)-lVRKiq9^FVk@1rfdyXM<}?Omsh%lMuW1KWyC6G0f34P5_r*h9*UKt;KdawCZxn*F-+*Rrd0AT@yatg3x?2x1{H*W68hKNLu$&;+@`q{N7W2`{1X-1oM8SeVaPPS}suWX<K%fZRD&n6AyK;_Gcb$?sfg8rhDocLkKh4rCC7j!rwVCR{l~jWUiY1dc$yicD=5f7Muo0(C0?H5y<EVl6^H1=90q4MnEq|CA<O3eUeE{NV1eoL%y&7WU_zt|62zPWtZ}%|fCm0bJ~cWj<6k&CmV%7aokuU?WPIK=})G!T&3;dKRsb^o)l-u$N?~1d;)3M$~6cdL<&ig5G|>HK&d@jR=m9zg8?R`k}cJ5$QY*)4|S9`NsA<4;FqwqbIAoiUzZPo4v&es;WHkfb&(?%w!*JGc9kfQHx=XQNpCmt@W>Aw?OhH_yvhT0Q&ASjHDS?b|Iz3$2c2TJ6Kv5KxGK$j{AUbU_V#g6hS{5dHk0z&*vg@$;)`Rl+VOm_a5f8O^qCe{EI1jD0uyH%Zp^8qKD`zxtgpK@=4zi#G4GLA3&(1=j4e(Xzqz3_b>^&m0$JUD7HQxGv9Z`zMoABvm!qVfL<IjSFQj?k9+>sB!^PBHElkoJ@?iP?c5lb52=Sff@IQ%lh0Cp(u5Iq5e_WfzwtU<qXUf1!B@3coDF7I*1C&pLlfv7bN2D-E}@y>)=_JIsUvBa%Il_Ms}%Zt&`Y5rvZaa|g%BM@)fpll{3lltj`|u$(WE;KDRp?&>59>^q3UrG6he4PG~i7giA{|+79Q+E94ydXa7z4~q<NT5zK*<`3~48PJmqJ~VJ5Q)A<$r92E-HN*XZM%cefok2PWuy%k2vs!hobVU&oM4xV*uTN=fZ>ZF~jW6d7i4<);Woli|@A7`sjv{gU<R;DQ#X2ZoF9=th^7qzzb*Tw&5!g=TL5Jdrt#j$jL&jcvIsnlJSDb0ryPrVxHgbhCO0h?9N(rRQn7gPdvVLuCXHVtEqcKx@%qPpcMOVkeTvQe<X!v31i0w`C#%Uo(B!yanat!|}Jr7naKa)k*wHF4KiY#kqNeYHWnOMm^yX#3F<S_Yd=H1He31l8hPPu*z$>&H#m9k#oOX)p7M)2r$5vFSpz|iB?D(^psb!Y%FkkXqu=lY%YG(<%K4k0}+#>5nKj2ZMRtgpd}$tqpt<FUPu+N9-0Gq4M}^OSA-Oqf>LYQKn=6G{c!K_VQ29ytW;v?o3#x|?`yd(EZ3Wyfagewd)mMugdWJXjB;p5vL68M+~cHs3o4?+u?$b5E1hITZh-mvdJuOczS<`i;?HQ0B&E5o(D_ohln^8=(|f2s&v73GpXh>(1?s4h*r6LYod7`siV@-uC!rUAK{SW{lgy@s$Ey9aGt^nqTj7*KzC`j$W62Dw{V}7FD9nx4iIZ)V!STy~=7dLP4|TlyqYHrv^h@!weJ<Bm8y@~xh5ZrGs^1{U*9nWjt72x5(SX3x83_avjU3Iho%;DErlW5Zp)OY-uH{o+=#Y7ajA9WA<jLZH`C@Ijc{e!zIbSW<t~w(#@(FIE5mkBxXY4Z&QkSs=r{sq78|0Vx1rledX@rDG=UF-dFiYW0S+Rj(7=e-{3e_0VF{ZiDoG$Pjb4MhQ6Q^U>Ns;>7+4~D)_i3f-ZPMY<MFLnl$gs$RzNCcKG1N!#98SpK|A~@O1z8Q01?z&H&pEuLhng$qFeD(Jm2n6wUD)}df$dBOC1&vhiLhP`;u{W+HzZZ-D}M}8h2yt84VrLUC|K7Wv_|lk3+~q$WApsJ5dPVX{^@(Y0=D%UWFoU2z(Tx5g0x#VR(v%vO#%ubD6&;SUkNMuS-at=<5x}6Z*1h4;~3*$p6SxDrhH~xlI=}(*8pAk46UM2e_C9o<Q7Xe)UOU2-vqm8>N1#p>zl4av!_}FZFJx+1K|sx?yUTvwfN{t-ToUX;N<8(0b~|G)ba>RF0Ax@-#R*q^&c4U1!2~l@lHKqaM!@w>bP^hZ3i(bxqvPe4MUtEjC@Lf12LZ%$^Xn!q%faD&S3S)gI(!`b$95RqBmc!2uBAo`IwmFNc~*IYu?eAooK?I2v>7uaJcHb)N?=p5_5ugCg7D1Ep+0@VrT(A3QAZDF-rve)pYxs-7}ACbYO;&WMN8`O9oLURRj|&FN00!Hv|MYs=J}$H*{bOp1V<34)JQ{)emd|G>C}v5Q;#wUXC%c9=Jw5ulSxjM8yX2pq(&}|Ask2{zaUGUZMk3b>JQ{&>N{p_9N?E_W+p${0snT^Eab>(8f7ztK`_Bmba^Sjw?)kw}gxxgJ?g1>ux9eM{XeMuR<u@j!pYeZn?aZ!Lie%m0fh(oetecH1?eN%m$sC&bUZOo+UvR*2B{!todFTpCQt-4+dta#gbbm{Z#?*U}$5Isyh6;xWl#CoejjUIwk;v7v5a}F=i+}5nST3-j@$)`k>rfG~wp|q2I83Gu)B%Syq=<*zK&c2OCUlb@h_ogQ`&j@Y+H(WWL_ZcTJg+{PAA=VSlI&#Lb@@a0ycg0eBg6C%jO=ky>HjD)pv%K_C=q2Kxr7G!Z4pebsWml~8W`0Ri+kA|sRW6G1V;6t~4aF{|s=$|Pti!FqhVQ;{#jPdwaVMgE8l*gHo>UdrD3rZ^aY?yHeM34<1Z@cjm+Y>4y#ufdRAT)8b05O~0h$CNK4ncWf@dkp<1Yh6Z**Do?P!~EO0>~${&sTii^UMPAN$#KhWpUV$;qBq>Gl<lurNlIS%Dm)n<p_A?`UoQB|4~ONhLYpp6PtF6M^GVt_-TcJMc5SqCm$x`Ij$OJAe2fqraw0Q$wqrbqp5}xF78ZXLX-M6WGm({6J#?0ltS20Snu(AkQeMK_3~-l_r-lKzPzob)A&Vwpyk2;Pr$t&9b#h3{Lsmnsy@m=fxNTf>&GDTuUxWCGDfyrg(6<eWLGS_i;$HNr5Vc51!aZMB9GQlLFc4nR&0*gRFY?Fyv`6e{o(OH4osaisj6rNkfD{O9_MV<6e^4%K?e+t{8$NhrDibF#OiuNdO|AQd`$pNC;3jv;h?bfvy_r8E(IB{Rz16pt%091##E(`Y({0hh2{)K(<?R{ak$39mh(0JmUGZAmtt7#c;2X8rgtGoC)4&&eU$ljSwvIS($@b%d>!s{lbm|mcpqz<faBd=cJd!c0g1eMN?(k&i;9Mjuq}WLM_*?BmwGi3}h+2W=s5kgYLi40$Sb@+&l`Ot|FnJ5Zl^jf2uWSuKFPmt~4vZUx-3IvcEtCr+mFS5Itvv_S!&`z17GTHNb(4icD9Y!K>;sb3;)w%+5~ukY*zQ&wM*j&(-Qh+98#Y*DHeKYR6hW-Ao+6bGZ6#gChk5Z|hLn);DF%U|rP_NUSATNd|GDrWGut#BWPyZP`T$tq1a<6MM*l#rNbo@i+3DX$0j};@X!zIkb^q}VtxewFUuu%lPQzfh1uU^Ee*jv>Ln_e{UJvCr`V$>y!OGN%OFHuib4Ci-9L1uGvVL<w4Sxq{5fShVouObfBqoPeUpc}!klTiW*WkDALanW0Y!;b!H9DQdg#<p@!`>S-=1KsM@FwF%Usopc+neYO<t-dC-EA=z5kbW+Lhw#*1Xz(0lENxI?5<GJd8lrYE0lwbS`E6hcyOfVDnjWYG4Tnpo1;1(UFplEZv%S!M7MVkac<HQ_I#>32$rT;C}mvr1#r8U1TNS7ixU)^rlsyTN(^!>Erh}B=<729*TUS2<w=da@N$lB#`|7yMei7(SerUsIC+bQ1<JmUE!7UkV5v9(ZvmBICO4YyAbH0-qylNJq-3Pzd}B^I8wO|FH&^5Ne^-vK9!m+)nMrkc3r%uu$};0Daa%{qVD-krDQ?5lqDw@{C;VxLeJRl3sJ*IV?~#tLhKjN2CtIP-fquV|dWi4kR5HZFgdyePr81kKxE+G{zfPQ0ZBRQOq7j@Ul;&#iTzDJ19)HR{wLi2x2`*C<fbcpu(ebF}kO|)Wgp!D<Kq21ycPXAU^#kk!dKgXC&0RfmBPln|9jBC}kQ&x0tJAm}*c_?Wx4z|}6nf&;y(0Fm@p?TUD@DK58^QY{XT(tOahJtPbywvNwsL3t(tx!GPu@5d#|srw1FpyNHK2YXSr;jvt^YbWF~@neHO;;Vnp#J?)Ad|gx4_`g{B5KG%EcPhDcq_hBJ>PF1<JSonfEym;qQR#DDt_n07qs&BJl)F$|%U02fTcWsffPLQ0bYJ^4vlFX~Wn<&d%<=PMYCD9-<|=nP;CsQ@mU|78{%%Bgf`v+X!&@REoqyEH=2PE~Sy8Td=iZ1upjCP`im<CC*x&Hx<>I0SrfrW6m75bGNQa-cy*6vICuJmrA95i0|vVkBr6&M5K=2!?;zu#G2oT#|5R39b90NsXCI%1NYn~oGHgPR?+?|!->}Bz9@9rzOQa};nUsq!5t0H@G;+k!!)UVtTKC|VNh6(x}6{ioV`S~5knM&H3WC%S-+!1u?R6Tjid(T3uIhH4w*j`N-%=vLXHjSHq|Z>1KG>G+C10Ss1g)xQ9R4{FT};@pg2QX>KMq=fv7YmF+9oKuN!?UrZnCbfm&>ECC_}7ue%tEHRap!Ziv}M(vak=zrwCF<SH+r*Sv>d4eS|7jZ_!5cbk2$x``EgQ+SUjWGRLW1G$<Bx#k$K<?&GT$H3|{^09aKZ9-Z<9H%l|Y3UHEJ2wpk!a)AU{W95M+f?p=BoZjd*1K?rcqo-vWn<#E{C@siHT#RxY6=nwaOB4^m_+>eG)s*G!XIYJ8bu!!iAbz3Pz2mKNbM3I54S8rg=BiUBhfLAH50&yM{nQ(!D#sc%{ya$I%mm1|F;;QWS}8bd{i_m8+j#-D3{7oR_|6FIED$bIy^APl^$}BGQE>2g+UGci|<_r`HWc$mYo`RUD4hhimk=%<4)xXB&pey-%(^ocyN6RabB`#d$-Dx7aY6p`HiTR%~IBs&Y%!x`6gcu;rw1`DX~RNyR55I1h`!>)!INY;jz`mw#|3agH#0)nQB%Ceoen@u$>+Ms<`WbgF=2{HI#`bZ!6LQSG<-pV95$!7E<rp+-lKL1`T#4Pc2ZUEE9dMA~qJM*cngI_y`DRJI%gB%f^tL_rbO7F-#6o*ofWOi-EvH6w020c^i<n_?b2$eKQ-@wNcE)40$3vgdH^3&e$n!6R5aIXCC9?3l7yX56#e)lbQrm0${l~U^94ismmHMD=yK?PCes?hnHQIyJ(UnYU1LV?wuVfj5c~QjKJyVehcfXv|PaW-ig*R${-CLpsow4=|3&H7KMu)J~LE<2V*2OnqedfAwQe&Y}A86*PgbzL*J5_;tBXyf@oEcQ0*l0AYi07NcL6B<FG^|Bj~IyUX=#lrDrJMMUY!w9PzBuw8llt7fnjC%x<{UwsS%mEGbh2=A&a2+(tmUtE;S<3S^AW#8REFpzs@Zv5DlW&c5phxKdoYS;m^IRJAM7hIMFyjT$NL&>~OhF#VUECEqyR)t*}TocnB_JrDxUB$d#}WHZF@7LcsN@*#_;Ujo!kc%y-TG!8m>tZ5p{DABYWx|X?2z6jcv6dIoHjrR|px@$;!sFN6;S8Ox8-84EhdOlbCTd09uQWAxt--D;6weAAP4g=F08GbAwAVFN~OT8gW-M5D;482!mP!(ol{R2KTQDuE`EN6dD6J|AZ{&Hhqgb;~f6UWP3V1vj1$if$34P7grerkeF+<ib_gEF_Iw;Pq)c1KrB7TS{WC$7Afpeqc}(*K=!_XuW1t0q&OE^jx4v@43t9U4z9iU`dsn@jUL8l8OG7Qt;z{$xj>h@tUXbe*Ib$0Fb))6!M&Xf3T0QWULQWmkLB)szTD7EW(%hh~OxpO|ra6EY`>@UjeZH$mn;O@*5Jz~2zTZ>8R^<U60n0s;*j&e9|RnZoG6bovnA7;t!<q$}?~R2rein^)BxL-62+Pgw|BUUId%1jOsJbv9>a5Ih?^f(7N6oOGT((5K5~xa+3Cf(evF;Xn{sA;1xdMuDx`@mpsQOf744v!A~3rFWbIfl1Z59n`tkUvOAZf3B6i<c(M$Vi?d?d<NiW(|AjtrhNQ%CfAf|reCF^&;D~@s<=7xguCqitkPDD&hXNzSDyQ^fSqY&0h3e;0&=lRiqK+`6<P^?)R(|k?h0nZ9td@evR3?c@N5$1CaEd3BsWsg1QDL3Q#jMyIHjtz3pDk@OW%~(xMvYdL)7FVqRQGQYj)qr6cDF0*VNRYd4!p&*Lgsa>Q%wR_n$?yU&z7a&{GyQUZXA4z#ONaLPxni3qq{q_tfo{6Vd^tD4;~JL2AnitWOuwu5+}H<5+uba+>(^eM_N`9wY1#k~i6h<im(<tmn1w&ycb?kIhCpd{$QQ_yw`ig^&(Ve!=IVUX=Up*f>Is7qX`ZD_gDb?VbsjqoxYUnC+SxnmmKZ{i{v?sE5!lpgj@A9@a0Cqwa$CpDBgJ`a#?i#(6ve696hen*R|Yn4q{$Sf4*}ZOS^#A%MT@I#I^?vIGAryE6f+#c^Um*&4$amk%ZNz7H#<p1E*}KU($`dNfp~upB7L^h!5L3;|-Xx&ew-QHH(t<UqVO>8{2i6dc#qAx1KUn8@$DNV>|}DTOZM0o;cu9O`;n!$mH|_J30;pGk;NMLNq3njw4LNaXONSQX*CNxBxHvl9V2gP#yU#U};~VuU^ty26ik-@!;aR}GW2kQ#Utk2+CKdcQ_5lPFwMx;7GHm!Tl7Ki%!7u6>u37aYp3hYUw`3|lZ=NA$!WtjkE}Gtw(`X~Jjx2)9K3M*OG)BM*p(RC4sQCqIDRYbo19-(XXrLv2cfudbW)ht1_Ih#h^JlAMX$g|xRyOSEut8L9tC%T7r^nhDB&G?Qu4tHA>n58iJ7s`iT1l1)h%i)za=igNb`&Dl7Y5eyd-5q~yx(jvoCjrG}<!JB-(wIKl(++n3$mhx<5e6lHGv5f@AWIC8otFc8qgr!i1CBpck>x98(WX*2fRiT*gsFynzcq~Q$9pp&UnEIQhQ;){;%`cHjqdoIv1;?wOG+uBng29(_{kVSU?~vWtV{gb}CqribI!=$ztFHeW-zXLs^6+_^S20EzgXV3bj#izzryjDl^4@J6hMym2CPo51g7im%B767jjU+xj7^Y%jA`Po7)xxWMSq6#IrLcjt)c2JO=S4tTnKp^67E^?jO`af-lQIJ1U?jae#7fF@faGsU_0E@5-BJ1EF1Qm5#xDC6`TPJO4^ccX#f&B7)Ll8`ql{2w>uhlGhjrH#P^z<F(y_jLWUhP}ReqZ*30<xDC=WN+_PWB0=pBVuB1BdJ#5+VE(l1B?9ncBds}XMo3RJbHbb0(@R?f(ou=w^8+nPPJrl*#x@uy9zi{=`Rz7nH~2XL=0Xk<_l2#=aqa2~+q_flfRhEPcF5Z?9<<xtkuN+E{1Ouhvsllc@$l9?>Gliel|-J9^>@ltqPiVn5`Kar<lRnEO{>tSDP3eDxN>pAjYdx&+>+{|@1E+OZC0Vb&tS&NJm(xDXf*iKM)%=(-MPFzfxvPYDp4l7MuT#IaYpe!9@TP(QG;Pouvf)vCn*-acP){>#=ND6&7wfT1<v1o7@%b?pXhfx_T<2E<y56aP{jK43MIx81J{0KuaIEL{PE-3}ZG5W^Avb)m}@FoXG&Fj<FUw@_IZc=#cNmvTU&T{bB>YIPx?Z#b=%)l&HshY0VCn?!V1FZsAaWPR1Yy>!rDC}fz07eZ(NInrky<$@Ohx~1=a4)UHr}VUZ1h}9YdW|sZn#Nhlu#mpRkg<phFc+~93Xq9Z0v%=FQn=!+5Z61CB1nc%_Y<xYtf#~0Uud~f-<_}KpS`)lC`f9?h#TV)?{^m5%2fX07O6T&<h}Nx+1lK0+P`M|GS;#~>93@^e;vpr_ENQ?<VOgk=H3oW2hN->xhkp)S1z-Zpm+5BRy!m*H8(bc?xx1EPc`?EG@V3K_g}g}Q9sVo1VSYn7qCVc8CvN+_AM6_ZbtO%v9ACUZh!;5;~+)x|Irybc2<AI1=xk^>Ma=x5w}1n)eIb>a&M{lvjCs@e)HP;&)s-zjgra;Rjk~Kl~H~zn0erNOEU2)3>Kv@cykvsEet)N9b(rJKt#%S@0Hoo<KxzRH(0u`iCFB_nq7U!r7<9ya%eb1(Fbvfb*y8-a9neEEDmsk6*e>=erg~HAnG-pB~}K41OTqpFQ9dde*vNQl3^0TGZme$E#L-05LjIwC%Grkg>I--Wr-RH@`<ITLGyjv&heR1j_x&WB~S;tCT{7C2te|1U0O!a?I+BxJuNPll3H<bZiJI?)m#M#YHl-D)JC70{A=;Hy3xu##$?%jpc-+b@*%@c1>t#g*eL#x9N;jGO7~$Y06mU)syU@TFmpKtq9g4wqh0qCWU5S^wE?^s-!W+ZwqY;Yu_cF)(B3AZcBh~zffyN``CI_+4eyAaZINjs401=LdDd}>6+xs0!0dw>UHYvwQPX8`@ao@{Yi>c$o$81Qepv}jwdA9+!1Q=+Et<2=z$Bi#%S(kOwAGhbJKGh?1qe%_1a*9Jv3w^-gh)C@+2*Ty$;EG!tz?4NLZNjB+dutDCzZ=>JP{sY&53AO@9TQBAfBX%wo(%#NU@$FO=u{)x;U8&mpwLlV2AAeq}?NGN^2WVCtc_2Bw<&3qctFM=t_43i3<)Uu;}7o8+CpH4`m8QT*V4T9%jJd!6<Oue~h^ledR$9_lFvf68Ec6^nRbmd=ABfUp1#v^7N=sRAFsYotxyh?`NONI6##}8Cf0SQ<5e=y&%;zsVa|XuX3C9Xp6=0pH43E-#h)QqBJ|PTY_RSNNy*2azNXcaZF~k%YH16%J~Ggm{Iq$OBtmw-TeWZ>2+DhP&SMJEjjGE+PCToLid0}p<4c&#!f3i?}&f@!;}*o83@0A_`tVYeQC>|)cG_<KsX>8p^v263G=6Aft=-qyI^{Wjqjmf6EF$RRy`=0PVE5Zczo2<>OqhP2YGh`#_*?JK)E3=7SNvyG*!9^HK<|Y%p5kMOA}Qmqg>q@gZ_|xs@^;?ubp{|GtLFEwA%rU44QqFgo?UtzEHkUT%_yINnA~d8UG!dE^}D|B^c43gS?>)+fw2NA+kQ_Ws$fVp!CN*2bY)dqc1>RsJzUU9Ddr0@FpFm_VGdje_?3@c-={v7~#+hpw?UYk;_#Li%q-FV5(`Da5hP=CQ5O(!qpdXolmut!tcmUWE>=MfQl<GjRj(^L@=~0(}GQQwzqK;P9-Z=5@zG9Es~5MBCgNJ_uAkdkIdj<P@A*7_##sV%?H^E1?|A%GpNf}r$-;n?S8~PJ-CQIjs@L)0WXlH5Vd+Mxx0Rf&hOM&iSb+jTmRpXp;zo*a<JDacSO=~5bY0ol}nlFR|^^2pl?!7@2#2c#G3yR^j&NG@a`!uySV&Llcb9|ssCeyitXPhJeB%5Orh@*^He|664j6-^0#1E8q`#a!rsoHi*Zp6`!XlZ1f4IabEfM~-%AEaCa^39x?T^dm^Fc_(|%w;x^8-Uhqm`q#gL>8Cs=aUFB?Z3aDcLuG<K(>7Nxkz!KUNF^a7GZaa#iuyUR!c?)sm?Jj|ZVISY>*mNXW?Ug~8kbQNBp9ifciQ(HpaPz36PbWCOsMc5RDy!6<!;IePBBw>XZC1P7KgIFy96ZJ?b^lnD<(oMXLOuLjW$`L$)2cz@3Uhj9%KNNMtNOUTdre4w7cpT(7sckb_D>?I#p>F7Gw}t_P(;AVq<Lsz6`juThl#q=<WJrJE;&roTn|X9Lk83vULeQ6|hJ6MQkOTQ?rH(B8EaC7LrR26JoU4wWMh=9PeEuF(UfE%3J=aylHUMQSc%5#kr4S}J$IZy%_s|KEwzRClxCXqzO}4r~xf+_$|NfpCeMSoGJwWAsM-#{~{g0}+i}XQ}Xb`mQTTb2+z)}l^<Z7GpBi!?-!9m6sWRvD3mfDCH(+|tCs$cDT0PRtPoySGUwe!X%1uHTQw&W!Z&x8x?4ARr;kS6#E7?MO?(NT-Pi7>gwixL6=7%;nrFlKu(#R&|k6F`x>XDu%IFSz_EX35|i!yWn=FgBdm!jwAybqbO#dS77*GYERb05cxHpCmt9^hPH0$5lCpe4WZM>g-QdXW4@?1<{Zat^Aik`l1#npgPi29Gx7+a=^IL0^(33y7Jisi_)gd98KU>ZiwTf1z^g}>SGekqP(|PE*oO2cL+#9IWQN!0)`f61~QCM&){5(?akAXJUd;k_97a_@>Y)HpzgZ;>47Yz>pnP0@Ai2T2s={Hfsp>zm?%f4#U^Wv#k1tgR&=7O_5RamG6Eqc{QEpxKHL}P5?k_Kx6`Cp-Y~W>3#i7sQlhM=@QDl(BT#%JJ4!nFeFRwyn6SPRvgAf6D5;IJ5o0N*iT!ir95LM^mP9jSs0aSc@GXudmtoYG#Ymw5VewjL5y#;TAaNaNCh~Lf3?@d#(1<t@YMxP0WB-_XyrnDm1YT9>KFN_k?$8466Lx~nb}mnEY=aO?L*!lOhK&lLWk4Sb^mKhj_yZb(d}^aMs(YJ8L>mR_t*>~Wnski8sm=06{5(8!a}=Yj*;XXkq9sK5jjHTZQ7t7ifZvsfz`Q>1!f_T#AfNj&>~`I>O=a&kivrek2y{RrqJ;EAA(7E!eit~Yy2so}aj;ekAigo9R1&VDkJbP5l9U*+sUb0MP~TIHOF|m4|5iuBLsPdGRb0giSmi3m*X`G(+3<1u(NKT8NroUe28Rlw51t-ShY~|ck-==D%Um%!BiPdMQ{m9*q?#VuGBMJ6)e&N(n$VdZx{vp6qykd)*m~gA@GMC`ymCur$S3pYdXm{9&Shq(TWHmlF$rfErARN4mI6@M7k%a`KRd3?6R4>iuG7TrvvAStQL?%;8)uCPc2#$h-LHO^kuPervT=isBfH*VXbA)^Lo>sBh3Q*#*&v{nbZP}KM3UH~`M$i0^0jJQwVg3RAwnonF$ey<8YSZs7Dw$aT?U?2YmaY&&d4rJ6xl|(*9iO<wzH&x$^{F+N7<L<c~r%R4MZ!*lG+p=3XUFXlB?(QHXE)g87g_|jQ+c|&xWf)?CYUb8l(;w(92kuz%jb7frtoYuQ0YtK}}lVbQtW&IhYfV#HoQQ{MBmx-yX_aQ%a942%PblXrOKESSuL3;xF=Yv2xkdalNyg3bvvHojKZr_(mKt<K;)VHlp40>U8dMN_|<Ds9c(?UoWhEx=qf@W+`kn-3!gc=*6jfk~SuV`cAXi`-YK*Iq<`QwY!eM%~?TBsObii#)qofFWqx2Og8G3r;?;Yi#<9cUyp@@=5z^gP~<Z8?N<u1=q0KC_ckE)q=o|KUb!mW(5#Q_8DJCRGx=>9prJYFGK(pG61$x;RSx6X8E<_3q=NNc{1C{CJ?~pcc4lymm^fkJICopB-?e1YX64W^1ux;V65CN=2<M%6N#4n8J8>RDXCm^8`k+R*dJisTLjkgrPLeFfFIwk%x7X4uwBE>bhCVw`L6kosB6vfq$mDA6P5V|ax=LX=Loil1tSsEb;pG$iaJ9=#5EEOoSOQ_{mx!NJ%go1^z|$S5Iu~16^lj%xMnkM&_gI>z^o$sCuk$t{jyY0Rh5clog<0Iu-X@r&@%nT-E2gQqe%|^~asqySh|Bo$3E55)X<_G}%p7$LU122EQl__PS^+@8>bK<1k>@!$x=&EG$%~J6H;8k>&eUh$9DXpA^Tcb3Ywx|b(84DA?Gf$w#r;x|y*w$#pjT1y>!6k-A&KiA%F&8fEp=^GP1>F*oLu4L9M4LDZ0s26#v?s6Px;b`rvRow1GaQ_tW(C72;VqTbmgfEz`ClGOv${7YkYxW4sH>6gp%OVV(u1}6|mS$a2^ac!yEprT5Welvc&<b=@b+MdfJh09>u)dHbJT;3!*27Ldzl@9%1M(A1kt^-F0!~affR(@z>>NHa&NQA<=oChx+@1c;bW6WF~yeE|Y13=jqpgO6a67Y*^YsI|}f79=gJS7Av;~n>7vth&n&x+zoeeQ5k-kU4VXvf#5@;WCo$s#fxt;4o4CqW0yhAjNnWr$A?Ff#%neLBf(VHrUl@gQ4$oJ1weHu2JbDm(;PM7GdseC>_b*oBvbMjc4GFLP&}lx;eMD#p)C@bYDj@XF1JHI`(-Px^z^>|=aaoO9kuV!lLlGSaYtO)x)N*X=Q}`|18S|Zl*xh6fDUuTM5H_UqAFTB$2U<)xd!@LqiTd)y0fFg6*bMAJASG3@@mNFQO8y@#EDL!N9tf&2VX^ji6opntTNVjqVMO>X8=hA&!AU>aHi&k;1D4+`#^>~n#Rl&j^R^$)lGxL!6iFM)p(G1CQ99h1+8*IGv|-#5uf?vUmudlZ|$tWvcfo1Oy(=@3!sVzT&idi#j4i8kd+Ji0nVjeJ+Z{iiqkqV$KxT|XqB8rL!1RquCDsA@0HrCk8Q8$XXJzB6HTYOc6h+#5m9pE5$^g=9iCkWCTIvrG>lX~<qzG-Wz6(u2c(_+Rd#^pvyYx<rD&LbI3Uzevc(^6BOd0=qu<{NS0seB)7$tZ%l^8Ite`d5{GnT6sL;8<L@-zQ*Ki1vQwZkFB@3_FS*FmRKJ*e?%-;QTgOWGsY)&}cM)lUw1X+nGt5U{%`mB4041Ii7w-8Bji*W7}Ife0MILHo5lmnry$GO4Q@=s=_SrG>~ES^fJr{XoE9H@s8vDvz|B17A*DfYvAM=`kpDKZW4q6BhP|2VStbIZm?ZDyqz4KSK^pNJwXXi|9&a0##_R60)1yf?BbrO6Bk7B$S%aOB27V%}GH(<<Z*<53+D_`N{g;=zjd`OI44c#)(RfuAh);S;-$=dNk{llCvn6Bq#3+0#`!W1DZ1-<YEl=KZE~_lXkeX^k0MlJNLnP==FXD6HW)_&UxTbcHQ^GDZ{B!Xg@_ZQkN(H)Lqt9yG4+lcM1mgPqhq2rS?YREbWc{h9B;1Do%+=-tCn-p2WEc%=F5{6AS4A#51;RqM`*#B)6<Z2k-D28t4ir<Nq_$Jr)g-?<*O)2_F0lM~REJ{HJoGJSmI!eNG;Ggpphtm2=7nrlEhB$^E~Ov>CU0cg((RPgUPw+5KLq#Yx`JeHKMIKpGZv?bqvqTGl2;Q?)<pZ->N6Nj6u48)x{LpS^!LXJh|@+Y913GKgVcEt(;jzxdjg$Gr+Sbm@Lek?<h#BvTO^>c#^vCmU;og=|Scg{X_;C0OGa|Ail1cPmz6m`4<TN2n#k2k5>FpI(o4Sndp(W;+{4t?{b!)ib#X;s6VZajiJ7Eat6=`1K7Cy2;nOPXkCKdFVbdn6|rps^#hk$ov_%AcD;rv=t}Vv>qM@4HHLveGUM+6N7O1xUukXiW4ma78C_b@yN8{n~FUO~7kD%p59eed~1wmr}}2lOn1$<hXI(G^nM8oIOYq6Dat&-N%i-?iMoeM@pWAkho^tD-L$LN&R+qZ>3PnOj(R_xV*<X*O&z`zD}R-o&KFQVg#WyEJN*FHf<Dpxq`uJ^OwdoywXfL3)4vnIi_{mf*pg~+*y)51fT}zk|%pz)kiTl_{S<81t>|df~*A@LOA({qR?rmMVMk2<O7toqL*^`-<RQzAs|hKg(Wyi=cr8^_g};j7hteC3>;ob@ACcG<yPRML!G39TcF$o+HokEdD=9`CP2Os40HfOlw(j2GYYgZNh~UH?q$7+L=)zR@ZmJ>Zi&JG%yQs;5FfUWFg7BU-wPLYv}z+^%~-gbGJObT1%Ez%fb-=9R{~^&uQ%VegPxe9l?lh1trR?L!$E<Fnh{<mP^5lL>cH4btf;Le+RRcefa&j=b7FOBUfzP^d#W-?k<!K2gj8X_l|lY%ajgzatt}$O2qMiVjj5&;^d?^A!_~yx&`TVCSj2?OTLoUxE*j-(qVE~dB^kQU<T^Y{BhNugq!;uR1s;n+=Tp9DAxJdaeQqZah9ox$(I+d^e3i;7L}w5ZxZ2k1g@<tX5_<~Ppow5S>wu~;`q6nD5H=wBVB}pNZ4SHnDPNhFs;lfqT~Ujoe(NzMEsQva(9==nYhYEKIvBY^soi^)umqauFh;oGD-zAnhvJ+Mul7lyYaH$=DOcS!bxZz|i;mX(QYAY_2*D@;MNkF?lV?JtF46xX^*w~>;H{<fMI9u%5NZ?y478RA6p;2I_r<`CMAljhQs>29z9JQYjm#}Omciu>jKE>{+eF|f{}K79BskqQX#c6k&^CgN4Cy=wWmFuqwnFNs8G5guk;Ss5oa&S8ivaRGl3%QO1FL8SpH%7wRnik?QW+!4S^*;iL<H5mZEe%VJGtbyh+QyDZ3Oyoc}Gj2*sOEF>+tAn0j~k&QkWw7dLHS#p6R?#yf^Cq>+f#A|Ihb*-`Dgs^C;xUX39kLzt5Aej3kj#$|O?dX1A=lNPySjb?{!A!U1RmP6S{CrEX&EuO5mR;sxvlL!^K$A|honcsAOj90ClNxI_&mY}gs5f(`ld33+`!Ee^)XFb|NxV01dr(=$hMG?``6o0SJRFZp4gbSp>8Pi+~q(LYV~LQQHT(T+qp5`TXmW@39t9F9r^1ToY1r5Jg%Rw|s@>y<+XDJ;)RM2$+mne(`+=cebi+e?b)f6B&FX8=6zbk1+xdd2iNkMrjH%Q-;7zU02!b8b2Ob6P?vE3pUeE=!ijnCt51ZlZz?!<=I5-`$J7>s-bJNPO1#zV$q>zg|K3(1VOAL5&UYOi8gWKXdN+y*u-t8Iy0SCYMr{yi<}WU&!C&)uhdRLd1ZNow3Gdj4`*vctb$YAp<iZ<91*UBiogFp>8F1sWX`m$$yu%lbMsErtPir7-nSrNErL=jr#KEs`d5J6xn*pV0_3wqus6{ue9U;TlH4UXJF1l5k6!c;O<2;4v`eg5B$+>JiKl9HWBw$;bN=Y<~sIR5pimkMRJNb*&#KZmaT;860^k3lJ;ey6)48t9!Z}hSunNer<40x>Rf0mkH%g>2e*lf63~V03_xLGn?RnF&U)OB-)=>3*wP9$M_DbDW#!paW{+soOD~5<U$iSP-%fAdtmf%1<7>YKiv?CFkU$C)CqzOH04d;Oqse%Hq+lUZKyIl#c88?e>8qo%_OO_birz+{=;LH=wI7Q?4IMsUVF=7IxcAf5%YDar&wckC+GgSk|MyYoE0MQE&Ju+(b4YE$oX)G(w*6*_T9qtWpQ-bys38aWiH;fh#1CuX@6CV)jfp{U{dz5|Bw{iYB-nxBUpc3{)v}p<kq)li^hnlf$nYK<Gl5}~gN!-Xw{k6R<bvcw$jq}W^A4kJ&Xq$w-})Ji0o_{t^jVwFw47E=V?USxqxe2%g6f*<cdjw#T7S3k%XgWx&PFcWzw_P7VLNh>J<d~-K1*g7v;2D1R?mVkVg?5_7*VxN0lV2#lHQP43eNi8ow9Ult~rR0Ruv4bV0)&p)J|zDZ6(VtXq$;37P6~%rTOiy5EVEPPCcNJ->>FY-)ZaG{*zEp2FO+A-qpU`=wtTq&DmwA!;!dtwjQtF-@DZ@v_4LGNS>jDOdbv~g@<Ge5XoE@YnGf)6zX6h7j+!7w@5sJAP9nBskBQRG+&OAc&T8W@FRgdG@c<Ksc{UTg}E5)eqscrqd5NId?KTVpDN2;NAWz7P^OcV@+)WONd=xb9&&mvbfljiG#?*?AYr6sumCdpMDk`KC@>x*I=tu2CjzCA9+m?SHRPS1XLOgO<=jrs(-q1A$1wb)3lj8{6hSQqMHC2rkV-kd`va2T-dIZ{0TWfJx@{53BV)ioGWp=|zC+u&<0HfoC`>Ut<@Z3fLY=lkS@KyRD%c?gHlkEJb1B!bI;-B5k#*T9?W<km4d#2Z8Z%}l$34YNh#xZ5R&{9HsNvh8aqM3>PKe^Hrz{o<)k5MjzCUZ0-zB#CF|}9EmDbp<^Jea<2s7>N@_)RC?VRORJG=Um!}#NRTwK4)-AD0<DT)D6Tj}ae`}Z^ED}Ilw6K^9&enon%_D<SOZSCf3{kpM7?`E^9)n3mwp_reYNz&QOU9Gt>uns-|!DTl)mn0Q$KA!kBn#{&~Og~}xap_k(ZLQtZ_vOnc{c3IHr}q}pbJ{C5=PWg?mvhs%y4tdCac$J4tBa*c`CY|OdAqq&s7D5qF{b+adi3q|IxmWYL_3?U93~Fe(XgNQ&hIX0`N@f!m#53DE4s^QGQJ+?p1ok+!>hWwhqDE&S7R~Oes!s>_6mI|<0P3RF11Y}HQ2{RcUR%z7^`)M=`#NsZ(~2I{?D-J4nbjn$cBZJ_=${bHd<?$tzwfwfvM!{HE#{I^v+xNYg(*WfOgyHf~9f?R=E#zk9(GBpb!V7Vj^%y9up?ns$|5l%P9Ol+b+qECN)gT{X!&i)l2l!E@68#@>1O<_|t-3!M-hi;x`guIOOpr2<Kg$mdzq*o^_8PQOJ3W@g`-SZ(-rmV&TB@wA%ukMYH^O5`=@kOAfihLcQrLw2$cbZjPfoi%$cE8ybl3vJ{oO@7WIyB!NBSZBuEdxxOxNF*uL}3iC^0zsk2<s{`(iipDCE&ymJ+9Oufl?6%d&Vd=Qc#DohmbUd20j=MVk-&$)1^VM1Yw_4}hW!apcw$nqaKlZqr>O5NJK<MB1U~Rje9bw<u()_R$`#X`8Vm~rw*riFXn8=a1x2RRz(^yPuF_ABD<wTaupYPxnQ=Ik@ea^09mpb4`1C8Veqte8oS$?a&FQyOe*w`OUgDZ`5uEoZAINNffMS66UuW*I5;9EgqaK}Ba;A%B#?VWOEIr+(A!;YlySr0oJN5e=|*l|Dka~+O#kVSHzNZTy21lyu^5i$6BXpPOhre;85*6#9``2*AG+MC$vbFg?0?zK^ZjYg7G0v_zUa>PPD!Ow@2BJ`oqt)T^`r{;U}b=tj1bkVU?h1L-T8A&RYnjUgCog>oTqgSQ^V?A2C`E~Wv)~^$H*wR@!|C>_5vT)>s$<c@hAa-bBjxrcbNK@*mEiL5g;f$bd#$gdl%#(H!L8oqNxAVQTY$`r9(w-%XcfMQWwOherdRDmnxQhAFzA-;8PLH-3#i_z0zei_90B8syK@Z!pS)&!ECRV92!-Nfx;DAOZIv2qYC~&X=1eggODyR^E2{9v>kxdMM87W%@0xLR|PKU+hxB_@~)DGve!nhXRtlG$-)TL(89OWf0?~%<31VHfoy+MHy!MZ$i-5?|>HX2W{8QCvV6}iDXrQD#@i;<HW$xs{xPAA8{g-f#%wb?Jgt$9Ei6bOtQU}EnVD~|uqM`7aU*-bISpRuK$_Y`YutJT_RS82xhDJcBFj<NRt?qv*jvIZajG;=E)XCKTqg{oSeq{;m1jQ-7MJT~6pkCc&o>ybGKx0Ng_IBaFD8tNlig?cXOV=rxavE`7Q=J#sLkwO_+q)<pgL=xyEPT#4^aU3&?@^ZX6tG)7+U72(1ml=nr&SZ4vW;&<LCrOqf3*98dJS5*IPHA>7rOy29&kmVi7@7#_pgJ84yHx~*LX(7rLXD(O`1yF!KJtFOR8D14r?mtMrI|P(iqt~M8@tJL*h6nV)7|bPd;a>Gn#mfC2K8;cp*!W8?^3dlh%Yx{e1mS3-X<j<F2z)8jz}0VXwWcLrPAtbQg)<QE^MG`T<x%0+TPpcsuRpkPB<HYIRg483d67>xfCv8h=BzsA34GOA-O07nPRb8Eq|8Gvdmwef=N)gQzz0Z%Tm0~T^ikAn(DPZl~HaKI}`!ZNYdyt>9E5E9XC)K5ljGMdb0fjv@x-xnw~lx^`&H=3&kmACJ@ASYH!fV$I;{QaRfndqXa`i*>jFERr*|#+~naldCCsK4T91mdM0ia$m?`+56T^dRjee(J>nXr*?!#~&P38_**;IrLh@{X8~(N9+xYx@WhIV^Gh%^A;a!<*l;q20b73jm;T+k}PC!tN6HL(Hg&IG65QB#xj?e%J3<?$r2_)`Us}o8st7m(hj-!)sAGJ}gQhCZp9iQnUx1Tm>zfh$@>_gfnB_<^@G(EM1qqbCazEH(Eoj|5-5*^zkCe9r3I^r^`t?-1&#GyB9%TBSt<~1>l?vE#ha@pyaoDi2NKS9|juAxHv#8Dwn05n5cz-yyy4$5baq-5ENG{bN-DRB{dd3&!sJGIxNn*@_ZKmq2of;&S~%!fL6$Ikd-kKVa2p*HeJDJ_~<!6`p^YD|5;!bNQ~TJo-7I`?MtLG2!4VfO-+eXV`@bdEyX_}klQNn3}Jnu+How1zsHW8z}7qK2iox!CT;c~iQu{M_oST1eY4?E<f?1>8(@-CKOoQybH%O;Sr&x4gHz{p>0pM@j+9XSB%9TBJ8q7w@UnIyeoJElhNt?32%G1a;)grR-9+oLe5I?;eKYoB(xHBo!%d_FGM<5V%{fE!HbVz(A<8Uajx#uI)^$<?d`%kH=PH-u~ZvNgdAi-Fmmf+(z1PEkV+_la{<9Ni}pn#&_y}j=uIR=2ExBNvWjcsf(1Uts+N`6VBy0d6Ro@cKg_C3f(6!jj=iBl<iqAS39?yx%fFAW7Bs-&TG#317mPVv(_6WJO5AY^3IlD+HoCzN(0C!210sTTziMyR{FL&O;PD%97+hK=$UWI6~jfIe}`-JEZ~N*8vOAtm$Rk@lfuP{>`)A_ATb~_5jeq#nMdt%z5jK*l^Z$P>t~AhKmub#IlkFGmL*Bwsh2Aj^YCzsvvma1Y)0yQ&)9PEy`?H(6xnDp0w=JINCrg$dDbrH>?5B$%Z+5uFE9PK-skVmjBD2QP8-`~`lf1Eq)NoW11W@LB_W-S3b81Q#bW(^%wl!*Z?+#&=C(TM**97t>ARkw$%UPmx;Ism38jT$MgC*7=akwKzBUx17|$!^9PF(^Vbt>tx-*6dC=$lpMVGdB=GU=o?(Nd_d=OTc4xLiTIhyvN<0iQb4+{0&JMxfJywur_BX~ok5Zm$MY?R1xfDVp}i2xm!5>!Vvz?=hQmjN_!flNzmut1|uN0u_qi`glCqL;KzbKM+wjE$(&Kp#x4o=B8+bVU0_#^q>+j9I3G4p=4_K6s%ramYMI=BVv*X?Qjuwfzabg^T3?NK&ZHIfEv8_WmYTnJ(!H!BV{HMoDh;>|?H&d%IpKceztA^+ruSlTwd%_ob&)(Ke=Ru4@PVzetl3lxDGW+h&RL^@ZJ_x4KWwRWe(&m@93Cxo?!*)2Vau+{?zSY||dCeB5wwW25yV!wcI%A<DCCda#Rbkw`TfseYQB)_ZZDS9954+}<crvS}7=#MPDOhT@Rbef;+Lxi-ZXNioMRu~?!RN)xHm@ziwfFNL(?lsr?NGOr-j2L;sGq~;?VrH_H2wl_9Q7S(8az;SO-YvkaE#1TDGGJpkuU{(U?p1s8?a*-N_xe2EhGhr{%^EeO)mNr15hz)+A+MtJ2qE7_%Hf>w*qJ}C03t~tS2;kPhL`L}0z?{Yi8R)|~iT0~RV~0{{#^^x`rIb|T=%{fcV~UC^bctN95v=1?+5j&laF;;R2-2|w1h;DXreny(jZtKhB2RgEGAI<%GfWh}PDdn~Bb^H-+8gwg$bF80Kq^8cR7sSnS6__5djw%N^F%OLL}r;RV=+2&yq}c_6GkABSeG?(B+h7CS@4RpL6G~aY5j@o&ka`YW?rK;C3IvBGm$r2{#1HIM_rre3j1_+Sp|o^#iC#Ti{l}XNaBQ(BR>^aD3qCa!d%w6?sJGlnyW-q;j$a#1LL_#R3rfMx&~0XeQ!cABr3A~K=p}Ut=R+^91!&`%3s|5J;JI5mf0gBm<$3U*W<sVm=Ee{YDY8nT8~W5JVs;dT@?tta%ceu7$xLj!wfErkb-utE|QbdSqhkV7b&MD^w1);?e1m7u>x7-Yn_gEzf07DK(r7fin8>jMoB$x%B06XVkkl6_*FPkiy?Q%rfc4|?F2_Zbdl#)p@y+S&tBQh3Q;PkZ4{JOXXoe5Y_Xh{(lCqVmX(!bl^6G`pE%dS4JRk;qUq|kt1nX`lE?k8+gBf@T)UQ<(_ELz7rR(qkT^2Q_nT)7u>s~Ai_;3O_cOWT;Ofj^Sdc`v!2_ACG*`~$zXZwPLHf-W1$I>`oyp#LkY|j_+#~L=f<2-~q?TKmXx&z(jb+NUvnI_+jRP5ZHW2H2tJ_B=UzvP|TWZ@|nPp%7Lz8v=s2fk_ZN(a8<}8PXJ)P@n^w#LF(}{$vL&FFRwc&K1P~NFuxo<O(%x{OQt)6cd0t(%xmYh6H;rLD*$P{)rvYV)cH~KA`0U&??lRy9%8W2cC@{mj-lJ(&SG($_#N6^Eh040)%XpX`#(jcP@0s}KJ0x-Y;08B6ZgR~M7$?cz#6D^4*P29{vls?nR1k|zR2oVhVc0coZA!s*|UgiTt^BpHoSwd)$biOJ(1RxpaojX}W_rZ&ss@VIDlE_0P?b$vhi8f^!_mRWCx<^ThZ87JV$%G_nlnc*%QPF3VmK<gC-q776#h>`{PD+i>G_I{$O_Ec(bUTi{I7m2b0nH*4T9J;!`B}Rs7pBM+lHP%C(#T&xi@JDE>LH$8(pK&w`ckmc(}Hf!QmUas@{w`shhfG*EQ|-}i68KMEd<nV@qYq*AXfrz(8_AmI-!PTT^fjIKx`VJz=)@&p7P&NT5;`2ieSi!ldKCRTkOdDO@X7IHd@rgOh@4s7tK~MmaJtsGVPEU=SXhZ0S>2${?g=z6XBK9@8J6ZBO+b^cRD#kF{D+=A^T3uI;MS`1juVQn%x=x*Tn&&HM4%)xGm%-!eyqBXBgl=3a~9<Udcnd0V9&U1}sLT70N;Pn#yGjq0sP8Uh)t^yVfB1-tv`=w=OLE;GnTpaqD<XBsGi;TIgD`iYk4l5!KP+nyy|-bUzBR>>@?z`JtAfgow1Phe$#J<oILBhChxJez1?_-8%CqejP3P5%J2`E_VY#!J=g&zV!dK|0p0Fqs3%Pe^ZcDWe@lvHyjL_O~Gtd9mi$`y6W(Q6FKAtU<^RiXU15}_+(aq^S+y04P?=YSwu`!1?MejwE3z%v|9ko^GNU%Tmi*=<F9DB(D=yJQu9kh?U2h5oRdss16`e|#k8_VjZ=!ALh-(aX8!!33<pL+k7FKr(j<bkBEb~!eiLYgrZBwh=P8qSuJK^E*yq~I@*%g7rTYU*4wucq<GExCTnJ%ukPH9pxrPe14$jzqqd0YVI2C=iHkzo%;M=xN8v4)-U(B#fLgW18m14t*^q@0{TcZ}t1I*JlDKf$qUiA3H@{02E@=eER20y#<7j;OlKW^<2gx9^IybQO3zeXJ%w_$kDp8nStoyl+JNZY?3>uKS*KOmw5PND?l-v`VVAT;s)Jr2fO#I}VH-?K;Q*PexYo~xFE72b%@PAvL9zHRxbyg1e1SLu_m7anpj29r=a++5Q47&{E*Wek|$wC)j{r-w57$s5<i8hLB38s1>E{}=j^7L)uR%@cNjR1<HJYD)Bv-KCR)+6)x<;bn|lUgmH1A1<W0>mB^m;I$zBrlF!5OduBjJGiGWT_dKu*fsXIvz#eA{|gj>+M(WU;(iXM@&=trqtgfxZ@lh3lGRT~>d}g229{2OakE7lQ3sBM4n&uOK#K7<M@EGWc4ZrBuCoC)7s_3iUzjD)VrEVm3>6%yn$b|U*;*(*^>!S76<fq%$}ExkmBxx_<pq2Pz^<Sp%Pof+WV1}vUx744{=ZRZ<H7iv{)Os_gj3F1t?kX`MMY>35=Ur{T!td(frX<mB|djDlpz<ZuMBytM$3?c33Z{SJ!WCwoFTWmcYD|kO+Ywl6Ud4T^YprY!>?cB%jD;iD%xx-^A*TcVzW~99octRm967C%wh*gYhM09Hy(6xvZaM`ceXyAC&y7Fx>3deuaK<9sIIr)n0(^%P!<-}#DnVX=q6gR1Ty=hEN^_^kl(c*XScN#p;>xNOF?tK4~kxDr$j>r@Ch5Mq7WGiN+9Rjak>9d`iG4=LWA}_%=cg9M}xz;4$khH++YRue59{Ud4vWvui?(B3Yzyo<uuAwS5kNN!}RGv$%yE*Lg!U4Vo`Iulo7%01?mK{I%ujbSJeMP6Vz+6vCU+r5nZuFLbnn|9uPH~-Dh|@BFbo_mE1IJ$YN_Ms##oQ8awr&R`Qv{M&6tjOHxfZn=OQaU*`!QlVDxB<{sS_S^1;Vw@dSRf=V{bYl5WLhzgbq&Y?BZjkjiqmZs^%NX>8!-prU1<*R6Sy_guc7W@EAxV^yRejQbsnIEVMhVOcQwqF_MD;>@&73?0gl3rLiYM;8qs>Dssi+YP3uX}Fyb7;S?(ZjNEmF0WxbP?CuL|#aYTU}#}tB`I4LN=sb3iJm9Any$W`7=>Rl0`aNu0jX&I-j!n2f)qTcJJVLg{9$Ti*398IGgfmBxRc_TJru;2bTe8OrLo)$0%Ha7$MAJODOuu*LKtN3({{mW5)|i1575ZT}1VAx4)jv1D}(N+Y{bb=31PiVH#Y5?=}f}t`YO%y$1r0p_$T;k+V3kk;&WQ>t_!LhOFkZtBDhLn=B05*qO~Vtuqxp%Gf4)XNcz{<A47G3+_e@>>B7G#%et78PjZaACL5KwZ_ohW#t?FoSegf!(O?1<bG4pjK*4$W!s52Q9MXXIk6gGcm-_@`gQSu8bhV|M?)zF5Y9t^zs{TAQ>hrc;Jx>g*gN`b9k=zLlF<0VlfYs5+Xjovtt%A<RW|qL<pQlh?b^1GBCKs}{&Ltp%N~H(e{VRjCYs=yDnI}SuZ{l7?XNx`;+_6=K}2UH4_9O{cbY8WGPw@92WopyDO52NfJwJ}>j38V|CJD7D(1{*!{j^v*4^cnMjM8m;JZN#^}d%14=tr9Vr}I<Y|_Q%7Xwbh{#?+gQ7VSmFXVj+Z@m5v{PcPGH2GHkd+rjL&aJl#Nbmy9;U>U~vOwU47lrvZW(gR~Fr5JM?7{do9k7ln@`%5Q(o&#*W#W$T2)l3h<P0q#zY!=zgT(__oIIe>Y6SM@#j&@A%t+1iHf08GJdKPi%h38yp;jy3eOyVuevBz;h<zxho%1QFc`3nIcC&6A$s<eDKt^H5ozzhtKOb%X<63~wf2tfXpXE;FjS?aC8`FNVR_btHIDnx$Ux>k0?$TQ%9t<@zFnX%Y#~dD&i;om!)9~v5R5SvZ<`)DP6KE4^F~R$cQRQ?z5p*A7*_<CWtyHzneFSG=OY|_4vHJ&;U^PC;eJOH(9}6t^2jYwNi2PM&0=Z}p6uLSXemowq0l!Ihs@c)9bmfbw?2lULBT8?|Tnu9uQP1fyMF@i_1R{^{op@jL09mg}6vuI7#ClSC*Q*6(4%ifzN10lGJW81%1nWp%?o>fhAY0ih*5MtN)i#EhAs1li+WQ@pMQp%~^*HHyryr)|Ejg%KRXp|#jWMkUHiofTTtOZc&>tPe1NahTuK5ZS3$H^u7q`*xL8|xDwXIfvT06mV(<n%dD!^S!m<4%66RJTr|JwXNvueJM&g5xbuYj-P`c|406BuG-yuZ_B2LGvP?4eR~$%7z+7`9b0=0&(B@-Hwf9?1A7k5J5s@B4P2>8EH6PCsW8<Mgr}u5++MJt8iVX9AIik8T65^X|TEv26Twf-rPKQP2O#;>B>PMb9&#|DEp&mFN4h%x`u$rO0j}&G7*3wBqC!r3vub>-!~#olm#N)^lxZvR|s``jlHb(c?kY6cHhDCY)m!`jv(tf7SoQed)?!u7}ww-yx*8fEjh|sUfiUX^r;mvs#w*K+5sST>6tzXJ9njPG=8x{^&DV)1fNy1dWn)T{9`6VU;O02Z<-#VPHc*JB)Gc5TL0l#t`v216a-M4?F}87B<bOi`F+YE4T4IiwDbz+kbloW0`spNy)61UDc5{P&rmtR1Fe~Kdvf2-NvBRX94J@0q8*xG|d+(TB~sSEM-$TNlxgp_e~h=1#7u_`$+F6!)Y}+i9^WXdKuHyKDfWQwM5Caw2(^$Z=An=U|ms!GO-XHj_(>`sjK4ez-G2DdGtpVa-r`=hh0U6f|XyUzTD>|!~5{}tAd{yJ%FOxR?*N)laVCf+We)S1Du#eVt7h<$c{qWG~9?@bU1deoehu~VtiJm9N5Rfd<B8i$Da+r17z)UyICxS3(yvEC+YZX&$0LqtXuRB3>-=Kb}!r8CO!-`U5V#5YBoR&Wzrb|6?Z^Z=LU{ZT6wah!H(}4(I}SQFla9cy+n5HCqXnx?btB^&kG{92WqAR0-6lA3rYm+VdV;POa+pkB<j|~#Nyb^Se#w$23&;<pcQRlh}DrY>TxzY0B7!^dwWaAZQVO>?wsV}5gy>^Et<2BF-vkkltx2c^Kg#oHm_4`=0Hiuf<XTdH%u8he6fKa@RIztU%30SmGlt{Q<{r<KuLhj-E}a++4hi1GFj$26+#|D4UF&)sUvvt@19;lI&A}vfBdYj@F@+$;rA~-fgy4$35f=gN1tQU7J!)N_JOm4Nen(e3B(@y?*T}0MGggH;^EO^wfJ%;7siO1OBbCt1t8zgNpqWR_aivvjjC2hf@P|o+EXXRs}eE%G46Ogt-vQwOM9QJrP$9T&SJ15<Y`e^j6qx7dQ9pLaCo}7<9M~h=(m*G+uJi8X;Bxsj^;;EW18Mj5F>skD&6va2PqtK-`mPq=s~zex|Qbs{zra=Y+GB`iLx@^8SpnZ%sM7Sa0(hr%b-mF8+*c|xJs*aSAM~{`Gfa@nZ5Je^xjvV|JU@(j=bG*)L$k#tXf9UEhCxp;L4l`Xy}HYaHBWZZOd6gi;@D}f_L;;0pjeX=hjOdz*-1hBwDXG%nni%h|Zvx*C%{RTB3!w>yKVy$t9ho;K}iWyuS$NoD0pXBpe@gNS#B6zXC(zQvJP3?WVjJ>kPHcG7sHZ0%9?EI>EU+>mGJf3aM+PE^x(NP3=!@ujFr*AIu}24jnkUjCBy5TepXyUeICdL1!`(+%J~RixwN~JzamPJ84u*DBwN0kOHu|e5}Mp<uZA9qeM^E*s~$B<Eb|Y6;C>1iE~JP8?0k?`H`;fz~%gW*Ep#Ux#_+3LW@+7+J^RU5_LPwg8)`Fty0rZcs<Z!UG=vBx{#66fU@faqjsg;R{U+^*4v?za76?pw<$NHX>~4Dno@~m+3ii6b_=Lr!C}*A3*}&IXyG?KGyxCm?4GB<u}Wt5Cx6F|MD9olI&*sS&Bi=y2AXNb7@m8@6f@XIb8>R(E@lf&EQe_27#5lUM}arGW&6S|<I{#y%|69u3}LqC$?tJav@=6yR~_<=I?Ew(+|MUap(m(($Auj#3PUXXTtNc55;?$Bm$bYv5JXCgD+iiEaWz&V9h>>!tzbATq-9Gln>4sok1b?{-sE4w55rt!ur-<ClEh7#I{Qw`(_O<s2vv6R7=(j8PPDY71TawqmKL?({K4ePx{zh|2RUmQle%48!P%XO2Rr(O^LIU<c4X<>YoWCKf9)OB<yzaH`om13slMP+BL1+8V}j1Mq$`D;6oxrwjVv^NkNuIp%fh;8k*X6}0d2GcD*&=#>8>1ebpcw`k_icg<Q)|Nh%73oYayRofdnWOWSFW#=(+u*+BI@BQG8Sag}l*(oc1ILdemx|fw`{=fnYM#dQ(q=l?rz}xi{FCyas_lQj*;Tfv|g_y`eDdgDS_vx|vc;5d?~aAQ-B#^mE4^;Yu=H(IF!pxSFCZyeJ6}y;9kq&Or`aYv<E%b-`|LGrz;FsG|J8)XgV;neboixY8Q#D>!9%Xe&6JMHv;avQL7b3zhP?0|QEQMH_0k30w|Wp4V#CrvjfZZ!v{#zIYZcR_q-Dl}2SvA~!a+k5=OUUhW>p7PQ6jh8?b5Ce-wmwNK-3>aB++52IOKDg&6(`V&fU(}S6n?%x|-b^4TlutF9n9m%AYOq%N6^n#uwvHH*b43{8%98ZcBOG%3$jW$LkzME^Uj~q(D@w#@B{}enKQ~HT_LPNj=>p1%r`I-h<GPYU|?w9m@FJG&?Ms}bpVQFMaX}iAr4#LA@7aNd)bAz>Iq`t-FmF!(OeKvs?5%%cgT6hqdW*3oMBjI$>jt6pjqC$2NB|XX-#azrcd$(21aBliu9>mCquD=PaL$Je{YAd7lmNxpAkp&t&V@9GyQT|*39!jHck3X;lGrj%WODF;16r@rL8P!T9n%BlkHKH?Qs76A$7`F+`$A62)^UK>;v<gc#_-SNrEkA<mj?q#9<B6~mtsI_iUji)=h&8*R%>WVuw@mmI=Cg3|lfADY1D1o1%=^6v_Tjs|MM+5Y;Wve?@aQ)YItYn-31Do0X7STFynSf{=}Ai;{mgI)!SB1a5d<iDmyEiZ@X-q8q}!=xE-vmvhpKzY;ksevskhWCKEP1rj^>c&fMMJceYOA8sGV#piVHh)7kx}@eiD(QpU9-ktx`}rs{T6Y2;oHu7M`$K(5dnMAN+taU*8h?xV3kppx^+Plf;Qg6?Zf;i3w$)+ln<P#YcunTg4&RqRM@`+Pe&PNlV2O>iQ?OWorv*K9^Z#{J!^1F9MKc<63*t<)4(1pLr;%a?FqPcmT|qt%@FOPg^E9Tri>V+!@In@V@BR;TUjVg+$u7A}Db<0nmrdg$8pvX}N4V-k6VVbK4B*?)Y~jgzx2ki^_APq`#QuQ~QiH^No)CC*!C(*$9;BD1s@h+_-vfY;MrN(NF1%PIuJQo3r>Y5k1g)BF;x%q5X@wd0WpkOgF!!Cd-+6mCrmLL*Pn}T?{%GuX8Q+zU&WlzjvExL^^2SP@AyMhPOm$%$u1CEm*&9G*M4SS!Eu3+t1F0aod0;Bo)4U?%MmDF#npbX(oFleuf$z-nrXLrnA;~Fb4^x>H@2Kdev!tabjCI0rx=z;uR^#J5p`k*re)tBgqmZ(@>t$To7R6{dGCLEn&3|$ElL$#eTG!8T&Rt{#SHzWu(?o+K+tW-N~K$5CA87O&HY_7xH#t@C5VVv0y*e?dCT7b?sp(OnB!3@MD{#*n_DCI9jqg8*80lN<-$8PB4tkGI{Ko!Y%L?FV@W*U%NE{Z;N$q?eqs_BI&OQQ(||FJ-K{QPK7G<$+cP%4k<u?xT%~lUNtuxO_x84OG4qLYvQCaS@dR>DJ5(iKCd&iutAl>2mMlO@bsfh)^x;gSxqa*pQj%ya%vuzGa&`Bd@BG(x8fOftggY(_h>Gy2QtG^7jty*=F-x=tl~mok(R9Qt<{pRG|T%e>uNTT#kRf#MZ4aG+GE6IU#|JA6wptsgWgu3voq8~&3n%qylI(0p;QZCY&b`YOnYrdksiLH#~MnU@twj8g8RKX#eCJS$&*MGb8uNV=TY3QY>`O2UzBIf6%@@&w$|(I<0E5_lCEwR(RWlWhAc<RjlV5g*ZvFGUjC924gO?H{Mwd$LSq%(5ODNZbs(GwG{xEc`cL&7x~BS)=QYjaDe94={2Ij?@Y{oBbshBj9%#$QSn}&8T$%LS=ba4K#W_#6FR5@bWAbBp_e<E3sX|=zDAC+ZkQoU0WgA0l%z3xIsoi81*Ogw`FL?~GC7;(`%Tgq@j{q1Dtrh<f5!aW3#`;8N(kLNTRPU*+cfJ7IT=cSM&jNf>WN8c~VBhs;Rn2&=;j3I8R^;>&x`b0^^Ah>62La`S-osOd?=^sZd%MzecE+jK7q|sBqM8i<TCvYSB?5?%lb3isLRiuaIh41>n0E<X9VkXz5H(YE`Om{J*4#z+u_Qz93^h0zSBM!XFaa=V+;m)yy+IC;LNirYD#{V;WsOC&{}(=~4HzQf;Dspea!kTX2u94msEPnKE3+&g#a>q|g&j`g+QJEm)gL=SX3};7E7l2;Qh9jTw-5`vQZgGLdIACCPLo6>J{nF0@lMcU3bH{)0ni8C$47)?@aV<Ad@oV$=%fI>I!L1JI5$#EAA-UMd-toPP#k=akUXu3D51n$rJd*F_2#`jzj@%rsE3{s(i%e+8Z5D($Y+Y*dLivo$fU21{!d+EHLK^N^s}P`WeteTS^j1?sM}&O6Upq!;LL*OK|03zzCuz%uwXa`uP1s;Pv7XhI*JHy-)5jy+9S}ANXfHe>nXmQvDj)vJDlP)J(e9pNB&T5CdHjQ2;`f!47<5Q-{%C78nLS_H5N!)a5>~)<6*ZWJql&y*c>K_<O7#v>?r;|{I4yQ1Sf`3Y_CDUv`;QWmpT$=EP#y#?vy1IK}Yks&plaXjdK%_wveH<#F-?Y0*@+<nHT$GJz==CfIs(z>H?gIB(y~_&lk5vof)$S;`}?LU5o-3O>Jc6q*;kYHboRbdolbBQ!$=o-+%HJP>t?8lL>hGiNO(J!K7JaQe>O~TyvIwbkJZ}HoO*evSqOCqQvxKccWG5h)+ndeI;cV7-ia^KgJ176pLBPd{FS|*zTT88TgyIB!@QZMmpNfdn_%J(TwQNOkc3v^U+L94q`F}5WspHhQskzcpB8GMnJHNU_eOKTLy^fszFvVuUYhT01uuFhXO^KQ+{`DhJVWnY|F<xt(n49<!1osp(K~}CD&pLww*{DqV*$@uvsY3wF{q$1DzipAB*q?*_5RDfy=0&&Jd0ma9kK1Ym*Gbw(k4!IiQL8qC&P1)K=q%4SpDrj^b&D_eK&K_J$LnEU5+YjI2ouGTMz4S~^mF`T#2YA`9~`=$~J9;8MZh6MV6w2oulzeLGCTZmb2%d=MAwJ`tI<$mC&#09N^DPd%Q&7~>e~OE!DPyGQ+kkKUk^$))Ad+DUkHzn6kmbe~IfJM^H=2TG7C?^rj`{@2Q+9AB~Ka}9E>!`ydqx#W{6LVcPT+)XR;Tl5w56r^Qp^o+%B8b1W1lI4oRR~5SaB8-TQJ1I|wlSakSO4o0(d10~Q^1`)k)3J6`U<FE)j#CiMOL567l$Z#sR;Xw$%tu+<7x%&j{mPEnXc5F(#yO3C`MePfKY<|{%V15KLN0wLWwv}K)`AjbG#yivu%t8_CIP|pX{bC&5Rwu7)8!ALI&s3~9epKbb;yb%*Cjbf>m1mX5dc+*pLMt8VFs5Tl;y78P9|<g_hts0C+zyvJSuPNZxK%?9ZN}(Nx!dDpGx|xbwEW|@r)_r>ew#&@agdrLf8Infst*<rHd5kL|WI7R$z4)$o$IK*L~A{<H^?H<ZvdC@SEnVp|g+ZBG)6W<6i|?)qm_E#jzZ~qJCvA{N2R>hqPoI6`y~>e(C^=QLG@v(-(m6M%eybR_@f@u>8^-DF^SGnQXfUF`ANX5HTzK(uqiSPsMyj&w7euLD`JHey;CR)Bk4|+l7;gXEYkP<QfLE-7OZwtUC4*DMGQTE>N`&jU062$F0Kv9T!b$QBNXe_9PKF#C|#=nzw%*5@tXqOjqQaV0-1rHE^=R>Oqah*$@!vK{fv^;~+h~C(JY2-P3Lt<em{0$L+b@K;dV$nmtY}L+o*<3zm?@Mq*Vf>P+N-TliUvgpR(W<VH3Gr=Y0n@^gm3PzzjANMSI~zf^;aQF@>(>lIU`O}OcXqj{B;<Yits_Fjk>5014Y0cA1_vCR5F1tz|3bU!@3IhJU(g5FD@CZW?oSnN*(;CZojqnObH9I@G@PaxDxwo)hsK6y&FK#7>^|5QaV2NDcvzL^E})Uv&~HUOuumU7U}w8hBuX;Tb!xBAiXbZnl_o%T@>659IAe%z)kfMxxcjz&I03R%U;DZW&BCL%+5G1q^BRRyz$Lh;fmK<XELj!l~Vb|j}4NLM8d@!0puD14=9XeFrkbA7J*-mBKit8g4YC3W3Z=Vu1~W~J+|$w5fpnjfutgCbYMwdBFF=W2#i5p}zmcci6-LBiI*Z?P6!1w%WKb2Zl!x{bRUwd38m4|#DPp)qnFF@OkD5>3J8;u?*hr~gj$aY29t%Ms+#O~F9+%<Adv3&Pf}!G+xPd@f-S8u$WR641kwo)<T;X1qN0l`i$(S|;*<tBR_tU4ZvWqQ}3oC6mV}?B*UjVRW7+!erm&)992=A;}a3RCGpJxmW((uIU!nLKDOQOtu`jR8aD6UuKxqFAlgRnxQhR)TR=v@+gxOs>e%u5a^4~y1c+1($CUzmNal>yz*}dI1|Y4^iB|Z6?<=mwx{&HgC$mMou&89gcyc8)yC8nl|tIF#+SVpXXB8uD|?#VgELNnyCDwNOoNM00fdG+VSGFSE-0$VEg5dvpF>HOmMiJMY8}*4mhT^Dbw~30HO!x@RX3)i?f!e15mwR$0@)+Am;ow33=p|;5Fv}uF$!;-ZBb40oRX-LE`9XO5e+SL;9dYLAFn$I6#(Vk&z$$_=`$uDChlQW#q8iZ$qD``UDX7jE*xF>{W)u>Y3GN&RI+5?UC+DLx`JUU&+(3`Aq|S}Z?`HszbnK>dh52YNE*}a{AAGo<VO;Vn0WvnV;vAh39rGaJasxzrG1XwfjodCb_}kOQP-l>eyf!bDLX<~d#gs&!N+XxA}qAJk_#p1wY246OIi{~y1|)lI9wZHA5Ae@@gg%fNBuGU=@q@zSuT;la%7Ra)W*7Y%k?`ncDh$BRS&0(Q3+pWd(xh-Y}ku=we2yGCz22@W5B9^DLUamp>%-kvWx#qSP#~EG$$IX!^B1&uXfFFAd4k{|IC3boGo6A1fmH{RK4Mx2G4Zl|DlNpI{&@uaeG&&Ifv`tc<WTbJGl)PU>9fyiqC;18-!>Zfbd^}1Szl9GRYp_Zw?F79-`Ks!gm8()o|0{`CSG`2swkoOU@b_4k%@{FE{0s+UR9>m1I9o_eU?ELVdBN;7ZsY?Rs-i&+HY-jhYMv&rKV?GqU7?mkK+)Fq;InCJr=1UK%(DcM@N%GQ4KP?raHXh4m`U7>C{m-JGH^9Ygx1Pvl7>rl)5@`{GoP3nce2fdFH434n+v?eX|;I$aMRn><%(<_+Dm#(jT4!N+sYMjCN$A$RcEL86m>liZc?*bbWq$z*Isj%|T6{EgIGpb3XKh*Zmhd2)ssL*&KKt(F|5@rY%ULa)ZrJMeSh*B<hpb{jZ>5|;Awl=lH>V~y;ZlcT@A9$#VclyVeTcuFOtgIY4N3X4~O19chFHo>aK=>*t)kB1jb_;laRi|ZvJ_W_(-<Ds0e%-IdX*fdp?7~)2GdPzr%G=IA*K7Abv6B5HO8pV0^K8D<Ik&lbP<#ewgjky72{Ln(etESrK94ryy&3smutzkECza`n35Al?1HoX1kOpoF>z!K7h!6xtxsiozyUz?5dZRKfKzZ@^|n6rINhzyUIR}$zYeKnhc8S*W)3}6!MlmC`gXMjU$ivvXOeHmJDF=cXrn=NdRUb<B>rc%jVE*H8#=SU}H(7`>zB{w4?nxKGXy0P%IElwc{!#MT93t3HFPgklhomy^on6o-T!;0z|St+4MTaV(WhEeJ{<{?Q_HIQ*@J`dS@*hSpH=#;}j*~BQaaf)MS6ds&!@%oG@0yWJpjriuaTlY+&0)(85r&ZP&J}HS`KTNm_+SQxWg|Hv?Hgn$>PWc5|_p}WZ{T5RjajUUagvvkNpB@pw>+I+Uly_iLchwpn8$jzu2~+#kZMBUYM)%7t`>3|Sg1PbzYh`jXUx<uka7to0FNv`*H<b3O!?)>c{P_lY34XG3w}lQ*cIPzTv|KN7S7pja0<c#-lcjVitxqTOVg8Lrid}{7`C{<e&2E=lDdCIns~u$V4#|O0&V7I2wySUdIUd{D*r}y!;!w(W_2LC(#+H7UYTqulbfJH+7Hcgn`dXs9PU%UcPJ{`oxWZ2#U?6P68z8}S>Cts-JFLt&B~J<rZy3(-QW~A;#U5fX*DS~_SC?_5Ktq3;iH3!;n$yTttIQZpq^W5Qd`-eru<)?USg!?J4vw&cXyaW<Y>F1r3tCBWfv9k)Gi|rzx(PWBAQH4ZViDchZZy*F0pMgJO7wxvxHfdkv=%%I?zpM;AC1Ku<|pi~q|Mjb8MB#G-uCU(rX$x@_^tyMK%#|zZ3aVnR{nYSulZKPOW?B1+9Kw+HpR#tA2Nd`qni0V#brL(RhLfA)gyKJRx?cu&xgt^yNW{Xetb=2)7)R%X5j|ff+4F_gPv%DL%>_cvp-3@m`ZgaJq8<C&@~}By<)N0L9xfP$)j809W-p1EVX|7L)H*Vm|j=&7Eam8GQj4TyJdGlAv31UoUBak_se#wUsE;YX_hjrBN+e^Xa~KbobT#rKsp4(ppAtk6}G6JSnl<X!t81b@UT~{B0qwO2m2Ud?u)B7N`-{ZAxR8@dgSCo%mkCSDnp=U6B1u5fdqMP@f9&3PhJ&aDiEF?)-H0T`P7)_)Y9~pvs{i1TY6G-dCG%W?3~vw&iFI-F+jJwfOSAB+#)TJc0M-<!wB5{n;r-ipI?fflZe2V1eT|ylRFJ{n)DPbjdUaBW<S$4wgVX#brc;CH1siQ4&V$YqU^{Ga6Ow=2yC_JD?My@Nv7n|AjyqJz$1X~vG4&W!<0}sk=F+5$RE}2qJ{utgC^RjmwJ2KNwvXUkTR+pSdeFznt3%O6k?OAF%wPjxlfq1joKw3cJ@=^LDN?cF<B`OMV3fHA2^NC01Pkkt2ql$P5>kkwL?xO01JBByA?Mw-`(QygkpUz(nOSF@N!aQlh&M6+MCIuz~OA6L0x1<=MnWxI0t*qOR~i#c&LXkL`0_rj^6*(uv4KMO_~}6;2$Utu9n%OOa!ewHkP%FfgZVz#ck*lvt#DEx@|)ZtxEo;*@3svbx?!r$>VpxwyJVvtJ;=Jz_;9~SVZ1$pq0o^Pewjt3_(G7x-CsZ>pOLC=9-t6GyrT8Q)S^5JeI?-z*o<&t*Za8c4fzHs|(~8wQC9VRGKCzhB@C>^AHLE6Js@{-oC!Y-QYj`{>7@84w^Ib6Y4RGd<=Ik^_<{W5u*vY%LLlW@%il6bOSfg&eLyz?t{P&dp5bP6xze{s8{tuv{sLk&X>Aw))RG5Ay1hjrQ5Z~&H|VH*4U(t4dmz0M!~r=NGN)s6f*Qjud%w07F0H%d`!KG;1(62*CCW!)zF@;QM>>R$;E;fn%WV*xNio*oGI514~33B6DSOlll5U>lS~pwiu-h<O#f_f0vL-A(fL&!91z%Sg-(wLnJJ7hwQrn+hkJ%ZHdyG$^_@Ugo8E5n;PiDt#x)x#m<x)(Hf789tFy1L`k+5WE^{Iu;KXCSG=|s<;*#WxI%x<-ujk3k4dLyRYF_*=CL+qhzGy@vjGqZ#wFpy+R4y~?HQG083p8(0$h5F_KnUt9LT=}|0kq-w{3jtX*y`N8deuI>BQe=^qy~Gkn)o!d-L}k{v$jcha34b{ksvyZ|HMi6x;XKUhR>OD{)1Zt`!S@JS?0?*rs$@tPAO#ye(gxyLf@NV#$?PT+?q333=++MnW9ETFMBJW!0V!9>=_k`ueX_Ku;puV57+4~+B3#>EpQUJnP~YXb2fHv_&KXIBRlV)sPb#@SB8S1QdTPmI{d+PE5|kXkLW={hD0BaJCE_1yq}0Z!q<-B?esL*Rh}P7zXba>_O*Ww1iyz-IRZ>;l!Fz~rsc;m(XV}|K1g+|@8gzdUpXQHpI-K@Wwa}@WfQ9|MUZO%oXmPtLJHsR%XL@-E~$!WG$KSmG-&?QPKSY!O`{eu0ujwi>EBz#K4-&;9w{z^85e;cq|l#<W<@`l{)KeW%lz`~R*o-1+eH}RP<fX}PA;cnT=xbfHC2p5V{9S`_w<USWZ#}~`Q*MAry=2VcWPIW<DlwBOQb5ry=|IlcADt#LPeO8Wh3<i32D7o7ZVR1`qm)P6Wv2=BjfT!#}$e`f-xRIosX9?V|p@~EYZEC$4er`L7Mk>k9&OLF$>Q#hlm6p7&F4{*rP~-1MJDLF?0%wP#nu#Cm$qc@G{(EEL@^!xuxD~771rknWCg;l>}@89{P`s2mHx2ZR{DCe2P(_7&h}$JoQu%Z5@yVmU(UhPQPf$l(9yevgnJtx&c&ygrF#igkRk3hgS#n!p~B;8cSv`F2NEUZ0U6_gnDpVN$f@6n?1jZpf3!lnCTO!Q>}YC6Kg8CjuMk>rnCVSt5UjCf_&~oX+xTdeTe%2#0e<+-R_UvgmRv8v>$;F%Xb#`;i;Ssr1GIO$c+To;d^+9ZPL}sJW25c+*ut(U`BwbOAZj}zjFepv(X3<g0Qoaa;vPCg@d2Oib_<8d9Kdk;!UAOYZUowCLtvua6HBLn@>S}=;xrFItVZoylZtlllfZT0@4~bF1}?CcJlBh3WAqMcb$w26l|$n4T|<x<yM9TnpcTT+q#N9957q$5B@nVOby!oeJzms`U2g2To!(4;z~saw;-%iWiM1GJ@bGN^45`vAT6V^f0M!5hR*mS0N%DJ+l*#VvEV6a$MjNs<C$`;+wYEv?vDBlN9T@%|M93<-Mq1TzDj=y&O;a!Y^URHkTgPJgIuUK2M`$KwVW$QXdS4vue5s^cr^qV`RxRuw&!OO{AS!&c?+)zAJeJ#9=21Y(Ua9$J}UcEg=a&a4nz7s_2d<4NO658sv<J037hJk?K9K|H9k99=k#bXgre7b*i*4cz>Gb1XEQU+@*25k`X+i*oDc>Rmv17!pePH}u3Q{6ZG5qA-ZGFcHqR1eV8d^L!ky40$zES0+JKg1)=&P#>;RC0*%Ma5tW|7H{W-cWMK+TsX~k#2TM3v0{#2Pc-U(pCqJ`ldP(OV#tswax-xbDgIyfkE`E3hdH4*z%Mt(to0*Fmp*rX^_4B%wZ%guYsx3;{<=xPq4A7H@SK7^w#4`!|(>zd{!&LFS2B{sWYDNh$MgEavu=n4(UZkHE)o5H}{2WTi`92Qg15Cl{5N75)J+#)MuX3<=V^SV;>Yp!*RaXx4^Xq7Uy4o%#WT21p-B$^@c-Ns?L{~6^IJ=u7$zfy@25%#{G&zF*P6V6#A$}Du2q&f;w8<P*XILX}qyfKq|@#c9rp-%JVvgR3aA}Rd!3_6k-({%p;j~r2dST)a5_tal#%Ir{e5@y11htSjl?-`TYA&l1+E%y(ws^?oME2e`zrQ6(EIi}kw7a1wsF}+-{dPG#NZ7_?jSY54J;ra4oh0()dzA`LqH&?~|0!aH-tpkCpj!I@Aar1^Zv^iP)y72)?eJ3p2sf7ha^?};{NTtkO&|sF^Z$;^-UX8)r-6Sf}c561~2@`XPj=3x1zB|B4yfJ5#n6n>l8jhQ7xk$x9|8@5A0GI;5eT|`|DwS<vxx+PZ4oSFX4ijsPu@$h>re)}1*^=gc<n9;^#c_w$y3E&Vlc^ta_9#^eiMh#VZ!C8}@W)zMOgL>DF>*9L$k#?fY0K(q;7&5L5v-1bEG1$u4XLRVg%_z)`DysJnKV@y2X}az2?{P2FXVW3L-hi0Jk-=|iqb9qQ$1|b`k<(0XEVox%i#ut5k{IPXmu$$3|5sZYt05(!+DHgok~Nh*=00JXZB4eg*IdFIx`$wj5QaiWo>qLejckl+5g6-0aok3lQ}Pu6T9vHMDMDC8XNgbDkcMYmN|5nQX)j_?G3>Upok%b$uel+-zoNlx!E@YSia%@)9YUUDL-~t+cmqXpk;-C-%*{uWd5bbM4}+*$oC5ZL@YWX0on9SY|;w3ILB#Lk<+3qj$lgupwuWiE7RGFb^>|~d$t;q*s1;MU^i~k@$?(|X>*ikxG=SME2_2}wG~iX{dHulOeJ6p-}tYIP|pQHNM}6mNcs;-mw~X>|9Jqia+J-4(`YZ}VU#A6to2!`Stff!GYNC}OL`|<{d*3@$X;sj)(4T_2V@4w^I@Ocp>CgbJHn00SX)moZgAx=jMsmRnPW9vVzvA6-N3T1tF36=;esQA;x!-NbiiUVO$|V^?ho|a<7ekHHa{~#2&ARf{Hu_SzdL~xBJnbB-rs<ww)Ji*E)gp@UDW!#PlpyBA_~y_m+e1KhRT<pa}1WGe)wgm={jH$!3{d&)yNh}bgK^$oICbEM|C(2*<=o~Er!kJ!rV|ayH=T=I&rk+^hnXEt1?4!xyoCw9*gXzzUX6C*B=_=+3~w%u#$Z(uxkOI&;iluP4x+^7Ne<VkEPzG((Wc8lLWpTCYp${1MW;yTvK8~QB(Sowb`s!dfql;jVZKVW3851h--qOfI7En05@F4UB!ChBHfDD(f3diT<4rvAPa6&Iey#)N|VOB*uXo8DoRXl(e<jvR4{plIwPZ>Vp(N<qYyn1!AzPD4?a2qtFJ(@?G^f*k(|UURgkfQ3StMjgo4SlNw|=vxT>M*p@9ZaUx^HO<ya1Ej-|9wxs?9oP)v{GJzkT$L-EADfWjtNU^(fkn)r?oIlc?JL~zBSK#Uaw9_;@Ci^CP0hwz=YZ}&g(A_StA-TH1eOa1+{k%4(>f>-K4&ufj$;P*WRb0zc<sr4D!ONwjZ%3#?BzN&=C>^SVpo|PH4p>B_rQRj?)!m^~Rq#3k<64x&HS~5KiO%p1%sCr~|B-$w7a<YXwfT1*?;;hD+e$_&pQ?5KAoSAwgw4Wll4waW%=Lpgn!O^|vqsoOHjztSvSGq+Ji|;kna1^YI7=~J-tVTB-z8S%gGP;2Yy<}S~Rp+5Pag1YxTZ{Q(FfhmVDi+pI{|^AcA3FBg2&=uSQ~FiFL-lhgJ!!c$^X(y~HbU=%@(j*tMifw~cVtm&*6m6=8tOs<=a}Efm1JrvKnD3v0sFJ!&0u_#t!-R=Z}vY~5{Eilk%iP`?7b4cKAbgLwtRBq{W;$_^Dk1yK_F^?7Wi$(>{aETKPfoO`PELUFMV%5`akV%bhYW$PGzkq^48LO>!RZ1B0AX3_d%ANwz~qy*_I8It;esgRzQNsrJQPRT=Jd^+S3PvSZvVbxanV37)Gla)tsebJIBvk)ip?}j|M!I#hF7q9x&oIiro6Jm(^oQx}e1B+Iys=L4=W<upx@<+a9_zr~ajI!IA4lt3qz7-3E)xuMJa9*4rylfV@y<^dUeN)DT$#8U^{l`Ln?Vrq_Zl$|BVO%o7Er4i7v)>9pG!+l<j+4sU{V$S_0y15m~wO^F}$_;nT>!T6FMN_ql)NWD2D0SdD-md6u#@&OXoDUXL!C>uK)hEi_VKJz8<W6^h4?Syp7NT92s70HTrfSVDd3D2s%UTN!>`%zK63H`RWWh#<7ow@Vrh~^qA;o*3qa7#yuWhiD(aL@2}x5UO2OLveG9^wa8j8aI{@rH_sQldJ+29CrHCfOV5ib<^issBvO9wlfTT!HMp|LN`+8l)Ik)8~-8HNl03cv0eMc1Bg@j5%A<VVl{JsGcpvj;egT%+I?vmlt-(&AWg9ILkIQ(1EZfX;+y($?kaG0Of(TxRdIj9LlgI5#{JK0VtJ`1kWh9rJ&C?0~CM+5V|K-cT2Ig%Q|ZvJQL%_PhoD^zT%YR*ppNMHd<$?SRtQ}!1cix1PT7-&ex2a3=SFX1aMmTQ;RG#GYBbJtbIM$-=)M5WuJ__kaZyJ*Rz2pliA#pA@S4hwYFX%9fnuf!&7V4VrHlCcBqdGTtqQNCPxvt`8!T!&(RC%E#GYMH>VUHW&r^OBo$s4<VGdO_U!Ui(YnY75CProkGC$coLd(gC{M*0PtuF!I{aYu%c@|}e2Qd%j4!qbw<ChzHiQaaW)%#__1!cToiaFD=Pk`c{GRucT|VedNAx8}v!@vLnzJ1-A3yx(%xa<q&W|(r*}uu>QejLRYDNOg+j2)OQVv$ohOkPjj39+T&!D6uw+PZDw0^<~^JxI@uSo*Koc7p`gy>}~%5`{jDjdRe(qOhL&jyhNQg6H#me1ngVex-MB%Vk0gpSY)QABnz5A`l8sl5pwQYt|zN@_5_pT+`EC{lq&TOT(A1YsHIZwDs_Od(>DUXqd`=R=^53+Evl3!L04Qw`dh2kv$t^a%MGic9fmn3I{>8GQ?M;K$g&$QTM592^Og#&ZC}0o3SSgEH0{A`38c-LVYf#EI$vDL*||^jD>&IHV{tK-K>%60uX9M?kF{fdGw-fo}i<q~Th{SEK}37?19tFg{io^GQIUwzJQ-^fFJ{o^D3K%B63)i~d;-v3+A)H~JO{uL-~r@RevO6h%jIK!vwBW%W36S;`v~5O#LxQ;X<rDE0de8G<G9RYVM!XZjZslkej0k_y!a%E}@zV-ik?c0Cg7)3OI9RQ63UHcPfm3|Tpg2#5|g+*UdJiBta<drBXSB#d=2ai*kJ8H^zsItWGvOE{QK{HZyTaps0T!UuV>e@G;UIaV{UIo8!t?I0YaV7j9~dy)HvQo)smZcb7>F`EQ>$hhAPzp6U>J^Pw&;9LP+eMRt273NCV4a2oEdpksf9Pgi4`V?pFUKy?xhIF=4ZH546am9ResI)?kS?tlqVweiH*0dphnjxnRvnMuXGn){x9xm)1qOx06nrDIw$ef8ZKag3B{QG}BxTr$8s4$BC=8e*L;CziT(&jD2;C_&u+8()NQV;ZoX=B<=#iG8Ow<s=hOWuJRSi$=n8O71lWpS1ttwwzw6d>zpIUPabycF?Ie**k~jp(@%1)$8v6ocU+96cMmC=4RKQ=%>L>B-?Wl3($fYMMy*osh4Y+*<<t=U`=BQX-s)`N5rm@vsEPh3Fe#yr>vojq^wW4p1ZZf$N?W$%GYRPMz)KYmXkXFLTyl<SHD$LcF;ozgx@18%LCwNDY1>$N}6taQ04@j<2Mi7eN`3?mSFc@9Qaipbp$T%8?M?eaVOGoG$KXb;mNUeqtOqishHgIh5T<QOlAoUIhgQk={2WKzkQ<m>RRk+65Zd+=hrhZDfRpjU$3~eA~O@oEdxM4mX`%MTdIX44%=ya<7V~qy<2}brFH69129EDOsJD@zAsDF`2FtZ$nm0zICE81W;(M^mvvJZ#<exvVVHEtz;|lWkxI!rpF3XiG2Uuyx`moWV1edL{RSTbY>0{Ns3oHzEWE+Yl!LdaZX&+2s3+&vGM}N#GnpzIeSM?jP>aNBkzt`YP*N!pAqkO_<HrpR8*tc9$Hf$6xjsE$RKf}2WsW|)e60?kHTx~nlkM3t`8iOqsXZkMW+hH^<|U*aCeWacZif0Z1}|R-fp}sxP+K6ghg9No7K|c9vH;WoxCzd0X6;}A#6-s6_Ep|qeglPBoEgqTZ#x?_O3=heh@PxfGFG3T(5BCVs?X7BG8NgPbN?o@ggoqscg74{gxemyvA6R3lVdlKW+@5k!$r;<Od7ee@{O-`hH8|P_deEgoEBakLG;1$CeePde^TcGFk^f@Me|7cnK{fY}n-|+Hk^}__25*{Ie{O^xuzjsBqk$()WnjWZ;x^tO#f9?D2ahVo~{_J;y@Uh`Nj=Nt>1GMKaUtn1&@K<_EYmUKV(Xzl%X!CT8AY!}$YEhe4xSg;a*$7sc>i&|*%z=WwXm9yv+>{dXv-YM>3Azro$x1@4M+3hD@<c|}ri0Vd$e&kFdlxylP4H2ygB+4l~6)#2@}xN*cp=i~492lg6k4&w?f2E2(Gsq{4q!w9qU6aWVTG6ERf?aJ`Uehcl?kSEVjeE?%8O`eNBk=_@LFq4;6dRZqK)BdDe4PFS1Oohm_d<!MI`m9%82h3KOHXlPPsXo`12e$nI5SU3<{0H#kZ&*$GCHlCqKc5disZXIbTKO<F5;<m(lu5r2F(JaHFG#0bCnwoYH=HZ@Q`NE}ma)}wv-`&<KDYYjCBnFU(it{ixpe<hWvS@U1nd*08j!TFR2Mj?Q}SRg<@W-NG}Z=sZUHCH_S;G?ig#|8_fSO~8d4MiiZ;S|1B`(E`e-$5_nb*m+--{O4wEpZMAh=(CpTSv;40k3iP4_jjLEkZ`7U7vzWM6>7tWw;Ie&JPj}tl;2#vT7b(+t81&SSut_uD&BwPplMLdLnoa8q$Z&aQ($g!%6@j96h92y%<v|k~Tl_vsi&YV<O74NA`uknL%!WEis3|Ip+hPWXI%JEx<tRb1IsAlBQ+@tMx!a!v6)S`~`cb#_t6DW}Nj1j^V>Q)w`E9z2O(Vzj;FEc`xURJ_wsQ$d#J|8m>cE0IqYrU2Z=<h~ZfUL75jUiH=E>O&LKGls>$EHdx-gET1*$k}zy-hQ4WmdeMVxas1NL)u&->sS<y@sFlumQin6kN>m{%|HV9;={rbCj5$ArfMn?Zp)+a_L_7no6|3>W`f94>h7u+gM4OrU09J38)s3NRsJOa!1D_nvZ-g2})wPM!9jJ6&l76VAlfYgb~{NXrSFq0$`z0!FBw!Nb3>OI~zDO_W6~-P{cl{{U3p5$m;m=iO`<A%y&~a?^z9i^y1yfceSa~7IPOeAb|YpVJ3K=a!$5?y#GtvE($4hKLwf)MnsUDb*CGuxbk<SLlGRQs>bQt$I28F-b49NlSA5Dk!0jM;xFtDHUq@Kp|Ge9g1`MP8P+Tld4Q}B@xercc@N{et=|-Vv_S*7zd|tUCZPSb-~yOM(8Oq-YH1L{leyGqjWk(1(A0W#`Qtwsk&6vS(6|#`=55fN0#=kH8PgHR?1a9_<hqKzK0FVcOu&jI9ac1GGn$buAYqIi1}eCF2(WIs=F?BU%S}|d>F*|4CXjsn&Kx9KGKymN<#g(*LRRdibn3M99FI1sN&~lL=zQsx(}2Bk?3}4ZT|p&x`+GUQFP`BVM--K2IBF8)Xs8-iXkfZjsjVMaK~5+Zze|vHu&t6r53__^f%1uk)x2*u{zYh{{{)SMt)qaIRj;axrK)Nkox$M_!4CY*USjPEMq@5utwkeF-sr=Abz$Yr6H*1BB7BvHpj*?EV70Tv1Og~GYfrxa1}3=6yB*@)ptnlV-<LB+A52*_4FH`dC<>g|bb8?NA~O=(64ilF0Oqd+=g5JJ#G!UBxwAsbU4?Zy7;1bx7x68-`&!Bk4@iZ^lGdCCFt;us_5~a$JU3Fz@1|D29>ateJ-{%TY(p@lZEJZr2b_wYV^{Lcy3aESBL|3+wyHcnPvO1I;zY3rXx#WSDP0LdCD04J-s!5M@K&{2XjV4qN_2P!R<^G7Qg+szTliCLL8}i^SycR@Z&sBorLdZG`Cnmd1fot$6RlCmSSvmjo?s&oiwgA(aZW-jaWm1~Kgvt*K|t96b7s<=Yoipnc!NfDyAiuWr`0T7J=~1$4brbm=>~#YRHIQ%KP0*IxCzjzu(^H$<wqL$a>J?LfEKGvm&1RIWgT>NTke0^1+%Tb$l+(E$#Ra9u0kuJ3g&=@dqJ;wf(q_yuj%B!a|XK}-3E!wy5vIIHSf~uZ`N-E#Ot>X;b3;}$~uLZxX;%==LMdqz*N+7KYR4ImplsIBu!~e&k~Lz7Snoh^E((@ffHmJW^2@+WR1$s2FM0zDZ-u^06?nMP~tB5L&MAUmlQ<fWO9u4?|NRmbHq2tyPJp+Ij(rCOl5T8pDKZZ^hIKiGU~?{VVwiW>Mn&K;^#k;X$+8uUK>Z%c1Nd88OC?F7C-p@z7yG{pI(<6+oY0QB8tHzG~g<F%hZYj?QUqY!yZgmH|h~G1PC26ZzcUlSOMH<O3**trg1&8<s1S8>>&6bJR|%J+YPyT!4#n~7bgM<>P7m4IUzy!0~k(9$YSwbcmIs0DP!RTk#Mx|)dCtTdN71Fv`;W!*!;kbpPt}Gn<S-)Hwu~ee$7>jV{+$8al9mbbIT34_ZKL52U9^5Ll*6z;kj~=Q%3ozYLz(YuT7Pqvn@ex5d*T{kpm)N;%IsTa-iA@O<tz4D6y3e9wB%J(LoBM_EuP1XJ*?!wxUR0!PR&=soKnC?G88<yL^%;%TnAqmHq4TW^AE|0AA)Kz$uaZ|36;fJ;I>9h`?xw3fw>=R0iqN308Be8rN#Os?D`1gWz`*s!?(Nl85_67-np`enjIa5;2WRez{y+sO4-$bByH-2B<Hg@_7_Mx+7loA?coUB{@ArTa(~X;(F6@^XX*CZ;?V$@5sfsJBoBD)J*EdnQ*dScL$u3Bh!+qF@yc3{SXHCjK`h4bL+i28^;+pQ74cAV&3ge<E+L7r)Q;;uweGqb()lJcvH7i=hyzt<9E|cttd?}wfy59NvY>GX-rHyBo6}vriEB5Gb#C&c(g|Sr`r-BIKoNe6%1SNY+N*>HhDS9&a$Ypqs%3*#UfBpBA%tiT$ZcoiT}-e^d{cGG1=BQW3p$+iVmD(^fHdwoEc{rnuAIIvaIRYDpf>?_Fg#bdl`aTy8Lfj(}r;K-Rnw@I~NpXukwY^YS>iZ)7eWt_GivUtda-upY9X2&!JCB7s6EE<Uy%;W_1G;pwF*>3N`OvciVxYaR4NJhXJNmj7vBq!w7O_xT@)>5xhy!Rfl)~)oKftCjBIVUPO_ol4Ty^5yJ)KMR?vhmL}_MPW}|Ze+{keC$3%+>H-v6441Fv<&<4zz4Fbk74C)YCy}tz)^S|&Jxydk#Gq+#bkaZ$=~!YziKoR8b0oJtYuvso2b7-)Nqjbhv=UbFQscg>oU$4eue`E|t(A%~X5XcRad0%L9h<srklZWa_wCM$fPul@t*P|s)Q(z{%>y2jPAIE6mwQzzi5L`o$-?JZ3-Jmv$+z;AJsAZ3#OtOp_|7zngIGNG9e|L;(mrd8FRCeFHOLziT`wyaPer2T&f^onLuTzE9|f1Cdyq~w-l4_d{fV{>)E+oV{80r}oQSU#0fc%?+SEw#osRgLAb-0riRNgUGJ%%QV@;t6;-?A;v~0#-xOftfVh7hh9~vIC{Fs+bO{QiyxrZ*~#Qp)~YU~&V=65(mlkv9vsf0jf))OqK`@8zWtcL_oo|k?TAwW0r>5bX}oVvS|=lia@)p?ylcd(;(*>{u<5}8%?o$SQcvgATluI{w$lY&eWV%+R9*w@V!+iw%Gv<c3LheOPv7Iz--kg0rzZ2ZWVxjI;NQeK_?o?@?vnL+x#9>UOWNKzM+alh5M2dQH#uO4<E86m7XO}Ny=&V_g{v?d*eb4Mn6haHCX3uEH%{zkYGVNEXqYSiVUrcdMCLe6>Y#f^7-nY+63&I?+=WnPgeO^QFk8^RCbo<tBCJG-j<k2gb_19ni5D$<z4aHO|;SE^94lbn)3`>tQlQvK>2Gl5|@oMe<qC5sG>WgOVWmqIKCqfyLD#O~I^Hc|URCC1&_Ubm`C6i~n{cbb2rOjeh&?GNJrtUfnA@Teae8975zK13ybiZhWLJb+O!p;7^5ZUCNEV;EFCT78M907E-96{C_MiP6u=S;D=>y5w1-TQ{m>))HuaQ4U^b^QYnkf?Az!`r$F2i2U<`H6cR+0YUgqROS6Z+7*cN4VP}5!==T~6Py?4g8i)Oy5+|)w>8wl4FA}RwH5Q9#L=cy8~vejlt!p(ev3x2ie1mNnyjWc(bS+1ub!sctY*wPdk-hZx+_G^rW9o2RyME;wN0+6nD?B=Si8azj!Dt6F2MmgXzvupCHyJt_X3$?0;hqZ^$3nyWn!WXMM>Y~cI6k^SQoo4pYt<dE2H2~NXuUgwhqI11LTREUu%1nWrI+@%#a@bgR4@QCl$=}@BqoaQ7|z;{m!8ws?LbJ>N#02P+#&WokVLpbptnk2mcWIm^PHs^|Co<UivCBKF8ln3AX6nq|Ud=fS^`4SSW21F>ine8La`OIq0Wzbh2M1eGp#c?a9Dgj*7jUYQ{mPJmmNAZs@#!n>e~xtjk;Q=1k4C=u`L<YMw}HhbJ5Vi6i3Y4_E7bdu-&`Yu%U<%_1M#AziYfgd{|I_LfnTrI><h&9E9ic=4i#7(8n4MR#EcrJFyv2W|>+_-($yuM@p<?0b#5C8gkSBDw6NeO~iHyc@UpF!;E+vbhD<yCt$yw(<eO!w1*nwc3bfK`HStI)}b?zDN^Y6KnY;XC5<@c!>wmPXF5$THJ^atvW=iYYcLN8@>|^fCbumK)ot-s;+1)8Pw^#^=q%|Gh5{ewc70-lCq|?y9x(WGRVPt(P9PbGz5@R2Ta9fRVxVlr>u5fG_Sl`h4*ej-{?$Mx#dZ+?^>tWjNwzuski0?S7i?it)FqUzKb3m46QaPU0tSj28U4V)zSE?zX<k9^pH*mg|(3ALd#!e)#fQbAEDR|@q6XxDv;$LtA?JSWrh=EZF`9Z;fw46m~x4@zIztCMbB*$t=vljjsPZEc7;Z3c2wq5pD^gBYq}qfk`9cfc1*iT9V`_DtLNegi$+|du+BV|CN(G@2>Nlgma>|%MIf5zk}moNIt+x9Oh6b##PgxM)LCebat5}-F$>S|Jx6XP8WtuI)do6CznVYCp!++#+W&hRsE_H-B_bh;wWF%gBbA=eRraTW9P1lmsevIL`+TnK2-?*@VA<A#hQ1gg{j!+SBbO<S4ml8qiZ*$^;zDb~n(8QNW2flU4jQFfobj)v#0uiR&h?Uk{dLAnRRJ5*1WEA`NQCCqvT~9Hwt}tNzR#mvSrZjU=BO^Ff%E}vjXJq~E_@qR_9F**$1wna*AScO;bTo0Uw^2eQL%G`+nwd#(5w(Xb(Xj;&Iv(u6wpW*1^4pBE9GBnnglG>H#n6dwoX#dfFerMkoxiW8x>Tevw`l$d|y+c7?Ma6&HGW}uVMHdK|Tk#4LTaE{t)0vjf9UbdZvo8uSmc>@77;`uLDPM2aj{QYp5ka<-)a*6PVM@U}qA16TpF(b3jjH6Td+9l{!6EkOMq3cHDPtcPH+Zuzmv+rlE94Nio&(_rcs@ktrR@Xk6lZp)VB)#bbD@f9^D=VF=bQDno8%=(m@-nuG_ut?n3HkgJdLi11&z@s^SF0nYhq&{h?k11!qL=SC4CkfY^nmDmI;x7TSj(}eLUM!QYzQl6}|VpiaRnX#I%?#c76EK9m*Ws`IQWxTLBL0mlws$f-&EFcIVJWK6u<yBk;(wd-_<l_Es*mH39dA<jBfv?pul1>(&me`1!043^oOSqUp*W<w&#3nTa?e!~r&D4?ZXm8Ty=8w>((nD?79!m#bD_B^w2~zd%C_?c&?(r@k4J^&pVh3?<u}J0l5OHXozD0;L2H?{DSD+(Vvta)Fw7ceagF&KSmJFt(CPZEF)j6<R@yd?dWwFx}=Gh7?URF<Bg$gsn-1LQ_H3E29DX=x+7UTMd1ByG#RH8`CcC}oA7foLnw<yu5)mLP+V4OMS+^Y*440qV~E?&SrSvhu}BT>n})W`gb0}oL}DrPFEz=to7tZb5#t`IAgOG}NARk&EVamnCFIsC1jo{F3yEj8;G7!EoACc4Mxo*c6pC_`?odob{{&@AF&#KUG}&b#!$<cOV^|JCihe0z1?Be4CUf0Pm=HW(-4hKz^fidW@FVSZ4UIk{g=5l|sZtPe0HBsl})7d{_=xqy56sr+Be(8LzV4^1ssi9t);)-PjaJrnQnqt;ozIFN7y>h)lZZ+r)T+Tg6b*GHDpOyh1w?8k0)br<qUP1{jtadyo<@0im|K@N*~aSrlPfoF4$r){VIgiEjlOUE=mN=!XuWS;>-O&_IsQ2=o+)Gz1uW`axD-g!~O6(&SxfJpu5k(XRidl4GOK3*vl8UAq(8ngiux0Skr8pbLE7<0UV&W}zhsjHVVr|`8}x0NF?DOo26x4TQq8Vfi%L8Hl30|AT~!*Mu*cDYp$*(?S^gIF%rsF&`UKb8Wa$Sjc*-?ycYGYja2vU_>~o!0)0;=(JjvW0mN$34h(HW+FddcNatcim*gD`RfyGikD7ysf&C<Lo&-9I1VsJFC>mJ?~{Qf<G6CI|_~Q-0Q`<NV>beJOiA>^|V#b$54iGbQIO#B;&%YcsNmomjo+>Ao*7kxQQ&gNNg7~8ZN6AbXD&j9WA;BW-4S998ul{mZvNRJIk8<8%(g28(<gSU&w4RfVA4)*wK;Dr^0?xtCzc^Ow#y^_5+BBg1BAszjj-s$@Xt>L(am-8-zk{iWh(L5>Ko+Z>mu=>~QxI{a1UGcmZ&{1^jLyC9XuWxQvcV=GV_L7O4pnXecEisH-s<WU*M+b}+M&JAFh|2LR^NboOGRifhF>I;O?fAC@-^KPCM@v*C0F794}H5>;Y{XFVEn-RXfW3|;gsxTp?dBV4EaGtwYIX7hm1dL7;%`bx+}wtY+ouLNF0*)rnijC4U3SxWC|vnhPU)B!f=G;`bYl_ZM3{ZvW^bfp3R_8Ls!K=K{zBVs+j7U;imD^wrI=lA;{Mk3r`1Ckx~F5iA=-JmC~I0gFRWQqyFiZIj1OEGQVpxYU<KN23i3^K+Xp15p|SPLd-{3FZa%R-(50-dOv5cvi3Gd^pY;*=vXxG|)|wO0Qi%q8~oL45ziC=J)2EW40NikM$BNX{X!X2{p5Eh86<dt1sq2+cp;6?hGvx);U`9^-r<gfQL6PS}UQ|8qeloOXKV!?L;S6{-1s_;Si~c{g9OX*GnA7Uqr~2cLY%c7zze{22~ck4X;`fL9=AsO6y(xSkVJ6N<Zjs9xbuh{&@8W3Z97rOtKwzE@t6So&<+BtN}|f1q^euw`yV=wME;109$qm|_ERhvFc3Rtp>1-axH)A-RpNZEBg>UiJjvBiKoqjS2Q62r=yX2&|)^$MArj--{&KN#3VtI>(O!XlJ4V8+iQ37X%S?&1s0Ccf(ZpEP@zO>l8nP-;j%N7m|Vr{ooNN5e0YzbSUD9KTP+0;7X+&hE{_d6&O*&+LB(63F}@?Gq(~GBHLI<R<$AkahLv&8sN_4vMmEiz|tj6w3w7GNQ&KT0Cjv9gAY7mm4=1XVnK;Jp({)0>1BTLxYkGRYx@xXO8m5&2=*cLZpz7YA+Vr9Y8eaBKcuygygwqO*8_c_=ke*UxF-V1y7o*jRFB2;@2*9n#3L}p1j*Lc4_V`WqkXB<q|8?{$P4t<Rg<J*&<W@hr=;!861m?Eb+B5t;9GyvVU$y=aK_Um4oXSZ<oC?ZyMnmehIgoik$n3*xtM4E$!`FFzjU_Dl1EDs;0P)r_d`u@2CTD$SHhbqMA`}~DAWT5G!hm*Y&jdC6b#TorRN>Lo58K@WoME5@+5)&GaLz%W`D6FBQ_A#;S94Ihl(l=WpMc^39AlIbwCHY{OU}Q`|yLgMu?F235#L9i!ps?Oa6glot+#$lHgA2+vp*&-Hap#Byd)J&MlB(0NMFy*2R^pAj@B;PihM4yrhsy=$l@!eM<$!5{ZQnr(>iAIRGNs$|IH<ACa;)dXsy5ECDmjPvvzhg(ub01#|W;HH&J|FwD*|q3qr>5_vD3c<Ny1KiW)^EKY50PB*N5IguI=X5AAswoXF3Xki|&E4|?9)nuq8jSff#ZL=daOt~875qy&<+XLX+ebOym2p1O<txVMm94KVpaPT_vK1uHOnxSKqB+FoJrGRWIK`?EA4*L$CoB0QHzDZ!!^H>CQ(!b-gX}k%+9|_h90KEs5qkcgjJH0}%S<kzn63CPZKr+%RDcQ!#N@NyOOKdTC4v<HMsJH~<lleN8k5$)m{+6xIQE4L6bz0R#5H<6iPXdIprstcFUsUUvdYVJG#|6C>w51G{YkX0A*pfTzXEZLDe$z5}d~?ZjJWbY;faA+9mmrv274mi6N!(6cCrR&Y@t~`we)Bk^Qw;}%v>R3c;0)Pe9*$eWnYw)vfz2Q0CM;p)bW*F`zD}AQFigkSWe}Fzv`>Xy$?ab$DxmXXDY|`hL<W>AX@6&jS+=pd{S*D-f;X<4VDdy}>8hmFg&ClM1l`hj*G+r%4dNOD`1WExb`~vY3gywT7dT&Wk{6(1%u0vM<kTCJMUk3V|2)l%$SS}!1fl(KX3Jw7=~eD8d$n#d-7Pl-dN#6^WRK32P5>w@hEd@5Idg_Rx8z2su7KxjABubL?l$<8TnbiP1$0)-yx$|MYU%hYayEbIPUmd=sUH;oM0_AB3~K!jUTKeJ3}p3q6zcOQKLihcK!%$10Eg=u;%b+C!P|Q{(*T*cQ4|mx%(%i|n=kxLuTOc%LTMO3(r`F!fR{iQgD*iv)_#7vHwS9GH&2x=z5s;Z@``b-bWFRC1h80;Da1^l@-NqMog37z<YHPC?E3cWa~lhHVA0O*$6@+zt1qva!TCJ72Vk5fNquJvezTSO5&F{6r>X;*!GCoj{Hvk;=Y@#Z=c)8*oy3G%^D-8}%&bf&qu%_E3=E<&+){~<r=sL-pi8QiZGHT~P)6cy^kstz{n*_Q(DA)<As8p6Oxo&6;IF#qq`RVNOJ$=%f{FtO#-Mfy2v!`f-{T@99f}aAF6aURYWDB6i08Mq*A|%?W9n(j#UE~)d|JzNuP9Q)TwEUhU^@ow{H3V8C}Re9ZU5(jO2DiuIFX74aMa>2NJqHEVD=$)4`>aX$lxlY!OpTIc{z|*Z1HtljGNcsESGH#6>8=K>CuNqO1Q-Z<NeOr$d3|1ESt_m_@BKBJcD_%9Kt@F87XtxWV6Q3N!EbtCuD%Np-~SB|G*6(jh1zDbTo#c7*5+QF5tqP9sp<&%;I5FHT+1+-6RGIli6Ogc4!05(SdD}VXiaO{mT|mp6;T?#}Woo2C=j&3Wsy3ZzSUOlzs^q?ZD!RHHfH5Y;EhI`kRdlgKtd#ne@w~!8t`3l#%}!lTk8250*|J?XrSORIK1BbRt;DBR&*nhzcEbajJLKzS<=S>IEs@EQi&5jUKK|5qXfj%GsH-A7-utp|uR$IjRe^Gm8`d2;d?8yIi~9&f|DP_D53#hX<mA@LoI=)P(TZLJ4;I;dhN88nbLz&zK);`pNZ1isKC7IlY+{!9Ya_Qb@{yxQ#F9@&Gh5Fgkk2Z4ft*{cQ7EX5K)Sz=7sHa3*g%|8;G5X4tC+L(IzpM*gGoOxo$Yt<MW3NU-hsyqs=_M!AePbOa8g%)a44)<6d+@!0jVHGFch7h*4P{KZ1K67oh08=*OD(d!iqDk2uOD3j2;IXdy9f*9AlC10p!|F-mnDGZsfg@y*j79&MFd$7;&VTuSMMx#5xK<JURMN_$c8k*huYQ@Lq!eCtNH!>o*-+{S5pc08M9A^HpFvEC-RtWd{%Lc$Sc9G`t&wz!wthW*0b&^H9q3YcC4pH?qePh#>m^B&W@OV1_pZ{3EPdVYUF2Y2;3PN-TyN9~wTLixF>aNwZ+JRZ#aqz4^WiZNkm|oYiNOFMqWrNZ~<+$5F_ZA4PL?G}yg?ng5I!UwJurUC`2=%YAK?2asV#8mING3ss(^cx9H22MA20CXExsWbNfJn{OKB>GpIjqL=a5xJYsRnKL{a4?}ujAO~;3djx5KGKdZH;yD@_eFNuC<%)9UA${NjA%~S1v5>HBiJQk<k<&U2VZ(LoVOP{*opiNcXEyXfS7lz+gfkLMVwk38hIpN#_$%NAvjIsAcW7vP|~P$0CRcYCo9Q9*?e*^D|LiDu$g47v9ImmuQwH^yQ?-!&L)~N%MuEpNzhMvR`Xei0A+80Y+0m$S1>=@6sg=4F*ap1B5?t2$Um7DBE68H6E7JXzi7+*Ko}t$g}^ohC(RMa@aFIxRoJcU|>M`Nk5h@moQVD#%COgZDa@NE~{SuDZ?pdy<w(+zz+*^^MK0t!2zf1R-d=gIvz#JRLW9D`J;LpbUP(eYH#1FKUAMGUNsX$2dFwkk4@oOo>f%l&sM(lZ#ms2q7@O+$EFw$t6{Tso5sJVD5??M7zEFL_4F}VXCGEqJF!MqjPsLd&sbd<PpyITrK8d)<VIT9V+DETb17f#+8c!fOti#bjV*Y#eTg35B9q1;2%L*XGT|Fj?Ubfn&6x`dacmP`oVsXJ@sL?JfPDXszw+E%2QKJcT{<of4j2Xd-2PSYiJ5QG#A*U+qGgh_UHYP6-^&G9@j!WMGf*?Axnab+K!dBm?72awMDs5P*PbGzimTh17c!dPhdZ5T;Bb#(4MoHYzyew*Ctu^+XfTMakWk6S3|UoP=3&)r;t_tiKN|M&?JMwZI($jdGa)FtEda^M)x$y(qpux9@<Qs?Vdw;gH77v`$sx3q)qllEyo#C;=^_Uo*OxUnjWO~vCx@xjKuuIDaej~{qaxnosxm*t6nNBvGu=NkU2ux<d&bmC%Rh3n(BW6ZbCbpcl2$GIfY&DKv5Qj#_x;&A#Mj#xjq{_EN(VInx<-EKm#Z*2==xHvEBg|m)&JLHf&}8&v=A*sEzxpBYi-?gPy3~{B@jthKKzSta6Zk~1$kSfu5GfGHLYR1O||?O&@?LYF_8%dL|o=@)#Cw<_<^vwPZGST4B5u8eSBZ}EuMSjw)m3c=feleF0$^u5n#{YlG5YP&npRt?oiAn(}&`P!VHSTK@iNoN8AYK*?|_<6IR*^C~xFVtH|$&*^9AZLPAoZfFRewZpSPCWo(h?*NA4<T@8yuA{`S}=6>#y6OML3tVn9%8kue;q3ETOKg<zVhnjtu3DGf{2+WGQtLDAr*Sm`eHOyYkj|Sbf(S<GnYzH(&+#rgm`#)UH6{REW*7so7-uDBR4>fU0*KZxGPs@9Gnk<HZl2axKq*NlB_@dx=fgSZdnD>QhCNJ1?RE`Ax=W0g~R0v_L8MB<muJuMXjg6*99@yWV$B#u}hCkf|+UxbzLr$+p>Dnxs=k7Dza?U!-zE~oQzFw&@Ml(}Q=^^k@CKKuT0)@rA0~{74MA>Vjo~1$f*2+c-OH4cA437)+@6qFW^%9wAmr~P(0D~?B5PFKe(HXz?Y0FC8fMs4Xut%wk80oPp_s+7{4tYT7u8G2JI_1tznWM8eYin%$y{R0T7m1Vs1~G?agx5rRT|V3`gya|YiKNY3tS{pz^_}4nE7pPK->sG{djzSHZZvhWAsff|K7_l53j6i&-a(W;;}*|Rs;Z9%Ck^i<b%Rcm!5pPglCVC`{Pu#0?BBKvsNb%ZFcdwokCqt<vu!bTqpZtHkEr6#WU8m%Hz187^HK1filD62E%<jM+YDxOa`YC^d)u%uSB0uTBH|Rt3ln^SZD0dUW>2QAh8fjf62y!`U=nTW%`$#47aEbw1P<euLk5dDhJ$2hI1Er*7#_)#4YHChyM&le^=Cy}opx2Oe$$e$t_3Q5WTzwkL{0b`N$u0qTThIEeaflz6A^V-`&ESf1&cO<iKY5xzEJEThf_xoJ|#NXzBvb1oTt`Fg}0VdLx@SSC#d0y2XJU(vjEm$cSzm@B-6*O1DLR^8ZKDzI5b{C^!}<B4d~Iuy-)gcS)DQBCUU77Kh9qKGl>5fS?>`CkTEyj5s)o!B$;yZA)5R$y8f=oe?^s#3x|80rx~`zIp++7U#yYY_=pvcIiy~EWh(T*G^LcU8mc{FW-A*(qCn^HjP=#wUe`K2@i64r;rcbQXFG;v4GYHW-E<CDaVwD~Woxb~-W#)A6Li2a_6H)s@gnqoDf>^G!{d~xm^V{M0DR#VDJFxbk%IDGPvgbPJ4KGY+AVzwTi&>+ATSt4T=U8%gYC(8GsOHdKkHgr`MFaKN-jgxglE^Y%2N3mbQH+KQ1Hi}#oqTaaGu2L?@<;r@t?o2)l0ZxIIgo{n~nMV^N_!eGG7@jI>$9pl8$XH-ZCxU=%fqs^1<gXq4pDnMB=4QF?$_j3;DCx)vSS;y=1;1#y8ZM&E;5|>|h%OYocmN1Mkrsm%FVXv#->rNfh{#ewr`9&@%8cPk=6-CqFLWuW*+pY&*d|yv1&gU&zW2bK_x*M3d$brI%W9p?GWlcl*mP+9X{yB;~>8gBaJSV_KW9I|MVJSPw|)?pr~ztZtjeyZ!eOR$Vz?9bfi$2Ddb+TuXvN9Qy-<z{98$bjWx11Au;)F>QY1Hgy-j7jrkESHXn6wf}shgrJ!Kcmpv~jtqRbm<1mmgCA%HyZunK!O3kTq&%DrDK5CA{-US7HMhIw=PbDWtsWRC=}CRDphN~~pu7RHI0H$z+8cqhUF~l!$AbCyR<_v6RJdOCr7Camm2qNJiYYxnu#6b%7n5s>1zPJ<Yvw!CV)A_$y$26UMlKoIYs&$!MdLgGEB+%DqHii;s)F3p$-4_B_fg99oM)tH6bbl;S)156CD}*r({<wj_$o^@Q1KFeVm*}w?dx0C6>J*TsGL`n?&<C^g*AZQVuaP}CV`5<9<m}53lz_Y<DUp>+^`8Hq0N{AZPcZnmsR7H@Oz)KXgc(B*?EUKmk*pyuK|6=aYI+~9CzruOY39<xkOu4PuffVG29AyN#R#*0NHB(<jCUoKfnUm`ity9S`#%uo__$TRhqD$`GgN<rin_HK|r_Py&BS%UMHQryu84kalvZe8yTaki>>)>;(1IwI$dI%jl2!;nDj8-0*0p?i}-J6a;fw76Z<M}-ndvV3`AFy1CUk@v_T+~+$Cx=_Qv|S+Q{#gF=n*IG236zs8b8E_y@k+)rd6bMnsLgR1sL;ChR))H{y&?fPW)=4Tx^FyiUXul-kQ(Q5s=1mn?iH2JKJjMI4d?5q8LOuLb|v8Vw~NMmMueYgJd-$>s^c7ee`)Mv4qMF!!~zn2+Vx0zOjT=ByQ(Z0PFf@th>7zhtO#a1U!C{Dxu(TYm7-=?0Rz7_ffBj#QuZRtpUQPm7m)Iw%L11xT(_oYV#)l5}OY3Q}=Wa?yK}$b!eV?g!uf^Oz)zJ@-r-4yu=0etZSI8cMl4L`%^2U$4!=X4H3~iS^{49jU(0TQn`=fEM_}a%(!DHJ#hG)V5VY6ciqsmC_sNYxjk)$S=`;DoyxH@octDCC?fyC6<7vs4$dNVjoRVNRUSo$<yM`kXC{gIM~N@j6H}{B#A0pu*`UhaVc0-V<@IO<hyL?=Bn@-Q0>-F3k*6(!D|epYH7Gg0(kZ#p&1r<f8M5&zzgN+e~PM2$i<$9VrJ546qK;3t8{S_GDKO0V*&>7vL4_y7VvJU&ylmW8jj48S_Q8u|8Y^!K-pRvy6$|x9j3xnbG^Ag!LRsiDa?b0-C*|DIrild>S9vN)LId2^kk%_wL%l2qO}<b8AlAgQak;G_Uk&au{%(<s@icZ)!aXemBs2Q7FgPw)ii<&ATnmC)@XnvMMPCv;<%a<yula*s!uH!!rp>9mQ~(sE>Y}^kCA|MK^5l&AZr@B9bV0O_54E5ebISzOu2S8M_s<<GAx{Dc&lGmv{^sxbC4MvBW<x+g}705U6aZHA?%KJ?+R@i!|^@r%W&PYS&FFEZXh+yU{oY}1+zC1s<Z8_`EFsjFF7%^p>I)%e(2b#au>(vxHVcpU<!XgfRh^p@I!Op$oSbjD_vm`GnU<PUEXPWD{+H^1J}vBPY*D`i`6KIPVRfKy7I%~iTsuJjpPl^!{|JgGAn5h=!lTV5E+>0LI(C6BrnRedD`S)rAXlEMzLjwEz8o3mR++dPCOVfLbXga56{?1a)Mn{!U?>z6E2QCeSJ-P`mRrU0kk&X<1Ah1heEC#Ik1#E_aj5#-osrFx*@kqr8{M}v~W_k>eyk6h=GokD2R-0gI^|xdNca`{d~;fbz8*rwl(i4h^!B&ku>PyGsA+!LV+tEYx`EL8xH9y_F199h`1+Is^J})<1q33L)q^rK=~rgYxlt9@vJ+TjJ#Y(!B-?$tifycZKR(LS7MYdv4`18rq*xUS9Y+b9LEwIshepE59~vQ{rFv~K0OSjNL-&SCPfvoMCX!0d&h^z@M&zV3Y<Xfy&Ou!0+D{FpVsEEaV<ZB9yqDLz^ZYX9AYjK0HJoLi-sY-fy6nBgKy2S7BM!$j1-{nO!2i*m+QjZ=*9oG>n^ZbBquWPYEg5q%&k(b8Gr<!`K6dA2f!;(k7N8|+z{)Du7yKPzj(3t<0H}MUc{ek!7|mSNYmCLmMS%Wm4eYRPy^NQh;Np|!?Pk*o@iM=u!4wwWt1=G^k{dhnrVa8qBe<iBigY<q!);=_&2aAioA7x^V_8kG<9t&REqq<Q?p4-A4jfZo!9;-u->k?A2hiA1%Z7CdQn<V<Q4NIcBJO_6xT)ui!N>PbT{BpBjgI^i5AM4NYEVef+_`1Yrsq*#ljVeuqF^7s{aa_;6tT6q{1-Dva2Bj`g?k=Dk}Rfx`MT02ryC~vn*qzIbBm`wD{`EgCS18!F@b%;B2551hqRzKsnROEE428Fjhc{>=xe-wz+gS+H<{08Pn6F(^T<CmY6o1yZeqyZ8p;aEAPHcAY%(qy>0E7yI>P9&=#_!duVe$l*m?IV_J6m=6**MLIPpg73GCAh!m5Cx8Mb*+qiHp97g9z8qkctA+GBswTr{pi;(!*UI!Z##4yuuK7*kIO7~uN%M6`l7`iB1prcywT-ZcnEJ*c0`wYqb5#P9b06$A(^veInxY)YdDiIz#Wx!CxWOhz?G4+KKiMHJDW*!)OuF2(ml8$90{NX#+uhG&d%p8VKGNL1TrI8h|4`BER^E6VnOLO5``&;S+<%u~-!{s2;bQizHixOTIPk9yDVe3mDaI{qPxnx@t4kTp&;7;cR;Kj)lTPnI;6m2nQ20M8o_8ah6z<GnSCEIwLe^boBVVrf95I-wR8sKhJ-SCm`ParS1HpVBG|C0Wmb%aRG%kQjj$MS6TVYoDSq0al%WMOoU7qJOPH9_n;YA@6<CiWt^umKdu{;$R>@!@ifqo0`ndW7&=2wtI|iD2wgSkB5kk7bZ7+uqPzc@@fScUIuDLp+9uNLEN#VE6&1vGMWK0R-9ySqD^;I8xLR!U=6;q+soa!1D{rK?)H|=bZ3-R`|vuyjaJ;BHfq>uQdiW%{xgw7CkxII4YX5V}OLT7(T1RCd1ss<UDx=QkklWMlHgjv`<sRlB0#@DNlxU($f)F7PgU^3pQAyoY8&*mjVM+;#GBu#_DCWlK6cB;thG+Cey{DeeOzPn1=xM6&(dJ;>1~kWxUh6gDvNl=cB5rxYZe|#1;tWElSgVk1To1XWqLO#(64C-rO+5cDyH3f95#26_7H5*9`x;%$*H^Le?04i%Z$y>^v6k-SL=EiYpNh6<68NGF&3qmqQnODa6mAg`aBj%BOsY8P}+Tf|YV9!e8NU$O^EVW701|1DFg}8w@@V;gvo|MvT-~CZJt_GnUz$|4Ew0gW<O_xQWZBm0)97@9jW-d3Uo9l4`LD-=mG(-@OqwRS|NG(8|03`Li?vdCZg44?|;0Xn2*QnXUmnfc%ok1AVaW6eC86!R+-W-nHn~7slvt#Ufiz9wj0$;7ul?0{^;%OF&5j9svM56*2QYK*Ytw;3UAqzV|+G%4{rQyDAr@WiG!F<X?vMc<S!<Zb}-)665PIgWKrV`HfCs<%-n_6kR1-9}jE|7<{dn#SBrrFG<Eko+ABuKjN(Qt$U2Du?;l}_GqalBm#!?RK<~kH_Iy*&>~QKO{A8!S=B!<O4t))bOZMFtG9e|L!=qPi$q16nH6bYAK`X}3_{n47rjT6@|IxL_(yj>xXVHnTH1Q;=uK&!ouI<y#xdzpeia6$+)l{aKFWkA=Q*L;e_4|UevXN+X!M07W6NX6<c7HUPGUavLC1AQpwdeq$}u;zf8tGUlBmDC?5TEC-HxDi2pd4ctgetKtSTq!148sDY5NLWl=|A@e@-wfYmn&AG0d-dB^31u^H;1F`pB;*efD~cB1zYrUbaO~<4w3<FqjTPo6(~kq93*IB+Y=NKQsoJP^d>up8)6G9{eN6Gp^_YxeY<LJVmvsvHaFw034<atl-oT2^}C!%$6py7saDg6mc2cyMUA$k+RB1dQJw*0I*+QhO)vI*#Xf^(|%+UuiwM4zLC_?W`u?X;WZu=Q{m4f!r+6%`rv_aLzpr}tO;9cr^Zn-)`-KDXyvT+am0-Qyju~y)@lrepkS!y4aIaOc0j+qO^-3kR`9w<NWer42u}om*DjnQ@$<WA0M5C~4_9(kLk=9r*;ca23O2X$_=}KoGrB@T3W0Rkb>|y?$8)fpb;jWvI0X+(WOtDL3!s-EC&weyGqI{mJoSbN$u4Ch<IlilkN{<5Il}`-dr6YzE`buno_Hng>qQ5c3lJSbO6pNxvY922!vxVGjbDc%6NB*KZyMq2x&cmo{@W1sh>1r!W(WWLt)Rx1&LzWH3$Oy=2pM3x!KP&Ux|)Um;;dZ(jEcFNK`MC&Xb+%4npV)toQ_cuoZ)lT`>s?J$O4^tjZiO0puFsbI)iaYGPcP<BOolynE9CzjyJp!M-pKh`P_5$33U+tNJ4Y8irU}MKLH3nxC6cqfH`tTCA$EZ7sVV%%6)O*-7aE}8+Pb-uj%fMO=5iL+JKW-LdA!L?`a5=L!1>}FCYaN6j?e$%ZpH>tY`Az2~20L#$#8gq<0~$6m<mdFEa=5P@SW<Q|o#0CyqDZC<#<a2$)?-L(M@6gHq+J)-|uOafEq;i^hc*f1DXZE&Su}d&#$vQiH)4^Q+=^KA(gH(Tx{-u&4ta^Y#8iB0d-TA%tBomp@#(zIe!gnb`g@COA8e@FGkeC8Dyv`i{B^NyGBg3Zy{uGs?eMb21d>=#WREr!qUv-{3n8t`Z{D-~d?rd&^o!v7lHQ?L>$^ER?mNcc>lB54Ix*9a#f`54rm&qN%c}@w@7bc$gL!soo%BvDwGeITrO1=M;yt%3r`h6vBr?WCO^pzGVlOJEJ<}j2i?{k>jh-<jMnrRGx+Z$etPd9(|OqQ-DeSD$5uNk@!_9cy3$4-u!3B(Hg6zTOT}i@iodwbbQOe#;Q`~tg6A)0Weh*A@kCWi0hkW{Od7oRs>Wfu{Y3IiHx<Y#s~a<ge<aa-q6>s1|aBf&^R*@17bz^pQ{+ze!0L3JeR`B22-7z6u<r}FH5MIzl*Xh(G+#t(|ou8H3}%?(pIPA*NjuB3Dnbfz}U17eC=V9CC89TZ+i&wJh?s}_<XGnK!$Z_q_VExmw1YNLkxrL(hK|y2m6#AG&o6r@##W1@9UU@x!H?hVaYtvX70wWhgn^ar9bq<rRAdLHVPU%2)`+7F#JToU`;$~8P@W!_)-{vhHQxqpQe=(<rXqbakA)4onhKO$NGNv>rrs;l3=h?{5tB+O*FIwS1=OOiXqNz7w%U^$t)0i&BEZoOfkYHJ|dS?u$=LGn1LHG`VJl^8oP%|1c`*3aM~`pgtNdqwPoH1kjaLs88CIqFovONiu$imuENG){TGJ{zt1W-wz^g3jSvE?6^;aXXz@UpeLGbhPBJt0CyK*+{7T<x5Yz^-;Jxm9noaNt3&kJLpvYLmLi_`1Qay?vdCLibGZMv|ywcn&BXiW?6e#87w<C83UWdD5AYnX8JDsPY*o{T{NwtsS6jD|Vv$kw-oCbHN`BaQLQoY=lXemWpq6p(An5^{QViGWK_x<$DNEeQHSAK{@Q+<Kuu;#vT6blK;JPo0}!!ECD4y^egQ=DMsB&C%H#r$_)UL2P&6J2^8;$u*Ph9eus<E|D5ogrBC)L5-Y?E5HBt#{IZC%nM0&mvvR(vSCefk*+19CA7;L+mDMrP;(mjVj>Mwiw@iC)1T7eBU)p<L6qB6mm__nah+z7C7;_crh}^e~-3+3iLl?r>m}cfmP3w?De7<G2c_)1PQ&m@C{JX!ADT}PU$_ma`&7vaRWy<AZo7<51#(MQI!aoSV2Zy`yqnJE4czn-NR}ZT|7|sNTY=ts0ySa!!FKy!cwcnYvT*0@6!82vXyURSU&UeDP~<vO^YPk30vg(B=119+KV6XT7SgZ_n_URuPv0+6_ZH2D(qF|+3h0<>;s_j=EoFc^11#7lUh18p6xaE-TypT->tx-i6mzx2PSug8siE@^GgV&`<nt>9D4U|9S**Q9&ruK-Ay2v>Td|YCw3h9N`WFC{@UN!-m;|uPNt#&Ihpbp;_y<+b~CCo$ujpviT55F9PvA=%si4;yCza5Y5UkAK}Uu#KSnL7gwHNCQR<TdBJ-a*RA!lnqZ<iJKbIiUGV~4#?t$=FRS(EX87(*zXqF3N(%IOBz<%OKCxt?WhH8hZl~gQF4>AM;kzElLCX>d)z|zM<>uR5~L=NvP`tZ9JjWP3Tvp_ARJn{zUAtO9$C2o;uqL~+?YrEB;3@+j}$pK33{YogsLX@}7=<ZP_EIc-DjM<xpa99rg2Elt32*>d-ft!2Z2LSv~mJ+hH`Hs$wL@@s1<<eQJaDKXGOr8Q?s3iDMQ3lR~!{bh1$5_e#IJGwU!LOJH801qbQAObjg;E<}u9y!_Hk5&e0k>$lq9K4_*`1MtP1Vdo1dTWJQH~qM2s^{~<L=6zM%;HGl$~!2{VQ;&d8=$281zZ3bRpno?#&O~=}dk<L5cx2<GI1;H}tcD_84m(X6-x0v4A9Fku9IbiX$|X6nL%a_?AvZ=eZJfvd#^bJ@#(M8vlDE=<6F9S(ym?F_w27O2kp)p{Y3mu$2|2!mhsbxXQID)A3kueUxTcwz21PDk%AOs*eIkd5l`0vH`tfjI(UnfRH5}5TV%EFU<ZK$_NP#4yJnY4VPT(WF1RVSm#shH)RC0U){nq8sq??o<oS&W2pyLvByqA0Gxk)_9QHMEF1EGnHhQqNy(t)&(FW*U;uCpnRpTbVEKWMJSP!((_WXpTCBnlT-pWkcKl7F1{y>)%;5t?4+GEEANx86JY?R-^(I_FG0ruM*k#Jlg+GlVVcj#oHR&C37h*!tQqMK7*22e}i*F+j9#A-n3%tV}Qnu(bmRKRkXJ?5iy+sJDWQOuLixHTFEf&MCPzyG&qTz}@>yOL_jAiMBNA1bZK~FUy<ZoUEauNB99*{Kz*2rjXWrucb?zdB!{`Y)ZFCu95AqBdsnlzBpHi6XwE=V(EOi?xcGBWnR@KV;TvudtB|7odl3r6L@V8J?Q1F3>nW3YTDC<fE#a}Y@k7FLM^AS$mKwDjB)UqW5y-r|Ex0lWYbtN%6Dl22J>)XN0tgK43iRW5aRJ}=2r<rPppm=|CMPgvZqu3zbH;8QwJgW-XBRNsrq#vA8@vxY!|=!fnxx|28XwMWlM5+BLhH2xOzcN50#lY@}Z4xF8E!kgFqa1RWYI$Cv~MQ))NtX^$Yx{{KH@T*8a#)ml&SDZsF;W?xr1nmzQ6ZoAyX1$wmA&W{j+g*54FETU#A<^>2F$KXENPh_UlIANCW+Hi~DN!IsRK?)bfGQ5UDE^z{`Y!AfF|l=6D;hvDqg`nmgD_@U$PY$5s_}XgtD`QvbDQ|}r-YL~?5~6>;<1AX5Y=+!(=-Ca7y-ihxo(LVNrm?(Md5HSyK{QSF*}*M6v#xAHr6;(i<dume__^S{c>g$JW!=N+^okUX;2u7%-U579yImvJr4QfK6Z3&9=YjM9O*74&jUJm#K0g@tE*CGj2HZt7xD2)3Y3CSH{WDk2a(B!enw*kpl<pvEI5o1(g%Q!7qpbD*<l6(n(+|2(?5v>Yk5@Ln=Zj`hm#!0#Z@=j#rS%K)xC=N`8P^1+!>k`ra9(HkwVk`#@0Ep5=D-pE4#Jq_(dB+Q>3oKmjDO=Fk_YjfOtYd2cX6STh`{@hAkId5{9Sz;qQ=#4*-6gwfb~MUfQv7*@tN+2*rA7dO{&|oO_r}P}V2VJ;QJ#Rj)D$wME+sYrawfn^~&HuK3BQ)7M&rl6ykQnogC3FcF@|85(SEVGx=|79-(U#w(owYxjr=L+x^zhWYo*efPxavHO04r>0>sCcDiBMlrnWjO*2GIcd0)tPUwYZMKE9!g-=^%Pj#s6^Ra1Kp;HM7a^_IRLVAJQJ3E&pAyCTo51>;Vnffq289xjZ3U{O(;=iNL*)?e!`pIVt&O-5yDaBACodGEy>iNoVkUM(3|lI<bWL-L#jQPc?VOj*+A~8{p_gH(6)d5q`r8$cVZ!6B$B!fp%qyRzM`W~DZA66<l2gE`m54FzfD_sRCmxJM_`AVWivv^LC^VBE>3Jgf19P(Cd(Du1jF8?i1LgFZrIrg)VRu%Lau^O&P;C*HQx*Km*sadmAwsYSnLja+3<5MxZUR;-fbEf;kRWjblE~8IqXgc;96FQQn-Vg&&(VfNLY@;)(E~!RkTlfQc|6W3>WhsZQ)n2}8ky4+JpOD>awx)${;6JVBexN=A`G@lRh%1Sp4^lv=C2<^G?BG-Tmf>ug%rU1soS-q=<<RX58+zSC*YOY$TzztvyVMi9)p3OQCG0ssCLwiDH02gdp%!B$I-85updkbgD9)#wAZ26as_^tE%%hazKqBTze^7z*%JEhb{dy6Sk`c4GBHcs|0RVpV0QT79tzeI82D?w@GDr4{DhelU>;2wUmD3|^E=9AfGnr3_6fDDYLl*B34M8kf=WCT9UBj9JgPSb13-3uuM%ZORnC*)7_~eZY9vV>`@N%D`pz}J@bj)@8`V%;!a1_RfuX+$wl`1@00*<i%=twA)52pUDL-Z@>AqQ6kbXY>3wT{NI3mSC63tPZWB|5SwNVEZcUrX)H%yZiOy3I}2o&y&swUPwr7|?cG@?`BILd<OS*hgBSr4+blj18YF;CDp<@oBhn~wbH>D~`%^}y{6`fB6b^mUti5m%`g9cj4T0sBOe;QZlrHr6@c`#5v<uFgil(*t5U`3<q+*2*@-VgQg;f*NfAZhEFr<M!PSA}~_8*^tv)lY+uY-1)u8I6`@+&QxxHEH^DwGdm2$$z*mNHa`3sHkyFF_yw<ZvE{s66n*C<2FB`|sJ`Wed=G{ioLyAAm*@U^*)M1JlkRMVO0D-Xo&gP{Mm17c{iYd&ZTYppJ@cS(&G1s+IClVYUUyn(1S%|qWXK+&#F{A*!+~)QPB}<}-wGw}HJDLiFXd@#logCtetql(SV0hphKaZrWkJj#!RIw7gaj~UZ!!B8%Zn6cRjZF)tdRT8l{AG?uuV_+J25Ej!fS{&eLc<wNGf+sOrY8l8BovkB>F=x{PD-0A<d3-PGpca(=Uar>yrYHkLM+pTCHxTNM<SR-OCcf6DKYUa<B<SLfK2MR(mD33052#wg2|_s>tLab=ey_Ra{2|)sj=%qysa2TS-#FVN;5W2FN2ramK0!9f-5KZ!6SjGZB7_77>1AHr%>+Me3gzTq)2-(oLGvf)n#k?50Q!QEXJOC)8nFo|cY!?x&R+6B+6*_CjrvR}9zwv-NGlUd2aM?Vsq08|FJ!Bte690sRfrwX2d;S}otE@*WJrAw<XRQU~cpeQ*HQxbNhU(~)FGt;cv|(C>N8=X*~iTfCXErvFzQyeyJ`4S#y(B74q}wkCNV>60=vc_mpdnWuDfKFYEyCP7Nv=@ufAf4D->+{2Y*_64d-1u^q~c|@yn{9!D?4wiD3>Ma&~;#5n+c(0WgMI~L}hU<26=ne9J$c)R;f}R`OqRi=fKxLzO%TN52Q%lA15}IS|<%FGp4+>KtV4)(80@nmwfC8H3G$}y95*2l#M2ex>hV@A?Rn><=)E|=y2J-cM%+yf)!gEgw+IdWN3jrAAvVJq9lqsc@BBR{d)+1kQ{$EivZPS6e0%Zbe0_q7Hgov7^1z>g%IZ3~`(MKoM8wiAP7YY$kv|L5X6Ot59X08jPs%Ej7i_1w!Ml@Fgo)(sjWvWc-2Z@%>Wjvn}*U{v8!VBBD{eUH(F|DI%+5rs&X~dz~*jU}-)zKh9B18f0VS|GQ4<R@@IyO8wd~oX*0h|_;bgQ0px*{-ec?dB;!vJ7n(p=Rd207D{$i%3RrsK5zV04-uOaL4vtY*fhH&N5-zpBugc%19y`Df7DibQ2HP$F38^?fsc`nL%1P5ApDv*vEzDXU<?W_*1DCey8UDD)FwY(oeWtT469GjfeI(TMZWl^J21>*M2N#Ift0ro@OwBO(M^LMljCC_@FCb$LV&vfaAV&*^O7W}7v;CLmVf)RULR*OobJdgGlIXW{lbZ(G+R)?w$bb(GKFot2Z7lhP<zFr10Ck#@pH5<`ueCTX`>A`wdwOQAX$Ou&t%3=<_zQa()VYU%+9B|O*FKqN34c|MFxuv`<nG69psBntDCXd#JAa)lE($N+9Qa-MUmQ%3NC#nI`&;m`qc?7$T^xBx^4$3}*$b8zDs5~Ro!GUy-$2`Rh)zZ0V(CXNvVeCUv9aVIG0L>~~B4<#SEd7KDWU9ql2NF!vhf%LIRpNsUFI$9weT1#1eUI)`fQEoEqOft5f>O|g~+)_&Ux%na4=t$8Zl}M#Dks_M>BJE!+Q*;|a2B?m&>SKcMX?G*++X`8A4pI5Nj3ly`P2_vhs;d#Ddpc2@97vHH+-HV4Pv=^f^eCJhfegBOK1?Kp!F7pP`=6{DRj^Tp<eRkxSzYMm<djJ(W>TreOg>WBMr$=apaPb)1k0d-s`R=<X>yrlK;Yx5SR4Zai8>OKP%luyh3CDbv=0`T;K7G)C#i(7u&}&^$VdB-t=5N@(ozDu@!q^mv^d`hOIfHo;msY_?#)=uTgDQ!5u_K0@pCfPrK3<}J{b=qC5ll9zxJJXaQC`guZETPP@(T;WF)V$-Dd0<j0-i{%Y>}YxUd(xha$$qU^YP)eYLTsGnBVCc0YT1HK(W9wy;FiZe0Uo?qWn$A&N7YA7<<ZYBC%{dtrCnT<G4}uWRF)z1IGXS+kwiw)^XLqsw8f;Tu+bWI`X-gBcl+^D!1<<32J$V6q5#-{ZnT!?)?~DW9mIQf?LQwrh;97JJFmLoqtrt{qz_@-1X5LaOD-!aMsiaa%vnV9vk8sHEgp;r5!QkMLKaLk#A@r@8{;N^}?JRegmF#^>f|Oe4R0bl`)W$Bjh}a~w8fuN5DS-ckG8zI^Mv)8VwJ&dSR9j!>g5vl`fmN`%@*`3b5|SSK<#7#s+rXJ6ZW-^&epEFtE%=0NRju7i=xnNQ`3+g^il-{v*fdV#jJ7-q626DAA}Bc=`JKVxj%FPSHw12MQ=b=n5mXxlDEa?IDgq((=wZ7jsY(mFbHtN-oE_uW>i6<?};{Hx8{j=Mcw3tsZubLC?z&XvS;wc<EBRnC1XGlI}*JHO=>R~2Ptsevj;4P>n}P_^zI|I?O`8Dtdf6y|z&!sgo=x_9<fz$-GVRk!Dr579}}&~6Sow0>h_)3SY$)~!#kTjRp6aeYYCpAScjNQgQ%WEiFFS=3cg*Od*VN{U44$(9fkDl8sueO)9eo72_rEJtNBtYW2HX&(y|8Bgd#S+ETr<_i=jp(*1*c_W;Wm{P@EP#_RU3D9LT&+<*T-%_N=2s)RYw&fbe{q9F0S+E`up@J!f7H3WW)^xY7aFi)FjPNI-lM|7V))<{P*RAejZgf^F1#C~<W7qshL@1a9Kmi5`QfSL3Tkbt0d?IhW?b;PY(B797<9frp=<c({WyG{F*S>G{Ek~pAVcKthafF~$GHWpvqC`qGoMR+Llw?RG*a&uws7ze0rDAe5>3|YUJ^S&?2qC=i5NsLCWiBq$^VecaMwLn>m5ank6)jelS+G)x2+dMSt~6hSexw$R^5|ZUIkYaK#brgsx=gGVjLMjpXfQRkEJ`Z<T~e`DR2Y>Rm8&$Ok}KE6J-sNo$QLV^SCN=-S6*Ptmz=HCw@W2eRMfj7k$k3+5!-H>u|AEhl?k=aXEcpkhmqx(##&U<>mz59AP|Uw3>O&`nS9zl6G;Vx4RULyjD6eJOdP|E7|Zr)pATor{yG#-$uzY%4fko1(ZXc%zSyx|q=-Z=PO^Hf^y=-$Ej3T&fBNp8J9J-$Zr%53bl(|cH~2hRbdYr~y^&cj)yJTem_LTh%zkr~MKYM(H|;pw(d5_Dy8zSs?v2&4u9jpd(;go#dsE1oY8*Pd>%_4>YCXQDySi!lCgVBlvGY8i>$8>Wo!2@8g9EvDVtw3<#Wie&(}`?m{`^hn8FGG;y<dJ+7rV33+k=kbF#cNBz!EuGa$0z?#N^L5e~aY4IQ9Cz{#(Ydbx+V6x9-~(j8n)_m&5)W$EXIA|Eut=@^ZA5H2L@?i~sJtP}?@v(SBEI=!_$`=B?9<&&p-^&$iuy-Wfsv8t9ZU0xisKo1ug6-$Cc`LDt`Y-soVAzv~>r*qY8``1Ae9&Ak8awP$vB{E2DJ1UVqK{eFlHj13GC9!6+<Tz>!EckO<!HO7Yf9HBaN{#S)+@vifJu$QB+b3@*A^f`Plo%b~a5rwpgHJ}4xdJgC@xz-&66tKae@z88KIBYmJu9DH^uiCts*LUH%#;tIpzXzYX_p#xsi;*96hOzm5Yya)`@067r<c;%oeJ;J?$^N$Kv}F~#i6wCjF9}`KQ9iyBrgs!DImQ7Q9UdN2b9kLJ9UM5Ai-d;_0yG>Q9S;<}D%V8J>0Ts|*M-P5<&+nOVMdph>AFl#)N-k)O&83?T^H4!=~n%>3T7#Yjz$QMX~V;`p##Upi0Ocihf4+ot_C^-%gW`#KrSMhd)5%6)Za05?G@7@<f$<I=CQSN&T;!)*x)Anwp>U$W-(H)RjCr95&|upH@`rks%nI@qyz;e^D?=*r##p;*zPnTiK21njM|{R*(xIY5~31>F%*lsY}1jWrVv|LCl(hX*a#0uiTKr1R#K%>9DusWR$`k&r5bQaT~wRcsDZE)VNCNvLRNM0-l|;}2z7BHP>MhxB^MFsqYZ$NBuJuAAlXFOMAJxjLQn|1sFbK&Dk2{Jm$<L)QZXPJ^LE+)wOtISUp~qziO5Ll0;d)~*ZH<U&uyb-{&rE@icOchDaQ)7K5c7uZ_rzRYQwIuP$-6NBaD@(0wq~=ea+v!619l+TU1wWJt_zlx^LM3%^pm~nb!<T<uWMNKIWiG7|Z3tWlWTW+Nh$VBC{q}sG}kzLgB~&!3hzh@PMED-CbKPtS~hT-r#<mN366q8#XHfpaa7|02~;R2m~^DNE}T=QTYLSFQ=bk!`>yh-6b@)Xt7CJO<f+g!#gm;@ON4ocLx>qKIh1aZ)*Ej;(3l(^_GWed@9h;glkMn-jPP}b_%ahL3~Rj?^2kHc4bO2eGWp1W5wBO-+_6XX8R1QAd!08^f!X6(W<mbB)4grPkW1{e*v|KS9abVe8bGmVJ;4YnhWb{e2(KB*XZ3XD|g=J=6amNS@R63+`0g|a=Mtx{y#0Y)j7|AZL0#td3zWQjzV3i9E9_!{JC1+4hc9`H$Z`-2Z-i-L_dne(r<dEE%Q5)JjxYN6TE@<nI7Rxu3)ib{F9z!L)x`fI#9;no@}_mwLAl~Cy0Y?0}@X}R2K~eju;1VSJ9Y)f-5Vbfl`86MI0p(n@VhZ&|=!0vZb(HU_0y5P*DhWL!5Qdd0@T>GOiY1v8O+U`#mYBRaSpbE<MaWk}a583aLKjGdc2(^QqIPS+`_fiCaBg8*u+++ORB%p#j{5fvwdI?~;rJrh{^m#ob34Ye=Z8NmEyep*HS#?RwS@OlD%Y@|lLL92MuLa4WP8yBcrWgJ5h4RN0W4-*FO(r+a9}gjX2M(UVRIk|8x!!-yL!htP#hQ#MO`@K{SHioKEq(9t@!=8kRosa=q|5kIzxAaR@Gdn_=%aj*ndHLZ+ZN=lOn`dI6jEp<yyF=Rg!j|S{bAq7PSQ0j{F)T0$X7M!w#ktE=N%u(K_P7voEX<(iEivlq)kzs?7lfWw-RC<GCGr$q!G>A9G!!r|CFC|H_n^gN@Gjp9ULNvPvgua~#LM?#gZ`W~GISnt8Wj_;l5X`b6XSzE)dZF4MZkp5^WqO3tq1#s-hjcP$oi$09wC~c%7#|)Dwd^2<vV@qBgmwS=V&?pD^h~6CDdI+kzc55McqrDKWYACWSXZoYfffVC<0FsHG8u68SURcGEZC}aOyU?4jJ<NOc>J?Hn}+1!bLq;x7<0(=xEV%VMB=Bo#w60za?@ql(e5LJ=F@G-EK=*%&mHx>FUbNq=o!W664SVaDICHa1V2FJFehz1vLsqAB`w9%?O<)WD$kBnr$@?3{OJeExlc!fMY{<_<CT5^>4@wmey9PihsG6>(<GRqQDniBlFB55n(%6R&L}T*BNSVr?vD1WT-1>SnIB313z{H=*{F|dk-m8|ggmhal~muCTyZe2aGKY$hiMDSQgi|#Y-xpT050=ua<D=;^SL;nH+2xmLq(hMel~uZgcCJcjqh=G4~h?N@5D>L%x9mdlxLo#;Z!%bOAErL;4|#8Q#`oZ!Lo$kVZ`gC$vH<@*vA0?9?};fb2k<$ikyE;0k+p7gMG<`m-SP>4cNB6*p=L`g4@$Sw{RF8ZXnvakgX{PP=|Y~-i+*%a1RuGNGAV1WfzQ$o4VJ0g-@UGOxx6u5>LBbtgJw2c?X-e4~l^e^+EKZ+5kq;dz;5TY%r-u<0Pkn3TrP93lIr4AOtUe*2PCw3`Ru&jI0F)$E?AdFfn2&5rQI5hv-fnqNKArL>!`o50+mCwIFl9EzXO^n;pX{V4?&Sp(hH1X7XV&3GThE{+#Gg>+h4W8FB|pvPRKrNO5$;m<C1lfYBl87?ldx22(oaq^B73_;fF$Dc*&i?0<)kd3wAWi#^_eC3*Va5)BDY$`ye#QP6ZM30+!Lh63!@%@VX`%N{Eam)i!EM7IuM<R~zmAL;^<xQ#<Ykb54?FlOl)BZ0^<-O!i@KbH{0bT@6|<!&)SyULbx8D-f#U>hx0c4+{9SZJ!{dK?z?2PdYoP@7ua&q|;N@)6k_1m~#UOGS9*Bq&!b)fl>$-@eEA%KqA*Y4DG)y|jZ2XXrr!OCKSAvZB-yyAdAH;mj462-f+1L^6k8QZ7fiXntxk3}if{vz?$E`L!o#9NyD{xDp`EQXUA5g+spxNt&%zS3H8@P2KKW<l%gt{sEzDA4E<4{D9KL32;?Ij=WYy24+z&`xa;C+=LJ3O3qv1TDI^#@5*7Nz{8`^fImn4W&Zmp<{s<QJBI%tVN!e78ahztACdg+8oE_#O703*H%>?m2E&7*?`*K0^>k|Vn7SJR!>Ld{gOpKY^JcrjS1y848Ra*#*QsJCSDD%N*yvB%et?Fwdf3Ym&XU(J$Lg)Tl)auUH4!aFNfR6`yPJg1h9-MZJj7yQdS&u0J4cp+t_fYW%MSu)<Be~K18hJXy_2d_0Xa<L3Z@qF{N5e!LK;>dt(JxN8kYMd55Q$l`_%BLmnMEj|6Hj&&mha0lMXMc4mC$zKnVC2r7B(T(~V_0|3O&A-F^J~!V&NIDQyCgdN~Uy6ym!rLM3f=xzw*f&ew}{mRA*Mr#s(#2p54~xJp^7)6*ZE=CmS6ySxbG0FZ?BtMsNA_NbvScEl8Q+JTEzl5#TA#%4zG({+b-FK9E94cUX@OOU&KF%nDfIwd@^Kd2sS3*bKt2I?zG&~3|~nhgtCwA|UZe9uugogNgTR!<l$1;Y)@p=H+i$n3CAADy9HRG&K1@<4WXj3nxiq*7!cy4D^0HLgrN(kqiJYi@aK)zp<UO1$-2SiVpxRCx|?^U_0c#Y|wmc#ccYP@&d4_%ajeTmv7%ZJ(e)c4MbeMe$+#AzkIT@nf^<$rwe773Qa_YSD^P5mSO^oEi3ov1E0^=nbGDuz`n2{sf9V{`vul;8w<MbAi)&SX=ZhMwCc27RO0k)T5vq*>I9y<eN#h;8W319%tz=$O4RVjxiikc9a6GbN7bMNP%W0S3dMN8iR5a8$6zc%8xNF-kuwo>p!EkfY>Z7`4&*#HJ|-cKt`kHaA+P;rAJ^+T9aS^z6)jIhXe!&WL|;%Px&4qQ{lx@Mu7R`fT*yoAx^Bqd4ISu9!`@tQRuV)`bKT1-@%7T7ukh29ph*BwqBkt4Um+5r22AE8J6q`BujIsvLl0EP8Or1u5#QJED3VpYDpIE{Z+NF$ZuTUD6UKU&Udb<#u#GU6Agnxy1Z7I9*DL(rS`8<1UnZwvbvR)1!?M|J8vnh&2t+CI;nVf=~Tw#z3@KKWLPPz@K}I@fAMlx3ADBp{%-*>itSOyh2+TS?d-_PVp#MA*H*?8_1f-#V(%3fkfOv~2di0`DvmyUIq7&}Iz=~y|JwyA0|rnXpd$r^VhiMa?0x^M`g8cciWp8aG3<2Lgh!oVdE;SZ0}b9YDR?DNAzH@Nk8R@dMU!yVVX!>I8~T^*JkHbLcGe2vS~dj{tITSS#&K|Y>N=!-Wy;X$LyMht;ccq<SZe152GJ^=vgm_RS@gRt5IK2|vI1UgeFwA+XSO<Mi^-a{k!zfho@~6!`f!>Uoy>}NELm9t;DvF@ErV54QBJmcAdGMW{GTHpk|3ZYOHTereM2YZ&Lt7!zgELEMHv5NBj$W&%n=D9zXotq&8a677fN=-2+-lMLdwC6tTbYt5jcfnW{zj?-gs#+2;nV(RmJdN!Qsv$%ZeEQE{+b8)Jl`WX}+YjjN{$2k(DHT?h+)_`5X&^xq0fN^>|H+@vLicv}nE*;eTR8!ui2X-@#4|2uu=N9+jE?-(DNcmn?{)VKUa@ilh;nqguY-_NtVYM4@!t&;$T5u#&dCuTAemdEV0I2hbexK~o_^%5e?&{_~tqds4~7ewZLoF{32t|EmPZvwruZP=lhhZln{ppP+>bM0cTVL7D-W+_>FiPKeR2-@HJ-&H`JBi>1AhzTgBZ0i=5v;3DaAp(Wuqgqfi&8Z_7jK2htdk`z@ABV1(>8Ir1%kFu*$A_OcpvyByqs-&ojNoK6i1ugDD)st?~K5i&jO@Blh?1l!554zIAYR;zWQBXr7mMYFjg1%;g92P1?8K0jY1<cOBp=^=h*jFa+r<4+rF!iMqbrQY${gUPJi<17txvSl*prZqE9GMJIksz}ZP-jz84oUn9Y#fr<5fTnbghYPbkc45bYC{sy5Xs)RiDZ<CWJXjSlt@B@iDcd)Ba5LwxfNkh)FqK5llmiP3^?jA@uUi8C0xOdCkx4chWQa&oll+FeKDGymo?nCt2!=}Q~496eep@Z2b|Zhp(;k(Bas*SC%MObLK}?7g$^H*I!W;mz<Qa{GSxTK`CQa^GV}rLL-~dp7W+|5yTm@6w%>DkLf>CSG?XFT$QF#`Mq)%}ZlpquxiN20^RIu(!Y~+YqkTV9sA3sbmY1{|Lp6CQFPyS1$&als<_3#21Ql6K;{-eut?yzt8ym}x+8p?B{O8jF1C>-7idno*>rNRgOG|MB{5djGn|@15^8Arh5e2`g`mt){ld;3XEynT+`+I#WL3^=*(j%$2SU;1dnnU~}P#_C=a3*v;^tiCs&&9gu$b3TA5C7h_`a2cXdj$`(MXdhFP_uDOt~J7mKhWwlemGHB6ysY#xXOEvA93IA^%x3HEqK)6K(FKB33u6+t-H<W2rb45lz{pQdbMi(9KI}Eh^l7ff|~3)7mdfhwph?uH(qhB*Ki9}Bo<ffD2mCl>Hsh}e{78TpnyGk4%rk|n|<z@ch|v%Wz(bT4(O%OJ#j>6>ugcPGWYxkb_SYrphVGh=!#7}A1l)_B+%HufMCN?{>&o5e4P~#l|+?8>}nQD$~G?%%;B~WgeT-1APAIhgI$J$IpaB+;G>J$6x6Cue`9>25FwKoKQegQ;esg2%Ek1>CQ?q;Hob1gc#}YS$T3e7<DRn-1DQe&8e#6r&8}u)+kL}8^N(#+;gYfo=~yoMWZ20=X5V2?z4CPA|IgNdlrI@jY#E?NncjZOOe8DE1LaO0(1%u{gNP)mMCCNrqi}2Fk)^rJbT@UG+vThbMo4PSf$%YXtTDrwTJghWq!RWHfnMC()7+{6$?X};p-I8gomweW$18{c#Dk}nQ=VF*IlZdhmcpUPM7U$y5`>HXi6W_pmApA?lZ!`VpQa@rvH<+u@Oh-!_CyxRZRjj9^P)5E%KL*Sc%fH|*|Ojkw0#Sj)dYD#+w!7kNWZto+uzhD<|=IPGfxj_Y1$`Qk(zEP_Rb5gh0D|Uey+K97FCgzswsTP$H|K-*Sv-I$<dBPv&iETKb5SALEnVpm@6drlXnao7i$kP?88R*9`vo1u)wUSfd<qY%1xx?2>WeLhC%U?Lxc1<F;*yJ?!!vnJ`6V1-b7JxUnxxxYpM&ICS!c)(}(+(RS&Hm3Df|LUV#QiFG7y9yD&^_(G?4RW?b62+XEMP1OK7R2GzyHI4b|Z`QO}~SdZlAdBIPWcyE{2jHlvgAu~mB{k@1$Q4K@6<(v5mVsi+Hwf1U@dLK|ba7)-k!Jv1x+=OT4oAI|5onap1CEj(^VMgFh?>u6H<YyX?WOC%UHaTSEUB*+e0Sb;^DM{*1m`rx=?h}agr#6He#Y+n$oVj#ABYh7qE$To|bh3`!KpSwoU?ZNu`jMx0tH(+8#*`C-^>$wNePNS>%#E(iGxrg<PR-Wr)&4(x+QUcjRkNa-W1!==*Wy%QNBox3(SkjS=bq#l=T{55pKnA-#iv>ELJ0A>qC^fC1T^NG;occ>LxJLiZo?b}R7RXILZI(qxvm)LfU$)=+pJS+K2fcQC*j%lM)jY@s$v%%NXirgB_s9Y6f%U`S+O#lMk>7;X_6zk*|Q$R1dH|Z<p&PM1gZc<E<l6d*7#lp1^&D@VccYOG*%@(s!jA?RL>XP1ZPBT$1y~vd4=tetcb5y$=svg@8k;<0~DvbOayzigkIleEQ4qD=aw3Z$1|)mLL$-R1;p1VLYGX$EiB8$hL*uR4!_$mdLcJC8%5k<@F)>{sPis5k<v!Djtl}O*I@0IV}JqMURtQWSV@`1es`jxUnjqc<Q{zIauE85fZ2^?q8#ag!6K?3LpLl#HUFq!J4lRXp2bwh92a@nRpKc@#w7}BpnO^cNZTVp?bk>~Cqc!)6*xR@larz|=zrK5NN2R^W`LL@szZ;a&1`K2_JJP?6wVK1ihi2{LEPii26RBYnVjY<@kSEVFs9&Y0^<Bncn2`XTS1N<CDQ%&=mO~(H)hBlvxh_GM2*z)V8e(N4i|j?qF0P5Ex~ZGrOYlv)Al2*<T}PLRyV@XQ0$<=Q8KsaTj3re=ZpZQ==c5ih|ua6F_UEf_<n+QMm^L{Xr4cis?U)`^s=v4`L-*<##IB52gxX&gN07}oTf`uQdCqilpG;RtzyE$LihCU4tv;R+44ZwdN_==etMCQ!7pg6Lu8^M++PNMSsk|HeG-O~xRu;mQ8L80iXYc(M72|zAT8l4#}*YMwY$VEFor0=G9Nm5Iut=j=@=B{Pz>Or)QYhh*4dRS2zyXHV7TCc(9e2wn9rYBfUqLlddtSd^7*miExQ921mt)~P9gzTZtBcs^;q-kN+RialvMgnjbb%SFJYr4|5y1SAFPYBb+9&)(AumAqJ+F>$@On{8jJ&Qjc5i#1;t2y5k10!F1+C<_K_g_t&1<bRkmU9Is``~ZeZ~(k65pyCPX?0bumqahmzOTE5YX?Fs6|cvshNqjAo8ZS!sFy#h1E7XMD^^1unzZ<Zgx`LE%oJ!Ldoe)=@7^Y$W73*Nm>ARMuD%uEb7({0l3<sA-Mfyyj(^bjE4&U?To0K2J)J`rAJvMSunm;VO|A9s0-HU2Z|S-VbN!hX%KILG7|q&8fIL;<d`aO)u@28CKyf1rTzOUB*!Q-Wj5T5+U)0LlPfvsgPFQ_aK`WywN)trZbk+2`_9+?>v3DwQFa?>r8#g2{}ajKfdfw%*j}P#;5p!@Fm#~4(wY%qp8?zov$F^9>;qpMQ=jrft(PSJ|R%oypm#nMYF*G?wRi%?jFromQ&^l@%ezGB=ZcvT)eGbOT_D&#3&OJ9EgED>I}$Z{RO4VnJowF4h)39rx2Q@u23gQ=mvyS0`{&1gdp$jg<jRYjdRNswtqPLn-n!58>Q$k((1B|Ica}|t8tH!iv%R%S1>C=^EI;eDkVbj!q6oGsdi_;iwXb&vw^|jvJH5bk#I`ivRU|4+KMUGYCB|uTveWik4SrUpSA$>wYT76D5)T2`0n*^Km+&XHi>EU*4^r$Ob~}b=N5s=55yETt=+j>=*T^#+cNIWWV=;9+^5`4I+{A(xi3ciHUg!JCe%2sn}b@?IPiGKzq^^B3}Bq98XNkoA%cdAwsTD54YXQ<ot6I&5u#}|K&qe#+p(~DFiwb?-)5~9Zh_Y+W9W{=D|&bEHUB_ct-LwmPDY{dyX>7ABW4*kP4+QwgC5C*Y{b!7uZvYuT4$QLFqd`)+EtE1z)0!ll*VA;53Za%2EAO*1Wyy9$6PNKz8H|;B^DTkT?*MiamJqk?5MhO7t(UXl`CM7IIC*_DJl47N_Rv=+zk=qn0Q<xLoJ1<;o9-+LvUsNn!;BDQ{KmJ*18}trvWDOg(O~?^)#;&p<N6<zCqmYs6jxr_5Rc+4HeUrawBlOYa#q1&nk(h*x~9U2AWqnVzCq_eQW{o=eJlX-7S}c0$P=z{^pz6o~{8{6s8C-<X-J>&lxQSP5puVMRqXCCi-p8>m?7K3bpvnrO&^eLx^h-hXL-;$5`-2H!c!qZqRTfWT`7YlBWyJ@elmBOi7(}0&v^zM7eQRoQ68hwdjw%@7%x~n7%{r`<Br3m$E!(XEglP>Tqj(fecW{kqJRls4;OV&w!D2SyY98(U7P82ZNX$N&C-28N9&}^a}LiE||hPQ&IC7dCRT#vD0?XQ_{OxXY$TdxrL3n+QnjMevf$=K!L^l&7h1~2Oe=Wh#$H{!b8g{E4eN!He~X|yjW6$p9I4IS{4iH-U|P=K7KDzM-H^~gy;u8C^kOClCFjUz*1d357FN-L?SxTb5bAkFJU3XdYKaiE8ao5vdm#m*g)0{G{(Xs(P`f$4BTcIiM9qAvJqL!tw5oAbSsi-b;owv7V-6=W2(Me0emFLy5dsApqxF{s-w9f1nzHHL(mPDUyvw)Gvfuxqy4!namlCiz`o1!LKn(d$4T5Z#cjFN&7fSW2|PibeEs1sIJe*Xk8X@{V6%)9m9tl9J~a|_z}?kN%yj3|K|Nf(@u92N1RoqGxfe7sto)qF9pWbsvwk?rGyV^2ed9yuBkKr%a!#K{x8OIGl*YKDkNk7<&n)yy<kfZnZq5=c`DlBx{7%L>;}6h$M74eZgITTzduqoa)a&FcZfC%P7W%Qv4=Xb<g`u=BL*NB8r(?+aIWi8^V4~NwQ3Cz4W$c`i6(Vyh7`Zw6J83P}evi3ECdxw@05J@X^yJD;{Q{WhHnm`}agR=xs6dk!9~!a3jQI<Rkjc7$YdEmUHIH2@tQnfLM%7~~%EuTl8HU%Yd}tJs)!Y(ZGU}$L>~?A{5nvpQDC9RJ5{f=4T~K-0jCqWPftwDDDwz+PU=8p_K+H)AIyJo7AQ((tbu^z#RAW%$0#AUG2ld(YkcA$?8X~1?)6GMj%$<H-3CHi6+qn}H%5Bbmds=FQ=>y61_V;w3djhH~<f}j;oQUqDsH^Fp6(k&fq$5GW&tnhR?n7u0iIj5OCeg3a;BC992*@}#iyy0885+9RFIO?&MjZTrg$e-+h<B7@@587XUa>7}8FjE^9hppCMs|@OF0;_wYNDX2naFy#k=PEa+xh0$@Q;+}7<_11CITqSw5}YjQjP0xc%ljs>Pe6x+Z3;K9y%8Aj^ah^4a^!m=tN^%f<C~?-9b*_e|@&Syzz{p71Rl%+kGG~qpHl1Z(2j`uWH`|kmPhI@twSgB}#<r(v}56Rxnhc;s-$)w$VGfyr+g*VR!XRIdV!xfFlw8s>06w?bHTGHu=#sO?_Rw9FA#;Zm&B5aHSpPL-)u4Qk@ildGk1Ri2rTKa7&=C1jo~fbz`7Ehh`TYT0(g@cF*04@AoRM*6gHJ-M#|r5VopANtx*ND1C*)eHud|eUrx1q_4T-w|m8&{0*Ld1k*E3on|iyjBeyPO6^251xU0`<PQ=MAKkc>T5pj^1S|II6SoySQ#025^$~pYgHKL$d$!NIG@iOsG<UkCm9TJh;kDR=q-=^EM!;XccujZ-4ImryXH?2aJ;Ggp#jC4+2#3r9raBBZev^mWLGFZ3_ZQ_<VOEKYH-gYjOgn~*h<K6Ea26*=en*wMVX8ax;Xw(pJ#_enVf$=mEs5H5=;8yZP7^Ub^RM%T519lIl00SZ18Q2bK`kmu@7&DtCDVQ=2hO!B`R<!yYP~7no=CM;rV&MkDEp6gJ5A-p@GRx>T(@?Pc|?NGBzr1Z-bMDgkapS0F^Ja5Og9>3EkKsvIO?6`QICsbUtpf=%`b}T*x>S;VN)CsZDYz^{kMRiD(PMHu9pha#U<)!P8*6i<>F6LzV-9Jsrn*C+sH?&MXDp>f5lUELT24q-Bf*q7C5hb4F2(8IqsR9$#e_39em7)ob_X|fT%CNGVcTW`ma^@H4lvciqO;rfe~lp;@V6V=5M}K_X;jk0ptHV)yq<Jz?a8Z{DJ&%U2*B7rv-FY?Fz$<D5VUzhp8^U)=GmCpp0*)DC3EQ#=10>YrB(cviW1>q#BZqSyWA3<$zYS#5N$3EtdraR2huJ!Yk1>l9m8R*hoL%#exWE8CjDRO0jKGwar9xVzwaN1KK3$gM@Tg$zZ>t(3K3oU-_XC_J4-aUe8MUiZm_>nMj4o3vh`!oE}0ClZ(7snHJ6OQpIJuGtNDbS#)?9HuX*5DrI*_a7SfN;u<R=qTd=4y77PAaW-Q|`SuBs{NBZg!OkqZULl5_?Ls#!XNd2$=#&%hz(bo8eb^5L7s;64i%{4fi+#vR8>(SZABdQcrI<Wx6+ggX4Dydd7HSaXacdsPRD(Dk1#+nc^IC%(oJ?p&+aK`q43C)j_EXVN4NF5pMjA0Ql1MSOD5>2L?1e0$weWFH-*9ceY44{G%fci~<**A$^8zG{oNP_yB}OZXhLU?@d0VOq3o3ttrIw3C@p<BLQ+!L}4P(tF^_r?~tk#<lchNBufmC}D;~!Vqu8NC|Uvfkan|xJbegtwMui}2M^s$hX4A?i_D?X?+rq(k~?K7Vg9D2EO5xvQQ@jx@;#2ALlEJ`!{rRw2raEmtx=b?ena+_!Yt_cXv1WO^lR{9GXNDnIHOOMFqyU>*QAZRKX3``0joFZgF=rRXwRESFPr_9}5jdFTHj-&b*(~}5UN{`_4X6<(HDdlNQ^4%Gbr5Jo9g^igpDwMb{?E+p$g7hNT@S-i-cwPZ@xNAAd5xFLDG5}GbV;PhQM$_9Fc<=pz3Y4vGdq-EppZ)LwR}vT;Vj46q_r}%+{l~1V%A5Hm*0%D9fF`V1hJDKGy-BdRX@a=#L_H>51qN)-!9JDe(nyH8DKPVrECEbYk~J|weT2$o_jZ`Jj>|pcOxI=>z9i)I1j=+acEUjay=8asjO%bC8VIq~$2EAap7Wu&7wUz22ZT22Pu@NIBZy#K)X}dcG~|!IW>I6(JCKOi{i@F6?T`^$n?S0L@&gp^e0xv$N9yX<HQdZU*+g$zxkSBT81t^L(iSa%lGy6R@^h<$YD{dDht%-ipAI*4idH%)#<}*KY(@Gzh8tfSCMzIVY_x+{tBQKBh3-J6tUA|*0hfSGX&bTVz+HpAG>|(%sAw_EuNG~BL)t<PFF6B=_x2dmCFmMF*qsXW%IBRfNWYk=7j|8lTOW0L*1ZXlrbwYCkXhoG77ZVprX{Rqixyc*2|}qSm~D#5jh)c>Hilc|c&ZY4Wuqai!9>m;g?-%*^@P-_D__ve#qP4_u*@t^t{BWoiu8TMK;bOzY)%B(N#!x9B!al4$IUXYL|ms6_>uz0uiAmeX{zNq*QPaX^J?G>9{<L1@w!fR{WYPN*B&vt3;w4vF1ZmjY&K7FltCO$I`RO$QA+T^8u|ZAU+`)CPEXbZgXFXKVbc5bu<R8zW4L3c%?>-XhO{$$5BJiHg?r&h8s<2*3bqWa+iI0DFJ52Spkn+iB-P<SEkoL81)4U)EE3rqRsO85LghL`Am<S8q|I@A<ky+{bn?&_7?A%JHb!fc*n|DzY-UrR5!B$lS8`~r$Q_iZZN9a@;{f|o%_XQE$MrUZ=<#ktLC8jNBAi12E0Uq-E>|nRu%?Kf=SM0V&F_jJOQO24b`*XE@>t(vCS^UR^;~yZgklepUW(CnuZLrQ0qu1%^KM-{Hvd79&2WM#kC-~#(Om+JGDF-I>W#klY7z5>0JVEq0IyN{3q9f0cRuapPJJKu%!0Z??q}V!^S-2Lmn7_FZD>yeMB&2X;$HP&YXmA4rLCW7{cr)tSy^_elqZrUK%n_5J(i98!1e@zZUMY@9=$@)0OTMemeZjO2;(8(O;{{zvMC_;?-ZIV_0SiYbbtyuo|*=fRmEz=pesk3m0>Zgor_NsqG;)&nEsM)R@5Ntj_l3)=tDqVi+KT+DbTVWV_+5ItiYSWT7gs!EZwF9n?C=ohNsd<eP4xI)SXVQLPKo96S$gq=KkH05rX5dYhV_kWEmt$Q6s98r#R-S?o?%&yaJC@i#f)e&`DMKC`3gR9lL=dr05R-EWPB@caqT_TR4j_qHPt@ws8(uCl<wjuCt3T5{G&N16|W!70Zgn*F(}uTj$JP(tVot;LP%BtKGjkZn*G&tZWytK2gPbrS+2Cx;-w<RCW;zqK5aE0I*z&0Qjm)`x564^Kt&mQVan&Ox4kFwv`bM0To#Ki7CHtTith&H!9l+jr47U(GL|G9^kJOTqL?^N}}a!DQFgyfk=)6if<1s-aP&;9!J#jZ4V6FY*jF|MU)!q`N1P@A#F|i(e!-K6nRE1YK*dpd6H7jhQ-3t?kI#&D}pWlTSwg~!zWPrE<;Ij6(sA$_GLNP(!~jM1#J+ft#X)r^>wfN8Zd)=%$c^K<=~)Z${Pf`9Zp|nIazs-VonO!0i4}6H+K0u>Vklb;(;yOjb#<SB?Fzi+*OQnD+&=U;N!k1ViG5bl_ysOpeVczDIC;h4kAnZn-j#QI$fK&JL`9;NiFTuWis_HtVQo4RsfS*^wfS5rF5crAy$4I8q89Q!whXFk)s~by8;pRUW(wn9+5ReCKu+8g)nYd7BA0(yv}r1Lhi)OW;<Mq?_d?|g$GO_0dwIq4!?E23WxuwizSF&Qnz8%8<bmG*#U<kTpY;=QzjCIAHnGq-tX!pE4R3@I^-2W`bgB6-{N@K5lx+_4Z5EQjUN%-y!S8Cx<OA=VE5sGF3d4^Hl(^VnC*t{e>VNyDeLKP19>(`T`)~S8Cg$^r4BHw!d18bA7HF%rC0$3h(WDb+C|Ec-)ZjlYX$yjMabtd&Q4c!ie+FSDzvO%det11jYC|?Q3^~Z35tyWGwnmbNCAD7wiaAS60JUnf=ztd5piMX{~%-8imRSqnUZU3(El6kRPXFowtKI>d&RaG9)O$beHOs(Xe-YuqwRm@p&t82&hv_5t2x>8M3cRL>`)BSdbG`67j}M?J5%rSeYa|>i2!*IUyJPKLKWQgMpJUbkF!D1_h?Wl27rc}qx|8q>Eoz0-p<Tb8+|k<ofg}S!_Hmkfb3Az&HBuY8G^W5rqK=}sa%l!?5pi8kC&!nIu%XJ7V@EJB>ls}(A-*zPcS9TD*sjReJa%tamDw@>w_u^{dbJi)MJTe*#4;0X`qC11V-p>)DNZ)XU^baAf_XFhsv((W@u&yW_NMY%e02p)u(J5&%;nr2NfY@bC2)^Wi}^#0rWes=5DIP8jH!<HbRA;>?LhpL>k-2{e6c5;0PRzT7lU!x;Aq4xOa(uiG)bn^uVU1v~V7%eal-=@8VkSLrPz`L;@ikWP(_rT!{YJ>W6{*0RzoB#iEG$H^?=Luv-t&q_U(wS&RwyY=@%)!l}>Bh|O9ec6gZ@VvWlQ{=!MB0dI>12c)mjDKEl#==YA<*jmv32(h+;Qr>o8b3$Af?T;z7Ne^Wr^Z*fhG*f(#B9aO{d`j5xF-iEgc{gGE>q~xzD|UQ5oISR;wTfjGtaPX3A)aURu@m%00;q}@atOeF#7h9;opgBvz_b7s18_Y+-Elalfcrdm{|)c~RiZz^gJ#4%Dp6qmw=8_8nMwc9{=8wKq+bVEtSb`@P*~`vh|)t<t*3^fWyIqv!eJYAV`GLoSPvGY?Kh2^(aBDK6s>-o1_Iaa{6@nJ3kpD{ABLL6;$_6A6dc^3K9@l&MW3qt1eNR%&y#TJz$l+@Dn#i~e#5w6h6tCy?*HB+Ju2F61^|rp4u6(dboe|Qcp3<XW3!9@4W#@QMmkiGnmgX$p;4mvP)w1#;BAmSM6d%ZIS{gX2OVsB-cuBpxm0Cm-w$R|-jUL<1g(wwK^brOs}IskcSI(rN|ov9k#j7t;j~i)?~qVw$>8Ih5~6v~=4i(|>y`5ZsC&@aiSr@wDm!C;yAE8y{Ot=+;llFkR%L|6+_|>?2`su9#;;S-(hl0H*ht$WadIO2CvkiIez`hIQrK+DX^29Zm@*^Yu+1Zj{`*_>1lTgtTzCVOpf;(uQGnMvFkloeW)46B=FutSI{e*>1nd|@l-|TyiW|k@5Q_P|x5$5~eN;31R&Bx!(c>in2>~dS&P<Erl^+VZIG%4h&FZI~guI-heXLk;)C4ncCKPXWLqBl(eQ(_osmswJ)Mx<A>chX7fjGdKdhL0gf;>?TexX*aOimI^V;wGm3z83G&aThOxe*#_Ssh6~Z{gn!Lx*l+7EJs1XWOs|YYMFgzJqFAoHzA2(RdKKV|bVhGyg)TPn|T5nL5>w4BBvX_6#y+ij26Tvol{Vt-)1gz3_H`vgc=B1EIR;0lo?sNN{9zC+WyVZ{nv`LvvNN)w*2njDp0p5n-NBOkoLZaEpcdimlVW?#_k-EEer%%m-~}L^?)r(w4*s{?dk9_*zQ@%qv50Ky6eq(9+r66prAXA$iu~WN2LH-cUJn^&ewrqb*G$b{^+pkr?PFTpEM+A*C>fnS2hH-Ns<1_XApS09f0&e|q?EC-2v<AkhOWveS^ibYTG)o5nn!#l}i9Tms1%cz!hEx(DzQaDa29z?I{*-rV&aXW82YWghs{^o=zz&sh<CMg&4m5Jiuvfzj!hy~gV^X5a|L#?v`A)IUs@q2JZL!XJn0UVtDJzBq<PaT!?e54#{bvV<+bnb|dpv}5@}z%#wX32qI4YWBM|Xp$-|6{%IVog3Z#*lH`TBwQw6w-edqgH1`ePFY=ptdI&oC&Hj;%6W(du5))DDra5SQKcOe`r)pX;Ne75(soNT0HGT`P4eO2$EY2FP>Z?bEkI}KoIyYBQliX22JL{y#5uJ*WQ6x3lxaDrEF$zWEFeH)VLme!<6v2Z3)n;Mr2acbmX*=IX^<HX<3?w%Pc5cFIBkeF<Oh&#$(SVlOLj4XcMxwsBA%O%&^H;5=f3{jw=4q+6IOZI1uMJpK^?o8#zWl=G2O9<L>-c+$LDVC>pJ<6L-X(mo_p9Un+Y6n01!h3H2-%`XoH$kE;)=A)M|;q7pIbxi5p#KLod56prgSmn`yGBszHuR*Z^&tPS2t`)#Ttq>=72de>{Y71HcGrWR8}SKZCk{o<^HgV-ci()F?`gTlqpM#X;-1#u8KsuIIZtVR#6k3mVSiq@qCjNv_*4hCMABBep3OAY$oB0~A+b1eVslKCpf~oN0ubJroE6c4qyPk6VFL*yC|<*zfdO1qq})Gw5Ge{+dI4<sRVEq*mVT1i@{L#?g_@QPrCE7cgQ;?UD>1OMfj0Q#GwGdY8PVK^jpEsbg$(nJf;+#(kGGx)zfejt&+ZX2??Ie5AN-ItJ@SGWN+8njuZ)1i2Ooy2YjYO-Cm?$YbByuaFDg@%kr!KRGW=IgH6JXGkwevVYx^i$SnGyizImgI4%=_LBihqdhqAr1^t!Ypu9dL&Arf)r)|D9m;aXdB;j$ydAVPMNTpAj&}{}Sd1H^Q9s6A<2SrtIoVHJE#H1#$+lACgp#>Q*YQK6$>V{0$pQfxml!;<8BX}ZN=^bX{rgQ%cpd|@wpsJ4URrF5hk}SX0|$(DONCyvCDaLd^ULA5IcP8AxB3^oqfIqbvCU6)7_u?wfplfh0^r8=3Ep!3?ijC-dqBdP(?yEAuV}v`A6YYVt9W|9>vS1(x_IhD9>j#v+!E;5g)JdpV5)JSP`){#WvQ|o<NHeIJGA5oXhvpv?btyA8?+CY*9y=kbIj|-UqCGfON3S{+((JL&;KrCM?izUP*s0eK3`&yz?{QJpaIqlY80QS8GSfy*ef9r576xmePUEt@@Uw(f1?p<Q(EpRUNCAxUf>anT-A|K0U#X^Gbm{Rx{NN)=mv~bKXBOYq^2Qllh_kh*m%hqe_G-MxzI?!6N8v{>4)C(_etkCCqX2R536DzfDU}`63C}OANjzybyrvSYUZI;EH?@w*WC))DTHw#?{J^E7of}qM(`uFuLDY9X-VS!lf_2{#^|;S1#Ya%!+78f54hU0BqZUVJr$7>s1V;LY360S>;-Ufx>deqHt}}|37*q8%t#T**e8MOWVhlD^V^a!uKB#KGr384JhDU|5*a2m^iCsJJWpieF;5nTd%m+I+NOyBKZ(e=>n!43r}2KOeVA##Fvo&IIgeJ2OJnM!=b=VryNe%Myphq2m{3T$;wzJ=*f6TYu>O@Le$uG1`zU2?=9J}#;7%O_!80ZqjMNz%%L<1f=uzpO#*5`hHJpu6{;h~M!ssnuh#!~hOF2IOak_jE7x}S{o}k`DVtL}dE&KD>g0WJvLa^R2WQSCxfN~Lux<M(T?iL<IFGVEUqY_1)Jz>!nj}?b*Q6}CU`iC@HHVwMYMbMo#S=T}-AXr8;vfxEb)>iF|W2V{dV<X#&F|{EEOz78v`1fy;XfmSpK!F6<y_`Y$zUA&?F;}uen>BY%AoC%=weR3bspiBGT{qR(GJB)u=v0qFncM$fFftjKUZLlfL6Z&1bJ=K{bMOoaDfmmA9ktJAM+^$1U=qppHCyMA_I5t}Gjjj=++2waSyOu&G3!^{t)zsyvd(uM8lBnd4<DOQ8NwBwA7UYr59lE|Bzjn&b!>SA*WX*|5#VI<+?>Ls5keb-@CUzC;<_G1mh(#rYNS8SsIZmJH3{Ta0<SgapeciQ4JaXl<Twj9Nf;xB?-JZ!Twif*Zrnq;i8<I%nCG|$EG*ceAoFGZCdU(kNLhD7Cd?^`l1eBN2RDRtC7_PpTkHotA?QsrZUQ%uodxrGwC7=-?pF|Kd-ya_M5-8)-ieVpN<5ACF59xkW9H9}$3~nDAlJC1yS>R?_gZQ~4aJc2z*iFl76nQWnihmWpAPHi)=7{OU>6Z=hM4yJuJhj)X1hx@VwCD4T;_Zh!U)}dNfE3k(EH|O(pqn}k3(bScU98VSY2V27GgcIHax)?&M@k^`Gdz}bHu7MIaxx`mD02|5T<>v4+2?%>;Yn|dbRk3gY!MLT%&}{r8Du7v>f3Y+0z;gBo0ZQh<3}|c^N+ODV{j2o3hhoInfNpZq_yg&8nUWr}-+1WnN)Y-kr<Gf?eh}(L|Sj|C$K<7fIiWRY|1xPK<R>xR0{9vPJ#WnWhalC0*yzs0Hn*&Z2hqp~h4@33QK#MfqS55M1D9`-O`ZE!L6ZbFE8cIPs3vB$+hg0{<Nb*Tc;z9W-KtM!V8BIXOC<37zP5Neh_fuCV`JckUO1R!daS{`VIsxdg@xd<FBrl6;;y-oyW-P(G4Kpw4wGv1lhU-4Jz2mUu|KysUr3WEE{W{=7`yS`NA#4h)I=Di!aSOvg{jva-S4g_e4&dlKhPv=~@jPi|gL9JpxCt@g_3MAg22f;*omGxu7!-?jE<vgri5ncD~P^4ZFRYrd?r^J<i0v`k*56L1G=)?@kFO^v!6Ff$EUN`sqAEW!qOcQ^6*J60xmqaMb?fTA7S-}pb~>}h^Wapm(-g_^j51@KR~&FfuzjfqH-FAV#D`){R`O|mgFJVCDeFmr1>q-6u|vWrHo8>$Y>X5Wx7LYp%ZzFeDHK&Zk#+ZbKXu$gq=Z-7o7TojUG|Ca_QL4X|h#S)C{dW9EP`~D6Q5j$qU)9U+e@sm8}t{O_~H`zPEhnNMy9t_k|WeVsDdSRJH-lp3|Ca%PBCgewzS{!U5qp_$`PX%oP^wsGa1JQEf6kni2r&6}il4xbd9>k%eqoUPCSe|9_pNOksep7oDGSXY2Wf;sT-M&@PZWjtn_;#968uyD~eidT(yo&eiN-2wYnWrHJ>?)%)-Kt^sDjW!}zI1>qRoGNP1BGG-@d-bYI(`4`V&=_AfPK8Q^J9k8kY#>k>qT(=>ta4&%zRiJ0%d~v-r6Pe1>yYI$IB+<GQ_Xj|KAi`0#)<Dh4|Vk8!rgbHIi*p%Vyo+Cc{sQe8DZ=D2=(J7Gl^ZEA+<4lYccG<t@<5Q~lK=G4IBHpsSnXXj}gG9KY+PLg>)gsH@W&P0%X*J+_B1WedttHm6|{jT<8rS)vIdN8Fb#hfjRj^3lO^h(A0EO2<eGhsDiEtJT29-<0^|X!JYhzTNqaFE6H%+g6vQ{?(Xho#Z$buwBI9b_37Ce(%sxlKg3iEWvTkiMG3Q>vayGM8?@DQK(N(a4)T~)Wj?0P?7?zTvb7JpviT_PvpY}?Y(s>TP!2?Jc1nOT(FV-Bx9z+Pz(;7WOU)-kiS!|2##VGdXo(9MR(T9(dIzsU|0U4J{Ard^1d?>X_SI7QIs}kCbf(W<Et(lN_x=LII)M|_k>Fi{!-NVZ3?Xi(w7?aIlcJha$A;s7&Wi}&U}gU1+bW??qO-k7<DqK)ai@*Sfc54N1flw`a{!~jB%QC-r{EslyDNWaD;iuITQe3Gt~<-qtj)*{;(~r0N2pIGDj!pUt+yR#m|etC!7O3goZ-hK#a=9_jojeKsv&Ql;9!Lai)2$3mcH9w?t}D3$$_G5qZkiN2m{(^OFsOqAy8HQc(>5m~Wf&L?B!CMGDA{cg9)QV!-B6FEDNw(gW4j1*dn#68Gfjx2!Z2LD2S$LTmR^>o-xyzQ-E-W@7`SZR=S1SIO2n#v;t<RrWMPBbzoaVp@zozxK;wY#J(Nsy-o677zdq0sbS1otEt{Gnwa(Sfp)s(a^P|@dZ3>xp-3;HzJR6Pb#ey4Uw4*7Q<05!~T3M3=IQus-=A1wcC=Zm$UMyl}K8<YWKQKZJ|&6q2g`0k9}5-<E%b8O}Mh{%1L?w&<qXzKnsr&?Jr@MNl0ypbVtzA3b(It1NNQacGYq@_)k~*w(%*q@}S#y?{MqH#?!6fEvnr%dLMQBh;y@<)NQOWh=7T_ICu$X&yqJ(Dx20AmnRdQ?=t7$OfDz|Z%kWR%m}02Va~#I7L(e#?9Lm-mdBf=ZqMLf7d$)4jLbXaWWFxyq|Ihw$jotg<_#G%C|&GR7>i)u@sxxZtmK!uks&MZet=-ZP%;o4?Mywo-HCF5=eD14wsMG;frJia>SLG%ze*1hErW7(GOlsF1e*bNc|gc1r1CV%ok*nx=Ij0~?!p0TP5E=uPuazE`fefhXOMd2G(+7*v&=5lq^~R;JUOAr%5n7oZ7lQUC|oTUAECaLi&@3nA{8%a$}z_cu)p>&y4W`bK7f%nU#M7DCc>9gcxT<OJCfD0y+*Z}0IYdTJA{321ZJG@jSV9mt7NzF>7tt^V~a=opU4xGn=j1PS;ca~O^+SxNH%#i3e<NC1d1nXnwEVK+zO;zDhCc1Ih_xyxMVhtBJc0%?B#s1CI9k80bcFkSFD6R_hN@p_t1PTt2Gc+tCeY4SjT8-%PceoQd)~lMuC|M;t_*GKxK4U`Hv-2yR(ahp%@9vzlh)*AyB=jn;qsE0S&)wGP;{=5m1Y~-2{(fs=sb)37rOgAx<AiWaojU@O^OXfamGl?~Xf-^6QyyR%9w))rvX*gy4?`1y!u%$DRtz*q|F8?>fH}BPLw9$_>9%9H~Z;_NXA4HMGZ3?qV73;K}(8@b43#C(BttA;<KP221gsTu2<H5dqG!Y80DO;q>a8S)yENPU^crK{jyiDu~QFg{4%&lh*lk@QQS>x^f_7T~Bj$`ANbCy$7A=b&#1&07i1wl->{FcfXW`aE`AkcFw^koF^|)7Sf9&v*6SM>X-D}B$@Xs6xl<ot*n>zp(8TC0>W~-tSRP1Q%ZPgE;u@F-Tcrls!*6ybfg5$<Kw*!0{v13|Jn|!mbtRIVgBayr@`Pe@sN=SnuJj<GSAmZ{kjw0Ojt0f3vG=ZJO{0mPOwILf(s%$TwXX|GhR5$(E1i>y~)XvuJ3V9CKaZ?BW@F_S0E9YChV@RFv$N1Mx2z{ty3PsqpYYB(_o=yyZgKcpC#NKK@8H!lzAc{DK+e`w+(g83SD}TQdQ=5@!Pt|mx*xOb^g;iBRYQufh1yQ)o^G#@0VLM5nQbG_+P#&HB@(=JwvJ7pJpaA8^Ce`>yt(JC9$KhQeZl)wU1bD&|<OXROXCLYOzv%Jw(=`pQ&U$I*#?<6e9n=G{m}W%;U3=d$ci|rCpMbB!zpuRFtaH{MxJ7tAnp<pU1HDe&P4ESXIu&Qc7t4l#b12L<n^(<DquOYr1o=G8`Yc*j_Fj!wX1$fSMJWMjwPv12MjTU6SlHxEGds4~%NdOCzAlZG^k#0^OOtDEM&1UGIU~>$&Ft7bA0dd1=A?GB3BAaJHYqL?R(W*)YZx!mRj!xBLpP`(3x!WE04NLfFyhn#8*$HZ*xFQR+grCG}^Unfh?MO(AaV6vVz&5SzP;p+ezKXR+WhOjOi7z)%_k^I}^rDkCDEuMc*yh5$as$JR+;w+N52QBGqfoSd1=rh`6(g$VaCbHQvQU1%m(_IXK72j}b}`z99oKRz{h;uwU#@u~;-ayKDe4ZdvAOWE(Ob|w>MUe@Y~vGf<@!(J<;(PKf6zwtK^i;Rb>L|3F1Sh~U8nB%~N=^L?UUV|E42V~%I>;tmBWYlS%QV!t3oAiat9&^<9iKt!fEAas7+YFAQHp+jK;)uG#NVp>Wlj4nZ3}l!)_YEyA{dZ3y&@ehR-qMg*s=Zv|n<<OD)Z*8^GE7J9sj8IGrh|N4xBen9Ax)CN;BjApR3L~|)>d-NJ<h<aD2p?&&d7FmkV|-ks~Jf0m;h&kp^hZt$5*i6a}KWvjc7E}iiZIcIKYp%c}x4#p!DAc?AilnjD5I#M4K{+i<)gu17Z)#IypVX2cPF0#A%zBG+!@3m3OlGCObz8`3)*lR3`o9G)GH&$<25`tbv1|p{3U@DF$G2X%*m1s>qk#8y1HFh9bgJqNSOcho<N%u$~@^!rh&hBf+ZbcVLZV!Ij7ii)l)*PU9-MX{}Rx%O#n}>g#SnNuMp;<nE*kaJq6fcmy0KRg~Zz4orsy)ManC42>|C`8!^*CClA8eeO_sJeVz9H7a$~mB@Lj8}%sd))s}AisP3BUeB#DQSdavkT9gXfRY0u9Rmnmlx-7A?2uRmGbS@*w2{OJy@*uH(4g`ln30+&vpjhnQ1jyXD1$38by5@H?FP@LFp-cE=4Yalt^Bf!^CA=5+EMfNmQkh!CWJo&={1(8wH27%J$d}`2-#w`m3ep{vtJs4VQp#Zrcbb$053cW3(6S=VLv_rJ=usOsv+mciwD+A8)bd!$tMAHY$3@T)=9a7M;;d3T&O?HHQ*#nNJT=(+~U2>f<O3}E^_J(e56Td3)rPot%<eM^3$U?Eil`G=MJ|k(P%W+yp#IJ!^(FdRK;UxrW5n>L-_q@QyOwgC4>R)H5fT~#@j0dfZi!b$O9l8LLaUQVvO|c7eSt;fv(mS7<)18k4tGGuuABAuQ&mL2$MSVNLg>!JUPCGE5SEeAa$K70U=6rh)R-z{6zw|x@9m9xgbH(?m4bsC>Y#b0ri0N3z#C2-(T!(`29DuA+N`!u;CC1-CJO{oNT4^v4vPKx@EsGoaM-9=;GhVyS)E2c1O%v#S^d*ZnfULt^7F-8XkR1YBp7kH{*x-3=HnKGhVr}+vgX@%VurtXnM1ZTz{m7q3=xQu)~(Fi26FXy-au*sHfUJUjT+X0IZ!=tqmxz(GSr+(_5~5prReces|nnb&1ZD^Pbw#2gsXCToUDJ5%PQ{y_H)0=y6JoH`QU*X)+H95dv&>>QhZ$J8%q9>GvQFnJf=!NM6aOL7+TEZ8e!BrEw?AHahV)wCdAQ`8oTmP+5sgaIkLqK!RQvS<Lb6-nWsR0|Br-W~Ewvr7APErZr!}oO^E_gq#l0eN^&<$x(-5D6cDhg&O&WFXKPwZm&9PN0N4jHMxCm?%gnp3wOWj`97dZy|WO2XsC<TXq(NH*d)hG+#jLg3cLrwXERW~_yH?S9a6Q8ZIBpvFKu(y0;qqTfg=;(lGV%f!oPqwNuoQ(!x+=`=WHmLT;s!F>HQ>ld=wrrS_vk?usf-+BQw$Z{3Uo6?YBrhS3@9Y*Wq9+c#Rn>CY+9DR-90@iAMWds;;~%a{>r(jZIfc&}(Sdm>ghZiA)x#6b511_AwVK{*JjDQco@__4=aNxZFeEC7*re2Xnq22vC=*uTiQR=S9$i$VWyX^9{qu+omX@4g<~;)DyFTCb2mMIw-Xp<y;=+CR*LXD<$cKDZ>b;sJ^{NCIJJU@{z~c;LM;JMh8s$LQ9*h3+ZrF7zAe6`%DpO<Tv)0zgtmuUZYn3HP(B5@&Pt=F5NS5paQeN?L^#FqY+rrI4~>1gn&zh<qNQIacRUJ*8fJpiZBapns<dv<uyVsw{PxQf9wbaA9+l+qpD6N>1eH8FVT+9{sv9W;zuv`@^g}iB+C;?yL^5eK+Uc$V|Ed6S292S_QZ8)(WSWPaw~*5FG+OpZvm^ZA<W-RsgV(tZCO<rM%Z|8Vt~#+IneA7(gdUT4=ptuzw7cAalzEibA3ndoZCs+#${7=_+pJogIIQ_zMd>2QFy5J|Af)eZA0lL-VzlO@(-Qc7Li>cH^bKlO9b&YMqzUhBn@Sjv}%%P!<07XSKQ}fkIf~dmwMQH93^-M->Y)NDF!|y;h!e`o!c%5ZE0KaViNLpm1_U*r3!&it12`K3WlKCDjb$F=j8VoQ+mY7Xn}PScb?rXg$~j|3@2~1;m7H`)S?y=w)Z6Y?9_92-l2(#Vh9jZf8PFewe!aW_nJgWkWVbYW`c2#-$`Ld8DcuaA0hW7-%c^qJVk{6QVD&#C{SGz*;(nqU~Y`$nq66U4oo}<Rz&LBDXJXedr))w<WL+P7uwEuA$XSRompHIGia63<&Beuz}k=ic$#szwAC~PXo%ESA>RU#b9CdqOQ_Y3`ZGI_pMDMs5J`L(k?^r6ns-90nL4)vuALMqPbFpxr9bh)=oq=kG&3{}`lGw!j_i{PdqKndT}+{I{ZXGQX^7YN7h;F|jBf#OGa`qFG%bEmY5Ypl5i=5~D|i{rZU)3M0d2)4Bd?5tucmB`iRBx1BtT?_>w^U=GN7AC?3TSatsH{Tp#hsQ6tRBsK{sRE<8ZMIqJsU417v2mURM}`R<+HOtDcju5}5XlB)SyzPG2iBhF)}dY8+EWZdIY!M9EZ2tSYShUsEWYB7REjtb!_ZonYboibNF6!0)4o0t6cbIn2a^r>}JojyML#kwO4oJGqF-Zw$<)j*SUsE_MW~-|F&|VH~O`SeF{bC(=FaQ0+DKE*MtT#jC})E-8w{r4DxyVUp32g8zvI;K;Jb(4^3hEHa@H_ER^Dq{#Gu^A+t%T;v^+?i}c7ZH7Wak-=_FaaP6^YfBx1o6HNx8!K`4?Sepp7l$j-xisN`!SvKfzD7I7)<#ZKXir%J<;cPh5kr5c0~^YqxJCLFwITvT?QnR)93y}tAe$2o8;2LEUd0!+FSo)!5~R{{j~niXh2N1m#eng|N$YDQ$VG^s8z2O@ZMs#Evc9$Fy^IPwo+m;idn%~xkl9G;?}-kKQm{^ahQh6WxW%rCwgjs7i~lR>#c4$}km;}?KkhlY#TTG280R9gTW|M>M=Gm6TKH2ufdYIeC5$whHJ_7BY?bu`NtXf*+xkk&{l9Ki?&fE`BwK90Ev7qBf^aY_MQGaKmH!N)0+S;4#x3pu6g{dgTT>E_9gp9#N#-0Og@<690=z8&O1{J)KOkv}Isj%MU|b9%M|O=I5HbQZAGrVn4QpS-TM@~FImQCDw0&u%{hC|CJic3Hk}0K>l6+H;^Q?6Rz_i!|>H+xy^8xS8rGBPQ#pU6=4g2ME$gVXPUGrRh%n=KrNvQ`apirGPJ!oTDT-IxU$LiMI*>#uIKQLs1J{Fe5<pFh`#bYd=Vb{iP?v1StpThS2`kVj-Q|Dcp_f+>S4c9eaZO+`P@;Xu&RVcNl5=dw!AS7cl-!fgBzp;Ji?)6{Jcg}>nO&kyCQ-RTW7tQA|Dfafd@7S4@|GnEbs&~5ZTzvUnb^q^mnf>b7Sal>a>c}X@!?`X^1H`E1+#Bz9_ai?;eARtc=8sb8W5nG}&jM|p2Lc2S$S)4_?cNdH;kV|iNNHwb!hAHK&r{AMW89l+vV5l9zFA$hbxF5pV(Mm1$MQ^2yi|)eF4Ly&skrH0zY|?U8X*$<!*&fk%j12``&+l>`P{rIFXj6?T5ir=TAOEaQSP^zmC@h*U31-z>-sIG|D8Y{i+5=#Dm)jpEY~oxopZm8-Mz8Z=~5VpK1fZ|;!S*}jplQ~@L(z*&2@DoG}dKVcs>-$iT=fzbE~bLH}#wKGjc;Wk%&TbZ+$|5f{q2j+E@~78HcJkBW!fiaDwTZ$=a#8o6ffRr?=N_E%Q~``FDG&eQRH*s_nm9qN^f{CQKkHWjc~yFjMnbu8PSs6Yg|b9S{ZP@^l=d@;Cnn+P&VKJqUeMpFcv%iu!HZcwRef=)83ZTX>?Vpm3;g(DAr;aA^&hI`7xGEUxxX{D3hq9t)`7;v9Ce{{<-pv1Vv~oZ+839*K8x;m?@(BNiN(>PxHfr)N!EnwJ4>m=ha?b-ApK=K?*7U-z8)PV(UZs<>DWEDh&LcwU>cTlXPCBJ$^&g(;mdFd)pvGx5M<QEp8&OYd}OO2XoQ^L;(UEDlfQ)Uh}f8wboX*V1{qSUjkTwPMIFD~3+9%Ibg)hl)|Etv*DStE@~WigU6R+lq8~e_`#W`O4ffW<S78q-*AXvg>`3P`8HSGg%ZZO<@Hc6J7P4>+W^f`b49`hiGJkWPya8OlZ*F;=&I#Z3Kv%LxM5~-Ovr*kdU~^SR6P|G&go`TmP|J^Hh0bgCt=cv(qQf<&t{AZ1(ldcjr#-XMYe9q;`53k7HdF6}lIU#aYrdY}e+j{+Zv=ody=8tG{!}?&KHMeYZ6?R6+A5zWs9;c5aHu-Vj?!&jFt<>)&FW)l{Xi<LAcMirls_c7HPoc}yFL3A1?@7?0yBtm@Je-BFVr6$Enu&Gjx8#p~xXsp_k`%bV_Bv;DdYqY0slcQl!IS>Js9_tp8mDTqXzgF2RkWl2k}C3RUn|5wwMyFCp0`=;z#FJpG+0V1SO2qZ+wDdRDv?D)~2{hOz{zkAnXWXE(}8F|q$zX_9p>DfuHB0e+2WaZzcyz1EV;wzqIp-@69je08886D+HrEB?pg6?`igIh=8sy0oH&)4+r%RhLH$cR=LOGAb>4|Pa}<B;YZLLsr#_uIO=R&>nm8MP-13-<$qh%N4%?%CUWbE>_k23Cit`CFgM&fl3z)@0sHry}$H&%dnA88csf=P8r1m|pzy_?o%?GInO}i@MW><Jsaa$j$%%+)R~yadqNwp2zE^PF|m}GS=mFoxGIt=dtau(se%_Z&N4jUB-c;!N!vyl#q}RkB|^5gbKm`)wVDO=X#_}J_X+1@5b(!_cp4xXNzI9;h0bY`fMJEED(s2z#AAc7gUbQjF#aU-<W|cqca$jxfgd)-S;<hatYcn^p+K4*q>EatYQabXvS`AOn?C4cQ;^Tqn+n#bJj((@ld$VHnQ=T2A65ttSatB|6SJRpM7&mIanak@W9TS*i=|Jn(LWQeY!lS?Aqz-0n*xJaVXvdFKh239~49vUR$}j9G(W`k+3@L+8A<sULF};oW**J6$_B2^XSZ-a}=tME{fZh_s!F^x@`Q;bSAkQdu!@UDu7s?zUrn4imQU7i|V#XqmR+QX8D7S#<S6U+PJvt&du7KdcN{Ebj{z`8q-!C6@vvK5BO~X#{=tD3DLHdkch@*Ary`Z;|O7>B`hN%P+-xS(v*_R95CJm=6Nnlg$>bbH+}S~0zC?j#e2O92Omv82pJEv=Bf%|F3kjpA60{Socsq446|y=8AvD@7zsLDw5^yXKp740XQH?+uNW5-p9%D_E>;^HK%Yq&gwb#uGhLWW=A?NYk41M{ZJSHcj*f>a!$#H2T6cy%FfuHwK(NZ#%H+cGe#_QuZkdi9o84klmx#>SuKCVwyWIBHpqcM-T~{l;o2%OX-8Oh@nBA$Wp5DzSi0mrWNyR9vB%)Me92JO&QfWkkG9mz_GL5Qg0f`z_h!|B^P=QqyiIE~kAe2gG#rL7AN~~l;rD7F{GAUJ63B@1-O-iF`O&CQ>4-={qO637!IUpFKD-as0j6gIMA%Fp>S}ho<YE&L7%?L)xO2xr8*mSZ=f}x@iBozQgTU8w-4hmx&9;FY6(nmze2Sf=5Hc}y>h%ith2$B*ds+5S3b&9fdft6ff%z#ovNr+LtRVXD7A^;*#S4WkBVq(I<1SqLWI7ASoh!TjBQi;+aQ7A<qdJ0fdVI+-LiDZO}G60861!Qnt4<V3+5C!%CQgLaJTp)RnGF^r`AZXwL2PUYD98g`9ioxc(Hq(`%oGS*T5)Y9J6$r=!sX`4D6dBhhf``O`$VUW603-o?B1j+!fReGfB4k{d2oDzpR2vSOtRfmFupEGSWJI8NkQz=rE|Ck2vM~~=pgtQ9qm2NlRB`UdF?0d|1OVfr04N#_2ct5fRMJ9A=>f!~ijjzrh9$`$MKY2@3@HFY0x$qTLI3~|0A`l$jyX8j(ve*765Es^Q@U#QT_EAwMLur943%QRGPP!LunhaT_e-~4)9!nSrJ4)Yt&Av^K%hjwo0gdvoB7M_`|sVQ$=Q?&cpPPo@Ij$mjV*IRIkIZFJ>_k1*r@cb7>+f85SbE_)kdnBje=P_LC9X)XSECaCv#LNtrc!uv$g(kAU%23FM!F#0e=L#Vw=PmrgML!>h>g&RdtDO_DBipgob$Bx^Pl7bPd%w8vyE%&9O<FGd$ADn&efaPHnc3O$+v8>_N(&gT}z)+;0oqO<K=yfF=+&?9aF{zw*jchK)0PEKd|rUgR)`+>e9wqAp@+Ld-0Li+c<Q!U7NXEV-@X38QhD$kcsK+ZLZ@Q8uxTM`VF~n&3N+*3I14Ye_=gGWWla$35-B5I<n+;Aa4$=~{s~xXqkY{UBZimLXYo^<n|*Z21;cTShB6%-rK*(}7YW*ZPi5mls8d`?*OcKza)H0V1CZ9th4x>?)*%lKcWv6EMH=6(#yy)NwQ~Iw0{dy)R2<#cs9%>!Xj?$S>#ra4UGKj&hbRPp{Hf7okGsg?$F?806cAp5*;wLLFAC(Vk43tXXLZ47?Nt6$L6|6Ti7#kt@x?gi6ZS4}M7Ri5g;4>2^K#`0DDP?<!X9<2h?Y36HQvLdz)GuPxrvO+^$UA$9`NGi3P}RdKr^jnzK~GNqC~R??k{!0#?AoAusQa>njsxpc#Y5A|-z{Gchf*E-v$SX2mo4d2B6-i4TVpz)JA(Qrg88&{P<^m6jlI>MWNo)8IFOYD=x<F=!E7RggOu46nYdtfvc_6TDLY^v1CWXW6uN*DmrBAp%Q`;w49m>KB79Y{p_Wv$9A$=q^usun*A$DY*o3yQ+=IuG9jG)i&_371#NudfSCr2zwu4#;uH&{~Y*icRjwYdhhsf*9^mVq=EbOe-Hf4PcXtyI{F`k!OxPFz#tx=cl;F7V+j3I5<KekPfH*AloVR!d+c9zq3*3=G=!bID9B^fT5|S;Ja6589n`8^Ug3YFwQ&mBDv5l+EA*FWAw4Kw=Hj&yJHt7*Xe_n(<-!ZyY$0Sjm1#wL|R~0la26X@v(TF=H>G9$0gD1uI7UzcCe&T>Q&&c?Q!;*2FMDNZ0&!O7ujajuxEl#viX!KJE@nx4gZH$fqzkyC1!~Rs>~{=l(o5e#uwNH04We=()MP)YK)*4?f!_|aAPT=Zn>dO!pFf=R!0hf8bBnn0?x+_ku1Rp!hILOkXQU?&oxQP+h8UIP%zy)Hl(b<nCMl@!<r|0G$P<Yp<wtM@U)@q0%Pz1H3VGn<D9Bs$n!cf@%BCeSJTB~cMOw6O{GPUYkN|cAL(bBLl;f}-qu>uz4OCat2qGw&q)Evg??wGiRZ_5dryhX3h$Mw8W?&*CCsKzd!5qdTeleq&D0}G5H|%$s*lm(GsBQo{Mnqa=teK=h8TKMSJ%8*$E*uAJuCR4_|3vKN00lxM;A+OKwiIYFKPexiqcdhc&@wAAwU2r)^4&|MUiZojbxjsA_mB1fgLzvKX|m8VoN1|9XQT#W*M@pxujHMgOY=>j4wT95Dnwxi@GD%M00c4vzFC!S6DBODO}JwJh-l17*xIO%Pv=u0Z>>l9t;cFtj3h#pU?!$|Jr3fclt0J_D0Q4YNAlkwN-!$D-Mh%A;%ck8D!=*D^&Hu8dX^|0DlQ|MFY)el-IQC8v+Il`9gh~Fkhitc%qfghUp?)9c!!_tbLuU<>uW9Af0&T$BI#9B#k19N|4q$<m=evEH_8IUrfL360T*Ze+y++!IAiOGD)un^My?7N&_#k1F`)W08Rcy3f-1Jv4o?6Kp-_W#>DeMVYx0Xi&_(SU<3*G5Z$$ptX4q`#u6}f1{mQvxFORSd0P2MY=b-Gs~bVc-ypraOLs5NGRUeV4dS<+p<`AJf-PmGZULA|kwFSj;}(V>IFXSymYM?-NQ$$PZ~k;<NI)BQQGZs_89L3_hHfX-{T!^)BGg{G5^N@S_8d97L*Upc3<4SqHAge73C57!3Gx_Nn6-~<#LdgOVNbF;Ylct|>jI$==$_iuf>gQuu5U=bR=!480FuZHBV<*(bYQgegrN#yRslw87Jp$WdTBwZ$~x}PRtxEZEDqH)GrO3jlHN7b*cCVpIgoDhF6i&IatqDs47Q+sDhz{&+20H}*P}L$5g+?F=~Naw-$!%A-YnfdlRGJmrjuNhIpwgwDlbetE>9C}ZR#-2o}hTyWpck+P~O7wj0x=Hvz0ReIzkf#wQ{R1Z}9<H{{h!^9eHVJV;1uaGE_Pd;sbUPYqu7k_We*Xip$~fIpRDVO{<fH29uD&evkL+labc<)8=Mf972;kiAVL%rNxro5ykk>{q|01!W&(KhCj}}LK?f+u+$POskA6Yp%a0`A(Rf#13_`ntVUs>c3rP)5i;q*!AE-VRIxUnh+_<tYHM*r%2kD=L)w0dg7g1!>-WZ8G3LBUu@xa!Ys^rY69|&8Vb8-5;%YsmqC`tEP2}y<=o&bmC%#X+|6X6tiAe)MupgHC5d~YV90BZirk|*xqt@l1p1c~%-edhwu$0HzU_C29!R=qu%7j&0xB)^T0E|r&eeza&0Zk@X9+`BMRw%JANPNg4FjRhk6jJ2JSD#6c7@+b+Fl`>9=0a<zjqv-KBPr<-iAYf80-N86^NSTQe)KK4_40Z>b+yb4s-BhctT_KBm%|9(^~3@SN0L8wC)_e#gH0+HUFys>OG@}NT~5XIFAm8YL$^3(V?=pmOdvCncgDW_sPw{}%>f$Bs-hLy&S|C)N@+VV<c6FREGMp0>r|XU6t)ft21N^!@&n#?(Q@1v?GTm({A_@X8Mshg0A4Wt&aRxf+A6bu9>+}eA|eDbZv-Z<Mb!^O2Vxdr#686BSNva$R^P9%`A{;z>YQs{JXJ3O!_hjRW@O6d7OtI|wVkY_7QtqN$<VrOKiez(-i<yfhk}CUCYq^=vx5VWkBFOG5Uv5ksmp9G_b+)AFj3M|#$~8)FnuuK(i1&JwIyGN^xWNSr`K(|DAx<EQI$!5q+a-&U#qNR!A58oGjfpi<5o{dgV+fjbnR-^N5C+w`Z|}5))M}lwB!$y%*8d27c8ipRqdQxJ2ysgI_Jb;ed!DghGsqtZxGErP={>sf?(~N$y%gakC)x*M3dd9wYEaH8pY>mQcw&P`wZ;e$s&K+R<7XGAD4<5@T`e5dhP~@rP|<P(<u--PVDp-0^vvAe#qgWT_79qs)pY#q6`4|rUY$)A0k0wYNNh#`<LM7mVnm|;qbEs0AtUCMBYKyK6?y_iqaTHCcSUM{KE9zQl@HnlrkBqMCgI)pR^}y^pi<!=KC2kN1=JP^T1)P+^h2N2UY^%flNK*`okM>5H(6FNASexu0LjtS${=4eX`#U4isc=+(of#35&;%G+UlpZ@thB2_gp?Oc`RNm9s#mPAwJdIGAyV3Y|Q;c&DFceC1oWh5vdFIY%Nv<@E~P!``q|hXb;U*Z%W$IRRhEN}#BAQZT77l}sAp8u}N^VAH7pDgs6@e9wiJdTpG)#*5mLSgmfH1g8#~>k4@SYY23uQSLZhk|w7gUGCGzp}1j+x_zaUu#{|^F_KQgY0r|%iD!BK+B86gAUs7hwpOfi7?Aj#_P}V9wf`?R16PtZov_MXm_<<(Q}&#?j7#5K2Z)uHg_qittE{En+7uv8bq%`lZQ0vSGX(A^$fE)VauI<1ZjW~dyaoS$pgriHOf{T}+CUXO9tv_|HOWb#<i^1jjL0Hs-a%<XB-$r^(MWC6Z5Y#IGr++r$zSo}4aMo}%cFiPrMckfw-+vD=>o9SK#q>OTH`*|cr-*mwOniVJ^Xb5x*TOn`NN8|a6?YQ^VFJ*ZmC)#9FU%vF7Hm$m9ruLjWE21kia5dKI!FTM3FUY^kQickhR_}mR01@3Q(0wB)Uir8!@hAjtIz8?Y6#tupNXf;_p&AT%Bl)fXX;^ypKH}qLXr1t>&o~D5*<<x`I}@6x+yxFqsJTGU~?U5tPH_CBGVNjRmktV~HbHpn->12u#liszcXikEWGHTnFxg-sH-+o2Ws__kP|est9)74StJYZMebj=!vV1o?yjlRui{1#Hw&L@LCt!$5vWC=-!m_Cj>UB**xRkaB`~fQX67MW2@^OIiK5SIUhh)V^iXB7CaLY;d}GVIIE$H3N4_qBTKFc3GqXOtP~YW4*|4{QqE$ty$}Eev#@WLH0Oj`^X`YheD4CrhlU4z;)f0dAJ+(4O3t0(2iboK<BU~5BDTevjSx=s3s?dgAMXWuRYI9OcvExQd+5D{wUlwKao+0?9wp*s&c@{WdDm5mBe^$xV5$<@Awu54j*>#FFe(la#us>F@w_~ag+3i02@>v`vhd@)NGbN|{JRn#>`8T6=CZsGIW?bPKy$R*Al9bRZ4KL~DcpE@x`993i5_lzjLa%D@Fsjfsl5{MV0PLI?^LbmqlEl?J&GLY&{C!jQ8_`4jO>}UdZ3|>`YSz_bi^H+q7kh0awX0ykvzjUsHGw)VZ%Z*a43x=r46eWG;B&rJcR%wf)6FqS_mJskMja3<p#c=tsBQP0L0(yg9`!ve_kU7>2&FfX7)o@M}+dETAprNYB_>}G#L)Y``Yq#PpktTZa&UmcpivZjbv%JnTcXT){$uyz4u7ZDnLC<y%erOUt~f~RK>^pY%s^o1CU(C%X-Vz{EEuOqOb<@*oe#frN542&x4#GR+%l;#0|He&WH@BL4O87NLM$voCEuK*#1Bm3pb=zZXnG9Y6#6ddBHXJc%Ba=Kf>h`>t0<=dgq&82P}rwhcvZIFHZJ+wzyv+>kvs(X=<n1f`FgqC&7OGXVrtlZf!a@jXC`l-@;l`q>1gr9|(%#_mUiU;d+@inN+^3_8CoK4pv$3Xb_7x_=*qYmHBWt$6}8x7GWj`3ka#XII#HWkx|G`4oivD_;z^h7r*iu?a7elDg=^Frne8cKp5AD!Q=nj1X<~9)!`r&op}-x<H{(q`3KIoNGkraRzxK=hpmsNT^*a>k;?lgnYh2><hnAS;UKHKP-EB`lUm4PNKyCH4Cy#_WT{v@KcEe|?~(6nECJ0IeHla(J>!ez`4)LZzd6<0XO${ityY5;Ll3y-2ncaOh=6ZV0H~1(ZcSe^!16=S`kxQZHl-dw-GiqVd^p@b<2gwkWZVt|T394B?}ajTmTpcxBPLzvOD$sgGxg99oBA*926uViQQw?`JjVR$^(e!wWKh5C2EMz@g_njga8jA+v-;9x{>*4cUnt{fjNpPh%EkSr28(*rax4e?yXq7C4z(PQnW}B~Q6b}+D)yWHY*=p@^?FO9cNz4}<1UUmUFV+#d7>x`uFTtQw00x6+~P=Ki)RB&WnZlS#O5}a?gTB>BMSD52-4FIn6(~-alCNNjrd(@l(_07o}&}gQJ;;}cjP}9Q{oG$Yy|Gr38KZ#8g?a^e6&^G^i!+SoXvgkV6P%0loD3Vf;vZaW|9jN5Qav%pOyr5;JBaO6zRh?P*O6IZlASHIC7KfR58>0jx(MXXR{Xlu7A4GnuzMf@{TggncV2iR7yeTuMK%tL%`^UZ6yyyuV^GeDofa05rptjzi-F_^T9L9@tLu)Cr{Cu31!Sonspe5pOCMZ>Uq`pks)+OBJ1bY?oa#gYyYKhs7wKc-JESjCdCri82PRqsM>Z8^U9-eDqayWnKi?$esnG!!peJ*+8x#eSzU~Z#p-000NZ6EM?r1eVZ5$tw($KP0w7?@ptn%n2)VFaHL;6mI_}pd`5*l9zbVP^V7Q}uZFBP)Rx8Q=;(XE!&Vkxb9-rJW%02#6BLzd5%p*}KjNL*H{>E798Lk?!fZ{8>us_v6g1=Xu67@-Y+G|}lYRvV7h#i|a(X=dXKn6t!1Q?zxE2KvC99gNUu6pDnrG5}zMFnNJQ|qLcIxOn}UwwZ`QdN`Fgl5W|46R*kqM$$rz{*lr?y(uaI**=w#UwwFZt&8X0X^5EHqdz$myfyDxT?xDM;(4kYe%?CkYp`)qorv8_=C4&?31PLWTK_jqGZlRv1WH;)1+R$xL~me6N>F|8PV&%ig3$fr>0v^a7uir8T8n>*qbVYm1EltEDZNJW=nCjXxM|S!Qww|^iK2&%4GxbTJ*D!e96EV`rQC;^+Gj&4cw3zqwpUQ{hJtcs|9nuk7ot7FU9k<BR=u06MWjS+9)XFnXT$U&n5Mz)pVEZm4d$@@<dWh8_BniiOs7;>K*@qS+VJG4@%7KoQ1|dM23Y^T*~1%UCp3PW@BV${sp8|Y=%M9&nyG<ruxVi2lKh2p3p0?Y4CA7Ok{z;)Ez-0`VWUucVc9f1VL%S`FzW@;2gaXdJsJxB2z3eai-8p4mg*#w%vW(@KB0amkOyLDAYL^%H1T@+m+9x9fJy=ND5l$lsQUA!g}kOgm5WH3TxOi527E_T(Q@XMuG_#+yS-a!^W`$H0UR!s9K0wH(rR(;VGa#6XL|{b_Rsub2J88|9+mrUf$bO1L|GYfe^%o`+o9?)akayF|9uD%(55E>9ch0Lh><Tz1he&;%JBf2UAKN`xlWzh_6=3c7^%0&MHtw2pK6QWz&rv;4Q@ZX{b<spj+lKjx86VNTr4aK;%~i%{3J+<OF|+Rpcy2JXEgzEi7oO(bsA;1YIl>r{)ViF5Odom^O7xC2PZX3YV?VcWCi7ns5dXQiBngm}KtB$N52WZ)E9S(_`EdGD8S?6ne&UQ7PlCS|fy4q8k)xd*`N$Y1vW;Zw;xkLVi;!Drbmlkx`b2OW&p<{hWG&<e{~xnI{{|of22Fh(aTU-uc;r$o@&`!?A5I-BOz#0kP!hbAi!eL?h>C*CZBT?$6iUuf->R0L<rd+JhLQvDyL+EW!36dwzc&s8YoxKwFpq_IxM<<b^f-p7*ctfbN!|6tx(~M>RaZcqP4Br_tsclT`~vwxp(_`zYXn&)gF9))5qRe43e+Or_C~E9?gb>K8YB84LBRe5y=QGONz)evgp<#bjEw3=1E!TwXe0Kh=C`-9SyBu@8GlXT2(KF!jyl&{v=Co>T25gQtY8Vv4JNBGk=XH>ORmu%Uvj+`W*o$pC0JK#>r$-%ken(`o<b11)I{G3r5lw)Q1YuPdPkTAP-4G$^(tg19!6nEL=aEfEGS1$qUw90rHTbT;z)uNKr$&fem%@@42*+Y9<Sk8S86zYVYZ#v7Wc^F;X68KZ*Y?y}xBA&6&rr+z3?bxLzN-cJFRV5g;rToC6_sTSJ1{7&i)xx<PRlzUBkHtro0B7x<{Zn5=P>f@yy^|M(jrK3HY9V)}xPTG#hhrm0j!eWT^I1VZG`BNEOE_Wae4It2`JPy(jXz@)Y(_*YmDnW2t5u++RuCJ>N8ly9Tal2H15b8#F4#;pD<RC%H#IMY_sBL9mZHm?v2EI@)vJGPInywqe9a~=~241{YFRq<8g=1(YHO&l52uRvOM49!vyF9X&jx`*&!ZFEYUd7w<e%aL3zz?k-^+F58<!Fru13E*1uvg=l;fu4gOTU{KOk?gm(-`TPaH)V888i8Z1EMa&w#FM%6rNN=Gx5zPGH4gUAPP<Q0Ix=RC{sjc8mSJ50WhVUfg}~Sl^PzkgCgeXnsbe$V*}`=$y7@_48zHEy}g>vOSYR`W5r%qw?i7@uoJuPhC?sN_-=|Lg|oFawqV$*T*zem%Sq4G0_jFYu`@mA!;p#Wst(zWc*Np1@OZhw<sAu!&dbcbnz<E~*|_k>A6zeZ$p6PVg@7=ykYX(KI)#b5OIT=ulY(yf(r&FevxJit|5II_PyPU6y3zkFI~ymWuh4J&Q5@jF6y3VBZRF#T*ZG&btg1n3xM5<L{zW$go6omzVQl<i>L_>Y2Q&6ZRz^*S9Hy<ZT$^lbXkJ^v0R!8(PtXr-HqE&YrlL^k>8?M1BK5Y;G7qgbmn9lQD<y8AG}4YTkA1Vz)HM#7<z%=RK}9C8r!?Nfb*nNUk0shzf`>sSbR+r>@M;uNGTEUXH(G7Z{88n$D&jRvU6~5HA7)8s3LH5jK(=0CPJmprx$OokME#}K;Mz22Aysg^?xF^2<?nlYS0Rst7miE5E1|`qJI*_;2=<CY2p?ru>I4*)Fb)Y93UJN8dKBQfS%51u)4ARFJ-L@-t)Ohya=e0ft5%hkS<66z=fCQfpsluBB{ru4Y>q3BMgLk3KaExjFrO3pYC(b~Y8i-eLtaZvo>-yFl6(|nSgukH4vYJ&`Lz~zS%q<RQ${*E7g#3vJJzMBY|?XGXd`g&EmPr%*(MEpWwMJ`=YwBj4Wq(%9lf=FBfW%|ycOjk0vLZW%`e3s9Mnz_9$Y!hw36OdCX9hq4P@7<@l%XRC@Bx!V!8TYVA8lXs!gsgKWi*y?`7#zsEZZ4-|4tSuJH2J*(@O?ommMGb0PA#@?xQqg!-|rTq7L-0xq9moM4!9Q1$+LD^}ganL$Xl$&`dxFJ+aY3JfHN)gnS;&L8-<D?}c^4?wao1>ku<Fs_E00$~)hDuqA`jF#45OUiv!P%pc}R&{l<aHWH0ALnT+9xJj_RchW6D=Sof2C5h1X^X?b)r%E2DlbAhz_Ga;ZsDiWUt>0Nz$&7TU*MiYlu@qM3z+Xkz9F#0W*mWgx1pkS%vp{4Ws5Rh=V>MPT&$-hsS=1W)8}wqC3b)iQhDa;qp&y$YzbI(O*MIKj2S=?$q-Ljyx<I&!l}V%-0pOoXZGE&;1#bRm!(tkNin0{;h1va)L~;XPwKRIxf5kM2I2aZLx!6Oe!h+bY??pf>z}9|Xpk=?x(_yG6_;V85T`(=O9%c1E@}$|mW}gK+qoY7a-QTIV;cy$3LDtGvVE*f4onv$x#g@L9t6Q|3Ep*h{U^WJe!2j`Z>#+u_ocy-U+fSm4Op1VRLli1rjxK&c9KPn7a17W+B6-ejGQCJY(>}I(jOD#B|>|ih%kWv&(o1|k6jiF<*;5U&#s6p4^QjxP$ApoKVRg?(kzfh{x{r9ZS^`QimDpiSL%%`#z{Z`MXL_WZS8yJ;<>eKYu^eyjG}ODWuiP1FskOeYw*YU1+!9eY@Uqx75=?%c^{3B=tXuXJ?XUBoj(RAa&^BMdrD4%Elwo?a+6-#rK+EB3+kd@?=Y(b&MMuWAGaT$6Wt99VP?a|b-$o+dM)t`aO!7_Jt_{Nt>QURHcoTcZoH9(9!+cP8RmiDUEbRFW=O!*b#RKy(&XeFU7QcYa)VX2`8w@m=w{2!Ka*sVuwm6DlNFf`FhN{t!FG+VOSIdpjac$9J54d75AU!Q9@e!n-_DKF10Zo$LeM1uX5_lM$n#A~zX&3lS?qk15p5y}QnZj(bjow=CYGFJus6HQ$jLr+9ff5tkOt^C=A}8`vz;0kZV6Fu<XYD=VaN}*<x#-G7YqYXdy1^PvX`)MeG2Mr<GYm`B948aj4p-0_;>H@{2c;;r@gj!&PrFB%Or#7x>>-TnY)}fFeu+#2ELDk75=-3fJggtxk}N$bax$}F#NscB%p^pHuBntpV72X(I!>GYK^yPfpcsW+|R$r@ODW;ks+3brjL6Y^i(pP$Bq(oX8?x3ZVjNNumhoGWK*^S0Otg20BHbf03jHE1~$y3EqPl8RNCsC@|wxXJz-gHSHwz*ZT97xyU#dp$D>;$-nA^O8`<dBz2svP8{uSU?+YVXw88XZT!^pS5dLpMHmwBLL4{owbk5Z8)-l1weLg~(F1qMgf?ejo1z`Ft7NlEh<?Ku7^i}5zJ9c}=Ause1>fLI)No@~GE^S;3C%uHaVsYDELyzc=@8@Eeqha)2$@9pZJQk*EmZ(d4^2!r_S;%{^7g57gXW|QNJgo38i)g3|Av{U`m^&7ql^zwbnCFnO4yx1`jpAmJMgGd9QdK$%uhb&3JE1lqo`ii%>1J=|M$`6K(A=0pX-k6RENh(i_J+51C+7MJZO?swU-9j?(b149zJC9hzX&X#g(?)%C;0s1LDgPAOy_ZypTw-N_8}Ck&Ga+5tE*uV4{05Hh<ou&ji@X45+k~xS$wW5BkS%OehX6Y#oc^Ew85YwxC!Ola=a1_p_vM%!!G~ZWFLK8kK13yBHisuHt#BG)Uv#{@!mVjcFZodroTGOqJ?cNap7K6O&YnM#T8-Y-o0$(jlQvlfT)vdg0~KX;s{XC$%v+>amjHy)6g<v=#bUHN=8IMYA%ccaOmBjb_IjcfZ0w&v)-3M58w#D7<~MF!McblOj1N$h(r_$0V2w2V{wS~?<>u^{o_dFKLVZohu%;BL-sBFU(sYtAVr{e=t}NS5dI((WOX9OgCD%2uV{UUbW;8kgFXkvQ_4cb%lFSSZ3{q8Ct~PHB8i@prYm2@<@}V29=RAu0;;X8{QZVE1Ha+o4D4HKo9SEb<>p&vDWrST%+Fsv2M7O2gBxr&o!elLCunIzR#tFtPeInBQEEN@PINuMg!6h3{jLa>`#xv4?}1#PeMPCmWKSYJgmn>S@J8;MQO#x2Y!$-$f9h?#>q7XOsphD=)*N-ynu+Vq8oIyA+TwD{iosb&hi}_6@2Mq<@lM`o3nN7*W^2Wq&w*N{i{^>w$fc3xhdve*!j?Y`agF6+=*FyU9tpFpUAh&=U5qmcUc<<XeDeyz5D2rY4-#a!FL(qc*YIb0aCUc7P01;9<)J?_aYtb9wNeZern_(+DDd!1zAD!L{x%N~cT&)`+fnKzR*er|bAWHPHhXmHl76pv<l1rGiyrL8wR4W&AjbWQ!oZCW`)R{ZZTTO2rURXJZcgYgI>rV|8}qQI^|OJPRf0YDTf#>Kd&uMZ>=wE^*UA#D3xcNhb|#h!A5S?`>y*H2G`Iy~Nbd&EBR5+4F%&BM;fic_>w)wWJu#wgBNW7sSF06XSl{g|&s)Oly+4zWa3I9!6Nc~x5l(qp4e4uBZxM{cY}Q#(HVVYc{g}+R)S`FO$auKkF=(v}1CYF#%aG4vapdQ~4k5O%AU+w&6U1Ww_PIMw4w%?VL4_5~X9*rtj6aV!+EGpPWr+G+Gz0)xqgt(~k4Cn)yPG_01Bq3V!WGwN5rp%WH;E}sBfyY)?lAQ4B|Qp-EPva$i00wM?f0=J#t76P`pBrbI<uy8r=3wpNoDdlnNHTVPc4-*Xvv!$qr%tk-(XKZcwdL9><|gQ2L1W9HvzmB^Z+fWqedT_zQfe!w|-svxdJyq_GLn^vodcjAe@w@A9#@{M76SNu^6EI(m<XboOwg&@ugWM!7tk*m)=28@&}igc@a6Xi@buXKBZKCF?yWCdBd>yW#eC=In@nw5Ozc)XL!^VPJz62U&rSWReJ_4RQo73oJw8{BC5X42Xtm@kNn!A;O2I{nTJTvEpgUEk^z--6$<G`JQIu<a?@_W>+UAKz6%kS+E$9BlT$6nkx2TQkE!8wFkHFeYhAqTn!(Dt|FNtMYyFTLMUrl17qOZKC!hq>Py!)M;@;m8p^ENoSA<%&CXPJuufV4xa5yqewP#pRxX!dz+cJsnLzER(1Ai?0Ne-D%YuGJMgn-NgE{7FqjNIeZZw%bKyc0YybOcPkPKnRnrn=HwgWef6W~H8d)-1Mb3k<fO`ts+;knqxpzb<g$=y%x7ffugbIC1DQEJxmD+g>-Ee*LtMJ+9vf5e=0U(#BdA<pGtNa@MzP@~TB>G|q~Sv%|ms!=G!}_|2}Co#Sx_2sr12oxaJ+)d`E})Th_jSnOk<z!|#_-*<Lwrk&^vo;3;xxPBE1v}uSi3wVQ#^9@psWIlKS2i>xG`u0iEv}B#`hA4X#L_nB1ld}w?8yg}8hgS;pg~e26vDwD7ZV1wra-572@32&yvJZNjueh$V>cge2AdB=?kzIv`;PGWo0O_9hzymG}0jd(*LGG%PuR`W2C!su-6dg0VKkImZ+Y<(gZT-m>ZoR@&`e#83EleubqkFzuVf&aWaZcv8Y}7NCh(8ZA)n8}6{I<F1%K`w2f7J3u9@=vshS-*?)l`OAWN;Oj4VESLi(4&NL~hb_Y)3nP?3j~{SCgl4cX+@@y`Ko6yBwwwSLJRl+C93yurP%FdKGvB?sVT(^v%QyHjTunwohREh>HEG0=a?s3)V+L3<YE!1E1L>+A6|N7z`!uOdT=Td4+I7Vdy7LsOHR@$KE)S(QRuDQ~wZwNT1F*KpZcKYi}axd;|Itr|@l8w4wO;iH4YMq=_GPj<YlfBua-~^A4Mzh|WaXCd=y=G<XthpbV1w03obeVxIa)-LJ8`n7EwCi0DE3QHEUg!>b2c_cN<UBXU*hO(--F;2|Ha$ki^+$TfPQ|BHrM<{CYefH|~C@S}R;l>{kIcxWYT!*oJD8S{;l%I(xeO1wCGmt;f@M__#u7=4LBbt=EQH=hQva#x`FV6wbGNTu0)u>qXJjq_N#Q<Fl*G&Q+N0Qux-(p?}9-@}rUvwR1ynD+Xky$QAhmozGx(#Lt&w$qvkcHGznhLl$LK!@C|$AA^5P9=7#%{OR}URwAQrwNamTc*UUppUL(+}6l_4>%i<3<$ugn^G74_Bsq`djf`Hmnindisx2=eWSD-DzOw|WvXlphd8BH<dCMb4C|keaq`3bIr+)p%NX|AYbZ;xihjIj%$V;}oEO4_C3?a05%>LS0%dLJA>?Y>k?`v|y#XX^KmZTzT?Zi8>M0jM*nvX$hW3YOEZz?)RJNx)&2QJ^^ipWhvELhH=^_U~KifY^rJti(USnzE?Sc6Xhi$l;;4Tbu(FFU~rbu&%&E+<0uB{%#G7T?*%kd}3)A4zemC?Z>9m5N;0HR+~<(<`p<hiyn9mgr(nSqzkR_>|(x)_1y>>b_`;%;uSN>8C0rIAg~F-{4LP7;Tif+71RGomse<^D1mtdoB&cS{a(jTLbAP&KQKKwd2MEFlhECaF!q_40!s1Y1YJQyDddHjC3-_goZ{x`Bp=`a-B{^Cz=?58JlHC~hGYBV0>dKWi=Rm#5N~g$$;naMhF$>eSVK>by6NwutMxByOqn(JU&}(jw#u;M*n9y~u^~Li#nMZa%~9(40Vp@_l<m6%7>@D5^kl@K*@^8w51VkU*sO)&K$AZI+fM*bYSC;u2DH80c5-84B)EGPnQuoa)#ENyCv5A7SrphJc6(2OAZRL|y#F-@1VyZ8FKhQE56nJczOktBxTmYtfmXISA>70Q@e@>dsuGFO0fsvN5}CZ6m!4^R2B62-&;wW%(U=lViZn?jTX!r3&Scgf-#gu%camw_tQ7YgC6fLkk>atYo{oYX|@=GwY!OXt%`W;z<j-X;pby4ZWn02J>R^bLr@GgvS*aLS}X7CPvz|D)4HC;C(VXi>&ot(SioV_fe(BX%Jvv6gol&Kx8Kq(B3qr*8fTzr)rRtHFv27R0_2pR;^0I`b{`ZVTwUu+L=ZH;Je2S3R*UE7&j=N*mkE2MMfRP1DDS&=pfW))0Y(Wc%~u4_3$D0y38Sfx}1PdVByV-ur9{J%9k2j%^8|~%_g+t2K=djp_pOS^G6XvZ`&k506>^H&*NsnlfW<u9}%&wn415KHUy;U%FiPbo;0Y+ZO8y?1PhqRUEvD=kS^5>IB?Df_|nyZ7%ETuKu13LLXqmg4a*pudK*#8zvcZd6E-i1RZ1|ZBNdz-7?`m(a<hSU*Gz7U2PV%{Vl3wox4etKeM+CSAiS~T1oNZ37@=E~^FmP^zJZVO@n8?f0$vP$hy|BQRM_9I)AnA~^_&J81%T{+JK{i^!j_ZXw$HkrMCpc49}s$khXY!hBJ2mpeZyrU)Lw=QLGsm+T71aAr_q1kwa)Pv0Ne4|Ha`+$t{WEkYO}XP#vom0aH2u!I8GnTm1D5S%jEWEGJ|vm9DV?+StJUi0HFY(0DNB|15c%6*U<qacxn!4SIJ{C2?_M3S-jQS_seI*78xn6IzY65+Zt%}P%{vRum=+2643==2-Vw2+6mI~V+$Jb%B$FCFEnDorX#dVwTgwTPM~Jc6k`g1h=obT4G|$wn%om8f!jY=2NQ~YNC=VP&QBnF0PqR)i8?5Qun-|ILWF5o1dOv*r;fmYWH2E%!Noz?f&K8t_8^3MNCtop674(Em(<JvEd8^XyVDRcIl|wOY1zqwdLIt4kqCg!k1L3%(Jg{bm=HGGKCK;XFdhJ%NHiGiX>`UD6BM?DJj8^M<GF!6a3_w#Cp!V-K|6N(;uAXKLsa~c*->)1DXeZ{6(Yo82|*$x(7gnt1Zk@!F6^8DaTWGwmS_YI!NK;COPt<XhO(QFnU#S43y1k5WJHtLWx-7;y6$t#DFI=d(EI#U7mIiZ_nWEYtbHJ;qb1Ps24^Be_?W2Z+c1957VAS5G_fFdzhBZVA|z~<n8gH?3Arz!(;4Rp6TuL1hzTOF5hk+0hekylWb7soPa_tzX1Gc8Q4mhz13S|V9f--9;^GLE7?<1JuO-kjyojxcXdqKX^B`MT=0+ld7(|G9LKf0F+J^|FI55IqJ@nCzAz%j`6$3AQ162f7%{U+efE33}NXB&)$%DgviN5DprRS6sljxYTa3U8HIb{#==;`I-v)ns#@N&k(&s)QdXZ#|3p~*s+VWbiBG?N6k5$XfNl?dCxjzeo8h#$gZG2s~<HZz6#4f8OQaJ7%f#})=*M?wn>4iAq>*d7M)%Mrs}d^scUwuv?9T~roYf@_S1g>NFT^5I7ISlD}w8+YYfVyMOfhJmPa$SbeuladHPxGW@;O^CZ-Qaba%;)2YMsd!3B1Ko_6q~-gZ7Cv_1n@|Wr1Owmj4(*JX6{r)O2Q#FZ7%<$frQ()mcrH-(d#QdZ)+^e*s~e8dL-Y%LIx$}>lGSoO)XB?H43T;^s%sey@Rr1E#ya5pJOb#XCTbdKfLzfiA-QgEbG*wK!H5qJjl#T>tBP(08>c5B;5Pl3GKV>hp^Ti6ui#v)NR5rkG6oR^KgKp`xCHOudBBABn}_@RFbude%HspZ6e-%*H$EC_F$k7ZxctmF?Y|<1^7C5?5a>5CdcE@nMHnM%SYATz(w&z%-69eEOoD#iVt1u>Ks`}Z<FUkp=a`G<8%<W#C2ea4l)6y51G^!ZTa5;*{hPraUb47bTtb*asZ|bqr?q``V~Wg}3vgFzWM$Hc%TE8PmCLQ~tSBtk=Oc|Gct@iL<86<$L?{ROCm$Y1*)<TYSr&_l(FWw^;`3O-5{?}N_F^-Mw;)72mpiL5oj{FUl-Z};{VQRW%(ueF{5BL24fGfaVf`X|5<(_yAle5W1zLOTX(=p#f(<xohN1Eqd=j>ncwPBmm9E(esRGzn#(l;4Y6Xc+e%W8uC8uU~r*!zKw<{po-<ZMnDi$SGtae#$2W`&qTIzQZY&BL|GSNwc?qP^yT*&w~CeNb;LwhWnjJ^dR6euT%au4w0T^Gy+%Lk@3aN*?tfT~=xzLAoUNAHMgzCM+ylx_{tK<s-)igx-966T_rQ~gQ=X*!+Vc2KxvX`JPp?c=F#b;B?P*qky-Aq`m<znxYK1E%oPBHn#mE0o3oPyg4@g#Jh;$i_BEw|HGw#4e3x%vcH-ZYRFPAkG=tmF!?K`@m1>iDCGyP~}J7LRTFFd^au}5&T*|AM6B6?FoQMM0%wTOfpbZ`0_Iy$YAiS9G_prHYwBxmyjr>oIyT}Rb`weA7gZBEDf2#{wNu%G5Ne&vNJ`=9N@e+yChMRNopKL>%}Z|nX;U`{TEWz22SX`>Y)%wTtPsQC<1c>^3mz)ZRB}HNv`?k{)#=1QY8I<NQFV=*x#8~;k-oMBJv<Ho)2Hp^9B-%9AGatU3oBi${ZgOZU!EQNAexV&2sviCSWWtnI0rW)V74!3sP!O>;KK5mn1-3oBMs<bOAgYWm{w6z#<|AfIz8<n=HFfjWB3BWbiHJ$bu1#&ZF>Yql=1?=n#1R8e26ras%OoXlKXzoZ7OG`lM_b$G7#sc~6kQ>kV9y#1`x!A*;>rMSuCC0;#%?(4H?qFA&^bf`5*rVq6oHVpL+kn3ZfWCf2tTMY|>LRQ7jZE_B_fS#XAPJ9LSNVsNiGKA?Rli&HwsqKbOQ4U~|wSh(6yTypzO3*8+JVmKl`-xNJ_F{~PLzyVteA~!U$hrq;dx4nm+Qq$?8^SLxG?$Bch<9|CK1c&tI>tH~1LOR!jeR#2F!*+?E5vW8Sq2;xg#pp5bLydk)($oc$*QcYm<be#+VW7ILfrnV;H)=R66j<I~>{j^>^aN?cMO?LKf;i$Z2U9Jrz-FG^R`V2=_ku;G<0)X$+tvi<lc~0H#eSv)5h|YEsd2R&_Dv_sS;eHXoC@|By7@QEphu8}Jcq7s--?5Co0a8249{ttvq9szY16PT5VPWF&NGtWaahb@8J9uUCzr;A`P(!o+zSh0n*E$UpJRo9by~UZ1*SENP4e@$X&%$AIFH0ptap2g&pTZy>n~&Um%YxJIdc#8Fabv9;5vd304^d3f+zS~IZO$w$VL=W8p-)PaIcaRQ}cB@vL;j|{Btv5ajPbwVtv`>>I0djd@<ir9qvZb8UzI~kWtd=H&iUpE8rbF-h@NAI%SuzfH@kvNfQ7El*T!jhxifxRXDS^Fl9L`_OjEr8E{9#5!)1Q#l%V_;S8H#R|FyvBB-HkWr(4adE%akLtL|ZNDCttvA7<v@zevn#3U^{&YJDyBWE?Rs-?Sx&rD_km|Y%N3Jhw4^o}fMCGpONfc!<lfhkexWQaNPji*5miA&%FZT!N{&s;25U)ZhCgzMs8Ud@x-R8K289fJM<>Nwyt-69fRY7W-Uokw)%f4fkhMsIx;FYBSDIKRjY{g$G8rMRGP2I$7Q>{klI`uqhtP3JB^nya&7$dEf`z-KRVa2<^>w$Pwzzb=Vza4ZGcum@6<t(h~kdJMA&K?CdcKD6UOL;Ng>yN1}L9XssA)gmb{>yajc;9f)Ef}NfL$O{YWCXWCc9%nSHe%A&cHX!cVm^4)-UWyZ6PCi)4^x}k(v<Lx$yVG=Wc!d+21ot!8N+^h8(SsNA$LUEL@qF8LxUi5m#(*XtD_xIs_*f@C_PF}4QnhH~$AJ?itmfsHa1}F{1ooM~{evFb={7Gmka6HJee}+w+*b)CTly~n^c%R`JJIMv6P(J$B8shz|4B({H-4?mX2=o1w{AIa@{TobG4ty@+Fkia>oD)6NcF3oFaR;b##IT_2JRLZB`6Wkj(*26adgvma3Tv7-?A#h>9D606aETkh&9)Ioif(b(+IHoUq_~PGmqGM)ha2t+LcVv+eG|v=!vV}7WY7Kh{ff^X4Vzi`sDJTIHyZ0(Y?`$HTdwE;;v9ZJV|$nk=@alKPw^cj*XO?Y=bCq-0SB*sepwgco;9?Np#I(#QmS?l-FWUnmn~-afKPY-3X|}hA^yqRL6MOK1=Qk9T!;^F|g3=GY~<|!;EZYz`d&h@}n$6Ww?s?B>M5go#4+zN~lo7+!FI8^AFW$<ug;4UBbA0^z-UCw%z8kszWQ^7eT$P<;$41Z#vsbo*~y=_{X@+g9X3&#)`Uw8KoQRTV53!#HsEJceamo*bS1gsu2T!RV1U&gLJ9((YF$Wb_i2|YZ0mLiInRI<Np8}e(HEiiWmP!ENWdjRC5mk(4B<@n7u0JOBQEMlI@Y^@hvT5F+j-X0j9%_<qRYqI**<;9-`{`(XzWY^nxJR|5?l<Srig@+V&5hS2!+O`|(hf&2x!gt`#H@AUYx}L1Cnjjix`0@&g^)D}O6kbH#oUx=h@fKHl(6eE9JWs-{^@J1&dawMlRJC=f;;uuh4RNdEfxg&d#J9R`KX0D)=hv(<{1*l_qi&qh5tXbSEeT#ZZNZZa?XFj@bMB9COz_Re`8T86KMxBn95;lj7ZPi%CX!s{shlub%LH&$+w_)$45XI!|wpUA`f^Q-#QvezYS@Ng8GaJ-PV_=kR!JWke>Y!Hb02gN&nU8gLVBAC9k!fP%~;=aa@h`+6Xj=U~<*5cb7^i-PhMa1J9Z}8W0$l+qLBsGqM<Oh2=DSJ!f46~6+*LiEI@gTVl_^dOHo8(bEM5*@@e<vEQEC2|u#?<MxUF8N$LV|BFuU&u<xoHt)*Q8n|zDkud1l}>I>|2^HGz*Kc40fu&WinO6k3^LCtKd&H_JK7lxRW%bGHL!N2{v?fF1AJd#VI+kVJ`e#pC(NG#=~O?GL6*Bm4^ldTn}k<i7u1gh*ny>9=P4{_5bcdRYcNg=EekTz+{*7SXHYJ@wr5gaUv+B-xeV;_Fy^Tdv(BbP5-EY`7{2va`2U*IE^T280AP)nft4x8^e#c?u_7%wB<&_6Viguj#dG=5bznR&~t@Om!TJ7DFmAq1e{ddc0^!<zi2x<u?XAd3%EG17;Pah{EQ?xu3xQ&=YU%tzg;WQEw8{E{!89e|0NcBtHN+gW1A@%cffR3r!j{rbMskP6@ngJBqI+2K+)een!0<TK1`;)|M6ZFQC|FjKJcTybdJne;#vk<V2_~uf#(#R>O1RF%pfw*2Vm+;ecbu8`nPb!(85F!kguViSKk*?&BS<;L^61fb=m;}Z*46@7u6`^jU{3R2iA7yAF*Z<Fm)I|Ft^D7)Mx8B2aFhiAi?knsOUyTW!mnG2i8r-C2_|qO=aP?Zm0(Po^6`0hYwwR+YY>8@iz88OD#R?Hz}m#H#Oi^=Z%_`x%FE(r}<*=D*L-vlb&^`kV{RkC1^l%lPzJ-(&VJea4Ma~Go_iePyAxPk_3n!l_EX0+`DC8kACW0Tx$3or;P(Lz?2a_y_%=R2pCcR<Vl1SlcgnEkU$tRAE+WkOuzu=A&(m5<S=C@Fp&h_sgWo|$kClfLBc4%bYD~tyLq0(6CAwTZrAODD6C#3c+4aC5c`pkOeo}G+q{<)Wvmd#<l#Wt32|TpA$1@iqnE~G{|^R$Mv5pzh_h+3W&FT-D2Sb(-QuOQxU8n2Z4i5Cs|JIleGjRR(&VJ}d8ln=sW@2TKrBQO6Y5M@ya}?B@}Q<3qn)BAEV&LUrvnS?hl8NO;oMoyZCZy)x_!>jE)`hw&~4WbdO}PYB|mHtuVjZ+VJI8+m>N6PirpGobbb0HeFMa~0;)|BJV)Sarl<`t%rF-s&4hp=EDjO_X(YrmlW0mvu>PT7AAM+x|JIP-Ohi>3MS8X3;BAu3+&^4)clXZ7@6DA9-{K5ojE`X63#bFD1G57Z8O$YWQl<r`u!otFb0}L}bd|A4$kx3QFc=0*9U>ku!@~mx0In5Q?R;p62+L3%9#GjrM5Q<ag5kkqr5geZETA&wgZ#rEwXM=EFpo$Zv!^wl4^D>1IoFrhp-96D{qEwbI~Q`6<?=pW=vkJ&yd*?jT$zkJN?lWb^UD7A81cLi)5bJbhzSgn)?>v_E&QJo6Ac_Hbe~a99VRJ$8RM)mGVwq`gNyu^|B?Cxw&M5^5G1B$0mOdC1qcy5L_Cs-gk*mz>h6!6bIv)|8VY@M`lBz@M}z$ascmni6m)t;LPUx$v_7LtOh8x`re8awb$228C2@9REq7+q9!#!26*e9Ve<Kxu758@d2FXAv?4%IWfjWFe1P>4s4iL5(EW>1=h`@j+rI(^1;y?o8y<d6hy?_P71YK$Dh{y9m0tfeQsMuOZzyt;gzp~=S|1f2P1Ox>U5sUV}xNE)B<pc!`?_0`9F*X2%TW!43O6D&}NPzI5>u+*}zN^3jMkME)-8s-aq=>{vW3twl0m+zFkB^Rq_!O9M20%m_+`3=@5JP4YQGZ4t0%7q#1#~d@$52End}iQ+%tS{rKmi9(L^?3=EUjQ@P+@XzNKul-gXSc3_u#J3i^N&K(yvT5;rQgxyQE&2FccU3pmj=#KLSL<#1;$_H@bY<?++kURMZIXiBD&KIpo|!bP<^VJ2`r25To~_^oSZZrDIy3M)|bfeimh48fzOy@k`oT=vZo<Iag1#nZmyE^W{r#GOTPu=EM*jz*Z?UK!6J%C?XXPAUK$Sc#w$yA1QzaARvJYAUKFjfS7>c-D4pFV}yVJ8<@Za3ZQ@?a;JFT-%^+IDULs*tatw3IP08P#!IVLYv<o<zs_l`$7(OV*ynq6`chV(7yq2H(irdc`B?sq|JP2(_3w@GBbL|gf5mTlb*C3&`_#WidL2(X-%jZi&-n7?zyHP7>#Xu0`~UmLTi>btD<`)0F|C!(E1lkof8r@ErB9{1jq*;n_&%P|qx5%KC#_#G{)wl*^lI&_^FKa~(;rKFE0uQs+ga!AcY7W8Puj6c`ccM8XY||hN_ScRRw}QI^UfPxR{DRdtdHlk*JW2qr^kw|$N2KGmG!#yr&ikO63;5Dee3h<%cs=No?ajP`j|rN(t3@4A-#VqewS_~bzCX5K3{f~^5U2EtL(Qk*8lqWUH<%9ZKal8pV(4)r=>PF`;Ct+#P+01qDN?+6kbQUB%Uu{Jj9MeW#$ftZC5WwgDOI%OY8|)X!pC&fJlctrsMx}F7`Ki`}iwa7dIP)>}BiQ$JMS&m|+UtU)EZE=;U?ua`&j(h0bd7KF34htM`&xMRG0`L)vJZT%l=kDEMH#x_`IuU$fDLv$=0<N@>QQj=sCZpD7emo3o`Yl*wq7a%T76GsU@t?q*&FJH$xf<fkxKB!_W%=*a1+A%sPpJCkz;$<!ZW>JC!skY0wZgm^*<h{UnkhZ5IW*e-@`%C1z(Dj1;G=!C5!$QKrvjgQtx$vihZ<Kja{Yjl6*lk!g39h~+yH{0B%<8#ORjPoM{BhdzW>JlcMl8G`|!p?-<M{Nja6N(;H2#Cj}V{Q<}VW!}rI#I{obf}2AY(1T|Dsha^xrH*q>=>sh_%ejeE2}?HO&h9X!%eni`0(-ZlWAFTPBbJ}p>>a=(2_36FJOhb+32J#56#MmX(Y@eNxV7Ai?oX*;Yg(R@yBt@rRE?-VG@p%Km9!L(h*H_9+ybjo>^&gmLwgmBQ#|mO6;~wvoOuX>k`iqrZa8j2&5#5TiCGVJgr?)rH&TW31f3oE~Ji^{9|+DaWsd9J4Pv+jxyQ`U((vl15&S?%^W{`snHEZ!|&f&8Jf;&XMF#-$eK5r(-;diRWuq}G<w6S+G2^2;X~7~hY1OJN@p+Il>Aj@MOvEv>wk30#w5u_m}FG~rP%W=oEN@1(X{;W?hW)oJ%{gQii<w}eOM4xZ{}RZ4~_J?<=mL0Lcd~^^W*rig>Kent<YP$a{>$1fgp)u3@5HxzkZZ!pwCaJDNA~-(7QsFC0`-etdPqQldwvy<nnfjWi|WhaDQzIn}_sWuClaCK@ufw><Wc0Yr{3hI5@gCbD8Q3lP4DDU6{6Lr!_L@v55$ekLAG^0p%P$ItT<IsM0hB#OYiX<pQ+})Yu0lX$t32Na0+XMNt&h{d#gA>3LKZj!J5dL+ixQeRK@96>3&lnu4PPB{0v#F`25&6EHlWfD$O`qR?FlU$)2>?4|T<qSjC}m2EWkq^yZ3N_sy4CYdhDSs6^yP}GD$it%T?PlGP^ffwvNt2>g#gi7TxKB|tC>2x|&M?$ATy3)aja{g#++~qpt;>zgH%T`9zp#15J57ijRO^xM?2~bw}vGm8^BvPDZU7crjE+Q7N`aYpdo|g~d%M|J`6mi7zMLcc3gtc#s`Gu0lLgC<$BrH=DlO!OSA(AK&DKlEJ%M=O+&{(_redU~C=(_R)f|G<X+W8bFv1fg9L**=O>40+V3g2P@S!{XJp-^8iGfmUP=#;R%1X61X(zI!+!8J5AM9j*BuFSJCFLz%Vr@>mIRgJ2u_xXH2RZmq%2j$Ty54V{-+T_t7aYq3%NL*^nxs)}iDO3NFhpy%chqE}IWx4B`7#!6?AlQ(vh6fp5Lo-NJU$h64NHmaeNFoIUivIGrx16&q6J~jpn{;&i^*Z{ZD|p-lj_wF0Pd@G8uf+=`Hov@hk+67qP4Y{O&o4QCvV%Y%5NK+4F;^*<=;BRyZ(UQXCJTrHs8xUUTiw${0n|M;s59kqVHd|)oQP2rMOj|OnH;O8c72>>YF0>MUHT%qE{~d&v`nw7ucrKI>vQ3}OS+~vJ&U3ysw=83Q&$*@!b}b`btp#^W}>7`rdiz88TN9<(pBVL!Xz4elh8nt@=HKH>M~MWc$qFeU0&|!rjna_nowqm1}&k1gjD7TlZpFW*C*7fXL%@+%QKN&jrp7NLMgSWs?!U-Pk%z8sVN2I(b5A<N{yRbj{N6+Ql6l<$FQ+lrN`4b>e9m)v4rlV`$s6Xb1r&&)i%}_+Yao!y?YybY|>h#Z2Psx^&||%6XTR@Xf`D6u+9zFnss5)z1fPSlC~YS$C}hM*?FWtrOWB8gsn-4opr~mWYNAmi8+><mFCP8{Mq7x@AKSTQW}o0vJ#zMN$YRo6n7bw42-IBV3Ltv6wTTs`wAt=H8!8aER4?jwS{?JbzUZ;X-;z2^|z*&R#I!Rg1Tom-NKgIjSgGHx_acA$M&I+nXE0HW0Hfpb7v4Ke_qQpdcB`ww-ibZvilOrVfT2vMNCFGY1bt`_KkJ5O;hCv^NY!5(uKu@4@9Q|0>)wmQp^@QWwM9_y>Jo=Nl5XKxn4+NZacERC~T`;JPF~HkW&3gO&3Bun%5qC(<#n9))5{ulTbb@RGreX(6$t-#HH+U@$fZfQ9*P)cV!E#$k<y@kFo1=j8P4O4;wjTb<`507;ZR`3qOOpRX4*u-(lC5pJ`t9s6dfT2*<_+m92bP9py-|4g~^TQNDCQ4dWiZM_<_jfk=-sdB{(y8d7*R9_)HiCQBM8eE24z>@@8{oFCIvI5(y|ZBRlP3LlThG&<<Q8g$`wG^}4N7@DVX8j14Emp<Dm-JXnyoq2-D4Dn%(U@#aMkC-XwnIq_!D<-rAJso5Rko*7wq5;JOhze&hf`<wu7+fOMOhJx3mnv_%JrFEDt|?P2i_X`Su~hi=YroEEF_jG*Dkx&D(JhTN;`?^NKhpTKQflqI3>8c`EI9s%>7`iWDq{l#i3U0$g6j@EN`~mSVIm@eMiN8`k{x_P+z1~LfapGhO9s(~T<Gk;!UT?9m|y`uR28t#15$^us-uNWOh`mbMC1t+ERf>0TEnadqza@Ee5L(KYs5e4rFizG!>PAg>(!@MS>N7^uf>wa=~Ghs)8aZKc8Tqs(?+is`?QkQmhvZUD<4w#IQ?DDI<K77tH(};%L}DXIq8kFPOq|J_v*2Jb=me>X(_gKN;@A$|4FHZ7r)O+vD<4ayb@YT>9sEJPZ*`e{Wi}3c%zgt`n_Hyh3gM(d%SLAyOc1##&+K5Rl*9Zy*lLUg!$t}T17CyAX8LCAOQn+ZBjEOQ>I9a?<7jDI``j7xdOv@d~eqAA3AeSyX%b6o6w|T=w^iZr?=ZMW~R`1CqH4*QW0hJq=Hd#$MHavWpljrDvnOfFn&B9j}$%lmpK0XYU!*}UUvr+6+D0d@qj@EU+<k><*ifB$M(NUi(7uBH{zeR>8+2c*Lv-h5HBB2i0VcyYz_AhBUK5r4=~y=mj5{3vD(owvde~(&@E)mG#T?*)o+;*H2x_Syn^(UJ|-=-$(T8=?54@H=d|>^P1789H|ts%Yi8s8G)=BxXj+D*Rc1y0w+dC0Ckw%})=8z6b=HlBU8<UGm5p<Z+zd^j(u(nocuXUnurI~eGRz2iXMB*;e#MtM^;j*&bKdH7-bx=&dvAmM>hP9gTkUM1^h!E0mJ))}Y2kdZw_+(NmX}&wXXSh>Qz&yPo-tU5(;a<eHaH}Uw2`heZWiIPE{l)0D(@~^{SV{d0s#S=DiAJIEMRz~laYy{d!eUuh65NK4;tY`q+Tx(QATFESl+WdW6j!{960N!S(^SNS{TKV-I6&zk*O`2Sr|2inzFQo@@NZt&&RW-J<$S$*sL8=$ev7rNtq~WPj&z!=Z-@)A;q1;99a;_Nk>t%;K`YzqNCeY@8ZIfIk}Rls6u6G10$m0Dvq;la>R91z<By(VllaJkijO3G^i-^Y&VfIr9Hwtp|I$Xf`1}iB$C{fXL5;1Rn8X3OLqkd0c=cF<&iMbNF0#N;GsQUEQHCQ4bUB%u&d|t*q*znWHhXmr5XVU015L@04O4nPeme`I1Q61_#V^)i`9xyWW?Ag%2F(5lwn|C0AK(B06+i$vbr5r!iI>Xwqy?<xAOH<V_{rnoG4jE)ms_XLUrTg0SrC7%ROPEI4VP=?=h6?^L?ChWJ}zveK814vRn*w8qOD)!ISku+vu8K`|>BVOF_X6Ty?KTIcUT%YE1OKihDuUx-^Rf8K%dTjrmEFn`7zHegvs2U-NP;SMvuB&9blos1tJyJs1&yL}x>dzzYzo*P~QA{*n&%I#=%UyKY0GC|SKdD0c-zK@{$KNi?NvVs=bMCXSpmJyr8DeoW0_ig%uBkT9fzr|GO$rC(h`BVA&3-77SR1r%g9r~3Pm-_*N_5*sZ<ixAAs+C(;0!7^5{FqL_&*9vtCif?ng-@KD5KrompjItsv(747l4jL>ic+?~Fh(|099}U83aPgz6n`<cE{TvLkt<9?Mj;mwYniZmJ<KX^y=G1<yd@cCDn?`@0T0=Ahg{LNOZu<-TT1&szv<7k`>V!f@8|F-D=!F_cF-sSlcBncG3TfDsD=+L2#Z6D7VAgc^C5z)>AxegC%!tj?hAL!d^e2M1Xc0vdCx0w*`d!nJeSWnCGx|1~&pEi@lQ^wDM|?7M4Dp55kzL%->M-hlu$0+d!Xa*kqq~7v2VDggfm(5-MKdT(AWNu?1W<-0D>FjC*5gUl`lhL-fn>x@a=ME$V?|MKc`6?PryLZ8i1X!LwJ{cgFkxQ{>L8+p$RRr|jU|H|q3OYfD;&>$`vQ6sLTd?(3$e0%NU9T+#ZEv&L-LaYay!wR6xJ`~s|WtgTCLG2Ylb~x$cN%w983sC@;GV-q`Pcp;!30{oL~Ef<)0uQk6rDFxxt??I2$RwQ8764oTQcrL^*q}bR{0Cgqr?$V)}M6Xds%O%YUZQ(IrAS3OxluBIN3d{#d4vVi3Ce8*0~8$<{lPEHN}r-x*B&6#UcbxHISmw^7-aTR|8KRrUdeFhlQ-A3s_rvs*tKv3=B(5deaWl2(9&huH`KziZ5a8)>!!#oc$HW*Na4iFYL4C}n7_0n87~$SiFF16Pw=Mt;lY|L=Q}?ml(*ag*6DWEk$h_yNUWt1pgAn~I9|-)P_Pa|+S)X;42>Y(Pfm2l4Pe=wm%eV)MVFzH37U*X-=2I~8T?&J#tw&l<3r@bPfbBFqjbC4o5X{E%~Hl!;M7GgUKFYU&;H=i(?Z9IZ-X9rB%@Jy-1bJWs41OsJ+N;uvZ+DjeLC2qn5~c6x6`%QTub?=5GUi?|>~ww?vQ5}BK@8&eYXy`lkbjM$}S+)U8-S-FwRlF0Gses<ndN*kB4Wj7wVmQ)92dchu2_Km8tFlLXE9qS6j89Of$svPe~lrpQ+X`G4sJ)09Z=)a60TYa|Gq+|wv&qow;%Q5Zbku%7r0eZ|V&H6%XPDQuScgl-$v@a~vu**5G1>v}p3d7z)!7orktUtFnB&3|La!H<sC?C*18qMDC`Ygyp`cN5KT{$3RvszXnoSXw*tJmYP`;>u3b!?yx1alhd2nnT%3-b9l%t;amV2vO8|4UtGy+gL<f#1v36C=e=s5|NsA#dkTT7j;nV+*qEkTKr<Ax4!lZMB?7=bAd4<0cHvmtt;i*>5W|6q6=oQyrjOUHw7E?jx{x&_1(6a)+-dE~OOhV)Q922?Q3($vi;wTHaGOSsI5e3HpM+^9!C#iU?jYRFcGN8G^uq%#Y<M0F+(p8cZKQwF|)5VU-5Q_-`L3SV+f;se&)tc$%c4GI1De&-U+lL8*Ux`R#^;6vkN5-zGz$<X;!gz#nDg^=EDu^?7icp9xWm1c4*k&#_)QPmV=mHDPMCd#{?u``aiKk_M*|THJA*#sPs$;=}WkohEE!vd_}x3@rA?M_NaB8~3QGk^Ov_`<3H_TjlIN3+MB-jfrOsu6ObmI5PlfwyqM>v^yW60-qsWhZ-s9@pbK>vU?Z6QKj~4aBpm&Njt);wWBoahO`=oAhfhp`S@h?_#z4pSBJV4uY7)3{AsiZ^u*{(YHQI(2~yUDM{&PQSF~$6u-;vLZDq`O4nw|3{$0k5Q9uY}oq$OZ-7~OdL8n{*G4z><zZTpyIv9{>=-f{O5lIg+5zLolqQh_DM1Hv;1DfdDBmMsNF!tH*2DCv*HYZh$5h%C0-NB&_la5P+?0brM&WoU8*|;1t0L9M-k*~}W;v_3T1ylgP@<0!uRv4oq_aG)my@iflK9$rLmt#8a#RK)L_^44a;2Ru|{AGO@mNchDAI@m8<%;h?Ev%ukwY656x&wjJd_nn&@b_3_fTe(6WJFNd>_P<WJ(E?XBOa2en1x?yPpQHJTVN-;atB3;hg3e$@CgY6_<$=S4x`0(e4eZ12w}u`=$t8@%ejbjt`g&t+!XsblawFgYE0dROq6>CRIZtlGki0ACBSe-1};%p1)mp@x?tEy&(e+@?C)z*keNy#D@g)}Rl@}OzgfdU(j@ep{(B~}Qw!sblqT1{aijLV=yKfCiu)x-%ntClbx^EJGIR@&X1PqC^%}oLlLb04x}=^g@aWtzH*K{mbE>@UJwa3|-?aq3n@s7K-<mWfJ+-6G;1@`^0`**knv4320EOH10YGolpv*f^G)l<hsVKOop8dOC6o-*KF7wul8_AQ3ZLI{WY~!3ZeBhtQxA;&-Hh%uEl?^pSXy3^^)$y~lJk_ws<P{-UF9PDXu@MSpV6d$0bOn@aB~$s=#R_ppR0)b_%@qwodEu)|J^f;L^HY0Fg{t`M^RMG)GY)eN`@aCxf-zLMHRV-rF1@|PGSTl?#@(p9y@4p)lyLV?y1W3s6lPH}TMV7LWENyHK*Xc&-R(sxgmYvFFQmB=Feh)IgIZ`I=311{U1ZwtkBB-u&xuw1-p+*V1uLkS;Au1=4bk*X$W}OmX?n62U$<)YgwuA-uVa}XN7W6z`M#Dqx9=zP&vWr*&Zu9y%+jtQ!h+9n`awoZ4($bVUvd4h=NP1ecZYjzwg?rk^Zm%sW#Q%VN(?Ep4w1nApcjaNrlsQ5Sri^ux^$kz2}9YRt~{3(bCg8pfn+>szLDot28%OpL^ytCJvD?=Qj*`m8Wshw=Fp2u4{7O*L(Qew1Y>zLRhWp2XMF(eDZ?j1n5q%FyM6cav+?H7*Q|qpqYz1}W?oN)c#?gT$nOviTS0j><4;rL<<$!ZOm_r$I-l!kj?u_0rHNr*O{rxS(%nC2Z}lK>ViNk~5r@d_9z(t$L_SFYpno_opbHK>Vfwc6*6T^Oq=Y1Zd-POJxPpsYkBMEP2D5F}a`Fy7&O}}=M?V%NMF()jPs|(pd!0JVAi#M2C9uxTElyRiMV9t~pAXqyVMOl!OikG1oF<mOb5qN^wRy<rvxCnsP|}H;6J~v&EyPPzX|by{K5sNPYv*EC@8>PtsT>hegdo<sC=0I;m+XR0G5fH8-d4A#y3V#dDA4Gk5rD+(-?@}42MSY3lwk)kLO;D7CPAOUd6<J;qE_EE2y{cu61>c-q&U8<P=mHU!K;{c6Qr2raUbvlY!!tgP1bg}ll2!}K!7eAfVl>II1M%GOJfs(a5xpjkhe{X@24$Sa6y2ju9lQ{dVfGd9#c?WklT3CyxdXcf84m_9T`iHAGLBBkNKP=xrXX)h`BeTZ!ZU2ur=|CpI&VySoe4;B`obP<^r?{7X0o!AP@PFWFWco!{KVS0d4hycyo>3-FzQ3Lk!TW#H&nYt6GpEbL$yK7eX5T_{IXmd`-A2>A=N{qM4U1iQr(1cVa=h!*u<Yv}3fDD@|r1L?FqN?NRE-DD<xkyo*KU5G(jaEur}r=w;EW*^Y~Nf@1;F%3cgzG_JWz8Nn$xFt%G*Cwt}yI5P505y{R|<>X|aRAr)(f5Gf*HS$GbBfDaOpC_VFmNm2(Q=iwR9A%C3qO$Z~P}B2X*65I^sk@vWg8Cc@C`5WP>=3+{Ag5xaR?xDu;^WQriu#!oP?<-dJ(~^o*hkELI~Ul`nNoNv8GtVAJJWu*)}UBueoJ)-EpG1qEWk*rvS_Bd*QA+x>m9!`FSrupVzKq$Aj@NmDTHL;CvEAHw8DyJq27<#$I?xv9A$E@eg+M<xf^e+14LYWGOe&`P^fz%^7t7>vQ=s`qBXFWWPYBDPlfsMqTD=@@{}^zOjrBRXcwVx+jw0!rhJdsg6V!~sFOb`T-w?DF<|57Df7&z5`LFYD)3_AY)YzX%mOgtD7PH}<aIZF+=Bo6TNkw$y;&&6u)&6qL}0G%0BAW9?`}|b12BJt{B;#!e^Z{4tx}w3p_&!r#5~s-l<+YXRL2E~&wDB0%v?EvA|AyIgM6E1cR5uYHR6QDe9j_62~&DI#w6|=n`4j~a;k^bw}3ok<wBEY53dQli3ra`U^o`{v^_>c{|v-s#SF;5-vnW&$YnpIT9;^Ty$^cqkbrYPo*S_9dM<vn7*NXjatG|75}36MY)>x`J6i@@@l=DH@F3cul(K6nG9(|s7SQHYpny`|k?=z)pSOTDL8!6oc#4aQ3!M9<7*68lWG1hcamZ0vT9ylkIL<;!Og>L|!8!9#hEY)N^xW_`D%q%F8FnC7BEq*jv&v<hGb9TFwjKY>aNA^<{krs*x!MG{>o0Dp=wt^%L-g-jnSC}C6tY2vye(RY5{C+5HmNCa(FwGGg;pH)J3lKOQIeJGUkGDbtZ>fhKkPY0WEq{~=bigx*dbo(nizh42zk!$@L?`u2S^he{qTL?^S}}o;Aubsi#21ojQ%f_C^)DJY=RwUbkAmR0lg<Z(t_r5m;*7s7-h6t3Oq?8tm}t{!pTl^@-_KDs!ih}fySiPkc;@t9BEZ}7nax@r@+tNA@oOrSjbf<7Sof-lxCKRpGiAoxt|AA(p#y=xSx+OX$kWYF*UM^-jcmd9jR;78eqR-B33)o8|g=*{~4^Zf}ekLitno~lp-ZL<WMa40&WFu+~%i!Ipu8g>JDEqT-RiPcvd(#Vo;jhl?NKdGyDmv@S0buAL+(|nMyS+V}=*vp-+gEIMT&2Lx@WYq3zq+icT#4+!B2dR^|0qEilsx_-lQ_2p@?U%Vx%%wEtpjWB#wXI=*xO;sJ47Nm!?Uo@1l%dvU{YW{Ac*s-I#hE(FW%m4h2eFUJx)YEdgZ>{$aD(~7f2Qc$pp{vuUpgbW+;)o{>WcSfn*8CbnLyDNc)_TK9pD+hun!r8_I5SfHzJNfM@KZExcO-(cDnMH%ggD$050O{f+GrE!HYt23-!1yPFMkRDX2ohW8F=`nz_mbls2ChDyy8bGshiYR)MtgkR{|$TG8+hr4`Wgml<Qf1>Xw+7jVBbQ@zVR`D10b3E7?P4BcH&14Hr)s8X8Ov56=K#X(LB$sicTYUqX`2zuFQ&HIQq%PM!XA*FIz3@7?re|P@_;)@vhC1+m|DI@YDi(lTLvJcd*-Nq*)y}Q1ZoPsLYmB5f*W6%TjO3D#>?6t6q#vC#5txrw-OvFGNrX;_K3P5A}HJfo_{Fc0(#z?#zhb9KkXC9Bx;&6*~-zG&Y!X0eHucQfodRn3Tm008IaN$)bf150Ht@N3P1S!2wA5mnrTC6ih@N?k2tD{r{DzerhQUtOh5Wh`iL&*>9fQ#-mA~4{L$PM6CQny0GV9)8svURG#*$v8jO~EqlWC<q>JdjVQDuizgycynn_1=yc%E%0?oYdPG#V(i}`-xI1V^<OENIu8`<Rha7$+D0GyU64JKkD6>8_$%<ua9P@*i5T*Io1PIoLV*cD|sI?HJlK-nb*V8h`h3fSFi=Qr_&n${UUpV^gp&8Ju-o#U7ObEN;Rl7^4;CuE+tkKn<5#ea@;Z&U5zXh>PQBH4zJh=yX2BGhQ-HMequ%4YBKvI_S;%^p@k2bWXXGNuob!duqLt`HVt&`9VWKuS~Td|Wt;ecBtXMqEe5!;fqO?_2mUweIT5IZ-X0j!saZO7-*_ipe4(Nenj5j^rK>Bd2hz7Ap6K&^Q@2l(os%o6R}Q6HGfb_-Jy6Y39jMzm3384(^E|6H)pM+Pc!wS*oF$uYBKdCf^f4Dv9Hw{fHNm=4t$#M1~@Rg<8Dn5So9($)Wxu3k;L1T#b`{b)ds5`?gi@o$Fe8`{ja?X^lt6YS2<)%<A;>}(!S7H30X?>U=(F~JKzVSO>yq}#l9`ig2n?BIsFEi5pTlKI{PodlLr+hEUm;FH%xIxLdR0k{`zuGRBAw3K-><Px|rrUx?c&!~8Io(c%#K_hI=>54U;o7JHk&R2qDaX~M*7z6x0#<o=caMR<q?HZW`ET1pcrF_Y@mO_S+808A)+62W0p=V;Kug|IIgY(+xQqA<Wd?rNoP#`V^$7|EmE+ILDcoKmANOlpfYoVH2pgQ+=ZZHqJZNXv+2Ed?PE~^l64kS8&N$zQKbVgolcc_#GqEhLdswEf^$@YMetf>Mbje{okFx1axrNrE`dcSIjfpRuQ20Ju)8MQvkSV1bYCo4*b;obMXaMS!T+zSE07R4>@h@B*<71|m8-DkoiNIQ6LEwRfP_Jk17OZYj=zFD$v2>!_v9)|X-NRRqZbLvRCEI|DELy-f@u*@uLueVoiPL`Qf4R?#~o+%*dEE`9eZcohTc3vI<+$}YfHi$jlaaE==np293kz(fzIJ$tbw`bHU12qAhO&<&r_q7lT75lfaC&a?MLPCGipCc*_b%@U8R~m$9>515$wi2e`10~!MP1L*R$sOOa*K|c%_(ocmmYk;{b_sw09_I8vaHA(Erns?mJ#`kOz3}S=?0unCSCz7B2zb5o%fkMSB!ga53Wwj{1P7)V`*Gj>!@02x^M25Q7CP_cR2a=w7l12zz-(vmEOcK^#1=a7NtoKy_S-I~GvMQNHdGLbFD9#z2W-7d2twT^uQO#=yhIO8@13$YN_yGQhEts)9Fn*%@w7`thqP;=TL4Z#(qUaKQ%2eZI{!-fQM>{J1d+D%pL-?BkS_l=&*Fk2o{nS=3}aFrv@cgRcP@t51w#f+S(H~nHsf%RCWJy(AjRb?APK`9*t~oJ2AQ|e1S=Ch8!hHfQi}!~Ze9-R@8S`y%)@zS+(<Q8nG^Gbje9220S&N2K)s}bd<?h^P-vDx0mZ+=pQ5yJYNhQaq-PYy)7WiKYTW5mwws;`8l}lRvPS_r^$ibf)zOp=-1A&o|2WTT+g-VN7Z>HBaGFA)W=0bq?B;Mx9K(aVVi6v#$KN7)u|v|{(Gz{;I}Pg(fHdL@WC0>E4Z21f5ELPr6&Z0v>P3R$W5tKgYtz%E0j;<PXo$-X@#wbc<uc|n2MlL{A{4>#IJc>+xK5T!FLKPmiOlIn-4h>v4er!p0D<J0zWRcVyu8{6Z>*KG3J(4Ipqmt4q-Pw%pnh)i_2w$o>41D$n^f4{3-lYrx+%c#hwoni?~#v-N8fq<k&QwsBOy-s7*dQ3DjwOSBV8z<WWx|WuXe91Qv0R)tC9me0p}=LW}LcmhIl{ea{Af=*0i{6?{tlRKWh4F3@{Wsrz7&O(bX&TMwW83QB1pZv*#y5w_kA&i=T33Ub(n-$L!|_;M(A~Tv8a?OrXyNVTqh72fbfn`!$5R(Iq+rccd~lJh26h0g7h1b!=Q7S{eKa#}(q+K8xKKv3~=3vHF|u)K#h0`F<8`6?|b9Ko_AsUVmxxa5;keaENE584(TUPqs_ROVB`b`b?A{pmWDCWEW5n57iM<e=DR%_e9AA<p(;z0BSL_X4ufSso2_<Et<FA6d@YTc2M*a57L^ZtnR-Tl1b6BGNO~Bo>DdUB?L7^R#;8Wss-u2$CrtnjVHm73m$gKVq<!538r%)VbJ4gG-u{mB6>BJ16JyTiX_xHhv!tnz};FjETSMmPsa2o`F!V?%>iKk`?ev=MC9nc{3&IhM4H-*v^G7rKczb;nWlP=LXS=Jdo(xdzp)Y?jwfYayoU_G2lz=lv2l!2W!<1##6f81DkAN;cjzNQaTbDbv63)L$4x>3I<B6z#g&8*>Gzs{wV%(6XxC8H7vJCLFG0RyKIkZS1vl9dp4)@Cy3I92|L3lUXpavim;)vII69ZjsL}%-&$9w=^B2L<eG+`QX*M#`7EDTQ^u6_7qIEf)Y^hJ9<#h353Y=z+F4nGU&Ru_CX6Y%*g5P2|1Rs|8;&%ke@9j$FBMJ}G`6=u9SdiTx5_JDUG`@{f-N~!7Q+w_eH2F%gn%x42Ju8rlU8=Od8R+#`w*>s(k~|&oc|pzl$?k(MOR9rIWGU9%iE-;zdl7YI@ncy;^jtcZg@lZ*`+=nGebP3}x5oqWPg)7JE3)gECElC)!3sH*FX}?R#%l<x`C;NzCAFzo>u*8AbeXN0(eH<HW3*E?^+>NEPj_RWhGxBu3!eU<=RGl>zY4RC`aL_bH1J-8E__ZYNi7f|4?u8Ms`>7+jrP#8qb}ztV_hHTc7q9wNq8Y5eZ;*5PA=0cDS@-P?Qw)7$`j>lG_WwUi9#~Hn{7PNwZacYxtn4Re7FBlcl+ChN3Ew|XJU<r)%zpYcUe`A^+KQ&i*nF4&-wYbRL)~w$yzGPK;!E<Ozp!#xrki^1~B9J5R}4O#p+Bzj`QI}XlE4m<H~4`_6gPHF$q3ky{a20dIQ6Go%sUKRf#{lx?W_-!9a3xTojA8AxK|JJg^^3QUnXeTl7jCqqmk6rl|tr&@8tVY{3>D;c02!H^s+6gS;6~W!Oam4rHG%4>uJUxLssQbF0Qm@U;Kx!Ll&ytKK4&=za=Eb0e0TAtgnK6!&i6g;rYi0>8x_4fswYT`2&}zA$)r(h=r^Y&nrr2fj>N70AIlH33?oS~jJ6zSK7mPB*FCmiPSCYe*l&So$x?x~B<?I2aVl(!>e7)>}4wh{^fyF}*27se{iA@nTS?@Bv^Yl;aevs)bpN6mAK{PyvAS$#4^YQykQK)>oaX>WcbA)?%mGHx3j>YIf!WsijJLt>nb+vyvSu5NUbCEyPsR#0+ZNq;m9PT<Zwq<NCzQZa5@32YK3(xs;>XhtqUUX;SdwL1EqdtAM#fEIZw*hW`C>@(3e#GcdP+IijnU2aY2z2~Omv3L4_Ia3twS9?}w+%Uy(fN4=WMp&x`#Q14b33;Brdn`G0+5PXwKQ`96|A&0S+>{HYYs94zrqa`_*J4G;h%oah$)j5v=EOE=Ns{M{G#LE8*y&9Y(62-mT?avN>vUG}OhbA6=F?MXR@g2>$6faj8&QO4LYDIe$286of1VeI3jNdsb`D1_t{z`aCqi&)0eyc2((+BtZ^$cwB*u*@TD=Ycea>B=J;YS%QrND?KYDEo=dziUhCG_BnLEb4B7-Vy_<uZsFnjT5Q<lJO=TX>XPGuN}?MbHTVyXOgpUb1E7@CId~rzz@tMGdycv|QDJ8Pax?H<!QaRx!s2WTs+dp``GsPussVf+JO4caKTWuV=)f$!HvLl4Z&WXO}dseExE%7d30m)67%bgl3QSFjg$Xh_z#j$~4Prflt>>67XnU9A*_$0E!2(b}TVfHH@&Sol4^8_7b$}KTtfwtc)eV61t%5`}sMA+CHOHDuEm>`g2huOg7kGAn2v;aq_n>#W}S?z<Fd6;Ch0ZyjJ?)1fhL|(EX5XJZ3#bFn+R=OJ{@$s<Z)Gk%tYc99cF)+%p^2yE!kWlSkk0VghMuw09u4DG%YHk!G>S!7b5&%Tt*pSO~QkysGdwAWBBbMZ~uWI#30pOJE9MAt;RTIU!U%5qUh6sPv}9CevHT{Z69<-n_8z2H~;)vPuFLh{J;T?MmC^$N;tXFKka%MwGu;>@Z{DneA-3N&4~(MmTCV$o@)Vz>-KD0zhy79WLTUEyx&DE~x4-HX&>7(}8pX4Q2$xRQ+WG(+g6x@dzB8<{<eQybsN}glF+G@2T7CQR34$e-e@Z^O|=5)YiLI7^bb5p?YR=!3Yjk$}vghZqx=OJ9c+*M1+^+BwB37$C?I*M&)|F9KA;kX!u)6nEbVr_Xdo^MSK&r$uq;QDyScEoa1Btb*=SyL~U5B1&>wGFG`;WhIKcVk3)}f9p`3`Ab40Z5nPdn7)RRtk?adU6G8i^p-ckNxd_*QU}5~G#{2W(?N^Fuh&ujez2a4v|7{2?vp76!ZnS#LTx4-nekeo&R7#I6js2=E${4<f2VxznL*k;*5<QDB5lp?)WYi-Y`2BoEcaj15<zB`#4)PF!H)`+8(l6b24~{DTG&3ZzdQc&OBAVzn7F*!6GuRz*0E1))xyBTdV*tMRePxbU$RV&p53FCwzNa&W&FZasB~6nf2q8RAXNDSiuO>WG7nmwjZTzYSfVaY}$eKs4c<WoRhe<BQ$1-<Ljl1Z_s&G6`A$=UK4+tVHGJ=vg?FCkW!YES5Tjke-W+P9AfV+7_esSbkARk*~LViQ?L=6Dq{tAH`i><L}4}_U+E_xW5JC|6Egx2?}K2;AAE^?=)1%=RAQsZ^J6l<OCrCZ7@5Mjg4=dBs<CcwB|NpNPl<@o5C?$kz*#d@pbf5FoO!mpT8c4MLzaeV2CA{j~C$J6%)w}9dx!)s^vpqhk0c~I$YghG>+<K@Uj3HVq__5UXvd8%Sx4q6>Uo`xI6TlG<1@Vftcmj!iBfE%aAGv<*Js&r53kboYK3@wvDanI7Q1@s({%(bi5#S?v22LO3<{A+-+n_W=$?46z45-+`c{yJ!uC)qq!l}0<PUmj8Sr6GuYA6NK3tgE}`_`gBPwCk#i&|=5}Yu3e~$YzN9NUf@6RQ~#SS7S{JP&2<A^J1(p)J3Z69+rwGS}a~doIh&s-jXq;xx=Nh+fxBB4Pui$uzi(^H<xxxsp4^PBm}MOeA{QRwNxR2!$D=(qkf6=UNCB1`x!i$whD4JH$i0U&%}iWk)aX(^s5+%qOtB4nNPp-@ESOlX$<hQbnW+JU|U|}Pe#uCS6JTSCa&Pjlz8n4w#d;(nBg{|OEl?0Kx#197bivRGH2|%tTiO#p4wk-SJh5ueXf(shA75gdp!pvc!DMEDf=a4B$X7xaBPz)Wci7jL~Ab539_pwEa=<EM$Q-G(|bsdQ?0s>>)vgT)q>$Xd=w6eVf6Q|n238iwUrwKR4!G^#t}=cJzl}Bt#Wmv*~byTLU(PFiip2+!sZZTI<DYtN(g7x%O7a?X1HA^Sb~g4OUvFn`0)fmqu(Q8yPJ<M40h&<1>m)0)PupO$rGKvR_HCGG!-8-DGwO>GqFK9ErO=KJW@CKKOi_{*S$}9U(^8`V#Qn@DHPE4PTh^}HdzlaT13x{^x*rwTYhMD{92I0k=*#7T_YeOiiWriQlmqkYS$}1cf^V{%dgVRNexNLc*|ss8Bd2z{xL7r**qY#1-uL9(2}m|@gVD(nk9htByrYUCbv3LSNu#y)Ftth>0I259Ev@46P~b8B1|k)Jb~Z^ba_zJ%3`LVXD0PRIYQ5gt%kQs<CH}L-U{3n=w^@L&<h8>bLbg&(gM<l&GNb^v{vcB#G1Q}u+ra<0%~m}%NRKGkzb>yD#Z-%X>@j|g@@j_pgKgL0{nhO>kTp3zBb|tOqppNe2mF1tX(|R`;98+HBOUXGGPDG2J-V6iiNrz8Ph5iJH(s>t8m`DQOeC;P)rt?8XPyv4ql{`)}eCtb`To1Da<gewzS7YO~+cqG1qnIzoE|@m<2Ivx;X;)&rBg?88oh$8tg_bCiuU^ftpl&6cGke>^7CMsQi6*e@$I16f(eTaFqx$m2@eTLvk+8=tN%Gng6PX85W)W3o1{MD#C!LR+Qg_gKuMdaL85i#d5v+5DO=fn`3&163fT>=rfG4J!#DqopHrOo3X<o93IgWUPgF-au#D@j52AVJ{1nB4;`@sND3?ujwJ#NdYP4!gnu~mfNXJ&i`5rnKaX!=9~JNr5~?_2G5I&`xcl=4A*_LeSPHONF=qh@+LLp6u_o3-rTCJPT4*>XGltn+4*(XdeT7Q)E%p?xcabtu4JVVYo~fk&lu2I8meuOMF@X%{mXJ&j74Pc02|n9?A|}V3mI0S}Lgb5X_oJ%L!Yh;Kkq9W1-m>zrTU1n{cp8`UrG_cC0<n(Q>Ln74yK%$kvI21wO57NVoTml3cg|>D%Yu4nN?~abJGNnHN*CDNowQpm{G&aYYInKWra#LQ2lOqPbXsH?B+`27s-CbHhP{ecq)8e$sDH6y>Juo<$)#%@F$IMzJ<{*S<|x>n9|5tyVn*W(`olAo$fFEg{^LaONMd9vXJSMm1^;b?Q5}g9z4pGHN6ql2YEZ6M*_l9$Tq&w`H0%`>r(8uxRyE@#@MO-l*n|FZ`d#{Z|9v`0(g^L-3@`~5i*2mmBJ^!uj=TvIViWMP8~DJUUc@Jbf;;Y<>fl~9#t=Fr_9`4tLv!;>bV;N4{Kn=dw06_!I3-_jk{W5pc7c*vCUpU7A{C0%II60+wr-QJeAAl%Zb^RqO%nHEuaU_h$NR8|uEH~PP|<hm`O9|k3<HaX;rItmMb8##g_>#s$MPS<MGp5?C_EH?R+PRSv<9nEm8}RrN|h-3{w!Gl^Vu9jasiY_`_#hP{(A>2T5EBNueUAKO>BXqO6Mj$68DO}mHmey)Zb)@d<p_^>!7!778E=Dq<=ok6cf)A*1MgFL&|#NRu06;M(2(d%v(LRq8JnodhLo37(PSIrtAJoD6vE-lhAS4%!o_IZVo*faC}7b+(*O~Hq{cpQF5a`a|^OKUC>U|r#3>C97q)(8zycNB$(q~N%7$*J?N)Cy?ISxRkBQFvmtRX%iCO}4C-LM0GRQmej|>f(C$PsMxliU9&x)&%7p*0Cm`zkSmY2qtAz0LdsnNpV2BIpt-x;wfp7uvcA1uyV>V4itIT_V>MN$q(7x{HzW*$9i6*Fc4OPeC$yKiOQm>(PE{UH42#>aRTeY~vGzcq99{bP$UR&*@wd4)MjOy!R+&|Z%{>ZhRXK%|7!n72%dRiu-@EIS{ryUv(?TO42Y^79O*bWdfVQB?+k}4-qpE1_2n~<RW(V=%i&GBBYd^c@<W)8FZIL!oi*9`AyEMo=!A0^j$HZI|L--@6}Snkf}C-aiRgo2az6c`zdn$}!Xd)l_Y2K5mT!4J(#^#{_P@W+?tx9wpZ9d?$x{<n!Ze1}6qXx%j=^69fXNfO>tTs2_Hy19f~w4n)3ag?=@b_m#q!ZkKocG+F@1ODB=TEq8=1St3Cb8J!Nro@C{vHUB~xj>Lw&DeeVb-q;QcoU+Ay(&%l<T)@_SMseP>M#^ZO`8uAhWJbVnXVivUN_HHZfJwa9^`>(Q|X#dhKR!95>xdhA{vC3bcBG>i^t@+-Orf4v`QTJBaht-TxSLrs4pG1S^fBAP^g)+*#~95a#OylkZ=_C{;mhxfm;hq$lpL0>8m90hITtfd?RwgZUL#T6uLS`?b5OOsK^PSeq|{DexQfJm`XGDbS(Ia!h%^-b@S%!{`6wI9vmMCx@v)ZUU4O1C<kT%#ayO9p33(Y48T*V=CA;}jQBFpip{dK+gAV}LjpEkWyiINvgQ?%H;s%3j?BlvZCNMDZ^pngY%yAr2{cB5!UTud>3-CXD%Pjo;($nm?3dzbyOG2mh@zyp5dhB_;6DCs9S(G0TDX+Fg+r-u;NuHWuO>T3`;F$uCn5o;mB1jhj&tXkz#4VUWd#~V>|FBm+@i}c%gsmzq=b7FBvAm2VPwEFG7F5tQG2~edWnW6RAv<}w3``xel+Y>BSs75w!vPXU2`?#RruUAu#*Pyd|!4y1*J#dS1j{)Ihqm3^u-5^XOW}6(pRnV-geQR;pIu`#bZjZUf$zEtj@6P^0EO;k+5(q1HPm{-3UB<2fAhmfVG{obW7S=eTr@(0gC~N!y~iLMSL11qUI~Tp^h_Z!H+I)9BWrKP`z~MrWPj=DR>><s~lf-KwG4*mC}*!LDZ+F==GbKt@WMUlM)&loT|%rUl7m5CL71X(-Uq7xN+;2g}JAAcM+7;!k1PXxu%Gg7(v6OVcW+fO7^L%i#~#%9v#I++E9*RJifR!iVK}r41~NVIiHRQ%4tujP|~Bn;#%v(mLoGOs&PmFvtCAd-*2k~EpP6O&?v-mn?CbE)=a!=Sr(9+*}9J(A0Tmk1uc1V6~qHZsEtJQR_HdtFKDt6g#9A(*T!8%P^)#{kpJQ`FMP1pug-dND5AuWVvMygy=L^YwI&ipAUV`DIf)@!1>vFC+yu!Y#++v*-|krW(kB{SkuTr+01KCXL=LI-^ltFiP-_JxmFI;eftGN1mQ@l}h7|Jw>H2j(9_d5qPcF1k;PyTKY}JsQS7U*ZcXTy*DH&5bMRH<odXjn1p)(u7fKHS!`>zNWw@GyFX0e+UBV68YG9*gOFDrIb$|AT>Ua`Kwv65!L3S4E9tzMC`HpKsR=6pn2Drn0axg-p9cYbQF*?ZeN*$h#|F`~GlLwcBlE0Fq53CZ*ic)&xJY|Ww&XhqCbl&QPYJ-%Bs9aM9=d=ck1FKw!+_N|HdcDGcOJ8rMUWc4^&2|nXUkGwcO>gaiz2OGhhH9~vhXIvp#9rgZ0u&jn*t}3^w8_>?HK$)*jx8^hyI4U5gf&7sSSp7t;j&t*&!4-wr9IVp>dMdRoWs&vu?^?8rHd(0)it5pA4ETub!L@O9lV}b<4p26HdJ|E(<1h{P_N3fg_>eIN1)mv~CE>VC?&LUq(RCkih(^sUY6`ET@rL3AZMYYrkGP?2@<AX>$Kvh*E<||S)u8Yl_cBKY)uD(hs|m-VOi~$+(5^#cVHT<R8J{B9XhSLF0%R1(1MA*mbV&J=1_EhghLH3T)4c(q8Zks`j4|p9v~$$cYKzYiRTlfxdd~ic@Ub2YiI7q)r2Zy-93lfviI3j+qMgFbw-<{kdIS<XU>tDbkwT*)OjHh{M-ISQ%hk*vUX93)E+VH~4h0$n&K%Lx#Q+pdH^fTBM70&<AOUb-KtC)j7^v_Zmdi>}fjELIjys{j5x-4~7}kA_GUm=v`^K(eRWsQ%HSa9TfeIHb6)GxgTl6Z=Tg!CfPe}&F5I&@)T>jh|6?o|g;#735<$CEkMkCakNa65!)s2S-f2<me2+IkM1d(B7wDO<#?<bYN!?7LZ*?2AZL(N$rt|&fdw;;+C+F#2jpHa%TpKLUl4k2h+QOa;|icMP1PdJjvyAvd|bnS#!6(U@h0Tj6=+DL$KWO53eYnzYGqgj%W0Jye_BT@E)6b!$Uqac9-FQqcbIEmCyWHjecl-3Lp+$L(e1@QVqv_-du|7U3_!3k-q52xMU1OWuh%7A<VISL-kn^+eW={(ygFPbn5!|+=E7F)5#&fzvTvSrErH-!xWcw1a=_l?<$oq8L{SdO9>B%9MN<Twif=1Gk4M7WXPa@uw|hHSfU;T(idcr)r@|G`55w68gbM+Hn89q;xY!a_WQEof-z*F79wJqo(;Z>XBKQtpEmUP(~0_`=LDL@Tt5=KVq;M+}sKsfpICbPaU#3y2T7eNp(^)GLBu6CLGvBSpV32Or$_<C%+bKs$N~4_I_f{y4j{jzjm^&WB}>Ai|>RNiGhbdDn(U=}wn%NcRy3eHIN;kkb^7T)1o(Q4@yy1~3jIrpBv_$~8-b7!#rf)h~(q0i)u8AI;YLW!AC90fhQc&(moHArl1<@((82WvJbqPZQ7cxgCDT0228G+Tp-S>e{%VuHX8)$y&)gSAEpjv|_T0{Nz2VP<2`*ne-UGnMY8-gD+IR3>ZO591&LQe8!xE+^&GDY3LFC_Q^^iB9{^<KPze!fIFI3UrIwdc=av%un~artIDf2<i*oTKgr4;^EIb^rSTLnZ#e@yxQUKF7W&e~&=UUZioaC^+JW$Z=+bQ5k**)DPvNk0tMeF2sB-)}z>Rl1IppXb<7}p*j&D9Lt~8Ko18%J#W@QbX6leah^wB3=!|RGk1GptS1A?R16~c>#jJLzFZ#;}lK>69CDw9Rq8M7G+jw-UFU|!fz+%O=OFC6~8*^p-{Pi}-EP}o+&PNL#js*D<4KSG^mgA?t7c#~EM_DHkKNV=Q33@9^h<>}$}fzZI2JmG(;)$OP`-i{x~GRD6d3O92{p(_NHN-G<86bPb}i3LC_HuU+?scdbCJr!Mo??3HyX-9ke2qhrObl01WG!d#h5Iww@9nndx<Ol}Vo!8cJLan*MTF;`6paP*N{4`iD%u<uw4R2;Kq6A1`C)t!Bc9n53yp~*;VI<#_pQ2Hf!nygZ>E?cQBgA!-5)a#1i_cK806ZdFi5HMFqq$U)T<JB6jiKl5T%w_jh3C(F`s=oc6L+20T<U6;R$;(eD%3pl{KoWb?jJTUp)8bb(A54HK(m3597Gy9|9HG7N)sLZ6ZLWeFl80L19xHlt#R@0QUCbb7k84l@c*hp$ZidoxBFu|6kro4%HjlvkO2iYooCVBG}C?A5`pFU2+o4=2iutzqWo8v*G@<nwk^*Cu5b~#rDP#&SH{EiVG0!?d+VZO2I3$%*s}%<cH<CAtiZVf<uEW;Cz}1AGt`&Oaa^N60$6iVM71q^fVaPlB2PaSX0pm0zmCUh3ddmS0Is0BO@sR0AWro}N!byMCS#8)P-fh*ERZeSK>(AR!NV}|CRF#P{-@#2OF1WS=zSmh6|!(+W^I<Zs5JaGq_gsOs=<LUxRBfY%kAt<8m8<mq^Mk8k`i*GXJmAEi~FOq%`sD|VH5dRcqz+0E|_Z85mTPC%>Jr1)mJE8t6T&=pN7gnUV4gkhSg0zc=vSP<hTtOE&sGJ(r|cM+#<ew)^r3paqnqV#PAtZjIM=DMr=1<Aupn9&Q%q)h^CS1-3_BOWPaXY0N|{8+akMVR6}IN;J6hXOgX}WQbuMlehpfsvX=m0I2D1qjgbW;?hl<jwg8Lut3*L`bTssMB3Kp1HAfLPPSS?ni=>>x)3trFPEc3wTEbGuGd96!3PZQBtO1k<G^IR+>JVO8O(Hfex`7C(MD0$9Y7Um&)@aX58dwbP9So_RHTu-@^71F9^y%np-yfej0)CjF_%6w#=XEa&Pft48u}Hb3hCx|9LQiq)W?~aNT8^=bK-v5T@YXw7)iermlg74QZkEQ#<9RDYqXRR<-c-l>r6a{DKS#V4t;PLAs|rE7;30rsa7_a_iWZubf*ut3-8Yq3q|Gcv8$As9BO{lOKM0cCZ||$P;k-!>1-e8AK(NR`N>mtQ$92qHTug*7n;Zo~{=e!g@CSP(^K+x6^b?6wmcK?<PZaz3Szljg#~X&9JQb_E9ziPQEW>LM?VsjMBm=mpe01_l8;*({<i!>t9OSEZP!L6pA{H>}8W#lq;y@qJA%hW&1&cu;42nlps2UG)oE4lhAf=`>z6ONss18R@gE~AL4$A`U8=5e|S7Y)-WNWPS8?CDr((aXDq~?3r8NC8N=jFd4blqE>iS13~m*iGHmHw%Po+-7=+ZdPB*nwte9;#%a;@42(X^|h*z4GZP)9<fmT4%H7k6%5+Apmll$BQ5gcG`2eua<8tQsPT7TVO>Nz8*fa?Ei-S)?g<i;!=95o*USH<v1T^j0-Xx;6GG233hzw?}y}LM1x`%kwp|7g8?&ffCa{4UiF1&^8$}SF6YUt^#lTZURjE@x1M@;KI-5!Sb))V$fB~at&3rLY#~{<fn`24Bbea7?c1BWFu(V-ZS1Mo9a`d<E9PKlX+bp%F83HkL0OFIr=NTdl`)NEjlNkAA+0(1jf*u_f4YHDF4ok)g-#$fUdFKd%ABJX7To<62<-%6JD8x9J@&Q>)COglX6FE^gz2>v7>W(*ab>Wgp|~(+T@M&1Cffaq9R(0Lz{|CkQ&{6?p!$i?km>&=L95sLg%Emz8gt+lxrSp_qqt(D{(v<;@QhKXfurg_ol<l-IUrR0ujr4M3f)F1;4ty!gBx9v7|VO_IMrjA0nqeh`7Dm2iSS7|Td?0@2Gj+lOe_PnSu(gp8iSWeaH}RCaH9D=qd-l8=HvlijHdRd*kHg+?t=(Jn~uz>P)&$L)AhEl=w$(svEe%rf&9R|{AwIJet?h1O8#@Xoo%dQFqO$b8N;78%}VAJu5Q>&x`KCpa+;2FeQPjXXNx%>LiG3-MiN^c1Dv&S!$2zjV=62cpc@jHR=i{DoIqmHNmblh@NyzSAMRM@;Qf58%M8B@ZV-6>n>eI<bP^SIEsYiU@SBZ;M=z8#GVJT+h$R3)%<x;2kXn&fPA|K5I05J_CI&%{qA$Y{4k=v9%e%uWc$2Hk1JfE}RW=nW>Tpjps%P@CuX~oik03Z>jMdlA5t}Il7H1=MbY=qk&*R-&`qil@4-U6?!zsM0pd32<^-ue#u0D473wCyi+u<~3D1}J{ZB-a^*0`43+Kg|C&1(Hrm7mq=yr^PjGQSC0io&X51R63W#0KcwT#6z~^s0a6eb&EHG;`6EJt7LhowaGt^W*5;>`!U8@m<Tg7R-tF+^?%ekHT45VSi75)D__Vlxi#^aLYX-$Q|{EpLe!C^~Ii3RJK$pc3pnZ+J)>z1S#)@EQ&!g`ry1sC7@K#AV^1Khaz|BEr%sC)s^{)tU0y%=ZGhf@mbs<_h387!OB64mD5F5;+-IUc@o6vum?@}OCqK6fMqq&(fi2n#N&PTIwnqW02>Cg-Axvpmc}`hvaS5j-yfq>c*M>IfW+u*8DfnwHeI1b#yzD@+o#mcTHd5Kdqfu2(K*X_*x_TRIWVu<Sl>JwoJPdp<^s`L2jq658zf)>$!pTR{Zq}NZ%FO7<FIp57$H83mW<0LS1xTLf0g1Yi#hWE@d$sTPf;?#K;RB+Ul-ze`FL}t)S;vVb>rJ?A!);UObN=M&&z)9Jr@eT1xA{nuAHN5g<H{iv(8#q2u$rt2r#EfOxbXQr^i%I<6<jR>1*2u#Y5d&QB;Pqd*WSCUKx)$0_KNBjOtW|Q=!@S0am8mO_Xd+DkfahQOS@hd~70GI{ELImW9sIlADVPl86ks_c9;kD^F0EY~pioa<YKRh<izxS)w8?=P7zbb6Nv+PWubsFsM~-K*Y%~;Mr=eqAU>92FoE}GlBkIfmG%N<+{9UdU2OADVqF7#u$QPbntE^{BTE(Yw}kH3g)f~^*wujOxUX_&BBBjXo}CiGf4syPv)7zua@xy+Vgxz!d~Fc<qe<MD^N(Wb5oB0<f1M`7?#AqE%K)V7P=*q>Aakk8=^H{qjyF^<}!Q<RoZcg(@ZIg!^RjpJ!Y$J#b?pk2oOi-O)?ONw9WXIlxE1{G~S#;<&J12ry-OpKYx3p;SmC3c}l#b2auHU5-)#c{4eW8GAIEFu<+?i&7WP>=LC%Ha}|aCw6R^Z-Ds6U?hqYdzT0z}6@w1F?$6@D^&$mP5XRX{dD(D&OAcE>`?}l~jIsyE-asUXi_VP1px%#JMc@&2xp#G1X?ys8@Ym6!a0C+Et`}?|#NSMcu_+uui?(L`a!tBrdL7@wJ7k+ej0i)a2nc}-s6(Gnr=lcVihb!&NYW5gf6SY@ZQ7?q3!VsS&i>b`wrm-Au<l<QHrW-ipxwT%Dhjz7e92rfrPHaNyXf(^U3Vn(O*GkFq@4A*_h2iGvE#Kz?E#j-8RZ+qmvIi(y9nMWzK#nFZ}aUiS+m^~SaOi4{rFcBO%T+iH<Dt+Mof!I#mya|C%2)oJ%WXwP+hSQ9#t^UUJ&^D5)?p2&<h*skITmDrZJR?;yr3Y^kr|{g6=^^(m?8}X=L)|q42|iR7ZRQVg}DV7eGjNUisrc(xR_zSFHcEVEZ%#RRSbru#@vCHx>P=Rl>IXDI|;s-nh)fp%dCE1^P+*)PD*g1M2*wQ4OV0mm<hpFCW)IdFhN0WX)*vQeo6QPB1O0!nC!|I7QZj&$i9YmfDS4&fA-TanLm+>jQrXYB0uyGejC!!onNE!T<o#`O~P?tO3bDCjydRP7=|Rp=$UY7QqgC=F!b7TuHHZiGsR3Cprr%@)L#ApuU;!e6B5i4zZK&h~Y>F1iIet-)nb#(LVW*H$=`zAl=QGhsG}6P~LMW$7q3QpUXSHp>(}Sx>QNV!^W8;`$f-@95F$I*B*+gJj&pbRMSgu{*lFW;tV`EoBspF)^V@e`b4@74kh_RBfFDdgt7$YmYm-a(4RWIsVuy%x&14zWhb_nErzQs6J6<p(n%Fm-D3{POEN?nzbTqw{IJ$|tMrOsCcdpA5k#Z|mDL+y%_q7@gi?^y?Rl#!j>yrj1N9}E9&cDW>^24Xs?2IN&NR7p!Lu)c6$@SmRuirCu_T*8Wv%vMAFg^1E0dAm(!eBQO8%5kcNy1Q9)Cam7RqL5rGA;y5YYyF+q3`W;$4!CAat$W<Q!cen^wlM$V+M{Gt9ZZaxCa<2+uDn2a<i`C@GTvqIw+W18T4K>Nv8vGX6$pu{K$?f0ABoP2eO6MuAKD6L!>_P;KY%m*#*c3u{)pAhZa^cL0mjeO|_7&{x2g<y!?yn{ANd0Kh4m#hkgbZ82PL86Mjrz|zxTl5iuC8$TBUA4gO-q7GJm`<^z{z5f+REjGf{5U8Dpk7LcI#iM{<?w#20m(fg~d7-Z~ce!D~NMzZ6R}oMN7}R@&xjl`T1ckD7Xt5yGk#2;M9rC0sM2y(r0gZ?E1?PJvNgc?6n^uq@{F|H(aa$`nES8u<HbWp_f-Mc)JUo(=Y;VzI^|}fjjs!R-yWb`nje*lci3qamqAdxpw5VO8?3xV!>P6e2v~H8tFh^omUral?=%9j9(w;C9R&I$4e^}OK#M2tOTI3YOPgU{4(xfHOBL5_Jb+-vxCJ&2Ex(!Sw-4OsArhNxl6$Y%%dkSzKJB;h0Z(??(#4j|e$#cVRpD@xn_%cIJdZWv3V05KbB_B!?bjRH7pCp=Q)B=0-hlOE74rgD%HP^@x3`#V~I!`QPY#CaDHL8lN&z#1DMw%7pu&!Bo;Ae6@T(cy;1#Dj0uc;Mt>&*mMLw8gvHdnAl;%K@PP~fUBRg@$-AS$n^fhGBu`U8~XaaUJn!k5*Aysk9{tgQQ|-=|gr;NsLlm9Xubt1%G3QBq(UmN_}UOu9>VwI}w)<=CUxL?abWgI)s=C_+r^&_{(v>5%we%7>I>XbX%h9UBx~n#zjzBj<nh;BsD3yJm()4BEl#ImBu8#GIcZ)<KY4{dJSmrEqi%*-9}Yk**m$nJ9M|3WRvNd2OO;SCb^~4YZSZ7+~Q9<jwXa9H#(ZVMa(#;;>XkPJ`1~I*ToAXdnxIOy?$XH|*L_uI_%IH4Ne*C>|cqr3Ayv92&k_jJ$hyb1o7)h7MqEsoI%y-f^0`gqpSpGX<G+33N6C%t@-x>hNXz^3Tw1<a<pUX2dW+k)GFr6{OH|NB&3Q^4i5^;Um@dW*<XwMBgLt@Uj}2Fn$*D$4;o}N+)!cUWO$Kxh{m$yDs$hRur&)R~TA9ln%*iB?;7V!BMVd1;Wkf2rVgBZfvFpxUzLWujbpRH<0Rd+C~#`s5Idl8}l20QCMnkN5mn>ab#ul;~H{?(v7KCM3Rcu3=)tS!K03KkAkp|P^0FyqyS=m!o&Z^T9L^vV7!vOJl*^dMY^ufnj<swnwr(yjR7#>`Y)dTa#3_9gkX<=y=S-kon~SrDpa(yl1At}ay8^kV}iMNPQ8S^OiB`EYexHdc-2|3#zdm8emFEQDh1e(WBb>PVGNEE<Ij!XO9I0!j3!#%v;<HIGI)5;8Z$O#Jd;k*R+?mF6O-sNox0p^@o}9DO}B;Z8LnonwkCl11a$tHvQ*y36(XXmvVa~_`u0e0d-W{BJfOz#3o9Tr_}^h3pN^A98~Hv3^KA+B^;D)BVLByvs^#zO6TC=vXy25988Sq}6#-ww5dH-3CBTKO_z;W$T`yL)WFaQ6A(`DXU+23o;n|FoSFKmlgr*+!0d`GK=K<DIubVBRiUw@IVPuF0%O)LYcGAWS@~8Avw<cPATG7qFxogFPUGEh2L8&vDk|1PPE@cM$2Ri^7c`J>PWo6)h;8}sPyLrIz^}Ah#@v#htJY`Y=2PuH<YbujZk9}X>0L3h*1K&7bK0k26n5)u>?QX9CnOj8ay&*{T<``^P#bQ5dMXBy>Q9tHFz-`GN*tfHfcRx_E79po#@oKtdG7<)qThc35w&m1chkw(Z6~BX0sZd0vvQCp_$3Hk+Qod7=1@keZ2?y~iWft6;W22T~1My&`(@d+pI0N+l-s}N(k_<TjhiaQ4PrBL+1p-h=7{>+T<bw8tWD34L5mKs2Hy0bBfjHTF)&NIi51jQ6i-<ANW@N`Cuz$7nASx}UN$EcHt!Z%p#>pUQzOK+k7M=Hy2VcPxUWWHQoRUTbxU6O<(P3&n#vAQSl(Y}2D5)#Wp%8MqW+QecG>mR50C1ikG5yzf0&|MQzzmr1yAnBV?T^d<I*L&gqY|FZ+v-t8%Y)0O7Bj49_OC#yJB3;THa(yovJ;5TuDbZlXva$MBdUnLvYGY=Yw&Fl7i8m;H!f<XU_ir&fJb{XQp$RL*_2@8-EVQC!KRY}^Li*3AQ<=asjWl(&*wI1hP_pDAgTY#JBqRkCva695AhP6ca^=2l;FrDDNhB~4k{2IV2XRw!y&h=E>SW^-s9}VvFjxNcxdDc<gsO({W^0F9#y_h;Bsqhwu@r&B><xJ^swp&SZ_R{nV7jpYP!Y&HQ)B#5kw$9W%lr&rUoRgZ@lg*mZsu$9ce@{n<$}J%#p(=unkpW`ffaRRTdMynaTzzWbXZx?g;NX%IfiR$wjjZX@G>u^HF%Oy5UzWK&xg?^(ZaZ4_v;3n;s<pr#~b^hX{OMqNa=-wu~*)wq`(y%E>(z*CDpZy9^%^o9@p#CK@a_@%t6*VGAut-FEL;K?1BAab%DfTcvX>@PZyNiCD<6V$M3p(zIXN(9O|57=QEM3|(MG@NDQCk~l#LYGn;#k_6DmYd>QOvzTHUt`_AUZ`(ec6y#x6(o|lec9)pM(!pmb(<-jsrVy8hWKXpXw1jJ6Ede|XH6u%c6gYCcYcR)%l?%O~qsD!7b_=`Xv}q^64Q>~TBPI<-Rwk|gt8Utt)W37aJ5<K0`SV3*aGNH6#*5IcWIEM`iRrL9<&&m|5qwn03O=?TYS<NuEuFY2aZ1v!PcBYPh<G6X+IP*Mwr0Z;^<_fXWA<aJvM$*OvsX#sN!mn&09O6ik!dHi+@!X3Kfq?4@OQ-VrjcsH0pTAY4rY~^(o*F#Fn|#>95#RH{*#58qYeTOSpgc83LnJG&)yFQuI5@Y05zs2-90O07#gRz`W!H~Jjypd#&8BLo+{&EgV=p|IGpklt-tgeFjr2>2Od^bmny(<MbxlCD6%<Sb#c&!kU8nxb@iiA*H-gIxue1~sRbUr_ti!@7H}>p5%at=30lse>x-QtxddXGZP_z=Ix0nJ3-jQZ=%FX&xOZz<N1tBAOlCoTPi<mCOfKW`Qqv#DV)lS-RLF3JQBBOqLGuR39Br)aM6nl*MCwXhPt{+59}Vzfc~dikS|TSca!8oiITthotz3v(@}9?}$eiO>0n`E?;Ep2zrEs%#y85Gx<iawic8Kbs#{uy7bSTo*R;<9(d86=O^I)#Qzc};jlyAfILuz(lMe5)-JRDB*nl`-}4o975k4{jn5@6ji`@O^N+#JnG#?;*nxRq6WV5f!V?&ZFxAPuFL-H3yiG~t*wog@{=Y7_*c@*kbipspd}glG*nkD@sS3zL19RR}=mKvx<~Sd`yA#Y&GiE229mK&#-IOh}1suuvY(GbEA#BhIdVFyuH{lgQatHJ)fCWiWlpzRBsSA@=B1ygNIsJZ~VCk&f(lM?&DCN<l=b1zl9o>(>Sgd@1{DvhH^4k({C)`x<#jzdui@gD?l8Y_|=C1<d~ddsXNU3IPHE?*KH;OP$W>ULE8|56e$*o&KbtV#k*&<CPOn2|KX^!?bQQRXRBQw3WVlg`gyrZr|kuhJ_k4naA`aozf+sb6RGlP93mx2M7Amqk_K}?9<!KobqYJb2>QGiJ_0Dof7sd1jCIE4i3F=p%(e>SH>$ROqc*M0V2i;FC{1<RLXg$IAL&&_2UFr+Gk*hCMG5%n5dXM&U(2SEA4ga)vdc<Wc=u{0tXUEL`aBKIe{YLk^(yM6F80%P(*5sfFd#}M0B8#K!S>g1``uZAR&Rn1QJBxFhRit5;#aeh{OmgA_RZ|$ON)ufdmoM_|!*ZJxA&@Q6Z&c6b4gcA_orA!a{zCz{3^-QNK6VA(ufQ@xE!XSTYL@5^+QjQRvyzShTSbdt)QNrv6@4xeVG|JTCc)X!>Gc@!&>B5m+_rO7eUt*ad}>MT7&~XmF#NAY_81TO}SsB&c|30Fomb7-E!(c<2^Dh$JE$9R~{0M6r<|@-YI&dLhPWN(?>YGeHK};Q_B?&`}{lMWnEqa6lzS<6yC{r%*1#(eI22Fk3tlG0A}k!krY*$>0;*2@`C@L`vOhy<B3&Pz;r_%AfbXM>zrhcRHiB^J#Pm=A^T}+jj?RtE4UycIuc*qr6j63$|1`<y#5iAm805ed;h_LY;F;L<v0Jmz06wVzFS0&x~7~ssZq!V@w6ovbjLXtSzh~@El@z_&s6jboxF`{IWW>{x2t%7yIpC9iIk{=4j7<vXNbfWZ8K-+SAN0qDIodjhsUp6^smor=oge^c~U;(w0u{bRyR?(eFY}EMgL>jm7ZMvNBnoE?rS?Pk-prCv5KsQd`Qd5sm2W7^7$*@{qL|yYA1OV_luc^zftm{?Rhp@6q8VGwCSLVlp+SbklEcN*|hv(P^<*;(N*aj+0$rOB88QdK<}Nu|yb?t@7QBQJ0#e=fVUQi>$~TLqH;@V7<T=Dk2&ORz)H0(Mxh9N0ojyVJMFdj!#IxB$n6lU=fv&!WT1r;XjmZUeK;BVOuPYeT-~hj}awiP6gvaw^%He3VT|pl_(Vq`4&l1o&|1f%qc>4q1wamco!BO5rPL1c(dz17E*OjKup6-u+dPSJS{Y+K2n0<hAnU+RR{$P2n7rUIYK)0+)ZT=%HQ>2T|Pb#fa~h(<D)+;Xi=GBgU+~d6XuQ>XM}FX87JC_QWXC(_8o6`#MLWE?Y)GQ43j`DMW%#N2=!39XaOSnm>RMrPBF*s#xM^>!=>XvVWGXhr$_Bb3^+GW@`Ii{Asi93eUGQ)lZAfR9;;IJXfnm{X8%{p6pCS{NKuBlx&e#4s6-e0*=^7OV`3N}7!F5dGLbk9vn&jLRAPz`2NEMBkxD2chD8~W!5L<tAw&T(Fe6igCI}rbY(jW)qLrwdpQ`I&J&nF#gxB2o5b=x=BDHc1>ty*IW-8{19#9|FObTi5uBsp%C~X#!M`YV^N}Gh3c5n4>M?Y9CU=k^KZcgQ*U%JVd9KiJ@4Hf`LTpwG%QmoMj<V}~pLRcFxdK~(k%S2M4oF|D7v5~Sdv;;s+JDxk|x6`ShM#g+=Xn1U<-XPCRD11w}vZ9ek?I1uAy225n@w$uYAD}%3qLa2m>;S!=$dbg+%O_(UKqkma&O6p7f211w5hm6g<WP7x!H!0pMqc39QQw;FCV%URcvWpKs47mE#F#)T9(GF}NW)qmW0oWES>ZPrd*YHEkM(B8tx%Rrf@D^--u#q~ITkI4rTaLj?tFLA>M{6W!GXXj5|R!^IN5IND`?ZpOqvCVWe(yX+xJ9z!pDFsT*8p77cV76?chOYWD>s%!)4_yA>FE*=8=UacqS6)x1&tRm`B^A<O9Z6l1_=R3}Eb)mZRBnns2)DgU)Eoz*bFb`|q@)5xkoq6dYl=I`=2iU`-Kjz*-*2^_?iIG8HqJ|8}O;<SdDK<@(}&jGTM0cRK>lpUSD-c*1aDPkKn=xi<4gR9NSxQ}IfOub^duJ_H$+Q|-*bKq$!Bkqui_8N(q>{KPkJZ*&zX%=rgknmrgKApvJgKe3nTu!!fB{mxasP%78Am~BK@P3=53J66cHC?w&Xt{GRPv>v~MvUVUMn-r4L({*`_{7rm~l2IA$*?mu5ooeiA9$3Lsv~Q+(yi`f5^D3m`Cn;TYsKlv}78TmS+!?mIG$Kf(Isinn<DuVMr^N6(FP66K+EthD<E)=%A_N@?7z6Dof|m5Q$3o7#llb_J9~}Qw{072`s)&9XU0t7B?~P9u#LNjwJ204%VkC$bCED+{S4*hj#;q2B0Xf6)$D*R?XNVQjyK28my4x@kwaR5r3bKguW)%Uk8&D*<D@i)AtEY9ht<NBB7JsDC^rXmw;?)Wb9sq?u3$7T4=y-%+E0_hrH83G&RKAw}q1iI!al%09mEdySbu<+ra>F8KyZ=iGqYX_dW!2fFEv!jrJ~m|!SWp7pIpD}22BfDOWg(?WoDiS5<pSnx_~gLY-_p-RRiHt9kpIrmR-|N<p&|j~|0la4B)0^qJ&D?$(G};cE<HR`_5Sy_2=H0YWzMk6T5+|`jv=K=PwQG&)l5ezO3dMw!s-ov3Yv6@VZ2*^IPA+B^YS#@|K*yZ!KQx&$J?3{lKb$n<tEM<Ai}mK;C<1F9|21y#gTf5g-kUcv#|19mMLDfeL}YnK4FFNAzOcLUm(-Jv#TCRM~cW55Ww$*z>6YGa3cq#>-Z2+r&If$uPYOU9AQApF?RB{QSLr^U{tNrQx#deNqiav#^GmbeC<V&1C=AB{n16+p#gzP9J}f>aP?aRqoj*dfpE^vz&Us9!KH)!H3PACj11y|68m393E7hO0_SpUX{*0yzo4!b3}<aQ&SD<AIq-|kc@u0%=fAe2-T*|*6f+5|#96PxQ6DSyg|)_rI0|SG!?K)*+W5;8F^4f)eZONZy8Tur$5WkSn$E0D7`R7IFPAl2w2Ll0FU1JGZXf@|NjpuqkS7(rF17f|)bTK=SfP2lB%%o_zd_nT{A4Jwh4B4*w4=H>dfKYK?uanQ6RpqK&jlWmubIN%F{u^g^07pq-Bx)WuXMK+4SZ&OWo>zi$05&ofzF_X;D<KtTKuBHB)jN1#qlRMml!#%4&T6-%^3pY=PDj(k)Mr-*T4#N4aD;Fp~sBs&}V3p<gsWdMDdBN>rLWgO%vhdK~miC6e~AJc+6dq9y^Oja?-0{b3U57Xx%wZ4X!W{4czBqXgLcjTM%qD^^49T5YU2iz$M=y$zl$hN<zdatdaN;TI;4O|5@3rBzL1V3E{X4K~K{7^)~!UKH~@)m=R3Z_7|G@RQx#>Q}}^WklBiop{Lmls0q$~^#M4P0YW-yWl!1}4O5LVaU!_M=lLuV`?N|}N~ICXJtvdx+D2+K8j*>iG<Z}|r4(8Vwrn#cy)0FkfKC9g@Awmi_RtP*KB2{M%R_p}HfzcQ)apte%=)L{FqOY}>w4K;D}_5ulXT<YS)TH8n9&rgO_#|&yewCbr3~1-DxodBG&Tt_xPYTz<4U_<P>;HC(R3ULV~B!)7_p_<IAXCdMRZ!zTCGYV=j<dot>|DR%k6hOi;Pedj7jVW=E`zRbkIAYNhIb7qOd(EmDBzsCS!8mn=fYQ&6s9<9Li=wyZD46H6TdB0u+O(b_@Kfz0Ib~*v;2iU$2^iMJU8mcAR2SQ&s5*lhV9@VD;Uh77pb+R5w?f7y<>*%=FT*UX1LAtDfyzVqeb8(w8_1{NiWHC+8<iY0(C~rJ?2de<^e>fsFyaHtFAjz8R12y;mx;^hLjfc?N>ZK6`4;CdZ2227Nkw7;8dgfK)FR_+glzcuOrl4%g51%&KK`$JXm2&LWZBz^Iv_E=io15~BRl86QLN%a=W!`xZPUWdQ<a{PW<G-M|94*~>g0(W)qHoyY082m7QxnAZ8A7I%ZMOyQSvF8U||n3hu7f|&lR5)X^E%olhN+lq=Ww@`vVu=>C|QW1@PaQp8e)YS@f&O(#`Xt#I;l)P;d0}&VcY=Ba79?;r~rf2I-wQ+VvCq3pVpvQ6=Y>7Tj<UNe$XbmG_=KI$*$tjj%k*9|R1UDgadwBCJtYfm{9u!8wnt|gQIFisYsNmz{1F9%w3*4*;UqmL#fK!@b?D4>8{p7x*1NijUNnn@5O{Cta))}Ijv%$@%v}1dYfY#jNdFG7kPn^GF$TBIsGxy+l>YHdqwDKS;JJ!!KP>2?hkWic#(8wEpY&8H@ITemZCc|a;)nunO)yV)xgv<R_M6Wo<lE@8pNxxhU{5tXJ5&CZU><Lbj;)i`>tCul#Q4c{U*f3`#O<u{eLSoxXh*lfmcA$N(=IKmAUz7CM1jz(^V<U^ZD|4H%QxrNU8<N|WS)w)v8k~Toann4q%t^$Fnkfhfr>R$G5MWlS8{C^Aw<U^)OTtheH#nx0a}HwacKwLKLch7nB?5uV-TJXB$OHM(v^eFmx=N%xZ#M$%Am7ZTEE09()s~d1oeUoiMt*VGPN5cigmgsc>LjfWpDI2kiw2xE*@)dYrLq1L)+%W*nO5`$v2F2txVg9%Y9L6jhl2&J(_jvIQOy0<dgAz_Fzl4Yf(I@oa`URo^KsG)N$bVjia|As{DZK4h<?KuAM}PWMM$tk9Nz^F=HZTxrl<|VCNS|e!M5*>%n6jf@8P<XkjN>>_}0d6y{QUFd%1na^nSWecZU=2zmQRqTB#5e>JYd|l%0toDaflxJvSv$A(Dz~K$1JYjq_JS`t5T4;}J~=w`DwsR(&dM^HSyrLC<UKq03ek5)d#6Rm<|1%Gj6@#f=iPD5Y|6+Y|{<QTtzDCF%oGMkVH?h0A+8rMT@YB|wU8pT~(Zumw<xmhevo)l3=9bV4XND#Bo4R|tlqYO?}@3=J>VEDpaT$BbUIkKARj9F*@Bw3|<Ifi~k45;*i6*#ou|{A~te`x>-YXhHt}Xlh8P-{`5W?A6!Ii#?I)O8=$Q902i-Ek@$@G;i3h&fJD<i^?9On@G(-$!GKghhmxAXTe8JMXF^#Og3cICJxv)5Z4$mT%)XC$xC~O7X~jer|N>IXi=h<t2mfs!e9d+1kt=J0NwWdHb3?LJ%M#(R8>DArZ}Q;{+LE9q4%QMqiD1(c;6!c<%FkN{oW3D=OPS#|A?J(z%(+3IXYF1f5UH}c;d{;2$cic*2YVVt;vsf1;_<y?-<K15(hHvnpFbPqD)TRYYYmyM7Y!e+yZ(jYOR?uHlC;Ow2foa!D#qfHwtaWSY*WBIvmJ|aO-C$^6B^WR;xpxqZRDkog%%oDyWUxR>h%caNEEU?)X-3h>ErP$AhCjHjOX(^HZYm_jN-7K(;;4mL}_^R1aEw)C*}Et){A6jwkyF?r%e9Vi+suvd)qCI`<zukewA(GptI2gNNJ$NhsobJI9Sc6bj$It@7Epas0!60U_4$bG5##{^wKBPl=q#&R-gi*Oj+SlNxZXD5uFFi2XF$U$XF1?7J*{-`|>UlwSm-H(UZuZwAKocH}=!(WBW#g=~oXe?8jF(fdn_)IH&x117Hb$Q%r)6(igGDYZVWzdMz;B*t(Ec{yIkp{^jf63tjBx&L%5Apt1G<^d?9K>-xWd`xHpDAOo|olnLGhs)|@dgE|s-<n!zaNc3N`oxH}s!xiHxC}r>Ph8n4Zr*~^B#q1J<6>mKA~6hUddN&&O$=_d_!7ctoK=Hf$;^ZkTo-Lfh!v0@QXRY8*1;*nE5X-_+ukaDkM@0fs3qfkQvF||o8^mPe(Z`j`I$?=KdziT<CyUZC=zVqWbf9%!^E7QcRlX<$Fmc`bur~<X5Y*2*GNB|GiJ2VJ`yEl$Fg**KuI&<VwLG1C<nSdb->;37Aoo1+4{Vbj7Yv4VROQ-F@_=l0@~gsQ7xM3kznNG0FXzDD2qjUgB;7T&xJ9~$@)lycJbCyGAuQK_fS$3LI-8|w6+N{W_R^JUmk;HWFw+lX#guuMvqBG2MP5g9M1qaV8!zCG6x?%)oIs;-u75wB`x=3_a>%*6BOYp079LO<>;F0V#~GIGVCsY;If6?A}{rV&Fn$2*tm3u)UM|#Nae>_n3&ZYUrh=186BA$l8EsR<3G}eORcOLLRVIWqE@mm&RGd0X~}c)^6iVt{e%Ozt;&qt_>$b|po~YX5f(InSE!I=CQq#eY(+<YKR18>f*T!=WgfdoevhXoLp)F9)glAij9OTee3yC^F*=NOU#QZScm)jn2l51)GG9-%pJMi&O~In_AG*(Z>AObhkag^6azt32=@`pA>5aIwgV-ikGfH*PPk{y4id109U{+Ts;``%u2xkxc7<8`fYng?utIP#+sLo+y>S0iN;J2RAkGkr|rRt9p(*#!zQ+^^$H3UPFL{MmR1XzuvsgK}Pg#SLDrEi0)Q8MT3y6ZFR4acTm^px>4kprWoG*}sS#rC<w3j3%<xY@6Q)o$UN#Wk+cOOB$+m~*I9pNrOqt9bC<22k+prije>Wg^h-@>Ix>2(;Huk}`n1g5X@Vg4Hu~GgGMh6y9l;el*!Jz`{z>_TIW;rh+np1n6k1Im+&VtZ%rt$i@8`Yw3vYhux*X?+lRhX&a3um8jS>a=7*+s?5SzW0(~zzu0r-VxgkucE669K#)E|uXepAo$<sf^H~pk7)3rupE+Y@x(`vO3Pp|hzc&zsEHaPi_u%&+V!sxLDNma}+U)C=&AC(dCA^v@=rH&Zm-OJM|Mgw62_KQ(Cf&)@`w;qz3*e>UR<xom-Pnd|1Xrt64JG!^eg=OFeWpIW?|Kef*vP(Vsv1v2gQ7hTSh4{&kuQfCiq|__{o13`--qk|e&W^~!tZ#esDn{N<hvL0$V*X2Pt<*gQ)&g~l{~%v0ZXiS)$|Xj1doS#nASR+c(*xf#}F^-VYS7{7@=_MmpT~fTbq%*JsjRa_!er}jLEtx8cRK~m!PJm>b8Oe_Mo-qj6~`9+`22`YjOJM=V+QEyw;lrkXH7yO6B)!>{cRVBf{9IF*$o=WXHU7?{nP2uE@U&t4SIGYT1tkiTXi`;%H`;aeP*ap@4+5bj=~Es4;fKs@Tv9*tHu57KQ!3$zfk5-=mM5$k7FF<j%w$?)ofXpRtazKv!ehA~p3~g4{ra!$yZY19|C1O7lt6!YBuD#$C`Za8kjkTUj9vzh$g!>IAH?Oojyr1)ARjC@2Y3q0XSVlU~r7k~FUM`>C)={*+PU5RD+`40y{Lj(pY;x%_T`1S4Rerh@#B^A2Te;sOl!ZrHFjNl;Xa)m&*OyE!q!hcBZKv2IZm41|z;%Gk-4xE_r_Un0)+Ix7@@R$4;(drV{S)=J)yN-;s(EL!PlB?+A-g0r7<p8?E2-jRa#u}|O0+o`g^;}96JjRPk;&w4tmC&#L!`gtKhA(VeP82oHior+%PGT%U-9nKSe9WAnA4IsS*MvG)y6q%;N(3DKN8s#2KF_~GJx>mjmj+Q%%%C_R-_9O;zz<cnecvzeIRp7;-dd0WU49w1-u;P}%y)z<?B%wPpnuX<12GP(aW=p)&39e*KPL&w#&>2TwIcJYddN>84noztYKwWP-<vi!tYG8=Lf@*Rpbp*MRkJ7<+ST6!y<_}TkK7BjbR&TA)0^!W5cR=#KB@#?+mwH;utRtEzCfkfWqJxTj(4xRevoPxnn^GQ$QP#d`7AG$JA|B}aibU1pwo)a;q@B6#E=5gehn}zHhAhB;Hn;zgeW-O7{PM25D-p7101B`|KY&}eVQ|@JB6CmnD2n%8FxW$7P-47D*14IHiyk@At^2`LI0@-+(4yd(770@XIRVrPm!;LL*{l@Zm^pUP_T@7sxgi7GM$2{a9i8k8)%P{foKa#%TDsBOLF*7B7|ttPrHW~F^^=pTq=0_zYiy)Cd}~>6EHLZa&V1eH*&CuCT6G|F*zm^k!<1Vbn|2J!L~z4)4EO*{Fow3}YnHJu=GY?&*OB9Fz;L9AJtAyrw6o)mwOB9-;Ci%I!&I#7i2zxnA;S3j>DFy!gp`h~<vehf9HzQ%7<H?X#WXiBeDMEJp)CcOTL=`P$SO;q)g9p9`XV9we3taVVh(LtJT4jL{ctNWtY;5fv8-Zu2zP;CG#aA)<`MjdQ2R6%cdCR|!sboJqU!;_3jS14ZBsl>l92&gBsiwKLq&-U<XP*Z1<@p)f9@sa^Jn&r)Vd%yO|mh;%`==Mxqg#8UAqLtOLejf0{*1MAto$tXob{i1a)3xX^92&+_0KUZPXbL(3H*#)0DRFOS-$i9YBC>aRoYWL~^o2M9t;Mn}ts-(f$_n{P~&0A9hQ7t`A-kAoh|mxPL!3hCoH_HB)}v>j=#5**?Z;umU-V2_|_Yi%E*QS;o;%(q@`CfRp}LUex1e>52)IbnUvpeKiRb=OMzdX61damXUAJQS&gkJGj0=Z*N}mYUOzUHa3>x2V-*#KI76elTiVi);^&#AfsN$r5g7(#{fe4%H!nfXf*kCIdVL8=Az;R%Ul35v);~1v*j_yHa3Z4xog1Yl|2R%hoVXKbxL%w!r#Qleq!UhEUY-HW<_uvNr%XiB8MD`3pe@&{W~=hq+lvM05Uknbd}%R0lu=M?!@xd@F_FrW9kUe;Bs|LDMWYb$0T~ZZ}TRZZ`9_-+-u~~8{b19?3VgqM4&<~c8-cK4U`2mxKtk~P$T7nqHMD=VB|h~sRnaOj&c(4?ioY&md2iE9vs*37pl|lR;f=8A`K$(C^lv`(78Lgt#Vu=5zoU|tYbp|!*)#ANq=D<N|;(2={2W|)%xodr3T_5DRxU9sy5Ip{HE3%mRWhmDCFSUCfzN(xd&_2Ed0=ji4wp?J0LuPX64_x!iPOy-%UP{=Jw3>d3NVF9p+L@HmmaH-9hYhw>;{prh4g>-_%M971PN-FZJ$?*r;Hwn2vKVS*5DCHh=21zjH^J#U~pABT0G}N#-j9)Z1gG!^s>USkh#5!Kf`M*HxWJWri2uv68?$R{_MI&Czd;MC8|M+-QEOn(8>>id)a|Hafdvxd7%%(wi9vSm-$5ZMSHilvJRV+~g493Q^`Ln6K~*`Z6XpU@2?10bp)Q(zeC~+fYHa>vbB-zYNKP&}|H<TDhngRQy|vAZHrPb!+}h7ExiE1}3J1{EqPoySLf#;Hq(|U5TOf$C*LqE|z<8fW-8Q+`yiAYd{CG$ArwCl%p|>RV?RH%cVmLg7E_6&apn|NEkEk&1ttvFsPyGkm^QZo!+VdBU_jptQP|PChA02S=7?#l2sAD0-;2I+~~PTe<<N;MSj|Iyxh{IX)=QaZaFMC)9<#;G3?kHO1eS3<9%5K$qsU*vP6lsw*%rTX9cjnf5a#)6JM2dpLJ#MBplKci<d4^<z2Ho^hY9Lh!6T52sE}M_*!I@ywd1Fh;6xF2P-r$9fO*XZMkcT>u{N}1&S(yx%NM!J~o?mkF*NFb2*S|vOVmnSHo<2MP<lWJ5niDM+sTrev_`v56C!~#<!b^P%)TJ!z6-=w~MIvIQgyLA7sl+R|qXEe&Sli`BDa>ELtmWd=yli3NxZ23$&vADfjWv{N5A+tOZy?%Xm~dxgd~mS9QL4%5fcLz84`mDI~>^ucdx8)HaM1?`1P&WKT=gXtaW3y#ZQUnFMW5fljv)(Bz*sxWb6qKM3?x<vM9ER!p2=BaVy+|16@!Z19FA*_n(VQ}?w*b1etjdtN;}pCq68LVE9WMTKsbADJJp<->q1@q5>JbQ~=lDYMX96f29pdTISkRBL^&7#Ghp&543_tDfzi*%bQ&mNo1T|92k~TxD9J6+Uu8{1hN3Mgv>MQnG-*2uwuby$0{rKH7Y&NgM|6gRv)gQTdB)hQ{|>Kr!Kwm`>m>Ojv;k0gzM85St#+VTc%D%L9xf0LqZwIO7rL7v2&{076k9<}j^_?spTIv9dbk@y(HQ&yJ#Cf1jhw&XOHu&EQE@^+UyrQCA+mU1Jc4B*}pa;C<2}1i;kBPw|>+gEbYn$DuhP6l#EDiN5v2cjY__bi6{pi9afp`1O{dCasKwl(DI%&n$~wb-Q)gDlE-&LB1}Y27`${&x<?gQzIJgBa%7b+$yFWIxa!~@KX_W$pG<a`j>=pEMjM)ANBfsV{crM|C_y23+_@?&G&%0r3~!bb8k7j><|>S0orHcpfd=**AdU;LXuD7(tB)rq(NKr!f_@k$pqm1a{-}q>*-FJ1*moIV{h1f4A>Mwj{vmKi)0&;Kd$B{x?a`nK3d;Y^0&)07o0wndtJDWn6FT(-twi1N`NQq^E$QAxZw;HD<1NK@C74tm!u?riI_j;60CY!Fp?3X(4uktS#BC7ss{)i{DDksw*9JMwvw_HQ<<6%u@x;<%05-@9@#n#l(D{CH-D6^mrnw3s6I|a)um4)V%G%W@f&c==K@A_<37n9a%00()&WsVkAoWV<~udb+z)K9bvXdu)%$_ph8FK}L*O9njInJ%f5uTGs?{)DVe429(J8@vr2^^WCbXrXOL1{(ZjRBqo87Hlp67<|Aq5{$gxHY8J)J#sU1y9El|yDD9JYd}!gyo2$`<q*&bl4XfY69qzvxnwGhB%PCi|x<(6CGnFfI&4&>$*{Tml>EOUF_yIr7d?l9_T-QmLC`F*Rs3gIs+Ie;}^_xd4U$olYlO4juzAAXo^k3XN)-3e^N?I53O(_L%Zt>&rE9*R`~^ZBV>e(*SDi3sbSig{W3@sY?9ypr$02L?pW#kcb!$4Y&&FzQiSOHV!aUOqS4WNJO9(npQz5rJ0n1xUgtVieQG)RA*&G8J*^78J=mndw{4()ai5{6NKXtEeV$C;=;m0HCPo?LRz#5fXSFB0(7Pb7)$e5GAD3aWfR$KHjT5Xus$KBJP_vCjja5qjM=lBA#22dp$t5V;vr2OYe^o}CgrHK<){~9|I$gFM@1-5pD98zF)2xE@R&H!D$_VNo5|5K|CriC1o>F3{6Ibl5jlK58;9pG*Bl(}!6wRNI2($h_5dFMWIUG%qgu;Qng)mRnM|5XV4*^3I1rCcYnSNa*;wG<pi$FA0i(gu0un_pe7IN_lWA2v7~slSa5X$uMSWJKG68VlFcFbNBubi)M3f|%h=3fcLLx~47Pfa_a=Yw!)fv+~#{4~TS^YD!CtFQjPR4d~6&F#v_c@hmIxA|j+*QWQeyoo@H9sBwG<&yKd6~6q^C9Nm-d`wq=oLxEb<uJb$3P9mSVB7Uf+|$3?~!kFeX0>atl69YLMwC6%y(zj-rIKx=3T=L>XUJU!tM!BD73#!uNxoNsR!wZ+sn7OnO!fH`8gl^#$?y$dWX+?6(>p%s6D*B3^yTQxzzR6KV@BK$GUpotBb$9$BCc1?#R#D%8<VqGxk>1MLur+TjtD^b+h(;MNGW^|3~)!KHOL4^S;0C%|=AW%g5ti$`v1T=dY?$C{MXu*d;H^l*;?{q!aT}v2cantmE2}%eK%OGeHm_8k2{^F_ADLjS{B%>ysatNreVnkg}pGsWe`ionS&LlAV}qzIG&Zir9Ct(=5HUNRJ;k6y1&pq);WM=-!}j0?GK#7)R6EnXwB_E!S<CSMZ=|?Ir}RO2?7UzSf(Q|4RwL3}(A0jx!5jQ8QRr7bL?Wx<Rfb8%^(^igqxRgrM;0#Ke+yLtWxYNh5KmMS&}5rc5eGYaRZu^i`j(a0XDgG{LL>z^wF5k-{kmFK4<BGMNgDU^0SS3|EslYrdckD-jHVP~p($5Dwx1GM)uMZQ*tUkh4P+{#+#@B`XRhFxXsSOzk_kZL}ypec&oHef;b&FO)#6LtGRGZFhrgpc-_~Ju<i=JTihKKYaZ3MmT8vsJpREGmF(Tu)I}bnTk(u&l-Jio%-2`(bq3d-dqaRl|jT?t-eek8K+QmKN%^rdtSKh22Hy#cR(8<jb2mo*?&s1ikA*gU9rL<%va~$GhBL*sm+BsGN?eWHW5f~iF*46_ZJFY21B+F(Y5W!qgN>ywH^b@v-)J0?grSQx)bQlw#<=ah5jL-4VEA&ZfdS?ntMypaw7)2E_lb_9z`IS0C*T;!F7#;K}2PA0Vx7JY6oEpP}GnaZ4C{GWegqU6z_d=O6Uco5|!@cWrcK!9GG#>v1FET`@-h(7cC}yhCTab_WC+!ywwN)!KLnneR*-(2SJ2v&WqLg5|Bb!-`z)I&-rhsFqXr%7;qM+IoC%iE=yd$dkl{1wLe%Prg=&#94+@Elorp4#FEF6jlja+=Ql88sXyo(3gCoOyWa2SKxtUW4dXPY|Is>`@FBC~-$3~1H&(9?2otK0r)Xw3u>x6TkbgoEu*w;jpsL)$bkKDY?#&HFiRDEkN~t<I3@f~HS4pO)Fc<2g9I3%JzDZQ*Bz|6!LjQ5)wH+2uATCuy%czybm#@0Pq1&RN;u7(wJuJ}tm@@&n6bfqsls`IF^-iLWZLOo1-a|N+Bb>(I6zHD421nnZ3(M`4vWB!Ewim(*5-tJvfCOP}nT9>iGv{`a4Z8tlpb8aWBVlG$_=O1RT^jJEo2NjakuC5FG!ocq<~jRiKpcD8id+(e)y@V0l#)_iDA_-EN?Wju)+B-E977rT7EkP8YR^n=+{O9#hShr3*hu;x%lnTvXRRS+T{yj*!PNI--Po`>_+wL1&CU~6)78G`4a${oy(pr;7AB&FSu~ZnI?XDHZ9u1@Onz&4SpK1DAhxnqRP7CkL*q(n)$fQn3W*z(L!k~h=#7&y%M*!kr|q+#D>nh37B(=k<4QS^9WeLsw^3vyZ`_z;wGs`nML3I#jHVBB28>JTt{ainHYN@C6dWJ$Lksdcr@|(Em$(dz;v{azS4vlsLt9ph4}tJt)}9n8fVz<}RH*_q3TLCwLamX$;w*#K0B^}zYOjamw5BwXH!B*>tGVJep`?*kjOqsO)>4)Udp6Ui?UZ0q=VvTd^Fuk;rbWDV$>JSh&))?}04lKSNzY80{KzV%Hl#zFi7@L{B&0wR@#^RxtlV+lhP=rAtr<<d4MM4i{{VYf;U%G=k1qIHR>Pd*s-ZCx*}bM10U4V9(mK%^krE7w$gzIySc5`gqCp3K{jgy&HhB>6Wx)*Oi&JG_>_XU$z)e|gh=r{adRZF=i2Nkp08o$@pPskCGW3i(l@;6AoY3(%o&m&p{2_HKk)|E_AFy7K#wqv0Q6x$V3-(p5fGr4dP2@jeHlroczB_qRwYnM>eqsrK^jC5GC`fTZ)(Ga-3sW-+Z8r^n(DCF<ArO5w_abV)e7?;&8mKt?_p458WM=tpJF)|ba%!Nk?=DV1Wa{YKZ1I5@(cFyM#|xP1A{<;;qdRK8q1g*;DQ^Rc(=j8-6=xH2zT^?r08E%#4r`r5%tb`U2AIjt4Y0R?CdS3lT*Kw0Y=F$w)|H{FQ#8YM^W_u27GQR7-YHe(pRLRg#c`c))R~05<bC($8@LOvKF&A&$QHZ~V!qQBL|u5W*?^$_(2J@JNROIu-=cCY-L?fQ0Pcqjp(L<QK=7b+1p6Ffil&V-Kzr%yOuS~e*Pep6(KlUsh^i{5Z8{+i+SyF{Rt&Dj5kcsc1{K_rfWLMYe}e1#+4T3f^ccPcwy>K{okBv&-f~_;LpE#mDIYGu#Q2#zTMECJ5Y$1Y(3b|KY>So~NGouu!;94t@d!Nu&4<3s6Of=^5d1J;f{(<NVxWp6c+q_~9eWuwS{MtB!cm#DC!F_7efbYWAUL3vuChN4$Z;SRxG%5yqX+~x6G^4!Dss{=Q+yB{i5{yY3BftK8l^!9COVelUx;lM(zpL{+@9^CpJBs%(>|rUx6TptZ>zmbM#m*E*fF{n#l&n4YEQxA(w2ITnKmtn?$yjtQU#ypemOM|>=wVXd9KOK-ID30>5V6d^BYS+vB?NmOIfw2PAsF9NI*+XA2GNl(%u@C@l92$P_gJd-wTdd?=m<kWb!<aptbc5LT_6w;<-?$Rk`Q@oSc)hiv&3~C|#kAe4j^pLfL#2(Qe27_fWg+<gT>8EIRyDj1m+WF=7JL5P33>RP6({D3@&Rl9xn*iU|o#Hiz*$cUEz(yE%_38Ke|m!uZyDi`MY^m}FvrI96F=&27&F&o?r465G}$NOPA?x-^o>5Tx!g?4p+=y6)0XShkd|@ySuH5Y>vRpfO~s0%)OZm$ch>b5t|~+%H{*&l+yhY09&;JGH?eR18AOODY1pQX`MR&eo}hzQ-pqxBO@+c@pUkD9&QxC#K*>VJ>aH&t(@~=TFRT#}zcjjJ17nVisb(!(-ITp}QsX9Q<HQyyjwohc;Udr|mTqaR4B41UC8#w$cbFgv@#yn!9xcu<PI*O$2E$fx+f7#I^LwxU@ec^6!2&pM;|qC4YlFHW>62l?%bz#$6*+N|E`IL4YOQCdj+9gQHFBkuMohi>Tnv^`>BYV4jVDC>g(hDN>_#>ky_n@<0Mp90u$Bhv%mc@D=n2Cah`mIlzT){E9AYfGsO?v)y$s5IKrfkqTW(FkM}*G$*b3Mi`@oeyPKF>p7}#h5f@)5cU{s0L;_7NKK(?Xr2DHKy#x&?2CESE5W7W?2#2qz~GPMB9kF4CIsf8(5(<9u{2_Yc>Dm@9n@8gMWx+Q2k(kWfC{rLDzHP^iAQT^AtRnA0siak!AV-<os)W9t<}ZgG7?yvVN8x-avGdKTUsy@ibFUmA)2ub&2%V}(`lFa8WO$`1QE`}UK=hR#5p9AhZR^mH66iP({;gvevtZMzcWp`m>1M$R}PzD&y6$OOiec=(OtgigM~KajLNesLvBe&MnHoWFQIZ{jK1etPAnkhS)y7wLr}3kiqIdlAuH)D0bfmer#yhl(_q`GxGW5y-RwD8oXi@~=?=Bf$T2roD$ZQc2OBDPD=^Ci0ldvpa?$mMFduQ?oJ=arx&wnsE$9rlOI}8X7O#08z(cE`5H4ub(^IE&TL)@Rj6lvBApD_US9@q;G{tr^K5Ab!XcA~u3&J;+Dq{+Ru-MbjG<(6Kmq43P>^q!7nY=(&8z*`*jO}TJfuOdlu(&MaBBA)r5Sq;r;G1^%2@!F!4_l0VQ!6u1<Rz8Dz8>)o;VV>hrIMU{BRRd!CAdQAz$Z^aLFYplSaXQv4Sf~-j*+Ek1{HPaO3yI*iDvc?dtHeSoqVa=#0){O<1q46LGFen0kE!w5=msiB!xiDVoMOn&$ukE8DzgGqU>y3u#tHHFZMv!{O9*q$Wn=o^kTcSQjaMFValAsY0P!vF#V2+&b#~}1JQZh+MCaMCPITihk`}~icu3pY%JKSzQf??7VOf43*WMWr<2A^cQt*n=}CLhEA3M~M8V=maP*46ePWX0pJ?wJxJ9+jJca!0N!pb?Gv@#WtBf!!IMWA}V2|gpF51f@n1i{2ml$iud0@_&Z^=35;fc1`An;^F=3y`jQX~8&-cN!F1bB&gHQ%CM7kxEG3IT|!i&EDKpqgnTK|SOA-&#qFY);=JDxEN%zpgQg>m;oTapV0&;8&7r2|&wDaP%MG!-#*JP}euKY9DkK0w6!5o5;@EIr<Ty>LUi9#TfHj-Rzo&%zt3<!be|S>3W8Md^RT~@4l*Air6WpFcJ3T=paLo-E4Y_3JjvuB)KB${ymO<tIBuIqqFG#K-`3*ddg^fIMEca5>R!1eXKyFpkL*(&Z5J2O17zDYWjpPSG$`4&)TX`hDU+B61+-YmJBze@0@tvTbQzv-`!~|X7S+}>mQ$~$*#JY2-;69LlpH(rJ#*_?Ez8cP~aA610%kpUk7U4%oim7e6JYNQ>{!rP-K!*7<XMRyDEeD_C^3A3<>B=vP6mEbGa9y40T6F4l^GdBR?;`w4SAx2Ux!%!y<u!4GNSvIf)*0dKABq><p}Mg*B!;kmU{5S+l3<B|QK&sY%a5lf6xQ`vV>%iZp?F*8A+KKNTXq@JN>COvp6$pF?22JLO;7zZTv+*Hr-GFCI$Aw`_Jz=$J8tGu<I}9*7s6{oeuhVNVcoEw07QkWE8kTBTNL*3w#_YJF6e@F`{kf<PDx5gkL?<E3qxc)N5hsK$0M(Q9rbXO#*8=zG|)pO#lEY})`DX)^%s)?EbeitrG7|B6j9walq$>`UJpF3?BJ!yy}!QLJLFTQ_QW<I9XO&dic#b7A&=Yc<osFe+rWgphc^S;u@W|M5SQhE+1SA}eniisHPi<t-``houA37Hd3DmlF-q33D#{rN<Wv!f!Ky%09}lo9M?&0ozd)ERdDr%~EZ~rEpdVAw3IlDHK2;Ps<`t8Rak)r<jG%fCtKCasVo65DXWfsnP)ezkb!Sn%!VSN||IzNfMc=ViUUnzyP)Y6WoyOQ+Y-jLz$Ywic2vi>r+zvWa0;o5YNOV@!bks^VH?+Tsz8H%uEk!aDp-+V;wdfNZ7c@sD9|L!f*L4#VVu8C$#F!k2!Qn_*LT~cVY&GNJAbPMw`sy&}x~t6FX1B(ku?4j|@?5Do7Kl=)8~Uhxh6YiA5xu&Yi@`3ey=OF{N0Ip-5006!XEOF6m#Q3X)({%N`NqQes<_wx(Y`<LR<5m9(cfc24|J9RPLd<`Hac2gEw8`Ag(Mp^O$fGTu<sXvYrhMY;Db>`8_>96EKQN3CLCC?_I24W)`WBjW0&9IZE?jsOJ+d^H0z0Zw299Y+nBP?-9C_C9uQMyc{GB_iXGl)*~=6(Yl%8;`I~MHkYehftA<YW#RSH0Q#v6BR9ddu3F~Wlkcqza!CuKWH%u6H%*-&f%w6VygJU)#c^YW_^4~BuGwch4pb9urz&4NqNT*37UeI&j=BRGv}*>q*I^?mpu!qDrNDnLDdJ*HR^wCgj#hPiNr!|e=Z@~;>^(;9alt%=*t@{kh+UXl;{_p)N!Kyi;zb=opi6(tWLECrykb~LloRAM5Mo;ql}5OBHcB$7E!YDV$MAhjgeW@pK?Yd+|5Yo`lge#vYyOv{q!J9;Q@LXrLVp>d2N<PX3Sq7HDNkCmy{|)#wnq2XPYw=?^mVxYF(wKSY$=t{2_NA;m@sUvOJA={6v*%^U}yT<v+$`DXS<iT^1ts%<iUW8k=JA&YVrluW&i!x=>h(|B4>cv@MZqQ%PlLR(l18(P<2%Fmt0eR@^+LGHUJPlFQ?s6A6)psUj|-81Yy1d!i&)%w%<y<7ua~&Z5jEB#PveBhe!~cLnQNS!!cl&Zyyf&v?>eOMjkVwans0YWYZQPrVamGqW@@nd=tmg&<Gu!>ChCYMrb`>ttBZIk9Qo4A-)<xtOliV6fj$a@rr(>Z^^qauidcp_0Ea9R-EosI!){=`{zlWeHGFBnpNIHCgir>H*UcbDCU|21y3O7|$7H6cG^-kw8YINkJjQ7zqG&aO=`pIEK+5YVan1s8fI`I+>?5PrCHAn*k>agf?N47|GQs=4COiR~x>VL)8_+09`Ks{Yvlw`tv#SAVG?Gf8c5tH3Sl3Wz68vK*S1CH%yF|#aZ*~S|r_bMx+p%Kww31iv-K*f+q7ca&*!+gukfNT*7WF3*Y>?RW8eTs8N(P(f*4?bIfPP*TN-yEoF3^K;{hTdy4p}R{<g{K3i~I0+YJLfqydRmenR6Lh7QQ{`q!o&}&%;@K8TFN3{qm3=0u;JVmuuj^W781*omN&XzRkd1Lz%$fN^ed^NgxOG(q$5y8EG5a;tU69<^J!qw#y826S2DS4=<P+$L`{j`O_z|6BNVhu^GSpes5*?3_7OgTear7?snOIMnYW`>x)Md;|-ZZFxv2*1a_h$I%(Rvl|Y*uoQbllQd%QKPq1K0Wb2Y{s0MC~Vb}w6Hn~sFsu9_k1&XfBv<=1S40foM6cmDl7RD_Pf<EOg2)fGKO0KAv=-^&=zRjvxcOsE^HK)TZ776LZ+2viA+|hO6nvETja`eIg&kKE0%#(a)@&cJoCJtJ;O(%EMIb~7GzvT3<_R&#Q8h3?PH4Z9GYn{2f8_zU9w&=BruW<wr?swMmCFvMy|o>RE}8@#Y%7Nwr?V*>m@d(s`xaR;pyQhL^GVtl`@5@!3tV+(Nc+JPK^ZTLWZ{y2<JoePn!7zTHR&H=3-TvP%xLu8MYRj3cOu@jzHuB;n*xIl!~qKCl!#HCR*e^Q<w#7w6NW%4t9P#v&R6-Zl0(TLqYnIa^CX@3Xd;mW--kF&Rn+B#Z0%>T904$ywuEA;+^$7RSAejMPVRq$qM)RnIl$RMtF>!n`jIF->ID5j2|yD2ADVPA5f;~uh=!%)o(G$5PS?R!^V-L|6Hhzly&~p%HO*K-ud1Muo)K`npl9Mj)`B-b2T%|nVa+LX_W_zGXS$8!os-G2bQZmK^@+vXGX#0Oz!|a28isQGr)n`86#$QRpFrak#nvL;q3gMgMtkJZarUfx$|I|qvekdmV}ELpZC;cvv9~q9Aug#-P2?mY-fPP%}Wo(+_=7D!OW62BX9Kbx@7A#PN;#SQJIs+J7Wl9rWPhBL6l7Eskj^(HH*!Si(m1bTKpATEYOoYh7D(}(|r^?G{)?1-w)ns|JI{)Nq%Ca6PDH*rt6$x8YvPZ2tJH$8U2YcC-k(6X3jY!i09(wx-2vZRKCo<6BsyeQX9(>CH^&xtT-?%Lu8JU5=!|dBl=CbdJuZ?U0Mah?HSRhb2<9BvGC@(bq6eC59XXWQM6&B!nz!S!uq|Lez<QX4-qWRf+jDWq0)qM^u@1T6BH(oE2_8{c}v0hDWphBFA}+Eq`Q-h56(FCSi*&z{Z)0%gK$+W;@f@<MhKt?w-YXxVue-%ea~t00<*`&>i+o>+Z6Ive3S~}Puu(B5|4OsV);K8rNxwwdDz{Rinm%Py9~)rp;?jC3VO#Ku=q0Fx{a|b-K0vz9j>z1q2~#{Y>FtRM}-8;uX?k%>$Uup?DZBpc3$q9Md9A8m&r!a_SpDoK&^~DC#~Ci=%AGeET<Cq2)yM$naguXl(~$hHB{-m%A&_mX@$QZAG8n+tMSHSbGqcwopGc~5@sm2*4*Z!Ap*eH8WWzR8!frW493M)`6z4Y3(nwBLp58GVEXSzJBR%6hiPvl3$+AR!v|HGC`QLrECM=yGbFvXFfPhLmsllW(nYEtTnVH()99`t=H{iEo3AEQatV8XU=p(26@Knj{=5vgC!_+VT<{bV=eQvE?UuzVIgf&vg^_CzXnCQXU^u0>hD*N{E{ElH8E%jVmOAzfEZ<x2gyA>lVcKWLms;IP?X_sh9TOT*$+!sK!mju35#NwD&up9LI3$qFNoX^ss)!cim3Aug$^TT2NBJP~a-PKHFA5J`wW;;N_CbFJr?X25LRkDu3u6>r^8A6}<vf{tl^aQ;B$l+wJZ2zDnN3Pc3#0VU>~z$3M2yP>FH%vTIp%G@=}PwQ_Fi(tSBLcApf|`TxKOV^tZiZzk(SRV%A+{VIYJ}4DJ`+pWwk5d$EsL?j#b~C&HBx~!&(+d6jkXHFs4Ii)^Q>e1vbg=V$>E~L=Zz%K2JO&(BkBrd_k@ghO-<3{sj@KZFUC>m#p(v2;t|sR=z~aSqNS7Veu(loa$Q6;(|B{Mp+=52EgH`+d3X<#bk8o9A_yMMte1X_x;|6;;|<n-~s}GcRL7*oB<Y5?Yt9G=wIFda8_7T!9VdcJFFAvRDcW=*hR9s91>aYe|LnSZ4wPYxbzDE1M*`i`1>JMT;U0kK<{E#s(L6@9x)-v!)PtSWy>9MVpuv`Ltv{W((5voZAxX3TGd^iK7_FPcFdtxq3#_*3dUcl%@`E15v-MrgXsX3J~mr3+HMNC3|dFgYCFthjdg9VZg9uz6pHG-2=ffJ9$7jJM6!BcMQ?`=NlA33xZ?ll9hZ4I40lUf=z3C1MbosVB?o9B5gYAgJwz^XCVXZ4nbHG#B93LRnN_|FB<3IeB%nXUf&~1A9Y>7m3+zu@79WU{K$LOde-5%gt*$iIR85(W6yDGV_Me8K9e6ZclgjC^*|@7%|K{ue&IMw*KZmmKoWqZn#ih*F9qr2Xgfc71Q0Fmh864~!FoD0`PyS`Ua+h}uDao&*Hs@Z)sdBr<jDZQT?+5G4pA3mpL)G{R5Nqb>-yX1%y=8UAE1w)uLCq5kFhLOJt4-ens)*lZ*Jy=(L+E@Y_VNK_PxxN(+Wf?c;y!COKl}(l5yWi&#L}O07qyR-7}_>tVEFqI@gr&hb47X_sPDQ8UAUlCf!zJ1Wx~s*wX~}Gdmgbqr)cwju}NJxF~G0Nm$2kdrRZjuiY6wB|Njtb#z7~oD1sg;n-QK7C=kL%*7g*h4`=_X+B0dwy{UK__ov8W4+5POYliLp8GBT~G?*yvyHa+R<r&M3qU_IfJe+l=n56VM08(lIXtJVw_^#@fLrojaQ9;|bY5Dd(0ysNHzeWqB^0EaC735dN08}Bh2=oc{I}1-r5scrF^{agZZ*tF!WCUOW#;h6+4+Fjr$gDpk<TIccMEFLS(Thq_mt3p?jm<K&q&SAwZFc38x{CS;Gt~SIbpDpgbm7PRk2L8GueqQUkgOT582<~m2{aObYz3<bx&+fy?q8&itLcjX{@cVuw@-M^`G7@qI1<6&B%qLQE&DVA$T`?ZvdPH#Dd0Mif?|maUD;@%a_n)_B4HT(yc9vqCe376D5ffdrV60yl7+mGPHvtN0NPF(0ee{S*Rk0Oou2@Q=-x(s08E7c*>eJ#ii~BJ)G4EA+JD>m8KTcFL$m;}|3`9LFt;&Tc&F8G!2!k-r^F~HuRzu`7Wd9KEf<64YJ#lWNS6+2f$RkZhqAJR;-5ZZW|x?TkGE=#I3SJxsoQ0Do~R+97l{Rur=c+f_}Pw%{r~PE$kI_O7*&x(>x2Yk$ogN*j6w7%z93Q=#)13qpnv=Qjbz2tBAzZuO8C?iM=ufw@LVOLs_~W{Lx#O9;k(C>PxBBc{$Hmx;nh_Z;dF}W&ntCQ=+fOkB#jKDl+LqcNqI1TXXa`g`ij=Poh@+%rF1u!VW+4~nXQU}tqnV+*K9hec)Xfiuf-2?xIhnbT~bW<bK&LETWh}IVJRG+0NR{P5*Tp1acXcIsw!fAb|nL(lqsc@xNrslz#<a?69E?il+P%Z*Tmykxgrt4nUTfWqWzDF;uhg3<uSCp=&`~BEE5i~RdLKke9utK?sKU%l92z9u*}@gh{9AVt73!_Z3vO4f~u%Q?oq|FkxY4<shB9)yyi({LJ_mE)X>O^Sa~9Cr1SKQmvKw@E|HI$5&jfXTdK3+R}LxBWzb3dYJ{K6WR6kejXa2Ga)f#rnQ&Q;%uM56Kc2F3iqcY1BeEeCA9Ko>#C9BpG%Wt+L)5ux*Q!H$$mnksRU0?Nogs<T44^u(T$ap`&I`|XHY|N8>Yh`%JJC#kmdu!$#$+DlrM;?nAz^#?Alc3mQ^?OnhgAyYXJ5R#+N9#C&eX7VO{QYHHpx1!>P)1l)k6}N#+0j85|d)hdn_`Hnvn(P;lw6p<|o9RynR57=r=^lnpt^#g&QFBI?+5yD1M9Y2~%;2;&~2vxhW6ycvn&5zgRV^tww4hE1444o8_h}ie2zK(RAu19AAiJr19W~G7XZo7jKy>Zq$^_p>m@`F$@`fRridQnwWOT+Uxtzw<SaqQ6qPAae^^pS<qg8)vwq|kAz7fbJ9q)>Fu`Jj>VAX!Kd*#(=m&wXO26OO!}8U3!*JWvED%?wuZ&WOJY83^u9?OF?uRFV^viemn<@OG_$|G$iq5u$g=3P{V$md41G5C_~N&i&x}P5we}GCLDZLR;e^%TL`cdg{UwtZJ)3!?9M9*$@=Ifn9uyR!SY>#rkxGU~*mLkyNKK)sn4pA*f`ndRs!WHlwz#GSEiosOiSg#5Y>X+%fAXebzfp{&mr}?h-u4>wtHiD>nw2DqXu!vplsn`l9oon#>gt2Tp_h<!(_}YM4x3AjC8FP`@Wxf|q;k5K5Q8l#-sCQ7ObXH2O^w@;OtHl&ufR=ZsYL(l5<jVs2*Z!BYC4-Lh+VDdKXt5Q9_5KitG}1Z$ALpSqcKH^p(#~*Px42HqeJ8*RKVp(^oFH0Bd*jk@wr-(i|`_+7xl#8|A|R-Z$vbJW>TK+(%ISqQ>%)6{-~mD!%Jsm;;{#fo+7S>Mno&OhD>>~u1wal4j7}<*zB^;7kUM0Q%#U?Q!%p30t_BJ7~%k7hgd9dX+bJTIG_Oo1Op5bNI-Dlf`SVJI)DKhkivigbFcvb1Z2n%fEG4H_)v~ww7^dxIee&%xVC*nRxdM%#xWVf{+6LqS8_fl<K*$&EqW)yL{!C>l~d>RVvI=Xm&KB4Gom3`LoKuRle-B0HJlDT6<!npm$*E2;V@K{4^5+7s?nGQI;kp==dCzCA|*vw4xNz6CWdAb>3-T-MO6#XO|khDJ>}VomH8d34Dg8SQLU63OUA6}|4A5@#i&5Xp@?X76_D~mCaW1Rwcn>s3Hc+HRDHAvnIg=RgBA|u5@pPUHxvCf*wy5~8M));mD-~%P-kgwzx7G=#5m1dLs(-fMG@;3Hc(`M*et7crD8^uF5;qA$;|3g{9=h(4r5Hzq87tMQreU!hz6*HE6^=p0+VJ5Fi0Q@0#X(yqE?XuR6`Asii$;}h!_qFqVpULK?Q&z27mwvKoJlSFl+!-9r#y0{634&TwA=bwsQIuKQN0y&=2hO@%{`AkQd++H<ESBIxUfkW9qLBO;0ags7REPtwa!=e^9&o^90bl-~&>*K9S;XNG|J#kAI1az1`(Jkv4Rg>hgx@{2wSA_5ToIiYzj<g=`oF-#B%Ig9F%Q1yitW@-6%vuz7|8Em#lqY;ns0L@B@653T}63YM-Tt|o*z&G}PR1y^%tG_9~uNL8k*DvBEOz$o*Bx;x8acyveeV$vI6)GV_?5i~=K2+?X4?&so#O7Ni3cNdpTQqV;}7p?)3G%E&R(^-x~BOWfMY2#w+t!)6-L0#Jww7>&zm9VQeZ*QDkGW9Ua!1Ks;g@~&j%Lg;EkwDC5vj9*$=!_jIljaOD-yH2=c*(OISp5k%kn`Yhoqgx5t0JX})j-^Sf3yJNm)>^k16o}8M4~BB8-LE?;J1MT2^jJOHb<=wa4|&T%5OGD<~ucn<DV;?$5W3DiS3BkU1@}!S3zdk>*{e_&IN4bnjB-8XJ0Z^alD_R5AFyCiR?dAx;7Qxu#E8;N^Ai@4&Fe1T5c~ieXVAU^=sUj$G|-BiORaAtQ5^~$PJS$X&*RzVRlvis3&II4r>LM#Ve~tgH3SkN(3hQf0?u5tAa_M$7eE|+O&uE6)`b?fTO4|ww{^Tmj@C~cA2#aJuy>Itydb9^>Jf|aD&G~{K4cPIK8Po_Ik{t&iP91ebxqoCJdjGpz0xpJ|QPiTo+o6{cema78A7PLgp9#C^3%#KQbrD%Sn9rwVN7TAgu=m%p@Y~#dSL#SdbSoI_2@N=Z_VzUw|0^w06!(HtZ6EyAl<WgW9gL(!NW961zyw{+f@Y3FC1&?8(#tX69`?TaHz!|KcyQ$=?Gs0TDSqARY+&qL+%Gbh=j2_t!;i&Ks`<f5Eqz3+}y3={)#E{n!$Kw$l>O3(>Tq+m1IROErfo^qNR2o;#ZYj01_3^^{$&m|!{Ttj=cacw=$zMzi;^SVZMb#Bb&GuU8WHZB?6J9fRa2nXK~_qRex!$|Yvys~lquaJoc$6eR^lN@}y&iz(kc|6EN{zdQ{5ocK;&QG@_6cs<^SluaFCEia6HbBS|XsT{#L2D6eV$>yILUb=Jcz<fdZ2F}aTOXkP3fFr8iZf(3f13zeNJ%FIqK&y&CZvu%h_nj`qPkueo_Q61a{kxt+8m%1{h;@J7{lAMmqiHrcWI-kKd7ZzH(HbtM@MDR|dXV_a=f(aiWIUj<>dQ0uO|2B*i&}|)s|AZRaQT2%ao)Dg2hQGSw}gHV+j8gpS^y(`*Oy75Sg&j!fue?r7I2;sJ+HB*1ERh7(ZG;$_y#0HyRU{_VAF!cz-frmOxBqAp5p`)&`JD|@M(FT#_8A@h{mmVG-`1uWeELQmh;N7;#rVxj{8y!NAtxb;R<K?9t~1;dr5mknPD9`SR(H&>@r`w)@T}6A9f8trV}xE^?Nk~k*(Ju0dNB|ZUfmyA&44pKpkVo*t%-^S=0)EL%(=WZx>D4)lDc76lSdrq9kt&2Ew2CcjHQLsZ9MB3LwX*ojyhVDnG=dySpU)8w~vSr}ZZ>3;dU`;L57}9PWB6SexhA2L8!J`?){?yU62-&>Mb{NRXrK_*WR@zD=J&MwKJjDH6ZHmYW9b;ltM*b5#G6F=*lM5JM3Ar;O6pt<9%bY#YUZ9yG5eGarIRo-^EhEg$iOKy*(*F>l-J)F+J21|Y95Ni!pQ)B{Ndy{(RX_QEUbkpjjKjjkuBO{A>~o^Ga#-eU|~i5c%I$dcAL#YvunX7_0+BxB}|=&cz9T$pd7z2-~84S#nx0U_XAZ-rdwJu1VQNNiS8zsq^&6ZOIGuUhW{JP4tU$DdZDGVMLu`Y@#qybuMIek2~Hp+tZ|yIi2xfxwbE@JwEe6FkoXP-h4>{4ylkV~zhqVKM|XDg47hL5brS)3&=#h(0rnfm4%UWUn&lZy2eW`=_V{(CxspS0Z~wEy&s7766Lv-5c;gUcX%aZFK_XPC$f}xC0YzeKo*V|8(;w)fJ3vUfFW_tv5!se36M)lo^ndJvpNb|CLSJc}NSP?@5dyh?g^CjJLo#;MM_0lT+?x$He_`$+K7vi`IZiG?v2`6ziyV({*Q_suzI<YWJyy$ki^BN3oOO&(QLEprnvyB^{6>Tmg7>V&x*9*eI59;)FC~v4#>6TxA!msQp`!tW8N*f+Xr7dQKQxve~kpH7tWfA|cH+nN2_qR4X|X3eZc#AcQ0~la>Z~()Sz9rD125`CZ|ltag*&;3U(UpZSkvz+@Bew7riQFbJFeps#r^$ip%`yiD7zOC+2$vH7gKsfgE&`;7xi4Eo%ey%fh1{;Z?R895Z(vmeV&F)7G?ogzY*o1pv*^8_hcE`k>SLnm7mL6&AnUU~i)CXq|`u@PN>h`_?Z3Nwj@?!%J-ga-krNmh6+)g3Kr9?bb+hjqRMh>f*=tw`d8qCOT<b_|}8?Xf85YE5-a)lkElB2Y}^mK~zh(+UlD6QEay|M!RAYy4$k30*7_xif*~EF4!DhaX<E(6jMO*A7|QD#Z&aO|03xIFqZKkoy1iWzDwE4&T2eR5H*t8(&J(O;s)0N4zo5E#UQ*#MK>#V_N8NTU{e!tYwpUeK<?T(*0dth)}SSlF9N~Qj5o97-`9J@SL1>t+i&<rYe`l13ST__~d0}+ZqgoBS67j1vqnBVYw3;wiyMk4z*DX(ClWa0Os*%1W*1n2h*pNniNv!Ub+*D_OUNIzGE+njIaha*v*UZ*#w}P=dbK+b)kQ$RI?J48U(}b0vFREIyA5ftjf1Mjy8riH1}?*YstSl%N*Jw)L(xC(?S~vfDsL+o__)T?AI$Ne*!HY>YKjw2RODIq$*{_KQ$m2&GOegx_IDo!bI>YK2|QIJnnC0b`g0yozm`|M}6>2jLBvT#n@iHXn0pm*+E%n-Vz{T$64?lP4bnJWgQS3V?Q3oGKFP;o62?RJK@G3L6jxc12W8<=(Jx(QthVh_bmXmSJQjdh99|bj=Hw6+m;Kh+buH+YPKMEGHZOMH_OcVUT>ijNZ2)AGsc5Jrp(mh+mZ^+x}ldfe>ov*&dvPUd{S2V#pdS)qP8Q+_YSwMl_-)#+`-G*ID>7r^>@hV>SXFra$M(SjTXP_aZyw<CzS3UfZf-a7)#vU`-7aPr$ukm84OMoo|u+<r^Df+=*aScVh>a@G%47{j*BhQE(nX(pzjW#I>;)|9tm>#@9ArnJozYlEY{_WghB?9CSj?X9S$=js#dZx>R&H<GuU@xi1Gf_i8IW4?!d(YERQ0i2NGS&CX=1zyd$hRzy#vRqLRxCWUTDslEqS1`=J9vs|yJwQfPE=4Zr{Loqro^jjjz(-Ip!912M=v)Mx}Rm5Irlhs}#Ob5-bOFY@e6h02!;Sv%H=ZMc1lzEu~nT#+n8W~?Y$t&F7{d)p$Ul{LqgF_|a?E>2ZiV;AG7fz^Ltyka`<p_iVeD+1tzuTE60!*nZv#F9|fU@YGtt%fA~Hov>BBrGKoGt=+1Uo;zsx1QZK^$F5Gi_neMwtK_VW<>%us0pXLL4ugayfp6-e7`=A;3>g>M?cqAj-2iR5LrKU-+Ju7e2Rm9#OAifJEbxu0J$D+o<n7TP69&qV}KS?uQxZ0KQ!J#zS8H(<z5G7vX^Q9X-Hj=o;%1-JV5@3x7yw71pM|mfROTk078I$f%aFYO&#GRU?%B4k~6u^?Ujp}0XWZo@dzIN+wrx(e)!A<;0-OQp}l<K!4$?4NLiIKINd1~Tx3Xp+v`Cu&w~)rG?b8tJU7n`F-HBjdqa9Tp4qg`>Vj)0Bt6Cj??ou1<;zD4UR`F`^!&OVohfqMBZzqY$+0%*;C}1im>`;c1NC{^R9LjM-A%iIH_vo}bTY?kolqZ!8V$aT>_?v9?^!6lz6tD^f6~3}Vtrp4S*T>sk$jk!e@$i0|8M~X5%yw8;J?j&aYm%T#XT_4#<rAY1x-+^52vKUGPBgoTZZW!>>tH@eQ0+UW~s+72Vg!qvBm+La(2@9&7{ix1bCjenEaxRe_!q~bOYj-S)bTFVO9Hrz<yE)SN>tN$yh4Up!d}W!Sm^b2YL+NdL#D{-A$io!UXovN9_J9h>(_;^b~^p*50-vtl^lG@Oxn|iSRc}P5bYObvEmz#C~c-8CKxu0^M<qpast#Lrx~uGzNj%xBBLMpSg{S2RSd5O0QmHg^o#p1hw|{We<GEu-ii*y7IvQN4X1^5B`VBc=ItX;!~TP`inF3Pa6NT%~1T}UHY)gHM*xB4<p;rCl{c(bMcE>KN~A%>0*B@!%>#P-y}-;$rX}+gz#OYbQ;J)(XpjLaf>s&s{whS^B-TK5dyN-?)OUAxA+x~kqrqfI8uFj$dl>nL4hJ${n2Ir;9<<&Ssp)SY5I;3Hs{X6-ePL{z=!w!A3s>rn^q)z^5!sS`(AfC{eaQ%&2b4`_%5~(${jB<du8`_`#+BRT<3EfpQdG{9^TlFKctP^?U&6sUb#Sg1kWwvCee2Dwc);V;4h$cEV8*Hntuq|W^z#RrdOS|^R89F$g(T<%Yg(+Dk7Am_38gXsJr98$bjHMy055qGDzBf2Nv)&3&XRg0dT=CqPrmsDk}+6x|DQqC`#sb(c-*}CR>*+4_8>LI8(r9-zs$n6amJ9o@kr}zVM9NTY-#T^M^Q(D<@>vF#c-dc$}c$p>gBCE($?LB;e6HJ~qs|F|Q&S&W8kWZKpDwf0xWxj_kMT|A+h|tc8MsBNVvLvlM`ChRW?B^Vv_2cfurPB%xQbA+GD?y6P{o{KK+1D2U9PDo#7cY@!QgOd>x61EfH4vHrz5oW`yj;psO>^vF<-SkdZuO1ltdRN)f)Z-=Fr2FO{>e;Y(>bpyACg`x~F-TQ!z%ypP%IY6LpY0M9#O|C4SyRkv4$O~0+{Y)Ix$q7&%SI>|8XEfDD4CNW83wY-1iRuNB&lZcpY{**|BzXf$H_bLS0BMZcJl&=LBYo)K_;%w0n+=R-LxlCpUcQxI;1lw$1)d(D+}*uX%E;K1gw!=?{Qtl7|4N?&EdwzFn?Zd{>_M&!olcEdr$cpWhoitCTzEG1U*#~<#;W$=vWaS~WN28$xmvYe0Sw&5R7KK9$1W74i+Zt|RzX1#T8w7Fs4TTIsf)1-UPz59QibbEf>jX?!$nd@q@$8B*{u}?1Gofr8&D>#!XXLZ@Xx(Up$)wkt;D|S2@{Bkow!)U0tQU5wWI_hginzIk8Wy|e^IFA{Qj03a(P`#Lqh6R8L)^+^hP3rfkZ^7+qLE}*RG;?y9lZy3au4Ics|<ROs9J@OOn+uMUe<hv`OG@S!)WMj`^d`Zzo5V@=dp{UYAPQ?QUEVGNR`S4+v9y5Ls$igbcb*y)kd3s)%(SQNl#3lse3XTBnfjn!kgSJt!gT`1mNp!~mg3y&g+nBSf(|98PRszWBN>>9L>Nenr>SRV0E=azgaNA=PrRGEBG-VLvil<K6GFAmSGLz}AkA>vBys5V)T8%;zqp^SpfCwBys4&KzNm&?B9aA=3i{Xjq8|_MRJHbNA#2xdB@^d730XPIt4VSEGN)8yB`Dy_4UO9|5!38K42*$9gl$>H99R?p~fEhXf1~j$^<CClc8TO#&3lI29CDHC-_3QY@>WSO}a*;(qVRg0^5QDym9RD_rBfJVBsB0D-9?ut0+VF9TsLsHXNnpI%7#Fld5-K~O!GkB>^HV@(rvIf|uaOemF>nNTbQk)>jRJexuB`PfYDRLd2|0){^{i(souuo6dyIiNfaCI^wn<MC7nbrn1m`|84z=fZhFA6J<mK)`@aeE@{{U_dYx#wZ}n1oYVn2=w`YV5GXKr~pw=e3sP>Xg8nTfM60P?88z`AP=*dLLgA3F>9}ST@wLU1yxi~P}BuW<-r!VZkFqc*k<fr_On)HC9r9)0}9uHi-bbNxyrb#Xh9-kn%Ikr3p!=2l}nve$;2eVyiY{}z63@AxAr88L|H(Ai2}8HChNIGj74nXbZP{EL<Ea8AYhVqVz3kwjD@9MZ`VIu^#=YRQ!4$nWJ>JkNa37NCiFdqlwX8%#s_1J??E~pMmeF(`Q&?V_H*yY6AE<x=E*H(fAgea!2!DwO)Q5*wA496n-moVLyL|VDw>8us!<1m^q`_js1XoAaBT|QrEWwRMkWXjh@A*wET)Xm<9*W=hL}(wMLH#vJ(<2IAJ>Ng7D%7~Vu6T>3143?q%HsvF%hy%Yf7)M_gA(un=t`R!O*b)7b#a$F%=qL1@dbLxuru_d2Bbm0v)RPbttKTiRPxmxguou&tJc1*k?EMoL5B|6Gi^#{QT^^OakG|6=t`4cI~doh^E1#BiE9p1mor?C3S!JF_VdrKD#qFef%&kd~VF|lQH%-Y^TfbwSV-;n9|7-QjT!Ce1@{U<8%0;yMz^u^P7S|2=Vdd<Vhv<W@pJU^7it>)A!mjyLDBDYH>DDWFY2$CcWbKH|dL7vZ+?o{Yu)Y(qV9E{|MPxsM?T*3VX{U#w|1Ltg*7l#FPwUM|O{qy2C?*a}n>3KKsSk&?S9u$RN9;Gd4$dpFi0r{eLk&W>Y$a@AUzsK0RV&>Cmyejgx0XpDX1D&R+%ZMfSZvbgof4p3Qv1Ip;$9XjD-@u_M*A9c%b{#t2`3%L!ovw?GAq&&wfnez|oscG7q^&8TW+7sya^M%U={xUl~RNSpuZ^Z1M>bbd<xvJKE~7_gwje`B`SjX0?@YyY><v8<l!hZvyc=kNNvz7GcI-C^ZtP&!z}pKW3=?mp=&_)H&Ez)*}rx6IruPG{b1LRU>usH1LZGcrCp-U4VlwpJEloXzCZ<Ps*8vzwa0H1u8TY80xKaon>|jW(?PXk077n27vX@_x#faeq{X`C|vWF;j!|Y(_X+QrV85MsAigI56&}KcDn>_DS1f8I^KE*FizIXn63428la-PlpBs@XbgeLy43;$)y1*WT<AZZnNyWoypkWREDyAI$b`*8Gpv58T6l}OONdBlBRRYjExN&%GS^kuCql2O8D3(b2IwdRr?s#3u37jvtM+Z`YyQv0mQ=tM|P%?&X>4*YzU^$506$fK9<i)j72=G1ofX|ksY^o%i$y0F+%t7(AesMfw3B!VA_biooZw;x$Ga^f?QhuM>>8LPYnc`ym3VoX=5XlP<OLmRrfkc*gNKgEW0cS2o@Xz>@>lkawZr^78d!uBMp(Is%VbNvJuBNbq(Yq+_bO}NZfr~cosFngksd==Fz1_(mhPay&Xlovz^a(5=MT=(kbOuO$-r<s7@CU1nw3BQ@@-JvTJuS&Rz&9d@1L5Sadc_I{2K&-*@e<*}G=nh?Ye*rln|HI)Fgn7$72`mj@dmFb~_n|Dvz=WM+^TQm;rvBzmC@iP%mK4g%=)hus{%+?cf(>UWx*4fn8EQ2~RgpN*9uogR6zbSl%vikqEyYO{GO$d%+YWS4PDe4za|H`QWOO)@*BJ`_lk&eW%|`~!agqz|x9WAC}hG!9vJ@m=dAxh@h@L}IELS7;O1+$QcK;i5*NO_fL>;oxAw$9mvQc=J*+oSQhe)5bF4`m3mmYTqlWD%P3-bX^qXzb?jHh1BUTx~t72tw(x1jKx?{?es(ya~|i3xUm@-sAFK@$y2B)OFT=&*EM2acis0EAi~;wS8~}vn6g%mS~=LCZASC6(|C%4McEiNO;qi4Oi*m8_O5HJm^D$9Zk5%ov6z}hs+x~osYX)Gh*+D;JSt6xLH6oFqu9Ut+1RMpOIhKjCVjn7m8%sRyNKMybb)Drv4G-Oz?`b6oh%Fb@6EFxH@5vKzD;#CQ4l&$?@i$*Z2%gk;mUD9<%smY#;hUP-H>(8yqYc-4TqK;`@O%Tt2o-FHA_deFqVTu)7j9lV5*I-El^06X_iTB6Rf+%Y6Pe0@2BtW{Z-r?yZJF^8hgUm{!y1P?ws!LPd@LS&r`}tf3BR;`EyHe$vQS%N}V!Bgv`NMMx#H!G&sdyJCyCf%?uGEr3_Av%-zlCs%7^`c}@tU{B9Z<#@E#2Y=<x7?AY;Pq!Loc>;bLETn3{{<lFxVJ<9(n=ae0tDU|+twom67A%m|c+bnF@@}ndr{U;?eu6V9Bqoo2LPLA@a>^SA~C&P5o=##=I9sWuBubCgl*DSsX`JYB0%_8Htb4%)!Tcy$HD3;uiRi*|Tls?gDDBPBk`R#4l@*zU`FVgnN4&R?g_#)^mdKHAq`5u-0T)Qk4i}i#ZsZSZ5I#2pd|2?*pQnJTLA3KcGsZ&YYyJ?1U$jp=BV;||uXZjO%w|DH`?`RhESyLV!9zRY=oyI6%e=}_O3Ye++KPvib=4XYtaerGfoYg_39+M5(2V*p$k$|gZsS?|LAgP<GYEfgjZ=qG%@hxL)tN5bqS+zMS)?zR)HaZ)ai>k3zG&Km9VH;{UR8tr$#ZqP!ADzT<Hzg<4s>i#nQC00&FjQ-*YRlDPu2(gKsdi;HQ4?h;5$7hE>RFdri7{$=Jl(=$u&Pv9t4bEbC>qM6UQ|7d@-!|}GZbbPW_EQ`s}S!-A}I>3<~_+%B?>R|gqVS2Z8B<x=JI%<Vp*#`Yq?U1HVW7bP~pn6Dp&SZwz9R)l0wWD%Q9=WzR8<ZmY#x;^lAi$F=eP{ahWJHg`&uYHX^xH5=>U@TtXYFAsCfXE$S426-B79A!N!EGV7ljC|;jc-PFlk4FSNeSdHMUS}79;L8E~!UG+Hjv&LW4v7cf00(Ly5bM8V?a&$b_pXAx`!LG5Vl%9?LVMzh7rojl{Fffs(av(6G=t(bPG(s7g(4&0+yv@@+PC6a-^y)6gLi{3scii0&j+>Lg7ac*jJM@2^a3Erl$VSp=G*P1XzxQbL7+C~9A%uHFJ9JYQdD<_3eq>ulN+ofhM8FY&ED@P=Mvpk~=h%Y{F6oO)#D>Su*gzjvVr4GUT9`Gd%q?IVj}HxN0>oihChCOest#~$FdrD728;`)atW~6gl2T0aY_kfC~<%ie}0DtCzSpVP%`X?GkQZqgJdE6A)PZm%!f%GBIg#d%O={3P2d(;)nb-Pg9IcNs)X#cu~e2~VKA5m34C-urb<(>Y~MZ>ks`YnYq0>UEG$%(SvBGXJRo2$7GXeQ+;-VU&LV+fsu#~&6iMwMIgLZL#@?wriJ>rLVE+xHr0nh*qwzs3X1fLE{m}k%QjX2gH=7%L5Q}03&{y$Mx|D-kWj!%aCJjiDMHFHaUm<L2Zj?Gziwd;P!dgp9t+HyGXr)*cr2;`xS0L&&Q58L3ps*N=V7YwuOchU9U^ohBevGzjAkktgP5r~KJXbq4DRlENIcaz(-wlM4z7_@3?NhBYWc>?bE?smGcCAoFa0a3Lo%;M!XHg$1OJj09CEa;^l&P_aam8kahw@A@g4D`GW4cT(SOI6%T&x9a-uIwl6z;)(bUrHAR6nlD(lj0K_*Z++`zcRHJq531Uu40wrmAXzT5Au4K^35gKNO$HYM*@{$C+4ISOlkQsFao}#+m^D0002vKmZ&b6bU2(c|e|KQNGv*L?Q}O%8i87KrJ3oVI3nGX%JC>fB+DP2nLe`03hg}1n~KPL6e$VzZs-5xRE&4cX6`N{=q29$>%F;W}+slb-~?y!q>_8-|=Pi?xf<0r~*TnpHXREG}$0!f<uuG(})tNjXSnfK@_Et_$U`wWE;*!TLCgTsUROiY>z#Wfkrr4J<sp}V6PSYZ%`mc`S3MamGLoNtZ$xb2q)U1FJ-pg7?GaySr_61MUp4i{(%d$kb(c|jGsi@-g7+>$HbZl*AB4F<5UF)0tremtEb|ncH}5AXRVHGn-!GaRuWTr{A#fT>P*+nwprScmmQkp+)(1OkGDtBB;b8?&R(fH(B8redD~Q`j)Z4Ge)j#mB~B|uVLJmL4`H&B&UFS=(;?eG5H_{JFPWGOoi7>XtOUJed}v-1^xxwpMLH5;e-$M~@mt0-eV>gLmT?FHGI!I*x0c)BZKi&TG*aZHxMyhgJB(v;l%wxeIZC7n&j8$%ziDQyl-4YME_24`22jub%ERh<%nIfHmisOkK7cLQ%W8hC@b-1v#1KIN5^O4A-W2wZ?lq!|y8Xa$Pl^A|ppaBfQY`LN4?>7N1>o|LjLN<FPJK%YXXT>iq(%_=${q)(9TyQ{Ghs^0ETJq|P|MeVpQE%T1PYlUTSop|?rxD0P;eOIuI$%1d_Qd&-JA~{ckC+5YZT0CSnbLXZoq~C{tZ8;)_(Fkjl4EG(-$~;e?L&&BB^u|SQ5za3+v8EI+(ENKyP0_Gxn~$N2WfaEMh<xoNFf<JK~*>c?{>U3bEH`=8Lph?5@P-SbtfD^wC0Uae{S6>@iJOwP6P=D}q}^HiK!fI0hHJ>!UufRl>!jN^1lKanNwUK}Vk=RUdLzhBY&x?8ISK4rK=@B6VQ_G$Y4;9^?p#V>!FRY36`gCB3L3&juCZvG1^i{8>jaYwRIHoEz8JqN_ER0|x@+03sX+nFAK=xe9%Yp$Y_d7>^=8z65Y}rw+TZ^4*D*-)PjGtV4mn9Jx~Wk66T}I{gxAnQ168`HJU!-JMAHN?3-HFCgrjN<C$ONB=`8O*pyL_aq3wa9pjmWK|DL3rkC*YwEtg*iAMALMB9nc5%hgr7C-TvO+`1{Vb~O8{Bk4<?|;uy){<#45A^;MjKG{*Aaa^IVSks^{~X54r9NFA|U?n%5W4IcX(3QNt;6ZuLHp>Z*h?E=OV2O1o=1ym9lfRAbM=SBwr1H`C1IrHih}P9+LUo92_#gF0)wZlOd#p9OMSc=qPYSiHizii|>QV8r^_vHO!0UnJbN*>{H*ehDz68Etb8u1WJKi!@S@2b4LO!x}t&XS;z@QxDRcwX`|)eJt#wMn*K9dwbf{!bR}c)eh137Fu@KLj$|Q-c>(4XeIQJ*F)Hpz(>)gC5>sWMN+g#uJb&bwANAvd_hMTa{8jx|TfEq`iMQ%;bjEdPdrk#bt>fc<Z9H(v0c~^H2HSOHFz`C~S{ym-MS*)alC^IEXvYMkIebPkcf^6LRgsm+BFF)8lK~^a+)NelWJ&fP(N*vo=lGU_^FY5lPL`)mD~-mPTm>+=3U$s&5ook8GI*Xy=|If~=~#x9XA^AHmn(77td?{Tr9~m{j0MA_Cm9)kev-sfFOo*r^4le1LWbN66Jg{+%AZ{n=i$w<{56t-+ANrCaR3Kl28H1A6})HCL<Nv8*;lmjh=VqTPPb$l@s?>fGH+2^4JrVKhD|M0xEfG<HYp_)tE_!7xP_K|?dJIs1IF<5X2gw0pp%w&ibbdL?J;kdFnw2nLMe~7{`QN*sfvlpddujE3Or5px3rnIrRu#;W{p~&_&WAd2Q%f1l}gNlTM)W_721(A`pcm|{)R8+W38A@k71@XKU34$lfT;AIq>$NgoRuq_ELKuXho+a6R%+$3Z(^!Y;7a5M%BxAe{S}<+(^z2<-3^P+gp3+R{;tA=U6TA*ch<|H<$*TBr<ynaE4d{ra4|m!*)~P^gVGc)7oq*vHVgNU|_I78tW>d7k+g*#sw}}!j|oqNm$7?_0wRnp_gB15>&mqnB80zgUMbXfBm`E@vd0u2^wE2GjHq{qTxy=!LQwGjr$Rb=FaO+s)y_Ajy(_@rCPTYk)KJjr)y@PYOeQ&pfQML+H==c=?XA~GpZ%xTI#PC*ANVkc<pH6E&jZYgW(2C$OlC)F*ycZLyh_pTting*YeVG>`R|L&{6wN>7qIxYg#}{(n@ZjF-uiM=v`-U<=ar{rVsw~p$*}m>}g|Rfu<i*O{Y!714NJYSgGjYw;@G##Q3J~I!Q}S)O8h!tz}QMsU>2v6SsN5-%jjJv+cG>oieR$@nQ`2P;F*Ps|4ln7#hmMRnp4dUcn>LTVex}XLL@eMXR7seBLaDx|P#AK1%v~0!gWWXOtWRBaN5nHQ-8!;zUmCd6X{0M5Y8RVage0OitB8KLAh7n(9Xg7p&kmLF)hp<_!hhKHu_fSbC-<xmW?SGGivf>*Z#Xh=ywrR-9^;5vG-KHg51MqMQ4DgZp8?>HUOVG*T$NPsK+s4!cp4guEHZTO%@i)R_(g39tW$6m9ib41PBgyX{d*;fP;4lb?Q2fj>WQf@C-s@;wJ{DC&w?gadmaenmQYk&F=%)`H7WXYt1n<BL|Zz^P*>Eeh0><`_4lkMLh5#H#rAq5;_>IhNuUnivq@6Rc}*yHNM(*gNq_l{axk7aZxi(1u}TB!S`1mQDVsVsxRpU%wuKFwqgPM9>9(ir{0PQ43cl(1A~#ZSm`PwnaM(qg#DqV=6U#P<x5{>bXPaV4-a_X`cLayF{sQ3CmqLxbCV-6HI%e!)$E&OH$Adw$)17^=*HX8?==QBn0td16E<Ec1<y;SD3ih>+u{bQf;%k5QEd1y)qBefU_AGaiHDW_zkFAxpfgGW`(5|<DU%|IkC}{f<>yfj63<|>x;@I?@_v*hz|C8LxsIVI(Y-(Tt*2otH#wHa~fIuzil~FxGqK16pW<@Kly7%qKYXs5-$r7D{-T$4*3sT^K!2pCkOgv)?~8Os!cP}gbofb0Y(YIXPD3;{g>jgkVyq&>!_}&X9w&8oc<AcuH6Ro##J12E?B}Rt`do1ZUTM287&4~+E;RAQHfBOo*q1Al@DHKq~s?rTZ|nn3R1v23ox^%b>}=lJTi4I^&m<#dppd=*eKEUtS0S~{6dzJ<fCSu7utODwVzrbin<f$R(L|BPb3ixpUe{GnA1m6m473%$w2a)&&C8$7KMC+jlM(54tPK_%^Cdcg1_~%ifQwg4ldRSk9BJl2?NLkU$$lljtr0RUE@D6LlOxhW9Y|(Ypadb2OZlZ_5IcBffj3TulQ!&Ark-k9N4cr>p#<`-Mjq5O#2s+F;2v+({^B*?N6dSl%HDsX_lY+Ug6vjTBR{XH(?JKi_vCkClOd9`3tSq$Q3Nt5}MySXUcrmK=QAwSFpKJD*F{+=^?3&Q{@{PWU<D1RQOWgp*=jhNRP;faGYqx^<kJ3s})A1yEGlaDg>!gCyn*IP`qU$k<mbc9x1pO(6!D+ob!CTiwSPr@Y9lUoK~IHge;et46mohYth)qTijB1mTR-lK@*XvY4v6aVt^1X_8cs`7g2bCWye#z+#Rakmoa8vfr9WfL~ueiLE?lbGgftF+kzx*Gc08YzB8Jk)<gc^J~=k_EWGX~P>wSTq8+!T+ar}&UK2C2+5%GY)+FI1-UXbt(oi62%ly=}8DrgLukv67FU%GzS~-JmGlUVhetC3NV`~7_(ZOMtBvX;I2K$gD={LhNZ;h9dJ2?HeoFAu6ap4=`tY;Y~>TbL~JjC{VW`XE6F#&tk9%^pA(49>xX_<T6k+|v{<}3N@Jp%};OP=;;j2_q-)j_!$Uur$wA53if7cHjIB<fw}6GtiEYI9(Ujitgh<^5lZN0o)SIS|%q%aZ#>T)s+Ie4wDMp9fU+dw=s%Pv_R*9&S0xmm(CEw$GTevcxBhn7K#Y+Sx{^u2NRv68u>pScLQ(u!Z6q34X>sQXbq3o6lK2j#p7p<%ZVJ($pcw0a_u)BR%uL^q?CONi3u*$lM^xkb6{`V%k!bBwnJYi<#nn5?bn9p+q9<XOn9p^`6UE;rK9ElZG3{(_E^5HlwGS#Sf`suF(jQxCe-QJhU4%kG6Umq-qfSJ<<ARBu553iNh72PJIaUd6N*gN`sA*U-I(fNJBhITPJw~2xRmsyx1cUD5hFbzxB%0>_LE+Uy!)K3)1d{i;hW2sAe|--ChcHetlu%ftIqe<S={HY9|oJC`bH@==qt>U>Y)kVyq|ua=%OclcB1}SR=OP)GN$qW=z{c%y|q&VL=OLYithPAUbtS$oHJs*^LmZ9geZ0ikZT+trB1Ac{4@Frw}5OhZN+!$C6FzQHdZ=w+49hWvQZ}h1sKa`(RR@>;m)n3prCB^pucV=fV#zIpGPijV7hjxK*I_?^<XcH3)7r(?134bdTE`La2B}+D4fi#YJ4JxX@Vv6)sdS+qgiLpN30z8ZZ6shD0`>>9UT;Z=%#Rj`B8yUU};zcx!wLzEyE7?`Aqn^1-Jx7ybw|iD8)H+{>g8uM#TEaXxjWAskBVS?RZ#Ix{109kb{*Ro|U&goJT$7jm||Jif$$9SX>BhUTi;bg7IH3ihd1U*^NaJGEyRsB7I79W<@A;Pl~<O3NP5<lCL!Tq>VGV8xq{AMqYjL6`y+t}rrXW%gVk_lLdr&dJ`WXbN3n3CcJS{zKF0&U{bm-dqO>;^J_I|0GldTf8!4C2U^;JORmx+ii(!z9b)is}@t7(Fl{60!ndpDK4w!0hD%M_A5rYuW?g$=1kaAOqYOKA`q`el|mE{-CJaUNsIAwmt@#1`mn^Fg5V=dLZHniws1HH7aGvU78^?|0!p$%9dc?3UtY8t%Fd<K0%bOtibYbh4Pt|NS(ZgexoYEdsZnKo^$A}pPJW=P8zXK@jrc^b2R9JiLZJzCI%{Dtu4n~GCRbkw(;2j1hc(4eca#M!iO^3q6wpnQ<-a_|sAe<CHPm+IiLgoQS^;RhA|8d`H$=1aI|q0#-mzRQ1)Z6yicr-x^w(59pZN)xk`ZT3W1j<7{o8#L%)=N?4V_77P?xk(MTB+3%~&)Wf~JPEWToO#aOi32Dpj)_(Y&n6xuuP+6!uXSEVDQ^oWM|*tX56J6G8e8M5K@?lu8A0|E`%wbkE{m>q~UvAH-Oig@rnbjg^paGlg*{<`CWK<;CEM5JW+Q<bpZ^IVV3pz7VCKJP?|+<N;nZ0arDCK9QmcD9Q}=)hDslm%B0KX5obN=<C;6B+we-xM63LqNHo!;G4F7WnfR<laMjE%K~Zc^;jbU|8@pt<{rJHmkp(sl&~{9Q1VV+?Hq?)QLiL+FZHG)0HwGzfvQixJdEL?GNDYKWv<Sl$qeuGI4UByx5|4<;RoP2gI18}&8|t<2I|_!29jJx!mhedJ`79ue}+FsNC(*iH3iDbsaC&rb#=tc7z~}K+c2dmF;)ccDUxrlDBo(sHqY&04Gy<UxIw(#_4c;b1g)prD0EWkUsH1up_$r?F@J8$pXGl@>-Qm(0_EBB7=VIWbn0Tchuc;|+1^>FtWrP-jjRCx+`gij&-fsMm<4_Z7eABAIqqb%$+hwR+O^K8xvB~rCJ87nqWJ-7h~JivXz!`c4a4VJ&~+40?QiYJ=Cy{(c_G69<|)(H5|5zhD4jUvgwi*u+;Z5H>;YwLP9GF-TLTP|9q}*L8Rut&G!5LAYG()V37H)&5B~M&$}o`>LQT~QT}qCqz@t>OaU?0IMS0NS|M|**x?U^pGjsAst~BU)^JK)#hlENkFS?@Ek&h}jv9`GCt?TP)uV_^U)5E>Uy$EcE<p8Q_K|B%chFGc!X||~=h!uDJMd-JM&~X3)9pur>kA&{NNJC|i)np^SLe#%~-5e3ItP7$c%8c#DaYgz~RWDC{LgA;CQW>bC;hv22g{7~HhtuTO5e=R$zi(kBqN4Ts$IIq@jd;KOCIW@MZ`~AY-!-znY&+o)nsV5qg>}U~DbX3r@KaryOVSfTJhbGtWX2M_3sG-lXxqj*Fa}viQlVrN-M>v73;9y&-^r`3N_2^1(WZ28Ua3kZl5#&#ASoTvL<vtVk7b!)wiNc*TJ`Uj;GE!~mIc3R@KQ_K)Bct)NqPaMcdb~S33i)NMHi)pMB@n{`5+{|Usc-+CWy&q;f@qO0M>ny(%Iz@XYbFpI)YSSGKHOl4C3szTLl<k&f^CDb{+khLU@cpP(HWxQQddr_J<4yBl54Zv;l>;tUafzh32;9(ku}~kUzta=S@G(1>~%KsWYg@`R+Ya9>dbLfem%nn8<v7wrUK>Gt>2|RX?u}nKkGpLz)jw18&QePEb`-n2op7<19pt*c3&Nf@-9r%q1AI`9kFX3jGy&v_O)Qn<xrG<>bdSpx|iwxw=0Gu8CyzG$cf>c1iZ_Bukjvchs`xp*n@4cGu6U*T}KW?5M?HfoWqbizP&cLu+(V5H{0tYwH0^0P4*;G--J<Uj*=3>C|3W3yjl&nqhyRCgwPN`QPYO@MXWEhENZUC#p!cZ#wWaN5;$tC)Tm$#?UejzzcO)nl{+|A@cgL+$FBWxJNdyV-Ao-vvwF8vL%O^2mxY%?RsgiNBG<q$ji*j1rtL|rE67ug>3pTKRZnG@Ays@rg;^E%ojKVgP2y7ISttyF2HG`PbbkO0S#(oS@q*!vP~HJ`k29^hIo*Y&d3G|8o|-#O;rU|8&meMq!7d0e;B=*X{cyB{jFPidZ%P2jl2ZS8-MZ*u5lQo^eEe&V0%7CE<~y$=72bmVe;S;BD0^4;ERXsY&~%NV!6G?{T{FcISR&N8g<xD5W*9AYq$%e5u`-y<su|XNxDbD(XoHKeBzgTC{#9)hrSbSar=r96Z;jG`}lwJXgVHxmAt_fHwlQb37zhCFES38$&Hax`sQkm^L2<JHk$~a9)wD>fVwaoGtTNQ_d&(UGaf#U*hK9|Qo~39p#XX|(C{u%FCEb~_!$S;sj$!F{ybjsjp9F<eL4ekLI=T%pee0gt^9el_vT)zt$ibV-Z%4#>+r8aExc*=0G7Sg?uv}$`8~KcXDOTkC=IPSl1i?fb2h@_CJbwMoW2-#o^Z#@-Lm|rwkVQ5wH28CZL~8gWtuxBQ2C(2%~bpb+BSciXHK<juF+qD`#sWb@6?W0%U7Y#2fv`U;ie~#I46}$Px>;M%R(Mf^ei_bB=Gack*w(>AqcFzOkz=Z2NY`YR}CwRCg1#cz)Okb3Spj<B#~uC7BVkZA!805MBV2F5lLfuD$QjpHLLC1Kd{u;)40wD3n>3@1vhaclg@)40N402o=HVD8^-a)S@lJ+)pezRv;@V`vh;k;)dH>X*Y&3i<#6eXq$a52mZcPBbD8)&1(~p|<Xkyw-muS*Q(PMUT&R32TYml~f0D<I^t7;oPWCo(#F;GWc7ZdYfcGiRo#28GKzRJ-Jy@C4a7VJAWr%18d`Q88g=W)}g&&|;{Vj%X{=Qd@Pq-(X3;SDhf6F{hbJ}D-stGW2Cy#vD#!-*l+SnTOZcDemfaDi03NID&0$!jf@;RV-R2=mo!O~<}9pPw=vKv9;!K5njzYl)(#jBOLS$WTFYfFu?QRv0o?hHuB-_y)-Y)<pRX{k`N3~qSt{a{30tzH*KKrg41dRYi*A!WErkx;*x{R10g;DkV4I@jq*V$gmNwxViRubiBw=L_>Ui)DN^4!v7ADH<!EuXcf)FUes%X7rJIS1rqvI3J5`(g$Mmp#ZL`bJd#e<oiPfPI!s?@EQKch7PV?L{y;dDSFDcl6Gxv4wp7FxgwGC&TncB1sA35kS8oCMzIWEeaKEh0FqQHLZezGDk)iP<J_cIn>@TXKbSA@R<Ys=VL6#FBaMUbD*XT&kLb&Ys-(aUEjhue*M3)?`z!9Xz_nn$)-cNZD-GkIpY=ompZwrwu^?fk0ay^`$p4pu^2>Fo>KGTLgG>67Xa%W9TQAlQjG)B}+5pOu?u?Rt*3)!~6e&j#Scrq_;&njl&5C@D8kmt&RW>%V_D(V?$0J(~m5M76`0CIaNx5<g+xNoCLZmc_0QC^u+-3KlOSrAkN%3sqNd!Pc<_0hE=EJzn<h%poD>ep){UGewy~SnYYM`byhoEN2`s^(+yqZ3Qy?e(7!gKIXRX8BvA(hvz2FhzcVpLVtTTGxv^cVhYF`18RkZh+q3ov33ZtocNi+`|QzbpqEe85puUR__dJT}vcwVavD6Tp2YXirwnk^{qB$ci^@Aw*q^73>NWwG=Y22n&N!mB(u&<R+Qi5MFr!(M!51SDQ!Alsk@q9e;7UcgVwB(t%IBtnMPK$0!|vdHP|hZu0r$RqH^ha%R<~Q>!%lsK!Z7P)fri-vE`#FZc&den287KT2OUpHyov0e_)wM$_(AAXZ*TdBVd3&31c#sW)-L2|yUFg$VQ)rM)=w7k80ff$9nGfqa&gV&<~(Xp>VsYA4yH`7*8QS7M5Mo~eJIm49zNu3$UJ|MhDRfxl?4SG1?%XhHk8iIKyuX>5Dpb)Dsw6>pQ?F|=XJ8GKF;5wH-H((-8au*1EnXrQ?AP;^LIF31vso=39*W&02WPw)jYET~jmu6!AMyru#1vk{(yN(}K__m7P)lr3Dsl+kJAh#1ocvpK@nkj`iWa{O8RW>&)wjnS|UBUD;dFSxo~<?zcjuRtJX--aj4@li=~r}7Rs;ssj#kta9EX{q6Z-le!oGz@{3dK_F&om4J&!lwChPm0~t|D#Z&s5N|pn#xh82DXSff9x2u%qDKtM<PVR7$_c+pJ;!f=J|Q^Xb5YcfNHgy37S-rUrzUMDOCY72`7klr|{@*lMj)ctLo+yR}$?G?684k_W)prO77-f)4e`O6esz+04wcT=mG)tA7Vy&>cU|`i8eSQaL#|Y$~<>i%DFoqjr^<@xh2a5`!L-O1{VYX)nt(UK*h07$aZWCU~51aOJPpM#GCiCA+q?%=WjqEZJa>^@5W?EkECqFD3x4QKI>L;);SB4Gblj5(4M10OQ7720wB8QC4?~VPpYn-up6g(`KL+-9E)E?2McCx0HYA`t;LJwp7Mqy%;<TpJepOqHYKQWTnDR17NLa?IC*Lk7qD=AC&Iq!#?-h3Nt!TT8)Nb4P0^xsEM(nbY*In^$fs1pZJ@5YYzPg%K+6qn%L>^0MA!myAJ<k!7<6lY4$z{LZ#y=TYfdBFFvA)W!G|geC8`WMP-eXeZ9_(|A9XD{kh)hyS>%e-k#E&NP)ahD>($uf4@BX|l_F(Yii2&I|5eo7QA5h0^Y8Corgf0orXrYBUS;UmtMtn#QhHc5+J)v8qw31uKtAijaub;Xt|)SV5Pi3Y!%r(#nojVTx(kUgq5!~~{04H-3^uvyT`CjWmBjI*R?t?n*l?n=la19_CWmV<+qanqD%=DA;D!8ot>$tGvZ?LpyyB@+CQq94CE6C#B`@P!8aH%Ec(p^cy4LSC(zdH3OSVdc><^^KDl}*o%6f^)+zje#1-%MKSlZ9uJ5YHJWJ#eKro~mY%&lrmup&iG#n{@HFL4w~rw}f}y8^C=3o=GAnGK!miEq@FPx(g#n6D$2)7hW&XU~Z}nn9Ta32Y$5hJa;)sM>PV55C&m0+QECzO9$7+i!fK1RTsfi7&ust<d0lve~{ZO0r;q*L>=KGZ@a;yo(?i4MY{f_KvPI`Ov}GKMty}f?wjwG2bj(RnjbQt%0S^MAq;{2_o#8N;0C`>HU8h5gLM_*@M&Hkb8vRn|IYy7-2D-jfZsAyHhO$Re>K8B;sme(aHuQI4*!&70)gQr}}8~`3tl>)-88wanG-|<mA}S+T*rE4ygKVRWEGxyo@}Bu}1S^H%6nnoUC{pIhYj`#35+5k5yfnfu%aRG|Eg!UXT|eB`OYpiW*;=fcy6vsZb&hnP#kAgO%+JpOPLIFLFVt{}opVBB#5~EBcb|^E&?*-W@P#f44y*6`T^*XwEJ6*14YOt)%x7q`w~I5=hUq!O2fJcPgO)*(Us|5gI1YfC8aGVDKgn8gTR>kVuEBSqEIkSYJ>ta1n56?Ch#8kI1;r4uK@eO_dx$SSHk56R4XQ2Y4a`Yi{%6*I<P#f~Cv77T~SMXsPpBOH*1BGL8xdDS}w8fR_pd#A_Fccos_i$9C)rzA5SK35R-J`e?_K5m%u1B8&wmx0E^aC;y2|3@55&^i8wCpng2C=s-#}0Z%OlN|nKB7i^CxRNGY&j2&<g)^DCWv(xT|$ynz5;{IxF2Eql>b1sUumvpBU$Ve&)SPRwWQ7SLnKnT<@klF&<%mK%GE94*vYjL2hBA&c*V3Ls!$+6AH8dCDTzv_id7%Kci;6N}HDzYE*x$L|~R~GqBE+PhJwY+kE!qjV9n$1>ZjCM3LmDXeh{9Zeqj1XH_BMpQQ$|%{^iKOi$vZmL|i&cCKU+Qt@kO<uhh~t~HhTVC7Zy7LPpoDaxSW-4S>;{>(&|@+)WJm`(bWuKP%bq!WS$r#pCK)2njv`q>t6g|Qu9;IXHMzjI3@V=MIzky@2--S>rs|vp?q#R?d3QGb;W*q~lU;_byLprkg$r$74ZJ3K;ttNfkYMB|!M_t@&pL^Sl1d>0+(r*!l}bz*j+^wZdELXDg0yB`GTz%UF4W#l(xifh%sEgaPzu7cd7pgVeV^Rmdz`m^zve3)W=StY$cg|;j(rEct-~kOehO6BE1%MLUy6;PwBa-yZMX#)?Ac<Dh_%g%9WF)79S~XQ<vEdT6L-^~-uYxv{-ir&g9_eG?S`=D!^v1V+c34*eepC?MZ^0MS75-LAW~wQ97v~zZ*JbTY14d-vf9%9nk}BF?*^;5c?LJrGrC4TrGSG;Qe%ImyEUi%pHF4n9RI`ptOF(ndMB|^VwjqC408x)<CV^$m(b-YZk-8=xzwPvaJgUH0=?EYWs}3MkPN54ZUg3#R~u#?A%MXJ5G<h?xq?@(G=?CR(WV8~gkx8TtqW8@S+$X+-|Jm5J}yls)2bOtSx-3S$}?br^$D1=9@0l3<J0>)Y-6=nix=n^s2hn25-%QW5`XLV!Om(=!lZ<+n*aWOOqF19Wn}fMaHQUcGgjCD%T}U?=~Hs+jnSG4MyKpxbO#g+JuKAZ2N=_fV<n$319X=ed$I6MJjxBH1sh{9EvAQCnEg~T+9!VD>}`uv_W}6}y@eQw8cmzwWg&c;La=mbQp0C^#!5w>!P)WGkq<wmKoRXcofynd*5M%QrNX@Gre!N}8>@_#E*84<9RLu;aqLy5f_ey&>SPIAA27s4XnzyERco%^kZhHCI?zY-cw@Yhj9iiBjHNRs^0gG>Tbwy4kB9@<<K@(ID%-^_%busw$J^TtA;P1X87+7cP+dd*fa~M<uy3A5$PO5|59i3X$wTZ<*<w(gS;yMDKN3n!qs@kx)wm|C=UXy|%UADC<ENr+C~K(VW|kuSe-Z!-9}joM16r7tnPgA+uocsc?6+n88XTld5ql!>PX&G$9`oH6K}~cPR#qOdE)OO_%}~;OT^FKAPuQYoroiuEfSsQ!3jYa9<yG;uBHA`(-d`won^Yd0Pa;vKb3vO3R|}0s#Usn*LyS$0<Z4!78^LHaf0W1t`gk=k!@08xS1b`&1IdB~d)9NWQX6DA$?#DKSbgeT_Nu<EH?e1g;4vD!Nk+#N>$WfErtMj+PKnx1{R0wd&<G9u0|+7&k2@zNserTrp?Yr)i5Jo<!tVA=;=p3}5*^U34$-$Qp9it0%A~Z?hY9^tv7qFrHDR3e4r`*K(p-iqRK5Ma*&6bh_NbTw(|;%-nC$^z$inaEXg1fs#&BbaAY<b*MikpM5>3F^=CUbeOM~?IZ*jx38keUg?kesOujUSb3r%gDHK$;jz{a1N`AezN{$_R9EIxG+XM48+9wrmoGtiyf;uSV`+^~S&9WgODr|#2@j|q0Tx+gGtr1ElS`><CjZ!!)TWr0A-N}WqXB4H0r{%(MMIC@o?_y=}J8AoX>;gt|2BboWCfX3wLj#k{<&4EjE2s(MPg%(GIQGf-pj9g^gXpXkw7l_M?L*y#-r2#J!3m4BMT0~?jk!8Y8{5%No^2gP>!t=8PF=63YuP^q8ZJ7aFoWE&iKwI-|pQF;3@g<=jUlzp!ihD?Lo@*ec-7bW-5zZ(unNUxqEoIZa?ZqzdLVJAERHc+@tOu7Tqt+6^KwppJG9dJMnX!!~@Az{v>K0y0A(d(yz20Uq+lrr-%%OQvaFQ{nm2G|!BK9>Y^M?VTi3|tkTHvn1HLnZcpRV0V5BJ7cmDkY3LQ=(zEJUT(A&_~^$r6rqlPURc;W0#QJG{~fKd9)D6+iF*n1>z7z*FJb9n{wGR8hEJOyK~(y|$1H7qSoK%J($1=WB1pGo_l$Q}oKaO;A#*#YTUY#U2xfj{y=kIY#cF%b%(P73xYjh)<lUQ~iui>;{v5yBjj;W7q_Q49ZC|OWt2wX(D=(ggGxnw*g0Q5f)&;>pL9&Kp-N$12aankjuQeXMPjBeo-O9h?Nvua6SN)#3ynXe8oS68H$kgvj)O*|BSokRcwc!JFe5&f#w}nZvtsi_M^&Jiwd3&gky-8an*xC2Ka%1jJ|<itPjiu0|H^2<xiU2Vzm+t#%^&e<HT6<7RxGLYMw0CfODdGa)$vt0G9Nz(O|??JCo~n$=9(Cwn2nQXn4vHh~N4^iNTy${?}`vT)(YQ(i!*ukHC4LT2fWlC84U;P6dNjb6s(aoQ#ZBtJ2nzum!rLJzQ1~w^t!O5<*KnwEI)LQAv#qjeAXl55Lt%Gspz(P&0d2)`Bne>n12Nctw5RHiB4Yp6C<OBLUKBrC8Hs7T*k!C1k(29)(cd(LroF`*f(9?OTKRXK}tZ$HJjQAx8V;?I09}aOY7yqie4Ki(&0B8R|X#w7QOBcqTlftG-a3crNzCvHl%Vxy*IxbnCySCSuPE7_oWuLUJf72B^=Oj425W&<$^UEZsO#fBdIj<VWo<k!d@3f~MuVpQ7!C!^6mL4eba55&<DH<D*wKhmXT!|M}baZ~4jf*x88j<on_ng`LHU98T{TD!PxW5MZfWJs>iNr9H6q*4|NhHpH=Kd8<K<(ZO3tISmNvXgQbLgAKPD7I36Tu9>kDqfBshOK@R`YWycjEWg`^i2mTV4)cex6JiI$VqJ%`C}NnB7weu+VzE~J+nCL0z^VZd8z`iPOp~-NStAvV=lYk2Sp0$V@8yHQaoK4Jx)12IlgXjfeJZqw_t)FjsQ3I{o<5?`k4@;WXPpfL^GpCH_h~QN0x$p4I(pdj4HU|`>a{{tp_}w@(bR84e(H0T9)l{&M)U-u_p5LO!siq|*cSTaePKH>v#GE{2lrczG)Y$}G&kqA0=i$aQbu)U(m~$Z$IaVcB$85KF%I&Jv6}5LG?ELjH-c(rB~B1)j8Z-3V>r@&0&t-i#p#>&zVzzHaMk}i7~w>Lb9lEl0Mx+v1<^?I`1<;6!ci}%56@R=g;9`D0*;Zy<KUIRK$M6N9<J6b2a^Z+_6W5*)gCZaI+U-Ii#3aF@;9_wvcNK8Bg{W3SO6W5oopcy38g%=y_A7h3%*YaqmLkRJ|Ce!WPO^%)nQ&C3Ka}K8^BdVA7#0Bj8@NqYs8B3^n8U0_#5en!Vq56T^en#GYOV;K+2@<O=o1Hl;A>SG9O>?Xb5E`(-h@WaZzE&Ky3-6I(h~VgAr~9C^Mn_pI;JoGEZ<+A;fhnrNKT-qY-2y;K4}5NR!Cb3!COHA<mneET2eI@FX6DXoHn4QK&T3Uo~*US@R(bY<2nE)}<2Kw{gpp_>j7pY^YtRvQF)cXf|;%v8!SI&V2$q^(Zvz0s$7HW{LU}9+jqWCqlnBiPTr4yDxpcCep<nh{Zi$v(T87Gr@AQ(;UG&-ptqhokPEkX4Kvj<e2N{@q#p%QN^oOno{4>L}vv1B#A^j+YiebMGQ(-1&SMuAt@P&7GJwrD~<}wAAN-6PXh#$R~0U16fzV5H@Vf>$&@D<H2gWCZ9!cjknF0O=3V==XV-SFf6Q2(t=M?~%!dJ9X2-i7O!gtyFM4SzgP#te)<*}~Rk<HV-&8^r^PV-LPn^OhGj1aE6pZL$T~uWoo<oZEuap8#qsGIwbL1YXk{(pW_<}&?Eh~U1gJ{cW5Uz`GB&4cs3oNg9o!3p+C%4`|MVy`V0?n^$HT%aXrlq5FS9Yc58{aFOtS}2A+S^2Eb(1>(rhZGsK<#<-#>vgUSHXiH81(ULsy%IRy){ogXx)whPy-AA{u2C3&p+)L8bW$;`xA$3b>?g^(PX#3MVR%;GJdL~?g6m{8ok-5m!d9EY(C`Ahn{dJJhkTNw(NY-+5jg(m?$es!7f0KC;tVue}ZTkq{@_+ebPf3&d2_Xalh^DwoicycRzQYHJ#_tY8aSQPb3swlwi<QrbekgccEug7wLc0PcgwQ$k_E%IFfNbXxi*c#Tx7LkkFz%j~Zj$Y5m3VAw1|sA#UeP-h@Y^51ZPkcSj@z9M&iFC%=avR8Cqvq6r!8J6S7lO{NaQEc*P86gnwq8M>k5laO`Ex-_Q}Ze7uKAIWq*QzCHJPJtmFtl_>rC1%S_@~}Y#R7+NXD3WJq%<`%Oi8bKzyu`vyIvh{3<nzIvLx%KrMV-gJ{aTDVL$nToY^y&tb6nVlJj3O?vLT-9Y6C-^wrLl5{Q5M9K{8`Al_gMBAe?f9p$(<o96{*jN{|kvejqjrNPBPB0lu1UM{{I(i7+Dd2B0q?E}xE}j2v^^q)l&?J6{@9PE<}?%5GS{o8F7t|8^uNZbdw794VCa4P{v=tJUvwQIXG53l&diCN&3fmN5ZPBToBKrpaYhtMDVoMwh?YQ4f1N2l|knK+?KYo+#9eFiQ)D#}#EK4>!m~;Yuqhs3=JFj%=ZCjxaaMPHiWSN<vxWl(Bml2r{6;8z0D8L>K$T(d+e!I9OSh(&P8mp!Aw1)o<(rD142`DB~96E(8zV3`HVlIG*_}9fnLE?6nVSZYXIl99g+*;Jr5XNr>fn!D9uvk8HLbGa5{Mt>#MO%|NQ)L)#=WzUdACdup{~*?f1uEt(J8U|fMW|ClsYxU>HdX&duB>-8G(0>=D|CR2l^U15uE^<R!Q{gCY;M{2Ad!~O4>pLZ!s#?H?ZX*@h|-^5-q4|6&=ASeBP9W6E)ViUZ6q_dd{_A;Tp^rRZj!H)}T<e@@G$p4_Q1~bG~7;&kYd~^)t!bAyY^1-A#ydh&!Ucn=a)@(c9O)+0&b8E(_nh(Y`e!x=M)G@bXV^#VzH))4*Udn@w<res|db5P(WFFQ!344{Z0_qHseg^1swdM(9Xd1hBB9*)pUFnv5z*uv91Vk^C$1h0De_PXBx7q|0V~~LvGw`(4P8Z(EPa)n}feX`4Ou4oii844N5-3VLxOlKpCAX8GB6!{@+fuVtT-%^xFEzrSH(nhqJ4r@hW<Q~OqcK!7h6swBiX_r|HFSctbrt>gbxQ^<NP2e5HO~#5>*Z|2G(S;6BY7S7iS^8eW-=jrp(+NZ^NWO!vsT#p-1Og-N|?Ep>_n)H#E_9X)8#b8qzxR?uS8A==NJIg2bwBeT{cZsHPp-cV1vErzOYH5G9xDYExp(X5<5hN4{?c7*I+n4(G8=9)7Y=;lZ&tg68@^}bC<KbDJoeMw3i|a4?rj>7sg14Zgxzf_hRB}<yh^=%kHFrhUiERP0Ahf@QQW{uh@d{kfR;Ovd5A1qjpv54-i0@DJKyuHc>7`0#_8^e^7WtkdN;nT?#nzz4sFdvvUq0_;S|<{Np8?6p-y&L342IQ-(ZSz9$ywzty>dmgqdCanAa!5ebgWrHk!cH>fcpEJWmM9*g#Z>uG*J-CBLbd`PWqV4!mYWwgKHRBOM!l`nR6&CL&~Mahy3|NU6DI<||(_R%$n$`HgV25BR;C3oFIbIlEc-3Uu9?D41!sH#_KuC=OGe6Z?&NK&arGy0N)R5kU&KnO4!@(W(I1%5M7MYh2sF<p29-;&|vK;xOKrjgyp;*YT}v?c?gs&#X)kkHDemW?@D;+a8+tUa}o!Avt+H2i9{D(Cwq)SrtEzi=d^ZGQM8)Fm@X8x-#_3JO<{Kh3mn1feJnn5T8#v6WRyv2(R!8I?6I9474Ss2`rw{wSC)k_C2KYygyy49tbl*<S3H90gSvuMr%#(-*m(#Fb}7snT$5Pqg?QEnYX4niC{o!|Ikf$R!U5=NBCZ$yjGu7pZ^OM#GyP(!?UQe5U4~bC2_XiaK3SD7iofFWLoafIr}Cbd+rc{NkrnVVP-ZRmZn>FP(hGs%EfDYQs=%>z|}?#G?Z>2cbpuwjCe$rdu>mORnKm)Tm_*m5_o^F(O(|KmDO#r{tV}KwBkaRVsEsX7#ns3++;$<*0OAijy5C41(2<$V?wsZ1lax?{d;rK=n$JFHN)}imX4F?B4+r<s~U!vIHY)wRewM6wQ!-N5qB$Mzg?wGMl-?1ABJQ|F6X#_Qs|Hi~vDvI-NN7ku7-~eD#4+jNt<Gm%#H<%*@ZaPt%Gk+#o-4ROTk7e`<h&K<}jU-JnZ;t1?tZRIk(t4srn!5W>N5N)X`Xuj5sL!B|2MV&sTs{@Ne{%ELq+J`Z%iFhzsp_$m;$D2+k_^0yRM!$kynNh`B~7c<@9wO1f5V%QEPKz_)y9}&f%Z%gQIc;o{9(aEv!JAL}NsnB2n<O$thOZ;ON`a;QBoZa#5N<%sHGV^x<a>Ubr&Rfc|dAVrRuMG(ZOsxwuS)i*0x&CF5D6p(gpY_YyQUq(TkCThkSX%VGzV@K`pr99st28hEETa3Vx%`)@r9sWRjpxBeeD#lY<edgEQ%l-QL-?px^i&csb`~3K$%&m8+Zd<wjEs3tBLU;3ldkft4Ch~?Md|G#L7yAq4?<2Q0Or!hl9el9iUqtL8PV?Fb|m2@P~vKV`}JT^YZ5LHzOStIy{J5S<U&S_jF(3vm;GvIhU^MFZ+A~}Jt(a;=+W{PU6d*#*7CK>4|+Z!$WK+<Gp(=6tfc2C`V`wE=ObrxAU&={gs<KPz}!?8+5OJgexz^xPoF--st-obFfLLIf!6HkYG;6C+4*Hk>y7b9&GPTY3_L_4$6@7`S}B5C6jV;oT7kCsp~k9;n<V<}m8B=iC<<9G)>M*c<zm?-7Ze!|^uExI_3@aXu~t7Ke34TmP3P@t8W1H7W4KT-ndv&L&2D6l)<I852K1+K7w)e41t6yX4w-EIjeXdzyD01tCQ9qhH4@ZKps0))KT040Hp2T+gA2Imro|xTu=J7hDHaXX$5@VkF!1JhC7uf_m$$X2eiUXW6^lxm1)ayxXlUvgacX7+a`G874dtK}dg3G`^WfX>N;L%Fx7ob1#V2<Op(|6!;wiVYSb-@*ZBw9F(3%Vw!9O6suP$7Sggw$G|3CnP3&#F)u~$x5myl2$!1awodYr<y2bo&Pqx-wszqTrJeO}&#*zTIy`~*shL(y($Qx&ZLleoMGn4oG@y5qP&Bdmh~6OfMYA!R|CrO^IUlg#KLTYc=P;VnulmH_o+$f7L_eYbLcV(q+jZmPZ#d_*#(%lB<-ps#pI_;a2?Sg9qqn1oj@@l;WUV~V<n`#qmqz!*vcX4?$x9=)JMs!HgM-0`qYU%h-<N6H-{(MDWnI(u|g&#e{Q=@Azk6<1&_AfTxzE#-a^tweEHDCD}^V|8O4tLa}sTHr2?O^sAy2`C5A>;6;I%8?aC@oU*@Shu5p$a($!Hn@o`6OBw2)3T<1IriEzFTI5~xkiAGyf{f-Y^UeGl}wjTFdhtQtd{^@*91YpBIgA8C-BJ0S2{p;+_1eFQk<k>i^Vgv<Xu!vKY(-^dab~(hkCac6V>%IB~oU0iqO__Ipd|}+7NUvEYDZjPc%)8Y~wugDeo3MPWBq`M8QU0{14jrT!uA)xIE!vX#rr^qNUbdXJs%VyXR0YQy`_8?J7xYsD=%`)Q;OI^N=c3z*OD9Ld00DToA7IY|3{@R_deP3+<&S5K<t0$*UL^8wX0BP!|EIJ9b%u8v!n%^0p{;8x^f?Mdl4NQxvk~$mY!jchEd1z&H^bGVs+@Y8@yBY+{j-?EK(S2<m?BNM82^Z#EUnYMT?70<w>`#~n3d5?*J)c0<!umX4j<X2{jKv-$rhb^!s|0dKXPvC~9WohoTDkgOB1&otFEL}_wbiNn-j9m$9gg*9RbJ}=<{XOH{rn`1<!z-?vW+$z=Mc9p7Xxg2nso)v>;c2Fhx3Cf$KrkuFpux&^WfqPuas%s-~{&CX-RgA6!x<-Ds2CU_Y)`R)-_w;EsR>p%{gFya{Gek=v03FH8zV9cG|M`Epv`eeKq-#h2!YCR62!s#m63CHfNhylVxax3JjTjv~6QrmBLp=E)66xG{Lq}_iwyIMDqQWp`=0?8YjEZ;&a+I*ZP@XgDCKokNxpt4^$UwrAAO`tyYyJ(3<7UZBvHr(Oq#|0sWAmgc4Y{mG6pD)9Fi(mZ3%^V)_W?7lu{B$D=}qlLJ3zARiz}yie!Y^O?tpzdk)+bofj$4;$-GT;V3Ywj$y5qBb>4d5GRG~6Xc53G1RxR613$$Z6e3$NY%HkHqNo&1?%1%RmfkLN_q_T1(xH-AOo0~hVu1C4JF)K8%u0ZEWX0Jo=WhJ``eWlI7OSAUxUH$Efk*4gP<ep?V3PCeh2krgD`aBIdQz4e>WUvq;uiL5{7B@r`Jqi6Ju&FAiupz1XO(1t95N_FN)LchPX^s-kqzcE(Y2Aic+MgqD?9owtK$d7{n@ncSP=--$`>491-618so9PX1XBbj=^>}Vt(92I5mDwms&_G?woOS*#o~GzW>;fExnn(@ZTlIpWW<65qAY4~?z-$)X9&D=Wfs6@A34k-lhTO1E0x3o`hRRGYZ%BKlwp5YugYHHETn+fWxOsAI!;EHSu#%TVT$yyx`YT=k$+V9*hgH%ifK!qMd3~_W60x4oZJAzyKsLYKBnQtONGdh_L2mDbscGiJ?RCZ9a5F=u*_aJtBNDM#X|!(Az8z-1%S#~jd5otlV{0gb<IHf#EHcPi6_3}V8t3w7CI0;Kh2y230t`s&p=HAhmi&PzeKZfcl+~ZPy|*xT|yGV+?`Pq;X1H<CNgcOJabY>BDM5Pqgrc)jN6jIB2={73lj;V+INb#E-F=mIbB16qH^UFeZ{nds%>nm5>(%q0a+avcU@P3e48SEJI?K}GTPEoq4CR?zoa0Hz%xBgo@wg!OH8!wN$s;W4ms2GjE4lJx}L)w@q?4d>C;TrOw!8Y<7mjq+Cd6Q4{8?q*(Wm43_MaChwe08I!_t#Q5`|(rZ|aF=OtR3>IWNCdJaCfdTL2bJF;OCD4D`N`n3A<d(jLGK5{Hu(SPD!s1fP$qA`+aFzBv(sSz?{OJg$Aed|^2QHP0PYEj<ebO3;R&1J@e{*~MLS8>zdw51++IQ`OUP3a2gdkbAD;dUSV>~U2UEzMhc{#rE`w?kE2YOvh@elZ(Sc6QqEsc(m3MW!L=GqW|xX8Id(!aS8UmCyL8F-1P}>w14kM?r|3tzq`^;3&i_Ots8!Dfv&zLr$N2jL|X`c2pWR^qAgBpayG+F<=JEmcpQ;<NfH8uqhup0wO|l3KyB9I$_%7dd}{NbG>nBix^EI08TFk=yQeD>*q?KgV`b}BBGs(obaZ$r*EhK**ROQ+z#mm_!f}{O@|6_S0f*PEu3f#BOFn6M1ng>u;x0IDbw}8t97f&tH!rCAwd(J*B(H8*Qp}2AIzaAzyx9#;e5~@u>V(c5ho9&WHOhR1#U?~UIDG>@z6}2+|g=RrHjAK(aijlX8pYgSB5~5+j86d#n&#DrkH@t=X9O93(t)xI*&MeLwSIHEgCG|b?fK<CZHts4v{F!KerS)w>US90003!3)D*A!FfH!4aL9`Z4!e&evhRBuI{2CjZc7llV~-6XY|Vsx>J@cK^*b6RjxGS$t{$!9yK7D58n?wr(s%gl9|T3yRcTZJVLb2jOepae-onzK{q=^{-GVaP;TeitDm(Q<DvEG0mAl>H=bzSP!>#BvEmzhr7ECR&w|1)GasABGD}shPA-ikvDM=)>u+xD@uN-yo}<Q9k<L{RlDmA&pQo#L)LZb(o=}di<E&ohyw*@oCl@kabtMZmQhEOZ6v0Oi0A?`|BHHrkO{qu`x#{%6g+WkH6M?x$sbqxRk3|gL32q#JXuv7*8;>TQ+ujL9I1YK7M;|5Ay7IeU6HZkB2eJozni+*G6>EjDz)zKaYX@C9VQkB0T>kg0bByad8G#%*GF7N4qGQVs5A3hI%0m;@=qmv%GpwAJsSlucDG|GsD{y}&pNi_M{4qruzSV}7WN$C8|8L>mmn@JPWZ|w3N#ixCQ9e~@&dzDLoJ()$i!SuPQ7%q?_;c%<7+@)$cOqhb7S8>%>+b^)e=ZuSqm9c>(>?a>_}L&aOy3&XCYz$}VjBycwx62-$g=beH(@(#Tp}*IOL_pg+L$xAg6G;}@jJ`zNC4G!6ZVj3`X@|JQHVkLKEs|%*J;{P*k*IbbUv?VlZx8YU%bn}ufwL0C@9YFKPDqLn#)%=<2MepEmQpu24AzQ4mRt}E1u=Lia+#}u^jskWTzoy1#*3rdD^xhWkQVyY5ZvX1hWYepY~pIsWTXldQAp<79r4N={-3_18kOz#v>M2isJ!j!`1@p<<(b%VoyGOD8wn%XiT8|ap|-5l0D=6QPPzEc)z1$+0C%06%B5Z9WA{Lz9s5&QW_DnsLg9)b|_Iu;S>;7t9$JW*+-R50%rHR#>GupdLN>bCXz_W=7%CGG=Ia??>#%P@p6GRxQP5MD5o7fnsP`ig!-{Fhc4bY4)+M%x}BcP`CKhY&eo{MEdwn0{Xd=e>fjr)-xed<Gw`%w0YtTpCut{|@g#tAaeA_%rDg?i9Fb`KxKPn?wB{Y{Vs3f^diZwYULtM~df-e}YsDC0SfhgmxE8|y-0mPWtp{TL&no<!@%YP;dDqF{=O2KD6_`W>!&TdT#syI083$&A(>7(}FrWoEExV~D*RnK(7!dF$I33q(PsrV`wq3+SKr3%^*Q{VGvx5&Q$&*$&o9CvapBYGWkz_6;iD;?cOC%6Lf|VgDkL*|T-G3iz%E^#!8p;sJ%bv*HJx@$2OuC|t1n`lsW9V{-VbgKt*HH-2pJQnBfV1WYK8~Rqv)*BI9VaB8FAs3ma2`zy&BTU|F{_`kV{CY0in=Q{eXNEX^TTMZRyDI@`v9X<E8)Ce_&ghdxsiAYU5?nmERge;t$Sq|Tn(T(nM<A#kH3LWH$9Y5BXC{HaIz-N;PX}q;d4@?Mf;S<YiWY`HzWbYhaB@juu!E$^HXs$`cOEQf+R5BA<R53Y-4=77}K`Mp7V1azlrT6Hm16{=sx{HN(AmOBQ@l|9ARdWg{wyeSIz`*;&9Q3a}mK&C3!{3L6P$J0y-ABwZ;T&aw(<jasGC*qyDv+<>mGo_jrPg6XcEc@RCjZvctGc@vADJX6e?)FBNqGT4os6nyJ0YVgdu9KN-6<0*->OrUsIqV&j42DXATqoVy5MHbbdXlCem}|5{3t;KFeF1(Mn<op<C}bx~fn$%y>2jN67qS_~!9Mc&`trfL!ikB~Tq{vq;7Vw&V2IqHietBh2qzF1H!ArYb0hNZ%IAn-%Pm5Lc!M7#l}NMnnO;gtT7kVEb$5oLZq?B1&(`FenaJ0)dS0*R1$`>^cCf*NS3d<-9)g}_~WbP<TG85i-H3{aek`u-?lIkzqODwqOpyljwl6>E0@4#G<&ZVB%l$8}lC*aab?%MV4GN$m%j+NTG1C=*T$3Pia81bTKdK8Wd<ct)m4Zmm+KF}Rq~QsWrPMZUA1^{nMY?)Hv`Iw6W<Qr1~8aQ$|o*VH~wZ=*)bLLCQU`XscsIX^dLUv0X81Z#Lsydw@&`Xu}=T^p!Pw<QWCzH1OA7(*$%OSt?Yngl!su9ZAC;l)~YQqDe85iEiPp(w+&he#40<8l4+GnxAqm(HMJ$s^-7<?@p>#E^AA@uiW<u4<DUrac>t4{e~|8y)Dz#V`Xbj3I@)<x9r!Uif6$yE+9x6$rvbB@beP*NF6o?Q2IRh`dT6b@8<d_UjfGcBy#!_t1@VF1}U<RMMTeqC~}4+GaL;?h2%9lD!{XP7MU*p4mnlR+phjc^wFRkmW?!k!I*p9X&YXh-0*=b$M!H*heC$K2$}t9P-dzSA<o18S;9fxVaLfnzuWdBD{Lib@fEZ2~}FYmO-saBP6p^tJO_eqpuGLR-&i#BYNz^%1sfGQDY@G|M${+uK0=uwrz%kNzcTJOzpmL;Ljm%0bnRZ=JQujUyL=JIWu&hA@Sx6K&I_06rxhHT9(aCV>4LwFUwE8E?TFku!P^8PXnW^n$QiEcqJKc<(z?Ct4y7AsP0IjEG*8TFlC>oFe>X5u}qBUsAZhBp7RYt=l_2flfq(#zewn$b`#GX<l;qk&(h71y$$;}U*ZRhG3Ou|$r3Sc5VXtHXVkzT|FYoM_4-7&o8sv|#w-BW|DFSeWc?>*$}u)}n#a`o|FY3ECRzi!V96q~Gh`qzy9d9XwI5PGO9Wafrfg=cjw1gT8JH9%e@9RM)#B$xz5k*}@1OZcm;Fsh*ZgS`F9I}otGhfR1--x*Ic+m0Lq6y+2tcjwM1@B4;Kh*HmW|FHE2gbS$#A2o4E2yr6cgjvPgBV&#mW~%0+(?B45oSW$zlqha<Am+$r3~-p*tH_P-(j0E@O@!i*s1WaYm`YWj%M(tD>5E17zOMAJq@GAp2(W1>qDL%R|~B>A6`1n;A7Sr`6<@%24W|8vv^b5#j0-jj52-k^HEaO^KGl&NvK-{PoxgKqqd)<n{!r%@CL`0=gTH#(PxG3cE@NQ36|Z&>MbIANZt7z9qVcfmmw%*2Hs_4o(8d%u4Tg6cI2}MHVe^w3C(n5Du6HuawKmR02}j#j%w?RHm92eaW?Vj4$!+a^XS^E!_VTVE8ikAtfd<g)+)sFGkaXPegnQxwhAQ0H;+zBWMRi53fvdGgzghg8Eg3nwW|9P6}in?h4xq7Lm?t3fQ+b6+q=iOLy_uD8)m>sK9<?C`&zUs<x@fyxc+F>o)~b^iyMKZVumr3O%IXfF_7y*b*@CoQ(R3>t$i=&N=sRzbRtM93Q7>)lA``HpfK``~Ly=>kk^h#1h|#OjA!Cbo-OpvP-bIaPzw_ug!~SN{Mbw+vHi`eVfZ+?yMQC@3bhTvd}-u9SAJ{YZKOyj34Kul4w?+K*TV>!LkICdz?$g!KPpXkMS87pH?z12isZGXoDXFjlRt)PC<&G)S?IBpoOtR7Z$qQ=~+)}yCN~t2{Df1%TR(jGl{4A_8>42P$f7i_^IulUM5>mSx)eBFE1wixjSKiW3#cOxHXEa^(_a19eRYpZ0v;L8NxGpiSqmq(M`I38hYTmZcNg~@^T`?$$zI<fYpMO1cf6bV-|!Tv_lE`Lv5#-@zC~Z7-zQ<8UG_|qyy*?+yR@23Kmh{EW9F?y$H+6kEj6<HJ}7=y3uBiy>t%n{hNt4FTi*Ea-3_LeAoWK3jac*T9Lkx&rW$b(sbo#jK5Zqc|-!i<SZwY%oHlS7{k>SFR17IG@H?N)8re}AOe$w%dkdLU57n90IQ*3nH84(`bfMI5r+dYd_o<}s79$qCNL{nq#HpQJ~u~~0xkfrbC-83usEL9j+{GIiDI*Ug{D`Ev&4}B(~aUF0xRln%k&zf8&8tKP$Hmak`X%0H+w){Zqj`JW)U21Z9T?BQZD8opuEXHXFgk5an4PzNsq+OE>3-pG#6hqSl1MF5kNoDT5v4~H+0sOW&k0GOtD$7?-3R#9J$308GLH<0Jp%DcMfbgy99r6uS9#hRK2nKVi*Y}b9)QLg4S9nL=bi5!>%39@1S5M>ANd7-1?+`2OYuTd!p<#a3o19?2U^Z71cPZ&2!`ESe&j%!R!O`q;P@#?KS}X<AU$nv15a!u;`1QV4;0F=)xEPCe7;pT=HK!P=Fbl2Y0d*tz3VOH}?AUzd{83=>1vH70VaV14qRr1K^QFIRqmze5I9x?b@a$q`-R*k<=s|LJUWx1gL!^wV-?FCvg0S9cCy?ig_AzKb?*Go+z1#Igb4^r--rBU)DV7*^`tvH9iH*V(eBfGQveBHxq7$<`Lhyoc6&B&O<e?61I)tZl+Yv?O}qSnBWiw3bR{$890U%Fsc0Ud(p`#UQooOwI1V_Z)pn2QX`(W((vu?ofTX6y)Sh6<!-;Y_LgjfE#GD&zobnKbK5<SVsDY(M^jy7ARJpsF^F8k{hI6souS@`6}Qz2@!`B`!S2rCz#=Gnu_!u~3sd)t!jLC}Pt2R!g6cK<g;9b4Q~WuaLj0?Lh@EW}wL2l1x$u`YFIwSOv9X7}+FbWxiCS5pU%jb@^Ph2^>0W!-ht9O$;{I7!f3OlRnv4^u2Q!htG|S!L+F_jv6asr>%HY)w68+Mk<Q#@IK<VXr1<k@<gKlJ)l*$Py^7<^imWrDyAxi&z&0Emu0#tT}UKH6k#07-(Tpi9p7M9f@-+)0hzLFJcn9X;pC1<vKu~SK(W{&x!u$S{Ujb8_NDAz=BEiD`t_k#TJB>tXmkJYya?`gB5mFxhz!j%;Bn96z-ODS?P5Cir88Bmn&B+Rc_+@(h9n$otRdm(UbURIP~yd&`n(6~n#P1xl!lxNZq+YndvAg#>~c}fJK7@mogg9rH-n4BWj*8q81q~0rRGBG(JLIJbRha~50oh-$8si{p2f)1y&G9Ov7n!O7}-C%l5TwR{<CP}79^tSUpevMDkOGK7dj&n5PL4|4G!M9+l7_#d&ypA!)xpPtf+@`Yk7#Q`-gi#3s5`~X38f<^{Abme+DN7CMykuOUZ1EG#62kNhnco8KSB6j8go&D|wef6Ufnhd-{&SEPao|l#aOpt}FArt5Z1&*I@)aOuPbz6o`C*F=0A(mfh1j~zVuX5vsxDz+l|8kGclI0z9Rgc~gxjoFB?pq;aJ;-DF1QhJ^(>vm1tGUNYXR;ew9uc-SM^;^pxi1_oFNLlE>V;oXobSbgiK_MBq;!!+kXbm#0P-mq_-qi#<Xs-J26HT11H<G%dBF*WMvaS5yzo?b?}XpUzWU0Sozx&Z=4+>Awv6mWCu)aHFd8(Wt%@DAwYUB3tQqB%JS0IV%~5}jvHixE@*&^2`R*K8&i~k=|H7UfN3H*^H{(`)L!!7W~PUUZNLBqP6}T;7RD#oZ2I|gcM+r6wh12$Z{@Zduw}w(ra@LBw~M_JU8Fw<nr{KnQ`aO&Y2-@HUvC}dNq`&7A@&v7yYD6vE)_|LSa!|KsaNRzYbI^{XJx?=>lD`!t4JW$_p2u-g-i>>q>%|Fs~xrmlMV!<XgJMbm^qfB&VwrBsfa$njwo@>0(m7xmN|n%mor{2XKI1MtgvAg!X2YGy+&r}X<Ja6-^b90tcTz;iWy39_H8c$YH;Tyi6Jv;yfpTfU{$n&Ug#G%Z!kt1x-9+tmu-8z3rPeH!fPQy1P$z=N0p|4j?@{9@V>>e=BFP{2cBavk-{@1j-2-h^AFlSF<e;4a>=_0==M?8-&KUKaPVDcVQDP3j@VBS_ym+9-{=PaISU8hGuz6+$bU`4PU}lYralAi(YhbIyfL$B5XcI*&PTNOm<ll`I2P8Q&sS0;_`_h-ERw4_9kTdI3gM!6nrkZh=V<)rzHuac?Fb$ktXJ9CnsB0FwZ|d~Iw36R0h&rZz0FE9ac~KbzIik0!O%QU1H-6L|NqVNKVE*B0??vdy!Y*^y$j@ZYO3`}!kS`b`=G4&9_!WDZu8Nj6E|t<1fUUV$cRhavrE4&O+aj?ahH>Y)L4g{c9afD8unPAQb<+AlRJ}x`I~iTyNMjZ{6!W6iUn2Cs4j4nC?}!n(bbvkiqx!|oMUFObcdm9a~5S6g^+acU^pP|M>!1PT&Nk}1f+}3sd-t2a!uytQ+M9P!r68tAqh69hD-ze-^s_4MFuLp9Kqqp`hcZy9{2AV(Vs%P`Ub{p;>@pNps;gG2|LH_<^g1g*JoI_9{f2mept4h+ZP#x7xs~nH;Yrl`$h267$PA1_iA)Hbru^(XLPq$u$u(0|3eAPOwBOx;YrYuZGz|55fBPY!{Pbz{i2jTC&Gx1M+M|ooK&HOL3@4vW@Ru$($M#LlUdz{F;lt0z{-V*sJ2j`B*}m$w~tpYFN`y8eoO=;-uVUt%`qSqp^_pjkTcDN=#qw!I<T6@0oTcH?YOI}GNiwagv2P3-6(`B`tcd<n-HqX#6aM&axR~#mfk`-)g0Jo&_Y^o0iJb*T*U{Us+uc`zs{-(rvOI3?}u9;(+37oRh0+bnwUgIO9x(%rr$*c60!V;ba3!l`XUEl8YfjQ_7$0dv#uiW&X&6^yu-vzT6zd!Tn=0fE6Pmi_6iAD%ye6|<-6Q~kt!}rsZI-zH<D;2JgtJjh2zZnxLBS=jMxTBEbYe0z-};L#M)u+tYLk4B@m$Pv}3XO^lm->IZdzNC5bQ;jBpRl^WCdW(m{OX_=}d6HbHP{B1XIFFnOEg1OCXGc^c&Jb6Gwt3&se(i5?!!QI-PF3;M}fIzp%QMPz|814%5x?@(l*Sdm3Hi**}(w^NRNmOOm?m;N39Ib*P6SK73lYXXVvP#tKk4w9FcI{0NOey5z*#nA|3Lty9TxYsQcfE`{cQKz~9!%7f-k{ymivUr~!DN~_2S|Rv%HhfrqUd}8U7MT~#wh2*>agQvd3J)-iLG2Orx2^|(Ct|>mp%>a4SW4S2cMWmh(;UEYpeZGx5%eLrvDkd)98fJ7(j%0?&e|fW?bOml|C15RnxO8O{w6(}(vQfyW*&{uHfA*<B7L~-h$h9*NXG2%m8N9D!&hz$Km;Ok%->s-%>P(Un9=#wvV<k%Nii9rIwcTUPQ2S__?!BY|E)__b^ig$<u8(9p*?!1F+Xdt2O!2QU$Wa%5*VLnX_2omnPe$i&pjdJ_WlnKZNRGqLzO3&?T!3sYMC#R2LS_8=35r<JvLJ>GM-9Ye606uK|}E-K<C5qk@i$h=QW<iE@W4S^mkw56Zlo{aP1*Wn-)3|ofO$O@JaBW4s1kxaX<D$6x6w&I!bjv($D+R^UlW~8K2w0M?~u<<-V|fFw(HC$r@@pqg4n+q>-X+;o^-c0x(|i=qza_RVeU8>#~CzMLeev3jlb*_AIWE6D45oX;pS}0H&>O;uI*`R>4@x&4+2x_m)$bxJs>X2HHQK@!<L50uA>FHPOG0ph{So)y6%$6_JyMKVW!)!tnO&7^v@v3~;WMYhonKwOI%9A}9qRgu|^&0#zO@*KNZXT#wm-)g;vKWq0JL7<zw)O!UFK3RGmle^WEBj>&s4H2^E`(x5QOnR^vqW0C}Du%X#S!q>_k;F{bSN1l#umliAtZQx&|oL7WHBB4^UKyoXdndlv;M>>j33gVx5dcD=X*c7u)OS?eSS|GIn!O5m)xb5Zy6N(lxQ{(6Ueow^ruEwfX1%eTEtJI|c;z#L;qs?u*Xg^7H!TXbzx`tQZEZSR?)<Xy@LtgV3Ia}1_Y%a>wOw7BC`oj$D3ih1p=6SWF((-R>4+DlzThk;?c#vefy2e-2qi=BlHT0!W8jt>lRN`pMbkt9~^=LEIuEB4LKrb_wTCp46%!Do!amr*H)B-|yy3kdDnufFgM7&e0g+d2Ps5*_xWuoe<?WH~}Ow5x8jH)2Q@Ym{GG)-S;$9T7k8nTVlES8lXy}W{+=MZG+=;k)`vWJ4Evo{h%L6I${6hVd$joIJHN)Ksd_9R$V&Ur$b$luZId>TzB6XAL2w32FMwRc;13EY<S42njDi&ONeD8WX4^s}HmC*6g&vNbpdDkJ)v!4?~OqJ}dS(GjRZ(`<TK-ruKqB$<!6ndLQ(k5*ZmCWK=*w^hi5(o6fMz4R%z7o9>>^<u)5@~2-CpCHOcSVH2d6u6=QfBXH<wcW=w6)&DoXQLR#+06bO0W3c^^-%XtX1U69WCnnoQVDPPkuzH44M?@Y+`8&$WK3)uTq_m`eD$G%vOckPI?Ojb0m02G2=gzl0A@4RHJ78x5m36W7lS~({bzm%!B~1<5>^nlNeG=X;>WN)%PmoX#bA2uYzRt`nW2rdz@O{R?Xc9u*So#w?6SEIxZsx`Jg>#B5JBNN(|i!AcI?K8Yc4Fvf31QIs#iR-Du$Wo?Bf3PBt!`>bhJNA9%~_;?19BX`C9WZhHn)@k;vXv?yeot`LEQm^Aj;Edh9Wru$7b+@hc*hj@Wt%7dIZcAHzCLH|i~ypSA0)I0c-fDbOxD8H=z*&;AF=q%x_+_8jnsaOcTM5jjts!j(8_W^memPLme&h(Fi^u3!ewbHT<wi@@iAgzY-<<ui(0G~hyI->Ahb)>&EKrrESJqB`y<Y+e5ex#+FV+U{^0bJV|Jdx6Mx*(vJidb69xQW^lQFG4O@Mn>xKuVS_LxKe238!0q5l}Z^GQ9K|LlEDpM>4T=k1?Ka#*r|DmGhX&DN1V;9?6yBsoq=;IH*g`XF_hg{qzJ_|BWc%2`VUNjoI?3LW%5|wdhCx>xV6N&_f*{eZ}e&L7J|%oWk=~7rc&rH9qelxdbp9PEgXu78E7EB@pQ0&?avXLt5XY;P-}<H<SoyjS`KgA#oJ4wi(j=+VP9C%RPHURmW8aXSz|R=Lxir-;^CiW(8>*R;gy%Dg#o<s-v(t=m{90cWY?Lba}1m3@Oj%F!<qjZTuSp=hGUVh05b#wxK`Ds&R{Z^G5<|>;Lrg#gPOCXvISfASZQNr2dWe-7&ruVL61Wn1WV7jEdd7-ULxs9c+jkazXbCDwr=%Z;!8J+g-qEcTS@eZ6Du|OpoGAYk;n0Iio8H<aO{L;+;$Z5F}Aigc#r(Rqw3-EGXDQpopt}v!NBvEQIN$$>vYzEnPId3XRElmdWgsrTT+EA@W`YmB~K2Gw}1o$<WR}+uCnxAHhX{co^!CdJq%^76Yzq=L55vyG_*-Uv)5D_24_MQ(II`rq;OuV@Rf5${HD{Sw^H8N?j=+A7RcRqu=d2ulVw-+9iP91jW&3u)FOC=^q+7+&MAb!uWWo53U)*t0pX`{3eTx?+3q}UO6gwQ)Q#vb*mEM_GdSu|vm?}apLl4h2TcZLh`D*YFh(b4nnV^l_P*5*TLx2bas&k$(0mlt6rWar-y7!KQSFY5_*klv%c+a13+`cI_IuV08KDD@)y9*M=97SfQzQ7l<*yFH9Hut_$~CfrElFBjCy3)}8AbDgp<=`M4gw5%8T9R<?rqKd1^ajFcTXG5ticxG{^Q00_I1WGJ^&<t-|}8(Znn!lV&UC&D@=+5{3cOHpv7Nv42u%drKDYzSFtk%PiP<p2M_B>KR?XfA*43-iGnz}5EDe){5>&H+-HmB#kSCU{MPEI>&0K@Uff5^?gz+T8_A?P_f8vJcr}<ntgrfm&8Pyu>#aj-E}X)b_CUyo;E>vezEN>!t_;M_6%kDJ^A$l$`5T$#Z-%2+W-PLJ>vvnh^h@7-jA1Z2>Uj6gihc%j;aIhdL9dU_v5WG>mx0+ZJ#`0+0Gh8lWY7Zu@fJXYuW~iyP&&@H?kB2&DZkLy1NbV~Ab(P7#jl9qw(^2|5z>4E(Yvh#og^P2jPZsLu@+opp`;rv^VFtu1-a=u0t71h$>Viu!Tx$Cu;JV45nk61?$vlAHPOT(=*ThTy>=M3o^v$9v|$EGQF8-M&+#mbSz^%(&q>Y;Gqxi{a@bJuo_KAhCT$68lL{kFw;m3GwT^0d{pL2|27t{|V`Lm!I>iuU4K|KWT)rD!?na|Wzp>znF&Yj&<|f13!6x^op5q@lC57c7o0nS|zD|#cMfER&UL4dtTG#;YF{b-ngJ)hDa?rGUD06qE9*kdS*e_^j37-cC`Nux20(~1|1+g|(Vm6<mP|b5Z!aNQs*vd?S+BxS=I6a0Rm`gy*T)}J#|B$N!afxT^gi=av?DN5q|H+)V|AsVdHBI6!WX);^?}C*<RNGf?9`a4|aH>z5w;ROgBb?p^wuFSNe|0X+cl*5bG7Ge(4KHe3!#n6s9Vmm;x)=AdSa^dccC$D>W~V$piLee$1WovR`zkHxl?jh=|A<yh_5B@^tRHz>!4}VGp9I1GEgJHhlIM1)3>6g{S}ZdAyqpGiH9Vv}t+?O?yvp(e(^buzTDo=A7$x3uq9sF(C+&*4u1Hr*9_9LulYk=_@ldX;$1c%scH1g7y2dLzA^+ZI?d91UZ6{~C=LDENvFGL_=g80Rpb$EY*~U#*@tt?0B*frQf6RA$43DKttL|LMNa_D2^1WI!Ifxtz<%^;!P+UKKzl64jc6;?u^2$iMKY%0qpXBbj%fOrX>_y{4*=Txe)l2`~oAz|swCM`OaMr86q&7(+Ovcoc>#*}+CTj*nlS;h=iP|-DdtY}_NDCu(T!BrnRtKaYhps*g)Ut3-^DLs71J!V{;HH76^<+l^&LWh9rrOYcQEYZ~Qv~d4^x-vpc5U686SlYdS)$bcb}TR{P6NU04PC@>>Ak`#(`F#HYZ;PbPE>*0q{ncHC5$11u<w=4O2O0kjKXg>x2@q!m?FZ8o^tRD$Y&F>qiYbwbRCXo_NC(CK85QeN!`dXD4r6YD~IuB=f$~Z4)EO5kw{LsR`ATusPe%E1A@FrcSYoF@Pr3invuE#L2@TEy?iEeFdN>d?g?t3{JJogX;5m3uoI=q0kwe)m9BwruDJ0+XX2ZG4#U@2g;-VB6p(iZ;oK=F>SZVD%QC1WXB8R_(zl{`i$iIi0lDLB*NC4@CGY}$dHYX1X$1SRMz4b(+)mfsr1Hf|#Y@_~L%aJ97oJqCLPW}fw3rbxP6l8&t2*jnEPNJx*hrnG!=i_hHEiQ=W|ikURdgrcgRLgwr}~Dr#Jx#yu!5ZqsVNQ~sPhc-!Z5*>!Sbs^%~81-CKo%M51txOrg^qznRMT~n_6EVUHrSw@>jwPhB(v{hl%i&^>!E{=#cNP#7SQp#*)0h%)F#LMM>h=*@nvJ7uF}ae{SkglCL0VSR$SLLam@ZcR+itK(trVjYnJ{=Krh-ZSNBW`RsHPd$b#{!cDpLaawI~TAPUwIA$y!3HiH}2_=z<?gxov_4T36oMb5=Ik~$FH^fQzUGk1ocwI}jkW5WP!XuRpwV#K_a~Kh@Av}Z@L5b1cBJFiC@6s~%#_7k%)E}bFQwvL;vbH9n9L8bhk-q4gCv`h>%8o=fkM+k%dx-H&CNU4nfj$&&3TPID_KjCTda<7h2Q&jKP812LcmM@DsQ&gUr@ms%At2-#-C1)hkB~5t{lyXaM7P5YQ(ULXn<3c4cUrWddGI7%=HHFKpC#<}v%Dh<fn{49G2h%243@mQbH|7`&Xnf1!WN=A7ch7Id1n#8EUVOeJ%p0@;t?$n6y8sF@?{bo&SeQd271v%{$Moqw@}2OuLcBbFXbpWrQZm#=e3;WimhuGbZaDt*K|$$@p@sX*0CS$c$j%~GQdd;h=YdJ9G|{tLd{V>&6OQ<*W7}zjx#hGR*(92^b59w^q{x@)TT|C_1+c4S0FO47lg{p^8cxqT=u`w%msAvPh9ggmHU~vt^#74@9!zKq7MZMh0E!uZo0e$q7^%z;>qO?B4bG|f?mtlY{NAo<!+b0v#P(^f{7!;=S<=XMH5P#70#}<qJpHSUm(Codf-51Mgie$uS^=4Zia{yci++kR^*6R7|P&r$G;YH`Cfr!Dx|v){-4wTC(YKwjq#G!R9P2v@jmf96Z}iB8?`eLkoWyFj1H1G*?DkodtTgHDAEghww}9n*f~tStUZSmI73;<pE`nyIi1bSn&(jF=p1^)W;8ccWSIUQ*EGiUVQ2%bFPvQfC83?CxUii|EIB=Xo_=I_v9BYeJ7XkcP4rA24J;getURd%FiX$(F}xyf4>Ib?5Xn!sc|2{(kh%?j9%kFrHNJ*&-v}2vG0E=~gO^f2F{uE4@C_*cVmpo_;9uPHt$(NR`xm#lS+WRy01bcPU>_yO_DyDAULcZ53RSXL-Z0W{{RaWm6#-gG%ndIvb92Cxf)QO97~$XdvEFWdRoC8oQ`05?nyK+TMUaRHNs>}FDN~YsqtH-+;1bdR&j8W@CZA8@&*$@@Go!`;g-*w$J?DXZ8@#ad?6yjZN+@$NL!n6|lrnASnK(3-^7eYqB_8J^qRU#bNp&oYGA>5xgSxG9@2q<6sn(-P!Z>;Mx$XGZJwmQT;~jU?=jr;i>ipObUQbnJOd#lE=uy`6=@pwOkJ2&H3vc5co4tMBPoAV=)oglOELF_wJ^K?F8n!WxKc#~Ln#rTg-mLM(wH+Q*C`LaT@ly*yT|fY3=#Tw!Ys9E{^>h2%9h62$UZJ8hAn~*gb_C1W1T;TQkZ|tVHd3l_qPeh_CN~|i%4?QYu6eY&c4t04Rc4rVZGWiyM<I*Ws$z>;)U}#jSoN-|H}&e(zX<+FM78csbYb0%Rh5->3U}oH$50^oamWb5h(r)t-K;OnZ{KxM)`WDcV;ZyGvid;OxNrKHZJ+$&)?SPHB&}44Ioz@7mrst`)+XiQR&SIgo8o$X6=o%^m{tQ@DNpo}c<k4NRP4zb@X!E_Xz;E7t7Zcq3spvQ`ba=DJd-tjdPHR80dvgd$;gCO8%(~ZPm*Yp4)8SzB&%3+t{?^!;~Icf*lnmp6tuX!u&@gQOe>lucY-0iD`SicD|=g*=X8I7;LaI9Brr?Y=Kd3mofTy!<*aU2$%Ils-NC=aIe7k*$9T9-kXi`>(U15MgvP66iw%lKN1_faEptxz^L77mKL4K>5`{L~nD}t`({V=<(ELa99`;ND&F^}I@PhO`7sdmte`hgEt8doiK(Ojdf@C%w1WCTu*>PKomm#=$o>#qk<j51>_-F3z?X~trtNPWP--+BIQyV|v!4(&7)jJg;mqEe-?fCF2xE)>aeKQ$dZ6S=lwX<uHnGPpwW}8)Jty&AKcu6jOE(0qv+LDBJf8^j+tE_cuvID(RpXB{~8`H6_x#3@i6~ER12BT$lZyJTYZT!^cw<YxWN0c*Q>QTyI_BY~xd`<rvGNl~GLXKxfN|V==KM)8%PtWaUGE!nzLdNian>^tjHZ~v)a|AS&*UGxENo~_HNR~~ii)x9_swvx}ykaYbdUwnB{&-EyibT?yR8!_K;{bgz+h~5^<2M0W&y0<%#5k%s0swO`02m@95{d)@aYUR(QJnmL?o#mzL$ZSiQy8NLm~by(KIrC9_Z>bu?3buU<Ig}(H3mE(Z_p`HoL&b;@^$S8yZWXpaIW)AxXt(oGj8(Waoe4oooifMT#c`{L+;qJ<fq6~&}X-+uL$#>>{H!eg%s0Mt1z;H0YrXf1dD`lkxnU30G2Pgp3E$OasZh8j6$Ilt))<|c^HL9g2PzQ=C#uMHa&+;fKWS4u>5i;cF!{7yTiE=J{ZOQ{+J=WJ<fn>qPkG41?fthVc_7TV%u>rQRboF*F&jN!Qk(>ZE(oIuR}e7_|C9{BI*xk0vytOio|#=Y-K`jBwHJMDr+hzQX4^UdgZx^vX$#aSFbs&e_lZ-G)GG6AkLm%?wM;Nh1rA<meSk2grs+d<`!}-CBvttl_+7s@JAnbc7x@)O7CG2(_)*2+_#&EVim+lvPw0+lZ3$fdp$jAL(nMoOZ#~+5J0b<s`S3g^Ur6+N(77-lkCJrmvJtM0Snh1+RT4^3Ke2DlyO$hnW-2R3N<QR({`RZmfw4*xUzf8On7BB*}e#Tp;TbhZt-L@iAWDz;T20@|0nlp`sDWJ(rfd`Seb}APtp|>cHZha$1cOX4><cwp4puKOm4va_2brxF667cbyVcj++V@Z<<d>a9e+f9Km$ygM%$5SB54HrscWSNL&bE6(Y!a62+I|F?o}FnQSH(swZFcnY4Nv#wbTxA%g*odKFl=G2U+5zZlkG&i|RSqz_+Nz%+5_UOY!A+NNR{{9-CyL`^!k&E)SJ1Km3w?NL?MOmF8Q^G~P0cfcx)F+-^_t?7s*~r6Pw38AybtPf~|EI4)AS;Hh}`gCU`QJ;SQud~Exz78?)c$1y|lSI>82)=+?~eM*24Jx<6QMEJ7!Qw%98a}R<9`<Gk>Db6LJx(FgY^a;<}lh|Sm@mQ&eqw_SYIt9BA0XHoRI7$qKrB&<#wXN5aqi|1%O)n39#yo{B8EF<$Bp$#eC=cVR@|nP{3M`X2dXzOGtW#n-foVcfb(9R=-_X~m0|n4Re9GcmZv(9!z-sRjtCGq;)XKmAV$Kq!w4ys1{319d3aa(Bm{OqYbAhTLO83;k0C=#Av~QLqpH4TIG-eImcr=F&*m(f8H<dz=<X3%Ic0DQqdM+Q_71b}J-nT5bZ9#R7u%?)ujjGp}xFPG0&{2zARfWx)Q|G);b)shvoz|{@YB0{3`vf0;vZWKa)vzAajQA#_h0VvmJpolY9-<Z@$AZ2PcyI##A_PoamD21?3rQ?S-=Z*dAaE*A>Fp^AE$=xogk$DgctGQ33A<2<G~yDl15oxt2}F$sTOO6H7$*LMjt4A-b2}WRZ*eqPM%*p-HJwR``G1rQ4byr@;=&7tmGC5w3}~{#3WQvyL;`E~jt%B)oT~o$nAb7RwU3irD(Z@;vlfX<<sG(w!QA+Ab5u)^XyYN_<D`q980ilZ^nvsVH>HgT9fYU)L0C+pGE#pB4k36yzJ_)Xgkvd&;nVYcWRNhjNO6UnwDUlt@IY<-_DQCkEGiUyNI1deTyZQ~jU=^xFUl(&1V<X9o8aBP!0Z{|fN|Xf#(`)JFW<HR&}9vRF@G-U>tp+jvAU^`colS<pA;ngZjbApJA-=0+qED~(V+bNB;GQY;aopy{h|(DCLDt|N=KlXjL(W3x<_(vnBg~|p}yZywUR{(^(3;X!?nRX(qQ$i1+(4lG6^EM@B5mjF3gK1RvzRawwxLvS<aFj9HgxkVmX^}B~j2wQu$+-Jbk1-I`Ak%%!wFOn<X4iDL^tzbMS7PIYlKVMvrF+tgHe)cOj0{c*gG^E$kfdbC|4y^M87al$fOZ2*IKkqY>5ZF5zy+ToNGNU&n|;&~5b-gCp4Wd9eza6HG!J-s=V#ojAxpt8UaNoDw9-0liMu26G7R(2?6f&)Y3_yWfM|k#R!6b|%%G0Y&2I^qJU(TkqnPE49J}>!-feCitdu+3k?dTjBVAc(!#P(_O!Ux@#(IErn8-{x$ucj#{}R%~g{Z!0>^iLoOCDoQj<w-IflGa$x~X*03}Onoxp6;k1*~L!*0w-7GRtwNbm7zXR*$+ZzQUyk;J`G2Z-6>yWXWo#o@9zNb7I<=UsAS94EH2pK=y=}&6pS&37BjuO5m<YAP3At^7|>3VFn#qk5wgsKn>$jxuHojDQ-cw${Nc1!?DFx)`T7}K;6(~dk1Ptx2Dgz8cPn3@i<e{2=!W<wXz9q7Ie0nNU)#;HPyr<R|QHjnP)d#6dARXF{+e!qBJ#95XF!z;(GnTTISO|b7<^}NkY&XX&}?5Wl=<>Cx|_`!bR6$V*Lu1}o8^@V|2$uK4q(QX-8PVuY?kmzzy|Gs2!EtfJQE&{$oK;ChijJr)kd@#m0JVd_8j;qO2EP&LvVtZp)BB&~s4)URJG)llKAKt_x{z&W}wVmU-Dw7*_(t?EYg6sf681ve+It31>8KiA;V;9HCC{JM{8NDjw;H&Qp%?9e6gbx_8O7w_8GI+E|FQ~GxLr`Dd<a7seKp$l9mab_;=+f-Tqq6Pu90*P1&Gy@Of5FQRtf_u)LJiO2phuWvpbSrpqa7d@ljCCM3KP24GybmazG~#XbHa0M!>C^jeZ!xi)BTe*vD~tjv9r68wM`O~grt27v5T(%)90lNYIR;g)r#TPgRymmTH#`Do%#?(mUH@PXfk~MgJLl9hOKFW=xTNY#$PlrhudO)$5Ai-3>^L7wXT_ZwO>uO69cZX4Q;b+nQxKEgv!n(H|GH2eIZRtAh?LKVlER(#Vot=dU9}06>;j=T0x)~JF9%<&D_H$I|TIehl^$Q$?3&>z2;8b1I+{4%bF4xc3BLS2A79o!oABC%GsiXkXz(Auu|YmxP&$O-XM1fER<hVK~Jus5*pm1P82jMhH6!{i9rP+sZVsNPTBkJa?Td91=U}swS;qVfq$k^seDz=&5WK6Cjc2K^9CCT@i!2766R6iKLsBPW?$i1)^}!k+C%CPb_#Edi!}BahW{(`|IkjrMclCV65T9axnC}B!|zwbm_MXOeJ?>Sk0t)Uiq-ojI$_R~Sfk*Xi-3d#PD8xQ8G~CXUS`L}1d~IWdzOo;cZx09wvq+bU7d>q`@1p|XOH<wjG==g<G^s!?T(^ka$t~^8k|O?i+97xE-~uF3=hsxm>Cg*GtPFiRS}NCl9=@y)x?w(TC$?Yhzn?>9~zFH<83H~GzX^}!)c`KwEV^sJ<b#9RHV{a<`vQR;h<A3*m8vEMEQoz{PIT6-7t^Q2J>}U0<9e1$o#!!cIa83+kyO2g(o^Vkhy@3I|c#8^Y9)Nekt3(vS(ZbX2`pMA>#<&`0figFzdkHl3fevA-8J;xUvd(cc?T;Z^SN?`m7hRQ3bdomn<iY2A3I*J>^Q?FqP{17KT9$?DFe$F}cI?wQ~9sZx1lJ@~LK|um$8G!{xUUS9XZ`etS~CFq2_GpM&D)LyA8P(%?2TJA`9$%gFZ>wz{QqL8Euto|xw7(bJ~{=MPn9?nn=<v(2QBzPU=&VJ}dIvrfop{v}(+Cp{i$3ltM{sWv+iV9r1w$EPbSmuT?LlmuoZZ3j(kzAK5?5l%|?_uz2Aj;cPB->PgAat9w2zBY^B=;aCpAZI%;4Kw~+{qf$g|J2%@2Niq))PIoiWKe_Ii0`l^KKE+fSSv7$$vZ){mmY8cb|1#ec`)!ihU-CvTrPC5T!bx};<Qt7P}_~N7!Rd!h8~IRmoDMkL^N8qh|OAw;Pb^_kHfQu=VbF|*L(gHQNo&+vTjcV-Ered;dpF5-c4nWkqdqf^E@kO*6lF=RH%P;91lt`Pg|vPIU`E`Xn&CqROV43Lw%!?tL6|TU8;2gE#(u<RRU;@B$Bw|!-ccgc3Y~xMvC=^7E6EhLn`j<_g4>us$C)O`3|>-3QhGL42h$O#cgJ-azx)@3nkeP3C%pq8jfw89^7&-0M|)ME!J!a%x5>O9x(#mI@6wO-w9F0=zX)aR1DX<Eh`20`=+!nqzlSf1d~7<gO?P3C8hv*#BZtY0}9E9Q|exDv%%T0JkS`${ckl{1>4=QtoGysdxWgyk~FPt8><Cd#%#(7H^My903_gJZmO6@PK=AkcDaZdL^OaBv=R{|zD+-*q+<q+ReDGW@V#n=_nmM6o|r{YDxBeMm3sI$2QyV$4HBiEPNVsIUQ7q~;XJ<Y|IVc6mE=On&r^2Me8`$Uw+k*G4?)x|p?ud%XnyrK!*8E2QGW%!XG8>Y9?XdS@$R5PO?-000GL=eR~TM18@9a|jQ8~I>3+-I4+&E0>Jq(J&#Ju+z)hHHPml4JGO43eq)?>}`V48vW(Emtf8;~cWAza4)NKgg%E=;rG9(?Z5Mm7yki}A1YWvuS3ho0qpYm#Q!e;3JluojVZs-)AxQ*mKwAVE_h<>38=_|A#?S#_1I1@jXo^J2LRh@c2rrO93J6`!G=ma=}Q@G>t>QKdjsI8S)?&|XC+8wKU{R|*O63Mru#|tK*a@;lBb`$OO0Fw2>%YrX&ABTAQB;^RQCkWxC=dZk*?(YyfxtgNY(7>T8!J|Lu5nNW|AAI!m9f$H8R?CnPGhUT@Y4U2CCEnU|Gi`_^x&nt+MfbFukk*&T5Lp9z{L02OFO4f@Qt+w7Fm{5gJIHsC(3~c&QT*;SGYnIQs?o_D^$Y+_f1#?Q5mCbjrM(rF=9Q4+MG9MS80^qm>JfsqHyM5-+P_`wZ6CG;ZA3){wMCG|DNqWq1W}p1JkoO%8Vq=m=)_adzc%M8L(<dD0V3g8HzI8?54=sp0;>k6zhK0JDko!`#voY-Bkjgav9v4UE*@VTf*b*ab5sZQ79%E-$k=cxJbZqoEvdH7zp7P{Ub{sV@G3Y?A~_SiCK;EP6C%Bvm8wujbdK*ItTU!T0Ql5FGZk?wh{5zhKXFrukw!Oyb8c-6J$A<<hG<DZ0d*Ld3Slt-@`O!xrD#Ckt&nRixTVwv05-PVJd&0E*@ot3Yty;R8_qW`AMewt(3HhA9;S|Kq+A3)h8EYs!QLqi=0@2BaUWn?1A)J0Lj`_S_fe9A$~c=*v5opz4}27P@<w+<hB%E^!+|k6J{Ap!7Wr-T{}Udjo)zOgh_xUjrX=2ihh>-<UYpELyj7lDK&LgCnrUZ{OyLayuCeW7#gX`OKTK>{-?76O1|EK@)df2|QMZgJ-D~9xtE(^%^#RLxy8jdC;X`BDFpF;jZuPZI5W_E*1(sPfL~`a5wE%|sCk9lC6D2_Ml+b7Uqn%HdQG?0DsRA6#fHBW$wZ&K|XVFB<*bYUBa=9sFt(WqrVE4>)W5ae>yw)bZjM2(IHGITaRi<?(tg(&9`xqqjZ(&oX`Cf95BSo<5aG}A!VH4W>LzosC=Z3Hpd-;+QmP-kh6>#`%H-_;JD||LR=YY1uSv7!V)?P5qs5V@VI+VR-XcYPd&uW~HYm2~!_|hHRtldOq+?T}{u;9)@!j)6iOFIsUkqqzY>uenNVvaWOF~Ys1l=)w#KiUhmJO}@OsCWplax2e8H83Sq>M-neJ=$y-7ckLVs$<<=Sl9zyM-U9C`GZ_iUo+%AGoW<s^5P#z6P*hv*zFFJsUppK-0>`GutBm_q**+HY#gfe4+F|{vwH`uPldiLJDAi{2ek<WxSFTH0XV+#13hb0DAsuFYgGUmx71z~Il*Sodl_9qOiLWffdzgu|1zOQ0^;ylP-^w_tZ9*=r<HOetOGP#*whQ=hS`V$KB9F$B@74`2@`c|$ptV^7MqS&l69tdRAnfUsGdlGUlp-e#S_W+0eg)M^w?$?LT(eXjJn5&qk&BW;bgy%P1~x5-ynRU)#8C3u{(#OM}c16Ds0Kk)}5r8Dhb7VVMM5Sga9PRrcDK1ZJjYUjSRiS>2HAo$_^Hq{Qi*UbGa(SnbGOY{Jl%T4$_HieM?xHk`Of1H6TCRz7NBy=L7m`o$CIi?2tfYmQk=)oa+QmyS6&0XKW&kjcYJc#>%6P;dLT_KkEnSQ3+v4fd-e5c)&?nsnAH<a7VIc3Lw$K__#5L^Zqi@5c{dLe7WQj`xD)9dYmQU@M{!8_GWy4s9$YBj}Um?rCC6y-8JGwS^p_Dn3VzXcFspcKBg5g3*x`}7@XqyAU!g;xneJVmGv<c(;kY_!(c|Xv^tk>LL{>=pv+QLZneG^34VS=rVlC(TL`^GD>n&dDQjtd6&(Z+!)qD9OmP}gpvgvH)|GL9K@Ori-UxzXy>KYk{y~&-ZwF9u3m>{s7q)TQm}Z1cRE4<w8bJu@)2YWb?FnjP;r&#O%g-t@O|*dM^sdKmd<?Tw!vFUuqB<!^K`2UN2AY0*cRQ83a_l$+%R@xR6MTqW<mC=|pEuLHRdZw-{VkXOPej^?kJbU<K?ooHXE~w1G&Q7d1*71QmMD3XQIzeZvX?8Ev{8lvidIR$_-&^J6Jmjafc$d&Sp^-@Y9`2oQ%OLBf~57kJnhR6(HDRQlI(b3qHqx(=Z$9&^Ht=zML|YlLwN}sOs^#8B-GQaDK9eubv44C@kj8mPV^8DN(wl$y8j2_(P38IR=lY}R8_a+HVA!$?(&$j7Vg&rz%%ZfhiEh3kqcgPqarw=SPbPrE}c4r<AEiyx$o#6rvubNavybGOo{PBO$%4%f{&$3tjgYZ4<aC}?Td-<>jwY9+@N61L7Tk4?gveXr#odxt9#>lo>O3F0C#8xI+H%Ar^euto_nLT^C>}$%BIi)#>k`mPtq-Cp!<%8)hx4ukpY+=fi6x_1H7d@6C|cwEm6d?LB@m`E}Ltm(ojeUZsWX^c?Glz?gAeZbnpatREu!I#cmCdt5kBZZX=70xWDiF=)v))y`A>L?3mrM8Ai>m2fjjg(+u1T-xal$8HI%LJ&xg_);{AN;RoP&FIdv5khr3td!$;x_F1W+Txd*GBcAb^n+>Q}5$~xK|9U8rec51r4|WX0ZQ3SUUs>&*>`}{h6ESCaT5l+MW#Yh41k{~pJ9@I7Hr(MO4H}*BFnP8a^TQ&u^mzwsZ)8Z<b3||o@odeI=jNkd1yhS81eSJh1t!GF7l7qs--bhpBm69-bD0(|0#!(FU65W7^+TOOa05~bP{K0eVB%IQ%$$ClPJ`sS{M2AU62FUxx}j2epF=n%;1DyfTsGl5&_|ep!nBr#`Fq=5`;;$hd%Kmk*&64A-m>UBiH}f#OfuZn5~jKueTAA`Vr5vN7Vh0+I^1#63v^UVQ_CeAxSgQ)Ffe-$&VoN04Io^e^t1KXTtS@H!fQO%ngfCi2$FgXWKbw|KBqW82?M^<l+w16B6w}W(^-DLa52GI?2s!qJc&?809xJ%M8MLR%#(G3PhU$^G_$Me%)+%#$XjLL=n@dBGt<)GPsFD%Io%{aHjhIO24=Jj+^DTh#xsM)!0o+VsM*~oJ|<uI9`M+A6y|cH$L4+r_JJ}_5t7tqx%x%T5cE6Zi_)muQ|Bz*Ri_M?W*MVJ9oYbt&(6|5HU=?QpyFL@%T~y80IL*7^~+kP>;CZGHP{(ZEy0jBlU=fO@VC)Fu|!X`^X>ngT|5yz-MbqeriHl#esl?}p-8|ZR7gi@{hqZ>C5&A-c?dFt&gnmnh&6jx_a^q0g$H2+>}JVmMz9Ox9PpyU+7+&aPzPO8kB>;JoW?fCFhdwzZ*WtFap0Fa=LZB>f^U#<s=^J6yN@btC5E%9+uZ#S>Jlj(o;HC>x{8w=Vn#S)m&<}<64y=Tt&1TT$!ORK)&~kx1)1J-lP~!Gr5NOOJ~)GhWjq`~AMCCH!i7q2*k>G90qw%kyf9Vz#rw{WoSyVzUm~^&7AysTX_EH$5FY)Hb=c>LO`@>;?yp>xIRz_*eoHYUnVU-;$?eriZxo^z78~8-&}MI@yvr+I9ZaC@d#?vf1H$JiNkEkfEU(E-E77E-@F<h;btTj6XSc=8HV|@?8Q*1YEbdM?JN7<qDS7g=4(q^5%`IU4C1&e;wb!R$OGAAyQQE(jvm3#_%x8W*VDBY%=q2{-uDH_D=kH2}TURiT%8SO72PMW6|2gGM1Z_Rt4@_MUmdwwlj_1&?`$?cN$8W)}uq?eaQTqKmdzl|fYcTUhV;47-#wmn`VPaRsv}1LUGEm6juvY?syn4jTUznVTnfsQvOVWE$kQsI?Umd8VG4unymY!~2u{mjd(jEw_&wJ(a{}N6miBPAYkmhjD_9bXVd}YHj=>{E%ciBs}u&qXD+@3^1&9gNqI%hfP#t{u9jn+YPY(z^F<oeChNq*f0R;GiLXE)aio$;?hJNj)HF}QiiK|n^IvEtNZr6>ef?}ghHX`1%0U(B--#3erdlTAPYaCP?&AdLGk81WO4y)f0qXo>0M$s2r8zAmdOTD}QnWeflSs<R6=0sUOgj<_;`6=G6ox}$fyFO`k#15zQJFYm-fn!*DH1j!z_0|&`>*5QuS(!TV_f!~H4$@MH9n3;zUYT!0t!b1NWn;byynPdn`u{$?<no96!Bczkah5{)q6?!5L;t|)qGVS5C0V^PVr%cvY{d@6RH9*l;LveFtu6aU17n?~rK-)m&QY})c4+C~(90bLj1(?bH7Dc`H9y?2aC}ZQ^Xtk-;sFzdGt+RZ{N23$!c;%|TKtWP5*-NEQJaip59%d_aJAVuThoe{3gw4H^zzrNkSvK^Umd$t<!st>V7Fz6EBT0Itbj|;s?IUfH{VlWy02TtV+COHxWL0!wvQmk*j0ZS^hTVoLDnm4g6_yyLOyh+$+Qc^}eI?Ta*1#@<OP1+mFka+fsZ(w5Dm^rvTZPGLqF{MKpaa3cvmx$`iXsFQF!)*EnoPLXm)F99)?VZ6T=L)Vd4QtUO~pwy^f+W;HBfH{^Q8l|wHt=<4kP)>Ij~9f8H1_J_TL9at2PFQX;h}3z7Lw_%D|I4^$Dhs-{leWRwCVAh5UVp01HsB>=)o7;d0?8r8RLBhV0RzGufo%QT6|E0#RpxFzRMKpM(aCOmh%DSn6LU#zkW?RW=DafeD7pCw$TTBG3@=f3<#Xbk0Ruc-FQZI;gQFUZfa3-HuGV^C1~XSLCg*C&llVPdcXls!hcuX7g+pgf&Lk6=I6QC{A9lBsK$|Y*vovGa3r%5N0e4I$u?{I0uq?-+@%oDkJG-m~T9~6gn!_)}_InOV2bEv(%fooq-cmI-hgmC%m6)%<LFku25|J%q6I2cKRFV_93ykGkk`ZK{FS8@l-W<>vfpgC#s+_1Vm^A+hBEvz~NzbbMs=DYvg9JF5tmcPZ|!xMvWtqsCX)M&<<P;<0CTsnsQT!7DyveA0Tmz#U;VBd7%P8k}TAo;O={j@*WBB(uJ9PdN#VPT&A8$rl$r0dC1bl9zx>yPRMRrn63b-C(4oo%#xs8p_BBy(!&A>sdcv){;2El9W8M2<b(3j(^Yu1gqebT+>&`Dz>qh|p>(51OIfX50Q6CRpJG}yGJZ{cg!Wn;aR3+SWWKMc5Qq(>ED7T(LT~OS)|w2W_?J*{ErrwKWtClKKpNpxi;*6j#BV5jau%5%g}K~kZl6(zQW)b;#0OEzFKYJ^DWYu}i5DUC%aU5xn2Fdee8rvx|G+#m!0=ailb(eNo1n$>au9)Kod|Ck3~Wi7`zQhaX+Ts@KKKeeT+g^K{)^9;L+U9ewB?&X&UEMycf~c<qfr(zw15DU{k9p{Zaof2h77}sO@&B={EXp}K2@_%nVL|B5`J*yi?@_c5k|3}JkEk=vqiVzVer)R@T4)m00!Hp_|W(P!JB*tE|uXl4KrS*{YlI;Wj5ocKUw0ZmB93a#aBduqGI`ZM(BBM5t6mbAlZ(fL4(8^*mP;O*b1s(oCO|G3}rzH(qfx0P5s7Dzi6Yq#)?UWgcA3MMobUY;_GTBg(lzS4ld3cZ9dC+p{WRukU=Zcg(yqf)<kIk^s`8X9<Ala6gXVD9SPdXc~R=AY-h>fzZ%gCvB@5hK}JCx3aXG-5)YfuQTH1SkQGeWhKu1Zr+;WE8VKCjfSf!|{lB}&@B6Ch0+LhhW4b;5n6t<|DI)iYM<`XF!;$14#yQ<@I+y=-CoHArA+8X&LpzQ`P@SI46>1H+rt)dNlf2v2s0e_E@}zmI{+#PS!SsW_4)2&CNkgLFylvx65FuK~=ok`)la`1V5}w2<1r{~xNrGsT2D0EKIjY#;_aft&s>~!vUn`a^WBStGzsi3cDk}WCkoV*ki<7n=Wn=0?=g}<4;6)Cndh5%|9UivVhI$fOt;uvcJ2)B@ZeKrJjkSWWcaKs3>vG`PEiBYFu6t870{z4u`^?Sel2W(5^Sf3SOSTjOgu4T}vcX0~Kxa7V!!Ya)==nERcYbgo&k9CsYaGpvsn%hMx*w#iigArEg+Am1RT&W@gzN!YgEgg;Qc5XhlUwdBRIoPfnR9>~bOe0_Fa+9+A-i^Y?36t+k7f~BgyZQf<F=6EfyL|`jkQgpYU8zwp^0AaO@DJ57E%K>B&ZV>5LId{)L5snEG#T6ls@D%<H^-!zMa~rzh<2chLefRyZLbZ&q9T@aS~)?fFKJH5C{nx6&xf=T|{s+Z8O4TWE&kD9VESO9KDE4hjT6<2TNue4QnmuX&#nGavqPmaLz;0Jn*?__*_h=BjJ(pP#Fh+APo%&PzCEkhYPg;1O=o62esh>nJGwM099mAz<ia;g9$FI0S1vwMqw|cAc#P*94#0mE*4M+h=XIPrre0>wEU+-vOYd8mJY<`RluWy%SB_TgDFWyfexJ4x`)2#r|o{Hm%oVDP~F>lzLwa0{qx)rTRZH(UTpfur|Gxr-&%J$Z~C(<X5yuKbJJ%0_fGeQ`M7PHf8*!#civp=R9${o$Ifr6iOQ`p^ZV2N*D;%$uRXPKQ^!2~JZ$}qcNy`0F%kdrE-zi1Q(LMhGUB0ozanGX<~-JI+mhe2WqU(U^xaGS{%3W}PR8VB{a5zHM)t(JJM>dWWK2eH%e|@Xfs6_wpa2pnh@xw9>pRF&54qZ^*Se7pf^fL!fq)<g3#KNpSeb=QN-Vp#Mc2Kiok`#ULS+LZbAU?*jfrxR1^|Ix`bj4TL6D_5EF1uWl#xu@SmUq_l8Ow-Zo&*83(okU3YLnD%K{7}G;q+MVgSk{nxYD;-~bZ!9i>9qZNC<)f&-NimEIapRA7(+pb3TPF!P205JWNn2^4_LLjaa~z;@m^SMzog7_flV1~@?diA*#|!UFDE50oK;%B;kV2?&p*K@z30p&A5jShO*XrYs<gMS$9Z0K;StlCCW7GLa#QArvggkD*f9I9MTZ{3KN41p=^4KoDe<MOMa@<?*`+JPAwRv!T`oR3YiGprsm@KrPc?ZCIM~ZifZ&w``SfubMg|O5#aWCCX%%!eq(%tuVVzTL*L<o9$S)PR2fLiVhKAPhm969>d8<%$81a#xZWm-nhvA5pnZR9lD~fWt}F|gv?6S!iZ;Ad&$=)t?Lm+Qsm3uY!MYo?t7^SQBp)vc9%Lq#=8eZ1t1^-+@i??1)>I#2fSSQ-2XaFXNGCs;Z(MLsymumIu==&##K*mWkh6RAdJM>eJKyS>9bE<xO|)C-5uLLZidGWmEpzNbd)$Qx*{YIh!962BU5CLFHLYQE``GD+Et>n=o|G#Lb3Sbo=bDNKwTsf^<z3s@Yurk#@9|QC*!n5PS7DEc3+;NYi&t&D@_~oOB1R)WTncV6iMkEI{bvE_ld+IqZGU2T4dT>B+OcS=`sH(dTH{`6V6UueoICI3=(A4#i#p=MD`z+HXkls6s)y=QDOlt<5bN)#Qy2?dRLn@-(8uf?9uVLMa1=(Z5w+z*GgQ=8uj3S0^vbKB-g7(r|fn0YP`H;TuoPT>#{C%JY?41U1IH=;lptnp<Epfi_K@#u~3<c<`p6u)C-^67cy1aMOBotH7Z4?i*h_ERyK_)CDA4ubW$Qw3Y9M$Lsd}(!SpOyAqY~VjF6JizOq%+b9jNuZ5ScpT$JzFP1_B7m}NwLM61matK>iJ#3>u)gg;toiX=*7_Q$V$Pu-%IGMbnYF-Je8R=QR8U8R5TD3UPJSw4B1&V?gc-*VY8UC-go^@)1%{jICZRW<r9Iv1?xPd?+{<CyNs$i05CEUW45J^zQu&d%YmHvZUJ>V5K3r-t;=VY#TpwU0svWh5*U-&8ls`9d+)Azgo>`?|{C-o1$G3?>H+DijG*0|gpLh$xf@5+X#POqd!>h|nMsfdK>tQvx6`fJh{wP-wtliV!96;DO}ep#cL43`mG1kbr{*5h76o3XuvF8cc`~RhS|M5F#`{nHofsXn_c2!g9a^96UIP@Zf>8z!Xt{!X8W!06avI1`;AsgfhVa1N~*%&HURPnRQuosrG7vX`IaX*DhDM^*Q&O%bl;wc0K1?*KO7a)tFW9BcYn!Irv1jk)aNS(4W?Kdn@s}+tpuVZhrI=M1IbaljLpZc%JrRCiA6mal-~^HJ^TOZCHI1WOM<#a%J8vIkx_8i}4PdkGM!4MaYBcYInmLn$;poX#|WPS0g8OM<AuM^FMdYX%=Z?Z=BQ@`C5a4mfM|PhHKt<t#@TWt*|eRTB1m=C-J$eU+?%0IjtMxK_Kc`YH4o=R#-S|0cA>PXboJNb0TXs#>_P2wRZ|>FQsx-6Omm(c=%h+vp#=4qQO|DPy%J3m>?;Y$wc9u(xdR0!M4fCwAs4NWX;xNvbMe*x02nQh!I6Xy-s!kL)V22MF(yUwZUWET^@(^?E#Alwd^)OJKm%+!D(G5d9EH5h#WwIbJg@R&k}Q9v!6mR4)U$L1sLaWDZGB}F-l*TVmxC=u+h%BCvhhlzomLKNjjl(OObS<lWUEa57lbASkf24vD%|`!b8=vc9}g8cEu}CHW`f5$ujC1_2p&~Pqr%$qV882-yZk=HAT|1klMr(Vql;ybr=}>l(*<ZNlk2R-`J})#bKp)A3xNmolbk@jg#K;Q=+xJiA#eGoyPijyyv~G&r<b?UnWM!%Q2ePTplO`Myu}TVrb&~{;j>EZ?wOZb4iKGmxtXvFA+2Avl{<37sxWiMRwc{^udc`<>T=YQ5MUBkOb6$1MhM>*9QvELxVDmX`lcCQBX{%g@K-l3-@3!4up}AxPTX+mC01#105oYh|QUWI^B$fNP{S3&Qsy;o(BxAMOI?*lHy{mhwsx}%)V{tfdUbOHKCI2@+{3>EcN)~hF_d_5HB=EZjeAY)vOdu0AYZjfHJ#}*Vj}^Dck3%-31s-FJDUk@rm1AimxF=F>m8payf9Yq756Gqo62g6k=e*28cq0f`{wo+KJn)&L9dR!{{3}Y;*aV=o=byE+m==sm97c@X8G>tW|qatrwp23-1<{q0(JV)$*)f9I22glc;C%LSDYU)M5`fdAcr@I@fN~m8*|GbFbYy(o5C;C!LNlLWBWI6j|V&`)T~#CSIOb>f0{Ot*fUa`bQfT>y1p(-l2gR71LFZciA#cl<-+2T<7Q-w!BzOj0EGbP8Dp4**0<WEg2LnXXI7R-VhFm<I+udFJFl)t7%5lWWv3ZM#}k|A00cdha<tx*Y$Wk_X%6bOYwZz4<(*3oh3#*%ba^MQac+FPrY%&X4la~a*{Rbz9ZwoXmBu=PCCiQl~1>m6VG#zO05Qo1`P|Nexv(S>Jkd-q<8zVUSob{d$bizje9gOjMF4>K04>i-(WoM5nqT}>1=R&@H8JMB^TvvI|n1w@{MQXVnVW^d!ZtnF*q(TnKhs{Ki6$AyT{U_sxM-B%frU0A5Mk`u#b^B`**ctVLUcezt0*R$T=+)n<9T+X5O=^N;N+p9eI1+_uSMQ-h+7!(UaN9yj}bZQ>Vu$Su@w;I^=tdM8{Ekci660;+9idV&?scgt_)upe|M4L(e(PYL15s)6V)!-bFo$qndWkanwe`TL0yF7_B4cb+qN9`r1Ra=z)wm3VM{}!GIFa#D`^hL~uAn!33qtayKO`bi>w<uItQiaogD_858|kt=vqVT_1f>ajWGV&0?aYXW?UsTkBd>o7~=$y5-^V?4IKx>4&+!V!j^6x@SC=jUidLoL!&&Cm||s$gFlE{X{9uFL62A)jj>jtY9{>M`f?un3}2k%9`kn1+$Y(UCfB5VxDiOs@#Gx7or}tJ8=cG?VRadw|x|*X$PY@zQkzs9-YYj>cDhtb2Dq^{;E=29izGJQ|C@?+ajIxcDnB4sv+wxZ@Wu6VZV#oYyHLjzP#wqTbRbiZv4x&B^cMJh^SPe%?|MazoqK-5vt%bdOwDFcM-qP581QU152+pm-Vz4cUL>r!Hk7imcLh^`26<Sr3;x;n=Z2Z#K2U`f-v}UZC|nooI`&$SOnNWI0tEnJQI%u5<pzPdOOw29i{8-M30wuL9M5H5|9P5Xg(|?$sUV^=G#eNglg-~*~7KR&dsvNnHCnluA6x)mHMS}T88Eql&h~}13~fNAkskOL1e-Ll*nYl!@AJC&;`|_;2=@Dl<{?NR7AweX+}xG3MOM8=B6`7sH%bD6<11fu13f4^d2yLMCx|;RzAy>#5SH={;*E+I2RHKAzWx(K<+5+0>uId5CjBKc>2kieIr$`aP#iQE>)&Uqb7OuO>vCwPimZ%M2<Sz=N2hNDZ39r(K;n|;-jHN1k(QP&ybR2)T1<s((f<wX>G%$%iqaWRGv<+jGi}{2QetIa@iiTTrClCt*&jo6BnKeBL#T)j8OO&ksiEQIsW6fZq%upuc=0`S2|)anX0e0S8ZV$&4s*ie^N`&<eP9ZPQU@%(A!bb{q`F5v={sM4%?vuz2LIT+`QEJ5>@p!cW>F3tJJ0Hq7&*e!!AZ97FAK=*3ot>@C3NP(l{L&`9QA*Rp1hlSCKDVk%sG1Ptp{fCc{WD2RRr>0>ZHRqQR&<6|J+y)wis%v(;_8yN>F#eC9a;S!B+xT|A!=?RKGUR2U!(5D}Or^)e;w<ipFx#lvZTcT=1CW2B5Dr+?|Fl$sG4nhVc>6ABwk(p6H~qZrpQA&BGgR0Xqej$yOSkpMU$;c#p`9Uo1{M+H-a@>T*}SX4-w4(G$e@n}38iACdB%WdLQCwD&TmYLJ*{7@-+==jKbI!WhM2#c3`x9}QnPWBgI91KR3XeEkA-y)3FuCMo4Cgg0c&d{f8{9Jj#hf(A1J}|KGnC+t<u2-gr?bc=`(Y0}H)5e(RkLrXfa5&m7$HJ@))+ouyQ0I7lUn=9iXWD3U{XX|q6`l9Rj;bbOWjqiDmhCXsS`mz@Os~!5zco_i6~$QUSmHU4>CxRsdaM#6y^#hUwk0YqMs>(2=w8WGk_LTHKolXAxA!khU%rgqxwfeblBK8+cp)cs=+03WrK_R4I`Xx)XV)SU6L-rmwNKpT`f!78!u~6nanh83er9-*$46g(?sL~U&s27rcWdEZQ|Yfzn>CqHT~T40ncjN8Wn6xZn4H-uVar&T{jAmNGc@})FrD?S!-Y#J4J!jeC>La`b)jA}8qfJ~F3S9TANH=F(ra)3{7iV{@>FX$*{8W6cO5I$5`-w%J6+zK-1&J3!OqWDPNn<PrCNwY6HcS)e;4c14#s(hL)Rk16iwdR%k2VjNURNgVA$C8iV@EfTl?^^Ene^Pi=c6JRxg4l0!hlrB)|JwSznzy-_jiOS#nV~yDt{(y`kRGOE_6lLPb7qy}BJkJi~zr84ge~9H5ZlK!XeiFrdsTCHpiN*>xq}qZ$JEYTl^JW+8kK6d6(iqc9+_c$!ahf_V$ugl}TX#Q$0PrKm3FWozp;oghPiX%ZdiQBR-KPu{giiaHsyJL38AQK;3a3tLrgz&JgoY_r~{TADwL;&YbLMRq(~%!S<00Tvmf$#YKexoMgo3YFIxQ~^gQm9Ps$CRs5A1usS{yme6FJ~ZPuHhR<Rcga+tvcQ7}k%)r_4;V~%kQh*4ibN8Sz`$gJgeXEJ5>3}0XpIVyLS^E&I#CA=7Klt5pYr=0I@~R%$a`htV%Eo7FR$HhE|+(V&>PW_wWYnBD)zmz-Hz_hQm@L!kKKk+Ty&C`wF!wug@nSTu6y#D+bu>8&&=87d$*dGE>*{rWX11FmBYwIa@9SfiWDtBniY*j#93d}FT^b8E74L*VVXtfzM^7nG>Xnfqd4M^JuYd~xeboM;HIFfuluXQX}1R{=C?@RadIWf$tTudj(p*<A9n_*OQ;l;YLz7`002P{B*Q=e7#5RB<Pmu|91sLK%sbQ}3YW`{#Iq<RBoA>Fk_Hk(3J?f@00IC20VG4F3-)0=L#9Y26IDFm1i+5c#GQ-R)VM0F+}lJNgFT&{aLw%|8bQ}YhpjFCJwTicv+qH14LR=wX_{hG7m_elV?rb(dCv+sksEkL2MJW5;uy$kE-RdglVtP0Ks0Fb%;zELCh?w$b554b2v?~Z79GwiM3Om#@Vyy>AofOTNevB;E_2S1%!(N=krBJ`D@2Al?esHbW;PsLkazKX8AB4QCqq6Fq`a)F2gI2_5+j8|Hu`JeL<wx<R|w8L6nQ%kYWTR13e}KY1$w$6#)vOhQ(F?AsQ%ld-Cz%ISQ=wSG5vExB0Z@Hv&G-&fpN@;Qe}5AAHZUSk(wZXY+_as*hZxhpk}|@gakN)>zMl$<i?pC?Svvo%Zm*7BM0ijia4xHBTVp^DGdLKhiUtit_(7nt7w;GQ3v8S;5gi`^go-dvuxeH>|OtQqOyd*EuG%+%DY&-;m{EmqMOJA$acHgu+q{`3cpC1g5`x7tw;OJ=3H>Z6q}b1=$QpZ4K=|0SClaeU$_-zqnQQx(tMN870s7v7F2b%zB!>F2yP`ZemWU<WyO?T-3K6m51z3wn<kkSzTe)C5LB~HK1(%~vHN}e&_asvzdcfX3k*v*A@We?e7=k@ier55D|%!GZ1^6_S`sWldMMmajt6-ZB?De0OVDED*-C8sRDifanvALrPUBxznzxtT0+|op^EELH;QD*N&E;;RIChwWhkA}MXcj)E<%EA5IM8ode;G;y`-!R>SXp^-xDKlHb!iQKYlnWmY8fQ`Ki4eNsxGyEkhbi^nj+A||FK(;^_rRXUh<h}ReT?x65-#T<wWi`TNgTl(18QF-^3e34~0#mBQAYxLM*GR7XzmaybS~h6<idORddBu;m7sd7A9b~l7>32jWAdp)wt}gf+{&b*3f?=R<}!*9JEVQOUEg@xB&xM;@SS}Ny)D(IdwTOYA@xGBi$HMpsW7lmITLWlsj&yL<K}AN}8*i76JDaNIZ?FFG+m0kO~9^K{T2iyTT?uYMMm16Q$d(7xW%Nbp3F(@~LIRi>Y&zJFQH*t(S?zL3l{o5c2G#^<A>;t`t{N+L8H|G`g=lFxE5YN*jkbuCkGaiw@6-mA|N9q*fZ{14oFFNgX+CA>_#Yg%pAvBcOz#M9alDUvQ=#P<#)a^*25Z(1}PPKRyQ`ZK2t5Vjx9-J!9;`xamsC#N=dY)j$46s&O!%9XTKoQLQ88%IeUtYh+OgIweJQTc;^AnUI?To?fB9IBK-HDonRI1$xkA&u%zX=hd3z1oqa?NyZ;$Rj)+1;A5b-Oj^3MQ}RU46UQ5;s}6(WvH(wPO(N<brS%7GfU;SUTB){emQP1!XNaANEj-Vo4#PTmJ6~IuR<Wi)&L4X$7?5A#9gI*ZSmdNyqPwQ;*V&wd$<%EMz;dcy@G}|0Y_dtLb08ko<V-bIMs%2(d}J>+r_6Hb69@7Jj~lOX&C#fP+?@igE(Gz=Qjc%-Buo|2TlW+*ml@xHT9wvg@6rY^Lc_t=1nrCa=bKtDBit;W@jV@uLW`5=<TG819TU*j*$U8UF2rhh@c?4MZL%n4xcI1c5Tpr%!+Q2tCw(w*y#5kUUo6co<u)G52_K4^t~EMbvugo`gPBxYz1)p)Ej#;aq<$qjbe-vOSQ~j>j&wjwZL_Xba36sCf@|5V58PQPFI=^_2A~7)ctmJvQf4qX8W9K}7wrxdwM;EU5V8Uh$l?BDM5h7_7L#T6@@WP^!B)yZP#NuVY3i1=z$n$DiP$iWNlNCzSs_CAqOE$Y9O|8^Jmuo=X0Lb7Hrgf=)x^NGewkmkLCo52gf{cq-e7r)*q~f^`mh*nr4sA<{7*-Un4<bX3i)(p>Zf5y@0uw~*><0k_rL*euy1REQ+r1Na1V$=StN;Ha}d_-V`ZP}EAlGPCNmYmf5_m-O_!Q|V5>*9ye##NYH$c|iCvl2e_PjJsN<K-@4ab8M2M{M>!-Vee+1dPO(_latIN{`B6gt{K?eTp#~kG0EYtPRUDN$h)u0F>LS3BQ16t|a2_tW55-;~MT1WJW@u74YT?GLIWR2*^z`nN%<`pZ_rt*4jSm!xo@7o;R+C8=Svg*&CJI0PZO7PK&yUi+C^(KiFUx8hd3pamY_h3b3q8nz5`%GGQZ?Z)(Fk&Ha531>c#3zjzQ0qy0KeMWPfs?ZgqO&-SmB_=`=?QP5B65GVj;Ytqc@LMH!`r2NXn$9is_}I9cq^s#tn`3U`oF{V3b<eV(<T0^Jn<e?OJaKr@&8s@gYYcXJh#*(v0Sj5$2SN}`PQY&f?s2j`Oinq9FnfIx<!EH%Vy;>U7?5otbB7$6?XSTuQsqn>eXcK77|RjQ5OkPTI8a-B!S{gp9(vzxeOQG0R&pabxN*_U@=ubUDB}>py;fk2gS;uIyaZNn;mO<3kyFEwdYxwrs3Ula}(JG;E+^$!`1(Ih#M)69v!DiOi-XV<(DMFn=eM8FostEvCxJI!}#;>ta3P5AUzkQH!8-UA`u9!V@!JUy)fJKJqU$?b`MmG!)ZAZ`QYVZ{y$aryy;C53Z5xeG4tU}A^;iH7SUovQ>81QW(Xs4YgG@d+PAC_Ic5cs3EUv^zO)##T|lS_Gey0Gi*2(u){%)Wz~QwREc%pK?#n?B1ygxhKEy8cJb-?~A#HZi+bR8Is6xM#OX3xf=93u<^<D9;K<`M37&|hGijZ)`6VvMB{;^?9BpSEE?FRypvQ~j5YUy}^Kmpnuk~;rqRNuY;lT$<)VH1jjM(91iIY8*pL7P}HEySBp4&{8fbR~(y6I`xHY1UJxiQ8_oRKi8F;tknv@5J4{hLxtZzOW#S3pMZlP^p~gxWe#9iGSTSHcIlb014;Rcjt7+>&MY4A*uBniA1#GZL_B_b{07gw$W|@%(P^<tJ6(KQsdQ5T@pAz564YYrYfD4T%L71l7;PT&JAN#@JBh(8vAhFKZ*|D8w$lwqN_J+tp^w@nj#wjA2Eyvnv$D^BoT?WtR1ZB=F)=G02H?Zz&7rJ`URwquG=7UU#_-cOY#zuJda_>VgOtCT!GV+{JQH=7Hs>I561|i4OM<>?EJW;dI*9Wm{^O>+Wy!YP^$o6lAcysJuOE{M-_CbS(=PcxVP$~P(K<dN(DaS(L<3Rgav`+w%vueo;*KRoPVI4$=@PEi=WF>ZRk;jpI?FB(xs!VQ#jMURAx5d3F%P0Hz@$XOK#j4@lk^q=P`VFpTQ+wqqm$iZt(cx#$EoavS%V!G!DODzdaMDs)J0G>&C{aJ>Mk}%CQ6(BuFFnPkPwZ<Gos-cL)G=`jpg>hK^{Hl<I~06d4M41Y{vcS{w2HQyNSRW_9Q=EsP(6i4o>o7gwV2XOcsdVUvv-BZ-i-|G%@G0#rYlXJB-#Om(iS;;NchCoA8XJN8VJyY*ObFEh5}t%sC{hT<lxg=NA&q-nB3oh8jP5Qi<7bK}%R0?FksVcm0uQv(r|z}Q%Q;K`A!*GTkM0WI{R7_HcGt(RmfqLWP>8-d3!P-kEaXevBRfAXq!!Yr+3=Wmbx$|2;J^Ts@t@z48JlL5)8BNc|47V72Rj203Y^KVQHm2AY*6S{{gzB`6^niX`G?H4Ua;d8xIiEWS>%A<C~z1Z>C=z;t{xyS2<oY{w1ne7Mf6cdm{4OePJI~l~EZ3R{xO~)Fif4P#j9XD40tn;Q~V(yqpA~=mMm)jkb#^c>s;uo0#?Etrdf+5rC8U3eH1pA$%9;K1&FQw9Xbwz?fr+WI1=tP*b7&vn>fR)&f#XAhe)@8uX_|fp`EV`Vh+jt7uk8(_{Nj>uw@_@|9T<&rcFRbv#+)toT0sGIw^=h%g^qjvi!O<lSQIcWZPZP!ETS9uuI1p-owTa4-<jPc42Gey;ICahsqZ)cvs${{V7#-zC-6~BG*M%(?kT#UbZmJ^UdCo~dzlHp0TqfeW4JEM#VM7ea^48IZ#vJP}FzccFJ!MK?UP2)r$GcdSZ1vX5mH$>jX?5(qpJ9w3-Av$A4Og}LkS4EZg@bVWvE=I5mUhKioY%QTYm<#_IuGhxcoSo!#OAMTHUt%l1tn>8c5q_bI?{X7p1n1Nbi_XZ>YLHOw2sK+nGqrYUJ$^5&r|@+01;c!qW067)ecrNN6EJ5;x1{zH)#+&%Vs6?NQ8WsqIb+{9CCl>gaEO5>^z(Dd`mAY<v1yoCiksF^IEpEWtvuE_XVQ;lL#T;Ya+rD$*n+@Yx;t`0*#sV(A0ewsQQC=qJ9)Cafz`2&pBQZ(a{r)5AwyzLFy2gEFGt*-cA!lXK)sHUpHLODfsmbxqNbxz{q*!Qq~|xSOyDs$w|7Me@i;gkG8S&Ni&uPeTZEwB>XIMoF<Xl+I(PFmGAJWE@h!w_2o4C#k8{SpE?k+X$%DTt-9v^{oC~7PZmRVxv%DB#i+6tBXEv{zhbXLZ4j_cq&2!U;TYRqN}Jzo)<?2Kee&+U&bIb22@Z43YWhHdv8KcmGPp3|zFMbtJm#7v_R*1}>Zon2!@3#`sS$J|iE0g?sp>@28vDV|rBS2ePt(R6$aPl}q>Aq)QmKb`8zJPW-E;{q&FiJAcr(Dd%E3MkI9<frKC5Q}X1FtIkZjj=wQov)3jDzk<xkLp%h{k-^ilMMT^k^wDcscv-+x1K=LI+v`thc-R}vr=C*7k1I?~<MTK$=K{ApSaJ}!xPwI<XPq+DX^g7=siOndJ5w51nXFfF9MYpImn6;bvn(1YbPE2NrpcCpuIb`uV*I>+RhE7{I!M`EgDW13HT%VJFk%RLuQy|{d!(mtq}pK3{{AdxlW!aSZ>qbY8fJzS!SMGFQqYj_=5M_CZT8NMBW2A)&kc^uq(bNw+Qtb|eL)fQ93k44*9y)nsf7S=m+_*<4_&Q9<yg7_s;kA$Hg){IbSDc7RSahC;?n{+`QQAYo@HgR1-#?L@=*R&N0TlKnkGAIO5gnK&d#a^3pg|}chL3)@6*ZJ#_8Gnti3i|@Jv{2dOUm5JVxV<~3RRq>%HbWu6sI7F`f(ad)RMitc_e}5z^G_`bhT+G1^KFOSgE3Or-e(+jy4(2qo`0bU#afn=QOKg<iK_h#%uIa<3%wtQ<;!YJ7j(Ec({>O#?<H8u;G1+%r9&9LksOg%kNePN2lW;hlP%z>m^{=$Q6TR!NLS;9x}uv37V_@7Ch0*9fGV`31n3qAPIbBBNVCi^m61mQHCreV6TlEHzd-281>WjfOe=ydb7R~d$921WxiX51EC`iumSKPg%OG%#qW)pW^WSks^fF&Z=CiC}XQ=w?<{w)OEgGf@aD75Wd>ym_MbLWT5ICO`33iq76}IUVU;KhjLW+?<J99usTR39@^-$q<R~tn9V#hsDVII*gi!|H}IU8+}e-=gSHQM8rF+eo(P#Ks@m05}ZQ@LC~01NJnmi=qa#_f$0vit%gM_&LV9>kS>U`G#&rgT`OEm1O^S++vFTbB#`Blu1lT^yx^KU?vvs4r;ayV!_u2da|LDr*x2G@hNQbCf#wlm6~*(NspD+}6C<>v$auFnITt{25#&w-jZZiiB#CrO_ED%&))pT0sy&&vlG0es%B!h>1Fs5a3EfPlrPA>FYC*gvfy|SmV}q9LUY|pveMF2*UK3O-TIE(9A9@p&XSD{{}335){MgKQoBY(DBzDPwt(hlR|@Ep;tzE{W-le`Mm*Xkbdk6NwEi2BerkL&?=z`2ralzpbu7DN~i?&!o!=tv0Gi0Z}>{%or=yW?t)N+c>9fcV_UNt540>0;2==g;I0h=a1bxlaD$Ma&QmrIR{=4*iLs#@QJhdEljUl~B-;8vu1cel(@dr!7}C=tJ2m2vc%?hWW(TQr6?}4xr(p)+j(G?=KmE)#%x@@Y<l~o6a5EZQ`tRT-)>O6U;*6rtL%26qz39qqA4Uh2lR2iW&3S-e6M6DxtgD+aY;61I7K@e%S!C?x<OKRrz!T|`R5I@5FU`?2R!VXkaD<n2IgAId1tXyAyOA(@Z&@OThOa6Py#soX8q<as34geF*<7=;#%8Y-!W1@0ug<%-XA{|84zf#qy(pxMKVLb5>xMs}*OSXG!P6D8&41lU)yjOjOqDFO)YGCs287f6LuVgF$TcPkV)i;F@x-COvoczuJL0Sfwlu%LesKEs0~K`)@t<HM#Zr*BD5ee-@-tTh%)~)M-B_1qPGge*oYo|v42191Uw-8Rc(qq_13H0H4f{6XfKD`{jEX_r3WuB$0Fb>KQZx-*JhD?rgeb1?2ZJ^GVV|@zNt>6X@jjMlE1P%HdXOTVCubjJr&6=#fH*f5quanrZ90YxCV^-iC70ESFV@Ai((FJQM0m5BM7ppa6Jvt4c%0GB3$dznBJlUNCNLAmY;rqLcfy12W?o;7e4$6ruCu={q6?qM8(%%I^JTCdnZ~jj&I`IKBbJbUZ>HpLh+o7Myl9~p0Km}S1iGLCkQU;vGV03Ea>QPO0e|$gJT}3`0f1<MetNtnyhv9mq4tgj!Hn%<<SikkBzUXc6GwaJ(2Dt7Q5(D?D2kp-gevh3O#GlEnIvnivlZbmIc3Q1+KRC<y_EkJd@^Q3KU(FX4j>HH>6xRl8dD-k870uYp<lXAmenxUuV^A*q8ub%lI~vyBUl2?u8H42xRIUU=7W7!FObf<0EFeImWH~Zb&Wnv)Ch@PAU@A5b6lkZ9n<#H%qX{U&Vis7Ud{vuIgTPvKzlc8IzhFTx(B1=BrHxtYL3yM>vt1a6S{4Y^KyAuksvlNlrIP^!LI=#xDbXMhEcA`n@)F3p(|~6t-p<wR2yl+?>SPYY4A3mn%MH;WN(<Gz`e@>Sw6T31XHsSdk`ut7|UlP4xqFT?}jSc!YnFT3`|Z41j&{!22ZKpB)frJ4Uwg~5FOTJsj+~&T6pSCVU@WKB&p-nH$}Phft(f8Icf3SHY?e2tKJ;IUp7EyWT_2GM3ca>j?18X-9*Z;pC)7faLJ`)SQ?Fy&6azaZYo4SyNw+e&<Vb)0W73vVrqZEvmCR^bt_8~CYHpC!LO}jU<d>gC}tMGu`DomBCCBz`kBv|p+go5{i74`xk3ur^k~PbMF3}fD8S>2<#)4)hBIV6rG|qTI&7d<qjNy66OBl?jXl;LZPV>(8}v2WsWD2X-%MRaXDAqe3<>Ez&GcgJYwH6f56&>F9W2)NsJr2ppF2MobXpja3@94w3gXB?c&+*@h=es%t9(GV=iwg-5ao+A!embqsDv%t<O$LUnNTcdIe@%|duC+vx<GUwnKNU%=nl0G)x)B2hA7KTS$R7^MvCE*iAjduYUtRkMTY5<KQ_NVpLs4I)38w7!5KX?<XbFRn)x84v9f8cL%M(rVVRZ9GzcM;90j3rJfELFSm8c^E^|ig9XMD)@U+PvA)G9?13k!GaYP4%hYATVVW7M4hv+G|<PM)4I^Swp9Gfa7k<D-XjZBYrg!=2Z4Faa6N^THYE9MKz9~gdQzWMSt7VH!KM;gsyR8K%R#=;0Z0FO($KTxS{C>j`d!SJS>#086e1yAy#{b6bM@pu}%VOcin@HURxmAV?#8Lw&TweM)oD@JjBXFLL}3<v__fEBXk=Am+g<;$+22GGo<yPt@-bYpa3n|VhoU`Cp%C=U29{;hS$!Hgx&!FP);)Hj;Xv|;M3JrHHmrh%Ro+}s+whXdz_YT<onNCx?^PeIs}j{<1Qof!-~UWx}>%R#|^l8c@@j$e9=kRxq5A49hB-eof~7{cS^(<VD>HX0ax)8a6O)xj8wBJwgCr_n`hWPr!hq4#vH{-XL8a{=42N+%c*2S<Ol4^8eP1VJR4eK8}>P=PICB-l%>dTij7%(9!s`~!F~SP%ZlxVE9cg=I8^22Qh!KyrAU%`Ng8I8XqfqTXl(B*ORptNDoWZ?++P(S~swz_3tLME$xRp%9ohbZm9G4g|;{qtFsj)aUHPj2fskbBKdb&NsA*A{=`++_Zx9U*f#Hg!?Wnoa0S5uPHXd-lML|^99#wD4)y|_$>&FN0R65Hsep1l``{CH1>rgGCx7n_j9**v5+@DEb_t38b1lFe-3ooR*S=FmTT=eU6wcj!~S630H&Zue3~E2C7|Dm)S;@bLya`&0alQ)RA>Oud!n*jF&%zu2DCQ^aE^=^3jrc7nQ}&m^S}R_@C-Lf+wAV)s8Z&Hvpe$vN9dN*bH6T%yq8-&+?QlkFzRIXf;ln-ZB%rNKPktl1N@vubV?TLGSOk}EQ;U4LqmA1G~+mpUL+qKHO6$YWRF*7`DM4S5F4391Z}TfvAU`hjO7#ENabkOx6+9D_gcwT<)Pp|XVWM%Vtltkp?!C&01*kcJ(SCP+9Vy|l_!!ApX~3(4{;|$)yRZ`LQ^2_5PfHqh-}*K3P^B}^cC1;M`L1{Nz4*FkqZS~z))IKbttg#KWSo<gsWIgV<CHM_AnSwk19IFhAMo6mQILi>*wrP-TPS1d9=Y9pF}*P+_4j}*F9Qxc6exZ3ktM}eZJo>t&gL$S*(wUV>1XLCg*+Tbbtsm`a7h<mLuIVhsFYCEdG&Nqzt-Ztm>)G6mf}LVY~YR({Diqe0a+0$b&o*XYN}0J;Z&lqM{vxPXPfD(T^}@nC|ORvfgqt{mJ{|Ajz!+FSB2mK?Bw|UP~{hNHryC%AIC_%J~R!KEz5(A*ZAZiez&-XkizsvQjxGP66urfXr2|+ufN0B)+dv#~PjVF8xpr$TvX*5R}r7|Ik6KhF(t%fNf*x2EzFv{nkeNw8KO0_%zv+Ueek;jp2+6uvYDfT}~CYFyNi287nREz>~u7r*D9lA+37UFq+?zKxobQmdUs52y6Ka={M3qK0AjF2EfhNeF&^5(i!S8(>H!VX8}I#l2`wi_d;WC*}b}C^_~`$$&0vO@Bw-NTZI#)_N%OzF@5H_==2;Tb*E7RrQ=5(yk`i;klPWoOF2#d%1xY^l9YVX?50qk%k$d_BlZD>1XM_^fD~cWRjz6_JvX0@nOv&S26s4p$Jd`707t@u#&HI8f0Tj^*b)7|vkx4K7-KRfBe92ofmP(nFihU=PmJ%5xrs->g8W`MI)*c8N>q{mJL#wpvVXN^4SO?nSen>OZ}e(bkybbyS7=|Oj5X4{$TYa*;}s<`s1#+5dWi>dWRIG1$|ih&3)NuaOGi?|O%FKe*$gN8Xql{(kgmo0xdM0MVu_^l+(W;5+mJzu1%vBfAzeo<Jp3+g><}+Pv>bR35IyztN{yRN3~R4QSi)q9p@W}zA8_K0JW2P3@yy#YzWZi=;Ks}b*U+|NU|UEC5Ng{hksOBZm7W5;fwCJpeOOS?tr7tEAR#r?UrUy1Vt<?a&R&h1)p;-h(*oL8u2H0)29V0Vm)tjzTe@LB>v#nWL*Oxr-L>0T&A309Umj%pw}{m~v*`zGpS-f`MqCZ8NGr3J#Q6=uC@mXNiUl^RLk|PEiiFxo-)>N6G4@JGQv#Uc!dA&LzMOY|RLS%Vk=bjI-~^^KE1L5ca)UAO<wQNiire+eRNo)y>|6-sFZl$Eax>DS<oXSIWVvsio!D3N<0RP6T9Uw<%pZ6EszF|$F{7}}?NMlkO-NFtD%?r}6qOC;K~lMBaD>>^xXcj@<2>#lDdS_Jb;TjUvLFrE4OVlh9JJnvs-X)wEIa9`J|GJ6q$xTJt82upZJ^B_$bTFg2^4;?($rWH_g{7YgP%pcJO?um4LO_fRtQoT4y%5Lb6fI<>Gc5>S0f&y=JEnv*c-K2{b|XcyzI`TRs7fI0{jip-Ya;Snz#@T?nPLQfoXPKIU*v>!)ky+>?A+XmyeA*t5Sr-CQ!q3K<MO}M;7fzkOhRq!BBRl2dICv7e<hmNeqGneGJ?b1<p`R`=-fu(JvqHUQ5A_UKP5fdy)XjdTyn~5oJ5oo(sCGyH2Cvb3O?=1@LMt4!wY>-^#3^%qVZFmW3mio-4YE`i;#<wHQGr4$8BCqZ+I~gj*{c@=#Q$xv%EjMqe!Z<F~V5#`3sb1=?2%y9*Eo*{o|Ss{EoGgg8q^_3h43y~(hNttetGmQ1WHcqX`hh}0FhznA1%*2a&Z7^#l&M>|79)oMa%eo-_>dXYt^l#G_V53kLDp=ghjZH!y&7bB9KiB7@!#UsLxol@4ikb>joX)z&{bASjl9^Qu)<&0QfTBl#Yg5p?<KW6B#(K1dM^_&t%0hK38Z$#v!rTHwy;X0bX`YZaLb~h=P5c0pIhf%``3DjT!XzfpXzT(<fsdW8hjAa$EE!_1ryXybM>#Zw56fU)eNd6F8%qHGwctiA+GOJjI4>-O~`>(kaf#KdE&tW<)0ePpL`k`|&!WTtlC2@9W_oo$Jk;jHOX=tGGg}Z;y7`eo>8NJ@K6LX8o+YcHOp5eN8{X?|p8Ruqw0xw4_<b70>e8O!BCNd3x0bEpWM#eyS!LpAHTqWrwORc(8?4@*ol85P*+cS?;=ss}&hK9D|-}u_`zJaw@OsmKs)ks1zD+S2Vo-{Y>%o%D@|AQrobUtK?fC{`$U<hqF<xUa8Vc{DM6O?Rz&!jA)k{DI<^UR2+w@{l{7&sJGfo-YXik^OqmbzePa`rguL5?OGy*GL=^&*M^<ncWs2317g{^s8}=0Sn~+S1&i$V)hpwpv(4rj$Hijvdgi<#Q`u<4qNzT&Fvc*4s(D|4ti~k2&NiUH>~?u7d4#41{^32K0^)mSoC3HDgCF5&7-=vb6D51ShY@r#7;Y+4@8-RVY%zrwi61sx-|82FhxaOuy1YHYx*Gcc~ujg$D$ax|yljYBH4vBv^grv=FC=*_Ia0O6duT$1(t8J1zm_1cqc)7dT2)8nyorfJp_E56#XEMSixsjb8>Dglw}|!u-7;Ui+_kJt&de8w7#PiJmAiiG~NO$A0!&v$=7vROLWs(@E9bjv1z1ox4igC+8?5Q22gCA^SDcne4j24@t*`PfydN=jl<i^?v_O4$skG@TAw%8{}^+IUH&Ikx04a-FxhCmD9yB-F;jLoiq(bvQP>ptR^Kb+?j0u46q-eN8S7VwVnjI$8J;5eKt)_R>qn>0ErhHNRkW<kv^ibgEc)KHl?9eBEz10&=x;#%2Wns0BRcKC6!1R40fOmYK42BvQJOhN42~aoU<be5;dD^8G^{;drR3uEhC2^PKP(Mn!$Y7A?$cGO~#Wd4SYZ5iZ)x`)hq!!rSHY%O&fBCisa~Q2P3^4{&^lL1EuIDXFj&iW`tw{jV;ACF_MwbWn42)hG!su77r|Z%eWyP9qT{Ja-}D!P!wP`UuE<7398{umUG1`IEgTpkDNGx$dK}OFzUL6JDcbolv$I_1#P%m)qIt*^@}9kg)f@i18r2nOEe^lw!+zQo9b?6llGiJMX(%fu0(^)wpN3dzcn^1SO_#jD__s7aGB2-SS|eO`XmqclG`-69vOTPd`J$Bzzr8n2f|NexrQ8oEmTApzP3dedpdEwseuNf+xoQ=j-AK0ABpFZ6Asi>S-m;S7?<-FRNoPdi(OMJf^Su#ynz3>6_Y*U!CJe1Y!k`#dfJo_c$-kGWwVz&Zm%%`u4C13X>uMOxo-j_KSNYGqJV&+ehZ<76`x&TgS4ga^|&hu(L%=pRlty^v$0=a^@Ej5=*?-|-}z`0S>&c3qKS{2Rmu|7W!yCNRq4ZQzZ@?MECK@j+Z16b5bz*OS5zOLWnYc&cQM>Ry*-F_7HO4uX^I&MM8TyvS0aCqa7|3D1B2{(9l3eV>4_r!kKjVez(a**aHvGlL((U@^=z)f17$ixA_-{+y^hc!#D*7DHx8V(Q!WeOE!EAUi@re3Xz{Lc-uPv6m_oBDBhqOX3=)aR+?kZS>@2b-f8fUzODSS&V{$?xMmXJk^gnd&vq%9qX#0zh5Low%KlkxkJ4XmQIL1N7@E)pI1eZwsTLI{c<NY$<gOGzR_4=kaq>h+VVHZ53y}zOg0*Nyy6t1BV!6oXAsF-E2NaDg)mL_SpN)34XJaN=itp8vdqh_2ah)M695?26smq36d{`hbtf)Z)+f{4Sepc%Y;jKFnwRzOjFOzR)^rAa#!8`$U6$8cmnz1ebusGjoFf?*^OaCUm#MAM&B9vyW*vaQT3PO_g+Cd9)Y0B+u@N#tIq4sJB`ZJudM<i}qdMPB%L1-95f3RcEEZV$2FZAy3IiM6jE?B&u^r@*f+{u0U5T)M#wqp+d5-t#2Ipo^P(1hy<5lUF7+H~MLq9**B*68-IYb1PIn)pC5P&+|$O#jhh<EV0JG?9y^*Cl&{vCXTeMP8aRGMnWj$S8LOiglU|S1xn(bWB5Z&&J7mn%f*EpA)+(LH4<z~Ra8}b00=7&6ejrUC|MO3D9T+fNLJSn07Ky=BnMSmZ`Evjfk3FjARSf#mv%levv32JP7dkhyHP1TsE+=y9n_mKV_{mcB0<o))x>!(LQZDqTpSIx;|GPuG@AO<Gq2unoome~1ncw7!oJAUWijdDi5yPoEGUZ3?uN*w&J=fGDZT?t%CAjW=b-+6ArC6gIB3ky$)puc{9(kgyb^tjGm@yZ@ixecQ0N^@lJIx^BM2rRis=x8Wo^-4{#4`8+*QT+XW@hV<27%rw2gv84=B*Q?n*Z~2s%?+#+WDOZOdIX%6>45cY`++bq<Mtk@3dRoWA!l-*G%Q%`Vt`dj-se$<6y57`Va<HMZK+ufP$z{Qtfu!|oy1Owvr*>)LRB5zlT+6zluduO{$E6nE*dmr<2n#>vyE{#RLw%}Xo37X$E3)<IsxZUhHW$nK&S3f(d$r@X{!0wUiB@iX0YUBEIHZ3tf?q$cVHbdrTA9UGFxqw-X*fv9dMWRo?)=EJp~T^}7q>aGm5)&V1&O-qO&Ag|OdIkhS6KxlF(#xn+Hm@kGOQ7mM!=b)TW8tQD{Q3~Wop2&vZB3pdBAw^$)@_o5URci|j;dqjSgVdd|$Bfg!YVx1jppSpLLJ>+w1xQfaP)KdK`|s+jHa<XQzTpnl0t?56lN;2#Oc-?bK1G+LaDkXSN!x&SsaA0AH!ACyaVoeBv9yKDCfdtGMM|ZLk{`twLf3Y%3np<?GC4a;LLtp)9r=FK^`5*PN7AQ5!>W1;76-S7tYP9vJLn<(gADC@oYlg#<_enzUue)d&HBu2Ruc*?IqV}=HkOs>|4|8r&no%=SWwS7A2czu9<D}*H7^u4R*S=IsMls;rKSYVb>g23`H7v+5>tY(?@wIFBl4n3Y*u1~gk_1>E-3zzkza93cduS{sT})H)0Yop5xjEUj`_b;`~~MN;4K_7-O#}R2pL{5p^yKm<PA~xGqO$ymh#K5)9jH=mc#%DI+oQJP$=f--aB=Utbj+$Cx>94h<1-aOs-8f<6rG4rFk>y)qtV=Ag_EVB3Ecp!jul!yY=SkL~CUFLkmV~ivt4p&Pa+$j&t7k{?Z6y(n7uUMVrWW2bm@awcT!D4^m*Tc^k(o5b<Nwx6gXC#yD#2H>7}|y*aErWy3iHL?Ug;hNcAfh9(*zG{p?35-ZWslE&~ol6|%d1W^8e_Y{**%OQvNgl&bkgw$>goT@pV#NKYElP}2N0qj8ERH)Qd5V;;DnRA$m>(IDLG(1iTARXP|N$pv+rpeuoZpYGvvjQU=Zi&Q2<UPHDrmMOd;vcts0Om%B;?2=Cr(vK$lT3@=`0?)*rwL$=*ss=%p9T<RcQ@^62-Fk#Gl?70aS<E8J7c7+cs|C7FbBZeE{-Z9Cq?Y^%>*H$O>BFIrq(HHhcO8I_uab$l#(<c7Z6~S(enI`hw5{)OPMbbYw#2YzRTG(9c7Qo{Toyf*EVh41yE-zQAIJzUd$4CrP7Pd^Mpy<Bhtnv#^-qu<fX)pH*je;P=O?XCpWQXiL6`iwPrN8owU?|Sp6(63HDaffBg<Yd88-gf~{D~PQSNlrt_y~N#s>Qj1!z&ERp{r3?czMDVLGjUxCRnRl=hN4_ZMZx}S7Vs(=NR02eb<(W3vWDZZh(?}qiO^|8nn)QFEVG8$gd1LsI+qaQTe>|Cp$z{Z=<9dTTT$HSw=yLj$N!wCd<kwxY8Xiv4(&;AfYS$cm5$CPnP1E^nCHUTi}@FS|`p_?2A%c;c7PyBu8CQ{fHuHi-4MV7whv(`zt_apbH<PR05b2GQoU@+6@Ymuik>R~FiUE~2>RWkQ^p@)>fx!tXZ*YER$4sS)m8_rO1A7$Egz!4BNy&vRj5FLfjt`7G1urE=QE9JZC3Wb-1tq3ahO0?{tH+*^9cb}okc(k1g(q0l&FIt(d$dO%Bb*0<+XOkkrApdep2<5vp;JmMiE$wY975US7hCN6aoNFfPD!7p>_yR7>7-Q%P)c*-mK1Xp+DkN1#I#t!jDqZq!Gf2yH+F$_l^Y>3<W7MC>Rqt9#D0=v#E~>^9Bb}1o5^%%xBk1I76yGk}q~qcRCFXLaw!bj@q~z;V4IzS$jhWK{U=X|W*aR@WuirbvFD40SLsGrj?$-?be}b>AVjj%70^?yoX$P^cEqWhBdK+LC0W8^cC)l%A{(^#MDJBe~Psl*cv4Xa$ct1b9P4|?{bZH1An>PAZQ`bsJ5R;r^u$D)*p(b8uJilrq7dw`<+rHk5;SkZozP@uvr9+NGGa7`U(ZC79{|^c!O9W;3b^b{u5r=-#Q*b<CJnfGqo5%%sfGsmo6bJHPWek6q0|X8s8n;B+24N%wAZ7>D%u$fX*nGe!dG_!2$=*O}z5r!G*`mHM$uty#nX*z<W-rS?K#)aL7{59gR+x)<+tOYPL3+pLKy<Uv;{VHo2}Vcd?uP$@C!-YDT2S~d-Y5sT?x+oz&t(#VwE!~EBIQ7Eo;a4<76h82<73c5+1%1%#7KBG-Wt)CcT19qOHWHUBYk3a=}D6;$Va}1Jv1{{;+m;EL6h>1%fXTvvCchKUakmp_mO+50w7g9;t5F$$P(u!{QhExj1-D)$QIGV=tnsM$x_^NAJgCqo8MCrpAOc^TyC8!IWY&@Plk?kd$zYpxH|-}aah2cdFHWn67i#Bjr;0nUJcY-OIlNsE5y=?_!h}@1pYGjPJH1f1Sd#Yy1TiSLI#zvjA)V4fuz@eug1fap9215W3&*}QBP9>5ib3KsIEAqRVTPL7^gr`>6gJ>582d$HH>g!L5ze}s|vMydR=PmxuB9KlP8!1(1v6KxU78gmVpSBl%j2@Gs39HV4}?n<b+HRFfnONeF=?}%>72GeNY`R(Zii6Qo|s^CFI!|tw<V3lceHra}sm*n!Tok_mUlJaNlF~l%eqbVUiUoOjJi-c-f^Xrw16x!vQt~qwDxgvuc;|f0WKc+A)+&>C$2F9kisq#fXPh)jh&e)gh}~-Xy^XFDn#|jf#M@>{2-I5^{R`Rv#_^WCKYQLv{J{KIpe^6D#4<;k+SCCHmM4%$SwRmxQyc>ggz8Y1uz$2KV*)A+d`joJ&{jU`1VMZYBf9?PrW!aV^f}uz3;0$;?|J!T_q&v<~tIx!+&J52N;u6j!)boEV8U7{|Ys<nWIWnhj2!7Suxeai@N)7XV3*BTEj)p$j6vx0*mr{M>1K3^-@(h1Y-V$~K@JOyh21tl%`=v5Nsh@-#?7gVU9;sg@Vy1S|`8K(Q>~!0G9hFtMJXHbP6T-#iiEla?2=+d0bn*5y=ik08nNQ40gn8&EIS0sF_sfeO3U`t4cP7szCVW)B$Vu2D*%<}_f-5uG-v`FI`6)M9AthC~^z2nCFH3E;qwX$VpO4-vc<hmbCx)}RLFaxgIXCS5}eFN;>Zpo?&#16ZxX9p5Mr`&MW8;Bv~3;XGl4z3182PZiIBOmtg>XK+&<>&(|6*$?+((ll1Hh!4R^ymgs?+F=Oa+jC!%xcGYuidYS(_VgLc#|gH}W15~hDwv3C%Lp&O8z(~>)*qn|b%{y*6A@O|h+zKp#||Z4^isK6<5Ql3lqKu#hmQCiXaRBWXdWwuZ^PzKc^{&EuV#CF&9hGo=nWR`+sZLS1Y^jG=L0khD;DXG)Eh&0?Rq1LU`mAWUx<IRVD&%3&5=M{+BS0ZL56s<rlxr4jT`KR^r+ODk<0lzOklCl5+C2alRt#{{d~Eulgxq*vWl<|ZYp;h8a&!2MP808;77bOFr|O;kJWc1_*mX_pJI<JybzLQ*rDfIC~`TWmb2nHF$;QwPy|w#(5J~D^SqaM2;6U3hM35|&_Gp#p%_E-{3s@mip{_6lI*5{)K+wR2E}%)4q~3;iOl)Ozj?7d8e`|M{l{jVk-S4987C--rV{xUa7Ca9J1u<^?fEXlk<KF<^r{}od;mxb6N7_#fGw+>K#ganR~u7%2S|&7gxNLq4jnij|K^8zj{ntw(jjoZ*ufDbZ7h8rl@T@?As6vE2f=|C(to#Lj3I$Y730LaL_K;#XH?gray`AnSeL4?SjGRuhggC+vMwcQa7p1AO>3LW+$zfs1-ryWsdzO?|Ej-S9BEVg$Tf#9EumRHuB$;PYtLmxf%iYv?Voo$R$ZR9v?0{+(kTDgLYfd{*G+pHPUp3)TBlLF^1|CPh_G1@RS(AM(L5xUBZ*a{sCZNjygmy(<%=<#$LTj&QXpjOT4~aO%16z)3mG_e#B2?Il`-@t!&Yr&)<~kR?@Ew&P62cE9QwmY;Td`~)%_+xJlTReg!KwI4C{z*PTCMYr-02^!=$?3V?qpuv%*vY$*AUozEb1rKtS)oRGvXoDF0*AHegT`5jOzs<D*;2r8TsshRX}q)Y`Q+#2AHM#>1~YHKN>M->vWt7S2V7`NfH~kP>+~delY8<3BlH2SlM11gS5-4~oIPV<>SrIU1%Kg$U4twy)CdN)^=8z0bG**xIfEPFXNJ41_?BGl(}$5$(d#M=2$Cp3NlDi(y~PsCq3pc+^2d+g3e+@wcCR0wQxb)3^<?PY}jPmSqBuXHZ}$$$%LfF+HNtAiltCY~O;I>%=;zlym+`NE?7-tg15vbGniOfnR6!(C;A&kcMm6#{W6SU?64$KoX5@SY+M!tK^ysu&&*!Fe8l!09%YL16PlebxQMtfN&*O8ZVn$8)FFW)_ccsCUzhYkC&mU0TPOY)x*ceC|Vwt&gLB-b+6FdMbG5nj=wcl%1|&&1?XGS9AzR}*gzf#5=7XhI0d?9(K#&I&nDC_*?IKP@Bw7Y5kCRhL#_yXTPG<e9fhTj%n}F9zbiMba>Ac6`sw~Q0EE;Vd(`OXrm&l@30+@r(n35EFqSH{orGQg2FY(>&FqwZAZtG8r=@!<nTha!Z7r+sokp0N^dpH~Gq3MMBe2DaAV#!Hm>F{+?d(clEp&ktN5J1GLaAvnPo#Fw=dsLQ!Wq^N)Z`kirCZy^TM`~FZ$`Ll^)n}X*7wMCyRD_~7r<=cMK}hR|NSs_W%9~3`FNu{F=#UIjfB~qH4P<yuZ@_~T(O{gLtC{aj*ih3`~XqX$uWVi=N0<qCfSPGID|tCA?4>qjal{LB}oN}8*41DuG1PJ3#C*Y=rp6x0U1m2T&BSmqd0D~yLMln<%v?lm<JzoxM2RB+z3Keo>ofo**Q1^1s<QGz^C&F<WDR2dy(DV`A!{a1LbQHFL{$QW$<uEkfRUbBzInPhpv~Xi>@I~sX!4;2ZEy$@Pbc@))G|YwULU%OPxDPI;&*H#`miuE4)R=7xy<C1$NiJ1fX2{mvR&Pv1x9_^udK`)Aq_bQ#J*rg5HH*545|ix3SDLP6Q6cHcz}Trh_#~aB`MwH_PFte|;H+Mn<}#G^zRd#*GbOD`HTOSziKybwkc8uy(pl*Seg#$Zl%-O#1K|2JtYS%{K(qFru~V;gnl4apml)!IiP@#@MGA14{?Yw0sMQ@Hv#UWVK#y0w>!rwsEocy`k3H6Hd6IoB)L46HvV>VFDuiIGr*VXR~}@B!PicX<59mMIhwq!?J^fGUDC<+ie^m7;ymmFP0Z+MuY>PaD|7vOw0-{o&#!jz|;oTYXbt_1O*?X_+7vaRZnD{fW6(Dn$r9UZ@m!3^onEY{KW07H-S`w+b0Lx+Cr}cgBV}IbvrNwPXu6#B=BC<5}lDB70Umczx~RJ3F|_|D0dkF3)?O@Wjk(fbK4Jvz_AV<mRY%x*p!I33^8G>!ZF!j6t^(tlrJKaPN&Y0qNmX9*JL4(Z7Nt4?(0mH)E%-DK=Yv1pV1|!)-ec=u;Hm99G1|HpxQ7}xP=R-PKLS+t}Z9uoYcCuv{XVj4A~alxm4-vLym&26jA5C#)CHR?zGBFqF3DPH=E1CVyY3U9b2#KXpGjzU^+%h@B{_yW<Y6Q-~orYc;Sot5i6N+)^tRcu1pj2qXuxyN<8(<EBWB{>X)yj6rC1h3BO#0eouw_*|^8VOFLDh`w6R1#RVr?UVf;B5XSf2l{XOD<`Pz6YQK2L!j=KXK-WF;g*-^55(2)LV7L9*@EovJqsQ#Yb7XBYP4nc?bV*v{@)T|oR7XnF3AE~w4=}Q+N;tP2I%?yrcam$5#`(fmFf~g&*ve!U^5umEhPJkLo0f@@fY@A{j4jR&UYr$j4CjDOn2U-&7_@6gIEPZbTz?V)opn+fqw!l9(<w?|iCEFzt`XzHu4s9BgvU+=Nh-2LOyGh?t)%D-+F>A;o^JZyFBZ<jG=n#`9WDGRO7bfrnpKce(~Srfv`q9Rvhmq-3?~Z(&gC8i+goG*XsQ>l2m}JKf1n1beO~MUoHMd%#b_{u+V@dXh~PgxR?h);;BBLrGTIX*f0-k`X3>(0G-_2urDRQU<^CM_pA6m%wnHj_>(a7C1+qLkLd?zBAPnf(wdHXzC!gUSox;EC2OgbDt28;S*OjV(@&Z_DF9u!$m1Ok--Sr?}g#}eb?-3p<c;%#Khick6#kB>S;j2{?<4U^;u*%fQqf1?Nmufc=^r}G9zl`5B8XNXns-C4<b)FKq3_lGliR5Clo0$8si2{@B9`rs)9&%C@OaTQTq5e$BV9<Bv37kLAV}W*f271b`vjsdw-9cYMjDJt$wQalns4gKwBf{uFu4Y+?loX2YRJgKJL(1~(0h?K}cE}=c1KOyDX~a*S{OFc3sCo0_ybA9};I$C@OoGX{pM7GMMQ$+x4I*o)=fIZMlPwNr^9Y~}(-&NxyP09-G(<m9=I@2J_lf?#27{wvgR3A9wMyed2Q0dWfMXwH{d*a<_YVE>70Fe)^-A4q1ZL1k(Aw4zqXZ#D)`m6qV=~N-8%zcFn@G4s)*6;7D2;+bHYM%n{R_~916v?C0j&|R5!VH6VC#_aj4cagAOKhE**$`O#tmG}xgK#}*F?o$cS@O&MJ|5R`f2h`Z{5LNyhroz&ZymF2cnc_LC6TSFaMiwJ>#=vMz-8JmlE)q5v)>sN65}=+FK{FS&d3QT!d^HsHg-`bvsZ%j=0ongLAU}8~Q7xm+xK*ZPAF3iEJ%Ea~k-4s0v9Vd_wt|tnfV1DN<!koxP!`8juP#Qlr;He?8qx+MK0kt7SJdU}Sb6*5GZakTix8sYRkrwX2HtVOF{(d!OE)ZkfZO8dKDH!!Cg*ueA;DaY^{;2eEqWP0u`6q2$CDoRh>O>pN8Qu{szH$sB1MMyckFv+V&kpCw744ZwO5cJUJ}l!Ogac}MER`pWJqaJ2wP(l>ER;v~3!+LYN1GT-#ptlDthl$Ls~=ZG!^Vmj>!yCrLttm7l$IuY%+=WDV>s8MMz$izMFsOCz-S_jcB!YcL4l1r3a$J)Brwt{%(#18q-nTU&O=P3g3D!ENSP;+#R0VB2#!=!nshshQCp_s45Nd3@53?U)}<XphjK9b4T(UcZm`8CGUCydjSN)e0OSeTFn4<t@WQf$li(fN<XW$)ir@NSkl{0Zp6hhPiQ7xDa0;h^&qi^Kh{PrsACZ1hn$4)MP?G?9Z|Zz9Ki7wVgU1A*WlKFyn}ulq7mdZ?EtT(Evi!UE7As@^L?agc-ux1IPcSHc7lY5THdVUwl<xKN%xH3_CWszTFt6_R+nxo>`!-g(4<rB2^V<PE>9Le$SytLfDxbC7!(W>=tOS8HFu@ZhE3&=tPVC_EI1349+V{?{*P6iUsKD|r2rsDozfqD9$F%!K1^s!k1*e(`bIa6NcZEHtD`5;)ggl<kt8_uof<t-}`AVg>n7KC)aCB;o9U4n~F&s34pfC>UqU(JUgGAXxCa1-8w`ET=D(U~&dCnDZDs(&U@SAfkhQlc+%6{A&DzW|)^c@sb~nU`5u9jnCZ7@kqHL^75vB|1CoHhY~FurZi=fr55zGL0w_p9n@WGro6P=!?Tji!|ojklp8|7+iefZC>FS2SkoKE?AMROEPNpH<DP|g6-4%oX9PQDS61m)8;{4?vvG;R#a80lrRlX&5yUJ{>U3BK={BQ^i7`R`XFO=X;-X6SgD3}kPmZ*6w&xZhO`<eZq9O^U!n!K0@TT9{`IUuc$?`_7wvJOaB?pfDpt=bpT*;kY>}GPt>x7+hc0DA;c<V`QyAra&@b+su>W~UPOo!K;BwkFpAVK8CT5YPF2IYhP;FT-OXu3^}l9LFpqK8IS<}$(<<3I>TjLH&q&(da%&`lBCE^k$o6!jM<2*G-(C$UgJWlJ}3gbhxPCQJLkN!h24u%D_bquL?*ajQgnC(Vyq{E?_mckkCHN|?pMu?Q?;Gg7mv{1p<SLli6!fem~1WU~Co?)20S4axJ-#EK7W!a^o7#>E`0%enS3Oj*((hN*{pzN4hE6*n&6?|i1QOte5#xkAw<h=)Bb{FQ}O=X+yW5Cs#=sa_%`Nkp4}72xy4H}G6vff?_C;Ox`^#t<ynbJdPQpuDi0+H#UtSDe1x%d{OSV%mL6dykDUbUYCBig9miS6x@oHbg)q8Yq35Ff1IPxg5msghs>d6A;c8>49IOhlUfQNMhV+O|FvcLq8AA;`PYjvDtvW2f)M7!xvyZYGqfPtEKkEfy3dTq(ygO(m$3?dVIs3!yed^g2P6pN4Yu$IQl5?aB`3Q!Bvw_2J@ckoOz<7Z#Bptoq-ffDTGOkKPdH;&)>Gd>AvOs4mSTGLa;=T+=Jiow2tOZYy@A%>*knA-ssEr^yEUcMj3F(EG6N{B2i6&naao%;2?f*2lU)k!>}(EG%ts}elyB`OAfwyiO;K?5luKF!{+DXFT)J@O-XV)wjANE&p<Rfo!iOIwt&6s26X%!rloAOXM+4ypb$8$mqLSZZ@e&=Z08@KfH3szod}LB1f<(XN%;u+^)@fu!0yW}+>iF?R?c}>d$^9R+0U`?=8@)wS?SPfvy*!1(bdxGs9BkwwSd(b694y^`?tTh-i~9a8KjjM(^0#pQ&1Y#{ZO_XrB5dsw9KrT!az~;tastY^!y<HkQF$n3?`L>AFnVTHdL(yAV0QE>C8y?2nFqa=9AW;j@8=uuv<`S+1CwshoH!5E7k`3i9m7?Jkb6oug()WzXDR@W2I3}6zgo*&*znuoeq|;=xr)1#NAG_&z-@<$oA$P(&7d*O+0;0yaT!Uh|LI>a(zdDp;E|EU;2nIGu?C^H!Yto(a+ftPVs8Zbe}Cmgu_=@_)<EdIw><Z`S-@1Db>XUT*dYdHSl9(fCv;be4EfG*8N95SS3qOaJmL59YAQI4#uJL?vC!p9L}4;w8QGlYzJSSt$4=bWwjw|58_l2vw<IOEHtxplNS6|UE>goyIu-y*XSuUPEf|1r_YwI`uu2dn~nNK8*;yfF2=!L(*#`L9p?%i_9Be@i0y)$p@I@^99Oc&?=1^y?Tp{%C^8ICtG|+R5wQe|YkLqvNOtHTGUIl_4i`avIBUF<xpf1~A{bq1=N8#3n}$qW#9gggC9VOuASuVR$WRW3iGR+bHocFL>Sg?JP1d7q=YSH#Iy;~u?W>C3jf9dadO}n2jwxSoDU+N{*=%<|#q1R6PW{B+DS+DZPnj3P0T`)RyW>+G4L<G))Q~0o>?ou6T<B;5ZO+Z;PT*a>hLV2MSfG}B3P+a|<?ihpMG7_ssz~9oI!njUw~Ufdzbvpw(&C;Kn&qqoq$AlGB|3;*4HbwD)vVALx>_~n9%z_mnTU!Dmjrhd9!s_`4Q!?i$fZOKk4f$zb%_ni7Yg;5xD&M&pGhVdQM)O<aP7LnZE(CT6G_vPp)oF#ofbew`La@rz+I8(*&CmmrLDhDn(ri*4sAx*icVm3KD}&-ybkK99ol)bp|#^11pGO=yzH4$hD=^l6gn%mA!fL@YvJP@YQhAF(E%UK>B~7WFz`mJdBbYfw(HH61P18xm^YuEX(3Gjs*JjH?z=e%DWh0L5xna6G`21xH}Uvd(Yv6)&=@}K8eIA}noB%ASkC|&;bRq&1ow2=BJtXsuS*7aA6G|>_#;WSdw#*tsV^`5Z9q%;-t?<Blq_YEO3wTd_miZV(?A(K(1UjPol>FqDk?}{lq)kw+pT~A!T6FT&6O(D$-FwwdWISYOGSpSPeI9?-I49*zwAC|?keCDn>tK*h9=T5dE#wr^=W35-ITwWaxhv-7c;^_05)^WequaQv2%IbfDA;-%j{?!5*uMUO>?6`ypkede|Vs#EH?$jP0EVBO-VqzX3EGdDk~|&gZaeZ#HU>OH{ip(N%aCcoXQG(?3e4(!FM83ZWb%k`F{uZ2qgn;)rVXFl;m(sWSkh2(%oza$er6f4^|(60M5U<`#-?qBlYF%RWq!4KYM5!X%b6Q9KN}2YL)#&^x*dTMo(b)rmKE-X_;ATLdtPs(y53Xzo51PhvIrfeIE{T-%(cx3uJDP{?y!1Q(1`zRk)CyM%u?m7a`W*h!Uum#{#I~U<|@#G+>rr75of#3&kQ=LIPx`nR%8WbOaDKK-dw(W}pi2Wdl;uVJjPomU0NX+1+QPP!$DD?bD*IW19H*uQe30)0V0Wxv?*Ah%GT|cS%^LMCrsbMrJj{aWkUYXV^-YktnWgIv99O=)x78?@lE`%|gwxm_Uu;{sYX?J^Z9n-(&6kL!t$UZ7`u;Fz;+6I3BJ_m3hYhwtU}^`{7vz4*mWA)NaptHI%s1DRsvOn@o8wn7TbfJK-yCg=YHF&ewcy*+wfua<#!9^hN^);jIO<=t%4tkEDLh*+Zp=eaan(v@xLxm59TrZ8A=<wdvWmCBfei(2xw9<#qT(A{y@46ZbC36~L)fqLrZvIgD;R$K$V3x&R?c((QPn6|9q$>g7~Q@b`(Zyn;1Q6F!2~B%1_Se<Z8xtfu4!$np!^18i|TxomLlZ4(>>K)6o6KSP4ImxQ$+tn<QveA56kOf8%dEQo;T0CT6JVp;{QWaTRR%SiSMaNc%Ar$v8R+{V$r0(0YvV?mk(00_hA$0iEu-*wQUjb5sf57yH#Ylg`sP?;4s=(?3RwFmkNTdrQN7+GO<Uh4JzljCIBJ9tKKmeOWoOd-;~e>lYzn`S6stDR-#VHNu&N4(!1A5!EU>_OGPtdK7F=QXwn($Wr}-Uq3i5qH&OZJO^Sb?;!N_Flh&Ir)9A{wfJlfkw>%tmirD8TW$bSFQx%VS`)m06F0JcQ!C_DQ$Td-7n=0feSOUZP}87HsSI1ext}%cv+ZaP4ZPFp$o3)xnD2gZ=n3Z8!lKxa8w-lLtVU@F^*%i_3(xAU}RO`9Xj<Eh*n;Q)EJUKQe*dUgivD4_%?`FMtEA?cT>vdGEWX{4Ab;HPZS_x{Wg{C)oFk=1*0Gx6B8IKxtK$$O}@@<uD4@`$N*(-PUpgcinpsREXY2UBcHnyiWv9e+PUn3PSU~5j8tqYh=THLvZGc`aAZnGX6`gO_0iemIEZF^Jsw#ucXEKcFEB^__<FT%3fJR(Yr|_U3Cy<jokGgZn6&!+7SB4a%o*W8`dr*Sg#X8y1o9$9sc2IS7k=7!5X=x!z=19GyD18(iJz360PqqOl=MZ5BN%R*Kv1Qbj>XAw7G#gOiMGAzdUl4qk6{&>A}cMz5sqR$3$&=hpGH)GzrW`u7ppf3+dl=npaDDN4ET8ell(EI`CtoTay=w-l7Uv0bwz5>unMg+qEjq)@lSJqDjX+%5=saO!I5fYXim22SWb`W5u^H)h|zQ^nNzyGIviz3@yH$GoOuYeMD=C>EeYnhz8P25DlnnI>Ht^v#uZ|0KNA-{*s}mrMnso-*9n@8@N{_d^meve!y+xl*#k-AUS5XOAoQJp+Pu$NQq9y=caX37tGAbgqugWR3{?flBTvQEl%mR`Ed_?`7#g)z1n#1TvnQToxdXS;h}^*SSQr&J)y(=OPgEk5TDj$Vqeh|3-UnFX`ZiXj7nsW<eswE!?50Gb>_J-^%JmRi67+b}a4}*MK>hlsmd0AhJAweeCJ4l*g1|_FLg0BEvP}`>z;SiE4DMZm%D0G-?XVcI`oSj_hZ-)q+e1Sf^oarpbUwcDvB^p8@(l&;FbTxUO$iWK>Y9uJvBUZ^bZyIuRF0^ly$&RP$Q-?iDA3FyL+Mb25%~GUrly1uL7h2YxlATz9By4b)CdY_5!jtBc<+a-IZ(WfJhS-Fof3LsDhXSqAmiFSojyWQUp@REX$E(|y{0l2>ylb$G<2-dYx|q#GGqUi?4>tnFAQ8onl}<5t<#q|!D*E`2%Ellbw{er;<|t$G!l?Gd)9$`0>o5q_HN->_cpaqb)XZ62h{=MT5LjnC$PM+5wCB@@6Fd{!u1Lr<x>U7i9kUvEjfxQ9@i>RsB8r*Cd*1Gu#3?PL}XAS{uuPQb~-lt>eGu}Dtv?+7(FfL_fmRzM?Fd8lb?O_ft&TIZZ0-wn!M8FZObKZRjY<?j?)MvDxqaJDOsYE=|qR6yeynbc<Lul$v>%?$h$({+l^-+#-_n(mE1I2D{pcBl|-Cb@dbd=P8NAh!9x*%a7{_O!UAwP5rB!K!qF}x8oy-E<2^4;sJ4Ie6oPrCy@j%iB`M9ZHw>kQF!t1l)F0Y7$0a5z>%wWB84t5#qzKlqt;|M5OLy|wrTA{%Ru?M1O{f?1O>16@P@%5WeFX$+9GTB`dCusHyaI?)6bnaYHdbWcQ2|$ylMbR~j=Sd~2c&DoeF>7eTFw<x<AMo|`kRrZ0(uu#?2XCNfQ~Xvz{bT-7^}Y{_Mo#9`l9{}*@+E?#Z0}og5B)ca3%ULWTf&c`6p8~ILN}Bu;QN!r1@XXD8AMsCMG@$fWM{%0<w6q&iDc#CbB$qHX(Ec{~q?J8b#yAv)K>`k}rGG%kh#qs-?p<2BPwMso$X?I?$Iy+dsm;x!MKfr6pNp<m0>a@#i-qT<x{{7A=J?u{&qbzg8AfcvZMVO7+yhrUr!WNNem<sg8;tfPjA_(wx#-iwOa_pKK6ZrL%Zxw)jx7dxNHO{@bB&2&*#x1kKPv98V2b8oGv6xbcwu@^=O(IW@i`x2M&PQzqI`xZ|@ykr-PS=^XX1TB_-c$8Th%|K|^vZ790s%|a9t=F%x}E2DvU1c{O77yQ*;L4}2STqo2~Am2I!C$`&RDdx60S$-t}eVuZbfqz(H2L<Z>7aqvw5HK-A;&~dJ6T0CmLLouIcCpe0u2$Yw45-mnje>R0?XsmFteU6!D*Xv;0mCWIaw5qE7g$Ymmn$A$B|}XjWYAPD!$=xkiN`0aUkxeh7-V(wbnq2D`fQX!15ovE9`7IcBFpOt-Knr+BEP77tDG$rXNz_!*aWKso$r@m#g!HDXmNpGwYh*;<*Nh6t45jm+NM|2l=IS>qnkc8h9nV+v_YDl3|#8n9$SW}65e9AtWIUi@E-vDMA!4~8)=&$<7<k$uZ*-SRv;m<1Z>L4m@pYgTbi#+fDK-eo2Dr14})CyoT7Ql&mRq9^qxoZjk1Cc0>1^i;epnFP!O<1RD9)#N;e`gMVj%k#%&un<wISQ-lYoCKyS&g1{xp+V#R?KwDV%VCu25KG@@!&HAa-bmqG+_?<0ppgs?}tRi}J*GRK1c$#&<YqQ)Evg>O^ZPr9@qA}QaCbK{(oOc-n>)cELlCyzSYf_nhW8?L>@Q02Sse-JD?--JhroNwUw;7COlPgME~ny)C;jDO9VNj5&V;9#HDJQ=Uc<IE+SRG@FGiLG6{pq_VMVxkSMc%Q+ejy20tpoJZB+kNsgMN=6_4f+5-3h}WdBUrD0rwb4v?Z%>@HJUbk2|%-#7<=I!T{H^_z?RTX%a>e*Y5Nv%zGVxDel-^2*{n`Nj7@PsALI{sbTm=#O;J~#R^j01U^#<W?)@YJjw~ku&{!)mF`?Ai*oOCnL^sd1KS7e9$x=X=`7EDX`Fd0$hyi`{g;73Jd{K52>wX-&7W#5b1c7<Rv%qdbe?CutPz#(5rL`RPiw_~gPYD?e7^3Pj#058~m+X?T7n0UTXYM%%u3SxH{$EHkOA?C(b5sfSwz)`I#RLzCJi(UsY8de?P0T=2DS&F})FN3rkT?GW2A<qgDZ>3yT%iK;+VG)<fDpE!D>}?V(fAe-Cl8VNE7O!5`g_``h}8%Pp7{64t5HU}OwxZq!sFR^fvBvnmLcn5wF|PUFh)uJNqNM@AyU}-BGdc6J}pCCVPs=Ec3}WX?bvarNB)ZvIAzk9i1SQ5X&2zV!-d##{{#ejQByu?koQ0e(Sc%9xfs*{{^-g<CL1l4El_}V%)-&NA-sm$0%RE*-D!SmMv?R<M-0_m{AZGP$mOt!*L8$6IXx}JxL9B@A?nC^3$m8MWWcEwFD%b1k0AEiXj3U$t*o5t$B7I@^x$CPo*Dr-Ammm!Ge%3&G;*fZe%T16S!C&v>DHVxjQ4*c7TvfBLHGsPi%c##x<GPle$qXoA?}jP_Yp~oC?8_d`?<ykpLFP1M%SQbeZ;bzljzRj;sF0KLl{=>k7OK!I!ksJ@1nO_5y0V~t6+nLWO1T9Yk*<R{(E70GWo-~HC1P<Lh??LiC|$M^Rh`nyOBKz*$AbJ8S_lAmw6+bm(ID*)C%v-b7;0@4sf>;HXR9-YpodPjdd3guwAlYqRrX4!uJall}D^eV&=*DgKIn9?(UKe!VW`F#-_`WEDu|9q_(&=A?%h2d&uQ2Y!s3|>3MSIGNei(mBNb!|6KjF5T;xgF@!P)7kwOvX49YlQIW*}v^bZWKo<tau@P`_3SX#kOFE&<BB$Yqzu{yn@O4wh3nsMp7Bj9z`v!L~n5!&+>s1C`m(pC8bYvC+mk;lqd@>7~lsR|je$_U5WiXP1yhSR=&o$58348O@d)P8@UDFdV92!7h30A$Ad;|7T?S=;RmzmP@KTwd=-VIUF`aY9Ossf>jck(7}d{cyi6=@h_fk<1iLa<YAA-Y|oDw?9Evx07#T>$Jy#@Q(aq?VbG&7+RpS@0bYFe<$~EE;;Sug}3ShQ3K6Hi}7>fi|TXEGdu%YA78beV(>y9CdP#E32UFnHs=9$!HxE*lnjRT`q+~SE|WisXa>>i-l=1h(<uLJfuqN?3>!*O*KWu69*LvjZvy758_?>R=}0Dm$X355AaEOTIjM3Wrpv%_JZ$pCqcM(F)+b9^Opwk$Jy2kvdM2bY84~f?9n&n3I0a0?k|z|vN<-5evv1iamHUyan;dr8*v;i`%|$wY<WH`OC1ExnXzHHM&v^4Qk;g12U0i|-fGWv;mzgzq%O`0lt&kpZLE^nDx}TUIgnxE-^q_iJ`EHtq_=Q2ph8<{lR)&z;)QpJcqm^Bc!Fsq@P2~V2Jc4}U=YKvhp(O?4fM2Gk39ADPKhM>gyEx>Xj2;b*}!S?LBRr9J-%|s`4ZRith)|Ev#Mc*H&p^{8&iUHt{%t<pW$*J1T3Xi5zNSQ86R=heEr%C{AT@i(6ciqY3_*u?Dqn-ih4+DmVSnaN&N8VR0BqdR1rpC?qof!P&a@z5+@~8MSd8i!5V+@24-5fl22&loU0K`h58Yf-R?xl*?#Lgg&5RpMWTzP3wO434cJ*l)9%-V+6z%*!k&)c?^%%}|BKO1GQXDEf{ey`lVzV5v)M2V>H{~{0E^Y-NOq=wDcMJk^Q%8t=2b!eE*0CZ1Y5q&fbfVHwDoh3?9%$BVTKnrCkX?6%WVROVZ#Gn^<k3=j@C{=yxTFt4yV?BhM8KkXvM^ydWwMv+@jo%TxP+zpwlY9c*cgMa$q*4FTkP<n@Qm=EH3Cp;AghJ#Rm|pd+xT-zpEpH{E7~`^`ZRxPDfvkn9-^17+-VV+(zNb=D2Vx`Ru8ME84ii{H|}{zzqQU|MdqArS1jxWdkk0k0(i#Dy_b{y)w-#{sctaHmz|AHyE-|uyf!K1%SJY1oB8L9bs$xkcW_0`ZE|2n}kKbVZ1ZZC-aN)USR}nQkrgjA_BBg97*a4nSzUO3tPOxf&(+3v;kx&QQB#4o7Ra_ys8dmvuI-P;r!b0hp7TLjK>H7BZNq0&Vpk!=`S795z*F>2sF<NWGhnJ<wQ0Qtukhtcijg?x2Q2~2Gk_aHQI#NEFEUM6U;-1M^9Es0o(MTNc%+OAA95Ie-HGS?;#dg>SUix=5xfJ)!dO?=MH%2P%uC6XAUqyQ9zm<oEP{-V+mLPL=SIgu@Y$<2*i+6iU{L88Cl6>Qs|e|<C#XtUMx~O_hreKN=l@OJB0VuiJ1s2v7dUDa!}&kWlkY#*V+NcYx$ERu?j&UuA`ubi;cXC_9S^alnPR<S2>UY*%JV_5Wp51JLQ1dZLgbQyxWdI>)AC>;+9j0<}+qWneljn=A&ZKB;^0-|A#YH98PP-c;*_i@hr#);^Bym*HP%iwKwBfii$tgg5Wumr+}&9H+rpoK-kK`JQ9oa_lPI@QNf&ke)CbDWWfz<y=#Z_@E=aFngEs3+Ch+1X}eImu%_d%R0QKGgNMQ|e32SHw+Y9HVqVnNBorREX{6P@68=gt;{k(`7fcD~cl?p(=v>JpYXG@)d?SdGB!LJ#f*eETJ{a%D{Q4%C`3NYol@9LLmulXlR-#)_D8>Zk9L#%pv&;(%BBmvOO8~?gkUwPK@_d;U)7E2AEt5>EBEK=N;+1Ar+k0Q%#lW^>jew`hilg)Dx5S6HB1ypJD0mw=2OGXF%Rf@(FhPjZRGfa3Ayu*Q>eudquZ7b)aX8T=ehwgiy?&nF-Nr$)8~o>_1d<Mv{Oi4tbQTQPMg>duRJ1v3M#l?RMI?~_h+*i1kZ)CCxxE&Tg*j0JSg~icyf-d&W4HmV!y)iilUDh>#qzzxpOB|sdT4a=4h5OwBv9p9I+x54J%py++LR8tL0AIyZgD7e)rvd|=51$iEk!lX+jJpF;>^CXl9MW#23kX781lEEXVBEu0)Kf6Cx!OeQ_$~hv4A5HINzpN%}prjg4QPVGYGW(^wx+WK@4-*rDLRPgG>9`;GKytG&v?@u(LMYZhl)Y?TCx>T+8%<^01s(y{?(CEK;i&)<;tu&ZZ74%l~lZ7qFT$bs7`S<nX!GwOjfUBM4n7$jA3}w<|)&N~eDxZ3FP@3xow{A589Y^qBT;#W$SsQxsfP54Ao8Jkd52<hwzJupCBTDC%_0g)o&+z7HMFPlF@#L|T_w>As?yBZ(Nt<P5-Y;K)$!Bo4%iZ>ORqHFP#P1kFKDiBb`4bLaba0fw~nO`JHNn|p>k_|osx@7kP-)#RRMKwzus0Usr#JkmE3sv#oJkp}nN$CMXN7g`QDAYAvp-M+3#SVFMyLjj;~8(JDasU-Ms2H@bh>bdczNRGT24QS|gnGKt@F>&!gEoP4#fkc#}TL0!J@X1~vVfv?;!(-<Xr&?)7cX+6w^x=tpBQ&`Zqiv*Ac))==DEr-A9JjwMKJA7<91pz|J0ceeCqfvX)n&<sb@;}>vR{;iav;S?leu)}q=5Q8!i1Zm9O*p=p-<YcanRay%2)`1%n2tyvq&e7EjEqd5XILEwxv7DU2xp3^pP6MBY>qX5j6TIR2#Y$B4;3m9J`<Jp6W)(AO3c7WfmO%`tf?i@g&9{l*^MCQrDR%qlh(1$R;>beUk(QON7@ows4s<LlgmO7$X=e$Y7xmPh)aC$I+?YCZNS%B&Yi(YIlMX^Uh!3_JKPmj7O|ar%(Pb*gi_tp#?;IkM9GIS|Q}GK~04LLOe{jkGi9+g#LE;mFAxf1?vnahsj*%3X{rKJi5S@{O`O3JTa{{hit(_*&EQsO=3d#stYjoHahRcPZy?N7l-b3A^9!ubPA+ii+ieZqe8tiOUudF`PJxDyGpf8$--2e+;&)FX&qr5p2zZ&szv;rkx9)PZ|tF;$KyDm==TN<eGmE;09;=YAUtz~LmOBCNe;E$GHG`AxY`v2V{DZW>N%nhu&VWwO|vo_%sX{mRZ<&T9?7u+^ZAFUBUvS4Hi?07ccRo<ykNth?1bZ8Rk#*hx@RqPvF8d{CD+^269p!gKFWC}*S(T-0D&BFH_PHrgJpA<S~G(!6m!!J|4tscjm}L=8_9r*sr-S%Q;JZ>?X-M9YQv?>HI2M@hqS)ZWty^EjF7q%3++g#yUzH?2n=?RwbexYwLEoK3Ej;srVn6xxj<^>1r<{u6=u`L{s?+}Ktjik4g+c7ciM)F=^S@&{3{p7S5kX%HNl}I1y9T)$$1K^WlE&@L<bq}mE>$}NX@B}RoN5?a_9XedgRzr?z!z#Wh?4eGDk%2-D}&t6$VQX5Hx<AGzYVJ{-0SC`y==g{zM<>qKb07z{0RxVJ9V|u;;knHj<2;`miN6Zo76A;F($whov;|21n45d+NJ^S1TkZf~_D<sdw?Ff6W8e>IYe;jbO~^*c=NI%yzn?#cFNK(-yi5{3&)0n<Yd_Yuc#<%Oom|s9S;=F?4EP>IcPTQCKQdZewS|l8Z`mxKX<M;<lzS;q<>S;hKrvqt(4FJvKLp+EH0Nyojc1>7Kk)EouD`js9&(W3S^m83k`%({b;zeeCrL7xS;$G_@N*32Zx{DJcucyho0+kW@ly+1O#1`dLF#E{RMIbRhk3kx^s85a9Trln}oI%#n|#Hle@Qp*vq*@j6>di+qF@J!|D*N<g7UgJwBLJ2JZnR%eRrQ4XxN$$}PIIsB?QlpJIY1<-F>Rz%c4aLNKg+OWGEGRCDe<$A#6?bO7h?LyxY&V)4K=uNZ40E%gT7~1V*skTE(+641?2ogdPm`R^7W$-t}gSLKefG2HR6uvQGP$1~P%-=}i9y;JccHQWW)|J|B58=ulZZXg{k<0p1A80lORx5|ZM9BqHWuO+T2eV%t46n;3cxCE59?<gE3W+jg+{qb8=%A7Q@b(;CoD%73Sf)nU(k%@?GZx!nEC$rDW+z<yaG7Pg-jGkW$kvz2@RNLC5MY^N&_qY9CBUX$I3bafKwhK-i}RX>S1ttJf)<2uYK911dwuUu$8?k;|G4~_1UKLrNv(taqmG~rCCI@&jVf+n4NYCa1{?wmzeE^9<<g4`z{3#23V2|MkbEASWE<j!-P!`{XXu*MC1es0m1GGkaUyEqNTCB2jZ#*gkTfIbCs5SrU<fS_c*8ZUgupkr@@m{`OtMZJ%3Mw5t*8KrqA=RGQMd?w#PiC@_6=@PI8IDDt=akDusM1sxm!f&O7e)B#U?GM1EUakV9Qk{f9S8B2y1TP(G$_*DBW>Ag=@4kOlyW}I#6!Ed$f!e(j+AET2-!Gx3+AE;Ff3gFf@vCS_djZZ!cm@RSlQvq|w<#=6>bfhGm>Buhtp8?~Y76@Qwk%M*X`0)OH`1K_%QHj=G~+HK@TqC6pw2!LHf4@1+A>yqF^!cqcIIPF$>d*=tN)&%BBr<PB6l*U>@R1;eMoGE7KFhG-*E*|J^I2SW@l&aQ=6uaMR$-zzTOCoTAAp+O105kOg%hK`n}8xLavyK{r`r~J)iHc_h{3*gk|ycRz8%Q{JYwg2$t{z|`A{*w<0Qt!qc!R8&mWF`%zr|HZ@R;E}(I%u+055yyoGojngURGgcUQFW^f3*V26`VadX6V*7%}^`HOIVJK)}{cbL`#{xP)mrCJ&i^D2jAx=m1@NwR4S7QZ2wR%Z$xjX1*CNq9AJV1RmSXC&Yz=}p<o$0x3@u704^_y#o<Z6Xi<=$!+bpBjJ7g0<5AXBngYTzITi`Ra;h>@DaHR#&AaDq5RzgUp=g&Ai=D}uZBo6=DMN?0at%gAPb)L&*T_4Pt5yFY$x@L*(juGMN@q|^$ZC6s)jq_?kBnq3>A)e0b-f^@hJh)KgZV6R$Y`(7%?Gs#DJU#>5kmx|jGzesxVb+2{RkIRQJP`k+hn}15yC!k7$#cDnad%LMiy||20eQeJHe;kEL4?mJ~-O%-%aJMF`^$r7}{i*iM0pL{$8!`(z((RRg5)g!7T6t+HXQ#X^QrKIYN$!C-{5=!1>I(0*)n+NZFClT<8OM=bQjZQlz8l{PO`w2DMqp6b5D0Y{RUG{PL}i3cdp6Wgi^s2YWUm#NyjT>a4erjc6?GE^yM%e$2;6)(gcFMs0PhkXli-0hExRl+&M=!u|a@K!n7&=1J#Q7^cVMxQV0M01(jHN2(YnFI0mR;BzFg&PF5?*AaHiN#&|A&1Wev38x{G@-`~$;I8;0`jEt~ja=xp3Zo6n$CtU^8eYbp4i&P!)~b}vYEu-<p$gS6v^L@rwc=K^nVJWA-x7thEgK=f&iI=Zpz0b~Hw0K4Bh&tajnOEHJ3MZXfk!<Qb__D+&&0F|CNoI$_#t)|iGRq5z&_IBHXz9h&O#Zg20@LOU3S%5WVdUcw9vNz!40EhusDkL5N#JMJnV~Cb0R;zt6SL3k;HaN9Eooty)ZBB|9U-RP(fDTqG~EE5CD+C&s;53R!ac)21@4v&A=w%$SjGjf-22PBINDc97CMs+VZb$+GC<)?h18`()K${-U5>*?xlX?;rC7;l{{A{E?yScVhg;<xk#sC?J*!otU2>f*YTJ=m0L8ihMHf_TV8$Ht36aE9+qa9ZUPwLAQe{F6eLXj{luhDzN~8irfH6C_Z*b7mF|2mppzL>bqa^WXGU@3Tx68FXzu{M%D;H$JQz^OJ#Zj>oA&;aOhctDy++9w=z%!hzvrg~6KDCQPyS7+qd@>C!Ec(6h#ez>>ne$P0LWNU#`<bOl!yU`w5ec$y{|)D$l0@XtFTSy5?li#&<dZ3;xMQf%F6m4nQ^ZQKyS*Epfy}WXpewRn&Y)%&1$jK>bTW+*r5e@BQm)VVCT!SF--8GnwM1Epk@C?8HM1~aopoEGsRt+!iHyO9gyRq<$1zJ!nJOJ2yBReil0edct_}76!Myg92b+PV`0Z-qC376z|Md<##d$mY1h-vBl}A{!V?azq(RjBK<7AP--s!#3QQjr{Ne1$+PS88#+u;GxlzRlI@41noxR|0&~S<t!g@Z93Qe`@N^IExWK3*qDR+V^mB3C?CKy#0I>DHdC!Ejk;@E)=Vb=y4{pcE+fVL<0a1mRCx1ZRfq1N)40}BNPQ*|gPrCcp2+6|SiO?dk#IT`Y>4I*bz{r+i-j!QexqgSWuO>ju2iTWqkl>3zg2%^1aHj%d-QiNutzl-w|6E0+34SVC2GijH~S)Kg-voAzRi0pO*V64*qOomFHCm<MaHWKPCUnz<&A2SAhCZ$0<CJx1E?qN5u0n<4y++s2Jo=y*S!qDS35eT{roWgw@A^;h&N^S;(GXe_0Bq2E<Ye*dc3=j|uK!EK}sewB5PY)uDIK!e>e%255eQ!WbOKawqUzJj(lv0ZPa;LrhS&<q5s4Fl55dsJT;Q<jDDOMb+T$YHbazG2j=UH%|zyLvG1b9|Pj0>RV%Ia>gNI*zySy)(DR25YPlp2jnOi+}lAcoa}AhxO`L$uL@2N1;Nnq;@8MbV&0s2h2Rt`!yvhgFqIT&=SLU2q%^xmtTrNRl!>&*OPGcw=-tDj3J>WqN$y-K~2T8lEX0;2>J<sUyZmq-d`{fdxH6Xo+v+OwfXGvK@i&#*D<OgGmr<@K+!4vG8;(F>bD^%GFr8;seDfIi5b&gN?Kx36OE+lT}78G{luvBWj*ZO`aA@7>q-*bSx7jsROOGph$$OYG^DpL>kM((b0#aq0K>SATd&*Dt2-)bn?Mys>{Rs#tCr(<49Cc0viPo;H-weZGCy$D&$kx9t5(#`u@3OpMAL_{MzaID6_l^w)VCui9Ub!O?@F;c6RDKf?Dq8ew}jj$F7$(hE*vFbF_HR{nk>Zd2$lBZ(-8~9p$}gQ6P|~53>7p{Qj+GwvjgL7*xp{L>RjdpS5pgPFJ61iz9L)+@2xRv<~twNe$L}u7>%hl`pw9s3Xh(6!|yU1{p65WPDuwqh93oQ<PJZ)ozON*A7|#?E9rolRxeV=|xC>QI;G(vpRn`;JI&?)r`W;#n;_^2lK6ds>@6v5EoJC%$8w6x|8nXx#xbmOc0I-;sNoRO%Fzj07a<yqntiNbrHvpUH=8D&8zKlpZW3h*x!5S<<F%%_SGI4=&Naak20*lRw7d3_+8!iLw}W={-(L<ah6O)w2Oh6SgYAQWwLilO!N$qkbu0b-Es$={Wn);Qr_MCh+=}Q$%&MclMwnTh0Usq3D=J)BjY8eg!4dRBZp(LXmH4!=W)K?B9H<X{)5dA6RfqI9BeNKpas_QXH)x0vasl1zkwW>%|l|F_(->+T?o&5mgio3&*{p>lzo<ZBOLlxDLO!`wO!`g)LjykX!S!2G8bv|C;3UpXi5Dr3F1i^y5=LPX(YWYdvNp-5jkb?*JFhjzg#X7&T`!6esgv{4u_)v(Ow84ZYSzmjO^R>b=30aTl|rgIMc~rk`Wh3DkBY0RzySu^w=qr!9)oTaaGe**Zbx>v?}$fP&nxG*s>C#;oQ_pd(5y%u;ll8+m=!FCAELB<LRq!Vq_K+Cz7*}3P}cwfi8n7rGz|@16C0&Ll+Dd1__ClsIIJPtIe*lR+h>)K-9((Vg1EF_#o**U!<+Y2oGplN;o|lIU5}vr!f0H$>BqHPjjUE?m-Mye7p-!K{BGO5Z;PrF1PK7g2Y4t1Ch`3EU2n@9|s6B9xf{b0tp!*h_C6In3y6W4J2(IOG8bXd>|4P6Oz;=A>3dFSP3zU<V{Sa!fWw76tOjmNjDQkZk8l1DIo*y7xKTR3Xy?C#VYj(&)>G3|2AD;Giz?ALY??we%$akcWn^RCjItp3kH}-8VwAHOaPVLt2(&ud4u2MefpEPL+7m?nLwKJGJTfq)}cuEy?1P>v)3e)e%e!dyFW8Xf)3qU3uba<IOs_=<=oC+uFN)jW6fOcx%avQPm@$p(ICvPSdCj5I592-oIT<Gf}Sw@<+4+{Ie-7VyxuG2^Jf0gC#uk>ppl&~DIjS%Z0zv~_Z<|WNa&0$)pKf9k(0@C3;~M1F>o_5bQJxzP!e&G$i6Z2uTDW;_Dj<KYRnoT-AucIq6_IQi@SCs>87&8-K1`s>N=ctcVlg~s?xpxh0U##^A2S0AMdHuka>dcr^U-bsQK!V<>B;BK@n|BulG4kSM3P}LT+E)34e2n<qWeEWinFpgFp&J6E5_GkEe#pFN%QpSvpZwmguzwo5IE|t=>(3N!|Ki&>;>oGtRU&rw=LbHH_9PW!mcqvrUyL)NECVWrhsIQOZx(b!AWsVZ=cgqSSg#ilhmm-E)uIeYtzx<7C&CwV8uV`evo*094}5c#wDAJ%J7TWk@7SasCIP+JuTso^$xFy$_$=wd>bhhQg`>3I;&DHPl~w*vg&@-Q|NWz5Bp{n$Lkjf_z|15=0IXG&+kTrje#9Lt8F1#AtbVm|!i&xKQCvWb(Syl#tv|X*J9SM<K?A2Fy};aAA00Ho3`2KA6pvYgwvQSs-aus`MrX#^dfu{29GduJvF!ctOl`^E52P3AxF~A_oLL)Ul=(rABiI46R2q$N?Lx7nV-vH5Q@LC}}oN!&nd0wk1r3WdmUj$O@W}psFfo6s!k>@npvBIM`K;7-Of?No81!R1C~&`e=?gq4OT}fq~S)rZ&(bh5!cbHIfHFDkfTc9$19BY(X)oa>=o^#7=&U?vP_zXh_WhfGZFz8XizcC^l#`3u5Gw8jACf=>m9<qA4gg8_VWFuC9dtS~qWUzhmlBGok8gslhAJ?x)(8lC)B~9j4N9`%)8LXK&|V6g!-xR+oaR&Ye<r8McMlyIJ1N7&?6@B33p@(C3?a%5~=d{P3|=2)k`mpH-(ug}1UxS(#0i2&hc@?q}bYcNI=KNm#AS+y1)SBiOeR0zbbq=Nfw!6@S6B0UCH#qb95{gQ4m>Y8ZkqPKa@V1CatK%Cqffx}X39o<u@ir>sw%JM**Gfd}VZ_}s&%{Z+gd9MuK|g;;3~lSxCA!jy#(NAb7g?uf)C6RNE<?5B=f`)l9y(F^2IWr=Vw)w1n=`miyE+<f0-`tBNoz`S0d3KE5VRrms!z^HV$8OGay9<x9IARZLT<k4_2lthUr?mnae36;x`#luJ?CQe}yvWz4M6c`zR0fYbm2mn@gxdLYK)3i9l3l4Uxb~wNeuVqrM^#wQbsTiJKZpBbk&f~87_u`fC1l*skmPO+EA9yE+?l@V9pHHt1h$agUgbK2yd;1lXtVb2y#ynEYuGBKUyYGkWkp;$FV}T+fD+Hf~EhXB5%ni>9BWI?y>3HD0lbo&T-s9x}Chi*1>MZw;n&S`+5aFBKMdT?^ZRtNfRNuI?*2iN-FSoXqhQoxNcbvxmi>}{XbeBdv+Ws_{4kLN^<N{%SPCa%M!vG6#b5zmq#VtyYO$WzqmS;c;8klDT8J$RL@AaRjQ{&Uq^owvemsAC$&FY++{dQ$OtpeFkxN&$813G|YT9%fuE42K_6`Y@4%Ktz(iH~4?A3e)ur;VbYhCh?BLG?lC9oT}Za(*zy7wdzdzRr&PrfS<nKllkw@|OzfAV#B&5POFl+CoLXg^ESjqYSIQWi5+yWPv&@Fj_@hNj8vkKB^0n?a3`hFhLEjM`}gnGE(qglonxvlW^*#es%<AHZ=+Or{k(k+R*^x0Aq>>s0J|tO}`s$|091<DzhAkKw*UX1e`Y&GPYQdxH^Mu@;a*DxvH8;n}Z~5B3LL;QM2%>-I&vqNEHMo5;U%HFma-gd41Y^qm<M@vyIKCWcBi`J-hiM38Pd2J?^+)wE|{t7kF_T15<|A4-CtAGEjp8RM=7K!;2**&z$)bT^toTHTwPx5Gx;{U!M_bGrUq-HqZN(8wD}`Fn|0TzF#Ad1F#5zz)gH^?mVykLv`980+H<Jm24C<;ogNqZ6wE9F>p%iW0z+rQtF6eZu_?*7EdbU_f!62BH0;xDK<VGrEPB|p(G=4@CJy;A9S5mI{?*qHRn7a8)Yo@c)gx+A+Y4eJ$aw_EPeN>H|SMI@xLCa$Ry=}EUYk(K7@5fDGbcvirKbHYujEXZ9}(d*?2a~8fCLcw`W51yymt&KiR&0%NFQ~<M#Buyn;p?56ki@ND!-0Ywr><g05QR>?ymbS&u}Fsd6DYx}Sf*T^Qp~uE6RkSjlTOs;FOvJ<Tb3IH!{{BOF2@84BOoDO`hL1tdwEZK+~{&;-zKuJ)d?f5@26VAr=Xcj2MOM1%WZk$oo@=LOkhv8v!KU1K*n?U=y?r|{rZS5Pdk$M23|%M>Vk)fE-eOCW!Hx3y){wtCzh622(tL|8Fk+Kh7|Z{N|9{%Yb$j*@S-(um^69W-TfGoLO1318>Y@f9;Lv6M+nXx(QN41Ww9P)av&#FjZ3eB6bAPkB&3;0amfB_go6L|tCWtxi8`Ua{)I(x8}qe_M3^=v`+K#dNG%6=r0w1TnzlPtc;O>0S#YOfN4T9rO}mTGc{pvCdoYTODJJGU7A&wfkNqz;YE6W@q$rfAZ<df?+lyb%6E+{z*Azum^4{;1$A@R>S~eMpJ1FH!s81vc`6psJD^#3=zqS^5J^MnN8eM&a7lEW7@>C#$a{>O4MrM1G!D`N>TU3pE?UW#C{lIy6-yWhb{2JIo8#u#IfZsc^i{#12dvogwsm{1`JvEu08nm@j(~%Ut?!+PwXiGY&VfM+8|}pL?b$2+QOy8u@Yup6@2ZbJti9UHE0#GN!#VD?F&T0ZiR*`x82t?2!X@Y?lr&fW;u2UmiVByI$r*A%o66CBQIwic`{(wEx)9_up4-+kgfwd>740$*1a>nNLM*N6=h=p20bp<4pE3C4Ve<m&<N?6E3?%adRbr5<Rf?vS_Um#988-VMFSWTu>znWJoavkyDNCtEA6$k@Q^SxGf@}KNPXV)jzA-T@TnM{Q%%S^IEg$!;$`P0{sz7u|8I&6c6c_@o(R}0JlR88*oS)WnH)+a;yu4ufm0V&V|cZlv;eN?jCXrVb2+*x%;)MK2f0<Y+ay`qR2yLf3oR$`As5JZb>z*XXA@A_e4t6VX!1_)rdSOP@&g&Vw82lHoIxq>Ms6LcpHG1BnRa^GufZREW%1Ka6(`uT3?0RGV^iyAae?gZ6Ob`m|5?)hlV&tt1~1NzAN7>&o<UPIj4NxU@C<Q%;27w22lL)XHIO1BB9MuT^`4c_HWj|Y1kuy$GL#ck<z`?5gD@l@y36`<)%Jeyty7BCU5xTmT1ZGT4>BZv^j1>b6w6lxw044hlM;SU-`09tJJ<Z*&@i-~*{`HEqrZ`0sQ-7;yQH$TMi!S39-tyoj<UpZu2#2-KDNH5qOFOS*EBK<UG-`-J|_f5Pnj{I(R9D<-7f@v!Y!VU$dIH?V%HHM>W)8(<|;~}$yoj<IEwk~kYTF(bb=bhq)%Wxr?54DHg%z@X_GDwaKA7(f`xF_>X|EgEc_G&5;)%@(Xv2LPD8JVff!BjSIuy%&hFfiq?GI=6IJ|`qopKQt}Z+ge>A7oGN3tV7pPc=TmI|rn6DzB>C*OQU<NBT@L^un?G&TG^pXb~*Dhn<_qbsgXjU7uv2a+XiS(zYuR$!+X=SVPfodWjMe;<Aij(`c1-36u-pI-2eD>BJQWm-89+act2MnNs1x<tIsCg4P`X92P1WdPrrQLI^c;69W`KdOeO&Us--dZ$EP_;j@Y|I#g*q&-l+)cDL?B7rE`U7)Rno}y6Rc!gR%-Q0H)!K+RnKb&@5EDK3P5HHv@kUvzqlLtpp2yiaU{W?YA*ieokl+xBnaK?Zaqx+8egXT{0kmVNcSdhB!00pdeb#%$R8{1D$hKY_LVu6URT4V}1Qq@4Lw;rX(%Cb{Ly$cu*pgKN_e0Q`prt|-GkP+UJ0A9fd9~e|p%;~=Ff_;j=5=(EmY)<Ewl-S91DW+55)gHOgM~H#X%B}ZYuDr-_v)(>VtAf-bOyGjIyowZKpDtZ;!er;&fKYlr*@RG#O^`c7%UbQ{xe0c=<2s3m+iz$&kuwlm>o<QMn%E?=Zq~8X!YZ^qJvg~y3jk7#L!LG)~c|%p08zA0Gy~C*>|T0_~6j%)*D&7H(1*@ql>k`=?df2TL7?0!q(jN=dHT|pkm_rqk;fGiq9T%?zP?^B3($$JpN*rnrvmHO`@LCg~&-e!zjoWv4S<+v%2KOL?~XYdZAVXy8ebkh|voi?wsc1Aw&lM#8$^5pQQv*3viKE6nIx&P61cx5*mN(o-F793Hyvq_}@hR-+(w;;xo9I<l%5w7U9+i{u6<O#k^v}q_hasN(@nA!j9{8XP}dY&Vk`z8l4%xPib*pqN%2}v$~1Gus+!OXx_?lKWYj?2P46T#q~3b>bXj0kB#SF)o4>G<OJ(><*Y~zzfixUtn7S!9}^k$Yz~P0T)>y*gLT|i^huWtrA`Ixp}BO4eBvo)Glry9{lz?MBv~$tNXsR}U$LZ5%cgbZl7iAJRWJw*vVBis*nMhJp^{J)(GG{D9SvA+r2lkS6nVm&dtv&N2(a|IQUrYIYt|i0fdleIb~8-H!BCAIL&af)Z%Z2&#~`xF3Hj#RuZc4{8i)+%vu#mB`LwZYL2~e9?$jToVoEhhOy`E3R^Uv9&-v*efv5}RhSjn@$3GaNkUUFWRjVIN)`x8`6bgJ@FjeqQ$WD$`?^><jq<JduU}j74<(l37;Jp^&W+v9>wL>o9$;TW17dqlnzn1m!I_yJQM@3lDZ$B_2oehm)N_G3+&{v{G=|Q48hVu-)G*!5IE}nv)f)91yQkk=4p_ndv(iI{th>cyv-HivgggRhRRq{<ZkWZ!{!i^5cN>3=DQe(-wlZ;4JkQw4|*VO0JoHnRt<P#F93Sy}2%G11svYOn0fSGd~O{^$YY!M6=#L(|y3p`|3-pyTbjiiWe1*jhsnui$yg##mo8ExeBx@F20XsN$mMt)fCPW7zj*R|;&)aUEu{g|)X^TT`~me%?mizK$O`2iq&8l;S{eDArgFAKdS0m!XJ0-Qh({)4ys*O`zJwl$7Npo5Y|Vqe?4aqL|zR6nUxjR9R1JJ2ZZ5XDSb&0_4;wELP2!eCpy?h&8B8m42U!n*7K;f9!?<-HoJ6ovNHid2EMy8m>4lv#*qO7rjX`1~DWXgRVq05$spojW^WDnLe^;i?T9NTe6+{!LYA${%k14GA$QL3n=s8zx=`#gdu&O1Z-Bp0j3o$GZX;QQe0tP>{i@>E4Jz;d6@T8NoZt7z3%JN7Mh1Ks-NM;cqC^CIINbBOQ_M0o2lpUuufr!=WBw;}>&<^-t^Ig|b<hcBU~Mg6pJc!CXt>F}XFCFyr?<D?pP@lVHM^bOxd^u{cv-Co7E+JzUSDZ4T9(n&SZy9!D#Ll(|ZiJ&m8{=RT)qU2((pbiJ+gF%UAH9_}-h$D90(p9}Mu+Fsge=}aL%kWoFV8S}B7wh7>~Sqhm!Z9;2T-S5^&4c+7~oiAY6v1$ke>fX$%L@d(CU|~8Mxn;V=e~zit7_7DPs#UEDX&orA^k$#NaF24hZIl2j6f@%bg8v14dBwq$)EAz1p0^vJW7U=faKp2~1{c{0yJjmwx~KGSu4T4fuwu*Xa8jxT+oN{??EYuT?^EzabFL29uN)j!r3`kbB9)tGj~CA~-#!)7-SC0GNC`_w>}@gusD(&`NV?q%0b<*qi-_^46EVsa+Infe{3%FoT&QKLCDc4G8>FNN$|ySV?<9?&x*4ZGfNHcv^8lX;a7$(sge#0CINEP|#;itq5jEcw7lnd33VJ*r0+OT(Z;}Q6&gm>bfSC8i=LOc5e^uffR~w;E?tC_W07RplczeQH;&^PskyQ@488)@CKJB`Bpp%iaXx%=gw_?05HsyD8!1k(NrWUY`F=$lY&Lg6lLb_K@a*Erem=mxL$Jh?SG{>CMN3qc<4hq=htX_rvDe{<mPvXLNj{ZG{Bzg|*Gm^l<@3SIGd}#wC5*g5gwnI{&8}ft*V9q&eQ{Rc)v<=)UGPFk~6{DNa@k6^Ez%Slk?)|naH=b1zq-!o^%dryc3|=L-TB+GcEA&U8E7z{ElKCmzOcj&%GwQ_ss7hQlm2j?Wwq~}Oz9O^3vjlo&6f4K5n*tZ^L=)<0S($^7I2AdYyFB#J1DiOx$@qqV-4TM7mhPT|_ba!Tn_dOI$RLl9XYvb5`73u&MlGkQMWaWEK*W!7zs}JVvIUyQJx{cRHc6U}R5yk-E~5lrQ>2stDix<h-||sgIe11K^5(`TXV9lzfl$6>oUB&%iU6BtHbdRJexB=m(<KEOM?0LEXa}tX9uiN<Aj9bTAWWdm5SfyNokfG_o8ROq+qtm2VD{iT+n-j`pV3S?M>m;aiveKvD|_Pt@9UWI{oz_K+jEeo(im4VH&hlBHVxCyrt=7g&4kRYvj>vlHwd(?;01)8d%TB{dDcS_cowM_h~x_z(V;!Wx`$#Ca=rmg!BJFmfQ}SGad3yqL^+<W9)%}Ah2;EbDW!(jMUaA%J<aQdC|-aRpNBvvAnsg=u(^78uyVL}OQWb^kSJEP@#2uAq;gfv^duE33u(tna4RgLp-TWv%0%?XM6G{@CRY<nENR_}l!oR+ES^AF1r0Twt*JV_iFW-3pUgONyd2ueFv|0Ol2?=ZPGcC+Hal0Trco2DY-NnP&i==)l?XHpM7EInrq&S14ztek4;?B*s1%4%Ud<@>rQ(+BG^l==$>xOsB33||y%O(ZoRDoA@PW=<mn6TvWX&hSIw<*%!i#3bV?Tyr*_*+VHc~_}OFUYA9lDrfs=>F3bO!Zt0?`F8xONp2^i}}U0rG^^xIXd#l<}lk3Dc5YJ2^619@3Be&Dc0Cx#pnsnt*{*Ib#^hKndDQ>0xCAnY5%HK%6VK<o(m)EXUcFOfoldT0i6EcRbt+@+8vg#Q>?=K=L5Nr(3uYSeOPmR6Ghg&S~Jl=*VRjqI*mgl3}zOIJYVDm9H@e2&450AQSI)3xSq4hLSI88?T>1%2%8tJk%g`4F{N#67ulW^h46}G41eyrOC)WYt!`hKWl!|dzZ{8)z#O;oA_~Mog{MWR+p}vmg67TsdVsRLyM0l<JAj_0wXKOLz@a0O9_Uls~M9N$4y2zx%&;DSJ5Fa{JkuEj%R7JHw0Hz5bRE<Ugb42&fGf$Pzo=t(<P9!Kco#GbHB4AsNldKhM$-HCq`{aqsv!=rL$BSIg6Rka{MUBRCAw?7h$7vUCmHGRpsX($J3vNvMBO4%?>|;K!(O+xx3;*3b@+tmsBhP?$*=ybsE-^fM;Q}bMjC~ETy+zaRPGxjhmz<6T5qC8$b{6PDw>Y5N;YEc>!{_qzRH(@Qm!ih|GVIO9fOczcsd^k9K)=XVEUtWx_8+N9DtevXybMv!p$PWzr7<ZjHJb6Z&=g<+iChPDF+55Jdc{-+s2*t?Dv`4=}u$kp;e1oQ+I-&%xicb*!4&P+5kiUfOe@n7X@i=2o?}1`{x_K{S%j;B=m0R7xkC(((8X6$&Cmz2JZ1yU39eBynGmN*@@s=&_LSZAa8PHnkvGqPa7eB(~=+er`UA9Q^v2ep1wSwaG{#kQYq^iHe=#W11fn(R(==l9MP^PrZSgs!{@sw;Tk7#41r!!4snTh(O18!`zj8wk#KJfw&w+ggbXpk%8`2>v&TwKRa`7^0?6(^fyWCE?*`(!<w%~Tw4{iH;K1Z?AQXtLqJ$#lBkP?ly<z~22NlF<}&}|eL=}nroYb|q9J@eP97y&NA%y0M*)Ol-Ebu@T8(JRm}(WBY7Rno?5$l^?e0Xz05XIuzBGjcR`qHp_Wt<(nm-s`Z}sdbK+B_m2a5X}iyc2V!<3<U#ir0DiaV@;;C)&_x><@}$^^893SgaSl{Jy1s8}}4XT4SVGm2J~@v0;1lS;`*-d`hyabBBD5~tkfNg9D47C1L2VH(Y~TV{)F^uR3Mpz!C)Y!>htf+NgTpxx%|T38`6($q|fUx)AeX065gsImma^ZJ8r$!3-V<ah{8jj#7@0Z&DXZbVOrRC!dTcPxr}qzfbAigu1;MRk}%B%F;fm|IPI<NKg}2TvqZgDC37X3Hmq;!)kk8dulAy9*Vb`%4jLDlm4&qnixo@cs;^3Ea3Uxo9TdpUTk<4-!$VPe7JQ-0#`a9r)Ah8DVllIm1f^<!Ub8EhKhlr`!00RSiD$8D-7iVnGKn-;8trgE1&YO3G=4gx}vcDP5%aAexF3*Y{CoWxtuo4s9rTI&e=%(6P1LTXUDuAvhxo4`3b}&+hy>t@ND6Q(O4G<3w_~!Hdcv{iFUjmGjGi*6LVUSVX8|s41D^Lk=Za-hVCxvsEbXI-Uz53kOsX*ZAntOe<}G0~ceM+wci>zX$y{DpmMNV5NzbMZe2<{lCCdxK;8Myp_l$_RZ?hq+1s(XC^EHwJrhcq-DLhkWMie!&E98C%R=hM*0W~w40gJI@mJH0m5~OmxjTnmP<%TD-Hn|eHIWO7kSF<fpM{RLw$A5QN;U$<DXg?Mg}t6U~W#C1=&q@=aXyesYZ8|{n<Z^QezUjT4xn&YC*a&9YuZG?Hjz5J~6z36Ht!|qtcgk5UQ2E0HF^UQKSWvu(w&QG-Ajrw8K>aWsQw5*iaAq`Fa=H;(GrwJ`#mbG(KEaQ3Pi{ML7F3#lS7>X9HBfGW3jtCi{u(CAnxVw%=K-+ZD~sR0Pf__>c~YK3~7N`DD}axR+fO{RNDKR1-~0UOA1WYyE9#&)q>JAAM~!e<x1kVm67nLQ4Joy|82)%iMBB1KhO39?mSj&fO$WP%vK%F-}!Vd8oh3wZwJBKqyc)XCIo7!WgH0D&RatPwl}2CZ*j$)Mj(CJ@LZ@^o`ra+yY20pXx7C${^@Y$`HjjIAWJRaHm1rdyDm4L5ExOL3q=it^*a}8ps&u5M84T^i0f;>LUM^5+M{gm6GS=$zfAi(I>`h-la^N#+`-2ZKnUq69pUeByVBz<nBb$wF96f{_+#L;tyucf^z*@r#$X)=C`lsN^cNJ+O>r=|Ic<8B>+1SCPO-$>gumNC=j+izV9K5s25oT*@d88IcY<rIPrrdxzAQIJW?lc^^!--R=<OQz&}o0y1WixZCu{b3cZe?O)`A3R4NMUF~WO+@S0!OXeEgX4S7uAf7|+vV*bYAAA_*q*xsd;Hf~aXUv<zTs<<P*C%*z|tm-qMlVN6g?c%Q(rZW1l4F(@$(GjQ@IB%b`3o7S^@A5<E`#MbHSHtz=%%2No$*{reDzZNX@@n$(aX&-RN)sjM+D<_7>G2h0maC3ja)KbzIrl_vZ5G`Xu(OV+fP1`O1MGHUhk@7#w??;mBK_8s{ecG5)IN=Ut!^Ig=)_1D^X6&<&gttyw$=tjgC0H+7C9LSg0xL3=B2*0FiDzHJSfF>@DYDJnXdUG@cPu`^u+#epE)EDJ2hjU3g&miPojzI`+!O9j`-YTo!&B+>6NVL#x;qRm>-*-1>dB%?UNp~7{C>5>?82$#HG~9p3QbcDD|8F&aG(_w8yR?4#+dEEGWV;$jVkt^FPSZAlkOLviWm$SaBB{2ekV74^!vhvXZJUKhs#GYpmdhvzsw`0*H0yd1m(0Amo>-GAUxM+_aUgq;aZHQyYO0J+ZdeCbjWF&QP<OXVz%%!{etET!x%Lt@g~RsQAp$O2%o=GHWfKa_Z(<^IA&R)O9IrVh6&p^Mmx#qrnAfJFf{t+{}p?P~rY+Jo&lr*4By)cdZrK2-eDkLE+b0`s^YX7W0<e7O@y2jqFM7E53ey)n`y^t@oXsqYTfQ<8b?e5-PC=&HWO)1Oe4??lvj(xV7;GSw}6-%KT*;rlAXcS8A~zC;Jni-_uXQr-K!}no+x&7%|)Dw0r+q^;SDZ058<FHG@SSWY|3zptBFGD}q49`aa&LyJ0=n=CcGg9N{?<l#xP=%Po2$_7}dSfXn&RaK|NG%!tHXNHl`~3hp+jeVOsL#3~Ii;}xH^?<^0>2men>AFv2yRBx!HF`s{*dgBdt?gVb?YW-GnnnV0mThbxxj4FW`j|cEwf7<^%eL2tQrdtP9z#rN+;08}nOEL{~dULWe8PRQS5S|9!PqybgFY*yeMT2tlF#CqiczEy_<0-VQjgoPb(0&U|OG*e@Y)Fj4+NmCFFi6(A|3eUWrG3+P=v6t1G?AnNhVF*9$QW{%+^|-`CyeDc+P86~8!-cp*jHF>)0N$tg={-H$M2~~vyy)*Fni6E`sz>j*C*`uJTauN-C#3GlTEO{AK2b7?tmCRM>PWTNzhP98!@qNs%qVdJ)c>)1IvRy{`7eGh!VQJK3{>o*9m7PTf{Fbu0u=dldO3iRaBVoZ+KKOK|fkhE_#Jn!XNu_Ssk0cSUcj=hEdPOZ|qAdYkq--0)o@IPa|Cbz5y0avdGa2{D~`pOduPjwI{t^xYfU~XWzn6dZtYmeF<>G(ygsXV(;AoM3jJ&v&?B<dp*|4qk>a(yAUAj!1?mmoNBw4;C{5M6(<c<T0fcDZM4oidNpihr|eYv+52WNApAMZVTHcY9%md^nbofw-LCO5vj$E_PLciHLl`2zVOCl<_p;Oau`@1emE{O=UAF|Hm7xSPntg#?-71-10qAqch$f(x`36U-g|o{G*(<}Yw6*{khkL-gs|~~nDORehuI-w<PaPM$v&hS@GquIWa-cry-RdzaER5+JoqF5lcE%<7l7K{S3s64!##`Ejir7kSMR4{OI7>>wT*z$bVeq~QTXDevTwWRq2nN^^LXTgh(=<AWJJ=q@wor>jU+VORqlP#<P3*@|Y8DmP#JYs?a-gJNzTe?sKi#i~=i1H(TvPpq0@<!JWfN~*{+peCf^j9tW5~zQsPet|@>|UKN0A2q{W<j%d?eer1n3N`fflhrp|9XWgfJVrd+OVNv(6YaVKOp@U%}b$XweXysWsK3&v1hU&U%5Il)0Xi9W_QBbFv9Ep~@Vu5|x#&HJWej5}+p97j@TJvJ&2oH$<6%L{I{WM-&qqzrG%vIQ5#p+gPn(?lSuWhV%B7ZpN35SnQ}3#j6}t*hqLe9P8VBCK(FJ`6f8wGnO4GFz-!U^wLnrrX?HZESPkhF;Q&m;jC;&9Fz(uZzj&GWNG6mMWC=F#$-S#M&&G-HQmApYd0~k`bQZt|7c}AB#(5Yzm05u^5GQO0dQDizhRB>Z#u&ODGeOF-DO=s4UPj>PVfL(X2$_OI_pfL)V*gp`zMy8eUZ!8MpFUNG$54^rpW@Mj~Z?YD?12NQYnu$#ijznIPG~F2s?2?J0NH=7TU=5y#Bw8IY+=9b}fh6Ifz)R0)SUm?GEg13+)@Gtsa5mRVz6j*+g*)Sz<nV_S-y&Pn4xluXy<XLnzrfvy#11n4cW_XkxXQXbqDJMefN0NhySYGh8E=WeioZ<i$=D=v?E*td9dnqe(R$ojom`4IqQ#-pB~bLKm0OQQbHBo|+FyTiz;6;8h~xH$Nr1=hKP$mUYDy7`8yvSj5E6cwi15)$X$~oWvbiviN~x{Zk5)_C@EcXCaG_0g;*hgFnG=h3<QhJYS97?SLUhySzyCZG*+-Bt_qfItOQWQ5&v4+$}%%XdG@@3h>K&#M<5Mjja$JxSz`F5EO5uqSwM8+?&2~rvCj`?)J3<UQ%UlN>B8UBPHqvAgm`?cXmgKmaT~es9@#@Pl^rC>uzW6^nc|Tca<abV4S>mUiKgk&K)>d3F1HOWtBlkrC~@EGr2S=-}M6GS{LMQGzU$jY(auj`u-jY028n^?GqpyWA+0y#(8wYcC!>!Mt6dCs?-V!h?hQ_pbzAgPoAJdLT}e{=Q(}`;&mplOf;8IY3<fz;$m(g2x!bEXWa3c@5znY$<Qm#ub<Q5U}gh&;L{k1SJRK(R=cJT%9DRcJNTa9z^nm1B18oenuXg38@ANP5xMeeKvq|FuPIQ&wNb~*?id5Mg(2}mdLshr*8nhT0FB$LEmw>r$UPeTl<gZJtU5zNeYilp@)O+WgrVk9i;?f-mts8R{=C=Ni1DgS2}oV)QeS$!L0$z+AFpfS+9rUF>Z*Kc!e^STisRgeOvsfB?FkQ84xAd9dRAdPtF9^zh(V=$U)mLJH@)GAKKVW<kez6wqZ-!16fdMb&VB>@xBV9LK_b+0V-F)x0FE)~yIIw%!!B7s6q7}R(w{gtX06<*b@fon)LYM*%PqL{4(U=!KzuudEr@fvu>gpNS8eX9jjnl6##!6lOe#spR*tIsKwmG2x<oAf68s6nd{Fv<i?^R;a+SF-?J|&|0tD-n7CX^@;uYCqMN~>3S0I9<P-*eottRpl*$Lee=3;}MQiYly@g#t<nT$64yY0tNJ95J1Bfgb^RH0>f<}qVI^96X1?&8jn8d~EmXl$mFu^Ns?s`_vx!Z&Ojw9uMn=3(N<PIS%>vb10d<56#BgN+JrfsT`$O++3#ljj4rlRBQ2&72(cuM+Y`NkU~{qtZAX5)LJgMU&b6hLo<NFH$f8W<eeZt&QzJA%@J`&{k1IMSon#M%jf9SCb=&_I57kX&vpjoH;5PKgDlfP^G{5%=WqH+2KaPqxf#G?qlsX!Mq*J?9W_CTj9DeJ(1SE@Fopu&ivClMPTt?vexI@PUC+{Gd6y;^)KpUo-zWm7@@~QU@K5ncl{n|BU0GP`oO^>Lx13C1*cYVoY6F38#6vQT<-3bKzc1$AD^Iy;&(QX0Td^+ufkc&!)N6ajK4zcXjO;fLyr{zr0-pXM#)nRHWeAO)2oxAHY#~UZQcO+At42mzJhUHb%UO{ch9f`gLaem0{>>F_h&#3+YVk>mD0f%tZ&8(OjU3)m?8Zy#$pX;#SuMN(c>v0AFm86M+$iV)H%-N5rOw9%ScKIc3ky*{HmTJsGlNIW+eIsDOY$=PG6V)6^T`F8>-Tf);Yq?(XY5e{WKZ9`k*sU>~b%NK?5WwP^oNp^F#LKvI;N?acTjs{uQbg+_j8|8EDxbvtUNlXB^XV+zmj14d)B}SozxYb-nN)h$;(WT?l2tO47KzZj4{(+K@HU4+#ntsk%O6<=xzhvIQ0%gn97>=iq{R;m+nI>xIB6TOHS=)?wl6eKehkz!t+7ov2nZ^7!6{Hb@QjShpd(Jt1Gps`qcEVYiKmKGL^l6a>mO!g}9J1||JZ3pBu`NCkH@)XE<e3n`<FtRW-K2BMK${BhN)^(`|Y^%X}S^Ngqwkk1nnpvJd+e2u*``d5HK)v$2K1|Lp&{{wau6Sv}$2~5^Xtf3Yu1?r#SLt3`iys*2K1IW0UGvL$ExE0%5kd33=Y%IbJ?&6z#2mRv7PH1dQ2ml%PgfNyws^JH@feU&zZ!FBa4kb-qh9VUF+&7M$?s1G{BIz6}9BzBa_rLG*#-m1swVpHO*!ey^le74BXl{kTv7wDK%dpUFK(%rcX(_&KHehS`w5sZB;1K^-COD%`(L#;jI3h>`6RaKrHt2y%lMa`}3X`CnD*gZx&efR@z&l=Gj4oT6I-J*v&fG|?cH9tEtx&XRE5x9#seztu_{qq;_S`7_)*z>tLm+?ann*69&J&THcT{kzFkuYf+H3&64PsBK)tcL4h$DcVE$$R>hj^*yDd%-ez90qbt9|tu`U9*q0{upbTO5P8K_&<EQzvaN3tRGjt#DI(W5fMA$SnNK8fx@NyRsq+R5@Ln2nuv|H!>7CPKh#cbxf~WJGHl+cr@AzjPgn<cz2+RkW*$cVUu2ARjiDl)oKy2C9dj2)B&1u9obBcz2Op8o&GCUI<$pR7K2n>Q4N`o+2`qD^xVxK2BG0ehvOy$_OREe8iNK?1|Y7cAJU(^dK~?iJbvo0O(=$_gihDX3Vy=gn%|_abPL%&$P>hkB^u5vTyfQhZr`Ffh#+yhtp7YLw-(itk-LSVJ`0-qFib~2^2c?iq%2n&1@;Vz^@LO@tNk4{yZC-L-a72ASW@Iz;cj*Dfqu{d$F4+uhTf!H6CZAl04yz(!eG&3+0J8K>cSSut%~sqWKTl2udk)DG}-&kutDRI=r#R1+5)ZL#?Omy{VJX3w-HFFK5kiSXO_QFt>?u}E;ws0{EI^vV0H{!;SC|{2^ac75L(;_vS|OxFmy1*G0`8(d}xAeZ|8e0QL?f%jh5!Q&SCF^zsb3te<S>bFjxJHxfjQ!vxW^TIdV?I(hi*rRLVs&B6{>-0`UA~jm)l1D!YRY6X$h<YF4~jFMbuW*R6Ek%IBXX)$#>?jI`b0;8Gecg4|t*^L2U5>1!BI!3Zyy5`}Eb6P*M)(-m%sdxA<Jz=1cYLV5|k?xtX;rltJ?hPVWsIQnz?2K+8dItN$N?+lt)5ubW2`3)lfOe4oS0}tRFwsj-`=sVS1P&`>*Fpk71l8UD)<Bn-S;pOaAOHB;1k}RPgi3Erp`Pg+b$48z_#1R(arioN^VXVG97amB{q?T^y>!;OTENHTpF1lJL+8Tp*(7xwCXT5=!WVW?Fx5m+z1iU^SXOrO&g91`{)52TLbEXW_z^6<3V637oAv-1K$}vB#7No<|>uCDgc@hCxN!UfS3;)CYLcti`j=VC6#%gLT-MfG*_>Lk;$nF7D+b*$~c;EeG!QRHol#|}lK1r*3+~TCB+b4Sj7z6)>o9B#chX+IVT-mjBqiNTDT+D|!fjavh>&uXbqU27Y!wcEHz?wj|=Y8<zWQ;)21hp>CE`_UWFF%hSKT=Y0gl|XTrTCds0t#CS2T4?DAyPAt8kOQi8_EKvVo?uU;z*5{ZUGLS`IS`sEUemofy_sUU6D$nbiTKB2x_B(W3(8cK-snNwa^B1{zlu{yi%&5tpAvbyW&2yFd6t2+pi`>(XztE4x^>AL3@B<SfyzLVFHDT_5g4(4GIjQ*r*)`kw!Bp>^p*kC_&M-t}Mr`iM(n<8bV$C>VCt(ZgFDT-0no9R<Y%}<4iLj<)Z$X#u^AjJVcE?mB6HesSJ&fd{@TJ>_p+0dUE`hEW>X)TM#e>ZbP<&D*NT8db*bGs!>mHG;ym~yzej;3grf~8SYaQPtbP5Y^5c}XRr9!B|a!F=|yjI{(7^L9S4>rTryqFCbljMFPS9{)2SQ1u@N3ZNSX4>^>t_&o<v2Zyu|uVvUFp5BL32S;WZKwH_d%ID3I|P(N~@#roSA!h$aZiS>y67>qYF)i4NMPQIV)l@L;3NUcV-A5^aG{n*c1JbZ9>wH8dbLOpjGmwCs+uY~wNrv6iTSsztSvOeM%i;|7x=qTqMoOUhd5Y(ZA`7{+=9iOLH>NZ{~xs#d?Lj0tWr;<blpE$7wpK;ylw5`dgt`c>@{!o-2iQPdt9UgSm^!&w<LhaIY8z2Ha+zyTVFxW6=`;LNJGAE!YUC8<khGio54P?|Q~L&|lPpyG9o+@6W8N)d{~LI9@NBZR$7%X|c<wb2Lfq)<<)!fu+49FFCwfHka2zt9k6bQ9w1vGS1sIVkFVDg$?;D0?MEZMzf|ms1o>Mam}$XF-N`643wJ?A^YPQi=+^O~h*TfJo>0v?~IIeM4DRG5U|Bj%wbAx5u7Q^F0=iu15QbJ$JIeJnAYeW)MwJ07V19!}ZM4r0>UR>S~er_RUm;yPHP*DiLV|lb`+Ef~UU2ih{7z1oHlIDJUUu8S{JwLxUpDhJQCjj94EpN*O&6oH{IwCLM2JR?!@7RGbo|-adxQwi;z}_LUBcVBO+z+7T%ROGLsD_;@fk)X}$WYch2uqSs(Y8FjjJkzn5SjKxJx@Eot~?Iatn0tYwgEf;~S3vmroS{~S4C9o{Dpfpr*or!q^!z_lu(Wa1d$2X=`XzZLLj^IcNWgixD$F^4cWQLMLlXRHM#s&a(6v7;d3d>FA;TX;?`YukQN={au0Y39ux?s2n=#(r!6XfvfsVzN2Qg?E`jd6A;{H}@(zZ{c_1&FwYdLrk3j>wX+t(`tmCzl9+q>h;b3h`fHC?pr^s?=jG%??_5wR8XL#cFP$Z}ucnyl9}~APkZ&VPBx$i$)nv(x~+hufGUnKf7sR%bs~M!Ownj%+kVZNZcGzn@0z+sX{2T_1({eRzzn1D+pbq3VzR(eT#nltO6TLLc-*vWNi$-r9arwyHf9MMjfd!tS(FqPSE}MHMnaAmKAL5R<Qi$B->?zK9ySqsrj35za~m~H5PHSJdhurN~<ck#9=0O8!-lY<kNNqEj4{B0WA^?qv1n8r<n!IDA}M7L|~T;9x$-YgoDxpg1u@5e8G0g>w2lFz}HE$(VYi)b^QcPNBpA}XL4q<^hn$%FgVJUaNT{v;m;71es7sasgk|h{&d2^C(|bJp_A6Q{}nn)6BGYmjs)+J_rPl79MRTb9=dqO+qrudm3Su8?;b1Y7|ap9pAz)jxzXxWig-0%Buuz~a;n9O@SAlR2gNRIi;Am9SL>NNp@<UUwU*t}gRb?7J}nskFDRY~l?W@fRU3~pY)EmFBtWl<7L<TIjdwpqY7n&QMVv2zg@aRZLC5+rs&jUHbMM|EF!jXgqiuEwmP1`yoYdJGYk!(kGtb*Heqrj)R`5FYD<#a93A4G>IXVT8!L^Y%0RRbcY94*iq*9NjyosD0_Nxtn6acueGx@`Z;ZAoH-rF~0WGTXQYYozMXfD}Jyjvx0Xuy(Y<4ZsT=YvU7o$zg=tPQ!_xFIp&&d~7pIpGW@wUYRnpTnm42iPbna4|^lF#OUA6H`9cM=Pke(nQ}#82P>3GK@7JO(^T|FdymEbmaLt&2O|8RZebDNU|Bf`Uqq2>z!WwD1-zTN^(||$MCwbM70TtFFk(mI#!;-5?qz|NfXZUR6v{+;$le_p0?@Z%1(6~J%iBoIye~9_Dx$n<HcPUMGVSEMv!eYm{>j8_$sS;C{*05?A-d>L~XR0Vim8h4d$sp2kz%dMk1t*sC%M$2aVDHp7a}W88*m9Uf1yAqC1Ec))y9E6DJ3<-~@s6za*#aRqtR?1(2SB7?HJrME(qHY?b4SJ<C1(bxJu+=i?CD1SQu0l`g$NRZ7RY>&^K_vu=D@LlOA0aMghLlqCFlQ#Q|J!XI=ib#<*0#k!Im&-+^upF}2Gqe8*JT$K~yR9EBpo?Oi=5BiifSndG4`kRh5JeNEdpRnXplTJPdSa*303{TNyA3>%_gkYBxJJ6uXFCcX@qBgR;aK~83+`e3fHSqa+=dtV`Dm;3a4mh3|pLxGm)>ueAbK;N>`NkIeCXXzrtF<74jak)%{Q%^K_AI6+v?hb)^S0mSU)4kUg(tJq7uhKWmn3S}zAEC*aM&GT(Ca(k^LhV?nnI>aWFfI)8ZKjy@=r6MXrv&p?>^R8!F}?$Hs&K{^~vVInZI-pQm}>M;a%Q6XJC)hjAm<V@X<F0I}=*I0;LgnsQ61KD8SJmi)%meIby<l$quHcvjHFbYQaL0njW-=L!`Ry()lK07r-q8HEB7XMG&tnUTc!ULOoH7`d$I^Fr}u%HLdgfbN=}%`s2>TaQ1kTHOXJz!<SX1;z=v$+Ep&07mbvA8kta&2i%>(8Ax_+W}Xm2J=G`C={?q~3DKmWD5Qf0`ma>xie3;eEJ+z2XdH@s+J92~25`HLM$!)XddesQY>*U%p&q?rc@*nbyACt3zznR7h<B(>auE)}n+3%6!J$llwik#w5`b`@wf6JngVWnFkp5pY^GHxuYN)E)i<`yH$^(>_pZ)?LY_vzii|S&2NjK|^{Hr0KW^~n-R>C5psCe$AI>kS@g6MzNi}@0R3GJl#OmDt{0$IVx%<g&=hZ?3qW*L^;A-)Z#8=#ZMeD(D#GMH;8fVRC7T2+_+WhR^qXeTBpIr4vn599Mf-!ys^WRU}M#)9)bQ7X7>G09{Ctk7Jq^@l=nX^7e%1gngT0SV$8X2)_KxrPiU-20hiVQ+8e;qh?Oy#!6GS{gr6A6}rAOC5Ka;-C>6P_O3sFF3DO-BFwEk`@Dv36QCCIHfd~&ZM!vW+O}Out=@ilmtfDcGX||@?|7|W}wGfLw5`Kqy6Ny0%e)AEMCnFjO~^bn5k(SP`-2}f7Iw9_+d72?Q&-FqtpLwews>-*4cRuS2lVs@&wF&;_fz*U#B4>(WcQ{f(!GYk2%yTfpASwoKUqhgB$3W7!n{$5nQpc0atBSEvi&dO2`uSOG^xk2I9uVAwj-^#~fKEL+JbMh;3~kCU~KwFS1tQ9_tu8#X+lrDOGI`3*5zPd^u|{keFBGbdkcUpGoda)23+(5Ny|@ST(9#0s@b9t-%9w6yEE`d_i(<R@Dn!@6%M_ASU5Pd_tyvoj8(bT>lG(H|~33KIbmOA(u&Z5igI99p0MqCf~SG<Dq;Ug!^)L!l1lVRJSzw%4cFA<@U`z46}`C-x6UbV}3g9F2{>5+(6PmBi4Ii5P$KE)Q!+9fjY?b5l(j@y;ZV0V$!mA#!sUpvYi=<x(qmG4b5sD8f$fP>h!f`9uQ<Pq6sMlW9?NN$5HXBBUXlR!euFJ$!+`BFzb(fp5_vI(w*Smu=OND|B4Xd7px!<l2w!?J*(U|B05Q!eS~`;<yi%28NFahsH@m{v`9Ew<+svFS+Df#J_3RCIeNxJx9a04QU+DYh9{zQxK~p=NX&{fR>TcApBZQZ=YD%e*lbe?f1p(!EPYV$L)&LS%m?08R~02)J&)Y>LeedK?T$dc8fenaLxFJhnZb#~$L6)L&KWH{Q-biMA}`YE&)r-g^*!?>oh>(uk!&TwCZkyNDNxce0$(<yDC*ocBMkuPNfg~1pDq3xD`6n7=5wxQXptaLiS#DiQk=VL$mz%@v3b{$5ZFr)&_q%FkX5mUuj#1g#GiDL7GdSpQ!Y|fKL<P7-NtGYVY?-BRvN8Zm})^H1F~8bVSTeogifvGfF>M|WIOtsr++EY{p$1GW~cEjY*kSn&>mvgd)u^-eQ(86E!<?J#`7Swn1HkOkSU*o<~D^7nhMDAJS(~AT0;WKd~oBPARS>YX##B<*P6L3ZMX0tl@xA3!QdV3oyLd3zCnS^{Z509kzwey0ep~OY|pAvKlwfL|6x2u{r11mJW?j-v<(e^Fgr5`9;WJZw1jMj(wlp2!2V5cjZmiWw_@qf9xg>5btYa)$g95RNi{{8F^SgeB{sM73yrwysFG$-|5&auBRt(}gs1g9La+C(lpnk>j{(;_gt5#eL+xVleYa)^U>?e5l@vmRoKV^iOElp=X*c8wOH=@zCS+o;FuUO|;zq}@9l@RO9kxpm87S*=0ak*eyC2}f9Fzez-3jG^3a|vHDYI|6$~<boQ@iFa3$T}^pzJBy`Mwvbas<?I<=qJ%MHY2@pSjj{eGj92$4|anEk89T>Ub@?esu1G?W~%dOnQapUrsz54ld+9HB`1+B`5x!68?`XHQ>y?MD?kj1zq;cI~UbdKJ1#2aUf(B(Iw7zifXQ2HRsBmm^uauk%XL35iK}aV_u}U`zQ4NTgh|qC?WQOE(~sN{evyvB|Rxj#zb|>Vc+a1;6n?kR>DGDsE-QExqzpP>;h%V9#=gkK1o*1{3c*0{&ML0a<RsbP+u!-O~;CTXcI4zCaqAcCu!XU(VZ`KOZ-!!d185&AQ&(bn>=BXMh9<%UL>ZQ8}`rX_<=rDgP_7FyVx0AGvxJFv&}OY+gN}Q_qXMCLI>vULsRz-tr#@4m(-2)3PXPnP6VW11_4xZuZ}(V<(G<ZsnIWWezCB}LWpLil5Zek>!-aE0H&1w3vl&G59}@Tw`;@G!S(23pnsc`WM8TcbJCO*d1(KsqkYezx2w%81yG>%3i8RO+<J@T+qM9YUk)jdJhZeLPpt%aB}eZ_z<-9T<r7roV?$UD8|crbyN13PmqX)%E$;SpZv1Frt0S8B8zJ&!#xD;g@k$rjrU!24XbD)dgR4O^q(dqrjO0kHQc?zBc}`V(jxqtcVcJEx5Gk&Ukh!YrJ!<V`HYI#90fRf?QAF^{^d@SPo2fEh?7k71*9>S4KGu32yh@n|hcw=3dmYQvvM|G@=2JW`FQdyt91^IXa&7RBUBBocHNP!CW4(VCmmWsNn8+P{@)3(0AGrbS6jxtA>6Kp}!TFU!0%XiUBlZg*ax-?(0&MZ`C3!ws3WW~v;Ga)q-cBa!UKQ6K7S_7Ig_u`yC^(>X%PCg#MT9`;56b?eRCHTEu6iB}k0y#2<-C6dA}4FpQI>stQzK6D_3?=YRlfSe1vh7auIz5m+MV$+$OwFer4i*Ax-2(=FyYnR_sG$Trhl*afpGJpBPLgT93Fqr<?2;)KGS8eij1f~(sHLQWWYwqyM`J<lnGQic#Mc<`te{Up;af#2-JV&#JFMV7&g*4zFho?k6rnEQ$@QDcFdDK649m#M)r^u4G8cSfaMcb<8UfPlPXH^9#2K+sNda4B?zgDP|703vI67+b!)%SacY#YW2)Z8lBu+<GFPwN+Y^Kl&I~fUm@mpr^H1Fnp~%4**TsLQUMKPs^&w(=))}2UbcwQxx}l=H(Y%R1Gctl-e2Uul-%c0)s;&4nqO!lC8;c6m5}a082)Q!q0>e?)0K9}9!cD-;8@S&@)xuH)GNfTTLVwJ_R>C{uJym;t>+N`3W<V6TZ$W=F37iOM@%w5pZ4K<_@B@(JT56%yHT2cy5u*toLktEu`JrJ`N_U~QD_#Th1lnb2yF@ENpz9hxj*XjWisY{n{3Q2)LZrqNplvpZyC7(79?4ZbXsoF|t?(zrPWaoLJL}N;^x`pGxlz0Po3h+^m}tA48}Yr5ILfp7b&gS`P{b+WUug2oA`T!QQ$K04GkgM$?-a%I#HdmGbK=4R%V_UGNEII^*)Ztf!>*4Mphp|Y|AIAesa;Zb4`J|FmtGN`<V$0{DtDk33tVHBbSgv59tHBJ2Tq5l`5+C8k5XII(gos9CGhjBD|<s$0Q~>=Vnzw%8NL3+vkSUY#}DGUvMKDyfI5T8d^#&##-Cv4;>TjGIqB`Fd*p!8Rn)<U3*IB@%`%<zQCH}>C7V@4&np{$GBp>n9Vcvl{MZfRlXXcS28^0wtSlLoOHe~?`!>fZ1t2j(k0!tE#|DaY1pOi{a#>3CdAImt;=g8~!6lwPX)gF{0|8sCec%>Kgp89BiMUO+Yr&zf_Lhsj757GkP&K)nl@5pOEB4)g5dAfX@#idCH)XmGrV*YR3;9?Xve2C4!FP@w>K5`UbaT-JzHHJ^KuR(oX$6<tulyN8jS<vMJ)LIj4sy7K)_>e#nupvF`MAgFoNgxwNTl!zTJV{nENnpu@0jL9R%J?yc|taJj)26m(ZXRwRlyv(*H>u%yX?l4k*6-7AK-2Y!UUhwzLUKjI?)68AE5?)vZ24zRk58<Mlm6~_b{_k?J+;vK32_d6cmY@e0zbXB?FQLs0$Epr}(h&@g74Xe<=Mg*6f785(Xj)poi_5tu02!UT8h)lqBmD8O#YZ!s4i3hu%Jyvh=7kmOYF<qTnMo!0OQ|hlE11=0t|^V?7|NVARJT(+e?+5cmD|v<jihWQ#1AyF$uqh!?@4Knd~~p-4O81UqbvVoBavbPl#GefCAsz|tcZhE@-N9f9*=uqj(8jaT;+k`5TC9fVIEYb^oGIp%zajea5?33Z;e*9)2#9mIIRZsyAC72@Po0LZi@0@{^u8Y|##iXH<R3IGT`izA3btN&Xk@62Bd^(Wjm-u{+bLdXr-Mo`_v7$eaHhou3Z0h9p_J@r6DWjFrO;X5=00*`lvigu{IWSB+zPnJU0fEijtfnY?IBOxnQk-O_AOCyRspE)CmGPps)+jam@m(R`I)1!xu_8%S;59lX%2)*b~%L@o}f~C~tF~y=~nU|nN7T?h@jG_r(&_=%tNHe4%>LTk&{bdg}@jGs@yb710XfVS&XiaHKZ1^T*p=F1OIL@q8a+~rQ<)5svsKVds)<P3D(Gxwh?6HGbFSw~l6KORxUa7PN@eiOvp#U%%BtXEZHUoA)^Le~R{?i>tdVK3oGz|-|Ivx4NL@<%bv_V{`P+Y_8Q@S`O8Lf}d>V_46s<4Yl2}VQBvMlS0y;?zvJz7D>o>y;Hjb@Q%8B@rPMM`093Y1s7Qmdv_bjTNwrvUlHz*-+zt=0XbQYe&)>6&$YIOD`f4svshEFjO(e;2SLWJrmI%=aXN4hRaR{M_UEZd9FTtK-_k-zwjD|H!B`A|hr-G!hX2oJ<^pc7$qb;;~ES(jD=9!H__u%jYURMhTKr!x(h&ClT>q!lHnZ7gI4(8GuPQ%+I_5k#}^Z5;s``Y3vpZk;F!`sI%2^Nxi@IscAF~KY)q!bpMXEP>}jWxfy};nkpKNrAB1!QiLOLp`!OeY1DuUk8*St%X`|;#M5*fI%Ia<#GH^z6Si{VzLS-e<f?-1Jq2bJ6gyU#RZXg9h7R5eC;cod_T;UeIBiWcW0BTHbzj$8?YgcjcJ_chT=_UtVc7!&T7VI(8YEar9fzr`#F<Tu-$jnd|LpNF33OZ<H?t!`xOX3qHy>79b0zw>>$<LX>88$5@CvTHvT~-T@fFlcl!<Zy>Vaw*=-~uDP$*TlV>x1;vM21^M|y~C<>ESo?4qH{EotL4lcXdQat6r^**7a}cR5z#E8Wz-qN@hldT;dzNsB$6VVSMcLvy5$#Ar`z&N-*^5|Xk?g(AI(by4*$osF1-aMCBfOQjjLAy+X{T~&mts&O^y(Up<=M@|goQ~5}lh3P>y&7-1eB=oe?O3h%GkfZ6)aq7M`#Sp+Fw69xotu<>O89C@zJ`R<)Eki<M(7wGy#S<GGXJCLGa0Nt>0Y4DZ<vrgiJt-3Qg`zVTE|H?DG8WaC7=fa)*jT)ed|c(8N~pSY;&|=kfVpaN@pZvLrV?W?7a$Z3@)eK_q=7&njXEikxw^CKVvbS(1^e{KPFL^eWf<x@(eU-iI0~?z*mqiS60b{oOD@Z|)*7aZg?sji3^{`Qiybb_MG{QT*uG#C%pE~C((x_(cIm%#<1BNy$0CeKr5kP2T?VrM-JIc*j;6x~NCpCFlYycAC->aD<V=a|R2iEiJZMT{UjOUSn0Dh>&@flG4RSkOqEnktdw5Q-Qgof<E~WI8jU1vArB=qNMW{Aw<s&h@Q=%TbDTO43&W<zPZwMggnWAP^cEDtNwO2ZgQq!L2^LW-NJ&x`@4qd;qPG_RdbvapWSs?w;=-!pkUPyBMiOlTubji>~3oRbU&K_<7S5>sek?Ut6r_~oQf>Cpum5#MjL>+d^$rU8)g>2JDVh55qJ~cWhRj49E((&moKK!F_zk;f`&$7N<>C`8#?jh&oS5dSM?;}-rwn8bwd>t4KB)w;64wwjUzT?dj$;A}LLBP@7?Q+3jvJ7&>09^1d7Y0&)9|yA2orC()p8a1z-A7tw$LvUx)Ecc0Bqs#TQJ2{Tvn;zHI|@bAy88yI|2%r^Zt8LP7$lz~{aHzwQi#6jZ$6RP`6<09HuvLKI&QM0C9#{X)SJ5JM=u238#_XNvvK6z_|T6`ampeh2F)m<4d<r4K3#p?%lbAyn+zBdzP(D6BVDuJS`F=+S)enG-ie6`%EHukV_SyeCz|?+Iip!?>}I)AYHCgj6lHxrZLuuJ7uF?9W0%g)#8*zPHTpOX*C4xZIPrE#vCF0!s8U@~$V#uQXR@}Dt8M`?a)+Zi)0;vFn$;K9QUNx`rVcTum9g|iI2>8TMP$tbV*Pl}w%Ru-bS_=j#Nr3vgmH@yyG4iCjTt)QuxOuDyLCR(IgV_0c!!U)dj-nP`PqDoDTe$I6EXKnBogRJBotmR&L_HuUBJ=L4XLWGAduO!GmxgKX397zT_tttl%HH;YAjd+;xS2F2$;aAlo-mbl7JqQFaRJP5J}_#fjlA+_at{8biv0FO3y?|B*vgP46PWLv4jx@$Os653?K~x0JZo$x#gqrZOO?!+zSiWEVdaY>1};<&9|mduUMtTZ9S&*?99h^t^UNGd9m`T3b+xhCi)^jdvHBsos6V=DksPgrpXq~1wBIv0Z~WnEsB@Ro-v2g*_saND70t{3XnmLusRx)l&Sf$Bu5qzgz&bM$(%~83lnc`lxn!G<|eA+_>h)qd&BON`3tg3{my1SK;*HH7g2@9W*nHTRO&}qd>8%>cX8}_QYlh^S4}~=Uf~ItVtcQrOrAd6KY|ixHHHJln0mptYRQ9YFHq`!2O>g8pSGu<8_z6WN%0T5D5@^@03o+xJr@3J8JNfw2s6jZoq4zp$#UJ~xC2cD(ms(jo8KbN9-xHp-WqfGHYneLT^6tIN<IQ8GbM@Cnu}ZZb-siz1BoJutga-6XPx|eG?#c>CRT(A$w`>@$~^Y&Dp+5?%ll2Lxh4*hXx<Sf7fY4`I!z98$HN<{jKoS0LcvPf@DbjREp1;t++6Du8^sXSMMzQPv)lUM3kA)^eAIz_Y6{JGM{i(Jb@^?SyGgy*50ZG@kQSx{r-=#T?pJFpSr^Is1G~D%6?VsPlDetm)Sl^pX~0XqNzeN5p=<;2j$Tb_6MB0N#jqL(gl4uXD=X7C6<__dZul+Dr(`Cps?gWDvH_*|$Z0{!q_zA{1d0`t%y}-d$d7d?3$iV&%Gz!rDNw~I5&A}9z|G>)UEWxRz2mldcoAcMu6+{?J%Qj4eGInD&cP~7&2*XfC96g37W0<acDRfjp<DeUF<JbT6R%kq8SnAZ-IwX)h=?tNwP+ChXdlXIPVw0UrIQmLu`Jw#xD?U9bJnQzhHg!3k~?T!&_LywBsede2*)CH5j63SQqRVQIGLxsM5wdDrH02i@2j_n*F$ziG*rI~9Se0&;I{`y-KxHZi3=hcwE8a`Q2`vGs{Z8MS~EY91ci9uDn0cc?!`lNrtnJXFVhaU!UJm@6A(JplUxW3@%^bDVm@KtEM)zXN!_Y-VW?Ki$9Lih-{yLGoe)CtvIle`DS%Be%TOUhZ7|L_hTmP_RUGFgfhF5dL7@;nFL{)|0=if<ZkqV$RhChRhEtAKYBu`|Je}{OE&-9`G(1C57DLaql4X}4L_hMtqbpf?!Z*xkbP%8)Zy8U2Ud=N(9R;+}XcV|7)~ITp_EGyo_7ZXnJEBMW_uqn{iHWs-k8Y{h%n|`|?uX$r5-Pv%6`2d-Qa;&`Cy13#@&p<n;2bzbIr28>J0_8Pi00dohS!vEMy!u76m{`po2AkEdIs}T)!PBes-@wPjAoZ3=&TaJL~h({Zv`-5_QoDOGz49@u}v005dVsDr~ik>neBCBdFMPHgUJWolkvk96@-?rb1pcb+u-TP3L_*bJq~pXh^v;k!&h_g2$4jtY={*`@%ekAuW|pR$a=*9CH0}d%$u4|yapxI3CSe7l8Or=!5Ck>p&Mi5BBZ6;H5Pf1>K=woLWmpI5>SY@M*p%ABFqk;-yxHff(X|XWn-mpFnX@UXJah!8ke5*MHGC0RJc|*(8eDDSM_+QARM$$2QXdy2-bMCz=+;=VB2Sj8>w>y`Eosw9$-0>0NOxf!F4tf7a@k+m?$Zgn%4q6`OKh#Ggq%Q{2$0cSFA!>{E4|Wi(7W6SoABo?ojGcRyGgqM#50iQ(EiMzr@re5otN2Nmzr0@a|HdVT7zi>WsTXuF9Tq3uU~(m*OEp+9x|k1r$<ih=trYxX|sF)a7i9vL$G1!fGSZ8N`pXmQ!txvXhBXF0<k2uRucPQ@W#m10hhgQkGMy=tgxA2O2*w`iEydAX>oLpBWb}>h~kAHy*v+@x$N}rJSI&KV`2OE1s!CLmuMN&c1N6BS!B<p#{y?g$equ{F|ju??FK0Tz2x6rYRyS5cgYoZn$SzITpM-6&_6kEX2`7Lx+lT8eN|Nc+J=wgaN|5P(>~tBbv>&FpmKBFV~si8eoOK0Ue5S%7;eVo_V1UyuCRweqTVt20a2}0qGTUNFD=9UbEa^b8k}2L?cEfN@KlKLR8oSkT|ZD5I48E0HjS}+!zu^gHPP*);_%P7h>|`6a|2Rt}ITVn_hvIK&4$=$(Yk!(U1FP>u4K^(<0-C>=%3K{F@C5qQ2OEWBAAP@&l`Gs@(w>rqe3{Q@3Ly>HJ1opzQ7-?ZW3k05HAfC3j>(!J(S@ZZC}NOmruk|E1(EQmg+kBrE8fBP);wPf-i@m;h|KM@_^g#H2w#8-q2}Ks+5hVm)7aPrNOuaY*BZyVVaQ(XoSfJPZ?b<Ge`lj}bZ{n*B&jW(Ul6WPF0j-NTNA*OzpYLT|fbu9gx8<$)rS-0-Y=PrVvPxwzb(<eo~9NpHw}ZF<d@Kd!!U)FvozX;gAX|9^*qbzX5?;n3RyQ%pCrI-2(DQRl!dL~_2ua<Na$bZ~<@tFH&sN1<)NPw)~)kgZpzIg3~{D<(U82M(g_QvO8*saJ3Kq`%?T1-)^oCGZ?^klLzg0vQe_*&rvz0N=a17v4RrDiSLIik9ND301(uek|<*?5SeE`bP8Gc8EZat|su_Xt1Nia?zkpsubFYjns2@+=*|c8^{)s0QPprIW#{?LL+1q!Q{fps!MqUdi_WWxcM$?IHb#vSfCCFm3s(-D`*TYzxdb(;rk5La^Xt3wX=Sh)97r+QALRv_6mAfP7rNfx+%2bjCA+qR&=aKcu=g25U;hu0f;ccq^Z)qskv~e&b5Ltt@?vM%b}B*L!b}g<hn!@*usGfTF}z@e^VtVZnr&O&wv2|zP+GMIu<<JOky-mp@7dkbN_Yp!;6qlY^Ccyi!pjg!R9g^tO!yHTJeHXo*BuTked9C&(kI}VPyd0K%<Ce>}RL>#WeFJ-5_N(7eG1M_<TwEDnIE;7L^<d+;9xt?VAy<eyNyOb8HbRw~O_8y)$+4J}Za9@~iM6`c{&Op~U#fEjo6@4qqJcjXCxI9ikE>Dg&aqXlULpF$w8GGa=%hBx5>=`<)JQncaHY0^E}2Xjo*-{d^arFVDbRJ&BUQh#a{$C>#?o?<Jg8&^nFwrJ~zsj&xOuASYcv5Xn`oY65<e!cTRJ`Q75qoKj9Q4t13WCa8!nn!@80EINUisgk~N>m+b(^IeN~R6RpSc&u!N4$$3K<YBD}Q~%T^>O;5d5x3^L*bqEx&{%~}Eh!?nw&m<b7uQ-|BoJGqjUY=KeIf|j<v?h^xZAq^h_$NSA*YJa-a|-fZ{HPazV=CVFotn>gXu#y+bWRB7Wls^koP-!!&d20m_mn<!T~{9B^st_1B0s4c6yne(8i3BBGq~^B+?1Bxo`X@r%sPms*~;M_9;ZWRPXr|+CWQeTUH7S@pY<59gMoEg6?2cU(Z<D<pnnqiJ*FNqilP428oV9{XO?yY{&B6ziB4tqmdYekfJXmjD<)@4kXuVAM)1Wv0q3}R#gJ3j(-QqtRUcy1tL>A_VMa>@y2NNWA5p%vd~HDh61swb=(u~G?EsA=d|T_+TDx6Wny`s!HupnV!Dm@GgJr5b?p&RY8O7RTD8fAHsZTj+JF2+VS1sWH>{4B5ApcnvW#z3OX#W>HLg`TnZCZ1*uEOJo~4bxn%F+i++)VzJJR2)GJ>^Oy^x=@O-4EOo7vCEvlV%w7bs@DHGaTp+T->UT*KY(pg4n#(%n_-XeAfK#9P|Q0G&W)Ilw@Noag5?@A8QRXLQzzdKPJcM6&MOC?N8}X;ws^hY@{cnFG;LFaYM!$&rnl1f|s5-V{>dE-i-U*H|T6lo}A1Bn}}#T!`~`bTz~FSMn%Hv8ftert92wjRX<3>L0ICyTe(39^D9&jTrI(vVuLaY|~(?ypT*xBXDhqRB#$WD~3yi5oH<7(oy`BkUGM*JPMF?A3ZTM7<w*}C|Fmu%av*a)z$8g9=sB8nexGiVT#A7BPTip9gi0hU0Gb(Y<A3wK4={)szZUIa}u0`jio!w+?i4ZQmK2H50tb)?9;|+6ev)yWp0=N!c=X%%^SAtn}#=R3iTjvEgl~J_n58F@&{|>&txKWviE<bAP~#5X@l5+Y(ZR_?$hQW+@W^Wj3boJK<u{M#F||vk-JY_QG^BbFFHFXyV|<t;8D+<OU3=^HF_($DP|;4JxVvpH;YC&tY`1G|E<!^%^TfesYsyi3J$mL1^Z|ZwoG9g2z?cc2|Tw8{MV00K2#>Z3I`>_iJjP8{J_)rMq!5TN1*E~;93NG0|2OoqoWcqs}Dtodai$r*bjKL`OXE7J-GrpuEZhgh&N-JvElmGBd!ftg{0?9d&PqLOn{z<6LI$;5DtmyW#+R6v|qW?K+g&Wj&)Q<0+`xzS9%mB7*I{~D3b^q2zOHq1<0^7Yj|^2lmrc>gCXcEvWFvZFvUy@;Wf0)Z2tU|hV+tTYz({`=P+srmf=>YrNWh(e#G=;gM1uFL@1XTnX5u(Pa(XYkam`jJ9IAXrfJv>MWzj9R4`&n2H-Jo3@unLMg*jpfF*A72~E(fvO|_#CT(~g9S!w}I6Wc3+!4k1blR$N{5x15AtL-i5aXDv1;qFv8L7y*W<ex!CJjR#avpx_WU`8bU&Ok%w$yrpr#r{wBi>x&%Xgdw{{eA^kSoTM8g_Bo3kf^qpE;~nbIzN4Db-au_dYDFMl=v!Ulp8-JU$HE#+7Mt(^o_bCnwmwp6DF+fX<I<NLKUNvessJZ|F5ttp}5?Y;;nVyR%R<;yg(lp@9K(5-!2Yq@QCR2WKl<ef@AQ4C8D(TPW34*{*2_s8aifa^Io-mnP|KcU)1Wb1gx3PCI$PDm5D=WJ~?%JcK9d3gaz<2RNuO;6dk+v3ud>)*a!fhn)Eg9OgCkzUv@posZo12UxGHb1m}6o4toCTEkEtSDV6`cUc4$lIKEQpI;--HM89EFiA@U$~NDL>Q;#-?{DEh-Jt)1oBhX`t^o;v1#dJ~(N<v`VqV3*-bxSnJ};)#VZ2AtjFWA)mC_UjCtT1(ds?OLndvU~?sTxV$_n|Q31-u(A!2H9(vjlRN52H|{EExKt%U-(8YH(+xdix#^B~J^@8f1R9!s;hs=xgDK$0OhNhEE#Plgi0qgir<{F<qpZDC!05LyWToLH~QwfMD1RPczb>}>inivkO!Y3Tw~U2MXGVipd{6yFX^Wo)4t(?W)p2AH@#DE|$T%7O?haEj|%>a&4DE2WeLCp^<3y@m(V9W?zDkh9wh0Vz!lDV_v46PLbKIsU&)99<HR;;Fugwk_wEvF(Nq+JIm)>4-zXD!2dY&yTh=BecpNOlXmZl#^T2#R!oF_PE~$J~FWllY_FMtJwIoCsGZqtKScX5F-!{$W?$xR--v~M<KdyX=4XKZ9hJec6J)PZf8`bUW_y$L>pmHVwstbQ3+OJVqqZJkSv(yYdL?grJpo#fsa9WGZF{N5>${S1FiGZD01fjtouHBB)G^H4JI&p&BB@p6hrDI`G+NEb8D`Kene*QQvVsE7lDa2hgDrmkgzZ#){00p60z!hEPQiw41!ejcfnx02uRp`wqddEhYKT?RSwvZ7v-+(pz7|Fk|SP2hR_xi+Wg0hO0zwQ|5y9A2ZbZwvQVpwPEKDmc(WW_C!<zZFqFi+b$$X0lLHQe>W9I09`9VKSwKZuDwQwW39z~@%Nk?3N_38MDNl7|Y-u$pXf||XYYxK$QJWmCSeTovW`Bu?8ByReT|nuoAB6gbP7Q4a*)(1B#t6+#$F;fB?5PrVK-sn)LMhQ*$1wsW*oqnd#Gg*qBwNh)wxnr;0wKYXNlv==Ggov1s)S^2gd-tUn#0EhR#!elNys8w^fJ#WP2q@Aa=exo^jUDC&jb7@P#E1XNT|?}fv66r=oZrgo*|o4RC%EZz!GdBVje1TFjC55exuYLCZYr+6wrYH@yvtgVd#+RKn~eJFJn)z${po^<=dcl%Sj@rui%KxF9iLt3$i@^e?EJI&4)4Bjo2>*T^^A$UhCNF!ZISh1a8eQzZIeBtsai0#>*K5`IX=48wkfX0%ouw1hx#O&uF@Ugm@6wK3`fzCAvl9Q3ZN+GvJ4=-aBsu6p+$7Psuw=2Rs!Z$+W7M*m!C-Q7txdqXniXx=$*{xOnGLp+{Wa{6@y&!6Y~q{+9s|XI$#!KQWnFN=yW7>Kc>Opt<n&@sq?MHXI3EW)Z3Lf68%1mJ6ay8(SN)(nWbiaEH}LmgUeanB;BBAUv;NLBJ+JOZ87=Mar*aRLaO!<h?(>96?o<2HUinY!HcjzfXZjE8E?5w4mYtETqXw|6my<G)?G9Te)*H(XJmAnaaB(sZuM2G7rNrwaE9i=_H-7zNWq>^lJ^SxSqPYTyQ-UPBMVG<AdaNM?w;;cn8LlH#U$ppCWPp#S?1y66P>qi>+8_te2yPFo-sUcn3}fLK8Eza}L~mj6ti63lxoC9q1A@40H!8nHQx?)BNlu54tS`8i_d^FSN$`1&_%?^o<{{SjJ>TOA+0$$+;}VbM&WbWLEc1J|*@@QF@8!ArbGr3h?DrU<mBS?Rk<>|4YGF-tV%T%*t#Zcp(d%%uYXAZHQ1zJ7nnrzfF3K_h9NscpmbnbO-1+BAqVn<#Rbu+F7z0PKt8?zCFL4L=qr=mx{B;and0ei}d_HqTE}sTgG}Fvnh!;R6xQA?0$+nAOX}VYPuqfZWm5ARxJu;nTC}r>8GR5W&XdTaybD+8<knj%)eps%1r;Ea{Vi}kAJW(lg$zA<tH<=R@sK%@Iu91N}>kPdj|C$v_k2;N`aD1)6k8L6G+$f|J>t9J4>OAM?Moj-QT{kmVkgq3Mb^nh3SE1o1+F6&jZATQON5+LJ2aGCH}C-YEnI0_=J(dw>tk@c&>bOgj-Zu>XVSIv1^PP;d&gyKysbt>a$C@A&&79WpV;4Idrpcz>pSR!h+?Hfc);mjS>cmGu1SJUEIs_*P&|VV;@*k<Y{tvs)JF3XHBjGxK$J>bSB_ep(3O6mjo+Ik!mnL$znNKCcChbCx4bt;4#l(b-G5r=R6bMKs7bBMx*Eja`|o2ZrjYwY#PE)tMzL?Hth@P(s$;WS7r2&NJ%f|A#JS+x@7WMBd<?tN(W0{JbD~LPNE@+YRBElw)KMv+Sv;S7Z8qz<KRm_1~*;Y*i+lZD#sX6L}h<)94CB7$g9>V6Y|It;Hn5fZXXor{i>!u#rb4iLZ~o5==NW32qL{}Q?8FoJ{tqmKFc)z5hs9r=>ig3_8QY-UMiw7jY}3Me(H8HHEEeB-P}xOK(lrPSEh6($(o;4wmK@MFRj!Ef5vwdsB3Mx_=y#Kf+Wc-*ev@ba?iy**z*(kn5fJGFu4!kA)Tn0^Arjqn{ElW@_qSXmVd-#u=8y?`y9dbOW}dIq6TJqR50yQgD~}ugCYzSAde5*i%6}G)tfT}`I8|a%`T$ni{Qs+mbgaK0WQ>yL{@Y#d`2j9e@6MFeWe&F`prDO1ha;45Dot3gP?8(zyo>fGiFH?qZPs7j)*<+HkO{MUc7ooo=d9^<=ea%iOCD|mZ&5v6>K|)oiCpN)D?S-FAviR%VAO?jr<;Q8uP3J2<F?vB7E^9O+;@I=$TTS4IIY$H@sh?36A#Y7L@q!_^y|5f40^xXx(TjGHXM7M$n6G<4!h*<tx#yv1EQG%gjdbu$&N1e@wZ3{q4a$)_I&8VTauaf~W*fW)<zJgO!f^qk0)3ca&|I(RZv#qL(P;H%(u`DWvH5=tGDw2EPP4z22v4kC>phmp;0CFY+59k;QX@0wGoySx~*9GKE&t?~E;Te24SBX4>tiC8J(BqSATlj%j~U_8Oc*OHWfUg?5J}rkBWo_O}JpmMvOwyu{zA%7N&O3ji?a<1)vCLNF7uYU*?S!#)<_MF#~Tlf+p0uV|!&i~e8ee0{BR2l?ADekQJ57J>O~P(%Z0gqS;QggSbKTH;tjk7IE_oKpXX6%?<b4(G}w)k~Ux!cXu0$<6`ySveiYT>5mmS2Et*q?aPX<LqAy5~H-^?S+7Sb=rGnk~+1djx)pB<@q87qqu5$lu<8TQh0;MDLmGz(fxutH|`13rT5|ggUS$8>=?{hZ;yw$#otsrjqL8;lz1AxS{<bPVGVqETls7Pi+3nCVQMs*WycHk3iQ2yeBgT08FPIi4VrebE`8cR7N5^hn==j+s;vINmnt*dSyJOjKL8<JfoW$1;nugGRk5RfXj0}FjNu@^ynRN?72!by=5Z_5cPc*`IA^jM^;BfS$y-Y~QGdh!C2jPE^oo4{-?}^93U&hJ<}2MW@LFR!OOf^$wz!Z>1?rVLI0-p0LD@mi3if_jF1cKXKB{R1_p)mX%(6RbZCIb1nG2UJBblz)-oamYD-lqt?eho*dzjFycR3fsew?WgRLsNL%+L~;1~d^RY2meFgDHKVFi)u+7DA9~nH2+@TdIc|CmE8Krjr%i)dhJmg)H`g^uQ0OFKkWJ5iu05OE(upHs#?MHo~_daPY0H`}w{$r<%z#cXm?HXe*@6`Y}&^Y{^%CF;mwBk{z};s@jNXL;r^C=&&LK8-H0b0b?EuYkAyB4pJXI!Spanye!pd5b4no41ga}z<G&BTj`Qhxg{IMn7hK=oAws~ge{)HZ)JxBdU1UmR2sI?pk?wk4Ar&iFk>MLhJd<X*@mycY97}q&$YnwUUIec7lJ`+B$M;@K}ZRQ%wmR%aBF;|df<4%H~uoS1<1Rox9~IgshujP_RbjE*&@GAUY;VQ<<FpPl>CWLa<*P3^@}Gxa3qBe2rktGq-0CP__%<o7lu>z4=t~7>SL9S>U2!WkX;nm5ysCoabD2l3VD$)oQxxJf+^fZE!NH1&?_y&CoS}T6&;y48WAw-XPycSxRnn{0Pu+KhSWz)*kF(uGC1V67mt5KY~}gt%+<!OXUJSq(lhTu@dP*#q;Kdo(~Whi+6%9v2&D=io29QmLq_Y8(E<o`SXSh>1cGy5m+<%SYBpcTQloMrqL)n@Z{ZsrZ4ujj(WU!hMILXR$tx4nnwqJlnZreagP=U7Tn|HO5XJ4+HfAZGu+6k;!{F#p>-%THkoKjrLJs8+F_%y*<>aUig8z#u4mW@DTRNj+ivn=qLvN~d8QY!@E={%q1hc=RBR6}S%a>lKczL5LBfB}X`gSY_(%=YBdb!K>U|mo0)(27l4d6rw{;-vpnE-{>2XNn;@R`rBZ**#ImC6G}iGaz*$wTlJEuP}X1Wu1!4|evvqgxRNqNmEmbQq&8S^`zCC-g-;THRn0AY(?7;SfMTE)qLpA?oaEt!1BF?Laj{7Q8Jf=eA2(RpUnR2;#*;HFm}2b#Sp^^C9XpwR*}ihec0<Y!&!}_8g_r^1efCCqjUqxmEQDf#KWRjxeoEH9F;gg_!;afgYu-NZtNNwg=&Tfl(6l8F^@2-}FOO9{=@}Bpn5NlaQRgYvT82DTS$1AxO4i`hE1&=%s_d4j*TxT9A`hyw$V@I-9Z>`jT`H`2s+IV}!2PfFnMn<rorlJB=?z%jv<4U=i7bhxYcAcWCFL%^;Xx3=i*e%i=;DAQtqcRdIM%TD$?l6X28~0`DzHb)78cRUW_K3u%HN{r|oW3C=M^k655J#KkJI+$Yw!O>_Db=;o$Ma9}o$EF*L(Luuf0^`UlCRa_&-{klVQ)v@>~;6^<tdFc~CR39fo6rn5}PD5*}_0}8j#O*dJQ4>q8L=ddi<+NT~CPql$b#u`%Z}^LfRvU{zvea3(xw#J~{Q;Drqg>ic8#o~>Mzzdd3*^1o*7)IySU0<rmNR`|=k;IjAvN6j2^!Syd<l2F8+?*eAPh<L-DNB_4iUoEVqufFXUT#TuMZ(HNiFVZUzW_)z`9NQATTk(Y3nqys4hyqhO(l9!AM0?DO2<Bwc$DD|5F>za%Bs7{tK+crU38A2eV_eFe{)_>{kwgf;v^V`)=#CuBEX43h1^|2J(%TUCg)_>!yX)4?*jiX6R^s0lw36(pXsKrgI^xLOuv&o=MrN-9T%55qn9CrpO5c*ph=-ki5olkRtMo|L|m0=M*HagscDclYL!=x{{aKbD3QxhmzoPXcu)A*_N2equ{<c(l~4;;yP*#KW13gsgG(FLK5ZP-er(jn<$Y3psJY3HRQY^Gm*zgdWD|Zc>%)BKX2P4i)$bgJt&RZv<<=BO#ODC{Y94xx4dx8WmT!ozJs}B(VgiV>bU^mL$($kQ$|4Y;oh&*imj5qs6Jm^dQ@H7<Fbd-y6LFS_^zue8qU<-UCQ&mD+LdT#!E7OYf?!TwZ`2;*Sb%D13(_#5j`~#6@sR~xgs8?G|VQ=o4TPC6%k}$R;Dub*`vcHd+D>Om1zUG+}`HjNOR>qjt)ep_Iu6KL3pZN`*!vAu1hhQ16JU}R3Ur4*rYNStaJ@%`{X_uF&=DoE<d&#p!Yhs<C%rZ6n5OwQl(-}pLlpbhkWCZ6>K%itqzoNTTZn*wq0eY1hgQgtWe6WBL)+2rkBt@M&IWSjGgkAa>X2DL%a!GSN<r>4_BM8ZFF#1%IgS`fTI!x;U3G;-hV$D9if-b>ku<!qC-M~Co#QNCfp=%Md5laCfqt$7g2{<M!uma*AE9e4CT+$o||#)5jK;EIK^}2juIyk&Mo}WHpS8XMjPjqXx`PMs=h?+AHMG|rB&DF9?--Wcp!9=Hk<knyGf!23>PAox4{-5;qVRI8VNzz;5*VxPfa?4QX*@eg#Eb_%a@)}tN0MFg`KQ@=%Z&qJr^bi!%XuFn&Ny!lFa+$n<d0~qR7d_%;lM&UWr^UXzgT>&4cN+9cq`1hKHv?)yWN`s(RQ>FH0bz6)x91|6^<}Fg=NTGU+>DarcT&K9LHz{LG`97H33Dhn>vreBjY!6fB6*gWMhwciR(<M50<CChv9_=~}D3s-IcI^zY6-=2EL`VLvB3DUY^=LZgC|`A}H>M8-!O?T|9tQFT=&+iGq;x%`b}#9iaSZ<l`Bhi{rn%rO}?Bd~kQC{JAI5(89pmTU6Zq}+{ke%@RT3vZwBRNZJ8lqLHsktybsObQ3eYuXM3BoE|-LJs!Aep!7wc%X~%B}ys=l~IJFD@UTd|J-hdW5a}>SsrF28t=u~@nZlBY5qj1vsg_kTpA0CFLByVH7BYW))*DqDHd}0d1P*;wb;1$_CdsJyc?6Jr!U+{cD`JtCRbB>Pb?(LJ+!`yr{9cM0m@tbF&wdaoi3Mtpat-gf7005N%@>IWT%5f=pi?-qZDTvn_9Fr;2I>@#$_&^sPt)Ld01!b7}*-Az2F_@giTz}-k+F|Ai_oLKe|{AlOKS2tdTU*KN~rg3RAZCLo9y1fDhIfoM$n)>qzN!Pk`_nR2@(n@Ds*|wTwzB7ZY8Zk8X(!1P5N5Df)qfGm9%BgGRsuFDcOwVYnmc6Asm^&s)X0>*b=#$hbJ;lh6(jz?wvY_u4PrA11jP)4&tqy>~|N<HPSGMwOTAIm%KNf}ogLnrmX4BAW02wj#w&n@$!vA=a}dQ~3trZFub#+&C<;VX2#9!=nFx65@ZXE$n-T0=^5J0TXL@h-PnNftCyO=5_sZ+s^~3XFhNw$kv3DFmpcB7tYa%JF}g6IVGX82t{q|$pARnUC3kbq|9@|Pns$*9BJU{mxmHHDvz6dyy*F8YYB9{;+T>6Jar^a7&%!<Rl^T?O!1a$0dZF;gL%*<W&XzAqJCRD%y7Q4&CaB4&G?EzZJ!)nbL0al((gA7tfdQ)n=7#raH7xev1Vg)2>$<$&M2mh&e#V-R1tp1I|-JOMV>2}4uDkOIAIfPV#U0tX0bk&^{zB&C9*(LMI`;1GPliJSD#88t(?&e2~xJUz3q+uEfp)!4J$0hJ{tQx-ssEcu%t;BwnN+pm*}qSVpTVhbTAe>2wTZprUSkVSK6s8_FKjrh?}^r&v2&=Giu4vTVGD=B$+W&$@l*ho=dUjt*xctsj6_+iNd$;h$s!1nI+ej%56e>_NbG<u!2#!EvZS9gRdX(+sS8aQnUcCB{L^=!Gg7zL+No<C4)~6!U8s^u&Qj_o4Y>%O#)Zqv%ToZU%;v4eVAnUtg*E^lwpK=1=5)4)hapCXgtVlt?Se0e3eY6>$`}$muH-SeJ8Z3-(oDgu@}Fo#N60MUnS{pac!b!DhzQiKayFiyP!3cb2K~hr7UEgQTd^^Vpt?ejmy*m!^HIP`M2+is68isGtIR&(l)ho;i0zB%0Z3}O#qxP04lLUF6>X;32#_2!<ZG59RhahAk-sUm^1&0WB5qOJmkTCt8q-r0MD6|ZAF{GBD}v~z@!}b3<8jvybpXY)c}DU3f5Vo3MaH-<#aQ{!Xlp!zxfu1o3Kzew(#CCpT>n=b&387vS+NW5Rs|_w7m9&WXly-<8LVtOz(NF7-gYB?YwdOwn9KuQpA6hrmCMj1NrZ1fFK3Kojiq;%qPs;#yuD?(&WT?vRS)IzW}5qJvVsWNRqV_;K_gU-Q}F2j{RRMuQ_yuoa}dK4ve8&41!%|V`)siRSjyzRFIQ@)(u(Z56QzJ4^K@+9ZZ#8h_M}_NUcf{)+8aeJT7spn-TKC^q_e~e6C(*T(kBJ<fl+j0soOQ_6#7X8;GqI8DK4?2}Vq~>0o@RF@X6mZf5<m-_|iV%KXG^MO16gu6G*f?Z`~x*51YMf+ZdIR+M7TJs~^i!C@J0f6Z#9RQh9#>~Q3Vp&<u*Hwp^Xy;Lb3j`E|!xw`+7ayy4JsZOOOl2}LZcsSO3W&D+iWDng6^bU}9=I!hrFTAIUlClMT*$eXg<7_8b@5Zqz^57>4v|2aGqM<FVoZhYo=a5~Q7CjH-izHr*z2`ZjpN>i7J~W5qA!gWK)kelDzoWnd)&sRY{X~8E#Hef}a_@nna|w!Ww5tBS5diycCcV8HG6|~d<PdF)P?=)~urDKj9P0t$Yp@o*ug+!sKQG4j8-)Z8T^d>v@mW72)*^}UAQNSC4K3Joj6;H?M4x#Vk6s^f?4ZiHhaLbxi-(51s*h2ymeAMj+Bbe%6NGxo7qSYShHps?6w>SklwyD%jDI&O4Ahcb?H7dzFq2-w+<)`v+=K>QnDiN}aXobwM&8=Vh^adJf)KK*o4@oAa(4p;5`BY1pd{HZEC$tVI;JKJf)~)oSgTZma{za81iA8;ya=*oE+RZ{#Z_w9De&Jle@}~wf^-$7#PMZ?%qNZ2(Xb<mK0Jkb%zjAvu-LVhF;YWO0P%|+X`61WQ>it7@J_Jok1fGA>M6q-D&p0iywsc^YXF%^Sz7+CL138p7`7gL1wP5@y<^AM;jBg94B1|VY#|Re$BUD0{=u(=TpIN<ef3}pbK6aplwY+5v8I@*QWFwu;3*>*r9qO6ChtGz_$%x&p$SZ|B*rACrOScF2~tcBbwv~27;8y=2g0w0OjgoO26=PItD@a3UCajk15L=%IUd(}ZUL&4x_++FlpsY+z7c~=8=$v_6$%|U$ee`3qtHxh5`L#6kZZqq?u2yy3qOH8TlE8@HXvCLdA~!hDS$o}q>&yn<u{Hr*vt^lByYrhDu3iZI2GX^38;u>6V|{UR{nIo6IB$EOGIe&-KE5UG#NWTM8OG1X1IvN^kPmNNHLuJXp)<lnp*0w-Jy{SbC9W#((!Y(g9xb1o@?1u)Y>vdqYp89=1r)@tWt&Z@4qbuUSfQV%_+Xfm~W8rnn6t!x2CKs^IMX#E*VPSSUrYl8!JX^Y5(Ru&w10vRGu~lUESXzPz?k?JPTGor!8E|Q^vCw6KA>}*%t$0fZHiI)RiwhhQl-G)DQk3IAU~uasBC+Uy$#JU7CB^n{qwfbABTKNo()uh_W-17tu9jXr>p94qyWD8u5LkWj&$v%zv$Hq)1A22YB0E)psQY=VOqf@!}+(8i7f${zg_88Az<~qsu}MU^<axi9JD~4KSu5o41p>F$WF_BnY)O5H7CRO+FuwJDQKyA%Fx03U}{&4hX!xt<QS<&4csQuoXuk+5M!#c_KQYK%#Cam|6hBa4BzTrH5s3BbyTa(Q`BU9JjHT;teVw=B+mwY1Hg*sY7DGKB1y#WD@%D#TBx6!NcWwP&nk)-Gg6$*Ch#?hLU{o?m)>#v)L(C{g6qH9dtR!9_RPVgbE%V3V#~&Ix;N-3O`XE?E7m$pejb-bjLAP0)nU*5OrG-OgpzDv~RV*Ch90!3tD;3U8-v<Kqwkzs|)9x^c4%dpU@u4-a}4wMnX+Ze*L(D4tZVDjDS!0Hi#7Jq+Ptn3W2~f<sTeh)NHG#vKB9o^EzM?-F#0~Q$jok4;}!e*I!2V_1g2u9p5`^U0BF`G{=@bn58={Gh1n~4;b(X*mjxDapKxbDD;S!zO^1hoCT4IgZsJ$&E0In_bi4NHT^|bzQjsB&^B6@ZyF%VKEgcdzu;&EsGF5<+dm11R4jKYqKXVw0v|;4d176Go=o%Z6YYpa?%N<MDW=!m;yPg}mP->z9oAWRo=sR6pf$}d)X$$*NsTH#lMeVMx)X!Y^A}lGOWEcZ;C_%{{VM-p&mmHq);$c|aD|oY$@)nR!KKdPkxCyaV=#Zq8ZJD}Kn$jn(uEqG;p{hh^Z{!Xnv8*i?2TdH!Dyu)TpygG*9B8&q(plU7fjhn_<&ufVH;!?x@8~hCZ!c{R8FmeUPYyGSGZ9DN|J!IpifGna}rm1GU?>kQ#7fAKB;l~=Fdb_jHgLrnm89%=k_xJkFmzm$onl%siuQ{vz-~{-C<HWl(ndjr~5&QVU_f&6f+#|)5;ljckf<Zl7<mQ3pCOloSE1Z|JLxvLejqE*ChXg!qh~<je}-EhzM9lIJigo;~fWK*@d&_$>P@2qAfL;oc8S%q#>?E)oz~=erV>8Kt>%%0%t+=D3FxzlCKNt_ZFHQn?5PO0|R)GBRHwutOUv?U3o}ekh;7Rx$YlU(vombM<N8o5eW~$hZQ4!N+S>edT9<^_F$lLc>WGKH1+)-u!5~8J%97*1?Ca6+BFvS+H1MHEx&LVmWohnJvpW!N=d;m2$Ina&aLX<Ub&y-YCDB#=bOR`Qpv1KQ@Xr7eYJV~B1Me;S3Kz2h~|xt$>08cw|;H0Li+G|3|W?-)#!PBG(}mg8$g-Yksk}yuR8AD#On4fj;$z367+xW)gF8_NSAv+?o;Fs%dslHEBu$BzQ}|@9(2JTw=%T7OT8c9m-pmt|6MnP-Bv;kWnC1w!#w@F1!kDL-AskmNl*7+bG8B7E9yE|{)B=--2C*0?lDbzgIHp*%c1sw<k+M$z9j=*iPF*q1b|oJNW(v=G_WGNppHmeYDOQsgfaaW933S<&od!d01a%1R8^=Lcf$Qct9m>=qwXZnmt8u+la{#Z;s&#Tw>LO8&xAHHLHiXb0XCM4(IPk@TY`ni0Do=a2ii=Qnkc0Tf~|*66yT)Cg5vZGEqO~SlT67(8JxT!WY8B*tv@;jP8w4ScQl31H~*qB5^;NBUE!d{0;9dl(*8G?X2%|M$%cW*zds*o+}Yto>z+qsYl;MjS>y8xd3ir)_!iXD-9#u7!~}R)K#?Y(G?=Hx%zMLoDuqjuSk6bv-iQQ!;e-x2uX|!D&Vks`Mo8HdQdY3Y&GZ+XLjXdcN3Sxm3WXB>l7$N82OpxuhZoB5V=gURBJP93?>x<Li%BzmmHj;cRO;YTrej#rr%5<6E-E!kC2>pr7Gun&(TGtsAUTmKWMIlG7Vnmq)4KNe?G-v|r^lYqeN`9bJm)2&_*EVL5kphiK~H3|NqdFIg+_~Ep}md{zbzF8yxTbp-@GFrm&%Vvg4Z5Me+Vn2vH>N8IuN>Y#6tD4fd|Ezlje46&{!WNsZeI@W&DJRlE-sp(zowbNY=SNi@_HQ@*`owTsR}zLUz{m(Jlm6LYw{p;!Vy8+Zi-pVlb>JTY2ng=cPUmd6-inp;;hqG%Tjo<W$;HW!40qPq_maPX<4)x-2NQK9UQ_)dQo-ASkzzST9Os@SNAq&zIbjBgK}ERJ<?kfwiEdaFI}dPSh)6;aZ|Iy=6%djg)nKXT>ls=7;m{s5rdWZ(@R*c{hRbuxSxq=*ccW89U5)ryOlF4+S22FDb60-e0sNazq_3fUB&XLM5O04=rSXr&FRCDo~57qC*Qhy8KnVD+t<Cb1`I+fm8@YqJ^4Vx?EmVP91A&96h?__`Ef+K6QURPOQl~F|mEqK!|uBj9}~h{O0PiGLKneVS&Hlwj8bOK%X*!Fpd7ZHqUu(B*tj!Lt3e5^&`;&gW|Q4TKvI7=wJo&)R^(ekV29T91zLbuJw?>+(X<@;H5=zE45GLM1W`wMqN6OH91<mhzA3TJ|P8v0wiUUXq)ZP2+AKs5^(B=k>2x+sD}W1C?|Z{0DW7@Npir!@c__ny+Dnv32xcNVyyj$51&D+qU4!Y0Z;n`FxrU$GgFgUf&T369r`PRaBqB=9FX|;2zAf<@UG?U>qtYB=g~F#h^2#s%zkQ$7NgDj{3;7a3~E+sop)kBI!z<RH*xFKV*6a^C9a>Rvqu=RmO;Z=qhA3Tk6&9Cl125l#a6HV-G6{`t_C3)cHqIDq-CK`=@{FCEsf3XE+irmCKV$SjB?40R%jq%zWYC{2ypzqmHO#+y2no7)R?nkLVw|?N~3p8Hnt`3mn$^*YykkvxI^8!f>ukCwu`^JYa3o88mi@uP~rwRlfynZwssqg+CcN!g)ddIlq{pk#3Y$(=}!EzHUC7IpoZR-+R(SA;t~jl{3(BJQICJ=kr!~7aw~3aSARcFW9hIlFzx~4Xm|LcapJPl-*=2{;c=o%{jr08?n0+LxE{5>`y6~bzF>m4_imIBcIJSjvbXz3VTq4v@gYz=21qcdQMczVph*iJ1}_)qrA2QylRXhCy|UG?#wG+ZD!a>tcT<KRn0IlumRdct3}P*TG7}6g^mQ0sn5hlBI^iBTaGMSSt|nLBI=cg3XjxMN=ONyV)QtpZRV2Y7?f{S^h#rQOy+dIEqfmAUDm+@Px=@3TYr}*+EHs8OyEo*3<Nmus?RF5Q5ybf7<5|%|W|Zm-#4W0&2x)t_LR*TMNb!bwF}4FFr7=yup)z%3?N{_6j>e!U5lw&&`)e<a5edPBk(Ogn&~8^W1MxNp;!WT~O}{E@sf2GP|Lyp9!}bs`AcbcsQq{i!O^JdtY*@o27hqL>LrouBQ_E+xq$5-;NxN50X=V{pnK31m*>!=9P}|<<s7(JK-<d(T&|*e#h$e96(a_V32EOP$k%eohr-eJ6C735cC(HK0nbh$Vxt3ITEK;y@vflRyDG)V&GY+Z|8*ooge}LZBU+IJj4x-S4891NvTJ5r>5mE^VU*~9I1vMt7(*A@qJD;GjL~@I8<WZB2(wdxkmq}nFLAC;wf)`02$8?u@P*~Vq1|lFu)%KuaO6w)DF6J!%2Fh?BHmVE*v@J|)Hk26!)8&Y;95Q$Tz1+`aNfRUyT?d<GbG11zWq#xf<wJ4TiS7a2iGe59j82Dm+o;aJwT3S&LcpGAiAgFn#T6PreiXH2ulob!>W)4juliY;CeYYNXR@wVFDMI~F@oJL{UEq@l^c#uppy>QUdF%&p!vA_=HH-|mmpwdqxS2CE&A(DxwU!ZtOviGvrGnH$Gk$)xGc-EmsU@Xikp+?cD|c!<Z8#yzfTI+!QMF`3cR$>S;rh}fB-m56+W75YXoO*EE2OAAgc|oKp6V&Z-B9;Vy!p?FLNv-D)S>eLAGe;&N9lgtF})$m7$~^!XLC;Q@}!#E^kvfgewG{=^+Ua3C-v^uCy3T)vJ8xo^2V>cDsCS{&uGL>xkOqDgFwcYLv3-kVvw%ld`pW9jyOlxb#Zt14XjI$ezX3`J<lUQ723)H7i{X8o|hOD>%q?lko%+eHS5EIfKv;Tvsxv9;0aoGjhTs#Nv4*V}nr|d->I1m%Ed9HoggAD!745i80w+Du2hsc+0|~fPZYrN9RgKF68j3A&F=J>h5RNKXme+q8?^|M_aSOTt{rMCZUK7MCXI?6hAc}b<}+pKJ2denJ*Vew2jyLT-BdyexMI)GkPP`Kj`RAQiLr92$bRrE|W|ma198PFQ{uZs6z?nXpI--FL`i9drfkiKIuwG9kKd?)bK2ZJfnC{sGy3BT+yoJKef&%GrptE)5TfCsxtsb>g}`yTqNud6ZDGkjkNc$L3iuT4)@IiaJ)LZGO`*3l<9*F(76U$QazBxT)9^oI(4};tO_=#S$Gf$Z_>9qsFQys2XE!oVIsLa5*_A|uesN1wk2&yu%e1}0YC*ex@cCErF@8&t6`ft^h{Z3Rn55$KurjH2MFTAK<Wps6K)}J#g`<IPVbFJ8>a(M*zu~|X$%(`AXzN&I)I_pbUbKZH96~Te^>+#g-eB7e@N{Q-XMa8#DTt*y<!QS5NVCVAbkK4$sVN#CBKt8$>`%#WwwkLM-&Vt52*EAZ%@WX{Qnjb{BXj%W6nG1WqS=|-Ijp+WW?-_lca{#5_HsVnJ-TP93h2zuB&Ke0Os5#70?qAm&2b^b5BP)Pb^bPoiY4GN1PlwLR<w#LTiyD+jF~GwPVu*hWdNnCa|BEjnQdYdPA#mpN>KpccQQomk7oeesVSSMbQIj3T&^bRDJTwIT0a;C1VYQ7fL>-L7=bi?r+HyR<RNF8R8kRkm?Z{CRa>!4h4l;Cqh+x&Ro=DG4KhAdE@rqi_CjB52pF$y<*e+M_+SAx+;Nl@sFL0zsJ;dJE1*FGX>6oK3BDH+(-QJ0v#{G#~danRH8<1i`TQV8F3B^LpbB4piPyyY`r#b%08X>jg!iPcYr$s&VO#l+=!5y3xWzfsF0wWVZo?3gg~ssAf5@MACtdU2Nxo+Id~SJ%}c2`Pfs=nMd$mE3Oe+;>~`D3eR%*9G15}P=|zLe<kI^mCv_^AQXYk`;pM7x3NTpVDX$A`vO{{l!rWXBClSwC$O)}@&^<g;!a`H*(6=8Xt!%gso>jeAanE0}P+b{}ViG`Av7NcJn9a7YdV2+2TK|=Pj2ixAI0RxQy)<#0s6b%sgU+MEl>iL^BwgV|X{!WP%NZB^`c<qfAYJgrgbjiKxwy#}=OB^l>zAe8D^%ZW`{4-WMr!*8-p=0ir`w%9m10Y`eG8rNI2WV@=e`Gg13TQQ$>mgY_}ZDq$P18^$`{`S%K$=@NMPVKugFEp+ekGH*^#>av@c+U%i557;l-OE*Y)k}4<wRD^pucP6Tuqc4D*;;m5%{lbCo<oT;Nz4izPcx(898gS3KxQ51c_1r~eFzRd64F>bqHsgE!+3kmHvkK!Fhx=#9HQNV{fFbJ-WXV=n6fLq<yQ(g*33c3|NOrV%5q=O7X-ow=2mDB|ygE~G&R?zwNI%)4L(+GlJ!KxHMm0rZ`8nG@sYg(S7GIv`*;?53%5%`*ZafG->G;lHsA5?Kjrd$2sgSA0Zg$!+pJ&@hgQ%2Xs+NZBZxpeuER)CJ?PhCPVka5X<uLlfQWQ1h<dC^{r?7j3f`0DhZQd{?hma3v<5<(Cu&RI&_}0>37G#;-+l>rDo2r#?>&f(Ag$Yds1)>?3{N6_Dzp9C_;{uB{?F<0ed)Fz=~_46zDC;q@R+u!j&Eu_S+ocnoE}WeyQ(Xq|+IO<Q!k%}5c13AlW*7ZSSASm~;N0J;F?V}_J6_ekvz1B2VBSMZMI|E{ykTrDt_QZ+rh)x1`AGxemyb;{zdO)La31|xA}4${qFDpM$ak_nOcp8>SJ=y;Od$(}r$khuQAtQb!n&gCL(f(Pc1bcE~;NUL5(_*of+_g0If{AuOGd`FcaGNt6r8i#(2brFg4p%yDz@X^oLz59K3L^q=CQC|{w$a$?7X1E@()QxD6z+1-op8|h_qHKp*29}J2*OXr~=M4*)KcNlh7K;fqpcJq+rph0H8<1y04jkyQ!2T{Yaq_iHgMv{4G2d%3>Jui>pgp3P;eSLh+g_k3&d-P!_`db?!^Y7AuSYQTVv%vo0o`s#+j(qxRhEE3gqXgj=UQU6uN1WA6Y2FNXC*4`wchehV>j_m1GsHw!AE`NU;VUor}Fx_8gq@?5_g}naaQNnaL5!Id-CQzYl_gRheW7XY8`A`YU0v;-K!rV;eQDpl?TW-a2fN(mb{<UTgZz<Jz)oA=dx(kFQM%3sX@cdffq7+7r_0O8LDUw7TZ7;5*MK3%%i%`7^azC!4*n$FW_BR0Zo@>OB){!?nu)y0fq!7KUxlqO|n4?tbYpDKzj?%>z4~;1Ew&7Z4wxJ1wa#BQQ9N_Z^Q8$7!tH6sjte6!yZzJHnT;|vHG;Y7K(O&IT%&oFs<Bcd3^%IdknW}t5eB8qsWOzo>wJC$qk;YCmNNS?ao-pL26$T7MeuIEzS{aI02aa_OeBx&T*E<TyT_rpCF>cEuiN9+=vu0$1SJ}1v?jEfw*U$-e?{%Zr-l+dfU9a%xFO4MULl#@t(j09iM^{(AXzAd1TS7y*;PXB$!5j15*yyB=`Y~%i==E-F)`Ma0J>>IXp(-PN=2>aI;~G_`+ZB_5&*6pazGR41$48XlY0wVnswdl<+?qRT~N4i2STL;pb9CQKghJrIaG0+-YxjTZj*1j1A8aLVyF~1HS`JgEM}uep3ap!L52PJ}ELq6B7ipHYTacL~QIv%V2;pDH}h{jTueY{P1B~Q#B*Wpi|voZ1cmM5IG772s^9kbIlJG5k46ZW6q@<WudrD(L_}&>S5&DVYM)ClZ8r}o6}MW(TGs7?b~L-smge3Wjtf5niSJ;Y(|FF#TBDI^P(M$1)Zs}9*v=KDBiWk(P&sOZ?e!C^B9|csIEve#6i;_O-@MTm|#@6z*;plG@=Z((l?FFn}G1+-?+~kbJ-f3`Um%WTz&nLqvy*r)vfXdBk9F<-oX@vaelsRRJUxBId-x!Av&}2iP9Pa3=f}(`I#Ivq!~Q1==iy+ghG!SwmO7Oc5DY%J}0}mWZr)JvPIa9x83_DqibJ&51m1tUA8uz#4;G@f>br+BzH-nX2<Jf^nTE}=<eTHKIl-_9Yz^<BddG~owG*@ye}Pemm1+~_};FhppYR1pI!d*Mtu_Qd+y&o$gU0lId|Sr!h+(Wq0uThxEzQFq$H!=TMyfmK+R&3X-&$&=&Z%Tq2b`snl$gpN`7&f9m?nA1-G<a@IWURLM3XM5g%ok4+D&k3KVE)s9IPV93er%6=9;|i9&Nu512VGnF$a?JUHNBNF0bv2nNB4G&8GA#LlUliM``0`s5s>+(*406u^OO(^d=`Fvwt$!FFM+6+h~-gp!~1E_S5(;Nxxfz%(~+|3??%p3P(X*Y1t6)#8P)Sat6HgORQy{Omh-{xbXCSwr2C<o6-}wmklSw`|<Dr^XW67n@Ed6VF5uD)hhjo;!AKrM9{;1YI`2x&N&_^0GJH(Ee+~7$4l1{uVAbe}uZta^3fc=Oap}&ob)wb8p!nKX#V>KE5Zn`z`NhCAU-W=%Q{rckSSN@MUE8_s;A4GR*G`{dFbtKacFu-P;(YbC4lBC`U3Egv|T?+j~DJAO73t9DH_n8J|CmGRp6M>)Km;{W-|)SYdqV%pM<Hb}kn>$&Qh7<+j+e<8OP+?bcV<A%syE!geL<4<qc}eh)cbo|4JY`#tX6Fo!GpU=2ME7DC+o;(Bkle#x=z+!-QCOvvVE+0nUWO9?*s&%4=mTsTKEl{s}<lR``p63?U)rW2-<Cc;Ff%La%uH=f>#LtLbWcvD2=C?3|)%7hGz+4BR{8k->^9}-YE_aG%2iOWNyET;;zi2#ABk<G|vQZ|65YGk8h0|KOz#N^NHf4d!&>)2yU`|a!;Go~$DAy0rTF)3NU?z1&zkj`aSAeY&(=Tbh#VBBZ9n<xt$WXLbdb<%PSKCFOUM;bAW*lYN9JK}>7iI~dVF=vO!oKdvTGFe)=VwA`f83PPe?TyPi*an2Vv>H%F0-Ioy1So)MNR=Zq0Rc$>%t6Sg2Zu#c4hCxi2&QB6q0tWv21!3Ip8-f15GA?52|_p@IDrNa=jvDoK{%ihl1k<|4^8C~sa!lbn+OpiT!8U#U_2_I5X`1x!Lc13J}?{12LU`P6+D~?1t`FV3f95R(5Zkvl@7dqZFm77fGntB01rMuKs+5Ino8vYg=jE<Fd!g<xin-p8n1Y8G?wc^LF2k~T>8TUp?zZfz<9m`boofx@xVxCghRn`m)$~ZHW~@<95h%s;7C+RIGL6oA|oD<%17f-@l1%o@oYTT1p~S?M+m3FBLkx0bSOlqfL!5hCRkK>AW>9=R6ICfI!Io-l`iwqXjniW9+HYj2agYt4#)CQ;do#uR5qSX<-$1$qVeEtTs)wWN=HTlrjzOLAZNq<cT_+y9-0tOrgQO8L88$B(O4dkblNhsq^HvH9W33=8H@<K3XDf*A~i`#pcIV2QBX*1!-PaZF-fjDh!mA<h*pP2br0<JI*x$1s+*i!?@gG3HZ_C-5f@cmiSGrNqi#QSETbdmtP}UAuNQ9YiPI9mUG}e1a<*`_E(%#nHXsW(i$?U9xEu_(_G?@KjIf#47xt=it?-pszHNQJ%>87vq<gFG&pRShNqyDsyO!BSxGEp(gcU{&tWWs8r;#Hj(HkAZB1A?iLzWiMi2R?FjIOLYGpXoYO%BY3y$J5x?iX9Tz+RHgDmN96dv!qKKm@uOI>+Vh?~mU4@MHAvJ*Zl-a9J|@M+SZp!MXTgb8|YE<b~}NV~Vvyq~Wgbqyin~%5}bvf%sfWk_4JJVw1P~u&oWm-3GW_R(<ah@<QL|udlg1q%)x!owF;HpveL%h?vHt)m!JfgmCVZ)GMSK*!F|}UUgp!6n$hN_^kWA?hI8*sBGywx4JhqR7eDnETjt321$}EnCQ0pV}1U(^i|cX7<{i%qeE}&qFxwj6fRpwa)or*Mw*VQMx!xlG@FP;E{Z6qg+gc%GBj|n0c#OxL^Dhb6e>KJ@Q3~mDkv%@CLTyA2Svl!pGt%bBmWkgA}6^wf^xO~joT(}`WT}$11|NbsUkqsZtreJd<0V#MSqanOJ??}_op|8fGynqHIGiWZHr9($z|^!1ldbNAKNvAah-bz^<R7QL`>PnBYkB4xE2__a~v;_NZsLk(t)FJ6AoG!<pA9>e}mh*dpYKH@Xycw-E;ML)MJt8<j|pmr0GnU2M#v9We}#<#rXAYDioI47G)8J^qDKMkHY<Y*z+gSsXFIGp)D0c{kI9ZHq-x$8^X50!ois+vzRC%X+{=vs#++<<zXIANTbPQl^IQaW^AH#rqfHO!V-LiS~-z2D}9PFXKZ5DMZ{iKQA1U!Wd73al-RNj|Mr4%?Os!C>ZpvIjKs924*hP?RH+EXGwHM<sA^sy9pxYFTsYL6m5D<=$)w?;saSs3n${edlo56Csbo)K7bC7Uo@u&=%P5$LX+$|2ttLf1IwKyOsH&o@Vs-O)CX<ZTJlA7No0L|0Jf6ljZK5WN;xl4$+D}zjCmh|aqBSp->6#)s53?atgyV9mqKVP~F)#Ed4Hrt;P%=4{pg5Wi-At6VDbWoBStb=Lq|r;a)+XwR(%e~T$T=2$PE%*9bj{E;;VHsQ(M#tsf%N49hnlKrsyMJ!Zc@`i{Jy<V&zzZ2jo5Tioh%bEPxH`^h^dB?;av2Uu@|~?`On2Dd7(ck|D|*ExKcU92Osb9_lvQArF`r7?M^)R-d%!SC*!%^IZG51@1cXGXy2Cb_SpLq?wsP^zkc8nE<ux5j6(Rmjic6uqt%4bI<s|@GeaC!nI0Ieg>W#Y$l-esGF%yXOJ)>OfCwn~$<kZC$F?v=3=$SxkX&Ev2%rChBG7jE7;;AkUt_r2E%`l;+`eV_ues)VMKQK-R8k6d(s&YSs3c;cUdM3Rr8l>aNMBcW<9AVAJLn~$b-W$6d7JNc0Qz`lJnB?G;xhmVf(A*dxFBJ{gmi&~fpQUx?A!)7rh&_oI8cD%%oqttM~XTam-Jitn-R=OihZQO(3xDAShp9TFv|pmSI8()v2KE0g1dsF!$ujQCRm6Vg^l27_o3HcsI}Q>E;2?;Do0XhG7!wPX$?XH$^5Re_hvGS8KRmF1{fZqO0s)xJ+9aWb?@#Ha}iE1whT6b4HA+Ai2@M?902hUqzC9E1iTnk1}30NMg!;eV*`Ku8q3U?(L~h7{d^)d(SHa9K?o)+0PPGIbCF^ed)5SDHE7`6UaE)z6LdwY6C|dgvluJM*fuD3(MGh5h+SY95Y-C1L~s=qBv?#X2r<Cb;Bz^*;0zX$kYPfG2@nuExnSYJ+-hE?k<3(bQesZ3R!SttRx~pk7h!WajQwTv<K1w+LBf$juS5d?zuSB*zJ9QE=D#1*3JLq%ZMpqFgw661s(Z~e%9Vd%Z;^Li*z@(*yxShz=tRPT`-A`z1xZ3X{;FgN2;oB5p<?fJzskcgmGSMX{3r2bML%uOqc20bD)+HE$*m*UkI6|s86CUG>YRFKsdA&cUFEk-4(@YnOjB39l#t&tqyo~=$Vgn1mUJ$v9Cq%jI_}$@{l<3cTET~mjtRNScsvHn?JYyk>PC6<kTKnb@muVy&yoQ~Y_dTXefO>Mw?5bjvCuAXOf+JX@{J*+Y)pb*On`M-#2izT7^xL8S#qnoQDt*ZktA7Db#bvGKXYBClg(7iM#E4L%*4SkvKZu!+~#QFfx4-!=>~&su1M-gTpYFpMt%4t(e-19OPuSHD|DF@2JsLT%fyta+L#kNbcOt^k}07fv>MlvuQ0+FclYv0=icsfo*T~#87Nekh=4)D0>y(CISiYKi$TW4fPr?@>BUwreu`6Taxp_930iD22#ALsBIaRE3pVjq`oY@vT$zShIc~pgGewakIqs0K<fL4xR!3Dg8uo47l%%SqSZrSJ7==WRi&S2yPm%Edog=vM(-<j{ZdgoitKzqbic|DokxQX`bIUPvtIY3@{&SU3M%$7&?l>&iNnZ*@QZDAaBE2BGI@6pern^FJRyN|_XX>Z=T(Ao_Q6m@0NQ4?4ZtKcsBe_c@gVmj6xfvLe1x#=N0F+c%sE798VX`U@5id5D81t+q&4sfrE)=^Ua;j0)v@A_mXrov3{yF%vUAqX~ZO8BL*vwG6-;KKZ%dDLh#`Iihp08M-1CS_TNn(tIWK!hYZLf7GETT*d(_+@89nZy?IGm0ob*dmA8`k>T5wsq~oO)ky0d>=n&`oGcW#6E(NhfT=c7k||rk6~KM&<%_SfC&>MMa>%xy2G$EW5nX%WnSqd!03u%pRhV+u0$3$oAgIG|^-txn;-K+)T>Ec7B*2RHKmc#?#2#))5or?eR{NB%&}iRh8*tJ6f4krTw0%x0Q0Y2oe&uReX&CVr!9%Of90lZQ$WzW;W@!2@)~OSm+T)!zPS5+0#`G(QsRpx)re(clwPOH8BQZYUblfby~Us!pLJ;Y_aC?Jbn?(0%dH)0K>W<0qIC{(c|&a3RQ~fHg*ozIZEI7W3ZV<7i~f>vKXjD*yyzq0RR91lRy9%9w?Lu#PMh}nk8A9=?CP2h?5HtMbt<sBuya|#WK(^z`z&+Ab<e`0RUy1#dvy(ZGM2Tz2=Rcy2A6b5*e6h%4n-llnRM7{8E1D*lK8c99{hC4CRR~iY%dj{lGWfUoWb=cIaVgq@TnYD;4J}?x;K3>a%gydK+k~MLS<Sq2QOQ#%RCA_zd6^hQ)pKwN5WEd5J61$HrJqG3(BO3)0K#3Y7{|Z%A*T+R)F)k$SU5z#fUniH(z|hEzrT{67OMpxN!`+R%|V78CbZ)GKlre0Y1}*$7X$-s1H_1Idspk4i?sFl3exuR%+n@;DCVQBuM^YI&_d7gk$fK+V#JA825`%gRbv{v65EdZi+v2U;ny&}zcuQTS-x89FHN7uni9sb){Ch2HWMZ=V-T-g#ns!=lpf@#}0c1tOxsY5H!;aI25)O_j8-$D`)PPIcL1j0zlxH}z;+mY_Y&G||}9v+V3vySII8brUcQmZOwykTH1;YGfXz0gV?MbjYJ|or;u$!_20QKPDhD8-7ak^$R(-!gCU=v6?OizBtA>wBQ>D0P+C6ola`3mwI*1T|Y+&xlq@I6G8fjeX<e(;Yrk=i%Y*5(3-kj?@*^=Fj3X$XVDKgrAKlN-EK4aj=h>WNAvBH46npJ!vQTj%q{!$4%=~(UP<#AR%Ih|vMRWW+KFV9c<;)re<H$~=!&(A&+Jstn~FRnZ5=YW3u>JpTfh2Id%n`Bg=i9-zgE>UKd)|UeC2jn_37?`eB>TE<~c^0wo!xYHZ?`7z&=v`;SH=3e2_c9*&?Oyjk}9DsaV@T*oH&<gnd3GT}74SOUVVsJtc)<L`1x?%I{MK=vWI;C(Cz7t$GT`&Fl-)bF1O<g?@PC#$Olip|}BljWGl$^)g8vDiJ1K=C`UW-1LTBW+TIURR|vi2Je8oK!BD~(JCa0PH$rLbj~<Ky0}!$8uXRby}hXj7viuDHC4v*%`K6Yrb6LyYmAY;LASpacUH=i+@L_f)1!S(`1QI+v7&&7JsShTYC$)6CpqRdQ$?jiJnFb3<SvS({+{E}NXky(2@M6-wz?H|-P6qk3c^dWD(#IGmOLTJt}oVE8Jzcg$wk$=-=rx8!X<}7b2m$dhT0M+9bjz*HFR)gc{4B{MZ-P)RQ49CV+ntRzi^a}&q;(2R;^1LX+RTO8?bV~R5+H@okJM6lc>Zn5#oFZdJc)pB(0zck<|fsu&fv5nE_yJLcE2jnx14CfJ{)O!(|w7;L!t$;XxvNm&PG7-EysQZ`;j51DL!&$K{Wmwy{=qQ{a|>!VuPcjnTaW6&@qRgOAk`2d1@R+#2VBLsUZ#(Y!Ozo@U)Mq6HgbY9VjiMWioEMFim|HYfO4FQJ#R8jVN5svzVap4JdZ2F9m_C0!=m<>Z>kSVHV$IYNnW$)q-;IIN6YTaNVILIya^Ihf*>>qOz~k`96{)|HI7`&6*?cc5U5PgzhKX->yKKudKNgshMS<-*=`Z0hL2N+L_`-|w6tPlr1PDya627jHzTw6$1R7uWkIga<}k@Wx2qFbW_3Ho`*(S(h{BzZh5XPGaJ*F-$fXw>#gX3BJ&2qc@@q^K2GTVzrx&pH`*`w~(!n`&+a{7h#hEJOd8s#k?DT)gq<slB`YbJ~_pB`YtxXn0p3mBBzv0kkzV}|ENu)$xR3J{`Y_JMv8DDH=2|vBLPo>CAMk6PB6POU|`=v$_E&U`IXMh%>iGpD`)#z?G+7mCIL@eKC}O%JB0h7#hq3uIOjlZr`4s(_)s5#Trt%rhdV5PfZTFV_$3M;7ZIf%pad_c0G9FPcU(y=!{3whUc>C!Mj=WqL9~gH5ePLp$3TXoIg@DpzE_yO!2_yqkw{`RAHsy4t$;8Nl-}`dJ*GYh<b|iE>psxLOLj5wB6Q(1;PwetGo6|Um#0{Lx-2uPf&m19MBhr6j`T1n3Kj*xF3~4v6v(*lyHZF-?`9Q{U#0_!okoY;d!(>N=snG9^KzokQUkW9QFbN?Ds$kop9{fT?JB;a16R5_(W*a&*K*St)9lhnGB`8am(aI$3EE2$5nM`_!2WUhvKI;712%TkeymF%+MrY*CNRanxIf1B8|w1DClyY>yq?rD!El~bqquoCRA}!(U@C=0ha^F%fkBl{dn*Jz2=Zoqh9r4(kbtJ8kO}o(WpZN00!a{23iE=>G}%8$Vq`PhxA6>}q~Y9vLWS&Rx6HIH|2Y)BH{rSZSa3w7Ji+x6O2!k<nuiohC5FfUL@3;dWl>|+h!|!;AVs7Roh6kFZbxxs)0*R~x30=#e|)#bMntPfJenb1#)xkO%J^&-r*ys?>(j_qq=mGR21$KeQoc!U@SJwNT~~wtiUAkWK9s90ysJ$egck|X-9&$?gN1?R3Z@$!frE7nIWAqv)`u)x`L7_lELzK`E!ruvYR*v-AqwS-FRGxbFP*BvHfU?(^(jOxG>0&!7nP>qjBqY1ui>c#UgZNprx$5k;4Nz^&r2H0_>-a^cKXsOt&HD_frf|$Ya${c-K!NluD&33(ULI3o&Uql0M&3z4BIw<FiQvo5ki{2fr*Tv$=#he&r*8hR703qZ@wLJcxN(nySm)0hYjs)vtyx3KqKHlMEr&aFW}Gt!VXbiTPt_@A>J>ck_*;Mhy7NfBuj6~D3}fAAh9$M{rEaOOQOtTXJ+@UHGMa4z*h2CX>ST`8nH-l`Y5Dr{xi!mV>yS)H@5Z*O$hKz)<_kNOi@auKV6a<hcPN(#R@GYr8i9hL3`ue4{6p9j>~kl%*sq=_9f)mr!-yokBRMf-J5~hN=!Hr;9NE<eP@$n@GFdA&go%LS3025Y00pu_hkP5fid|0ES1PHe|=%XusDo#=zKD1V?D)dM|oG-YT2q~E&<UutQbtZBj+jGGpG~n+>UglFJk-9(UaO55h42AABwY4Y$+brhLj<e9lIX1kfUa;k%hnj6Qt)a{)aiZ7bUdqB?3DdSaOxL@=~z=`AkqaH&x7zEOnEK%aq)P(-9Jo^PFA%OAke3ZGZ*LqA0wza_F#|G=nh3XG%Bq2ecg?pp+u`w$fD0J^N9Gl+kNA-#Sg<hLl`T+>a-QjHHa6g!IxkbZQ+NP7eqvQpZcC08!McYK)Q<c5Xv+Z@qI4L700{AGSCp<_D=wXBR`v)yqfQHL_fOn5(5n)fG&ESA^EE*S89g41wBqGWQ5k=`YMZs5;La3Z(ez30{Z?6$N+(6^#17x8cKT#CsE1j~Pyj3kkXJ1;p?c-3mH#UA82JdfXE;S)?0o(7>4>Y;@Nc<vT%PjI;z7Vha{h|77-esW|-DDTu>KvJdq+3T7$3^nvU2W&mWV2KCi^qlVE-LKug(b=p+fS@}u%z2!-vo3Bd{vNz2T9-2+bOM3YI-CnYv9j-k0!ne(Rd`4vaVD$)T@JKVg87-If#Ta!Qb2jsP{2*`;`N+_8`SljkVuW**w%grxwcMZ=Y7qp(u3k<S)G{TrfP3$jNfc3`u_drWU%~d8ecwU)wM5){>3DQHCr3_d$Uw=Sj<l%e_VaQYPnJ&k6EzptsUWhYgpSSl1ExUG&Fk^S%xO>-wuk5UFKm2RIsqT8qWy<x-F2^MczWq=eGrxEM)|XDdnyeH0SY1|b9rxM3LoCyu&?e`rM+#^_OIOMN4Qe1(ZvsO15l1e?butlVF`;Nvj1B_$$KzzO~F(JQ+kvwd)6kJ==5-I#1g-DkVU8AA7tYqp%MoZm-z6L?E=Q+3kN<Z(b}%axZ-J(Bei8BMdHaTb8roAE@4J+bh_^>0bIT3hjd>?{>lfzONVS2X~#$-THn8+2)QH+PQhgf3KO-X0vbt+dL8kD6*fcv8vpbf&eO53L#dRm1}=pkTUj$`)dW1IXJQF5&JRgy9+LPNH)oyBIxJ-$^cdH*dcc%x+PGO~^FT=zH$Hh!joR2c5kh1SCuE&gw-%=&`;?d2^ebpa1joYq2dAg_R2#dE-J<m2_;>>ybLmb#F}YMwXJ?55C#cx-Y}PPlPDyL7oT`_?YC5e|Zo-6QgHMf<ze5OG6IctrhsXc2`(mUD-{n8SkpW`j@DTb^PUx|I3+Y?{i3l4!v^W3q=ZBK64v2VTRVgG4fAp_Oy$BfKfF9Nn0}eh}f+r{XWd?7npAibm#zghMr>J0rTnb-@N_CSMxtc==MrmEkSDL4VTWf6498e`4lb{zV8yy?bK+Dz}IJ?fjeZkBDD?t$)xvL<Du%R%Z*c!W6gg<v26oY~>e14})+3d7q<CrMhZq@l(3g*MKKtnDK?l#?TrvjzBHbfjN;|bMC#$}Q7BQ6u2@DXr9iwK6soT_AqX;L!Q1av|h{M=2v*SH@M?jwu!x%U%-e)*oCL-xs}W|=|s6en{6oiRUG{UclvXmJ_nFwU@iLaGdat+eBm>HvU|MFn;^s_uhxn1y+DD@zVG$C#}Sr8uU0t#RGnokIvBvS?9H`i||Tzj$#$zsZBHywrX<<MhH27VQ}&#@0PWv70ix#}PRo(7<`J-4aECPmcg?oPuWGeyCho(Zz|E*a$e;5{KkP_9}jO*LIS?Jni4m-(lGp9)h80clJlk$Zh|XFCzS@|4yWoZ_ao%s$;T(*$TxHpMn6O3{^L=su;S7k*2(3KHBj>M5!&o;O%BoyoRPJj4P>_5p1-D3tYQn;WApAXI5K>Kq6@8gnh&>v&ng}cK1F#*kkGx=S$e*Ijx&W4E^(L$^_67a@N=5RYTWA^YysN(It?|y&n6S-y7NrO40R9`87!?9iTh(-r}uRHF&FxRg4}FU<pt<NP(H~W0kHAmNFmC)SP#|B3e6Z@XLtlFw*WtcI5g%!l;^%{PX1ld;PojkC*11?!S`&#acD;Q7pM!Dcva85yxoJ_z(E~i(Q-r0Sl>@Sa5R#ktL~Pi&?QU=HN5GLA2hLrwT6X=e>JabyPO?#R^pZmP!r_22!PpO^rMMf0e{_88BQ20Q=v(-TETlHrqr$GdoqB45u3Leg*nykculNpK?nfc0FZ`+(h581(CLpCUUN3`K7%4I^NP-=OHoLpye>G^Q!eRi{yp^^{cgB=3#{H9u2T<a{2rQg9&-}lv<`xvwbK4eskH5IWwjSX)b4J1{0dnTZ~-R?hl>f@A;L<qN!pP`gxizYZ4mA(4aVoOJY4@TS~wHmXRSyJ!;+tR%U+WqZks@FPW>c{Ow(NG#+L1S&)Lq2S4@*$0taLRWfyMOZ?1<PTvpY#8($oiStI$9C_VzNoF0CdA6!-=m_O%tmb^UI3Bx^_za8-4<9@&BY(-*<AkzAwExo#=FwHVyern#YMCCBrt4S7hk72xuFtTAyNH}PwZgeHFt6~51`~2L($8GBWkE#ypAh=O#{@0rcD+h%B-cB+mM+0H-f$UPrqzXPc%a9FvrCd<0l|sy579d|WG@LgY(#c6b%;yFz8XO9*;_^qGT#Nd;aj>3t>&YL5HB>pdQL_%i`eX{L%!TtEh2h3{xbA;Y%oOUF%x2Log-z)s_*%$@&8_iOG=1Mc9ec`X%w)%Aqp|?Fz}LP3FtH+r9;c{9hCK8nP^0B2vt$Mfc4DYKO$?X0vGn!Vb&|{?=WnJrNIkM^dZaU#bI@oJ2T`0Z0k6$@axhV!7gM}*Zc-O{r}lv*V&Tug$K8KOenw2rZSnnCq+y-(B@a&=CPypTx;7<w)IbG4laT&4cEK~S;9e<IOVwXD;~~zS`CF_d-fBF`bZZ&#i-Vn<zS&`Fa#KogM;`zEt=kU{AM5EJZ#gY=0?+Z0Expw&LVl{rcb5xsT))_=6eFA6!{DsKIVD%jrMw|>{1rr(0?WrJ9DF4J0RShUqC)OA;8MGPR-bma=)cnYhO<inyufPprg?-z}p9=$w@9<8e^OwSG1hquT3Q4VK1fUO!4L7*TlHJRqgSBe&<=+<%4H_!Ve4NlSj$YRLG?OY*0fN3$rOitMJPUSEVGA@*+%m@z%at{=D(bg#RQtt(yp#mDTE(5}e;jdW!@}#3|)M2eL8P!R|IFyl*BjpKp>2A)+p$(z7$nQCd?fw^#sU7PIRrCm<Q;+(HmFm<1O@4!h>Y&`}Xr<zi?ZC=|t}Cx)I%6HL%mh_-57D}UjI_t+%~OJhTNMZV;y3O+j{nr_aviCf88g=D7Q12c}+Wm?Hr0CQf*$@z56=e3ID>%u3(PF>a8ICyFewOf~{F)u=oX1OUUiq4#m-<<f5$;-!U2I}aL1@=NhR(ZB!-$vIRU6ow`8X8woO3O<8L^AS(u8Oud(>b%1#egy23iu;s!hZ?I7XTy(PHAl-+9X6*Z@uDS9jW7-D3t7LplT}V8d_+V$pAN2XBPfyS+9-P?3!wuGf__gTn-Yo>ASPlfJ)AQJsm=FOjjer$qj9gTHb<&D)q^TP4NTIbg`yF6#xJFeq3+3Mff@+!4zQwm-`fSIu@jZUtI?S`-reNLuqo(o2u3@a)in;J%h_YO(W#@ZR5;Pm5`O--_k?;=2oc8Rx>e7Z(f*nq~#MIwDDgSV426~2j8D7>jD*OS3I3k*V4<1Zf~=q+qE&r4V{$C3PTf#@a72#aI;EpIYo=Cl{R9ktR<7q(zQQ_#hxDIsN`uAK1+WT0D}Np8rMVyyt%NC9(BgU7$qWgBfHi?-T2yQY4|gprYQe{;AIZ9z$Q!!>5{3(tnWz>PU+rclIvip9Oi`Mgce6|rjNWv-oonA<bWc$T#vy!6GhxA5qwxaI&?Sg&?^t-mh5J#SD{gJ>E#&nyVjLXidZ?llF)8cUfX<p<l106DG;y|tFv+-^*KI{(=9CfB$FbPt;eJCGt%Dx^2mYCe69-75ztY?q*T+1xUXv!3N&BcN9hD2yQob-U=f%OYCWMpj01ge6?~1Awd%`$lnF)8bqgygs^#0{pAP?p7(r6t(e|!yP6ra=6G4fs^{QJcK?RvQz}E1SQLCu^*PLeDsNvB8eW#N)Zm$=Dg+8Z4k0NBAPm|?k>{d_`F3M5#eVXL+vqtPF^hiZHeu#}l5#&D^LOy7ST2!DzL$r43cb5cxcl`>T@i5cgg;ja(MAOsBv$B-h*lCf+N1Z~e{&XuT-YKPCmLJ4G2sN8**SEVm5sDKQPu=vr8F^@_JYy6(cV&>jx6kLA5LNifQfKUz*S;mRpN|$4AWjU&JRo;f+?ib0&z$zmkmAt(8heg-wQUIJj7R}(>x{nw>gI%Pu)Cr`r}Z;FpB_=|ZpP%jCpL~5LHx|QBn0JKs&<HEd*9+r6Vo5pv&m|I-+E)V{iCN)C0v6muhxJVr8N44)|#of)<>@wX!!MTPU$-x8b0*c47Fl1!hQ;lXYj2XxK;k?*P0%b@xh_Sfd2*{Kl~b{;4Nh5aQ7IN_j1nV1ITvspHJ5u5~v9F4y7-!V9Xx7Ay!kLB4!o9Xk+0Y=x?tHPT_1q)R~qhsvhddS7aX(el+~VFC;f7^wR~3a5tQWFEReV;Vu>(W6G@Z*Q6e=25v1`%Erd$u8qgeb|IsDOyI@;w?PSsp`SqOb76qUnN_w&$^bN{><r87mwE!AWpiFY{)~QsJd8B9S+7&s_n%ddHquAbpjy>)429DO4QnPrg=O38EiY2%x%-6MzCrXsv;X2{a1ubV5V1H3=;9PSK6$?V?D<Vkfsfb%%V9=CYjSNqX#6c&-nUAa7ihFy7sHaD8LW!#qYoZj3To!R&K|QuVjG>KnGZ*~fFu!~=6K<Da`Z&e?MQ*NJ3uG5iwQ&$UIiRq+pe0OmsiY%aE5LDGlbrdh1fCdBmPEJ56tczLw@5+ItD4j<u~FEa-SS0o*ajbt##Nt0i|o0mjH2eXD7L_H?F=Sw%Qz?>GI4@At%8k<2KAt%SbMRjHKh_sVCHMw&Yb(t-Wy9S^iT|%2T4^EoT8NI?R=Hx!bGZ*j92-CibXCS!31XQ;q<{gfeU~rD&Tdd<gQ^5{|z`5OBPZQ=6Pbe@f3gun>BP&kKU3lr$mqK*A5PKqEjSu9!B@RLQkU0698z5&^%3v{xz!DJyP=vd_wZEXFRalZ-*(9Caroq^@X2)i+!eM!eO;^t8B6Enp^pF=X_?88$*X2W0(WrWWf%|7EKxiooE^{Lv%~$frPTmvZ={lgA190*+T)valv#?vk}uvRtrpm3k>F+qlM)hhQrV+2#x4EdpVpTi~)p?9f?6$h9F{ypRtatruG0Nk^HhTQ)RDLjY#`*9*;!0tY??vfdw2RrnFidh63W$%C8W8$Fr>&E(Ef^Z#NJC;ehIDW$i!1Pqe^Kn0^PL;*nQFF&)WVKTF?L&mtdP&Wn?onbOfHf+Vm;oIWMoaXP2u&T^Wn9{a_dx81&S1gEEuf^e-Vd?VI&ccK4^!A;x^3{afna=k-X6?=XD_QH#*}bV?zZ-<Jvuu$XjJy6CfYe=7YaL+?vN4~l0wr1V^j#+-^<~Y^_xuXgXl%g+Ee}XpV38;BCG?5Vmf9WuVVH;HW9Um%^yM&-j;49B_wDV32%dwef`7DQXd!eb8Ha*a+Yx#AWLa)dj;<-+;rH6g^Xc<Z1Hfekd-MakxuT$x+xJ(vQ;sZwlOM-$_58cd(s;=nrW!OfHK3MT)$4#%%^Ftit*Z4kymrMH!x$;38gvwC#)R%wC;_7%DK@|88uO|x`18yZ2=It>$-nRI3oN18A~_ov4+FDULz#zL*33`i8uWnxVft8e-Xugwr1ymYg~PO(#F*j;(+*%6kpVXA*s?E~84RdyY#>9cOIM8pEpBkpQW29je7ep(`P5Dg3$}CRJcO>nnRY;lEwCpxn~8NHw%&HSmu6vSOSNq$P0Sugh0!obDWQCh<}|dr6BU}ZfFaAJPLI815|^sy-!q`_t5nr;vGH~S2S6yVV%!)5Ee{Gsqm97ff+E!VsN*y4)a}dA-bOqzcAGlQ`oF-mYSKHQi-BqOAQ%&W)F*k3T1fS)oa*;t7PprXSM2cB%J3&GI5>p1wu>%fbc1gC+28jQ@r0u1GSMn6ArV+#&71A12LMz+FU?95iKld5H0#^lpqWiX&V>&D@bq(7SxkJ<-Y_{uy%>lCy@H|PX+0&k+yef~5oje}PmThU+A0vR#gqv>Nde7N@=DZcFN+12F7BF|>y)zUh%McakSy%BK#+99vJeuOgx`m_>C${95&WJI^=WK59%#<T&)*Yb+rMR?#(IjYPKd`yvk<ZtQmIH_WD{_?yib1_%J3Vflu*Z(;QU4hn7M`D;)NoJ=HG?o=~t;g*wN%gv;USRzDADt#xm$7d_zoyTF>p-KvF^m9?98tur0tMk<qzMQXd4tTWyX<9xh?<<WJ4S7}TB8Zu)zQ|GW2d;r7_#MpB><WJyGpixH`rH<Z3O%=(inrFV8IJ;&w=W%)?>l>pZFo!oR_iZSDLoLsY`_B=hAr61nqhdDsq;@{SeRo*85O_#5_3(PK0WC0fRKU-AP-DSGSyIRP;mKYO8T~yTeV840PM@tXdOP?-2F6YzdK>o1wiLKCuZ<$D{ZQI<{9pPSu_QKP)QlY|Y)L#I2;{OHDi|H^@lRPrmKL|}||9a|BpifcY+dFLn;%O_>5_)bBs4tKe6<C?diL?DX>C@bDF6DH1Eml9co~uPk`}NNkI<hnZXd|}N_#lF5+S@D@m!M=IF%WVVkgG%@AX=Ym8gzt#3>Z*v^K*=eA3{}tN{7_Y@TYTFo>;EulO}!2pQS;My#qo?-J^(oCWt}+)Z!A0WB(=ooG)sLW2i3gl{}t04~a)?d7pAT1i7W9{>vyauyR}0nQ}YWzzz-5%$lB%Y$fisEjQ4ox9}7E&<vD$qg1XvsZR`Vob3<(^KK^9aprZpRX*83nhLF{z}!0jbcZ9qw1CdGg64He4X?{DfK(iunb57(Q90X3u;lZu{W34OVj=J;s~j}>UG)YgNm|_K>&~170iLfw{YC@uffB5+$UT@*Z5#|*EFj@vmfR3HgiRgKzQ;o0S@yy~WS-K@+lJCT<3bNWgT?JThj6)w3c7cvB;`q5&giG;g(%D&*G4qGV<4y)ND~}26h~9~C2SF@fya;dd8j>=ack>0jy@1ZU*~aWb}+7H7W(~}AB(N<=dZ9T=z#H%Snedeqe<zY$qnm-DFE{fudsObi4gzLoId>)uc6Y00zA09Q_bmheCcC!%x5&f7aV|n1<Z#4KUMLQ&}nvhI?v|n^h$_J<<s_%VZoJ^8L-2nkjS#J2n3_A(2HWmAu?*NagmXt7mJ$SfeL^Uzr44gTLp-n9Zgy{NCz>9auh4-u00<E*zGi}r`^!4jXCb{{)X+rIZAxYjQxG{o?&pL!%PXWV8*m)<wQ^Gbm%gVK6cJbdO_#REj@b1z%w>UL~X=;cfJOHWwvZtqiuHP=Bu3<jMY{BJcI-Zno-$_s-f&)2|YXMlGV(IQdj?%Z_c4PKb6>Lg~7>nk;vPlIYc9({YxaBH~KgR=ouuhBgeX7PmIPaJ1f=odLM4J#viK^#OVJ7eXn&21l@=E9Oy}{1fv9m75>_J;;%v5j4l*&M?4cYOsJts)`yFwI-QFMCyDc?ZPU~3pcZOKdiIyPE6^$Fgj`y^+)zz)M;v#Lyz#rS__A3I`Yz(@L%xrvW}=!kUwQZ3>Uy$mvB)DA?AaZJpdBHc`E;*q<fDHy4>BdGPnp0`wG~aC`+Ea4q&8ka;Ze)*$OVF8j*E~BCXZme!!_1`X;xM-o0?s*^zp!4V2Cx(#F3E%0?LFx5-g<zn}leU!n5a(4GkSfDL`vP_}M{mkPTM{#W-m(zGPU*i&$w9WN9c|Y`Ns<$GynOAOi?@=sV38{z(X>julBCT7IN{6<V@Jgy@eI<@j)Kuzc7pAGo0<cjDHH>jF`{_5Co{wv$S7pdIql6K1c}!1Nr{VtasZYc)v71HHw5!$yS(AultB*+Z(0!U{#eqUn!-wc9nAr0Kh@f*CB!o1Qbo@Su*bOZp{KJ{8AMRTs{7DQ*kVB@zMiKa89JB=KMcFcKr0p1lPUJTRgilbT<PDJ_T?bS>X}+%NYCq9tSN2?e&Mp(q9@4}T?jZtuZ7lW+?X6US7}F0eE~W~A9?T<pZ_q4<@hUnzMriw^&Q;LAuC0_MA(iuV?)Lh+(ahWMY+h&vlHL2XH@J0u1-GdMwF?OLr5WW#ej0dlD706Au7@nQt~*B*+Q35(_+$!`iOr<t>dFqI>4fE$zQ^lirMO0v~OW-+vcH4=0~L?g?PQ}u)YPd+Iq+EHShF(fk&2|3%k>V83{G-gtmGBi*D5o*Du(%8mpgUq;2M`YG&+;m9`O$VPs8{z=`61a+TnVi7z2UnI6qOVn<{B6G4d_dn#7jm%RPNI4t1{4|fHnUpC%E0qbBRt&`4w>n7c&JX8WejGlr4PH<e-%vP1$D?4jF3a47)5mwcY}53P*Jn?W4gD#py=FtiiyNMD`Cugp(|7fYax=F{&mSv08bez`<z86w@_25<HZbRIe=r}*Mnog>ERhFC#JCQV;zYmJI1XLLIHRJ8bc||_88+e70RnM6x3crr7#L`1lP>Nx|ZK+d0y_6mGS5XmJXmf#8^k=`z>!RO-+wPH#9qGoIuD-{dF^`f*2_B5xJi;mXv4_#w}WaMY&>eT5fcIv3>ZKM6a|;h|i%cc_*cANw~I8erYPaQ0(sLZk0z@vRkl54*`xY^`sADs}vk>_O-kuCs94Qar9KIer{AexD!U3Z!j1Smwp24P)KJN6%bq@Q*lbFZ#=qaG8N1)8wTJ6@H4<;u;QSCct_C$Ud>5F{NAKtk6^eoV@1C?jaVw9YgKqGh!3XUwJvmocdI59kTwwyE)`y({l1^+m8=`c`zJ3dQ>{jG3u5wIQ8g^7zW-t;G`(?VBXFQIMA^_l1o;ukW4&jN5)lkSy>`zfd}aj{z0z~aSBQb8qGksuS<zwS-nz#K|G>dqiti$EQu&iTgU-8e8w7|3+2z9%V+K6&05;;G_3MPi<WIAYup{Eb^bvltV@YAogX#(5(K;_?4o*BHY$85l(H~l`M%32}=T2GVonOm_gw@fqa$QlsHcBvKmA6|rtcT?*-y0=<K2vx+YE?`ClRVap`fsMy)pJ3MQTUGaTypD>s$uCs+kAz(0xNHWH8oe$L;YC`-+@tGUnBVNgJB%}@?oDOAVtY8d_;1#^^Xz&vX!y!UtcI>XU&<TfQh@o4k4tWC&PN&WbTl8WoQ=S#a3LoNu5>~mAl-H1*LHv^CK=>DKUN`GvEpY8W&>b&G5|kMD?j}mZB)3OW*)(sq%awQu{#7a2ORr$sHmd-4JiM7_h2bul=zF=v!w<+erFKSWRoSt}4)*_!NCSxl$bP?c|r9!v_RT0Itp6YB*90&?9-VkQ#QZ8e<d|ffCs0gO}VI;LGgQAf6G{tLfEF54eSl{IB{F$JEEjRZQ-W$a=FVIlO7<922t_=ak1xfMM;N3}dq2LOpTj=3~JZJ_mI<k*ZS;|1JFaL~*aGQ+xc)L^p^g3HD|@;WPaQwMWZNYzwqIAwM*XVZ{Kkg7kSl16eI`gaWPU0}<cU4i98Ah!WrMaNR6JFPjR510CD{Ey@I)%?^M&|L{hRBA#)}Nk_%KEUj3OtM8^deK;6^vj_o%8u?Ieq{tg&qlYp94c1L&Qx`8#^VWtMkdhlJ&LG4x|B){9S-8x{-iQ>L4+ft$^v{@&T<kyDG2c~3OFFMmP4(62Kd8#bzZ*zp19#M7EGz|A{;t>H8|AgBPR94b$5N@2l`bH>XuZD;;jKR2Nke!s9g}KD7-$9y6)42LP)tYtyK({+3i2^iN5O1zV<l~J7d-j)33kWC*I#{VOtCUWcyz%~8aAVwPBWYC%}k+6a}42<lx5o{p|9{Q!4|ui?_xR=ITH(-B~kLhXo4wEgR!ztX|g^PKd`C=(P@QGRq^v2rfd2kryn44&kL3aM@Q_J2Eh6AM34=$8ry0qAE2K2zk>qVU#6$$);&`_xDY5l!2L5XA%k#><xlfSGyMQfLjL442emEfFEWq23i%?LCb5Fa_lj&u+K+mzD$TqU4tG3>){iVJ#zxe6)}nm+6N5g)$^^r!RPeb39_4wVj}Y!4x{Cxpg-{VMPehi3NWL~@YTxsVqbsfU-i3s#R`AuI&UjQVO8PifVtMh#Ls`1$DO(k&{OB?>q7(jG?Se-<8=>@LVw_J28SM{o+9^bY3bL@7+GVcnSRYS@uoj+9MVB6iv|ggTCKhoR%pO>AZptnW*t!caRPIHbK7Vz%i9L!!$}r;mgCF5E`J~YsNtrnMaS57KPwE(Okn3(o9HaqkWe-Mcy3<^cYAwXQ-AVaHAmE+rt><!z4*{zJw$^<J>^+zQH&A>FHrFzCe_q!BOOVeZTJpSv;n0P%O^s_IEWW|GMTg?z2HXx1`CqAVw(6ykizV9s)EvraAskZPEyCX8PFfHgO|y|toGmImG~#YX6YUCt&opgLVcRwkkL*!blFfbi*lR;qDT$8_21cGzyeh}4no(<BB0;k1QCRqJmq=B|<{4BdI!o&TmwoM^6FZRVnRHg>EuFldJ>LqPFdy&&1-TRs`4ZTPnLkzS?<`u>!c;dB$rA!jyO4tXL5Ul*91-QeU0kQyvy$(9Eb9<8XH&Y_&E2TFbh*UN_b=m{c+s`@8)^=R>XtC_W^F<sB7EdLo+xu%bdAzj&gBTSi|(;-cO?<jGakmZf+Eb6e1Xkt!Bkw8f2o7&%#_7z9Dxo}Z(I!Bt?0`eR~_6bqLF132*(kk?E;Y)AU{MA`IBVB2(yx%vo7M*1OMne+qyIQ(RKVMBd;p@=#0ATJ_!JU{0(_#s8+0;T{gpBk;>vm8J+D+lm*59u8}iv6Z+Fa8F?DJ<tCm|N|CC@>Z_D`z8R~8c?x<{(-g?TQ`QNrda16Z<0!n&>@hGy0Yo`Fp5}nxGi&~ynS{%pJWRS8;1rWnrMe;k^8aKh;8>_sFYz)jPQ1pvd%OZ{363QENh4Z&*;HZQ`03REaB!5XS1E;38@yiOeW$IDe_xl3w^R_^B&Wa*5{wX?T=$O=?eRa8OB$Ye*j_rmR^Y+$Y6W5Z*TPclh8YHC?h+JaCb?WlWVJBlmb?+$+dVw0WY3^f(=YsZ%hdZ0$0D@ak{iMxq%UGEg#)`ZCDxQQ!7hs06MojguC|YgSjYcP{*OQND&6VXKGttm&O|%iX4e>F8sJ$X#!Lq)5|jn$U`7BrmX%{(RG)ghrwso!p{qQq!(?XU-u`G9!gg+^JsxchoyRj|M(Jl258FqAsWYNosOOjtS>=&NL{As7=6J#2ydYNxsL7wt`?U|9d-^vQT37F;N8j>*n=h|`m3CiDCXr5lj1HG>_1)(LfJ?P1w0TeE8^dfVBxz7ysandU&Y8>?R)K%xg>eH6v=^taBG#&$YM;`yxm3P{hcvQMoyWCMrlsQC#WR$&3@pkX*zmYEx9L0v(m*bUwM}iOuW;&)@#z}+x=D`Ry4u9I#zh?gcG)@pLF&8A*0h<JAuS-1<@@yG`rdMckIU552>|8yJ|Eda&>pf-YO?~o^C>N;=qtpy8v_Ey7k*1`j*;`()$td4IC-0d20xDQYiuH8`jK{Z<yhegtihwVltXWTP{|&AZm!JKZS{<z=?Xv)HkBpj5D2-IP_$Ya_lm~66^bL*3?jY$11K9aoy9JD7;NS+ofds9wew|bdjQCvqp=q`uRR7<0d`*r@5fLZBI>zNA3rWSV>*LCaUz0Pfsy^T5G(6gUjBJH&~SO;=kIMA0FqObx28Qm_T1vMul2ndHHF1m=(NLiUg7P@=?{?jmT*=~ttWFYDU%bz)r<z<6efI=AWS;AnvT%XX8pVM?9zft1yn^OgsYoAH#|qY!0EirTi_<&())CbFY%Jj5zdpO5@rPpt~fo=9M*3@JjoMz4=B8?dW3z^y2Qg8IB;p*zJ!4<mJeNx^+{gUd&_MUYJz0oNT19(ws;NJaSog&U<&O{L^)~LSJ)2W`l*f>aeNLfN4@GdX?UpkBgVh_?JVoJ=R8#nHq%a?7?Pxww$avGOX)B%bF@YYE!b;&yKv)ZE?u(~I>&*f?+zV-*Q&a`n8~tb)(sKG@DKh#GGs0YLRvL+n5%|R{Sk!kw{@5EntJWt<CT)QqCgwn*@h!#>}Q76<$SwDez_l2g=W(wS_N8UBVlhiDLS39d|*9l<H|y6O_9E7C9;=UilztNfLH16#nIhEnM!DMOiafh;4wEn(`zB0fKekDnyeRN(<?|=W9dI6uy<|PktB8IgXS($=3uA_Q$?*hH$<_w498KY9Q5kfsSD*+u{&)^LT=H&Gx?T`$j%`Sa^OhGf{O<m)>OhD8o~@T_ovm*+WvsB54p(!kJ8&neek+GIw=n_tctr$Z;q>K0O;K02M~Riu1lK_I2Xy4Vg5?ShE$_q2LuFF^eGfu7ZYdrKC`KUM2RPK3_MX8xg`%(=2ABu4>EYPP)&?#CDv^`9J&oU>C@>OB}OA&XlgE)v#YwNkM5<=WTCsC^6|orBJl4|MGw0iRA~3DxI?9UCw?1wL-skc5fN-u@lN505`H6i;@2r(V9L-t2tabxQe{O8{1>at70b9?^C=G$4kWP+(I;0?nTHLqtQ(0CjC{NCp_S~dY$b1p5TlfREa}Qvk4cj&fzH8=5HuUe$FT5;MqkuEGsI_6jaZ-E-bL|!?F^Gt1McNiyAJFQt+3b?xV4SGBVfFKnCNdRN`tV5IR9kj$>1FT^AG=)q6yk?vsG3hb5zuZN2aRaiQUy+iHNP0A;}>-!OBG+`EB^SwDI*pWgq&gk~}FYtL0`D`SrnO<S%P!L81V8wN$pq5si@kpkC5`KaQ7=gvAEdumIWDBsiY^kiOo<pu8&T(K*UX<CGPI-;A{<Zo==c=-$+Pzk8&e#&dixc`gV~*fSyFuvh2hi?-53g_N+Tg^0^9-3bwKF-g^kpTjUuq2P9Y_JuO+l$%vI4SEL+IDx1;W01EYbo}F0_K&C-c>kv%u+CiZ3my{1{+mEnf>v0?q}+qSeRlzZmCRZtI-{6Nqn}h!$tC+$I?_ld7j3~9ZTZl!ROZNq8<gxeIpS}ss}26(hCde!jv%6A>f1^728|rSObWg96`<97Rb<eBh9hP0$bj9|s@{-Sy`pOhQ4a;w2GpV2906Tyf~kgpXO;l#KQ}74+rweqUS+~knRUku`plgrT17`VhmRD9(^7?MrC`*^hzg<9c?3cf+@x-zRQnK!8I5luzhguPox$VCXNu4S=?HU%PfIhMwRBUE$?9H!D2_T63~UrSw6=G74&2uHw9qUsgb2;_AS_Y9?gbRc+Smm^s=OYQZTR@i4UIARf-jXcky*o>P`-s8@^%Lx7t^d6i=w1iK$d@uNqpMMIeu}jkM6N9lZ3JsF3R)O9}hQF!ju_v8j-v>7O)scDMmRbm9dt?GYhDP4u0?H1@Sf026Syquk~j91s-csF(6R8i&(+aBF(Q-`fXg%5VIB17Zb?c&TMS`F7b7OzFuY;TVBuvWMza%E7e~E*@vR(A(POgQYE40JpHj%7E2)Mz&%8crkjj_R2k@{1kw8W1-@P4aAP{4R~?k{H6PJ#v9gRvd1^v-A75!HY+G7lS+nnSxc43o{<nl05Oho|g2CMgO)_Et%B%^joVCiN_HA;}8!3sI@g&s8i$bQgpalko`b_+Z*wxZ-C8n|qhv6%&k0_?AZBMlvmnYM&S0BEIv)lUFZyXo~uC!b~es9HbqylE6w~+h*k<JsTmWLlhK8g5=vV;z`)G*LNwYjl!I5fyeUTP4?+qT)xm_8hshJ^F@Z{PT#bY<>iHqG;D24(~K<67ufAGPa9uhBhtRdR?R)rP+2C*tv;zj22Dg@HTelzcjN(03|d0uY8AoNq0}yqfZTImO5>Y#tPq*-;6JK_6QsrQ`!5EHs9LZf}K^CMvjC2mOG$9kXM#Xvgr;rk;;UX`aaMO!b<8Z1+-;KCj<*yghlFc8iuXc8{SH=!8Kf3c~2;>3|k-F)y#!Y^SOflt~6mz${S_WsTSw2C=w9mVBu4fYGzb_=1!IdUFHeOjk9^xH-Qff#_gEhXStg@}!qTMa-FxQ>7qyIFN<RWb+L|lgeRgQl8hb6CfsuX__viL@cp}OWLruw;qQ;axwv={9b2$W^Tf;t0#$OpxhFQHIg|VO?9X!Bnc{bLr~tRTQntYg^$r#!T>)0$3t_M3Puv{8)iuXPb{S%xs)C$4TpvM@%FvK)Kvgk;k%5BBhU(?cLn89Y~~I>{Bau`#^pqB`Pnr#$+ROts6Wi$ME@YtYC+z&5y9A_LRl8*t$5vdZX5brgin2?)hzMi!0MNWoU09D34krLR~=I9J>r3WE|4ylUDzLv-PjV^Y{?=9JY0p5f;m<DWZ@@3vhfwC=WBWF-<Z&UM}i8it5XmoKpCYDe<sZpm|7F>Z5>&(K%ywpvJ@QmaQw+O-XWx*z4xG-&ZPauNAQ~V39pQRMTYDAwC%dCLsAJBF(gQdO-|s)MYoFnAt1r>F(R*wnR5^9`dt%eKtZsh!maD%xI0bHCwF#xmT6f*iwUTKO0g9CvX}|Qz9_nZmHeIeU))+qY2P>KmhKi_q^-7|yUgu}TG~eiOq{svBc+8Dif_CLf^d&N(X=DN#p<!^w1}|qVZdJ@o>*J9gp5AYifrkjv}Y}6tQ$rq3ZsLUN6_Ld)Hu15Kxud`u{lIkQ;WRJzGKMpua{UVXwj#1Xs}o;gXQOhn8cP>JUMrZyt*RE;S?$X+*4|7A83Pb_z+((a!tK9(kx)t$$?{Ia7KvjVwf(qm78tuD;RTyoK`Hs%+r>tcM6FbP<XbT$N1|lG>FU@dLuJU=MqfPWdagsk&sl?WGi?)d^s_rqe--OU=S#gu760_ry3(Zl?L9yDj4_2G<_mT9bD)V=0g5fsYp~PeFz^PR*{Mbkn~%aw{#Q50;OrRbDT7mRviMzKdp5~fIC*p<I$r@1zL!SA-_<dQE<M*H6(n^DKRSH^BQ@=p;;L`U5hY551#=^(LjoD<&%7)Tt`aKkaB!0Bo{DVI*oDzm=;>bmO-pmEmpYrPUMqxNHD@3zJW}cgO3!Th_|N-cfh~1aWQQ@;%}aY&K4_f)FkwmYp^tsSml$EktHaXp}5`7X8AVI?+8mmcByBRD{Rw|3|!qvX>U2z{ubH{Y*RF_d<}svktjtj;h+NDpWSe$B_;>Y2cwK+Vh&)H(Yt|Nnn3+eXgBr>u=533geK@`xkd#WY2YwO_(oy{LHpisd=_hP6B+k&X;XE82z!-B1_u-wmz2Qeo+%Wbpy6kIqqGE)`BA126T?wjL8e485*j<QY|sH309%-yES@KK;&vOsH3}Jt&SJ5E7NEeOX{74qBm?OUM&tt(Coh$A8i}U}#e=`3<(eEct<r{_5xk|Fh@h9C=KT|?@w-gvLhhF4T7)MzoCyK#z~Y<*XXv`f&I2<GIL({HG_@0igi<>oc#N*qo<fHc72Ew_7rLsd*fG4}s)a|wI()>Y%^EwOP45iz;1+hPdr(iKCWi-}jwaaCY4Axx_mBi!8ub9bz|9c)ZBUJCryAT`TiRscUz`x#gi((hP=!z?zH%U;qyeY4`&l}*cM*#WM?cvAfku(^a%>r>!V0d6gD1+<H%dk~7ih^2Y;a%R!EkH4@jKbv7Gz?s#^OraB<Zrr^HM+b-f$+L(u3)nw0!rYDwN5U!LVChLb&j5xz8bcbJ=wzGHC6FdK=9K2qP6FJhr4l5kQQ>x(yIPRKKNW4NvA~)}3l`SnKY}!6#yjE*+XJ)7|o%E}`1_)N<BA66}1Ob}682u?emddp?4)xs+_`(aBI%d<dpSof5A=);i-c&QxZ0{AL9oryLjOjNOFK-Qi?b)q4?ecmUa&oaP;v)5J$Km5G)?Py>}fi6SoVxWGW0O%5PQ=b$hK^l)Rhtni|;MYJqxzc)YFij;MQ)p^crb7~fYIe-`{fbo!P8>zOcFuw<sxxoftiS>C?S)*DT*m;q^G&^YtDYMPVS~Wqw$MpIF{*iGtg}jR+m~YuuA6L0+xAPMhOS558$W%U`Y9pXEo)k)|4>e1MRb#YBd?<&=|F7=ZC4*ANA$5?a#`5UmlW9p|-!aIWPET?XYOD61sigzd{WcA4@OXiVa(+P8y)ghLZ^01Yi6lo4H}k>?PY=}H5e*-ZA&P!Oe~$=@a#jSb+P+duZS!t7Df*t#Tw*Gryi3eMsnXT-8A5y|^s0eALzWzBr(faCs1;9cYQPus-NfH6FzwvJlmryE<rk9B(+nTFjZq&Z>UV^D<0Z4eCtT&%NoG`_&(58!DU_RS@K{<xmw!+aqYKX2YkS0qOHK*`c@0UHi#_`T+`4PeoK@irRMf-g>7@(kSGj)&iD$GB8L<nE6`jpV&aK!mrek46*_ooH0Mb@U6|HX-=3@d)XrUb9ezk~AL)7}AdjX&%LLB$AY#k0{QNPrP#L$-k=k``P+uZ)Ey<TYo3h_%fDu~1<F#hY6{Z{EMBe#A4?NPbg(hT+(p2RD`;+h|$9hiZVVqxLsGJrb6AA!YVXmfCj%@Aa{`Smh$Q+HwpN&(<Nmxc&RfrPRvxAW@e#mJq#Kmn`h2(z4gUOWDof@q}@!ABR7wbw2}-`4s@539_%ttWY(mdNvZRqcS*adohqDuH^0_o7L|<52Q6W||G|qVU|^mAH}<t$VSUEKjMN)p(&-odo+l_wzQ$5A<{DScja5Ep}k-l`vEk{5B$X>30CYc~F+6j!)6!{Hmle*0nAVNp=+kLi`>l|6qy=S1MPi7J)?3apZt^_52r`mR*B`Af#&N-0bvmFhOR_TwJRl#Ni;J-SE!p>WR`8Ou${zCo<BDu$IEeEFm%@6{1DeyY^Oo@2Brc3IquZ-Xv0}T>M-_poo;?wyOGvbh+vUFCQfRDh4%#A|{Easu<P(mULu&<0?H8Y!S9i8pHf?OOx`ys60`Ci@`jT8`*!TGns_Qri^fH)Gr^xWweVoNmyTD!$oa7)wsGtD2nOnQ1!6Lcl;JY>7mVM5X-*l$_sFW&Llazn5Vy?RtF*1{*mZCb|8({MKG78L}#0CeQDt*Ba1%c9#S`fFO0~N%Sv1S&{IIU>ol7dMe^P7c5s1v3f^7Jg60I#1sQ}eYI)6;ztldilNS|yGblywK8z-fQr{902~A@0)w#0|ws!H0+dT^MGc5Iv1Sl-zVOEmvB7u<oX?i=hmdCUC{PM2FFLrAs+ipT+Ld^5Ln=mbu9<|m-?%oN#j3a2!Q?vZN<XNkr@sf|Lw~)FCPHzPO;bEjxFo>Q18SB~a2u0m+&@nY>qM@i#K<oU=V)e324Y~Z#=+e?jBEuYTi7zlOsenIG_hO(Y2NFOsTyi`nKYfecCRo)V0D$^Rf+SsW#q$aamE1_Pn?tss4oY`|Bxx8(;vza#R$o8Y;K}x(vIZfEbK+DZPD~nI4TwBQCEx<zpxdo4x8X>RY>KlBx;P|*dOK>A7E22yg-G+wkF5T$2BBM2B9~G7d6sSSFb*o9Qr6dq#GrduhY{M5JV7@j+HGdAY*fVJuwWEgzC72}k%-OCbua0q`#80J2R}z9pWD+fae|Dm3!D|u84NRDOWM;q76$mrInl5F75&&Jr$`aQ1prmuIE=S^?a|VBO^A_mYtYJ&pNFqT;h2^zmsb#cAOt1mksE3!>57g~%xf;4NeDs5jA)-)Bfz{Dv)<I)@I0F1$wRldk{bD+x+*o4Gy7ClIZ=Shdc)lXl}Mo<xyJQDqc!;~M>i>_sS&O4@1!7L9C@p`R8L8F=q|*jnq?NZPC?goc?9LL<*`2k|F5XOkF8q}c&RQL7i$~?*2a`CsdCLUwWez8NQXxh{9^%KY#YMtR!YN0k}gJ_zFw4_7Hnij6gjC%nK-HgT=0~D$`cvd=I|XQOQjbLCtM@Mjeq3W+u9Mk!+;9ONj!Fa9Fc%Kv-CEm|4mu-BmXzWNBB76tEifQO%hq%K*Z2?VpSOjd&@9%<gr>qjO0m2A3|{C-NSAq8(J*k!Z-H82rk6%4AYSmG${2%R|3X(vgE|AVX)`N)0JbP3@wbK$cjy1@=mhx>cjMWLIwvg4g@coxFY$lB{O3KQ7j#2Ff+{3W$wtbNq>9KU>Jzt2A1&P|2F=K7ELnFGgwh9zO}YXJO64Mx>cW3zp5;~)omxUsB3?wslpCN*gA_x@yJi>xqubv9{+FuTpY-3ZvPCj_)3$$HypzY&pCt4R@{=NLj7)iBim#L`^kho7l=UI9o;BQv!HtY$lN?y!oI@Jg}5L|zTIN9L2qAvb@MMn{HlN#C}w4W3vajWty~}6$2NV-k7fp6uB`@uf=@V!dDS`lN_WG#M004gN8`t&A`Hx3>KIOMCN%6py5BCaA`wAABlp*hy%6weYbp>)B{`84Ow3JUa?7vo90@8W$j>a8ju}vnsRJg));NF!<c}L5I$>rkWp0jEN$5N1FXIM+9SlsF8Bjy~=-&aa7r0))dVwqwsrfLp+O1!njpJ`J!l6nQSCd{AW_1T!8Ax=kvv5}Ui7mu7m#UjB0{JCX6pt{$pHfnXk6r5*NgPq;a~e_)!syXd1&_`yxB{^nGEF3_uTZG4f)-NZ8Y6+rs7k&Mnv+_x^nq_G#ohuE11q#dxE<P<TdxiJLPtwDS&su|EaBJ{dk3Qh%PTh{yICjk+W0+%d=)Dayh)M>ZsBN1X)em4&@MYw<2_1&&Pz*l@IZ~M$F<1&)NnPscT$mt4%$M$;Oc=AhtHxUAX3wl)4w*=pOTHDL=fsd#Jkjbn8pS8bs`vx#QBa?J95pV3bpEExJ1oR$LUmHHV?zu35%y8zV)A~+^f^?7NJFIkEj4j!)M$eIP;2{MB@3$4%<<}iMUzUg}(rL%RH3EDYc}>ijpDB5R~_|EyN}=)?w`3*LRYb6pDX`w;R9Cdf^ql!|JJPp^_XBPe5O~Vp{4IKhm^^5u-I9%>%J1A&pNGsN{(!y<(%^kx{D0?wlBwuwgIoC0x%&^@&2Ka$7@^7m729>h4B@maWWy%ln6X(k<_GTtidRH?ST88p|%r^I_G}*;>mck4z!bb$u?rthd)>EnT-rwbL=ru2_h1@(g&#8wBycG<-ukl7^EkjRQE<C?{pcrCSbVBgu-Oc`dlIgSzol7-dzlE@DP6?(6(p9eyi|rbv4`?-cvB3@;u$a;BBM=xvEbF(caG7+S9Oe{h8_k@GWN;w80g|51?_WegI{JRyq>|5QgfMG6kXl9PO4C!{|q0^GnX)Sou|wdE9-Me+*?b_0<pVIqlm3JuuiRLlx=J4RiQBGJ0FVgsIMtyR&w@yo8kDk$2&BI;UK?sp4v6UYVm>84HcV>nE3v43M9(Zpx=Z@VioAM>2JMzSB5r?V=-RWkgrjXxaZ{uJJ>1pIWnhe!j1B`F`ZN22)6=eroatB(TRK`=ZRP0jlwuR^pQt=G4nGp5T{3^t2+k8>8o1O-Zp(|aqLMU@W%U?QqTtru|^9axDM=oCy=sHGnFW7=zh@QwYCyUAm(HA%iVfHHRNn9rO1Apoi@oetB9=(#0KefQC}0!ji7^mCA+=Dd@&4JAc^uURs;G1$e95=-C7^`Tix@a`+-u5KLG48q@NgvpKzHkn{-3%k7IQB@)4|HCCXbE9%w*YRqwP;$WEL<ZyHKeYX7d6-Uzhg%h^nvORPsjX4)q_ZMddGfF}rZ3p=DPK7$cD4D`bFh$AMN_W<dgw03o>YJj$SPrFHnm_&eP%efjjR{k@)~QQ8OpTxU?YYA^bD})moj%%%m%qyDHXZd@+Guak|E4=wh7;sM46m-r7wP@vK<-R@ne!W1u#~uPEvSU3p_0TxMg>V*QalfG)z8qSLr~Yj1y$GXs*-p>Edm4_zHNJ)jn^S@M4u9&ho7bB1Op*M^^zUxXZ#ZwBnt?iUNXy`Y*kvlM|i!E6FALmuQoqq^1*k4__F=c4z69UtgYuhP<FzQ{Wp5*r6+ArC6m;aOG!-H!~}RFz%(v>lIUKnwkrQu2u)5LVQN1@W)?(hSl0%o+Ko?Jm6eO6$+Ae+<k|RV(R|8Vi8)4U!be%>a}d$p%7W&r1_)%R}h*mp3wo2Y-3VJhj-2cPX*naa_Ws8ty5oPB0$A?^aI}pK+Az3EY80(*{U@-$jjm0<zDW@&Qyce_yJT&%BjH7#qB9!qp{ft)H|!#J1>zoP7$l8Oy;FXw(15=BiSHG|KT<Jn_!vQ*CrHvGC2#2z5`7?^3cgjPp3b~i$iRM%wwSzk9!LPJ^%9TjHOCL>ahGgoV;-|Uy&(GR*{bL1;7Z(Hmc!W;R1lQ!@#3eP2nRZM11%A;oDOI#@(cB$X8D>0yBxan~u~vs}9BO5<*Arw4z8v1u3TbL3qif@yc!<0aqso>mw?<TB|!1@jRb;I}%n>z3fX)3SPrmZPl-dXRN_f(4G+^RKO{}&(sut|H324XaJBrah8-ul*(S8td8qzE~K3S-sa)~D4n_a-yDU+ca^R=x^3^G1p-s^a9@?K(Lqz%|2b8*RDIf1`|mMAy75@Plw0vwFn&xznI4vYK9$eCkW7j!4=j4>TDQl@BR$QigE{zw*!`wkF~P}ds*I`ZN7twGg2hL}s0~bL_UEm<QyEt0Ght9vqfnY58w`(+BS_zoq63KDPT(E1e=Vt%kW5#?N8O>F;ai)kFvszaU|$P@DmhUx!&@;2?7b?R^kC){)<k}M9}4zFawfFgUmy)goXNenfkVcg5;lVj?R238i**gQnN5TvLrIF)=q2+y`{WnhCRw^o9#_%X>+>bL`G+(RzQ+0_pK3rTGfHrVqM$l(ZHvmCS1<y=v3ua9ezO*E#*LuPBMyARfIt{^deC+2YGDDtD1TjQ0!P+WN4~npOiTd+ohK`A)%90A>W!L4n3RuZYQ<;s0BZcq)Zr|nEE<!<hRh;GiiGSEztLsdv#vD77SJZ&3EtC<)h1-lo#j$@Yx-YPVo(gqA&?@Kw?;0r<mhm7pdhYj2B=|6k)WES&!V#Y$uevkPVq78l<Dk$-puHQ9)<pDr8;)Xsb-)Tym54h#dmq%AnT>e0s!Rsg7TYsxA>m_&)^L>MN`5*`!%=AF^{~aO0P1>HsXR#WTZ8u7l0jOoP6VMt7_T|%P-OK_ltsaQjk+_JOZyjeAf`?7Mn#mw`d=a!4O~Gg^t<)atJCwPTM3ZZ{M4vFDQAns3FjJ&Ehv&Yh4kLK`jTZ-qi#VVc6Cf1mv%9O<8wW>748HT+4Gp<SMr>Mw!Xxj*>~c4}pYPvXqYTzCBvH;4wcUh<X{*@YP?hNC(CvG|7gOl~fF}`Sgb3CA2H-v}q*9<RcB5O4)!ZxMB&G6p776!UtblF|Ev0aM9K~!N*ca770c8-u8=8Hs?RMmY-M`nzHSpLuJAb2tB8B2DZ+0KKI1LNUIwfgs*d-8kEo$;rIq&gPN@nA^wa0Xb;XzVFkpCm6Z!##_;B4&>sdyLqOKpt6u}1!j~{3i)72ObCBw9j<`QY(tptd7~`(mr(!>M#6rRiVO+p}Hjs4(<+14FZxm45DRh8h*h5M1GWfq5xEVk|66Gj-nU<nTI^zATaccxUe{ql8B&Qm(iD24Z{oaZxdV(~}2&=t0OY~vXkpNy#c^U`{HP`S72io=E%dM6LQOS>_7+ad)vh{g!MTyano5--*h;-Rv<fEi;3u{3aMvVXsxu(h_;ec~J@0GvxK>^f&AY~r%ekXv1!tYVsvyveGQ`m`}GZqSmhQc5($f#0)G%Yf>fTBDvZ4%6HTRz!sGUCnH;sw-pjKnYYQ{=T%0nsA3&ymC_wpZseigsdfa3R<P1Ow3;fWCV1DA|vD<II%;7AGX7%N3*#Bf6>sSp@xVFY_P0uo4*@JWl!zo}{5qcec%ubR88(cVSt^al?4Qmi7>Jnn^1zd8Vt_kYdt`G6QK2@OF2NDeLtLdq!O+AIS$>UPlhPu2t^6o*{M!uJMjfQAB8qZ4WPoR7r~hU%^gG*Tnoe16t7Vs}>y%H!_hzf$g*8>MOC-W?|8vB7YAC_$`9?^_k#L)+%T<ou4zA*OKGbl)nYGLG@X>Bw}M){pN>8H<FgA=Xi5WVxBv_1n3195zDj~jAYFnf)k+o4hh#k(En#RGF`KtsEQ0^*S4Bs6f<xP&7)q&TXZG(!Kn4BsjN2+0I#JvMU-ZFf87h|I!h5jX=l(3x=<l_Qn}iXwKBM;0XNN+0J}wB?z3Bxp69B51>`*HCR3uDjziG8xIC|2w|wBy?-6`;((w*zdMn46VrAe~rbP;Z{+7oq=SWb_=epD1v{W^h3Au3fcjsZjG=QJnD;R0^p;#m~i@|{Rj)hi=_c)OG`uPbuFsI!CDKMl$j|#S<l>Xs@yM`#(N5~0$o$}?XwFnfu!D&5?rf31i&WW>svjZsCug5;umQ#SzSC$q39rtGfNUZ~jIf|Uo1CJ`5lkzXOQiX>IyUYMYwLL6Q7TbiPQi=um^0cHe<r&oy;h$(o^lAQs;lCZ$s?0ucGZ3s9A$+jxnfpF}AH7%?5J|<xzy_Ez{VQ(w)8QkV1y*l?>o&$aJSQC5>B8}IhTLsbTUWaSn&y}G81jX7T^x5r`#*v{nd1CExh!N-J=OU-(k2o1%)Ebsn(ukYZW+)qLrfCE-CeB)Hq<ih1B<SNLPm4xDElu$$2k2;>i2Z6A>)iQI6+T3KS=BpHToN-PP-rAyc=|*vaZUq*HSCwW)Umv2n9=FUR6jgWnR=l9RPp1rYU`eCIAfNRL0178c9jrYyK)k!0@d++V>`8A~TiY5)G=iN2#r$6XFHV*gW-6I~5-P?bpbuH}rQH0L`$zuGE5Ld%rL?e_oSvm+CKApB0|xiP%Hy;$s&osJ&^^;2F0LGfSVE6%3nHCFU^8cLBHK(dhfSW-*DpB$!qM36Rc4($n&o7FVh}qCb&e3~=IY2JI!B*5H6(myOX{DG^yP6ity8Em*V(uq==He;^b>Zi&u@#SD4`*U=%fi+s4x)&J+(r+Yl8mD>=9=AwN218_79gNzFnKp=FKb?JBUS@~j`Tc}=92aGP0QEWXzYIR6P$PCibV?yhVG7^D0+JxS*0YQMun_DB$2s4BdMXrA8RKy4x#;;r~|EHkcQlO|K(AxF2q(cPOWHt~Bf^&ey`j?&zKs;w0J$M>^J>-Kx5=`~(nIgM62d^U8id;$&FSI@x5vDbN0qDyxL)(E+Awjo6-p6jP#TZL?a<j`A<Ek0}3hO$2LJAbDh~8!F4>T65x#p4orU5Zxny=9YqB$@1krt<F{3k_+Y_$-(&Y2Rejkh$oGzjG3^7U?;<f~bV52GITfFXh}F1u5N;%#W0tG+c&iiZAsR1E7A+<d`p{dcx?e;9Gp;o9#5WS6xz`&8d|$bN8?PU-=^Yd6$7CnMyqAU{mgglliPI<EBof<4r4ybp=<Kw7RDF<AiTtnbU(e-hSnOeS#b(TA0}HZ1SAvsdW8;DiR2g1?$Lo&4c$vUt5rNNDh(N><Z1bwpVh82@lo=0qEaf~!KV9*WO^uK+EJOu`Jg@}68NBUdnxBi9ziWacnX6wht8i!EcM49N4V`Y_<UOPIFkB{wtl(o1f9fIL{u&0;0TlxHD)&Tf@VR(|%uNi?WyJB6T@f~h_Luk&SciG*#797pS>iW8LEz2T_{3(SYa2W1y+l}<9nY3=fkthPX}MG^A>-c>dch$3&#k`)DmXV{(q3FQyoTM?iOB^&J|w%a3_?MH17Gckdco9GMG3}E4a4r09kw2a_EVZi}3f)?A!lB8$~Xek`xvVkM|Ha>z)Z>NwEWqMWwGXFQr1ACm$k^jVmDoJ3%xw>7xJl4b`z{W-+kmP*&HT5fYZU`JoA!bloW2{LLvVQ3%xUklDH-zegLf5mk#LlPRn@|ZLZ#jt^iP?k**etQRZ^OE8%C@LcHoOcM)yym0(fObMz3%E7pxb>b0V81)H&Cu2m|V)a*2PbfVI>Tyc`Oyut!|x(f&wC((jq*XIxY$^b1{Fo<?OzlLRU>B5xAO3n#JvOz9TP!WS@Fr5DKJu*<{79YhofXSl|QN+cznf`wr{*wtupe9}&BK%@lM)s7PqM$vbIr%0gtMX*+{c1A<9ApUEXVlQHcyIJA9W@v7}CQ;cseE>BOvizC(pk((IeF}iv8P@3aZ8N<9}@Ti6>g}&gEi{n6*{iA3pTeAn&l|^9}ZW~jgsa+{~Sk&8JBws6NB|5(ETwghY-#>-5Kuyxb`Jso9z^q?3KM-QnLsORs9T;Z}ZF=Vr51G(nj6R_;BZrsJRMpPw91F-L1I6RvMt+YZ$hgyn0>_pEokBu5D01_t-)?{9c@_)R{eq<DSdKz9#W{lV$cU!TxPgDr&>68vaxaaUsX20@_9T*8qh8g-GB0H;3He1mbz@rWp_%9-daMrkZ2YAtm~_H+{NHiZAin{X;6I>W;E8N1E%J{|*#|h)bp2RCw{IqZh%3l;F)Y$TLu-HAbO)4oR>cpKc==Wxe8@7aG%?@!#OX>pMAZ`T$eB@Mh`Ehd#3u2@%W<O2UuZtnHbI?8H}T%Oy5#Tk!umJ2Lr3fnX8@6{4GGBn9pH0<mr@%H@D7BMZwZ;+xPcPYh!);Bm5c!&6F$iLUsXOjfPrW(lvafak%@JNpYDX#Rsa6@^%F?v2MF^N+_nD3!B!m^PD=m8G#M~CjB+cjIFo43Th!?{r<iH!cDWxud{b>@7Skgv@53HuoRrgGK_S7o#Y@Vk@!xF9mBVV7>+?BIlO-~4cw@@soikfNe5JE%>6XOyX<po9Z&U`M{Vp*YlX}5|5S6499T{tWFq61XG<rZB0e0$(0qPi}NsOu|y#{*{_KcYb(|bRDulgbVEqf+Br!LDU%NAeIl7O0$fcB+p8PD%Yy`oqqUNYY!Sce=sHG!b9{7(<+vIgp*D&^eW7Mj0lA@qoc>;oPY`)%)zXx^B@XA39J0e(mX3T+6#D$YicsQCTQLH))P)F#E;ybojZq^N<}lMk<>7ftiRkL&N+Gz!}QOGL`BkjA{uIt}V^l}D7jdAQO302q9T1;5<hamGcJA#u`~HHxtqx^5ylnJ_GlD>yC*g-lzS!@*C#SWUaQSY|SM#bEQr5z=Rk@S~meYoIq%DiBSc-jKF}oXRJ5osttT#KUPd+#Zu}wEBzuQN5A%W#ATxR#%9+jzhLB7u?5(CWJT8qXA%!;L-5*7#`-UHsUa_Y#P78eAK65*6jyi=AbXwp=+R`&Y^)o)?;la1sT%>+B?db1uNv)5mQ2P{DMG1cNX`WPIztHoQ%{a3a?^E1C5FUt)enVFSJ`Edd9BT<O_<YC&@rOiiF7~`)v<i!-Iu=fM*Du>*+SG)O8z9+aiXIuSiOw5Iyz=*nFIv1I&Ao(%_@TuNrlF0TaL$wrs4_Kqia|fZb2zP(}6Mj8_C-HmtM0Z+;gI%Y<b^%0+@*EW!Z)u##ofr5*Sg@+d9}`k8zsmz^*9qxCEpQYNMAxp#b@bWcw(Mut}`i)ehkOW&((ptn~sC2yeip<1n#f9lQ_0nINQ4bW*^iN!g#4{{+bwUc0mip2hl@ctv#nhOE+yBRG?dP#5!C*Ix!+t%Ezd)JvjOBM~Ju+SQW1esk$adGTi`zvMqe`G%(z2_w-N8mpu|CeU}pYULqo~(Nx9I2Z=M4B^a;qsGfC)Pa*qw_!}Ui!>ci?NoojZ#&(|9}}vm<KF7TJw&U^}^P7l<#KZMC65so$)0YI6yX_Dr^gq!%-PG7(_QKrx24&7L5Hzk<#e+^w$Xf#zC_t>U*?&Y9Mcy^cHKrzAl<>_86D@a-<4dQpzO)sTE&LD>niG>Ui*AcQd0t4l~_0#BZ~FY8!i(eTKD$?l$@8v_MR+rSrRh4)Ca|+(^<;WFpq<Sqmr#Q;gEc{0ttLu*{^EaUT)<L3^qXjvh9k;n`<Ieo>r-EFUg{<1%{qC>IltX5$iZe7#}0>0u(j2}2)x86nGGJ!(CbjM7_|P$!D`<Pd|HNaDdm7&5z=ANrY65@+5Qk#Io0M&C@<d`ifJQvHP>YuPrh9*=ys3)CDBKRshDHOzqQRHja<dQnlz{)NWh5YPpsyT1gV6b@fypduxThwbkl0(*H+e{%}2CM2S2obYg?2j+9^6_D9`kgf;=Nq>fXvp~M+kKXpgP_`MdT^53l8aDA69Z`#u>PJUu;)q(rgH~pCG6QeCq!S!flIcB|%Gj|sg=Lt=417!)g&QHhd&Zg;f}bI)U9&Y-?m$|PX~gt6`zkajfd1B-k_Wps1z+>x06*^rd*&tSi;6t{^F`-}>kAHqH(MoOJRdQ7c|D(|e+q4KchvX}A9Uh}!jx>psHtIv<cbp=m%wwi4C{?+;&{`tcIO{Sn(ya<n#ZGCr(It(1gA;y4H;ueiW6!MVMF*aVt@UZ%F$L<TZg$#5VrT<v=+Eh(aZuM3KmE)YWg-s>;s4G#k{icVDlYI>4c#}PT^;kVs{~QvK5irrvyPAZXIcg6oZjV^<oyOZR<LmShYMNRX&*Cmsa?<ZM#&_VK~LQ`5{%Y$;O@1E-yzN-R^IdeMYLHDE);mZd8Bv1WKLt-)Jv@s-;VC6KaP?18f^}s0p?T=aP)sfTPG%avk#|<xZ#_>T?>vJ0n*S`#9Lio+xuO=xo@2iaIW$Lf+9NKHP+rJ$<6wl`^JtW-QHcY(gq@!*K5!N9Tom20$s3c4`flE2_qd9rs;=igQhKvryzTmZ$Z=?$Mhj><>MA0=24j8O@CZQFdVQZq+LItOJu4YoB5dr!-&>h+k}N%C?PE|K)?s50{#8M=T7=U6A_xXEtGt`@^e4VIse4-x?&gf|Na?-2Wq^H$<lWWIasu+J*Ywc%wBcm_+5TND1D#4j2H~O8)&b$t$cH-SUpSc|Oc?f--&$O)rC^V*MIIR${_@n0J%IC|G6{@*<qgfD}P-%#`8x<}R!^9J|II1g*ev3OQef`)*hP8?Y`^<TIoI0L5wf1XW9hn}XrA^wS{uO}KP&s#<v4oyqW&oz2Mh7lwHuhxEr0f&)>zSoJ)ILpQwtR8R;cvzj-yIyi=Nf!`^%0jwx|HI-m#1bIHK1uZod^K-mwO}}Mkdy(X6Y0a*p#5!^Z?Y$Xj_?Szh=$B~Z06}n#L{TdLJ!6ifu)qSvv9ibJ4R9W4$GOHR1xs+AdpeU`p#q{1K^dJlcr=W^AkK_fUP6%u@?_{tN$*Z-tL`B*4VcAH{1|qx?p(02bOntHjIy48_1gaeB+edshD@~HHw>y;dhORFAs+(sP~A*L3<Nz`@4U-XBj`CCg(>6tx)nRo%h)6I<aP%Rc3<r({3JZVnemRe<2m=1>|T?Jhw__&RS&MBN5#u>)k3A;Xi>>ToUeAFab1btTp2DfY~53`PP7KT5)(*UUKm>pIZ!^4SeiLU6o(O^c0$11ArkyBDl|mvNZ`J$Jteg;PsTAb7yXn+^)6RoVs(9=slu%W+N4lvWm1RwsY)DjBEQm#tzNNjIZJR|-zP{n@khb7yIAMMME-u;Gp+rXMM0U28$NP`qUP9yD#b@^QuSC(<5QtBx6jvgT1ahh)#_?Z5Nx0LyXY;&q<h=QuMcFtp$-mRA1BK#?k!kLyAb6G&s9Sj3jGzEU`P;8K-^-8S&ZEqN4up|GoFlj60Ipd0ya3~_KgJ|-n`riJKtwCvKbdsYRU5~h+I#A4_BzuG0PWAxh!nj8!jXCCqj_MUjHQiS_uwlN#nE%$7dGqk)dLHA8_jh?l@1hWcXBmmWn+k!3nfv{K>}^*No=5#z!_c^ubP&>K(5pq|wi?JB)wsP^5gb9_Gh6X{apqV^LRlx_79u#gsaIr=(lS2)sxGG(i4Q1vx_QCrzY9G~<NQhng{oaVjpf%I;H%%uL|XF10J>>8qPdWiTwFgqRIWd{{qyGggvz7qEw~m0Rie>Np{0Z<vJ#?;i3cNIXzFGI`kBwF;uKbcUKU7c0_S0}*kC4t60;K^6S-RWRCnM(Glw(9{~ETKKSPFTUF>T?Gu%C<0#XUx2;8WVv3f6}lQD1ulF=v|?9^Ps)V{l;03uPSV4JWPr|BSud(L?g;%CVfhs04MGL%8={#?(8ReEwh9h=Nxe`o;1MGIYm_^BjZ__|F$fC-oLZ!E#@TiSpDsZ6@!BTcNfeyIZDFROdvPGE3e?h|FO{V@*n*aoGbH7$^uX}Rv6#YM3+3hx_<<D9!=ZWLo;LuZxtq6mSYoFcy#jl6=}A_BER|G9-foWQkzpq6<A7uEO7=n<G{(8P61uB|?iG9m2Fc6mrMi@_QJPXRx_M{vjxr`PP`1z&Dve0*!1KyK0&b|%!m!hnS0=PPM5D_pNAw;9=Z8x_%U$QJE=kX-3g2=dIoOAVF%}GIPGb2Z=T|9VwB2VQN5~UsP1+!UK>)%@P;Ck7-otk3gWXANm6J{+JWvQKWb-}+M{FTQ27*YZjn6u;N<+gbtaOMj53vEQDftgxY*t4#2+JocS+**1HD6->oQKeWi`5WJnzN_+6;U2zk~823V4~y#s@Zu=Ji%skqe6j^+yf4>OX4jpjXFY!x!7}a<sAKKI*GM2B)u!Nb>0jX%+j{L7=Sv?-Lv&IC|~ag*-Nx-kys)dOuM;bW{6}U1DHqgWT_KtE_MtsJvv08DuzPsp3Co@Q~XdHY8nl(I%H<*uq55(8ZcizJCuQhEMy1bUAzsY9d8T?CH|TVFflJd7Y7dD{c0{NY_K_wkD(tfyJBKA5l0I@xN&263W;RuTa<y$egwE>3697M8@1=RD#xxtzL`c21dKb2^7TRkY-wB`Ne%GaF?`Gr@(T)MV(}{(`!D034X$n+&53Gz;R9gl!*3T!RHjchsqTRBX_c^>t5N%1E2;=|^EB8_69_ttYB@W5aOEcOhT;HVGY^vqrXYkiQMPp_aaJYApv<smswhW5t<~e6*^3Oh+*X;rnG<m#LG<m7S;yDX;ajvprG*%JNC=A}zgPn{cn#Jn?)NIaJSYPkC1BRY?%Rp|`5c9s;PxqS`4Z!Rx7q-qP`sh#-c?&)(GRrFqLB%es9W^^j(XHliE~c;8S!+g#EkeaO*%?t4=gG#ujNgup<<rB5}|Iy^SJ0G<iAKWQL`y-DD_*}kU_dvI7L`Au{tcViCaEo3hcu<RVVmSf?h8@8nw7mE~1c%zwjkkl;w5U4(G1otERyC`~n%Dzcg^Vp4I*UodA3cOel<!z*;MfGLx&V{c<J#e|`Ff1d6jglA%<|C2DvHS>QZ8Sj=R|*m~(lAIzVtYY5rp<fVoHj3?Z>+U(>}e*KtJhG?NRnNId}1r-x?7zke2ImTku+H8faX>W0}`6;q|yMci9ctj4qTYH#90kX*xg_!ABaFoa)-s6s)`yVwB8gF!vEb`S#DYpPF2X-6gh~2bU1F@kbmhjI@V?<Aw33!z<NgtCbdTdIt-*4Z+0g?k5ZYB4DJZ{=mZ<aFi5#*70%|hMr*D=W=HgApDY#3gr9;QbPN(sT_kFuxPjBJq!1w7d|BdAClWZ5Glo=(KTpK;99BvrC7VT`Vf33)5zDn~ekfe3J(7dH<^*z754AR!ip<mMmqdhT8cEsjv#A)MkaNG#7mI**Heoz!KxQ$fVYE<bnV?lmzk+Klc#I|J$6M|ZI~g<7Bhu3Nbp9j-;ZVlY^!$Yt>uOhX78iuO*RI<=WKd-DlQch7@lxC~axH!bi!zjP;|3h$-6RQpI=0_E+1!5a2#9~iP504bNn02Gx-X7&yV1X8Pj#Cf1_+6nkH{tAffjRTetVkg8Bcl}4uF}>TUjSwV0R{b0UCN%4ubZ`&~(ui-*zpu8ANQd`BqX$&gLI`14>+~Q)IA66g$StY|kt;w#=I?~AHJd5znhgQgZ0_tCVWE5alO2f+Yf{<0IvLy<C#c7QOC6#70I3M3F*uLz@jIqU-(_-BzKb9azGLC6EnS&uI9@o^vAcrJgdNz!Au0<lkFTQUacKf@JH{M$|A@8l@@P0RT)PNSGEJyUAVAo2yD#AdW!W4P+HjUYhc`UCw%IE~*zB)6UP0U8I3U-v%+7QXeKweW{Qgko6^Z%bDx=>=%~5DNEW@ur`D~Eu2vY=_D7gm5(GAoIL)tQs-mg4ZVvIT$p<#16&=$FJ)yMVa`E>L+>y+15wGW&#>cpNS=nB|^wdIVJdL1pJMXF}>O%C~`Ura58DZ&%i3v}ZX$M8R5UK!BReU#SyGm<U5PG$<cMj%fpsfd7dek5?F2h#}4{?>NW1lwRG5&r1_9mjAw1X}*M-a?oisL5xNp4zeY(MW5!wY1Pv`k6^4rJ;sQ5TmOqYizR)Fuj!%27udn(5=CMLGe!NrVt1kaA+E~a0<hDPeO`~-Eug(w={0Dl$wgtUZov+8=5u!qCzqwvJEcM1<LRQa<}<+JWA1hRX;Bm8-_VJOj!C?N_sA|t0)7>Rz6y_6QVmRFY=oZAe98xc{YtbN@ig*k?FKmS&bzE-Yao<tYcxJi}O5u4rd-F%C$So5t1M~+X3{2(Zg}GwHq?O^Wt^);DqhfdLd%X#OT?+Qi`l|^U4x-%B5tApu`GZ5`(f104y9No3{I9LLZBiKTG<Y{Ft|*VR&pMh@NEx6Bt&d-kJh4#QP7+ABgbKl|A6S`##K3OR!jS2@m&MHK5V(8+QgZhf6YRevi!%x026>5&)KffS|X^+bv3={7F%uiy}KwXo%b`m>mZg0&9a_h<G#zd3nLUS=Dqw7m@H-vNCbkU!IRakk_#6vC2e}s8rV*Xj!s@$pv>P0)rF-x-aiNz<NoL|J;#GY8$$R!MqW%w}9RP__OjUD9|r^gHw<fCtCf=QQ=05J*+Qs+w~A=1HB9~H|Z6Ms30Wm9D_>isD&BO<u}0dmV$Wz^8c<V{WHtAHLeyfAVF2WOY(Dd6&BWTi?9URB2X)4XLq96N*TTXS$>VGucPZHOA+ZjDaGvYq>&D%sj!aqc$vHgI?p_ye5vA&97GWd$h-wqrpL3oELZkzFcR4J6}jnix86F;VXHy7=w>ergU*WQ`+5e<ewO*9#y3FD5Z?mBWbbVBR=*#4rY$oYsMNan#=2@uGIs4<6*j)7B~G*W>J+Nw@S}3dHwpOw=(PE4MnXTHAZgK?Y{L^gBwjA{p0oCLP9w_a1mzDevfz3{K}ZJ8|L)}o?ZQSPDvDqL>qy1QjD)y$VmaWzADSZInJwbzi=c4N-Wqv-XE$>&ovJLx=pms62j*+4$;!>>QGYqZfJnx9kP-?-H#T<$qV)k!qOw9MGwG0ly^n=O-i6pJ>+mMmoWv!Lah*BOVZHCG$5wDyVz>9nD}TEOQsAdKe*%cZ<Ni<QKyuXtXX38Q3{qbDRqx)UmCv3pgwO$Z@@4N)D{5Kp{Igo<NDx0Mun0d;0;d4I0-Qj@0^9te&sXPH1!kyTu8zJVRzD@m$<<C?sd+(TJ`SxT+OHeSG4NRUh|xqH8Yn%U6~_t)Xz1p4-{G7NHqa(wA#<W*$EOUYy5v!4w*Kn4kfLT{jPN4Mv176a=;ph>a>=vMvr%(NBU4wU&QIostgIYO^sL(XyFgzS=_&xzh53_xQzy5vodO_4<BEX$F3EhAzM#LoG_rCJ>JbD`YGCXrHTS@({#)>u5w8^^(L-2$w5uEZnRI}+E@`13-npe7VLORZr$ZRp=Gu^LKBnNphbsafQRpxcIHfs9DS?h=BMMIo*RU-MJ6i8%9TC;d4cTS?U1SU|M6J*vOkBE)QK<BUj0Me&;5whVb<x|flHv&<qHx@#p(>kixMBqCPOiQEi#H<bka!<f7bi4niu5E^R?Kj&1263G4Ec|rnzY`QNc<zWm6`%_*Hfa6-h}z>l*hzrwhF}@tN~kiC)sh<3~)J=B(S15*|h&)HMx#pt63gV5<DVN4QLXohFlVptvb+LHabsQJk*^=r&4C=8pRCirPyv=S`QYQXNmnyxDL3(<q1E;$O;#gro^W1!p~KF=mgx%w#eW5?V)amZ&yoYHMS=lvLg|3s)1AtQ@EI3XVtBs>n(^&EqQUxj>U5P#%;DzF9*cWRY+uGmc5u{#XTj%(fLDIt?Cp@VNm8QpY7UMD55;g86XNXHtc{R3M*>Rg`H~N<?gNthk^5?`~2*BAt`EO1K%^5xu|th<BC(g|58GvVWQj#3DO1bd=yh400tB5<f2d8>&PzL%J&mAk1}$F5@2na4KoOT+9@N`+YP=kinz~-@(&PO9AbZ-b5T!n^<==KuDJLvABUd)C@nF#+@s<2C<tE1X_8crzI+aHOa80|1BDxq6)K<{Tv&|dp}5hLpC3hrO|v4IGzo<<3+&cY!7%XstaT$)rZ%c$Nxl`nDM-1Ji|{x!WJ|<hT*`cGHPWri2AKqAhJ6oI)sEd=3fi?msuKwkdYRE5er!Pgq+*cg+h$>!sW3$(`}X}uap+QdGq*Mcev%N5Smspwobvu}<}7bX*yQWWA)_+`1>;MivgZV2%rN%(l}d_C2dNYF3c?Ddqz;vmXk>u6jw5*Bs~NLy&?^8V;Zby;PHS63k;&mj{>ynhtZK@Nx~l;Je!`KNLNgM-(DiG0fTy0*(zf5yyY7l27JLwsrA?UGvIQ`f*x4JneXYV{^`3L?4SshNq(=*My1xVmBbmWv7k8nOgmIhLs-0KHRV~TSe!7IpdS){yqYqhk9U;aHs=sYF?+(gSWtM9CQUUiZ&HrgebRuA!SVO3onUqB{n#3h{V0M;y7>Ru_qI8JS1uI=wlsd{P$p8^s*t4pPAsOq#o6De913}9h^@GD^Y6&c%6f|?JQjAy*Up2XFgF@QGi#D$bb<Rmm%#NrUB*0LSIA}~Ne8v#35jfG(w8ubd7x>!Aov1PiVMt3XesJ-LoiRSqxnWn66<o3qLlfI#y#R$-j)z@RP-9-=d|xs$t8RG1*RMz;&ukzhB__TD)py^K3{>SL3spV|GFZM0D@CXgpoPKPqyUXHI89+23D-lpGSAN&WA}DKW~VX55_+Sx8{CP@9h#lX*mQ^}#;0a~FS_d#FZ~tRh*Q7NVGkp^Igk>TB~H^h1oQnxUXj!I`ZuEkxTVfTh$y9tTN$K<2$VEpeh?fyQDqrJ=@fd~GDEKrQ3WHO_w1!s!#{9fsYzMrY7Z7_PX_{qXGGEcOA%{RcxIbOZaP;`E+IUcTniicRw$<UV6XwZc$JsDX#MSg3X4v;k{iDM<zL|+1_RVIhw*4@ij2CCW^Pnsg|7;T94^k=sk+>FJG@*WuOKN|e3VkWX2?zL_&}3wW$WhSJ%~vv)74!jE83_6o-Eo$^6|6ng^wRP!htJe9kxC#_ToSR8VsLv<P!Lztiu$4COa{bATIab|88j=<PTF5`ABfBQIM9AyN|12^R|FqR0InR;dV1EX9ONf%sN=GuGy}c(nf>LJYiqA8%Zl1)wpNoS9sM#NBjTgxxtC|$Rn=E+%1~c&(NgDD(4!X?Qd0F!{AB6k8mbJn24Z)zjnn(bA*Nkhr9`oObhr*NK|iqd`l0k6LgLLUy+7&MMXu>Lzw5kW41Kx;1YsC;-Q;e*<3w|Hx^}Gx76ZVe*pj=-?+=MVqF(Bfc&Y*2^YW#V+<FN)cDy=55?@?5T^YQAfnSf|1M>&?Ywlc>V4S~B$VHBhYS&HzEJe1t}@8?pu~igA)hI-Q1FP!O!NtjzY#=r#*r$7FVXPLHP@J4K$?HB8Wq2yI-BEy9BdlJH^DnC8U3^U^u{wiFgPXdS(j)`hf9y4zUY;uWLsw)jJ0AetLly`|A0q)rY=BMo1ey#FvLa50uzM=2fw9S0#su>FH`21*1T=(g2U3vlWB6j6Z*dUX3FLWhTww3`hHt`tLMgVf=kFR-n}D*!_*uB?*y*b=40ZY{J&506vRkTsTraDZ&MEwe+#Iucarv!eC<+~bKD9HCtExJ0GtwaT9D+P=%x_!n;VRtyTP|3nA6cpZ%)65n$*gSCtKjU0wZWNZ{6cJWbnL77|PiyaSV>($;*2TYhY4X0Gmq*<)KETD&j>Ht`H=*P)vH6<|WikUOJ*84USjPnT5#a1BhuZl20?|m?3crOf1swJ^z(I>-ubcDamN0i$1y3%f+S_I#KU6L1;Uk)FWRIZ9ZCxzRoKWQGj7KFSIihHwPTkTQ<8m&Dve`X41GNhf58!UE?RY3>KZ_=lrlHIkJ(%Bnx2@0w;~m3<o!Hjm!yM4|_r(UF`PO!$WM9;2bUBb=$c^@kGWe+2r~#Hg8qo{>c3RRgVhln)`=3S@o7*pG&V@!|g}pUX>SC!y)Mm|6&)()Dp3DNc_A3kd?Y{)b+#T?K40*>EfA2@{`mC+6CgXU;Aby{9;W`;c^EmEU0wyOV4e!e0xe?M<TM<hy|h)!VE~%vM}COn*hmp^=4bX+pP&$`A5g<CKt$Znc71Q4KNKw;vd>D1_=@(l&K5GiJ3sh6*p~K(!z%d0A<rlwDqIs`ZwN1@atMTz9k^YKF<0=JFhk~2{&k#TW3K~etjOulQ%9!OA%w-fg2|fLF;v(qe~t0jF=dafebeeMwKQk6}yFF!p>W9Hz*YW$-{rf2&I;^*bu`sD(^l-JtpRIGB)&1)3l`rrhrROSdobG(hkiX;R`4L;(;O)PKY{gtGn~=gipICqnt4|+S)T=y3+uIZkVUTvW4;nPtB}@6&|ea6yrP~kg<<XfJpN^Z7RNOGV>Y~Sy9Xt-z|0hk!#IU=6mwC7-{1JFiC!gNW+SfW-TyA<__k!>Gt(ntCKka14%y4RAp2g?@;2JL7?XyB(sU_s-RTb5d&ykI#Jz>8h*24rCsMO22KTIOtrIhH~2VC4j6qv&Gq#aePJ$d2k&mwKZbsQ#%#QtHDIRj=DM?D`37V){AsF;uZ$)-@N&z?(Fj1IxI<kl5dF&VZT_0981S9OEn?(E^6+XWN@TI_W7-rxB3}dj00-4z-e~e8^Qt~Nj_jz1kvz?}y7S#d%3TptH^+^2_RT=T)Q*SpIVPSZp1d~ekMFSiW>@@o-$4f{&0>Wgd5BCeuP=os&BT16H*<)e7e|Id4_-c#Lr{8{{0AQk59qj|V92`CdFCKaQ-i_Rg(xwCl$lJANy4toxJUb30*yB1-`?rz&#F#yg<nYQgw-MsNSmz(*49+(ruZV*3y4{v5AYBFI*l$?^r_rH#;k<H#m7+rd5AvnJ%C`=tOftT(GQx80e<*yzQ_4sv(wOIiLw<$|K7IWCo($(uA6CsOD}hxMrBZ{h;hF)RSds4O?6Qv-GOW|NS7!3kc^rSeGL|}_^@ja<?N&J18-p;ezh=#A%ENhG4bPoSm|r@X-1p+KH}%ePusOjJ}x%Wqy-sdal$mjN00PvjVR0lEL5>hLSdj3%|iY`J^j$CW_|}!moKW0{ON#KxE)H>N^1V8W_B7KG^?;~CPM{MP%H!#$oOE~E#dh8^Iqg$tIo<Nx{TH$deHfSdH%Sfb~V@DbrJi|!zM6KGSHgh7S}X0j#S9dZ%kTC>E||@mzGBSQ)LdwW0df83@&v70gPArypqz6T1h;m9t&FI2aP{<Kqgi33sQjNP%tJIch<;&UW<DgZsVADHwc`jIbDGXHeYY=`TC+H6U_<N?g4T@1tb%6=t@Y75&3fQYK?<@WPxxX-jZS}VZ}-KFaOlzQ#`+tf?ADg?o(Ii(<`4wcKu=SMlFem=O5PyNcwwhBQ5{B1=}bPUuz#RWK|JRe;^s{=!%^)E!Dg~Ll!{*W6%hYWL#V&VmJjVYD4VRUGYvvylnZCHsS(bR!i8OT<nNF-P!3TUnSi#%|-}Ot~;lf7E8gsXDILprn_SjNL>NJYa=URR3o!r%2hECY<Q&Vd=LXOw$DL+4R8FCU?Ddu#d!Pu_nIVAeU2A>SwG-lwRy6sJYrsSHz-kIl^F!8ShuRA7`xE)e*v8-iC$)<Bk6;F;8vT1esy86+I7ahO9SBTg*LIX^#^Mwn03A{@qH-K)U~i(el*viu1eeD6bC$?bUoEl_jXO}-ghddp^9uQ4AHGJ^FzEpG)@3DFR7A=Of&`46Y-NDdrA99qLO5TAMW=E?Sx~Nn57TzjU+IM>M{N*UWvO4)K#~9CQukc<mtK=Z$UFXTiN9afOI7BKWWD%H<da)IU<m2;q7q&CQn)biINtWci}cWZZv?x+^9&#-}(Y}McDI&WkR1j8IP*npz0MXF=90=pd;@nI*=-m6f98U7`FlYEt+bnnlB}zX+J12CK2eP4YP$E4Om~NemMdTJ&;jM5txT=DjKq!sx;KEd(-Ss-{@z%$>VRdQzK<zGZNOwO6Mp)J3$0!muP|eUx**oM*;Q8W4ODj53;bnO^YhhIR}xAXRXJWqgdgA^b?TTx08^iS2b8?n})8f!$Ggj2`Bw8U=~fXfi2Nz90fu)tm9-_$`yTd28LI){6%{r%z>hjh}i5#=f|z$cWgQWfA!;gvSg9gp^q3RPs?7&83*qno;{*_L0rh$9S$avTjX~tkN%U7QLvj-azzW`C&2Pp>@bZvrbmR877XgD8ketWpuA`sWvI$r`!yIsf#Q(P32*r|nZVc=uun}+MvmBU6`ei}TTh*wOeXr*H_H;<RmD{j<4P8703P^GyQvONUy_WRF9OKxA(`S`SfAD%84<PsH}7JzJ;}kh<RW8Snp*DE;rYJUNoXx1NT{yQW%6GOeV8QCB$&Z`$WE@7HNi9Nv+h%rpyD*PG6vSn%<cwB7KA2Q6FFEsGDYE{62UER-!7XY5RM`xQZ<?BVP)5yP+_)=wb;hS16M)@#_0@s+JH!10d^HzH+-lsbH1okpcx;$@DkUy@NbTpeWz%Blnd3ug!VbW9kgtkPK2CA!4mavf6rC>7ajHZE76qXLz3=$<gaI<(Z!l;AX8;j_!k~86)J~Zvm;=S%i1EIa6n69cn`745O}vm5f+nKEdazAEdubHBo%hI&l4F=S~Qcgl$oLWD}G73ymzPM-Xr8sHNWwYWCg=c$)|VwA@C`j(bYCL663_!VXS7VG#>vC5E8B#zC&dNZQ-!t7r(+Qtal`7guIK#4g}%@9L22xaQsKS=)Cc(xT-tpUjA!{!v1|E1MV<lNdY4Lu$>amPe%rM^><~WMD^cZ`CWDSx@hDx7g8^iT~ZI<6OKR|hQ|s(?)LK4_0@_8EBoeHJi%C~zH7(;8v6(z(A2Rg1Vh*o(|!XamuwPbB=9Wn(guopYgT400y3b&dG=-u2WQhzDmW%|<SH63lmyrQw7mPcnUJw1=OFqU!|Vi2jw3;ZB+b~t#cns<VuP;Pq2`D*gPjB`rcfVkBpC$`xOkIpBV}6ox1vKG{Q*>@?Be-*p*_Y5SA$?-Ana#!m&!)ekx?bW`BBFZgP;W}P}t^Z`Z}l&ZjW0LYInIM5|i%m%u2^(?WfrYzYd_fD(gX+6cUy^+_q1Wjiodm{3H1`HjklO>cbl4PGWIEkZ&s}NT!NnY5t^PLgoS_{d-;@7(<gP&k30i3>i)u;$)NBrUw0%PcD-HjqDiT-AI`s0B|l+o;DKWH^UD|3MvM`S+?#f#Nw320j$<n3q=kpt2pUB0+!&%yCEEZ{MAYGb(i7EyGDqedZ;6ihI(LXjR$tCUmHsr19h9HOg?l0rbeoH4pbErKq+icm&}5FCRh`%kC&UFk-S}G;a|EuWurj#y=0dZFqr~B%SIPZ9s++Y6+a1F@*@|fqZuQ;dWF6i*y8q3{EI>g*UJof&CXxAB6jp(;D-PIaz)nJGJwWMfiVYRzyxo`;PI8`SMnum{~Q3g?*aC_o=|j@r}BRzETf<-@?FnEt*Ybn@5SP8)&8Sv$lPlQqh19Fh#--BZfBHiV-i0x@uooGRq4MaH1ZM?1%M`#bbzH>=;DI1G5e#3ZHN5)Yf|VRFqZ?{yaS3TzxwHik_ywr+hp9>w)^oYn||Aumf!1Vrm+$-s$(t|gxw}%XA4|L044~mtWpy+tzPQEN^=0{ClSq<X4`%uXP(=^9Qob@I@jSF)g!$fYzF)+NNJRshL2TvD;4~H9xHQqA|p!l#pXWkgOg$z3CQAjyy`Rck&4)Dt&PT|>=qeKr2o?Ll`KC|O>$*_8g;T1a+ST!4dMW&xN{69m>?x6b3<eUHs?n>HI|Pvx}A5s2-jYksS%Qj48{%$3Sw`JweGQI1<(6Th$dS?2yHy@hsvk6l@o$x2(&jQEjAq<&YE5He$SJd2uaTxN4FtmmljK*KcUyaz`%hrui?4{22PqQnT*$fqF@iffqTN)H~IKu`@g+7sR$k(F7j+GB8~$Gbhjr*JBHw<MB(YlEvuTy5CGc$)gMwzv)-~f*yj#fqu;5i`)0q>{5^TAt+fe^oQnTahD=G)=?cke69T!Ukt%TkZDR4bY+<HLr&@%kpT)A#B<Ecm12szzSRZp%<5)gXe;;Ylw3TT}p~5~uEt1mPi6KVy<aqkLz?4P4w{4>Ph*@4zf;(lfk@>OyG!jt$21kmFqUwBdOKXt(L73ZfH@+0Jx|Bo^lM$G7ov_tZh$Z0j)sWWmxQ;_RbBN)uxDm;^zSV8tJg#<JW?lv!N)3q-JO3n$1~RgQ3w_^ZA}4i~>3p~ffgh7+8sp?0$6`}UwU;$Mm1Lr5Cu?^e3vqR1M#g1>J>1bmhALt{vMP^qjj1kHp_mto<ktv~d62*zT*oi|LY6K;j9ZXHI{Ne0Kk-;9+pr~{Nr15O<1%{+;D0i-otD$nRjFrDNt3#U<jN$e$i;CpC@7ce1aa8>nbg;X+=*3MdXG?Misttk6je}5MH6<)kDogjbb>5+*_A|2sZLz;hQ2oZnDe<74`b|^2>K?&xV`3V${*uyDh=K=AtSHPN{wI6pq!VFbL!%<JB<JXz;cmW#RP@i_X`Xe?S0`=Uv#7~<hiIB&IN}`ACdo`XmozbbXL(trECobQ-D(^tDZP?<ijmZ*VPg*B_#rki}L7t2LgJdeeBAz-uuJCY2+#~GXk8j0=l6PA5GAZh}r;Oncxa9xWbS8=qtoCQQyYw2i`udSr}uA^&Ze)?a{AJqkS!2M^dX`cP<8noO>ARD`s<%rIo$8(px4%0v-%1!4+PL3oan?0n!1{0ocmp(I3zx$1lN@RI1fl`D>A@iuy0L*j`WOI=!#Ga-w)Ty8Cg10Q^7ysw<PLE~otV?=JRlzr!%iKX(0}*6Q-}>J<uIp)4zw;jz)v1#l6|N2+XMfD}Y9rEDJ#Q#Oz6E}QBf&pJb+`hmACTNq)hR4CB@@4D{iLrb|-$!NByCpfs-QHPqm^A?1JqS6w!&TejReR9$<#h$GH?!|6#|J#mazr~zipNjSt@KQ@H{SE}IN8Udp0M8xI427rIJ8I(6H!UY=3K-iGi9O(0r*?;~S{oP%aAa_JVjK?~oEL!opBxNI$l&3@!$*o+E&N3oR^Sjrma(Y2z~Y3rD21?@vMGjG-tk(j&;oX$I`p$Cqa5@hvl$v05?_E<Oh6qd;lk)_MhOY(hJ^}DVB8F@f(&Ga28$I9xH`fGCrq#)#Rn8@G&&O*cre3_U;`Q821&e0EE^i-SBsVZYJcij@SKurmhRJOLo208Buj@t8|q?|@<dRrloS$M_lTU95)zixX;q@KoTyr*dK1ZN^S5l?D!BkLasTjD`%EjrZQC#ck$zDxrqh0%KQW$oPH(liDewDd`x%4=D`#vr9UPlC9+?jvoXrQ9vTjtmsT$W~Mq5_NHaxA(Bh$SuxL?i|%cp0@BJwD7Qs-=6{2H&p)6QC}efv#qlz01-XHq%gr;HkB8oQx1({UP3Q@=H@e&!zo&hH8-UID^N#q^`<ECzm#%OkYjO-3WbV)`AP9mU>pW^g{+HMQ30psdqu7yJFUU;EkHFD=JQX+-5qzgNmrYVz;<$Axl9GQu-jIQnQeZWjJZt1;}hoG+QD%yNDz&Dac{@*8KS(+LBO_<$-Asj;(4hesKeD3b9+`#R-_5e>rI-KjN&C=v^Nz>kbXgH}<LNnq|GueF%3m<x6w9D4ZY<C1=^X=Q{R^=V@J@#Z^BBXX0F?xa>&V65z#ZY#{WQSoAuGns3iQ%<(*ADd*D28(l6p(gHexv}?W-E^yZM%iObu}s`euJ(}YCzP_=(zi&ubx<JhMVpRM^je^}WX7n-<U7lEz=R0##0_rZ`f=L#x0XW(+y;4HXDM#nz&?Kwgt|gYyb2S%7bixadMFgSn0njyx~t5(*>RQJF(hA`7af6)#z0^sCvCWA`2#(WUZ|@>B0YZ>u;?t)aT&K}>eFcOMx#9zfO;yZ9+gI*4J8i(-P*X^J-g@2-8<wE?i;xP*7Yv=PFnBc^~Z?6j2d+bQpX@rAp@4Bat|TQ7ns{+=;aIpLAo<7m#mUaLh`x>C-jsT(G&r_ym>{66VhHpsmtHIpxRrud*`+HmNAz(v5A!|lU!!!rhWSsT%!h()@J#HUsA|w6P^Vuvdcx!yruHP3n@>Ll6dn)(rL+CUU?OhNhG9L;V@-;fHYgF|8rPY!JnYM9-1+hGq+8PL~;^`qv7FkrABl>jT~!td$TH0BhT)6#FExpNN&b}ruEdWrRxSzc0)iHAS2ISqgpBXIwW;BQT=lGCkLHVx7czO^Y`v)$mcBW@LQMlqk)nXO10s>kwKWps_<CO(;^@iJXnk!5j-KD_wl33le#>q{&@cTpZj~ITzanp4k}zkML!V~))<Ht^*=lLDU-Z4Ql^Xo1QWJSv_ivm<(IF2?~a7za@f#cKy`Uuo(QQOlhiGa`POxp?zmYfrrYSBS%&gNyw0!`D;N}(#>)sD>E6~VxqtfdS}NuBc<kG&qn+r}qWTtgsI^vEUvz1`e*5BwC|#$;P-Z_juk|l|T>pkFIp?gBK?`*75IA$O#^P8f7p>3cIOwfyod)}4KH?LkJ}GsZGnCWZc>m>Aebm`)v!+`eYcL*9$J4EZ-;FGW)@iR~J8h<m2}+ccEtR3?@;<@H%)Rs0OFvdQavJGs8QJPc3Cfl%D;T#MeM6xr#aFA9D1?(DI737Wh+K*?j&}-*M!1{c#zQy<$2l4b<Y*?Mc*O(a0ascLXMakJs>#^=hX;-WG8~@a8xI^C5C(Lp9?m(P`Y0(WHD(m<F%(`z&dJVwq%(IUa3d#k;`M6gd@g+UZzfY`<}I5<Xd*<2;J~ofRe%+<$4Gkl{2xD6AGw%SvYaIGy1kjkfh;3ZPIArJ&UG@k`zPcx3i<r$c}UJA@Jdb7w2oz<d&8PWK`<qd)@jMIgR;YhAdt6(E6mT_0{MwmFCsZlC(*r{NA!SHCi!<_95vr-Cf7z|?CvlyqO?{iLs3q`&6Aw@^yv#RSuY45TMMcE$Ch&r-g{YCNAJ8{t@5pXF5?>oSO|I%b@jU@6^41R1X-uIgIC}Cm;`;O6L}BUJ*NK&h2Bp<9OXXuKZZh7B*bADXx{mB&WY8K`U!P4Ui<O${~<GCdAexq)Ac8jtE1(f#ntM`X|dO4fa%;5*r_M*x=u8p&=ATnhC=yjJ$4$pg!<OfO4csN>U?W=0ez52tvdZF=4BPja&A6bDFy_)lrg1@X%y|N^PUi_B-x534JZ<$FaR7Hj|jxka4Zyz2J<+P58vJ35vT8O!nMYUOc!cx{HT8c`d9t&(QVKow0Z62-VnORW3u>FzpDW1X~R7LF60Ss;*`C@(;cRz-eZ|tvh|?Ogmby!WJQU(3=g*_xmZ>GExN8<@kr?dHz;M}`PImVrX4J+tDFKOZR73x90;6)x1Pw?yq92#q3iBW>GzoINfHrfZWb@BC_gEPB0=@|K6`Uiy!6Q6GdOb&iR;#N<R~(Wd9n?YgE|F}(F1&sHW@8S*5KgZl}4d(@#-U_>^*1j!_mx}*{xj{4)GpF`E;QrD2)+^?^*7ra&M&n4K=B1@+Rk`r3Tw-X_>YmjLVz=<6c}c2{Z`VYF6hvhkb-qnOml!jR;SwB{-v&eiZz!<{_le^Q%J%kk3Pc6Bm#R<|2-4Dv=DEtq-aDH1VbeRfjK=qy7R0CSKx=?hufQI1fkeZBP5xo<`m0`dIx9_$BOr`LhkmBEu-0wY)2tOse8_I}&1v-=@hK@vdYP+3!$!*@M0(9Bv?|rO8etJabK@qMtscFN?~?pB5!*e>QPD?6qaX<NB#|<%LkZu4$KH6(`F_jJwPvLJB~DiotdmC9yDCetCdpZNZBw&q{S9I&<_h00<7Rk_Jtps6rwTY61k@x8m?4p;ejUo*oYSEyupXT)99SCMed=#-1-RgW^ks74Q@lvZc}tSz!hh$nvAawLVs%j{`3-Pnh{#<~30e0*&~s+#@V*PxP)IL^r3u`@{X_i`&ZQE=VI-mbnv;%*VUVaDxfb3Nafln=Wz9VZ?qy9MseCc}!h`>0x-^>O>F*N;HbOBA69UE+`->GJ(Pd%_#o7Ku({q?RZk{X)l_@IRrjdQyMUL-8C(PYL}6GK9o$`r$N@HY_TTaamx+alcX>X>CD<dExbz%Wm`J)8?(L@G$NcRB^9K)H0p|I!`yt{jVV?NpJyZ`Nvh`&i#0(oB8TM6byC-tqWz4UY1_4_VyR;oH`SNki+=&;d1t+EPy^fqaVdprIfb=dRaIPv)lk|5dk-SdzjY(wy?7z8Bfzxi?@|t6+_5>1I8db_(+RClmOGMQv@p3quZZ1jPX8a3;USH{#HbKG9@ipWK}2?2rX}&?es8#h2GM=J5C4|v^Z6CM>pFmF(N@9<ejxcm+)?jf1KiV05K|Sz5ch4JK=EWxN^w>LalE6H&y#{gOA#mA1~!C`y!BF?k%1c>I(*W>gPL?;xyKee4q)U#@omRVMVJzEQ1PE&CG;4NKy*|CkPcD$yXJ;wXN+tIr7-hncCdsUHf`5Lg^+VFNlE=TfXBJ}C4_RPeFdw^+3r1Q+_xK$Z2n5E64tR<PC&EzAjdlhD9I2Dws?dn()n<Js=#XUX)^;iwm)?vw*KVQMY-;}ts|U4SOxfb-OO&M-CI0D7bVE-9bM_$<*8-_r+7mQ$Fbng5(YA5Eux-XBJfVX=Sk{0iXE-rwGQjIU&P5cA9WLJo`Iz|?lBT-wCoAy)@Y>Ls92n8e=I&0%wE#{Z(YH^9#QG(I8SiHI+^8Zl(w>hG!DzEE8cZdP@YgF&awK&3w(G|!`HY?8E+fR+b8()cY4dQ1=>c&POv-l+baUB!w<;W7nBpA-AJQHSQkB)Pxcnldj@XQCF~SV1-&~;jg#=b==5s@A|U>S01dT)eR%IX38><y8TOpNBaCaVSI_}rKIJRrFBzTB58zEKeG{FjfIwPJV9{Xc)=)HBRNR?nxaUp{hioZX?<maC$+XJoRhkqXx0bM~vb=i?4x%r)#_W?u_5z(Tt{1J&Dko13^LM#GB*G}-Qcfxj!L0&;z<)7!b3DZN+A7gx7S(1P4jZ-T4RK=q{pwf@?%!1XJf|)o2(v@?y^HaFQzU9?4F22$({HP0RBv0$75u!zivKpNCVu4^t$VKtYc&NuSk_&1v2L+W7da;NlD1++!E)$TO=77ube7o%Cqw7D7jM83HwTfN7LNjGw;?2g?*;;5?WSiQRUgycKeM%BrnwIMk7s7zuo%YWFY+NDwh`Lj0|v?j;X{&Ds5{%UH1<MOgp8w9&jxi&c>%z^#aJ_nDmb|KlFhA_I#NH1@oK13?3`q3C7u<ZZ?5h9@MZxGy4<oWif@@5wC~l5feI{X(HuGbrY?vys2Y)g-g&sY20?wg6JM1|ACvMD#PVxi+P>n`;UL_A1a`+znC2>2#86lOU{O;?sLB%<W3EG;B{&EIw?;MEuTC43S4&wD)B#r5G)e$_u$}?Q2~1o3@^Y~fWp*y4*@IY+PwC`C2ZD$qz7V(S(81`{H+WrTfcw0ESXIt65xe@fE);%u)Zu$CG`(U@ws6zGv^1J<O%L-+uG*0_hoQADKuM#~F@DlV3U4<!hK7(NBqz+4T&+uIMd^l=##X;D3z#ZI1Md8?H8ollj!&|oL5>j0q9r~ktA_fMq^@o#&710?1;9v*JYfMUf#W6lp}>;>DoYM0?(3l_uuRs4v$FRDnvC$dT4H`Ye!>J+9eDYlM^7GMH^G3=^#gyBK!}t)o8`%Fit%Rkz_uhPPyx|_r|6ZYKiXO2s>_f~id?Oy1DTAy<$IvXP4exYGlcsZcXxbnPg;@yyotu*hz%%K2t$i8iyAI1OVlpfOiHo<^|(8a(7d&*NsIk}1X~_x{s?@Wa>Qp0@Ym@qhIGMo15byVd)BZL&B=MesK?dt`?lBYSjsnyk-Ct8)hH<euK6D-zCo21JTV_AM=w%CqFXda147K5zYFNDY;w?2k|My_C?l-=&=mYlyrWqW)_pDWFhVia*ih;Uq`8)qhPRC|su?rLgHQ9pearvn^m#d@R5P(20HWen1QO*makt+8dCfEwt1dIMYuM$&Zd7l8d<B!YST5CuuBtUj@6S8%4{LAe$=iVwAO+am&i!qXOQW%gmnY7#4-tf*K)E;U^6vSl7%l%J*tC~-<M3hxq;-))WW+8_2L+sGO!u8HD}1EU@`x2u5TB`h;-*Pv9weFQALZ)tv#Z|TpClGJpnj&tg1mpv`;rJL?%92zl$5<PgcXD9?i8ks4e-P0p}|kQ&ccsp3h1aJbeSR0jm;0xu2RU0`%v)x`_G0!JUE50g!p6GgWe+wy#idKhL853&xeyBrFsy$Dv=~U7`=te{Waz#pv%*x^6y6DCe)~!%{YIe8{FPc0e!->I&Shb-0A7{sA7K9p`i7Vt$O#Yp6Zc?B}9RrV7Ll5mwUL41Zguxa?RTmV>BN+cN{yHakfgS>oCaI%`y0oEj;CdX4PWGu+t8}H<KT%jvsNDSl{@X5HkS`bq!r%Kg+MEjz>lCSK@#m`;S7V-x?paz-*DCtyDSEJCjbYV?gM858FSVO~5H+J=?C*PP!D?Ku)@f5mdKbwI6JHNa!d`%P$bpxv-9n^FbTqg+zTOo0Q9iCkM3<D(khZ6EWvjQ?ee+IAfyNR8%h(ZOV6q1__?CJj70uU7@(q0zJ#YoEHmE$BWMg85eKGqa#SiKl58t-Q;iaJ)|cVihT36_DF}qoy@x@bD+smQ0p#%k4Vjy^6j+AXtuTDpa3*UxB=Za^j_jDi4$__tHZ|tgU3c+vIE7xO03(3xP_tNrMTin`>FcJ#}3z=#AK(2W->wj5hryIhklIOP4VPSFQ-Tg$q6Tyfv3oohfpV}Q|=s^w@A2#oQ&hIkX=l-DGLsO#uf5N^98ucmOKxFi#Yp^+WnJUQdpHXL;1l4TfSG5WyR?2o^+|>zEH>Nw<S7~TN0FWsp*rBTQT&%Y-;7AzzwPIf|J<oQwd9x((5yIQ(f;gS)VyHKbU0>Z}1ofC3M_1-<C#xMn&{+jwKt#!pg@00nxL~g%WI|m+!_+Y*bmaP8$S0tD_3rwJYC3roM`Ui&B&{yP0g;RUhDnH$^Pdfb02i*hcqb9H#ew_Fern%+>ly_${@5xMYq$sZ`VBg}LAvB}VK3yI}mwk(Zyoc){G1Ux>W|7!noNGFk;eGiHZqjRz!@kY~y}KW+O-@a=^*NK+T4_<Rz4KQ6*XV6`T}^w;2hyE%&7!UzGODJf`u#YL@0w<y|hz;QOtE~qAklc?j))9;`?Y4o#BHWAs6f8Omgfu_KxN%r_2()><*R4u`55Nyg{I;wjercUm`a9*}YXEVuws8IbDooiIn^Be41nbE31j@hkEQdkW~xGo9)7&eT93BB&3klRLt24cWQ-t?Z9(g{dNHRqi2E6T{m*f&(`aS3xu$QiIH5j3bC_!J6ghWny=Zvb;yhi*A<UJT!8sB?ggbM}Av`)Vt6aCvn(K|5h&@T+Uh%XOp|DiMfyvT<rwES%a6HEG^_ZOD}R4A-U=5|0npU;o0e4zp(?aw#rX$NPJXzss83ekhsdwxEw=tVM!|X$y>PX<|pU_M??Ysz6IYXOPqgLYf7T{P()SA*=YtbAyG(`q`pmD?>%We_RO_iwBq6^;>~*_H!>NH;ftN@jCRu0q<<Tv<ZT&lD7%q(|vaCEBg}F(;zN^E-nlbj0D>vJN+Urh_p80DbyJFpN9E|R_LDIm;(;Z6Cqke6W6crZc#HyF0e;Jn}~M$=GYuPKe<Z3vMCtgQu<FO#D??{GWRQpx&Sl-;IB6oa8DNjJ7rk{5Ww(+r}-CYOoLilUmb3tNea`wmV9Z6H=kIdx?0agbD<Ji`FDr=%V#Y*>|2s}wge(PJFV8gq&le+%wdo06B1At26A<1P!spA*g;5&uH&B!sW9M28{``$_;&jyc57$S$9sCyeOdRLFz_*h=DX6S3!3V-;y#BU8E+OT5Y&jf0ebJSzdNblS+=D#Ix9$OAxneF0^iul=QdX4Hb%JL+XH-PRfn#H>LY!L`Dq{Qk0)ULfpThZejid|<x(O+&h_bYd~(#~^Q|4CI>9ngr}6qU?Qd4mo0-s%Ayw(k!{rtC-R@$dMV=38eM3y!*1u>fCTFFxN`V7P^Le9=2_eo$kXK4I9e`z^$mOje-ErQV-SUZ<zrr|e3~0pi+5~(3C}y+snCqv%Y5MLAg0Y;Xz}Yt?%<^o#A@~q`u*Jm@n^5h^=bwl!PpADB#zN13_6Rp=Cb9t?!13XAg14@a<vp6F4EFeHq)bQC>5$7rxn;5Tpy{R5J2l%(_S^SW*3c_h=G<3Z%}5sS`+9)anq|wOQEdGtLXA!&4GdN?b#<=OQA6{IG5!T0n^O%=bv`sF<JWz(Rre8n1JkJbRAxq9e!(!}9M9F}+r*20I{(hK4}HX7FZy8_(wab+f)=g$6FFf9nrg%lb+`VTY-J0BOFbAWJ&l`=UDyPhuIB<VC8O`1Xgd*g5h6RB>e*yvAHhSCB(2t6N^NowYEQ*qe9TH7YUTrdbi7i{=QdJcJXt+VjNWExtq#VqUJVj+a8|?Q-Wr6C*sl8omp(l$sba3X4w}^?M53S1l)!tUl$F1lO8-z9@v36IbJ0Qx!NvE#yW~TU+1q5-Zhnv_;V!RRk{fJy)7!zYdEkd1uIr=lYd?jlS9R~70!DXC_fRgVWKYQIx352vU>UAba*stEP0L4%uoCslm?*^rwfAb9gmxx_JOt@V9PjX+T&V$Q>y@-Qu0UHzWljR;x)p^C+bLY@(YOBn-5iM9o>%rd83fIJP(PpxgqvGnDMvW=mRMRSHij0IzQMc0zg^oW1z#>)4Bka3x`B_dBgag#4HO<ib_p#MO4K2TOImX&5)kMYiHNVZ;Y{L|z}H+IBP!pZpS!-!dYzZ5_-3A;$u4U~Vu4vMyiaW}TIOH<?Yy^3F*(XT?NIajfeJ}i<qC{d7-TGBO2qbR`g!RH0WejEEK<vUY>yhdMr&z};oBKl!VIcKH=y7vhjE}P@M)fnm^^7{XR=dctC#q+hLfw4HIKAn%E-JV{uB|f5hJWOWAZD+avPL9PO$`C1b<}Uq!*}70NzPViQp}~V0%^PO^{O|Zj%>k5$^|i@&nNav1$kX-->&^q3{9LKmCz%^+6X!;VlfJ#^jSRwBu&+aSzG?g(&`;&vHq3U*TKF$Ydk%kB~$E0`7<X;7;vTZvH!y(nG_expXQpx=@c_$C*&M9dBS{-H1@Y<8I*I(>=B3f%-rnpMzD0LgnE?>JHCwqO?9_>%?ncJ<Q?HqBQTUeMvM~1g~kLPAT^iuOZlbxZJ*F`Yngifml&J5r_YG2LW1+yN2kRcd4DnqyenE8{3(UwBU|k1AR<sd#XTqijj2JfRmR%+IBZcTgNtNdt-RpxYR9zVju4}=BRNe*h3{5<Fss?JDhpBZBk!n2gom>f(UJISM6o<bT_2iT0{4(M1iz}?$i!F31t?~qD6{81L5!TP+hJ|f6`(gODFJb?1Cp6stA23Rxe`>n73>~=lHQLfCQg=Aey9Zuez1=65(r1Bn^;^z)cZ*r1Bx>4}bQL*ICr$Q>o}3)G5;EEAka;0Z_IPz;_;GADH*Bx7&8_zG$rD+n|+xz9$NwNuvxifTGE~5%f?Iscprpj90?lw~FS`ko0RJkk$Rs_niYGL?KZvf#SIXR61Wt8W`7hg;E0p(!8C57mjxfi_+*q@8py>^Xf4cvrsD=wqkV@6-M&XTlM2=rGycEqE{lqA+R04v>E6$)Gm#`K@R-+PE&1e@(7qB-%+Z~Z`v{gaBtnaBXkkJ#drhi7a48N@kQ)xbO8ssU58uo;%es}*j0Lj!y1)p$t>koM+`&Wq3m6c=!3MO<w9F0<dKU{BHZvZ<)=cC+zWV*KwN*p%fdbqBuWeyncA-&A+)APP^TDq$&Es0^Zz1D#G}@UM4M6-@5`t~B+0`L`zK1;!oyX<7iZbH1gPnh7zFm=X}GCCNn$?Q;`rsaW|L<JuEek)Giln9AI<6I7{U|=-?0be0T!COqp|mtdBC+M#p6=(X-I!Y0g6~)34Qdw$zb^Z1c3cPRTSLflG{v!A@*IwE`s;;2gg$4j(8+RqVDTZOr8Z`1Up^5CGJ(pX$_mw_DRaOGjx{w<xT70>0yPYr$^nIcG#SMrZFqx(`S^m6*O-6n?-7?V9fDgf$us(46<~VIzQ2soa|F~H^kC;Cbs(@j1M_FnnMbre$yOtPohscy`m;>2mq$n*MXA_w;_9fT<Z~AK<ZHwg_1v`-Vvjb()hAg5UwR1lQSq92H1reCDj&!e_F2U(67|Abm=G#St+>v>C!JpPswx<ohC^GuSl}SmPaDJ=YikGVXV=oTHA#d!)KTA_tiQq`$9a*(ZkJuc}4;XNUOx5QtC6zhTix?JYS6lbf7%=_UlWnLRwLmf;{AeODn28C(v05vkuVu+4|ufJnasZKLA5x1Isl$Biv42WBot9c|39CAl8Yy0F`<6v>HtEI*JKnsvsfwhf$`MMmX6;h^&(PzgHI`InMSCtpo8SA4e64>J%3S%fJR0<8e^;hOGBNE_?flhd!>_bbwOn+lvL>PUNRumW@YFM)x|DLp^|`jG)Fy$?MN3to~q#qH~XjiY!U6=$J>GXDd!X*X=ltUUDQ%7UZGCy>XK+7ji0`r7!!D@HWJamg3R=xiXq+Q?6Wti@|K|RShr27!wnT(@KWPxXO~Z>OS`PE^@^g#h8#~#rU%~@apBil&%ICMI)ZFDYYOzmHSE3?D=}P;qH;{`9Cl2LcVwUca=tR{zQ7V_Pgu|d`<dP!f<5|wj6ZhFA9!N!iyU55q$wIw;!q5q4=*XgmOB_`z%F>L>T!dsPJWk!BI!aRwPDi?YoNByYL!Ol?~XV{$v)6ZGN#u8{HZbEm{IVp%#p1&SIAF+>t&uwYj=i)~g3*I|bhL19;d`-`X(bugKIxAj@V4DC%xh1}BpO?dMUd7PJ8cU7@<E255O<u=KKlCGF_3vt@G@yRtXgi5W{o4_y`vQUVMU8l|lz!j`N)=|gzq!Veff6?l6s{jXXS)`Xx@IrrW1$yCy(riK&OQ`|&_svz*ir!3YoL6l+y+%Z_ztoR<bMcdmRP?UJ|J;#0;{5=ETEk}YYs)zU^P4^$^kpaSuEhbS%(F;LYbbF*44zt{zs!@kmq|1fU>i~QH_{Vn3?e>Y@z72BGdd^nzgkSa+dq^ayNP#6>I=wZhAEJ5<6h*+&{b7~C#>5q8LBk7z`+OY4e#QeVGQa%49eJ!I2>^(^3oJXvoR4d3+~y7x#5t^Nl#EGiebUzyv5}>RXMIY`E;8*_O3V7{4re3T@^)+be0(k|RY$9@@y??7X~ZbxVX9GYuQtQ^CD}F~)WMw8YrgHfAW(gSG2fR1Uva`_GZh00#)IP=F$1{~wy-+fyu;TT+*Q?*^V9uMn5QWAT_c_S7y{hTl!zVr@Zd&s#{)JJ9y_&EryTrk4U}Y184{sj(pE>K(MPGLHdAK3>;BH@Jup=YS*jQlLghRl*lWP^X%I~IMVn?D=&cj<T-^PDX%*Ze6(1;=8vUp$#XOef8jXoj3C(s*IB7fF1PSSJPI))wVkZg5MeKm#St?`x4VizM0HUDQ3WlBBGyteuE+p0a{OLlNL29q7D*J)67}QaZ2GC=Wm`#w_S$7=Tj=?>%c*y9iE`WV-Zl---X$&K{S}w>BA(Y=x$7zAFTMm)fbS&JQEnM0`HK0YHyuD~8b+o#n(P5QnY?#b$%5R36%UNnnTd3$auUxqWX*&E(9EBCpqIm=-7T?5w{uJ+V6WNw9!|QGaidODSKp=rAHqxJp#w8Fn9`f(N%YncB(940ZmY)m)u}tD8Harbl0NVnNr@PziyZ!9@a!1?R=Qz$2nah1IOsBr_>}%sZc{Fun05~3EJ{9oen!Ui;{Dt3_BI9y8b`<j-;c&b7QS!)R6Hqt1B0)Dw8pzU2M05ln<qLK`UpE&vXB%tYQHor>A?4!(hJjH&s4W?VINgdVLKTQ7-C81e{-ifx<r~kwb(>qh+o*z0oQ#j*yUaBZ>@Nhd8H9j)0XEE+5n<PD>W6AQnQDj&2OgW!9#6`sSESW=A%C^3AyVl2HAIT*tR+K!#LOkVtr>wac0{sGDucl^u>$LyhS_ZTb=RWlK!Mb-22mayRvAwBG|~CX<``507>;{Yz5h_j50g2CtPYsumdASFN7Du)c(w3Dk-8Om4)a3Kvk{aqm|E3o&>P>a!i{M$g8JYclxk4#qP7<Ct7-R}w{%!CQ`Ur-qh1r!Fwer0tlY3k2wpSrorR@$nA7rW3rv#Pb|(M1s&5{q@GiZs<UjC?L~3@E#`vCq1Ygdx2C1<|#*svcR{}ny$FR&VB1`0mc@UT&zNvPGaKN?7Otq3xTdA6ZgfOkdX#|7lBL^=rssb$-(!}1*WHIV)gFVnH@(2N@?T&Q^D~+8oH13FYV(O0ZF6o9~{WZJ%Cn&2T()6cA>eCv01#7|h@vi5w55zGg^4{Gcz^yg2PaCf-=%F$eVa#wr)@b?vL6P2+YW8j_1bB!dw}JEE>dGN7CI@%^1L_r&$F~c$=hqZSf#^f?ka-Pv<#r~2X(W-ihGhsuTp4hk=(N`p-1DUX%a6V`sig&Qf<xGsnQ72I#+xiMJc4<iTFG;=LhR-7C|1d?FDw)Bmr-J&kK}@oK~)@6@F|1p0lPqRSW6NHDYmQv)~G#@LGy9Kgs%A2FqXuW$4?%N;3QR(2vu2A=uP{tTBe<sRXd?afWCq(&f;mq^GfA+{kNI{SN(p68KMl$H&`b6!sj$KT=kfIl1Me~C!J@gXR&YB_fle#aQW{~G*O)mX+KZSfv#Mg)DZMvAI1zvu;u#;VRGv643B|Uzk$aA5XFAu@n5-cd-Qv2<9NE<>WSaUXzv8T{vfGs*#oxnQs%F@Vo7wvZM(4iGFC7xNExsPbQYj~GA<sl{Dp)<(c*JiGvATjzkNW!2*lAtMmB!WK&+8=-`XSQZhH2DpA|AYGKYper4=WT9F1{J+xL2Qt`c8w#ym|qE(jj|;q#RVh+IvQA7-|HbvPF-6^`~f>G18H)c(lK>`%tY`ytp}7uy7OCI)Vuvr#rYh>hT>&aR$sZK}+yL9BB{+phe=&LQpn&#BRSHl_{1G&IfL%4AG`4t)UdI2M;p?9MT)NMZFO^w_Z}SD5TW!U!fETf}@DobqmP-Rd}Ztc4oKZ()|+a`+lLYT*WhHck*+^L_(kR3IhD`KKlgbE+IBqKn4F_hQJd89Tf(1W>-15&M`p$r!c8K_Q?l26nX_IeXjVGDu~-bXKF{?F}7GL3W&^@OC=AQzkuV9R^J~3AVrB8XGp0qRW@<NZ2xx{GGs5l<u)e*s}>__a|I)8fwgCaFUsY8Op3AduFHv)w<*{I?xN*dnO})o%>kP&+;^A&FN3a7O8l&`b0H}%1@;vBJsr_uYH$K0CF)!9l2+lskCncmkIK|<&OTzC!`g(OLx*Sip4|&Ws_+P#Q_i52zW3B60!qQ_jx+gf;p(62R<CJFhsvJ3cP`$u?rgTH3p=mZ^}#OF85Ixhdf%KvXoz4@4$R?S&Br;Z+9}q%08~}2oPr&F-X2W>lvV&7Ai$X4$H9-ukIT`>?TaNLdgm5in2gxSr$#S)F74PBVRKKhw2Hw7vVC)MA?}#(KsX)4F2Hth7qMGvOjp=q6i00n<aL)$?i$yyk)?MqNRt_6dy$lx{LD9%;Mx5=N;!C-Byyk`plxK8h(9Wrb%z!t!dISXW4PTUV0#Rgp6gcJZgo&qrv`?DrPqYnyjN4`N2oux$i&41QOQia_wQAl3#o7ScHfk4?4pX&z^1GQ=P|1xuRp2f5W?x6T|o;&~?TLs+f<4o~r;$x7s?L6Q|v6DW)jKqCJL?>B9`;VZPs&7|nO)7yKdh{dR5)LK!ErS?H2jNNrD_(j5|#J)2tEY}5iL6&SAvf=D+AR~H(QFC+EGWc&gA{b&RkCd<8XMqJm%%+uOJkquUcEhi^eS^nF2+<dWlZotenru1aW2yAl4oE-=nQYBfpA_-nQwxNV$Db{4eLoQRNJ)B~T>We4ITX#rbq6#dYopvBJ8G~UIFfbfaKZUK75PI_Fh)5TQO?k9s47&1RI7{j>v!6qL*D^3YN;RXD<TpJiaReL5aO&K#e0IL+6t_rLbScr<4OFxH!Gb)ysodQ106E&Oa2m4@2LMcNszg_Rk3+{yQUG<e%jV|JFZTu91mc29?f9S!<!>S4#E(4dbzeVnM|Vo78BVudDL0GXI8x5YakWl!7XH7m`NFZ?b;IhpA>8fDrBr9pUDltHZ%7X>Ghhn;`@8MV4id<8uabB@fBQ9foD$9!r`5&Zz^OH`ygiwh2$K--;<i*=P0|T}!1v9x@aqIRsxgf0PKvErq42;sY8{?SBdmXVF_=s(k(#a+TlTfhzg9h_1XIPQkbvF9F?<YAU4f4%$J0`;wN_#T&_buk85K%@-SGAssDxj-V#+g06Y~-WW+X+L(qtn3pkXOjdII1g+r$f%Ephxm?WsM?BwBjHP7hQv@$zgnJl`~A$_l^yG28Hz^+k(A+9uP2ttwS89;{Ipb_yP;^F&s+%pw_X#J4asoEc0P#LdF#YUJ8J@1&l2v1ox`iEmBp=eU{`U>1Q{!H*eSFE53nf3&`Cnn2s<!N0@}P)kwEFzzLsB~L7aMy09WAr)X0_Y;z)fP@zH7NRMibAf&Oe2Q^hiMf4CA0i{q%i6P6*}Hvl^lgT<IOQ!Y<kJFKdkS^}dcF<;&2YEDGq?u-xSZbf7MQbgV&1zix(>hFq-~NAR!-Mxs4^cX8bK;J19u_e`vi3SWt^90H2&&;_(!_QilRn>X-E7?LjCpcinAxn<H_;bV*TD`$Aivtm=rbbr%XE6YKhG768kVbv<s*KA+%PFw{*?k0qLUfTJ=3~5%IJMW_3i{3)E6)LWKd|9(x<n>qI}KPlS|p{|6Lem|kesqX^Rv@3T{{ty7ns7K>QHn_PQ1Z!jgdP2lu;$q@q73)o`}f_z-4YHWfeB@zv~;^p*x(yLQe;+4e~O6gM**RV1Qb*{CfzStZU!km9xq@!U)@ANeP*+E3M7{yHzSF0w*`Q`**aT)r^glG^DbebcLpA9b23sNDX3+V==w{2%WLIXc5ZhHwhl-b~-5zi@Sivj4WoNsy1b022m^!`~VX5WG>p&S&mr<)%syy;byHps#-7xkBx!EXHpKnYV2!KL}{S-UJnhNvTXHlLH`*`X9W;&AhzXr_?UJQ2BXOG~KPHp*&WXtsJWQ$fBr$C3E6EeR)53c!uBj>(W(@xdFKSd7;3aiJP7Wf`VG#Vzl^=Tll5WA?e%R}8}GOWqVPJ5?l<qYNxvHyw;ZW6;XOV+9#9Z;za#M;VOIOVd!;A~JmuQ>_8h8c;k%=0cZx%8?lTv~z1sM;W9wYxouU*uc^^15N`gXCyhVYjjpxB*Z-j!hk$zy03WJq^4E-uKK1P8cO(~e&b!`N@{6p3%OL=`U;W>n4W-YpZAIn_TNyW^!0~c@0t4_mCmz^MI%hCma>hxuBoGf{AMHItaW{5_Z`k~+3|c3xWwA{$4Cvn-sM>9c3+5bRG4=qb8<ReQ|}+}Z+2xt_O#^k&uxjiV&{E>eu&pAs%oOyoCEiw(;N41es_P>snXpyj<=)_jqUCaf#uib2#VSZ7ca_)VNxm(*EFu@@Y>Bjh%1j$vsv-Fk02EHmX8z5xE(EtwTeZ-lu+)?r=I!XZr?IZ8PVJ>z+HGocIR;8Rgu44*d6{5P8ZW>8va2%SKR{)&1bmARRK&=fV(l&iBJ~!vf|hSy1oIS6O04RP#o(F_M$?z%!lPGk5vdCZ@0tJ(TT4m2)EPz>v7zLhtuQ|gG}Y8lJl9z5m5F5dk1$ebvb>(I79b5YujGHUEn5|FVG?2590PT^5$-iVK5A=R3@nf+mV5$o|LG<14s~bXXXi3TGU{S0ic5eOz3*eD+@Er&vNxDLgnR6sA!xqVIbH7&a^tssdzqZ;ESZ{8e!#A6hfd!{ltBh&<YvQ$)*gNGHRMdy1on)VGVv7Y@&D)7@`lWP~As5s)AXCD2q2U=#j$WY&2gF;G$@p=J4wCC(Uyx-yp?-O^rg9ma2;)j$P1XttW&$f(bs>a*RHbjI4dlVp0UW%t?>`JyAj|FMmyc<dKA-A4|*EK{TBj6l1qUOW1P#1$d~Nj<f8zGUeQ_FY1A9`|ruG<7)b7k-%43L`P%OsHYFa9Q}hRfi)L&mOFIIDz59#05%c`VHEDt139ClfTwv?lZ7>YY*e*BmjG%5@bk@Nw|?pM6%M|_9y7O5a-@OKEJNqD<Ct37O8#T%z@REZ%V;fKNDkTMHeqr!P`^=i1OM}Bt9{II`bgW^(93qRe<;&LxyjO<W5NLxx&EA5g`am7NmFMK!X=m_31|hKx!xsw*9M9gb<0S5?wkX3!dkG9-hU1WHn$CGe2&IgX6(OcAS@1kn9AQ*P^>ztnjo84)VWL!!2@VE|N22@XX|$`xGqJ=lg6sO^%;A4Y-y+V(*b1m0n`)7vJ_SE@z#+XWC+)-fq2Uffj)EIvt0SXr@$74p#JW@llQB61EI-a*H193W)LzMU&;@s2_T!Gt(VZc?vIT_)3!hO1vrRdwW$EO8#8Kca7cYw+YOaj@VO+c)~=z?h_Kuz;9nly>XG)Dj0$_?7s-@OsdVm%mSW8-eM_iVsT!9in5g+%EDhBsFn!L4$NV3aS<J*d*mCJ_7e{=fDIMI@xDE_@2Y&y|SmIp->Wm0oB(VUmKjUIk>w$ox{D18V6dVQ$R^<N&48tS_t{WumERa(BHJL~Gr?+jjAu<H1FHUr#C^6k^+!mZ~BPrDR{8R0uS-r<L14U*?mP01YRyjrs`Ivn(x8h)wm{@zrlButEe>aRh+4el@^AmM;ezI;nbv1-=z(%HM_zVSVT}o8ele|`RBL-%%pTa+(7nMlg11Iv;Q?MvWd>s^war7CNRsSqXeW=5<zekMd>5=D&rPp{lI$dsBy+AlLycoKv_bu=_lC6yW5~Pm6Q60&lHLmj(Zxv9d%1YOQdVyLf`}(yGnxl2gjtN3Qno!z$){2i%0(QTA3VIhHD*-pHhi>!rjJe!M$fPE~$Pk~wN5}PAgk3Ng8Um32#u-|H0|u&ql&sFhQNVMRC9P9!+7Fgx!Soa@Ud)Pde7+tS!4`Y;l%eUVh1gG;j|*^ugg;g8{|2KCkcEE>6i3h7F>H8$@ZoLfqvHNdAAuO?0_h&^`d#(y-x()MA=!^PPV0dr{qptG8>l6@cXZG=)pc67queXBe~%8ZZd5<PF|47UYosNoAv)E^ptotWNc65KrIZ%ID~@Yl+SAz!>5^<VP+%<4G}j?%DMZAMJiUs;kAD>UU-ZP69Woz{2a-iLh%M%9-H(G9GUiN6m80GQfd`@yGlZKdB&Lf=ly)w2+{W9+)>ECIyyCE61p=}qVsFi$mGw`K2SRVG&<fulnH>@E{p^w2de*3ayD}9BYMx$U+HV#M4~*cv4)Lry3hz~#RV<;<)yX1O2Yl>YZP@$}#5<J%x{ei)mmpgxnZ^n?XYPe{kZNwQN4ZgurF0VrS<-Xmr#TN`TH}}xn-i;u^&omuM07?ui_nkKfY>?)g|(+AK-t~1|I(<l2+gy~ldOfol8lM_S14tudT{qqaUWhGX}{zd0MyWnf{X>LDAkGaB4J`lOnO!PM70n%unQ;fFJFUztTwP)l0*s@n$At*Y68ex?c{;>j{TP3KaeDWzhn&VUpeAk#6J@Pb52tQ44!5+%B}=a@N~=-6P>UWV338l-n3DY6}l>FTN(-J&Y+BX)hh*DG_xRPeuA>h|E+rNofuZDiSL$;G2r|8#1=}5vn~)yyhH)3>Zy^BihntF5Hl?pxLI3DaQnVfefh)jzl|Ebwc?aRFNK<?*^EM`QRL9+t{Ql;C)!a6nnvlWZ(&MKbwNV9ukZ=zZVvlAcf0!549u&mqyZL^b2!KAOPitHb_S<f+4N2o%#4wF9y4c^Q1z=K6u+?1i|@uQ8#}v`0W>qkiB~{?wvJ*6cc-R=4^S};7lhHD8EdbH_b#lkZSt@Dd^eV+;?s`u0URxFrqweBaLZqPudy@xt$0`LkpZRGG!~$j+J9>R@Mpj4f-7V?nSRdRbKKvO2z|-o#5^zU%>Kk@)Gy(QPfw0^V12$ovL;bsi>#n^5BOh!ZsrCaIshD%T;*WZ$s|Www{$U~yi(p)q0Bzm`i<w<TmQFg4Y$P#Ea7qTlmMEcWl?)jtCCu0Ylrr0gnm`B33I5|X#Nao9Iyg6jcU{eXQxfk;}vSo>fJ!-ud+zNp1$L_Pd8lb1KK_*Pij&kVPEC!Uv^>jM6@$l=;y|Y(BPAD%35ip?ULx4o#p>*;4gx8RH=11a^1~&co(7BA?KPOjs-KaMm#;zmM#<-{vH5WMU0QVxf?Yp(kq_DeBP9&johlk5;o6r?1z9~r(LWSH)Ykso3v~JUA($0-z=MDjTy+7o4p2%%bqt`@^~GKKDb1nK{ESqEko3L9WOx`OK@3q94fM#oc)f!eJr`1tEBNwaHe^cr^(15BODa>ECmvsz$IOlBNe14#>#N7Xg~^tOdP6MOcAQ@HH*(fTlNm^NlxaiS<4~$$a3vkuo&@9i_K`;o(t|Iq`M|*E8|^T9}{38KwlDEqjxf{|EEurJoK5?v%$5v;>FI8qnLdR)<lwp2jZ-F^^PV(s~s3A02aYr*L?>9HWifG9y41+Lt!&gF_~W^zw3Ubss7d`z73+P!1$L1P1&H0W70Ap;{qoYHwgtnojBmk6QfI#5itG1+wY`p{j)6nN$jEcl@<e+keo^^;tZeBsylXP<vVQ&_!iXv1r5v`*ih?FKF?Lrt6Og1XS3bg>%M)cneJ*}p*AzO1F<9fIj<7g`AQL1YLZx+S@r_-&hek+n|<hw?H6FJDOmh7jO?~zbp|$^-%wp$@w=yn1Cs6}SKv6X>gSp7z}Lm%itoN_zW9_9P#m_Bzw|YPSev?SbD1|Yk%pq@t4VH*8(T9s%?n9CVy6{cverhCmCSY@1`v%F_OyKhP_wiDf`J6t!5&m+%I?GaF}`(KDHojV+{?^<p!rRvZM!f8Q*7aU_Mx=IN;bWjmtUt80h=YHtNL~inZC<)i0_u5Tq>g-z3dI>CM8l3d}KRixU!x{Vm+3{?(#*ftQKj$B(=@9Ia}EV+s6~YlmXPKE-!zKW!HM2xjTwZ(k^A<YzTfit3-2B6@(oj#ONjpGhRUOj786&Kfd_tG3x(Xs@E!rC|6kVw_LzUw<^u==C4KT<03A|%Nm9Twrsj5i<OYT_DkD-3c2>>R$>C8Ay#zq|7f3m0jtGrt<QX0I~Zn!TwPl!<7KD9sCcWU!c!h@N&NaHmiC>2>wu6|lgh{UQ0$rD28wxX&fd`~pVMYwc2#99EX2OoQS`H9g9`H4IF&91$?dAzc$EpvY?Ty5zNf}l1oL(y#(bMNyXLM_^+?okB!{bI>KK7FPIeAh1u4uOV$1?|eKLVvLngz?`RZKi93-fvY=+*8H=(BrGbPBV{+6P9f5B4igOk*%kge!qtJRI@>5nz*I6@N5Ijb38@H^iEcaeM(plShw^twT`!WYFUd84??qt7@@EHjU%+Tt}gg;lC^H_V#$@_CWQZ;>%uiHhmT!pddLD#qQ(?$;fD7G!2OZtEK-So8`~eDI*@QcgftE_iX+Gdng9)U-#&NRM|vzsM*A-d8p=nk&g3zTLWc8Uw%62a*5aBm#cB^8Jo#PVZ79eSJf`p)Jhf0aQzaQI2^ARXKlwf?doWa25u7;QbqS!S4sxKllgMVM6A0Ur~a-(q81<2oB3uGgY=y8XS3JS^HSM%J5@wYpWk;0MhZy+gLuS<kE2(H9_bUAWZE5e)Z<l%CNvKAm10c<ZKYxiZwPHWQL^8a+E2Un6qcKRC<_JTsi>pM^uMY^_4mn6c!?!QPoVLtH8}*P<)SA31~Bc)HdtX`HL@erFxSt@4<FeHh4wu+{8_sv)0A1!kHAAQ_OR8+ex)pZTmYdQHDqO`D%Vsc}D{y8k-p9VfX4`XjT}jCO;g3H96UJEcJ=Hn0}+jJ<ic?^A4XdDS@*OIc6#Wq+FBcHLe<kBL&}0kTJ7c3M|(nV*f+2udxxs2}T7#FAlCnmw{B!-)WOawkJpR=}?2^7V{QljsOA=T<37@Zvu++7z=Z=^W6#S>sNZlep=#xxzzzOI%GM|fI;=?(@QVN>Mp1k3wbp9-Bgxwig5vVc^a-8n?Z&XPcILRktUMaaN`On!A36M8N0GN9UmDbqDB57v2!6nnMcG;eua^zoYw3p4t@|FvOl;&mx>~x5%oGvUg-$IpK0>Go8xv9xwAX7|9iAhdW#E0iq2q+SC`2R9wG&U1r{YpAAMxr+iw$2Pm35%kw|W$F)wVx3NO*t2Nf1Y=G4itU3kSD#PBwZ`NpR~uGBjFw<g2yUp(hKOu&gfyz0j|tj*7-)uaCXmNT_|0;*^{VFii$LkZftZz`$6PX=TS!9s>aaLV^C$S+B@O)bshYE$c!O#lj=#{h5a^q`396FZy|s^I{PQG7uk`DG&o$GV0i<zP8;p#M&;i%-%sf8y&&7qzevDc8+nV{&6jYX+n#rkb|YCgGd?ncbvbRZhHUOH!h6ovrgADZ(TDRyC+4E^p>;IJ$V$Rhfz}@Zx;H;tWFTSC2$ZUPrbap&6~!6(Yq?&57gZ!lpopK3v)24Ayd4*K-zpM%!N^^-DH#ai6e&x&y5AWJ*G?0c*QBPi%S|aX1O+r~}ozKtS64f%Se3U47u=FL)R*=?M!~Q;6D*ln%JL#u*i22Tt0}yw4jkb~ulA^VRz3Roi*GXS8t&-GRZ40iIWUSnzv<$y4K=<BL=Mel{!{NDX8|*NP61GS0c;?W{VG<}!a9Om16lhrKl1ztzstu3nwjU!fL7e*Yu`KnLR5A!m3+{#CmoJ*>foX(D?a{#SO?qZCsD<9m$4yr8xO0h33h6YNzmi6HwNwa4k+q5pki^iVu*j)n<VsIQnkQIptn;&o<^fUX!?k0c|euB0_o{5ts3u52w?UCi|x0lXdLzQ4zX-(n*Ck^~xmzMq)r2_?%i55oFz<tRSK*wf>n?4!M@#C>2o;kfKF){l@UP<fG`E#vbI7^e86J;gtU!(GWO=w`ahoH$n_DVtp&DjAT>Kg1Ss*Ar^+MJL;QA)Ggs%k#-M>6@Hgy_OB+W^gCzp`6EX0m#3$422?ZdK{DW)4P>&`bhz7b#xi{Ap%JBCo=5WW`>x0fx4y2N3qi^D>KgxXPwSRX$b{c0sm}KK6F<iar9)l(&#tP%E2s(utI%Ppy0KEq*s#)WOVYrX*FnLT`}gp!@(hlRjQvTZ|=xye}Ks8IMA=|luNAjh%b(GBN#{`Y?=&W?<5`cd;Cvi?vzZ3<XWtBJv%@eUq3>VuDf=$xryzhXX4;ed=9At?d=MU34pg_I2lL8Z3BkwtAXHI;u!=f2ip8+%>RXA17?9x=P>grig&U|wMErcU$I0&UxBD@Nas=7w$eDx;DuT4>?8QvhYGRJKe?PyA?h4eZ9^9L!#Kqp#zo$3K&cuy`A}qk?~gk5`*)T1#T;Fs$SXOGC7wd5*@veVl#_%rFjj?Oe{`HGW7;ZBxH}ygjgk@R)e!#5lu=Ib#WAYnXEG99?AQ6&q4Gbt4UP|u5;}=Be_HCbO}-l;r5Ou)khv~ji=W?(nZo=9U0Bo%RCE=7`TYH2ZvkDjsTE^tWb^}>z0hMvA)}nYR+5rJ?rfUwWW={S1W(aDaOfnCX5%+8d{3fposg!Z)Q96Fs6~r?$c42>1sq$MI4qTXThgn*3#T2{47Yzy?NNarud`J`fC$ZAYz|LNPsDWQnirV^ls)jQKY7VL^~<rA4-gfUI*ov;0!?c?km+#}!e^(Ar#c-URzrp-)*^i3VT8%cs~*FOBnq_IF*ZUKQj0TLU*jbxE;RmQsn}e7$P)FKLOtVZgT+kds62sSaKzGffXfjDbf4OYe}3XiJE79gG9t+!&B!f(87z)TJq%m<cL(s_wS;007p@;D%bu&VQ?l>|f{f#J#rUde$?8aee6S%RChC==SW!Fw{nWIRZzPb01uB)zFeq$tDTemPxb#Ovo9y*+1NuWPtSdw5%j7Z?<Ul=^XL%(PmX4z!N^TCDCZwNnCH!9o*QmM;@F{VIgC<HBztR?eEV7q$cYiOOh%EPpj=~zESrc>$<i5E^3$xGH0awxQD0Ej~BmK}v(yb@c6Aps9?}ihH+04F<YXXyLh9{*pHzQAI!wjbM0XAAuOcqEx+6CCRWGUnQd)T>tX7{HP2eiv{QQv@iFX5u9mf+|TNVwUQ%A})2NP8K`KPRa*%_7Rix{@<_xI2_Nv<|dZ7`U_4&QNPCwL}7BsmX3E#<zv$WYx&k0ZuEPKnY2ah%+whmQA6$XNBqomuVf&H;xsT)kgzdegrxey>!V0q<@~`o}cBkJ94<C+8S9LBlJakL;R4L)brrmvYIJ@ZDkS;q`Op)z1%jmDHXDk{=}Ej^ofbKqi9A6R7*bIby4<U^9a5bu#1BjQlw78NGLeq!U9-4Pf@LvoOY_J!E*VxN;^6fZRaada8e_%R)~vO4*8nw;4aXkl74Bs4n+F+dSr)_Iv4Uac^C7gcH#XB&vN-bphhnhkt};w&~zJ^o6zN(pRjv5>2Eu&tOm$5xH(_A&pky`@03vsy$n^WVboH=4M>XlkU%9RpFaPab*%08(sQs)c614R^Swf2(sj?QMkfd+r?U*UOjdxyskk43SFDP06yS$f_}Co_CA<QK%iE7$g>_{r4!^$%+JPC@m`S@H5Z5Tx!YA|!jqm<D(c=*1$JiQ?C}Zq|1{LjlT5Djs$k#GU%UcpRwjPoy=e$c)dPJB91irPmZ|msep=@=jgFizQq{JjPjC0F~@cNmJ|Ju+LJAZZYoBtbvijZYLNN5V@G9i%`#Kg8AY0cX>--K8JX_Yvs^8qNz_4Q;qa>KoaBS+H{Y(3p%kCr4kW7Tvi>Y&JMf+7<6=+H0Ob3M_LuXZa}3>M>r{#ZO!VMZF)2r`(n3XiQ5D{&q~ZBcl$?v#&REnTm2beL<2Lv<VzpDJS;^aDGpPDq(r9O&B_H$x03+L^YD977^!AyUE9J!KwjK$uAV6Y0b7rD>yNM;H;zPza4>D`-Mv3pjrdtf<^(Z?kbo_}|U@BN(Nt+u6Ht#Ca$}O&JY+21<fcKn^XIz#4&U0)w+WLqM3V2h=2xxX!0lIl3%@MOqv^EOxjA`Oe`+19qP@P~@;F7gukWpz~@P7b>2B9Nr4t1H%};*Q$<XD1nk}2KVznaKCkn*P+Tkx`jK>dlXnq+(aTOCryU3Z%H21r}R2_&7m+G6Q`s_Fq|q}-k?)@PNM3Fn*C$niFQ#JW;P|(s~jTf=(!dk+)17Su#dj-QtNLhFvkA!>WMJ<O3YaY#@{9v9;}@boR@PXCxjYnxw0bypTTC;I(gVP#6YPVJx5jZ{%CTpEPZ;XBC}rQ(0UaA+=H9|C#Lm2R00Tj{)*@YM)x~BY8c(4XFvusZ-S-B)heI?aY5@T`(?$ISa`g9h1F=8Ti26oNm|xOoIoJ3heY>iAuG4tvz|XwqP?4*Cd8mfl6#&fZt!iFn;O~^da&2Cw^+<M1C@wOO=O7a&el?R?2t@)V%EFuR3{qC8c?-ZJ8?6DMX0Ygkn#ewDYjqp@FBa%;%qo=og3#d0wul_Rp<rtKdL#HFb^UXHmZJ)M?^HHwxb)e13+&oW2DnExZj>KN%e$rCzxy_3Ne>I>)19vgMW}Jw|{;)zcR7r7ONxkyrLE5ogs%em7%k=iEI<nI}yLAIf#=&()=Ar>oNkDDDGccVLB&ZPOzL*M?aiWc%ObPs+5Gx-G(~}*sQUHvGztA*xCW2(O8G<nOhJHuR)g$^Iz?53$?ENEfv8So()LQi*^)j7?QUU%Ow%N730%9xHrBLIMQy{oI_LSRs2*c#4P8F_{U}7EFe3y8VXKLHna2tws)pBQx8A}Wjn`~mOJ@$rcZI)*+`|F;sRHYA9laV6f{WG!O=^Iot6He<>1s)UB!tOhMe6NJv15HG#fJx)UI~NEm#>gRjHv2_WJOsI_n%Ir#2LDe!jq9cgk`qH2DQveJTsq$Rw5*Y-*q?$yK7P1%|{CNI4hz?1D|DQXFicK%!6hJF{S~Z?J@WKU%`d`%TKMr_6#azJ+8p>;;Lj<3(h(+S6e0dOlv;BJd5y&<@d}E!3=aP%!EQMaqs0Ij9tgCD|zKA;{}Zf|`|9G7ZZ;1`W<R0>H^Pcf7Z=xp8uuV%W91M=+baE`rd5YuDI7oiw<b8rEmotcNm#4CikbRreWCxqU`uyq(lfz0&Fm-@+4B@A|#U$wW6soYHuOuq@iV0I)07)ZIOx6AbP+X$_NV5-jv`p$F`_KZ{8zQjHE(4{gv+7>K5;-SP*aWP(1Rq|RK9T$|2sNygms^h9g`!FJn3c#vnIiRh8wC2BVZMU32nV(rT9G_uhSU*i@BNoZbmLO2WN5Arh$J^KUHvmym(u#XNja?D~Qs$)G-U%w*ZK3}s*Q_r}ysdHBctAivKdPX0kDl6o*%5)Uwyo8s?6Z$MPm<SM@vay!jo<mGT?bf&gma@WCCTE{7rQS0ED%dtnUoZrlC(Pp0yD^6$*<?6Op)@PsMUm8e2ih}HfvM+5S*psBL1%hrkH86T*I+!^UkB!oBk>qSD4;O-?=02y_hMxlQ>(}CQ=ujxotl6>9F>&ifYL{S-x3#eb1~00tjpUwZLt!ACa-B1QP1JbBaUj`?W|qYqu|^ORAlzFg+dWoHt;HfXjx>V+4JcBgEGan)|4ZS+ToxA(O6gOiXJ_tZ-!SN;#gP+LP&^eT9Sg@cy3uxcCKg;)?4G?GLkTPo~zT5e42X~qi{g+>O}|gedUWS|F~xQkEkPOP2D_I$NE38^9I=!WFN%@zct_dFi=!yXsXeIJ!~uQbRPm64T^EFcPGn){f7C;>TtfF>G;Zmhn~m*;tyI99>38F!m!!459CuszmnImT!SU|qVSDAL3mnkH0IjzNT?)X2(?f>e^Mwr@qFll!(qQ-^<E*i3A<;qeLlQ^eb&-Uz<B;Bn?f-X4z`vY`u~rMBt2eH4;CSvBjSprUyGdQ3tGQ7$jdy9!fZ!Nsao|w;@k&YLJ2@r0a6G45i8-I<uVN(bj~7jemJ=ovIu&h_e2!I(~v{e@--SVFwc+vFYzdsE>sgmFd~?sCCo3N^(sPHb*WMXOb=!l;!`f!W;J6A@-iJK`X3YVqX$h@(M;BMe`r#J*Z~(q7@O$Q6LN&VBl4MIrpM#g*DOZ{>&i-sO(FrG&S;0>HW5$`lth*uXwmdfvL@@n^uW5YBs}f*I_-zb7j6RAb()Ikb=c<(Dbgos>R7JDOA;B!+(Z{sV?GB-3IsAOi}-oNFfhWvLAfR2Sa!1PVA0ewn}YdOLS->s<UOZoPv)tH2G#g9XMl$0#C!&#{C;fY9=wU2PNzL(?{tFL(*bQmAB7i&%+$IXhh+ee`Kw6dSx>rFv&Vww7ba0BD(HPreE{0~;VvKRT87=`&_@aROMCRPjzzjC>Q-vA0JOdvmlC3dEX-Qe{wI@DT8X8klj(}GDtk`NgxONCzNk$^twQdqR$IE1rhy>1Ng1x{sH{5fFc+;W8?tIR&98vVrk>E6{Jp|9y6#S7R?JSJju@NuA+Y?4jlSnvl54f%bfxqeH~O@l6-Gphs6l~28OAet$m#ZImmc8&!)-l}nn9Or4sF5gc4Ug2w*xlE^fuZv3@n*4^@HsfI%l-?jy?0DGbR8l;lNW@LM$A$s4&|^&-x#cog-bEE{%j-Z;kbxI8c!7o)v77TwY1#ff{Rq6`1P_k~Px(^3q~ZnWVc6a`Y_sI>}0Y<VW2mL6ZEcWrDKTs6T49aO{RwR)3D#nF+~-iImaIp{5)}^ANsSEtN=lzh*fa;}lc$&$12?4$FN@c)Iw;<rLN`fa#joLq<rb631*3mz-%5bxFA7<}6l9rZ3PnmhTjI0QLrb#qQ~c&~d&>p2wDI`laU1Hq<G9XbIKUheK+2$f)Q)7`Lf1Yhqm9HmQ4ir}C3ct4N-#drhYe(*wwO+h+_)51f=Fy`{!+L@l2RlGQ%8;Y+{=kD5JBM^v;G4K`kU|6w@Z3@S#I-K4S!kc$!%Co49P4T@+tZ$<uaKJ+8n48-OX?m$0ZC-KwIJ)+$ss6+kLOsyhLX%KonCVw3fxg}17%~6~{9}38Mm&-~It!vR2jRHb7x&k82@G+bv*l>1>(-4;O;H??|DiSLZC_Y!@58G_`v0_TvisqVrVYUSw-Jhic`oFKCAun+jT6<<#E#-KO#DL0iWhHtFI_Ln#6dNF6dWp9)$!)ng$4r~_y^BKXKNinTRazScRckQ~$X$t&jPwo4$)H`nN%SX{U9G3tb8=W8xVF*F9&X*4BeLb$!_J!)dc^9^CF)cOT}Y~u*+b^&z0rZ-E-zWX&;-SF;Bh|>OJNg!Z|}t;FJKT>EvGf=g%@FT4_f>PhoArEcR8}RE^UA^7KIM%UaK7T##|Tmgp9asWn7|Efr3_#!ogD_Myd@~wGeG8L<egS!w^V$`TuT~xgIdH+GNvu%nBxF9nC{ki?>^?^|yWa+AK?lInPgWqx+rTaOqDD+yiS5HVr;S;aKIKv(KKy)6tcwnb>Zy!h={jo%IUXo1g%&8;KhS@6!$H=EWdYs!c<0#C$QANB4;d6Ho{#k70w%3)2`{YvXq95PO_v#08qymj1M~?yhj~Hy2J?kx`qjmcu@VDRgF_0~=-OGaQB3_EaoR<OcgB#NA?8QD$j6LH*=4L^`d4!_M9>bQDIR;Ls8W)+}fw?M)9aoHTVwjeiMas9gn2$mzL#pn7x#U&3`h8E(XM8%LMjmy0_HVDXq;7g|lZ#5*fd$LgNq>R;&ZDz2L<9DQD0RYL|5HE3XB;tvBzHCP^vw+}&^JmiE6l08M?&Sis0yMP2cfN?+Cgm8E!!_M2;b33RazYt6B22jy{2f*ykaSAjfe$=Xymbl1jMQ)p(KWMXRjfW_)@;fXLox)JU@n2@$a?*lQy1#r^RH+!~FYdf)y+9e|L&IY5=&6M>0G*K~S9+ZK$ul8&bRBKL3ezaPYQhQ^<K@voESo;Q2he|c;Kvx8F(%O!lV@``v?@I*m+n77y$7O7C04UJX=%Q9vrT5w{4aMI1>58d?$Kx@VWnjbIi(RL21CLjVYth9ASx8RJFq558HMBqZn#v$NTw~Qb}Kg7NYn>ZPNKlZF|uyNQPi&Gs2lCFa{She^;s1arP;jv;l#-7?$H#5-QnFKy!m7%W1H7qkapsQ+8gd(i65`i6Ol7@Z0#d+0!ORC@Ezj+>;T5*yUWGk+Zr^LQ6f%1W9qCOwjUMn^CT$;Xq5cgHh@^<INwR^GDx`dS$PHh*ywT*MW*6A7)j$MsPbvp;0Rw%T;fj~Zxf+3GDsW-6Vo{x{0))MT42tRK^<jVEqMO=?p5K&aTc{|6rz|UtEm7!-Fhx#EvUu+Hg_5Lu0BdiIHw9-$bL=ayYie<_?;CXey10?Xh0KZl|1wZ2hJYTKN^Oou|`je7$#5A;}7Q#8Da0!F9v>kotP6PnhP2<-zO@EGr}+aq7lCU*a-do49tQ{X(_DlHxXb*h6VxZSc|6j%)OGU%Tyf60IG>JvbRO%^Y=aW$TsLLOX#%xciq?^;E72p14Sq3PN>z9g0to(QAnqXx%L6UNG7L47beR-B0fUO;P!ENu}Lt?bwdJ}6|vpl@Iaa^Eqf~sCe5*Xsq$?`_}ja^)*e~4ZbJrvA*^r!Wf#t5+yWUB@)O`EwArY{jv8JG=mzFd<5p6M#FQnH1bH-W&bgf7hti~XCSWLr79xbF@`w+F-&9qFX{Zmur8k@<)-zAi=R6T~Yd#w$s*?-pKxG3YZc#hr4+-RD_#5USb=hY{dzxXfK~$P^N-)<U_saJfXqUBHO$T6Yv;^BPCeaFtBv8AA(CTjGx|NddpNnG|oek-5EsKhp?)Vl(9y0cfzhaCEq8V()*-=p6m1w-kh~S=^f#S-xfrvJ}3MDzi@37p|;$Wg|QDp`Utmg129$+T~S2kz&CAA}xUO`#(*e>=OoB&kOnx~e#PR+)c&<?*7O@QdWwS5G`Ii(=tj=P$~mn&Ou5j;lYLPKLJbGuZ{gt6>YKG@38<bZujWRTn0ZkY08_|O$JmsAhKCv^!?H@|>)tAnGyqTmd$*nyj4*rsqqMvac0;ltr2JxyNZGSFmo;o#7fx6STv>v>rKl*@)sutx=8<K`Anmv3ibdf+vDj7{~-@n{)}W-gO#aA&B$elt^uS*x4L&K96_Hi^FLLm)H~gGK2#;IpHVK<DrXmQIl?XcOW@zacERnO8_5fC+%0CarruH-XENgw0)~b>ERuS(0nV1C-1pzHVs~mZ|0U!KL=+UbUnu@fiH2(pbpy&Wk&1Y@cec0Hi)=Eo%Ub;=0Adrtrt0!9Hq$Q1Ldj`K_mKsu(WF@7O@r+YfZidV|;egyZ2hClw#Fx`5jR8}<Ot!#>|A?71R~ESB@Tn&m#0>AFhqHJ`Jt7DAGK#SNWSY9dok;Os=`iCNE!Vfj{!VYWp2qXWqtFqW?LqRFU`I4TZH0QCo7x-Ao+Kzy9o!0dSj(b`^hMlENCL1WiOJSa;8<}YGxJvLOywo6r*J7%%nJ0iKVSX$Lx3~nJDsAK|qLK@uM=qHs*>U64va|IzM>Br~Lo|D^jMS_o-=5_iFq`{ZHAlcK-tr$K8d8Dv|3l#fP@)>U%wq!GLDX77&)j@6k4;ID3zrh^suVl)D59M;iEE(MA0i2Sw(XqQz?@H6oi9kd_2tKrvm{Md1#F734_NNp?dUPw#5MHfzLAwh$kuXEBjg7gxbT373Xi0w)R3^l0mg;H;#ION6qOcn@Fpbm!00~1J3=Guv6SbjF^jGW?Ka}%HP46pyO}^)r{K>ORDN{-*MSdwGjbX}RP+kfLs{yY8ssRrNbgS=us?_3OEJi^J!{H<bLtQXD%{-h4!^wT%U@#9xUNDqxq%O_F?t_Jy6P;4Vfh;wLo7+Pi3m4|$Bn*b5{8CC)m!p%ODDrSzHCr}92^ElLLZ|IT2hza^dA9HZE*2%rkr!j@7g7&ndksyDV!9*D^dPMGdV3{F-B>CQMq)q<AnLB(mdbojZY~h~_drdgO0}k=MGg{iJel$EI*^Di8n_1O7C>A@R1vuf^$>FW42d0^dWjOH-ehi<Oh$nV%0O~-p_~6U-KWs|&YKa{`Db&tsi&>Zg<_soTKMiTJ~1O1QB1+fO_u)XE3V>GLhoPOb-yFn{Z=YqDi3ekZJ!m4>=TtCNv6%L(-y^K*(3u}ec*lYwhzs!U_WdO>V}}0#Ms!v2v@}FfF0Vt%_;7tug}GgQTyL9JKv`<E^FJ4R$i^WwEb%irR{Zp`o5?C+;;knsRIdGok57Ys1KUmqpPa>#+d(kaU*p4-p^h6_k9#IiCVa}_gG=acV&^Erx~FIK0m>KS0De#|H%0tpQYhQm}W7NuZ_&~hD2>>1PR?+)%X;MC|Q_&%=VW7QtL9bhYR8E!Dh`pVbx~|0L9Qf0BS*}Ycn9rGM>n@CQ322t}>ow&mMj$1#<&p^5Ww6;-cZ^Ka7GNVK_3}nOkpjzX=L=E@Lm(hMwr{zY`QMs#0!U>XY*7B2NzSB#ZK877~n%-hJ3GPDdPWmrXjf{V#Ik^nO!&rb0$sClW;(=|@&*GOt&&e11!$=^8-PLBK%hm0+yD#g?TXHf6$^G8x%Wbz`sZue9qZ6b5~{f)=Ojo8Z5UWI4~oLO`U^?9HCdq(ZRhtx!R!idj)%b!qsj5dsxcP_E%l@w-WQ$P(7E)DXgT>N<Z35cS)tDSJGDz=u$3Pt|q(+_m;LTemYZb4rA82!57d&wm)yR3W+0zxwR4y=_G%Ld8O{ymysKrBy|Zi<QkZ4!U|SQahTA0C++{v)nGX(fg_E*U!-HI&|3UTiRWRlJpyoHd2%vHsAkf<9T8UQu-$u>LVb-EAXjvOfn|VH2?~dWuby6T?Rthamo`_kwFA>epw`v4x$*Cia>;6JvNU-sIM<tK<LXIAkmcp%lpzmYlZUZ#|ngt{cE@r0ra0MSih~CL*Dc!*wVEPxIc#&G!;5Bn(n=f*lGPr$M!GhlBZ|&4eHKys3E(ika`XwM5Q6sbj9|Ovd_)>zN(28x<QJ*Zn!%=N3l3%KP120dppgqu8_8xG92X@-8I-8>m1A(dGOAy6j-?ml~aU`13Ha6Xz?wsQiW_bHk5BJ-sVEp;wA@m)j=9ns?9xmHA=ASf2302GGKtZ!WGvRzbO|0y2lXu)pr_QQwowT1M;DD_0QKJ$ogF4=L}Js=rY}#&8uqculogqgk<mLw%db**2j4i5S9mH9xKw0WdMv83e03A-(AF)PhM=U+?JQq>1^4B+}kkzY5`+wHW8j{hN7H5O;A6w(A(B>TyZ{JFB#bmjiQhkB4{?3B_Y~GR?p?Sc}EXzzj{H~E$V+aYst&?rW+eK<d&VDehOEoR|J7UgKXw99<>?RR=I;T0~;qQh4Hv_7)Et29xFRK3)6`-TsjfPBQc%4P+ncZ&c{t%(PxHWwx2ID^;yd+D@W{f!fNd0nUHM4Vq80q))NwZ@DoNCy`gWvwo`s8NpXWkNGPfg!N1Z5VE0S{%B*d$VaBnWY-qRkh00hN@9PGm2<y=opctLqeZ{3)cgt(Iy{!KBHFl{Ri7ve6Hm5em2-H7~v_$mdv;&9KXy~y<7D}YBdwV23e$%t$uPndSYq}Cw2;1rE??brjeii7ekD0ZiogP&}Kt)0`V%M$}p*|1z!BV7xeNYfd@Qb2|M)AM_#f60pNE2n^NtSiH7JVMy_M{g06U0wazp}QQ^d-t9@fC*Cq|Ljnr9Zm7Tv=G5EK6^BTFN$mOK`Pye%eiNn=-x1qr8k5W54^4C{jsTr>%0d_g`Dew&j?p`)<Q#;p-)dvm4{*n~e)pZ%mtRV*7=ns3I`|P5eZ~gnIdWH8c_QsZlPK)3}I4G#!(R3mU1R@kABT226k`;-Ekj)K|!D6p<UZH9{v#n?ajPYPi&hGz4UrWMvqX6Akk$#X1-mO05KeWCEMLtwahwARko{qTusB@@(D;sUK0BJ|2#)j!;IK5eL$A=BL=1*ZmYLPS?BJISTA|$g1>PmD}UL?c@%V9jtWK4Q;hS0rOA*91;?aL;{gWAc#qjd3_C304ZIDU68$BLx+H2^Q8AmoqC$&yvN&T%mZ%7o=U?0x1(Sj>=b$#hH<sHWdWllrltEx($>Gh8*LaTCf_Lnz^y4Tjuolb_NuIVf(6n-@#1KdGb=EF3*sr(qlen(KuvWk`=IS{*154t<K}<8^JL6M1;{4XyOnS}@gTeDhSKP`zZu<c<iD9Ij{E~s7DUUC&;$_#)~zDog+h{nN2pGZXM!hyL4Syh`xja3!x2vnPJ2GESt+5tGHpVo<<maBLq*cvEcDxR%}Ojp$LnQSV7>)&@GH6=s6nJRtjhR+>L+pZ$C2uBCz`FnHGrOI^}80xN<VrA>cBsrWlf6{20FLOk!GHEu1j5PpToMcMscqCu5gK>g&*<!zILe?!(5cTnA`Q2F1eWZ1uuGPL3y-QM>#q=7nk+6+U;~Uac4eD6av|&uD6nTrOds8tv?WTMKUMYhdGgbTsmNlZQ?_ORa$xnA**~3OG#JU-dw3;$~391AXmvn-@UKZb#%J=bzem6_vhV23$8JZ(u2mOh@k&AECV$bj3zH;F@$<FnMRttjm06r`3R~KVVabpuplRH98RJ4tJyV3OK2F6d4<e~(BtJfL9!NX{Dyb$P?;y5VtNn}e{n$gk@p+O3zJhdVX{@<{JbM)BIVB6<*M3gtcxvu-$pMSvf<4E47cr31w<XAz;^<)NTpz-;P&zf4`9V43`wGC>*|D6Kn|+bA!Z#0{V=i>Yz6ETgaz_sxFGoGcaW-2@~W+6|DYaD*M`6{hH^bi{s>rF1Q*(deWgLy{0)c{iFU2M5esB(cA*lni%UY&c+<BaD1F!Fd+l3#h%4-;?ulSGViW>Hdpq!@6xJNOi_a~4K5p50PO?7(GsgDC*+cfoqRI2zVR+R2PZ+10r=PHs!;w@k)$lZuK#W=)Mf3qKrHg`eNMaSHiQds_GUOXR>HLP>)Pc%I&O6GKyP(&(S;b;G4(*UXPf{1HQJe%K2j*%a&aw0`O<1cII=EaBWx+%M_ULFh2n3wKr5o2abdtdtg5UyhZe^u?UfMiFs?&N#pb^1smzmMxmyS*SMqRaFs`R&>f((0zTk}`-zY)usT2xJ$bgj4@FIJ|3W_#FG;7(l`|J;I=r@{r}CtT3wC^bo3_W%EYac*!qd>IfVAS(ex**6DxHzY_q`*M29;k~D4IO?ZJv=uiNLBr0JkqrR6TJkh(A=7T60vSk|+e4&qs#a-)T*~~WXN<Ho*OO)dk_R<jdAvy6^;*f#{^zjyX;cua__1WDINjjLe<5NBTMxF_<JxoyNNn3|f?+^UNiQ)4ALf3%(hMm*8dJ=TQt;3zAyCpQ)yB?Nn+7Z>^bZkjY^j^(b4oWN-sF_CxXGzXWNSlp*lBV1VTq^bs#63}u$wnvY@k%MU&4ru>{~-hN56DP;6}Mp&?B}zX^5pM@adVD(*^}{SToy>;2`-k(V&_~9MdP38|V2L@8A@DlJn|%8j>{0z+rVM@X;%U7F=39^&{{t9^g0WlO-}EiJy|N0KQn*zax_ih@lf5%woXnuGk=t!NuWC7NiM95La5F-#Un~N^1%f3Nlgb9@9o+SPMn`s14!#QFA#(T7?>y0jQGybcu)(XoVbkx!@XsjzNo>=DM-qugNzw8Wf*jLtQjZZ&Z<qyS?sSyYg7*0IW^}GCW8tZGj96WH99287t78;jt2Q66}!-iTO-cQA$`&WLy;b+vuSmT~BukdK78+AQhCHaktg-7^EueyAAONE2q$#7SbP9cI(zh?yw>Wu7_lkC-R|P7yx9AJ)uU@*f=c(pKD*SpU~5#0@}T|sZN1Ss!X!~fzP#3L76d8Fh=`QNGYtfP%QvOQY^{jIMNOotKgFLeXzPh%Todhz2zyYHPs3c>tEMLp|j#Qh`0~l^7NC=tjAUx5To?zw31C$!;SOSKO+CK<vH_nSNg!`;%*rb#=SuKMw%9|?KcyO4~|wv|9Ujk{He)$=d-*xa@j?g|IE=~on^9%XxjBOXaH5W*<@IgEuKG8x6Dmgc-+X@oq`XhvclxGR(y+?#D@KIq*^zgdcf%R2;P7&9YPx>Fh17t6QRvX%`()4FJO}7!%i!pXsq+>YpPO{_baFmml5>I*R^OSYwzF6*wN6Tzfkn%yyOX0c@yJ5OBsqb$=Fm$-HzL?_YHenVpb`7KLygVw6$)mVk#x`V^U?AScg_BKXVO1TWGLE-4XJ#Qnp1BHmxbi4Y`jmS7qWL0WO#&GJ-cs@F(l!&cDc%NHOA^AP<UWczn?#5aPz-8UkLkG`+uj7GhYHeJF&5jqe1O0s($#p1{5`+ainUe{0{@Z_Hiy#xPUC<?4NGO;?H*SSB4EEZN5z<vf_V+QXY@c4!msj{{vj8v$A-yC1&KS`uo2i7F%iP?mu_WAHL%3jB1lTCe>%%zPg&gyAm=rNf;MZqbHo%aEC;<cw{RUp_J~X%%);)p2imter=l`Y;PlhD&y?7Ojm#bnnttsI6roK$K^7>V>_^blEIEg=XUZx6tPBj?acVNXC#^Rqpy>1<Q?<*VE~q#~o7JWNIq%0`oRBKr_U}RSMWtniMb+vgbLWqXI@caMPz<2I30QDIOZBmQF@)_#8ZV0yCv~C#MXWtSY2>_vBzli6A9OZSWF_;z8^%lA#Sp+#kKthlA!at;XjB69SFWKh!lZe^qzQc$YzY$Q@1&DAR&G>TRT}NV9mI2o-k)zR&Ay$Zq+uze>u!USy5MyX8yp+BR=*Wz7T>3<4Ut2EC$j(~!3UQ$T#r01A=N-O6ZJD1EcB7L3qExX9CF><OtX!W5J!F(pwVjJd&>K#LK~VS)=Kp0A<Af=Bfn&3S0Q{>dzYpLQB{y<gQ)QO}pD@(=sd$9+xW?&?opF9tx_EPW#Ms@y3M(R9*fEFcXzz(mI+^?bP4>24EN>7+;^{e{n@G7xY9MCXu~$@K~V7H~*mY&mTr6nN)8Y$gY_S$G_<yx$Lp{iwM@dYSRMkiwYrGi%_ih#U5D!9c#tNa0((#+@p@1T`CYA2`t5aAa$<1j|$KNwp?{h7e!OsD4X#^7pd*Xm@>K7NITkU}&A3A}~D-$FOTH!Epkxqp()Q!wtsYgxbG9PbHv^_?5uM3v!dH`Ak<;+QafVxe>~5^)_>9y`9T%fIBlMjm>Yub(_({(6qqg`!pzx_KZ&U4X>n)KH(O2muWaQ5ll2DXk8J5OZ&(pG1T6K8qW@sFbsZH)(V~zD9hI;Q6<L-rg)jqDmy0T-5f2=FUsw-7KsUoH*P+O6(h_Oq@J02Rnprhivt=*9|yp8TzngmTbPZeZoYQmayjbv$EODp0HX3K<Aj)Ag~4v<%Bj6q<cin~62?fmWl;s#4f)~o!0MH;=KssA2f0l930JCsuGJpTAO}((q>dBeApIYqXD^PwOm<w^7Mi)h)bMgeuNY#gSRmku##z&7$A-9MD%@j7uF-lO`}<S0+i>t5+Q3N~e@OMm;q|NaToEUM(MeHx)Jb05X!d#~`3l+IWWBM3r8K^zn?!a4-n`Ug2Z0r+5v@nj(^FSmO~`ha#g<eFQ{tai-X_)pFCMdbpNlnj<vkuMk}-sDSnD76wyF$uUJTcfeq#&u+>z$zLL5=XY0ZD^JL=OoStR41pl3Vs=!zw$?!~m0ahV_2mJ5>_z-4qQ>{1VyL%?010v5USI-c{FnqQ#8ZA&|)+{hku6f>uQbEuSQF5SyoIliUt(OCy4MeC>c{WK&zSCsNTpHu93qeIk832%lbz{)(OV17}3T8QJMj0{1Xr?=~(*;AH{$=A+6+y4~`<wjCqOU%)cQ!0{Na@lM=K@NA~qLw3<I;fa6ri-2<`Xxod)lV1Q<fx0@Tb3sL%%i5d&{eX!P~y3qkwFouER9IX9seKQT{%EgD9X{fX~q3mA?-|%cEIK_lRC*(;}|;XLFk;k(m1)k4iMY=z}{T?YrTg(3~k2!=gog1dM>;9T1+aPZzVKWQhHi@dX<$oQ@kvSxKU*Mdc9pTh8{&3-(%ebeKSL(PZ@+f%@lGN1IKP(>DlTB?ufX;aibbD=ah(m7|kdM@1M&v0x~W`Lws$~^Yi@Hb;YrpG-vIi=!F$z(F8%U%Bm3L@XWl9YWSq<S&6xs6R&FltAZOL4%^@k!5opNhcXG;9kP>qycr-<>fm_RJYpJO^I)MonEm*=gu(EWND~$#!Ckcbvtu15I0IjyW<#(qa$d_a`lE;HfSZ2|`a~0hho)Ol6|x-wQd!w_GPLrI*R|?-Hp0^O5idFdDC}beqXztX1yv5-7{M$COFTt@MZ=#yzJ-S+2R}$$>Omeen{~9>EQ`Hrue~cIZ3Zan4c<du3=W(Wai028##@fwH9ffkJnIU&&m}CMJ92LBF<{&$QiOqC)=oZv$%Ih04|!jKQ%^XXSdO<UBx6|wfsy*1KbEwZ(;OiT_A>`>w-$$>(^))$>ZQeQ!1ZWhNTv-i;~fT_R&5Jf&;rhhm9*#h1e0e(f2*9lWxO=R!N;CjdpT6lju3wC1%~13T@nJVHs?ewimsaOW~2AGD`Ow`ve^ELx4)mt9*=FhKZ+ye*$}XMli?U)l0jmw|M_Mc{Q$$(K3&x<t8P3m9RiZoOWo-}7LI=wJCSm6kYRo|BPP*s03aY}nT37sJkB6)uk*kdYj*FP{#CYcCg308fB9hjT>QC3s>diVkr)MB#})!;T!KwXW_SQV*}N?-nU+J^J2rhT4#0E15iTl9x=57-hIoojq9I^lQC3Zyo%tOlgEkuQN{_<w#7LVz0qQ3|=__sh=N&!$J;UU@da+OQU(e4-C*{n@9`7y=I<ox7%RBq}JEU$#nWnCh!Tx={wK{M{1;J+88KM(`AmSvKK;Ho$f$fu%z{nw}JYFAoAzZOsbv?eMIOGC0roJlgyrTH}*ji=VQswQb_Pyz`QanB>{uSX`#x1|}fwCczmPAZJE&!4MukyuU2YxE@=KaBAy;1T=*E<!-6GY#WlpkbK{sR~?uqc!3LGwvvXmRvODNqO{$Q!7i8xwBl2xFq;by)ra>T-zPdogfkx%LC&9cs!`n@A0Wl{E&~gH1TXn3UGqK!&-`$EDwj*g_4BsA1vpgdAcK0BbSWi6EVNq0^jT19a>wvo3fKe7pv>?j!*$Y3rNZ;BTmmAL7qhC+-#{@DD@m6Ch3D{E#5m#l^a63V<D>DeTg<j#1WKgyPtBIzFNRkgG~>0JbRWm4U#WMHJMn3QIRpd(R*0!qPThC?TxF%`Q<yHNW6RbUz%ilAoR*0b9rRQ9_YE!*b(S@%M0iV~ttjRlE8HZQ?yLL_T6H*)S>rjN_*+miz*>L{Ev0AW`$o&Y_X{z#s<qXw*(wB*(sXVHu5%MA5)_J&5=cr{6L-hTEt)8ArVu4j6at=SJ!%^SPuWrJjvyQqor6F=PCKj!kX5cPYXs+MjjBX}oX|(o{cQ#EEV~-{V@5E$I|ItNH&!fJdddgnP6f*u0X0uOT{%i1eW6naee_L>k&}x~cfgsPS+|i0kWGmRp>t@#vi3QkWOHqh$@u{zxBjNvII?q0#mJ3X%V9=}sW+3X~ZK%af#Z*;Kb0O{n?-)IX>7;Czm2C&IrOsco=<HJ)A&R92sUDrL^}I^zMXQNut;V_)I46xa4)9Z^#A%_?FpJ){-dm2p=BAauu>nGQ(pIVwO-8YfN7f8sC9t&qzAm5xj`$t17dkqx0tgIQI8?beH$4>_!0%*h@(Ku~`sC%{Nfr1`o%si{8kX+Ior3oI9fi8BqYHF&BFCY5qgot*a&RNpYhmmOJ#AwIr=5tB8nA6_mi#I1+E40FVb-b9GI_n5VVefs{OQ%pVJkU?gL^)$H*$d+$bG6iDD8AW|AGsSw%&nNmEz$QH`4TX7f(8Zw=gafo{Ka9PcIIB2!B3ImR{O4wC@|q2-k#kc~3(K^uViSygPuBt{*a0X%w5N?mCbCoM$Xo=W+#^cBiPIo3zsi7?{xkM(gSTUhHJtot$Th-&Fa^JE`fdn|(W@pQF{x#0DYB4r1Qjjhy59*?RD#Jl1W6<%z9GnE`u|g@H$iLwxyN3}1rC4g37r0LC{`0^ZkDBo=X|3HwxYQ$*~Kt66B#@@5Ym}6d{|<6h`9P{5oFiAro8hg#Mo|}ypR*D=(Q+tKv~AV&xJ7MI~GAh3E0D{!raM}oHkgcb!rS=#fG#eOeLQnS{T#Lp*+-aY*lHQUXO!0hevHo<J@mH(<g$(_OKmnbT!yAxh{)bLC({78TqUdTaozutV)7sBsBc4>{eh>_!q>3DbRp=s2Z-I_Yc)!tr!*-8fykm>_Zs|C&uCejG{gspX1LIpo?h<#I<G1P?3Ob9wV$)_XRk1ZXxp0w^U)%{URq%>Ge8eDat#J#5)~zzpcdyGua26%xO;H=;C$nq|JEnaB|~uovHHpz#fOuz*%X~2c(n8zA=JRnBXmQqIFLwzyic%L%a;$vY&QeJ${RG;Lhs6N0VG;6yOqatpwF!641j1Y-h~|e4s;Jj7ifVK_p83`~WpOE;Q$cLov5CN)yHLXPUE}06eSQt}0i#Bdi}ykWOU<fpHyXr0xW~qcnuY<+^{lW_3T?rww}k*OYew6V^BICGxlL8P3pTf4mUib#6&5QF)Vqea53Pox#}{OY0L1K-S4te8lQiruKy<QN{jOCfpOpSw+&e;XkRZewy-+bg>+GsdHlOG42)M!l4Dg0Aydm8_N?I|BB=jK$7(Yn-KTBV>+MSl;=`F-)$447lG1*n-4agIxsE46Er`tEK-6rj!9(hdbCLf9&(z7yLHkGp`(a_sVI>F^Yj0SqY3n7kBi`krAqQ(EgKeds$x)2&YhayD%{+T#||4vpWF&fO|D4v8XP)_4Ty-KV!lQo*3_%0q!VF%KAjfj(<DIyVxd19;PY{)N)3?gagXkuns$QXCBx=Ijb@QF-ya_{sew2IK6GB_TDj`%0D(wK{RMC$7d{Jas7AfW08#~*(sXL?%aD~RhZmBR-R|YgjEw}VjCUAQrDm%B!ONo>nD}Q=lnW@786XkR70}f5uwfGE>AF~Ih87y`aRJMB;L8;a|AtLx0*ic&%YACkOW#vWRq{)e6olSZC#I$u#57C$2Yaw)Z4L5ZCX%$ZcuL{`pP5h+AK0cB@iUN`TMbx+uun{$??)&guxtswxpUt3)9yTmx_DgMwxI>vgp}B0ViM#OSroL)eLYJ_x_U#*QiKtgbZh2{reYe`_QM#Vq7fpeyg(fIekqbMxvml*!OLw3H6gUE=jJyX7&X?<z!+z$OH!aWjz}d&ZM`(yEs_8V^b1VsP9Z_h%EJVVm_R1zyew@wmIrr_eoigg5djT;bpdV@bZHVK<%mX>f(`M%%pefTq)xfCbZcsvvZdj8LzV8sWTv+PtHU2-4!@BmE{M9V$Yws`8^_Qlug{*L7pqi%HSVcml()qi(ZxdLJ_Ux`MT#}$OPE>GP|qswod&)vq+l?)M{9{vW>P@6T4Qk?c$dyvN+3258KQ+K8J;FSg%%H53%Ars@+l<1e>VW$k37q`qMy|_MQBzW<no{7b=5dL6`99qJ&M-<M#?+?sY8DV(f<)}!-y4vgkmpH<8=g=Fq4FGs-@Ft_&_ELN*(pYZ!2D*Spp7`=%+$^13*A6rbB|2Qql^)n63K+35exN*-mLP@3PVmX`d?H;Et1GXH;ut>Kk-c-q-uTf3~(b@|7mSqXGJxm|@k}C&`9)s^tuL9d1QP6$LU&H4;2GVgB5e#GSf2zCpiZcliXUVCyx4B&h2))o7D|Bmqq!e9GdJ%H1iVi~M5fgYgB;HkUO#LpHc%s*tYb2wuej?cuoj&OLlzI}N=C_EGBnTG)jz=XLv^k^$EcEG4%3&%=7166VkLuTiFS!gP~Z&RuSv3&|(c1~!X4Tew?W#bjtsFK~MNzXtfo6kc`8@L9@u3C+=W+ue3qD+@DkPnA~fr_U+`er5L+l)mD~1qLTByte6ljX{%zIE>py$PT9_{JJvXn~QKNyxIM%vV?+wEIFB&a`h{vxID$pWNEg8T?-6P9s%=9O0n?F{j(!M5=;PTFK1Byk$hP>H(NnNIseh~$2b{K_GT8dwjM>Gft`JlP1phu@9@x46Qg-<{7HtA7pxEDLP56#q#bS((^-LV2p4Nr@0ToaY(F9E0AF|s1AqPqc9AlC`ndU{@ZE(i&h~jLRMo$SY|3ZWpBrBPVvT1|xMF^S;rby;-}3)`V$<MboHXOk^-M?*WJKl{w(u+bEfV1q$I05X6D<@V+Nrr>8r@dxEs}FPO)AIf8J!hG@Sep?LL<|5IXfNvhq?dvdIZ_;*i(;N<bXsR*(R1{e>v3*>(L;bJ2pQx5imBjb=C^wVMH_sPBz67wi)U5pu9XQz?VTcLvQU&ayu1{5g+X#WOcz#JghqX<*H~!{8A7ee~eFOdPuOQ&Eo-76hiO#x|`-&%k8K+-2ho6uo#?GHD_%0;cHZ|c-N4k0}WX_7;~)X-uyF*Em{0g3rj6|kX7@)^R91#EaQ{??~v`z<p2UOSPb<#+^8eO3M<TWnNhl}LGQ(gnY)PUy=lAb_}cc)Ca{i*!_mf*o8gjr7MRk=4Cq+rmD2~S^dF5!2#$_|_5s1ok)2os0sB`NdiGJgqX(p+u0^9%H46>S=Lp=>WX(i0R^!JH?J;O-yDd%Q<%<^9&r<2EILMB2x|oO)uTkQiAQpexy~AdMXrb?sUL7A&4Uip}T46cJ4&iP6u<dRmRiB)<DO~g-QriDF*jbl6Q779Yib+8(KvkI&C>X9iOaFJk_Jjv7QsRUellMY|m|iCuAWAqxBN9HQv)$jL<~#s60-8(@Sc+CxRCioqCGM`SE)Y0emzA)6WD+8~qo2aU)xNiex(<sMBisl|r2~OcamO0E+-3reuG7@}I2aT**2f*MVNcusm<tTgT(ftG8+yy~z_54fpbKp-psTp=d6_^8fqx`KGm>TBW+bjTokS%UdF7qzQp--3OjTgSLLvj!Uu_(kHb!<2khFT1eA-DBfZz)~kDvs4#kQzknqy4k`f;)3q(}bH%^7)7A}s$|qdsQYJe69bq5lV03wfh@2=y!@T;H*Hvc&$RjVRxn4=>&*^O|Lm!lry1-KBuPz@J%4ep5J-b;Uz)gvy^LDfpSulWMFoi&`3$Va&b@sW5`GR?-YZMT}940o}~z!+?SUHt9)jaOoi5gAS=$;WRI|Q|+jiNKp{1VFg+dR6jXK3{GLe9m@1ce-40wTuvOeyL0cIR;Vx=SWlQCN!x4Q8$hRZf=g%luLGZawdrbGlmo*MQg`+6R}Dvbt@{YteTSTraA*RDX>Z=H``7{|@g89ppI$j~tEdgl{13!#{nKU~s|Kmq9=|uy-Ax0<6C3d_vtcm21!Q``DVc3?=;RZtP-GUq{|LTd>mn<ymKbTiVjv|gfMsW!mT*rU!q^U}=j&!fzag*t<n!Lzl1&caS-L9Y@RnGoZ*0tE?{k^%B+Cx-YZ~5UF|cS4dZ+#J5Z`|QI!FToV$cL52V*7Gs)s->6Tsb+9-LoL2f&{bXal<e7YrD7hTla!A7DU;ZO^|@?GBT9a~I3&0KOUaVxuk+`#IErk-E|2oF+>oE<c{^BHv9kS#qFrf781YResbarxl75-X@z+jNjBNj6xG?BmZ5H7lR@#0055B25Y;F*xnSdPpj<m>!$~j)*1dr1qbp;YqLv%O{X1^e(aB!GfLW`Fv3&U5ZpDNvF{~9Ew2R|Jl+xtrAItA2GY9{6O>0VrtE!Vj&>}1fNE{}sIHSK{s9wmz<GIEa&hu{dkhYE(7Wb)2`g%Z6c)P?+N%gULi$hx`gLg(>2H!i#44b_2bM*mGk;3k68WCQzE!wFh*(Gg3LPY2TV9Kd;5Ew1qE2OAr3ja;yF41?xeNV5xN=KMby9k4($IiDEm$XQk@<IWa+QDuPo$Va56)$}KO+U@Vs=mm54>qos!7v>JgX4pQ)W09mSDA_7ipTeCgW=-Za@X}`NBtEx(8eLAqLr$FSmdrFR*d(D~n{=#{v(QaGK@~b4Bo51HYS-*uQ?*GLbjki7@ZpfcpX{Hk7c)o7SP*DRFUfx2!F#rD-gqs0F>*a79^Un>6AflhC<SO`x|IYvWX!8(%UM{xe|>Ks+vOf@aDKFv?*{i%#?$;-xHCLVRTD%<Ev`)8zBZbEs@jbirvy8c|<|t@|j5bW!d9LItT3Tl9`*Ak$T9ah`tZG8i8U;C9DB51;@bLcZ92?ZBn3)oaRzWYj}H_lI?v#E4HS<H87Q)bu6YcV5pA^@RoB2$z%}G|vS4yLm1Uz^1}G5-4BJ7pWZhn90w3au7+*;TJr1v`YA|+UkNi8s5hOy&g}P^#oV9G;ySjfa%dx*TpYqKZKRTS+$09R0gY2NwvpYV8rfy-8Zz+W)F>(Z-r?Bp{bs+UCRog-2*lkCdn8%MpX!x<^3U-WAI({5KA;>Y=EMH=d;%RH{-^lM5a*^_xyt*h@?3Nvq5<@Mw<{GdYSRcSmDASGYV?d(wXvPq@_OB%m_9M!uAolQZetFi8<&>g(xg{f!sn%oOOez|MrF10-TTtQK1|E`w~2CG!Y`mntvz=@P!AD@BMy^`M5!}I>)^ubuP)O?|DHv&mIWZXrGKyAZ4B=6lu0ualPJeL{2Yr2^H4I<_`qyEo1HTZx*5TUzn3O6KDIvZAgeyr4P^*Dyl{iPgt{ADS*7=_kqMr7#80}gGIKv@_?fRw154?M@$~}FTaU=)iajOsit}X4<u{m)-Tip#46EEDQd2VFBT5H=Bt#ho0p#I*`=){*hh2U{)A~j538&0?h_$q&VIQiE~PMYV1CX-?CJfpJw<S|{)*;FY8nAk-G^=7Cp$uJupsiz<^$S45F2jK;@KoyH112ArI`F*E_;YYgQD#rW}j?~0!f$@POJ2teKLpLwO-9XB@NS{_Y}~@cZid)7$hF%&la!sPiwKQlx-$CA=GF()o{i?q{m4C-NkE{<&=Z(n~?$+j^7A6yf;o*s-JG*z%WZzjP3MgS#(_=Eo<>!BJ)zjo8<az`8#6hP!9jF`*s?1d3_&%$p^wvg*?wn2iG5+XTk`GSlIu5VDYJByY$^brv|NSHLvg<f3mjrr_SjK%W|ZeM7uD=#_7XP*SI>XXxkgk!rh%>)4F7wrKPja`7-;$MlZ4+U0Qd$B&otg@etJ&u`ol=im6tKKbZ-HAEb#D+gR~K{_~-tF<`p30S?xAEHAjLO9kthWKGO4#atMGt8FDz$QSR@!JPj}-rx+`5B+D`q)5A_zx!q5)A04i=t(cfF?y=uD}C+3Irx6;+x%qwP2#Q#+bQ@)&{`ph7M-_ViLP?sJ4YcM3$>f@^HPNjp~Jcx0WDtqkJ;);v??n(ax8coU8ei6%eQ+3can(uc3US)6Ws>d3uS5zdqs&kRFVjbs5;zv7l41{h<*3M^g|N{#x2h(64;e70#p}h+c*_Jw(A63g_qPN1u|{pO^rhPN<>Mui#9%!#5ayVc$b$O-A{TgM;@j!`koi}n(@gvhz=AyTyk54bd!f79F^Wz)|QVV(R7g8fa;R$?lX}Od25!|XRRo5cP19yuglv6if3%KVwd>n6H>lLFT(G&8h5tP>_ZA_h2Jz&S1V#K0lL$@lwlL3jYyDb=t~cJN0gbC;!Do+G(*KM&<7Kigez(Er!6IH)bT|0zcl2h$Q`d2%7GXj07KqM?Z&3+EG%jf(8ki@PbV_~tZG*1ZN&#U#*=`RGE0y*d7ytRS){skjwSi&5s=RUNI_qV<Oai8G-g%{l1=KAQIFr(d4aLkauB^(^hUO!3gbVOG0E)b<c1I;s!528^nH3lUh0tpB*oyHgfq+W&wQ$h<ODL;vU2^(+tHIdDqVtG7IzR@RQfd@4q%chmhrqylh*7wfn#IzBd@f@e%ll%Fe;utn}NZq2OrT!8SMZ6?9nFdV-2&la>25({T{njmX46)H~dC;@R<!09n$dyUYltSY-J$%dzAfasU4n?bA92XP}B@arvRyLX=LuuTZAZxZYA~2{3dBX!S`ExbcBr8jqY5t9$07n&(_e~;CSy7E;6Q+_1d{N#uP42;ukt|TWSy4-zhBS>k@mK6Z@;&uRlwfR-vrKjxz3|OI@qEC9SqWLNjpdT<E}nD-3Uqfpr%03nsM<{;w-@CHiS#o*5--O-NuWfkQC7OHGNv`#6PU03Jh8SspToTCG0YLu{jzJ1VKs`>~`3nJrM(HvFVpbJ<`U8mQ=>skiQC0ne4sE^(JtAH3gaDhAj!HkoR}H3+3TnrJGYvzJ>-=Y~a$1H*0~TIVHlFj9)^fI@ZvzX?DidpkEp=5k_p4IK51=Z)Z*aFsBxY_`~++)#%0e}kAuD{Wd|ax#jR5X>xoBzNrl3s!rC4S7Qrx@%42u)Qcd;0_{6uZ2Pd5a|>VO$>*imi1x6k@*ieQ|!~71{SR#D?OZtjtD81LwaiKi~)8A`T=hbo(rnd2&VJ5!D4jOyo{-8&u9;`f{HABM4w3IIj(nQDkkB#A#%9bvQlFHyk266d!>a}b`NJ{TT|?j6eI{E<e{u@d66I3BJ)BPDX0yb{$w}GrmmgU<!X+j5(I88RN(oYrkG30;Dfy#Ah+7UrZxZ;KHMzDY9!|Ew2!YznLzL(spJ3lLz8`wFiZ@Jg2UchGU29pdg{d@1SPf)DOGX{M>x7f2MPG`AA8+edT_c3SC&`nE68m(g^EBN;s|6srDy?Bpo(banFV2SWiq8$-(Hz3bWCcSS2*J1%Tjc02BkH~<f%*T(o61z7^5B_dGt~%MU|`}Wvg>06CF_Yn3L`DC>DI1s)!2YDvj79*fJ<~_E-7Ld!TMFRJz^7Amu1Jyn)ZDrPy?`#QZO7fB4x5;->&q4GL^#of`2u9k%vUvBepMq{Ko?BqHq@ln?g(7&CL_2z+Y^74f3X@m$ff>$8jnLt9lInE&M{C%BA+-5q90NQ-A>NsOe2B9{yxZkDho=Mj;$Qx=UmrR@HA2F>e0psX^Z;9PXvF0_oBakQ!avv=wV_iA%8sAbqK>9XURq7Oxu^t=Jv8wr>T8YqF4Vg7z=pr~HafsaY&WD1CWjYssvB`JR;f~kkL6l>7D-SB#Ws0mRojg=X3{Sz>m)h9lim~u+hB}dXZ+CWNfK=~O$c!(8qGjcLO{3dr~#!8nH2JbcQ&xZ--Fu8P4$oo2-ngi?Rw{XLW#DKSO6^%`xL&{8pfi`e8TV4pVf+}i<l_H@zPGTjA%*%Ldaf7gIynX*kL^pfzEFQAdsK@`&ntNBQ!#XH%?y$AbOsPvA@vWe!>QFy#ZyNTq`m9031L)*@;~j*o+xRPM2+p#iX1@vcLe%Y``|}xe+|A1bA&}Jf*g95k$Dvy0<8Hs_r3v4+C$BW0ImqZiF%`k}KX3maEw@QG6ZPYcY0!%b0#VV#u+Ag~wiTd;Mk!W<!`bFMWZ{zQP(OK;oJ3?96cdVK72<z3SRWs@rc*1Raidj{<u+ZqAi*qzW(ldQkWA8N=S%p+*O$vq8jQS+b3q3~gj;8ykb^pP_9$%4cIoW-QfV1;7m5qOv?2Kr7dTWmJ9bRvDmOE#$|rye2V4+UO2*D(u`fWO%Wp1mml)N7QegDJh_WIqKuu@CHLOb(Le3u_IA0Yi)AXrreNZp}HUJffKMHcc<h<763jVj8SvrT7V#KrDDK68$Gwqf)+hL~?9s{7r`0~>8D+{#%ynS3tboy5E%lOo;3;hz0#(7xCAGM_D@rorsLNaJVU)iM*?_%7z-fU>+?}V~7t4)oCqqtEZZB433M3_gk3Qy%~6Y3Pt;7MeH;$3?<ZS?0<jsfH;k2*bdO76r=PP#NafqSBy53m5;ohh2-B-ll<1*qC9S&SrbFiDM|-wszB1VpEt!#%x*Wy758C(sE{gZ@DvX(9M8Zd~xhK=>@6{oQ~R!E>5HXrRK9?z7YpnJt}+PV;e*cX&psre+?$z@eT5^ptr@!$RJ6XR%>p)2tsc4A~lJf%z(J-j36HO<-ge82^62<!LN2XA=d!*H+BEWely!RJ)Hrn1NT1=w~_r70!-lG}Snt0@LMu&{oMiGVk}DHUJrpV8O)O8@!U0q3`t4mu!iy#s(9)Q0>OOWjf6lMW^1jev|Wx4KlH1hCT8-KsUg<4Y9ty^m)^TEFW@_i+Q>u9Ck#ae9^&M1K^t<7~35MuMeXEy*pG}Tsv5{TQWdxv2{MQZSb>)rXV40J69b^!B>lurAn>*T0ekAx`T3dCK3Riha72jv$O&T)!nI!PHNaTm#qADu25EZh{micM|8_PdH-JsSeA4sFPb0<J56W<#?txf6-K?_0A?G|{$F@6^E6x{cO7UI8QPBiJf(}SIgU#u6!?{+(4#e>ifOLb=-3$#o4|Q7V$W8j@onl4jUp>!H|8rC@S(p@uCyGxt?BE80f#j0McL#Q)}-y}iXEE(5+4iDRvMsLocDzW>zwTz=V3W0hHl=aMqoPEF8XMaAF=cnjBPytga*CGc?VG!d0*EsGgytorbUzNH^Yd&AEU^(ak7n$?w>Y%`*WCo!H%melxR*(!8BO2Y74tG0JC6*(P!7)7S5*4p*M&2w+r6)vUdL^+k1M7y?#ys-LON^^Sgxe(EaHKHKFwY$|p)uB0FylN?|{0r49;M(68ROkC}3}vD0<>3yZ~Hx^8g0Z?xUdxgMQ2jv0v0KxA~8(nvstTC{wv37ZM%N&p{i!__d(Eqp0{5Hyb>7?%M^)U_$XJfMpc_*NG>xJiv&UoEuZM%fxagSYtLS|L(xddsV}p8n+=vs^W_OBg6KE!16uvqM?)i@x0hx5B9WC+jxhh=FnWciOnEPi0916EHWoXU=yU#?Y0zeTuI&{4e(N9>N8xitBf!n59Z!wo2+FgPP3b^dZO(O2UI8cMu3+V-1xYRsDWt6X*mlu_c;B#ohs6Q@$AEQhaY0aY2teq-U=4mk}Ww=`!095=&~2@KfJr(m~C>crl6miK%qqmp8YotVE@#E#)IA7afP0okU_+_nwK3HPTalksYK45y0hLZQafvMfw=zfQ;9ILl$&-@Y0TbY?wDP{ThPalBzNR8cr<UpEHYmy{^xy-(M0U@<<$Nxhum~TpG?c%UfDdRa9MK(RYx(T#E_y4vRu=9N^XBPM|6HDTJ42vqd>gjTBR2aKSy(vPp?r!UAmGpd~{JaWF<$n4On&;YqMY5L+y54qW}Tmvtd(y)-EBGhAj7>h(~IL}zL}{Qx3p6bj|jlk=nI0GBqLdDT0XX{oTHq*DR%MW|~Z%<=BKAJAtgbJTE(-w+H@mLv0Xiy^s?EW*FDI~Q#Fu&~t1<(ZGvWrORl0vHC6GAl-(q=hQ*L$VIh1#3DFVbbF1N&07{rR0aL$9Z1b7hI%IK20<5<&`60`q{Whx6I|HG||=S31<S%s6A+Ws-P=6`Bm?_bqUim(rx+xI4F0?VP$V!_V7`Hc`wrx5hL=7YuKa+ORtEnjWAr}5aL%zg|K~@nHy7l@;HEAvn@=NM*-S)h!ZX#kD3DjOaS0`fBGLk`-69o+J>L`k#7jW-9+q2<%)=iNbRwA?cehP09jO^2qOVL0VM&7`#fJ?KB$mmsiRMt?AY=klQY?J@$BN_8EPj*<+0qmK{?5is-e%sRFcEXdK+$<InIe@{2-le1&j-3B7=pA?}ON&rsxSdm<??={&u#$RnJh<ubs}+=pUye$9azSAM0yTy0V%;Zzr!Fdl-01DaD*rDWgN+);KB)jKnL`FNp|MnE@CJj41j>Il!W`K1ZCv+&IY?CpsTB)R1Y?+{}yT&sn0#*&c72M1&saIDB5U=^^PFO+t}B_HoX(p|*8O_d7B?e)&B643$?=WmxbrlrB3Nk*&j!RZXoeU*GZHG->Bep>~*-iElA@7ZWqwgvFOu&5W$guXJqpY4bX$>y$Zdsq1*3Dyo-tv-#)Cg`CW#txIiK9BY11s}GPxmkkh1y`)~>57cA<UHc$aS<2?*XM4J4CO6xUXO^!}K}V+AL;R6_X);G*mID@vG(n{cN)jcEs;$~)B-DjRHHOiY!A#x$W$xLLiLmp;n^_=u?Ku5-`zUIR?pReLO-x>1=7-Mi;=X3Srg7SNZKB5NO-9bc(1Y5e$VK|P>iFyIZrUic%&G64)7trO-g)hIggBMDXE->GJFY{OE(rp$v9Ym{G+1yV7fl5PMFqu5EPw=<ql$GF6h#7MSr!Saf&!u{C@wHi9RVXmoE3>MDI!1;NsC8-2#Y9Up&_7cgoz}Gh(?4-9T5<4I1me*M|RG3Y`Lw-B!DI+o<&mu8<C<Y2ObwA-q+Z!G1<P>MkXTyvk{$g-HU{U%YfyJ1ZIN*@hB9W4nn2NBUeVvoQ$u1!8Ma<ORHFNt+gZ~gQYQuP#jUAS{STQtwJG#<>Mo@++{GOZ4!^ied6qU60D16n2UK{Q=9wS+s&HY;$q`-O@IIGc5dA0iwl#+;s{86EJ`O0HO8^+P|P+L#scwUkwCC$9~++cIFD{KXC$=A+__tJgv!K!=G>hV9lM)7+b-wLI#oShpIL9iZ0@9VMmqa$#>_cJAOnN5ge;h?K@u(rg#4zP=p9=w?ygRyxq26qy`8B7HB{~?o4@m!o9WnhV$Afa+05SIg9f;=X{%I~Mr{n4nR@if7DRNFIA2wIKYP?al{uE&GJQt3uBcRDI20tn74c|^ec8l^ey+`pJiVB3aLR>e7y0an<GV|t*)q<&zx^z!G6~80HwM+ox<GoBEXg!8vlG`_m21};>gP^+F1BRveC5<`Wcqd!o9)7GxLNhdm%fM$fe|-1Q_07b{A_m@dYWTg7_-wh<8op~PixBD+Zrx>SSf}6ZmCf~RuIgC^5H>Jnp9v`rrnD}aWJf7;{kvM9EzC_;ihnya9}hT#=+LSl(J=Rt=}s+*jESzLMhj%b<Qz|FzVz|m!>Lp=OSB}(#*D(L^I`{@pCT!OXC;Xr`g(F5HSFkRK4s{$V^EzP>^`k0)~&m1rn{hi6DQNA?QI*vtcGv813m%L)o0kMr~q}HdP1gbh^lhyx!E8W%=xMe&lVJ)J+M($11(nOvcU>b2(>U_<+Eyd=gwFWvbyjjai1Erfl}-gB;{M`gHUtr17JJSF2dL8iTcPjvlN;_DeP^5_BXZaR3kujY_1!a6BB7kd+Mc1EyL%<!5C2{FVs){qJ{gl*cG|jj7LFjYrrKN!2BRI9!jOJ?AG#@Crdt=6+v%nf0R|?Li);5dw9~E5%;T%y?5m&9H<JYtn^7!Bl7ltF7LRA+$Yh!(PUY^56|#b%DifdUMJguIdmtTt4Xvy7#_%MeXu`b)0wBwgkPxu8Dd9P6*A$|0K_MlX~Li!dKg&2}rb8rb?JtP>bpl`kV-D^66gf5yza#n1;}JHgBs(<OvS5G1QcwQky(Mp~U)LZy@7H6R0^spO?-@AwCaAXeP8l^!NQgw9~723!_E>UA;k$;hOHr7d-%;vwL&6k;KUb=sNdkWA1Gm>#N|g`&OEkL@0uP38zAO?%LO5alH0U|4N(UR~Rin>qy>?Ox=qZ#DC;Ew1dm^SM{Vz2Ezy2`?V4S(lyz__F31GrK%l}ZLq!da^Gc9kg#BT5zE}27O{PAx;J$pVP*5p7XV-UEV@rQhN0>BYF(R_TRqScK&S6kv+g+L)@GJL2uaus%_v3jaPB#Q(A|kVJ1sP}a-Q!}0j4{j;?f<|{g!$whH{^Sz)QrvK95hU(F>qmBWJcF{dt}3tbE%HpvBQXZK>a+f;$DV$7$`M<>&zV!dToNERKL%VHTL}-$!kkbHi;UG6!gv$Atw1Z>^JrcOpcXuz`Zr4DWF^t?<5A#K#ZpP&lq_{x?-OyFAladyc!=ciG+wfxg~-0&~OA`x$|?BRV0y#`=Ys1wGPcwky6rE+aMv)AGr`j^{3MVyhDF=4!p5LjuL#gR8vmMB6ZZ&-sE~J{i#f(=1A{rtMy*4B1J4K&0l5HlsiY5iEeF3{q}baM6sfOh7fb3w6U>I7h==Za8x>R?+^i`@u>Ja`|I4{Tg9&AfkA9znct_4ddy8fdm;`7NKz}?;u$!{oBTK{DNf9SL_1Dc5gtQ-nN3I-G1{A43m(aR`?kagi2K0OP01V=k4KdIv^WDPWjD1%1dC`BRXS~aGkp;YY+&UC*-6cXHesG)%M1585<kCL-O%>;b<wSo3u?qr^<%{k#b6gowQv;GR~3w2T~~T_53e|@f+wj*t{>m%TE^KI9W;W7TN*LBDG;QPOkkb)4M-M9xKUY^sPLf^B>x~s=#WXdQevFpxds{8n62m24xVk(HVI4DiHyo2wmEY**S%#1uz!k6-H<W5p7jgR|uS!yCD?{J(t7CgbU{s(^1eqviTz_e^!X1@=#g`>$?oy(?oCjW>W!xUK+U<T`nCftn#I^jR^k27b{3vo5z##U#54*NH;9q8)3xb1gK6<KO_?Fe~Th5osqt@QcxRi)?;feYV_BLv$A$4H$?$TlV8^K?0W6pWz5*llt1A^*cn3AHXGBR3aEbIEhy6JS(eEyB+tXyK@(T2^~v~()p*rl)NaXxq1XtB!bewd2~sNM!i?V<(sM;<)Hwl%E|Z!eAEa!l?c$S0cZ+Db(2s`tDYj0In55q8nxZuO(&Ncfh3WEPg*y(xr<!lZG>CS|{Ya=C`(?L`>8JI6b$easgXH?!!pRJNLl~fzAD2%%Fm?F61cX^12>jp(u&)@uiDU$#kq#D;Q}bA<9+RMGCFjxW4vSxOtBUdQ+5kN>A@|jo{34*DXm03xKLA#9(*L9t+hBBO<N7RAL3ebhScL1>T7!U*y$YIXr08yH49)G<Q@HWT2=yvqQ0r~@-1T4MDSd&q@`B0(b6!VnkOwkNw>(aivhEOCU=Q#As27;zh2F~lDGSd6@Uncc0t9iu8W5V*CQXiG%+n4p(JP3b`tIIPKN(bri7JgMAW#MoN_mHJOND_=UOI&E`^W4!w$Ef_I|&tAFq-VIfI3t2(uwR4G*f_EAs5ulT9#%O;xu6_B5~-)f1T`A!3A5fR$vfR*1X6MjScf`+5&+Q+Qm1>DJYFr%>9wBNacYrAZ3@_^UzelM(j)hBtYIMUw}|cKLZ9p)fnpwl(kb7X-Ea!B>F97YWRxQ`7ASl{{IX#t*>?w8v0mowS5ybl7kWI2kA}SBhv!t2elL<f=M<x9oFp!Gu^(<0QZUPd;tlSv2Sg@VH+227jL$`BDNpzLe0a;UVR7~<}oUBcaDojm_=tCvu+H2#t*lz&ep2KQ{d#qMtf=&@sumxr-P9b;UX|3{fRlf-HxlK;ss<S*AK7+wGZ&dGand#SvdBerh*yufN%YElmhlIBP^dRn~?q5!UZoqN{z_S2i;4>09F2?%x&9f6RcLw-_f@=-p(?XxY_)cfe1qV%|YFUzyC`^hx&Wzb^qJv9@Ohlk(S|Q)(}|hFNn8%a8R%5FdCH0tmKd|Sm>Q1_>+<7aZTF(!)IuUA*vC8XTeWBc%&YH4K|$u)qu^7F-ZRqu2JPF`5!8-<%(0p79EE@Pwq$wtO<61c8I<`<H_)hnRZ&l-J1MU?SeLe_HJTI0aOH##(<dFs1@B55lVJ}1`LF+%Sv7HVv|pfape_`7Rf!7$>Abip>^&Q2#r~|6k#fQC0|M+7lx8F%ZA!TyX|0Rcw|G0beKtm@-5peG#kV+t0_RCnelqe7NLUpiIa=a!dtTW6?o5SE6uC1J_9@46|<m$Np018FPrGQC&H3)J(IQf#9XOlP~+IW@Y{ELj)!rXZ-Pj3_lcnT8}B6Cn7c^6(;X{@+(8MVa$v0ST;o=D{B)e-u^{%}oUBm=G#f4!LEfVZIDYOI_5q7QvoBr8`~~i|IRB9U>73^+a+ydIh###$9Q3lpVHqqfkINnWlC<t(Qm<jCD9-XX$l(5wf=sC9a5xjA8Bj*Mt+6q`U*<UsEl))Dyjf4j%kSyX@``zTA~2nB*4v>YkVN_a^qC^(535|p@GUfjrbR_=sJwq&%>UfvO)p~s4|~3&%U^7Oj<i1YO?$b8lu2gb9@Jj;rFeQcmI0h?ufzTI^>%n(03x^a#f9uoY_H)bwN~}SPif-vhw`nUVCw~*s~hX=WhsAn0uu+zEsoHa5N--WwCfkfaGdz;Mm-c0<9&>@H<~bsBAo=seM7-!Mu_SFjX*7QV**dDdDSXZ9F~s7>pb*9`REIw)|n!*=E(s`RF<pp4%cOtih&kVUeBg)`l(l+20rTuIuT~Rl0Pbm7B@>Q$TdVC*ZRH09~lpf-n=fWa}ghPm6rp}S7|Y^Q6RGZT43$Ysntt`G4g5TK`kDy&8+S`$QRA?TTLYBl;<9F(-+n^L#6p?J*4Zti1CRbQ{XvJ9oG07kHlLk9)vZTCBr_seiZ04Eqcd@wkbECS-}E>);?4?^$iZm1K5x`IOaS;$r#wgGNahbnuIVOmXBSo4iho=;s&#hKo79PaD|7ypWditNI<}UvxexUo0aiIy)^X%Uz$w$eT$$de(VW0RFS=Ip)@sVlA55~rTb5+cSf=3wn4-XZ93w<TwWJv9h;a6t%Fk_9;lDJK(!zkhM2%i0L5wW3{4j#uGyoBv^+M8&yrk~p)P|B-#{qZO8HKo!OWgw{@HrUL8qr@w95y(H6uJa_n!0OGo?9M@El8qavAR_88h#@+`MJuUWB@Dh{a>fOB@xZ5Jqqru9$7lF6^~><G0EE9{d~)m(@Hj@SPVA-`l=Cz!6PxKpvhY0pr*sEX$HHfo2>9VLwsPQY4kqEB~c2j|d^THyx+vz})@3=I^_rny{?zi!e<rKT+r<y-%~HPSL(8lj!?Yv8BT8xEdhUgH>AUCYFFW4^_l_xa^-sfZVmYU!`5fai8#Fca<qFN=tZ~U7kFlG=rgmj`q@SByTX7OA$^!mI!FOV;KKeK+=#oeW)CKh{Z1~FV90>ZMnOvA=J$UIakRwJLk?N2D#`a?q_0u1u|t>{KB_3`#?P$?U>0e_0<M30wjq*Yc2tn2lXjT)S1L;!ch6v*VNiz{w%$fufT^*2{R24`4Zx0`EUQY51nKhM2Lj>n^7N@$b5Fp7s8#PqSJksj~#956HO5CZ38lyEPojx3PGgkY`b^}Va1I?(Fi1-g4|f0@Lx5>->;(FH%4{1O(t}6*<dStj&w#mec?M3Bb~uzN=duhP!zU>6sQ_5)>6l~e-2v(iDBab9tn-V@Da5F503Y_#vY3bEPF3k8$?aAio_+GR<824P989x(RYnPx9^D{Vb<qb{wd=Sc>d7#8MlU+LgNMOni5Hy6~k7wdPN)H!-Xv&un4r5fc^~;I9XucPkSuQb0En|&AtlavT>TTEy3;kAPU02XT9cpUh~Lpl}e8b_h0VT0A!pQFR1oK$u4cHewiOrxoKIAm(2Y`$u@e4{z1KWPjb%^8ky~yT8vhGC3zQibe8Pc3eji);l<6#bmvQ{9v;rBCYfSmfTJUx3e35*IR_3}OpWm~5cy{}l=z7jR=IA3?Vw}Af;mK7MH_nGuvzdR<gzIvm;fp+KZf#TZ`=HHvD7p|cGzscTVQ#{m<Xh-yg{O3<Wfx<Zjr4$w_cXSJ|7M>!F`p?!)<3N5H_)HhgTp?UCefX?Y0B5Y4HZ)BjSLrD@5`m%V|pL*bR7JytEfy@YrS7%Qq?pr_h2)fh5*)1;MRw$cVsz^URIIIk7#EJE|;KkxSwu`h6vpAbUy(g6E=y!ekx>Ou%Fg+b&|vX^TqjQ4>o$VLd0^Z(5n3Pqz}?;xC}_0SD@xog!_|85hUcZkj-mL!PnNb<IHZlfcHO!lt=#(Ew=tRm7^Ecqa2E2haHYrR9;&=H>j_&N_mqXECAUwHk4)8U!7N_&!bw1?@k56hHlG&%7)aK1K^NVTvuzu!Lp@Nm@YdIQ@@GlR*O_Eh1TdYhc-Yo0e9|h0j$?_Cq6cyKI_#n=)_pDkhkpQk;<XYbeEESw8t)>5$_37}oeSlQ~50fp4<6XZgQ;k+0?l4h^r~NY))#`^f|KnJKY>Bob^I>*TJx48nYW!1p-~@%1(~Y)02a-NqK?W?RrVED1D%p*~BzMs#`gU5HMmwXjFKv{H)=J)|V}!S2A;A-OczkkC1#MGlB{NKgtvJvGvC`v|9j>_c^kbV3k|fAt9)?&xNanCorGy%fch)XrWlv1P0A#r1(?{cRKZ@@gYw8^&r{{E|E(MtuM~gzK;f>O3A5^Zysydwq;Y;aWp!v|2CUh$8VWjHOg$(M#on?^R~3@1hxrfRx4Xie>Cw%~Uo%z4g=~hbJw!LXet?QWPS!#UrG%F~4_Y<_I3edw3L8Mx#TP7j!Jp#$Ov_BQM&V9d!7tmQ2EL++G?&TD9i28{p5B*&ekP3E=83<kKlrw9!9i1hM^4@TVaC(7;CO*w7qQ86|N%HR3L`NKSqP>dFuCDY=v!_jB?SQ%^H5D1i_<H6MTx_X8BBPudfH5n@`Blb8bv98s8z9|dtqQ!BECJ|g`;52QC8npaP;C@0H5Iejcu<pkIV(qv#o`b9>$p^O)+iJ%vz6lRSzzUc-7yxB%rtXp(9B<}`sF^B??Z!eQJWAkiCQ_U>=7MjVU7aPr`ypB9PQVyTuSR5WYgl;Q?t;l82_i3(5i(Q^~nZUn<pXcFIefBNTlM4$P<fD)mw5+i@bE}VPrYZ()0$nr-I{&uC>(|khbLXVOr~^We#4m<LDv%%+;+&Y3w-(JV2T58>5sryFh=3)~sOC}3Y=(8^mA1h@SlxgI0R$ySsTQh~ha6CiRb}l65GSCI^HM!g>_~TZh-wp0<uiohtffdW7e~J&K3LXSH}nJ6#cs8Qa)~I8XYfW~cLE%G&4X}aMf9rQnCT@Z#a_){>|}(ZuA{Mln5a%j11jNqJ(_-2C6HhIW#DMMS!Aj<%CY|vX?RFrtVwECNRD|ehYsHpX6l6><dc7V__3rNlhKH}blUn{y1WdKH(w8Bu>-Op8aGGX#WoPcP!qV~3S+Q5_<&ZriZzT}OO)bJ*#M=p#0`R40y*#BUK|C8&$M<+oY6GruJgD*hTM5;)C#%=n)q{N>AmkU4d~qfCF6&p3kHKeYY{q1oS<i@<%mvJdMd-3;ZO|{<dEKi9`ws$A4h$!IzD@)0r}S*n;4kx?0#SiaaOQD-=nm#0WPlU77*tZg+a2_5IxqM4@-l|MxWref_Oy4Oc2%pSnWG@otdZwE9B$6R0+fIA8BVzCjeBX*c`Vh^`@Ts(4l^Is3Qfp`95}VL3{mq=Tfgq@gn(D4u$>N2;|Xc$R!_6Xdtud<YK+upQ1F_G94vItT|23;4)%m930&+XF57ax{0Pwm`c-$0vX@qN)vrx-#;Xd60n?F&+g4*n*3}Nq3kR@4rpR{5HhsAjgiZ9r^aX5#e(LG_h1m<#c4<%&0m}o87p*g(`)063PO=Ut6~Xfd(ZwLd(kI72^BPLeol770-uTb*rKIVBrP;5GNE7CsL`Smv3gf5zbVKnkH}${$!dhQ(M1DB&&$r<1i!SNQtxmye$Ky+%^lO0=0q6XHtvvoTT}03n|-JVwdFjI#i&W+SIp=pSW_p-pvOFmni`N|v<-}%PAxT8JAeTWL95|b7-sUdyWa9gDQ^h^4DzD$G102fDG*xw+SS<ExFIh6gi<l388QAaY}R;ZwX}9H3{TZ6Z?Co;!1^*iq%Uv^Wjw6zl*TP_WMw7^GDq5ZB07D}&=eg_A<K}j;S3jwp_RWM1$}g6S|9E=M#wdc>~Q<u&{_NH>&E3bhxE!crxs;|4Jul-A24%zq4QeUsHY-eXNp;xn8<-+-hoDKQ$&uD1tz*GdX2(R`L*VKJ`xJPZu397#P|*;t9q!$^bS^)3F~bb%oLC&^qN-JwmiA#xF{uJbjd`TGvgjkgmDTpzBK|pJ)#JOL;s+&PHCEK#huj)*pCOhi(%!ke~gnVE+Kk7SQE^w|5~4Lp+h4Kv53L3@yJYZ4}mzQ5<c#Cj39fW7m}s-H?EHO*EP9u3C;AsY#dyB6vv@XigHOp08?QnEYgHY?%}0CX)IR$^<$Hcvi)xV=nAPSY|$TTmq@Rw2GJ^i0g&wDD~<LFAt!gbuFB*E^itz0KjQLyt0d68EIRp=;Gm*ReN_BGSarlfQ#E+{&7W$v+gO2YBAANNKg>bcy+2JMdI_MeKB_AIhNQM-F?~9LUkhv71X?Y({ZP|Hs472LDDbVX_U<?!kxENuBL*58q{XmAx=8ayiJVR+c9?j<F#kG3tE>hvFysv)mf;Z(07<lzG1M<U=@mujLb)wz4pE*WMZ~vQM!2pEaz%hh%u9j*6$jA#wO~s|y*+yEUzzBTr>uF6Wo#Zb?nqk+f74Y|m4AOki7aJ7Re`nyz}W2)7(z4`B(vfq_#{^_+iMX4;>bHzz^RaXL!ezXT5gQE+Bx^8M1|vVrRh2VA|d<6+zP<>q24F%%9#)L0od|NwMhmSwKw?@V?``!bv4lQ;Rrhe`l!!rwML{k1(+v>QZ<P!h_YoxLVt&4RC*?rwE@?M8_<lC&8uphA-+yT8EBKYe<el8@917rF&P;$vX-_&P%eQ*oqgFZl;QA>{L&U(la%77HR3UuIg+9QAiL0fuMzH(;M91^?!#ul;QS-?9CotPW?e6!ZUBErtNJ<(IK=<H8-Ba^j%r(FnohNHPdlwVBw(`9=~ig~>FQUibE|e?vqi>XU%Os{cu5>$R*qFg6#3j2Angx+suB>i^1EDy)$Qp9O}>EctzD32x$$84ohmlNV5?vHh!Ld-35ZnMR?)}TZZ$NQ10T1eN-6Z1^kN$p;{P44_}0tGutCIE>F#vjxWRWo)0j}ktzpuk_Xg#t+X!r;17A0+c{8%p{^J=tKx6`6^c)4sd;++scz1j0=)a?*&}3MRhk=~o=DU$44uvRJILz*%U6$!c<W5bs{D8v;;v1#(2qt97GT^tt;$mW@>nh$vXfye$?nVRp&OhFOWodTX%vkNdyVN@@YK9(A6&u7X_8zRH9^(K(JgMHX;FhA#p>l+1geV~qQrOSw0lx0>vfZ$QUf$DTGNdTzIlS1;W>Ltj(s@r7HG6_>fV9<p+r7Vl9Laf7v_Npug?Pm`5eDZ2r9I^SN+dr}Ydo~g6v;0rm)JL3Hq96F@(a#(qI7GBD25+)f2@UVh_gMg%dna^Z@8S3x|L{%4cAvJzQcqW5sJ-~su)<vrqlHNEiG?<)J{ZRlL+;WF(wg(s#4UF2zyUSgqcp)Sk*5uEhqO-(AcV*@RC_Sk6yVaDJ5DA4^cSn`B-$IzNKh@Y%N3+iUu){30;f=HxqI8Q*PEIWAw1<8P-igf$$f&vn9vpFC*p2L+is_3FU*kbhp)Dq0k8@bFL@(H<Or}9cj$34|UWByVyTOt&0P_#4)BeCEk=%>cD7(R2#LNYQtM1qLakExzG|7LAI^<W1p&hq{Qob<GQ<n-OD+RJB?bfZk_-8+mr}CES=Q8(=-Ll3J_6^@AQ<qJWpzzsy1r|fJ=Kff~YhXCufTi$xT{$x)%6(-GYr`-xTF(!4|ea7%awHh6H{yLLCqCV<6Hx^Bzu8HC!9tAz!3j0NfpDBIBs*ALL6H&W49`eq$;P<r4|&BYJ`FQZr)_kQJi(eQWQ5ps=XyfVCq!{imNPR*4_?1W-5wR!ozGC*r6r>%s7yM&$|@fnCInJJ5z}8&09*Z^_z|U;zkH?R111z-1pa9<NvUv?^BGe4$=)suw1D+fmOAs%q!(tkn;S-Wk=mJo^;L*CFzwa=r*{FQfIIkUTX5<R^jJMN#T)E61U`g%{JxJF7%sV+@O`IjwhCqwvD6gP;Dq{_-xqK*!4k!~NGa<$x|Py5*o&il47MD5GGUa-3ZTUT54oVrGStrHAfP@cLfL16nY3cxUR@BT5}>qgl}3D|ctN#|cDbH_O^MC|{KG9ZuNnUS|v_>>Wf#sv5K}@Gvnckj!1I3}+g9yUUn-3>A(nqtY=WJq@e+KXt+-8{i+ZHHnHv7;<YURyPcbL2Q7v+;1ODP|Ek06aGl~_lT?mYin_72`N=Gx|42=v%xM*wWyn(q}thhJOmr0TjHJnBJ<m>Q!6Pq`Qw|Ka!(J@2$nJe!T?SOifTMCTUKm|H1+Lco=stvbx|IDUhYUs(CC|FkS|_y7iH4bJNqRyWL=dJXmns%oKr0BrH)Rk5rR1d0}F_VxK|^gXT|C+qzg+k@DUQ2Uh-Kp{DjT$!_piCZ4dqoh~?|3=se00q6eFuGkl9|6~vy%XV5>>4jkIk&E$uH$~n?2fn8tt_1J{&q%LC2W-S7r`FX(fm0s1b%sDojnWK*Dp#)KP^Ku**0xG0xMCl5`_m%|yqhaLUh-Y}LMmAwPE54=0?jSfCg8{Nx-OdIYql{T%33CIsBU-{S7xlX^JC<lMLFuEP3j<oYvOkUsxm%{Z+@^hf$;Kv}7a7#pi}m3Mqx@fzRjy9T_BJv=V5V|iUJD3RVN#+e;}T&pb)D1==*}L`)3WRV0uI?j`m<nP-dF=m@yz=UBDRx*M@Vn#8f!-1h+&L&h#C?G>T5Ioy2s$`8wGgHcF9pB+M1}VQd>%Nc#oZ(7D&9417GUL1tYHAdxke^17RgxJ2lhE-qwAR$eVh5BAMeudn=8i^M8`9eqKb4GFRT9_*X3LMdehwk*KLbD6J;ex+jtwazihnm1+*ltQAT|`O?I?Lw$$Hx-?GGS|qK;<@9~uG+LTj5)|{3I*hnkBM&9UqxCdrJ~%5ieHoOo!o~bJJgXLk>IdAm#0sDEQ=fvlnY{bzJG~YASjz0Ix0k~4g8TWFPc{t9SDdU7S;A?JsC-#NCl5FI_|0za6T%tH(h$Avt2CnAXGfW@h`~xL8)0M=k$?bIqRHHw!7{uuWtw{le%Nry{5A4OuDzx_w4&u62l`vlpPWB0o{}DnZkoYg1q~RqSz46KG!3fyHm?ojPwQpe@P8q0_ZP*SZ8$j($$CY8^^0#pnr3VZ^SMx^m<<!F1Xh^QWf!cv${|-R&2DBcPccbRz6jav;kQq6*@m>V@6szn0ft|R)#P>DzU#0*<}eGM5~tqbeP``X+4<denvG<ycMsckcX|Dqr-gZWBR|R>$5A{bq<XUyav(x|(HiPK0CC0*0HZ>dKRahrk=Tv-#@OT8WUhw^2O!hi5&VGJdtfvP!TBLLV0%ocO5*VWqeG|xo6cyveHfNh@#$3MT@8+yp+BEE0T+tigqPARaWmsVSkRU?57A&o8$qIRnp@sW0^|^Npq;n9k&AhW!F0adfwmn70MD~jv;OPgT~MWGF;hXTbL_5*Vz34Zf9Adr=%R#vZJ<im83j>^wO|5Kupcx?OXV-{^MGoJz5)A0VF4*gl{J!`Kp@5W`xbA&DsnJyO^AXv-UI8G!=zE)xq<s^gQO<R6BKEF_{FQqTrK9;B&!Y})w69i!p&f6-tsj(Yr7gs2(G7M+z1AHw>6<{sU6T`x5rbav9-<RxQW99m>N`PyeNfPN*Zrv0D+?|_0R5^d$CUOkGLZT1C!OaJhR#cSH?9{)Spq{+F6ENO3=!D;@IfvGB1FacmA8#`J6aMAoWAAXjQGoObx7o?^h!Klx6`Hz0iuAPEO{AL6NUxkTcJI*|a6*x`Q5oyDQgU8k37H=YQ>PG7mH1%g+kayx>{Mo{@|eWd!aJ4|(8K8taMzkMb5=-=Bk%ZRab2qGTVwki_F;pH8kSVbF5?lu;l(tAZb}v7bfkBkt9TRK)g4%7CKADOTzg$bi}6NNmT617uV~2yI1o+!@(~LcEcV4PmW^XX2Wxh}<tR={Ui4z9jE^A5o<??BKnk(M);emO2U>;U?pB>>manN{;Bwb7HR%2v}$!H4~Uzkcnu12ZCGQTyi%kstMffV5X-@xiwr)t_b_hq@o}ZcNk;mmlYPZ#9hB;=!eD19BHID6#Q%NCxGr`awlR>>OMP}Jf7D<fm`O)<o5c)7`JtT^3LN3a8>-wGdf>%vHh!+OrbPjP0YVQZdk%g)b5*Bj6Ny@r#&7<Z=aev4^8yxS}ILdP(?+T-B^$ekw|b14w;3s&4qrO?*Abj<AX!(BriB8^hglj$lJEp2N_IXYK`gtg*)6LJH4bPInAA|g~>dus-F_1#0OR7K&-g<8l9eWnydyKgvpb-Ui7XQg5g|cY~*}ff!r7(og4|?ijdu;g7VPBV~7?)(1)z4@v<rl1*M+%-ZI@GnH>9zrw|4{T7&#Ofp_DOIrNl}DW~wt%%|64fT(Ac({l$9w*nh?^IN!p{ZAxTz%aDefxU%0cnj;3&uDx^3jO5`6zk#iZ^=;^C-)P1I`x3QtK#-nh#~A@Gi~)M=OIZH;IWTr91I^IubSK`dJR05i|elmm0Iv;y+<q>J;mx1EmY@*(vT`Xz-cvzzx(Q6#67O;D$-~ib9Q`UXW-U(QN1iO5VFa)H!@Fnv9+n=G*CjE2mI|-RvD^E*~_00vx{LH4Lt2NJ7rg7DlqUIKZg{N$TAzP?TCirxGn`=ieeZ&L0YRV`@g%)wln>gq)(<|=e3NyLyL{qb7s#=6I=}hjEF^{tAJ4Z;12Rj760mT>Eb%qypwr($Y$+gY}09#$s}{i+07-KVfl#kN!f@lW-FsRx?(8&R9|KIQ81^qGL`0-!Gj*ksn49E@_qo*t(2g@HHuxa3v}q*==YJ7YOd8$3)42Pi$;k#i+qvdP;_j$4JDD3YWiMR=fM7p)dgnW19ceco?tcO%QQ8bj1_Y{Jiim7{t5sc@D?T^6lzp=PJhmBs8D2Jae-vgjU$87$KYi?7)etL@S|jdhwI_WcrgIhgW{h@Us^j39M52k;g|km=4-7_N77Wi4@zg4yK9~C|D_TK&{@v1D<WA-HD25vPLGXinho*o7fc{{F|dIzXdu9t2ayJ~9+_N_K=-~8z=x2CJ^Y#&x;sk#vwV8Hj1#5KQrzP&pF~FKE&-!wWy#hMo>B|H1NV#|d9Vrt-|eAP6R%(>VeI`4?p<QNf{3@uG@43n<$v6GG?2%`L{3L`N7)o{vvvU^+*|>cc(gPilXC#9zyL)IOi5H(gYaF0fkSw+mXj?NH5TfsQ8l8Do|CUzHxjaPpX^`itE7Oyp|C)z0Hpw<0HL3&P0lX4)iI?0{_fA}uCpuJg0+5lfI5vDfphC4=OT~P0vP>j<??x`QlBsnn_B-{-EI>y?hyaIEy-g{R_G6O8xl}Ji>|bwyl7OFy8KZ{Oo>hUZ_z3^bomIg`_5CfFKH}K82g3_2Zw^|%3k7uq9Fl8B7&O`;hQ<uLI<7#PsXzCW596)23qLj(L(sb8G(j5m}9(YA+F>3VB5(qnMv(>{L%s$+-K0$R&5uxEf07)q|a9xA9gJgGt18ADGb4|){IGRO)xd$x$e^c!Wavbvnzhau$AhQfem1wjf^qEx6cEm?tfl7&NlqzoFnZD)h|Tcij->7Q~!&o?yww-4aNz>NBOt1t6Fo8x{fi!SrvY{p8o#+(;6g9h(yl%jDhZo({@EM{Gi{k|IRYZ^I67u4u(UX+CKebCWqS@mR{YNAlDoL0t;Y2IO~-;nR(j%K*wc1OLuQ*uiag1+nc}bL8qhT?1QmftH0;bw5)YLAD&nG$Xxa<BWSMRb81s|(zF6BW1EIC#zd6<w>qB?o#oK=wR(A7?hUT0^)EcL$MvC?18@vGhI)>Y#c^EyNThED0;Fw8wDsbcAE<y-nED@W((G^0OJ{xQ;72-ye+bU*o1WJJq`1_Sq(FTCQyyYbbf`Sr{8i^|W7=!mc(%oT32%;#mTG)h%dov$Io^%-xYaTmZ>B4|FqPVN!vK;jZ|La|4F6C7quHu1$oZDu;ZW}^@r6+fx<0gIy+`hhj<cMNMHi=cd0F$$0ZX?hOPM?~fwX5)6h$ZMMX_|B?%j9PYK<<62Alg(I%!Eu(o2#}T82^xf}}9?I#hcAj8YK~qw2ccm!;e#N;9&RY)9$s=*k0+r>OLLXH8H5b1(oLG&~*<iUjgtI7-4$O@3s-MU#&p2$4k1VZu0Qh@%-2!WoJ%V;B%+NW^BF4F6EWhU9n(4z{og%A-~RB#=E2n>)Hns{tY10Ng{CI?H|1<(0a75&Kcky+k-Zh^5rQ5DYmG;ui9DYB<w6-nj<Oj~1h=X#9({S<~FwRr^PPhLA_XV)ytVt76>0EvAf;#Y~R$>^$V2_!J`>M>}uv3(cgGZ^f$JL3VF*+;dFv@_{`5;Er$Zcr3b$EVy?Fvyxb`V?%c8GYUWnB;}T9Cl75ORB4J&rYA=%e=m1o9|sqD5!Y!ofQxo8Co>2<lKI}vIc=esuG;A$XJ`A6E=#w=_9tbKsepY12}lUZg+F*l2S4bS#%`h2%CXPBi9SS6$mz`d_(;*L%7=rj*$xd4XV^&H&6ocb_wI+FxSV`9MlwB8ZKZEE7iRNTk$e;xN4V`*-KBa>ja1Vw#$&>(N}3`ujEn5!@piVKr*u9wB&aKIoMNFjaO(>rag;#G@S&Jh6#Zjku_{Ld7Na<#s;!tinObOkWKJ1hGk|t8=s;h{evji6o?TmW+@F*LWLWo!rA#dB_;lZG$0e8mJ0o5?q(oXY%salT$uZYF5H}N0fGwrOFB~!Y+u~BdS0Zu;*i8rGn)M!bvz2`M^<0s-Ck%j%4F`Ta@QK|GE(=TZz+uX?X@)BLFO8-wztQE(-$47LnGUI0#X&{FN1oWSD~J*6x!ezbYQiZe=}xH?@d1nx&ZCkEZ6Gdh$p)3QRf~6DXf)Lw^)tUdK(=jU3xo)3?jB;g(*zm4)^ghkn`CsEj1PXSJ)tj?<6f35giVq{z;K{o0u~0~xEc%IjVcxzsM}5vT?X;Lu1mPBU#2;Pa%MvqvPYtXFdYY=;5Z-W=8vsf*B7BkSR#(smYC<D%^+gI=pacgG>9uxD6O2V<J_Kx(C%(VnwJo4f_?%9d^)0#8-WRo7&Y<6+&@!aes7L`ddFE;(GD(aG|WHZzDfgSXa^>25r^ohJaxP<WRb@UiY_>V)^gi#&Hb7-{`o|J9<9AD)IsR6qzfGmm{C<NTKscAZbpN+pNwtYvDSLKowcOcbLFxM;}()0RLtWR7XS#s*x$|hd^2w=eNbk06%{SL*zoo1hPKrLS%n-?G5CnEajb4U6JoBAUpMI|B}h3ImK=sVTh>PzB|4%M%_L|Q9y)j`Tp`1ETh?kyPDk^%C7m$y^>y;0MP!MK$wN&2(*8hknn2Ekq;W@}^y6YI{UiP<t|VOfj)}nanOe$5(L0bVf{S7eNPgxWJiW*R{m}g3NkNf6)%##zyrkGL?xkm?x6+8T)q(Io1kt^N-2=3V8U7nNHE7mlw3le4#qH@E^W4;9mE9LL@feMu^7)5E)+{#f$Q-sdXeGpK*!8!~Xe4~iIJejjWV!haxiEytT8Cibz~BRWkXGR~v=*TQE>{Z=6=8pr<Nor`Z`subVS<R~pKjp?;}4<vCjx#ZfO}Y;oLt_s&qr$|rJHH^l=_%~`cD0z#<ToDlp*ipUkPR@2^wxJ;m2qp8iGh(Y}E}NaEB#2W?&a!tBKVe6SDW<9am-)6Z)=TE-@WEe%o&gI}%m!UV#dtqPD4#g4U0XKmsX}*MkwsTi(@O4K*aQRk8Y!COk=^ELr_Dxd;yVc({d%V*loV7Z5KD)N84&34#YIoL(_*jsx*fT+1pza#~1f5~v%;W#@txaa0xBX*@H0Qh?Z3*YiHKXw%NLA87P}arTW7y&hiFQ!UPZqwzlvuhG?r2|_HK9)rXK{PkM5X<(@DWPX~$bYOV`SH1r8dFHUQYIaDLvsKUuo!HqXooQ$rUToR%WX^YyQEs!G{IsTg%iX^8nzQv$YeGT=G9)>=Gh0UOSL|{%(~j+M3-<7@ZH4o_ok&h$iAl4zusC1@P!xYiyfE0w3pBoHL5fDEAxG$E!bO3b+zJU{j6RlcXnAgAI^fpWgeIX5(L$i14(YZXt6x+`RBN6OdSnW21Cj}dRj>rybZ}($$+*+676G<HG9lk!eR++Zp|I_`LPOQPALSQQ&WyP`hvGW)RwCuYCbwc6bupD&!72YWbJnqs7K?GD+*SLaX2~q^EI?zeyv^p<4fz4I4>}$UvmG=`TmlkUJCPAM&*7498g|&fC1LM195b;J@WDP5_^$XByaFU46a~?mpvMAQer2E}1vzs}U=*$9xHoiVv}+;hDQ32vDE)l_?S=%Ao)kPa5a$yGb^^?%N7dZP<I<;Ub9QCzZ%dt-9|Zd#XTRWx#mx!li;<ED3ifisp|V>}$hm0ZaXcD0Q9ldX?|W;tXwalH<uoKBdpXmi)wdyLBH)AnAmk~AMlGO1j!ML&to$H|$W^Wnl69d}nn}xiqcE)Y8^kCQj<6D5sE)X$M^R{wWmyGhOMxH?3x-IQN(bqP&1jaP6v>vvAA2vM%;#alqJ7=z=J*5cdY`Qd%nud$m7}6hiAf|g3#Xc98wlpm?M|F5ry~nn$|TLhqLrq~+V4!$9xkcuqI)o~qq>#tE4@c`(<0h>K(;<a0o6>P=y8)?eb&SSKI7U+?+?My-&*SWh*Jq~5D=dkVh*eU1%7bIqIHfZisGG~oSo2*aego$v5szA0MIeAlR$!tcdX#R{1Bl;Kvpu6)(Cl~#X`;_o_rakiceL-m1V>S=}MgPVX@2&vE*4*4s_9H{Oma)#cg#KBMP)s8Zl*Kb>(Q2Mirk)N+4{(?e}85hMYEOZf47{-Ovsw%At6kq96z3v`$>^mV*zsy>4!n@+1yC*U6`LjG3WdTH@TP5gbFJnEAA|;WbJy-nT%u){Va;XB0DlblRVJIv9Qlf(Vc;nqL6!;QZx|V~;ZsQ5GW;;7>+aP70WIP7nng1Js<=^RXG@*6p(2$wbLAM3OBYT64n;d*<SK!+$}R4=cDlAKg~mKLA0j(xxMP%x0hQ0__#z4CXTgQx)Or+E%nXgSb0PE9CFQkGN-hoAj)_#nRiqT1uLjU{?Hp+=16z&4r1&CLctfSr@;S{@Uh)Y7K~aR%?DS<=!s%d#>KUx`j4W5dS3zBn{sXV9y`#tl8xx;<N+!sFXtN|4&d)#AY9|Qjfg?M)2_4kZ8Qaf*BS(4PJK`w5!arM!F_fBPcl#k)90OPT7z!WHPPd|88<Q)>_q;i?dCmI0S*grtd7a8Mr{Qxuci~l;J=oz`~^5$;#5mY8sML$g}<&OWVxKKlHzq7^Gz{d9PfuV+5?{KB^agz4FS)B%Z<eS-y~|W#FN9KZ76#GT~hn{U20q%4vT-l8eZJVXbkUXbjN%g>rXjNc|ViH-LjuX&`;&)M0>y-GfZ5alLR3M`*U$F>$vz?h%-SP=&FJ-C8J&l{XL-fL?4OKmdb!0pwK4Ba=&12wnE_<De<q9NCyvQOIDYqx_CTlPP71oU{T@GJs__&|`i`CB+Z;;nk-4A^MZ6FzZo-Xpjea76-Sr04AjZ<5zBU@60x~jks^FpIlX#{q&JZoV`FMjEgMkbQ3W+kr8Jo!Mn`y%+tuUkUB`N5B7b1zyyO#`vWU5sd&B53`Q#jsZ8k{)piW%oZ5$LHdH~^C&{WHZxZB}XiTcmyT@<zX!P?TNO6aKL~r%s@>3<MyO33u1V<9xWai6fVI<r@B7IPvVjvnGH&5F3y!~QsZWw<PLGjzqj=;7nnC|!V2oodzbl^V92lE9$zUm;SW&<_mMUON~>(D?#M3KnmE-(tE4Bjmo7>WD?O|sNWQDb_cJQnG*8EU0}LR`L}CLlt?7miB`If|g7WA?Fb_3$D{;zBLD!CK|K7b7MK0N#eYoE{UQ=tkHTb@?E1K5eE=pny<z8BrZ)8WP?{pJC*bpfa!6kbijj+m+RKCPKDZiI5NV5K0vitm&Zo_Bn-yd)M$A1MeI^Ge8nsnBqXk-XRB4?IQ;fJm{!FH_dSsH`r*=_YsNfpu#<Oi0^iEfO-lUKPM<e^=kI;Ck(;?*_fERyBI0A1HK1YdhK&e?I?Hntlr2V6)od0aCg$EpUB{g#vafc?QXHA-LHW&$l5W951YwH1J*>UsgKuE4D_cshe0az9$^K2EsnCn3j-G;<h5~)oR~>|YXpu0Gc3cA^cwS8OLnb(WNoKF%D?p$((%Swx1G?pb69ps@k=Mv|1hH?q2#VsepuO|&5-TMi51HvAf(WrcCm~yNS@PPTFu~b@xu&!%#UBFj)Gttjs$+NUa-S7s0Z?$dv^DYFTgozS$&<(eLg(Vx6-mL3_T;x^-z6UQ9nPjHZP<k;(@rPUg1GuzX@%{q&aPSGhwSf!7jwoE)1o%qii7nYK3si&~jRIcWOwPNLbFFb4;7h9ngCX&*^}hzXnTtg-`P5GzBxMk;R9Lq)}*1Gzv}rkfMGL!nAY2{e!0|0WZ38etA$(#MoGVR;c%HZn0~ru+7K2u3egVf`O`4C~zT2`1K-ova4d;h@?sfta$|bfD|)qBKz?Nu8Sa_UVnS&=WOic4>OpfHI6?hVD}_Qo(gB0%mF_2NiHuoD?2m=6KYv5LGKJ?;|%>pl}&R0v<gT5Z5~;ZWKStxgEr?wa9Wd-A7;s-e8cKR^1+0*bvVJyMZO7N3keX|0HxBIO$vi|*(~8b$oa`RkpP3W=jH!mc%&*aj$?gKMFzUl>1A=#BDyK`7BE4_U?<&cYDTg_yK_3XKDd;6x~On0e+1yEjph3&&S_2<8L2fTT0^fR1zF7N$P-H`mmN6ZgEl}TE{Ry9g~TOYT-`;1Qzf|}(eZw9eamRh7~!B<#D3=ajS8p4MkX;yNfubq<!i|_ZnH$%A~)dgj;r==EnhR3+`jgNid3su;>EKlk&Hnenq*vk2ZRw-aH@OmZ~Z3pC<qzdXL*kf`LJ&AkSCEF%(}Cl#8jLj_b=mJ5JHoMaQ+H{n*j`$iCO#{PjR{iGI<|H=q#U;YSys=`F)k->VF0r>bFb<5_eq5CG;JIPUgi$X&GVG!qb55e6VdXO6q2Jp1v<bZSKk)fWG<eOlf5u(q-5XIk1a4E>WOjF$XdYWcxGnFSMRCdN^8P-OB#bmE%JsH_)m|tWD@~kcvl3Q|s)=!)U%tzA5YqH!lCQw_u95sbO`ye+8WeaQbioTmbH-x@YU6!VpM@m^CuwAx}t-FD?w&p-#wq!HdN}p45(T`?nIXM{a<Tk*p(X?R6)E)a%SusP<x#4X3L~CU|3$K`D3=euC6@{*bA{wlH2qZ{$1T)5{2&-vhi3f&UeefgCKFB#cEm>;vpYP8l;=wL8ywZgwRRGRGCGKUxH?*MVP{Oe_L0&^<1VzB-TF3SzsFjxi<CA|mCloJECh(Yzs;nOXdp@X&+%JPG&h)0nrE73P*VFjd?z8)~Ny>r!&CMTmgw*yk)>Io<y~UN?+M-O?3EGo%61CEK@TQYAoe#|xC?2!q7=z{*!n=F%Y*iy$$@#iE?RlghIAP&RT*kOUfNu_3`+#yAUEv0x6}u4685Q(xpF4d}72i(3|)xlpJdBEg4QUbrJlgo>a4SzviG%u0~d+E6?c*f~S4hBxM47AiCACSZQ0wGEvh=&^rn#zW4OkZO{2Qjy_*-iz}gs!w2=Qq8~8;jqk7cpp;ZK;^1@B9E3U!RjqzBl)bqLkftFxon4;R~L#}H|J-BF)Z*%-ecEzV)@EF={BTcJ&MzvYUSd#ZsoQ^ekUIQwB<|Cz{35|h7l1K__EZjAxe3C7v4dLfm&jJDaj?xCVwF7ik-FOMz|D}QNJDKdtHPdFw4v0gu?^uzVUpt>SZi%Ghc(N_M(5GpkfMi1p(-S^MfD6Y#6S0f$KfuCx;87_fL`Dr6(O2pB#MgD5Qi`NAR0f`IqW$N#;^TR{c`W{8F37_O6*2?M*ZcS0IMllk%b5|MrT84|kh9t;vUYMEDIKN@$o`wVlT<C}ym9Q3ph-Uv&Z2#TZ2<E4aYk&oU!}_`FCt2*p#yL`xAZmUjFw6_duuFg*F(qfgH1`~_S?OOZVAI;)gzi7U}nL*JWH2*1MSKI~PW^W-AAMURK!$k^_*ypAuKWyH6?!V8Cq+irB{@^WZ649kl2?{lS+uFle-3F~o51b?fJOBh>5uLEH?>I?5N?MpyK<YKmyEiK-7mA{HY(Q7lpc}#{NUwf085|8FlfiIQ#pgS>hjySh*rl<H@-&@wN&F$g|#_7<G0p&i8niXB=ACz>Tpbk<#5C>MUzoC`(z*O)Vwe`jUIcN-g1Zz4~<%kFZ<K~J>=C&s?<{}Qrx)T+kb2>%1ggB~vd*FM7SMOkYA!=kz&~X6-KS5+nKBeeIlms8u1beENnMoe+WuA8#X4<VryQ?6lo@|zFXgqD$>S$@_z?uE*$2K`Q5ao=ZFAXcOUo_ei-5pz^UD_vq_$@&xF!61x;1Zm|kN{1L?;{InMmVRC?nSYBF>?}k=NFJuT24lw<G&x(@-H&?BxjY#TF{OvZjxI8#-aH5hzU65l0T)6g6^IzlQMvjbLAX#eGe#Wa(oZj%PwM8;Ym~A-H1*}9QW5DOEF-YiEgLvo&eeljue=GLT+tynz$4uSBRtizS_1Pv2Zl!bb_zDE60T`kGO0qB^alrNzwxcxHfEh_}Q4CBO8z~>Y?L=*sOSHqcp+St~gok=17{`v)LKhEsDB^>uN!YB@1^8N}BXuu$^bvtkekQKRBO@TF4*|Omg#bZ({|@Y}GgF{dkx{^_1Y0Ys4evxk{DTp|9ZO?^zh_lGM~^VHTGXI$mv)<v{Vk?OsJvHXMss6@s-fCw^W0n!>Gi+1q^r_P4~_Ss`~&pcBh+jS=pveyI?QSq6|OJgtqJYuViwv??vsacsuNt_?1owI@`g=x|T7Kxj%IFUfRfgs<zsnbI7Ga#UNn#9om(K{{kXy7Jh_I{;o$$dPHC|K%8nfM?u%BSpa=XHqbXm`snTCix9(9MzIoVNk(yOGDrhb2<7J7<C0&<brovE*<un@=Y8Yk%|2^-Yf)M_mR~<TgEW8Juv-*E4M4kZ=MR2MH^`p3a$tl!aYP-P`Lx)x#nyb3wqf+Osru{6F3a5wVjUw*wjJ{*|FFYgZcoBh_AmuGIXd(Jxb;Z1SLvT3o{ITX0(;00IZF@Eg*=e(Ip~VReyHo4F0HrN&BoS;p>^dOYr|Nept9p&+@%0-l6tyaJj}|8#aU;K*CZKz@FuE;%z)c3LBO6ZS`%Uksb2VSD@`EhBGqD;*Nqk!ptb<@y!-a=!l|-eB;+>)}4&+wZ&eWXN*@_4B4rotr|Wz*$_i%>~|Rk+#FVh_wYDZi*b8Q3=O7hh5ku>z=OOaI_q%J!LJhP+{IsI32oHKK-6>l9(oL}Ek^drjV=b^d<S&^cU}IKAF+VI>wq-OjeE(h$AI<HL*MuJ9+7-j8p02341p^zAqvp0(asB|qV#7X{0|b;8xZMww_5H4*n5$p-dG}<5)%19_!9V_NdTbA3}m}RCrEYk`3V6yCmhKy=3h#ed^p>Kfl32-3pi2q9>9%*#J-ddZ^`N5DJ6dGwAIJ1EDxyEm^4^SODz7nU!SgbtMxVJU47S#%u#y$(+wO%(2C_XVMyN+HMWskqPJLbwi=Gaa7;9ffiRi$U5<f#ScY{316C`?ilD+GC%Hi0P(;55IP*=+4|1ElfHCW<#5VtIAM)(nPZb8f%l%1>$V^`D`*K-%G=*Fv*!{GKIcerQovMfM8a{NB-ZF7#>%^QBf({@yU_#{oNMkkm6WI^`v!9qQ5%=1DDP-jmX#%|+A7ZUSGU+INA~>2wch1Q4Hp-C;HD3_Wz~|;RIV&%G2>tv{Unc~A{fk)PJ9;?$!seAr0`cFe_Tz!j3!(0vhfJI~o1cZnXCD}RGN^}WShEb|gB~opd{8muG?zbXWZPCTk*L?x4bgZ`>XTat%}|MGq+3~V@#h8&mD<UBlXP@;)s%P>f-{>qMFf*>nAf)gp<4Mcyx$lt0xXN9_`ILd$liWtKwXM2&=ULK9*=DO$n+`;Tb!vOy*X0xU)5NVV}~lYLyiyXc?>v>M~FE__FX!{R7fNM8wjsi#&TFB78BTTE6v_1RHLc*2o9#TfoLmvRM}MuXe~1#?Sbt4T&5e%^gl?dM9}Dc)tyWW%IKiP25db)dOLA_iI`(h6Ml?qdDnPAFx(XP9SOMmVxq2W(DG0w$;sVxfwi3~JT2+P$I&S`?FD%<RDzjRmhiiRoefZI_O<36?8GVn<Da0=_Q|ntIkL_S#I)@j8Aj3}jgU{G&hp|#g$~Et*sYA}3Bk0ItztPqjGX>8Af@!!!3*ric{_&oGZ6EJUjm{T$m}a*Cg8w9MF_(-_AgMJa8nD!#j-#LpRJlP>4-ey1Nqr@CT|uyh5_CaHyBMgv86>;@)H2a_<U74tAiOTW$x|IlGKH*2}yG%<U3ggV=m^T<&ei27knR)#rL(85GdX^xj?Poh+|iS1f^aIag4s8Va4DpBs-(B(dJ7j2(Q^mK4XC;^=r?32an3$TyKa?<Ubm06k!HbIr`GVPj)7@&aI!P+ZdsZk5b&qF2&X0Z$u2U*T-zl4=*&0t|fd$%A{u`|Dw;bW@7}mn(%URYDv7iK}wNOk2JU{d{33c(VbTI>0kt{nCa<7JV+dOb*8sJv3pWL5nuH^0nkMTg2k@(;NUjX8a4p=R)U@#=F+&1=)p#DF+tw;=((%(OJ6!56XbxQ&kIctKoQl_Lb&KBK=)O9G>2<mxD)#~iab9_u;jDR#je_z*<sK$QeU`#eR>LzR~UPT0aftHgv+M%!U2w}yB8#<3>&PLAuIoc$XLw&Y(QXet1UJtK+&97=L4(p<d}CJF7j#?Lkyuf@Vc3jc+*4z6<5k%M8=S{u<EivaoBX;vyVSh9{}n$K_p`AjNO>EvfA*)vsH5Di~REEbp4}56d;Q*=@0-C>V&WTXS|_o&c!s8&@3~wEfu+W%XoGi*`e~c<|GOULI$0jvrU3RHNwpg+W-P;+#xl$Z3T7uv1A47DuN<4f)qhRSO7(Y8XrdnZMY#K-b<;Zf6K4gmYM6MFT&@0azxV3D3U$MNt;8LnOzD3^h~+^ZEn3K$clJ-?`(q;Hs!c@M3%cS{Monu8~?)g=J*GaJ!+PPmh&%{H<tMS_iNbKXU3wIXiKEfGB?`q|N3W>M&o`9&HCSZ&ko37y!9W~WtI|0Xz?HXt?4%d+w)snW>voS5=1tiTaZsjL}AbO_bAw?froc6hh;BfI^T#u<kNqh#|G6%MZQ-1v*Bi8CqPRtUk3-6C3KG^A56y(Ea)L+P5%syCf3zSk`^9x5Ygiz8t1=*GfS89<Mm)OK4sMa!MC?wg6$Zqd{m+R9HOY#q;B>DO%P9z+M)iDqL2t3ol7v#DH#92K^_W`q6d{k7o;{&Wn`6e-B5(uh~KGV`+s)PiXhHI_8}rf+5e`+quxl&JX@@2z99U;nocNdvGU0p;74wVk$`Ocf-hvwTue2MnIQ4r=!LZ>D66{-X?W!_eLD3jFq%2yH|ds|8s=omS);cHR9*BA=7SCYCRpIR*Rdx##eMnaNS-<xMd#$gHD!@QVj}j7q#4BA7e}DXx^_zMR-dC)D_E=cwKldu1=7l1;_cN&;*m&4gea}{E`gMDHzD`av?iF*`Jv(1bdy^r@*O>jK38nh+DKL{xp>JoJHf)OB@m-7P~eJ0l2ZgCK;75<vGG6Xvt`V2U(XhI?CTJ6+u{YZzZVhgXltyZ*3pTnRUu;}ZVq_6wf~W*M>kV=QSTr~lam(dR-K`MqTf?WXeo4$Xb=DW<k~$j{{kS!GHG=J>PB;b1qtvY1@5vI2%#3!i!N3VaE&}vCT=WZFF7ki5HNZsc*qnFQ&OdHE@bXkOk?r+!c137T(?quRj~~xLfbL?Uu?h4{kqc^DF5at8}JU4_^AqHvX-C806z@MiKFyfxiUG5-_;AS`*F39eFbNc5)DRpxf~c0XrNrt`8*SD*)4N9yH$hjk?!Xi_6SAv2U2hL!MBwT<<lR(+WI?5xAV+xO%ZjAZ#_@pN%THREBvl`wg9_=yZR+3!;J^hlx|<hyZfVU($~6$q`|FYzBAco@Pyg?pp9ny@Pv-$DDr@8adi9HoI_WC#;eiGRA|Z7o);Az+J*mr7O-0uwYSe}uJ{8I@an&LrTZjSt;DOREm;A<OJr_}UpC&j`@~2CaXs;glsFu^CpGddk6@d=T-r_q%;&~NgSAsS0sjm(wkAZga|eKi2n7%ag3B9HdgF-bS2SZkD1)ZQn+=UqHsB*IQ`yAyAr@HID}iB(4cFo*^Ip4W2MRrwXbf85O%4jJsmI2}S3oZA*Fw6w9naM@rIiou8?dgg$?Oy1A;n7ACCjcW(JIC2oCL|TBl?Dw5CIb6@~)v;c%EH7QV85yy5R7$&mF*RQY(BwU}N_1S>-cm1`Mh>0aJw=6yK2Ouw|d&o~Xp1UKbdw<eW2L$&tj`5;(Yx?Z$!9F>#>qu{bZL5nPWrgrldnf;=Q}h-Wmn5;P#E0(}y5C&iFpnQ*h?^ZeVCeA7?=<tA)VajDSY4p)GD-zsQQ!wx<gk~_@|)INI^UoLI(b0a`$jVA*D?fOGfFP)zrRcbuZYtumQi_pUB3}2~aqjpRKU-#7m_z_2dS)PA~F)}Bh=qpm~t<R23bVmj~MtRx1U4%zAj-H+x^lpk4GL}`Mx?0U&WczR19Z&@37?+x~eA2@Ia42W*fmIuue>V!iVdgG6?;ErwI^|qp_?9M29W}8Kr1*SVUctubUaM=&;&U6*m45(>X6Gia*zqiC_>~Se1Qc88?*uKD2w#b;4>rx`6EJmCi5#W@?#K!GLlwRLJsdSnwq+8!b5-DSRs>FLG$pkpHH23n#y+%PECS<}DOn1;O<Vzb7`8q&Jae6iOvHHCMgO5YogxKEo>kukk>eV&BZRfBFi|l&krmQG@@|S<ouP|@y0!Q$`>9ayC%lB?3oJ!Yw=x0SnQ;sWOJe!(1-eubiqoxym_<8@Pvqa`=(_9Dw!`{{W1O#AUvyj|r;jDcSe9Uk#{eWbibzz8a2|?_2rl!)@F*LXHvH8Fm3EAIQVF|qxu;VVTPNXOxQMo&JOI`8DVxKR$YgeeC#W6P9-ks7=U-|oU-Y$;Gbj`fs!^Wm0T3dvgbdI~^1o0dVl&>k;SL&m>FJcdn7(}b^viqqlakETV-aX|mr6|B4X(6g<8^xpTHKM8Eg)R*x_rU707pn%4mPMHp_uVOj=Ja03`XfUN4?X3D2^hOUCo{C7J|=ELWFAGEi?v4V*c-#9Gx|>os(oJ$W|eXHu8v{NvIEE>#5jnzfZyt^6&<vwApR{j(C#P%9nVu(%jduOp*}8EgFTdplh;_Xl|w^prZ9&e#k(uu!dP0;!h+kwPG$^Y#V9+h$6I1x5bj^ICw&osNKp~$%W419<gEsUg$MS?XkA;6KEiBP%Uj1lBNk(89(&YkNmfs_Ps@@bK#IDc(nli=s;NbFUf$v?uP_4rKNNNq{!#{7dLtEfJqS+<LH&eI7|lTkvU7YiVp{eo@KNPOLg<noW2A|l)=>vZEw6!*{vm-GE<3YmX}haG1ZWJ&mG4;_QN#BM$|)6SDlh$FX~02;MlSH!tFLy*4f2EacZ-3g|h=Wi%ZkRg`c*S-b=F=Yg=r%a`GbF)Mu1<>F2>lU*xhb>5Kz*+Ue<X{nbpGA(*;l!$fL!EIfBmBSaB|gMe{oUm*GRLmnjxVPn_%Ws3iPA)NeJON0n#NDNKcMJ=HMgu4`^RS8mFqC7D)#E{(;wJ2TXf+jpJkR1cdenKJl;;==VL(B9l1XY)Q$0qj;&F~o*@+G{;Wzd)OK2rOw@##o*960|<LtUNqmcDfWy#+csFK8HzG_R=oqHtJz5?=-Ugg7RI7m9Bwkiq8|ByFV0U>jq%>25ZCj0EieIun(3{7Yk?9eQ(eT}ml4z3)g8MwyxkIKyV8EjfRU#7Uwqj?Y-ASG^WLV4ldXSdaj-IeE`~4|(P(*?c5UA!-w(8jv6sd*8JTSrQmae&9=L^Lv)cWXA|r@%4MQ5N`>EImQvYDx%*-b2!i?&uK+#UDpG0l>D>g__#QjhW!hw)CvY0c8AnG8dR)NMAyD8aBQ4;4ilhXF7Xu@gSgjc!CUw7Jpiei!}Pa_0gVB#z*Pbj4zD68lNz*LK5o9as>n=)^WUBKt++3CSvo)X;<yc?XTo5x@o*BX6LotS;bfKx;$+-YJEucH-ul}40b)>D8S4>Muz}2mh$aL6J`V6B5|eI{))DpUJ3*O=&2C}2=k@_BTRsDK`E7fkvJ;5Z!N1d>-96pD@;lw{fBAQ2rY=FYL47(_{>rhDwdA0VJISi@YqOR<f`8*~yng%wNcXeBc1|o$Rvyi>&r%UwO^|Dz@qQlTU`QAX%KiV!T5O7eM?#AVK~J_2%@J%87nza6EW>vGHJj&r7&jsIP&p+PEVjWcLCHnDk_HzgqumblTJFif%8RlrB`r!Y&ZIO+;J^3?XYHT_Rr=OldY|4$LP2+1r^Ga%4bb%Gn-G%WGt>Keq=EaGw0$D-T$AZ6^<KrCwF3TqCcF(h&=%cL|IM({4?}K~^*-j})hfK3qJQ(IId4wg9rfNBxLS`*ns0#aOfc``=q7h^K?zG5QRA~(>=p~U9^YHRdUQKzufCa+gquNZ)|Mk+e^wTn&Oa|%#W2C~yp@y4Niu;5Eu1NhU&&8)v=PlZEDadgO(3fGa$<X<&Bdc-&`>%#C5_do%QXqqK3N`p&8vJHun4QHK^NflN3ggVfVRTa|I6l(e5PpIl_e1%$;;wr=Oj{Ed*myQ1Pneenzh7Ywt(l$D}v2Y<7weq;(XhvA~@0LZmKXCX`Ieq6}w@q_F}%U#5*_&%(@caP{C>QX-{X#_!bzrSyMrW;M~<tRWo(E7YjeaJU+W4#jjBT6imM_mh`7y>@A7?n(eGhn>upf6r;Uut287Uf06|2T2$)^BUl_}>`%IJ70SH-ED+Ezeyocb=>U;MoLKPf5y1(xU)QkONeJtZt+Ub5XNoTYZ5eI`(~RO6bkAB#^JmUs<AB@o-!sT!__c9)2L<ZHn=NH|x;H@H0fTix@BAl_x1WSpW_MGX<m#dO=@}8nb+Jn=ZT3UJABueQwH2U#Dr}Apx_mZj>MJFaIHp43gr9>N9@t_ZA+L^hh5)m^;~{=?(Rq_+4}IIB_TZ{w1g8ZQOHth!UeXb-@9-Zetjs1M*0V54`>CmWJ2KCXNd;LQ3H4-#x|b^kbuGlqeR=Ujtkj#YFyJ(zlVab68)adU!v}!Sgx-bg3pXc$q%;nT^xYzw49kiN3Kezl%tVh5xbLI3ohqs_eN=C|A;3MY9eJ<^75L=<WK>uY>xrMcAP%~-k`1w{^jrvrGh)53(oo#38P<5c*WDN9s<fZn%3#)c|1s|Jex#-1DJg=#%_Kiw)Ke}NA)2I?e0(>jE{p5UT$k`O-qg-xm^aT{<Ll^gNy5y;S}w$C0UCm27edg~)N}w}JX#_JX7kNKhE#wqlYmW*JPjKn+Jw!J()Qc^I9FJO$UN_OKE`V(IwhG>N-5K960vK??JK<C9<DYZIsu0PI|1qJeNFwjWp6erZ?@Mv?{DS4{Y~r(?{tU^jYot8i0pdTvUPjkXNa5oc%JKsu><3wdMEp~ezxs&lk>ON`Se@6Zr-@5*LXL*7pxv08_qPq!~ycb5IG@H-Q4Sjt#$jiJ%4Qdcjs@_$7lTQnD@1vIhB3$GkwF!W_o|C&Fjs1>a1~k;^iMUUR7+2lbhFU(Baw8bcEPQ37O>XFMjLBd54R+ea)(^-R&duHRihRcz&Lknfvd&eC>OS*Wv75TtGu7fz1fd=cDuS<;_IIJzxKCM1Ob1#9iH0WX*|xtzSL6G2K_~f9=j!WXYYrtc{&*_Vm~c8c--MR;Y7fHj~X-rgzhm60BSsSC~t|<e1_8z?p8<2z8mN3-bYGrbTNq1zZ(e$f^sCi{?@la8<xA*>MSOiM*RlLbTZsc|Y^q+kYZH;%@qC8e^%2MdZmqAcVznSsK+!2>`~f3l;E);CMb$is^%@+D8omt9gr=sAW-YXmW(c1ST^xRb{e(rNLU3=(=7qncXT`U+B|b<_k42aB#{JGc!}=iL1)kTWrmVi??N7zozNK#4gpcW(37BE0zv8fY|u(cs@EHA~+`voHSs`FtKB{xz@;YbmF<F3L^w&8ZC}S>?jIYK#r%4nHp8bj7iLO?PS6MP+b>k#7GuLg{*`k0E^M+nkEt3_UjKHR$0SL)XsiRY{b`MTFpI@EDoxM5K@=`%E(BJj1>V@3V>|bL@5rGie=cCRmGf>x$F{|MxzmP_QIu1OsQ2Bn(!u8g|b8vQmHT(l^2f73g!+qsY0;{G)fhT2#5eth&4ih1b{#jfJ#6CWK;wIT@F-OS|M%N$^yX4VTrI@Mw@Cc&B|y%jHrroU_=1XC9+P0MA9pPO~!jGa`vz8AFlH8A8U_`&Hw`&16o=@5j+OSDM3h-I(1)W?}`>QNT75ECL<7hcseHM!V2G2=J{|i33VTi&qNZD*gI8BDL^Q(LelN{O-kIAtw`a~t{G2wIuv!+9fS2iMI@zLKBmAy#&5Y>w}Md{2}%@o1N8wyifIIt(q(FUYs2>1d5h`Wy8h>Uhp6A*sGQx*sOyaz^Ru_bYy5O<&A5-rtC`8!>eo28n|n)u+GjH2zyEI2{HA@Ucb)jSnJxQ{Q<LiF_P#~M*6^}%)$=hoyP-4cn{(fpm%n!pA9yA)p}0hJFgzR=W2v!sh4a3(7L;7vOFqQkzfcQH-gk1gWliVyMb78NT}|FpZ~l$-KQ1ch@7y~ZzP74jVv-24zh=zVvc0#n1c-TdC+A~({HDm)kaIs3xq%#i6FKv7TiaZ2e7Y(9`@PJ0m;pTW5JL?ftbjy1peU*aiqb*TArd(dGBFHeBP15l$Vdz5V^JVtV}tsr96%jN<x0mUzCap`=c+gwtSYhiSY*6eC5#hdg|K4`SQyR41G26OD{DkutaJim5L^{!o-K=vS{5f8&gOc3lG}1{>-5Is<HF*)Qc^$+ugjV+8Oys-T%83vA)37Q=x~eEET)!E7fSWH;B|pQLaaqwPUMMDNTl@I7~ATV*xBkJz<p?G^zzO^D=oea=R_pBN?hyK2aC(XM2Tk0#AKPcFca4a1p)=7#8YyWRM>GLBEx36)fq7oc_=G!U;Ye5#Yzn1Lp7tQ4I7!1Y&a!~q9}^`2$4ZiC@zo>BXvw9Qpm-oZfa7<+`RCV3k(kDFhUB6IBv4jGh{2rPd45h*9|vj2FRwxHY!4@l`MD)(V@jUo!b)e1`*A^@VBAmgv5)%%_pE}uU~v0Gp`C1E;6W&)ggtgz?6iMF9-`rP*Or7cRQ3oqU75hn;?e$Y;LCqA{NrG3b?BR1Rqg(h8h$VO9PLmsI+(4sUi{p00Mv@0n=ar7#a`Br}B6#&axcF^zH+6qRLdt4@J~49g;#ogPdW80R;wNKn6w_fB@l(a1-OSzS`Zvq;dGKfZ2=C%ZM&fCh5l7s9S|RE{PAI5zqC3HtM3Kogt8m>I<(%x~PRduF!i-F%_!ayGm;sln%&q=o=Zuodb)5g${U*TThsDwV-pMy*XO4RqXT>P!b~4ytJto3|p)3SPO-4N8fbH@syd%osdPDH%N15+|~2uRhp$u$!3`DrllVq`Wr>F$Icr-)x|fBI$|Z=Fyvr$nnq>ZbL;S~zz{k@UN~zh2Irr-3uKC%KPlWS`8Dg`q;#XFz9K*f6)VVqRHG&@|DC;6PPzN=7UYQj2_#+6o2A;IFTtEg<X&x?-rwoOu?A^LWrU2kx!P!s0a%K6ogY39S@JY^UYn=i{C2fs`R<#Op@582A74du6}j0+Jfsb6L8xlvR>D_%=nspHfRA36&Anz4Br{J-L#H$U-TzQ=3$Rp@9y&fp=FB)AIcD27>DtGbh;R1kG7U|aU~0TAx6dHvz#jo`e?PyQA(P%|eze3QxeMMI%NA_GcRcpOq8(txQCk*Fr4*+#jlb94xPh_*+=!Lj3}|CqQF?<e;Mx%b92}PhG=~LGvJ}|`0GwWlRI6VPR@Ns?;=rDM-Cukjkf$NZ8Mfo%4w5rv1toJqou+b_Bp~dJkz&OXG4DJo%@9y>Ev01$Ldc7y2~g@pDdbxA|8HyZj`?DzO~PDS2^&JD6Xf+JO?9!Z9)%2z_T5`|OcHQbguCkVJk2$mGIV@Dg*3nnb`t?prd~s4Wi-+7G2aNwEa_pewX0EA^nQc4j=PT<6ull!oiA;0v*AjeQs^IMY%IZ4+CiRoj`iuisPc!!dzAHfXgb1+M#46k)3MtMqsAWx0FvlPO$7SCtl+^JQ%xw=8*n#;&&U<0r(0_~04u(<jdCrz@mkJb*D}>`VUw>IDs@y1K8IbOI1OTqY4iw~uItky0H=!cBi4&?p5<-F;N^n&#Q-nht3V<4Ekh&cUzpX0g;=ueY~EmkL}n@Ls{WpKrbIqC3SeF1;WpK3FjtL_sO+5Mi*>V3W08Y{GU4HY)i-A7o4W{R%Gaa3bH^!oU4gGl$xwvmI$2W^uYA%vWVD_q6NF%=6bz%rX1H<yM3vz{uNTUtrWqa(`cN(6{G<ZJ^6Y(z8PgY@e`Ow|*L`A~Fk@ya#ey*09-fyDKdb7#(eKi8zsZbD3fd+l`Pr2*6lV;mT<TVw$1l~)vx~Z;sE>&TL_8oaDTY%GU)B^@{<A~J-vRN~(-r5^e{{ZLkA|h;oh2AA)EAvVP$HP)_WKo`dajuxqINo4lcWfHWR{@q!?RyxF%KK{<o7U1PAsDxk{#MBW=Qg?a_;ea_SMi*H7$5YqFeb3w4T5?V~xJCZIMOVV#i#ZC|6bpbYZMaZn-4`nb&zNo&#>LHbr@+xVPG{-S)CQv9;nKR9Ln}{x7c4bW?l4cK&I{0<*w5b+ls0yrtW(JIx)Pj@;@s-2a*Amd?j%_Pe*Rv!JeS5p6>hG<L-_S<=LAb@%iaQ~-A?6@U`;J~n+5CP3`L@GmyLy9)sU?hX<-jFDQgHI=C@?Y`iQMr6af?iWf}6agOqnT!}-zBl!f7|)Po@~r@dA0B>Ogt_9-xF--oF@P2{ds2WR0`OSxv@hi2`4JIhq(p(zXOTR>_D!kIo)z14O!acbx`#pG$i+_M%5o{b|JwIZIKmC57(0=QeDg$ClK&C`MbOzFmO>RpB7b`K=#z+my6k{7e;ik|wgb@@hyY>TDJjSJ3Tq9%Ybt;;WvhJY9{Vsr={{wX*Y`u2<z@x+nd{n@t!UdmdD<%F%XO~jrEI)<*1S)r8ehd0;xng)a=9?&#IGwUSZ?_doln{A_TLm@iMTaOqhN3pf?9%!RD$Kvr}h7Ot;Kji1UK4kJS7q6)aVXadudP@R~(>V5Sh7J7_3l)#R0!W4~9L=RuU{5FnLY>F2rv6Uu!Snq`4sPwX+$81l}L9{5DR*X&uvA+_9WAVh0qTxYj3ZE0Jf$v?)6`{3EbL#ip6nk}$3w%B)EkE?B{KSy0#QQpY)#*vP!&XvPNWFB91DRJ{;<$;4|9K+8AM;25w!UCT8R0un^H^uGDCq0IgjN5$;xmV#gaBx6NP1__Fu;Xqk<2<s`IRG|_aZGU-+T)3%M61R~&E6R|br_m{dtX*<i3N}Wrb*!D`ueSYU-l@zdGhh^i`C(wBiSgtF6WV+g!R~p+5K80jJ~7VkwC8AWKEis^G!D7-`)5F+k|*(ws%fT3XA6wsXyBZ64$F5_=_}#@p<rAC^pod1_f68MGXqmJvj?E5?$cH@*dm>PBYOQUY>YshfnOfkHz-HXu{;`-wcq82(dE(4ccG)~%^QoLy{A%zTVP-{9jz8-A3lWS@YTe|+ZAJtdRi*c6{Dvv7t3V|wYuIjwf+Thr7jPAX6^gV66oBiIw|N|Zdb=bHa<hL{2nVrXjw%ZLt`qv9fn>}jV5-G3hceh8bE~R=HfL)v9n?vBN-YPBt(_&YJU9{2_-FfV&rE%Z6LCM?+u0m*?-0u|7y}0!{HFchYBwOw7X#tuML=wK0`~?&KJWN&svQB_FhAibX4TG<Nw<NInJ^SMd2B$3_798^J_de2t=}~fd|D=B9Ik3&L3yvZi`0SnM(PBGx!VA)aJ5FYnK)8c-}gqh+4-MICEYDM0GK}tx=QIb!MyxGc&q@V@uxvzNr<Rx^fXh@yx)J<-CADHy}Mx7~)I^`u?~u8ulj>4C4-6l#Qa5EN%?eLC{LBzcVNxgaAQRpk~C856tCH%}RRsnG_ejZyBWaY8h{|REp;l+RVRJkIj$28g0Rz6)W=%Zfq*dF>$G)3>5yVYeoXpE)@=q*B9;wDm4?Lk0S1sQi}jd6u8sSZBY%;9Ok_e-%x0w1Mp2bg#hk0#6A95-jESaFHo4|&d#HO+y5s(b*hODP^cTAaxBmYKh)1^>Vh)JfC7#-gAkddb%Di#QfN_A$~QySM1MFCoWiqk=9c$`L_9r^<n_lhbuSaC>Si39*+Psb47*nZUjUW|3>@gDyJN=zc>eg&>B>l$vfym)POjt-4-kp#hg<M2vcV**pGtpJfw(0$yD*b%PPnWG2mt+U0V)Pq4%yMdkKZS5F<>hBeSa>fQp^S}PI?AoVq-TEmb7%l@_F0K+(Gb8rtTX8=40TYL%8GwZX;nl|5yZLjQ~OF6ka_#2!aCON<`Du72pgqA{X-}QFjE&jYnT>?tDw_m)uzVjk2(4D;=^WevT24JE8v-nARGhOGX%=AU1&jb765vn;h$8NI5V}G)c15!=(|{BJIl7m(uS;4vY6~b+3SDG#268C9_B}Fr5Tj1Hn><OYCVQQO$-b_Nf^Tf4vEWhM^jdu`~RdCrDtQ3o0*Dky35_(U<nfwL~idx--?qGcz<f5OdS`ooIua`{$(_j^X#w)WYvGR)tBwZ?phR-({~duJ!6R`-&9<#zhv8Q>@nx><<@!3#qdy{cuQ6$39{2z1U$HB;kUw$81-VtgQ8>;y&R?<Kx1gBqjacdzs`xY-2vmzdR8NF4Btt<(?-}oPDLrDdEyAjWKJxLO#<xr{4wBeeC2(4IbHN43KiVUIcZ1)LbPuTJPI+GVg>AFh!^<?D;ML(qYQ6b`8(_J=OIF%BC_Is5ngwrQlViUhJPBgiaNk0qYxh{AYm+0a#amqWo~}_MOCxWfh@%_^~nx8XXSbVoE9^xaWXAuZa}hZ7x+Cw0}<2(jTs@^UVjQ)|qZrThQR*w{WnB9TZpb>PRw^Ph}<M!&Un$5#WR$@8|;5sG}f~nrhj9tySbQO8gf~oJ!>iA|=z@K$g-Jfn!ORr)DmRtu`Kt555{ZL|e4p`gjk9#cZNqzZ-h*2Gua03qm-8_#DjQfu(u(0)k4dd^lUFWuR+dC)SO1!D)kP+2VYX#W>&HLipj#Rfj;{`<t7Y5i<5o&0n(NcJWVVAoYRwE(*+LHiJoyalF!Dd)Wb75?3i|H0^7aH^V<yE0FhBw2EuT%HWU~vW>bn`dN-f-V@`ps4_AfBzb<fYi>II=}HO5F!*DpD{=OKHr8Y9XO4&=wL5)Iz<zd)VIo#D&ub^r=V=1?Qt<#jx>soY3)<NST>S7kU)Rd9AV2qsQUitu$MT>PrI5Kw_TbGC(D9d)qqaIm>*rM7H<#7okqywWTgK&K&ENZlek86uDkaF2$M9RPI)G^~e96=d_$|oi2cX7J66r9*r_9yS`9;v))F9leH$G=vS`zV(E;xC{v9!$D7Tp68zI4|8{eBi4Npv0jciz|QS?Hu8HNsghq|*Q8Wb{B3#mZD<&&Civ*%nyRRPGp;P@%Hci?PkDkz@uWFlo=uu?g`0F0wQ!qkInn-FoW`s#tUY_#48X#s<+TID#k>Sj}W*64(C~^T__3VSK9@eQ^Sz_jbjdaQa!I`DJ$**)Eo;xI2xO9tt6W_gbJeweeaD1RhL|X>^zGiID802;-|(vNRs$wa?D)Zv(7A%{ogn3wT5-RX7TkO8zZE$Gr|Mn|ia_OZZd&^l+qQ96?jbmp=$VGUa2~fF+XQDwcD$GepFcvWzr_;BZLdBgp{aod2iwNfBnV)PJn;<4Pfr<dt{q0SVW7IC3=PAiUq$Q~DiBoEO*}N}Rj{1CYe%RgeIrB3{xh)^ozZHoY8|A^i*nC@+e_5fiZ}J|Xr9B3Xg#Xd6>nsMS-{tJOjPTe}6{1+<nvT^r){u5}>+5WVbTf9{z$TArYrpE-w8BpgnT9&X~-3iu|yj_l6*sJ2w#eMB86*as5+PxJLjo2;R?R<CysuLZv!8;~flEE|2fDK<dzuP=o}AKAgGQYQ8^?KI|W8K)<_@{3on=>X=?*Mc<xN|Wu*tBW+^wC%JqI(7s#DS1LDpxgzIRPj6dt8IM)0~BGXh&Rb(l(@i%yFLVMhcI)S_&hONiWC$c4Fst6Uuv1y;L4)QBS?@;)WVnQwW>ycxAJZ%3?@3fhCX%RQwc;vOr9SI=0voe^c{R4fHBC`BMv{InSl9_{W%kp{T-Fm7qD;5m|0t3m<H$)h%0At)B*nG)o@_pu3iwGV~=H#y?}FI%9)37MCPO+kVpmZ!!xXmlGoY<d0=?92TikFZklZ=WwmTn4|PcZTz0mb=H}fwSgJQ&*YiK?ZR<f^x9OKNK>WzbRv*CbnTJ3PMUQ;p0UfPT#NU}wVESO*BWFe|z3L*)E^6=U?5~6`OVa^AA5)dBFj)$umosv)>knHp*=<^Yjw;|oN(rl8bmGRmyb&Dp&lwm{;}}E#+*lH#2!7ILRn=##)2W?yk{wQ0F52dg#vTAR7DtBi1jAJB*3_H1AAX5zYj8vR5i&CKKO6u<qdwu>LCUBY8Ow(e`ic_;GYB2kxwaHiN1ai%^gYvjN!(8Cew~~y%bVTw3)g$I6AMw}>mohXYE)Lc0F<BGwxR_rsVRj6Z5Gp)mqfxDJsm6crj$NUa&AJKXBq;OtWIY~0?sNu4>#z;0ZKWb9QD*b-|0*=X-uicJ)`VJ!P{~3SLQb}7FMR0<2?c-jTUa_HIAN10h_c#9IaL$e@a=zAk+{c;>uXQ1RS#S9ygh`WlI-d`crs81Ntm7JQZ4+1^?nkxHf=9I^vZq%WM(bDwu|_yz)ZgKL{Aa)~1)Shu1;x)9IP1q(WiN=`MoYTLTmBVQD;)vrL(1oe68+52j=7bhPU@s9z%9NJV8MNoYPDSPawZ#p`aT-Ao8CxqiJ$E~5ldDBx9$Ol+VCE;IyzP{^3x*~|e~AzeGeZ2MzT*S{<{+bY9^C@+kwfr&Y0$Xdx#S?1Z9;(6s7O{oSLJeo7qI5a{=AQiWgYhJX$npW6Hh(fn*`6!vF)BtjPT|l^+xMo}!<rf8}e$&34x6=5e|I&ZS5bUt!OG`XG7;<Us=R)$&KGG0~ZG5PSfhXsqO_kyW&J^wKH-3^HiAqX6eOy3=<|%@$j;xCTkg)$XR@r|y{04gvUT;7$AqhgS6ej?41F|i$Z7GNg^~%tjl9l$bYlwd1)L$T!vVXY&avXN?L#I!(;=E9PSO-xt=CL3uM|Fo~n8lpJHi1aIBK=b@aK3y6{oB-3mG3Ur1B}G<fV%bbkQeV76j5jCr|1x(&5s6<hDB&pi*eMU0g`yZcaCw{wMHqio}KG6OAkG3%<6AlTVztZzhAE?9<30T3K%FhP<e*L%XC}R4~qwTmezG^ELz4fHkcX%Q6I-NZa2v4z5wATx+LwKJvf!@%NZf$hP-v=df?U^1#1YifXbUvrcf*bAfbyR5Ueyik*nD{u4-4Kwwm<-mk9=Vo$5Oak=qA?pdgBcnUc?M7+7y*;2-X?Jbd4~YZpyKW}>ms8ffn)?U$DxjKTM5`S<QG<yJ2Fhlgr7g+_B}4yNKHNMWY!v#gU9LTj0=BPBOv9vX78Lt`b6(q)(Cc9cDxwMwX*O1f4YxXj}$P&{zrlbE_4cf#2lS!47s-LW>FG_F5G0caY?8J+{HZNyEdI_^RT#wO<eR%U0&G#HYGhHXI;wF{h6r?=OUnAszVeNu8lcecb%dhBgN%-eeuC<eg7T%s(?Y7XWH_pd%#&c%C8bWFgXv?Ctm_Tcm*@NzBiy$oNo&NOJT#pDnRgrizIuvFV7S7o84r5pNRTKe&hPti0|Zk5IFK%OPv`0&+oae37Y)Op(*&5|bTu_r$;IeP01=EIFP)ZExR!Iz*9U`l>)sA{KcJ{GkCct0bU=CN#_8k@Q|pltpvSSCjgM_m1L*+PITtBe-EPFG3V!M1cU`JBCIS6^X^hIp8M#_j!X_Ny?FC?w8Z)bDC+?$L*tP+zqpS5oBP6evn)RC6OhMngAOCXqxThsjHqkm7bYlWKp2-5BRzFeI+{;~V3Tq`rVhMt`n3y0j1lchi&m*5Lq))WA`*r#i3JikPT1Tqmm=*_|QI@^6Q%otrIStwtlodhp-}@o@A@o*uQFlX%0l-w;X@JuDTWkMN4j`b6@&{vEn@o+OZB(TSccf3Clv1q1WvEFsWt`Hbt(xmQ{BY||r;zhHe4^m@^hiZ^r->&7-Y1?mzKH%cg;<G+R<M>ESc#{*Q|JH^(cGb;Em%VZq#F}rbQG};qes{5F&sL)6{v5Si=zC_^_1CXSxVWv{Hk5jR6np|}UdJ0d4Iu{#<zac&BjvEblY&QO<t=JuhM|PCXJt$s0$O!-gU9^K~(w}X6dR~b?ABu|%uT`hYd;V+LwoHXfkv4w7IU~MT>|yns6amZYBap=!h*9syMb;(_)(Gk}9<`NR?m*h@T2Ym2XaW|2#C#=mCFP1o_7oQgkjRSl`X$y%+Y(Tf<_hK8WQBZZvh;vcmQQU6pc)>TUf;%lazKMFO2G9=_(%+O-4{^o_aG+_=5{Fyf*_SbVa^0NV{AAWRM}YTvgfl|m^aByBREyAG(&q_c2k};p2P6%KTs0TU&Pr&Jt^$0A~qn7o=1H=L}Im`>vJ%JR&`#)3)<<cVYN=)R;6n(3OXDP$3vI5#l#4WTby!G^l_DC6yGjrZUDU^t@eyrRHPQ@tB_LfbIOb8jwSSsFrm3m2$0KE7;OpRkdSZAO68M?w)x3_St$^-#dQM8&~J4{iR~4_8mUD<SaCwSItq5^>vpN(PmNRt;2X1ia71_;*{B1lFvo0A!<Pv_DYo{qcjAJO40e~cWY-$9PLv7qI@YEKP;=@5+#pn2$K9Qnz4XVSGjfNa6XdRb$^aXX;msqXVb4`a@ijz+*vbUZHa^g0%Dx35d+=*Zp)pvJ#3#wTerJ(*DOfK0E}Qlpl?l}#5D@8?We%%PUy*pmEeefs<KG7{ri^!FhLI=BHLL$vRTur+;fP&t5(1?F(bbxT=tQ&4hfV&2dmPB353qqwlsreW=y66>$=*zN06K1)7=AOcVuQ6LcD@)&Yke;^;=}2y{xApX%u3h+)5zv0w*-;4jC`E#m#orYc0M*a9dx|*DYCICRXNndbi~DvYA;`e5XJr22W0|OCi26K;{ASLv^^M!7qOijf?=xF(H62Gg^Gj$8o!6u{sUs4=7Qo|?bIZ8jjqH|zUdG%8|wV@_^0492&6Fl`7HX}j35B)%mQRy48wltY;p++Vxv0&NYn;c;&%!!=!|Nut$kH?3MMe&^gz_#Smb_APfC_}b&_>%kePE2GBbo%QJ#Z@+wqu>(Lt_4ua}F2SFbr@Hr%>o7}wI#0b%%oS9~$K41>-!?)+0DaW*UuIsb1Ak{@ymT<n-#(09-3Z!lB}K7Fbp5C}!ft_MvM(Lh~V-_R1lN>pf<U2rJT_(Gx*c8wXdsNlOo1D*fbDpEiRwA4Fm6)*@_#x<o9@H%4}Pieo7<@M?gW0sCeAP@jL-^^jVCHa3j?a&J<5aCS_Fu9`N5_jNKiE4q4)5)7g?)dT=Mt-qJ`JwSV713QP1-)7jtcsT|?B@}-04I=yop5!21|&tJq!v?v7VbFUkB0-xNlLXX4Jd3)>(a~VWwEu?j%196HzhNtzK;qxTMh60@6q>2#qhL9HIM${^Fea%`KK831%fGBW`lxK1D)3Pi*DDYP_8<!h${T4SOI}OvIe^{YF|%Thv)LqR9OMaoZ8Np0r(0Eo!cNgTl$IpO0Ww@p<o}*i%Bi~vTN!IFFgE#yaf@05UFHz8JzJG!A5&?OvIr-6p|>gt^#kO?M6<&r5SY?+b;yj_V5MRQn2IY?^RfErh@{VBmyc<3&6|WVqdsHgSMj4WMH;zb;J>rK;!t+^mU7c@2gahe*vdS{xND@UvLZxN!#y>U<8j@V&dqCJzJm|51wv7Q8*-5fOu3>zg&mES@6BlS`>dJCIP1{I}))Wbs`H^#k0505FY`zQIH-bL1gb`+`ZFgc{6Zzov(ucch1T}Rv>g!d7!FRn?<gur}i~80@d&>QR36<OG`rfLXa_7K*o%jnMHs@Ss;v=lr`saw4C`z5@7KSO3M#Ui?b*HnYMJOWG%bcFPr|5e42giXm2-MlU9-i@s}5k6#3b3!o_%T)$?G*uh`61w!igg{36|zF?^fw!p80}!k629F-sylT)g;?cj@PYMzl{f>WnyN7AOJIStAy}0v6#)ZVg@rak%A|TR{P^?L%FGU6CZNd<kg%KUY9?5cWVlROD3ssVa2o8l;&ku(SW5(-jJP8ooz74|pnf^jrwpe#}&?s$u=NPr)_12lgp@Yti4pmN}#V&Dbme&bmh_Y6LP1P-YucMVM5wR2~D;y&fR}gIy4gf0O2{l9?@i83eL5`Yv9Y#5sjiP|As<o*UiOZsx0`t1IX#@}&WyqM@r_dH9ioGm}K6q?W$j7*CjBKXaYYdRm6jor1Oe{PgCVtZr2sK@XdqEo&h}_pCqM1%z>XjIqLOtkx8246M6sqf7nxN#tXG-Jrxx?UMya@XiIZ&G>rayTx+KQ)%}UJb#8b|GuVu!1gVC?H{E$>-Ep9kP4~-W=fNGtI=ov+bo~^ExMPZE$CwGT928sUIEr{pnr=qe$^xKr!9p8&moGMrRSiY^?B?>8#DM<Y#6nYz8%Z+s;!TJrjTYSoz>UJ`T+O5YS5Cpi|g`p-roZHc*k+9tr36zZiSB8hdTi6vo&jmaq@i0HETRu007nvlz&3dD7+y9y}3e`Zn%#ZrcagC%OpH%4e!NCzQm<hfY=)KF^j&nY%*|%Rx*ohRa~?R`b)@k9&m1Gz3^uZ{SVNp|EY`;5+FOS{x6HBt<QR~3xMoQ{}NgQ-$JY6{tc}X6dxRP$elg&$92FYF{Ee7uoDjmwKtKR))#+e#@IbD4A>wRTA}xbIJqg`?@!z=_nM908K$6om$yXG9uW{<^M^b(9_7XEUI_Q`zH#R@<%P_h`7Ze(wfE5qoc+fP<(97c>|PIjnoo?Rw*jG`G>nvIs-ODQxVE8?`z>-kT!puW$|5DuHd#jN1(9=_CL$O5Xm|d**9^WO_a>T=aV>6HRu-*<vKSaRq_=r~cuQgg<Q`3W&3BLuLzxMLkw+A7Rt4Kaf8X&j)DYa+s9XjhRkme#T}$&&k4<x{G%a1+G$bB8$SDR1(ecFcBq|e_bLTGQ=;}0zp-KxN0F6pNvE&RF+5qb(t5so&ku=m5{PN($*8iS{3{74aL^Vgc-#R7YL}@oHE@fNYGu{{zD0We0<y5Z8jY*=m^#8U>2NAI01~i{f0f!vv-`oKM(|l5QyNT$`qLZJ7%UwL;wqENGSsRnPGIL9d4+p_8DQ$Z^6`sYX*&8<!ZCd>7O)oMQD|hi;nj^II&!(N^&sh+LV>=<GSuXeI^Fd1>;a5y~oZK6=Vph|>yyJ^a9j`$!;!LgBj#wKa;#@9-D7UqBAMAP$*GE=~Ix<;O;&$tWql7U>Nd8!LLRY}xeySree*;yE;&~RymLDSPTTpe5e^4L(!-a$BLCVy=>*5a~iO}dNDTCk@)3G=6CwQW=Bu$jpX6G9LBwt%aFW@4+Yi8auq3@H9zS-G*d~&~6y{ijpmM6Vk^%bo$8c9U=dEF~zOx0@=ZVeo>^Iv(IJi8(-A$@5IIWr%!NWvy=blSSp^5jj3qu9hV9|A@|O{TFQ+!cnvSuK%={`!{wTx9!FZMZ~upK3-Hm1?5`PD*(knaeqNAn6;e3|K2qOoksjKJ8;It@Gh4?+${0d{N{e!Z<OFJuIyunEYc5$6^U4L_L>!woj-;5QWA>#j%7rEuGVpIW$D-n{cYJ<}YmBEO>1auKLqvOcRN1T)lF3!W0!q`BG<PWN>Xr$k>xNZWE5#;4)5FQ=y<kZ!l*f5Iv2(CMtn%0LwWM?nk08-F}!jSe|b=#IcF(2hp{VZ#gwy{n|O8Y`OD$(QyJFvx2(tpkgf)I6kMM=~<YOpFgN4C0IWOdQjH8d11a+UVvN9Xi&)pY}vhRH!i?@)9u|M8YnwPPmzE(RQ;n{DeMdFYabjBI|aLzkHS0sCM}V=(QbZ~Ck`YvBN<xNtJIeh0$*&xuRd9h2Hn>C%-ifdNaR(&=h><J>5ou=PD|#ZmZdadcEH=svGUo<G<avE^X}E~Y<ck~G0J8_G39Zuj$S6vb4fpz80!+~zazUgc#)}D6{|Efi>|%u{zJ8r+(+M1(hzv^>lm*zyx1bwiIkyHOq?`CC=VkK{B@>Uo-n1F=B$HMXd-K*lj~MB%mqQrJ>r!TPVAGDysUd34d%S-$A`?|$Mk336f?)fg~Rk7@7iS9G3LA1SoR+h*5jKtK+)g7!x2$EmlxGT+7^fdnQCv5BkYQfFH%Tv-%npZEYsTrEI(_OlLAU+zuw3aD3A5Ig6aA7w+Y{xf-s46lGn4|Tw~H&2N$c%WllkbuF^#keP$H*6$x1)4y_U?^#G8NPsHMzS#935P>P!M(vhuD#|Dj)>>BxniPd`|?_Fo-+!NzN=hCz`!MsY*^jLD*;wc7FrMP2JIZWMGG_kg$0)d;yru`e#*0UkZSg6$VDw(!k$P(lgk+X1mYbvRzG?_W}d|y^Vg7;@9QP>l-FAkt{FU!Qt&}KOJF0+=K{ieLG*l|bIl!5Vy&Fun5Fo?QZG&@eIs#Ta*gl>XxI+R^mcyYpI8|Tt0F-iFva(4uRL+utT05RIYOk(N-`o1ei|M|}_m3}hSU46~$weCa4)RWGRA1KaCjRTj|gLm+N>g%4dlao_lFEYx>JYCT>DLymC3L*c6adkii6mIdMh4Z;Wg?a5?)-&PdOQcfVu40Hya~b5+nH`!0T^~Cg?Z_<vN@u7SHN&`%UPcYaj#*PEHI>MoX~g?EDOsqeu5=61Ju^=;4nxHhnn^bo^fDB|>G$tsCs|N1(D6TT8hcYe($`84r=xA>pT{QL1Y4j-Zw84)r5NYVj3;X~2U-EZAT`0FKDi><@s17<r~|F&=p=O!;mQz4)1zZ|`)Pq+Uxn%uKaT$Ha{|w0cZ?_cf;|;CSw@8CMF^^Dxa>5kqkTp|wkDZ6vyBBx9Z{cWK8Jw7OkivC*;fpp`iMb?1r?-;G2bXNL{;+)m)664@w1H6GkffH0Jp?1__j6B#_<G%2QLYC{?W|{R~(BjL6dbk=5Lqa3KPm#$O1D_12@pgsVM`z==46*8YgL=|7hRO-5aIqJj>OM*v_7dP|W4oUcvIVE?bX|lN$lnr|mSb&jODdlUMI)Ka;vT79Ak{@F%g$V>vo-bWBJU%ya6{3bnL=5=xPZ!Q9Xt0t(?IrFKhwoog!hjFJy*`Wto|*d%0bt3+<D-8nUR23<>S==i*l$VY8o!tP|Q)(`q=&J`Ou9SS|3HGknBZv`S(HR(Rhnsk-b0JVg(8VD(h7eO--Aw)TFJ-J@1Lhnj_tG(Is5xk*Gx6!lbCny%VS5tXi-6$$ItyrH0D8sTi#B3nhesD_^)hteyno-E0uxjTAA*865`OjqDkgpbaUF|~-Ss^7q>Yot$%77W#mF@;o2h`}JctYoh<2iuJz+636922F#BK#nOMQnYgO9<dF<LzeJ-zd%o9Tqkd|DrnXhHicE2Qv~8)h#Bq5cE%>LkVhEKoVOculUHRes@Q=KYE!6N1NDgqqXF*`aHx{6mC~Jc+fFl`rfa%HC=!)%n@v^MU;pm3^P6>k9lSb7GB8}04w}`(_eX5%q7V3WpC8sK8GkoB-~Y_1ji<|AYCLQjU$R%m;0BN|Lj#P(BirgTrn$VHgLsmYu+FIOXl~Ke^vMWfq%+sv@{i@0XO4#>AfNEoQpypT8Niy`;TQI4d^^sNh~=dr~Y8l&Rf)3-p9bErZvdC|1LhXY#hNDEdUD0f#?GDywbAdO0Y2ZKwavc+A}4i6D=F|hZqs)8l0+xQ*z^mZ$ey#bzk8tdiusvARW-at$lqOCe)`V2$&qubR29p2=4x#dCO471PvJQXU}U5qRck_%-Z+>%O^9xlrjv*4(Ex8R*N)ijB2I9ZYoKbygRPYU}H`$295hPV>o|*mx+t{!Cz_z18af|n~cqz2<%S;iXQbeN5F1|stv$^0w~%rJOK!l*V1MTNhFRvAiu4#H4W1lQ)_D@#9hoV^D$hma<Q|2fi(cjRtl}`osr%$5fbhZNrE5<4kn>oB?CGGLIW{6q%Xee{vv%6MyvkSGTI5}M+@W2rk(iT`vY0a4nI<rg$HDcJJdn+A$^q9w|z&2k!l&KH;A8+y0qfNlH&utfY@6DBlDi6WU*AhpP=Gc98RMcOnVz|qvYsM7^Tod%gYIA@Z^7}P-<fso=_(9qVeHtJfQ?9Q-7E>(y#sXF^Hp2+LLm;uFL*}Da_}6waF1SzvYHRK)U43xfx24#Beax<eajnbS1B{RZ+!YSRx(;>QwM}NW9c=WUd`U&gFB$$m|n%bZ~-JhQ!FAo|07YIlMcc;Hp04V#xYPR%Kb`LLag`6bWfusPcHrSAFP458ZE?h=-&4>y|!-DwSfi_Hz1kdc7dEk~+Pld+kXb%2{EJHeUAM?M2_eUUPnxvrc+NXkm=AMlV64Pa5BT^-3>v%19kX`|_gD=d2JbrPu25!Z2ZYCKGPfY95D~B8V|c_udJAP?O0^HWSVR-!U$jE{1~L-VHNp@8W()Tsvn`l%7*s*rkx(2@F5MW~MMwl8T__VajcsWl@pmyA_2F#=8h%B@T{uIi}x$8}%Dn3Kvi&3V?80S2-Oj^;d<G#_qUIgfX-ry&~5DB!lRdH34-$B)Gr;qxm|ths4R|mfq5`(k+%&rCfv`x<xg$^yR8YQ!D8@EFh~L&?uj=J3M_OolfNGX!1oOQIn!cV?)uU`@c5rw;)Qs6S>)5UQs6BzhQM3Efa_M^ybs@FCYn#r?sKe(JHCDoBPp#!rbe@h&MxBWGp63NdSEyRGMHs)-Abwu=~NViVkRSK_L&0X8#9dFh90*`Zjijz+YXJv`)}7K{${v8#%I>8zh^FiJl%0Uk(a9nPdRD6r|k=<N~^Hg1L~;Qz=FoFeQ8nGB3&k5IX#b^9ZC@^oTo@4j%*qhL=YmF6p4=!~Aw^yuO>sn^>FCgqzS9aWhji>1{@>F@j7!8bdCc092@H`etY?)97Pr!fj82_rvuR`YK=b8B+V*G??oJ<#YUJ>BMLMf9&YeFPBdF86jj+W#~oPZ0L>+9eSAafks?1!cOkwPCT6RV~D+SBZiP#IH8>EMjchODhvigd(z$&rn^Xruc2+YhOaaj1fCUU(pVXFAtIt^b*+)6s;tqb(o~ouVI~OFKZkHLu3|@mkl}Z$IaZt-HS}v}*Ff*6<DvYKdmLW{qw2q6q`9M!29bQvR#FiS)kqbZEf$MNQ;90HM1(1KAwpHqBOFddkt#i^w5T$XMj8num~;eb)R%;@NNlJR-#3Rkias1fqD$QyF=$<kPWEQou42n!Q>eyJjC59wy-+L32Wd&>mf{6ns6eDEBFW8-Y$7V`Phw;;B9Vwi@S3K}85!O=%H3zVb+ZoazUQn1>VQDalQmPFDWmarT-Xr{*TPe3%k5a~!<+;Jq9i6EmQ|F?Q)XG?&iiwkF^6$RRAy!KtBkT7e=;=ax*2}pj1Ls4aGeEBLnR?$aY#s5q~<0l3{K)*M*94p!;BkuInDJ)007uj5o&Je=GO%=D000^I<xw|%M$9Nkw_QU7t)2(FcrpFW3Dj{hgBEEY=H&W+JLd3xr!-^!{V@5^wJa41!I<Q!A4af2S=#G+Tcb`)6(+1j7by}6BAU0;f6vXuCD9A97ilzq|viPoZ@2GRBbg6$K_e7yrP}bFFPl!AIR=Ap|n*7uZT%~aaBi?M!lixTr8$;)hWT(nUUhbB~3i2Fg$>dGmfRzp&Z-mQ4HnZ@Gr%Ko_Nq09<;Ze%F;~HP36s0rGfLU-rR0@WjKGcJ`DVIG#UyjEEoGXU(c_#C2jJe^F4%R?uX>cl8MN?MJ=59IFhIF9;heIsJ}TH>==mQz+jp~jKy?q%BS&iMy@kpDZ?Z7bnh%<j03w(a~jPYaqVW_>xlkX@}4Z}RUv)CU|Hztgz_zQ?<wPb-x2aIA3{uSoH$1Lmdi`J<+QS7gx#N8OCv*uiaV2`RF*iIq8r0>EeBz{UL@p7mz4b=P@PntRGu$$$snJaT-u)REp178a5*1R`yQRnRq*9op}rGiZsI9<K7>garJb^WPA0^J7ww<clhOJ8?m^i$|1YXUfi4y)ky0;EPxsl8DPHjmUmZE)@o<F_)G)sLvtS7-9(#0#0TP#%W!Y^E27@RfZe=gaFfVh!Jj!a$yh|<PdQ6hWw*kTuWnmtq84QE}+>*qh+~|&g!3psN65SJDd^&2CSQt`FdmkzT#xmz)&C?l%WgzPeM#;yNkyT(*HjX57H{)zjP)tm;dpB(K2I@itD5J7>^#=wgmzjgnnS?7c`PqwbJ1$w4Wm#6DV6_OZC25`OI*ut!dxyr9#UV`OhB$8FSiIBHtw3E)m5|^7!bAlL5g;a9=n4}{x*|L^%V*il*ZgO0Od8E*7}-KWlO$O*qOcPev!p$#W3-I#R;OKV`%Jn<lUelX_|`v0Ni*%#NfpPMy7B-~fdkhW8C9f;Tyai%sXJ)u7eH%5Z~kvqP;9M*E*!13SuIp%Xstm=(1$TjJV1b`^!uf#;9aOoIZX1K-;2T30fXUHLCT8Ozv|$83*V&<$)IH*y|zPW_U@0jT%U^=ymNCq3sTktHEEa%Js7|QqTLS&25C6MJaTtbQ4XVOG%>+X0`;r3hZlkoXrRG0C55rRU;Oi_q%4*m-*Lvz=yFc9(y4ix%PsKHL-Ib21zy8&#9U3IKa2{usH~{>D8KVG^z*MLkOKeX(y3D<+xQSItt@T5>_7ZJ#chSK<EdK@d2+2T<wgHNR_0|V{d8h$jeR+c5E0Ur@o9yyLY~vwNrkA;H8vnBU%4pKam3JopsWtEC@&*sykw=<*V%vdj1-8bQUi-VVP2=hn(1kp!n0slXs0T`DyV=&f<({8>xtt8$~4TDW-MzN`{x}Vv}u1jFr@Dw4g{~nUWwx=9jKlvh8DuhBJ9{Pga9L*^>P<$u%kiHq5=aj!hag)qtE?<q@>_+H}|vI+)&d9T@BCFm^mC4TU1bV#;3?8Ot_Fn`l<cpDX}0qm!wC$l9Gdn=Ifv%`f5y1y#mt|SS(Z^*C2O66<f>}NsjJ@+mmf%p<C*Bc(P=wkGAMZA}OZX(V^yhGft=Efiy&7IowZcOkm&)ot0iEtH?SaE|75GaZ8sA|Hwtn97m)Q-H=F`Cu20qJQ{kW;XTeG%RCj8E8=t|!y=71Ey7%qs4{ZbpTmfBxosnICC(SU|Dh_Zc~JAz?k#<IgfPBTTrenTG!zAQ!uyy!Fd)`U>tN!5f&&Y0!pswe(IpRtOb;@x0~La_;d{5IHxfd*D%aCo>f4*{sY{^`iM<%)g74ptkJF76kanp{FuLS%`=fP-0tYCfJ?&vps6kwb6!1zmY?xPHXcQRue)va5U5kp!y-Wc+>b85|ZOr_d$E7F;AgqE*#ic(V7592D3d1n$W>BbP=&(SenN(1~kc$fPdqLqlX~GK(|74N~)1X_r9``<vr}31~RTNVZ7asRoKq@dk?;`@k0|_cas8uafWf>#@8HV>PD((Xb2u+E=FtPAA!WSv*)7>BUVws60AlCxrUWd<Z83*W4DS6z=gvM)5tlYp)DQz@B$A`)VL6N|B>3uqt&~bVo$_aRl75ESszyS%E?hn#73S1Qd8~nT)BB8}e70?T~fPdV;0}}uT0A(WPdk99b0Y=6GG{AL)Rw2Ti(CPsy&>$TFEwrat4^}M%AS$*+AZJ4wyI|XlqX}I4SPn3N!t}C5AW^$P0Dz`JX&h(>WP;ponIU=};#0N+6(mtZP>=Wr84*FDmDzpaiii;tN~uibB%)F+M3q$l7b^HQDG(48S&5W~NlWp;T8;^vTn|)Um0CC@g#PwjKm9tGAR#oReLA7_>Y(TnUecXH7-Ni=ya;V*qO}+F{y6K`=?^n#Fshv&A?=ck^X=OQ2bBpWoztm=l)~%A>QY`Z+WYmI_2H!Vax3kWutGYY#^`rmFI_@vy<RD4j8evURrh#Z(8B2TEu4_n`Oq)?;$8YvI_+2Jk-p3N@-K%jDTI*DOXGjmYG-`E>Q!fKT5YA1KD_D$YsQ707gzn%%l(3H=d5v7E2s6Bby_>&!&$AQ6}q(zxro$hrB}^N9-1u?FpvURBCr9*Tr$1E&nZG4np*gds%o?jkiJfX-I{B0bS&9XT<U*+KOSak%rS#O|MIk2i_qzGn0o3uOmA{f(i*g&XK<x@!*QqX2o`O@jcIVS$@AHaDD2WODngg;McrE8Cvauj8_kkVkfEHU6L@q!x5J%IiDh357P=pixX*1%1dP%=H$0F|r<JTn+u-{;6}(ZSYaIw=>aWtMWZ0Q08UP3YKm(&d02mw+NaXQoI2cNzEYCDQG{Q&|iVr2kSRo=yF%iW=jzHrGGcy1KBN#{$0H95!qCpvAaOw%}ICQ8<_O%5IkR=jvV$HwMNq+vh-)yll+>4Vu)Pld~7ZNkhkw!bN-%xqif)Vwy4xz<OxOUz`%E4HK7!YiJx6&@cr<{C3g9V1V8Vi^niIrVLxij<(dsAvF?@O~h8)zi&<$lR+Bd}lViBhxpJ)f2^B2azFR$x*v$4GA0u_=?`S}BD57w^g96XNeEpnA*uKee)Y>(!9hJyNq#%CqAlxm%xI+$vv>hS|@q^;C0Q3jiY>|9V?$ubcZQeqs!nSzs(s{Oi`dItk7eCTBgJ!R1%IESa$3yVEgx@6+QIU<7|Nq4~sB8<ttu@CADi;@zjdxa=+iFE7?ukCWG-<wtQB#9X%E{+n{vAbmycU3iH^2p(ABK#?vh8R<!?fa_mOcqB3LbCaJ0K?BF=$k}3o;;{ym_dOVZWo$W%N`*O)IL-*U#_m9T{Lf*fE-P4H<xjf>-uth5B}ECaf~3j@W^r-!t)S)=KRF2}4!FL&0?)4Ln(TZhnH}$^=nu5y-_TuWD~%n_V~)}M!iBknSqk|iN_Sd<uOtK9b8LyYKfAL>A{fJi{7KBGEU5_zC&t4<ys)5ecp368Pl8IvAA&0#!n<{0H^?jX>-g_6hciYEW`;K1OxOYs{iv7NiR?iLIdEEOo1PK<GP;iR+pFX3d)ab<XHzxi#A|e*t-v}Lu=2$hNkdIbyg%Fg9W~D%=D;LVY-4xe_thB&Lp-Arl4U4ZdoL#BqDYq}L^R^KYaoMZy8~_hWi|m5*}?1a8;5*Gf+Wk%QKDn&TjcC#BY48%JND}^-jYWu%|7>@=Gat1&dlbe2vxN!#OZWW9`kUY)%f?*zP6zNWNOEpG3x11noUJy>fsX%i8qmf>ZtR<(>fVN&nUSDDUq6Dm^PoQP&BO+j?7|G$u8$4Jvj8=p5Q^V1oQZ1LRmu=9C$J#4gFss<s!t6aDtK%Ih^9-G=3H7iC$-p(CaNO(sMc(@huvQd(3zlCX{hkJe95<@Tjvz#8Hc{D#=Akv$t*T=2I?xO1HGuUF@I`#4Ay#RH8hx#oP>n{3y>vn521uc&{AD6r2dVR^?!a@Vj302%`H9c=gg`$s?e*8-5O}X`{e33CqzB)3A}SioF>5h>+hU@UrWiCB8j@`ku@aZSgQGfq)5lvqPL<MFEV6<Dw3Tqa3L+YnZq!6~+(5@*dcQm7g#SIXQ4IH#Nd=N*zH<JS@s;rJ;bNG5l%0znv|+MIf<_1p<dyCM$ziHU=`|GRD8oTk#o`6g{Rlu1VZP7@T)u02IVah?95&$rU3DoO8KD(OuSF0so43>`WV9C9%Rf$N+p<)Kh#wetQ(lzmfxK%bG5d1rP9#gtSME=Z`!hZhllB9>BB)x6<HDX703!kPCwGC*t<WA~fu2zBqEzQ!4ZuSqgHJ?7_LkfhODR6}+&)9@*$EiSE|MLYs@R-TY39^HbRGQUw`%GBp71n+-%n{;m)VCB+&TIcv*{?Sl<lPEaD95cmP5ub6awy@C0#Wz$0oEZCa^YFz8Ic8#q(SeW}y6aNoIgfplQ!K13=g@Qe)mO@a3zK33`2cMcjYB7(=Rf8N^fR3R^mxZV&=p=m=z#HRn7;RV1Ni-V32hjEjc~(WjzKa7_G&8wpqUi_SWMN#?*Z0lbwjv_lRlcH`XtqX>8P<a!RnWlH=WT%E%E(7z6ZyftehP70o9gZ4B-sycA5u=zaC?xPCT|+L7smf!6=`j%wVqCnMc0mBm|N&*LC^@IdQ5OKd~$9@kZXuv=mBz(Hy!`2z(<mkn?up#2c6WGAc{Or78rOFp57|?EO0J6Vw3*J|HeF_CX^BBRA?iSzS8N9bA_m^?r0nH$Q}t>RflrZcb51j;YWCUOLVsEO{HKRG_`Mwf}N;TtgT*7gAE!@22&}_NX(C&LJ$?r{H4%KR?X0EcnY=SaHgF7@<UicPv<3uGO<Ar(P6}7+o^>l$-h?B16b|3>{a*hD)JkE@^DmL&shupI{l!v^ABt^0L<6t6(N8EKsR=q)Qt63HrT+|lC98o6>RlU19yLYG=BS5e~cfX;<dAtR4T9lx0t?%MuvO4ptZ(uqS13W4AXCeN-i?kv5ytVq1MApISD_4N<ZU=$0-fF1*W-;vvfeP@eG_l1!}(8cE#gRn8s9eoao1;i}4`X)@P`lm-V&fg*6M^+9EC+@<?!JZfS$S%u7v<9jCa~NhYn{vGMi8{cYm{m|;l(rP#Zg*dL}0>+~?IatdcrTXrZF7vYh;+ZaNgr9V~2qE`x}EQCt{p1kGU?pGX@7-Q?L=?fNiQmK_F=7^$uPQ}%Cs1BZSF!tFxy;CLML^iDF=4u^g#n1f>%I@B`Gh=odiN`trFC;!mMf43poJ^<J&XC@~O{BpcRG35QEZJL{k$kc-eL}k@Ug2>#)8Ull3oIO;9s$tbi)lQ#!K}BwkPH(YrA(Ho`nrfg^Syh|Ckx-dfLL$X#TG&Ig6QTvUHE3R<>=Om=#%4Aj-f|om`LhHvEOQ8=0Lb6(NrlHmURknuFH*awA&G^J}NF+Gra0*PBhfNm=|Rw@&m%~7(192y4eejC7fuEw9TnhiT@9DQyTe36~~s5k1Y2RNt#7e>yl+UY^BPEHhJPnVL#WY@;!6pD~1)2KjVT<us9l8nM6SN{0Yu*g?6V0yz*);>*mG=g@pGB+VEJc?l~h8)08|iN-0hL6B9A+l*Na%kyazk91Il9Z`~^O%<or0drQ@F^$efDyL(PAX;qN4-y!*L>zuoPCn(?6uE7waZ{iiCN3MEhP8?gd7!idi!e{Q+=Q*W21lKVZu>_+8ttCx0!$U06wdE*BU5}8lVwVh+i0Z8(cV|TeOi&Bej|5fQ+HZgAG0a7N2V;8;ux~91sjlH%!7Wb=EsnJ@C6_jlTKRIIfUBmON5VuN=HmHD<CEA@5YC)!|A%FN`2X#1u_PiV-jq2bVjVcwR7#Eeb3(<;*sgFeH0YMZ=p;6~T61tsMXBH*je1gsdrh=0`_z-0o&_Ji0cFOPz5bgap)3_B_Ot;+?vvyj>46_QrN;QZW;a}8hgvcqlZFD?AdtpGsb9i<V1j}&eY~?bgj-w>c0jOAfKywJDvV2qN~tnoQ}hSxYy+`wu^Rhb(obm3zp}5;A46bL*gO+Zv_*F{IK1Z?$dB}hM0~in!s4hD`3uG!3wmNw9Vu@%>HZsvpAzw0(7<Wp{{)&UFCWZT90xVlq%{V58S<UHm$aCsmJ+}c<ZkJCm(2=5nM@dwi2z!hp~JZA?RjM+x?!kDMm(75u+rQpc8uRP$3poGM?_#5Pc-Y8N-E#J!u{dgZxG85)_Du)+KNBfc0OG4L6+sxsoSpK%CX00GQS`Z-w2Sv2RU4e{hxUpG<H&u49cl@78ub37RzXDLElt5lH}RCwoegJbj+Flr>D=4qBu3w(L7<jQeTt;9zWb0HiHsMhDbB5r6LG=iWtirEksaui;XRse{ID5>a^aTX;}*V$>M(ofa}oBt%oUhAtboI<#Fn6jD9b>U4dVQ(L9im1&W)NlPsjzC>hz*4EXm=i7EyukRnj8q1g);w9l`lu?y5(7ym>Zs1KurLu$YC%Y-1cBc${fh@)%){@Yti%daU%TttA3f({ZexhK52j=&+c1a}o0VnSz*;Zupg>?M4n3~v*+YEP&JpyA&^0_?TZ+%AU(QWr`ja<n*5*eJLBRz1-5mAm=~Ztsulo0VE0r%Yu;!@G7QZgox<$3h+DYO!Zt=`2ECYv)irh1{>XDwv_gjZo^;4;{cM;=A`rg#jWbCDL-h5%7Z7+Kdm`d9Y<Q8GHotG!s9MZ$eU+pu+?|nE0Ha9La>K{qldafo{7wit0ihiGcsX8ScTc_YmJQ59$e`hU$ryHP~qo@MYO!*rL~(d3bvFDR|i(sMMmLe-|ND9&u?2jOq$&B<(p`b=yQM<>B`1fead;?H;KvV78hY^JqCH$7oV-=Q}BiD%n462~HuH-k^6$b&XSUdc$&~UHwV|AzEit>Ztm*guCEwIzh!z6=Nmp`VcjP9Ba}v*B2U$XnFLwUF3mKs;F8~NLl>OkukNT#9bu@gzS@$dLftY(kE*a5>Jq<`BK=ODmOw@9)x!_M8XmQrHnMHems$jcW@}PXLt_G-;YWI>28Lp?j-)M#*%v*ev;PD0#Pfn#F#n_Sc?O1PnrP0IBOmSj$@vcAbP_!q;(`FtcO8FZBbUu#wYs9dI?3@X~`(mzsVHOM0NOT+oP_^*_dq3YC|;Zm_fKjWqfGV3p(ENcxP$wvT?7A)P@|7xVEoeVz%4#6GO$MIDpgXUG~7kg*a|6OlGlu^C+=UsR$7q=vWl^Uc(aVu9`r$Fp{_`A&2a%064@S_27v(_5d=}g#n%y<E|7Y=mt>L-E}5o(;dB)qNwQaHFD64dHCx(-RPYfZ<K6^QPJ-#|KkFrsZh>D7<nPiAk9Jpun}1)IdL>fg)=itDNNb*3ESIUcv4+;S9GT~nq4A?gs{en+#VM+eQW>ZkD7cDrW_A^-??kb;MOh&>Wq-iR}A2;8IG>Xij2K&QHo<_u%~N|q@tYm0Ba~9G3A;IWdNJuWV{>vU^`sA^)>l!-Ps#yuE!hh=7+-g=?l7!M?;8ZK*^}MD6|Kna3Mhi*3)lM9GZz?Pav#`*k5!-l};umERoWdg?a(I#-)uso!VqF&Gif`Zg$4IfBFw}@P{F-&8P|=ZR%D`vLSMtcvv8F&2==H@nU3;IPqH3WHeldym3%TMPf;a3%B2L&?ZF&1dz%c0$H+6-C4ZdIwt;wL~gYsrbp^DV7#IvTjB38%r~zhLNL|H!jQL$KRYRR=10UKzK0t_m2JXbyIZ3SbO~%zS5<fujY_jtJ7)-Hjg*N)mb~C=PhX~xn&7`JqiuA7pqmqnn&3Qe%<%8mtJ!U?1)UBnFYcdB1(4sr<t5gdeeA^x&n0VN64Im&hG>wWh*t~l-^D{Evh#JRFVoXS?gke^KRvs)%`=0BB)g7m`|NwPFFWi?XE>BHz&qX@EnV$Afsyv!xTcpO)zd6zUY~5OK+g4I490U?9RhDY2IG(8R_E$pN%>OP{(-j>Yzs{l2N)(SpqJE^*^m|8IiC>*g3me;Qh)pTB=10pxlC@$z*44l^fi2VxjGSKin;4b%97cC@iBnvRM#3Z7(u;~+87;x<#n(y!Nyjer_knX9k9`Z)T&s9ok7+)f~^!x-S{Xsa|fq1WjXMTFcOky<JtQfmx0NVhLEqyZcin^kJUH2O<FNgO+_urjxQ6qMKgjl?VJ*@)3?tcGUmkD0lvdTp~M{=2Rh%c@P-63RvleifqV*w`(Z-iHZ5w13XQF1_WjFuz;Ul$`b$|A5NSG1>)APbL&INTOoALjG!)$}FhWTZ{Ix8+Roiu<()Gg_3S@&&Y!y-85T8c}H_U~Zod_@L^DNYeaFZGr(nO+%uST4n>L0$swVOD`-ZIM^0f?!H0@Ps9p!mY(+xEE?YGH*M;5DDoic32EScPBjz*|$bF$znF_hJik&`^;Go930$O^24_)^_JtCnHZ<0tsoRBsj7Hkb|YLaw(RjZBc-C1ey_)nMy7J+6FUqaMMp+A=>I2fFAIS0_mOFu9&I6=pC+zm5HKI8c<aVDy#Opx|gSm;wN6H1`8r476#{>Yfv&;<<`Ju?c1h&<WmLot|rWUK6qVjq5(R^@mGB=`e>KzN#ic{@Bdj?RmlrBKqPg!8?T}))&w(o5$Y2a{dRjH2#r?ijT%otRy)jYeCWjFr{omXphBJtNb>28rVBbHwpEO=a3PCscZa#fz!)qwB9XQ*<RE-^o`SAlKF83qLM}f%WC85}-vo%%|17I`;KT<7fLmYc`&a`2q`Qo}`BQfAJUNIS@fs|=^muSy8t5^23;2KR7i<qVMz1cw-r0nnpi#weD0mwReHYWazX>$m94Up+%V*n~u-=z!S}$_>CA<c(DRI4NP4wYA%k@kf)yafV8=N=Qzk03t@Z+7D-gUtA1G0E_To9d%Bqv%Tz+BX#gNhV0*;(!!zqy+UCXxa2f$}nd4y}ZlgY#^_d+5ZSSSZ5DSHwiUUxJJnPQ0ZbkPOyd`fS^u$X&ut?$3;=53YE?w5J^nqb`j$d`5Da0AtU{RQgDog|P309Z%24yo;dteR;UT`8Em5$;5sJXUOv@p5!+4W(b3ZCAeGhSVbj#7!=Kpa{ns5)!*bmLpM;n4`YzBzq^EE*Pk|d=#@5Be0Pe(%QDZPPob;eRN(W6MXR&AW|~}J!*o__EMrSInT;x6N=5gx%R9cBB?<y?as;h_F<I?^fNawBtl>p#PEu|{VQWF`B!peco$9#J3g|{o$3pZfX3c87tDCDX=*ncxI*U5NKAS3n%?#sKvCwnN71Si3v&Kd+u`{1^nPbbLi4cJHjFwY*HGzkgSTKG3KNKeZPNx4{k2M$nR9EWS=7oCwBzjp30~OKt<>&-I-)<~<qR1L#lJaZBQ>$k*CG~k#v?PO#iH|FBXTUH2x>y>94ig|7b0^y2j-qM1zTD9L)7etm3UIW8n%Cw42-ckmN`s#}>QZ?np&+Ec-UJ2Ng0i=*G^(Lj(~UBU`K}%ikfx<BWnK}fE1smcGnYzV_G(W`#)jqt8^Tj*?Xe=aTL)cFM6o^AT=L{Qk(%A!vr*l%B7!?YXhT&tDAB;&Hj4KuBk%}T7EA;^*t^RB<3K<ci2`zyGgP>tB{}0M41l0`I8ss$?p9gT;I#Z}J5`2e^E7h<Vt~!}HbO}_Mw{9|AINtLGx?Sxmzuqf?6gr4B3|Kl58cg^?u7u=@~-j>Vd*VqP_q6`119(Ln4MXd##Dv`3X8!HTDqq+*nbjIH3>X9^(+jVs;IBYNY-C3PD-Ai>|(DJQ%T#*N!4!9@Rf_=#Kz9Ljzwa8_>%Ap#~Xz(Nf4=nY$S*hs(@IQ#Oo*m@qzOYn<3I7wT4RKlI*WgxX7@bNSJppj``V)xUcSBu~piQtbtHc(lU-Pl2^HNmE#S}Fl4IF*?uq+R&1}9yVsbtq20#Z)6wF~O+2#QQmg`T)q!c>-89yk=Qe&5fUvln(*hM}Co0(M&(I+Oy@Kz=e={Q5PG4k+0n*)l>5$fz1Y3K^mpS^4N<u;ZKqQp#U%p4{ha^bRnUZQ}NHk=i4PSp+DXOM3Vmugfm)_8Xx}q0VIrNBo=)O&A-97JTR1@2!!XE~k78!e>)n>L_wFwNxp&aRfb)YF(_cs)K%J}vW<crh-OWW@mVgZkV;K^e$;;UgKIGaoiP{^#?R54>|KYut!?-VXvh77#*Ed?uYlnlP8&7g1q{rO8c9jfM(Kc3u=GH4el8z0lcrDq%K-PIN1VeUxIJ|-?HzV$5N-60xP`5|pfreokqT2q5Rytp<2cS6ws45wRaDtzNGp)VIweW5_!<Tk&gLxa`h2r_qK-GL#!&a=5w2FENS1I7~!F@%~1$B&$s;Ou3bLAwrxk6Uo6GynQDKr-+z0)*;OmbKZiN@tp)f#`zz8i#^N+)LgW3dxr49z(qRmDG$I^LvQE#iG|+QmdJ?7)riQwrrHH2Td|vx{z@#<u+)di8MeC2Uljv15Q4Me7|ZB9mTh>tDh{iN};^U`4kjgy5>(<lf=qqcvDVCG^D*CaLqj<faU4B0+N~pF$*@^Oly%Zjiiu1AAaHHG!B-Pb{Tza>JRzWsw!L0TYaVY)}2qsi>C`RkL(p#*%Im?4I(d~mdKijug&pZ4v*${IN0UFTXenbJ~eWC#d81@bDVeOwQCIPB*0dWh=_G2R?6ZS4NZ>8#3lSQY%D~|{Y9^|%fW@4@)B-z1`WKzV3M&R@<i@hdYI(32I>$tNDTF95Vy{g!h(`Hv_I?<5h4PF$F1EpK{UPx87S<>jXl|=%WTQ?R@iE7mAOp^9H>cxPGX4LxIeMM6XoyH-Y0w+Zgj})wVlwkyB6RrTKc-;oDOi@&CA(4&C}DXK#g&?Fcf!JveN5ai#tj%iNqlL%iT3iD?tze5FLV{gLAcTRnn5L$${bG1(+^5NpBS?O1KNuXhe`8yTJ1K5(7QG1ysKRj&_0ds4j3)T@HNprXbXKy_M+4{3w)3ZMbVKmLOlxdbCs#6*pU~)_Sy5uam<pmQ~~nDa@;Pv66n}=mfLL%GO!}5~AzYBH7-TLx2|%!lBpK&=?ZV0;|@PPRA$m%Q7$s!HKRXR@ze|XSZfeox-Es+X&lj5Mu4}N&9_|H`Q4#<lGP<EsD;Q8*#2H@;Jbd)7k<fuE%T1dZm4~*VqYl4fwV;GUc^OE6cMC+bN7$J}~I1_-)I_TK~e|iv|2uFmhN3sDwV{U(qZUkbfTHw;aetd0@xo%zT<>y@15D`t|fCM+@9wnQ1|IIZOFRhmEb;Zy;`Mi)<~khmut#w%yUiCMh%cgH=j$;I$&_F%Y~!4r@23XaN(7bYFT5yz-9qdWz$kuqqgD;SXWhwIZEJYHg&`zh_K4>xyjS054+(=0I4E*5zde=?js<h%6lAqTnQZ?<W-jncKLt1<e%!y0C;RW3PAH&u6I7sc6e|p=%bP>)pg=tP0%|$sx=u!fle8DfI_8ynl52*rL(l$B`6ub%}>vnSbxoHHtw)vDJPy=eQ2p+IWCIQFj@H+j-F^T)r=Lw-ey79N!!i@dS!bo^n)(KQN3DQ;HMTl$?_11v3o^IGw#!TFIQ3&d)EjhFH75g%|-NZDh+R2SLUzR$1piwR($f)}a&07Ocbrhym+aj8mK3IWmFR1N0$+C^>;B()^n#Ntu<!@*h8XOjWr^zh(y8spN)X+Df?s-o)Wdp3I;xu~_m1YBmq}(mC9<;J7J$F1f&1{O)i3TeDKUs=-^t>)f<QSWSh57v9)lg2<U~g%;0=bdcwhjr2OlxBcae6I{5obvus%x?3Qbs7TC+pkq4%zD`Z$42xoe^7wTox7Crn0b@=TLsr~8VaP;V8kZn$3#0R)90rpExcjZa+k~AtFMr^exhMOL0bRe!DzUDmJV)AgtDX&Ux0+cWPVK9#x?!q0s9Fv5LoOxSI8X5(*(@?}|D7V21j-(TSX$hQL?#Fx@m25*J3-^&z(c{!)kzyUB1w`A!WrN|<8b{jXDQNdH|3ZDEBT8a(xQdXBsEZ6saf@}VR1zbrO?BRDdu1llOI^)?qXVx6GtKTrYo8Te2Y)-VP%qf<dUS+?%Mpk^c+KpLY@9dPAS+Ch8WG4S@qV>b7OX4v|{DaU}>K@`hNJa8A^2~9wry131EXDjIx!=H60$t9bCD;90e7d7CX6d!x#|8Dq&=vxt<u20>}kwinY7oBps8=SccG?!yN^%ypzQ&(hvq8K#xewDnnw}Pi$&=mx^_xyILN<GgV~RzQUiJHEmE)I(<q7aP$k^)5l`THO{<*YO>VAtS>Zm%((~|VAZ9G4o^wbb}bXAr*yhjT19<&L@Hb!9s56kv&|H5@?o$!t2bQ6O@}@3nW?FhnK=R%h8wsrD$wgmS%msDH|=lWTE(i^$ue!oPq<jO=GP<S`=kt>lTsv5Vjsf!!ne6D#OxL)VmD}FPm^2u<_;>VO=3CiwSiDU%eZc%!?ova(In2Vz)LibV`!>0p`JUCIw-3G9mauB%>A`t@Lr+|j?W^@H8+`kWXStRm@X%3638ofS)K%0jOT;9UAp~HRP}!A`}oO>yfP+*de~nG<b{B&w8q<fBlPoX+Asj8l(700lj6R_qjgqeFSe-*LCnG!=CB99b7yGcjDmC>9a4Lo-ypEIhHxTbiu>hpJgvu{bP`bkP2%8d#1$ZZ3k-s15zabdrs&9&x3vBZ6aK1OZ2+x-h~YJ)pV4a0fk@mdrt2EdT44nG9PRnDLYc#}p_I4jpcUdjJ;stYJdcRVz0~#v2kRKfE`p}@>ypr>s(05?=RWATte~OWj)+BZ%K=1d{=q0xsvYhZY-3)iaUpQR7fb{6Q(9|cV>NZas|;ZTFHVgn6dII9@#%p`qRn-eW9HWFuTC<WAkO<9^NYqK&;?YO1Pak8%%QXX^9^%#-U^zMxi$1ofB1`JKOo62@>%rf9R)GmE93G~9ns?jiiq7Wf38XP;p#8JYLm<oX&;ys0OkN!SOTc{Z6dhraZ-4`fi|E=Lwe%t%-?rNQn$d@u_H;F0;k)rO%%kYS2`bJehK0gSJK8p9Hgpm0VZ#NsK*BHH9O5*PTB7g*_R>INQBbhhLG0zuJ9^@OEd^}j9D#8@=nP{<*lUgGX0=X<#~029$ZTa()oClQ&1&#N2fjX7@45x(aj`FL*yXPOe5YoYtx9y4Cv*}e%TM3Uvq1^oXL0Sx{ZHG9bg-}rP~yI9c&CkPGTZhSW*h$1=b1DWf0Y=%M2vv`R6RI-b2rcua+g4;-uQnqj@w+#19QB>k^1XW7yXuE59_IPaM}vgw_U|F(acl=ih*sUOh`|JA$H#sdpA@E3!PfsOQNi>B+kr5;Mbxs5{SCDc*`|3Wg+FOylf%I_3wY#An&L7H9;dYlp!b+;srYDNmD)iu@%D255NJ$m-Sxa?jF~!=eH?aX7GO#44f%koHFwcP+z^3^uH-A{b+7;*x^LR0P}yUd>OfZ4$(qdRVs9!Cfy#T|~DK^K94B@B~_rc2Qbl!6eT$A4OV}lZf|dE8%4HIqIEyt4~yV7ruh1VkA?XgwTlg2iw-!S6C7#lAAPwF@Yx9|5V=db4j{-1L}HUh@a4Yr!%0*gSmVP^4=Eg&)F*eXYf^o%d7Ku>1mkyM~VZFww`<yx0QgXAV<Mbv$~*aWC1Gw_+gtkuKLG-OqdW%=T9R=UER7tyU0}P?I@8~R_JZp_&*V2s)92xdzbg<>VxXjTA!`FPUK5vM1qdd4f|-bDQd0kA)2+#NTqb=-?s-lX2hWVt|izc8{oVDhZ{@|TA85%R|$t2&L?R>_aQ`vSbeds;d}3f@5bs6h&?b-mSJGpA1MxLtniiEV3N;U$4KBXtaTw!ijLgX`c@Pe6@N<{)Mur^>=UcR<V{ghq-F{QOx6CNw9PWb2_wKc$C+#14og*KKS=E&hKC-6*@5v|7%P%Xy(w16(JlAk+-{8nV3O<u2~-}9SA3;e`=>d8B1e#IKfx4vU0KkMNz(L>*=(2a<_fH;A@39+^h1w3kC0QxLj2~7_t-<|!V{%)>6%(H$3_j3r(%T-Rg&9&(YNEZ#P0WMfqH0aaq)^nRCOdGk&z@wUBUnM_%n<UYA&k&lOm!7tXQN_Hq_<LysfFOs8`LAYKl;`84e37YPk;%9elc;P*rw**w`!+!aa;1Y;J*(P=))$au?7P2Hs5GwGjGuD(o9v8fZO(7J&m%eOE;+Lr$KfS6r5rkX|I=C57k+Imzs4pxycq%GB8k2j|;!m1skX!VcA(W8FUM03$tO2FO$8wwq@m0J@4)x$d^9Bsp+LirsNqvm^1j;Yb?Dg@>m7ww_<{fgyH{CH(lwpCd-M0u@tPTT3#YOu%)whn(N<?F1kiz-i<+d>Dnp)akH5<`vXb1Jy{2?f+C4nywJg+oenHM+?5Mo6#z+Q7z$({^p}dgJO3%Y*~r<B<D0-X8_en)m<FrEn{kzyE*tTqfOK=Q7!(il-xdrqv=Y=!ha~dj9Y;7Xg2mXpe98%R-eEm5B?P=q_%n@?ect`1aACbQtr+C^==?I0=kA!YF7+NlynvwgzF6Q1#A=XJnDef#Lc1imIsC5K^8VFyls6fRfjzO^`TcS+(g*$m!z!vHh6%xzE3v%A7kqo@M$w~VSN|qQLP|l{SgGH89Q;2kdMXwj)gc1uaKt&R=KOJAyWmiOirwa;DU5ecH_Y~OkB7-Y<v>NK?-#vSu0dF`{~)?S|AYe#<^F^xnV<DPD)I?loJ~agL?>q`g9Bk{t4$BhUg@?X)H&fR#XCxp6CgIv&zYMRG-`~lb_RaM!I!Vf4i!NJ}zFuU!2-kT_>odVu>{Ga*Q-BMO)s*^+Hf~a?+Yj{CuDE@}C_(prluSs{A%j2Z<&1?F3i2GW`C7Z{R(2HU<7OOg$AZMPD=u%y@6@2U27{Hb5|ap#ZUa>aWU0)N}AiKez@C%fgVUZ9O=Z>;R49?o+O%9%Cq`+YTZx9SJRac$n1xhQfDT{VxYT{>R(@7I`YMX<=`fs%oS5)_Ghao&n%zQBP=DV^g8SR7BG&c<>uP?4{^YcR_Y3HDXKXJ{K5E+^r~xf%qOVfPi^WhY4RTUQu#DBh<E1A072qJ^()-!hT5EHrqM^2GF3L-6b~~-mpDDEN<Jj-KZN){k+Iei^dxQ|JdbKc#5FhX#U-jcyTSG-Oje2|22)KdY%eQBjptfYtU4VB?>!&dk^%}VqF(??2TCH`aNVq&p-#sB+$Qvi222`*M;>vI|w8NhnWm^zh8DBACm+5rxyFa>_Cj(wDrK5@?Z4XO(IBgIkN9+yc&F-Nw&fKWN}1LCGc-OuMLNW(kB5C9fHt={g+JbE4KrTh#xzJy2*E`95Pn@m3rD#-E0!)Ho$3h0;kGaLO)}fU+f0-71VhmN3lG5mHup5)OV!gT|O4n$OC+4i0&Wj#f6Cqt8h~kswJn^N{l0TD1jJNk&|_;KHNLE&XsOPUzOgJjQHNnqHz!XtP7xBX|6s06>EcX$;>m)pAac&=U!D}B8$f}+<9N*poV)`=3Vl$&&Gm4o8D1*C#IB?N*T(GFf49rFq9ZTy`ri59#9BypJTz<PXXW|{g}~{?avkR9%Zs6tTtZm-Y?-xT#%Ia2F%Y;A{Jnv`*QaP>)@RX{V=-wSpj;NwCA(kS-P*jzv94kGO0;TQ*I{+UP}Xf#|J+}J{HJ-Hu(jYF84&08W3XCN&$H2&c58DPXkzet1b9SW$PJWGrZEIQ~;JVOAjU5Kk(K3Dg-WS?3{w<P-NtYd*Qzjsqu1V?Q{ZP?0|!wM5wF@&ZuGDV(i*RHRij@{@28^b!Dn=<mUW`7OdVjr?>X%`?NTR8WJG^J_lb9jHHrqSy(=FXZz8WRL(o6LaiiJ@UWE*$GAdRZ@GDz-)2~!BSO#W@kiXH2u`C8sb35tPJH1NwGW|lx#V+=_WKc%8S>^pCEw2)!u+Fflt7jJLwm!h{BCIo4rXA8aQA7i-r!nP%-0d)DnKnRQ4wIfnS-SJ+O$S1H}=e=avT4+AAuHtHQiJOsyR!wCO6XgZO5J_V;Ra$Gyd2#6Xw0bSKs^zdmV8t&h>i=^S*=Zt<v^a13m#23=;oB`=qA4|MIZ+>PJft2O=%k8Ik-KWy9S`_N3y!l*oQIJ8)GS5L9j@iUjnOKIsO|1d}-^xEWRnk=jOb_jLs}r&*YkoZ*o(aPq<-nOXX9oiGHJYEF3t(EjTHPgxj09#VK;*b=_5{}95P*%gpqmjifkt$8RnAB3Rl1P$Bg4Di>&vgD6PKz^iJ4Z{UTg+pwp^R6xDx1HuLR+A{PfWvrcY!w?fQZaMzc&Mo*h`OBNsvKS9kJqH85C<FzAwnH6)_1K}ZqLNgcX%_zAxEVpO2RtU^Ofn=I#A*p><8Nou+|vXrpD7jT{|cFI(>Y*kJ{+^_lXrLnSHthy`7obD@-6xzoDDRN3sqV#(Ik2srzhBuZN15<+YH=P~%(X<fmktupu8u$rerM%yi^l%r9+X9f15aFUvNHn5C7`^m8NhH)a$ivB%ylST~u6Mk`^)aLRjWSI4x=?5Fv8j#9O*j_8Z^$NHQ>-EONQLy!^{dk}wF9M!9yi{#$?EV$%_h0fVaqq=o_i$S88?Il+$<2>`Wi#~&M%Se$i3%6@AMwmdGfz;8(=;u#o6!+u@$n*W(SjHK0&2<KaHKF#bgf_nwx#)0+EEKN^&6~?ja1Iwp{K1IH;L+5a!&9#T2_20;WvJjlrdI^F*BV>0$LdyZ#05;UuC`iK1%aPUmR#YKvuR9jU*OS2P{tyQ!UKlL{li~(aWi=(A&r$96dw&V5o5;IB>Y=8s6E-RrVwv=aEmt~$ll=92ud+qh}!3X%aYkYv%Bfr(W#35z;ZtS^I_Pf!WvLKXsjwzRpGgG?Gy67UD%y;gUWTX4EKw|=$!T3hTEgOX^2~)A%&3;<Thcuf23H#$Syndz=a~VQy4dZTw-K^6s*s;PW9GilR|3hk<@r^HP1s4&Kvi8iHYr8jZp7hD6DiUVSxBq`B6%zMSan4q{h%?!Xe3f8~j&&Rs^e^74QtD`I79D?}&f1569GPM7qZ$c*#jHHzcG7bO~3_d6Cz~69T{fM^hiC(}+HonTrPCb8*jFa?dRKjd?ImsrmqP;B}?m6d1`92c!{-5#aXtqnS7wd_%`f?dcK>RdC^Ta!^C;83#sj!~?0Kd+NDEL>zLCxK{+(wmk|(P-R@H)q`Vk6hkndLRg=hV!YabAjVAQ4}g9>Xpu-<STN`VZo_sEVkRa+YQF)RTABcD9Rm5A1=$7*b-;O4Le?_L?vL8I=IN%t<9wsgv-3@cw3+j<=aP6ns#q$kTG<)au?;aQcC3UJiEL>yB{LmGJq9<bO-}iP3|)CPU9&;5-h@%!^F7B?GUS*W9@mE##m_cU__3^!-b;{Sv6@qDX2XhVTB4ZeGF+ubOB}))0bO6eyoPn)PkRy}9eW__8HEZH?hJGmdd?Z)V=b}cgX;iY^EbBDDvop@D3mQ~I;@v$I3TgN)}Xqw*YK_AaJ6$QZF#<DTo(2kA~d;pzaC{uaq{{ggrEK!<gUJgg+6v*#E($)-~J7Xy<;iR?#B4|W%v80PN~S&Gy3#V*TyEISr<=XAA4S@1R-UU3+K08_N|6cK9CRxu3?-FT*U8jjoSw81cssAj>b@}0$yc`bjId;o8Lq)-taG21L6l2$S_LLoPNP?Rwo*K>~Dbpi^_@f6aDQCA%L~Ew0flm!*DI35YHVZKLY8D(<zr)-4pw^S<h5k?P>;)fKC7ZOFv5KNS(8np@Wc>{pLAW75s=PzqOd+Mv7ViZ$fL9oCh2DtJ7^WN{8$$)zF)H4byrh^3)`C#XdhAhP1-+tW4~|LT|4pco-0WEfDd(QElyY#x>wZ`HHK5zH2DTK#UYltJNP_y*OM$%Q+=5b%OpZBH+xs<D89td@iH}Z&|@?MtT-06V%moac2pTLood4IEMQX;vf5TDo2N-(aNcS)V98HiE;1hZ*K07$BZB;CFG`oO7SWeT1MOPK)&K5N$43|aUWnpwv}H9kL^N8BDeGiqO**lJ1AH5MeZahe<FfR1ooYt6gOmPi4CNQ>R?i*w7fNfVIo7712D$^r0@~~tTO@`_itrju;r&#?m{MOCm<@VkWI6d0JZ^efrbH{<$Lzzp}rws3351vDxcV?@WKBPX_%#g7dg;xJfC&430c(Nd1unD_sYj5F@pch9fb!idF9x#u$u&;AF39?E{MhrouvH=!7M>Uj1m`9=&mxiWQoC!E0T5a;@hX>_;YG(FGI?_g=H(vb1OP?Z|yOJwp@A9r49jw9rRwsQ0JR#TnZe54$-J`yxEyy!rGT5+i6<GSYwjPFI+^W*pi~7^Q8s4#Fn(lqco|Q{`^4zX&AD|-OFh6%Ortm8{b&fKX^xAv5xT$!qG!lZ&GgTpgV?pZ$EoL-i*J*6RtPzN&EE%K3c_b_D9QRcplABM?0@-HZhB#A!@jQRY!k=N+Ne~^WFF}fSBKJ$wv`#GCqpyB?mIZ|9bN>-uWHi0K)EQ=V%Z2s%6syCdwHIxStkD#b>UH0VRO@T6WM4`^_bQy?e81#48;;`Q_RF?H61R*742Gqx$Cr!GgJ7TuwwqF!VK-)CG9@{$SLS&aJ#4JOwO7qv$HPs^&7Sbd7BWW@172!H=44`b{c0$FZgoNH+apZ)x{lD;Fp}K!nuEHt!zC=0eui?+;yFcz1fX2Gv&!BIqOV`0gPRW^adlGDiPC1L!NEQHo<kUmFZ?k2Qu~><?`b5yq18@U911Ym;o%zm3@A-(r=j;of_2M8K&s(p%nssy!6!Wt|-aUbH0hDV7V7<sN%fgU92SKd6-yf)w^OFFP?-JbnAM6f2eh%bYSaTT69wh(RB8f0Vi}BXV8R-icbr&^55Z{4R{H!ZKS{pmF*<?yXo+Z;MF*coziu=u5_unms@q?cq^1<4~y{po?HVByOCVGb+7jEn`#=l5`zW?mmSWny^@CKN#{_ido(C;qI73o+1l;f8#;hN$5Y64P@HuW0D~n=!WYt>q@qtr=UTXbU?yg^&bY#PjShn;q>b(^!i_1a_I44gS8zCfApQ^gobzPULYj_B{bPLNQiv#UY-Ye5$l-lm$OLxMq6fR|LHhZy&Er!@RQI)Z&6^f_2|&*Z@s<~I!9(#y*N8tCOMLuAZaI{>Rmk5exS3anHy|!0XSte8wP*7-N5M;z#O@pC79{;7pDYTtt$9o$jKD%zj3)kSV(V3mw|hPG6`zQzMMAM##daOC6^6Nou$Ok;A)8&%x})<EQsHm0~gljos~#I<?tE9Q=N@a)RKE>0I=K0G}o^Oc{otW$rT{;v-&=f9I~PIfGovqAJRQ+rVJ$FW<&)_hhplf#hPYN`cTx6GPJ`Nzr4SAXI*(yDk5FD6zQf7OYItf^x!UCLsh)EL@AiF#VJX-y3H!KRwwoJpDn5Il9*&tc~SC_D9up8!%oO`0nDwZStg#yoF(jCX0EY4$ehFSwZ|XQzCXKQrRkw;tJstu-x>mU<N8&#lLP!hnUCK&D0<`5(7s2Z<rAj%X6PH^;vK&ItaX(!vTd7QQH%I<cgWWJA^2S(iuDC>r~E08MWU*BnoN&A)d?wqUv!k4P@n3)IflsT_gcpCWbp9Lr7#LzvgPt|n7L;zX&7X#*s7Ja&a%r1vH`NxGka7kIIpaWsvub0cNul~iPiFxCA$8UY_oPYB^6(|XNmpu{nnOdK*bEQJPXNwmVH&vwD3?cN~=Rna4K!>-Tx{47dnX`CsvgSjZqco2=F*`TlJV@e-8+_$Fx!?x!*B(!Z`@M>xDUyFuI%~3LH7n75?iukuG8J`vAA5>NSv$Q8T4aHkHu<`|Jwg-7o~@u}#QidJNwTXhx?8`vWSvMvmG!ADcoNE2k17*4OJrhAHI|6C1?SyKtWF&_YmI|MzpR;Wz8a;+l@a3OJn3EjGQnzeo*^8SziqqVE0#pI$tFOxs;3G7!evBM^_?zwd5;8x7i!0QTPo9Nb?+ChDe}$*@X3|Ck8z$6_68&-d<L1tj&miz@M0xd1zm^&Mk<bQHC`rZAvC5W3b=LWE)wO~ZQun2rHTrk8XOa-W2yMEo4NJ0xQfD^0~%TyJ)X)*2WI(r<2k@>;^2W{8SG)^su(w#{t!dfKTff60aufeHYH8-D5Fq!UcXARbk!LMqn+YI5bOXWwWntViY<X)Jl<Y_Hq@apPcJ|6K7W7$`ZsIpm?m$zolh3F*}zn2@sQT$41KX+Y6$MdaJ469Xq_EV%a^-b^dyx4#B15wpa+Q4BPfgPqmt8&mfPGb)&c8Oz=r3PzqhDE~xgbr7u8tz$7Mg(oa4&x%;tK9$xT1vdF)aieJ2sh|E8grN$9o><mFtg}X$anx@f#EF@WGGkI<FduxUf#4b<I7_aAys!@+!hnLNKPA<PU!5VlDR_vka3h{a^<4h=WT*XJic&istRP`iUCy*+X^_Il9CN*Okv`ThwUe4HeCHw1!#uKhbEB{kd@uW6Zbik-pu~R`I0C1-X7hj3Qt^97^s}&q+Qu^2exr=L^E#2<oI-v!;9yG-Ay=Lu55qXTz)uCh{@P^t2S82OU{dB(-W;&HHkE_Lq<HHFc9+E@=-s2MGAkw?v|_SO<>cjLy4W0GF;SV6(}<WbH)IcG2)v6h#l&6q5eq2c1y>)$X!GxA5o$ipb~=6pqQ0g^$Q@uaq5HlB1NJ?k@X40EbWLxbbf;AQw8<x&cvf^%>Zq0ht}{fc!>AR}J1%H_cEjTZ81Qygp0qt6BEA&_6&4bBd21TpOVc)e3DANeShA4#ayntMpTdM16ip1aG9rxqX;zR{U{(SNH&JH)A2<g0ueuk3)`R3zCrA@SzpZ79+6{PQIUO$UWmd$OQ#4Y&Wn;v%XWEUIix3yd1k2CG1U(Z|_$)jrCjJLH@@0(e9P72HHgRQYcHR%-IM>IzNz)jyvq8KMX-+LP()bWsZS<G_ncR6>UgzWP8_d8hrYJ#IEwnEu3GTiO=^lT0N|HvKG{2NlFi(A7&9omN8#$VTsiAHz8I}<K76@|UEz_=H%G)3i*6m)<zw|F2I3<3JK%a!Ab*^{{vq6pGY{OYg76>px<8#;CH(zJ@;X=~HR;<`4{9QOfgY0FwD-BV{-BGdoAVLig7WK-lVt@C_a^GNPwt2f#N7_4$E+U}SvnEaM)^#Z3N#j-=S0sZecZ>&m2J);CoI+S9T>&}@KUk~o(`x3p=?@MHN`s(-zx42#I>`~T{N7#DgO!S-Q(@-RYtnpymsith2$h_YHV!ag#}Ex>vw-1Ers#DJLKrZ0?QcMdiDf#h;yR=qX+t%4*oY@}vyP)mKGzo$0Nk-cHQlx>Y4YI~J$QVnm@1;sf=YS!=nq2ee2Tw2WiFjINI|^n^A=UzP$RH=Z((}?!a+BmNr0G5KoUPE%>vJlT>SC`?O#JJtd&yU5-`>lWwA-j{gX%Hyk*1XSlv<Wl-OVCHh3TOj^tK>#J4x}GhxD!+^JHSf@#k!N63jb=--yM%Qls34e60IRw13h5Q>L;bXNDbpk8~PH42|t2cZA<<TUhu$a1OY{U(k@`CDn6VKK-2LmNf}BmY>8l&h;~%6`Bsdz9Vkve^hA%<HPAL5UDv3zl1oC%{CJ8W2*IuR`sT@Za`?AL2ne0$@Y{2ZSFpuECHpu>1G=t{5fC|2R7?dE}a?f@|GduyZ;G#F>64B<)IvBb7XaH;OAKr9UJk4=yP+zsr%aaN?r1#Kaec^1X3X+AEF?8Zi+%pr)eaZPZTaQ2(>E730XUBtPjCuxSv6a;rVIoeGN`PBn>l5f4%v07!XB-Ma!YA<a0m0MVJa2>lO-sfMdV*QwF{Q!CfPd4T7jSTlM<FO_$;q!4M@Hj!(fDV!1Z8b(Dkdgg&$0;{o>65u<5oT>S;I+V=!EeT+bJ^s5|F09`JAYw{Fz`q{tFTlfm;m{9!rg3#%A_KiodQ?=4qi<vQ07+Zve}bX5QVjm9IhNsINfwH+H4mYpC83%qr?lDxJDu4L=UB%7Mq4RML<=M5Nr?tq!xB)$12);dh!vbiq7^-ds&V%lj2YhpV`jsEU)ER<cYq)n8d}acl!VX=y83TeliF$09EUM(68m88P7f&(>>@CgpZyW5y;0IgL2zql@z)GG{UOdFBGlP4P}pNH_qe^L01E$y`Y294sG@_4&v&_pY;mWWY<6M_*|OlaglxI|T5}Z8jZoQw>Mz3p{{1I$0L({=M(0e2p*qU(CbMz)-{%&eVwhqVU(4Mxi113|E4X30^jz23v_*i+UuDRlTVz&HA&X^H7d1c~u2ZjxD=Py2s^H)ZHLfM3yFi7?%Q`eEjyQ?;GSWk<K&^^p+5z@eev`!elI)hcX|r3h>-r*@=V>AI&jjK)t;vTrNh>BFDiC&3l-)8KAEI|0b)F-s34Odm(isi!|Hy0rxS<9_mxHuXezb0kz-=kZrwgDB6ozBzG^Og~KO?O?@~6Vemh8s*7}_Ywf=vWxjYYN#<f0(SWA=FsfO#cmWq+~FCMM5O;@*rZZN?<ka2O!q%|V13S4r4Rh!QyhpQH>JAl1AeHV(tt#6~kI+67SiB-Wxpw!VI%NRdEw$D(UPD!*m4RhYA6grCc2o{#XIzma4KKo<#Wp#B1i1by*MPnA+RG845I7T}D4Qx&R=m}@1dlOs7BJ#;oFAY{H&WwqM&e@_D52qIM@80`si1?eGq0DE9LnpQ1oTg6FCg`zalMQcRFv2LrD|0q$-g;=FGwdL!eV7EXw0^G}eEz6=oWLLTw>Hd=J%ltJm(A!9s|2QPEUmB{=YK#Xi6QxWx`zUV=s7@o8rYg5=;Rf#uFvZh$jqwNhVeqJz9A)OlX3gSaW;SIKc@_bwx{IqV9!PA+RmK9y#VYWb!Jz8Fel;xMOB%Nv?R%cb%f&c0?OQpYG@jV4&mn6LAj*C20uP7P6)<svB5T~HCxlm`#Nm!D912o7Wucf{u~xLe1B%zq$q?y3gpnRB)@jf<zVaGB?7yz44@4mo+zvj)VuUQZacP7#E~^5MRr8|t>D&+X1B8m{zC-q*8?RQE#NRc{6C)sJ%HOeHHN+|6NBO;^86@=lRlGZcRKg9<t$0X^9!Vqv$RUAs@R!K<!}}v-jk_m^>F0Xxei6EC)cqvI38<=7A^4nk#UQYB&#?&ff8TBxgrPzi%C|5nfVfDW(*GpA0|m02O{+x>^e3gHG8>T}Ecr!^29QUyhXLZ|FXYcTLVT4IOg)7yw=AE^OL%6%WTTc7cW-IeEoJ1|iGO*kXbKtVlNxF8>;X)s-GQXAs@g0TCRIe$ilV*b|7BJLjujA@2KcrkV7Uav`iogMM;IAMnjJ#6XMV5FFz|B~%Vkz<l}P6Z;HO~F$o8p=6;%iEV*VrGp45E>?HpJV#`7VL9Up4)SIYo--m*DUwzqe0Y?5|LQ<6ke`t8q1yoVn(;NnTKnEwe!D>VE(v<L|&-s0ddyf)puCtXLj(C>$bc@r;721M@Ez_zfS@7YgIs-)@bSDxU0_4tjE^=ojZ0nLBn?T6$nD9HQ_m;e=(`ppo0a4W?0gX(V>g7qX-mLPU4iYgA`Ik3P7m*@`F^9v~Cp&d?0btd&q2sUsVj06s_B0~;tp&t4*;TsRL2nd3?@&SMR)OV071^ee4`cX_Jkb}nb^s9x?x99h4&zOekB~=07BAfK{x-EA%R?yKm5s!zuk4jn^bScrng(G@*Iy{)!N`t01gsnqTw|=j96wW`-w3ZcWTG=)#9HrHsT#<(P2(LA*7W+1>Tm`3<7e`ta;<R>N8oX-<3|H1bt^BNxt&D(YOyJCvqhl;=l?uon0+G3kk+<}OMpnvBe+o!77uqg%L*M1Ybpn$L76#3I<Z%HCd2~p1sqVFg6p3qC0p4JJX5SjtjRNWd{fE_1+!HKJtwy*YAa}%wwFAGxeSiLpXf+H8<>iyk@&^);$iO#18TUhN8{&)%fc4^0sZ$rx${oOP{p@DD_*n(33O*Ff3we6&(#pcGptN984S`VsD84<s6GIHaTAx9t6Cc>t62ijl+@--<uer*GVXYhfcoBLUR^?Uz!wwYOU;sLtCWAW5c*|rF%Rd}@NwTSy2)oPG6PJmnD~@ZJ3I{52v6O<n_IniWH!uPa-SbG>xhUr<xP$71@glu+RU-nw{<0YJ3DoG7ja@J!aL(!pKAhNxG`1w;#$GSgUNFD+$Yuh^M&p}?j8~U000~(ka=is4rHGJKD(^@Occ0mE0Cbq#ZNT3ka2Yc49+05xkM7gY*x#xX+(TWcl6hn!tMD?5ul@yO#Rd|c>(3!yjK<8#9VUQT`zmf4J4Q*C#MrqwPQU+4@=g;bMKJ!StnI(D-7=cnpKN;Pj3m-vX%{}8_Dt?k@1V+mGznh+?2}zbB1H8-pe6jm-^HYS0b1c~o)Y36CKm-zMa8%KQ}hN#pCcxW)GOXG#8&07$HHhS08QcWAhpsdiukRSi=>}HyCovwT{|CSr&6V8t_bBV;P1tlFr+ZHY@riG|4FTfPw9~2sZwyaZx+<rcIUw=W&sURE7yQeHLgtb5kwve4~sCJfvZ?h%K=L?d)BPtOjtmga1dLrgc9s7WHqbIR|Ju`VZvijG@K^S4Unc}6XnX?Zyg4w28)eM`Jy;nsU|3e!9oz72-4Q|jtg=0O{LZA@^6xJZR7=Doih8#RXD2Ljg{EF!5<a&G<T?x!c!3weo66u8T`bQt!@y6ZcrRTXmw-%^pJ=l=YQ_m4s$4rpAdYfPWBPz{ZTRaTdnbGl&^hb095O6`WmFgldEv+!@drWXpgb8Pd+tH`P6;z*`0H>X<nzZ-4Pe#e3UVK*wIt$&1z5YjX^e#G6*$Wixp*j7-ZY>fqqs4ni|R1m=+YQ!d`O=>V@lY#n+nUMy97n3FTDri?lV2o*Al#w8UqlOk}VGslIs$+=+0YVi6_iOomyqk63uJC=64s9r__CJcAq*vUu0F^r`r6m;%22A@&n%Ez2&oLK_ggFc`_2i_%qbi&qB7>x6~@qwb-BU0~RZw1Hjngp&Q98nj>EhAni5cHvp%8SIv_J8X2Ci#j&9$6`gYK%azEZV8R$Ee2|pVBnF4pnTi#CDr}_frk{vOT&#c7s{pxWw^y6yv<Z3#$5#}i2SjCEH%E(+z?$_VgsY?=G(J<oUX_Fm7kMRa!X8*xz`W;fe^{$LoUu=<prniyn)!_R&Y~x0rB`O*6xkqCbW-jzN$12KUq^9lhDsp<9!2XeG_s?C8d441~kUDEuH7Vd==OX2|657^>c`Vi$E<QFae7U)XM5q&D2}7+IE1B4^tOuc6&aR``wu11mJCCe1m85jD4m@u^I;9<5#+U{5z832ucvOv$pb3rBHcb|5+0@=0?3bHRqln_|KO(?-gk@TLSatXCux-LqOi|iU;=D`8+(2br%|>#SKGiGK5S>A}Y{Y_(Lzwg}Ta<dL^)oct`Mw<jMK6Ma^eBLR+wk068WsQRCuIaybNvB=-O}Xr6}v)58aGS0QVY;D6RgDWa6s5g|!DVM33zm49Sv^`$WozRFTs6H<Rn_psYDaw=!$v(=;`h2~FVp26Xn*|wl)bV>LI?c4>{c8?R&!q*1N%AxmvEM>r#Sr{JaHAWyly6P@T%`}J1VhOz$02^<VZsP2QPj;EkY?s2MRvQ2sfc}<l4JW0({+!ayZ>meZmzzj_si%{w<=v}j(Pk12dg(&~O)9DZge@0RqHX1~Kye1XDme}U!Vn7@WvSqjreY{jg0wr)MN(Uy*`|V!xDHPgtS7y{uteeY2e>m11U%U8>+m~{Q-s^O6+lDtp3WLER~DzDy^<B@-=~B%T^@>*JV#%3iY8&G#aAg$$K;Y|$T|!kIJHgZm$5YPK|SEb$?aJjalUmwY9S>L)48xRm8#$p1k6|H7Vf8)z8#`|5N8K1lKA-&e~<jD%L8q!#_mA_cQGam^-QP*VU%+7%mDv6o#D`gLQFyiLVeEl(@Q4{)!7hdSV-ZF0bPfmlOOnfzr0K75jn?1Cwzzn#+V+PY$ir%T2keLHtCqccB&E@v>@Y!Ilu?9N6XTny9<?pBd504s*o~$UnBqpG|Blk%KwFq3(urD!SAu2xZhbut6R`rZhNek$AfeN>+<?zBA0QpI!ci~wZu4vS#~=rx1&q)L)Lg+V$Go>NsZduM6yhO7jh)AYM*(mi+cpmkVGfeDkD4C#A=9MQU#04fBYV&D5JUSRboFrO4PnxMqz!EzZC1!nvfA&aZtW}3{ja7f&N=5g8e7E3?K(=S0E#RloUa07hb-K2+Wb=wd&=lSS2V6<3RJOMVcK6_W___D&!P9?Vx^2WX*Vzh7OuTqbxq*Fmaj_UiI<~q*l}OVV2a|L{JSnfey&?Ii!X@eTxGWiOLc!nDjm1|Ka|F2)=y;8HCMA#cok)C}bz@w}qX4X&jUb1zY7VJM0?741GtLQ>W2*M|s~lvBcLUOgZw!?cqqvrbOFNDCfvW>0y;{Xoq=rG&&G2Q{4C_x@$oHs;(I*Y<<NrJDk<|YxUVlK%ji{mB_QM8HeE^Y8MJVe=e<2P2U*xhwg`h!o`(u46HL*J2me*Z52$$tjbN7s{4Nb>4S~E6WKN$iff<^?ObQDyR6_{`Y~_9{tQY4EB_Jl$W^5NaGH(mZRh9+{q;xXIy?B#FkqqZE6<_6^i#9~h~Up{Clcf<IClNKZ!902{_oE<PnufZaECJ1(P?L0O3x1?Ezg}Ef0;z<^)j&gowR#f5NxJ{{)n_wa)VU@<DtnO`h6%9*jh6wE5dGJSF@ZtvRk23*qdU2Fu@TQa-Z({2>fXdBs4~aKcur=e#+LsJ15-aILpk4ivqPo<^;ei1<;}Y?N}J{@JE}ey)g&j9f^JRFI{+2<slN|A0uy=Jw|6f4}kX3X({3?UJmBT&g%cFfp8J%X88TBdV@c-q%;62qwUEHuh=&o_WUo)(0mD<hU1$%jP#up3}D7qkYn)x!#yLUct<PkNY@>c_fQ`)V=sByNmO~)Qtk2Sb3dcRyLl?|%g#>8ObvqRql5Y$pVz8gbTE9`5t7D+_*)Gf*@W9lqQ_~xei}aZ#qle+2WqJ8oP+v^AvYg(;2rknN;`(|vJ5qZHrR~dBreaRy8s$B8;n%BihH-A=n7d}<mE1Rd|v@|UxW`c%1ZAzw=|z{x~ZtJXL(|dEYBO!Z*<<RK{(p}>8=h~=XPtN^1(u1Q87!uFCQN-@yB6eM)Sl@8^96thJdtUW0T~PESNnYr9=`VGML0yQcwV+^RUz%fe5W=szhk><b_q9_R?`8EpBdJc;>6i2~kRZ0enndP87>T4WurprTN1mnrr)D&PE6y=6~%eZkg<!5oB5P9vRasj}M~8Y`uGWC%Pd~TeK~&G--%=#QGs-@yAD1u4c{8V9Hyd!ceqD3U}6qtDY)kMBSqo5kKFta|@(Q%*A8ZiM0ST>#7-bAXW6R2>E9}*QlnrwvO-5QGPggt)&t4a+1EW2QrAFR7(@AlJtv;jSgmp2NtB0#m+6gIL;-X;=&U17i)m^Q#Gs&#SZ2?{i1<l6H13ffYhSsKbNxtg&2)F6#go>Eo1$;qea$yU@a1%xT5=T8uphf+D*fEC*XNPW)lnbyg(5poY=_JtVCY1B2fx^u$Ut6L4#niD{`%}Q$dksP+Q5x4@c7STTi2->cC0bP6M9P;cZ}I=rhA4C4TLNxxuA3BDaaCi9*Ogsp3XJK7MdyWC$-KHFC06!6dS)E3+rPtz|Mn;mJM&U;!M}8|~4!(RULQcSiQ;jUY<7a9tLS=)&?D3ZNO;2tazY#3z6lrKv&e%oh3A^Ob0{NtAf6{)vl5Ml>Zx?U)~DT#G;R<ni>(vBfF-iK6OH2SfbMQAc1OPQwNzGvJ82DV^tg0PzlP0&n&SK<OQv{O9?oQjJWu$&>+edwA3?O;vY>D@6tp8%t=TZO^^HD?<1xiu8BOaIsE0Q*J0W_ak^oSDd`Cw0Nu(;MvF6Qd5ZzvuJSct`SSqpc77=PDmSglSE3G`A)9AfacmW4(?p37Gw6DR5iYfTz(e7NwTNO46ndK5yG!DTX_X>r#3vN%$zNSYGX_XnnrOKfZ7^i6jA-q3}|g7FQiBh55*ddhuo-~oLlh-R%s#5CrseJQGtoA0{SXfJw>owyIB!L0eS+Ml5k5;%qWSu7X}s~13LN5+J{2I7+sI~#T+WN%XVf2R!gA}$^AviaN7?o-}eIuN}tR4dVfrPK0X%oVfmo9j#%a&mic(J!a*d+p%US4q23YEb*)5tUeSx9>{SFxdr5a3f~Y3MR};D=idfk9OY$AI!Qw5x1Te`q-&+xX%|Mva?xMw=2ALpGE?~AYsdCUATqC1Q>5;Zi5*MOlAXH(^3SOihpENMYu$EkZt~G$1$i1Fm{xKP0>xX;Rr1>0-<W^ka_17KT#gRP8hq)W5VhKfv>cd}%G@z0L(8fH3GS?8A0a;)aprQlTuRM&yuWkk`{Ac<tGsrbAd{&ez56%)NcKDhgA+q;fdB}$=LKI=4dS5paiWh2YzPsZ+l1Tf$NzBIm+%&vxpLkX0US}xkd`8?8yWT|&`YypZuX?2_P6ZrzheIEH5+vs4Av<k1tus<4yh@{4`^{uOV<<pDYc`vXha;e%bW(_>3_2gd6r_(mT&3@0B_B^?F{5==Pzk8v6mv>jXo{d>g5Rf?%zy4NU$gVr%1eSPO?Ju5p=azO`42U2fU?FD@Y-o1^kykB_7i@g*94?w-!s~~D|l#=&sjV|i(D-uG`IHy$ww4PC-tF)7&IMe(jgkpfD%Vnt}a|yRTq^V=yMF;zmAURsmn7wEym}KDFylBa0VntTEi>9h9nOU0O921PijM92^R@3j0=5EPB3f{Ml8>EU_D`TjUzH?dr&)&^$QO_?AU*<gVtP4f*HL64PZIrLx~+I2P>{8ULweg7QwGV6PXJn<oU+x?M^UH6&LuBm+y^@P6)|*XxWIWERlb?RSL(jRvAsha@?TQWNHc=)Bo))pKs{Se#J%R{5AER(09^@4R5UlS02Xa=d2a(GlVas`V<48KtUR1?t-+t=aXbEjizpE^T~0IPKMbMZXgl6o@apbWe#N(=ZoWj)(Wi(l*A7Wt9zi;Sly(L#r$Z_74%hc5iu7!Y1V2V6IH-1BgPj9gatSQ7-;^(UnT~e*l~;#!JsLX&-cywHSUGCHU%ni89`<VNWEhWngwTWG!u4krhtIQT9!lTgzpxCIo)1T`;Ezs*(Bc3neH>?WZSv8(`p4<-GrB8DdW{+90!7eu;c%CV*GjyHU_$@!vr2UJ)EpN1b8=y8;rAPk-kCfU?3upsty0Tfgc_fuco;EIR#7SYFdQ4?1QCQgwUO%>&@SRi}4dkWjTD#SC9pwRLhACQhJ`7!7NTz5Ec;YTPqzY{>w;PtEmmJg-V~hLx$_2Vud7L(bDQV>_>FZ{b!=g_6ufY{GmL6T!}{+nFY)es9Q?Hj&uQ8nFby!aIu-If%O6Ir-MgUZzxv>Q6O%Rq=>wGAi{Z>XY&5)7)PARnY%_3|DjCu+r)Kah-)wdZO7boM`|*x&6|!2-6FumBL+IfFl4f??PvJQi24T~5*)y)!KkFonPpFrUz6VdX3NiZN_sJ2YkvH)_S^))NiV@Ng^fVxlG9`gs@4d_BUf`@SwsG@yiid#-^v+_Lx-vVwDHE?>{AEeVztfgyM95Fi{5^uGnW8Vi+DX*Y`_7qIiU-z?Zs$sljA&*q$L~@yug(~Ztg>W7#afUZ$NbOK?EkPl2DX}E(Fv>Q-lfRu@yWzqKAm!y2Ky*7_6*w&<6AV&KoMw&Eu(NwECS_d}ZQ9J@W|lr1W+ljVizj*pgp!GXaq*t$TIl-4(ycZ!I_ACr(%FJ$~*M7W_)M&%Efv5KZm{0QrtH=7a{B*J&<9<GO=zUv7*_sxj=Z!js6DcB5I&{6h1&llB&KT@UA3#IyKi5nADV)-nS4T_1*Kf!P3U?=27J^5zMbv`aJ+N-GXm`+2d=L9MmUhx%J(`?Pi<+K^3)9CI$&Kuo*J1Yk8tz2AGncdeok9Gk0>Z5lsz*s*N|jeg=<!&naxl`VsW0g<}$VOOJ#LB)%K-z0**N(plnB|!o58^>{rZWr_elLZ={MSDz9Yw$(%11ZkgxGLIpfnBp>IEz8SRN;T%LAi+Tp^dN9F5r<vnxM|VZ3^ai<YV%9DCM@87?|(8`HjDf!x47jDzgX;PYJC&;D>V7VTdb4&PgVp9J54C)*^wj=4}ZV%@Go5gp%35{K+iuRsG9vfOYGB+1;vVu03%y!%&krwsRh!LVh>X^<y@>lJ<+BloM`Cbngx)4MHFg1Q8gRaT-D-&q2&EG;xOqIG5VUx$w^TuNZhp^<z)8@=>6P7hC;L07@C$hXh%1>|3#IYWj}=#D@4QM|R(IfQaCvX^viYivuI_Y$N%(xXi7dcLND#mNQ$r2zFXZn3Q};X5F&%_PF4#(q6Q<(nm4u=+}S%Y5fIjJd{VltG)b6)alYyj1>@qY$3fd!!+NyhPC2X3nXBhHS%*v7BjcfoYWmlJ-C9J=|^Sr!(9gZ3Ec@cHO{er<Q}tMnw689=o#9z2&Hyv$PeMqz@Iq0F(Q8@{YF$ym!BBIN~4nz)x?=NXaftS6t`591)k6*c+=*=lP?usUvet`o-FDN19=+PLM(-kLEzegrN`iy&8RqMN|}+SF|nN!riMv@oAqmol|NC`POLP=4gHUcR80N_VPHbkO-PUCmwyodquhu4We$+vX0&f*n8m4G8nVy@8X?mDF2O^{S1cjsyp>N$H%H)x2zS565?;=9VV{_d^aaVkSz~jx@yPr~{m{wR4S3%qlNW-U9j~O5YNx{wshrb!48eyxuKeYJs^tK|npzH(yU^q*H{02Kk0CeoyYMldY^5qLSsA_uGFQkbTH6?xeDTf5{@(1<>x-Hox=V=Ry8@&zOOi~V3&9Qr&xgv0upoA)vR+)!feV41hCV?+B@p?g<|kk6wv@0Lf7}*m1PPbv+!RQNNMK1;<Ez&<Lir1KBIVfWa9rlzoAlZi$(``XC({zh$ga|p5zQ$&ShJkgGYoY+PUj*b2`<<HTvFDR-D?O=o~=Oe<;Z*l$(=NQaN=lf;&|24Aomqnr6jZ!(}|wT4tZekEd!}Kqd+kWIkSt|eHzablrXV|#e2ku+5+-zCxHSeE4!;fRezH7^`>bd(Tj=VV3i7InA!*MNMAchM<Y@En4L1e!~NO=trC~xD#|WaGNa3ckPV6uA=2uudO)TvH~IZq6AGu&<c}KSi1D0TFw#B)AN=Zei;o(ojk1}Ir%oqP;t+*Sh`mn+lL%I=-b<ImKq(UQvJwhgVlOXO_7P{#6~HODeYqSy#oR(N6UH@ejG(`UW-r}IzIOwAGyoC7khF2@A~#V5L;4l&`Aj4pG5lqZ7Z*E=;Ih0-S5%5#Y~4p)v>C|E%`Wu>YdJpFHhvSFPf1HfsYi#%b=1BEiXhFt6&o++w_t~bV=RXXmcc*JWhAdZZ837!?V^xx%(=8JCQLIdyu@MgM}p3dxUU$9)Hrpi0QUX=fIbgX{RvbPcJhF}|4$WYi0Ef3!@zo9%r#~iSqn7=%G~j9a*SyY&WHZ%GKgV0q4LK}atj55#53t42NN>MMe`A_He5-r49Qz>FQOE0Y>CbjitA)ZAtYgOzxvt?D+RPpW^K=%RTU94PnD5ZH6a#xszHvJGNC}+voPlgg&P6CgZJsD))^hgQio+bcD^nbw4z&HHC$C)a0V=Nk1HyNC=L%Rqx$b@b!B~)zwa%-nCkQ3Y~&E5`UPY4%|X>dTnC`{G}KxnZj-<3N%Yt}C}BEPNGz^t)xn;=+&fKlxfCV3Nr%PB9`%Ua(JPS_`{PCKm|Z>G2PkKD)hjfDf*h5P9V1gM2U{M{wYAjw^urtn*xBBumKubc$=Np>+|U*Be4u<C`OMGa$W$CLvN>~3ssp^yL2^(;lmroXxoO;Qj5W4b^A&aj>Dh7MjQS#{4F!fi1#pWKa*~bEeLQLw*M<a)L55ilT%vu3sgt(LFm7eOmM>2SWloJ6XYmu(@}GMuO5l{Gb->MJ2AjNA?pxZ7z2@s`Ig$rB`tfGcT^wr<cHprO1dp_3*<+RVQf|kPp$zVw4?8u*j1g#Q-aLpk;8KoHOXhmiaqhFD#;^lqy=K{E24jJ3F-Ch;svIxKssGl>m5n452BH~Dfwc)&4CzTyw6xH=hP188XkP%}e?dyOD#d#y>7xX#jFj?@(W6rY8%OT}S5}2r46Gu}_q;>8WV3j^@T8x=d9vgj^rX;9U|Ua?rJuQR3a@Ex7KA5Drvb+a%^>0jd`B7~Lyy{x2fny%QCVOw%8I8tI)$_$dNt&c=+w1WE^>^^{Q~n$ZPB1*Mr6Ix(G5tC^+vK=9gamtp7XNG721mQcy-5ASQmU-xC4huXxQGe*3s~zy$yaL2{3AbokCtvf48I<T(ksVBO|-eL{#;K>i2|lsR!D7zv|r<_$!J5qUBR~E8KgRQn70~)D^b5kD<0mOohy>`5IP{sXK$693Eo$daVr!vH-0JPS(;^0l!{yuQi<5wag9lS~0SekGZzrWbazh1tCa0*0*cRalanZJQQ^4+VF4SwWf(`d6jXsN~8C*j=@Pi_+D1cs=I+=mBaAv@s$Lo5SX?9ulo{E;9FfxB_tkkHIkq+(G5d}u5<Y9*q{9l>ahwiG2E_UVdJiZ5o;tucC5psat&LZXgG1!f1SVPLcXd>bAr*6@UjH5i^F7c7sLK^3e755dANLzo6%mlyj)K@j9uj7SbK_5c&K`SKdRMMOm8Y^)m8%(V4Q}6MrhF1vHS6n8=TqBHh%%-ZKL#r4baI&0R;)ENk*8;0OH2v(jkSYXwsf8sRC>e{jKx>W%k@OmHz)OXZ^ASCiA+Q#)C;jDaf3W1P>BB$EDu{2UDAra;X+Xe0%u5gB+t`Dr5|>Smf<f1tOmJ5CgU)Z(`z6`O3W=?9h(ylHdl0G}VRLU?4e6m{~!PGET(x@MVT0U5oN%-gg$yhVrC!e;LQrk0vsYKH!9~!FOZW9*Yj=2O!TyjBwVvII6<ob&TH(JiMxt@xI6m<PBa|-1<)9|0kMT7vZy`$KG@hVYzJ&Fkv_`6<Ll<(2sVjYxIzLehZETGkn*@imR!(vMB)mYsu(^o%LT9i4Im>(Q{3uj$VIgI1D5d_ayXqsDDL`OkUWPmS?AbW!|`J$iOMCobE|g-FA8~1(4FOJP2w)_;=*}v5aDmZZSiv{R_ovs>i~G1$c*j>0+Dx^@UJ7@<Dhh@jiVkyXjkc0cm<|B~dWMGWdKVGcXJveXAliQhW8Jg?S;{n2vH4HXoE*R0{IW3IyACl46l)(SGD4`t_iWi1fLr5>=Fepk`WQY`#|o==oQ21cvv1ykd4}U>}SmNqqq%p{6}cwd+Ih2k}C5<V={%da^%0Ydgdke6S#O<vt<ij9Zkto)wGg43uZusPlRh5L?zWhL*RvmPns#TmX?6PyJB|z<Mf)BTk6936nMwHw4qOf-(cB&(df{@rP!(`nDKp9SqHW$!7*r1YlKq+nUDCU?>Fq+S1zt1J%m<%9EzTxQ);u!nmtWWCJZ0J!Dm}MuzD@&Z!o$42{6=&x(;#5~m0VP#@$URWii9OrZz{a(X{Ods|4*{d@`}_VVjnQN%PNAE`!5gqFVjLme~rD~b*@S+Z>C&nWrT^!WC&Z6O-aTQ3Q~PtulH>Y)EZ)!**9M5ci$cz`NK3z!{A0)6Yz38xZ=N~HSNCw~Vt_@z+$g@(Qs)E<9)E(TUaVnT(krhCMMp+InW<iW(n89KvZ_~EN9;0JG)#i8Y~?a@kCTg;efd<g2oVgUrs;Bxbbla{m+!Tm23G4?!w;^9)BPCI8Sc+_+Mzu?EP)A@2hCXlam0xt>r6SKghE?R;&Lv9$?fKZ+{93emy@?n_^R>;V!_Fl4AF|AVwg{k@f9zjwX7WCgX8k=*!jz&OpMy{8qg*aq|$99OaOA?-<^|O321}(J1!^IeZ>-&JbBjKKY6X_~E+@y^>%Mo4Y;8ISK<n=m2_syWtJRpU8Y65L6Got1Sn8(_)*o=@r-QXgs`xxoUcd$uP(nl#)U`!n|x}_97XX5@0|3eeEh1)$jVAw~_fb-HUu_DA2mTH-jvuc`{(1;Bu0zNue3B`GAR27H|E;Vxj)B-;4Pt;%?-f9m-7UCX6M`y5EAX*_?+ix!2d#o9b{!e=Ul^o(vRC*E$jVm|rQ1!buui+!lJ$`@jdYH&r7BX)>tc|?&4Z>;0UE#hSmD9{(g6A}I+7Qex^E7k%+zDj)p$RG<muC0Ou8;7H!T;lrvjBqc_Q&&grh8FVJs*w(S9n7g`UT&~wBO1>Tfrv0M~t}s8z$%c5-I`!Sw$r>&kiY(hX;_vZ*Pa@PnH69^kUxz{Y^|J^H_dURu1f9NzFGwKK7sf+Y|T{^^t(5Hn_)*F6>!IPF6($5RWc(=Yz)P8r=|%ISM!!Z*5V>w>itjy7{{Gs5puXZ<AnB?0~&52#5#khk{5lkCj}%Qp^R#92K<Q)5^NKF=o-A^rzV57~aE3l(`|22ul>q2zI7TKvwKTM<LkY<RO%lEJ1_U6s7`9OK58@UJ~w7_xy;cMN4|xyqgKJ`x-m50U&CwOG9@(;91F!j3nuK@hXaEF?)eN9c`{jN4}VR={>6VF*(-`Qa{9M@LRsHG5O@611>fi(M|qOEQdq0hg{02<LPN*4b)B=EM18YF4PCSJ;(Ym6AWPVp_Qh&cu@hBEx8QAwFlaUTRPbV=QT@uH<0PT(M+iG(&yh)ztI4@7;zm-O=h=bVExnXh1r%6J$VMBo&YQ`z;-wrFT&G{-Zo@-q@1LVRdj$3T-5;l_as31I?Q5&R!EHO1!&9)ta`b@xc2b8aHv!f=|t<_d)xsRbX7&z>9f&uIYKcW>o}hKLY#ojE;UnGRj@)SOx^KP{9QF8A&gJCqo^AlfpKw$(~r3Nj7UL5+CPp6Z$tmYyGKgQ5{A~R|G;0pW3qJ#=fX)J#r@x)+_aI{k;=qchu3L72gr{=uBg4?JlGJn$1!5)qw`yv7|G_Lj#fK@PW^oa6kVLDI6DxlEr|{{q4~KiPkqlBml^j)m<z*8weCN<O?~zdjae(K#kXH$ef|=U&>!cM{4e^_;h1&qRFE?)vQG?xEus{I3(sw}J_7s?pwHJ^pMHZSY1WMmptrRsI_V@oo+PE4?B}GJB2YhB`72duhy6|rhR!As36~##HyWI{<Qg7+V}$Gucfs;*yZ$)FXV0V0c*&2oE1)XPX#9dGyV?dMan!&=XM{om{Fz`Y2#x5(l35NKnoX6SrN?V2UHOd9l-*v+Y5gyBv4v=uzE=Xr`7{J7ZRo_B^|B{LWGuaqz9n`}-nfe9hHoQi8+e0g0;)2^N&8>5tck3Nx_YRUXN7<9D^|Jta&&?eb1eq>`3fOz8>t>aTsD3n6&^937Q+!Svs}i9-%o0{YI%nL^>j1R08WP1lHoX@Fb%lzo>R*`4HfCj6?;03aH%K{g>p~m^+&ya6)}Wm&HkD@y~znv_G;>b2UL&piID@nGo>$funZ(v|0aZINFi^C(qmlvITfdQIHeJggfKJ3R1}y^myOJFX-}`C5-(GVgDUW3^&BKvwT500^Z5~j%0Du7_VTorKJ@8J?X5hm6l0Q^=wWOsFX_RpCo%Et3RY_0!X{Hr{!zj6AA?)$vspVAjvScI1>b4Si>I)FvwH}xf6K(U@gwj=RmD31`#;nl;(a<@)%_}EHj2r%Gx~R_K|rR5m4jZ3p+rrIrp9E*_?2($s1w+_6Eu|vwH}2=M~s+YdMv&~L7_?65Q%yF_YzqE0UE_Ihy{wqR&EJwj*+RQz>69K;aNeXJ;)Hyq}Ih;$(3owMfhx(gl)2S{p%OG&`_!Ky?}18o#I6$-r<ejnj-m=l%-yub03NUk+H7bU$*3p!O_nSW(#uK-RPgK@b6wZE|Pa_@ibgW-kGI@qNys|Bb{M`6dIpkpksK>X3f>2)#>5igr?9h4EXh2KBEKqfD=5P$%#8E(}GFk!LYgv-Gl-g7<i}zqqze=!wFK*X5sg$9Xq*(TR3#0{myzuf!4i4yx)bus{2~~Lpkq!XL<#nLqz2Lb^@SL5^{#GE03!1_08bg%h;i+*i;uJh6R!6Gud_+n_?FK={R#(1o_Hygg#iywbz>$h3XuB=VY6Y@fWvU4z-cyFIz8`g5CH9hzd{GeWz&^%m?rng+GJYM|M$koWH8`1(td(`Ic^92G}y^vd9O{WHbxx)g~s;v<H%LMet@i7>#?22s`VlvKTNO;~}@1N5i$kNt(S1l6}+RBvHWqVFo`rJP$^O%&~QWWkgw7(T+H8t=55Wfs60J>?;(?$AVXP_lAU_9svL!J26&95j;MTDK4dSmUn=8L0yJ<gI?~EeaMCSP;LnKLeLWDOHUSrjQ+^xm^=o{?Bn{zF&IeP8<Gh{BnT`k@-2L49)(2}Qb;up9zvS|+7=>vPDR5@?FNK%!5bjWVJ=lEa9|M+N;hm}D0KSTZB`x1&hn78vsbSpV)^AB)m{2oA)@C;o^Tw^Bw)b8&$|IZf7UfA40Ph}J!->iT#o>)gqd39%iFGDjR}~P@8p;5+|O~`ysOeOp=KRB-?9wkz7O_|<C9>V0|8zhx60NBDDQc@2$!r>Xb>{@QFux+Bex=EJ2*h`t$`Vjic9B3QO$66D{A{MvH<|f(f*<HApFq_;oBj;=Ym3aK#^T&shV%?Zg*2~i>0y;kM>aM*rb@!U2u=6-67%W%cUQ1LLW1aLs6@o_EoUuyoMh8thl1W-=r8G<re7VEh^CrYr0^AGJ#6osBfAYYu|Qtn}NJy3A7<CBE|LE;aCM%QAM{&oX6qOm2~7|#}s;z&`vt9vDstwC@P|J{Wx-(zC!Ig%Ylnyr4x<Sw3?m&V!qdcK~Juai4eY-RircVsa9oa__((&{~fdgc!ftr58gc@dnGI<Ov)vJnsqB88TcEd=x_wmjp8Xr>lQLx3L?Y67rm*QM-DXUmZEVfX&Yl}pT=soS+fwnUj>yE+W=b^5Cg9p$JM>fkF{AY`$asx*XE?w*u1dpi~H||m@aKE;Wi0R!FREqQ}-w%Z$*Pe_$zhD#hZ#VJS6ecAzsS1YCUzYfbyd$siR6nj6EdprON_oP&9-XIQlge_^@l*)nk6#+7?{u&KL2)4d-$|x)&}I5);YYeibtO3N}+{7{p7FkeVk2JCv9d;3p|3y^{k68+)uXoBT8zZ)n3=RZd&{i3m{JGxok*YB_%sr5Aj-=~USO79oGl(7opN5rzAT{*GO0^$DmglQKRg?{g=E1P_VTOOAu?#V6{NIkQ2#@4&%Q{BKBUgByaxn!r--zTeMb-BYIFZ(V#y<beJe33Z-!!ZM>!suckzfm;A~R0carP3AZ7GJGGz?e{RSRdYNfBY}`%8+8}>Xx^NLaEXjew`>#6J!5@dKo6gzomLnBq#0;Lw~Cj|V$?znrGLOk1?2?pQ9eZMddz+SvR4khxox7aS=ywwYN9t6uo~WFimoauUk}zE-`}5f$*|K|r;(gGxTchs62iB(KPk7j0JGIV1-cj!1N{gU70QC6iNFY+%9{nM3|_G6J38MV1OAg;P0+s35oe<l9*{oGS&&cw33~fyYOH~)wHY@yNvQ-HVCp!pLa0Ibae)M5IlKU=3HFQG7sLyZJ6ya`@uE|T<J)&#pDZvVjSjy!Snn1JdPS3<v+R_Swz&bKa<XdNI6!!b$7j|D8LJ;Av(8|40%q2p?IQqaB2`B9o2}8V#UXL_khph^_M{(_)!@B_zFmp>$I!>Y_@;Kx9YrJ*Yl9*ea`hXR^s-B?rd7v3o_h;T=v1&;4KxsL$B!ZlVkWGagMOeV7!Yi$YUMeen046`d?tg2Vy%sW<_N3q7%UxufMlxT@hhNnEq~5{;3M6bX7I+?7k$_n`IsWe#SZ8s3~He!#BL|mZNW^~9cuP9j#9h096|3koK0H+w&8vz=eHF}RC{GeM>x631H|OMZg@&vJf_G?3bPCHhE(m}+<G+~(ja!Gt0ZuE8d;d7?JMDKad!6oVN3QrqM>(Njg>FB#n{%128ys5@u)E})L1b9qc70IZ`xKZa7wxv2aZrD0UW9~bQLeX<CpwEL{3@^LQw2PXq)$B9D%OY7Z?St*-PukRFPyN9;kfR^n1uyL|<fBLV|5dpF~f)d~G>c<uzP31dv|GK^7a*q(OM`7iK^kzfP?ZU|j#Nob<r)NkWr{ahgVJb1$+SY9XinX1o0i7TeYM;>-}yA*bE=LV#_2;nLAPU(6QPO$7&{0pfg9NMex_@V=m|@4_5kp!UcQQ4$=?u0?#}V?yRoQ6gVZ2G=X!ou3G}OAGSbB2EHiNP;dYWqfm<o;TW&vOM(Jn;y?jBu8RYnfil?MqDPj-SfGbjHoL~&HSB8%b4syNVfM;NSLH2AryQM_7LX>FOXEQsT0iI6h>%1EGy4`Y8&-!YtSJS^PkkJajZf_|C}<5JWC!1h$*aLqU^UQ5nSuX^o{8lGg0uFZ4>83Ut%(QHS?Ng1If*a-c^LSP&g@HQKJ(rr$)TOy4wPgFy+>kY$5SR#$_n<!N|(AZ}3vBSYN13-GX*!BQA3@QISHyxybP*5iS}lO7@3lbZ8Y$v0EbV+HX1KJNp#SdP2<FQ*H1kX8M;|q%B!lBxL9u@L1?nl3#p;U?z{VOB7Gx)+WUDG}2iCwfLj*be_w+lJO;pP*(uDhfk_ri3xdu>>&W)_3BoMd1MtIO?0dKupW0G?(bP(G-rZbFd<i<SKK<Xj^4Scc0|Ay@6tODBZvMlh&b)GQ1BtP1y*DHgH~=Fx#VPKG7|o>Judxd7C<>RP~mJQ0HJyx2HDk*)<OOTSryv0_G^*IH13x%XDjp76r1s{BV=DO6p2PUuU7$gy?m>sGKh7DhV>YOW@T4BF_4d7p1G|{b^Qc1Ro6a$vWy}8U9JN6EBZAiRzvl=^z_dz#|;^H^Gw#?uWwj+J<~q|SR2clT^@4ZJQO%95|!;vqkK65)~x@*cDxkp5g=^nWPdn!HlRJ#a$Z7lVpDf^TF<^$H)GS!Bd_6iuzT*;qe-&)J|Ix4H#I;irw2hc(p^fJ0?cp`J`SLTlVF?Oe^V${`ts=>*m%1<0#;WK8_1OQodea8mhd8&FJ_pLCkyf{6#^MVb`^<hT?KRp(JXI}i?=K|dEe3vIqz(erfqZ|<EyOm(E<@4wI@l6>{DMAUO)SCFl4Zb#9#~$o-I$RNU0-s&r}g?Ssr?$g93^{oz(GOUWg*0Ux{&-JW~md2VjYUaKNi-BCFwRt!;4_yQQ#aC^7OvI()tl#TI55rQtPx94tB;_z${rzW?gavH1cRbsA}*yu<OOnJ_j&s1|wfhNbCjctIcb+yh9Z1VBcZd9XaI^9)&O<k)C4kx?LLX?ipTa#9sslZkG?DgW7;U0Dw#)*R49!eAI=r@C8g;A+t<lu{K)`S6FQpnu(QA;Kx<*sG*a6!RNV+dYLQd%}ef1iDqDe~dZWmPJ^Lv&5dUjgtc}@U5*o6Pokc+9D{i8S%tlf>5%o%Q%wgiUA^W<tl9>fI44(zsARN5FC`^5He2uPXU$+T>^kRgU?=Apg+~n&hVIr0R}E69MX)UgTQy$=@O#iOoMlS>ySYMqP6kJS&Cauh(hcP8Pds)1!qN21nplt)RlNT@Kkck^Pk;xo^)Kkp+NSfx(S8b3|sO2L^Xr;vUd;xkj!pPlx!Y{a2l}e+9?Bmroci#yriZyHc3<|R_0S_o(l`#iL8o1cgzyz^YKhG%%oVXY;$;=K-t5JP2Xr7FtUKhc#yTnqtsvg`<-Li(r{s4F!o1o)(=p`qaembF(9t|wuWO`SZWUzgb{VcPs(Gc=xf8@hyKw@Ob0TOELCl+YIR|!yyRSywSn3PPx&-X&c(Y1nxdlph$bhXkTADT6M}eF1En1>Lx^Bod?o~)Cm2v06@C~T5soBMipYvm_cM-sp-y_vjnPH^>PMXPTwF(irQPqX@mT$#Ee4i%>te{TaHiSg1>jVCF2v*y$xtN?!0eUxp`cyqLdoxR*>w<xkhVR?lYtZpt!VI}$OH5{pVu@#z0^|iNx+AzM3?m0g|Ep&nQ&)mRCzrI$#ds`ubE9;on7l)j)#oxvyala^Cw0PN<vGL&HK>Z&V7FssASz=@mz1l)l@Hpx8T;|9=3Vp(b0zu0~ufEwISq&de(b@g_8ahU9h#QK|Twff$|=3D8sR_q2*3;F$vs69~Xek@B_9C@Y;3dp|dT{LkH%HhC<*5F}=_&U1h|)HKQFQf5ua!e`k@eO(s=`2~5_jaYi>^R_!O-en2bleP0@-Ta#7?a>QExenGH?9_aD3Mc@+Y`2RehKt4p;*X9%(JYrht&$-d;d6>#+V2<r~Ifx;KHj3)B(28m=#z6DrOFKiNGvTDX21@TTpn>yp791M73F9Zgq6CJ|bBc~D!Ht(gnWvR|Y(pnHmh?{=hJ`Mltj0g2r^~dSqO8?%K2x2`gt@~tQ;}PBSTLlytWT%tfKe+9dniH}zEudlUA>SRkf8Mo&5BpT_`4p?mR#91!4-2jR#mbG(@e+&;-+uQ0-B)jmNc@23(6fx<ldkJ!`WmO7;)WR9U7JH2VbAT7HKdnDvnb)^1BV)%JU+N;M^PFE=Z=-sb3TuOj2TFRl;|e<K`Wc+2S!}0miyR4OB)V6ZN1Ov<Spt?!Y}Dc#g|$cFC_7VJlV##$Z21wz5J}zs)Voe$ybLq6SV2$6#PPNj>(;S1v1pjr@^RJ~aSCoBE*%Y6vc_z_Db`-~&#jc*Q@l3M|fX#@zxs?IarQL*`1zdOd%o&<owlq`!#~$N+1{D2LS~s}!P1c7@pHlRZ;BGJog76!IqSOA34_TuwacwzQ#gpra;`9wt6f!DTL*V0hpW@$!g2B^6TOacu%>adL-_S$$lXo2t&97N}vux8w~Ga{VZHK@FpRjUZY;is&JKIsu&_ty}^4Q=<=73p`h>{l5&%M5RamM-fl?p`=1E&Ymt9i~+h+@9W^xzfjNT?Y)F9By2D2xIvRUo+tWD)aP)CmIlxOF`XrZDYW-nZt(U*vElYAFzyz`c`RINHICr}5nO}~<h~z30Bn9<E(%*|tJRWM2MP}97ax40-=_%a7@(?Yi6*#gHv%7&RyaBhnT29*2I;s>$8Y1@wLS0UJUst1`Ra0aSv_*9Gr7jIW+4(Yphh5>GE?GJWukWpUyX0B)&qJ34`ptuc;0N&9R7w>U|Sw`(?)k4-}HaOO9kLdttd0T@Ytq6LVx_&x-65vmqD@9yJts$bEOHN61-sS%N}gC{fBAqmWE~}oY=K%`s%7JnFUAXid!QD39FU`wS9F!NHT2i{3--eZVz&pG_@T}lgsH1i}3k00>?=2F+itKn-!k1<2|5wVbT#Om}Y_kg{_Fb-}W(KPtewD!J)sAf;>kk`3Vqs+}EC^Dq)(EOvwZz(UT~X2Z^<WM6Q9f0K)C{`-`)>(4AMXKlD|vnPaItyi9939&0QlVYz=7lzMx&3?n?veSsR4^*(|a*#X^0tVA;Ebeyd&(WPDhswwsmzU*lbnnLfsU*dux{Sndl{h(T7hBiCG6~D@4X7?f6mR1zcN9lnkrpojMmuMl9id%-{2CEAm%7QoGf`Dyg`u?I_HzzxR631dqSb(dnK)-2()eA?NOLiy*?tJkYINa-vkfPk#=ZDACcr9(=4Whl1`2F_sok}i&;m?RTXBzayBWK^#<O(Vtaf=1*6a?9kCI1Vm-OdkTzB0gOcePBue69bFVC3))CFrsADd?a&ZGJu+#YM71P-7COZ2EV@UWL$%-+FGgFbY0&R1>ja`3-6}fiPz9t<$n$hdHfaWxNFaIyK-cLk?=6NRL;3ernxA3%CNzJSj+gfP_5aceG96pUM9n(aZtFSi_ACfhvHYXA~fzTSO5)6D4lIz}rBI=ICvGGo1Sds?W;4?0M@apiXBa3??m_B$tjxqgX@n-O}>s{~oDVQnJ+`5ZCu)kopKklU6NxDsM$HqkeWMh*SAr*7!Ph7Cv0{LU)V;KSIj{K*t8?9NsP`zn<Bz?Z@Mrq9X06A`bzxMC14(Esjcv`^6HVgq-A=sN0pTFwa)i0i{otN*lLzp*;b8;$?OT1ep^+|2>6UxBJ3~1V|Zl8l+xu?W`sagO=KuMP{0>z{$!EVLh|nWN06VyWq&yIC<E=d60Us(m9$pla=VtRUy7*-cv6HTLQiS(i_Gj;~=H){J^ycBIsx?{3fJ^#t>2&GQH@pR*bzXfF_mk4$B0h4a}r?^FZR3`n0w=ouyH)U{mTN7-lhy{UxK8MygdBm_XB96c;EL9z>xRlIjL<P#d;1Tryu&aZfEji`M>2W~A5Fp_&>oi|1oUs%$AO@Nf*%h2bRw<Nc7kl<-Zjn>8f^9@5JT*z{EkU}ezosdep8FE@ds<X0+k(v3^8oVH;g=xM?4B5jitJz!RaI7n2bO<myVXjnszp$uCShJT2}f;9Q49OsPLrSDTP3=kW~IhKrSo0GFX=>$U*OS=+(O^|Sb7AJl>$bu1M2!EcYU9be(5zLd3h-OGWm!pMfQvl!WvY8Byc9K(&cU*_Ay)6udW2PWwKE^SC`0U(y7t##>MxBUFM%9N_cxE|6u3Du@JH_rg*~S->|5es7w1=rvAbUBv&DD1Xa>SH4T6CVXBQx?{LqRTEKRT?@3*h*yXGTrqE^<saql3E{;S)-hNHhB3Ct>CysqoVOTIz}*zC5BVP&`ND*~fEdJZ%54%*mLPR25}8!=zi1=J?oh{uy4d6aSawB@rA;J`w&~YA9B=G&;IK%wG?!ojw`$P<NGkZt!U-NGkNQf$;aD9o#rMR_i>2b>7D)X6%(dZh0f<8^SO$m@d<Ca9=@%rXlesLH9hXtj2k^?nqud<GR8BbhW9Yj$juogsqyi0Z){%zB!5ItYvQ_YOFE7oZ80Iu(h5{DiC~TQTM6V`i4!J-}}PdD_J%IGwO;A`>+}}<BNf;c@OrMQ{BM<sR5~nVSirw!WEd&q25nLKjGUD30~F5cxgTWb0<FYp75DFA)8=B5-c!<0;$c<SIcH94NeVP#Rs+63h5FdNmb-NP>jIos=<CjRZs}_msu#_1!J{0qz5{34D3-u5E<a_`S05cYe?4~FEhrGbC_KJE<xWUn4VNqrKvg=9C7B|D$M3VvB4I=Y=d$46y7ojr35jQi_Z}~sJ_HkEwGm~e{DX=J1gX(k9jM52g2!`j1vu2^NN9aoi4uJ9e~5uhDsN_I!BUf*%rnzQba&t<wB&5@GKmNgS{l{EzB`b>d}3x(k2*YF))y_PcB?6$($`Yp8VQT3(~i%;~U9k!Omr&?*P6cMQLuWsg`2ET#j}MnxARoiH-ut!2W~~?rNRtV234<*A-9|%~4#{0-V6&J)n9<*L&FAX%2F0;O6^@R6rL*EckCL*yCsqi}!pobZL9B+QRw}7?G%iaP(6wWjyXfoXPULq}dz0{)QGQ{}|1vwF^U(W8l(RY`dk=sup>3pqz~D%(Evkg9(o7i8){NC{9t~3k8JBY1j=OyGM*2P$}Cyuld~E=9`4A7swaCN9?rIz&UG6g9UT&?+52f%MRG)3M2;j*auQdOsgKFvVzO+pp3ASmgGTzVxU<4MY?8Q8_$=?(vVh!1mqI`82}{82ICkRWPZEC{i2yI+TP-J6Fs4H);IP@%6>dK$CP_reREvlw%S~Clx3Q-w-)q~D=;p!oKvjWx2xP9VQIm4_gPc9g3JK?6FV`@U^%a%g`U6k*9ht6Y%seB5yWMKr?f*LA--SR%=-G*!E7WCj`L;8`2u9p?uJG#LK!?plPUdEEDfjHr4%#-8W*uKJOFE`+MKH@?(TwRZvn8Z9i#dcTGNj2dc~B>wW?L-`v)r-7*sDTJ5(6m%I@x+l1-9CD8XC!|G)GfN)ZDB0~!PV+Z9XMmqLf#B*_>Ib<BG#pC_!)^q+h~(x>~Q>2#i22rI5y=&Ho=KBX0weSQiG&$+~Bq~%B1{Ivy&&15o}>0-`5lb@rX&!?NJs)KtcA_KGhSy(X@wu~9ow$ofYwKK(MC>sTdEk<X`Wa7m;l?%K~-@7eUD$_Gx4RPf4yTzzIP!c7Oy=FrTBN`tdbMLE1nq*AgxAy0N385E29fd+2`kMba)L<AX<%)0w1Ox~d;2^>P2o0_Wqv%@p=((29HGJ=9q|#+ZGE#>w#`&b96H4e#r~LT-00M;bsf<&$&!-OKj8A9(bPhrnKf-<&r-RhJ>_^>$Kk5IQ64H+Eds6u%mG54BP5s3v{hdQO>2sjURN<>`ECmctjq=Z~I)N7C*>-j6hQfqe(L7D+TEXE52M;)6B7u-3DPb6;v_%Nj4GICFt3?#fM~Ra>_$1F7p{obu8JG>|dib;o6lXSYnn6@3)ZEM+U|pcQk8#;!+=RzqcqE;_Y&aq1chR3dH`_aw9$nLzunIC+tz^tCtPi%8s+x_3nP=pIgDWBe7hr${CII3>AXbi*A-}5OXXySNM9`2hK*Wfd9S({OJ2YyOKEemEgJ_tCxo!<@h0aFx%(R{iC`?c{9MXt#m1?cb7S=g_Ys)~_vV*elt9p5O^FfDpuOtQrcl$pi3HzQW#LoB7idca2U#Ple5h)XTypK1AZfAsa-#zz$v+TJ9j`!5!ts0vu98UjT>qSF~!@cgpJ?F<Vt6AhcfAs^nv-7s7F0xGcD$x|GL|!u@k!YF1{F$)-5bEt70-n^d@%ifn^oZzQ1dABJ!O|2Fz+ka2f_*I-3RIy&1u26;V!ow$&h>03AKcxLYU{8tufu_X0~E;h-~*)&0w)iUMklWcB=XRb2l@~1-1C1=LgFR+LEiQ5sDD!?3U?U`85|@=-1R^&IB}3&B>FF7PbI>!lt_XzKo6EI4<!QCjQz*5NQZXoT3H5BMuu7$tE*8p>H`Q75fCU$(5NG(pqM5EA`8og_6S|@CNKE)Pq&_eaJt^DNZnMFkX>w5%N%NN4kL8UsWYrlFJch|s#wk7%|-|`pFf_WOmq#gzlB*gmQ4*=crBhpLU0F|%npd@4|}WW+k{j4Mw_J(bBOE2#6yd5L1^ZUV>|v*a7*F2Lj`NJWT!L~2HM@EfA%TgO$cRlM|-D=u@n9ykT=<kz3M>vme(xi-S_f}`#3`e048J@X>f>}J|OH!D~7dJ?7s=4UhS~i>g~p7?5nPI;yEXe;Csc;y@v1Cs_C_YuxUINT9^5mr2PwS$^Vyr7yQ_5o{qY30Tq<-@Ma|9Tq<YFvh`?qVy_AA@C7<ZUj?!HSvM_w6+77~_DbZrP_c8~>Fv4j`<TK$+h+PKG_W;}2<z}%V2O9LZZSJhCN{&%{0}w;S_f!a2a;$NPsbKk^}-R(o=zJ}8_tvtr@B71QNA&2V2m1_)Gl`b#>6F&Ku8``zL+{9PQ6qj8Ir473sfE6<+TRTB@#*0h6WmKjJTrG4$kRTAm)$T@?w7sJ!fH~tnta+PsU&zaBA+yOg*Xv@><PCMQ?D(fF3?}`FSzG24KR3RNIHruF%v~S6GWx3+IDA)h;2?6)H&q305G3gh(ROE8m6Va9m6mAYOJBJOpxt++uEqHZ%dmMAkp7jK+Y4!B}dwT<A1Uv@Oj(7k#XZmATaAXHBn?q>ZoY=zeCT2P+2okgkaL-J)*AcR#Cl>K(n-PleCud99cB3Oe^>KaA>yJ66$q8P7ki<16kG{LyGuf;F0rPpug;Xe!2DnrB7ThhkQSKa_>xlKH%JGe(CDZ-(QVuIjj)qFPX>i-k-<A?38FcpxDGTLMyq#J3@Qe9iD-Bb?v8Z*6qdWbdtZZDrPIm(((1oue>5Mr8s$`d|GWiiyXb^d<kfCCdkW;hPeC?xC}&3vNq${OId+EEd@QE`7pSFWAx;miKsDLS#QW82N^?R?A;5FW+<r={ufqo$~w%AC=Dis<T`CsMu{@k$BBWPausF__C#YR3fLm;6n&Kev6W8Uh|>9-?wx$#t4K&D81Ze!`F~&N@hQO@`@AwleljF9Gvg9$D^x;=5yEX>%~{Q7J+asa0I#wcFkyLDAyISd@raE@Mx-z-FLL*(+9u{nOWKhn5ieO)5cENa_Ze>l~eb**-}q#YO!i9$yoHJmNmx<9#y(U%Ng&&f7zV%nq<r<KdObFsa!D>j{?(+HV+!DO>@}P2exATj0$WDa4H_uMiFT$-O6g^7PD%FwG|Kb+J#XQP6|vNskdSe%R_7;R9gWKq~(4X7*w_IwTdYFlsmlh_M4!vEU!*bY^?slud8NbF{=jlbcch&7{+YDYhiIXmN{Ak4!ax&Gq?LrR0~7lE4gNI$RX4annE?iyWG4JmkSVjJk9q}oT?vdaU3e%wFcP&s2gFbljIHSRs#;NPOAWOyv)&CzrtSG7pI9Oh|Nu7zj{$G*1?WxtpF4}n&mAOxML!4eQsS?9P(P&;jmN>1?;(C*$ULIj%=ZT&qX7{+BsRpF|}N&SRtt=$CRg>lQML%);4W~4YT9D){Mh*!NKf+^J9C8ni!ZEXcnqfD_j}4(CE|=Zx{okpUoRAoeffHA5SbIZBm4ycvr)yhSWVNRSX)Y>0b?73_SzYjVZYA&e}QI6=4eAmm1c3JeSy1nU{j2K}!)NHPRfKis&p@OmJ(Uu9}MISy!uyg~6I)VGm|GC92To9@#t?>ZoGa3rqUusuLaqnpdAT<kA5NxCs)mARIC!AOYeHxIh{K%YGCoFjVnsXW|}11OXGOogSk5cZh$n5-T6nd=1sY*)BRA);bpx<*9H+%O+}-m`3Bs)CQ3RhNffH&SwIAJZD^%x1rKh%VN<~w@GjU3u;$HyIQMsAg5MN0n#nogu2~mzb*W#WdmYDs*IXQa5x?uSeT^=>nRqt)M{W9$)T_N2cLu{vW&LB>QGqB`GY7QKCFH*J_c&#+sCNd3(75s0i=x!ALE9SVxK0gp27=uaRDiWzU^jgxzQ;Bm*^S@)Bu>^pb6T&zP%y5|IUFxAkbuqTu|$%y0KISQ@j7&t#WT_0x?Ec78Y&I!qY~ueVCnDNX}IY4pS4##;o}5Aw@-x+NnvqJ+?=4s{(Uc1q^&YqkPY{Uqhy1>eN5fZhN)REelj+)GmYE0ZGeSNfbu441-0jRf!@7hi8=KRK~Ygt){BBz022@F<DWWkF*r^);H&(Q~FJV(o_pjtdgKrIT-&TnF>)&v)0zi^0~2C<r+7_XiW_ihFbfw3TZa3Vi8;_Mt4@bWmVO5uwLDDR!3?xIavFwjc>EbQ0=x2vofj%)QJeK#LF9^;8LZwIbc+2MT|4JH>UlKs$!x}r#*;Jk*K)vP;ud*y}!fw8wq7|kIj9;zqbk@IiRy0DGy*j7BpBhoc9#>PWP{U<^$u-=}~l<HO1*p9qquV2G#4v#}?f!gA{t3re&X2nxtt0fuzhv-KbNAG~mf(GT}=PTIy%36mOH>a9w++6qMGlHD^eYP=enTbc^Zix=J;WDy31FoieG@`v5AdxEQ6o`$5-sa{Na5_ES5#u)zRROYM{<MThB7d^!X-Wy=ccSeTdwf`(P8W1N}=Nh0b>qjX1hbFFnE#E~>;uG4wIdGHv}Bw!#kkjbP@G|_>4ZJ~e(z6VX3Bw-*(;9Q_UBoW@ureaWRwNF7FR`E5AVG4thnq}Fmj6(*ZLNHK8@&?@@!zx@^EN<1=Dn~1S?qAYZJ)@yAHlxA?i;6mO^udn(v7LO*&FQ(o->xZj(M1T|eeyo`&&h0u&>xJr>H1B`N50VreY7R>_51v%A1Bw0yh%?W^U?V6Jvf`j_p_hE2%YnqNMggjBD1CBdXfj5lTAV*?wiW@t~vYBiTi_3*^$}wl25|;@@I=Jaqu04Ty%0pqKrtW{HHUv$8Hc#BF{xg=SQa>pJc{%H-S8QJ<!;(<$HW^zI)&PkiRCCM6QRIyq;VQ-&6VX=>$GN33Y8o7v0-+cY6o}uYRaxxXG;%00aO8vrqsW92yA(;%GD$rD+=J(FZglNYhD9MGE7EkSs+-5X&&*h$G4X0T75_Gywpu(h|FeXs0%|1-R6BlC)2c3S)t!(-T3$3wv1jt|MD-yJ{T!ti&gX9DJ3aI9vVHg37VEjF51RpDAPQ7-uL$AJVLkBb|SFs}``Pg$oswbKlTC1z&z?^j!3aL5&G3{!&!*+=hy2@C@DmW%YQ|f!s4J!P>vQuLH+AxI;}7$@TZjcgRtDv<UA*EveBGne5Vxr>R22S#Ot<V*-u!;4Mv2OFH|^Kr+I&3N4kq2JCkBEZY=)CvKvyX#K^}Q|K%x9B34HYATRQu@kfa5Xb*mb=9X$aB)m_XLZdST{2o+=3snkLM12{AKRZZ`tf`R5-rvoU0LMUV5>NQ{#rR!xSxgDZh0z^nkB|DsoRDTu22N^J!mjpyEXPZ1^Y0zdvAH0kRAHn&A2&dAVH+=r$sF){_yfxrtP%O_Arz)3edU;zEvbQ%%sko2XKqwC3FR#k2hOzQolg^cQxFt(+I4|RliIyEi*$8H?By&3(8ln>6ry*c<8NqFP4XoNKxT$t@X+HnJLgyTye3p7}~q1F&-IMv6m2+m{_SWkAjZ$<+}$=^X3u(HLEcjK#xL|o+vWH-%eas$KUFK@geonX}yp60Q}iaaK;?PoC|z9#KSd=tc9REu!K1~Akg?-`zsXG`Qs?7eKl@xeE4}P_%=MLn^aLgb`|5dFtHM^joT8jfVKQ0zJ*W{3YrH9&Y15Qe8B-@$@2+RC`jV2-Va?vUZF;n!?TFz_i+?1h|}QpJ~jRm0Dh&MemNktxY6Z=SZDkx9tYtJS$l$<(V53iJ&+u>B%q*Q0)84O#K8U31*n5-18I$SjS`7FRa)J#?{fiXN~7m$5eyFzy;(N8vpy3M*pzE7_SLQ$&5D6xjS3VY93x*v8@8hZ!<D1rK2isrm)nJd<~{&umIm3TYU5|1VLjcH<9Op&z|iJeor4UU1#@-U5*qD4&#YV+*T4h=R7Z@HW>^PPgZ~rjE~cbXJJoJGHR0qs6s7|KKSc&guI{+ObU!%Wk8$2Q{$zonH<!?Xk5b^sfBIuBMWr24EXUti`Xe}#1Ie(Xcw}f?HW8R{&COYzcgE0)vOQJt)=1an=o)T1R}-*)b!V-Cd}`nC*CKQ=VR#H(((&NJ7p+7h0A7p{fVJZ=Drg;bgk<!)PtyZ&!qhmU5GG5+t;k_^xB*fZ>-vs0_-E3Eqs}2&Zw<Q1j$(e~RI|wWw@bhnJL&*3>GiKkB*S?w%SPWL-&UjoMEMD|<-(vh==mS?Y36g<2w(7<I}(Yn5IJv5d+z!q2Q?jAnh+=`Ru>ZQOS=T)QHus=Hn=*llzDi_1x1(Z-(VEMKzYdNi0iQmUObF2boTUfbVmjn&i-<jXJ1%}+MM%fOtqmHPPx1ehB^%WhOaPlx(X>u0hSqRP>jy1PiO`<59%G3%C$z@suX;JBB#xn3@lNS6!VLM2$f1K82SA{AajM}`1lY#s32xtw&D=*-xE;l6P=|!XHF7p0b{in-=$+#f2R=4pU?YgO#-BTo=G0h3@75kV6h0LMhEIHIcDF_bC+S%f?C%_T$ebYBcP(ZW81*KXh~Dq$<#XMC2NJYBWSZX(DawzrtsSoN$7>M!ht5{BtpAf6lW21?7>5k*-cXSp6ypx$Gx+*q9^i%@5zv&_=|tLji=4#kf5cG&~CY8{H=yquqcg>KhNY3!7@jrnB!vCAe}2^(B4VSN6I{#Ii-&kA?TEfx>_g-X_O+4QASAcZh@5p4XeK}nzBf`+9;b7xW^<wJ~Wug9IM98l{QL;F^@mRoBYZAsm@vMQ7eVNCIf|%yy`^>;{aq?de)hB)4r^C)dS%iyjfl}w+tPDk9KHg<=?64zRx=7*qNJG=0l85T65Szl4{CyHxzB|D8iGm&F8s(Wd~o)jb}qcLou@JwxVc&Zmx7>s|xx~%UADy@mzj*U=?Z!W$^Jo7EpD6M0Bf8uC|{Wa{raXoVsW8q5sp(mZ2n<r|>Q(Vfa5Jk0V8LvUop-2dmR#=~S9`O3-MWl14M(3-KSFh7zxc5rT?519-AAF_fGnVU|G{D3|ub%34F-jxwIR=tD<kfke3rikM2>V0=6j_5v}8=zs4ad9~n<kWS$id>R+)l-XrFJ^;F8LseaD`><fXlVXt1@=qCRLMRsNCAXX-6s80;*kJ=|fNZE_ZlqQblXvn+<P;{46`s_fh2@8Vd-)hSPm-aF0(erW)rH{3Wy}?ToR8PYPzA5(UFg4XXOQ$N9<o|7LwgGtthM=|&oZ%wr-T5y=s#vKrXWnpLb4txGr{gh%MjD$1Qe73PtT+25od%U+`}5%C#+phT!5l%(|eXN>kcq8n&z(Dcb|n@fY8E%8S$tKd+;8Rqeo4@i;Zo~J>N&q?dlEtZli;KTgJ^hJ2%Qvbmu~2(wRP8oRvpDXhXu`0aR}=k0Aw_BBK>d?iXjQ&&EpLDzZp7mil2kGUfN6^$jFj4#4;t>wKMTBC#l5OrUZZQ&3YGh0j%8bh*Ze@A3k4RmV78Q{I&@H(&|V5S6W<QP%zi@&O-DI%4k&1U14jx#2aoA;lUJSn=F3^p$5ogd36NLqvNMv0=L`=$W%hF+N^5SGa4<?(Vu6X;K8>_M%A$HgACt#dkw6Tv8MbnPSklIVNc0tHwfNekfdyC28ixLP(lA`y-G-Y(?;j!3V$(blVl>H5N334kRiHypSs(UZkWoini1SD?70vxWM4bcNLp#4p%TvhH{4MkeN<<!2)8Uz*@bg%PbEJaTiKGVGbq?8_vMoLQD_q(ap1jAyX#fO9zAo-e`0*unNo~XQ5CzJvIb>#)?La&f|Qw^hA}Zkx-3c-Z(995^(P<hN~{8xp#-}hhLT0Cn7L@@rN4~A7nt`{POin|Fjcml$Cg|D88J4lwi?f@`ZTlVkR=bkC<JBiw(ZamV#+>Pd#fCDsvmWFT-eu=?<VcI(QWl*K*6vNX2Ab^_bVC{u!mQ0=#&l&|eVh+pX3kFy%wID}?+_Yz4VLFstRR2^%MYUzH_Q`~AYanS{8#>G_w$Ucq^al~O>r)pBaK*MYWil4v((E#QgUTTn<x5=1cx(gQ6`!&=){8;geLkVp!S(o+^W1JY#(J!}fG&V(p(@19&T-jh&opInqdF{JVrinH66+!_gax<-(+*GOt$Be^{%QPG?wy^Sl&{-pIFFhHP>;V~kp>&L+=l^u;}Lo8nd_MtdiV-Y|ElPkpuF!oohwM#I;6sFO5p|A3$dwSKDfTTA32qlDh!E=uWy0O%5-$)CBpcH`s_jIU*KZ<n*2X)wy=KNc=S%a9s51uwmIpwlkx=;*nGN6_agJbq4D^MW@s{=h_l&0kO0O#O8idiT|S=#FqefW}c0z3_~FG!<vSzC~0>)$0UviLiONtaT!P>OXo7;*oR-oLw+J9>bUkylve`0^tNhbptcO34<@9gMkFxCu`^bU7|fM2y)US~TAVoc=PZ<ueDJrJ&6>(`(H)D+y$x;W~jYvYRTp*Ml5PUto!B?gD<WIiIp8@ZVQN_XP`Xd0UpWcB3(l`yjUB31LJPNb&@?G$)bKgW&Wah+=$IoFZn6njUfDT7=W-k;`j$dmgmjtv^S26-P~Vbknu!;j`D?3br!uRg3v6Y8fmc1ye`WcQguV1mEG<CZHlw0k&T{2F?T`_r67mQp!N%0pkqHNx;VdlKS81?{V^pAjBjPX?uaX?TO?zKDh<q>wnfcl(jP>y4NAwms*{ymxl`<fnxEYF>h2H&2$OWt^`ycDGWStY)4Ls#M=l7R7TE)DeR;M>Ht;=F}T>1g>DlKYcSMw82*$}Jckgict~602s$1zBW+JBBU*aAKy)p71)gIgM2MA3r|oBG3!@^1A#RR!hQOG6OYv0-Xl!%WO>Pss@7$i_AKTiOJhu}UzGfxqP*97(bKK#*o62_;P1oWtR})WkJ*)|xBCC3SDLXhS$prj1S`o~yIZo$K{tM%QLj;nwm!@%$Li<3+KBt#g(dOka5~h`?$`(qn-Xmkb^QWU(RNh_mj+M^4J#)-&P@zzTKXk!Km2l7JqF7bmL(8ik4Ux2?VtuwuB62|G<+9<P3a@{PqJ)PP-I3a6@_Hi5aunF42XRA2s7de)VxrSlFRsb2zLMY5cyUTdXp;<G688Ln1byqsJ3tfH(Q3$bPuO8e9$*>BOIu4nKAmd4{8Tnw&$!16x#Bz>uUtW8qfox#GrTnQyq%~HJ+BG2H3-<5b{%xsUk3}z+s9b4+ZEKrYqAkEL;g?&Zy<Qs(mcHMitigNFkZXpu(SD2O|Ijb69Xm(IeA^>KJ=vo%O=W<?v13f^CR(^KPo3ajoRX2*dpKNuS{qfFhsp9a@-42S~@;Bh$1ylM%``TM(F#vg>o78ovpN9p*BdfO5g#`VUfw<$Dt)l>%FpZ^Hsm8^(&@~#6~WT0V)(o4B!rMHVa8H{I0+wjy6C7T9RSZ=VU$^Hei%*W@kisSzUG3iYbVACPUFh>ikyavUM*7=zEunuXb9xkrF@df-`Cpx(U~H(N1m5m%yp(kBu(dXWgf@lKFdqUPqHmgBGbF)EW{@kP5TcAp-X$lx@S`1o62Uu0FMkvsV}jV}Zidrx|7XiBTov5A<%R;I?rbT3Z0zW&6>2msRm`#xGOHwU0mZ2n>6|Ca~nQxz%Ctm&w9e21!ktz(m3@e@Ati%@$AQ?JxnXT~Xl^?i+b$(dUq}lbo*b>C%sRa!8}jU&V(*qCB}S=1`qCmd+=BSqxvL6^so`&38vL_Y-$%$pMokX4YZ!Hhhjur!4Ftq=Bu>!ToX##DX3Sf97<dzYi>sXWP{@7$08P8C2ZoH)#*V3omSOdD9@lvXyzrZ7|yeMpaQz0Z#MwO0Q=7+kpPluSr=Qx2zpBtt(>08R;Oe+b{u;%dh;gBPn2421Cok%EsL+IIzPsZ2foKkZ}&rP=N?G(pOw3!h1pN+4>=7e8{qq?W3Z6p_H~bKY?G4x|Y9oS|Q=VjpVidyB>(w1q@tiUh=He3y)Zuzsp^Uiq68EAUy320v-aBC{?h5jadOEXs8%V1bx3T!(e<D%s0G60S@5r9XCa9N<vgCidA0ImYB(Mt|=7fDNyCD&!5UTa!>0rK4z-BYkq|U7VnA&lW{y;$W}Z*S8p^f-7Pb(^PAHoUPc?Q%vv?LFFw^SjYKMe2OL4EJcm{jIP~dnn$RQXQZ{rBx_@MrHnSW*DoT$@w2sFx?fxJ}iP<zJaw_DJDb3M7L-@^c;=!$g!;m*`&$?W^8tFEvS*mjGlTD~7f*deXO#TL$+3lgDSc51!ht2ih08F+nG6Y@srKRV-6vI1={cZ#tVRaA~zpz+5dIg-UfaS|8(<|Kb07TdaDd@RYvyTM1Ikm+8#~Cz+PrP}nBC)xYNx=8*wqjb&XRu}QTvW$Sa_`S{byR0T<wfuavp0TNtpsU72yrqO_l&SPcQ@ygSUEVcwxRZQvbs=4wRj89O00Olgl)`iz+AaPM(f>CH3&OtAa^AdcMvMQd}81~==SaEfxm^tTrR+0B_>%vS)q|2=6YKVK><RBfc$W}a^nrl4uOi0?RN9*<&jpzn0i)oaWBgfqI(B8C%Bm5ga_j1o$ZAi0Z@Feq`Rk&=VX?~XmY|R^EXGn;E=hlg`QVF7KB3hM8P-o&!kPIr0~N_Hwii&_nvaF4i1ETJ5GZj`*0rYV`3PhIg*RO|506@n<gS1GD>NMdXrF1dNjB9O+32)w$ofP81%g5U<y~StD92B?uRAv6&U}k{vp|6!|hX@_6Nu0lGcM<Mq$t+@%E)&Rvn)|#z<!vBt|GcnWSqg6B`Nvl}<i`J@2SXKRtpWsf?4@_?-$-XT-JU#le#zUv(`@a1d#q_01%*Yn!aS2BjpBaxxAJZegoC>I4gIR*<v7-pF%tl=~!SK{LZS;p8~e#GpeCrO3q6p2CiT285d-r%H#GL8v-=?LuIa4%|r*-nd6z{&TQO?I{%P((CMHN&Z6$)m?t=aEu0bJVV)n7949cc@sB`+_3YpjMzzVElnXil%v$6U1Evk$(e|5fLH5AtF)0QIUI>wh4N$=0z!4o48-ZCY`b)om()ECNTa|gcJkH48Jm~Wq9Dr}f)vFO=(0elGxWD{CmoV7G#Z?Tv&wE+A;g9SGW%=|=4Bo@92WFw#Enrd0VV?*A=nV}qbV_Nyzzjd!<_A>)$-<}Rgk)10>D}ekw4>fg(sj6;_X}^{92Lu4czv1yW=tV;3zfpYglv?Ke-Ex2Z+$X$SiS&&Wldv=&HiK*NjV#(@Z=9>h?~O8YK*BfTurHOR6r=DlNPd<b4=lC^tcw18UgSXuHkLlb34*3S|y5xaZqQygV%!-kNHmOol<BTCS^g44@^lA2*_zQXKb0{^Bsf9ZrHDZfKVMG)?o}z>xVtJPb&A;bE+!9=a7+3axbhds9AsBAc*aCrUC<YW9bJBtkc61AiN3Fbqe~QyGxlG+YK>I4SB@0PUqJv=-RHeee=Ei@F}6<IlK}1A-!V46)WjZlLlvc++@(=8gyY58V(*ZW0T#YR$2I&9zBer0r4WxY1L73xN@ggr@C@dl#I%llh4isZr18!kAWUrg|$_?Z(|BS#A(3WTZ-Zqx|HH(=gyM9}7L`2f=;NT~&<iOM8p24RZAj&^H9ozpT5f{Vi&tnsm8VE!^in-|EiGkB?Kl6GvJ|rZS17vk#=?Kr+Jw+$izV2fssA49G$+#gzwP08juZ6^V3%oMFA&!IH<9som6x0|er24e*hg1CN|n$++|oppfx(Uxig*<Y#If{W)kNx|}r75dwX0Vm4^sL3e08kOl&PHG(EAdk7(I0CqW-7h_=+SEP2Q{}HgCjr}<I(at~aux(O8>EmtafEcVs4&P(AG0gfaO%%Ws4B%4ab9L2;3+;AB^-mx_V-jK!K=*M5qde7jrK_6!yXEEO3S*brE*OMk@bo807i=D2%hOdhVvqmwuO%3dcf!bbq0l*XA|})Htmbte#3X>`)bn8Rujw%;M~@+a%q1y@VsL}W_?V%L8LmSw$6z0ZLBE^7Keos99+9-DiRCf=5B=^iD0q1YU0D7@EP=HC&N?RsdY8mjZXyfWx0g|a$vC@IWXS##<Kr8ZLOuZ3^nc(#Ub8z9M&4b`=*Ir|^e@_oykOXmK8`Nk`54%aHE1pymB*)PtCL+t%M)N!8IubLA^ubqy>n>eikb!A&D?j}eg!|gn!vR3xZHZ84bPji89s|cfNo4}*h7(~moy6C0F5Nl{J}7*v~gNM(?Xc6fQv!Qpf?#BF-WVlh)PWw^>dafCt2z38)@+iF^dAs(}eitJBGVjt9Spm&fJHur|{lNSx-XwDpM6c>r`DzC9kDgnC9Om6!t4^L$r<xs=lcj<sd57$Y5y=Lo)?PSSCZBI8UHQDd73jgqj@WVv)Nf+-e5L(@__j>*9irS?RCUP@bK#w$NS)Fxl5$CNvZ~tQIsv^QbOcbhOh11YJ9n*?tlao3IIL;XCAD1lV_bx{gsV78W4%w22r8U0y5+>+w{@2!y}aiJuM?v>RPZ9d$AT><127&A;rm5k0KpjP(>A9Ju8EOs~*YMDJ6`K44gr8{O_*{)ZHat7?h~tA=;?H0o?WY%>0Bp|MCfcuBq`4x&t)1dPnQHFUn$-*8p_X$VOh(2+)1A#wXn_ZpYJS=3;jCV})nAJWE5By=2_=k8dxi&<(??DD^yq{L>Dc&0%|U}!VL`iAa2WHUepEBX<$2oW`P^v@7-?+ptU`lt?KlOP~C<?SagvX3KU7Zd?O+>n~YkpQAH7XW^qp=wFR7KO5+nQqBLr}$*2U=K-$=)pnme<-&5!>rHP$?U(>=is^rxRyEw0(A{u>k8LGpY8&}ME8(N@l8>n_bKb&e96DYAsITc@CrpNl?Cr6VQ}w7Ew+2Ic6ir>MzPZlVl+Uy(~CltQ3@_bMzv<#cYuDhh8Vh|_n5r8F$MNQkL7yhE95<g4tQ$9hXDQ+%6*)4dv~Zg>FdbAp}ZqJk2(d{JqW9~vDFbCR@C$r?7EvnC>pWiYV%6+SvbL#fydvLd6Xf)V)aeS=Og*K)1YnQ-s_cYcCU2q-cM10cF=*9pg(C)h%Rc9@tA%Ixxn9ca8CBai?%QpCH6fM+z67v1NzPCE5J@=jU+#LSVv1oPyW0?G0Y)-rN<{h?kVi|3eS|Mayn?7^z=>Z67;aW&fJV(^BUo!s)8FzK<AEZYOv~9?7u{doSBY#%%(pJiy^?Ig8ni?zs(?eSVKmJoQL%Gse*OD;toGFFy%`Ly|VUN%`aOR@8(PuNob(2J_lo&1c#qTtvdagSOS<~!*aGQfxD)lhKSV)+1--DB>{DsR-Tgl`~<ILS-u-Q{qfuLx<1%!oyQv|&lJ%X*(}5W3op1UnZ(GMN{x@(wc`_eejUHdjM_R9>}pZDq~&dzk4U-O2&=J>#Uib9u&Nh-t&%gNcIx@&D`Jy#K~<{@4ENpv?hEn4dFt?7)v?1|w}Oo@P9e+=P&n0~5%LT?`1S=Jg#$m{_#L*j{nyr}{JB5Dn4}1jE03rTA-ykzh<ChxjQW=CwS5!yf;=^M1X)JQ>6g{%fDoiR1FEeg?ej5b1i|ZxPd*EA8uR4`qtj_J@?8IeQ7j1*c`3yoxXu0C!JA-Ca>_3}Y*(lah3VZIW?GG%wjMD{iEud{2f}R&jo%T$3QYzT*}+dXk5Kra$o+7`W?}7p<BDv*p$tC%MqGqw>=^b!Li2tUcg^+jl2wmlrwt8JIrOthFr;MQFiMIHtjBV<8ma;ApJ+gN;A$H>{Tu+fqYmV3F|Q;MTCk{LOchYU%(#dwDcJ5Tj)A$S1c=7H4(vy%)CjKB3fO;<UASawoNFQZl75IxZn_1MBf&t^Ii1fmZE4WHaQ8q<H6cWVC?IJe)UN#kJzn<>Uo}UXZw)p*bj<T25sUAZDx8_r->y%)edQ#l6{6s=;op}UOohZZwHQJ@HibMyra?IQ9wq$5Qpy8ntq@<7`*i#i`^=||vMy~HtB+2$@lX{@inh;_EbwkAA_UUctocNA7TIO%$vdP8TQ!vQvDV8Kx&k-GDo!}gKgvOZnU7E8UvTqI^3<06A(Smtrl2g6F@H^JPD2-Vs1S$hmAdSkIr{J5Bfj7&Bw4bpCE7A*0>*^}bI^WPrZlqCmH~zOYt5tZDS;9RQUsP)-~l;yZ^d08#fs08@4d7d@4o;3Q2B47(JPoX%lhbBk+9H<*QYj+u>jVptyD@<c8R-!xT*UF`>;GMr^n0+Xv`WHf!ESVVl#>Ql|{L|!sK-<C||Gft(^Au$UXRgc_Q4j!wgNcEc2$HS<MtsFg$Dyff6=PNnQ`A!n^_VYxm7bfne7Re!B^VVhX>Q>L$L}-EKJqUrRutcn#8~SXk(#^E0SCSA*f2@&f|jGEo5zy%qcq1VY>IUc3QNdMepI4i`4$y;rY-icvkmS)*9{7+5W|(~Mz$l)bivKBAX$UyocpeiZuVG5PB)k1k<~4wJH@<%mJ^hI`3osHy(hhBM5fTXF;UxUivGa0Z^8`VMFqyutj20`Qco#T=F`Q6!Z{VKrdLB{`4QS?eN^!)8ed+YHd5blb6yY<W|UR`c+^MSC<YM>T*CP;c+4=!%r5I>L(=VzRB$qMTRnSFc)|M!=#4gy8_zGa0Ys+q%6eh#s2zA_fCalZ>i{Pev3Dqb)C@UbPTqQ|nTNrHQjpm_kqF>pj?~rj1ewEB2L*g~0KV;H}$ZYW`G#sIf6)CvddTC62z`mHsyR;tK^Mjl1x?l?QU6@WwZW&v3Z^Ql2%}QCKMHeT}A07UdiM$X5aQIn!nO;K+g@={NNV@*sw!tsi=`83zBT<T<qsw-ks}V#IbFnQYp0Yim$;Q-v|)N<xSJF$7);GCKk|+0IaKG)9$M8^^vFO}Rxk;HD7DpNL7Zb245gjJi^Tn8}7fH3(}}L9o?lPZNB{;rKQR3|<t%rNV}}-wi7S-^{7#WY#h0bruU!oF_4-Tw8S#s740|I>Exoe*3xnSX%*L!X>wTFCMUP!mR6I|0%q)MB6E6_9-YbQ%>Uh&YLtc0<ipvD*#XQ^8tANR~qNP7D0w#+Ns0=4UL;GUfoPJZ-4;Gw(7<uOo~HGT@XEZa)|c(rsZuA2@#|zdITzkeOxit1$6M1dFSH79IZ79J!uM@jC5pP;6)@tPXY^ZN3NH%UY^*y>!gQ=fe0>T6O8#}*}vnVTwg9YB6VH)YggMiD{bgU$dUCcCK@A@I^zm;zuhONM;G2N9eimF5$J4TOYU_HX&4En-1;YFm+f)x@FjTDmoR>t@{pH6V^W35qpF6;KU-3lU$Az)Vk3&iJ=OVOaln!UcUA@zSaWf9P!6TMI3xsvR~t2W{X1|2cCl3j(#i_V8df~wU`}E#V)*FtdlWIJ;C%qdu;tz8=wQU$PQYTI5)PqibB3Ovo^?AtAyRc!Gou2u-248`1zy6Cjdml*@$UiLhE6FQq_8|*{x!iG$T#c|LBkp}HvS~gQDSj;JvaV6z(rlQxs`lZo!74;TzBlC{7?(02nGp{mNd^D)L#@e6S<$ZyC+~0G<cV1$X6~|dGavwiXM*!BusT?krcThe)V;3{7wah!N0r9ggCgaNeL;~xw!!~p^tOSUS=h3aX5<{4Mp{l5G$M*aFGQ1${5VtZS97>Er`E;g$*jSkymL&$$*6P*XUX;aW!JK<)_~b8igw5peRQXburJxL?3X`2lu>And?rsK^40u;P?@vBOnng<_}oFX=ehn2xjOt=oON;WnwWCi%kNNM1QRPN=F%I2@7y`K+rX`2Ni(Y*SS{kq@TZ8ToE4b%2G3WL{5-E0^TCL{2XUWs`5@+ew}d`wCaSt%Q$~4VpTAu-u>sPnY`IlD}ka|!xoLBA1l!_y@jf$wRf)1Yzl{#<||BOzk#HFLqaTu+q8|lwJ+&}5w9W~0tqCc`NyQSNcRZ(W%;qQ9iRWMiVlWX;F^OMMfTbL@ysDXO$!V4tcF>6!UwHPp66{u$B?ISM#)peJdMl9w*y#^O|KFT8(pJV!JWqvKJb@<Z;x8;@4#m=_{s6&lM{o?%mZCT^Gb??>NXVG`oLS!AB88p2R@g>MvC#T$O5Y46QGSZ9wl+bsSsAoukkYgKV|KipsMLqH~W1z0R?PNqW(Wyp{R{S2jDrIcd(GYAxr3MQsZ(ov!`uEG|S@z$3tE|@luF!sTB6%!9u}F_!LZR#yw}C=5$v3j{ZbMDCXcal}c1r8|1-um{g32AhX*!$y_x#69ROisH%Y$+Nugno}iEOZXom{t``o`00N;k$({ni8`BL<KJp3djC73k-Q#G<qW-`r2;$u{0V0Af#*Gqgj#u~_;Y!ePb_s#t!ux_<jEK^#x4pwzPC9C*(&w4ARY_kiND1H8MWr;0ClC7Vs-TgbkmILH!9=CN?G~IZcf?$cFMA1_Xy%6($_}1!)pXNj-gD%~^y;pvY{2yTFic7M9Uv|-O-#asw)MbdyqQD2!r`*^$4}Uf5&PSg9S87WM!B*2X<0c_@vjkymC?6bqv`BSfj*C<m6rYmL8N%lTOF3Rt$?V1ul_d+@r88$wb>BL)VARe00bFs_lq9EAq12>1bLhx;6Fp8)A0>LO9jKA(mg_k+4IdXs?G?zvcP2p$gu^aN@55*<jQ*r=)K#|-eRC0xakIXnCu?@der3wT`Ur>K&mS3CSlPY2=H+&;iTpc@`<S~AXdj<_w69@lH^;FCS~F1F(q(vocOl6>hBx*SP|EH?b#c@1vZ)R6}_?R9E7kI{%{}q@d!C&sR!FWXh^`*QlNwgDZEg&W?m+VlWkgB!xLwKi>}UAah^fO<0J_;rT4fdtTt*??)Zl&8_x^p!H|nn&@#wn5+bUsi@79%TeRl$y{Un`qmGL!dv=OATaxD(Z}BsOOa8>AwWsvq@Q0P!*6lvvY(F#ad9;i=LBUzT3>t{Svs^3?TH%7!<~IsFu-In{dkj(UycgNhr8n7C5-WD)mX?C&hd4qwy!R5?oX|Ak1M6eLJ4O7%!4@sY_0fovKktM_gq|O9OL3l9KMHumdme`Ne16xUR0@=t+W#Do5+Y=ImRfE+$Vs%3vl0hUGL_aMOhC%gYsaEwDXu37(su<-Yhnys919WUq`)-O{nG1D1_$-RDXJpm#4cy9#xB1i$Q43I=W!8$cf<pA_W>q$QI(auLO3=pSYAs*GOIEs56)Z+Vvc9a$F7aB>U;0#>=?nO;1K$3w|MU!MNqA-!r-|GZ)z;TWmGoeX{N}_i%Ziog792m!N7+xy1^i|Kl$4#wS7DhEK-Faf>{-aHuvLP!Q3*MMaZdxXIg-REG;I}3Qb(5PWG<@ieR7k!luiSRh8M*^3<Bbk8@_hDnlP%0`zvUvq(4P2^ocA0bvV;qYq=kf8+@tI^}i)91b|<RpGtH6!^v38y4{}OT8mBHAxqRta;vt<2u)54Tov4!*NiD6))Cg@&f*(5sk@MbJM)`0P>aE|Na>W;NJ!^`b{id-%Gj{60q;ZQQj&ws85|RPuYk!T&GjBo<n-KG45b`lV|uh`5S*gZ8O(0-h`R#QHlm=mzc;CN6!uBxXF~|jV>+C=A;S=#NPXF%YndeO0;`8sgA)q3#cmUme4vaoUu;+7DH|mDqUJ~>3>4zb>Vw`Zwv4vTDrrIFiGqeC@ZaC+RZ=|R^+j0t0?|jDT_xf`UP}67oM2IA6URu-^L~-$B2GPP$VOqJo5-;ts?^EOxc|ykS_g9s|;*OV_$>|M1QqOw+N_eLMqA;hnZ+U7NoNq_&A5o_5+^bj(`ySmMJP(W1=$MVy&MSMifI{^<0Z0IgUnB;Q0#BuSZ!a*KPX1%_DWh&0uFO*zIygawK4%7GAOU5X#ZJSAVA+P+)bmF#uQ{r&Dbh+f&^~C)7X`32WStbLa3jUGmL<D;rC{a|)ov#njsNLkkKFhf!&wnc%JYl)1+enJ-GK@NrtBYSp&vU&11fy1fg19xne-jg2@^AmE<=EP6L7Ltbkv7ia8(&wn>%B4BF-tN^+f*OTc68#jf@C?QNIVrtKwm)RnQw%AnuX5P*W&TL<w7tvKVsA?wkjxb14imCR<7&auBLosKL;02=Pdo{T&5R!Y2GhXHdey^I2hUcsfghqg>%UCGxReHeDPFE^#ITbae01tAy<Go2i>yUCxGaM(aULee%#egnVNpBrr--_K(dP%vG2)T!!5Q{>ooJ&&J>eZ5Bjgdo1Jd4*&m@na=JP3qRLNoa_9-11+B?=%M_C6P)_}FMJcop5O3Stm9PqlR8Ddz{|qDh&DtkZVV0Z|24MV3A<4zOqqIM+@f8FsGNPI?_H`;V05u3AEQE=FJ&aw5hqTUac!?|@Y3`94F^QrZ|Ml%kdSqc*IeM&-x>{P7X|{W$*qDO4W9QfkAnlqxREA5K+T1qSugb$L^E+&3U0zdQB5dK@dw{<>|T?g|}GK#QxI&=LBksX<6Ju#Bhk22{3jcfaSwK%=M09jDbl;MjWkp|6VwD0xwJlaQu8h3ccycXxhkB6_*Z<&KrK*)xI@d~j-csE5AOQZgsN;YD6f$-d%)z^3pn-ayxLvm-@JBC1ISdrJWmroz9(7ju$tx~5{;Y~-6<exhZM@swUD&#-8-IGpGg?6>AZF>3ypKkNa`Ni?U9lx)GIIE?+U1*Goz4F$@W(OAMv+-P`|BWar9e6(2*+^)#|^CRnC6DBr#UBJhK$4HfJpF`!~OPm_?IwppSaO-xv81r5gVx$W;Yk%t#(uuzvI_H-%`e_3>&wNCkio;8lg&hf8l8FsaVRAA$Jt<{B|N1WGhE){+Ef6Ug12Y!@KkijBdIU^%94qY{YSK=zEe_a$h;J5K*?a)%s`nm{at4?|+FN&TP%xQf?;&WtcAMA~xPZ|waw@Re0Fr5mJvDAURG6;@TxLm(J_xSMMcDAy$+<!jGc?#wu1I1dUs1titOg?!&h~7R-z0R-dq5T&9oHfh!PXZm4}o=nj`B&OyFV)ttO4LymM|nB4MJwbAa_AwQ5@o6hoNwm1@nf6E_<=h4aSLWSX=5O;*WTx<ozwjc#hZjFp%e1&k!bvfc=DhUY8?S{7Qu%?<K4EUB)jB_IttUQZJfNVL0)`r3W^NxQS8fOgUS+!7g@F9m+o-ch!rKH#AEs`nXXA1<eUe>Hr(yQn5keLG@NN5*ra)>qqFAm+EbVf_18)?f2&<tnsU&H8f*Jg;(VBdp9x9uu`94P5aQWJ{!JyT(@I0vvhY*+b4RPy<C~62t-_-{aij`!wx|BbX+a;fIQ9n5u0@qu|Go>NU!>cjjP&imCcaYpg&;86EV1LNX?Q9tW=OvzgZTIo+|<~57j_(e8xD@Kmn8Cp&Vd)fj6_XVp_c<sX7;MLbg3}c(Y<IRSpD*ss5;<U7DM%%7LGv7SlCR>{mPW<l}tU7qO6d5*Cf^RDW4zWuqNWz2(Z#w6ck;7`A+*73gVbcQKCtMC-sr@WwI;voSAh<&sDS(bvtZattUFe`V?j)W5w@;jszqDe?vZ-|RXC6K$S~+1b2$s=}lZ3zI0uF*rgStLKlJgxPp#I`3W;^K!~oN-+;FL2`ZqF9F&m`vMNHfFg0U%KtW&0G42nSR+~?@1veFoME|SRKyS`#>d5rg{JqMsTh=dg6ELF#_5+P@W(YCezTY&z)f9f7l$zt#`VqwCJ@i$x6{Oylxbnr0{9^D=q|Y*+mCKIE?Q)#YFPLNjhJN#Q5VvU94q(&I<leDI#%4Xm+KfcBqi!;mW~0vIz<&S_Gel%mDL*xy+1BlL(g0HB&uD=Y`B3xOG#=*@WK9lB6$fgT8Of?`}lf{AqSY(Vky<dEXSZ7`P=n6qX7N~_lZSFR(%E=nEY>lfRnsE1>Q;S7a{}N5b-3;TJtKYa@wCLU+zex;5>JaN{aovp=J>923hrC5I>*;&0+Az<gVci3#)F3KkH~g9Z`~5K5)Y%#Pq7tD}Yu4a&8y#jH9?%7?YIb9vN6X@s^a621@=n)o?JdipK-DKrh9eNV84zdVH#{&mB3+VvJc{%Tbe)@aa~u635>W7<W{WGo+VBBe}V)_}AtmjrM^JLJ-KjpN6uYQc!O!d$=!(-%Ad}`R}L93w~!s?6$Uq^aI9|Z-`*qMqqLP<JbMsgl7GkYyVKo(-&Ysw<P8vJOPecyy&0<kfrHL{Xfi)Cz`5YgKs#i5zy*v<Em^waK$i*MRXvyb~DSIV-Yedf`|i=UW9<75tv~ew)V)ew|x`t3JpS|JHuNV6WYKBFLb%Q61}>oYRHEzJoR#{1FxnPCXvTGa9>wgG!_^Icf`t+4>E3jt#!g7+R^5*wvW>M`<AvG6QzP(XIXwhc2wkgPK-wSGzd+*G7$<oKPF*c-^EQCG$fM+Wf9!{K3xLPN)<OTydEh{2CF(O>DKmc(}y1^2!I9bcew>7^O}UvS~?2Bkb8MoYo%}PDnqE?H)Acr0FoyPudx!b#4aA;VPb{I?b@#P(+ZC%;Gt2sY|}U%hA=KLl4EEm<zHvRp|!1yHev?fMF#WKAwY<0VwK0C6|7t3tV4o>4il>Bf+%MTRi=igb(b6$2>$=O#|+Oe?sy7b70&SqUFgiE<0}D}8Ji4|I~gV|q%(O))6g_Z&1`@EH%c~sBMA7&7-DKE9*Cs;3n(gsr7Bnq`p2hpns%fokl_e0MV@9Jc$8h}%OIzxxh>i8Yk>aLE+aV072rV8iS4(1qT{<xwD8<Y)=h|OKXibFrIyTmf{?wa({nyKw3zurLGaHJp^BUuL>q*ll;<Z^;8P6))s~NE4Gkn+J7F8rUa<``v{Zqv(L>MY@1bb{wPVP!9I*mG8mP-ymU)Y5ga-TCXo#eqL4I8;utD{qb?eTqPsxYS^MEc|U;uQZNda;)Y{9CH)Bli^f^}$p$radn<c_;~M$aLJQT09&VSR^y2mtHD)0Jr&`rzUj3$VeqmD?rq9d(7S;0$V)Lz6&Suf41D7%0|w04%NrEo9>#>NZwvha}nG74=n11omqBtY31HQP{zqiohG_3faNU<~!XH!gUY?sA15xU%2&*TVboK*R6e;vf(?T2L}43d%W5V63k~GhT>UGhbHhZ<vILLT60k!hn|Z{%2}wA%JLTD{MzGj!5-&s^*JLHDf^&s4#CdCrVR+S9aY>u>?nENn>#}91e)?J5L2G`PvF-hlj|1-0=Wro{X&z=eM}k2w*o@jSGFXy#ykJ2^g*cbSM(Zd$`woH@Cc<RArK0BH5j{0g4k+t;ZSF1aio5s+QyBRP-Puiu>B}zEN6c!0v_q$czIM1Vx&{oPoUH;O_(ODc!60Pr21U3@1MWfM*T89`_7@yNp11cXSbhWsaU}T`p!yE=7MS>3P{frF-e^lW{vtLpqu_hV933FPbpJhD_vfek#}4<6hdMi`aTu;7LoTD+Gg7of<T(M{U_FdBK`>%&_r8^vr*u?qRj~pB*hr6RdtUsA}s*Lu>$KD&HP#dmBmz*dE%4NiQ&zbfA3K?HPEyP8FXy@rp)>pR9UN$O&h7b8g^G{6RX+0;YP#<+Cl`j3Kcjd<zKVhlh>EzhOX=W3*F21_PB~Td;tL3hDSwJVs@fg)3B(r<@|E5HG4PAISFitRJlFv1S;R+)AT~VMvj3qJgw?bln7y2IawR&DMiesYFymPm-;(kU2>oNixXykuG7E-A8rq{_YkS_?(tz){X??Ddz98opvgcdfT75>+yR&snPs69=bCBYhM;%Tzt+e^GUh9r#~;HD&P!x4AVL@RnP&f0E$A=Apc376S1}7cBfjSdzd9Ls9f0%gA1o+|PD_k>IGEJOW!BWPj8B#}%&aqHXIV9CQ={+I<X;<e-ttkVCPmx#x)JEgoXYZ*z_!ltg1M57$MCl}7nw9HUa$Gu^{u4@f>Bl&@|H{7{5)>?S<1Lce`0vi6g*m)%MBXs=Ltd=wd{~iNIm`$cUUc$(MauE3;-kQ+AE5trO@NYz<0jlZ5qjgpg8lT=txvpbqZ_41vDso$L4N~k!>pm9oN*<Hyr>)ON587FZ=}@M+$%12il$%y^_>BUn-3&pro&`4hUWfaJwE5g~(X@+W1Owe_K$q=2THGOp6bU0ju#)w^u>dL#F4N#svA9$5IPweI}$b9p-bC4+G<|dj6KWu+TQ0NS8#T(32wi&I4Q-!!w{EY#7ao8YeHy=LYUnhv(<$T%ZhFVV>?e8tq5oL2Om5%>Cq3IH)~f;`r1}Zy?dC{OCAn-0BSaSeR9H^=Ol-J5WpQsC7I-@QA_$kX*3em2Y|*{$QOo8rf}S$DrAi0p}>svDMyYY1*OQIN2c0GIARIy3rf3Uc66MYyGm^wRq|6$VzYG(pHwjOCqM^V;k+F4Xiz&T-ezNic7V+X2SqIf;?4xKf{?QBrh#VS6A7Xs^|qaR#64DAzGlQ6k9w|dV=uQJBf)O*9HC`u~ZZ)xpCvsD0K9rwiTfNJ6+Qm>W5TB`iB?GJLA}ylVBXxPlZa05vSo%oJg(jCgL!q`|G9MCSaxDD%`JZ`;*`>PhaNgDie~Bd%#sdDm_24&Dh?3J)i*uy|SCeNH3pnWgQ!q*)ISiZ>{G|djf+GXr<v=2Pc)PRUi)B<&}F@+d~|rSOPCSZZtOElR(=!|Ni^8P0K?qEDRKR%8l5SL8OqGlGnlf*y%UPt&*QJxg4-$F7rUZZ`8y7TWyYD5`}(aB)TH_RikM+9v4UMN9z6E05*6<LJ9HRk8_^A*NHj~oz|^3i7eFr)F@82H{_=iY)&JO>aM~5I&i=n!a0YnB98Nwn)xw^1+ALltcTM1xn9n*!YRJ_!qE0o+g1*)l7h2^l!o4j2#Wk7Rb0Ws`hjxFhCQ-xeUiGO)%tr_e4n_?7|k=C=gY&hOAfY-(>c&;<QeZ1IfjS=M&wG>Hb@&%E0$zSG%QK|&zf3@Rn|wZ20)a-nss}1m)xp{H$^)B0x;#majTpnzf^deBMBHOG`VgJ9idt~s!-~*V7%b5mdmMM3KSGNS4ck#YpA)FAmc|t%lg3IZ=DN%R37~~gFf&UGAgQ`bD{R_fEg$;-~$wLB!-c(fm#az;5>35LjWrJFm1+FL$4RE+YW3lDpHyKR=eF-ggtiMO1X#~XnP&R(^*wqwy*@#Z@qd}uT9;`r<&93HuKfW=O}>^+yF6C$x{IalDg<Gos?;bkUXgh0#B+qt<3v`n&g1=<K@GI<pr70bQMO>5`j~nH1;OLVY*?g{CN&AXb((>PQaQ@2D(uE)VAnSNKDs1L<y==javk0aylHXEN0WS5z2>45ricEEX%dtS#%1$wB132!pI8nB(<Pc97m)i)9-}IxjdJpF!3x`9(M-Yhw2ID(9EznZ8j5293NojEN@3=iO1ADs!>vDAQeX-Lu4e=1mviz2Es{k8KPftalNNyI0f$uyIz@3|2eQ%fLdB$A&9qEAR^Ty{k#7)vAtD5u-cAeTpUkukKNn-HI!_4bL00{6h{d`SheNcffXVtL$+n|t2r9d5pn;ZeNUNS>-vZ}u{~o$8}ho7tiB`OiR6aqs?IJ(Our133Jj{X?<dI(u`XquPJRL}&kZ{YO)QHV=qd-e+msfyVZ;geo<WKgnKBVyXtLN)*Hh-wwe4%VyX6u0UeM@<TIR`!7TjRQB3vitSbia1@W2SpGR47zrbI0gWqAwQ)H)dfqYvKYm?2ClH{AVWL>ALfJ3yV{yHqqyZFJiiD$)d&S)1Tnyq>Yq%7HM{@S~OrXNJZV{^;EQCF~;t-kM6I0~V0>jI*xZy?{3lu#E-f%50|lpb+1i9@?vVLnGtP@R0t||9A0Mje4H^p%IHMBSE=DU<}0KabF8y|MHyI_u=zg=)1F%d{Iw?)lY62p-Iof1e^Z<#<=eYVIiZ@nLgzaYV=bai#E*ex5SFkE*h$IT2L%YK!Ze=lv8gaB(}P{Lco7ZavY`)n{(?55VsZpke}=UW-f7Fe<6qFffn|0<kPqOKf8$KMM9>|6}foh;9;(qpn}91=lMR%_DNgPoC{+<Zm1ZTJF%oa0uT;yNP%Q56U#}fHgEr%QIhXUf9WYnon2Lg^+<w1k(jFhp3Qa4qK5}-QDti;Ty=0gUoT6hQo%W?`Zcp+_mbTfVJQuj)gYrD%>QH_*(3J7>?0!x!O@2NXU1%+3mV#a4Zo?Ptg!W6B)%y048Ba@y9k@{Ree2WwgE_eF~+RR{);gzK<)VSr{CmGLL3aj>fy4s%ju5JZ_C~Vhj<v~lC>#IU%uR<3H&9?F)=>BeKvsD!EL)Ae0+&j1QclyD^Fzfzr(Ku^Td<Um29MJmXwmkAdYgces$%aJ6R~{@pt?YPoM~?CT3<dYj2+xL<22Z7PbY?-uAm0v3azA2Img!^RO%6&UoTdppFL0n8cZKXk~Fi8&Pm)IWmrn{E87L><@IN`?mYD-H+(!=TJv`t=D_Fbnp&hH9DubL##gKXo7-&vm;Y4K|oNstZDNR)&OlfjqHpnxV@ts?b#4WyA0<u8FGIGR>Vl1DNl+ku~OH9ebk7<jL~8Lnyq^9Lpd8{3HVIR@Gu<ms<%+)_%Ui5uLWFLzNp!A&Pk54+xP^XR`_miFbQ$1l#<VH<*+{Bg5NN~6L6}D+*<5_uxQ;3n8xf)1gYs1NyZv4_+wzY#0?5<v8@u$xdnpV%*VGm9>WU*V&}HFMVWd;+uuVK^ZzOs(bcy>pcj2@8XOQZ!bp}#_9{*Yc%%Hij1i-}4<;iacZgZw$3u9yc=*0g{|KT+ynW^YF1POR!pHS!v2qXG6{%n^=eS5{Ek$a4V$cnn!iMQ^h+v9Z;q*XmgMef>2v^v*J#AN00|Sx?Gd9p*#3aS3D>b+wO42dNf{^!^!o?zND#uF$ON-|KwYu`#GZl)igl-dXH4X}9&7vUp9Z6G;R$csilgMw2UT`aLO;x_-{uS}j@>PdYO8Mb>A=ZKXB48;KOQK<cjIzSAiJ+(RV$r=c-6To|9<kqy<Zqj5Yc}&oF{8V_Anx{tBBP~%p~zy6Ic(z+_mLeppl9`jyARQ^ZI_A;3W<n>)IbtUm&c7aa1a*VIp+oh@C%pJfr4B<(0d*UGTRJ^DH;Y~{xrp*q_-YcF?*`O<(>H8NZU<sK&D9@h(Zq=n=S}F`YykLQL0+Kb>RYD`{eZgT5;F(vHiNNvBsHMD4jQ5)sD_WM`sYK!E8M(xDHv@+?KzFO3Nfm812A5mY=4hX-QUm_L|7p065uaR5oEvu{X(Ujif@GZ0!bDMz(_$CX-Nsq<gw;_Rq2c6flFhAEdm+s`s+7JBk?KB#PY`Wm$mu_pP#)bVb1H`{8Me&36V`y)&%BsHE4jEym?aiqVL=T_zIhjU$p?=BH4fz&qh>0}DbzHX1jVPtM@5v^y6^PYcLQgRIZA@7(60n!GqTNq1*#xR){bd0A!~z4CAaMEl{CF`(N)RS4XxXrfYf+_Eef6Rm>L7h+Y?rk5Gd<aO@#1}e-_!p45?5v~w%A!u{yKe*P@G!na>80=w@>tSK*NUjdEHE4)PhH2Hq<W_qAL+=foB@w#Qs$16Z<PpLDp*+DJuEz*bvsW1MkHpqyXo2VSAu|h<-c~xU-lyo{bx3bWcs_D=f@8Uz%^_8%;<epI44@dZA1syPHl#wL6&GtdbzAHCt^Xz8s#D|c5}Tz?!5z7*q@4+@nrrw3Fz;9E&23VC7n2eQwPV#%M4pgmgQwqd<4wGXs}cVpAqyXi7EH+`3KEP(nDR8q-s8d4z~TBYx!Or`a07#j4pc%8thy#W@+3!kYhiW<aU_=xGl#r9C>U*W-<vRs(GDX;Px5qqVk9trPp!#bkDwv4fL>H+X#s_EDB{4OnaFG`4O$Zg)ZdV(*lRXO=^U_R0z^xwCqYVtLNbW~NBz%~KBy{M_O4ta4Ny6JAU_&u0R?phRL6P>;K94SlueI81p9+T{F-xb^z>72Ydj2fyn!YW+5FCp?;A-Vj)f(3!PpgbcK`>^_nO&ha+2=%Z#yBx8|kF?crqT@rGFsl_>deFv{TSjsNvzJZ?;g}bw`B~#K9ZY(<5S@PTT2_WZ+;6v>P)%1|d>g7aF^=LUm(&2WpvY94KR>Qi!4DYh}o~TMK)E42h6YQx6)oei0irFRh)Z8m1%Tkv*?z!^)E+b9z+ru$Yj{`W8F^LLI&z6g$Ve*PVAepkCGVROhV1y%wb#H7+QZ>1C=N+{4SRDycULG*$&Zz_lcEFKSgbdn0x<`3J<fV{eZq_atlN$pJopvxZbG^k;ijdctdKO%S^4=y!ECXN<y>y9t#h;v^6_vyc^<`&h-v1?JZn;4+bBL`+^qz?s1jbzq*17W7?Ci|%z0=f;c^dwGGI#gpzAdx32nCNHqi`Z(hZta4RWs~qaFSmS{XKFLFK7S>)CAx>#+STgd~(va8tP$#6?T)6ZZSA-7|%{7lu0B;KVAD+~EM3WZ0+sa<$)!1P0O*Iia8kVLoFp!B}Br9P|N9%R5UK)&&Lta*3Ql?0^8ypA({&q3O`F78br^?~SOob5|<u4GmwKpO)F!&+1pXnxKk(Qd5Xi7yEFi$1ksQXf;q{chM(g}wAgW}MtBT0$z&t%L}pui&S8ij4uj+xi&la*t|ZuqvC@-;Nk-Pcjpf<rfK3h7(mGmZpA_GA$3vY}2ygvFDb6W)cBbO7f;2PtQQ?_MezZP#_iNrU4U-4+iPKd4gguMZqFVuSGQm?UT(ocPK-g~mN#aZ@N~UYYc`UW{Lw0FLP;%6}(IMK%P??O04iDLnlSW$J_b^Y?@mRm7jn30N??G?g>a9E9&u`Fg@u^8KaV+=|g@GF8X-p}uu^hJDr{CX~Uoe7zE%eZ;^f7_k8CD-ZlOY^c!wIrIB&@|+Y<22;0}WN?|wzD7m^3r~mLgKn}@wd>+h0R$5-s}=iswfv2&+{YR|Cx+`GvGr0NzdU8Yz#o8=lx$U=VwAu?1lk?>m#!EMXlU4Rkr;NPUyc$i&;m|AHxvylr3Y61_7mS`29{1YVJTJ3U+XmeQ^~7o%MmFD4ft=Si7N8KEb-zSK3^!sOF>yKY#Nld_KexVEKltr+JS_zlVk24&WD8kkY*RFrFyqx-A24J^>DcwP0^P#gmOfsA*xM4r9HiXNG(fb8V$L}?6=3^M0U-Es1sS8Fjt<sa?*Zde(pF!`U}ul9~mn;wH%f9_LqNIVIgYY&?(&6pK*>)$e&HL^FnQ8Qn{CNfvlgV9I@aa7p~td{ZM`>s=#c-S3U*o#4>a<P}OCcO^eutM}rY&E5eyENC-`iMw6WOoShKvZJeEi$)TI3@hk{4kXYCM67j_-AVsp9*WS1O=V;_|J~U%ZJrxttf9A@rr<-b9h#RQ}oof|jt(s-xWc``At{!#UjsJN<MaGF@#kfTt+WpI(nbO6f+kso%hv2^#o(cU^PVM!)DzL$44l4GdDjPFz5mUCTG-j-{U$CMlTv`h@1GNQfJgAfK@Z8Kzo9LWz2)IIVl#AJng<??G>;;lihlkkXc20FYgZF1|*i^yP@P_83JK|@UF|Zp%ysl4aezj!s`}2cO*L;$5MsNVDHi2OIbQU*9k4wsK<s?x^`K<z<)Pur8AH>Id%q2NVp~^9w{tAZ(N7N$UbOH-pvAIzZQGG*90O7Kec3d@}yz8|YaFjNTe|RaAYqr0z%u^{a_a@;Pm4VSSm1xiz`vTJZ0~r1I`kS5mp~RpQIRjSd-kLHIspd<_|IwIKia>eU4*(c;LSsclT;#mQA=_z|X7WsrqFsWtZ>|2T!ZGTsRB%Te(5!1gKJu4MxcR8qP4e#I3)AP(?WW1z$U)<89>3X<csK>46^CqP4(*}pbRuR_zo5C)CnXG;K-cuN4p5dE>gW?Y?LJ(wuh?j&cL?X+?v_}e=1L-AEH3beM}cdoCL6jh>wA?Jxjr^#geRFj;E$XYx%DFNKTiQ(`^^M=PGBWbjj#s?oNTXtC23p_<H8|I@dr-air@#OKETgv)yUN{(CWDodcCKP-ZH{E6_2oRQe9Gxn)O5}zbCo{eL2OdD{eZy<9t7_=EBXY@N(LyrixD)qoMDzyCU9veb99Izi|&uDrT66Bxc`X<PLVSR$RY#zq__8m8zP_g{0K&!9WQDrcMl2BZvr2Lf04PtlVx6K})_($h&WGoxSLt)jQulTnDalZOrb8pe_VLI0lMS%wt7Ybrs!6F0@VV+&h^9=nJ67)(jBh#ac~~mpv^&d|ZdDRP<(L*5cH)Vo==;kzY3_C*cw#E)gXSieOk5BmaTG7h*<(Ti{l9{a_RLirnET>ZsbgzPlkffRTXRr;7wdmTye>4fb&=3<L{`Z4ppVs!G|E_~_jL>zn0rwiZL8;k1qDw7!&VMaMEFO<92+P72Zcw2>xElJzL;DLy6tU>$-IaS+C|HllquDm~-j1I;FKDfDV?nL}LJlmd|s@e#;Pnb1>@`0fXiIW3?{g$wYh002tLg}HR$2Cje;2YFZN(7u#(oqqZMH{DnvhG3IkH$-Fh{xpfO9zfUzW;RF)NKU@5$wpA^15s&9oaYSM-n>xM`$_?h<DwE7(bG-EIg2J7oO@pAmB69)+?0P%)zN}rA*b6!T8qInhJ(;nz}^WAFylk>3@8+l=UL54Y>w5T66OBniMCC7O_a`qc?Wj_CP^Iy`G{cY<!$4*+}6_hc}|9|wSet0>K2<QJ)8+NrivkbX_51TC`*hw56Q}aJF%2;)4oe@7lRS?{ll8KyApS>4SUx>0Ww`)^;DZoBeG3~^#eSgY-RYGGOKowvK1ncx9?37Z`eIceJMB^TRr;2LT~1bF(l}l(dfQY+1lvV-9qKQ&Mdy$qEdrxk8(u2piGhHsybr+<1%N{suKeT2!FQI7O3SAOm5(bR>}aBDutH+X~Zm7P}!KeEOO?Gnympw2IPLwo1Hx1przp@>+*@H&>yAjAXB=x6NiZ<<;QSm1=rvfW=-vh<ATF=0R4iHxF2?v6dA8J?7FkNv%NVn&i1>HLrkcz>JB@mHN;U#ORbkk^D6koE^Gr*?NXgJ=VH6+nhJLPik7UsoWQ7p6f0bz*Y(CaY;*OSFUs)zCW7z5UY(9fefNCq&%DbfB%H`|1{D`Hx!5f4DKH^QNV1W-0`E6E44)X*Mu`kJP@e)U%qA2Fx;H3~m=Llk9&kk4f^D2mKW+3}&}|%FAflqgXH3xeub170MsV)l9qkK*NtJbCLm2u2NeTGVjTa|wQGo4H>tbnG4jJ&235a)CS&vcN+gNv!uEl#w$NyUbSZWB)Pb2wO;UJ>ZvCCrETs#{wB!%+bBsf8_uv~!yjpq4dIxgoTwH={@S4R%94FpBS)uMl<sn>uwJViv37(@Yuj!T;%E@shr-WOnety>C+4E?(ss6v>~9HAUvQ?%CUQ#i2Z`pu~sD*hqp3j4e8G8bO$KnIb5_^;Hu$>91{x4-I~P{y}`W?AW+lt`VoO{IpS?-m0FHd&;Oq6G+6q-f8L_F8(X!=*9$fe<aGq<n%yQ_PcjV@*a=Hxip1n3H({2EO+@%FnkSw;4J?-zII8P^dU7nS)QFprFMDqov@M*xSxbuh|J)&E!xejFV={XT5!7Z^Le&gKkpk*Kr2ze+gP!2UOLq)5Q>yF9sx7LP+-T4i{MVKRn<W8e=VA=s^kYXq}EDr~)mevQO-WB#(r)XjYy$NM*N5-2=q{8X+`E;6r6I6(2S~#F_Yfp$$llnelO9kX3)bR#;9}t8+mluH!L9=KC1%+m}dFF9a`K;m&~S`T`~t;ls_!HP>MEW^NQt$6hE*QvWZ6ZEi=J2k4drVMLU@rxp&4z)C0I7N-WWc>_$9Jz6YMMnm2`MgLB6DNh<Is`5bWG_bw}rC|?Qg3^7BHd#-Eg;_uDaT8Q1fYY+AG8&z(*t*R%#GEVy8l4<=IzHE!r=LH$fl9SNkE;nsI2Yr$+H$f4Cs0{Xv+>6oDdlq4ngBwOeEVKR>Z?7DP97@U98ES7Ecj80p*&$3eV0a37H?^<0r)Qx!-ce708>_u#F87nwdj9Ugz&-1@pa<FAZ|SBB+B=tU50t7Zy9IbE(MYcj!BDRd_HDkckIOw%L@>c<EI@XZb-u(e*21eJXgZg3jh*F{OVxwHI^7Z+&}44((Q)@B6&HnL*};Pj(etRs)S@(E}YNv5auKqqNl;wCS<Qe``uYj%P$zfNKLMAAg9M<YK`4CKoYYwniBgI-LNuYJflvSgK%?F{_00RZcWs<kb>zJS^%);b$MseXyTown*t{c%Ts_f7_$O9x9Bi}K?>BMxhIoZyya}Cw*x4Ey5utO8gSuLLW6>M^ae-$eXbS&P*>ytg?z4eSQI#mLcpGM7oE@V-uE0>Hhd4b^Y~C+NqTG>qRdTUBj2nN8%gLo80UMkceyg5o?P$8Qg5eg_oib)a4?q6*vU78K7tx6K?-;BEFM_13CCROEhf2sElDMNV@CQm{7=WFnG_JBko8bfku?rvK85io!+W;p;7;W-RaXFtewBXrecKlOw`Mp_3XW&j);DK=xEc($*=$Jz5}_W+oW?^8s);=BmF)2X7rg!6)U}{Bu2T^%m195c11p{q$CiW;9fJLK-hv3V14ipC$yfHrKu*9BZ1_jbV~FckMcK=fpq!ku3?VN#!wb($?GE-S{lJ`i&YKrf;|(;BhO-n%F0GUN<|Xq|El-x;JaQ;tE39yxWhbe@FaBV*=Dwd>Xtp1|mJjKp64A1&coH?!gp)+reh;C(q<fE-Q_l-{3uDz6+_Lg-<NFiroM-41SpWL-ChTJA=(O}~o4M1eWgaV7Lg=5YvvmG8F-wMp+-M^>P*1QYs=T`ci1fs?a}$7>8^5f{%w%egDrI?qiz$gCy8Fzr1@9jxa|rBBGK*^&QYe6Lh*1E7M~FgNS7-Dj^@4#{W{!QM^kEe8G3fgB7aGuMOZAvM0PjpzhM{uF1dEcjs_{Q3*jR-L|Jh?WZ`5T=eKehQSMcQzNi#Gkv*YEJ{Yn39p{MGkpyQ<mG9mr^C6G6on76c~+b96WQ229s50ZuW$5r$e!C?!yGFt;%*}&3E3E_ZdYCpTXiUH&rsX1rouq@vIs1E9=$RIZ#<T3m<X;Uf;Ni8~vDW=2%JF~iLuD!$z<^QUW%YexHh{bN6NkAj6<ruY#&@H=33ew>$0Ji43^v~Fdy2+ZwF@6lgrrGvTe}5dEnvO)B*2p|Thx!$-CkRQRs0gr4FS4L{+!F~T^38KXyoF3LG*4j4s=k+ATWVa-^cc3)LU}8!6MnZ7^FSysKA$SB073cNftIrE=&#DML%Bg{eOY!hYVUw=tXzlwME?>B)P)%F2pUS2f`jULSkdO8-yQJ;+d^CXQM>v(AH|lz5Lz3}{$l2KhzQtpK@$j0+52lT=YjV9B0d1ypF2L+z5o7Xh}>j2$84p!Xi_T7EKIITI!B<?5-ru96bH6l$-i7iixP^W(4pQirCY<!6cLONY8D(XE)RVkp;jtK*I#qU@Wth^7A6|g+}cDR&f6wFgi9=Gklrxu>!qaAZ9-hgGfKz7^SYvAngr>5qU>8t2X>79kdVZa1Z79M=aeG@M~z;Gn%Jogj1^{f6-?m*K!z69lZ6XdSn09RfI5D>n-xx4^TtkfqM8O#x)z>4crQ@^YB&^mTrTGW`*z}>JMzU&1uVz<d7D-HM7jliPp%6}k21vksLFAsXq>qrnk`$`88tolFflUB!BhnJ@EEsUH3B{-l`3{VrWO2k2mXn{LwMS~v)lY(s@eq`_^xBz!Bt2ntEUL(zI(Dy&0RIskNwbBw1D_T8G6R4@of3K>hL>$(b%yTKJ=9giBMfIipBjotnq>F&lkzL8T8x&87g#?qpqxv+T_PYQ|d4}2!$aXEr0Ktgkd*(h2(z$C-|Ag3>Ha8p+_}E4x}Lf@>bGkUesARfij3ZHH4amqO=BpHdWD1E+gEptQJEHSp$~wZ)$RDw9)|xWKl<%R`o7C?=vFxXb>|dAU#9?{nbylheWE>j`iR-3^j{YFiOY>Y?jQQv{2xtzTzbwq#z(0R`@j}0$ECKChJ<V_D#Tk385G^APapQ92jCe=VWqV+u&I>cO2mVD<8X+<Mu(-!4*^$p9&~=gA9^l+)A3ihU6-u)*E?Xi$U-^)fCV%R0_b20Z{i=KZyBrN?S~~tsX*~ht{cXE3qUY#ml&p)+;fG(HsbcE`Yw9CLKeqNegz|;}na?!RZLGQ0M$!=;;Q-M<HV1n7mfGa@?%tJqDD8pd42osXI);8pIH8#ISKyNeSKHLC~Gq<8KF;AzVI-7YL;uw~zQ<&V<`rI@X?W7Y0g$oI7V&pR-EdFk56d;}^#ofcPk%Cego_TBtcm(O7atE$!{fi!e(>P>Ny2Y-4;_`zp*~n;yp1oq9Fwl)}(b3*kkW&tkIO>N8C~8pc>ofRnj9ezOwus6+kem$3e$1qh}CWBIR&uS-3s=hUhN7Q$2mNxvPb2d2c~BhwcQWkcYElirw5Kmayk_ZW-ORXi0x2w>5aSQ;LUSQ_*Ltti1y?%_HHFNOj6G#F~-Lu@N9b6`8NeQ6AE*H_R-&S%YOE3gwkbe2i0T3b3B^`}lHGNAt-U-+c`s|-_?y)ZmOzLO9G{nG^5-)J|0lPm9mPE@mA5{7&&4>zIvndualASwj1?svPt%Y07xT#?8-SqDU14o(lk(lgISM*QfQxIm09NsyK&>)Fr9qKsC?X|z6~dMg~uuy+*!SA)UA)<U#IK*KCtt0=D&P=%golL0@eH}ij+lyI)d26bCUI<mh-(`oF6@QOkyN?xirk{ue05Y336K~L|^t>DT7J5_8rC2ZI&Hj$-7Acf%4vFr^E0kB4Lhuu|!cQc_sba>(lp03~2hUSuEU6={@P7>~xw&?l+kT4&n@7Pz@q6-ejZ2W%v4Q%8dLeCsI`2fUjHw4hGR#|@1#Bhb}pBunR7$WnBZC|@saPx^Q<PXpf3@2(1h1hr+@5XWL@L*I!LW)6+Ze%Md`OFG^zo1sXS(s$JeSnc4d*+W_Su-I+GU@1$rh;*v3qUVb8tKK@DQNdIiC2=N^Y@MOiEC13v3igv_6<l3UQ1BvbxS?ho=Qe<ySX-*Nl1v0<Q+y41E^_0)hgRDlB4l}14SV(!SM(d<|^&S=}D4;Iv2C3(w`CdJq|K6T`Mr;k#0-oaH>J^p3kYZq;szaM~w|c$>O2)J})j@t*+5ychc{v+Ls^n|24S~<>;xnvkgc5($^r+eHqLFGK2FX)hr`jO0>Wh6Xpjx2}iIlH*m)E%AF6|tL;78AgU|=aH2j9NF2;f!kYk0zb0p1^p~}kK&LDry^EzNv-*+Ob{J;XVwxU086_H+#!3CU-bb(=GZSZO&Ih!rqhvr5i*h^&Go$is{J<`ORmF&!WTc&iAIzhq@-|7t_QLx!3XrE=!)DOeqb3IY2$dX|-p|R(agO`82RkY*g6$BxYWip|n=hd`)tJJhHjF<4$~V8Di@gHkKvJt!`<y0XWrFLH5Tli5xvep1E@DfkYRd!0f{M#yDEPj`aY8U;)hFKkQZe!x@!~xU`{Gt#Iz>ys9`?jeWZts=kKw(eof&Usj&HX|w9eRM#?4|Fh-Kq0YVm=4{abY%&*!%&NNJnqQ!p8N6_!nGx@jYHS!7jEpuJQRHIpsY+T%kxE4`Bbjj}MMW0xgaUiMuoF{2l9WNaO10LdB`bC|MWv<vlrfHpyVXLG(v5x%3FmT&Mw=x-RieqJN~)(5n?P|kyWydTorO<htFB}yO|1(I<k!n+DCEmcvLoF!5i&k0qR{V6>H#U1s#IVWuZ#v^LmeG|73z@0WNzW0m$(B9j5SBN{A!#jt02XDIyrYCHZACIU57bjH=xtwVq8}`)RtC~|}$texMaI944)21k}M{=?$p&-@mEb&3X{95lgQjS8azNKVya!>Kdxcrf&8*a2Y&c)xJ2z}IR=N0=i5MoqfZE45=U+(g4iE(bWxM2b(Wc2G*7u^YRFCWOQYrH$MSp#UTpRlu=+mVufwCM>8sh!z%F%>}?gPZck`0I*APwr&Du^c)`v4dr!PY^9sEjJ*dqLyy@hHzfeb&>;rgXliqorI$RR2SKr3(Sx$oqutELATPIMK~GlKzS5SEfVQ)1A>?79mvp8OiO1)-g(FDZaJ!fe}W<LY0-B_4zlVZXX!hT(u_HA8di_->9=a38{m674RTRd(CYxDw!kO7*Bc;zMJne}k=mgUeU0VB@c}0(ppEgpsHD5y-c}X>9p{%RBwV?}bNl{kEIMUruAHV07mz)d5l(5W9U%lnpC`|a#1Ju_`hb`XB)K!iwMhR<$&CufvK~Qp&M{0{r6Ye{hrdgn9ZQ)c4bFK^{f4>ga{<}n-XZ53=}M4kO&?oMkfN#&xp?j0n0k2#()DfNY{IM*vuPWV!vWacYa3@kWbi%`+hyC^IYns{V2J#HN9TpFWlg2~BsGU8^}wQ;m5g#WEtnZ{$#^N5f7l36S;rT1>hk!q&BZqI{*WnB;~UwE9^Qpk6w9Zk+Nw^Yu^g)HdW@l)nQ$?!y$Zp`kbf|+vhsze_Bx)TjsuDDbu^M6X8r2-w`lR`=J^jSpAVQV_$m+5mfsA6r$t9#*d4#j4m{{5eH`tD6RH9Ka+E2;Eq-*XU2{DC&yoKj&b%C;)-eqS_0OU5KiXgHS(ZRfg-6Mx1E=Vly%hWh&*Ka=e+la|{WB3#%kYtJHC49Bx6}UyPPjWzvYC=eg031Zh29B}%B-5W=j7wSy`__p&PSX@yR+-Q8YVXUEaSvJOLP@ex#Y3M4#muH_HvoVh=fd<lOUDsHFLmQ#M!w`vld~=zZ)#sH_Pvq64<QW3mFiZ{}QO7d$%IMJ__Ca{jTfOtn|ZUPmh5-i64N#s(J_Hv95kgVEMZ(i6AZ`aBK^QdYVQte9c9L`85wwqXsB_<+U4N8Z~^*a-8wQw&&D=CZbR7DSL$r0s^R0Tj>g!Qz&3{_~FHkBuXs?sK;05S`BnSmpN7!@z3SubqO?fcD%@QUA2qO^lTs%y;>Mt6LnjHnDq&m=>THBGUfa|J)~ClD;P@oHQk+b0I;`DA+hAPj!>y3Z2^1dU_p2x@drMfi4!0OQm~KYJoM^|J8^|!inrNVRlGba79tJRje6^eTF_(CN(%)fekN5^7S)<K^ayBlIVQmUKLU_cE<J#@UcS#Dd^~I&4{p25VPUHp^fcJ)%OnUlpq=NyDkQzRV0@O69sAfiXVg*uSDGS<SMk4CNxjwya%#Z~byBZvafJUmQM0>3;*mss-X`Q*Hz1x*r#P5@$MT6S30kkapk?|Nq#tr=+>P<>Gaq6-Hvkbu=pvHu_Nw>lDsX6r{P0r;FqpbzmGK}FDf49Z%VRJ)Eo$<T(6a0MPwk_XiLjxz97g_aF&E)&C^AFokACI}59DgI$OzB~u8gnqcS}^&o0Y_XTm821SR?bu3WXN%T_+-7%Zxi_&wwb#0;7pR0sEznC?rnOoZEs9Wo^IY+5nFLCn#W`&+QA1sA-`R9*hVI5*>DYJuT}(sK8y7N40_?7`L(?K0uEUz2VktN<qeOkJa!(75?otTQ17w6}+hEjFC5+<(;!?S-NO$WV-^U;DeP>`B_Nx0e;FXp>Y}!p8Wwp&5;knIPJ7?UA52N0~`W^;$sZ}9kN-5oo7rHeV3eB+@q7Ic7aMP4YW0K6D`%+Wgy2+VpCU~OjY`mCa1CDnn%*T3q4bD>oWuhW6}4fVw7HRd^LFsdpIJA^Y=}o`cqvCyWbS87Chq%Ujos-QaCpNA^F=30ovE5AIbPSF%jXYIidGA`+1Zt>h1>5*+f9pvOk)L5slX_Z<yjEA4I+SxsExuhp~1G-y%5-n_-dKjmjQ1r@9`9zCFa@CdgOoe{L=Zs}C2DxE5<HnMKq|a2j=P?x>N;U#i-uz^QgiNI_iW77fIDjn+df1Ur{t;R8=MU^GM?h9Ho-Gy>?uBFTb^Q1GvTGNW~-^S?eQRy$E@_2{J$zqv+zBWdg6bOJyEc_s9r8gA7el?h<_SvhB@rKZo4Qx$_y#1@ihRIUj1*yIQGl;d%1F29pLzTF}+VhqT+$Kx~x1|_9*bc!jAAl?YdGByJRowy7G)NM2X!<N3BGO*m%j)N%c2lWELSx6MV?EBbl8{E;KXlbq}vK*0oAcl^J(#b)0Iksb3nLZCz8c>p%h^BHHYcV#1Hr63rqTWoc(mf$oW2S8NX6u#_gcyI&>=5!n*b*V^;|>t)=Rd?bXq&~SqvI9Zcc;gowF{1I1}v;~Jt~E?9_crxgdq@bDPS03G<dxkXO6G-nl39Ek%X05DoQeN=_LPyOxzSwP#qFb3#*cB3}pF)QM`O>cr0O6ZpO3PsjWS#DLi7dF6Z#H+qmpx32pQ;y7oB2j9hI-($ymY=*3Lr2v=Z9$|9t7^{)6xePYh5XW<&AQomtnIj|5%qEbpq@)rs>S%{6r3F+KN7Nue58S6-|K;e<?w+PfcQU(d)f_qY0px3aBWyj7k0kZo*RSGGSMDI=haPt0_r4HwxRdJ;3J9E)LVJ5yRI!!KoVwC#3AcS1u5b@%&q5cSj%4R5hq6v8O4E(-4KDWL3<^kt>p*;P5);*9id@z`_jY3u;7h5#G#&j0V572>x8DA;#jq_BmTmerW=PY)O`?25G6K!}6*N*I9Ld2N|!Eww00J4%%<hF=fiS8i*=6W5_(}l_LKtxp^Z2UxCMT~TRv2d+2#_XFnXDzC5N4Iu)SC#Ix%kfdU36VcBV4_I1SRO8a(6Xkd;0{DHOKSE3Mr9FgN_@ZB5LYv00ZN6V)^%y)@;)HrYTZ(A6a_ING?q=bD-FPxy2Yf!c`E;_yF;I5lNmxzNvFxZdJll&!80Hgbf=a@Y%!XnDDpAksS77X&C>0Pr02a(E;9tKwK?R4z6Tqf+a1>~m&%o~oN``<^yky&%JZ9R?&q(Ha6(%+H3uh&YRT9qK9#I&EpxhrN*%?1BrLFC%yt*(wGs(6AAoJEqE*3V?F_KvR6?lmUC<t-)vjzpBw9M(YA7AjKLVVtFh4K!t#|+b>^FLk!6+PvCYNAt{2~Etf6;>nb%AGYAl<eQ3+C6h7agj+Gn2oR1vkM0hU>UK;eiu?Q4OsyrHG}e9~yZRIEDZz{i@uwgA4RAG4`77h0`>0QK&F?=u5}_JN&{22LWp`j(R$Qx=+E|SCHtE4P0<ZpI19KEL&Oh%E}Za^VUwIj+#liepWQ^x3jq$S?|66tBC~b-1?W66oW$)E(|%Mhl`1JKyMTrU_W9Xsa~U*-Qd`51vT8#H+=l6F{DmhIQ1qbz5053Y5@P1p|UN69S8HELTjO`5;oyF0vjK#q1^!dFD=I|kvfk}?uX@GMmV2QiEMyA7Le(X+KB+rJmJCwJR00LZuMScrOMO#w8<wI4*Gp-LY#c3Q+6M1B;x5af$5<Ty!B1u%1<<jrJ<~)hQSi};wtS^aaFtxGMZ!`+|pjVzd7c!dV1ztEpyVd5V&PYJhArVQ>$pk%Ei|4P52i7CIL|GwJ4I$=WcumCkB5WeW5(_lJHg=^P6ywSahes9-@yaeie0>5i3ryN#IfF<2M(kK;T@xn#*y`cbX|M+biPkzxMkRSJ8U5Qsd3TR^(^`4dX1F^S{pel>nm<a*FF{<BedT^1PE=IK#WtHD+QAc;tDai1HB7TbX0%OSrxxuz6CM=QUXVizvd<I@q6pW-`ItYt~D@fCq5QD4y>_J>S^9pd9euZel?2c>&zh<u)PV1#bZ9ai|P>#GW#!52rHt6iaSBMx>-RBon%Q=!US^c4wrLtS=t`5)JDnWJFg4f3oyLYE7WaXbxH}oKh@Bb^wNfhwQJaLL&--5ePvYNIFx4-6$AXoej?-W=H9&Q5QM;CMh5gvoMg%g8p#9#?g@y-4rEA!ce(X2~Gr!>fS!FN%Tv@0aq*;f|lys)BO6hpV`g#tph3sTc0NBNF2;d1jZ}7#h*b57Poo@zZoc($4>1T`vCr##|gBgpi-YLdhKuuv{`E<({wWU&lsSO*Mik$duuG(KwM|i_N&cns)BHv%@n=%JI$Cy$>pWG*2HG31Q*2MsP*j*2rfGBj+VC0ZJ^7dmFD}<0s|=x+2z?D^Wc6GhruQTf?c@@vlb;oSi4VNUzeFSwNyg3BohUeFvJ>XiXRHsGpkFux>18`tR)R_Gz|>-o5Cm9+jarw_*Rx|aWGR%Sv9MNarAaMgVO=RY^+2LlSkoA?z4NF=Pqf&aAm?O-)vIRtlFK|z+a_bogoz@G(OzY6yej+%F3>-Ohh3*&B1JJq~63#@On8~wbodWx74~=O??K%C-^AluuHG97xO8qVaY&huu{P9wLm|DapGBQCH-3QT-CbJYsJ%DRomb7oD&dl^N6nltOk=>iL#rzDFE0bg+x4e(2W0v#(Dt&LZjZ@qrl(7YD7~Zdpcm*FIqphs<A~C*oRDf;B4pCdf7~2YqHE`rZ`**vE<fAa3R;l5Ga8DJ4)aOtD)1JuW#;{c?A^&!T>D;OQ5X83uO4FD%6NkPJ%GJ&M7$I68b)@-pd}vbs=VNr11eO{`29Ze+$g`93z)%1|#>_=vP-A^2&jk^Hvl7LII#Tg@e_wipVxAd2ZwAR4@Z*T0WW^>-ibuD-<xO{x2!&vQIo0%5@kDuGOc;K;HB#a;#4vyA4%C+-Xu{Lt?)(V^8KMeqa%;$X^JTxnpKlq;{oleeIiZgO?N#Y9~ns!~zT}$-%xdf#819^XCMuq+S2Oje*u>L&p%FVj9$2k_R-PaFx<RW^L?5hRU^m+;7Nu#?UNWH;U)tdmb1AZLbR(R@&4+t4D%bi~JN2)Gj7C5bX?_T#xuEtCd}mU~2Lz;!5a?@34h#x(06>54PL%qHwN+6&6tjH0yOeMa+dqErX2jERz5Jd48Mk;MDRJgM5MH4YD-NgLbyenRp-+fp{6f7#GoZ-WTd`rpSw+9k0Y9BS<mvB9jmBC53JNwq6U9L*ky~kccRXt1u{3iR;(IvK+gGl%HysOqb(#Def?#Rxr(%Y+*8RGt{34L~mGe5S%AqD2ob11nBD80pcP3PDE?zeohTn@E6;_tXXUHFL{WXCn>IOk4qGY13@9Gha86v#AagM7amIT{%})~fcpSSOxEU}a4sy>k^F^e7|h`^mAkRxUXy|TAkpzl6Z0gR9*3Z)sGYPUb73bXoi^YMi}DK*`iKiWr2o4MDTbcC)Jdmqt0dT`lLRSDt~M!2{qOs}td8Q|_vH5V!pHA7I8??<ZOmTv)!_F4MJimeJ#_JCv8DHg4Jo=r2gM~-jT4d*L`lEt8jpf^DB#LMDi<Ok;MtmUna0bfI2UQ_U%Hpeq&#=s7HSJFi{-vo`TlFxthyjjY%BXO%&W8_pNUgr^h&ain69Vw)da=?T+ueM%_Zf8gOI5T^gNM%iOn*O?tUA{&7F+MRRk_IMtFcC=IPyt2@leVC^Z0*j`7}PB3g5Oad2_?f6X%Ki+epAI!~|kA@R=_V2`=hI0hNb94)}2o*<Um9Z~AKr2P9koRq;dLIgmz7RLcg71Z7WjpX5t-~2s!=Iao;&n6-+yZDfQY7F=m{l7r!G%*F8{aLz&cXpnYSuu$&mE#@fT(LXGfR2(<0_SF-j1q3q#V;4oYVUANm@j8$-JaP*Iq3z6y#sRyuAw}~D`hU07!gZQQIMWalZ_0+k|kO4$u%*~m;s_>c1)}2lmfcP3|wd&SZ2TQ(%H`ot@!Fy_Ix8PP0q;2qXp?;esXLlTc8RB{2w0pT34i57x@OY38P`H4cGt8>Uw{`Qj(e-MPM8h)f5MQo&tQbciB>LYH7}=-eoSbJPv*Zz_f?-w;)Y5hDxvMM}y5&`|e1W`-sEj4B8ubF0D=7*#!8?*N!hxr#BrSgZ%+a@mlEHSy}XwjEdSsIOUJ#JfqZpN|0_c#cE}yqxnS+Igygg(fq1ZMSV>dlnP-^ZoY@se7y9|EwVrUK$?;kGM=}mw(UGtT=Ce5a3)0QrXiCvU#E3CK~Ddb-Zjh!W_=?miJ5aG(vrQQ*$OTMMiv%GF4vmw(ob<2hYj5)lPWt+QI9jl0;pu~Ty&7V3U$*FPdY%m6kK~+3XOGS59%(yzLU}(2Sb_pUoCSY^vy}^uXxj7HT0PtI~N>nbn(<&g-Qj-^1%MwM-3-r>iL$eWLjbQd$gd)SMa?IS0T$3%q!<JdQHAZy4g3iib>MuNZ<mJ?%w0D)0C-`fSoz^D$KHB9L+oW5W;z!v;&3V#k6)_f1~N9K9YAPa8kXf4>I|AbZUuLc96TXndk9M*5n@R-7)?^D)BeKE_rgs1P3Hr9A}NSrlKg+0i(P}3xP2{3(J_V>wG}(2J*xN3G8?BUr8>~aP@u5T}N<RV$kJVCm>HQDQ}echB)t;R8`%5;p1lL7kj>$M;oaTEPrYYayW=t5lx6);tH1V4~`o5W--40`H1DZsH-6TCH+({|M`yZy3GDhdps4sDD;D|5de&_o)hz55uiIQK(NFhG&#L%>&#Dr<HS#9Wq*!Rw~U%3iD$^ypBMQ~%ZUGT{w)XqgxPkw%j&JR{3!R}J8FROHhI{Gj?jR^j4y9X#yia=`NkJWyzsbXI1d=&DlrJoABmfeJr=>u=CXTFF?d4mDF)&y+p?|z*^x5Ro(5=eR#)B66Rap6Xj~HsW(}>C6Pc0WkTmcB{2vqLnL`%YP~D(Uuu0?$>;GZm7xh>vzHM6{WOG6^U4@Ne@{E?jjmZ{X#pSDpWhO2&zN}4fn$i%Vmi#SD=KilBlDFbdIC4vlIs7urZel=<HJIK0alBbw2?>`02=jt8q`-I>FMLFmyxoDUL>cf=lzYfYpB*P{$kvBF_Gb`vFHSr(QPv~$KnMV$PH8H?$(Uc{6_;Ai>36KOEjveOqu4uru@mjBfNDmk<jh7q#O$6bl$rQ7j6`%nSbWm=+wTb`Dj7J`TgM1Rs;R{=(BS4YR=O)CE+o>J%yGK)R|5nTfyY8plyKzVPddJ-=8R5UKrTJDtREdt^g>%F)>q-vw$c8XgfRer)>n43EFD}TY|I}rL%Z@-R;*8%CpqT2Mz*u+_???WX>$zdJ+V>$h9^o5>hUm{xDDf+6c=fNjWBYx98xnMiRlR#b+`eV5c;MpOZo{n430RB_{HLDw*tt-*Pg$EFx25t3h7fvpOv`DjIdZJv6spDQG5sUf~&cqL1&B3VkegLqms~4s_z6zi%eJP8%G3bZoOxZ(0-*O2)6T(9;65gaeATbCo^f!6vtK74mN<p5R%WkNxRm8Errn+x^OrEPLUaW8D>7je^l`QaoH>VX?Pmf6g;dP#r9&0?+=RSS?Q!6s*aE~L!^im+EvOCA-O<Tygl6X6G~ZzDni~aDY1$6Q{jrKXiapU`_MlmZUtIAvP9XMZ#RuyYp*PTclE=nuS5dAQV_dEDkWl9kV~;5DTJ#J<^EpQ+?DVeh&N|bHBJY*a!uAngOBkReJMb$)Of0jKK*Q^w~MHYIhBir)<00BI>)6Y2!JrQkDiwY*CTP-K(sx26(#}<9VEJonw~t{i)a5B{I8)J9CHN?xEty6T7~ag)1Ab{LNg3b9Jxr&TRqMyNp7_&{U1Z=SvgvNON`mU655@Mj+1zM4Ej%@&N7CgvEr+J_|3ur?u2_ZTwDW!6<CrVhF9M@)A@XYN8o(#34~OBi>uM30tEEYL7P2K<5br2?Pcv}M}&Ev+nxHBn;W~;Rr<#OobA5JFG&mbR%>EWOM>)8C+48p7@ehRB+Bv`TRX?Gq@BsLQs{F@5nE9Z=fG^qX%qOPt6dWicQlefbzmP{;f=qNHLR5Y<$rm+Xd1t^hUe9gvC5YP;j&4d#gIA{NvCsO!$DkZ_lKFq9#~@q%|f6p(;bmqW+J=RZZAyts};*=mmR>SbDNlX0#}m~5ms!t7u1C}13C))!pjbc(?@<G-^maH^LtO?Pm9r7sL_e?3ulxd{VBu%v?fH#-Ly%!+okr^usKSjL4mA(fN)<e#7q?Qxgny>w42b6p*b*^SSQUc#8*I8%Nzw39S3MGV#-xiG>%A~-ti@%;!aW!t@+<IOKEDy-nb?+B3VeMgUzQ-Vgi9T>ox;47BZ)F7BrR~WL1I68Tl3_S`kdDx-{q^iUmh;uFk6tb5$9Uk2<^V@$bd2p{d;;KusRR*|f-dI9PTFHAH)S&X|o;L7{)$6d567xV1O`en`(2ia}&)k1J``D;Ow;T5uZ7*dQs3rZ~jmo3cuyPv9D&b@_yj<DA<9hO~3M_HX3<ZFZzB`5K5VJN!rC-?*Ro6@q$5zWI-JWop#m?dpOW)w(lNjDqtn?zn4Eu7sGCRFXUGh0WkirO)<9pr<={S27=qYwA1S2te!MN1>{fYItnFd-75bP!Pah^6VQA$`%xU)&f0my+3JPHxZ*Oc@4Oo99#{7g9}=}pry8(ybUL;rM6-_+ZOgxIsGg{1ur<zxx7vfoxFHVc-grcogVS86O?*90b8mamJsHaNMWXBhh^DmBXAR3t$rwnWxeBTD(XQx5+zT_I-wX{zK(kUpkhiD8<$cnJ6)w?R-xHFMVFdXYFXwec=*%>MO3|%K+N%kz~@T%var704T?!H-#mC+2PsIy&+3N|aD?3$qS!^H!#PCHAGiwrV`tmgc=oMALz>Bei`hVc6%?R_*nK^GncP8g>a0qcK>3$P9X2^Y&Db1Crm@4;9YEx)@}TI^qRmGCDo1890b%MklDy%UJFmP3%JQUWq(NRF3sR8(mZ0<fa$|?g5nAZc6rZxnj?;P~+g)v~+q$DcQZA@pWuDss-}|D8p5IF2qu@1lW0W#w%y!3L`BkptC4^~+mpp2llAX}xaJ%_mg^>`nq?`(j%f*7@-{1aK=%8fBS)4d!+$R~7b75%Y>p1;L)d-a=dSuDJmf6wd*I)`hXU|a({dKu$irC_k?4IS|Nc4xv-6(Aj<Slm&j1#-7z(`U(d!m+4w<(4LQ%@X3^uA7gLPXl_T^Jy4m9?+4oP7@?6N7Uc);&By?KS0^W``{*)gd=X{!A2qSfOYQYTza~y%QtPrBBjNASvQq3IyoISV($f9PoN#(<og2qv|-LAA6dHR=NRbKv<c|iZ|No)Wmk0P8G8D*yFAyh);v7%d;5}Nq$J*R&l{=Vt7|91g1fUJlIHx)*qyF1YW38-jEA*`v}sP@a(fv$S?o3{5;sx&tdMu(14rhBJj}(3h2oyLfAyzs>g&V({Ca>3|Ce%=#5*C?G!%n8LqqW8AifhO8K;1(w}z$kpCWl`s!(yP3x(2ozV-3_X*Nq;V}oC-(buQDR{OE#;|U}&8Nf4cYm!9C!Z6-lk4;!K=L_HUPb5NyHW8DY(Ck=Ot)+~+L6jqzsUQg!Kf_sU1~dBNQz>~uxnld;oVvqM<)+Zs+NaA3P9ix71>K*_kx`RK~*L3zPK#J_c3@ZZjSbkpHS{kKiUZa)2y-|DfIyjm}x=fYAP~RT;QjDnA$fM(KkQuW1x>LUxM}?gm`+R`V<xc$v!{P2&8(ypaSymkksNTxa2WOcx}Zfj4h&-a;My9I+0iC7_uWfbqjZrf<vd40Z958Ytr`SzSfN7$QBf2sejTTBV$%bAB3WbdQN`2LweUMrP}wQ=i;Pz=0h3O3ZLZqw?z50m|l=YXm`4go3Y0t{S=(W3L%m3xEXagr|D5+5<65_e6_|v58UUc>RkyX&(7cl{-=i^c~{75LpIuUy}Q!-j-lZjz2@#L(PQ-<mWLZxSRS%olrLBw?vJ9TgBDG6S30x$vOsllkG_~-+UN}@CXmc`H3^a4ndKoik~t)q03l8-68hO4%|@Id-Mn~&iS8w6--^P(TY?`@60|Uu$670VVFe$gnpEaDT?GQa3MzSgM1_TYF6~0io<;7<#kKxKm*YFm2jaGA)eXPeHSZDd9zjQx4^QU3C*A#jc?ShWxkJWnSd8T)M-yZyVKCYO9Yi?NkyRnjSc;zC=a7r|ZQ6+Uy*y<$g%MTbm<UkOud+yN4+~h|kaJ|7apnmWq_Yzw;>s)s&#3|EKx4S55L(?N8*SbaEMBRWbj#5!xCutjrY<B~?0W%J(ZbqO_Z1aX{zvCE7AVPI#HO9Zg#w`PrrzPE&yMy#3YAX?l0TnW4xhGzIQhmuc8{(I)VP(z@`Y$Jvl{nU>2|)N-~@vq##N2ULXhD+)eKDMzd08LX!GN$tIR1+<ArJ=<?O4Mv`2Eh*)xjCnVjh&p{f3z2l9#3v}0&$<^r~xH(wk3>)-z+)_recW$UpNeyf>3-EtY&B?-&_G<M#8@K=Whl4&7@(Xc1Bb4j3eFW*3H!FU`n*?Ja9_b*9#pL?FRwjt1vjW8GQh%e+afhyVon@Sb5nY0&wCCIb?AeTu^M{8833chVoX98dHT1(gCeWmB)K+4jIqK}2FUtq*owFcrxG*=Jf;$pBzXk~Q`_jVF0lWhS-|HAUp5Of0K{~MEZhwnxh;R7>fNFk4dKSG@*q}vW_HZ^SXet#e)({R{hD3<l(K;&B>sC3d>@w2Hr)K$0VB)FHFdB4xr_KhD320o|;0ofdvx(8>bG=tAs%?EzUfgnVQH$kklqE3<D7~4<(uLd}-8vw`NsF^flF3k=B{&-pliU)GQQ1<Oa^lVCW0H%9TWY=$Kn7Qgz2cqULhofnvAT9M%cJgxp)G$$YzlX(B@&%={7wS+j79AKQI1g6A?L<v7VtDov49^YoR;qsQW<|>zC^7kCUH`<qxLTDP7g=b(X$FL_JyTrF6-cVEv3A5T`~-qMZGHEyzoW5a008H_M+U?zCI*~U@qCUIP|Z{^I22X9$hxnUgFw{*Dg<UB17xrK7)5A^1Gi;y&J`3*Z81Z7j?WO)h0XPvn+MdLt@EkybdyeVbPJI=BJh)6=i&cSyXXCLa#TRCb)&pia$Ns{Yj=V5rDhjI)p$-N+OhB0C#-k4FRSt_)av0V^Qr`If<h#>6^^=mNNF+YpscGQ)};9eMZPM7(gO^EfLj#SYAg5Yv;LWRVpCU~RjiivyQD}`z!Z+N?sqs8P0~4qg?jHig{vtosk)4f1%6zGWkEg{_9!PGHU(95d^jSWq2YXhLiq{zafNu!c8kIcNt3VQ1Lp#S6VJ{$4rjj+%-vsp)YD{voVE;xlw%NN#YrEeVyfwc!Cel{GBSK>bQh`PE35Uyx!QjVUYB`zWOGf3L9xbpl=<D_YAUo40;-Hq89o4Qh}zug-$}#vAOJB41M`Gr_6+vrc{a4TtWbU8N1hBwEkO12N2%fT@jBJ+O`CQ`e(yvCuOR&Yzx2OKmH~hPj{(wNR$>tgU=wjg7$RRbfdtb8fQ5>MX`&_|Hn9aVmHKgQbShOHRm}RRT&OChR;*dmP7H=BR*iHfT#M9?3ZtY4=_!!5gA8^llnaDJQ6?<E$l6v0_+VGDHlxT@sLsaI+0>}gl}f8HhoF7kV&vG`tm-aDk(Px;wOAzT`k)wtqtdw~Y=>c7R89?LsCBd9C@s^F=9%rPvF&HIOm8pO11hZdO-;5uSGS)Jsf<tiAGYZINoUP4QAYMRGmk>|U?QHHag>cFAXVSz0?f1_eC7llj?z$JY3%c%J{`;2!kk44n=S6bC<;<#XKUuFLE=TnGI-9=F`xUIE&iVL-S2UuPsr@`RG(+_mhs6vbHSP}LP6R+x)vzvV*VV31Ga&YHk*w`gJIch+~-opc&{<on<HlcXGV0#E#3E%9AXVW0|gtZ;QjO2m=DGw^l7t8fkCRGuAyS#1&+~FnJ`GUa$+v*s<Wzlca=J0eKV||XlQ6u4Z4WQV60)eMXH1|*5ZPDw1*XuNDh-ZVZta4%QTt>x9mN@-O?^0lgv9(ZywW<h_F5!<$TYkM|AdL)7rmWUc+J81*|r8Lm@g!yPZD^!8xl8iLpoPmA#TDbSBgB=js$)wAIj9ZM)L&c%0NR*W!yi__NjpbZHlt1+6b*mc?xyQkw!U9_y8b^=%^od0Z?mpbEAuE|+bGFmKnj)U9SYq<Y1gLom1j6<7tMlT0O-P;SndHf)#a`Gc@*Add7R1`Y<!x7n{Jsjc;x-+bo`VDO%wx)%A%U2L+(WOtCV3M{V0DNFKfA5yB?x74d`bxRS-k(Yd)e4g122HNd3xZ|j@L=!q^YbfN^GWW0RdIu%f_g6OAJs!$M36p<1!B;}WWPn<u$ciu?U|Ghp87Ijh)o3&w_MC#)?_(*urF+lVk@>lE7NY%;na(I-gi*dj2;-E^^tDe`aVW@zT1>?3+s?`~>Mjej@>J`?dVOR2%+F`Cx$P4Z5b|4Qj}T+a|M;c9!^x&c`9P9D2q6OI7tzE86R(8NvRT~s$2>p24ncR(Gce3M_D=MAB`ijQ&DCKemIE>8LRu#tR^nkUi!ga~VhO;yUIJ9jV0{0M?vN+^JK(MLZ%M^KOOpUa_1KqyMFIIx63-ZWCzI!saL)hd5h(Nr**+&Yw6tY$F!(=-5AeZ<ACkmiv@F&V7;gmFaJokm<L5!qn4+-+^^;}j%?ev(&O0>q8*#hpUG^5!8aKO*)xNQ<ht{RqG>`1r#H#b4&N|@Jt`DTOPY2bpK&^t9<go;7Q)UJIzq?&@>cx-R7`-UkY__u5Y#s&XAq~T!gu$khTtFBFr4tPmly{9gjU^k=hDL)D-En-566KSwYHefTBo2*6BRPic<L6iRbzPi_!;zR{9h8T<w_NfzXey$q)=Je61}PCstsUPe3THVuLemBi?BqcMJ2~(G1OyV)b(l<bGBMSOrEshW038pU+7V*@j%<n7oYV4?v1wucy!p30MaWtu`Qk@d`LNCzEYN^G_b8#5mT1Bz31!&cZnF`9u+~=3y@gQDhhc$>J$mdIpZ|j|IdVVqNBWRsJM9SR^FKfR={{kU{{7S`KaSgz%Z82N!sIxiobzXFhTQM|bUDucDPKQ*ehuIG-DgLqP2bPyJ)x8zWu)AZA7t7MDdm2V-!w^o2PX<ALm0cg<2UV&4`rlMK6FXtdw#Q{ob<VjlX8SSnIYts>{v#J6h<iN{P!Y#O}!;gN+<jJWT7dPFP|+J{*!uqI@|db@(F*gl#ud!|4FIK2mvMim+#-xD7iU(kivtJCzL+tvTWw1@67(5do|;k5Bku582e2K$dOtWaIZ8~WXi!oGV#zNA|f0J4uk~4Bpw<CYAf4t8wquefFz%c$UPwsPK2WoXu1C(m!i{9;W`+qLIcJXsBqyvakgQx3Z;t+2ItNhe@ZS?#XhZ4HXG9NfW*hH!&p?K_F<M*Sv1z3i=^0%P1t(YV_7ImyI>t15{^Qm!aD58Y+=iX7?#kibeQS20zd%6PyieplL>_JSSSz)MPVT7{R3%Za&qyHdEJ&1(t*6(N#C1N@YaC?Y`7=(BLNzMYH%<|Au#$#URuDlK+v+s{g414<f%qT>bmucE4>_w5eJa`6X`PNw2)Qn@6MP4v*v?Z(*y1GJ+Hi0&II3hl8T*t2dNclPgeiFe3Yk`c1)lGVxT2L5SXW7KpT+cN}84QrofK1RdWd?%g>LSwp>hT480)HkyL97E-DD-wN4Z&h?%ghSbAx}9bQ}AdmDreEt<LpAxy~#Xs;>)Ppz*18hz;J9|d`m-&Bxy>}-!vBK|1et(@$i1}461Db1inM9RBmyt*o8pO?-=F&?oi7c8wboL6C3-8RyRctY0OgG*h7q7jZC?d-PS0>!i%7>JeSoalKo&IG43U#Fj}A`|EM1I?jVzVF;wjB(|4w|l&&mI0Hb@4o?m8l~_%yHoz$ri)*daTyUjYm$Jv%<5I4jI8xOz~jyjv029`ZQ1Q%G9eb4Vd1SGn8CW$vMS$mQNdn|ACM}(L0KejQM{)ga%25e074%a-~yl;0H}PVQvl@YAIR<Kft0`J5vszd3>B3MLiSus{oKQ`F7k~UOn+e?uvrVqfKLq1w<h(2M~$FDv~~-X1w|>enAJZbXrT}@JMu0BKM)pLMh&2!{57T4!kDQp8~FhMDpE{c*|fA>4(GJ!{!oTVSSdeA!M`?mXsG<ThmNR*<#%vWA-b7+ckx>Z`8@!P4+V10;~e6je0!4CE<{4#|4J_`dbZwzNFOTN^8W-0Ya`+p_8uWF^M?9TJJFHb`rP_ms~Dpi+NZ_t3I&2vpwi<AnW_Lrq^TafJ$cXv*y>iBF92+ot04b&2G1m=4nO5WujJ$?ISjVtv+daRo*u0b^<-g4fN3R(29z?<D6MrE5^_|#vPdSu3dCePHnft8u=={1m8~gTJ#tHYVl+nr4=4f0)}>ExGXr%4^x<orphhrpmS3Fa1$iMtOo_6*dFVL^DyBh)84$fww&yG_HtmnlgCYuq@Gb|OMyi%>$*{T1+1oXA*&|tl6=Yt}EaH{)VEMr5ilF;3k8>+*FKI$?>`*AkC^jutBK@8nn@jm`I|Wmldc}kV1fu<bybYh0eY8!yfxU?@WZKNTAwliI&DwtX?I<;y!n;A}`q6`vh?kb;ws3HL@;-Dgyb6#{Z`ly{tBCC_pop2N8%f0IZks|iOH^0J6vmCRM3$J^d?W!7T^OOSu<o<~ZT<CSA)XJ`E16h;lIsJvx<Ntip6+GYDphY$IJNTnyF(oyZp9jPbTmI+2gk_F0R|sZA2Dc){~Z0V>Zpb;)7r+i92Cp?0C4ul4M1;h^@@om!3OGEk$M_^6tH0hEfO`76S_twAc?LOP@-Dr3;-@#AymISe8+EF9SGY2B6*$3f+R-$6>}x-{^4r{C#5;a)VSMpvoc;7U5TdW=duw5v}tk?YJ1;znrTo9C?r!I{LzC&pO3~)&=3;cPGRY5>jE>L_xbahZpR<V{=mi_HWr;#68TyImbzpS{ZW;hj+W9?QWRn<cV9O8wgl1a>;}EkW^@?SvNmQ`KPU0|nheWh(85}q+T3UT{PwqW4%`Da1!3=~<P{aktr&cupcpNzaN~YG(8?CcjN4cenC1}YRs4aq7h#xn;uaK(sZ@*&bF;!PLRqvfc3J7tQP5TOo8>|RMLZbYl^EjYoAXgKN%>~{JM!}gW>)?}-2T_k;|jn^P}{Cvl1txvoI9-7Jq#|fR)iIX07~Sa2(+^xp>{GMZgLA^p;qb2N@bV&iDG>KWBG?Y{@gt9Pf&dL@c~6WxEQWySJUSnrbig8FLey8Yd<-_Ez+FVIb^NDIApxv=%fP>9GH7%aB0iQP^<^;phbG8dCjL$>#JBWJu9fWQ-$ww7rZf29awg-@-o4>t_o7KUZq}J9`lQ*_`Lu5fyh%isNPVS-+jH7LHS@5%(yt3;Q)}dV~eMb-9(Jec1E7!O3JI@F#)LQmJhGc)fW0gp_>jHt|kau!<oc1VOMV?<6jEkCxlOrST&qVjs%rsK&SxS=V4N?XHdtLm=z6svofrS#U}HBVw@q*HvX_x+PLmOjBzA$7g%<H77VKSd4;T8cNOeIC$%CD{UAhPzROKopeS!lG`fiC2#L?5wupIeq`}v>tjoa^HK#KHR^WuO{8Ho%AXvQJw8voe$1D7@KCD<%%F28UcUDOFfi?=e2{{-qgW2`S#DZ5ciQvactse7^b1&lPENwDD6?ymXN+qIDvPReyYV^gPxbKxP%iNlm^b+Qj_3wwasjZG*N|J0N@l5W~sRi{PYlv@Y+OMGtj;}-E&qNfLUdWxP)}@QKbQ#)fk>obBc$7|vn<y#LXpF`wY>}e#$Ai&X1)C?=Mc^vj{UJ@Y3=C`{6^G=7G2%G2J<^qSn#9p&7ZPDy36nMGU@r3${;z97&6ATJoZ6#qGSQ>)aEiZ`3I0OZ)af+>TbO<{z5tA_dlb%Xwa#}g&5gxowOP?^%@XpYp>F^)_}ajnsxyKN^XZ#Lh464X{36BISL!N?%U|KPoUogTmJ5-QuE^(pnJnf#ZnA=+q%Bg$*<EW<BUtiF`I2b3SP?An(kTjYrs(fBFWr3tZX=}EoRFXpe{<lZvYM%*8QFOs*%euHm@D>iP@-7SWe9g^niLxZR_`?S>TP``d5D%Id1eO~7NGhUc~pPZ?99@tD9L)eszcr9p2dBb(Ef~<!2%f=Ff<=$dTJYl6oLwYh(FWU2m2jMS!zfzhY%FHLuuw>F+xO0iSWIt4K$7NKSJrZN^z*Zw-@h{eIrCXw=!OLVBA`LCJnI*n0mn6%;UVaU_Nk6rn~S}@<phOHX-gQe%Fz6v%E)A8=87h1*hKtjk(njf;?sKtyBbXu27?`f6A4NbL-8bHkL9V!9ycsXyce*Yb~ka5n3%c7^-a<sF_rZ#z(S$@i_>R8_-&-gwr??gDE*?0f@X)EXjF4+59A6v8r|=kgg#QiUM2RiqRz4CX7Oryuv>+jhwXIn^#BIf-kG&`eH_PI7jIL*%{h{wPs0(+fUkxotv#3`}MzNbX~8d3fua1L4SW*j)RX9KeplvD_C<9#||WAC=`=Wn8tc*>Z~e|`BHswx<bJ`Qw7C8f0tY`5K3q3!`@JWyuspt9*$Ag9o1#`FiilGhNWKbOd(<Ie^w#ye+ug$k%neJP#7cxpY~&tNnKCp<vsmr2t1rBXWtt}Vz={r4;*YN{;ECAQ`^&ZhxA&1HAXN4TOdKW#5g|L;YYo)MCqKgWtN>Qxy)27-aJ7{k`jv##I12ARK|dX6blq|e2^k?&c2)WHOp5&MRm^ULa0FM?sw#Jf({Fujbqs>op=-r$fQYIdkJO*eYa6v#|wIHLWIg7MV6r}8z0S)ZVs>uV{0e6dwHx!mnC8Y#Hu<C=(9M2Mxlp<D&&KRN`-UDIhR-jjmW8SOX-Sq0u>P{?OMET;Btk$gBSraY6#j>#4_M_BeWymUr6V*0svNgt1!@2Rl-jv7mE!rcW>xb5qgq|6zM-gS0^8$VI`Z}1p&iIE78n#`PIx?N{OGBwsNUeF&t3VLmqm4UYLlMgmHQ{T~%w1m>N9U3{$w)>au9xfkFqJ_ib^kBu%fkm{9-%56Xz}(81c2=qS<FRpYain5vLx;FKSl6N6j58-z~jZk$u@b*E#V&+(FF*I{{?QcOtzCjyCan)NjvwIy_=3{_L%h|HH063LywL-)E&dwl7eYAqgu<G2}D_}*{q&wyK<TB0aZ-gggOVSnC<K2uSd47xTis9rPu^XH~5gKpH@P8oEiTN-rLpaxwL{{NG{lE;BGm3}g)y=}=yLEA@t>KIAqX^)|6*zR^Eyp%UCM@$+j^I>)hZZTS0Bc$K`kU4~|9ndzTQpnDq%dU>E7bclL7MClO1R<f|s+|)W=4++pflk$vC>T%WpCL90SgQ9Y2JoPE=Q$zyyt2vMUOE>=Z!<v$4zH4ZSps4`YS3U~L42&<1(0g3pnrMRD5&sE?HyT{lM^9Z$s|iSFG{+RhJxS&W2eak+}ofLA~IBeYo$^a)c-c&lkW1Uc{MYp$4~8~I&BCB6ArjiIDP#57x|c7(=qPmU-78R$ZObXBD9~t`}Z%%oZcTb{f5jgq<W5N7A0*spilJWcHw)Gf2;;ul>{iTgQogg5CX1gvYc^`E*wCZ7YR5aY#w2vKv|XOB+x;DBAmn~NglCyp7_YUuf9R0e5-m4{}JY(M~oIP$=R3#uNxgp)Ai#%H<)XD=}8|C4_(a4h%_7Rn2JUCyaI2|K2ibo{07OGO*F~j{HUcw4RZ2&rPA5*=1LmoqB0yvz9HY<3;m?+5&n+{-b~Cjo>P%W>OC>kk77tF>hTApi!S#L=%P623$F}BXcF?v{}5`*af9iz=t&4`3Y|_SH-v&Wxe<zf?LHj)nH37(>sUf7cs!~Da%iAH7-1nZQE8l4`Dn!}gd|Zk6$R+c(FiK2f)Jb{Zp(;gP|^EJ?oh5!5Wk%aYvhU3QL4ZN6HKn5iXdC&!5m1X*Q$<LVB%rX@%~Vr+_}&>4+vn#v&q`BvCvNnTCQ8wagA?<^0;oeYwP51V&OHMf}t0arX2bJ+5iIC*&f50!&YzIx5<z~X#xy%S;TtKfy~hP7D!k~lXD;=ZNAc!68)G}>o>)4q=rM<m011dWb={EZiOK|+eq1jt2~H9;s9Y;uVXZLL|Dt|2n?Md6}w>hG+0+IvnIJZv8Z~#B+^b2X~ne47COA|%n=)!(wFzTP$*qNCz_Z!A!9G1nF!nkhk}UhnvqiZO7PM#vUIxaepCs%PBw7~2il#k1kSwSEe-(wO@p9cUx8yRMg;$8Q#37%Oi?0WBgba7Y&3GE&bo)jI6{)%xQ&5~XIH0i?5dtbWQzV(!0!5W={-xJ(H0Oc#IzviwLcYkCt{I!0;-{V&3TSVwpfZ}49nD-(YLJ+$_(5o$p#WL!%wCJ#X0Uj<ibX;&&^6Dnmx}qPJ0-z0f`S8I8p+*Ha;N3%?`Q%_`LxsCiC+i7dHG;l@nZukPTTqQE+7KQg5!~A#T8andJvhyx;_kW@!+bfc!RD1C!HP^0$aOE4)&J29S5{dXCsy3}`C$ub1*&2d*`#mWTvZIy+1#rY*$e*u*+YYr6qB+u<~C)iwo$xEdbknUSh2yoC)Z;yuTRDw25DIe5=g!2Z#5s(9YTYpQ8UjLy!<5%AKBST`RZVKhNPqXU{zbf3czxps}0n*4n>&u^WM%@Wge`eG_HmW9Nau(I##8%3c%vyX}=44gq$^0<Y}>W8HD{GH8|X;EwOkF7N0=DR^6hBzolYMc|~e6XlyZjwC`Q?Hf(0NuCk@hcB=!yLP*k1b%w`wiX9JApRNwSxk@D(SW*UHSH=;=YPed+*|hquQ<x)dS7ML)#WwRbT6OTSw@Xbuh3Z_=ejKUpt?a>9*&-azpX9+{Yiv)WE36_5f3!w{0ki<Wp^KJC2||k6q}5%*b=ReIO1hlqJu-AIN387zQ6*ARE{jjem3DN}G;8co7rZq3u0S(tt3fx@lPeGV;rbU`HN^JG%|%DMc499us!oU9IkMutVfpxhJE6_mgHgFPGQA4~fNGWGK-H$-@y3%WlkAC*1yg&uml*$%6{XGs8m~#;NtZp}qoFvVO_2Nn|x%kTpmW&d61&BV7LE0Ezq}G(($<YQYhTEA+*f<tj&kh82fls`be%)IYczqUHzTH%efRawK0Ah<APR=I<p;C8W=!AeK5fB`(t>;2?JEy{=RRvZi*cYDT~<!QU+hA(qImXfdE#lQUR_4sz9~Le%t=`10be1bmNlxkKCalpLujm^zrjTfT&CwR`HsSl$#IHJ^TqM3y#~EUA?1NEjMK&g&tyd$2MZ`CA6&yy2Lc9DG$pChhWb^MK596&bE40SwQy`DL`SJPqU7Pnq~I5s=n#mv8mziNz;@{^=Fu0VnfO`fPlwRzN;@ZWg-Lu2GK0+A|hXK&C4^5pO`R!Ol2R3jUCAM>2mjNzy@xS)I5cpoqd9RYeq91(gF*5yq%aUa7UZgv$Qit_r8stsbYHk3NW{@}vXg;5Hx=tq8Y?^0WR8OwPM*MhoYEk-lj-PkY($A-ILC-NN<u=(Ly7GCP*3xZ*sg*N_!CwFI2i!ZCr3sO}!PZ!vVn(LG(GKz=uaT4c_Nq0$Vl)Y|TDi~MK`8EcUhcSx_--wgtXY<E>L@`cS<SmQ^oFc+e&)PIOY$GMn(>?s2>^`z%#bPS6zFpzHWI+U|8jS(GgAL7dD!zk@xqtDX&jv`-woAhb>YmN9s2q75X%tbm4^Mst*1M9Su%mkB@=#bE~z|v%35y*_~$m$9<ai@P#Vf}Nff$fL#a&8%mEx3cr6o>Ng|LV3_qbNmf7S7H(HjAbH$)XFg<3pAPlT4gy?1>T?jb5b*z)j$v*tt*swPAH%?bSd^#nWl@_1wi`VFgKA4K{A1?d7*VGd?DLFKNBjt2hclEPd`3tMV5kn}Ia7kU6dD(0x&tc^T42{-&*pP+$&u3>beGr$R;p)MpU}MVU#m)T~sc&zpWBi~={nxQW3%+QwS@4o!dTTRHnUbs03$HDfiYVIe_r6gTeOUr7P<>!blC2k-I-P@*5vV*Uq^J@-q8+JBFK9hq^C)rtiEaBQ3Q4nVBZbldJ2@AU<dNPnUq@@)je!r0uJSKGbI2GPz*I^F}?WG?&49U82oume>U#zOSyCJVp}Cf3ZI0G=4p)o^YeA5s+SEjgsz^N1yXPPF6b93(nR0%m-`Ng94NMcrQ|U?0b<Hr#CTf2NQwgwxBS+pEKg4qKZ=5(^7(u^48epC@OR1_y$zM+a2?(sVJ9nF3quY`W#bH1HkXcNKnBK}1V8uu3##j_|M%jcCAiSc%p>!)0ZEy~H#GS}iJhrY}VD@~~FOBb9)hDdT{Li81CoFu~K;oi)3*OP%bZ5ZgeyYjF9HjckC=6sv@~kFSdHNktU;Lsi_*s$6F3a}c@-ye*ETpk6lsa<`iGOHCU`6?ka@%>;G^2c4vD+r<yXGjnc%h)|R(3im~gBr&9;^-B{6x0`1$38@v35lWXrbkx5Cv9>}_L3oC`iD&Mw-RBT^sJr&PwzF@DJmY|xh>9IOvNY<PJzCZAb@Sugl;9)GegNv*79ArIPSFMr%vF6R5Z0WkPh;x(K6yLcIP0qJbAp*RTW4*qSuG-)a(dJl$|nv7@T0!UJ%o8P$f<(b!ceBSHGhWvu7^n)?7mMZ=&~?jFC#F*mpOA#!653bGJe&dJnrHau!zfY5@6McFaptMv|INh?N()gZwX^Jaths(Rjd!UVev;A_BVsL6Be~g<m_Mm1tsP1WgQsnv!7?_Ec1s|nUYR~x$Odf)1}DNfgt<mDxAkbFSW()%q<lXR4F{}@<UJaXh5<U#PX2eF(v|IP)0)saEif!PM|6?3_?WkE|b{{(>xuj3Pu_!;NAqyIs{~7^NsTVEpaEm7?IqW*Pc8Nv0>d8^TLI}jx6CBNLz};<6UhzFkcg*pcmMqD&I*w=)P>?3nZDiiNtaag-ImGL}&S088E&oT<#iq5_dFEKnr2?q!c(+Nt+<3=-+J~^R21yD~lzb1ev)>9w$7YKBOy`Q*qdbQV}x_E4{zr58wh%`WuY^wEY%Y|Hya5FnJ0Y7@$$6XW3ayI~pN-NmXILVwjXLR6)*Z%8*rTpg@I}uXNJj5?QiD2*7_<UBtUN52Lh`k3`DScEmzTK`!qUp1ImcM?E+!#N4z_G+FhF31NoGhhHvp23yw#)9gkJQGI$T>G=r@1!ANT!bF;#k*h698Ew3MVhH+ZSRkdJ9YU2HtiS@1ORYpoHICf)sq4T>kk&7xdDXJe7$(+`l5)V)wV1hl2IID~5*#-;odGn1INJM|Jusi>w&)kmh4{EYHAIwe19I_^#2#fxHFqA3Kxu;TB@#^Q0!b1anVxQ;t*{h>>S6JzVOY3x(3L9c0;6gz=%wp=nRT>%O*Sqg;py3}NiH%_^kx0L(}ah=u%gL}TjYJ)|E_(Re@Jl7ZmlMIuMy(!y~l&RR~u*V*QooS8%_*IA}(XvxX)zO5RUVVNzbS6R|-;SC2#AYdM{EK+a7ruc1T*p#=sqB`niA^opf->r~qh=2{<r08y`&*TaG9x0dQ$9FaLO*JzND6>?we;T;=ZRDkI+<0)j8=KnJt#PvhTu>&^2yK(xZ=+SK$FNSB6PXcLDI;D#j6!(bSAQsqB|VGR{e^ClI(R+>^p!{#ZXH%K=Indxm@SH00+oy$#y6+O2bQLp;{>hx0W$px^c*3WC)RLlYh=)j7?1t~@VP5Ma3EtZ>Sek0{MPkA{lgqq9uk(7Yk&Tvvx4;vye9Gji!1O6xtLEiGt67z(YvRZPj2=H)So552Tx?OW2dI#xw?qeVxTPRiI(~d`aDTkQfiF6)_(ruyqQa*>RQ#iuHQ%JNzCN&3q2?DbD5@A8=9*mq3?L)k|86>e}q*y<oAzmvc!op~Tl6h0mf%N8SPm&?5YQmvQ3VIQgpW+vkE`lGx<jI9Bo#ts|=RgWMm25n`>kGOFa0ZvVDT!wUrDgIAXXhZ2Gn1ji!==b)6jZOT)WU5CMpoFe8*i5G7IGiIzBrfV0g%i03`qDuKlKps`l*Edn{@{STS|aY*0PX**{tOOiMoqA_=hiaJ=RM}&G=(lj2CmAI!QG)bP(w<J=siynyIzHBvsOZg|Zq5ulr}SAT!4sAqT3yG+rWGm4(?9f{`8ZAh?%m=IO*MVvK&O>*D&u9f$5y3Tjy~`$#;68*Z8VOZ+uJS_V8*olK>+d>K3t9Et(Qy~dhZtV^ntXzf!cb3?}J1%aJqgl`)d%&={K{OZNwxkP`{Ne5{oap=S4jq@k03o`Z0%N;N6lczf6l3-p+xLM6~*6Ie#9-El@q<qj{BxLq|$kVJ%ZO&IAW&rJ>hy5maj&mDfoR>E^)?TZI@ptY03%g7WshIPi;t>3kgFHbr<eTOx>;rlr%56Bf+udO9Lb21*goV}9MKw;6XC@7AmMc;Hqyp=dw99uR5P_B9j42=;xj7mJ60GFt1oKw*;!;fik*BV+0MmH#DBjAU4eK}onuM>6%rb7PJU@81O$w^VqQ1PNDi?HrXGDbd<_D?avlf$1RAG>L7Zt=3@8Ns${9<tShQ{f%Q>a$u<NtA>C~i&F2FkR$A4)=1RoN=jo?4po1R;J-8YPq3H*?yxmh`iG(CB6M&KI&Ittzu>;o#5QIO*n^LP*46cyf&)1DMbsUB=}G4eK<o1PuKdT{PfN=o`^IDX7&k(~z#mVo7X@<VZzojr%)6mNrxX766t2L(n{vgtq#N0yAQS-Bh05%EF-va?gvNVErB-eQ3qa?r(Z4bK^dE0AMwoo@+~F)r28p$%k3~KJyk|z)K$Y$)sP>OMH<fkA-6^DfFoYKa@^NmEmu{tUW5z4vUYGy)ZJ_512xK$Iuir9g!oexVf;F7Sac-3`-B44a#>Y<l7TMP9uB^$T7$)Qb1r~Ahy!YE@W7Q29Tizpl<@VUOZxdxjX!>p2>R-1AC^*<Rrk&FW^4N3>~2e^1g@9*JyQE!i_Z|xplhQ=W1jkt+$Kwvz=lrBX+a7lsJuWfB~#Fw18#mX_khmS+i8U0{WCgL<cP;hY@?9st9#*5>4Exe2H(V#Cn6g%ZZxxq5_5VMmE6X?Z#)__y2Z!GmX+#5Ry_Lws$Gvs)4CqLoSrw_C_%rr=7$_a7}@YVcl%zvq_%-_S2`02o<Bn-2_*}(r#(O))moce(Ma$!51d({GOhZK~Jb6hH)SO34+C5eXBP7AE{eA!%_0!TI_$zy^etuIRtIR{sp6j#B{V5$=-t^re-*Ji4*z%ujD4``K;27YZrkc4Y;SivoN(b{(b}rZ$UDIBLy&8d3dBnz0#1#)|L=izRp)EfGl6+-;nz>ce20+wUhXS2n+ds%=})%<~UYJ!f>Yw(Ph`>i!qy{u1<UG4J4U-oB7*UWHXj*{k3rY73m6m9u_+y>#&_0tQkMVcfY`)j^DzM4rU9r|9XHFX|^^3WA3ZOp)v|H^X9!W#kBQ2s8N&oqNTA*;AfdHY6jVD^8sbXOSnc|E%36|eW?`hl<eefGVwvr>X5w08{)Sxc|RI3Ai#_RcZj_=6t<_>A|si?R_{oP9qBQT7=J`bXkBTmbns3yyEEl{1P8oF#iY2!2USHPM-(mh*s8Z^8P^of=(>4$41bjlc0^*?@a#{Af!+(#ZO)HT=!*P7N``5hBxjyPL68tB*djNu=`Q<*wvjSq+5QwI0R<J$8{C+8kwJdJ<fB0%)ttmD__@UY_|p|TR`&qk7ybMWUrk8IwPqVc^VHUQ;z!@92ZNyO$N@>Adx?wc>~yASU`fQy9F$+SL)S8aLi}Lm-Ijx&`aqwK=?569h27FDBk8_Ywr{B1H=G~o_ak<`z49Ef?tpL!rLyTu6VYK%31&3tHJr#XX6BPHBJq{zMqc{dv3La|*O&PD04TeED@;ZUF7S^bADDSP;J+9Y{5y_AHWo4vrUT5FP<J?+eaZxF{FcCdogT$AVYRhb5gfyJnsE3eIz&4o=3`?fW<s+BMn-f&u;0ahH(D@4tjl(RRnm0KFqDaL$E{@CaSX9tzmkT~7z%Em*{nu@U8rDUMs5C-3ln@CG|Zk<Fs|g|tY1&NBqieN(Gd$}>)<^8ks(~^NLKRU#I&|Y07r>0z*_ChvGl)%rt^;@`MPg^7eS?(VXvwBLW*m7FfQcfN;__I0t$91fct<4>8jO*_Kt^XgdITq(Ri1zMIa+>8To)nm4mS>$M*ASu-u6+xvrfCHN}m<#R<`!Bt2Q!+YD@;3!R1I{Y^-`Lxr4(Y}qGpOc@(c(YWTK0sJtUkPpoAGO@`UKyRTp5xVNvRR6ruLy@6*$ff4QGmolB9u-0baQZ%z8tA9&6A(J^(<`fjhij_&=l&&I43$Q}S$Ti;LTWt1|2VY6f&nkr6!7b1&XI2%Ret$<O`G#X2S<w|luY*0$x0BGUP&{dF&IfyQg04z_aIfCPLMK%qCI0kSvyO3=WWt;^v!aIr9&wXQ{$2L;Cy@U_I$z|8>f2+!Bv{g1v<^JJHT^FsZ*s2HOH(>almqr3}Wegj4wM0+)an&w`(O&2#o<a0isf1;|vQX3Y@FaC#Sax&Y1&35}0N>qo_Y50;(`+|H3lkcn@rM3G0nAq|;8a#P1w%gPI3J7AcMSwV_|elpey+>7<{JQ?$9Kphay8(8rl;3KwlE!0#8>dpW})WPmDKedzy||JUTlX`o8^arho5Z&ciGh08Ljm{!CGtpLFV0wpwaOHh%ux|+aw49;>Frx$A4rk+0Gx!P(Rq*Uv(Y@k7$G+_Y`6B)JO&W%|EBIp%jeT(M(WNQ%GC>q;N7Rwx(wP1TjP|&(Sjr8is$*Ke4MTH$yXRIodFr*Yv(lxNRdh4@Hvhvmdi3^T~8$s59T+TDenRJT(?a!N?`W1XJxO9h$NMkySQ9gq*tAmnC%ZkBxRdV?yVSd+k1F|e>Gr&FcO00|qELUqBOmhr>G{8A{QI6qf$mxj=NQ@RB0|UdzmH3f8q6InFXt$*nR>bdd(seEgL`|y|pyUg3V%$;5LY_+YYxicP=!?&6qUI`!Qcl0sGYxH5s;5+jLC#^1>HBLlp_({YaT;#iH8AZ4t-NzR{r6X}Vm|mL_e+e?#TC1&jVouL;OyLd0MTV1yTV5vaCG}d9|AVQ22%)baEX1$D>;_YH;ql;_BP5bWO+&p1^)M|$jMO>?up;agYX;Yx>4#BPYtTtq4d6FTohQ5RL`JtCfdqI_Cm&%!d21V`tjO#H*#+dLq$$BH6LEDa4%8qmC5jklf2hTFPn>P<q#NP*EamsV)06^SK30`;$ay>izwcNLHiXLk|Pt&Vu8(SMC8l@l^pHZsUzS~U|)oVOO?*THewB0Ur+(5CaK;wf_q&4dbbF4{_6e-QZ>3T82VIf4u0?yrU!iCiF5WEHo_ie&KL(Z2C>n*6qbSO^=fQL6RotGn(oe4qXQ9yDM8ZOs00b`y5_T?D*)bKS_kjqQn&3T<Xfua#+f~CrD5a3F8wK34UP=#D~9b&vEHG?=O*|5ep0=)7~7T?$bexK^YAF?_2#YM)B?8jKA4cG2+17QupwrKlvU|)F5vG)i}U{J+M+Aqu|LXgfE!5!6J28VmS`i=NiqTq9wC**!84)`09ylL!B3@V5$;i5#O~+P(#YjzEBreUcv@j4KtBiuJ}RXR{Q+hz{p6DELu9I{MY=m?&0zKW%`4Lyt4u9{ECaXHbkbBcx)s(J%^|qSaFf0t0wQ%yN<yp#zat5YIlCqv5|bCyp&Bo?vYhKNqHbe~nv;xFJZ@k_hoC+yNIhXdBK(Zgq@GC}oI2j1ybb%__-=6w_`&O7jSff3c2-Mz5Rj6gQ#dbI=_flTbXY3CedF*{3By#3=hSUL9XI3bPKCXnewgf$yW~pORit+Xma$HUY@0j7e*s``jU~eI-WX$NZ_4pUByk?+ZDS=L_t-N%nZ7-h@MF@2d>*{Q6EN-cJcG~(-q`$;!lIB0&pgo-6OkO6B(1mo#LB}LHjycOsz7OU{p|1oRdl^g2DqnobQt?}`Y|J^{CM+2hxi1`%HY8x@wV~%I7s6rkd`VA3I8kAom3wIrImX4r4}QTRt9(@umUt^a&5afc}V!B`)1F3vugm|AqTR;u$D%~a5}eyT0JW`ni%25;Ag)oQ;1tY6N3!&Zaw^MZg`A-CfiW_yA#vfXTN~scNXAI{jTPU<1AFv&Ss79AiV<EjtatU6frokVps&d4>nsy7O5ROC-D_G1V_b|9W>?F=>-*!UPf{!V7H%>cTg+o3o)tn0A#19BodsSb2ILArUm8ThUxlsSddZWsQ6G<w_E>EIVfy?sRz+{bVE%+*P8kf$&#7Z{hJ<wCerZ%8*z~ULci5I5VGV9RZBg0AeI(ir=lfp#8v6(Cy{iwqb8>lUOG1EDEZdt^B-3@1BY}%3z@*Fdm&W<$XUw;(d()@eCyVu-}Ar?rE!UQ5(7-0j%w^b^ww!d11VdFP^Z&GrptbGz~6A3lyd;1p1h?&lw<0~aw(|9c_`Lu#~8Zz4@5H4PcCJ{#g?3fc39;HP&GFSZ;b)fBFfIx%#8Ds#SUt4rv(nV93X##h+pK$61oQ9p;TG*<R><fv$kij{5@>xk*%s2o-;SV@}=3ia_h(JEJN{GyYgfb!SAB`;4b1yV9-0_;!SSX?rodJ{wuwmR%&(m`T}5;lrb{UDNzk@w$t<6hv0;3K?Rl!ZI-elPwn=Z=KxQ7Au?ERw~(#Eh*$ZFAOb6TF@OY18!;k+b$&5U!U~2lMw+>l4?Dp(w(ZC}d0$``@)9WoVif>|M=o0ww7Usnq5&)ju-)G=6O_tp=-@J?4OnwuJFV_UaA^f1;O!K>%nlpwB3b~%lv{2^L<mruVAOgXOyk4?RB|mmWqAmvA&Mx}hkC|WBH+qIi$&J>HS6vx1GJu_X)hO<auIx{9vd-lR{J#;-|9&0>dnk$RCqvCV0}V~SNXgqdYwtg^&V^}C?hrWm)dNNiJnlj;vq)95+<gYIF~J{d}zDuu9Gb;@f9O}PLLC--Ho*0qr9_@!(i=J>RGHsEUOjjDqM<cV0~s$2x7~b#5PnS+`xb**1uufZvjq{=gk>a{SBP8JhUTTx~Lg5_;no#sG!P&rz}N+Gmo~HRnm0X3?od6FnA7co%$xgXVN_A^9>y%t&mV{qR&wl!enN#Wszu#lHZK2#vZnKG%YN{Cs2#PY}w#ze}VQX63;=Eg6rI|_tc1LAv{J2@b;!a$#9SA3n*bfGx*w`h@pboc38D-GN!or@tw2Lr#>J^*k}xQ@n>WX>}&TSFwB@+%K+BO?zJ}5Ad_PAYa*lx(PNX^OKEE9^)33xfd*?XEmsKAvvOwDQ*Emtpsbix1PR&N8+jmhiY^O5LY0*_Z<h19+F^BwfDy26f`|Nixy}jbu8MwAP&$g&xZBfwS*EOt`&=r{aaj&)+q@4TrXaWgN>Ts-o}q$^EHRC7|C^4n-+uZw?0?vt5WM*1E4<T2B&c|6BuZNAk@p;M#j>kFVnas;)!pr+cHIaZg6QqZ%?MtqjHzf=(jx006*rgoAxB9j!Q}qI!a;?cc?Si+qg|NCxH;WEuIH7D67NhudH}sof2#=+`$*3`+|-i<IGNB#;^c;sz`Zy_<Wxg*!nIO{Fe)arT!)aZUg<irAQYEYJ95Rwpsc00@QDnTy4P3Ih=~!sS+0SK8eh2BSW-NrWm;c?O<z=QjhQmMIB6Th3;<(E^m3Bz(c5uUCu7}Fr@Cl8+NE6&JBdIlkyQA{wE+k4WC3Yt@6O*<+r$AE@|#aV!KTNOy`@;I!^*v?U=e8d?RrGmW3Ol2xpP#y<R}G%8PDBuUECCw>fO8lqTCn@&v53BhJK2CPspM1TABk^&wX*1CS(e|-X>jf{%wJKB-NY?6<`UJTcBw?-tKe$y!5b&+}e7p+0sZ~=L;?`)u^HFP$|Nl10v&%6<}DoAks6+V@p0*%+zLaGWX85>0=V6T-wo!Oq7U(av8BIkvyC9OJpQ)$p?3EvNQBtE-)Oz*@}w2198^tOh)KLL)OV;y^ZVq)Gi%)PNLsy859X8PbMWsKyq{7Uy8xY4HRP|L4YH7<9@}Ib3md}e_uo3P8-B&k0$d9S06JP*>)5*KirES8<d}m2b}%TI%5%ac9=b)=7|vGh(YM(y~%urzWo0QXFaY>$r0XMJBH;-7VdI!yjJ@77&jb`mUfGcJ?sH_I7&0P#bYUeIyR?A>>UbtD<E9?YSzV)vRX%jK;pf;bI&_Mj2XG~<&bpt)&t8&0n_y$l!^aM5Jo&EX<R076j?Ir5{5BiaQQFHd)SnPVauieCv*CdzH^wPj5Q^rQPgoUHAdK+i$4n?r@!{JK2yz>eG{@ANHBW;NnMN7Gnu<u>3epGcSWtX@$&I^GO}7vh&EglZ~Aw44^Dk2kwD^~mP&0?{cqs!@x%C|&t8l*pn4`1-J~(If|)i7f~);@yA>P7{wysM1HY*m#kq5DVp4#~3gK<<pxHatKtk*$ePrnsMO-uiiTRKbIsU5|bi|$T0Y>;x_a?JzCXn27h<;s|0-nFhxN7$|bf8zkLX_Cv6>rtGU0A1-%}1u3r&Ziz#uu{3Ve=pzvZpNdhD_e<gqnurnE_k8a)$zOqw|%++59RA!KnjySZ98iZ|890V>}_>%3@SThD_L)&UZ;lJqSbyg>{T^<4|@RnYibAoF~ePNE9FsbtJi2I@G*i*d-E$UtNxy`ehgVc1AWax?hG6roUkMro^~dH=OT~!E^<DSrr2$?;B~r)uysC#W<ua30X~vmCwB@Ff(>KH;)Lb<H&xDk~>&zz?p`LwVdU944P&Z1>G;a1{S1I`6T`qEXI2w>_hR3PA~}Xl{*jl6Oen{@oeq~8d4{!;^=guOc&H(XS#Bw(o)zZ35`K$BY~Fl^gTlsZld<r<9n{Jfj)a7nMMl^p1eGl?*Yx;z~TP|#@^^5Vq&J(NkM$_m!90R-<EbJ8pZH{Q^Q7PU3FO_Djx@AOtctr7vw$O=QclAWF(~awZ2fl%f|P5*vTMi>W9=C<T3xpx6&IKB|CuuM3&na#DEYy0p^=!a6^F9V3Bhm@Qrz6PX?T@ivU;k-I?c?rjMdh6u2~jn|_L#8ehgHZmBSQS22S2u&#-X=FG2UEkV}8ktI%#C;%IN)NCGUV>`Z}FWD^v7-YN38=I~8YUDJdxT&#_k`H6pz7q~RqgoB=q%fCxxaDS~Cl3`9e^M4d*<cd}DgstSN`ht-bHK21Eg=0N&joA6kjsQ8Y(Vm*Wx-mN@~H_~o)wT|E_WVKlihhJ0)jl3gid67qTi)bvZ^YTgmXynx>xwA7FI<RHFnM9K*$u;ttAzfM056d*z|fLJJ;HsizK8iS}G3s3@*eVUxyi7K=?d~!n3`?l8cG`MeoaHbG_2zU5mu5ir^K*O4J5g;&K+Czq>*P_<c0POLNx-U|wN-kV+4!gH#=BqUYZWjit^uD{qb63Y(Ocw=&tc)?TV4;ZaqjF)B(QYrtX<Mk!lsh(vnSE2OGL3<ik^i{u{w-%m99jtXz~Ju&D(+NNX4|E^#%2h|~n^svzRP>yc`09VDY+QQ`ayM?~0(nE|l0iXs@!))(_Am!(gCNj+DaGcGkVt|OS6h0uCOH<ZpTuCO=|1mF;akQPNT#&U`?gDYoIjxRE+q)q>&LD>TZc=oBkx_UAw+3h<&8*VW$#WbUQe7r}Z4jooj*9Y%f$fXJ4gIAd-OakjT{2T_=+PcwkVla2zJ`RrNMpM56CPgD7LR1oC9CSns*C2P8#1c!@v81Ojc1LUIC!8_>{znFN$A8hIFD$7HZ}IF7XjB!aZz2Lhb_23H|qzLDKFx{zz{1y;`W=4m7`o%NPkNjTi}%LR~KW%fUa#$-^2ITnRACWBy%Ceg*ti?*pMnfx5xoO6XtH>#v6v-tc6(oI4HT|M{Devy5k=%AMyC3S0}+eTMVm~YA0!8hA1`Z!`T9LJX;8w*M%R9*qxXJY8aAqn{%BSt;lPMH`pF79GI3{;EP}&O$&1_45~OBVn+K8MDAh8LQ4wKevT9VNR2mppJp>#e;YGDiqOc)4+AymYmf1Bqg_N$9EdekW`gH*M`Z#2$o^2+R@dh+mjz4w?N^Rr0(iRVydtUl;u(U**0daNutAE1xjj<wzaUAXN#?P-LmufEwIQpmr*nC9=F$}Lw*XH>j5E}KQS?vg=>%={m`da=gUE(QqQ=Svp&HLM`dkIxc*u;oVh#sVDK6ZBnbU<BqK2><!0iZ=kWdW=AZYE@gbFA+f4Fms#<1Rp5FG2~R<WknFsWNnLn#0IxkNak_%*U#2q46gj9?Ii8o9eE1Q5&03Rnh_XVAO#1^}6wJ|*~rb5CU_WXD~;RK}-#THXtcK+5Wzv7kQ0s~1IK=WNQ)G{7D!{RKoiwlFeAvpbtq)V&%ZxKY&A&}ndEho>uTc0}Nvc{jrYE+8zz^sDhk>j@R{3HL8w3~fw4E>#@bv$0QK!UB&PB@PHb4#8|4?ljpXm4}zFvG|SAeSRQ`m%EP!IZMP4oV+n2te<i9A2a0EnD7poEkplN{*m!)(MC!~jAKHX)gbTYlJNJU9y*A$j}H$LjBb#>@l>)br}ihS{M(-Tqv<p|Gkm%dpQ0LVAUh>(FjH{%AoJUkm}b`8tY!d?_g4HZxVpqvq;-1-OC|hp;Dwx6bzKNOj4^eDL?I+vBTdno?<SQ-&8{tUHA?CJZFPJ&_9?ESq7^nYkg1=5=oooH=B5|}r?*mjoZE3Gj%y+Sr$FN?hF##c3?#uQximg3!HqEncJk0VVZI7-Oi!y(ncOE{3Jhq|WhMBDxcGOG3=xtj0&!38rLmY|^Mk1mO$oE~p=1lBHPNx9Moa8p6LYgccH}fHA*cRt;>e*}Lsks3(Wb=~snU+6=y{RfMI|XJZOpwID$kRP5G{fiLlKw|pzLNbyO?fKjnMdehX)vtGe9iPL93OYoN)+NrizRk4f<>0i$q;9XjT#&))wI<YNVn>2b*j3EH4gVA%5?-Gd@EZ2c`2uDl^wWpU<DpM%x1LpGQ`@-n6)zAODvmazb$?L5<c{FLw0&olE=Z{>;pTS*^H!Hj2VG=LWL!jZ+BUSGjfL+P=N~5%WKMRK@we{LmRwXXTd(m0=96Sr_75tkrnYRSQ@1Rp4-~tUR&(*dO5!saY|8&jM*X!}9p{ch~VEV^}!8fb7%;y=QyI96qYHm>bkjWoP1<B2+jov2gnZ7o>ixT0*y&dd(UZuU9EOgDQHvl!G$$*<m_kSA0W!;oa~}g*VcS5DkyJwfnF!bie!XCU&fFC7<xGF)#CLECg|oj`=85>h{r^W1g9Sqea{HesQ<g;Xc0r%kflHx_8MhDl`*y0@?cDkkVctXW2Ke+;YgY>37w*L<9P6h$c?TBT+>i!}tK_0^(;zmQ}T%>KSY(XPTn&ImfI$-=4wcN@9X&T|Z99erN$;b+7b(c>`^jkre7AVn5UE{#C9KV_t;#(m*T_O~9B&5|ph8rT7IR#IQguUPPf!x9<i4yhW>KbA(+7+0D5zLs5Pb1DWRN>NH)bBh$1K?2St)_IbGfU^z07BnHJabrA2WlNbT_(cF#jJON%7Qw@I>q`x#j>6WumENj7i23ff>kk7xK6;uX{1&*ldwZ5>ja@?O)yq^D(k%@B>5SXUK2*=@@dXvG5^E>J6OqmRt9>8~eHiybQj^25^9}`sazF!TsShDGSm4djYui{=o#o%UjGiapPe4o4-`24vTp?0D%mym(FoLI(!#_r8x-J0~gY?0guLwzXr%&Pu_T_~i&^SvwBrbMACzjuJ}7b29pTRWDa1%Fuwq~bxAQSrt6*$`nvb(nHgg1Y(Sgf*_C)bPK@13;8?_++FjiJRE1C+}zxW<Ma6jtNoX%ubtZ9h-v-Nmm;l%0C?8&7d4rmV?Wa&D3{kW|oE>-K(IYtu{sgqxvR2!BEsTlT+7IKr+w17GN+@#Z*1${cncTDRT+rm}@xeM>7%lk*lX$KE`~UjS`qD1I${Nemp&vnWLBzrmE5(kH5qP<~dH*<!-&IT&LM>oN!ujXr>qB_>jd+zxYynj){;9RDiRoX9=z$_sjUCu1PQ=DjA%!2$Gc_8<UB}w`nRcT7>&}hj&HUV|55P2;fOs)C6C=g)&A@kRkb0AuBpzQ8~?Aj1^`JE+puUn)LU|V^nsS;V9C1TIWD_e|iP$XOPkTM%teEV?@l4hua}*<KsG;3iD_cECL75!-TO+szS4);d=v+ux`~u%j2vJj6b_lC7(NYhCr3riG>d2BxpkweQ|HLaRDWEyNw=jhqeRv<=8vUUXhaEZ~%SEnx1qxu}cRs_7B58bd9dU<3>6S0K9BOqS-;w*sh541pPxxJ{^uXV6tmh7#r)lPWLHdUfn`GsmJ0>S7`s9|0$*`h;kkIC$nAb^P_~##JxH2kH~e4${@xFjn`5y<Er0*UnR*G@^h-Rmzes|Q=&G*PUQ$hc+9`3fw0_YWBJG4FlJmJfXwmfg2f_{m^9x5dZs}4c+Xj!gp!UCgnF~u9H(UH*DC-FgiKyr>klxml-u{|_BqlV9qYW~4Np9wke`W0$hrqH7ka4^RPxH;Bzq`DNUecG<{OJ3(OmwsqRw;zk&&$|K2y<T^x0lB%fX?0G_jA`ZoS1j@gYuINiy(`Fr;YUU&l_2B!DD9_B)^{T7wA)WHgxW^5EJ`QF2149q@%HQUD`()*#v^acKNp;5DENWm{k1y(0&fR7J^UnO{!_z0wN1HTyvScILu+77CgJkhG`MbF_%KI8_WjiN@keGl0-No0jNUXAJ^H<p7<fRj5E1^EDMx2@ZW6qm@-8moxakOfexmlvvruLkjAqC3mxYU7ES!meo~RAeeDj0$!%~hW36dRcbLPTKWV!h+Gc~AvA~p)GBvSF*#IS80p3h0IlM0S(JT2owTE8b_9h%vlm*0p{yOgx+<|=<^Zf4Zlxx0S(AubZ-MzSo?SM%;*gnWoZsf?e(|5n5js0^Rs^_HWG+q-vk3SU2Pc-{+_x9|>vbGCrUl1yEn#RHJYP5}>KYEbntI#GP5a@dQYd@de0edv-^SPKHaA3@+t6WL#Q>_jP!$_+NkIxZpmzjOX%6UQsm|NGA|etQ*1rA!Hw04wO#w&&oQcuj7HoIdo%nBkM&dAi;t9bZ1_v+L-|@i__GGnGmP;>T7#+$Cj<9C=rbB7)>T$XmU79d7FGek|@eC>;^%%lxi6T65xf^K0hS69v-2`%To@(n5!MC`J0USWHAI6o>{>HikCp5;Y7d#`1_F-Wpl94pDPk<G1_>6Ss)V6`eu$l0I$pj1_6cNEz!GnlBh>XV<Sy3qlsvanMK4B*KVRw@@WYGqh5C(~E9L5j|8n9Ze?!803Mz_dRpDDyHd@N0PG?I!BG7uaPfHA+%f;*X-!Rw3uLz&bfQa6(jKC0JXi7`Jb35R<5i7*`i0D<BnXuyNr6u@L>6yG7dN-DE7GxUXvV|dusMIPxy6ykv+Xi(QegS|gOnQ(;Re@jDOyqRz@`<Ws{c@L?z9>!$C!g-a-6YXUS)H#h<7R;$5J&+Bte2}QP(6l9%NMpF=;41{Xt4tVz){3*4EYU{<NqAm=;^WYfi?D&fw4T6e94;_%6VwTnPjp+bLPZ$k3lR($s1u?5Znls&{ciDR>Opy!{Fm(mYATLQkQPxz_6E)oAKwXdh!i?c7-v8li?lF|P8SmRkUE~9?|9ORgElQ;bIj>sjSx8jPHQpda&%^D*qTrX=?;2hCXfd{!nlsmvoz06^+HldjAIeu2;DH*L=eY7BcVb+fpg0Mr@$Hc7f*s{di@q(QqF^Pt|k!=IY+Hs%*M4QPDoGd&lAKUM@-!z8yZphcpw3l!fwCl5g&gvmX6X;7xMxPz>mC6_Nua|7!qqQazmhq=~=i7*|Ji`s<ro$y%>XeI4C4Wv55&V38IFD5{J$Y@f1n*Wh<p(Vjgm7{o0tON$HWLr-mPKAi*uDVP9Yef`=7!M68-e3$}s2Y!gra8Q=3c<RvB|1Fk+2y9|87lZnI)Rwm*K@2%9J_O`?wK0&&W8}*#hZ{Pz;ISiS>u0BRD3{@M4-e)E0VhqNK^1>$~k`$x_qD1J{;z`??{$bUTC#KA&c$v0JRGisJa7Rf%irdoTgjLgjDabiv8K;QYTTz%bPa4u=OoRY+QHt(9jhXHYdt%4`1zDnyg;XXglTc-ih!ufh_bg}jB%myUvqwZwCN4PIg|AY@tnKF_<L9Y2uHzww*LFxmF9^mYDACtpE|oG*pz07-XOv49kI<a5idY!fFM?x1Iy3L*qA-m{AgR>}e-X5Y=<bNik@zdNZwZMQi(4>6ILmXFuyFnQdqqhQ%u^Z1f?pAtcJvTg<A)B4Y=(VULq*nkVq^sWwPs*=f>|Y$J?PuwLMvE2_rt<KfHH~$cQ3wTtck|NFhq<cB`r7wB@e<sd>&2UFv>Wqg^0yYNV>`Wj4;zk(r10;5Ex-G3j?+Yz|?rI5dPeZ+xH|i>4cfcEZ>MstVYTinUEvZc!C|oIeE_`M&==jxS#EjXhJCw;!LA_rYS(&i9Rx*UJ>Gm%N-GKLF2I~a5TUe*eDW`B4)D0o^bLs3In}i%vc-2g8p_wbRw@q;c<hGy=t|7=2mHJ*TT^WW{TYq$r9*FTgE>ktlSd`R(JU%&g^tdsbFd%0r#ra8w|y`9w#B(YY9QPHuS}!4^{J@K`5V(J>r4Q7zm+o(O-r&;4*w*3*wD=NG%cJjxDq2G8>C%>JWX5X$VJG%-*Tg3_ZvoJZ}tiCel!jJ28jV_x5+}3yJM=Q<VAN&5?fQ>HAxQ3qg?rml5GGa?z#X?<`);Sa<B8dIgDKsPxS2EX)ZC<HQL7P!uSJp<$*dA^;eA^x(%8pcn{`2c^Jx7%;`b5X1l#k2oMe02lxO0hCSMB7GzI059MQ@XcI0BYod(2D~K%;oJw9)H5G|n#NM@G2Yb5|6rZ3jy3G*0{`jrB6oM{T|mX!<%F4#v<t7rQh9CRF@H-7&g)Na_RQ`a`!$Op%ba#9PaFZS8!6OqruKkWr&`}YagD_2D+Zk!X`lg{sD8XtsEmaLeR1a${lGBvDJ<dN8X@^<wdNNtBCW0;*6e~tqKZw>T;mD41u*=c@8YB1p+sr*Fd0N3GJ!z$wVA-=#dAKkw$3tkro!6V*Tf*Z9bF1iT|91-Uv(KAfn_F$Dib<`Y47~UKeSQp%cn3Cbq<@xLi3{0!ai&OUBOu#DZ<||<GpM1@ULhhJw-GfC!UivS?Za<z4P-4&F=z?sU1F3kG^DJF3}P22W3cA2UEqTFk&%flPECnrv{2VryGVKMjQ2>CWp()?*}uIMl)v2U`n=t_q@V=RNjb(*%+KEak4nOZv%tkiSzo8H^Y(x_6?jxHr@<|;%;xoWVz1g(y2)?fSz%!bfG0V{);)cgm~~4@$Zni`G8dx;iyS_T84&I>_bMSKs6%w*GeZ#{&Y@vsVlLhXu|!0m3w*@YOY-QC9ex@lzA8q`w+Squvo@SeJ=6gkGjkrj$UeCS$^ItD}@fSJNLYc4<p<q76qwa_jnN6+Wq1m0BVn^-GrggX)vppJ-_J4FybHMup_x%^Y=1k2#9CJXqN_S?|29Ny3wy>et4zIUZfTKM>*CAC+n!F*&69o{zj};bp_-Cc5@F-3qcsRBZzLaxhsfC<?E?Y*$`yAbCQ0hif<6!M1VbPO%WqNBs<+14eSX&$0+)|B9fq+w^aZE%;Hj?a3xSuw4WmxYA^+dL;NVQhYmJ-fI(Qc#J_*gl{y3m(4$b4eS!48w&UID6#ou+T!u@hYP)J3NOFPGecz8(F^_^4E%5i=efdyFjHdC4VyYzGzFjn>7<fJ#mq`*=x?quBLJN`ygicHAE!nQwQk=-l(SF7WU!4@%yI|?xXiCgB#uh*<O+~*OXhmN$cg~ckdRW+H7$TQvQxz9qQXx(>P3tc&s>CSTQ=i>Xfv1Q_c?l}cJ~COL2yPdYk9aKh-wp%e#MZa8XxFrGn~H73uzGc*P+bBWSkAn15CY~DNOk}(ur?5~7Fy2w%itsOj5I@kkh(r7Z=^PWOGJ{0rONEp(jTwG+u-H{LyH;mu<8`bj5`x7RUM6uMj(n7#)fc>94A%jGuu$lL5eYcZJP#9x=N6$`>5r-p0ZRmvYJp8w!Gbi;m{+v`$S(cDPO*`lqv+=K%=c1xA_hmx_HX)`mP<s=__08<?9^M<F9~p#Q(jXoaXHgkv)~Py@PD{K^+ZSJ1#hg6cfOyWA2f%9>J4n7*Rq|^NmnJPRHp1K(s2@BE7POJG3jpH~gXM&&G2i4Cl0Y7=^pn6)C!ffjzkc{Gyqt-eCa#-f;D?Luz@3Y!WF;F#Vj6wi0#Fxr%=loJ8Qce~mTw3`!lO<?;fp#FctSLL9u-`Jwnkyk<E`{>zMJQi+iy@;s+S&xTW&8%@x`;vLo%V8Mmg>JLWPzH%OwL~t}j?B+_TtN#?_lcm5;spX39pLjSYj*emU>=)fZ(k>v~55W$<Tp#y#DxF6QYn1pMf91cU0okzBCBeOlQx(#75ECNHpCRV2pg&RrrHkr&6NMWbo6DE2IB;yJPm%ra3#nA(PK@aPT4H{xw35|H(qkjLK|*v2t>J5qf<4A6)umI2wbdx2ty03{M@(@?>i>2%-yI&V1~I=T{q7p9s=83BYZ3hzNS;d4Wk#RZvgOy1@|k&*%}d-<M#;75!d{^*V^9b6hTvw`Z%43_ykpX>rieSf|0N)i2vA0+LPedKlr+g<N+Y+ldhbLv=xT{*1%IN>X?LXfq(5B0h(T~nG$PA{>h}L1R-D-W)15?>NulQi-S)5|Q;C$Y8(_ns7qQDF5LIwOxxbU5{%3*J$zf#1Cm%hHs`q309$H*YGFEcSS7HR22bcXV(eDhU{UeJ_QOt&$YMlRxenE6s)}zl@6bi-;;>@7){L&{%>3IEkLt>~QLUmu0=j?hvhL~0zDPDA=c)WDQT;5wl-}?H{msZIcSA<jp>5)MivkttBP8(9{M6F8-4MY1GGzz3^p?yQ%$$9u&hg)WpFPcNDjtf7LfrBwNfUV%3;Le7&e^EF7;9>b@hfpb^DAWJl-G(cJ#xmGL+_!OOG1kGF+`E*Eau_s%eCTD#RJ(cY0w+VK6w;s!-s{fnAWIYl%IFVu^e1*&FZ!E(g9t05oW>O`YCvWP;n_K&L$4;yw<Gbs-MH*tlpbt8-SSV6JwyjHT<+QSu^5H^=~vCZwn0530O&y5JOdaP*!li-FKJn6e^BQE?D%*R5ct-Y+DV#&vu#oV0@n`S>!vrb_V=ke!r(!iu3sh&XDhmCM+k?~Vf@kF_LzZxpaA&2P?-#fXp2Xd^jgI*_%Op;|N0f8*YwtJD$p_=PQ<-d0H{yY=C$Oc9l=7m0TJIJc>dwS43$gTq;ZW5Pm#cXCBF8OWY6LzW*W?IB@f@IApSwD+MI}aRC!i`U<na@my-t84&YV{P8+Rnu(20U2w<=;ic~zjakLdAR4rtj9ZvU_QfB|fi;v?t0CkD2GM$XMLvHeUEb&b#>Kaw&dVd1?gcVY`I&VX;O5r_6%nDw%anD5<P!=JqqTx5?K?qz_+cR5DrY?hNLNF@@+DmOwvG@uDY6+)O*^vHy7}3Nc_J##3Xa|k&P16CMQs@R;*wJKZ(Y2~}XrRXNBsdj|(0SP}Auxdt6~0aeVRO%&X`VVG(d%Z{a4RIcC~|t_i$VnCsrrOe7%=yH<xUXCp{`*TA^406wswI+{V5NH2r|l--mI>AZPy4ir-_WJ4=a*XELh}Io7Lr>;DLV79Hm)>;4$4dt2v^(Xw!Tyu)RP|^iQ*Ipp$LqZIIs)R?CBd^=A0dfv|E@6p|DCROUZ^n>3&0Ns;IDEa9gN?oX@SPREi#h}K{NFcjDRu56JE9p%OM12lp#2~oB4h~dVHf46IpOk#k~Yao7)-Rj*q9U0QfKPI59OChoWn~gAFAW!O$k<f_yAfBn1SNLc?pH@GCA1ZMo({t8kmrVVV^cyf{_E#6EPst2A0O$_JjA9;%-?;<o>o<~T?_ZtKGXx;7|ID(FH!fFQ!;}^bIq|8aY$!#Q7a7HjF^pDnms*z{2as75o5B_cNeGNtR<bhP3V>no?Sj%_fP-b~>!@=u9T-yJV3O}W3g&$f{4dQUbAhCLP6N<GFsIny_FrosSk`XeBh%Z*(o}G4Ga7cT1LMqbJ`PWHXC~N|PmRgwoAA6>(%=3AzVg}{aqnNDQ_hD4aE+6LOwxI^E-gR<X;T#un19(O?l!5Y@E{aXq`@O)lkk^LDhJjrAer2kgPOWP^&p5(=(ika9_!M5gVg>T*b*P>%A0=Jk*6S)iel0ppsTsW^|BLd0ZjnB^Byz)+1J;3EU+{V<eb87qbz49CQIC;Jx2JLe=J^t$`Ig%%vd#189<bgJse6?!6+tm?SsWf-Fok<m0cB%gwx#z&gfh#I%!7Oy|dmLzB-mdy{H0GJKQ*cPXmP$m<wN}maqc{Uv>rv8XJp~r-eJ}<FQ3$*_;2q_nW_6JXrx5Pnl`9#Bcv$9kVA9WrM)`IhViz&~ILoRh7dRP%_k4xA41lvO=_%&s^LUv87n}g!jAi2>w$iP)pk4?;l^6Ik^I@sQAA-Xl3$8yip@&GTQrkG)NB;btlZ}XRbK8o$`CF0U9@AA@F<AZJP@{3gce;m1!%X8w0{@HCy6FfO|8v>S7WAKQd<Bc4wczEBqYfK*0hFLlkSVJ8rrj5{-$%|KxqR3Jqi`17XRhwT+WBZ0u0}d)a_Yv6xxO#Ng#-9vneW-hNMc=o?ep>mBQN$k2fBjv8cpEF9nte`hBi=WV52yo%Sq)|7poUqIuS09-Bsp5jc)%?sBh5#2hKDH&vTvU`rkG}3cEnL!AwdRh-<zd4&v%w$uf7^4gqWfKdqwM<a7Y`=4%6+oMhW!h#5x9Gp_2}gg61Nbv~wTU~%gu9LQoSo+XWe--W27E6V__8_{+L!`bqbki2MSf6!$J=U7nlhw^xECR#cBx6Cl{~4{U<^Of%e7N*$;<oQnY*a+p@ylxWIK=QettQWBcG>6*oh9Qzp`cB5M$kXvI3=$%GF9nQ0+-4FzOiVhFiP^&Rg!mHN&vg7MqtDjA@5`5lO6ij*0lUKZSF|`pU~;3^ldtmoGVjjy+2RW5Vq(HoYHqgzuG>YF$#j(n0>p_mk;M$`6ZgMO!>B*eL%4a!x$sH`$W{wkb>RzFXdIB^Vs?xTE&gqC6rFO1TCv`mJVZ@DW}E(}cxo7LhZ^<;salRc{0fVtkcJD;;=jSdiZk7YVmb-y(rn=6b217|7?UFlO7(tRi74SHkXdZm-V{OP=>JI2^@pTwY?;Q*)O7BiGFx$-`6ssOV1B2%1p)8+|kQFMXTh02>cyu;i>>&S&<gWuS6CP<g*srMA(d0f?9+B4Ce2L;w;5U!~yx8GMfsSM}p7SelgFc|gR;udCGS6uiccbYYAr9PlqphU!=SlHBihTgMLkMw!JM?=yh(D`V3HifeOdaHMurKDLR8zVEkjuv1%Hg8r|E)qxErmf}w>ZlK(+X6Xu8vQhha+P|QyID>_ERq*)X5Id*(K0LYbg{LAqib%RIzz(~MeA*|=0HCgv-@LDC3QTos6b$nCe3=loja5WsuZE7F3+OU_7!qTCYl>}!ET$?N^4<g9p*|7xn9>=)*8!b)$Co0fEc%LKE}*8O-NxDD9InU&Un0;%p7}$P&8QGd>+>%~F3E7#0Gsu5|BgS-o@0XHf|_4!Xn<^?CGljL&{Hlq7%Gm4>ivL?M6grB9S?FIBn0ig>@z`yk-mQBP%q%AI&;nJAg(#D=cpnG%ksQwttf)H4>(J+hov25wkZ`aTvkjINwq<UQm3>@nFs;_JYSqcUri4$Qr_4UIQ<du!S53f_M7kyYn#|4O1GOCdh>{b1)$pq<t6k@%)dW8O%iJKw?En<SSIZ-?&R`_^%y4`LFzpRr)Jm{=QG>Hx||tFl3LEvQ5#lGavPVJx@mV4O(eK#0ivHeX0updI-dLNhwqrLy8E3d;S35DEdo^7aN5%)s1z`gX~fM2YfzC%1M_k)f4wMfv350Hf)Kz6iIkhck}~)m(h6<xSl!|fE4ODY*K;SohF*W&fDE2w?oa_o@oG9jANPKaEQ`n@3rNXH2TXl=Sv+gOV_Uk8Fg+EBL~7A?Apqrw<+Mfp(|Oq!Wz`9{JSZ#l3TJYTY`qPwzN%aaSjt$7h7($H+1o&VeM03&8KUwTkj$BQ6WIMCD|FUz<Q66R&Gv*Nph1#t{b53))2t;S?!YMC^pLAcp8pWQwmeqD5!clubC@drmk*)h?&21D1(NH~FKRU}zF-*bthqsSLq@?zee})!eRKV}rYKU4VDj2bIUtc*GHL}NtYW%PA?o5o-cHW})nptAxVecVf%A4d#MRQ8ceYN~4Pt^zS-!;P9?_PFT)DOSIZE~1jC!wyq|F-pFyY?&nFS4H)IR9Pc7;A&2k*axpb9UC?@1#9EMq1yAA`r8RnQrsFz+lE5JdA6@h!1U1jb&Fqzqgl8lnS>Nub&vMS)<yXC$M&UXlPvQva6oK=B$`?50|&m;@&gab%4d?3-$d=e&QhM6^ny6>KjKbYL+LwIY0bJ18egw{V9|z1Z{I3}2(%OW5X_@a7-1&US_A<*|ohX{&8^@1_!2CGX4+?2b|+O_e$Ji5_8{UXJ|MR0jOatLtx?a)Y?Q=D4vE9bNh<ZQ#$=(cXIa(!{f-I~B3c4-vG<vQe~d`(b%}*5o@}Bb1?4)-s!6lTR45*OPZGiz{ZU&1pBgC8@j(rw<QVb+JzHA4;l41uilXDQm6w@_A~wS%LuV<V8~!9W&F~{*jB@72f{${sRxz7dGOt(ZwMYq6y-rk-lWZ9ko9Q(b``GjZmw&H*84p*LM3o?A24V8lEv}?&aceJr0J-N_;ZGvc2YZ%@G%(qKpxv7Aee<^qoArl!>N#BC6(fXyEcdG_713<q8Np@YOC)!XJXQBYL*|1(iu_fZ%pz$+<FSLo3h>!)!i1I?P4VhLEt71^x};gYa^ODWxR+{$&D<8e8^O{u1!a(JD|=a>A;_gi9iG{OjqC<uFQh-B%fm0NfoQLfOmzzD~5K3AT!TWb4i@J5<@yTLa-CW+$=!DUceWb*qLrl;72=*bB%c%4X>HQOev<=_J5C`?c<^5HHIUl~Tf^S*L@s0_0@?N@%1D5wH~`2ONf#Y)Z<so3QjqG7Pu?u>i9GF_Orb<DsEyrd@0}JOm642a80AzvE7hv7uvma5N(!7d<|CCK1fc;rT+pa^Y#o-~lvmL_-5;e1j|u!-!A~(Nqycm}z1k(eRBJ;@gi95$Rl<)RI^&{UI8RNA=^Ih(sZk@0fXp3Yroe+QE8A*1dsds8lo{A=n{xBK#t&cqnl-x>te|o)AK0CW6F0S?dF5c!`<^JEKP`(W2Y=NzA>9U$aYS{X>|+BC#+p!=t%hwXqWc4CL(7MNfxtNN7x)#kfg>MAlznJkKzBG2*>6H@2LWc@PB)*YUyI%(Wu|!pv5w_WAdSd#9-LA`!A7rwE^+#HGX%6i19j5})fYg!_m$+vE#H4_=tz=)jK6J)+JHli5Z0?xlHl36u6J>A2FMs4b*p3~sotkg`Fur;vo4j1au0d!w347&%VGurNBIDE`kRv}K0WCqBqgPeDmL{dm}uv`i>sYQ42WCMOcM*0aS0lP}%GQ;&$OWqau=Gm~CCsU|qIAg0J%8-`Js;ju}PiAm^8fCQ3L8e$tu|G11KnJxsunV$VdkAm4<zBt@XJx|E5xrETHeyD}X9@it|#LyBP{bF4eNQp4|jNoZM+k+d`|LMk@&7Y3T71IQsiHL{=;a2-=ka`3?n{_Ik_A;Zwdw*%y>o>_;RM<sIkB=~gLNM|Q4ln75_s#gt$^<Kj+;qP9&fFIBVImSwwPWMxV%8CD;lg;3KQ<C3#-a~9qYx=^a~Zl57UQjn*(q41&svi&8JaOV8%0MXrx&N_1Z{eDwiJW+)W4$Ocp}81F-HXDM<k+9Sr^{f8!vpV^az>|*oFWNAQ)LiYF06{BfQs4qFw_h)LbWziihnJp@S%d68Mbm&e))TF15p%eIk_pjGzXkiU{U~p`fr9VKK6?C2Ug2Fzk`gsHV}5o-ni`wMu=;I(7$cn#Ku~P=v6k6IP3{AEUJiAV3fz1W`$tW|A#Q4}%ag`dAVQBOwrFXow;qLZE?!5ur#VkU*qJx&es5;0OdL-n5CCDqFgAXM;qkQ#EZ|Q|cqaEgzqoc)TbJ{3ye6Cs*WO%<m$Zm6>42>HuGZ{f5zjYSKSl=eIQgGS{!_ZM24b$K@Csv#xz*saGScvX2eM<JZCZ7Zu2FxX5-*6~Tf&9<hLcFuV5jOS95T`9~riw=3WpZsXbllJ`_rbpc*RA4UMvl6l5J@WI2E^cyW0VxM4T%(1M|K+7V;pJ#QnK~-~<xWGy5+V5w=HiB`(FVe2ub|M=14lF8!UnX>DNprKn!a+@f>oUYIbyL<{EGOjH_$4`CKsjaQoIq&-+`@zyVG++mvP1)U8-{~G3b~sQXkXvss6%voCm7rIpN+$Pla&Tq;}LIb9VT`q*Bo^hj7HJJvbbb`A!sa<ytfyyyISQv#cABuvKc^^&<7aHBCR&FrNN-0g}=d;xb2`k3`hor!}F~`7!6r10cn`hDu#Nt7Qr$V6bBP}l2kBiZO3d#Q9rWvYt&XLwX*GOaf}GP!VjDfalAFJN;05JIVg_z1EmF!1&VfQ#VXX8NgWPAQ*b8b514!YCrr>&&V-jEDpdJj5xlR)A*!aNd-@NAUE88#At5Zv21QBog{a9eg5{JHu8orp-wwydkdkwv6dZrm<`$>O60{O4NX`?mshu0?4K2l0P@47hg1Z+cGAQc8v1(p*#(#b5b4(b7DgmqwCw(kP{YA^5zc3dEQ4XS>t6VS@-Vq6K_Rr8+?+2Wy)-KymLQ&cezYIn<B;|p)Ci5TLQP?mP=5I_4Op|QokquPHqS8?#yPr2H!I%+!VS(_?_?mNeDyIGr)P@F<t@`gQy*RKwNa3>+2LUZPZnIaB`G3S!5J1hX#_Tb5aK=v*qZ$!e@dqrkJ0Po(OqQIT$)Rs`GWbv9gY<#azQwiv9wVw6O^(595Z=REfdv077>mLNz6`O0SPcE%EwwD+81U;4&2*al*KoP_^TwmNT<2pq+a2QNfp2<&ZbJkgFtXaFF2bq^3hj3}xoiqD^2uqi0jz_~`8U0So$MMaF7qjvVtGnkK3CYTu9K+lL>Vd0zx7r)af9x*Up$sDvO*=CI*@fA!qFD2d3Xsi!3y-I;eqUF9+jJ5sNw$|{CS7oeWF7q^ZS#t_V-boq?`Ns=W`SgW1oNs<vYtywuFW@amtJ2@oG7tVto-}JIDI&&5B+qK2$Y8bw^L4VPc{V^Frc+L%(lju}i=DNfmI6j&g5`oCj}VgVZKDOmE%1Kmf6clo5Dd1Ycn&-=Q=SxT&=iLl}&%y(q<8riUP`E6ZW7#{RMWMGslcIKmyEmm<|qF1G>06z8ud20CO&3v4>FuAs)Fdu?Fq|ImI-oPvz`r2+tjpp{Kwz4bON*`K(Veaf$6A2b4K^uy2ozg^t0C;(zlM_+%^8HgK~6XrY|*E3j94bkt5Sq}HW<%U-l_7_2%{Hlot&py4_&CSY39_|$Jq|x_$Boq`8;m7+RWq_okAU<^;zE44!1aAQh^U51ORrJNIC<jakaTev-2VekmHpK%iVrwn_%PGs4N3J%M#Sk61X+;>;j{%q+$QLg7>?TfoW{Rx8f$xhLuMuV(y!;s?F*JH`NE()K;8>Ink4Q-1kB2f*%GEFK|KWZ`5B`EcKyau0kWfaDV28<C*KffMjuqlJ08P|>Y02f11Pcg6u*bhnxS;UfIDP~`@|bSw=YzrT4KBBd7lKOq#dAb+3u<37mUECp3+zQE6;dr`@iTBqqSq(G{d>$Ro@lt)hg#X0r?6z1j8Brf$<FT<k3s~`v3NAN^#RHTIKN@!Fu_?;|5gnmcXjMgM6bEbiysA6^<iqo^HfXEc+j!LK>XOdLhTtTY%$@FgASn>7Q^}L`6nl0e&&m|pi!Rq&G;0<Ip+8UeyE~-6JNOHze6|PW;&9eoMX<RP=BBS+H|WrvcGsb1R2rbH6TX!w$7R332->i!}5N3?+VzW@i2DZZO<zm7+1PNg^A9WjI(pP`(a8$_P+T;djV>3g=B^3mFi6LW0~6#hq&Ole#l>8g355=rWD!F9J11H3wQ`>XuBl{uWmr12Or=L^mdRtsD~c2ii*d&UaP!33>U>H2-Ks^{1u7m7o==Snp{P|uxm<m#M)jnJ<%j!l?_I@>b^b-(JIZ0nQ0?K6aLF{&La~o$L{Ay(MC!lAbP+8JY#Ev^U({hhzvy~dV=+2^Dci>BjBPZf|iP@R)Y_xc;5DpSPu>GHWql2m{+Wk(t9=sxyX4(1=SSSXcI`<95ESHx%ElJ`U&mC%?JYEUv$;2UXo9)g=BVQWfjB1D1raq#WFzoCoe46nZ12-g|xiz()>7;ubengFm#@vk=D+V$fQ@<$6oy%K%zm;lR6OS*USr4PxKur-UC{PPf)dih>u+mim5>mjKS&H51#tbX?l6J7h1g>{f`Cat`;NELXtfnb9+p;?+hKf>1~R1@$oa-Mejhf;K2rct&#FB$@F(&iFCWypdS%mSukK~!X{4%*p8<W=-WYbfQxs>CUH}ch(G4Hf!16~V?NE1u&!=zF@5I!_u$BK^?qEz8*1BR1mxetRM{9&gG-E~07>djRs2Kmf^%k27ZC}7EJC&fR`F$=T_9;x=uUNe$RnF7;*-#bOM3=<aKcAW>A=dK$;)ahAJ;!fZZHmi)2M9Q;f%q4<Q5I)TVWi2;TDRyT0@j&BL*yq7p{j8F9E$oHgV$FLc2Wm^%Tb~oQqJLKoSsIu??Osa8DJ^m2)zHoG4Lgh*4Gag$E)piZ{a~NU^-Jwf8-0up2UW^sh^I%ocxPio!1)gTpKvA|qB81L<>`sPYuLApj2Zqe3D|Qn^eQ>QBsYONW)=$A$9(m9PO*Y!H3b>}&6I@zZKk%>UIx=0P!Fho>y?VE-8X<T08yCM#%x==|dXbi|w<mA^d=O8Au{z0)%>#vI#(R_dovSj+@mE)d+DH|7p0YX~PgHV^qKlFEbor@=*xklE)k@*Y31g)Bs+84lHPAreNsx^w}?Q<JL*=-;d$^_=fS3wGP?1-rj$3L)GjmEX1Y@zu0rpA#Qi#v0KqzvmoBY9=WHyQ4Z<(i`5%#ii|XwU`N{8U_F)^=%_*$jtr#H&(8bSw@G+&M~w4@R)`!9aI*u6>31g_4I9KD{GF<{-=DbcHn8E-t23Jh|}1_LaK+$r~cz_xC5Kp7E|>klxzS-t9c{<v*sAH!jc`7fU}6r*h^5(hDZr}S42c4Z7Z=Cx{Cl+Kou)>0Bitn08B$cDuIYJA-)ADjfDit#~|(^7!`dXn8w{D?{j>|{(WsUz)U5R$z(8!iqwKq0D^&VFp}RA!{glEWox$z3k3|)!Ax8vA`%GtVVawGmnQKM4lz-Wp>phlTzT~4z9p+F%+pZ8*8ZH|dv5!D{L*)Oy#tc8DWD+YgwnaJc~^7l>NJ}+XXWmfoT|;c&y@$@dG=i{dYQa-nZ)U~FREoxU_~)i>q2s&lZ64Ti*`$*kryf1+V{<%Zq3?d6}g-_nr*t`?_280OeYjhxGGbqJtm0kIY|~L_IfJfP>`CR>s+TKus)eQIeno_0y*cjp_NfVUb&xsx8Hs;D%aV*^=`68_*}W9@}^$!-|@P(tMX0xl_h4WSj-aOV1ca8Ro%!xzqz{ptT@e`hyy(*RL3o*BuU>(!N{68dYPo!nvMv?H&(T|NFST^0?of&_P*QS+|~cz82{wCpmrLqBF1O8w#;t3Zkt`UY#pb~+qP7F`udKa@0gv7xt^C-Gj_0Xn`9Z-Y&IK-zYYsVH%Ey<;s4|&%>lte)Oz%Jn4BFr>%fT^5Fm-d2)k(Xy=N}nxz^1;gt4eIip#Ll8WUm=AQ%x!Bw~p;2_Xzp)9M2=5z^XZkSCD{;}~fWBSe6R5fTv*krXCLW6j_%vRQK<WPom>4<K#QbDu-x3eD}eVbT{kdYZ?-dJz@5@P^{}YP>y*$%!mJAcdnGQ_Jw2$)Yy~Y<ORUu^Op;m^6fasJPY5bCx=@9W^K2+)@$jr)eoNg?_I5&x_|!2{$4RL;mtyy6nR4EePVf2byvX8Qu~PV}zxx!|MP<3_s+5$;zSdqM-)oYCK6YlPAD2mnb+u0Q2x2yA6ie0`=$5%UwAj(%<;RkSWslApg=(zL++Y54NGy2!?|<+j6m84^tw!yt|Ay*l{Ce?B_lmzut_Kpb}n#9D<R!&xgPqCK4p}&@dDaWoFn<Hdp+L|F~WXY!*KVL!|Pql#P-*0j+bCH_^d$$|9hXu7L?TQW3WlK?Hi=TG4U@5ujI&k=jA9^Q!6v&fpB->xF`^-ti|p2%9m1X8lVqfNppvA|TrDypLCMB#Gxfw=QDK!DQt>2VqKZ2*}88L0Yv->e8_t4*X08@b@;f@VTCgm>LSuO~(GCXE;$vVTGAjGi$g+)d~(Uf|#g;c0^?xmGr;>fr@8Ejw@#nqoc2=-3VzGTk6%-Uo%66*qR3zr*)IDdv7%d9x92Wg!malkY7w-4K-Z_I2@X!N*^NkD|Vv}t9Hrl1PR8eo?6@&VLdwq5{VeavZXqgRIt+RiA9ONLO(YknW))UDCM!sFb#6~3Gy&E>yxR97wo<;D?@X9_@!>b5F1RzT!OYqW!-hzqMaEpZvX%6PfBPz{G`e(q1IX!;I1zeP9nb`N~aG=juU3YMr)%}+p3LBB48i5WxuPefaasqwhgS70^o+*5G~maH*aKOj}U7%_CqWau4+94t^1ZOn55`u^m7XDxNtP@n7&Bl=)B9cGGMoQ#5*vKqKAOMPw}7-goY5k#n>6@#O_F}wn2aXRFxbr{Nr82L-(2hKt>Mkk|R6KhgPJOQ>GW`%f~k<;4C3Kf;Kze$|~WP$184UNBGk1U42Cp>ou6n!dX02i!w}O%EW(Q)99p~p(jU*GV)CsMnMucY~~HC#)_OHGfIyM(0&k83dtByuqk=Wd%3TZ$^WA^%qea?;Z-hhdL%}djg;DU96%m9YwDT3jYM9H)O(@pmpQdmGJI7ZsHpad-c=q?g(6=VFG;yQu*lwGPUxyY?D{!y?PALkZvh@aQGrO17@tsXSLE7rsE~<(msX$Nem)7Xqz~r+-QxXWHKG0|>S0-l?zPIqm3DM>0{cAO?35#o!dg<9(ZN6{0Ohb`z;4xi@|AB|hZQyv09=(SiC=^P+|SdD4M$n{WNk@o16ty!+a8bgON8?&6_p|gC>zEw9rh(#E)iL1n^z)e3pb+u0@CxeyLgyeTR?i{>*?QO!nBHiLvSEI>C7{7NY4;(#N!|fnkDo$b&O=OzR@g_wax=|CM-%Tgx;kwaieTgeqyv_lCV1mR9^SoB<PZ3ksm$zeJzDmmpJJtyW7fmsZrS-_s_nsVT{3%^~x~dn3y!a24Ty*#S5}p{!rIbM61YN4;&jS=~KsH19p3i#CQh+EK{sBlg$j4R`iz+1>lIck!4s8oCEb>_WLbO1T4l@epR-hGByI*+W~PdxE*IQHu02PlpDi>OfsF9VZhpUaT`H?;FfPLzg;UlSKO}0L|}q~ONCv{9}9BbWAEO}Myv28vqdXne!IxPS<_~b_R(dVVR~dfZH=ladSO@;$iqC7d9jYjxD5pj)X;0Di|;T8P2?VqK23cqI*<h9FEe#PWQa%;l4ATGiz?atz+B(TAFt<V@MufcZe`Svb@H_$VAP8*7Jz;Lo(wfuY*YtK$mh$nP2y~q6?tN&Y8WFe+*tOwYCpTM)FJ1DTrE*wGkeu1QX_g&fEn50j8ECTW~?I2hyp%;;T~&mT#~uAOHr?7&JKL%ApwXjlw)LF0Wzf5BAgRU7IOe#la;Cs`e$~nUqGawrv+5gbt84p=7R$sUptpAIE<{Q6?J_;2WWut)Y)`)tUKOukx%`q<Zj#m;1L9SM<>d@u~Kp%C-Z^8{9xc0ui_;u^cz%))s|8d@d#|vLfIO;_d-tNYc%7aHxH;(vQ?cb0@Mi$(fq7ax;=rc$`3}>SMkO4gdqY(TIo=Ct=hICYA+KE|IEijUR{ieb%5VeZ$|5`Z;5Zm)wzyiLTH#$S}mlWg;S(~h5C(Fi8VC{yO>Ow9)qMtm+X#HeT}E0%as=j@zH<Ge2kd-2XwI0)wfKc{L$fOUE7=!OFwHkSB!5xzuyDeMwSWAAD=|Rf=+7b{g9xmKo$iJ6iW!38VqW6?dVEit=1c%em8di*1p7O5r5bw!<1Bg?Ek9u%pu%}lkk<fv<>##IE*l?jn4x9=(<PYGsC4daB5<n4j^euy29|~S%y%@x>DNfKi{X+Kt)=3q%-RnbUg<~3%40{J0te&v3>6Kja!FshLg#b;0q&-x;gGR^4(s7g1LJwCOj9Q^bT0?9@5msOOrZpN^2-DV^Xn$LDPdz^hQ}uU^Jo@@gSq3&xJ)goxDZ>B%}?&QIVw-U`OW*ws@!@HD=MT$uP3;3%91$rUDrO+=W;oIjxIFoys4QJnt<aEd+3-*@ZFha`rQgDdx?yk{YK*=?@QIU$w$^hnqP4EjMTj{B)W+(f|-gUV><Q#$(JV!XG2G*VILF^oP0?W!#GybNfFZDUAe4tb8AO<NRDSVDtHcn44*%%m{ediOet3Rd&?o6ms=WL%MN%^yDVmUkq%9eo{l)%I~|ofLNSVSSdhcfKr0Z)%#O9udCW>56^%s)5?zIG%#r(im`xB(A2{4n^Em;zew@x{EH0XEpEQxKXl|qlz_AZwbRta$Uu8O7a$50bfE+ElbM#a5&7o(+U2Ig!KK-Ru<(K^wsF%+3f#Y{vqD>He%l96!IQ>&j>63%uIixzjF9B7Qc7%~ncPcyvSrsE8fRXUF{$7my3Z*l(@{J@eb%1W@)F%9d{d7=H8Y5GMa_81e50?E>-Re2LeSM}4)TUkp>o`9B!y+Du$FWK$0|CVy1lI!6-<15z8Q9Eor5Kq52y#S*BnG_Kk7h02-xmPq_abmaP(qr{diV~E@?_se%h(+WtPQkI5Zdoe-r#cvT*j!u3;U)F8tp%I&G&_&exC`g5?lqqniefG;TIb1mT>DZR}6+;}lqz=vNz{w{Kvg(oVm^XqZTbIZi)#UK=sK3)-0{?sQ{}^&+|SC)s<Nfz@K&PN)taJnG@uHp^OiXieB<nD+dzg74fUQ;L~>n^@DHin9eEvUo@^5uzO~4IGTIiJrV>?9-6iVNt#Os-yw8Yh_34VO?y~q>m)eDh+a6vOJ#jL)e)LQBm4j1am*b7ZRx=uZU>h>wT3skOReqgD#FLmtAq^lopXbe8@oBO)ZXeY<XC87vumhYBKH^zNHhe35g^~VwpU(j3llQsrh2DC~gIZ@12P*$Vg)TjnuuS8ZO=;gH?8p@UdWF6x7m9gP`yaN`VU)`i2i=NU#jDVUy)_k3n$Z4q)-7hbP(*z~SI**8oE%FvXmOw`DB5Ds4dH8_<~mWHT_X;Ir#r&qMVB=<)A<Bzt*|iZ>OT{(cT(L&SC3uB^h+cB7X`3&>lmDZ827>B~Tr29-|A(CeUFkp8{xF%LzLn>Pwt5(s1l7?xvMA8F-!?e8<X*k4VH=j+WpXJGG2`)aNMsh)CyRB@a}`a=@U2yv6IL^irgUV!GbdE`&m@{vbt(S+AtGGLbIEal?vd&W@>vkVS10A%4Rsf^F?!h)dk^_Vbh*pP)7gPs|Y?Fe-xiA6-qrPm1CB3lF^9hElWfdf*D3A9Td0#v*LI?0S9H}I-x+mO71hef`v2t?CwG&`J6s3J&RI^Q%%-5`OdqReX`rg$s6H|>;Ex!G(d!pIqT8Z0UV00LA3DFWW!@&BK5E91s@lGnL!d<@%bt-rYkpSO?QF*=v-WNeq*B<$zWrGw4A_878%bn(4^+-tH#I_JLco3rb~clhx+dUNmc-LADP03zam?&astxwqJ)_dj@R$ILbNb`dI^9K~?ZpC3Cz?seZyc65f&TS5itJi2qY$Sz^K*N$70%n`!Z?nU{ednlWW@xLdqcgDNDxd)ki4>tKWgXxE@HQAg(0}l_*IgHF4*~u3lOpt5@%Ub*+Y?g_bgtPaDu+_auDN3h_f~^e@>OnCKN}ILBFd!U*4~&T+@!r2<dxiU+pHJSqn+S1fF7eT;$+X7KcOUe&Pr_yQ2j6>BUHjdXL}45hhAG3wFwdj4@vtn2sJ^9H_*+zNSS+=0-rb>wN4*(1+tB?rXKP`xmq&)BeOYdg3)rfTx>wb1cXoIE+(o~veD3lvwRm!z?DX-x-Sg9nM`Y*ij{m(q*St7BZsD>0YyO%K@Bl)DFu77NXNF^M@?rPOCVDH~{<~vl*kF_lHx@o`te*qB_xRewfA?Tx>&x=F?>dc@vANa_`qQ99a7zUy2M`Ky071e7Q3M1E4?i8qob7qf7_fwhkWJ-x@4<rtZemR8`k=axjbw9ojCs{tyYJVnz(eUEvy<;VZyevd_#nFfi3-ewD*xk&@I}_au@#U;3%*$_|E+PbAmV^x+8G?|vh++Szye030`E@P0y3N7;C)%u#AQ(vj>W=}H$ILtO;x0mrxLlJ6V<4aNSs<#L`9EP?V?(*y|5h`dM*_c7RydpDwQUZM9>ADQv{Kia8wg(xj#IuuW3S8PDmHYnfeTz4bh*+BWX-%XzYasq_G=0B&=f2H~}4Qy0I0R)eEE=OQWK}muFU$T4GPrg}zLb3>v1nPejDZfFc%f*yaa`h=`atCZ0ChDcSAE8)B1-Whu{8RXbHIkL9vzfh-GhsX&#5VfoF;vQwq95UR0MWi6Pq9|?x2vJyzAjA=6>nSLDKpo|RfW|+g1*@;M#k#;VKEVG{j$QhwQgy<y5X(7y!k{}Ys1&qfY)uNt56pONO&3JZTuCdqHVkbZpz#li@2hTpy$%0^rgfTsh<AG9<!7|hVK-F<P_u*k8z~Qo|1L^%$$JlDn`NKK$x%JH9=j<`kLuaGRGAD*JunX&-u@j>~ojnkBicBs>63_)42Lligm>R4C92QWxwi<Z~uni;<weSF=n4%mMC1L8@mMW%7Oo}*7g~P&PRaM<i6E<OzRf#k&WE@zFeURap<KRI=f&l|KSZN8E7sneYKxps|29Of-J9E6pDk;*%#gS02e8VY?kmK3FzySvlr{ZANvx9cq2i@fi#oWl$_Vw1xJ$n#9o#$MG+_HJA>vgW-yS8>J9EwOqJ7k9shjLWf)JPOO7dTaIP_yz4WfZ)v7uuWz%xOTwFex%Y=R5cvqssmUl@b)nd=Qn~>t}*Y&@?Y7E5Vi|8Xa4Ep>egZ>b_(fSC`5T2sM8X!oQry(>$dAj-Lu~TC)2kRhENvMHU_FcKaM^kB!b+CT<0iDvtJNa<%ocACEeBAe|ii%WWCD-q^es#QpS=;(LqzdrcDW;U@o8Hb02vwEiF7Fw51nEpyOaD^*y+QTAp?Gp!7jHB~5XU+?Pe*w16*+tntGyOOhM@yF6`D`k%F*(L)Y86chw8vd9X(?TANtvS8*^O>04PPC~#5Iea!X=qGoGMODPVBp3ya+qY|R3fYh5fo#4=Um;(+n&y7l&Tmu^dQw_@|}_4tO_HsxM}cDwKN%KhLFj!=knt)F&K#rr`fxM?aa?*Ce_F_Q7#%hNyHKl6CC#@Mq*A~+bBsPmaR|+$fe@47gc88s#+KJhuc>xR<+YZ&1$lg|2~%S$k2=_;SUS`AQMC5V)dfo$x=>=1TGj86OL+<nX3%h7X;mUv}w=f+p`8egtNC)g1D^)fh_C7D36p74u(+{1;aCM3wre1vOFLz9?K&qx+3ZRsh24m6Du`5Gdx)=Q<5Z$vOC8^lFX+k)=1uWW-`<4H@W#z=dF2J7s;uhRBXk3p2y*=X;EnNQcU|e)n2%WFfZ15R@c|6u0l*Sl0+N*@vf@AJWR2OiXt@Aq7aoygsx^aCsR8)P*4gKcJ+x)VM$EuS(b<cb=In)=+Wum!h(eg6($4}iiJ<Q_t^gK`<euq2`XUC%tTSdqQy{5c6Vb#H7CGlb^ozaMw&RYgR_;&oHUYVwWOs4YImX$JVb1359}1%z&|IQv-@r~^6uQX4>qEq9{xXmr%2vxJv>c`Nz*rN1H&DSQaHomF@ukN&8H*b!NdFrd7y%ZZ+5gf{nDdrb$1LLJT6#R4I%*~5WoTfICLK#oY^p#XU$<RfA8F?{7s6SnU$vU{&3;6b8X*yV|MpQ-;AB+LL~C_n8kOnCi5Pdl<dLw=l}NZy&+EeYO{7EBAVIb`u)+^4<QnZ-a}MoPDf;A%n(|)Z{fFgjp=NS<8J9qoQp5;*K>E<LWK%9(^*zW*@-yEyh!v(bm-}(a|TQT!-3%2w-sfU9h6867$AhU<l&4Y+Gnz3tv9Uwe-@S&39&q8d5-l{hTNP8amhK8$;2|-FUMZIWE;tlXvcbGXbF@-(#!2>YZpV#H%F_DW}_&2pOB@@aAGQ%b*BC{nQCtA#x`U!nMf)e%ZYd_h)NKvnlu=guc&}f4sHgwHZvSXakLFpg;{H-NojbdJ2cVos5CsN3B7}3m!m@-M60<V3S;Uv4}WJ`DBvT?*;rUK7E>dHK7>*vw2CA%f8^-ez&wv4jpl@8Qyd3k5)3;D-BpH5+cI_EpqCJJRxgKi5X5@TKK-rr4cW-{;gfT5x#(__EBkqmVeNX{aVt3vX1U7EHC$Mzg~V8%$fy)}nKl#90MkGKARv&50|I$G98N+Q&eMIwp~sTVOofUhm6$w5L=+4u;s_)P009iZV4wj2@GUJY1^D11DY5+{)j-=wkg0$N<lD-kWM$D)>f;Z!XcVSIx{P^s=)ks+6Ej64UrIbnk<c|5G!7ywvXHVyy2~ug)G1#&X1LOc5MuyXk8AbFz9OQiZ4;4V@U|;ee5!vriyci_$Fkp(D&O?DTGBeFC>TGHk6cMafFjqwuEo&&ON7W@TX>O)uICgcmpL7v2r;qddIAuy34`Ok9oeXzz69Cj=xPXGkrWBCx&V!?zqoO!bu^!VMzZrgdNoE9u`sp~QF7nimL+0!Jo&oC+iE6*jWV1!S=x|5y$xkGTir&eLx%Y!Bq^|@0+QqO?Gjb{_|SyvknPoIsM=uAuHl-8AD#36@SOIKFV|_BD42VGD!U0uq@$R#mziR|VFC1b>fZ%S@A3kgADR))XpEKlDNiSZa0ZF*<xw{j4FiW3&V9$zg32CRDDbY{Aq?PEVi6N-i4u3<N?ba{!PAqau9d!O4i2@@LWC~l$tm2YDe{V~W{JD@Yi@kfnBHqHAr3Bb0Jg(5x>9#UAvW7WxQh!ERQbR)rOz@%Wo9%EC`fSfb@`k08@6O$v4kX2GjH-4uBPVhnQCjf8PSxC?V5c<vKL@)w`ctBcwPD%A?t)$-Q4CsnTD$S?sWM$bFD$poV4_=rIBHjK0Rs3Q%(6p{@>j;*bCY$STKMZ>5Iu-4aD!x%gpT|LP9$>H&Ul+kI-FzIz$@o2LLg|kdE5vtu)k_G3Hn<D#xx)@%Rw$RSe2&*2+b@Q+T<;M{z`0G58qToK)y*6+|bo4+I=IjH}zpZ)gY39{rR<3iRFGuUHKh_yC~s)IS8E>VaiSIJi@0$*E`_zTCjTKQhRs)_Fjj393UeM{MCfOyuKm0R)Q01l#T474r&N_+G+;PhnCXJXla+b2AoPA%nO}Er{uPi_%SYOk4tgk95LXr?<4(f$evo?<$g3Az`2Cb2XXh5{IO-&{hQ;+*xBFGSo9Lp{F0RJrDOEwZNIIdy3n+Dxf&TN+R3@u6HVE#B3%ANugW8^F5L-#AbTKnL1c!76g$I%p<c=*wgBO*k?4Pb7PJ9_LQ(<n?l;4OK%#nnN|>(Adc1uA92pIwNK}{vbxLYK$zLVKN@+v0Jn2*g6e)}Ef6`R4$-O+e;yTLgj+rVU#D_O-~qCn(vKrDFEa=Llk$)?o{2L7MNQpdOE~bxT}O=$+;%?Op>AwD8w>5VYO9Q}Y5i|+_3@F2AJ8DMx6c@ktX!`MVCuDxHfsDteCftv35dQ-cf~iEd(E!Y4ijJdwpUFfvNzh;7(wawB^Bf2p*XODHD3*ax(FWfgT8G_7h-Ysq5OoG!=Xi{FXDL9_bw}*>Gq8sx&(1%z|QZTXj3Qz8;>5DVq}$W!+m;N$OUnf3IfGD%Nf?<2jp~)3nTfCq6LxH>^o(H0?gWacQG0vVBd7;f*z0q@R>&y5}4Su5yMe3)L*%^$}T5B=!=2Q<4x!I;sQFV4!x8q2)Y7ZyN;)k0g{xYmh6a5Fw4vHFlDgdgS5Wf*uhJ24+6VW=K^Nb+pqE@b2hm$R40p-67w@H>NeGIX%pFkC+5G&=ECJnlhAN8<k12Xu5q_33l4eRC@V3?=qP|j9AlBITiS<~_Dw&+AAAcaFq*o&W9oI|#VaVg8?IG)fl>AGS~|1>B3_D>)mo>^Wc4@cJiW#3xY&*a1H5CQxy~Ed@t;0(nnk?sy?dcC*OAmX?sTgYad+i^bb6sq7{Q-f`VxePlu!J(0DGdBuW#;HrLJfjSLbHccAYH}kr-;^XEBl9aC{P|-FVlwcC^(H?WAJg>;NQ?NNoc4ijy&4wfznazY(4!0cxH<sPXgmb3tF&_1BNTMWvf&hE4`C#M(F4lUct*B|U^twsHftqeUMMb^pF$b;%D2Fv?@R88pzRyFqZj&>`saSpVol&4!$dJ$Rd8aSQL$H|+JjCsK3l@^Q?P2DGv~4tUm#9_ub)^TnVD-y+yNk5^kZ6@`lJHOoPn4IADSFdlxUZqbOt>F!eB(8``MMP7+Av~hK$#?nyfi<ZB4q`vRPJb|hb<|nbIm)Iu3Mf<hsL_EYg{g^6op>ub5cS~>6;|+cN;czZD?;_MQ)Za<Z8<2$SVir^aWUXn;7F^Xd$IXcrN%V$`%ts_a3NG`yyg4l#ZDiirDnVZir2KK*apd4$?2^HsLRULWRTh=PJHYSKJhqL<P-4wlZ_ZwUz8-#%bKb^YD9hX5=90L683y<&m!{0V!#i<#yBP&)sI>W9?k0Lr%3#3L{LR{cH>VB?@orb%9F79eA|-m{WUaIF-F*6YP#bVv@2lDVvGqxmxofgw*~=h@L-fYDK#^6Oqw$7_<JIqRHo3ebbV#Fw=b+cYr}h=5Gb0BB5XN;zGrOuY0=K}Ltxc~sQNJxI$c|Ia$p|V}>jJ`M)h(oN`75apKzOkT^jk<dyffOOJMz(^zwj)4Md2(Og|N$eK{cdDexPoa6gz^1Ja3Rjlo6?NbGdlxbM0*?;ZYCDYJe578v18h*|U%<smN89oY>q@eLv`GOx8#0YcTDX5@t$=DoN#f4OR}Y01Wv;ySqfY*Fc?aF}YDE{x*O-_mFs;nFAsUfyHvp<!@%e&(8ht&P(NWP{<$yY8g?{)+~AVO2Hd?k=if`|3toD4m2?pVt}-jJ__${dg_3M*I=WY64FGr)}r0Y*T}-WnQR!fU4_{h%pbB+LGX;GPc0&SrFs7`nlKti-7uOamrMx=cYx4Xgfb*cGCu<6zT3ahxb_f-N*T9twIf!eUZ^-^9tz0)*_|3yQ?F6+()3U(OhFNO1vKM8F}^Izhl{&pl=4w%I=#b8Wmx+92b^C_&0<ThB>&@FHMS?mBw-adU$m$~%X?8OAG8K=1Gq%S54DY(k+)IC1YxK*&2VI<EIR&Ou*bTQao4gQ-VRL&YmR_=&FU4l)hNqBK4L88;DP&Bf!xK;jX<BXW#_eq*d)}-7ttixs4hfnvd1MqN%<siXZ|W1FGZsHi;wx20D^N4HSd@|H}<YMrGJZ88&H0bp4r*%8vlUXBx?XJuqQ)UdM+od(Do9QVN&XC`N!lP6QmHHjNvWp7`jwA0^>%c1b*PBtg;||8^3DKZ`;gm)YG=c`Ka$9cq}zreE<PGodQm`?tXj~1m2&3<0X)<-VorDU~pN;&_?V7s9wrKt^RC_&ZVPVS$2hDJ$KJct*ILBh}H@It8%TPL&x5?sk2+;S|CzcXs9X<JRZ%(l$vQ;W}2%@s&txINHAPt^Qm$Z$fLLolW<jMD8p&$b)aQ?{#)hEJ^_y$c^|hfnB!v|K`*lAjwohz<Y8M`sfI?uo}5gwHKq$0F-U&Dans17Ke1&pSW(cX8IlcA?J3@7l!Wk6V}~WVsYXK$EkMZ(mk7tG5l$Zg;$C3vY7IEjwyY*V(Oh1qowXG|22g$tl5A~oNoM*R9r`2Y?StreHl%TWdw7o20^<;tlG{pvY1sLKKqwJkmw5OIdO)l~PxvX`$)WDdWof`vX;49en9?>TjdIX=zMXTuW;`s3ylmfu4b4n5ZG&F0ojpZD>u?@BQh<&%3)qav2!w#uq7c7OUJU_xvPJZlig+G{D~CGYQvsSZaDv=1Vh+tI>4o6i`dRlQAP<EuUZiNwSBO)!VbxW%et&6O^uSOvCG~82950IHKNPqPO*BMVp<g`ov^kq-SOli!%2=)dh}aB7?vNznEfR#3lKX`)(L27j;~aVXJy+`$64mslPt<w{Q^nhU&g=v<=eUy&Vt|tY>q9qYh;|{9MT)N8=MixTN&J0$PWFY6+7|0{XWfijyTR6dh5uiTidvEaC2k5z7e$J5vegtZQM>eFk_cKO)k(WdMm7}N3q$5{A8EQ@QuhQocnwI3^W~fIAD;bB3O&#EziS-eA}Y(wRA3PxcV|A7f-LtTLE}FYi6+6I(CIB?GyBvLBPG?wE_01E!`j`!5+`CTzE%TV-sEw5$Jh7sk|8L|C%~(ypr}U42s?N+Uj1g*=&Ln<E#|xX(#N_)h<Y|p4BnLSh9zP^INi)Lnzls{^GBMG#d@Tf+B;NH51g@cPppnk!zn0aTJ_BYmY??W?vUc?Irzj;yxa^=6p@jL;wr2`KCIuwVTGsYvMSN+g=ZM9ZagJ+=xNAVncocPx@gmB`Qs(R);tbj-18ruujxp_`sRVWhvy{KT!VF}@=<Z5W7Wg{57dG@e-7Iz);57<cr7+HcJtyPG9gx;Ts{7_P7buOW(?TJ22HmC^7mH1&&pN%w??KFe?1I$6@sDMM2_SDKau$yNw5o_k8CfPxwUN&``Og;oJ55cDEVVw2Xr|;WQazcPWlF`6)h~Pe5^cd#6Eic8bMkIO)!?;<>zLfYRUVf7vG;Fl#AlWhXmZ}<L4OGx4RFT{6X}3gesMgvHTsz*%rmv;4_9p+11)~ksAvx(h$#X>dQFgiaSTOzeq2d72{($%|jsG$j^4gP@lgI#R>L4t9?mlcUz`X<v+M?`lbgk>=dt<9trMn>)7V8z~Msy3rZ}!@klbjrl1o=^*E$Exb+)9RkLm4Q<@#^%bqZBwk{I4@rOnLz-%wwa1$Mq^{E3#uM{-WKQ0XYP6+f-S0kzRq)k6g(5NWa7z`!U(1D=_j9e@`Ks%dt#e&iRLo_Z8EEmG19*4=0{~*W%)>+25hBSn+3GAJ0(VCX)zJ-XrCl#KL7IiSvEL;c~Kn%Z)|FeeFCVqXdSQ@%!0HcyhT}c&8QCJ2e!)1KpOT4vMrX0b-R5-e#GcwIu&$4ymrMS9rLs59(Rou{uw|`3XN*mhpS-vC)VA{33-L%EC@AFPj)f~nLbzHZ_KS^+l@<x^l!jYwOl)eO@h}Q`;44WsFE_dB|G6d9z!$_rm(B9l|G$9bMKpu^m@>1EsHop48Gsl^3nXkd^#WWts(r@xg$$6^vT*aYl3;T~#G!u1xAS|T&%o{5S`e}=1{bp?_cvQoY#y%eXp$eVAQR-Tz*w#xU`TFw!jB71EU`g_~jypC7*r2IlFU6c~Vor}$UYsXpyw85&<JN`*mhJE>xDaT0WIObEhFU2xt0_3W{+>kUc?R>@wtTpHMfPaVOQwm1w;Y8Ce#|Nz3R-_6?URqBqH)2IkUSeEA2kxU{TsffS07#@_?Fq9!vr&pL_f8OVj3wLBscB<>PsWlE;3Cu8;PKMAYf)AMS@-~#Qmnxz~>r9m_NUh0D(ZlQ*28cNnfS9&kNNjQ4WNX97R#8Is+}+Z75Pf=7*|y7HqMhh=!X92>gD>nQ4f~M5DuA$vk+TKo!}FA&y<sy1I<2-g)4nJF{CHW#@zvy-Wkfd6u|dATw+{OykvwbX#{`5**URNEC<$tfUupC7WOvBqEIu?}P?-%p~<gfM?gCs4C#57eUlhr)})pu1wxTAU>ei?|Sqv`ZfV~q7dw}hkW3e(h<+}h;ubrozK@O>QN?*KPPtmq!s9sm3JrHQ~~%BFwp%+I8#|PCJ$el`77A()xRcZM(i(ZEFL>R_W080uE;)n*S8YusI>GgS@)@rR0bptPB&x(5v=VjWl^B9f6#Z)#nCmFaPIFppy721$tqU-SJWY?qLHCh2J4A1Y790iF+O1u@2+Zf&^MSMnq(sFe;AGWEo~DL%I|F*B-Gm5c%|;OnHP}swV9&EDGJDczkpsAZs@w8=baCt3lLB5>$;)!w{COKYh*@+rIqlO=&3mH-WT!T_wE5-zT<#33Vy3H()FcB{GoyF>>L;3{9JSapXA(-ZWR23Qw*I5)jo$Vvy`;!CG<!tA0zamk-wBbN(~u3Z=-&C)rKxjTq}!*G*P^6>@ylH&nisQ=9(Z+_WG6k1|cegGqmU7x;8Z^)ihMTX}G6`vq&@h5eWycUeuP#tX+m=rw$k^9{hgm`GGh$zR6@9e>FL}1tJCQJfU1?mJNrdx;HSN2V^s9z69uF8=s{T+I=f8Aw@+eAm*DfC}zX?uXi*g8G7^`Edt~HHONw9Fi^lD8)(d;TI7gU<a;OC2!Tj6&*DbPHZNpJB^OjViKY0NN-^%BT8sl-hRp=>NoFk^7tWF^wKJC*M=+^fONt^33Btz*k!Za!h8ABWVNU4aKB(;;Jfr^L4gSwCpW;mQw>zD1*4}!i^n;hXK{*VuMxoerq+Yv;U7~2H-czr-k9{=+*-G=FEua;b*f8BTV6m1!7+XltVn0EH?=L}()r7}xDHlCQ32WJ!)zeV&H}M5Ws(wz#WF>&$>rgOta~_|FHLX-w@I(!f?TLTDT$0xzD516w^&z(}C*=u_nh>R?>N1%JuS{A$E+1$<TSN&o8JJ(q-~IrA^D?BHYqZ$6W@fM3+?)8<lZom?2-0bYR2`uA7Tru=$=W(u$8F|Nn0Y4vzM}m%9QVgp4bE21{33u^T%4n0qA1f=+G^x~eGYNa;WZB*v1z}<d&5K;Zzj_B9Q!iW6uwJ?A2n%DE&ng^AwoR2r5GBw5Y-FG6T!{;N$EsL{iF#SZRsa1lOx6}k83o_H!~+?1%i#uJtF(0=N3W!q!N*ZKWVxctuP^<ba~Lb>korjKPf!?N&S_i^o6A%`Q9>YgdKnU>uV_GyF|ocR8Mn-(($i8Degm1`fe0TX`H@KTNPBrkW{9nf3^dM)-*22PpfiDF~z{izGtaGjj|Um!q>W8#1B-4g<Z{%7<n8-9VgwypCmHH5KiP8BvJ{)8h>#W#nURU?dJ#*8JE~$N-0t_l1IV1qNLjQDpG+@i+R|H$)R>c9$W(tn%|bVYaC^Es*QGYzyXb!3_1yr+)o3cY+TMbvN0>gF&Fd;4Z>S%q?C5massq3D8GKk|C9vkG~P<#$N@t|>ne3jBt}Q^4$(joxjvc)qa3~boO)W7Rdrc|6c`KZV3v<&V+-8?4&ul^fTI{$h$B_}|2zcNRO0(Cd2P(h^xt1VI`?BOXp*v3WKZB7{M-ppD}G}W2r9#j!*Oqp&Oj_~nDEHXX^`iU)YAiYqOZ;>k&z=3Yd)0_X+Q89LPTqji3DM~UvO#Cn4gC$oUv**|2GykV(+0o=zpc4H=`>*3ip7yE8Y58MjWWdNiVs5cBm_nFAc``okAtwEEon_{XU&NqJ7-R#4%77C0aF{G5OGDBBG3CI9i&z&S-IL)-y<1##||H?@G7KwH!}QxjqsrtBqpSK>Y%b%Lq!|DK~JS?w^L8RK<~Vl2}8H0)&AaFX!&VL`|NzzJnpkld#fW5Y4NtLgbhv1-Ax4AS^0E&zfKiTc=$HHbTzv4y%|oJ*=9|L}=Ue=?U*eXVFaepj%Oh-0Ag(CY6%pUkLYV$<V+RK{yr(0HjP}nRwXt@8Y;wLb!T!9zHo_c3a&4SZnLA)HXm}mEgcOpz%h;^xPL9-rd}qG^AnM=@O9)ySD5oPs3Tsuw-o|H9kp9B*iYbc8nK5$_&6(enY%}Eu1d8UFAJ<+EYxR0B1U~1ugK(s&fEu<dgPk{ix1`D<JZ}pc)!*>OOF17<9yF!(3YoanpK=)<Uj6FQG|fLUQ?bXyng9K*jbiBEc}r<3~>j-YL^G`|lE?704zE2ZRmL+w!o=(&pFxzz;}nU%8CKHD9}j)8n^viKXI`dtF5A1xV8tSnwaETB`b0oTU?9@`!u}72z)yXb7Z85mE8n;sc!z*jP|lA%_Rym(LSvS-bCLSl=?&sUe38+t6g~PbQ9%BtrK#h>5azVxHkJ5hA4+CwZx4$tfd5j=SvM`?c2aB>!O-DaQ$8si$PSk@o;yzGD3<l*n_AntKTYJGvbcs}0t(lG<pG0}AgVC|`ulriGj4jlmott4ACH$h2yP9Ty<s4Cxd;`XG_Iik;|}MPELNva-(3JFZjUc2ZVCFlx0;w6!|6brRCJ1HXo+jzR+0cE@}x=YR5Zu+%5^SNiMf1mq3TajUSM3Q8p{vvOSBu=xsigX?RTZ_I0g$a+-QgSiYF;{Rn6brvtVc9lJhKu3ca%2vu5ZRVMh>n2iCF=W)wrEe}#P$C*aTpL4F0Z5AD#ssc2Ae-yMcK{@pK;7><Jy3oIWLpUI>MvQ3gN}p5xmC(=9PKoR4g%Mq_^tECe5&;kX!_q7`~SuQJAkliOuw$x=nFok@2Z)ybE~TILy(N#!d(ypAA>?~x{hWw2YE_5ifdsfoeS_3nH<>=NQ64ujwM$KQ&T*7k8<1XR%hu4@l1@C#kCOaZuWjvaDSd92s8}|THV=^0-v<243uldxh^#|Yt(OZj)zB?z|YJezmf=ek-Q(#3oUs$6Jn*u1_QCQb#O5(wzaK)tm@@YTRlko$^}m}{s$%_`>x)K_`3ol!v=2r;iJ#es}D$js%G!0z#6TUhvdLc;JzS*vZ~=IvK`F0|7AF2=tIAN40i+jPGLy4PJ3G#Ap&MH_5e4dwDxiu3KnW92=v4&SHXs+%)AjMm|c@TR>9n4tG9E(;GJjpj1KPyzJ(B5i`G8wr+OddC&`mspN*T~Brrt8?5-i|y`^4%{r-G8x?s>VCe5XD^d``I^%5SPXMUcox^SXHCE-J^GHscA7Ej;=bVtBej9*ZUOPQSNtxR>wxiFez(|qyW7arifSgHa4Cn&;a41@9C++)=G&3&&ytV8f?-ib#ln$zx{f_qhg0U|w(@5&~q^pf^w>m`j5vwef=4hhoNrW-_Nyguw`wTG510*m-r@8RN559PCK{`Pnf1ww~h3eADN_Nq8=g2IKk^pdMw>s}x~RD_V*j#HoHG0z{|ym2fJkfuJux~s*t94>uU$F$a(a63&nsM8tid(h=P0JKcoo?*TxOr`N`5_^iH2vzdONtu<g(rZjT<O<ZY#*1iR?F`zi{EuITP!$zaNo=zWT*cZm%bO!Tv`s6-B|=?Unrf$SFki{YW4uWDZ^`*M;tC~rmBal+dXlZ%xpj70GDp0*BRszOh9vwFR4w|&%TEt1fhniCc=tHxH}gr@du(O!3>K`EQvHPbG1D143UYrW3Q*e02>^n-whTaKnbmPbsl(D6va;S5*5VIzK++1me(=Z<v2d`<BJs}j0$`nIp=zQUUm458w)z97qO9)McasR&fK3n|+EASBs#{|kLW8}{%|v9h@{<3EE9Qt|kQT%Tg1-B0{Q@w=)DaZP2HSTyIY?F_xXD?H_V7t4*}9$CsrZl$p9b&+n>}KW-Gk=n>75OwC`3a#M03Scftf8urq6LS-{_qIRR(T{`>Y1h>$T0eQj*KR){x!{jfd&8_+Jmrp2&45k~`v8EQ#20?MBeOru+|{X7y!AqIv&<A1;u(UG(^0+v*ZwmQa@+k=Hh@X)i+{wmi+w@vj%J^2w0zMJ18wSUR_ac4F%eCe(!&rb+JqaZ}{nex}jl;S`BrV`dDDu*v?ICypsHbtZyzWO<P&2F1E7E3Et*5d@S|g{%9TvC0;6Bb6#saUw|3Hd6s%Yc;#4CHm+{MWu(xqu(emu>ng;E3>5n23i^#B9m!AM0<!={j-tRi#noevb-$U2RN_ZW|6@+kLpH@E5a!Z5+-sud`S*-Orvw9`q}sL(Yil5oL|<IvBxmf24Ye&j2^qOeD*rtZ%K(5x=4M-AEDKkgC5azk58-eYzY3$>m5`u{|PLE3f%yixoOCO8z{yO5{q>%=Ngm`e}!!1BxhMa^Y|uc6_tUho7~HepN>KsC^R7M6WNb7=JbeYz-;aT;N~l|4-R96d#(BS$}eZF=s1ce@k~sN*$vo~tPjV1Nmfp4#I6x24@mNtA<n3#{DdiSiNupHG+q{Si*6axd#ft_zx^m*MBoe8)%pLKUbRfj17hnXxy)bTBn?oXE2F(3BZ;NVo`uP|z49%KL%#{fWdjep8p8Q38(tPy*hj8;MkSaF&6MlLis2fuCW^129wkC<^EABZcSN!a=>;Od^g|enq|v0y?i+do3ud^g9=@8^q$}kzkxz&v3k6fJmfGM!cJj-L{pC;;RL>2JXz!Ws&%IIF9qiIhkT*bvFy%|HccC{7m+XIOzh=MwjX0w9@j1n9KFCt}(O(3PQEoQ#|AlNyl~V$%e8wm<+_kK&<XRU*-6lngOy|}lEoA=GKTyBaa(iDmz(As^_d#?v-1s?-$<m<>)2xIrZ@6xBgrb1xbO}klICS>%&N<6F1v1Zyyy5>MuUrTlyQYH_;A8Lk>h7u8&x;<Z9Xz;MTaS;pf?lk@;M9$3r}UndP-{yXqN0U#<6{(4UDge3#PH{~PN)_vm#9#m_5}5nPpuj?Nae*!WCqoAMd@=VJ|Mgi6!`THizjQ@B7CJ9p<$@nbak5^C3xgwLY$J=^Famn$64|%$gG$g&}B7ixWssE%V!J87bN+yu_N;BD6h^AmEza!(I_1RV+6oB>%USch#^R>wFra2mEopdJ7PATQXc-Ylt0bKHsYk$r7h_ab@uEjpB*D9jm6#=>t9-YP!UE*E={Fuwr|QPa_n#f=zf{t&2EjdSV&D>$nRQgq!0=BGoXxSi!VC-96g&iswx|=M2#jaM44Payu{dotdV(XwlMWOK7kI#mg9rF;eq!$tSwJRAPyXQth9=EgzWCi0Hixuw37v0Td4E0;T#EI3&!<2{G7I$FF27so+4Q=l8dF*9sXx$w0W}-!p44JLC3%Wr<gf}l8n#nGs^w~zhwUNQ(VR;o5Fh6llb)@B(pFZht=uLhKZqwE%m;CqbU~6E%=5D&I|U)Jg?-VaM~it68YZzk1e%G9{(C|@4cKHe7&J^iZ2vu7Wpa=T!62)Nihj-%3HG|RYIdy2wRl=(%MKM5YdBiR)Ul|q~`%{nl0gZ;%LP0zCcaDYM*}<RiQO8ELd%p0}c9iGUheg*-8kNnBxTWb~ng_&>0`qU%NMOVHa)L$?6l+o;x8qv10q~9?uP*w5r<j#z+Kb*U}K>WcIXZ(gITZ3Ga=P3(k_jR%`03be*pS;ZV}!j#dC`o<0hEE8L0Ko)LB)Mt2Z+-|%xK1d0pb6H*IkK5if6K!ERcwRKr?y+-tYI4TA;2}Vf>lDKDn>mzd;)XJkXe;VQh^JfY{mPHovL>x6n$Zv9;eQl9F5WgVA?DfXV{9vLx*?}7=e-kJ*gN&j1BR=VA=`v><IYvZUgVQ!KLSxV;H6xh;!oD8&<q=KSdxG*?k5}5(q@avfMDBbAb`Pj+m@Vh2=}^N$axd>>qB#n?XrF*TmSHWGe(E@tf;Y<jkkc=C-p+r+6Ko)kIrl~M9h`aWoL`D-Pc8&_&|K3lnX@rYM}wIoDGIWo?3C;soV|vT6g8aA4Ji`-)7V&1dT8)+JaPt#j2O<et2f37x+;%n(1rCQ$dic=XRwTby$NSd2ucjC&;0g4w<Uwt(?A)fT*sgoxv2qiu7vn6+qxI6Ql6*GJ6Py-xOfn_BikvT*9-zeOq-s8*E9+7<2*@6T<TBftO7rUwmjD4%TJ6(ZNG-zdFJ~x2+j&DTWtZ)IfS_cS^h+zp~^38GiLp)RacrVRrC_w^9pC+%!I~99#zj$K6?e)ax^bLs#*>hE(DdJB#JIxI1u310L9Il21oVtlx7m|73x6iLnfU0hDpt^>brGZaMoopR3Y%S;)bugX}6nCcC{Hs@q|tTm?d0n;N&cp(Yd-+0#UbI71#zS1L(3<cI_e>lrYI8S;oCG{LuBz-qCB|x0J*RTA$t|25$P!NV0KBY1t&%FW+W2fK<Cnm^R!tXT@CcHvxan2i%X^Go5!UHLU7wUA8BuuYPG`?38Zld)os;s2mK65o@m+RLwW~#-}7x@d$hyBxdQ44&$KY1|k?^uf<{jPi6bW^DLywC;?6*SgB|2+vv{n%(J19l6j!r6X-z(O`eQb$c(A)nRuBkgdB_AmU9{AT4G<#L*;(8-dONnw^+X9odRV@cBD3}3^(s5(*zjyCx8J8P20&-A?Q7D-f%XRlb2H&1CZyk`EK86i0oaaDW55;j!9W@m!!nkye3YJ;oNg(l$q@}{tnxY>Uof4NG2=;#pwnfCxp;dsUql_5YXLU6<fo@L`A7tt?nIZU+2f@?}BYmIyQ6XXqoKU@Q2Cc)uhHfQz>FEzV&;eS%?7zj*455^0(=@d)o#)(ye`Wcvym>9*!dLQ{zr7(LNCA2hr$7)<!Q^E2W;Vj%vqtuIn{q=a>WqG>W|{L@aAeh}oXPXq=QimADSE6L1k?mH}iK3`W|!r_F)F5EIuZE&rE=<Jx2h=eSmE9uiN3>KcK`ON<kyYTK=wnqa3s-Ij-ZJ}Pn`Z{I*`>4IUpG6{TYb4p+%Y7@O|t9%$<vG<Is7oU9px$xx~1Ic6?FHy0j`9R;DCP_x#oz%p}^3<vmmx01)XCzV<u6TR)F4bnGhG?SGPMy-Aqnaq~*jEot37hQYfQhyCmha&BFgbvudWL=RAbz6M{|wKQqd)4v?5GrrJVe|$4<$m(FH1%b<+Xm<vC1);rOcYVuQDYpt}4`qOny3m){`xSv6o;N6AG5}lDg(9t#VGLqF#p>Wm0Y4g+WTKrDRhJ*mN8McTioKpY|)hc1FksQbe3p@<#}FK!3UqoD}^8^bkB`rB@+4WL>n)VT+R!K<4iVz01)2gxQ|S9t=HdL!~q7wSiS)%iRuwnsW$byWmw#<o7?-jjn60w3+>3@|B_5*1H)aAJmQ^>SmJP9YF$)uC|RiqV6GjBUsQ1+S(!}R-2mhCpYfU2CQYby2FHOue0n;c>RJKIz{%J0<Bs~yZt@wi>_qL8KU|{t`(Rf92{dS1scc^B+^juB3Qy4Is`g4K(+~T&{B0nF-)IJtCFXh&+$_h2Q1d{1*y??rn6`?>kYqgxvfyieL?J#esYHgC6J$Usv(YtteKhXRAS4CNJuB>h`>hW84H{iw$1FRnMp3YYM>lnN%qO}Pt}`;WVG0kPdqt1K}i8d!-06x_vM&Cn;g`OSG00w4;FQ(l$Zh1sD;1grxX7rZgB$AsQg;e)|0UOstt<WeK_7(3@PVM{}uJ^6zMkCpGoJ7i<BfI66-W^bBM_Qo|AgenHjq$S_sZGmy9B(Ml)!_GZoE*$v#DJvufx>*wP6qBNNlWON!Xp{gR|Nmjj?K9oVq@Y4}c-OH5sdU$-0nG1S5Ge-U!Fx-u#ptYzeliyv=L?SEWLxz6oRC2GgYfeDw<vbzIY^@Vzd_OefSr~nGz-Q_cnX!ZLhXsU}}J1B<!v7qWyVny&{iT+04fhEo-(~)C97DeRV?Ie>@HjvSSijaN(pVrzGsOqs^Y5Ub0UY+@LV$gGKKbkJ#uT@TZR-Nu^Gh-7n3}JMfs8{nAxJMEqkMXX>`*V1+7wXDO@kd1{s>|{KYA8fjbnkTzVywy%hp-e+^U1F=vnL`;1(iyyTG<E?MY7}Te8!^!>Gz}-uTHJ@el7Y6qz=-A-Y={WOO{5G*!U2M1pviN8Clq?!(e2}U(3;$d$ou3r2L;Bs`Gog@c6jY1f!4)2zlzNtg|?bS9s(rPSZOa(48M9TXWyNVe{h8fKh;F1K$iiQ^yagxi|r#69aA-7e`}fs-;;X_cOxiQj3HUNbH))oxR!4=z`L>s7@T%SSeVr?Mc>gL-4a@kHU$Hj4-XFDVg`HjRb)YlK75Zh&#-n@J!7qCrB%xh6;27Hbg9eCXHK{e%i19+!L({I>uX}D9O$LO|CdRoW_h7vK=d7C||8T;Qlw(N0Ep~(hWH*Fzis@lg~wgBY)q(CzJ8F)6!N4$prjoH7^fqpW*kDf-eU$g^p<x!5lteWYe7xi8GrXXBJFvJfwcnZ1ix}vYE@-wdnE`rG7faHMFX(ZWN0U9*R#;e>C+(Sz?Q+$a}2dpncx@sklK5-RX$!)u;Qr-)+C78WwCsxS32)YmzA$(4ShHq!8d%XB;#UrMw~91ETZUsWK=NDcgZ>jkdw1dUnE@?;!oE_P2BjXGm0;i*0JA?<45sH^XS}E<hxJTL|faLpr_P$83CO$cRx1HW?}&Ci#>yLn)f1vZNLwM<(T?EnAi}{>_5SVQmQ|DtLuhMFFyYsKe;bPSV!5BNtTe2J@#jqfwd2rbH<TRFNwqDakv6(d3%{j%Y0n?W(0lX__z#p4dd}00D@o5{kR0aG)^{1R0Je-dFN{@558`ZSUuSp<_@y$&g~i4R^=84(x7RIu_f#gz^G8dX<Dxg|veTfJ(1bK`OEy3KskN%6C}Vz6xSq((nfI(2Pe^$3cuI1&4KH_a`zpLy&u-F1XvW;h;Zf1%UiNdqf6HS@6gx>1Ge1xw2ZJPh)3{^ORIXi4bKa8d^KK8$GZ!etKoCbO#U-#3w`7Nb^m4D<&G5HzW@$1jUYt$iJEFB^$YDC{ZT%7tb4f82vR_jdT#2i&PAa^|`ytJceg?pgux(B_%wGqRS>;?#N_f)QBiX1zcKtxWD<x2D+S?6~aZ0uKKL}g~Ly?nRemabn$p1zh5R1)GZbM<m{V-k{u<w-qk<cZ=f+^vKJ_V2Fz^J^g5$3)rV0!rNDI+ryrIxSgsX+qq%TKt?*^fY+Kl;3B{#27R-X3%}t>y2NJ%S6s#c5!=B9EVqekZyqaU5t>W*4e+53odmo2%ELSy`^Ufwg7lch3d1fMJTc|+G?SjY}-Rq@KQZ~yN$KDMcpXHZ7h=G@So!3(E!wwR8ma|mP4mBwsgHSPfq4t@g7-C*e0<H$!ka6ppf)3;q#?SsK!-#}3_gPa%(ml&GuCT}{DY81Th>F=hegK60b?ST>Pz>(rn?=+P`qFLz<WR;aSKx7IvyM}@V6v=a_&q5pg$((DB*XTh&D3*zVw;Yw=hcnZeP{lzYrV(P0rKkDPL1pp%slJW;y^yA5Tan?+29FVr7&{Ok$RW^ZeCRb&VOBA(o`XEDi0QG2`q?4LZwwTrk=w|E&a5Ab_SNo*DXfHM1>GcM}F@xmirF76=Ub67~_{5zGl1al^grYrymCF_J4fxC0Y(v`JqdGs}d=WqVb4f0daE=y<la?L_9g0XESq#p7Qp>L>*j2_B9%R9mn19>4B$)??m?mcg-``idmaPXjh@Oq0ol<s=eHb&MdC~ZcvbN%VaWKa5P1N)Q0Q!X04nFb18zXois0rnpQY}3vTj1fzx1H^H#kMXr0oENBn?Xj$SFvA0m*13yVojp-?zeJVc@1Up7YBrR;%Ig!;3B)6FGc<~W4msjD08L%xB)@j>kLVNBx5n(K?7bc1Dnj{B?3`HKrj>xRhk|LVzceWJT5ImgwTMulH5fbcK32Tv^E1WLciVLu~LQw^m@G>fr~$G7_;zu8f3Qs<vr_?5hjxn)rJ#P(htxz_MYVS$L<i-WQjfdKtjX0Kw1%NxUPzPNHKCNqW=fbWC2LE}OfiEPDaCOJcFM2v#}M*yp$xi3vpR)F1XSWw7%gMmvBX7y(Zqzt@SXp|F4DOk@gI4$<<@<|%2?`mfB(}_z`c4~I6p>i2*iO*1~0c>vicX()%&MKbxrTUY{afTc`9sbICQf#!H_v_ooQ8@YrY>Z3@^a0Qbj=uq!W_OZ7PeFA+<Yum}y{FU1hSN&I4P+LD4b<ep>R>Y!nBzlOF|cr=6O`nupi|qz5Ib7xN0@xgSrlP8B4T6fKRD&<LF++2i+^OM?06sRI2sn5>aeHWI2kqM5N0kl!;S%7uzK(86Ki7={7X~=Xx228gB&8GXx;vL)ldTiKG|sRA5tc4b_TAuF~1_SJde(c_P2yeX^Gm?#Nhob|5pt?22T*+Wx~6_O_fTe8CsQo!u})EUO2f=>V)(#!++ui=T|kneEcWh6ZhQLSNTucvBHWWNG@9r9hVcc0GtH9pZ<Fmf8KVdLR@YV;#P*U6P5409<$4nK2uNg%Rgv^RK${^QFr)=YKGz+Z5#OSjL}Iwi9I@mGzJm79VKuq8z94(cv&FG(=dSgU)6H}Qz`+40i~_g8S6&?w`Glv%$zjQmoC;`2(mO;a#=-)f}>*yEjG_e&x)uk<g;3dEu*L&9v1vmPNx1b59-CRGux2A6*8JyduV=$CF3x&AV7ziD?cJ~n-&8592%d3)sugLNo+v|6Gqm9mq1cbO_PGEO$|0Zq?Q}3c1#t6vYNpy0N4EE%wrfDjtLiuSmwesKJ!uJ0^B};G_7QPG!kw`!-#C#>!6HilRSNMNkWofKe`Ed0=JS9e`$93P%n#jq>cXNUdl|W4Lm67$HhhWDgWh^vkyJF6V!n)H|N~1|0p-;UwO#sMkEdo<VU8}NkR$-0p^5+l$W$EgilkmHc?7`)5>&EL9*AEXc1%#^mBzpGyX<gaZXt^eIg+sVWuKfKGl&lp%YB=3)@ZyaHAc}$AW2PutA%s?PIa^_^<=r)|NT;)4L1<11jcVrFuFITD4_{lvY(Fe_A{bySSvQ4|WTg5-op!YAhggc+x6Rfa4-)?06n?U9*M6u0|3o;6WjjII!2&uw(+0O?8C<mPKrCwjy_W{MTrIaGbsonZivYDG5Wsd@s5gT&??Je;h-OtGPw9ASGI-l)y8=;0t>JlY$3A$v9V51cXiK6s>xlT44C@Xo|E@16LE^k?x4Jhv>6iaiV|U+1^BrQxO0vO2qXV8F<<=7?~#}O{u;(n~+u+K#X9nz{{d@Si&KS9oTc509A{^NjVg^3Si?f%)Y3TRNkF@miFwM_Ly3X7)k{aTWyDNbTzb8Dde)((Y62IdEGe|^-B-xujc0GT|KdDG5lu@3l9|Rb6f0kYe@oOG7sG1p52F4g93>hVUQepM;YQ<L>AYd4_1?y7b9c6kzoI@G!RMwq%RbIUQr!Ioi-Zz%qL)=PyiDe-BzStm}p7DE;bL!(z1dP==B$uAz<_~h8(r_(nHqzcAG=2<DycPqiU!^+!XoJvqiqTo7G$WmvWj!OHTw$GlU`+dSA~oXCw4BDs=yj9qE@m5X{^|ffdW^hLvD3H3qBF?@uLlaK3cNO9gGyAE(b8nCfmGqruOpIZF>ze=Dd$V?jz^7^?DOsP^1T&7dR+C;XfqyES&%l|1i?U)U7W(*9$-y9s?*lx;@_S2`9{J)9hEc<`e*HOg<4cj;3##Oj>>YXGncX+u#;1&{zSChx)cuNV%4!y8iI96mTZ-qg;d47pjB7GmUCOOMQdSy7Y8T7*<7>kJ8_L{_vWzHeDeTvT8q0^pts_)AZI)Ik)X>e=wU?W&fg9IPrB<ryI*LQ*|H;=ofsm>}xUT~I-Rnx$9~k>iw)r#E;oIlY1FG=jpG?q$&n#G3rIJR>DRTz#0!G|lS`CB~xv0wyNY^ePy8G!0v6l(}oEG^@oE=Q|z&UZBV+-bsOUW<?A!1h1c2`DByXS}xUif?fX40v=MRD0QkwA|Gh=<<Np^j+!Cj-vUJtzXYI@?iGgmr#+G=paEU9l4UJg!hySIS`k+IU`5;zP34Q2I{uh8CIA4=+FT$S%cPs@?>+T0zTi&QixZtkuwiG%A219WZZ)nC&z=P?tqfeqYB_bTYHk?6f2B~H@ki=WP`gX`%#x*$Zl>i!)%8+jp$)lJ#s5Se?HKQ2Q8v|9vS=OiYl3Ux5YwK$=-rH}>owW0J%iOO`NZ4Y3deBjSN5(2%q#zJLFMC>_*{QiOQIu~>_P-4@{fsz%~9XaMEAOks0yW|a+?rM$Uu%I0ssO`A?!rRu);@rgs-ut=u_3BQeS=tKU8E0!hx;TV;=mzff_eTQa!4yK~A(Ck>)sYZ<e6Tk<I%KH0xcGgIF%Gn0=|ns7nA40{#jBHG)#NJKKA5$rN%^_5vQ!Uj-A0T);8+eu3PgFZX1)$Sv|kCSiTgg_UT!UibAwpjvR-O}5V=Anqbma5EK@socqeDLvNgv2d1AozJ-&jSy!L!qtZht(50Caoaj9XRsQMa|;wZzysTtEf!qy+?D2zl5KZjn`+X?_MiB&6akQxfHPnA#{{}?)*YZC*+TX*pEzDxHtnQzvhVAUB`VVy+FL71?eMYi6`u77WCNHX2YQgOR+xqgmVti5MaWnXwUK2^xRm}|uvJ&v1SdTt06<9ucud!8wv#8tIc{BPq`JF8Y)w46mE4{tqcVe_=x4JJlKx881?9SNq&Lj=JMb4I;$8+?t6gALDE6@CF{2VnPYydXxg$Wk!4WkcX8joihO=*b;=xjGZEd2+9+aSX@XRxEGEyOuFNn(s!elmNK*x9W^+ic)bvu0hbFllF0}?l0&d!V*Lr9Z)=hv`9`kpL<XWUeG)2vij@daz-YPc}Tnlh|qk!ucY#U%s|dR`lsHwK-|%QAu;gtAe_npSxbMMj-2d^`x!Esap|Amk7pt|-mnT%=~xwsrNluOPU!VGcx`AC&FdSGb`l5~U0Zi;K8HDBoKH875FqVS`wyjXwNg);r8HI7|fL;29xExx$ZV><{v4qtkxn9|qb$$-eDlgx1|TxnBHGgQoL-2VK*YBC*3O`}e1SC@f@HNcDLWb1vg2vZss81{@rrg2xGxtm+nR8!j8mMcJiyYeX~ZLPn!g((^o>$*wH)NGwZLu~0;{^x&}nt!_E2suM@3hiYX>_nL!8h=WR!bKsgFl;Y$sdbnctkp^%gvj!B3_sdNyW-T@6I$t0^4dgaUO@4;Ca*XL`?6CQhL`M{`<JNx{5g=O;FW0S>$P?d(R|L<v4p|HW0aR^LY(^aAe4VzbpQ3=&O^ni}sno8IMKRPts7r%jI13Ovc&HR{cF04y{Nv_G*}`QJ(V0jGCRQwdux9_9jperQPAQs>(*R=Zx9aIOdimUNZSvZGJLNVuq>#UcYGR2o$_Cu07}Dx#i)Mu^4I@(y)-qOkvxiEtx|OK2A3xXH9~IOtF30p?c~!6{9`WZAbl&Lw>~TT*xaB!?kq#4wI%B)U$bHUJCK`&zEiDo8iTol`|HBDuPxU%j;Eurp;*N)4GY=L%cm0p;QFP*Xscc#w81ybg^$S8FDoTeA3U1LV&<dQ7ZunBa0Op-tpj3*{VN1$S4Yt`8?!!oOc%pmm-x}^T(%)Jm{gV88;&KL@HBx~-g87rt7D#ysl2hpyXWj?HkYR5G-Cu8{$ShKSCLyFdI1`>C-N%@v$p0#h<dXKrLtzx@7^4Euc<iwjSb4}uOrLHr6FW5KW0lCjhOq{m_LW!Vyk#d_X6}e+P!y>2TpIP8P$^&N5QvZjVWgylySX0`x<>!E>2$z=AE>xmrORhe@y{ojAY;>?yU2J;-9&!47*`arp@-7zl)V*(6TbjfUj-2lL(>Xq5h5<3M)u6WmR2qZq8}Qk_&HX5Yc5df)D}xMiHCr9+u8el$Prl==}hDu230H|Ho&g3@He%p3Imyn8L3&n0{GeG5hXJK>LzbaAm)7=gTy&8yEw;@`?MwW<m)W~tdKjp<$w^V$*$&8Pp)DnJVd^uWk>MjKt?l_@YPZru=3AW==@i|-paK`p%S1KpRjmlPpY6(xwsT052a;YxpNzq=PL>hTMo}se3GoEO9c7Q41^VtPG{4npnJvM`#=#RBxGrOV=3Rf_ag-IX0AQHtb7W!iFXl!uKueSS7QSEJJ2JyWUg7-z_?=2q=e?tg>u*hl+Eb3!MRt!ZG&y_qPi2PD&r5OOF^L2u2|O=S*PYoJy~coBW4Vga4m`<loYV$9h^`^Sa<NRA7Qq0q&daCB#fKLW~^b&AVNh*q3-en!E8;8mAn?r!v5>JO|Z(F4x^o=%;KDCnb^JLUjHU(S3shK2H?HLyo<J4e3C5#tDgUt+v<l@dD4iOcZ<YvGIoe&5(aNACJm%xE@<Eo8jtl$<_b;4hGW$`ZBqx6{(|ENTFdEU@ng8G5Yuq+$EE_fv(AmCTDW%)Zn>;@gR!xzgF!^p<S~r22X=$D8VRtc%#9a}2rj>QIpSk@2^Z-qRz^SrOA8s{Xc~V&s72!E?#3C?B1<7UAK|yorx&aEhw*+(au`2K7aLxj*ccZZ9QdX*NYcM*U;&#IHEH_BAkqu)9fT-q8$3&exoWm}(|8mkZvTCp3N9>R-VbHW#8AB<%YL9qsarZYRw3kV8{bqhlDP76C0eU&=o~Rn@DBrU<!37XAtqT0JLd~{OkxYh7bp&cQ!Jh<BGw+=O1JIJq@FVZ{?#0Yc#U7JK@}R~ugJ~6=cI!LwojFaOBllsk@GQjfK|p>o@}a8c}?yVbED%lzSLO+#7M5Cou2P^aEvrVu~`I|h1e?5tfsNYhknvE<9EwoV&uk)Wn?2;_QA<ta#VH|*j6JAH)&_N0o|cWilJoFT6s@JIUcwsvlFrsEmwqPEn^MzxT1reYy?@e<&r%OxT#ag4S=AN8~M>9*yt=Otc>R<G4iR+fNM`R`lhy9#W#+hF9|GQ`>^n082TMx63dC>k}L^L#>#xI^~X=sL-|Nlk5w4WS10;6IJ_g$-b*YYvS+P4y5ph%!yuoOXYGJm%O5L!x`~%%=#JxZ9)~WVf^m3$Vz~_?r*gUHnu*aZ_b!O0XE@;8>HPYqI_+6ehU<c(b}@WofDBxv@X`n+Tp5Q)XZMT2#8BJZQY3(AiL*p>O`@R)s|XeK@p<s05LL=ZPN-KpK~rp(yp)r+E#-H6u}k};n8LC)AlMh82!u1`8O+-D-#E%zb~zb(b)&a9w^EOVD8kqPo7H9uw3@WLF<YjemlOO@JN>5;Nxato`=uxSG#^zG^Q5QAZ&!f(6CTIq1ByD1W?>6VUMMLs7yOdZtYtAe1H0f@6^Q}EE$di)Wh2|LuXn+o_k&59Oj8mf{9?>H!$;h3r~;$HI_N*&AnJ}LRoW~|uvzYqVbTLOR5wQk4R8@b_K7iL5Ce3+!C@=t%g+l-vMl3u$VV(DguONfkxfwpEhsZFkVUK&rmtgf1`e_D@w_szJa4GiHvI7aypE%HAnY)W-$h?D6~M?>tD!l-Mez5AgO&q}^EBRi7LqXbFRv<P0qEd7NN(-^FaLQFahKF1m1fs<9fVQ+DsZq{R4<4~bRZZ@YC^6*H*g#35w3G;7j%eZAay0V+f9~sKhf`&2}{DayqIH$Vz<IGoAaiA&ATv#2#nqZ=}gyV?^x~=5U~yl?EK}Wk$5RWtPiG*_4!eU)Hx?#6eK|g0ntS95L`~1sV+~sUoNOO)P(EMxTh49RIDa0IzaJW%iyYa$9Eca{X(=BTRaRgfNSOa%(S5I5xx!{m<9Ei>bh*nix}-e?VrDu_d*ns7)-akQarJQn-b#kNqT9JWK4p2jKUx#k{6YEo8f7sig1}xfUW+SCFj`yP)NeQcJc_5s)4{?t-jeXZy`G4=>DFpNbfmh<aY*>JDUASdPsU1DJ;b($CqQ7!?hsR%Iw>ZXg;J?H7W!k1pH4@zhzj*1O|?>kZZdF99xPD2UEP>2qNibVT;A8l8#oS{h8tc0^=uZJqVIX?*Z7<Mh(1@!ynf3rUKNHZ$%93<{clCz|Df<liLl>uR+aiPFFpHT4k@!FDEf;C0@`*H6UCq-%L&T>1joN;h683f`u_S;)iI#lLk2(x(6(4905<`S&Lp8;h~7F+W5ZGu2b$>@s1EM6m-N&3}p?W+Mb*toNauxF$*J#<S^+)l?$5X&$~2BeoOGtOEK#dqw1poJnbc5J*~1Ar`Nx&J$kktBpcPj5(o?9Jh1Cf$^t@1?gwzCVxEs2q1l~knA-R8y7#J~7+CxV_Qow{!R@T#OUQ>}Sxz*eSAW=?VhN->tm?qid3qb7G9)h9N^uepFyTfkb@`HEqqzC&c(j~e7lbjI3A?mWT!d-eFw;MML7rIjxHxqRuz><;PkeX7Rb_<7P#jOJ6JGJc7vt7-B)O{|ikE{QHCq2}X-c`ZR9<C?801+(ay@L~;e$}Ve4C$OSMT>Sovk&IIt642Ja1&`O+Pw5^o3ORbrpr+@=q4Qh`^C0iVRz241Uk_70i<v^Y2)pB8Kq0=?cLzWrIv6(G+GB^@1l*;nFLbWY7j(zGpJSgC-xLVAX(i8;>-3Y+}N0<B36I0}S-2n<NKFDLylBQ8Z9l1DhSMsGq0>k_`OlVx(H5eDIxfAK}jci#VQ`KSM?++@Ii9B`qRg_QS2J6aqVX{BTs;mVq2i*kcM*hnJ@hO~X|Zg2JPmuL+?m&o~sAtq|ej(B&jz=Rg`p6L(OTG0L47Lw0k<>GqN_*~K0Uutz!oMOQYxsv+9+QFF>{e6{fff3GMxb`W@--Bl-REl2v5gM&nDk7QZO-n+EVlx2@+*iQ4Lf<;>oVrSEZQ4rGsb{^fqU|@JdH%(tsC~NtXi==bVPd2Q(2$2H3AwPi>VjXGIIsaM^x;l~yEz~*pqf4qWD7<Wn!<GXoT62bQ3QB4(&!700l^7iQf?#18Bh;C(bT!x+QtnEm(044@E3>98EMb?)+5M=aKX7pDnnm9sqS}9}ue`tQkkdwKjcGOdA-WRH;1in!mL5!fNP-z#oCFIY+QVn;0SJ?+E5$m|%tF&Q#soqTYea0UuA=r?lim|@8T>)3iKyL8AZ!LoxD!U$^WuVsN(;Wy;Gkv+vIsp?um!LE{Ck>|Q7TdGR=ikPgxa-16-J|W1?n_Hf#eq-17@t-p!7(U)<FU!KDN2d4c{VT1ixK~+^*XU;fFdz{4E?c5#vUd1MKkC!l@X7OZ=?-ay`-qG=+noY{uTMrLdH7P?Xk)y^@+hMIX0?WKwvwU|5==SQ+OsoL`-v@n~<WgGj~1L76!0I{7H2&G&=Li9TXgHrvy-N%mR_+<=L75n%7qp<NP<R}AO~nKiaRc_ebxyUI+7Ikl0dgIg1d;vOn{GY_mD9p1IYGP^#|xo05$g_mqFV&YKw3;YSxSyAW%PR&vK<O#}A%s&>&L<uUq)By&-5egpj-1Z?~P*@ScNgPa%<t_xN+!Z#w96l&Ss27Fcr^GR~x8XFpGe%Z3xuv_)Tf&-o$7I6jp?u9oy;Uu;Te7qZ4Ui*MtanFRnY~eG4rL`aKV@1@1#@$xPGH@z<ysSsy(;hQgImzPS2a3F^X}{+d{uj5dq|~1H%Vuo{r{+mUoVXk3?zqOIjNRiDRp}2bxr7O|FdZIA|vYE2NdO4pauJcdD!|Pg*!~aEAC$rEanBl8t1PbZzk57P-wLwPjx3B4xzJ--5QyFV3<_K+0D{POTD?jv+7|If^F7Q9f|kNXL8CRMn#TitL6aW=qY+P9ON*+c>;0nOCOySfS=*^z<jAsVkEog>PfO`4&IR@00|8BEN!R``$p{{N%B>$Fd-xXMp+<CO7<7bgjk2rMXW(oeQ<|Uf>=z-pM1VL8CNvUeGEt=^qFfS5e1D91((|ALKj1^GGEZ}AUFzoPZF!_1CkV3|8H4672$y8$V*Ba*~XF$b%i0V*9b1y3GrZz?_VjF7L>eAQxPZsL%bEWiYKthq?*5E*MCXp*_=ArWVW%Rz><KSX;3iYughxom^sQyK2nH8O6O66GOOo{EQpM0)~yOp;`F|2=uB(;n3V)k5E7hWk#ZLZAwf~1u=tT10F>YsXb9X=Jqu^j(srOfj6&}k)GLcdY+~YAe-3||O1%6sMmQ)iViSrPgkzk?Lmz~6DFxsX_85#~$uZrA&`S;*ZGM(B69WWH8<`vO)*#C;9#_><fw_n32<BRDB-L8zP`qiY)?XkPW;qAK181;3>qHA|MTku|oJeOBaBj*kBQriiz$9Q!q4Bk2FTxI<{3oiL98tkO63sZF=}5+-;b1?1?TYuEq#ngRP{jwttAYPjGM%`e$f(G`y&d7Oi)KXZ8G&$RBYJeo$0(}o{*WJY;chI{mmXLZ!1gtBbTHE}In8!s7gRv8nVzwt22}ZJR71V=ahB6Pz$lp#5qjsbduq<&PMF0FQV>CF|D>WZlF!t>6=s#o>13O9!fd>-hEYj@qZqcGGAz;?TAEaq*s=2GdMs><6R;vIn$sPru)hEXmKuZ!so6XTyiI&c&sGG*i&mZH66q-!@Qc_!q(#c~@^=&S{3|vfr`HrO#@VVXL>w&{Tih{@Y36-}=YZqIN?Ps%!%>k4hWWNnQqHPiSOGENh$30lPNN(6uLgfHj94)qN5-3&-VOaV?d*k>kWr0Q=B4Z(C-&Y}<X!-oPzK_zPzg8GC_vHbF+h*>frPnZ>{0G{B(tR1BBWIQ30c)znuw&9Prw^O0FLO0QD-EYJcGJ&mf;I|@%%w4L|k+gxcg1#4dAkUUJd<W)BV6zxZ`k9oyyb(2UQF*99q(Vymd9-DKXY|+ZB2jfi#Fk4@mz4=hT$0wy7Pk2khR^m9UijD^D9oKJ`c=_C?I_N{dtA%34_r5iKTW>*9(gtveY}0V2Y^$eQds6iCUr$y?CF19f-Q;;%IZ=4WgQ93`6q?*P`33gc<!kr&Jo`o3CK+y4x^(7Irz9(T_!B|t;Aw`;XM1UO2B|6hwggLb<n#g1o_fjKxUQcUa~Eh(W9EPx^H=P7xO5#aF9^E2!6h+sHWB;T%39wP2eH4m$t<`&Q5*|j4dTNtn9Y-EzY;A6J*J=y2wDPd<<Z@8_{#V~$NjohuagV`>CDq-pJ8norW!3G;KjmaVog8x^V@^r^QJQ~fgVsOBnaib@HVhXgI=wIGC%6r#!el<t-?j8{Ed!$U~R*X7#Wv~x(G`jmzq!*dZPR0e`;H0*D`j0>g%%O&Hzt=;$gdE-9r?n?}c)d~F-UMtGJ%Y-Xd&oNAXI6ls4wqZ2EUN!+i2l!bo$wBHCmzfuI&>Ly+f0G}YC=R81wEOFgv#Q%YXzQoOWPT#n+w?=8!a(_*kuX}yM6QYK~ezlVQn3Ld$f{PW!ygJip=7~NBIp3@9mu|Y!*j5xN{c3P)N+ACy+xj3lCJNSp`#>NF?ci_7@|T3fQYZb)N1WqjNKXb%Ba2Ql3L>5x`<fxWoduAX=TB+s)P?!cjt<Z}J_z^@!d@7T_()-AdzMIRfv?q=qv8Q>6lL{LEm88eh&U3-Rj^$br9I37d*)#Z96X*$rylT{Yqev6{l?%nJy>z;G8(iTA8fLup2ZX{t}+?cGd`;ovLj5lS=T3_F<YDnR+QjlCFy1COkD6dv%IJi0K-@j`0Bj)=m%QvMxSXhVZ<4pH8I7TBQeH}?>8a#n=qd`X=tl1j@+;1sWmAjDMJ`|P-6%UPbpa&?c8e#pvl!QG>@j=5K`+s%zf72EOf@4zSmy9W(mJHR-^VT3>^5EMw>az!^Kkov<Jn{}AgJ<fYfU8AjVichdSvEp`1;r7dL2@_RM8DOQgTMC#Llr%yj;si>$m+SLMP7g*|c%T^Cz*!D@-DGV4r||PhstDmDr%Xlg3DI!i2BWs^)?cYl^*7lAsp|=x&4=41g_sghK7c5S1arZRG^Z)eot}#TH_44*0~#IInyugWEAF&7^R2A<C=|352IB0N0}^AJQoF+|a7O%%w8wa<O!T^mfD*Ijjr8yy>-0x8f!t2Vl?%#ZKke1<I5loB<zWTR{X@48P0j=pwHe}{LTKAeGlRR>O#QQKt6|7A)5PLV?l_w#972CnQ@_6Qv(+1MS-sJ-K@#F^cn(0Dy%*=$_=7Yrl=?rn*)&3H!)q)D%dTQDbkr~qgndWh@R}J!aJgKhxFa7)6wcHDD`<GEtG#fo*~uPtde728{gIIs`Z7ZRjIQs@SOrBs`}PQ$sn08`7x4Bvw?w^m!<|`Cm27+-iwSlpi$Era%{Nd#j}2jfXJl*v?T9gg_t(hsw6h|Ufb>Fo4I<!ZQ`5ehkJnGvva2GTV&GX@<*{R=pi*A*Gvw+^CvDpdO8gcas*I@w0MTGL<y#xdrE;a4J2}o_-c+KaoqzbQP8$IKy#zyE;r}}*rI4dRkvv?p^@D~P=ftz?y3d$CT&h!}H7JF9XP93`AqSjZA;Pe0EmQ_M3l?%RNNE@gTvP4P!2tHa{mL++Dxf0~l7IY2Av6lgriqMC9I2O<tRjrd{MYTBY8?cvz`F<NKPpHGEbET+vJ+#ns)e6+o<)Hl7f_x7yL`psmaf_$qSqDs$7cr<CDGuS=VK6m@0P-_hCt&aWJlKJW^M3)njgCDl(E}w<}b|H0cumo5J1rKr~?3B`cR>nMTAKIS78ZA%ZQmN01%-Ust^m-S^$k^Mm9Ynznu7EjYrvAN-3pGB`r6i>pe+;FCM}R=L`G*1Of2?r8d=(uOS?bYK25fTk9nWkrZGKs$Y`-8Uq4M3dwYlH%ZQp)GNZ7ey4`8P#njJTw9{6kPC~ot(3fb9U_~g_AIre(5CyhMY?h74WTnEeppmgVr+C)GaI6QLCQX@ggzqXp1!{iOwqzl9w%|>jdwJCQa5G5Ev;>(@&vTBKHN75qYi3GO}%Nzq&3Hk;uX*6b$l@qq6>6!`84(zp+cI+4*4G*TDN>(t!_$c)}iHMN<fE4iu6XhrARYwsm((hF|{j?FQPP$jN*^mXX5XpGkUW%QY;B^WSwXl05-{$QyI6(MUS5*63vieNlAaJllKZDj5cX&olcCF@R`L9$cHfmK^cdLJ34omhv9so@R^cI*2{_r#9@M&W&N|lU_L4=H9sJ;4jdplFZ<fvL3UFE14kYZ4UwyB=0ydW^YZY3MNW*no*9npSp|&l2l`uwm%99K{g!`%VcZ3g=$5e3NfV>Tg^1eyG+zhAt`9*LXa{67vjKx370x)86Z>EwvuXyuY|O9imEi`AI=e3S4kIkq&~!BT!~3)7#ls>F)`^e<4l|8~8!wygwzp*%IaaBKce)B+m`#Hi#E&dO)`5^^crDS}zonfU6ryeKEK!c+nr5sgCRCq(EnQAzgaPVG4;d*{IbUR&XvwaSNonvcAbC4!j8g4&zP4?>9kp`8TIRr}zp7t<x3q5afBJ76sH{-){gCp{pD|h6UB+fybvW{!EkDRq(8<9>m<3g9+vN*P5XX6y-TgX?0cX?Jjpbz})AMU)glHQAMMtZ&-(i~?+9yY8-{~t2dhUu3_V;f_$YiZR-E?7M^5PW@4ByUJN7M5=?#pz}SIo-B+XYo}?myQ)_dGQ0BUDVOyI<!f|GgGOF=}VsHaaP{Rv^Q+m4k67bMpIvvpHwV@w+tA2}(?W(`W{s{zP^9QdFl;IeDFkBahE3Mp+kSaZ-@)Fc2FU1dAEG@Sm!w4*i?<7!v5`lFxO9_0rN4Y93ijL8U&opZ9&I54u*YZ^1~nJg?PKwOUfM+rOE<0h8`|>HY7f+|#?#H*s%+qZEp7s1ro`BbEobl(+Ic<`(b!19}ovJZL%)g%1wo5rwoC&qNfI6h>h!^pR2_d8d|1<w$^wf281x3=0OncoJ5=lmaTM7LpMHGNlg!ADGQLc~Vv{HB%lPCl5e?lhZeIk}0**DL;0>cNo3bhPt#Ciry#eygy(WfZzcOH+`%BKjUBDT+UbibUA$=vrtsVItROsG>?%<46V?R=GJ#01e;2f118z>lXcsA<xdpx{XNItru{U2^;!Xys;I;o2af;(gCGD95(<WdvY}8Ylrj)TWPJodNtPHQ2~DC_NDBdtfy5943JAae3=jYS002It2qV61AiO{`(aKbm@SuPK2-Nd0HkC72XYk3_6{PWsp8C47n3W4jax!1BNA{At1MM>)7;xhzZ;m-4!EfA`%n{?dFos4tyzy8oHqX4-Gok~IDx9gn1xj=QZUvOKVLNe?-vFY8y@Mo69YPRNQv?Hc5>VOKzg6<wrHG%AyT80@`a1+8H?a({e3?`G7;+I?NaYDR>%dbf`1Qwd9R3a@Nd*Qi$kHG1y3RDHMQkO}+h?)R`(&p-7O-`Hv_h0%g;&ud`^#c~2SZy$M)!~e?6GHp7?%?G#>u?hfKiP6I4KB|q%cOaZtEyYPNBWuzZf?~1oG9;C@xV7;mr=RSf*EirADaXn~$jL=;__!N^5#Eo+n#En27_%Fv+LTur6GmjiOGFw+Q~oU8GX%0}BhX%$gL~J_L#eBeiha71C$s3`j=`I4JiDdh~p{2OJ}LDX7Dc`1+XPj@K(lBvo5WGSaK1<A;U`b?9-717djC3m#JNCaqx)LyE|CjnAn$RJ{rv=}HMB9C=^smUqE_Z$w?ms4BYN8V-jBGRR`Y<K~u@8A=1CY)aZ4H12H^Nc(M|avtR&K^20$#?enj6X5PbkI6cO#M8mnQ<X6aoo|ygEf%airJG#&j>(P3I9S)?HMCDcKe`#s{N^T0P-0NIngRu=p02xfpQLQzm64v^C+|-)oFvyPvSgnryNR@xwz>6KV8-Jq=}v<AYBZ7REcgg)oeC-n7YqRUL$!Zc!i_MndH;s16U)D{?H){VqY{iVpQ9g8q6tJz!q8-$#~-Ry;Gd<{hyZ=&aMZ>EP1p0omm;^$KkJ5guf0VBL(DpQX{Rpwk@dmCf?egjOFMI!lfQk<=-dInnCW74WWAKtS6O+lU6phK_xlxy>^{d`=1vS&d<QT)?M-OEx_l~*UR?pXO1-XtJ}2R%eL!@!m^&^u!^rU=NY$+rZf!+4Ux8W(^V}*?^S?pm09L=EUv>=uM$%1XZ9rJ$ECmN1p5e@%{6ihxJB)od*jltVo1P27qY%zhO6fSUA~yr9G%2xuvqVwimxYxPX9n|u><ooUS5Srg4beNCc=bDcHOZsWf%n6I^Qs=Ld|`zf_j`aGOw@ac_>kmdEV@tuDlWtq?Yq5w_R{)2-dA@YOvuf4L8t#g{$;{8B8=3Da7=(hzb>`9avLFHAk(j20YCox$TR3mIor}i^G3Ff*;9ZzJR^a&HFKSaDKzM7gjJC7CqvlyZO4Q3c)K3eDR+oxux=vAYpoz>XXkN^H#Fz~j<YBxXh$-zvWh**G+R=0jaJQR-m43r@l!_pKm0~XKxaT@4vz;Q3Gxo77u<KSM<}3S8U*|S(*H>9#KAy}d3<Ccvm@L8w(YyTSkE#rK#;OIaRvK|y9b4k&T&{0CruLC@G(|nG7X1~)L2RQun_`d+-}5rH*$c8*j+Ph4NySfJqANnh1egVs8>%mjQU!or+e-!7Mr?7sjg|b*b*A{*{TpM49jv{5#XrMfkx5P=cx{?DCkjre`><tv_u^$BbP=9ol*#OjzGj?@`&m?QhnSsu3(H0c87uSXTqg8EC-8az`D8m5HJ#|)_8AZ=Emq%20-Vskn1Twb6RG)Y7<p1UC-l%RJ&E6Vsc5f4H)Cj`}-2mi|R5QFCaEpw8Q)UK?P?Vh_M>1@89^G@=~J{)bop?hk5Fqq?C|zp>MgMg#ZFcFwJ2J#%M3Nk&JW`Gj3&5YL(frs8qg!RL*2==qlL9Q{EWg-h{ybag`IRG0^pbG9^_XT7FC6_ygUz^3OmQ3pux_SQG=fS#WO~qY7yxxP$$%WIe(MIc86;Q4WTol&2s&6a)%E{8NrXM50^^2x;_aouT+xfKrM&Hr@*C-6vb4l7ct}Zii|OI&y7Lz*~<-XoEAdFEvmhP>|5HsZ~E>n?WqR#%G7Vx!ajC`%+u&bMc`0aQe`QJV<S}ubcLG&wqQdl|pd@0}>7vavvgdGPof|^h0vGPTxbJN}tys0Tm%|C{xrziR7xDl`O-*5;+i*qzaoFbwGFu#vD%-E8qaa{L$Rb5&Ch3j{q$Oc?Z?c%RxtXMM#n_3=Apb^^Y9(YAKA8z>v-VBmeg+*GM5FR|`vtlLccBk86E&byXz%uLKMv>Y~@-<+3J(OK}}j09VQXD=ys7!gCB=nk9NL<8nyqm$dwdy@cxE5adSH(XRDGgpj6j6Xf-6ql?>FUI^OFrIsJKL#jSGI`x!D3%!%-vKW!THb$O&>mJ-v_cxpz8loFx=|QP`;h+I_dy+ma7(g^r0|y(WG)u4eI8*$FV2k`Nc~W>>F!zCEr*Od#`?Nm-k7&^O*#>fOn8<>xqD4{JwE~&`!`UN_#y~<w=Le;d;uA#5zE?p6;}7ce0(M5wK)UfwZMk3PV5|aY>o2}0i%hZ+`}F;SEEnAQcp-+`A-OKYOA5^8!#R&9!UJQ%DeV)?r+P<eKnPOSxNSfVfVt^FpX7N*%V2O`j?vHrV`=$*7ZiA5`*y~a&i--iU^<fP;7W}P!>D3^8^pF2vF>M70*T$OFY+8W@ao}cux-P)anJ>F0R}`Dg%56Unam5v4r4*WUf&lZt~(DG-a{nx#5aitk+IPUz)RYp9}n~iF(zO_-6iXaI0>Nok!TN{ELqnd{IpQn1*g0ap@Qu#HtDAO?Q}y>v4?9TQvJTu+=bRH)`=&u>3~o|kNsGN5Os?pgDeAvFrmXDBy8aqHz5k%pep1KWX<J{3D6I-6RG)y5|Nf>G~Ge7Y+xftGuF5?KA0`nW)=<9I>gXBn`ZFrX2*#tRczK@pYG`m?^yWU`E}&|r2JL$J2%q6GbP9!p@PutYp^KfFQRnQgbM)#sO;2UdWP%y65HN8yee{Y8LQwqWUl#=pzJrNBO9#`EEzi?SjGvxfklX#`3b|k8CA_6b>!hr7$YUoa!Son%nYSlG8Xf^yk1aE5#Tl$rIoN-i5n@eZ|5R`1T@nU5uOi`aHBfhRa_D##qhKqTpPg*cL2ex#6ADX3m}z}cs>M4<{ed{By!fM(fSJu@Nj;%mf$n*mk1`8^!#flz0RLKuOCe9<5Hd^Od0T*aL5#ReJhQasN)WT2MHYvyje5@M323C^o_8)MLy8bl~p~^1eXkh;!cW}M@~DbSZm&p#<4fL-Acc8)*E8rO?&PsgitUAdF7chXXe=XJ4{Xr&UM68b&?tbxwNrpYA~+m4A-y?8Sf73a#3i+m!!o?gXo}YJTqs@cj+ta!9#lTnp^X5^B90iES-D{cq-H?HMqcF`c#KVXZVIu|J^$?sA$cE%H1Bu??6nqmwL=rqXrbw^Sr+b5b~8;A6qwiWs=+fWh}EwTUX1hY~pXApJJoLctD&JEu~HI$5SVQzv94q&felV4NaVxX3Pqj`pcdj{*)rc<nkB>6QBnRIM_d)y}WF(@Gx0wdVI*Abymtkh^VHhs2MB{TqXT(#nuQ?5zo}zDwc7x1*S}1Pi+f1OfwxzPb()BP{~4re=`m!kRE0erXlvt6(~ai_$=jg?bQio4Jj2>%p>728jt8U1vdDi3o5i88-~r*ggo<w%yb9P?Tm}>OQZL-rD5OB$e?_4<LT4|TCy5;K71{^KptZ#4TbT|(k-2#A@~5nAgHwwf;?vm!9@I&uYY+*xth8^LJ>v`z77i<Ai5HHvN6dSFTgLX^wOzkwyO^a@jk$X_O>IN213KxnLm}^agw2zu&>!QhTaWq;ABtX{J=7CZK1u1ff6t2{wCX~v?+qT%LgW2+!W#GcS~YG&q}`o1j*d*sK!cV!EH6##GpimvuaioG8#hecaok7plS1dg=fxOa!_d$gJMU5ix3?0lkB+tBYZbxv0giETcj!?YZcZQJ^Fq6NnsSs1wCZLoK}96dDvRA7^Q1w9hl;r>Zk8QVM`Nd-ZV!fAcNOmvW^qSrH}k*2j*U|K6e#pNQL+?SDD-wa4!ARp!lZU$BB*q-f|L4BRw=D?nD@_ugQ>!IygL-g~|EXYV<T=&b@7DLCH1scm0zv?;zM~cl<kSey(>?W7CxWqBAZD9LkUYQVNZc2${OWws`o@chZa^+yXWRIIN}4TC>R!-d9QodcGZS`9TM##tgHVa<Mo{ElPN|Yw_&PK03s+%o=B&5G{2u9_UdJMD_#lyn5}SH)D57MmBSU-F=2{k0=BLLrlUvk}1sH6_WCW3xI8^Hi1+J>T_)A+V`f}=3MXzQCH;a2D@0mYpLTle->?>9>TrMV%ZojXl$tm@C?S5b6N-#uR5n(9?A71UnBZ*nf<2R<JS8QoQlnZ5SpEy;Cd~Z85Xe)$d<NfY<2u>jAB|&vWsO@l=AT@r**0|jO(rwn*|-u?Lr^V&&1E;%>hvXScz7t+5u&-HEe%vWha(}vy`39xi#nIL7!=pg)F98e}Gc)1>u;x?-v8*3mlFASr>TT8!0P_TzPMKVjRyyn*&&_L_*E{y<g7o;*8C{2a3>Hh#iI<5J;zXvt+ly@TvLRk4i$c_%@v4ve|6Qs9PTSr3I=eg9$DvD&*?aP!k4;$z*)ic;8t`tc-fu8I#&WA?~?@9F_^2lJL+7a!YeaYz@J#{3$E!!)RklP&T>`tiG`xz{7psG@Ze_?BJT28q&vvp+XPL<_`G2bcKnHQ2pel4|T-KMt`-x>Y;KK@Sz+LkSb(ZHl?Cv{*|Q2J48@{JB6y)Lrw)-6C28Q7NwkC@t_V`5=rFb_%diz*k=vZZq}4LgpNT$(>=q<oaW0lEz!AJ9Z`>13xhKsOT|khga|VvCK*S>?1l`awgPQe??my3@hfj~C~>$j+<Omz6IHg>+35=z8H+s(*QrS&v$_iH(%zX?ElaZ}7>z}>gA$$%V70J?xrBCL;KJuTarmTG6Od~&+RvI$@)E}10Om&k@JfYx%XyWR*sz8ipmN9uGo>9oeW}Cq0Fx>SGC+Gx)lbZ`a>GXf&p2>wf5}~NpgIBm*>ZNW15DlE(8!p35#)7hc2#kYvZA>*=D)J(L_dbRBGJnqOg#n$y+zA*b<=<JFN0AEP1Vtol^;-MK8jlOtU8Az_eL_%+$4r(!eNwci>u0R>}j)liq#j#1>_^B^cgSkVzz&2D5F-NfMezW_qxTGX1W;zTQ9dx%YkECn?t~sFj(Ph9;5k<sM<+1^q0eaBX?J`i_hl9DP`?)ln}{H8(yTy=IcNi&sA_tk!Bg5!E3WWPCZWd^f1}26ND`?%9(vhpb6OC=Ss9&{P9ciIe<*S^$-(US1_YylJ%q1VmFk$OAf3CP@>Z2E+rxgmi2L%%z9oJA!n6jF6ZAK0xU$i><EUEy7<@*t(JmZMfpejmhY4kN~2H_*1g7e5*G^@S5IP4jOTPrQd8Nxs-+%NyfK8BBHSKifivDkU7xvI1y#)l@M#1XHuLV4x&=g)Jo%wUs^ThZp;jiw!zP+_%5$Lmp-W|HUfROA^t9^Itx8lW;_f~&I0#PC_w=Xf|09nY@<gXpw$Eza2k2>nG(8G-b;`Au1pRtNpGDDkM=r1f@X03m%RO+Uea-AMm7?#E3jM;F0oTSzD8AguitG_FK>)9X&m_-N%p&k-&Ki(YTw#_tI*XgK8yF8!wextP<=7(4Lt-yAjCz#LyR-;ARnfs>Uqm<Doz1h=m`J>m-4P)BK1M@bFj)AzRxq(x5PR%?TGvrhDw;QHvv)|m9Q$N2foGv)N?9;`y&er=PS=TpW{Htkek0Fd^2%+Ptco#KIo3LE$>fhWyg&eKiPcr-zTC{gs9vs|2?#<9s@4d;n5LtV6XfFT80L#0ujfKq5|n9?UCn|FT+1Mv@KKvI^GdgOu7S08h4@Ph${UD>v!x3%#>&+kaorvZKf0w=w%M-Cd#JTg%f*y+I0`t#!B9AHUyTM6RBDF5d<wDd`~Xh7qZ&Ka62aZSGh2BuFEek=k5S%9YY$iM7rB`w)*;&=zA2GaRsBNwq`LXP&RYA)7;=UtQpFd)^35z1x#yVI@USECf=tEoVgJ|`+^)QIjs5<bBsOl7uS(Ui<f|`l7ULaiQ_kxb5Xc5&-VkoIoEfhA%XHMEyMD^HImMk5rhx!P_X8IweMP*9a8drtvKTl5pjnok9Dbso*K)-`e@W~d-;i*PP{nf%b23vm>L*E+xp`}tz0C+Bv4;1m=#7K%xBXhXxOz4J5RY&Bx=3du2ecX!^j)^S(4B646ix@*;#R?mR&JZXm;q3Td<5D~(64CaMh_{sy82uh9kBQ%L&iLjHSG(>YHcK!fCUQ2lrT*K(bPiQJxDhUhUq1)AEMPrFwF(_{VejR6}EVDjik7<2^NH!|HSQ^#Ylo<WnReCdysMZMFKyw{0MYoHeq%i<u#VClLQ)JgeVwp2lknDtUEnrNsW@gACz^HI?pn>*#lM#L!`t^Mfp5_Lj}Uf3u;(_<5FO&aj?KO`l)~=0@KEPf?Tq4?Y%2y+T!4bF-%~Mj@%|}-pbM@xUlSl$~HPeFg*D2N-2jT;wm)q5zBtQt?#5s@Izn_8V4&&+qa<wtQtO_@RzFQD&FQfYJ3oQvxhGj5zg!K1}uTPVmf_|<6i3N2Fe=WSStp4d|921>Ko7Rnl<d%Wf#7JN;G^~-pIbdJH1?3xMwO$dUs211APt0rkGemRKO_F-n@bR2Pfv1Hqf8n<9x);zNCMoeBKaB<)m$<7a6zQ!5N6<cTHDs0#3g<L<|cS*;!anPQXcEd^n$qJPuPCav!Divr6vQ$px9+Qlq=qa)ljTg^A!Aa8b;-Yrb}KEF~iB6Ns=Pv||9sy`emO<6*!Qg5MlkSS*hHe*SPo%m6|*qI^OWth!*uXeIl{uOoo)M0fjOJfCNF&8qW^St||doaT&F2TvVVMu=ODz4^T+Scy|Y)}{MFdkA1^G<KGg`D<tJjpU^K#JqJ~Srn?);SDro5RqNT<m;C3SqM$Y!6qtqMPl(Dg#6~PLVNOvp>uQgz6`dIBPBcfsJ0}>Q1q8^$AAf7d?mio9=(p&uOZtQv-u1N?ge(VK?+yj_S--KIrmk6G{uh6b=iWN?rq8E%6<iN3_x`jpjt2!NsQG9aNseJC{rECO~1uq#>x|~5e8XsG#Ca<e;~IOTmLt6hMu^T!Vg^V7%*0%8L{GQ34VRf#VhT=jDdWx0RC+gV}tIYN|qnjtY$#mH<n+Rfzh`am{~8?AhBbNOhXsMreaCDG)(>+Ht3WvDfnx$g7}-Es3_-4T3L^mgBGw}3|y}6pC~QBH89n}dI#YYC|j_+=_0@edk*!m<Il_ywGTouIo6o564(d074V{Kld^wO-Mj@33BzzB1kK$P+%L$lJQvn?EzDk&*c}K2hyDvZ*eszLb;V{(d(%o;fAKuGTl5EG%6q-4h1)=jIcZ*^QUM&*X0c{TwNc8*00%=_%LUN?Ks?i7xTDZDZEzCp$Wc%R(uspL*0H{+5Nyy`vLSz5M@9ONSk)VjQFf(?YxwPUgqB@XzG@pB{`g%rXDlAZ19#!6Jsn#Oj4?I2AFD)2e)PBNi&mtbYRHkup!1$CpWET#TG;$Cx31TK;1-B=35Bx^8t^Ee8vurNuxr4|C`k=|({da~o4fTC6J+@kTbQQ`B#cz3DX{Q2<kND20&8Whlvm1f8fR|C1nn@X(Ni7ll}1Z{B?Z%!D=TNK-O76|$MkPJfwXWWk1PSq{hU%xP5Q-t?Zv%y1yhfFFFco1u@+fv<-Y8gA&-=o{HUvn#JxCeUnvRT4OljetAQ@s4App^M$N}ygX?Z}ktb<ujJ_}sIT<o<47u<?S|>nNrT;l-tA_EKL?L=}uwbk$rrN2X+iLdlR3lVPtYHlDLj_QA!YUmz5pj3+o696LTUE2PPu$ewpK*DxQNbA=ir<J5I^ufVn-kii)mHW^S-3c{nuC_TH$7}~*oz85*{|4dmnys&(Njyinl-^w1_6Kg`P9Pzj1Cs71GXrr+<!D~x+?#fB=X#*m~pe83fU3*(rD!+CXBJzNfmmoB(w?-<U+-^!Jnxjdh*1IxJp79;@Dy-EM`XT6U*Ivg0zNlVmU4W+fGii%T}dl=>h@#?3+yCP>gh%W8`!N383KmsHbio9&7B&XsKS!s-Y(8<r$V-_5SuTtG`K2q?fqby75S#3mI><0Ich4qZVEzVmRQHaWoV$g3uvj%O5ddiD)W$Z%9&iTfpF^>(x6v@NKUe<b8_?X~piv-Tj<H$4LyiZ0i;ZQu4=IJvrY93d9Ts<>D85*=ugEIZ3;glM9YFyUIVOeo%}ozRhW60GQnouvd(@wF4}nCS9}mTuDx0y@LK5jq(6bU?~=gVi7lXcAYvS4{QpLY7_bH!8p%cYtD!bnI^CIPuSvSW(9%<!YA*|3_Y05MsG5xCXp5Lt>+AfPokp6LtYvT^o9&j2UYc_6#v>i`|Ub<It}RW<{OoSn&llj4A#<1|Ap|3setkGp5~%J>_5NwS0Rz<wL$9xpUn~S!09CPR8yHc3%h%lu=Fh}lzqF%fhv7d+(?yBz<sGO@bDcI2LYeNwP}orK*|Y4BN^Q5ebG~_OV*-wmDNe=e4xN<^2!fa7;+G=4Hr3}`tfW^8eF}1MM;ZWo4wL~EKg|C<OhplFbSw9F1*%=vHSFljD;>SHRVcg@!w;iF&<}tfW>(keuR{!C&b14o)`t5aUX4RgJ9t6R52aREe#v(vVW-YkKeV*y74s=yhb!TzS$)KOklebPc0Q1w^X61OiW5i$IwIR>WBN^_cWz{GqelddMlw8JzJvg(ry?0s5ZE($6<X|cC1Y{)NwJWtX3a4SZ)98Q{P;!P{m+S(s6UGd-Iim7Av>AI8ZnV)-`~XSiV6JlGOU6ntNz6nfG(3*J7IwzdGR*Os)k>eEfG74Mst?UX$uMxs1^%ZgwOhW}!QwW|xG9B8i&#IJd!olRs!Hd$qiEQ^Zn~m2Fo(JjBrdm`0}P(<)KK|7-bQZ7fkwrSn9egT}`s?M9zqA-*>xN^AZvDPIG#9FPY*uOy+Ej8TcmB$o_8`HB_X^e{V6b%jlOfl&nf*xoXjkf_nj(op~XJ!RX8f)fpezUhbpUJ!qIzY#pBc_`+>64;1u2->ZVJ1q#`6n^n2m&!!B|HeR=ngnfb3!yCUR8t40*6OyDA{$U?&vK61F(%l`QJ=3iVaCx+&8B-^#y=@@QoG8JifBVt&V3-W8cr2EE;7W##LhL5*(53LnhPQ1cSy_0j!DH4Dh?qO@hFmapeKnDRA}{qubI&cp?jW?O^EpYwTXDMg&IETW^5-d=SzmH%JZz0xPw|D&phLAK`4=3;?xyN<9~bW{#owj5i@9W4SjD?RbhR7Y67=8?5l_lgDvD`A0tgjKJzd|AsmTAiC6M+zcss@ZW;rXeVGv-6G39jy4JYKv~MV6;QLO5NfbaE!tI~+04#^@F9w)t$Gki9wB&B8`6k_BHV>soG`)Z@e!R$1I%kvQi*qTa>%T)Su|po7dAWBGl~X!-!t-8)N4x4bBjYjBWfo8Bn#lCka!p&SAFY0>tlRE&vzHnb3^$t!v<CWKQ@5~zR=|I&EtN`V5lAW!X@N#UEh+A(UJ|q=e&w?dPfbLGYoS7F$X%flD1j+h17HP6c8UvZ;-=<0iQmlC(Q%JvRFQ)_rTCCMI}|p=yU2xcqlvyS5cqXShh&#wfL4Uv>k_>o(u?H>{CGd>>}uTbOZmgpC(Y>qr4AK7C42yJ;zKxTMc}PRU$r(jz$xCr9Bqe0%zK@X^lL6^Mt;^Rq$A&_wbzBJ72|8zpy5j2PC_Q<OC~1&C92u9?LH*^&*z^Yiq_N*Huuh{-@#wNKkiPO^`dt)y~Rtejhj5l@lhj^`h(ex8w8jiBfxpL6W#(3k@jQHYlq;#%eM$67&2*3gx3D`HCv(2J*Wd!5cyC2b@x&V(#{*B)>{*DvVB2{u)iHs9Ts_+lu|}Bx(Ik--qqXC1zGIYop6Loj$SCs=MGu}m)R)wHxtMlHvWPkHMl^`iwh>1nmKp2!gTkgO5wtRp<KShu<dwC<D?RSe+H8H^sm=1Abiw1i%_x+TXdNws&zI=;~E6*c~5ulNipZsxx1Q8!0cvs>ULOP#<U}iM0D%`gHv*dDGLw>P7wucQ6W-?%sy0HL21xKx}2W?MIhIdamf;9u8sG7csou&N;fX$*~HJdL;(E-0~PWG&2-nK={uABS2>~D1S#@OH4k%7rHLzOfG*39>g7LSK7%htCH(}kds&UcbDKq!X=Lkth54XnRRwJz3nMH1YrR#Dk6PxvjwB&~>wZ89XVH$kLah}a#nv2WUC*lpusBgS&~e6cDR$lmAZC**KbYC6Jx1c1rk8lop0(~Q^>bo8*d13)0ZOo9xGi{n=Sy#!ADASGJVL&2!&1XhZ+h8_#9{C$OF!cOV~dRw_Q-UC?Z}~uN$b#iaS5})X7fzhiUtK6R2=OD{5{uhX(^vem2f{FoXugm>L2yQJt})`L^pkE3LEm{M@Jh!A3)So2m~u<^gWRxY>d*_kbR}1_FBpBq=xOhG$0;%%=^l24PG)X%ow7KTt;O+66TZXcnB;7m2-VN0E;*>>F`QEvFBqUrd}0{S5*jTiLNPe?Unj!S|iGT#*iczUe)m}tmI~&oiy=dGnMKUGKtMvGw9e3$X#P)XRCO;S*`7;f5Ffk-T|s(l()h=J~wB}2{Suy5pf61ye@DD1#$HL+Cbxc_aQW9!OfQlvObluvz8ZVusFNRV-sX+wR0lK@X+T><u~;oY+kyoU*7C%wlxG`;2rY%oE%E`>2vUyc+(^BvAmCY_<B2mEm$$vB?$3u6ye1x<3;ge#b9gjs<@Kk&7hqA(kF4Jm_wO;ek4i>y4At-DX}%f<9&};QU(}H-cZ}VBD5}u1So$S-Y>V{)wn3S<Ek5PF(QNsfXXZ$%D|Y&8Wojy6phVlQ%QjkDZ$TscZ=BG6|{O{8T4%*L__z<)RR$M1n9e%TaGvHI%Ie+6az(S5`1(XO@pvC4O>m0Od>0-@Yp>^Oq=ZHq6=Jjf_FR<YQTY_iWyVAnb)+H=UX0#wkH66Y0O2$4{WA<pbOz+7BC<cz|0!sq<5UC2c)zjFsP79b4_cVBk)&DH*a5nQnMKXOV~hh^G1RZ{NLUK&@S_Ce@zfEbXJ%FV-(xqN9dM7<3!f-K$5VOE^&o8Ezfu$S&Ctmf_u9}#q@Ll4rU>A%ts&1Ab#SWP)fK0UQ1V3@^@A_0u{_%Kt0k1<L2CUHSXOBfMpjh!Z$Dj-1D=d((JNwmj*xUhD(@YKCWP-z=B?V(u}5gDon?@=OU@^jvWeK7~V4)Rt=<pygBBC^;J7UJww#)LKOxTqZX~;q!xeG#TH19jAg`28Nb!v3|4mtdueCSDoyi-0JnX}u?knL#v?srDMnFfT5ONGf><$JT)pX#oLv$^`q}cb^P^?($R6^pX0^QbI<KJQ6tAs*WHkl96jzq4&@4fT2?eu?8g0GSx#ZawvMQ#xZ}$!TPlNgNNgVPNs!>P{xY<_^Av?uN9CNExQ6#)|$R^F~Ef)~FWLLoj?(d~+03<SoNeB)zL3>HDmyNmj*Pj88g3a>Lh+j*>?xGdez~|7}9+Ia?HNcwd7!Po2vMn)byX*aFor)UHX*FQD0>zUBPP{5EMSvc;m3daRBO95G^jY<TrEvGV$D7c18jR?}aS1zoGx;KZq;yKKP5bmzwu*KkCeo3)yocZOu>Ru@8*yP&r~BaCLI6_??yqT@lu~m-)pFm69YGtAFn^@=JOWJY)liklGk9VnVt!Lf!Jx<772Ny|97#2BE6{~(8p4naI$AHG1kOr`-`TacZXW<y00AhE^{f3qZ8B{;3hDfufa1+njqs6C#@D=8tBkZg$0%osdlGJuzxiA)4M#1p=1%!U1cv>x=oK06lzp~$nF<BSf-l^ZTk+Tb!^jR5v&jolZfn~q7mq>P!yI#^Xyv|U7B!y&oNOP;$tl1f_-T%xRiqiE7j4zDpIg88_bK&QHgyurR=tdz&CS8(PMp$ysf|CUK%#Rh)+Z5PT1<rEdRO1vfqqo|xPryi{Wnhz{2K5|>T#X>I&8V#GpL15x;U=EE~QH-!%9zvB}zo-pb%J*UVrQ@34jf)$25vcP4OE}u?I=h-*Y}D>k8qidT_MNjEH(bTI_XIP8s3=_<`XcJx^Z8e1k+1ML6cU-1G7~wX@=T4n@ZK%#+CkE&KV`vN2q;;L2K=<{X}2GoB1(h{_zuB2(e+MttGkjpRc(K}UdO8UY%0t<f)n!iA868|!S?pAQY$q{uo{fM;IMoJ6M_yyE7-brO6vT=z**1Uot_lU?xaSARoo(I9c=peb~<0JAztvCGhDo1r?f@y^DO9Z|kB((GB;bRCVwdNS}=2}{vn%n6#aDD8mE!WQY|SWWI?o1#ZP68&MpY#A5PF2MY;NyH(GMpn!|CUmj92UIyPM2g5$Yfr*>c2WW*nOv<vpM`%LeIDdjkF>g@Yx8GT$vEuPN%@_JQDEeY0{7$|qK)MSjL5_2Xdt5p9%FS&jm5mHlN+1E1N_{ya>oA0Ds_Y*(69&oM-8#-!Zc6JT7aw<KTs}FBwL?cNH5_QtB#8sR(VEjAMH&ONY=5uRdE@1a%ogp)w)QpHHd=%GPdeusfBZ+{&!Ul=@9FSE;CfbbA=}TVDnkaRqk)W(+Gh3TWvCQG(=YH*n`$OddRlBF~(^{t!Am!f^~HezAd%be#eTvD+mTjgN)&P?Cffd_h4XP3bpsfgS)-SebmndAKL$`pal~TB1Sh};CSlFx}_91^0z+@GIXZCu|Y5hz$_zCH9HL{L|LpdozR>7?FhjY&V86}yENM29N^hI@g&hCv6DRENe+|TBOv*O+FGom2JNAQp5hk%+)wW5o4_3-$T^W;FNztC5Zv)PDWy9s%9g!lT#)&*1jEk3jEv+wQk%Im_Gv8#Qsa2E+lV}E<9JO4&ti<AM6qbVGj28zoYMmeF7*Hr;f_v{$qVVR&=HSogu6ogcw&sBw7*47Fj)MfuqgMG!6j$H7O*6Uz5~e=c~P#Us|zNh#>Ap>1;{e&5<!Gq>YbCVT3ZFmG~H%0oi4U?g;A<cwoAHRWxSXWYrUAQnD&Q}R7x0+4H9d|ot~J!OV;(fR)(SwRU2_eL}gI5PFjONPtmdx>aFu&LRfUCw0;%8SbH^j^hu5*e20l?P8}`cWsWcBGQY0xQcv?C{ra$%poD(|-+=2~qUfZHRSqx;z`n<ZD;@$=30|exz@(TwjUrT)dc4aJ2tgWn(Cbm%-hyicn!Ur^w*VW*2!4vz&PA4#AxPUX+!2#0jO@)146motDKtfc>?P+*fveM<j8DD-GGucJ-GQZ|EG7{tN>C&I^p{RjZ$CmSt~$NHj`jVi1^K$?BFJ;v)HFDh;rwYCFZK2gy|^fMuzjGcx+H8{W$PnOyylRFIy(_}qHttKztKyGJ-m9!rG15Bx!5HKr8ocQPm^0<sm--^%J5YW4coUge^eWY2PV&oLOh>vBqc=EfjIm~*Dgq;+ro*A2M*wtsj*-5csRyxvDs;!)2MifM3|gi6EYS-BfqKF37HUvLKwW1*E>tcURH}oEKs94o=MC}TQo==mH^9bj=w`*Afg7+m6I=3-!%I*adMW{EhCUS*JI?k7G3=1=TY)6;^xxR1iAF33GUo>CRU$6b7SI51hD<qf}IG3IFJBG{p(JpI3BA>NqgxX%CE5E+8%x|{~a0Snzvs&3l+kax+3lpA04mr5o(n7z&-qSy++J48DJK_2ob^6aPcx&m@{@%nnu(90lUo_8s2?tNGC5G^+v)pBiXu6>ISW%^RO_?l)^OWVxb!@4*kmJFZSOO@lbr;G+K+1<f)z%g}}-#B~$KQ!l)2ZyO}tYg59pi&qI5}!g)~=6&a_{Zf&Az`Do-0rH%kvii!<j?J%%n{LF6Np^g4xm}9w_JEt1-s}I;0&GlTu%?C|A3ck4#*xj1Z3n*Q7F{L2z`((tHPULJ|2LiRG-6;$d55<WjTvB~ra0?-(S^YU~R;w#0{&{L%RaBZ{XHI*Wm9a>o%jo)qHVY73vtYimL#W${CgSst9zv}>ZyA$6V6gd32KuGT^YaI}UsY|ilH?w}bFkr@ltgj@KclSQvDDI!^zM(DHv4ZkD#eZAkK1e7jwh-kAD#~1ceBK3tE&57k*1w#_6G1ghtO4(3-LMW{g{8=zD5*|hDvbzRz#Agq*qQU9~MIi@VXGh<mc5=)_3gv!Ddc#_vbjSV9+A5Z$tw5P(HGH=zU$I;%9Ahqebq$rGGxaKZ|XXMc;8W>l+2^EnJF|(=I-YVwq#!hgsa%dqpZj#L-?)HTr(60v8N_o4om-r`ng~j5_%IW?Jut`U>s6(ICl4<DkDe=P;Tl@V^M;mZ>uvxfb6MB%zZXe@z5F1<@|`MjE2-Fs0OvG~&WY?h0rzha$hcQsH@x7uY$b3anGgXwzI1q{}j+6>ckKP^LTd{=`>`&paK?u_Z2yAb6utu=`8LUrCGWsNxRv?E++JJFx9=rjqw&$u<xnD3r<NU=8uFyPwI?CNoqugEY>*Dzh3ffW^wT(e3Q*dCY5BZ0VUagC%fF$;@WJq2VKHmZeHCsQOrocIpm83s;iBG=q`gnOz2mS{|*nOb^Zvdd(_q7udZGDt#rA!9V+0SdDhcRZ0N1@)>BDEmuBQD$&0@Z^K;|m~Z$r2j74czznc4>FV6bPSJ4+8|;sUJgEd%^Twe(Mmh1#?d7d~>P`NC8EKsr>U$_<R1n9`m66XeRVm|qr=F{^%xvO(z0w6xTUGk={`&sTH_&9X?to8`O(=GwM&fe`FcG<%+5j`gEt>5z3Q?kY6!w@dq8X#GZGf%f$lKQqj?4FV*!*@BU`T<U(#jB)K;;a?{4^0n%_?Q(BIN-DU6gQB0yf=v=>WOcP_4!rbxKlWQw%$;ff>^~RKbhp^tm70Q;j-lpf~JoT|kezR>}R4c@j~^kO5Hgsd`SYln4To%;z2$>wn}}h<+X@E`l4}!TvDKh0-i_y|4l0WhES@v8cu4p$p@n`qv1)?q60`68k?=&OF$Mtp{WmKz+A2omC=bA$$N6IR&ndV-S}aBrLc(AyCo<-gqDbe+ldf4h_NIWTyBA^nBt4^OuT29l>Ag%*>SrdUr8Xpqani*qiDMC$vlTMn*a$fN8v<-zJpY@sajFIUmp0KG!B-Pmnlkf{V}qnodVio+Md28;tT?#0;4(Lhj=ymUO4H<}*B#<K|i&O^>a}I-Tfg)1Q`dHjg2;C6)3t8=GiScD5o-v^*juHe7(QmBEqiD!I^nSGupSDfw*!GthCjuk^M4VI=0k>+?am*HZ}Qk=T;tvcsdMkkRY4Gk!wugx0*c`(#pP_7+zY0c1+3eg)!*&A{Es0?`6xBRfaSDN&H#`l@T@lF#BDN0`0GOk_a#jLH%rh*C3S;m>fS8V#k-JX$?+AsY}EIeyuABoX2htXR8*fai=$rrXk_k?pj&;6JkG2WCzIJ=C1cDCSTQUdWtlM4GE!B%=CDw}0>gBK5--N17=_>##qp)UGLA4)G{5BO}=_{Ete~Z??_B^N5t$d2_48Vk(<R0psdc&qf7FW|z2GoJo&}JCr>BsK!ps$C<(q#K;Tou+C@>6rEAadfaqI_MZOcS^`_zEg7CUI6DJ|;z%KzxK5@z2W;kq20)=!ma+S5mh}7g%FD#dzQU&>KVIQw&lwB*v|+><ddRp|Y1Qt(<scXu`K80}`r<&A9A(bq8$X}YsoBnEQv`WR=HkR8#dWHNRS|k$mC}tR_j?O0a=W~P5S<wEi~KSkzRHHho;hqYN@3llj0nJ;nq!=ZrN&39DA+B)rH>7<LSOk6>g?!J0&4r~;t&GL1!besq7fk8Ys@d4fN6|v1U@%?&FV!PoiC=rfJMjx+%r~&_4r0Wqwm|>;_wgQ;7w&PCEy8AgIXZmex*&(c!!-zEi4T0OjdU?l#@sZ@BIaZ!*V*yJJU(Y_l#1WM6x#dOlS^XVUM!am;6|re*N^Fm#ZcfJMHkC7Ubv}u1pKQFVlQ1u8QJ6H*c_2wx*~z#n)bBuK!B{w}drNnku@Aar5P(w$c63pf!IJr40?N$Q$;=5I^-}((ZeDDv^zJPms<cs~|aue{F8e)8g#PKb>9$`98+RtJLT8nAhBKFylCQ#HP{Nfv*Hw>+e^R`?MQhw}&Qcyn-R32IZQ1@T@zW4@l%t+<_C$SNRRPzX*5T&7I8&=VNsJW|7YZ?Py_dWA+a@7i>Q91|d)?naOyB0DkLo^f(4AK^TiO>Gg^!U@MUmv^IF7=-$Eq#uJ8?nusHLHYp|HT<~_Fh=*{QkJA<mo3feoC>!Yq9csD&K71UzU4AJn+{`5&kXo9TTGQWh41lK>Nf4t(>k{!^=9Dq$Ovy6Y3lA_1VH)vdGoBwn=!S0r-w4vd@sL9Ke#^?{Gv5K*WL~lf4ZZY2CArL@YqcJNmCji1QbxUjed_5%|2RP*TZ*)`%xd#4lcgI)p$HmPFC;;|631hCO&Xf<=9JrAr@lo7S(~Oc@5TbuxVbLll`OF-`-MTw%O%|`zh0+goMELtIScs6m<hXjFI51T)h91xiq!N;{xQIMP_w~CMzDy+SSht-JAza&yBF{4I8W3Vn*x=R8s$+RSrJd=5EjQG6K@a}-_=$ArZ3FSGTxAY(oWqwJ6dP2mrWs2jL5|)97W!8R##w-Px~*CNzTH`Muu^GRSs#!QkrNs^_dhY6p*DoaBztyg^8vidjp6qOt#~?A<p5&Ssdg*w2vAf;Qt>4B^wWgln~yjj}N0@Je+Lnhp$oDX*nch_|yLNS|eEfJyZhC$>EgQY#VPumC4xv$Byh&&I&?^(pMTPUi3^@ZFyrBgt}^%LO8pimbgG=a8W2R(X-Ml9}W5>$Fr#e_OoBg2u&KQasoT!WuXDZ8mJL!R`nK5A#TP??D@1t!vALR1h}ZOQ_(!i&{AMjt=0%J3qzIiXcRivB44bQM6t={#4UFP{WtQWdxPt4I%st~l-C8lYv!U1E+Qzc!9Rev124ptPwE;i;Zk3{xJygml8Qn(SWOg3<n{@O^S3Q|lcQNOXC+XFvtLbv@_z>FzZ{mRDlNKRo(MV)7$nAg<*ApRz71r9((*r5dbtemo8n@9U(o%cXLL1!aB+)}1N8_DaPv@TK-Ti^kC1hY19Pjtn|>&ScB)2q3@#V5BCyfpbop}A93Cu@Z8M8Mmnt&P(DBCEVMI@WnaT*t%^`ccVn_u&O;KK`XyF)Wf_o1w9hTA=nMy!~o*c_n)i7iv7MvEeq%g$-h;t@fuNAahuuf#&xjwY^V|vA>m!NkER!jnWN0tbpz@^4Yh+?!5LM;d)4H`Pp`A{jbME*NNoTF(duZo#Vpc-tj5fj7^H3_K-%TT17W<q6&peAVJsV&rz!1@K+6~Yk|N#uA{SWdR!YDT7U$gQ&#x{Y&Uoy%&a?FC2M|FiVeNc!-=)SYTCp*3me{n^(5(zBr?oISrviZiVd9@1A?ga^E+ixwBgRNT*%i=3WVwX@U_#8D|--DIj+iGvpjT^^sfZ6S{an7Yk|nyJeAYY+(X|G&NQlGp884X-mf5)rjJ5d$~R&Tv`k_&g%osSjTG0!?o0Do3hosi1bfG19o+n75w7SssAQ99+ubb`&C&070U@iN4jC8Npn8{IK;T@6z|9=ANp(x{li`RO~e4;27!dT4`5!YSmGAVbvbW%zeC*$b?>qDH*0!=YNrU)zt4rRzkSRaW1ZJG`TNx?!D^}re=G-JQNV;-$j;uSubR6_%RwFYTUO4F{J0{8<t>!kN69zkATI~I9@7;3aC3|n@M5~VnPx%ZczqzRJNzbMp!>8L1}8VY=Yj^%4}D-mpYvLq=4A39Yk@@5NDm5+d@6av>+PKz{P;<YB4VHc!4RLo|pM_oFTp3Fr88?Ppa$+cXrv4rC8r}0v2POTzZoQ2-D?&H+*s&1eJT!*qF=^(uy3sMfUrjvg(MQTY`@*`mk;~2gvgwYXkoYd#LF@C31|1N_Q>5TG^-M8slt^%3IgOljMgS&Rmy=II~{`B*C1oGF^V%VGnfp0&0_}8blCp+Z+G@0069vHr7;F`OL-BuydB6nGetIcYn?7WoIb74yO6-O41AUX&+dF@>s56a!Z+H%4|YOIwt;91^@sA00N!?m;r<VQwL;@Fd}*1;Q_L5qkw~}4X8Kw^<Y%yK=5A0uALs6^(lLR&pkG~r*Dg(1_vg>qSxjf7vtNoW6b6&dcVz-J$@eS+{?F)JD%KD=bAD)7#8hFB${QB9nB5yM7E<2<XD7b7=|%T8rNzxxyjt9$EHL2@<XW*>bTr`h)79ZsA;N^(Eo(_3uY2I$3v-fdGh?Sz+c?z|ENT85dj8<rSCDx93gRp)?*&?5wtRBnu%tkK<+Yh!B8lM{qzr|Lfd;hndyX9L9eRHfaSB647!~uy{E}!_$8F1T#&2zQ@4!7W+Q3GLN#@{+TH0jGEZ$T8|V2|@>8a4Ar!g1m2Jim&E)+MMki*KEdTjj6@w%uZJ9wIoAg-~4qQ*sh`Ml1UGSC|l_ce-P|y}tprkAXv$W51$jOB*nCK^z3{}{l|6zf+bWazS1VXaVD9b#Vo{wZI^Xkc{^puvCg~?=}Q7wvIe{!KEhFK{2BAI__!4y;GcrePs@o+pTz=p)XNg*_iNYc$_gJETx1%mZa2E*}~&zv->{{ih8U<Ng5boYLaA?D7TicM)9cvaAE4M%7o?fQ#bLImu_^%zBHi6)Hs5kg97%7$%Wo;t$y3%bMz$(!~0)fpLf_Ow-NU)NN3rO%uyYa*Ru4A4a~DpLYP)}&pngRU`DPjy6J<ZT^m-0o1^x;ASgoun039UYwBP-;V|1Bbj^)y{owKp7c3v@v{APzVYmNEXBb?SLB;A06Dc68e%Lvy+znO6VHdgG>nBh{WMw;2U=GzDQIUos^O4bSOzu?NW~{U#aL$RZ}|Nm_+h8RQ{+A40Ht-T(DRW;5DYCNT-`>2-Tt5xk0?NS>m39u`7xChK*Rkc!Vvv<L)3@r*$x@gJ~ietBU3geY4V;FcVS%m&Ys}B<V39G>vG|UM1;06ys1Wpn(Uq&61rD8buRKpZSrQR3qKC4f^QEZQ7gi_MXVlIq&T!8p><UI)|FeeQk^qK#8Vvlker)BdHxBCfI`Vag|U|ooW~*RmTGaUa&XM7Iij942&vLok3-%E1laD72UHa52<l>-0!J&YRZ{Ae9Kv9`5<%)UY}*zuhU)Z_2}5OU+Z#qoT^p~V&4=36(1_vNf4OU*DLfxh2*ggGB+=T5pyizYoRCfZfx>-inr?+-AAR0=24NL`~T;YU2SaC^yW%h_qJCuRf%a3(QSBz4Jjm^q9KGrf;l5=I|89+R!{M!c$5W22nMW+UM;C4YGzlbgmqz+SvZZE`djD$A?{L=RKh08S4baiXXM!JR$tHs8Jy7GOM<EZpF)+owK-M}L=K&cA}@^GWwE>a#kVj%NNnd(#3oUu4qg;M9~=Osj##?g5fR09+pZogyLN_pA%v3lgBl@(aCci9xs>|~tx+`&neCK62waCRu4`&rB~P1zcq#J;&Pg6@Ir8RaF5vV3s_OAo#)F>^^nL8nxnn%AC98TDcToowywEP4_qKq+1$=Ki8@g|7=(X3q?lFeZ!0|6yc19*#c6_lSAw<@TRlL;SOA;j6X}7y1)Qrn}&aR(NCaERUhTT~f(^VzS=MoH7@GDYA0NehZ0I~o!jYGpm0aaEfHwjAr^Dg(G<LxcIR%coEUVD~h*#?i1UoTfIjz*)QV3^HsbWFgf==a<iI(F-p<0<Ne(*{X|2FRxw`)5%Vgi}Q8O|qWDL4l!&A`s773d{D~x%i;&Wqm~-f)}$w%~cwtBh1pN4t3d;WsvN%NCrwG)mYb@sX^RP?G>aXT1GLVPxT%ajIm)D6R)YNM%qt&B`5wxrU-iIH3mXu&&p4sB4f+lnwX`Upb6C!<)PdInW-kqXP|`=C@0JW0gGk3%9xIdFJ4@6GP?s(oyYI-g9k`I{y8KQER!YT;8{SH3(Mz%Szf{-SJgp@VINH#k4C~m6Ma|%MEh}pVb}+Xpa_dB-6mAp9IGTjk+c`XijT#8xlObB8gONZFK*!Gpdm$Ix-Tr!>83XIAQ~%wuZH&G3!!zn=0F+%NWZP2u>n2rK+cm`E<O&&x^SwW&0<9=hEJKSPY?30LsXjH=ZzpiA8jE}E|nvYC`Tj(10#_^>8tp6NTBlJ&(DU9nVqy;SZwdhDAAO7aCR@DN~k1ym*ofugD?OP79<Zy<I#9H9uKn^5&HoIK?f3(n~0Z1&Y|)!GKSF*2RT520ze=HFc@eE0K>0q6_ch<D*1iw1>s@8_JE>vHce)#JaIIL)e71EHFT!0lRC#{o&nnCd6CC$PKA8`v>g9*WPK-(KVx|AD+s!8LGn*Yl0;z+NA>-mzWjB$?9pBbL@2(;>qS^znvr0+>E}m2%A^V7V(3UafR@Cs`^^o`c4Av6W#%(+aw<kuCrb`>O8+%s6K|pQ5g<A+B|0K*2e+dzh8;VT!eFz?tJF3?uUy{td`5Tv&5Qfjz^BTUr}&^agjYqOxZaGX!8i_u=^Ml$7T?f`dtZH)Zl?wXm9p>lcHd(D3w89o$1axP+~gZQB=YXKeN*4WfQi5+mVqoRI7B69EbuORhZ-1V#l5Y90HT?oA-Kq9x!J7+@gUC8On_UGi~s}ft)qfG*?zce%v(kvPLT-m*cmz<2HT(T5{68k=fNgW)pZ`OOED-WYPTEzX1_V??kq6X21Y1&Hvn5{?Jk3R4;R~-qG@Nw%(!y~zPjNC#I@3N;z|izaR^O47Don;p(lZ$G!?H|hF<Ph0+q%4odAIMzwVVzKh$pnlk~C$nF8UjAS(+{-bxU1r4fL}W2&c8(ex?HJ2(F0=XCO76~|EP!?sHCwoTYfh$lM$!B$(5*9n@aGgX5TUEq`iAU~W@!Nzgpm+YCL$gGh=g2ym*n(bWJZfeEZ*(hTJd<+&VIK<bx&sZMT@>F4UH=<3ES@39<uX)#i8Cz5mtD-`lrJg(vBybVkx-nQ{zA@gy<#96;A~PO6;$<3O#iq=cRu5uNUBI~DJ3OLq`4;5GL^<iws^>IeVSU3AP=iST=`he^lY}a{JE;I+apGLg=%g;`w0O5GV95u*Pi6v=?d)R4bMH%Ot1VbG<y&&eTxtdUG9mnzaUPd7_2R|<cO}n3z>fg)6k2b~pBWyFn!P=R|Ee@Sh)d6+zeqFn%x_`&A~=FzWPvhY*{0HbGLr)VdADbYGYh7whY>O16&#qyt`cmknt4tJHvQZiu<l<qrD|Mg#%DMW)^I{K#ZUM8AHWC~&0>Tij#xkr1KDp~h8?2ZX6(Pgk+R;O-7tHJ!w6}r1q0rs1Rh;IuDNTn*^S<Ce7$uYq9od*4m$SHR@)|Mn+Dvob#rgIuv!waZ9flshIKeUAPAo@j1J@ABUXqeK^&~I+*-Ba>Wi+3>+r*eJ*mSkOgT6S0UG%U81nP~?3(4kjdClI0^-)g3G{hDbXE_dWt82HFJLtd3h}(AjMqVQnZ(9#3zZ|Q?_^GKRuRdmBYZo5O-Bgkb8Aw~KCnjv5zyjJW_Yx42Ol;DrylF%nz(4l7XxkEnF*p1<_5P|PxYUKY)T8X2W|3;?lNmm!03PK?IDuPb{kh`T^dqyaovhwLp1TPez3wX4JsIr`Fw;QO3E!2LmjL!K9*pI5mtQ<&?B*B!v?Mi3t=I+wy(J}bZ2g|DIyD(wI2#HznL^a+AV-=0yS=<4mzv~M8V!jF#KUcjR57dUE#S)o3J-*16!ngxV8_|M)yLmk<D2<S^{xJLZc?OiS|PizdKZ}`7HP|#uLx#vVoY3sVOdy*k#yR`%60HhHPinyI(|#kC{B}9X|j%=$(b75DYbTeg{l`eobUN>%)6$`m9Rn8JfZZHll?(f2|1=uQys4>Q<2Z&v%(LV973#950I42*O8$uot5DPp|TRh`mj(?S*Hh=UzBxqXN7ni}!CYqyuZ@3+cu~^M$9cBN&1hYIJGuP&SRFENGyyU+_NPt#O+{K*Z<i7zN=TF;AOb_*X%aL%Ja5{?4y1i0c6sVwVMxruy4A7R0>?TM&zzSrAb4vnE3@(8c;8^)9$#w+z7`X16TOFkiAZi@^HUt}=|gWsC~(@D>%~c83f~=|%u8qSY|36%``0Hk60OK!wQtPa(EOkszWE!V<)7;s?F(;z4*1O~<C71S9T`KK;t$Ln(;-$P{p4zIzOSuGqe?dNLHz>8M<v(FZYIq?{f41rhHv7R2=_L7*kNx~^_(rB4r{YqnCxQhE`_+glb5L=TW14On$|sR}6$Vi())MV7qF*@)P5ACTy7VMUoo&@wYgX?0g>I1Qcsl@MquS8nDF1T(U%RGxX%+66_7cPNXBN~gM3z~s+>ivGi!CmB$CP*fKX!S>V88R)YDTF0~4z5Iws3{_@6ou?7)7y;2FoEF&H2#zY&zNzJ&Lo2Du+{zbuawk-^<98F_7I_!obYu-xEA58F*Kkcz@YH6twRj?i1gGB`s68Z1V>zEmxkEbHX^P7=0u8xfIeFx4H69@b_8~u;Jpq&slDd+G*bm(pQR1W`-|1C3OW$D@f&?F~)!KhLEJQ!AX=0}lo>V{<N9VdO0yk=>2Nmh%O6Al&2~c^xRpg8Z_1rbGCX1@a2xOr}@I-A$HUB6hZ%D@8&h}#Q<4c)2bjbj3M07GMOIZU%agqXBGy_x+L<4s_{4ALrF8NuN(<9kUPZ=U~(o<&FS!9PYWneoky=GT<$YGl}`nn|i2>)%0jO|?xMW72yXi~&XfkXvwj|D#YIU{lz2&9t1V=UADKA`m=hdEH9BNBRybVRDGPSDwsK4o<`h161EAbBiLpT;Uj%*Q2{RD@!0V_dR7tJvTn=ZO>01%@KG<;P(^DacUTpwkQqWem6*j=_yRtEUC%*_A+92NE$m6tOaAOVSu!QiDOBK>sxyD5@t{3d5m%K!VajCa%2SPEog=5zx&VtG%;rCP7VRrmx`*y>CbkZ%3sYg^<;RtHRu_A9o>4NZez^tzgo-=bKf15Fk<llM}mbEd_rNMU^DVF!S+<$6|#0LJ0RIZ`|+a-gcZ0j7Hm$J-;KpLq1<6$)Ti6;1ul&S2x$(6)>6_K}Y%I#ClEi%E=1(0O^<JjU_!>b%S-1qDNM=wuayZPV5JK5m>^YG*NSmD*|`-qYzAOD*0@!G4DDOxACohOs~~c&1NT=%8+=XGQ6wi=xjaW?wL|n3^o!M5<POFqNy5u2+39{5#V<326<G%A?jhHv*Fl@@-p=THG0i0TSjF%y!~`j&Pd|ELm|_r^~WVloXSE<WWN@hK{3rB_;VYuzJY?Y8w?&4G{ZA@?jvaPYItxj%7>iWv2i$jp(O9bG=yv+A3oiC|8ct_X{bm)hEtwRT82bToRW&qX#<;BhKQjUMn8a%jP?30d29H$kmPtcQ=(H!W(zbM*U9|p@mI)B#XwHaI_Zxo#~<LBcat>#k$?{stf~m`Zpxi|83|oh9q|BwrG$*h4Uhp(*f0g9ToX!QaN)n({)4{*-czqnBBY)8=SYW83S5-P3ZF#eB_?a(mO}$@uF&2qe21fs4f2k)3N`dUtfm?4cU-0v4kPo?%S}|Z9+5JqJpRAT%z6%*t^ga9y(3dmR`^G#hu4czN?TY#3X-56A1~b#f`rrfial_2;FGs$efe-O@U9thVK`NZl>f)g)alwd&<77eF2r@*3w?f}ur?0YtH<`#;T<xB!dn0}<c0ZXz_Y%*n7}cR0ziZ3Af53QqCp&F>Gac*=yhGX-0pVzoaCi}aVcA2)M;DLp~|MY-5672B<pdRk!$kI4b*lVN&*8|y8skLhQ7xCg%bb_4>jN;H5yr`$XF?vx)Gj@DLO>~$qx&>YKEPkEg~|Z?>^m=DoPAhE5ZPc=IKmcfgHgSvNw|mkmWDw^n|5S#!MK6Z1rJT2um;3nzjE_X%5{OkB8nxhmfeDjmK(Nsg@>mz9#MEPW7T2g*-+Uf_v*ufi!bcuJS##RLVNNjc&&reXhb3LPfP>$O?ALn^Q&y1_y;-mwjGY<aOS=mDo#Ba7F=v+N}#?aSQyu8(*fNi9A%oJQ284Ye!REfq2NEBK)P-$GjMcgp<P4wT9lo$RUdh7|?QaL8PH#<(fp-q?%d-AgR0>*_y4Pz;bW$xKBw)_VIv5;Zrb-kbQoY>=R(D-H~C|OaS_iIGs_sccXImuSXjn#)+w(jlF3G5r^OX64CFwzSy^j@?)#M>pzrL{*268i%Rwj%n{E+Lk$kCD+H-2vk`y1op6F0@)VUpQf9nIUNh%@V-aAP&7y*nHfxtNJ8C?{fX_$0#=Q}E*>_GlsCK}buF{oj!Uz;eNj0BScQpru8107RKmufoC}UGjv!ieb>bD4^(R|#b0|JY~?GL`+=0`Fx#0$M($?mg6K(H+<<UfoeU?PAmBs7La-~DDy+%l+Nr9&`1;VLsnKD0Dl=)9!9HJ3EnO$g{44C}D@e)KZ=8O<Td+D<6p;&V$3Ra-YE#6`JrL7Uy_KUMGBcK7kdW<{t!P@@{h<03p-k=j`dQ#Pbjo#Sh+7`pJB;_sOIF@4R8I?Q;4Y}aE%j;T|8i=6{G2vLep($={=5#7D0)`hG^ssCB~7xC;LXqw`q36m9(4tWfsdUA$B^@ax0@D~#O*m5*7&{CLkJA*XRQI_=+Dp7->=lv&A&e?mw0y`=X9btKfSdSN)HOS>?|Ev9%9G}9g1Pk*DXe_2iNiuC%*@{>eGvPVP{A1;cmDlBw9@c>a^e7vzr@hjc5D?OPqL{A__K&^nHNE{T2P)AHd_9Xc*O9CN5e;@Rg-Gjp#BP8}Qa5jRJR>TQ#!iG`lB-KIXH$+AWeEtTOYFZ4ppSBV@}9v)mrK|Le*<K9u$t{C1_3L#;r07Jq^w_#c>F8;ogMR_Lb|ae6&t$%JNx+fv|IFzm+xFxqb7^X`yQvOePULNp(m(VfgX8$Rs)1cE1pG%!k;+QkMOox$}(#l2c>n#!XX2A|2<%#$_3W3bsXv{4d`ZhWPxV~&?GZaNCw7xcl$7uS@k)wtoY$CPaDY;6n*@o83LOLR1~dj18Gym4^bqDFYN`XTTdsr?|F?dEZ4!n41cf^?)}msY#Jd^4v-tWQq6sGrYM9sYQbwr-L?K7L^1*bbHBZaSy}7zyWcFqlbMF<XKIJG{?mx9BG+hd>|>q$bT8!wtNKormz0WpfVW=itCfhrmJ#WN>KSE}M!)3a(&b2(tp8SYDcud(^*~%yc4M>63nIk4keheLl6$y16Qyr5ZPapa#10?LBbzR<c<?nz6ksWzH+b8;5;5Zmu?WxR@Wrr744%dtzGi*fP7Kp#O~d`IQx75m=*8_M{d9XmA7g05fV;eRzBCcTW#nhcI)!nx&M@eh?#O3#j1T4Dg1u2>sv|*+_3K&ckS#h~IcY4NjC0r1rgbua`=g+A<#Gnzi07E(VsS>GbF09Ihpu`EpdjQjwc4a->9Pn))UmYK;iGL%sMt(f+#SDOhcyj1c1!GWkTP`RM`TYK0C<f;DGaWya*$?CKmL@8`?Ux01yaFbqC6^2s30+iDf#4JXB4ub+Z5!D<ZfeUa%xHa4El#^Md&?JYmajqi``NU$ST%YX|2E6O~3!88BsIS?3&EtkElCPA>2f^icCJyK=aZG%*a*OZ;zwJ6d{|oZgSud_~yCgsJcxa1`}|@Ei@Z>7gM4JVu)N%?Z7IsI+~|;e|e^!`CnAFV$Ca6ITA<Pk`A&r9%~{JMI$rU=x05m4`u>nG}jyOm<OXHVv{G-+rin!j3+uYO_BFL%9(8$X1#~eFxqPP7cs!eqrKFUDr2Uc$G^_5?fN+xVXF8NhdWEd=8q#PLS#$;k@aPjpJbzOhfmNR%xtwlHqOT@^jEg_V^eB^5q<2S3xr9abomCyqB5YwH2A1ZM-gP5ZfBGrJueSBY#t8kF$1v~$nneJto$3F(s@=FdXE!oR3pbM*RLp*B0*uc%@<g{g3Xau)T3dSBf^t)g%GDVrn29fLT?aSLhGu$1n+8!JjK4F4)oX{=<x%Kc1-t19sZfVHq~q2(wuccIbQt)319zPL@9w(lO7;vu^fGy9j_A(l94?j$ix&Bw=Tl#R0MW#y&5OW?pD#1Kd`}R<>KRtF{%eLalzo903yJrTVgYB22dqTmW<dmyYx%zPA5zBsFWSi#G{@NivvE+GqUFLwi3!UuyYcUb^)ods!^tqyuaWF&=CFwu_$wDEYLbZqndh}Y`>HjEKSQhT1n$1-G<+TI#%7_%bBmt0&}tS>jqV#{cKNTg;uUYOt78~f#Cbp;~qx}&agQAtkm3c4LX&KVR@MvkS14Y!GyXQZEG6qQU)oi(4r<Nu*8@I6&iRdP)H7Yf2f2!e-o+ElW0^;iheE*tyeIF=v2qj<RgE^!Z#cl>FNP%j7(bL;8YJhFGOXtJuIyTCss5x9ggfqKIJ3gpfi~M^)dZ;23<dP$44K$ciPd~2#79OyF=ZgkIx!HZ0$!Yw-oSc8nR<3mU<Mkb|f{$N+&CF*r4er|AJ8ZLei^N&NK=jafl#*t}n$T*(H8ZYH{pEZj_Y0erI?NnJEyvAI}`$3E#znmZ;km;T1W6&N(L!#tfpL2fUP&odvg#p>|wwI{_9DV4ULB=;yf%u6DVtBNW_I!p%&~L(i|lmXmoG1-gsut`j&Rn$`TvHGEH`9}2iYotEu(|J7u>OA;gDC~_B@oq?}6MZCg*9)JsJzs)h&SxFVuzd@v&A8IZ=rBi0fEWnzi@WRD^DQ%ouK&}gDR&1`O@Z^EJ^PnHfAh`ve24M04=D)j}$u$@^l^KIz9Xh?19)TP;(4#SCSqPiI;yvcLD=5WstIMRiUy_aYVm>4<>t04?5e$N%8eXLP50`?rlD{}HjV>of-|~-;QbS(1Q6d)?#<AkTl0WV)U$F|}wUx(=B>@3^Yk`ZyIy3Ca1DLaTMZN6=Iu2X&8^by3kd(-LY(%;U8ZkK{T?~dMS!5fUHkMKfQ(DqQ6&`*`TJJJHbb#3|nQ}SX?0y9Zq7~);T2xXf$MA8pp#npdOReG+G<H##hZ9yR(2+KoGeepXR9Z#H!Lq2W#F?%k&ZUMMmAUHCKHF;hCI~p4<P&%TFKdVfJdXL_Cm1N&#bl~J{H(aS&=1tQFO6~_p3xKTu$f9kWC@!XC&hH7El@4_YQH20oA-d5N^Gqe@l|5!gm%1%$^G{7yf_g|OoC^?b9U%-lB0Vk=}@9?>lSZlUqL7Tz;>M-6%Q(%nB+A9Wie*VA8hh17zOY45(cr=wR{r8X?p)4Lz98n1b$=zzH%4%<NPS2y6`(8s0@Nc6^o&hU5;jZ5iDcYQPMN;Oi2wc1Q)_Ly7t)AaHdGPc4zGDJp(Jwxjgcfp*G;7*Rif*epqiw0GgJxM+;?LZICP+X^7ZQ(X9>JZA7|ohti0nF+4lkHdX;&^iaj})V+94B_`UrZU=oG<>Mr;d{@c;&Cu-$_Mc@}`;upBeg%QjXa`yd$#L^4V%-2mVv+AU`an;-j7KXE|5aff2ULs;Ec$wWYu>()GoReukOv%b18z1&{6d}CAg0AWn=z8E5f2*-9?*|SBOh4ABq?w4_zklm{rD$-IzV!fDTO&*U><;J4EpXzxg|3!L79jlil^2M_5zJ=R)Kty5F&9gS=CSxS$}$uDYRvOY%{b5{G@C%e?Ig%>5q(2l_EaSf7e@30xcX)IX!}EtOQ%8TfO}Mj=b1~(XzhyV++~;0>+bI8))T@ozDRr3(ucHa(++*?d;<ynEpq=CKnfWd|gy2Y1X5sZQ=e*f`Lw;mIkoBH{RfJQAlP66;Y#+yzYPAOT?$)w2;|7=YO~R5Ta)D`CiEHK3v0rV{znwAAhmqcH}+Y53bF%k&xDs4{?Cfwxf$MCe5_6>|v*;Fl*Mi-PhGZlG~D<M;|1)ReVS|{_EN&!v4K!ycFUc0c$c%zW@0=?!J(@TR(~XFwh1%+=Yes*+AkmS%x5(IqOYZJ0cqCrax%H9l?qz>8Wp45EcnYO53-mg(mGc0E0MdbA}Pe#oYG(cqDEjH^*R(Bmm!#ESC$IyCW{z>}wP!!6CV$wigaGy?Ze1(4YVWPH)0ylPS_VZhF&pCsTZu7~tizZ88Zjta?wyBK1iy7d;4&LVcOrq=sZK7GtYNU=GtFeE8x2+QV*YE=-e@IGFG-L2K^bkl7le5V2)KF*<%3G~T^YTSiz6j2fOF0Yd;9??xS9{4@4B2Uj|-l>8alRi(L6gGY&nC?hlmlT}<NP9$GKgwnqd_*5e+Q&G*HYv@)~xNor}8&qKYhMn9cNVFt$i?#GDu~vz2Xsy$bHP0Q368Z})iR0AyH8f|?hIb-#s6m2J(CfMVP6sJg`yYD=gN5p3(+%k?IUuru)jrZ(Yf`sO?94IvI#Orbn@K`M$cm?A3f}NGUc1FgB2Wm9Dw;5k2|B?@@MH$IvI%i?5{hrtb3UO%C(X-?KTBNzOIsn4fhkNRj|D8Poj`<L&APB?5s-X)DE9NxhY)dL!_D2VUxmB2Qt$~J%OegXPojyLT)IUqibTr`8$*w4;Bw=xQeUZOZEhHxZ4v^)*4?56#uPSv_`78&rn@djo%3A|B1@i%X`)9QYkiVc(|rft-QW^-V8sS`Pe~yuGbAc?s`*z&cBuipVq%n<Sdo`o@TGQDX!KAByc-pU;k*SOIn^Er2O{o(6F_u_YSFfm30j{fkma*3BI&TRwC2u*`clGB9FOuh3b7*{ZV4OQJ1LFa%rKNPXp)hL7~V6Dc+0{dl;}*dvGuEH`r}6O<c{WHN?}g7dS~Uc>Y>%7xiK{<!+)_K%~-ttH;+9y`PN<yZJb`{6f1$9<8~`w_+$dM72gfA$BG37ey|<}LW)A~b3-~Cw2;?jN8<Zfyb~)%&x9(;K)5Iw_1{+nELrBNzpy?FjiUv7Fh{l#)xFPRW!j#jq~SmP<mWds#HEDpYjOzrF!$2r4!0^2$m`P3tB~u%neE3JW3SdYIdN-mx!&fI8?Y116`oaRLM5mvK<qVUHhZ&?N-G3MmJ6VV?wP}*#%<2N*Y7xVW1o621Tdi9FbHxiPf%ETNead+k)*P#^(q1;>J91tLGjb^!T%1zIJ0-Px!E-t_c%#M4yHBO7q0Z&M5}B}(0YAoRos)5%s)J1`zH8l`ZKfjhz661awI;eI72JpRNhg=3Br3eT^&}@=<(1-Lw1Y1qX%aq=S;xV!Of_8>3k}I){u_h@K37PG^h_;GzS^?u;g$W$^$)&LbyTpXehZ`0giFW#E9?Av6Uyajuo-|*7^^UlanWo2_$6IRy6{}@Fe*l^Po)N8l(JS5@4er(beuit|BP%HVu>n`?||R<r3R({>X|`q%X%;JNI8AK_oW;#9j^6q0p1`ocYYVUrEBRZ9sA4QcFKGg9FAPBBR`MHH^r+(XDocZ_yA*3H5%I2`gkWN^>1*?_e?bi1e*h_o|3LD&n$Tp8?vX9xY7sxDneBh=z>(#)e417ddLD*W(48D1x<Ey%c|L!Y8*y7`JTyzuk;PiUSp@?pGL<A?v_z_+i1Q*zD$-z>Z`HGb1wSi;Bc;+}0hwt3DL2m{t@rNa-M`0xDNsqZkUt6j0VzK$Gy$Mu57Y(?5#B$z7XXbyX%@t%)=WyavRJP3*g&Q=?@=ym0rt+g^6HJ#(Hyc=N4xFOBAIYdrOsg0nm{=>r_njhmn+Kj#^H2;q+Bys@*$!jo43Uxk^yu)4yNrLa`@*nNbs$jSlfHJ2ca*t_9&x8N{<GN|Ro`~r(s<Ypp0(7zfQ5e$V}nPe*SafCoirfGQN^)5WlYX4ZBY#&PSLn>rgf`tNUn@v7htrwKcjACfwai)@-2m5QxylMP>2^bs8Z!y6fk>4ydLRDy-?G~i0;vcAXl9b<SvGAAr=9JyZsY3AYTffy6n6G#M@IHL%jn$zRC$9nfp$UiG*{jPSq%&noLCA$lVCu*o$)0DtKrM1w%V)_!<+}o2X=h~f=HppCdxh_G<s3s7;6~%TrVntEB_+GZ5=3MLkqi@&<mBWQOsKWR*uEgbE}2qiGIc7D9378OC;WZ$zDX-~2gYCt&wk(@1YWRecHNP{PcH<LsJDQd{!~(4xKo5hDv4puWt_a~DifvbVK0oDM6!cOgH1X%(lj}!<Mhf3VHEH!^jNEf>%Rq7sJGSS%>?yxjn$JyQJeTY6GWP@0^Xsge)eZW)7=$<-01Q-;g}&wz9(Tz`RyG_YqPn2^hHCb3GZ8Ljp5PPT_24i%=&3+N2lTNLQJpS!^Jv}MHBOMA!>P&FK&4svDJC5t84;H8igroAaWtz<VKC$dA(}Jy7e;vlMR;rvgX;1@4`uHKx{wRf!!adeDRpYzgs7Msv|3Qxjw%u4)J#4mLqX1gYfC33H4;#EjYzmt-}3;sA4xyFC5D;<ng%R-iQU5uQm~-LPe_&*Mw>HpC=A$U$zt8odZ>K5O+bCj-C@I*vGbKNIo-YKesR(PcQ+OyR-D(U^!|kmwQF#G$h>Ts;G34W`o?w#{c0LmNtqvDRrYF2~F$u2H9xZk&Tp8m^x!Cll{OSxEQ2U4XyaH6A+!pJ>-A!k}DS?2j=I7P{~R1`h5qqywU(wqFORFx{{@s4U(80wu*%GFA@OxSXLd+gFsp&+X4k7*Pn}A>(@I?mGe=f)ksi_KaO>^v{A7-fGX;x7BmFKunE||Ior=^^|}+B$8*Y{o@NB9vFLFM(!NXO36a_}m3PKtbi(EK0;_umpw_;A&>4}|rfI6%g(HSiQqW{8C<R*{7ynTV)=+A>N$pKPkAF0d>kpcJpMWN3Oq|5nt+$e#bi&MA(lTW(BayPu4@wf~yUT{Lwh@4&AJA$p?E-d{YP*ALqq+XAiXPV{k7nU!BkF7PMZ%pXV8Ll`Gqnv%FIzp@(?r|O37ehRZh*GRB#^<F!}ERNMnpXflTbmKmn2V`2vlI`#uqBcpCAJ&Xb-f+Zj7foPbbyM7YR{7^9&x^#z8yPI1>XUP^?HfuPK-ILztedK=lMU!2?Nc8^ilq2tI=V%&<1>D8K^d9O3|;x*D}oaA|QPyNOhx_V-Y3`LPt>RT>IuZ1H7tGaN^{-YS;#T7WiS#&AZuO11YS0zi@h7O>K>+i64HuMSRbM2deY0TVXZy5Yuqh;yp2>{c1{Qdhw=)%{^$W$?;-l+J8_yNq-%jC;xa*i`u+3yv44@m9>vDoiqpDBoVP^ocO#{S7pCt0mnYZL@7;<^F(F!ZiF!(zg4{W{v^sD&93$1qK0IccVj9`<0XJYd}cO5DUOz)8zbR5q56IuP`p!^H^wJb&0q^@U6C60{>GWqny|^ux`al0}741s@SWx<(B`%Fweax3lrKZUWlo7Oh8ZY9`Q74W+9E|JB$?Uo=${_&NJsxTPjBG_4;k{6CXa(IZ|ziyl5_NjZ?A)VoQ{6v0Zt)$1qq>_>CCqRW77=r>$m|a~SOH-QTw)$Ki9|G`G!wr43{2V<{pF{Xp~@mb~wO_=W5399(9lXVRZ&^E7+IeQMTTwgKK*S^l}xt6K1~ho9y4R~d;$t-~a#P#BPCKwxUL4J}XApOzJTbkP^r!=G@}B}IE@fVa-XMtHX_tD#<_d9`6nX-Ny89n$pB2DD72;k~=|EO4UAJ*3<+NpJ2Q+UB9mSCeN#l{)X1?0B%sW@wJmsfX+Gc%~r2*F(weS01l%z44qDi*THerW@xAV?$!YFU+3^hjfbHGT^?0yXTg^_zWUE4|5^!!r(k*TCxjL3bL~YBOxn#k(&V+pkA^?cRP%M%vkRAqZVLp6IspeTQKSzsam7?o{fprG8z2(lvoqOim@b*u97!|(nZN~0@x<4LI4AUaSw?cf4}X|^TY6ep1r0h$!=t4ox?rj${6S3X>3v86AY`XFPSzzTbU%ZzvX7oyszQs$#+?v5T0;m($W_BhZv3~`K;Cu8c5y4irNtqtr7TZrc>3e-&&W<I??g4SMJf14j9{*hFV%)o{|;GdCZ=s@0^x&qPSfSvpPp}))q$`cCn#K)wM=rgRhgDdt%l${#c_g0SMC1G!sAz*gZu<ZH5S~L(yAitPylJmgCT&L(%W?vlgn(V^MtBGTr6bM5{IIShP~<=<Q~H{HVXp@N#qFKJ|5c+r<}#qiRUzr>dGAGiffCJ5Yp7)kzXS_Ou`Cb-&z93n(;6uQd)V#*#fV<D+DO%O$=zYRdUU0vgw(&{*{z6Fvym?k}T_SppuKA6}_(2~|Syr9S@WE4K#U?;vD~{SnP<oZ^dFisV>I@sO#FqWV4mDJoKBLLOOZc$I6~lxzpVo^MQZ7X<0+i0-Jk^K39c?=O`~aGD*gG@|*ph@?a#)3AtXgD}zEVv+>G*B+^t1IrR)IR`7MVR2aU)kBh%*<Z0}?NIPig%kWxh=dyYHwj9wCYHhh-Ul^15?+)_GKy@h8s?c(xuuuZ*QwEH1U<-K+U89UZTy}G8ULUqZdIxYc3HU1q*u7jx)m@yLyo2SjBLaeHvH}Je4hnWT#}$+;v>js_Y;n3_wAi`WR>vILo!+#G{|N;l5C)iETQ>9!AH;_d!%$r@f6afETW_a=&Z=$Wj<Tl1mR9TSz=jAY|W0HKus8U%HWhs#>7s04iI6ad79s<*?}8eX}qwN@wm>n`ywJt9K|g3Bm0AjP>l>dM>J&z7b;PY<#`7DY!OVMa5rig@e(p()-CPCG(mI;DDb4|fDm@nPE{7oXL>?}cnCB+Wtd{E`lTKQw^7fZ8sU32^4|(p5T{7Eki9iHOtbc`0iI$cS(pbgF(Th*oT{V|Y2+zpVOl_6-2&vX8B9MppfGbdrBSx{V>;o|FDxNk1X2;fxUbG34!J&&IZcWqiCK|*YMo86FBBjbhe@?BAc{Q<HDrDrk6-*vDnk@kF|8)!i^Sx4<~pEDY=*sqmmvOVNy*-c9=3&)WUIF0gACvt>ovZ)62PpLY3ODhJLSdI^{{w0S<u1gA4x1>8l@TgPGJQCCAnP3E~#rRK01d6Q*3~yh#V2e5WnZF%ZpsxL1`RGay0af)m=P{l@YUL=byvCGVeZiKd2c$00ADzA#)%gdK{ohUl;5D-zw_gGw=GP%!go~TmL+@9II>T24<M&!_-Kv2$}k`ErSrl=!dU+kE6FulTW{i5<U`wymQ|CE@|0U`XjB0zL#Rl*y+T@-_?`_hu!lWT;Qp>2LIw*7J!aOsu0}n6teUk38yNSaLQ5qU~BGT;9_nLpqx}vIJaUfX-Sy(7y7k<?N#PBI3?-@o7StpN)f^&f9iCqbIi^IkCUsK44&bFC8(a(UxUH054p=;irk$d9`mmSQ;K2sP`LtZ>$d3RkHVr$=rBOe2^ChIgixH5t>Vg{eDoY8L#<1vZZ^d|)yFU=W*Fd{w??T+ySUZle@8SgaCYairhrhXQa706#sZRZC07JS5cOl}>fU(50pbMDIJARjmv@H9|C|L3;{D%+M9t*1g}~y!RERaiGj;qb84~79Gn8|iS{<0ol(FW~lDF!I(?d&t<bOM^8+$nDk3XMfq-74s;6CMNk0NP7;29{b)?d!(A~s^wtE^&q^4?C4FA0JA=;GdolS?;Zopc3<-Uc`{$;*~j_qzN3iKz)&p$E%!F@__t0#vp;v)^f)a4ZY@_<WfZIchUukTz*B3*>DhtbhX$L~C~O!@T<de&w<qels>9ihooL5ixZ<CBW)dmo&hQU1H0;{`LULKtBnxg<T^+QW>=@h*9!S->&bFJ`QBpSuJng7DQf_wk%3S9CLH2kG~bmTVx$bshGM4)wL6bhnfSs&c4Au-eAHFGTON$7~|3Xeik$!yt4+I(U-lt7MFp10J$#`6J)pqW}G7#dGmxEonyi_KZtgb;PIuX3x}%>nL<QY|2^z!ntIR&m<l!BRAJKDN#4cEi<gM3!x&8nt6Vdih*W#{sQ($+S`udqIt8$CvE%7Cbd+7{kj}}pLBdxk5);WVqpOx55nzgFu9zL$d!3YqiU5Ap!V}e#%2Kf*Ax0DB)u>Zgk;0RX812~@vRzi5w4_z)o>)joJ+;7EWFwY@fzE}<RxQj#JKaV1MaKXmo-_qt4WA2A0}+_dp_{S*VE7;)asX~=DLr^jDmkGUGD*n11pUb%nGMupKWO&aEGfIcg*AQ&;?fLiC<dA3@d4xa866z@F?u<XLDv~@w@F4CER^3y0nZhk276zSGLlkWU&r2H5tRNCC)EWwJiWq@0_H#^WhLWH711wBDYLp>9{%B0u?HZu!mA4gn7fDbJ|Bx<MkRodoDXZ=(*E3=6kLuqx?vk5K}d`^V_q#7NL<#4&dnwa7hovHe^Z&jjry%xaGG)l{a3dtoyao=sDWniF`@B=ekt2i%wGEQS|5A-><B{`6axDhve!p!KT3`Y&2ho=hD8<j6drxKve?t+{>BO8YjWoxmA%YMkE&J4W-n8clUP%4Z`32%vbR{`hq=#I#08FU&hUY%Mw%KcTXZh|7xk|d?OeD_8l*ht0J)K*j}={i79*6}q?p9PCbdkP^|XPya5EL*u5a5f0g*i}(;(?;qx}nQ=&3@MfQQ!T34tDO#diSt7~MyTZ;y`rHg<3#Nf3ucS`3Igijn>eJF(A4kEv(*g!INCO`%#Ii$2ru8^CA?c&bAC9Rdb=1yTzCTLscCN|dn!HSg^=#6B^n$zhLFgxe5b^h*n^QUz~dZUQudscYL3-ta8^lC|Q$b#?rxLL-6k3D;e)z4Qd^XRb~^7Y)`@l&4?W9tWzEmC}^(oo}qkN}f#zu1rjK?!Gc}U;^^Ib*D*s?=IW;qC?;ILu5*k5qp44EI`0oGYjGefED{T{SV#x#X(u`8eeFf-2+LHAY{||knMYSj25k5(@1q0{w(V~H7`uf+qlTsA5mCE_y_Jo@vM<M#s}scU<m|vnhG}Jp?j-Gk+G?`V&f&6>CQQ;;ba-y$`i$AB;S`9`~qU4|I!EEIHYw^@X*q50G;7_7pMaF8NP@Q@z!Gix1<yI7oeZu$e)*dz%r=9rKD8#sH0oLydEteKVWzmHlaI6@+xE~vRELjjx7ZWRGJJ8OT38>J_<L<2khEldERwwI4hkKfr4JO{YZ{C%hV5Kyy?oGP#<d5Q;PV|;RnNVcn;0vQ3?<tB%(@1AUEV0>2bBdi>kU3Z$Zjq;bLuvGDhq%D(a*wyr+J%J1lyIF1%V(7G|31&s6C1v;V5-dK{8Y;z|ZlPj}fpa>{@aM2l^iQ#&Ltd3wtHcxyN(LRNF{v%QSx82uvROE!cG+zB_Ya>qu!gmeQ%k1Sg1+sD}cBF~IDTzXtS_<z6A`tz!ikozn0D_XapAt(sJjLFQW>U!|x%)8HlmT_#h4ACm6LbQ-;Ch3D<u203NGFc3t5|a6Hi>xB7+7!KvM$`odNpdMzIF?m!>d*NA;B*e5=wz}3-Xs8PGH3omLb1U2*<t$<-sLRH37IvOCbI6D2Sd9suxRm&ER}eTQOYU_JbqMfNzLU2dB9f0#nj~@ouG_4p?rhrB#P&ca9fBw3sp!NrA+>N1R85#Mu{~Tpu>D!b_fTJ26A5~*u*FdVWBaRhL39t0ir3)$p}6y2uUS)(n^hM)ATl3P3&_`saWBI;TRt==4K53c&eh?($$}U4pkCoBqo2-XPU7jZ^)Y8K?Q~LhI+o+6z_(*FKV6Vb4(4(YDTh_X<b^yBjekkk|sl*(U(Q!0k`I;#2%qrS&}@h*oD|!|MiQWT+nkmgBzwgXhZ$M=I=gi<B*yqhYt+*iGF&(ZySMtluJ*KaLU|T172~JhbGx(002mdg#gT;P`G|(G&s6BA_!fr0Jyb0>98cvbwlE3Cg?%I!1}^OAbVrJDl^d(P%(`y1h6kYfY+^dxq9^uj!(ss>i=+B%(<h`p$k&0)pTGPB5dHA`hO6<Q3*yE3B=a=c~$&gN8eM8Kj**170)#GXJkqbRBA3JN}0sX6;o$Sd`!gC!o)W8=tCC-3&t`;HbMkeoQ`GGC72-WeyWC#as22I9ulitXUsQyyU>R3yXQXygU(4*_mJ*?iNLh>1O|{pwjl&Yntx$I@4ohziZ*C-dTH3vW*CU;wQ+cW<^Vb3mSC$R*A&Vr)xG)WQ`l>f^~N<#Wjw;!V5`5_B`Z#amI_2P?s`9x7#x{PGh7_#L#`|ke_$|f-dSDWQwCQn$ela_OUWsp@eBbNj62TV4S9#?3U^u(VyeY_YcRpQ$5%p$nS6=mK{j^Td;xqv07$t^a?Q!psDr9dAQPYqQAwV%J12G-p{7VMIx^sePNWGpVBizFjQ=UNAOxsQ6g_@K+$);eR3-g=2oQvtJkvTS?%V7RLA*y8+eR<G!d4Lb>;cn_Jis05&yqlFRzJ2}d)FjEK#ehAAe5h`%B$s1|7<fg+2S=oB{h6&eo__Cijm*SjQhj!sPHV*nS8c4nX~atn7<js?sB`Jl(t_K*WLqs$>HtWx$q$Q!~eLCp|Z?cbJ!$+pIMB$o1%0bX5RsQ2>f2N%Z-McE+N(elSDX7P`{*7EjbU>bfKPJzo&OYldZ#pL$|k*&vfN-z5G}kvhcBSwE^lLPQNC>8b>H#<(r5mO41PFz(YPm0bLleUI0WlXM{G*$B?|S^w{p?cr}^I#NNQ*Fs^Kn9Ar$_7Kb9AF>=6MSl0I3YhI{5SE5M6HiM>=lQ7fc&{OV@=u)v=e6CL@X4jP+l8GISW)9}JpP{o9LXD7EwDvD(y?!-A2Tx}Vd!B+F76s!+<scQs;E|{$r6So#MYRx7rMSv9dmIbOo=V5MaH3^qp)wCvlB{lxRwubriR{J}$-@ELkUVfcWzlrW*H(2zzlIaVyMc=ak1!I(b&euObmk9ad1l!NF)0Y%5Aw1N$!5<jgVRRknH~Q<nTS0YlgUVH$Y+tdNHo?mbj7dT#L`PNg(|>aHiQ)l3X~@hv12qAV<(<}-^Bf5n}z&PEx@;P6yvb1a$z0nb7-R}+5PfydhitxOfidV88Mpt>DnGjr#K{y_#M5Cf{Y<TycYM9jlmvGd97L>Q{=zRFIk3a2=PYJ4uca33f$Bh!yivYjx$JkPHPNunCXzl%J)P(1Ji3CD~KdWM-+70BLOnt<Rh~f(Y;IUuA6@Aazc@81yzM8HPW*SAjgV|Ah_ooNS-Enlq3k@Ydl2oo*FD@K)_QtNsJK;;|k)=DBZu$A-n)yI9}IOAvrU~rw!LN&11%}CjtKzO|C+k*Ch|N!wiJGELM_9u$-`DK3LdbJhpq<hPn-OCQi|mJ(2-2Oq(o%7goYFC3Z-WDAVT**54@w?1nUI=|x|?+_b)a1Fy>^UJQLI%iaEgGO3MV_Thuz>za#@mfU6A(`y>jeU{6)f7(DZqWkE;aiV$sh2%-Na@Mr%I`5%kk0$le(N+0<Frr*ze$#YyG$2yzh*9)R$xEN^r<P@e55+iQNVMOM!>|agg~;7;vpviq*C-;wl1D^8%QS5vujDx#*HYpGx}C*@yUWn6>)T704Ohi-C_KzR5CmEv1u}rCRU5a6$ah~%;uQvxuX7q!F(n@d9hF<TitdayT%ysgOnz?(i0bvq#nYi)4a<pW(aHiX=R)@UC(msm$pA8uuE1<L6!FH41{v3G0?8)!x;(a~Ih+)ihxP08z`D({Tb3#EfPPN8_1DOJ8pz;8SW=Osqz19+W&D>*+^N`Ao4*6T3k~%i$k>2j?=O<5NK%ZM>E)uMeQQ3CeVhkAtVld8#TJ7Q!u56tF#qMBY^t(NH|~vetDIi4*^Xjj{Gyp5%lN5X)MR}ABwfVBeyS97Xc4!GMGl_R4YSWmtQkb}C_T}MA91LdZNB&>eJnldfC|InD+2fV#VM1qJlLqjzVE`>2gtnj>Ogd)iii<9h#2#jNd4_?#cUqN?1{NN;4@ltSG#FUM(PcF{t-d26{1-pGGin#eWKjf3)hhdE`2Ka$-!u3mzbqqP=7}{Cr)ad9&iysVyi%Z)x&#&-2}_B!Z}U4H7V=y?Hw^C7n7ala?ot!AG#zkNpJYH1|8Q#XA^)+-bP{ISa{uFq5Rb~!h}m;pbnS&N;?rphBZ}SqSJ{DJo!jz>ST#_?>oLII6T3@{K0c(;zB~58alZ?v@2I2YLD|5w={(`&52GZzUAc=hlN_S4mMQC?$`k2#J2<**a|F3E!&$EV6^3r;uAs`dbw5};tZ4gM><pSs~|zfkh54#UI6_57D#uA6*Gb<NzgL5uQRQ>+`Q2!{QO(quh;BXTCQ@hm)f)5DK)1v-&U3Q>mMACVf`y)RlK=i?p{{yUhqf(9g+veC?$9p0gjZ9v^v1?-*3Do6eb9^$382rvri@oA=%v6Bmd8oX!@O2@6Vecm_}9!O3Lz>ei7X>cjmZil87b=A=>NX9YHFRBySa-D(yFkgC+?75sn%Cv{yiysPHK`1js(oM`CbL5mOWcgH;J*iq5Q&e>LPauw0H{lr<lZ0~sY}=DO;#KG{ZXh(LMGPsAu%CZs}RlUWx?p`;XHo`MOleR3xH3_k7uP)Yvh%?VnGom}reGI3<3SdAe>`kLwB6Dnx|XF-B>i>i{IO~eYvD>bNGEXx}UnKo`B2nf+jg{b3LYLCrl=AHR?KvGHCZ){4uh-qnd`C*M5_IY}pnYz%bx2QSeo+lOkdaKlBOh)dIxeVDB*HVm{%f4(4dAaXhr$xs^^o8_-52uR`fDSm!(hUTxcvAo=U1W+~cDL^Rd;FpfF29F8w&l=9Nfnq#6hn>ml$HoWL;sKxp~CMGqU%yak_uZ@@j*(5uP@4Z{L0Q24-FsYJC0{RDr<c)nesYjyPL?C5Rbwm5&?jncEY`6B!}rJ3scT+7vzKm_S-y5L!}po^PJ8@k)qhPRP^0|FjvZRbK_x4|E~pOWEyI+x0ckIpbJy0u;i{*bDOS>$cHvn!@&(J|L`arwqw><YEN#N?TIP9`iq>6RzQ6SH;O1%cnEjbtv3;8v=W3C(rSjD{O&~3o@lcn89Kaml-m6DRAQ}occu35EqA=1BnN{s=*5HCnSY8~?LzFol(J7=lqYJiJu(bn)^Cfd;N7>GN6;puso;OipdC+$#r&!d5l!BFwx+Bsyfr5dkI3(!v~W6PENDuYJx>b^+K)VNjU@MsUcL*QB?-ZbRr2Z;v|0FJFsje=grQ#e$d_g86W?pne*+J9sl8wa`D{|)ynz@E-vQ+E>YF(ndcXCv7CvJAekmg}{|I1J<=<)_;;}z_*NzAk928~C*T-84pi>wc!hTeUpCg;BZ)lf}h6VR|e8)XtQac11+fmd?Or+rm6vlNFx<T+=q_Yb0!b`+q=TE#ePG=KD*HCyGQkQN@nCcwg9KIWBSSihV`rGd8#*CCY1$*rMMfUw@k3G!+1{B2XqTX+DZNnl9S}zUv_vHEDC<jdHAiCTGt4WUlxCj}CtC2&Yyo^5$gf8x?{DuT3kqBQJa*2D*k-3OCI)&bgQ1^uT)+GQgEflA{R?@)AN~q^wjr^=Z)V2JMYC%`MXoTvI=imoWwjj$2AIs`Sd;A#|qwGTGMDPlusl(%9NVPLrz^|+MgU|!zq!|j^mBdg2j0r=9wGcm>X(GIN8r%$V-FhTXsiPqWE%ol;%z^@~Hyxb2Fjl%z^-<!@bZjh}Q@KwoqSF}r;y`;Jm6(8m>y>e27gz@gakcPjCsVWh-eLw!x*X_6Ii~@^6hL%gU^pTL%o;v8r@Q0Ax7drYt*52=ppxAxm^QrGCIF2-B<1~}<HDY1-FReQiVD-ZH;k#=npf$7V@0)#n$m?1Epw^pM4PBoT;~EiC*xO_${qiXmx_jqTH9bLPBqZdwp0kQYYWnmOt`-C+9nq3I+&Ii9dMyGNI;E<v@v)a0bD_rz8u%me8@G<#XRXk)KEETueM(01r$cvoq_n*g)So{f~cg6bRmY)Ex=oQyfLrCcIj+OpH`q5a?Q4DVgjF)pR}M^FNej|aU@p0&f(EB=k2tWU4eoP4GEjOPfx40QiujE;gidNuH23sXl|_)ZbDVP^Mg@gJ6ZyC$KJ=6vE6ijd-MC>YoL8}enxS{xbNhAsfe;$ad)(-3L32Vn<ya4An6|zx%cpJ8QZV#$xGt9;(ZFb7q(Q&Qb;LB{_J63c`~8aQSj}=Yr|b2T*nv+g6Iu7F>ZB<(3hu&m_2U@-{OsN3ku4kis_=X63xpm_f#g9N~@v3pu(b*9y;+En|1m@bS76a*9|n&|H{&MGKV6C5z-|gcOMw<)^RDQlmVrClQ3pM4ysqCNr}r)LbyWI1q8?%$zUx4LlZC}7D()3M|9|&B{r8ce$;ntP=Eq)x1=6T-mZA7j+cS}J@ffpGF6pbFo`qeRSFiAkN-!9ZqU2^RA@0Ob{qM!Z-WI@q7P+4v!&frSvc}2^q5)1u%Tw_1+D<cjiR_uMVm5h4Q=&=DtR?C)a@RiZ7|kQOPM=4SGEAZ@Yz+GQW!o<i6dTz<){8>ufAbrl>(S)qSUrYgAg$8nPLO(m@;9G1rC;=i3$jzb>%C3UGYciily})qHzX@nsF3OvkHa<guKr#crHlO6&7jB(h=8laM5$b!E4dU6-me>_(?r=aIx0O`v-GP7tunMVF=;tKt0RvCHwsTDwdHhA!+0C(cSEgaq%1cifYGKc{I~-l;L@c4NJZL_PV&{;LQA-xcZumxPme;h~O#_xMD`#0auWT2v)(erewB8Y42wI@o|rzN9%~bSe=nPm^_pq_Ke*}ahU*A(aQ>s*+9KVR_VV@0>Me-6;g+7x_t*H-A;-U`9K&2js}rN!F?&O>^Bq!?*7{Vn?*~Hh>Vvo$BB#>jL?y|KvclqE)@5X7G?D~$rJB!9Hcic9{KvE1Av6KaRm<LKTri-bp2>AZk*%@*x7keGd#5mL2*$SD}@2$nE&gS^k<h?AQxS~|8N85!qqtJ^}mHMl|nZ7MD2#amvJ_D3lTO|T?ebQ^AbyrXB(jRf4<=dmdvIJgW9QiY$pY`Rj8P!$Cu7&%LL-VS7ruTG$DZUz>qipRLtY-`oBMF9EUCr5*f2*8aAAm!yMrfI30uhaX0Pe1k$DqZM8QnlmD(Lg8wI!f+##ZE$5q{m!QBoj0~B$0NHTj^y2$BPY^+;`)}9pO!-n=?X89V_dmqTNa0_#!Vm@loU!SKJ43TXQ%Fr6jr_+U*29bUyvQ$OJQ)N(O|e!K>w9HJ;Rrg*MV$ttDfz}3g3hxl>9@Ky(m|%bsv^)e8xB9yXJ%z_0Gilu3Mk#CZNW&_#wc8S*d`cFL9>DyO=w=p>|~v|TqFQolL5;F!4JzfyTqk*73n8|=hcGwuH?8i(KiQ<?~{O+!xdwV35kU`Ei)lOxb*t@QUCmfM8^}nbnwtHXsN=R+{0A#cc@&@UsQ=*|Fewf<w*?Wl0Tn^(04h(2{52DPlC5cPcmspv5GvAvN%U|BNH(y7@0su!DkLfyN;ZY6?(h`W?IJ|tJoWU{!e4O6-E_KwF5z{=UXIfKo!$E_wSoSV#ZwyiFHsW>Hi3)9o=rf$37dBj~Y+0tZJ6P?kI3F>=Ijn@L&^1ja<6j3!zJ8(W??2b!~9$U%hoooq7{YY9OBz_MVnsTz3>-LZv6>@zz8Rdz)t-RG6E>>#2xt-IQzC3nCaYczq+$gFGfWbHIb8orH(j@_vja^P&@o`!0^Fu5aWnrKrKq_g%vdnUKFNBXm1~OYBKSx#~}7E-%*OMEbTcEU$vJJmwAoOPJOS_Hai;<l)6U0Rb=9vGJQN*&(_d5f#VQVn1-$u8B<06~$=cAX54yehHRHza#B_OGwyNMjhT<!Fo<?U_51<s#*b`ZvTX%7{sTwN*ubl<PqMB9t76v2!eM1<0+M_Q4}O^2O&|hhc8i7NG^Y1P!gGaA`D&cCw3LUD=6d&2fY^YQnRz}XLTl17UFCQaCFZ;Q}f6c#-E=YANIjJ{KF1ajG(0Mf$)zkSGw!BF;rH7Z+lI;eq!XZ7kf0T5A&sWJ6W}$DTr2kA()(Sm+%l(oDZypd{S_kuNO-^Dj|*OcvmR1_C)T2W<+dBC*$AmKGkiOTm(Z8GoMx68sxgRLPlV^wkGkReJdHQ;UhtVb>>>Wj|hPI9T<lCWvd*gLs3#Nw6gtzQ{Rzdu@tLv!Cu<lKV3GEQ&$BvjPkP7&l$7{%gYBJWIEd(4We?>^;t8JgN`mgI6cgTh`7=C2UCwU_8D>JEh1^;Km#hx$f0#a5xN9-?knvk^9R#ZE%hXGr)}8xZijF`KcCD`6Ag8Xb3@T+*Ow>CAHN4r(-y-HWK^F$+%j+66HlD&s}KBN`KXm2@RjiZ8dqGp^4XSst+Wx8I<){%IIh}#TzrV%x-ra-;3~%zi@iXH$QFo;7OMN`HQIzV=4d@H0LVRz1p$&i{i{A;3!~Xz9BcDwwK*NzDAxq|2tfQ-B*#k{kNO@Uuooy3QTAYfW$&VZkoZD~C46H+S}Nc5CIl8_zm%un>+wem4qUV2w2PK9kQd)xXBwJ7#Q`n)#t9*C&iapJYYW5%{2O1CEoi-n4+dpOE1K#E2FNvk-hpL?+%%T#QGI}TfhoFHLL~o73(CgrTPJ7zGbKr!)vlx9?*OcdyA0&9qaGpZya9AlG{Xx9vwa3%(Zr{Aob!N*0gp~u!9jV)+nLdJUs~>Aes6J}hM|?k`M{2)i0vktm7h)_AaKN}kvuh%OdE4H=a%Y_%9afz_3CC`e3w*#_)y6Qh!(BcHez`HSH=sZZfG8vLDq^5v)>j?m>H6oL2bH;VR&=Ckd-{Bq%0cT3#a$sE4CMvhn}B<Z?|g3OIwwEx{UijyER&suO!Zz>`o>+%qoWYU}|T&y<NaM0|E6n7@JK6!aPLQoZm)X^&5mLK1K}+Z|$~P;im`PBV&7^aOe_p^asNoj6!N&F*BZn5v;A!OdW%aleLi*pA9m6v$6iXau>m{ehdzQ^-NNNi7no$Z^Yes!a9hS_=+J6>0SM^5Ahj7<o7j%(9wnv`wI9NP-_POOSKg=op~$R8=BP+etz#f#ut-(?TkJ4jHL%Cvp@#)O7r41eOBo-uPM5+Ko-vG18;<y{C?=xS>bG0Ad7$66v_9hbA*Y{@dQzq3zB#k3ow^P5*{-bBYl-7Fe~}0wGq`Fmr!FJD%cf_Qb2R4Ana)srBd0g+0%Q7OC>yo_(Dx6C=o<1tZrje#l&mKjM6hhIP{2ZFLzWQY?yNjZbqwsWSJ0yMz+hWK*;r+EBGJi3`nOOk!?rYua<Z+ZxeDUO1+1`SQJc$Fyr1FgodN$z}rc=zyIAeI{{Ge+p@Nke5K1z>*Db<3?Z}}El%fbip<FlIqBM>Vxvq0X5<Rc6_JFdhDHvde|yC8I)rS~w0*>(yTaLH4ww}0BOYsheKymqeb_Xh)?2`J3l+DXz}7cMk~yaZ7^ni<TtA_2oea>@%NM#)_%<!@xA{Qfj6(XRQ^q)3CA{0<xJ<-Ck*6)`Tzf%IACk!1MkEU%e)eA1PW6Mc;1vS!Bfd}AAy^DqB%}lRUH)5smyfJpnoD8%ZTYd4ldIqxmcfM}^msiyiL}T~39B8#-6$RhB`#dTEhoev-*G^vsfdmu2ciB#D9&{M@S@!KpE6vO`oTkon+dZ3l|w#dIA<DKf6B1S+!Ira$|V*IWazlqZ|HLdSR4eHHkJ2J86HjQYe)65Od{MkXi$_~MRLj^L^&kdu1zE#rH+H*5IsuKOvE$?5`rmtI#cq;Ae4kSQ(Q?!_eOOHyv|C9{-`YT`OeTjldy`TYj`A-D3it=^9i{VtQ?KxLP3`out(+l1pC5~f<vIZ0BKaF({Y%VB=aV15l(hDC|BN@><qv|5#{c^<J(mN8qd`dPnj$`v{|mG99b?wBEvbi>?GOrlvW@5KJbB}hW2HSxMoLKgtQn8qvC3e`8-0aU7dTl9GAqezD<-c7NhH5FYXj<Yz)RGinVJU{&Lq4Hb3b1wZ?KwRdC_T>cPe;M}em}3}tz`Ch{cEIu&S8ckpShbS0RO*igVF6Oa3@FyR<v23O9;cy^%!u4x{MUw_msTJ#Ye3${yGeZY68Z1f{%CoQ1|8xQDW*C+P(Yk3%kuUPM5^_>=QfL0_BYA>CNUcwtOx~0>S=d@LZ)yIpIex1M)`1AwNX`*XIrFnyfCX9eD206m^%K;7VjiH(%IOu1vgV-y)8M+_xZ(>#$q$x%~HAF`@po}Tr5R1r}XoQ(O#HRR6LIMp+GiHeF>%SJ`wWJad0v<A=zndUq9$CCy1!ZyZ2v=hiL`^qcatL#MHx%lq?gmb|&*(>uuob7ors-se1^(@1O<`h{HeHjW+^jSj7z^SNbo~x^h7fGB;zK;j{c7b2*;0jEzBlvQ>1H%Y&%cl7fd|E)Z!}s{G>9QPT%NuEIpnNHML_zAQ4}={UFRTIs4}wglbHs3a9L)e^KUWyynicycq1{S*HD5NN2<hlh82c1{cp8qCtT@MnF6*Fd2Q{#BU80Sh~1{yo<-2MXTrEAdVLSxS+}-Gfhg-8Xgdn?qH1wT^SEFhcWGbMDG<Z*jzNG<8J1^ihy(lKxrdOBl?-U5G$nXlw^G}9GepJ*Z+>Lp48Rop%BPCL1yKMnD3dNHCt?hWVO*QZiv=_Yxp7IuI}ZiK_Pc+Ww4HwIz1w5=Xv4XY4UTyx_(DjRSpQ&EI;LBAy|%II$Bmou8PhAKe5nFXNh@5RG!nojc{j;(kMBt7TFDn00S&1gm0en<>VoA`s=-FpP(oY3Wag3kkWyJMT+7;SR{KW_E<V~IdztgGrZc*I>RIsY#V;JFp2t!#jYgbkB?x}N^IgC0Or4nZl_fapUj2oWeft`%wBg(Z84lDfTGptJL7p`L$tGy9nQojSXJ8ufJIbs3v^zU%O8O%HncRztj@gCdQ=JIxg*<@`jyNbRjL|)2Mh>?1+!`8UJT$kaBnp}G@$e$1h04E-(#o0gSGVTbV_l0A`LMx3Yj3QU`Z-@siHHw?8eIrUTq;Ze=1Fo69uQlWLSAJTef@BW%lz0-5*^=uq+45HZ33%u{QP<vF+0?aZeIXlq36@WapO7s-fnZOkrDt+0vz3A4H*}sHr;@No}0KXQarH={e@P>IN$i`j_9(oQZF3bj!dAo62;ulH5cn8>RL<{-(}A&Y1KAtDJ@CY^@Q-Q?zaUS5GVWjzqSfWAVrW`?IhKI7%4~${N#-wc`2_zb^*x-kS=$~R1}TN5eFJTJFxsSTF{*yi-XIRuvI3ik_nyE#?81bRN0;S<k~jVW;zsNC1_owUp5p9P$==BZD$>xKB%i|$tkvspRseGf~iw9q&8A{r}Smm%`i&;Mw1Fu_FxKTl$PbDG62{-p2Lk3!E%`Ya%(Obk?arFL^2d7q$&u?k^}u*j`^wVKh0J+a3WN7xg(m%@CBX~JbdTcDX<?fA0P;JutCI#klb=7PDxBQNXqU~VVO8V)=+@rC`T^KYj9gYhg>4^(I!*Y4YxYsgaa&Rzy%(W@MCdh=zJDs2XG-i0z#Vm#*@-98j4+VR@UD|%90`jU~HSra}X>Hgv9R{rOITD^Ao3mh+L0%7>(TjVFhDuiu3=<L0GqdJ~Shj6q|h=na<XKj1AFD-FI?L85wYd4EQs@3!5*5DwD>^@Hi;tu89vMU4b^1AW-Q5y!gaD^Sy;31qRFJsW}Q-3Z?!2q;OgBwzcTy`^L~LA3Wc0%s|D`DIy#d@Ev(*E8hSToWX~Tr*_N7NiHs-^`Uq)N1wC4y#IBpsxoudJ5!5M&a*})7Ot$C{8s|bCV!Q5rS(_^bPNh;S1oBk3RWiUfE8032iX(7E!IBxY)6RyXIh9uo-9Zs+`SSzm(J-d_qkk=@H_Q;)&y&Ib#A)V11C6Oy*G=sBXRDqZB<B0F6o(=L@{>(w=h1ma+NC(^@3@@6ac5>thF2t0>0$c5MIVIIM3tH+KK;f?aR?*LaT|fVCNxh46CZ1q7SoX@o2O-s}l^hVrAvYmQ}G2_?B-W-M5DuCk2&~t3h$%YFoqb|FoG9s(tHFN=PYy&@+${aY>P0&loOu4d8QmI>(H`m(XBja0bm-^5(D^ih##(fh<?><mLBIo$Bq<2!P$9k<eSerrSpFf<4wwz{V25TL%q>N{~wWcN~m%d7C?Bd3}U4z&;8VNfCiXQcdqE*-0TOa|&X+H>IX@MM>Sq*di}sONqW62i*pbO_&4Ok-55M>=x_8yhK?=CAS&|3;R<6VGP{Bt18HbJug*il^MV=NX`JH^>+LS90n<?Q)gr?f$)u2gWU8UJT|{(#j2hmF+|1u=5q4sAFq({4gx?joLCpHWz8o1uR_~yv((*m-W2jeaL)cM>6Mn!#dLhNKPJ?l1oU`UXn|WbjUJkUp~QM!b^cP&s+|HeAu{l@S;M%PVri%{b93L4<_(JZauMI^>9i7)uOFz@w7$+d7h^zQ=4(<$GJG9UertgJepejf3jP0B+FXXJCg%a4Dlb_}Z?64Z!9E+H^tPe3=<OJ~EZ=S;2H<>L1YUu@+g?r#lr7L6u3Ag>EJIDehq0Uah#(f?dG<3sakE1>N-lk=1g>BkZZJx6xcB>{Gg8K0vTc~S!6TKe96`0B%}Fv9M+18bY2e1w<4}sqpa6aSS+>@rob{f8zrilqSgj~Q`YvuXj;)c%g+o$Dw893<rceASPFFHehOEl7)oofeK>`Bep4!cVUMkjnVv|j=uNb(wAsdp+f?yoPTSJ^tg9J--(a*sLh`wOC%=2DcnSti=CqStrjp62v>&2;!NONFUm)a&R2JU+D(csn7K>b2w(L-d8LlU@v?JpFK)w)`JuN42podyg7kZ8agNLye{_KXux9;@1Ilggz5$qg&4*sh@>c2f7&LStB%8l&Evu*H0Oz{ojilZcM}Gjv`(K!w)?@t`3X1?KG<uxhT;YU5nRhAFlTZ3{vAE$&hy#EBppN<bU?QXs2i)9jF+3a`nvr{V@I9t<H4&SW+i>byUg+1K?(k2u;;WD&H_&Y6Y9j3&iDyqbO9>Ft;oXs0<RETv6_`-%2j=1W=7yg?21Pu4)vEQGzCqrFNlJE`UBR2H))g1%rGtR{)vkq^}<`mx~9Y|1>TCQ$l$<vazaSZXYsGenzSFR{Hoo8S#1GgLc3jf_uddjS>(NwI-UjkO%^%js7=Y?SN%{BrSWs)*WNJMR-^jr$<O-pTi`N0ekpdc-HKlo^(Ak|@`Z`9fSYJ}_S6lAe_s-h*Ruy$gt3$$2|`G6xl>{}Q*G_ex*Iy_-9&yWUKQKX@KopuUGG&TgT*#wTjkoYhA&BN$rYTW8}llrgR<^rH4%u!!hge4v&^jDJ1*v-ZPjLT;E9KO02%@nV@MjECnbfd3YtPkuW<EPVU3iVS3p-eNW_$T^(&dIWK+v71tN#T2>U{{YhE8p)XORMm;k&{4oJQl>`mVaym?dqfttdfjOM8oJ*=qcC(eSYk73d1h)TzG`2-2UD8E^;Ygt#d^VS$b*^r#tWN~hRo$}Xf5#{42s>eko~aGvdGVrTehD*Il4GGa<6*O9D!w!qcj0Rx!7oF`Uyg+mk6zXu2u&N7amX=U-Rk#!X-g7td$7as;uyGMcHiW&<2>-;?yFBh{)n?*rT-pF`~l=z*g1jZ)1yu^~&<OIQsRuicaH-HLs$+4(T+<^#)c^XdFqNt?!F5$|JMrVm(YnE!OB|xNgip0JrN4Cl&5s`3~X+;y42ZP)&>rYnF{+*V><5qX7BG&IlDFs^?x0h~XBw{K>?Ch3@FB#{M5vBG`38%ASuSh>mPBYf4Gx2^5gm9k4U0DJ2kxd!0&`km!UO>L4vjCUAq^!q>eM_!--PX%g^O{+=zVv+!{f3ENyX0J)Fz->-+o-%x|NM)F_%y*cha@hFmArr!Vf=`Jv!*Ugej3qmunHBs<Wdpy4Z&=X;P_Zht|V7?a{GJRS?vFlc0L=Qr!^-I%a3rwhC)up4Q2e`n|ymuD}G;ShrK>EXAY^z0nXcg)cF%*y-STFeexf-9-H_uTfj-l7FNY>GFdX65r?EZFeHG|*!!bl2s!8_Klr45|Z+r2n-KFA|M8FoY5c&~n&lYBmgm9NQ2)=EoMpf`)n3iOjLg5l|RmP}4#aKLF5C2gzxzPtyCrQYXO4#5KH8^J!l<5ar!7Sh5V3QV>85UAhrgGfYkG?%jea?^rm4{cEl5mIb|OHT&0vqIVtGQoN>#85VnylY9@;#cZRB-+Bu-*Y<^lo8yC0p2l*&x_=0QsqhYwigH(pRKFX@^p}FCyh_IhI8sEN4$i|yX;Tvh4de*o2G0<K{-`R#O#QGbRI`3Wop_e!PFHr4KPRz-RCjm@|A?sXrdmv+9Odp=DHKO$f{kmR#S;MnTXv~4kv?oGDA^VUE|lO{Rh|s5&&Wy5>sS+R-teCT?>()@WgNn&CtUTss4%PNAoPk->W!*!^$HL!|$W`-gwORy5db)_9cR=n{l!$ahkLo97%=rUzdXdPY|<AtRb@n8|O=%J5`d%GDj!3Ys9LKOt38P)RQC`wYuR1c|Sxe=sjZ&`)1^_o}ZEXW*~S6!cm+YOh<DHj*j0_qj?-)Fu#+wfr7Ixx{_d0r};+h4=3udwp}aQK=ee12CP@ox!VkadvWwL|0Xa}NH{mEl>;g>spb{|>Q#5;@B~Jt<@Erq7bD#0`Fx~zxRJoC`8fR`*^J{1C6`a_kNr3mQ|hojSG*ezjqv|XuA~hhEBjKczkh^4<?y`AfT;EOPMggrt7eu%tSE=%*6KqS-b+>)Y?>T5z?H#l-5^>NbB&sPTS&mu$*YBo2bCkZ%+1n(%l2RrkduzBi8GysqHUC3FdxhVYQ~vOrZGeqTe|Y4gi!ley#B)cYKQOoOoBv0dM%+*nc&;*MY)nMiwPEzE(>eN!Ddn_<jndoe+c38>*rbR_L^Ch?Te~}-Me>N3j6pl$FGARhfpPn5ZIZ<Et8CCMfppFV-U%`mf!m$hKHK18K6-4IPr&@6oFxFf;rYfZBRoqW8mrsWfyaDa2#GocpH_bTkNW@UMUr;;GfKT2JJv{6+7K20T62m63ubWZ=spNyXS9^(57s|r_1o4`S}!SPMs%nJjjxAK3Qq40FWz=E6SBhcXTy4%>UzF?*RLuaEvj6GRDL=|B~{4o5VrEkg+1L43-gl4xDp$6FcT&IgO+H9eG`AQ|V_m$_IiBg+h*F?!DgH=8Uazcqy7{i>Yu(IdCTYeTJvG#BUc3+b;hJ<3o*hl(j^er(1a-q%ZJ<s*<@LRWdx;ucrw_yvn>nhl!SrzB3~iooOcws>3ykImi`u?(d-!mY$vbO@w0yY0e=xQ5!{s_U!%$V;eyY!+Y#FK@KKvMA-yJd18*j2`G@9GrNHY_iBJ_j3opy)1F@=TG`LyU#uxum;9s(u9}sNjY}Hb0RiT6oGuV~I<~0aQn`a{jDBa`s9{5iC6G(*5mOaZ>4EcZDP>A2mA=bCB@hSz0199nj{ubbk^m*tM+w(L(a=>Cov8P>ET3*KkGvk6bzc+JwI%>T8aO0#BOinrt-Nzg{F4x!{+A7!;dt{jhX?23%lP2-uPZh<3!%oVBGMN4^LU|bpOL2j@6neU=cw(D3;UA|Sx5YyT#;)gpOM2&LJ4<^a*GVRU4B3Lpp;OJUhnn~z9?lZFhGEKIOtU186ZQTBpsy<cs)H*R<Aj-urR<>DTapxRD=b^X<%C|R(vj5&hmXMZr6pYwY6SfFv}%$slLAbo}XRZ^5`!!+67&{zb@9ZS{wA|f+G=z2Ls3JH62ba1uWB4)upKd1x=|?4-NnO`_*;d77!CDckS8C%(}Z7Ph-h4maa(%pnJ*JzwH`;oOz(ExD{$EG*+mQlF7Pq))6MNJ1L|dP80LctYej6I_I3MB?ONAkNreI%A{5@(M;+Fd=Im3&*bA?P-XBztWr44gP}oRb<#cv2oMlT5ZXn?O^&2tV5ls5{=Xg|3<mtIE5Geu<mXU1Rvh=Mt}<wNh7DaxSINK*RYtgRGm(#dQaUNc_abW_Cx~Yyej02oz$8KnfF3nYUt3LeGnMfSOd63g<+zDqvwz?BF63X>t6O}<-F|JU-LB7%eZ5tuuHwBbxZ79f?fmKvW52pCwax3#dJ=abyVR#8yjwGKYg>L%?ojLo>3xNx7DJ5H$!WB*?Lqd*!lt**>_O*Tx`C~*j78s>Xif8dU|lA{qmB;IhzJ8o!9GqzCe1`78VL!BloE@etW<heZz3oH!$1%e7?en5!gw?kM}ja-<9(OX`Vx%vi^7lq1JHY`^_>N6u^h*OJc=r~p1e=x&~Sio0+ALZ`8<2mV*u|^u}=bLB}-kyvndEDG@iL8Q7b`~)B|5=dDBdG6<m3eK>9Q0evCPdc{;E~(rI1P(EWmS)H##Pa|5|DsZLB^7eKXd(vC^lvC8?#8}c0YDwahc#I8Hk8i7<=W(L;kqL`Uug&pNix*5mT>FH%?qv2$Ni`EoLvG3KnK?PaNTt#PSOP{<_xz;(^45KZDp)Z)G9|;ku5ZCs@;1UcOp=$Dp7I=+R;GA~jtT{KV@;63PNISPAJzB!p>XVwdT&HA;hH)dPFA^6;`szKerJT5uZ<|`{PN@3|w?#jLnPpR0q&NV9SVw&~h{_hZ<2(CNc}(crUDVA#pj(BftHy1#_{^Z&i&6|=wPi8bQp%09sLcw~eU7nJMYz2Z8qm#S)^mD!z@d%gkEl@www2<(N(_XII<~eKgG!A9d4mGWkG2fb0XF57QKJLFgrT@*eQ)7=b)ua+ev|Q{srPq^?f_}RetW#MYXa^Q*~=1%ox5d>ghnYNuWtcJ=uDc%j5i^RcC{!b1tU}ekiHR!E0EA$6bOaU^C$gsG;#Iq*t-=~24S10!f4#0iCVWPdI26+jU`Pd5iXM@Luq1qlD@~czk-rrmRl!XrK!L*1a3@Ux<O;#Hl29}Jh!&{BRk`NJ`Jc1v4LHofe1df(84hxlu~$)@H-(=e;y5~bNf<XWiz(`k_ikx(~mxr`QqGlD!b6r#YC8Ys~Ic#c~zzdqgTQx!rPeiIc?6aqzYEguq8Qmuf~%~+5&hbbtcug^KW?01V(+}j2%WDmiFmSPqGGr)|U|TAsE|!q!3BLD&^$##glZLNU%2op3{dE<sp8UOM&B&N~F?)8N4gA<3YH6uk4Ic>T|rF2H~TYKGslOW(h9Yj>b#cProx#Zq~0TDsMH^9~-NT{|$jo2hxq6?^<Wc|K-VxqH_3^)h}5S5G^PD-7s>C!SrMZAM~V!KkqHRgQ_!^5sNv8)!KG90I^N;xbDqD=9L4RpqNwRd#xJ;(U<$P-EyF8;qJO|m#67cJB<7)8A99(3+tQ*KJ2;VI3lj}mlE7aifyV*w|k4ZT!dpAWfy8W5rdV?FciJ;OVU)-ws-2?hI?ZY(`jJ%404&>eGq4Fe}9?NASP+F_rSx9?~b?UBfNRpJcWceSQyUy5_P#GTeK-%4&H&DEWotpur!M2xI@y2nGh*92e$mC`6{IEjkq-5Lcd8<;G!3+Sro|AKPx!X&F=K8xAPEC4w_jpr`!WA+t_aZU8iR@DqPJQ)Gf|H4val_B>$_KkB@^N;7QZ-^q6{-wDrartciIMTCa{p?%69Bk&^WJ>;YMx763ck!A0v})+VI^ixXtA|43n3Il=$Z)MdE%{Ov@buPMg%tN`Dr4D^f+dTH~z>PHw;YDd$oUh_oJ)d$twJ0<-94Bn2o3(2UzOaMY}{kE93UXEdt=3oV?>`XcT3_1PTGOJGW&!SyGN_*#hMw2yadLp)d=3JV?6>#!-9G=3QMw#soJL_Z5AU)oNt(;+B2qdNiPrIe*w6W8^qaQ%iVnl=AO${Uy2KO&RR|Vs>TSw9nh3Nd5)Y;K5SrorlevnDW(}(2J66=i{EH4$ikH_a`kJTc*wxHCI@lEx5d5DM8rM9aeF9i;-=u_BoTR0dQ&yF1k0yBietjvH1kh~#g4j{R`7T=bRs-r7*Jnxk6blmSqUq;mGsee>@X=gqV#X2fEo$-mkkVrUlZd6F2)$rXYRYIpQm>d&C;eFDgw?S6FzLA3U?KbQu_w7anyNlmWR4hVq+&ka-1DlWi${&-wOhs59ln6jM1VSv?ly{*fj?N%&_sqgcG9i{h*?#<n2+`pEt%^^O<>mENi*I?A1B=x!>46n*mGeYm-%Vf|gwbe<hIN`mq5+^R@?tWAhbmc!__F3OWWCpM!3+2O(S8RenP}?&pXwx1YMXfl>K^}Q^)VhS>>M{>7*6uSSqKihJ0_U4yY13nO-!om7O$MI+QGtZKZFA4AWV)w-=v5=+xw{Mur=dP#$>(qDeg5mI|DNi<&<qr#*@Pf?#a|aR}@yoqMJKFT5J<gK98gq?^1uBZZcrIOSh}HbCrg&V`dt!lF6pvEs!+n1kvyNYz!D=ZRrqq#e26YyNmlb&0!+h>9;M{G}!@mpSRV5#|MGY3$wfqI&0qxAv4)7Pw_+S)%M9*!mfp)N(!#~?es#DC&QX$2o*^T3>`reHWngRWdBXUYppgj#L9sImg^cNaH|IJl(6uBl)9|8&Gen;*VfPMuhnvEd+|nK(XmYwb9%@hqc`&v{=VCM4mwqL>H4b;psqGg=UN%-%j)#uI<yPRQ#pt5D8wVREz-hy4-p3%$V~#JPFF=`mHfZg@U5hYUgy9xwOBDtCW0rNK{o2)hBo3OZ4!%n3vAA+q_<!ljhA~{e{-#VZb~GV1LpyQ5<Gno07~q#@~Vz5#qq!saA_E{#ueE1P2pf+JvA}KBsANxu!ePiR~tpTue<Xq6bZS(>In|WGSI=VLJh_2x^Uauo)I}E;ua#*!QU6Su&K6Q5{?k6?@dD(>{DXs-it%((wG-2p)F6cBdS%|m-tm5$KZeM&7ua^j2er~%Wq6NBIBZJIRR_)8KajFiS<>4nOMiAtD>!y&(6h3Q57T2805gK*MUbqfw(FJ9Md(N#Km3+IG*M=ALiMm!V7C-dt)1NbiO!qQFy^5gQ6rvbdE8s5mDXLa0Y<{&hB?Q=4#_*X7WIZd3}6@yiE~oBL0OpbKv1wC|0PM<S{oA!I!^)f28H;=VULQO+tMb^SgAvMD5;duv3=>%-9iREsmoP)T0TSkL@|8YJ5~X$_vDyQ_}MIIw$NQaX5yBc2#LgR0c{83+gD3NCM=bm`KJK#4sko|Lk%WN^!#!qb4N#{3RFP5yM%%&+DcTb{NooU$DonLJ!VLqT2h{jX8v1&@^)|GtdjH_=8oro63#C$XW@LzrWQU-jxJtKC7#<uAzp_v!!OGkH8l25Jt=1Fc5;Dvq2=`tvu0cXm0}Eqm?11RwQ!6cjl)K<G11l<NTj|<5nvPAsQ6nVvJe4R0u#fH4sxtfJRAC4xo{5f6numqb+JNWHxQQT>02zPV*1>TzEAcm7AU@Sg=7CL6wAcpk8HqCQRkmCX})K_$Bq}q=$DV0%~#4QzWuM`UJ}WdP)5sI!{j+G8u2cbD#^G8WF6AyhjHQz*vyY6!m}`fW_~^xokrpM4`r)NtarqfG1EtiHykTpqn-X$6(O}+xf_k%2mq+#I@xmaaHwl!oF}mXO$rEmcG}LBN>kXPUd%$!>4DI=EuHb#hIT|ESDWiNzzhL#VzMqSH`|BGwc^z(IZ0*g8uMLliCe5k#93~2I6br0C$6<`!B;|NWvybRri-+_)6t-d?a>GL0I1;Rwf7zNesqG9e-PC;VO;oao^=s5rI>DKXJ6(qN%NV20V)bBZp{o3tBVcrAb%EHrBMn)>?Sjg(*uxAylC%Nl2S0CL&#fHQZhZU1^8<SHf42;*pfi%}fto(y{b32^pBVP1ZuzaHfefB<R*(n=FU4hS%H!CvJFdob2)=)^6=m5@)s~_c599rlY}9jp+K_;Aclp7lh%VD3oO^Z5p9Q*jJz>hl&C0T}CSs#y-K{fha%}%tq5kpnqKk#gu;Rc|Yi)Fk^ynkAs8h2M}-Ww8@aPk4lofG>EY#VsT})Bv^|z)z$`SQz5X$Q)wMLa{?|@$u!_=A(-fC{{y))rW~pZQ-(98Av(xArqYwvorgor_&m)I6c!(h`Y<#7?AS?6eVM;v5uq$)SMGi9P&3!lV1?ba+CH1+OS%e*gm|YQ2PY7iNT-Dl`(?^)5__g6WOTyQqJ|2dF+d)|i*ayQ6m05@^J%m*kL93zP3&INL9<8YWZ!08VczAJGgLRff***$ql&Hy^hy7S*?V%vZ`L+3)NzMuYbu|g$Yh3X8i-D=V|N=2i6v%p)ByDv_Az9k1|sc0P-{iT#OLet+7@~3YZLycXuY_ygLMv*YfYyBqhkCe?|Wdz?9ZZlc&+gVrNXMTtPh~5e5M=~WevIY2|IjXJzVte6r7tt+@rrhSP2EiakekE)|egHvnC3le^koTxlGT5`UD9?!B1VwH1E5GB%<aUq<n-gsz!NN<4Ktbf+}jrOzK`(U#3M{{<Tg?D1W~E!|U6I5PiBS{f*bv-SoN!Q|=*D^J#IPtN{BhR1;#cc#pePcH*`#!jp|&5J;Huvk_Rt1mbgB$=Dt=8=>&*9<)x@5!lQlg*I)>Iz9u7<#;Nfp1Ff}B-jA{A><&sK?Aopi-G(TG0v*^K>WGu;g*r%WxW9BUnM4eBZM&#?Iq}>IPy=kJ00(WK}3OLPgGsiK$z0XVdzIx*7w<%cB`@wb?B>2NbR3?z1N8Q)?BogM8GA*6)LiUO=#7Pb^isvv$aD$rbS*lKWz}Rr%KtUIZM4Ex^~5<-B`K1=JX3?;zY|aASERMl#FCg!?}2%z$~}R9Iq;*oqjeSlg+fjtGl6HgJ$Wqb|08l&h#2FbQ~u`hLS(>`VYJX5W`)rI?W5K#@D>utmP*Qhc!W&Y4E<r4&*{GcRD%}jqzX*ywf#}npJr5jBOn=9&W!J+y-b_M*c_YJ*Fk|S{EnP1RP?e;WT8v<9!V71kb8ck@*<*-IEj#nQ?=*Q5*K|09z|mbG7<a?DdKkFf|jNj*D8LBK{3*8}Dq;ToHhtd3GSu|0vIrn}tZ*$;I^s!$NEdpJKesA&CF{p!FSa96Hb4+9sCj%8P{9?O`4$Z1foZc=3r5v|+m{^ZwQj4|YU})01qi4s%$FoAO#a-OI8>+0|&;@NoHBUk`+j?p=lz?6a@fNv#i;%38V$rw)Z2)`dsWOrx5mU=Fi&U4)*?+s~vo#V9QUsY0tV$JAfFD-V|5-Xpm)fOm@sv90g3_r(P4j9gFWQ^ut1GLHjpCeSz&=TGv%AcYLhay>#r9>V8VJ&kK29}gm=Th;rlVbH7>^&ehEx!}CF2%spB&WO*tmkjeDZ+X7c9@eRsX5y-aQ`&OC2H;x&Q2Ew}G((h3fWBf6UZlv)&@C4RX8|-n8if`yd5IwlAQ7*|v?FE)P&0*WlM91fSz6mFx=5(WrHf0%@PLa%sTq7t>2ciFxdAEyFqvXcQZ+A&^EUb1*b*Q0qupSlQJjIE2%e;dpF+6zoU<EtM*X`7uBepM)dK_u1GK`>vvT;Fi|}9efR_U-yZMdw@c_<k(WKgHeDmnh?o5v5>vVglgqt-}fs%7Fyoh%`gx#mNen(O3d0wzR0vO?No|ZE%^v9c2lMoW@>Wmr04EZD5AIY&{cd@K#!ED0(WE@&NYaLsIb`={$C<*;bn7a6<RZ53f6!3{rJl(zWWoX;O_Up#wX1)Inr})dx!LqUNV1UCcjdd&73raZH1T#idghc?Js=u^257GVkTHhr9RcP#tm)xA}iE7{3Iud<+SF=RNRyZF#1s};7^-@R~TWxmt1Bh6?ctAqeP<El*#Y@cBWK;Ts@@~KZ3MqURScE0py5ZygT~pxX{7VSuj@A3;UfIRmPJKnb0j3eyY==i!VhN1#twViD!gN90c4~ebsWNS0WGG{57WoJ=TpiKTx$bkZFgik`SD@E*W6$?sXY!fE30ZF)oC25lvpT+GSN?IY;)~a$f)=aQvIEx^55K{Y^Ss19W^ozFc3`J#Id@;<Xi*CbOKR06d+{~!h^YmG25R%3y6vif?#gGG&wd*}<`GURwN8L&F0_q*=ca}#5qy-+ZwWwF&dsb8CYTcaD}Xi1LStzvTcPTiQS!vFipP+u<EKOGEA{+rk1)>@0IRwN5|5VI1EOWtLh^|6QBMl<eGq5^sZ+JMLqj<PjiDF<5kxgg=eRR~SF@t7uidkjlZp0&E%{9-^jg@zf*KnVOVUq*zbYfZ4T1yf?>vKDDnv!lks5+SN$4SZSbdvft^W+z078&q4ef#g2Nxz^)<=E~IcUEPt$;gdDW^&UPcpM4iZm_+6E#x3J5zS4s|2yG7nOni;SXq$rWD?OOfZ_}uf;b-GK@0v;xE0>D$%@-{%~;*HSK_{iBTfa>v#~+CU-`$?!Lhz4tG+Ww9ppma`a0=&%;%x)_$@z-KOUhhN&&#Izu#A4UPxfP++6rMTvFlK}%uJC+1fDUlRD}fmpko5e1?YQd=K(<{Mvy@o^pv^SvIyt{%b#1FQ8+C_9_6iCn&}{sQpt>;?Q_RsK6|E)+ly<vY~JpywKT`HCE2vU6dn5#u7@GAa+Tqs$D68xjgJeM~*?=6uDg^@ubNhH6Zyu+#`Ztb0#)G|3_+gdMhfi$OTGU6K33BdI8jr-j<uL@bKdL6%ypUY3~u&M@#ce82#4m7|u$c#3vq@mndHaDd%)w-muk$yof>Eu@_kbR}8kq~44MX+=SOul+Qz*v&i5pB2~a@`k~~5QGEAUxxN|&C|&HFuYVPO@9?pXr0IOpL-jIRxc7(j-ev6V9EQ!-~S)@77n3BEwfFokc^0K3=&Cb4y1Ew9R@?u#5$Xdg5#mmo)xY(S;2_t>a_lHehg<zI*nPBF9fmIjvB~d4z-jbz$7eP$YMYU{iP@{q;;+cy$qoUwWdu9CN$dk*wR2aXj}%RhCk|#r0GLu{8=iaNbYnCv1>EazL`G+bIk!DPoH4qC(UitJe3m*Vr}TRAT^Rt-LD*G&tmH_O}ayw#x$FTwJy3uZdd_Lo5Gr&4F&a;hAc_X;p|F#1&k%rMZB1y14wDyl{iKxlh*nXk+b!if`LV-L}Uc@H=2jy4co3zu|bK)%G%gei_QE)eGXqh$r$0$wc=+*a1;cN6^d?3D9E>3dix@HM`Hq8W+!}fz(*!Y&(J}GC`P+@Nh#o}-!w}H<sqPh)iZ1+Up$q6h~nWydt5VkEthjx+K<XitO!m}=DZeAq1DGt8Ovu?o=bAD__8vglk`$?n0NV7C_fJ6e}kkau675teXKT1M$yNY!|fa6Y^l%!RirR8RUE+G^jZnlzqoXs?!X@BEE4XMThGUT5%2h;V(F&8V6b*iYa8GET9F9^iMN<ATJQ$~&%Buc4|)t{3Yi7xAMGfiXQ>s{??(x6$rQhOX`@wc&P4`NA!vccHWI<@$N_NooazijLPDGb)=Huz@_rnf;i~HFRyQcusRnunr#a42-!lajAj%xdj};q9`3sOC#q%PXuY;-OgxSfn_NFaQOWOrCyP+QOAWAC4>o6Zbw)+IVHTx@^D>2MKyLtSrIu>Mgs6zfVP*uW16q|5NP4x`$nh!4VWczi(>Ts7wwQwc(6FCEFmy<J*gXkc|t_TR9;a#Vwn_GAWCT1M#-k3O=nIMi4gC2im)D8o>r~^zQtf0qhZ&DGKsV%}P*X10@!=l!7#0ckIeP^&<4Vep=S++racRz<4u0gtC$HRiBb4RqbA;^AE32h$=0%#3t2yTygFR5Nod_C-a&h~AkdNgH(YQpKP63rDa+`xVY@g}kn?ST4Zh*gLdf0;eIJ<)zvBk^um5I$IZNIW1baw!OxxYxFGNK6KHn5`tNDde%E#iBek8T#~C;ZyABi>#<!_X<v}@N76^T<%LU5)m{bW(081W5(z3n)GfwWFiaUV_5cvNg$1*#3QfNPEKwIoRFIcrm0@Zl*y*zp!b<hnSby$(b_+0z-hjA;{OHg@>1Nk1IyB|*~KWDL14+B9KykT$`uYz>E$E5b}97n$<-g^NF6zrR(o-8nJTo|ljzL?%SX?2DXGIXGm^EBq=3hO86M3|`;_z{$d+dbj!V9V<MG9m1szF?3JY=}ed?fSrNBHKi-ocG%?rJzwd_terbA|wLs1Jfw<&^W7~n53LRh^nl|mn**SM61;(#6!)jiKB7v<RL*Q2};W)JhtcM)(NYk16kBrL%hkDR{mg5elb<6tul5m4ju<B?QPdfUPgC?I!2z$gl<Wu1%$kq3&O_Gn8O6?k1xg(<E4QLAfmL2Zb~yazwqLcGq{cU8oGWL$5n;*genM>{R)<X;}s-ey+-0_WL``iH<}9yqF%e7aR%xGXuJt%!-Z%hp$O1u1+A3q-{FheT43={#R&LRBVGUS*_-5jW;8Mx1^K4U;RkTGZY1_5~;m+Y0w<fG5XtxeHL(*OF2B_jV~1&-4Vk4)ay7aB4LN9#Ja($@Ygex*a>N`l+LNxS~>F+!7B2Fq`LngPMf5?8NJcVhYb;%nQ?X4aCS`^3-}#BegrCQAa4{bQs8#263&4lhgstu7rV+KF_qk?$;_MTN-v5pbwT%8~na=o5s?<UmFb~@vh*6(}?!-X+o-otEn;nisEhzQ}57=H1M6Xb9h6)Y+78f^tKC72t#Ah(r!Sa&e%+78qnm!(@%v3-hFX)TDi}j)*J=)Fi+QIr9W%oCA_+nCtIIq;=!bt{JfI9IJ$NC`)pD#7Z0mXI8=;gxF+|@3fOV9E&Nb}d{Pd@cPl=_3l6^?5pZCopa5r*i<xBRhxO)=f|S)fyIz8%orx~{eRRv1MfScyIsGL+C=p^d9Y7VBlkO)lL%k`KGN5!%IBBTh_S5aRV9@mivMN*81|}ICi1COTgc%IpT`pw*43|y0P-e&<eNp_W@t5yFES;`M0an%l1nBKZ7)kC!CT}5_@cL|2uY-#z1@I}gUL1f~8W5x}!n>$pSc7U)-G8MiLyyDg2A%x>ox{q8w)Hk2yY6MJPfADt0AX%#UYJC1yDdfJvf7ABLbTctg)Jb}6`<0l<9i%{E7Fr%SpDHBjSB;dB|s8K^u9YkY0Pco?*$y&X$asK(`)A9Y=*MMkP<9?R9D%rOJJlzIZ~}HZK0k6AwF^!NkV+(QL}%hs2j8u%Cu~y-F#LUh*Vt>c}Flutm70Qu{BE9ZDI9nP1%n+z@u-4!m(9aMTx(pYiR(S>LM}db*IbuStxMFJ=;M!{1m-dd&VMa?s_`y>&EBVKMlz9n^rh<gz1R8x2Vsr8gqGz)yn$NJG)rUO!H1%!+?6<kQ;0QJk?Ba{SXf6BmZ8uw=(|d&OLV=J)7;n<DIXpwkYi1bB3}z9D2}|BAj@i<${*38oGbwhHK~k5|m|S5m}0WtSE3PRA$T57|4tPQ%w0vk>zMD`G*y-s)K$`b2KRRKNBM+*&)prwD`#>nJc{PIb2F7!2v4SAD3{yH(=l3dtOXQ0$x@91?KNU5$@{0ZvmKdqxS()B#`%hZ{V3!f!&9W2w|Q`b)s=aj);Ejafp~ors<!HRNRB+$wu)$-U=8-n9!*^UO)PlVtN}b0Y^kFKCfx&K7>53Ru}*g0}C|Whr6NSz#u9Sg0Cq>NEf)89<dD)Q!dJcDc28ME;t~XycXC)DRJZdcEt4nj@#N6_kNfVr|!0yV~M${K}Kes3tuDyjz^{AwjO0+X#x2?t55j(>>Jp11z&oSbbZRg*sN2{f-8Sqn8lu1tG_4?>aH#%(<2kF7r5sXhzQ>WCB>?P4vRhbCOv*X^^e@s2Nmr#)Op-QaYOv7ixkqlH_r`xh1pm;F$(&Y_a5Np1W9yH@e@F1Y<5CSM2AH+TqG`YCY;8zA7TVGVS1}H#XQ*Tm}ySVKyS_ApN}G=!Y|eL?~AI8K<lWY&hfOxFg%h-o70)`dFqp==LnSxNI>K5H)%{0DZBX}XnO;N88!6%0g<-S%AD;vsqUqypv!j`4aSx7$}l3O>by?lOc;aUH<#ci)-fgkdS7YWX38_g1GOM8^7*>OHG7~{Y!D1P1Z8^Kx{K{w^7j%3bci@)TYa^nOvMH8HMJ)Jw!X45FmICs0B6-|V{i>op(vjjL2Z-CY*UZ_0~h${|7&O0?|<^nO-V^<5k>MG5&{Dypp?u2p8$^lO%1>Ynou#35_CFBny5?UfsVw}AP)x}B;tYEhYlxtnx=w<widx@jyiBb@i=HQu+g~4Q5f#PMTL(>;Rrm?rNXkwfSgr4NdZlnHX%i#c1?qZo9NiMgE}m7;)2J83=a$s3Fbm#K#Fj9ObR+K*rZ4R6;VhLZ3`AexNi~!69x|=3K~cdvn7ZSXo-OgEre2#mmF20d|Y!bbC^trqcE7Ju6<}sbab4=0l7HMI1mL%62%^-KC6w5wctQ0j?ISS9uNv5$)k)2*-_N3zr2?b+0vz{>9<r{`!_FFelxS>NTcp`iTy8+QS-F3S%2R(6H{~1)M?oGXchM;1#wiS;$W00p&$uz;j#hZQ1Q&Uz0dfW?7OOY`ibA&Y}Yeh#otQz(9vBAXTMh|&sRkcpwXy}1%m<!o(>DJwT+2_9#wgDn4S|R5uC91C2+UedqlM)odD=g0)=Y|I&~TfH_22ioc6S+mX=uezrJPS$x=zSOa0Q!t{O#;%Uahrdv&&QWv*;z=G4e9J$XGpd*)q{Ry$M1{u1|c>}1Of^Qyf|m$c2x&#Iog6fMYX@yk13Fq2OApD(Rew#$|CS#I}tA8u|&%KwL(PhtD~(@$>k#l?5`-@FVA30noyr&xNi)^6Qii!HXh>zu7At!@_7#TW{*kx-dHu}BaA3_g{njm9)R=-_D%f<^}W<;{1ws7rw-BLQGcEy5rok#JSg{fwe0ilSZjT)2AwIo%^hxvUF@<uWcmYpcHW&c1RzvcA5%W3GCHmDb1Q{9nKRl$KvIRbLEorG<>j9+{mp88LZPSF&}uo|q9&h*|y17&1P0Yvk@5VK4npU%sllG|@HvRg>wxaE*Pe^!Xca0B8WSU;q>r7K<bzp){BTK^R1t9|#C<{}lne)wymA)Dg%7uNmy{R9^7Of;30Pe^~2?kU&#6X9J{U>u!g(dthTs$FT}9#Y#41ZPgJzZn{GaVSLOc8YNhWFfGuv(PeS$XuE=zXeb&&=wGP$==K9WqJB;j-pb7>61c6BO8k}qjwIOx0PQ+Q4FC))pDG4`<{p*;#1ju{7ATM;B#VuaZTM3LDQp6_tLG0wFk;KUFtFBB>fbN0;)y@0S$AL_Nkjrw&$Lh}ymv)8C;nqZW>hE?{EmrhIUPW`X@HtENg!DNvO71#M%uQA@Qx*w8p(`XYE8$f;fNanN?v4(HWx~akbn<Rg|aP#9t`TKfEKz1;AEWMEV0hg4QTQLPFjj9zf(LGu>^y=pmd_T?L?jLtYMqBJP)ezBaEuq>BGRV(G}Z3opuN*0}NL|*<qakW%jl0dWEN##Y5xuRV~$8_8TdxSoc`w0sTKmexQpjD$RC}KIIZEiN$dZu@Lh2^sllDhFvQdVc(!DDU6GWc0R*b&^=O3_^q~*Ww4@StBTjp6iw$hC{Xyg&$koIUmR|eKc%%Em2A;TIak=fvW<JeM?u3L5sOv=nP-N<L%YFvpcRF#rbZO{5PN!sxKAIxRrA9=4$~q4P@JI!!ZJ!|`xcEz;jPGFSF5J9f0o$=J;J8Ey295)zz6Y~T%~_NMFx(xa=$w&B`a8#T$WB-5b-zR4x`*Snv6Rhv3ut2V@ZT=;<~p}&>D<DKA&w&2ud<o7pm1X*6ox?c)%6f{a-STQYF@Il|UjKMSA;ErsjlQzD>DN8)-94S5`K1{|(*X*?#OgRyt2KVsCZsbhg>ZahaDUg?pL+1)_(DUAUGYsB;V0-t>5P`nDe=ayS7HLH6o{0~27?U3-#F+c~YTuffTa2emd&_9#s&Tq<kx(F`1aFQZq^X8>_a4Ogd$oouvyq2QY@78xIwGyN5+Y*sL&PZJvl1G#_?k(y*tn*S6xDVh=nDhUkncCWCMdY#oxP;?tSfI8Ga)^QvI40DVOd}x3}(4%(cLFmb;9ru>nn-n6GYM4cqlINyI9Ja2mryeYu)XS%5bm>jOK$PVs^7FAE$IimX{aSI*9CsZZUXb3LT5cZ>o<dJtB1rzd)7CEzO8+5{Ynv4LEB$RxaX#HFS!%s)jJYrot=fJ=p@6up3Ht?#Qejkpxs7pNY(nw9)-uGVh>J4qPuv*dXhEtO_T{n0<$i|l-x+L%N|pSr2|UU_bXNZ?!I%SLNgXpR2}^VbLOWy2zKWzkF6}s?NRVFF<y~-`!u+@>O|uDnvu^I?iGq*agOC9a@G9&fhzz|cS6zd$-^b9+jKe-S<dpLRx1q{Ai2E--i5QeK%oe0uPB!0XG1XeksZ(132DRR?r9(qz5wJji@njKT-v}9?T~-oE6K+1vcc5s(5JyoQ_6EpOfZ^f<D^D;Q7{UT;4z4%Bl>w!Jn;%BfRF!8?(agRo*)&@_kZdHSYzxd7El&L)jhHz7x#_8(7kzQE<QGbE=+kE=3geN^Y&x9pZC(uq$N_)!#C2|PZl=wfhMk+?^$p~RJlK25(eZOz-Y4owbacn%&^7taWrKW_nr05ls0@fPz*NA)fEql+gheF`DRZ2VQ{9B|V+>;aPcFkJD1am7sKcCZ&LzfAORR2caD-RZ=nDlB&JeecQ<)`Pj7}V_f`=dZx|l?;U{0kT{5KHjR7wXpf)=qyc4LG8c)a(qSN3N~3tn|nxC+TP=2v~W_bnV7Af6Ihim}mBp1%AvL(M&YvqLDE<FxnrOj+G>bWK98!7(H;M|sjP{cxTJ=kq*_gjWS?IgikS4^OXIMuH2y%X!1&Q=FzO#xr7Au--;^`=@4x6JZ;v;ET9BBf3~i1+;<Ni_{_eFa)ERNd-h>^DR+h#KZ+Y{jrJQ_SGJG&&UMSDbuOc`R)1rQFE0Ghtw}jsot>%FP+*=NY#zbN@Fc5uZaJyT6W<$%gET-Y}n`U{&nE&$2H_z|5nSw{Qq+0PFlvnawee`Oa+2myI=Ge94HdA&W`@OnJgeWuvBZ{gK0oDd;7gSd4B%CQg(hB)%r8=cge9%?yW(8d5M}#vdKZhsu9m%GVUhJ<dl<riA~NWiwb)RSc#L)OIwm~QQVEW8B0V6P?x%fJ9*9is-gn3B(vMa@b)Q@3i0->J7(uI7S4o0IX*X+aXdp%^tr`6Nbs8uvr1pr1$i5?xi^tZm#u}xMTRNKYpCFLJcT0ZvC4A&lh}W-Ll#|nx4e@=IKEC&=C9z*=DFRhSiCN@w#V(%t-f&*CD|<<|5?j-s0;+SkqLZTZJ(M!22ZlHW_??rG1A<ecA7$C8gXki`rh(X*C1m$$`(r>eawW!wVjXC_q4{7a}i#f{9+WVIr`aNjoqM06Vdml^kH+nWrSdZd!^I&&EjZt^Y(zzN2j^LxWQ0IdXikRDKpt(Af>t_Aqf?hf<)LeNO~+2FJ1fc7@Qj%X$<Z6IE!U+`&JfKbtPo3P#lPoeKtQYjw_p{XE|Ql03f!bh`nnN(~kHzt$QmMtt@Qc=p}PpE{zBomGUI^ivb^Pf?Z`BxRXsuX~Q^Y2ZhNG{3*%XIW!33s)kOH)}!Gf=<0%HA$pi)ge#KjuC8}OSzeqU4?nnc&&clQ1aKLXp%QN&DFVM-C?)-BRrfq)T1YJ{5&Lx_C2t~VDo1lXEN-le%r~Q(yP?wa!SK?L#1JD-dkKmLx?7uypzJW_I5UqJT?b)UY!(COj+_jy8cMciqgR9F&`I*Fa{8?auxB;LAi<u=G2K*yDm7;w-t<p84k4X%<~)V=63NT}SD1NSKxcpfO%KlbLOS?#O&^Zea660BwW@>@JFW%zjC)(E8usM3a>CV(EGn=|j=A!zSu@g}2qrBeSesnT(W`|<P(@3_Fg!D0_AK+f@o)=>gBv6i`wnhP(+f<^n=a<rZF$+NyA48qAF*UZr~+s0t)a0lEQgGyioKybS0;x<Y8w7kbdFp4Y?h|vr;w@F=_xOZFyy8cbHk?36&i9Dypwm<E5N@uw|zovSvk+q4u#1x*O3+$a3DvCaG(B**D!k>$ZN9@7>2}wGYwtH+kzJgk{?p_kf-cD%QTGF8FAQ9?K0F!E_>=pF{*TiX~4S{@dakoLIYuFRTG<YfmU;noRI{DmkH<Ahgk=35K5F+G!v4IYUVIAwG_2l1vNj{dw(dj!B-q*-rOvoX~$40@bk>?MAT`&wq%{xF<0WJ%{23FF@wwx@o1MqsU0`!NQB07QRzl%M6=7Qm3b#pM_~j;7Dwv3mKG$=T$we5a!5ya^3P=Q%F3uQU!OiDmFXTZ24P1kDw#q<Sx<FHKJTS-+rtI3EX;KlJjPU%W#e<>tewL2-dz<K<^5lh=AjQR!({a+He_0jiD#XZ5V-@D1k#v648>{C-HpYwsG(Axui6X6=hOcO&|@XkF;{H<ktL`NqYyoJ@5&7q26LjT@bQ5O8OMRpv~N?Ha^(#O6EV_jwsN*vMoO$t_cH{c*=A1S&$|#W_q$VSZ2v?N{B5RX&f-gpIBre%#LC*`z!octVDFtkcffNi8fFGhf!UBx(Mn$ItMdZ7<Nrj9w+3Msu`D!$>LxoSw;BVtzYlr9E24YAN=0Ii%L6GNv@6%LML2G`FX;8#soZ*%CZ;WV2novuZA7r_s=};VWRff3;FnXsXtx|tw{+-{s0OE7(Ue<;#2O%8D)vlkas$CNe@sM?(zwe{L>r1lCjL0DxkN>~6$sx301V0W2gj+L8T3e)hLpO>Wq#c4ESmBs8A(+u*N=oBQO#Hk%lIlHc4~^v$x3>K=W374ihCOpnzI2!g;s8W9p*n&Jh(Igy0F|U9>g~m)R-#?^3A_{Av<w4y?^Yp*tGP@n*V1fP`BuAIPcb29tf5WR(fu&CwFgg1`?DE1q_|tN#W!IXVW2pD>hXOVYNsbsC1J(T2j#5Jf!=QDa-KE@2nCpq?$z>5Zu}@wmIB@OA83^91cO~5(u>|{@5*dwXMEMjM{}q3Jf5{Z)3W+HX|gqnIeLd8c1w)X?3pr`?Wh@*<&biYB8pe&B`_56pmu47om`f+c5O(l_!GA?9&va>}Nr+TNd9SnEc1l-B)%Rf%l0m|J6-MD>>rM5UfefbSO{nyaC`wcLFc-^F;YKa0?FZa<#Zq{g|hBwqXw~k6+rTyC}Nei-}grzHd=WNVKEy7MI_O=xY;|W6k-b;{osk2?~qcx40D@5{Zv_87$^55?YCwWlsk#pDGvIK2R*2Ogvgp;6NIH2@?GN)85HQPD`5i>M0tDq3dv!-a#*nMD?|IFf2EJu^4I%TDN?4fzzrEyksrFst<$F*w8R}cx0u|F+OjLET%}f90by!H02@Zn5X%-fdKshm9Non=Z%Ll1ZWZOl;{RS*%C|){8^1`>4i}iZn1>0J)Q4*DPudM)NOvV(6XeAbT4Q7Gp8(3nAnh!kl5-kqbkBu4vzTq*VAZxE?^jE|56}O2<8g$_Np8e*G#UF-WKkAm8X%v<vJ^ff$YhM+%1$jXF@K|BzLvIUaUvIT9aFA_uNiCQr!4aqZ>uT46{wG0MRpp=j&`5am^d10xkItwANV4V~#>JOHD-^Xvim1&?BW~OFK~c&?Itd9=zp0MS2hGN@ZCvBx+Th2Kt?!I=9E^g34B7datyULlP0^QiDe}M8NGY%R81V)k1lv?Sgwr2DL^azwd^kNDzG3iu*9#u%#5P@%<G#(UOVG${5^zc!Iw=#eQ7_=yM`r8@dxtFm*_}n}wi()xuTcTFE!RR`DiH7@Ly(&>;)e7?-CX#T(@YYKaWMdxu~R`qX!iEhhvmOMH+g0rVjZ>{=)Vp0srO-U@d3$tN$k!1}UB8w<eurE)wPvfz8eRdf-KZLbU@v!M^7JaU^q<bkhWUFYOTaeVWKD_G8ymz_})5;g!yVc`of!V57Yhc8-~b}bQ|yNDp$ID^<oRHdGRP?KHd4P5Aaq@H%9CK@^Bzv=}+U`L91;92;k=hgsko@s2hq4&d1m>2mnT5s(YYKi^qrHP_j4r+QM^fVnT`lSzs>vd`Bspu93aS)gXZZp$6p=t0(&&K%MKL~1Np4_MyQ0`+Y#t!F_VP0oM>2T#N^py6dHlQlgh^-1!H%1TD#%ILFe%B7tYSfRxdL@_{Hqhg^DOEAv0D!{BDqr;~h8syhOiH4A!M<HE3yZAuOipiB_@#<NC=u67KnSuanfgCBNzo=FMA2ZVQG=0YPK9>&phICio*o8e?Ih`If=$tiy1zDn5AX=j9dS@m1d%gq@miRo5kEwiD<Uppnz3@OYoZHuK`(p;Cj^d}$J^~<@-{e5)TkLyz`;{N{6kAx9rP)*5>g_`Z|9=Pdbq?M<d~0xfr;XcH_C_NvU#x#|J?{ND(4eVQyBQP6}2XIY?uAL_a5DJX<{ysnVW}JrmA9^Nkasu`*+GGNvcYZ4T%s&nf{pd>A*_IuK$h^v#w{f00O*%&_O1yLO7lhESj6Gj=gxIHr-8rMe5<n(-XjDL0SaVIGaDd1$vp`t}<zF($EtU@yce&s?BL5`y_$3M%y)^gY~rS?kEC}rnp0aVAxO#eu2PI(JKAoZ;fByi6b16d^I`CNrmmtKAPl1&}7PtK$FQnfIbJIho1w$gXTfd_ro{Yp7xhdH9s_viW4;$4Cx>pI19Q#>CbnJe?Iw#+Pd^s*9wymiw*)>3YlHOZtV)koTHnFc6E9<PMen9MnZOaw@u?=?7;K~4wirjIA>4EJA`yu?0FL;ba09caStau^L?M<oIdxu8?>i1+IO!xwcZgdWJ+5~Wi$&x_`h5gHS8sNVDrM%3z|BKol9Ycp<7c*rg3J=J<!!CIKEDLs_8?!G8P)aJ}LQ<E^8|ds*v%~9eE&i{+D&2^F0U<Go_ee+Qeo{tH&#f*%m)0*913Y*)%@RNI_{V_44ymx2rpZk?>N&8lmOCa;1L^X+x;hT(4_-xxn!>(9<^`zGQZn_o3D~7d2wz`r?=I=Ns*v30{Z;dzpclL}NsZ$86B9gXP#)_jLxkNdURfEx~b8yVKku;cfvaPbj3DE8noau5PZ;JG(yGCcnV2@KF+{1_LNDhrMTvRYQFYN^gyvxg?Np#z`9$QWx_0NtOEV#=`_V)goq%rq4tahW&pnHK8bGvvzi6oXD641p~o6YRy$(KUc{L!9~8N%yF4o!Pd4o7GjJhtn~64t}ZW4$RJc%JJ&7bDX^#Sz$Ts<kbykI#z_LHzK3X;di5_!t<q+*Zx(2y?`xNn$kE98aQIOuGh_HI*>F1e@dN!@eBX>bfjiVNj?pzCMFKmta&QO}YC`?}g(x@thbX6-4@(zt1?s5e&MlkTfd#Or)!XynC?|1QC~DW1hCBqYIJ)|^kv&^kFxAgpJZry1Z2S`k&um}R@$z7!f%!@Vv>GL8X%A;Xi~&Qh)3y&wL?_cc1%{f44zLEO4O2m2C%n*u=29+%sG|fvxcIc$AF4^<44mVuz@{bPt9TP<M_cAWh_?->A(Rf-eU4gkZQSH{$C@;WgaaHXgyXnFP?>FITP6?ui_1~eYPtPM>*U5HxUU!u@`6(c53D24BoPp7M#J(J9ZN;H#FGpflW>MEY=lSYH$D{dD*kN>Bp9^rfV`tkB@@3n@oQjNh@yH1KYL(Oa^jc3H|BPTgvm*4+S8F#;)hIJooq{DGoTWI>=0p6V+V!$80~ryTXp|3k|)h$k|s+#IuUcBjW50qIIvjK%F^K!t?IG<SlhUG1;j=)mi1Z#JoVUud+obQov|tr7Uyz-$hx@+)v*Yc$Hl|=`rxe*nT7tPL9^Jmmq=tiq?$<6M;2?e`V|os8P=4PHtTAK2JVQZgGtodXqAsQm|P*E_y)D2=QB09H`xHYm&`<3W9YRofmmR)!k-c=7iZF|rFKp_7Qled3nI58BDCL&EA6W_QbacRMQtQENyPO;qCWIVL*<(s2YK5&t2n(pJ<*cgH#V(d?=&0#$=5*lrzTu*MICD~<8Uu+qJOrvWQffYX6hJPTR`9Tx|eNWi8%RZdXtrAbaT42*sup|YJ<yVISRFK8yQbkTzI8ejQP=hLgE}USrX?X*@WtI?Cm<=Zu+s)Yxh{XhhXqIt*Jkq5|*wR7M0z_|7*Sz^a`Vhqj0a2p<Soai0Y`~YvRktChgg^4EWc&)07eVgy{*QV=;u?HmWQxH!6Mn7GJ5}tWc)k#<|~9(h;iC&r~)a<Ya<^`JZFSNq80pRM3a_V~=#@(Jk7zySZ+D)D%|R^KP3W;B=u!JG)nFl;xjaxHvwn?5Tvjov4fJ6Y9&~C#wvvF!v6*|8^hcQoErCKWh)(ohE#@A-C>ZzlXiO!L!gA)nSqk*>%;=qS`s?UI|wE>eoM3&FixuR4a+76Ife>wE$QVD#7Tr1bJ!U%S2HtSNg0f<uUJcd0cl2?{r!}B(1U5MY>CiH!`zc>GR!wDyZv;s0etR&Qq!FH&`$FCL|&kP=*j===0SAZ{=Ct!mGKdi7r06)&p#yrr}o^onX!RWx+Cj{Tu`75KootdkLkH&RrAjmzHU(B#tlG_ZOlsL++<{{vu=JVuRcF(vNy5RicTVwlD-W+{A_AWoF1majqOigEqaM^a@v$fba}kL~2}w@K(SBNMmUYvE#7x=au#H_a=~oRIO(t_eG<-hB8M3vP9)0m6VWROv?LE81=mh873(T{LdJbSOF1`Qq)pMBGYy4n)zeJmSAa$pkeID)KP#P%b>+&d2NyAgw>9g_uJC@(LhWXm#h84U?z0N8GiDJuwG$lQRVbC^VuBL9O!w>7_vb)?zRna`VPMor~>(OWU*Y{p-XKCW!9!`0L7{));ebf*qi7|+WZi0OoF{4a%zMP@Ey$CkDa9(yX3AjexvGQCa!pIO;aZyJ-nRn;d7|YrV`ZF#3vg+j~F&5R2fR^6huZ$u`i;4u$w_KnNenQrYi17``&h&82#0?l==Z_2Z4?-M5W~EGCdJmGSunnmss*2DWJbJi_?5I!A&~0WG0-%K67CqnD86Wb4E-zM6gP}D|)WPHrZXfY(#xV0bkzEZmm%P#_w$in2Cg<4OhQT@bJRRnODR>SVav^_pjKcK3k*n;TiqlQ5+t`?@2A66Ty2AyyoD=imV}n4@DN>C^B)&$$IipTY)fCtSSD%Gs{dfGpJnMn~h&WAwMY@+^bZADW~CRmW4s=(7{psH8U%qW9ww2&t%Qw)LWLsDcr$>IVTG+6{;3tA@D8ir+`_u0t#v=!J@i++)E!kuoClDD;6PY=i}zT$bf__5QCw87_wyu^IgbC`2%6Pxf&~mF@W~lKOHTOL->J&ROxg-FZx6j<G1mEwGfrp!|RJM%I25GlvesIt?cI0QN?bn3mq47ip;>lr|Xt(MnN)tS(zIyLL>uxv3#_!8xEK!vz(mmFBa?@B;wRceo7P@EHX2#^n}y6TRA3Izw-XV1Kp4I7ZaBmHrA<zIZom!STfdRUPWvBZ}AB4dcDy=IG+#RUhLGcj!#^yXu1-67&h45xO(0n2S`T?wrvZiW-bvhPj?C{aBp*hcR2J+R~E1cnjaLaF%+6Av?~vYY=pKkJ+R>Ka$@YX>^@A?d~L0+*p~5k1tTc->OuTCf#hps2<G&?NP>{5b?yDN0fq|VCggk`Jay1EKQkPGsaQCikr9C{dw5uX9L?n2Jx|c?TWPGF&;2(BQrA>sSlCbzJe>`-8C5Zk7qxtF;rwi!uvA*c&9E$jcv>WkbU9AlR_<@Gk%_ZZqc}iNlVh~Ax(_WXS>;btivNLt)5H6Y*dMGVXuI#B6x&CeA%;@7$6|<#!qDOydnI2zvpX7$C9YU=CUCOR|K=2b;_}1b6u|qb#?_qDH$&lHgvN~vzZ5DJYP=6^LoMN309LRv`F&DufqLEsFA3^FhjL7%RwR`kSv}EXMUFk8@2OtQ8b9d@2E>3jCi3nB>ZvWZ2|Oz2#PW8SnDE!f0tH$5y5y$M0A(M;taUn{A5hk!YXWUM7?ZRJ*Czy1RXL7r-_=@hGa*bsmF&o%aYWQ}ahcL637p6!NM{Ng>iS2yCy#{=rv3ZVWERIx@+fF!zL*c1{2{mLNJK&Gc%Ss1eC3g((06)b{>~x}3~&!~wrlDV*au;$3X3;jhLh`C1Inc&Y@_L{ZTB5pN8r{N1LvnVUyQ_0=6u^fl8m}G#U{X;=T)ymNVLe<ZFBPuS_1KCj4zY$br&K#?aJpPcAL(;Vo761=Kv%8qBH0EkzTD}6@*juhxx<d`@Uxzl39h+)kj(GVgTf>C4S6f3~9)#O@(Pt;<-!i?5vH|;<^qb2?pQMo0stGZ?{M9y2RW{+N}Z(_N=O#SW@|=wafUqszPw|ACKb}SHfVLNe4!^sl#(WGzCg~#BfVS-ad5kC3LJ7FHAyR06$LXZc`AKqZOw7Y`*pPV=^^>Dr?k|2w2gbzZ3h<y3rG$OLmJdfRAw;WT8^5=FVe(^WSf&@0~H&4;7i~#ZecjFKbl<wgvubBZl2roAxAD_D^GP+eB5AVNe743xSs>jv1!H^ZQxTO6&cD;Im3&)*a#}m)@)K-Im%UA`aTx$pBt(3knWWdfUd|MMi(F=Ff;FX>L-lSWrRL7b!*WV!>GFdkl`*?K+Q9yt}cR84x>h>ds?iiFK;g1-QhSG*V*z^Tseai8qO3X@~65;>Y3TX8}O{%n_8vJf@Zxm3t=@&a#tPY#@K+(u+R}2GdZ_`RnOk2UiCZPCHDN)1^C<Q_s7UmaP#dNYWR88X<R!-0H*-3X{u}zwsX2yf$8%RIXG_(p(Fz$r6*+)qb=p##}0_{>IKA#4_7MDzMdJsYMMa-jWA0H)IX$!GJr4)>ge*bN1<Udm7J(G^zCr)lrc=s@xk)W~P^Y_MKWN@XraX=hxW6z1684Wh+!v;(txwpmtWj_5nM2*67L?s<B51YH_50DlPqED~L)as$$r}*sNBzPV7LtF1xf3XM?acYZ{J&Fczece6%22w1k}Fo-Ge>m8#E`mGa}{LsdXvD_E?F_;4@4A?{t*l*N4;8M|32Fb+pwKLp4-ShC{6a61djS<tD`ABOKZ-tf`DA>VeqCSnnwk38V(Vd|vXgtn+18D8_7dpfwrpeg0mE`eLsXiY4gs%fdLnEnXv5G{sq1)$KOt0N(R+w;Fu>Cy^!p;YIBy}y&OJHl3~l?9VpYIcX4G<w!9=^d7V<h-0g=jZovp_GEAj}ZNa%5A`w2haqvvA;j)b7{m<&Nd2EO*pxYVx8s25PkXZcQj~G9CS5FGR92r^$2`#(KVq{TZ9AeR;gW8F`w>@iq<E&O<3z~BUVa|Rt9xvC3Tk}Q1FTh7XDhpcFq(ZWQcitGBc3;hULn?eje-c_4h;<xc(%AA6DFx*U=lIW4iC!&r*vaKqYHsylD?-!|A^*I+7<q{kXSA1vA`TQZD5tf-XM#`r#w2f6Gy4EijQNg|}}#N^!5@Q{HYr>X*5uvjyJ#E&-iiXqE(2eidv9NUZDO{>73s4xM#6BUF^h(8C1qE2<?m`p8GaI^{FBr$r7$2sB?qz#bJzAWY#11OHcl^0TEkrXod76?166=K!C1D>)>uQ3NJuM2}8bCbcX%)FzoBR+e`^A3i1-hpBQV{o)syL>klrvKco}cw`DyOwE`qfiteF&Cy~%7HVAw<T9N1UAWI=38CfCw9Q#(jvny;V(wE0^jJ8&2<fwS=Rt7G{_po?xP^9Fb(VGFhX_Eh^NHFWosUt{VLJg6`(2^l7(c*>44^>+9+)4PJ2bKKrpVQBd0DA2clb}`y8wnYKyaP|=Z4#|SO_Xk0576kMtA2!83e?#Z~v#7RTeb{9l}!`*>BM@1h#!*z~sh|C)q(XGdGQANlP@Yc<067Qkqw_F6_LiHm%t#fn=NKobjBh;PJ6>7BiWn>kL_7`{bYo$d4L;KQK7P9Cz{jdvXw^m|$y6nYt3xw-LoIi@I2O<Ic;ku!JNr;cQ+K;*4Z)r>)j^7vkPaZXi7wTzBu7CePrnMx1re7p^)AA-JMarP@eyIN%pU4R459>!ey-E-Mk3<0I}%T}(dF3R37*3e1g-PRI8vP{Bxtxc!9;n+!4;iHZ=AsC>~cw2eY2vP<OR6-V&W6!Bc*=Z=J#03U*ndyM~U$cyvXWQS)Bx}NKM<V-NSxT3-iBb^sdiXNZOGX`A}PN$lm<W9bEeE^F%!pcg~1mH>86@`5988e<+!<0p)yp;LMb`Z-(Lvh;U)>GcBu(OB+DPI5p",548718),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47526},{"Guards",16821},{"Convoy",11461},{"Atlas",24705},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",13636},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",55882},{"Dynamics",27658},{"Geometry",149141},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89382},{"Mix",24138},{"Display",29357},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49649},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",110370},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",56666},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10307},{"Works",39053},{"Auction",20758},{"RoomsData",13994},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
for _,q_ in ipairs({{1,2600},{1,2000},{pick("r91_bolide"),2300}})do local k_=q_[1]index=k_ spawn()straight(0,X-640+4.6,q_[2],0)flow.protect=flow.time+99 flow.enabled=false down[Enum.KeyCode.W]=true local a0=v.speed frames(3)local g_,t_,l_=inputs()report("PERKS91 inputs",g_,t_,l_,"hold",G.hold,"cam",cameraMode,"garage",garage,"visiting",visiting,"step",D.step(R,spec,v,1,0,false,1/120),v.speed)frames(60)local a1=v.speed down={}keys={}down[Enum.KeyCode.W]=true frames(60,1/60)report("PERKS91 gas",Motors[k_].id,a0,a1,v.speed,"gear",v.gear,"y",v.y,"z",math.floor(v.z),"air",v.airborne,"tumble",v.tumble~=nil,"cool",v.cool,"scale",v.scale,"accel",spec.accel)down={}end flow.enabled=true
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
