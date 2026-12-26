local PART={start=true,home=true,entrances=true,save=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayerByUserId=function()return me end})
ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS elseif n=="Players"then return PlayersServer end return REAL:GetService(n)end,BindToClose=function()end})
local MODS={}
do local E=REAL:GetService("EncodingService") local function b85(s,size) local abc="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~" local rev=buffer.create(256) for i=1,85 do buffer.writeu8(rev,abc:byte(i),i-1) end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//5 local out=buffer.create(n*4) for i=0,n-1 do local k=i*5 buffer.writeu32(out,i*4,bit32.byteswap((((r(rev,r(src,k))*85+r(rev,r(src,k+1)))*85+r(rev,r(src,k+2)))*85+r(rev,r(src,k+3)))*85+r(rev,r(src,k+4)))) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpd`l{0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3bM9s-I0aW6!`Y=$@w#OrBGsl^7*IGqexpF+VEhBo?-=r8OERX`v1S{PBDD)*V`yg*PW--3VjHwY<0iqIq@%M9iNuq=XrKv01h1IYr)0uhUz|76f3Gno;w&u9`BCX-5WRd|h`WKcw%;<3QM%!0o$kyZT06FXKBeg9AQ{KQiVtLHwDdah4ckTy%tX2L^wXoSoOVpx_Dv5W~v1<vJ4ArrN!wn`a0rgHMhZFF!j7L`!pXshn@pp&bzPrZYBlz<a|Stu1cws!?hRH;NbZg`OJh(y8xAg#|l-$voYWql<GfN*%wk=*croUwa6WX$)D4-OFt{dvJZAb<f_Kmn6$t458yMz6Dlm^x^PI5_ICdiKp<HlYoa5c`Qu=n5^EDTE-1QLGq>pomf4suHN0$fU(WA;vJ?ZC~$9eL5$<TXOsy&+GtEaaPlrdBs}RdLbYjG-OHXotDaQ7V~Q7ym>kxBoiE5EL*Fsbz(Y!&V1I0hX@ZY<)NYL&qo9ZBopYv;n?W4deQ%fdhfmWnX{#!P{xNIRDBCEL?-6jMMNA95fDIFkbn?@^0;*COW{U;i{}ES^QhZ#0Xd=c8!Cg1;0VpJ!)?F~H39;O14M&^{)mp;hy)4|h)4r|G2Rj!B8V_JB$#(sy6wgr0}_!5KI8chm0w8&4Uvd#DSd{_wWbHK5RpK)&HQ<lT+8slVZwt$;%VLdbKaL)3P4PV#QN4w%((#~?5yXuTDtY|ph5%)pDU(MaD^9mP&j(;ok9k$(;N>%&)J-#<*!EPx)b6s%vu2mdcgu591eDV5a1KBU><V45pXzYUZVpNz-drx0V)z45%g-n0`ZRv92IbY1P8}GqQ(#+4yfL{#>=W|5)dA&u#!Rv%s|mGZ>|~F$#oEo2PA6-+dn87!ueWCD~0=)OGF^{q_*O(6hefEhztRR$8ToEcWSHwK`4nPGWl^>kQqIa{Kw&4r|ry&yOwgCE1tIEyuZ3>-+Jz09OhM;*rUVA`SzYSQ}@Z$Nxc=_dQ6ws1Zy>LK?WG000vk<0S5_=2nZ1*cra_N71#g-Bw#@V2^<z2CWutpc{t>p0B}68fC*TTfC&-D_E2+IS~aHDR?KI;)8>6^-Sg&qd7aeGT?1Icx@8Z!_i~lcZirteqqK8{uxEG8Y_N=ZXYEaF#>!mchbJThU5sTaDbX~;TI18vmiNK>+_mk_dLgcq+CE|KxDIDYTkmeyO8W$<mF>Z8i55;}r9!4xEGG?8SQ4x;Y`EwxZ|U9A=p0i>CEku}EBTd^hUN3=Dj#g9<-7JL89OEv{o3dmagLKE!uxPm32~mVZX2!LS3W26s_sueh~d=E$<%x24OLVc1%8x@sWe$4OSduuvN1Cl(Cl0r8XfCrf6k{uWyjc58PU(jWK@x(5>jd3U+P}Ad`=0emUhYxX@@TJm8^Ed-EA{<;G!_q&zG1^=~5C3RmjD#c_A=w8Nw24S)&tjg5iA_@)XI_HgXrqZJPAp6dliMQbuaeLt_Ry+8&hE<fKgNo{t-8z2oxWhDz4H>a^{>Nu0+4Q5N}*SJ~WtmWOd{nVU*9s#qSQyzY=yqf(+;KHlKwJ(Y5M&jN)WWr%b4PL1MJ$<^p+boU}^USmO_!xQGGojS{EaelYah$v*xHF?|nj`AvNdw8;-`=`tvb93bJ&9CpQG-TP_FFx~@Dz=HmONzx~G8ctHmy&mJ?jeDw(66Pg+IJg`lRL4L$2ESnFXC&TYYjS_b-B&IRm;0&ypYT5Axz&VWL1&M82bdHP>rDqqAT9suNk_u_^(I(IVsCX<>!-4h(+B!euIIL68El^FlR~M+jdHLC+JYB4EecLHq5z%Pzk>K__2!ceLOL95o;AvQ5J6u6f=<Kx+tKRfnMy-Wgz%45bTjg^Z6a@6_r&w1gpfX@)*u|iwH}r<@?BM(n+QKT$itWG8x%-C`|e(6Y-UD%2-uZRsZoR=xMQYQ8ZV3FoW~u5{5nlJqCJrT`te2sxmAg+*Zae(I;HBj=I78CA*8~VpLTv$_$Ch8pJAGt15_-k1I5BT9TVqe2rR>T77yt{d_*35B1bj|8X$GHd)^%%W_!;VwuQQRaH^qm7$=!sF!&lg?iWnQ4(goC1qBuZe=M{{HtD6_dMpYGBI;lre##5B34yY^;h*2>aR*wRVaun6&yUMN7YxTs&O(bj{>u|xY#X}zcN^<<Q_PvuY!ZtdW}F!{lLLja9}02odN^`Jz3@fy(>B?+d!o3IU4V~Ep2<$m8lqkqUSvz5cPO+ROjn!4mfD-1yZm_wB8+CrzCxq%ja@#m0t*5t8z|mC54vKI%RtZ;iNBS{oHS^IUIKS;@;0icX7_G>yO{bVyjG>&Tr<t(#7RMdMfk1fbU_Jvy?tPu~>Tj(ZA?kdzTKmJV+teQhTAc@;xg#)D*gG-PD!B<|uDZw|o1<Yo~Phj<i2&r^jc!bi4GjnnnnnD9n=zitAzkspv6^Zk7@9HrCZFTZ7o$>a?8HeSEAk@s*KY(PFtg*x-g=ALjUK@68BIX{TC#doOaIX#^jg&x6sO&2J%e4N{8B{{6c~>mH0-<8Mpn;Z46{PBoV8ZQQO>gPd+Q^hGY}cfqJ!-QoVy%-MI%<KQ^$0XG{3ZFVi`<Qxz1mJkrg%Bf>}-g4S_^v}m<SU&coi72m?Q>L+PF45uW;-wRW(LDu8-*`AHZNxyCP8nM2Z!=4@_0B|<@i_?!E>RX?)+@lA)1M`(=yH}p_mPr|4#F;eqUzs1a%@>EDhaW#f5-n;DnGw2tGmSOgW1qrbkI*!9qSqPQJ<B|s6L-8x-c*qwo)v*`YyJPl}{VnT`9SGW9PGueKas?g>91bNGI1M1PPbFHkeMQdq($|(Nbwr2ksZk4X4cV8~cQ0W;9H0*AMfi_)o;frIu3!Jf70Z<=_2ifJ4TAVEePyn#o+<lfF>h4YS~VSi0D;`a;>;)Wyaf4-te~EuZz)tntm(Zb~JPKmmjZ4iFkpQ1jlGW_#_eT-Tbd=5K4pS3lmla!hmHdRLg1Cj+WpLxZ(^3s_^NWyxs=9DbbJ8Z{NV%=tN;bpfrUTDo_aid)_FmGd0cD3^jot<wd1A-}B{N9-&mKRdf-+jr^r@1^|Rmq+FQyU*FVf2Zf&c>09m@+vNGawoRdcOhT;bsHS#e6iIw-+bYmg?XH|>*+UP;DCjJl%jv+!eeBdIo}VJ<H@i5&9{!+2fXi;*sE*i8&gbY)|}tFGsSmjT=~^|GuWCNs>WPreHk#`7GKV-b-?&)c_n&hZY}0^W8GkRzFB5Gm!oGUv{N|D1!iRaqmbo7(;DTXMOgTqzoU?0nMCNZNu{u3Ut>iAjOE}iCQ?2k9uyY692J%*vU6{_`Cie%Q%+Est%rvS%Tty`iIGyBd-oWIL)}M~Zh2fGvr$~7>6EVVeEMgiRF2{*s)N3wJf-^1Q(WD6Xs2Rzd5lf;nD3rSjK1j@S56dC*{`UAjfH#^MUMu(YceRDe|W`-iJs|w(yM4<sTfdH-C+SUpZ8(919C2KeklYZ0eNl$$_AJyvZ$u*_u+-KK0TeXLnb$=oOp#aOOpCun+&lW?drV(YdQXcgaBMn*R`<?qD#wY^ahfrGi$DGWL=ZJv-L87E}*0&cXe!V>ZvD}RlKa?VHFrEtK$97Sif5(=h~~!Il5)rXeN#30VQ6NyC|PtRjx^u&Y;mFQTsk$$2>?{CdQP**UDETXb%IUQJAk7AOizK<S+}>A}F&&%o6*5W`P#&E#CF2>xv$a$8$a9>6M35bzaqh7^?HA4ueD?hKxwGJqKy)78TX2&QrBYRl?jM8i;8khQTbOBCvX(k7Vc>LzI!o@R3%1r{g3^BhBga`Fx^xQIA4V5MmUFqr?kBIGpbp=dtU;yFPI9DE-1~{vA_?c)mm9o7OZRwE~yysAQCkRVAYVPyo|F04O37Ph}#RJPm^|lpo~7%hkyd1*BjaWg)4IG7Jm|2nYZG03-l5!P|NvJo?-wGobI&^tC}7UPXM04+zxp{SP(;tHnF>)T!;qyaNuJ8)TyS#HP2C4}OaycC@i5^03D>9Rg^8aic&h++7@GXM<><Oy{Fk2g+yO88YWz3>Ka;O(%WkLnaC?sZRtbfo0nV1^E~-+>|g_FEdd4_5#;Wyry*4^=+_*`?}qO(<|4S%X&xnVfC@AP9y~>11QM;dRsr?fZ)P>{zdlJz~*8NFer2`#Icuq>P2FYX<(wX*G|;J>vATJ7d$}O&KBYD({$bv1gu~atXYFvechwA6ZF`1gB#_L%EfZ-1^77CvEES=QnoeJo6mo_t|3RkgPm?=#tC$j=TS6V@9#+x(#hTVIVC}r-1+{Gds*6Qpfd85ieq0SfB8{?StNJqx|Swv${YUULc&1*5v|82%@C8BtBT09kdGG$rupMcG81l?O_&zs4ta@&oAVGSFINKXOcM&U6osQ?g>&*|*_|t6VnQ|g9#vR~ugg5C6rgj@;#~EGuP!AzD-#4c1cs+7@tTU$y-nBFdDv2x5s<mI^C#EIGkMX0aUsQo(?mW4-D^H_sb+NbO986z*lxR0>lz|@CEb&YIJ#V){(u1S3YeocHO%h<y5Qaj$6QU3^esV^5;#FDFCeYZwK%LcbULSU#5R2U<I#a^is@W1;2{<w6w6wjcnG_}8e3LNfQ{x8oF3w)>rRc~FF)rAJ&F|m484q$`W8<bm~kWTm4FFL{vIn%x_LGqv}_cZ(VMJtgw9PVW?ylwI}*+-R(3twERmJ>#)W4vX=k*ue#b_T1v&FdyX&HJqZN&#!>i{6oA`tVM+4-(-D=r^OemK5B_Cd}T*eUZ5Gb+{JORuHwz<sUgYKnK$8}eYN<!QQV)^$yZh2e<+yI-Ubf<OLu6fGC#VZIq&lk$+9jgfDSBvEX5(-+C?dwoJk+l~I19t0nir(pY?SDgW2sE@_%bkk<vpp9sXLue;H|m_WP?WRH$DD+HPuaGzn3&I5o;j`?Fo_?NGL@dInvcg*AAa2p+Bm7&m32BNldF}$#ydxp82j&{7id10l)5nG)m(+qHN;wNENm$6aQ~@i@KL`9Zu^B+PIy!$ds7gf5Dmo4OTt~C4Vos;6oGvBc9m&p9Ud-Z?ISWz4%tdQ)r`uGTuoC$3*UwOOVqWyzYin={~?>k`A>KZ)pg~;#ikorjj-EG>k}hBRQynzz!~q#VUqPBLSYOi|Ml%bYDdml{LS8Kej^sE*AT#Rk5QEs-e43%!ASHt!o?_YHTs{<CV@>ade1Bk0CL1RkweHi6|~68AJ$y6nHQD{BSnFNtMEVQsZY-^H-RvXqnACo1$#V0jq)Pn=!fyrNf`1EuxfF<bZlCW`zqv=h#P!3ui|M2+;A+?@N)IqhL`rVDqChf6o5L+mQHV|`J)R|<m#_*8Qb%B@W~TCuaLM@7cW;;=GUDIPT&(5Uda}vvmek3DfBK!ON)Z4*W%T4bkWF=XY$grmll7^o^vpd=TKD9vmmUbrjo886(pmw4)@%~M;X0r+sA_RF|D|Q|LRqlvR|ylHa=nQTLbpA9A?2Swvc_UxMJ?7Lj=$WZ4O6vkK+`|A7o31VjPc!EQSIG#4gXk-Hxf2O(YzQnZJ2_A&EQ>XZD!*jk9F!-IbXQW@AF8Yq+E>Dl&Na3FdbdVEe2|E)g*a!CY0E9%imO91)$o%+gtWD2tg21m1iVe+fb+r;eaIQZs5E_T>g?s(?O#YiCNgRSztJXxnBquA3pa<Os0{%JPG3=yLevSAYD9TZOFQ)E5Q_-y<#Q*R`Sp^LJ>_&YZ5{gL>2N{OmEL0CDO8Cci_SSmGeO1KzpiEf*>f+xubi5kxxS-?pJp_yaahn8<V3Z$|jjA&c;%822y)m^4nyjO^+ONcu%3bQKVVgko*F$girr6eB6i_PBrimPP|((foNC%))?s2<@~S|AbY|EN$3!;Dvc-{>c?p#%(77-Q>nnqUlEFyX%fJNPIW0h3k_<b4`S3cu$_Bc2V@56BSDa`d=23)rgJRNoktT9b;^g+!3$F@T==wp8pCAl+)<5TLS)iV*~1aP<MC2Df$|unixM7NR|u_6<DPs)&4|sNr=#Kn)g_psJ{+~@nmY!v}1%gbZ@LZqwfqG9VeM=X_uys>-5vw(#;Ga!mT|3BQb9irWu^jqVHQrx>UrgM`&bnaf0$#*oQS=MjrutTFxO{wuNIskyR6g5k_u@wv_RUc7;aHuSuWy4;-LVD+GGL8#0<^GK1~FIE_ZrT9hrtxI;XnAbHe^d@U_{2N3VsE90d)+87=jp2sg`CQB$i=R7+5Ea@jjAYx9-aDa&h<J8JDj}S-)L-+$dic1N{U4Bc`d-XeYEt5RT&C@*#oJaVRfp(=99rsFv8&j5cNlG59ARb@#kF0y4I<qBpFxIz2{O!9Cy0&i6;E-akGN--TX>+gM84$n5Ra`=Q`c5MiRnJRmp%<>SZ4fx0ex#90l+rU9wa+2!tyIp1+)k4XV!uhS%6B}T1tswHL#VSK04+hth33;@py3xhKsiz_P3J58KBy#IWW~hr?@S<5n`3Y4``h^YtfA$fw|rX_5d7?<Li%Np`Z1p!-=f2fK~$vyWs}%|-%Q^eb|R?qed*JyC|?i`n!%oto2TU-8NV9VpXivLo$t(^6M%cS6%oArCE1Eo8XM228}EN!OnG@AVIOv6l#i$^ZSkFIFH4GtMPMyd1Dc4H7k3>v5oCPl9{=?O2OD1*ib4=7?@X@=x4~<VVB3Sr?t01nuKx(-)H#B$zLpA;m}3}CV6z`sZca?ErnNo{-A8wD`s7ubiH=7OSYxNitkSZF00{q2imn8%Ca5fIx3G5GzB{Q>qsd2Hit;pn>4i-Pn*_U4vyf^HanF({_;X$LXM?>-3SEJ}Dg=<dXtv~eE0xb9QAS1d381LboP?uTuzhTEq_bc&F=n0qN`g)Z(%6~fqZ8Nv8KzXg8-k{Aazm1Sf1Xk#3Zj;{Ar?bAP#cVW@F9^&CV&Ta*#iYuPNHu~fYW%8CeG4|@s{Lf>4K?@KmCZ>!Xq1ZmeB8%3Z|t0biWeb05}SlfJ1?>jVz?y(W87#zS4b{M5laJIxe)gzVp!h&Xob6FsMp}W{Bb*iQbV`=AtroAg}naVp<~T7M;++qjS(dg;V2>!ue|8!YCf4u|1TIg>^=59fk~h-6@l=P6O#N{8K17DvwshtwnR%uaffK1{3zdYQ&6_rnM<2&cDhzWdF)4ymQ}+T6ocdTa!Ko4n=npnvXiOOW;x|^PwC#ohnAApYJ81;tJteN-!@SWpWz<o`1ixp2E7vg=3~~BFw?8dRo4FoD8%oIboI0UPy`Q051T3z#`^oR5T)@|F%@_+>T;lHB7eYRDXMDhGJ#@3V1_Nz4@SNgy_1aAkH?WO+=DMxisjttFo=Q)V2#+zz<*cG|p58f*|QHZnkb5&g<atU^Ok(5eC&$wBD5#S1z8E&_<+aycE-9=64Wc>oFDV>WY^Kk0$=HCA=|dh^5axH>iy0`+_N&mbGCemAuHlZUlv~O%(efz{2$;rHqXJQaOnSbWWsnt8k&`TOg<5u+3MA_;l+v-Bv+d_VKZs8cNfV@~)G7*F-=l0{mIQQG_vsYEB_XVp0bW<)9G}37v=>5Q&_M`MM1k7?_FRX&oXU_pT$tb8%gPf@l0vs3dE8cFrtmVrWK)$V8M6Xq|iglxmGkmw_bXfX;#)UQ;ON1Jf@)C}a5(srO6kDK}qa-_Ujyt{ALg)Uk|nz~RS2fg@+ARe|w%KfK3iEmfK^Le^T2e-M8EfV<=x_y(2yEeQ8gYqw|qp;2g)JCMv8iuY#YMaDu5fP6*z%9i0MXocI%q?S#dc>oHDTUpR;7+3W`cuUcYPqFb&!UDy<{Wx*X0<=;#i^8coMsF6}q^ONcJhhLFu@B?Bl8kz=yUDq{@tFu{geTLEa(^@Bl5$x*5^qg_bLg0TL^7~ApnvqeQ>|tO6M@(O;RB`cj?INehbFO6{>pq13xVgODzPwgE_r||z%yZOs4{`(MV)_LOllL=qQ@)E4ydApmx|;B!df997IB&-5<B-}XS&IbNXy3v!Djja!?*4j<7g#O0cvTYxc5qv0B}des9Aua6-~;1FUy*&zW2C)lRLXo2o7k(rk3A4RTULzA6<;8{w&uJ4K%|IO*IT)&aD)s3XNis)edMn-E)aY>#@k}@IXw{*LR~xC+TmViTBPKe>G-6-ud>ddJs=mS5kwIVo4iJ&=4`X!qU$W@bL3iD1q2ODffjIo1)s+yU8ek?0Iqlmh#D^qP?ibt%?94gMzeRjoF<_2i%X%fZ4ZPU0QGoK&ZJD$MK#npu<tde0Q1xt9`5Q0>W4HiDC$kM+JP(h9im&4b@kWU^UA<S{%G5S_nEk3+#-*R5V|(^46pWYz3i)h#EeVL&1)CX&M|loSeniPWC*rS8~Ow=}u5128o9%`fEb6!LS(Nu|abXwhzl5R_GPbl9PYUtaFP9jZGR{+mTFsD?Z?p<58PiIzSGwcgFJs7A^kgpKwAcJs?aT$h2!=I6-m86tQ_`8GsLZ?I4yp2z+IUo>&KTEO_(HEhLG6yqSUByKBe`c9gICSI3vAykJ`KXZ@)1T-ny>>V(H#U1nrh*ue(w<RNd$n7O%2z_J)Rq@&i{;Lb6zJZ&$J^IAx%mqKrKFptCpz6*Z>f{X%o!WDY#iq(Kj<W?jEMMRX-Mp@s%(-hpstlY%uQZ}-mn4M!{036z00QQD+L}?D#7)JtHd!jo9`b&V6^w267+vonp-poG@Z31W`a@gs&bE0;G<upSov?EWx)G`a!8y1x+b@1kCY^#5n;gGx6_-^4Fh4)Ki2GC*HWndlCp)y)tEDAwya3okl5@@!h9yz=9^5NT^{N!whiIxN7?MnYctw5uxgHkhNr-KT$WCLO;VvYD9*s6<gVWO#j=V!FaY-kY(Qh#yHfDc<Lifw{HlXaSxB^vWS>kH;LaP#%EQ=$dWS1e9jKVHI^%!!3-KpEV04})8Ja_Rm-!Z0*{%u@dCXtG|GN6MTFzy+E<aerP57L5_GwMH)W<0ym?LfZ0>&mn_`G}A)AOAQ*onW${DN{g=WCy1qxb0lrFtWFmT18*I?ELpH$9Ssq@Fa{O~rz@n8Ov6{HVI?b%Xs=*TH^ExpJMDpZlC~~FyBKaqV{=qOOfHV`#*Ugt*cir|Bg|76(gX#}7pG0PrmQ<`;m~v+tU-qtZi2e5v8va3A$gV>dt!X^ZmD4P$DH?2F4zSGKDx-+C#?a}MI7;bS_`yDIU#fkNQiv=W;gZ}vagmPALP0TXQCIoRxmq`qmgBpow%+TTgBiZxfYmO9l)7fR+zU2DL*$3<6yJ>qwyA^R^rj*HQw88!P?yfx1ng%(?RS|fyC+kg&->@RAr!DsOZ#;d}olehq%p4o2ve-dsPF?jK}XaoiVjRz(nA=@&kt^A*4-KkU&{}45w#jsQITTqo3NRhZfiy_F(dA$tEprKTiWr=%o^p-ozMaT;+1Ai&J9o%nm8=`A!AS=#e5_)c#Me)flem5yx?9&CsrHO`QNDyt30QvrnEk*Qk&s0DKU)fDuJ=+PITr4O)npY!B6O@!m$iYr^~aeX-!B@C$S94F}pH$+TijLepODjrD`Bl<A5CE`i&V9?<En!Qhk5V^;F`oL&9$tdLq%jzE<0>GPW*DWV?~y^rj9@en(7k8fW8_@IT;UnlEbO?wRROvs`+7#Qs^+jj_x^>2JiPLUC0ZpV1a_2uBkoor&tebH~cK)_-6;6DNYqOru%$wn5tYc6Zd42o~X-b9|*fwGVQEja3*<`_-R$Gt61TJRAmdozfOSa1tHnfc3XEkAb&Ka8l>#ZagVUB$PtNh&<?HUSCZ(cHpuJg0C{IFhrEJ@{!R)Rt7`pubm6)ItSzHnnFiCSdQ~0+-&Yw?vahRJbivi{?u5$upP8tFs!KS*lj=Ih2EFL>ra*0+J6^-(>GK28NqVEsq9Y3VDpZFh7OgfC?tNZ1+jJHwA9deQohx-DG}@VTmIbREvg=a+FIH&+0TOrMZpU=cH!jWK~5R0U;hlBnoL&>az_&2}`E9&WM1K)MiT*zX%ow0)rl;fIT#F|EUiIe?)k{MrjBWV;(?X6PVb!^T@FKc-vJPV34fT{Djjxf7;NM(mtKRaYZ@IzJ$2vfn|N|T<<Uy;LM>Nfebc4BjRZH<{p}={330;d91(j8nQ8A0Mk#aB=yfsSXfUON_P!TZDkY=b9N{?)#Dx+IGgj!PGvzcWf;7tRE>=r?zR8fTCwMiGzoGgBJ}j2h$`Jh5u}-gQ2OkvqnvVU4C$<tkLThnl!9Ontd`?@kxW(Sr&;<`_llda0XL5BfdSC~`h)**EGW&*J6h`6Av;-5ulwro(DbOW-dQRZXaY?+*!Wbny^ug~0P>(H^o*PR+2QgFWZ*pAGUp!S1&{;L&%RHJsDT23`oC`B&~Lg27|Q2P&XZ7G{)u6ue>n+T3M*8yVZ=OG=HzdBEsXy}Ozu7fEnaeVa!6@MGIto=jMvCnB%65h-dM)0D$H^1ybNmPqPUclTxwOND>f-Z8T15U0A$t8QkN4)<reMCgUG-Qe?NxdEynlPJ*uGLL36x7wz=o+3s<S%Ge#o!bq;F#8ec#WS-<tkOxl=)96Ke(bDTLJCU%Po{H+p35B@U8pluL(0zd*tENi$FCErw$P>RXbYElWhx|;A*1{3c_^pY&TO2AoNEZ)-qH=Y9#Yep$gnx&~HrdMwe_pm4+Ds9~_JCEU@Y2m~y&DP9%h7AHli2(whqYv>Lp585AgCh+1=lTLdnGbFXT#?{eQa@mZhpMiaA7PBJ0K;)H`JG5)Iq#)+l@@!GaRO*9t$hIa4?(;|WRjR7=Mm?6rwAhcpQh}m#p#Djp9&R){piynv$o*Nb0+K)K}964xH=WEUd^+HZY`Kc|K+rj?D^S0x-NDw8(Wo;2MX*9^mDnLmZFqPjCvf;<AZon+gK+=or79&Oz+dw2rg28KbX;X(PuH5n^%Ocjy%*zJ?K6djP7l|5fZq57r|2`s94eldh4tS7~cl#XbJ>@S5F@^9|Pg2QcwvPvrI`RzY|GkS-6fau3=1@YfDkw(9{|ZyW=a)RIOV7xEuZt^Lt9gx>z84x<q<UR>^i$w87Ki6#eE{oMg;2uAOu6rrg;LgGcd_@sCwF;nxpoMdv?d!@>!8g}t(<0d1%?z+n)~iQO>J*k#4m=2ST_bJcI^B?F-iNQL2*yqv9=F6+lMD6_preD;_DG67gK06GWiKc$G)$&N1~YD(U85kL1tf^bfe>((kt+lSxq_K{RqmwhDHfP16B6gdBt9H==$e*6osgi+xWDqkcQ0(Z+2hJ@iD4=@2}s)t`o|ChMIqCZOZ2|b}BQrd8vC6FjDuKk*{ap;bq;~A0y=o(DRJi}54@{*sN6OkEs#gr-ePXH;1WhWw^Pyn;4mxR|8dQU1Wy2XQj{AWP8y?Eb2Mv)D4O(gVebLah8;A5adtp1tV^=VU3nM_BIU5Oh=ZW?c!0~5`0@d?$zqDe8IPAsp!s7}>^(I_r#oP*eO)sm?s2LKCYT?e8O(r=R%g9E$(=8ix>TZ3XzzeS&NIa297Q*wBmA_nXz6W@v-EL>`lfYbrbI@&Ki{IzL~N+`^Mn}MeKh2LbE&X9?Fm?r}${M8XI=cF21oX+N!d)MI*TWUm5Y;tVGV;FWPQgKwKa6eo)?-nZ{xxa6EgcjENl#$w=YDGV8$3xSy3)|@q$p|{5Maiu&S9k3#lvG<CM)KKCm@sUp#|>u|UR1?}6HOyJ5^ajicv9mO1<)y5N|7sl1n^X^PA9^NHP4)U0AG|D8)_x_o_IMzi8%A(CpQws4Cmb#k>N4}HNwjZ2ed8WTboShGu;Yz6`p1#Gjwa%Ati3On@P}fU}?|{PHaxMGpJ5Jr_5Sx^xOi&F*<D8f~iIa9M-g-(FOq_6d~wg6CB0Y+rWFA42Ct|4vNR=oLjZ_c6@NHxiG&gU(y<6tui_CE=&a+7&+?`KoH_NkLrfRB(3mL=C0+UjIC@<#<2L^<I^bKE<yJ~6~wbPDdqC;-p!4<7{&%Et$5d%HjD#P@}<3r0@`Xp_6SuwfNOWAIBB)!$YP+@?Nt5@XB$+q)Y!KBDK(R<o4F`5TcJCBq%XWbJd$<j82g!)G_Q&d0_M#RT%pW}Y_qmDgVSLDe5Ek^))qr=c$mQJbW=okjOH8Z!W+_R^MA%|+dr{RLj?qL`**eaLI4`=(6e?zvvoB>;2~l`uh&=ocu70q)nWeWDI#-$;Db~KL7#JNV}`sl=2HU}PgMlk929`&R24mFvqvZ7^t6_mi>Q08EF~Cm8T?95KgNY%N++Gob>MYW$vvQzl|o7B-tK^`Wqj3%3N#0t&}$^ilnT!fdpca5(qEx1mS*mHt3_AN2+KnoK(Qq}ND!9dl>OtChW}@vb2y61n@9*Oa$p>qu-PgD)gelY_QNM_lt`cH2xi#|ng!Rb-d5Sz1PT;%?#V&POVv{-TDE0wBv)QjY-kh4CI($W&$DJALOOCqB#OHTg$vvFl2sms6WDAX11^LHz<};SV^QrzwC3-(Jwxg|^;)Z<__^b7FG$w2cNW7k!R?;qA|#IfDeD-{)Qq;=uEsNtxnv_HF$*xkFP(%jh@&8Rh@x;y8fK~Uzo3@^Juv9x;WCCHv0DyW#C{iax#0smha;*%e6f5{Q&+M3DuWzVthr;{>0-#9;}K?2IKXeJCCoh^Sp$3Uuipni!YzJmg0y*fY2z7BPrzJo8&Yw&#diV+hu;7miUaj34}5W9>LA00U0GH7ZVmQOzaC#wj%fN}mX~hvE1JjA&JxC-tQNoR)J-|fFDZehvUgz}I;K>BZbV^-)^Y4cnzDP7ckoV@1&)1wz9<|MljuAaW~NJc==<=dyDkY2J`?O%bFsXPACkk>T-lKJ-oB&2hA=b+Lj8@;0kq3&fW_BCvt<L<psK)8ap$uP=ReDnohO}71>sEq+MKMJwd!!?bY>{kMN%VkVklu=C`#m7lHb;!L^HhNkp$(KIp0=-D%>+*%|@y$GAHe?u_Rz}j8)dOmS|A5JK=3gv+8*}tYOMt$W<)b%A|H9I*_!!l5sSc98umQ8XuyV6-e|e33UKl!(IAwDnTXCf}0SP^3hO0C}%2n;02AUsdj(sj#O~%Keoi7v`$W-ar^}&_BNf?L@Oq|2K1Fj6O02|KIEN}w>WGGAnxnuh7OK)dyOQ95*7kI{=?@)3ADrBpl?NMwFu&(O4Sd}1ItJyrX_&jPZqiv%X^z$;Gx?F;<7N<bo=05%C`I_^BxjL(@PPGCIf)wo70)7zJYGL5UvU2`bylg!Z9rpFfb-+hAR6xQ7x;j<r@(Xx)J2N4o=n`*VnfRA<)@uFMA@-)-xSJAblY;l_(<X^xmdcl}ew+@OsuHi!_aGeu#E2HV!biczj9buW`6OG1a+ncg1M&W6Wp6Fn*Wd?yCwv228)lACmT%aS(OjmnACf<J51HGQ^#BlRM^h9D_Md<e@5`n5I-+1pjI6Nd4b{M6v`7mdzllmHWhJ7&U;7l8ta8^Z&Sb&6L$j9@**O?<5z8S;93ygg2Iw{;`3wUZw5oh<)MCGeVH4H@=}rVZ*!R%9L)j=PhO6^SCC+ljZ%28n*)tcTD|KybD?&NAyzuJ;rx3aWV@ERG5hxQnZ84^m^<z+2Bmv9e(S89EF}mHrdW1b~+VsR)|15HEP_H^BCYfDJgt~ISNgfm>56jF3Xo-5d@17djBu!S|u(VU_MGvMbt6PN}Cvn$eSC0pQ^<4Ma4BF{Gw6vKbz}pn1ljVoxWQifRnPBFzK7Hh@bsBWE%BA5W>aD3=i<dZOSB`PC@eMwJo=nO|3)=fw+i4%UQ*Wp01@e)*0||L9z|Qe-k$5vl;C3w}piqx;7&&QRMt=1NVg_RNk{<^^l~=G$E|S8Jb#1Ma0QpulnpH)q`Q8!jT`}c%bL8yNF%hTf4*yrzB1@c#^PW#YoJh_(7r9rVb(W*4x3WVAmp{Dv5nF#~~QTCPdHT-Vf|fuUt=0oGnS&bmv8I;HnqVM+tEL^d7rFm_XDcAw(y2#hX+UQ#C-r)%r@nXaCVLNCt*L=n)WjdT?M#UC8#N5@5VCHKLG*(Y;jWKz%CKD|7<w#HArv_#qhDgxkY}PuRJ~a2Sj>+Z2;M!`*xIfn}OJrf^4cx67DpX4n7Bbcgmo+`7;i=v7*VfAw`1CCL${XHQtmfQYY`QQg5ddG{`euDxE0-rsf=B^)5g*Yr++&w8;x<rm=ubABAN3%sF<VK}sSlVvBH=dch^=L9Lk1tlm>Icn(Dvwhax`RW^IbCge!P;5lzP%=`qw(V=}aD%@g-s?iWzR}-SM_^etj@o;8YWhcmj?h9bm%MXVGK`1NaT7boTclo)J^9&pS6|XC73eg+%+mJZG+d^G1Wstn$?}duQg$`UT9xHu%>jVb5h@!A8mKOBIIg1Y{#XCZQ=8+ZbMN;~gEZ%Rm8fQSxasTK-ah9Xn?)#_Lt5P?)1uEaFZPL;+91_PGO7w8CZ7$I%2P&ex7WTC3$T@Zrg8kMKpMNE8w`_RDJ3g7D~!1e=BdA$({L1^B4iP6sMts2It^h;qcR@E9A#3dZ1S+P_Fz;XrE=VPnA5ZY%uSMC`B&N-Z#sI0|G~^FK;89=GPwJOghVA<V~7B1yWbWCAgRt=ZBuvwOS1XLglX4O$z45Y!=}Wie{ZG?=#H`~U(H%wSIo>#+n^j0oX^pDI0j6D9yJnzP&Qkk4zFqd0kh19LQrLhb@R%3%(Di&>O|9Nw~lR~k{_AFsuDG7Ugd(uAtGalSKiq7;JXWfMJ~V>I0R$xP0AAlwu(fPll0ferx7~YBNKjKSUjTFC{&J96swbXa`1~E=#Fzm*gRS=!|)FCp7nBk&M!Ek`97U;fqL|)P({!Mrax9h8P8<Pc#Mvm$Uo-9P=qH66fdXpHlvZj9>`%yR`>@Vpb#Wm@z?xvXn4(vH6Jkqm{pr7Vj}nejqgfnVw{7jA*`Iv70t5`FS=y9HkiI+G4#WdrNX9e4;6YUR5r8cAHVDu_NO-=$Dx&o5tk5{xS21|aIk{^=m?Fr^Ube~D+t7dPUktEOMM2x3>D#Gjzq1e4b4w(YhLi0MP9h#L4DaRun;JA1dZ<8xI0l07{qF5KRGbMx)TDEVdR2`$TJ<4mLj$BpDWq#+ziKb6FJaU`nvH#<D;T2<wR#_vq`PIw6+eHE;Lj=(z}h*OPp^O1Hq3|J=7(92?~-nbE_5L;Lye~<ZQu}AGV=C)IyM9@R+Y_!>~IR3P8fzhiHP!zOu2j=iL;O#{J>-C}7TBf5i~|-BME2^X#vTdek{c`mN4j;ED<lDga+Y@D_}e%E#MmYWqI{1$v`SG<PWtgwaEl1Y!c@olUeyo#esoDGt{z0EGT$(UKs9+TcfU%p^1=>Ag9HMeoueDB~ZI_=zHrJ_kkVu0R@l3!)Syink*}ZwBd1+Kq=Rmd!Pp4>$ul&M&w67%teGS~<vpvo4nM7^5*>bTo@}c*+`S_*SIqa0<@<i09OVX9YNWasBfv_?RYtU)&uSL0OM6M=6stR|vZxakoTlzq{|Mw$n+@ZG{h{O#T_L^Z!|dOWIF4d!~A-G&&4(8LA<6gQaMc>z5D?x_iX9Y#2N4He=owKe6w#L|3y>ArDX&r)Z-XkODhX@fw5gt$)z}VrKH68+CD;kHHrt^adtpQGekB^n#AKpu}{?)&(sDSw-m{Qi{xqSeJfP!n}SPa1SLLSjJe@iX$`>DQ#S&_f>=AA7V*3?Y_1BYx`}~5Pm!ab4t4|H>ja9W7*u73rc~h+03B|dY&)P0~bp+lN13#&2T|~q<Pdf%Ko7&qtRpRso%t}EaxKP*hFH#C?|CvnXs)n1r1eAM)D-(yH8LJr}27GbUugXnZ%55oFb_Av12Qb{|^&gNws3FS3M0OCt(an@EInp3|U&Bed3U`Xui+602y`Dj~AdSw`kMF22l47tXH%@iIqrd4}B6W9L46o%b%$q#sbI_9p#soMuQoI-9rBXP!6benLCL^Q`8D^@^p7@DB)<YAp^avI;LA&H4kim9Fa2GiY74|)%{eP)8RD02@9e%YxiV1YFetAVb7HTieM-A(m9r_iF6O&Evgeltf&&}zPIp2bB1~B2uRS0H>Qw0Hs_b=;g~H`$Ofb^tDIp0OqyDlKS-Vp2_HMaok&)o4b6}45yF+>qoO4aHC2O1idDL|Dfnji997*-<J&U#if!U`?x<aA-!t$~_A%3rfmDx)<uQuB5Qo%o5(`~GlBG@yNLu9(fCzQ=5C+v)Ve9kFbU=rK?Rk{nOa+N$<0{ZC?0f*vK9b)JPd=dJrSpkP^yma!<DXM*wvf4kP#1o>PZ-b3R<1Yhdx1zm14HNDaJEz_rjl^B9IMa5O~WCfQY*l@GPa3LUL_bpu#+%$MC@An4AbnU+`3xn5Ih|X>`LCGmoDT=R=Xc^YwaFiXHFew1)Pr$J`$U+W0QsFd#!DLXgwq{ONV`oaP7H13+tQ?ULdehms3L;!ftGoCmtd`{(I|1_jkf}gvJLIQH$PO@qSGUTl-c`N*XzFBNY3k2mFONx`Sb^O%g?Huf$|fgv|9-ojbH^YH%#)V;-4XHFGlnS99feB{H<`m{9yYZUZ@;42x{+xw7mPBly6r-7(9>JjU4*`uPda5LkIXcR~Vj9;ulepW3QBJ~C|N!S@Il-?;Cog3(5W9}q+g5RWpN<<RlenoshW3tu3t8#pLVw|<9So(w|*9yC;-6bx&VIgcN4o%lh4{ornm{q;?jh?2hGxrJZ`8}4~&>s8UAXyE4d+Ct=FIEeU$BA?*dkat1rlae@jNT5F|d>aTK(bQYkz_tqfViKNqV7}`<s?NL%S>tJZ2A0yhH-HeIU%;%k`8>S?1~#@}kQ;E=jp+?;st-Yg8w1F+w;(xbosT%R+JAuJQuEnr?Kh+<k6&1F_h49flX0oW^zcGtUlW!A!(n;xNS}xMT~wezI|c>_H;0xzz^00S^?Tq;Z_E<9nA5?oM3NVCxkCizDDcqcC>iQ-!qj2OCd<oqaS|V);k?T$Xd6#W$N-?kEpShXp1y;9sjOCbF=}bAQnRU~(4)GA12gG#jnV@Z2dKLfA1glMt7GwDfds|+922R}{wWfXwKCD8r}D;lNMjq}>x2>K-131&WK<%P3g-0OIc2y-Bz48N5_T0$7bH|S9TF9eTL6Te3R<glCL0F2x5JZG(6i+*%{Ehlw$_`rhkR=s)>USP9ZKASP89sR0WN_?f>1=_145`wX$tG;JV&$e2y^Kyim?Kfo}(xkwLL=07@!%7TImLELp$B9^>=E-Zvh!lI!tDs5DNq;P~%JYn@4Sz#R>4|X;OB)(8Qjlixvckx<i**=ZkROl<&L2KFo4XP<|I8?j|Y~I#Q0hJ)Lzs0k%g;T?N<dEPq3ER~DO*dBrjR;#KLyyO%~AjXly$woGn4O7h0`awPL8BDETXeygBJv&P{NFY7*h^smTSCseTcbR0$DBF$<J)tw_I*Y@}<e4*%=yf6UQ1gaZWQ;8Oup=R0<82dE9`Q%(UP3Z8E-;@BDhB31~aglT%XZ(4@P-0tQQRoZ3aHgk2LxGGZ1cVHMxu7@33urZggsYHY#-&h0-e>$MGC9j+lHmQ3c|!H3Rd|DEsp$!6?n%ybA%vhkggs6FeJ6p0P_u28?dn5J@|VhF_o;iD9%V)kWJ%rEL`f+`+=osHTi#>5?pGNbQMuWTLOM5VW&sMzw0fy3zAz*lE;x@kcB0UHQ4fRvae0obujrrv%a3*VRoGUx&?0Y?aXBhmoklEI?hZaQ+VsofRD{u^9SBNK$R$a`=tHQ#`U#=5pANWTgVah?Km+7H390%};mSSE(eC@P45y`JLQyr+lOHl`W+cD-$^&s0f$k(Y&8ygV0?O9AG4hR$P2Idb6RZSC1D?UDydXStmOueH__sg8j6cRk;R`R6yaFR|nw5W?rC)9tc^zYelB9<U`flUFxjoG@_J&p9`~pyQCz5QuTEq(;I2gII#A&P?tu#O~-LQ%=g1h_x^G9b`BRF@%ct!c`Q1)kGu`<fXgng@ac4I%Zyn}`qnVVv2702j+vI+VzrMsQ!2eel+szD_DFEM6n)r1+bsn+nFOC-%4ZzG(d&Bj+)E?THdu-?E^K6Zt+&f2TqUY!8bFtv{8-lB++A%IlYQf5XUGE2Sbf?X@4UG?0t%aGyg0N}IR|NIQVi@IaI9N$2Kg1<%up;+zY;xF|T68Y<Jr!c>275;kTT=?=@^cpw^uvW4NW_&j=0XhAN-%DLqPw+4hZF%^|(YS*(#M!l@Ow#()bS@1iI%vfG3KT$HIPIh?vx%N6P;UG)Lu*C{V`yQ)$$j=vkR*fl#FqQwdaAKy7%ep{acepg*#^?MLK66AZ?qA3sDO%4-kXuz(}2GHz0nKGft?g^lh?1a!wqlfy>WU!1X7Dz1=s#%63RM@h?SxW&XJ{=@q#yHWS66^=uJd&pa3BM^}aHQvf;}lzzutYKFJ+h6v`{jeVZMzmz`|*yEMI<k$PsTGvgEm&B9*%S`_<L7$M->b(-H^dOjQ|jAQ78U40IdM}gbAZP63@xg`M>#>|NrcL0=^12Y|dBZQ7324-1Pd2CVx;Bi)OQ%#{?Jx2~(S>j0VGUt2#H`&s?fH4YG<`51&(7q%L867OsgZXsn0I);GF!JxOAd!0*aa0zWlFI1C0{|*jHSKOEk0{4=6P?|EG(XBlE#wv?QL{$n7z~;Qt*QzVLec|AyniKJU<wc<ZqYjit&;BuidN!Az8Gg-sMpO1)9)8uR$!ZC&K^n1S(^=@lkLh+?%KR{x`9}r-MNEzhE@|0EKA^B<_~78yAYvy5&=nMH>zP#8Sq(^DZ=;0u?<wgKq2f0P<BWeiYImEL=}B%dMG*+d6v`@G6kS>TN?6z7bo$8Y%r+>EOZV`t%2%=9Hm2JY*=&!C0Po_KGNY6HTOB^qK`c;{q3Z50t6ZA5s|>`sBjD-w(_7Dx_*hYH|*5p+<j*JMOJG>C@&P1#UBwbG7{UkCE57mV!cHSX}SGn0b15un#Tl7tBqgBzN^z69^20oMdJZxd6a@repT<oW`u6EUqibdYqYpd)u8dWE8#b8YNfAYp@95eU--gwPS{(^rk?^7dM5L)uXbuUZkzU1rX(OLFB>*42a3ZpvlMUBBialX2CGeM;yoI>Ui{L*@)x{2kaVRWfTrmt6tGQSUHjIZD)me5mEj6FrS<_?Bv3k45QO?J<wCSDK%HM01l#dW0gPYq``o5xyF{TNK#+O)ms?6Mm;yOO(n(x_Pm5x#L)YW0*~{RRsxDN~Dvf6i4H2~{bl(U9z=#c3D#R&rDMWmJckd@<glJU~67^)a{WuPJoo?48p2>_iBdoiQj@>nyOm2ZzPv)6F9uBMjT6j524Py`*CVxM`=G``J-gb)(2d!K-$?s3-AAUm-1)|npj;!eZnoGqi6rO)0%57r@1DSw4`_1Lo{c;#$jN;67{<0ysIa(3a=3(86buL7JvuBd)oau$K%WrsNlKTNvA|1?XfKV{Tg*O0Ju79d|f7%DY&9-yX(d>~9cYymPf}EHHBZa8Z?a-a~-UFo*OzTw9s@koPgyI#PT4nwTP1B`ba%YB9_Gmbf3==o0$Ht=WZe<roAZl_fax;^LSX8dl$?&A>8UGic?aG!1z49@qXMe2keJrKjX>#d`kU=a9aEsC0w>+CuAMnB8=j0?sj^5`)VVYI<WtC6|v@t6e4uJQ(>igIp+IA6%5GvEt60KM(Gu`^0s^hKX4bZywpH|vdp+-Z@s;b*T&!P6tKAD2%)jrY4#PrBSeYj~Lk}EJR74{d!H6dBLVn3a-`Q^85eLO@F+-1RoSF|vpws<Nws^*@zUMz}$zqVi$*vB*$bZo?CBK&$;N=OHFaUqQwH{qGF6<2c^MF@g1f$<!RjRdp{Kw7}vCI{6AN@eM(c+LD=&zP^e16}<~L>koSgSSd1UOJB3)}d*y;q4_bAiroknUm5Jltj;TC@h0`WmhIY%qzqQ{e2iXIR`6}S^zI&$hz>E-flw>7BNYVC5`)_ra15fD)!w8P(}9%)=)HsRMWe0L{^IaT#J~k=n5R17(vc0N%HkzhkIIwphI^^M~;+H&xMevCT}G5u_CFD{z&bfXoLjYtE(!^lnl#(%>;KB8hYvIu`zmp(==k|Bz++R_~*Q+3=RR@f%3ec8N0N#|6auE8aqO;MO*GwanVFZ?5TmMmIn$rSCw_Kl#Fv0@`U6GN}IiPF+<y>H$|C@NAQvCQx3A$dpF*(#w{Q&v;9U~3ZR8cJHf`qz5(Qo?)6wD<_VWgV@5^Wd$4VGq$AiJ^oKrmvY>wEVQnLj7&6ki<`6LT3M{*$^Jihn%5Wx_D8a=Xkja&QYB{UA-x!1J{Eil{|3mX$b-$JGeE{g%40#C5|CvR;1S#4XN_eGFPUMVHHUc0hvzfTcc3jOvhvUvbZF0h%bpo%yF!mIb^J(o<Cm}$f-QbA?XWNB(GXNr!RMR}>1VQS2fdLhi+E4#02pJQ`sV-BObw6?=CMoE%1wye(04|Lo31jdHU`l}us&pDx1^rQ+zdXE&>rV^c?UkV682cBrs|Gg5lW(2&Z>bAL>P$4<SIW*<*&0VjE2FO=$}-^)MN`eRsV)Hl#X3LOkbJ`w3UZ^HQ&bkTELajU*tR&Hms^rc(|`nUrMWnJ^o*8lb@m7((=O(O9}EquRPzkVOKA`S=poPClF-U(c0gF-UIxh+&_oBzwbVf|OoKvlJ;WM-bTk={e<H)l%$UyPhO~SJJDT#@keseK^KOa^22bJs6V6|hO5OdSno<4lLA8T<VIaj>W!9ahKc^gVw~!xp0&$IfJ2@jT00$w^#;Y_x`wL7N*>$i`mPd>&<csa5)K~Uddnt$TYEA69miTOPnw|WAcGe7Fh-v~l6-Ef)ATc#h88bAsEzE-Zs#$I+MnyiyQ-lw~=DvJf1{kAg&{-SPh^*4|)}=+o>M2Z!Eo}hd3`QwZ3JNo&G^x2Z%Chd(ZVVouQVsQ$%gek9eBTP+@gW_>eRKRGsSqXzE};c-msUy4nd9Ku;Mqvx>zowox1|MeUErLQBjItoF(Q6T(9FG47EOa|=-7L{8i}n)gc)S4<+3hj$J4Jr+fxoIY<bUrQ=Wnegb0ewJ8By@Mx03{(H3|w25F7Fil}OsTWtA~R)Jzk_l)b=DZq5q(z8&06h}CCz#t+6N^R*;>8nG+qqiUAWesu+fvl<k;$Lv)^i7OPdH09@<_BSY;#{%_U8C^ZEx5CRc~QD)0V`t^UPK62RKCa%7k#NPa0z9x$`Gj*SVI(vDolK5ynPF{?)xuM#))$n;#6XmINrqv%-W#PF{L^4p-<mmTFiEaM#^{uZ_@JiKOUbzL7`q75|m*)k05+ST?Yp}FRMd8u2LvUY|ZyKVOM0!4tw0l+BY#JXISn{<_GIr1J)s4gtrYJQ=oaYpztXeoLweo)df(y>Q+GwoxP@Sobcx%1Mbv?*?ppy4C~~pl+sHGA;x}QEq-pVH-raiQM^XIKQpDoSe3jMmLQPeNEa6sz+bJe5iKs1i#d1(=vqOl@VqvKRaLKRnf3urU;YVWQrq0JLzy<!&5sLG<BgVUr_j#JxW$7?(<2Chfs)SJ{_$o2^wR0NL00#QH_jYsC?kItxC{kB))@H%9dMpLdq6~7*~*@Wo_Q~DI{+b~7J08?h~MxL=piFJ*qeb9fH<@w@eQn{O7ssMYbgbo3lR4D$U!}o(~{1?;mqlTA^?JwCmaF|J3%s-0I7j&MLE6rUb~zCk$wbnO7*a>N6-l?*I87DJX*)N2cNyi|4_1=cZo@yOVqk0$)T-}XywN4q!(hYj8%=#qKAjG@`(ET?rbBH7EpJTYK<cBGbE)>QC1YAr+yme)1t9>sb?>#eIQshg>RNG>~)|aA&4i@9B~EIltSn(7Y0~j??&%X!%d?ly~~Beli0#qf}s+`+6~!@XsEf<2VVA&4ISqpAI&&VPNKTVYCS|vGHkR<%B0&Uiux(*8l^FDfJhpIFwMkU<Tq9dTb6(=al2ELgJ<3~u#Y2>TTMe~)+4BgNkAP#*OtWI?Sf24FLcz10*aRa#X~LF0lSJQDl>@-#k#PGmg$zrvthOfq=;+GsP|xd1j&NF;M<Kj+@d^RDJMWCYZ48kAt|PMMF#ahB2cx>3Y806y4KUj_&&3yWDcvtEx}-OGZS6Q@hq|=g3r@9t1WiXpG{0lSb*Xe7r}$p+M9H#-UEZg$8IP57$G~y@*aBa2)qvhisw)#Ex>59a`SH%QLH)$?)yzj&o8#GKH4tJ`-{Wurlh2#DciI67`p)g0D!|JlnZ|Xp#q))mOc!OWSqyV2*JCbZARWO#m$EEL>T0U7<SSzb~TypZZ^FkPPV=go}GX};cv6qC<}-`nuxFWT2WEKP{D9lks2{kVb%T4bwaGK^CVt96%-yM4u=E5q3GakgC4`x9~m1R5kY!+cnlCgL^LE&X|0&3peA5WN+7$whl$EE!)+!YASezHz>$!MfY?YtJZv}#Bp@~s2UPBX0)YY?P$VQ2;-N1+BN>jX<2)lAiq*`N;LuSa4HAOQ#qwck2Od5ySF40V7fm#Ut|d_09@I683I(ASLEE4-0~i<xn5bZ&z=s12CMFaj96$(kOVA|Hhh;R<Q0n6V1tuq*mQbQVwUZ9UhXNnpvv-}b60o6|xb8#e>tmm8!92d)W_I6KV8Gc}kmWIcX3AP`;edz*u6TGvfTs$Fzrbl|U<u+BrEPE-9s#Ms*-(J=setN0p`g^Xp~}(_0I*bultsd_4vZK~BLQ4g$~00T4U@v*L^N<3T1Cg@zC>kAB>`L*h(wo?6!z-5+{beHnXLkOaP+r3HZHby`agST%D1@6p6jgl7%KDM^}~LK>#UVqsphhB&BcgpF;TbobsHPcqXFtK#nt7%?Zwt+h>h3TsLJ2fnR&1J<~qz}_Vp}rn;H6huh-?u{Eqs$>(rS_zs<Zq)jRyh){e(quJ9iH6soS%DCWD1H7c`L`$_L=Civ^rt1lisa2y^W9591H=$6nDI+eT3ToT&I<JGU)Ousac33aLI@e<XfE_308DwKf2jJnVe;fRDt5HM_I_EyVW#60F=TLRxBB*LT=QUeZziPr^YL;*-ml_=q&8HqfutsD9H__zci8kt=!<fgp6m6`Uo!xoQAzPeXDxl+d(K`t0g>Po=4FrX4tR+p6G(TrqakQOFYX`j1xq3L5{0pualVNs}3tw?)Z95@<+0qXLRQc><plWZ@DU{Sd+nyD}CBcqA%1*%85v;=0WC0wMo+UQp<WFZFX(~5KwCiR)r1GZeLI=T`&%TgPeW2P?CXZRsg$jE|7i7*;Wgbkf8E%OngKGcL3mvPBh8?7yp4TlgDkx%83`lpjpr6@#EACKlydBjMI>P%7sBaIRT6Q#}J;vmyfP(Gduk0(?iU~2Buo`t0OmT++)nouqskfI1(zgo617b@;js18NbN>#PQ62H2WBuQk_R@3x|8plj#Qk^TMPn;%JiHA$0O{*|LDZXH)PE2MmCYKRt;{AL+r^y3Ns@uteNfpdpG#Z!Br!q~7S&&Li6XOMQpw=Ss`RD>|qZ4VQph!3|Da&M`7|Ga7BL%=k11RM|t2AkW$|e#b8c9)kpg@`wNv1J?a<AFX=YwHUD3a)5Nxbj_Gi_{~+Sq851!^=6VKf?L8Uq?2J`qq;>cl~TW^E{`vPNoBqszz0#ALziqM%{3HZW@=WiR79;y?-n#Q_3PTEl|EVO(-GaDWt15qWGnq!EzLga*XJG%3rSw8|DX80jp96(X`;9YQD|D6T_;gMc+8WAm9Z!INo_;pFhB2I>K#Vzm!erpw0xzX^C1P~s~p{6fcw8^H|%U57Zts;#;IiKhu9SSIqG`zAu{@^+#pZrocvpbkUE(DUi9@`rtzSJRbYqlt*i$(xFb-iU+1`&3p?;DA0K_QA!#4|<w!pON<vd!u<GpOkpy+yu>#fnM*IZG<n|D6FGnv~D)J-kgZd;89leM6FN=$yW6{9oE6XV2s4r?s(XrPk3TtctRcGJ%@?o?bT=2JmzPgxUCrL?oVD#-A?A+T*XCH_hp^Rn%|0=oV&`s{l|X&smb#3Pt$jOwYS+{y$><>_83M758uP#SPWh08DNNF&I8XBQCF!%MkAe!k`Vhb>=T`zqO=bRd%rgmapnKaWdGgjd&{1KdDrknv1~k1=pMnA+mYcqeRRjxX1BQe)18qW8DO9YAi!8AI0=`v8Z0B#CUx<&ZOK=oPm{WlQVl4QNr4kFDT}27Gkr*_+;I_MKtvxMZGm7k91JsQE-fP+kYGX-td=APBq>!$M3>QNT&rB#f+pf<BaQ_e9Vt_TQwDfYD3Xp!Xj(uc<O8I%6GGq%GZxEYB7td9U=YB?5yCaWERP~t9*buJ;G!d<fz!ZImIzLRvT!0AP%evtV*vqK7nlJUDBw{^Sri?rbx@32LdZp9b>AMVXKR1`wI=R5w~&lhFK#9%&3|Dkc3g;RHJ7SHwirrNmR2~0?0<#@sqv8Ecf+v27A{*f;=rhwz0fhTAfdFBX_ZE)j)Q4ZN@Jm*fmpO=X+VxnQy?ot$^cm)7Y$_8GDg#MmpM=q5(o$gX3|_R(gKAh3kwAbRK?m*dC(-002&z+0s%lK_0b5mQ7E%P6E%oLB2oJgZ7dR!6cjZ&=x+GYc!*3AFU?`7U#W7bgjow#t#ql+Co`q1$LSIp$AVw@`FuXT)PC462@5VXKNn5VeAdRsc5Y1|4<=WL=0*Y-@PKL>X--}<rHqu~tPmz7AuWvz&qwPh3jrD;qY<Ubz#3^x7LJk1D5WEW(h*9~8Wa~Elr)f%Qk18mcu;d<QUb~gpn#JTbz)+oOiEVCL}-KeCdLb!$*m2UFudZSuJ4~Oej+j>|LtpIJGS;=CpsqEUS`b9m{p_`-8or5`{w7&#c!4Q>=|bJ`uck(-Ztw^Mpbsbo5vV8dw+VPs`KgUzQ;rMJN{#+jNj?m&XVyydwj(fbvIdKwm$PcqbetB-&?8g+UJ_dt(eDrxw-t`&Z>yG==biK%@}8Xzxv(u+g-<F#xxnP8}*)P`z3n*ZZm~UnUUe?elzmwpKB&-XUwvZJ@0$%9j_xV<7?~<Z7a5~Co@OZ+^M*_dzy~txUWzz{gV9{Q}=d%u|nTx$;z}nw~<}mZ7aiVRb*v+<VMDiOmVY)({mZ$GUmC8%z5+vnDw}oD$Mo$edonj&+5mRz1h#HkGq(c$@tUR|DT~cyL@D3r|Ngwp1r7xo}cXV-}}!qJCi9_cYfYvmQ2r+`Cj$@a97_l)^7c0clVn4-i&EpH|wV=OIFq8cFfMz)YfOL+TVKE>DPTsUE_@LH?AJy`qa%wT;KNY*GuKU?_=hee15NY$k<nPA_qe4;q8^&#3pp9`>yP?b)T<w^_Z_NvhBT2WU2d)&01X<n>jc4yQ(hswKu!vZ&r3^|7D7pc#JW|u%9tMT&CUke(c;g9T6Wd8D6ucUiEc*m+Yu?RV&SG27mwnLvk1(8jnXrGMP9KqdW{hBxB2w$Iqj)=r9x#BT9&aFk_Gc3J@3o8W9pCAOOU4@uya9h<}epvjRyKX-h~-3C0B+C%fY>&^p<HyH94;^ijN5mlYVuc|jKKtXIv1-%m=1*W^HXu#DXFN2gO*8dgw2j#YN8^%PUdOq%z|%9rExvex7~9e}|>7I$XR+U-l}@T>c(4LKZj)3Z2+HHUgRyU!J#8IXOD<uu1I9nw3Q=AJS61MlB#0b6JxrJ$3LpcVZo{Dzr~{1bS#;~qCXv<;ZU$tk(8sA#{6B=$k7QThslfWU8F=pcn4(?}@Fj;}Da#lpJV4aMmS#U-$bHV|fa;tMVx@3m%?{^%*SpmThK1T}F1Dhy!~O<M{-td|IqOP@oJKQ#4oNfQ2IG9V3rdpGYkWt{<mb=O=qUgb|<AOSf=E>EnT%$VRRtvb707Js?NsKiIKcr(!h`bsX?$EW{Dzc8Vf9M8S7IL*62_z~3eU^oauPv-6_4Nq@zS7N*XY{GTs&pyG^ezJr`cp60S@M3p=2eU>2@(|S3nzjdL%q~+yEUM|ADyH~Mg9@;XF`DN{8A1<<aWkk(3FE0LIHxI0%3x;Q-AhmUOIDLi9OaM?Y%M-@8gR_)Bb{CzLu}78l$j)BW*U$if<1N($Z&TP&khEqiZVA#o!68|h5+J3I?jQENOnCV4C-vwXAnq@t1{gtI*VtV%&|w&DSb6o&({l4J!!bW*GRxtq;?Q_;)xU;7w~7t(F$DxP?R&vrtJ#oxH6RZ=oCOOVB7!=HhP*+KnYVdl|~0_D?<D^B7@Y$naZ^lxn*-QofTDZcZWny&I?=Sv}!R@#r4k6@u>H1dk6`-W+pL@d<M}qrI`f$t<_uNGWfe8_Wl(M)B$SX09ab-t9l*(K6*#Y?1HX<szVv)(OK~VD9IH46X1RHiIf;Nt6?v!fecY)cgZEq8zJ6|3)p1z_p{U1uKem25YJ^q%Nu7gQH##)HID`W*e3F=sMoZt$ObkFq8OtCp*an?$(#aXA?9q+#sOpE!ik{e+Z2VdvSYaCEkuPJM|~nrH2~JxBH_6V5LQq05RnyRo{vR5Qc&bTJgidgy=MAAnO=x&n_YB_q@E$(H^QY9GYdLQ))qvEos3eJ$ta=sNXghNzNsU&palvaLI48c2LE%YzoIcrpzE_u%^2jJ_GkOh1d4=#Q4fTrkX@O9?)V5dZ{M9A3&qcdVqZ>;DX<*4D0D{fJsPdY1hOwMEL^3Q#JM}XgHrU+k`faUl?+BC3T!Y*{armXzi^ZyGg=Ipy`Ly~u}WtAw-C?U;_FP!H-`t93L-Yy6Og`z`7A9dNfZP`^|o%G!LT;L4}xV^9zyO{iC&;`osL{?OKT5O-WwpR;LS@28vMj~0Su#7ggn!U@Pjh}yd#uJ_M8mvlfV@aCG@S0E0Gr60<g^u&^w+j`kB}2r?Ob{N8knnoO7}U(%mii6}=orJ1gJ3;}zU~Dj)h=!M)A}oMIPNIrtjrbOoS*r04g5?td3VvaEfVCHd@PW&Or{?tTuu4m?=|3BjrFd$N0O#r?o`K*JF2FHBJeK`9>SJp(8d$fw;8)M^XjUn!a<6I&)wT7;Eeg*{0E0b)DzzC4bnn||sLYYsafB~a%8NpZEgHb4`{x~wXr5_bqwl73zGI{aF^?diceNe1*MIDm;nGn0+7l}$-XR$+DSU}sUn@!qmoKm(x-jJ;l;IxX=Co17eQVwUGg%yLPh>OMR?vllV%^m=T(`nZ6zEabJKKB>N5ekf-eX|jIeu$7*#v4r9g2NuWMlK6@=_jr7W`9MjdC1=qnsBc!u_0RaxSgbJYX;ZuKwsQj5UftY;6!oze`Ra$>i(F7j0rt(tN_3q)kSOd=u2^b@)v-ZmOCK}=KGI;pNCP1P?8v^7172BNSxSTHguw+`RlTz^?83bK=4GTlQ^Bs)Lem6m`X3jt2NaN{0YW>|8A%T)dIYeDL4;XN2v?tjpR7c#BeRw6`jl&spU94@0OaniCR#B&jKzOjBJ-Lu=;l(1Y7EH!r@)|P4%o-OB5^;<4w9inbUJM7;V=|$;4Z6SjJPx8!wqK$R^%TakKO_rm(Kp~PRX~p90MV1No=+Fip;ay@0Z?GeiVvsaPk=CKSLZ8y;ZlWX5tNvq*Z>dI|}D1Z0|<_!7o`#XHZljOumMmLR#_9;o(~zN0ymna6}pYKLBiV@yw7tp{tx23~!kZTTc`f3c!`AeK)#7IkJK(g00#=*>c=cyRt9SLvfxkO{>(ABnVVOl@>mP1U3`S=a(@LWL!;QAB0~@?w$@N3_<qb8i<p9@3e6E^If|4w|S;Odn@(uZln;E1xxgOP`%!}zLd}y_xgc$;t0eqDU?}rA1(C6c6$ZrR7oiIXXq~E^NxN2z*13^%idWq*|W}N`yCPME5A-atV_pw5`Kd{q2CM~;_iY(16vQt^`sh!=UTE37YA9}vsDB6?k{mocApSoL{dC)_i?lcd_S2y!S;A7?L*4WA)yCXOZzAb-3u)t-W;X4G!kTN!;<aFnkO3SMB;U2<WUU<{p166f)wc#SN29cvl3-$;%H{7#6clFdpc<wrB1X37<IL|T7WfTVk<2)6{^IPWMF&`|AuQYanImWl_u*sL%8IuX5O1LR<@>FPaF?#Ra5hk!7`KCC($}tP#6?vipt0j98qMBmQ8guhuQ-RH#|{>n!jkb>Q3|;uwWVZ&qN;2AoX%_1`LN>*2@5-U4x17ZwC1;s_X_%Az5^=C6S|(h1xy@#=m5D(I`bXFlL$gze#diOEM8fRZ#U8^@!v%>VrQentm$%*YMqw(irz8buiKtIYBZghXLaWKhh34N7s&NMNCmdWaPR?oZlp>6jddnRAuMfDu{8;6EllN@BZ8x0XK&=b~0>GdrlathR9k~kMIC^jG`<Zhg~!bSmVb<tWNFlkZ}G$%A}=+=D8DY4y0I-iK^e$HBa29*1jE;Q=!y0Yba?2uiS{Rerj_qJ6t{VtoudjJH%6n6SM}Din-4e#hBE`?KRilMZ+vJdm81mHDDRUT&!T!vfKr{gP@PK!hJX(w1Xk-(WVMVF-B~uuPPAkajZ_!T+2j9<J)_O;ggIoGG3%zwWwfB0SJ*s=S>n|F5^|Vs$td=dMeJL9By@Q5JD*eH8JIWoWQ2BRqTG-=5r5(9(Ke*jB(x(*0}Z=zM5ajr>C0hYrQ4@ggLv|zHYb%hC2NlUJRYrPNMPAK?wbn6j@7dIsw5sPX_Dyqz@VwmkfDW7=H66;^?CnXB6V6i-oW;2J%(H!Nv&ZD~<w~kOrtJodVL}fm9>t>wu{ZWyCPr>sYBnB-Fb620?#0)h|c~y9_NMf`D;?fQPgSFI`q&Oxx;J;(A0Q&`6@4zM?6Xy$fVk?>9Y~jqz^0kyAy1Qw(*gxw7YBFaUElg0wuH<XyJ4U1gxFi->8oxx@L7<##2Q&cG7@R$dtd)m;an<XR*4XmlJ4hyxArTF0dp8bZ$aZ$QYZeNF=JGoHD9!E~E-)6m*&e+w}9My?~>mQJz&4HV|}r;Cn@9G;ogF|~Q{)m(*<R~ouig$=(*azyC1k6d@lZyi&KZJn(ukr&3K^HdBcedhVVMc%}o?Y!pzCRy=ocw-u%u|&cn3=I7I0k*hMxMSnO&!!HBUz&%<B9DgfIePuw>aL=vp7Tt621_8$;WUpb*uO$3uF-45bSZh?gX8!rH@qc(94!!mN)U9(?ypLyUmziXZ4~+Ui0<>13Ny2csDIypc*za&mm;3<KFaI`^ThM>G*MpS8WKLAP)N-44AsICP&2RA^}DkWvS0a4^;B!7QzXZrDS*J158@MqI%;M+@+WM;eGqDP>z#W^JCztH5Uk2d8m+QYd(s&-7-ES2mH9}BD`Q&_qbdp=iq4MCqya#>=Jt@)z@oGS?Y?ji#0PZ(elAchP+ka{1uTI16RL}6_+d^gK#!ZX3-=S|pGNA-v%NltbkYPLomxtD;9q|0=vuYeNmO(tewnMhj59ZcKjc6b-ppPGqRvSsK}}wiR2wGL<gohmTToNPWvs5&8YG3O6ZY-SO30D~{#z5>o^9GgK`wx7a{8A!^Gao!&BrXj%z)FE30v(d%*mjtP=CB)`~74e-XF4s>UWoKS!14Wc(@#wwnBr`=G7)z9{&eY<E0Muubj^?i_Si$JfzpPs;S@<_9K?X8)A-LRw42@;%Jze34dCA+jg##B#vx2pKVnML`g6qdToNZx~N)yO@8-5C7XyVI9E@?fCgv_v?M-&>21v@shmv&p8MQRTU1?<O#KiK-eh8VP8+Xpz=uvSX+K%lxm5AF^p5~8lNC(yS-OJwI>kVf{1ohY#YHTrGxS}1N7zmm-^n~o^SCpaJX<}=jJ!3n*Vv>}oldW6h^#;c`En!V3<gvAu=N1?$sn-k0#3b)2pY!rKLU(Gl<SWR3a=0Y`GXDbK^X(owCRUUlTi$oLOc#?iUe+g$Y<yvP+NzCnmztd(+9~PTK_%u0qRw$M0u*>D>GGZ0AlqKj_Qk^II!EBUy;)eFWJH!J_H*OJ&iD_ZBcEbI`7q3PN5Tc!W9y>8treJ8rgFw7C(IpK9Mn*o}Nqwa_DXm=~`M+B8cB}i49?q%F@cEI|}rQP3avt9cjln$!oA+%XCJ(w*cP~<;ZQYOfOi}#djH#ESX`42R}6xB;kLv#?sQ!Zz^G&QEpg@)r?kqSLqT7c6JcJ>9oD7z##=|mXHUNRhdO7YW>}PhleI0jKd?3kY|Aq)Vf?Tn_ip&bMF{&y9*LMO?Grs>&F_N$r-z}t~m(FsA$kqno2fWC7p`|q+TPMz|`%Zs*TWOduZtnVomJX4md48>4NYJc%Y~rHt7|_NB~?~nprW)H+h`g5Td6$zF?bUAS)S~bpADZGQ4BkN5@We%uu4qi66J)ZlW~7>P{LMw9y&yE}DP_!My@J02i(BJgEpxr>BlgwtkhU8iDa@fc8U`T<ye(F*_80H**=Nd}%pNz1(#Fl2S%xZt`n-wHIvEgK|YCEJiV$Ba^34tEro+$#a>M9rLNS8{sABL8~uGugO)j5dk>Tj&>p+|9xDMx@%H5%7)@8m7e%lV-4Yosdn-4!*jE<EqG<?SFzacIn0GDaqL=t?gH8){u3dMO4BVvz4vLQ+HOJ-_gcX_{5s7L@kL0?ki!JcFM4z|F!u%wIf?6YB#>5!bNJ_obe#4a@HyOLDxu1PCUi53QQntsE)$y0ME+I2NL(rR()KBHoTv~eolcb+^Gji5!eO-YnldCKkj5>5`Q>b3(LhH*(vY3>pw7UpJ=g@jlfGo)rAePX`CtU_(_T%Nf$(IxIKFlOs6claaHa(jsFC!1{y*_`6cNM?@-@82`<k#kgn$AxMac0?<m|PoGj*(Mse|~vnRIELOrcVqL5lFqg-`bknZ*%v8UlE_IC@wC1<7lyG9fN21_CcwUWHrKHUSS)a}q%NIMdLb(y4_pkZBO!u&ReznrTwAh`jGcw!ANNV|8-fKp6QiaqpEhEs>_cJl9W+srM5GJ#+a64jhD_?n;Cq95Hu3?P)2%tXRoz`Tw^zWWD_7VC~=>V}Vq&kN~wdCnLEAx+s4FPUV~!jE+0t3d)lWl%iTcRrAq(T$p}m-){q%cSnCV01RWbkxdJ8ZkrK30VR^6r&NhI9D+@)a#~$CtCs{=GHVJgbZJOr;ggX<wZJtDUa=^Sly27YU{$;6h$EJL=qg|Fgj<-gLqF4B+{8cw>))abgyR=C@QG@%2aYC(B+9;XgW`J*h^zx@aZLX=%UU><79=$=5l5sD45~xwDuio^BajGR0{Q@akU+{{UY=pcZ48WNEFW`~>{QeG#q5-e`--$6QWI?Wq0A@eHC5frYod~hWg@A9XcA3cZLqV*du&?zGG;##_Mr>8&BE>p9u!5Qhxx8}t`vh7q#Y(z%Dj^sV7k9ZNM1eBSBKvy_|0`%kb|d<hR!3&Ej&{?1!pc2<P`Qc^1&WiV(#`FaJw5Vp(kh7g(}y^a_h2D6^OAu{3X~SvjOd+0Te_BkOFIIADwS_H|=KP8;mman3`Tmd~5`Op4E)jS-uu*<pgsC#6XjCU6e5>ayT)^Z$yd-%oy#oS-IgKaKv^T(k+?8ij0@m#SDGF$N0pVH_2&ejHlnKO9~)Emdv6MwuhclneX7gKw^cMFXvXo_NJ&P#$s$_ig4mUTR<YNhA0|?^P;Rp)R6e#_~n8$NXf*~J!?)|_G6a4XUN^6V~mVTqh6e_UqQS34qmnr5P4I0^>kS|er0w<2(eFhH*>;cJ_<2vKHjcJbDDmEC%h!<LCiCD#0q13NKTe^rn+JZ>BIvrj6!PfAWNhO6j3eWq~XjwrTVy-tKLd%$1DO`fUi^V^*U9D%IPBRu&=-u7FZaMm=*H(E2Ep{y(wZ3X+7Ub8!#j|r&nJxaM4+To`slz*dkg2o?&Nml0kF2sGwUBiKOI#K7)~LvZV0)a6eIQ0^0${Fkucy<^K*{8sG@29wW)gmP5Xg07pZK?e+39a#Jug=+Kma&VoPUaMN@U1cpLTl1>;xV5VV=jH=u3$g>I8f>dne_$~}~^f6(ce#v3T$S+ZGq)dnvp$4-j>>n5NN+((&055g)SX+z+f_G%Xa^vf;_uH*_M)%AIf^($&4(8Bv=PlD}Wjuul#piA5A+s*u$a-NiEfvF8w*RdnEqrp<Ljk(v61tXjw@O&@NaAnliL7_kWye@%X?s7rA-a_$mPk6IIKt}U%Ph6|67)2rO>hSZ)!yx&sOv<deyBv&IN)lG*ATcO!f@-XybIR`MN!MJV32%+1VzVS42M_3sPC6z<;KtZwm|f!o`NnR93m7*4~}?PYj9CBtkEJ-rhNWsxpv9sC=)e)9TUDFROCqhd5YO^G=_ZNpSQo+h|G-tZJNe_|4Yt9vZjtW3k??2$Af1Iud=uLXlKodqGikE^cB_-1-V4Xh);+qq7ZRu0q)`=ws8PB5U|)2zlwbqV(o7im7zr+_UV5eA6pu_@32!ZN?tvq_61D4ARV_VTq9O+#l;b{pq=DUZH`K@gBzPigk-fG+Rdj_<ZIqsu;BHQ+4tw`&od`Lf3lD;K2V~iDeaj{5Zy5de`g0#o{E`)xI&qOc+aTq<^y5!4Mpcqanj+1903eTVmCsm#=J`C9GIJxc?5D8@O;oN{q|!bt=O6Vi8wW<L9z5s?XjqcUo=9skLySsBU^_HV-V(j-F!%$l3GlD{4w&OP$Dgw$dBS$n1;>}-I~JF3ItOfs828&2_@-2bZk=!eo77ok8*u?9lQ#s3e~l&UHRzo3_#OQnOn9{37oQ-t+AIxAC#3?+ko0r3qGO4!=EA%hlc&$%uitWff;Uz+&D_M0Lj;d2q5LyXent(XnQZrUBG(;HlqKZm~W&S-PU_(czSJxm*SaqOz@d{YZVv6*<FW4JOinIOU1xQu$+?VIyhhUSVowQ!I&_)6_;*^mBHn`IxNzS9MRTma|Pj`k^=Xwc`Z+3OJ8ZWNe0h>LUut}uE4bAAr`lb@a+xnSZ@2OiY*j;n1RQTD4JX<Ng+;urPytz8DfE4CIM(4@Si4N4LOTRs^q88X0p39lfXj7Fh9Q>StwyccZIXKZ{YfA+RFZJM#yDpf9gete6Ps#jea<BJC%HtL;xifMQHU0AlaWvtOUDl@Hh(&fTFa}4+&o+ybZv7(!+>!mA*Sr8aO5l{C{k&L%{aP^drg@m8sG%)9@z3!xm@OESl|dq~=>`fFELiV^InrCL}mlS@T&XJ-cV8tfP@)^g4`a-d_w6*+UkZtk3y{c3DNAXCgP9cJ;_uv1j>$NJj%SM^dCkOt5hJwQ>1-z)pjEZVQN2QjRIUB<#S&2-W-~<y1<xzI65oSNdVY!1Zl>zxklb2uDK=RVlj=%$&T@Cl-0Kq?<mi2-|g4TOuFRB%i6GO&tlWDjEq!_<KvyV>s>7z@D0oEd~c7i}la-xa83<#8>75%7P0VM8k{C;^^)p^b`2)LsKLNp{0~}zWwTI-M^7wli?tTeK<%$xw@4cq0?z~kHTRVs8CV=EZ5;NmH@hbA(CMrFzqxCye^g;D~6Q&g~(nM2ZN@-F$%p%=fK>%rjzb-VV4{b($$>9l&=iGFRCJm7Zl-x<kd~u0@xdCZh_Bq9Y#NQfp(H0ugSXEMNU>6(Xjug>0ymX^>X_Od;=Ddf1fD_oa%u-fsvdOaJ{8%oz|7YNw2eRio44^LEua*UdM93%b94<V0@wsaI)f2Y3iHd6xjqd!An0h>n%$A$JC#AdP^GDN7Jz(GXhFzxRqKK!*&al=W}Py!vpG1SE*$JsMX9Wd=m<rT}Z@Gx;OPD0OEcQd($t`4H7(qCa2{;#-$z=1D=rFVIn*pk+yVh0(Z`Kwl_%9jVToXQ}-vD4p5Yq%k9GeV`+g(G#eI9-|wj&EAvM!(U48tZ%iBkmwp@5RX%)~YG=6LFQ@yz2=OIWUiG&nA8lvy-F93iY0NnbU|Yq<XL2b9BHv=~VPW+IN<MJ}Kq<aYb9lxK%!K|BlUQE>t|qKk7p8&4!UK4LEGTh)Jrbc0XMIN&_E0WLX-oW>mliXit|QHcL2;0y{#swAv=kNPZQ;?&<RmY$&1C$3QN|)mJI?zs54NQ^L_5gNu$^HV*g>4VT;w)6f1T^&ozz%}Wi1xv?0l};$p<3iHI?fyWTA9-YWeqD)gB*^P{L%QWi5VyPkD*&=v5()#TrLGa;yjdOa%mhbuXV(oF<Q=++qj(VOpFu21212*x*1$s!8}p>RU<=?Lt3Amcw;3f|u5;E!zWOV#lJLOUv|7@ZH{U<TVfteb6%T;w{Q3G$$O<7Kpz%41}ev8-pKX{u#~<R8b-PoH$=|8(o{QL5^8#p6d3k@b=GQ(zqXRlcycF4qW3Vo^jm`)f(y?V%iL%{L#mO+zdC~trz->&SPV(k4UnQr<bgikp5_H_JcdKA@J?X)GyZjuFinwKZAhcLAg1i%0?~h?pJ=nim}PAIzP&{L^bCtV0Wu)_kcp{KZ-4UV6cuC>~XzirjQyH;wXq5T@OrxeM)etuL!gVOnNGAR}_9EE${GDqyV24vP3rD4vf>u2AlnpCB+S-r-rb2Ek8^xDXJxua<L)H<#T5L-2CAgmPs$BIICzK8E>^?jZ_dLQc^rxlKkl^^e6>kmY9^N`(v}8nPhcjD-#R81@MqB`?Pg`A{kkrFd4Vu)piRV{Ros8L#zdwp@W2(mw&pMU}&4~ZAripxy_Db>1jnMwata3E7~ARdif32$8++DFkc89xymEuK7|p8W?|cazt)F^i#$mUhGTW`cBzSO#fqu)E7Dd*8rIQO$rIJ;#4{|F_y9$wPd@7UiY04C6_BSP_@S2Zfd-0Y79|SkN{AM9yd*+FCQ@3f7~SZm#$dbYWOaNF>GYO4-;pLWox_tfqBuw^6C+eScYA9@3W(zVJfzouNauY?LpeAlab^MuQ68Jzotj^Pq!D*E?iUPP?MJU=9*qOeWFC<yO(_WkUa@+;6PCwWNpxy5a5QvBMow+E4@4|pvJXm8Ktta3WC(3f=X^T5ReMVwy)uC@K`X@3J)ohsEK^pqvr5Y-3Px%`d7Fj1wc68)8Ura_`LcU_bq3y1j2}=5Q<ULL@)s42mWr$Xajb51+{(JdEIe9OAl4595~3GIm)JhI{E(c8nbj1WVJ<N_&Vsy9O--ilM+F73UkHwqpL@N~EkqXkKTdwo--LzwCP#RIA6%@@xjxuo;7hct0i6Nfx$uC{5)~Fhd+u2f1m?JILXFiN3GLYGV^7^upnLQOjU?%&lPT-C{dq7EzVNZZr&{3jcu{ZZtuHgsmo8c%9~=zflaM92EsVfuGu75^X;wG3-l#Kv0mz|bF?QtB+=EOV5317=6v%nk=z_uqS7rkW)#U<cd)9<Nxm7(%znVUw*{Q=MWwHB60Q7?RK#qzgrG!<HLNZ6mBc%9x!LtK4E5Qs7NOwc7&TlkS2nQ3=oAM`tC88iIBL!AUSxc-Kf3|;V!t0m^`HxcFELq(Am=Bq;RdGk_Dq|AU(j*?5i1YmV1W0kfl?MQjBYuJiUxL8u$Ig>5she%!eu$Kj{X8SZEKf%6M>YmWh&ZUaLS}~~7L?g&(KbIgm!VX9#|)c2SPuqJ-NxOV5F8^evhb0eLx;!6^)q@T?y{K2`Us1i$3~Ybinq#0m&2i<!S;*5w_tD>rcX)o*7g4w;RAzQ69O;j4ufAwmL4jQiJN;2zVn|imr#mP(X6V#GL1~7_LOeA&v_oYLeD;NT^J8H&e_q(iPlk=(suc+7fk)22&2V83+o*pO9EwCo$9bqOc#ATdZpaq=}*iXp@#z4X~Oh1yoY}QyV#%=z%0#5r8Njxk8>b=4PfH&^17;Cl_<S}&2L4HSm>Wc?P7>^7frV$_Oh(=_cGG4hJV3#eS-_#Y}=cvMq0?V?I1h`p(E>f@fy43*syJhEK9sp<X&gXM0){<HDKfOa#~JTR(2ZZbaSy$szwTrV~a|+slPG1zqBWZF<I#hM)%vwgaoOS@$uOQC~k;9#?9(}Z#s@+Xd;)f0geJvIawdD!4DiQETrK-S2@&T<wN=P{kWc?Nf0qJ1|$;4I+nD@nI{rgP&~$vO?slWRX0<c;=F$cZ?|+$qpVH$M^6wKtv*+(Yk|ca*_bIXJFmS>89irGDEJFt)VaY)Aj5(Apn1--j2Mdh&2`^6c)c5hHyV99+i=Bf{0JJZ$%$yh=Ui^QBb+Yg@?0wexl_eCa}Gc`D`1~#wAta->D8mX?G`_+I85>E*f~^(wWxg4uFntkFhnLIsu>XCRscO|tDX&w7q8;!r?+nL@=N%{c==XR#{Puhbfg@h?R64p@-uK;4*>r$y_;e_s!dxgi_3_u6%D(ERDW>Adt&oO63cQxR<vS#&k<;H4DdDjC^Fnf9un{xH=1SvKoE-d(8#cd;(xKC0s>=2;i|Esji04-#tQ3QOjgBBgjp4*?q7JcM67dbc(H<5#XDVK6&9QRsxaNU;p;+gW<i9+H*)2UCAF%sJkSA*%<)`KgvY>7pI$LL@NO?uDUEz+kVuxsN^_w=hjuS*OITAg%SMpAvFfHj5fW10CUq*&J|~v1UEQS_KAzGSny(TvY(X2fC7w-Qt>T3Va}jJ9`pT>tqjRbw7nzI24MMP{#%Y8-Pv35fWduVez0GbTqN6?Wot8}}q=c`|B1N^N-1;^SxAGhD94$9gJfvY@sw+5%aAhnq5k@;XxbfAxx74VpOX(j@w%LkcbZSS0DZa>-5sVTWo@DPeDFh61E?5Q%EaWEEnsnqw8C5v6>lR1{<(mHs_GT4Nw03PVCH-rG=&qtoZCXfyP0_=|Oc1ZZI7&Ml6<(<1_sRxSbv=J4<;u*+wz*G;0uL?FBKuG^sF_<CYTg*NlHqr+S)2?cSDa%w5=HdMqpr3S4q@SCgrr4bI-CooPo$SulQL45)b>zA9Q^P8BktUS7eo7H9>OVU&zxS8c*``mT?~a0rDFT@Ir31(>0pfivBFByt84hbxQ6qnx1nL?QKHt5y7CRp-4C~TACS~U9iH!6ABTpk&x15P7u~;7IMCwg{>onKWt8k+id+&++!e1AL9a-1559BhY%yG8<#Q00v8dvPZsbxYd7K;%JeH^CV*`ngcalsz9vC~6AR>f`I_x1yI){cFhbAJ+X0)z4{Cs%kEt;pAy@c?6>3Y!PZN%mRq)e6Q4e)z{R9-!|DE(~vcUQH8dBX1Bf?Qd4QH>Mx=!U>djf$vj-x5!Ww7sUIU~uTiJZfag112;;B8}TaqfC-i7>1ro$WPbrb7GJMg+qt}O2=dprMH*_>*apo8eIVq!!u)!zMcVwOwd6F(+07@&m`H6{C!5bf6W*btISOlH_4RBqL7${yN`en!s@nuP{>P}hpr(ia!2P!?3+K`CP$1QqxZ5h_)_Jl@&?Wa6Xv6-Hmf&JNs5{|<iATKtvM-52SXZv3i)GrJdMogkh~U!>Xk|bVEVS?wg<M$AJDp7j$9`gf_RV{Dc^d#QZu}35T;qQ8ekQ&rBG;;Msu$fJWD-^J97l1hO~Q8OO>^tHFS4t^f0b+8jGo<)Qzx#*CBi`<clsXWX921Yj}S(Z}Q6Vfxb!q%ZG3u)7SFV>837m0=6?tYhWuuU6vcqUgl4PPq(az?Zrlk1WdT=asR{EXMM;$0m8D<LEy9a>^Nw?vR&OZQW7LRILBl9M-Ms?Jwz*=oOO$Qd*sS!>>1tU7lS@cge#+}URWs^mB&E=hb0&KCAKNu)d_1jwCRITup<SUNIJZ)jLoVO13cU<7-WN(?NUR<-`xx;xXuOfSc18toiBtWSs0+Azi&vPpD`3i{Y*K|u}WP!)n)@cH0}Apeb-JEL#$Otpxe3UE1dRCiT;<;C*JxkJ4ets;o|O_tyA3Z!0=fdU-@2<h0+Nkptn+>A@9utD!4do43>gCDexx(3pWm7c~POYAbgcf9p54~9Eb(VjuXAY5;G>KD2{$TprC{hxI&%O=fL)q&A8m(;~ruQtPK7kBIfM4b$}yS!~_mEiI6@MD8b(Fj*bwiHPHvmyn8Oq5k!%YtZS|j*NZ2x@O*#OzimGhniwVfq5lj{mfEB4JqjU@aSV>;Qdx|n**X)6(uH~#YMW9U*6bMHB1)oikwPt!ea5dn;N!DBS(YyLB|MvUD}Q<%$5F9y5MLSykZSLeA*<p!N=NJvUlcR(Td?D_dcE~vzJEO%!viupc_4(fSN)HT^yCwYY<r2;l?-*&?}ASX8LE4MVda90b{G=842Nb<9Eb`9dHdq|CR$;lw`V#oh6|B(k~XsFx}mtIB;p9SbVog7jht`9@3y*K#^xfp$ZPV?MEJ9@1Jvb_@C}FLSUvdM1r?1du(`3oO?}f*4$p8z`)e@VW&Lnl9WhbrukMN*mJoryJwq3D1K%cQ*|S#23BCS~yYGexM8NDo)L7B=EHlWqxjnwo45!KMgT4#-O=*zWTz@<gh*0{BESN;&!a9j(k^sMlqlf`8fRIpBEX9knL-kjF5><ZNRn*h!-|U0kv4G%+&JF}&`xqNec+?T}r|Va4=1c^xZ{<{)vx>8=Ou(Q5J|k%^W4UgrLh9L}8~4vq;grycgF?o0AF^Cg*;!*&tS*C@T+Sm}YqDqnG-Zha6S1%oe8gG}@lFbMm-W3Hd1p8=BNqMCcA(S{I}VqKxK590>FXz$Rnn;X`PGg{LGrBtMp1h<)SvlwA7}RwxyZzV=cAQ}mG$=O6+N|d3=YiBoq*WTbAhqA9aPO=`C=YEq9+Q;!A9XDf!Rc1nEA<Q3CFTvfdY<h%6ycn4tk;_WPIq?cb8aWDI+vG;-zz|v*0o{QHZZwU2}!lFXfYK8!9i6w>hGF86Bt8*tEK%4Y&R?5<m9|$8Cz;U&a_Vm_sHg1vd=B9+pIjV0U0+flxM0qWtCw<m(qTHAZ`qgv#dLD^tJQKX-c`R*}c2c+Mo12Q)>H`MYBh5Sav7vtIO*lX(8Qmn#Q9YN&MU!fuo#Hwk*3lXoOZdyz+K|CHDeB)bEMKFN9r#$qO^pLaJl7EOWE&M*&mU~-khx#m*n9j_*e_+C`<WlP}!&}PqMed&U3MA}*Y>E?3pP6OLFvmKeCS^ovs@nu(rt-F@Uh2Q7K7^S<%RPz+~zToD*+26YcJLd2n3nd&P%6D14tspaimyk5qdh!y#GCId?O^ZRf1|`{!3Yr{ELdkgm8P%@S8O^Zg8;VXbAhbI?@2a=YI}kO*dj?w%6x&fmNxqHCSPGFsbh-Exs58I~v8*_S_BLq%<uB#wVs*TMJiBuI0@Ts9IFSJt26JR}txDs|<F1Vl;%K`zX1sC($HZc6QVlz`a_fKH%GX=(##c&mNC<X{n3i|TPzfojr31%An%aiXyIkTJFm-I#&y?(2Hm|os{Irf*ODsLbEMH7fb{Y~}9Zw2a$+&xo<>nuLrI@~}on^juhxMX&2%h1kXBZ)_kZaEa#Ww?W9yYkX7bqTk;0&Q`92szKn*G)dZd?M;yc3QM#kwk-Wj^oMxP-xJho}%k43TIj5fz(yHo&<8$S%PE8Hwu!BWaF_^VliPKCPMPg&Uaga%r2dO}XrmXA`N^zzq^(DDwEumSyqBmF7s)^6ZQtihF#648R-wV0{VB4>ZJ+0GenB3qbL#FqkVNSS#dQt_Skmhxq!0X7G!6ePA#)jg;n(?{K!+GS|Z*e9<dEsFe{ZX7&ra)S)UQqfS9FVduVyp;>Qd{!|8kje_v?h+3x9k^M2oWLnN2r3$v`5MmNE7^9M2J7ROJ>%ieiW%9uHqqOo4jsWszbJ{m_h>VpUT*<0bjV45L1%Yw^nw$}DF8tww8H@UAEXo6*ue3<&aVp?TZa9c=k)q6=pI!xK&~IErlqLAe_K0+vxwbcx(T0O&s{yA48mu9?rMpc;RjUpbFs(iNcO-%e8*J>>!<Rll1zH-(W;zLQjMD4gLZZRd=TsRILM!8E#W;7(gG-NzHY??wA8%nWQP3GyZ9HX^BE;xy&qXjXmFSdS9^`(ho^-50iF@;vtrEx!0v>WD3SsUoh8o!bCJP}MO@E?eA}b4QUR)9Zgognb5#qOh&a97{5Vm4HZGZd-rSoHg0*f#0GY6pGg#gDY1t02q1@U_IF(RVyzc<RpWmrr9D{gzr*U)$Fj#2>PXQl3W`no4M3u$TbuBcS$)t38A3wg;dRSEo!Uvk?c@tyu^iZ{_K5t|Uc9(AK0XFN(GdBVk4TqD4gIzZI|Oqc&;9{X&tOHnIhyy1b@CcDCZt7^!cUZo6p*UI`qr6(crr^py8>_D?8qlsRjJcvQp7czigb0sEf7z_T??&A_sFAHm&&yTsxaO=uoL%B5`<EaAhl!p=G|A<x-Q=HI4=eCWK!eapgZ`nX~cC-{pp)iMU9$%b+`N%~ykA4#9)b_`Z36)eMwI17mg7(Z}jP?uR=@$-ODop}8oPw`z#ITHh4&j!9$ayY6VbytI0%)4>1h=%dgivBJd1MJ5IHYK@Rm|t7QW5b0EbXWEHm80iGrIr&cSTj*Y@ae8pDhM~CNF2o^IUT*AW6YIUZLo+_>PAJr;6TM?g#+~gLKUTtWx*vIx_{>!YuuswiAB{9%E=_zJxUh(z&haPEL3lto4>o5&hyw;KQq+Q>>K_At4UM=LFBg-NyhHlUw|1w0>avI5F*k^GwWVNdqX+!ztH2n1tcT00ADT9AQcZ){XEV@eL3>IR_Ey0j!B~E7S)sa+yn67w7-xZ8YI^mBmfxWU*5X2uScltx8&Yye=h`hqGy95w1x_Rr$QnhKMm3OMfiPWC&0NNsePlEYzfc+p2xrX)hIcU&=Vrc@qwaB{}IW5^JpdgZvib>60mAy}o@qe3bJxJ9GV<CU64{oq<>9tzQrrGK4zQJ7!MiT0w2c$K-#}LFU+#99)TdSD|}W`cm(s7vjd%{#T^sIGdwb|9H?I6nUJy^^%2nN-xD(TDhnc;$QyHDD%Ua@66@WNjj=evIyG-0i?#BX%Gb&m`*)j!2R5G_3`9nMR=Ly-iE@O;^earXco_qUPzF*{1IiP6sFYe{Ly#%>R((yTo`8rQ@V)l2!n)1>XwZwVLCfOv-f0Ejn(WCj^?3)2oo_OO{lbJFJaTdT%P+5cFbM`Lim!_|Gho0_=EB(ndJi+NjG0r@w9(YVZ!Jn970#@R<|V6Ej_Xk4fwJW?YV2vM{UI+mi0)|47<BNx(v#EK|Vj?#KVQ7@m|Kg6b)k0YN2|;C7c73nCQzjFOKKnv2}I;CM9_e2VW$@)G=s4pqCB#3@U9LXVE5hbiu_7A~ew{^*+boIPTkSee2?l=k`n7yNigLUCVm@mDxH#-(tok(wA^U&K|feE<L!4Bfm&ySImCs4KR*aS6%s7D=q{G&ZkLbSyo3!o?(L$&{#4aG+P<u7ZakFyxlwgm+-pE@N&bK*1xvpXlZl?4weLwzCxBsp9xK9BU=O;2qp#_Mi$=z0-1R08LFlS=6U7eQ;j1&K#4^u9jwN2GU68sy?(u%ng7a{W=W9QdOSr`ez+;*Kw4@41>r3g%}@MRm7+enHJa~|36M_b-+H@;g!F+WV0(Q(x=V*&6%nnfC>ssV{HQW>%kaRYS<L8pGCawZ=GTN_leZjkC!b0M`epxF%wxCM(y)<10y}di?I5Z<o<Rc6E`^lt^&dnU3Trmz$vaT-9D8Zb`C4@mY82G2dHhyKEtsNP7^5i~#dAg11I2zHk2LMZ6=G4me|#eDDlq<KP@N>^tDu12K`|bSZ1^%b(9?BknpzWir~6F|TW3jDCH9sKu!W)Sa!kqnvEdJeHNW-}+8@x(Q!?fQfcR8P$B^ELCmeGI5Gjxl`Ak+j$ikfdX}1qRI?imB97$Q>n;xn}XS^U7sL}M}@<WLel<b@*mIcbUu%$2zDyX3IlmM_%dlN6lO9N+0yvKQbv>WmrPd>+Rz0WCA<0|oMbfF%P#tUr}Q__uNSY((0VSERH)po$p#<4M?1w5j!s-}t!6JQ_|MTU|=k-vkm!1REpJhN9eXfXtXOX#Q-ePb1M8+tk(7M!vlBWq_~f3>t1;BJDqf7c5laJrVsYYkX7g%-46qlq(D?_x2rA@|sWQ}L}-AHVCQ`eHw5z7^VG2xU8aozcElu(y8w&5;QMA0R^v0QHYPZsY)sRwPfnO%7vC+~#pjEl8{;O%il)1D__WrzqBdL!92E6uUy)^UtkXfGb@iE1jE@x#GZvlYkK~o(zhj`7AfhR(Af!)VW*DAeS6huV7C{de{@?hC0+;Fy?;0-%<l-6b=)Y`cwQGm5@`vJmNku<2<<TWk3YCm~?vpp12##4jQra8;PwS+iW|4(NO&xqf`pm!i#O#!H34+w|OJbZ<gz%fA$1UZg}3YBuY0jN@o*6T_YWD67&lH-Mf)wWb$KdDYmOakY3YI#{F`F^uOu^1-sLRN1R=A)krr+f_8XV(%V-h8_)yzlmO+#9#b@lk^G=gZ?tFxqum*)8;-wS#-sn$hXxi-7#>Qn=<1H2klY~b;(_aFl-XgRS+JQH)v%8z=Tar`IIU5(H}?+oQPR@Z!xkaigoAp<vW>!Kq3Aq0BYueuNnd^1xuW?2?J_W2a`M!hvP3FL$4=vJBAN1(QZj}oJ{&jtNa?h>Q3*rkkd1qH^o*u8Ehmm{TJ$ZcynWY%XYCk$!<8q%U^LiiGdU>2j_5eZF&kx)@?W;kxwt1T)zl`MYVAU+k4~6>sD$@uAs?rFh1rak06C|iM>HX=-OD6Zj0hbhnz1+Sf!J%dB2~77*GNYxJdrYaKyct;$YxNIX6|-qET}-KgP0=UrdaMoB2Ogvb+X<K&JdlqMk+Z=PJ?2qE7&9V3mx;)K~x_$!5PpVo0y6B$a-%qO|}8A8sl<T(<0T;`?A_ewd`qy#BR0^Va_-PEfxWp9Q_&>V_a*j68x5b(w6rg<e5NQRJmU`y}BMsH+`cl($%!8NP9}^;FaEnwz*MFz6-eNl=zzV*&E_Z)`q}AlJmt&QZ5f<5=s_%hDY_Rd~MDHm<ST=3JQ7LZ=NCt4~sGv5sDllVeDRti4Xt<gGC^kx!~vS@&P;YNE~lh(sUhYavc8{v{_Xwn}#LJ@`6o$Kd4nO@qfx~8ge)p3qpU{rox=QuFfdG6_B@EmN7QwiN#py<OPYg=#zizh*7<6>2h7O{wgYu|FvBytkX?O$Vlb3d-nx0W5lG9^4&<Z*Unii34%Z0;XJzaImR3XrK;zpQRaJ`rhOIWE<C=FZE|>~>3VFgFE}yiY}(#Y8nq5S^|($JDZ=puqDN{ONWl9<z_`5$IrwS?8bp+4Mf8Ze^EDew$=&vC*gK35$i+n6mXkfREYh?U0-g{|u#vSbGz$1a1*dcc(bWoz)Kt-v`fitz@KQ^TYx@1P3?0VxO?4!}3Jl`O-m;jN1KSUKCZE0Gkj5vwn1%lFv4*L^PD};AQb|bQaygMliOm6o<#w9iu}e3w?OS;~sU=2G*e33Rn-6p_t{D-+1)wz#gIX(hIrfgbYJOB(DNBH~(7Pv8z<$_3=b-8>#=iGBgQJc_r-_fp=?epKD;#8o`awK|qGDW#$x;4_12SWxCo(_WxnRp5Bo5PD1Gg2g7FR=1&M!G|K|#Bi0SrI@^ZhTfOe|M+odF!eWkc32Cumg~LSC5_$;Dq7L?U@^^?>^0&^*vW*IsqQ0P+w=-lDZc@oa%AvMEk<PQ$QH2t7RK;s!K_b!duRAXdg2$M!Ocx6z;m{2_D?pZ?15dTQgggaX%AxedN^0h2b1;J8BafJANRPCt^h27zV%ot~LX2+=990bHKUctpWYgzA~|CNsTuWPa<P2Aj0>d%R7nDVmuS(tboB=G{R<7%WF$jrkpuc^bNXx<qVQ`0FrQknLyGe|~<vCx}e6tw;}|jp?diJhjpqD%uEH9Y9BNQ6S?ORNQE(5g^Y>AAnL<2u6GdXbcHiJU~}crn!^wUIQaE+)M^6xd8g3NE9Ftd8Pv}q&GmrP@=$M!iZ@VR7xpRN~vgi$rAv83UCl70U!Y&0e-FfYP9Y{t4BD~60`L?v$DBZtHEGpLKj-5R<c^js4GV?J<Y>(6kVf49-C9EghqcXZd*qF5Un|yqvQT3qUF-U3Vc)+-s=#eE%KA+j_E$_F4Y>Y?otK)nPJi$^I?dB6K0^ENXtYxeoUMdN!$yWT8pT!l#f)vK8sqWoY#X6yPJ-##U%9hYYh=6;SwPUvOJdo32i7;GSw0m)oDh@v?Ez9p43#^uhPgdhcs4UO_-uc*h$G(86T%k;m!`JtV$uPb$!kImyt*|aZe&Fb8DL7eI`n#5uzzekzZEvQj*8(nRGweL+4`&ZzyWCV;Ss4x#F`C=5R=;8%fkECVMDHD760*8or7+^Sin!M^~*^Ga##AtOGR+W)BPq=HQ1{zR;&#Yz}e8Atyb2Tu&(6ucAC7PKi^hO3dc3$uEse%XfSi&WL*xdES?&Br*0vR#b8B*gaEPO({yK9i~)LSw%cfUz=q9KvD7$x_8b9(TqhdeT~eFgX7tW`?I`rvG_kFr?pc|qzq5XT_;i=B5@r1lxJ#czqs+<`=`<KD)Ur|qCYhED~(W)Gna;R=4@J)3YSAJIfY+jSDT`TG;K@d+Enj{W;Lk?KCJXWdKht|T&xgN_`c?nS$oEnQ7P`rL9;NG=r{RA6m!eEBC$Vol;on?S69iM^mC)UB`kjA@hFm0jzkjS5f=sPS^2fG<ie=oDxUF6-Y9OamB>72walXY^<`@2wLSHO_|44He4pzU={*E_DoPpw6p@M@MY_pXCmJ&!iBclvO9h1<+P@SVDG7;9lK+D-CAx4Sj;wqi!x*10$62H<!=U~v3R>u4DuvWyWa_Y7UJKQFX;qo#rf<AS!wV@zpO#Rkq=?k$KEsgE{H#=kjFB0(+9CT_fh_fZ<yww%qq$)csc};MaQN9sye`w6KS_c*8FpWB4{j0C&&=v!oc7R|ys3>M5))N2;^9tW`bqU{#r-g@C71WuE}v<wh={aE@fF_WVrg`WcEekSL~*K>@(77p7j}&3Q`0IM?j&zWTAedd<A^`0&_>cs5yN>0Vp|b(g-S9rKNeO)+>kFWuT5CatRfWizw&S@bT6e3+t?j$kd!K{Sy{sI^s-UIPmP2pLDaW1vTQc-jjw7NoOQs#gV2*YjTGHMTtp&X)XQ+t!8>y_&d?kO2uvWsg9!k1csQW~03HV5pfdCT45YyU7$n0C*Z@Nc0cfCs1r!3vV1oh%(D1@EV2B`t2qp-ypFqHd2MaosFanKS1$PC0uniVO5P%fThqQ_q1sveOKm;2&Kwtqq7(%$9fx`v}Ea(6Nc|g+-R{Dd74~Q!Pf(j}a>ch%#;O;|&2n&Hj0x6Vm0Rj*#z+poI4<s}|!h;`5fCPOY1$+<y!wDx4P!U$pp!TY4LQ-U*Mn!~siR2^^J<xD<N<ENvhAEae8DFA`s6=uq^UQ+SPf_VY5z!^RsdF?R^~VQ#D5LN)l8W}HnxK_aF{6y1W9l`vs{MYxO`~SUDEpb<MCFV+sTarQPR+2+idR02gi3v-GzyXLa#MGnkBQ4E7f3?Pikgd5tA<6^thli@wfp2(Gb$9K@s!j$ml18|42#Ni<7kUguhiqcJBq5pLotn!gjMoky_y(%+M<*Mi7}`|?GBAj0s=um00UM53>1o@V3vo9-nnx$1I<#%Oyt9uAQBKlla3k)1i%0Q1OQ@#1q28Ih)R|hN7zA(&vT=TaU3BT&9u2>2_Z6uTv%wj#F(TQf%#WNQDmXK7BOPx12J0Z9Iggo7?}x5IVDp1&gh7AuSE7-HG2srA%#2#^fBT#4GtEI-12@3Dm`%S)D(%1e=g)32<K@`%OT4*QYkciglUnyooUtQUEq(RkP@`Ts*=u7!~J(tQ%Hc0>eo=oMgYpF#Ty8siK&vj;INDcilAyhTm6Zw=_i_GqQMJAv%oB-SLj&M;9=&r30{W=Q3lVV2`QJ#omzS@$YX(b(7aBQo&an*Uk%#;0A)&?h{x8tNegMH-8XIVNX3M{`x4HoUKZ`@MtCI3Rh5DG{RJRbko7mV8cp~l)um3;&N|||_I4oShbUKKt){tUk%C=K%c{#%Zt{L*<{)dKoOBee7v2o5s0w^nhE`<XF1hA_cr}AIoy2tFv5S~-yWwZ7PQS2pEpUg)dm&hQgD1XF;7pg^a#BDd6#endA>c76IbIW?ln<4DmU%X7{fg1*@x%{=HKYFmBplL0R#ZDqqNgDoFQ4AFNm54^^*2Jz7-dXSNQ|@m6*G69)Dg=#r^Z?sV~H7?IHyQ}yae3cR_)jQm((EGGb%aaM@Cx$(xJLIIrsj$iprHpJQFe<A6NDLG7DM75|r|$*eHL))?{d4uHi<V>t{YS@GqkFipb0>no~}j-ZMGPT#F`RK5WgV%}|vz7OZwd>JQl=UY?AFh9gA*ehmnWBU>sG3$-(sp;$^jx<t}*ctUT$Dk}+p#Pjz5%?_wZFlJ(%%fs|`Y_9if|HJ>o;olhWBXF$2(Mk|i)A7E=T8Lo#%-G*vF(5tM{M<GT`B|-aa4c$xQVivbs@TjH_qqpBEE;H>#4l7@Csj&>l0s2R^OWF}S&yxjNfxDzM}QY$Tb<R&aL{Z7xEchjh5|O_QCzjc3xSsq2yje>h3I74Ov({~me)DuIQsnRlvgcFA(R1>fmFpdR#@z?*4kfyg!-dLRq7Q(-e&@eLBSf{XcV%kkgRjDzf`wnP&yde0ggDp;Mk0l7|XOvUoGPTVuYOdzNpdlAS$uQLvc<Jmu8n!#EraaKoggH0kva}ksYe;PQW*dB+r2i=CjWIc(7G&*E#unBwqaV5~Q_tMQO7e?7(9>%Z9a7xqQs*S*7AhYWU0Zpq*RhVVDRb)Zrk`Tz~=Tpc2OT#{)ywQgjB7X`^o_GW-4|`w-J3a#Z&%&5~?VCD&=Uut{#Jo)qW=)v}^Z1^m|E^a9^=?eYieD*&@#3ykX&vcOFI;8g6!W(|_IJ-nRa3QX2oMGEL#SlRX{2yK54B^lsEqo``+^W}2lcRW{{#5)=qi-&}VkBI1fj;4g;0ZV@RijvVl*IBT_4Uy+QxMtG)*7j0DvChZ&ZuwTKQQs8)63wOx1HQ0Q-J>3xSLk!Z!P3i;xe8Zcwvm?uqBA{WD8AzPAkwO-+X(wZu2)(MTTc&W+x&z|91dx3`5I}r*r;`+fDp=Tdt@8Si?!mTO>YM>52laB?Dp3%!=K9kZ*ft*U~HU`ts-MD7=`#mQxWa;T^aJ5#ooGOrr}a(Siu7p;d+yCjNz^#Vxf*JzzU!qsvtJ~#@$QCtFYurn(eZSQ(?;j{x@5MxECdFTMUjbUnM%h)<~95thWBS%S3POKNh}i1cpi734*@J$>8ZILa@D_h6v>A1p(>G4_7-DT7io@B6Lh;nc5c6vR1`{lH(*oa7YVLysZbWc$A$oY~PKhRh)9jmPeYHtdc6V?qi5$Z^}=Ljx-b|k}F95(<?e1R|%^`YuUw+kB-<5fZfsPtt~Pose~={PX3jTvG@&qIWBHbRpBD`YSM0w2!=tk3X+<2U@OXQcn_AovLeMOF0a4{aVN{7N#k0v2F`+FuSx{+-UYjsMBR+!ht}A6DW?w72^Upp8Um|A<O=1Sj8B$g4=%r>+E~(98mWMpsb&FO>pkuzAsA<JLO$zN$-ARo_K_SBF$FaeF5HBJF8}iCkJOlBW@nTs2$`|<Kdu{is$Szi)`=;wDs7q4ZPM>v^stL@6l?pJO@3gkFL{Bx_>4!iMemkbJO`A8TJ{RSx3Y+*X-n)lk4d-s8bo!m6^ev%!Cf5SuH`hWq&-Mk%F(dQ-|b2pTiF#^(s?_(GhJj^-!roBERYNHaVpDnN(x@@$WoOHwYXE`kEZKn-V3E#5(|+tduGzH@M~%3893ePj4Kxm${?6Fwl%m_<k=2{Kft)j<dMBSCyf|F;*cq{%aG=-QVFT3;$2I~<JX}_J#KF3qmxFfa2|i6bd^U@J2?GmYZsmvLk5&V)VM!CbVgRF#{+-bv@jV#7j3WjFL^s&ody)9i%e!{=tu5iS5?%w4Pg^XX1#pYkD_16p2=7vF(vCJtTfcBTwRaAfmPRQnEvF!Zx=Z)`ww(d&K)WV=DQ>6d)`e?ia!*M!1Ateve8d&k1w`DwQHW@1QWC*4bvLf=%w0$du|EPe33Z(0pgff3MrlLj4`W0-vu9fQr<TF_TjgEIsfD1=ph*=mshOO4g?>=GG<P?s?vmnG=%r+@NK>qHRLY}URtyL+fA)uC#DL?+qj54-`#V0*<<V*cBh#Jg_f`d8Wk*6le<?Z-tFaf$5$vgQ-?iFR~<(g+aRa7tDs#GIdWhcG>zqalQ5Z}j_@PS7GUUkJ6qx)?`Hcf+OiyWJWAmFjSq`Dhlm*vqgvV+btP+7Fwq{(-_<~@sj>R0q1a5CEp{QX(O-vN4af-xZGD!;l19YNxXPNm0)UlMx^b$81QE<+i_ETpjcF<#R+|mzc8!AZ-wk;VMjlJE?R|iVKsr~bPJMp0iN7yQT&NiD3;Eh<j2kk9bz6!*zcUINn>L2=@bvBo{3Z&QwN1m-#a<;&s3ET;*a<Mk{Jm)P8CLmZMXuvPftfMzLp4r|?0~mjW3oUQOtw9?$u_Q|5#d~C64i?{?nkU)47aZv7({bm1R>q)S~#l?eh&rjK!aC(Nr;+7rUA^4mKp|ty&MuCNtrw`1<_7@E4e5-A|9|k<m$hekIWs%(adwBah*x~@86v2UL5E*e>V5p&f`0vmI~nd;x0WNtfgFjM2VP^hs5i~AF>vkT;p%tF8bj{l}eSf@X`qJhwa10e%tG;tei0UQE#fnkYCc(wmHxov;9oE6S1?ubv8l>z4LF68Jv3%k$A*DH<NjD<&^0-Q1W)dfr3Z~aHkq$1GTB)VJA)DcaEX;!=NFYK&Lq+B_|j<b0kBr=#)YUdN6X;?1;H4n@T#ZWv+g<T&6hj;4l4VA;()IM{Y<^mZADx4zmQm*+>=%u>y@{nib9uJ2~9e5M(*ez!Wo6d1Q3Kh7{q<r2)tTVxsLOe|r`E>g1Gh{rt_5#}LBrOnzcvkbR=)LP5K*e9g;Ww;e)GGsfBk`d*@)I098x1Li-2P~Di%x~|IH(<kXl`CM`6VtPRUdQwCgWIz|PbQ5Am7?@kBtK9R+l0#~`@;NZqWGg|bh%?n=8$=P#ynQnAP)oW^2|_5vcYHL?PH>%F*P)1Hr=_sIcT$;=(OdqWg^iNInY&i|E)GjTUT?2L5c1RiexjBwJ{|@PCCLkl<D9{6<aYtUV(x8KU9HI#Ew;w$+~LcUrI#{!Q)d+?L>Pnv9S7~(kl`?$dpf>{K>l)~IHl=>&y;v<1P|OMD2phh6U$<25?%0w8mZ^vNO1f2kBYFXA!zLbV&>xW*{)b3vdjHgqJ{QBs@cfCo*xp%Z)*vaK`p%tC%13yn4nX?BGmo3cgw}u@F=R?Aa;3gK1H;CMCz+NhD<tzVk9v?>jfM@y3lltlo;M3h~x9R8k;Y)64t@07VrOfKj)LebL|>TK!X=CiqOT+?qSZe4V*!PP0ISp?J6%!b~I<mG`Boh0x#2k1awUx_;ae3XWR=}d3JrGPSxG=ul4pX!7F+g2bKI8!|X^5(UB$3EpD~{FJgugH<QA06QYd-LS=t8CAd-xvqtBIe%jGY4|9=1C?ZVBEJ*>q=_aq6a4`H?O3$PK+qV}Qlmh)3!j!KXUqUXF_pUK{7?NEgA04eTv3S!5e!IFE>j8i9l&-8i!Dg=3(DQB4?^`GDBsM47^9pQ!V>QBmM+1^1HSHK#Q=$4rc*pC{<B9=Ef+ZyK8kFvFBB$sSl=nj_aI)Ql!yEgKzX%2#=PTiM5V90>uzme(#r#kN0Q4yhiTa!J@){6Wcr}3jn!R+cDy5>1f!_!g!4rV&HQ?C~Sy^GbWC_}07Y}Pzp3sw>yKR7-%6DR?SI^{1S1eKm!*N_qPHYZLw(d4C!9CYfp?f@~j@3|LfHAbzP%?7dc5G58%M(Q`&GdTXqi3nkB#H`S<Kk{Ir#ieyh&$VXPmX8tFUCF5<z)n81x7C4D?(~SmKd38!$6^KEUG+;YRrOpAI8La?`)2CT!|C}-$eSjtAq0T^-eTO*X^AQmT$kYH@n#LsRNwja)awpFB^fRFssrJy7xKh#~V^#yX1e`oek(T0I-uMB!o<N<_)jAkDEP$92ge5T-;k9;2jt>kXI5iype{z7%DS!lMRzCf=NKH@Cmf2BfI(VrA5B4dURmn0^)RDhu^C1kO|$UHoUtcTXY4c-!ATH^oDbSF)q<eLbb|$Zw+&U4+*-&k!E#B5ReuDVMp2x&pt<-k>GfcGYK*>m9a~0y>QMaC1)F_OV%uFr0qzHKsmkG2TX0<og*U$p5WvZ*qnGF;q%7qx&4v*5oE%kd^i*6r3fg@^&3sul^|WpBNXM(1MVbhSU=Cc|HYWrUpt=Ur%G}wPo{wa^0H!w8&Hoc^}rDPZqk}4<Rc8x7c>C8Cj{$#S1KD?$o9b(B%XM)^U)p7oHa23Jk#QJE+wzIo7w>7t!Iq4h9Kq$_YC(`zUsZ(OTc4V5e$f(+&mQ%!Fq&`_xjLppizG>5!WwJl~eH?bAykL=ms?uG{ComC>OMcN`=J%buaq>zzy9QnwqOT!E4#;gTbY+OIn(+z;g%aCT?%pCuV?E{t~fPIHby;+HT$gg<imqFrJ+ciBGpYsk{$b0W?I@4e-MlSH+xAW>Y1~=kani64R<sjv!5_vz^l~i!nN@$CeFCgx`bWb(^T46+7xcmMbq6Pj#bjp@mQW)gC2vrSwWus*~lNevUWToyB7){nQ;9Uzj^ueUUIK$?p$59#c3WR86d2|IC+R9E9U%%dj-UZr%H%ww1v2K@fZ*JkNom#9!9E0)fSxq`C*pB@gD>pmitp29wa=zsNFb$bO!H4Tsk7Y_$zTYibfy4A1>unfx?jS+-IwY90pcid|&kdH#yYog}iVT)q@bE5Y>-AHciWr0B=`>*P7WE^I?}w{a<j46lHEquEaAw?xP`+aMI^@rM5m>q87KlR+d~T8v;*ifT9An&c>j@JUHXFL(UN?@EH9eF%@WbpesHTQ#nykugrQDw}--`GRIyrH))I)A7Kv#|d{;X7@Cb5kbm?VUg3;xw$Zl?f_lbLT5TM?s~iSaT|`uG+8bWt_JJ`AwIp%zisZppHr&HY1}u@h(z<fg05p?Gj0%}=fMe3OiG*93DCO;0g+0U%$b($<4|7hkP^?a63kNZ)9b0PKwmJUs6eX&f(c@(_+ru4JpZILANf|fex8?Wr_6fXoQ4`Bk;24fq^xK@OgcX5O=O<GV@A?n(+EERDfZJ<=dx8_t%LR5Ef~tiAqyhiXYC&phOusVTOjr5-O&B7lyM4>+_EB=)IKGUn~AYaFbuWK<Y~AZY_neFNu93iBEp@Ee!%}kn9j4h8ZNC81c9~M%L9Pl+8|~C8n(o!7bz51CAo^4s|eF@wk8{EWL{d~BtT(eEV9Y~DhQWa9aK%(sWDrj#e;ntKSJyJtQw@qKw&X(vsvhvB5iB9wy?Ak-M`EqegWc`_pM|khX1Y`EZ9<4HDD1B`R)R|Z38MX-8DDxXsWgWOoL5i^ZXT$Q@P)6wsc9~-;4WGaF-`g2_^uGE*Q55AiH~~lo8&PM4%kskvOc-gocU(ECUz=5Imgv&vKWEb6M*!)k@K@G99d{*DGLwdy_Rq(nqJj7xiK@RRsk_Xfdh^hE=JHu@SGMMil9)uC-M+5)Hy(xEe{6x(p_gih_|E{<&AmhTe-LoI`;pNa{{t4Wa=9CfZ(-0x^N)Q*?kw*Q&|Cmh<~tZpbBdn8UE8SVsp|7qlkP90`a85)gagrt5Z9cUoL);_V<P&0f)i>2z;qNx~rgQuKhhKnU>ewpBfW(=~t8IkKE?H*#}h)taykl->3|z!<Z%=ZX!4DJ~FMW?BRdy3f?9ig_btT@-{RTepc4B$ZNUq2gQ$`L6PJvuT><<D(1{16C_nH}$>kVAW&kYlPUHPA9f6V~k;#^xDsD$07`C>#-n$PIf}n!X5Q;u`*1!5MepoyPqu)5m&JhET?KT80IcbRUbH?yOhrJc=^0($EPoy`N15aM>-`#rU)p2tOP`R&k)$%lOJRTZJH!L`gGSnTYB|l>HU|yabZi+JNX^?5ipw_e4y*K8RhhSms)o(Pf>#a3=*zmK&S3zDl!UCY^$KKrVB=0ift7XYqj|%1?GN_h?r_cg;gnPg=e7mvLpd3fdr;1lR!iQye-=ZsaaF?GEgsoIFno+TJv}+92}I5jcb}H%uOm4rMjw1g+&$0l~I5=wr*I<7G~kX9GQK9Y;^*xgxP2fC=b?PYS31}<Cz#dmj`pzgVhEZB?CP?P^{0w2Gl3ClVf3)vY;~1d&90<JHzgi3T@vNTEuvd(J(p}1=~E;18Pvl{sA=yS*^4Bi7*tR^)xoq*o*~bWc1`&6Xu;fi9@Y?*>|b6aW3mH)$HQ{ve+$ToCgXF-{b=5T~Dwnt4&uRpJxo;wWHj1#GxuO3J}JjDvu{qQP<v5lLBRB8j$9rX{#dBR1_eM(^O<jQ8UegH2dj*vP>gG0=oEA83;3duncsOkO0aY7UZxWhiwIyfwHMhjUc;#E}sjfwMll7WT2H~83^>bNR?Ajkx@{9wsNxNfR^*QBuE-Z#hO0v^0`7;Myc9$Sq#G_0<fA@R8UaVg^IP=w1rhy6%32oYV2m9y{?3|7y<<hfkoosY++ZlAOSJe2?q}L;(|^YE5%YJk%=jCdGIAJ2XIwM6KT=_0}=*ml{}L5M6E?_>TJ{q011fpU_ihm?Npb-BDq*pT*cmU);XLrzz7~2Qz{|l2&c<uDBC+ehcCKIXfciRn|>fn@bTs3NhS4WXUQ@0_Oip%*KVDaK~-^9Zez>%`<rx&-`}J!YT2e*QTHurC(6bGOZ!L2-a^)PKq95RZPB!|#@ZeeQ!<Pl**&&My}<$E-Othe#n{j#eQ($xyF1G%ospX(yU(BOlm5RLAGax;!uPsBJElH2F|u^Gaq?{FbEO2q`TIEFy~n=yht4%h$FrMHIOkkQ-`ls;rQ1kWR8Z_lHEq`#zMe6{_x&v)WKe+$7oV6z=q#t(x*9uWyqjt~SIRb!K~;2aEbZR`(sn}H{7;|9Z#<#%Q)=6TY#)G_G9W_Z|6q1~&^S)&+}i&wbS$m+>4zBE^82n2gps{h{syIkR{U8_ttE_mfzR1C`k=yvY81L<=5BF%qk6sDgwC3xkfv^EH8?bHAzRJ1THB*_IFnD)<PszaEkhr+u129+YwNfcs?k2n)(-~cfP!sgCn7(Nyr1%AxIZeR`SZZ;%LI|W+l+9wq_Q19joci8G&Js}KcDn>_DS1f8<lcGr=ct)h=V&oBHr*l8z2wx%}61`h>X051p*Z^sAjK@Gx>qHeYZCm`=7FWI$b)%8Gpv58uXu~OONdBk*0G>jg1W($_mo4yFbnr6e!_ipUmCpzDD(as>SRVJ&se~B|ju^aNx+!RMPnocaNQb>9fP5lyv~AfVMq0mjE@g<EpQQ?--%)W>Y&IDN{2WjJm;Ks208jXoRs21ei9GFdMZ-*Tv56=oqexP=x!AJ&ApQ=x7g*BSYjtlgs|mZOaEq$Is%a%H{`)LYb`_daL?+om!i3LHIhhTL@o+lwnTC5WPoIMx*hzR2jZHJQ5%tlZX1S6jv__e!6!YU3WURVOIhOJ54O89nXS^1s0W-?Rh^SQN^lgt6{9lMwq6VgK*PB#N9^;)u_jnN0us`!*txbx1)%6w)6Q;!pKXZbV`{k%Uxx7NJMqAd>)okz%ea`t7&B%risA17bc0#cjPD{B5IQ1o4Tjyp`nWEGy$Piz=EwC?LDpx8yj_FgW9Mag%-{fsABmDK#$<l2pXtrpHYP}+_CQByVfa!StO>1#8fj}p_0JnO5!dOE@~9wR0#nj8X81^E{D#9H&>jKIJXn0(k5Jg7KKsmi$#{zDo!(G7{*!9hNAo!2HQ1e%XQT0wTkX)<&oCo@pxKuukb`xa~@B`RhyB4ItB)wQ>ZCRJWD|A>#qCW3L>nO$~Q8>Oj#?YRt)>Mot#E<J4ih{2TxJ7D62-zX`<?eW`b%<RqxuOSsC^wGqh`}`0CEI49BiiBdKact(x1~%4{^qZY@wz?Oz2wcu=vIa;l`S7K(zkLe(y!<}Rj-3j+)l(V9~hCGB)s(EsMykE^!*Cce#SR9h1Tp-=BU;c5fOR15-K7aqN@Vs=1@>~6<8Z*EN%i-U%i9lO7yvoMvVsw$d#VJrrd*{HaRwb4}z6jE)OZBkozs<j%yW%~Q+JG8htcJph_H1>qA`bS;HxO2L{Kl!|SK2Iqp{kd{V=g%#@W$V~*DRs&i5poA(8;$;^TOdC1*A8Vja5E=}k<tbyM|U@)vzFZ><vHPZ)5tKsrXFWId>LoQjt?W1kUHo**>2`G7(F82gdYE=oKtpmrcnCp**=|Tgblu)jkB;}%a4+j^q<_u7SFwAtWe;?$x%L)9YOnb%4bjp(@CRG3ZrcJC+WZDhw*ibZ$kd3(VWzMy2aLU=a$qdSL}|WR5Ut@B{yu8se%=hF3Du}x3^`>hX;oU<-bVVBRhP59^v~yZ_%qCD(8Dt@^ckdp<Jye>_~me7^73?Nx$j8$Cgq`_Q;Vob#@r1Q>T))chd~YA@gMT+DH2Gnf~PN_Kw~A(zT|tpx>I>Y&?FPGDi9On;$lOh09d=KPvib=4XYtaerGfoL?J6>P^AWu>y;fo2eHHjSuo`2f3v~XL)QlJp&t5^V^`L!bPr}oQ)0^A-jM6`aOevb~8`RqI`)W|Erku^Rx4|NCI!JFuUEeYj>5*KsN1KvXp4t9Hpf04?iPD`s~i!^zp;E@VPH?pNz4$VLN?q$nUj(Yylx==v*8PjZEdi^mu_%*{i;5nL>#k6u=pP!jyMartI6w*S<>%F;^<foZ0#$Pf}TW2ZW?oBRGsH%Aj7wWkeZMD0*yYAEAhaBEWRjjnGb^icu$(V^OC7t|&rnupwm16LRaHAQP|es&3lIz#sv%)oKKH)jE+l2$>9Q_|jRgpELemM;-gSTLe3v(m8jbeU=ilu~~nTXU7M-#-37oHoD`uqyVbSMS;V(M48%2fDuJcdQqbh$|!ld$4MRb^y;wILi{3scii0$H)n%yivG~;4*j1eAc)%I!I3hVOw>pd-+%AX=<%@+J|U!`o4Uu-{zrnik@@6<MuT}Y$P$k^XY@w{f37_U@kn1-ARcV62%(WH!y;{^T@nimR-21xnGJ`7YvSWDDiaqFJeY+5GhsLv4h{wgqF_T9mJ0<_z~O{uY@l(<2xJ&(fDwQGh6g8<{ti$w?2tQrIHN-#kjN(Rhjh;9FdZgsxQIBG2<Iwl7EZJmo4{3c)vHw~3>1)Bh|;kWXHuc;<hoog3>4tl;FzpT#kPIzAw704)}nz%Sy=dNyCRkv*g&|nhXYdMYBzEg2@F%ccu^#EgX~lts;XLEVumwe$k6^9MoHP-RgK19Xx<L(51ErDpqR~|Z#Gx(KNrOc*<0~Zx)j4z?TKOX9uG*7MHFgNN9Bv{Xj5}FsZ+JEGG}pZr881hBWs#yy{ri(gPGJ;Ms54gM3yg5T&+d8Tt0gyizh5Dm;xGYSAC+zO4rmse9MEiQyYb@JWWmxJd^M0LrLFja_I_Wtut)>n>Cj%`iCv&59RL^=)YamN9uAQ!Jd-tCR5d>##Wo{p*&NJA8X@asuB!(D&VZ1%*9%?ZTl9m7T8#h4US5|rpkd?l`3OVCf@O}>OJqLJRS8EY;hLZ7hS5Rta@ctRdH64MGT?<Mf|xc2JL6!IuZ*Di>Y5u2idi|7$=1<<$R6B2B*m;9emE??>j2pwrOpzhI-fR529_42h(O;Hhdsp28a(70|8@MU}J)d!$SBsGJVn4douIqO|VDwLfg@zwo^lc0DAplH|CeCcI}1wo#uuo`uL`DMTN_y?n3$|O2@>xE}Wfss%G<AkS*D1$S&iQ7(w;l+*B2tswA^h3PgP>8K*3$)K*Hy8UX+V0OLRa92^q~Bm#jzpoek3_jKY(6A8|P#27&slwwMVgRDWu00sm`Kn5_7FaU&<YFVv(kM&_%p|=$uL6huSEkDWhA|zzCvdh6wW+)zDc2eq0lVxFy?l<Q?rPk?N#gb~-6>MssOr2pivL3M8l`T16?!ILSwwBb3ZRG=HvsxPYl*8}P7&50`Wlyb8lBkitR<FJ|HX?6T2I>U%t790zp7ev{>THcVO@l$g8~!OyGDZU{9~B$92?tj?7^W)XS_{quCQouc9TXIZG_NZl87?T|wyjp|Y2{<*=krMN6|!7^g`+&A3up`r;n4ovWZg%spf^~f<Y2n-v#AZfRdn&+^>QD8O5Zo~xKG`~`l-n6g<?0<+Wt&K_Kkcpqh630NYwgkSP?rsqCn8?z|Q>0S!irC&8?qxu*fGq|Ha{(>&LPLR2+5SS!@GCr5|OJc^w;r9Jb4aR-afztMReGOa?+9G-%osCQ^oW@byIasS=DT%D-sh_egY077D=tD8&SEAJ;C9{~Z5*Jy~$MJL*!IYUvZhnxQ?0YXdiIm6Fhf%G>|tKnFD($Rj8(%s2M8^J&(VBIxk!PD*Pro|L;&P_eH(ubDgPJ`KOX=?|V9Ie(*DS2g#K%BxdV9-G{$iR(~OnsC|^)nFqHaw0`K_FHY(^6q9L+fc2XctVi85Y*fjl-T1d?7NpFtsZ}Aky+7wrKGag_Ynj*MyI*(Yg2G|<Ksv}zsxnIXvYt$U=T5|o`MAiwI*-QFU|+ZCGklvwBhU|E^Fm}KstS`YAHEy-O<?ZjO{d_l+#b{Oe((;QB%iOG`zBOFn*Qw+?{T+WigdowyMv&W9#2K2eXt^54t>$QdMbSMnvd<G&sOYAb2F)ttt*s`>Zl~(e@YY3-oNSISr?In?{bi_1&(o{ly$l1i>XOkxW!z{731Szk2&hS_CRh=ptql4=Mi6Vn&Ma#cQbrhP=v^8D5zn_KWT_3=jiBwd@8vBu+@?7(NKX)xezrkoiUSNRn@!d==X62EL!F!};p&(70gX(is&Ze0)4h4hZAUy>!4rNMOTB#2G#a;DKFz1GK(_WqMTI^2~YdF8Y~J?VH4Z-{A6`@TV?-lW;~%(0mo%IGMFmy7g8ug1(1bc%5hlrzwg#G0d<{iSIAHCasuvyNfTq8P59$<IIlQ@&BpYYG1k3txDgYoS*Af2-Fomi4$t>$ziD#q**4unHBh4_7V@XZ$c{suUP%vz30dzaq?F()`%vwxs={Rk3hZ=Mp;MfS)$FAqO!RLmMV$bENcN_Qrv4SL4_cdEwu4k0f7~m2&;`&6nnk}#tCn9^g!vDRzaG7lbCf)C$&_TAc}!78VP<PG#>)a2H}5livrxy@OK1VoOo2p;_Uloq_200ztW5#r?xhGeq7sOUI-##=~m6cbkGbg(=KRFjmY8%+C%3CY#1ummlxGa0z_Cc#P3Si&T@z+bE?&n$j&Ae<3(h&d?!CcLjbFvKTX?s-FYePUuPFMJg$arUn#F#vsgkmB<bYsJYWm&DV*x=p_jCQcH?9iBlk|>ypa1{oF(`(giUA~$evi)_~IX_(E#z$?ZPct!;-T;Yx*Twdxrfit$VsVSnZ1z>dF-`9U5wh+kT&eY|V&`L+N}9NuKpL0YlYZ>A6lg{7KaO-olOyT9vQ@Nq3KQ@<>S%cgKRs1J<+-lgk9(H?*|H9krZuFWD#@%q`2ZBEUCzQ{}UQuvFdZ&o8&*r$Xr+Y!ovEVSOXnUjSDc2&ZYzp^3};T^M$yqQfAGI6~u>qKig4UfHb-_!A4P`C6TIW=^W>h;E(q`1um#)camR&E07osT1A38TixlA=gLN71?AS1GgGxOr0mr3eA0>>G==H2EO5nhh<WF0B1ml<lfZNrxQ|Q_8>^touF8n1}&GY;35H>7x270O!^YbZa7ZRRbz-*dizH-W)t?!S#;c`sy1!V?Ea4eu03Pq3gT0{m+;cjmLk#>@8Q(B6Wt{M#_B>bh7nDiDy=qoKgr3sqWl>FB@^9=Rsb1J6p9~NfwH0%U9JyOujd`1_=KbgUyyPpGjuveA_A+D(d<G>*YuP(&FAEsMHI7-t)K$twOrc16z_bffL?$ND@uod?~d0=L0As1k>(NPofzYy=~24sdW)R@m66b;qcysbzUl~fy0zcV+$uIEj&(sbl)?l&BqDyQuZ~t|tz{X!$_7n{3KT0&9$kVvS~Y;_9)5|cHT0!+<?tMLb$yd-_aVv<EG2cMb+05uPV_>S&=g;E3lEH^0#|c;ZQRk!WE2dndsN#<%OZ`<R|@CW%FKX_>zR=(?!w2Vk)t!CPWTz;oeyIO^9B>@>qmZDXuqNmw*|DyTPNXG16R<kYP391)47pvL21A62WSk&M~cjs(+*yxRhXj+U!@5dz}9l#dr5F`UTvMa{jZX60H5n*a{o`%C6Nw)eGzBNg~tsJP>g~It!N=s+qVk7AQTfZ>dU7!@l@><25L_nkPfQWLOXl6NDXBVL%ubq%tw^Uat@eZVJG05_K^@{n2L2VF<>w5b|8le<L;f8y<pq*rlTeN;<%nqof1d!{Y<wm9k6ID{EPno>k(jDmy%5wh6I)S<anA)d(jodF3Fllvc-V&*}x@UK`F&9sr{=Z>KnRDL;Lc5Hg3l#o{o3u^LMnBf_f#DQKRej7MW{uFYQH;9X30rzyP%%nm`CWXo%iAz{+-nhKpZ_cWDOWq^$S>lp5@716&QsI!k$>>}>Oj)h@Cva>HTiV~CNh6P=}&6VIX|P3Q5+ZpF!#+cpcIr#fS6R0|?)L2_R+HIcs2ELsy2Hn~H2Q*RoiE9i4yx9sfnQ0Pg4DWzHED+$q?h7(pyQswu1$tY&&yH##1)3r>K*di3!ctCibuQumzAMCvEr`yg|5zyuol_tJQWe&Mxr{}rWVv)0+g5nI3$&UM`o<}S+sl<P^qkfCCrN|b1E>%&S;u@uFT2YP~Ysn^erh-DCX)rWNanx}h<pY(Fd@)JOo9Qo^QcXuAf`mONTlLE7QbEJdl5DGaKDGC9sc?U!B&P-;lvwO82$9X0tVX!GJ-w6yp8F!MK#&~cjyRkirbikg)QbdTZFUh*W>sO1dQx<wB$etxp}e*Uf|7n^)z>VjpeFjJ7$~a%`5K>hi}`RzM+@LHw@vT7Nv+&_Cm0=fAPK4a6dEs#f6MXLKNcg_NjlXcazFRdtuSn>0YPP(?SINW;AvX|<OZH`4mpDNq29^ZG_~O@4{hkb?tKA{+eO}*ld6Z<s0_G463iZ7)#g!o5{Q7A6A9vWpCg!<{eN51vQQLQ4CE$&u83OA=gQ~~&q^6;Jc)El>oZDeu^rom1zFHm8MZ-g0ZR@@A)GZhZ8y0kOzTLwffx$#YuRf^ZXg&_6JpHF?IkrY@->W+rxdA9AxI1q{6()xXl<vhCCb*$!W&ExqEI6p*pek5r+ru*e-Ocg1wIG&&dG~_3o_ND$;-3<m7{K<dAAB2L82=EmRf=Xv2T~%P<eLG%@zO<asB({DJ6vr;k7~qejzIWO8~RV(im3cc9gVpGQDq-ohB^is68?cnNk5RL`wV?as!YN2wzSv$V@45+aW3to}7?<l^^c(2kayalYC}+O|>LT2}~7mViUI>Wvn3a{Q2rZDWj^!oF5r7<|e1G9I_3=B~`b)@1oZGk1A!tQlYw6J+eoQo{+EYhOHNolxz+4rJ<O@LGy-sdnD3=X^GrC=wFKoe}kAeOAh3bf+P=&R;a0jjldKNKecsZA_C0X9%+>>`#|(R{Kl`}r_Mnk*6O<q_(BAEB6?xX>l)gpcszdrwwIsSK>161`1z=JyAkH|a=~Z_F}_y=RNmL{`to~QMJ1G@G1@&V9-_qESU{R88eDp>dQ&b+P+K#G&_o1(x!d+>Bcff9^^yt?29dNuSwSven)pr`Zq+-I6(u)C0BYZ_TSQ?#CwUeo_b%6j`#c4~vPWXp1?<1(l?|0-v?@>~i(jetQXuzYY$l9*&$skW70DBlLX%Q_qC`%#R`_FWLh}Aqc{@{rifT5<aegQOdc4KbMdlFt`74nafm-30!tW-7G<RFw0CUpM;|hOt9c`kJ!mkCMV9v)D!Z+@aDm|N4+9@mcPzGChbg()-KdqZ!g}|Jl2^6N!cz(PxXB?zXTxXkg86*WTo1zcs&!{>^-i%|(r~wssuitEYM=kr%&FanvA8SS(N~WChDGcLwYDKrqi%rq}P}oc`%8P_L!T+*-tAeURn)VL(yc3&2H-6H!rqUh3eQSl@zbg@0hzzDkobIS@C&5Ly4Z*8_sE44L&GwbT3)Z~U`L!6?<1){(XuqW@iKA=>wm#L<)(w`d)r=XTrSjwY|4#?dsgJHX>}jHA6ulM`aphk=9!em-Oe%^C)bm}5l9cHO4rIy^MQ5soeQc36Y7AL;f!fQ<w7QRuAqXsIiTiVrj&s=2;^fH|JM_!TC}80WO)=26ZrLKk1^dFeX&`c8*AVOKZ!W%ZHmv*)1ss>jUHp+3msu7IjNXpJKrVa6oc`?f6#z5C_0OP_M26GkQ?(jlqBSwJ@d%R~4Jts23nRfk=!ql4yQopBCOFvxyMg72{sga*{~kqw8I81R^e46`Vpt5#8&1SGNKo;Ue*4z;Xz~y5MMty)@}PFf!&@vMEF3v59-{`zJTUX*#??JWw9-B0n`kEwWu6j@d_wmP%-}U*E)gkV5vo$MJ+V+{EOU0@>zCG0Xg0xz_OwdAG%gNJ{0fF;{LhY2d!5)zud0u|xLu&5rd21-+QUH$V5S{6r97IP)z1ZZe>PhLvwE87Wq-Z!88+HNEk}Zi#pm`~T=XO=9myUR0wfCf*c%4>`+8+k-(cyAS9T%b&GO2S+~^s%Bzvl0kLQ2}LMK8j=v{01RlLXWXYStmq^k_iMM6OM!Ku5jVfg?SEWE=CKFOP9a7us<h=CMk^$e9pu+1CWz~Vfgp6yyqV-L98ksY_Zc+X=QMtdHZu#bCNq40z5?tj__1aVvD?m?SoL49t3@S+P45=&_3xBXZ$sPbm!U;e2-{F~QjX#)#9{*I+OL+Z9E;$Z~Nrc)y!Kgs7$-4BGzZ6pXWO67Ds?HB&MCL?vy&5i3`3UTvIjc=)mY)Twq@wVV4TfP(YDilAm^!t<$JxsZjGjOHN@*i_^dZC2w!B=cKHxzUo+5om)3iw(odZqB~jWg;>rB$Ex|Ir?bqjl!woI`Bx01eeo`Pr9v7jjx~9dDgd)Z5EPt5h*zXURzyB3{yu5Je~n=Uk@;747nVk#_UuS+NB)cK*4cqt4{-ZuifG;$!&OSw4qw%CPv$_kgt7&&IMuWC-RC@TIRO0G<A4g$2m;dOU_HTH@=(_Ja%lP-?<ouTaA<X{<F-M==4j%jAPEa~*w>J063K?|$WzE8bPeu^aQVP$*cgelnSiCub;|EY{Wi_$br(F)`m7+Qm47gjgM5uW~FdRx?}IGOJ{s_&{zI1F|~ak=QYK@22cjTBNz)7+!Zj_HY-8myZdg%I$<K0YLV+8PF;c$|EB09|xu|g+MTOtQ`~UfGtSE0~i;O#c0mg@>?Owj5gkKulV#Y4VI5&LC#;2bBjYp#k=n;ZX^0sEM8%P`a=K=Mb6P2z~oy>1xdW5Zitq6%4yXf>n=o4vi6f!O#6*sW7-jsR<W`u<bwI_ZW2LpvM5@I%f#@Pp+-NjeUOicmrBWKEt@5c#6!;QX%(=6_r8buRh~8LjSzSxlRoa@J9phVpz(l4Ok6p^bC|~&)e-%Dj}_db4;!WTr!6H;Ay?&H5$Mxc6p7PyeEuN_rL+{5xH)8=X1|dH5|hZAE0o0&rzER^{DEzXG!RC;aEXEhWghNK(#vuarVgZBxga4rQCCAlfAx>Z(!uhB^sKjbKs$Pqg6ECd3|gcRVEondHS*)~F{JF0p@jl9DZq?1Fl{s!)PG{Mm1$6jm&cRV01Zm+FYNIw90>t1fcosr8M7Z2^87A54FCbTwFZ{%5{jNoOL+gjr6I9>lYL!XgYv=j^bAKI4D8Z+Ot|XRn{Qp3NC3vR#Xc`qfemJ!1qy;0p7Mvv8NX;p-^8!UKULtVi%5!)wrqB>h{BWj9HN=-MiMKrYZla@N9(LAX?KC>iUoVFBW0tsz#1zIp=w*pg?^e6kT#%Ti-#-ee`YqRz0&WfP2PI=L|2esxvo%+I2rsR^N!y-@JJ&;Qr%?fsZz^_l5NbIW}|Is%~90N;owV?K#umQD3786!AESsbTJKNZgTMrYwa6Qmv$4%-sy;}l6*>DS0SAFZq=5Gl1+7hk0n^BLjOq`F5<ShfY5){2*xOBNtQelSK*5#gVMovjF%pkL69+pQbD##*#_0BUMF$azQn%^if`j;Z@k{1SUIFy_NRbRA+KdjdT~xoLzTk=!{SZ%HptnbC$gad7THo{k79u`%;TAcIyeuxKde*(5=0vsnjfg#hafoWU*KRlt;Ge&3CQEM9}qg5ogA#7(2;Yf*wEkr*utW$N~0p8=RU*lSYE?Sq72-lnPPuN8QQ3shNKvY)~dCj=^~2FF&AnEf=3k`v>CCF@cnzrZQ)3BbM8|O;y^AXO5*^^I)>LL7y^JUFq}hdQbph1+{6h#JfsjOj2%TIYWSi1Tk2+qH_#{s{{zkxSsg9Zf?@~hXB6J~_{4ezP0KGfjD~RS2@+Q7OyCD9>C;($eZv;uCq*bW&0*poij@|VWA#{d;X2TcQ#TtN+}>|C7+$-C(7lyl5vPx2>1)TcxY(x$SGMR&O@9<p_^#Fo;+iPrCg-EBU~spm6**JCSVq<b`}(L{dIkMP9N`?%<kvibPiP&zg0<p#Rj<sDdYHUVeiHr_Z;WJ`mgS}xK;a<13tFBCrf9KsFU#S4*->6xv10H65m!QnrOd8KjRGQpUNPOje9ieU!1`RR<X0s?HnDg5OzJh3&!YVC-M#ou9$35@o;xS5?1vTBmI59e!X;$YV_=hia@w-EFoJ_SZT+ULGyatbo30U^li@SJ$Eb&<pc_f?J9ryLjF$K+(|=F{1X2K%iZ^>IXaS1vyLSmwm2q_GAdb<q7Wp}|Uj9<51~gIvb8aZKCPcB-SjG2|lIkWO8^)4*fosJ9onED7kO8Nez5l?yDaSw8+hYBXtb-rTFp;qg352xFS5t2bF*%6F!?K$Tw$XOE(N0q$HFW5*`WGeIw8c9_bTPy#AbTntu^yJ2F0~Ko(P1aV;|70QtE_c8p__KMBtQ`XJt%01kZ1>s!A1vjGN3mwVmQp!{24&6e&PcsqtsXno~Vqi8w3yN3C<8e-eDRm^t!;GfKMl%m<o2X^IzD%3fN*4s4hquL3y2n-J)D`tG@k<BnpF~5aN`aqnM!?L*ABP5)`8uZ)xH~2>4+M+uzE7aTus`<y5U(%Y86h<KV5|_C?K9jLE`Zp3zFjzdjOe^9tu;s{&7E3r=<6o7+pJnDIu~I({jQ1?(`!PMoI|I7Z1~gDJMdj)|0NtxazhsLh6w#CS4-I<}5}N0;h+X{?jZLw<x-)kTdDiYzFHV$DYNYt8=q%~)KoYxg;%MAoVyd-l$1a-!4Ne;u_jfIq~X%e2`5)e*ko*g{Hulh*E?k~PDk5$NI3l2`6Vdo3i}^2aWW9oaF>j@r$gX`VARm5z!hm16o7yd>~`vKwA0eygfz)?JS@mcKB|if!!z3-0$f;;z)TtEQOhcz`H$8wm6Uqs{guLxegotTEK7q3QKTjLW?iKqv(Ab}8#R(FkedqbeO_!Z=ERH-G{W1Aqz|m%%{WFpIJ@f&a@*`?~^K0j?1*`5`h}ov<qO;0*<4$=UyZnb3iyo;V_L3}h)ZfLX<en^uPJq*l4|0=sJeI`*(<T53kwc0IrebUXx9i5{;Ca_takMnhr_fv~};#UVh#XXR|v_@EqY8^68^2|SAJ62x~`eR#s-3pqq8i8AHKA(0sniZVrA?TC0^9Wl(&?UMydBUWv6S;Q*j?FRxkYg@Vp3=SKWcg()$RIE#dBI0YOLo|P(56)WeO!GsWdwBFO9Ir-;M=Y+u>P42{Z+@{Su^<0a2bf>`Nd^k_VI6-2xFaXY1^|Tu#wp;ODk?E-5^W=c94TbSv|Veg?ha~Sf1%o#fzsTY9Pk-yX>3#`1@>_T4tZr_AA9l>LZsiTeH==)4V)Wbf)C_2{joL`@i#e%(udqq7c<j0Lp&bTwizMfp_3VP>qxS^cSQb}KSl)_(R763Mtls}^{e3pP6Px_!c7A+DGgyO)f=5*?y1*gD*swn7gp5Q)3^2`4Miu*ejsr>3rbOc_=1xU$xHbh2@=g;!Eg*SmvCD)@AXUtr!N6qq&+b``eb7$T5p%c>{in54qeNJmBo6F0E&P7)Cf-8fh~mn*9a$s-6krOFwWkBg|*Iw)dHCw&|7(grjKj<_EAAAxWgXQQESGl;7zu;z4?e(G89;}0~lDrq{kifzT{%d4<jFE!#?Z?F-NgDQcfG!!saT6Wx|^qa-aLn)JNaf3g5@rzpIAM6rd?v&X4*<fuM8{-eu>FIxJq~;rR5LJ4_t3YB(AURI;MP6y=lQQhv3z5V%76G@CAU^g+zdVxr-&AuTv##}?;|t?RSsm@QToh%*a~9VE&Aa2Jp~5<VEZIjJzzt6<#+z<~C6ADL>=hG&cX7j6dCV0wRg1-l~tixP4U5K<nDpJH526t8mm8E|+1EUqZG11n2G1~=8!N!`z<NoFKcgSGTZ)SdMAN?~cae1zQ#43r1-<if&kxwEyh=?G`W995%7y0CMg38w|Podn~xvYdCOYip@k9&;Xvu8fD$mM**Qrd8W5e~^e>?}I1hk78w0hpRcE6PkeskPE?=KZXKKd}7Oxq?hX5GuRy8ZPm&O%$l7!AF>rdm*q*C7zm%ABY`^!vd0pWLFLcgDM87;ioU%=)+6&R#$`p;m<y5d-;DV0H#2p_#GzW*y|B^Y{=22(qfZf$gY~1diJM^p1|_iEc(5D+x+$_?(jx*~pBPIood8x$T{LrnAiqmW4YB8(nBd3$q(c^(!BjH(B}!q4xZI-lKQOVoWNSRu8O(*|Aq#oW;Y|!*-9Shi9b5<ZkIAX=$Zb*1+7W^Fv|-!mUMsBoHYpdE=`VXveLA)!HzKrQYt_l<G8(E<u_OfL?a)9U(oHQhRk@3A$ib~cYd7%GVO-!8Mbh8)$xjg-Z1K)Xpy`>_E#HPlU+@oZYQvhtw@xNei#t#Zex1`h_@hv0tD$12|4$p^cOpu5dE8u@pDWI4Gb_mTV^gEbP%lU7P7ebejxlaTH`TW+yXnO{f-uE>2z?jOm-6MzFCp_lbPAOdx*n*n6dY(f%<@t6CKFqx<@X{I5FMaw5Gx{8e}~x_9oyZyMtx>hW@?~w82&>K^5IyWM@3jF{0sJ(K>9UGbbK-hOzRv8ev|c*FvJIXWLT#3aTpApCX%IbX$UxEhzBi!&P*eeRa;H0NeHQxa-7^;RAl!!rIZSgi0lnbRhfu>CN8e5>P}qPJl0g<3=0y(wzr2*ech%8*vpL27nRh72C{Cc43~(=dQjaR-jroZV;r<W#M^OlLXsoIauX`-&5+zHl4#dDOb0MP%}6I~Ga$^?z~^q|6|49QZLoWg9lR`^T@5pC4I<&k%C@D{6P0dd`~;#b)dl`F3h5K|^Mm1#6C^v@@AG9^e--DatWw^$&t<8`(KpH)g<s{aFD6znExRf{lb*KcVg?=+<>b2zG6n!ZfF_0zx*BO1Xe>6rNP3kvXr0^V6wWF!Yjdy=dyDwC(WBGfS@@`9Z+>e09myC}rrrkQLD)fHa0_xLL;p*&Z%IRN4@+PA#1UKWwQ^jfErf@0#N&zy*wta?Wr?u)8D&6yN{U0graflG0bnQKEi!Pvh&XJr6Y0Y+_D_tbLW)u#mcUWs8Yk1xCWzdEAHY$^Bgj;R`b7Th8f*2k03G+M0ErpheyV_-90MchKucUGp;C(zKosYU`{ns(s*+w|eMA{}$#cV7U^3W>hRcyzx&2`8<g2PX%^HJhLPxhOs(yZD(alS3b<&B~MjxID5*uXXy5Ws{NM&@P@Gb@qn#{*n`>71P=ZMNG%HRA6=nF+MSSrshQ&cz~5FLWkwK0&oyVFbfw&BStU1b+0@z80=eFW2ZRx&{9c7*xm!o&QZeh8)Px11!pJ)&?nj*pdty{M>S>Dkl1g15}Y12r6o<@gGC7@3zSlD^A;_ZrwD9yZfsbsW%TI-oH-O6lQc4k1j!xgszT9o=FXq!sZPAE{Gx^&|I1GW;hto8y0JFX|=jF$0;F)I)m4k`R<6wbBdwIsg&p2>#(nFv}emoobS+eF4pyXV+~3PQ=n>AX*@&%VObE&%E)hRZB<C1Y$w0nM!n*<&HT!5p|1;{V7~B-ht$1ez7LhqVH-SID-IHaZyeUE5&Kgr^W9SiDKpNzecbR2q={g{_?3vkf=|#?bi}NV)y=1tT;@C=;{x`#50!Xk(2LdG&mUN8bP(p;JBIj8j`$BXAlQuhZ6qQ9T*@PVG^r;?VrJAE*DlyJ;Ql`hX+*Swqr^ys=2xf)RWSf96mr~=VVx?W@?hip~P*VG=U*eY8B%+7V_M%hMVHI8Umol9T;!Mt)XqSzG}o8kw38j>_ksUJ(s)$o!qz3-IZ$b9C@0WU0kX-Nuu;3be~=V(}l}Hi5uOI%y`T|7|r%y!|f(y#@`0k!FwZRTIZJotrBw_yd7Pi=6C`3baN`q8kH~FnH%C(nxGG!S2!>HgCpArTB50=fO#UFYJIn9XVyCd1V$X6kdT2=_h@3aI0e1~RBG1cqamvG2Y%_5mVdPtf@ZOJFa!8FA{u5(JqAu|X<v=<N+bUTPkB{OA4W&!Cw+s1{4tpjhEy>~MJaBeoGmrH(D|m1KK#vANUnM*z($PID0|xW>RX7IDBUkV+%DLNf|hdCq#D2zo$g|LFECOhgagYql^HL_C^^e4RSO_jn=pd|)rmD2jssp8tQJ?NtsS)<HQ>>1!!Y4_v9;>kfi%d!uniUjkaav*FviD0EaDxMP-+Qp86zcTQMdSx-_(FXAIlISAMP{-CqvWu&kRSw{VW-J=7p^4eqjBlDG*K<Qj87dX$iqwU+5*3e8I#@iGl~+{GZncU1|JJgpuEJ_*<#ZUrU<CJfRYQT3bb!t3*eC|7FbG(0;3$Bka*H9Ft9E*bsjhjkI(9B+#A67Nt0Ul8TPAdWAJm-tqN;M2=T6Hj=5GP@ZNnY+Hk!kC-7zH-8e-;kFKUab@3GA6#)QS3|r5B19WFimx+>x}A}20*v;TRFafgKNjf?M-4~}4>;*%v!UPyAh*JU(&I{AHJi4dg5ks_&<F2buvUX(^nh8mL-BUGG;KKKj{q%|2`noz>lmH~YpsVR4;2(~nv^5kD<<%m<nz<g^WXu^^MUq(@J_L0mGG_t1>WxGy9c43S7ErvcIiH7SR0U9p<kgWr1N8Kl=BzuNkd%gydopQQ~=sK$Dd3-B&uK)g>%iM()B?kijq+qnBrofF$tkj3HKMs5k3Q}ncMj@Um?4=6Lcl2wUSa?A90%nncRSNBr0CBab>X03a<et+}Cb07*k@2f6~%<LNgFxS_zrjDkigr#87O21+%S2CPQzEu{CnpZc{+I>xG6fDvU8UDLbHpxcc#)3vKI>)vQhY;GXqF9W=!<gi{65sb3>0*@Mgnw&sLRoDZjfDYPEkQ!y#$BXwFM9a+1)RS)7iWtAJHRgYKbMyY%AvV!X%#JE34xQS4c8j*0j=TiZPZ-~UDV^$R)jdseEbuIfMrL_W}C}3|el6~zI$OR^tMTVcE;G|#AvXko?FC}r_=QO_@Br$a0_UeFg9Ew5DW-<<(wh*EJA~`Mj(T(9wib@dp@5`-2T#2@8v;JsuRuv=@M(eZ;rui#dr*E*ruNyxmcnT-4DF3?73{O6z{gPUU(=_;hGK0f?u4Drh!6ysKte2konFTksvw$c;ytu2h8Q#I#UGpi2ea}?qLqvfXUP2xf%<HqyP1{5|dhGR+6h7mn!$~aG@zNZWg$DO9L=ANWK8?Ob*2SDhMt6@O{U8)ATe9R-gQhEg*HfzXa{whfYbTNbk<HF;$Ak}IaJqm?m{!Ve!M68pXF!Of>neYK>i%@Ij}BBW<=Wt-XbAwDHL{&`NN%~jWgn&iNT{90<NHp~c7n6puhxOA=}0WsK>dW^&aDHz`A|bH1`B5!ntwVW+;bSaIzx}OG27VGc4k3lqyYD+Jg-59HuwS58^-Sqk8QHzlnXEwzk^wt_2y6)a+qF90wTd>F(F3JKWrSYCAtg>aVgGhLs(uau-!&Q!W`QWnSFvpn7ooP_lursxk7Vb)FfH$Z_!Xa60>~s&J+$&&MH7dw<mpek##bs68M_pdY{X69fy0|GN8Z(4?b{2ni72LCRJfuRH~(dNR-#v8Ns6(gQStSJd3~@5~{(NEIJ=daY(-&SUg>j<Cx`K8KRmHXks<}W~TgYUT%=KD}C@Vw-Fe8z&1U=<HV;M43fRg6s>>?o1o|sOdD#lU5(ISD>WV->46Its5HzZ5#KRqS;Ok{lIp=pKyZQ~{;ZDOPL4U@q{+o9ceo2wj;x$LWvM;hO{^E^-`X4*oYXVIZI>qcqR+CnYDHhLsLD>;g*F(@Os&#)WiSBJ5)Gpq{JQV7bpHL=E0Q8R6vJxU0X`%LP;XrZB?<y9%;tc>4@Ft!-G_cr{P#8#DvF?rrd#;Sa7pd54}7Yl5?B@)+-T=~Wd_uG^?`(pXrN!5se0{{$K+}-4O;XcYH#f$9n(Y!(sRVNukj0I5M}HkW}!Rl7$^qc%e{4B0m(!0`_$xyrP|Bjl`9K0w{Z!?HrhsR&Lf#lKPI*vGaV*|I0DK2h8<N1*YFH{-`E3YB()saR2~MuZPX8mQ=`B`@|pC9?)(2>ZTo&tKD<4>fM-8P2@BISP}zcKFC~qeuF1AcBk@+p;(puBD}ZH5qcaByW*#omH{Q|VkE(+?1b)fa(YOhvo}1UxI~)CAV<u=yqO0LlAu&L$7@{_){1ytz!E9Ip8nb$xirzqOzm;$&;n-60I`wc3$~skWXHl89XL-}|A~m>XIY{n<t!$>PHrbnwg%ulU(r4R@2+FZ5j~*;w!0*u;M!XX9;Nc_!UtSo{Hjv7aUFfTBC9JM#PQ7bYik|3HTSB&C9TX6NMj=~&DL!9z`Q~CD%2muDPi9=t(<*^32qAA5-d_fnADo!=&T1Hju@W(+D7)oFw^1i=N530cc$p~Tsa7Yq;iJ6_5nqWHgRxN)Dv1*IX}FgigM|Hp#mU2+utcx;PEbi#2v(i*Fev%~gcd9f=leV<=f0=Vi~0k}GXmF(`!zH@7g=jjv7gRw5k8g!!baQH-`@@Pc#mkkG{nhB^qF(O(E<4QUqzs6g3bZGK9i{c)May3<xo$r4;bu~)x`=F-jgS(Y(2$>6Wb9N{%4m+a0UZph$k3DcUtWl7`dn`2KsASpZlI21FeX^Sa1hhxJaR9a{(Z8_d7NT8<)e^@X%^yUY3)_wcg%HD5foK&{rBw6!3+v9U<A1lIl?ltS&|tAYf~r2uxn3)R8bW3eX>fCK05z_k@-LJHD8JK0IW6X~@uYvXZA1(56->S{&<MX3*3ij|;?U^=;5-olh~&i1lqJ0!JqKVl5X4ii?&D5q`~c(N|7H1?-oQuRJ^-q;Hbf;g(nntx&=m_$ku!6{)+GvF|d1)A7@glHIZW^Raw#Y#)v7pi3f^8Y5OJE2|N(A>+5C3F0PfV=?BaRZ)po>D{%O0x@S*z>#dJhBAspj+QpHl^{r)jT?x+XB=@?qDq;;CS$rwfNzW8Ux4D88!RI$%bMsWqPJuQR}wd5EL0{AsO4pyYMjd!6sOTE8H&ue-S;)@jvUMiR=;2bv<pv4+tl#Kr%T>!70}j!Q4}OWe)GS+pF+W%{y`+V6E3ThVqa8E%jVX&y`!)XqFzBx+ZGB;N8G>H{tf6t@=AAD=O|BGE($U@!Xy}uNJKvY%23YX(j*nQA$J&kD!U9aOH$wskv-$j@}gll1g?W(rs7ltk^Jr~0f-_J$07y!-2R_QA7@!gvvxF&1ibd^+6BAGF9s?58}O6gs=^*-y;!r~ni@I+N~ZzPw$r9&wG}_9-O&Lagl~YCXzp=PqZLOqkCi-kshI1_8dV%6cQI00H=y)E5w7GumW<XoW8FdQosIrAg~G+9>yD$!yv&~L?ii9%8-<zFEAGwP#*b&x5uiHt$%QbD7exvmEGK_u^~|)T62wL*6>4GpCCnE%V#NV7GH`@4<CVmVQ}h=74g3$SJEj7GjzDWvI(hbyyV!C3eUPnYz#U5iWb;Zg>-61cE0QRY{6Kg~Hgb5bxjiQZqTXrm+d&uqS!I-AL_Y341_Xvq$jGwui0JZTXU`Nb#v(pAB5TnpBXA1!3iCF6{L+4(h{lrqu^^7ofg%tIpafOlS)#lXD6_*065ZJADG)Yd7@NZ0A5z(xya>=2Q0RJ&K!YjGHcPz|<D0UE_1KJ0D+Gna7bBToD3QhaI|d(VxPvc~sC)Hy+oa9sVpqooA5F>HZUStnm4!?}^vs}HtAn|O+Iqit{%Sjtb`5qvxjd4?GzgTvRG1ZW9nMARaPQV@7NLJ?H0Qz8fFQ`{e+;k?pYos-y^~zd@RCxe?>wp%ogVVMHk`JGbeb15%qiZ*SK12KpyXSmL*!ZZf&9!Vg)3UZt{b{N2!5IX$=!=BWiJX<Et#-1$B%E<AH%6O;?WpuGmu4qL|l;hhVtsk&+rs|AxmQx%sgQDpwP|=(v^MRjuZ!}dOqKzdK0C(5ld+8=?6Vef<&s^nm=o2t(a~&ivRg*@cCxgoJ-GpkzFXW_P3qMBFVioZol+d^V8?!ShgX0?tyB%_}rbbLrA-R9>U7YB<OL8PR-BmxYT)wd*R#SmOj~jK`5Arp!<QS$iws)h1Xnpqn8nhC{f4m)JSEnc{PSoTmh3|Pv%-uz#Q3&CXvrCKONGFY&v95cYp{m=EM1DlBnw>nyL$Ev`(FnI?`LhmEN6D6o7=@ce}9q>UOwYE%T5@dJDL9_I+kHck^K1%8d(Z5_ThOI%@L*mF{FQ5H+lga-I}BgZnoYrVo}$IKG<ZLhbT2?ZN*FQy>cPr9q}+1I?vOJcFOL907x-u#lnL35EWJgj|74!)TQ<5#X}sRQb^dar0^8>WJd4YwuYxfW$Ua%nxXPIr2Kj)HO=tDV%y~YbPZJKg9IUCtQV9C=npoS6$JEg?;$GB2(u))Bl~_(rs_omBu4$5*K#8?Qv=kVJwlcGeiad>XR0#fb6M3E1YoD(g`;6dketvFw#^gtf<>hk|Ym$h*=k%x_UQjF(g%`3>CWt!!N6BpSXn|^CsR`Aap350<<eE8>qch%zrt-Aisskv3hGmS5e~3e5qsIVZZjrEmQ>sfO!WyYoQm&O1KGOk?TEJ)A(LtS}%)I7poCnFylOms&`Zu?%AQ#3dLz;tvEA|GWf6@@MR?`tQ1cb)nj99EvX&uDJ`f=1EEG*wgi6$u?Z}hLv@ikWd4E~3tGa>A<NO<7}HU<(`<`r#gnq)Uw(M$!Wd@Z1+5YC=NH%2i)qnsmIIS`TpsCuFmzR~V0mYwfcJ|u50a$zsI@DVsVD%2AI75H*vjbBqNo*%qN?d<KO&M=I{1l2zxm=Y_&E>6ROn8%*lt`Fy!1gv-w+6kLY0%aiXtO-bovCheWW}#Nrk|Lv5m+%wYAZn3`jaZ7*=A59Wc+MCFoXO9v6|WX2t3tn(1)G6C@B}w&t(9?6moU>XZpw3xz^NSfo{GN2sqYGo$TAWgYB-c51t^h>`x4D#!A71Vot-mT>90os{^EcrMghchew^T1U6Ac|Ms;1u10D=w>f)5Sf!&oJji_j@4@8|0SX}Gs%d!9kf(fcRx*%q8px9JcsEK9Jp1H?@wJ?Lkt$-iRDM>SsbQuEbQlWxe|7k;V;Q9JZ?Z`J*HaCs@O4NNF79N%aW{-5LmXpA4CK<Ey}`FmceU8@?aU5th)Ng=j`h<n@)@c3;BqusI;1+U2qgd^!VNno?&%$yXwN|o95?>|5iEiJL*_B)D;z<YT3waq?~^!dyw?#0zlW|XK3JAxnN}w(Y@#OR&!=VCj8eu`ZWYPNB$J%0LY_e{wOIeQY#SY0$}1QMR@?iR9{5mIVx%>CCN6cB1%=j*}={nj|0Gv6`ociL&F>PM^m&Fofb9~`KIU>TZOJv1m8A75AqMCpOKiew<8=PK+_h1@K1D9xf-vb8kTD9f!Sv}dr~@uP(`d($6CCGNad)Ydgz)?nQe(gtnD(>;)B#i?boc<B|h~K?XW1=9Yd=zZ8pQ#aMnJF_bt8p*wbR24%3vtI5e;kQ!&8L@L~hTIWAUzD6GDmKrI2n`;`8mK-jKf3qg+(Bg&!V9t$h7bW@qD_|5vq(W;UV9<Ce=Sj&i<>p8zO^DWMkL3y61325VkVLwszrdD*lPdbj+k-w2H2IO?Tah(Xng$T@cG9}A_{JY+B7r<W0iA_EkKa$iNV1wva+20R;bnmZMAY%@s@&JT?%Hr;;ZBC#0sY&epbCjV1oaj)WepUSU5U7e5+_Q@7FWfA}0`ekE&2oJ3Yxg&#M^uBUsf9X@h#6y43!*n1kGyQ&ij!~HzB-7Ko%Ijfz%u|;5n~Am8F^LpaSkjxS<_$MK#ui(&Yc&k@==JyDQUs*f3OsX7zhR>_^~vP0vX`$Dah(_>6eEpXTM8n#=(4~kPfs;qzLA6B}brDMK-$-^QKRsaC|6Q3&BZJT{&B@&E_<&2kz__P^xr9*0qU1|JRHnEvr?N4>-_aC5pn<t9e6<apQ;~wS(s#fZAD&bw|vTP06*oZXnI#RK`U|6UT6PWUVp_G6<cY&m5!#8#yj#xLN_v$yoZML3_Fj|A5T80$3dCQho?vQ~P@B@lTYB#5^<C-$5nmk6E?A3gxs_I+$8OH+o=Gs?_X+Nr<BQB#LxRFqDf6n=x0nC04^us=B-SBHe|`xwxsi3gp`#iQnO2mAMFMvDt*pmjb0Yp^*%<lX3v(adfuQ>9J;F1Mlbg@)XAfvo@Ba9P#?o&5J{q_zd-8i6Td2?%F!e(@Qy)k3=p>So16w?23cIH4Z0a)>yMsj6;6Ksq8YZ4{%Bxf8)Z;>7m%%A#Gxqc5q?bYBGa6+K2qd?|~UG_#RNU?*56lP&2aNLL)fi#=uzbqxfQm;!*^l&_XK^2#0}W9ZOLh^wp@g1fF>vA8W^c6Frt=>5(@#<A;R}t&SzFyL6@MZtvke?Wp~{U#fC(GeeERaj=_94GI1)FHRBV&rS=+%ZK|;G!n#j=D{bKtk0A0FTw}|KT~kz-CuF9rgThDt@lX&UbbNL7N01^FI(EBVgQr~kB4tm(J)J$pY%?Gx8)^OBJqL|o;&3>7(_EM&rQw5ASQ_efV-2jh;a&Ohli=12|K6X$TeH^+WGBKAvfkU1s@SL)rJOV+dBvkK~q6OdPNh9UV_h`kwZ6?QG+RHl4Uvy0!-C}<0GM)*0{wKE20k=_naF&t;(7IetuQg>RCbx#7$fDB*g4NCsA5#ro3aPZVV12hVXSitdqpUv4NmtivBoxZ6Jkmu?(R3cf2&)(S@?wtK`Lbiej1;qIt5S#8oFKP5?j+AuBtJKTJ)<(i1qJRl-jh@<}O9AO8b-IB|W~5jgD>te@MP0FtzE0H|pHR4P*3o^OZ%kOR)0pi(}Er<aRN8QX9HM>bnHVTrO`5Jh93cl1XZ#2BQyr1dWnt`a!SN3Pq@st$Y>fF3;iVek)72)xbm^t?$V_vvFS^SnO=4eF}I%Ta@Oa=6+RaA+_R6Y<HP&8Mmmsz=Z8<C@7ME4;y2?6~pnnRBDechN|AuT=?d0rMZqGRqx$y5h@-m#Ui9IIqUUHX*InfPf8^nA(*F7HkNHp^Oq3tKsoVMWEbuSZY&ZGZa3Xh8(gKdtG!EZTgI9{6}bfVxHLu#j=YN`acsXuAe15aO@1I8BVfu+N_RYxbn0nIBHhL1UD^P0N%#EO|&A-I$;mJkOBi!Sqsh$o(80l-AZiitq_hhw;DULHTw%bNY{y|EiZA&??lM4wFvymIa+4qpt&KMMRcCXNA5cb6%grrC1VQ@D&Bb?9b7OPj(j0nG<(O}ie*%$^G6ER9|YL;`SObHE!4gb046}<a(lc9+@<TuL812QQ3i9lU{UkB2>w~*lI52@ZdLRFjGV3<i`d8V)jya%CjhzR6PLQOL5wT?n!X7?1rk8%i@{=!C#pV{(NJbfE;kjf5W|pDO0Xrah4~f4jWgC5A(0K8VAobc$myacC8U0Zh~0vH-D7UfvshLR41$B=dbCRtm7lq9N{xrmEDw)FeO_f);jl(z6ac0b9pAuh*~ok1zw=zQ3Z^8><!W<vCj;ZNfOs=*FxmL@pB_#LtO1DrYWMu6w*RRO51jFkg9(0=Zk{%Q;kQ#6FL`YZMk|u?<i{RWf0u|gi4akGa((NEbsA!#H2c76WxF%MJzzWq6cb}|=C7pB9h{akVvo{a@k{!Szk_1xUCuTfM^2C_9gUL!Xx>t<3;|O27ugj}?-Wowvezvf_Cs}7Abb+Ve5<pZ3W<1vC`u<!*W2c~qg0tZP0`nQS|}M9t4~bHW2b?fXpn1yyPYUL9WG2TSO~zHMGo{*A~7qR$b(icgjySn<%|tBh#akTg2Ihu#1MO36+zYOp!%(dyD_yDA=hz5i%cHF6Lr#v3IKr-!TAkMENX9Kg1FSSUijuaosL$6SM%&Rga+abS&cg?qGCt@MuIVIRgc#rcKi*;_Lh!R{CF?l9NPZN*VzP!)Znrgdv|<4m5Mf?ANeO(8>rb776;#Qix-kXg$ZrNR8MS)gumW1AF_ukHzmZ>B-OMscVgu!p)v$$?I1t4Xpuug*fEMMoz1yrRMvh5oxmPh5WgTvi1%f<41|@LMSbq$j3Nh}?eW3pyqxgk6l}E-$q9kE`+8AsMRlhJOs1_U?^h*s8JQKW@apAnSd9)|MG0Fg-pF#?I-FCLD3ii)3eC4eoudAAJmD{z?oM}%M?|oG(7;|PTm&XsTId4wt9PEWvk?ka87oX3&px}I!e~STIY{FFlcTxy2}tOVx>SV!w-<H>gYX4zTOsZ?dy$8`ie|A0pIsi;m3bTj6TI4)NkR<X8-_xhM2bn`&k&KoKD^^cNWD!(Efb}N#p)9rxx~(6MUz}I^5NzssSR!i9rS#$<Gw`nZjdb-3$2KpwUX{on91xWd|VxkG5l?SD>msc@Zj9v<!2tR%5d+b9U|pw5R)5EgO#aA3g@svJ;p6)M0#=FVbmZ!N&$Y2&Nz}O-BrS}I=s}UgDT#+!b}j+j4FhQMFfW@1D-6ZuaFX|Kua4<;=9c@DU!b@rj$s}PG!Cf;PL>1OGN|tj9p}@h!k{I^?_&XBZ#ZvHNNw7I%(XWT`>xDr{iqP8=@od^}ta|l|I_=4Mhmrx#hte>8<Psb5WNZ)&>b4DCdKs{VxFMMfiwzFP3SjJjZ2q{J;`Qv7S?9B>ra7ovXvUSvBB8=Qe#kYx9mOfL*m_y{0fVA2bb|)7|RJ@Qwvn8!q^ej-{(v{3P$4RtTn7ql~S}yfwVDEH-H=p{aydr&w$I+%`IP8mQm<y4uQ51$Yifaw9n;H$qv`Y|S4y*Mr|%W6Z8{G~LBRFk7u2zPA|%_eW3hn3?3(b&qA)rYFcyEZIe;gf#|UA%=q2eriH65ss4`yzN66KyrFZVvMoQA+v~T4%8W*7#33D3A}C4d+;DtlsN=e=Y!&d>yC|^@5jD@Mia$48X!PF4xq#}?KxQ5sUNIk3A<oNELoAz2zVfcF7MfMYdc(I>9&|vZ%_KXL>f8g+oq0E2TtxwEm$Csrh)R%NP<6f@gj-Yi@KaE+NsOQxAn_TV!?o^mPqI20PoJQ*4+E=ny)!>(OjlZr{Ypb6*`;12VG;4T*r5B67a{yv$I<aCp?2X<?iLwP~rt#_>RbsG{(hp`wIEbRP{z@I)PY!20pC?iJGfpk>D>CvsDvqCtZu8q!>p^Nsz@jy6PoCyM@6M{4rHdm7<C<`3?SCS(Q;JP!e(U{3wetXBOn)r2QaRh&b@Io{-(nqiU70Gf%(fRc1Zm0E+k@^~SybT1`bb`uw+5MwV>3SEZrF+#tGIaxBT>*UQnPat`&Vq-Q3^=oop_I{Wcu9B(@2N$i0rd2Tyn$SYK^J|n(KYPNnZ{i}~sG?~DRk&n0z;XryWqQWQ`dz@Hhr99IHJ3p3sf%i(@)azYGA2dl!vR-znDqNn1yzD~vQUno(7<U{}ypA0VB4f*`TW$-q-b%z$4OT7sYgJ0K8nbPXrF)M#h>z{Pp-r*Gm_r{-ptQZ=SQiL}$fg9)cmg>Xx-PdrvJ0V;uvySFv=V0hoLH|tY!V0dCUYpg;ng>pBoQqgj;CvS)T9P;v8YwA*Y6acRz`SCjcK|_eNdd1dfH6a>5r}FzT7~)!F59sBIv}?s}6I2=uQg4W$uezutzgjIbXuzQ|@+p+4;0@U!v}1Je!<&6PoP*to_<!?;te?N-wQ)#UFcgg9H+ZS^S~5vN~^t5?MPw;Q^%)(K3u1U{m3Ueb-{rwYjWtc*_a{AC*j@cp`c05p@#1clD%Ei%MbPWs%NdJMS>lji1hKb!rQFx5f~)J?-*}lYuIz|KP5x+Mj(#8n-)QQKPrADAl`<AgG<^bvXWk2l#jRFao#jm&y!6QOgupWO&d5wMNohLjFU{7~zE?ahd)#@uMY<d45;3e!qh1oN-4BU*JJLfV~nmGDEZvVv2`u2az64z0<c9EXFEl3&hPbk2y-PqwFzZ3BjHEBEnu#8}JeKyh`EfZgA&Vw#Dgz@wlU-K0})YU^n1k1j@t7)oMn?j&b$sU*qzK0JmN6l-NI@Cf?)e*iRXGLR4vh`2n5bQ=K5Nw2(A^4mNd%k0~71%0%7+D~xrC^%Zc!Qj%B&)EXQ-1=P}r>DcyL@EOSI7hABXnW)s@x1L@-lU5g+uA#6LO;GYR`9`KJ;7uwjwGO*qVFqf4=S>Tuxa#D<N-9hMWX^ly(}9*NUhSdC1n+zS?v`@+9MkRyw=dG^&_&~uIYwDsRA#G}5rVAMo7!>_n*GhgxGR{d{pV6JSW;(N;`0Dpz$;3EiL>#zz$AMZIQOz_*!J4{zais_^AhXJeu?pGxU8e1vYlCir^nBUrfI;eS6Fv%W7d)%dbH^J7Qd$Jv?~@dY?!3%2BuZBaVS(6-YjOA93U<Ai+gO)$m+@OkMmDc^1b&xi0L3qW8o{1_6I5f0ApTNzz`ZDR|r&s#Si)4n7I#aFN0>(Rt=*COkSHw5@drF#S+>y;ZF5napIv`Z<y($_Ysqi8Zm>|+*U2Enj=QwK^EcTq;C1b<Z{_2rx9gI(o2>B?K|PrT_JX*Sik2pRk0z?^d$;5v=vgWZkU&p3BDJA_A+V|G^b<`Yr1yCX97zxf&msBaxUw0Fj?3^CKNj@yaB3Dqk_zeY$NH!zagc-a^cjY`&7@ifKKa<WFrhF*G1I#7RY*{bzkS~aZ-KgG@mHDa9WiSxTuj6m?Q0s+brxNpW%Hp2Mmb!J?^cC_chx3AypLn7=Py73K+Hav$BHDKPAJ$eIV)EkNL7Q|9ky>rFF=XW|p|l2E5@eTYoGHK*8P8<J(d8?pVU!efVmqIIXxy+u)@Qfo{9$N-8};nBgd#u!u2`ci<%ijrMh!`6?={DWbI28<`H7fQGe{3T2q$fJcoT_0demX=N|~bl4Ge=@z<w@XD()wAMVa^2W3^mg9CQ$e0=Wb0+r2#NmHn!Qx_~FS9_pfc|!&(kr04dV@gJBhTPy)xH7<Mpw{9g%M&-QtT6qVT^Q>Vxh7DSyJj0i^Qhgq(Z?b!9>(VvqO1?jQ+RY4Db<Tr$j{vd$OXvn7{VAffA3sCS`{eUV{Tbj`g$q8@_t0JHs}x`2_mp&g}#r+)9AZUEI;`4x%GCUyx;+w)`6uyJNAUJCFWd*35uA*(gkP&U|k>#Y0NS<3QEGJ!i>nG%+zl5CE6V<NIdwD9Sef=&}%t7F4i)(1u$<v(HRjGbafYGzN1jr<hn21EMAt5~EWfy6my1@+UeK#Y)vUFieTLHedoQhLKgPvn7<yR4Ew{m{tJ_LCfRNBa%rLbAao=IZs@qT;3sKnK3q2pEYbc&h;r<TfnH`#hI0@V*r=99|L-EMFv{biyB#vw2b-JDe<Wj-?<a3f&`L3gFKsJ%TAzq=}NVNmQLpa%R)<{v#}}ia`ShnDW7QNb1b_CWt6I>UZWKJGC;ov$(gK#ZUF2<>up{IhczgSdZ+M?M%_ZZC@ONz=%5PC(x=e*pnIVccTqiUpr+)UOpOm0m5~|BpXOzV_Dj568iA-l-HpF4k$@&_UQ2uVAWWAh;|}A*f!%a^;z=mg31lk_*^{&JQBXkh`Bf8xK5r7r^&=MoPg<@%GAZDPwxVn`&?A${-*^&kX+kMPq=H<g;iJntQ`a`#Mna@pudw-}s1j*nctpzTNTlk#I7lLmu~UU3l+Zs|B-6~~A#Yi3t%EtM`~x4dSPS;5$C{G#k=TI-F{{V3F9x#slN3#G6{DokyQ324ihE_{yVWQ@LzBpc#W<B}3EuMFL-W1+n#m9}22tUBy9$c*7ks3@9#&@5YXKU|3T61226V<FsL!$Zz$fE*;Vo?4z@pnOqOi;2m&sTrkIHWsESu6uWU9w_bw=0&6a~-n2Q>aZ`XoP^^}KRMQ=#@bW-{FjuEo~-$zNLfVby!H`W`Hy4S+?NT!qJewg-ii;|vhp(L_Jy`U{GgZkMsTjHZexZmg;P)h<ehLUN}!I0M~_ZdMv7OR$Ye%$4W^7lFu@!Aq|!=kLD@!i5X|1o<pQ0}@RW-SB^cTy28r8kM$VbW^k_MtfC^Q+Z}-{qe9Nosa~Wq6o>^+KHy-l#3BdZiCMyert+;-sSbEWj+}5eAhE>wj!%U91_4f%?kJzu~J_WkcIl1j7SB@eI%K%JKc3+z8&otk{%L@RpF_KnP^6=Qo0-EJA~k<KF^Wlxjb43so~!$7J&*v&O!MRntX!vg1I52e7E+&Or`~bB}~S51Bm|5WX4!~1fL0;po__rdXq1)a4%@*WJMQBegF&vFf*mIaIap6l~M`Hqjp=}hu2$zS$9$Os>t2PYCZRL*mSeigpt?NJ2gpkNjB9&Ru`MW-2xiO-Wg1&WQio}vh+mZj{`6H!(|2)S&)ZdD-o04Oeh%HKuz!iE=9Eu8oU_bSf9l!LM#|W*`W=<0tztUlLD4i_>3!?J7@6vaYM00<ahhY*bs|($v^<UGmkW|!v#Qlav7H!X;b=AtPDWfE19O4NMJ?r)z{vvq$5xg&-W<)1E?fgccF^T?xOl&fdrW`hrr+}=KF}*s|tkeK=5-ev9XDOq_t$7X99~%Z5N@-W9Jg<*5&taz`)^Wf|wK=%s4HR09Dax{C9z!lTzYFEvr_Kt$Dpb9JNw742Bvm!PKC$98M6bDK9#6b6&z#%nbwoQjn8jUYD@UQ-UFLXX-n$0$g{3uaH8g+*_8NE|U6`O4m8_6QM?ye%-=`Sbfni-Wx$LIfsV-VK5}_&<?tT&te!<3lkDWcx+Hq)!OILkdTeQe!Cg8U_$#zD1`ag(imQ}8!_y{6P@J9QwqJfW4+vaen3kMHiKbotZyA<j#7U}+>#CAFxxeu!BTNw%9x_;8<(-Bf0V$xTOnvzXpMP{DtEif!=kLtFUpbWlq1#4>sOJQ@n>2tCyaJb%}5on@b2ZbLm**;SNl6a<l2<iiF-#sKn;%|$S%+Gq;VfQOjwAcLf!kLCa_qvxr;1XM6Rq4aTSBN-M_11%DS0|7*9pV-v?D=AaU*P@&2A#__RCIu@vn`mLexHWl+YX_utD}AY^&iC79S$I0#aP+PY0xXg=38-@1{MN;fQX5kJ##GlM_}&u&z7keLUXb!t=AA1P7Xs_8C*Pn6)f1AO@A>3MHiA%B$dGFhAXefiQM5mEgE1#NH>m4YJFVJV^%LLaree}F4XGtdiyV=XCJBI794hC+Mu(h+9NziUJJezMbpw@MU^>P1&S@%`mcIu^?0JAsAE$MemF`q7{)^x_RfxGLO%ND-|iHqUWx$H{z%2O%wPy3`4uQOc7}%Z2qg{9bE!1hZ=538Ok;Xn=$dxx&Po8sk+?^vkxH4~vw#S)zDt?^oq$o4wjI*r0@L_Bl5}@l;^9DgkJwrQ@c@2$@uHS-s#xNNb@aHgjP5e`{eV)xQFVBZrU^*!0o4XF@;Wg`EQ&1<64>ocJekS5rol>>k+}CM+Sb;OAX#^;3q7<>5yILHeezjk*AKkKkOK<Q6~OV3KhVItRk4>Axugrk^ln-XSS@iBbZ1jfzVt4&h?ld1sRFp@f|lLYpEfStqKhJ61Xf+lsWQtiTc-$vE!Fy(A2<6!0$qf^z^3E+P@QAA!$ioM@U_sY#y=C5A`~Pf<nTioy`UsD?B5giVGn(EwL@o}Lrf8ruX=taS<NCBN6>RTAJRCnsUyzES*IU~A!N7fnd?x}PJ_0J*<6LT>y<M&OSubfgUbX)<n_F3AZoa$xvqaD1|jy1duE1>`cDOll)NVecRfx+()W!_$ajL%Xp%C#N`RI~Viw5>=oTl`2AEFVn+>0`N%is^JYEW_AtiHsRkgeQIU3%zBj7B+KoVle@3x0HHYZro<jrDaV#(mH;bQmT_x1uwI<z*Gr<60hm6=6JPOqZLyXh^rbb4^|T{9M~AY8)giz?tahx{GM1%dDLLEN6=8EelbgLI6$L)VunorQlVK45DiZW|hAwr{84$V`#SuLlikK<w((@jh^x@$y8(!ra9*K-<JPhw5AKj3ACGK`}_ujZfqq7hI|6d9sZ{V=3L;kTyVx;@%5yl+&_RxedX7}i$Is^)D#g#dL68>7+1F{zpfldooL;qu^1Fg#_TJF;z>AeLP2n&?h#jE@=eK1>4C#b><_0(j0A6V#rsb4ZQ&p`0!Jc39)P#B0D&=g-x=cCPTIx)+U+?}K8z|SDh^xg%6`o89G!W*H3Q`p`;c*uEenxfax@%wREu%i+7Ma{5Aa44%w%G{azZr7sO-$ph;>pvBQMC#4pr1*bcxJ*N5gg1)*PLEbnYn7vb^(zQL8hgiBK=z#jpw&LrYvPgDQsPZ+kKkGVxO!WOV4_s~-#Wij;g7S7zX{}<4K?<}8O+;Kz!S$xt8GUb2oK})L1yOfvBgJAWFv~>p=j%)x~6@{!C^Xvo-F_7Y|G2g5-TsoiYIt$B(4d?VH>m!0*(DPRY5;bLd+!x=rLb;Sh8G-8^BVZmO1_-w$3e;v(JM#nQ#-2Rqq1pt2ak?nwI*?XvquXBn(?5{aqTe&dum-0g1cgQ$JJa$^!2*y|?lv@NSn!2`?C8?>Cvyzd19#7b6b$_qId$_J$^>h+hcJU$BoDPam}N-5Dn{3a~_V*WuS>&-QX@g3mfr9?<rO!JhydNRrV3VCv18>0^ZTwP>4CdZbxV3}RBi{94SdU3me7DXxrmExDvN=x5XfLj-JTl<Es}8ry0eioPpA>6Y>!+6dM?QN}fZ2kIXZu@MM}&eY+;QzMU(6)6~@D8V`tA$YvH3jlxJgVHzI4TnFAJ1M9c`Lz<^;p|zbF=LbjD@=<pKPHls3XyA2Mo3?6U>N)~;vxL-$-qFvQ?YE|+b$60zfhW0l5=mvVv;^?isaJF2Ds=wf%me2R;oeBPORZlF<R!p9_lX)%<9vS56=Z6YiCmia0@ufs0*FBHL_HQFraB7^9^6nB2*ZFhsV-G#lGECx&tSl#8c6DRg4nv=R_d-4=h8cvJSc>c)yAkL<pomOexI6&G8bVc3cPyGB)-V@+A27%QJ&|UD~OXS-YCN5d1HTd&o&#SGX!El50ts7-Awjg)S_k=2(<4FPj1kc`Z5w!0Pk>G(roGf%F75wE~D63`T)B%4;NzgTYg-qmtd8mQzrONEwcDsW(ee@8oIhYjR0AVBcNHN3)!$h`fw2U2H0#WgBmFg~}M1orzuh_fdY+pAZR!;CFPOKGZSw!Qx4|8k2=3`NXuyh6SQ3NH_hFV9H!c<b%a7^h@#8KL9}HHW>UP+ta^zf|_Vb>0IP@(^5puw7u2X`xIgM?>8Cz_2W*Mu=nQ%6tuPnXc`lT23s`8xOK=T5~^*-E9}ffi4o>4nw_dfvRDwi9bL>kd)Kjxz@_7x>af5?)@YU8p5JqPNeP3~%9L^2&N`t#A{cUD1Sc?1zT`9hXs$75ZCvxmpg?l`7--@M7|ZPM&=;!92t5J>E68+|DpZAncJyarN6th?BzwxU7kfsUYlf@laRIK{pJ567&=<1=lczNuCRUV0ND01qJE8@VaE<{^rq_VV#qfohPp{VM196`SYMR5T&H4*s(6t%Q)ZO)Sx%{g6fuCU)oS-j_m{|BX*O6=?xOP{iBxIf6G*_8QGSOLUB0Ouz-TL1)1hZG@E{n1_pVgYamYNIZe5teOj0yPLV-YV$bmGLq1hP=j(AvvjD|ZtbJ|@t)8iiN6B(=ktHKv;Ic#qbHcI(E3!W_09T#^5h2}A$eK!{NfBt=X-9WF@`>Oe_R{g@Oa`0Gm1yk97pkj<kQpGS8T6*M;1Lxy(FjMozljflas%|xe>LI|fqXpOsxiq$^yYu1sTgJUDy`?lA9cL}Xz#=L1uHr!u0F4zK#Ao~~o4v{pVj$XfnuhGb)bA?v%3|v3wzQu2gW#ST|$HU)L@wR|cxx|~U>b#)Kf*r--S)g~$5+bw)3<cPiSUzBv!Xp3!5d;+AnE?XMLrpg`F~z`H_|oTP-K#V;DP0$ELt{kciTA#^Qbh^p!Vx)yfMxtkuoUnY;nLiCa$;_g!>v5V83#W-T-j2?df<b2dxJ`tg4SDrNP>lcg|NN~XQ?*BJ!KXN5X~sHRGs{%D8G<eaB4DQ>UCPUvCh7BE#RdeUL(2GSM}`SEN6;L#hjN?*i+{YB|2xRfLx^k${JC;8GU!ef1^n2!pq@9x2EW|>DvPGy0$bJ)$+F?EWuK#yoyfeO5uvLz43QD+1Gba<?bVDV&F8dU^@1Ta?~{G-#o9sHE|+@R~4))2z*)Y2Xsl##CHzBF{I(&re82zKUa3twWx+&Io%vTf#49@ezjU5Xyg`gMgLTmv`oB9BNZk?=WI@5sBWNpiabaKJ4oe`6)fcW^)w~LH=Yc*!a`;9X+d49_fy<wK+N+_KqarP<ju+$B!{TaLQ(8}q~aF#&{2z7kbsjjj#;p4!9w?bcE&vU*Ps4^*)P6Rv<FC4N0Fww1sT<8sf9FK!5=(o+yDx%OXkLswm>~ofq-k$PKh_}5y6Ef_PNwmj_1HqY86pf4*qKh<C^{}5g|bVt!q=A`u{eSiN=%4?6ezL!AzO7es)HW9ctXtjV$22?7F~GU<$RO5k}3ta?DbiJe>Gj7L_ek8sv>t`Lw#He*FE%xMhq9DQ4xLpm0srDTx0dz{ln`9eO3Oi_-*jVJ9G`Tml-Sn&6jM19EIAG!uDYe*xAG?r$v6dy0)uc;K-5hQkjx-E@h|$5Ya#ZecELl@l~AAdd{<LHD2eAtdPN9VT=d73V&^%$Y8Jrs&i8E2Hyn6@6q56eeZ@x=<}Pe9$`%Q;fO3+;_SQzE3U9FKq&thO3JedC$!Jp<d0cZGiJs6%hIw2b%-0U~5$dUXq9w8pa9|rMtkwPDjYa2B1z3iUziGP?S0k!btxEOr3)_z=ZTjXA4SAgrA9N$YYM7psl2|gkKM_1S&5wjM%vEzL@RUI)%*KGu!D+B}*<zb<>i8KizCauUH#lUgcE$-iV+vc==fy-{m{vYwF#(cMt%{B$edNsH4Z)V2VAjL)boafjVPcHFVT26`zPSi;us3(dLUN|C6<x0iR8(bh6du9o0M#vDNJk=@{3uP&y(<xgVbHSW-R^vc?6`t=Y#58Y1r$4@1TvZ?NpvL_GLeHkrwWPUrsP0579*mA&MeU+D%s#<g5?dJ&7&hNa`$e(4Mm(7Bnh=YJt{Z_cCCIC3YV{vXW1O$?@@HuzDS<MXGJpZLYbml)huMjqOxgR?8<QS-ey3bH|+&fPr#u@9zBY(9mY4jxWZivq)0zojpRfv~(+Y#_5s*O3VETH{5i5|N0{)IY;U52S$X7%*A)FRLb@fS57cdlh9%qJ3##?yL9~`-0So>6Z7!FN(lYav~Grhn#>%rD;JAg#<L)hi5<E)CXmr;M5>qn6Z6fQ*~bFJ*rZW)JcM@%%n8z14*C9RJIFwbljrgJNeh4R}YUj<Ls(quLcrX(U=B|BOM-}-s>)PrwQ!hDEjWCY>hD};B;^nYhrN}p~k$86(YS*M&P2Sk1M!19=OLp1vi2*w^z23SYW8|S(9k@ef}9tR9{cnZwM!;i6bwsZI2Z}^+5+!K3U|#bVe=bP|=7}n;SlqEHDrsRLDOI^fME9Rsti5JRqL(dNefe$%5a*Sg07jz7A*D3(s2Zb}FegU8yeb^ees$7xXX4I<_MT`WNnr_fN!<+%_jw0$l}wsK@lbUl7|NY^LNKYE?tG3@0i{M*B6}MzHX`LUuo!<a@w%&6(5%D0vCgC*}#iYZP9tFUQvqyVs{P+i(2|O)q3QOf(^n(*-n?iP4w;QDE@m&qK>VR65=1oH6R|4l}0q;UC;dK(uMpTo{^QxzP1UT(-<Tq3#)UrjDfCEoAxNKHv7-<hS}%eVBTib&O#D0FiIm#Yzv52UT*QU`6#}y<P*RKT`UQo(c{&)*g`zv5$w5c9W15wa^pv*3S5khtfloU%CgvA;}*QQDG|?M&kKzMk1dU;ueb_1(=_iO3cHeN`w(NkVs6q10%bc`+5f<?b${}LbqMux_Hqwt6p@d=bj}{y!E@%d@sRTBdg4xIfTEi<D}e!tZj9E&b(>tQre_7?bipSVnGftmky^N_btCJR!$u?c09g1=Cs!@8<64`46tquLXw1TZ!W3EMcGU9M_x>Dn9gumTI*p$4tH)jF|fqBL$a)s@)+Cf>9SLMMn62@`T&t{@5bd}$L`J;YaUOf!>SMYcozr1FP}RufS!HVq)`UAa4EB_sv8~04jrZT{3%+1VB$e3{fdEQDZw9U`=N=q2h8A#r~K?cV-q1@X<g3vvfj9?HONBhNPS)G6slp=Iv^-3b}Ilo>kDlZQGgc!z=~UfDa183TGV6MbL5d%u=W6uJI-?}CRFNE7EnMv_T^b_@*8UuN|Gh)-063j-pSxQUAS)@kffHB;Ancviy8enL_Z@A3<jj31Q!-bXiRMwh_<>GSsfIShQ;TBT){yjqZy}=xi}W|&m?nVcBq<U2DU03U-Ohc&m8}WT4M@q@H#Xsg)L&UBq|j)V-Qxs+vlDoPflDkU}&Dx$EQ1&_rtO6QnUbJEe}`!U7Z~?+!ftUB0-?21X$7SGCr)V-_H&AEzy?8DjM;r`Hn5GO|OY`t;hGhwAY^iVX#dsA{>u%ILs7ygExqneFR_0W550`8a{q<CJ{(E$0*U~0b{43>%(@&`|x<Zq|`$j`%qjKVpg*sQfq!)0b_(N7JdWB3}-OI^Np0Yo>D8$v@pe{A@Y!BmkgqBR7`q7>zP&LzY->TdiSRM8)<2zE1Xu8tJ_Y0?y+~RzY7g7P(Tcpd>e4iY4~)qXJ{2~Y<Ux4DOs=5il&i`PqI^rVwoMel~)6Hh4G+z%G%mx4`7vYO;qS2vAg^IP3#B%B9jHh|Hb0C1yxYSh(cQT;*STZHAR)57b&Pi@(-ckwmSvIMCTKf2btxdaG2o){YwLufa^E9WiXfesb&4cz?olT#HXT%jQ#o8ok-r**f;RXbC)d10M*x4urT9ufW?Zq3GlM>q?tU0?rk(_qjd7Xz)3aweTtHRHurdei6y4V;>6+%dXtHVFO35q;px!kpcy*$&R8-axx!usIRJ)fSEn~l-MkIwuAEUc{gxzAuy9sn@Nf(~<v{seD8UZPM1h014BERshvR6<*BAqMJsC0}e&3z9;IPAab(ww(-O0DD8W<!or$me=x0BaL{00PMTx=%aw{?gSL||8r#O=jEp~Jgg9s(fakFXYcA>83(xtBIda*Y%b%z_F?Q`Y&Z96<yn=iQtdp`XnhLt0z3!fVn0TplwCKH3W%LOskK<PEm+JEkVp!&bV!OEBY{$np$G@2O3e`;x}!9wFf2EH;)}#Xg6j3G-Klsi*#kYk?)sP+XVg`k4b|d_>2{fIDe+Rhv~r7_~9{CXJR86qouRqSH6h_8&SYi<No2&@E(;!s*qd@O)J=rj=ps(^od2<CyEk0li;H6aYoccmGT#`&{#uLjzmQ?C!KivR1)P<{k?PP34}6AK2j$0?@cW!fsQfA*TBHPG&jS{Rrf@@5}EHUpU)nUbV{Stwjk$LMP^;;bqajs4uS5or`Fl(_uacbsA3R;@^|2?K^Ra!;9vZ`zhWvS0hnXx_To^H;pV^IW@_*S+0d8lKyoj5s8(aI_u_J?>BUrtF39HO8t9i4mvM$X7pQI;yzwc&zumusu`X7rWcO^v9VmKNLK6Zi7rMdBx~KiU2U~5^jpotv+s5tPWu%E^ofX-b5Dls^cLX_SD#qO8sa^T))yAhp65lZ$dH+{$Bt0V1ud<s&MW~hIB`Lo#-QEjG+5V#&P3M8?T>*9Cyp;puH6%y)ox^Mq??M?3FgncHezj=UKeH{PTK#-n!TUO^D}oZz;ALY?{H2{4#grY=?q0k?y!>Vn*eQ&^-D{gFAz|Y{nw>=)X5h>!_lh1qBuw3s}OuZ$on=rJS`wzRZp+j%#HT=Ht51=+*A@vTq;W?Qb<Qhaa7&N#pgp?rth^vb@iS50a+++VcxidJx{)6sGcXy&fg-O8;R7-C~Mz0DG&}CSwhV|#oL+d|47vhL87^HR-Sczb3qE2EOC>m4E540p$t<iWthsxdc-YUhO{rZyxrtd9>>vz*HP>K{4h5(zatiy@RKQ#bwe2K08XxKHnk^-kP3xv%t<NcW&`K2%_k#k0AX&GOHte+y4#^xhCvSmyV(7I1OPn!c-1u^*ic1il=>|{9@ocY8(4!&u<9fCm8{F@0y#v<w><CDHN${mNYhZ~09t`%=0yb<3>pB#qX8fykO6HT7^N9BNdhs-v$WTKi!igX$4nl-2F<uFay)dU)|)R;2hfdFBa)C7R_cng<rJ-Ny>kHHDh}6dy$3{oJqe2ZT#?1QB9txbO8QjE(VD(3(pyYq+gysA$QQv9zs!O2_3iC%cgZB|tvaSD;O_S8odT8L<tRjHp8L?dh2adMA|C{e_({9KzVtEz${p8n38tK3*+fT*-}~2w0jfW^ZzX!-%CBud=;{Aj`zw5s*2^<Xq90a2vvb}CMkqB0yv&09FtFm@(AWqO5M5$eXZ$w`xCs>`F)CmM=Z5g>N)Mr+!1lB-xgb>Fh;uW{mq9pYU@+td049jn8si%40f9R?k4xfFbzYMS0l)GBb)P>qO7?2NzAvHWOO{nI6FXogt|eyLc5hG;co;qTXOs3VS59iFNhWz9pn9``oS8uz2QsG6Z&A;pVUXK9(ebmI7=KtLwXcKuM6*jxaWM14Og+0cHc*4$k5pd?3Wd5&z@R13pcu3El-wEpl`FN3r3CrWf%di|7W*1U%O0Zs!R$e^Bn)1joe3sXe;A0dl#=MPbafYG`Upj~i+hhYiink=Ou|y9E5S}ofS~73phl}^z)w~b)a<|CaS@G)lRYAu<L4wIADPFv_=mdY0W|ypx}9(wK_F{5Z2$}a3}7M-2w;R5699}5dHAC?qaNm`VWtZF^Qr;x<MEh`XG-@#YaM1?CA+(OXG(8Ln}UDQAV3HZC=A2_yaAm7O|syzCsJfBF_fPtS>_(Q_pngnEY8NnE}N28NAbZzg(t%W*QGxGOGqCwR)K`H=(BO5f)m9~XV92Fok^&0GGN1Z^no<J;S=?S&IjU7r_*t*0k}L8VNoHfPnj-!E>>wcyAARI(lH^?Iyxea|A>|oVN|T+?VX+-aA5NhmNN)vlcM<4Vr!>!@6k-2d&k(mcF2>MS`lZTvKoFxae%@-nyB+`y?KN!V>5V{^WMY;r+7XbO;T*$9M1N@KhUm&t>q*x_~L!Go_s!<Adm=Y^NtKX$Lrntw<m@FL!%rhqRBCPb7je}4|o8gK*)!L@Jp*A5yue=2mPy`EnHJtvY)cQtx-^hjgOd6*_f(EX$08K#DU@?2^;J{fq_9j*hL8?aDjk+3r)p^kCvIj<r!Ph>d5Y^OUJv+q?6MrTa;!r%&}nMgMm}wFECp`Er{0HN#aTJ+L%O?FTr&upllJi-K9yT#auJ5<yd0>so+S<CAPR3b1WQl3F`fOm83G9iL^%1c@A!!XeG6-siSBzY&6fD&1__x<e=x+&A5%W`A%lLqPzX{Y`OqxjzAFv!W)ot5ywZF=H<`?6mAm?il%0cKb{Nx>_G99-3iB-WSL?K|7XIMgYw`a<DuY<14VTBqNKA)&cMd<h9{-IJbmpcOp354$sc$8aNgbQy?@CjSq~3rH#~JkF+86|GZg=j@tFwi))Yt85P2}7k1tf*WEhzdrMUo+Ai@9{Sa1OV3_uh?gaHNvXsD=_ZKN>lvbEMK$lg)%8_i!Z?vx4yW=Kxlf2w7%9uv(`KqfjqF8@$vbNR;q@e&Rz7)i@K9`_MAnDZeJC>%1Tka+-d2Qaj};o#0k^Pf%Uzr*?GtPYP3dLf~+;f{taAP0)?P&|h@&4J=~eJLe1B->26=Sb*pv3Moxpig3>c+}&M^f20d<Dq-BUX!KptV2zv2|Dz(*)R@=ZK;e?f6v=xyL1o!Ywa&Q+!af^GSo$`Rg?EFIcKuVxk~Y91gxx?Uh_Gm^m+9a>x1vn)H#sR89lcBJGwulBRcpVM;Dz}NagH!(Azom_wS)T#G`gkJmhSt)6M34kv8|@|CdM}_Q7DwBk}NnP~p;+lAnB}jBTMyB<szfKdegmM8D|d!#-<aZ<IdFLC(N%pUtH=inOl=)$-b>gSFM?>`dcque-a&*>X1T)()F<R(#Yg9L&LiEKw5o=XgK4^aj0EuNKUOI!BKXl6&rJaG$T}G*;^5C<>MqnsKCl56e*s&e#oJFy4)QQYYK>@|u>nrkl3`@+y+jC@+<sa9SXY5e_;jtL5U5QYcy?YFjFnM?XL+MqVn#SU#p*NvU)61|^P?ZNjO+up6zFO0{4rl^FTvgHcwC2}6WoVh+7@?I?;h!tn8w?JOImkSlCvuF=)zW0McUH`{&IOMN|KgtIvsBR~0G!&WEkc+^?P=I&hmxj21B`Iw(`Y|=&^KtMo15<RXERw$-ntB@zZe$v^&xU%9CMhV%ex69@#rIzNJHfJ0SB}?Jr*u=-;TboJaXe3=iA~|eX!Suyd$e1Q<h-B*7cY?Z=tX5W6spShTb}39WS5a(qDP*p1<DBpiTlbU+HG#Tj8?Gs80wII2Rc4_aN*~7i@okAklr0nSFRKZ^@nNbJWA~&|oa)JhU&{P8Q_mmbC>3_TpowPcFV=rpHvcp$UPobIRS<LvpLDYu;*GorCxq?hblDGmG-D3`o3<Mpp4g=~iIP$mox<1-&M7iMi11`g88{dkE)X0G0nk@Vy+BOE`shEz%Q2Awf@M+{=$f?JZcrKwZ~Z?(o9vg+;2cmu0uCNHh-d%;Q@K<kn#2RBGP@xnAYybiZZcFzJlGfQqs~c+MEeG!B|v=uQzQVUU?c9DI{Da9*Agm-FropZETXudOn78w7#KV8a}NaqQ|^@phSvRiETC%|+-{(a@Qy27U}8g${%$s#g%A+hY`^Ey$q8D{ho5%yT_`Qrs6~6S5}bSxz=HA>CfFjL=vpw^E4?QcvzdoI55mtYQT1+ez#a=nWsD%~P&>A`G|sq}`6>|4yS5Ezfxtvwf9*+F=W<7G=sLbTVr<WKn{Gbov)w_bPa!s~8B62&b8kJV(Qh{QI75<jdh}MSyT@01+bML&QNj!6a&alwmtDeOwa`d06GmF`ilsuMtg}V;bql3Y_JeD&R3Q36j7#s1xK9AV2GUh92pCXt5Jmh+k00w=x#6R-b)>rFgDuY9IV+cG=@xNEq7XK0){wl{>8KTBmbRz_Soyu0pd$!#FaR7pOem9xMDlPJhH)N$<e>>w%FaZ@FhLwu0UZO41;!X)06+v_06_o%P+aHE4LAX;MYHcz6-?lMhB736yf2Cxsd`bYS)}1(=t=t`**G(BzHtL+EiNKpY@!JNwj)jr!avR`BB-nO#3+vMuE((Vvys6s${M*tzfW&45Wf~p<j0wdmfEdRx@(VMpqq!Rt@6bC@HHyXdxk5&(hAY5-Qu&SgVOPbL#z9cL{}wPoSft#uV5hJAzTjkNTI-}vwQ)m&xU#h9U-Pp(a2=9O=qf|1?<}-{a8z(?B<Lz6g{}#RKSau=_tW)fo0xj5ZI!2f5QG=SpqHwzE{S%JrBG?+7oHGqU>@CKQk#qd8p7_E~~BelGPp(qk&SDza<IWA%CRU1qU5b4pfAxjMV?@5lkrH(sG;E;X7r$qkn~J$c)Hs7-KIdb+tiY)A0eooE?t-viIM#;l1uvjp=|(k4Ab736c2HoM56pePcwFY%h!<tqh7;p)oMjon>TRN<!3fy`#gM?7=}F2*ZF+z2;f4&X7lBd_mR%qE(kX-fto^4a7PyEy9TO{vhtjiX&v#tJipO2P{6a!nn+u#_B`1OPV7U1AKWLYxWytcWBMipGuX40(l!wuFeZMJ#1hWi2TtqOYU%^dD3LSl{3HIU<T@bnsd8BTCY~Hx6xxS=)_vb_Z>mD`bo0k&Cn_XK@x{xweJ>X$Q8JB=o9nrm{89OWV7ge41o-U&`e=X25mu;F8BNgPcT<7wr8c7B2ewG(cRV;5Qr?eV6~OTEZY)YTv=SH@Lpwpf~8vm*lq3O<|crkMs-`il1qTv$DWYvd%q46MbGR|&Ya)7kw{=7-W`dxUl};|p{LkF_B~P-vZn5O=j4a6zSaVdN5q_jw@a3%1bQnp0LU!`G8?3FFFay3!JgB%h2bNq-1G*{<G%Pi&vHgNfwy%ce;rx^xZ-|qxl$l%_RT<&<kv>scwMWo7<Zz3z&(1#N{Uib-_e@wm;n6&(rlSjY;C@)Y`0!j_<3TIvx|!x``iJ=8-DQb^qB)1<g#aX-WK@G#z`*PzSf-Y_ziv#s3)h07?k`3Igd2B(K0n&MdtS82o`%^Sw4S&9PHC!Qr}G!BZ&8ZSFe<VnY{1kqpWtHoi^V5pOnWH3OQWq1qoI*VlS|e<Z_Y_q|a+jjDgn>0Jad6wi=&vNbRU~<C#$VHdH9P7M8d<0z|VL8>zS)GjQX<_r)SH5G!B5oKWV_N92wT&&-T%VJWs{TTbn5A_9%9l`%#YrGAhLf_{da$pu1x;;5(%4Cbx;@4kVTeq79;zXk%5=Pw)KDjr|+C|Ee2l-xFpKZJS)VATosJ3zSkbBiGrvg3aWOKRY#Ncm-A9kmg>x>8A?!k#D{q8LZ*ZQ_t%%D7ScfS3Tnk&BH;pk~mG=;cKV`b=MtKg5-lvj%{ir6v<ayJX^qct<{U%fp;^lUIKN%y<Mnr1HfMeed#UV<q<m1=q$2=Wxu6s&9SFf~eEd6PE>P2L2DnT91n}X&ya-*2=g-oasGrRi-q0wcY)q6!X>&MgqSwsH_g}yossze=C2Ji11cAPw|DgSy%)|Gu8-9Q}LFYWM~x&T0h@iSkE4@gu@vlDSiMcfS1p#-Fh4(p>T1HC5b%`@w48W(^-CCS}M$$qN82aoH*TZRlY&~yPe)EBvz>w-0R}0Vamgy$v1oQ-t)4JeFyju4r#Now7%mlcwCA8k5kRPUC7Dv3LcGvLKS&wVGbD%5t>Wd<O+Fze4G1@9&A!mUS}Z@+o{~kfQ-+Y7Fl3_a?zBV9EMCU)$^GKeTEF_8OoSi>t5dLq^3V-3;MT>$6P?fb?azV?Pyi%rF29%gE-tz*^jX7ND2HxD(#whfu&fQVR6)?)_!4-;;X~Cnby^p#n?(0d#NQC;OgniG)n8Mv+=>J7dn_a8l?X{UJXPwB(>Zb;ZNVLs>|`j<`RUu&Wa&wC+!MFvFQ^gE6DxU@&!DN$iqzT3Ly-x>eLAkTZ$45>Y>?vI0Cvm6J#2L4F06z{G+I2GGjyYcFZuD?nSA^kV`A2_i6>NXopB5>}O2_o;(Zqa5s|!A=0N4z>>~LwP1nUBd)a(Tys15cfm9r^i3Q%DX5{zJ*~SC(6Pn;QdE;gc?Nz|A4(2?lvCxgo{`8LB61HL*l`;vZh5ltS<)8w-yhRgW(kxc`}ry#`X`dssJD%BjnaTGmQ{6pCsJmQ@u`D0+;=8qYz2Xb2g(PG$KmQc1AnNpPesKnAqVnEu#p*y?LBpsVH^VMndpT;g(L>bd4v@3aG<~_%WYLw7O{y`K=<!*MjB+?{J9!+2u7(`M$qG|bUIaQ_|M3CnrAdJ(6g=|a6<y>%?Uxu=UK0KuMLVuY^Js8_E^YR4dmg(%GTtvt7gbQgVvoDUl44Q96g(U?ChCHP5mbcrR^(d1hcEn=uwK}AYO~5CjB{GFd=vDgJo3GEqop=A0<^c2p{xc-QcROPf$keH%c%f5Yx0KX_$x%aW%Fejw^=0VN+Z?7)rL|TRKg>k&Jgu^+tedf1?BaKa|auWW}ATVA*{8lQ5gHh^OEFZ!c_*(vk&~xSqQQRD^cBYsIEAULi#a2UsY}|IiB@?wz-vY{B}LlYcQcyTWs_UDhIn9NOQtp3{En=8G0g&OQRV?($AEK`aoMZ~OFK%&7w6bxo%@SihhhPJzs8nV)LVR8&L0=-A?&A0O^=l_GE=W;@lB+w^NJ-4S*>_Ke$=vETn@tF8GE-G;2$Ud9W|`S)glnk@R(1>UbdP>`uas`YGmF>Cs%=WEhf+v7k}5Q!m6LdBg%w_h>fCm%CB4wjYF)m4f#v;?BLg81;yw@gXlP_pDl25;vb+MGOMPwdcf%vCrGw`?31>e+J@AQKwb=}8MFwuv_G#APq5I)GV>5Hi{Eec;RKE|nD-XBNs_6AuO1zri~<HDV;KC8oe1_~=>z{n$=T`_XI_?PUYv#X*r)sV@4+7|!brRf7!-yw(^Y#UlF$*^<^{_2sGOa_MfOVmyHJ4X4wg3i52z>H9|M0wynC6+5kwiqk26JD~YKv^K*L`0C<dQo<HwOmLCV!4o?rnO;HAvXb%hFbNrEC3qXZN^?TrD&tvqs(A;AzHw~-^jzswSqclnvAy7aZfzT)!T=v^&&Y2R&Ov2FJ+dK+W26Y->z)25VV9aicNwIe5nENkbD-MBFXOzvc1aDPT?GdnOwIqWv;son%(^Pid?8@B0&=}<>*4Tq7jOpG!UspqL^kI}*s(kI<MHKqs_rZ^@u*w*4JAoeic${nSKq8INy&K-ZrCJLi{R(b3M^Fuh5C<*Rjk}jXYnN$$_J}a(cBldBNJVwe-;C7zp|U6I`|sX2D#iEHTAPZv=ke_<XCF?@Q<kfHx?59IzGvmH_uSi$u`3}FFvMyHR}99H>=+bJ{7h#fWDNQIbcNIUZ_z%if#>HpZ*yxiAdy7eht{Et6=_meErKlGS+D)FTU7B<IC`O27JX0wOokgFBG(}3_@c_g}_Fy<zyW(2($`eIQD=JD%(Wyq_k4YRc@l>+zlhbWm{n)cKpCk4?>i})^ae%q-@Ic$k)pWKm+nFWJpj54YFgm<PifMOmm5#+$c*_GDopY07ryyAoOjfc!25Se_SH^c7g=>)3jmnjf9t?0KP|bxC-|m;ck#grxUR%wKdL>Eqjo<fwqCDH&#Bg9!Q=7(=E}62_y>uHD^SHDZ%`!7&J=7or-{HXgsv*t;LHPYTV9wWGLRqTtE|tenyQ{3`=zpwgpShPf5jgZ)w*lv!(}^z_>7wCw*kH32uFY#6HQ+1`)6+izY6J|0B3NWeAA^0vSaLEGEzt;$4k;e;Ntltr;hT^m@)e{kuog#<U^e67z};c$pk<wz|N*TM|5;d-}u;%yD~L_rST*q7|5W=!4XD>qTZ0Wh-Hi@W6K=A&*^Zo2~P*ttH=|okLWYC@N7&Tb?Y5$(CZJe+%lUp{%kYNt4q%IStj0{SA0q*lIX|gIuX^xYhz3mWs+4%YEBWx=BeftG6k*h&##VffK-+mqR)Z&N(M{=bxG_2HmIIg0PizB$#4nDiML-3g^h<x`;*JRW%}9x`m4-a`*)MW^xMm(ai!ZMyu)F+`j113c3)<Ae(EkTxrx-=_P>%&zgMboZ_@VS6VWp5SS968W3GGDkwVm)x51fqcpFd{s6XTOmD{$VpQu!9oGR{=fbkz60R(ou{~ck*ZJR`aJ$kD`{GC6a0hz0ltVT!MKDO6xAGJ_hvi?-oQYRsC6%85bPT&?j|^{u37B#jWf+wZBS|XV61=x@STDUoGk!kY*+dhGg8w2KxxrTk5Xq9%P!DST3|P?0B&4<#q3vexZxtYhRc%PFg^^!|+$G2A2W0$n_G!V%V|0w#HFpAAXPmWJG>@LIlZNa7(G*gQCfl*b`O2!L7cNVf4;{XSfBa+xL|AYxam&iqZhQcpjTg#N7Bs~!k<t4|$w#PNPWwlV5wQ(L=R_Bc;|7&EBng8F#ukk{5^BMd8VW~<pg>)ov$OBLaVSj^G8b;ZF5JsYV{!QC7nK4lsY5+}nGmFGG9KT$(&{RZh{-XL;2<Ywnbs89L*F923p3xkXM|OIk3`U#(x#WjLvx74u0c=Kyk%$jHU1rgXr(hGS*b|bYsq761r-#hWqFMc!JTnP^0BLi1s4&Kdnv9OhI|?o`D|lev{xvZufK}A(M93K5D>YeI}PPF(?vcf;+%{ZO+EKpNLm@piC62T4zmDPA{UIP3%qOtmseW7zpHv#qDM~2;HbRbH(k~w82IA=kI76DO9zaDTatcu9i*2-G2$bv(#P~`qRyOVz5ED+ayl*a=7#GI?20EP|0iR}jk$0E@ZNO-?3-VY=JB8R#uQ?}>aD}f9mVK|S!*JYsvi-o2fY^-cBtuLv7VU1d{&foPS&NQ(0Qq@zz{zxaXv<Ty<tm`ZtKp<U`09~!pWebE8%!4z~2V|A~M!AA{}28m`sxsnr(yvF_6}d(s44P2UP_J7%NHb*{P(p!@v$OQWlEA`FsUIVh%D{Z#gJuSFyD~W^IL@lIYr~1GUCxw5d+xn{U6h#RX0iTe6beQ623xQ#3jU(Un(1YYNY;R)j{IyYsvEtys7&1f2ln1pZK1M+2?4ts)g#Oi|JlEG=s~JbK7>PY2>8qL@d>)OQ0jfcA~YdNiW{tq{?a>+P-sVzb8=$=)-_OT>lC?puGGp|Latw;!uwk0n?z#d?Cai((%3brwFe=FG0nvv4BGER}^{FjQX0c?+4gJpSa^z!d#m;X?pK1h%@Gq3+VDlWYJxH=6;efrGbXT(xPT&6H%myYXznmQLIASsm75+KI;RL&sY{0GcinnqJ}OoB*6GNGK4Vaqz*y8Ip7EPjT!KBbcQ@_c!Ugaf#1P7Ge#=UQUyDomyW!8|Iy<W|FSbIO4Df%Wp~trS*<wg34#jYk-_?4yOBTh}hTe++6^8LIiaah7-nIao>#wZL+X95T#-k_np@Z)UyW=gdUS#Uz9XhfO`uXeU%poW&cfnn%D7;pZk#9^mYU%Aas&-;Z(RpNb3NI<p&%f^ThVr1?59Tab^mZ|9L&cvnDylFUsxA#_TmvY6TJYJFS6Xyd=8~l}?;hq3OYU;<@ss0fDrR^*LRu1^EfB@Jx8D0y88BD<h{Go;`apf?Z0eQhO4T29)-1WE2@*k28t~&kJ&zCfgkiWB9w%cY_mO@%{~vfXfxo`#D5SHdT1Jhsp9!d{6cqc}`KY*r-w>&6wusUYR8P`JW9Q*j(b5ofulcY7kjBXhu%tA1-B5P9(>GKdc!NJJ;$F;K~G<iom!>4wVUe#_glwIeOKU8A3XR#__}|w7fM{mav`?O^_4BQi*75inH2Up-Uc5B7@_0bsRaag;{BL=p6rG8OWAm5A*shZ!tq~90Sm8Zjj%#KE|>l=e-@FX#XDy9}F#L^r;ZA_FCj@fSRta$X{K%1VZL=2=Bb*KKgV@Z<VYhLZInuW)<<aV*x`&slR7T8tN<SW(m3^p3&O*RpR#MwkUr=YF@hAkqcjGolS<SWuAZo1QN~Dk9-9KBGCwo>P$*VECve7`P>tj+X3F@Kdr)x3qPE$VEuhgL9Y($$_zab{qUh@J2<uVvOx&JNn{*tZOzPPbEw7+eTV&5GPsM&5tRDJBg7i3V5`3xU6L=nBy0VPqy(@2c%BW$2OHf=xjk*taCSv(ZRvF~-tOJaXUT1uS2;erLtk3pznG`mzs4m@Q?1g=)CQ2v%9uIQ;i8sG1g+8Flm8J;j~@5Z)GVX$RTQ?YazZ2QIR$(hOUFR>B7(nR0;KX_^N44kP%ukKzrAx)_y`mi{oks)Zj%Aqqq>GxU(l6!^1uZ*j53z#VCv07tEGp!Qh~jHa69(s(%;SPDGe%wMn4nIA!VY-qWgJk2INy@BeG{0Q-R>xe!U5(rwx={qV7!{lCdsn1^YDw#WsaFTVY{ljvI-~HpsBJx77$!?iv3rpa26;Y<dtSI}BfF=T&YXu2oqG<G6clUC7AF7I2>+5|dTNu5P3{p+1#<c|&M4`%B3@*ka15U8;WHC9ULKc`XWzFH<yV!uOe95@QHAJMNk5eG2!*-cT#yF%;Qt;d~;ywFp|Z6Q%y`=N&lRNGVab>vveRFXDNT5Ew54XG8OwQaO?bS1d6b?2qPdC3ZeYuTH@LS<5o3ZWtN|!p?qW%Kzl5_ko^mrko+CHq*rJuR3W<jP|bVn{xf>aew!u;K5Cpe_WmVPyo!~BHNjksAvSt`_-TaRBbwXNi?{ShUSXI&a3|TV%;stPhZWsd9W9Ov2Ld*%fQ;>I}Xys2C4E%MMO8kMWH$K<XcoRc}}@;*G=zV78)82k*1IBDRfda61$OyB84B0&OThMPHf5HTcsL5B1`6-$DJ|rQ2rf0f)ZG`O~wF47>u+(@h04^n8AT~AA+}|UL_5x<bQ0_?K2Ax507J7@+ODFv?W*tS=;1BJ?ROt2lTltKa3$2ow>(30oEnqkubRAMqNCmhZW%+ZUI}YD?WN^NOWk#YG1IM5Ms)*0H=JU!onfiIO_%Fdejp>mF2TFV(RJ12=9<mdw{w_V`o)?NZ?IS$*-M_%X$c>RdjFlSAbe)GWBJ{K|CGUK&SE7n>X}5<`ytn4(U3EEH{oIa2&zIHD{F)rn<xNi)blwP>ov`lO@zV3P=<L(cK<|0}maM(!)~W6Xxa=#F*0!TXP7^J10vmTPcJqpDEa7k!>LLxYXel_g_ZPx6U_#pz?+=s@R7{L29&O$bxK#i6XUD9nRlS3s7|357|TidUvdRjb!qfAlFZo^nrUDJk@H3bZccH_woNCASK81+eN52tuNLM&iM~T(4nw9XlCA3EC%bNFa$ulR35mq?=kQ}po<}tXYS+W7`I&*^-3g`wP0uK$X>8O)D_sqP?ZV~p#<o7&r(Q5=_slANHfXA-Fn|{m6U-0qr|5D3^kHC1Y=l~`+4LbQxz5@>@+1ZSmAy&#{{cGWqu#54l47>?(fdD6_BW8U5m$^Zr#1paj>SDmLSuntyX7AsXhVo2iEn$-m^&YL)j<e+1&SypJ*}qj}3=#d>>y54$k#W^TUAQd73id7};Y)(Ij-Q=hky-bHgVqWs{Z@o{;cxm2$z!Y=w~#b#2=+9{P&||0bBxzS;W%I4D@+0z<cn<K-ePB<UI)tXi~7NquCWLRR<AM+}Nj6_luiA-c!!4wj%Ud2JRn6)lz@Z{lI{>c^UE|FR9HC>*<uQJSrp6lhlD#Jy6zL7HF2LnnT6s$DJ`Q<L}~My*=jA^enmK9yb4%aj^JrMv4&WR8m^wcG+hs+`&<^H_A=v<<Kt<C?uUD^a_V=559<+<(NDXKjsffD;rcj3uI;b@4UuDR>t$a{>|zO=`3R@~#3V-G%+sIKuBq#{W$CIjF{)Hc5J$5>fp2@lJ~#*NrN(yLP)BaZwiOGB{c^1O+=8<U?#&3dQQ!#A9NgwV^XXKsDH}*^TZ9ryvSSK>t*=siT<I;N|vk@^+C7sz(?VSh4{&@={$IkSq>ypW!Mzdzb57xtU(D!@$$+@PE@OyJOOcO*lFZ53-IMs5l#fJ`g%<%hZ_Uf6#w+)Cf4Taf$Py59uMK&1JygsOXJ!Q-U*O^N_5t5BfMShXxWH(xuHCJv6_I{p@5vnwX*6<Gt|?q`l=qB-Jc1I7WEdsSpRk$wfZGsyXE(R_=0I=lWyftRRDdp1wkpH3>(3L~~R)^a`i!Q{}J_r0a2BcBmqRCgnpgFjtk;7Uqa0;QO^e>}Z2$!TAG8mz`4}rUoj8wp-gpqY^1Wc}-u+A5X*?tW~k%K;mUr(2TGv^XmzD>P{E0w;_PscHY!^FK4QA_kpNbaySJ8e_8?L18fvE;qJ5W|C_GPle!eIrb=M~uQRmArG8QE1{q4}$l!9`Mi7Y1hzY+mKO>tdo+1Deh#XA!^K=9f$qc^<_y_?w$Bk&*ZZY?R1u*LQzeSc)PC3Pvsr@Uq?l4Qls_Txh9S`<V;w$+u6YoYFjJq{=hR(73YQhbIsRiA7LGuB^BhqWP?j&4YGwLQb#tM#ewmc?AVtQ38eW{%rEi6<y+XoEa^7Xid;`^rAFy-;iACu!!6QAzE<hmL^c~JMm9+YDl{dRa|PaiImwbFNCak3rwslJ>E#hdj)doxFP5uQ3nf1xr)F<gwXFxfL#t?lb-%e|+Emtey<eJT2eTYygRDG$W5rdpDgSkuU^A?T4&>M?~La`C};#Ho9{g3VUoSr1~@xl2PIN<wJNGP0!Vr|FYb61*P^5tDOjYoOt+Md`l2ys){4=^dwmA?@uL*lS(pNvT##5CiAmfNg7-wq>|I@)t%r7n$YzJI@8?L;^tOXm?yO38_}Cg4Yuc)>J5^$fmb$@tuk?k}Pw%B?r&biRm&<GCEd#J(W4P{0rTRd2Y&&cCBeD4dO2(+I|<si8H++A%yBOkbCP)g$Z{_qwI_>hSZ~EqiWK;35n1LuIxadF%DE~ze1Dk!6m;_+J1VeWHvcai#V(5bJH3ZO0HL)Y2?e-xEIMig4`gqV!hLb4-DCYB@Ld4{Y2$wW+P=829YR~psY6^5;KT!U%zxE+SzuVdi|pP^{M_q;b^Ep=l7ODQcdo9QzKAiLQ;wPy>-xivVL(b@36T4VXHTz>4g1Mnu@K<lHe|Cx1~I3*&8PiB4sTM6YdOYcKHp%)g^3cY$YtZj>W_qBwh28moa~dF}gYO3UND6pMxlc201|)dN#?A9zg6jT1yke3{RX#1=+$F&Nv*MP%1dYzpjkT2gXw<0Zh*#?!rj>XybfUsvgf8{Rp->s)>yt;xF=9L{N>0#LpAmE1Hmdg0~2qey~uk@;iMr(0f1)lOWyAbP0~TSJ4!T1caya&6E=q!f7sjY^Mm8U!-QB=CeOYhN|e8NWtQBp#=P8tTL;%HmuAc8)_?Ee(G0N<bSMnfY_2fu|fg@riFXCk=x~T+JnQpZR2v2*r0*_kw<`x#SnsuPy+U`0w<AaAa8-r{_hr4c7eW77vP^vd11sjn3JFlL2zW{g~`JRb|-St)1|V$?tH_@FXErWY44#F_0KG#{mK$K9PlGv<pavHRA?IgH5;@qo0Oh=Nl<gBfpcrWqt5Uz{ikJX90xJYSUK-xqWNpt0`&Fx&cd9SAVf7jsf9U}3rL@!7tQh&{pFb?f|+-5Ah2!VNDg+)-=xDoI3Eb7y7?=TT}>OaCW9iQz2-L({0#u)*Uq?MhCkK*xEY#!>aEUG7M1`i`AByK?7B8i9zdhC4O^!w=nZG`2vqIq0bGtK0psv+G;kV&)j_-N93oo&lFi9t@2MY@<9=jWgfe}GcCP-;0pS~tG5Wj+`#>eg@nycp;e8DVv#HK@4C<7YV1i5Owufep5Al>`9X8T_H;Xi}YVgxzt@ovxb)U^&=<5F)zmoyxx2&dK4n(zQ?HqT4DtnY;h-g$$Eih3crMeW+ifo!30R9|s`>{$6*KjxUzG!t*;TQk3*!vZP6liA?zxslW@=_A>9k>}4u2s$C09O&mZ<+te5s1OYBw4jMH2*B?-Z*>MR2<Te1AzRKOi`>65{P8#JAT_s%~Y0JmH_PQAgY1hjZ<qw=pJv`fw)+j?!GX)I%LsE#&N7!5dGGh0{8>Jwc3|wVmjPU#|7sI$A#rd%c$?40Vf;2wGXRZPZiiwkX1plP<z!5)mbcut>F~LkeM`O0wBx@h1@)eO7R0aiZFwh=C)v+h=qi}W^mUNBS3GxN(9VaAwm&@KCmaW2;PPJBv7>v^F+!L(XJqXRMEqnFXzRcU>RjD=`!zWTvPW#o`9$97}^KLJ`V<$;D(%t9AMs=By#%dvf&5GFTvtUoM%ib<nU%h<bG>VT&8`;6qps8BQmDVW+Ocqru%t(ccIPyLxhw+U5((NHaQx+i?=|!)^`5E0VEHLHU*NY4clPIO#R6lABW?I{&e1{<`SAGC(Ym|r~6l4Vn7SXfQr7<0x>T&telij0Uhum<X+$al1<ToPOZq3k+5g-y858Ri)LtDK?X4=q=FMD__2_8w-v4+&HKq}v*@twDnG)8$Q#`4%X%yf2*Lv!nKqi+#qw#>6^yxlHz0+I5Nk;X3pPTfhAYChgD@#jqLeNR&V7sdY5!L+aYXD1HI(c5j3>()>nT!Mirhh=hENGu{Xr_hISl{k3%LJU`Ay}P@ib=06-SBfrRQr8+B4@a#4b9Fdz6&^TPEb3QmY`=fIEJr^{5PwU736zAR7KpjiGF{{1ATf7+DhBsauHI+?_5`)(u$8Q-jlV{i1^nMD3N7RxWsta|?Q3M30J76ArBpJ>qojSDBB0e<I3OzuG}<MK<g|ij^3rz7ik|gx@m3NRMF9VDsXMQ=};Inm+fOGM^3%B6r7hgdFBaQ~jUC3pIHBVvq++PL@q8o9qCLa2PYex~<N-kXSw%W^|Cd6G`@{J4QU<vQK9DKq;Nrz}@DnqJVdT38=b3*cSDM_@xE8+$15ox~W{j`LXlo;MrtMTB6<aLNKw|Z3Vubwmfaz%n;I$Z)(2#jR7ZJcTP}`<RhVqJ4qs>gD1yyb)!|j`e4;u!H;WDGmw1a%X`&XA<Z`So4E_JmcHnGaeYioHykN5RJ_I(u3x!e9)l~_w3E1S8VHGyaqh0ob_xVZKBx+dsxI{;pOx`!=wnm+g&y(Y<VB#a3Jr0M=V$=Us1L{kVXf4{|6(x-jlZuz)h3aoXBMn7h)j4I#5+<`<(;b>sz_Uy)+r4_|4VR?why=fBXJI*&5y=*O1`ouxa<c{HF3c<CF=Qs=HV$8s;-iJ0zS+>&KDkDmqWEkTd}2aR@NrMdj1o+EVIb)iU37bLC6P1e5q>FZGdF!BfeO-c2)<YgGs2b`FyucfhwmBMleV@tJe~@=rANGDa}%rd0{+-v5)@xZ(yUKveVJeEm~ov>c?Ls0z7prfRE37Ox#7beAOm&?{=<Vj0=_n7j5`ga)I*iQMiRV3sw_DFDDQdxeweZG^^a<>2C}GIIR8IjM&85qU}K{%RDFvI%93PBf}$xnyL287=sH=Bu|7Tgll&I<=a~-Ug9i(1`8%Eq*}Qd<R)KyJ1jPep|R~eq_m<9TiOjN(+kZM-D8lli}xR5JyfvSD9+Dwbr*9$XF7~&d!SAvW%!9+V|DUEO1(W~C*TdjXFCKYVKY>eoNx=`wj3qN#L)<pvZUPJCN*t|#BSTOeU##Q=%CP=@{u@Q^*;=u>5liP&{!&vZqE5_pV-rDM&NhoGno(<A_8S*Kz~2L{)&JPx(?bWR5t%ySyW^cF@(+f_lk6Zn7|x52Wv?rSS_KV!Q^1SplWpzpAbbwuLGP45RZ5^!Bh<lL`WON?6(l}Fr-KDDBO;TgraIf&J7%s2R|=H9e7XzV<!&~m{;hpB3~&k06zWy1P;#t@MHe2LHegxPqdIuFyHM9DJ9UDG-xd}H9TM}_;xtd=z=|9s!Cf~*@-UG;KJ}+YbVzH!!OG*a#DfyrujsOyP<VXzqC<J+2NrH(jPjhT&Y?(Lz|Ao?~5rsh+ku4*Fyf31b|~bgUsx6cM$eHS^nqX;P%I6v4o5H9odzBuBD&WFC^f#W0MKkk_Kmtr<V<m*QqDy>IKsC6A~!}4KCphS1lr_aMLPEU4lTM{$I@aI2)_;1%iC>aFBFfROG4&h@xCGS*+7Uj~*<D(}ZtQ9lC`=LSTZgm_c-zT^o~@UH_-gE}0LMxs*rLLv6sn2-3R*|5Mx<nEhR66P;E(i*kFY4E2OSGqSy2TsFTudc#09%TTFqT`mwL<jS%Ivu}lY*ky5fJ^im`@_XxW+lDU*=`MU}5Acx)v(%SxvyhX!g=AYBfD8_GZw>|Sg%80pxzDQWpgrZ42i6xv#zfW2<>NQy3OebvA(sE#PAqIamwxTZLOAGn2io$k<3E4@b|V#xN)h8aJEUN)vRFLwS_9GsQWNCPIKA}G=y(+h>m)RDhl$VUnZL)JWMD0glj~2Uy%Enn2ZTzikla?au(n(?^b)DdGa}y2L=5aBFv}Z|);dwv$--**eEhbc)pM!89T5)crVIfEaf%)CY3hg|P)4+VMAJ1H+g9D*z-HJ~-6c~P(1J#oxG%>it>RjWhuIQ5QNbzYM9tIO4ttq5s;17FN(>s-!40u9cl$l7^gS3pBC;yXGHLFJ!lx~10|{Ih1dqO~LGs#yc%t|wiZ)Y2mO{!+X>feuYo2%Pb}|wU0HghHfYE@QPAP;lA!>Xv?hF?>7Fy3ICzf%rQh7f=C_(_SM-VyI5ZOY3LBSlKS9!g988kTGq;gh=I#ZLv9-eBJ`03WR1M}LOJ1u)S65U^WN9jf{J8HAs0ZDR)`sea}ap<1-B68cRwi%G{zjO=sX4&iQ!B1pL)lNmeP2NqebD4^8QUpX9Eai4jnE=oaxGQ=Lk$n^2mlxr`q4(W)!4NZHB&h@9h#Xp6#*wGLwLR^e$sE>Ed5%q6YUz6V7U=mM6smJG-{y8e^2VkWhM&4183A4TKYbTkk{H&wXwm!<Q^3-)N~4NtO2mARxZnl{>Wht>s_Vb54_a9Q<PX8x|1W#3X&nb&?kbGhM~2|Z%+uHisp*;#rjWwly=^<eN*j)ETmaD>-q4^O4CT~uOpO`zGOu*89>YzeE41dqD|p(U!V^d8fK%O@kL^1-0^q;-H_PGW%%A${QYMQ*WLo4M4mdC=J#F7cLwbt=B~6naOk57r14*>$)IC?(Pi;%XXW<99f~4==X{=}NR{9>3T|aBr9$|K>eU0JCX}qoXIWKGc$^THY2+rqQ$IyW#KG+$Ug_MS=T;MLy-6aIWinifi2Nbq_kX|=NwP^H%E5Dn%gO!lk<MBuV!&E)8JVrWVtbWUVu}#18aY0*<T^T1x>Y$LN(5iS;<50@gd8dW48{z7h>f&x$ew#2MdW?-r$tvC;OpgE%-w+W{Xu$AB{l}-TEt*`_@Z@3C@3W_@@+`XNO4Zpc;;A|YhY`PBVQX2}Sb-VPH35>Y$q1r@M#t^<Q<y3A6JHC<e_HT(a){z^+AOF15P*UGP7u;D#cb2SdOi<3+K<u}c}`ZAl2}s)hH3GYQA-6tOSLa*Gx)K*fQkzbh#q^_R!9hdAGSj=?j6vS3=3@luL=OB1f>{VGu2BLD2@@JE0b><Xf@M25*?obaMx{k%eHl1HM4ZkhxiP5WFAT`0f}j`i&QQg#sf*y=+oaDlDq#j$9v7PfGunQ*oZM90C-`Laa?rndIhr(ia?WkeIqrMQnxv+z!1XI`_&W)j$Elr{B%(A^CtjKRk#to3#iMe#F$Sw{Zw#JkVwbk<i}Sv6pl^vjL=9qm(@Y%T{Ursh9LwDXKW!*AE+P3N;^(XzQXe_%R$o7gLBiMBE<-*-*?RwE?joQyE7n39#=>62BM-bobP1ev{n`S$YFciEPDZ%tW8?ucm*k(7(P$3O8CL+{*0^g9l@;jP(B>4KCdniPit;PZ#oJ~h;HGuvCMShvSwOSKr3Iy>)~yD7d9mc^pZ8pD|GAG%5rs~{Ko!DS|y*kD>m3bl#NcUiXFmB+rrr~+;O%gX1C<9$Sr4ClS988<GzP+!%pWk#2FJs7Cv#qM6gZyym;@Ty=)A6DI?o7SB_Bf4<-Yn&zOtdqA|^b6*d$9iJx#8izfi6FLsb|q;mJev#|wtK)`vFd+jPL?~fr+ziFS%xitHzAcL7_G<CtMVAVsY2ot?k>=Fw?WHyDYGrT(qSgXeqJh<yb1~IfOv-!IJ0g-{hR@Tu+0255~i)Nhkt*f9ZU9f{xDS}N(#z-0^ri2joxE+zj-tFaej~-<{Y@Z3vf_mZ|@%&x+29!F?CKgssLsY7>Imp(pBdSyyZC2cV8ZFtenKVnkpR?7jnGSxwrq@oi?O%*{^w=<BZSyQ70T~g71gQzpOCc!wg}e*MG*v+rWSFKvj1|QH#S`FxOX&U#7bC|WjQY?;FS@!I<uHvrp8{W$!c|5^1>f{oY}f(-=ZJ*Ou0O+P6RphN$}tq0D)i3wWlY0%$tX<lWj|a|Yj~u!!TATz3l9FVSiVCoW9g9zyAzaP;m8g`fx+#kqq2_}9O><^ZW|}dmyPS;3OG{qB+Ah{2$%qitNIC5m`5D9kyumzAyaR_iHbX%$q1?+Rji-}B1oo~H#fpH-XN|0iOb>F)}yqhT`i3^K)peLFBPmP$=!WI@n!EXKBf*2W%W`E^bn}1j3-l*>zD#kd5zAl!@_1d8VYEF$&Qpk@fhk{@lXwtF4f2oJUIGJB`mR4@R~zK*&Wg@sv7hzoG{QrL05mR!3y`;=B9I%58OPnuzm6YfI9%O)gNDS$v%ZJ?Ttit;~^i>%~C`5$^}~96xM-Y%hETPY+^Ao&Pq-;3r1dx)^O^lgLuY`83?rm$ko9^N9HD&EX>!AD{3hb4BRxt1f$}K7X{WK3&fQPW(~QJQ<JzzeP;@v=Yo3<4@k3*I89X}fkUdjdDQPPsGvtjxIuI;q}r2Q?L4bLolU7^_>>l{I$fMkV`KI7*G6=C2IkeN^ADna_dn+K|BE{}`1>(nBJYDe4ScXVE*bEUTGPT0810|=&~}ZezlR`zR(`?|V%DG0GGMHkgBAN3`KZ^{smhez6j&an404LkMR^o$!XEl+ciQOFR`SvHX=USYpybHmSx=uctBQ;;r4n^=81DSEb~4eiZ!FtXoNE2XcnGI>Sc6$4jC4-<{*u@RpD?ZTp3WE0!a+*-O3fHn{em$)llR@MxVCBXNxNV859#wF2+MWNjjNSu@F&+>96HfX4An7xG0CI0m<(<&B-$@>2=;K0&P?2XA8s}NhOuSP&i!6`kt(6rwYt@g$PLL!XpGwcd098?4|9l~7iCH#ouf7Z2TpPkFbu^$G^3=H#^sVW&a(>t)PxIhDb3WT&yN)P0C{LEaETlRjS=0Fi1)OUFw8jL`(A)oi_|36v%zVNN8?yMU1#H&OXt-M2o-IchS*ZjngTFonamQfuUr}rt=S+?E<+-uu#RN-LrD+GBf`?8x4n4+(d0Ski~j{r3-(9Sj=v9!q83#oBvogNFgXv@AL6?jp##%-s9m9(4Kn!haao4U+7+ysq>;)(W<=F>H*GCin=^_i3B9f*{<K6Kgr^ww5UykK<A$CXB?UWaG4#=1{h8bM=_^r6`w}{ZAPV_fVJ{gG;c1$9>(B!i@49#<&%&zb1?LZJ;eUfvyiB@zD$GQcRhNYT{W{%wQ!ucBX>y<>&z}ayq&Yw1L+(n93;e(Bj3ePdYZ8n&=G-9U0C2?;t384E{R_`gQdjsbLvAig;^gvP4?<H&asB*92@l1$6DdkIhZ1aX$?xp~oN_tE4f6j&h-Wjq6r-|JUz3preSrhEOtDGh_W{)8!*Q|2>C`xgOtDX5pZTNVnkw^hqzu8n59U=tD=2ozFCapnIEz@Ig%yyuTKy2jVo?f-R0qhSF5rl9UOWUFx&<Ds1>cv(`2(vTUPK+8GlB9*Ja_uJHYip*A)1Gm>mzY6x-DTQd`v}EgbG>t10uhB+d}}BjOLxHI4%)0CT_T0EdXta^DL+*$<9hTyo!ItN(}@e`wl2599ScNB<?mrufQiFm@Al*#)rwDcq39p8zhD?07>mQV}5t1&G%uURw!JxZ|d~gW9BILw}@;f^F&$jIo^^7F|-<T%L8%Q>`p-S81`bQ9n?L}Q#JY*uFHDzRFV++E}d@qD5(IR#bfhU*QwM$g6Z!2I+(FTcpD%3surXgjtK(07N~jdK$^6KBf#a8_|2wD8Kiv3Hz`63{>`ImaDHDXo~x9Z1j&A-q90ek+dJHB#TTKyuk-wlB?xT^SnuX@JJLE7dFS`+&)}8Zr`zt+iU=MgmzwGV&d@OpTN-3Ag4-XTI*qO1M%An+^>slY?H1Ci?E&pgQGJ3yMaZR>&1EFCDCZEr6BvUaD-VTi4HZrb<ZEzuw)2$|DJIQhg~ow(F{aRZ%F6Gx#}n9{r!Dqt%ZcG@a)9ovF?wiH(R_3shV(x@NK`b%Ok$0NA{~YzT~-@%+|6v?j>LYsFoJDlEcyq0DINt;8CS!&*DMRixJ6TF1}L@6qoW}Jl5P$`jL!hkRvc*`P9KN9k;bHU2<-*qft{5BGI_&V)4wpAa+zP1@khvQitD3rz18I2+K)7pkyEuPh`*@{jy@Gj9eHSABvwD$Iz+C$DG5d%f0|f;6Viq879VY*mu1Z{!ys{)xz|PAB+PDV9!Q@*1&8u(D8!T`C(KAl8`4uX&!;JB#<kVBfrk}@xe#atg`gAI4~0#0@ejr%eZU`#>$HP@Fg`@W1l5ekcNF$#sS?NciMQ+iniZXKh{2e95&N<_b?mh0X_+FdlvPIA&|2(ob*w{_8}%w_5y|)GdpEUcRt>AsH4jaH&ZoK2((|6>p-+#$L%D{@dmYISAT|~;^h{bw*T!g@t}3WW3Sc`1Qv?&;|BtS8`!R3@3x8Hy?NC{yxODPBFn9ex=bSsQT=+BN+vA_rmk*KoD&%imG#D+qT++y>C3J6s+Nm*MH<VsM5Db|yCdbH44zSt_bU2F<qC7xU_@Gc3(d2F|AEy>`3_-FBKK#ew3#e+@VE&J4$7}g1MX!iXk08DW>|**Y09ti8{NETas|ZXAj81g<Z^xif^)8b}W-bwyGN2pI^AnAxxXH(<a0pQeLVY~{BDI8Dl-7{*U2#cPm0CGLxx4mQ=esKe0+wmu)@hr-UlvDoy6tdRpVcb0W0KmMND=?k4mdcqJf)J7!z8Sshgvo}u5!LQfI(816~KWwE^=tcIF8VF<<pK2fk+;r3c?1DYraq0O{>|jn7cjVj~n0hTToh7S1Z(zeU30-$ShdI=L%33#@TTsGmjy@w#F1l3m*Dt<?pb-V>-HBR<VHd6=VD<6=JC%T~aM2nMS71q8L9M_eoe(=*Rglpk3G>ZvJh;f0)&@N}j4if(1y!m=6qd@)4wnT4uZ>db(WbfK_4lup_~cxU$kinkHUdxfkS6)?j-AZt75Y^T{c?mQ(E^7M6EO+U;}Hwk|3YwCFyVou<l=^K1ydd<_|=LYN(P)d1-jXlry&xK_INGG)$@t$~1Z4$G3soKuicJ73MMLSdvA0~AIXJgz(`&-Ie0HP`hTHt}R&Y#`X&NDR#ax0<+H;B-GYP}UG{QLEi?ndrokhLDnxF<6761D0T7)Yd_PkgH9d1Bx6UU_(THzxF(ftvT$KwprV#EbpX+q;2p2zy_IW*~hJ9WzCH%Jj>hcEIFb+7xHT9ggeyZ9o?m!%h6cSe{`6wN)?X=R}18EJY!48<fkWZv4{<`YW+<Tr?h9HO8w1RUSf*ZD5%=$yvTDlUN?XMCJ~xO4`L2wcm1>ciCgMLHMrmS{jwu9CditD&B$zsFtjfVEuHPS3dp$(B}wTASpbK{@dQFs{YM-dC;JwJX6ra~_&OOjB8#|dU_HvQy<F{1@KuAi2tf}H5(a@~a`{cLZdmkEBvt<bW0M9&y7TG-BpCf=iu12mxW(c_Tx$VK^M}(9wGoO4mw-QfftnXG$L6(ssVAqNPlrbfCK3ddVnL&HASw>iK~P0(8#4^6g)X%u7|}v$2Y+qRvKm+ct^{K)9R34*(oN4w#VUa>MzTQruK_(wAiy22bW38CKV-br%=_4=Rqj5f4%60mRZ!r0q~bTe2nw6Z_nE!V6(F5)s-V9_vxJvQzt2cEYCG}Cv6OluTlI+)h~e+B(9c-)m^!ZYWuhIJH)4Km!F={uv*N=~iflcvMAOCFs#;q1(JmRBz;f^Y!4f}ie1gK_pf<MAL_;clXlF}PMmb9Ygcm*_5x#wUTuQN_{BywO<Mk4(S8zkofK$i6uZ3@j+JWW>9nCYRD2eYWWC6J+>2vuhD?ngAAyvCd^;5s%#S8!<U$|vAGOLbk&pkEwoECcG2wK@PMsG}tfm##l=lhuMoEFIR6vFr`#{G+wXb{WQ`up+qOZ|{ibJ0a*#ld;pu%d(`?$+fZ3Nk=E-BAYQPG5WT(9EJFi#M)o+?3OwvQQ5YCHJ4}q9oMeQ?w)1cQUeF6-k2djN00-vGD0^HTpt-dtSMg<|a8lOp!Ox!Tg<Upt>ddSio1(_HVIsmWz{zQCBq80;+BqJ31hXHaS5g1Rw+;gaGLv_VIDN=Kq`Sg3Knp&k+{Ku>10dOtrO5143|SW@e_`Xo)1WXBrIvxG0ncvIENlc>`y64lvH4CA@y_F-c!dGtZd_Hr6@!ByL6HuRQfg5>W{{x0HxZbaHF)@?o;2#*n@V4(pEAiVjzc?Xr4aLD&_qJlSYqoKB^Yu2ElZ1@TmCd5I&^{l2T@+vDE9rbP5EFd|FB63k>!EnOy~PkD<zl+?u5Z){sDfw1)M<A?gR(^;Rqane_QQmmC%acOX&vsfRGZPCtqTOU*PiQgwi$L5)4HJ1l^Ak(V5X$)zY_`d&I@8}!to3gS<V)Er-FV6}t5i{#!i~pKS#45x^b=(g0fsMoR=`anCbYT{RD4-A^c$e3?N?3R#mWEOq8z_i?EG#OLVW6i1!#x;`17RpA*cArIG%{cVAs&i|%hg4?rK>b3JXS<P<va@9orD8xJ(gne(gMRw;`?+Lvu_)cKtS}sDpXRg%d<3#Vd-(dIPV~0Xp8IsG2l|voKU4&EEG%-!XO74SU?)PkJqP>#PxY;m+d;hRM6&@^dGOdT}ylmBNFpAMcO43i4eh}4jmv1iGoI<13GkoEIcTXxL&TExb5mHA~n!p^bQ@ixqMCZ4of*05KV-XgPCbS@X8DCm3g>eoA#2{D$X`M=MC=`RbkS#rD}PsjUy8(RS@-LLpI-YORlXHs<U-@>Qp_dj%E>+O*o#;Dqe;b4H&C)IOJlJsJhtJ7^-M{Z~B|#a3MJ$2Z$zx0v9kP2SW~a9PHxa;v(rsoMt?^y2`gxoAlSJv&lG_sJxpGj{jXyz$Ul|G9G}S3k@O~P{@z~1SBPl365rMMwpCh!^1|1h+a32-h@Vob1)zXi>1_PHkdij>Og%g9O{7wave{?aIOQgI`F|*_+V71L(!qpkuo5N0|x`33d}Hsz(@r&u!sl&B6Yw(-m^gA0fdn{GGtJ|e3goX2`&nO2M-O6guPILV1k7?S{$Ibs0%0r#KB={DK}y|3-4C`;{jqHK3pswFq)TujtVXqmt87BGzbX6d98csi+<Yf>Zg~#h__JPmp$J~T)zH!?uct0_Fpe9{o~X0+x1_qYtDz8{_KjGc&XmJv>E?9-52KLvgfT`{)_$j+!@!dVJ>#6F2Ac|=P&JFov4Y*t1;6ZuRq;?9kaRl+EW)V_0z;W%)`~cc$X317ZdR>@AA^MojG--dio(F9=i7{GApia&f{IXlHYS>I~p$ZMBlyC?|)Xu>|{*t(@WNWWlwBmPrSQBKXpXLWc0P%o4Ojvs6Yb+76~Gv$ypC9$B<lo9h(Lg5)mE<JS03S6hL`QDo7ZH=7lh*o&^X<Qd7kj!ch?wE2kMH1uK}0eVCih7@_J0idS4I$!U#_<LOB_@F7aKyT|dEr-<5k&RoI{@;Dd}2$#hcgbNu)#GS=quy9}i)Bu7gEP07D`$no>;pN?nJyMZKG+GglzA28;{Y4gMB`F;BJ}*f|G;)ekcE5qe>ZI6;4+|+C5$)gp3?+z0dW=k>^!uYkF0ox`YW_~HV)As_H1xdDco2gWmaFzqWg?=j+OFOT49|oQ1|&Ww68=qOhq7fhPLBWhs~c6)&9_t^iOy~5h^bUp*QaHeMw3<EUu30c@=Z7yC*aR*44E3)MOBRC;zo)}F3It<uxuJl38GCl=p+P^P#ME1)D%S!NKRiRD+EDm6d@&}eO0Td=dgp6yKsWSxhUVMlWcQ^Rg+<9Td~SVvJcT}b0lJo_)B);l#Mng93n*IA8kYuMJS8eAHVV~=@oq>BMDO?=IB!^y(;^zk$>+fie%DNK6#oBh6Ax*x$Ky(=kTU|qGEi1>#Dh?M&CsTgZ2E$XZ(8{(_I<4*D=guOK<P_KSXwQ4hY-$Q)cOX@|_$aA3RKOX%cN8y$1t2NQ1&s@!cfnWf)1R5b638-PcwA_U=Vge;|nfp+cb`fj|HR3K4}efx?6dlnN3E6(&G<On6|x1BnG02=I7B6bld@NG3!BNRSYTKoKCC5D6dw;Q@sMC_DxjAOeI5j|hT=3J(P=K&UVwQa}<tFkk`#6bXcA5*6^ERIm#$hyWqN1PKx%1xOwQP?QA80|1HW0fE9JdQd7vc%Z*ZyOn>tBeR-CO|@4W%;J38<qEex=YDfJx65`tbG~)mUd*ZY(K`p9$2KzLK_T>K_1&H&UU$2tx5nK3=qHH$oFym8yUy`E?Zr&xmT<8{2gsI7e$P5s-vk=y$yIrG#BufaGQK=_*!;u=@+d+bN>`helF5SI@P@|LBPG?K_|Y0!LnNJ@|2d~sq>B+H>Wh4<!9dIFPVbgCqTcGY2T&{Qrcp;Ik=Kjxxu&;w{DzzljTaG-9!sXZ>cRtNX!atLV#7jULvzl<Y%wZ@ml_M%_D;1erCilSWKWL?ls|JG`{ZQ(^(M0^;e*fv76D9<l*;5T=~?*Iz_rP#v{kE2)e2KB`*z$)<|A@qM2VnYr^1j?!=Paif}10C=&-xX17W`!xX7R(cAK9aZ&I0{WL+nDo+Jo(ND#rfrHHijG@c{OdCh*B7za6>DDiYPjWBlF?uwSB_3>x!IktO8ddizjTK^J_oa7iMJPvqJqDKJ|_IA(xEPieiFV83SU6<z8adh=JT=b7l>3X+&*uad6>20ifysK7eVg#Qx!gc287OuotObi6$uu3Yp5_4_h=36o-Ft;%BCTH&mjtHj%>hQ=-*s<7Nz7koi!C0D+WHMn?dJ>IPlAO=^(c5vyI_Pj9*!j90ujf9Iv>`9W^I<=Xumsap;>5GcxhEsFvk~#s7cXpe9Ze!mswUlg$apZz$(TxXl8=^8xAQz0nbK~6Y}jC!^c&q@QioVjC%xN`^&0bYVd9hR(N;7$+`|FGD3L@sAD#1k@Hd&q{o#wsXX$M4dhj$KCn1;Q>^cW0lKIB7fl)yL+0eyE6V4e9jK>I*c?0_L^E6kw4QBT^@+?h#6Xq)q7pH!39%umj7?~p;$^KpSV425->Gyeq6LHQ;#ihufmzn<m+_S1FH9sHrj>1FUp7%X3^@aCf-a_<bb~10zc6H`j<5!p}d5n@Z(;n@R?=y*xllJbgJuSsqs(sce%=?oF=DNc{x>WrRJqKgU@z5~s*kAH4>Vshiagv^C)6O}L+HA1(H_ywgj@;Uq*U^=a>b8ezu>+NI67(d<;{Z}T6%!l|QBWc2s@zSA3%zjlqwBizTikXwO2$Ngtd(1-v+JWTrsPiM9L-)bE+$6wAP*M4<Or`;TTGkW-ja0I(edn_(*fy6)nayh)$0}W^)hzPcq%&su`}oLv;QK9i5D`bokV`36y=u|gdkXsc6Cp`S5`0^)uXD{ZA{J7O{Y>5y|G|+lBtXN@Knt6>r|6pFs7j%wEMg*VNB!JyUvx~_1Y(4nszeH@#UlQxHk_N58KSms+Id|N^SK_bK9rRow{~KI_d3n-N(~HRzBoy_eex1+<)=Aq`lT(-0wq-{yf7pHumCob8SfG8Wj<fLK@IkhuDChX}W!cD)@}vPhsBO#2fmdddwOyz1CdT(_Y+N?NkRdHo{{5p7{KF`&m;%=G3K&>OM1=suqJXd=R^|?S4{ea1Q-Z8k7cX8aM}ScsvzP1Q9g2e)V;!mpe+=+lij>@*327sz(7?4BB`=7tMzY$m&_D#}e`3Li6h=a3U?cbN0~o*m+s*IP>Dd*L5?`GO1q%c7CW7J#>6zJ)NZUssW3auBms1w{UZ^?*QXqqK!~I`W0oYU0?69NRV^6x<Z#+<EJGCA4ZM4D<P3^fZ_4#-ah)Fy(&dqXPcG8X2q_Jwky)bnCbmVolpf1$J*sEjBTh!NJd6FNQ38ieqXBMzDKgr=K6i^>!M@qXv%<0G#QrhKn|#Utjn0$1CuI}*XHuSnn>go%~(2>c+O*bboY@SD}_hz0|AN6kf`Z!F$LW#nF+F>4;B%M4U)I_8=|Fj^JVl-+m$dtOi>#khLos7cTTz_wT15L$k%#ny}I?FsJL71^pW+6YpxG3=qBuM$&8bx{PVNIgFHU^`g5PV&NY|EGgY1Dof+<}l>P~|S(6#n6%(de>Dl`&qxm&1g%2iYc1Cbz_+>w4ZJ(jpw}I)Z&khYOr45z=A(Rd>%rMex#`14G=Yw-m=I8N!*t>p7uYLXVQ{j)xOL-ie?9+6RYsV=uMkLoedsp-3<j&8-2<-fP<xILSxzr1f$bbir3fGoiBgy|7>(h?&4u|f=1CmJMt-ZW15J!Zyp$}`H81X!@wGR*1CZ1Za`8BDbadlQt!=oV*$;sr-^1H8<_0_raEzL2XB^PzG`*OkF8|rP?9eo5PmW-exAFsBCz(QHa5uUL?g^UF#84Fm*SO7xC0vSj{DcPsFsAtTsmUvHU5^!7Iq|0U__!?MXQU-#Hr};D|m}j^qd=jQi{GTJg6xHRtY;E186J&+}(<D03<BFg3IQ`_^iXu@fb4|tUj(C227Rfr*ZjlXJQ+CLl9#ghi?^D;({8<v8V@VfTm8Ik1VjA)_B*7wQnmp$epPQxmA))fRf-2yNq!4v!ppl%ofdwy47~VRVa3z}Y8yh`&*LpVk9U@VnQh)>rk4FRv5+*3{zyQhx0v=R|96*5N@fd)@0h0<8q6v>jB)QdqH6}z0l}V$qpH4IagaRIuM#)otpF@XxrJ|BV-j<2RtdFl=w%u+nmv@ZN8y6i}JF=Hk#lCm8+tK|w(wk1L>TM*&MJIXHs(_${OSOCQ__0P_XN-9c0z|~Ka@KtBIN8)x9g{<5_}xh5@R9r;x$2%#B@!(^ni-mlhqJz>H^i9pmFO&CnnmY6Lk8Pu6rGJG@x-5c9MY(B8$6NWwxFG_`?j2Qdyr!Odc3W?<K#+|5|^<4a%6ay#_SxPQ>bLrs>LxZ00;!o0n<PL7#5R>!~uCUAX6kYtPj+|$(M_d1EeT1nu?GRVnz~!3=j+e0000$07xn4rrUT1<W7mRNx21aieNO<t&LB0r9WzYYIP{9%IDI?Fk(_c)ZvyHQLxTQMU-ip9n<=VqAoGM&7#6cIkH|_n6nWhc2T=k{{Gl(sqWYnr-d(b#=Z)TnT}3Bm4I@$&15HFzvGW^Q@nX0@8foWShd{10{=(<a77n(`SU?IP(gfvZ+0-_iaWs}wh}y_4mtSA<#vggm26+&!(kxlCyIJQx4xD~TdpmbpCTLUd&tcDDTt;A1Muo*d?3C_h)pCth)YpBjWR?gGh#{3NEEu=5d1Y~Sz6A#qfelJo^)!d=Nt+~Cc)}^7^?Z4y>|B{(yQ|z25;@P^^<r5RBdyIUWmf&3-DXLzHw|NS2&mqHr_H96OP@h)u>UNatAQ`_hQ7TTGB3P$?ra%eU7)N2{JPUUioS8$s8`kULjs=<y%i4l5=`G9apk8oaJ4)sn6gu8|figgtdQXq%y2mC(++e#d?Z2ld)Ct`!#`hGRIjq0@d*pCIzN1z^<#P>Ig);lro_n|ENs8h)n$vaT^=Sqz~K~mzigHjQsVrXJN+DlDV^;+&U3CWL@wGhwG&5b<^+0r?+pm*o!*4Zkz`nLK*62uewxo7@WVNx(_HI7UC=+>IW&2CkWBf!03$Ks1z{!DaaKwm3I!1LfVuE`8;HmM_q3im03D`3q#?`qJx`rxuBXyKCQgeUx7~6lICMx@Y}_4b*Y|>^2CR_xBk=bkeJx>Mr|zb9;ELzjx`2b1f>VM+W28joLC(xL8p?t*C*}xGOXzQW$6ITQn+tSrlmhS%fkbS!n`+FLgPeEt8`{cfO^CBkF&O=iUm&(OD^3LQ@=6v4bPvZ{3e@uuRZQndRyX#XeOMN$RJ93nwoEW`@H7~5_+BJ?N>4STOc7<ZND^h2t?aVA0GjTOgarfb#=(1Fnj-nn%*O4j^=fYix@wF!3$Y!51f7eW4TcQbZDQE&tzMbWLH#JF|J9<r3SO$x5)KZfiA@fawlcwo7d^MY@Z+-@lwD(m`e9i0T!bcG$Eucp>O#bJ@$|xO|gH`5VS1g&*akQ7JoqOlD<~D)n{?xN6%+$TeC>Ng(8B-^sVl_GiQw}O~oalTJ-JpuyFz;HGbR3^Dm`GV%6+MerhBJzEA}*&$i^j*z;`phiCaOL&#*0ba;YfeuF_vL$EQ=&~Z0bV%|6?)~WcsBR(S48^s>gT|Gkpb;v*?9rY=1?0m4Vt(DFri|j;ot2=3VYj3>lFAq2+%r(&kI>)cc;`8=!No2+pk(mW-$yH~NC6W(@bH-9Y&3xGsj3r7}&x>EEl8e1S)SOYrVv8J5@QM=+WiXNka$|Nqma(jvOiZ{~m0hS~Ds2bx+4B0@O)C>{NqoutI@isp74%;XS7?E!!FSOPe4xsep8Jwf1y$3nw30t0neSl4SlmRgIgnh?G;!orl?pq0?N#0i`b*-ngEPP91ORl7^O+WhOxaXFXQHmB=O?0*(9L%<vG%<N{dROT)eRO*aL6Z1!q2R{g5O>$$v+S$Wr-cheHlFEm_VPO`gwBaZT2x%?1jK1U<@OtIf5EpH^y8CH-Y{&EKbH?Uu>mphlCZ11s(gK#<jX+$0>htG2nnQ&P0sjt;&kfEJ6DL8ymfhbw14_P?R-i{+H(MQ~3shAvMr^zdX&$EZrS~Es#m%&f-Wtu{wEmXLo2Ae>Pc8ifz6XcDt5Bw)18_P(}|GqRS|<iIUd3G{Kv!s6pmufxTMMA$!mm3}Mp>7K)Wjrz}6g+%0@UGSx$+w3?W*;&4Ma$s~1O2`6nBF50F+q+;%exd^W(azkvO1_4{e9m5dP<$NNl2+dWpd#n0rHmq;84OFqc4I7f9ezd=NXhE!d;+fyj#$oU&gkW7SRj#!1967t+Y7;F1dnqW)dqU@Por>YASS-oV@ytOGf<F#;8rzUlxTfrZmK#4ZgwW-g-WC?ZX1T9<bDEE@e*z>Pjjne2b<f&)95SwFYJcwNAIZCM`lOABKz<xk|A*#(h0#(2wCZ6wg$y(TGm8rr0!PLF&FkpU)P88nElJM6eki$=Ru8O1TKjQKFb<oCq*coOysImYZ-^^!-#RkCW#1?By;i#)9$lkB2m?ci$Uh@mRZuQdFDMn5!*mssa#BFVZpw)?Oc2FkXab`sbLB5E4|AQf#kCqKfLdbGA9L<NCKz+S`SHHqUsWIa+LgNah9uea?fRY7AbL`YRKOA-T@-x_ujGFz%@@%bF$KgBm4=Lfmidq5d`QJhA5`e?m*%Qxxz0NIB0POlTA=nxs)oTdS`50|a&M>6i)CY=h)awomI+Zc)H+~ElkhCQ4iX!H!;hSF6^S=edqGV$sHB(pmX71~f6dtYP!2qB!`2khe_5asBbuy04}FK3I;JLSB&cb0^=*Zej1&h+{IP)VoSY)Gs~_qY%?<@BrLmbaj&ao!mC(1!>bX2^U_AZ>qyu#s=6JhLH?9w(YA2g8HQfu^;Qr9-#mO*&pX^+-+FGTj1pfI^vQ;Qa+T2v~^g%_!oU)xzX+P(LuhD07C+Y%)O2N{-mH-fYlE}M_Gwjaa=+)B)lZpKl+8WLmkSpyVoEFHXm>t18t<9w#&y&XOMFa!~i0mkSlAn0vXLNPjh&%~7cg{-iax!De`6@G9I$}unrR+dVW1eh?NgailZ3+0z#i_Hi9R%eW&T22JCw%}G5_8}Q#5S2ClUc5I8mc#lZNtwIIxcV9WI6{L<bivKr)onIo+FFffgx9JwPh5r9u@x}!$(*@i}2MgVVs?HyWI4bc*2N}uU~tr(6w8aVQy>plbg1I2=Q2GO%^dy8v{&G=-0=EtF89I9Z>T?9HDGf@;cR0u;MsCO*uWxgDd5_GlOy?{P&=rf=5xr7AXz!T=Lk?O1prSnOSQEOx!z8B?c%8$oURop$US98Q;}{kQL%m3(Fb;Jy=FgO4A4Q;U!N0vO0d)JLjSm8-L|g2N^hsFvC2SJhoMq&+rzDx;;H<Ks+N$Tz%o5tmmV{<w(+(2T@kYr9oy4n501Oa!F$Bpdyfy5BXYSv@Ry6#DAn|7B_T612PMRC@GJwkux<`otM9ya~mQhpqJca!PSK>b@MEgM^kr!TMO3QWJmA#|H^{Pj0E)xoHd&93`Ak~rK|>|AJUido5g@0XoR5AkOkRUqW;{xC>C$w28U9iUj~Tp;2MSqYOZersR2TSofw;<H9?7lU-ij)gZYD!qljqZA9kz9ZC7{o9U_0Et@R4#2=0=n$%~<FT^4-vPZVQD6>dufXiKgv@vo^;ki00B5CFsmf>WXO((>HXx)mhY3xFsNoK%hpBf|8R)l{eAiZ*K4(7nzW1mtC%RR+y+__3EG9a~J-2RZ$4Ttp(E<TD_Mhg75@#|^5f21w7uQvi+*MvY(ZRpcfkFtjJ^>N&k~2AFxWeaL~MWDIA+T?^J>FVZeW$1wWa*HUvxy-3743*}G@P$F{R$3Gqo4Um9f*Vk{3%*T;vQgf=D>oF4|O*Vr+lE%ceM!e$+SEk(W#rb_l_`rqM_n_az(5F5BuG(<?Tt@GTPA;KRzOVI(d6jP>_QyZH{0f(=pS?h=;v+ILtVeqcTpX{k0Hx+FOhNbsbQ}A4h8}O;A-qlK@Zm{2fA7UNrJF#(pS&(o+L`N&8w5FpnrJ@n0%!k4Z^V5J-Vg=KH5Mll$i&B24GGh{9#_RTHi;?L;){Frc*7LIW4xFhAV7kQyIv1DaKv~_kXVtR*X@D1hG>M!BOf2zBzK)@2C)ZKvgSgEx@<5Z9=5%U>Sg3?Z6orWbWV}>y6_N|4<Zrr3Z*nWh;mojUw$nzl{WECd=8Qm$0Zd#2kJ$5<>mb(tftLfTD=LF16;xAGWLmLm3Pb%&7v^oZ+tl<tEgm?cf#4n$vVv?oL4p<Q4lz#!RkV{I!qv0Ds9LuMG!OE<T;l=<Xqvz*rUF7nZ*@oR~J}^P3^%?>BsjsS5|0(@&YVk`>jDd(eD~*bsD!DNV!qyzR6rC5$n$7f~AXnU+d?+yeWkdLnO%;z*|cDg1e$K8vC}?9Ok&uAld{9Gn!%h0ln50AzP5sB_7`P|NUsMW{q#+_6${Pln<RVN3Z6>PJv;026sOxQ=t&AXj=58o(vJrCk)hUJXRNLMXgP0L(7{fjVsgcO{Y*pxNOdxk$ELzXz6)n({n^BQeiQuxj`@#EZHb+?kaZ>emoa_Wo`$P3)wB&B#v&rPoU|js&i`JQiz4p-D4jFGypIyW)khK-1WDiuF_0u6bYf8bLA%h4LYE8Lz#+o?0lemS9g^rt~~+vWDMB0I|Tfa`NCmbmF4|bi6BUZE^{%<s?HqD4gO>?Hy9BHRcMxSl|XcCqb$$XIU-qImg~?t+ecIExqNx-Mq(wM_s`Zhn7weQdJnENBK;^UyNjZjR%6?kSb)*z_O!CC7EU;Dqs<$_5wwi9!UOune3%7=t{}rg9_l#Prtv>Uc20P)lETZ+vQqDd2WSz5Yyt&IZ|?fe^8%e@*@uDr?-p#L!6)pJY1Wc9WcDJ_rYl#AVWwr)2V6YJlj1f`eCZJEvm4U9E;qC_JSc$Ux(}zCco@0fzDy@Wt0k2U>^e?BYxGCK4y4=5nvNHdw+Q$QN3@Jv$jAr{@Gm<-03dh_gJobMGUNiIxmC+%=O<2?cuVZkJs{IH`$@X0IXDk5-$6DV1jd6Sn{&C^=CYI)+f*&kzkt;mgxd)h1a?_l)>Dz3TqFva$Mf%mkhIOM4mUu<#ZqIo+!BQZI0$Z_oML!aZ*}ZQ#Y|;4D4ISSgo4OPU-Eh_TR8gDpSk>%0+JnnI;4*@B`$(@b#D1ipt1Vga`4YJMU&m7Q;ikUb_uGfiHV_BsP++H3%8IU6S}&XVqH>&++S5e<-k|TzF1A<cVyh->YxwG?f=)8HJ5&fOy|fA-U~mfLMQ0ZktPgOv11&@QmBFA)o7O`1s3J;3G$o4db@F~sf4?kJAuuxka2{k(g~*Qq-lT&bS?Hbt6{*)PES(eOr>J{K2UG5q8Ve%J0aJO@2X2f#!maJT1hA#z`5pa4zlg~1@v#_&fVB(rmEYMc(g-Nd+TZ1F#V07jS0kcTOkknGlKc-x|cCo&dgO9@L=btb>uV&1A?}It@)U0VK5Gja2kegSz2;GI|}VV_E0njCX&aUjIJ697b9Te%tylI$2UMA!V`p$7c!#s8?VixQZkeuZ+;DEopAcI3@6-aLR0xM86yA;vf|7gWr|b*(#FAH<AG9ogxh@cS%kwDI|qcF`xRotDSFy6EZRMO>7E4SKPO4v($uVQ*RPZp&t39v#u!N>T3yLE&;ctcB!pm}%O#wjbr!|+2IJc->l2U1;0>)vXP|4iIpeoOym6`ssAVHq4E(pCtJ7{G&0t;WY<QN?u<v>}UcmA01aVR5ps^lO+0CHtN~M~wFVt~w`4ZO|#vq~+gEB!2Y;XX>!%2xuV(c@7{m@>!GUdRT*y##nTsod6T`<?ha8N((chx`wMqo55{Fys?ny<^n1Y!z>vxU!Y!?E!{d7?I3q}qHk{u}G4h-=;eZ4HjILOS2gqk#sTyTjFNqk+`?nG079j(Db5RHKUsF^zYa8?s@fR5=@1*{;=0qci52O#zGhEBS}}D{d`q(AQ<^1u1_jR~2KuW%{dI2ENn8{I`B>hHEK4-~uh|_X;AqVx^w0;c~Pt*tjS&%HAIHFS5YksmmkG+TM9D!bAx=TnM6nAY|Oz4_3oH;`CJ>UJ=(3?&Sr&)HVJUVa>2H9y}P<B1F6&@_-gH&e!IuY-#~Ps=5F~oqRwOIMgN+X7mT4(Km)gRPSSGhWj5>|BZOw8aNxkpy$x+J;L@LjBVTt&~q1lInXd7D8|&NeSF#{PsMIuSVjgiEB*6A`R-tOx58LH0HHBqfwktk*J`ae6yjFf3~?YO=8qd2Y$;oWSwGeyzoQ$*k>RdG1!?{P)|T;vq5#l)K4Lr31#8CpDLf}O3zUIX-)kz3l0^UkKjt_x2sf~`vX|*R{Yd>mrD^5XTTgJF6X1SrQDZ+)J>ZpOx@V}I0SxB!3K~<<!#=46B?suam1wB6g2H0wKHixe?Oa^BUvQ2gki0u$hXujz$7^YZ%9=(YgDfos6Tmi19n?N!7oTpb6f~K)vid{=U3+{)LFze)m#kOgOJ9ZB-(}y!GN8064`{S8x9}>5zl0{T2OUq4O@>-aCe;5yLDnHh&ImBFsYWWW!$B4<Vr*Sn#?aBs622Fqf+AqFcB)9ZSJ1ggq)E6Ai`kx7|A-$KFq2RpCF}-sJ8-qW47U)hSRG-O@H~pZ!>1=Oy>_}&7O>;6oql}BZiWIsu~wV<+VyedwHcxTI8ZHV1K2Y26^DL^N~ha6RV&8CI*kR36rr1qg*w%J3$AlE9r@i6A_1>*Q61rj2q}rXZ&QzZv@4#v#&!yLcfrvu#3!FjUdxzU8kt^V9{_=HH8jE%%b+pcK)kIvos#~`A2Wc#`FSiqgtMSep<IkjHEvvU7n;<i%AEo_^HVohrQ2RGnM6h38y)vJ67=cQ58!8lObIAfKi=1AS`Aec?|*Gm>BfgM%p99z2Q{j~nLyOEI^^kEXJpK@Pza3JbjP+h7&E4>>dPH%pg(h3LL4m;V4`->h$(5U)p)cFZ3cT*OLl1O=nJCWfp!+yG;SBQ=jxEc^TxzL;{;m($YDj?_q=&8Hgjh8kxNAP7+cDBF#9D}JulQMRzk|}s=e9&Gs3;2=Qd2EQyEkpj;<c{416GVcY(c9UdLa>iZir^lEK8YxsdzY`Bq!h{SY7`^C&pWmLPiSqjK2n7SaSz%&gEqb0G8P3SvZ%|26^-6P^rd{XqsBhmT<SyUClu+Zg6J8Jc@K9a!DOrD$~M@`+KJGiO4?9%MF!qlgeg(Lv4Qe|3sTLe4;|(6DP$J*07==@lS3mBNHW6*mhWlp#z*_k4NP_6hJnP$_FMkJ`{NZ649Ho-XfTflDK#1cOtHvjVIV&7&ONr9Vz`09`>1_zsDdPE*ex>d!;AOcV4q-#`AAoX!-pkRcrY#%nn{8IU4PM@n@~N1LOOXeIfx3u^_H&;hGy6eSujTt!jUcd)-1r!%7sper%S3~WULhR3NY(vF3$pp=rh2(tSiJy5Hl=aQLxFxnfzuBBIc%D&s;>RU0*YQC8wh=I8;7~%B!047f5l6xgGgYJ#Zitmx356Fz-uy!x4v-fTM-h!zA#`nA@itJ#=k(Wc=kxild>8&u7GQR^17*M0PXMt1dP{IU!PReKqm|fk|(wa#jjjE*<&6fX*XUxxVRQ_%TQ|s@PkQb8{E3*0Va08R@F~<(6MV!rL?Dyw|NM0eI#3uv?n<;$y7A>PAmHVF9Nh!@KXweuRj|7EDL%3hf5Bx+LEGp#OjY6|)LQ;w#b5fR}C?l3kVTqwC<&Eu5Si^bPX(n&Fm-WLT!&|~N9|LN&Nh<4fj+CIxB+O>OFbpD7Sqod^g+bfEWe;$F91{t4KiHKNtXluZy}vfuoP6GT3u$*TGf)AdoF-UJIvl@bcg_1o6*tm%WzEGjy69{aX7HyG{zT61n2{>K9J^oItMm2-64eBTo)hi1GAlhp;mU;~%+6K$-7qV{<=LS2$9?J$lpuqXTyiK)kLIv!eJI#yB=QD>X4<OjBU~_I;VSoda<V#pE8l4nWLlvf|A=@-fHR98kWJNBG3m*rk=Pk4qwizCG*VJ-yGChoeh0KHGN)KUx@w+$sB1#BkU@lML6j>6DfIp0O;+_m7vWPJmY$u{h8C@h0O!jlITT?k85b>5>oS)S_J^f}Df@X9z>t!VFF?CPP#e?!@CCgu8deBt-H+%*H~VqCT9QZk@>l}bN84Au`O9DKL@m{pW@1!rLBlzJ!suABP=KV%xb2ga4V%}mjp}s!_w;R+zwlGGNb<KN6-Zwfj|OG!HztUoo$~yVa-IlLet0tw%+){M;vW@guZv<0(;?ujn@S0}C%ToBzelNvC>4vxoYXDg2=nB7{7Z4Sk+~dN`rf2YS0H48!3Ur~5UBZ(rAbBZ`toBe^N)RS*Z$c9`q=?cTqz2el`Z7yhejcXI7h3goO4)-(g0y^5PkMvBvQ2Lr9(JJc7Omf<Zq0J`(zDYqzg%JE)d8VDKCnAd%g)~0KEwJZa{+-5`A(WP2=pq`5DsQ?cZ48@AVLGJfl6cQpQWd1rg#Xk(eOkfcZ=lU}RAw*Mt~aF4(hU>#rC(D^aT#A@(dC!sHoqdwE_5Ea>K+I3XJP^WV&{`%wdXu8mf?C$+tWimwT9Q+WE{imuB(NwEV<?j!fmQ9w>rKJj#CK>+v4&@^j>9cGr~PNFsEmoYIP4R=Vc`LwBzfuX>{#Af<S<Dtp;Bn?%M3q8>;8ng7qbNh&}0rk#J&JA=6ebeXfw!zbx|BpSs?w6HtQsQbWRg-ISPPyO#p(ig!;d^hw-R+UiJ2sKUM*ozd9O98?zm!t`0^3stWU$jddj5n#GS)-Q&k@2Ho}RuU+gK8zmGa=5J~l#WyCIi8C=#EhYim+8SndYiWKBo%UI`W(rZ3Q4wjPz_v*l$FsZ(}srdp<mC|~g@{B&%#pvAU=_7wAY5ul9@+W>L`Q?eGX5V4_&f<NssOak*mbvZcU)y9!MD~7^CL{lu1i+cqZ`1<UGXh?{y&u-={KE6+7?ny_-e%54m=7^J9^@Ce;Z3~TQ*iFM;4*Y!725Z#RX%d9ue5IzD?2=#lNO8*ZxQ>KRJn9?0Lb9IWIByHg^!k%|Uch081C{78O&Cx0?M>0-)k^(6-hu)@BVeQw_AZw-DQ#tkQwqb>4N`~JF0#`)8&t2-_A&Z+aB|uiD^CCiUO2rW=|X{qRpL=7G#uR2qZX=qCGJ&Q6lzmR4opkVj3O_4l8`M|K(&$;HhomNn;PF|c?AbZ7^<DsFxN5^(IKgk%0dH(ydi@*V`ksV_B|0{OqdA{UTQ||y`&Xo3wl>%38pzdFEBJ@N*yY|jI)bIf-Rizd(B#|+!Xa6_OmpQ!^GI7_zu2BU(+Mn!A5*;t`sn>*;lKBZ6}DU+!HgU|A&3Iq>Qp{4(8>hT+%35vJBf@PH+L1NZ;vh>T*u|3GMJ<ZB+zeUZLXY&SKqJ^xXxiD02=pRwY83LsoPn9A>xa7_*2qUOiH1oWVP4_*FLN3zp@L+l*<U*ZlN*J!WAEz9$5<c_>$*&2pqqks;nP0I>Ep4K2JaEgA;{M8qKtQ5_Rtf7S+}<sx|Yc;(k93-dutSulQs{D=;&Et46!t)@&65{wY2#20G=qv%*Se2FFj-*8Vz_V&mccOA&?So9KN^LpSQ!nq2YF|e&?uY}m1`?Y-Of&BfaX(lNdr^u=Q6?mW}+zV?CyG(*oMds6JDn6vO4y&p03J*`?C8ugxR*I@OI9!jQlTGAMG?|Dd=xHK7OKw=W&~~q6U(hP!L@Uq_5UynvSEcCzx>IkxeF)iiHIzS{wnpc6CS?6W8{*>4WXu%OmvB*fK=&*$(HzJTJK?ZsWx$oJ=IEHl$X$bTcH^*N##io6YWiG3r4OxjhD9<G0Q9P+L%fY{RF%Ay*F4dR04=JHMY;MS-^+SXa(MekJuuS36ssNDoV*oFML<1Q;~xc)`}7RzO6eso9-2Y_PGLXL$@-_z%qt!;<=bb%FM&evM=lOW#KSic5afRCMhe3hRR5$}W6F0MiSK<F4By`&Q<jRD$PYOM&!2=KnbGAmRR}h?rb3tjrClhYh(R^<_DzEIRi%C;acjDySgZ*QrE-sc9T<5Lxfq=hrHOapY+OPC5`9+-jtt`U%|#T4j1zKl5qI6v8P?C}CkA!e@jD{OQ+<cUP52C#+dnQY`Va+Dwq9_KaD$fJK$}SUeRj~X13_f+1;(FZUyedUcxxgKen`%BM$6CU#gfE6{+g2`a4(%-ru_HRFfdnpb@H$pa#tr8#`N76RQ9}Zcpd;+*MycaDHq+I&Q08d7}=5}A#TKbn>t&P#-dgR&o#&on4XA#F-hkAvw0v?PN$McsSp=Qt}E3(QOwQ52<*mrp3{^gLv#54Q$=?rUO*vrl(fo$N5=A*ufS)Yc4r?KE8K2Keiy{&V3`KdsBu208O15xDllhxwA>>wo$sr7yrl-}0>Zn#pcrZ?n(C;zXe;-(4+#i5jJ;7Q9QJ}OnW7jp=ma)~Swd&!P=N7w>_Bw8O6*Ey7705s$Ad9PWbo4?U`!D;<L6F^p(K)+XTELoJtMP(#r~?Nok4|%<>MQ19rTkHVM~bf9W-<xal1pA6xC+5&S7``zDGmP-1f>wlGOtUfJP=7*t4}S&{|q%0um$XSqDo4o;w`|Ce5RrH#|A0M*XWEAMrW5Pn39;L8p9p_C_8eNd`-aY6hQFS`G&Tlmc{2e6p+Q1~Q5g_$TaB@9{cQ63TBlVfaj)o)`dHT<Io&;GSCrLIF;myK@XjQ5sQL+VocZgdHGJpNrp`FFX`owtE&hA${kn>IpLW(w`Cp$MB?fxM={}#bDq>tn(8qO%J2WN@A~I$xjf7Ag$n2)bFkid*+zHteMxf+6|lCMWjPFiWi-LaR%I=;k3$VX*%QUQ&;Az;wv%5`U#34-`M_3YQ?wMW$mY+@VeKKr}1WplE(^vSj0*$zff=DoLQ0Y<x9qv^%54qH&;GlP0q5hqgk#~ZfDl{fn3=6gUO^ohg96Yp*`l|sL_gc5p;AuQ~|y_Ffl6~Fm^!C;F!hpsK+!pMFLy!b*M@RMNH&MKid*h?rI9Hq_L0;13&B|92@F0B{U_UWW_z{pBx5zTIIv=epMwgP5;GQ#F4-)pv2xopOFSs^iR~51*L@b3aTrnIEQU<v@~VLI{L*DM2~K}w(+l`r?Df-^qba|XvpsvQF&-Tyylv<ffk2ytzHFO^;n%VPA8jH-=DNaE~CEEZ?R~qIF^jF^R_z!wbolG!^8U4p-)g~+n=7i`e|buk&taU8gjT*BQk${6L4{s=n+Kb|7^@1nOC!8wYwwiSBAUqX8*|=|Fo4QS&f(`Y5U*cc%315%v#Sat0W6HUglm_u}9Sw02K6CDA67NX~|6uLkJn<SV}7A%T86p)9qpF3J!$6m-}%9i<qjBxoYFYy>Ke$k?l2z&GqZ-dAg6uUupbq*uYD?yDZ+ngO$Ia)Rct^V;8z+qdZ*B=C_$To)B#|e_V_?qB?zl)r&IIF7l=*YCirrVn6WJq`g=sh{3xiXv_jjUq{SQ8(L?nd>67h;JzovJ-z{MVQRN&AR!f$S2`;zt9$4vF1)GuFAvGsIEAT->A!PgO2KOg^*!ZT#q@hE4HQn>90&Y(qM~zsF<R};-3@$f8XDu!qtA0rZ&>4arX1dhgaK(}kq2yKm15=KjMzXIpS(}1G<r3oJcO@Dhb?rwE|_TKEen9~geYDdP2?1XrP9nb<HnB+U2*zk=Lqy_-6$=FTMQDR&FMi@j-IoCDAoHQjs?X?t#o`2Btj0bGk{2B4oSZ_Om*(+YO4#x1&asg*_GJ6_WQ~#L1zRRNqn#W{x>m7&ebF3e#K!8utmJL!AkuYz29#o(i#lH)itqLSRrr8-I|>D!*v(mQ2>(#J_vK}mJZ}V#2ExT$_CeHK?RTqA}Em&HgUz=3y3T)osg;dLZd062#Qux4)w3s9-&GIt6Nwar*FK8ee<uUL^l*djKiIqA(5E~gR4(Yd{dvE+c<K(O332eaRG>s6OeT6RFDRdfN>d=N>Tr;n(DYH)utYh7Q*gq$cVve$SwtHha!+ryH|i}@7z+c!^T+K8!N7pY{HS_1w{4W%?W6EqD6i6XzA6Ozo&vxTE74X|H4~hBkCu~CVGuJqlm0|=;#iE=G4i|A^$#m6Bibc+8z^(HJ0AJVpcx5r$*T?QVt&E*<3dhqcAFoCF2*wtAltMF9-{Ck)O2ZH4}gOl|u|cY83(rt{H-0FEY7|evw84cm!NY+l0K~0dS3BZh+r2S)%XmnC?bSD6I8Wu``Jm(GZ7L_%b{0{*Nl}(WWkNxY)`+XfR!sz@sBJ?Ae#NqtK4ThMtNL`mKn$%G1#;ZE7pB_|rm0zXdV){}N3VY)BS@9v0UbBXR}d{eaNV8{Yqgq=S)yN@0i%KJhlAw9F190=}F+r8I;#&l<ZnvsOf;FEm?ELa7L8I||J<1fh=@yJ1qq-DG3pVs|<*AS(sY!qiC#9kzEx1i$xXC|@62cCTZr*7P=hqYROO#9Om$xzW*AGc)ic1ba;jj!jYHVbxth+ip0?3;Ml`U_eMKC^#kNSuK9b0KOEP_Ue;4z=ztvFKlS<p0_z?Mt@dvC)u~_yG}AWk6cccj$ySt7>_iWSa4b1*t*y%18!-ZD-a<@IB6y4prBry6U~hPCR=MIyn!FQrxh{LuoAY1tRSL(){UVt#CXboY#c={+`P1TMR&i?X?Nh;h-=T6{W7GQ&m@HT5xAP|aFYarOHA$q0_C;LZiIGVl*R>!<i8H;pE#DG56ou3Qk!~Njecy<g(9NYtyfwvAlugTqD9#|0w+1$?y_#55S}khHJ8!51>Rz<1p&WOoa6_)g<NA^F7M}y|2~0KsyvYt1zRM2hD&JJkkE*anF(c|Eq25XaA4j75(V#zV3XRvwA)buF-zaTA?pDn0Dhh3%z>|GRIJgcZqenY`O;YjB_1kS$@1}8r|Kh+ijR1|z6he&BvihS4*iIXhZ^K@!GrZLTyhhs{fQqk=sdY+hPa)sK&m{yx+~Ew_x4kZH_DMXH`bV&#fI1(AQe2WCxI;gIcbf1yfc61nyY!DDT$JHJ$KwejgI|oxgL)%0BwlLQX}1GaSXD2^S4MQO?oB*&Nit>7I3hTpchrg?cYaa;c}9Qs>LB3LBDwfaYh9dYr8Gs7dM&H*hpCv#L)B9*3I3MO`%uF>H^(HblYg??l3jPmgysD8KkYFUD^gEBWxc7S6W#Nt0r-ng<<2==c`kagN;&JK((sW54TOEX@xkD5G?1lBI6)kkl<|Z%=zvqt@*m}w!q-<)M}og*xHA6D6;;K4YlyKm&RoelE|I|00u^|($j*qm(<d|oas{$Hf&DzFc%+4CN0Y-2JcnP?|h1{thT&$Uj<gHJ?*4cL}zc6Kwzb7`|Ya0D<Gl#nH5u}{B2nXVq1gsCOHy^Z3uJtttnK@M9bGpLWNbh>6gx>if}Z$|9XFr&_{AmC0sk)Tipz9=42n%p8QryiBt2bSA67TSt}8K0EbgC4f3#DkrM(1qZuQGS)ebDJ+R7>gJVM?M<4ji=CV!)YYF(ckVdUlLFB0$kPX1$0%{d+A5BdNZA>5cWqOnmvAbYPbU+}OwvcclZqiuC3i1NQ)9@k<AWbIEL0-tIV0AUw)EZR**GVfZ#@`9w995v|@(G%kAlg~ZuIObiwg&-{X`z<apBc0itb_HzjpNlEQL?2B$d}LK$nsGz$*pk>9K(Uf;eewyv3?H2G9odosnHIG%Tz&lcT}+J2j~9^l~AZU5>|}1?_iumB?j&!8DhX>T|Bz!W_~Xr165V2@|gnh#sG#LE?ML(#QZ)eR+KT+EV(Pd^eRO;ewHO;-Hg+d{rO(Dnua=y*aR5ycXKOU+h-7@SKfX37xD9fhnY*L`t+f-<6PRsnAWvuGru&h#g%D9<aJ=4hJn`+vQn`DNzw=Nr{}*+RiW$<(2Lk$qe`VG6I@w;Zpp$CT$dE!)H@2L?%=yV+#|1YBVMy?wcp%~-Rzm6$UO%+#(aoIJ(8}w*3?T{^wGX?sr^lU<<PW5s{Bjn-*i{&L9rMK!u@veWB3?=Hx5*X!{OhC6QAy>)-1O)-aQNU3SE4B(>r<E$bWu=GcmG|MKDG_a1O5O%|tmoz$PMlrz=oGoCyyq1v%I1));6_o_(LPBa6C_wIJ7CMVe_up3wAJ(V2+!flr>~aWOH|b<r3p8ZVPj`@LdUmJ0x=FbxGqh0KpAyjw24F;$!}7Lc_8YzPxY_pHIQ(sMo+^_Xa0yGM{so+Ob<N-xUQik`Zp$zL@B%XU+ojxaIT(?p(+?*>X4Hl|QDi6kFjkwD+&2LTOHG7{>`v;<wQHX9k89Hfu3ri!fxxlr^R<bJ^e(hyUEBpyr2-{*tE=E%jm-Q%Et#!;tREYS#^OqGP*8Sznc5n0PcdA%duf&gk0Q+NIW)1}TyT1n<?LC7JZ!L<3rj5x|XzGGr3;@?7_)5MxKx#^exb#}CMfe-n#u4TdE@sC?<A8ekkZG&Q{3)X^ToWzRSn=LbjAUki$TlD@>-l}YmlGe*;(}2Tf8F`P^z^2`h0->a*=q&N;?0x&VK3$k8G5zRuc?zHlIIOhGK@f<;G29tQmk4$(hpI4*O$O=OOsTOWZy)}I?4ki6sNDLKzcMNvb9wPvAbxHi1U54c9eL|~Zu)EKy{4d;q-kRH^J19Ig`Yy$dAA_q<4UELdmsSlflSXvb|?|3W&@B8D*``i>!aFl=DM~sF$WicGt_k&?PQFWU+X7dD?B1{Q=!v!Qwx(K&z#^%s*qr4ZoZWTd!Q#~AC{ng;&)7^<!g7up8FUYDTbD<awCf9J}+l_HsA=>bT{hGH^;WFh}|1dK%>~?S(X<go3;LP5NQ$$FgwR@kP3?-D`u#`$}=pe`$DeemRQjeAL;~8=5VOGMjeA-rjcHZ#B>&rqM@ui7+=H`og)v@?X_|F$lNWi^8+O!>7hKbFSyM*JN`ir`w#2Y{*-!loH%4U=CxZSS9!63Bq33spja7LR-<$(P;Yz6H*%Iqx?PV}nK`diT;xkS0!~_Sdu4h83cv&Xhux=<!zM6iy_>JRKLkYprC=mTC=1z?0~34RO|Rs7Ib1Rb!Y}`3T*#QD0y3Ud`3W&mWU!wE1S{K&`~gcWldyhVvGMogK7hBKKSNG%X(p9F_(jle5hPX8cHyjNSCJw&%N^Qyg7ic7E&moogjmw|TX|!dGLh>`HG)v0or&zFt52MpcJEb4^KCN^YEMaORnlwqYIFtG^f~0LH0-+yKR`cOjbZLde{J0&AqP-&j3*1A#gLjb0e86(h#u`e@}0q?UDdR1-L}3jj4bT{qeTsV2;l?VcY};u0_Z}6URC|A+efv|?v$tk1di6HkWkJ8it}Q84c;3jaU=*J%yfn-Bf&<#&2eDrx*p@qRTbHd)B-0xo^?iX12B@tmkIU&qz7pZd@E+nauBF$LY9mRo>jWMWSEXSGfmdk%8iy*f8uUP1^jb6TLPcE;?bue0n(JDiFw&IC(8q)q<&APa5zi++cH#4O%{zUBuoYbr-dSAPobkrH=+!g>YzEhQM6sd#sZQzBszI>L`vgu2R28OgtPAaarxYBo>L2POK7;lBJBCt0n^RRdTEhDYJnfEL?|F7UAx)HOeXO|7;RtQD`N326?|#G3Q<7ga!CnQrLZYG5b9d#RmLn-u=S0%%h^f~k*6b7luRLO#Cjfx!%Ny;gpNa2WYSvX>CP-wM`dVyanzOh|45ID!jfvLZ#><gVI?K|E_?~6y6#!Hy4tn9M(uEi#&A+HKN6PLC@4<Fvoz(L^bsu(zUGTXfh+u1;Yk$#eBkz-3Mx5J(+(*7YR~{Cmz7?)L7Z%Pjbq{Pd%sw#emNoD=>K@g|KC{EI+<fE9HktK1J64vqfVV3on4!3!wCDQP01tgneoiOy?g%O?EHhZQNpMhl=Hu@3OVF5WI;{A1t?n@NH;)1Z`rX)b4<Yo3VmAQ3{?rV&PMp|2$gXB=~^%RIoydGWo951Tp8q*5Y*b-SxT{%P!+}4R9L5^$K<kC!2;Wsk&saDJFC^ddF)qx@k5u<F*!!SrU*`$Y*E?UH}Tuh@2P`k6IM#(<m4$RXH6KY@SVPZk6YM^?d4>WfkzCTv)&Yi0LgpaP`|f>$=U&_1uX_J|8PpiK~RDXLTckoO4&%IP<nd9TzsPow5$b8fF3k5#u{LY3!Nfew&s5^ue=^LurkqzuJ<Jgx*F*8C;O~hP|coZe38|~3Vz=>n`6K3jhGi}%Yrg?UF>)Xz<q4WcG$tNTyYX&o1s(Wx7x>zh_<y`k<;YYs)$dWuOE}Y`8iMO;U?!s4_^XWzGFd7*#LV=rj{B{bJ%v{!fLC57es=VUlWxB{eRoU4eSvT!8rrdjqK*eEzG5FdhyQ4>t4JnLZEgDBA>g~a@@v?L9gTHDl*IGxkp_jQC$(_wrV;eA4;dJ_pY!5f!3r|d!hD9bk;VllobVZrkw6!X)jo1W|h60u-w&lMnJO#Gm<Z@JE)#fOh6+t%~++sl#Z#Fu>^y=YgY41G?(K^NgTOFDormMg{c}XI;m>y^Y}G({P7YS1;=I#XQ|lJ$g-mnaMB7*H=uaFul|S7C(-c%j9u;mnME-&H?7bxwFB^2eO$f6!*(eYQ>xyaJqmD%Qo3QkXJn(w!;f8N(Uo{_aQTiKk&?y-vw)!iwHgHo>Rqg_xk5iwa<A@l`8t3P#*Z^<gi#^KdSAUdf^^2$dZ4UlnDTiqyL6KIG*`_Jf2)D=#r#A9o#G=%L!n;nQDvNxZ{uX_b3q^%{)|I^XVUi6Ru`tqPWw+%dzav`P+{B)+%@sY-YWtjZW8FMz}E(mX0J}s2spE;c1C#KtZ(u{0Y1cxr1|WU=}lJ845;e=o{bLQ5UQ4Q)&p`OSCh>`egbEb;3|`anrjDm5Qw@KukGM-m_Y+d1^7oQ`jfT+-WTZ!x&1tM3nJkW;hDS+rtriI93&OOk2oKzEz0C)auFMvegg}z@3vdz43>%GYGH*J6&aO4qgjrx{O^eY@>Ux<f{iG=rPUw{iPppOp<4aCoCdkiiAklH_H!eiZjoVI-i2JwA?GyVCtE9E_XvCqQ!-i5yP0<3pf@`o;nx>))cI`H5Ih-Q$)gMpnc_Q7q>S3EY0C^72lWkXvNM;Dcu`r6&rYgs7^9530$Q`NL?}rGqBsPNn#)YmH42o5N{$>`hoKs4;*kze@(wD@6w43xFR9zcj0Kv2Yxnf_$+g&qRt&_Bz)E>c*IgB)7{{vvI7|sS<s%`|y)C1k`3n`~%3U(KL#A^IDw;XP$NQe_40$)*0rpJCfn-zh;*}?|QO8&7+HR@C;jb70Qy*BC<vrUbg<Jn3F^(AqK4+*rUu5e?)Is;xi#PDQ6id#xm<EV)T6mM4m-)oyiW>jD1kB5NAWSW^OyQAQxNf37Ke%71$Qx?GfLQQRBTzUz)sqBFnpVwFx!KmidNX<^1cxDe#M^g|G!mlJuQo5{6a{#N658jT%OD5PF*w@6tI4zQU3*A9774^WdTa+dDTbUoV!@?u3$iS7a)%=Y(`LrU_elBh-eh*nI|k)}(vBPne68b7509eB(_l-XkD@|6-|rp*Xmkinc?<_DRtO55nI5(UC;!|$i!H66dDC{gSx4BXq*I+L`XkK7?hFu6?n&k9zUfVO<||9!3vz(E<fk~+cG7SZ*HHO*E>c0qaVo$?JRi1jB2E4EOa$hrWmk7!N0x(9HPfvwKsOsllp{@Q@FU!(K$j~LobX(P_`L&qUcf6l`pZ{p3Mjne_67MTs_-)nX1j4MtZe%hd=>E$hq5%Z`?tNASV0N<%{E|0f`YdOx**~Wm&X}$zFC-R=bM?<eeoJ%2$bJcz`ouDjvBr{2*+Cn<^P!_xffdRt*_^+NLMtz_%AqW>Z=FEY>j)K_6S8FiItCi_S%jT=!p8{I`3Sa4vw1pY+kX@8QqQWv;>7GAq(b74_d6;gMo@9ZFnE0{7ZO<3g{heYOMhv+qy6Ua8J{Lv-=HCWgIsr;K7PvYKWQZjNlgYk=v!Tludf8VMc9h{sJh#zO|e(KoNrzrqharZQ#ty-tV9>(6hZh&mx@Nm@)KpBfp+iaV67`rRDf2MR8Pt)#$gIp!5S37^Oi5mg(0%Did~^gHb@XvY2!_sXJx~uz&N4rAs45=gVm5Qs5f#`~PaQuEmmz7yZ2m!V17v<D=Hmc#hO8SeS%;rx&;JP9INa!XjmrJ&;PBqYqUZY`34znrxR2l57;6_cXu3X}0d8cKl{L+{85()SZxo^2B=bTLJO%-AyX6Pw<XixDq62bWSVhv5U+Mu5~4K2NPpqyHdk)*A7EtXF%7}PVgt@rTC~pU%><UyAcBkGdv+%`$I&*B6>O@uBCd3=E<Bm@5>?QxHkg{%}*zB_;o0H><=9jh<+WwmBEJ51lMr3_F=xpTHiY|+bN)3z}4k&X#=fH9C0)MOKf}<>~eH}`|6Xt6fp>dx5%`jRy7J$lfP)HrpJYLcIsBYq<rgA!I>5CXsSHHodDrBJOB8OyDY(>!3vxo=N~nq`89E>hJ?Wo0+;9kU3O$@=7j2Sc%Bk$kckIA^{b<%GCbqO_&mb-=3sUrFwEFA5&;%$`Zc*iyEMA6F5Y7lwkLkB3K@j46D@bL&qELINtxez9ZoI)ZCxjb-d{2KdzmsV@L`*N3jtgO(02IPDA?PJ((&REeQb|&@YA}9TP;!FVHVV`2V~><JfQ(3aZ0~k02>ajc4Cw%8LFv)UnH#n><HE1$YX_i6kRBHY}KK=D*Acc(r+IN04Dzf5}Ox5!3^iU#w7{+kX^TXB|?9(CJA&p!qpeBTqjV{XP)xSWBQwYqyoV}f3PHfAqkb^A>G}h2tKbuw$?RoPW;(xOwtVuS7*ST0V`*?<euU`%xYyDiyDIGY0_}zJ#ds^k2)00Un6t|4wOy83|upyd&WL0{`=$+$0374;V!c~?ja{7faK4^Ji>qmyQlomKLBp{S0M5$F(H5JIO|xq-eO)#uHmk7t}tIdcb1jU-^es;?Uc_P`*4|7WQMo{e=!3L%&K;5p}*|b!w9-m*kW`JbT(CPa8<(cF)PF3=LIf&8su6rjSESiA#n>4Bgc75CP(PnfNBuJV(<**@BJPPl{p<0SqCEEDxbaZV-49-pb6jy$N)HB@*PHxxY8mZgWkLoyIK+5)#Fs4Y+ss$=yvM9TF1E$D-P6*@`Mhge4)rgx-+%*gkAooS(Xz+FpiDq(jZU*cvfFDtl7$vY04L>2_@RZgwH&53sOz!6Dw%0QPmfTUw8|5jn;(ju~NL@zvHR{qP%8&201iXfiAJ3rwcD#Mu=DU5ue?tv;@`u4yyfQ%dyPxDm2TXt%){kO_U%P#udre`4fAxKUY*$J=?Oz2;=UCdRpeqt~xpOEX)>Eu0*Rrvg~CGz{A%FZTpF6YIMTsxSZ|bv~LVTqZ7U^YzC;Pva#r3GBl!y$oOL)d6OPKN0PPExuirmDD)twF!E4Rf?3kI2{HBzP3SS~b_jzaLETC9*$j~XfaJQ@s_68qF^3MUA?XNip7#?HfU#j0&tGEAp-BMefRKEnX?yTI662q~HU|CjkkxY%A}L=Tw&qx=Ihor1St93DsvK+a&1k2!AHyeRGebSJiV2wK<!SKVy2)$PS9aQf;|W90eBQc1UCsQgJp*igq5;S5F1-lQAuBl*B55LnK}NecaXEGll++ryJpC8H-EbR+{C@|7$|7=c6HP2p*dbf1BpAFG&8Ty(iE}Q<Uek6$f^Pmzl>uH)wa6AJ5=sI3VcY{3%f<^esZtkL{szy|LS{=#XfmikG76%EMXgXLL&2jAra}eWTP{u%uT1toRi_(cR5r*c8Fm+WhL-e}+SBK7CLso*Vdptue8{AZpOi~-jOOIrLwJD5Mbk7bHQo2W{NPxr{_O{GMIllcmE;TZpr&6FR%`A`@ReKlv$Eb|YXs%0X7(l|B;*6in+;i(-dEmh+N17cMYB0T#o;%>1B^#ZD@a2!{||Jjk_?1~pkEs5ZILGvgwUW6RYE;mX!M~BX{8X1s-k%GyB``n)03e!AexO9!A2-WRgO#^p@XDubJa`J{yb^P#;ddXnPV}UQ^{fJRTJSz)KSe*p~i;;F3?S<xWn3pN!w7bW|X!Se`Hi9mI0}6Pn$4txgx+HdhPba(nM$tjDbaT+Z$ul5i9chN^}nNyM>_xz&Pr%#?tCs2#ew{8So0M7pbKP`H6+7FrDQAt4jD_u-E)Sz7RKv(4}U9meAh6kqmk|#YVc1CmR7^e6l&%!ymS7tKajWx;${fQx24+$<k&mwF{{dD|!78vvw`dY1a(a#DV7dZmG_lBl?jlf-X9h7#lD}m0tMry#4e5G4E(W->b&gQxV4c^pt}8jM2XS%U*53MjoW(FFUwNb535i7q%-jFRScE^NTF5GAF%<Wuy)uF!ImVeZ2^|y-I6LuK=wxTlw;Jl*6q-tRs0AVozOm(e_~73%QvPczOscgc>tI*|n*W0jZXl3Z<I?fhb=~`A>w$?WJ6c8*rKzc-GGh3J2hstL&O4o`Vk?Y?3Gh#Z|A`^|#FXpJ7-{%2EK?SDTV+b{-?sIX?t*^H1%3YUTNoDjhF>9(vYux}64Mnc6fr2@@yJM`P}7C0kXxw3fAPfTDW{$V?^1FDR?Pth_FXzTbwVEfZkmrv+q8e-6l~piYTrG@n#&nx@?%ShU0dL`mLby839vB442(I~YDyhQXLF$`H82%2Dk%@BNg75Rh*J`u8qyfC!qHF{p{*JP{MKo(zKKf+8^@$j&mk(TH@KV@x2xr%mFXpM6~_8j!Ogd1Gkl^I@|o&qO{@$O|&?Ar767o_kHGoS)8dJ8RRIdcA^Y?I0tpM{+%uBH$I1j$@oDcsfq5M>gXu38K#0p@ht2-s=c~9!9S!L#+F{`ENjy1|pW%<D-9*-4=U9lqk6qfqsXcGm(Xz?8Xdjn$@lG$R~M{Oq0~Q2Bzt?sdg?1j1&wam_^i~AhESPL+RIiQvR?~$$2xWphj}}*!VA%H5n^2Y)XQ25I!e^6eN=ix>lB0M7wl~$jaYqwdfi*Ir9q_&(-mVm#8U%TD=<X@RRu@U%fm_$sBb>ClEe2g60iLK+qKd1o#-i)=lJv1Oz0g7r`U6h{;^`^}P)X*ZzJ|iOft8*3GW4K0@srC)`vP7sFzOE#?Y>?A*h23$>mi3FYN0R|y}<=5ahn+{EHe;}3|qY<%1zr=3!r!ioz(scQT>IX~Rm1~F~;ms9LsI!&>vPJSLe^@Kt6Tlt88TdaWMPGLt6H)olpUh1DPCCg?#THLmj@-MIn;o6}Dmu%QS17|;L?H>(0f<=h!U3Kx%Gw*DUC;iKXWP^XlBM6|_*YI)pu&gtVt|GN2c1}`(SE(KN%DoVuQvyNsnhbE{1&9#OD>h{wsCy5sz(dZq-bp!Y{XZ?(K2!Fni|Cg^*c9-Lz~*sLE<Y+*-H**$TRMMM`L-Pmi$?$YW`F0(Pv`2t8G`A*An@bjMV(bDs$28sFQ|wfK{T~Sc8&(I7-G+)e1CXevR)<m?7phII7{zt`(`uXNquYxrS!Yd0QRuHDnVw{Pm_-~RYaP}4kkRjHGNK#?S_y(<(Qjf3OqMNTpTd!{A#-?<hOc7yDr=jcfI^~t}d!eN;y+XvoAeU(6Y@J1QitW%h8bJ04k|VDy<e{vPZY_ihg7tC4TVjAtcx5^4e&CwD8!bu}a4zv9pbR){rs|Jo><Ic_h-F3DStjq6sn$DusUAuK?UjqL5c3baP=w?FqFFaUoNz9WqfS{is<OL;KcJ4Fz@)BnWO;O>$N=($Q>|naNpf%{Dz-%AQuVn%{IqWwJz*M7bdEk_i(nCa!vb8Dx1+%dAxcL`-=M_z3Nr5Xj2M<ID_{DbokLnK3KS@J38Gb){o_gW6klXeyeBB^P8FN)A;{g5oiK3J6e)Ao<F9P}=`#Hw+lQpNVK{s1gd1ZJ)a@97sOFA)3L1EzP(O478Vgd+U#LSzW?X`O{I{L=sna$0|#pFvOIJ6tWOqGNLR1i?+~1z|c)^M}yv9j5TW;8X)_D@M{({MhD=dLP9kQ*Dh|pQe0go?%yo7Hb1Jc_JBrj=1P%mvJQJ7q=ZJ?GDQg3J>oG~JdNF)@SOW_{e2x`gnE&#@E8&Zqm%8h-b_;{?{~&rxME-xdqukr;+IjZL1QlOEA&*)hE+IQY!HDrg_tARpyuaeXuw#@IO%Cv2cL$U`e~S)BQ+FGW=ysG6Xf2>D3N<-p}ssCU>cVJ*7O_6sdB<)&2Ex-Oyw_{Ku@;6?~6c(c6Nq_9Ej|?a#;fSlcjqt>cCw^!GFwaD;~*<Ok0tdo~oaeh>~uf8LEp`Mo7;mH$E8nX*QpJ^pndhao9%j&@h>cNJ70wY8%R|U7s~&tWg)(PC_p(N!LO63|n2WI`1$vHOr?)Gxh;EZW}V}=z_C-)*veEZ1GYkoA^h&4$Z>rz{D$({U{Og$v&qEKBlBetn~fX?IB{yM`cWCXVt{&g-Fi%`}?6*do7+#uc<JJ0UJ3e5d#zsS&Mk*u#DUHid0Pm5|bU}MLl+&f+aH`qlJ@=+(K|B{2Bgm7Ay^*cui9*HV9ZGKu?1p*cn+j3#9{&H~ZY(NX?IM2cwsA?p>OPm+=$XTLw_sxS~UE<n6I3r$MS%zNg&#Mz?Ayt<`4FB6}@suB{*<Y(_YiZXVh>G-i(3AVOvogU{>5n<`A^VvG(PSP6k*oo_~69_iK@^Emj4;o=>Zl=KPkSJRNRIQa9<4&d)0s)YX3LdWdXz4@Nc$s@5tM^w<X29VNbSw>CI4c6rWSo+jya4RP{=Y{e9;?i78&`!L3z!VWON^&_21XO(piz48iC~VGE$;-;d<Q+!PbmNC~3Jo;ZMDfz8B6Oj86@A5TTQnVH-+g13K9OkcvaIAnkv<4(T5}3HbM?I?qDIBZ=KB2?$r*a-R!-$))5Hy*jB@5T1eHW)i@7;BLonr1Gei&@%8MoSN*siQdO($YgRUg&r0|!gMmmTOa~ddI1`90t#kC?v`0GImp;_c}N)PT|bwxO!2efU#D$!_usRey;Z->~ZUmGtlJ3I&rz#;y2lbon>3>WNt+2tfx&E%=zPC{tg24?3r4S19Ed3Gd~O#-uvUzuBpC!zqkggCX~j`)997NLOLy(W}Oi~;5p56Xlh9W8LGk8=w^{zOZ2<ysMdqT@))&q8IiFu>;LMfSag&aC}ws1i)ehF;Smj+gkK;=IO@5)al`$X_76C74tEFL~5|(i91+cBr=)XmH6Jq)VrQ&9GM$YM;*5burWZM!f_FUk<gBfWTcn`9Iqj4RDr^6&pVcP|?L#^R3(I{txjW-mD5}Z?^)h;4-JiY1my80KE|s1k)TYvE0IeJnmnlZADob;7X4LDuiVB10_$u^=M;re<ma*7$u(Dq$&Znv`8^0DG{($JJO|l^j0qD#F}O!*H0#Ah#DFMAQtSfPg~H5zF501WXEb?$2z712g`4x#eQxl(0@OWuKHmLS0b06lZ*K!J|zWOy30B3ZZT6@HLL_^z7+*(!6>Oc=tSx=-N(2mK?ST@ugG0$`$rk4#FyiFZN#auoz$q%4bFIyfX@2DWknkSIq`T_Uo^u|zh*>5H+WTbusb0mcsdGHMrgFE%8i+bJHl0_k%qz(|M3GN;<Ua~)1jxg+3`>5O1nWrx~xM;x_n3os;)cq2xx)c9gv2dAc14@AvGRa7z<b|bR0vX2Y1&G2~Db|gqW%fpOs%*eiEForq~Mr=U6cq$?l$4N@XNgy;Q=L*bk*p4l>LXfq+`kfJ}dfZr{gNUK*fco0xi`-4yd2C|!wc#5SB`nvTY$AzN7_J~qG+xVE80GXN`xrP=>b`gXlWP?w!*;1^=38@muWM{y)i=J~hHw@SsI_2R2Z@=sI2X+_fz8I#KcX4CF}aB8dPp$GON=T5+OHihC%Ib1Rpmuz37>X0(GUr{Tqc%T)|==hn}Wx^XlJN@Mvh{d#bf3Cskv;Lw1otHRPiuaDp0S1AVsGK5S*b=5OEd=70A&~nuScrON4-x_m$__eH{&ZNQ6?ot%%;r%-KOideuZT^%ry|ErISGL5wR972O5MhWyazs-M%OlhaFsqwV8ZBU`flaN!;>He^wA6d+`Q~Uwp$YX^e5uwG7$nZ8CQzgJzaRt|9^5Z*_3HH<`X~iApI|777%LHp^B>|n7l+H;XH_6pAz1)9|T|B{Gz`UnavXmfEp^v^d@nUbtag#1X3jU2{IHezs-x~kJK2lP0Vjd1{)}M`f|X26)9;cj+hToH6X_!G6pi}3I}wdEH*$?l0&q9O`2(k8~m1^Q%6a85{Q#Spll(Tq>0=v08h2cLsc%<VPqCGtxAj!`j3!@7dxZ??;`Dkjd_6#P@Sdw(%BV&;oFg@RDb^0M{)9`p*Qo!`Arv&9l=HWvR<DsimMy8<ZZVXY-l!y9@HQGwV}R*P$?V*Dku}Lx)#uDB2NjHLH=n-yl~Ws{?~}^pO@jxBRbr$ZF=bfS<>OEtC@lQB5DW8ezs<*iHVwaTM)wQuAN2EXoi&Ar>rar<CP0FF!1lpNb3N55TUX$=5S5Y2NP}u{~bck&RGv;IBSLx!`nTGg)_E55b%L)v2~YxT(BHFs%pf3wOss-B$rNkh;JW(xFet8>EvW;dEv)8!=fXTWM*sCfi0RKRbcM;8|PiUC%YGRC6`u40BUrJAT2Sz@N4fIpjtEgKCnDrXK)@x4d;;v#pxI{ORP+4Y>GS#;{q^0g3KHX_dwkTd5fDBoz$NaQScR-QP);E;AB%6LQ(yOjR?85HSn^v%r0Imaq7l11zBZztk^NP$sok#NOGMc5VH!(JM40iz#Ol{O6{9A-~d)glG8CJlnTFk#u{@w89o$CA#n-kfzUCL1KVF95dtj0vLXH@Yk(p(T2ErYH1%~YsB8o5!r~02SC!9(YQjb%A9i~epZO~S#-xz&?roHu757`JXYfX%DX!2Av{brSmwsbpvhT<I)e14WaCGnX+?+93+Mb_;MX5+1a0rw`W4o#{G%N~F6C4sTSf+zUY~9R=0B!?ivgO%D7Nh43NKhB?RUJWZsfDtIL|#-zqG4Rpw<D03eN>8V2W>n9f)TBQyYDJgag5$CIi!iH65w1_>QM@Pz#;(@=;G84L@}N!7RDeB4A<AH_kvak%lu7xVeq!HPvWU{?PXZ^i@Xq?Wo%miTvqx4W-`O(As9M<PGx~~<i^aC8MSH#pWCU+U@Vjx!_0$eV$--57Oep+W(2xw$v!zSOPn^qzzPe66bjg>g#IJ?H@DD-zhK`Yrv0+{uIu{hS_S;}8NnTq-Mv$$^p><qLJ@`;DG*!&-vhY=^#c<7)C*@6xFamU3eYY9<HZpNa?mUw|3~9dCjmH8r`oU^<-FfZ_f1Wc=<q-=6^f^gjT&*%`7Di|?Oc_BV&7uQoUR$KQ6-!5n{z=LDU{B8s6ER0Jg7R~6(S@;8K$JaBkz-D_ILgy2@e<&ED`KD&OQ|N?oc2$m51FxK;R0&b-Lcmg-t*d&%#Jc0b!9!!A@jBDn}Udz?3=|%K*zyyWn@WOeXIaj#E*ct6+^`6^z*ho)`j8NUS=cP`nePqNjoCI1V`B0r8pz0B1L~2JpO}?0XK=gNU_zadAOeP!<nUP;ftBPklf=kFA~vrzZS>oPsbgAnHO2ez|Nb92HF4D`t{ZDr}3XA=9YIq^^5Bc{DOEMipM?D*dd*)o~<8ir#CDq=_Yp{lF;b5kl$GQE+frMZf{HZgy0wRGkVpUsPZztQl_sdd;wBDP`~{iM+!q@xVK3>!FTDZ>dTOPBqo)ycEUjSl;S9wXSHkv>2GBur>hzuA8Ya1?=!r8&+_r%ao&1IL!8!#S&H1R80}qs-E3_BpVdv;81XYC?+YYT8bR)9JmKq!(DM}9;#|8-bclbg@SshMCdg_jnFa=s7C?J0u2(#?4!_~Lw|RkK=EwqW+dX#+v9@AhyG9U^U2-_N%;Fx=cYf%LQfc5bPb(SfB3Q`oPhX0C!@>w4$ha)+p~N(q~Sk8_UK*(Vp<aKnOu-Qow{Bs8|Gx&5Q)s5^ksDUGtPbAFbm_a(O!@nKpOWLn`7)SzHYL;o!9m!*d_1cM;LP%iE*t48zJwbJlXQ(cMF?)AfDtMcpw-Xcmu8v4sew;;)G1ed=UbHkOlAeAP_hojBIT2O>V~E{5P@Y#DWj~OMd)s2`dOp8QnvKc!ch24ew-)?UDNP7$I#u_swpf%{vm2lBV#RKlW)$yENsLkv*`8$cd05;%m&Ytc_=50w+XveA-eXe?IIuq4O!HKcBN<OMl(|By`!a+g*DD$-n|(jFI1r{r=u-_z*UXljmBVwEYkex<i8go<|MWlgmNGID-dhX)K;1*+rO<<LN>sJ3E}i8Ih8R<V8q7_st*ABhht9)TmZi@*@J0*l!4&4LZw)&BfW^gAPInr@!T%w)v6+z0KAxg3*7thOk2ETd5U=hXnMm|06Cxw)abi-rkHQkU|Lmxi_gpUW*R;X#aYV?|(o*5fj3tbr&O%Zur;OMu*dNGyhsOsP|5dTHPFiZu$c*MN8v?X(~ulP3?L8hEI*4rU%ljYGZ9Q3}2uPUJvCo7)G}+CGw+uwhd!jGV(e5dzN%UK$-4z%19@$9h?Uz^{$cWc1TF56X(Fd@FLyt4NfHz^6|-kPqF|P7$DB!(>GhbdvLnw+UbV}KGY=1SSWA)-t0(Sd-@LgoUJ32u0>ep3!oDg5<GU(DWlVm({(}>-~rXBh7*vZJAaPT=lgH=$N!OXteB4u!gdtkSjPw51uy`^f}_C!k_u?QjNOvDoY3)ezR!*fK1d~e4J8Z_2j5%A#!otYp!PYVY}>F+x6trrKgRGu7{5J>LMnHcO7L!E{1_>G$b-Ot5>8$Te-GU^^STM)b4X$QOnSB~EF7gAE!O?(N2b<=51D#g3Yqeo><=5BlW@l9{tllnp71poDP-sb#{~|4Jh|do3#n^TbW#OVkMfaJFoo?WDn2)5!P8`5Sos+b6y4+B<Ed=u=$tM{q~xJji5MF~B9mWS%j3HLu1{l_V;)FjO>foLF{?4uR2{>Oaorxh=U9wW6w4W-)8~E7B&=wYQJVA7e@5kmw0U8>X8S8Cb+O?TDT}b80`j-!^PRF8c0Yy&O8-HBXZYw~#lojtK@t+{{fy9thGyy%GM&#J?Vr%Z^PKGqMNQCjy{K#I{;hrP{BgN@X}K{jg%L^r+e^H5vLkJn(`nrECE@0SEbh8n)8^M5;UDpkh)78PY=^xYh*K(&k&iTF-E<3DEaJ)e4?=&><$QkW{QEUY+lueI;xXv;zL}9I;d>19(Kj~>3*7)e&IrUYKqL%PLK<N|k2F5yNq*Bwxk>O|AmM-rbdHA8Mf&<7JB5-bm9e|udq2q@|L3#$aLx#S;gk&J!*!Abh3ncy2ub_`KAGSJ`4P5^FH#tL$&MH&nIk6&3wGC7F6+(jnFK#)Y=PoO9z3A$?a76b!iUj$C0M_^bA&1w{pJkR&l%2m5z_QEO5-A*#5P<XDlf1m<293+E*v2JjN?e?&`D^6YoJc!r0*-2<{UEz{uY9#fn69IbCIo!ix)Ryp2&icR>M?@<wEWm&d#}Vx;bSpyKnIL>-hwH;_Fo@?e&w)>)gH%8lZjgS=uDj6*~MA0z<o=)7JB>pF)ZVEl06XnOObcP0F;i6Odg0K;3HG`Ar`l9u_j5k(tOI-}B4x>`W#h($6W4NM~s2s>G*rhb|%hJ@=zT;tQ}fgK=R~8(;`a9%$H!iHS#YCLv*|5Gd8V8Fp`k&XM9MZf8<KnQBj19Zx1Go}GL0VBJg*CXUacb0^UacSY$VjoGoGvnKPGn>(OGYLkVVozQmYgWNBEFz`kDND&%Sj`cpqZ#LW0$gVWi`{;pp9fX#-Y#L`ran3nd+l(p<jEe}mJgRnk9%PzlE$5O!8W=ozUQ4kHg`wDF7*wTU9EUfJjXqU2X;<|KyveANkRBTKTqvO0fe98k5fK~?2X@cBh$q`^Ep@$M`%@jB5&&qn9>g3yj^n)cWTVgO*d+88`Ar-gr#iJpkW2wS43QU!5K0-kp{M)?N*!HUuj+swcp#DOm?wzf&Cs7lrO9YrC5?&#>!xQNjt3W(38lc+^F<WxCq7a}g)(;1IU4z76&&izfDG#LF1w}=%wBznfDkdO)V(Iepuc@Q;1N8JCe|>_))2H7n+FJwYEz^6s91$?_#YY#J8uX=vu3@Gtm6Y#iw5GIU`vIak--}Xn@|^U_<}DOFUZZe-aZ=_2;I9y<cnHe)LM}hYv=?ue!n**O$Ar5t13wIEDb-_fe~dIMZwV+7)-I$$^e7GM8Uzb=<{STODAPN?dlrB2-@hVNUVoUJO10axOK<!0OR6u?6zwUb5diJ$`*wy6n0T1jD0SRf{DUcRaNn8pr@8=Ag5Mqpr#;4IbJcZs`a(4VeU)w06j}^0X<_p#ZIxF{g|i{%yt{=-z)Y`!~UNd@fQ~tzrkPe*X5Yoh@Q2)?DCj^Ah^cIdcbSaC{Wl<<xI68EEhZRg&t@hiu57$9zKq&Y;`bdrFLZ#j0y#XV+scajKRueo{95?f{Tf#3Z{X!YBV+)%oLEeez@q+#KBv)y5HIvi)ND?t62}L846ZwtrZF~8cgkiv7IUngA6-%rHh;AUdhnrNqJDf8b$#`aX^}fY9DG8i&0%!!J*cvQn@r&YjxVx*)hLMZic|`=(Ue>CZSdZ2g@d4JUk=|V_4!~jD<NiygN}#P0#XP&mD~e<y;>(&)K(jmK_I$x-J;T@NAF-5p{%N6LmQp%y=A&#$m2rIdE@Ht+lEu?uTo*HI{WPxu`~{W~C*|(+-^b0aq;r2;gE%7=ehzg#j1moJyN21C_S_g0u%N*?g)M*9sw&En*4|%oLDJg;_F~^Ho$}FcSuYy_ad6?!9;Z7iDY7&P==aEyw#pzc;&`Ll#~`+AD6o{2z1(!#jNVq@+--G7Rx{2<?_oc7yv<=aip2#;05Az4lbLQvrQ9ww}n7J;n|jjPWC#&70EaFx~OHnPc)kaR}Sr-`F%kyRG<MY|;6<H)YHq?CXDjaK8881U{ED9Kr@8Y*M;5<AcRHkMsZ!BrE`7_@<kGsQ4<yLuZXpYXA=f5(6L&vH6Rw12Eu#38BIp78Qf>?d(qC136n5w(9@_-ZW4p9^T_0aWD9B_!<FfZR<rNquOwAQA+(_!C=RggAE8ES7EaSW~U8^4aXzdfMDj;(Ae0hs<lkR0IsTm*;otPZH*Gn=lXdjM`y>iM)0RzoZp8njHJkM{H0bQ`0=hZ6=qdcg;}e4(I<7v>!&*ASEyMtey7$|HM2pmHT0UV`*esk<RsgLTwMfF#>=u}gO6JawqWew_hx_ULLTRgk?~r{L6J$X7l}y~1=CDNsaKxIxyD{>sd7AVs0`5`O|U%<r9R3kIMv}Cjs>13*f`E(MMcGw;aoZ!2(?x?N8LZ;jMyUQrpZappip2xrq@x1v)y{7w9?}^E+NFT_Nlxw&E2N$#?w0HPfYoIt*O_WiX#!~v89+Hj5Y*>16{LbPWSzI&moU7-gsM_qimi-6c7;ArA-e-1f)?pB9?|Dpt|16A9B8)jxd-E1!AEEMaiLYAYd5|bHLcy1l~A!a90Q?zJrY~1XKt0!rc=%oHyoNtz6aYT8p)qx;EHGj20Fa6SA=Ig@Krp5T-6(fZ)13F~J%H!nSL+aQT}hwAm@!Llut2L~I@j7A}^Iqoc44>u${!n2h?k`I?3X!utuO=WK1mtOM3qj<7-0syZ56HQ3pzf_SRtGMO$I>`=$`vzf0}c6!normmNQ<6c4nca<LKsU3aq1zY%y@j}pm!!CA&v(Ap)@8`^Zt|ONmHyydo^+z;5QFm)mogVG!lKX2+a@c(5y(Xje=pt{%>^_^XUI?XF1(;Au)Zu;|Xc~VziyTf}C!uxkB52tI$)2&Jdnh@K-6W?lC1Zl6vj>W8#TmhtY<D5MZo3}#<^x*B)k9o(s0fa;^kD|Q+5Y`lbkXR%2H%sY_hN2tsR_OIaX$8!(ZU%mlh2+NO+c}o4YuotJyb{nipLsZiVz_Rr8=?o<1Ot!bv{q46lJehl+pL|enpqv2-l@T@O!k5$}!>W^Vr9NRUC>x?_sy8c6}{5DvnAwY+U%M6~2sVTHez1xXW@FDMH1O@e~zzMDa)-P#z;LoM|HyK)$e91XbrLt>j>@Ub_&gaBg;#+1I4yD7{9trKt5ltD+`jMpYClL+!3-#a|hQC=|w->X0dt+hjBfW@5%vii5#mFpR4zHfT4L#!)>?EQwX=qF#Fihu0j!^@hP*<uqF#wwG3G6#;217KDbgybHlB4-_LJAXh8K!;8VXIv5NF<7hB@N0SD%L2R*6P;yji1b@+m<O{nnJxtDK)|FWg7Z=|czNL*b3!{u4*uM6Nz2<vxvD>J`cR4=WfS?1TFaRJPl8NNua5x-|6Fm|?ltIYU%Fjfo!D=`x#dM5is4>U@BLX5Y002M$+F~QVStnpgRdzyqa9;76+q?2pbvy=!=m(36vs=Of3P{mY!?dLdABY<oQR^BJ;i^ZNWI%-FL%+sgJ|MzrdPX5|V9Mc)yV$K^QT~gFn~cxxh5{9<Cb)1Ca#vi>lrw8wdObvYTs~RKQa=to@5Q9yCQ!96@_k4vIL8&EVDg~8GFR!vi?`6mn4DMV4JTDLfog$3vt^jUTy3T2XWo9y;OJ6Re_C*JlQ|RUDv3NxR^e5;NFn~68AhCvj1lA7sjQtTYe{>%Cy*1omz>^2NYFS``e69hPBh!J1@kwE#M7t64|xzOsxSQaZF^@P0=DaJfoDuB@v|Y}=_=r`n4U{OVF3=W&kYLi8N&qWi0FsB#kvFVLV0jx4~%T74!%5FjDpBgQL4}G9(<a_z+?hQD7Zq4*5ovlk?5-{%zk@d5v!tXe5S;Hcx~-RYxYt{KAVf0R7|KM$~#a<m-ilM<Oob!AdlU!x(zrbeZ*NnYNHb;oogbY%AfOoPJua6U}7XE;@bW^N;AH7l4#=upq|V(Pfrfnir9q)fx&|s3OLma?=YSLYjFFI-wU(#vbCflb$AQ+CORTZEmRy~LNNzR^XR&+8V#mk`c^04yVPm`P6lhy{Ef<<BtES>&BFAVc4`#NrjLn&@Ao9Dskr;3xl!~l3THxhjZT^ig%}e_Jm^QV#)_y=n=S8UBeHkTp=hcp9Ibbt#m%(%7r;Kz6?H_ul!vY*gM5ewW6BvILCuIvVCdQv;=;B1cagE9(6x=$#0%m7(#+0UlT<(VJgNl*<wMWf_%AQbBq0YL7Don%BN!ulQbE1nSeiIZ?M_bXZwK=x8QKtTjrpn2gWtjeP&5xXX^OU?#-5B)J`xOw(Eyj;Q`+i%2MmZB^TBK(5yW~P6^-VM+ol>%OXx0+Q4AX7bg))7Q-_eVL&D@&!lYTLJa#b(o@KzYjD^Tn!0>8PuC8)v#FgzTKcPRpWSRvx2FEkS<nm?G-jim!JsxA0rdGp}q0V_dhl`akVoa(=G4fxgI_E||_)%i6yiu#|7bne(9;^wM-$wo@U@#E@W{Ikz2#rKj)psW-MK96C2@hAP?yTRkakkOkP^#{BWt^{lqF5(;S}eHD?!g_Bj{~Z$qZw}GKnZpjyr$wvCVt|M8ML+wMQ@hn&pUDUFeqqO#Z~ELR58;N?34D6uu-}EwXnwX!0OFTP+5=Q(;OA0Xi=YZWNv3|{?@$dcen=14;$wqtL?a9IrrvB!>r~;k^51xjh)7V)2Vb^Sj6*Q*s^UN=`**{NXUN93_wZgQcdt?ieUmyTNurt?Ta`lj0W=6(_GE@Z|VtIX%1#x+ew>9m7yw%^gqgn8aBvHpg;*1o=n>YE-05u9|u!`DG+2GYcBWc;dU$s8;Rn)IIaw`L5)5_(!&-6!jM2btGb^38~>}I7u&m16b3C3nPc#p7j~9o+SIi2e`Gd9(w!20cF;JjoT<}t!se{1k_g%3`2_dNBlL;5AW?)XQDF;L1`s`+>|tc?9{~P~=9ZG_pppp@!60T8IA|TQJ#<`=*AQ3Yw0rQ~2cP|PJ+^^x@JaWAwi2^fv`QSe3$0dYYi5hB)N^S`TXfw$_Js1+OII5)3Qy|UJEdXgdP%f6?@F_Q2idOQw=mX=Z(~9X8i1)j_5~N}V+kLmg1(&VgtwdYO0&tVn(Qk)d3QOV2X~mh-iO}A?6lXhu=>EXbAXd+=qP>1N4O5HOKi5}1Fp7Tf(519OkeJo^HB$AQj&NzcWuA9Wzq!Su(fXY>vn_%1W2$=`mu=O6ZXIX2#F6wp!{7sMhohW1ljgClLm&5un1DdVVc`S$2d2LhC=z{sJuf&&ME~x9B&8b1cX}eH^9C@6f;pB8689roCrc&^i2R3d>}5UgNP7-k<#6EKybVAL$8@=Hj~o;mS;?02yp0h%hK_0>RffhY2=-QISWvRH0e09qABgM&Y%J2X$D&()@!Zwy$u`IBBD>ao5@<?F$Z)<OhbJr;UJpk{z*k7Hz3}<mStM{5B23~fx4)Gw*TUEyQr2cI_Rz_V1(Gno*)3VGk<xjA+y5?ABRjH1$a#n{*eAV#E$l@()V|-A*F3KvdNWJqu8B6po_k~Q(7WU>VHteGKt3CH1LvvU-j?|VT)mRL@Mp+6G`83h_-cg@dg@4;7e|z4JNaiEpI}0QY8jy*>)|GBA;QB;)#V9IQ+bFql{NOY3_=r42c>RT!B3>!yLLXsvCvB#o+y$c-kr3el2Fai4DjkPkH*RNX_%QOtcaeyQ(O<N~%>9w>IPTbZKElz!5)KlEX~B3NWkrFba7#UZv%F<v4d+^Fr+f02zp!nINgLTTjMc<-{w*q84-^9ME^fZny%Z&(x1%iw>z{TykksBX05$1q2K@4YP4U_TnmtdXh?-uEP6rcl}KPDP6sf9gFFA8KkL$bo<4fJu&zz`7O{qMi}RD;oqdxba@HVXYej)KNgRsC+_yj-9ozd4K918Ao=>SS!Ym-xswrbyLR;gm~3eiNFRhaLMv_}<)s<osJy@-Se0LjAn-AM(q}wtlMjJ5zpfzD4N0?NhE~8TVk{o9ic<)4yt(aZ)8N|0cj0|w{rWl3(tPjHr;vK&4ajNp9*{X+B<3s7-!UNBKkO}ugY>qNoj-z~m7kWcV>(rhGL-=7zqUD~3GKUa*B7Uo1gGt%m3;#xIlpNM|7(FS5bcL>u04yRraw#08+XhOb$I{RMd6u4(v2&HiI!nwCxg`qS7SVO@4RQnWvEt9FWhAX5#}B5w`jz+<1?~+a&$R|_;r7e9n)+znp+m7|1zy(sq@p=Lt~h1jnHNpZBCKT`|5itvRag~ESVJAXnM)$@d?aH(DVu(w^X_$$*jJqg=~tr%3Vn9Z1%lr$}0cvN=Af*pU9(WW&0TF@~s?6t4|%Bl-I=n#ZaBK0+w3k7t#mhx3F7J$GL95#T*&pw-Of^D9FIsEUDlQ+XfmEHuSrpGnTAP@_Zaf&^ERUsb~kH7!fGiH#lyw1AC#ZfLNlFOd@?vFj-4mpbP-FdEt=iN)RkGBO-ZOiKe|+%tS|)@H|F+;ZOyL<z)|7+1RZq!Y7LY$@(bi_mX6sMuTtm_Ktz?O-3p^)lh51zN*r=kUgwuM+m=Nr~ySZv0TZcs1ot&NKuI_=}ep#DD_jPUM`ytpNr#AeMQrF@9sy|B({mRLNpdv<@sksR0m4TNRt3iRofm#pPuszE}C?>1CFN95dx&__cf}GPtaNimA*cX1+q$y*dT0Pl@lF>yQo0vkd>!+6$?-{rrA87fpmSj3gwa57R9(7JDH^l?P-BLuf+GuXtgh_&#h!&f%a-+&d8<$UeMfu2#*2|1T%-|kV7h9>jhY5NQV%6c_J7xbRogMwG4Y(sMiA0Y>E_hD;2AZNE3@p@7w1K=gUVT)5|S<ra)7IKA1^VR=qBnLUoSZ5+bVG)Oexgp+$5*f)2iU#<YRPyp2yE#2RvH`GM~i)4BT;FC;)1UM9GXN39mjmer&vm{GF?u687sAJxkN`heYjA8;HSK`qqL+K_%PPg_5@dJ@sGoSLl1CF)rex^xu%8Lb1n%7L9TY5;}9;i(8$444BP*~>e~R^+&Up6!92M7*Huk)Y00#BuK#0#Q@+=ke@lsKUgu;jbc6?Wn14(<64ob^T$$iy>r`iyr_`MW$<CID4&YEr#%Pd-(E5?Q-213B&7G8bsnB<IUU(rQReAS*7dA;U<WAdZMX>x_UWQ0(8d?>}aQzl*%DU9Ju6CAqofXc|<2|1HytNRo0XARas*o6P>BIUt56I#!252i^+GveMjx}K8?{!)?Y|JK(NfLh!}Wi)NAtkh;BQ-#I32`ciK|^RrW61N0BhCr_1!H*Lv#W(@P@uKzZd5P%Rwb&nrcT2yfCrS9~f*90X+-$$jNF)Q?>V;hJ&;jD%DQKXcu~0?sPpHVHgmGe`9lhr`<ug{9*~9<}FIB`3|4>h=@b6+#h$@gvQX%nbox@0CvFJBM|6&$FTgEw93>f~}~VQ(mS&-ER<il~xg!zz6FnEbe%GkaM8K^j|j=_v^PiTnXth6amAh0O-JL0uWpxPxC()+&t!HPif_8c=q^6lWLF3{5gU`Y8V-@SdE^!LnFk51p94(OvhrCvpX-p?A-J_U>=e2@ir_r<z+iWsZAKjSJArm`N4y3@{;zDhh<$WM>G%>a~Qa&DLev@QRHI97l*l%L_YzCohyZ-G+#n5(1<Q%Lj#RaJ_1OWR$;{^TK_^CshyLrT{oZd&gU$aOim~uhe=hT(ZCSv{wD>-xu4FsbcRtaREH45kK+@hThFKNEF}*2J&p6k)wR`26OiF)=}po;84ho~&z{X*o_Nsc1(6)BwGnQ1<p%tc->1f1A;Cl>RD33=b`C)gPW>&)32ioMT3iS&K|9Bsol7MTKLV8y&zk$kob`2l^(3>+!ODIUq@+$*T)ihi7WG!y^{^^QWSLo0Y5}QUTB?(v^c1<R8;zb6R2GZndJasEO^DKRP4<bB?k!a4<6<Gks)i@`{g+m$=$oc;)L+A!Z22dA?zzWqTCn?e`g8S}&od6VT&jbD*+LtKII`mC78YruTd!-?gTx$J_M=EB`d<CtD}bWd41|Cu|4*F>V1vt_x9W!izZ0yqNEDyv75QDd7;e~}L!f1VS+=*`LLKbaUbcXmrHB1a6rcC}0ll&b)VmIDTp#?z)%@)^jPCoxBHr6$CxJ18Vt@D9eiuf_baLN+JGr(g@Q_R%YA&Ss*zXOG=H9SI*(Vt`H&@2rmXxdNH#ZBg8;5Zs2Eg@JICet?A+ZHYST?I|Z;38I1zCTq60NFxdS9TsLskG%;Ni)?Lm)$qsR;CKqxL~3b>vd~=mdRGDgbYDfd|xUJN??xlU?2gNz7XioHOHa3x@2bop2Al>SS+EkKYnp$CXIwIYsR^((omjB>_a(T+in~wgH<BO#VS}%z@_8i6&UkUA=yka7>6lVYDs|Lzp{S(h}j0Vg}Q7BcAq%uw`G5ZEm-Jgw>RZINkTHYM!p#sx~1`UWO|cmdo%oZOB2*0*m_StZm|oi0pN;WI}=E$M35UKIUABJmC2Id^9qd`OU}3df*GB%>eO%loJwqMb|LIAs5Yz3Rx1LAE5W}IJ;*K+BqUb%=#m1E^;A2<`+#7DOmYj%E|C^8q(D(wy#12r@U7BZx<Y^$I3nF9MV9;Fnu(`$`jE`+29|MRs9-M6y4pE-t=fJ0lT_s{I48t_`WfR3F2+rW6QEUUk-DH*C~pTqPK<p3W$7hIOj`}1vigLJH`VF8$FEwd+CdgyYLQgV6ityRCjp#v1(PQ3BLoPozG`qOKrCd)^&yWxz@s4h4`sM3d_B&Kno}4-e>S_(pM?;(%$m2AMfynYM>OUPe*Bil>oV29000WStl*)nXkMpf9ZqU@^ipU87GF8Y={6PlPIg+Hr29bh`Bt;RFeq59i-C)OrS?2T<lP1=`0D)h#7j60YQ6vL#<TN@B=x;aa5GLM%<_Pj$lfK<xB;#*#hbtJ%~f*m_I!Ln>)SA;7cY=Ub#}O4d`Zzit>mg@rDf{Xx@Yx0LdK`9+#jy5kpY{AYwa41fggw#XeL;rw{$FUK<x(lasJLIyGDj;o`LfRDMvlC&4#H;D52M+*TBOir_GuaDh{ks_(cmS6)9jWbwKIK}Vk})|3$IgrQmO-q<uy1z`Le%}rJCG&i>XH#vhTN+$$5f4%EjhVq_HE}Xs#Fu`wA?h$N<Mmthay#8;msOw~+9IDBKH<x4ux81kXarpwBh*Wjz@>^kORApwMoK809;C&FGb+n911NJBDC&25^f0P(2?x-PQPgF0^%GTbA(<Jkn9t}hjrQo6hSs~_F7_#5(lD?Hjix8u%#(~G-$q?51;W>6ZfpA<a>x8;yP^T3n_JxikX#*4)j3#h1XtNVXMA#`&>k8C1!EwqB`pd}Ef7cq-w1P7B_w{^-<r&Z`PmmXNYk^)?F|apa+k(_ku98{lS9x0GnkPF+Rakbucx$w(rqsKwTAV9tz6*!beNsC%7Vuxb2L-Pj@<bpo4D-Zx9McfrZb~wTO~d}ioX)v5c+uZ^b%OELVTZwjglgLEamdb_NkdsGTJHX3oQTVm_<V~vC8=eW_1RJ)3UZ(?5*Fcb(pA8I9D0kKSj%aqBt3801CM2h0_xTHdYL6*I+QGgj05+VgEqpAT2nwJM`7vDnJ!^Npz<j7iy#e<-tX~}VRAhbKE_VCYuzt-!IowwF}NU(lN_Qn|3k?}3I;y__lzw<pvCJ3vsLmghnop|%LmIa>z$)QjqJ)k1I9!y-yUcgwK&M=<)2!dPK61l?6+V_<>wi%A&YOETv8yc*f}yWoEf#ZqKmuD1_y^oGhmyLBMnrkfWR*5;ht%KwbM<T6?jQGpPV6(;=Un{zz|xiugIpp1QgSG^YDOuyYbv(N)hE*O!tg{=m9*Yo@v5Kj#lndCjdB#>590f!i{;Wy%Ne)WmH4j(}ML_+ye!#RyRrrm)#Wsk;5En^xtRw9@Ew->Po>Vz{l^+6G{T#&nzHvU^l`wN5W{Tq^>m-0xxyu@N{0Z27p?%qE3`~pJFKh6>X+rX)#%gcJ&fB*1NCD*Rm>}oSY)lh1U3Hg6)jp^a4>Td7tc5L9nTEplq3RRmw3L6bp%+AN;bO<|Ri9Kn@30Xpa+0J-pnnVR=~}!d$OcdxWc?&*Az?LBvew7N<@6YYV2lJ+*dvOfj{N^HltQFLoakbQ`)IU$NL2Vxxukkf_EoZukP$behJUfd=SsA{M7@j6gJvyD!b4)<w4-$+x;p_*g4D6^RqlkKlxT9c#KD16fd?W`)6+gw9mZY_mx}t)rS0cuk5X3f%<**{i2Am3Ky|m`l{29gz%VVtN=Nlb*(1p+GOoSFV2cJ*j=Rq+!<C`b4Birgg@6quSG4AV7XyqO6vX7;RAE=+|8srS3{~zQx995AOBOcYfK#%?*>aCQan_VINX~IjnD}3$DULi4rDu(oT3yNuw+r-d$EA=16af!@@6ZUPDV2rYIX2Fe_J1!rC^uHWEw3kSGajR_0!XHZUoX6Sl1gdHP~7ZtbAA1SF1X7*6QikNwJuC=9JvB8Nw4r9@7?M?@>(h3y=Zhnnn}EOuHYNdgWx@3sM4LDc~q4pzslj`wiu<~h+24OJGCVp|!O?nDhp@G-<=;EHY$<gmP{-69V-8PU$OIkk4e8xAp%lo_-3jf6SBrK>xD4RO3SY!!tBip$zLF{vKF^Uv|=jWWAC;J2up<YcZ#bXhH}<lLl73AvZ;Uy39y(ds`hMA27j%^RJV7M2u6X8gr$n?;JlII4LRzP+S1@h*x}z+AD;`&Hb<yO}UKehh~{RKiWg=#_c&w#B(yqDmb=Bjk7gBz{<51rky*!kU6JQ3q}%6;l=m#1!vnCW^c2*MWrQHhf&9GcWou@5RTkcKnnQ3#!)*u^AQ(l^Ok+09A&seLB^8KR`>mYe+jPwx*%(-Nugn&>*t@WBgWr*<Ykv?h4Ne%vM+lJZjPQz&TRQFHfZ!PU^jsllrfoUvgh>n6S)8;CD?J#fwh(ToR$Y2}G@J-wURH5il<7q=Ja4L+C^n=9;Db2?(w%EEg}=a~~&V;(M)XQ(d;4S|V&E%*=ZFlwm$y0UQ=Dy9GY;JdpIG3#r-<_2c<m805#|5@KZ@L(B}78Wl_;x}$>Kj*aKLFT#XaJ8VVG37Csij5?Kejl(u1`I}CNxr>hFrG+d8^wI;rcDS>xiQtG(0$fLyxj-^Vre`c&zQ2S!zVgFFsAf}aCdK6rwhPi}C3o{{j-SI@hL>H;#A))d<Mv&ug}gj0A8u~s6KSB`%Z&-8cPyA#4HYDJ?v*paj?9NoPIa@(0U|F3!2v`}d1Xag_=;QABx^?L<GVf*?;Rf@&W+4o%+?kAL>+Pb18l<wODA7+<y^E5^F^~@VW{g9&EN_r^PEqywifE#B~^v~QY+|ciC{e4ppt|OFfXe?xb*_Fx6*EcpaD34p_P^0M$`qcm}X_IDs$Km0L%_YdMC{GDpDMN25F<*pY)`3tJtKlu)PPU2|)t_Up3K5k0K^Y6cDEi1D*Xp@M93-V@yZ2UidP0E>fithNpFR-sH!udC_v=#0}zvYP^fDSO{kauXM~$3ncIMyOqcfL?VEXlp5tSJ3d50qFN)}kblzD1|gYYm_zRNLK!NAt*}aUmIC9|jTM<ZNj!(^Prwx`pb(@3F%{b?<jiX?c#q0VYrd)J;e_#`bw{lQNG}sE&YvcOGhg@qm$_dyLuQw{-6;_rJ>7zU?;?pgHZFZHt&27C=Y|hl#)Z~cO$8^03k+f>{$`Kj-H!vfHMTA-h0SI!6522_+SdBUu7wk)RJ*cloZTV#ha`D&;-wPAkE)6{p`TW<&ID}fi`9U`TAh%88_ma`CZhzzh+c{g%+_0Dzvy%dNf}k;6Al+`U4emw4dXNEXW-4Xk{$o&tuO8d=mIA~+Ww}VkuZhapN<~tP53{kWGtnW9a32kQBE)kH(3sXqg5*2fB^Xsd{})^_uELsN%kpZ0GVRY7SoxM26;{#k1z!oeT%7Cb~uEDAjh2@;iB3-FvyI8+dII|5PNS^hx47G-ZaN;c0>>y8>+c0<FBPQaW>zhy02xY(!gP?0w8<bk9{vNV3xnJVM`gI+?gq_hX{<>-r^7@N>pPG70Xx|?gq0!%2Ge=59LG9nag{Spm+z9#v9Ymtfah3PATO$G@C@`(=AE-=U2*b1i~bi1i*eDAvXH%;NOYd>CK*ED_2a_^rQhtY%aenu!o122ltFn?wiaULG+2TShaJ$%(k2&W+(>j{v8T4QF#adTwwjkLJXxZcgw<uI7=3EvsKN}Rze*Uho{w11_8YBmMLq<fJqwj%e{~b1)cvU{TIfSb1a%-qBUGER&2_>gSE(H;SL(PxJeHjfJ~39kAM200B}kAP@1WTx*2m5?gU-A6#pNNRS%O#Hraz}=2VhyfQ9F2XkmpOsY;l*>$Y41u?eC`mb@%7)~<n2K+)Gyi;kiVH`l1YVqqk2bq6swEAOP_(RZAja&|EpoZ2n>TE4DD@>mg&-gCRz22?3;0;#{Ab#J}mn!hGMv7T>#jvxk~<%F_rrZl@tf3f)Oo`*<Hjy>(xOYtcPCSrLAT7671%?G({N<<5sUT`}1=c_5HQjbAdQO97C1l58Dd3U4X8I!-`J6xJjeysWhqGVISyPJdWF%mf|z^B+<d;;YSRFSTzts;7B!kR7SLU<hUt#d3G=!@MTVPhz0t&fBT%>lvZV7Um(hun;{5OxS&6U_j&Y}NeHT1~p<IMJ`j>H%y=4w^z$+`fp6@E=OEDxLRTaKP2t`$_$fp<u<!Os=di!GkevZ8Q@770F6$?oqc-H>4>xmBlsD8X#sKuT!(t0E@k_(=KGt#4%Bx1MgKbiI>uOzsm@Fk@P11%&C{(xB0pO%HpmeNT#J!X;D-#Ijm+-1{gW}Av_xWSnXI9IseXmN4fOQ)JA+fdl-PrxM@}zvqpcot4~-%hEZP;x(?er*N(dTvPsn(rc1;~uf<cO2@HKP+pYmrOdc=+mh^(RrXoyhO-!!x)3=Pn;W>Dz6==8$aicX_-^Ypf$!)<+D58`J#^yDoA<7h<LF~5JOQ*&OWc>%#?JGakFIQ^O1xMFxze1YU1ZLX5K!<gA-HOQ+*a9CqFSYFI0;||9O4myZ-Q$a%Vabm2;f*(a@mvVnT)${{D4VNUs$NX7C!`+1BM*t!pr=MrO-Bw6oiBE022{+92Le8E8cMm|h;a!xg+=McfJ)IDla`IY6aWtQPW(WD3(Nof{0>$|Q5)S@hV?qq7Vu;2ApED`Xp;AXMlk55=e5G)xBP&Apj#d4Ov3G%dNVjX&jm^gcCk^X^U!cuHfYYO+afj&iT0p`utTny1ktIlJ$H1ES~%0?kLoUtU~Y6hT#48+9R}{Q>Gp3c@6SZ*0OlTm#(s(iYLNCosveaHD=lF-+^X|ytbD!><?gLfAIhV{BhBs9NJrd}D5$oFtX_%T*U;@rHLF(vV=bm|s6H1bh&MT7Bp1ItRs6YStSd9$(DeM+OHRCJM$PN=)^klFV<$7&z?s_dq-ng1tJA*6H!mTn>aPv*(jP(*MC7%em^cr6(}SNqF?^~V1hbk83WjZLK!T$s4`)pL3wh)qCgP?}n^x&D-gA2umH1T?rlQhg-}=E}(pal5wb2#%#hOv`$~1Mds>WBvPl{=SQ21KVW(R!azh5e8^bQ%vb~wE%?5!O?k2Pm7M{!pXpx*M3Dg#1nJ<YMz{V~^7NR$pYq9F#L(Gsl0*-J?Vq7F5=6xfzx+9rBFE@ptU-@n{U$*+@Tgr>iTfcyc8p>XqF@$jsijuF5?`x13721-x_+$CP3Bmb<v;o!j#4;^naQV4d1c^h(SBC`1j=jX55mT;=nLws%{+Pf_zLE;*!fHlS5hSf8y$r^QxF@py-=Em|ELO)$<MpDnq4T;IsuJ`jop<E}9JakK?;E@ketH>PX>P7j#S}0Q$q5ceBV+7hO9FRT$xuA#2!zH9B&>CuLY(j6_;yrY7k($J(F)Td_#3)s7pbcnZ_t^2|`o@2=BtcYAS1)<7Qzbvg{vKU5+0-`rEtRq6>r8ZWohB&inVARXAHDM-z;xmuei!Tj%=i)&N?5eiX36T?E33SdnkoSYB<+aXp{GobnWLcd>O5;oWH^zm4sz-U8s^1A%{}%=<f7t;uaMw0ypj5WEFweY;6nJ|j(Z~tbA%@OcNLU!n8^Dz<0DH|5+zXPC8+e5otl_nqSUdP4q|ysgh8X%KLPSB1mMd=LN5Nd*hCmaGLbNF(fG$lik}CI{{m5q*I{R{fGyFvM%%cdxg^(H8EE4CN#M-X#?IKW&4ChNF30+pS-8G$zQmHlc&2Nhc)=eXNTVYK4Q{>fB_mN*ug}5oFq%1|Qv<TfS9?!9X}@4^$Y9QhQ-(878x!9hIa@@lRZuSBo~JD?-xmWi^E0PY5ouc#R%@Txdbd}zBPQA!U%f%aDs4|88K4r9_ho~9t_kvTIITpi@i)Z`YRnGr{|}*4$~1A-WH5X#g4fAmx0K65Pm=}mYWuLeDa7GaVq^26evI|XoiasTAfh6GLQvhq*gER>D{BSil$$*=X4eUI8XAonkdH2WKd7kx#=cE&q4FPoCYKUK$cP{Ug_fOR)e%qXj^!N%t+J*@DZC7dUL3v1n9U4i4YGzuw$-bCOsS<F3cHRW8JE7~lLliVJH<7uO$~zY6<M-KZ&&WvV;U$&6VqJJ-C9f4ICFkjE~t>_Q%^*<rx<=&`H+nYHYxMv$_ZfEFqXKC;%f_M=qy|%M3tN&1ve%YRN#?7<_WOilTEVG;r5=KSLsz+Y)#K{W@UWzYE&#uMoVh$ea4$qnzEMOWGd-TRWzVP@8#K?K>1Gkyy4Eyrh1Lx6?o6sKEaacU0e;&lML&AScN1@)fv-T<#KclZc{m#m%4mpTLD(AlmaZe%rK6bFo?{zO0++5Thlzm%XCETTePepv~rfCg=S065QmCTiX?34|M;SlQt6SmSf&op)j<g>(VslwKR?4$5zge)kH{Xw5I*&_XNU5QMx-rfL6QSXoP%?{uhfC%zz?sw1mHq}C%aJpkT(2r3ePaV!s0_&1uYD1LY~-|(|bpi##X=T9sM^6K4sG?M-?k$GAtnJ1fDo4;&7ibMG&#m=;CugyVys^t-2^7t1!G8HZYZbL>W=VP+=+jX?C*7Ns$t~yWAdRHY(G7JwNXz<w9VR1NI1$#04pYr=`aAE*1td_H!M6>d}RAeB7}d5cF>G6f>9r23OQYy~wqq%#+gS{c%Q*=VHTy@TOGcg>qJiTRg;2tql~c2{y5!B_?jzLfS#om-TeBj<!sbW^kV8*;`N#)F@r~f?sA{ilm|`@X>T%XtiNzVMDH0{*gy?HmsFjk1@A(F64B3#}u{0B&F%h;jTbV??sfWtNiz-PO-Z@yPca3Xaeo8`Pr06cA#l@nD~ZPrC4wyw_)kW+_b}JDLV{tLM79A>@ZYtR9h{(u)`M*gWfIY224!zMy7$tq!e|oje+AA1$tXZwhmO5U|z2{s{$4$w_<|?08THKi|&TB^u4-4-bKb7#1?T;XytfO&wn?*d1;rBcRYBX_Yl&Gsbe~#WGLk870^sD4&{8f_zB;_E8EwA1qM=zbRZdRi~K`Izzx=Y=z9}0Au8ZQLq2n+W{z1GwsO8A*8?T{k13|<pz~4=6!x2Eso2nEUC~3~U2Z6dqJ;qvKgwPfGHRbBjC?gkA%lvyRBzf1V~=RZlCVd64d8hd18_$`@Wk!yp?=k5uOHp>%MIt&f*wOcUhO4Cd%!ywc^iUHb6F<u=Z!@`b&dEWzP;?^ArQ(?C;{P!$I_+F3bWBcnGIBsqDqCw`36PN3qyerY7lS^xxfP{P@>RJAXjk`u_#d<Cs65E(+RHph6u_3LoY<n%!R*y0dQ0RGr|_2bR860QIKARw%nks1bWhrK)_Ndn)i<D!TCYy10;Zqx(I`UDFpm?Bx+J!+vb54S|t0Hg<d5HmKJr^(9}5$bfUm0cA8eN<@dq<C}>;6*YJdhnBY^#dhf#cYP@#n8zJ3`HzQR+R#h|U{kOdd<%))nse?^zYq!yqOR7t2S8AvwtbaMNq--oR0(~Ud(WL%KRDdk@XeS>gXcJYLYS(g{*ub>Z3}u3*mXzMoIAU83IuqLtH`eJ;J2>2IX=j6*1B-}cII>6w?mtlY)qQfUq*PmIUZyhVw2!P!9HDUoCyhyNcRXjPQ6mR_*_i4uwGr$3m#+d+7u4=3XuNlzSFiXcB2DxSOeX#N@7Y3x4~O@Ag>82{Tm5o2I8=mL*n2O}=3cXCxCv|wUBXsqn1GKb7+m@7N>o!*2qhkeWWwM!k%G5e<2wRKn-a1nG&)fxJ^o^oeMeuRT}6pB6iQu@tk|BrDQrpP^OJ#cfF$RxWpx`XweSqq9z~s(2oAFe%2y>v{vku_e3+)P_Cn{hPLkW39iYXNQN8sUs12jI9=2*`8?quzb*3VwF<y0dOF^YSfL%Gb)^i@i5pG3I_I<?lU8DAOcbgH9GIs`#u)fQHV9c%Qw`=qSR;<_S|BHmHBz?Ulhl}=WR<L~@1IWCPn_Qx|iThcWp$S&79kr+F5rXu__!5X^pds+5FT6s@U}iuKl%?*h#*Q2|9~xmnOo?=(ghTN4n})jZBh5KQZkSMhnCQETf<yT1Wab8mr^eosfMt$vB&?7vi;w<sS$V*KHpDJp2cW<-c%1OO_umbe@s5>QkSmDvAYq^!K?3oU3j0KRLYOG2-2j!EXFF=H?JP<zY@y9IC#p$*2*%i4h`C&!NMTBHk-b4#$Np$fBS!g$o0@Jq2nAd`B`iJqJtO)$kBJXRzYY5#98fU?vg08!NObFO$ss?!b1$r?Xa$Ssw@wpOs<ji&QQjD&mpP*{5kEZp_tly99KnzN6c7oZqi&3;4Wj3APAg@fHW#gtbzw+%3fYW>O=#1ul!u7)#Q?ksi-gW6_o1j;we(E=)pbJa$#tjUCO+dTfiBe1y^<Rga%OqrpP41K?x3HP{+f~~{#7Elpq?7E*zh882IMxM=+0GMfON>Hy~3T-yb#J%Zw4wZf}{&tMxhdPAJ02WB755%4B`^vvpA1z{#Nx}mi8lyGp6zl*0P*!!KGeiB%W}>TOXVEE$C4U`6uWT>kyqU|Erv3fK86vR_>g_Of9V|amv4a=tu!0fE-selTp4*-Es~3mA>Oa1EN-wgitdYuo2}k`pC!_Qp?HuhM~fZ9;ni+LzA$wvfd7ykAqKiGMs-R%TJy(?KyIVfyNhR8Qq-VRys#)GV-j!t$fmQC@obTtyLO>`$~OMj9_>a@+Cz>q=;T`RtB*clU>RTxg0JjWcEEQ<~`UlgOo}G?FHbyo<A5HV>{X-Y+Kq&4g+KL-s`~JT<`K<x?-3F$s#Z6u(8c^iFA8uVIR&xdU|kRrefo->CK&aona4RSo7d}a=d5IXi4R4W`RV^jB_drlXqpn8wmMcnXTZ9GX%PRySt=GO@t;Bt7TTz{(5g7mY;fq2{m5)JfB1$B8>9N<Mx&xA+npa`hB%oc%8re!2<AUuVX-)J6(Ci8$S8)EyLq3Ar9zDX3Ok0WL`#uy8s2Jt`e(h#u|>|`GS<AOtE6~H}x#5ja@be;lJ%rQ7f-Qkz*V6WTrD)E&sLfwY{x3>}3DVALn?VsnWUOx1^c<Z2=8++6bJ@fKj~miab(09$CU3KS^fy8`nIB>Wk*DRSM{NEgN~_x&qeG90T?e*)r%!{quKD(WJqKBY2lV3KI>E?}dkW8CoHGg_jXoVDg-dqj$+2VH}r+bNcop0TYaO@yCSx0e)+AsIqMU0mCqM-lu8of1N8sPqDr{d?%Q%fE8-Q(U*0mkVnoJHiHd%QO*<Cu!g@s90p9LxtQL0J(Rjc4_L$Hq&Z0wJ32<gIt!}b#@V(eV^NqIL%Srzj}=|;;)3K5f1g_Ww$_Z4t3S3<4AyFF+JXocIb8lvSexWOq8!RJAi2Fc^c+UZO7J-Q?HJVp_%RrtIo-Rtry5A{MRBX0GjH&5+zAD{mzW@n)D+U~Zrvxz27GjKp2t5BNp-*=cGpdJ5(u70=Q`Mi?6R76>aYEOkTaTWIb26iVuB=!XJKwj`6^A!LBHgeV}v~J?x+)^{d&Mg7;I9P2uPaAk#or<Q#)qN0q(QrGw1_BG}%|8AaL(PreaVtKKlVtIif-*+aKa;f%d$7UFpepP>VbjRAQz#bVV(58wb!(e5Q7;O_vb$<A;crR=IECEs!=S<G~umhdc;2#l+-$XbSl(y|zL203#&Z$Vj}EJW2yjw|yCKu`P_Ej-0JYLOvS#5!AF^6B$*mOW_~mcn<@t`vcE@rO(N!qOCCQ1EZEcsNzZ05JltKV_nh=Kq1tW)b*i`-{96*Z=xoSX&dyQ!TtbKpCD5HM5IVnuu=!nLj}+fs_hSIw{M-}UX>!K5a;dOT3Ez*q_q!97WM7G=X(>fzCCk4S0i4j84Xe}>HIs(aHitU#gr~4TOJ$9vOQz?3|=~ivoUD-z=V;KkNqSC=d{M)BgntCL?zYm>Gqo!1ZX-5@@fT<BQ=nIzaXYLRw`cY;}`8K?$g?G-#0kch=O8xxw`FGgT@ycIQ=ZpEs6|yN{G|xo@e*SB#;JNqXcH!?@GdMS_)g4-Dyv^?LQk)6g}yQ7}=Mm85BFjL64hGDT^{!$>^#M{TfD%nQ+PUEPK7{wm~|Jh=yTPGvUmZBNBaTaA}p?-&-lP;xQO^IyEFRGYH99?546Z>`Ry)`!|p8i&R1)HF5ZxMQq1#rO_6+RHY1IKP6>^grl*<Ceuk|S{{ui652fC!uu8%&vH+5MI=buGggP8NbSR4v%SO=U>cXiT88^_`ED<NpwFh3(zmDAlW7SZB_4?rPHg#(P2pf9=vzb*xKtn=zKdmA_Q}^=)gzJ%L~cSW8!hgLG7f5|hZxr~&+P3txh8fk^l_7iFQ0k2Q4IyE7ZF$y1aDMxQ!1VScR?MKA!p>DRCj#Ak}!DCYlHO_15`l5!|W(=0WK^)PSsPqWb?z|6S<jBYKv+bEna`?0DY<QTAN}AoAIA?FI4%)vyhNnk~H>$6AH&1%Ah^dG%jv}HDzg-+5I-NAaY>xdaekEP^Xp^mO5z0;zw_H&O|;)u;u}Sxt9#wo$&XwJ|k%9(G=s@=URR<YSK*pE<cC>TOTxVZ_yO0eth)$6xp<>{&gSUj<zT}rX6@nZ(u&U$mYGjj~r^|L2H^<&an@#x}t2H6{x)}oep8)n1~)ed5OEALA&ZhRrS<eI0oIF9`py|{`g;r#=Q+Rap+ysDgt?djof=#6jaB)fnRYo^{PxiLs59}5_fps;{>Cw=?lHX;O$+NE+!{e4x<P&S4$j(h#O#uvpu?Hw!sP-z9Jey)>|8zv+#<9@%3EZ*G%-@>EHV6D1B*Qi3O-CkZfYG;)M@`H5liflHVPI(;W2|x$o176k36ql){>#qqf6P(>@AF8f(PE@Ya{(-+mpHGD@ysLJKSpR^(K7g@?Y9OMQV*tkKgvWNNj&HCA$2AjO7x!V}oz@f7E=WV3eiR{`2NbrA?>F)G=^Iz`RgC`Vd+sDu2{b=?@j;AxfG_C|Qq8-c<kV8(v?%E6RHw@vP@HPo_$S}=AN87n%R?lG_}uIQYaC0^t!k!IsU^vvmzdALwRuGT9RivFy~o6NW9<|+Ii2A7qG>WKNI^+iUve|6@Hy*?xPml(9hL|bCTo`xw96-s$SwSN!e{Ptn9YoMfPQY|CKZY`9s@DX(`w)8>+^?L`V=U(<$ob@NmZqOeGOQ{(&JqirWBEqik1iKqgL?@WTA_=d0QpT<Ty|xSq<K9z2bq2C#BC2k8tT6-f%X#a4WERv543;i<&{k_ErY#j>NMP<bs}niLpQtDLaC;S=))cvXA@%zUeU55|Kn|lMRs~!4Q#>T-p!*fYz8$0O&?zb?wIgL!*Psth;nwnUxl!|5Ro8un_LqXl@dAetMQz?6R{%i%*i-v0`VvB0y*ACO5UoBGx5!yB!(fTJ6YlZ=sSnLZ$@5V-rT1vm`DkmjFHRe?&gw)i$5y;8@0#{VD_-~3-XEWy-``h?s-8~y+0^7I={Vv}6!!^&$l;w1B3lwqM;6(lR%PDG^nn=8NN;y$NP6(10k#%F*?mFxlhCy_3SH?#V9XTd-9hML+x5y*b-L)rU33`$-J+oXgF%M9^!XLZY!a47A(DnLPZQRYHBR(ntHfS%fF&BO6B!ApTs0|4NH9fuy{O-Uh!PSdMm2%6Ezx?3Dr)}JaXlyaWtZM%$&SF@3Lh^#<Y)6bOO1)lNuaTh;2{8A`~6OC(^ZY`;Tp!Sb)vc<!W9sql;XcZS|f<?$y!t~O8rcxtU;=w?y*6x5q<4R0MI~**ZM4WAjL<PM_N^y4(0g>PU8}I1f^PZI#jZS9<JqtZCLw9vkyzhOn*{jtc3cNc3oY-sKdGesS&`w`r%HN*DT$yX;G>t^9TKnILT)M9)-_a51M10)$CyfOneFOzpLSCMnIH&NV(<um(YCZl1hkVAIi3&rvusiBz|UGV~nGc!Nxgi@L33<0~P5FM+BY+K&$Iq+3gDYPgB-5szBejMp{eij3!AaLZwezxvK}h0A;WO1Rr5d-sv~|Bbu`}$|gx@y%0u&qM`u@1d3-xG??lk46(<0M8QWcG{jL3C~?ey@?R0H1OkX!1Yr>$K!0Dc*b+bj4>KO+%sa!vkbemb5WbWnLS58Q7fWK7dhx&K8XthYQ=1sAGl($g%vsl;3XLZLhG<3!Wn$0IfDl|qpXi{|OZ<|30O@SwIed~LnetB7zyqTnggrTqf(u2~Qr4({?eFr*Eh6d@Ty$b0=T5a;s<nA|LFJ-?L5*&b?RJyPw3FfsOiKSUkyQL?U{FBQGv)-=2^h3{Wv>sT6=zZT5W1JKBl&H%1R%P>{RtjUWaozqUAd;*aMK=?M^Wu+ZdPOf1bsk&Wo<KX*5_P~k#{BCQz0v?st^WOy$!Jwu+-1~0t};R5k)TXX3@R!&u-Qq6E>^nKE}XSuy~6leqj6CZJ1STsSEM;tO39omJDSdI)OLWp%S9PT@fq=c>eGoApj4Lt|Zr(Kk3^2x*<?Hi{l%&!W1^pxqt}2-kMsI;=!9)2aJjs(VF+RvE-hL6=DQZ5Rqna!0MG*vCy69f^pH3T#1c)Lld%4d=cbV>EI8K&g`(Mm|`gMpw?x*8?k)y|NTaAjtLjU{1HK~^+Fh}j8N%lg<boTTEpT=M<J=5yRjDsk^iJLsp5$~OJ~2Gr|@=Zu^j$B^^i=#d!%GiDvjaqIYP>z>Y>lUNYUoD&sA&}thUq$%9wR_Zhd_pKB}jEJ62GQi+=@gor#)DR2CSSo9hYf<0=D`6|4+Z$~wVGIH5W3Hqr&XFcjsWS)kv$doD}7ltjNwo*}P$18Kd}NU4Osf6d%jk!jlC$_k9r@*uQz0_(heafz=yO*{`$7*8XoU!Fz~7fG4`f(1b`Ul5`tsl)b)hu2J1JX4YYBf#Q5is;r#JNX{JkU<0b7E)_PA{5oM?UKAX2V{dbQNj{M38cPI)s8p#xV5bV3_0Mw>2~8rj9`QpV>^F>qO`vk9V7E%k<s&6oXMDSQ;h0^)HCA%C*s|M2+--lbD+>o%ZaN)OZZjPs~3ViB7)4%m?^QyQ!KvtK8nw};Rd2Ay&rAK;-AyT;H}|s*|7<3Qoc?#REHa1@XgYJ2hf9b^1A_qo`M*i_&`2p4|jlM^#G20hostSTz}uDOhOBlnFvkTtc9r8E#P@W%)duU_>4h6h?de(CC>;gd$LjAj9HK%`y!v|9TSLcfOVvJsi7ySy1#Hk!5=4<M{t!3`J8$VQxd)=E^EAU>J_pdYcSDBR^Pzy><=Sk(b+ftK7^}pgpc1Qh&-Vv{ou=i1MYuvi`+mT98-(A{Z*)=^46qOm-+zqMAC$md9maNB6<dqNy4cn37G$nWQ@pdibt!}mPB=5-`<wxDfy_0Wk1l|^r*1PKR&U>i!D&!P{J~iN?Hn4awd<<GDJvYZv{MAL^{KYg_^tvPl(mu&5i@Q^Bn|X`#6NV7Xjw%*ZxeXxf(m>vP7%;Q94Uk5~#;P90S%S;upIRhVh#t@3JLWAv>ML)?RTE7sQL0GkO204jSK=^co^yjIZG=8rwEiy?JOGz>;6#yACL{*UxDEt5gl)Ha@K|hP0)X;v4InjBeg=chfDQjI?N08i$){#WqGrJs7oTSPypo1?rgsQLMhqAl<!DhDn&29#1!}{cgU28qVir#ftiY6;U{;6dj#<fBP;CQKISfCP7)M4_C8p;ShY#Ft7|t$$f(gc%AZdgc3j<Ph*V&f!)Tyr+OrFiA3=Cchpc1F>(F<+fm0kC1Lx2Au5rkIt(0@tw<N#SBJcB8ubFuGqD#J^G}B!z-0JHp0KaF|3FtEFe;+zQ_x(AKb1BL%pg^u0Qf`JlG&u31m=2&U$^<f0%kw{TEx7bklI}sw)~2x&#k(=1@R=z96j*7r;GN~A}wh<Y|O>U6I5Z|&;<x<?LTr*;n(?^w_1yO{E1>dXQS?kES>n1aopaUbiuExvqk1RI`F!e+&2Q-W4Jw|B@G8F*oKOEHOr(35s`$f#pW+${EAfMcJe+)+`aKs`WoytF&Iufz1f^}OW?w!psaBl--g1VHYX4`hK^PFLqPK+uFBjfXK&AY!>rM$Veb$6C5pvJDsD#jfhOJfnS7(toyLYm5K1(w=GF{|1;<zw{c<O|t&mrtV%qIorrFcGDEJq}g%;x?Z~?Nq)80Dwqm*0rb4yZ?dE90oDB#}wBgO?&`Re6tL(^4z@q{3cVmKTbUsgF$+>(;Bwo4Ly>U?Db#5xx8t3~@Ny-kyZWE?X0`z6pTR-r<Q6t$}`e<y8Kid8b+Eu;jao_U@2f-YwwE3k%wza{Cf@L|Zm@o6{PAfId=e4P&iDA0Evam*N{rVS-$o@8tXuu$Js>{dc-;ez$a+M<+svIXIT`W1mTU<;o)M*VuzHPq)YrH6p?xHdmw63I)hd5~<P*qYRfrNSsiNP90;;=WXzO~Q;OO7Si(x-}5^afzH_5Jnlu>Cr%)AWxHwZQC6;%#btnUjDH}8Kx_p%w-oHVd=2U;&6A{RC*W;vel&Ti;yFQF)7R==79XWQ4d!Hr$kc9P#sIN8JO2apC?T$nrIrI=$P+khS)Sz<v?lqZwwObJ&clv$Nif-FggQmD^RqXNrZTlyqswQPf&xa_@aY3*%LnaNlU}7j&1z=S%_P?51w3!t{0B`8R_>5ayAuV@hdN8RNs-8Ql;zdK(E>9;}Hny@}$;arb)n#)`EqovC!a+Q9sW9IjX3S@K;l}G5rMQsQLudIes%4M5zS`kTF%>#N4eg=v@#|f!Hd++1g2M0XSZo>uDPPyJqMW*J^0f%hX3+$BYKhDuL*k%_(G)e0}+nm~6;NGNo`q!9LzQGE`PZhT=2l5)-gwd&>OD?iW>z_bj+yWonGT-GiN}<O-J-PW^Bk8-SY7!bf%$pyaHNSCwFu8U^geUP;F8nd?3%WvS|smCd56(M>rCT}HM!!0~q@8i=SbOPFJj<ML=di0xulKPzpSv!0uOar0_)u;CLZF{Wd-<Q%kd&_~!TWE{A^*}%1g(K!S+yW2b}YZ4nn6)l{7!4?PF;8)*g;4K;gcLP7QQXyu*bN@*Q;s|!qFz1BEEiGidn&55f7qj_+LxpekUcI-fA_J0>L<F?XRGR|ioD`eD8t}SO!0FQn)$;AA+$40&TFa%A;>PyKyVo<ZNRdd-tofb5W`z6L&P=LRBuZYsj5tH&2a3jAJIa9OO(fgn2iu3JfW4~lkc1+nO^DY7Dq!vzo9OeozIKWo2X8Sl?parBy^i$A62DFfxKaxB42FN~D-aXT-xSg%-URXy;W+Q0Sp%5lRX}F^wD`)Aa&DHiJ74+2KB-5toMcgQI`6j{0SUo7*nnf#f#^s1D7ir?Tl6(<eNuk&(n@$~V>z4^ZVirE)H;VKHt-LHWQ!<NkvL@QD3unSLfqevq=X}9LI@J72DUtxoXmGbxPJ{ZH4<rH_d8$lTw(5BR>~IS7tvf{HSiq8(vhFSFsqvgIWy3_*!EYO?OWgv-bPC^KYpx{3`=><V}3JtC1>urmy1fj<#9q7L&+v#QLISS!}2*(Y~(wkrc87*2Tkln*b@=YN$jsDZC6o-tAVF73r8JbfL@W^Mf3esxZf;L*8bTg6l-4`<g<)AC5zx1I|1jL+fSKd%*dxKm84aw=p6*^ONjWZ73}?bhZmujIax3sG!V0r=G70Qd@sZ6r@9RyS{QKfj5k9Mpp+$^?N}Pv<G0wVG2xI%K<OKlsvmXVVvec>=r_uvbhSzUdL*nm%$Po}x-+zPJLQDiIzxtTyaidjXc&?CHo(-YwV-$+>`1O1_5`%_uv2fUgJ~GHsaqQm%@gf3<9$W!rScfhO4fBz#T%%19jAfHLyWL<EhHpkHT<)ZxyI7AAUkeDvx2`K4taGwJ_U-92)faTiw!d;mv2_>|3g&}j?2ZK&>cNLo$o&{7wRUd5i67cc)*;5$j~H`8;oEY^ReT^TA)Mzz;kK_Pp7rr)D3egEzmEryc-0?qab>$b4o9-_A`<|NxmuISE~{vqa%0XobXuiBT=Y)9z1~R#5ap7`ejD&Y}7w!YFg8*Cj&=IIlDP{btgAG5hS?*auW<|H{s4gyM=WTZ`L9954*F{6#?o&gEGTYtc&TxL)G~^MyG-Y6HZPJjqv#<0N_!wdY|p>VUbOQP6a(+KXR&yFW{1!DkK`+q?-H_7zNEU43oJijZ5*_vVQm>azT3+#DewIooS1}3q?jFpEq0n(F+AuWfj2Jy>0QS=@Ce&&|)RuIw5?!h>S*yq8)lP%FTfF#Z2WCj>%^6u;a0A^=De^$l>0_@QhYe*7vwh)BrBeM=Qxb+)t5wZSBJ`v(}2aWF%XW##Q}Y!o`c2R@Xfs;`9gJlPH1#bySF!T;^nRRUcG^$V;15$>t~pCm+J-Ozlb{M%#uE>cYhGqzh`wDSP(%V@La|Z+=?j*Ew6>DjT|B>0qZfiF!&0jKd9wz8;A<vmyvU>uA{s`Uta58>4L}tvZ`URptO9ZW+tF5SajByeIcAD=~P5d=0_1mR!$HiI%eR6hluS3xq^IY*;=-Dg}KbqSufPA%Ny+0Tu%yQOoC>R<N_3j9fMTeUV2N3A8xtsY{9C6@@Y5i}Op3!M6R;3O;o#u`ixe4j#8ty-fh6{)Nvlr%x>XnrDinEwr3&I)+G;^(<3uNx{3773sGKkp>>-@zyyYHyxnf>3$Sd^W}JbpX&VUft#!yi~6SL6Sp;*GM;E5?k3QP{+dPOj%iqJOqUB<k<ug@y+j4hiC7XY-Z%zgz<8tZAJKu3M;Vw|-2in6nd)PT`(BOC^Pb=VlY$$IglMHPVwm$1;O)_@J1zyAU=Gn%2f2X~VlDYTJ7BVXxw;${!nEQqlf(hrCo(yPTK{+;onXLxu9p^pOf2?@V(I8Bk8=(I#~%IeH*$GmEdY1yp8y6*?A*ag@p~CkL@Ng<oDVKEcF<Guqj0H)@cCV@w9@kb17feUaU`yKF=<6*MSisrTd@t++#HnIvyj;CK$O@}dV32$h&`@|o_?+Ung)5t@mbfFPj%b4Sdb)qE1gU1Q%r{K_tW{#P7VmK@&Wisd%)U-N;egpz1TmJaFP7JcATg$Q}$!qS1uF)J!PtfjjB(SRry=h`p<SNn~<3jq4G#91hT8p$FuzR^M@g1RLDn%{A}samt?d+k3ZoB5dyft_x^(77(wkTZzM^I`@2=%3n76evM(~@l$ULFzCDBK<>RZ-dsfPsmdGfTa6VbSV3yo%o&Q~i7q*1LKc;!|HXIRDp~!3ndb$?9iCq4cJxUVK6^f$u8P=M^*-xS^SZDCGhcGl4>sRt4-AdV2`1t2&vH|-jw2JlM5r&KY9!r5NHc4)Z2D_@0t`+1iC^tL_l_kH9o?F7Ab`wap@iNx>wR$2CY@Za{8un{%6PEFMA>?NMHR`G9_j57cv&8sSXyEhgwwH`OBYgCBf7d*PN<yKP4w3-%(5u>DpZ)u8vCK#-2by?+o<l%IZ6!Xt$@nBGjl9@(G%e4;gTsL`80UXC?`|_u5FiNph*LcU))bCeq=hc<?;gZJTe7P}RYiWjOlVbKQ;(BQu1W>5W^8?04lBK`^U9aU4)9`gwa7E|DH?iICY<1xA&JKXtbZ;QjnU()KDVF_Lh${UCT$llZy3%@6z%PLYp>8|7o$sNYV_g*78HJb^*QMwhz^@#7Gd>yF~z(o$IJb1k#W~I2kwSye8mn_UZJ0Gb{rx3ix-@{deA77nELra!SkQGr39>MjGFD!I8Z+cRVbjK9ITg{E5rWBS6Kiw^6kI6N9#;PBT(v6UKK06aeGjnF@Oo(an`p&Wr_R28d|H_wzA>^Q(&mwB~qApIBhT`+8JaeT~66!*=O%@YUkvui-LXZ2v_r5HAcr7W5S2@l6HcZjk|&$QV!1tt31#l<Qodr-Yu-6W<d8Hh#FDT$VO#rdT`*s$U6$WP5(WGq)b@r^%p~Zxyu4le#wn68I3N@z4jvymJ&W;b;cPz_B?b4shTFrr*w*)KNqUKkr|Bz(f@>6fzM1#fHn{J{~^k<?xIS{a+#7I(X@EC5$N&xVA%t&E?2ytXQz_re)u<oY?E0{L^~-BJ1Hv)4-W~Mr8oWjbzzVA>Q8hka;EbLe+<v3i~Dsr!Un*WfI)nMoVZ;n0o{lW*bPNYQU51R@PeKf9T;TtG;ty~H~LryB!8{R$~I2R8O?!iZJ(oHR_TWGM`-07@h}lkiG*rV4)6LAQ#!&k7-ysmc_3b^e3N|b<%>v~jWp9fQck*Y4E!~KYwR)c5*-vphfO)c$zGO$-I<k}1NliXBVLz6xSho-#MPFd-~8z9OSeE)88f1Z+gQS;Dd=wCphcfeWFN-5*TxoNF`V@mKd@92%)-DJckxaEO9o@u$wr6Ysa0`wOB{1S&tNbJcNEGru}KZ!1&K0!0CI498Or*Lvb3y!dnjbeHN6x*7IC&<NJc~;H*upgQvh!&Bl;R>J8yj35aG_;%c3}<82)!u5NNbfL`%WC0)<>h!!{<*NwctU+nyJu7gZqaw(-9<eA#@Fk&c7pbI8bef+#Q6L)S320b+)wRc8S5N&9(=Jc14aZGr<4P23-qE|Fs7_5sl;&6sB-wCSqC23#IIo>Q@(2vVUqY6Z6RogY}3?P8o_1i*KE6Eg=t0K;0G6D!}F3#|z_dS>SNl762iXF|-zcN6Oy)j*Qbh+0pU7*(nO25OYWHk{Wgod`{oZwLy^_=XWhB$UR(GSZsP$xOkx%t><Q;hmczMi)>}iOprb{R~QL2I}9L|J3GWnR#SM(u$lV5dGQT#j7XP?`IIAd2=(zV?}%nlrP8xt=sj36y7P{%2g7IG~_l{!z=U;E=}{3Iq$Np{c{&I7d>HvnBMR+i1GmlYdA$tG>}!R1s)-X18w1!ihBsz$~dQ+L}IFm>c}cmhq{vx!^rkra%XKMsVR@hE03@x%;Z%e*&rmvtw`i)$X7avy!(Tpy4D#F!$S+naV?GLKl`3r8V4q%9z%F`bg8<%b>bw)92}r&c@38kkf|2H0yJQ0bK_wEW%Nmk7Crf=)D|CT@QW_Uan8TtuN@D=%1Tg>eiuAIQ7CiyLGYM8HXFjIJfD6fN#tJQ{U-zmg?io9R)QndBkW}9H&|9$MHK!-7g)|M7jH`u3qXZPhWIi=bi)ggJ&OcAPXqYhI}SBuPn`j31}T>1DM`{!b&M9A^o{(j`ZYnjY@kj^!03}R^9alE1dE^a&<w(!0<0(ZX{wNLIw&{`LE0hnxKNtRM@_PP(jLQ}B<64t9gkKKJQDfo${YY1sXxlF$d|iHO5sLZ<^4*rYy=buA=K)7YjkbnJIADtF<?p5%L~~g;G(T4dBg(PeTH#TBi|77pMdVc0gqQgT$4|LM^Y!IIec(D83|9%v<1G8qmK-_gW%?dQc8|eKyeYRu2dBo$+6pzE8EUV@$g~e_oMBCR*P&&mj&mcDHi81(=7~P9Fa;ZzE2)<H#am*tc@=`R#`|rwX$`$4$N3V$mImph3kJf&qfBI{i(Bn%QLV+q}7FizTX2Hso>9SKcCO1eL4#<F6)NX#{%Cs8m&AFuLTv!<k&FYM?6V$IY_q9dqVf;+$-9b_TxPMwzRp&+ah!~l)ahuMt>${Q!T`jirrT31)e_XAkhvGv#z%@LgJ}*Nw@B`NIAmG=J14>g7`J+{|%75PeBP2)<sg)4RTc?5sX#A+u37a%>D$GVyRf%Ys|1k<+5O%)kmt!q+1A;mJWH!R)}dN48&#lOxhrT&(WMQfu*~MJeR8T5uFf9JB(3vLvP)7r{*jnR}2qq1jeg%+{kF;IhHny2CM!WXv&a<OS>H&6Q8co+`O*V;JmV$Ch#fei_Q~;iq|R7J06RmLN`L_6pWtuggJ7ET=hloD@%6SbSOUbk7~YS-w#d_sRspzq8Hso<?a&}<EkDmne^K}<cJjt@+8zf;wVnSoG%82<18oMaTZVYL>f3XRVr=p??IqRR^_^teH+>i^QnIK#TQIvn^NX}7WZjKxG5Kvhw097$Ll31ExX!So`Jf}UPPL6c?}#fxJflL+KO1qew8+hj&T6PN8+m_8&tSBDVI;G564o{{&@B(dH67cOp+RbGQQ0;RclG@TlEl>pxzBjNky0Ou+V`Dj88Rlfj=g<o*EPHM6^JKLjEq;;=E9mBZ+O*b6;2fFw<=tMLyP>I0D7Fh#V53{$2$@pedx1;_L_*5K$_$o29S?ae!5*cy{7=a3zKk6^V!0mawM(hs=Z-lP~Zbz)WPMoY#Q!dABN)&ne;X1R8l9mPO7<Jl)Mz8jY6r=v64*Z20peD;1;+F=(t4r~O*?jp`7SW7A#*eupnSv$%;hMOj$lG0DMJ*5;4{kSv2HU#&OA>m3r8@{yf@t+Eq--Xj$Cml5U<74_ILFLeV){~#MYS+eq|@VQ&P`b|I6IQHrVHQLjtcGbFBKCSQwuPY=xn<Yi5RZtJz&ayHX75bk%4!DdiuA+&1&D0}o@4#t_MJC6xa{gb7j*L7_JYz3<l>c?aFi?|kK^Xw4LkLwhPU-VJYe);IH0WvbKK(D=pa>~rWfag-f4zkICGLY@#wc;e4+;tU=Mbr(y^#mBd&lA2z1F3bBlG2PdBh$EJ<EUhH@!||VBKG27XHzUKM-xO3uchJQC~r^`^~oMN30@tL@r_n4Z0({zkTzA6}hQUu0z6&LXZcD3hqdwivhOu2K>CtNLmAuw((tHnNvJ%krdV-Mk+cXqwl|nzIj{smpChNlr-2%!K5E$=jOTx1Sz|G(2fbOI6j>cFkwf@ABHF~m^el_Tt%Y^GcG$wfC6`!@7{#0U~6&yK?7oVD2maPfvVsGO?e@S>-q{g<D9l5@^%v!BLhPQJBA8G!OB1+^@@g>+!hBkI;$k&?r|KThPWXYjbiy`QFD`#aE}!z=l&5Q);};8;G4p56l1Z0$!d9q;2aof(!!uw&`g*#a{LNv6jiOPIp?Ls(v(DF$+6h9e!Y4gY2~X5=#>;5R5RJNnkAZV;kLq41Gr|U)L{qZm?M59-DwmhS=A5kgsH9cb_K_bW`#6e!DrMv&7LGQ9%tF5bwGerA=UBDI@K;w=oNZs^bLHAq+ws;n&Rovxb_ZvX*j!nY$7a-V~HqNA3$^uzOzdP&`Y=N6YPhJTGVYuA7u1iXi`_;fyvqPY&kRngpE&n>wrT+&lQ;g{1iPW)@JulJYfuX>TTStxlbpx+`zwLtoJ0GVUm3etqw27h6--`2a2DYT;(bfie;S*;8ICNynFmNQUg6d*%L6Qex9NuKHRO6{>`bPDLm6hqkw6^uN7|GU=+Gxmexz03f9D)vc1cbUx|eE2i#8VI7-OC^H*njAjpH8mGM;*0KMo|<u4I_c6Q{Vf3UmE10fIm-9Aeh#9HB!45pKit0k6J`6wK&2FbN@2QQAYH`L8=y<17!NMUxNzX35ljt!bM{yA~!ldF7qaJdjK=wShB!rmLC0x7hFk<g1yZoNAsmBu;G1Wbyk#8yC*9~Q@Y3?dK5KEAfIut<6O`@jF9VpZ{t_bb2!uFo<IgOuUgz)xa$-uC1VEQ(`Me5f}xZ-4UzLPKw_9fK(3tNErCEyYUnKbQabYgHGfn86fwYu?N0Km|oFsh41l8)_+Tf8K+FTq)y{drBff_e0d%98#o_hMiYEOaB0Xkf0Ooj4+KrC1Z;uC~slw|FrH*CGXF(b#u9+=S{Z2E|GyiAu`+h^nV-BY<!x^N-C&8!13;KM&DoLG<@JaC-wKuF(oUhZ|0YYb}3%8?L%JeP7_t;E$YVa8qJ#_d-^a$)*b%b6Fbc@mskn;GU6Iw<}j60;ER32fww?Ccr}5mtq(*>>O}dJl7;&0vPtE46oU=GIWZ$HH_Qmj7^Y7k@vN>`HvoSK!GLsN@j-mVL!t29dk#3U=zkP_SSojFE>GhVq+VR?(+Om+2%J#Mg}GT;5U@c2>Xu0(t4N-Oc;(UQk$JDFLEsWQvN6FOZ#pBFRXSVBSmzvW(u4Ws0|lyUD@}IJ4y_>$`z-J3`KeVm=NsN~_5LKw3TEgDXGVSs&sk2*oX#_bp@`|>OQZCk0bcx^U#Myh3_V&EvlgtEAy@%vTVU>@ddhS2W2dhMMmhvz8alq_!*kqU<KNfE911;43`YTw$&mync-JZ+CU92Wc#TJq#_ene2s^6P6y-3o@f~7-_hUADnb-vbAo}~T_=H;Rt4XJs0DD7vPAj|ps>ia6-xg*p3i~NoZb<Wn^Fm(h!A%1KP+>_+f9jbAujS-ElI%HZzVj$UILAQc#RHW8=Zglo6$U|xI2nKx@!^Gt60<9u$spiPW+Ei`Heh_zHOrobc3>r#RZ@ESAHXMXGbUf{$$b2)ZH&2X0F`bvCrXbTI+i?(tjKwz%8T!vV0)e?o0mtHoVu{7u_G(2&%ZtN2Ge>a+yR|toVw~GI_eFS)AswJhMeaJJ_NKKC?PMOZwVU?{G#HtG&Z`Ogxtf6A4T&JG@dTDj7J?#)aA4<7;Bq~V^Z#1KJ?-gt`-#QSr?90s&32m<dYkJKp2{`Q~zbdWbaQ6WC!MGVK0R(rJx9eBaAqaTs>fSl6d*#io^^^={f*yS6cn*p}Ub@k3oGdBbzW~M!<qF(*nXh2ZRmz*vw5yTLF%I+CSuSGHmh#T9y2O=`ZpDN9aa6Ed{h*JhbikZLqw0AIc650VU0xTX6C{$Q~0Fkm(AV>Q?Sfcs>v=>&#}u52v2jV1Bu2izzWH$-d0}COG)H52PNz17OKoL5n(zU$G=?7Kl;acZBNPhUUk6wmz(<|60Ie&!KA*Zk38;_Aahsi5K`VC^+?NA7b6XA2l<#OF%}8s-l^uBT=<8NIyF~AfM@C^gPVY8(DW9uZFmCH~aZo{gxRF^?(hea6pU^o*O%lJ!>!buKnt(u?8NCt2pO7H|n9tFq5E`7h!{X3FK{1LFe`0xwiz^D?<maGeEMsnN|Hi0!-zQXB#Mf_b|YyL6cbyu&*45-qUzrf!Fiwt^trAc9)E<vf8rf)$2IfB+FmlZLBLEowvRgPzSJCi14z^qx<m}$VZQ+zxhm+EkH-5yCWGV90x18Dh%0G2!<>X=2o=^Pz-jxVC58pE_r}2KrnaJ124Wj)L$IHaB%Y|v!y7Oqf&EEjZkvos4<6ytZg@~LFAGx+aQ{}`EG~P^KL&K&(%5~M9~}>nvQk-kwMG3`XKvV$^{i5k5V57&v0M~tDf=fy=JZP%5f8fyCH3j`BZ0Y&1VS8x%`LW&>y$3t7#k`Y`%@55oWm95Ii>R7u_XevmU#XI<GE9u?e3L4J%x2vkt~%Z8C24nNmF7tp(@0Pc)k20Rs>hZI2rJslzI`fj308fk7~ki8~e*^Tj=VQ6*|F7MqINX5ZMWgOJAjOLy*NBN?jM@$b3<g=O+RJ4E^0j79SY32GC(0#A`uze~s<ll`Y+&DXTtV@_Qe#*Guj&>lQxI~_qazO_%`)jAd#2b3Zq1$sPo@nY=A#?r<uj6HY~Jg>oMss*EX#@#$Bg@HHu1Dv3~(zEdvmb{y#y70zk7)WU#``g~^0SL@|;2e(7K(qAhn+J0w*1<i4s*6-{%0?V@ZS)6-vfEEzm?mvZo_$NwVChA0B!2Re6tlDtoNN#5A((*^YKb~SwyKO>tmF5Ono}3rVHY#hzJthGl?z^nc3-eB^S9rUj`#-9tr|V?zup*!9U3N@Rey&45EWI|+wHrfPXIxgXe)K9n0T}YVny^ptBt{>!J2w+FdBu>@HadXYmFf~Eve|B|GAsC!1^1&wnXVwk{P;%KgSP5yf-u<6SjF-Zl*74d%NZsN#xW0AYHhKaN?(Q#|w16wJeXw#HbjjYl$GP<wVfHCuRj3p7h;8V(Wz<?01B-2vMM)^_p30`*m78AOu+^L}R|XPnr{R+#O(v(T>+@jJ2JV)7#9J;S~7Mw78CO^rSP;0gd3cn)?c-9_(qiA)_ZC(T-IOPJH60ES@DKYqXoK{;9@stDmaP;5;c*H(ez<z{{wrEeO&M(&g*a7c|hsg(?6Bf)qsyClYOXt-bs*7k5V^HQ=B;0pIggnByI&TIq2<c(RH?7i$>a`Y9t?@4G`lNL~kG49!vPr=BDD6nkh6vKGOK#}@YjwnsnPVgcGVJ4BNnB!xAblf>R3l|@#EIA+tO1gq6Im-wf+)xvsq9zFo^77CmonmbWwrz6P{vbJy#4wfMoN@O)xw;FMMj9#!$x5|6NS_N3FLxWd7tv9A!TQxLM{wJ&%&+6$vMr|D)f@~mb+P7SPvnEI!7otEvkrk4@)xy|tE_+T{f<IWha*}uNLvS)>5TGv!&eVaik(P%Xb3cWD(>@n6$r%EpkK|wX1#|ndpfI0EajWR|J{X2*c%H6+G0$>RNvQ)}>h3+p!0U(AgzM6|CI{%FN~q(^CLCmEWj5D9^ij_-diV+{VNcDwp7s23i0jDxaaN<)r3v<J39pQ4eM&|s*flZhsCcu%Tm#A(^S=j!+FFtDaV65Ix`(O8vcaDe(+npSL)p*;W%8kce?f2?bG=+BMik7ntSwv3f<`Olsg(3m9kz#@Hl^7&cEut?E#+$}-c@F9(UcEcS(WSMuZG&4DeL7T&uI%ka6XrD(iA>sThNM)JTT*<U1GA^uz`Tm$g6yS+Z)nr6%j7)5vo3Gq|jyzR1}3i!b4pbTpAqn4*<*z{W);wCI*6&(k$vL%5WU52cc|#grY{d(dS5Du^{o<T--KxKbgG*!OcqPRf*z}Ss#Kv^$p~Mwp+7j9#p&Bhurc5ZY=;|Kp)Kbzz?B$)?TX8L}|KTFg}2#)ZtLsN6SF4S=D8#oHc(w1lJc1{vP+R6thc=f>8k`Sh!h%i+7=78;?M^KsD(et1_Z0K`r)-vcD>;)>+ogWzi1b%prZC+f36oy*tuBw{K_Ejvr<Y3HHvlPSgJRt}P7<*KolFa~9J@4m9LXAhd3rAz4QS{l#Y0Qj>HY#5V?(E%ys`@4|1;UMLi_HVAPDjpmuvlMl*WMmx=my1B{J%0rnA`1Mw{F?_G-k4GJTIpf9Uix-8>dxZtp$Nf9=(Bi=Bi&NnXiP_BR#BL;ahQ!0jUje=9|JCnI?88d%{9cB~pT9FcyPt=Ji$8~+icrjC{Kc${8nkVphs0Xog}#8agNu9a=nH-b^^I?8dyI1F_9-Gjg}%rEKpm137#^zmFsD$!BJ5#KL3N-Q)%AnoWDnj8G`tU8A7EO11t|#pvc2E}l~u9f(!goG79>fx=&*QE?S9WgoZ40NGia2L3d`|0=S8?<c!VA*dV(%wLME~)ErXJ-mvV=>3dkN~ZQ(aaKb=f_mA}FyL;I@JW(<bzL0jFIen0kD$+hWM|3PtqAOv1%Usnwe65%$GULkZnE|O2`Qe}Rinb=1&5z<%Bgb?=4KF}tps9E0NKh2AR&H<U{38n3bpeKY#u32R%vm{z6U%Z`60=7`F`$AcXk-qvgbO&)@j&)*nT~&2Yr{dI10|@q}`3_%p6B0bv2==~@4A1@F9ZJ9{kP7;_GjJ;m!}C!guOUXwJj<lkLYTB_s5XIM^xf`bRwD`n@@HUzUicOc<oq|#>*DLK&B{0S_yo#<J8(oXp;Z!jGT93vy70K0PD^@y2!>8>4-CZ0#bVs{1I`(2wqm}EtuYYL#5nl*9=M4jGe3l=;gg9Cg=o7%-=T3e;fCLY0^Z!1Ju#@ej&qZ?@oho4yGJqa6;jNc<S-0<q|olj6XkQE$D2lkYFoxqY^P5v#VGwz&Aqpvm|>HwWwbOKTs`VM62i9`p59tG6|WjT^ot+F=}pG~GX<o#7y=sOco{=ru0C%Ps=w{n!Zf~f?++yl2by^|_{G~Ti$pEZ4lUVgAvt4heY0U)t*z*A6vY3jSn@Dkh!e?Lk-4q?sV1i;2jG9yMM_TIrjw_gwOPlgDhe3rmAeM`?tnccP0|btijIKvOR>IqZ{p=RPbzO?4+g&DhxWfNus^_=LP54vIf;i5k1WBZa?_5fX_5Nc`b`0e9do2e$(|7?s9z%O9gEDjpr_fO6nxn6>p%*0%Ku$dH}u+N2XkAYzaa<)l!;Rj?!ZQoq*layKzc1$7?nPS)e51pUE7yj$HLMoikLd%jeG)iAg;WFkc|dI@>t##DQL5pch4)MDgF3x5=>7@m+fZKlZue20x(J$1d(?4u<}Vr4@uV&Rm1A>aA8?1+5I>Wub;m7bIP}oOW%c+I+qWa`^Gv@l;BDf6uP^7fCcQ_t!LpTADaposkb-;S>)1(_H@MHeYJc_?r<elcwkWI`XWq$-0w4)#sPLSSy%42I5kdlt`<YT^@FE(*_xn-gC?Cq9NnB7xcBV;Iz^}Fz8ybOchFIsxlGruh9ky;xkW{m&h~BxOQj*xb@gB8T+sECFz?}GLP+!anFj1sRJVLJtpC1b&D(<;BRJ$${J7$;^mYt2*$X1VlPz?85R@Fj;|SgeUuDWu%mA=9^AjBWc>p2=*eu%NX=%iMP11**OfG!72EszetGFri%Dd&=8gi(lrGQjN`#l*hD2>vB{7$Ed?19cYrvo;>_ztd2ec23Xvx0tj@pV1bPe5nBe-RP6^G$%jsN01Oc%&^MxZPv1xV{E!&BNBIr{rN$ei6IkK~Iln9ttfmPs|8nJ36Y=buUCuIz`&)XL)ddf#6jyq~9-90Jqwf6B%eSA>%ziB!)Kk=5EyTs~Wap&Cb?L6cF7hKIr~rse)l0V-{4dtL$7%Nyk}JQ85v}h!n{%Nr>rKv8PocxBldq+*X>5EOeew3(^H5NGIEIZ85cEBbb$2iHkSOj3prO<APgby&S6Vp+O1n{i_jpk<iO|T@MwY`HYxN(gzq)uw+&ga(=%|Zl)oII2(Ff=;3=DbxWqsF$;b%Qk#N2ol{|wD9EU1%hAgGtKuu%xR&f_R!z{jC!B@03k;%A>Cp{=hxWXFB>|J`o0-h$6}yt>`rs;_n?*Hlcv6Eg(>_Aaz-YptbIjN$(eu`XqFr@?-*v;a+|QW>x@;14E%JOT1<vKD%wI>bCa!uoJ>Hy&gU+7XH1(iT?7SZF-wE&|78P%4I)66bA~(fR@PBT?i;+l(1O!ySk|>#p(tc&w>%%rZx)#2_kc{aSH+psv(u}-p%nvDBg&{Q=v9g(o_K*lBXfanjUADo(m$veP#*AT-9aU`W`FQSYV)nH!lI=}guBM??GUm??#LQWPi(x{kR;BxdiJ9@@)FC6~=O~OCLG=kDDjh#BcElT3eO_igK@A5aq^tFG{uI3Sb=iUIF*>Q0O`Oo*y(TlI8;P{U1eL-^`Q*D|KPFGZc!zn1AGOT&Y$-!7wxlq!v$7L#_Z_Xgm>%~xO<#qro$hk#N_=xvr(2i6wN700Pzi;~j@id|DXdb?qLI;pEbUJCScDbqpuI#EJ*he6&CV-t7*>^patb!(cZqs>mh82s;CX|3kP~vs)Fs)};l3dSN-ZVI^*cOE@#=|@OF6`$lZbMfxOA*x9roc40(+S1fFV8vky8NOj?Op6hvRk1PlF1jiwe;`7Ap51G7%^GiwM~W?0}@J)ykpN4Y=WYE<{aazM)nOTwtLBMHLXkg8Up%>G{!OVo~@SeDMkvbzM3$pjV5>*r-TA+9g>;Fc^2Kc6*KSGPFqEwIZdnNGWB%VtHCU;L5u3OYJ0D%$&YSB&d8E+T=MC!)!3Th<&kMOo8)$075gpXbJA(R5RLpi_P39wIh=qHJnXmrd8mOkFJF*Dm+Ju*=WmMd>Yb_6N+67SUSssH;>DL=9An9)LzwsYic7_tmx{!00mP23_>}Z&>eayKB@p2g7TYoK^hX&jg_GOX@WZJ6I6^s<=YI0Goy%98=n4G4M&&&&3v4Fur;r-EPNo%^eWnQO5v=6zB=^%Ml$cqHH@>z!Kk_(-%(G4^htwnvJXPn!W8a=O5STq#@$0cat*^?pe6#?iv7LRdsvOHJjbn=>J?P_tj)@JN+Mhrgi}pZI!M*2O4T-)l+SE8OsPazI1dK#8Hwd6RRh7M<KAx0J!h-ct_7PapPZ>NYVd7c>qJJc)E&vyRePGgYDGDT!VD91_OZAciV^kb5{pOjWbQ~@uu38ekGrV(S%YczqZPys4MVr0y+MeL1I7~%?`8=KFWy;^Z&4b^I#5kcj~#&Fq)cacrQBzcZ>1;DXyhVeWsy9}{9EnUhFe7f=7kih&TmyA<edFR=Ly7W^oH`B7jP1lTYHraHYPt2e3{3*SXZ~>&29c{7S_9UytkwUS>VTT1!i`D%q<|Tn3s{h1xNuyDU&ljFa(8~eM{#jD@(n<((b^aE6QKN75|QFwdJSL=(3>gr3&+YH03h)XGQi%WfuO9OG8^pnqNV$IsyG*f=7ZXjOY>S3(bqRBij3$m<w$?DY{!jP6F8Y&#6P1$h1YOjP3wMgm;U|R97I?HkBuT+y6gv&Ea~~M1CO4NcRGL{hXh=c&Z9;gEuUsaADq<LSUl$;Z;HaGcCGQ<aDWB=8VP>7kf;l6D4!A#W~F{`DSQ2SKQ13)ZtS(svizc5?Ey(-V=%JRZ}5ly$i9X=4gmq6`zdezYszpg}&SbPRaRkO5HmgAdy$9-HO{O)vq()rDH8`Re}sN<IkA;_5qqg7_5w5<%cX>Gv7<|Ndvjf`Iv=QH=F<sgE?V#Ea>mEq!a|(YPhThWB7k~aLXV$gfF2blcjb&fsDg~7%wHjb4r~{JN=q-M#*WHn=r(yvc4aQJwyFEr~1>YQLesV5@$Ms@(5ysky)fngpsF6^c-rhsXeI_O;As=KlJgtf8w~yht<{lqnr}KgKoCliG*!BY#!45e?l`!@SUdI36EOX+VtSg&%JtC6}+LFe<J8ycXr+zb*O0l*!0PoUHx(#{hGc8UYhg+8dS61`WU)k^mcq7ak5qHGam!YS{fwD6`%&_&EXUh$mi6#HJ=uB6gnxU(Ir?PTX)F+ZniIngk#`A*(JQ^wH5|A>5Hk>;A3b8&}Q$Rc;sg$uD-#W8fNeUU>#7W`iiL1ps_z)5F-d}Xn1@rTm|{HKfWg4rfK;D7lWFX07H=u=myFkFH8lg*4`+r2aDeWFN02_&?K;{eq5if%kxdfZQ`%337Ke0l4BDwbo1jS=pcvb2j~wBE64ru4>QWq9ZEkG#_yOB)j#YhB(aq>XIJa1%6|5&SY9=KzRg>`v^rQ*lF}5--cfFUI<lDshGlTijSx>R1nC)P?@|$61(~n_!&)+m8V^qy+*7)T?sde<lo+c5@=s;^lCdq*p_<6J>nwguMT0=yr&AQ$f&6B6jXPWfj91u+cGajjZw9OaS`r()BwEuWB)aMbkX6GMK@ot=h}8E!mIGWp7EANh!h=k;CoSv_MnF3$x@3T+7pR_Xz%Xp)eAzAJZ&dKZII%(!HoR%ZVKVrG(alrAV4ApltKoUt`k~?$BdbnWdT6R4$v0D4IDR2hS<*|Qtk{_Ml^XJMoHdyIJmueE$!bdzmP2kld;*4%UNrnc#ybF3e(7akh)%Kq^8`T+>g7!x`pSFzM@eaL$sY!Yi$7rJ%@uU_cq+i<dr(zqr9boh>&or_wHV<Otf$quBIEUGsOkQ3b3+3Y(;r(C!V;S8srSU{nZrV-nes)~i|RD87UNc!xC7U_9N36_$Fc^s=cNXpbeUYJRlw^dtxx^44hX9h0RHTV%Bt~+)Y`^y^j71RVVo(Wb8N?&6R*>`AfgX@%w{xI_5g>Q4&X3Dl_5~(g2&*1Xc~$}G;l+~Pno96RxcgO^f4P~+Skb#vau<~092r>DK};sarXyy73iU*(X1eN8L@PegC<OhD$(tgECriJsxLS}XCph$ZjxJZc7e8;GiXU*ApXm!&;%9ITAn67B>J8+<hn;DVRV7HD2oDZckV2;4xSoK{OMBHtFdSVL{G$p#pqXj{CXDl7nbRmW{`$B2lv0qzj40rA`|Hte9vVB0Z>Gvp4<MMz&RAj9l2`rFM#2(Aku%R-t-F}fb16!76eC|{u1!;KqG+2Psn>2Nre+!WglT&vvbZ5D>Z@OObc<TH~fH7vy*#=9;v}UM;*}Zqk-n+hjdFmc8=((mDUupPH%b^vlLZgRI&Bn>#2CphHY^b{7r8FJ=I6SI)!_^%5e9~6K3no7Eph18*zR<1m6PStGMy5RPoc)OQ)UO&Mvc<*$*e$n`T<T%8K^P6y2gxY;ol&5Shl?p^1gcN}sA2KeU{1{IkwEs4A5vIZyMtcae047}&IsI}EN%q-pGpJz4V>Pa3>tW*W7fsbNDmM=CAn=d@IQ9|KT`x%-sYdoNdMQI4BZ&GQwMfTUA4TF52Y?9OF6@vG@sml278t4)K59KBhc7Doju`VgjA)sTVqUd|JI>==MRDa4iY_5@HYi!4kkHDvoH`H3O$*$v&7X92qw%Jy~neSMEsDL0(^&eZ~;XSzqcPsw;oOMC<k(OhMEWs?N)&iQyqnyQXF3I)J5J7aKr%NAxnuecW+20lcMu&M_ZitC9jVR$(|bI;zMgf5)sRQ%321{)~8<(hf=3^WI(7I}rzDtO8`E>0oPW@eYDauf%Q&T--sF)}c@TH>!4#gz}no*Ao6hxr!}H4mq1c6&JjkL0HDv~n)*Rc>w|Rcth{6JYluTLE{NY+?I?=5rm-NJ?z|S8^;1!taYr?soZX&ts?a0_Vu$c_<I^kXtvN!p0%E0GB2V<n8Qp%iPzEiPVFn8Hfv0gJX#E0^ukZ2085F9o;U(LLx(>L|0+3<q99EVNoprCB%spCm<!gmwZ(*@!z|V^ha?uzif%t1}L&-kn5a)-FCwujk#bq3nD)PgrEmQ|K-zyY*7_kISgUvvP9CtZR#&XKVFYV%TYC{FVts~`z1mcMT@viP)Hf#y~;{F%LW+2AasGNuv=iJG>W0+eZfu;2kE;r3vlrAxA8f1wTd%7f4SJ>#2CpeJQLW|cZ0(W)Kdqyg(+qv7$lt!;>3zC3G5Arsg3EdcCMBxX%!7el6r;V$l{X<EEN$)sWc<3^ziV>UwJby-<zxH9{u*>ZRQc890#-CEHk_oaFj5dsTLPudY<`KVHe1dhbA(CPl{lYxF@68^dE4RvVl@xK=~p8x-IsP8qO13aOfPYHMTG)9K-KYT#E$?awM11YWLv$M;%VL@}|vOtrp&O`939StcK1`(kR+B>SZy3y-wl<p5f^h(&;0$C#&1l_z>_GWd7Irl*Hz>IK*-TDg&$|RjD_C%2P`s<&l60eu4E@7DuWouGEEzHC^6y>ys-D<R02dg*4~LX0pF37Aa!8mAo%1*;USK%GJX(E8EZkNC#9jk8pu-p+Zuw>99pOF(1KpOoG@psXqBvwma~NJE@#n4svN5$gfYn5kU#B%Lms9nEQA8r!Kc3TUAdNE=c+VVd90|=K{`oh+HcwJ9)P*EprJTmEbch2?vAP>*R30$zHCPDDwiDqNZ1~d|wV#HeNwUSGrA++O03U&Eb!wRa%)uR|Dk=WeoTdN$&WJJNHlHPX81I_1b&R|K7<woH)0Tdzs&ViiqJABNrGb<e8eoWDWVs%{P2O#tOGcvqu)a#02=^Hm2SLepXI~@Csnld34v0;!A7whg@bZ^PARGK=1OuudzZJ*qN3A=~->yI^EaeDinK@O*$+rUtok$5jeEh=H_e0nmdEQT&PNS0x@^h=uooU?f9YEOar81bdIuStW4udL-bVj+sG)#edT0mZ{ld@*(;~jznMZ+oB};64e)u*fZ-Z`3!+`!FQqIXy75tgEE?w&lre82sq?vL9USX+P1Z08Z;FVS3DxFiBw07z=@<#%qNZv1yoiMjlpcmyR&vP0gQk3l495CZDa-_F4CYKqzY*dH04Q!1<|lrqY$t_Q%D}G9DcncpNg&l*pLq#(fJ%cE)Ub~?J{|L)r8dAT*i#)SAW4Gf52jP1zTN-sQ+;^pj$lVzG)dr)9&}$R3=ACp-6UB5ERBR|@+<^*{P+ewfhiRp*VY>=LxiUUm~m&jaLHv5)XtC{Zz!cc!%#9Y5_dS|_p27L`1FJ75q=2P*&05K8ZF6a)5zyTJif~;*^_|mX0}h5|N01}_^<D_!U!uyxuzv+&}H@bVoE|EUh><5uz3Mx0eX5q<5!=sN+Q;l@d0ST`(Saho0fO1zBAn3FhnSS#y(1RIaCOMqZaB_@}~u9EEkm+(+_P8C+fN+bpK%tQ!SYt3J=X}e$5HmcYH}!ooq)tRs424a@V)8;mtGyqAl^q-`T0`5_ZI`fYgZCSR0834JMFwLtugcBuq6n4`-q_wY2abeJ<#JIxpY6Ai8=Jk+%fh3=#4nfUkl3Z)A@d97h7oh)Tc1k&u2M^++}_s2GY5oP4VH2ltzkIZJU<WwlGY^Zujp6JM?EiIs_@ZuSa~v*J)7f_5~aL*arXwDCA6=3SCWiC2~deYA~${2<6owuM&Tii}kN`wB2@tZ#J0)zN`%0VHB>htW+|H9>|$->!Lmn=6Bp;OMOL>JzbbxW<)!Ln!_euhAL{TYi?U_3e69#z&V}V4DWH`1rd@LggEqw=e4spyz?$o}o@0a`m=8(&3NvHX(50b4Vr-Yn4`CZzHjjR1tIKRM`S*+mCJ_o0TNHbFluR`?!4&V-SZ-2|b9&DK>$DD%p}6&!RH?#{*{A#>=c7J|bD!I~C&uSfz`B0@WV=?vO`YY%OzQdt}TQu6ho5Mn;rjHF3mFW9ondx&=%@WHSo<wq|T{Ur?4J(ka+)K0@C(M*&n^l(}EeB)|#KJuAF#f|dTW<Q-too>^kD>J+ru{~R8>@_3U|^CGQ_n(W1KclTElzNUhVJ^5h&8PA0k7cE{<AJmjLmk3c6BZK&bwe2#(dw-aooEM+;fKA2RBrCv_RQkoKp7q}adQSQVqz&{#5dowHSEVAR0E}|$!YQnn#9I^W3Gd<UN;N;IU&bq*foa^LB=OP`U<!;S%LFI2GxUYfcgXQWNFL?qQnS{S!X(UpsqlvnQB$)BUMP$9({MfCvJ4Y<^`x{mtZDMV&LCL;`W8s^-?2Ie^%SmIwX$2?qV_~aQ=c>zDgSDbBCu!ZwM99-e=SXZ2wbZHsq!<~YV?@ojl3Ejff;dTrS5bnDNzmqbFp^lxTeHJK#3SIX^fq#sT)F5#+U@NgW5oeOBR+!o8cgK|3JkCj)zTjpO^N`H9%glo#8TVle4xs2+wpm+<-{dYB8op1{UveQ?GAEUN<~Ecn@rbX|$Dz^FxD1X}L;py!_*dZj|~<HA&%bBE?VyF3|HA(_DxPsUN1&9Dep?cyyVW<>WF;FHf><W}rWLVH204+Z?@iUg5LK7SQ?%Li^6+C~U2XL;$*B&{<?T4>&`<er`02K>2t!`2!A;q7?(4!TWMjrDPrGnXDy6Crz;%WN;?FFZtm>BPJ&w9z~6iQ#D?NFLwN+8bD08V|;M{sJ6w%^3U-7nIT%XiZg`36h}dKj<H$f(^PV|CS*oV3obM8WF@g9;`|f$DVaV3N_`%rW>8cC)f|oWjTZyJ!Ir)BRef^Mq!f)sc(al<hoOOE64t<|U#r$e_GH1&Um%B5I_SUzoeWmm6JRm+(>Tkihl`%<orf=c@X@01H!I&~=}Be`XdUMw6~#&NQFFe6<XDNqu79ck9N6L|YSmjTk8JVC$f0bnzeG>CXU1}tEQY_`KsEBCsn0U7?||A8(MgO6MK29;i@4cRC2jN&)>l%d56fXt2uMnOBmf$ckM)jYSQ03U)BER%bg{A}?5LTjCnW7_?Knm8FYJ21+(1eUo0K~BC&IGl1_8bM%*ql#+iDF+c<8+$xQn%yPJrjLHt~YB<GUnWtI*F7AIBF*X@UFx9DaVAGJ;~?vsbw5W8mhWpy&3?lW&I*9A@EV4T_f+F)&}v5@l0^4=jP#`73*97NoZXqnT_Z)6ij<A1gp@Y`zWk#iyIcz&L^eF7>yU?fd%ZnZfsFkwg`GMH##G^cxK?Ujv^Plktax46=DD^wt5?kp<UvygiKw!jQHF*#lOm5PrYRnlTYl6%DXj3r{P7FJT2{20d@Lx!2hIAK$OcTmiU1R?>N)^Y*)MGUm&tBKEO*HM6h(3eL%9b0^Sm^7q1kyC$W=f{V^s6#G6@4N3#-w_1V~V5RORVD`v2)*=6m9u4mD&$msJQ*iq>ihF@8bY>>{w`uN{fNy&lNvppnWDzdyQF5V2hThWbEPq`5LP~p(T(F9E+MGRN9RKiNFOHcw*ZjEF0xD($V8-<U*HyBFHB5yG#QQ?musvx#pNv$UzI=D|`gJI-y7Lo_t-m+(9p41YJ|Kdy{yn}5ZP?021K|H&G^Gw80nE6dqQK*kB~l5R6xJm)!qak+Vk)go<uPoefHChUo+16tusn?!gXHmL7kTag;8**No`yUzY<ly;EHkaPNJxIkd9WY$tG(Xg$@5&V;oQ-54}05#OC7C&T20*X6fTjH2BJJM*ax2ON;m{V7~U-(m|UzoYGE_+7ahNW`GYO7n=M$vm)1UfqGO`PVBxB}U|hfXCp3pb`suw`B^JrG!mS1X6INl{C%Vkw_g~!{-hpH&`IFRIuJ!0I<U2z91?d@<Z<$Kkq6i-gcFbBb!`R&WNr0r{)(_Dc1zP22!fQ%Qk}+bG2_C@^M!vaj1&CDGiz1@s(H45&LI~!?4<;M@z?6b&(2vr2&u+e6?kG?u=Bkku-s_yrW=Z9WZ4uyPwa?Y9nlN;<s|P9?E4x*rK`fhNt~7AlLpa1bB?<em1?||s)FTe4=d3|kAu!=yu{gy1kIDafrnC1`;eZRcd2;~AJ%DI{p11MCK+it>xi-OtQ0TDiPUNs68*0enH_L^kO>?cs1zVRPK!xf8YLg2F6jpZB5a9Nz$`kwxIAGgpV?xty*8Rc>30o@79RDWS#1>&BB<VKp@Evh0*QS)ioaZ7^dSzM*f}EHsKD69UhgvN89-%sttxtBCEkcMq5z{gD|C^cKDWtXaAV@*nY&HlAV&k|!6pkUtgI5rs={G-$cMsqkkOCWkNnjZI4!H94A=<{q7|qVT$7JPTrB9L43hmxvqapz}uQH4+B1Tl)CN!N{BI{cC`yzo=YJ#FTmW1X9swt*I8%OHBBC5X&SrrDC6bdI_Xe&B=XC2J=xr<-{T_S~(+OZl5774IXRZ^IjaSJN%uL~#~$smbTys<8lPAqbyaDeqhMUT{N-}DQqtlA~GBOUdh5>>{Lz$KKrpU=LLvSIRaHc?6_uR)Wo3taF7-SVUY>HnRC^6<6VuJZk&kyYTAF7wpnOXu0GG`u|u17=yZCo29O{uho_a$qp3S=BAG#1{7HlUW<Y#$mgk-`16TBp}U~mZeot89?_$I7?1gE`Vf<!`ch4G+CTqs;A<-1Hd*^ukBwmlbQUWg?#&y6UJGMN2&!(jaXfFfXp_suSW6P;_08<x9k5Ky>56TO!s0`1ScKsK#g}M-g1UVO^ltB21`!zbOUfH2C$&e&JUp>%AbJO#n}*T)(hAT-}Wv#ps4B=5b^(W#3%L`kdqY>VAvPJZU!2PW0hPowHK2cgcg5+H*7eGrgFBL*iaS5eX6Lzr8n6YmPkVR>FcNq^}EKDW&!AM?e5$WmcbeSh@t+;$?lq|ajH=77!G;1%k_rQ!%7_x9_@&2P7Uru$||nO#sECvoQw}d@QaCqFyey;a*{Z3^vj<2fM5dmfTSGhLBJt)D6uOAHX-!@Mq23`z_)a<nomID#$Ce6nIL9&m^ZN8CM!w^{5pH0>UR$+DXf}7+vBiwj%BwWCihc7Pkr!mt&n3@)|4KwXMtz9WuQ(6b9}^&l6R6nmhM7*X>D~$Xedeg1O;{e5_x+_LaKQK{0oDg*5+N1fbuFH0AVm-TRROh*;=rVC8)2&vK;eD%JI)H*ic;dG=;9Vm;gfx9Yi04&dwrF;bs2$*DsrBvQL#XM6uvzWe3p2*6S}~^Q7CL-4|-vyCM)1sMv%>_lU4c)xg>a`g!K*dZ<t-atPIBL2YlOL^e{8W{eN&uC`24<einFcBdRmAT+T5^aykzug_W)B(DxUa|DW5DLqHfPN=8@5Q-3<!al@<BU~=SgTHVMs2O=Yo@~PuewfFHn$SS?oGTt%@j73=5fQv9#E??Tlv0Yca;Lo=5khP=gWU5K$_$SK^#i&CaI05Q)&Qb*dv`P9BbYKN`h(nFGPA!{S-n5KaRs)P!5F_+Q&wezoAq9NQj(x5?Ao9vYZI}t8w~^EVp=wyni~v*r$k}%!-siM)|4cJUUj1u#x_4p3X+?+MA&IjBcJ(!Lc$0JyqHtpxhhj}qa>=rT-8H~L97|(ZL*Q5dCOozI3!hU`?g*1TI%|WvM}CW7|*z}X2mib<9y7>(E2bBTdW$H8U<-^0L=^v>(LpSXX0IJ9!^Fkqwy$|h0d7A*mR_7Zx&{TJZKxH8PX^h7BH~ZjEoFvQ|<IEWAi8;5Ptj{_jzM3TVqrI;C_#*uV1qCta+AIH_JJoG`-l)JD7qn&(D{w>XvOv=2*(ctbnHFl%+L@3z3nCIWj%yNHLgVQJFe^o(R#k6f+t<ZWy^`NBG>}%J-b?=8}2)?aLNnH{N#dn~bh~`8{+7d6un-W`^meiD5wKnyBi?P3|*sv*UF#dOzq~bocKpA9See4x@~_kyXBg&e>xH-j@!#OO5a~d~a7yRM0Sj&o2LYqdp1uJ@@Y(WY>oOoI7uLshH4YWHhz#;Nw6-AR>%*e?4r|q*YKhtxXsgpuIRaI37G+l;%xY$uBOmL;0M<;F<*xJSG`*B+`l*F``Vvb3wBifw-{XK(*q+;D`wmJ`ykzppZ10bBbupso7A7KqB(MqjB<pWL8+kLve6EB;8DF6R{KGVycH?@7Rj&9CRP`1A)0EzysH)wICWmV6ZqDY@Z8{d&Q4%HjnLJyEn$xiz`;0yC2bzt|J`TckX<%@11qjElGYq^6$&z|98vAZF_PuqkXX{g+lR-B*8-ei|@H(=lZ#w+Umv;{CtEin}6<qYmdC_jd!&F+Azik_ocsu%grC5ZnIqXT@w0;66&*z`u*Hn_Q#K%rN58w$?bmYUWB|OE4iI|M;CS5xoZdCgD)eyzjt2Ww_$!~=&vi8|9NDO?%qb{AVYSrACx7V4}{G7{=a2=@8{&hfBT$+&+abc^QTcp`Q2|_duy*h2iYAfj1QgJ<Acl2<w7UfUF_A6@pa|OZLwv?-}ac>t*@>_2%|29?L_JiBkbOO4>^89qRG+wJ?`zWhmRy;9la3`7e?ItqW5;|mmJ&9ogvdjLN-6kj?OJxPVm8h-p#J#!dbGx%&GG-p|mndP8g*WrWB@>24W<XW+N1$3X9$A>#@Z;sC##xn2T_tT%<G%7J&|z>A}PS3`hp3e1xe1QwF>j)&)F3S%3sgFc{pxx&7F{AHT*nb8a|NNVRcCMq)+L|B8Mf14;neAtuILtk}igMO7}Pv<3~FTa6`QAX#9Vd{ik+Yy)U7mNLoMHY#?~MzjryVPF~{suPB3BsdBS6DlM^3h-$#@^N0l7;H2_0|gBfDix(*xBy}9T2n)na4sKZNm(YH2on>lq*KzFmXZ!8l(o^ZQ87{KLisa0_P^Z@%606qr~P(zjv3RIt&k}|o|u%ZU-$W<G)U*NDUi$T*mEf#V=(T!+))(=2O08<a-F;!gAXZS*OE$1CH5M=-H!Mw5mP(n>>!zwWP_2Kv@fF;m1$**RV0xyhznKijmtXNM#cTX5XS^Ffk{Zn2b2UTpaF~$QUHpMGz7}Ak#GPBCIK)PVWSw3lM0+5#G^rh2Trg-^7?1P382A|GJ**Q3Mzo$0Rj^0DB)l*A591+gGmMiObl?$2L~tf(M(j(bZGh`6rqj8_@NQ{4iilWUb~fUGs4Npn0$mzFdi3pe2{=VnGcM|L!$zw6Y5|roRc6N56^}sWKx3Z*i6s>Z7z7wv*G?bFd!NpoRH84Wa0thSbR{Na56wR83-q!whS*B!gT!Rf=qYwMuUVMg@y-6L&0EblafFkjKEDyOss>%G%-O<t~tnLf=L7kkVGARidTn5=cnF*-CoC&114`(M>)UV!vH&I(*cR96ZtYn-G1sg9F9p6MoZ3FDeg~SFWlIa1}M}Lz+LvQa&peFwN4skL>-e%hV+`a9u02o*9aqQ=JkcW@Re7-ZGFDX{banPd)w;%qIyScEUC|W%k1J~rLe-7fprSM_cXG^F1^t;SgdTMGGsY3CMEKJS~j}U>dma8vo$$1H0()m-*&&)8V2^0Y*yL9c-#*MrVTuxo1t@D-v0jRtq(uC^zS{WO0jT3AC}Diae=2ua4t@;xjmqd<b~}O<BHWogQVfEFJ%H9<x1!K@!6Ut2sE$6C~x;+UmA$J3vj!v`rai58i2ge_xbB<ZVv%T=%fyqG&-Lu69(*RLZQG(EQ8YOt&??K-B(OjoO>npGtv#r<2HoXjoaO;&U=|iAK3^#>wd30LzNOLU;56i?#&Gp(*UN5$->lOnkEhu-By3B&mSLsmh~(K->cN<(Azqx7fOtyaM`+(PY8&u!~v;tI8+A3;dCS>IZ3LZ6&j&Q(9poW2CSKss0PhY!2$#cf9U^!VuC_K0>VW(CK|>b!AQ_h@_#W(a*}%^oQu4cPwU^fjpC+{u}U!llW`;p#VtGj%+9n>J3q`1%28N(W2)qB>xgOM?eS9cM6z&|p)3q#u^>!kX}{;{t)<*8;)JagU$dC7y-rG~cD?qtfyjrM8KvJQh{OzIp-YUqm=lCOT~(@qcwBH_mii^drG6z=QH+J=W3A?;9jGaVE@pA@#abxzBG_dDadBCkm}p6pTnvRqltQ&)+t@i==O|tB#~^IZ`pq;tsq-GUf6ZZZx@}uz%C7qw-Je|cUOVc86p;PsXnt(h5XN=xAynyKdkaZSStm4obf=G5ip(E31EqJ4;|E02`Ed~ria{p*d>FqzmYJPVM(JoG(#13~cVZ(7cVvV;k4QRI=cFdIr9!CxI*jT6ha1A?km2x9lvPj@(ln)tIaRenFFp(uVj&I9kxG;qnmie1N>iU1qb#85R0G2Bg+HTKjh1QYSBzrL7{x9NiM_Pq2Fp^(oWFECCtcPdME$E=yVn(?Kq{kWbD0;_q2EoSTuGE-2~j$)h{~E4NN4#6K^jk`&UsD@<*EKe!@*=an2_JS<~2*Er9>Tk`mfnrm_><ePKcWBp~a#RL6xYdqZ(^sTuh6GbVfW#RTf4W=4zpk$Fwvn6bd!gX;ejB7M~H6)BXy>O7ZA!hqdB0H5lsiG&W?Cc-TlqN^wb9QYCGuObdN#gQbIra(bz>LpwV3>WH*6!b~z0%r#O;y1hD5N1SG7r==t3SoBFzpsCYmeke>y8kF?XQ63aXYcO~!%97@Xr!3Ee&9b;zQ5XAttErwfL}HXib$V<h7HS?UG39tLoQu9P_Cj|q|G5|?FZ3tnzjTfsSE`5j;NxBXelbe<*74h=V93o9&%JlQu!9eFqBC#^fBEf;x5wU>aOV^M{xt-@xHO@>YAAfb@Ozs_FO5en>Y_2wY#{Z_k%wWX$3<%)o(pPfh~)4+2pO)7yrL;700a&&_{q{+zQ?vO#tat@7$(;jJHqGxptj4$kUKi~8pGYzmi!(|Zr?Ke*Ie`bOi5#GSIVRgmeQCa=}088QLkgT?2^5?eMtJcvKzmP>e@jUjn?r_y<nTS`ED!F$8!@>r}_~i7*sGt*f32L7%m(nCJUwvm6KRx=Qg;p3}~JQ30RyNJ2?SO66oSH{aXHJ1aq=tA15+^C>SKxZ3QeWBQfC=GF~XwNw8nIDL6W8mJ;`sioyknRoDoQb|3nA3uP9aj*JqM%F+ay%_a~Hs?%D82D15GW$E3StYU^Jrvu_bWE7Wmc_{O!G+-Z<Mxx2DViAl=+;v@57!wg`FgjtBbwPz~Xsi#!=48_Nj7~-@#yBdsm5-4Mi3rI@s8SMQq0mQ1#Dm0Au2?$yz<{`5B6g2z1$)I*6>?ctgUy9g2!FBn*_SuQjk`J;!F7+7=kv?}LBc;4O^OE(E@1fCp~I!(0)___>YPvTe&7%!wrnb@vgQZMiu*q|ohL;^=8WBrM5=IV1euPR<H^a1IjM>fO^z>VZaOZ)_Ati&^7(V#4d)vto@w+%8UXm+=4<iwgRM9J{h(4z*q6)y4`IuA(|^r0%9XESZ&SmbufOKq_E<+LmkTkn!dG{v3}C7-U9{t`O1?k{7s3lHc2M`TJRDOQ--*7;f0rjI`e}n6eHqGCxsSIc*pEp{KIzf1i>%J8ca|zQy4zL$%%mLL=iX?Fmlyf+LeVk=W0H}vxqK)Use0JC&jPt`7jgC*DbOssQh?Dh8DwkY!S+Ecx3?U<t6R09iC|2pVf+_6>$8Noh)p)gqVK*{{?-RUAr~434vI=_TE1~b%El(RMFbeANz8FY$zY0r2BM@_#N>(MRx#R9WphMH({xdmh31O<%yn63YG$KdD2N6%G5mHh$RN4Rk^}_N)Yd2$>?2K}%g4itVAO{%imo4Jv&gv?eH>_}rScU_hGI(v1kzB}#-!MxE97^H=4HcZHSQ%}VT3R4?k5CSrM}(wJU5;gG*qx4AtA%%!UTjSxeT3%4+O>s0^%=yrysWZ;kP)wC>AqBnkKYdY?`c6c_<<=kvUnV6}*;yxLUV8SGHkVj@xhRNYXSp?zmj?qk4f<wZmcG)?LZU+N)x*dA*|)5;-(ddG#$1{=ahsH+~wUMPj;fF}cl(->525(mzJ7#q!NB$IPr@=J$yHbC}Ua`<guNI4amlUyDUrET*IuNFZub6VrW0ZeljVTCV<$OdWyNhy}B7R8{ghDfvXG(c!l4biA=nPJ@Aq!Rk)3T#Sn;1WExC8~^|!iV78J5fSRLL?T{ne349yd0G^+aF>OqVqUe%qLwG>GwQg0r1#Ikm+jg`=x#fHf5&Eq(*17S-qqD#cI~t-W(Y$IJ%)o;a1qUEV(jE(TIAbpuPL)I%giv@#oqN%Q0U{KJf4;&b*dn(uiYA6uVPNUEwF&v0bN40Gs4JbQKpPi3ZpQ$ROKrgQ_V({vH6&ETyPM%sw6m=%=v#t%4BwVrI+3O_4hh!D4CtLt4eNX#{?qVd!t4VvRbGl*yyzy0RR91lRy9*ASe_G#PMi2nk8AB>H`GANYo3EB-B7Lny7e;f*ELxGQhw90E`F%1OSR$=|I6m)@58@aE|e?Yzic{6tCHA`#3a%)CaUmm@!=4n4eEFnOk+z3TaAS;NIHol}F$@|K2T^bQ^|@5@4#+VQ<IVvt8`6wp5Ox+JXk6NC<8|JHitf(T~5qGQ@A^Y!QCR4Iun>Txp`Hi~<~dOkT}>#FSi!ksW=9$J{tVRnCoLe9=9RIsT(q4H4+Z0mPUpyP>tu-*!&l0uz2LZO?sl@^&eV8^MJqlfL^*njzJ!Mk`3(tlZZ+T4R#e(L->NKoaR|j^rSMJ~fY~;s=z%TaXhpOC#hef~H#)MYumWqp+y@0MSv?D<n)#sG|TCdZ>ZyE0Xv0^xQ{fMo9e~Z~xItNFkIF>$Zc8{DMIsTu-;h7%sM$cv)Ee0KxI?f0d{Z<lHUV2YrgdOD924v-|T68#0&djv?_3#xpd{P;1imvQd@?lP@Ec){dTaj>Y@89mCe&`!@JmlL$VORcY!uK08hPWWn$DM|gi)MbF5rVLkX4-0lnR;Z!XxZ!t?^&1}b0X%j@ODpD|a>wS?BvIx^C1k(*lFx>5m2-YJYV4E@*HgeuTf?)G^%EmY%8L-3(K7kRc7s^<KlFd^Z`>?i69SeY=%qwFU8i!18RoJFqIJaj5RbZM)2vAOpfK!(1#BrTWRi}WiuWwyB1mBQimmz)=|9z%8D{X-mBr(XQBYT`3{PU-%bJB5sPHDh;HZE>|C~+7R`H0J7&=zF5R%N21myS2r`V-UKg5-r1xmy^?S-**vnMKs-4FlUj6<*VP349hpKInGnY<s9W<~(g?o5p4!#LIHp5}4q0j#4$uz4>ma1$YpG9c)O%mb43Lum3MT7b$~AC>c>Evrs<ipe({nNWIgE1c5jH(7AkV4=IAv={=i^9G=o_-GlE8$IC6#lc9MhPZL|2@7>4BW@YO7IAOgg$dcUtJ#c<d%Z_d`7sAP>M&150PWiwYoz>>82&VWM!&es`ua!u{1IcT0sX?)AvP%_@O4HEXB%rcYkK9X$9FCkdLloo>L}owqZ`zuI1y??%?*(W9Ojv503#fYSB<QujnHyqWMK|MQ3*iq*Q*hNlAPf?-MJW!6T;(G{;ZfBQL2@_R#K)=Szf8lKE2U7(1Rqe7(msAS;iM!d^Ts})r+jEdH|(T<1DT|$mqz@LWpMM#3Ik3{l>8<>csk8JTp39TWd!DGzJjFn3(uQWvJKZIKAb{6h8X+61%%2pUkzXhMVqwnpwmHZvi=_E`Kzv}hO#-HjTvT)(ALGE-1y!DQyzp)qcG?SDrFIYgQG6*vD6qIVXW<vqt-$zk-nSHX)v?r(WYw`4fJU4`J&~DnK4kiNjBz?pF{2OQgn2W6_UETooRSDA!7f<egO)olPmZQ&w(=<z{qI2&hQ~(+q8ocXTWS#Y<l+=G6l6G;F1v7u2f2{)Kyx*0|q4uf0eTT#lVy{ckxT*A@vYdE_4m3Duy9-Xc^+RlgKbZ(>$I2_%s5-tYajvV@V82Add&HY)~->yxmSe)DaUxT?(wvp9|H9-)0|8UnDNu!oh3v;cFzIS|H$FFu~w+)+oOQcO}G~6M~4s0dnnllwKI);1Ox1vr80&141Cz7CeUje17Lt6K9Cd#>OlDv&x}2%8-8(ZWDrfrE=@V(`1qIDfg~L9?Y4pXpFQPni0yXu2_}Qidg;9zvLKQH1-}{9PTW6YA8UKi~pza9Tnmfc(|tsv#B>Eof-?+nS@t`9W5?wLu)z@8quOgS21inQN_hK;5oi9d_quhzxiuY6IAlhEA&SsR_knZM|eR5t<=p8Li?3tjV2qKD{^FLYva+Q5jlCB^+ZHf1s?yGzyi9v&8wY1@(AO$znH$_xgb)vm10N4DHj%RZ8RVZsW2(Ycnm`x31}JQ`YFL1BLyK9=f}?1Qe9Z*k;9-__5X|n7jG~WmWPNXcffoqm{<NvaR@BQFOO1K>(tO8r(R?y@;W9x(Kj>+stA5UVDjb(LK|L#fs|iQClBkD{$p0=hU_mqcGXtWHFbMsG9Jm7ebiUCk$Y2a?EDfLbH0nlp1WnkWwrnE*dvy~aCU{G(32ue?bFpE?kW&3><l^Kcy(%1oX<9!vYUrr#3p{~_4-A;TY*V1*4S6z`cODdp!cup0sK6$V5gHB>BUYRQrAx%LYk<{$r&R3VXw<hK5h~}5B;iX29&9`s-jUiVz7!Ila_HH_fJQ@K<6PZ5s$r^Le8-av_pa{r(J5=5=e6stMJ{`4ROqp1(evxfKckXLPzSLgsXRgYmET-HE9&*#pjV!0GlLW^O<a=W93<IF<_PEI#5}@zKHUm10Gzf6x=yo9BMSK9ngSexyk-A?5hJf%{L~yxrAC+e`oJ;KMio8QU~K4M2Mog2RxD1XToIX<{66R_lVDC-h)LtRS~3Qr9?|raF!KA97QZx#d<vhR(&kGlgRDSP{am(W%eHE6^!28PCwwkf-cQ401oA<@qdgVpjgEobtpmDXqnGkdu3=Frj(6r?NvB?gc!UkfKZU@O*T$VvYh(;O$|%sQv;#0oi<VUgj&L6b3ICEtV0cu0xqU@wec%tFVW4dC8bJ*%OH|)x;0!aTK+Y4qbfMy@$>%@Dj72g4;`V~luAbHAk3N)g~cR%_;*q~Fl5;j<_UA{YH1(9pO)xNFeBX#N+WOgun-T)=>9=o36MVC3Wky=#b%+BLH4U?8ulnxTs(WQwg4N3w<snwsbh+BK6~8l&zyIp4oSQZF@tk-B}W>54F*Rv3<3fpB{XFMR>+W}Zkd)TDvpTgy7<ln96_Lvj#V>Zh<w0j5bH%y#)AWxP`_WKi%IAYz!|7?2(-8bPCtw_RDXrVJeVef+v;g$g7?*JL8#?A@=1YYZ!W;_;zuZ~LWboHJ%~*!hl4*c1!F=O2K)4+goL$+M9Mfk&RNboh`X@EYd@W4Ahr<L0F=Qz{0Tinj1V98gv^pTj<yaw@9I+UMpZ8uM1hYRG^Jt9;KS#~ogCSWe=TPs6<~BX<QOIeu%9fY3snRF4Z5&j7u2aZ9-AUqo2CVg=$IV%Bp*-+Bf)UO8TPEM`JYC>vmlU})*>ano@2IB56l!{M4R4T0!}M}!61r68(Ag<*2YhRh;?Duud49eL(1M5@|&0~g%%?`imLmq@B_{rrpD$S8T*(Hns*HEGw|eS`atMR>WwUrFiUfXXd3hm>b(DEH<K(i;8W4>cc*>KoI-cVNP8mhXa&_Y9Uh8QtoF1TmlC}di5F-{N+wuC)r%mOZW*N80lU-me<`9QB&pY5CGA1RC($0;C^iwyoVhSZYGo6^SpHu+_jeTxdL6p#;X+qPFtgZ}xa?+E4&*oS8Mi-A)!?imMdq4{x9^<s(SAg|WNsCiTW!-rJ$ml2;m4t#oE#p=gf(Ym%P8=>1+7V6;gbE{#OzI@P-4XU35n4jgg80HSlBIj34M=cuK(63FF-v%l7PF6ktkvL&(G5(CB&aCjH&1><jqFS;M6tTSL|Y9BlOqzD4_jfnXa8zm8V+<T?I2aNPt-(k>KfKnqD^Qy+wfmRe-gO!XXads}$@)>JH_%YNa=EOn$EB6qcIuRGH`I^&OsN6LqOFZD(4gp#JGzl>d{}Hs>okOI>_2Ech`JD0j#}&aS33kqZYUS7q5!rP}rO|EX7Ag7)d<EDHe?0Whvj8!n!D887<-8ihq9l7O?ipjDxkjKi!E)3^?1txeYb%UV_KEBHn(d@!MJqoczTnl&8N@dKE=5%-hRW`TgU5j8>^#ErI~K9nGfR?rcicN<wONzhpRLGcmdE<?6k<G6}C?brgb$;{plBYI*>XpNsIVu*f_m7)Td6ex|BcwT=>DE$q)7&G2;5hwQcR}O_6zkzB<BMsH|@Dsmn;K;i*UsP{(C=a*v<M4^kD@IajM&Sw~J{gqxxm`umId!Z>Bcn-+Z6ghq`u1O$rY-9^?Rs@xjrA9kd0hI?sKA!3mO&6sbnvKyBrHDMGHHprME*trX_<OJZlf#g`VhaBUmZk0n%43+6gw5CTFXjFM4@8#l-$8aHzfTNkBslmby$3$8M1g#Ikvd75|PHSfpciAYfT_XEFjW)NnzXc+F5a@K=M26z}XH76<mMxcZdZX;4NCuDpFS5YxiD_YikM5QifK+m}{M_qPoS_61~H$aI(;#IXjXK*d2JzlOtohZORtWehWFs%t!Lu=Dny(Ox2w4jnSHTdA~OV|K{vrsFGx_7K?~)!2|hO&nlsUAlV}wmRrddS-dGjX*PiciPJ#lkIx`k5>XcW26G~n^V&R->c_20lPO4YZ-<8>7f=)PpSzd+>sZmWG2)qPV!(6agd_@q&5)$PNw9k&*p=BsF0|}(p%;<_B7k!}Ya8x5F2>Zdq|eOUo_9(^lCOLzCZcEmyG7joGiVb*1&~DPKX_@uUZIBl$TS0~RErTqqlrGa$61>P6(#ULt2SED&mseps*KekCeGJuW68{D%9|t@#abo9@FPB8#g0U;m5^qhM<+<{KxxTgrlu^%!3laWLM*vI+|Jg_rMTEg03fkc$Lk^7aV%0o#zF)*m_D=p8~6|DMP25@ggyWF!!zOX(sDj;WuW>jska?Dcat3FDbt4CW6+SJD06vuR7K<Q0B@y*B;D44tneYRf&zihlWv|r(8xSMP(@&FRTyCJ?MK}%&aW~*Yn~#JtSds1(YyuQ$`QIG^yN~cqx0C1@qoSXs{a%(wEQ@>D3nm!omvYxt{wQ7zMeb77(`$h8j~2!AK5T{SARX$&F@>=V<f@EU+<V6QdFD)fA=A#s>=_2+c#(?-p7z_QH5X6zlwKe&g%1TPkw>`P?5E<VwI#{`wdUHM!@9U7U7=KyAW*n+QB)y#caVX_gv{pU5;CMrc1g}DGiz<h?c$|<Fyk?hcUBWo%;t1-B0F1E@hLS6a`@dk+q?IR4|jgUJz<uZAK<bT@kkC#m*SL)C=RRo@ScpFQ3fGI#qdYbZ^ZPFzhU72o>!nY{U6^<obj>SXGn-QsaUF%ftX=GP>)Wn_X<Q%c;JcrY>)Oj`<Ff2V5;5=Ncxzdm&3PoIR`U$+@lvH;V&;2zb~v!^!q9?qs%|-ZMS9Ca*G97K`b>onN!+40ydl1Y-q8w3trgNW?WHv(!unih=AkzW|MgicXpBu@}lzRB8cK2TS}>Jm9!lVf>s~3CfE2$e=>9njV%~U<_?iItsuLDkC{3>!;J!B2j~E2L7yAr*@FgD+JRsckf3g_^9>`d-ZM{-<zyc-^4zjxGP1CZh1&=0Ep%GVeN37P_K%DN_<NY^6qACQ!vS!$sA?aj@=~suMf707>@5B<cDcnKsLlYBrt<X5uYRwBZAz?G}n31LYWOnz(c6fo#x9di)3~S20EBRU8ERrr)=N%I#7Wg7K_C*FiTt$*5>bXLavdrj+CdhTZ%cR(%e1;>y|JynT|?R@KBWAh^1MM8FJRRq+sxzuJt+!S-OU_p!$`SY=EH#dS5;3I6)>|M9iL>88>ossZ({wQUcKf<I~oYn1WPy9wDC|*j(MghZ0?=wyk&n*9-6~>@pg4M=IVA5r`p8KLBH}Mks&O2$*!rGFx?P7<^fSH-^Mq%*kg&dp$}GOpeqGn#n@89zHXt(>0^tY8_Vj0==t12?>DU267!v3Jmcv6=0Qq&whWIh_3`I^2>RGBXTUnkqM#9+_YEyde*rC%L`ysvN!K#=7%!BI;;W1s`!nDE{=6+yciz94ZY;$w@Lp=0*Cm4e5vJ#{wkCz8Ivylp=+EGeI~H(RUQK^@r+*zL~iA5gF2#xs|ekZKZv2*5v>=47~PL(C(D-b&s**h0u2nV`2c%DCmcnEB?rFUML>%hJYr3S3-6;;!CiZ?Gbj-$%k@@ucBZdXLI!6J0y303?X`pnJkVasE&<d~=4fh3#dVjT%dskly#`6#a6n{^+C)cXM4b*D#84S0Tp4nII4tc0Pz9gcUJGNl!F<8UTjsUB$%H^(6a)?&{Z3*TU=WCkBb;Cu{I-Yx(VhdUxG;2;gK05xWd<0jH4@54T9RO6U^Z4Y_=DYTtKE!uD-Sk}F}4o9TzB60)bg@BS-Ew}twr5wxRpN&+zkSbOdh&YrS@=3(h?v@LbHNEN;VRyS))F8oagRzbC4pO_#$BhVm+d2BM`*%9kQA{Yq|Vb?<I|~<AP+9m+t-fVU}$N`E*)l19FF=X3+$L*64(N1S8|&`<*$g;9u83ofxz__9fLx#~h=SOLb?^tYs%<fNri13vzQs3RUc`j&74tayCa}AKXbXh<;@~E>qIxHAHjuqva2%MPkWhjG}@QA?3E%+9UoILe@77bknCw5?M~3<w_C-`4o!C(6WZm1%*+jaS+n77D0!RB#P&d-pDMHMCSo=1+5Thn<2}MNlLHF#OkGJ1M;3KGS<v<tJ@a_q6`JmCMLdj8pRV!=?@ZR&(UcMYbT7#8V}20B-KlHMD&4FPfaWQk@5q*<oaA5Ud>aNx-Nf$6PgtZi9M_@wE$h1pvn6h_JiENSUyK^V+N;u1z|VdS^{-!lNB$j`nG9f5m=DG;8f-^4u7+8BE1vQ`_=+6-aLg4SN&9^!EF5W1!LSBd2|3|h^G2wi#QG0rn~SZqA)N@b#=VSWkY0irj<I$I<g@fb5gmlK*&^*!<!s2f@WDBT<hUV!d+i0ww$e+Cg$UY^|WRAJO=ln3Vh|Q<b58_wVgE@JBWghJU0~}J5Z^36gb;s+wRAI+yiT0WnmcOWZQbiX_dm}{??cLRD85Fx3#2I?;_^2a7V;k5tAyd?a`^nMbf|RfqPfP3A6FNtlzI!j5x|`N}1v2;-damfrM=wz#|ExpmJ^)&2w|1IJp|4azL=NL!<e5Q3XNsQG02QG-$efT!W8iTcu?+@xfNCT0C49kJlwh4V)1ktRH5S@si>73B?`SdUE*>=n9^^Th`rDa2=Cw*FXPI@8oZBDt({f!uW|NB5XaqG^iqtBpQg3<&lM%t2m1>-Yh*hzjNdKoF75P)jN+%gUT<zxeRyFbKfYM+2hj+KnAO9UM0{D5k4FCmjwAXBJI~Y#JBRJ*Pw#gzmbEtcL65sjD3aH(r8if0_4MKi+fvRf&0wiA~)8?cwdh7*<g1Z87^M<W4`mu^Lnr<*|aLTf3J#5%E2cR!dV?In{m<|1AIk`TZK&tf*w!}wj2UMMlbg=v~9v9vFc!kCgUGrY*Ocjzjf6I)Zk#y8syS&gEQ`sb@akly*$m#ckk{j?+5sE!;D}yGM)`;Of1%cbroy2ShMi3xgQhm_iY*=EA}Fac?G(6s+iPlG|n%6`XLAZlvVF@4|}+#$Z0&v$P#%8*VgcG@1E5t7o9!(YdV)|<DwT}CMZ-JbD$Dr;JE$5h{p6=`|M+Bsbd-#C5wF0!9I@M>we#v8xfWIsC%ej%-0FjLgWh|`yjeKEwato!c8imA+ROI_j{`)yfPprpD#cfEb~4!$gMK7P|CHHCVhQ9SV*{jYod;qjvcneBbwayV*4A=6H0@Y-~8~1gz2_l`bCPauJ*xzb6s5n5BW#TvXu{uu}ppdkZ-vlD^cGrg|k5oFIJaLDq4ltE1OK2OguJqdW<*jdJK5SVBXVM+$GV^tRhjj4}fblSt;@*ajMm=54y%m7j0}=UHJ<Y4JuGKGDsaFqFY6n3p5qDB$*8f*TJp<Jk~MHCJC3+;0i8ca#%&+3t21UP2hPUqbN)Yo#2K1m$G8biFH1uD(%t4i_~YA4oV}gbRWLVT@{jUVo0Z)y^=?yQbn7Y+7FwhwM_v?5CJ4@;ccsE&z}cmrAP`kg&liU|2W?|7LHrzpkggTk3AA15k(5;J7i8GBE<4Znlwe4WMO(0h-jQbYV9_f?&vE3G{-ldo^I1hylaQR6L>3{o|$+U9paiI(m>@Do^_e{FM}6%IRL@W3pmauIg>Cp)(ndxbpraF;&OwtrY^4W4Q-x4cXD-B;V+l=UAto21#S6{>J9Ktokb%uBME_B@sxYWG=yBXQW_4a(2E)KWM?SCnH<{Y9C*viz!72x{-e>t>jNzay^fni85~>=BMe$Ihz7sh4}b2XKW|3KteH2oL0ebdAO&ETT*hQ*0BqlR8bnz_%0x38kM}nkVgOq-=FMF5+{`k=P6i-n{qoS#9vF7;RIWrNR9NRzT9tKpkbubc77)qrs8e~$d?>RRx*3E=LRf(}W>uYoU(8n0Dkh<pD%+Ag{0WRw=^;Voj+=~25@o>v<Xn=^CPL5~$9+`v)3){~F|H$*>sjbVTC0|(UXW&r|1WXyb&v&~V47rHia#uIk&kjpeUqHHt^`u>O6WPXGQNRWNhW#kSLdBWPf0To8I&lB1iunl1`2!a!nkY2TUDQ+?^I1gnkCb`5x;jkl}_lfO7+6|ra0LOdBR6pb-&!G!%k|?N>S96_)w;GEfERJ6mepWGwM<`<8e9u^gU#LKV7LKxKWj^6x=4xaJp+1Xp08_8A4*=Pg4L5rh*l0EEvZA9Igs5t8VH&jZ&15$kevsU!r1mYdXogw?>Ra1IG+lePugXFZ%_SSZ-f6Bp)LzQ?Il&+#t!1jwS@B=^ZujI!IhT$ms3o#b1q9Mh*eJS3QO-uX^O{;U+7n@?}co^G_pMGxTvqX?}=(N(8wrLr5taq8nw{p%N_#`f(-ys2J}ADbhGl+^tnX=fpM8gL(S1#^`pD3FeF-!>R1Ng_m!o4#<tGfoe*F(3qz-S;m_Z+E!)sy%|VoX&!cHIKN|{V8tH2o6z*QXlWmgCYivxZwa>nBd>aTa19|3xVAi2B=6fPr#~A~gtaf$CW%Hk2E92mETDIt@l=3HP5>XQXf)_IcBSC<kpUh*B;I>BtY>A%&pNgxY`LZUl1O;#TgMtd{UkUW>lV-WH?US3y%;Lqv07O^0;Zr8#wP@<skuY-;t>7FYYgYSKBwEpMII}ne5N?qO+j|Hvc<s#C#(I^TJUo~nAN+^03Pj!gX0Q9;U$iE<*J647w#jF?#YLPOqUJ+tN8>6#1}*ouF*O*_(B~9sWLR$b@H(K8}43aKAUJ33=*6kgFf=l>=Tc2%xdrQ<c5-_yudei<8BybE#{cq4ORirENS}MbhGE!*0!(!_@GI}<`~A#?n6ufJ=bxoSRvsL$B!#6$~|)C%62^xeayd(fyeTTn?N5$%T-irMvsqNWI5Qa*E1b9A6KJG?1EEKW$D#o;WS#e3!hy0#@C77G1n2+KEdA?M);tVzWCaD-6d8emb+N^G3mqX6MK*B(Z-njz{6OoXSKBH|LxZ1ZI2M=DA3WiRs~OePF6l{BhGmMow<-2bm(ds5*xWt3#l+lV@LwjsfgFxNm(a~2~O-I?g*MZ&Zh{!WD@^T9b=OHZ~FekILG^Ge<Az^%g_n$kCiw{k3et-`JW43vcZ!cEU)2CElKHGc#7v_?qrL<lbM)lV|K*xb9Pki*YWg~uGOYR%L*HO!G+Y3q&L+X)C3X;N|FdiO1#SKu7o#{G3`O0<fWM6RW6GPQSsWZ_%P4oLN}IXWLt3z6?ql`7n!3vF7gg4!b5S!LD61Cfi?_tU$A?-PLFtz5_0q^ec+te-hkue%<kqLP;%_Tz=L03;A^14!Wm)8F%wP$fdO(NW9D27n<rH=mISVChqBKK6|oYddZ+RM?D>;a_>{W2EX`+&h=TYMV>ov4j;|nju2;`>c8R=zQFmPZ(NAssV14OTxxy6u5+Rij%aEp2zhkazZ9Im?2YC`4F}ZAkRG{mUIV*WA5NGylS5~OFpeNS>uQ-t14dT}Y62qXtnB?*YuZyq;a<DC2jyNSHNJUFJ-2Z0JUwB@cx&0y~$eajJ`P8@yctBP0f?#Mg2!~?;4kqhY5|hSQmpPkXk4Xm^YD&Cd4l>E_JObc<e@3_gzzi<`GrUZh%`S%&@qA7QMiS-f-eS?%3L57DS2HO`Q{x4f35%$w?M3cIFXNeo(4b1DW!vmSq-HHs09j)fcLHb4Inqu*|Inh;>CoRZ_8hZ&Q|+_v3uiajBG-hm;o(}*YKX8#*_h{5@sjPGGdH=Bp0%k{3(`ZTXnJsv^;SnIm5~?p#s9>TW?~ZXla&V}U<gV)`jF7A4#atxIcZRArkrEJfjhKgk6iOG49%MQhk;-}gyoIOQJeA|{GP3R-(fku-+1fk(Hr`UWz<g)xU3L`GT9-{T-kpT^Y0|JvW|>r3Ox8DZrqz!nE+7Y@=NOmyk4W!1B|`A<v`bXcwF6GZYqRV5i@&a*L4b4`)#q1CrW|9?{D_|Ik!)k%mnpJ+dyDU{n#QT>&efdH;l!~Uc?ezhX9XzhemgyIOdc%f)2uAyh>4dG$8;6AOVrV$#ukAX)-IuN22OL(m;F)HI9332oIA)r6YJ*5^$XYjWS2reDF<{1<;8Kw%`ykw3$%|L$2yq*+Lg~#Dq@$LKDdzy%@k4ga+j{c|076>ztbv0N@F<UXSI0px4!Ntr^52UDA3@XRlx7rs={~G3c8ul?SSVopEH5Noq6rYYv}b9s~Ei+B@@Pf@1ra`-ccL8fG(<8WD(Ip&JB&kxlYCSy*0Jbj|NIrX49BC+zsCwZxx@KN@^`>J&`FR4xqo1PPOd6-i~RKP*L*(ge2Mc@vk0dh($HJY<$wZA#;K8-=~W8ukIG^b)9$)}>;muLjy2%_ZtM*5(KdfL3Nju|Wr|yOUskNSd_tC=a0_knk#SFxuyajF~BehoEpq&@@YdArfqrK&6Lq+ZOGiU$76vvPqDX81?jp=!N6o8S11NGZDyf0*z&(03Jx6KY>zP3{Z6;13M<q?(PH-jKli$s**}i0t_+%(a}b9h@pi%bee^p#S*kX=zugr<U<@{+-Q8BsLmaxK`A?Ww|MEq(qy-m<lTeC_+W|jP&>5UIRCtm4~euAx|j&uMlwU!uT%g*VY`fTq9aWUI9)Tth;jMw_&KC!9+K_WtBaFK$0wH;EVM}7)CCX$RC+hmSv-4|$lrn=YLq@QzXJ;sF`%2lYO?J^)3i}0t2iXxH*i!eh^I=H_G{@mTrnLr8e7ZV^2q!*)=@Zqb95y)pXz3a+0w_FEy~EdLV^qJr<kzl;-oEu&#HJQGuMcw#iLfo$ecdM`@_QIekxXUmY}Rwxw+{p)_cWVUPIfdRF}on)LUDY$>2ff9fr)xk<paGFNA`>0+@XhdG<dRvrckAZQk}gn=+k-0~tU;U~$4ckw$qea#9|{*Wz}A7qMF4ZNIEJsw0OnUl_%-<pVX`hf`K`Ug3<8WP=3!(7ob`Bjs_UG-M*o31Cn*3f991HTWuTfr{KqE1om#?aB<_eVLVZ%%!1=d3($f8TDQ3Nfrwd5V(sb<Gq%MIPbnCm!V3kBDomazMyz#wVb;A3aMGEi1AHaU}ahsGUYPZfSnem*P5~+{1V+OSkBOAN`1~3X&MwRHx!97%ucg%$H9*oWk3eY5-CU1RuGyY$2^QsRqQywS%=v86EOYPHQ(yOiI|Bb9-`%!2-mI6>uKo*`~mW=4Vf3*J+D9Nang`;qdY(=l16E>8<c6Giz2Q@zvqC(IR#rNvN1E7G!9HlY0{=R8Y)=R=t2Fq@3mn6FuIf;br-Q^eV{>}t`HE=zmO_w3nI84ck08fMtBl;HG1Y05lQf{1#wNEq2YMPX`^TjfHyz>n!NyqY|)Wp8!Ra(GMLfIJ)#fi=<6JnmI|h-0YzGWUf{%DOx>tTYTy%k6<aK{&{m=$->T;{6Ffa1ufsk5380_53+cNUvE^LZ*a>c`b5);S2RW1o!o_8PJcL84n0$5!{k$UKA~HX5viQO1vG}P!Z(eT@uZxOwYPU<7<yxHOLCx2Sxk9Uj+smkVE!W}_2_}=s9h3l~&!jgjat7Z#zO&lCCyfoh##1a59j!PICa}Ebb5!N2jZ(Q|*>e|za|D-)G2{CtBEw<3!>l31f{ZJ-l@mSc<8Q>MdWeoOVh^EX^fapu4dJ`Kk(t+%jTv2+DxRb_wSk+**gJZRRCj#R%n*hyk}<%Jd}7uKDhUj!HZl2j3^J{3B3+w|xjhWMteEHMdIEU^Fo!oHn)Q2p-(DpQpd|aZo2KOJ@+M`cu|hrc6Q>cf!l^cH-G3K$gvD<rTc=plwdN6kFtuV9H=ppLOYvuP8QKOkjHNQonSfG(N-e=K4~mroOHwUqh${{IMu+jWP<NbB!9H&Pz_A{L_yObeb6tFLR{xn9#T5^-QK#S<Zx^|@R@oVZh?6`?yQk-RYPs8C`55|-nHrU#sSdW@iPSY=Kv!rUCMAc#V_2(|I&Qvi{06Wd5|2Pps+{o1X8|k@y2{1Azbe<suL!6xo;6sy*O<O`cStR;a|g{t<0_JfVZvVxrd0wUAt{uy+F>kn$Z~{sK9@V>n;as_0>2K*I2&=g5Z|MV8|gJzY>ZZ3vEsoMc~Sx|2CnXE!n+HnOSh|BNjlY7Ni7N0XekN@2CNh5zcPd3!``(tkuLe@g4?hk5lw{Nf8sNiUts>I>m1#9!nFTmJg3;5y4c(ngq`Z3i0as@Ft{!fa55h1pYK`}%>+-%XeKY{BpvkX>#F-qgpug`&}99B9!ls-+I$Llp{if_*rm8lk}jDB4*&5vkumXRK&I;KYw0L=3vA;RmxQ^)Rx=?nWgv6^`JxVNqlNx2kHSDbA!BO}sGTQrac)4s@DaxDk5t`vwxC71*NqHpRZg|C;`{vn3~x)!wVpHc>hcG6KMm<U<9weMv(TLO47r_^hvSyYh$lS^X)y;ebOeEB<^>M})@VK+>jmWbFF(}*;)-w4%4(a<8S$-U9SsLz+<cFPU$<rg<)h`Q^@BR}cwDDpLILt;2b3<+;8T%;9V_ge7WCUmKDgNPp~yIDVyyrY+Y7vE@u~;0TDn<RByR;w;Bc>2VD}#2tHnM%uokd!^S(9L=?a<)K!&7?CtHX~7V2a$dsZaqvRLx=v6<VJ0a`#|8LI^sdc#jlp=cUX8=}?L8Nn6FN#m84(k=CJoRHZ}Dx;KKoUjOE+I@y7R0?hr@|~GyolB?;PHPBbmCc%q`rM}o9=mWMMKwF#m6hzmE4UvkMIwBSFpiYHsK{x;*{BG$r^uNiy=l&mROAjk8)EgI4RRV>Dw+@A;JkxF+Ei^=T!12@2hLDYW_a2LdI1SonJStMRgo<vFvPpY5!Um)-j-j1K=BMdI=u@0P7X=O4aFTLtw?9>h+#^q6*m4Y7!B<@5vza)$eoDSY_GUX#8pV-qQ_0d4|p_sH{^t2WmFfG-YPjg2VSXPA)mUSa)+U%3FMs;Rz>%|KKixAOBx+LUb85l9s)?|jDB_3b&oivciJ35dtxmeQzN(?VoPQfMc;#~K8N=qf|2%F@QaL&Q-H3QVAcSFUcDgkW06?BsAC)r1q5;FnFoBZ>;qhb!@?*5!5gr4{^>D`F<@#@7mwAYvi=E#r&d{JN6`!vTL&p3)Lfz0ET+V%@!=Mz7>Z)kC}u%GO={E**h~0m5RQp3x2!hSyY)32EJT$*OT;;cD_a)oLKn`y(fe>sd>|60Wov%4noYeNvTbf1rYb+RbMb}p0T$<R&v)U1D{?O)2sC2kuZM@hG*jYX5r_xkg9$$6Ppk)H68{0;5gys8A09c^)xY6RQ|pU`$}ladROG_jB(PqMC^Q$|4M2%8Thx4Kw~i)iOB4)I^SM}cYumA#pu>)p--&3x!%WjbX0tmPh&=Y^uwy0BPP{17h(0vJBf;yCB_#0(x4yc%Vu;;Rgmg6Wrysn9GO$On9OX&*C`Jb{F?Jjl`1PWZFOjrv6BdHgg(SQC?H7mX!$o)6E?JvUOQ>%PNlHUu*EcioE%j0GYi@<#O)jR4ARhlT@i$%X7(J2$5m>i@xer_*;wD!c0Rwa1gJ4CvvlI~(<c1GUL(20>tnH(isxnm2Kpq8)nr85Ii_oT8_f%TC|Jm|E7UFo@L$y-N@CiU{f>V7loiB3i-;*z&7Ow{kGdFNNFf&Ij^bZNbrD*Q5jrFDtKM<%wRb>{r;=I{01VSmQ2Wh`fii8rRLQj>owN&Qw!@xUs7&=9OWRReI9}LGck7SUz6*6cVfPs?hY_zoS>3qCG=9R8e;pH=qw#|WpvM{NSf!HIPkG5Jvq@K+W1snIz=X+D2Y0=RgjUAkaFM(p_`n7s~7HN{m+O6bGoFshVXi$veMzA3&P~2nSaSOU^0*di)bR3V)raBlq<CgDtrkTQ-_Q{gQi=pEs{UG*n%4tI`b-aBsf&&ZaJ-Go;8^SrE)ZJdZ$I!+OG7u@7l?lZO4lHFj!9*@0C-M>dxF9h+*W;qvIsyB@<KlJ^CxTcv`3Qm-86zl$9X7JqK%DUo!R)nxoQ5qP$uMtMHM@>TNQfma{H>ZPcO^PjnOk?gKdzoJKKyB`=RFSEYf2bdMjGWPfVen;Iv3qP0Y}BunAoH4_|fpsc6LuauY5v*V|xEaIx!m^nd&<_o+$B+4mUS93-l(uu&k+NOyU>0ZOcSg;lan&P%+1)VkVUd34}i3_rc?G!-6*<9tP=nhQm-vi7;+Z45wbyQx3;yG?~*Dyz)ln2p>lk?8^e!mS^3Nw_1Y#FcBUI_8OjC#Sxw$yXSy=_MQ|W;5nfD^^~B&-FkUS9c45hA4tMYU`gCe^nxM3g$Qv=o9{#PQ=xXY<boh;$Ghtjd5#fZ_~cQvdi};LHZ%=Ero)-T7=$yHmC`<}=;|ks`JE|#ydcAKLfvpYgqnKHK(WZXzn*CVXj1b50U_I4EA~roP{ULKB;|rIPU4`O5LkE$&>bU_De#iN%Ljto@C9@(xaC<nfbekQb(FZIpr0};sykdJjobIECHK>ppe`uv0T-?KZa-QV{KVy_49qvZsdmCg+r_TwsZopb=g&O(8}Xm9bA^y7`txSM*WmO@Vjv=<c6<$Sg695{)EE@V%iB{YBeQtHvpNCa=@g`53-qkk0S}>OOq$5-*Ey0G7()+-q=WXoFK~wg{@ubx8we~H1_L97VtZu-XCh`R%?^0+BPd5XFNGrg<o{CjNuFCHIf}KKc&qN3ja;G~Z;D3k7DYqW!Np7X-AOaEqimWW@oCZYL%&+r+0sI7aJbMm4O@F7b+r~WW?>Gu>js=*GSOXZYA^<sij*_gC|TvkWn#~xB#0*rN6$0L_PJk`tAgd8;gl~r6&eSUZF{<c-r5xOv-YisTv`1eLI!>x--|{n`t)&-P#R_4nSu>1fw@7;GDJY@p~=pDB0PgDpdTi-P=cbY#++;fO92=P$`pS#Qp82MTP|hi95m?TsrMJ$k4V2fp@bj~EV$+#(zM^T6r&GVR`enj88$|7IdVY)7OYoc355dhD3v}@oBveQdI=caR}D)Y52O}}6UT8+cUTWj*==1-!@!by<%XQ^(3OmVvxqgP-2!txj8grBzxl11EhMq7ZL1^v^~_>7C>(EM+wVrc_Jg<g5@`uso3Y{>f)Sx?uNoc0`TBS$@)4L5vIBN!I8bu>Ghh;0)L=){w{RYq1|mJ)NJi-?os{A9l1`sA^+RMr#X^qX=q2Z!dQFGA^*G+!-USnb?#KA8ur!_8aG_x0LK&da=(GIQPpqbBp1cye!1fFMQ_yGOv;y}{62pB`d6m%u*pLw!Bsp+quYw*$^u<TH#kFWipUy9DK0>IxA#ZtU6k9#V@GOx+P!U(Ql=6_hMjr*kD_TTM$#h8QXk#jsh96-qhMag{gO~$#WS2FLvP<HGHLgHNEcc{gM<2`o)WkhxOSOzl$^gA|M5wb$wTSI~7c>pA7PA|3L45h`$wX7i64x}!NmKQh2FKdvea10~V?v}q{*6_~HurmE^-@Nkgm6t86=xPoI^gK@1LabV(EEUfFmn_M=LC=slmvH`%`0=|{(vR8zgZ7>i7<98DB5CIXKOp%9CgYe9?(mgkAh|%iJp@NvQ8CWfbyfE-BFs%DNTmhn~uSi1^^mA8CRBE49i?4H{KF|@xPpdl@wo0#hOyA8tCx(w-di)d7^JYXS<b^WMh!LPX1eod}x1qUM8~=Sx%e)nMxr2X;d3DsppgrT93(p0)Y@^xcCug0-YQk8|fbkI|KNsRVU@x{LS`d->ET#r&|1ooxNlZl5Yk}#2H|rP1JhJ_|AnrSY+lTDG-+?C1y(tlz;hbrK!tXM94pU(lt?_Dh)T#C&zuUDcstdfkL0QCX!xU3w7zaPRLiP-G@k>X8AHLp8qE=&+Ov0xIFB`JI+B~PXg;!6;`#QX=j;-?rQ7thzaC;>A_;;#33#q%+y3o3J{y8zsR)+48BsUn82NyE?8kOM`79fnMiE)n{cxPV_x(Zm4{5g*mvevgr;70zC0+Y58IMF%siUZ#1s%sI_p&HsL{ph<Xx>?o6twKm29L<@1;E{re5Bxl)tx00PtReiIeQJePD+1gtn{tCM%95r=b>MSq>uejWOg8p5WLq$-2FXp(-+z_~FL_RY--vp*@E3X9XV8?rjU~pzViZD2*vHl<WnEKT-cqq##z{QLFqr$v)^umFut9)5#hUOyhokrOfGfCSVg3C#H!W?q)&OXJXUnUyci&EYUd)@YGm6*w7X!W#zpJk4@qOQ}cj8fhX6I!X}sI4HhUobtQdLn_mF21s;WEV!LL8wn;3jF`~dNbuwtiZaM?|m^w+PsdG?nlDyWZp&0-_2>Lu3#U@*N4hW>ov0E3&3mV9g*a)9QKh`#hx~hSYDcPPzx85{TpSZ7SDZtNO=_qs!9;eYaeck_qS{H6y>U<6mm;R;~eb9=Xg-7xc50N$x^Qx?L$_`4}CK@Y|aE`^`TzO=e&@urZ0&Jy1X_;*0u={P3(TR!YaE;bvq>BIDz=-;gOGX`3&oEA+s1!*u3gD;ur4mf91jqFT^`ESvQ*TfeEe=blEyh1<s7#xy$F}p2><0Wtg3rP!_#`M+M9IqWA=$vkHa=8YCKFQCu?>f@Y#(m%Hm6OJ$JK%6Z7=la0x7Isu$#sIY)|#v+0AqMES<JR23~p_zy(gAam9EFZhJTakZ0Z*p?ag2Qy5wwh5`tY^+8yJn8lsMFf0xdhldZVU__tU(v{W9K&b1|^Ia*&#GnV9YnV7iZnDC$uil)HJa`6D95nM^^*Ozz<T6vMpqwk!rkvPRwi}euB?j>eDoIO)4heY=3L@?G>ImUzy*g+LvIm=}cJS-Lsj3PdxP4hs9Fmiu5Wwn+6P1|LkM%(KQDdBhlZHS&n?C1U#S;)x0S6GA`ukW{4UieB=Z6;~yuRQiGQt(Ps_`Jhh@=bUq4Fs8g=@IOsB(b~ya9fCqRB5e6M<TGnWo=`jZ)<M?LXTTyroJFz=r9%F5zq=W}0c9&x8Ndsh_XZ3qmLj2o<>sDVdWIECYf_?&Z3*@SN9@FeBfY?*RMW^&!{G-m9iW<2|Vx_6}DJpk`{fRM=Y_N!4T(y5P@v*I%p1q68Gw^5BwnJvuGvhHd?+R@<H$*kdl#gw+PA=g$QUEwkzV3dqo0N7OnA`McE!TIj(CcX0K9?#lrHMQ{nlGn|O0D#wL^VIvhP1Yl5f%U>Wb-9&$80i!Zjca5Lch+a#(U?D!ATfXwC1%I+5E$en96}2lmrbI^)g%u126XfZT{ZbCx&ABI{r_Hdvv+NN>9_{AQEGNwYS`*A3Sg}w64?eL5qYNTN@P~8P!fjc_w3!CfwU8;uYP&#44axdZkHU5aEygXzgJ#Myi$c{Cm~niW!=bR{x~`SzkD<FE<=TmnXz-&_WB1TmT{99f7o=@Yy>Kn#%a{p^gVOs%-Mdb-T<*T_T(kskwB>}hbUX~hf-g!vRVfnWdZI&gzv%X1F#AG<Z2fk0cPnPSdA(3g=I$=b0N^&!4aPx5Zs-9vfW+R28{@?Gl|PAz41y0Q5snfKQbFF|n^=O(2l7z9TL%soOgpq1h~8sUTy{%mGd_yxYUvy#8EbfT8Eo`s*6uoi43Um{FR$SrmxcW5&LxQ4tTqyX#QZ;LumiBJtPIBXpN=07w4}p~--x7<6jEE|I~y1|Ghsnwt`>qVL7H70UYPGRe1FyV#@{2^G|l7avwN80uC5!HcF}8hemKHPK9!15O{{%mC3ips@+5GeK?PeWiFMM`EC-!@TkGm$wGO#G4Wd&P%@O!i<!s+KBQYh#UO9EkMn&aoBV;ECIVP^a={y@kO<Nyn*U>SfD|n}e5P>!uh2|o9ZJ=j#hL-ewip)!deK@#-a_t|`F9*73a3VTQvCOPO#>P6K(TMT>7|EcQR?d<X0;vd%!U6ej%}O0`5DWi3om0kdY;T%`wc}k+&_*;$^Se#;$&AH6`sa?C**!mQC8X80pILWTX$n=LDg?E8#_lQvS29h*n6tE$pc<IL-R4ahKEl<AZ#GWbt$ty{uLoq#=0qW8#o4Xj!p=}CR*4!B!vG8&+B*bA8xO7`^`(eO^KsR71b+uQNXaaF5EWD5r7q?CJN^O$Bsr(~AtlsSteXU?T-(OuNJ`GvAfztw_CD-yRM~}|WZFOi1Sf5La~nlstB)oL2E5p(ytg~NnspyL{0}n*c=^xCj%W*vNnC802?H##xQvKXOjyho0+mC3_5voCqL_!iLAVZDCS|@cP@ZCQF#N#AZHE5S2)$YTHJSY=If@K=b9n_i9GbFd2FGqL{sPHbKCzZx3y+@#=!l@F{umW{M-Ca2w7PSBE9z4{d-tj){r+BbaHk076TliCrcg|5aqZb;bpYqQN_0Ut)F!5C2p^p6^QYg{I5sED{C^`s*A~<i^fiLgm`V*u0@A0&S?Q;_vCkoyP)B0q2i|9)D79}InP{-$j5M!`Zk%{p(>~$In)KN8njifT^GP+(enNU_$TC~fYvA-ddORt|HTjseyxvCcUAO~$u!+Li@9HQ~+KE)x%+#vXlCHRf$JiBQc@fEN;IFZM8u)u+C`PJnf`9m}D?|JphECw__#(@F>uCqK1GH`*0kFFSDeOy2ghknyWPL$8zOv!m42jWis7o4xo5NtsVic<MZK)|P){-u-aGxFlo{%AgyVQFcftGrTBhYce+(|~q17wVZ98(SOQkd8#$m?7(b(*&i*TKb#yx_}@3YnFy=8KQHe5*A>3}0hW!n;7zGbIg8yc=Hy)Va=B-%fLW4c8iquagJ|@H)b!S(UEszXCHZtjKwV%2AIW+a~@|gN(<`XBfXKIf3y0{CL|pO=Ss9k}UU}GYJc+X|!Cy2mS#nM^{qWN(^JJSM=_c;-CCR57;E)>qbDpQh3M{85uir(NP5`Tj5wcAN~+kK4c<QVv%&eFkT9DN?l5`wOwfvE4B6{oKv^T9f!-hHrpe_Cb_c|#ITv52+G>`=c{@6a#9Q_8Eeqt^d7E^{7p$$Ks<)&2GYQ*@f<%(<|93iNPz}H-0dKjbT2NG&;jC6jf91X6HsH0T&_VRT6D-1;npuSYMInWw4oU6O_y6oAj*!I5|4sRNCLS5)9I}VxdrZ_@KA6S>7oxT(L#m-eakZI%>KJFOOz%(VG9YEwHz*3v<c@L8b3~Hz?;rps7(caijgS*X^*(3?2N+32Ivp*Sd=y&E+!DF@5>WMX~59mm2)Cyfl&ULk!CX9$_Xn|BdP#IR$o8{ho?Q(0-51=D1*;3ib6s5p^j;>7f&G@m=uK_$USQb4-B^ToH+<8d(WI0(?Sxiq~DV<CK`cdCb$jS@-5(wDIO|!|Izc<4V4UsKCCA|gCK4m7DPM~c_bO`mRAfa2T!E`@Nl?rdMMHlBn3I+$v8P;bs4%dO(`{R)TadCLa7Tly0NK1cvzK8D9|26dl|l=E0X!1yC^N20Gt0Zb_!EkLtlaz=&IMiz>7WnO@xKYOrbnG^x_oez@)zYA3`E~*-h-2&yXQmVdHML1jZ^e89eH`02sb04IhS(Shs+ck#WG;CIn%S>U_An%IUZBgiInrdwO9AzvOt^3CxRg!-NZMFieU84iusdE|NM9J3la?yM`b8%+e49U-bba?aH46lGNndOt1O!Tn5vf!ZlJm3D@E~)b=7ePI%{U)q>C;YCtSm(_^WJOt2dn>-&;qm)cB-j{d^kGcG?3E)@8}oF!lkFmL-Q;E$$MUqc39SeTI+cR^8+KaeXJ`Ij?A8PsuQz|o7Ip)7#?@cLeHEmpGk2=)d{g%nqTTxQ>GoP(xqyBz~8bic$b&rM9no?*`hmY}*&LHBY{z^O<2?0(T<D(VW#hBhdXzy8soI!aKE8z!|uAH^>&b$-Bz=0-nRR;IlO94=&U&q+%JzjEYA<~)hPpd(|Om=HoMo%l8?a(m=D(|4mWK$@xCmX?;D%M@+J`f_IEa`ak=I6x!^EM-Lxnt&Y0#DH~BjXj!7!wH`OYGZMEfw=WpvZH_U`O#w$D#DFY0_x(0+>JJ;UicR)Q5z*87yq$&A+S_br`~WlCBD(VT`A514M)4rf?qRl8>Bh~ld!;bq@=if2Cqvpi$;Rdi40H*^Fl)ip>g`wI^o10{iieHpdrz$ZvFhTEjKk$3TLA(|0u|z(nG5co1nhL&kA8lf(u!&m~2Nt2<qEG=}{}XhO9?^azjZXHLy-fqYo)r?xaOd{M58QXkB~!!7Yv&=yLn#QM;&zo(dE(q+bqf_D$xdzjo@ZDsF&@7KP!qSfwr{A?q4=N^xX_O3h9XGaWjwPo6;Sz!yslHkNUsC=)71*B5(_b^9Wf$piy5lpk*R^=W4Xi1ZrGZn4&y3?xv2Df!G)FM4L|2|iofepfrK!p3{yVzsOWb|>K5>s!4(6Dd1NitqFwp<1b*VallAG<S8uE;)`3q2x(n*y1uy-RdSjN8=#vM_QW~vhMhIuv7}NsX%h$gD7or9RL-V<6h)y@ttE###=J~un95v=BbbQ6UE)e*x|3^p^^;uB1^7q%=pA`wkQ4&Q7P*W5@fizTPPqYUo~b7Hh8N?G$ZV5961@vO3PUUUtm^b%M!PLh<oRI!47<vcy}-P<M%;I$5UcX4RfG>s!l`Wmf&awfQzAMFkBJJr{U3wAVo#`gc?63PS>4mKSTKI&*E%A5?SJ0q<2#v#+qd`Rq)Px??`l!_pTH}ZItg#hga+_6kzJfz`ioW^`}9!Cko&}TZTmsF+MOfBt8AtyTVt-bTzT3z2cRT<o8f$lP293FSBtVQ9|Q`o#a=t-IK;E(oIB9e3`AeXXh0`u#ttw;wRGn79tJq@NHS-T0x)NmT0Y<Q9?nZ9fVF)#paue4!j)XI1J(~bs)TD^hOX5cF}|LBjC5uLJ!8lNTcmx<yC<c2f=vjK)zZ6aa<o@4lR035bF7tAPlnDtj!HgT+buRJq{r~fA&zalp?ibTUFwMWl<LGJPey<f>23xX@gsv3kFPC?_!!GnmPt-xXN<@3IzxYs-XSgq8$&KClbF3md`C`xPQU@udwa|tKE0sPa$9FFNaA;Aqmm^BHV{hOX#I@2e%v+00=$ipjrIj+^1kqzkMY;@*A$OyRdcn7rt9D%)A@<WZlkm66a(17W$dVVy!V!Pyu5N#h;ZNY~e$MJr+KT!UHMU$F+}^dOu}W5&&2o4?3yF0d{uT!KlYyGB(_BMpF_Xwa?0yg<ET?eYGd4g#(c4si#7iL4Po03&)lAh%VXP2`O{vX(UptoZL|Hey!~RpO;7Mct5b9M6P-<mGBZHB<N_qaX}&IjE)dKMuupS>1(~p);^KI=5&%`BosWyIflUX6sc^G5b2Ot@x!}M&s>fkWt04E^Ah*;N<%QFmdc#(AhNrUq1&N8V!v+{pq{{rN6y-iYA&11U^0H+tXC+7PtUP7|3JUwJU#b=v(Jl3|BLTH(<o?h;nLn21O;2#drA}u<B?iVw%e1K9&CQC>O{ac@*)Tujm^BQ8G=e7W{nnC<5G@Sb9JKVz5qnLcf>F^&eOlV?oX~8II)2Mry`3Z%r@Xj<I_OGOt*nm!C^%>Gp0@SA(3xe^ij4~>cT}n55$SF{)oPzbA(J-elk%qfRNc4_Jey-;K*x$(%gTOA}ao9eHO}Dil;CRNYnqPQC^zBRL{=UD+CHV^mc;$aVjjHh!d5LsTE6+yial5{`_{=9TAFpKh6FC7(F6VwU}dN=4DT`-`r<O;0@*RS&@`^yP@g#4|tCy3&R@i(k`Rjak{38<f#I`DsfRsr}j^?!^Zb^$Yva3YK77OfLZg0WL!#Bp$jT7PrnnY03Ebeg^j%}IFjI?^YrEtyIy0~gD?N_yEK-Q`vx?0&BVx_&#*(%7>j!Z84@y;hXigW3>0ZnFe&>q6WG}b^0D9Dqjre4Rc~^w^09Zs<etHR&Mzw%GF&B2XlfGJ){fo{gK4N!*lNToZA76X1va+4(1X1Pu-Yh61{xZk!HuC@<z+)yeUQu8g8XumOAUY_-6Hc0lU9_>ki-mP7yR(je{Jle76&JX!)UB*oEDER#)YV^7ACb+Po%QQ&zu^rmmGN~Z6uB;2P*t8PN67;@F&AO5VAVmqZpp~k$~yV1iAT~?~zcv^xqG$&e08q<5=LnB4e`tuObArsI}Fdpbd2T<3A<YrOM2SU?L-4NGm$8q+kAs0<J@u-i!c(0f2=aesxz3rhiz&Hs|)3G_PZBaEIpY)nb9YzK}82*AAA~Rz{GK0E!foX3fyzgL+Ky4o=n3Tl<D2DP09aWgQx4YVXoQ7!0<3TArg`iZA=FNMs$D3)~U{gSBQ&=NDpYyisSbDtp!JRi!0KrHAp<PAT$CNQpoZB<wNuKqQ(FnBXdlFrR`LQR<V=nk*5>fjmKQ$T_LjvHVjl$eo0H=T0SY71M;-0W}IOd^d0K?7N^XG-O<{L|Kib!`qN}&KtZlnBZv1*QJTL0a8{%TwtT1K@^ww#0nV?T3g3Wa7)o=@hz}MUY5euhhOU3v0)v)>a_n-q;+N%8PqOcfkEhDz9qif1IjzifjNU5Y{!2dMoUVy6qS!|U_@nD3yWq51zDC8_-UNa7Lu}mR>e4MgYtqzj;oB|8W%29bm+=^1mlaTj*o_EoUBfmMra}Qv!lweEarz8p67TC897Cmj~H$qmUAH%zR7t0FSy)Pa@j%g)Qpp80J4Vj-mnMr2bwhe{3k}1Q9}#KysRs%q5Q}^O2*-7iN#9je)|v<&e#3rV>-Q#oolKJFf33gc7y36#@w3@PA{)b#bV_k9?ts*1VMn8E<)p_9Rky)h|`(}%`>!?k;bxQU5ejRP=wL#&-d6=lQu5(kgzhmfa?~HX9b7VwpH|qc==zFqBKJ~*<J?xiNEEOwR9GH5Exvl3_Iv+EK^wy0n0RNYdagKWQ<50Rido2ju()_>2ecc3S-Tv8DnsAb>=$ofOxxZ8el~d)1q#w_Uc=cc2CgM*Xq)mU%gdSXEoJFi&VC&W_1k!f~Qsm0xUu{kxGy$tk9mw0f{@RA>$OwKob#69-%-C8R+dVZ%Clv+z^{9l2n>rm#Sz!8Tc3q7RpgXFZ`PO=s`k%w|qh%9H9m-YRQMjJmNo1^4_Ul0j){JYn#B`;=PeJ0uqWhOSh&Ak2rB)Isls$43nX5-61}^sfZSetknGc3%}OH*iX~g_+J*lxuGl4#O*-b=o3xcXj`D3X`Up{@(}Hf3r6#*G0#Q!Y=L%KUTqVZ8)#?c=e8>JC!!+gZ(cJT4DR96tu;j=7)$b<wIT6m@{0VEaASvJbV2_-&^*EYd{!u;9QEqeNjWf&VhT{G+JUF;?cNYvGLxwxf-`5&3plZAs@9h5-Lc#8DJb~|Zg92+N8F7k&*0mfb_<STImsOevx+4G3g!yCIi8j+1>u9T{OGsNTl>0``Kr-!bAiFrG^pI2vkQ@&A8|AwZgAXvAqgY%hvnQr+Z@NeOB07^f;<$BgY5qFM&duVl--zZPHRM}4QFo6oN#UjCRWRJEIQz%or4(Qhg-jHt?sQt%KAnqF~az%0SiUCri~XrDuJ*shjl;{spb*v@5FL8%NS+=HiQlAd(F_JN#v5MRF-Z<d=9Ic0%<(VD7S5OU*NXmS$)8%Xmtpl90Z_eU`l}|W>&>-$W^N82woFk!q-C!I;La&@pU0emA#8KV^T7djvE{eCW%w15F;)m%}=WW(`_>S?1Wgs>D&8t;G(z820)c@E=>r`<g~oFI2$paua~07uLn(l;nFwAvOqV0k7SBLRlpM5u@DS|;@zFT)2X1%B^Q3|^DI0emU0PH=2gnATjK?~yqTT$cFX7{u6tfV(`<oBbMeRl#i<o?M=+!hyP~zwnKMIbW@|MDOAQb5sG4bHqQ*-^IOj%~&|ex2MT`v-bU!NycnB3=Z(`S$jr$WIlr%{BL^OA*m!$Ym(EHAJxQ9@PG#9Af`F6GQ9QXtzKTOKx@SJm%xuUI8<T*OyFvizN2<SbJ0>GXC*HiMBm&q4~TbKshMIY9D;s-UcE9U$#u7GN8&#0^&zkQmEOg9^t26m_)^_`~;En*V+{Yd}G9No1UCS?9(rF`7KfxrIt+5|usM*fh|M<c}}^PMb@zY`F>z$t^!6g$@1!`dFPtwkIw7c-gbv;k)86B^md9^__8e<XN<^0rukb=F_mPJX6_jEpwP-}*57;*0dVzeb(8Od_#CuK~3qpvaN!Y*(!rITX474aCSuTArLz?|f+@lstJXyqe?D*bX~VKLX)Na&&2P{o?QCg2zhX1twVV#V89(8Fw%*y~;QwKr@ttDqVcPm74DVFLx5+2Ea{EsM3$yP|@QkCwO-=zpY;K2Ga;&tgsftH(~pT&wtHhI1pbZzO*9e)5+-4I9R0}dDTf&2M!NPk)`hAx$y*hYTCw=fE<R_nn24BV?R@1#hmdc;@HOv-HU6ta}{NQB;c7Tg5!QjM3SXX10njPdfX;pm=W@voEIp)&8yo3@jUS4^PshCHWXa}pdB9^_}>XcyQ9jy8w4PIXizKHrbN+1-C51>whawlf<pl9ss-67Ijfl1t$5@XU5HI+Zpb0hM8y<SzOo4X5>a&u-vUZbaj$zo9RF#Xcy2Vjwj9cv#{^qYn#e7aPbypVYDSngET09XEGX&NGsOk2c6GYp2ax<k8T9CL?D*fzm$q7{MF*n$wt3~Hf(&i3PgPuOv9i7=svwT%+|G5|-&$ZYIKA$+-N2>fu|3>0K-Le9NA_MPMo5V=`$z)jx{{8?(|0XRzf2eQ(tM-O{R08~3^sSVP*%nKe)F`LnF=AZ$1h?r8($4XF65J;CJ}hX<9&3Op9?uYu?89pjF^IY9fAu|P5ZB&<9D8H0R_`4U@eiL3<XRH+tdkB2Nt+@a48kDwAmmyN0rCUQm&>|tMf5UP8Biae1u__;MwN%jJ53$2mHdP6b$pVHCgQJvMCSba!ERF22GGIAr+#F(<WJx5%3Phkb2G36i|$Tnsg0=sTxjt%U@pzku&gP!B@E@<i@RVG?HG{^B5r#nj{nrM(th?TPQ4Hsl|$Gj$$L(>DXEN6v=}{m@MK9OI0SZdshfVf?4%_1d0Q)!M0-n$h?(xknhTs+bzIyJYOk@tH4xNmH^h2l)uy6^g7rmg}|1m7?sjGoP)=_KX0<lp6t#D&9(4VAI!g!1Hw+5Pm?=DiSH~NV6)^R`LqQNvHKS^;o^&?LqRi9;C&3Nn^wf&qoYMfw7aO!7$gLD2-#zwklq4Vec}RZqDCd@*p18>FnT{%<P!MNPM)Oea4ZO9k&yNj#m0Xw;I<VTo=3buI*wC-MsRNXNF!NHWq`&_53dYV@gu;d=dKSH{vq}hc?m<c*pXRbXdW5gjcisV)uELH$j3?Ar)7L1lma>8r=%|7-=B2nx8-vBvoxyNseguw?161FMel48W8}3zLjMvpk4vdaEF*?^H8s;Q|D71QEzTRd@Fmoa(DQfaJjEOn5_ls^P>>Fo2wtl{4S<B24L&7E9-d*bh@Ce_X!86%bWjWvzUjKSA>0t^cv2s~tWHB?GLHVJ)gWCmRT~}SfQDa_Fv&e|`cBQz(B*Yt$0r~khaTVG>oGtgN?HSn3Kx)&)L_?+@o?Ix`Jy?w6oR{}+eV^|-%FDOeJ6+(dbb=znt=iq=moC(hh?wXzd;OkZ<sc32I+-?a)4$2eH8_YfMyU{1K?M$9L4?MHw|9z;dW4{yBuUM!^CG=6PrP^?b?vlVsxCX^J#@4NVn{`2jJ(<-KdqVT47lVm3DJ(P>XKv<&>uRv!a7!x>*meETm{)K<5C{Zm%)D>WtuPl+*j3(O~6uWITvllP~K@!+LChD!&g75ghUD5Msz*qP$2~5XZGV`lPI!9nM|QP_#6zfq?|Yqyh~<Qn<65fWoy2I{%C&6xTy*m`FX_L18uLciNr9svJ)?aqwj5-Dmj-1k}^wZ$28mWVhxJ#~<3UNeNXDqcb8X(*p(}DF>)jP3Jgcd;b4^+NXq7Gx#JsDp{IA^kURVScaydo{QePVtzo5|EsvmwCwTnXPaA>0P!Js!ZUOw5sD&%BoI3esPp71A?n-z9?PE>SAlhl*1*neD0z>qk`Sme@wQAYwM`t#6)J0P_PXB(bnuAq5r}dtstOD|tGx&LZ-44eeMar2PQI=R74eMHY5vFFWYh!-?tP5}B*-&>{b>ZbFvnm>a6q|$CGYX++B3;xBXghgyXe@IJO<<|^n~6`OoJ5uV*-aw4i-8>*k32Y*P|a<x&x~MjdbWDBOrm)Gl`KX>I&d(ez`_(b+U40!A)-LXUu%LgD&MDK8!AN6w$d@{+`MMsW-0a;9f|>knpi^2Fm_Psqh!{Q`AsqD7}4xqJ^i>t?K%G8&B&cNhr@?6WKixW0_U%V?SwXgt|(?j%_2&`&@&?IIzLQL2CQG7?bOOI5iZ1AcJ_o@ll72H?mttl<-mg7w^vV%HQ>Z0zzLMX?>D$YO9nj0Tt>nA=d^0cwjhYSTr)8(d6it7;KK&IrERE5P{uS!^lL?PnW>g|51pORz?C_6N<)}g~<a?A$A`2#e4($Whf%UN4}$rFpVo$?oMX#qF^K1!+suk%xQ@rP&Aw;Va!iLySl2DkH=g;ykCjW8Z%c!r!wq3=JqaKT|;h>Y>B7a^l(kTxIaWM6)y3ufmxJXF)dn*Pj6E?k%!^n5yNsE7SVnMvfKW&0L9wE;jJt*k~1+cp)Dp~0U7*rYUcT(y08%3OA-pQZAl>nz_r8hz^BLsV~|3atHt+I!5v{V9y(}Q8LKNc3`{=CCZ~Rb3B6O~!4U$Vj>!*5W>COR5=J;Nu7UHOU)bC4aC>ns{gO1=N|B2;`2=8=zm*m>=KSP3fHXb9l!&)-yziqE*qX5ZU`f-}Jeak;gFbT+t7(C6+7tiJ@&xb^R`|L3U3zBDnM#G!QU&4~!Q^o}^+@$VXmTc)JtfsYRz4JlK5~iR6Y+gO78C4WYH%9jOhAbkpz8eE`ez9vIf`v)aboyHnYJ9XFs_#LM_GZ$;Kv&~j!zR0;}m~pr-f5LZD6s7FNiMcST(0*$TH{DsmKl%!YbqHas3g0fPR}2lkATqnWLKT@WNvE@Io(Pa_`fSg{M=DvE>X&$mS+tiElF^V{h}&kwk$>+&uVZ0C<CtmTNiM^u`ogzCf#V?rjZ>UFv{JeWk*i2$GimyX1LHUDkPQ-4vkE@TLd#K!85dJ*Y%**rv{5W@p~QkLb0S9WM<d0_Zd>UAG+?V~dVsNjvm$_h{MrG}reV7&w%%i`)~r2D<W-c@0NA%9mIw^)$7PEtx*3^65CggM2?Pll;&mQSa$&Ew1+2=fgpxq5~`pVgE<~$6G46$z={&4!K5p0$}7yMCJNDG4FA09P-f#ej#TG!XVau;6nN!XSSBVjTSEs8n6}E3*n6%>_%t>C@dR^Xvl$@v*WsSC6_R{%n@$TNnVOD;4C3*C=)dyNAYTI02ns#lQIgil|=-Se*k&DEau{PnIu!7=%|(I(${e|d{92ZDS#Qt1XCQQ+hMxyN6A_co<!VtccoMeN=7M@v|?BkLF8HOzjw~+Bq{2+RcYPOzfCV}Cz`OgxJmPLg(g24H=~}k_(&&hE~k}aOj;&^Zj&&{2xO6dgpHUvjUci-e^|@|4$zP*zFa<na|Ied--&LlhEHUBhGsxK(1-Jf-t$O}*DWGMQdyy}eERkHJzmSXB>7UjRuu(;F&f=F*^3b(4$GPV&64UfLmJ{k)?hOmH)4UM%wrKMf;_0~m<s8}J6(t}B%z~b3#ojX-F#)2IHXrc3Fjq5^oFsm^j7V@5wt~o*l049s9fXW*5{x2pEy;gfN#^z2Mj!;MBq^kf#NQ%ys3G6DeWRm-jV9Rx^h47i(B6zrCJlY`rKY-Mp+i<T$#R3D_sht2EF|0MixU5r_ao_fMS<CB93B<Z90oVwr7E`Q68c8Bves<mn$RW4TCHW8=`Fq?1BBEoHbO*v}T%tnp7E`?44?O2FX(DPf$p{a7#NFj4=yYIbwy$xcp4P4w3Wbp-F;dg&Y3vx>gqYmIVPesxXFi<v&{&NlwdT9d)p7SZ>Hk+LKu187jMqwp>s(K0b!JQf{}IT#8IzPjOC;A!D>vy)y^MoVGdc#XK_e4)Mc$zU&DQK2%l>>Tn#`%Pnl8+9A?p_j>QQK|>)&itsy?s0(5f9C+-YeYReFONmSs;)EiNVrfsop&b>px#AaVGQ}fCgaWs=QVwQ8q42udLy@HV-;+3G7fsnws}v%h{sf;z92F)M+;zUO!N2+7?_K2b&m79RSZrMN@;)oyyq@zfi6q6NZ;+8Vvp|pmu))co3BVnYA>K&+i2<Mn(CHk3%5H*71W9$^&e-7H$Jz*F;Q&~(k_ykRh(wX#--9mD2Q{qaqPZD$6Xc>SI@dj6CYX#Z*D8=<WG_?-_+!zZ_>eB1TTwF&f|KRZe?yN{$8g{iX#v^!AYnhj3fc6b7sU70fG(9XAx(-`!CRC!Q22+*nTrL(L*4%V<h}6`j3sMQ*0E$5a;TR*JE?JYuDjYDDdaalV*PM+_|a3A{xI+z@44a6iM-g#5p{1ptK$)Z{0f-QYu;tNSgYb($jjfJux-oCCg`C@MknvpTuoJ8@Y}=b-Od&PX``M7**Sj>&S2l(_-S>hs7gEp772wSH=B4}Fo_FCnx3`jy3SohXa6grR~}a|rgGArM1Y#)Y9K6t1yXW?3#8Ln0DbT*MELVYmGfQoGHnN<NP4Ei^fZcVAUL7&eLZ&q5kyOasbFyfb|0-_;}6~BMHXj}Sp-2R7ZeAQ*Q}yN)Or?r4K3rmrI45CCCQ>R{oo!mtdf>UdJ~)9egc=yp<Iwoct?4&MZmW)PehbqgmUlDku8smv)vLmHsmD)_m&2w=(9%&@VUWyl}}+z9dtLDDuMXaOLH4$1-pD5F6GxyvSW7Mfhv6O37pBhh~}z{8Aeh7%JRURiO)Vfa_nN(ceWuBBJ>?<buWrj2J9!E>)#PBBxGZwIY)wsgfUHtB~_-1Dz}4>P0uKuJD}enk>~E-_ZKwa6%tn`__NnGI6Cxg<Oc$v#%<^}8KxW?JeFs5v~!RW!rlY*>{xtc|G|-kl)BmiaO`d5<Oux-<$o>Q|HpX^_$xeK0e827!aKtWtcO2UX@W_uC~A%X;$;luJ&ES9Z!D#F1ilwT{24ya%#J!ytp3d4zOnvbmL?V$-RhP=>W!kmIbdd`r0fD8umV3YtqY%jf14-}w@z=CcrQ0RW|cJGG9ds-DoM&}Q`yP@kqNVLA;~wkpF7M4Q$=g~k;*%S$5f`CeGxD-F#;J~bP<LDkyI;k_?#mLuV*d!kMWU+BR=eeIKySNc|{Hc4`Z;Amom{3F+W9C4t!xURlsniCnc}KmQXaf+<?&Z1xNNaU+gKvU>Ee?U!O!*`1eG}FDf^wMUhE0>YJX8Jd8|Ff00z$!6!1A(hmfTC@L@g9%*LyR+ZO5BN7#07j#$#24R{ZRUX$;q^t(ABR0rnO|paEv$J6Dab#-yr>{g#PNMnLy?Kx%geIsP^hVXxoZz6Nfuzdn4k-e9Ut%0gQ{4NnAT{OQ9k`)409}e#R|GFdmn;#rS9*mLJ=fEx#vI!ABDF=j-xKO%y>U05P*^SG@j1nDX$1<g96{Qpnv^d0npOhA&>AF3W&#-SKvBWeR7dK*P4k@9<fw`U48Oo?mwo==VA;a6SZ4qJ$P)rKlU|@V9hE(?OVvF*Gv%=Ci~V1njK5OdF*n8>jm*)nPDeRHSEqL#iR!Ko^+^NR*0o9Y(FmPNvjdW*c5D%cn@1}s^;0?0#X^!!0g4+LTQGyT1={$ze9<-;Q1I{x5__EBF~@$VLo3@VGp22CW26tEp#svCcMy6x$xCmi<plOYT-Ez8jutwaeIM&C`~t~R{7+ju^51Co<!e~r5PJ0v;I^?yIG7z$L_O3+Zrc-3aG=v(k!0*7Sj&iFrx-M%`Z`-1+gc72)M_3ixF!LM<9#a>3v~P4V=!Cq+(d3s>|@>r5y+!4xLeS-ipM3D$n1vGF)N!(c<M}A@91J(wAoRv1RWf&*uArZ?Vv7kg0scB?qil4=$3TXk-m&u3IjuZLIcYCik2cMSA?U3-IhSK-@2HUS|%MskkvGsl|7V1`P%cuk0fe<0d9EyW$^H0N^NCkK&($lyR`-%6`w}49hVIOgR17={&ThJeOt$b7pta~_J?PABA~C6j^?;uGJIfZk!oeQ>oBH8?o%wHpQKOzHL@Tt@;jD7-|a9UW5I6jOFm>ZJ3<-7ylU7<O$f6;`_p;qzLUA>Ermis6ps}9tC+LJQ-$9ETE=_h>TfC>AeP`-hw@*sDZE=6Ft%_NxcukSSK{lwb058>nXN9#5>lL0fD`IAtT-vPLU}T?_4@@p)fAT=Iz%|zz%YW~m^;64H@u_oZ&>xZyzNB!jubLehJ|nV8xjJJV1E&!Sb?!>cY3H@z$CD<uAw#vzzz}w98?#KcKR8}*+NdB{g^UNLy>kkXmF6zF1z-ULg^k4h$)l{v{rwJO~3*QI0N={xdCJ@{Ee0{H&S_y)<>BMW&IJ4{{iBidc)D=xor&z`MVdm<K(?DKt>b{A7CaW6-hy8)-#$)A?tVM`5fhhhfQRa{nUnl;0Qa8-oQd3Vd99>LG{`cYzx2ya^BaOG+vz<&0XRPv%HKLeUnX_nX=AhY~czFJPrI}6jTiSUK7q)2<ZwY7^88{6J*W30QGwc`6Lq?cOHXsikZ7I33Fey7YckR0AKF`f4yE_-=rtHdHj%@uTQZ<EhA0L5FXE=VAqk7#FBI7z9Ut<_I*o@U#e$*UVaIH`S&XL)qhISPWd!d&WNYfdW@&5H_p`%!`0d9(xsq4{5@8Qb+1!3&ny))!Y86igIUQC01+$f!j$`-nky}h)td9Wgar(LxTh?H<`Fn%O0k!ADenn>aD1-1n%cG16r04_N+uub`e??LPoyxdHtO~2t3suI^@UEl{6YpHx~nyZKJxetsfnup6$QmbTKJFu5t`Qu)l++@e3b(|4NrxJe{$`M_n8_`Dy}O^K{!9QlWmsJXyo!PzpKdhrH+i_nJ*}^aObh^=R%6FH|8;PCdbovf`OoTOfH~|F;0^A3w#T));Sdp4{2BoC0Ix*PL?k5I<Z?hPLQWrD68(K)F$E#=cf0nCb#4((elA+xvbp6%R3|eqY(73v!jJ*p6M<|Lt{`qg=Zw~*jcgPT_5yP4oX;0a(609E@W?A5FWHm&d+y@>q@4tF{ZhJu3FS-j4_-<8siUKe_=;Hm<A1VX^xafhnJ|&iYx_!D~CS8ch!$^XQD|+;Kdc_1muh*;1f78=vr7Td0-Uh7>Q|sbDpJDh(2y)Dg~n5rQ$Jj2EFQp!T2DGLb4HGgEq{YwUd;)8hbu0Z}fhx&uKHQ;=QPHTgYiaLcA0uThZJB*D;M`U=n=j*hF&(h?pGM*>yB{Rnu%&VbI=L<x4DFxo*8`!pGQh@zKD>9;h-X$H}Y0O9BBjtu)J$nlUX;$$>SER#b)fVsnvzh%fZkwOx0(pIGBmTnyE$c9i<d@CJ$`g5W)~k5c`c>`q?F+X;u^q-H^{$2Sq>D~5sHeySfes@+4Er(&qSan@b6GuOL#oYCZZ601hlu$Pm5_ZjSpY7K;7g%o#OFqC*#7Lkml>UvS*#>xy+EaWkFT!&XI0Qki+H{bwMr+a?d@dH}3t8!}X^@FQ$Enk814lM(m+^{M8>aVGH5Ovb_P5o}(jjAhx5C<weWN0wkA;rY|+G?5|RErm&aDEk~h)r!l0tK{S-qF)_&NDZ%dJD`a4u_6lR(K69I}0(;g2Vcy!shxktD5w+o(D9j$a(fJ7I3BD-pPZQN0E(47|C{YqeR#v>c-dH@(#dPv+`Gheztb0O?4-ZH=GPWs8gt_komnk7j5B^3^t<M8`3(fO8bNdtfL)dp?VJ)T=ELIm8_O(a4b7k;T&#>l|IM(a}Cz8e7$H3F6HopP(}6@w1yq<skt7Y0Nm^y!lNV?1Es<ZeM3?zz%P|h7r`*H79H%~f}6i{xJlDfro95$I<m6k8;8OC0;J`pF*oPAv_YS9fp(qpMAuFUow5OW%@k$QB!hhbFX~@Qe@A`Xu^DLnm_-HJQ~~xq7sRDsw;&EyOB+h;kl%*VhBy^PlFR>inG6ULes=8XtJ<wv;yn(4;Mxy0Az}Ay=(p0&F#Ot_fkQqJXkYIWD^#Kl12)_kkZN_}*B!Sp*5EX>%z2o2ivjlDa8*7+!#?AfFbE94L*ip$+No&3?4rEgX(a@D-is5Ks!Uh*{XMx-XmB<;sza=;hK~o7Ca3O=RT>eir|pTA068h3y56-{_r*rSiIc^oDl`dOk$7P|j%y$IP>Jz-n+L4f(sUsVTaGNOf7DT7He^(U<G3^DY!e5pMnitm3m6^v7De1Fi1d(tv~f0)s$I+YEiuH$+Q2}4UJ&88W&i=Z&bncr4cOyBIlx9DEPg5M^w^m{)+}q@B-`*t@<0Jm4(e@;J$U?9;wbAFF*1vuS1oaOv}s~-bO%CTHJ&gt%n|?3q$s^U^CBg3ULI1-EXMYn*2d2cE4~ED^4&1jG@+5H51EZM#5`E1MMUT%x%NIQlZ%mQeP7A!DRupSG&SP|4F&`4zIb`DNSr-fnHQw^17lPEI36*7Xw<-b%pp?&G1=zr11n5QdhPcGb(>?{esPX|p^kQwrwGDPD2px)n2_)h1_Tanh?$fbOzZOZ1ncKk8-lZ(NK#XeWrxr46W`>NkA74oQd;~;qLU}F0{cr)l3J!E&w=*thP9D>#Tjn%IHF%`cPEf1@{048+?Xvk{<M&LL%?(%C%@&rdAM)q&5u5W4qjRLt{e0#dksGR00-$w&l<KhP7ee|F<-v}aL1Q3Su2+p>4QO5uo43H9K_C3KssNoaULK@nXB{Yjlbyof5>hGb0+Ob)cn+2nrbbtk@&r?9>$BxKS`2rAA+YEid*u86f>1OB8-R@$ah6{pU|?knZUGFupm)9VUmBIxO8intRqo`aRao=Lvw;@ZNeysmWT}lj);IFAH?PeONu{Du)Q)80?0NON_9@B?*J}iRSGGSR?zK?f$E5Skb~V#5IddsiBG2*39Tb5qMDx<?L}Ci^#*rqvp`@+kQ{#NWA$!tEl}ONq3#euKppa-p;>kIUss2`hym(+D2fuGj<Gd@#z1LgAjfZ7C!Z5qdQgW-Mf{0NB%3`z#)Ysbmk#~F0Ls3%uXGd<jJkil=-dgfpx6E|?Gtu;YA6H*?K(aCBq<;i1YDyKr#J(xd)ly?<&)<SF(a>gy)N7krrRS2g5dLFmPfV_G@z?*9i5U)Vywqe^VZ{QR*#7-$eSI1F|<HE?00k%X!|6#j*j-szWg;f8s52WVk+*OeHJ^%W1bxI&Z^C!`Tf$v3G{}PC&mc$3_s^a$u#coSFAIRaczZx8m>LXUEPEtP;5g7KA-*#09Iz+s&!YH{=K&X5SQTJY`080;nht^J`a*`ZV3ujU-9kmHO?54Q+E81|CW99vx!}7*zf7(hI69!SI>{3n9=)m2R-58ym|$G-3E{&z&LP_k&8I?9mV?$Fw4C4ZtAgoW0G^Bi^Z6MmQp^EQB$LtPnzSLr@WP_@o+9!lYDNX<6(>a)^b}>`6zJ<AetL%;^ng-Qfp_V$Y?P;&@rD-&;JZ(b)uG@skAPhVfe0en{DzM#(W1v#e}4NksvZXigC_ecs})-7PJ*rc%;KD7w78`JM+i7?_W{?G<JtK)khdc4Uf#6QW?3iC=+^=M%RK5qhD1<na#*ZdNIiL@9j9(PGE~6T;7II5Q7F5Hf`~og0o)skm3$*Q5?xyB28dKU&-i=szY5vw8l`hha^Wjfj^yn8NgH82mkO#99?Yn%yVPFP=*YC6<1s7%7xU3I*{`6!Dbzdd?R~>a%lmQOJE)EC9EsaP7xESrf^+Z5)`1})1B0xIBR$D+{3|f1~8GG&G0r!!n_+ofc9qh>NgwMkS{$i#j7LgZh-m_!oeLmf^LE=$0@jI{hhs6>`2H^_Z_)`w*#OQHpuJSMUzle&-T9%eb5hpQ4-SKwUR0?>LVV>7MYT?Q2Pc>l8LavA!&*MrwPKR+*pY9BLDmUxMwTw!=1i%*Cor^>60PErbMOv_Hz3s{f3##Y3mhyHUSDmqfjLZ4<L_)|GzM2t{of*Ksk-TKF|Ek$W7NA(am3vP1&OR!QbP4vkq^1gh|}!p^Cu<)-86hFPeu!_l`bn|Hj?}Q!NSMJZn=(b3-b^FiZysZ$Wnp@@F+Bp`ac&E1!b-lhX;LiX?xu*aPJ*w_SM%y+GlEwUl&MF=7xzI}fH31Nk5q=u#U1bxW-U!2Gi-Lx0Qy-a4kmB#;D?4_rBNU4^R+TtiJldkxfeboSGj30-Q>2>o;Vb(Y?ct`n?2e0XYka{p2zrkWOEIo2O#A~}OQYCs{aiaT-;WmP~1NpX@rR^CP5vU7uNf_<&1NavIFjxc8s9chaydw3Y|tT^8%G0@8U(zh|bgLztfdx!iLP~PQo#tuqKjHT;nIq)L^8k5vhdmBp~>YIbpS$xHdEpm7?jOI`cmt(s&17IZo#*=JX986{Mxeq-SN{vvby(w>ezoQov>AY^Pu#!Pp-?eglfLB@38bq-3ZxjMzQi2^@UfKTug-%daCW*y3MH1hpFZ6M`fUOctNv8w`dPHc=0V7pb&B_s=tS@|UKqTWl852gLo6X$=X?ez5RO$Fn#p(%&yHCWBZp%%$0^ap&-nVa$3Cekfgx(MJxStBQ_Gi!uDP92uBILA=0|Iu#vx2VahDpdQ$SU~t5-#(SUtv=i%6JWo1H~+cFMEetDP<eyZ)AH0a6Xs<O!%1!oV4y08FCy;r3AqwGmUoL%y4&3nH~uCc?x*)5GP8NS1@AUB-hdM%fNEq9?>4LcTq<MU6Y5UsDPjty7BH(IJbih#6&#EV6=Yulp;8pT{?=_FE$sz5K1kBCgdJ0#QBt29Cs&|OgDV~IhVM}T~)e1#MF?T%Q4WLm2;j5N0;umc|1mAx52|X(Mqp1w(<x*0uF+U0+IBM?DoEXk@)?G5Iafkr-QS^=|6IXpcY8=*ksxe!r9O+@RQ{_0^UTUpr4&{V+c_@$x|l?5{|ngow#{L!E36u9K68Lxi)fgaEPR?Iv0<aot8~Jut?TlPi7tdq?=>1f%neIe!dS4xkK#e5>b>>2_7<#4sIyX8M7OPeWI0yN+9A!$DfAYL-LX?<4?n(LPP#HcIg+1$GMDqVnTb<g#S;lX^iI>N#TEIER$KWq<6OP`KN0OYH~pLH0Vm+1nM`R@~EPH^)FYzN!rLNX^u00fZm`=U<5+4mH*?UWg&)}VkIJ7@rXw?P$k?NGD*x=^)$HF)Ny0+u(9HgXYb83m2FyaB2?Dw2lNW^09Y594LERW;e(mV&^XDMRnpOL;RyOwd;u<z+Xmh`Yyz`}F`k<Yw>#$<f`^C%RRb9?iMNYgN9#?Z`>Ti_ElF_Y!oq)uzMI8Fr8O01W9cI!tpqB40tK{y)ee_355qD=p=hfa3oXslh5?Gw!%`NIM!3{WUFc8^zT71=6%#l&+=t4H*-}w75}=;RKNels>NJ{KPs-VTe~GbMm)>~}nF3oEI(mLfT%X;qPFH~|NU}X}-*{A@tjTYfGP3H{M1oz*<$9J4cOQ<k_=r6?=KxD`9p?y_bcRbYJ_!svK67I*;4KhQYY?J3&J2=8F4?9a=ZOxL;wao}D|23zgI8jl3&m--l&ex&hq;IGtVuL8X0fmO*{#cWx_Y{v)f$Lu{PiN~%!G9vTE{(3g^W}=3<xvvt%hoA7~w#wihzFx#jz8+r&3fGlm}F+(7Qsnol;EoF5Cq|-!+3+Lcj#*Gq$iFUH$~r1=_&a8j)Z?&D^POB%n9BS%(Kpag#5vl8R;r^4o_Dl|>C$F~fSO%?UcDm{BLv6$H?00@XHwKV$$5H=p9bkcP2tV8{ts*&$*Eoi?E%zw__yy<yw4A!0S^Qmwc4Sc;FxtZRDUS7rTT4_wT1ByCt(qMW+~xkV17Jx-J`DGPTev2Sm@_+p)m#C!KX+kR@{HhTZukW%>!UcR=?KMuoBl5o4q8Jx$lM=hbEdiN;GdfaC8qAyjq1A%vjuM5&tHLq_S^Kos+f-mjt2Qwnpp}wH@F$CGg2si`XtngqnvdjdV*qxuHvn;wp=^9+3QbtJzuxvt>@B$m#8=3x{o|m9DJ%W>G_991xY6)mU3C|I=Bb!JBUj?XJ$^`Hk^jB_WhMW@*m=x=O!ak{`955z*+8XH807N3x%|$rR6|#0BFDgI@@oEIS1{eQ55TSmNq)~z0Tonw@LY5{D#;O4dJqjMureMH$$vI!j)4p2!k4>+rBF`g$rxy-v{~4FrVF#Y|2$ovjVIS<%I@FJ@aY5OI+1;d`1{lOw*h&O%{4ts5vD2MtJ2%L^S3X(~y4po<<gDG7&Ac=CaW>wk_#0Iz=#=$TD#$fXO_#zawdmNAQhraI*}3H8?H9?($?xsoLI?1=n`bN?Eu#%5raV7SJ8w_FjUApKCSmssy{n5=uaM!2L`>Iuqo@X0!J!|RvA)p@ECin>1r(UEQ}=NY8@jQX1N6mYdj<7tP}@{aRK;)G<cJUEPuAEMkOn({$Uu0qGWy9^9O{hM`UB}{lOPI8n;?;)=Fw~xAXY*sg~;JzPm^YSyoRqe3dINvh-t?!k!9wgl#PaKx7Di$IX)wNt3*@RHyJMU6wtGPE^;r%wlew9&;b>0TL##=>v}BSMd)CVIX5j~D1tl;<uk~Wo&=xMY2EJ@)d_!)l&D_}$Dje>y|}W84_j=F?G8t%3bDOUpgJk=qJ-A5CUuPMm=xX}<VOfu5T}4{cTQ#Ld6q!0S#_{q%P8kCi;y-6WJXC;4*{BFOeR`VjB85SV1|$-N<_dN!hr}@`Fh8m6-`)O5S<8Qz$Eas1pls0!fr`%Ke?Jw{cIq#IH?>48H6G1SDV|ziC`cG9vqf;p0f#p(_y;j>}yyYD85Sj^JYopKIufM&g_l>uDGF#s6}((P+Y4v<wTpp1rM#SK(jDS^;44O1>!i{`LQL|=BnAANDz#wV99f%!C#W$7r}m5D%8{!Jjlzqy7XjR5=4n{WDp|jer5{@5P1>XNUsfuX#J>DFhVb4ZKI<!p@Ho5@Jc$_;+d*2LT&1qX$8)3WKNQRoa?2?0)K27Yv06HfgB4U#jNx!%s?q^R~nzNtjo;;U)3EPj5dM<V1|--S?*P9?7`e3hc(C>n8_u)c93!`EvqT~f|HJC_ZwKqp5woEwh&QVMve;zRXD~?3m9lymy>+{eTVKVh#_FFnd<x%rcoxYDDYXY&ZjDT+*B7tZUFL2HmY|&Oo2kvdGheMbW9Fr958g=*Tec9j_z#*yZVe9Wl>hvIl|XfDS5TMl@$*m6NIZ=I%;A5QU`{ETlmqkA-;e&Y)d}}Zh{8ll_^<rMl(IadCN1nnWt`d*@I{cksAHZ3YwJ-BBqsI+f1BmmbG*+k?gwe6mnx3mW=5`X#zvC2%bypG83h9{xw`I9NQ7A9#00YC21*uI^#%OB6+r_5;8+Ch;KpMwV5mye*G<`2tf9x)b85LI;ZG-YEB2ISeR4FoyN+k5AQHJMe$JhxA~I4uX?{Oj2Bw4^S25g&hCQ305}X()zlC<8FQ6u*bT5L73<|Y_XBDVanMeP@efeJHCw|uaB5cx^g?bb(cw6T`nML{P+noz{`lbopfYtnQS68Q+w=fQpvyKGI#1$8w2A=cccho%wFI+$o{5<4PEvWk(^UUt@jdN|prP#WtA%(W>Z4*IH=){Nas_}+Y&OG0i5;)$QLGS7TyS!pc%uM8{0Qhm5i*~zk}9AK#7Xp|gYfR&p(@}<R~ixs9Ff=_KSaiyomFtM<IDP_fQhd3riZWs{#~{R&ikM&3YvdGPIke_fKUG{;?Fi<u^V@W2aG`RtJkv)$3(8t0w@7C@|k?E_#+(dcix!0i4B;2H2*Ok`YJ6>+#tUeD=6WO$z?g|3jT%CVDtkIC=eQ-C`05pH^{xD3&a8v1?8)5ZvnW}a}Le2YW*oZC&va>H}Fq44Y1dSsXH9n=*$IEV|1YRgEvbtMh1b*Uif0jHP4C1(3e<XE|}eMnbVmsms1FdP%dc=m|f+}0N><E^*S>0HE5b^9p`k_Z>`^kv~R5kZO?`3$hmQDl-Wu;8E!cN7030u%+}b|xJD@}Y*gFoBx>^3wDyA)cORyzFVV-CYH8~f-qQH26uKUl=E;#OfHvL)Ph=D^4DEn%m6Z5a@tDdPPG+;Gt=f`!0ij5Bj6rmINg;lr@n%dBj4o7Km>(V5)Y?>x=$L)y_Q*xL>3(%%A{5slb&$|h_gCx>5zsoiXA@B68RFt(XX*;|XM(AEPm*&Q*LgBmuZJt?GkiIymkY}ES7z{aQera<_+tAPNNKCPEQXG@t|r>&Xl+oxrLk{iW3}xKVGMdMp9vv@`Dea?NxS#b<UqZc<(vW$(R0m}0U|mD8MLi*AX*Tg9O>{b7@Xnyn^!4Na1BQ9oyQQyF=b|e1%+H>xT){7O(w)h5sz&kFS4P4@Kh~m1WE{|XPUcSUawNN1cwj)YSatx=oQ+#8(XXU(+1Wr(M&h03z<d%(c4B;9JpbT1*vzk)Dz10cR6SZxq8c!<5JkiC!3l<M|4e%hE7g#dP*!MFU9&`!qPLet>uqVA_CkdDGvMdb2KLPIjfqD5~h$oqEtXBtT;29MRky1cDTf|CbOhz8<_FnLQ95ekq^zCkRj1DlMRQ;tYl#s(=Aj5RchAs+g4~Fy=tCzDC#YNVd!7}Ji=X2S}iTje>Jc}>oBjva+6MXx5F4VDF66ybT^~h8!Fp14)adj;Jdhtvxo)6SC}LpX0#Eec3ZoYEp%x%d24|YwJWtBOlIdL%B^7YBce;+VlN)|*a!A8)p?g`M!BRGLOeruLZRy>Ff6XZTBqpo=vED>BO(-e2^ctd$Moo0j?%X9U@WhSP~nx+2LR8qLfW=!&~bYDwY~(%IG?cNEZB~%p`<)4j50$uB3}G&41sHav(E=!+tm<?MBFAOaeEoEZG!RPO0w4KsyR<SlM8Qt?B%ZxoHsfY0$n{LT_E4=P#{Xev3s0ELBi9u#G}Fge6pKo>EAWsoSQ>y(j1z#94jl$;Q80s4aL|Q6}x29aQi6Du?JLBs*I)uYk(O5Q_cK9lXPQAno2An)jlJLhoOSp7>jV?E}F~lP$68U8g`blAOg{oGs7aCL<*reBN52az}&e(5j|_cj|Lmbc(V9BWl$#n^xY=USO+4pMZ;&LhhIEmLSTX^4hS04N&^Ky)0`B|UX;6l@>^r~K0z-FMI|asLDZJ7mxB6X@es4*{-*`5P7^2YI@@kUgk^A?4TE>Yl8IU&Lj$JFqK32(%U=tgiyn~HJd}*;s&12N=~jn~heDLPZ7#vnq-7%HbN4QDQGU>#4l~MS?(n4C7{c!V>3Xx4&{Ez;>>=cE%qu+aUUWeY0yP`;XciUjtQPeSolcZ=!kLIxRUn|-7&4JkjER(k$8&;~FK5Xf5wIWf<lKDVo~-IVvd&Q|8<SZet=fJ|B|X%fy&=9{(5}LiG^<b6e9?@kgr)Z{{JaJ;hk)De{**Y0KJaaGxmEkf$uDgSi!dry9%lCz1qgs*j9bQ&4StiLej*=uV<<P=0;hNoyt$Fl+b(EMy0>zNMy1^$w8sZs3ZwEbOsI&4JV+m$b%1&d9z7)7Ox>n_pZ2o!9Xr^-K@0AV@+Cj~;oYaA;+M-5NB=h<5PciKh}_|<4pEAX@6(F)X60|O2+aSillet0CCOmo4l%`YKlN9RW)~H@Mj22o95*$zPphzA<WQ0DBO_SWU(puXKT^_%J^3{m=A=S)qbu2V0(!<$S?UjpV=+?$4bZbR-DqS9QzKie19Q2>%SHK2`9(4N>E_@Rpr03ECN+KJAu*^Yqj+&38^^^)f>-z9|Ji%AYd}pE=W(qC@p;hmp5Ll7)>uZg_l;{l$lDdnLR5Pnb3wH_f&30r2Q{W~ZypDspg#In6qA|~L}z`VOI9T^2*Vvj5Tr*$tEjZbR*ea1r`f0lRq^ELH|GjtxuKE;j;1BaE(g;-+}_y8*&;Es9Jt_bbP=GW<Tv9rexJB-Y)~12PMm=DsR%=`8kb^;6L+3|>IQ*_k_s>zE1%CteN!h5W0E#-GzI!DpR-z7p?fqQOcF?8ctzbM^1*)(M}QUZu;L?0BOpJNc34CoFdUW1>iFR6C+xkx-mT_JCHogc5V}CY2TuTlEF2*FVRlL+gZCb^tCv2*D<Z^v!=PFM*C!%JS}delDC~2vPL*~J5RQ%M1P$t@54aW6R)a3cZmrrywSes*lEf!|KvBn|=$LNHO4A6?Ct)-8u*I`{OBX1tty!5a{d({N&Jr3AI3QCWnqd-NxrY?II9qpnPCoHD02ii~mNR`m54BPk+iW}uQW{ED58)Lxgc3@ygQv*UNFG?u*m|wF>5~uAW?j%ln(q6&$%^9uJt^z|_zJX%9oP+1jtBz4$Lw8q<3?2(<~QlPk4*J*pa8WJyYe&)+RPj^0r@keWG_Q7ia^idyiKgvUI)#RC`&z<<nBInJKQZu!B87dzS)>b`j5>y?jeoxq%j&GWQOqP7K297LVxolU1<T5{=I&p$4F<EdP3>I_~a>WEZ9(|m0=&AOGOEQiXxi0VJP-7Wov~YIeGAaO|H;f$0F+sLe}7R2N0p+l?xq6n&P8Vurte#SVNH8dsedw)Lw?1W{o0r3ZsrO4KQJld&mE7dg~%J+I8X@U;ZQWL*w~9g0yjo1=_?6`49*T&4G!|ztRl7<dGv!vt-N$KfU{kv9hhgI4Q-ABO(NG<dnaJQd#2*{pmb+<*UMZ{=?EeVE%=c0-;AEY6HS&MG;tfJkzuOzoXH@o1=&JQJ|jCIxWv_rZ?5vih1Y02h*#g0FKd7CcqS_)dI|7^8FhxtKCbZ7u>FE_5-wmtF9!Co);vbLxZm=c>Ihwrq1YGm5)-QkaE#Bq#d$EgE%STbuiCT87s38S(>?KKnHonLDmf$=<u88x}`2ZI<`ZGMwii1<SH-PIFF$gEys!vKeJUeDa2+ldI6Hbu_P%6@MVNz(|RYQf0(w0%)q`&V(|3|k$2?C4H;xY^9>sjHhce)^h7?Zr}84U0`aRQB$2@yo_p6$g*m$^VrOwEZLLB>@H;sV%6T~^6)Sf{jjf&@p~k<}w<Swv$cU&!%BK!sVjK2q&7rEzbd*=R0z5O*V07SJl-7gwCVVOQ)GV?nVZS|9f^+Zqu-Q~*!srhSAOAwcU?uVdO$_1KXPUnOQ*A3{;ViM`gSUU2kk+8UKX}RIn%N=_uYGKiJ<CND&M=|sLMIV*4uHIe2Ub=5iPshp>V%q?Es@5*9dHqrOHXK-)Q?rwF0O>(jD-zVN-8X}c*XA(X1uLr1p9Xr;ritkV5c@m5|*u`2ak3_+8~@h`moHYbbw+Z+A>taw`cNxHuf(yLE=gKW}g)d)SSg9Lj*mcJ5h)2|2o7daB_@G1zIP2S^x^zUGbm#7Z4M%I#n<naq2Y9sHn}|!Xzv2@(WK`<q9VjNIn@m2droU+K|*6OyH0>Z7|Fsh8bp<1336_8?(=mg#V)yQ1Y|$<Y85HK1B?+zxKA_ZfgU5cde^LV)6fsDFSFwy^6}EmAx~iw@gGN3tu0@3>$)ZFTw$w0j2?6<qqV)NtHIC5U4d6+pttaZ^r{lO{MfeB2XrP=$$GLs=IS{rn(zMZlK#E=L1rx=0T;94dvABg_P))a|!fBaK=~x3l6R_Wp}~>c_A>z7eN&!)9G~5?Tt|M^WM&SE7fGC-p^JmJpzu1>)3wuFyQ<BDZ1hqZRykHzkX~#oaVni2Ro<n?`;21N?Uds?NC&8j|YYFWJ%oy$n%bo07pQ7QaYtn0-0nM1&}}*sklO*0~beP%w_U_ow^4^L+*9u3L|_bvQ11vU}640rjGIZLl|{prV}8apk)RaXbTKp6||Y7-h3qyazW>cN*(+4wH=dvr)!dav-Wnq@4w<u{Tc308_Vk%CunD#bv};a9;n}Y44`#iKUFOJyje-($->Uo&MPM83-?wUZs-%zQ6Qt83>r4{ZRW|z<HG_WHn8jNBY_YfZGigkA04c~0VIJ0KF)iZ(Jek19&D(plqsWyXoPE&qbH?Bv>7rw2IrwloB1MnluMl{P}Pl&4S6}ZEf`D*QlLKIy0PK{%0Yt$AM6IEfd_J<!<w)H1EVEy&_aa`UWkwZM+au%K?pfm4(HIY-~$}2OBdFj(`RG#+4~)@alJaFw0`|J<(oJ@rNdVN%HFLsD#x4}jA>vR^q)qfulfJr|0tZdCB_Q9vtxqmhx-_oOH4{Fho)nr-ud`Cp7&K5eFJmvZ-1>psb>|oDvnR|^V`<X{hF%LS~=P|V<}@^YohG$(vok#OPMOQG;uxFcsZzJvTVF6{1w;u%DGZ9yUfx%c2Y{GrfROsf43TuTt=cm$(<OX@nsc!K^m3#krBmudPyfKVPyy{wr;%%Q#cR;Lrzk>>?D423KaE)Tnr;^t(m783O4Q$4PAhA=Y6O1Uj3G{LwS`E;@MtO-;XZGcUX?c?$aeAZ^Z<cQc>QO!kk|zVoI{6YOAvfl&ku`C6((?Z&sPHq&Y1)s(mNQ0p*SzO(`X(?h@*?2=xx7wBD=pFLGX+5{dR7j@Kc^Pir$=P%>}e9Ey_1mj{t)K!g)LFu(Mp*YB^jc>n<uK-%`I7dC!STeld4u1pzLybKt$7TwLC?eTc*o&9QSk9KsItgvrdCBG<=DUKE!0TIuQaG?%)bd7oa`j<<imC0IvR+)5v1XEOK8<<dGPyoR5Wy%jRq3qFSjGTVSS6*o}lS3%HSn)tzK9J0+boM{yvI%_8p5@G(sUOa9ilI<{d~|?-P@)qP35XJ?-@`4ttF5Rk<?akhk+oiI^?+qPdwEoVtg<2*03<+NX<F%Il1+qTk+YixZHry%J-c2j0!I5?H*OvBu{!bn+LDGqaKcnF@#yx*nd4LzPQ^HHB;&-mA%P>pq3z>G6OM^8nd0nl{@=Im)<jv<+6Nw3T3`WTgyppmuH@PY&y8>`^uHoCDTn%Xm`2$}3>BOU7yh(#=->iHW!EzG-zH2@4Ik_pO0A{g?3gwZdhO)wOFIiLj4|)U>oPOg<Goi^1Pw)dm3y(0aZzW)l$a&@1b?MeV*m4{ty4<N;nc4bp7_)G_p!1<5R_8dv66o5q_*v|_hAH&dc9Cq?^jd$cK)SrJ(upBvr5kLC<Taa;A-sEs5er_Vr_pI2K!kT)^Huo$4i2<eUi+sSu-&W8||aKylDFc;d)&oOZ#ekpnp$&y{nxPJ_ZG(&iiXL+IYV52!(|LMF{6kmVuO5eMU~q=MQ-|iCD}kS-Od6yV~j^C1zpSg~Ze*n)_>v;%LeIM7kr=0f}^;)H+gVrDa*xratiAbuDX>$ee(a`lZU9<%SPtS-%QTGVl46H7SK+oJ9KAIxUdM$xKG_t!KLA?X42(nlZkIGccB{lSng5Z31%=NqQ!Ao`p_Q3c|m&!dd6vmRMu(n@(%#$A}OjJ{+FbEv8g{t&eHi<A4gY7E9DCX?A4d9Oufc_OuvMcG`C`dk-FY4u+|F|DE6Qc)n4viFNFM^myio2XiiS>p$JyQ4!kl;7OycA3Ogq;x68dn(>hu^`sF>#HqU?8Iina;z>Sf(l6Ck4>B8zf`S4m%0lVjqJt;H=<#Ig^zFesOGPHEWXobHFI$Q+S&a|85E}|n@1L2LRZgGMn72x2CWB9uGoqY%rTHk_4<XDLn4c(mTCOsXVo1D=&w0UQ70;En8;lj6V?NLSwUjouyl5e-e2l4uZjLFve)4s1+UwD~at7mmVX#<PsdA`g4x1*d6#0rJ2ebgAFaQ`DkO;)lfG`#fr->Zs2NSbz_ZL(<uvPokiTP_YBoXUq9}8j?5DzwGvwy6A^oHjoc;N|H?Dp<|(FNIJv)p^)P5e%FFbvc>c|Y@}C&))u^j~qLVWL~=L=Zq?Hn{8Ffq(8v9zjs5upv5bozU?F0ZLi4-hkUtvWx>viV$3ivt^U>4;<0@2y=F(ePP)4nFpL|6XEuUwQ$Q{d_*AKd3*;p$^t4oBUA~MnhH20e&y+3pomQgcdZ#lODR(y{SY50(5{lGCyf&nuS<9|P4G_V5)kh7N1dZXHEv7C3@_BT3Crc+9V*(cY9&kvmLMfxH3XegZkjB{D%-r}Bl(7wFkYZ0P+}pbgvV06Wx7c%scnkbcs-YfbSQfTf7Fvj_UIx)bX4Lhr9mF7<ZP5DX7!%-<Ja|<irx_al5{b%maeSn@i4+HIIyWORcj2TL=7KRqpAQC;4tFGy1BS=_!M2_B{1%alacQr1POg*;vz@xB09rR^@Iy()sVK!zbcu(P*79Hy5W_{k1WN<Cu^eCxk1p_zaiup2?n48b%YM-Oy^MiTFIekmLea_B17L00pw@`*Ei5Aq`DgRqMkHcy%rUR)j-q^Oe9k^)M2M4QFgsn;mrlqzQzNSlgnPYetEJaveS~Bmv@Yu>oYpk2&O_Yj2hDG<gnVp(+>}mDu^$iBnge*1r}+^W<R6ZwnVlH4;T^#;vnNAatRp-rr#T?VLCzFw8-tK1gw3(zl0J+l^CIJp(nHf9LJSvKf@&kX>#KtXnF7^T-<jdXnUpfq>s*3{oZCeRIF|G#j*DY5C`8o4RRuwtvBYHlD3*(CD%A!iYG4He?rCMc24&w9@h8T465a3Nt{gp+e!6TqT`aj!jZ@<r8{9>YchJ$Snp#J-O?;0>P{k!X|9SA(~xtbf&yx2E8`2=OwM_2u$(Tee8@@}p3GpkC${GTOB}?COm94jk;N^fE>+Li&FFmjWN1&%%bw_{fgaLGR80dhZFx?^l2kUf>e@}V<ygNBLPqCHu+fX=f4AvaC$n>>`1X*E4<;{BWoYU3kN*`Jtf?<%>LMF^+C|2f0#b61+MU!bcKm<GwN!%>an^2AM3*gC0H-mXiT582U%{xMo9#xKyvdwbf+fC-(wwP?qP0pC)Q!rQ4W6(LGg2p$G(4C-9e@(7Ca+)XUXEolgzd<>h@IE9??3RDk~}1-Fk==QayQLd)JJqs7s-$rw`_}S0uAAc1c7`?C#W%CJ$}5@_Nl-a!|hySrRpsUUL|o<q5_SrB3QjGdTbIj*c%vo>vwAElbOr>!gH`4$34|7i!}*gbGG`r8$Rs916Dz!XNDF`WDHtjPC;n_<CeMu1g1#2w1OPF3~LTrb&RiKLwDHSlcoh{z*LI7NfKT+3~oY1qlFMpK>t(Kcdqfptt26zg?pwgM!9!iQ9Bqc{>QKCq|FzPlkx>Tct5ANrZw2n|IVBOvtRZ=!Q}&%BY_Ml!L}vb4(;(p@vxS(W$UQTUBM%5eVnt#rxYfGQu^tLZeY}K#~HviH}$l;#Bd_#uESB9Cz#jJ-%MoO_4TT70>pn<6nwo~<{s7m<tfUJO#@LyZfb=TSGBqiAllNS59F>)jNoHynOx^TMi=xoaJ;-Wx|+k#IAB948e*9^%2DPGSegroptH-XS_E8ym2wM=CQ;WAI?u0+$%~F54;Dqo!B#EJ{IbSnU08u#QfE+`EJmvP5y39y-Hk~Bj0M$M)5c(BntkjYG9j!ev%6*=)u=L9<Q0^vl^oy5`_3`?G!IxFPh{qjP`e4NW-H?7<}#T{6(G}G$)gp-RU*2;$?#=v-6d$a7A3CHpzlp%0bVd0=lUfS6$R8Cejl_|wPtEto)OVzA6Zxk*>X&<L%Zi%F;@O@SQ{==Y0Am&Mf7A71wAF&0}6bsyITh!s>8{F`Xe$=*}s#zKLZQJ<W~$m`{32d$*lNH*C&L5N~(U4(En-`H2}005x@gbz&xv-SBYI+2E!xbzbAF31wLPC5q#V!pnD7uyLw4lXna7W-f>YmX<dImwUJ+eDa{G+4VS^YF_<JdE)q47GkEPEj<!t~yt_3=@($kL7gsKatV{(uLn$V5-7GYqh|~_x#XkhZ?SW)4Oc)E>4^Q^)6QvCt@S+MGiJj!y>$Cn;gi%;a)aFwz<9AN*w<i?IHY8*}BB2PQZxQr^(J9xgHKwlfAh<5i)1SxZ$rBH%OIgSsKYk_V2WK2*fjzNYA|}o@slV+e`lL(j#rNRL1_~-elE*xCc`@~ZKm~7SK5Gyuq!U9|#L~vV!|jr5I~G(8LZT||5J*((2x{A+zyem9ncUJXi1&ma(Q~B^c6Z+8sGR<{N|`Ih!y_69X6ntM6Pp2@Q><QqG08+rNK`(4ZW_M^f=-!*HP#jz3dFSvtmzKsU0ZmLj66le7?o;==`nxPO%F8H^?WhN9co&^**8ZYJu;T3hB;!xTwS8vgNfXXXoY4m=y;;Znx)|Y4BDX=ed2z4aB*VdL{0UDfn+tkaU~?j-7RlOFBQ`Fq35AK%|$R#^qr2WcxYr_C#nS@k@J&Gy|eXX8qN8-QzX{sgFqrBX5cUTAap)c35RpIRi5}9z|+v`;J1M4DJV=iGjNL04Y`;+n@k$WVFB1A=!>IFeX7aDX4VGX1fUJ70N8MQrT;8+W%VTUx;IBAhBrxam}}cQVLkXErX!@0(5?%s@<vIqb!aMxJSnX^kd|Z1?G-J{2JDA&u-WoP?+?PzUb$_<5d;vDXU9^o`)@(^M8(NBY$FN}uC*pXKgB0*x>zd#+V_({YxVu3g(mF@CQI@vdd<FO*L6<{O6;%){w-FwA>GtU*HO26?^IB2-?VhAXU3rFwhJxnC_;?H3Lk^pIsvi4Re|zV_ImF6!U|hIc!j_7uRzx|8k<u^tVpDVa9k?1%Nga}dMFDGJEXq6QPF!SEHqtsNJJ$*p;=E4<9ckykZs*ZQ7KZw+ec)9^?!<~0}J4R+i%9ADK4-S_>8<i?k>Tg21w-Blr*R@U%nnXd;L&H+gh`?yV{3W--woh=o>I&giSSEoW`PRYB@)H!`i{A@=<5x0|dKwb@a{XjIV&Al@-EO!9J!>LwT0k^b-l)w5ZvcDfrkf(taD&JrF=P3iJ9IJ0DyX)Q~y#D_T=y1PZ*$R*5@sfa4iNxf_oU_I&<1J7ZpL0%{z1h%MXBzk+R^cFw^VHu~=n-2S)1Vg&fwlC;_|_A>CVp{oU_B`Jhkh<4*ro^?4ioYElhbZ4R@UJe8kD1_O+cB?;AM^>Svn_DCVSph~%_yL4al*(AIdP&_DKMu$$5nn@B`Y0S8sjcN;>5{5e84$grw1w#Su!F)|Zh&Kj+ITnE%vO<Iyk=prQ^CgduSD2R(TO|>S?7TIKv%)nATZbA921ZOhbL@T7^LDD<*19!d+Oac6fe@#0JM%G)bf2GaW*&BXFOgASNQw7EpBY@@kRgeHSeI}9Hb-uEYT7*IZMLc=7i?5<^Q;Pff1OaO35xIl6@pI@Q=&mpAcxp{t<*On6Opo6$s!@Z=l;p?hdkQ@jxN~<uUS_kgphpDjG=**D*<4z*tkV^CcMXBVtv*TC=9M5(1;Lp&Ix1|0MeFC3|tQ8psY@4`$R+ot>#r)`$e-uhV&bS|v<t#1Z!jWKRW=^<RWkgYTgd0)gIe`#g5*XWC(aUiMY#R~vu_51RWyo1>U1e#P64Q!!33QUXpPfB^I%*n?cz?+n}0OkNH2-Pp}uzh~FOm0LN*i^gmJ8-3u+<<qXF@^R!Zm7nTQj^$gTKIJo7%D?^~*UsgOcliA2b{FGY3E#otjT3(WIt}=B(?`u%^1%ESGExr@A0(Gmv~pjZQsDcc_7#W$;6{dvupc*Kx2p=Ls5@;-F#qFh1dxJKtphYSc_809G-n$~7(B1bpi<UoG(a&gpGL6jM~lrP5ymudphvlbmc{W#fYWcB<+#YaVG*f(Io|~c;~i{?-cKIK>AtwD{nOpgqY-ZCnXCuY0c-oF_i5cCt8R5knd-q-nX-?<5yV<0?#Q*4gF?ABHB`L8$FDXf+i8qlbDKvq15uHp^k{)wJD{yqqe%IL$oO1H;4lV6XZ@vmG~1wH;Q#&w#|MqQn&!NP`Bjdj)y)34ac@RE#P&~6t|%Iv92>|cJWIrkQCUqmtpNdKZbOnPpGY7Oo-@sGt8`#YjT*tP9!8V(y0E~_LqjE#NYOD0ClGSUDG=_2{4x^t4bLl$lnOlzH&qu!K-O~X5H1{30t>1&;Vxl7M2geO3BB5Oq|~=IvVZ(>sTZl<cn!EnSeomZ7^`sBV{%9v1c08d$yF_VXv^_@pbO>Fs#EzPl)HS&B=9IoZYk50t0M(B)|7(#9?Lw$bKZaHkPe1t|HP~lctN3qJ6`;FgWp>=Islpn+z3W~yl1ta!n>h!=$reZBFH@y3{X2Je2e>@A9>2!MihYFsml#hEp?V?s|*nd7t~I;nyeAm;z{90wX*3ve^a~Z{|Yq`mb40>M(XFE-*!ZAt<)z$?{`a=Siko5mpbOa@73|OPk%hlc@6a6TEh_31)F_@f@B2gg@PB8JNYZz*<6Be-9=`<=SE`<C}38W*Jw%^0S9fsp)ta6$`nbM!-6}y)Rj0n^VNeKOqs>4O~b9K+F|>USI2E50yq#9xLko6x`>S#X+=DzLTs^Lg15d~;jaYkkXx~^H^_<YjB))bm!9l!1g0u^kojL*kb&vW#4Vh66r;=oXT+iwz6W2=W7aO9X<b47DljZ+0CYkzRFTirSyK{M$|DT`5F8q2dTFgSu4h>49%S}o2lFBh*aHm7BL})u@<fMg5x^o&6;EJu=#3c*=~3dP*#chacbyxB*#ROly@~sfUgtgRo6h~TntJ<*lelR|MP$|GM)PKo&t?A5N`lw^Srk?_5YH6un~k9*o9XhJRSxVSSYf1o{kn9LZ-pNbkDt$>sr{Smr~8AG+Mx4#-%PX(*cuJJsetl@D12Nagi3n66O)TZ_^#caoxRp~EHpjr1HC-u<p50OIScs_me@SueJDQ;ai(AJ)`>lJTh!bM(XfbGQCLrz-5sDgsL8NVE4dJ7wo3lO1zdd6yW2puj%`&iy4FtLOyHyc=^@27@<uX;l+!}Ys4Q5@sHZ6DMX<=du|KM?kjiFNU{FP5{QNJDTOnYVZ~x^sa3}4e(%$0?8D`x=wiKh3_OkQblTZfnSq+X>E@Ar(yUSA7^i&uC)j?xa-FT8QOK%Z9hUAOZD{m~dq)R-~Cg9Pz4gt*KB`RE)>Ki+gF90msuR!CBwyjqS4;By^;5MfLs2?R_vd=M`9vOMeIC3-RTLKEkd|r-jQq$u>rW%Dhl!Nsz27d+TfSzr9@WY0f3WN+<^b!oaofa$lrfY@7w~i9nq-SA%p;%Ej=ceM%*mg-`x!&BY)o33rw_pE*f_xFy-sut{4-vhI;;v1JMO4DksklF~P-Fjq`rVCRoH<;St1e(9r)+{x?JvAiA7~g|(cz(AluTf%hg=jA<AI)4nDvnMir%%kv`JX4G-5V8DLve%j$qU;3H@R6;7+JBUxLewxw)0@&csJtHRB4^4YLuPe~TEV=xY9WyFhPs#U(1FTB&vl2O6xX2SQz09Odi4#HntRXx6_CPZus7E+Vh@B)OWwaX%Fs$#DTw^nw459ro{$5l}iU(z#y@g^+NM-kqx69Xmv3f4(U6$5Cw_-zjIvmUC1-Nkk1JbJGmZW9UWc#i2BA8St+je)txQ4JQrc;Fwn}?zbF4?08DxtPP7O6MUT5+*3~yL04gzz{WQMND!Re8#TzshA<@|ukvk2P3uWq2Sdq5LQ7&FV|zdPkw5bRa*J{<?d(ZRaTz;DyGHz+J<f`_a7Bs_A<+zJE~dJdf%Qq%r*>HbR83kFR^QuBb5tHP?2s=KQdG{)$Jbnuk)O+PsNtSIBdMT`GdKBWZm~rdQa8xovyKkJf}A;b5#<*b)6;y07-obAV<+(_A_sVCM1H+uI>)0*^eay<)1rLv*Xr&UFe>0SW7m&u-B0^Ro~nN*Y==6&t05(|hoyUL{)D^q2M&Zn2)s#IBb-yEK>g@v*1-1KD39_f_>8r$Weiy)>f?Ogi&8h7c41a0@@D4VjnM$OxHL{E*uxv4Rql-PzKk3Ky${wj=ykw<(IaRDW>?}e8QEwyE7|-Kp1E!V_=3N6tu-!*yRo7N9QRMM!Ja%i2j*0U!&@3u8!WWnM>D0e|652pT*~}8j)%-}+6~hIX-vU$uR^y7aZ$W-tb%6nDd-;~)J=uj@Nh=Cib5o`CT7ykB!LI>MO4c<*0oqQ7ZU6*=k{oS_yr%cEWF-`8@QLc2ONy#r!sgfu*0kZh^E);T5#?Zo7S6(aZGG^l5!|;1z=SClxBwVa|`t<;p@yeZ~Rb+rPiS$34V4?J^l-u@#C4r+3h&H!o?`I^D1=FG&pscectv|_(o&pOY{Ju+pr;&R22dmvmqO33&OJv8G@lO7TO4P1cP1e*m^rDa>fc6=x65jw=B@hoxq%1$4To$YPMN9@RmcSaqQ_f4sCz~&QsJp85(i0)X(A;#C$pRY^+xyF^~&02xi_u5X?&I%i<g`i*7M4%g4v{-7$0Ove@Bo5JeU}i2gr_T!{q!V|HPX?lO~x=qV8<0cKrFhFpXi(GHN7t}c$4jxo(Eu;`9~EP!VR@JwpTjmv#gg5eAF>+-GC_3FM^&l;E+S;&?Wh?qB2l?f*TB3~Uso%I+VqR5vX&7}(DGm|3KW0w>rXU?VcUeA%OPz@ymlNH5?5GGS|j;&GARKNKhu-2y-(l_G70QwAVVSST2!HZMajf=i3gQrd1m3Li~@r!|vL3s{=GsKWM5BWSoutQ-&M4K3>B_5)rA<CG@=+4TXIaV<}tUZWpWLe42hyJ_z%k4HFoK!3dUP}dGLb(3i5ln{8P5yX{(h`pX0t`4N0Zl0^i`46%H0^TrkVzU@#rbkohvz-ODO<Koh;Q?{Tv_q#Vs*UMkM+bVejdSO{smAcY;W_uWs}1Ky6~=B5XA2j4IS{q1tV%7N&gx_@z}v^?88RkP_P0)mO)W#)QlR>R-Ef7HDHY}BN|O(2WdrPIb~0VOQm*(Z>}jL>;Sm(RVA8ew=(h8HJA^)$P4kGjZLVN-LYwj`|)L(5(2wHREF&=@h3NG6G1;{#JSsby+^E=3dn6ifFbEp3BWC9gSc>FBpx7xlRSeQhz$69`<tcAsSZi>c9bd!RTn~G;WaF>p)*BS{b=^4)lGR9@=mpb8U<Bcy`el0f9%1X_bW+{`v94_)Kv@BIaepwPnupp6Q=^L&&U!qN>UhNT}YY%AR!6c&4&|PR7}|a&Wn+EWqh{0aC}4ct3BwfYi`Kj(+B<t2v&;h)Whzjw(~Uc0e!k*T1GLD4(q4(Z3Vl#7y&<s2KIkZ19=%O2Y$)8E3mcXj2P>Jh64sdviC9%=CWF*Bk2KR%fiZ*{Jj>XgCwnc%P+E6Ru`R==mUAIMyVUo(Sh~F4tF>?Hp0v$LlO_i9nF(y^$>&zz$9Cz4ALJymv9Uf8yf}R3^Phi5WbBO{7qiyO1PyyAYqQ#7WLezmOxt+yQq=+<kI6c9=as{%j}i<FZ;FZ;{ZCpjBWWA2Wzw5DK@*m3T9unLl0*6zjwB&IG)d3-1m#)skUk2jHJplE4%9(KV#L9+?Sw$@FkOA$hYn~T`W%+E;aAttS*lpg+-o|Bt7v)dL-KbgDpBVY!fjtFJd`Y8=H1)MQFS`cMXj-0(5ss<FB&S1=!gIpSprzW7qdz0+gaBA{wz2Z=#@$k7^5slTJ`aa48koi4)gP#A@jbhuI3>2CPWyDwu|OW+CjlIrJ!;9^aYU<=p1Y-R&~cOGanjBYz)O9KFvEnAe8FM9?QpcZ5B>aF`ee9+NI|Y|`YrFC!XgAv4Zx=h?IJI!{Au#tC{71D3cj6*FUht=x@)Wdvqmk80$T*YH7wI0h@Y<7UPB4x26p^mE1A!+G7UJV#-oc(!f<2n3g}13~AdTJJZ@!aYYkZ>U9by)W6i;B3&&Y9C2sNR<2$R!8ZOYGS>`kWBf;bC?tQtNrVw>r?WVKdYQ^)G^zh$y3Q0fd7eDDkpzT-(e{l0meq+o<-6Js?uP3pK6SQj1qPQ9k73%ZMn1ZoL8b50Io(JCQ4h;r)H|vTjoNEIVfsxA@a|=i?Jy%C6?H!c#!Yke=@-@a6HsM9zh?}Tft|S*r~gKulg`l%5|tu@RO!505O^hIJ%7t3L>Uuw^#CO;3}*IHNZOqt2cOql2E$5L#kY3$v!LI*jbysmnNe^H8#@!9u{xiDbuwil_4BFBDb{jOpA<XFy06E`h#asP(a`A>Yk5NfS%3e=pkzlcb>+dzhr308+J1k$-<27`5D{u_~fNhAji+C4U2XCHE{Rq_-cwl#|V{09+GWL`H=KZR!Zz8OcgZf)))7Q=ru}uX};uAVC{X3i#boZ66})0VfB-AT+Akwl`a+!AI(#Q%ye0^uW({wH3YHRL<C3ARFgJ!dbxC3{PAHKpO=MRFn15lCoRrO+9p&sj9vOCoT*p!D~Fkr@&wuF9l7{ini`&ZOz=sMw)7_@-%u4LU{{KCC;e(s_B6?m4J`k+)W7J<T;bBlYrn>9BEHDa*;k7sqYS6_LD$K14iFgp-uAy-ID}ERK*k~F+;sAPi|+4~YJcOY;q9S(>%TbGMDK0+kU8QDMK5Ea=_w=-Ja1=#!6#ok60~2)+W34imvQq<*@4=%0*uiey@g~m{3bqO+WlaUSf1&*F#I;N+0kISnM7K)F#}nH+tI4We&>bw9y8-1(Q%pX&l0`mH;@{a^?91iR#44xF{N;bnP&^%0ju=U%xnQ)L}_O^WR(s!;Xkw|(|2;CEZUE?NvKX2iPdAZ>Wp7lr${h2^M#%MBR37;7jC<mwk6OuHj9_#!4%oA(1A-VosFkE1b9NW=0_}Z)F!Vm(1rvZ2ol?;^A~UuV3NDlOq57a3Dx{^U9wbl_yoIbZxmoMPKcKAhX$UhMhcOmFedyVjQA-sCZd%iy1K8aq5%EGhbLv|J94KSqcfpghX*}Z>*hgd!)<^EIX@{KY6U!=;UehkMq=oN{R8)=9DUF_L_>Lk?V9(gniO+3eEAOA{_~NlCt53!dP0;nwQ)h^AIv%Jt9@H}66XRSl&7R(^)17yCGj})CN@s(8AASU;PX>Iqcv!{)8FmQQJ}^?i?@+NA;qv;+P<wAWVHX}n~q%J8*qglVgsx6Y=ihRfs<mNVzj1PRX?4%eKIP78|I`Pb9BFDHXS@CoURB<>gE;7o@dU+xq-(f@<320{s1zl&L2Tz9WhiJ7phxJGEDWN7mjfY&iK;5beJT%%i2ez#4(TUDcPF}V*-)^qX(hexs~C_t)z)e;_NbI@oME`J|e@|(MN%BdqG(!7ihi4?H%U1$UrlZqM{=Vgq_1oa$K1ZILtkmlKJfgqES(FJ}BKXDmNKi2x8*aY`eE;eFq~33_!U<5z)0GShIBqrlM(8^TfGrzr6Yne^5RAimz$f`gk|P<FE<zhBIq+BzFYv6LU5I#VyU=B(^22%IqeqkcF60Yb4bvDDFK>G+|Ah=>==Z`IYsmIVp+Yc<cN&+4I`Nc_CXUO&iJKZ%7~6mN}XHc$;N*6LMMTNhQEyRhx!$3eZ*nF3LLpb?}VNgKpz3-{p!snwJ$yqm<MOhJrYzGT3KR@}8}F+g@<1xg|&=Norl&_yJC4W;{LwwRt7#YiNIV8JV5Qxa4pvR|Yzm3VT0|raBsPPisqx^y??HAr~8oapADXd{<`MfX!uHuH$TkMFbaiAQwfuL3!Q!rHffu6UR;5`E)_hwOF<d(!+#P5>XlUBvD$9S4nt)C%n@-p?^3SL=gfDMd+q5s_sR?x;bLj#feLgVrkF`IgFsBj+Oek`;;t0>5-H(vP^#IK}qM6F@86k%hTU<(J4ZaQ<bLlv#Y8G@Sg<<gNJds-Spa|XoXW-+p|-}MfGO{IW0+n_^Vwqxjm`zk_R=RxX4vV3_np^5kxjPZV=L9Uqf<7DK*p>O|7~~t!rn}icGRN(!SFNyB9bRE26e3)cpj_>kNyDYSbBDNwoJS=bXs9nBfub?;o}cGqB3jwTEe>{%e7Pd0R@ics0BD5ZHwV%h!|1f^ZT6i*DPzZ1s=40{~s7&hHe%D9-@xP9mdS$uUbYxy=q8Ep!SKkb_`YL`8J9eoB+Aa<YpswNBNakpPru5vj3&ej2KWa=emyDQG1ofERi#j}W5ltJ5zZ#*}CCM;DJWsIaWtvHAoZ5Jvmtw@D9qIWGMCXIp=vxLJa(jw@BC=3~SWt=y3&=mjckm=QGmg;9nVU$Z@%vgmFvvu$!Ga4@BcStI>oNvhzv+wk+4j<`3&S$s=F!?D4<Af{NjuC*<Ec$fD~b*vhiYkYzr5c7&hsa<Y%6pIc~Gx1U^|MTs2%MEC|9~eMP18o5-1Gu*dvqW)uE!#~69;poIvt@*&<RrAHw~$KtRSW*mCr~ix!{$9KeQ3Vvan?S0i#GVVQ05Fj)~YjsB)&knG`V(?;)iYx%|vVJc4_GPREAZ>m`3YF3!2h-7jFpCTbt@8S+jDetezy$I6<8Wf#IoZ7~gNxagFsXfur%+hub~rCUz9H1ttygrwsL1>?3AR`bHv0G)?-&!^E7%XlOOl+CNy0OPAPmQGs?~oFDhgLC6kO1L|}Q)qqW0Lf9-mT!dw~1DJP2D64;yHlbl)v;(<~wmMNzk0oZuIzUszd9+nK%Amlf+3%As;#9?C?>Ay-x3NlyF-&ktYZK9U?dJyoHGSHn4c7WA9DE6>J|*&n<4^NQKWQkFZWfABOS$yP75S`8StlJ@Qe8G@l`yX$F5*%4oYZ<66%xQV<<0~w_vSif>G_5^=j6tk@s0BkP)%waHGYsBB`Xj=jzp*WA_cY`6GIca54!Ezz#-;>3#oIScOC&qR?4}}Yx&~?ihK93B5`fl&7?9Zacy>!2X*>*s%L`@!&XGRxB~3&FL10dr5KKi&qvnf2{KyE`_D{)ik+2G6uPq$+)|v6RB<Mtyj7vCVtY}RfutCqLvegbLzc*iqFXj$=2*+dh);H-Uq)41_Zi8+$Pv{@7|Xy}__rvt(3y;JBk~!Dc@zev>vmFrNvjqucZ=rdGdlhY$JPqp=&O()x#j1k7ATQIsV6Avjzqs5%Z?&6nN)bO(mN|R|1ugECmOmbI*5a@fc{m1aZo-D-K>x-ydI-dnUxSV83=&)i0S6={E|*qg1B@W1qt-KT=hbB4I-h9ne$|=cFx82(1)M!?{d8?ch#7-;r0pC+pi9D|8A)q?1!renOTV}GKw-=RnTOi0eXLLAJHG0qce61ALTNU0DMuQsk)z>lAXy<8Jfp_-shat@vnXU4q!*$s^xxNn*IVXG=^QjPAC`-3mjM*g2<2)uSlbzd7mKU`&3g_<NH2pn?BV0_<k%fBc(!oux5y~n+6$XQF?5D<3<j(<@P~G0V`P>gs#vIu5pr*g*<!Gy-2CvSri_r=@wgf!#H>+kb$~}l8|vbp881E$MencroMYBdhtvbh?(Zo%s2<#L;mJFu8Diz=QP0k7%F)k>8lF`Ds|;<v^Je&C=?yBa5lH71|c)au*&_EamU+>xAa@?d&(TQ^ZphS7OP#R7wJGoZc}Bp<i-fFy%D{G$`UQ)FHp@us9pM&SM!#+>GKQb2uPrJJSsNzHDW%7!JUU`XfYjGJKWt+m^YKYK)3mhyX-|7{ZMf4Yv69D7rpWxv;3u>t`zG*&V!0Z8#6h<O0quJYmR9o`DHMYWmSFeOc4Vix^x|8sD#F1FaU}2=Ae3I6dC0J$b>cLX*?UXS!$gchzbPYR3qAe5+ekRpzg!apKb7yn2=8tv6Px!Wl`Iu0ePSm-Xs$YBY&1k;v$Az+%Et_2&vRF{O)o#ex%xLJF~KNsf*)e*eDzj;^4Qq+`nL?hT+4~`6)a;2F*Q2!B``glU=Fl*mNkj*f|upzxJp%tmQxO{}Bhjb)BR-Eyk<s(&!iy;Dza*hvV&B&{-~1{rL)bjs4nAAgogOr3Z(OQVLJ|sixy~9ySuZ+EJz}3h=?rySGtavR@DwE*erryV`wr2z?sbzZ|cwGOhgW*UZqGPZL``H9{g=F6Uf6tXD?cR~3<;<x#PH7{?kpcOn$i&U%*~Qc-5o<ZP6w@w~KFaSyYA245$n8K+>9M7hx!>!S=ed2jI=&Z<W?DfIDOGCz-m_w!WK=|X_GPh`&}tN$JVA>(ThpwE{~y#u=f6iY}r!kn>#AoSQC1b;T$t9N55TA2U`+uz3LM>1G?!2@&u)#l%F=UWPt`d9ZlJGd*?SUTb;EL3Nq6Yv$Pg9yjAfM~jK`E2h~^YC9QGE;2QGjN;mnvK8m+ij{}g>Gvi)VJ%w5z|rD@B?)(Sed#z0+&A{Jq9-KiL?bo#NC}h{%L(n9Tyi%W(od9=yu*eaShOgM=_=z2?IPoyQdg{Fqs>*ii2ZV<W|Gb`P^Ei8tGrqz2h$Fw9Hv8=D=2iD)F_FdY?r9=+`Y`zRk@`<Xb=>$(0wpG(v8rF3(G3QdepFxiD4n9P;0_r6~AkEE<dNm<-0eU}prQO3b6I(}T8Ji5$otcjIoN92K1O+OEnsztqnBRZeUEtKI=*1{x=}CLOUL?`^oc^YFZ-<$}s4AnaB{W&o4lrA(*!^sbRU^r2RLLhlqxu*TeCK8)eI74`5G6&Ybey=HNU$GW^F5#@mKK5cIQxk`(2jLX?^@i26!g9K|px$8lRr2LPFKQ!P*uYc|hbQ_6i>ru=W3pO);I@b_3^&m7fkYT=23PGLmI`@aPB-$MVR2TywhG=6<x9WzSa2_K8v$&#=-0H9rT>70LlpVXFte7R9BMcj`^}|jRZkDf1!u4&1ruiCvuJ4&xssK&~j!j|fgY()vU)T&i1R&qgt!mWVfJ!5!y1380&>sfvw6$4v|7Q6tJ;lK>v+^CkAnk6geiVn8xu8XfvR&L5K!q@WN>=E&;J||qWc7|Cu|i|sYJSan69|9eG_<wfY#4Ss2WXV{<09>%lYQ1U7pFj*pzn^w<rrqiMUJjEa$m~ZI%X1=RSr``qpx&+8OI+hZ`k#FTg*0n28L8x(F7EaqOYC!y92K7SbfYWus)-J34$J$!ZG5=J6pVUyy>c~28{|~+zq+Fh0Nm|aX9jpCEZ_97peMx%|LJ7tf+U?7YNow*wSF-zm`<)WtvGXeWviCn5?MeFXS05NF|~{L?-qOVzg5E%}e)6yPe5#7Uu=Z9*;OLb3~s#75cYlv+g}%WY-LHTf?osvz1ry4B?7e%n=FkNbyRV`h~cHYG|0k?J2I;?{vDt8~pSM=t_aj)IUv31A~>d)psSJfIUL$_IP2L7@nf6V-w$wfVHH}Y^*UponL$*{RP1@&n+O^Cl0K{Ni)HzlmJEDivHWA+n?G6NyuYxfza(HmRM^gq2jU}jPgS{{RQudI}uQ%|NZW3V4{i#V<Qn{p*cybpo?!`+<j+lon3Cm3}o~`c1iMNR2f>Xl**8h3AJkn@;hExj$5Ca%2qZ2<N?$ht|l57oCZ`%#gJ6PC`YU+l~b)P5T-(cA4!8wIuOZ_p^G-n;Ry6SgLX!|hnj2#%)&fV#9P-LE&=UAOjWDQ2iwMgBPO!DK!=nl31lUnXkhs6?u<2jc3H24;x3q?Gz*D2OWESQ-6e3_z{M(5g!HTz0i5DLN}(AgxxZ8I@ExxsftYE$O$)&p5pndmI|zK;D4?4vwytw`;#--z_pP%lUsrp@$gD(=CQbT>3%;sG)3g4o7f>t1tXGtKHX%AGRmS3Pww7&NkBlbgZoQ&J9aT}ij-n!shF$_#E-+T@P6WP#+3(7h3YuVoKW`HCn5MboV4EFQGP)C$f=yMj-LGzMX4r^U8MBaw$RebhMIY1?w~xvI0LI-*DI_|H`xOmtM;jL~9K9|tjXJNWW;KVfdALP^Iw(0PAa|2(*agc8Z4K@%P`n1gR0l+iZ$_9dITp8ZFMA3pC?8O<UVzZg?2+L=AY=dS&EHzqTZB}IoCmP(?Zz${)XS>Bw6x>-I-2d2!Gby0HRw5mG!EIoJ*LL4gA)+yC(1mU@QH1&duti#g6s5u-8Jh5%;|(&XRWGHlO(04rUzgd0~iHjN<~Xg?6DsU!1jMH(a?HgYZ0jYfd>9Xu!lUgE=NvxJ5S((91II!Z!K0=i~WQOF=bp5W0qeTs5ay<_A(k|@TA9!LH@kbt5>+{#?EM-&+p(U&gT^=1WF?f?@h<z)Z%Ss9aU6Sgg2g>Gp>IPn671;PC-u`MNKd!d8dlC$~}#Rcnle#PFwBJJof_dE+@&p9?z$f?opDXqq1y&b;Oddqw**~`&8gMi5BT0Smyb512g)fb5;Y>M&yAiAz9DL=V2}T)!xcvRs&LBP*CFR+Ho-|I&H|5GY3{5X+xjVqABLOHkI2X{M(TZ0!Az;sWV&T#r8WN8@<#Y%&w;Ltn#vC)?m$!ET9sQ&#MYLC(P_X_b#AFK2<bf=etx;Quml_m0q5{u*3u*k?f=|idt;#o_M_bs>76)6@xs8HUZml@O0H4dN(|Mx@$Lz1y2N3F3KU<{|px^A+>tb7A7nfg0y3T62gO`Tbaa-;a?4EWRFff))vj*fE2pqfU<K#XgwxhkAK&kwzTsl4~BKz&eIHRHI31J*4eC)An4*|LUJwA7u!|v>5+82Cnj!CT|V{gJ1O|QYe!xsx<lbiDv)Rv!il2&l@e86?nyXwWzUy?VF#r>9v+QVUF_v`uwxoSW|DQCtBEfRhA3PuH6!(q&kU#kJG-NflGUB_RAmCV@lut0yxTg)vOBDWvd9XvUw&z1fo*t7XdN$m5=<=UyrDCB<_$breZ|iRoW6~DpCyJF2EvT7+U+tTOb;&d<3~xQAj|p(H~3uS|I+y;En2_!@(X~gQBG|@qw@+HJ*XRQZ7vJ}btW0F>K?7!puw-6@8XD9p_cBxP_b{Yk+o8#l1C9Bv-3u~ztu*DXh3z8yl+dTsY{gO43yZEWYj6io2VqouM&%bI{U+(zGXX2#VXTA@#Q}|^;MConRcUISo1k2t2Ez@UH^AVdoIZK{L_B10+|&voseB#|3jR&ImCD)uXjTK4-<y5gKqu=&*YzeY1M?XrJqPo;JpMyu>@WMTIhcg^K1A&yJLgK!7%5uDGt{`M27<1%zey0?g58v<RB)I;UOzI2#f~F??Op(67QeU%61Z_&rDhCVx!~;cMr@1h+aT{Za-$V+Ii2r$@8Y)VLV}Rc0a@DsvWd9zXSW^`=}T#FT+lI(-TL8TI04utTvX1Kpa3!u0xBYRw7SXt{yYSWLMw&RdB(hcM2;@beLEf2|gZcLh|T<>`ZOUWnSTl7%?~}-)MG5CHqFTBY0O6YMp>Z0opVH*Yp7jRcOY=R#fw_Tlch3Hz$4F(IE4gYIar^kkXiR&odOEu*!>>!7JDX+4MB$&D5~=+WM^m=)F`a20zHz5{cFJu2mdP&JJTadeEH^h2vL`DMAgRRmdhyn<rV31Eik!KhA($A!Z*Sj#`qn#kbLfX=)kjlze`nSPK^Xhmzl5T99Wo3ZqiZ>kH81#5RF*XJPLwc-ujZ?*#!hyx6kr>#|$dws{N~>@XtXp|zSschXSUoeu@7;s7k)0;AHmK$=oj8_)%m3i+nICKZjvUzyPA*X(@S1x~vOonJvn&R8O~c-C!$JCh8_t4+^|wo&yEjs0XRau$F|$7HXXW?^H&G4kafSIHEtC3QM?+<-E`2uX}~Q)1ejl117n$%16$L?+eR28TH9O=OW3i?`S+v`mp)#B@csLYfz(0emSLqtzLauTJ2V*Ay7yw&}3OI#`eSXUefO{E7+U$ls|us;_nA35Y&!J6Yc*9cl`cfX*ceI*ZYdUZ>nc>?l=@%p)G(p_^XuN9isROEEky>n|Isdy{AYh{f?*BoF>Yd-JS*tczhL)0wNf=Fw1dIS`OJp7a1NJBPSSk6sx5^6wsC{lkA;D|xZn#>@2JSlvZ>D}uO`fSu{y)}xqvBN{XaPOJ9$8m%bCxI`G7;5QIcvXvQ)g&%QY_t|l6X(l$&R*4(qkfSsm4_QmwJp_rnGq7N>999nb$+$27=R=A?;Jyi=ouF?CC6c7&t=(LlJ<7Xbm-qZRu8V_j{SFqubvB9{+l@nDh8HbWCU1xFP9a&{5QcP7S9PTQTj+H{i1|DF#La5YwDeY1iI}vbktix>CVbKGYsFfGgaOe^5Oq-bx0p*QtS7JUT>lVh5_#R7h*Y6Dn=zI$_1W1OzYOY^YE%a9O{QLIa)rre(4r=huqrX$N9YLWpF+L%&0=mPl=Qi6vKd{~3})nGJ!x}J<vKXUlxJtf0rV4zk~bvB{8OGKU;n&n(=0*XnhY?(p?1!}*VwI<Crt?pVQ#aC(=gW7myx8J=ukg~&;A2@6FGpK3!(+NN`_w_-ql$B#D{e1t)*B2V@6D{LMW%&NEd;RL8a;H=)M6=6YI5Y8>eZ8P*|NZ>Nrjm@G7-R@UM^g4IXHS#C6Sbe`i;Do6tAPPc}{~2I+!2HU5&vloK-erJ48V`nd^cgf2%^RF>H5_~&v1DDH=uOK@&jH~&DamJvK=12px{fcMq5Ln%ZvN{g{cj9TK`<57K{6C>Br5;*!LHs9xcc5`5Zd0uX6n=oBMJ0A-Il{X{h?MXR6nQh-A8DoBV3-F+7qXkL*2<O}*tAT6jt1<KPB*m6bl$EJU`B`?BSP2DOQPA42a`L{7e8QAb#~Z>6%D&Kk1_2)%<V5C1C0%8zMt9^ce%SB1e!kU&B{hT)8BTiMV_)ATHt*o6gZbH0bDZI@Ip-HzL(OeXkSk$}W#7gi9G|Y7y?<i^lG(Yt+^Xe!`xGT#w1WO!s#}NqZSVPV&r2}&hDQ=%-`?czef&U+f<0%kFvW38?rVm;!pVFa>wQ*PvE!rf<|+!g!IytZ+|^fhL|yW57=yKg@IQ1oo;g$Rr=#yKgESU5w}cF(csHsS@5aYOoI)(5$7*OBTGxT{dR)j}szahIMY}KSd&59Z?uAND0fM*i>0t^b88eH{OT%%jR3%^>C^d+G4;k0NkPK%>Ruk&e5SI(`unte9Br$wSB^vCyOPBSzyb96a5ZLeAZe3YBF>cJz=k}1j2@xZYgw_Q)+3+FFp3&1jz0QBgc3xR3=6S^)?Yt*gUw_kb)PV;2yr)oCoaq}CJX~PbeqG+_d)svi1Fc)(#J0}zNAeB3GNSzHTJ5*-*<7~I+Nhf;2?n=@IFf`F%@`AQ`Z2@^#~7}CTZN=L4ELta`>i<f9?5dE8wH>Z0nHk$#DV3J`qy^=;l>x98=~g~odds%A_T4g`5GFj99-tKh_nSnlMrZ%<X^52lX2di3~-ECW`JB&1uDtzv~OcN?!XaI1!eHT?jzU3WEP`J<L9vkkx$=aXaB9$XC&9~D`pWyJ*hreokyEX!T2glgxV6G*O<eePPpZ(@M-1O<j@%=WLS+YTkGLnrHm=00My?LXC~nU5&k~Mj-LNHDE2PGD5WPs^HZi?ZHn<gtze5qv#M(mMJp-9tK&^Zw?Cch{#*%PaP|J=TLe7A6zx=c8SB98%|rT5XI3gtxe~<_e->HNR)qie#A<X4K)cAB!}y^X?vqGFP<Z(0d`L~mwNPiI*bzNl;pE8RVUM9%<{nEWxbIM8%=VM2EM@+gV3aP<_62Fz1QygtHyun`c|A20><ML6ljMOt<sHkxHp6xzPV3o8x@na;2;w_A)DF1NA=8S(YF4NX2h|3MS=OVa$`@=P)lEbP3!H}Q&;*`H{MES3#DyPi%yTD0Ck%}oHMU$asP~_vsVr*4{#4rGE<}`*@;XyMoD-HAGSTcLK|@1H4xn;_wpioPpk(jalTOQ_)IIipME+aza+j)RJ3ZGVe|<Zd?=uHt&2iJl9Um+QF)`yrZuh_noh-|cLDLxwnh1|?yFQ?1jUMgUOW}(?x?FeG2(P!@0Z6h6lVlhQ<met7At*T>OyXnm0UHMP52o)?Yo_`+)E%q+E#WAvUNE6?Sro5r{<Jp-+eknb{BtEXhd}^+wu-5n(?nIL`Mf3XQ6lRM=9R6z6l2hVl_GKgAjn}0uTZUPjRtHkgEuFsiiC$XmGa)N*=u6i0~#qwg8x-~Np4S>CCf#5Dd~^1O%KoN^SW>-n6K;qZb%(W#|I_(&Vzy^k|cua3dBCb@+y>nu)G%$ge4uo9%C_kDkPDL$!#zC8TW%GAqoD-SOX!n#%({9-2GIykTfv8v-25s^Ut5VZ$Pn$SPda!2@<0a;Paez4~GO9t`=UF#sBnWm2Ao~GQ&}X9g8PUYy`m+yT}SseY>ER_x8)O7n62UMqn>leruS4DNIAE{L=;i+;AxD2E(l5W-W+eyQws^7^~rTdOcx<*X1cTOq@pjn*#5g#C)2UK+pvZbun=0bMoj$O){J1uDRbm;uUqs8fd^IlirEWH=1NN4D~73MF??Ngs5r9t_i-)A&pEo7wPdRV>emw`On^;@6Zy!*Aj3!jF|uWvU~{nMc@*orW##O=mKYLmZZZ*MJ8G*K;}C-Ch}r1U8-(n858n{%c}wdyc`fdjM|+V=4QeD237X4lg5!|filV?l?H6vQ0R0cq|o2c@3qUuZ!Y}C-X*ZQf?qe8t!d{hGf0nb7eq7tclM(FDw^=ps}#*e4q6#4LmM!d8fiF!gU4OQ`+t$e%$~m98sh0QFDlrdP6`UrGHePC-b3QX=PrK5H0vbI$q+<<_Cybi<|s2I+Nls_L(zWUH(iIEK<Y;}iuS=6grWvDEa0-{wWYz-+K!<9I^W)}WBaK8SenXRFDuksO=g}#^mQ*sg`AhS9o<+%3B-;B{;fJNYJ0PUjGS{i!CPV_Y6Ykw1GMQz>sCi0tKlbSY0Y@3jw02Sr7ZArx}%T;cF?a~UzjqpLV2ZdT{F^7jD6IW(v8x&+9HL)2BmoXPxar4rkxFf*S{mTQ<9l}a5f&q{Wr`?^;1-N6oG^^UtWgv;+P8g3?@e-iXdWrqxbYrX~CVc+M4Kb#+RGmM8{uUIQDhRErKwN?`v-+Ba7g#%p}HJEGH7?RbLoheDXKC84F;iR}v+)AjOGLY`cUqgRcjEgkY?L8f(Y8Do#M2l+pd4*%t?IH;mFS#SU>8CKHg!QY1PgJVgk82=hG&OLamk07A4e5+bdP)>O*laXVM~$Yu^h_B3a2J7e-H*bLvDYDpv@b3}mgd)QCl3CU}a9nT#WV5fLbpRg)koL|Iua@Pc*AJR^|XwPWulXxHLwK4?at);QVNBp55k}9W}_t;c9_K%iq)ykWT?UCm~GtY(a*B(p)9zW0hdvNo)gcZ?v*{v%0RA#rDGGL6(P!p6O7g@mSCt{w{dRb(3i9Jq&(q__fSzk)kC!!24&VV4e1C3yJvcyqb&p7}89*Z@7i=es4q*WnRmH7V0pFyxo%H(otfysT&kLL+~ez@C6joT&@NZ&8Ke)Ao5QXJU~3K&}u3!Fe~G7hHXXXb!r9WZ>kAB66t6VAKNH|H?|+t&=?@db?^708x@YN3(1rR|8L4z*KnHR8Jn3%Mt>EINDIyOWv~>XylhVYuisceahy-Z5wzsSy67Wsselc2k6!%CnX>mYIYgFIol)v!>aGq=zFObW?03hT~?tGI}E*4mQC_|9%1SoC|YA%aI>za8~i4k=0G@?_d**fSE5SjnO6TZ`$K{=Ri;n_2@k#3{rVP?DEUCG}NtFQ-fEg=m6s6aH_qyL2(1@ly{)qy=ZBOXJmdJB@IwIIV$$!MO)(3sY;AAe(Vx|LQG@LW}knD98%A3iWTJM^Vw#qfpnC$JGPi}nSU-b!LW6yuxaIu;Mr+zq*Nbe$7O0Ty%f$m*H2LzB>k^YucQ!~gJxu~E}Js8n0$|pfI*GqsKj*W9Vj{3C#~g*M+J;aa-v_hB*(HJZB>%f7JLcH$XhK*4m!}qJJ~UoLnw0OyV`xeNOBmeWqroh)rZ`AfXU+rr*6Ct{9huu+ZWe^#1Gkn&P%B|>S>AOEWdN&m)>W;E8kJ#SI9Ml#Rz+Ir63qULTm5%BVnd9a5T~}3<Ldx;e$2Rw@@T#-8*@MPN<dw6IMaS#?x!63?MbTCGU<l&2GxLWml?1>MZ+aSM98+Bs1&Cb84yR%%4Nww&_)dCVyb~n9z=dIFD_PM{07%@TUeG_q}SlqasQ;ZokKtzsZ@EMrSiO*MJPIz9u;EReh0{)rvITJ@q9hF~=8g-FEp4xKiy3ht!v58AuzVlOJvDsZRXeK*FRBl9rE5N`X=N&B(0xOq>X;p~1*C)jS9TshtE7wG?8XOwrFlxj&Vc&bdt^Jauo1$l@3~M?4QGYQe!^SBA~b(8JdNWolA@Qu)tGBS<e8NHnjLE^%uj=?n*8^HW6`HSg+Jb&$kjP7QFelA1jIb}LlxQpjV#i#vZF!oa>pDXh2I<}kwGxA#Drs2Jf^l$hPF=$lICjanSwf&vIU+Kfy}B>pg030=z!(SX)Y(o5UhC>jE7Lr)3rmm>z{N1BWud#r@^GN#~#A;JrrlVlu&3aR#Q3RP+IC3wSFTm`3zj5z;%_5fZxcHzrGtViKM%zN{xsA#CPDZ64*ES*7PpNU3lLjEc@1uCK;{_G=0LA@E-J>QxQg!~_<GXe}-Syd4F<`-dtNS44-#<1h5h-udwK@dTNp(YiH#7^M*oDi2ypS?>yh%-fK$_;Q!-*Ype0mvONDs5rF<hEQDMAFq#wycs?9<2#FT+ge9x@3WJ)5wq1-VVk84g5YBb_#h0%7gRcdq8&g5i&PON{Y$7Su&6<@z6F&F#2<E#j>OvvaZoJ+_18pI?$XCd6Dt#40k02e&c#ks90s_P?CS~(~xk)N7+W4!pFPCYNIJ>e<Wd=i-Pj6Y66%-^YzG`^9@ISj@7$(xPN5C!f<K{SPdu!$)D5x3RXh-$(hbX)4Y*5^ne9TOeHjOoQm|hDRP5Ie|e$`qUbXO4e%TMG6{kBQqr&(^#rLje`NzBfh*Bz5-(=l+gVXN>Yg@}wP^kaZ02nmhRe~lhy}5fps$)6h1<NJ`_WJsI7+H`mh=&fi)EyQmPOjpC`T<_3aZGg3=}2-{8ofw0o#I%Ov-)d#)DAljg+oASd5DME!jr){DNVACi?V*U(sjyL*mc$*adl@<ySJUs420DY{pI7kuc+?2?|5dVqg5$*SJx$_a<yyEchifcinELz;k++CU+}eFCYzD`V+djsFeEz1Fu!J@IsAD>fEl5d~vBUyb1tqWK@)_91$1+F{x^E7?ct2cVIPb^Prg98M`Qti|({33^H?e=J|>z8c*Yaouc_r)yv13`M)MecotJe{zx&Y69W_*D_pN<aq^|~PMz040*>Yq*VyS9DNP-?AaGu8<~`hZz7LyeR6knbTs}b4HXZO$p8bl4`e`@@gqbli%QCJ2hMv?#3mOu^q}(9t6nde5C!6WYqVjbTzi5G`EN0RNY-Q^A?Q5QU(%Ay}k^v;Do1w`R?l3f1V7Zcsa!afeoJ6Dp`z4T|l+cSEp|)o=h^}sCjReFv#0RvD?wVRHE4!(ocg!vW{ngx42~qk(Gfoh}ykLf>$A?<%;Z0kt{a&2;zoVZ8@!NgwrL%hGv*6cZKNu)$$XhbsQEP0WCwBl(OYt!uu)|}wA`!=I&m=-_j~&~2OgAvdrqMv!=(p~{(rAdT;#pCHAjL3eMqm)>pb5^>{J@Z^UwcbChEkCQm`Q!n_=B?Xxn?u7#UZJG)iQzDYczl_Zx#C@Ne9_%JLxAa;9W#|TAEhQ|HA%&Xh@PnM_jDyoJ%6P?~>RM^rF++9#1h}`b+KMU{7zgIvXfQIR_brmOZ3YZ7c1lhm>xGwfb+jIu}k8XwslE3<?vt1X4D<m&XO_X?7rAs-Q<JHMlR>0mqw>C-TtgF|H8;PPE?m#W(fGjOJn4PEM}q#y?ZLOSC&YWzoi%Aaon`le-kOl@cnDMrY6O?)|E4m4~Eh#3b!MpHNa_=<a9e4oE1QUvdI!)$uA1W04l|iR27zcs~~MIZBjUgLf9C-&{fHdGNoJ*?3jb`<mLo?j-fnd8O^)2*<$pI#Zzrk*QiBHior4`hb_z6$l-q2G%EsgVTSk5gSj_e228~LZxNo0IH8w$YVQ|fr?090Qa@aCD@WG8&&-BFfrUHAjG#QsXKHTo~{A%sd2?PZ3SIxq89bSty2N#Wj;dTYn!TZ<P=O?x(?1_l()*Otlw&Chf9uEU(5?`Y9Vi<rZ^PpbdXX+CWC;iKyZ}MmYjTEQJ4VtU-UUmKO#kV(H7}6Q#R*K3d^~L^Al1N=7t~4`6-AM!a^R5<}_0T@i;j(OBsZ(NT@7AzBpk^0hdKOKGS#`5o$mLpt1&$TLQ<9o53r5Xxaak=JiXd15>4$fSV<HFiT|`6tL6Q%uKG&^Lz-qm^-i!r9Y=0lRE{vG{qGBRPU~UDyX9UHRY8?VdYj+R+^?(Nw*P8v)_@*fQqP@5NjadK`yM$b_MuZIA=FurW^Z+Q=Ux$Non=vrmVY}{$i>|cNfza{9x(e<<DVkn+0a7HR-;N-82#`^nsaci~h7|b{t&JCpmzZp`?&Xrn{v;vyOL2h=fG?&)c}Xgl9)|`Zb5v<ms8Q9hBqlhO-+YAfmw+UWX7&Q?kh1{)+H8T{KlYRxoOtk%kex&~8NX4CyO6SL`~DG+vMD0s>bQ@y&-CH)5f!tIM;?2fjkrR#zgrv4nli)YWG?9jiVT;IS+5tro(cSG#I&6qr9QMPp*S%aOUpP%kYeC`>V8irtAfW3EJ_IMOkqg&oeg2-@}(XR5+>+p{C%*O4G{C~*OpY4<yDg`3d|G$3}oQJ;K#vSyL1CC@n17RAW0C5~2w1@OhV)KOf>k5m~-jzCG3*xh=A9c-Xn2+4Ex4rMwY)&vHhB;}aUnOL|`_U!aCsAxpj>vAJuC1rFgMnpU#XavYV3x>4BMFq`r%pLhj9l+aX7H;}|#0<13gM6hT(^xr;)kNutG7?XngwaWuicRpeb@t3Xcg?vH${q_AL0QrF^nxwJUe!){tRI2xV$ih;4s;T^r{|j@4v|8g<wkS8dA=TSwiP3DABf&b0d)NVy2&siIY4Qg4zsHo(h_^N|0*GgBY;nc(y0|+*soO=d>)kNV+e(VHth{H2&I%MrIaFnlDUaKaaraxfeRx77XlFi8r(n`SIv}t?h@fBqGOs3A^_QY{90Gxp7kKh4;?>iJ-?26_wq3mD_ZG>DpPZA;`?5yDC)LQZ7k5jIpCr0%2GWah4>rPm~h<x#$g~;sxcN4Vvhz0l-ZzV!<#?@sNw;8fb4)rvIr;wVi5}Uo$~YJ^+(cMWX=i8#Q+pql>_8Y*XjSvcvI8S;eUaCbl&WXr_4JRcT*Mfw9&eEX3_DG0U0tvLGVBXDmSr-(hvQFO`1DuLU!7}w(EX7Fzf!ESY(7l#o?(Do%^iZV~@Dar!FA4lr=9+J`j;zkqbw)fp;4`w}Dl;ewWMXR{wIXd+u>~EI13wo!q|36nE-tWAES7{%6e0x9NM!nroqzpVodfzoolqd)=G1@97`6nSL%sfB~((+(X$@2+i)#Rn>jp!|!OCP2WCe`rgf5`L}f_UJ#{l&DL05KShBZP0>LIP#r(He^(uT0j2%N_!l}JOa`(rTY>z^K(urQL}g@5K$Y=eAkYL{fLV+~^Hd(tns88Q7+hHNuTl5&W;2Tni<N<(>IRFaGZqszoI*op<?{)(j3!=}4Q4W#i|S~J7iM9XrIrh1IpBiqf)K2L3WA7P6H4F%1Ui6-a4d+3=8_qa5tss4NCBR?)O?jmTAEDzz`=t6(F0C!a_}%k1mMsU4Iv=(a%?u6&gE#!fY*WxLO>UE`uPMH@Cg<0@X&w)0YRkmXb2+ht);xOHinp~gxAkT0xk(#Va*)c4La6V^}Qr{5rrKx%k>Z2TcrWkK)zcEM$Ve+)yy4X)eBV55Cw`IYYNok-s<Cg@z`bAK$|C`)Kbc_+4Za8AEg{-xXQX$QSn<*(QX+_-zv&ERC(+M+wgYG+1uRh0m2!>_qg`+_TLAH_EagiKI&0=WfD&=X%WSDQC#$HgT~4<l;NDvKzFvkJx)gNHnm$OAOq7dK#)Ru0V6P$)=w{dehQ?>9z2vqs6^;pZ_j!t{mvzzKR;P6u$}6@Uf<tnmr2s+Th1R>j^fg`$$hgx9=3^4Fn}<cy?L`1R0~FkK+!v4f>QM`;wL=O?)5#K;sq3Ix6}L1%R9cPa@0=38g-lXUmogPw^izD9C^5RQ9G(GQ|;y~vn{r6<KyMhlenZ&ejUG6P!ohg|LU{9_S^`I0uzcvX{;?anM_*M!>D+$7lt|4O$Dk3gHHiR7Qj4gAGXiCDeKnHj_ta0*U$HMwCgU4Uc);b(uiK<E`9%@jOU3XC-p}zR0o3#pSY&J5xIz9D_8&-n6N=+agJ)3aztM`_11%d=65kLAk&Idtq>qH6RNQO(k~dE)7SPWB-(Hx`rx}(-`iCEld;%}a#SUg!HR{Nu-Nq4WS~k0E!M^YCoFVjpgx!e+@&yQ9#gt98E(#ZGN}^_$~;(9VbVWJT~Jjo8v#%Rl?4ofHXh2U<FJJsaNo8%Xynmej>ZIHFvNf`7+BVW$FdxZJeak4)Y4d3D7BCRAg)*22_$jh@z4Yx5*_Wmv3d0ZlvBqhqfc{GnjM4?p^Tz4H^t7p?5C&e-OZTf`rWZA{Z{4n_iY=wm)E)Eh7PjT!KVKv&ONK$!vg*063=gTy5p&eKe<HLcHrLJRlrQJU{PePT|7;zYdNv7{SRZv)3f??x^dlU$1K%R&7G4>+EJ;`%YV{7H>(B(1qfgg%KIwjP3Uxzwr;mOHO3^0e<%Lq-upD${Oamx`{uJ`l;d-ju6tvBgBckhymRXUtXPD?>ABo+jA0}k#phe4`q0S8P_9w2EmfmJmBJ?GP*<7b7*(q29KHG)u<N6eU=37ov?uJE?^Ce_j<uJMo%5^D^s!VD$P@tZoptrcmX2d>EV(&9l*VJ0ZVioB#n^YBsBl5{PPUy5m)4eP5D^}ZwKyI~HB4in0N@@)a%@2cd}j>)c%;2_<y_uOqcdgKJ?qVizf!o@nC5DcS{Z+u-0DLNZ1(1}n{k!7z@QVzuof^C6u@XqJQwJ(IzFt^HUDw>IM?~~zk4;L;d<)6<aVE&*tqGY?$PuEML^&I_F|TeT8qn7&YV@XWS&wLjtR}GD9r@NgBCPTMFTl7p@AwKSkd6bt1GAJU{g=@lUc$|b?svnXOgBEp+fmu<(314anqp)Oeqv6VOP*ko3nFwiL{x%DmlteOp_IF?^>c3HP^8EvPqLjR&|;@>8bO^R?gXW!5mn9)BL_=GiBBfx!s0F<k4i(E|tAmQRC6br+xeDs@ak|t)AIR94oq39se5RDVn?lv0aV2!n<|V;z@Yg^Z4%SEOBdJc1Qf)k~U{cmh3ZI?#=hSBYxnwb1!RdH`<<d7e6oLc=Y9aH2tF6$Tj!K-aYoboo_D*ZKm8bieAQYfJmw@;ooQ%u>NY`Se{MSj9DbZX=nR7U95|@bvj6a#fQ$(6dd=Svpf3<L$>ae)@~<kds)40OJ=Cc08x0wgxF@(TwH+qhJh3Y?O-~A1c>phJ0B}Vk)Fiv?HN$ixJ}QIzb^b%Ep;gh($u+jn6Cc5#94QnIA3kdtP^eYrwtfP8Yns_&wciJ98?DchOiJQu?-U3AjlyhAS3`$L172cBt5i<vTT>4&0pJ|l;VDp{1o*oYqLo|lBNbfVK+^h-no?S(B<XHx{0(LwdHB0ZT^njYBqK>o7}cEwMmoO#e1)x{p65Fx-_|((cbUWmMd-UMnoT~g8Oc}r10mXs3rC$W9Q=LsgXgU!KvrcRE?Lv4g^gaJU9>k@DTB!8a7`HjPr<53>CwuU|^`AfPom8#6S@NmOrdCl?|1*K>_1X02mUH&LjenNTjDxkcl5Wt5Nkc&NNJ#76J!nio*vOEKRLg^{!xtH`EP1Wn5c)@lR|Rc|EXkv{8!MGYh@pu^Cum`bW{IscF5Mb@ry-F+YW}(zk?xtD;%<+Z0s`3M?`Ubd~0V*&a!w(iR7V0o~~MiegfP>B~q{H|?Gg9=d!3lXe*QVp2Ro!Fj5|SUNCG!prr*`#E%ghplZd?X7RgVHZhzwVgg^m2{fDDTE!C6~b;7<=ilH+ZnI|gOT@~TQmx7*_Hr<XFa7RS5SROx8NpJJUG?t%nGKIQ20_3x7i}Syej!1%K0r)V1rMkHuRdDS;R2$V=Ll5+ouXAIW(dQNh@0<;Bs+>nrl`e7R(TmuN=jlDaoLIccc?jbX3Zw(B`UU6Qf9n)m%PK5?Uq^zof^`QYZpvNgr?0Vqs@epH4&i@$_lw3LWyC_+bQ-S2W-x6Py>sK(w)ezy!nTOBvYI1RymTDQ2?YTI0D1Nn-{C1&p{OfSo%Z8pIM$|Gv;si?Icyk9;%k&D0w!blJaAKGk`}XRH+-ePB`WS#$#Z)j7qSuQT+nquc;6#a(%i`l4UMUmh^6v@gD`qy$2?#FnUYEPVHu$}HN0BVBI=W`>cZ4`<TMkb)#vbgJMI{zO7{xsa(?(V5tV#HOZyKw_NtP$`K&)Ibj5#y8g9wg3}@oY$eb)YC(AP3h^iZ;~tN&J?JWVf9S?ydi3SOB++HKn5Duyj+-sy5vA@A<XDlufL@4ai;E`4ri6PM!Id%P6*)?1e#P(nI3C+IN$>GB)bbpp-jzynDdrvFXcc6PQeRK?7(-`AhR7vKXbJJ{SaiLI9?g|Ib00<(yUTF*Rj|EGQ8_HhW6EclC?sGr#&k6)`7!hr-axb<Nac~-#;yX3;%e<#lB~_>wo1_o%1J&Dv_@GZyH_63HHYM3~3h32!n3pAXx6=#+^INY~Z8kikhZcYH`ncIxiYM#RLs~rB}nukX@bG{2WBd?)eu%$Ms+pfsKQm<KwFBZE0Q4>tq0~cDKxfHmK`UF$fe%==<A-C+Bu~l09hm1T9+V-zD%K$EjMak_jsCWN=Q7M6y^m0{fSY#gAJSya~nHdZ;uhEhFEZVAW|ym5Pi>2^3n6<ItM%>SrcyNpqEAU?kKb6<Pzy(YW!S5X3LzJIsbz^4LA(WiZy(5~GIB+a`-|MrJdYT!ytCjicH8FG}{JJFk^#)C5%_{HT__p&O;e&7fC9dGpywRIUp!wss2p`+x)Ly1=KVL$<G=>ac}=W;&UZigWfrkZ2}@$zk<p2Y16sQX<{KW>*g@`WN#;%_Ex7(bXkg9=hMB_LsU?fp??p{1yOl2Q4&$y{D+UIDJp8!K8RDi>G0vtWhYMyNV<`*DPsPLHyXZ&%K`X;ssgrR0-;*yjJYElcB2WF)whavP-*~+2AtO^q{nMb2{rp<btO%fOZf$4Fy>*p>C=_pl8jhu^Cq!6vSrlW#9k{KA*uLYeEv3R5DCTK>*>t6mV=%s1IM`7N{Rl{yk^?+=~*`vWSn3b-Fz^3?KJy>p2@n1aGz9fe{lKe;6T|?0cvJnUEmHKgLRefJrC`#6!M+74lU*B5?;Okut{~#zTiU%`VnJf>ug?m5VktQsW_fY!o|PDa;p|bb0fAwangRDoxsdhLS;$Q=pf4yrQ0KLGJc)cq9t6A7{|UR>|Z_2Lj2hTT~93G~)Jc)*gbzVZX7!{g8n$y~IN5Ou?g><8x^(d8^`}m2jzpk=D4y|N6kpXSEGbVAoA)(+JBT3)ziU-Kvj2+!vTJdkIE{Nkb3|%WwcR4Q!@c6Yv#n!ucaWsikDcC%hVehy(i<iPr5zJp3^#Y6skZAzWWyBJS?fTn9oSet%K>U+WXr?hc!>EPum-^eyK@c#)|y1{nHFR^%g_b)rB`PoW0hgKTBi81_WX(JdZ+6706<12Pd)0$ac|P(!JN(;Bv;H>pVWX#y6ib7@o83QQXG;SrtQ*Xvf8-sRW{BiZ*ds)P}`K<+Ui4374VIq#zg&+C_M?e7hEFrGtP0yz<g*c#@L$a4iI{lE)CB2Jhq3~_l}prmR&35LXUge*3s$!?_+MsH-qSkpsNV=b#xh#n1w&59&C6mN%!(|^phNDr<ho3;lN-4GtV%&-btA@E5a?t6XjXtFF~Mo=K`0ERnS^_bZtzlBUaEn_BBw_nIwuXZ%i80vTsfD^y<98FT|ym-afqpExuZ|qZ>;x8P);>b%GINPD{G$ykBHY#0nFrrK6rqU+uN(!IOfEZQJIi$y%DOR((=`FBb#DHQ#C6NY!@ip!K6Yiud95t%vnOywP1imGUnG^;$SpJ5}0du-xU3j8B5M1@Vj%e^Wu^ngs4+Ac4vvhEVyq<CWNLW0>o-iI#_40D%KtTymm)^^;+WBP<)I63(NO<};jhBLs?&^H6QKbi)Tij8fu8H{BoCy?R0s9oClpjYLfTSpw|DNn5Lv_ET*k8ellQDZz&>*c}t<HEFE8TqWjEx+=sCt2g#}Nl&DAi|BA89Fn6p#q%7i5NqMm{2Ny;Drv!`S<|?UL<L4daH=W80wOC`QPRZ)cy`8|c{x-}1`>6Wd;fFpV6zzQDlEL!L<ic7_5yk`iD6N8gOaMT?qbiURzffJs~~?6BFFaFYY&EcI+J%nldNaJ22Wir;y0H~t6kj}Rl>R{a1V>Y3v8q-eRToN_v7`@q{T{7`@eQzi!1($Ji?I3Ip{7}q7%Ttd8f;m`bT_}Q|1*&8Gyt^T9F+I<uzoP8<1be8=?7y-IFfVNg`WP_63fMFXLc)P@l(SoAguMYw!Kj(vZ=E{?3gr%TI&rPdkiBbl-2SKJI?_A*XOOv<=a!$)TCGofjjJgXl+r?ZGBWNPR)&^Veam`r}T1ISuVtAmZg?C8F9dnQ&vK}t7#ZC^OC>~fzAH3L7&0=S@`z)D1IJucsw)wT{GDKKT(N6~l<+EcOfqF*d5wIcAruM2FDp2&EUsN?{6>BI$Dl4`NYwu@pzF1bbs7mKh%TxD7cM*bK48L!XTn>Jv1rD>121$RRo<j@zfgs~V7$Y&w#8KqtZO~{>E40I)&}fpo=F8bK;MpKt-<XqqM;O+qsrJg$NENX2$;6vYCBPjun%#6&S_g2MaCU)&s<pwISc8>h5Cx>+q<Xgipge<VV2oA9bp-gi0jfL@&3BTxUkZ@nN~JXu*+}+~nmgvH;rfOSjTY*iabquBlNebUnijpfy>YX2p4;gs?=ePq<6}j}{9iY*ylV_@0I~t*7&hc<=p5Sz8DVpM#-~JUJdO+}rR&6khdkeOsPKk?=p60r(V*{!Swk<CC5kY7kS9iG7}{#NDiY&>7lszS?I`rN_5MSuzPgp=u2mG_QU?C;B7Hy$b8k4XV%kWyD;lJ1jW!iqiaZs_G+X5W@2CTCUdg9FRvQEbZU^ps*XWkQ*D%EiWd}wxC3B|iLao_R$x5u`)@R19Lx6$gdBq4T3_<8Ve9<GNpSKT)yqWH@p)yg#!)p|Pc=HrA3Z~YCoV!7z`|}-7oDfaX0(?4d{vV713-s*OI)Od0vF~_L<ll1K<Dmu);B~hX5|&fLOvLPu?Gq4L$-C&s(59AS^lb3W52j#oR-@N$$-DjoBM>^31Kz{}q5D*ATr_%a^^l`eve9AyJ<{<(e}Gnfx@p7sFF|EMn+<p+tQxP~B$&@Lt@vxK`?H@N$R$03rX^`VM9NK#59Zw#du7VeP_$pr@#ElQ=Su!N3V2p>L|-z!3z9kzW`ZtA*J^Dd<nj#N$GOrUym8IljZ~D0|8qRCP_+>Z5n<3`U|M|>(6L9AN>Z<*QDFJIZ$@x}4CUhbx=1XkA4tB-D!0{>C;6vqI}8wtaQz11*fwiG%dBL>YdtIwca^uT*)T960_i~D=rP}UXEj@-)p2}V_76w5VsEL3LvXFCyj{mtMGDN2h8oOBj30LVc5dcjz!CUd*X=JoV@>z~9gx2duS7q>?_{}dKZ2nW13IL^WjQ954ZicDFjx*4QHj5Px9OH86$JnHEVVqI({DVSgC&J_)yT6j@S1zQJkaet(pSdNPum5jMO95?qx<R?uQ%n8nU!`frz>GT;il<ih6J+ZK}eJOKUvEkg%DIq8^axgaV?ZKl@Et+SEwfGtpcym$-@$YUmgl`AU%9H5^?SeVQnW%lXAyEz08m+1hqMGM6Cs_nbUKiCHNOo%DUMmLHIeL-n((fA<E2RQ!yLPfK9yq&YmP?ZIJ%On|P}%tmbghrb(!2Yu_mM(_CNGWEhVw*qgOq<+3Y3_2$@yZ)Fuz&rDN9h&h_&WVc-ETQHi`j<iqk){Ao7>-RRFp9q?lP79edp8M&|SEC(P2^GNy3AxcfwV^^eCuBEnT>yXTEHfpuBOp<cC(HmmxyyI5Va$h>4{{tq1`J3iA^qwkx?GeAZC4iqUY?9Z)UOTZAFvfds6QPJ+Zix_OrC_UTtYcd@+9<f=jq!j!{>-^BGTqJ>GTVj1oz3;p$Xs@#O~AzX+BAkos>s9^YDNl3jl2>4ky`*|CDf6VMQtkAk}zyM!4-Y)m{~x{K3aJ#{IrYAUDp!T=<Syp+9PqtawX(#kc_+mq{5P_ezW`$I=+S@a2HS3xgtCkrJXa@Vo&KqCUhPnIY$`3*Hi7znGg`;ZtE{=if|)nW7HD(VNMx(20Yj`3$AgT2)J^p*E@=&(i^)%JIc@n+q#CN0(F_WH`6dQ_1@n{U9c!n-wH}6}Q3lm~`^NFlQ>#@bv5!3Wfy?t?rV9_Qa#q?rinx`T#C1!amzE-CIAgF__|t9P_WLYfYi|VLA{@UwB}@*sJ*0E|WWRcb@U4UheG8`mppA)7-%1znU1(Gh{^5RO#gOcH0t9XrH{$I!xnzVlFo@&<682d@*NK{CI9-TIb!!utc=G>b{2%8<vAVX>UCcl1pG`68M4pI*eYZ&PuIZb8-xJJ-A2brgJCcHt#&ZG;qcaJ|O?#GaYQi_N49_L8A*90w(vt2oc%e5D;(wDin|PZ+$rh&fl(fs*3CZOpTXgdS#0_3>S$&AJ0AnmL1u1feI0|LA;om>QU55r;e&@lBP}dVBuuO9}@Zz)#1cF#~5OJX+<e;8N2jH<RxLkG#r^cAS`=A4Oh2%NN|JuE6eCCenZstbA&$~!G)l_?DiU19jJ<w?0}V-iJ^dv$8g>VV&*M<3jl06<?fxOxX-?QqzqA0){hGVekI}F%=8b0u6Z>}e$NQ)bjc*v9K%rbQf{EttUwHKW=RTKw`a@tB|Jg>8l=Td{9I%sX*<8y$>u6G5EOP>&xA}JW<qAjRv@BY+!1$?*7aKqgwpgqABhMK14pl66TW_ej-Jx8scRfI=~_q6z%>O+4M6#W0~CrKm2(vKa0P|KXllv~NkQ61Jj!8#yM7G}2!WqMM+EhU?FpugNXU@;2g+tb0>ThNORFo6<)TgCU<V{0?Be0Si?BPpP1w!i6!u%4g*|tEVb^RK_Rg^_q^T?eQE}}4ulFiJrHE>;+sb<5=RF#V8tt~yWp1&da?PObKTprMR+`2)j-9P~pqnSHtZX^Ys2=T2MrKmczYlP(q!3j{wiz{Vrkq(6fv4EfLLXBK&L2g!zQ<gi9XrF4A9aw%Db$T5Gv1y-qP)(B_8&KOB(7TLWE7(rhmS7SoMftu3ouCO8agXor{}w=tkMXAPGFZYe>_0in;_b&ObIcm&x|_C$S3WXb&{JwyzWp~Rr(0^Y}-3ztBEWo)D~#&&}8nFW_(Dg`0;SFp9%6Rg2f-&J)+efgNbGhOc>|{_p05I$2$GOaX+KAA)4ByJnS4TQ;9xzcW$0k&=)ebY&hMn3Xt7Bxm2DsEz4Fy#bd2{HJgpJPsPh10h)EY09OrP7ewo2D<=RJof6*)P;7{y@3-*K;t&Oy6d-!VOh6rQHx3YC?Mrus**3GB9@u;T#ZZEi<&}fJYO}iNQI#j20S{eycb3AEb7#!W4*<%2GKv5Y#@gRUKynr;h|nu4fb@6ALCd|VVv-|oAOTWKbMBH;_4LCB!<x*|?VTktxH!u}khC<CT~nb<>ocbaN=|!v3vy^V<eX000r&|*Wu&!Le!E4m^tZwH0kt0EkhdR%IM^qQaJ{u84qDC0=_iW9nb-0!TQS_Rzf2VdWM6(I-iZBF;&|+V{0Q14&q4untd~v~ll*LRy{!s7<1OWgkHV@c4a}+sDw^H@`+TQ6Xzia#XE;oxYz}gEe76&m3|uZqoV3&mVeY+W)Z2?Rnn#J<1J3QWIvrg5ZTbH&7#i2}wPf-b$U6}ulIz@j1OQ+nG7LNbxy@~hONMgny`wS?or9g{q0<GTWEKfX067N|Ceaxfs4VN+WM>VIa=%yuIQye&JO$9WpSb>{z4XJj_J5nEr_R_oe=MHY<ZA0P21^GsisOBPSjP{Icid-pejn5gMrP=1T($pV>n&cLF`hUWScVvxAW%9<26%M9RO!A^$=?Fw$m?AfA}*>`cpgizMea~z@>6*e7A2{V2`O7Ws+^x{`As8NiUE`2>JY4BT$ah6i9H}`4a8J(AbDnZwOL0CxXmJeAssw;jgpmby;Dm%BC?vK`)XaTv#-Y0q6|(CdRCRe<I&fvKqS-<d7yW0O*!s|zKQaU*m9Yu5h=SV!~lZjICKy%Kdoe`f*;5Wt75Q?H)jX~QHtV$yl9ZOmcEFvg`PH|8N&npa!8(lDT`-LG<<4bJ<a_ZkYOL5*@B%R{Tg_+lO=^RS8rMdD?(**$F*?Q0pr$Arl?n+%hhr^q^&#(ro-CNmM+$nrNDBGtHK0a1M;#?OQ`Uy6ZjFuaIU|43*X}#*7}3fEaHW3RfTS%p?mx&2TNbP5=vM{9^fr^Jil~~Xc%|!KYlYms#=H9qd19Nk91_^9}aL59AAvGR=l8{yq6Bi$;XnlqIniXTq?c>gj&**(y}~JJ?lN>xS{C;DM!V2>P*X{&xJ@AIi{oG^LqIIlH9-LruExkJ%C2NARI7fZkWcWl#xr)X{0_>{VCD#oqDmXU~Fi!y^jcX;xl<yjPa60*dXlkQX{%N_h~8%nS>gi+5e9Z5MF8RaF448uUDEbHALBns1<r>yxcJ*GNS#8PvwS;N@aO(UV2^7vs?2vo}80h3UQHZv@FD|wRnV)!wSJvM%VFIy7F&PcMj>0u)wtJLTsfgQv=ngr|LIZ|Htb9kG66BBs_%iLn#<bd+hvDO?=|3WZzkq8SiI}cm*OTg#t$<Q@kB$h!W%HNU=`RW3G@{L0qW{K^~_K9dPE-!L@Q_PSS7wD}TWwe{cg_I<n^^D_>%<W{)!*%_?efiK7aKJSP}}WY`@XlvM_hTm-!cexLu;B%FA4DhlHhs8782JEhgSeM;0!f8;vFG-D*_r>aSt9a&pae5|QVqQy^ptdp!Tv&s2#uMsu!CY{v*x<Dl+|0l&Zk2Eq={)2fMr`PSW%_7W$m~w_!pEI4}8S%qIfCCr<hqa=BlMcFYZw82GP<SMQbmB+i+;6tnys;grO-TRip$1FUOjr!k(iEGPn00yrK)J4@{N~1g>8;2e>9}7J#Jq@Fvf}s%EW28SmYcJ&-!k4Y@U?<`#^g5Oz(;~#2Dx|#S)8jI38}BfsO7~%0wHj;&}WBo6;&_?hd|D2?nAz{FKGVV_^Mkn2T%~;3;EEYk1c@{*^EOfV&*oibi=;=IKno~ZEAa)!Oou%OscQ9l=v`{$U{gNOrel~#5CoHM1jRNM&^alOBJ$}MF%ts_T3Uf)DDQ0g1ruvJe>^PBf+YtlQ8fx7Nor}RBHV47toM3C3~nKQH6F|ebi%fFf~0H>wbANDNS6SLPTdi)v(Oy`x^!XJdXlpn8cRxIxlCf!U!Qz!!V-~TUp4;CoBd|%ZB+-H44GSKm3LJB8}WK0w2#J+)^37*4CODMSa)bVt+&+qB&86Yn98;G*N35!xw*!Ygk_qLgdxAWXI;=B1iPn>zEl;)H{yGV>-HE)?y}Sx)0{UzS#@RZgp=-Anhn{*2Lq=R%MI891kPVLHv*%C;;=NF{)7T3@zsbHzL&rdlItodKv1wDM#V-(!a&g;Ga5_*Cad|iIRlS<AJ(QqW}2{HZW$sK9H^p3~7SxDY!`O;s8Yv7gWP7hGPCzq=|&^Z<_NV0SH#Wt}0i#1??d}kQ0Rrg_SI3=G_@%Ecpt;`3UpPn(~Hh`#0h9MdSDaR;zEhSI6GIeTI@&`|;#%ci)l#NOdK_&&i_^IYF7#jMfJUz!k}$`iTEklu74eRa5?#gk^2OV$|RG>D{(2`f1I5p(_-)^Kh{gL33A`7mi2(e5=ychZHrt_kW87z3;0FH?3oSd8pJD7tr3eS<Z_9)&#-6DBxkL0iJ+^cv9yCoj!KK9Q|l>75r-y4L8=Qu7v6cgF#Ux1Evl6e@BzZ$R3xVg{3RxVVVth5YOL4Po6-{8&%kDNBs^vsjtw)o9w@~L<9~2WV3;&LNV(Oh~@E`(j33Q&kLu;p^6w9KupZP3<&?YC8+`I$hwofQ|+Amc(M5c%i%00&G)5Zeir_WXb&CzK`T8cJ6=siv&sPB$W3K|SMy6hHHcaPrh6S~e3^}9M&N}&Ww)OsxO%-cHi`}`&ooo?hddUEnfWP1(Z`?=ERaq}Y@jLSVZlTKbzQ)Z9T%FuaRwHBVCxkf{kTnc1B=9pq(1eD&H^SjDhX45$$|^NW**SiK7%CYWB*JJcKoe=9{ohZQp>VQtnrx&CHe85>LGJ>;i*)Was7t$$p`lz%mY@m!8`BfXg|5~VQR8?B-$Qn@lt}H?H*rsimnQ<%`KKvVqP5>vkEe|2)gFOqNzpW3UD!|ouXA!J3$<)`pp3zXkA_40?XY9bs_W>=jN2Jyu9jbU7HZ<d5^{{YbNmRL-V8AnExm1ylAF_S-jsf7b}+^55bRc(Dhi_0v!+T9`BT+GeiXHc6BqvCOBylup9>czoa3fTj0nDH)Z)JP%X`gT8LSfaNu91t58PtHp1%kXUus&(%3^3Ma#WuM!Ip#IeBHpGofM?A;7xa5~K7|tdU&vlGl!70i-LQ62uzoSY2z#;BGAMrpDkcff$Ul$Gk+LY3|v1Pw?%SKR}m8Ll?zEDIi`P4d026S=WPz!d>w}GKEA`91H;BM+|2iSD$r&VrxK@9QkkH5tSC6O5u@Bz5eGvvcz!ypNamA=(dZcfrJ`B$}uCzeTfH~GNU9U)#A~3TUnza$R7pD-%7lO*{mL7(4R_C_bG1oIi8httw%2rE32{r!)NMEr&V%~MIi=pD_Ob$h$Ldyt5s#{dOB*4H~U(?MpLKwii_ZZ&KSzMAx{vIisMmLe+Dc#w-UIDzQ@fYay_)LH16ulP8D`wu<f{AdV)LHG-n|jLfWRNwP{O|$WwfrleP?Znb{-1&igPOymSEt7lPBs22m!@y=pltRdI4WEdCp~r{>qLzkNX{1bAHw)AG4lH`OT_d$Fxl;@|&1z73TyAPBp|2-4J&x*~B(Ma_8jTzP!LY2Xt`y~1Yg4W{v?VF4IoiYl#I!YGGly5~zRm*7Zz+oEkpSZy(Lh^e-L{luzbqU~3NDjgI@lfZzZ2xFe_s!^Ck;)?_p)bN)D(Ah8+6;v!i`x*U&g0=H8&IiSF!=VQ4pjot_#2_t%PtiOdH}Eg6#gaTA<z|8|FzM2v&Jh2jc{pZlg~7lB9*{p${2Ag#ipG6<w2a2j-olIk+Yo>g4-b-~i2(vPDhop~i}kBrD5|w-9^y`wv@Z~<aiOJgzciyS(uM3&_yRQyg7+gtiu6UN5#tX`@Lg&>{pX3G0{D%8Q$~(P>EikwXwsm>1H%aho*mKumL}$>Pl-umx7iH(8eouLy4tg?C=%=@J{4;iC0b5e)2WTo8VyG5hgi66m&;Mwyq+ZAEm>EX(3EK}ngQ<g^utY$Q{q6DqGQhQ9FSZGBOTcc>$boB(+mqxS-Q(GKRppy|7Nq+ip#@{Y%XFX<t5t!=KzS9aaQ9)FQa-%P2}6rJBBx0X1`X0b-G5?<lq%8-A9hPEVBn`Yz>J|w@C^hDQ6`R<~5@#*Io1*y5$BI6Ig}FId326vx5Hm&YXzWFWO=LIXc<@%qRVi1@<gnsX0^@-JQ4Q1*F5T+Q0X(-Cz!&MT19BrbDbdLPT_QAs3F`wqfh)OHoY=R1a3?#mBV`GM4zzQdXEbT2q@|?ozpa_o1EvEp(SSeSJ!wBvnMY9^w-Q!lXHvW=aQGzXG57V1gXID)Lxt2Bpqg=qfoQK;I?-#rX;tTzu%299C{?VrmWK^04|W?Ff;^nJ*^{9&toUzG^{0<x6!#zs9(k?0eU%VhsucK7yYTT0u6Rw++(%-EEG&$>jUOhusaLUjIg&NzW5SqCBEGshbP@S)nH>!_%|ufHD;U;nAUOIg-kl0_s@3P9#J~xcf&4AJ-z<d>0j<kKh*l4l_0VyP`YRVlUml4qH}&t67t879yXapT>gGzIUCr4oeKOZCyI%&_PDUiISk93)Go-!Z@h#NhnN<e=}aQB$D;koC>pClhP1g$T-VmuxG1-{<Jw1v!lOfF+o4%{_Tv+xFxrd5sJ=?oR|E-1W5|<ye~-tXQ4ccRhFsWI2_z;RCf<Kjkg75Py&_uVS+#Cdjzo1+q+%%Qg5RH*C&8IP|2`_P7Dl0O+NVd##)zYskeFlHROjoAA!8(jpGs2vld~!YU3jj`>CT7{NO$@c|*!;8aW0_+HEA7Lk$R@cqs|IX7;fVPZP}gPe)z&*yu_Bs1QrVW;tMtp@y>;LU5c*`ZF{(M%3k?2AUhc%o!Bsuyshuwb_F_GpP{V3YWi+k?LRVVK>gKq32qW6@Egc7&Od+xhoS&e>e?e_MGu-hidPatlVTQvQ8->iMluaUxBbJ)yB|Lu@2-2%?@spB;y8R-VW%Y5;y$%+%+OJ$7e)R;h+Q#F5Y~-4i(Y}@G7S+np}UeRd*ViAU!c-jKi_*Qdpg@ug5>?rJDxLV-oR^*>Kol1kuJOlg7qj=zxh8@nVJdKSV6(bFnF{7HBk}VuB<sI2p7}OWaw9zIiGn`W$A&+mN?@a;|S}-KG)1p{`<myv15pUJ%b%`E#++Ns5sDGI&7#&#+8aPttA;AsGIk;*eI{h~clD97v>3Pf^eV!RHE)H>L0N<JCbA5*f^cU6Bfg2s^{Ci+Z&>AhAd$R9LvfK7Pf8HK=tS$J<QW0VLwifg2TRj(?gQB5iy6Ascxr(Zn)`pKa86#c5$~WMPE@!i#1jV}{JrNTE=O+Sz}t^8#x)8b5%GvcZnd5yqnh>^?iM#rUZ}@|EGqP!mEH$uGO#v4;NjLCF3&bLJYg2vEE*aNlQ8dI??0#dZyTB$qR)mppX=Bm*&7&m(!JEb_))JK8*iTXW!4HxA1k)CpN}ZbB`p>UrHBw+7j2EIF_Qlp29Yj)-1SMUV-AL&ab>@=K%xTY<Q4M0@}uM`8j(?)nw^OAy}f;YtW%U56nZ<k7Y;Jz)fDAAcJlpe=KE`5?*Ds(!J2<*Jna;>IYW`3C(=u<_c0?_J{rXaawDu4NQZI$Esgz8YB>8oZlhn#=72rc96WtVfivnQ=I<#8ZkXiE=?DW@Qbi0R?K5g${j^4;R+YX+g^6BP)2qB~=g$zQ|1aN#()fziH?&mlCHm#CG?Iy`~?gdK?3fsLaqyyDzC?(Fzt($a=U;B|b~8M^|?;oL)ML7>tI#7kJA?nz_ZcQ5?B<5=iBRb95>doaY^i!x)y0OtC2Kb2EiilBMxM?{fm;q0z3yEs;?OUWJ9nsJZ8)c02vT={0BsAUf>bqrlxoXa5%<!b^g2Jv6(a>7yO;^b42~btvfB-LgHr1z;1Qjl(P^RPI`SQkJEf8<YDjI>S#K3JHxI@J0r{C`IW+NzL5Bq~K3Ci8Su+I}_CG2B<)wm{q)eJYSkv<Z{eo@H3o@Ay&?$6_oF2QSn1;>^fc{cnl}iwsfAc=R&3Opf<wY!&HhDzeqp)<)2v*KeJK{W>UJrm_s1^qK>W?&>Y!O4KS2~?P^h9T-RP3t-yQ%JC~z@SW}}a1pLE*1D?*?#Ge~MLW{=+FfF}Tb@#s?H?G)W*F>tG*%V;}%~_odtiM%!h0kuts+^1!kdTd8pe7F;ZLa_j1l!lbjDY3<Y|Y3FyPmx>F%!o=o-SGc(Q}O-4h1SU7>a`01W}H4JiO9js8{f?{nqi==AvO6Fc&18L602a(PuZF)E$>^!YNQldI?oTK>K{Smgc;W$eU>~p{~(n?WM{u85EEtDk@A<=iJj_P|vmDpDIG%$MSphhybSmy7kD^kTVpK!lfuuTz!>w0_YmQUy~SfVd4HTlgtk|Wj~6E_GzE7jODK1Bzp>hL<XKYHASO1h+S;}hk<s3r6J{%US(E}#R8{S4~ofl^U9`L^6^u|igr}D7)b@(L*N5--$o(>7j@djc`fG*ocS=(2I}Y^_l+|ze`W99b015(UMe=uq>Y{2;BPgW0i|&u_G~;0qe-r~MGkyKF}YJ*_Te*%`1ki5>E$?*-T0b}?Jnd%`q+TWcpPev|GqoGSqjJkeZ@(v0~U||pN!XPMB4bWq2$9J9D<q7l{4d?V5LmO<KmU1V5A5^$o3uxgB5I$n)n@<A_?8X9b=Y`m4AuIN)XVHorK1laD}mp&y>9v|MxNBuwMRWKjt)e4}Cus;37)M`w!<pPPoPGJ4Lxfe9!+;!0ZV4UsUGl0_Uo$LR9z+Ghi<HQzKtO<qmG2cf~o6Pq^BS=5mk(^6eBqFfeJq8qD?HI4hrMpU1B3ME$$UyO5-ecG(<Zw0dBQt5ldt=jo}&Hy<qu#2TdGUAGwGhaBTWSi5h!eFJ3WwLo6DYref|b09D}ychtJ*=knE{oKaEtiqL+N9zd={XBm>tCie;FHoSBaqA7%Q#!{nUHAfU=z5ED^?q=*8PbOiuC5!j(_!k*dx-s-FW5%2uH5q-vy);}iD)#n)tF`iBQn4}rUuK6kgK+4QugHm_<m{MU=f1ti1|4h)!506E^RP_Q>a%9J0owA5^%^ncZB5>i@g(u|7v20)Z)Hx4uM&{-JD2v9n5%Dciy&uinX>o2+#yC>>dBDWMhOz;r$ClaoSyu4`%qrARmAEcO!Ml9dH!c1cYyHYf}L{%Y)8@!k#PFR+w(Dp*o{{mjaW9xg**i2^-v=ByakB%Xf06me2<igz}w(P5*!8ePLo)-@qJMBjhokobeT45$cLJ@Ik4LYotJKI2IoDFr)2?aMj@@1T+%bEZ5&9%KOkdc+Y%NCR4uCuotVlKG+aaL=p9;&4hKVM(CwY6p@TKe)_EgWIt_tZ(w1FyQFrXQK!yXv`x?^(_*ZXJ${{H7<v)F*dAj#*^sy#<dp+n@1BbYlvq5JfgF1?vVu}5*D_JTa+ZyG)%j-+mAQ?_?d^>sQkp&#zw>&7Fx`pnW@XSazto=Ka77KGw{*I1$dTB)Rb|L^x1zBG!p2Z$H)_(v-~^nySA52;{s`>y_`#v~iqnPB@otS5KBLAFFylo{cGfa;vSZ^=H<-e34zwkZtGtp8TLy~{4Lv@1%LqjJ!x+u5r4`KR!vD9X<oDN>TCzZf-ETAk2Dp}K%tNMoXdc~=9HoJkH9XX{13R$P4hoV>ubBCvT2=~0kPb_8r*pBpccA>7q%$pq6i-Eo#~L(?Po?MnBMZ+_76}b<P^Q!og7z)EJZ@v&!2BiSk`Qj;mo~<GQgP7V6Iv***GTBPC`WE`oCQavVMx&dDc{khjsCw@8#i8y-?9oF_vngzjV#AH6J2FE5FM9=X=WvQzKT2<%D0*<t@7F>Xk0gzOcnzOL?Ve}@Z_OL%upY3tw1G@0tzQpRLY;LROAlnEfChmcv9`;Saln-P@$j6Fs}{*&ylT?2T6tp4>uZz09(hV7;PL6O#18hkMA`orY%1UR>Fwa*YLK(BXB7km`;~JT*v}DVw&1W+J02gwmkd1HjerPXPDrDUJT63f)(_K%cvD~KbOonN{_Eyt7Ha^ui=Mu_r5=W)mOMCTXJC;)TH&=i)9CtM8q8oLnaR*dPKyDA;rdWpO+9R`~YyrBD(W2#gb^HDRyW%$hRDnsnzs0J|fT$cwLEHP|mfCb-fLRreoOMLsc&gmv?16hZGP!pF(h?qPa>EDhjlv{^UyR<CYE^^P`ji-t~PR8*NSKO)`tv55EgV`d<G1Zhyq_krDwVto3ty<CRMEtV)Po%UVHLcLbF%ip!<C{ruY{-yQ;cZ=;;W$XX~e81mlE{fO=Prt9CQU4d9<O*cVONPs5L4I^(W1=TUI@ewf)eTmS+BNr=h{4fDJ6!?u1_CjvC>U39J84Qb2kO56v5P@tZ$Ima6qD7+WxX?sM{#o?O7*jKSdG}29?bNok1cO~nCBe>~Xv_dpP$#X~Eut2xgYarqp*LFTh<6R;OwwSi@JGUkjDj0iosp>%HeCez_kkDzd;VS6=;};)*tG078bZ{XLff_54jLKdfH%Nj*8cu4Z1BY$_MilJZ|w8RhYwLlwFcN&!7#Qu9ck?+k%hd4L|DxA7b3|ksFJonYRvCe^WPahoV0O5gow(GfOhN>V=+p-K`9nO!4W=a%#jfTxj#(SR20F=Cf-Iv2A3k>m?5Vgr{{mxF1pQQ=A8SH2Ve7k#7NiGhH@E`U1o9O$N0et@%|)Dg0S$~v+XPdRDe#%WRG14B*|-co6UYn2WTbqa^|l*22e7DS}HI}2fit=6pLr%8Vy}3pdPr2X@1#Q$T#$jsADyo%CG-^R|!h*R!#*#%U+tPuZ$L%KV6AZc$bU0kb448%#tB8eM*;HhLvXFl7`7F#9dS)XkU6=W7Vl@qF|SyPb5Ifx@@~)!1uKq8!%8UT{Qs+i73d6{8<$u#KoOjNl(wRYmGT*t}k!upOp1?1^wtD)G<2<_AZW3<_U=A2L*3;GtUFXXiOC)57=WzTsRc(+e=jY<vrH;<*Dst)OZzzl-oGRHPFhkM>CBHo0xD@>_XYQY;_ZcdJzBCKDIRGwk;%cnWF1=E$ki1Tf+4OE#B<r&?o;h=uXJqR%eal&|8V^?E%rMoNXM#@PF$iiyfU5=G?LS>hxs&KJ1#8f0TnXqYOFIgCddm@fs)v3>%;D6w|ov&hl~#upHQ69!`-LOB3x4i$yAu^ApF?utT8%2yIlD*mu4%?or6!K~EzTp}}#h4v)$cscR@FAfdq|C_cX-%}k!_pQWx}C{`ZZj%POo$y3gn4T}N59lxk^1-gW0oj0YY*MrCq;hJd9C*;EY$)f56xciJ%Ig14i3CBbL-~sv~zVv{N1pKvhQjntR3z<QkxTyv+oA#Yceb4<{wC{hqO?VK1CPTcJig%xf1<LPZolb109a|!#wqMGYN=C)gKK`jBMZzl+`T5E0CS`BLC1>@nD~iX}yK%1`*dCY9{%#EA619bng0etPnu{VOMOV>!zFF%8L5owcEn-fQtbK`g^5+akU&zZ4bslzRuE;GxEc#J6c%m{tw7A+sQ@KTs;0$8pPzzV8y@s<O-qML_BaY~pvs=#=!^~g?7`PBvnO28@Wg(J3IIA2okXkGh0j_^q@Lj;LPq?JlJ&X3_y~+XH_A!7_pPi;A#~#1Rp>PUxAD@I_AzGDsnDI1?5lY#IT07Vp1wVhVVYid1f+Vnqjck97>(VzC-nrL||7!fdE}dqFkKXW#MlniLAT6$BXf8byoTJ=^^~?xUN|0J%l=_&b+I`KH-XXQo%~OI=5Z7q1D%S8J<ldL(Bvgzwxk!;(Eke1;lJgXeZMHe4s1}9D0N8ic(ye({L*B@zF>Q1~_=nCi&Ag%!!902hFm!&)ppRz{;M|?hOK_vMHi}Lbu}|#te>q$2E%n@Kih#(po01e-3w#Dk!FZoXN();#uKt8NjhS-GTuWf8hqO0>**F6PnX1%F&e&{tOUk^JtTa77Br`uj7M(pj8U9Hl>{=jIo)Mr(I}NrD$F^c~dYAZr&jSM#%olRN`~ha;hJeK47%hUI(sb@;3vsc4|2R1pekuzr42<O((VfrECM7>c>?MixuuU4-OOy|E&3p?33jY7JDpkipYq8RCjYF9Cl00#X@?m}?ot;zwjZoFQLL+C6_E4bCI?cT#VSpT7rB-)I8Zc>17mZn!TR@$`V>s%i5SI6<ca(6^!ik+16380!^w;s0-k^w5A4AF!BLFZ(_mnm??C0<Xg3k|`mhhb-)M>_NeMOSgGG<FM1~^N1rf^m5nVvE&kzK6S%L(cW&dKStzb=LXMkM=1Ps0_TV=X+%rW_^mI3wh>Sr$@{O*IRt!pIojpg+DLL`vn>Vhcl6lxo^W>A$&j-*q{@a`o7}O~pz+<H-#i;~WZ3wMdfM<77TWF>-9SrLK0ETinHM@4ae;eOyXIhHH-q!;KT??e>{7==)n;37%=gV%ac$P#)Y-bH!S<6PEn5s{6<JCsJP3?q(2Vl3(WlL-XYRub}PdxQU=rb5eVPGKP+K*=LoBd5I+%SHMrQ92-(soEj>(SX&Bj|34jqt`F9g+d<gbvNCr8`VqBF6f_edR0lByg7kLu2Z2rvPaJ7~AAL$Y?1W@2<zN{B0z6isJmTu$*4<D9DbI<XaOWQ3wN|<_C?T&C={F&W;)>^?QC=K0uYBC38*whcxQ)FsK_Lyoj~1s(c@X1T5=q@~hHlpoO?ee&rNUH!Rf@wDy%6N=qq{*KPY>=a$nr3v(fU|dk~mZ@;=R>aeFVsznX`8?d-m3*PgvsaEi~+rMYAY~mZ7)k(28myo988<D&U;b(^p7|FV@`j(xS8*A{8;wAz!+T7q7XnV~!UTJNg|Nav|b`th!`|u=qBOw4^6x6vh=GZedD%VYIlk+v*hi8?IK4T1-1?JWvCl5I5ji@(1~c$L-yO2BH86|K$@U%S3#}ayk;Txoq#g#DkSd9R$cJ0+qjEo-0uv73UkHz>duhL%b-{8*k<k(+QoyLznotnPGzf$d;^lW_wb{2SQhiz6uq}wv778GL_W_I2Qy1R&3sfB*Y7e{)J5q33D5dv+opaID<aJX*THBrd%ba!IASV@rS6C#%(oQ8cy@I*pkdn1PFqVL4VFIgRnEx)F!%NptQ@2RCd*XDLN;V=rS~y8PXvC#m<u>Ow{Zy7p~(Gbh;T%*yc=6&lup#OmiOkv<yVpo=W*uT(%dH)rBs(4>Vn%=}Xo8#qCY-b|IUd{KoPUm}%cHU9NJ})3~j@XB9QEkS1E7MtvRwPgSKZjU&*rSbB^^0U*y?y8}e+qRx#jmR(6lHk{8DuIiUH!@ppPAgl5M)6)6y7zeIqgZ&dvpNb`JPs~Afw`Xx$^Inxgma`ygMGeV(3{t1P#WUN8DD%#-_&FG#%eX%)8Ud2>Q&DBed}J4lB4mJpmq(M(LsDZvT`;B3C}h~*ovo}_W+v^4;>mY&RA-@=hYs#Up#OkkeV>@4h`*t2gjjgvU0UO1>`Ym`*iX%zIuJ*V&tNi~t|<JT0d#Y5iUdx2t!mmIomk#Kbycnic&@e-V}uum_C=Lm<GjO)WJWp?&pa#msyMe<qnX6CU5$-TfEFfu<RZR&@d|GDhCytK`_I<VjdM8AxF!Tl0UKf<D*NZU{nFS^ahKotF2mR=`q3Sqe%H!@B2j;EYD&CTmd42UUY<ixW1M>}gcUj-B|w?ClMxZSmhLEuYfHFfi@eVVRxS4t0r|XitB^m-3jAF{4Ok-rt&OEHrhGtaF*(`>EtXhg4<n7af}m9s@e7tOM2xd4JoKC0+5xO_E7)`ejr*LJ$vKes%;)?%J}T}@1>NGh@gUajz*<9b0@dZstd%yl1w{{tfJCKz^Qd?_Nlc0ed{i0&G!4$D0#Ilhp_rUwl|2OvO&&21do0Of1*#7Ty|0#DU*)$Xx(L7!n$r(F2?WJ)-2Yq~SLs<Q%F`KoE+3TnohmfA+>BaGan9T-^p*!{n#H?df<Z`tBQs)aUIIMIav#2Sr%AF!CI>~fzJZfwWblDJq{g}#IB{O8*V>%JDlcC=Be(Ql8TsNS<CbJ0ZQs5#vIN!DSZR>s3wFE1mmrmtFZgG=g^cd@8kEKHbjMgkG@!sLqz>wEWgK?S5u`|g<&)TCu@EiRV87i7rZ%!2Wz(q+2s9$@ew9_(Csh%OF5;KCxuAXHK*as!m!fzN1I?BCxx$Up$PeRha!(VP?$!0Uwnn%gO6~&+!_OvW^>YzuCJ!`A0jhOC6f`h%(g8pLoE$`>4uim9tRpnl{j1jiqc2r=xm{2D_ugCPXO~i@lu}BvB$buHi5C&9EHFU<AOS7`?jZ;*5Q6;w*5$TJzKkPuN<fz9&x0ZfGtRJ-289C$4jj}75D?~K`S9@g@Mx<Alz{v6(Gdjm=xEkj8rsK)hld9H@DO=`fjtJr@X9by!(beR5nzH*t0X`LWWs=CHVAO7Fb+mhFdHzABEdj$-~pmUfS~&G{ikmGS)C4vgW~~t9H!0KG))7jt&{ij`tfzMpXXI4q@w#S!bml;_`ftXT?0t8w=_5;8cNi7_(n;&m2BJTJ$3W>x<dXId7SNt>?X7J^A_^6k+Kw1J>-OnH#t1!s<7+3xh^m-7nsVgSXoJblVFie*0Pu2?q=&Y3i8fxi$`CMPp_~q`-6rN5SiDJs*@b+TM5#Ass9!B@AK0Px@7t1q2J{RM$k_X1RZW~!^io7+_aCKWu&JwkUd_K;9-opD`xEa0#DtxcDG-~+rC@Z-@oKWa?0LQ>mG#Q?ru!@%5@cF-uHx2D@@R~7T1iq`A(?pQr(l^1UZ+gKBjyhg3R_k%!uDMXH2F#b~1F0{a6_{jt2-G+At+f`Rn93S;lZ%Z(|<L3;Ro^L~KN$M-1F|FwpDn4*%R6W@|r8#fx*pr1Id0V88hV6l9x=7YPkjztlJQk!0Bd+`7W@E2mm$;r`plzw7_{1bQxHk+C-VGNx)W2bn#nukpGE<+%gahRP`8r6#K;uFN&-cQ%+v#9U@@?C37{!_El(se|$7nfD3e;CTr8=s7q|&h<rS=80F=+uQw7sJpcx?>-g_1U&?Kg3kF_c7h_89_imS#fc#|L+|<hcWhy)-IpI2q0wjSjxa#ivR~bpda}frjOeftu?XpGFpZc-P>ea)aQ~J`dXc*%NjyEgPIr@K__uF*X&sd5$#G;<FGHcfky~BWyY+MYR_8*8e&O_7ujN+G)bqTX{*rau+ZQ>x;Ixf8E{c;mg^+VvlH7L0y$|=1q69@8{S>hVdp#lX=04gsC!sB0?qlt?*4C;@SWZHvd8$m=a`c0_52g~<$w@n^R6CQB=)DZoPt?&apSsP79>;q7!T$cw_t@I{`aIqTAMF3<+}CSusx~yQNbF=W&b;KDm`%bwdzS;Eda_I|fVdOpLE?#^i2FSxWToDG@7;cd?J9&B-+R9L^#A>BuIm=x=Pz>!a|}Jdo$mXq#x-O$;eUF@n92k~LcCm!rR$tFlM4$iZ<$~w08DU1T!_5DoL~>7VHz+REQ$ybisP7278I-aj-bpKaU7;97bZgmi^eHnVWCJdqACOem>AKph_T}07$6w|5u!5AglFW#h}yU~jvA>TV4yP2hK2<vM=Y=p3n(ftB$*EDNO%;evmgQk29R^?bTojl-~dPmhxEX}CbR8lf)I4&kC7x<qJARmXWg=;w<+8GexwKERvu@Gvl7<{nd{`;-PeB4EPiw^{qvxG+mE{S_Y0Su|5KBnZf2{W-SjQ~&K&KtuT|YudwVxFUr)1l9cFj86uIb5qRVwv^{;CC>Q0e!4ZD9kr%fYg+~MIn<vM5y#weMhY4O3GlmD9sMsWZpu<k+)cN-iBQup2%XS+N1@O_}rkeAX>ShRGE`6QiQ#pUIgDd>M&bL9vI&3pE@jZYR~I`mx-whgeQ4vtc+wAM;Ks{tJe6JY=l4h@Rr;cz?_lj>urJ+PSkaP4*Ar$`>?lv8|z2_PJ)jTs;6c}w{bp$S0NAX5v1tK8y*M}^lafK4Ts!_6CdG&G-#mmiZi^5iM|4NJnb+fbiP{S=ogC2-SCoGL?2bw@-CV|JQH*9l1R*@i&<CCy^7CD4j^qNs-#nAzi#;wn}NU)uqjw0aqV7d~nri7fmTE@M<G-D9NB09iI$e<c?U_;6giwUjesFU9o&@5?gBXxi<vGQn0F^qfPpcbkHB$<2(-08_De$c$;(^b5{MPL1Xn+ruh*8s;OCnX6T8ON9Z!VcGxPf05k=2F-mwiEc1~IyM;w(kfPcuVc!yU;+)m5mbuUEa+(ikwwF@o!2f^fEopUo<D<ZKfrW$;{x2s3iGDsH}JUdRH1oAY$27|ODxJ(^!13Te_sP5Fey4uPjJJ(ACnowZvIbV(9l44up$B%2LdBN*c!wxAJJUWLI|^r&W9^l1+*3Cn&|?)4Kow5D8NS1gPKmV?Ky<+^fGW*)A2;}qy-c&q_!|qFhzPVltr9sgMjT61xPY)?zx4b%-7+rZz^>}D4@3xO$%<Nty(*4?h^9VhGa(;X|R8z5%gjtXN}EIV?U_nE9dZR^M~LR$9>`PD>V0Ao3Uy$UO~Xv3An#t)X{1eK0xSvO%V6|J&ZaR6T?VhB-=0U|1<%_!o%G4SRVF;8eXn#m7P{oB(It6mcmuhL<1>`iF2D-FsppA4REH9a~MTuc*%0Aaf`OFAw^@Ni0KZnGIck+7fETn8}Z&lk!1?F1UIIRlich@JYkzV`m`%o6nDCktO9%fSHCZKP=24A4de8~X@av9VV!imA2F&GMK({&vn`yFE%imEAnKVRJ%u`xLC&Jz?G1f5vivJaB>W-r@6_)_?WE#x>7qgHhFs;@Hv^5uu{z^JM5%IXLR~&Ewg{7XzowV-RbStJh{ZH3XH+=AwYIlAOurr-%+ALIR3xMou2Sz$aL=TuaDhbkIB!Uj`9NKQhMbY-`1~L3_=uQV&$wmar$92j3~YzmZnpik*=LEB^O@3p&wQ3-1%6O_C1<3y&<oCI*%wu?fZT!2%K*4mCGl4~4s)3rZRe9jph6#u$)+HY&OYzF;(9cJ;1`MNW-(F$x?iRHV^-{`;QZs>xteNm)&%ZK#Yn2StyyycNsOA!uoGaUH+OYm)&nl@L&U_>0+p13{_t-@V^T>~aay5=3RK^CgyAJjvy1)vue}2{i$5ji;j43M4`-Ekw|!h8^j3v-4X$3T#5-sOVb`9?ZL<~{MNMn-na&TR_)jbnW8eO?Ld>=SI=gta&_s&}5YQuaK=IogV+*kD8&mZ9&T}A~p|nBdm<+#&BTx(SseWmXYaK67H?x*uGRpraAX^iJ*r?}tH<vE}wKSdG@%l@mpO9<#p%kSfA~Y~PZC@2bY;h%&$=G@m4(0vol6I8&tB1b=`@T<n(}pKEqaO#8aO~<F!4kVtZ8gQ*)VrSWH0j0s3h1etLp(2ZhN@O5TcmV2UlG0gCfi9-y*n=1O^E~J&tO*8ICSbe)=}b9%<f%e1}8EA<Z-?y>L36POK?KJqZap<kWAz_(^l>gMb7tCm+#<XVE_=tD$8wiA_EL$H8EtQ%>z)x^7mp$@%Xhv_O)BZ|ABKg<}|TzP_7TF(qMEsBh@S*vyW<z1DVK{+Wj6QF1jPHyLvkaYyhtht5PVWsXeQSvceq|nYfAPf8;*Xtk3n|*?vB|lJ*B|UBHLmtm9Z=p+edvMBG6<SVV|{7I%Xe69V4I`@_v_CWa_?C|{<gie!O2J>jaiNH4CZes6_G01akI{hAt~WE})jFQp>wfAvOh&Pp$7$p0)r{6+o=nKh^8j5Xxq5d?Hfk3=7+jKj7e!$?6FezI*M0}IIjN346eE6!6UGq=|+BmU*rj?E|c9Bhi7gZVmyD^>>nG5DE0iJe+&jA{8k)d~Uxz*<G^r<+|ym*7winQ+(F>(y`9P)KRN6$uVVf%wD=;j>4fgK@EC`=rFGClf=+Z_oKqtJLAaO$^z$#SFx@X&XU?9B-7z8D-F25G-781tWC@oI!sR9^O_NNqd0B!-e_qlHQb6ZkwJ(H$4E~bbGuvTKThZJ2NZN3+;tpUG5RPw?d&5mUz)9!)<Ix>Vwkwjs9v07vhPrHAAZdE?M`!E8TWSVdx&Wl>&{(3@nYX_oHoT&u7WZsWEHJu*1n=Ki5hKmK>&?Z`9*Bm_#3Wy9%y5{xMR)Vs~rBt};DsX(z6&wJZe!5-@Mi&B%$L3+6Lb=Ge<aYsP`=Y}$MEhnCJwaJpMqe+#yu7Oa*KePtAWAD(3$geIXxBXUYO`|xr+Ii_8LVLy(Tnjfd=yq<TA&q0A}!9HnE%6qOAUmOz*tzI1Z!t}+#BPk=CkX#fsrNsanVIdNc(XVz3jpLB;B;T(nfdZ{9=q!|JHRxz?r^)qL=OsAsGIHjHkGBO--HAj$VM}JNF{J`L?O1fTL_s1GUL4Lj<$vRJr^;L{P8tgqg&hEjiGY5D`DN;ASnA0#F(4Mx%En(|lloOo>trUVj|hjypbF{gCT8L;Oi0m~x}L>fn2l`>76=Y2)$`T#NkAFzWgLFvXiK#5!xlppQ5LVh=lH2?irdqaJe_mY(dVOQ8tZ~CsAR-%7~v5b1=1z8;@PW};i&0bzo`D&m4XabQ8WLPJ5~+!e@zTm1Z80@=f6UIV!F7t_k~zbtg=}508+wAme$}VGp>+PZ;cE><z{@$5B|x9o*frRrz^1|xy^AS|6{Mv+7k|K>NA8xRFJ;Dk}=^@?k^_Zx1Wqsa)O%BITBAYh?`4+00IN#P!Poy;Ps3&ze8Cfm$VI1E<K1>I1cw0cf0<5az!_jU_!<<F_a1;q`$fMBs+F?RUPK6Ozryl>6|jmhx2r-?e)(Zh0f}=+ywhY@MkfU4aB(L6;EU|s#;rHr56{$gALijvOHc!9Sm`L6%6z?Dw2~)#J0>)EAmnFOm05^%c~aoZ+ab0rJ2@p0NE_LmdW{;I{~O@7hZ9g2F90?V6jMdFD5gOb=?3%JW=ghjm#+tlD|~kpgbEFcUgcTr9Ug1dG2>qm_d|*!hFmi)c<O_oTJAg2l;dSLo;2+L3X|a-gyoL^aSa30u@-?!4?_kmb*fnNKivZ{UTbYMjV6dWv5tx?ej@+Pd6Q&P=e{h3Xclvo%Gs_QxMG|`eBTq=1yxF?t=#S%ShJy&)YRx3wf%+k;C*yqDy>`2BwqG`2-=(0pb1;0Ukka_R&N|bgE#C1Ju0L(NmQaP3?Kqy2B!Hy5)<__B8ipOyd1BhOo$ZeCOW2hY3(f#C%%K#iqJDAJdOS6*k$1c15QN=tkv7uhvUcC=8nZQEX9ZEQ_fyIx<4IN)V`BOvyF=*Os~zI4XR}@1b~J@@@79Uneu2Z1|&l2`zLoeqMFmmC^vppU-QolO{o<MZ!u~!vT<h(5WhOGt-!-hfpuhEr>#%NEfM}_9~PmRr>gVU@Riu@cMF<3j4~N7(xvEQrU5<&wML82~D=JboPG0$P`!T#4<!NQ?OYfGN_qDDd{C7v@o1UqR@|rKG_ff7X)Z)Q7S;CO&j}37*WCCqHPjf(4M|Q#WBweu(?yIlT=6w10=g-8xI#~WM9xdW&#)+MGXkG`1)obqU@#G8MZfPkqK15F!aclscR~ldSWpQ^uK4RHT7&oQg$1HBj-^>A{$K<IcSk^1ElwUkID)>8N_#sQ0(^Sx>D^2y3_ui0R|lLeF5b$6KvCQ>lkOHbXeED($H`JLOo~AUy~J1FEH}C_xQsYtk=0?SQ`hOz3KL$;aYYG^&WmFg!bfL#M}G$U0;rB5pKOe>5u#(;1*gnk1Sj(xnMwBqkYS50dr*I?~ilyNELGCu=5++`u`|M?5~WNd8n-;@2iDUxb&V1@re)JOQpiB{7IfGx0MsDQ|BMktPI9GVoTfQd^7*-46w&PDzC{85PYTnFAd}C{%AY;Me(sHR<qnY%!t@;doI-(Ud@I8wEhP17LwZMFS}uyS-G@B4jDjv?wCP(o(X|#>g-VvriX?u8-eQtztjVQ3mn);NSvJlAR<G2H5w1egAjHtLudP<w{VUykXvN9aT6>fyhU`SA6K~x^9F9w>OlV6<G^fa>H{%>6jl)+8iH2xOIEZ+MJTrpG=TTP*IMfG6Pt#lI#+IUw7lO#LLDwI`q>Gc0??S1NpWiHEBVzHxp=9>tOG+Xnh$6hI&ebKxt4hX;+7#U%&4iCMT&3em%$#)HYh*j&{gRZ{wGXc6e_1}1+Sj=*}b+8m<7R;(nfV~=#!FBgyqGMiIeXculQz>al8h@&+PX3nc!v43pz5l6G-(r0!ieKyGFjVMpk?Pg3{LHEs4gP%6aVM(G!k`#qGBuZvhHuNL(zc{H81Ip63VE4>-49L^CQ&jG=J~73YumK|JT@7O8oiIgTGCBqQ}QX>AP<aE*gH_*sqHLh+|^s2GUluVBFbkuyW3CKx=45fPNN*4C!9A}-%?7=kw<ig2^MtYz%!&=gUz?nN+9V1~B|JpQEoaKu<HZhW#Fv3=6#(8fxk;i4i{ocaIG(+~YS>21?_7W2J?`fD5jlQJdT+Ln(XCsSVNtZmC%DZVL29k7e-RSRFm=^<{NL~#xATQxvuW<)=-BW`x(r&Pt|!QED&q^ygv=oN+YyBlBG#5E3`Z5Sb%5dIV-rmH=+fsQ!jM!6IN-#$XWS0@#T^iHn;enWpTIW#v=AS4w!ry$WasX~QGhn1nawm$e^xHt%b?F2{U=*fYQvFrF%FkGi|DqaNmydF{CP*Se~8u+{;sK}^Shp!{^{^Ev+8(H&$ZmkwGT+es_O?HJc<zJx-jl4p5<?xe^hQ+2dibZmP2|A@+pCQI*=1m^R4{PmuoobvegXdd@vb5>wo(oP-zAM_`$IuYeohpn^L8dSq168-iXZc9*UGa&2qGd<gQ_M>M&os21*O-mv>x_Rh3`^xfu&MuiND@Fk=D_(F@KO!1k|ku(pIHd?K9J>$#SM=nJ6gf)FpvxwpC#ep?|?VB3z91}r+KTrQn1K)ip@>Bs^JprVqXRn8H~NyCKuW4)~hL5lQdG$LiSHn9W#JOH-GARu#Obb<-)l*{aRGw4i9$Cb|4;k098jYKGFp<>Bo^At0!@Yqw%uL0A`l|nNdZG^Qtr*48o3quq!L&*7RvJdk^d%ny0LDdJads2%#+lG<D~G7^t3X&6$qp=E($d<GoK~Ap8n7w*;&c(0#-fk3YP`C?41p5tiXPIQGnyz1C^??XlmXKL;gb70!TlbEnF7{v0UcApH-@!>4CpJnjhFvW|p|ul5-3X#G!}^JIx)Tp8OtW|>7BEU4p~TtmCh-?@EX);yM_e>Eob8PSElm+!*N;86tiYb^S7Dt4E!IId)TZua@&dgamRV&?qyZp72y5kN4dU2yV&7ssL9p4^pR+%PQx!0Zg;aikfW_GPqXyD?!CW3FC02~ZFq>!I)(sbH$Pa(Z2_dw%0mQ!Y8-a%Snn)v)l!^}1?r+|J&uj`<ZWLZF=6tiDX^Zy(1Nh#pL+5vbkJnC@vH79ha}n&#4&JhT|$6`g7453UcK&PCS)&gX<3e+8&Y9;^rO-z!8kh#|HjYQRQQy>lI`?6WObiU}#mNB<pQ>f*@C-B&h+$R!B)WRsZZ*YBO21_IsZW(EYpZlp&e4CD8mLl6Y`Ux4DT5m9a~MoMu5a2&QoC)X^dBh87+E@WlSr5&(vE+AhHikkV5f|VMsDXvTKeJWeUDQ(xa9_1={!Fj*-<H4GoYru^~gqpoO)YjtFtH|MM8Y_2L8@7fPH~({&qKmW{Tf!^{75Ss><A0MA_W2(yUr~<>>1wtun{V`_YQ04pm&1iD!M03oFK7PZULQGO-az#Rp64i$b*a0GcejLq(|}e|qy{Mn#h%GL=hrwM8C(76F|xMcdL)2@ILkp51W|HfZPihkpGCQL*jmng%;WGcss#Nb+TO|Jo(E_Qb_;4_j_38>B<xsq*I^3e$PnT6&7JAaXrkT>oK;M+X21YfMm*S-b7gZ9+6S#+{{UFXNi(E5iH_T?<idvL3}z{p?&Thg_9B}F2~r`O!hlIo#VuwiXSY|+e{7bT*sP8i+iL`dhB2~%lmOq5sTjVg=FD4^kDlX{CGVFi$5-Z|0QiFK1O|iwR$#dbB&l28da(VxK%}hUIUFp`%5^<qK1w-FP{(pMX_m6lg<^(|3Ax1^a-(>0Y69dTxH2ub1Rwcpj2IX|*1oY*r)}-AHRe^e4=jjYSRG1`h~j@WEH05TZD7FVFxjq_7V$PcU7MQT6t^?Kp7Hw?s?5>x*&A-_8RS0eQ?j2~OIzB|XsXA`j+Is;=Wt-L?B0SXq|nPJcE3%J6Xb4M!W)r)JryUbAqOAhrIwab_A8Vl)^_p;BIh-CF0dNK*Uf{}zWA<BN)g(}`bfh%jXh(KE&M4a$gnBaoIwc9pd>l8=5QAoDr))-XSImb_^hQ(8#JvUCHFLEkcmV7%I!?!`8EN?si(}7Wi26k(;uaLKev3kMG0eys~1>B(o7~K_Q`w`=AMn@@_O~^N$}lr_1**R6zA6l;4_WIpi5rbm>o&9c0UdCl>;BhY3A0FalmABk99**%imj+wq63Hj`8*^T}CwgASTS_WKD*;3YV6T`WukW+=tPjIY64n{2!$WkOG_+93W+dc+44+cwJ<tzv6+4ffONXbqjQpg}X}PBlh(c>Sh(?5w&H}mGHFHzZk$CX&*Y0hgbGO#w1n<moHv~NU0E^p>l^rklEu3OuAn9?DhK}U)Y5dXgOWpN|9hFBr)yvD5Z9O?>WX;70r+cyDgTqlA%*I6O-eUzNdOMX)<Li^qtIiK^zI0ULlx+X~R)eqAqL^;|RA*GYl455I=qKfEi;3i#E<0IviSL@&_?4s)hi2u2#!w;ZL3X7guuuIQ14Hlp!TROe<pRRM4-W$<WLuT`yD`sf_#p&%tk3T2+&uYITDXb+RHQ)%-aX#I*PG+<WjII++Jr;$Z;F(I?}Cb%d0bVI>@kg6FACGQtLmQP|bqLL*$`pA`6;q0K9zX#a(!lBBzv>eQ`xh!+=;E@TAGkhwe~`s&e?0>;7QH?3e$pY898eZtnw<h>}~vO-q)y+G1tYW)P~G?<KgProE=uBoK@t2_|cjwd}W4D_lYwCavCvW4k2G%s#XD?%3-@K5pI$TJ4<B(%VX3t}cnUSZU`er-N|cG)#kR)aR7cH#mJJka80<#>15nW!+^z+Wci;;^`R7U-QgXRr{}qMcnquWLKui*VNmoB}j&J$mPAu<m$iJotD%0O$dj9)B4JWJ_@<08+ZD>__Er4f?no)nZ4-;%HT=P&^I36g3VtMN4z>lqC_OvJQ4bMapw&uYFdRC^3Ep;%Mtm0*04j`5@ee7eE~quj{h%YW@~G$_7K;Kuqo=+#HpVeTobsR3#`beuf8VezwRu+Nj+BE^)SyRMmFVtXk_$>=`LT2zLM&=3RszlC&F*a!|2w^T~w=liRS-*Rw7o2zE#Yqt3NZ10D>ohwDMuKpu>&V5LLshLOujB^a6>P&S#kWug|AoL6oyfD7<8jkinOpPO^w@;K5AIq%k%oVk3@;Cbz6-IdViIbMLm{h=5l37;b`VoRwGdLKF((Wxo@PMCcrt3U)f>iM24Q6MJwhpxH=L?!a@qn&gICQ3g)-Oq9mRwK0oUBpd7RVRTsWhm~ptTg(V`+Qi+<QXRg3M+%u$2=k;HwbHztGFGz*es;8YL0Hsz<rVVci$P)=~7lHRxC9Y-9}`ekL+-A)?V;^py8t9`n#~wjq36WkV6jb{T>Lg=vyk0liV2+pE^QSPq$OlyDj^5g7K@=xl4@4Fzz)Q)Ta^`h=ny`OQ(ebKyd<(;}ueKyjNU9Dx(B!mj)Q4Ii3dEYa*MS#mxgy4UbgJac^1PmE6`UShf@VKJXrhEd*JV0t`S8YdviRZ*H_U#Irad5?QJz;j;J74=PucmO)&wMFa6irYt<;GhtF%RBa<EJtLX{`NA@|EUbyO_#zQcP2J@YeC;xG?Xrzu<n{Cc+1Zw$MOzle2Y>Ku^zy<)nyWM{0l*1q2lI{PYA2g^OGWsvC@<EdrmnkkcT<8%9nS_B^T1@$z@*W(Ok=0wB^y+LK{R;|lC7}tM7TeA`y8cmm-y+<azv(9FHQkG0T@n?o&9~V+Wlsyl4*v<0T|8yyP{%L!(mukt?GPb{{Y<2s53ph4Cv($^iEl57mI<KEDoKKPe^Q?e%|(qXn+vokaKX)3xy_?pC}4qbzasra(od=v$zOO{^!uJ`RW_T?SO~j#F9IUN)BNZ)R2GAc424I7B+k}D#F(!-T^aC1BBX75cy9QSmUYyZ-oK#Yt8%NQYheho0kIx<M=oe)X28)I~+xAY3a#}A#*LGyYxH<a>_l#F%sK{coyCr3oV2YzP?DP6==6o6kqF>KMbshO)ys3XLSfG;%T`wt!&$Bc7g&4!`HVpfzle;dX^K4wEo0`hJK?NhD@s)_}n09H|}9rDtl5^$+FNJA4en-@P)jDI$b$7K6HCzU{I$&Sptw;!hL~-xJz(=x|~T>WA*n3gMR_5y#13d2vsE!m56OZ`>OgiP5V2EurF8%HY=TT5+l}C^}m$sDXwypFLiH~f6YIK6K_-MDZ)>Ow4r#^ZR$;v#y=YQQ{kOE5)5yLsop;G4UpOUZBE5O19i!-s+u+=83q<Z9iH~7ur`p?)$$!c{Z1s1vZj%j#Dax)uE8LXXvt=gfTlsNFiwE#e}te!mbKHK0RLxLuNhBwodF*VdCL)Fc(k%RLWo}k`JXKNgBDsSH-!D60SVbg#A!r8IF}c>A^@}X%V7Xj12Fk@!8S$VV2;?)GTI@p`{olb+e}LO9c`qxcdLqmAnB_z5%oi<Dts4fpFeM`hWHgErOvWCPb+?QfkZ$aN47>9oSIEEM7>d?yxvT1BrOboQK1m7)O6W^$cMjp4lE$W%h<z4<enW`6{teU*#xB$e=Jd!JFAt9pis&4F|&8oqog@aYK?p{NPD27N>vxfu^0ZkEu+~piK$hm>Jl6A2ou&D=j`ivDT9}J`<PI0e@A{as(K=WENhXO5ES$*Qgz?I3vp1c!=UoN+DR(GpUI*bNzv=wHrspyh_?f|c@fI4YXevb`*GC{o4C`M*Bcx#1wpLZ@hM=M|7a^1bWM)2w@TWwYM<{qZTS-OSl8*<)r~Y)nBJ|b{ju3F<G8QgF0HTVhnxxZb1Mqhne4YnfT0y1{!09^9qS&kjm50}q*^--&CPg7X~!ndrj&75dM_jT783AO+OMKR?(SnwUk<0S9eX9AN7NS`S%}Fy?)lAzGvVNfiB7i%8RP@xFT#Hx8E=p#&3ffma}-!vjP7eelZ@mDE%T=`#^1?)!lQLSdw@CYFydUiWt_i2W6?zZ8VBKcqW#XsYF`xbuCQBSpCdqYB4$<`S^|ON4lyO<JO~qGZQS6rhPY^0X|+0=$lac&nBByGpLyO$Sq9Bso1tOQ-#WcLJil;<Dvb*G!|69libeo1EUe1#hK4jBW{Lum;E=@T0pB{VsKBDYrdJK~`Fc;MjUi=a&OcZ7yn-Z?QzvM$T6TW+Ht(uyO?Nl1#ys2wVadcvDdN?*$q|Y^(tLZQ0cY1oD*WLyW@H4b+`Vrqpp}PJ_5bI0x{5D!7khseucT5H1Q`MB!kODKni`YwwJcqrhRD|#-$jP84QJzPmC6<*=$v@PhzSu0w~p}o$-;gNu#<&+XcTsng~rWffsE7A$k2yYECr)sfd9Y`0%ZsM1%8>LD6$@+roHl^$^cASOzSuUB#!_>8Ds5cz*vbyU#r1OU@-~U3v@!@A0&Tz?(-j&+sKyd0K7yB)>h69gX;C@0g)5Pv;DVhk>PmE1O95jE|){(Pq&;!4_Omh7~5e8^?r<tDk{aOVs43ei#XGU!&a#XcBjOQf2Uv~CG<y|*#QkuUGQUh>k8p*oBVrF*&#(>b!~2!DNlUm#S$7cFJ9>?cX@g*){p`f>!IBUC9jD{0xUuykFUn<`a!X40*v>uOss<NfFZzG_^nVGY$KwM*Y3wlq)lozHCG*!T%Turgk$>c?pBcA1YLU#*kseM;j4rjvQ4bpfS7n7*U^jkuHqN>jWQ5}FXO@s5yI`VLu*IroXUSE&Mpr4*%yNld?+Z%aYNeqybaEs<>iMV0&mZgIMU`13J%c`g_00$caaLZGm%>LgD{ww?_m|ptw0^^1W%!qsnjsksS&8zs}oKYSp{h*W0h*zWx<_ea_X_kYfhrpE+5vyO(bXu2*3kCTth!mR&X%f9@b``TqxxZfq_^V8ezR7_z=SGS{>D&${+7SJTPPU|Hdh;$R4q=nl0g{f4lb6z*B6Xj6gYA@Fi>jlI$gIG1+}+D+SM3BL)$c(te@AM^Aip%*|4;TUYL?UF#E#N_dthtS0}u^0g1i1i_mNQO0*~K&nct*YGfWQs8a@(<M&I_O_kT_wX0uEep{Y46E>q9}4fk8#hVK%+^Z>>)Xw(iyya_`ofDiv?hJW-VbD|&s}SVZ>TJ60oFC;(&o2OYuZp_)LfyAD{AU}*d=O<lgV<Iz)Q^`YCWaevkE&<6IE`A3qY;Kp5f50muxXzr0m%pYUP;XPg=Q6g*d8Ud9Xqa1-%eR$L-IlWKu7f=M@EH)wrA%8X&F;3p4;sRR@TLWT`i3g{WcXN4$b~5^rcEMz7dQS9IxX#-P;!&j=2+*SipYsLbKQJKrmhSS=C~xm$-2IoJd^%i3aMMCp+l2OgVt_L^N1s0jnB<ZxGfy1w|8APF52yYQRMQ4z@DGXPA&;}p4Swp%u{2bqh9bcFf5ybc&5zB@9Sx<cR|B}o4$YoOZ6GuDx43hj@jTDKy2(68ovfZ)}X%?51hvcc1K82zPhdHybZ^oXb@=x%-cNSPIr{nsM5m-nDfW72*hi4l7v6e&&*x%J?`h`Lls@>W1xop?wtKQ8K4^f-_brHmT{_EaiTE1|=_aQbJF9`dPYPuQPA`yA>SNQ$S-J6+mNj6980eE_^>{D#!L1iO&YvJ-u+(yt>i#7L0#gs>goh!b@Os#vL&h>mEnqtpldn{iCK)KgEIn>}N9R8Aq_#o8uQmwU^4(kvVmbciJ00bP!26#UVmmWA((5H%I?y4~=PS!(FWsq!Lom0DW8#U2xJ1i9Z!P$p_ZK_RjgoLk@1f0Yd~xyJYR7pWyVJKEmw3|ceeUYUNV0j1j#LQpu5hK-ib<P2Q>WzfZ27i?JJd$rh;Kk$wv-uZaWQVKw4)#Q_QWLAtheZg1<UJ6Dy=Z8*rO1b`?!@)M%(7EkMY<`BWP4@`%+7s)beX4BF$afXJjH|?KEA!X)4J8L<CqEVxDaO$uK(B&g{1Vno$-all4|O<c6YLHY+NtIiBHDdX`tZ*Z6aRT7N~%G1gYDwVj2TXSxH$5e3T^X-4)bYISPl1|xPj7&$z#5|ljQGoxUsrt|Jye~vSx@EjB<7bdTL8mVTgY*xHFBq3KlCZ4Kfq4XHH`g@q;WS@LT*wQ{4^K#jZ@v<cl!hHDF0~-<8!f;Ps3z3!d7kx43<0bk6boPTVx__3G2S*)c>Mmlucf#85BqouUA3w!u?sF*kdC@7pLSTH}a^hbpO|wWtN=7g|*(l3B%WIo5kNT9+%r0bXA~9B!c&8v&cxsPhwIKoGE>lN`lb(?eJQ*l!8;j=utk2a_m@*FD2HVy-^?F}U!uy{DbsyoS~klAO#DurrtkM+-q(kdi}%kR09<Xa#S(POWc*Foji-9XcMnqAdx)`dW&+_hwjeK4dA%Ca#fUZ~zLKbH@S>Pp_DWl#b4jfl4F;fJd^z{lKy0DT;YOs=&UnYF4v=tgdn+*%VIWB6QkY-|_^gA_&RrfF-mi&ShPK0poPDjq$G;6g7zqy`X8&XQ3u}wK(=kiehqfasAW0f3<02cV!I()B=ja6eLEV6cx1r!0Yf@0PqgY3*ZaDH{1k<g%ju7LI6R0`{+a8w8Y<?2j)cbI7pxKb#Nc{;g!8J$&C1J5Q*Gv33we|$1pk05KaOT0ullrA5B%gUd-@ZFPmD@aT#@4EJ)g6Uk>F=ZSH0A6|Liw2!v7|-Q`wRQqF-yv$d$$4<nUFMEiFdsZC+7A6u7*N7qWZRF!YgLRG1%^=VI)$MZbjzA}RzPH1gH(kQer#PZQR8dn=x&8kLqIZmh4Zndqskr&jSP8Y|?g`{@tb*-$ll?(MzA_9>>ACbt@88wv;BdCic5`sE;ZsSHQW<sjuEmSM9c%UGbT&-hSu49!pL<vx<po+O0HU|%0R0{{zsTv))F15P_v}Gx+HOAWIzP77FN`FY3Uj)XsTAu0tE@=ZEPe}v6`HgVfW`mlv5Hx|$eS@E)b9b|4)%vm(r@=oNxh@u{%&Uy;+bv*E7^~m?sz+5GwcO^zaxaf6O3KA!vmyDs;8-H<`dC$afna$%T(Dd%Fpwj$+NWx@fi|@+HMO9+oUNj&>Ts<*o=ylGkU-zAk}7F4E(WBW?1~LXhrO`2r&D|l`61a7iz*^9bwX_+fT2n?*sReeSG9>mAQVI(#=bwFeUGnDwL)ltiPVkA*4OMJ;-Nd$_ROUd(M4CV28%GQKy4)Ph^R|)m1I*JyQW6kjvR`S(n$#shk|tCOeV{u)oavJE=-DyJ-~5eM0K?F<zF_cs`89<Qcx?_1;wu0w7PX`wHzc)j2N*l^-Gv`l}IX!yNalhYi$tntPo-<hP$O&S6h|JArRNDX1yk>O)G(F#zPkwN@Q)_x?5dZV^u@ZE)Zi?)G=xvRoi%MwXDm1P`lxT><G`t3ezz@?E9cFkDlBIv*805By>7Dnxn%#op!*9%vucQU`gPo<;dOIPEEIO^;jp<YrL|v6{}%uB8#83P1Gq85vpC4b@fr9T+F4W-eXLo*s6>Gr5cH+BVr`lQREdYqSI07fI0wVpaSUBPE{2cX^e8ptP6^Nc>i#ol**K8t|46prm6^GVvQ;A319>@sw3y=0G(hpAk#r-g!~<;L#K}&{(JgXQg)t<00Nl-T3R{`Q11CNJ_#p%+0i>Pd~ZqNdo$7qKR&1495?1BlIXyIlrUlb3Ez_~qomX6GJ8AaH`^z3?C|^;&e%U)M!GH^^!}zEeg1<~$`|E~><yoM&qUvNC?b;4SOQodCpa7)5($Lf{vw>bELqAJCzbvt<p?RA^J#>TGTo>0{X2zm{x|&TO}l4C(=xn>3m<(B<FE7?zaN}Co1gp#<vWBdSJN4a!5{?00~12Rqa+HoJ9VZq%J28sxjnx45K8%;Q~rN)C-gb_%{QC7+bNyz|KjxL{5Bf*jR<Pk7?42$!ZESoOn>iYW`7h;pOi-CN#C51o86&1<c;4<pNtgFj&h+>2qUF1#-@<BKlb#8@@K{$e4C}g0_IXV(WYL_oow`sjw`!QW|WWw;x?gtkEd}vO0#Cn_|J&4eOP6+dT~14-xv|os0OO?wv7=LrfN~6zU=FL4`PoMRB8dsm=lzP{B0r{HMC-U-O*pHFrwrnRuKBEFaffeAoN&xG2P*Ua6X=dJ<bQmI*m?0W5-~*=zs+ZNtEwt2s9_$7cNBPi_a_|ArQJx3cLl%Q;M=FpAdnD_o<uHy%)<MkRfA|qJc3Sn28QtjI0pY3HS5}ebP7oJ!VKFjSRnIl+G_Q?a4AeJLP_d-Te*cliwcWM`zKIwEO9#)7>R(Dq(yNz8Cu?GiC3V9pC$g%_99cAxp`xBRiZ;xxJ(0xr|0S|NUunf2@LjNva=>{Vn}r&yUlazO&Q0?+vG%awDbe3_J9_Ib%zvFhU5qxl2S#Uwm#UJI?5_S#)-GjQvenQl|2$g#1tPx6_9FvNM@_^LJBrDZTyWKj>dd!APA(|L@1${O%n~M&6S7op!%DC8f<wncaIjMn0!NItn1+KB^nhP*NXuYvlt#N@zehmJ4fz)|@g%gk!1=g-mv(L5I;iFrf<tX65ScjMhRa+=!J8f<9rDk>TDZ2M_c^7vh7_|0`o&(BQ#s?(U5CXl)(-oFj&%n$rJ$)(|WZ)>h5`z4j<ML2)|du+K>l!ovgzh>6XK5*kthqy(I`@7Jj_%{GxhDr+1hF3aR>GVNmxq;w`f*o|3f@Z0OFR<}GSi-h-qwOUW6J-Ls@n{ojF!(^%?mQ|PJalQxwgu|8G&D(GTeVw+opA~yeQrI4qp%oR4kV=Xa`=yF1wVEQ*G@1~WmB6eMr(vHGRCO8>6(L)tAczg#UtjFyg~EIM8U%(xyeJ`qV1CZeG3OR&PcjI`8Y|a3t}7$AHKcKxj1Wr-ObQd0wryKNENjBTH2Y#TreYnqtdd<}Ss*LAc5$lZLU=Q>H=>(O&TcQ#UdyDlDPP_2Zm=DVtKsi%xR9MCJ8$&E$26l61}Mswkjk#8EJ_Bo|C!h!GyXQ7rq<@rR97OkK<RiGYk^@Qqmcq5)?VvQ`#GhIKA)Bj$2CyG!-H{5DHH+hbx<$$)?|I{D1f;@UNj@NfiO528B;pYYDV11zU?63E=&c|an<7HOw6<?QfF7x&!F!xGDw+kIbr2={V=hCQERExS+3QQ)~Z*An=!i7O^VG3reAbdMM9?2NVm{UtDZDY#kF=uMB4&eSem7ZM4l9d^7*C1_w(JRfcV&9;M;!Bv1=#UWi+HZsw}Ec2LhvFtS}a>6yL2_Zl&6ls;VRw;sgXzL5(krQb={^m>n}uw?SbViM-dF`dBAjmrd;n4vWiJW=$bbMw4QUF~&@g=wQsHp5W{$#5$cuQXAgT8*@Up_r@%3aA>~8=Opq>&h#eI&=G1TDKn#H!pukR4iD#qx7!Q^p`mLPri;;Ix0~25n;8cW?6@)M4K1Y8JIBXAfzjs%jnBmM|GsR3jVCV%@lpy4MKDbd0RhQLN#uENhY?CZRKB+=GC0TEW49QkoT#I~?lW{SKPVcX#;oKRdL<eG03Z<%B$Ge@92yVEWb$w{9L|y`AnXGI)hBww41h%)%W(%h4esWS2pbG%ZrQ;=WcGV7Y#>l2Hw|CxFml_%p*sxW&oaLFNh;x%0+4H50ut4qD5!!h%2}5HZ(1gtseMQofM(<HWO%?>ON9uGS1T$UFQM6X!`#w{!yrXXKyGf{RM9WNEnrhwj$~7()(XOZjFF5CCFRGzmdMo&#$twRbqc?XUlPR4C)!Q?H5ay+ZH34IV!b<J>K?XxkHLOd1!`ZO2bJ<V-9Twn>2Z#ts>i4747r=@bfXcR6oqueK0pA~!eutgGsL+WDI33~@TA}SZpP}{PYw3y)Q8n5;Bv27PS(V}fa@Yraw0&WLmJOx-g}~>BA{r3-<90bQ!T-~*rL0Y0vCvnMhHd^$}nmoEmi_(8aOCy$m;7JOI>{1yt_jq(M`4wjH_ov$2TSVlMV0x7E0L8Sw##8xXD-)rqBBPcV}Tu<19lc{1AsjH)Fw{3);ht3M@wrl2$fwt)x4_?w$_h3DH(|TFvX{un34**@vq;fFcekpqjbF1G1`MI4ANuE7G?*Mk{zsVZUf2q)q48I8;GmOWg$DZjE`q-RKyK1n^4DX<AAW?$r|9fgVwt?}q-wiL(2{E1)s61E>?N3?zZ+*kK_?B9igEF(0rE^hq|^8V2z{7>Gfr)hyJKRS!tuVaWrk2ClvTfsNwj+A(ugcK|4<o&i2p`vQigT$F(-^$xR98<8+A#d0p0GJi5z;QP{Yi%?5IGu4<;l6`kMtCXS-$F%g<5DP*D)OFJc^ANB{0;IEoC?b`NQHcplP5wfBK8)Y>a%foaLRMwR>fOC`*GCEhDhX~^m|hIXi)at|!i^EgQIgXM;#Kige?fSL3P&-TUn)aFmG|g@ge8)f9EIQ?dGnXPb|7v35uCaC`ZpS85+;zQYu<nMs#F$oMQ9+y6l|EreyNbTar49P{Vo%ybh~Aq<(k~@SR*@#u3%b30n+EIG(vy|q3Qk*`9k$ji<r8BUb+qMjVtFV+`D1P%lrm>!@KdMCHCfOV)B1jv7_uv4vhRIb{BO#z~$}GN8|cKSekex3=%<9g>CiP5nvY$)anGi<R6*6av3SBDG!TgE)!J<y$*FWE!e+EZ*tW?={<rGI!>lV07PQ=8pwU;W^2Tt_<u%<-yg<ZCWU(l+GRKZ)<)zxNJb0hOi>|R!H~n#TE#PGPpk)dK|B9$^#nqcgdb?&tm1B%;g1NqMxFicsvH~~t@nFTSzP;`C>Qe_+ge<YC;MTAu+`qoiE}0Q2P5l|Jduo0S9F;Xofduu6yUEKe>eyEi@GTWi(1~lB;xE{Ae}neC7<<@AFJHik<jhsiYqB8Nle6U6fR@}@MDN#;R&>D&uP7U|G^^lPK(Q10ii%=urX8}J`v;x`VdjIAaJR7#PcILHPkg@92tB9+6x5oigaR<N}@$K&y|QvcouH98W|w`4*8$fRzWvn&E46SE#evV(RQMfO5Taw+Drq_8QxXjLb1`JVd??aAD@?@F)K+j#y+@YTM?y>i<nrqob<7}LX278>9Q1ay_WFUUzn_)%ER4ad6eqp?+7T;2*q53I@1{OwS@)-4_or$JwPkAZ{Ru5@*Hy)DL~w<HJ#dGLy~EFgsD7L6Ca>2w%$n17NpInw{r>^K@56fCtDj<n{9Zhy;oke=Q<T$7Fli})h|JhKHw>l1KHYhW3wN0Z^$LDA<VmKtnJ(#sOOQhXm<xH6C$3<Qdl91P`Ey#w=hzh(dx3Y2iaW?Nq!wG>t{#yl9C)S#_P#?OhDbtk_p(BIIuT<-sB~YGfKfoOnz_wzWQ2kyz2;r8OD8Rgwea)=V_lvpt>j|(b-ERNK5)s%q~97wEz)s0y<C}=>}BQm?3n0i)eO3AkxVKnzh(hI~f{f>eSvy=GH>rCg~NFDgCKQFd}tGiCA|;`+4d=qr@i8WylgcNxKU{{8?=hh8)Wjr=b_aEnPp$C~CF4E}#>dsZ68G4l!z)geW@pdTnO%kMwssmQs)gjbi~39%Yt&e1We6Tb-!Tg><xV#KCY!;K+?uxB1eZ5b>%+TWn$yH~9&aR!&rb10cDu)SUY+M4nhF$Jv0g-W3I=3tX*|Mcy3-SlnpdMLWy@Dw(h9Ur-@`2vemJlY>79JB`}|{_JU~>m9x8t?^zM)DTZm9!0_<WEg|%yCqx4BNWA;yebbaGqH;<9&;NBSBV2k7JA48<U{~<iv?oE`}-`TF|lc=yhfb0uO;{{f&3mEL-W5i*HD^;ti6N#u+X9&MT5e3ngY`2#x+R)zYw|jnzYH)vW;b+1)0w-VaCI#jd7#h);`frRC7gxWDZIg?O`Q;_`yP)LReruBfHVvPpwm?Ac3T8+v}cf9n7COlElXO&I<*1-%-;3nQ*{Fo-Iy0<S*_3epXdiq-<zUa=CP8HdpYQ8=-U{1KppFFXBdC*G^k(Y$)LLn{!nfDMYw0L!~kI3-poU`fHxCh0U-$e==mi!Tyi1g-$=2u`OaE$#!9(aUFZKSg-Bt+J+b+&crr*)O7~nLO@=IhKNtx@Rx;0?(Di1TlMx7^sjVuf16I56P0EsPLE|s5Of(qVOeosa&|LtCpm)3-C782XE&wtRh(N%&RAn83Q&HhgKBgcn-N3na6ESN`72HT`_MHd#^muP8Dz%a1s`ceVT5nex1<P;J02l$%P)F-dr#(P9D=w|=*|5sDo{Qu1t*l){fQ5~CFU7LO+EcOy;UfLgvjsaGGNj`K)WIu-SGFcx7;bnk>?}ezXk1!rJ`g6IUZ5@>J%Lijf&CJ&z5(7@?mmOq<Ny`DAPJMeDo2CcpP$@k-RDT6ouXU*(ZhtQhTqBMsWAVL3c2aSJ5{-@|MC+`}wCgTY<i+#`pfN++>^}?d?70<8eg<SuN^G<h3!Ac?)HSTh=x*VrA@?F^2(FuJ(gvFBsi{v3hfwaAa$gA8q#&H!f4w6MQON%i*8WY-O`m6lnDAxyLd<ubUl<A~=21IgY!3&pbg%JkUD;%-3oq$oq>mOA**;ec*znA;Y1}6O9sa-N5@_8%^vRPRzbqG{&^G`t)zcsQx(v@xHJbwh!Tb;TY6gz3Jz)jZ^^v0VDYY5i5K~OT{?rrmSNr3~vJ%#6-z(88A)OaqUl2;GWUZg_#8o+ZOlWOgX3KKMVW7f^FCB*dEZ$cA*a>7*PGpryw1_W&=99)fzQhYY5_=lF88v;;dXJH9k@SX2Y*rfD>eZXm-cZTiHEZ&AEWx7u4^p&?cL3c~4P1*)7DW^$0W!Ctq*w3{vYjIy^ud0+z!C<^twVNrb0N+cFvQ4S;wc8b)maI#Rab0j`fR_~mt+G~8fv)rHffRW&b48hv2XiLcbjaUmI*5Wq??f~WF)ll-~*FtEvE9JFN7K=@Q55r!_b;;k4wxJayn>`Frt%}7kVaI6v=GTnp5ce8?QKODtk${yzRO#W$>sJHSc7%H>g&V)uu7a{)&)ZFoXjM|RC-qAUTZ)i3!T=q%_#%Tks+)x-yT%jITJ7-?-y7{^;0dR6j?aHrtRkR4$E)QV%n79CTeC4|(M~s9?KN>>-+%ba&G>8f7FWjF5wF4^MtCKCG?~ApZ|5Nawc&$Su5N09ag-{g)m*PbOLGr}6&rsf+ts8Za3(U|2$;l~qIk9X$L2~V9rTuuxWP@nVXuase!s07O?4!$Z?jvCXJ*O7k=9Po&lA+&C$2UVwZiyO;@LsSus4R%ae#)>Ped!6?@1^rXhidLZe%ywU26A6Kh8$YHw4YU-S>KaL$Q_(YwSV9oruJmCe53c8pYE|@9)v2^E^Q)Xsh=WsUMAqMnl&tpqq8Is1z6x`08tWB<B<-T1)OQ+WL9Y@gNdV9I5y@YWQ1IcniZBO;oHg%^0QPhhHPj}o9{YUoN}?UIg^gl!C(o!qn^O5nAe+&=CwRZC4DK7pY>ot)X$X0HHA({Vde0fm)_sE9{+uVG8Q=EAA3hDPsZ)D@NuaD2)|s`cvMBI1*avZ6UjK%`7YUUhj|=;!QP)*+v~V2imz1e)pkIJFvU5zfD`hYHlNx;Pfwz^e@e3ODF>$ZiEZV#X$Tu&QcAe!@`|8kv6Ve#OPUupd(_!W%&yoY#3w^>(Y6N-dhz|tEv-7|%bU)Dtk?QcVjqaXlAx-$B}I}9-He3pzaM<KZI3btebQ01UT}OS7|?U#dF+?fv9nv`xl23Jg0=7&J~z$+H~CTo*64^#MJ;{%Fej_T3wwxVD3AR@v+7t=o2+vU=7}Rw(?@&Cat_KjJ1mq4PQG0N1k0+&N7J9|8v9o+v4q@uk_fQ4g^;_X>Luak{?d%TtT$j>&pkmFO|B+<?<9|KsAK=&qrvN}5o>8-Zcf(!iwLkJGCWXXPMu(D0mN&%cS!`02j-~^r;dXr`CT;=5`6E0rOT5F33(k4BK$vO+~dOt7cVPg20RKmd_~?W!O<AVLsVS);Q!;ds9C-)<-*iJ=-MbH9FOASnqB<sSfO0mTF`E_7heQs!%P&hkRY;K;BwmGl<FXy_v=O8%ugHc!acH>d<nA`@hqV5Dl?=Zs{d93Oz}N=o-e!?mGEj3Uhc5si&E!NYMjoeicWXQV4CicP0p6D4FDFE`WZJ2hjPJmRDzdA!Xt9t9atYLp@HXLh+wVs7;g_KDjhoVte%j0&Vkj;NXrP-?SU*jEdRhS|Cooo<dftF$vv=fMJG0y2&hJEZ7h&ISBT1wN#av<USg|w0i4@44^WdVN3xanS4fQ1`o!e&r)fg~LN?kj^3uJQibY-_De~7X;&kqAX}H?|UWV&ckLKRLOfiSQ&sigw1*<GY-?3}MZ!)x!sHr6^(`!b?W>W!@KJ0-Gu=vvcg1M!Q_258*#+x(PTGAPS;MR-D!!VsW#HP<2u5!W$DZtq~xxp0{^}fzrifaLEbYob>kPV~CF^rQuxN1eHi^(U^3@?kd?;A;hv%16V{&A-vHNt@!za$(4WL`bUO@6tZ=?u8;8DNMW+I;bBvmV*Q>}^>T8yP$l=2K+W2D}G^rZvE{73HSUU1fU6re>q9fvjl_vGYUIy~SCaihnzm#rqC_gGMl?bd@%@{i?#@jtwHywF<ETiw3f}J~T!wN-CXER?$h`SHOzZ=##XvGZPY-oT<fu4yvvcyO>0Twdf9ZOa^5F?a|i?KO*#GvsRjI1Uo6Te>(P!W+Tz*QE&}uHZEB$t}s@pmG@}YH<foud-P~aFly7~nA}yz7l{XJuWI&u=r=elNN$x`frUv$^=C5ZQ_Q2t+|{|7KmzTL7Hu9q=Ktu7s^ev1-+{ydF|!EZs-y9BAPLG4BV4ds2eK9g3)AuRh5NLGy@N0qOeA$+jaXg5CIL|%Jk9`Eo*OWT;TxU#39s)pUmfOBoEbo5*|3p`2q7LAC>TvQDkWIfSZttMOM|b_IBD-}fl;<qnj1Y{xhSz17`#2=UECDLI=2!a<{=;<rI&p~SrtHU5e}sP1{EDRgTDZ8!sKp<9o*1f9aG*8{G<l|)RP|P){AUxfxn1)?l2$hm?N5Z2=}GP%AST>X_=wVHrU(82#8u3$MIU$_d1rjw{U9(){o`H5mt}kj&IGq9@J&#@lS)H;oWS5Hb8pZP<2cqeCoejA34UeI!|9#8<93U(elcPRp2Dr!BPL%1Ng{dYvAowl$ATEcyW~^piw`>#m!R*8>1;h-;<t)>Ux3ZHvRyVtq*H}mqS9z*fkbZ>=3|;mdc;VEi@q@bDvYyVNdd_lYDztsIU)`_-N`W4Gtag|LdU2W@`&6Asq8*)SS6NdUs&_cf1|_Yq$;U3(-M7POnIP&sqRt5S=OL^uy`Xse>@MF1ySJ$y|*0*1fw$=B|CDf;p9u)*Rv^3X*p3sZ9un)MP#}7TF(4Cek|>l|E0V+o8x~tnZRlTF3CazWN+Xc{T}V_i@h?_NYiz#{e!eS1U;SQFIqMU0rp~_+h^(u!s=lLdf?3SPq{!KwOfKuB{3&i^$rWH;p*$?W`cK!d~f~C^!Ao1~6YERH@5_ya8Gs?1k8eHqD+rYizA7Iomjh5HtWx5#$K12<!swIeDE(!L%+x3DHhhQcnLgqvVD@aIHhtEQO$5nDKEi2s=|(q3MVqYER8ey@&ZCbn}4E-1defpvE=|08~QXe@MG4zf;h=xE*4NSCDyIp~jT5RDMXwt$dJ1>mvMO1>eKo>S&Hu!Efo^uujb{-LDK9dmyz1pa+C7HOJX7zkxM)Aqs^O9alM$EAt)o$S3T0;W!yYxoEJ()IP=L`R+gA_{lsm#MfT`zTk`qYd29tNQ`n;KAlz!yMYd(e4ndkGji;h*BD}hTGnmut{qd6G_SE7*rlr;$vYKw=ER~Q+;l3%mn|!Pb6$zsxbN5a>d%6M&eS~Vzz=05DlumP*R9m^z}bo(iT>P>$%LFM2_i7u5%t5sdGlXwtnm4-*s(R;AA;O3tkOMR`=kRu`p;?rI8G&-9jw{{hKE2<x-yXmRVkUWa|ESrJcwD)x?Rw|(fXc>*v(f)8USi<7KLs0r_y}~^sQi1rUFf6VD1_x#48p<Bj1BGqdO~z{HdFnIGxu;d-buy5rCA(B;u*7;dcvC<zZ3(?!H^F{VGCJ96%$il9Ak{2h%i=TG;a^5O|)<k2ok|vlkmfzxF=+=EdfJU@{J1r3ZTHmV;p=*~>a!(pKJUoK;O-ZwP-IM@MDGC3sVC!p+mB29#Ku%%Ecjac!k=zMz<?TK-L{pU(QhW)h(%XR~UMP2{BYE#`oTp?^8+7A<q)q_=ViZ*2PHOY3LXcIPML_GnQ?GcD|oynwfv7G&EuEdt<k<N!@)j6I){T_|B90ZC4epj@Bx@%!3=JYcHMb~B3+B4{ck7nZ6%j-I(^CKxDjo7+p`rv~)kNGl!D^QRjgS7wMdGECAER2C`ba@iR|-86Vpc|?dnaS517ore+q-{=ztKJwIm9Pt0;LRZ?KcEcB_hm$mJM4Le<Y%iR`Y$)lyPILU?T%Hc-WR$)FYEvpnICH<`BvZEg(i>@3=>C%~ZgC^X8HJ>=cIa<fk%DYerZStn+^}~u73wiyLd>=TUFqMm$5tv<2XVk!+!cW7mEL=9uRWI(1^PT+bBAK2!}9*%FaKA;nkjdVacUnMJiMb8#EPF_20r3{$~7llY?!hBrH_ZH+?c)|Wa8p7we)qe-~m#8bkXMb3%k<hVXMGwCw?x@?rcK8;5UMn0|-Y1Ytecr<v0=dq-_PuuAePsa}i)pxg6pGOI;|QalT}z*n}I}2}H_N3YvU}(IWWJ3K9#CxiuB!TjE4PO`)m*2etgGIKmrzRNxrVGlGhW|MFRnsL6z;*Z~Th7#uf4i8&B7V$3eXQvC`1$q~ESr~G}v$VvDEt$w_7Vnwy%3j_!Eaa3j(YyC}IrM3xm!~#7a(QBu*0hr01Ey|9mMkcz}j<pvH1nj`T=zp%x-69AsQGSP8XD{W!qN`KqL4h<BN@O4Ijzuj+xWpShL<#xLrE06(-9BX~WseBE4~i44Y=07!>&JZ0NWd8#wD#H9otcN9pH*+c%hv!kcKoq2OQin#tvurGmsk&8tnYn>`d)7dr?4ar%=v&*JvnqCK=S1%_8}Yd21IhrR0=d;=C2V`Shvhys?b_yKp&&F85#gcjiY}`vcQPsyqn+RWKD+ZS^q)_C4-<0?@dGVL4Xq+qTXhN6OkzyRiJgs1$91@hMx*0KCwqZe#ap_q}@Mc1(<@jpxe-Ybaq9H;u&9tz`Q0+DZhTnrX^W>zbqF;#sVLmt17OVA$P<&vr6p8q(68Gg92PBx3}1^Y?s;1;&HN^KI7o<Id8DjS~-Y=Q12o{opI5n^L*tw6>{&dj-mXS=JeOYRI9(s7_iDl$8%J%fM#@-)wbui_SMrIG+xGOzCyHrt%M$rn~#6#Qw;hC%$}rj43$Eb<IbNUl@O?{22aTNmAYVpq6{sVyeTy)5mhu&?~4fJIZvpL3Csw{5xh5sPt7VEiTGh9EEVGRz~&K(AOnlux!ImX#*&jP(d(HXoW>~jkT1%{Rg&WzvrD=BV#N1!YPIWGE~lb}ltr{}ZC1S(DVqvc(UWDQA#ZI01o65`>k47p$)q=Gk{s8?mJF?ho1#lNQHYyPQd^l((HDs4fTn(;bxS2kFe*Gqp{9uqNEw93&6L8BtyHIJ493IpjhC%Xcw6%T!WFPuUIgI#5w8hdv`uyg1Jw{q;5=-SfAjm#)hx=l-?lAa^6Vyqi#Yh`1Y5BB8?`8QZ(ZMqFLr(k_S!Cqe~s{8#=lv_$4cL$0&K$Ky^yRmL_ePE`5M%`5lgXa>%RXl;HWNirB__;2BYiqC}BUS<DKa1L8pcYE{6e%1ELUqr5hSy4~S85G*j{o9T?%T#uzyWu7q)!tu)+q#aidWEL&^HRkbH5v%B&!l?J;{Y~Zf70gIqXuJsV6GYnNJOj*ta8i!b=a80#C9^)ehyl!ZOWC%>>uE*cXLV*xr#^bS5`Y*(Xz}6FL!wg2j#Hx99C8{bXqhPY(GG&`ifWFt&WPu6#Y$3=;5v1?q^I4?jye|DiTt34)`}}^ZMCATR@7%K6kC##cElmUXJxq(zJ9BEKRTulgu9`@3()#LWQNb^SHW=n{VlAx@hgHq+DRCje;6Xh%GnNAsMLuF2A(`X5mX}l-#X!4ao>}UYz)L=7nQPp?3#h;*<bK_bs4XGm_n$Zbi-8R+sK8hl(MhO|TPS(4Y7U){W}lU%Ob_FlHME&YuYO^jo}f;f3`4O|<C$J!=giM!^}BsSybEP%m$5nR#AIdc&RBTF&(R$<kXH^-N(8=1y_~3q-lyFfmou6#=H%}d8Vu@ek*!bV;<A@G_Fp!z7iV)NER);<J6T4;L=lH1(NsI$&v=c@#fRf9;*@tl;AEal^HIt`+<RkynZ?}>g45yl+M2$_Kn|Y-qbyj(Lk@NSe_CNjR{<O6&d2upmPE&sMFYy*ry9)eG=1IH{6Xgu#Ue>U&b4UcO=<k9^hUg8WZlU1IVR-C|L++KMy5vsXr4SH)HeTI@e+Uf^UOQITb>$wBX9TzIG2Yr=Fi+>fkT7a`RJVSG<n(R48MP1R8vKW!C3qrAjs1=o;H3C{LN0PjNZ6>bWy@!VADPNR`CIQ%!ZJCQ-iJ+9WiPR7ar7&bC(Nem9s;=LsPG5?bS#SI%C{}*k$A+hqr+zw~3NzObeyyK{bldCcHvnI3N|UrON{cKY@JgbV8E~A{zKfU_~6xi8&X2WuRP&y$nxXxgI*<z5V02HMc1#Hxxp1T~Klgvn6CV3OgPS2d1tKv4Cid1H^!aqS|AzDkMMRlWoY>c0;f8NgG>C%oeOj=AsnLiz17inr4w`h^=uL9x3NP75F8!8QIbA(W!{xe#N03QlUL)W5?`E0eBq4@NY2LiAs|9+Ty(+;1AVm2kg@C+xBPyeZf7{8i8M{U{&P&XR`!y3Kvyk?y(~fa7!oosEnaGrto@cQ>4yjIQjt~bFo2>WpyGOb+8uvmfekM6XNyns77`YCkm|;xuVvWZK;uQ(Mv;83@HWp=^AnwFvO<(J^ac}h1EV;BNt26@^-T3(b`V*kULBCTTpd~0Ir=$E;IZCwpuScG@SGrMF4%^pj@!XK;FwdpLbyn*-icHXqF^{09?kX3AY?+d33Bt``#2jdL7Rf_G6t4x}4{;9uFE>t)F@h?I3!f)oXD}pHDM6)3&lYLZgK2WVjVqOnp>QX^h-ld}K_*671SPk@Q!T^|xo>mLa18-IrWhx;-mTbg>Do{O@PsO#|{;g(3birHo`29JR-N|Kn&CwB?d9<rw<db|xvdR){1swcTLr6N0a!ut#4(Cne9M1eFher(XE%8eVQT659&xF@DtOA(Fp`o;$5NvsjZ1!i%3EJ8!;D0P0FD^dAGBBo*Wu493`Rc6Z7Ax__uMq2Q#;E;!@t1CTqbTdK9iVJ>&9l?f_2zg45?2J~pku?2y(K&UNtW9X8kGQEs6nV78XB^EscI(E-8nQagZiT+0J-ambY?p-Z%ZXA+3lh_R5S~v6XWw^Z7;lj!%aanl1-Vw{jaNFLC{!9aU0&nwT(_Y+<{#cS(X-0{P=fEN|&!`ml?(F~cOCA+&W<Fzs_^mZ?d>pmj=mc)w>1jLA=lsCvmYO-U5s;t!poJh8>AM@gW|oy7M~)y=!k-bMi;b&TSwirYUP5mwowk@4-cTAb%MxY}@I(tn8BoFja%^S4fa~VR4O4o9bCK}^oaLZTc8-ZWp>o_9v9}z9<*kfrviN5^v4Cj$sPFqQUOf&H{^LHX-=M`$1p9g-#V{i>2M(Z|PO@HpfS(zKJ^FMf_6*9%b2C>8x7L4-;Oa~kk&&i>rQyNd-)!a{Vos__JocR}dXUN7eVZAI`^yZP!p%KHG^^#ORgifJ)$r0AWz71iNN}TbtXm!-PAG}X$;DtB2TZ3Kx=5vv*k&s<5h!{&5d=LlJH5d@V+C9I_Or(-CF~R6Se*J`F3}7`M$-{tl}CI^?J~*dX^lUes1$2J7eDP5<pb%wpRLJ93B=;yuzPQ~NJRDvFL@oY87Jh|1m#e5XDRDkCGnc7%3kO0JrFEk=5y!}&j13v;OXf;%U@r~$S;V%0d*D%$+>h5qhUv3MorRe%c@RJMW{>t)vFWTR+WyR6(UECpO%s+0;p`llSHtiO=$IR;ErN?zOPKMD1AX=pP~iPkgoZ%#Bvo*4>a1$g0TsG9{@O^iS)rQ()Sc`<+w`KFJ`Pg$Z42AqIp>$wC#X9SufXC0=#VSM9J8QL$nLNpfC+99{2`;C>{mLtS?#@l*_B6dFViZr=+`H<kmWmrxbL>9{ndl2w@vZE8{+3a!dj!s@dgMBC-wFAoCVsHyxzzi>r($(JyrT18n2~)%Zz&tdgSBOHG?FFfMZ55-9XFCdM})ou8H%zej0Yfb#d85rp|<ob=<yTb#obKb@&A`HLUGKWUZlve48w>!m@oG5;DE6p9?F)8*?ti61m_12x~JrGoV9jr@3$n8Dzm2naH$|KT#O$7C^S%>N#ryx-y5XrCwyXLLCZs;P7a_8Kg+??o%}&^IP&poYQO%TLZ_EUEId|6}NmfFV(!d|*Pb2$z8y?9Rpuc~g(*STaH#c1fl|H<n!|eNy_Hs+`Rwf7zUIH~2hf(v~j0;}znT+j)^8+pti^oMTd!rjfDKgy(c%1uW{s^+XZiP^Tp0M@I|VJ^$RdO0K#sH!ncm{y@IceWYlAtbmFRPQvQV>#Zwk!_|c6Do+)z4q9VLOyfE~QcXfSduTs+ArGOziQ%V(-|aXFx1)Ddniv38DQ=HObx$;Dw=?rBF{T^Wj?S1;D{>&WSgZp11VBG)P;lY!cD+Ry^HR}@#82AM;Jb6muI#iY?Rvi!4rivaX^jO>AFAu&8su&Qa-|-?6_S9K$6R3JTo8!^Ey3_g?5V{pr|p``QZ<BppcPzIMW_zpc4|GrN{c_1w%yH-h+%Z%MyTEbCU9cj00SjUg)ujo_yyU=a&JR@D1Zw{CRgaoNRb=pWxOpCIrPaB7}ANHQ95PaEV7bv_hl;lmweVh30EWGktLUDP8AhSS_<qQa}b$E`;;=l%LCOBmpg<6<zSXN({6PcK_Z%6Y&O{s2cth6ueCTm*10Adi)xt9>ME_YK7lgG!S$oRVHsFZxbexw@6$st>m9Q4JzM7aJgg5pw~y;U57WPv<2pyyFybw2@BuLSidpdvll~KWRS|AVCZNrfwe-cZ_WO<ZyCxJgjhIG{aSD9_mZF~5@_}GQk!V_Nm6bxkF3NK`p}1bw>O`5n(miQ7wQ`Q!*gdDhBUq-CCn&;G;G)4{>AZSxIik53p57MuSEL8!aLdfx$=V7&It}+*!O<Y83Wiy+DI~RG7Lsc!H|LjN7YYZ<`1f{Yl-tK%czIP0tug2W4fPd1=nT)c7tv`2-!HVT<$I4~rP^8K_6SRz*exN?e9h#x9wDVBwo+;YpG#s)dD)1x5W^dy7s2_>s1v2W^v=ITO0E4(r4nCN>h962)MVNO2%i4No$)T0Z9~t4vUqc52`BUNFqoR=)2Ec#1kP{;qAIo8&k#4g@|87lA6`Ydk!4zL<P5*$=y$a6C^Z<Z@MTgq;MUdjwYlH=@lC-a@5ih!IXIQ2(TvaEjuMJQ()8(mv;Sm@D@ddb2qS0*NKsk+*<qJ!w+AC4PAo-(FokidwB|+bUZdMw3DyuIDo35fbHBU>|3YZ*V8+HZ@%L25#v+t!V22?X`=en-GA!We7(lPmVK8$k!;rAt5xC8mz~-SM_G^@R(7HEjh)OoG7Tg^k)&7zHv4M<ylR#0>ZDK*rPF;l&KS>xM30+N_Ea(4Z4rRfAizmr6>0@dX=c{aQqH#oaNmFg=ciA|O%b=$}v99|fUP}<7+0&`4s;ntWx9_*5U?m&I$`VI+-gy*ju3xto!<>XiPRb}C6@PQvY&k`NR;Z%;izFQA6U@cRXD`-Cu$aW$SbJ>eRdmQQGQcX&&7*iRcm`aks|qNhy(`sj{732&6dB~67(O{4CO!R@ThWbM(rC}ak>@MWe5BQ3luRmTGog>-;^4DT(sU&iC*$YK5-bI}>QFHJ&+;nf#ERQD&NUrD*R>UW2<k^8(2jD(iB)&e)P1gUQGzw$IXdc}+@JUkEMAb;N+>CCd8Yhr_x3*`D<T|ZPh#@tSPM;jXI1;2iLZ$y7d16zB_7eQ{SD@^a%PHsW2S_KU@9D`TcC&SI8ts~buCuo?I@MEop*mYb3|FP0r67zm<MIC2TuGS+vU%qvLNwB+%+#J%_0&(Jg95nGI^XbVN!+wSGL33>3doxtGt*4Fo;hje+l?a)S=vzu){-<(nt${58Tm{&93f#F>(b<&lfS2JZJTUC(6cVC!RAgWSQFN`z@5~0A;?6{bAT|X8s!1d7l|p{++DphqroB^B`Jqq8bKDzlP1ZR|v4ha&T3@iO)s&3IInVB+sf-MuDOk`iQWLzsO+7D$NV1n+3&93HM|#*c9<d9-r`JZJ9C!Ss}2jod;>I6jxaoVlLN+Pi{R{*w(HfpCawWZw%BU!@<CoRUK7k$48}Tu0K8TgC}daGLG2n1q`No8Lo_fUqz&=kd#9I@B2D!l98Y9flVzC*Z7Hgi?1!8|8Y7{>WBU8z1lRw@*)3Mu(y>tJgAISJU;LG=f*Jq&>!itx<+oZH}QE9p8MtsiAB@^x036(@Yw5GXDZ<I3r$N09$H+oRJ4G7{N`!XF_s}PfL{e^RTLsPZhQK;Sq!{bp%eM;nNZ9B{qH!r9PrnObwUo{l+;VbXm>OwQCQ2edgPkNV`q+BMxO0_bW}s}o}(Z2@P51iP|EH+tj#MRWNjU-r;H?FZ|h6)gcKz8SOPJU5OwqvPx3G2ItVFLNiGq^J^>o!8S}M)CzAH-m}_0!)Z2uDI?M^0ys9uGC1uluXnlq{pDI`}i^x~0s*BF7Mc#W{z%m)=bjf&@N`Z)&+u?+%LHxdC<Ratqe`xxLYKq=BWi*Ame<$YJ)kTBSy!ew76-BRq5$Ybk{DO)?K>Fs_^fQpQTEOKgJw>7rpp;QhaS1w4-A+I%C->MuAa$<bA)Bnwh@Q|)(bAB|FT(^0FPf^d2&wxk<9n|Vq^0em6*?7xmvLrP>#iIt^llPHAEkw3+v6rbG=E4Ku)R(kpSBf6Z(_OWglN)jx-p5dj$jDFAc4a{%Byds1CA!@?TkSr>zOtF(fCtFA3OBdB)B;Xd2Qs2Tn9l9(JMA+3tqydLMP(ib7U*|54Mh-3xv?mdG#j_kPU|s_stK-r^ITx(x0Hx@*r=}F)<!-l#LJqU_wxQ6>xfDrm{fl)5Eiuz_C~U9Y{ven2c~V)bf!8rAW}RV{*>gaIDZ)alEK6k>~n_#D3c4HDmpx(R=AIHw{qc5c{Xhqw~KdkjRkWmGaW6gV0wuz}l-mU-h+h_7Ww-p_(M#Fp`4*+G%kC4p=MCfXiyLn#%tbTv^LR;kmC)Nt4RIgkY4&zVr2~iHCrBdjO*NTVK>zolbc1{T>J8ji<xd<50g<ug*y+)-`96R*3*)#?u?i-%u~gr@=;frX+yNHQ2~Dx=XT)&Y$Jjq?mAG0R3$`e^3qDvCh?=*oL0MZ4~8?t7)RFl;((!ljspjQ=^mC)&{CBy;EmEFukdGUg9OEBUCNU_d6q~a}@>chRryAz=JoHB)%y*)wi(OeenxRJ`T+-I};}?u@9cLudtk!ncN=Yp^hE1jg@ZdQ+k1biHi!NTKs9+!q~uNs0<dHMnNW6iOP(2uq5XM4mYW0YGxbbH&WLI`VqP;zF&(oX>{=}pc#Ywlh*y9hWdlrP%p7x%Ow3v0R`*ffyh3+bn;qeSb*u>@P_SYuj&(#WFv<c@l*pa6Y)YRvdsj#Mm)k+H6RTy0L7YRmx&~GB<Le*w31Iw5mGEFWCE2^l$J-E7CG_HBt$D1BlO0KlUoo=MyX(|ZP-(bqo(VSbIJI&Yf5*-;{nECjbWRd$TM3%&PvK^D<+3n*O&oypM|H~v3g2&&ML}!(La5tLb=w)KhEld7sDV{$5`zPbO-(mw7%v#8^+FyWj`;73d|k_9Rn-QdaRl`c3?Y|I?o?L&|3UKH<9`lSylN(3xc@^Sp2>-xFWZ(M4go@O}{E4KH1Fl*m;$P544@DUuoDNCS%9!lHmdV={M!xTN-9oNa~JxmAc^x`=o&c_0;*;KR<J>kQ<L1@i_wEOZ+7MW`-wIC=}~1e*NTN1{3f=@;u7s4WoiC4Q<4@sOIviOCS7<+5Vxr3bfpD;e^ig^2%U7m`wY!l|r=w?+8y_Us#pe1S=La$lf4A51)d-qLf}igH|cB`et<kz-kzna3%}2u+!E3tdrNbH3FiXK}j*iHXUy+CQP{$!%D7Tl;MxPZAh$ItP0x>q6yJOxU?1uu<4s{RQwND2|pbgW8<2=;G@>iy&@Qyk*}ZA|9E}J?Yk1+Z1Ghf)@G+=WWzE3INu@|#cF((h0g93%<z!9rqOilhxS@ZAGUl=rifitUtMZ9DG2>hbq$|(lkteKT{wf~;V+ti<R$YTr{hO*5;?M?VkuHKWQ-V^$nG7eyb1=?Sl`4h90eap6r2r{md3_Nn{wM6DycrQ3+>3B&q4r2G>YUGnJAgG_`L$K51E<E!T1ae-!WA?q<v1@8MA&4Mtq(fTQ$;>L`RW^&QuBET;nu$R8+Fc4y?G$@<1=m<rFvgnh5rHFnE`YkZDW)b!(j=M~1=aF9O5uQD=}<YrE;(k;y><9RW!kFg}p0r`e`{Zv57Zzh5@{NZ~;rs2Mh;lFqFsFku$&Wqg`+J23^)TVFlTDC~EK`N*6>EWFh^x`q*#k`(VeQT64dnvI-AB573S&m-W@{fO+yNH?UH0yd^%N47I)D6icvk60f$Vx=2LhGB{p-v-@T=@2v;tb~lj#Gt-#=m6$#`tq!~<UqQ!(x$T}b{-yWPSkvlyX`ZM_6zZ-mrQs}IpS?6(k^noYn|>zOD0Ri<F+DX!EHQf+tAkfI3ints#ymNfJAd204Mhk?vd<Un*0PK?H(FIh&3Ccik*C8^o8Lx;)jkpi?FUoyREpuL~HjfsB&kMgL-f51q`k4LrJiuGvQ@Kn&aGtV>i8nH0k<|^e&uk1vrBYV~ZEZ2E13lOAWGNnuz{Ql7h~<vAd<(5dmz}lCr`oFGf*>x&Rsrfg5DNeq6vM64|Y`1@oVYrGVZN*p{4ze5}nQ{))QJW%(NwA~aVUf#Z~*sJV80a3y}hc`fwd@CbpF!Q#_DMID7RLOO>0<odiRa3b-iJkb`*;B$g?RULkN`LVZptLke;=RNzN6xGL?aSf}}KYT_Gs1#OskMkfzVZ$(UUmW!uF^kf!h%VbArM?GM_Er+#OLp-HIcAUC?PT!EU$QKm0DnO6MH%xh#56dU?ZbqDAG;GY!Jy{o_>QY1V_&!j<mGj<Rl?K?aDvNqryPeZ<<Tb?Wl%sKBt?8R-V{eZ{o6pCHeFC)wLy&u8k^NK+}VCK_FosJF+zn2I}#)+C+7G4rR6?Q1K6h%$w#Sw+>6lXX_<c)Q6jk!IgpxHC#6eelr)dZ$rnv;rgG>D^g_vt3%?NlmL_cwG^eMvIm}B08rskG^W%X@HEF&>b2rp0b9Lmaop<xklB{igp*G0SzW*fb$2lL8)T_<?`!Mm3OSJwdiYl9X0+e)l{;>N+l1C$cnp#4viMCL&q3-(PRla;ZE9mxCIr;U<pFu89GorRKjX)`#>&#=A9CXj&JjP(HJ{p1hoq|xG=atR7X->j_6XC_#P0_>vaSo#8trc#~W2c8=vT^1OLZiR;dx#Ai+quU%h#%gyb2|{Td`3h_Xqp!V(Icrf$dI+=e2MjhKiDBS1+Ey>nb9?ta(3cpl9${|h7GF|qGSNKEdHt11s>*&Ze#x%aItgoLpz!w>P0@?3ijw^+Job!EcEcyksLX@aQ2jG7>MU=dZBtG)R+rso_t0=&7o;h$G}<chma6=kj$jWiOKGOb~sYLBn}*}u(i(dWD_~<{(8um8%mG5Gh#tpFjm1z@+wJ&4oo^S{GE|#W+l!xrKT)zFw8A`f>jARc@$<N2|ORWnl0EK#dA0fJ~M*$HFOmfmO0!Z&~7COvFMAt5|bbV!F6||AM&bj{jmA|W#8Gprp|k(vu088cA1*a^!OqWtV*qG4S)2wAaA*9H2AJIG45mkPt3Wj>RFlu{uO^8?zAS<bn|Y9Utjhbl%5MFYxv2+9{48Q)--yA*dZXDmY_6KRN=hedA<eVXh4zDCh7<3SERS|I6$C~wpLh{S>fGy8soV25d4WE-R$2C*ZzRlRptpM!;gAE#RL5RTFM40sO_bkLJmpOUI=6Ksw_t>=Uw{^NAj^PfZkgtUTu@`g!v*YHmaf8oH+s#In@i*EiAZ<?Z!l(YJo>NsP4r0D8xBfOi{qB1h&x&KLUGajrPu=d@t-q!rh)cY5$G_SZn`nEP*|{lJbooc$Q$C{^>Wk4*Yq6G6=VaWrJV<;B-|G7XV&{?E(k2HJsd~9;2`%ygi0k+X6-xl1JmEj^X(%X%{kxT>Ji;C@ufR4IilF>9*7fNgHDCf@}!2K>PAuP7ex1h^Z3qx>F?hHu18co7_Cf&kz~F{}SB9qq_P7HLP_1jwiG3|M)XBGSLqHL$zows3&#4TrnGyoEl%t@1K#j1!yy&3p(+2toDg#O%x~e1dV4pc9`|Cc~JKU3}6HI&&6`$^W{WmQ^I=y-GVrZf7(<><^%LQ^9Mv*Ns}4F{E=H#(nLd@N;VMF8M)iF)m&wj3bfB-2@|3D(<>-+9(VQYCUUk>&+DWNo#y|rv!INSW9k*(ejEbee^%Ctk6c!>;>(xT1Jb{Qlk!Y?9ZX&Y2!3eK%&MU>Ls`oi{iJLhO+*~fGE%q6zSklkl4DDhud}2Q`6aOjBLd$3A!nHpOmqfME7<PqWA}T(cF7v7>@SLxIJTpZPnpFEgzFaC638bHZE6B^7CRz>DY4KbeEZ@*QI}T^Qzu_~eSs;kxhLA6oSL-p4dCSQM+l?(3c8scIGr_jE{;W0cRulLBBb!%`cMmsx9F@A87ZKf?Ph3tf{ON^3P6?WR%|oxOtX|a!^a&Eq5f#L1cWZBWZ9)&!-N6<2>bYcJwod5w^YN3hH{35Vpmz$+=O}P@jA%Mb?lfBtNWNXIW`lI`GJ}+eXe3tu-w!KgQOd)1PIC=_t>E%vh2;;7OH+C&{QM1ROy#mwG61-f*mDClD)1=lb{~MKg+Al?xbFdT{wiyB{TH`SXu^fL39k#>}vOqaeXIQ4Y=KX<xQwxC}5(F?JTKypJgzQ{bAmTg1;a_-7NmNj!FdP_SD;}h>DmWzw~Mj%nYoH<Kfzp1sD3kn*4JLS?sug$@XP5sS7`~acsZeC#iXJdoT<}lNp+ZObjxmc!a6i;0=Z{^j&kpzt~1pf@KNoSQm$@AEr|{Y>bE|UfGsB2ONtahI0nIrzZw_{9Fy+ECXI6u{G?z2X6s2htC@;p<`$RE0(T$K-;qH985~R_HelBk%0UvrB$|`h$oS^?7I>J5Ust$NOKdSgKlt1_#!`+k9_=n4J^vG-dHrTm6<G?V43kSrQhZqg)JEpD+axbdLBYR5x6IO`{2GW!Zu~9YR=WHlv3ry@lA9DQN0G0#<9QQ+#_y7e&09737h9c*o1mBCzqJ$>LXHt@ApoR5UZRg;c9SEW+kEz6KyxL=EzRb+i@@Elq^U3Jh)W)gWc`Esx0DK^GpGc(|y0J``o=@q|6tyWZSNI*k(wuvohgJI7SSX`1B*>@K{jrA9{gxbjUQQPvNA>$+M@LtDMi2powKd2~}K=L#yCsA?jq4x%M4dEXrI-X+X1}$M1d!*;F|50h>)Vo}h29jYYaJ@6jEM{7P0_KVXZP2HOxZC7(9*+IS|IKC$N}gRC$fuUYooYoTY{7kQMW7pL?tZs=-)<te!-w>ff5hw=>4MvhFMjBjSO=yUQ!Imz<P!!RAQVyU*d0Seig$U5Nl`-sVV7UFmpc2Fny|C9a8E3hdSMl(1sjB6kkb>U84mDc^x%5=C^Dj-avcSLe`S@n%|wPY&zv4v-@ZK7${!Q}d~c7FhV402-lf7BuYjfyKs79&V$0ikLA<{adH9iDF0K4E9x+NZRP;`1gZK^FZJkQ6n8^I5l$1IjMCzwl2}<<<2zt58@m^#*ax9d)8S1em_ZD%A+{QRB9gvOUb#_~s^%Zfg1XenO*(c6E7-ju{v#;-6~5{+=qV8X#XU$ce;34fAGC>clz=Nhm~-c+V$#OO)yz-Q$?l1rFauAvs0c6rminlG@Dp|L#r2J<X&5><?oLq)J>+6t{HT8p}*Q8V5Vix39BC#^qN+){_7%{&VwTL_mx~u<7^;7{S?wRt>!a4%rv~<LyzG{o+ZI$OyS(aI>N5coo@E*4KatlV)!r1yhew=60+&7}b-`ift~tu8T_Tm{~Z~IX9i_hxklfaBv7>5omU#LTd83z1yQ)_k6isOfq=)9Y&V{7wqCR3K8lOyTH1>iOGB}E*uJkv`a{sie0?(IMDgPe@67&gVPYnKU-#`i1&8^eCM1&Z_gXTE5`(I2m(~L5#fbLBRn(w!GiV~1_c*+CgKCTActb;=puYg8G&#FbZKcJlNA#gXt_iCcStJ}hQ&Xcd}gpSmjO;~h7}!}NfR2`;1rH(g0**c%l%r24*KFjvxrBkNSli<Q49t;`jq0d%7ao^zzoR7mh3P+;TnbTam7$aIq8S*VAD!(F*ni-9pe`YskPVygX#k&q5s?q71n8XH;3N1`PzunaJz@2^(4={QTMZQtoRER==PM<XRR$-Dx+A3XncfornOtOqcF2NK_?52YKJOfO-!ILQd%BC(&VtSkYGW1Tk6Mc6QUyes16IZ@(XZfn$v#JwpWLLV4R-`YjtrxtjX5|q=BQBho8#U+F>->?FLD@&q>wVY3b_GC2T`SOulONQxHF~v3OP}_+h8jX!)o$t9MVf$%!=%cTnNISL`_PJY--O&A9FitS+87$Ofm1<_sp7JI95wmaC_hjnSC2-ex&>hq;0J_8mkY9PP`Z#_SY)atmF|Y>GuUsWBGDnpkV}hR;`Hk(X5c2H9)#M`@)O11T<{oAbLkzZHlQ@SR0$!z`v4tO9*op2XGqARu%RNz0%q;RzXFsw+B!hxl%p^s5nwF81m1DyY6TdF3@911Vj3PnRjJTa23vR|spg`Dkh~yI+z%GC`$M!nt#RlHkOk8%Sn_ZhQ6L)Pt0X9r4TC!ZGiO8X4K`y__aQe7#(nNJ!PPYv)!prU@DfnhPI`G!%5TQ+ox#D!C2nz#}~QV{r`)^q8m}%9e#4Ylk5@VCYG+y{iH&t*cN}Wu4S2*JIZfRc|a{$G4xHUs8yB=Fn}FA!FR{@B{S?$iN-K8O!r7#QB49p%o%*HJ<mBFBA|HRw5tQUI3|xxWV!h$w|PF>Er$vt!u`YY<gF_(RR}a({?(RMvh(7yIqQCfUUUvv!@zHM7YOmrvIYr>q_0wb6^7(e%7?mOoawb@06lgq3();&w$YL(Cw=*t<!XQHa)ajCro#A`sV1p_9^fIDWeJTgWs4sQ>7OZafneU#;sGTyXBL2KSGOxv*c-#a(+<Abz1R>I0y&fRW&&CSHtafkA<FyWGHjX*8hDv&$X`ItIp`2zH*4dd~T=`;2yiS)if;oYl9r)6A^UkZ=`r&8hNY06NPZd42ScbrS$GGFyNYnz)du~b%h?Mb`~F0S7{N!X<e$c_Dsqp3PN)a1U3>DMC;&EhRW|soU{3bp3u!8Iv~Rhsboue;qrn|a1_A|8)DnQU~_gXW|I?WA?06cAhJD)=mS9zQ62z?efrhsZ_s+MCRx>{0yD&Jyb2{4dpy%HW%)JRgY7}B&0MX@{>m}!Bs4IV7lYyH_tinmmIsEUoQ=JWdJN^K2i4AJDl&xHw3D$0%xesJ#u^pRw72WIXu)4kHVqWn2@0+tuocm>XV`=Gt@LT5lE4ql5#msFF7r%xPC@I1K@fm0aOrhMaN%u_G{SPm^?D4y))NNzCdxyAMC58zzd+(F@o_s#s4B>ngLut-q?ba#QMfO@On+fO&s-4=el=7^&0#(_o+WV(99b_SjHONh5mJ`}!wv?2k+=enQ}k?`Z^0@um-y<n27D`!%eYvjh}Ls6B6`O}?jqfS{N+nGw}f3dJx^kh>4B()L)=X@$WGzxln0#^XTulepgVutUuY2pW#WoJ@_u`-0e>?+&A67hFIOxn-}6F~!g_2Tj;<~dq(h(zE1QXr^NuiAi*eD|7C@`qM7lKw6JYf}Kg2)!T<f_*oz;PG8;rOQ3@T`Xnjj)W?)-_2DIH&mOyFu8@!a9wP47KLdUU|D?dZgC{6~2{hVFn<f4yhVjc%P@rNT1v{hwlDaRZyQ8_Vcr@*dSzVb{ArP!w1ET_XMr_@Ld56QGZP%F}WpG41h`fFoU4Fwfvo#}Ntss24DZWff5fiG)3xtyUJRH^$NM!0iUh`OugsPO;<1O*l2OhbiV$Pw#pZ?2~;+p$uxHqe^wAR?!KzCw4l-X)62}A5zw*GMkH0ID4y^v3G5+_sN3g^G#Jy{9%)CSHZ4E|73^3wSwq<NVxIU={YofFB_1-*T=^tBrWTa14a1edHXHp@uRHDC1NWeANyB=q3CM1d7k;yZ5Q^*TJbpOXv$aksm&1cB1c?<`A6?ixnd91poigHO^x4lR*He5eHt|{*ipfQ(XD`r%IN<@tk{3!JldmJal=599Vc@HGBE8?-+(0yHx?KuuF$QX^~x|8Xh0H|pJ?e!GbmrfGOMWv9&|h<aMB6AuC7dw0-gWFWQ^MXM`ls7coYuyBmy&MJ<BccGqQZVElFGRI!;me6hSN5z!O?yRey|ojYfx`jrN-qA0(rsXCe*j17ARUVsyxvZ&*2P#`kIcfQWJ%!>dT`Fu@w@1swv=lQVq$*CW(x<d(RUzg{`DU*{vC1!}qVEy2KKt}c^Zf<}$FX|<Kkc8RM(M3~reS)Nic0>QxbGOV&xhi@=|M|C>lC#UI$?8GiARv&?;Xx+fkDWA!4$fnoEOJ=ua4o|>`b%w#GX#?FCBzL`hz?R4~=+EnGbmo;CeITmrO^;lE+dng#yDbmsn!7-AkUPKxr{T>iUJN5zQN}Wi1__<;mT50YDBt}}LpfZjHw1Na3O1?JJ*UINZZF7NzhT3?)};J28v#?74+<CkgMnJ1E_CDy)yXTrjnz=Ttp($yAIEShcZb-xmVPCD$K1`gExlj}sgk+5b01NiPgqNytrSpAPistwq4iv(3ba>GT5wG!d1VfXk+9M{l-eZ)rv7M=N4HsvID>&#SnfU>Wd7?yBvhd--^d|YY+P9T`WWs%X+=&m`Rk8%Sy;oK&Kjj-=L|H$CA_$$dYzf@C2-3P3D;OstC!@Ge6^@e(hC^}VwKxCIC#9^jMH-Ab8tDq4#l%;p9}1KU%@bFVm)AwMhAt2BF8j`GZ{Dn4Jc0tLccH<w{Hu1bOV;isW5|44pz=&eLcy8*8T}-R*zrzH0m?v9N@6};g|6OHkni;s-SctMf1%r=Hg<)J#E}n)G&IppBSgGH~^=~?1^?lnY@{&HP`v%V0|sbLwJhu7msPTzkvskU>NZ2hXM&?QPMycKqze%Rx@Nlch;&>T+0m!B)c3Q2}dp&eGC0(vV&es!)>48lSI!%-SAHVv&+kp@tA5hWI@w5TGp2^TvtcO@kXe+TbiBE5o_E3C~Vp6+v?aP%d4P2{>mEdP({cH78eV3oC<cR#}`mIsv-(9%iGR3viM%&uM6$|F<>+o(-50hv}s^*C+Vpc=8o~8%*_#H84r)8k{B}sVkjX3RQO#~nGvL5*4c{Q#ILJ^*Rq0xy2>u77Buah#>$Yu${bNivnXRIpE_m=K<-Yu_<$NG*3#!ja^{SCi3bnCJ!tf|K2pvjpAZeX*)WXYB5@~UR*gQdR+yq*L;7!cZ9EexN4E<0f5E&6zn3lh+FC;RkDU)6l@NfXS&rPCV4~)<th=!Vh@3E|tR??*5qqyrMoBWsj;Jglnh(eeI$|H_&G3MnBB~>s)1J4=+Ix)$EN={HF=j~E8^N!y3bD!SYgSy?%s1T)Goc_u$zTi?yPB|1I7XKeebX@LztvAQ!p^RxIMZx_NeFbnIp;&CSRXWRrjy~-$@!e5P-Gur@?vn8xyjNXBgktR_pBDN{;QpZhVHY53|$Ni3w5FGrG{?ujIuGYToR6kziYsuJbk(m5q?3=bFg$JI8f=I$&_pXVqgbk0wUHBg<$-Mg8n{fjSc#2%;nXHxn8myZ4U{uKnKo%7$ZnF(MTI(?YAm#;=H5HNRLjwqkw1-fbE_fZ!aXsY1GFCGH^oenEpXmX8(SM6y_r4h$9I871Rmm1;U*o_vDKvWP(0<@!SiF^Lc6z2~$>+0dfhyoXu8@*%Md4Vv&s|i-}Y{s%C(UwkkeRhI)qhh(fnPT}+T8x{NhRMggAopMsoKUcbfKYJo`UgxG&D6q;KqC)Nfs#}8%-ll+l@NFGJ*W*cMeA1vob<WctV7D{t`T8V{`Ri^r<aF*jQ?HZiFB*0aX?{FiCnSg61M$rEl0pX@To_^>Dw(80?$<OM26SfX)jY=s(E>Ezc;RybHts<g@cX6oM0wg8`m`MPA0o7c6nI@X-KXj?u1<g)ZEjCAI867LN0r~6-i=J5hC8mx+-T0WQ$rFtSXpqU38%6@sdokXwQatfS{3oYPj0iL8d`@Jv)W={=fu{gxy=#zhLK1zpU|@%WKmIQ`_m|*qz*-Z$B9RY{WXk~j%zM;06lnZtXjH$V474iC?6(s-j5PeN*uoRAQr%Uo?E)a}Cf~@%L~QKZ0N;GifUa3vls7ojU(K4$zBw}>F6GDQ6ef0-zfk1u8)xtP_}qzKA;e~(VZ_<5ViLTN({7Q8#WzEB>*{V*dC@(l41QAjrnh64{H0MnPx9;VjI??8Z&E?HA0THF-x~=f;>}xOG=XNDBg;*@oj{IfMTcq7ND^Zyq?-?h6fT&=6Y7~rB0D1<lD%HNBY7=Nr7#^ZF5G4N)^w|JDWHu?{Jh?fjmA$Ktj-^PneFLeESyMZkeCd)r}^oUpEnMerNWgBig$;vibyzW8?*8MeE~P5V)$ALrd(|J&pu;=K?#IsTRYO-%c|Y2rqmSb*$xmWJfX^zqr<HZcs#x>9eKLyM?Z;9GWt5<awmPv?(EqFfCfG=r0nvW$V_Scya;)^f=){23Z?q|?fRF2Q?cpIg72O6r8gNuQ=n3d5M*Jgf$5jm&c<GgGG;*0T*%qv<3F34Cf?F6K`!~+ZHJq7j>}2`+WM?eR&?B&@td=|M=B?64El)s3-h+eSZy&IWW6y!CA50)EPCvnz^@mZ4|Y8<9{h6+*qKi(B9(WKbn>&*8&Yfu#K3QY$qUvl=8i5yWt*iz>4UzuYI|dcf0B&>v@Z{0<gk-*%d5z0_!rMcjRWmHqoL%L0evzfI**(kB#E$Fp(0P}MpI70#mEXSSH{mg75sV0`Z&O>qljCJXdmJ(RW8uy&{W8%Q%LeC9MlW=IwwiRxE8|Gyk%nIr+oz3KDlQppaUhFDi0zCDFDa?G%oo;?^^FF^JLDp+fwe6<Pce(DNptkCvY^D96<>*Rb1?D_MpYqcF~-iSyuKgC>!U_Ng(Mf&0Sg&9%6(U!M3B(r5S;%2~x$p3qqTWQ8D)CIR59Kg#HbA4<|hN#m7PgTiGnQPbnAPuM&-JTI|d`I)|Bc2qb(@soa0Hge68+c>aFB19v;+ToFLnm$VvLha)Iisg&JUDp(#NW!S-F@56G#yn}~(FbS5dxR9$Zbyqt@EA?mLB+C_LPp!30giOW(ZrRjn)7AP3@Az3~@#1|fqab8hk7$tOUoJ0AUP2dqn?T#}ZKD3(h}`|XLa*!8e;&~u_SbxeY5X{#7GH>ZR!P<Eh?=8#H=-ldBa-rDkgv~x9K^t}#}DKN8QWlcjxTY;669lfsB&`Nf`ZnTe_*k6`q7IuB9<WMuz8BI#$sx~$BYh=S3eXeUrHUMsUoq&8E$F~92_Vj-28I*=UxkPGS{QXOb$~vL0A@V;>~WAo;j|}myQ`YiGQ|8S4wGw`C_$)*ceTr=L#!zAMDa^f{pa{`BVLQcz3T1$5Tg-gVo%HZJ69dpR6&Sm7(Dl%vB<zi&N^Z(A16M8cl6LataDm;*BCM99iKM%adMMr2$7Fx299Xj2wne8b{;OT`o-iro;#ZlhYkV^L3%%add<EO){f6EeXuFSeLd%%^Q^`U7ncB5zktWM#uQPG4Sdpsz*<j;7jR15Zi)@d%V4q0zB^95L0(2V%U)4@<=;xjH6{fi4!D1lW^6825BYBkX704Z*1)Pq0c&21+9R9zz@%!(`c58<FXrL$7&V8)ZJwPHgJFqT;N&j!!gtn_05IX2e>B(uaIbKV=w5VQt&eRPw=)(40o$4MsjiD%0*-&HYd*X;d3?1#E<_l^hDWp3|KFA+t1yxb6SKl{*NLRcnT#kg+Ez8b`iv=);W}YQ<d|MJD9UjxX;JTjqz~ywBR}WDq+DvF9$*lerkw5_PJp8S8mNkw1CPS;u}}TakYe`qj~$=fVcNl+n+9eYOmig2qk;=?GW!kl3L*akW}yV-h-_4AZnK3!o#Y{(RA;f$vR|C&j}UHh3)9a!EC%c+S%qXll|8xl-m#D!FIyr%q~>+v4Dt)v(G;h=V_g13Nfl}s=Oa*+=Mz@bj6quO)_M-z=5Tp#Y&IPd^`SI+|#APb^ghf{RRmD6`#m4uJ*zK^rNRCy@&axV*e%G3r=#3XLGcx{-yP2?-yv&?uT;@c`5W!Eg}#cW%+S^Z~RR|G!E_Uk0|`pn!aR2J>m$zZF*(gGm$AbM3FdsXR>7oET&xt52Q}}NC1h-ebw%?c(u=0zRJJ{20Ug7gmn>P_K6i{a&|rX&91~;d4MC1W^7_e?Z}jWXkM2VloT^v<SfCTB3f(&x6AwS2rG-aWa}S6kJd7M_u+t$Oe+y#iU6^RzTL{Cjj-P{^PC5Ke$8m0*%L4~Pr!^7jR|Z&`aKt+cptab@m+r&a`+n9b4h?XM)&98R}dtuD;nYp_;r6?RCGl+3JKN6LcYZ(ch@VaVl?;leX*J&K`y!~+L*d|bQ5Zd{v_HLX94NcG)Mpt6@m~2s|;wvXED2e_a!$0rmJMNp&6D_(W{EOP4DQA4@f9N{DkBp=)%dd=7nS8v%+qdpqbQU+>BX|TjUn&&A>x6b2NK8=*TQjM%dYcIuX^n;J?lJYN;ghyB}S5hOECh<}l#3emRnb_jZgBpTB6m1kz7Ft#ma0WzRt9Z@$0c-D@!Qc-V+oS+J_vJ2dQdH3yht;FUb>e|iUPe@*2{Jv<RTU0{69niYY;N?la-*uekzZQGMq2Qt>(>H#fbpdq~malD#w(CKd~lEzV#9ZZ;cyvGZkS6mHS70Q9K2&-|aCxqjwQZC>z0~M`fppX1~IR?vvVEXxYP;xAKeK!ACA>HAZzriQc{+Cz{8PA6dyVq(Io1?lyj!yD2N3(G!@64i(yvD6<81fg<84%NsCG5JiVYs3%rq`SM^Q)-`WmTm&6Na5{sc+Ia9K#-X1+n^lBmw(NlAH)F&?5akT%Gra-cO&1l3c08jPYm|Q(kkGn4qbxt<dpJ+ExosYtanRF<yJD!4Y_bpsOpjpXnfWNPEJequ+O5%I6)|rqfaa8$1+X;pq(sUnhtnz~G0&(-C1mn7qsiaoi&26uc`7AEgl9a~lFll4Lz%g%;p-Fo8ZIgqC1C4xO!DJ=5g_N;^FJ{>QyIc0F&zK@<s^;s+t?jO4mDGDBSTUB+z?tW<^v(yA(!f^0oWs`n0Qc6A**X&}V8S+fp`$|;gaw#-@glAAv71ADl4O3Stp`6TF(1n<eECGZB+(IAsqal6eXJ$J3opb1sny%6!K+qwwAoeoeEoksgqbUYXbnhV75@uM>;n|cz_#l{0<2~g5C!tf^qt%y3IJmnlkjHL7mu<*M?gng1?JD{e1=t5Rk?Oi$tH5CkqVhf9GZTt*%dqM>C6+^5>mW7Xsn><mQX@?cMadI_q>|TVNOA^M|yb)2xO{t}c9v^_Z2v>sBOx#f61E1`iC$I;o6&7q<+kVbBQco!Bd|PJ3e%l4XA-I%61vhtF+i@kI1$A4X)IXrIbAzwkKCNHs{lrvj_l`nN`X3mRICrOLtSc<5lU}$tT!oWv_c)!lSVpg$Pc<!Us<vqQa%%bze?D0p%}Yn4nQq4e;I=v01At2t;-Z|g0qd)4wXQ66{DiPm23huMuG$RB&s*;zTVD)F5<jZ{C=&r8sJSH(Y`^`C=M$EzG=sc(!SVkDYXU4!1S&1%H9`POrl<qtkNf|(0Bc#Wti|qOt0G7=jBIV<0|~?wi)UDnQN=yHLDP|5&%>e7Bc+rw$&?i3PJ6FfPpJO?;q@T|I|FG0R0A2&wHrLz0BP&Gm%~wuC(!FMU8-<RGlQ{x$jG!&uY?FIz9kEV^YQ2SUB2#h-<WTUc)vgVchWICFw7=tYwuP+{I>d4)+=Z?YiVI%RFkUGoJQE4kf!yJS!IGu;d71P|GLK$8DcX;k8UvDDXCwsV=mwRMB<zu1d_4muB%eYt<O%W9Z(l3rBE)0k!Mocq)j69tm}5$bkYs2aGPdqHX8ZWTQbVC+`OB)1O-3^(^khUZms!sW3ijH$DW%N9qu>j*m;xO7{^IToq02llpEUYjjAM6C^OZ(o*F+!S#u}%h}@`sJvq2*uit8tzBb9b@M!M@Oa^0>QKeGB?m(5XGMVXFEED5k9HZ+wX7rKl&&+3nI(13IBrfH3Sd?MH;NWY{Y*Gj#{?`)65_gF0d0dZ7J=)s6bx#|FP&$J~IMxd%r;S%#>P8+SJHqhv)Viwtp|^A>HNA7c?yrtN#Za_hDi4hEXe2N;APxLAIyjJ7*IvpQ*v@fNZ3nusiyLEW<1rhQFI0^saQNJPwF9yxtp3|SSNmA5z^OQ#sz2AqKURMfJ{s4j+H~}%_gUqi+4?hm(oooRR6biiw@^~Te*RoP{@w`r$$$OecgJ<F`Ca7LWP@_!drSDdJwoR^zKia`#*$levGpj@+P&t|W5;*#+_%@<q(6Mz&c%rQ?-;xNa||aW1_qs^HEk}7)I5qA%{dtueBnaD*M_|@5lGWQ@ow*AVPF<BWZ~NDvZ%>A_ZDS7ev@LtHRckp>f=Uz^GqA1r0a577S+_TSw(0t%;G~Cb#zR#Lvjx0h`uZ%BA75RAd;CjzKfK@$lqRDk9mbC%FfEX8EOecT3eO_)C`FL04xlES)B<MWa0YN{k3}ElHZoT6{$->o!g@JRTf_H3RN~5vHHuS;`xe&fo*_BCaPUqkIl~Z+!fk*SRNCskcL8`=|ds6FQgZ{?s4C`^ic0t=yDsH{AY;s-o70BY88jhJ2!RKr9(Y;z4-6vWp*B5nRA0_^Fc%d8I;A8Az{RTamwz(MTZiZ9SWra0~DAZ5UHalcfS7i`?-u8A=Kj)|Ha*O1o78hGjsO+l=p4$QWxQif3#pAtcUI3(z%FR4yW$uB$Sbs{5t9fA~-*^CZ0W_(E%aC#?VMS2fb}56Ug0{k3*+0V1U|R9A9rRCZaHWIx@~#jL+^(emn0!&U*Ge2{9NGZtm}0_ce;lu{lD1%pN4-Ck{Kgk+{ir(II0V+?#~JzpaOs!x)5yT6E3nqILNq`_KD_4g-^tsybGOvFRCZ$A$2{y-qsAZ!a?05&1Fia1gtf9lDI>!HdnlHyDWb=-33`)(!m)n?=@Q%V01jU?SXO%^$GFE(&KqpN&wJSus7^CJfF2LdXr026tfa*80D}cdxnh2Y-)2N(Y8XWN?$C<1lfP_O7{xpFG3Z0O1@UBo8JlEd!xuWeX5tLT5;aa5&VIP|?7l59meBX-+n&sxn@fKqdu3L3k(w5Wq!6NX6VxC<<jZV0b`qq2X*Kb*CR81&e2nCdg!)&SttQ$CQ$kdawYQod{zUm<~oIgkk1P(Ai8G2{^${PXjw-u;CPiKpI|x!2{F#6dM8CJTZ_OjgD&;XaEN$GuglerU{ct!Lxt^L=ZBNfCiI7BobkGcT&Fh?&Wh0<CFaFrF-U<>|8QAK_0Y!&|8%4F8MW&{f@Db;cKoRlrX;Y=-x1yjcqS-ds4pEEqYH23=K@fg9j3e0yJco&c)`Ud?(vKIw|9GJ9c(a{)^mFZp7ln2V(|<WHYOji;~d~5yi1M&MOXOUE0Bz_}XceJM2-Am=^@o0jdTKtd0f^I;M+)nz$PDx5wI90@tQqGc$D@2;fpFP!2SwM?DHGE_g32$J)uJE>I!U$H&FB7atdy$x>02vXpBn9al9yst`ahEszC*>8g~nI;;*>u`ZTEx}c~&h@fYNqhbmV3v`JtjeTpwI1`sDSo#qm0tH2-6I3<v`4F*+LPwZjojFmhHElXBSS3De(tShe9LEmp)ltVUD-O?)e(c3{?T2VVmFB`yYQBqW5f;o3iUrlg0%n?_Z)vDYC1lS+UD}s@Mp&>E3wC0`6rHB3tWxh%^(s|qu-nVrWw>!QbCDT9qoJ`6R8%I#nPclb#{D-ve9pT+l#ChjT2(S0GTeHVjANMvHi0qEN*U4mW*pPDu%*LdnVKyU+~wY1n*nlLrE3Q_BSUt^uf+w5?NcjA^02aJ!)Y{LsdE(9+EUkMYjr6x74>xumGG?{nxQ|)WbBWup_j|$GD)b`p19wn$K&A)uB^Gxt&s?2=z7#m3Z+cqogK?0MU>KxX1ZLSr8Sdcag)1KWr;$G8;w6fJ9(CPgZG3HZ(KV(2L_cyb{Hf18XVQ$=SF%6J$UP6hEfIS9hf7KMn129JCJoxP6!AE5-XXk1cU>IZJ<CR0tXLB7`)dQx|i=Y=y>#v;Wu{w9$!n?E*xdM_FjD0WOUGV%Lvz>^ydvBZ09&GP{6=J`}h1FY;P@_n~N^ti;z3IZ1>`G8Q-_Z)*$qcvORx}y}j6+Y!3NdziS?)`$y;`I~e76Y}npAM+qNF=pV{N*$Fd5C44q^ViE2vLO;|+GUxP>d^W0?91<$nW@6ZeNjx!`-3A2=R^q_{LV{8TC8eATpc%pu3nUzo@#oMS-o3k|A8wpHHyJ%c861)ZkI#xS?7|oHRhgI|bHV$mK%hxkyi7F$To&iu{5_>Sqg8l!MMlPsU~7l$VtdTJcKHo5deNal@<3UxLO}~sl)9-vDOJr4j>_)F2?GTZi3Zys0tmYRLQ;S?_sw;4e{P!_l=bb=hoZr;kqF3Sl24WZ+eXx8cj^RTgv{<KWa_AFb}6FqUrMlm0%nLbk~^h2D=-&BAI8_*F)5#e{Njf(4ZuV};3Ij=poL?MY{;eU;qpffJP3ccnI{;H0=u&*HPKGHzMNJH-)yIAk?pI&DV(r`MOeCb-X6F|HeLf53`8&*pTVJQ?%Crj>AmQ$wb<X@PY{@ZM<&ksugeJ?ZiLxUfMoM#vytd#vuThLsnl*L8XAd6L@N=+hCT`_U7HzFYNC<Mcuwj=6#Aej1(^&SNJu!4PysR@IFJ~v##Es(LsY{(DorzF734!v4Grpn2|=2ag-90lcvOSgeS;`qP!OSj0E|Jj5w@bxhmzKtuSO)y=o9j9fifuxBAS^Y-lW+oruljSvm=njXd*g1-(~{X&OJesqINgCiFh>hVb}#kG{T|5(3m2tOv5vkH9Ve=^9zt|{`#Y{4eZuf%YBcz#}oNnvX?DFcTuwVVrvwPhZZ2}VIs|HqN;s>(4b%?i;-(>{_Y_#QDvlVX*4dXHG>D$ojU(}?olaxRTx>ysrrH#fTT~|Q_Buk+mo|gIu6C*IO(odZt*eH*Ab%1!URkK#LXakR*zF(UO5*VSE>|BdeBjl3GZboWiPH>3*u(&-gJ$%?5$8L7p<uJSkw$HM+hhs3TcRn-wIwuSnvdOyh2qtDjXA3S-tjQ0&==>Hv*x(?2gr%oJIGNGs!EBc0oHW9vY+_i38q!pnya9xk_lgfY}9M*dCIZN$%Snp||K9WTmFbG&^e1{%L+tVv;S5^UAYpS5@Dk<mvCn#{__i571gH6`bRJoyiLv(R$VA6y?^mF~%Law$`;z;QY*rAS1^>ES6`I)H%!0eY0VqS=HsNf+}xpn{6;Zm(6mFL>cE+|BRrfN85x^_trMZEK9WMuvS~I#!6%Jro%PjSAsgFyz<?K<BiAzjchtrTIJBbb{8TnRCoOyqcT1k`AphA*2dN-b=I`(bCF|9wk!2UXfl?>Gbf917THxxg}o+mU}QQL4iF9u=31Q9a2_~w;!F}tuT2NSXTIenA`!(*z&;}l87+kuT1&P1mn;9+AILKqbxiI?v#FcM&4{>(eff7Qg?W8?T9H++6D(Xl?o`)TJseNdLYgc>0!_*mU+6_y>Y{@5ikpHjEGYuTM);r*SrZf&_P1mrk&R@Z)omF4iGW%Jfhs<fXo6`jSGYp#0DNU+ROYO7Xm}^d*M@$JJlEy&xL9=mn%<Hw7QYrR(!1#a-ANU#dS9}iUC*0G%Ud?Tjy*jWp3z&lt^L@pwTF{MDQ+0?o1*{Fw?CCm>84PM-Pj26u#b<8*-;DIsL1kE)OA@;b$M7W9)~Tyw{VeGLlMRz63L86Ca7brF(*Vsb*rJV0b!hgVKBi>;n;*E;UIG0?_Gnw7M+{bFMZ9bBK3YTiO$^#!Xy$yZB4r8`n5|GvTHOR)VKBH2bMthWw`KNtNSRqZ|>T~754k`HJVDraeKp#?oG~iDhy$w{+gROyN`2L++uO~v73|LHacy&(W83_d-a!p_V%?37;RTp<_@r-tW>y}EfN3#0MG)HKmZ&Zl1T*ea6A~vqCkzbA5xY23IY)CgihbYajF&X1x#Qx*w|Lr0wE;z7JY~Bq~%<w9rob)bN(HM(1RbV0X4LILKwvuzboRx&DnpO>(<sgKf*9ZJ6iz1Cw-@n&ad~m%%Uzy$zFn{9(~Q@J^W}*_--qmey%7GiA&;8QzUwj@5<B2vS#as-b0(#Gg!_C;Lh?3hWG9+GDh7A4JKrS!2X@<TuV5J92L05gGJ2I79X1h{Oe$DWD^5n2oj-Eapm54aJ*x(B?!*qn6HNe?gc2G@$nMU1ZZgCQ=*Oea#i0Qwg{h}cG*b+3e8Y}5X5#Z?&PU_E*4YCMB|yCF$2|+7FM%WjH!EJM<$#4Sdt6>xnaaM6nU=2tm4(BOAJ?U55wJ(N$yflb9IgW(IGJrmSeE*MSvKUr~(mYxgOL^mbU5I@Bx$e-+@b$NP`)auyaqJNFOPg5A`K3UCzM_dOy1O0)HuXHQf-p*Ci@Ks4Cgy#)_9;m&`DbZgrg`$o}}x2}O{m0XNl;4XC`4pvwUJ(L$&%Xy^QhsVT-fVtP!n9~b9MsTQ4?v3vv39KelZe%hB4nB;<m1kY^Llj%DPE%=+h3|n=F?kjhy!9v)TbLuH}v@lnX6}K~DK1t%}f(g1UX=#B9t@#HMrh-BjZ{UKK8}TRBOT4v!JjYq;s9_7exMD)ZCtsjqs1*fb9bpU5%oMu~%CUjbgH$QA=*`CM*|FycQ~Y|Pe&oU3gDlZ_=Z6gg=QG;aOaH^`zoR1f`u@<RfAty+8rNs`@Y`<3#|NDm_R_IR>1!Y3gFzuZ!SRJ^%JisZfjDu#E2`+D!>YK$0aTIa^IJjv2><{OQ%0k={xsXV-w(55<{U!kbRR$~!;J7^YB}?Xql&dJqKj6jihesaSQ5<74bw5ksjT3BH-d{kqP;C-W0ekd!GrzHfY*5Y+WN%+Jh8Dq3=JfCVf+~kDY!egu#?2obg6@Sy*bMYV~D|15xyh{l?dj>jVAn&Yg~Y<umUF0u+4+<V$)N~Zj|i?k`nYTHF}f*n79o5!40#8#YUx*>Z+<D3z~y==sCFA31*i6$CcN3>DH<#7QsXCdSNilZ2%<c4mS$?(m2AQEbMG$t&7vZ_ga~h$B>p|8YFE6lPsc`tWq={D`PG+9dJv(QW-IUS=_Ij9YhShhwRraKC<*c518frvt*!S&yuuT@+r=pacEWxxT|9JKS*)VD6&@$Y`nY25iqia2dV&Y%__IjvB_;w&dW@D5X%hEd!;4^wUDBOg$yVdwn4yqpGee^8yvZc;dA$%neN=vd|?oy91j|sUIr^vD}%$F1pa~RBuJZR59Cv4^WBHX+t|Sf($87!_Azx|frS-79t9nw?9k=hQQJ%OHY?m%oVR|AU9G7F6=f_~Px-j&3QTYQ!qCK*r84yeh~4q6^`bQ4{$P?RH*Lk6AR1^OmID23t#iX9es`d8t6jI%&RL~dtcGu}_xOjjwbjIwO5@t(k?9mmcW}rzPE;Q7yX6!_*os3iSZbUQ&cLL$k12t~r2|&k1_2f$97lNJ8%xa7)aabyZ~%1V%QBf#Nsz5W?h@KlXxH5-$u@L-tb+nTR+Nz}`4a51@RL&rU?MstrzU?p>p(n*1<5d${@g4sqeQc?8=;+=mMl=Ti@kU2Byz0a`i?Syl8<@C?yZXx;8BJQ1^45?c7J1yc-tz_X$FVzZ-}Z4w2oIA9$(OgSo%<Fc69GCEQ`W*TzL#^DsR?1@ICwdNDchl5yU$v5VMlCE72jjBSNJ62_c%)mBBvI&lCsqncE~hjlxaOt1N?3zjtMgMlK%Y7%NXh@NdcjyOJ15!k>{mF{VselMw)jfBC@7-3h_a`X+SBAf}T75E5rli+><Va-I51^3LrMQGyU^ZXqkFqcg>K<`9aS+6pN5lM250pdH7N!yb<;)C)DZaETt1%|HUK<rkrUVCwvpKRw}T@eVm0n=Ic~vM?h?oFMQqee8fQ!e=NsKOF*}p!FxhxU1;nPJ4%lx*hQVLnu67XwAz!QCB&rsMM23z(3^yiK6OF-{hvY4C0a?NE|D22d(}t>X*0gAoDv-M-o$g7J;q^Q#R*8x6xv_FBJFJ@UwYV&XCrin0^}6oX1UJvRYP}-jI6BErndvUQgePmY^aXy1IyRxRr{HwJ!`y_2)6)NA^{!q#sn8IB2w+Ol%AeI3)J;;(NG;P#*pT6IeJ=;cI1dek_ypn<_>>65x|+3B~~C^_oIUC-V#-e*F2p;JyHbyAuqIDAco4czS^fq96lzKa_p!dAFj@R%!JbCzoG@^W8Nuj3P8gDJPZI@$&unWp52wX>o<kLE8lEl5#-h*vjO{OmxYKY@cRXQ*U}bze)$gms0`Qio?e3ncKnH@~&@Z-Z+2fyy1YHBQveznk6L=4vM=V7;17EZHIUg&U5x%@_h?!0!Mbsi$(g($D_?qt(pK|l%tJajD$5<!-YpEi5-D8)}da|rA=kO&&zgS*+B~fS)eJ>YRnf=v#Hg=PJXt`*w5e&=L2Dr8GLS=s3X|Jx(pw79>Hy|l-qG<ys83uw-6qF4O&KPJV4o}$;9EX#~T96Aml`~r^x~H)B7TY9lf`zByV{{;)qPZ2hO2|VS(~!3b5U_3)L5X;E+QwI66v<%TfRnuS=k}(dBaNp}%hOdEX~n$(aD3E+MoszfpMpsmc)qAfMmG-FaX)+lW`5+o6qb-k?HWeI^<p0LwRr`}~U<qJ#%U3)3_%QxH4*+bFNsusvoud}Y+f+3_D;ki#j5NbS?ax4~fd>)?YBwEf>78ushn#&6d!Ad+6cZ^|s4(Sm(2%D)p!Cj-?7i(Tq1=79H7T>M%KT^G0rsl3|snj7cYwW8TwkiTyK*t$e0lFDx&n1zWDqA)3U#=ST-0f<O3C*M<1J3h2>>{hn?DDvlvWY|<ZK7`@OLuH+}O-pKgg;3WU`Bs?q$Pr(Qs`I&=lI0@&@U0vVl2}c}(`<k_^xB^I{Ybc7B!*3-@ZYU-%JRH}W@bw_2O)xRy<lUTMSeTB4BB(I^H6>Q9%dgxuh~*nTDtpHY^XGO+eHxvJ%ONoBxR5QvaGVNLU()$@i|=Z34Wn)4Y+Eil~M{Z7?$biV=nIl#^!I}eFJ|ZpwjeW8Ur}hs&4JG=0ZYF8l?p7SGJ?b4OjLtw(;`5bhM<P$5*f)73cHoM|jxacpJ$MoH0o<7x_yBX(}MZ(!a1kaq0EOOagK!x^uVD76G}%Gd_Wb4lD^JBn#AdwKi6BL)?7IyxwwKj$kOqtJLJ6fhn){9kzeDKN84a5?dE?#;X~4f0J-WtuZ3^GJ6riDB)b&We^4FK?FFRuTPJZ-s+#QgFr_lwW*mD&827l69QI)sA{Nl3Fpoacjj3-X+6)YP(T4}HVl^<X_qy41O={d_}-8i4;M={6@(6fj$*X9?zqLO`Vhlwmc$Nsd2*iqvR495-I<!+bk}VB|KT3Ju%AX4`sS_1v4o(B!0te@WEoB|4ZIHO*eaDS7y9^VQ2fHuP2{%c7-D@wKj!+Ra|1@dT`+yGt>p=Ay{#*I>4#{sRt3R`>}^oPzQ~=>BpPj3|DIJ2VMdlBbS9CtEQh}^#>{W%0hG=hAU0ov;t!%-r|z;EK_s7f*<8G&@s>yqqQY<5lpLjSb`FQPTI{UxG@^)PbF8>2qX=<yBw?r<BH4r+NoG!P0x?ri3RRbD9$qcZeLETr&NQGnYTaJ0UHB-kJj$17evaV-&3!rZACK1&23=i6wO~{D>P!#|%wSorH)78-xj~$4wNqTd?IyvV(9&29MpVW3FwL@+Ps}xJQf4Y^?$qOK-Rbnu1*tVHqD+5$rOWL0!sKC?;`#9_n-6XDH3F!@sbyG?I&(WJi{}$tagKH&z~iHe7Xf1UczUFQ49V|@jM`5CBq8PUpcvhR!VR3Pg1**s^&^ycqH?tA1rY3l!zGz#=8$VV5HHPmjoki!l%i9v70}qd8u}uULE+cI(&zjr)H1IhnTHOT>5(;v`9?1pbi+((uRx<mD*?IR+sPJtRN!R@5r}2PX&YipLnJ_dsZb;0zRV{%CsbW->WET?!OZYRR-j{w`!HB1&3KFO&hTgl-^^%?4sjumza&`J^Y#*Wvj?kHr-HhV{T<ak7Y2^{FISv7yioe(z|JuiAGh!6d<@4mlsS}UMkf(Z2eO06aZiN?MxM~2NYYnIXbdU*HX?Ph@ge_rXb3E@N+@^2ER9L1gK>rRh*N_}y!ByZJErU+%t09{7>Ugb7_I+y5W?hg8#}>sqBp&IjEiYHqE_N1Xd7y4V@Kcxr}>$$Na>|Y%zlI!U6%@?%001YkD2SkkwG2?I>5Z;1h3pM^#P0R1UNG9V7`<DFj%>aOX1<tfrt>?+dG*r5IZBkCEB2lAsH=SbB8D+M7}?R&ABo`+$ghcQjHpY@mC=(=b&1$Ia0*-m9on{bVQEqNwDHS+YsmL{bnr;pcHHYm?A&ny;Ie27KC&Hzl1El0;_P*b;dTMOqdZ;S$GwSi{_8&2m_zXsRhW-D?#zCfp+opuk#;e?d%9}_~Ck<pB`Od`L9?_Uid;P%q65NI&HK`RObk8oJwEVF#H@8*A_E_%8RC=jG97l#lSw1Yn9JG^(aRp?%dU&X>f_+qDt$8XcPFxD=U~mV93-(-B+b_h<CeO6TN9RzIQ>lqCOPxrOExqq6a&bu&g1<iYXz`mt^&!1)!NSJ=^$5{5pIJ>Le)g3i%ws5b)ytBq{r{c)<585ip+iIX@Ov|AB)`kD_7^j8RQkK9mbDuz;xQ#hZM7*x8Svnwyb~sb^`Os`prBaf)ebp=iYpMBKIN+(_L!_u;bg$HAW>-oaHGh-DQ!1dT4Lkz;=oh{GFb3BfsoVB7gAGmD4utX7AhUDe%Wmqdc4Do{kLg~Q#_2^ca|o9)ed!>WyTP!w%tDO#?Hy4l)*UIO!w03P2#SLdh$mSj@8%2m!ELjX)8?#na}?_Y=;kXF0AR?R}P`#Xz5MDAr{;Ibfz0b!RgBo%Qrk}q>3J8|8=_fCHm5V!S%Q~B3ON^cWsV+u{`@I!b=hq*=Ksbg|@-P}8B=+qlS#jpa3)*le64<W@<$&Tb<qtjY*TjroyVf7z({eIRVx)UyDU*b@mx&Klr2HYN2JR$v_qq!~wNJm8wVXoG@53+<W!P)T_0#+$7qx$gR^Ld>&OUsv5crO)=s&J=3Gs?YNCQGFK#ypfY{dqQtcZOYaAQ{X-`;J{cSq5-ydK73m!mYV%A4kGoKb*;x`CVG=dP{HVge1<IwZ$WalTD&+Q-#Dv$c-<P{b892!|>~a)80^{4zD2gNki;2ECwUvc;IC-MhE&qZ^osUi93q#gpw?H2-egrnZFK7PiH`w!yk@gK==ksUjlR|%?LZ?wM&Vx<=(@@p>n8nL40U5c0oAfeg?dZN@rBuY=!L_Z{XjP5mg>-AjGUwQ1uL&-kyE|;hG6*|IuG)LsY(6^EUHKhcA{;+^<wCvLf{XIte!!M0qfhE9&}d5hDTOHVBj(ec=Lt0udSwVR{ieuf*Yqlr2V60Q>a6TcM#%29N`VHDP8?6zmEu9=QMJyHLoe!nQKLkw??6>YAbU4~R3`kW9ZR(x<jF-|XpA`zPV{8M5eEmRODy><ob*Frn!tjc1S|DQXP_;kEB0!Ek%El#7tBwcZ8EMo?dk^_d_@ij9u0(H)E830Ey7B^YxHBKba(Qyj{M<=rvc-=rdl&BWH77~HQso;BCusFPI0l%Vb4t5F%1S#n25e>9b104%$!xnbG+O}`d+R^3wM-LghMa9(TooML;bnE>qd3gn0xHRG1hD!ZPbl;JHe?*~m@Axi*EvwGBr+QUq%gu{>-OlTsiOGYuK-%ixM5Ig$-dLIFh#)QpgDL<G9UuIz~Vq@agr`Y<O+C-Rx_b==nu8K6O;b_3!$;MZU*D{6xrj7ee<!By<fgEf+Ix)&iook3}#W&lc;0QJpM+3v&s%SeNFieUSTL6gUyt^1EhR&n7nDcae7*x%xE`a#i>A&}9s6lrjGCe@KN^jkAfQ_M~F$W`qv8Qu%P~a5fh*AS(MhY`uE4pHrtPLg2Cm797NtfJ`wh&l8LkK+UJ$`AtnLTka#!TwS=MMUj(zsoF<Z#sD?ad}k&86Fdl()68^!;aO%u<*J;6%QkR#sfrH<3bDZ0H0g6xb8A$;H(K=eQ{H2B7^9M;aZz=i$7fM*TDi?xOqXsb^JK`CqH?qY8bj<Qc%(>IHSksXEHJeK06;b^Z@6IYrfZoskT-Qu!1oQ4|*}J8a^Ol!oA~M+;B%_+`cI9K!eekAt27c>u8Xe%GR#K%(f^WGzt(fPKIPM)4li>)d=&{^Z*dX9@z0m<7bl1elK%>P<&$uo;?*t%b4jruh64R4y?%SUjV(H%jK6zW0dX!Y~5hr>F*6_`w^I;Dqa!PjM`j{}Z+GLRRx;yCbzcVo$WwL4V(bGbPqzDaj8>PDLbvu|Rc^FtoJv2XH_E^ygSGYgdZD9(4cNDURmT-JH_-(;o@i;Yy7CGFXvidq3y8m<?g4270XsOav+1vcn9$O0;rmDWO;w1xxr>7NHM3V$<R|T;P1WU^?`#2|Y}6rvl`Jb&N%cl1muT@!(O_LUB(Kh|xg9VBw|7iBus+g4n>WnhO%Gp$e9|qH3ScCE=LR)fvUf^gE7jsT<9L_8|?DKJ0<qnZ&l`$+c4tN&t72WcWZfK%eoBw4?J<1uM9f-r&Z&QJnVP_FDsQvXJ4-bSz;u6_fc~z{11HP30%uK8n{+k+AgQVM<MjtpCrGyAv9Oz9Q`M6C$9*$Qd}G>%SjWnDeJ!r$90@BLRgJeYfMm?!6l>Xj|ek=Nr^po>OC3PUe3G(<qMdi!oeOybYjWd3yZXPU^I-c9v+ak`z8m(2*!i0Ut7?&Uue#7124@djH)vRmE(dBvWYgvGqo*5y1=3&Q_r~ICZ7A>z-oH3ZdbsStQ_Kj3=zxp*UfmrW?GjYX_?hq=iwaXH+-+Y6b4-JsdZ*GjJ-vh-YH<2rVp!@efS^+5Y<)9;;P^gz{Ah|1k4=2p9~Bq8uf?5=WXMIMJoHjnK~bmE_8U_4^e*0LJ;m<bB<W@o{6X#ZryTm7b{9Yql*^t6Ou9v6P`DD(4ZUgdlH!37P!%#X6}yS;Ztv&>FL#xG+LxSa5+N;`y~hv8$Y&AJ1I{ZRV%kL@?wO|1|9ia$c)M7@TTIi}nq7;^^>Z<KNcEle`a6OuB%R;)EhS5%*XOiFQ|iq+k-01O<t7{gh*_44R%C*2`0K>1P5~!7#B3z&tIm_04ebRTbLP7IJ*FofRcvX#-Goz(0e4e__@KZ(gEB=ix2#*e&<Ul35^hXVqmKg`w1+CsdUX1TAyAXP3GB4@>r<>f<cdD8C<fyoWLNG_5}}EwQ#i{~9H4$(~&~kCM(x9e2L&3N*T|&I@xM%D_VO+9O3%I@mx@Y1qx5Y9!v#11U0!n%=gkxlB!uuwP(BwdeG$XrH(8@8HYkqf*Ae*)pSo4_#41a8%cdGYbeCYe+dDyny8W4AS)=rZ~=?qo$A=kXqw-Q_Hayd;=Ao0Dky--=NL;0{x%!RSQZpgN9(CjE9PaV_e7tLR8AkNmMi9%QWyVBqi88!n9t^2^Cx4HwUE67ip0q^z#H_yyC+=igZxerNgQL^X_Bgd4Ci~WQ&+FfEXYmeS-}pox2h09qT7m7p@kID7nghFG)Qm>8t?YXi@CmBx^4LfciCdT!ttkDfvv8Jh{@Fpj!#+70YlI>kB#@IkrxzVYVcLifY<4KkDjI9Cl+CI-~=NP(ly!r<Cg&9Wv%@Dsuc~kxRbKT+1gAqCw=FDm(XOI2x51u5e0hfh92K2g9Yjau4kC>^x8(V$mr?JX?MvJ+jm3Zzinuh3yR{T|&KGlomFOZq7k6kqpe=B9L{;aa~kEJJd$29ET%XvQ;l_%Pmb{E<shVY$!`koX(Vz3CX2vW>xowGWKBunK!}z32C)ipg}G;tFYybnXIgWsC%c0;Ao%-{PUNcfPBiCuFX+4TlE1xhYJo1Q?CnT;3Wn}dM3-hqb$mguoN3NiVq4^<W}x5IdAM&m8xO8_D<Lk=N1ZQNxR4(yr*7h7{TxLJa47Ru1oijQ@{O5Voo(>OME@-?1@7Mpab-!qr&t@1;LOa=^!V3hn2|A!D60AHBwGfLOD87!H?i@AHhA)ilq+OBT$UYjq%*QLq&{?z^!3SRm>wysQ?gMQi25N@xU0w@`d#_n2XpWX-%{k%J=31LLU%$^Fe<x9{lrzVh$fGvj&E>Az15t6jj!rhrE3vd+xMFTbY_==P?o^4xm31%YI_JQN*9hyqyTXg@-dT$nuCh-QOXnSSV8s`S9LVe!sFU6S9Q`B3wBHEyp{iX~avqBg6mMBEO+84@D_6|Lb8f91b!xz7`IT=AG7n?||T0{GHgRIk%P=WumQ`>l6nz9?OJFRAq#<WWdkG$ozv$Qk~n`LBW45Tv6cMZKDeLTT!A=vUNR}Or<$(gfZg3b&s%`%i;=A_d?@nNMH&%i$N69iwcq3nPdI8pfqH{%kD|Bav)sx7Ntf`pgajVBQb~`F~RC=UL`Oz)88P0PMA*H5LL-&`}u6l+`hLpvc=G=8abymH3q;=*<3B{sEO?{16mcBw|4BT*buTYt0!<T=HEKZhn+v*eh4_Abv~0sPtB5A%%Ot9L4efu8l4hX;@~sH`oK>?|4KE<$94<jaNO@77pek*_)OBUMjoHJGeg*UJ$_t2(@b2zZ=B@oc-toJv(>Ddb?H4Xqa0u_!CjiY*SsmdcEpK&&v|VBc7ue3L~$5mASPR9a*ye_EZzKJqaR3mKrpg}hr;!=cqUZXCvlc7{l5UqM<Y~6$e0;2P1dS(WT>rt|K-%4)_H-zF`X=nf_V6EyyAB7)dhaLd;2v2`%u6Bn{6Qn<`tutRW{z@XV!-y@O-sh4vY;?p^MveTc{HjS`T;#FEC_osEx^k0bhA#Dk)L9@EazoeU8GF+Xvq5Qj10Ag~&2)Eq-(+6rh6uFF5z%W353S8XyQ~j!d`1_P!D?kp&-34^v`V)EH<l$9+T;z_tHVzrL3GTzRBXq{^`*k>7Ll^T}qg@@-krE9A(-#m;-;RC5!txzK=o;)t~K(=3^K<e~wg*#%(SW<ma$OnJ4GF8GqDV)JbIx1QbL#x88x$30eYn?)}YdhcIVd#V<qqbI_EBn$K5NVi&;VoI<wgfdnsms5U0bP)5meAD|euZEC4vKf54Np^+WCds*=HeCTXp!DJ5-B2hrMM%BCFP!At$B<^|w+==tf8RMXWoI8f;1*Q5rdl!)Ehc)k|4kxarFh-H=Ofm2mK|z@`S@LrU&n2_BHB0o3SDoMK|W(GHi*IkuIq-Ud1m^3-4PweHuT;@7*$4=V3`wtPk3wPwI!4*ORJcsHjZ&|4~){7-5F8&Vi7x|bJ`htLr87%){AU5KJQDat4X#edoF$Qkr&)i6=4T?SmSk`WHMQP9x;$bWPQN+4D0tUdi9I)VdUQ#HO8z-I3L{R+uUds#yl-P8F^P<hcNzr9Y%Ak_)XZ{YkxP$#3ufzKO4Pqy3){NqS>cmh<S}ytEe!tPzvpzu&v=H!_jB8o%ggZAlazsJNi1OC2>TNiA-_Vgg8AxFH=U;F}o>pCS_kVSQJ$Mpa1)rK=d(>_3@dYKsj!*B|Ca3yL$L()RrEH{vf;TEblRS32=u9tOE~s`7vk+MhmGGB!YjCc<vJ`AG%B##(hFl{;%;pteojiz6r;2gTxNJOjMgebm?9MsfeCh9xYt4A__tjHk6@{53*EC-mPyh@dWm<EiEiuZsF_3@S!#S8Wc=HwlHo70aH+$4u|4&hv~ZenL78ZuO~<MP!(WYX~>W6IEbu~NRhtNrJy?*i9y+n%l1qFk}*<fpz3a)VcjZ#GHXF9o5&gLwmDrIVM|LWWL)E!T9OJe3OZ#xEed<LGdT1D@CRFLE~JSrY*5>GjK3&*Sr5B53mhn3U~nMD+7dE&_X)EjBxx_$Tu5El;H~E;x}hl2R^e5ndU94q03Jb$Nk_?y&g(|q4`#W|D)|lPbWF~Lqu)i{;ObZwjxJC>plf|3sd~@waOA38gA?U<I*vyIry(xWI=Xg29EiAVC$~8QhZ`>d2^nlcQOiX^h&dZ;t-@j@Ua2)O{DQ-ydpG*5L@xq?os-xQgZ?3@Lo9&Hbitkz-N7DkY{^<)fi*20CWeFp;IU>zVx&WVe3SZE<2s$CJ!-7F8|<hc)L3H0R>uLW#o!7CRa)L_{SQ*&HA;jA(Av7^S7`C@oAK}4cpyhXg7Bbz9vOo^TFii?uJiBhYz8dSxKY>e0xI5{rDV{sE5`H!g!?VG-^=imfeV+1lp88P(4Sp&zu0*(@3J;>R74_UHK0U`)l2CG1s!_Syd9>6q~r8VIWr4V3%DzIu9`~=zJRj;C%bDyvh*=$kU*81LU07QGHp%}nk=08V9{sP;y*e^XW3nNd-NOQ^w`K*wnAkG5BV%8TqYyp$Ew4_WR<iFQlPC-gVZ7J<Iu6<>Xbh*qE+A8i0)~+M=uaZd=l&FT&N&CVm|To(6pM4gJbVgiXWQ;(LX>PHT^Fk9|e@*#{fH9iMEhqFslTpxHFBkUzk%T$xU>KPlZm2U?!=%)2JK+2k&MBvr$fiZX%GuU~(_qC_pv~wEbY_p`ie@gIr<W7is;R0b1#!bIlFBMpx3QPUT;ehwCyD>~3nY{C@kc&eCZM4G+#o={en#c-wV|Y23{;1HpWHGWhQ~o3<=PF!w6jgD{B$z_dvU#3i18V|B})g8v#RQ&5w{Jv<iHRD=Nu$P99$7Ux2KVl)hKWgo+;%!1@EFve8OcP;7KzXS?d6eI{)nbfbyp;Ho0kH?KF=6FH=BLMndn2|mqD(BCJ$orOnep>3DjUWJwf{10I)OB&zY1Ca2Y>r!kgk4<i#g8AM`1v*_+J8Y<$^d<VMK$u4I{P&fNU;Uu=VSfpo>$*>sAJkt^nnnS8liDj5jAOsvUFnn|3Sa{S54A5hTfN2YHvm=_l6?SkDAW&&njU2L-5*Q3n0qZDto{lVv@q~;c6bxDXSVF-5}j%wy@7WE>BZYQ+j?<7K%bD8x5<$jBBS{&V{(wyN9K205VzZX?{bHyUAv($QVWAa^`l=3|8T%?=TV-fp_rA7ezV)^q*Ni?1`h_0&@Z0Uack?V|?w?U%f9zqF1tcG2&LDjHAlv(jS4`xnx7%ZDqV}I8>n0cwNg&obSoPid6i)4J20?BeOuG;vR-T2a`~<CpxWRaydBUu0|u2g&VkLD!I5EqL&9_9>q03lm}+&2ewA27w{41XSTxg4a9$c_mYwr`4rR0Wv9g|EWpA9&>V=-yW=nX+6V4E+_YL2dSpr!O&+x^(Bewu>KY|m1Jmh^kA9NxS9izR04`>fKr8!96Q~iWw$(!gka2e622W(FhRXL@F_d)WpK2N@q{FjGB_h3{64SMI0I=3*94aag{oY2>K%R1)CzrkQoI1s;rLh>2-GStxl}o9xKco{6_kS8VtJ{Eoy`*l>2#;qLHkff>X{EOUUCfZ#o9cCvw}?SPOJOmoBIxqhJQEQJx_=Cpl9_({l?`UFdbUlEl<6rQfI11+j}i<PlFNM{-uTm08v*)3v>*<`xY$BM4Ckjnx<VL*h;!c%Jr4EIuyeNj(<6n_=w+J_{W2vs&t#6vSfbzT`s$;iiavSSwE!I0T}A5`(dL582=+u+7MXslCeeN#5j^&tpnxr$`U6fS8PpZ@*v%uwM4XNeAIAH(oO4>*xO<<wZ_894Iv<?bMJGf~%EghoKB3ocMq@ECu>?`Lu?N)c(m=#)!50dHO8m4V6pic8IKAO)JW3P&fKhP&6903)v{rW=0z$KAaeO4++~RQL^B7ndEDzCSwQ)hTNh*@B|F@d;wQ#_on~Y2b`f{zFn9lzV8q6D%5Gm5NT*+_aLm?-48Eh_{gyk*?K__~LfkBU04#iOXvEKdkL9J)w9ij}UjpP&MvO=aqFt{NCT1GDtVEPz<({~fN<?NxqqHCitP)vEf(6xM@m3Wd%!Y2}vdD~S!*bkz1Qpla~(8Y$Hkur~q)lek>qaUE*ii{5HwmYcI=9p2zdVRY?qrDbYM-(1~x)BSb(=YX-!#2n^(BT)!?v)d#i;nOP>Kg`ur6OBxSV*u20BT&NJ{3u1<Wt`aq0+5~=g3w_1u8rCegRdOPnkU*KSmFMh+{83gD)60i0O&qdjY=JPfvXYR^SCf?|a)doUtxBrz<~iU%Y7_KHaDMNAz)se29A<-cuUa!l5s(316Eb9E}!z<D!qT%O5UnK!19c87<y{V;8JdVDLy-YkI#d+avKFcb5E^i7kZ3mQhdNkm2uwAz+h;pa{}taJE0M5N&5LV2+9TfVTwVYR#)kb`fD*L{6Q-j9UF4Srrc7N$G@x{^77p>G>y88%j`IP`+w@sM|>GFQsn2LS*DELqBaP?WV1H1B?{o+(6pWmhYwLi!(C1vpQL^_H2SF!i#voUmpgR*rnXZb-d)k2m<U><gJFQ(Fm`Hd9hlj`0DMO({q@$UsHJ-)B@t?WO|<HbY8#AvaIe4O}u7?yMNWMqBhJPJvxLSs1dS^uaCiT>j$76D}{hU_R>Tlp^=M^`M)=7dV4iMlL4J~0J0L*2QM}n36f7fGDcpn{P)prO}#jfGnT5i`Lu!}!i#v(Cte38lC^uAR2_kPQGdK_0!pCYx)v>xE!*pyAwv71)mQsRa^vI*Uemsna7HrH0nCzvdrC#rL%#mVEIV6z1B+u3R5N@FyXb($<NHMiTf3SB#2fXRU7<(^irgqfsAA-V6V<0+kh-#^N1r58kL*r$Wn9D#S|v`Oo~f0Ea*sL(|IvdhmpP7b$IHYqN)AU~!{6Lk7_Fb#i`zZQoJusJ$f%zB&u?C9$jOgr3ZqNSRwOPZ<%b)IIC*7n7AvvYQFYC-fP1P3)HKDU@j;OZ4>u7XS)NqOZ%WjSL*pDaqE(W^W`1uxv)`kgMg^@|{PX=W3cl{Wf0SdZ8W;9n-s9--^;HQcL0nwS4%J&|^f)R9b8kzFYUqXQj0Aq>{O#i)7C4k+OO|1r04fhblkA9zrMCt4*2wNbdQ7awY!@a7OWh95&z@_gG|n{2t$V?d{#Tk*Vlwsh{R63zubvV6@+6h0rJ-3F=b-uK^liwFyg=TURr1vMs+OU|+S8aV>K9RVDZ!A@i}xrka`6KG6Og?Y(s%(rI8XSmnIiA#{U~3(?lb<Kd{seh;z0gG-+#@lgVtsNP;dT*SIzN1dA>)9c{LdX7l)MiBWiP&wo}!BVzX&zw*`SQdpR-2nYa^s;ZhsVl*LQJ0$%omyHwGYm18Zsg&N~&*xG}m0NxAXcq|>S4gS{xzdv*7VJFfE3TxHuz{j+nYPkv8^T}XRpTv>l=Jue9$T7toV+CPy??k{$WGK?{lom+hKTxQ4%CN^cZTb-?jQN@ZsOZc`G7mn<ma|9DneUT-Nq*J%l9+x2lQiTow~$dSiybjSqY9Q}ReI<=TM1E<+z(WqG<7oISRpYExgn<Mu9=f_5_QGkaai<af3cZJz1tzdgN3wrQ#HaYpxgIikmwhaLRr<e((Wn8-U3=DgOmmiyU*H|k5ax!+$P}}YDPi5OX<#06g3!}c*G7^!X>y037<eBCClm*5tr|lPJ4|0qy}|!DH1<*%TXaQ54>KvGUMXG9Yq8TJ$^Z6#JX@hSc&Nk|1ip8qfFAPtkYC$6kcMcFTgyeKmA*+KLFR|fA^de`*o}oMA5skqihsh_4U*WMwUCQN)Ix5F>;;1$@x>gbvAW|pX(h)P0do435nu!&7!KXJ*5<Vr@~FnsPif<b|KYGBT>uO5wCA0^&{xsMuero&Uh=G*oMga(c*hY8Jlf1U`_wsJR<7ru*_I5qvp$Th|;TFuVHlFm6N$E3+QK*@qZ-R>d!H7HF6gHwPn{jd^$=GtqO_iMCNG4_iJkY6q|>Y0}OInn0UY54k=EHJQh5gzW-M?G(fzJ_Q|#(0MQ=<DaO*!mAj{@JRgXClosU8r`7Yq+kgYH2xf$gYt!sTJ4^g^A%)O9^4BL`l2K3qfZ){2Dp4R$FFJbK@*bgTcCM_(T52y66|)j5-GKv(jn<rYLbim<fD=eTm#IVS`UGWYTMUn6aGHD6KVz(+(gd&G?_9v#elYmKR)5f~@WyuVmkPIF6p$bc&$cxf<otFyJ1l`IGK{Eg#4n5wFBSItkop_LbaRx4EO)E7?3G^ScSysxF~{)2$Ayw{{V&sMZ#Gii+;84md~~FKp_>Et8Q%;FXsABd5IeDVXlQ^-hZl`Nm^(^oB+%~dTKL6E63^3Y)5eq0hIR~{d{c(DW9bCD!a0NIJ#Y4s9N<f~wVS;W2val^I2*6lGXS|vV)QrD5+OI{OREtqh3dbOL9l&teWdqP;V}wHK7u_$v`_^LXYwp}Y^EFeCL}(3F|sc{F{0o1TU{nA0`yf3oK;E}18hd2B8E+L?ATjypt>C`a<G$EZ?|!spif#t_`=w0wH`bbl=a2$yzcmw=_nK<-Q%alb5BUA<9T4j56lS5@l%KY0ASD;jWzEW$-?^(>-B-HE`yi0_3Kf)g)9A>qnfSofFja>PEBng*%dCsBg0W>)K=LOiF6`aR+)P#2xRem0a>FAl!wqW{*5kplWt&}kTUzi6dR@4Mdc^avh>3K7vDrkT>qsbJ$jX=SnNwt!=LGfT^8Q0RWK-}K043QQWyH@@eKO#QH9L~hj0i&t!6s3idJ{6OR^#@hJQ2^bYi9KtzIA`POP96wW;la1zxstgino`^&Sj9@VQ$c<o`M}Tz`xn3v?X<s^WaOhvtQ-Sz|Do2V7pbW~;Ze6Uf!x6(DEh7m=KPA8tyL3cZeX(MD)Vd*W<Y?1g%%Uf;Bav;KbHs(I^utHJep$MM_soq)8jTQ7UTZ^gt7E&*+NWrJ;&6y$@^=xcoUn9m+)w*K)}@yB5!M!`B9@JFUuPjfGwcQsE@J%C)Lc~+RCGETqg<!`$l9yUxRbS+vA1QPImIokH(xR3JeCZQBD2RL{HoMHJGsbxo9$sIx5q7VxKliO|rmY@(C=>R)#0!M(?2pTY{GWyt@ieIh>#=Sa25QA?bh|KCrzx0l<Lw`H%!bp17p3@l$B76COF#_#+C;AVzh?qA6^|jqQ5_2>*=wVmy9nF!D*6s2j>_KD=TnGhS@JP>m4H2MKdP)AnH{L`y5%|~d?|zh|;k`UySI&(dSp8C@xCmpj`UT((M2c}*A$`s-rf_WS<v$pP4u<STVFO>7Ra{T3M-G?4+faCgw2(t@4=nCXLE3CI^q3!wNgPV<PXdT<MIVubo_FRlvQb!&Sa&50j@~Gye+Nnha&7yy7bY>l(Wb%nkvg0vY!R^i)Ge{H7&tN^q$`c1Ym&)nsFZ(mH++!PI|T&a7;>y|Pl>RqRa~c4n3>Q6?BBC_V+&~?ZyGEO=IZ-kv(`0TQgDz}ZU&7I@9hTo>5#BZ>HFGu(_lmTsyBe&MJ0RPIMe>n=cCV}ppw{J(h-oUmLTj&zjM5Vk)S}>EYfFN%UHE0fada{pd5~kB7L34L?0=AttR!dtD%n)<!+HsD)gZ>823zzu!J1+ZMk6f)bTU*5`mT}N64Uz#>86n`w$9V16Kj;k6~Y!C@{JE;k1i=8eybtXIh}M^K&kQ=6CrwpK7erijW-7i-8gXLj;X1s*Ny*C@E)PcPjW`reHZp(21A@Zxgs+Cbr%mKAzV1j&H?{PZwfqH(}0X2+k`GjEE`+o=ZD{;em~}AG1wJiQluH%WM1QRS;?6iwRlXFpohGWJp8o#NbE7S#b5r5Inhyym#nIp1Dit?H3Gd>(=7w$Xg2Cwrx^w6pA>D5a`VqmI!zGPB(h*6*HiTu_PW>f^HyybY#dBu&9`~Jq~VZZ3NsM!^9+E5cu!V-&QO03l7kmRWX@fouLeEutxcdoF}6XWo<Bagk<6ulW^#I$#%;(+0iMXw~N!sUN@M@T~=)@VrKSF_AK~B7%g}K<2&r6C?9o3X}fZ-$r2n~G*2FzRk%x$8(ZcXUv&6Xs1MxMvKB+d7yVAYS5_w+V#uL@IjKj-=x<A%_RQQWr6%UhNW-KV?2QMHj{rWYgeyQ?2ccd{FYtuRgKYA$+VZ?I7?D`&7guG|h=9$~gN~v8HX~D((+=&(iD7AvlBF5N?DUur-SAsEEtE^A{B4}|eoTEa3|nARvy_ah^N0G8_#m+)Asg-IcH4YXa7f7M)xOaoAu0>mSf+X35b8L|%2&gs6Gjo3@kQ(KxuzZrAC&=9Uh<Z_2CAorUTg~ASbZxwL&k_cbU2YO7A*BP@|qbKuTLWA5nx5&kV02|IIsJ`y~atkDY4LeOsk%FCu)c)Vpl?d6n}!RE0PFp#nRsL7U!1OL-PsQc>x6mW67jPZRKvUMp#jVVKaipcBHzEC}*YrT2mnXRe84zDu{~!A3d=O8Gi|nOvNkp=G(9-kG<$AI2fWXwgTobZ^zbU-#U%dM)X_`W)M}mj~YZrTUVlr?Y@c_1r4&Wn@u|$o=Sf$919V&Sk`Bp-_*EqGqfQa5s$Vkz$b!fGU!s1=B&w;6vf~~BcK-xB+MT{FUFUN6L6d`H{uLbF9a}LXPV9j6-dJ(nd|<M3|WVW2<CWGteZjG+Ei0`H5&Vn-cgAuMgY3VSZ#pzt3OGGXmX<rCm<@-GZhnu64qw|`XOV0+f#7ZFj#m+t|9GFyC{Tk<B~E2P(E`EY>F3vumzVG6A+}A4Wj;L9#{hwCe}BJ@!a)hwm{l!3>-O}r5BKGw!%~z99zz-o1zI6Fb>)IEaaFNDlo4a*0O&0%9e8gXkdCnL<~QIvN$@*^7<B;Vcld<60JbiM_8&#Y1pS1N`MrSY>4rtMV|u)VY+5$Kg92kg%IRG-6!O*LWwDd&U=n`VykZTmYvE_(J2)tkBMm^gssQ3C?el6Ejbr_S#;1i$V=-{sDeb#WH9mT3V3fBM-UuPZV5MwCL(qAnVO;*%IK{s3f@sTd2RPZyjIoSN^d(z?MIdOSU@FqLiUlD#I8JYM@t>rM9<}V&GL*RPeFieP&vR{0Qf*K=?Jl(QNYgoSYEmdW=CFRfBV-OT!2{cS?e+{XUqu_!d0e#iJ0=V^zRH;oppZl0)vpovy@difuXd2yw2Lo(O7e49AcUFRSFUXK5t_o$e04Uua?b8mHP3-jxdP*HryD>@kUWH5lyUJ;eIIi%t7KSbEF*dOdCjs*?gFAgkT2c6n~?Vs?W*Z+RTjBdx}D$<3_;HDbl<^2Sm?t-mLHz1!SNd3tnu3KVz;NFi}*)^nQmG4mOytcld^kuY*rTS!Kb0Kf&67(g3<dEBoVQ0uZs_3IRRt+zR%VODQ_D*O!?nGMl-wr0|OBMsf#9Nw7U(>0m)xZN?9`9T|<A37{)fYJ)oqFsS!Wu7YWy!e&xqbB3liHL*w^TcA?PQTuWr3-pIn)Ki`F%t><zB3ekyN>=XX*ph_Ezjdzh|HmfkAwqKbfD7x~Y4>4IhBHpbHagh*2?{3jQ?BUDA&%WmOm6@4A`CBlr)Va~U#809g5A0xn~eH;GM%aNrbN*vk)$U4V!!!47%C|3k%WF+tT(O|P;vHX8!_elrzsquFw9J6($r14i4FmB*mN5Y5c&EJZLy*HB2p~hm~-P3MxMC}>>4!uB?@X06_M$tUM(4{7VzXo4~r|COZgEMXW~%dG9YY$J`b}6yY3EV?ZpUhAQfeWfV75b`;XYM>#g3clkw+1d2cO|x}Q4cM(2J;Q;1I)u-(6?$U}SF21e3kD4A9(=}htkdrKix-c}jWWHQnSpjR7w;8xok)>iF6VuZLcs{#j4KL`nEk{&TA4ix;JpEgGC4*j5ezjXTN6r;_cKCsa*J^-H{-~jtfc`wUY(m(1oQu9~<h_}J7t2-4WG6gD$gFCt{@Czd3^zrZYD&&w6E=DHC1`AjBy}Jacu%0y$=Qo-MaRs2BZ64@6Pax@>nLV_`uI!(djs_$2$0M76p>}hMlL%PdoSe!pX&F#=R;Foq!wq>w0wcNWd_7HK5hPHx6j15(w;DnrkVD{<ok4<{)F{<XI#pmvl7Q+$5rtib$_GIhzxecsV#^2y*ib$)^z&*2;CTXr5dh!<z=H)b=HN{NKjOMH?2yD-j8n2F*F7r7ufTDYl{|1T$kTSvSdPtv9UxCxIii3m!37~;+%vuJMg)_~Snx*69FhqZKPV4(nxTa<;xRoW(76}h;^s5ic`|L~Kf(+6fr~@oMiG!UUb<mP$eHtH1+|3@mu?Udf{mMCy(^Q#c$UoQ!D)p+hYXD(sOE^E`nFeh0Pn-YpPw2^$?v!FFJ1*@76Q-J^S?txUN*Q5cR)%Y*{(&Y4ECWMBf|R8=65BRxhRf;lhGYSLMN<=tMG;LYsN??5=9%8AmB!#FUg{Ylvc}}zurM4OPv$%*ELZPWW5<$qeZy(;r8!Uv~H8m?5o65&>c_Zs~r=NqiejF5EM&o^hmtcEjBtC_X!2V;Plfl|0dHR;+(j$zRYfK<l)6ZX7|k-NRv}vbfQ8ZIR8cBmFy1Fj01ZhbIFH%;h7)E_rWxO8oOW)#UtZ}5~bWOzQqw$Frn+v=7tL)M6`|EHXa^>L8ISo1$>o<hwXaLrj$ADR2#fm)wgkgzbcAJds+s)%V*@ZaRl3f<jaQ>RwIJPUTNWF0#}svJ4{YDRqf$m-wQX;D~RI#yl5MB9>Ncdz#6A951LJzNU<Not;#zLT5A=l!F3j5s8is&X&0<8P7frKCG-e>Og-Bj#48zoj4+)Q7#mP|v~Kr-yX)Nx(el=|58o)tQr^8mzwQd_C%vIJ806SRxT3iT7D0_gf_qHCZ+5S_t>JQh9fVnf^G~!LQE`4A%mN@4M_4X{9|~y#pv1PvhjzG#0({-nr7IJcnZxj?gSz&4I%>1muMm_;1K!5^b@CTFl?S2ofS6K?!fc*Awwf&Y%Ei1W((9Z>L>g9D9I7p~Tv#Eyk@!>|EhdP>?;vfL&q07&!T8*1<V&p)TM$~85O5$|9}gGUw(|!wVIi-BiP#-l5ppAR{p$<<s-BE*G-|I*&Z5L4!??d5$U-xW1!MS(_f@E>Ehss@ih{zp)EH?+%RC|NEQvhqPas5lU?XHyH=~@*?z^caf+(oWah;8WnwnkJdqi2!8VJ8gPC3KTWB=8AB#Y34gv?gVZr8>M=+4Y<&V<7xj`5Zb%V`sb=mfxpPx7wh2fNu^FO%Ko?|ipz1Q`wLGeIW-9fzio`A)_UN598MXaoQc^(+|3*zOcnH%{0PjgXwg)hT-w*AKuvuj5UOXzh15qdzH8p=59_8j<gvLd>hm19|E6Rz|j}d`%bhPz<X1)6COO^u<U$AaCC~-U`=8RAXPT60Nj02vI&v?@7C6CKyGGF7kII%{|1LDQOCfU4p>a6`N{(?M9(N{PC1$?r~w?_=iUO`_$Z6cq(B9)ODmUK3G7?4ig1ZmXl)i;t8c|R0)Ek=BuM;3<#U|*rKtTlLJdHqxED<F23?hZW^yFl0Ll_0e+}rVP5cNo>%Dwgg&=%eaN)nH(#h<wgmX!w>4CnozVT8NhwQRUzk3_c@_2+q}A~pNDuWT$I!4`8C>Le2~TR8)m$utLR{?Z+De}ShusOoC~#o#lD5uhwud!qDnV@*gZL77$HQXRD)c1BDAkNREQTjJWZC?-wsf3DA<@p!p}r*fWQFTtRO|;9zJ~UzK8&bqhabk8A~1kxi|r@j59=)q7uxK9*?hA5#|vhd#7X9P7ZwhYX4Y%VEu5y8F;<*2e|S}aSAx@Z^1~5$AA#flJgUOPIEQvLDVT;KAgy)SKt)`Z7a}i-&V(91k2G`LcQaM)4o}6N8@=W6ckAo&kQ<(kI!vcJ6j#vr5!@7j!4M@}BX3I^@vvoWZVJf-Z_DU!c(7T}#wb+fZOg@$vxOTrIDfaD=IeCpCGZO>YnF5~GhVxBA;rL$S#d#XzNb=sdwI3Y_Fyccj)buhpiSJ6j32JnEDe^nRePnkmr=5Y#^qVb0E2JKWcD{$@Dsa?UN9z7{}m@OO($TDZo7M`XW@1!gvnbR^38WRscKv8)cy^jj4<mrNi6u({#4z~HEn+5CLZ~Yyv_s6?w#v-9C0B)VQcN9WX`(pj@l;``tX0a4m5-A5C}TQ>g4g4zJO~KV`nBb9Ah41u|76F9D51cz!aY|O5X>wHBi7n-VjTne4%=4Lh)ExpOnE_v2{(k3itw=+bF*{<$$Vt<VEiTKtS;V{q&H2La<b6kBe3Uc6jj}2VJ%Un5<Vdib}-W;)x0d-)|iyl4W*gNzBi@%W(DV5Rwj|pMSl<9v&P3C9i=QtD1E^*Q9+f|4#cWO{)!I)CNaDDmbU+gwu3CEAp+z;WeI!ps|i5Tl6rDtN51YW~nPIL!7^!KVMjdHfhaHP|+Dp*YMyiMQM(q3;WY<`{9n)IEoR<c~#Pfqlv@ka|8@hs8R!2Tqz-9w|_AVlG@`P<LtM@68%X=MYiWU&J?xRBS=j1#TLv7Go#Hl`b%Kd!Ow5x_q}pHsW|-YgIfyu)=Ua;LTmLdKvO3_C2Jo$4ThG+$NlI0ezt9Qc3T+0<mkaD>QV1Y_=;LBoWzoC_1|KzQH9|@vtXeRHA&l`tP@h7fU}5hYm+dSW%<7FRMpOgu|Fq5WFlqHC+L-ZYE6RY$MMmfaq2eQAz}JDIq(=(tCSNLAp~$4A#s-^jV+9(X_5UKaA>rDt}XSG;Y4R<qf`#f?ztA7W%@b26aEgkG|Mm_#4yAo8eY>{9X%ZEfNbyeTB~Sx1qhX52!JdaJ=mbseoILovKQ;URpQDFq=)G|F8iFLk;ses!U6*EzMxULu(p5n>B)L1-W(N$UoG+Ta4l%IYwnK`_rt6356t=&6m-f{m@l^DVpPNkW^5%dMjSnW>7t32Z+PC4gDos?dvxPyDhG;Au;I>$Ag8E3w+>a(Jfy<OiAWyui*Irle$R75#gxVYRo8NX4I9wBt}HkR-kqETauUU_m@fvB2(c(<CKFQB*P3-I&~+J3njDL>i<AAh<`4REbfN|GY5>O{?dVEqZOuQ+BTsW<tJwy{!s>1!8w5N_-GMxOYT%qCb<26AMj8UEi!9anTaDesUj$t<;xjC)$$W@^<=%Ez@nDcxmo6LSj1X_k_I!ZQmXCWI%V6Uu+RQXLA3RZR>^_n`X;%h06da?Pzk6K`0imM~G02}#auxnsh$OGO%g5*G?Dq$eutee>R+>brAx_xmhi)!a8s@e9=&+~_%J5q)^3|&5r>`EI@`hK#1gKo>Vo!wI&~8}v*NaSHr^$C0jj1%d(0^?dLdJf%Cgn~)bY}FQ774=uJiY}$_(QD22Dq4wE`qC2Z){B|V8#jHO`Z|impk)0{tbGm?Hd4#e=-W`usZn*ByO%F;~g1XgkoriSNqdt62Qd~!F7cTN9|t*$k^^jG7zq9qzr2Hmg8HctNiCReU#b`oWX=r*^|8{8JeL>EE3`VG-IwZsvNM=rBq^ci)pnV5$S`39TMEBXovgn(&Kl3ij)<ea^$1CLAeV7Oa51&UfAcb?1+U7l-q7xJUR`F5OB|oLq`YwyZn4+1H9{eC9%HA1_AJ>odf-}a(zpTedrpX85G6=K_tgEs!;OrunKLkf9leQ^&yfez{9R#e3gVEAn~kNNd)M!W&*H1-o6J#{dPQ#N3(^4-I<Tl(NC>NGR=YJEmHtGBl?*Km-LYXr7ZT6WNOME75U2d`5v@9p=NNQH1riLj%=ZpL&M)Eib@gV_x+jeyc{}nHbS-(eb9ddoRv9T;qTFK=3bvy4n}E{7?&S94>FYTH#kXxfj&_ehRFqjWjG6;Q20_G2Odjn*2>blrsL)?N{wLCoumPToBEESQoQddLS$(jc7MW=Z|gT1-YjEee<;l=Jf>TSDvouHypblekyJmF3v)se2eoH`E0?k>VV*`GxLfaHhOI%*PhD<D<KAK*+Fx}B71%yS5K1>LJcd*Lze5fxGvF9;R0OqNpU4Cw@gLM$Sg{EPs`(HqR%2oBn4)Lc_a+Jp*>#8>4iFYQ*?#W6h-A9XP~we4E294cS?`TUUY(4D>;<9>9D@NHU%Jg$pb%vjSIO9Mzi))J|IdH-muPRw`pfHjUv(AN4+98B_II+#H7g$~6a1^(*yak{WD179B+C+{=iONPP%pg?R=Kl5i|VdkMc%Go`7!yK=PJH%&#vEFI%XfINs(YT=)Q%oX?HOyN!~6W2oDhsj%7rg!)wD6z=TDE?%_Qof}1&KAjuHlkp`M4E6G@7qB1ez(ST=~=2IYg?Ep1>KCo)^ATB>^bC8uLKj6l*%X_1M1WB<3gtj}(9sWK$J}wZ$EeXzE=VkAKiBrclmGc?LZIXN?R=Be$V@LeonBs3o{7)3-gJB~VB&e)Q1I>+QQ4F(n^sGXOz*;6wD+bNk*w=I}&m@+9Rs@Ez`-d29qPcpgk=$}dWhBQkvJaF<jGa4X`7H?7<Crdj1wBB4wgs$bxlpQK-_S07Qyup))N%?{w({MHh){_i?PO{SS4Hwa2)GzcR#LD>nxLrP3+(!YzC?H$l90L5G)YN=T;tOEsvZYkh>dDPA4HRg`~MvZ%RCNtO9EpsG5iag2~fxg-&&6h;WprbUyB>YBFDN3#K_p?U&ORp97a&m+CN}E@*zW;S0efUB=cjBvmJ3_Wg^#mXY%)=svtl(6<Mn`^KUs!Nd<MU8R{+HwbWXUCR#KSE-t7ATwW2L?D}?N7hh$kK`~S3>|ScFT|S0}Bi$-EE80HJ8IwmD%3#_MG}2pVOcTpP<&k00l>fB(wcaXzX}?qmI>RhLX}Sre4WCt<xOiCdU51|R42eF#pq}=$lXw4dfa$QSIlUALXcDbKFsisX%KHFKgrVU@z@6}krB09#R8e-v5#BjwNUi4qF^ck$MpifC)-@*fE4sWOKHIShL)-fO@mh3qs_sOrlOZujg!XW2+a7z2;ux*6JW|ErG?Gv+O~5Q4`wYUFmbTBJ6Gocrn+M(|Gcn%Oh~p-5zSU+1vwoC^WfP^J@CKku^GLHS*EBLwsL^oHBsojt>w2%e9v`7ZE<eskidhu509Y>U!R@$n!J!V8lFmi{7KM8H(^Dncxmd*!kPM>ob0UQ>r-Kz_UZRmt05eaID<tGdYt3}OMP;ORNEpq@NT1^HWq-+IJ9@ASF|^X$6?%cAezVg!oepC_Zw7{cCFgRW4=F>!IP{tZ{*^rr_f$&r4qeIr^e!5;qoV21dB_g&^Soh>Qrdj;K|(d9ryaN2EbD|>R?Ba(EFPY)4x{;)2lLjG$K-+>jtHPNW0u&+$$2xmDO<99@f4@=r3+p5?idRce*r+YcZMs82<$};bX`P>SY@&I_L^ZEJOo^r$K4DEe6`3;NVIg1IqI;y)mn~NQ6^A_<J^8^(J60HdUCBvBxVE2lKq;I#G(XNq}U{<!9=&P8yV;}?!=^s`wnKCM`?#Jn~$0y;hYyck^sNODO!4x-tq#$q>z<(nLnIxDN2f}La(GEmx4@$>|j47Y<u1F3w6S=R6)Tz)0?bblTTX`fpe=w<e3kxs$G`<z*GD`P}<kaL$y>W_Dk{*HLVp3_z6z#Yx6{W084ZllD&HmP${5(d4}K_#tMSb?m?P^tL`~FtKMb23%O4aXuEX|#nt8jBs`LWq~D3Pr}IiL#>i1jrCuuvnX?v(#zRMNa@_;V`W|+f&81gCDl!{XpKQ;-+^rHlkUe@_M(Dhm>}}j0z#VRIrg`W>SJg;n1Y)w`bQ%x{9qx=3Wkz7RL7inR{pI|I>q+%D7b9Ieq#l1`7s_p|RLLFC*re<rNgX27vrM&BNhVkkfvdPYA$+n5^rjqL7lznT<+YlGpET0UF8r|KB4|Gj2Pw_+SR09mbZk;F=fI_@YJgSffdtMN_Jin+5m0haiwONPyc8RrR6GfwG=}wUD}B_2(^yxYTJ|Naj)PScQDZ64{&n!EmCTUb&_Al4uBD6~*_%ZmGqjb_saQ$?;55InQFtJmV;ylWC5kI__<=;^WqJ+wk0+H68MjoM=|-Q*U~*44q1S||I7uP#g`o{2VX0cROnH;)W@_`lgbo0#IN<Ufh}Ez7lr2zh*~owDO^_x$ZRdm}#49huE4LzSFQI)4?5PB-;1R@nMXrEPrSTN<`wg{m?Mz;G=71L!fo?8wa&>KRcr{4urHFC+J$g1O&9PCjIug-UuWo5n3NXtJXi7!ILjixM>u{5w1sY358=XRUfpp)g3L$k%&XOV^8UbWgagToj{7jwt7sLFft|B<j&S3BbC7nX{u<lHDL_<&_zH6015*iBhD%6;iiKMYM!-`_f%ENfDZZxY=RLG<T;nNy4>1-T+>nI;9w)XPU;KoeO-ZKD8wGwiiE_=M3dBd)`u&*Lwr3sV_#f=ehChs(tm=*oX{(Q4>w`MQl6*RU0$Ey{wS+JN9_h$M<Jc?_n4z<M@^U^pNk`~n`&e&N1%js=lkj1a2l-K3hM3p>mNv{RznDp4&tOvJrJveOF%ENRC)js7zd90*(!X%esl^JtAR&0V~Z&uWLSrBDd2$-4Kh14Iki}79i8!#1W4yN&HUWa7@bx*@+mqM_y<|<?q&4^3jw64aLlgS!RrGMv#pt*0Ye&Glmbc|tPJ}eo3KCo!PQ&tc(NuaeGZWM*PXt)<OZcPBDu(dX$2zFTSmVJR3I+_BE)t{08%D!XKev$+jK(N|l)x0v<Q|;guBC~{W77+ZYEfVRI1)zvtgp?*DhR9D4vYV0o*D<A+DHG8$Vi7yu>T4J+tXg~kyiV@x&f#;)kA)p7bCEIPjn3MP#AQiS@x|#+=vza>AUBWj|HQ%fL|v?<b_8#Sb>|R`7OhPhA@x&~wm_Z)5YKbY6aX9je%B3(W*p)?%-ig7^052;Ii)EKAMcY#?~Dv9Z=2Z>g9(J9xMQte$#y0*UAZ-}Emfk?(vDc#wv*=f=Xg8mBufJFF9~;`l8Y6sHh#msN(%;y8B~*p2u?a|+(dNWr*bzBaxAB__lmU^i@;UcbgWM;i!zJ0i~Yn$b|sER)s;w@Lt=z5)ruTNL-7<N4RB*?*+Dm(>O;zhx*52H7hsAK97{zCxFM>B|1D_M^2LWxSR0E-xel_TRwQpP^e|n=XS@fxomps!577~?=0lxn#u~T-01O*SLWWOsz8*;^Ai=<eR+VHZA)O+brLVxV;*Y`q8T@DGKePXgZ?MIU1%^>0x@pE83iYe!T>}oz?88LewY5PZnIb62lxJ+8AnfX4Nh^s3aNmBu-#|$}#>}4fSxsjuGt>;N+FpP{OFnE^*`J<dfq=MPyFPbuCFc$Lj(Y@BGB`VD3~VLXS{1bS30uZRANm6T0qlKA3oIw2C;JHXk41V7w!pkd&;TQfQL$Wc<2l}D-uDU7o1JfU*bPdkhyQt}T(^VhCK?OFF3Nal`7&Pl_-v-ACy;9|d$X8`1mBHb6bWG{gtm?8|2Kg7?O?e*fMUl3?Tk%rkyHU_dHB)-xqHn;Y<+7A;NRMhCb4O$&j?OrdrJ%?TTd1Rd#GeJYpJsI2G*(TcV?$rKvf|Ai%xN0`3MGihcbwI2DTfc0^qZ?{3LEH=cNo}c8bO*05kZK`gZUjPaw%qVW?e0<FUgC=%{()1}AhGCS;}nr{zS`a<$#&4$_~P<o|krcPU9Gv%hc%dlG~eMYMlT%O1eirXhjI3I(42qOM1NJGP4IFtTo4Ve!zmLD$?>CP%=Veb(J#L?VrDT$(shWx*N)e5Od(j8Xele6_1KKJ!j$3aOJs^>dhx_?rg>FSkk@X{6{lW4AF@5ZoU24LbsT%!benUnhl)`Ttl`g>-|=^aT`$RCm1|%ZcurfLu82@;<V+kTA8R$>I6(=zK@X1U<=<6IH5{6@_aNCv8C^0qBtVo=2BRS!gg!5VW10GwLT6apO?Il-@@8*Col9;a&GwAkM&G$1kISy%I3W^?g)|$nplkfHb>Qx!(vmL^R0`sdMwNz~iEgQ&lw)QK6aojEMHdg@!c?H$cg{8WF5j1vxS}<d53SGCi}PTm#VFv5GPEiSi?i1W?>tuWqpz^%29$yhu|n3BZ~ld)EfWJvjs3`?~Of5Br93*KRn>=`A^3gBol-49pLex24#ZmOFGz{i1M=jBIsgO3&|AD}$Ge>%WY9Gx3Vymc*jF@yO~$Q;ft9E{hBa{Tg+HR>^IOT(8u)4W=MeDq0&AiKZg}I3-~O8ed9_<Yjmkjb*eTLE1B&>L26Q`pyWE<ner;nLA`lz@5IgiNLCeiORMf5zid6+{ZXmHaFuhq6~cf&*9~QaP3Q`s?*2T37HPdK2zyUI5=r`Ay?6JP@B^%q5|CkEv(>H*Yaxrb04vxZV&#Yr@2@8Oc0(9pz^!YJ*0FFP6J$84}5DXb4M49(_ih?ppsM;oJ|@{ougO>p~*arO*R1+w=@p~o3&zTL0(}&_Z>st>No@iy?4ugmfLJ-ytWd+9yO%XiggRRQC(PE3?9|DS~8xrtA0$SDQ@p6K5emXh<-0v=RUDwoKTUJwFY2{?_=4C#48l9_%66s$OQ-QMWnat+Rf(s7`Uut&x?7Y#xMQg3Rt)PAt>@FT<{aq2Y?pd86U0eURgqIHKOlb#!-=SrU)&-x+et$J`)LpkLzO~IZ3xacAG6ikIWFK5&<Uvt&q5l^zAQ#p~IqT%goHKUNszSEOQTVlhwSGQM8;?$G#*@g?=~VpMi&i68*GT<%Kl_aoi!Mg`vh>nvZEMN#0d3c#joGS2@h8bZART!f1iTrJQ<~+6?~y3o;(We4eK0gtRz=2!ld=ug^k@us}RZN+kf~==tjCY1TL45a_Wk_g4TV5%Vk5oIxTa8ZWVeBAoGCiZ-Z*{C0NN!B21QW2DD)5pcw1%`i%{Y{tN&%7TOa9N~im@5BJJZs=eD7$0@q%d54ik1_qF(TiQ0FS+^@1Jv5@Y@ZPC)(Rzht4=Lr(Cn^ZG{W12o!!w)sYsalwjurvKapiJEn_Rar-Y09GMhx&Wu5@ph<kXm&(2_s|EK6R=uV;`V!sxmVA9zOyrv<)Bxk*q-deVQ@YGDxs0^g;2)dtDsgW%QJ-j>>5f{_&CIn?PgA9-=F5CoRZYh$r)8L4zB)OsO%+qv=JA6Cmdtn`mR;Q|00}mLchtGf<Ci6i+<E<Cs*T$(T47xRiPY4DW+sFiNPU_r5`b2Pf7>p}d_&1=}Bo)Ws!BwBFy(-op<^!Z$LJIDxI8;)?R11e;C!ju*VS|UPUpW|tSK_{@B!A<Q)&_r#!yv!}tPNoZ)iovn-pWNUv<|HX(G-LhoHxa{J2b&U-<2xa6R4cKaRo#GL5aD4Ye0}WaTXkI;b%xWP;_dbH=r;5DsZ%~QY|P&Ike~`Y;#G!3%yoQbw=)7P#Ud#g1w-^VmK704~u_XdoE1kQ$jHOQHeArl33D2V$DMJ<IROjAE)n}e@oXO?1pMWMS;bHXjkC`>n+RGas#kUfSs*gz5R#<Gwnr3<<Hr3WT(RrtH7oj4K=PnU1r_vQh9AKsJdbf_iUMp4n$b(T%>@@T4SXOMTAv7;XN`!L3^pUW&UCE<s_BY7GPt$YYxZ09q3-Fv`;!_$P%eaMf-?oLSg3*4v%^X3$#lhRoapzfWBKF(h1&DEfsm4>UoEa&*T-WQNRU6QP6HDg)KL+4eCHjiS{fXbv&bRA@Nxy!S#X(eqk$RjY!BCrs1W68|jzfEtfia-|G(@G-dz};CC&*(*6@UIOdeee}hW^0v{=FQYS@$sj#7n)U_F+FOv*2evHzU%g(*2nlOK7XPnxgQC}}K|7^*AkTz+F)$2g&b8nuiP(?jo{Cd7LQ4o6A4>NF+?Qsa=YxA+YIuoAQaDW1Nnn853SRsvu?q~@#N0YkJQOGmojTec87VP7gb@XpQ^HoWGYLzkskB1G^0P3F`*&@-ZJm*$}6pN>5HeaMB_V8XgtlDf}m8;m8-?9wIv(-M7xC<)hc)U=}tOSsQ7KonZaHFC=y(Vif_j7wBUM-&3SOvZ;qi@7RA8DVrqG6AzjjFH(n3b+q+WPYU?(reOS#avbcU?F|*IOb%M5KHkqe4tRB8~3MKg`hws?YcqDsMPgIJcuFo?Q94{O*p2Ah<?mvmdK7%GZTnX-SW)@Gjem+}^X^kxvqWqrpDp{M4(EG6GFvLDSN~@M??kbfbw>UP&0L7rQ)qR#<BVwDbgi-T3lx1a+2ymt?Vu;zGqL%D|wgx8?CRZz7^yj}u}*SCasMS4W8T$`>!}#|2jyc9P5L0&&K9<6<g73-rIjyXlw@Oa^BG0u|eHk91K!(*eGpDu}x3?%Vj}He}j?d^hvhzCB}`WOlMjN=>hnnPB+jA#~^0aB&biJ`1hC+xinN)LY*|jBu9$0%cd)J|x=1SYQG2vQ1H~@kL($x)exXo`7y`k{D*8y6}jkjn5&VY`kVKz&ex=qeT>W{%8o>vD=Dj@)raSWL~)5f^s0v!JV)x*)wkBC3tvUb#{0WIERYb;Vkqh;@CFz3PBKZb^bnVYpz*D$qRljW>-gX6YLG#6_XSqT5s=sW{6Az#0>x}Tr1Bx_BSTn8(z_z_`+`1ZT_~@k4q-v31m(#dGS5ca3)dKj8W??MMK#EZSldS^R@H`JFm03ia{;9c}#Vq%U{~p@J~d3`d_<^a<-y5lWJ!fb5^xeSRkByxp_a&INsix=E0QB>z!G46l{p+D<@!Z85o!3o=AcGmT;faIc~Whwrz*b>o?oRaN7v<!)HN8Pi4=a0vrk&9Mu++2BY1Y@7c>t-|khuY8Wx9P0Sar5U0!`uV$R#&!-*-)sTcOOxfea#udFgY9ZQ|*^LWsN@<JN6*ZkJM<(VV()G7%aY#4y;t~%w9AF`X^5DHT#H@_H7%?NGPf40WQdJ6<htdDf14isi#mRaMue!p+jr-k>M7&z50Ntyw6XxuPLqYq)i+z8ZRo`y))fI7ZYAO52lYGDFi9RJBbgz<idamO15+xp1c=%Dg;(0cr?W5129jD{ffa8@ft+l=`rGi}60Uzb*)`X;N$#;B^-bjz5(Zm+Cy4oqd@$x9X1}X3Dy$=t;>E8e9!CEx3^VNx-)09s1cZ0EY$w?P@_290NJ%D6t_aLzysyY`+|Jx+3U7JTqGaL1H(kQV(y{b-^^s<^m>uL;+9XJ9ua-c}UBo7=F)nGK?FTB6XYu8Ug2@1@(<H6zlT-dQ*n8}WPO1Y~bJ?uYo?P~ESlN=nS6)N(qJBC9v<rSNQi2|HPf6zng(&xBANX7YU+_d1Rbu1}bh!mF4gB?N6FKi#2LqUNu0ehKbItv@%TVK!u3}&+ee5d5H(F*bd_@}N(>#cmIWer=`CROQbPy~AypqsqBL|(E`SyQXd=PzA3m0dqF(DoAkdw#NG8T?m@gt3FYGj}MU^!MOpdSe1k)G#xgvCra%&l4Jqw{_PsFBV-`ehoz%^fQn8CCXjktgFcg7qk(O2c{ocSa~Ni88`d)anj;{bX+1#!L8D*GTIS*11!#Cn13D$xxDN+YF=7J>b47$fhK*xy&S(gtl?5yBi*PUK_uIr^65(1>0i+e3NR>$u}&&X+(aJgq4^Vov<G-8Abe1Rr&F6h%ScgOH}Ws1@9qnc1ZIMA12B0{KuY$ia7oo3XvVALMC}Oy3IXEW<~td5@-zWYEG1I&%6DpG@y7q(F<$IDPclYWi9EWdBPu?_4&4IHxefR9bYsXx%OK1Sf7`N7CTW5sdy9$qU_c+Y2jqe;gdzU-Is`}jeO+uEhCyiK;Ej*{1!%b}H3-815j2(1Vbp<H;SNK*($7N(hu|<M2BA?o+Yd{$p}mUgivQS}oO@G-P7Fw>{XN09LV&O}5=aKN$p**(+M~_(U}ASZIo@vyh{q6o?kPbQQgiG%YV2dC6wt-&oJ4=-NvHozZ$&~O_&9N*FtzdLwfeD$HG4X*X}XVP;zY@5<yk}U>&>03R?+NrtuXfsjAg`f^V+cDC<SWet_C&$e7I|L2$xJI4z)|oWx!!Fjt5i<hh?BR)g)Lu<BU}lzBQn20JTaa>8fVV<xG<e;3g=I(jy9G|7A+VxcSTMU>eZ3Oi=5gfv@}%Ot;7Sl9B$(4NDvt3B}8NAcGEd%9Hw%I9UyqGCpUujGBIiz<=HUSzX^iE(RERj(B^dQNRn&v-_<q_=Q7^3=d=PsMO3$vG<t2xyBO>&$VN#^$!G|hrGA!0YLCIvUDXx$Zs2i;ipbh#Jaa4CS=oNx`jsiT+*$-7+-T%;{IK97KQ!00uoY~_<oXHxdc~RykSxywRy{=&%DD<4IP%inU&m{%s!rrk$4A3)4vaZHvNvrA(|coI3EIbmn>}^wmbdU->l$Ae<vP`E?5C(PF*IHNI4g<0IQh6t&!Ly?tgS%z561yMWj7I2tg@)<e=_#CtpF8dGN(oyRi9R)I_ssyb7+S!;2s|rFI%c5xM$jT3vo7Aa+g34fgNxzb;`v!vrkOvt%qQrwc*E&~;(y-9=|*ircqAg9T%nM{%W_x98j|tN*-S3!?bi#zhbe$x3_|t@Az4-+m3C$3J0g-sK^k-_UW7p5GjMrW<qgB3bz~2;m^@6wTAwgPaE8Sv9-#bWdq|{?DL;5Cpgd#I%RJ2&vBV4e)q1f0v{}f1DeK<r-=tL9-{J^ORO6%j`)W-LZ~xW%*Q%OXAAT_fJf;=-&I6sFUfUw4&#!Fjbk7W})qF;E)<~bw476xK*L=;H&I^BuLKQ5ZiJ47L1^finXkP*dM`Q$Xu{m^VVm}M)nr?Z-)t-BhA@3wio)Z*u)^|7Tt<{xtpWhhIOvB^wNnovGl^H8c!nA*cy4DHlDvehMZlt9DvuTOyq&mtFvU_P<<iT9o2B^7Kh|tPXeTJZSeIA&&c;cG{#e`?MLpEzbEN!;u5Ae&Lqx}Pg2G2feaI}OVb!4PPli&i|THc)7v49fmw3-Ndx_>OCbz{QZkN!|1`P_0U`vZ@^r+mkDw|EVD&>6KnO+N8C;}St=0<<H_^PeMn>8JmFcPxz=se=d2_~Bif^RT`j<dz-8SSk4r_WaZL3jJZjKTWkFCFc>nEs@StQ6~AqsawK_ufG78bF2YPk-Vo?UFn9<?7+#sI-Sj+qgRZnFPSG<&g^u)_*Kx(CgPl>}`%#?=`%qM;A03#sl{AaHS7dP}KjS4x_Qn~<r;UGO0qGvwA&*Yo9yC<~?PdXjFvsVkJm;`HKBrc4Z@z2d)hP7DIpw2vQ{kaV8nq0%Uol2kLQ5q(h@0`!D?Q20;yXoas{npx($d0F-q(*bA{QO%l&f5z>X64iqeYo5k!N!EVUaeS0bgnCemX(gz}G#Dg$g&jh=3A+26O|?TQQDR;RqQQac@*1+ACwmSA9Mtw3HeR+J)eoF70QtBstv(NX{#UJ57Es1~!!dH2j40ijjFaqw@ISc6X95FA>34>0xM-&)Wy>>x#02&xO%Gpr0wBq?s!Y#q2F;=xNpJq|ouJ?+-AHs=WZGC}XTgwEthC(T${p4OV-fkMOPYVQm%P_$0VSEc8%uE`l%<!hBE4r|5Qm{ZQXL<Hub6$L=GP?-@J+@9cJoLPORz8znZJqj$TDt&LVs#(E7|YBT+z$ORg%Vl$mRY{<}^m;h-(L}`qGjAN*K4iq-N(p%mkAqIx>lUZ_)K4ROmcr-UwfV6UEp9Lgzf;S0~y<&oq2B!YLV8;i6@2;^c3gs+8|M@_Mr5Ax`2m$I+q2LtVYf(=j&(+W6BBP@-L0V-<OM9C+_wa-AYD&Oc*n7%pVl12xd8R(3&DB+{D~$=}ejXJc6+1gB+oAnmEMVdD_0xn~qfgZza%E7mL^x7eIDklxIbNcoaS8Z0P!TH4Z1`RBZ<?<N{u%8e*R5i~_RN(1H0s7#7+0r9q*p`NINm056dpucWZMl6wMdcG^;aBu!DvI@>Xb#{?uf7=tRIbg?$$#J&IcP{Yi14CENmp?AYRTos;)oi#n>mbsoX1lXf(gb8%e(2_rt))yOo5R_}KGqyyv~B>KPq8SE*T-^STZNer;!)SRN@WNDOeqkDB*YRWQ;+hwzg!-%M-u@-A*l)=ty3cWdIEHM5Y*PMwql(6-g0~tptwhjT;oH>7jP|%ULYTl%dwhbPgMp7r=076RI}i|Do?wudMF3IOJP^v#!E3&T8ccKxm}Zlgmv~ADi#u%68uBNNXsoWn#><|L%ki+YFXu5Ay<7$`$iaw3@~KNH3@%a8!3+5_|m`sSYoqLf4YiLB!7#<dsS#G<LM>CM>nN}s*u)9<Wz=khkFam-LG6+)1#Ox(`9VF6bMfvd6W>Q#;im%Azoyi$)4U^PJ*&?)m{z%O^4&q!OhSc>h6Flt0a$BjRON@Ta6P=W!fJ%3Jt`4yH?g9G2=q-T=*ZyRc?U|e65dAn?I-K=n;q^b6$G|0;^b&I~<U|VVMYmM2Y}$YJQilpcKyk7KG9DsZND2MOVo?0x+nBP<Jq-JfyAdcuW|K2NcG^IPN9ZfBJ&P&<o)1jR@rm+?v3{Vzsg@*Oa|$l*+g!PQ1=4?z>jYl^i;!0H)LBKA9>Xw*k#VCdEJTJR$=i0F}NkNcz}U17g;F-jx+s%9nLqZ<L9$>dBdw6|0~Z31;kA*3@=CnRM6NiOTx?nJuff8mzd+EeAfOSq!j`VnsV2=y3hb&?=IKP!BUA-m!bb;%9aNpM{1|*}OtZyxEHp@dF6fb4&SXo@$4F4)`S21-R38tFf9dW^8UCa8vvUu{b<yR>Wji>nGlscX3`)L=>7C_-|?evYLoM+3(}(kt_OA@bW-vVrybIG`X6eaYCvN>|)I&8z_V5@gB%vtH9-mTVN}`tcLHD+uu1$QMaHrSMS=aA@r-(`*Z^^4?0v79Gu{6$gnm40){JQX$;rP_>V|^pCc`oT!%Y(>!stZgjB#HW>d`afq9}nv}#L=qtjrb_UGmA36cT7fNC(hTX&q?rX)W0*)|q*d0}~6cXOf+ZG-M9OgAcTu!@6tpkw8cfXhh>t&bOOu<iMD<p_t<B<va%Mog8zqVHY<ghkjio@~<R$CuE^7Upz@b0YZuyxk-Ka8bbT<MorcJf%v`sl=dh?%{pIFL14Kl}&!xNAq$QI7D<c?f0ar3KlL2nBIp4hFbOj;9@517kU9Dg}hn2GctJL$`3BsN(0W+BB{OVL@qU4H6ld)=VkMyG$&Pd0|5|xi@Faq^2uhQEtuN7(&Nw*&9A)~+TtVS8WWOV>zGrrn;nO@V%>e@spBW?0Yq`HJSUk9a`dKi!l07XrMs(6n<2=ot~iT;A7hp7xR3C!Yb6VPZQ`b#`*he90y%mBTIXCA5$1NA;;7#9LQu^Ey$1jDA1YZREGwv&-L@g~|4Mm-_lndOtc0Q;n<ll@falb7k6?%Br1B+*nFxI8#wBvjYSkx;|AND4c(>}HFCq!d(X6;3Tmy$BKE_=8{^X_?t-dnrH$WPf{UKRQo@c-rD++!-(>s4FM`^Szm)q6{^38<hO~riwcyId$*qDSK>kRvNOkGl^OS%BD=UaA`cZ9P^Rcs&9Z_Gkdb0!}Lk@cZy4n(pE?Jt&<W$F;B;e5)uUnGU0Unyh%hNNy!*8i9A^{`_A8f7QfHazz~k6(+$JZjNP$#!@INWngb>I*#0^C=3<#Ly(Jmd(%*`aS=vp|yMmB@=>TGv!H0;(@FhAoo@<nd&@j=)Tm?Ij_L63gM7-yXy!I-Nr<7(%Ez-@2UHae)*uS`Gz65y6r@Kl6V1zSJwFo7fj+Q)8}$lC-u096!WSVwGuxY7$&}is*?YAqg&%yeWCT0I-pSqt?<*f83d%3B5latC8&ygvFeC$B(l`zq6s%E#^x3E+5$v=`o~0HdlD>vdS}elioW(47K->!b@Y6QFtzFfpjmJY=N$+k0nj-b9jEw|B{fU+wxR=R3xeo6p5Hsr4<eRFiuj+H`S0y-8dh9}MR(iKs+v9MT}p{m&4p_bC+Km>V$mA`s^C`SFXH&y9Wjb2KK2kuC#Dz$B^;_Ru(4LOQA}6UXIBf+F!S0)XMU2P0QPAag60L;p3_YX<u{38l7FGjOGGp)P1qAl7p6u=O%|H5m~hrP@3{;fqtEJt@zLL)%W^xr&~oT2k41ONq#W9=Y@+`HbWimR6Ll2Ge59|Gs07Yz0*UB7i=p=s<WO=<4XPbw;ZM}xvXP7{oSz2DWh?eM-@fM9ThhOgLlmjx88TSv8Kw2YhC^LhHCiVfU@E}}iVco$NN+@z6GcHmYdb67*4G4c_HU9LV9?WI$3b&rcM3Bi;Hyxs;1TMv9$$2of?n8^X1lP+*Zak_BrAF8{T$cL{RRqYy81^MVIU0)J<W6i5C9{-KEzD$?|^&vD6<9?KxL|o(g^u8sSAecx`6S(d9eH`Et1?>xfQwx5@6L=Ee?~qMlO3kdQpfrAq=4Rg!UTi5GUt5f;+U~kQ`B0`1)Dt%r4LGymIw4;SATESBO3Fu<)Lu*#VcDVqd0aF4I&e7~qh|hrLMkvChjr`ULYrv?tf}4KH8@M4N)#wC$ju%Wn+893}6r&lColf9iZ*xEaM`zXv3f;<gHzSvU;nKPhzQ^&k^WV1ofC3=$X{%sgP%&y!P-5^P28Bp*t}9Cdui_GjD=_40MLv<*9!<ZZ8rG2j0@KSQGeL1egLD#h=K=6~_H6E1336`}KH!@N9*G#G10ZcPHdtCO>0Agm0yhUJ;c^Uw8~nu8;(Z#fLBo8ExiIOq1GVE!;t&d2OePXw&|o!}i%s$!Mh=)l><Gp=Kn3j(@e(;t!jXE`^cTjcKL-5Y|qH=m5j4~<*_>oq?<{nO>3gz3y_<(?E3^Uw@yM?M?RtUz$YcM9-?&Zko7sQF$Vmrz-0G#MDj0H?4c<b`(kxT&)b{9j&yTNEk3Zc>hiV87!4Na?53$5=@Yt~NnSox%6mh%L$(-!7x%W<wLucp{zL=*tYq!uT$6*QIucQD&o)AUx5P9>C9`tqQ=ophSi3v_-~)bu;UpCXfslOZ^4ak09dy4zsn_u%0-=L|pm)do=#&UdM|l9!P-?%tFvm)deqF+2fBd14%&?$O*%<#)c%0qjRG#@_!JOBXZ=YSxc<=;yH+@WRbH;<^Qse!HmZIdc9b&m4ZRthERONz!qYd9L!Q&PYhCC7wdeGI(9dD0OHUJeDoCZ+P{dCp%KmOw%)ZICbmQSh?>~+y(WOMup+{mr?6=$Ts!E5m}U3@^Wy~Xw2mve;AD9k{4z<TRpUDRRLAyr*2Dgno(z$r0l!<DebT|qv)Zt}+U3{<KrV$XyeNx8{|bokSHVNxQRlp3^Yk$SCemI9H?MybYp;gG#)7`jckqX_{-1y_Duu;gQye5x?z7@FeDjllryFH0bHx4WT<#$Zh*)VF_?4o=H~?D=@8)=g^#}whn4=j1UWSl3VXxd6+y&VAn_)qIlCIYA24ThynKV1#dUO-3`bSt<D!&#slEEXoanC-x3&wkMzmdZ-B0L@Xgl)ogxR>Win;Rt7F(Lw3D4Li6(D<x=1@CvKE7wt^m!UXzMCAqD5)Wjosjknwn99_o#?*Sn{=P7Kleh$}d3`ehiS|)EYFPq5%>Dd@Bw`KW+i<V#Rb@8lY8>Okfnv9tDQ(CC5_%O<@i3iUCW-v-f3o(?53`you@N^f9!L$Z17^xoeDv6P7Dl=h4-&PT<xv3GQJ-<$6adRKGUzUO?n5Aqr^d-Xf|dUWJi4C}teiQVi;Q7q;=O4C`8p^1dV|O-*IrIpG!|}FQO0%)_i@M8u+<tZ6Yc&B%eYp*nWs=-45pm4I`ppfy%VICcz5|xTKVRS|4Il6m^92vVL&Mo<gvE)#RO=GoQ(8>9qU-!GbD6wAbNLcqKBk~<?mQ{UweaY=M~LMaB%~olec|k0sUg=6ntfRXoR<O1|u&=9h5#~xFBs8ggC8;7r=ODqyLwVEWseic%Enc;am=grro3Yu=Jf3H1|Qkh?eQcD%9>)rr5DoAn+pa(B4**g|Q^wD&RR}ZrWXFv`z+Ae*=pLJmi+gzs92;LHW@GJw=n^o{EcPHra4Rc9Bt;(L$mA6@)tVwm<V}jwz5pgi&(|mZUg%%_cWT&sr!G9flVYb~rweG7Jr*1>cAuL9qluQd=rN(pVxAb!4Ac6PE|5t|H9}1A5i~tc1GT8wz@Snx^;yw&ee?V?o)>PzR=OgzS<9#!UB0k0=aECPyc45pVx6z~VfiYt4k%p)#w4>28Caiew1jA`g2+k{w-ZPy^3Z#|ALXV9(05El050(Xd>}$j`hAm@kqq1nwWkr==i6L{sUuF{dF?g9C1cYl5A<5Ro?GxU{bd`<`D<_$02cQOvb2(5v8Ia%2V<Xq*JvZiJO#W78R^idQ4)XlUSWnXuY>;<PdSee0fOTFVGV8M9WZ->a>0wbusGa0C4_652&F!bab+$=7hS^~nAha~0lKNc8bNLuO2UGMSx+H<TNK13Xk0{NmJnTt7D%Fhusmfg-KI%z{`~KqYefHlZj??>o@h*Dj_^Aklc`XKD5-=GcC|g=i_;G)V^28_`SaFuNENBwl0sh>SC?8E{RYcaB#Fib_k4-POS8Fx^fm;pL1S?|MR}){o!@f9^C!!Q;tn;EFCBTl`{txgn-#&bK~^1)jm0L|ZiJ=1SgG#UgSbU}Grt8cS)==gcZMO~$je;kJ@eUo4>b@N=JeT*<d6mpBA%Z(@&10K|F!K#}uK!h{)&sBByo0zoafho>UJXs_DkF^e0<6O1bi?I=R;d}t#yJklA7LXneq`7yv*lZL(ry4jl}B^N2B;<12%8B5g?J;5J)QEc$1M<xM+JOB&8JKRguRm>VpDtVUk6R$d7S3}uZ+7H;zaZR!73@)uGybree*cN$?SUQ2cd=EN6i>fc(#0}kVduqCuTdlulg?_QAI@zm{vP(R~V+KL8)<Sgk-LilFYnX|>87-7*zu0$6lZc>uI8+;9BB-kU<cWf+`LlZ;Q*lc3GzwY#n00XyFc0gPm)_we6ZZNjS@G$poO>|J53QYO+-hGrr=DEFSy$8vf6@yUnlbM#tB8MD{TNmk-z1ilB+ztqgh=aWHxm^|qT7$ap}RapuV`RG)<)zaa6ap!5=fvrPEysqEHP77N6kbNQ|FHJ5V;nb1(wboU!F-Y3i%3;QJ~baj;vUd5Q|7?9znoZ8%~M4wJV9D*5k$&!ndQ0hpHSE07sI9*<bqJp>?P;sHM+;u}N86diH|G;skX1Tp|Z*?EMg>uw(g3_>uq6HFW)^Ce}X6ET~(JJ(S(0yWcVk%H?}$F|ETD%wH+-$X+ZT-0910bG(T0?j!L@X&Ka1pM0Quq5JN5QU&9O1)IG5Qj2W0`?lZLHpyeB+)b|(ke)#5M-U{W>g2pf5G%_5z^9IKIrwRi<cynSbW_o$DGQ6DTvG>EP=8tq4tPGHPAtBick}yeWd`WI#o{XJVg<%SJ$J+I@2>UZ67mvT^YRuIH)#vniJXW&J;ZPNGX3diz){eTfPP9e%it@<jqt&lm7$go{W3Ser^A^wGJmY<gKod|_a5+UWP-D8o;Dl((xP8lkr$ZmL^Q~`cvIE=Li}`%|IWoCv1`RZx`g>Q<}(=~UXe!7?}K$Dj{5r*;PSXfi%;OHz^Wk@Si{tt6)TwM`wDL_1Sq{PADwJTa5N67nbHeT3s{b10hEl1L(N-G*opX4dknmq@+l}v(}r}^4(w6nRf1=t`8HIls{tuSUu$4nhDs4HjZ;GM;-9HhhjC{05fpn!Hle?N6$`Kl475wL|4wG)+sXmn_3x74l9CF6Dc6SMnz7S3k3Ul&woYdwQ==SSV|-#jfoP|N9##+Npmp6iPI#<lWQ)GEcozx;pl<f27h|T=zc0la(QI3viQc%JzQTn-^K9em^Ilt*(Ge1Ig7{(xF~c9~H!veWqW<bR$;wWh*x28}Im|?i-w6(ttW!87g*d<f{=Q`hd)RaYe^)T@cTq}>f0vd{th_ivZMoCH*hm%u=6Y{h-`a$~1IO4yr2}iFnM+1VoX~?XTKMDd(av=vpxS?g&_TlS(p>YD5yVZ`gRI+G9?J)I1eeE=JyGe23E|)RYpH0e^+|cVg!BmA-!I-UnU=dmd8{yxKr%{3RpdAjQF^ZgRF#4~RRPbPLO2n83}KMhF<leNKe16-%3}OUUoq&{jZXB5bd6lGN?eu06Gauxgw^Hhn$!RD+8tnxyNL}5EH*gwwXJJtuM677Y>_YI;7XE#YqK2Kt{{z-u@yI4LFnrR)v>UZ0K6d9yba}0hJ)G^=Z@*G%m-Y)oGR#VTy|V%q*TgEMPMUm{6ss-6#2LaSXacNI&f#l^CiB@8^}$!>TrZOSrs$(r)zqAyRlY?@FL!Eu2Sq7^2nLLevp*o0_-Rv<gfLtJ!J<KJizg>Ojz0aXcltp=#kLlCjY72y7{^HnXcc0c>CPzwUDK7v~Yv47em5+e9wMHqm)z*4W3=Dq;RZu{R--KwgV$3uwP4uF|*DsfI7R?d7FB+g?7H+2CV`(JwZM*{Sr(u4%U02%knLSZ}<BqGl0xPK{0k+S5Z%fRQ<b_(+VxlNF&wdP5&eKO2MxGS`U3zthfUd(IZv2u2)-CL~%#W-jja~Z>f}y_YON^H*<WKs{5H?Dy+TQX#Y1F1{~eH896MYs`9v@5VPUCpYZaj0zAg#+w9p3@kmm%B~^&GZ(qlcz`W?i`9>r<Gyu`0`$#Hmfc+$zKGKBMG}*MKJ^^ZSuZtuo)NF$8neX{A9s6~9BJ)OE*EY0w3e7NU`v9RX22%j3cPc*L7{$`vR0D>meY#5Bt?PuEy>YIMDO>XIUhSs4a;35N5B!N1{6tH7Ya^Ze;yE6dSR;c8*eub2++Ft76xW*ci8}zU$&f>}PPkMT^3BZxHeBH;$dB!vVf*_D!$K``B#F+4S%Q}sOLp94{EBx96tB%bOF|~bBU~f7sBW`7RGtBwBYD}zyMqJ0<Bw?ZDk^VELcgbaFgYSiZyWXfUePmHfIEVk80mwNM@hWigEvWtQ=()w6elE|V2MXv8AP1=gA%F4Nu5et{CDbpuiC;Y6Y7qP(I)ZtQnHeVz3$<*7v(b+EO_{z8Ks{KjoG|c?&TtKl&2@9YF#1En`VHFl**FnFTI$-RuBN3r~nP#cU{j%;4@bU15H(3D5$OF^7Vc_01aO7+^9-e^OCKIPI*rVQr)|h-f2|eETWdOM6>vpb_w4lS-l6S9<=c1sgDJXVDuxGgT7=}(yPlpN>GVY7jekyyZZ%IT`YtRho-%D;qV^NoUmSahYWxM4w`OtrYEbv+6__;m|ciIz{wQftLRVNGtbmyQMcP58vWy|Yh%&jkdOBQb8!pE$!QdTY+cR~NG|=>b;NV6BO&lh5Lk}l;pR9rPv%m70z)l}(!lA>GvIxQ{)8%a)1Jj<Z~@<pzm{AKAKX8~fV@cE4p#(-SAB&IFI;>m!Od$5Qb@kr7{+{fZW;J}Q$5?Q9_#7JxN3}67_V@~&yZy)rDUnobKI4>q+HDETVQO-hD+i^k>;&E3z=Heccs=e|2i|ke%A&hzR2dVO*U>r<SY84ke}R(`72enh??)0ZkELJrGY?O21+U86uZk?Wnr%1jo@^?;|B92cI`E5G-$8Cfor*yg{)*V@1@aq)1upN3kX{X!$Ou{!}p||+jp|$b)eP^Hq4;eJr5K^wq#t4(kCdPpOCU2s1^;IU}|hyk`DG6w?p2g1IPHp=T+W`ETny)Rbjpvk?9`6iopupzVJeTpTa_#FU<Jn`0%Q#z%ZwNjCPhTODa1Owo*sG{O1JZeQ5*;%@Mr~EmVl!H4J6ZIXons#547n>Su5-_+;wMmD{0@&o&qbm}TX2xZF2<ju_5TzZBMjb^+{qUTA)xxCp8n6-@8_fC@VD*G&ZHohOjf%?m&_E%;uIMbz6Od1Y|WkA0D5`Rf;!z^WGtXW$f9hFcTZIxoZOT_@4PP06>e>RUC8@FK(!E_QGSi00tK2nTfG*x)ae3&9Wsv8on;Odq^hKj4uGzzC?M(gfjN?B{-ph}_>nz+1!Lt0+~ghk@}DOl^{M5^f<72_V9KGE!Xz;=y)7KNQstiPXNFXSp++eZK!b;H!IHeFe>aZo|c68x$K;Ef&$D=m6D2%5@Z{`)^Gg;N5`b68cl(^9d?N(h{92%7JtWrzcUl>IvQmsaOQ-TD4eJP_j7HSCblI?mG#uqc}V%y<b);rC<c~Z5V%bJL-&L)vH2ZEYyR`34;YFfxrNzfJVJ8Fgc8K!arsobwvjTp0g1BhYMLi-No94@83p`IjtV=f~f10Gp4&0gF-K^%|3yhD|;5O!Uf=daJt9Mm?A#Zz%FVr6$U(qdSJ|MgN6g!1=0n14QY59oC*_dkuk}}T{sQbQ9xQ33r~U1&TT#rZ&V1vqUgFee|aypDK4B3Ccqcwj0Un{&||i4<6E%1UW7MVi?f?|SE}M*ft}Rgj1|FA<snAQc!3c?i<ah2O6xKEDH5II7DrM`tjqA341^reXL=$#Zsrn@%sra{mm?a#)(OzO8^z$3h?q6*Pa}dKM(u^G6v~h0r|-LwbU4t5_^@R>0??ay)}DKwRN&qd?Fyo2PEhK7g0jZ2MKdGvOR~W$STeWUB=?~T?wJKX@>d+B^_MrcZ|~e3>ejc@o(X10w_M8D?K+hV)W3ihK~jNV6rNL(3KY=f8%X=D91|!$HO=twsTU?iELHCV(39m=bp78NCj{3G&WozTP8w$B*XJ9a#HGeKve_TO<~gl#E4&9=Y+GCN0)S`#SXI5UJeEl3BuLkbCMJ0(1z&D-1pjN7Vqrv+#7zSC8?@EJgR;W-`Ma=h1K>TTpL(gLN%@r8|N39Tz!W3P2=S8vnV#!g_)5~qRM#I1-b}5?0Xv6(+6uM+)vCy{v7U!r7wkN?;to-WO8@)34*s+(v=Rr6#$jtjri#14xW-<;x3d90lbtyDIm0S8BcD|B1Ii0UFhk&Mq^J$>5Mo$CBUeOhQ8aT9p*gLHUn~14e$_gPL-E(Xka%mcQm~enXFT-I*&QXjd(+Oy@0|!~c#I5;F@{47zX1c}0__5>;FC!iDDNs02j8jm>9hhDAOn4E#uvNYbIvt~u+0f2PA0`wAdL*rrIYU|gPd{#9YP2@dW#H`>D)E<?&PB}QlJ8b(n+^;@SVbBGEC?6<s?q%&+uI9e{lY{=h38c%<nhhiF=Kr@Hi5f0^ek|>Ttql(k2wvn}MnT9!-_nb;_}x`~i-WFo&5Xjzea06W8fuCv<XhyIWOG-G9?bZnC4Sx|Uu0vZ`V`Yb(dm!=vi5&|S92zR8L!$`H{)*Ho?<iw4BxqKy^GfY8>EWf@J9QKtoFqUfOuY!I9a2eny5n@YD<^=ekJdZA%^(XhTzRMvzO#MF`8UKNBjM<u~go3!kHW5c@EyH=3}vu?G-o7cUB1;ezj5*8aThw!_)$-tO(17}l|g+I)U!HZEb7(-E8QH=qTT@J;}t~;(o&15WkrN@{<!V%%%;9Yha2?_}iYP9Zsi*q@~kzDv|5!oK73)!*MfR1dl0!Y423&C4a4{%%k!u@fY_yN(eqtSi!RL?RsITiv3P+*z>q+uLmfnKiP%!6sji(!hItuZ4Cu*L<m7pP5KWKe|!ABqVfwsTgO$IF)s<B(W#(__k0&Pf?s%;y;`YHibIWH3{%p)@2=OttB;xdR0it>S{oQ!A?%t`~SFbZSOKb-~DI>jq0_gY>zA5owbsmc?6H4$}8h>ey7ycher0Yiz;wer)Hw7Q%`z8MfecDY9%cE+F4hHC5*AG;opwL#4FMMPyHcTLZbexriG3>UCk$M&&G+*t&vPq6=-UAsctp9@UQZF!`C(N<xEzP3y?ko|dDf3L?Bofx;SEK>$;P2MtaEg+hy9EALUXK#q&A7F3>hK;W(xL=d6ifC333pst;KAwG9Wbk9Dlgjn+<_2XJNo2OGdRqJ@zq;cVZMq5eLD%Fgt+H5F|6QD*!4;!0@huY~ld?Fn7A;dXEvAmIMQyF8?RJT2Fgax$;gf?lHO9yf)hsn3!ts1R649EV8`Dl;`o_$vRSS!TVuDf&X>ULHI@rJuFm_=K|&}bvrKFnQVNbgmQXMY^FCTtEW7QH#NxNsxa)}#;8nzf0H1fTL5<$J~JKBBppHtmnK>-t*Qtip<wwOhf8d9960vNo=*I+(TW62%UQR~Bn4<n6EBT$yWsHrTx7x2-C9No!foyuBBjQg0Ki%|!sKx+KW12R-g=4snt#4y$dJZM|5}3|3XHaU+auidY%S*5$>qf!*H4BDhwJ{g`XUu4_uz*WJflw3ag_3EO8IGcqK*9@lQms930OKphAiEAjGjSkO}4uy&(fEK!wKRB?#i$5cP+`p0!uqE4qdaJW2NNLaX#us}^DXx`rNn@7)(P&Rk1JGSl!_inX;p@NRZMXMj!4+a{n8qT`~!ER#b^KY*Cz_?R#jMG~du%lbCDNcWIdN-w<q_S#**!9C>i~V*&3cF3ya!)Hw(lmiUlBP~op#fJal?h#P&{{rQwYWLBuX$4oO6JSv<d7tkpqq`|UGTYO_1b-)salc-QnfS-b6YBPdViq02-&KBF1-2Vp7aI)n4D`%i!al$^y~?qlNHpdn5xaDYL<#BxfrKbAu)*DrCD4@I>)tE2@VcJYtUY&<G_M5;VfuS&>mzOHVTzWt!$_m0Qs&$f(gEZDov6y6FlHZuqZH4csm(&!(!UK)?LA2%Vsrb)rK={WinF3Ecd06Xc}rm1-eMxU`sUBg)a=IS)J{A^m3Q&>$YZNg*G%H0psGL5vrp{AG+u~x+nj=IW;7(yXPo<@kI!`yYe2L&wtkt_Cv~>&;3+ziZ@E3PaVU2ZwKdd>ahYR<tvUxkN<Ew8sDdL3Mq8XNrfRg=q8luB*Wwx9=0c&RG>U}RQ^xqbWbbY3q7TyOh+g3C5$e8w&)lh^am9tv@)SYDc$LeuA^%ZRw(}>q|;+lcN8~?&oHCwS5bI6S)kEHC%xmt>F?cjyVuo>zk;e$!Gs6Db-5zzNJJhJmkCisU(#h_g8d=;?DL_2vFjoAt!5A5_yIWBeXz-<(@SWx_D%h<3Cg{Lv}B@<$w7_{j*ZBsJEtbc_;THD#`XnZfQubzV-eY8{It)`YWBBB+d5dtUtN;893QPLj)q~!m8+LK?MRe3>0ZN}6^R&pYstb$^Zf?b(da8?a{PQgu|4-BpBU?YM@Q8l!z4ypd1jbQP^$!Aldi~i=F&zJ@LupvNKKD!HXG2or=pGQT1t2M?-M%gZs@-KK2PcqcGC&vgAdC1?>#uBL;l%K*MF|HQ9&ju&dBa(Z<mJA_K}!YN4-Mp{0v!~jYBgOnmgIQAMJ;SH!(5M8IRGfe|K~p<wwd9{+mm=4NM&9fCf4+DPX^nCT-#go>tlpgpc&R3!o?nBrFmXRZT?FQW%K9UX=umrG9)EKAkMLSbKd~Dy*8R*0PIYYTw9m)d=VzLTfBiKP+2Oc8U{UKmyDT4xfn!Q(u)sh1<bpd`<At%O;bWrK&)k4p65`7PnZKW%-w%h(*pBgc@AgRokaI$m?>c7|i>qnk_UepbrCs)`DU*q1FzEX&l1dS;KCzWp@|TEIT)~AmVb-D|T}B)$wr_=f93m!bm;F$2fj`Zzq3!Gf={QH#LsF@5n?ts-`)x^zf=mQSO0I1TqwNAT*l;g9r@UP^b!7JiLzCU#D-bH>OQ&)i7CjGVit+L~yXJ`+jX<|77Ql`S@IPj}My}{(Qa8sTzB-XPTe;nu@E6W{Xr1Z;rA=<xqY0U2~|wax$Gxr_<SNEHItU|76-0&bdXuH*5*Kc>%w*%NCz&?qrYFU!2eY9zDQC_tP_>%)j?khq+;2WzmX31iy-g5@n&5<;+ZUtL>`lzk8khf}bz0IKjZcknA;R)w;`oIn5$f(ieQGc=xy>l1X7QE0d-4H4vzcJk`S>q9<r~;;x+nulsu-5NN_s0`%e23FUuAO<#PpU3}5wN7(MKA58c(Mk>8s>~_cBGdk)GA07Sp4_!Z}t{uO8|4&YC>D^8{Hdi$rJepAyqW&B{bT=P3*q$>eBSykMY}UqtT`4F?9w-a~gviE&jRz9QMxd~UiW?#o6m>cEL!-5hgnmavQWCn5z9Z7Xo{`5!M1x&&{E!R*Vi3_l5M(L`3^JeL;eg_Q^2@olzKMcjA3L5=GGUyOiOSj#s~kEUd3i8&-9V9DsY)!g7-n7Ave+c(Y$x2o9T%p;Fp7}J!x0)p1PA=jVJ|<I6i7A87hC#5j_<l>gw99r8~h0hn~AL-BspgW&P>m{Dli1zcrYhFS|2DJfihXN3lm2t)fK^d{X}5-J{Uhb{C{1E&VqRHN0-#hyEYd<R1bC+T#!&THS7tY^JMmP^355e`vv-*BK>Ct<JYCJFUAR^Jon=Jn5KR3y4G3#TX_DazeH_2k982NAy`MK;%qr`vp!aPBPw_mIgs7DWSn_jPaJ0$Ywy;%{2BTc-!)-%*h4GshuYdaXuB*3u}=uXSjh9hC1O>ylLu44?l2+y*83RU83m|*T9ce4bvkV6bUF?q6Cupv-(<0~NgybFc<sX=!XY-+Al4F&#Mxjtz;6w^L34o8$!0NjX_Ln0GZVZ1xPLwy*2c!<*|wglgSL3RY-X^Dkf>T)1y@g1KlU|;2xe5PCo=X#IBc+n#)zUo0+_;p0hl@f0v;q_p|Zk+s*?w*KCr`vr`9V1foG$7M%~e&#K6x|o^!^D*@@YQv7_UrAjmoE<kZ2qz%1*+g9(MdCqQ7`Kl6qXh>4NrW0KJXc6K&38;D=L45M8-Tkwye(O<rm`wr<dkIC+GMSyUH8p`P+gq{BoK>XQxah#Zl7z(@;&+61p18j6Q_x5o|Z%*rC+V)`1(jBm5V94mohc~)64d`8~)P9(fC>UdGF2-(Qbab@IGn<F6{<Nn<d`*ZZ7{vsO_&Ka?taO;!F%keENV8A?93CAB#Nl8tlB9W>XSxr7C)*x}(BM_5_20oaOaL*bRY5UPw&`S?QSQCLg@V)m+lX&L0@+^}z>G*m$+aq_DDG=5LUv>-D>sv6ABJvJcZ5aj723+LvF^D&nG51#j)?HeX9?`inpA@O6(Auw<OZrVD!LgokbZnMtaWdEEd831D^YrQTj;UNQcP$TktS<frnq`rDASFZ?;~#|N&1jAN$8JTYdGDuudquKldJx2-5xkq1pYG=MBFEGHmMbq%da#&HO&75j+Z`{CA2RCDwOriM_CCyJZj(D3<OS_*oG6V%I!{F(xhDw0R^~6Bc8Z^9*XdmhEL3Prb*L-tr8}!#Z_E4V=ixCx%%Wn>*;3beh-CnlSNm(AnPP4-u4uLB>zj7J^)qMfn(V?wfW#ySq0^|;Naw9JhHTl`@M=XPD%>PRS$DsWL?UoRAwjupCO7)DHf`Vi2Bb(hM5eIq=9<d<oPUvTuEQpA*GfrQPd5#LqIeNh2Ey^Mah47j}SuWB7n|j*Nnw618j9$>`n~yBHB8ozc36!^fFhW4pJ0i_4%bDwiZ<~4S_TcDeJ(u#ZpJtt~!OGyK^mJwU|0b+~p6Kzqw-KU5+LpJxZ@4)r?{W*w$K$Y@Xz<^M!tjO~imBdmbV^0P7eZ8VsFx;Ye}Ep5!H<T({TZE6hv${NalQPTKs+RO@WeGMGwf29wwy#xwxbX6Yhqd#`Ys=p|j}AXByc(W#@SYGc1`2=iH_cG@hfAg5ibqzf57vUZh7ZsUDC1>$@yiY<6fphZBno*ymbSyB+NjeJ)ceP<4lDs$JoUW79hEz8NwRxqu>NtFRfM#L>KH?{{4=B%bn_R<sr_r+I1%pDp0=|vC}LkD6qSKY!*-Rnsliqa#tVG=OS5DlgHJZrzgFz&#OI^N4opD?g__GaM*YOT6PqRYV2j5DPuNz}(z5+g&Aj`bn^RMho@oF}Br=#PKEH!8>asJ9S91);=l<2W)TmmC>#W@uISl#BY8z%ict01>zdlvnL6LL|gNBm6U@$o+481SGceWgnLa>(PKew_o(m=h3N>O^Yd;Zazyuwac09_6uBSo^Iu}4_!+JX4@H&XJ>$M1bFk1#+*3#F-2OO>D_62#}E9VVf@ql)W3?_Z{IMM0;ti5&O^NmD%H!RQxez_U90~}NaoBY?mrUN`Gpvt<@~LXOXyOW+c8tQu1DdqJQz<HD4NqM#g~6^x=_ONvqJ34b`+i>$(PT;V^+1wPiNcTZj<hUSx!18MVqS?sLy42n%)^6$#h5o1PkH(hgYlr3FJYM+f21HyH8$HV~1st_eFic?#*;SkBUw9?S^q~g2&}<Bc7E}L%Ad^P-$hibh@sBA5$?cBbv=VG@D9;bPqy{`ChzSORXFzqT})v>M*fz4ej(``$fuhDfN&tiktDY0K;d#mfuYNBm`sIEqD0K0|UL04csU+<?q1IWkET49AsVCEyZ9|vgm3i8q16zWfKZaYI%d3kdqNdi+sf>F@;#1MvqhiBv1#{xMJp>x_#;~*3Y$}z<|7tDLB$xb(vveE~O6IM!1;VAyU-@UKJ7BlKI7mG<JNohQB#cR4^pCWLd8pQ<K$LM&Pw5C!1NX)VARsl<W_Du5gMsVk47n%dE4t>)Y}YU>3?OzOf2Lu^5ZjRXIP^82pZ<M@A>@veh&ap(5aHMxdObsS=$o^K$rSX0jU#Nk!v%?}judv2Qq&Lf?OBMdFHH3h>?Zqy7bubiIFi=Fd70U(ABPdTW!a+m<F|jj?6yF_hX^%qy;cuyf-k%S!-*7W@s89zp7g0hfPwTWYxj6YYXL(hDm0`_)wY39TzQcv>lipB;FM&Y7++$Vw=G;<D&uMQl+hLJ_$O`q16zH1@>K?vp}n{zVOSfm#WU45>6dOD>6Ry^)3xl}q-&Z2luPF9mmjaCGpi$J=ViM9`8YA9Dkg3#h7?LhEnuS(2v$U{>Z*IOInZToexz0NU_<Utk)?40GvBTxZ}#p)DZ*9^$ZIg9)yLh_Y;2sLbx!GjmN%3xqC|UcJxofC-^AiL6heglN@goki@hHU8WYvFWlqF>0JASwGBept;_<K+f+A{r2g6cVUO5<@)%}5WFeAGRXO5UYyi^CJADj)02Qk-GGZhp5pVV^c6ThsL>$59hLHPi*HeDLm5KMd?NFft1BSZ;i(QrSmJa@C{l|kZ=AwYJS-(rj>xs#pq3sf`x__yKhNR_KzvBEBz^f?Osg`B)v30D#D_fL`BGV3j3&Y;Fcj+43Xe84J_o%uiGrd&c)dz8nx935Fx}@0u8-b5M6-m+4R5ph_U)p@ejC4hbPO&itRYaOg1?`~Gys4b+qV`Liyw~wk1ZuzlR)UCkQmm(Q>=X`B7$cKavln5Qx*Jw{#s5@Bow#xVHYSLZx9cYNd-wcx{r0^VeC-XKYUZZo8u{PtXCFMguTZri6N;Pt8+F0v+j4zB;EeodU@m4Ktt?tdY;waaL^LrL3;dbD$~|*s|bC#mE5#T*(z-23V`YtVLpd!^umpm$&#2jDaBsTRzkF=Vr}t+GAHGEIuhe-@p@Wb<Akz!k6K~5Y;gCd+~WfvPE20v9IXgh(Xv<7tbo{E>k#PJm_DYgr$=!Kla^|4Ge|Gk1tZpVEd#tmg+)VZ-75zx;4Y-L9G}hRzGL>{A&-uM{R`vj@ed*%9GoJRhglUp{BZ-yl53AKu?ZTfscND>7*Y???fSQ*0+Fwm*&dw}`k&|{$WIDBTCp6VEqSlSz{2V%v3{Q@8(1yq`B8EBq7Gp7wGayZqiIe&9|8^g%)^BUJLTN|*Z8ik9?vl_6+P$mFY&Xr=vz5jo0ewxtOsCy-eKj~;xLsAZTT*RA`NDi$N>Asqpg~w@bBpKEw-;49k*buSm4&4rHyW0g{me0)qES9bk(czFlHI*4W#Pla7uOVyJ6J%@r?s1GTlkE=OYBKqk|GQ;SW<@=vWwXPIFv?FJHApQHL5E?1(T{5fUj}fW6yUrk8x_ym|o-%rcy*6{zhuIWpjyC$^|fs>^F8io8FgpwCFUG%8V4uNA?6CKBm}R3e2ZT+aJ$Sf5JN`H3n~*Y^Lk-ig%#ESi~1wYLT`1Eio-AGU-PEo=-XTBhk+A0d>NYC-5f8s<ah>P?Wif5p=lOx9`(T?tU4h!iro;j-(YPu3>#y9g9Ck*sr=f_wXb8?1DF=fOhNQF3pXF*-v8=fcq~Ky9-GYe(FEPEHf4b$eA^XS>Zt`UZTqljSa+bnGwt4G6Ac{7yls9tJ%)W6e~BVKX?F1>9K6ACMtI_>m%o!>xja)uR&}$Tg8?#{Ty!wQf;Qv<`PtWtE%z2@(}C{|J~{7p}d0u8Yns<k=snkoDzyM4KJoXgFEd$YSNj4O0mlE!d&O5mH8m%pb(=QW|%KG(`;0X;a6-uFRH0h~Fw32;B#o3b_CvxFTf@xpTA|k?p)0V6qgBe>#CVG4cbhV^LaqQYL~PQ7@$g+`S)r@&C63aYY+LoTE-K+Q=qnxQ|iO9i7)Qr8gc^&(JQCK7$YaPjV+I1F8OfuCp4AAbbQ3-%b{ZufgR+n4F9rwP4iXSYGcz7JV*1MVt0MK7*7$WUBp}Pgt2FedbE>T#=D)y9vh@bp@g9sv<<a7~c!uaKTo$1KW0;)Ij`9B9pu!!ySwwJUA6Q39UTI{Xlg?I8uQd;oDavj_N(JN6@)C)~EuH{&fI{31Iym8Q?EU<NL~o-+=1dMDa<Y<R#QCg1gv3sa+2kDslJ2o#hqECbqL;4JC0xOO+=uLBt7F%-hld{2<-&gwZiAFg!du-iGDL!-Z2lpg#HxakjmKo%|E0J$ZCoEd({{`z=Ju+uvk|D}-n-9F&(YhL0R#0Q3WaO2=FQljm@6`Y+qE$E~*<tn_QixAAE3x?OHPYiDiz37N0_N+BMzGW&}&`qV6f#L7}h@OiIKC$;1@=z)!d1G&oZ#Ro(oEYu7G4ThVwoKkNoC8PxxDJce2kjV3-oSi@e{S^;f*$4-w>9bHPJDK_0Dl-A2POWR{=0#jDwWLwTUMMmVje9Z$k#UCCivK#JJ<gXvLd*RuA~>2n*j*;-cTOb!2&*s<87b|m$ZGZiG{+)E+@fwT$K3A=1+_GC>I#a~O<}H6&rU2tNTfTfc^s|mYCfh!)d74*&djBzC10<yVFXkP0wOL+NB2Ja8N54@F2N1dfbIdfA-ZntDbgS;vw*hNnGAXkIxJb-w3@CCoCFcPhCBj=4<F|SeSu>>GaD9V70#iZ_b6{B@b5owuKGd&v8LzSzBsR&3&C?w=nX(vWh#+KsFule%1m%vKnL_D2ShoE-JK{uEaC<GAm61y_{F0?XAKv>8s;D1Uybd`PAEL8b+H`jp>nZJ6XM=mMXWWcSvRV}4pU8*;H(87n`oU2r^EmRE$P}^0Gk5t3?FGtnUP->@`Me?&pS0`AB-?<;}+nl$NtoFx_I^(zCzgIhQJf+tXJ7Ivf$DsG)hkbqhUNFbZ<gpg|0QeFF<$Xe|}5Wso{vG(~zk!tm+=aL1oy`6;7d&*vAFYgAOaC^dz$K-NohB$#yn3p=H$+DXJWon+1bF42?;E7>*PCA}p%8gBjDR>(|QHA5ak4YWw>QgE7*lKFon_*Hyf^?)ohq`s0-}6aZQkL|*(lo8~uj*ipWYquLc1Dn(I?r4326s?JjKA@$cQD|b-K8CZv8mU236FAr%=G<sDZ5_??Zj0{_~HsP7-3XxCRkbLOIt9?;Wa1lU}faB?On10|99n`7pz?I1~XIMBP8`zCmt`^|RDjlo0U*<J)3*WHOzHCzI4a<<RuUk%3mOKF4a2x)uPcN7r6BGWcp<6V<LS(-kJK)B(fAV)&msl#rm^9Q}1dL;2VfMsLb_)%Wwqi7tH(nuui~=e!P;j?v7;Clvf*b=h&h@)Bud&AQqKZZfAqBaNu4+^Ar>T&L8LmL_dvvx4VKi?#I!NCT;2P2zs84JY#_z1AY1C&C71<n_nKVHDV2(LqT~3+7FCZieMq8zUehiNkq$`r$*qjmZmSOICPa^CzIwTgpi~woJ-;yJg;#h6IER3ALVs&fQ*mO<d;1MtD(NAOvkUg>DefSX2acLDL<p<^Qww<tm>7M9|#r54h>io7u))|<{7b=mca89|r>_cJiv@&n9whW=X`FWSGWLBAycAhzof!rt+CH>fZ*|Q~oD`(_+80WG18n0N0(n<&LR;8X;{rT&k#*i;OLzvQUagi$VJo}uF-Nvp#`Ya!XS!jX+HrRgNL|ubgoSo>%9^pC!d&EXep9jj$iqad}I4-sC^U|pA6b?nyP_mL3;Hn-J`uD!tVgWBPoi;Q$&zeM%F7{xlhZ#`>Zq3`)uo`k0FK<Z+%k+gspw_XWG{dLsBwj;{#ZjT2>Rn1_TPTz(T(g3T7mycBz~;LDgmFYMcpzqd7Mrsgh5R^!$`=g@0cn2awUH9Ijk?iX$(Ta+*@poyVSb1QxI0Z{bgAo|xZ-Ey3W2QglmL1=(;~osGB7|rBb0SVyPB*A18Jjo^2zeLQ+~La$wz}y4B0ud*2p+jX8NO2AO`0eEMEY3v9KASp>KbAXj|g$^`o?xIcS{S=6NIMC4*Uk61LM>ah-Tc6SdU8Uo46Z0U{M6RfPVAJX3tnBjIR6Uy#KHBk?KAXW=QC(sLGloE>VCV&or85_JE3qD=HhB%j#_&V+-c-1r#xb{`S#6swjs7#?`KIJfg^N`^MNW~ct3gT*(pAa5%9t}LA+fR`Y@?Kt^r@XFv$PxD4g|4OC?x(m5XT`tJ>jb#-vP>tl(V_$1h=%NA6`N5zGu8funk(+J7D$wfSuBzbhAoOW3MHR#rH2P>gP3mZvk-k(7)KXJTYS=RWG4r9%$bKdTxb}2LahR)kPN>_DMUnp*$}~kgh>)fdS1jV}H9rLmaqOD*2>|lBm=B(~lf>mV#88H%(Im(a#k>pLF9m{SgLDmPHSYzR%yP4Axdd7iR#q&F*SPigW)@Zq8U-oZ#=s<|5#0#q+7nV#rQQ9I)tg6@xaY7Jg_$I7PA^UZ9h)??sFLBn7z!N9x733A$p55UT;&j#266VYCMssFZGd`V0aUL74gi!lmNYmr2?}cOc}iNW$1x8akSs@t^~8mdM?v`6)$;8EXv<Iv^7eNab{rn0Xv6{Y8<Pz<cU(-Uni@PWARFs`p!i@OUp8)dTHh&WPWSCal7cHD4IYNrj6}#B>y%g`nhBPymNnV+BelwQO@!X=8^`6YZ=N6xrC3_jJw+9yloV{}J~tZtltVL<RafYCABfJxj%v2s&E3NNQc#Wbgwil+0gdD;gF`(j<F@ci`QJ)3aM?w`ow<`ulr$>cLYeJvg4;E04sJmU$nEdb;RD#egP9*8K|s)RuR{~Rsom9Of?IrGe*k6QY~efw=y3KA0GdUg^G{M^!-*`y*X~!~ri3S9c5y@l&NjMYaAxdAF`J6jKv<@ZbdXioBy#$W-%e4c96u(P)dw_U*7$M4Tugb?ja*yZ1eh+8vH^p4y2zpmDi1?pp{?-_)ouTnUdr4xwFa?<2}_||d$D}PDJ}u$w%5WEqS6WJ*!p=m<T0S!-nzu2ZA?+y?6|P{mTl96KKXgWA})`ITWxwg!+t@waUidDSDnl-loCJ~q?FV+Lkai{39!)puqkg*o}VtiMhAlUC~8{TARaBw<v!6&on_YxQf{)liJs<Z=g&yR@(JHD0)P*3$r85;DVZY&e^hf{sN$$*1k^GGd$;DPP*w2HcJqK|lrI@LZ^=F7!0%>i;X)?({jvHi#m2NPFdoO1$D~3mXi|NUb1q&Pw=eA!7@%j@Lw9DWIqZEhqnI7-pdwQK9SBoe8X+#0UkCGWTc0zRc8Zf9b6kgjCN1!O*sbpfu`@lOqR{rHAzV}8i4{dc!@tRK@IAa(m}XSeIThtgG8M|?_$+t`mmF+(()^)8MU!QLJtN-v&<Of-$6DhGD8uiET%ePz&`P%Bzwr1FjR?4pvZbc$X+n0C=a!n6hr@7yDY5~xRU{*;UNFZy#!=eqzmdbVzt~ghl*66cGa)zl@#P3Jy;=N)%&C44%13l6vrC_>Q=D!Cy>>2!CS9DA#H!|Zf^MXVg^_nP?1vq+X0XZNI%|+s3E%pT0gA;emP)k0<wg;Vi=cTEypSK40bhurYLg0d?$xkb6ca&zB{t$={kX`3^JM~iFT%YO{r~-B(iYi4Bw^Ex)>}BI+hotC9k2%_NYQ;d*oN@_eI*j0uG_IVuHZ`AR>!5f&%k_E)Ey>SrLxjjXk4{9E!j>MGpf;7meA2in23wayo=U*KO6QXU3tb|NnPRv6M3J%z555+$r_PxkzSkH$I*KGT-{OH2gM2bHDtf&4Y!5^h-pl=?kHh(-18kx>)m>~bwW}pnza*kwNDYSA|{0XC6F8gpifCgF_*H+=^6|ma5s0Kz$sHY<D<RU^hl$Gf5qcvabgk|HZJ>dUx2o!r}$-iipVGu9s-V0l*}>8>L8FVR_$qYyxa;|_hq7dHEn=dV-ot2iG);kH^^I_Zx5AD1{lA~+{*<2YM>0+pm>V%QcaA3s`maDMxXSzD)3QqPrNr3^a1>zbZDwvAA<LR{E$;O`&o<v1`m+PGRGj(kdOClM52o6MV%kD`%xnZ{g5w~6jg4&&7tJ84iXStsGTSt{*Z=1-y#tq@S~jiaOidic$@|`(9{8r(QIMgeU5m*H4j=XWYF-Q2%qs()#!IBC@O<u%Ain0ASTe=t{Kw;waCC=$%SF#Pc)0tYa63S@F%t<vl^e|B8oVGWoD{01D1xym<;@z@>&lZfSwhIlPno{FO-Oie#oT8f4ZLbwU!R~kr?}yNKU{Ae{a1%{CZvIB0FoiuDdkr8}4o-2E^eZVhvGlx>m2Oxnp47^sJO*{)I2AyZ*x`tHA@ye<siYlFERO>5n=b|2fLtmZpqDwQXX+`gRG0?5u1F;Ac^cI)TR>uRN740oj7ui047->nifZ#d}4Y2hCn96SSbl0MFgSx+1L7Kz>~`tj*AUToG|ay196PM4uA&djM#=NY-H9I|5b*)Q-5fXFPo*otE9GbA~_YxFeM;SPg)?UHmi>7F|wH30Yz#>1<M1c_;&}7h{d&b%uvp$o6TbL)fXpLBOhE#QZZ4^HH`|PnEe56_G(<=Z5kJHyXyJc8IgkiR?W)>yX#O(@{Wk5iy}8Fp4^))*f{aDsLWq8!n?aMetG~YdF10`R7;hvN8MQ&@li15a-sxIEofTf(}lDl{mtyyvs-_hZxKIxDnbX9C@8+$SmeL;K6lY<5M+1CU1Q0dh@ib$;vi~+HusKxyIcfr!)mA6}XeW>jwj|6!?H(&RWuFcu3|txWv)Jd8@QVkW?|D@?AK2fX=?`xfKS3p}zobhLo1kKR{V?e#nBEuqc$(f65X!!XVWm+3d~RdsM9pd*jKiLPG|j_@%H&=x>;DKDxZ-UBgM!qRn2obNcBcsR>>+NV=q3QMJ(^l_-oKJhO!P2!#OSC&>|k-j3fyj{=Oq0qiBwvm>ep8nOo)z-~an;b-ockziejpEy7wCwI$$arz^r)V1K2e8@v|Q7lH6;qyOaBeqTXyw~@Gv1x{1kY8y!{W+M%(eD2vHdFwY51RiC&@`1~h4Z*=akUN^BRQCrrLn{19+*y;qBKApu=9$do67|bhsc^v9fl~Oc(y^25rLt@laFG0A6*v7LSY|wR>FgG_`8wz$D-bOns9i5@pe%562A7!(~ellZ^ox&FI^^~#B^ZYi8TcZM<iZ9o68im5GuvWHc9CQ+fYbB515cg8{sRMFL(=SXAm+17L;<z=f>r@52XDBdUD`Kz@v2<yd&!>mZ5SK2r`9|V}UH;g4l!3(7{7cqCI?Gren8X|4)ll>#F^c+v?QRy^B}nM2aX$B4_UkR~v|cpgJA0zJ+dgrYuy=Glji^7m9F5wkf*7p)~-?jDsr}p&q=#boM_A^#XZIsi~I>dXS{I<|5%-L*dZUv2=Q`hq9*-BxQWIcOntup1O1B#X=YQX2f%LM@wA<|NhIm(aq)qGWLmXHTYyC)D*245?BmN8><Oxov@A*vEMY}rL4R2S2=LDvnzp2<$w{A<SEyc3oMSeRsST%gyr)J(&R~6{Qh=R&nLDVds`7iN?^?Ig|nGMo$g#g-NcRM|8~6`ta?^a$F(~^w?l5`I5P%Py$u^!SX69i#ciT#M6|(|xCX?c$0isZML0V6$rMHxG7nfh*#!H%uTdmpCkaF?ep9WL6kNaCV-5x*Vb%Q=oU+L=8Xn=;{DI<*fh5yqGf45uIzwjbkVx0z(p+l3LfOSbB?2h>V))?<@wyppgxI%atUGNa?+{ABrmV@0!Z1s#AiPFmXY9PDQ;5*b0@#>d81oYBhK-aFPBY-$_Iu5YvuI9w+108mh2fMTd1sl};a8<uj^PUT66P)+7(O8^@Umu|ef!tDr`S>t%IgB&tyhMlF?2=;ro%DzrGxslUvir@Av3!JhL<HIDeM;{Gb?iTTOvM+Z2!nX3tVGHLC#RT{!kIL#V<u9)8^m02}=0l7R7!()IKompDEc*3k*)IiReapqEAJeRwSl0yqFP&JT=2EO0phQXm1ra?}8Bdt>ydq@ZTemgTW^|Owg^fn$l)ooqgX1f9oHN61!1s`RCL^RNkHzzf+D4Kbl99;DQxB4V89+vY<Vr{W0y98*X*6>I$2nEdELP({k{(vpUBS^@~Eau!>=BZjPtUwgHt<kcl-}yQLBWGx5@=JD`;As|Y%!LDrSh#)sLJ497hO0rQm^Q428KdCsOG4Pu4(rB^ehA_BXY0Tt6Vi^K*HAE{$K&|?4vgB{09jim_)a}GP;5h$FSCNBV<5J>~>+tHk`)ocl&H9?_frGE#px^$fprC$xgG)5Y^k!P&vyNFKx_b>V~MeP<9Ge`dP0_C$$=wjL@v~sGhTRKBYN1<>~dj5h7-8V)Dxk(q=%MeOc6T-x5F-0gUSK@J2ji)hYsog}~tp0WZuGrrOB9abG>fHn(H3uiH#8!pkyPdf)0Zdi3@da`dkLN@=s65nEWvW|DO`%=bsB(IeXO$jaokoQH_&<kq6-~O7bdBQW5i9=a&*j*p1|wYzZ@}mwSj(lu;qWy`uY|(H<VJ2BC2{>3>Z;l0FzI>7-mPHMEwDHh`<up~VavYG-4C>~Ng1eD(Lm~=`F9vi>%mf9NzddB;9uy?HvzvN>7O?oY9A<aSyr6iY(x~jQNtLug&>zsA!G%(or{}wJ@n`_Nlo^Do?cS+<GdMQ5861rK$N&=)b>muJ_JWt?xj1`wD1D!@GHw!F(&18RF91{*}qPoK|sZjM1y9t1ix&;{8vu}aK5t{o(c^yytwco?^sT=;iv@`MQ&lcgI71&T5ufo<~NfVX+MFQ|LS@y&r!Hx_$Y~p8P`77<CTe|^6e5+EIl7%|4#DsE6N=1T0<v<$&?KO;ZhlRt=J~Yn=8#Gr?&dad1pw%_OQq+*B^S;JY3nYU6B{wduW^iVQ0cj5X*6kQ3FUvjn0*>c?B*$h{JN%*HA@gDtR*_=bu2O7jb3;<pdKZb6@!B>cqII`Z925I6Q^~Rl?@JG~~{LZ9Iesip>bkGmWoFQjT1fYhs$#9<;}Sbb^ZCvM3=St10tM((%O|2FD4txsB7{uGyF)fyspTS#bbd+?fIv(1)lN9Js+^2$G70EC6JUc?Ok-Vu0-&u_R%7ySyt;{osN60^At2&D#N)QQ|+Oih{zUARs6lF<?@9nULKLv+p2>nxQ!uV(Wf`U?Ghx?c=U3{wbOk0y~1ca7J`DrpHo|I-<R<PoS<phKPNbXhdj(?k*A@wG`-Gz0ThyJie)9d(A*M=ofM+C6wdhPXKNjx9W><E;oS-Hs&=iB|xYL;jg?lGzY**vtjt>zE(Uy=LHE7th#J%ezooLajS(0dC4<z_XdP&i@sMHYslZ?e3@XYjgu1*vw1Q=3Tp^MH0(aBVZ;RWxldtsHh5qGA?oWG0YL>We``I~1&Zh=P5!4ST^lWk4|2$Yh75>AfT^4K-GnmyWxnsn^fzq>(0M{Pxn(K+g+lB5wUdM}c8F_UM6PN2{uq=cK>WV}y)%>;Ig9D;8JK4UB4zZ#po>u0*MEQg*}f`yD-*ehFZ3X#d)mK?%K+T4<>&{DMP!j!L+hl-&9Xv`R7Qo`&HcJgLN_#GzWT7(8C!I7c$lbK^+C^%{f3*B$w_U}Et{n?CJhyW!Ox`v)a2t2&6Xn22dVs`<i~$HBc_bM!&AMw=X@f}%rKZ)r`?ec2!Zprz3|k_o!0$5eBzC9@TY;@)yk!UneKnOd)UMatfofaOsV&TfCL;(DmJPu@~(?*HkboR-`T-{%C6k%emi5<s%1Dc6NfWMcoJ$=?*6Cn8<W9BC$yq3&pQ+KEPcp-kQjKE2kZb@lsO<->DA^Q<f(_&^v>Onm)~0&uo~EjRiCnO9F7cs*V%@=f2)1;3aH{lHQ1Em<07JZCwk)3XzyftP{6ZKt$yN+OCUBHrYjgwMvE|l@`^<54E5&9xQWIea|I4JM?zcHU1xcsC?X?C8>*{SBJd%U*W@0$8ndQidHo0_)1#*-mS8Tfja6P)ut1p=!=etPZN}Vi?*{`EZhJ{MH`nSXe5B7o1kN+Ed-WVJWpy3w?yyb~d{Ph<>kV1MA!C^ZqmB&ZSKOlO)czU=_j%{YU9U5Dw3T$fJYWM>8*4QDRF=0|6h}ad!s@AMOI0{Y8RG#4`4tWaGS>kU9^>kRi7eq(Iy<ni)Yikep6P}(QkyAFQ{cVcF6?+uQ1xwJZ&-mB;c-EXcf&OG$|GAo4;bQGIj3l_$F2i0XZi3m(;p`fEX*fR?<9YQkP(zOKVO*yQY)U$@Q%qMhxU8cU(ggAdcK!dmQ!rOBux|HW+nq#FGOvGf+occ4CC0&XfP!V8siz=cRyIQPVZ90l?_0~L5e$p^y~>cH1tqSVNZdWR;+<|o$Hvk!@n}J0x+E=SV1NHka$XM%?4w^h;Wi_9b_e$`nuR6iC=%O+blT5zYm8{;A7GM`CPz&jO~anRBUc#qyC$182)>WG43;!z}&^@T&3UMd~$Db7B3<<bS3*Az4Q-umm&u$R`8%Ah$PDq`@8MaXcCS1N*X~}g<*$m`E1z*(n~IyL=S-2eaAQ2n80TveuNAX6BY$1ysdc|a++NsYH+&%*6FUW4pX$iP<m?=6d+RJRmdz=dmxmUmxjGGEojNq{L?X~H=>Cze?W&gOCBM^S{FHZE*}%AFQ0yCnChHBVz(6+@;iZwJ8MfKp4jc!jG_o@!++ekdISzGqEyF>M7$Ot!-<nn1u(o-<r__Nh`&$34O+w{L5anoHyvTZAE_<lb3a72OsPXwBC~8eG8}BUtmBv<sYq|%;fad6M%1pV-y`vv>1@S8;XgN!mGEFGY3EjQ{_60bA5Rqp6Wkd?2bW$%Jgtf9liUVs&<;r(@@9~MLqra<p0dIkAVbki2`NOhU>94XeEk6yvyojYhSkiqzyjFlv)TIDbr$;=Si741p4aOY5wDL}C0|IBTr}Q*Cf&MR9C25JJuSQHViA-PJ1(Nj#LiK>U#%{s=RyRhm<uWf*-1+>L!7sp^N?IH)<(#nHgSkx{~Ye~)xroc>P0gNLK~4G0y2KVNy52de4S?Q;lq*O74TxGNvGGV)Ts|gPrQ%K$`*ZJXD1D*VaRp}4V2t3=M9m}Ydpb4sqOK(MV*!=G+p8Gd(f@zEv;fMCjh{$jC3o~BY^UFP@4Q$1)SV~${2!bUlCMc2$u?VG&@6=67cd#+fLTNoyFB4g_qyfXpr;Rbc`rZT2|A1_V%AFbgG9w>W|1>ENmePy#5U0wQ({My(syr-cB0=xo-{IQt3#n;duhw3L#v+P7*L`0{PoAtq<4xi6c`K7qNKyJC)?L1(y%d)T0El4#8oKWVaV^h&cP&UPF7w+`v|%iVV1-LB;;4s=K;?o?%Yvc@&$DrRS|BQKlNjE;$NcmY`yT7-gyqQl=@?7X#H243e8yN)Qv0%CA!e3mAmQtsX`N%xB5Yk5j7oMj(BTDe|kTHevUu31J*sY#$`zqavGew{g%GP$DJ8xf7?YPi7{-S89mviwq+nHo>*;_yM(cwIDo3tN7cS)+O}zXGivY@gM@xZlCyoxgDlvdqW3;Ae#ZpP3I!kY0yPuW*Hd|8>&~%KktAR*Og7cnu&KgjzHwmGfs&L*+%97O|JIwAhr1Ps27GMAyn7`jha%s`5ClG)vt_M`$4!`-Z%p{$%;@r;uQ27TRxGhkC0X7S1ZugQvD8#V4dUVuEL_9zG?#&tJ{ADqm)&(>0Gk(xYP~x+dO0@Obsp=I=((%h6?^x0j%FD(^9;D|B$fl77}^vaizQHPcaWWu@wfv<5<4J{7D5#dLe2B%3wE(4llD|;}(!uZPb(EWG7Yj29FSg#-4%CM_EyHEmwj?)+Q<luhSrGJ|LYR&xp{rUS=Fo1E#QDOvn1QV;SUAxQnJ7ncm(9B(eRJx$Y`s-8`V%oegO4oJ>8FxJKYZmloJSFJ;-BaS6*mCSu~6B{5H8<*Z(oAmOi}8d;|<D$o1HBZh;jZsye&v0g-B%blxK$r6q@mWB6f8T6O-eSs9telnknqt-N>?E*^{b!}@WyW@>VUQba(Co2I4?URBGn+t;GdPwlYzvBb=<e=_~eIs{OJ;iYqvbw845w6F~-n&^%m$Lg=VL{ODQZS;q7CSIfFB7M%Uy%3|G`vQH>z1bQGw6=_FQShz$Ag+RI>j&jTY5Y&ucdKWod)SDyCCF;MM)sqP+1qDE2&zqsQ}Af#rsD*&fez)qIeJ7ZjF9xYj32G&6hYY(o{}&z;)|o2?d6!{ilSwaK4!oreC?ku#w%kVD6P_(`DFR&WVffjObk%AL)o-`}t+k*hPogo;%0ELyhFXyTHqst^*b0N#bN<iJfvD&UCWBw`4Ck-TM()FEQdeLkt8<CX@0m&g#hr3Pxz)gC@%Qcdt>S4!&x)myg*aGd(hFJ2{LDI4?9$bsM_`NB}FHyPCe~L#=kr*kY(&$9Rl-W^eqQ!_9O2M<`EZgnFKp<<}C_d@A<U_lC6nl$}Bbc(YioX?;Ts^E^w);tB(JSZS`(A+`;Yn~O>07-P^}gyI~<At=yaKvu-WRP@^nS4!+IXI}2w<X04F^5Ge}-j8PizG_^QMgBsdCB;bCE{iydMC3XFyD{n`%MJ&GYw7V&Ug+;0JI>R0k{MB9O_{;0MBav+!Dc76<3czSX-YAmE}c$F7sX-;rhSXMZ~)U8b9*8a!D6I)0-M%01hJoI3gm%#F|7y^@#oGDX4ManUN|y}Efn~-zp?gl<naeKn^M4W5Zv$of-=!>+VK}2FE{T+<_^UpPF7SCV88W1PJY~*zZ-B$M^t@n9`OUO&&x*e;JWkA?75oE7h_k{#W_&HQoE#MKxeerFaiyAF_+#d?s4<2^GDMU8*kYg1#_aUnfpazF^V?ZU2VC(xM!iZl$5`C5V%USKyOl&pG`rAQq>V}3|Q6Srb8QYOby8QY&v*v_nDcTrY&kEdbsugk5XnXvv`mp&K15wBilrcWts;}g_2z+N>AB^NVQIFi$o}Jof8tjIoI*G#TFPHekIj{?nD(p+9mLXPmEm#Z*c>AXUL`bfN7E#IZI_XMCZb6;O7#y>E!tGjqp1lC9=?l$%At83L#GRk{hAYL06H@-ww+qPBi`GEWox;qAlZfq*Zk1c-eN7=0vsIHh={PM<d4{c}`*tUJgOrX+;nb4I-5*;nWVB(l!A5?*0aPA{u<b*sx%-5Vusr9Q3HcddTn3)CH_8dZ`Z3;zI*<bM^(g&!Ebp3)xql*T4<>3v}Kx#6TQ?lzq?Gt3UexHZ(#^oypX3vCGb#@TOGT@wBC7B0~%ha%!KBwW*dyJ%XJBY9>o@1f$Hw`q`^|__5;dAX8Tb0B=YP`PGLe1GuRo*(tn?4#XsxZx9MS;RC|v-hCI6cpLx7feB$yT-szY4TP#@TheK$iCo-*o*HIoFj_pfloG;`1V%a#N+iDC8`V+)pRR&|&egiUH#&es#U+C*B*BN9&gca+;cXh9-4|E#1(-zKZ@r1_pYsQ+;Xqk`3hJhyLJIQN-EG<7WYk#~oCF@tMybd0;!DHi%iw0-DHRI}2@{wnlf^pCROkWu2MlEOXr%_is-37jcoV5Z@t2LIzUp76-e!3g&=XzK&ffgX{J#UiA+ML3Idk7c#C8=nyCoE@5<J@KxvK@SctrhP&0i3{idvVF3c;cPa6AzFJrR9qZHlv8%@!3B1j_UtK=dJ6w?MpO=B~cQDGXpttX)LfRBo}A?x;xTWmQ6NNpwbSz11f-QuH$wvWS<(4D52KCG2N6W0=5b3PVPV*9Y<_CQu8`rYNOJ741DiM#IEYu3SK>u?0$vKx0@gY1cs9R1euUsv&?DXE8&^R>2rdH^Dc!H1w@N{&;tN-dV+?dG?@?%+DxP7}go>&V)nlY*dM2@CuO?>S|2J-ruD{E@30uxM>A7KoR>Hk2t(Kxqvhupi{l^y9*-#_#-s5IwR%D`u=`r1l}JrCG!KdT3+q&Hk80o_s<>QZCQyMI%39VXt$f8H2(z;-u{Ad7URr45?jAA<+{xDG{h3PmK8(5Vv&XChLFCFbY$IMm;5z0)MK|XJ~ECZUqeGM_DPb<ksV!PTXUPB5FfRNS$nNjYo3{49#!$%p{T%d^7*S&C>CONI*OH2e;3N>C+?;d%}<;$=^MMQ-p4s{Wm&j^@)r(JY)edE6ctC(XG%G5jty;r9P%Gq3MHniE2dL%$2SPY1NRi2Qg+;!DiI1oM}3PTg5(#jD2&{#(9;oq1S~4Qf-S1_hEkHA#{nrxb%*+XzR>git1}2GHzKQ!{|={Opt)EXb>xQPdvaq7d7b-%=Qo5%PXS4m?<|D#;-s|sjz$ruaiAVJb;C?`fIZX0tUGmymmDuUu>8|yRY{tcz7C5MMRW0pMMKl({mmS3BNJJ-K&}QM_GF$L+BTH7wDYXMet#6XdWiaQ<-;Y^)dy1EdMwdVzgk8+z#S9CW#_yXI$V%aNlW;5J1fal(k(mB>cRm%DVE9-cTo>Puz74~DzcG1DCLJQg-$mhnpFZ8>-{t~1tG2es~Eg5VjT=1b>!i%X8Z#CV=4ejMd=N94sh(10z0-KG`&z%(8bzNLcsS767)F8K}#-AN`;<-Tz+2w$r7tRf)fmnhbD7LEc>`8#KFB<g|DnM&-m4Vx%j`dFC(UcjEd4P@IJ<_LxI+ylu3za-BS$$(oTSfa$EYK-r0qgUzAxXH!h@dLrBHQQwzZ3n!Vr4AJyhh5zz-@#%!}NxQZz}LyVpUn^fGrN)^0E=<4COWe<R-Z?`T)+npIVKj8(xTU0Cv$G^z2Fgx=P7f&XzL6{OQpXBABxKAeHiOMFBQ`Byn^e;Uls+mhtNu=fmuC6y=n^NSS+9Jf1lP137B#sCWfax|kNN;oXz>h)^hMpwhh)07;E{r%|7#fq2{5ZS*dK3R1(MZ#~iAnDX;Q@3LND>~8eRJrotKgS6ZI(?){8r%`R%8b%+bY~?(BOf=W6QrOHHMD=y{()vC8k@C4XG;S(FkOX2i-yp9`Z)EVH2I&Z4NQzR-$pv0!8U9P*@q*Ks5>e!+lbUMh&(3DA=E_X+*0tG?b<=1LFP8-G-YA48$oL?E27r`dK<B!aqf**WH*B$z__vwgk^(X9<}1jyCwgvZU220G}2>H}$N)UQm+&O$ZA7Nm=-5Tp~rtMMEocgH?b{!S{OdTj>KAd@I97O?xFo9m$p;sw6bSVmx^ayWpVy2p<T(L%kpde%~UyWvppFO5u3b+y!JQ(l7hHT%gV2sl*q=*B&CuL%@qcKWNZXTD3e9yk|a;B+i`uH4WOlx#o`DAZ02pu;r{JCg++cC+3l5g?D8Uo}`pi)L!#KzMjsG19F(eDEEfXkmBqxFRV-!@}uwg)3PySsCxb!m>dVqDu(X=yawl5%gHJTGbUk?t&a4anD;gsW?lz)7*D63j2NEiU&vBV6IwfW9(~&j9z1nYDBXM~HEgL>XWKIY&LEaw!&N3pUA>6Cc)<R%1Zb{jYr+gQo)%agSXOY{J?7%OaC!Rn^CjLhaqXHD;372#sYQmtD&;D+7-!^9Y1zbu?pQ1bObcs^(JVlPxz$MW9@oI5%&SBt?d@eu`46C9vXbf+D57}Ph4X;o-?u&tX~_!C-)vwa(}cv=zYI}}DR?fE2nrG=h>%l@e9C6~y)glM+G)o#RMO>etU}&kZ@!*-VmLrBp+1L9UZ`|*Yj<?2gy8mHZ@M=b=qn*QGm6=rzBQ6G1kkj8VAX_PDLy#4fcgB`&=s+Sj|3t5BP^n_k7Hu56KYRiAh5&Ru4CH#Q?cx9V#~z`{|)lt-H6mU$qsh5w58a)n=#Ra7(!P*=_TMU6M+pqDdBKaLJ{LDJnrhO=MlvT1jgqgKg%5};wtu{ix%aK(TAC+7;cK_sADD`g+99Z;lOQ%KiFKzO&Wj8#1uEH3Gt%EV#JQ^dq(j^<=!1JfB4lDm@<*|dr}92s|rH$C!d~wi$8RY=PlRpy=!INwvxE_YUY+CVx8XE4WT!;CWGUoOI_MFS@r#%-H}QL<^JHyF`JjsfoZf{SCj3SywQHuxhn5%`6@LcgT5N_N{Erb3}-e5VVZn$ZeWzm3kbf1K5XKEjNB!2`kN`$VxXHtkB?|qgz<L<C}`{^#VRF{^L*<{=E`h}_<O^i<RBJ!9y`c`p9*k9@JyNA+Q<8Yu_PcPm6G_AJ<;?T(#&kLeywLfv{(><6(>y7RjdT<<QH}>z94@8?1KT29>-lKhI#`*psPEYhBEoS(F!5=!{r!DRB#76@x_}FyWg&&u_&f;de_$8#X#3CAm`H4Z!&qV1sDxcMZa{q@xg%qRe76x%A-u9ADa*WC|CKbDuQL4Z6voWWB{!j{|+b3kW$QUs^I={N<6bhd5+5`m>ss_%}`Sox+75dKAQ58<ITn-OneEWwdTMs6axf{J(e|E8UtB)l_)xRTqOZAA|A7cyD>Sid8vmI1M9cKXvic*d51az<^a4OEb8YAKB4T^Ei(F_YJ(Dkuk7*B_J}i!z(pVDh>pRCfIdx=X_a~vmvsp1?@#em4`*F;Q|m0B6it-)VCWt0`3$C_sfhQ_-A@Hb2Sj9Tsw5DVlx~1QjS5raZ(!Qh;L><tz~HjnnT;z^q0(w#lfVvDS%tpar2*<u0idgVcYOq|h&ixSxPPc&ISxoJ3|fW5i3|8|4>3+AsZLvX*o4gnP>=v1Dy^&a^0=Lc^uCJ0XCq3A0;q#Kukv(Vk&n;B?$S&mUo5(TyW}U(R~xv4`Kp}1`yzTKcTTU-Vnfk2A>v+$gUFX?{6lF53kanfpsp452Xncqz3Q)?5>Hyru&B>VOd+gC6^i7oGc60b$BgsyVIoOng3Pb5Vm)syq&;kX90||Y;N3M*IwfdArpH_rXO!xp-=-k(xB)e_wyNHpLT;`O9Z$Nd&GUU4RzZ?{eu|AB%c-FKB|t{C0#$zOdT7cdEkCD-gJ#e%3x9&CsgpoyWSP|VC88Y8i&xBkuy4~QLSH?G4emyYAVF6C7&tc=5*#$GEB9`bb-K~)^KgutzW~dm0l2Pft{VwOmwz{s@HrGNAAf@kE?-oLvwHcNfKL7EV@X>MERd<>yCTsicG(}#i)?r{xVRS*I@(JX6whLlz0SiGL&R1vV;4V?b1bD{AoQFKG;qO96pmw<Wzf?*<2Z&vg|2T|yoe*@+yiBXCZ_-8I1^<<-(C5o>>0PbZ$(L6*R7WAFeRZ_iW#B0r^~QXXrN-9T+CxF1&q#>tI$i7nVA4u<xnW*2Nf7|q`3B~72(sxC>G#3K`_G(LJMeEc-KnHTJ^P5NcEx&*i%Gvoro(;B7VSBR?Sa^BjnO@^gKzX2EUN>r=etM<SOV=%nR3DGgJ^P=CiP35@^74Y4<7U9a{)Ze_@{FDm#mYvl-S6APw|sjo86L8t7>*tlcI=xxXm?3QpD3wkItCooJqbPK1+g2<iGxeYf!|>4>9rFi_*%GVX@J)de0mh_bBpzoX#1JCNLQ*`NT~*v<(L!THdsP`p$+^KQV|9ZcTlUt?9@mgrV86XgmCECios>lAYWi$Mgt9i^fnF||=>c$*dX6&fh?i!_y{u4uQ9dk0E)!DBkZG`EcIbJROT<pJD>_aR~AZ*#)$$zU<epx2QxSdRI(nDw{@LdbgI@_dsl`O2ZqCaf!p5$?k7MP77^IOBtei-Rh|RuW)g4p{FT1{b@&4g_$29;;z{=s8(0@!#=9GyBW`hH8$8hc{N5MFtV|XEA@ez+rAnBMbr?;?+h~3!=rkPADm7d2LrUl?=@*dx_IiY|tpIfYcrglrHi^aiu`Jmc^pI0m(D0d|2>$Dtbt))O~1IO#!s{;8?3CbhO!m{s^W1HNBCF<fi3_>@^Q>fz%MQ7cTXw!W+``B>8HrQO!fONzb3Ggyw-K3Z%<6OSbaSq;D`keq7|OUX2;Fmns@=Y{>GMJ~MUp!xaj4xd+;qxKHunhjqJj-;*F#bj=oTd4B;dgTwg-7Xfo&v9qoxo;V}u?I2l1Arn1dyuO7AA^UJ1f{>TE4x{`M*W?xv54@%`oX_K|s;s%O;NhDFQPvTyjqj~i{>XOVf|}>^89-?`)$ONUp=rS4zYU29`7B-)qQLH_b;jf?xX%_y%=}jPlIDS>nx`lY)QM8UP5VV&@taP<xe}Pi_*M`Vf5V=A6U8I|z~rgU=fHmBCez8(@g0+3pqaWWr<xeUMwrr~9-JMf2z=`|S$v4Yd0+mP3#J3P$T@+AHuKa0-p!y5Z=2g7MOoA&CW2uHv4V13J0ZCFS|RA7+_Z*kL3%LPqnc(dlnM^)zdE~N-Je8-P5_TdU8sob6#yEE4{(pBxH`^7B$?-Ufnk#nYyP}34=~b`F*j#)_GgNm%se2W=je|Z7q1bC91hc<$2*iO35h1OkmXAqFGivn(olJ!*ry~z*IAc1QEBl&)@_WRQ>D4V0%Mx~UFzU|=`a5$iaM-sB8=!YVlJiO-gRsLFQJZwZuC8a&(Y>PsBSvwNF(-LI0x-C%J#^L(XL(JwWt%h0VIEQWnlulTkYjmSOK6`ljJc0l1?rMEa@f80b|5iBv3YXmo{owOz_o>`@V)Kvb12*o+o(ITl>Qdf2(%aViP#DDQAr3v(9d+ZM_6rS+OjnrKaN4yDNhjX&v-%0dvlR$*6aZ>dJI=wb9uD(jbRl9CY>uFaQ7kgpmR8-i+R+l*CgjTL3a9W}6m$TZ?0~n2?-M=P;I}b|f#1T1-o@as9#4SVlt>N3Z!!61LxuQ3NBDSa*reQQZ>?ud+g5EJ{Mw@aU^+JtI_l8zh#AlHAD=cxkOIG^~&Oq&9mtW7Uljftce)9k(li9vcU6_s{paRAb+##{m}Sq}(z@-<M2<!s`D8ky@5OHf9+`0_O`!$>VoA+@O06Rz(Yd+H+Q`A38_hT%m?<NRyTQ^{#;#oSi6PKH=W4T@v8<^Tge3X7~|D1#U%*HS$q6yOOE%4=?pl8L^}mkxtNWX>g-EFH92WLdo3KNilk-!*J8w4hWOBNcjNU6S!>TM8zC7G^Ozw5zQu~;Y`7fGkKgdOJ!{y82;*uRGhSSZw{;i2RB7pe!&55Y?+;7(3$B%Gfkz|wK{9ztqI~zmoz_zhV)CF9kfyw1&%wNR$(7i1{59|Dko4h)x*X7Oto0OG@@X`jTj0)P=~)Ev2TxP4uQ+ol$jT@$1&g&5Kr^LQ7f49jbT!gms%V<oFP+GpIM%NIOTTr4aed2mOjwFzDx$)Cko;9Rbp3CAVlB|{Bm_mrJRv=j?--KeK6Woi7tkLFQni<DsPg+#14>(8&@?ux%WEAz_2+;&Q6+|8_xn%h+~obPOMD9xSO`Ifl%AH@S*9HR-JU&T~(Ho(%bp>7f{_hktQILNmv&FN+zcVXC9tDm`avBu#+6gC%kWp)}8RjxTVN^7WY%hz%u=p8?7=6CJ$#-D4SVTD1lEHp!~wO7M6)~!r|`s0-2ajSmf$H+Pugt{kzHr#aq%Hjb<uJCjJkMeduP9eUZ;t+2CW!BKYSsoIIoL1wNDZ7raji>E^g(^HYaJa2kjn1Sa)4UEe8=d<I3JOpCjih~7btL8U!`@GeIUT!IkJhqIA+rJ|ROt)fE@Ip961SFGDz{SfvsMR1Z2U6z(Jz`G_xMY_wTA+7?Q8H1)-5NsQ#!+pU?H^++h#Ur&H$gpnB2h_EEQjaqO6zqRJV2K#Z3-PoPU<5Hyd%+=wDTx5=Va?`V>QN+mAo8$Tb;01($rn^5ce+27z;)Z1%bVmbWM}7nEosD_0;&6yd@b8w4g?a=S9?8xR++Cy&n=Z_1lO%WW+=nI=#bKZWA2GT7}8QmUEnQOeSF8;)(Ho^tw92d2>3m<u1IC;E7HyB-bD#T6RV$(1Ag(CL*A_9mV**M%=TQ{mA>#3wa}f0s-d8jl>o~;d^1W76t%;xe3Ew7<p##2qJS6}li81z(LC$%(mI`$=r8NRXDpzN!R)m$6VpRm){%at4MGx+ZM>Bi&F#g+MOLMh=iuL`-|>u=LRvGs<Lg{c8PXQFYd!7mJZhfhE3rDv%^r+oShS8f12kP}OTZ3v7LTqOz(|!qS08wVSu8-*oE=du*Nd1}uW^;p7|<|*3)BSe4Hpnt7B?r(<q3=sto#i@H2LPHh%;^l&_hl=R37S|&&v3ClxrH{#FcCqHLcc*K&PclrCtuYMG5V>T?ak-o(_PeJtU|Kz6{{k?u!%*1Gk`O<LV-hGk7kXDzy+cC4;%O#5xgoqls#hLC<f)0pMCb$$GjnnQV=npVT$``)tbrB|ZET;V+@5_;^|K-6g6CwWun-m*ySKi$FhU9n&K0!kih)8?;U?*cbGmnx<ChOdESzhw4MnAh<9djLOkPY0Px0uPD7Xy^Jv=c-WlHdE5eP8A=syi#hVT^pAq=RXuRCuD_%g=do$6#~!$?PF?tB84Ne1G_qmz8PjGL@)oD|0U8N`_))6{Fx$!$3Mi+*%oltF_PDdbc(0o;>1cdB3$yAlNojuH6!ZcERokA8+`O}7P|~k&_(Re|8!GpO)d37>ZB$DRQ)_Z)NNWxw8zGN3uuEyWU9A>@VcbQ493hN=-C`PoU_z{wOCB56%M&u}gS#=%!O#j3`;~D()ywe1%-`<dh9;)(LtLBSW*$gw%*z*8ZYk^|^fIKvPP(L8WDfyWSx9Y}4G#+ZL}?K(CsX*`BmB(oEaRy#{RyO_;vaa9J>bWxrO@A{{PV>mB#?t}=pX<f9Ak?DMR023=$;EjKn}o*sk~Xvozxd$%rHD*MJ6n|z#9OFXgHs?Y5;yL&k6=!?MC(^rGLoaf@sXD(W5z#GEgqg`}<EaEY<@N8lzB@U*&fS>m;NF@V+}m<&DrbAZ0}Kpp@fnFI<s-0uk1B2sk(OiRuut+=62j0wvz)2&ChEjMN1D|5DpH(5%Z40xHh>|BX1aD<csXEmbtI>mSGdf{>m9P5Qj4BtM@TMp=w>YN%Cz2_%JpnTqyo$_wGig09oal!UZVU&C;_@))Ke>faZLQ06AHJje{^@TsiYma~vk>gMR%P%o&=0+LXS3F2lJ@_$OrAYbY#Up7v41*sfVPX<S2AAf|%PGa9D^+f?RQ{x%B|LnIy)zB%R)yR-roc(UEWf&rV2`Vk8NGw|lW(OVI62LPmZ~u)Ftm61E<#-fA$R+yqr!p5?O}5)+Y!MPQ1!D#7CZ?PUz?WKSKH%UBhv9Xq)}}++edZkj=?5Y+S^yi1C?hDJh}1MdD&!^mh1Me4h!~TCl~foYPd4@y0d{4uFq2zWqLwW9uV%!Pl#DU@K!B1R3}6Y<0B0J~X{QtR^qQNbeIPyt`qzGcVG0e(HfP0p4!Z7~MzJGm_D$_qvE4}LA6*mGmM3yzY6hId3!#nSp^Wr}TSyZf8mAc0)4cu>Y?<_m8w?stJcvEx5<f7}|M=xfEPYqhND-Ps7o49gud#liB8-fRG9}Sv#qF~4EUe2_!jL&PDx#^-LUgsrR2>Qem|-QDzL)bz!a*?AScUS9@J#>;6S6%gqcJXr<y5M?j9do?%9m0zi%d|;3)-20Dj_?gw4c3=N(GALSb@`&6Kf+UmDN5*b*zZ0v<}y@{kO8Sej%DW-FuD+61{oZk}r3ib77Pm?kmfG>qgqdrViLJzkUgyAW~XeQ}*7@g<LDd-Otz_mU9fjN6G6n@aOo=VFc_Mjxl)$_WmnQ1_YP$3y!GW9S7VH{Zp%Dl9Atu0{Er4p~h;q&gL_~&zc?WWxuKArnPlq@dMYUnMUx2DS{*-Opug>bO09%kmhxTR}^p^A>>x~W$?JM&Nn1Axi4|p`D#J2i?ns{2wi~6-}nDwtXfho#!@VFb<csPbz-{LjWfSZZlbx{l!4M{yD?%*aw3Zj&V06au%WfKUiV38dIDya5ow0B6hcjwgwflc0sJM&?QuV}aRV6?ImOGwOTal<SV#m`vjhz?NFnea3Qm-DkUhv2ee%%KjKSzLaRrXu^-K7D8T++mc1XotTTjp&php9n<$wtZp(ld<!FBjz|5UUy<_{+!sFJ+q672SLpnH)Eg_(sd)9NN8cB2_hhfhFg4N^HZ)lXUPs_tC5_47{wISLoN?KL&v;xEl<0#d^Y^1hSv&lpOW8?6|U0`~D2c(@EA4Fs^|lKW*$0c6cZ(>NQO$=CLq{V6SN60q0g4bKFDKV79pIu4DdAeQ74j{<EBl0B)FGskqQOo^C6)Tjj480PcthKzMx5jT~kJ@t95wJD`*%0xN+QrL^tXkhl##dHbV853K+gBBtjk4x7WdZKop_zNi8nE=HpO7oLZ%4E0_xL`*LjPt^Ol~(<a)KFOX(h&^748QW_5>d`=_%*Qv<8lZhTX{-R%O<W@96=f8t8&xolwCBkXUYy;__mM5F`$R7P(e(ZECnc4hWX4@wW@P=XDM<!cgHuA<&qu2qD<bmF*q~`@2Vrgyop}=;B3doL#4&NOEF(N6dit6PoydaG~kX(iAGbui^X<coZI^HONUR1iaJ{2HXJw++^D9X6+41|pyel-vdH6OzLCNVbzqLI)lFj^YN8%Pk51Kqn2Na=4PDjk&@-eEccm3dX%sZ+^^Epm!sq`J$!^V|!rNO4`ZUUy#M#Aj#IDWZ?`tkzvCjp1gCj_oc=(|VuvaBLM1|Skvw{|TU(}~Cnc7v0e@^R+rKtGm;f>8=thilTkY3v$kLC|Kq&KZ<a5}oNgFqDb0p(R*65tQZc4F0|f9n~H8phwLc)R^rS%E<2qSn`>$hk5G`Mc23%NVqpLV><F3~hSR2t;K{G2j7_>(c*A+YQE3i|eGQ{L|W6;SfEEg$?G&>1%z=tpqJdpFGnDI0xZyy52<p@n}mxA$KV-z1}Bt2U6TtY>;b1m*v_~tm{5vi!|fJk>AeF%>EH(QzYzd5EKaELb<n#K%wU9tbltkrUyFmFuZ$SsBp4Qb1_3w`6l$3gjvM~H2nKfVO53qe|4kiXf?FEH;_2^rh~pd2aO6@nYUC67ErIl9HP+9@W_~o|5-Ujr^OA}0FRt}*YCV6cY}KbycE_+Y&fe+3AAURW_E}26>QOi0$g8uZ*O)YOP?$VQWP(Fh<q_x+{}X+%Su&b=HuQ+ztnG38SaT`A%axL5jlo$N{2)CdeNJulEU2c2-ih^pAlv&7NDHPwQ)vG9stwTGxJ98{D=)eKI#_+a8T}S7RcCR914s9(SEf*FGzZp)+qp^n{V^Hj+)En-rkNnWsnnbV%@PZ@;V2^%jvt4*hRsE|LS3w*nCm}bVy|cEFAL=ac@3wRf{^bIa)Q}ir-)tUumLKpfE*5606FB%c3x%<<DTp8pA~6+F%F+CpV&4(TofUDJ+-`W?5L?q=E0l!We6?iAwtMLm*PLA1Ypr5~Gbz3p@GGX>ki{l+o8)>k5YAYS@kZ8+Z9PniG2Tc3iPlY8x9TV5-|(?ZG6ON|aLc`LNaqKGCrj4cNdSkyR=Z<9%DPa(XiFRWC8i<xUs_R?gJZp=d{exV~cd2~hu)OK0Wg311zS!%edw^9a~V1(WLLO_%&YnCI-uAtnAp3cMCtXv2?r&Yb}<hwJ+AqmU;497&YQi1i%bn31Hnh!s6~xWbagVV(JH3d8F`I0l8K)`uC-G<hrXG_*)^EK%Hji8V@sp(tg7lC16iNjTlLmi^kAzA$yl-G4c<NfH^<rDRbBeiR7;xh|+!Vhm^Jf1SG))Wd+%Bq;}~Jp^b!Az&Rq^D~MWrw5kWJ#La*h+1<`KFqaQ`O+E)LAd3e0Faa)3dSR*)lc93cC^R*CE}L?=ie(_poLgH+^Lpo+T&P&>L$6SQn7N2i%A+_>@%-LpUByMPx)ffU2@`UEwMM12BExM2HJV=?kN2%ONE|OJG;Jv$i4Z?XHlX%1-~hFdUx&DI;=8aZ(x7YFqbgn!DK)|5E_I;t8{9oBteEe1&vVwa*hUp9y!{2+nGvUY^0r|D2~2dl;Q9+7<|y)c`Lm2_>TiMMn6|r4MTpMFcZB&Q(Gta(apL3-cV*9z2hpCBFcMbKxQ1xk?bo~v>7Qah)3(*kVp9P!vi1=*A9pcwyzvtF7eTESPdqy@&Kk3VguJ4L3oUXamu5#0P7-6^uyVhq3Ad<s;~X#rhy*pmEF%|la!;rTgqm7->ou-Db~u=c4oK$Z__^>u#Yl=T?#dZ_Zj_;HQ#hL0|7%r+;DYNe6c6Ia9Sg1v)#M+p52^bUfyLE_fS*Z?v?>cicU9{ijTrSNXD?@9%5r@aOg+AeD=;Rd(NFn41~BeMb-bYd;uSIUXT&}AyHh0jU;lQhi=UCF;Y`gM6zbLUd9d8VU|ZqL_jA0;0^nd&;0oPU;3|Rl)C|Ai&M-XZ~v`yJKfV;8J}X!A_)o+VpUS^p-L+Zf<Q=L62ynXY`Gww_>?2U^M2{lZ+m3?xz6*@bF)TlNc;}23<8LM2K)weG7_GEvq?Ku6sAgYTbJO>w^H>Yhye-^_H|}d)*iNUk{G%ZDFAF%IY_BW0H#vRH2P|RfYix)%D-;*LD{G-q^Gj_qiDmBF)5Q?1DV)B&qz#6ABIK6QGn9n5am?nc=-6sSQ{nJy_A63)dHURt*j^FI)+iTs%n{Y4dOZ0;>E?aTx0~6VqN|Ap(Eckcy8k#)92)XiY1Us(qA)To>#jdS{G(?PAmPl0t(oJc}u@n8_d3VjJX2jqTxg8ggm7l|BhSKjG-$8bf`w!?K(j)wVP${Qvr&XELU)=O-BU^W?E#81KZ0t!i)|Sxoh^nOEDgsuKZ#|$tFoI;ttz?GnbCu1F3mUV(de}?L`LNIv}UQ$IVI5edHXMo3P!#T+h$bSM^n08xK0$Q=V4F&}ehsZC-1XvWcGvc0k7xz!NZ>1;aawbi^`kvphE!zLpLAlTe#Tce3KEUTiq~SZKbrgMq0*NoKM37{T3F$AU6vu#U!Afw-3*Dch9*Bl6kqH#y)zQ3k5K(f8A}axCcLR?e_j1P*(9b8x0!rXM>>+2qHwbRzfNpz<ZaE(}bhFxlr9id^#(kWYCv5_Ah%&5!DL>qAXkI^%4)$i1cZ$hZe0C&{|*dnPaW8xaP-N{;(hzGGC=jqkOtaD&zdCI{hY4`eB#!TCn27uPJ7<gVz43JsDhp(Z;RF!d%3bV{g2uZ*bu?;4^}>0AfVh7hz&<5R4rn7LHV7%Hq0VDN<ABD8co&Zq7Jfs0nazj+lB@;!A5oQ_>e&{7AQ8Jxt|x=yq>D-h}vzK(n&XQnRA!5HCJwz{x<pOs1Cv1t4_bx)UFZA!@^3&Uj@RsV+C<LJpdej8psq6*+|6Du<*6_iV38T>W&JCWzKGG+=KW<%PeIwvnlBF9B93j9T`;FYGD?t6&vplv}8M&>Ge?{AX1X44(Sr94`@9aK(t6!|ylflP-1FmfG<XL`Cg+eTX+(NTYC%+pPo)>pzFkYw3DmQc<Fl(6Y}m+VTSV^Vfg{Qqzs;G@<&1bx1%2`yuUF0<|9BCwJXLVpny2z|AczN@7N3XI6%iMo_yy12FW%lOQA>3}lM(*ac|cNKLAHCgEl<?=NE{pk|Qn{iM<c1yC-VOF2ki2Uvun?m?wFC7voC4le{R+cRN!u;@I(c?oxmkc<z4$DHxns$mCmxJnRu`mxO<1l8j8<t^NO*k4{$YUFIL8tfC9gBP=cnX-lUB5NfLN7t4c4cG~o`@zcu;rp%Y#QVke3x;<5#<sQW%aI0E~)b)RGB}d)Z;Z%9v+6-bmIOpEgRj3=81yt?*tTjZy|_r#y3~bvEfh-;-M&Qzm2@&1nEUbP-lS{C*Pfg1d<Z}{DMI@8-{U{c`or<{^3Pk<s^htUa(9nt~J|aKPUU^HMU8u2SMP$WTJP`0CZF#{lb4x;-&D=0QJ6`DiaEg(GwmRVvC{zS?|6m2JN{HM)fDMoA0%}e!9qqx4%hw&Ns3!ydv&&5O+>xlP@&H>1HblSB?XI1Kp=iNGP{}E!_4J05}lLQ%;zUO2-s2bsmy5j4`tBHyLaxD?r1FLrNDnO91TY7qed?yR4}QOl3O2rirh8v>pC@S`Wi3B^DOfor1C!4?6cdbERoOt9l?$uYFqMzeD{z)8(bEeF<**v1?Cn9bwOX-|V1cZBm5fZHFjbGS9y25!#$97dlmDii}!}aJzX`>s^vWfhqY}Cq+CUVB@#%gLhv(kfs_3Y;+jn^`S;t-Fjd_tqSgNMG9DED3k>{nTEsR4|}vB5pG1D$T~Rr>`=0FrngVN#Q3_##%|O7;j5dbpc*CSX11<H{wXd$l79_|eQ+;OLlTdYA5DDTHVYGR$AP1gbg+UB`ZI}VR}l)9Dna^F4N%(<sGuJDB{Izt@~fqaLIFuLP#9O2<OSKl(g7=uDc6vf0g3}Ojp+#r^~CnC_xoM{6PMKG3W%e)66*d);I+f8cO3^y{y6ikoEjFz@_v1}+zp2Qv`SQvIeW4a>J}P`R_h{(FNCH)hUQnwEQd2sQkCVsLHn2<%D|7~Gor0C78m8sz%<>|VdM$i6JdjtBOvFQ?J(x}1t~%$|8MX4J-KvR;AJ{7%l29^^u)6~KPd@e(GD<wFPp@bv=-4txG$K`pV-@kpM$(>ESZ4H+Z8-b<^tG|2i^xz5T>VXAqnhIinb7-qW6E<4TCx7Up4L*xeWa?ZjGe-^DmE?KPjRnefKP5=JyBuL5#U}x}SdB=LGGC8o2*Kzj}4cfA)%O5mnk|CYg#@pL4qF&tI_=4YD?*PB?5z%=NkvXF4|G;&Y{K$$wvfPPZDl+{9^wH0g9%yZwmILEe_rpP1SY>|INc-JauDMe0i=OYQn3C%p0kB`9=ISlz4WgU92P?Ysf#(+~oTv3~Yaq?KMLh#c|2&;P+076p}Fo$YlI_E3%$gGCjb2~Sw1&Sm>oyhB6eovy51DT&piNn%7TnwXflh+5A(EO)AAKSW~bWys3Wo3g^?<_N?J(a)#INP4Y#aS-5y+>Xx$%gET6@}`t;9diRsP}~z#I#V5fU^&daXOt<MTgU&@m6X*2GY4K9v_*;N986a~7kHSmX(1ec?vP<8{sB$=#Qh*meJ9wD9ao`29}a<?f<ulC10tXSK1z@j3%T?>i=j!CW$S6qp8O`G8>JLt(OJA&T|XTI&Q^CB)MJs9Sw&v}!}jsL9mRc=n>8{$^;rtv$<BChKnP=w6Px4E;#F_Zh`Zau^nH*vB*4@ozuSMm!ZGAPC!)(=+PpYp+?s~Y{r?x<xNPqir>(hY&M{7fdhnSS)x*`@NjJWi3blSw6jU1gR+WPt0`35ZEX|`0PJKB@8pI0_gQDt;%dGsdWjoS((1i+qy^5udH%F?|t=NQOVha}|65P1wi1KPXf4l+)j~0`W<4`)>B!qjsNlQpagfdke>x~y;DA4^@(bgT~QFm+(wA^f&q6AFbHLVJH#++0f9hY!6%X4?apRLtbJw2}V!{CHX>@ck+_?$A`oYCMTTnx>j5?lrvH>=PBD|X6e=+Wwv5irDzKwO(3<3(UuU~^#*rmXfA5>itfHF8vvr&7Z>oL4yTTfHXgv`Hrg1}S>PTsx>ts8Tl{9wQdQj$x~F2YeRz0QaQSqsdOt$hfFggp?0(4j82baQ#>GhA;CDD0N6oQAfJ?3%>wjMy*aMRxZ<<_1}_)naYmX1xCFtqq6D?M3-&C-Jy#_VE`LCvT$gMYpANE=@8-N!vMKT_E5R1hIS6jj0V7*^Qr;~NV0yC(xK%6f6N`aq@W*&M+KGf9p5}f-L|0)5>*tzNp}lUjdN3e6SyWdqLfAO`4q~MBVpN=mb36AI%17-pubwZo^>S|mR$<5D4*!KaB$K+H@KRO!!QD@x!hYY+ue=;xW@_*Ot-5(2!DKKu*6vPf`0)no)2)&B5l|U({CDpt<zoC&5St~XGxvY!C^&0{KN2@MnX3L7OAX`m3;SFi%aJ4Du3(%?c}n2{b|ZIVCR!Fi)L(PhE{-vQp<;snaFtJ2dz)qyw+v~>6#&uEzT<-sF9pa#d@25M-w`tKy+5FRH70-vw@gLh=i+8XCv=(*WLxQe|wclcV}`%#?)bHG5&G2ssiii-Sl&6KGQkDm0%qDxJ`EHKkUAY{;KQu>~+>BhnHarNPH)GoO`g)Au?9dom5=Sv&6fa<N_@@iWYqR<M|rQJ#YMqe(%UtU%ua=j|caE``&J%mZm;f_OOUFbwPc@!*lu4+*bR5$BU~XDA`z^bXW*gsP4+l;SR{oW;8UPtcJKrB1axRHcN57hp<|$+t?miCnxtoIBDOE{(X$zF&5@s7U`fc9Kc%CG4Nw()-;8l7Zw9-ZhicK5asq@2RJ=$_6Y9O@@oC?fdWO_8E{Rjy1M}E^1Rw#G5x9hmPGbT2!J_kUSvHl2fU!Xf(>8<a0?a>$m;w829?!HB84H&T|=zHc_BrJ@V+wV40}%I8j!3}cy4pjA)|1DNIz66hSi*YbSmEQ5Z~GtnT#YoWC5;_7IlF>l2JG2CsG)|^mNAHO~B!pl76a{RG8~OKkH@k(Z1Y&#M<D@tQNn7qK&x|UQ`$VQLNtu<`NKBAH%)lHZ*H?-OT^%Kr{yG1tbG*Z>LD2^J`wUxq(3Y<nLAw%0lp2Tk1Q<cw-EMX{_jGQwpeW)x@L?_0T`zB`nD6Q8$+@apcdL$q}A))w*fA8vbB_-o_Hwy6?VyVJUIKBM3pYR#EiOmNq)T#aNP`gCJ#T7a`A%EsLzJg7bc2P;ie7<Y(QN=D!zYz^sn<V6oD!f<Ze1-NwDt*8Ly!P>>TAYVQrDEf}Gz&_34AUO|r+tCmB^pD4Mj#T}94oo$F4uz%R@Xwtd;hb>YXRXw3_ke-8xi}h2sif4qq6{)9Uz;gv<UZHn=L6G}`n-N%ORYhoMlWlO03_~Fn%5d=c;H;YmP~RYb4WN}2Dz3FE&{imQGho23B?k7n@S?&VGeTMSl__j-%pUzjs<@VOYr(XAWn)|b2yG=C26JP}Xb!%#>Ys#(yYt+H+Kni#jO-clQ`&{3crI6mL`&E-NYeFc<!nY4B_#JQ>EUS<S#o@HD*|z}g}@9T-bp&+x6<ncVL8rNblY0dp%jsB0c2ave&=~juWDOjqq1)}rEfGhc{5KDY`rM1k_$4jTGNalha}_8_S7oDmA{o%2t@mvn3~}2fzhvA9LVmpoV~%;muApTWyAI)+{fE!^knV31YUQ^OgAGvhSkMo|K!a+Ad0$I9W}7fIAGA0wX#hO{!`310H}#G0#hCuGpkl^SSr#Yprx2TAsqeY(8*1#9r<2Ur93O}HVp{f7_79EPRi($;<#+-YCiKTLN0a~9cz&VKa6TvHhC(%D8l}xrVCRq2EP`?NwKAvFah2s=)^26M_(IZ)#KiY9}=Ih;N17R+wZqfomA^e1OsXCc^RC9Y8<Z_uM%1NV0t|_Jw|{;m)lgNza42~km^5ik-@4fp8j1~$bT;9Ks3fbxvu&huqr}a-CJb?&S`0e#<a*U1=O|vQ-mV$B;7n~Ft;iavn-dLrS5S)D*+9CKxvNY!EPgOqrUM3=bB-;Ss`B)6Ec||w!+i8mziRKGfHLVD^E6W2)?2GCy7)#^0OxVBF^IDq44q$&DTOqL)a~Fg!OKgN!%{l;UBXqC&01R=4@un(GRKt<q1ByecBZNy*cu%zfjdC=~{nTR?bHaDfL)6(6UEL=nubQ?S^#M7(slZk`MFm=Qp6RHtAV2peD|;FDgDuQRLm4hn|7YkwuC#x#PqOTI0=9b1lI3j*sK=d9o-r@aqacPMdyEcxaC;=8tPm{y4JO)c`4R*Xj}<E97+X<?>(OYSsPFNzdB(Ff_AB1=|YoE(Jt^JSvju!mr!ao3#32UIDtzZCw~<02cN%HBj`HAzr#AkjcvluW$s#>er<3-m2vY!b|X^3A<a;?28qLn?;j<=eUkU1{Eg(0;h1Ba{$H-a=cyF&Wg;Q2_XUF@GqrEd#fDQdWxieVKBlb>@Ml<HjOkNq(IUu!s-~SI)YZ_gxf0L#7zQ?%!!L08G~5BvT7b3*gjVdUFB}>aHj_uZNFK>>Bvr1aOdVZG#ID-R9J^B+4hEKN0uIDy|uBo7MAwf;+%Z$Q6?ZVfD?XWS{z&N=v(psoL=^uc)16AyPY&?W=ot6muWx0?Tfdq<aNs$;$)TQHZ)-wcX?%qR56<2jE#K05FT?K?DX8psUN?6TKa)0ingbeId$TgRVtJ+aaoa|;+`2h2|(Juz<Kb!amCM>HB<El#qubK$!blYkA3KA2&*N+rpM}vqPvb8f_dJPMhbqtqEKZ|R5LffCptfup;jau?ts^|t}31Y=QWfEp4u4~LncGkIpe@)LVY0gh!p)QXJ~UJMydJ(vgy2D^2C`$SAcMiF3K#WePB5-EQa2)c!E661(c^Fz6h)c9E^T*B6e;_i)O2=cmk2;Lo*>(GCwr`!qaBVz6m0;PO#~g&cr%YSFSnbbZ<!7>Agw>>>6Z$wMj5~W&kIIJunRL1Lh{|IBU;&Q%(wL6wVX1gAfi4qK=I<To?{05c+<tq1Rhw!{B_fn$;*3i)l#z7xI~u6g`tNq$J&i_<Rv=YrT25HG}g+^fNG&KiK$8jl=uKmcsnPpuq)W<#PX4;ZT>7eCg8yY@y0)rkzW`QxldjdYKMXS>tkNc1)llvh}N4-Ib2lUejqF5%wlDVQZqY=r2)2Eqk|98yRko0cY-r*T#?$3S|b=7NT<ctDB~!3s&FoIFBRm@gVpaC*bw&dvk%Tx+_<8N9L!!U>WS|moA^e2c=ELrtlH!d`G1LMlB<07TYeQ`DomxFUKXs<msGz7$di%RHl|jxdn|@4j+LeB@$N-0(sOumnLp0#oY#DCW_q5qh@T>z)_V3g{337*vXOgIEj%V>Dy%dJ_+B64Nt($h|dS2{-=wP(|x?^f;?t3K`{ookSr*lJVX3gdM%JCqrdhq{MVo&5s1Ar7ZxtONLD$6fTv`?5$TOQ8WrY_m{GK0{D;h2#9U=q)sW^b!l;5n#xVvZ%DbQh%e?uu5b<UqqMv7>ts@)#A}+u&wjz7$uJeq#iR=)x%HHns6ol672CfSPHq-=vNfjPEolo-JUu15~^Ik(Y7pYa%3yXgkac*6>{LGjEY(E06EpF!pLz2CbLdTNtEM&$r%6>E*b=CumjXluTjWJjHQo$YOPFy=A0`Zwc<60Aak^}Thbs<i^dIGR}i}&SEr(UgDo<!f5U{LS3&m>w8yGq6RDh=)|(D>NPo&Amqrmfh!$aPq6oX5v{yz)f`O<4)vAmZENMu$&4lm_P#9f}U2=#rs2!8W2-&QHv<+PSGH$_kmg8b&A^{q-v?G*D66kH21?P&R_<(KA&-)zFdLae~doAY{t#d>1UH{1sPKw&k8zx0J2USCub<$LlW*k>SKXL+vJd%>G$5%@ZN)0luV>nTch0Mqh_<+Hf5VU-$VBWagjFSTV0+IX6<zspFmDX^ul-y!6=moeGB%sz1tS<aGEqzRrlk5q|+3tYbb<9xhuVP+dVz(Je|&fVoB_ohctP<7RI36;J*7C%MGIGnr1Mee$9&Omjh~V>MMT2HA>o(vKjqfZzBx*N4IY0ZSdDt*Di8O-kE{@_Ozr-=*<Q(K`u?M#WM<s9dIq0V7mlYHKoTrBAa5v}JT9PK&f1mvICe--uEK{w(pm;nbB1)EqHBK{u~fcR$S)aC}k1c?l3onJ4iokW2CKJ@QHlLFQQuz$#A?PqY2|Duh0Do}-w}lr^tF_9qXQao(%D-#8DKS9?WkWPCy7yW6=VSU`shXawR5XMdZ00)XVae}wP#qoERZCX^8=$!^c1wH8-pyBS<OCFhW0jYH`76LE^B6G56t@-iv36c{5Brhm=PI<PsD=}>?*?#UuJQf(ovm<dF5b-AAH96sl27}+&Bg+vB@(2<_|THQ#&3T#0dZ||Uu708cogVAG*2s!fpmtCOo05k!kX#Ue>PKz3|7#H~9#!CE@$d_hr=kCYKD70xGjXM%aV@1;ip1LYhusenUIIuYL6F!AJkD=LI_Ox~>&l9-jc{_CuS^B8YzU$k#o$b>WJx|c>sIY_8w0qEsIE-aB2=iIq=q9FnpXSo@C@-Ep5%Lh>F>-|v6S`!dl>j3;dIBVcGFzd&$6PFmJ#<Og^2N3fcyd<ws#FgL*o^8fUj0NSp3^6}ugQ?3>aC7ent)R)akzp?oUM3h67X}U8jxsvImoW;@2jsKIbmtHSv=%~{mJ9#wqALkk5d>mMb27nbB8#{v1E`o7nep8VBb1VSna04y{E9MVbSkAq~bfF4n(M!i0Or8vu5CudXSf~#e>O=%k8|UT(@$&{!tdQx0;s!o2A$eE^;@h^Zh+ph+1uQ&>!SwZl&$t$VEb(q(Boe6zK>mEArFq*T+7CYmQBoShGY87&2q}Ma{WGVojaYQm5RcZFcD)$}zgU3!CZ%R00|%oZX6yLZL*xmYd}SH*#eO)oXqAXtvaZBXHj;jLaeLxURaQaV@SZ;<@*gZKA8^MQtU*UE$6BwX&l#ogDSd`{g$g6&mq6N#)kz2X%DMaWzUw^J&IahFo|RBJak^6qPZ7qb>3uRToXg>3LBqshILn?FfIW{KuEi;oGyTkJ+F{fakH>m=-ryxGJV;Ia6RmqG1RmS8ul_B&u(U$)p0SN|iXqF)&Ev`f4AY;X0;_R#45;{?g_?VvRT+gD~}w>_D0svlC^q!ke|Wwsh^9;fe^4Jk{(DYfb)TFXXoM$~`Z9b5K4Jm~H`&n{Q<5@i26ESy5d!a>(XcYk`(=!et~3ZR|4Y{#U5n%(P^Tyo*m-{_}AR(Ec>Sn%NQkY~dK?dVrGEofl-dn;_e#ZjXF00GVlRnR#-$s5!4{f;AigqR2V(;I74V{a0W*XUkkmwT8B*Y#f1ISpNO~+1-8u4Pqc{FqiUi5dEJY0XA6b$V?=7z4JPm^JRw6haZ^+QsjbX6?ZidH8er3e-_;jUt<`h_Ic7ZH0N}IE$ValIUM9Qi*wf&Oxm9C98ke%5qm2#bA@*rZMPozBvdC8w~M*SB>J4e=elsf0Ih*mhN%*9slC^mvrL>504qivg5hMD1vJh36(|sHGVszl8TrzXZRIU_pDWr1i+_BPX~-h!TlWFRr$Za(Kqu^7kG5Z!dKrtd;~k0xjGzKdmIFj@-KS@UIq`5ul))djTfpwM@~5M5U1gA6Gl~pHEApJ0udPcpq3WEL_6}GYkgLp@2}?Vz3_{ltk~AE^nP0ng>yy3;cpIN|nzH6<XoQvdCYiDHL;1OWY3*YOGY$8m3FwgWi2<_H7YiT%=^sHyEw&^Dcx&@KP~ma49#?YJt<y3{`#@N6?bfjS#pxX1gzjq%$||tchYba~WdoiobeuJqJ2G{xwE_WaLJod8izn9n2HLQKoJfT+63U#W4tM%T-J1%#My^tXy{2hU+PKi*be`wO5iFnLJF?}rn#S)2MDxir)<8tYWAbX3v0ZS?{Y=3`bylS>si5t^a5Ep{DqU(WLk-8$8ek<WYW4#ussWV6PoLwnxVO%<#kY!e)xtGk1^*6s&x!6@(d(X8S}dWYRXND<|8eqWxZ44C-G_+S((Fq$ky>qJd}x#aVXrDOp9&R&0n#>nX*<`W#3ru)gruPOY$_l((O%Tr%tHd5X64>U&`)m{ppHw&qqIm{!x|4m=vbi+hMmh|f<obzeU_KU<=s9Lr;{>6Zu*$dCC)-qeiB8-g}`znuC{j`b%9~z&*WyOH}d}`(r1N0TDw`Zu90%`Wv-WL>K~EZeXTLVqplTRYIsvz!9YDPaoh-3l7Z{s0pYJ-Q~Mn+Hncm0hq)l8l3_p;=yWL!RV^*ZNY%A#As6Ku^q2~ITvuX~9iWUW+tCNZX82J%&)<pDzr%g^|Bv^;0l%SU@jN~m?o^PN`{1Q6M6j#|%TnXQ9EOu~yb*Y6%<F4Tx7u*iDX1y2ca^_vi$9DAy+$J;Aje*S&Gh$QtQI*_3>M&hF<mkdBjKAugOaZ6NJK~OQB{pfmu%g(IDCQn+F46WnAgbG8J6#i%QjdwU31DWIOLa}a~jL1oth6Zl1nd<s^)N6un<_w46kGTwt*RsFPzULt&>+7xwf2ZY%1L|3W5sDF-!jgPy991bc;_g;@xPXSY&*IF7$cLHV<vV5Lh|q@g{ia3UCjXvV|!oyS;K&bOTCyI(gMs{0%bsqAae}r6ew@S~|rhxKM-ez%R4CzCom0)+SjQzw5gN@M_WV5p}nrEqf3@#<H@)_R>=leBx^wDW@(HyKNEx;vhwAyPGNE8unsrh?bYbrGRLX)J-mwEwWnyWZ|sA4s%?j10>uM$y4ZX2q7r!_l#1r3I0b)0ay-HY;Mc^bS4tcsABwxLn$<*wRP;_(FWG{58uV4NRCyoO5oSgDMR6j)Cu)V`sa_zoLnZy&mD&+&C6*#cAQ`pbOpyUaniY^kwP=bZDwVHdJl=z)8Q=T+s@DcX-?ECo^lWQZrgOcZ9?HlXyn6f3)^062Gm=qs}9}fezb?jFRU+&SqRby_<yfW?;~!SOKTfN>BFKok`>9^L=duEmdrIJHq=QMl(Dtj;)U;)NO2b@_ZSB11$&B9L&P_e9mJg;G-n~is8VhMutLE?4W)&MN?6C!bUkT!J%&V?j|aiulvr&D^();d^t4Mesdl6Gzc!FD{nli*_V}r3CwFR33{wH(@7Go-YHj9G0Vl+D%!~Lp?EYOEHTpSV!%F-6^ZoM*^W-a;t~?=8pb1~8CehZV!L9kbB-j&2YB4i+m@e|$8f`7SvT?DA5uKl!7QXydz#}w+HC*d1kmkbWW<Mw1me9o@jJE6Va2Vmb2XNafZ~4euA?0}ptc(>&JG(8)kgIS$l6PhPntC%b*lrDnhK0LK8=1ofnlBu>-fMI8CKL0aNEC~Rk_4_dc-)p^wW_Y)wZ;Ys2PGPBCF5GhF9ug|fLruu^B{Epx2a@usA0d(<TEK8Wr2FGm4qSLz7o$sM8XQb3(gh3znm2y{#|lTSI(ZE6r$`x`~CuNMp+zY@-*L_9N}KRB6%}XkBi$+E0%$_1Pj-7@{&erqdl&_L%f9;MVP+%g#b?kaFOf5cAsR+z47@y5GHw5czWuV1|SBhVo6fovu6-G+zh}vj<kHGI?xJH7Qyijg6<>?ivmmsE~tcuUOg6f_EW2rdy(Qm@DulDBYn(k*+5@Fy66XJ9z?g?0fZgMw+MN!^TKTbQUdxj+KP@;;Og=iPbmG2$RmRZDiMO;9TEV{G|5eV5nLn|SeDrdTyN{-?S$*Euav~u{@2nZ;fZZ(X)4*3;Zvn6fB2($^$h7-Y=F@OMCcXtvL5F(-jur7Vw$ueR-tG5$6Zl@j!pR4UvGx>t;2LVxTqsR(1_o8q|lqLWXiEbODoEdx4Rut(y=8>3i$-+=M5IwL>c=qJwK`)&$rS8IJ!^Pl>Y(ns{uE$Pp}EPsz_;k>d$2r<l*<q1q^KWqYNoF*$9F*Q41IZA)W%|Fsnog0*twHptu}cQF8+nst-aKZb11whb<3qm6jn$9h@ZYB@VxGXvW#d`fFo6=X`23#t9}E`OfB?{1uH190LXpeF?OD(m+98U@3;M^YAnMT8T?XjW2El*BABEwv~gbxu7MR_B)-X>nMsQ3_ZY6ERCY(6uFCCGg!ABr;vbk;&g+_A$5wVHmvXa*Ir`K$ohR-(vXzs9e{j?p}7Ty@_&kL*jOhr@AvTbJ}IxHTR`LQDx~Jg;3Suki(g@UED<0I*(V)4lm>yV&cyABwCqo?Yjgz~K;q>@XExerq8A>6D*&F@-)9R6NW{JdZ61*+t#g=2+Aw^@jbF(X)(92!*-opI{8O;yebW>I!XGASz~>aafyPTS*(7S9a;@57mdKdeL(#$LGfIfWeSNfEL*hp)F~raF1@ezO3L<y~;4b9nUcc$qpe8Xa>ewa<hv>%*p&OAf%CP=>3Cqyy?ezh>d|FbLs%N$NX9NgUqr@p^8=8izbL1U46)&+}b&46M1iRxV*-m=<dapXU^yKKTn27Yt22~|{r+S<>NJjlb>rsct#lxi1j!BS|@T0AA(skDm{Tw`KhxnU}dAuu8NK{$V9vMba`@qR{jBg5vRL1<Skb6aGs}ood@B+Cpo7_e8I{>zLZx^7c(g8CazW34kt;CQrC7DtpXlCj!dT9V>0A>Iq^)$-Dpj&BcqNH%uPTNXW`YqE|xF?%_5>*>tB~y<W<wazGy$3}Sa@LJkG&Ns0*%v)5K@F!0D&bU(uqYc@BvhoKsPS0$_)PUFi^I>z5ffW=LRI07c1%ecdQf1+`<8HEKnj2X{5!6aEF_8|nHo3dG-8WuVz&0nVpJB6T0%kT?>fltJ{(4IhKP9IJOvpnP%v>hlSyDm4NX3il`E!&`qE;ypQ~F%^q4O!66(~%xvC@!aZ8z{(~YBwcF>PwaDe1QrkPOISC}~m4SaS+F#SeX>8RJ7%ZzG{$V$(SbxK_0nNU+!*}{5s_A96qr>SS-vFM<uI6kTuwS2K|Rb@(QJp6dF_K8k7a^lF`_?$QHGk>%V%H<6gYi2w|{`KgP<Oc^sH5ElfBJHM%2?;_2Ix*;7Oq3fjX8*K?EO9)sl-Tm9)>y(HP6oXo8zu|!)JP%2k}X_>3_`p6*YR*LfB++gB;{FRNFvc!r4CI+t(eZpl~?04>MJPJBoX&$DIJ-vDVJGn$&%M&Qr@F|0|XrWL;-@ztTOAedeQ*`as<IJ7NdY(GAT&%86bT%sxg9t<->*L4#x64TIu;|ReN~BGgL!@P&$v7@`2iQ&m!$$prn|u69f-n!T*~HzP#}Ge5p*S`O3@ZGSFzSY^QcJ;sr?Z>b{+!e!EP)?a$2=c5v$mO-enjWW|C?Qa~^L$QSf*fuCnhE`SF!kV%Y78D%^NmvtX@;Pj|v0vSj6Vm6#$S?S^{#2${+D%(9a&`T)0J!VYtlwY&gitm4Tlz^%p$N=qcs`X_O$?Xh$8G`vPm$)Yr%z!nR<sIb8&S$g_1J%d@3Kf^5$yCNWSZ)}7KqJVjp=lR_t|K=aNl)j__iM(-JCF;Tbu~tgHMr{@@?{z-TYxscKwrT7RSD71X(c!Al9@Wg8D<cc8~!qhQRTY<U=(zR3d_?XV!-hM^+$#!Ga}q~9RcyX@Y9111i#4kIJ*j@t30FIBGs>aLxC$7(;^2t`4+<PbUdn<-#=K8&tFgEfg5%Z3qcY909b%2OQ!j=xMAF{P<jIBQT04=L>W_VW*r6N*oS(j|D4zbHvXl%GHG$X3|9X=dgZlZ2<Rb!ogdb{#cJ$XWgdTSki15G>b&BiF~$tUtFda;QyQN)opmCv$t2sYPrUX5j!^V}DQaMC+29IC3K1RKjN&gb{&Mvy*1S&EJ*cdk<MQPRDi4c><z)riB;Wsj&sz`BIZKk6m#_$>qT#o^wvu9EbDt4u{p83SgfjAH0z)i?^?pwZ%f9=;@bM<kfr3o<6b4C*S-NP(*A>@P(gXTa6TT0WRa5?bisL;`hQ>W~BZD13+X#gzj;&;6S8(!a#DA!qNIDn5kfyQmiy*8DO$^VxQ4z!A>IKhEMqNB}O1!(GXMcEuHdXrfIgzz30D#k@y4dpG_JMImAOL)Ar%00AcL$-Q?pn`%0vOHVP0PvO!u`mDCt0%~>5;jY5<b_2QX%lZ;nr@pZodFdx<Ae83Kl|i_ps8<%JAF&ok?~R%U=CMJ8a9hu(t!T5Pp@>>WTeAg1F;yl1>{OE24YdRN8zxJ!EkJweQ?|m!$hXLgqWv2-r0sGA4YAy6!;C*44YL!$y-+>cN+9WXZ*X5&y=xg3(rZaY($=1O&j_^<1Y3AAo<*GW<xYkj+g1n#<zw_pU`gXME`zw(K5kjZOuhC{Gnk!f)g*-{%K#*$iIsSBJY^v@X+YeH-<Iy1#9<-+xqm?dBZdybZwf|5<^ltCkgEA}I?-35?O9F|p{7H}bAV#sv<LfD2-y!fnwi|6lyJ4nPyUylVncvH5w=DAc~?YE9zhND&|N0g!UOjC(ZweJi%<5=0s@&;uGuJUmR8W?yeaLVEr7cUX>|!0+q%s5KtF3Lt_95Zz=IJspkpz3Z9(Ei{bp_hi1;8l#__OYL<T^nHi|F}xx@z}yt7qFVH5co^tNLz@^-`p$<6$jG;eB9I{d@6~xTz{F)<^+T#ZP>Ez0Ajdf-!bDH0@D_yQZO0jEIzu<3Mj%>1p-0}{(tv0VqoIdjfLpN8!-cZfEGUFP@xw&<N?FU!B=`M`cAl>SvVyszhX`eV$F+vl)uDn2je!`-cTNhZ=8O3H-eb_;lQyqCi0L;pY@6d4KL<1tOY?Fu(^Z%jznvf_eu+5=hdB@hXpTza|3?HJi`w*F+`W$}%+aGCM4V2ML});-#$={c5bKMJ4j=Z+aKt_VSjbe~Iuw)juBY8&^lC28rFcw(iR8B{FSZ&dD_a+C)hY($;`Bk5c)!j<yp{)RA7aco5Cv-{>K{Of2tg<jRQ7I&6Ln3NuUhd<x-3#`Pd<rVl|-knAROb8ObEKVKi_Z&z*q{MlQv|YHy4^T5^`#5?t&*-`o(^#*rXkuS+E!SIR_ILA3;494zVo>B@E=j2w|x!cBAC#SHv(8q;mi|UmOe|Kvl9FpBz=Kv;IQ$U&nT(P=k|Frj%qVBV#<2Q7pVJsQ{+{r~tH?XIP{jMAok;`k9kimF;L%lH-pNZ6pVAB(yhL+mS6bvUU`SF6gdgT=cnzzK*UtaB&z(8ns%cEa{Y~ORKn2D~-8GE6g&v90(Gmv&AA|o5+n3zvS9Q=8!ktAWwMb<Un6WK8z`%nDHX<D(Yw^?QvEWt=wUf1_<1cehJ&HY<Wx&mBpnn-H8ynlVZi2isCA2W}c7+h0=P>W0!2F!?zKop&<iO&Nov!DUXk;!&Qj<e}?$X%cf4tp(j*=t&mSvc9cr6o#&LlHh)C2$~iP|imj=>s$XU{v6bQ*Wf@Y?$Jfx@Wwk}F*3=#q@jX({Lh+dDktypDI_F;=tSIS)61-in8ULbbWPKFBDOPG0J{uX@=u$M(2*vU^$q}CySE}BtM#9S%Lg6?zI-TU|1WhESEbWmmSRg-79uIHVBXW^hvng)V5=$gUO0o&coH6skf!<1@`DJlNs-ApW_7Qrc_)~u(<uz8zR3fHT{f2nv6u*`7&=y^wD=5XVm1$#?OslM+kPo-FT>q(^a;c@UJR`Q4#+EX<j|in&Po_RktGJH6>MUm4JH-Wh$R}J+w3dsI6stL-dWKb!8WOt{mPPOKW$}`#Ies!JX!YMT;g2d(4=NSikvQ`amvoyt%k_jLuHKX)x1L$mEeQc!fPn;t3=G)8lz<@v4Fn(xVfk<$dVW1Da5x~4Km!RJz(7NT0u2of4H0(O1Ohl=00M%8Ljds_0KtM~PO$|YcmM$g04hYNfC2~;G;lyG!cYZ8!9e%~mO#RUVmPb=E*yk{2d%)-Cm1MDh!BAS2fxF`s%D5x(HXJ*%2kl~qDcC8?qIU5>Rw-ZPvQc$PH~9pvkLW~oYNo<77iRhsE~?cFD?qBh(g_GQ=E!6kP?5Tqtu%ma#bjs>t_!9WN;Xv5Mj4SBqhFz)S0IA8I4=7U#yp-lp$5LE=PqER;(5Dng)eBtYg=L$*cqOqY)4i4M-vpc_s=PrI_`5LInpw13i1hg4;c37+l{8fe9{5yhOl%T9dW--m2#QqG~3E|0>>~P0|{)nLI~$4b5p*bZ=GYw;axfEJlmu`&v5x+-zks(hPpJEaC!_<kt(!<{VS`qi~(G*S#anq6VpAso6f&!<@5jm~vJ*^k#@D4qU{9e{$>i1L$)l05FCLa*umq=i(#hrd6b59rN=8xu=$TSV8T&?kU@0*=_8el9QlZ&;T{I?zD3pb2;`UI1k|9U}oO++5DbxVBEo-^YnlTuO$1--@1F@mdEq_dT9))#6qZ{i8hUKF|haX07z(IQ+&@@rh7^~@R*OwNR2NRa^w$`&&;&Nt^#Zb5BNdQ7(nbqs&ZM(RNaBsJNkVg#}#W%Aqiw~eUe2Wq1X{whdRx5RCTP_M;Os1Os%Fs22J{f!QGGHv630o*hyxpJ({tr4@KNITHd17J{>9~+X8@I(7x%3ml*vy<@B6TB)jWXN$y)`+MdtY!LV8>%dN0kRFVX_Jb%V>!|{8kP(S@6<;?{rsE=+a8)-4Yhb?C=pdJ)U!jxf!pG1Namv{bp`l*s?Smr=$x68c0D6BP*pKH8)CPJeaa6%Tbxkv6mVx1TyR>KO&vbPI>+=5dFUM3^l1Qk##3P72iK#f?C&5)5*pio;51sL|ytpJtYpB1;7!v?ta-c$>yq|ZgB!!e6<;v^UcO_jy3oArEvCrFH-Ea*>3OVucv_`_--wbCw~NYO@qX&G96Vwn!Z^4Y4G@?UzY7q(jFD;a00EAXXS3g4LMH6c4oFhy6^uQB8tFNdh9-nhhvCr!W?Y@FrlXR4ztxy9(&_Kt#PClR#^q1hOe<StuiVBGpfaBcg0v_-_TO<L|rKYMZ_D6i&N>VrLg$}6o}8ibVXA#~>*uUkJAn@+QoKCEkjMkj?X@)9NbeT#WPknqfdMk^;}D`Tk)-<f(rZGVY)%68a{F~Sjqf7%T+oybEcT3K#XG#%IC^=(rym<S}h^VAvz7!8{=sdG=Z1+ZHop8caHG{)pFYz#35t;<IeHTh+WL}Z~ZdGdrhnrQBETo+^`7$?pR*mtz!8k_j)`Kf)G>1j!OBHJ%hi8S#?rornxMZE5|09|GpHdB3hO|#!1A*@Eq72DN#Wk%Wbh(ymY^jX}1n6T7R<nL;?h=6x;hzh)+v>URL9x|dVA`~&*u@QN+evhG;8J=U+VLNl)dt^`2RQtrCjpv%g=8SlVhOX@#qP655egG}q>T-uPA8-kLH6?`uZ#XY2gx60=R>u1S9;f$`j#$YDpa6o}|9pm(RC(9z=>n<O3Qs>XQH_Ef0BHUrd6#%m55P-vpQM6U;&3I^+oZV&e9;pHW~Oej3XtLBG3ok){n(O3;qh*IK#6c1cp-%JUlA@{mZI)Bl8K_arv@XrJur-RM+;NFq<<QAG9+A$bQ~Jf;QJ%+EywyiwGFo9G3Xb&P>B4_5r^f0fCBc53%uo?ZV_|RX#0h~5c0MIe+O$VR=my5z%`2C)q^AV<!VbS&f$In)!+LC+Y|r(`}0ZExO;#>?gq=Jm?m`DUSyQJt1;p82)yN91gC1OYtR(@!^sJJHx;BQT%##6cdm}*@b|b&QKMqQu)BPamtO<b+Q-)Pb5nD1py39$Jz1g4_1<&rsizsNE?wdq9I{8pk#bIyS>nh>MWU9ce)EV>!^cLIkUq_UX%V>alVJ(n@x|=y3Hm#aj+#SkEF>RhgrgW<K?Rvi{fe(7S$N@GMZCf&IMarug=f>quzUY?>-Xvi_D#Ww;zYTSfI7d4_0NB66O?M%9#_ju9+ALh6|i(V{A@r2^;o>0E)x$IvwL^_z~kJr_LK)-4x3|RU%*BO%A?x%SBa=L6awDfdF6UFh`^jU14Oc`JD)dUu>TZt{?1}a)XXfF_*fi!Nq$+|ZXoHNR5r4k188|e+FuHPkcZUHPRp_>mg%FYd+^OY6OK%JvZqxt`d=?G-H@;A8yQGjHAP`^3~2K^6l#c=5_yLz!S{lZ>N>IY?*Y2`duypK;NwRm8ZKPwFX@0JxN7N+7W471PIIbq3HE%p>-*#RUn0xl)t6?(qj2O;LgFW0jz~Ype!pZIS!`9$_KOKd^N-4Kj?Bn%7%U?g@NqrkX_avPmug)5JF_=VOY!?XEM@6H2#8HWEN^JVSQbI=1p~BLvRp5|xjNvnoL$+VjpaP$g6j5P;MWB`q)c>cNQvfy2Q9$2(~C;&J(sfBjCtR1^#KEB2Z`uf7vVdOQqndbX086_NPhH~hfTM@{;~In+B;-Tb<r;%^+LNZNsB&(tOiz(F1L9z{5Lzn+l?=J3p@#XABBZc<c`$r(x$U?=t(a=>s|Z_@QOs-2&NKgJjT_f3QN&6Oby%FWx?=1H`?z<-weY9;&yTE&V)ufe&Tc6hLfgb>!%GqOANfe_CnW}cS1oQdbL)<H`;IAVc@(=*cb--)3O!u8u8vpp|xb+A?seP>b}3oI6f{S$fiGoYgy=c+3^MAY`KrN81f1mI|9V`v~GGS7(g5-M0VAwR2~3-aNj@WF7twsFZ9^?0?c=qRJR?>CA4TGF*!w5e_FL;=O~J5^RrV|d5)58fP|SVk02ac;B0Zb=BqqI*<mxe;i6!+(b$^?S{&AnkZ&}0V$3~kW2UI#2@A%&R4>gC2Pa~o*6M95&1qcj`F?Hc%_<xd>IbN1suM)Ai{N$bmBrdCstM)lN|yg7t|ePt>{)YU{JyvJ3N~p#c&YTHPaIggCjwe9VB`SfPomGB<1^z){M9z297O9Fz#vw^I!7*v@XNHHYC&)t?Mu&Ot($9<JGqPc_JEfU-^!BW3mze7RrhSFFbI@xPo_IbE1d=FcqfcYarUaF2+B6=_#V!)fC{Bg56#10zr+&3@I*Ly^1s1oul7XJmN7$Qul>#RpI0JUHN(Pc44{=^{(Ip5)!tbANC(;Jewf~W|Hsu#+Z*z8vg~;!n8k=2_S2Xuu>7g9BQviRDpm#;d-N5)(PvfsMH9#RCI19*J%AI!#HkSgd*TTB2|SH75ZIrRJ-A#Yfd*o`2X3cXhTt8qcl-F30dmqKYif61<*dg_yMXKq2s;0ynpOXSjUJmGhARLz{1=*f14Fe)rO$t}<+gBcBztTtAPhA**YO-@K);7~V-oN^G$IAwpPs`uk4b;H1RnpA3`nH99)Wr&$k*PiQo^!bLi2@n+bZ$!xqe6T&AcoyRXri}@m4^4SbyrwWCEKQ&VfohgnK%UWozLuNFk}>wJE-HWHMYB;ShqJ>KI=kBBkWGTDM5iuM+dIV15N!6twFxdKjN5B)V?pTEOC8!j$&`Rq&YR1oS~g^?ffx?k_QmubJ8l>TFJ~nN1|S8{%Ey<h&!!(-XdL{LUZG-m4v3JB!;mNKefh0Oz>Kp&2Gib1EE5?X-0XcNnYbE1{YyL*$}EVIri?!3725FOnPkD8lhrcAyA`A$}*k1n&)#8_$f&xDxsz&CDc1SBp0HlU&37hMa!VjJLHPLM0Qt8yLy&LuBx)XoWCukr9&cY9B%o#4kWF_tAn%*ut@Ue2{uL*R`JFm<kE-4?tNlVLQGFmqX=$FU}Bu2pZJ#8W|P-Bl<y5le7fbpMF_N=B<At`MBQcq0I=n`FE^78YWmpI~AmNNuFhsYpn#F+LayVe9vRceBDMp2Qi?*YU_IZms9E0Z^}nmI&D6BD>hpNr}JVcJ=J%qC1z!Onw$Ju8Z%hAnaE+@w`^DkE31o*-xlF|*JlkJ3j{hJjWkWrkjCi%Upi8=oIi+y?*3M`eh)!p?y)>%<FbsvH`JS!ZGjzx{qDc0BBnY|(|n$Z$bW@jnj{dnlu}BWG7%}$-oNufZZ(74bHN1!_X0!%7Xv<D<==C@Kgi)j6`%gMKicxE>E7>E{jceq(j)W^{T{;n+lX?yO3L}-Q&>q3fjFG+y;r^WP=LuK#-FsiLq22ml4|IHG4?QIxr}%4;hervX8ZYUmT9;aV);xT=kZy0emM_HbaV2k9vKoobjtnUPL{CcYp6>o#Ut_1$(tl3d9UL$ge)h^iu+$qmhj(hYyVsykmk_`#BI;#K;&CZWWp?9>_Y5uJjAMP5stPTk_i0&DT2DN&wu&eRS_bXgM&R&M_c!BzbP|a+TEQ(-2eMOy8KAr!<CF4sz0r3)7o(-`5s}*%}li8`^Q)t!hbS)x2DuS$I}Ppd->i%Lj|qiWWTj$I<fy%aJs`vVo9zdL-?_~=bLrIqE$~3p7Nh_IMNY5l@Cq`qnyw2b64`8Ieu_O<D1NvADa#BRTcn>3JoYElL`(VSQ~igFo9LF)cPn19R^)d=yY`(MyX-KL98BG-QUSBPi$51Kf2z39-+H)0B03vcdVq8PbG|01C0=3Hb5}D4JV3DN!^I(C^Je(8$Nyc{R^d((><Aqy%VI~-q}Mogg(3B{HG5e?b$O#ea88--7A+aBg>W@x#7z9zwmL0A^)rw888gvSbZ)$AZ+c?VJR~-v(bR!r_N4%GO6)lcpk&kK5#JA4)b%7yDq-Gs-&YG>7;r_>RL9Xu&d=`Mnpo5J87bnI-Hi1Nu)nmxr9?boOEC~8HGLNg#X)*<+Hfj-?v{ZC8YD$LQa27pY&JV1;@Gz3m6xYh5hc|qHH;%Qz$$0z!z#EOm#x^nY-3nox{;)Lfqlz6Hy|_X4q9nRBWs2Fsx!4D9lWO{SLn0Nj*AsC;5E-AgubeJAD80SxhdN$QPfss{8G~lc+z88E>#(>;`8WnG4QVBWavkk7+fKuJqAYZMR=Z=q3m^`|mh<;|qcAJ37m+*5kY9oa!(px;vks2*vzjXQYj<8Sd0+5=Yxb>C(I}5?VGPq^YY&ts<(2gFx<~`s1vRbs@p9rEoMC4yvG9`@?m_!+P+*ycB&8EhB4G!!RiJb7^fsmPKu?6qye``0$~!7JL{M!XFSm355j=ijQ0G=%^ITeNi1W_`n0>Lo;_^4LHQ1k#|o6VLa`Fkua=jGo>WSl4T%kH5`r=Vb$zfpv&by4P;FqYib~FpV!eC1ds3v<-uSWV;GFXkyus*Q@3UrjIk^k7z_y0+CSA9f6Fk-73T6>QeB9FR72=f6Lo!HKzwlKqw>KUY(*EhQDMARikVVBs(V9(H$uFg%6_yD=2Xr{d#Kt#pv9<XnWtr&4iO@%h^#WTVMC{~!NLf8OUs508#GbY8CzU0%uc;moW_IkhRP(Hfk2#bFv`P=Rj_99a4MV@f?L)M<BY>$%6{;N(=62LQ3&hOw6a+z<Bo(8aw_VCnmN=XRERMclF-G~0tUB()uO5w6BiW$nBY)ljCE5CUk+orJfxf2M}9@4eK?}K$ZOXTE<PupYaKJt3@>}4HNe)argc!-a(QGF2_~D3&Ss;!j&xyHid}g!$uiguOyyOwI78mpQ+qT16s0O-Yxxd>@TD;=#je9@1?dh4f**Fcf{5669?-2BMiwdEU;q<oLV$`41dvTI2Np7o_;@LI&A=0v%YNX2`}F4%eLl;fu4KP9>V~xL!jL2z8yp<GyBjq!r@=sAIHZCIb-*0U;ZAfXSy*r|HekA^?G4ox(^79-Z@4)CfGsFA_~HzzCw7R3iU~+zQC%HL*&Es_gY3gu*OlRT>|U0;uI0^O4h~+8(1y}XBN=<7jD66H{AXz;qCzm}fC59R%!%509kKp+vdkUQurTWS^FMbHx=DtWWQ=dNSMR+8=NNs$cS&SJ(!kjG**_=g6LDU1GRdXU)xv*3BA*I+k#!o)z93$$8B_o`ejx6`=&%*W37yid9KN}m_jd{*lreHenZj5#$M?^)=acVon5f9W;fr$0e~`LU8o&BjQU9u6HC@uL;(Sp)*|Q(gNTr0bz16-{G5)iJ@B8;B{0S-Se^Gj%dwgDLK-mz0>CP=*#((;%cR2ayv0Z%s9_iefN$U~k!<PL$JKS+zst_S2W&J|+#bT;<bk7@aKL{g<b%j+HOgc<P=W=`Yqn5uel18J!s*~zIhMi6);tWP7L*gBNsdQYN`%$lT>k53Bv>*`)Tb2dCTH1C`tAb>lkhKvtX~Wbkdr?*bX(S#80D&7DmQS4A>Gx_!a+^>HXeBFAI?ipJ)sG0OO1`2IF@Z!(9}aUW{1Fjz)3->=Lid=H(O5B%r{_f7R3#i75{^1jmr@o|c9XFntLkoON!vs~<Xcv>Ru$1~tyI2|q>8(Mbj(=h?Rm9*>^8zzkt7SOEGso{Q57qcCcVGDYz?}FspDxslQJI9GQWx|rz8x~xKS@fzNDzTV%~nwZLuXH!@<jOIk(wVY1u1Er!q@c$!cc9*Yu^)HO?$;{=CcZ!jj*wwxd~jFQuhnlO{?6D+^%+>slnQI>P3@U7Qvx+o+?F<-dvPyH`V$IhBi3Ih@G<HCXvXZG5S+8TaF!(V4zVJLT=7Qnvn?L2p@xr2175Zsjd2U1bfz=_TD&d;7RYmK$H3&XD?DlC=&_%QzjIjVzs;*NHmy5>v_TWlNc_cNKey!aOo)yQ!pD5(07eoH{5}$j49hBV)_-T&tOEuu@rfWX#JR#ZBQX*6ib>UK&ju5h6st`oXxhBzMtBoQqbuxL6N%uC=*y^P{{o?nqz*O|M7`NTY$?=}3*+`)F7flZ5&`OYO=lx2zx_85KlCf*+^L?|vDoA4%1+O=dz~tj_2VrK=#Bj9MqPZsYg4w$hbvWrW4E;o;rp27y{X)&AV!%LZrEr-C&6dC1arrp|UQ%vE>#;H9Nn9v>Or42Gm@S5?*6z~h0zM4*fgRo<TctukYyR`RH&c;Iud0x9og+pE&AJxc{^&mOm-F1MjbAa2t(7Ignwg<AL;Hc>JZMpYQ+T-+gN&b<-A@FnRQ>I}o`bzRu@$7s4PmGaC<F7UasM-7Ft>T=3zSGM1`m8z$CF3D{+c*Db$qNqq}S<_f=*2tIw@drfaqGnj4c=;PUU+_{iYh5g+Ple$9ATEr|$}qlOn6N7$!cc;Qb1GbLDmWOu_bNgJSOgWU5G~+IWLJp{blgDv3bebJff6V<;erS#Z~zBTh%Tti6TT2(2TG9O5<oCPgn=VS0t6-Ci_g<B!D)b*Pf(#BN)kvYfzdDk!wM6)0K*1eg_kdT0u@++1K5>-0RoO?Xru)10whE_Be;M9Qot8Hu)+u`ya-OX;6FX0G2~C>_xtDrCV+rR;0q~C00Z4G0y4q`px^-u$nLK|b|G>c3Lym$;)MpRzycB?4Dy6%1&%<t01DX$2oZ<C2)IU~PGfE)Qg}cMNQllMTD?~`fxEyl;6ef}sDMLwf1Zdyq6D5?z#DKYh$JuquOQ+Jw7qA<k>kk8I3o%j!wZNU?3e<x2rDpw3NGS~AMpul{Y<W(Pcw9YrVuG8C<UaTFhi^=s0H+Z{8&+F*tpQ=6B;te2cH63#0=8}5sM?cU^FUz!kD2gq=uIh)s?AuZ%RokCLReL(rLxNM8V_3s(?=M7O$EbB&Db<{>cf?rK-51pfkfpf_Xfdi}%_SuPbE34E+$$7W8RTbdMnEL>$pzFd+?4!Da;(aA49TqR0+Sn6JcytB>zrA_@TsCUgu?juZB&<5S&ngE^nJxvGUz@hMJBM~TID#eCrnLszE|5Qjw=mR+1JQ>2Sz-A(T+)Sa^3@7--^#@p%9tQ_SsEK{Xir0!b=1zpQ%l$AKn4Q1VBNR2Q2u4T@GGiQ-S=qhZlOSuaPI}eCm3vBT)HXfgAuyXFQolHh3chT7fqh4%wQ{Mm}RNE=1tRj5s5BZ<vqkv>2G(rYk4Oy18PJ@*>3q-@rA|asKf!fG$;wuD4G%Il(A@NGkJ#Swthf_5YKCP0A<l@Xh^I_I(2$K!`-bCc`EK&d{V->$6bP3aDt}IythmpEL@_`dJ{LR(uu2G%U%Uu%11WKNW$48RgNSZc;l#od+%lB2{AVF&J;DZS0E$y3?<gj`g{r5j&Krw;%piN+4*Z{)-Fhumd)bFuoI@-`kMuHsUV+nsc4oT<1O}Gx6KM)W}G?CsdvEp^-QpN^vM@5HEEp<3AXGvJuPpH<Y*L6>hELnoj<8xbkK1mYWU1}tW=Pk&KS7vtqz-h^dDsgKxD{V^{F{+-+%8U_SV~y@zhKF<j_?o2&1+F@%RJi%E63_s{KmZ&Z4+$hPkwhQ|DG<f^9>jqNR?JVO^k5}SRVaicg1{I>2ml0NAP5iuak<%L?QO$&_e>6Bqgx0;ly>38tf-B{FCx&9MGZUZQs?h05LHfOT-6g!w0Z1`w2(dK`E4CjhT2`$Ep@;!pb?HRt>L1JyO(y6e9_<<qA5jmU<epCDbi9tMssiS2u0GGf>egWkxWr1GYXbc4nnE*dFdqI(@YD0<Jwn^?;)TTB3lx=3%p(Iql&3JSGdv{<+R!~;TLhSr<3)`4K_mimAm&f>I%(m^~9j@=0%gdSPxJs$Kd2Ap<tw>{S87%QZ6j2+!HCY|GqWqp|RK---_WROfCmYa_jS#1$10fxd;C7RwqV9Gv!Dk+&fQe$m~kfu$n}l_+f6dUytO}cYLbl-JTMQ_E%2l<)et0=})3j6s2s{718h-+^@nc5tNF@6J!p=d<?XH5rUD7ev?qAnE+O3DBzR>bnr~-BGfmxW2s?7FP9zw`V|{<<Fe*Jf-6p^^NoVSPtLbY2o<#-!)aRh{)f(rOv|x{g7MahUlrKP&gmcAdQm)bfdM6r#%#Oe`NJgOFM<+}j-~p7-1g{&d4ixZwuMz@;#5GLklL7S(H6Ntr6}bQ)V^ne=e9&_E;#1iW@_WR<WT{p0S@M5l`7>?R2!1E=a-JvkX4=I9YZ`j)qhRIZIZQi&4t*g5x>bv>ZHtt<>V0Gp&VHTt4INYW?enfHN*7e=r(KPB?spIHgECRZ-v=dW(ZCy$QM0i#WiY|)E%A`uX(2Nl|7;$MhTL;mj>{$T35(ID9^P9?b8tX%_bFEUo4pbT29$j#H;@O7_<*)n(%z)<rEP)l7@**NB;K%eBxoI;qXjW9^$i5kRZiMjM_T1qEI^eeMJb92qZIX+h16<b)0mDHb6o<_ucKE78#rB+oY9~SOw`J65R-br_j)dMB{c^N*p1WTuk<iCBDcTnHTmuxR+DxJmd482yd{kUt)eSGG8Css7pj9DSu<LwaiDsgLBT??xY!!8fA@Oo-0@d^o^P#!ZsR)O|zP;Qr20-Di_#T@SCpOMm`Zz+HzA;Ug`awh%zpF6-Gn$3PpjEqGz2<|1HB(ZrdjQQWI|y)Y`gggZq2Nhn%c2hIE(<N%|}<g<eQBJ6`A$_}Bvy_*p=qh}MfH>PO5MfUXN;|8DKu+l?JUoUZyH4s^&F=ZrU-4<7>`n50_=h5qxZA#(sOulK4i!|D+eyPnTKn+R&w{~@Y?t1?>v*2Pte$X<hyHg^eYGgk5WM0iKqOf})59sWq>x&9|OMfJXN6VZapIp_=&{sC|4)ZJz~5#3mC=+)MSPQDO66se6!&Ic2{+J%HsfB?ztz!xo$7wPqOc6$N`gz|k%vMtwAMOxQ?EzKs;=MRDjDSWx1-*e|u8>H$J`0Q_WCbL6?X2MQ?ObRTL$`qAqcHZTI7s%g;JXm#olZXOLJv3ZdAMUj^HtAIApm=<&+8rom3db7Ugg6!PvZd5Sb9csor}t<}b7rgAfyZ1Vg~reQb?{=kwEkU4Dh$lKZ}C5-O|biiAx}dWz$rbRP0G0LqJ5u?o4#x6Q10HdF~fJmoH{qmPR5BxFcOjIQUe&WGE+W4RB(C>TLv7vvTKa~U@2?4QZrXKhNlYdp;X`)wz$BIY~w=@fgBr<8Hz}S+62<LYyj>T<A#jX*v$T#xxSGk8ogptH-!|rRn0(KhZ)#&4gqQ|yXs5%B=dQYGc@S;Kcx3E4rSlwrj{*DouDuYi(*=Pa9Errb#)t}Wv~or_cif4OqY)9#sqxEtavVLCQqu>$fK|t8YQluw+-5IVppKUjp?=7Sy|FFBC!6!iZ(+cr7?0lnf94|eNLwzqBySE$P&yMZZf>c`FhxkshmWJJV@KflU2h|o`w5=jZni_F0Sdk94sU@`q(>bCon4+I<Xz15Djy7Envd1X|k1jC@>XY|A-UJ>$&L`59Mo81;3vo_T>j-_6O#qq{@Ta2v%iU>cc9Us?sM8bGhRYC|}OpJ*5_5WGa&|9z(mZX~*wZ4J+{iWEVp@?>)OT@G_!xfIZ4yU&s_k(m#18>l4wydHia(q9`|qIVSYPXd|95b*l0)fdRF>#>)}VOfuHxH{$xoH{8gj#57oZD)DB|f4yU3V^7sf2u@JYM4@BIi>&EN*1AdnZ|b!z>VFKHFYgOX<CllSJI>rxET<RD&4@!-0rMB%-31T;jnr{1Naemj<LlqNA3+?)iIZ!dg^nyO-bFP0Ewt)^LBED5-#yiQf<GX<(5jz#1$F*x=wi(}tV0V!me0czJo>(=)`k?Ak5PP4cFJ0yXX5*Q=0U?9LzFTv-X}XmX-!pQ_PNev<Twc>4p}I1j6Dr05#4lQpTKpD32~9fD5(-Ksk{g+TXUd%L1KX#Z3DvPwi+_`KZK_aq4az4HleT5sNfl7+sx!}spIv=j$5F$N<y>_1Fxf7*W3H1qhByCE+(g4d@`df5umS_alURzmwUo)q3A8?E<sl339GHn(lEWOGcx#u3Xgy%1<yLsxX6bKL6DR}W+p4^o#XshuigY}j`LdzN86(xvEb%Xyrnu_zKtv36A0MWye>W(;Kc{w>j6ip7>N(rN<&BLXvMg+$Ml%>SSV#Sqx}-TEw=2A5lkWdUdo{w#%}BnN&rM}g%vRJ#3K2rvtFbbH#2pDWN0Z;9V?L2Ovcj~m|RsUxy=_3r-vEfICGb>m`SHaM4wE_O9?u_qb-RJ+DLX)(ukxlU^wCet(9+!Zft!)2$YHF08$w<lzXHuDxF=lE+mehdIU*IN?+B0nSIUc4blX3cPbRajcT8hJO*|s@TXYbpLo@^G_F0*scQX-e$-5hWYek+q>9?2gE+M-sm6s$`kL`YoK)tp`nti&It1qZ2Ft1i4LkwbD?RQjobV@lW^+(6JPM^2LliZ%DmE-GMAOH4Oc?+aA{6q9quHs<5U0r$(xTZXUg43W18f~c$0YtR`HYg|H-IUC7ei#KQYKaA8rA9SHg?t{_bVIwHv1==xqUpi$um%+M*pW}pAbREbDJ6lUo7+>0ksu&bLJ-Vq+CSk5xeS{VChE6a6qzPxE9WKOi;O`{Aewrc*&m<JPMjc@#N(>3Ee#+loih(qtS6sVYZez!7+^GR6tvgq#yCVdm0jMX#EZLlA<&Vs(AHX>NeUO_2T>huk^11AYPTz4pI+?95+VA6vCQ5tWW?)xb^y$e$xU%R2#ibf<cHPMLRfN3;}YLSC8wV|3^bMLV(e8)*sFT0{#hNqi)(%rN(xGMAKt2kZ6ZUSe-?#8DWB&)McH|Yr0Z<VEoapy~7X<&3Em)W^P{;SbV`W0k9_9fm}!NCCr2?5+e6(pq*6=Su9$Btq0s`Zc}HzfUOTHA@G)$h6HG5S!~)oRhM}ytFa4uF1wsG`xOM;FFQ<2^Ox&kEwb005EqJDpI))6b=WKJO<18N`TC_`gFV3YeIGDti%IB(tm0j(Q)b<cHgFumlgc#si!8bq@-+tdSTll|AJfI0Go20iTJz@YFs2IPHjDforMlXzLh{<0AS0ChwU%Zl_VtW)KbXj|fJ>ZM`WsbqBvP8rUW~IQrXL>rK?BN_@b4x$Jd*!%Bzx^BU9qNIV_4KgCtaX^v6^zbK^}*X67~h?9E&V!upn@MgttZjs!h*^OmzT7&3_RC3?km7f6PuOJ{-;Oao*0@1*DgU){|2h?f|n{`>#LA6PhqpwSR38LRHCXBYC;7+U9Y+KmoFFro_Ym?eux$7c#Fhp0Yl<%L|_OX1I=s5I77Z%cODln0RM;5J{gft=>5><vp7x+^Nxv1Z{^{ipXHwa9;s%z%LwB914I3S<fJeh#h69fA0bUX&9~HToP67wgd-j*{|}*<I0wH)BLSiggh$&tCA4a<ReW(4YuScc%Q{}ob#O>O_mF-(D18FssB7>1UQQ^ZRM{h&Rm*BPKi_5S?UManR_|O&vCr$IgGS8P~`IuC#B{QU>lz#cppeUA^ANn7?4Y2ButJmtsXn)ECAD1YpyYod0UK6_RG8nFFD*$#ue>xs=oO*2-8I5Cy`pl@uJnA+c1J$Kk4Md*IP@J<Y-J$kGsNNV>BhfvuB)(FM9Wfa0z3`TMPbPHG2m<lvo0rKymH$#~0kPmWdg%^f$Le)B&zvIBrHrD=LkBg(m>sdc6{UTU{><bxyS0@H<-qdc|<iUj?=3WfRX>b;$C?=9w%1Lcs${3#$<=GDvZ5Q>BC}NEa_A6Gvx7tj8{I)ApWg@D6STJgt|=rCvaQobW$vb-~o0_d2W$U3Alp=(E02?&KFJP+Gc;0TfiD`#0A30STi%5#6Aq*f^YCg&-n66Ra2~t3?Ww)`FzZpfe99AXghyfu@Kk(Ow_ZIYgS-iFShW;n>m#V(?3fW!yy-9M+YJPI{8ISvGN51!3B7Fa#2w7eJENST@3Z>BcCryyh+QT+&fX)C!n~ApMg;hX_}SJ!8isq=a|CP!>Fp5qBavqFqNUiW-pO@=N0Ej3?Ti0}XM2eJ09s$yW4wUOe_O*d#-?5Iobi29kY^-p5i!fH2~T_SqNsIhI2Ne`7pwZN<ACQ$(cKpSZ3$OJA*mdn34<2csRS=CHv4w&L_ZUGc<7A>(XL90IN)tqv0Lhh*0qWmIWf5GY}No`IGdCYU}LYvnGRFgw)3yE!7$o5vMb?|{%}*~A;mz=|=(13@g-(!bJ_30e9LDoi69bSB3{?&3$JqFEIZz5EOLxVsa-M2TKZVO%7q8|%MBAGTurr^Ig&D$CdA3H;?uSMZG3qRxj*Nuux?fR;h&XwivzU(Z0LHbrVAs19Y{Xs*A~r8FHGBMA*fI_Fvy8HlI^!=Uyc3$F!8`{iHveEjVy`g(0|`nk}m{3estY25<PwKmotU^f)Obh_fQxz)vWuuPdXVThz7j7wcxn>7nUn%Tg+J6T={dBlXiXfCyu5kMS=lgcUYUb~GR^3rG5fjKnTZ(I<ND<0~#cjRvnbauk(G&(^l>b34$+$M@+M9a`ur?wXkx^c2%5E?5~2ph-?;{+uo+Uw!*!Lbos?{GDF6#SFosTy_3N5zFTU(S45Zgin*hq#0Y^p`5()Y>F}%E>%jB9D_Xmc1Ox3!LzmK#2lY=^e_1!lm9cqJHd1)if)PlI!*S;t)DLPg9{lNpkpJueHMl#zCrv#u_<Cf)+YN{^PEMf<@y2BgCeviCU5Gmlv{D;nS8}yQMYh;9ss4nAbA>ugS|RvZ-Q==hXC;UhJOU05b4*C`$?%x;q&s<}eSN;Y;b0d_ci%t+A}JW2HK@koo+8fTBOMroH6|nC7?t@oIcHy~J|v^g`dE6d=k=oh55Zw<;eOa*=J^|0pvTn*kJ&IH5E4_b68ZUvvT?{YoO9X@(w+fE!#EKfTqQ8U!$2=2ghWlkOdVN<Gc4B<xLbe1`SPXdY$GlcP~r$fF2`DFu(_3Vs3_M+y1<G~-~i9y!ddM-a|t!N;@l2u@;5Dd6SR`2lOus5_>wQ)LbggS^&GrHxYo5~1xV3_4UjXKBlMZ;}R1F+cGVmfd10)>m_v<ReCehHF{7{06P^&yDvVeh(5zeROcOXoIzT?6{594mI4ZW0=XO`MV%yd__jv3B)OpUHr27h^XK(OGB~htA1`qF@hDUPpM6}W)Y6$z767|iEt8L!0=!)PQ9wx9fh3oRvkMt^xF+~H%xj*?|7L!wx!D8yopVrCP#uVsXIwf^86%N80M|MQDexx^dW6pz>@kPP~qqx{{2F`FgR1I-1UZP2)>gQ)yR|6%T65#_M?1xov0Wc4RK!1Wld%?56%<Y21!DvZSa_2q<myW`9Jk|#1$A7BX-%%;FFH(|GWXuS$mcYZ?04#e?!S0d0gCN+VY2KSf-*+V;&ldPwggVD3y4gn)Qvu-TaG3{vTd%`lb@dHS55aQJhajTCU^clE=_F${)wMt!tCzEr=YYK6Sc9uHvJIjOnDpUnE|hmb)7qo%DD32NvgjR$^YLcPADxg4bZ`uMDSdm457sr+5L!_>}5glaW65Q(Dv3TRP1^>TMz)g$Y9*X!c&h)O=z{N{#(!e?=-ThAwouB3}c5GPHSFGL$2{!4m!g4T7jLNgvQFuQ%;dTPj`5*!ggk*!NX1)5OqNY;L>8fE|QNx@&(!k_~2sR#mk0&+NR38?-Rz<yQ$ZREc?}M9}>;7OhF$*9^QF%&rbZnLG^J?<3O>(}28j7U=wnQ)f&1^~{fJd_lu4WCbkFXVEZXEYPwHvcKSYQ>5x(hUY6*s?=gUHnoisU1^Ttm1;Ul&W@bFgUM@2pe}GJ?St|kWxM^}B1S!=Uze<wxr4LfiHou?CRgwcndwN$Jf1G<N37vR`msQ5rpl!Fg(T#aw7I`&(c&2Io|4Oe69_F#EDx*7fZ$1^lT~d}jO~bTVIx~cO2v?LtzfB97d9CH0s^4|wMkkfFTTNtL2e{}b)ya|-242`UnBK~Hv!1P)tOdQ^QsKEV2r?Ze3HaeY;g-u)d$P}qZ-AV_7tN=(Mxt%VCLzSi?}H<`aC0*SxjrWzAjMza|XK5Rz0~N%_eIYqim%V@SiGL?Yhh!2H4%pc^pY#(V45fPz@2!aU1u~Y1Wj;Qj>-1t;)Q^HAHyuN6K|no7N8*@`<km8Y*e12EURqm#m_Fl#LTU&>hv>!EB_Y8~EyT_>bMJ&Uj&HyFl7?(Fk3z8xv$~E}8feQ4*mh+BV;tpMzkylK@~K4d?<&f8qRmZfZ(Wy??JpVDM{dSt;Xe(Ja{oc8!Nm+u$Xqv})hkl2_KeG!X*kM2)kOE8Hgeh-V(pBpqy!VPSC<>XVhy-($ZlB=b7IkzX>$31_3J!Fh-xHIsFbw^L4;781>_E}UZoe?>xU0!IX!QZXs5A$coGDW_dqCX;MO>Y&8Bqj8zFopuLRshX;b%Riwy0Fz&)@@6PV_X#|5eztULFHUd?9PGtK;wE_>K&cxhEv=IRX`SFmw1i6M8<W2145~0*CY{V!6ha6}6rLL{OA|~o8t`Y%sV$lOh4jk2YW;1^Z>TEaGt90c$)0;lnh`hC{RBihPA-L6x+>CyX}}|`{7BLyM>?9O;cK&&Xwn~J7a;<pObRkioZ7QILwG>u!ilWDdNGf&V^uH;=7`iFyR5L8;$6q76Opu=lKO$JL^!n(378n=sH8n|^7%)!+T}Ip!rI9vBjj1~)$m7%<<FijnP6TgqdTI(9A;hMIm*oJpjNtWzmR`NfYu#d15N??_x9Xs?l>^dS~IX#w;VAd6lWV^&rTyEbx#+vPd1>}Ja>oM*?%8u?7VFMRcd<plY?zjs8o+uGwcNTwyo0R>KY2Y#H9$-<{~KcpLadM%}NL?hh^?L;h%goE5?XC(;y=o6(5xuR|#0C4m_NW<S4d%>Qs`wL8uG61cRj3m;S{X3pT@YO|5731=^OvkW1l2$beftoOpl^M<qU4%HT#a`3^O(ex7XuvIhr9;T2cN9}3kyT=QbYMcy&zd#2WaV{7^<SM?T-oHFr0@gRZC508+N6Q|4UNDq_~bjVg{3P@{$0JArr)De`D`LCZ#pzlK#ZsCs9tY3GA;(9OR#oolHNjD_M3^cSK_qhDkY%ekA96hA2he<!N<Z3I99*#<uQ7t92iBoo1K^J7RYcc~@VCR5pAOnSLR=mOl)v?iXhgfWWla;G#7^bzv_Pfrv5fF^MY;^C=Ydg<Wtcfuh%N^d8<(sS9m<1R7g?3B?py$t)qtBDO0vRr&q9fRyP5MD`BHZs2*qJ&!w+c2kg2IC1XpZ~i$c*dCF{iU=86POUUlPEeQQO5ih546?vEt}!*cfo(zHyI}I@n8DYNb8Ue^@>qllzm}-TP?Yiz4%AYwx@I&+HU<A>!~+Li>N4;SU?N1y{5|c32Jn)l0QZnj&2aku59;8-15nx?@Ec$U<?0l?q^#YUixgf!Jk!k$9Xi%+R(nwWEsB4{gbvvIH)_3qW3@P{kve8#u5OQhVfht6=~xo?o~pXQ7@H{|*~jOqx6zo*diL9Ds}0*fHC7GXg#0M~~CO0e4tj4(I8BS!6`rfj=Ij;W_doOw3WkDcHR=%U9%|nyXn$-F8WOrplK^*i_0mwAgc$4_`+7SN@I%^V9%@Gcw8?Bsl9Bcz_D7-K2)?X5w{PX!~V9Lw1+GP%`2|MIFO+eA0#w8;csj#BRQdchc*ke88A}m$-q$e`zgnFUoZd3IHnuHQ$NBkxFgXNu3X<>(&|}$&c2C5+6?nYU@$KH7EY+##1k*Ll4UpftJ7hvZcOqh>oA7i38*ukpU{I571#je<Ag%PjLo23X7t8%M=_1<5Fqv3173UF#(PIN%Ss5tO;lao!^>`ooDK=Axj%%3}3ziKBFpnAchc~2V2G-@Oequ$8~`e-IRBeHLoy3eI--&Yk){VUb}2qx6a5i+cA%VXJru{Eb$vFpq8eH-jycN2BFawS%!&`<4B+>wd9oOJs`>l&IlLcKfv^PB6!Og)hMZ}fisIj|H;;u6$v!~;^Wv^kaBFIih#EBI|<@(X{3IaOjm95xDxJJQzc588$;<cE;v7@qriXV*Q9BQX$)Tx(BO~1T6N*Ue}P62x!Itw+f(eIn_o1v9E|w2*wN5JeTCQRNWUz=@E-sJoBB*r@hOQFD=yjy82-Sf&tayl*`%(KMKctbNQ@0_6TTdtCyr_ocWH@<dh`LiIRa%;6(|!{g^SoA#kl9ZvyHzAYB-t6g{VW0vFJQyysaLI*0;$!@<Ji*MWAdg6L#S%u4;VRlm7hC^$#!*qXxt&&E4QSj8K{_+ktF8uvJd(+Ty<E5g`394N9-mF_-oP9{pEXCC#MXkzeEd)@T#Zbo1Wr^?+q@OZm}eRHVEjQpWsZ^d7)!HPI{mt%C<5;#1I8D#&Yy=9T%Q7aK932gnH!%^~?1Uht9`ad8_F71Nv&D=oZ0tx+-LzLhVaH9+d4g-<P>4sUV@u(lEgC$kIZB4lVs36G8#%(C%4zR6%G5gQh=oQQjv<%idX!f{#!F|ZLq3@O8G3f8}Yx2S#`Ww0KUwD9WATC+{aD-}XYrxAdH<#0RSbL(mjp~N<Ksa0pAl6=?QX`2W*;Pb%0GTb%$sDJh7#NzWr5c3e%DF9F!Zjm$NB{)bfY*QoUI!YifKy_FHJ4DdQ`Y(Pia;H}pL58}W9YD+xQn(9>Q~LU*Z&BeJVsSvH>@8Gf3mxPT`SRNUi)JkO|35F9dmOgM7l(fdJ5ag{sN{FV>OV(`pk2gDHHCG9H>_l)(uTO_ZZ|#8bk5jU@vGRt5xq%X3sr;}*p=5)%IU7=O~m_!3luA>G5%_T8YH0d#;X(S$XpNN?RYE|3{GM2nQP?bYy_3sw5p_&Q<K-;ajHr`+l#ve?QQn0R~89?8llg?d5Nhq*dO?$EK-NEo65yxbFA+GhxGPz?E_mKB%FoRNC(abD7xkzX6ZeNOCe#X*k43FCFSojpMv4TMWY|p5QkW4M^b+cCQ`jmE4A}G{pvYWbMY7Wvk1vO(?S>NNn#!Zg6no|`212}siD+ik6Xc~yV#o_pP(sn!Bw<|D}W&u`OwY;uc4Lf9UhvL#&&HeD2$GtcI8CkLrTsNYvri|x(Gqw+B;=Hj(H~_dDdp3{tul&$&2Db-9mm6S89l!iOa&#Z-wcJUD9L6E>OF<#fxaZAD3KE2u@)Y`yj-;q!n<1cmb?$Tf{R|?hwT|_rSfb#yJK`DJ^m|#|%by(i6^|{X7Mm2nms_rT+{2pG3Is-;D{*A>|*hOe8M>C5x;Mu!;&+bxfkUj=zDY&|4FQ93mcVG%>d;z6oBb%Ji0M1{4BJ)S<YYPCw|H?K6&yH{sac?sv(NDVyN(ox56gH6?87JnSm)*CGnyxZ5Gy&*@hU2-u^E{Q+?KhkD>^`#6wJp`2LtXy+5{4ht;p%y3ucfmlbTW{zx&r>PTe;=G=b3T#D_Nd&}piA%GT@r3EF05vhDb<u9-v=APSP_V%m9Y_JN`-fVDsDoxCK$d&F&QK*OA5)kc&a9eQY9j$A$~RBkA7gh68Q34|?m72}%)LC_a-)o$i0SFFN1j<ZCim*p)lN-1o(nIWIB=RIG|EM5kjZ#D@F_#`1PRy+;d7QoDeRK&r1C}u^#>nx1w1n${e)+hqC(ob8}Fjy-GteWbTLa(j-zSAJ^f#TSD@*qYv**W-6hzE8K`c1PhfsFXm`1S8^eHCZ(9EAC8*$9%gSPfO<afWJR}|}VG`fXs!IC0ltJ(8<KS64iX13MRTud2C>PKX?66T+46}IO!#1*MY|X6kEt-j8`dNTz{2aJTMGoErT^<_wk+a*RH1MVohFq;CUwb2!`u*7p>a-+3L7FI)B@-ZU(q$-bv_5~U7n_Y3YO;WE{i@K+UpV6(m9nI~r2sL(Q0uThVjv*o1nWuqbz+zK^6!rF>!-2!LE#gztU&cnh0G?)30bG!Wi|)!2Doh3kenj{Uj`VI$A_S1H`VH;5P$<tIH#3DTIOgaics$6ONyTic|i{Ht$0elN_ZjPO^Wsogu`Wz-7p25d`S0Jx~slHCm0OxJ6LG~BB7#_y;qQ#+ZZP`OY`g`tqn-YJ{Sf?AvVXWNQRaGf{OnjSCkJ@Y11$Nk9$=2ja?J`E69wm>$#FA#|}*7Xo*ztpvIYed9ue<A@Ea}z#TJ!pN;LH&3x9|da0r_TClbZosm$l?pdiRtaQe)n==l#0gaPq{`aOT!W(;8q|?%)`ZF5q$FfDU-YC*%pg5Ut=|p)bZq}5R<fPBMNQn$VU}0<i;xOk&-ByY!9?m^bFcSVt2T9|g*$Wq%z*rG*Kj<OE2Ksh5VYT`CMt9Kjf>>oLPI?~>Ti=wj;cnICZ!u`9pF%8lQ&%Rh^Eu=_?OGi_UPZ3)%t^e_$JbvQQ)`YXN9nGc8T>#w4XE>T&J}^8KZJ0|t$)*SqYOm1!W7ZBU<JxLl7DcFW)VUdazt}|zTXBT8{BUIM%RN~4=GUP-e8UPdcnrO=KOk{&atDX=Q%7+O6ho}^6XaTXCPSz(f9Ps=g^=^GCO<$#kM9VOCX7evD*Tb<4iLU-99I|%_~V&Rv(U(G0s4sf(7cD5CN-;l&#@@$iKPJFliAV_VUcD>4;s~jK%oJtB7dwgvW_zGB14S3N5~cM)-6DLnA2j!&JM(hlD;<_yc>fa-#qHx`m&BwfaCTc++x*4IDVQfG;uklIg6=Pb*kH@lzM}1O2}ekA4r+Ob1L58YANoPh)iZ$#xGBhge?#p&7)^Po18ZAOIfbaW;p}Kk=*q-jrQQl8U(IehT<I%y*iKQtS+u$~_M;Crg2jnwG*b0Qb4)WJ&%llC2-5Ot`8~1^pV~^v)G07Bvo<%nse*OFWbFO#4C>l$nI`6)H>%xqz}ei?TI<hsxM$VO1UoKmo##{GgJyX#<7Rj|WBdv#}GM&@f`XMA0E{abp>zR|~72!o!+N;TM`LpSA#oe=HWf>NLTkd3G{=fA|MCO2PtP@ua66&_Ettu2WUxOP;&M(fsz?pbl4OUDs28@~$ijugz=_+Z3w>^2dDnH(2g)*s+Weq=wShFQLg20;udIPpe5#kr2B%rx-hJBgHziu5em-!W+eywsoFsieI$&+sbPWrQa`5S#XH+c~mU~i9dr2Wt<{x<c16cF8&xcj-c2KZmbvt8IbKFOYK1H=?&Xvf}V^TTx6&kPTUwZ5VsH8VD{kNI!vYL&I_6)GV)9kf>p^$xEai$Ww{+CQp*uS@)5xeJ(#cZA52K0C@eYV0{%1@@I~f{i&M77RPv1Rz9jru?G%)U&I2c_viW7^d^SB(sG#3$qPDKAENmlBwNryRnUIL3O&mLo&Uj_&#)V{ERBdKiE(hllzlIx}?et!{Uwx`6SmaSScmaHe;K>IB13W>$fk~bk&6&R}yeCo3cA6NfmH|~QU+h`u%&=rh%mS5=If(tNOM9Q^LZN7u=ekFlK6JZ^-rSSf`@SiH%6`8(ITMv`_%$mZ=)}m)mX@39Gy;$Z`%ve{W?+J%2sY}~=Sj_DDSH?>VhFpeS2;77Y%n2kdoQ>VsI;{=GFBK}Wll6WioU3;FcyC|s-01?*++0eC1T+_J{NAVtE{|=v5TRex6US3>MIyxpa`6NxOsA<t;O%Ow_!>LK$?Y=5>`A*whPNVdzNSF?|Nn>@ZfoD+)<LL=UD5<O2M^<G$ML2*9vfc5OnMYLnE@vjK==8s%|Z*hp}Uk{Ma$xU99ijt*d%=7z~D}va-Mi&=P~4q&g2%QB7G#D)@(Uo3bpX@Rb{Hp3@pM03wGgpG+evm^i<XVLrk|!04BTHA3;IDqpVN!N-Jd=xD-=Qkg1xw=Q;$y8*tFu04F|EoN$Nl;CFW6$qs<zw$BuBuq-yfzp>Ixl+vrfqKGoWk^A=nO56WL<`_zy8yxg7gK&mI7tqh30k(<Gm_zdwC5iWNR*~CJofQ9e7X;7n!9*SK(s+#&o8A9{Rd-w3pOs8Pu8(-{WG<i$Ht%wC$nwqE|aY$i1mKBecyw}h*Oyf_;!lfWMETP2Eb4oDK+VBtGeCp1XRXd;q{PED`zW;Mu5~)kW#%8FIa6Q@7IHM5~$1ad#^&hEj00#W8b8{EsOV$n-n9kk<{Du@bC;5c1Ob0u;VE+xbo$lMz2WI*xBysLQmv@(q2bmvOps|@UD)w^0c#8+Rrg%RaKJiFr<Yvp3$RuBH6l^h8X*}(rp0>sCl4l3jSS(bUz_(J4jE)72@z&8UfdRsQkqJa}?2cB_lTd4A>KjODYg{gMI`HzJEkHNYXP3O1yj<W6Mf22vcspHky)lKHBcuBnj1Kdi+}k_PmHWb`Ev=Gg=Y88M9~qr2(v?MbVPE&Mvhb9(i^^WG$DJj$~&h{ROyDf!hn|jB9uu(3C?)0Okopt|fn#`1>-mMNCSZv{jPt1?Yg-x{3EPAaFrlkb9UxF+E{&Patn_SbmHGI*soZV%J&Y0hhIvfWsqXJgCRmvaftRa;a=^7?%~`Y)v9=1}6eW!U_z(U;0>c<;2;BaWCRB8bzCPDPMyyn$nOULKx9WsC2xL_7<6IALNLzQIdE}@u87E8XudtHA@+S_ERr=olGQpu7CrNHZ2uA8O;p>#)9tcM$RdkU*Y%(GT@k*>aGUcTIB9<XU)|CiCP9BnO@9c!UcF_+<JEJ?hBF=)8^-#T}qW+MJW}!Vo!6;V>+kUhrUNmdnDiC!Y6z4b#rqfDJjL=pFBdQ&`p%GOVi>?=^lA&pUgEO<?rt`9bh?#2$@T^RmX*UYjKU110*Hb-S~ql@NMR@`<JHxhh}zwbJGomZ6b^MV|F4)msp0im>0gie1KkXE1*le-vjX;K$yl%Hi6|tR%fzQgR|TMxQdN|NOT6-3k?$?m$Ii_+(2+{0Egj_=Gtyi=Psb3#$^(I0V+OcAFQc?sr1g>f~{++DfW&_qm~`?8}0J82z~U&U*_yAvs_to#BfmCi)~j7A4-b=2un_|2;Ex2@oZwr2PG3nsC7T7@=Kggxjyb19qRMO<){0x1&Rsnl=qhbf8AdhyMEt<0aOvaDkq7&8~eaS2v16RYTU9+o_n#&cncCWp+mT49(NY${Uf;>NhW<y^Ek$^BmKzwb{hHCM}t&6At&uQEY`PWD7Q!2M~xML{e|HYRh9;3r?qV&kkMLH(wG?oZe%NlE{r2D0g&@W58Bj`=>}@LI?y|y<@K9$<(?y4AcyV-an~4!P04r2)L$yaLU43p%zBAI668!vAH008I=W7IF~AG_UmO7*E;$)YcaP}b;7JTW!ly$>*W>DhZm>oS)Pp081gl+2dk=Ru2aAw3hNi|D>;eTjVf~(E-$-pwNC(`|F*W?2-}c2jxlx;00A9=R4c9ErQ)<X*YyU!%n>1co6e9n`%1F;&O5tUF{DWdA&)PXaXfvMkzfCbN+mh;oCLFTG=vg_EAIzE%(Ss9)-zzeX)praiHcA&*eyHPWjo1z$;+9d7vf*`u`hta}et1$XNpZ5B5VZZ)%^;=8=ZA9)J8`(Oq{?|P4H|g*R9o+k`x@xu%kce(K&y21S+VD^cTa=99CCeNl-{+i?dkTjKUbEy+50}C^ne*wKz03{NU$0*nVCL_Ngl^8-q#E}Fbo6)$gOD0-BI03R1~gz^Nr0f?oTxZF--$VY62qUi4VMsw_;En6%)`_H0Krbkc{$xKIquuStJdjl~~MpgJ<Aq8CxWLMjfo)#7p8T4=Dks6Jfaw1>mOCu8Yb{*yRW6pdRMj^eK-rcG)c_CO7pWayqK*>0Wz7Ob#)a@NUN7@k`&jl}<nR*m%-$FZzZCTSr8l$7r&H)Tso(k+sW-%0WSL160Cb>Al*FSE&^B1Y)EMoCDg4E;ZC!<4%Jf6;MHO;KoUayq+-$&V^DzKMYV*JOg_}-dApFsz1BHnYNBcY{5ZJs02Mpn2ZM%zK;3b-L>)_uu%qx%34$}U{<%GDs{j{8iX-C?3RXX?8cO7bSbMhl(C3IAHo$^OJlv$FSPDaUfqre^qMJn!GF^trfA$RFBH1sT%lz4ABYkDBltmRgD@n&#G52DvsE-)67KuLc)rJS6|-eO$<@|Lds|QJ^ua%>$FjvJ0liU=Wt|57cbXnc`4o|=L?DZ^G!Oz=3d*BKvJKUjVC`}3e&=t1THL4qEFy|`@nb>tB*Nq;QkRrm<%5ik^#bton<AnuCB>4FbrqF9(>JAlEX~5f{7)9n4YF5sPFaStpgt!C6hI{=$BR~kXE=VrYc<uW)hL$@1&M+qsL7vRTi7uKK_I);9xpFaXsrMu&zf{b;2<)iR6qgBjS?qxK~%p4L46_sx-I+$)P?XCud_5h(Et}op2G-Nt9Kj)7G9+vJGvcEz3J&`DGsz()nKLC$Hc{~{kH`pJeY<HC2v23xB311hO2R!C_uP+taB`3Rv7>ZhE?<T5_Rx;n%awkA~ZX^E7Jr#9IR0_yiiUB+e-*THqa1cXx55IIH2)*CfZ&)J;}~_LvgTPDA!Fb4UVVqc|9dvj{u!VHol58cBFQm!z2carE7qo4km+i;y)_wPJu*_{^j~06k!-JGmo9VlOc;RX947cH@;dE7KP>~L`)cYz+}?FU-VJ2BL#-Yp;Cbbo%C(<k=Jt$l2s|tUQVprqQB#-I(8%foo?Ekf3&m#`vF<3L7xtkHVm*=A!y5I<^Fx-*wwh<{QJ{_(XpWE2K5mh%`E0Fn8`@2x)NTF&Hgs`8vH6T4(KRLQ)Pf4!UY{$eT=rp*gssNNNk8*;XnI^C`a$G2dJ>e>~B|j7Y9+d=LVIW3vBda#D~%yY|%h+XLo}iyqk0m%C4l9rW+zrc%@DAPRP5PngsI+Nh%D0GsL)&!aaF}m|Gr<kMXp~!A4U2E@45y&>bY22%L7cY8IejA*VLJB~KAJtYuZLKZa1}^Q5F24)6e6K;SGCsdvkN2XoI87nz&yTEs{-6p)O!9^O7N>gB+eU}Cc~@CdQ!a^c&ot#-~@Q`MT<uK3@Oa)MUKr^qFd!z?b<W+%KO$n2{cPi5l}$Exw9KOhWhKS(i5=Aic#<)G)%FbXFNkNF1qi4NFUv9MmzGs2C+K7s@`PYw}#8&gr8C>YjCyI^JJ44?U*skH)Qx0z`z{mzL>l`GwJ76@7X9a>Q2RaK<hRU}2_A)Lv?$G7RAv9zop0eoCKQMTuF)_;@uIksF;H^cN9*rXk9*DPtdR)2?X?~{tZHT=VR|Hx#SwQ^MQg7)+wDKl#2e8Ek0JSJ(}&7Z9Dl+KNT=DzpSKV$_T0E;;dg*#9MsCLy(OrTPsFiSWg`awx2bwY~EAQC0OW-h7m6DVTa^S~;Kr?3mrz)a7WRBon<a`qH+kc^bYHsUJM8G0`ge~lUQ5XeBI-Ac<o<$20fLWpfpEIXR-Mzonr;R2Mc#!_P!Bn1N@Mr$n74%wRq>7M1+NwJO~BnlB$EOce=@TRAd#6*pB@j)R?BuUi-@uH&hSfA5>q|&CZa;D-u61~UA7R%7d5@f`$0R`~Fubf0w1}_=|z<wtNciC%f?l*^Z{(goCwn?#Fwi^8eeuMFyfJ2S%aP&YuTroyl$BGZ6=);*4*%7w*WKCyv;0X4m#yZGIcZsXNE)*pn>&`-HY>*3rU?>(SnbhIupA_y@?S22Pq`=;LQJd_nQUFk9D0&n~z??x4-LR!`P$jg03D^lySHfn=biU`J4hLp|NII=@Ux6u%J16erV8PG|C>gX5y4i-}-Q-n-W1>{)OD*1>k#Y!>qy6F*FQHT0PvE{jYsxAz&Y=AN0t0KyQs3EcU_Q}5`8YwuA=8mUI=7k#6Bj9AA!^_Th{Jf;q=_vN)Lxj5>^gqph$Ttl1_1*W>35JPN)<qvXBnWNoBZ9zsXf`}m`w?n7vW<K+COhf4DR0@$`k73ksQi3J$Ye-%UL2PAX7w+f36&d^f}DSL&E^^-7E|2H8ST#)*&6h*GLvv7WzpM-qmF^ESqvfzU6KKLD0=%o(3GYVZx%0zOtw|%40SJPD_4CQsW`t#KEcq#lrX)QV;;_G-*Kd@x{8~4xY=~pAeDF+{l6?NZ}QTJzlF%{aa0roMc}ByT3p+Xu;R5mMk;u{HDS1w+QA4>Pp!P^Z0_eFv>ZS%J+etAH8wagMZNms;t(Jay<BvPmJtmTkOD~n_5U09}(U5=`4#W-d6^MR&oX<QXIv6KCPV&V<}0lisv&jL?KEC9kqal6y;;7Rd<v`gy6=&`5Dd#Of38$2v>?&#e<)pu`aUq&qJJO<0Jn3982q6b_bFjL<eO$J_N9VCYO9*;G8rFHAkEs<-iQ9^<qascczV6UUIM*Q9wAn%S91H^9!dq196dx-xn>WZ5lmzwh$v%3?-;50AeI5w3t;~0+YNsS@EQ+;eHJClZQh`5e(4`;HAoYMh?s4g8(X$Cc~U9pKuO5iYEIYvHJEA6Yk9$UzwkvK!*R(Pu*&nH*K6%gJW7@V-J(7Zjr0#2MRz3OzpmsXLJ2qf#Q>$<gYy8tDB1Dy6r71R|=GXT6S}^+h4JOwB4m^8*VIUf)zb_`i<p}4Ow6kNa^+p?{-!9?LbF;{)mWgn>@rxzN;TaD-s~1dPMqqiK3*M*(ll=tdhv!5>A)^o&a=WK3r9Qgb4)Xa_7dh53AS@lD%XseQ!H+z8M^a;Us)hFf4c|3vCf|;z5sVp(G~pvh!~n_oo#^sk#3vqNX|~nEue$`IRvhXOTUIH~_Z-%ozqJx7^j61K;GSEGS%~fs|}GrFi_RCJ_<0UW;#ljb!*<Sv=HP&obvjD}lMh3WDjiN1E5ypMP2)wAqmb>eh{G=Wv<AfWQ?eb*a|&3Q?nRV>T6NVIatl0(h6@>IcM<ySQp_aIjU>Hy@?$3Gk}8)&0kB@^7sv^Raxzmx#t)A(qj+YqtVrcSY3Ru#LLLdD#B(8TF^m-aQL!a6NL+-eTt&RfEuRdRF4jy4yB?Jr_UbX8#@QW-x(iOQQ3AzTBcD%UkYw@u6}L7!rTLNlQUwCLYuQ2eyV-e}dQuhrvm*dmrA#tKA1l1nWLsFoHP?{Ex3+CrVq-{*L!cF)Kpl=FWsxCc&~sOcu4H1eRTWDK?~-QIDUqc+{qqyWSFBo11xbuE~;OX}_@#cOp)%bK1W4?6c7bwIIaFV~nnXOVoGw$JuXGt^8<iYM#!82#+J)!)nL>8bxHYI?eck+a<N~)Px+yhQXJduZ4sP=#1~y@?LDPK?I})@>YTdU-I7yUUF4o_BTOy1dvEOZn&GVq(Y)47lf@6tnmW>e#MDeF0%S55(A&KcW6V{*`@v+D3({Rt2D#s`sGNDY%Q1qzXKyoYCF<wlEQhaAkzQNMQdrEZLLExT(je%5bAg9sMAMO(;2D-#dZw3)AOI0Y19}9PFNk#o69JVI`SM{W2IT7AEQj$;a3C>YZQT_20PE4N6iYtz0UZm*a4b?#QtTVDE7<@uA$&{&Rl^z8C$jV%sRCIk4A_FEFi5oSPnfPb>yeIg71TOiEjw@pfNWXCGn%6QQuK>rX!DDxh^wXv1ENB)z!Gil}5OHI7<@Y?(%HU*u_dIbUoA0Wf{YuF#a2Bfaa}ERJc2ITY#=*zH6359Z=jD%d#!xgBo-hLNvtwn_q6lvc)cxz&q{>D94^f+5p9u!8|pW;gR~YgQHd#^ob;J8#H;ui8g>jU2WE2c-urbtuv*1JRCBPP<~02@+21fsM((nTly`U9T?e2IFikb8^uD<&6YWFrwr}$Cj-(-pgd!{JIgG(Cd_36)*kg9z39;ph>-%K2G5^3?pp_HP^#!1ULDsw>Ng-+huA248{SuU23Lqv{I|Led+PXoK1;#t0bqo}%dr?y28zX2IH5X6_ZgLN!JE!uogCx-OS*^UCtqYb1kg4eN@lC-l4|h$X7}h;`0|Li>^a-<|JY!L+OBJxkzID$a+4y??ykWtW8r~!{}%_BW8zo}5F}d*`MBny!7QBoTn)$<#XVV~r31~2Ycaa@kan6HD}n}$PGQLH>IT#w&W#ijb?D-=L|kCIXGg5R-BzQIwkyiRh@5UvPWn5I%3^P`Pa;VQg4y#ERMM(;=7iz>H{?sKpoIgreDQaEHQ~Yz!!ZwWbB-%IEEv|}2+)1W&fILH^U_uJ)qE89M<=OPNluJ^E<}NIOP&g3U1P4#$heaWNmeC=h`&RPFHBy<BZ)%FSk3-z#u(w=D82jt?QL#0&kld$u0U05ZGP3u<-JoZqALdA{!_<YZ{vb+6taCtgoG-Ka5_rcK)M_H4l^$<9-wEN`og=ONZWtiV{VSs*lUgO)!1Za(ld&S*k|@MCZ~=mnamqDknC_8HCk;%dBm%&ddXt0<oUx1h`9IpA(pjnTl6SBA5vB3;g%D3$@v&6r=~s46qTi?q>IFRq^h3-g=2-w(d_L@BuL8TvxS{|D1C$e<cYzBf#Sk~C)k{pb(iH3U<5}C%Y^O?=1ah+YRo2Rf#QB#gw|k+^Hv$MyXX9XxUx$`%X5>YweVR{F{=Q$7#=`Td`mWET}sa$E%rq?m-vjzlKpyFo__hQ55%nNkbtX+HrwS(p@GQ8p2$1RIHnJ!S1PoA!`<WiC@j`FfuKX5IP0^rsR*tsW6c+L#~6)lX0<#cqz?Z;PM+!g)HZVCObU7yQiu@IMuyhUBo`Xo!v*PGyD-=;a6ls4RP-1p`*HlA#zyJb2Qs+gj~hNaoKD;{9EFgW2Nn+YIdJSj$9u3-bKZzfNH*thjj!;?6@atw6!_rjLh0p;6l5UOT${nwn_cPaSmAv55ZvM+%~bFurEn;-B;(Ugb1tKU6>;<POM&Rbvr48U(!N4r+f3J;41U>J39>dd4?{{|!NXeI5Fazq#ZM62#qI~Ht0CQeIwN!C<}aF7#9Yo6)Ml6a^5kr+77!&P>HVnkEs*2@Xu}DxI1nvv-?7bG3&Z#LL1)A|M(`vKA`b<C-t)N+MFt=!*LK3%<OaE}bP&sbdw+LmVa$J0tdZ~O{Ig}CRA%L23KhACeOUdsQU9Dp;EGWb8hIvSu=eoHB95{xgLZuSGpg2CU&%0am*4W4hS>@cPawLOMW5lg^vFolRyk~5WM~S;lDg#ei%SD7!b`A^*=ESyhY3uKa*oI7cQ;PxR9k9}xDU!B#ox2Vc`P+(6_O3^?9hV5=5xvABM(z0T)6Q$UazfL>o0W=OCKyVWOdZ)rH!pg0GQ{t@{@$U=cm))?E3~jt%=NYh7WK4{PRXfRYC^+B;0r7sBgUwn&vYyXKrqqES!$%t1RD_VYJFVd+)HQSzrd{MY1yE4o+(^;df1rPt72ZW9jh%yr=WI%ZoRc@vWdnkZlv<QulBh>Lfi#6P4$3Bw+QG)f!~$)5n-z4#+~hKAo6CT#q%=ltRrGu9}Jh{bk44yyY)YCEXbAD3x-S>Xx_`%YW{UR?Sq<IVJ?ZJ>0;AE&#3cm#=jxn)c}<-Gxe3TY@Kg>&yMT(1smcI|BlZ%mi|0^$);xz`<{Q5kY++%qiNZTjnS$9$3PqPhu;`R*fg#ihWFx+epbKmQYjJZD&a!m3*#@K=zwi0Se(hmRu^;L5{#?UiYkuex!qzO)}#a3^2wX$93sklO4+gkJIRc0IgvMP3lE{*gvZD^AVMZpKUm?F1Rsz&sswSz;BCGF6@;So)}%k`9XeAMGUf0LMHqE3IpI)qWsFfUIkBid)j8Xa#kRx8QV8Xw_trVNI+42eN*JrUq!tev-niF#}DG(t=23Q35d>02HB}Kw4z9C3mU^zwjNV!=Xpe1Sj~>Jc3z}|RcWxLwm+BOz_=iz`-QPr(SfFHN}5iHU7wan<tU<N$$Y;y;H5_7u>9fdGnL_ClJpSnR8LS*IEY5~VY>dMHS12+f~G2;7Zy?=3aNb)oq=R&UI!m#;!9;(!<djlNl7*HXuMvC87S)G<2K~EaCkOV&+6)2^#xwcw(RL4N{TDq_m7J{B>}`u4=SF|ZslKo!lrx_^USaL{C*6ZEB9^8w|?&SHnf{^8X%i`?Q7k$h%?_YsEsaNsuXW1>`z}X+XE$JWuXT$>Qk+T;KuQ>|Mk?ztdUsy&y|+bc*AHbkDLlav^U(As0qP!2-ql{M~Uu69VU5f2MV=14w8d+#+v~3*boemXUcxi@88)C5=FBGtezGx6xZLwwAPvjy`~*~M_?@lYA4*ygk)is(X9??Pk@FVp$-)r0DR%4kQd{M0Kr4vYT3{$V~#4IEY?xn_>D`P_iKluNGZv8hmsn&B=_ZGB+^t`DS#;44C7ebowGhoktajf;sdVhY{ui8myq1&RafB2<tvrgXnCPQR4ip*3Za9sW5?QDEbPdlGwYNe7ooy?l?0pqaAlf07`lTG<_{KkrLoiEIG%S#>YiHP9f0>bXitr5DNl{91WJC5c0UpHU``_y2?Y}LP+@nJMlME1pu2ZbmZp}-cf+V~T!)R-T@8YI{4rCxOjI3O8n|e=yaX7dm3MV4w0-+etRB62=S{FH$onP&o2Y|==W<84$UJ24?WEgM33pjiez?OgsWmTVHl<j(ZO*>@=Z~ztv!$rtma-uT(V&D{Z-lLT(TaaSr<~kO&`L5Lq2SRK^P2Bz=&eYT3w?dZ6*r;Oki)nDy)enE$aG-9F^aW}sMb#-m?74eH#GN%$tYG$WxCpg(P;Ycpy4N_F6Nkzo%s{{XrI%f-JctO>wDurN-3>%bdd!L`6>T^B!x+Zh01GQMJBQqhHF~_)>W4smiPb-r)k^1?)1ngCi@RVesf@F2x{>rAhxFgcdcuXI9l|k(NGv$oN7E;k{B56nPjj=ZO8!x_r&lM1<p}R0{I1?Mr8?~DO!XCjx~BqpgGjjr~n4&*iIJzqO1G8hIoS@vz&t{)u;wEBnvrbD56<8=HuP7o3i3xQqf@%uuH}0cx87lJukM%fy>c6kYeuCzYW@tHO;}l?Z^KcE#qOLW|5+DoOnfJNT2u4AE+C}pC}ZAQYh6;MXym4HrXX`q!@9C1dffly5w?6{*AdrGnc&IEtUq#O)`Jwl<<=3Vf9R-(=|1yY&MLYz%Z6jEw-3cAQxrFpfiW{BE)4RJ$YWN3pB<VCXZ}`INWu+Kyp5P<a`j5MzS>W|9U;vrf6Rw_nN`s__cWLnfdRKf@8dDD`Cd--wCw-Tlx;e2zo@oj_}y<P*J+tYng%bFus_PIjJ8#g-sN}ADjtfG#_ZSo>@^7uFU@q>t>mpQ&T{_H1mFUM`o{c-ZqOPP2rA>xn}p0(15C9#3kR_iE#!?-+XbXyF65fhYOjUmhy2}Q*@0p)~c?wy}<)Y;7*p@X7UQ91DPR<4T&m|{vlalEp<1tl?K3S=FK(rA&q}8JG-1B)9bM&O2&Eo_dCpU2z(Nx16?8D7l0V*gdd_@U+DXO9Q&-ET;9hT2<E(M2vQ)dnH5gOZ+SonNqCe{O;k3r@S(xB+#Y{3&azblPkpc12gsLIqYw2^Q3Bg|a-BdB0z>1Tcxdj+NQtxz>R}c8G3^5|9cTj90P$$WuGrJ}--@$10V$P_=B?a6wSX1aYj!6PcqeBlF?aUoo430RwD|`R3g%p(B^8uzouaTo{r{F5rgzC`*<E2yKQePXR5(>oO*2*Q>n*(aa$#kOqZ8v)hpoJ1n0jC8oUz4Gl2+WtklegoU8p<)_bMkwz5Exwzx+lR?>`V}SFUwx^gArr#PKK9GT=bEbxM9}s@pRynIYMzGb&R@VLVQ7da{fp>h7t(V?+|~JF}@IPkd0v{##IWCkDk~#ybBS{=97v0gdU%n>frG<6e4_b-fSRH(2a-2zj7^G*HER+UQm8%nYxtE##pC2;^zNEkT2%M<%DKcva;US&ER|3bc2$_3^k2kp~kik6?2UY=l~L8F~x?m(KznJPt+V+4i!{X~ya~5dq5=?fq3MvpW)545}ybIprPEWVP;J4`}=%0zA%JtUCAZeH3bllFZ<e3;%y17FkZS`g-K5Zypp0rZ^7o-Q7&l<bQsg>@K(}>Hn!xeXWym+J1aU5c;AJ{yjADuCNn|c*+a%jg{#koWv~!bGOZfSj`a;rPQdebIo_Cm3x6_NFzAuOp#t~9!D%kcAhM)`e|zDdgBfbLgF!>q^#NY(gjC{5D`azIH{!2@e@a8bKes$tc?DnCNf58DVcEB*93tDE>A6*-W@ZTJmp4}^JEJ6sF<d24Zd<1gPgQ<9)0_-K=jl=bmy(YT@!NfAtAWIDO9}Kc3apw77gby{jXb<suzPun^Rrb+0VW$Z&bk@f8W4>V^ZM$3v2Vw%!Dqewn*Kd1)r+~T7yuV5&v#zJ!^8bkC?w=F@F<zlfv43{(1vcyW|!oy#fqMX->)xeU>Hh$1zGSLgHzsL5e1JMSYaScf===h!6I3az7p4NFs`;SGVYM+Y<5PZGMY+!i6w_%7?sRKu6OC;_HCw&a<;g()T&3J!m`M8l_WO2EeXw>xT?f9Vir=UVjNa&rg#nk&)toD~j(imCv*j`N`AXj7KPd`#vKmpH5u<;;(Y&$6h=7ZGEPL<voF%p)_PtI6GS3fFx_QRbsc}A05{%X*0N1;WtQ-Mw0$xGc;2;%svq(F{$D)*wy$Fvka44v`DL{JN7o{$h)iI49S-^vGA2CeYh@Rrk=P~T1Fxf;U5P-mbulIPVo8RZlQYLcf@LirI$4GvCTBp?{qBx0&K54n(KT@CA9Leqzy;`#M<8wrBm1rHfmILD@qYV)hIz|v#$iSt0Y3}4lYLH1oDgwI-25x<T-_k6<Jxv3{lhpdZPM~+l#}t--!V7W2@?ldbOn-cryz3vqGWK4R5NONOj7jDDgnSjD~tBca4YZ0xKFbo)(W!oMOJv0MhA8Ck6noO5R2iC`j>$^}yKQ9%-Wk<$vODsjxLd%fN>vsDr$!{Yc>a0waJ>pxdMpiiqj1bP@3=rrKm{?pP$H`)pD=*jPGs!*nU)L>DW+XDWziC~l={NuJ+3`MYpe+FhO~uoL}X$w!52SB<1%9-eWgH|U4X*Y;u=6ad9kfFq0U8_rHl0RWH=HE^wBiU(5+)>PBqMb0{opmfW+v_0MTKrvN6OK!nnvtyD|PFuX0(5;{XVehb6Ctnfq8Bk&$FxI?-@G3ZD-#&B7AkR#<y<?OPIPXmEQx~Ms8VZC7LBM<H64iyJtT;vk$CDsEW=A~2>I7}g11S)}jt@TzDI)55n4}922|QNYh!!5D_jrNh=Cq0BhyI`hIvfh)#2zDz`6VEvxTeVm&NL0r2O?>L%!gR`#qEh-dzEk0nRI4|qI-dTpxho<Yz!Q-fUB*2iY%mEJ3cU3&xD)Em&kvL{>@W5WAEe<VLV5%?S<O<org*tH}FZFyX`pu#tUnehhb|*5fpl5wGEKQJKB_C@N8P87;;apio}0o{*%d1KYh7%TTAFynqM@MZeWXikfpNL@=C3djJ*A=88nm5mN4J!9kBqyzsS*7Vz%ti%%wO_zHc1mjn%oh<Y>R*)87bI)g}A?I5NF2|0u~nOyqFu^Pe#Be-JnCNxh(7zc~4ErZo(Wb(WtHCgQ-k%h!niWO2Nnj~5o2bOFHD&jB|UXpSvwMOvUUv-%<a(cTJ9I{*7Pd3{!9(x}**y(FSd6Gydq;SIy-7x@o%-k`X`z7~CMDisJPBwO>UFsn0o%PL3gw8dMPo6I}GuLuUeL@k7NXepL-q2<w^)&9}%;30t+9)eG3L*+TfFr4R{FnN*PGv8eryQ&f$;`|QnjhUu_xu08%DfRzl;y@S;KVcu$CP5#htC3@%%F!5deqji|86L`G0jWHFf(aIdMBmGh;UPXU&}T+qbbYdIYpp9~lDrTIfS5LDVq$YvM+Pi;kzZHDSz@J1N`G`LQ+Np>zGm!uwSElo2BuoXBylzdM{uX=iLPUeNTAfy?(53EGN4*)U)nQ36+CZK%Y+=KrQoTm{-4<*ZX*AQy@|-J)dj2ak{y(!S;bcRbaw;|aL)!P5Nefg(Fza)hN-@6QlztFKcd~^#$GrI8=1bxJxYD4+N)9UMLTdfx5uamJd?_Xg|$_I980F}ogVAyp<dH~0yP%Bq<16ZwET=!V0Njf6>6~h@ytxtcKiZ%ozqs_n?J&>E!de-2jb$MPxD6q%Ay(R@JT`eu+bx6;Cv+g>4?elu$HR|GW;mF$&_NkHCG2Z90OS}ifv}pmB!Tfh<NPB`5G!mjvaI+(zds9oB~5B(OVee{oxam@%|5^Khnd)>4IOq2~ikysr8Isdo=m1|I2L-gXa*ys+Hdw2<VOh$r==|%@&(+oMvJkIn8juos>j_+i8ZH<v75Td!A;hF~%y97>ANawclX{0Dxfl(;er}lFyD*jL0OR)cPSggLpK1JxVCkJ*ig~^1lI{N?w38jt*ZwBQ#poY2f;YHk5QqT%(P(Z1dozl0ah})d3virKkX&eXwUUIRAm|f*%-zaBS|*sL}~@mR%j}Q`KZ5p|f%bWz$lwcAt<Kv{4<@O4_@YtSR{lccWIkvMvn@4;8Fjv!**+!LL*tkwAuO|AZz?+HLz{AFC{lx2-IB<cBhM@^;j4(wMui%Fu<9b@#`)MO9||J0++y6+)c}qgE3p1Y8!1e1Hpv#tx$g0wM~ChRC97zD$sL5Ni?k^6f7WgyC{3!xb>72l?TKCK#b^Jo^=RY{Eqs>yp?}yoFOEke1!cJL5U2W44|S?y-9Z_EG}h5=H65SOUb%!Nn=(x%1e8ph@yo&au(})G~bYkcq38Z&hvh=}J~hAr%#A>9imlg5~MzQ@2YUj)2+GG8%N;*h?mo6d978^a0+C_zk^v%_<&DBo)d#+aum7u`t+6L~LIEg}wCy2*2v#Q}r4g(q9sK+gf$_i8jx}mnpqgpRsz6m!f><Z`$*MM@RtFpirHVf!{Mh@rI4A<GTS9q?JZYmMYSDHqj{%=1W1X<fz4&29Sx;w3EqV+Mj?WzO8wSf13u2SGNm<`kfEA4Wrezz+obvv@NbXZef<+GJ0ZcvtGEC4|%k-?E0z-M#{_;ZVD%rysUia!$0X3*3l;U2ffM64Or5Iq39dw!zU62r0m54adtcKAT1ghM;&;+Hw#=L5?2QTXB1w?tY(-csE0~>rac}YEtDwY?%C;p-WCRTh@vNkcz^S~El(eEjMdS}SI|`HGYEaa!2RpGwa|<)dBrN{i5@b?009)1gc|Z35QdIBEc;p})I&9H+vnV_pSw`{o8)Zp#A2Y3SERGn@8uhmL`!lZ<irBRq#(?a3mH}snp6pI9AzJzBSg38Nj^i&k9%A%Oy+3xc~a(?LkSR7fbtg_wq`~hY@I?m`3OJ8BJTk}o%ZI#8`(FG$-OoY{8N9yy!4NiX!s)ixlA*%k=|RA_<kZ*mWD!TRuV#WVcYc~6-y{|e{|Y>8E&oD3xzutV517IE28?aH1Av8D^(OZ(=v4P9CuPJ(6VhwVY<pXHiu;$fnW?u5__9cDgBc>`-te!^l}>>ucLo#`H{*~0;pJf(a!h@E)OnJ^yez)E{|Zet!po1n5Y(H!~Hn6&*0&(mqBdW(9`}1T{CteMr?Y@9HmSNbqH}&oq^{YgBF(=iCub#ih`TQT)EPpKtUM&1TcO>`o+}=FNF0x5KyK<&&hSmvBRLY@YKki+-ja@oALQr73*u7im#{<q<sC5sKf5{ZjMjH=Jy&S0xp*Dorr`ErD*vT&{}+k`w@j5SP&2}O{VboI4PVjJTS4c4<b%SRxHjTHpgwE^g$I2h4T6!-uSxjlu-Fh_W`e;KwAD*uqK<HN2d-UT51HYz+!Po(Y>RJ(wh69lmQ_~U02L)V0;&>L3H>eB5-uOaClF4ds+d+LG)9h@9XM>&tP;U_u{!bd+$}X61)*v+++AG(0n(919zYjL-Kh+*9=q^3U??qyw6;g#g?$orla>&Tvi*sQ&boPu!CJ|tuXEyPfR&pwK{E;28I^7G{$;g!ln7onT&^ghjqR*0xs&yWnytmA9y`8vMTnYfkG?;L#QW?kKvv5*yX!t%Ee*g7#328N&H$cM)aSFF3X40ynYZ0J!&cqw8EME1C;9k@xB&$QuMmQKDO{w5Z#Z72ml}Wro1ykxIj36pRkxc#FgZF*rM%G<ot^RE`5)nKxR2nzYby+SL73wk!-Laii7QbT&5+$M0K|rWd|Yi+n)eS7ihhbDA);HA@>k*5tG3!!zzM@Yz~?xL97Og=ae+8aCr#i0+nnowfhOcvvhTdUcX$HeAcZUtMPQd@SX;%D8lR*UD&=Z4B43eyHQ>0e>}yAWApdrzd_87uIY*^3nWn|TLV?-HhCURX6nb+*2SYp;)tES8Y?H2e+4T;ms49T_?vG~>$*<ttfiJ|1(&yO!M<~knk?tVe;fxrX~5U&q%KzXWWDY!kEdrBgK)Syl|Qfx#;6Hc>33tdD-HV?E4h%37zoV$Ka)+y?JH9`@05X3=Pd7}kGa}ZbssLbBo3%LQgow&sZVC7uFNo<$>4w*ykR7t{_pZ&alk+2p0rW0Xx()N1Dj$cM2ywYjx$DTljwp4{#}$&QD>kDzzbY?Gtx~^5QPlNlM<yV7_mNN3A`2A@sKFvFPKT{nQ@<LSVgTL;I*1=W@tHwTp>inwTE3BPFU=*Etvsml8FFp8r!J~F!EpqNyL^~t(PT#V*=I57AE+041;DyF?9L>GOboq#))OA%#-EYfreyW($7<b>v*3uP|RIgh0g0~;n(#{YGSb7WuQ;TBji<zsobx;WJrTf_T?L-%@pDehyAk#2jXC*V5}~V<ze;3fI9{cuv}<*@TBa$UUgt_Vw59@)oYrZ#cEhxa~hXaSUqT=rXNaqMADC^$*407&Vdj`aWA-Ca_~_t<v?`d4$m?>^66_1yshduFyQ%e>cAtljSDDh3N9DwztLPvy}LJkxw4xHvK0t|L5-uIi9QsZWc(s<+3_5^C_IVIC__y4s3}nUPb;aVvHgEQK^wrIEul76aU_?zK3HC<6*|xjqR~a$$UKi}bzpGXh7T+7Z1q$0WWP@Y7Y9qjcuLUC<$uzre)H_1hN2~Ugr-6#8e^d@JPBXFQg=sIl{QCZ04n>hOifV<x!){|7p5hX#L)DwK9XI}gq>NCPZzL)-@XGhZNUd#!m9sy(GUB=Pdzd&pUp*@4AI5RGjI_cun71NDy9`yun(kE@453GNWpGo!}xE1u7otj=6;d*_&O^mBMkhUu7kA{SWQ;qyHOBJcx()MZ?)#nLxK6;{!2RJGwj@@REUczO#gMFD9i0CG<??dY=4;T`*DKGAU!ME+xhogoL)bnuJF`H9)sn(103rqe>sa+e>V*4k5{79kenN=v0dQlPes@XMGt8EZ{`*FvE$nO%sUn)J-xU**9g2nX-*cE14<IC>#g^NN*di$qN-`Uz9AG`Q#Ra?_)B<U2ApRLpC0>+>E4Y=gG+_acx=GiPsX2?xFfnTo)@URNN@^l7x;d(g^w-R(W`@RXxVmwH2t7*f%Y80p|Vx%?@wfc+`Wle;9Vf=jbuf=M0jQ`ls}{0#5{9Q$wl#Hf;zPh6yP5c6N<wRJ1MYEXJD~Y!pabLO#%8jO@WhU?b{KZkdMW=je*7fYRqsFUg|2x6b&7wUDD`7C7Ezb&Kr3qgM*;*j7*i?xxvmGa<`icm_IVFvGZtW<M5J9KNB`q8-N=v$6@J7?^?!ColyUUXSqZmH4#y`ightIWM@GHTk--$YBetdj;}sk?}FqUB2AI`8+9NLU^DLX<;3^a&Z~zd%^oDkVahimlPl1VB<WB`?dXZCEsd#`qG1}j_^f2Ke#CQlW`sJn<1LYz;yHNz;sh@1PV$^lv1w5gZKzxy&o{eO-_@2h8A@3aMR(Q32DQpm!l&A}nIhSt8ko$C^XjC&xZT2B4*4^iR=?&)MqM2_!&jRsXlWV9)Eze!ym(|eZ!R;9HKjkO<G#k--QA75dd1%DY~`g{fJ-jN_CZJVfHSY3@Ft1Kw=9?9gaH0p;Wz#ZTbm{7>%7@YKKQKVeQi|OBLqG@;&+-|UICMo$7}WGKc(kSRdQIPu9$plelcmcwiQOvh6j?*Tb|+Ga>@>>YTw5v<N*)0qX=*-;MZ4ceZBiWf+AchG4(1N(}Qvkm|tb}Qe%Tr(K!DM!?w17S*|k9wb_A6Zq*g4OsQbPmKpll+MaMZ<9*MvB2{JlK|~U24+a4Z)MdPX5&X(tY#Q3i#9xb1?5N+;kVqFhIr?OEg|R*E(!&AvzO6pELK>)~7zt6U3x2vlbeG<QcrIk^uxq;%N$|H?TP9<gI-qD)NlM-aMYIPc$WY@_39Qg65-nqaiGcT^o408H>-%UY`%$a3@EY-2F6sc}&(yPRGNH!|O2W`6&FL^ZuRKVS5tyag?MY;up%53mUM@sn{LQEI`ls?Uk!Ot$EM17<>*!Dhf*?d}nSXZR8c0!QA$=`XF6gsnDqRERxBp#?)c`wScZ4GJbwGt#$<b8V2Y65q@RyQ_5sVXQu>-IP<a^4oQuYft{h4SxfH%3sv}O24LJ1Dxpv{#6+a$_Gou-Z1p@2j1o}7z$|DI{%l|x_l_wznk0eWw$hph;<i=BK~3i{@DLAZ5TSxWRwg@58G6lAJ;NQOVZQhzM;20)NAc3LHd%BuRGeVD-eNF#bICfwhKe7oiLbI>#UP@=X*s5iltc;;L%H$YD)4YnCYs$kPXUN)xe5!d0J-A+eyJe)Z`S+@NyH1kp_0<HFlQ$MQq0Ik+2v15)H@5uoRyc3auKUp_>MHs`Lsj!e9JhViC<DXR%$lpP%m&$W+^3#p6P;(^uN<DlRF_Ws_m}X%vf?qs%Z_23WB*rvD#{ZA7fW9ePPUESY&Uvj*f2YbAShuzG+MAykVL^Ggo>mN8Oifgt&8#v|vfJ7ER_+y0=acG@0P;qW1lpep+1U3CLyk9kIzlgINL#dy)1!#6p`(<;ZZg?<y-LC@NRc&~Kdua#I)Wg24z~eIm+bh~=wbmry#EJY$@3(?N8tnM(<fow8u!mmCW44lFbeD2E4cpb@tlde!6OPdcVy6glX8gZY_Ip#;Ul%6?x#7zjW6!F<W}eq-(TpScADM~2;-aDN2lNs)P(V@?stlm7z!Q|*+H^oY}$)`I~K7MKWYHMI!EVR);xiTNi>=emmvo8n?NPd2C6kDlIc+XfxhJ~87!qva<0vcDB=||NS)lYO-=(%!Sk6Wf72}UNa0aX0vjc_i@P<PBbLKVSrL7t^N}15;1pcXU>*WqDqcwt(8X?)?4nn`wI-#_-#V#o%<nONv!IY6tnlw<6=wU}3i5Q(qGnYBRyq4$=aeXOWF&nE>>*NQ({zC-Yo3xN{SY0YVD*N)Fb4y1k8d}|I$GsK7cI|ErRSBlxQB`qu{uP|?aA4Y(J6Yib9DO8O8BjX6JYOMa)S4sRlK|(Fty68GvQVsAUyowpApE`jq*Ie*#>(SEkz@Pf|4@!^jK7sn<G-@gRv~io@t0e<PvmH<bqI~rUJ`at{u{>msu^xW{HA)=L!Ws%~q8RRLgG52_v;`ZgimRvmnp`X296w2+TEX^S;E;i@&(<U|#TGtV5}_LlP8262U9%(R+W&IL)gcs}N(?0t&l4t?F3%sRaWW3AF#$r~l5fIKi9W0&jQ>wOi2eMg#)%B<~tz8#iXVAOOYddUBGPzO3RiFiC%u;5at~FnjH3E&(f}NYWLeRQDZLYN!OYj~H$by>r=>!E+5YAh5vuQcB?RKd%JR_<btZR{{J$Tr&y>KnPB=bC9^O7){05_j_R8`PGtPMuvK>Lh^<8A<#1~wslFkrt<e{Ekt<6Er+yBjye%h=AECh_$O~pp`7ecue8p|xj-jNzxh^-mJR6IRY<iEODxdb@^J&I@|+dmq$F?H(35h!`xq^#NQ=6REnkivTOjpa@btf>5&FJdtR+LCwRBep&zyUBrD5Fiy4&y7K>lf)$Gd0#Hv5RS26P>hAa+knlGITHDWF1myavXB5qyi#ZSHbdt)O@-W*FaN6fMqRPeuJ72NUe*u}59P(}vjeVA)R%G(QzD8h>K90=9Q0my)j<J*6NGDjSoAFPw-%g3ODFuY5?1v<>r^P@^-7v*eczxP+$nb(PC}Qhfx7AZ5*lc`DKwwl2T5BFk}za7B(yJZIZj=mM4@4B;F%j4zin@cc*c$|&=;pLt`I9X#O}PvuYUb4%Pn7hI1r&$R((7%gk%4~C0TL~yoQL?cNMq7i8nQ&K=6R#cz@CAEZ`GEy5O8AUndVaOtoVZXueU9cMy)REYm1;w`6y(1pkgt&R4p1sp*NjbZmocO;B?TVoCKNd@E#=J{OfH7(L0Bv+h>+K9bEi*>OIzzlgep%xaaH9r0rQ5%Sa?)L+(FAR`0afprGJy<5rsls}y+ihTn6l`eNx8G#-=o3+_8aDqMhm-SR<$h+EVp914N<Dkl%=YZfIVvg7sOsc>%T|lWAGEHOsjMGuz5Rc$<za)r5wl3F;PAsmv{7s9}?u}zQ~|bXpoNu%m3ssR{0j>Y_8!1ecRQPpL9!xpD(x<jdb#hQny}Z-c(cpz=^=Yt27H!F<PNu0>SnfC7pbgMZV7ch96OOoA0mH%S7F~UWFLmV)5z4ahRGu=}Y<HbPwM!aV9g_6thf{D2TYoSWDzeiFk<d93g5D^S#DWNZ!(`=4D{)wsMHkj$rZapsnA@?Bq$;i~OeJw<a1E=x4%3ZEn_k<HK?z4gTyvZ@lL7?RPfCG8ymBXHis^EMABe9_~n}(1(bD!!|5>sSnPo5T?;MUI8^wEt7n}xsKk2)!W2U(XOBxtaMl;L!%9&dQ2EPcybnO=%BZ)@ykUPf2o!3%k%A~!-`DNc%pVkD*BOiWK#>!R?xtE1l9ot<G5G-DU1#jFix*kO^Y1QK5~m&g}_D^KQwOJN}3Cg*n@^fAJ+7$hIaKFO?h-_YNUPTHh#g{RzaK8F7p}KSrCo1j5~~d3>BwhDBL`s){bPfY)JzFM!*M%>PpxfxKYb$3aBzKMH~C^J^d=ja)Fo4T{Wkz<*R;W<bkYLnJljo@2zA~7OU!yTjt3yE&8gXyrK)EAZ7yg3BNiqE5ox+vv8$)txdgLxZVa`Wh1>UBGhOC>B~B3qBA$O6#6qs^C8rc_m4`}xE@@#eg{Z(8_YTb2C89FNYA(X%d!)k1VylLbjK#Zh?JLr44L&-eQ`9F1Dq5Zk*Cixc@;h?#2?i7x=v&|9*FiK1G)Us9g6MDY&`+0Cxqx|ji3wm$4kdgnt}wTSDfGqf!IT!?@0+0q1*r=)|kcPccBCV5aU8@%=3*|vx43U5)3xbi$pxz?FT9aB?urR3>)GCB$5^^X>gg%5;F;1dteJ-2NeQ4DPxlO{BUitz;z<=va~RM6)ZCJ6bj7KIEMKA><593jJggIka^3RoA>x?RE*%>!ZXlyryxM_6FHoCzaUhb0?R-Nr7esZ!<LAj9<j@8RKCU^@Z(w5s_%!gdNfm7$Myo6Lq&VMd2JFpE5fogy;GUV<(gl*pD(btC85R1bQvny@O2`-6d>QeFDJ5ym1?3+!8qC5*60T&W+cPCi>G#xC3wZFBSh9f3(8;1Rd<ysE@q%c+VC}-GA@TM%CB8u)XIguHU`I0X3afw{9^TFlMxg0dA6NMVDrKe>+#euYs*Mbgk#2)eqnzpnoKkB?KncVBSCKO>lf5kL`H}M@YsXFiqXzwJPCaQ&?Xoxg<w<S+cXsjFjAOb)N$I<qoXYh5o%Z7fElM8`^H^EPV3h3S!tfc(w0jT*zkK~mYu1yoU$<q97HX;fbLn56Q$9A*guzAJQM}_sjX-Zq(E%PomGKVRZHk8o{C|~K3nMjM@^|e{5I2uQSUS-1J)(fPNRS1X(9{kt^5I5SztnIf+$HK;0yF(z1sHsjMZ@gt2y>{c+3v3A%aJ=Dn9u0;eiDxHC*d`AVmNfYdX|A6rox2LeOreR)h4?2!aiYy!y%}#qCa?EXwZX2-JD??`<_6YfLl*csi8*Rx4Zkw5R-uz-xA}!T<z;8})25WKD#0@*zFRkd?d0GBJZ15w}#pOP&Ik2a;{%5GeW=%~eRNjE7@`v*q`ftye$rT2W~={KX@;sx*QNs842360YT{X3aPQ0=(y4<$ZEd<|?uyYYk|p<cb#OvOFy>qrh5vA<0F&UWU7&Gfr*b$j4N=RHycmoRg_C<WWkaZ!DZEmm+k9QE2q{p!RGJZE5ndL_VS6pe^GrTE{(=<XL;^a7)TUVTBZSDnb3{&bsWlF@~up!sX)ht7}586I{<qY7}Gum|3`j21K{ybOsjum@&wW#?vzd&Z+ME3ofc1;43pGy6)(eMbiz=XB=DRT2qJ>ev__kOV*>IpQ6KA%z50f3G^u(h;XqDgfQ9O-C?JLdNuo>Yi8g<Fl9)O`Ynj3X8)M=QpeUo;?j|E<Ti!|T&TUO5}3*QDV}$R2P)Xc3`|u=9E-$wuJG7L99}76QG^zaojMMf{SbL=ZaDSPf+Fj6OO9CNb<n>5jbLTy@ydB8(yU#rv<(TQKy`25D)dn@snNF`2=k$YCx+`_Y-TVpWrUzE3P_5Bb;z%(EJx~4xC@DK!~@REz1_JjMTHHLJ?&Y+RDg0bVE!c7L*}KYz3Y|(*O?Ov5!J6FHmJa|jA?R@yO%+}1u=3IvJ$+92x)cV6Aq}&dkaGskdoSfPY|6l0}N0zMXCylSb26`-H`prS~a?JN&8fGRsfWj#)S!{o2n9+0yjP}T3cAr)V?E1mp21aiA_aP+p;DBKsy9~?cIxTWRcuB`zQLS##Iw(%o|}Cf}w}tInefEpO>p-SQSalgn6z=f~pQyFq3c~iq&JMu^#wH1OL{rWg%6Cbki2^24*#_df}B38i98}9p<5Qq|ZKhF+;{Pu6cjK-eSnOsm1bwv@f7iRz%u6&BlV~C}p8iH8Vp<O;Wz?YOazXZ4S$4gm6+3geX?dFS?pG1uwL{?FT6k9idC<?jx*HjQOWq9qhwq_Q1w<msiziWeT)|8%LiPC+S|^2AT~ec3`_T8!}5ea-l`9K>rdrla{XAOc<~{?8?yPWJ(^F2R~kSUZi4;GI)3u;S`;%jfp|2b)0Oc8tNR;`8|ODtFgq_=3-&jOrjvW*C6yrfx3-qF@;tJDmCDQ^QWg0ICk>ARh|D>6<)$PzE4#xG|vDS?FBu1u#q;0c2?}(`z!Y#<5&xS*(|0Dx|^dV8PAM?3p6~EzPr;k3UBKSV2GK?Fp*Rd;%KP7FY9iAV89v)v#TJFl6yI}rV5c})2rK5eaEI@d_~E}ep1Um*0{cd;GCEOVD9D}Pa3*dcD0is=bi+hVF3alEI81Ht%7of<yl9KvM45Mdn)XBcga=KMlr0w7M#kSQQT4JBE<2+KVCD6HJuQ=;Uw?Ilzdhr<rUZpV=DCcVVdzDAC1h@KY2)TfeZ<=tsiwFGlA!bVc2_J(52nu!+n=Gg8iQ=_dNm3qNmI<a|{_J{0IxJwVUVrlJ(R7phj(EykndLZK>)LsFkt^V7d^Z{#vvrqk`TgqV~!H?gna36b3?7(#`cfgVNPT_k9@(V;hNw+hcnG4Dz+L56**{T<sTSMSXE%L%}-=^X<(Zb_<T)gUgoKeThF5Ws<hpOx3C2^=BPSk|-q3YAvgm{_T^$J45u2k+_+`+C%lkz2}6tcv~AbW-Nd&K&kV|cD;_W7gkoQ@V5E^-$JBUB8#wvqN~bZELG0ol9h(~{!daNypYWrq7a8(IkOjd3d)a+1#XkEwr=8Y3cFb^<kKaNxhe;Pu`eHTIkg0&?w+w|D6J81nkuDuyC$VEZhhq>6HWk};ps{B11J|Zj2AyRU}MFGkC83j6NJ&hYc}5)3@c7J^Sj)o4Uv3vIacz+Q$efmI!B7ol$MY?<0h2ch;J&+5}nvo`FxhCpMj*4sBgMeoaCoJC~8@5HIlH3-`kaWiYkDZB*KAL0$ziDMFpik!6=MCHDr7{H4vOmxrUs`*;{BFXcK@vSMD07cSwUT291-Nr(>7vo3o2kJ!OEg_-<<e=d>loH6{@`$r*8&66f$C*`Du1pF!JO0)P;RScmn=KA*~6qE85z6>c(O!UmnZfwFBulWO()TWv||+8<});Z_YeP8>apepLqgK4=#;NOagrIck>`Ajna^BuO5ss3{MGX~hxFztBH838q*2od<>Cm!;{a@}Ujp25D;+vy*I*R2Cl@%xJsUw{E;Yg5e~1IL)5a)hAiaiKg~{r`)W>T2%EKLg(1XG_(!)0fgFxCMnz_XX?4lTLp*sG!j;;Z(J;DnnY*@<??Hv_?o#vgJo`<Hkn}g9WK(H2B&_rNA^K-6-o~NlWFK(_b_U>wG&ZKzjnxBIAcVAf^O94DDeK<D<?3YlQrC>4pwG*4}tzg6*aRxBznftfBlJ(J@%z(0c)sh8o!_pgs=qy1L!krKLMjj=kx+&8y<+QYy{5g^=E<sa6V(CTCU{?&KM8_k^)tS9Ab3${VVv!wm+YO2fawH!6+P!Y^86@2lMMz_VWnpNA5LT0cr^(^ewN<OLG;ZN2u+F{_kKuY8mnYU^FmK0nY|=SYqR-^C3ChBBdRjmc2pE7pJ1c9p5p~2)n-n;}k;8YyE?3t#^Ew;ff*f)!~e>`(<-lTc733(Ubr?qH@6T3K|AG{6~G+Gj~Fof&^fAxVX^+9ZG354@<2KE2=m;;+e+r0i94)rmO{2qTq=7wFCvj@KSZ%=LPBghXvj&pomem5>O~IP+VsZKaPqxZKDb|>eRt`*6Uk}Z(F{#L8_N4*3G}&QHjl^)11d3TqHTD!rDYX>_A7S2jkTSe#N4G+KEpyz!NoIG&e#ZP&aV`bd&z#xk|&Kx%?%vd8J=ZJo@w^3t8T^u{|z|hjuZcOoV)MN>x3|=qd+X$>=@7Y=Au^f}=&xFnkD4RDlit8dG;>fE1A~ZAppmPsb*_p_(f@@FFrJNRC`;$kQ(=U61U3M?<_5I+$>MhHtbxD73NF)zyi_?fZ!TjRQCnHw-nQ979Xo*iwoE=jevE^ahthF{1{;UFXdrP*VPUn9K*OGGL{|5asEMT)u@v`DSe>TgHEFl#$_WGQ|tVkEz{U+Af0_JCL9h((I>)p*1~_V+rRZq+S^J90bg;Ng$br7Fj$zn6SuOVMW4fXue=tSjK9gSqiEu;i@>AQ6Z8jPv!|SrNC6EY)Q0e8hyd503v8k5iN^gaYS${Rybj&wAuvEoAlEeTCwlCt3{q#1BN*j@YTPw0BZwPac^zjD)zBSOZ3l<0%yod`efBVGGX#@bY$AVkV}vx75-~y1pJlh{k;q=8b8l2Q_}%7NKRu|%0EmLSSIJS;iFh2$KsQM2-gT$BEmjgw6y8h1N`Jn2n3uj8D$;moSSae#<V5hX=C+zGBMvs7f|Z2vAl29!2<%~nj!wrA+R442ue*10nboFQViei+42v>MkXAZ3MULwd>rZ?>N#r0PM1m|N&^BBIWJiOo#-cLf%&hv3coALfu$~p+5k=l=s`%GAT!JjF_}sA0_F>dLZN|tP*d6xVqub)aDYvDA@+FNa#JtiME$?TCo#O(Ag4oV0&5n(fd(;a_Bq*`>^}IWGlmR7u+0c!hg$+Gul!~_;p}gp07#D?lF|XGu<;pgLZjVaFT|?HVcvFBpNb17VPI#7cAwZnAZg)@8K+SIT&CCQ7-^Bo5pOM%5bo)+BaIQj<Kjax;py*5X@)ig^-hd_;7+{BRni2R`m=|zAc{`_E_FTz;D{XBPY$b^^IL&PPA|NnztrDUBuiMq2waoIYgR1;fAMfP(q95EeYGpJXj;9Om3j0Quh1ed(wGW3eX*Hh>M|vI!fYAYnDUCkOWYXhq5zrnct(9sP^Z(iRj<&FD=4&VDw%)xLW|Nou!N37I!_C8;W||WaVXx3x<xrNKz&?Vj*rBeWm%FAiN>6*gs)B0>TiihF#4W6@P~@Td~cBK5+F4Doq5#$9%<D}=T%@U^>~HxFe?@4a>TeM<sKHfG8`H#0Vne!^_g~{whH4xU#GyuLikcG?rbX6x3vNduUM0he3VmabV4!gA&$!x0!V8`SDTQdI#heripeU&>4g;-5Wrl4RXr$6{K1t*83VDhUj5aU#|<bERK86*)(XsC)<c$>;yn?H-!RjCOkx@lLus4p^>qR=S2@Vh5I&rm^tA=Kk3Fk|Tg_oU5WnSdKU{;kKIt%kVR~1l(W1{%f8$^er=kMIpBCmC^A-(pE>=*!4OH(tZUS6~Tn$EX_LX*kD$J%uU8)rcJtzOJeS_+xI6=8c10<6So!!@Ny;~Yp`2k5*PKD4e0p}WtZM`i%I7afh-#V>;a&~(M&XtuLz8GxSJNziYwgNGhzPQlE%0R6xAo#oLePiOyvs{!z${;mlto`CATFcTwT{U&Tr4vT++Cw}B*Uc%h36!}AWM_Qgx`1T$@_2RNkI4nZ81DPe!0+Zb!tO1!u88LZKXSC@fC^%AN9YESb!UF{8_#qpsm)QeQ$$MB$#JzW$QrLy=0(;dw+yF>&i#Nl89VE^nB-HQ!JWL|bbT>|G&|Nz^%7L^35Em&woEcaWe}rDODT8{rWfQ3lIku@A0Pi_z0|1^UunDfloX%@6Asj)<~17%+Vh|((b>=943aka<`!LQ5{J3~#D<YVhS7ZsApYl(*b09c<uINg#x0b>pH5h3sNpfqlbO}w){Zl+0u>kxpr=)DiFbz=mNCHf8H#2BGX^p<6#WG=Ck)H%0+6Bk7&?iw*spyK`4YU8b!turJd-v2vls?n-5~V(BY%LzYdBYvD#e-96h)PTVWBjEfF0xA66xr-SMFHpczZ#hJ^ShUuBCdZWXeea!w(YwVf`BS<h*(x!j#ZLGr|9y22u`JzB8e3v^OXU_9>20urpKMh<xf)%340~Y5jY+>c1mfGOR?8d?K>ZXIkA+Z2&cLHSO-dz$*8d_C{jUz9I7KV>Mrw@6pIRQCJq_?u0Owvj4RkeP!E9ssro7>AK}&e_=o-Y4$49Ub?mpOb{-Kc_yxbKn4}bG4)w~N;TWrH-7ef-7aIES7LxNH2GZ2>dv!iZ>DPv-dhGTAk_&L53WS=@(onad&csksJlZL43rQF?mht9u9=lTyvVP221xYb-ot(gauQIXA^=l{nZe^zrPGL&@G@7k)l0)=C}F6LufkHlO4Nma`pC#XfBuD>|3thbCX7M|bt<g<;E%ZuDaBI}MLsf_`4qb3KbRG6YIR2s)W{P0er_I^!{S_)$(FeNvUV+KCcJxhnE0kzGm6}xD#~w=>vVY#TufW4j+~MU65tpNv3tPFVIV!s-ElDfP)jk=cR;xVD|5YTm?lk23P2Ga8&O!{b{fM~Rd+6);OLr&eE5;!+RF%6HNg#>o+Uz{^?AFR9SDUYn#opsqQw^5pW+_rhn0r5zUQVi{+!e8@O;c;if!w;y<*}(c?G2we@>?zz|yNZo{nlU#{_c>pW?ELYD>QP|F>)yU@<^U{l7&yk#rY}t%ug}{|Pb7ye6Db8p%5_0>Eea#7mz?BGz%_MR7*2!t$l3l%g>ci}CBH=@sicFLD7hoR(D|L#6@$2^Olpjb3v})ksr&d`=;ycTlOGP+t_N0+yrQ4_md_M{w{_@vQW}QlxHO`ON-Aq2+`G$S26{0{%e(`c;VwYF|!h)u$kf4v*#G??O47a42vDz=E(00m^7-NhP=6WkKywC|VjKCVpHz_3H4^+-ASj8{UW9YS@Up!rF%Oh7U}7p};~0?o0}9bs{0CirD?M9#qo&Ph?N*d2^v^YPxruCA_&f?6#^!ti&(yM&Xk#HN6ni-Z%wccKdnL9wVie9x4(~;mGA|IzA&ATOe`;d^LISCvK3iL&Ae_9~PuM<@`9SvHwm+M*||JJD%+O>Km6>55BEcFu4{kXXZF<0BT6%Ow6GGww+-x5SKat)MkF@7lKYjsF(1^UgmS4AsH3KYYp91q9!belv2u+QW^G`u66+cfPixWQ~*{0P5=_D71cWaEA~Sg+0ZvhSL*wR`M?P3XaRl3Fo#w>GWP765#?7(-(zOU^R=Zk3B_J~xNYyBf~YjrHp0mxU#E96+V5n2Q`<FA5P|v-;6x!B*8%LYnZjP5(UHnucah<|pB)}EAQ+=A`$h-QoD7{L8>-B-*+;moHZWTIee(0N@a2Z|pvUHE*@mI_mF1uBt$bEp*vOm?*0Qyi%pvq4y$%EfjH*%r`%oH)wv_4}tb%kW0Bv2{=cto{uXnQD2xW@*-;A1@Wl`?iexrtsf>E-{$g>g37yV%y1AB&PZjKLbCExwr8_RQ&lit?$X@6|T;c_JrRX5>Kk;*V7FtiXdR8PMgT*)1lD4xQAfGY(Ea4At2!nF{V-+QMntr_;DM0xBnYRxpwtW|@_wD7=M&F2kv_m5h-Sf%%`YH(er91^b;c`g(UY=?TNvwg8<SObF~2tYU>5*7+Ya=DbKK}?$ub5Np!Nhz5k8)b<yq{xWKh)6+_6w+q%v{ccdyLa>q>Yge;Ke2N2n3I+#un`8nm!KN-pi?TPUkM5+Z1=)l^1e}^6Xw`Mu+hH>7X?98{=!hnt8-_5ND{C=<~5#NvRETyH=h!4qw)YS^2li!gvC_V7r_-Z`;Mi-LUhy3b1kU-qZ;9RY!L}(FYyR_I6gKWK(_9SG$LXQBPmREPoYwY0~Q?j&ZM%8d8>NR5N%i07i-3X?P6@Yrn^^=&R!2oT?~<;b*DjFYT%|b1sDad9&aAr>k_?OG%r`zFsz2Fc^%Ou4#i?nCS}@TZPy67Dgq8v`00tC<xfN%N6mt?m4Y-!z<N?D1Dl)8{9uh$a<*#iC};qb+FVPsLxw{UYMj1O@yZH)dapM&@|@_L(2-|y+timIL?qQbbLqH*<Y{Si+iRA*_@YqLScq(INYzS-4J*&%*f!u{BU{_@tm=;w8?kPJpgf<1nn=%qIq*az(4?%6p=DC`XmvY~8J^8Cw0dM!*lTLh%#rjX*r}@AFn$msM5RD#q_hY&LO{cAO6GaAWw=EXlmRUkcr$i@fpx0OS8)`aLxOQ$5uT`E5Ca4Nx$OMMCa{!}(y0Bwf_Ge^1alVAXf2N=ACAG+{=Mz}tY8w-GpOzF^?df6{9w$FQc@&L0{Dn{ngV*?+Vv)C?I8R}sP4ckydrcJ_VVfbLE-lKyr8R7JroTt7KSW4Dg7gSPIT_idqQR&KC`{Wtx61UAmUAk%cl?ut03=Z>N^X^R=cw}Dc<pj=8BS<oLt(RO^t4?tAJ}9B1>%sbwCsz@TE?%>Kz^Y8iUN4n)qCkefe-I-r*f2T<ZW39Lx8AZKUmbt^}7HtZozLQZig-)G=4@XY44<QCTCr`JGw@C*ojZRv51-LVWfv6bF#hbd`^Ys#F<sdz!JJm1d%raoL1;ho0R=-FP5N#Ki%RtSg=}!@LpYilO)11Mv|XDt0E){qr03msmh}Ns$tC86)gKfRZ8L=+M_mX|`An`!`u6tYOFjc>2xnAjZKKS5-_)R>nGnRDu+>TP46W){MFAFJ~IEH%zm;wN~E0*VxZ@SFttZD9odB+$MkRxfLjNA;z&lnCwM>vS=x1P_ZLnJ}nYy@uX1%=WtYImFR+kO8|KS7lZ^FP}vpLX>Jlk_@Z&(vf>mtThFd1%41eofNL<xs9Xe4FATNq%rftnZs!xIP^J@_P;K@Tinv)6N~WdQ{1PJwAcOoy@>6XR>0!camJ6AW8SjBHWK%auJ)ge07q%m$02k)dk4<INpY~=yy6E&Gu|z*>h;Cd=$P131<pwIuOWWKnZ7p#|<4XpTGm**+&2PY6Uf!u`;|!|ulLE^=Y6igj$t{u!IMt(E1wi{dN;Ke9-DAtt<KwpEyQ&Y`DW4dKlkAPiZ=JYt^ekeT4(7YCcbf96zFQ5z@e?|I;+wnC_<mojQ)s_sATvv$*fY=|G+`5{UpRzG81kX>=A!iPIbfYtN;=l61_S_8(PXxP#-XFGmc$o+^UePVJyf+qJfY-l5C~*n_brUL3}T?8`dEpg>G+D=cuBApv%~$lRcv!V;9!@35WC53(u51nFzIq9*OKWKH~|StiAM@?U@rK>%14b2^4S1%!l|0X?tiStM8ZKx>kbR<;q{TEMG>li6#<b3y{S(d2yaYT>EPd+1qUm1F!Nx3jo2$9pIS9Y@dXNPAG&je=roUBs%arySsg4jz0ZU=`NJ=-UwedYWd2T!&1S)6pI_U(6v6-spEB=Hr+kU!Bxpc~CSnuJ>ZscK9t_`}#E(0ke6Z9NXx+Sv5gtPwNBOg;b$&uCY8LBbI9R?%Wsuv$_vo;NFr=b6Ef13Kk?RrNTx#Fc^eDXFxOKciXtOgI49^<ykZ2vuOM+d#r~k8?AM7Q}u6<MjlD|n9cS=!BZ(I>h>nvcOk_#C<AroPbSI>^AW>KbkYrDjEkI?>FZESp~E^HUazXX2snjJr`ECv%tV!7~*jM=pBbu{>br12Aj3r|T@_f3Dzdha$du+Nh@fc~X2O^d(R%3?20ZFXOvU}7O44C@m}tM>JKefJ@^cJ?EFAuhhlDIiU0Suk~p<4{^qD2vq320j-uJvGjRTq2$}KFi+uWkJu%U0cS)Ig~Qbjq$Kpz&42AEl6`Tx3;y1UAZZH+ehy968a=jI_6ZdqyX`w4%OWmyUUW-3=-5m1#=~OV8kAuaLB}PsxCI^gOW(y=!f=}`X)#P;6^!Q@lIp2tS5D#<%ASc_AV1B5}Y|zK*)8%CXWr4_vWR*E64ZgR==f$aR#o-4~)4Ew3}AB<>{CMG?B(aVGFsnrZ+m*r(^PnuCQR{i2*NQte|65h$4S(;DnN@W3}z!81<&d9~DotTZ_cuV7N9tzrQ@!md|NDWFPOxO7f|OBBMj>2Glx0JwYPXcw$r$RXP-Uwq3PwgJI>(G;rD2;TiMXt?uL+i1z6w4qU>E4K(#5)!Xra;@4hX<rfaE@dDLe?8CRN`|0;=lbYTs26X^!7_gq%o&_5|zVhLLL-a-NQfzR-I{&)5WXFK|)FH*Af6|cM)I?gvxUyd69W1%BWFo_uT#@$j<5CaQ;4@EvK+N|aDV%1sEw*~J6yS6yM88yvPF3fM<eo=z+?~qFtp-0YZcjTwCY!Y@R#^x7`8)y{(Ha8b!FC`Y))6NS=p*xvyRtZunH6J@=;dyD2K2bKNd!Cy>j+;F)Wmt94kjG*2ZxvUsX!_&K3B}pCDUE#kco2aD$Y@qdYzQ<kP6BWX|nM2Jb?WKYAxNphACN{#<oz`<`6%KCXl<&#XjA6cu?_aKqgo{bP25v%;-#V_$=(<p;WfCFI#$yW}ExZ5mCCVUon|Czf?m0D#;?wK^!ar-+uZCZX$Il3K1pb72#Fy24=BPufY>Spisg(knvN+wL!-9BxbuWW9pTQuy=J!AEvFwaMHG$9%PDVyymSWcb<Ys^9}!k1ZBH;mrvcHsMaSRHI+acUX=(ND`wqw8jzxE3uqs@m!)}WYv<CDRT-j66e&s9J+fL5IZ0ve)BOK=1>cCOsp`tu^Bw?O6G+A^3ahCzTwNq|*p1F`L_a(7!A_qi8}b))aHRbK`;4(qnr;=$h3Mf5`j}968Oci4V|{`)UIR19##2fnKr?v*0uwiaB~bc*P`lCb5L-KA(JY9F#~V`aMQVgw0G06_73kRNcd19wX}ETqN9~x<@S4mK$o24;LtRi^_zbNi&Xv+Vs^2KzQD8R0z1JsRW~4ETz<r@RrT7?jzBVIF_&T;AiENf250FeIokctRRWYl|5!UhKnG|>%AOb>`Ks$6kZ8HL+vs}Rl2)@QCHUcK5d^ExV`8}J3X&`RaGf4{w@mj1`b02h5Gtdd&3`jGhw7UYAhIu!L$77g!>+(fxsevq5lPgCyG~0s7XnH#NY&~DVF1}DHR1^p}1>AR#-)X0*gd1E>3C-a0vBW&*U*P;53E8QY2oC-&wPl3)tdpEyE3fOIy<P5mxq)YlJN|&<gGsF-nqW?tn?LHDk59efRA_?4#mA*|X4XQO#zpdBL*>V7MOZ@be`q<|iI<Mq4{AvQ$MyJbQVmL4^z~&io}%_IUL(}sGnn2GiDyC8Nr&>&i4a1~|6JQ;tVriI16>sNgA6EbjQFa!Zhm1|v>btJmb#O_p2+hOS3Z=KEUP1fwDxv-u*FgH<d8*s+@0~%X!fv1oE_`ASBN*(f&OT31QEE^0Oimeh;8U1DI1||HJIdG<m}mJj%){~Vgo>4;DH{_HbJd?_&PppvYjv}TRHQ1);{YFS4IZ#fBDH66fzOC14*s9<T71An`6G9Nk-w<=<VR+?^a_NcH%BWoEr&hu5#ZGi5?S|$9Fao^YCaoaMI`JpfENnP|rKGLXy9?I1V=wdNzQGKq|ATI7eKaZ_Fr35DWKHu(KV`%{oyiB7y>`0TB3umIjyZe33Xun@l_g=>H??nV)XxCrrB_ixo@P1G|=keb(qd3akW7rStK*WOMB{t}Jb3aa#-%y++*;6DHE|h%IT3HgM#9b*7o9WS=OhWqJ`v&>#7LXM=NAml=tCh<?dLAj|vw>cA?IN)f!#6QX#J&N<@atDAWIun`@imS~hiv9hP7Bn*pyly3AZ412$<&_=Zq&wrZMo-N_R;w8WhF7u77JHONWg7}`P(9(UkWbAOK&D!=e;i2R>YJ!RA-=wff0VmY$9%!21E7bnP-{F79)7ubm#_TrCIssDmCg;?0SktpNfhv&q7puQ<J0mJ6S-|ZXKb~WeN6%FAa;KD9t2q5A&V?Me2z8iRtY$~4axqUaTZ<1Yh!}+8%|mscSP_Y&<wP>@4e+WoP5>r8{4!`kvD(=E^BWQo00^Oxu#(@X>cTWWO16t%2LQV#D*GUm&uMnew(~?!D-G(2CYtIIW={oyY*Nzb_i&UmNHZeikP+!NryT>#wZ{B%4u9JWu8?>m|1Gar*I<>zBxOJk@ggz~S;yS65so$ia=|7zb`j9x4`SSi?O1#KmZWo!>{j`zg?>s-`RLQsj^X$(H9KA=cz-wF+z~B~msEa^QE33I2ku~S^bIMlZ_qa2fb3icl=&0)$<--?bGqnetXX9t1v&;YIxG8^$wra~ctSNi+SxFa1I6ig+(lTK{F+I-yHACQzmZ|sYqpc!abF5m$5qCFLW#=6uGtd!dK%Xt?V!iNTW|pURj09e>?sG13Dc}QAdWWFUbw^fx8*46D@HsNeV#o{W9=oiWX^_3Z4OgeHB&@n*suUsN;y<}J~Cv-%aH{fWDK5fYgnx~A7x;cJCMxyX`SNO*{A8<$V1XM)T`r5y*a%>VTrjM-Z9$}P>&tGWYHZ;S%gy6@~}^Ut$u{?xm%a}5q=eN5&RZmkVTK~G(j-N2qY@_yDc}W!DcY{dqwLnuAiH1_yef?)zd?{4Sz8+WPP(Xz{$13)p?PYnd?8nZAZO6=7Dm303CDs?!sSWnm1Vx;Y5@o?mF2i)X}5`63n5LY?Ob~Q8oNWef8GInq2{jHNM?OP}nt-t0v*_zuzA@hwy+haJ-e8;D{zzUgT@E-q{Q3kLK+1@)NnIfPFp4z`WNKt6Y->!kS5Lg!2IKA22d=tp7wwADuBv_N~yn%(Xi$gLvfwWLPm{gGTO2J?&xGD?~9G`6ngeIpi~3Ac%FiR@i!Sg)o%6KN9g?)xxRnekCeL-~IM=JrGlaXgBaMNmYDs@IIv<kSx}$Bymz1QB$+n!+XKCR$y}EJ9h1oU0fQ$6ZJ1EMiU}sy+5kRZ?yDI+d`C7dZSjV?Pq|#uf#dmJXQ0-u~BpZ9+!i({6|kP_~#_e8!i{hkyZ&1jVovSuUw0ZNid_wgC)jVMbeHJ-Im!`r5euWc5pG6P6<F#3V9OA{M%jjnv3<aY_ewhast&OXeQ@ni^?8vD7b#Bn@`{|Gl#A%mX)r|$wFlGQH~K-)j9YamZJhemJ<8iQn|(kDd+XdaZCV}mLy@nd~zA<{vs`_cn8bPTvx8>^e&UOMdoR|CP0&)TG`Qg>Ado)pn2Tcq$*6VtXoA2$eG1Pswc~XPq^E0C!3`0=$wK`p_0iPydB-<2+|Hxx1)9m4m(+97giOjS%KoN^iBG342%-ZDAKlqR#2Yd=8I__q>Y#j<YF5!kb>IM3(PLRNTClN3+MwUSZw04eLX|sTF8E@07v)i=_#}4RK*w$zQPI(^+vL5P^dKY!vG87wE}xXxbBL1n1L208T4F+RFdgEDWBRuu!su!x8eCBPV|r~S~uX30v>Brlkve(AP0lE#9!#mUP^oNiS1g>1=4I5m49*lxQQ&2wvExBm#jZsQZU<AD{Qu^lxukgkkll-LjD_!(!sF)bFn#!yKZb&*>z?{DIx|G(Du%EIz~Tp$HfqZOsK6BT-D3Xgn+P~@JU33r}vl*I7~qB>K5mBpDxy(i>9I+8I>i~x(5wVqN-}yhNtnK=eNWqZLHMRG&f^Vl1j@1U%4#@<>iTMj2VEGUbgXFRw;m8^2<dkBm#{ajk1k8y&z9F9Ub^G_)grGc9&?H0MYgfPr4pOY|;_sa&d$8GD1?{6W_gZ#sLpG7&bzgYG@_`s@R-N)*JDvY(fw<xZb_d8u^r15pk9Am`UMHF(`IkvjqVh@2TG2>a2zX3bs%oM&NR|IWWvH!yGLeRiWPp5s?L%N$sNvrUv}A!X@y-44XZ;ekS}vRn>7(kVicgwVLbTP3|O<Oqoq6Nu&Of%wUFDh~XCx0`mdz0WntGQTfD2clD}SM(xdghXe!3=(Tyv-AM0m`SLk)bmWrW`eMkGMTRiGxR5{oxY_z#6J`4NXcUmeqFI>v(LOq&@u#xwJ`v;$h+`Kl@@2JS>gc8G@w|}tLY|3;5EIXrXY}+-_FDIlm&f~>rkxkfX)`sO3g?mt=u&Bn>zWZ$<5tg;4UGmm+=->rq~bk^<y&(zH`Bf4LGx62LK1kp9BDQfieYn_Gtw+8QDU1Q(9<%#P!6q%IHszS$b>fILAT$NV)Sr077AW2%GErdZk!GwA(CofRG%(ayF1MeXHp@W5a_ddJTFtWA5}Ed$~NPQXQFt|Xrt5gFl%Pc`KIWq80BFX4QYGsSv=^|iA@@<j1<x}FX|+v0h`j`?QK+&l;>rhP|@Z#qIcN~W@({m@hUXzX2s=0zvr7L7Kdiiup|x%qb|!p@11~79#fpDAdX6t(w=2)I@#o?=G@d-p`kqt%UoWpV4SHjgDIvg0>Y?_hzMwa5s9bdp>;w+HcJG{GaZMsA(`{CnbyUdCXeczBqLD^!DfI>Mnu+i)jhWKJuJfk!k0ER4Wl_Mq#YIu0%<@ZzRNu|c1DUR<9F{yUFZGSDcr=NGFk<!*xPhGL*`T!nY|Tmo@h4HW$;AY2`y~kNRXljQWI-q1JezC6&x7`sENTu&m)xAbYTuxvXQuv8)0N=^P%O`Xs<ss)V}x2kTq6i1ZPEA$xF7!DM=FLF?<6w@AX3yqqA!$lu4S&`n$7CX3sN>N*dkbSG$M*peB{>-VyR+4!tSqsx_s3=3iAbw|);Uy+GRaD7TXWcICR1Q3-AN*Z1<oLweHm`a8oswS0~B>%D^qCMN358vSDLj!$xH7PVFDNLkmk6H<py+WFp8Sr^YK{z?E3D^Ds@&RLUoweVpFP)&+iyP{F@whyw(?a#%nYqOvMZ0X4QRY?iI=;^k8`kiFL;+0f8FIcsYL?s+^L<Xh6kb-1UUXVabUXEa#m~h`(xTFrA8A{8Xr)znCDq(ZfL$@M{kdT=D9<m>AtVn$cz1L&rV^MjeN+?hoaKOQ;VQNfCl}|U-6skn2CogTbzzAP<Wl;w)B1d#%<MP|xAvXtZp{G9>^}#%q=iY|q{oWg&X>%ck&`d020)^IbZwhHsC2302L@^T85Fw=alV&}YE>Nh;xM{w}QPs`qwrv`MoA#!>O_1b=(0iK|o=a@cLVtbBeXV@pE&3pwd@tBud6O}hkgJ7ySEu^*Nzzh%PEh{(25qiiv+U@oB-J0(`}9V??TL~wTGWZ@47uZ^+NU>_JhS`?<-N4TS#pB1F(d)_t0mN%`-(4>MHmQM$l|_WNLQ@BZ@}e2x&*;(@gc;!Oaj?-YhWJKojOySiWHB|y?Uz9M85yl1v}~hAkFPg2PFDOUnE*AD5HoaB4TO4&WVP$j8&<AUMkk7_`K^XO);h*MbiN{0yW`Nu29^&bZk0&P#QOUnm}M9q}*}Q3xQbq-bdf$6wtu@#`i2O`Yb1$Va(h=E@z#+`0v(V%QMSf$9@iFuS>`awPWk@YdKY1>D7uc;QF!Il!y!z84WEWruFp<MUi1iA3T^?_{^;VUt*9geC_Z1d+*LL8Wx%t&Bo#lTS^#G2?G>1G|6PcBfa~aq0sAUWTifDuB3(AaV>At91?<<`fpQVbeI_Z6pRkc&sp1*e}Au<7jKLXk-}hjkgzm*wWJoQFT46#Sof<8165|~ao^-A4xc2cgiRUJblXp|?Di3>uV{h_TxfsTtHKN)^)<3$Aa!fAtWr3C2%Y482Q%5N9c6_3GE!ticM_|}vMkFK{uNE&4tS|6mTrGQ=BMGdD+tW`%dnlJ-v5`h<Ns5*yGPzq?lh=W&7z(1NcsIJ7dB;y+BHBhCFz$krvRY@!Z7E}%^c$6tUlsz)Zl$1J10a!_YLU%Te7OCap*XRAcuwzdan&KP@wVgL*sG#wZ*^t%8sU{7su{>Ne%>KlQA)w31|?Ao~5c9En$IxmN1bq0)C7zLX(h6CouwJ1c*@FAd#YkyTS>(yOo(c*0SJbR0b+!lJSrWBSVdc?*{_HY?utz@W5nbl#T=J+94cD#)g4BlxIdK`f|(F^{d%0*l?9iW=06Ah!<}7_h1CM?@)-o3pu#rC*%YeGvF9vUvbq0%|b%_D6f4>j0%DXB=Eo041v>U;WLm5{R3IW7+HnZ3_|d}EKUJ~_LcCvcO^Twsud)Ei+uTPxuoUlhtOq&EB7S|6VgJq#QnXbyevW-Kw^XemWK2ao9eho9|COq{0NW<uxTV8HVurZ8X@yCwLX;25R5-<Gt+BzmbGVDmVt07`Ndw|=wKBdkLQAUbZ+KI$;D5Mj?tYTGF-PHPp<c=5((r3CDhpaV2lzis``IiO%+Y+ZHka!Y%rXA90`QL$ZXLel<{>hYi{U_{$hR&RvM+9{H!Wbm|a;$$!1pJyk&8(v#^<Z-S;$#L#n-c%A#?!!-cA8f?-X^hIKHYT}(|?)oIg#IXB+LjP9Z+_J$IvY_d|4vE^=kSf-ky3Q9Q?h=L0|PBmR7=PfgO)22d1CbL~V`5+~u$a`J#)F<>E*(Hh-k)F&+B4sAGLBvEEjZ8>`Wo8G=TU8i644W=9iGV!rgn;SxL<7UHP~;+qIZL+-l_0AmMNXP~@n^Ufr|PKWnWx<V2nvHR02CM^4~PTecr+YN(=3$tB!Pz#lc0zc#SP)$5D!8yV;MytVL*TY2nGWT04U1{TxkcMrcm@s&uL<5@`g>I+wZ$wl1`>XriTL`{SvTmRZ?iG21sZN6!XR?UwS6dTG9XkvUg&}5id8bunnx;yFHOC&Sq(|k~(9OKtQg=A6agmNN8r}@nC}9RR9d_2MxI*v+t$+`%^kfOR>p~OEoKX1Q|W0-A{nH7lPuZDm3C}-v_dfP$ycCF}}aN*ERHP&5Egw>64silT#>ukx4*GKoMM~(S|W~@AgCfhF0Z#M4Cw#LnB@;7tQ>mxR_!f*vA$q*AzZ^tkU^=pZ%ad87%o17;MK(u6u69-r|A2ckf1{ur!yyl5k+pK~)a=U1xCRV$k8cl`pJl=cR}Tyu!H`xih%Nk6L@b5o#4Z#mgD!cFGsM476oF$1OCDI;Mh^t#7i*gre2a-xPY?mzB&!T#r;ALEnd4KEp{ZVVy`S1Y`W~YpQ5o>he)7AwGMORFJSp8pt{?LK}HNYME#3q{>fM^TbJ#T2KP;J4HNjkVbJA&Bq+VKErPPAE`}-7*NoDB5RXeL7>cjBfX+o{1_R_gjm|4ccEO*J~K=1(yZUi{jpx7tRy^<7e;>!S|+4YqT*bmcV&wrMmj!^awhM1G%(e~|2Z1E{EU%3J?4Tv5fcWkoQ8)JhZ;Jy`{6|9fjG&F5GQ$MF)=zm;VeWf1IEQ9JPPVFj)Tq#ox9W_1>r&tz6&~-^U&5bg8v`Oc=90-08`k4>GrVoGMEMZ>oJm(@zj##Bcl<1*(Tg6Lq4O%DlG){2NpyWlj-|34_>=UqzvQA;79@-vs##sT0-ri4P)TR-J3))xMa-mYklrxC~H{~W~~d4Rqz#Wt<ucY(Et{1Vn<&)GSXYn>s8hij_#@$C3llgq=A`?p?1TyqM>}yHKrhl0daC5@<1Au_RZBb2sNL6V?p@4cRy3sT|;uRz*tH9Gf-ybx%10b064i~KCMP?0d<)#`R&&7FL()I)G{E7r1WW@vis#Q(lhbnSvl9F0P>aSOuv<nE74lQYbmAbF#CyL8tI)i?NVxILRp%iKeF;^^I!j9VDn?^=>gH<N;cLTPMOUeLw-6^a}E{g1O-Z=ONysFq#2*^^Xm%lQ?#*b?lHHRWR5?2X=r&CTlAK|0sG6C!PU!v?IUPpo0-z7e$m1r>9#vr`zf68p|~A0kWMeqI|>>C`ECTvoyBW9Svkl8jRgMh8_%O%0VQQ3X7J-)N_l&4AuVJx&|-2X015-V=|i$X$214EGiH7J2Vy^<v6j(y4mpix`VIg&rkCiRhE1iu@6>A0^nFeW=ldNm##W9>d0c**3t-XO-^|WuwDJg!Es~F@>n@51|KN$Z_5K*RYK^D_WzvCb;SR`1=wzv^6Vqj97~oj|3_q*Q4Ww||LBO0`0%)PK=V<?=%|&-Y!l4at<=|Z|h(X!A;rxPT1V8a?E`2A>FfyKGOzjNdi2&+MzxmlCR>zO)0&+4@t|;Y<wc-&1tmmOO{200H7`zV0V)r{bJ7VQEokoszg+4yBN*B@zXJsLwxY^{U7M@Pcd9~Bpi{k}2;v}DE?jn24#9~JKQlQ^F_>^?ttWD$7qCq3m?Zo~13=9!Ad>i8I^Ok7sU!5T_Omv4aq|4V}EtqchOGu$v(sKxcpdVV><>`(PWyawIoW(2-Vs2O%_bz36W>($Pr8Re0(C=xJb@<r|qmRA~iSh39n%KFw*`QZdFM_QZPTLBE!Q;jEY1PEg4y)y9R@fZ7Q(7J>w}-BK?^y7u=?+TxJQ$c$0to9xL@~#hrwk+v2WhC4oGaO+ArrMi>xh{hmgoD*UnZjbSWY8hv1yAnu!)(5&E=~#KN{!u<_L?16!-bye$9gpARq*pRvH)^nE~;Oo3M5;t2^~ryAoATWuJLeo}z5}f_Spx&&vae>lA|mtdyQMM2-{~k-g6bdpif$nK>PPFeySY0ccs1`TBz7tLuwc6M4)&aZIZii_cUy;6S($GKT+8JoS`4b8bX;zREleFa!NfZGS(MmpUly8A~^ul&pnG>sPn&cJKDCSs7I(&&3fpNV9(e*Ecw&eR*IY!HU|4YuoW%jrv*fZ<K`^`G`B;fS{m4Uy@qC1WW%Rr72{IKpi52l@LlFs@9OpAw69(01z9lZ-2V;3mRdVe64sjNTCt{RPFZWjUfAPuBfYlX#l;VaFUssQZo7j-u^0#p)KFF<aLp*UjbCPyttr0hFL3MA-m0YlTkSTDY7o_jvLz^KMFt`^RgOW3+|egdFViX4_R!22gNXA66YCc(JI-lV(dQF>XQEeF;|;a4TAy7BMtF@m^kjqTLErmCOfaz7>i&hga+Y~1tj{0i#W$Z(YKVLxAZVXfhj?i1Ng`xXdVX5O?{!OLH~gIvjLffwvj-Ru)Zvl<-~~ai}B}1)`m53G+NOHc<bhBy`Nw1qxm=!ph$Ku<)ZE6UQ?+hJ^Wc(>O-N|nQ4wfwG01cH^>}s>>}V%^|=jisU9_$hrY0Y{tT!OB*lKltJ;PKhb2bJ!~2b8^-{`OMW^AbAH;a<LJ3Vg6QK7!Kw1O(E>_7aitMBV8=&(?OTGS9=>OdYw5i$=LR4vqN30rxTdPPyboaJ3v>D-848p9_<hURO`z?-Wj%0FA7GVhAEd`YX)NBpP%i)8t-)5V_`22pW!4OYQ4@TCx-8?Mq8a4c3)@S!3EfBC$TG`q@g*E?+&-nffcL$RJs;e^#4@VT|5sSLId)Nxs_;fLUuJ%vKk=jsGS;;WV7AmW+nlk3oQ-h%hNx3IdfWT?NY1gjBBY~mCWtT<t;~G=SWPQCFw+$a2SF+!a7(DA{D1_TDUfRd_<CyKFFaaj)Zb}e|=ou{qf~M6fdEkfb-wK6xvd6^iR>+aLDacWri7g5J-)s=yqri{(iW&uUoL0W#Nj4j5K}jTE?I>&n^$A6Q5R6a)G&|yUuS9ARmY3ojZ+z$^(5`+Um?}Zw*mfh?UPlGsIq_z&s^G6bQ#eb24>Y2N*3)uxj}5Hjdz-^!6W?a$vjc#NxguT*Zc%#=pJJjc?CXH2=B-oRtZ-<aW_liiOWFdZb#ys{1-12~agZTDl9WQWfybXl)Z3R~^{Z(?bj+?Da$o0v`mfY9Hgpo8o!GS?6y^|u0{S@1rziWI83!2S(LXBa_njnvx^R&$ly?044%i}x_E*2E2BclQw=DAT8pR?>Y17aTc+|@XgZH1qkso>_D=Ta3NzDrNbpvPNffYtgARELBx#a*STA06r9$VQ5ojRNlG(H}>ajU}eR4~Z=tBRG>NuWPm%+VKOSpL8uCu6h2KoLjxSRRB0MG3~rsdb@{8}iU;i2pzW5bHFnUMwA<Cc-Mc@~}rSm2d0U*^!ZzwgG#f-~s0esY7G?Xl@fXclNQScsC?$3MMc=?z$~;Z0seWioqbDtC<-?NRVB0poDwsf!N|Kz~oFB0WcTys9@p~Z}GzfIb&{2kr7N$U~I#C%jl61=vv6k1Ip;2U<oLYt~V1)GZFAJIADKZ!!z;bre19}Kt*xCXlN3-#WdaH%>OA+)knF<G`YOnRNg}<6!3(Ero2KcfO#|lZlI~v@t21Oj?=1~-X9CX`mEWL>eH=SDuuABO9?bLfjf+Ss3N5^<R&0)sKY?I8v=d#UpYv;DdP*~_-A&AD!iqtF<xq`lkT?iM}z}uLE{Hf3@?JWCnV_75SqxjDNG=EJE0;NCq;AF9dGJm1!&$n_$)E|G9+6>XX!(a^5zqEa4f#23*-4<p=USgnu_|NtI7kz`{(9Dmp;Pur8WvFW^OLdhp!4Ab*ov*-{`ex`(Cr86)_cUJohw;4uSHC*8C_tE|6~NvRSySsUf*>{B?URcbY)=Q;IsOGM(M908Z;<{sbv0G*+kq8GY)I1NJ&ncwtADTrFxgeJk+PiW}2HfI{k2pT!&UWDNM-bQuY)kXEiHMKc!+;7h4IJU)n*c_4ME-ib?Qwl+}OxHUn>kTQZb*c<-oxAb5nk!^^xQxIawAK!b<W5j1rYb=Y>)+x+b9u<IR*khnHq1JW*n3!$S-m$J+9YL0(fy=&hATJe%SmLUn5dQuup!3j1CkAFnN9@jYayeVBFYnaa^yWYy`R&%wXrf<FAK!s4-RtrfdzY#6rb)MQr-K0uq6XqV5{927*+NiHXZzvGjK<}ow;qV^9ynS(JKLH$Nqy$VRM7NP=)<=m{9HHCFGaeXhvMpqL{}^Zj)CyxNnG{FQc$*m#KEixqj@p)y8DRXHG4z*^Y`C1mqI(F@DpfQE$K)0N<)^08U|L%UK_p;$9-dHf)ZnrE?@BNT7F-ee-_Pti?7u!f+%U>S0`f^aDcTA`6KfSY%xLPL)`gJqzLx2Uj^1D<MXgu{nL0l_ADK0u(jc8EJ87<4Y1t6`T?8tStH$(6TJ`6g`PZl*};!11_x-uI$K8~zX3*k>%J%9Pl5^^Py*E>3Z;ARN-D|sCobWuhIob4lgHPvebxj*e8!+1<ID4#|5z#moJF>~3Nq=K->&!PLbgumtD&@<MwRQGM=;^5_k+?!Yh(2x!I0lV#co&?p`gP4vgT=%e1EEuo3k!jg2U~4bIZCu-ti=Vap|G)xk0bnN<ORg1~jsn8l51qfbp@mgH^vDvW;5r)`@yQR)NC1?&HSaJF7||!SBia4#MaBWgz1rHP6ZRR{y0xG?@}Gk2t&e*Gi%|DHCU!&mazAw(_T8Np|rNTY1eE3Xfa#)>-NOVa2`!b<OCj>+C*=c%AJmy2DGdv8P>UH9>jUS=8&i*csC|@y-zAxYcXzVB6n2pmV45zu!lY=j;}u-E9cnV-QxGLMRx7mlo)gB+oSdf9zeJX`TQ!;>MY#t$HOMoN2Vzbf(?SKN*UFXjO-hn;<LnK_Z}qj)wm;jYf-(c*12-icoYz2Kl_|X&S_7{04~AkbQ4mW2B&<=uz+C4T#g0+7Nhq-r=;i>u?(K6)4lX4ozhmGV#-6;iAVRAN6YAg5lSGegTw-8D}0d&F>JwDa_v<LFI?OFANHaDzQX}o3EHk-jmCl2m04xDjl3@^^Jtl67Npu9&5L9)--KuB^^ui@P0<1xDpf}RJEU`aURz`RH$iO*e*T<;i0GgG%D6~vYfVtGb=Y6Lr|u`x~o-qQ61CDNNMIP&jta)OtbXr{cIJWply&mxdKOikE#p$NmBu;0NI2?1=JEPa*ZAol{axTyTgR`=2*Pu`%fc=qBD-<*=LvjdZ(O17H#d0Wr~vD(x^;{k;~VNkta)%^{pR@JkZFf6SYE8bG|jIU~JYHA;BJ)RXoNE5g?%q_%-VxK^%)}Ca}0SOA}y*t_py-Uke&XB-{+OMHE~d8he7*8LlCXoF+z{F{0#mbQ#ZEc>FOv>^muB`ckppo&T->df$bhx-8;?FBgT_qRT=sDaB?KSJKvIWPQDeJOcH0#WIXPQe?y^hZ6X7*^m;+NQQ@`|K8V)XwNt=(SO^!+pHEkDU*fOAdxuP5L$FFC<~&WH-&yaxO9JT5|!b(%CLB5KU5)PL;w#FL!{gbS(e@qy6d&3;*b3}dP9_t9ix~g_&N!mLwg|yHYSHR-`$#Of$M%w8eJB+m7#cyz`EA}SRFf^>VvS<gquOeQY-fTpbNpUf%4)HfTRclE8%W~b4>GUj!XPjf_aCkeGqJVn`GI<6Kvmxc4S9X&?8zrZ^ZAJWThD)a17WC(ZS7nhNjq1K9#_<4yrRd(D-M1m4xO(WTv!nhZQH}rU*+U<=fHpfElGyniK+$1$4EK5us+C%i!@Nlj7f^8C%{EK0_94cGS92imY_IDmVtsxC=DJ!aZ7V<;Ee+HDB+8fshiE6GvfM`m<~bcRp#rceSsRf|2yk5dJG_+#3JFwtYHaO<Q*k{7%)5c6df%yG*CRdfM3pGk%hZPwC^GhsL@a31upz-smmt4#O64R+VQ<YOwmFr=j6QH5j}=iKPJFVJ@$0<8+#FmBIylz~*grg=5_;rm>FHZH|>j2ess?C41-3HY9T@BVrXOY&{>CbpFVf!5)nCh4lG|Dn!-)LI^jSiiq+wRYre0m=yANVZE^vlKbifVE0}l#;C^Pb#mmXnkstTw<?*2(m!v3XVs)b8n`toP3iM~QuN%GMSml<eGT-WI*4S2%XE#r`0j%sJVTqC)UV7n!bhz^bf_Y~R(zG)!_is|YKS#4LJmKZwhhq`$EB;xiR44m#d$)ZkA6-ed7Z&qvfc2zA;lkOv{G(`I^XmX6lzG_hA>9oZJfT@>~HxbFs4=sP9bw&k@cH%i<od~b8BR(=6j9yihHQY0G|6_+dAT{=7%OdgaX#1Uq0s5&!Ea&+zUfK^~wzRk@N2n+KN*!yaTv7IRzx?|Myyc_G|#~3e6kT_SyYgmG@pp3#HG3VZ-wT&gZV-UIvc)%F(EwC&~OYRZyV__L7q@yTS<1DnuC-(ZahxeSH~RLwid-B8EEzj=SA1UqOynJgugy*5^-(zdC(*T@$SXxiO#0bl;S}&WwsE=z*(gsEnd@)C+&UadDg^$n7t8ouH#dEnSsVeXZHT%<Q5kb8iAyd3iwtz1P=~g{Bulw0F9?QQfdtNCYK&d%~0C)X>s}>t!+1{)H!h>6BF0OT{env!20Irt-^Ve&N^z7yvO|00EBj>}$HyvFUj=KosPn_@&4kDfwxH=SE-&5s~CT3%t(qi>NLCnUKCuTS^rfgR0Xpzydle(5*oBWy$x=)W+=S8l6ty$i>j7mKs0m&d5M}UDP4%N0jFImgT(aT2EF-D6#PvP}_{Yqgs!JC9})8p2{Jw2Mf`5puqk5f|N3kjL^owNVg;I<Cku-!t7Z}mLrhoj<tu3y*KEdhB!;qjVpM?9~8oTQby7U@v+r4Z4)iWTknx&8ZF!WmEaxX&Q)6vm~Z6sdL+8FBrNUW%d<yAlE1KN7qeC_3Gm7i2k;zNlL+LZ@FZ%`!zXh!njkAW8t2j5hXXV)9IqkyE*7Re!)vEb$NeWxg6BCJKE|2(`8Cy;SgW!0f9>HL@0}+4Tij+G6wpU|pfc{!n&)^K<oAC^D+kK9=+8`<kwrN;JY?jdlG#bK<qru;6rFqsXtb|@{L@%d$`sc-Xt;3yMUa?+xh0}qY3&khJADluoUkm`{P^g#ZpoQ~JS9o_Ds;IkGlJ%k-$W3oo;z-j+V+@GK;#t^<+Qia_9cx7!)?VCR_z|VE|)dm=4;4mXv;;ny~GPbdOy`O!Vv6LIoq3}1enMedgd>}TJOxh=4%-&td7G~E^2yaJt1sC7xMjw|IHX0jri^}G$&p0nP$fm9Z`6Q4c=KG%7P%w#Z3YFR#TRjnVVnG7JU5HYVEsf-?f-opD018s77D1&^3+PyovpimwdWn{1X%#C46WxZH7MbY6lc?G%|x{?r;&0#1t8op6e%UV2Ww+onO`30=Xz0LkNm;@I&YdGKs&rY2Zf>re)i5bp|v&$wA>Y(e6cXFNFKC|Ff9?DF?J;-Fli9YTY*q{wB|m=ZT(!@E#bSN#iu_Ete1_um$YGCcy(ZReIeR{~6W(QST3nYP}(lOb{6yG<CylIB-=(RX%$KR$<aZ+i+x94(nvL63Ma@guP`6syy|NHvY6wKGg$y(GIwtGN#jb((sQ4Q>8YfbVqWCdGADPb)$AiqVa(k-<b!K!Ma4&zL$hh7QA3Ge{r*wz&K7_nqjBLf{$)jVJ(;%9GBE;&ZE>ttk}Y<?f=oT{vA1@v@0&Pqrl!?&`(%kyp3+<e2O`x%VW>JU&r{fj9Ymdhqjm_ZV}X_VCe*fQ!8H&TW)|v?Q(mPneg{Ly06}7_QZw~`$)^e(wz0b1WJ-<a^Y&?xh?^Y5VUIEwCg};JuglR!HcnEMt0^UYdI%@w{}+NZNq`WgBG}mLk|uGRD>i}K;pEuBc>yR!CfHx($)!`p2yTqC#x8k|A$}YI|lTs9uNhy-<Bc*6ZhiqN1-l6WRW4o@9T++w7&w(xV^`1Wg(y6sIw}W%)zOj*&PGVPt&Zzc`Szcv6lZaB5R?$x=59yl&F8H+8nQ|0f<0tM1x!AHZlapo%Qhw(rCkJh~^7Kceb6-4^Oi?yFijM9xyL`gPpMqd;YdB3|e)FTH+ZU>SsJ{XgW&-b0kqVNZ~Shh70S%2a6RxW*xXMyy_VfGZY&c;bw1720{<rg0S)>12VZbi6A{@sO|eyNF!$S%AV(oCn~KfGn`^6jJS1st&8*)m*0hd$b$Rq4JfZVQlccC%u}yuae)HTSSH?HZeLtalw_gMz{ahDD<Jgzsc-%nXFR5uM|>c^YM20`L~dRa$47+XrCB1yD`zi%`iE53nuz_~9kl4MG~k9+<FLEV+Fo1&;w2&a#Wi)5I`*1#AWw7rv6>e}?X?+vNyE`N(Z&d-w?Iac#rzJ|lAPMo^F}-}{Q@6sqZZ!f#g&<E3B4w@LQ<%q+U>1#IDIi|eKgh?_GqB*G{YHXu`b{9^-N<0r1ePiwmlYL(M0O{sVGK-ipK>JK?E^uk7&gFem^a_s2k!zu)~{k2%7k40VR(h{2b(F586&J2I>j1xQ?H^?sMe>)()X++bt}TC{UA?#lkhGaeYtBHC&a;^<4G?GnHsG((-h{;+QMDCyz0p(G;O2Z8`*|D8G*t^TRTn>ccy`v}v{$Nd&Pjp>*!uWi#SK0%w<(81fZiAbfqc9b=4#QxPU_V4J8o+%Yjf=|;H2+^9W(nGAKa>#lAswd@?9BYnXbz+D&H;XDj&zPX41=;3to?J|sxE<RKo&#32%{Tg&=9}bYk4Ao{pG%p7T<#3fx=YeDB2p|;UIJPv)=d*<1>*woLrQBN;41%=&M;G?xze1@i6b)=+(POQt3(|GzEr^rdTr+SFe&yYh=)apTBO&HGn`=TzsGItTKsIU=P6xW@8mY(5;AVT@3l~DhNx{Wg*YtJ3PbZW>f<-!=T5Ni7pmTPzlw8<{t=N&V`a<bE0(L_pX%ZnD6`lx?Ck+3<h*dl*iOpP|VHZ#7V`8$2O+m0H`5Esw#ie#4R4rQEAA|vrFZ}#WKY?jp)##xaJSAc6tJI&n4Uvh1oA%$x6pFSxH<>~pu@u9gUtFaH<t6nV!>XVGN0BM>gOBA3NQW*!K4ZPd^tudWX%_cb>s@nxff+Em%nX2YR5h}TL+!EtxGzK03K;%kNuZfLtoi8GD_q)4jmQeXs8~hVcVx}??)KKdk~0&_c=pB@(yqdY(>S>>Yd~UBjH8J_i|lUZh0<5ZNfN#{gq$T~1UnNJ^W#%v;13~>)#xf|0Gyj>w2UdDC4Rxj--70NZ9Cv=9iGY8w>!l4A>JvE7CJ%nYWf{s)o>Elm}kQuI5}cd{8q^hEDJPTUA%q71}$%Dm4Jay&`n<A^8|_v@S$}>PqNgtUAwVeNDp1eGzRJW=6@Pw>0N#}IFmKe<AddWfk)0xh+cfQklaJcQ=&k@{zf&IB18qfqmV=o!v-eFoq{Wx6&j4hj`!b{=}<eHD-&GvbBG**I!g1azvr_pO%!2Ry94<s(J<4wBnk8c`ccy@cG1-v?*ILeQi)V(Oc6GmP~glyP1`GF6aan-n?D4OD=`1G`Qzc^FHZkGY7kBsu+c8oBE69Qc$5-W(@;Em_Mktb!d0Mm^SY8me5h?6a#H5Kw@{gZ#VHN@fJSfP8eC6h3h`qdqtLe1Kt@l>5iGkQdd>REx~{`;bjVNw&&pcG{G7&;M>d>U#H7N_Fs+rr?K8~44%Z%`#r-|EMK^KJSB{XC1@-T`9=&i;FiJ9h5K(^kDl=<3j|TAA2MIz^yPPi@EHZ`wcyL)|LaPC5r)}7JzrGaCD-|Row%|_>8qpj4X(}%K0R)RgQfMRZ{c=pHQxjE$gfk2dzHNhpQ_PoWTxYhfW>T0Fxk~*X=WW)ehL1sr2ahk2ltJ3d<htF)<|~bruq!<nHOZbOH=ND0y4ob}^O!@*N26WwCL@pYdbdZhzVT|Kb{0XltXo<o9D|;c{d_|}6rFy)Ls?3h5a{945I%@AE@XMqKCFh;1n>mDmI&839{cS_q3P1va=Fe2Adr;x{t~G4dxKrBmV<)<|0=U~#>yX>x=D?Da0!lZ+%09X4|XMJ`MccmXbT$ff0D_5oVTIIEc^%t6ktyef3~FDgH!>PceSVK6@<@C28#*w$S`kpBQU;mbVEuJ-^-x*gX}XF;+;e$hWw&G5zu6?Wq|hk?}`vK6=rimTthLK0OjIN%}cvJw!;|l4iI#$R;V9gbHxa73gw6<M$*nMTu-Q8i+`jQ0sYpVj21=KMa>{x>h}T$9yH^(PJr`8)`64P4T!ZYCfi)+X0;3ZtYA<-9qih(3hVDz`^~zFUdi8Kp=v`Zwf(E<gWGZyA@<0S4{}KJ2g)=rLD3-xslk5RfMufs3kE)&%DevLj7!QJ@&HF7xY1{bCqNHRBL(39BpX;TvUEr5<GT>8K=#xKNd+8QAVt_`7YQ?dHf0fv9?b5G`%nOBJ3kWa`?ex##6gtGo9L_QN{^4m0D++}LQgt)!#xc&O;^Z)pl>P|dKjB{#=ji$@ysFTIeT*?|Ciz-hIla(ut#V%Kcz%!y5+f#)UDQ;uOM5y-dUC}KAP6~EGHv4Im>yukux8Fe&O~RWY+YAdC!~?XFrqo3w`Bw8w~ThfmRGKi@3?;><GpwfJmmuU146^aM>lE#Q;Z~ood9mHG=0&HjN@}%LuiM{Brl<EbaXBC}jK!U6!#W0NCzdA#kGwSh8yf|IN?IVQbz@5k8bsga5-Ke8YcJbpxWAfEKuE&V676rD^Er1M{2Osp_RU%lAyDuI9XN#a+Wg4~Vc_tnq-)m=2F1=&FA@(4lV6*k?a(&omnw7$}vG9InkqS+p<z$^dWZKH$|Icl98N_ty0)ouOd@fbw$X48Z#YU??Vv9pG+pVY6BA`huII&Be2*8h^D3^2)MZPKk@Gh=uH(6TclDFQCa6ZG5u;A0-iKBqO~ICeE7BrdS}0OJD<Je47o?RUN`GFf+pThyTa|!ZWf>@y)Yrseo=vU)Bm*o;~8hA)fNWF?h+jVY;~RQd0JUiC+`HM(quO-IR5kl(~c#+#o$fD2+v5CW^xFp|qPG@=S+HMm^-XGRg?{oMWWgT_?k!IZCRx6cT}w63+?G_coYS++mz(zMc8%;6m6+t-Bo(PB2hPL%_Az<vwuP7*HsBg6UE`OW4$&HUR$s&ca_*MnHU1<PRf|;a4E~O@36P+1ul1P<@LKSEw*;<mN7X#+Z5Lx<MKk2Uzr<Z1f>oQ*y#!X6hUzhaxGmyZX*l(&T!{h8%TrgGle<X-pC7MD2yMSpNs};IPavE#iV+FbJN<VWez2AK8RJt@`8-*<3=8@(=WLnX%+bBvLZfxyBvE%;G&JJk*Sfhc=qzj)>pCmxLucMG)NdIpA{bwE?{!sN2sfHhBe_2<3<t^;{$~o<d|y(I3EFze)l6Fr9CTyXxbiG0t>8u%t`a=Tj~&!0CP5M~$5C3ygH=9XqlSg+MpqQE^NBe=~^d;S)MvQr!L3Via7lD%glQy1PZ13E%r-p`@vdh>=&};p=xzqLG2>$ruCaaPl{U3@Cv0c&~K_&jIHLtwqK7MbM!9Km}`3VT?mMKZ!36_6q|;Znkre>sGfrA_bUA(X)}+>$4;$b^wqyX?Rx}!8h~Hk%&^{x6LWCNyK&d<eJE|ZoZ#xSUU`wByRwHW@74Y34!X+w2ug6*khey@|@FzoOZBpvS3HOUDz(XvVxGqc7xb$^66FKu{%LTl0}eu|MN}*-5tXJJnu{{o+H&~QOCa?oLvEG@at6;p$2Y>`1*1o2MTUTI2aMI2AIE!P0&k>FnOTwX<%rZghDr4vXy+ZmJwldp%M8A%UQ%Cgio*&eNu?#XdE@CVDqh9U{}yYdb(Fdz>U%l6?jt~H|8_TOmR72P2eF-NRY^Hm@-6mvpEj0e;}gyd=yN~3ow+$RR+2gKv3BCl1HZzI+De!?NtO#^cx!etLH210S7yr{9dfGh)E!Wv`g6G`~y-P%pG?$H>G!HJFqTaIw&HN{AT@5P~TI_MIUCq9xZ~&77lcpBE}(FIFWy_?kGUp#t{!W0eUgCvGOoR`snzW=tujRItUtN9vERH%pL`(Pd|B;I0G*<f>{juR!#>v^71=1Ax8C`#SrO0A<Vd>#Io;*WgZU(msN*JHuCr}OZO%R;iPzVCZ?AAyVx({rH{ET)mi?qj7v~I($>sIZuRD|9)u<B23oC(o65|x5GzViwAE(rr<brP2I6H=j7VUjypt+wrhV}JERh{I04m6LEgUugS6?wcuiS|X^3iRUy{ej72w3f%cCB#+AKwUHHwLHTSUhyt_o|-Z7@hncv4nGnalo~f=Srs0tN9CNgo|Ay0^sXhl$Ug|1f3}Yk9)g+y4dBoS9KJW5&v`NuG$<ZD{biDM`M;7eDcjUP`k6sjh(!-8(ux7vBF)HlXahM-5g<WxFOmo_<0B09^nN*-R>r;pkWwOH0Az{txMMEklh~mib@K}?6w`T7_3GeS+al-WW6OHsW+IyyaKL+L=BU4ej-~;(CKGNx%3!_^|W4f$r#9;W{MjWZQKSt`6ay8>}CrK7<Ea{qRc%vyb3d0gmWArOL>WZkp2jG5w(DDb0TYv_PX77)&&75>z<ne3i7VE=7kpu4EJdnpprQ-{hMIa{M5HW*IJGzseQ2+WWN1(_1eB``Zx69p}vLwP2|(Y<<kdq@I93f_z6vA^d><=f@jS4q<*`w0Y*yBc(3;yLX&54sj?HLA|rs5)=0we)~3b)&CaT3E>4Xnzk2I~&Kr5X#ep~TZMf9WYQ^*y!4p$5zE7R`BIfkoo-lC`kODzRB-q7Z_rhqR%6IZCc}Rp>z{8nD_PlF7UzqC+MsJue0DT4;#wIuNMzVIFZxrn5;x)gTT?{S087S-7l<4sb{w0%%aHK5#I}a(~3cFmJPFM{lm?qIY4-JDW&&R-73puJ)E?YZ}pSTc~x?ZP9{Iwu&5Jh_-O%hcNDu~*;QU}WZE%~BhvgF9yhLAzINpkeMMf^+{<M3Bgrmk?*Ufk5-Wy*H~0d#J7-9%Sv6QAD%sU|*@7tG$z87$;KGu<H3sLp`Zn-(yT1p5^l$s?_EXWhO%dNWPThn_80jaz@iFmvs52VXol+2I3Xigr5}F-VMloFfI1;tvoni}o3<T>4GRCg7)MoU#ZG9wzB-jW|B{Nt#5j%r`=sV%e+#AG7n_e{74)xZM809tYx9d;s|4MEV^d%hq<a(&H9*;{{^RC~V2{x>0Gu|BS~4&@xqFpdp-1aLqg9QqY|#Jqt!ArExmy7gbj9&5pMx%)IB$<|>-uLgb_CJmJ()j`d32c3GI$nn&_61Yei5IeHZv2REM?=00P#k;(@C3M4xo!~CkaaI0i1yN)6QK5aH#1<0f{4@DAs(bFEaioL5<gi@o_xm^p412LqgLp@xw77s_9fCd0w)`Z+}-?w!h=V9(^R;uLaT<*cIszu$~FRI(jkI0{f)In-M*oI_-dJj9nX13(sJbbh7w(n$5?%Z4fWIy<L-M?+LCVP}ZRBEf+rAJvNHwj7m)MhulxuvS>%hzknNwJye7MeV*r-=$!r*Cjdm+$fZf&;FzCc(|Xr1FYv8Pq~T2erPI^Ia}@?4`WhzUW|}JMbwJbb(N=Z2cF9bc%rKZ2?D-uO}-<Vv<vS&pW^d=q%;|K^45MTUU2kVrWuo)-q_WauM**r%R0KTVLEW+YZdil_>V6UJ1TL&;c)5P&@xxD?3@B7D!gM$CAVPp0_+O8%_DHOQvfVu&qv^zZfkmo9(=GOUZlGCVkJx9G(i?QX$<4Onjw>E^=<RNTY(@T&1eL)>MiRP52>`7~FV@emtWMU&4s;%8z(pIWAJC5<xhm4qw%g;*#3F33C+mrs!7*cq2KBl1+-1##V*`d8ju##1>4RBOah+KfzaKWX&bTn*bb?qF@q~P!+e$3Di*A)=OFNcjl{aJS^$TWb1gK0+@sqh!{Wtwf^;-wg>YK=>UV0$KTdwQUjYUxD_R0MHMEx-O#*ECvq9?{#<oUT=kg6CFZ-_H{HBlmyyf2ECNE$L>J@l_gWKHm2z3$_qyb+M8}AmX3bsSUT*L7jcp2Y%bP{qhA)<|ZO^h*Gm%Y<)2CDoIx=?mH58d&Nn9y$cXo+HhE2A?Uk2>oKDkq51p=2DTyAp2iQvn?ZrK-yCRLzOlFD4tZaGYd_=T%F)6oN!PX=EA0-5I^mqmwel3HrMa0crMy+)jF%`9JWpoq?ZcWHUWE;$*Enp`ozuagiG)(qj_(GGCy=Yer$Ykm{Xtv0r4Tb4sbaT0_24L`LJux2p1J8X4eIc&f}?=*at&N%A$3JlhR@WYDOI{Cq5|A8976+bI~#uTyaH`6NZ!-=#Z8fvpgVZREsmxCIZhbr!wEoRJ_J|K-&yvaDSP|TYVd;C`zco9$moNy2B9;<lTg4!AJ53Y7<bENAOEhwXmf}yN))~~u5+A<mv3{X-@+QJWyL=WafEht9sy|mYs>*Hz%67j2Hew_8o7HHLczxnXETLRtY@ZuFkJ%nsUJC@DlbMa-S4xb3Pul0DVANn|=!?{-dgJv3s#Ee_Y!fzypMb6H3EQSfXpJYmF5p~$NAgmW=O?SO>8@4_eh$)qctpOvJL3q(*z&g;4uti~;ym4lXJbru)j3>pEaQoqqG#$`Yg$-h3iuHSV9_=JN?PzgN#{;fjZXpoO%%J&1frY*+Tm|`<s~|}_mvHo%u}`B2x0t7`ELtE^EKwa7<SUKde8Cx-1>?AyvrJL0#Aev;M*k~lk|wb1akMN~e7c@_(26Q4+!_6GtPH~BW^s9(P(w_29e$V(jdQl%J@t|azW9xBua?u60R!VJItzGbqv`EM%V;E9VYc7}=a0vc@ePnL{fMiwUvLmw*M$M#&z5`s-kdK`zce*kH3EXEM@_%EnFcLj_Y~clu_9R}rMci4!S1tU4jE%MVEvRWx*p{52Xfg4(<#r!5jGLAqU3GmYDSWdALAiOFgMfR4%XhN;jTlZ6Awq~i<hH@1UMHr*H8>}%jg_-&|QVscE@XfO9+A{E4223Re9Rgqe4B`?pLOy2nUL|wyU<qJ>f&41SP~yL+0G2^R)`Fi(r<dAHxs9YK{nLx0?)tCu4w;V0rHVGi|QOfC|~L?=3|Lp_G;(;1<Ei>jyn>K?|m8Ivgmhl)@9UeZlT;O!>(}?5kn#Xukj4+GN4NDqOn*TN@6<snGvRa5y@k#X33yoc4(lK4g<VA}D9MC2|<&wBK`#uKRR)$Qk!mD^$V`LtQDcsVNI_3BCiHA5;;zQS{DnnqsWDBBG&E+BidSI~%p;|I{>}q5-DRgYfRPc^?^e^Lfl!#`(*-#HZ5ySX_7uN`J+|22S8JdFDb$gPhRE-=52Ht#9>$1iN?!Cm(%3(QSBHPIxDTHv<|HjW`I$Rsi^$wr1pxU@ubj2pqD@mTMC#IeoQ*h^gf|dwDFP@)YqtSb}-lD`LbDTWF(=r4j-xG(;SkhmOMG$>4!dgnSN8OLe%zZo)1`gnz=VIHo<{v=yXd;=Wr5j}D&5h|w~w@hCCpZY1|dDbXAC&PHpVTzK6RQ#n(zO~pX*>D&nr1BfU9pHm%y&hF=(P2<ShMu`4o{y2!t;_Sp=-iJ;yT-k{_nBPAy_t$iOvT%X5U+`LE^F?_)Ph^ZOsAIm1&&;6C$uV-!;Fzm9u|x0dW|SzI&aEVa;{l8Xvb7i8$Gi1MjlSZD1VuL=D@?c<i<dw#MuupT2*~BFj|DKUd>mdBUc#yeQwb43gH%+!%=+$6W#aC`ILF1JfHjG$n5EWT5};tRsgOeRF^-{sQDGVKjoQmIk!fCrR1D@|I5GTLzNyts*p@C?jBD%Sr({ot@CO65KA(k?Mzbv<9^`VFXPBng57)tBwI`ThZdR>fOkx_*+<8aO#vP3X5IWr?Oe~=dJ9-hC8umPQGub5co-wzP-f)~kfC<IcKS&Tngnm4_7e@}>=n_?R1t`B@{%H_EtD8ifFD$A#r=>SZ$n>a78M5oFeN?6Z`LCsCLuNMt|8u1RTPzYHv6+V4HP{MpUZlH%D!6#YubBmBD~&dku7wxUxuifPaABQNWPx~5dJT+N?YvSOkvnlqAhMREY1C8p8HVJ9L?{*wSK7g7+l0FW*oP;_1#q$y`@zk4sZJcyoYXSJqms3%W63d500fePcP47aqLtckWZ>>NkH;fx#wKNb2!RXIPZwAK@srn38<piQx!E0oKc(F<r^e66jssqmqeoP1DpP&I!W1cp<JRB#k)y%J2;=Gu-b(^lC=8E8FtW~ood5F1kCscoAT9m?{lz`tRVXdXgC1tw7ec<{-j)skK;4ctrx~j>kpXW+>U-VdGmDj<X9U?>fQ`QFr@nHW{glxUZ&?^P<a;zM!(ActT%slIJc%&cFZQ~y*38E;=EfsAEC2JxplEQ#tJJR$U^*TP+^>G@Z@d!{<#oJ2NIdo=1mx3NjUQ2?x<Q;I|D50T;S7=f<9zdKL8Ri<wgR7&=EhS$Bx7F)S=i`8l=n(HYbL}X0i!L$%K>chh)oHARxd><Dj@FLSYWxE4uUVD7kl+eSuP3#&?|UFEyD!Zl*+GF(nbj1Ifm8EC6)jriLd$v0u&usDTJJP(8Qjo*@IujJa`}_t{NLn^6r)V@-n@pT7(2cl{NN{NZ#)r>7OtA0Rgcc2a9nIQJe{6zeZI&!Hd4G=FS3|*wWbPN#?gt5r?i=9#CMXv?pSVqw1U}7S&M2QVB6QR$jq*!itPPbBIASG=_ov3s+(lo)vne-Z(&^nXA}F+PP5J9Hk2{2Rq;iN|r;=o!ON-Ulp4}R6`M*%>jpkh%E6zM{-DQ+6jr^At@lCnGTX{bqV@YHQ(KegvYWQ*nCdAU%?u@1jW6j-vqE_^h%NATt>O47K;3q1p32WC$^%I5evUOkpc)2Zgu-d>VYyxbhJxTK)+<JS^^G1F9@XGAH3Nf3uU|juf;euc*XF;pWN0ZN^TY6JVu_wx!ZXg^kO->S;+w*FAFLTt>t#5pvss4S{+vs)WnDgFrfsbdAdgACBawD0_?=NI&|+-5Oy7E<qPi0?O~}ZR^;&jo1ocd6cE_@%XxY`)XO}M`nBvfa9Ef@8D3^uuerl~TNZGci%YD=hrG|@12dGj{@s&vA`u4ecv2mg;T<c=HzmTK3V#wWnFc^J^4X**ZyA`ogFK*d)MBx3QKUS{SUZBWK9a~tt?>49ROc5lp97ZlBCiv+Ql6ANoxvpbr$2CjwdE&mAf-dbARxto#d(0t$K4nUifpu1p~*c}G+gQ|h2B{y<z(9pRaDO_q7Dvem~D6sk79z*5CJey%1}2I{Pi1HmwzG&hr(#au}H3LL=ZhA%=_OK@5EZAaLGGuObdLv|D6Q{u2^2i*A&Csn<KgsQ~ibgYti0@5ToDg{c3Z;2H;JEfv~$v?VLZK>|c)?dbh6bHL6KI9ymF~j;hS|5WD4PE=w^+1z%tboqCrIWX*YEJka9|YfL0hZ-6m7<hr^a_6Dk>{BQl+oD1fk`=>ixLkm2Ii;yuXVtt-`JgG-PoB%MyzO29UqIhvYujTyHHM3h<N+-vI$ueXLq-AU_8f)!QSsDIRcDR~fuBJCGzP>ZWjfYQU8dJP~lw&;itOJOHnVrT*3wh{$1z2QE3ezz<sTJHf=lq?F&bQjHmBzZnOm8p{jkbo>f#aDZR26)hOShPv(&71U2eOu0;s`po96&xjSaua)L~vXqdUfnVqY6@(las%WWl5xZtkl?$uJZ(BoK*lHguF`Gyt&ntQ-IsjR7@IaCb0lnxYw6mK#i`;A{xP2{frc-%$4PjgnP3dlT^CO6;X?N7z4b;@#&cswFq=)`qOoRfZ9odsqpw#zt4mo2|1U#u0A%y-a%e0!%#X9s}t2D>C(b~pMEe}8WVc|tx@40fBR>aqLPQZDquYb4M=~Smz@&#VZ;oaf&7MLzBuTl<f&=dlp6#IzA7?p?tI?);~J@y2ZDZ)f#d-=N{an~&9(KY^a{-{Xo=YrT{o=*Q{ZqZal!ikD1jwwCJ2wWfHB>V!_VgUG+bLAxMNO=Rc-=2jed`~d|B4bmT76o2#^#m0xmvq_2V5gj`4~Cr~{bog#Y<Ou<h0@qaJnXL8Dp|79Js(DpQOs`6j224l#Srgbln&&*_hD_?tn20>_}ke}h%<*gl?Vujz%ztzkHjvOtd=a~QI4@eWQYVePXVt2T7fgkT`%#6;Y&&J!^l%9x^W02tYwpuD?6Dd+MqEdHlaMtW?OMLC&wMH*^wlTQV8JrLR`4f>15%YoQtH1xOB16w_c2Ct0CgI=%#l`xhzQNtlAikwp|(jx>%_$Fbr3XW9LvN}W_<WCFvjX;_qp%Pw!i(Pk-?Q>FTn!bSwX?=o-k*+qQi|4)`nP+~iWu3w!VV9NWRWy^m?w5_o`^C}me0f$L=vuYp0r`5Z+xS83hkr~cRx9gFqKf#!-+6!W@$YwgwJ}PwyygQLi2ZIsn|gNa)3<L2Fbw9{+`1u-dq<)WsjhQ@&#DPNlBUXeAVZ`Cc&K%8?8H~!Dz)T!u5wkpJzSERF-f!`3=_trR)e{!*q@#J#U9%okbU7eEVa5AS36LglG{toaAG9sit>NjBiUaQJEOWGs$x&K#t(j<mTZ!U^$Cjc)*R^Q3qV6r%Z~^VwelMS9QIvPFCu>SaQXhNm@s3oODCHLW^Fa9_$5z9I6ss6W=$bN<T_f^z7qz#ku&(1f9<^gkf8E9tiL4xM$F2-!~J7?(49oFhmu}a98H@Xt@{V&9jIWG`5*9z^S4+4fjWZyEriauXyV!2wc&VpubqzN<aM%?6v<pDm7KUOTh_Bn3cg*EdgT#wfz^M#m57*?5>tWjwyx(7>drV5QRteETdq7{gMZf<P9*RpV7V-G1HL{Yy+@@6oT$?CUJ!XgI)}*ClqCr9t;J?*sNhiY6^e;UBQZC4f88oK8{a7aeV&a$b2a14Z!Z*rB;gSCJ;yXtw>i=jRV7}=w3GlkT&|4o)5!g^IKsR~fM;f>MieapNOxq8rr#liGIo?FdX|x$dA(!IhzEHMQulT}6rRe;Iy)3|dlZsSW4$FX0TM6o`Mur_4ikv_TZQs)s<0CCxBTxKb9rG6zf%qEnn#O&doUt~qKhvd1Lq=4V<tPMW#lXZ|8^saWtUi#f`Q<`?W@&@W_G;YM4%auxn1~diwcmoYPf9LuI-EX${76zpWEGe$p5@Q=>m~7X+`Rhv1CLZFS#ngye%zksQb5+8R{GUU~XN+{c#oKxC~eoYc>^$C&gRGN4%|i{{C8;#bmo!VLA#jE}~K0)V<PzYVV@E9$;swWF%D^AM6vVDfWWXKE3u)62L3OY{ovx#TTXXWB6buY8E<>TL^l4n3@Py33YlBdH#CpD_qECHbl;yV{swymBf#pn2yv6HUx#5qWA=he{CAK@wlX%Sgh@@SiMj`!wd0bOt(5Qbo@c4X?pMdU_UayCD}(_Go+^kDF?-d_>Z$oAzbOrF`sb3?YRy}Mz3z2)9z*>&D>*sm`WS6N4Sp@O?exnr{WG6;=wmsQnb84?W*Ox9oI{6&4ZYL7_`|k^Oc@Iuw16&HQlSmHzLm#x?{rb+4(ZY%UV=t*{^6Bn-WgNce*~?C2LR3;iWJy0d~Jp5P&2AGKv!o@0gD;wwdu)W^Dk6By4H1<*Sz(ujb^Zg_VPUf}l&lD%Ld#kcLqCWMzm|GWCK>gE<t(eF;>sNtU6w-$G(NCUq9z@?i44RStikB&KmiNQ3{RJh|0hTxM}_2zWt}V%*Ks$%IDZuFTuIz_9mccT#>8qw$pQsO@v($)lSTcX1>IG*emDg0z$V6`V8^J=3a+q-p#Po>SP_%w4I>IOP1+u*R_fUDOzWM${g>G_02U;w09^Hla0FN0WKQIQ5UJe!yGifH!}cfoC(*$y<wx`G#+b7OAq#?T7?DTJM6XJF9KdxxY7Xs3&X;oQIT4hS5d=?v${zUBX3HO{+m!-uVJ9hzf8i0%haVWQj_ZVB*nW)LOdD1AOa6d((kY2gg^#H8`O;PzgQ_+Ff#M(51<e<QzISy8P(vHI(^j1>GF`4H8GoI%Y^FO-UhV{_sd>%~CYozo*Wu!JH}Kg9U=OoPtrarmaZ!Uj`_rN|P~WUZC8D)EX^$3A;o*xmJ7h2Um1Ce)}wy6=Fpp@Rr)m?a&bA;9hbZ*Iw23oJy@ya;9@6EHaN8qGBgmrstTh2;ZB&g*2dV$WkdcSkJA^)g~L`8sKHPO5B2UeTpn4eF_XSLq@+SdM@Q?3v+B_)}IMGh1ssxby?e+ND*Wz;U81gJBJPmJCWX-mm}^8ofL+Ps8x&0aSpA-yE<z(?7F2EWDuE9kp+Lt$I>$iY`<~to~44Lt1X)iMIK1;L<p$3fP`wUxE`p5V3NbAUC&w{U33xS7U_l&%l3`7FvV!`v3!A+-TzX}NJaPdp)PX|#AeMQ5F6F&XCBQh^{FzbWS!tcX+cFE4|l!FWQ9Oh*7~R0sfQJP>(1ZK8VN=+%bB|>6MI5aQXd3{Q7{}(4yHT13;}Mk(|n^E88C$NLvT$7eEPLK<(Mef)3IAVFWknZg~AX8ou;~aHrmf$&Ug?&Z9;awqI^QPRE;5Wp6ko)@XHC5YMc8r=$cDGuNei)>HfT_j#ETd)?Y$#!)|$&GV>Y(3p5Qpg|dv?ik1ELQlu)>S}=b8A9z4MV<awuNBfYqNp_t8B;#+%*#lf(@e!!;U7Q5}dhob~V%I92eFK1NWfL`)m_o(Lhg3+=s-r%OXU0hk24C8V)e$f{P7nqtu9R-k7KlQAOe0j1-;T=R9LY8H4Rm>xhmHDn)euangDJ6`_0)Cf^-oPb2&pyx2vuJ#l$gykcNACVk(j86)0B}c>ErE?itUoOXYp#Iy~Ob)2x=mngm=(aV4J8?Qh=8b6QYMR4kp0Ia+QH*!U4sG{zqJmAU>dfJ=O9l9lt9F-Xr^qAP2!Xzp=q3uZHvMjqk<9)YwEN0PVA4W-dish1U*q)S+~xxC)|&|GZ^_mb8=m*hkhDt1Nm><&(aWVtlG5Ef83MUxPJT(ld^bpnfN3kNSfY2e1ENxI);>V^@rj9_MSRwJx1wo2j{{q(bCosZSP6XE()R%y1L!56|QP&eL8q(L!HIrm4ud^JL4fZpT~}CQR*SOlij$Z2`Y&(f9EnL;c=MlBJIDOm_Kno|``(hk2WU01V!g5O%bH8mKY2XYWNr&o8)qFzm5I8#Z&QFgB5v-QRL-v{UMsx9EnIpLRCRFC3Dzwxw<Vea0SoS)Rwg-q{lA+5^ZQ=BKX5JHS|QoN`k~$mdykPtUH`Mk)c|PD|k~Zgk7k&!YHeFBCbkA^dH;Xs6WRsDGgIDAM!@cZ<F$5N66KL?5RIW&IQ|<`~aL&j4m)VQC;U8tnA?s~?qKfXIf>S9gjI$7r-I9wwj``qb}QCQ0tJUA|Ceg*K2I!9)=o&CdpPhFcQ)f<7L2*1%|jiguPby8w-Dr{jf8uCBWb5}ZvvVz5fJT&Mli>3xB$vh8NJ>`q&DA-EuwjUlvq@*>HW{cB_xjak2Nssan&W~v_UqrUv_3VuBXZHo3VADDUi@V#TU4pbIsHRk}2)3>1ZugRtZSxo@-+zSli4S9$(vfvrvau>KG{ND&;Ol^C7@mtLBVjtJJ*a>ixb3PgF$pYLRNU`0f5xA!ypEv0+e~RG)KrUyuV%-eA<?F{3w#0gYS>@UN95APN%z2;Vp+DHydW0G-s6OM@(_3lSYuEv{54K3k3kkZdS7juspndD!W5)m+bErm!L`^$mCEC%5rVG1ybVC$;ftMZLz)^e+_cLxeUwqyx3A(@0a{J&|nk|Hh=JA~uv`+mhhj`u-cBeg)(md!|OYX0_gs^qpdJl2^0^JX=s7<`MXt0O^r`nI_`&8`Y+6EE|!O;4pYT~0w9NpfkZRD+Rk-<U(%8QGJ-CB!@O+*w6IqNnX_XXdM)&c@ZaEeD8*(H>&Xau62R<41L8qgzN(f<5FdJmbkkeM#$!o)Nh=fDpW+)By{B$g<R{&<{BL~$}Kf3yt4RofI7wZuM2p<jn>oS3Ll1DdL^V++j}U<=V|MFnh7?se(SRR5Rv6}44H?$vO$+a*HQx3t3erI{s;MlUls(>2z`td|i@bGYwYHqUc^D56(c*q0gF<B|Ubh$15^gdXf8gYdph%hw5aFd32e(9Ah)Z&Lu~mk2i^1*;MLfV+UAM&cs0@l6=PT6-7)Kim?C%dR>9()N#XE(u&#@1bIaHZRxFqc$&ZaHJW&{}fiFlrB0n?3&*MJ!P6#kmKy+Sc+crB>Yxj^NKmD6OT>LOyI=VnpZeT#V8=?XU`tge(t54b21L-0?p72H*P1k4d^)N39fwgUWcnw%I12*#iqK-CK`4d^h<_=b@+bHSo-f6UH+AzH>VmQ70Kq#)%8G+>W3Jy4-&2f??HJ0Bn<rl1DZ6nq?v2TDX!{kZpe_?&{fYqK-1aE{3hf%LrfZTAMIOpVufh030;X{b=)s*qD3l<@KPBQ%Fo0Scw&vM<)6IIg!H?;#sA-p048y0SX($-uN7?yQCe2q?QCkuD$U_ec$+R3-jR2YJh}h^N2RZf_wXY$4J+sw7Gleq*ELGdZP)sqELT~BJX#TLxK3o$6@lIu)%r8WmRs5MF;0nRPlq;avdu`oi;hiu&~{(Q!Z%N^=Q*CZxmraL?!T^f>WUK&=zA4hn8LZD>q0~`t^MjTOqiJAZSEso?iOO?S<jN9_!e62P2$XgKIlZ5H-&@1gnwJ~Iy&eo-n9W>9XT{9iJ(Bm@A!+-TUufrIU~K(eiQ+M!c{NzL`jP_R=qO*4+Qc7ILZ+l-$H51TJ2a9TB3%l8URL$Mn9FAsF+vsCF{>cp|1vlj%FJj9#v?F@GMv<RA58i)~1f=f7ziWN=1JlbdM}#Sv-lHN)sL=Gy+UH8@js%=gKZLgU_}41ZpC!y@${O`l?B<{;@lK!+w?G%Zreao4sx%wR|=Oj1G=xWR7bd><7lk!iujK`q|erUwVCKHR8%7Q-qo!jizHgIl=+qPZzAh3n;wc3drBmA?rDDQCQ@3b?W4T60-k(Qa8OQ20QsqV1D=0O(A8tLqelq*#BN)pI^rn8~y1dOlSFcZ`_J;n_Kt+voUL9e5tDP>*++i(^Z$oUtB5X%<>Y~8~cs8MlhTxxY7`~#-kqsuKpu}6tS!vnyoi&chZCw{0=crttA|j*lM6WM<1nR*mJ+na9KN0`Io7tR=s;{t)YO&P6ekeoFqXMV}=Y)TN4xwB#8A2NE*z3qSPf1XTPqnf%7i`#w^;%X?&D4zuGfm4MyL80t^6qKOv%zpDG7KUfa(-1weW`4WpE6I_4lC)&a_~%7I#eqK!v&@eb}x72i&?-tdGT3d*kEP#^(oz^Ks;FIM_iAoO!t;eXR~FK@gxp~lgeLIoQmC_yo=1J=|ys}NZop!k@ls9P-iJdpvu_IVT+z@Z=+WOd*|`WS|#L-D4Vp3H4dsqJk$Uzr)JxDo+E03(F{!(ut{mZNUO3C&1R&u&X(BXH->eqiTdWgB?Qvd}aT<onK}n-D-(MzmGZVHy2*Lj><n2ozq!>Z!^%)7Xyv=gtr^peGoUSO*bVgGuI4cQ9*P?x;=R_KFmz(PQG}h%>SpY-kU&%gnU%l|$x9Q)bju@KZ60Lqxr2NpTtGdyt=LpB*X+>s1CtU1(4jeENW<6d%swI?q1mR7rqC$CG}hiUQkwIDSm$gX)%X$RHqRovXf}1l<t9HCWnAppE!ZSZ+L)#w7)_(`Wsg-f5Db%x%Q+cw;qjNv{fh5`_B~<Y$y8c8L@+uj9c<6mythlKP)3bsY5J7sCB3<-c~ZBvtQt4uW1P1qSA4yz%=KM~?|Lyt}gvu~a^8T-D!=n@XHb)ggd&?$rdS#Orou*b^$*8>i?ZBllC>(IHFF2u3L`EK#^I$Y@Nm;;vr?lfX;?2uSB*zY?;7l1ZZApu+V72u+JB;mpP+WwGvm-fS0>X18j?E8$7wqok-u8vp*bCHY8}|77|~En!|q@m*#jZk@PY=c=4m&a}^25d`%JP$l_#0xIRPX7a@KL2-aiYG!d~PIEt?xyKnp{X%QEQK6OO)XGJ#`We&Ft)=Iza|=rP&pyaidhSsj54-Z?Irxndy9PZuvF9zSO-qU1Z9R=#1bZ6!`h7<OV4d%^<yJhG=EkI_8Y>cRr_zr-xhdZ!4D%}?yIogce-qH!jR)?eSZ2yc{J~Pr4p43Nq(;%DNmc+`OZpgKx(0ZH7~rQ9>c~1<)(EIsREoG;UaG@`zsRAp$yPG4HTN?*H8l!H-hLN18S+odpEx>bBp{G5<Pi4iNT2O|0|f=pgsAE|uY^u<oi9nJ9xQ)APy(twLKt!}0`>(VZBC7bXk81MHnAO6IzVdHINY((P0EI&lC#t1!^fSBpy0Jla8shFK5Vy_@wBskooYoRq&nsLLjP@igzi;>-uT6mp9;=|7KyJ^`J|(lX3yxTDOHCUm0LtqJ`b#gG*Y=-(6300+T!#EYoMwVMB`vtGGcRAhvIr?(I1|b1s%4hh6KqArv5IqXc&B^PUpZiu+{5SYEjJuJh^K;A7OHTbyBhVwNp8;h~1I{{Jd>ws7X-dJ55K|dX-MSOHGmZ8)k;xEIWP($#X=vQuBeaOB^^)YuuWBFjsRp`Rv^Hp$DS#Mvosgc<k4b#Q$4#ZFHao%G1Wd@`ysa#B@?2otLQwLZpFm37JBdizn4UxSDMvK~p%RG1Hvy<ju0>sr)1F;B8tAZn3|!5>!}N*v<dM_-6Bb{#Dj%?S<pQEoh8!yxr?T3YWbu2B#LL6ppan+~TP5dy_oFS5kcXf|y4x{Lh$Q*U)PWbdr&)=>M{o$KV1nF>=hT-t-FHWy5m3*I0>q8n<5wC4e&kdH+fJw(cue@<7M706ej854c&HL%j<z9sPh&FO~}G%IDvw+=@+Q#t`)>>~F-Nxd6>zfN->-*uSD_09$;K{aH-{Xk2IMcvJ`hgX$Bc`&Y0WApa2K*Vd8-?R&snAZUI{7Z8_j)ZU31=vx~4*qZl9fX}&pp>`nO3a!TQ%STqc(;c=0IcwZs9biN)hXmCJ^ev>WOAaN=@dKZFmoS2eB5n~yqqERU7Iz-v+D}@f+Xy>$`ktSYG*m2A<;~Y|mQf|Oub{a!0fb<Z8F>zQ$-85YwuSV<55ILPqh6G;0y@q>CCAPQI%|NKuDWR>W1~MaS_?+&;%_-dD7=I2`U)_FP77|F?jQp~dMUmeP`K@n-pemeq}bvDcr5J=z@{QGc*l1W*wwO<+qjH~JdxV`oYA_0>?wmM<tnBG3NkPhC7#PlHzXBO<{Kppgt<88yaHmM6jG$cMl{!Gq*3}2e(Rv8KYdX(P#*|v(K7Fdwb<r<{Ni~!4K<cx)nOufTennYFN$dHjRhyWnM}{^9*ZZipNY)FWG_!N(Grk4k~&-Cb1Y@<Wj%oL7bi=>e!VP3-I%4iEVqZ|s@bZmf9ewK4b`<?8ZAq8e!?A^7gK*(r#b6}`%w?bz*;C-pYql_po6|ttp;`i+Qjo(p`{JlDxjeGqwr=cM~=z}9`O*NvlxhQ$(;;So|*vsnk9jv+m9O)ra=FZ=<@4!E>c((Rxb_tTebp+ez<w-7svx=R8)m<1Q$#dY0{dt0w`?N+i3!lh>DVGCku{imq1amWi8lpT5_u3(IxQ!z}V0wYrHaEi!f>k$x;T7*oEAI``QU%tk7+Tn|};=L#}+^nCr)TG1ZluBBF%3AwiN!;YlkW|B5z(jp4b;G!WE?0ieH&ft`4e4y>$H?%@$pT|4ye`Ah`%mC;o~K&~CCgpRDy7XDLoAC-AEsj4IHrp7~#jAE#m^LkTht_8ZeCZRwmoFQZb!G^6SA;UC{BPw2zCZ@vyfMT-Cr~&U}Gc9Om8p2(7%7R#b^?TaXEpQ}`oQgas3S1ci)__jOfR3nq2@i#n((3#+&MEvwz;F79lJxrO9fUj-@=XIvL+(_NWWzcQiITog1X(%ytVCU3(r>K=aUed}W$#s-1lyGriB<(g)7j?%@iZf#5fu$2K$|K;R^E7FpgO!ts}d#>BRA#4oM*AP#T^a3Z_ehNM?rq039&R!oGmsu8_sq$oJb+op=sgVC^ARKsLU~GuMB5iuP*y*Rvd@=uWeWxi<4N+h^{EWXE_^DDE@*Dxru?+fVk$_&IMRD?>k5vK3eU>pSlAjA`7KR8`X}KzJCTG00cmAZJTbNO))5%Q;PWG7BP7S@nuRN-J||E04aeuBd%0{`_^;|UZ)=D1;>lHi_@m_%5mC2Sw)GfNhF9V6ZI7B3Hbu71fI!7q~SOoN*>ZJ!wyFZE@`XYq!B`Ag@inj!J8~BoFL!OQ|ae^8zAT+5M{!;P0bv*pR327qVn-TvvgDOpj=6X44=I9p<|@wHAwb-s|7-u*=>$cVMoG4nyGH-z|D~E6&S0r%t2JHOvbE+6E}>SVc)OkI7u-!7B-J+^jc$ofs6Oq4A7O!wB#1w;L3MqY=>2ZoEnHB-}8B`b<$s**Ju!X@Lebs2pdl98*qjbkLs?@b4+cvTQtU2b^!-24jo(%A9bcBl3X8H5MIKxQ%ZM=r$2%HH*=lec&I>KKkh4(t;t8fs(TmQ+i3%bxgt^2_N}N}rN!*$=Q=I<B|GG*J}W>HtCPw^ML!@oB_C6k6>p#?=s)CQ(1ft8IUsQnW*PzrHT`_q!Ko9PhV~BmG%>GsGXs!T4M(CIN~aj!;6<d=A0aS`!478KbppL<{xL-6^<Sa!&Pf%7TozJ~Po5wX9@!vvRm&pt2oYnI2slqUg`jbL7ZgfY)d9SSs7)0Et#~9hxhF1F@6OXUg-<)f*!hbhX{BMyFe~4cPbphu9yjEKhgOvP*vd6zj|Sy@IkqHYmTAx!p?Kp!zd_3Wd(?sm$ZiYG+h2xn9CANgUc5pvFYJ<t-%N-s)U%ZBOb-p}S!Ppot}byL_DGxsGY*#Y4rt@75^EZs(Vj?>|Gjz8bFAFgc)pAEv|)gbkjfV+b_*NN25j<dZfphc`wmN&olPWBl)ZD%*qE;UTJT6CqI7LqdLh-ReUxiY5OB%riN$KZ16TPN3>6(-2GUcWH27)C$XUH9;>w4%WzurT8G{G-HA6)~W^x1=sFGWeY%xZ_0AvE#7yHTUbwblnwD$p#{nZ{O#?JG;87b@cnul|r%#(Qr!gdglgyV2jI`3PUaJCKRwk2D*09;k(Bta$F(C<zv3veSDPa?5n)p)wE<ZC2Dtx@~bMcKd$IZLD(WK~04D0VQI$M_+i<tN~J{@V?uf5qSesg0^vOcRW?1xTEcT|A)`Dxg^&7l>)RVP_@$@&Spye&tLrc-FU_WT<;*3(xuXb+prPZXNyw>H;iljXMTISO79%61i8uB=eBdJe03FpVsE$*dQM9(-#ZbPCYR4(;ywMgu!>%h*<}F!b8{;Ll&NZ4LyfBdm5s`a<XMf#>wU5lSJ6++|#Af8bR_q(MS5n8j3~a4#A%Wy|K>U&yO0SA~vlQ=X*rgQiLyXpEl>1wmBL&)xQ?f*QX@z<l})4uH66K+{!ge2&@Fa*Kuovgvrj>+vT4k=5xid-K8Ofj;r}9bO0&=gtA8oae5x7W&<>SZn9qg^u=!JEY#cMeEVuUQkSUT*~6n3#a-7(6cer2T%cD`S8J-g2ol%!u|L5_sZYA}W(z(wjG2{N5Ad2}oFOOyo?)0pgkJrOk@BHKPR^2qbj0hIU7TPa>GDOnj-si#LIaIEhwgtyE<JS*<-qwRY*LA;^iL<XxjnUoqb!-1SKEjLK5dU8P;(b$=3$}uNr~~-cG2NS1H!7OPGC#@GXg}xO`4){%!}lj(hb<HVxzQkGzp_VA55E!@~8R+kB!Z=INVx-<<a@)+pC}x>EmEc!r-0YI^!8R;;zYXK>rk*y~0GC6QruaT{=_ycX(J~z;{qjq3409sMMPM0yIYinwIa@w^wX_SL3^EmkAiiE=M{;pYr_eWcge)IJ8gDvLNS-UvYp<gU`K2WhRPR-kHT2b}#Mk2>_Mzkv_toZwv+<bD%h_JxY2P@t2enfXw}{p~JwMP)KR?QM&Z2DYbBV#>A4Udb&n#|4AJg(?<MP5k4F=pkd9(9S>_5U0rPLKfM$*Gx=VmgNTe%Ly}F)ZI_T^0Gl)K$tpj{-N^NI&bc1&w~j_)E|V)M{apwHFB`JiBT2BBkv6|qD4eW#!&>BbAr~c!RJ&&L$!2)M6tNSTvz<KqWpe?B2+zKCRuM{=#_)UwRojnvpe+5(SA7423d4<=E8dwC+n;BQ3^t6qoYG&pxA&aV)0N}YmxD*OFDLOpi&>fGi1Z3eSZjr>`6q~#uvo|)XPVt1vAh?Ca@UZ7Zd+XPaoK;t<`3idv=G7mTS$JZY)Npz_TGHfj?{BUjGn@=xD2KZc8<B5I<ewICa-dosI4>&H3dLW&SDU!g8&|Ry{nh8G|i<QpM&K8Q{d7$*==xR><o8c6<eHD$HcN(Ie0%U*XqQ3t*tDd+7eUTJ*ZMGMDQJ+#vPHQSxpreSKD@h@}I7SFt)FZOaZBo`dmp#r4t`@F1_Wsr`HsfYb`q_kMYtoM!*p!H<HJbQqhMyx+D;0Cu*AW<5lndws>@B_iQ8Kxo_ufYj~bnG35uq5}8{E2|y);+oLg*IEzu!y*0dkX0fH_p&&Sw5EeBQ*r$Auut+&n5VN`|Sw^3h^aaMI4Wd{a>7#C_DIOacJjIUi3KnA<?YDVddJ#$+HB<;YkWv(X$SmEfiXa<aLztjgvNjzAmes!XhSffi2MLK&2cqF8-y2o!BZ(e>ztn|QSJIm?=xKh6aq<ACH?ai*aa8)9D2NwT%^LqlJJ>$9>>!$e6X_}#?){doO2g2_=iJ?C6XRn7soA1QpvRa32fYlC9lcive`&T_WPxS%Ilx@^8m1U2286k$H+x=^(p9vXQ|ntJbG0~uwOrQ-*=z8+a3us74H`3&X`&t8pM{S0vB$x!775GHrm9*wdEVox236LQn7s*C%+GWoMhzyeo{4Y&t`>O~!)9*a>*={hrXUkz*blO!|4#qTGFEo`>umB=R8zN)?GW}XcQ(NhX7HtwRk_<mfJPW<Woi%FNcQm3^vwl4Qbp_tL=_uOm<E%F<I3pasBxT}hC<o*Kwmz~Y`ylGBQwY_-hdljEhRwNg|#OcH<XiNaj(mD!bW9i8;4OK7h<)BZ!R8e!dZ?!0sC=}b+bt?i&gfTGxqic^2KY=hGb`fl2mZ5zRt}cH<jGa258RcRw#H6q0A=dQY`13k;WYNUTSfz2CwG8`!7vzS`-rB+SOpib8(#+x>uHn`NIm_+GH=>&5*j<MwIk%0;U1wAr%df0~kL8R;RB<oV#Y_ssU12G+=JcQiCToN`)<tw6$7j*EIFr12-84!%t^>qO%bI(JRf%qQXN|7)WvlRU}aW(IZJZXOlp~sLp76D-#rr2ny-9pxIj>ClYAjpLXoN@N@gmcKIQwCWpS<Jcf&<$Z3YXw<At3et8;`PFab3q4iLoAX<K27gS0_()f(#803oHrhP#?`5KzTgiYyd<v<z*Pua`^)U@KH4M4a|*ev9Ck%p^f1sy7Xo(P%2(ofY|7XeOGNnc(CH?{Ta33^8_=?#M)i&V&zcJ_KRZT;uO+-(B!&t{tM0G(x!gZY)HFlJS7d?h)ZmQ%BiW0cEtew$h<<}6aYNnS4~T5fT6y%UGhtvA%`DIXgp3qtxCsa#*5ba9{vffdaEJZo#3#y^E;7w`kabgzeUZV6IfJYyD!m45G@GXg=$|DS7;6;~3d2eY}B`nghLg3fYQ)Mt?qNmuxivZ1wl%r&?+!S62aDBX7@?09<rvg;ph5Dp>PZYK6H5P^^BvJH-h$)}+HgFw$7m>Ch0n5VM&n9-@0ST84i&fX&!UJZ6iWhmwh{QfXX7Id36!8@wveo#k2*d%RY;)B*P#Hp%uYxT6PH8Sj<07C+X(O^|eebc05RbxL8uy2m8cc&NX;OwzMS22x?qav_6JacYF8FTD#DAhe*w!a!xDIeNB8i!U8z#JD#?je4Xhr3Of-3iK_#t@`2pKwzB9BcLWi#k+l0NdjD(yPaCbpuqh)=aZCq-5iYw>~|cHem9@&P5D|#0gJfkEsDtqPq!Sevlx|Uo^H|z?KxB3qe1&R}o8BeD*4q(IJJ*aT;J%G>t36+5Sfv>ny4+x=4X3Fp!o#zN0_8uk)_AJXwCQ(t2hB-`c=`8k#<@K?H_@3tAJa+oZ;!R%DzJup;J%w+Ap(ARPA-7@(s&Z&%BCYkCvxccH7N-w5(XBq6wIbIv4CC{ezr7pF}dZ$yq*6SM0Pa72wgmX`Ezk>YQGRBYfzV@FYR2Z#xtWgF^%zYp<1UyT}-a-T6zhi&OYsG)ZatIj@aSi4tPl#p(k?xud0#Yw3BMx`=GhZ$UXVPXUzVIms;N(6CMU(9krX(D!7DC-i6i*CO1IC5Zy)Z!NrP3APHS*@EY!1Qcm$_FKQ1p?nCf*fn!Fvz!+PTRH0wv%=!^f~!n_|CI7md<WxUq*}J<XaYnYq6M&k`mcRCxvsTu(tCUVNuDv1q@r7#5wQ7CDpvofJT&IV;HDr^(^Eh1IN&-FB!?Y?yqQqCGs_@a&H(t2qA&Lf2?KfJ<Z`-J(8j#YhW>{sq<eBNkLjlf{m|Ny0%_5x4^Ff7PQmGWUS@E1yVD;R(bDkDyc1{O`k&qc0D-cNrTp+P<VivKzGV*mN^p20%xWDddOO~5|Vv{TRY)~;JOU(?<SGdBB5qVo~qn-ML4n2nk#M0LAE&=_w04osZMi5UrOw;-$pMGfwJ5*N-H{^7cHyafeR>j+9gh?S-SL9z|!RMAe&htUgtO;ASb!$c<9nFBHNhzMWD$106%9XO6v=R43q(`e91I>QBz&Rb-qtIDs2M4n)(y6$OyT@!}x|1YCo;eqrJ_lFkT`4;q$-qv*Yhx4oJYt2ZQ11@w_+p-*TvVQ_$u@u@1twL*i7jcu09w^m1GEDu4!t#WdbHBIY}pP=U^Km}mU9O3ha(vjLf~lh>$8LW>Ho!zF%(D>{0!kx#8PAzza}rdw+uCnK^~s*u%Siw~L||D|Dh=Ky$q1FJ~Ec!+K!$gQ)q(IO8gMaGk^)oma;ET1Uw3N~ntz|mfK80FIg#u`$<cUYN3wLrjb5m`OvE(uS?SXy3jsP$yd4F{Mn&Bpr@cmdqf`H;OhEOt27u~wgyqRXT8Zgspt&`5Bu{@vY_4B~`*Rc<!8SbKLOmj=jn+?|M;QC*$k8%96pUw`9=@b05S;|ohDje;6qp27aT6bp^IeH%tV2+s@-8MtCYa6@@)YlV<EiRAR`BiN=64<SPuBSQ)aj~hT`IE&<ereE?S?VBZ^8>DXkUVrU6epOhnh^rm`=t~fyIrud8qJxr;HxtB3tA%w8KoTX7fsi$ec)0g$`M<1oaIaXcIwK1AHeRj0%A4i)YLf)*m-~N=R&mUnh6PX@H2npQw@mMuWEo77G`(g8dw%Oayh`us-B`$=k7IkWTN;j`G1i3(CQVVbsIo%K-XkqeD;zU&9YLCh1TTEmQ$LrA*@M`jKH4y}T*bQg2FU3Tw0k~wKG*hZ4uGVwR=T|X|2|nDGb4C_8vO=Y*wL6%K*)Ca9bQoK1g%Rm-JuULJ5+z=^;=*LR<Y8EQuM~FauS*tRq$zy;fD`i#tL)^58Sywm?)?4WIhA=v;(?k;c4TZFTVH#wY%ES7<(`fJYZs+G;G#`3gW=QKLo`Pcr<{EqH0Ls=sY1LHL9lUz`dDq)$(#QBZ@<P28z4zQ`NqLd!bXUP^W~EjUQ$zjC6UM1;DG1B_#4FPp+NQncNOK`CWI)seB_-Y#Kk(o<BY!8Y7!=#?KK>QeYyDC@d2dPjD%TfW8vweV5q)5nP*z&K}lnW_7cI&_s&yq6(74@=vY++8#8@*9Ki2VogQwB7~f>@bU2wB(3`uvdhdgfJ~pfI{vk&q_1lPW8m__36y{Wmy|$bBY_qQkU|v0j^?4eGQnb4i|$HwwU`>IceU}9b8e<L=$@cDX1l=gN*Xl!2gSC6cKTIb12Af<&5^LfAR%qQw1R_VEBi3MT}yJ?6mOt+Bq=uY&YIFimf?Uz=CuzX2ksVXdZeCpoJjyh&pi*|Z+Gbyj%anQ;w{kS)j2gN%NvRMu30FKJn4${VK(XYr_!uevJ>4Gxq7b0M|zn<g?H!JJH30U1V<`hZ`WjGMoZ2LPnig16yjb$CCP{Ix!>k&3K8r9450m8czj)}qiw4ZY<t=odk9%Q&c|hl7p?M}QUN(0)g=zrMiuVd3|+&ivB9hp>?}ffGJ`O-dM`7i;93NN$AQAmSQeb33h?O@%_wUDH|@QG%5w|fdrcNv0Kqw%&nP=&MiV_$8$_D$FC}S~s}46hgvys#w&KDn^ZJ~yGO>y{=k`P{nz?t=EHYOC%XsJV2lA|}x>fe5``vCnMRzf$cMz`iF<sIaUPfu*>X;cel=!B?&Lr)(@|xBeM=*Kt6RVe78W`rF`*A1-xZ7+VvrbER8ps^bfPaeAWo@tyEbklp+GhETbzb`ct-l?udHe1X1`Pts5_2r`_Q8Q*zxJ+JC#colzM=|EaogK@pJv^$x6AxwN3N3tJG4h|>jVgf9Z{lAf)rre6ReUyf)Bo@0}K*C=!b$4A_NoRnRmk$x{e6mCgO8eQIb^2QLeBF1RY6@!4H0I<T36!a&+9BZDyK;&Rl;O$O5JAG%JB64<RSbadg&ORI0=rfLK~z*PEvIWsbduwEXlAc4pvCh{2HftA<>V7h}x^lz2{P70#O~C|w-)`BAIvK6+_k!VQM_4hnYCN3SMS{i)<ZSU66sIMLu?IEgw=Rt1q%@xm^3hf)5&y3&Ouys#DTwF|hi@#kKNnm)!aw97d@0<6ohOFp{kBZyy!vXD8j?K5!p!y2OYf*25YBlBGWRbB7wLGxid65So#$IA-3Nu@86C7eiL_$UW?_73xL@QmSS4d2;%L-aW(q<dX3?{B`-0UyuoDvJd(%=NB-8~b}a6ikZY(MmxQwgb@#8=&iX7F*w;^Vtwn)A0~WYY6Mr&xOMDb_l2|w;_aah_bbX>2TNS+Rd{6Bu2k}u@nf2|0+ErN;n`{A!tH&OvugxwCWkMqdUzkiGhP=_?r0DweXrF+4!g(d1-n3ORBH;so1|JWO$`ke6Ta~(9g!$^+Vo^0)~bv1Ho1JE)!>)*xb;n8UE|x;sX6fBR+xau}%aI_=KTJ!5Xo7hwQTV9p;1zgjxaLfB2H8Qn>>m7!!Wdbhl;NztnyILe3~PqC}8XPEgEB--0&@;oNgT<a$2wrcsKF&DXVMSegDqyc#7W!se^<!bTW1B4BGikNY!c+STu^>Inew!Cy@QS->5Go#?AG)Z%Shht*{b*^Xl{uB+6!i;FDSO9+l<Iuunj^5?1oX$NmdzL{FXqdNi)=w!h)W|%q)^|U?zB?EruL%JS!ohu*b1AJJB!veQIHw#{PX;Sf7lB@7=!npIDR_`)-EFQ*5j=AiAZ9?gEQ<)ZmiR5Cn$w2#21<>MjHdFfM!d1qvj29Q`%5D^$8Bn<Z`Tj#ynQJk014raWT2nr1#us5O8+!<ny-bk;wg#QeSgrFjs+aYK^`d($R;$z4kx@VRc4jl9ChGeYGA$8Lqana|BT&$-Js#e7(kks2AM`&*@VVxCKwBV9cyBpep>IjEehG!58hQ3L3)!+?5JTEZ(x&@%l>~!9-t`<&6lUw)Wh+bt(g+|SWG6C&4sRI+(10<HNSYv?H$G7zIvfh@Kb-6-+JNLRUVIbTgRJDWILA?cDi-(_Ae$cb-k?=OunLbT_8>g;Z!GIekxhcBUqY#AX?(R0W13@wNDl4TlWQ;}4|+a;V9S911rY<c0+pCjp3Ln@Wa*PQ+?73nf$6%D1-OLLu<9;zFC>Tc46L`#Ibjp{-}ue?^u7Pmn#(`+<j)1M#ztwg<L*5jwW^U+k}`+zFuRd}J!mSfx`pI=ts2VjlA`E6O~$j&){U<u&_G6gS{O`h+(Y*mH`NIb0S(mG@SOk&c@cgNuzY~W23-=wUK3a0jxaHxLrbW5iYULs@Xgh#g6)*7#EXp=@Z;a0jhTX*Ex}L<Zw2XkJ=%8YVgN$x6bvoT@XRy&j-DWq{^U`R`ckMk*!_>uFW*rzngJ)DGjqfGrwICWqtx*zu}@s-LsPt_XeACX1Es;!5fnaaE9u4D`1EFJ$3b`>e5_DOHlZD76Xw5J(?ek2YHHe?->TL<_$u>F72%q`%uC;WK)kv?enT?F|Hf8RJncqa>0mcx)wi|)@F-zZUqS`!x>Z7di4W%Rkx8<*4atRd&t3T8;eE=(h}q!L(&*=IT*xp1GWw(01if?twmZ2p5V5uapfm*FNRa~oK#*8y?sHF|&UhNA%xS^pY{w-t>l>5M%I<Erkr+GJAOHYBP#~@VqyVr0;b&$1x8QzBkz`<Sa8PlG75)7O%3>(w`P9GHgX5s#ten=V+^*E9wAe@f-Rah&S-7}vHoNt_p%#1A@YH6Tu2xr-RYj9hqw#8Ave?E;SE!7*MuCed6EIaq7)JuD#m{e?4rVwDO))A{K-MrLobY(;^U-)Z8xBIl!$$(cfp$s|tzL!KZJn$Y6l62D+3mEmR$zJQr5^39X0IrVs)s#0@AN<y)NR;G4+r3+6|~jT>(*kef?#J>I_;%d^OZIyrZ&6u%{x!gxm9W@?Y2p!mS>7qYpKrbxTARbe->SD5>xvi>)X~3{VgrA{XD<0Cak8{t$oeQOOge)iDDSn>53Jl@cZ5yt-f?!n&i=o-4`mNP+1nL{zC^b2^|h56#ZM?U<#D7{Qv($)GG&6qgPUkF~}^<v7++Met}(H+_l=yl2(y|r?GUHNCmFI*#Q4@3>GRVad`SQP$mitZv~h)dQ0Rk?;nPtTT&-?EVY>y4iyK5YC<K-Bt$NvRGvdB6uE%D5JZlCr}Odr83v6ff^&GtNIAcO!`w`Q$2*Bhcb22o9SHQdeB_sCl(JeR`t}D&mQ>0!j?-xwSy^K-5>%Iy_UTkt5Zx#Z4U}Iaon@wjN@#{<?cev7_4Q79>ztTEOkAgLnl@*>UbBNPvxlU1g0|X9K?5buw}&V23;gQNtR8h1!D<4fu?UiZm|!0T+1goe%~s|)Ev}W)=`>H7@4Z{q@@8vin{U(V(xSBzNXVLRZJ8;(5(kt@t+A;dga!<tBmYmD#;z{6%lV&%lbS7S+_le`>l>pFVD1^8e`9X7e_r}rGwL?hU;l03^1@67nrN~*YC6PSn4g?nAL5u}ChS2(Qf^(YFKuk-|Hm3o0I3}F5;RDDxjF)oG^|uRo;H92gD?OT8YmTt!~tnAmLzEw=X)V|YM#_gyfq8E9L*LK`T2-b$k7<A_$^tLGEuiz+%aUtHy)@~hLC|m=fjA!I5~hdrZRe!u$FB=7Lbh%Ttp998CNJmWEGdh!9S~gL2esJGy>yGpysV*K_j+A#X27cSKLo6xp7{suMUAD!Rg=$*Fmvln!k=PZ=`fz=-_~4fbqMM5q}V+BHo)mI}PcKmIGuy*;%?Q${58pRc;=M2BO7S3`O)RN}RNxB+5!M!bH{P$})Nz1I>X7QV%;Ww(jr0T09(Sdb~L9m0$!3jpqDX2&`mtpI|3!+V=N1H<`+=z6Qsl9aJg0dOV?>3=fs1Ka{}P*dXRD%;2PwA&)`N9g$&j;hxZ;&?yR!A#{ecqNu#dzJJEio3q{ht;?eDQg*t`3sua84hTq%N1snJ<f8>18f=FUXP;&fVBsHCVEI;WN<*y%JmUaJRo$5C?rIzyuZGJSCR?PZiKz-JpROb)UbT9HnZxQrMJwmaBP4Gak9!I4i~QI#0#6iJ<nR=fKC_@?DvP^defTG0-H&LCBYkRcpSp3?R7RXH1TC#G;$+~8V}RPwo#IQ=d43Yy@dzA-<q__j{RmavIo1X(Q**5uY!HHiAVyi`_wt(7BihO0-Imrm2IEK;9eVRA$0dy)f>21{&daS}G?CorWhu0n#BU4al)m5kJ;g4^g<^pTy#K|`NEDc$!LAwFqZtKS@%SfP4)BY4r1tT48-#4AFOZ?QbWR_T(zqs#@)t8*gav%;>JQP(6X>wCEMXjbvh(~vYxeqx$PzxN*ruX#4)io78yM3c5+)g#+8yu|hj?&pU0zi%R6mzpD(M46O9R{VUMUObzaFN9uU;QuY?+k0r*FiwArzMaw`IHQ1XSz@mNn25WBfu&D!k<CY!CVc?YT_Z><KfXhzm_NSM;~JrNX$TP$L#E<m*+7p!$Syo)81uPW}^EDCV5etn4T^j=+v`Z>3t3#kIg3Za#^)>`|MI!r2S=XKYuTR25eP)XZ<adslJ4ViY@S`>K<TVh&4~!cjNG+90%+6@rG@;UQtET07${&pW5J)n}C^K<^#7A}y){6vC<WA{3+Y2HHLmQ5mi2`I<^eOGFn+;dEqV0uE?d*0N-&B9}GQp(v()xXk$UGg1`+f-b_=&1YR2HmUeMuD-%0DwwQWMgG=<7KWEX2wr3Wx+9vbgYMK?sG(84l^Jo?pu~}?8aqNADQ{}W*pB66x!S}sH=lk8S#h3eqTid%1=^ARm}?j<-5Oew16B@;sAWnbt_!V!q^2;nwK94C&B<IBX|6meU|EiS&5DqQSpQ4!RE`KExR(V|iBKFS8JqhO6a{}MKnFQC<CyXXKtehio|+7#MkE4hj|J>E3I@c)G5Bdw$5o2&%*7O{jl()tcvm3w1UB_mISm{Pbu3gCQL>|(NnM+^Wv5$~_dQ{fFBMN)yC<VI@P*X}&@`SrD?@u{MaZ@u<0Eadb*ZhS9AFJs;4L6!m=JLw-rhj%p0m(L4BQk{K-{e)IDE#iVZoHuA>IQ|?x*{{<OaXwqgQgpuQo3aA)tciv>UZ2vARhTT47F+($S%SNwV+vYO_Jz`jOA`d2C_pjI4dAiU$Xn2p{V7#V@tpU||)0SVdRF?WP$D9YNFL^v1<6H;4a6#yS?FbIgop{;?-@o0?&F)les9CD;xHf-#3jx${`R(n-Q)q{<1D;uYtQ>Hxl~35NUMsk}JQnKt1Nn64qK`DNaQ0tD`y;tv~p#d?#&eg^D?$V{5x=9s*ud_&9C7XbY<B833L0<8{HZ$pfvK&RBP(MP<Q<YX9`N0G4|)b807Yle4URr@@vy;;%3*(u_2Q1#Trm)kLa6R%?d`Ap0*GJ|cHrwIvsG3lg1R}(~%fh22*ya5WCkaB-HPtK2XMi+FR^)kU{Ebp4pV7)T<)iNUZwh{egS`|S;eDZM4+?z&m$!(I;Qx|GMUEt3+V|M)3GKq=!&(K~2O;1M?f*gXu^(qbQQ(I*kqSpjCJRj6$+DgZ@@&^UO#1UlT>?9SwRPP(yYJ{QlKvCOiXD33|?&%NX4P`3aOo(6Ml<!S7@7{nXM#XX;W@+2)sDHA*89mzfb=*E{8wz@<>SlU8Hit3j#%yyJ)|<NpCbUPmkUk41tS*4;TtkIH)~A_$pv~*ear4Q+agXwPo8vEJ{*@{X&>5P;bK;^S$2(nZ+pL_sl+Vk2K!P(Rg!&uLG&Y{!u;V+E`-TaR_YRCV?@UlC8^MTk!vASF*h};n#|u*!P9Dpr28AgpF)sN)7iwnqz}itk;rjV^iy!*qT4?0k$)2xv*_X7C?u(D~h)Zhx|D-|R_k1{Jf@44|BZO#8dWB=Kk%nfTuFI4~E*s3par+?e=e<lOq>6%$!Sy5)tbz2g8@^PD;eTkonrC;-F)q+r0~K_jk2x8^<!NZR6pNa>ag=W@CQ@UbGck)Nu%{15kuXIhQp}>;Ls(*E5Btc00*Q4Svy5;e(JpSo&{vT5&r{QI2kmZnNzomY>zn9)_!1NxFUKg;so@GG=E)nRv9_ZRcT`7q^u7W4$SS#{G~5LeKPgi`>~5G)`2j{jZEE-?wYTqU*$`O94A{=d$Gm#bZ!oakjKilY6``wgLr|@+k*fnnC|{zjClqq!nF@D#xOJE2O%x_rst?y4#wpPBJ8*+%3dq1|Sb8F|Md(9bo)}q~$TQV;jP`@krmJ7SPL+R+K*!LJ7LeSIpTw7~@&yg(r}2IGc@*wwN&J;+g6ajf++ih5APQ<1|92qi2Ru*|E?NgfdPFLvoLlhS*ZeBFf-<R>V}dIuy4bZ;WAAAbh^~GN(r;@*q59LQIp-h|E9i;K>F=xYXeenn7ku>sgc_|aOx<<S83Quhfi?q+kWQj{CJE0F=|A{gNvZIUC6Ha2Fxd5hbBli*E&_kvBYYBc3FoIEu=}vK0B?kO7V9bi;T}?m9B#s>PrfJur!m(|&{bd`b=46Fl-@WJ3ykTMtkPtv4_P_*$E(9i1|pP@gzL2>&G<qD;(Y6fWYUz7s;Ok7M1Oygp`1x>XaZ{J%17)deU%A;t<v09PXbQs%AxKTT~`Sdg+mfY3$dy19SFl*)8zVOaxh2}QMgLDn#+#-jz45+>ttKYn}Jf~46{mBYTu_o)0pTnM}tXRtOrGdm+;PF&&ez1a-;lvLk9L8&EpjoNSGd<k9CLp!SgLvMNzN4@Kn%>+^euv+K#4#ZJb|*lr?jx4&^od;9?%q0{EySGQsL^o5o_`Dhz>n=yQqz7>TaU^w&q8WZ26Avg}xUS%}leGk{{NlvTFAt;`iMiYpLi^nTdE{nxzPQOR_9UR-Lz1UA6f3eUoK5>}C3FQ+3Z*JV37TM%nIOrZfSjs<ew!6Is*m)d5WbE1_;6u}TJolV~)eVDO#2kU3;uiqBY<-#U)iL-WP!R~fK4kG7wfo4Wn8c34^-g$KERX>9UbN=e!Tx4;MfC{6N8&UFDK8KXFJuU5G(`jhSY_Lb20xS{A0HHqJ2LB>=*k2qD2v;7uSgem_O=5PD9n@)nQG)`XV1K>y348?KYO?CSbNaweMB3=|okGw#{j2u|o#+K)-b|%A@tiO28tPm8F22bl_O9Kt5Va|wDNFN-snUavXVWX2IaL```a>}GN#6WcW@6)Y(;mF(OWq{{HzVS1C6Cw7DmwD;EsRh-j`47y#g~T=n#+BRs^)m0w%WFL5=RJi#ezHfS0a@44_ol>Hc<2kh2>Wh<ogfb@|9n4g_#iMGAPJCE|azy1A17fJydkkW8z5Odo|D==QfBZ)3+Uy7smkWs?Bk=Ckma{KkEJ0IsRZAgWG%3hFqI@8e0t6>;e3!dA{q{GIMN2%GXo6!MVCJC~Au(s8QXacg8I>J6_ltadj61{F>%~Unkg3cs4GsXaexaxQbHC&zTa!$>JpXXvklct0rkp`40-&)U#+<;q?Gr)I8=K{nQjT=Sr&6*TZ8VDdGVb*hAC9(uY~8T>i9IWKTUozEAq2<a9qGhz0M)IoC$RazB0`qf{lf>9-JUxQTQtru_8SL`L6dIo>pR7jE&>0Re2za9BXfsR*wlyvL-L78IKmOFzD>4po4F)TJ6YyONLUqGXh>v<@LMgIY*y0h*?q2pymWlN{jLqSVD0LlGkoek&uGmL>EXwrwVVd!o;gO*gb#*3+W`<X$?f78|ZJY0g*e%Q(+A%C;2`hGSC=JPg)D7`*!fCW_qeOR(y<Z}jITs(G-&?TdPX67txP#R)Y0*Fq%-J|j?VT+nZ)cIFMO;c9M4(v)MJGUM?!a<$CTh##{C%23uf+62@GKX#Fv6%xB?7lAcIuf>|L=<b8VDCS6Wjkm|sVIiAS5Tf}dn>_Cb>r^lI?dk+2LlZH<b<p&!Ats;DK%J`4Wo7$M+@{RGjFyUDLs}W2D2y*DrM2Wt`b^hYrxyT5=3pcg9H@|U_MinlRBK7dl_e3`J9)wMw+1~$C%461|CH9^z`wlUZs+tBPBYhGue*slYfpn3HsUOeEj|bg<92s)Ck(}qPc^oFovjo4`wy6N(F<K{vthnw6EOU4kb`}lvs39f(qgVlNCBU-;#~!f;sCv|oap!iNgTJDueVaNw(oUk>x`v6OK<Rma=QxL{Pp|1*hnIIC)0oV#=?*E6b{YFFc^c5Rq>`dTWuesE)zd?oJCMtoWxu@=yQ>eSU4WVJwk@Xa|=fbnn|=-fTfxsSWu!#H0r?x77{Ptl^gm{lW0ba3?yfDE3VvD$n9k*Cn9oK3ZS6oepmX#fKZ{tE|}t!bO_EX$eYv?`4Z*E&yB|$DMn<xtlh;_o4+n5Q5&M`^L<6<5-S^<&w|W{QVP2x)FbWk9Em6_^QD);#v%mC(ess`rvLs1GjG<gIA>{i#4Z%4KH6L~7)(yP!F#um{~9vb4G?brRxdT_*=5MtvI0j!UU`7aw=*yoC7u`B#uPL!u{H1Xc*MLDTKRF#Ql4Uh*jskaJLSAMR=~QtU)bEKo^(8~G$v^(YUG7wr3nM#=_yAs`?^O()PrizMB~C9LGb0Vq&Yjo3W2iI$U|taN{>>58+bEay|Ql#=6K52JGVrB9U%oWSv~%9Zy<GzKY}^3FYZIYo1@vkR@#p*u0!<WX;d$V?`+b>3{{Hq(<g_`jkGPA$Iw~xRA+|t5MTOb;~v81M5;(7U`c`%0lY?_eWsiHlSlHonECPHRH+T`VG0!DDb-`t8V+|;X5h>r6NaeXIeejZvGZ#X{@k1y!QYdo{|GbDO3J>7eW!H*qSFd0w@tNU1mh8UZJf`*hyJ+ft#qtu<xa%l$`w2o38yq7ZVtjv>}YTu1nA`oD@vx8Q27$Tjc0iEOGQai<$nH|?i0qwxd?TWwV=y0tfyko7@=(FC{zb{M$%)lRG#cMpwCn-qUyP%dAF;}CI-BiC_d_#$7-X^98}5k_YJx+L0>O*ps<$!=XE^;v_FPf!reMIP!=GT_%J&#`R|>{A{GWteV-1Du3AtphHwR$jb*{_hzxZN4+0^#G75^QAjK39HS^zmqW1+IK>-%w<&oms^<XIbv9Xx^J+vd-Mo#!p;V48}J$`kT#NFF^f;zGSI-i}r`Arsg7_320su~3Eak)t1A)-q*PPnism14h+`yloOV+%js_+#=jbS(}4t6<ccQdmB9KVI>=rx2~FEImah5uqT?i19D;Mk^D4YganIHHmR0CF+-rH?@t1Ti1}*SH0?Du&YEQ9_9jEXgFf4A?3MPc-B#g>+%e6x0(Bg#}I!bGclQ-hPf9$EEFqgY{knfA!CaUj+S*G!#nDE+0!~^z)Gap@h*^xZ7j#6VBH8Wa^u!|L-vku=FLEo5|pyGRo9z=CUnZ`4qF;Iqjq*URO*Ei(rsaHN;Ql`XC`S)J}O$so<o(OB^&V-AQ1Q=0`@e!g%$g(8$PiFs8Z_K@O{Th78=HCPzLNY|Lv2$y<G-7Kznl#ZB#Ammg$5SHS@zsRmRCUvL~QZ9&+k~=d0+Lf|}gFW&?QSH{*Cb<Bvm%6etfj{<3L|x)=OT(xS8swPl-h%$y8;lHd<))e&te&0_f%2Rq_k^oOIQS#LSTcnanPgn)TR55PLJf<mUa+liBvgO2}cNJhclzhox3c}I{7LWw6=lf%&P$9_p~eN-It_R5d;0*BQ(KYi(}c$9Ygm=-Tv_s(@3$t1(IfuY%RyZ%@PGepYfK+>&h{EhB7ZS+F|Lx<P13U{7bUh_u0#dZH3AwzII!#P8MQgSiH-&u_gwWwOIW}8)AOF)w)k`|=+5i7<Hsf+NYRIAWp+k?))ti|XQd7>B<7061}Fo59eS8%#E^*(cFk#7EJ#Fr3E1`5Mg_&!dKcOo?%S~jqEdO~8$QlZoDT;JdxPvS%rD%z_RZQ=w|L(=u72RegwDLP;lhyZGFr?np}_p3E%S0*ZC$gZ*JRFO^yssnA8-=)b0$j8qFhJ%#&(uN+!QyIdS5DvFN>bpy&sa#PxKyrU4MZ5HXu$YKFH-Zi^$~A3S>}<mgZg@o^qkwKE08EE_S?OZPL*e{L)iLf5@SomkjF~jFwvD<hCqw8NzC0g{Vb-+J+SiV(*Ldrmt)DIY2tc294^86e_$-~J6I@n!gXL<z7Qc_YD%AGtSOUN}0l`7$(pvd~l7<Bi2b=*g5fuGiEH2b?OsvU@xyg`p&GjQ->2QL<WTATj1r%T*E41G*Pw&Keh$bS%p!kEurAbOTH44NwSwpjr|MwwoDy&*QTphY!ng>Hll1nkObL|H{!Yo;cfZ1c$`eC&TI56Les8WhZ?jJ|OP!R~IlMugwrII!a@O8Z+tA%rF=s#ylAC$)Y{U^l5wgmh$tDlaI{-%bSfO9_?KNT7eA323p_(=C|pj@eoz?L2lu@V^np2KYdlhTJQ=5n5l`_bB(`NME|sk@Zhj@O9cdM;13eglqrq5x0Y`S}DAv_u)54y_21FJzH!h(OR2K*CQypWx!6%r*eDPysoSqR%<78CB?!nc!4s%tcR(b)>0Z5h-cghkP`3>cGIB79GWrE6nitjYSDB;9X)W49r!304#+%AYG1?48U<^tOZWsCp+X?0t0)@0Ek|@uutmda&|Z}V?*TjW5fK*j2lvLCXPiGvqKYPOjee<84#eXDW{q_b3r4GzLMj(L&o}%g{D+o`K-Ahvgy=<)2HVwJdP3+a;3^C3TQ2yln8AzW#_=4)DTJZj@*Quepbz@#yzM&e#jxN4V<4+Ltr}<7VvvfkqiLf!VHsv9S<NW#X`8GAhj~bK%!PpnBO>gjt1TlQLSSM9CrmPkK(l-_Gh9j<8`qT5=d4e!SYxPTG`i@M7*ZzZ<$l-2z*(f0NiWqr9}n`YUVIWkAp;Ai#Prji3W3*c0wI3-Gt3G2~<QN+5xXi-GUU2^Os0E#nr>sM&d#<Af^d$W`L70bIZj~int)biQZwYHju`jE$S2EUR{Y|f1gp#)gzG-2|#s*H-b8Q89-v|{{Ag{{Ts5<b9HfuE<_az!3zpEX=jl&Cw((oM0Su{RYmw>6UdKQ3~R^*#F6fmD`o^2_|NxJ#!QqMk2mEiCFL8X)rDvYf&*Ai6yheZ^yL#NA|}NJF<*ca$_O%4m0x7XuS3={+eR3<qFq~8!zatJ$zbSeiogmWxs;yEN^VOdH;VOa0wBV<)9tz-{e|Z_dZ0_5z?{-2g(q`6Z-o%`w?ZkN(v~Q%GWIn85Rz60<K{K8+VKncDaMXVW?PddIeGe0Swodg-@CCpJZRPufJzaj-$20@A3bg|CQr93&<33y(aG}!QfHCsd{Oc=03t)h@5VFwQk%mQG&~mK&ajZ$OJIS`8LfJ>VfJ#}JA2C_6mx_`OqfZf86Iv@-Hy^!{gist?4;q`h_X#+yqTh<u;PxVdsMPW=zOFcm}3#e+#eAr7y53t|5r&}bx#W`XlwrC=26Qm%5b)WoXs{|bFz}#O5pO>it22)f^}wAyR%Kep8;Qa%1^f4c!GkqRi;T)iHSs>A9T3HqJ}e2C5kl>#J@^k45r#+|EETEcX>u^{!;V!3g4`gd{E?jL28D{6*sILo}5wX&R341>}I73!$QqmX)LPTmc5E*3BFHxh{Lf96Nz}T?(RVq{+)N2@xWGovky6cgrLuyc@0}!dN$<kLaANAMT<GOpq<xR<ckFz|Be}{&Nf?{M*A{Yj8gAO<Y0!g4id;HN?hJxzD&69>oxrPAXS=k#dH?%U+hF1){bhDF6QyjIBinSbQJQEDT8KMFNJJbA6H^5`--oqJ0B-TX7dJj(tg1RbS*8}xrx_F465`9x}TARY3w=#vj@lHsceg<xg@ZiSU{OUN>hCn!p`nv(4Sg8%=&m}JK3WMkc7>4*tLdR&mnOw;z<Usq)SAd?9kUG32b2TDif(3V8A3$gvdE>4B1N_H53W{>VZqL;bj8JQRTQlxGUv@*nB5#=i=7#jtDd@T+2xEsRF1+{Z2aS7eyzSrt1gNUzUO2+WiLN0+Mw^=dQ$r1q@yAK+H|m`sGi0Y&!G-6UJw^$iyYQu$~XIuPY&_9CfciAZCM%J0SCZnAjhb#Z|L3YDbzw#|#N+%m1915Hhy93=y&fc5M~5I77J9N&Wq9gnPL0^Be%u>7JcW$yxuP;faI_D}X0S`k?tJUKc+j+OCAKUraBbCAYB9e6#*;(d~kPbIT6wfM=}diqUykBJZYJR#NkAy82{8lW)%#jUeWIZD!|oo$=*<HYP&&zJa;iR=sna?*$_M7v^czq&+>KYLDL2wwZ*r?KZbNJ+(W-+3z<PT^7i`GAjz()`mseU0HQ>%LxLKZ?^Tg!cN)R2_>oSzN<S4T(oFF&k_xCJ==1kEPF)ilX^^Hl4uh5r+dcrhMYNSSDfN>Xt0Y08&eVk>nQo-l6lNTgGu57`!oQiJO!^fTR!5?`Sy~upwYJc1G~I1)E|+L2Z9G{atL5mC24ZDE>S0FGMmlG#DE3njd5iXJ>XO;045)i&p7}L)w><W4{zkif2sYS<z$5X#kj6vMg2pzajky0rmU%eqrELHqv^QO(%*}n2=aCj<HgZ7`Sx-F0kT+J@qOZ;2PJNXUh3}}*5_UlPW`k1R|JI2P>y${VY%=o1G|e>OALolhVF{G*O~a0i_TXYb}0q3IIJ82k7&oRqr>N7m>+hM&k(`N02N2;smts$*pO%=3Ihc@13^Y92Q4>%{iI~Kn`&;H(hOJ(Xhw7(Ev6oXuoeau!t4BtXzfxIXQe}`;8!2ij>~9rM)E95zxG~H^t~o6sfp}o`kB#^nWo$>55O^0=CIw+TX9%@m<&pC*pj2q3#G2*9-dD+`-ggm5d#ob+=MlG%p#Jl8v3+I*Wr}gdv(8PMxwt(YIn3zhE&Om&vh#Bgc7IJr<sw$a7A@t!uz?IWA&gIi=EJ9=BfWLa0)+e*+N?6KEZ(x1qy54^smixO9iHLN`M&5usJ{g;?ia&Ev!nTF*hX(H_X_T=JZ#Nc`FCJi_~zp^h{0Ph{1R^N>4GnF!^^|VLS3-C8%IQ2XIe2{fCEO!lCaTDepv!<_}W%klsYzYieR&{F<t%I}B{9RRDHLN8~g&$YL%inmSC5l2U2ls1BO(4|E!w((C-7?p4ulV0puWF**&_(Q$l2vnW+_G{*MvMk6ZMta<!(%tb%ZS;JJzgD$mlx7ih4ZWv35R>KJZYG5FF_i>SY*Verpu}G!__4u%-2u7#-4u8Ql@}ew$Rr-<0{9Y+EH!^k>N}0J~5o}`<hDEdILII(rQ^<1#A2bz;o8+KcNn9gk6lqYmn=V`h-5Pz7`KJ3^^1D-3ak4Bj&pGYq)}jtlAPffAz-i?1S@0`m>>MKK=bc`FI|z~Hfqn4g^}ZIPE5lJ^_D)o68a0$xzR*$Tk}FsgUOJ2E!GA7SP0}SkJKIdJy(!{Vtd9n(vy2RMP+MiH={V0WwK3@o_J_By&=YCN*uyNElHAXGBSSL-<cSNMTGu|OTfx$|7@FekUVkcL(zp@~aM2oV^b^21q98c#sF$1i4INS@v5TlYgF!vO!b;#NL!`5f{)qU?6gc|L{)T(?QO#uxxYeG>6DgXr3553=FknE^?4$Nz+lUV8^e;p*)hMV>oZN`BD%%xwE-<HeQ_CqratF;F5BUY2xex&7RY-&xodygFn(m5%-H{qxIhDH_E%rOCaXu*1C~_yl;35l@=|2KNTO96j%+#jR?0l8RRGPbDmU2pdF-m<Xoq%5uF8QKkKB-hQOcZ4$gj`p+@RB8^!3Z0{DI?-P)3ap<!ltodu$YWjn3goko@Rl|G=3-=tlN$qDlu^w^jk{da-;#e1D1ud;!P);l}8o5u}t@#Shf_O8ut^n7~V&&MELrl>yqebI-2?4a3!r+g|YL}1{e%L_AT3)v0RYAy(c0G4vU(GkCA34H4zo2!Fi0e@>?rN6ijak&z-R5cV$lpl>~M0#@iKxOl1C=s;hL}n-pTBu?{4Bb!(lz7QG4D%LO!f0!>8Uk5M#3D|S>#%0BbC24-`}gaK4SuD8s}vj>S@4x%~gV%xE?c4o+>qKhLlvxm4zY0p1B()+x)fRH8kX1;uLr1X-C`(JV3AesH#mr>)(Yt_rno#fj5*!2C7efF<h<PS|-Mu`YjB&h11IGx&)rVI3_dXn8`n@$<apKDCJ$p<X<`<3OAQj{U!z~?<=FVZ`Ts2A<{L==4?apYMp+id>{GI9z@6u)+P+&@gP8CrytS$_fF_vbpL@O8ec2N@)PSfi-GFNaMu$?qaWcilpS+Xk$m3d|{$<iEQ5nRlEZZBI-*(o@n<tpYSxl!Tnf1Y&H`jTXT{{(34Xulf+f?Ag265R=PuV#%W)$_8KfU66k?5}VRU18z;P5M_wj{l~yB#}M7}>lKYuW+;Guwc20{Dyl<<xzHUBE(%!64lodnzd7XdH#O{(dz`3m*f2^FXrCU6SEh&hK;lw_GV%3rS$~;6noz!gG6(gS(e~e`R|NoZQvTC<oc}--qc3=J>;9+#fMq`ZK~>`<3TQS(4q!k<lRi{`OVfvSIB1OgPcc&SC-v_U8ZtBJ=7!)N(wd-}n|RuCfqVg`LXKTEwVco{?mre;gx;!nr{uWh%>%zl$h+StYgr^Q%zT?uEO8Du9%<RBc$V`!gR1XK1~V{KGrMRagerzjliy}6MNJ~ZLAeoV6J0C;&OjD{`9>0ntj>U8uuJ8_Jrb3t=ss`KHIq4mB<;xf5|;^DCPLA|iSPDPQN$@gPh72A(cM&&L)s!g%b^;&D}5Ld?}X)Jm6Egs*IM~@sj`#<WHwZ*Yj2`#A&LzazP%{9avAtv0=^2tYdX0aE5PA{T$FbEX|0=gvIg%A$0?3*LazLkX*r)Yq-HA3b;EPj(?p{gh)n(+CC7>-!#^f@-b@*|W<=rML|l*L6i%|d9zj{SB|&v*guw+e=dlWav1P<5;ase`IEbXKU<=UJBKr5TSWI$s$|`G_#9$zxrow=50w^<gNWF$f03{I>7oAozv74+G9J-!OvHri~bWOlGc33&oY$8z8`)p&u=4-n4!`Gg2pe|4uo=U?nW9@%cYmcfd925i6X;C1m`fT-~{?>t2WjzkVJPUQ0jrqMHiYu~BcY7MDU>MF-*rq{|jDx}ux>SwfWMP$it4(3e>{yMlseJOX&Wf@q*Wl3$cte&LS%UwA)H{Pe-PKX+73hDOL(+zj*+V<17}Yb+yi1omG#B1eVy=guxJVkQpS+H^`sAta)NPJXrvO!Gsce~d$gWKfP$1Wj@0J;QYs_BnY3e!R<kCy+i&VYrHI$6=lFXwtHn7|GU)tBX^<p>&JFdI*(6_<vhTUy-tsjTTvW*CC!jP2_h;!IryGVgLI{ecH4cY5&aW}RSY$WMAux6R20;o@b0%LB94LaNA*ji?QR{K+?xE6;vaVHd=@+5*&&UQG@s45-QX&|EVT@yfrPqd=kEC|Jus(_+yQ9G*CJ$k{?l;=Y}Su9@tbL{tVDO@yPjgtUAJ!cQnvkzagP^&y_+WbB8Dc(Xf0TPSf;cn~B)m8=^na~!xnF=M1?nSh$HqxIC_D~Fcg`YRXI*v}#W-EF^vB^*P8sG+~Zv`X>G%X3%5`9QIEZpdc&uwFP{}ViD6*(d4dv3x_!*C!zz((=!RHP9qCL+TLnrbcATsO|W$2f13y)NsRS3?d;BP2!^5wSv^4b-gCAt2G$C*;6?;pLw6_N1H&Etb2IO7t2Az-wsx?{A-l^Txs59%*V`96o^vjJqo6Mdt9;@#vT+mD%A;KRun-f(%cwQ~?Sp2}(&-)@Z1imjLGKg8I{Saq{$L(?EM^BD`!rq$d)bJ?SZ+q*HlkPolCW#sHL-%p#AyqZ#nwFv105TTyDf%4<fB0fXK_+rpNn++SlHEfCn8UPmUy*f1#F@umTXvXTJuDTLzz>=#OQ$BzAzceNvC#t@P3+QXddf}3dzG(-Lky<c6gS5##}NQA;`&Mllk9;VjLf$+EB;wnvZA#>0e|HRf`4Rn?fAg)(MG#KoR#~^6hAfB+EVZ!G&YRCi4$7;O(==rRk-SZMwX7@@-?msMt76(2^=6P<djjxuyNEO|S&Fw*mw1K~b50^lxZ3hTdRMF+Z$tda_lI`g@4g-lqvgEaJuxwD4=OU^aCtCtP%dtVX{QQ5!FKDA09bOntv)K17;&TNK;4m>>RmZ{`4Ar_6dhYdp0%rckVcoC8V%3>Vy%WoCG1JaswdKOW)rq)u0tX<BXdeV<O%3;y_nzeCd;-%2Q83KpzZHfz$PPqT8Z=Q`6TB;2$dj$-YR$M;PO~dZilK9m2ds*c<6|oc5c$$L&*`5j*;w;>Uo#~Q6e@Cw;N4$<&>9JNR0fGED~EKcE_#wp5CmTcPF7LK-K{$}cP^SJC?KasQ+m1dNhTGy{E=Ze@2xkPqCMzyFcZrO7n-Hu$X{qSW_Uu&-Z#(=q`k4b0mQ{t&3Po4CAmCnYA=c(>em+H{qlcmN31)}-UHdnJigZHU~&A#L*!8njn73SuB5scx|<s^Ld+sJ3O{8I$p=3mU^o6J4*)B+-a@5l9kAVgrK+VW`Qp4eK{D@~jmN|_g)qpi@2WOWvd8{@45c%lDCjQ%8BvqL|D8s~yiu5`yHXW3Lr_hrRo%g@YW~i^k!$)%3WH1-6WS@?F1DUyV?uODWD`X%BgIKge}x}h!FC$fYrPEF1l2Kh+u06=H0LbB^TE4VRmh?=XDVp(JpTVL5=;!e+8|uMJl;Z9DH06aPjc;x>(x94&Y+lkw^{S6X`~DAP<S<|^~RzchKk0|5?*>i(%#m4-QSrZ2}=o>LlIDFR{r_c;}^;#^gI;P0Iw;k@A5uaT4{&MpO=b=+BgEnUGDh|4NEI4f-mL`I3lRN%=-_!95cXg<FiM+ClumMxWyij^;mdkj0S{KlY!c<$XFNfoBRdiN&pK(^XlTDRKhfx1{l3{K~1oPm>wOGLGHZ{Y^p@>NtS&&6Rp<crxudQqN?>R?cot|Pz7XjP7JxuJk;1wJeSPm?LJ-nWC4EJg6(x;6rxnso6IJ2J=L@ejS^%5;#kbQqkM?|K;ulKnm5rRoyZ`>ymF_4Qhzguq_f3OOUX(uo!aS*YTLlSNg#w7&|p%i@ui76RZMcW>2=2HxBgk7J%9-mCTolZJzCV+?hFS!)=5-Gw=mj9<qEpogeVb1)iVs}Y=PJP+EW=fDx1#)g6Z=9k$*3W-d8}QktiBy;-)uZ!gUY|xXQ+~ikdaWH4<Q6Ln-mPJtnuIMp3^6lmwz>uX8aylCPEv#27G#5tzw;!{mHX*9vX3U^P%s0%(cU-;>3O3L_fMo+wC4pj^pN1omJ_l%^C6?aHm8uAv0J<vAwu#}U4i7Gw%BH5*QUn9I{7(!PEVq<oObaWGkBM1R>Xv(`<?#ST-SS+7+}=-Gl*awa&5G*L8%fi<1$n==18rFRJV-Lrp^1ryR?4FEIOBjEUCB(q*e?W*2{3B~mxcp~*DC4L->md<y0MID{2{^R&9X1}36Fx9dJO99-!uVRCL1nOaQ_Vmq6=i+&is7IMg27)wQwVFr~wE5UIlFk9vl$Ls+1jcrTXk{PQF&cN`=>{}ZOhs9QA;nZRv?1j<Z0M!XP@%BkGF1~)p8&?OEOBO;E<p+7{9S;NJe^?xCl0VPne~NF1b&X52fB;r{8`3^HCF2A)NhHK-bsO;+HMX^o5rZ8^d*?F`SHDA`i~!9GCuUxAF%rsN>coe4RigH1wpH)_~dEaX=D5W)qbYhg7(?8^D<Dd>8_k0hKu2^$x|rk-2d!}R+0%__!Ri!nM^uLIQJz@0vDI57#QNoMU^BVN+MSBvn@5CFC<OV8dAUiUJRP4DeM{%;-3h{G5K+1HlwDcZ0v`Cs2mOTO=f$Y$&MGZUQQ_z2lnO34!dmR|Mvv|",488491),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",54093},{"Dynamics",25110},{"Geometry",147067},{"Coachwork",28333},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",98947},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",81349},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7083},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",5808},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"civic_v3",108067302126224},{"e46_v3",102816907554672},{"challenger_v3",93279418033653},{"porsche911_v3",116867508052993},
{"gclass_v3",87275602483415},{"wraith_v3",82511259282977},
{"taxi_t3",76538950066650,88045070792990},{"corolla_t3",109941600903093},{"gourami_t3",129117582132404},{"gclass_t3",134168848665089},
{"sprinter_t3",109330901258353},{"eurovan_t3",108860229433865},{"police_t3",124277218124135,134256585218353},
{"r63_sirocco_v3",85508825399474},{"r63_velaro_v3",94910244188112}, 
{"coupe_v3",100123308534243},{"iron_v3",139216291305706},{"lt80_t3",123862313826403},{"sw80_t3",128949970122245},
{"urban_t3",91546253850578},{"lb85_t3",123214896437880},{"cq89_t3",133945940258285},
{"asti_v3",124347298193386},
{"canyon_v3",104535479637269},
{"phoenix_v3",90107403745878},
{"rod_v3",78806435945428},
{"saba_v3",108127531711031},
{"tozzo_v3",85410445063697},
{"zhiga_v3",112653094217373},
{"carter_t3",126321212374081},
{"chapman_t3",113199589103277},
{"illinois_t3",81176956403446},
{"kiri_t3",72500818533672},
{"lct_t3",70862900575147},
{"murphy_t3",98150288204941},
{"negot_t3",123089142446369},
{"police97_t3",130911246146645},
{"taxi90_t3",97506667955912},
{"travel_t3",129247854113408},
{"trinity_t3",117885070398309},
{"ace_t3",76101347084373},
{"alamo_t3",89842611246571},
{"ambul_t3",101591821196135},
{"kirir_v3",132338584819260},
{"sialia_t3",83074040935416},
{"vantor_v3",74693644860948},
{"kaveria_v3",84464963170458},
{"regent_v3",91009415324376},
{"maywald_v3",71556480647717},{"hai_v3",101401201534196},{"sonder_v3",132362021557102},{"kaban_v3",121476607013857},{"suprema_v3",97164704707932}, 
{"spectra_v3",105046760736781},
{"aervelto_v3",119210341558906},
{"serafina_v3",103954240133269},
{"valor_v3",114719694815900},
{"torvane_v3",118600823452527},
{"taxi_lod",100653356966329},{"gourami_lod",118850934722749},
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={{"cab_maywald",140693763028005},{"cab_hai",107095390712174},{"cab_sonder",77273146623242},{"cab_kaban",80660952078214},{"cab_suprema",102630712020487},{"cab_kanzo",103850460551305},{"cab_braunhof",129308342037862},{"cab_rampart",97940936982834},{"cab_zuffen",75717786333989},{"cab_gelande",93786606153640},{"cab_sovereign",81933101571267},{"cab_miravo",122681223585082},{"cab_ironvale",79036197554146},
{"cab_kaveria",119121786830178},{"cab_vantor",126750034288441},{"cab_aervelto",91034928836118},{"cab_torvane",86340743794456},{"cab_valor",81677122544853},{"cab_serafina",129866782473645},{"cab_spectra",131259769177797},{"cab_regent",129802658257154}}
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
for _,entry in ipairs(CABIN_ASSETS)do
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
end)
local HttpService=game:GetService("HttpService")
local PRICES={kanzo=0,braunhof=45000,rampart=65000,zuffen=140000,loft=25000,studio=0,penthouse=150000,
hudson=280000,park432=350000,chrysler=420000,empire=600000,parktower=900000, 
smg=3500,shotgun=5000,rifle=9000,ak=11000}
local WEAPONS={
pistol={title="Glock 17",damage=30,rate=.15,mag=17,reserve=68,reload=1.6,spread=.011,range=270,speed=1340,zero=90,kick=.018},
makarov={title="ПМ",damage=28,rate=.17,mag=8,reserve=56,reload=1.6,spread=.013,range=230,speed=1130,zero=90,kick=.020,price=1500},
m1911={title="Colt M1911",damage=46,rate=.2,mag=7,reserve=49,reload=1.7,spread=.012,range=260,speed=900,zero=90,kick=.030,price=2500},
snub={title="Colt Python .357",damage=82,rate=.42,mag=6,reserve=24,reload=2.45,spread=.010,range=340,speed=1580,zero=90,kick=.052,price=4200},
taser={title="Taser X26",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,spread=.002,range=38,kick=.01,price=1200},
smg={title="H&K MP5",damage=22,rate=.062,mag=30,reserve=120,reload=2.1,spread=.013,auto=true,range=430,speed=1440,zero=120,kick=.007,price=3500},
thompson={title="Thompson M1A1",damage=27,rate=.07,mag=30,reserve=120,reload=2.6,spread=.016,auto=true,range=380,speed=1010,zero=120,kick=.012,price=6500},
shotgun={title="Remington 870",damage=13,rate=.85,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.055,range=165,speed=1450,kick=.05,price=5000},
saiga={title="Сайга-12",damage=12,rate=.28,mag=5,reserve=40,reload=2.5,pellets=9,spread=.06,range=155,speed=1450,kick=.045,price=8000},
rifle={title="M4A1",damage=33,rate=.066,mag=30,reserve=120,reload=2.3,spread=.0048,auto=true,range=1500,speed=3240,zero=360,kick=.010,price=9000},
ak={title="АК-74",damage=37,rate=.078,mag=30,reserve=120,reload=2.6,spread=.0066,auto=true,range=1400,speed=3240,zero=360,kick=.0135,price=11000},
tigr={title="СВД",damage=78,rate=.42,mag=10,reserve=40,reload=2.8,spread=.0016,range=2600,speed=2990,zero=900,kick=.034,price=15000,hip=.035},
polar={title="AWM",damage=165,rate=1.25,mag=5,reserve=25,reload=2.6,spread=.0008,range=3400,speed=3290,zero=1500,kick=.048,price=17800,hip=.045},
belt={title="ПКМ",damage=44,rate=.076,mag=100,reserve=200,reload=6.9,spread=.0095,auto=true,range=1900,speed=2970,zero=360,kick=.017,price=22000},
grenade={title="Граната Ф-1",damage=125,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=150,kick=.006,price=650,arc=68,radius=15,drop=71},
six={title="Milkor MGL",damage=115,rate=.5,mag=6,reserve=12,reload=5.8,spread=.012,range=700,kick=.044,price=34000,arc=230,radius=13,drop=36,zero=100},
rocket={title="РПГ-7",damage=260,rate=1,mag=1,reserve=3,reload=4.2,spread=.007,range=1700,kick=.075,price=26500,arc=430,radius=20,drop=12,zero=150},
baton={title="Дубинка",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
chainsaw={title="Бензопила",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
}
local ORDER={"pistol","makarov","m1911","snub","taser","smg","thompson","shotgun","saiga","rifle","ak","tigr","polar","belt","grenade","six","rocket","baton","chainsaw"}
local Atelier={}
Atelier.showcaseParking=setmetatable({},{__mode="k"})
Atelier.showcaseIndex=setmetatable({},{__mode="k"})
Atelier.Guns=require(store:WaitForChild("Guns"))
do
local A=Atelier
local Guns=A.Guns
A.styles={}
for slot,items in ipairs({
{{"Штормовка • Арктика",650,0xc0ced9},{"Куртка • Бордо",850,0x842f43},{"Куртка • Хвойная",750,0x26554c},{"Бомбер • Ночь",1150,0x222432}},
{{"Карго • Песок",450,0xaf9268},{"Брюки • Графит",350,0x323640},{"Деним • Индиго",550,0x324666}},
{{"Кепка • Коралл",240,0xe36151},{"Кепка • Молоко",240,0xece7da},{"Кепка • Тень",300,0x191c24}},
{{"Очки • Дым",320,0x272b35},{"Очки • Янтарь",420,0x9b5736}}
})do
for i,r in ipairs(items)do
local id="look_"..slot.."_"..i
PRICES[id]=r[2]
table.insert(A.styles,{id=id,slot="style"..slot,title=r[1],price=r[2],color=r[3],group=({"Куртки","Брюки","Кепки","Очки"})[slot]})
end
end
A.limits={grenade=12,rocket=8,six=24,belt=400}
A.cost={grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3}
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
if type(f)~="table"then f={on=k=="tigr"and{opt="pso"}or{},own=k=="tigr"and{pso=true}or{}}all[k]=f end
if type(f.on)~="table"then f.on={}end if type(f.own)~="table"then f.own={}end
return f
end
function A.tune(pr,k)
local w=table.clone(WEAPONS[k])
if w.melee then return w end
Guns.tune(w,k,Guns.clean(k,A.fitOf(pr,k).on))
w.heat=({ak=.047,belt=.032,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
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
function Economy.get(p)return profile[p]and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount~=amount or pr.auctionTxn and amount<0 then return false end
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
local footRemote=Instance.new("RemoteEvent")footRemote.Name="Foot"footRemote.Parent=store
local armsRemote=Instance.new("RemoteEvent")armsRemote.Name="ArmsNet"armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent")shotEvent.Name="NYD_Shot"shotEvent.Parent=SS
local function toCar(p)
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
p:SetAttribute("OnFoot",false)
local root,h=rootOf(p)
if h then pcall(function()h:UnequipTools()end)end
if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0)end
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
FIRE(footRemote,p,"busted",kind,fine,who)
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
function Atelier.attach(t,b,n,dim,cf,color,shape,mat)
local p=Instance.new("Part")
p.Name=n p.Size=dim p.Color=Color3.fromHex(string.format("%06x",color))p.Material=mat or Enum.Material.Metal
p.Massless=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
p.CFrame=b.CFrame*cf
if shape then p.Shape=shape end
local weld=Instance.new("WeldConstraint")weld.Part0=b weld.Part1=p weld.Parent=p
p.Parent=t return p
end
function Atelier.style(pr,c,p,appearance)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
local function wear(b,x,y,z,w,h,d,col,sh)
if not b then return end
local dim=Vector3.new(w*b.Size.X,h*b.Size.Y,d*b.Size.Z)
Atelier.attach(bag,b,"Atelier",dim,CFrame.new(x*b.Size.X,y*b.Size.Y,z*b.Size.Z),col,sh,Enum.Material.Fabric)
end
for _,r in ipairs(Atelier.styles)do
if pr.owned[r.id]and pr.gear[r.slot]==r.id and not(r.slot=="style1"and Boutique.equipped(pr,"shirt"))and not(r.slot=="style2"and Boutique.equipped(pr,"pants"))then
local col=r.color local head=c:FindFirstChild("Head")
if r.slot=="style1"then
local b=c:FindFirstChild("UpperTorso")or c:FindFirstChild("Torso")
for _,n in ipairs({"UpperTorso","LowerTorso","Torso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","Left Arm","Right Arm"})do
wear(c:FindFirstChild(n),0,0,0,1.06,1.025,1.09,col)
end
wear(b,0,0,-.556,.025,1,.028,0xc2b7a3)
wear(b,.25,.135,-.557,.235,.145,.035,0x171f2e)
wear(b,.25,.16,-.58,.18,.03,.02,0xf5c777)
elseif r.slot=="style2"then
for _,n in ipairs({"LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","Left Leg","Right Leg"})do
wear(c:FindFirstChild(n),0,0,0,1.055,1.015,1.075,col)
end
elseif r.slot=="style3"then
wear(head,0,.41,0,1.04,.68,1.18,col,Enum.PartType.Ball)
wear(head,0,.32,-.48,.89,.075,.68,col)
else
for _,q in ipairs({-1,1})do wear(head,q*.19,.035,-.493,.35,.195,.065,col)end
wear(head,0,.05,-.51,.13,.035,.038,0xab9a73)
end
end
end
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
t:SetAttribute("Long",not({makarov=1,taser=1,pistol=1,m1911=1,snub=1,grenade=1})[k])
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
Boutique.server({store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p)Atelier.style(profile[p],p.Character,p)end})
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
h.Died:Connect(function()if p:GetAttribute("OnFoot")then bust(p,"wasted")end end)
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
Players.PlayerRemoving:Connect(function(p)Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil carAt[p]=nil carBearing[p]=nil carStamp[p]=nil seenAt[p]=nil shotAt[p]=nil bustAt[p]=nil collisionAt[p]=nil earnWindow[p]=nil end)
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
SRV(footRemote):Connect(function(p,op,arg,car0)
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
if not p:GetAttribute("OnFoot")or not root or not car or p:GetAttribute("NoCar")then return end
if(root.Position-car).Magnitude>22 then return end
toCar(p)
elseif op=="seen"then Wanted.seen(p)
elseif op=="repair"and not p:GetAttribute("OnFoot")then p:SetAttribute("CarHealth",100)
elseif op=="hijack"and typeof(arg)=="Vector3"then
if type(car0)=="number"and Atelier.motors and Atelier.motors[car0]and Atelier.motors[car0].auctionOnly then return end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or not root or not((root.Position-arg).Magnitude<=20)then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("Stolen",type(car0)=="number"or nil)
toCar(p)
Wanted.changed(p,.5)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0)else Atelier.hustle.drop(p)end end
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
Atelier.air,Atelier.calm,Atelier.serial,Atelier.shots={},setmetatable({},{__mode="k"}),0,setmetatable({},{__mode="k"})
function Atelier.blow(v,by,kind) 
if(Atelier.calm[v]or 0)>os.clock()or not carAt[v]then return false end
Atelier.calm[v]=os.clock()+16
v:SetAttribute("CarHealth",0)v:SetAttribute("NYDOwnDriving",nil)
FIREALL(armsRemote,"carboom",v.UserId,carAt[v],carBearing[v]or 0)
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
function Atelier.hurtCar(v,amount,by)
if parked(v)or amount<=0 then return end
local left=math.max(0,(v:GetAttribute("CarHealth")or 100)-amount)
if left<=0 then Atelier.blow(v,by)else v:SetAttribute("CarHealth",left)end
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
function Atelier.detonate(f,pos)
if f.done then return end
if f.force then f.done=true Force.detonate(f,pos)return end
f.done=true Atelier.air[f.id]=nil
local p,w=f.p,f.w
if not p.Parent then return end
FIREALL(armsRemote,"blast",p.UserId,pos,w.radius,f.id,f.k)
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
local f={id=Atelier.serial,p=p,k=k,w=w,origin=origin,v=dir*w.arc+Vector3.new(0,k=="grenade"and 20 or w.drop*(w.zero or 0)/w.arc/2,0),params=params,t0=os.clock()}
Atelier.air[f.id]=f
FIREALL(armsRemote,"fly",p.UserId,f.id,k,origin,f.v,w.drop)
Wanted.add(p,1,"rocket")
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
Force.start(store,R,footRemote,bust,Atelier.detonate,require(script.Parent:WaitForChild("Cops")))
Force.downed=function(p,kind)Wanted.add(p,1,kind=="air"and "heli"or "armour")end
do
local ok,err=pcall(function()
Atelier.guards=require(store:WaitForChild("Guards")).start({R=R,store=store,cops=require(script.Parent:WaitForChild("Cops")),players=Players,give=Atelier.pick})
Atelier.convoy=require(store:WaitForChild("Convoy")).server({R=R,store=store,players=Players,Guards=Atelier.guards,teller=require(script.Parent:WaitForChild("Teller")),
wallet=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.heist=require(store:WaitForChild("Heist")).server({R=R,store=store,players=Players,profile=profile,Force=Force,tide=require(script.Parent:WaitForChild("Teller")).door,
json=function(t)return HttpService:JSONEncode(t)end,mark=Atelier.changed,spend=function(p,sum)return Economy.spend(p,sum,"black_market")end,
add=function(p,sum,why)return Economy.add(p,sum,why)end,wanted=function(op,...)local f=Wanted[op]return f and f(...)end})
Atelier.liberty=require(store:WaitForChild("Liberty")).server({R=R,store=store,players=Players,Guards=Atelier.guards})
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
if not((origin-root.Position).Magnitude<=10 and direction.Magnitude>=.5 and direction.Magnitude<2)then return end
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
if m:IsA("Humanoid")and m.Health>0 and m.Parent~=c and not Players:GetPlayerFromCharacter(m.Parent)then
local r=m.Parent:FindFirstChild("HumanoidRootPart")
if r then
local d=r.Position-root.Position
local wall=workspace:Raycast(root.Position,d,ray) 
if d.Magnitude<spec.range and d.Magnitude>.1 and look:Dot(Vector3.new(d.X,0,d.Z).Unit)>.45 and(not wall or wall.Instance:IsDescendantOf(m.Parent))then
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
local eye=root.Position+Vector3.new(0,1.45,0)
local occluded=workspace:Raycast(eye,origin-eye,params)
if occluded then origin=eye end
if spec.arc then Atelier.launch(p,c,k,spec,origin,base,params)return end
if typeof(target)=="Instance"and target:IsA("BasePart")and target.Name=="HumanoidRootPart"and typeof(offset)=="Vector3"and offset.Magnitude<4.5 and target:IsDescendantOf(workspace)then
local m=target.Parent local th=m and m:FindFirstChildOfClass("Humanoid")
local want=target.Position+offset-origin local along=want:Dot(base)
if th and th.Health>0 and not Players:GetPlayerFromCharacter(m)and along>0 and want.Magnitude<=spec.range
and(want-base*along).Magnitude<=1.2+math.min(target.AssemblyLinearVelocity.Magnitude,24)*.3 then base=want.Unit end
end
local bloom=Atelier.shoot.bloom(Atelier.bloom[p],math.max(0,gap+spec.rate),0)Atelier.bloom[p]=Atelier.shoot.bloom(bloom,0,1)
local vel=root.AssemblyLinearVelocity
spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip,spec.sharp,spec.rest,spec.hipk)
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
store=store,foot=footRemote,stars=stars,rootOf=rootOf,toCar=toCar,carAt=carAt,auction=Atelier.auction,players=function()return Players:GetPlayers()end,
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
do
local front=CFrame.new(-10256,0,1126)
local function stage(x,y,z,w,h,d,c,mat,ghost)
return part(front*CFrame.new(x,y,z),Vector3.new(w,h,d),c,mat,{ghost=ghost})
end
local ink=rgb(24,28,40)local gold=rgb(244,194,111)
stage(0,5,.65,19,10,.4,ink,M.Slate)
stage(0,10.6,-1.7,20,.32,5,ink,M.Metal)
sign(stage(0,9,.2,18,2,.4,ink,M.Metal),Enum.NormalId.Front,"O R V E L L E   /   О Д Е Ж Д А",gold)
local kiosk=stage(0,3.8,0,4.6,7.6,.6,rgb(53,61,73),M.Glass)
sign(stage(0,4,-.37,4,1.3,.1,ink,M.Metal),Enum.NormalId.Front,"ПРИМЕРКА",gold)
for _,q in ipairs({-1,1})do
stage(q*5.8,1,-.38,6.1,2,2,rgb(184,173,149),M.Marble)
stage(q*5.8,7.7,-.6,6,.1,.25,gold,M.Metal,true)
for i=-1,1 do
local x=q*5.8+i*1.93
local col=Color3.fromHex(string.format("%06x",Atelier.styles[i+2+(q==1 and 1 or 0)].color))
stage(x,4.85,-.54,1.25,2.1,.69,col,M.Fabric,true)
for _,j in ipairs({-1,1})do
stage(x+j*.78,4.92,-.54,.32,1.8,.51,col,M.Fabric,true)
stage(x+j*.33,3,-.54,.58,1.9,.61,ink,M.Fabric,true)
end
stage(x,6.39,-.54,.87,1,.85,gold,M.SmoothPlastic,true)
end
end
prompt(kiosk,"Купить или переодеться","ORVELLE • Ателье").Triggered:Connect(function(p)
local r,h=rootOf(p)
if r and h and h.Health>0 and p:GetAttribute("OnFoot")and(r.Position-kiosk.Position).Magnitude<=10 then
h:UnequipTools()FIRE(armsRemote,p,"catalog")
end
end)
end
part(doorCF*CFrame.new(0,5.2,0),Vector3.new(7.6,10.4,.6),rgb(28,28,30),M.Metal)
local door=part(doorCF*CFrame.new(0,5,-.35),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
local neon=part(doorCF*CFrame.new(0,12.3,-.7),Vector3.new(14,2,.3),rgb(20,10,10),M.Metal,{ghost=true})
sign(neon,Enum.NormalId.Front,"LIBERTY ARMS",rgb(255,70,60))
local glow=Instance.new("PointLight")glow.Color=rgb(255,150,110)glow.Range=12 glow.Brightness=.8 glow.Enabled=false glow.Parent=neon game:GetService("CollectionService"):AddTag(glow,"NYDNight") 
for _,x in ipairs({-8,8})do
part(doorCF*CFrame.new(x,5,-.4),Vector3.new(5,6,.2),rgb(150,180,200),M.Glass,{alpha=.5,ghost=true})
for k=-2,2 do part(doorCF*CFrame.new(x+k,5,-.6),Vector3.new(.15,6.2,.15),rgb(30,30,32),M.Metal,{ghost=true})end
end
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
local W,D,H=40,26,13
part(at(0,-.5,0),Vector3.new(W,1,D),rgb(120,118,112),M.Concrete)
part(at(0,H+.5,0),Vector3.new(W,1,D),rgb(60,60,62),M.Metal)
part(at(0,H/2,D/2+.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
part(at(0,H/2,-D/2-.5),Vector3.new(W,H,1),rgb(120,64,50),M.Brick)
part(at(-W/2-.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
part(at(W/2+.5,H/2,0),Vector3.new(1,H,D),rgb(110,60,48),M.Brick)
part(at(0,7,-D/2+.2),Vector3.new(W-6,9,.3),rgb(214,196,160),M.Wood) 
for _,x in ipairs({-12,0,12})do
local strip=part(at(x,H-.15,0),Vector3.new(1,.25,D-4),rgb(235,245,255),M.Neon,{ghost=true})
local l=Instance.new("SurfaceLight")l.Face=Enum.NormalId.Bottom l.Range=18 l.Brightness=1.6 l.Color=rgb(235,245,255)l.Parent=strip
end
part(at(0,1.8,-5),Vector3.new(W-8,3.6,3),rgb(36,36,40),M.Metal)
part(at(0,3.75,-5),Vector3.new(W-7.6,.3,3.4),rgb(170,200,220),M.Glass,{alpha=.4})
part(at(14,2.2,4),Vector3.new(6,.3,6),rgb(40,40,44),M.Metal)
task.spawn(function()
local ok,clerk=pcall(function()
local d=Instance.new("HumanoidDescription")
d.HeadColor=rgb(214,170,130)d.TorsoColor=rgb(60,70,50)d.LeftArmColor=rgb(60,70,50)d.RightArmColor=rgb(60,70,50)
d.LeftLegColor=rgb(40,40,44)d.RightLegColor=rgb(40,40,44)
return Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15)
end)
if ok and clerk then
clerk.Name="Продавец"
clerk:PivotTo(at(0,3.1,-9)*CFrame.Angles(0,math.pi,0))
local h=clerk:FindFirstChildOfClass("Humanoid")
h.DisplayName="Продавец"h.MaxHealth=math.huge h.Health=math.huge
clerk.HumanoidRootPart.Anchored=true
clerk.Parent=model
end
end)
local rows={{"pistol","m1911","makarov","snub","taser","grenade","baton","chainsaw"},{"smg","thompson","shotgun","saiga","rifle","ak","tigr"},{"polar","belt","rocket","six"}}
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
for r,list in ipairs(rows)do
for i,kind in ipairs(list)do
local show=gun(kind)
local m=Instance.new("Model")m.Name="Rack_"..kind
for _,p in ipairs(show:GetChildren())do
if p:IsA("BasePart")then p.Anchored=true p.CanCollide=false p.Parent=m end
end
m.PrimaryPart=m:FindFirstChild("Handle")
m.Parent=model
local x=(i-(#list+1)/2)*(r==1 and 3.65 or r==3 and 6.3 or 4.7)
if m.PrimaryPart then m:PivotTo(at(x,r==1 and 10.85 or r==3 and 5.26 or 8.25,-D/2+.9)*CFrame.Angles(0,math.pi/2,0))end
show:Destroy()
end
end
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
local terminal=part(at(0,4.6,-4.2),Vector3.new(2.4,1.4,.25),rgb(20,22,26),M.Metal)
local screen=Instance.new("SurfaceGui")screen.Face=Enum.NormalId.Front screen.LightInfluence=0 screen.Brightness=1.6
local st=Instance.new("TextLabel")st.Size=UDim2.fromScale(1,1)st.BackgroundColor3=rgb(30,60,40)st.TextScaled=true st.Font=Enum.Font.GothamBold
st.TextColor3=rgb(160,255,180)st.Text="КАТАЛОГ\nОРУЖИЯ"st.Parent=screen screen.Parent=terminal
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=part(at(0,5,D/2-.15),Vector3.new(6,10,.3),rgb(60,62,66),M.DiamondPlate)
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("InStore",true)
move(p,at(0,3.5,D/2-4)*CFrame.Angles(0,0,0))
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
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,44,1159.8)).Magnitude<=13 then return "arms",h end
if(r.Position-Vector3.new(-10256,4,1126)).Magnitude<=11 then return "look",h end
end
local function pack(pr,k,w,full)
local r=A.rounds(pr,k,w)
local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
return n,n*w.cost
end
local function owns(pr,k)return k=="pistol"or pr.owned[k]==true end
function _G.NYDCatalog(p)
local pr=profile[p]local mode=location(p)
if not mode or not pr then return end
local out={mode=mode,cash=pr.cash,items={},temporary=pr.readOnly,armor=p:GetAttribute("Armor")or 0}
if mode=="look"then
for _,s in ipairs(A.styles)do
local item=table.clone(s)
item.owned=pr.owned[s.id]==true item.active=pr.gear[s.slot]==s.id
table.insert(out.items,item)
end
return out
end
for _,a in ipairs(aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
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
if mode=="look"then
for _,s in ipairs(A.styles)do
if s.id==id then
if not buy(p,pr,id)then return "cash"end
if pr.gear[s.slot]==id then pr.gear[s.slot]=nil else pr.gear[s.slot]=id end
A.changed(p,pr)A.style(pr,p.Character,p)return true
end
end
return "error"
end
for _,a in ipairs(aid)do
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
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)then
local w=A.tune(pr,k)local n,cost=pack(pr,k,w,op=="fill")
if n<1 then return "full"end
if not Economy.spend(p,cost,id)then return "cash"end
local r=A.rounds(pr,k,w)r.stock+=n
local t=toolFor(p,k)if t then A.sync(t,r)end
return true
end
local kind,slot,part=id:match("^fit_(%w+)_(%w+)_(%w+)$")
if kind then 
if not WEAPONS[kind]or WEAPONS[kind].melee then return "error"end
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
elseif WEAPONS[id]then
if not owns(pr,id)and not buy(p,pr,id)then return "cash"end
giveWeapon(p,id)return true
end
return "error"
end
end
require(store:WaitForChild("Airport")).server(R)
Atelier.copter=require(store:WaitForChild("Copter")).server({R=R,store=store,profile=profile,dirty=dirty,Economy=Economy,saveWallet=saveWallet,rootOf=rootOf,stars=stars,bust=bust,
down=function(p,id)if Atelier.estate then Atelier.estate.fromRoof(p,id)end end})

HOOK({copter=Atelier.copter,liberty=Atelier.liberty,convoy=Atelier.convoy,heist=Atelier.heist,guards=Atelier.guards,pick=Atelier.pick,force=Force,giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS,loadWallet=loadWallet,saveWallet=saveWallet,dirty=dirty,job=game.JobId,career=Atelier.career,auction=Atelier.auction,economy=Economy,boutique=Boutique,estate=Atelier.estate})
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
for _,s in ipairs(R.boutiques)do room(s.frame,-23.4,23.4,-14,34.4,12.4)end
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
if R.byLot[i]and i~=R.bank.lot then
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
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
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
rig=Cars.build(G,spec,palette[paint],Shell,module("CoachMesh"),garage)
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
r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(300,19)r.BackgroundColor3=Color3.fromRGB(16,20,27)r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
local bar=Instance.new("Frame")bar.Name="Bar"bar.Size=UDim2.fromOffset(3,19)bar.BorderSizePixel=0 bar.Parent=r
local a=Instance.new("TextLabel")
a.Name="Part"a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0)a.Size=UDim2.fromOffset(172,19)a.TextTruncate=Enum.TextTruncate.AtEnd
a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245)a.Parent=r
local b=Instance.new("TextLabel")
b.Name="State"b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(182,0)b.Size=UDim2.fromOffset(112,19)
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
canCabin=rig.sourcePanel~=nil or spec.sourceCabin==true or rig.cabin~=nil and not rig.cabin.d.guest,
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
elseif key=="hop"then if G.works then G.works.cycle(spec,v.speed)end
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
pos=R.space.clip(cf*V(0,3.8,0),pos)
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
versionTag.Text="NYD R79"versionTag.Parent=hud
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
if street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit")end
end
exitButton.Activated:Connect(footAction)
input.InputBegan:Connect(function(io,processed)
if processed or not ready or street.menu or player:GetAttribute("InStore")or player:GetAttribute("InApartment")then return end
if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction()end
end)
if footRemote then
footRemote.OnClientEvent:Connect(function(op,kind,fine,turn)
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
if G.estate then G.estate.veil(true,kind=="blown"and G.blownText(turn)or(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0))task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(kind=="blown"and G.blownText(turn)or(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0),4,now)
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
local chase=module("Chase").client({G=G,R=R,D=D,Motors=Motors,flow=flow,street=street,player=player,ui=ui,scene=scene,ny=ny,vehicles=vehicles,sound=sound,foot=footRemote,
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
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
flow.onHijack=function(a,obj)
if not street.on then return end
local _,hrp=character()
if street.menu or not hrp or(hrp.Position-Vector3.new(a.x,a.y,a.z)).Magnitude>16 then return end
local kind=obj:GetAttribute("Kit")or ""
local pick=hijackMap[kind]or hijackMap[kind:gsub("_lod$","")]or((a.id or 1)%4+1)
local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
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
flow:take(a)
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick)
ui:message("УГНАНО  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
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
if shopRemote then Guns.bench({G=G,player=player,run=run,input=input,street=street,shop=shopRemote,Shoot=module("Arms"),camera=function()return camera end,view=function()return camera.ViewportSize end,chime=function()if not mix.muted then mix:chime()end end})end 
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
local style=data.mode=="look"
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
label(frame,18,8,w-200,32,style and "ORVELLE   /   СТИЛЬ"or "LIBERTY   /   АРСЕНАЛ",mint,18)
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
if style then stats=item.group.."   /   Сохраняется в гардеробе"end
label(frame,dx,dy+27,dw,24,stats,stone,14)
local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000)or ""
if item.clip then
a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
end
label(frame,dx,dy+50,dw,21,a,mint,13)
local entries=item.mods or{}
if style or not item.owned then entries={item}end
local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
if#entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14)end
for j,b in ipairs(entries)do
local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel)row.Text=""
local cost,col=price(b)
if style and b.owned and not b.active then cost="Надеть"end
local title=b==item and(style and "Примерочная"or "Купить")or b.title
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
label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены"or notice or(style and "Выберите вещь, затем купите или снимите её"or "Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
end
function G.openCatalog()
street.hidePicker()
if screen then close()return end
if busy then return end
busy=true
local ok,data=pcall(function()return shopRemote:InvokeServer("catalog")end)
busy=false
if not ok or not data or not street.on then return end
if data.mode=="arms"and G.bench then G.bench.open(data)return end
if data.mode=="look"and player:GetAttribute("InStore")then return end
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
if not r or not street.on or(data.mode=="arms"and not player:GetAttribute("InStore"))or
(data.mode=="look"and(r.Position-Vector3.new(-10256,4,1126)).Magnitude>11)then close()break end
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
exitButton.Visible=outside and(hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16
for _,a in ipairs(flow.cars)do
if a.obj and not(a.hidden and flow.time<a.hidden)and(a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y)end
end
for _,cop in ipairs(street.cops)do
if not cop.dead and(cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y)end
end
end
end
exitButton.Text=onFoot and(touch and "В МАШИНУ"or "В МАШИНУ   H")or(touch and "ВЫЙТИ"or "ВЫЙТИ   H")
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
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+2750 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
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
if G.shine and rig and rig.skin then G.shine.tick(math.min(delta,.06),rig.bodyCF,rig.skin.meta and rig.skin.meta.dims,flow.cars,true)end
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
pcall(mix.tick,mix,spec,v,delta,cameraMode==3,true)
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
ui:hopButton(G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0)
if damageUi then damageUi(v,rig.skin,now)end
end
effects:tick(dt)
local interior=v.edge and v.edge.tunnel
adaptation=adaptation+((interior and 1 or 0)-adaptation)*(1-math.exp(-dt*5.2))
light.adapt(adaptation)
rig.ride=v.suspension
rig.fast=v.serial==0 and abs(v.speed)>14 and not garage and not v.tumble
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
if v.tumble then rig.shadow:PivotTo(roadFrame)end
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
do local ok,res=pcall(function()return module("Showroom").client({G=G,R=R,Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,net=function()return G.estateNet end})end)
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
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end return{g.Rotation,k}end
local function node(c,dy)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0)end end if#ch_>0 then n.h=ch_ end return n end
local function shot(name,only_)for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and(not only_ or g.Name=="NYDPhone")then local l={}for _,q in ipairs(g:GetChildren())do if q:IsA("GuiObject")and q.Visible then l[#l+1]=node(q)end end if#l>0 then local js=HS:JSONEncode({o=g.DisplayOrder,l=l,i=g.IgnoreGuiInset and 0 or 58})pics[#pics+1]="LOG GUI|"..name.."|"..g.Name.."|"..js end end end report("picture",name)task.wait(.1)end
return shot,pics end
guard("home",function()
VIEW=Vector2.new(844,390)wait_(2)
local t0=os.clock()while not workspace:FindFirstChild("NYDHall_house")and os.clock()-t0<40 do wait_(.5)end
report("city built in",string.format("%.1f",os.clock()-t0))status("arrival")
local rs=RaycastParams.new()rs.FilterDescendantsInstances={player.Character}
for _,f in ipairs(R.flats)do
local m=workspace:FindFirstChild("NYDApartment_"..f.id)
report("flat",f.id,m and#m:GetDescendants()or "NONE")
end
local p=player.Character.HumanoidRootPart.Position
local hit=workspace:Raycast(p,Vector3.new(0,-12,0),rs)report("floor under the player",hit and hit.Instance.Name,hit and hit.Distance)
local go=press("паркинг")or press("Паркинг")report("lift",go~=nil)if go then go()end wait_(2)status("car park")report("cars",shown_())
H.profile[me].owned.gelande=true H.profile[me].owned.spectra=true player:SetAttribute("Owned",'["kanzo","gelande","spectra"]')wait_(2)report("three cars",shown_())
G.estateNet:FireServer("tune","spectra")wait_(1.5)status("studio")command("paint12")frames(3)command("rims")frames(3)command("paint10")frames(3)
command("park")wait_(1.5)status("back in the car park")report("paints",player:GetAttribute("Paints"))
G.estateNet:FireServer("drive","spectra")wait_(1.5)status("drive out")report("hit",v.serial,"speed",math.floor(v.speed),"paint",paint)
down[Enum.KeyCode.W]=true frames(120)down[Enum.KeyCode.W]=nil status("after 4 s of gas")report("crash serial",v.serial)
command("garage")frames(5)report("nav",G.life and G.life.nav and G.life.nav.name)command("garage")wait_(1.5)status("home at once")
G.estateNet:FireServer("drive","kanzo")wait_(1.5)local g=G.estate.homeGate()place({x=g.p.X,y=0,z=g.p.Z,yaw=g.yaw})v.speed=0 wait_(1)
local text,fn=G.estate.offer(v.x,v.z)report("gate offer",text,fn~=nil,"action",G.life.action~=nil)if G.life.action then G.life.action()end wait_(1.5)status("driven in")
local up=press("квартир")or press("Квартир")report("lift up",up~=nil)if up then up()end wait_(1)status("flat")
local out=press("Выйти",nil,60)or press("улиц",nil,60)report("door",out~=nil)if out then out()end wait_(1)status("street")
H.profile[me].cash=9e7 for i,m in ipairs(Motors)do if not m.street then H.profile[me].owned[m.id]=true end end
player:SetAttribute("Owned","["..(function()local t={}for i,m in ipairs(Motors)do if not m.street then t[#t+1]='"'..m.id..'"'end end return table.concat(t,",")end)().."]")
for _,f in ipairs(R.flats)do if f.price>0 and not f.house then
near(f.door.Position)wait_(.3)
local q,d=press("Купить",f.title)if q then q()wait_(.3)q()wait_(.3)end
local e=press("Войти",f.title)if e then e()end wait_(1.6)
local p=player.Character.HumanoidRootPart.Position local hit=workspace:Raycast(p,Vector3.new(0,-12,0),rs)
report(f.id,"bought",H.profile[me].owned[f.id],"home",player:GetAttribute("Home"),"room",player:GetAttribute("InApartment"),"floor",hit and string.format("%.1f",hit.Distance),"cars",shown_())
local dn=press("паркинг",nil,200)or press("Паркинг",nil,200)if dn then dn()end wait_(2)
report("   park",player:GetAttribute("InParking"),"cars",(shown_()))G.estateNet:FireServer("drive","regent")wait_(1.2)status("   out")local s0=v.serial local x0,z0=v.x,v.z flow.enabled=false down[Enum.KeyCode.W]=true frames(110)down[Enum.KeyCode.W]=nil flow.enabled=true report("   crash",v.serial-s0,"speed",math.floor(v.speed),"driven",math.floor(math.sqrt((v.x-x0)^2+(v.z-z0)^2)),"last wall hit",v.hit and v.hit.kind)v.speed=0 wait_(.3)footAction()wait_(1)
end end
for _,vv in ipairs({{0,1500},{-1000,300},{1200,3500}})do player:SetAttribute("OnFoot",false)wait_(.5)place({x=R.origin+vv[1],y=0,z=vv[2],yaw=0})wait_(1.5)local on,off,parts=0,0,0 for _,f in ipairs(R.flats)do for _,k in ipairs({"NYDApartment_","NYDParking_"})do local m=workspace:FindFirstChild(k..f.id)if m then on+=1 parts+=#m:GetDescendants()else off+=1 end end end report("drawn at",vv[1],vv[2],"on",on,"off",off,"objects",parts)end
status("end")
end)
guard("save",function()
local d=dataStore("NYD_Wallet_1")local k="u"..me.UserId
wait_(1)report("save on arrival",d["GetAsync"](d,k)~=nil and(d:GetAsync(k).fresh and "new player"or "written"),"lock",d:GetAsync(k).lock~=nil)
local pr=H.profile[me]pr.cash=777777 pr.owned.braunhof=true H.dirty[me]=true H.saveWallet(me)
report("saved cash",d:GetAsync(k).cash,"locked",d:GetAsync(k).lock~=nil)
local other={cash=5000,owned={"kanzo"},life={},lock={id="another",t=os.time()}}d:SetAsync(k,other)
H.dirty[me]=true pr.cash=999 H.saveWallet(me)report("no writing over another server's save",d:GetAsync(k).cash==5000,"wallet is temporary",me:GetAttribute("WalletTemporary"))
local done=false H.profile[me]=nil task.spawn(function()H.loadWallet(me)done=true end)
task.wait(2)report("waits while the other server holds it",not done)
d:SetAsync(k,{cash=6400,owned={"kanzo","miravo"},life={home="studio"}})local t=os.clock()while not done and os.clock()-t<20 do task.wait(.2)end
report("then loads its last word",done,H.profile[me]and H.profile[me].cash,H.profile[me]and H.profile[me].owned.miravo,"temporary",me:GetAttribute("WalletTemporary"))
H.saveWallet(me,true)report("lock given back on leaving",d:GetAsync(k).lock==nil,"cash",d:GetAsync(k).cash)
d:SetAsync(k,{cash=6400,owned={},lock={id="dead",t=os.time()-400}})done=false H.profile[me]=nil t=os.clock()H.loadWallet(me)report("a crashed server's lock is ignored after",string.format("%.1f s",os.clock()-t))
d:SetAsync(k,{cash=1000,owned={"kanzo","ak","prism","tube","mod_ak_scope","mod_saiga_heavy"},gear={akoptic="mod_ak_scope"},life={guns={ak={on={muz="pbs",opt="nonsense"},own={pbs=true}}}}})H.profile[me]=nil H.loadWallet(me)do local q=H.profile[me]report("old weapons and parts paid back: cash",q.cash,"expected",1000+3200+12500+800+2400,"ak kept",q.owned.ak,"prism",q.owned.prism,"part kept",q.life.guns.ak.own.pbs)H.dirty[me]=true H.saveWallet(me)H.profile[me]=nil H.loadWallet(me)report("second visit: cash",H.profile[me].cash)end
d:SetAsync(k,"rubbish")H.profile[me]=nil H.loadWallet(me)report("a broken save is not written over",d:GetAsync(k)=="rubbish","temporary",me:GetAttribute("WalletTemporary"))H.dirty[me]=true H.saveWallet(me,true)report("still",d:GetAsync(k)=="rubbish")
end)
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
guard("entrances",function()
local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_house")and G.estate)and os.clock()-t0<60 do wait_(.5)end wait_(1)
player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("OnFoot",true)G.limbo=false
local function hits(cf,size,own)
local L={}local reach=size.Magnitude/2
for _,p in ipairs(workspace:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.95 and not p:IsDescendantOf(own or player.Character)and not p:IsDescendantOf(player.Character)and not p:IsA("Terrain")and p.CastShadow~=nil then
local r=cf:ToObjectSpace(p.CFrame)if r.Position.Magnitude<reach+p.Size.Magnitude/2 then
local h=p.Size/2 local x=math.abs(r.RightVector.X)*h.X+math.abs(r.UpVector.X)*h.Y+math.abs(r.LookVector.X)*h.Z local y=math.abs(r.RightVector.Y)*h.X+math.abs(r.UpVector.Y)*h.Y+math.abs(r.LookVector.Y)*h.Z local z=math.abs(r.RightVector.Z)*h.X+math.abs(r.UpVector.Z)*h.Y+math.abs(r.LookVector.Z)*h.Z
if math.abs(r.X)<size.X/2+x and math.abs(r.Y)<size.Y/2+y and math.abs(r.Z)<size.Z/2+z then
local pr=p.Parent L[#L+1]={string.format("%s/%s %s %.1fx%.1fx%.1f front %.1f x %.0f..%.0f y %.0f..%.0f %s",pr and pr.Name or "?",p.Name,p.Material.Name,p.Size.X,p.Size.Y,p.Size.Z,-(r.Z-z-size.Z/2),r.X-x,r.X+x,r.Y-y+size.Y/2,r.Y+y+size.Y/2,p.CanCollide and "SOLID"or ""),r.Z-z}
end end end end
table.sort(L,function(a,b)return a[2]<b[2]end)return L
end
for _,f in ipairs(R.flats)do
near((f.door*CFrame.new(0,0,-14)).Position)for _=1,30 do frames(3)task.wait(.08)end
local own=workspace:FindFirstChild("NYDPortal_"..f.id)
for _,w in ipairs({{"door",f.door,14},{"gate",module("Estate").gate(f),15}})do
local L=hits(w[2]*CFrame.new(0,6.5,-5.4),Vector3.new(w[3],11.5,9),own)
local far={}for z=10,40,3 do local at=(w[2]*CFrame.new(0,8,-z)).Position for _,p in ipairs(workspace:GetDescendants())do if p:IsA("BasePart")and p.Transparency<.95 and p.Size.Y>16 and p.Size.Magnitude>40 then local o=p.CFrame:PointToObjectSpace(at)if math.abs(o.X)<p.Size.X/2 and math.abs(o.Y)<p.Size.Y/2 and math.abs(o.Z)<p.Size.Z/2 then far[#far+1]=z break end end end end report("WAY",f.id,w[1],#far==0 and "open for 40 studs"or "BLOCKED at "..far[1])
report("ENTRANCE",f.id,w[1],"foreign parts",#L)for i=1,math.min(#L,9)do report("   ",L[i][1])end
end
end
for _,f in ipairs(R.flats)do local p=(f.door*CFrame.new(0,0,-14)).Position local e,d=R.near(p.X,p.Z)report("kerb",f.id,"14 studs out: distance to the road axis",d and math.floor(d),"half width",e and math.floor(e.w or 0),"kerb",e and e.curb)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character}for _,y in ipairs({1.5,3,5})do local h=workspace:Raycast((f.door*CFrame.new(1.5,y,-14)).Position,f.door.LookVector*-14,rp)report("   to the leaf at",y,h and string.format("%.1f",h.Distance),h and h.Instance:GetFullName())end end
end)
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
