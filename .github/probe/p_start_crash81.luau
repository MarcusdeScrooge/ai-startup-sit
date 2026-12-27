local PART={start=true,crash81=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpicoC0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3a}90Gdvj4edaOlZgrgcieC2tqJ2bAS#;G{#bXW{kof<j)929mWtwt-^FHXO0KOcsza;>+m)fCw7bM?k;V~m9I=-9^i`ysdo_n0<Z$60umjCXPfyP#pCbWZ(PEyl~#nCtRj2~3>0s=$tpO+#?D8jB*%4_$zdcK6hOGIeNa_)@uhUWwzN)l!n2X7V3q;}w9m?v!&30lr~WxVGe`;7Cf9}MB<aHCkw_quX3)T4f;c!#0HB!fY3FBU1nww1ECAx6K?K<hCa|}Ljs{y#k~AAUKpd>s3S0mMFn|Uc5Xtyr+&SIHqm8Au4;Vlmpl#r&e&&>{lSwK$ubf15B__9(k|Vhbo1Mv-+~wGXIF>|5Clf2RmNQG(Bgt~z);eX0PTD73_XC6k;>gxLT^-STGX%r~2Af)&E3PmQ>*?ZJ^R5jDhYAlU7`_+ZTeY1K?Wx{~1`;6T%YhMHuMP<iI8?BXMkC{|6(4u+{Qv*gy|LwVFy3*F<*(BKsd|!N1f=m00RaSt3=t$;j%=kUTbc1b*-TK;IIh&#0F7Ad3~mF4=!j_251D~xa3dgacz|H=5IH1*WC#Td5D18aDQhiJc!&Vf(2$^J=~@X(TH-(k$OPZIdV@P<hX@!zA|!0BH|!~jtO77VC|C*a$*1d(aRY>h3Jn?=++Jz&y`^k11|TXx=5>s#o~8sykakoh96|XyAY70T!S}6vL|?f9$3)}*-^vA1^BNF35#qh)#52ZEk*1Srs5b);wgLw{G#*IXaexgnsWjL(SD^6_O?O6s0T~DPB0xf+5n;0jCJ^qZppk(HP-tYJV@5gx<U#fS7)~wgWrz?Z1*TRy$c{4`HSfFijb!+^Y&i6G^0}j;9lbNQ_FBlErwkAXsakxsUmHO}M8t-`g2S_Vb*_=VaHMp2Bs#h^Fi^}t4!%Jx-HJ6;0yDOg-d9(A^_Kj?iXDqER-m3PR5^zxvv>aAS&g28H*zz@V_tcxRlwK-6?EVM4S0YAFz`U35fMRx1Q6=IHv=D_fCVHVL4pQ`hY65tHI4?Y6#xwZIN$;jU_b>(L)uhTy7oreVtn;fZ?1St`Ch5!o%3|7#Z|fiF=LNxJu!?-yf&lGG<w~v!vUi@^`6vZ%IvaUD)p}NN_b){W$GDAywS%f%1Y*b#&UD6xkDj&6FOd3TL@xHO`gePig`e3>L{aHDx9j(GB7S0%<Fq*lUVu}nT2`0dIe)W&{AnBj-D-y8&9=TX(Ng&eQ94pi(B;K445UnZ2+{YVtI91`Rl1er*j{f<7$4$Ezypq-0Pl|pb;%|)DOQLVuT+^fnfF^8znUx5qppYdU0c?MMC?cq!tAs%lnPbjAGuPM44F#<9K0&{~wfz8BR5!4yQ{Wl;R|Elco<isgi~4BbhjN#cxpSSqj;R#_7o{x`p<O5rc()_5;G4saIt#bSKOf^Wv8ZE1{+;UU7{!y;yID8OCGfg1>ADXNPvW^uDO63M+Y~omcXPxX#<7T(9k5c)x{Pd}7TPsc?E#c*UamW#J<QLWcvyh0oZ+i(`IvMsfsSuJ81V<J1{P_?~P)3^#q%^Nnbh=*$mF{LZyDZXIh{I_FdJ>D<|&;L&FO*J_9IrpNyXp-pX9pZ|H;K!-bw8B@78wJ}P#Qkf@Q7KU#5(x<11KBPmRJ}nuy&3#zaV=Zx<*>SY%JC2MTNB#pL7(tzN3vryoo8{zp`$gqaJv*sgQM!Pt*7iGF1v?I><1A!^@N)6(P`>rNll+5|%ueE*#(2f^+oT$v5Tb$RGArIi1*^8&ZKHJ4C@$G7n2w{mEp}Uk9jjwOPFbd=lm)Xa%W|Jy$<3P@?Yd|$N{ilkqOxOk9OpO=waY2mCZlixX4U0UZTu4;5h&0Lmepx0rG)AH3@-sMZrrT$IEA8YXc6IjEbC2*fvWCFjsiZ*dO)frc5-v$TPHWPqnOD#=4HSTiQEYd^DveKVla;35zNH%*QTN(J4|{;S?~Qm^68pxJ_(g+JgYTB78DD}E#28d#>in1TN|SY){sa3c$_f4NcjgPN?Y~K*y1cBOk>1!l982gV_2hW<%4#5F?u;aHQm27lQiu|i>Wx(sYNea4M%o9EM?`6P)umrf(OOV=gB)}7~W0alX{{!!h9_-qSZp5&Pk@#Fmp1YMERs7{YKZ5)?SP?LR<SV+lcy$QnfTb(Dx&wt#Nbl5O2p)!Y3#C{{9&6H~CJNCYq=v>sL=U()7g)N*8)^vRP*1197E~*kM26jnH=#DcU!nXWK#S@NFJo<_Q2+0=)VWwN!=;2wI{K4hK_8gMUku$~KW#=$)p{MTto>rqs6cxprh^lnM2OGh0f^3EhIjXE-3HcygR=DNIBoe|1Cly+-2F8DRzjJl&MtQ@}xJk-?e}cAbRK^3CEooIfsMy}z$m8WOz}7L+u1IC;L7`i_*pkTPGRZI?>M#X`b*?mNz(uNK5u4(GOY4`z!JdFj=7_uPi@CiQUm`81a(rI1xLu$#~1v96h3Iv<>ulqk{ZC!}neEvm0D-h$#xE;gFGZI}g95n1e-piGLSJS)o=+w7Kd&nOyE{t1m7y_M>Ojykc0s%_}cno5%D@Ra9EI8+RSNPf&Ea=E1m-y$-y#gkot!>zp&^(;9c(4f;D8hgF>S~_^8YGdb0kHch+n!@?qjh!w^7S1=pNmF?x`W+bKzEomK>Zs|g)o2|qV(D5kP3M-n7bDn$?TPBB>!agj&SFuA$ZmPBjp&^*dL){oyb)&na=lsVYb~Ch(vyz<FTbb^^``dyL+M`ol(d+>D5c4qOqNP6SpI7IktZiG2d@^_8ZzMH6QBIQwwF%YN~*P`T7pxA>69sjfu|ayOCd-yq5;qOoe~Ku*aO6fQ0j<qOkh@PU??WfgR3Ob%%5Vxghp2?Vd=&iG@zJxg<;p6*M-obbCryR{=}cSzK{AYXkGsL%VztHx-57>t9p)GmtU4^{DL>z*srEV@r&$nREKWq#b<v3-{g5b`vnvK7zPluOerfZeeIzj!w-L+$Kl}rg1Iv8QkxPI*;_vH)@Rleu@+2N->8s#sySA^Au|(9Q?`#shKGct4l2)6VO9Lu<>Ni&w$gu4uv$t@_wg_Yde^f3z#32crvPIOpMb&uEGkXQu!D#4EEw;=!ENoh%VuSCe}VYsh6hqBVWz$>m#oX8m@fq5jSyOizU-ndmuqSe)UNF<3qDBl4Hyr3o_~#BaSq2jI;pCvf;wXwZv-!1T)e8{R)cJ4Xm}tu;dGP9P3F6I6IlVhB5Kjnw7J=AHkwzPw>B9|6D^IbRGL_68Xzk#C<L-ELTTSuSk+tiLYK<@kBj6kljCI9RS;=K&PE%)YnT)=8yxa1*GRYqLJ%H67pPL(wmrAY<mIH~t_QrPCLfv1?PkU~37;U77=D6_dxQGN#x-`vicvLMY*q|{6`S!{Y+CH==Iyp^+qP8>J194WJrWbcyj)jBt-7|0Eo!&(%ehz8wz*fn`BNAMJB#Ej540@Hx~68SB-E<dZRAx&E^;b}!yJP;Y+BjES2bO`TJ;;}Hkf60ud8M?Im@an*DSv(*CduDsidTG&Oer<vR(!=iI?nr0_RUI*BaMC5W<5SFFbhfZv@uVa`HT)ScQ3o&Cj^&C%wuPKZFN<;Q^)^zlFy`Zn|#6iQ0r*MnPTnfVv3n%nqeQ@r#wVtNC!|#y1>J<(h((#&3K9fD&VhtmHrTW@)~!sEv1`5$^r&l%;%^);eKoCARif`dms`ZJaxb(4{HLO!94<k`&>D0hj@(^fZh`vnGH7!$1HiA`?$VBB4AElQ5GX<bz8U$`J*m&@@Ryk{M+f7yu9u00BTi001Kdz9>iRf*+cb%S5G;@aGv_fdKP%DB_7R6E&DC=;YX>;@pe8bovzMcwG{LQ|~go|LM*Gl;2AP^7F=REi3a<zysLN;e&YRjOvP6b$Xq(NH}l<uk{(H=3@3TOm75KJ;oUV*Y}jwse$r{s(A=$bELjn18kf_Z)y@#H6=qB?d<1;Mp8#P=D<?vh`Q%t>mIAMyPhYa@S@2mdkO=2b)0N68lyn8wgOqGeu-e)BYYO3y}pfg$y~kOCDX2V)641z9TWoZ>@8#>yC{dSdPvkceMjlAYK1K)q_SP}I%R5W11!!&DJ8Oo?QQi&b{%x9MkLc@8K7WP^VA{`ElS{$Q%u^tsrv8Vs8R=nKpJJp%}|~evkqKnt%|26Wj{80JI8gbd@Xn<r%QVAKjI9w{at24&1{A@SV$ihK|VainAw1gVAvYP3%Jv10FrmNJI>YkUy6k##vm<(V+d-)u_Z9nc8qC>HbmTzWdNLxm;MgSYM*6I5)itP@R?DuRtzxR`^B}O5{Lmnr##|-Nz>1S5^<3#eCKWd-R-J6Y8t7}+?>6Jw;yu+!bIbndzxg*v3@#m5-98;PY!yTP>&FvjKdsV1|bo;WJ5`#&>6g3VoB5CUxWtNF?u)p8&3GE;Rz_}*ck=K9f2w@=5_hBkdLG4yuL$eAe^%YuI;i4E9aMdD;{_!3yem)z|+UH_(dgfp)<yAgq=kP-k{S)W+=-RTVld3MJWg*rTqMROyR9@OF}2DF148r<$#9SjdOw$k<Y(gxUw>p!Z6GJJrWsf7S>r=@kRsWoRHuGPNmH$!$DeTvs*|(zM|_p`@5Cci-Su5vbHQKoXqYn;IYp?D8q%vwfJX+j<g70L+~=x)j(}RD?0PXxGQUmiJ(|Gd`g{mMbeCBnQ>b(au1XI`NRJTZRI0}kSS{7_4J|DhDo`@mgwJ*A8RbB=f02wJ`8}TfFi9aw5Zl7Y-$wbJA3nhMm`VaQRv!R!6OT3qRZEy<3CYFYe_qHDrEKa%HHY=y(yIVx>Sqf%Yn+t+K`*z)x^_O2;4%9ASbsT!zT6jf>`t3hu!yx)?4?$m}m6Pu-UP2PMG$@>bPI~wlF8E5%n|f38E6=HgY%eSuMi8oUr?n)S65q-^-us?>PaT_tjdOJA%0@M6;9CMp8ma2o+%#2006kws^wU<b|3fh$n#qxyXp^jd-syK2wlvmmJ?{+#HOarTBgtSsf$sZf?a5%z12rr~q*Yilc)hm&xqVj>qD3R~27T>cvK!UU8|9BpF76Fr~e=>LWp7YctbVX7JFgbl)@3OeK@Q_k%~^U-<=MwbfvDx07hAeb;thsl0LOQZB34ghucj%)rQ=NEf71n+Y4VRT8y$qNU&vIu1+!x19yx+P(qY>k^1(dl;A6o;3`ry&xN@9yW#NmZdA&yTBHR*WhU*jn6)%pijv9G1>45BHZ=L{vbLw&7~YroKMmKjbaszf451X@&!C{L^|H_4598>Q4Q6|rtFmN1ZjQPTo@C-=-$jYNMW)RRA4IMV9z_~ZE=#kg}R#iFii+OI1u*$tV^z=r?h53)Q&$A4DzdxT7x_^MpOA`(a~`OFxS^do$1q7G8(F}cmv;q6Jd7WWyyW0Jm@5U@X$6fJeu*Z40ZsGjM5DZZ7aS*ZML+juoNzkwwXz~vUOJ#U|HsOqHn!caRC2f?7$;(A0{R3@&w(Uf^Fi8U2r8yy#^4Y>p7?&=#{D2V_{ghW`qB<u$^yXu(&@!vtly<_5N$b@)rLIV7$|kL#3uC07(6&iLL~GCP)xAqcrO1<wsIe4+g26PDWaBxkmhcIN9>5=1LE(IFDG)`DeSp&#8}lAeF|N9J|gT<vKsTz*Xu|az<d(*AY*1OwPkK*cQX|@A++{7?Xu6g)dGJd8JeR9~ci4pb-n77esUTo`Dj{LSJ_(xhP4(WCcF3W4U)vd`ZY8GVX!q?3=>ltLTDefv(`hi({q-lS$nZK^-(EPKd`H>y+7@yjMCqO?uvIx<#?4!cN2I@F9{ew3fGzcq+&#)TlrJKZNRvVLGTcWP8uZHVtpvBtB(G4O4WPVkW6Ic`=CvNIyhD2WJ=Q&_ss}s0?lIgV;Lh-N0Gicr>x5euP^P@s!g(a8$(pFVU0>Dig>sj$`k`aM}v(cM|i2_*pblXdS`bYu{D|3=t3gbjl#mMjMAfTSM!w*{+1)Bc<(lQo3-Xty!h*mv4KdN*9ckU#pSKhz(mUMr@ARe!y5FIGOPlPRkC}yl9f|ZFwEv3zWxwqNJaJ!2QJ~g9a`Rl8;Zhy`9?#`5g`+zji`?!@$S5yEVGUxxd92+0C?WO^70mDk{!inq(>uR>0y;#-&6X@a8y^`)0FGqvo?>!Ei$hEQQ&Nve`eA8T@bs+&7=7&q>sRzN?X3nrxIQoSq+qb9EWBW__moNv_H{$`C*;T@S@zHF*}ypHm)<6c*!|Fh_EsEcJA5wq$fJ1ygU@$L*FH=|ZWx2?~8SN%SM?KHs@XNmU3r>Pa4GoRG@R$djHlIcV8$yQyQsr-E$K<*xYI*Eeo9l%(U)8$a?Ei7pt7BxxN(5Qg>btC$>@josVjMC%|DO~h;<6*7$BI3o-hxH{owdPPX8zV5^3A|is04-=*p6La<QDp8%tP`rrF&|eMvK*Z{}voO^xP}=*~7w7bi@$nHaO_xH9XD8|wT%#I-;Sfsz)ag2zQl9O8GM=xe|H108elOztjFyM0JK&D3>jf`a_CFsGT>_(|jr>92Jr&fQeiv_^16?r>2Ceo&CB3VMv0vo?h|vR%b_M_m-Js*Kj81$4f#{(9Qx?z}Ejb+&O2mCi{?Z5vc%m_EV@<zj>aH|ufqG+Jqc;ZhVrWAWPXP`b?CbHgP(^=#cheo4p8)9DK`mn?YE#L3E9t_vvmOtOw)AtA1sUSSzbB-xkaMT-;Hw3Me8$r&T)iM0h4??RL`~rfI6;ZA8Kl5N(V$XsTnbdlFi0#R{{X_@;5C6|Le7SOjg-_XV5`i_Q8!#js44N71Q|I}!StE>s?9GGqruAX4!)<PtbZ8q4V;x*um~c)I6u|2r@E5Krphz&-oMiH=TzJb8@4n$2uw(m9%Msd>y&RERMmlubYQ#nWC6xs1MmDzW4H(ng}{`FH4{$kj+~UCd(&LP`uP#>aiK7Jc`Je5eiLKlJIrhDAy@g{vd(}_Jg%n(H07hliYye7dHo}8bn(>l0<^`lLen>gb}sp0HM(JKumt_Y0U7(x>>|Or(qSc-Q4-tf?~BFG3%>5%eT1WL*W9|OtUwYforSNFXIc9QjmL0)L7#p(dXvdl?!<0*(N9&rHp){9V~~jpIT^0_UikhmR)_~YUz2~G-y=E~#C=WlCj<qpjtn^=JftLY(w)V+RiTkSIq=i-&iA|`wOp#N{OCya(j7U%jApO=iNB@>=}PN^UiPQwRd<8?w-R1rfFX!<a0hK@l3r=9q{O_9)7w?p2|JOm{Yow@U7}J#0i88Ee?LD0&Q5&bkOJKG1W|C5rCaZ3rI%#2-|D&mqlB)423*Fz-oe7SoTt#XPMPEh^uq^oL@K^2S?p-p{T0bO*U#%!RywtA_h*G%N&H~=bgkRvxi5Ym?nUr{UEneH(}*x072g&265EJZ;k5fkR%tpns*ug`D<H=F_x!FqCuBVd3%CRhe1w_dVI^9xViC>CHE&5&gm2U@peR8+m^PX+y!_rtTdIz7MJKIFN(E_0cAkBsP+E>21=-(=Z$`0zifTh1d&rmCCxzJ}D9^Y;k)AW6+;ENrQP^0%P0700nzuHky1NuZ-nCFr5l@(&gT+nckIo@A$IAScGi(MGwnfRG+sZzzWdj&wMcAL>0g-G|8APFPSLHoUtMh}b1f<8K!;3UQ#<wc`wVl}Qk5b5QxDMhVT*&Q}c9S;r_+Y*aK{VJv{}_u%d<_XFFl~_}AvN_~=1;cQ^I|PtZtIHyZ55)EuS^G82$h2S9HD-zGgmkEhI4z2au%N``<>bBg@Pt<?1|E&9!xGWk|OX+f6<<*osn+VJ|i>g|D?^XKJfdjSDgx2zNazkr1&u;Mr6(w(xD;sL$txz(x28u{!$E6GXE0geBk-LWM)2X;4qDvUY}G2KL3#C``4%Z0VUI>y!IUDb6bIu{E9W{$Uf|)428>prR6V75faw^J|$w>_q-Pz-cNP}zU)LDG?87j9&ANzsZm~B*@{@U8a<((mxWSCS6PCj$#~MFoo}H}DF39f6(}LgUzdBMd9d<I|FxWq_^^iL6&vCU5t}|R*6Ul~XS#AG&_aiP8Y4Uzs7Z3cMm8E_X+-hv(@<5XocGXt-e&|lGuqiXuYt`)D{*c53$?8AW~jzl5#iH-&Dr?McISJJn$}6qO#@^*CT#&C@>p7+avdIvP6B!QZpc~-V43VX;;Up~nkI#0dN(8UaBK}}=O72-Xye_Qj=Q_&HkigdwQ?rNUQoWjUf;2!LfpJ;mO~W`I<|5ir3IFA<FUb-u>#U~@St6P3{cGoYXk<FaXgX00On>@6oAC(Jq>e@LVg)C;>JGv<aZ{S0*R=Uv|L&1^AaqDp6Wtv(|)`N!od*aVz2n0wvpnmoOqxZ1Sw({)xY)%9D{l;2R2oKVrY!pu(lu%Phn|K^qw6$Xd*BJQ_h-5z^Ux>1F+|^1Eh<5T1WLNpkCjvIvt^>FIc|RHtc?qC7HKP`UojbZpzhA(yGwWisd}uI$2vF1GxFgU{^`knu#26oKqJ*C?pna2i7_lw3=Sol=RD}-$IHvsoEO%<crsYdN6qO=gZn48W13CQfpO~hF*0F8w$lF?sq8-3z5a(XLGz3s8h87fHaaOq6?`VZKQUwP;3K0NuLQksofM4E5lm6Q?adxNkklW#?Es<)LrdiKBHQS-&;-2&prX!4FHwP6K-jsqNg%j0*VLW90R2km<OYd$t3HNavfwkB(uXu+lE8wIdOp^%RX^phwD@<JKU-n{J1&K1$Dc5nOmD_(AAy<caxVS5jjppxyD*dNt!B;ObMDSHq^MI&~0*H1z{DwcMAY1J_LP}$G06wZ?bCP8+=yC9rj556y7f?nC-G@Nol&PU`1!MMXRok?Xig^UG7C?n(E3)zCb+H;iQsAZ`scA>?D(g3+W=9cooLjqUFH{HP6zxRe3r|hi9pXHdF)=T?;J?Oj2T$!%=s~pjh}v;S(F_L#-UEvf0Wo-z(FvVbO5`=J|M8$*y6OW-sx|WLiSA5ldu>q8I>}0k=wA*e{me!7lI{NqGf0h!0KGC*#IFuodj9Q)Hu9>2S*uY=Q}_IpLA&FwUuZyn##B!jGE4ERUn@v30SDKwk-O+b=^ai(>i(nDd=1Xtytkz~IJCBNw9Pb@mYH*=t5R-4sQV+DE1?aJF&N1v8S1yC}3)Ie}s3*!^goSXB?3m>yenr8HaHqzEE%@d{Q10)RhA+OaItmSOCj+8z^sJdb<T*g)iQvj{AR76Sy}db`9))mE2M2@ph{=&Y2c&)9Twc=DMXLg5F0DS{Zj0eHwn2G>(GIa=wn2|^1cgieFQcrfWnX#5eLGS8(ZxNl>i%9}SDa-@(S;@50lzG7Z}CJ$5I<qXouX~%Hx01qLe?anZc;}Ox-A;)$zSU?7nAW{Ye{w(ZWhUHs8$LYa<NQMGnV}+4vPQD6N)MFk>k9>or4R#uEQqzP$0x#Nc5F39UF;%8VU~vngY!~G|;Rl$no6tW=Jpz9*v%`ylEq$8BSoG!hLtfWx2!4fippz)M3*ctVF;&bjTEKBo<*B;7+Jw#?q>${S0An5lQT?fbAp@kq{s`s<OD_Hy%1BFsJP&Uv^s~Cx$HfS6{u4kx7wgbxBFJnN?bKG;JZ9Ye7g430lT<E7Z4k4AWfvbrnk<LeeKTh3G|)FHz3Uy+d+@M}zlrj^?@D>%0e0M*Hc=QfGvHQok~HRT4)52h7WN}vVO148uUTSMEf0+KD;5#&JZ(Cz<ByP!pB4*l_z?p~)cpDD3p<D)W2liQL1vH$b3mXupa<~=`tUX@MKpxnW$s$>s^FA11h(M;K5!qcQZpCwIKpTsloXQK<B`I>Y9%)CWoxcYhsu+PZuBE%(KCbTc$zT1M8@ytS9H)bpuY^*YU4$oKRAFo=!$shRM^CE<4<fx2&+#B6)tKV-2lb-KKmU7APyd>`=CvLOmbp^FTyA1cx8M9_IhA7C22UFP1ppf;o*0hGJ-(Nvr6X2!1k)-GX=_InQG;y9RQ9Kj(BUX<BI#fWpy2AC>sadu__`@pb9;{oIg>5D?FgkCXx9X<Gn|#tOu1YF}fXZ)gC}!#MMiwU?=ns?ntAK8_u)9cr4CDUe8Nb4FEi=7V=Lle#)W?fSBn9o?*GUyX0?-vij<1st0Jfu{+g@{!o;pY<4_aM_~wyT1G@jvv$#ZzM5$)0T}H{%I&-Jf}@X_GZ*0!>vxy`J5MAC3nU1TR+U<G8i>di35?>N$Mp@8C(53n<aCDz^(Ry}e%4u-q#?`Jk5nblW*I`wHR9xP5`Eb?b!6zlP>i=419@R-xrw{<l2`yx-U83CN=m@eSs#+Iq)syt`7)i+^jr;Fz@JBC*1J|+Jh|ul0U*;dZW2-cECywxgBjSCmC`FbBSG(Spaxhs87(_Oens68_#pN^7T@;<7I(SKDM*^>=c>EfVlH<E!Ym<VbHV-F^-JkplludewJvI!2{g=#y@H`xR)@$=DjU(TP|D}&=y-R*^lZ(?m(ShI3S2k%ANvdYp%rfy?dMW8<Dy7NUfI*_li=&AO55Y&F<_tlQnPz;uBEo0fflyG?q+c`InCB%qJ;+8FoOI5S}};Cu^|=Nw({86B{=#o#ie&b+2F;)DAc%~<YqoouzbGuQQ*pyDEF9KB<z!g;-;$*9s5DB9}IS3NfArTkzFXop2^rT13$NXHPrDv=eX>EVts1wl8Hrrv#_5^ro=JHm9`nHACTGrK3z+o$fc7&w#s<hS-4{B@<r<}X>;RnR}Drkm9U4h;5xq(<wf)uf;~7U@-9ei%f;j{Z{KAK^sAvBcHZEF@uYyzT+Q+FmD6r73Gp{ipd3OIlD=EbP{8qG=f8z-PPgk#3l2Q2YT4YuHya8}Xulemy!kZ2AdP?+a#{=?2iU3x<^Ax54?T?*<}|GgOxA(``;);S#4JMlUV_wh@df|^_Uj%Gy=7j%qDNB2d|hL5wJvNuG#a)#A{U3=eGz--ptVl)tzHxOa7>Na0^3d<NOARU1LkCkr#kLceBf?Hza!FWy#Xd}O1f3F#&b@Gn15JNbs`U_v4Fl%z9gyDBYRmF5KGYL{bJBu)VBJ+Hp7`z<SD}n`iz+AoSC5%EuOU~ks=nXI0173l@zZ`f&R!<ghL~!N$6OErs1$ss}_ddC~k}Nbq_pLmxLT#>zOIiGN%uLf?u4vR?P5aO{$H&>8~LHJZS`M3=)gLuS=6EIbLT`+K{-5muGQMwE${1gfb~!9=NuTc)P;KYBeQrV|Gipi!FIuYh|o)N7*66pBCr@A525cs2iMvZj{3<VWv#A%Jvc<w^HCZGAQ*6xEUCDaa7iZ(hMQ@eCRb54S#NPO#1179HE0U0|ai1g9M5Yiy_^C0Pr8k5OG4|T^EC^2Dx=(0-A46QBx&*?;f7qCQ>OmmI%Yk939DkLO*y$*Gi57r7MLpMb6-iJ>=z|r(SWGV#t`foO_DYp)}NLMWgKwzPBTua;;>z#r9QIEN~!aN9GR7tjOyl@Gx5bB#kT5`4xvY<1ivOI3hm0?ehM&9Ami{ND_%l2Pdxwplb)j4wj=XuI`{5v!0L`9u5qKF827-`kL?dv=Izd21Cd@fA~UBN|cw}e>I3@09Zp5@3mq!fRyX;xzx)6I4?0Eq9pwYk4dm$TI(H$g&SX2$X<AQ7V8D}+Z$sf;nxM#BhWrS*XgTS@iQ%uM{Z;)(|5@jbGMAo_l(Wtv(wfV3P)tu(TAX@=Rv))d?x;aK#5USg?4LYS*vc`R+rm>4pZrZSd?QmGI@);Wh1hzI5%A#?ir$HAsH$TDagUj)iRqa7iDw{Vy7F14(J|a_uO2hggKsg&>NfKt#oX>F<lyhyfqEATG3O(`U!q8Six!{lW@zF1NSkAjWL~GYKj)+oS3ohszD)}9?iP}2Uub=Mzh!hDzyuNON+s`#5jU0>^QL-MqFkp_sq~%`M-_g*vKdEJH(}{WrihO>CV;5{t2X|EcI?krKn=S%9X~*D*u$(=E@NOe<wui@6yfsALk%!V`fj6VOFVFNaKYTyVwo;zikUKCG~nAI479i;v2(o7kBP;kmeAarwIlUdo{<?xw-jhG<u@G5l5d6uV<^&1tgz)65we^Z&3`KOl|<viChpz$BsEdjOop^Y)M@MI63(ZH%Us7R2-H;u$km;=;e(?)~q<xOtXmY!GSf9TJ+G2@TCH2r43mD84(O3YYu4B6drfK84}-CSR<`820L;;WrA0lmmv%Oe57MYDqwK*o*JuGLE#Cam=+Imv<E|}Var!%^4>GuFnqP;^B*RZ|8KAO5WwNa!KctFAN)LU{-EW7DVD>D+}2lvtX)x(s_Q+Rejvb1=xMI}J~D}VdBkIq8$5gArR=E!<p_PKNlX|;4HQSfmTzlm=W?*3w6Me|zs(IEf}GWU{3)2d(x?b>i}=YwNPshdhr6Xb&&3C+W?z6HH59cJBJkEY4rcHUX!(=3OBT4dBfzRJW81emHtaQ$*UA(K>e1}Wgh&_&8xEopzLgMy<JAQ}Y>vjvGvQFG3FxpOq60jO@?hWi9xw)b4j%oAsV~^Ob-OIfl%yj8yGs0S*z=GfT}W$~ovTZYYSii_Dq^xki!2Oq{BWePZwT-->QY*%YnaWL7oE?YXt_EqUfWc5QhpFcOG_J2GSR8b;NZ0vgghK2vJkN4I&sk+7?R+ml@ldJkU&PkS~d+OLH)}>pFj=HUV8keG>j9!M05+9d2!#8-tnBV*yBGA*W};0cJux_DAp}^>lpr%kYR$u^>YecgPllg9#9*#t-e7CMZ)t#)KVZqnor>4OUA*|FbW*b3$EYh1YkdvS_C!JR3-BH;hv;(-gc-6R?uLsm`<yu1fn?Bv_TYN>C@gj0V=z1T`H7XZck+%E=(jr@iO5V<@3N#Zt5xwUr4O~<pRJ+bVc{^*L79a>{g^CZdLm3(-_2<R}!(>b@vEKjfRgljKT=~t_~O~;b@*eC+>q}k2oQ8QwbjJ8p6dv9n;p8K|Btxcin1)9%7qW&LzAg6}Xf{c)P#7jt6YRFV%2ajr7SFRx`30S&#mi8%YWYV(rC07zns&!vpfFb`jP}x|Y!{JyKr;yoiP^)kj5l<){+P%t!G{)Z+)3V*6h>3~t!X)YIYMN(+1VOx5q3SLieU_Ij6cpp<I4KaZl4w3TD!fRc1Fl-K`04F;{$JRjEkMIvO;(Act^J-4bE;NiDvVjWYO*l*g7JnLrsDe^o9mCHIsZZHPmoYQ^HY`^Uxk7C7y|Iq28sm)c~Q?updqG<L*cLe+xWe?AksIrmLGcRyOX4YG+5H=_rHE&&ADy;<n3g`vlpS`ouqGV%I1qCWlD|X<h$1bd8<=m0b;KW{>f8H!whCNhA?qDaJ9;pf9z_n<ApP0y&WF54P`iYUWlioEz!BtwJx#k<#>9VVjWECn=WJyqMR#y}4>(3Iyn(~U^pc@5!%|4e{RN??N;fXvJ|7a|Y{QgR(+An*fj~cy{8+{tFh>fdw5s1l|oy9KuGf7;-tv4`;LaD85g|BmIrVQ%srkbDQlr%m<v#>1zIpP6Z!}J{tb1>p7Nzkn`GJ;=Tr1L109;gheznI0V2q*ZX_iD~p7$Ahfqm{)-8zCZdQ*)WmaIyT`+@pn9BTr>8&R-?$tY71R@ScYk2AO{MvIJRx>*$V$Q!V6D;YPkfk>%YZdZ+dS*`x)38Ex@5c)9K2Ul26BG1f+kN1!;4d22z4c_#DGDF{v(O8K1Lj%|jnZesG7@QQlpgdO*?M%EI|^4)#rjwYrMG~Zz}&p7cwvh;%7F?7FW-hasT$y+?R>j{rVk{eN{TM@_3EjDMPQ}qFu?=;OHmGJACLhkP}4fNn#UR|R?+M)N$ksSyldTrjHZ0$fr;Lf2c7Kx#PO0J4x-7d_Em`|r7e7ghsQvUVbUtfOgtXmBF0fyA#^b+W)ApixH!Bc=?dCy>Si#3T>?^*Pr=o)<fZL@4MJij*T+&;d1+Q4?uX`C}cjo8TwU?<7xpYyMgFK<o^!EAKvBwHnsuZV%q<Sd0wIn9ayT(&qF2!Q5TQ{l6yJ_KQ{=WVQ`)6z{_Z%d|F?5w)@^OUTVM5%1YjHGpsE1z@XT}?~cb8kM8eFU1GQ9%EK*c$NpMukKHn<+#@-o!wQTAaGbTu?hazj-5PZO{``llKlE`Zus))ApSw*6SXdmD7;1)vlu&%r}Oa+<4XN^Q9N61Yc^zvv68p0lkbg`3FK%6lYhJ^3@H9^Ze(X+tt~O18yKVLxw+MgryO67F3%Y4U!bj$|36_!v-`$7>gj$lSVFfY%o&|0^uIVd!}qfGSg^tljs;ev5thfxMx%*N_5UV?cfKCNYE6|ip=>~5QN4B`Hd`n-Q9=2i3Zs;<pJ8!QbL@dD!_<eqLy_g3l1GRhQ<6{6P+b|84Xb(6U<VD4F3rdS0#Kz+W{h65-mSZmqWwztg874l*x>=oe8<53^O)dz|H5>g9&{?_uEBAuM5_#OlJckY;=a!bRdVW>gK4JYP&4RzEJ#S-L!wB`v6?nL@*Sy@s6-nfnv!7&V$~7uN`l`-ub|n_)LZP)i5G6QoyJ%h<6YT!wNWDIn$i!%Z<F{`oR10N_aq^{gENMJ)rnoAoLT9&|;Ef2XIM&dzdI#KoIB5qNcbxR_{uHJNMxz+1PvIieGCP)6%GPOEEMRDr{PtSH~8@$%SJT7g}yHde?IZlo0UqWQ_j<p8@x6WNvf>W;tNv%$yatT<4o(1a<x7GpJ{O`E_W>`e2E$%pqN{nO9aQ<GizSl2Cj&nK&7dSBV^&)&fzADn6UjPzzor^#0H@x+-^}^D`kI1Pkm+34UC=L8|hJ^y`P^1UWCgEquB>T(C|6-rl72*y(BfIOT9nUKbH>mZ1_vtR3J;bbG^-hTjUMFr0er5M|hI5{*%WbLU``oaAlO0r#;MMBV9!@Q>JSZ!^G_LA(k+dA+-45<TSLPVWumY^@`6Vlr-a7qy*5Av^+g8{1ejHXIS#QnDboYYK~Y(q(?PTM<X<x9B~@Vv6cM&0!aEs)d~KB#)Pf`d$i-(Y8l2p{<I6oya_+F4G@72u3?`=Ok1zVyA=Se?mF*9qh-(nSLYTzzWBTi&OeX+ZN9K`f&Z=OWZYO6}pOiK(H1S17A4hiMYqI<K~AGU*M(!Xb+X#t~>A;2)YBl%$mO#2aMkkrwhbz*7Tqj(5-5d&pDkeVcaD~s7yrCOL!4X(ldQFZRB7CIvF?a=1d;TP*wRkJLSlcf57gI67e86z;ReB#yMQ{j>Y3t1po>t6AYv&_h%sb5HmfhSey*5sNaw3s717n0dkk&>tzuEC>2j(Cg>-14gtre60`q3%ig4kZG;Wg3~xpzYXaxKGnsj*uSGT6T<Nl8dP9u^f;c+(Q~9BQx!3P(*48n`S`-a*RAp+KVnm%s+I6Gikkm;T{&EN)(pAH@aXx{e$!`znGp2k#PG1#IO+3fr@Pn4@TFCL6m=y;$AYeMaS?o0xGhR}L7Ivx3pz59iJpCQ_iEXJ6_#0O^KF~XwJ}X^dUQbXAD6)j3JR>`ij!p&{0F5dvH#fj&iHfFc8uR6uX(bu|GaFNR)3uq=cT^N6&k6nS8&U>o_ff&SZ!KJP=t0CANuWBz#t<_x(}>Z?1;%*`D1mWk)RSFTCAV{Ema)bWplorb)5XMqhzz3Ljfg;;C?dfXu;6e>nO$dA9kLj<uGcryd7Dya`AN>8CQ54CUZTAAK2A{Ds9O5%J{bjA2$JUA)FmObY$>4yR;_&~ranIu)CPCfQ2Wj>t-NDsefrYR)PrQQvGaxpyOQhSHb3qqI}0>DbfblSH9@E`z^bW<$%sI3hA*y73}%XJ(hZ<l5)QMopp$PNBKD#=8D1ofq>aHgCr>@pn{lDc;B*bS#v;@@4M~RWk!8S8HC^q>hDPLK&e2hp_wjlSBDTynYcAiROR>iWI_<h`;zV8(WoeFO>39ZYcZF-vj%m!5&FWE@CDiMA?+W|B5a9*}%iCz|#p`xY2~MQu$LduH0N8{{4tJLI3gq&DBb`v+cS=$NV2W}=bhrMBH?EU8<X|%;rMSOC@{QtZ=UKoVn&)3e<!9i2BxLbg$<X&0Rxw&qZ^CQBX7W55n-5i3d(*?FZLdt=2fl=F_%8M_5LF_TZ32IVN#BMKBk)$BC=FcliT3ghgi+ZTj%(v1WH}dDKFJyb8eS(twmf9TE<rK$;P3>e@LC1|N(#U4*5hu2NYG0rMR74=jC-!uM?byso`Z(q?wb9?qmY;&1wGLIk=;;LsMi#FJBPjr>E5{0n^hhrQha)(dj9&=>A-z1RB2vt`)vbKlj&b8D&=UYAh>PD*^Uyr8$7TCBaR5Rm+*yNv*cTZiLg#S(Hl&jS`?xVh43oJb*bhwdB*6{^0b7=6nItlp4ri{8Q3L%Tnj`)^Hhnc2xkUpW#0!6vF!qtyKC2(#Y@j0i(Jv|D%<;IW8N;~Fyxcs4Fd4BUTTraGNzfDorwLR)jZH2ln6%Mz7kuEu?e7`N;<vv(Nd3DK&Ox`t7Cao8i@QIogV*%%M{G!CtJ^GCBYZroN$I}#>uQu{nePl9#9o=z$i+0w*=NusZyUV&(tW{>?R32tc5mUPr9m6G)nzJvJY0*Nq~m$EQ$|Y^Rd#Uyr1NrOdVR)64eYkV1R)*c|h_!&n2N#^{{)@d-a?19Llf=LW-i3l?_IaWH2KFf%E;eQU|hfFN&g<hJU|%e2x)NdsB#*ZcvD-sTx(TW58KOjui{Ng-=y3t02+UO=$l1kK1{nLDMq-MGQkMm=Ce|JM(ZMt#~#>8joNneh`b?F7Nv|@d<|+3Xmj&b4Y}p2)eMd^CxD%N?a~46N|H<{#fhl`9)r$g*4St3Xc>x1XQFmKjD_-#_tOSTQO{;w_vNzm%uC_*AN}E)S0~jd9lM1Cb8xYFujRxSA4uF1?r8C;?Rh4=wyu<5`=LO4anbqBUodu3J|W!K%)>H9CPp%x)C4^p%f@eB|19gN7MA745}s5E#*KZ@((G+AXG7K-GgGPWzBj8&{MM!_FAum&pU_4OJ(ydYpOp@ta1A@{ilwxx0Kp(5b$W>SX#4{DiB!k=8q}=T2%&6xjfP130MMG?y0}rn3)Bcx($JCMJg_*jM_KaZWdge!Ut%Xon>RoOFg$e|6BA-7CXv_zv(f0t~REW>wVgdOP39~qg!Dj(8mDC{v98=3MnRoOrswu7+<-41elJM)ff5B%Uc5q#S8X=3k0UTA}xluCVRzwoW>on0LB!6MPOm5OF-h-;-%I+!$0hEyDwuc+uOc0>z#RqKe#(;#Mc$Us*deUN?|U_*r7sLM%ZVP)by1u&AS?Vx4y8JEuKxRpYdllJ(ttHLk)}Vq8tTk5{Yrfh}umpN=(`#4CE77J9LV)c`UxmRtD9fds;;n)~-t)Jx)S{7zRX?l}oF+)qyOFN!_p9tb#z8{@;_Q&=t;L_9uqm`fcC~j=8OqgmqA1uDao4$f{A#EFSB;Q0Ie5809|Rqoh+fm!VG>ufN0+%#~6{2GaRiC~%*GUB!O$9qD?o5dh)_#vLnz|7}K>3fTSqWcaTDsDmX+3uO#1-EKtiDY^<@I8ogmpTIuAbK-$!6jPQ?SU$6hk}VfQH8}09R)G(ZCsJW3UXqBiI^W?8vd-(>NA;kC99Slnzpu&d*9I(xUYRhILGr29eq<6LXV*>cVNYQu4|3-oT!$1JTWVp5oW~-JUu;DT6w;;@VW_ZzDFbEHaN7~Uc87<Hadupyt3i#D?x(`@tf)Sw@fD$M5`4nw!S95-53+d=1Zjqb9^zy*2U`RjSItcl#S+%lRA5r>WCFOvaD6s-cxSH~v*Q$?0iak+O=+YTFS`*Qc}-=&-EsEaWa%ZWvm}KElZJ}$Nb}9o^Yh{2j>W$tNE>yG0o9g~83Dk;U6^J0OVc$)G@r_96hk%Tk-^2SDA)CofObZqvV`<R!GZTz#|y36Zd;=kb7EM1%19tJ{39T@*dW)YTU!V{$R!zDjw+eQOa7dK?PnlH4yVXJi(@KFErBtL)7>QfVC|KPY7qMV%h${+n=lLXosDhRMCgIz4NmB`!}ub~O$z}N)|;lmiCW<oymqg*S75*lOzi_2w~R4D1t1%=lr!n$cIvHiS#V{6YlAx`2c$e25O`7JP(L+rr|#%3LI;o<@YlTvCsvzW{Pn+2C4cdk4fD%Q!e1eaTTouByMdD}eo_#F>HWzjNYbCsVySCn6Ep+S84p@J8bPy${w_Q{NLo@(=UV4L2d(Mtf(fXrZ;EkK;kc*ja-+y+XbMCcLpu?Hy3fX95gCamwrJd?NHq?J(Z0eG7fL6W;{h61LP7iH#=L=t0!tCsEgG%84QTJL8*P9N*iQjBevL7!-l*pWjXwAx^hRtFt<6~$uPo0*N)lD@sO(1!FSsy79x#GL+{8l#FmUtB=_@M&4YDF(*+6XkN*v%#Q-zZ2>9T<w$*dXvR?|DvsJ`=0W?ZPi74|;YGTg7i5(2)bq^R3F%7+Jf4u;NOtER!^O`@)@EMitaS2}=&tY#ucA^`Jpc%;(~kBF}d!FSdanoY9>Jo4q$XjACk=E!kZmblWp6ycuHCR^GqU__IEIfO$GH2Vocrh|?13rJ200P7-SSn~aqE#(*)j>_^Bsf?@m@IY;|rh4t<8FO6YfOGgq&+g2Cg&aaeHf!`5gTWop>I9lpCI9-!_gCTtwgs}<t;%Emg8h*Y*a|l?9pTJK@_GP~{C(TY3jGtx*@aDc+U(hXvQYZbUHglsyL<@Rf_r#payBW31r5B5{UEiv%QbW)5ipAE{tb(_C7&hAK<vQaw;^Ddo)GrUf*q1c@dRT|bkU!h(6vK_K1*kgPl4?W2?fq~@o&5r4JJJWJDjsSG%$T32WhBVHUwHhZc8blkBIoA=6=ta_pzs_|DBXjg&?y#BHEiBF&~4lpgcB1(=L%#gFJ1TyT2QAL41t}mxUsZ@JG0mj09TT3_ZS03yS#YX_k7~pOzJx=8<5DcjI+B=<57H;Qh?0Xly;p{S)xX3v?T@$+QXWZA@2Jjl^}(7!>1na{5N{D}5!F2*^+Lg-=XpzPxR1dKg5ZCp7<hZ>NS!+t^%%P7<T?)M4y$pb-7yOEENUp$(@nVA;eLyholZ<rgM~=HP1rNu~>|G%Z76z1p<r+BeFn9=TM05w74Qu`M8L0EIOLkErhnF4V#R#rY*buz>dyz$BF4=b-56%Zud#<eZmZND}-76MTb7s>MwHv`EG|==z45JvL6MHbRZtLU;|)5OIV;`$m)iOW1J9K%7#nLSyH5nSRntNVNlfQICL9HxMP)8D~wnnE>);8M^Ci*j@k5bPzh~*$MgQ@31bf`4+9!Fmlnb?eGMM$8E!RHaFXFP;_NG{Syh{Rd35EU}&co1rr@9bLp)D;Q42S+>3WGbE)Edzob(gZk{#92+@qb?-QEL2`hqzDC}H$av{%ze8zX3%b-wp)-2jQxF4W0a*bI{BM8o49Ychl_fI(YC;S6sEuK5-wU6|;1N<)$+{8q1E~w4Q4nDsBUlG0jTc?0l6}m!_i&qd>mB~zKL?QK3mOLJ_SJatwn4YDQY%E~+`BA)N3u=Xt$3!y3`gz>}!&9Pv^Irg6KeBd|#=$!I`Ntynu^!r;LO|CA*}W`4>uKiE^6VIWz|963l9Q}(k>4iEYF3Udt7v{e2eWeM0C?(EpTqW$ql<0?Yxz8u#Le2L=+@=b171kl08MNE$(L;xYP3`2RG|*kUnCdplUEQe=@U(LlYGYV15_g`xkAlSp{Xc9iT%>O3-2kr*}t}};7=6!F3Xu;R~bXK52OasBJO#Vz}^q|+b~9geT-xsawE3p!>{+JgfOBmZh6+I**+6{^fi~SgCLl;7|-~zAwUxYNXy@iWY9rCDT`H$L#)W<jrkHeIJti*u0e|*ymZL~-^cYyr8n)Jowx*Q<X78nXyftZ0g*o)rN*FQ*#*vzKMHly|J(v6Swux58{#rr(=nS#>kcY{Lnc{Rx?K-S5C@*%*mp+|Rm%U~ilT%|^{*QZG6m6}Mnv>SR}SICFyx#z$vS`?kZK(RJ9OtXLZgh@EQBO!avG`st&AOR9;faJd?3M#THb|Ck^zcrG{K!n^B6jM{znh6F^&8|NuO>6{)(5SgAo9CcAN_^w=Vp40UXVBjh!O6W0w1^xHzOH?rJ`&WrKpcr^+~%5?(S3fgzm=rIE29U7_tjo32dQBMKz@pM#|7-a~d^;|hrD0)HcfvYyzb9erbOKPM6a(SNKS7KY29d7&cqshMqdx})BG@`oNnX908O(G(+)RBEK7=Fl-EAy{^9r^v$Mkx@hNr(gne4wGO1)O=R8cFq`NM|2E${Z}>L)y-ET%LjnlX8a+L-OoJw5?oQ*cfu=TdLkziWitYCUd<|1*;F+TGmdu*R6i5`tUvNfwNbJhIUm_RJqh&&?FJVllsYNY0}Ak$be*O+Cp)O~5do-RYOnjhLZ4kRPE9d&E$fjRc6vec6bY1p1n)8rsa1wBP_wiJpm(mpRaig%{Kun|xPD0aZdVf;ma%^exLRYrI_=g`$1Rj#q|R*9eMNT0Ue}0uw1W2<5-j76V4Y~B4euHd5Zzyb8#y0_q#$SA46U+&%3_v~!KjSmA-E-J5e>kxE6r51hhnq@PL7d4a_Yi`@Pihi12xZWUW#!cfX?9+G8j6oW?zJX?`2Mpfk<>fS-U<6hG_^S*M_Y_NJr=KxV~msWJZ%2aww9|piNUwhvb+PXD+13VC<>hf8_l|*->}jqfx8>+*EfoO$?;ytE{$5_NO;Tyefpj?g$~-w;x9YhMF~G)p#w}&wj;};a}etPI<&YO8U0llzU}=>nN2FR<nuytb)xZU$j%%Ptuw}JE9uiPb#B$9F|RUmt$_8+8(jFueu|*7*LT@^%Q}JusJIq#{gqS8@gg+8po?NWV*YHVa*h#MN6A<I0Gz2N_JteD~)ZgO^HmjwOh*L)2yMs4B5*|-|q|JJAO(>*~=XNOezQk0Z(WF-K|uTbLKc`Hn>WXC^}w+`W<NrTsPq-eI#7kZj5HWC7|T)l10nlnsWA@e?($y5@9A8Yc$q{ddJh;PvDdzABMi?UoY=AQN9VT<{8?|8t2bcEZTA2i@dE7ej=)f;nw1O$xuPD{GQSDOb3_@wDhbSKT0VF4-1GE0i|X=ocan#`0@4%c^N^9A(B;8fcOW2x%>r19enp!)V79wW};rQh)X{3n3gzf4PN}-w9u8o3&3QGD;Hl;h{L{=6efg<=tYZIN35Zq)B%&%p~c>MzUjM`Xy(iuhFmI<M~0{9gJKOWbXe*P_|Ws^FU@9q?juJ$yPKSN`{(Bq@Da~z!~4lFA|o}AHLgyB@0Zp3=TgZ;i9P50=b&q-a)LcevbN-yk~@|=J^2IT_5;?*7ID~ye<@HjTG0Cx%*-yszv`)>9d#=KL1$l694A=UkOBTw!t8#~OV4z2>W+E|OCMtoRExaZs}jPfwBpqG<!v{mq_0YnfF<}ta8!$nvgNO2)rdxN=3@9f17HJfO=w-4>Qx(mEmLqG%`gAxK5a&B*?Xpq&Bg-?UW`N=bZltn#5lmIqc;PAoL(tdZQnvO0OIR3CqcY>m0rS*beYk8*ECl{u4zo*AoD*@A3c&Bu5AD3?PlK7yB%=|jScTr;^#M{13lQ0YQD-y0w4|@Ond`NsS^D|$7)XjE(659K9W{XMMmj4IDBF{p#(s%F9`=JVJFH56A)Fat>{)SzP-!I2hvZRoRS9nV$M2YQ5^qh)T33fmE&i5{MF45&O7qN`OS70EFs$Z{sU<2uKRN4%5b*v*%aa7FggUb@7`jh&;pvArdsa=euPY|Q?!&~G^wAwJ}oV`Q^e5Qxeo+irtpd63;RFNkQed9kRvV?H3g5biv%r}*g&Iqz;IJhlHPUU!6e487J-<IW9^puA}Y<?^#L#Y(|2d`$WzRGPfqr`$f|vmlpSoePvrvJDC7Dm`!xz7aR4%xgfL~qThJRTD{NVaEpd*Ml3Qop*Z+?r{<oSeG3znEM@c}b0N0jmy(@y4js|o+5tSM*fjAE}%>kQ(jH%4X%oOX=6D^`!f?C7ujZP6qn^9k8dt`4xU(?$S7I0yC-YF+QPu8SDqalA&{T2-BC`6#^oE54Tw(zW{&HrA%rt}|{xGhnMCXo}xgNH1{MvTv!x|=|3vOj~Ey0GNRZzw7cg=sJAj=lc@`FrqY^<!snj$e%iAScuq0!r|VDJ#G%sSWdImQ@k6Z!bDimM=A@wh^lXk!5IQMMOl2#XdUKe3R=c3K)t45PJf=0^tIV?zLf3u~FH(TjOuo=x{LU6kUJ2b-w7JfWo0MBt8)&ZUg2!bRZyFn!sgwoaBdRAYED^4oI&Jxe*r)Yk};-ya50(7@~!#z_0?N4TTb5S}kg{OkSp?)1iRqKs*eQ37^99P!s}88zRv}p~d|+<#u$+{q1;xMne3(we;llb#4Fdo7+ZC-fqgxIit&U?U@^<ze{e;w|(s@_iC%GGaaYqvhy!{dg4fg+-IA-+>h*>zV0$T(baQT`?jrJbKb_vFqOL-d#B0XF55R}zpQQdx7=4|xXmqX$g23bi<tlEEApwVt;ElUD|Z=gmTSzcH%rx-w-smhRPq_F-^O|*(TR|lh)7LlfIo)E;JF~GW@31wkzdb?RonDRR4!ZU6E&AwsG$ZcH7n!eq;nEV8IW;I!^oa0XXY~*{1_U4fDTZ5Aw>uopqgc*MifALyF@x|MxqgX3{gl(NG2(P>N-?bZ_U2@nFuU45-4~`5V4{D&*}Tl%j%k{Z*yzao7?Jlb)D|tz5#+zLQ*&uOQsuJ5;VFAO}?O70M!}iRyQKmC^uP%3Iw8AmW`>USk-8$Nk)054>ORU%21LezE-<8t@h)Y#V7jBcsyRrpT+NyNw(Hf%U!9pR6`~~c^VlWnFt;k4c1uIOo@9uRxPgGxwoyegD3_1$he$FnU>K25CHU{$&9xeN|uPXJNFRk8XdFs?pp&x^fMM%ZtCtkJJFkS%<tL!-s-shJFGfKTf63s9lC#;o!for=Ek@{dw09-_PcS`IXeqM8C_n8M!pR7;h`A`SxZvs01-{oXS!I;dTuEOD->27s8G<*)C8N%RxV`O_}X1AwbZW*QIez+wZ4@4%uP#;MlIKzc$BI1no9N3#AF{&@k)lZddg^cQkg~|)%^K<aH9(wUC8QzlP(#YHXoDb=W|hNGa9;<Qk_#~VKKv0d_JqOZ-gx@Qd+2mQJ4!94~`lw02vih(uH?<lE%^#6A?<w(gg>SS}B@0fdzlVpU<ZQvsfgN1e2O2Nk)Ny-~s`8>OpQcZ@_3Y(!2>DpvDu>TWcl4!G?h>>B2@!t<gk+Vxb;1n;bxJ7)XYJv@m+SQxs^KxF}$N<v}<!V8^7af&z)+A{ya{NGK&9i;oEjr4|NJ;&m(|pm<mVGdW?u5hfQC7bx=4LC|aB!TBg<;Lt?Sw1#l32uorDgS}5))I_4-c|mhSRy+nq!w_~RQ?!FX=%EhvuCMaHChmd?r<%>!8f#84H@jxj<h16?0rI%)41ME1Z-3m!n^)UDa8@&uTbqM{;Y@)OiLcuY4WQ4*eUdx!lN<>`NB+)c%yiBwo_w_8vy~UPO9%SJXU7zc9jAd?whmtoN4a@xray3OZ#K=vXuvpjbf{~^=FN#_{;+p8$8B;rt$4DbA9Cr@*1^2mj+x^eYIWS0qNzVLJaRakg#q<vHS-sLF)%P5Fdh&wbSW$@z02=GPslmCV#ROMh6btA=}dGkJc;a}?`YdTJ3U)wf)*7MHxNuvKs31cVpv>q7j#D}(xIb-#fAF;ITjNW7X=J-Dk>-@I298ToX&!Z2@ZvV3rbutI1s^7QLz&ej>>`J(UOTE2TJFHSECprJj(<^Lcp0YB$!t~f&`VlODL4_L@I=D!Qv;e@Lgc6iNy#Whvg-Bcrajr@o<q61vV@!8Ym(_4E!y45{Lve`dEuZfdiEl&tstAV7(Pj$LAtHzo|1f*K2@tVS(<LtubuX!qI9FDOf40p+lh-27{4NBoc3nOd^q*UWm)6&Ga<VLQ2NO0ehOVkfIyuk|LT$_<`>-Jq?lcL?Iy_5^j;CrvV^j)S*7sdm)}@LgGoWP!Vt?7`a#}A|#tk$$K4=NXH1J;&KUzETtrTn2><hdO`>qOU(oJz@mX-7a0c0LPE(Z8OE_v7zc(!0m!(BP(XAbItxS5fmoOh1q92)E;^W!5|)u6umNG@(!wr8MAj3z7(E7)>4Ui=W3P9NpFR3&GQ);R88Ln<%UM4ame-!8u5QUP7q7BinvOY^w=mv-4eI|74${Lj=fS}_pt=YpqH|N-K?KD?VtFl!*Jdq|1+`IYZ5}vy@E!&tLp*PlFb~P2gq38xlF{=RDTSz6SQb)ANl8X+ri{cuA@$&a0|yI(fh=8kl1RXZhe9BrM6J(9=#4_E5gvyKLL?H29*GEqrKGg5tkHt|1If>3<U~o$HrTPA=~A{Ce$dO;vi13Bl%mwur$UJVUx-G=v;2HMA7_g{-6jT&jMdMy44V%F0bvg^1>(pkGuhxsKmv(eYP9kj)iPSE!$O%*#fJw6$@7db20l(kD7zEX$>>92LQpQF7LgE(NNB->*kt)GYDq1N<FRn4+^ncj04WAIu(GmNR8*D<1xCT*1f&^Nr^$zg*}I@pWMmq}$ezZGO!`Xc!dGoAbe<(sW~0j(I@B~_Ex7P9sfA-T66Qg2Q165IaIF<mBo+>!krNTj%B71>d}N9U`8VJtSR^f%->Bm$2Vj=6%trb2NIc$2XXH}-0n=k>#~#BZJ@!V=l%)%8Y*T!~@YMRKC6O<sL76U(riY!br)#OY?Dk#0i84WP5G_$=lR5z8X-rm4PeWp|NS4Y6=rMUPkoQ=MMn;5*%E{~Eko*+}C5^6@l`QKs@<v83pB<QwSso>+2BQxO4JvCjSg}kV(7FH#q5opXQdtI$<z}^Z+np|P`MtAwAKR)rZ?2tsc2j(3jM&_=*)@7PhuAm0anp7!oww^IFEg&T#FqRk7qy{w!%kgB=4ZXK@jLBx>rL6yp(3)cOZMID?fh&{*Pm{a)f;P5c8%;@Q{Hr~S@E%Zv3>1I<;Kt7n)BE9HtbYq^>5uz=2TR5{o1<yzsqe7^|RaIZbMve>YU5j^wquoH-BuZuIg6X*7}>Zow~)Q-T1rsn9Lm6^}6rBL&RUzZ|>YGy7#{BI_=%%_Ll0(tLyu&cl~`aT^qWi+qP-W^?UMSCVO4h&*aA5+<#HGAK$TEOKoiUi<qt(FW2l$EXG7e3TVLzp)P-0hwIDV=*x?)@p3wLM%Q$@{GaZ8+jhEZ?d{)om($UkJLG=v?bf<IyUo-@=bUrt?_9%Vx9<229k#~WGV>GFCAwqlm!o@A$Gh+GI8R4McW4K@hr>NKi>9d^93c-iV}u1ZJMVX|V)wh(WM9s?`)l*+vTHZ9@+N0)YwTRNSKl{RTbZ|={jnSR>#Ebw$JNH%c%8l5Z*$C4Mn>1+NzCWygm8v1^c!iix^<zcp6t?fGD7iqPzZHHmyRNAxGe9((#^lQJ89ehs_OpTw=uH&j$`{$Wo70we5kS%@#V^L>bbJAH44Y=EnPC)&(_k{9kO<RZLPCgPS{umqlF-Yv6vXcjMh_Y;&|**W1h_gm;tCXbt}D$2mk;e08?@pAR3TIL_&!;4x>B_KSbk85y;PjqW~?Gsdy5?Aj}wpfB^(%fMh^|1O!_F4fw)>#+tzqdPoOx-q@KFq{Yz|r*wuAwzId!L(riMn<Q@Jtzdx4LZ{w~uXoqW=r4$r{huSy6eu_WY(lcUdW1sQ=tRxT9P<J?gr}8<F#3W~NQ!bMAl&eY9~)pxVinfgj3jaA*ofyn7VqQ)0OQh+v5VARN_HY3JTS-Q9cQD2P%O7JUlvpk|M{lxHCEHE8xL$oo12jl_cZ8bF8-4cPh5+}nVKlY$p*S<zDj-na$@od5<phH?)5Gmf_2_V7%Ky<)xiRYs|va7FYFx=6bTSRX7YM(WBRHAxgfW{3Cmr>9uXEd(bCCiCOrv*3vwHFQ(8scbn1Q1r29o5GQ@s#LEgI(I|9Do{}{?+P|!TuJ%jWagWT0V8w{DC-!M?|!Kf7SC`0VdIN)aFpR;430Y;1%D(Fg*mN%X8WcNJVitkIHU(ABW6-Y?Dy1OqaMGq}$Ya&O(AfrV5+L5%UCww9Hb&4CNAh@9fK$WW=lKtjR{ML#FpH_BykWtd6x-3!qe^~i++Dk+Yi9lO77^H}^t`oDB^2O}LRNDhU1qc>yNhdincn}+*0X`KtlaA2AJFE-bH!4J=^G*d6=p<n6+YMfP-Q*&6p+Fh(;MMpSebJMh%hABOwiA~%bN?pH_|`26{Dl?gRo7rY3X997cV+=(i8palrHb{+vwaS9kCnCwECKrq9|L`-z&DUkupDSrxf&+xQT}1!ejiqXJXYQ*(*foXFu({oPW3olh2>U24xE0sW}>XtEHZ!))PX)V5JiENSd_Le51OXBwK;bDYCusqR;H7~C<sa-j~-t$&q7*7rU;R8NWhE(?+0d&i}5Wb3C_~p;vX@jNP&~Zue$Yvck$JpPR^k*pw>(Kt4o?x8NsHylqFeGt6>Ok66F=oG?;}OoU{Q!;<cs28P6}t#eBquBTd*4mL&b|MB(jvWAmU|zuSv>J{ZBG`--4RHSgthN7FmWJ`;y`VZJyL%7_@X7#x;X57K?c1vIP=NaB~ki@p(k^CWkD%8oW@g<zLf?I7D)Pw_!%5fk24qm9dV!0M&5TB!?IeKtRlYL;11YCiI<u7;s`gNZGLXri!}Ljz*~!W;nz6H4YmZ3lBo!)kWUiL!x&YgUlme}!QwQLVUQXJ}%+3GwugZK638($E3nY$p1?k-=#M@)3TqMNQ(Vg@On%iFiwFx<h~Ndk~|@G)DlpF_|l%l^s>_he0B-NJga6jY=Q}XCFXq)WX2)L%vAN8@9u%P_3&D|2-W3$PMp9HU7j&G{IYWXc8)N(q~ie<sr?}y}R~gU)<|~Cdi2+Eq?0#tm=FD<fuEKFVCHNCNz;62Q9ZU;7&}_HNoj+_!3X^`M&LDg-1aDdaBzTn#Lqg{-zA7c-HW}C`Bbv)9Q>VL+uC1)?A{{gaqjQ6Sws(j(w4d0E43Yu}fc{3#cRbSmDtsx0Q_vGw+lDONRD;!to{~KuKCQk5oEoI0|X9RQ`V5Qfzbn!~O(s{@f)N<|wX)m$kcmHpv0ThUA)ZP;lWu@xAF;>D=gZWf4macMxv92U#hF=#TXa=)?v1yge;D%>4{|nab^#9WeF|9B2f4wP=yP?e1HN*<sseX4!)RuFMFlG#IW<(itnq^&7vKJ?U@rS}y@OPJAVl>GcY|p2XX1Q;K7?_DrlwP$H2MbpD6Kz8hRJ94Q<J1o{6YzZPIf#IfJ<j7ETxYj*P%3Gf6<!6V%waph2o4_&n*&g4CKSpE(O_l2>lsWCy)Ke^<aT4QP@X9#SGJYfNa#ptjcQp8QDM#<g(06m{t!(l*2D$z<SbcbABmUzkL-V$x<Nx%x#|8tD8?g+ok&H`Debg{D5yTS+9c-tT~A+cwfxXq7oKp9z~_(~?G?Wi0`5=yp{Q6sU3<b)iHhfSIWa0<qP+0YLQjLIZ;wjj=n;R+H#;_4tl?)Io2@73p5B*v^F^^t{t8+@tXlzldoX2urYVw&M1aunA)`e#Hrk<oETl?jR2RL-vY03=NtLgbIkO}Zh?;>2<WehA5;rf_{Epyk_0gh#RIrB9VZ!U|BJW2rw!W#=_X9z>Qp8O+rFD;r-iM>KW;)o?$Dgnwq&PVUOV^A^nsd)Trm!Hb*ftxmj3l0DGbCX*x$2W$A{8aTKT5Y;%BYFIcgtzC9RMj_lrFqBjWcy*&oX1_(!+Lb%6=z4pH>AJoTGp>|t+2Nso`!|YY@{cn~f;xmoqbTa|Zqu_dXS}v3-8Jm8gT287Jt^erL&(tLaGin1CUMmE^eW0pd}A+VT1oJ=z$6)FaK=a~VZsOmM?O>g3wRXdL?60+jUa2{3xEcUk_=Rd8@OUCyou1I$o6pLitZ$rCPKy5(ZCLPYqFJlHrUf<-(b!7&-knPwv5B3eZAIHv4T*svn!DRZ(xly9(-vMUsm;6G98IeghTm$lov=`T%%mDfSOo@hBW2At{Du(3S2im@_*{ZPqZ29=z@1_YSW{-y|B~x&*kEUfCKgT(yUcwAUYJ^NS=BMvG$_J2!NgKTEW<rvHBoB%z{rgSs<2KNTUF$!&zQdheM5PvtG7K=pz3~e*m%|Z#q3MwG9&Pox&6w8d7N9wyy+4EBeFPR3bnV`M#n&3mT_m3rC(P8-&%^U;0a#E32dPC*Zt+-QBQdK}(iN$OInD57dDHirkORBoSo177qQ3soe=7st*6H<55T4r*@mGv5$L&b(?(C&|2ais_KA|_e8tKH9I2|4+FudTm*Td*MYFv^5bKKbw5-CZ%|^3NI+p#ZZY<a<z5D)93D`3e@2u`*d|td*)O65SV6TUVmgQY6;WI8et+AQ_nS5VF!tU<O|EP}$mtF#<FCu)j+ORg2rC*p%{AAr-W2{asL-|$YUV@<u(6xQpWe`t`~ijm>;pm0Ej~bkV8850v;VWepIcPRq9}?JF5Q#3z*Z}!IX}v97)%Q6n_-P7CgS9zMYP%|F5!}G&*WN&XX-`Q?#lJemmaEB(QZ2@#DKW<i&l(^jfQL+y`-W3?UriC7UEAY^nKK&bj@K}z5E=cMxxHLg!273U(b+UwX!Q8#zDon)tyd?18ESX<Df!&cs24DlxeVE12u$QT+qa_nOM#zA?CI~;4Y{K=8af097v3NNCX#lrA4r3XRr-p2DCC{7j2E9UpmEqP6CkuJx5jGS|OJ~Xuut_+(*%pp&71HC0OSnZ?}C?q&e6e+$TM4i`Kb)qB*a42O_~((FqP47iYVvvo6dW?d6HcQ#dp3+lnmHqvMXOqPD4^3H`{{3nO?yvQ<P(`lfLZTSSZQq>4xLiE!!x_%YR4^UU&0Uyw0Sy3Hq0f;YlJKPAhdQb6k5LY8z$8%XHr1XClqn8&Ne`?yt2Wg0B9*7Qn`7^(rBQ^wsd5JhXBJnMrsb$~ad#1x6})-}N3K$-5KsRijpSzF_~o^*FvPOy8J-gRV0H|hH(gi8kK{5F5t_wW}Hln~GnLnXi%QFnx@GT9I>80gI;n+hZ!=q|}WEV6U=iqm{I+C*bXK|vM9yP~#7%|O>krci`K)o^QGd(g{aBCiv4%&=OTyCvyJMLG5tb?>N)syL#9)AED^Tv;|gcxn(4LD$LEX{9RI3)QTS2ctkt(TqR+l4E}FtVk!+vsKX4oFg<DJmUFRgt}7Cqa!LmRS}0V*SSSD@^qDU9Ru}df(A9PIE3l60Wp_7=t@*#zK<`CG3I%@dXea8f+;k#mgkB*)6O&(fBY$l#dF$_`<XGns{RDoodL@R0t;~j!0uO;$8*vZ-0R>VntU);3Xb7+z*KVpLA;~wU^{8<cs@zLMC5<!>CoU5&_3adGd_x(D^_F+WI&ROSmp%8v@2COn1l>{ixzO!rAOs|Z(t+X{Pp?;q*KLmLKhz{K0LJxxsy`A@@$6#1XJkTsXn&39*jZmo**m|cS?LRqEf_2XOYsS=UA|;ibS|oGyF`;gaRNLAG4{x(IG(9^}@S&a(<Yl4c}j|fx^>UBsD}-7hpEG?V7x(4kQOW!Nz32^+cP!*jQ4P6T>+fT~P>RVLC+jzL?F@jFQ^%8(}(f9|pPi=XO<yR~YA!K*5w9E~Je_CDs#o;$aK$v}ms%Nt+!kotM(p1*DAo)n*vngJ&}p_TcC4lP|VYmr4L-?2}+_8=5Jpe~BX!@+nCAq?Ns%4?7MRgybRZRK#i*_|59=;eiXt>@cBgLAt;a)SB1FW+&gzvUet*4uwR20lV(0bz_duvc&GVi3OE1?-;aTQqHWhhs=b%xy2DxE(#;(o8{Wu?%M9NrHSc3o<7}FN8R+cdElcfPn~K=BuE>*)1c2RpDvwT8rstxS!m>FiIs)bS&)$jl_^WW%@VUZL!+Arme{=kJ~^IrbT?;|#&y=Ti%#T(DPC0{ppsVMmsJF&3#k*(+1lriK(;l&4WYkRdu(EE&T|3nX)XteiN34fp7dR6t5V^f;!f55>kWCiF7V9AqQW6)avQ1Yed9a1Xn0a$o~i9-{2ooUf(>~*-D|cMkPq!J$?b7vAL^lvr=>@CLoHJ2PLFZWC0wvdIFWg9#dkI!N>)rHUiLpJ*U}v?r!_~$&_sYB(YMjQdJMYCPuX#PvnEPhv%QZm!>|%t1iUdL#u6CvP`z4=YV7IhW5@9MV$|dGzi!cRdXPZfQ!5|S{5aJz&(pRs1&!%k{?&TOuii=#_5H~ebrlqsQ#Bj2Rh>!bG23}_4|zLw$L-X7yRCb19&Sj`=oP<goD?i4*v7vToo~;y({knYA>|qKUrniR=;^&kPrF#8z9h{+3__>aBS;^9ne>0_dsAv88|Urrv*N70B&SFvb#g$wq`*y|Iy$MOu4&<!3p!nQK~9e6R;z$r#FQ`nb@>dMu*?=bwRx17e+2=}$s&meT1W&hBQLlusxQLW@jMs664*`-oPMhva;hmc&hxE<RD`8cwus~_EE?TB$TfA+UTBZ>N@62d60oEI0x36XtT_}2*AlOf^8dJp5K05aiPM~b6A;Cr!e|0PVXx=0pGs|L_}Ke%VF4)sI;byFz^6JVopqHVRfa^iYEG<6(PEGavO1gYqADo<^pv<kD1RrY--MHy95or;TMechwUU9la3ipQGzwbtP%lIP4_a5{h`0d5B8GaL*HpgUbsf(pgkyt$0*4A-bf6VJ+zh>`^t@x~no9fKC0;SiLz=M@f2NK*x+REee;hK*tzXnbT#CjXtV=nV%7>lDG`?qf@;R!1$Jf8JuAJyp->B1ysw0JoKP|(q^0S845{vK`&_Cn11loP+Wg%DGYv(X)pD~+oi;ouYxuq?nQISuP9AKjeWt`kY-sd<{vTa@_EP5U+C~ne6gK<r;<gC*jIAn5hw;AHw6z6_0gHePd%wxpNrlxfO{<bq&`k7dYr2jT-d3eaaCZ8}6n`^OPA8>bx&eNe=eW&!7oLK;NCIN#5d=Ig?@9a^|pym*kZGM9$<W)-e*vq|GV8Z%z72>(g20TW3%OQ3{)@-GvJ7N%giVfdaA5!SQH!HIG8UfzD1JW+bbBArZpp4EK=<g~nIH8KTkxQV8Trn|>i%;vX8-8q$xTZr2C+}K@+1<K}0S_l1ls-cx?gl|-=C`K&0(MN5*%iU^H1m4%{r<;uCKE>D%ZeCpixj0q{oGQKn>YXlgm<k8Q#CQ^YK1|R%C<ZHLy$Q<$x~(@&B=QGsC;W0I(3266;|ogsvyEE;>uzLk{=id=7fdJ>8KosBEJ$sZs~Y&CFx<#5>ab@>Zpfta(huo_)0hGGf+h7o?ul@{_G@G#eA%ZFFphcX}&W%VFys$v8XqZ4PK@cViz;jTbSGNL|_XLYzn>}r{2&?y0du(Am_`REKKEEPh5Y42vkDe#O@(;%970kb`Va`>oVys&Z0)3LJTx)ph^JsZp`FoKb=M>c&=8ZeLR_ATWFtI0KD>W9d1ty?6AL8AdMq|+_|$?OF-x`x=w02L|1Bf_?0~GUeb<XQ;pc2t}@*r`J=_U9A`#mKp~3330TOoX_T;D5&3+?Hqo9@8kCNmi@V~?L`*QYZn|6kKqd~}WV~eXW<}EALFFW8j0)0`R|v(+z4nvr2d7N2?;Cm)f|Z%7bMGZuX_y<F6bNV`b;Chw@)<^2HE1qo`*f&g%X0Ps{~|soI0~%5OaMv4?8J_io&rm9$nmp*aoN_A_pQFsJi=;%mqd_!J8cpc)wG3c2axVcqDaJ-@m+frUzn{9__Uxn7^E}@Zq@tSx$2Kb9eOwc|ET4vus=~MGUB)eygWSDV4`Hpl-yd5135)&2noMeVh-9*8{{U$JG21yQ>uP3P7Fc-k{(#`u;dVfN?2QlBw}-Cipv`H>Oo#|QIHAPZ3vZeBz>#WWjN4Ke#qvn=8Ht1^m}bgGwBp*HZ<9;vdING7OPJwrE@<P^5qmI_J-P7weWwUA1izvg%Y|*H^qp2jS&jc;@fxn81i6U#Nk?J%gX)$9n@csC`_&4E>A=(804%0IO`@Auu#H-ISmMHR}(sT0(X{6UtAS339QQDI@HsoKyc1a5{OV3?B#n(9X_viG3=j7-S}2_Jut^)=wY=4_>U-PF{eHAQr;a5@lU3p^iBoAK)O&CK<gK4yct$Jw|3zU3L(@%yD8y9a$ivbTVqxwlp6`Fosb|4RQt}*7ya18^lGRjNf^mm3y~+_eV$4d0c}=#V0ELPB&GD!(O5kJJ;a*_QnMswjNfjEBvl}ge~q_5S>Z(#LTE>KFl_~9%+Wdt97O1X_z#O490ca`1oAXj%dU<r_hDodl4+-IjF&}di&Iw51~FC@YUaUY@SuV+@TCA$F^b?Wy_^MXO~NIb2a99yN};a<ySSzD!RDahS~B^=g5*J5`NAf_>hoW^9-0yEK6HQ}VIEOrR89_$#k_uG@o+jue(vFf#l?13*E7<LB^Fhu?inwvFEbVgZ~$E45tnBLS0_jDr40bAEWGf9N4_K_8cz}auqoMqbZfvZcd`z^61MRIB(REk@>x`X=OPdbinW*fhC7xXmdw&H8b832YZ7w9_=LRBufJ<G@8>s?L9QzRexLq|PnB@F_h}(Bp&8G<SREL18mgQKAVJg+t3^F9u^|9&5oWIH-`((N_3{1iv*S!%o>Dy83smOlazy_BzsjSsn*X=<+YwlDUmd)FM*cqrIw`BDkstn#Pg2;CmQt(-&GC*=A^Q)O>-Z~;3;kwXIdgA91b77giZlg5ZTO#6ol7^rd{Z&-$i*vJbVXzc;GCb=*zT-GpixG=prhDQ<yji_m+A;?(x0y4MStJ+R!-yD#~Dlu+9b*ELArD^K?A_(&k>qIl$JeV^*&jH5Y+Q{NPd&$0nrt70R)P<tw55Ya=%|lJB88`Gd7=@;#cpa4_{LJC^T6$>?^^1o+LiI0hgH$&sU?EpFsK%N$fQllaqSZQD5n#c0@hz?Oh59d0s2<#m->FYx1(&^LQ=BB(s)4&M^CY43GnA8MD4>Y+CP<%R>(`)tJ#_ku$2+pMt@x=^RifK?kv<P1s0_cWpA#zv*A^-3>0SB-Dp!X#AL>d_&0_Nkp#-jGT`{7k$ky8{7)7Ht>yALMi^1-n~$Ys$BJp>j<1}+#awPa}V*NDP8p`DNK@MsN;uC7D0M}`6!Fr;K*E+5IXGw?ny>p<2zMM)M|`4!RAiKho6cML;N261{NXy9I0Nm+7jphKHb*DyXW|Tw8FyWN^Cn+=l`QmgcCreo^N5%*N@B$RE056Zb6pd-eZww{EO^D(eZNAgT&pS1QH+jZDdYt?+*}wHHi-+wCB#&-Y>Tl<Q@EKn?30P4fVRX4LU+gOZi+@8+6%vQOT$91S}kC2J(rYQ703tLC@JbBRi-^D1$MyeZm+X9Psxb7m_<92;2yC%dH+2Xi?{_Oy`?jU1yLDfZ3mXK33hz^4wG{ZOvHay!#7?plx{oY2i+nWYaT<w`eoj1v6%X&~jYV#-V6i;PeYtm~(A?Y-eC+TJXg%wi#>2r%)M$*4{sJMF#GEEC9u1j#~h)`i|HXt7icmj(Ps4s5yi(>zaO7j5MjebO3*>qmNJD_4z^vXU`?Jw9XI=f`AB>lWSn4Ike)12gRUl`9abr+B~YHn8Wq<NcJZKpt(OV@dPG4o)l2y5?@;}M#-reuHUz9-e##-{Sxy4(Ugh~N79+7L+SjVk;sP${}fwDwSnO`?S4X3YT-57pOZA@9y`Y-bDe`Mob5Klza3So?SmL4!lI6r&xQabUo=|yt#qNw7O<SC=7EU10Rv#E7k7T4RX|y#ssg`0*ogE&+>sAxu^0KuDf~A0VxvTUv_mB40OXJXvuS6`3_=xR{m}U(IZFJyb_bm+6WQTIh`JkGPPsuVa6~;2kfK@u?l!*}6`Yl4X<5Rug%N>r8AMD^t)6W7^W17TtrCk{&}`NjwNKK4Xf@kM$Z-<|Pj^EehmN*}LFE|kb6*Hsqpn}vk_wlH0n%@cjY!-7bPbeC$o^3Q*XI+Y1fcv|-n=73BT4{dnt{^dfqY=8r^84z@}wsbqgBh?9*WitC-u4B2lV1(d-Sl{bc;pSZP;6tfl$d>C@^`I;%F(|r&wr(DJ174zZt-ZJd>T-FfUw)KKzoZn5cRyWS@+_!5ODhmuk-;dpasG&q0y#I%$6NaV(d_%eCVdmCvQVm-Iy^l1&<z`jsk6(hKJu(~Kq>+IChg7dhJ9z85!j>7HxsKefQ;NnZDuYX=1t4@kGRiu#_+Q-=Gf8o6#5Z{t62&H(ac1J>5hf#G8gd%w_(Jy9}0n@{j_h&U?qkKyE+gE}@_l+_``OhIo~5w~&Vh=@WPuc$H%AeX42)f>H=^SzNaR@c;ax!RVyLBfK@4Sn(q)Nd}69;*LFIX{dJ#C1?1jkl0+h=&IA%wm=k`_I=ozzx-hBO*-6>i1A<WgeJjFnVFyVI6ZUOKJs$UAR8ofLj~D=K;a0-2aJt1?11&1C^B*<C#!9Y$sV_>vSh{j@kQHg3u@;5Bd!Yi4`Lp2W94{t~I3R$VhRXO0i2oS+};S6WnDxm0lfdkJ%r+ddL7N4e!Q9aw75g83!mdY<C$Nkbd3vx%B?D7LVpx<px`wQ5PALd@DL(gbz!~uvKnGpLUfIlvdlB5M+wYV3}1|0sO{do)ha?^VPBoKsz!@YXm^JCT1Q=w(YCtVKgp7$Zct$hvDj!#_Tm&?SxTf;`^hfPGPG0Cze;kTe4DO3|qiC8o}g#cpc%3ZN{*cU(5&5v^7Uq{1?LNx%M3xiA8D(*SHVI0)z!(lxhL9mN@t<fLARh@DTGR?p@A;@i?@TEHHd9pn0U|K1vJ&tYTp@pdl=3zO?ohD&iQ4j)WI`k)zID<0GX)1RTw*zm2s&P3d0U`1aS`jHRmGPMa;;9ve3uRpigfc+^w+pWj^7gJNMy_PexsC@`YL8~a@>2I&MkrbR6o>9)EcQ8@u|ycS6o7p)?ZPJ`_YPe;-edIKQKitM(Q-iIcTi`hR-Ac)O-5Z=u(YPLdB5GO=%Z85(NkDB9lEG^u(cQBntY|!%~04fJRQ7ueblP3daBLWwCQ&&bX?N6(t7V;m|zgyB*|D$~$iO~{Idz$o@LD##BT#Pm@NMouB-h;;i?hDMXZrq*xh(vzW&Ajfr4x&fMD&MR!XLsPBTUVk88E&({X;$jjG!TfQOX|seG`d4Yx<xzC;4P_%hjPhkf^AwuT2+@&2)jo-Kyz8El0_nqF3iSxLF%Oew;H14UYC?N9pncpP|R9`-d5+O+^v^&zW>+>XUY%-Sr*18l~=?ES(||juCn$M6^0%T|7ZH`YPg-%t6kovhMyu#qS)EEK;g$iRHkiLHka(4e<;IGLsW7GcG89*A<iU+2H`i2g(T^hb;>LHzNYm4q2xpe9U$oS5@_=?5MC3Q{)5^><RI#at1qqF^4$j!`ol|Sf#Q5%bIOTjTtK;4XutnsMojYItNSR@xVKp34a4{sW&ulB$f~f_gs8tT7LF1v3y0%o3kMF+OW9gD*nW%iHwu0F8?KK%LdV@Y+Nv;C5L<kZ9Dt+fy#P2`oJ0z`oXqUeV*X395ptpX4JZ<+XplKZ%)Xcn<R`4V@C@AZh3W>RISwG&c47rsp<w35GU_GI724XU=;Sr$!A~p+ssBl>mzYly@~<SC5r~$j;|tA89!ySflZ<7-<VmvT$*_jjEVId)&XLi%7+e;&E`v2MQ&?m^lj&Cf5sW9++u$7M)9Zh{2W-zlN`!XCSHzr@<X`i$dxFsDol!w~KMn6vJIoJ>*Q+9vmfEqjsGk@dQhA!XJO@n0&DP1&QEyb3Pe<)Df+Z#KBoMt%hkzdEN@V25cZO`OIb{~sd>vW@fPU->e1anE|AKn6>K3hCS}d>rwWoa7w#fMNweY0IV`wG_K`>r)PTUHwPA2|qhADYHc`g*o%qW?;^-?h}A;e?!+$KK#-i}WL4Rz2e;h;XwT_v~3Z8j1mcyiuXn>P;0<==v&O_*_~vFTH{ix^G(W^0vms1qD4bYK3i)B=qzUMi2njHH{A1C)5FG&iiw+lW{(vAn5-C^G6O4jQ7AONy(@Jkaz?B&_XBRwwNH!g@i@MsO9*WYbG(P=|`UMnOl2>L+oKU!o0ZX^6!P8?oi<=siH~EYe9#bdp?RL=0X09-O)9glV|iztu5~(<1p=Z_@25d0=!rLM_kGqvG@5ZS`G=!9jA1N2F(%!e&6;Wl?DJ)ug_l5;Njf+0WabTW*6_?X1UTW7yv$yo~~Lxl#5OdUJq1X(ZrRS2_KA`$b<h^;m<E&dC1ht%Dlr=FuI2nJ`s#8SA2i5(InbM+rgWXEU&6^Z`s>K$e6r46RI(d>hPvK&T~MKh4B67ZhF*1<Z~~LX=)&lCaD}g?7jCiWuCeI<oc*OgDieGE^Fr4*W8}ZrsD?ApJKe<37vmVr3Ho6^kA@zDV}z7Xn2~?Fab0P&xO4MF0MBzsJ7N(?#^&h%kE3BFipS-zrakFw8S2L2b6r*pL(?a<GBtOP|A4=NpDI{5U#sru>G<XxbSxqUynzbPxkyrV_tiR`-C4qa4|l%oD}o7*e|1n^(=ouGY@YNPmDKWlN``k&|XsE8tQ@C3&A%q&-o2%x8{jfk{)KTfT>h{%dij(oQ#|4J7CPK-XfxFFDspCmY^OnujdvEpgmV9&`y0pDz;Rqa5yI964?Y762du!^gOL-^zC?EGXdo4CE`e5y@>}t-Jr&kxqgAJ(B@o8AlbgFfB&tn(|%i8>t=3l(^2b7?=`EQc7r(;>vZa8m{K^k@p!9u`lL-8YoxfRlV*<GAhZZ3n>#ZemufzbXQgUWM@hrP17Gq>dQ~CT0xq%vs`o6?Rm(?0ZRl1+}f$um(ZNcbLfDuA_*6sBykH+oj)qb$In41hWZR_oJo}qd*YC$U8&(+RO7Bn6(hO(hoBo)h%zD#r$+ps!BC=wVTg`|VM4Z@WjSeSrNi*EX!H}`DT@}5pHu##jIGHF@UOses5TVj=2F5=juvM)(6g%ow!pCpvHF08gU~Rm&I%{U!_tcw;wWtXx~rg^5;(ZJGdRSGDMxTk?>!-x!=X&)L&S~g<7q)u*a!)S=H(C52_66z=ZI7|xiyIcZmyfGjtYd~lfIg(-g3tiKYW7E*rJwEii{7fSq<m}XUoA+OTUXkn8buItt}+sG#}Hay!8vequGvub(^(EzU-5gow0<)d;k3H2HJmIDFCy>`k{%<Tg5?-qc%7<j%}%fQsVbrc3@RLNFJ#o7g*UKJ)3Oa21YMvFy9HzVdmLKhZgH$ZEv4~5s@T5MMfwC=}Lw=8g|JigA6o9(%ERiX^y~Ct_%;CC-8_XBLnya;M&yp3cT-Az1Uk60?YIv?nz|7e}cqOpwJy-#tu9d5q)n9jT<+X;M%FleF(ME`>w0YZo*FyrVI5bOb`+qsEOi@KwEtWYXav!dB7T<-}8$^rH(lM{eO3n4)aBzY}+9hxP@;*R@b{LWWlq)Bl(?dB{6vUI%-nUH4GYp-4S1bgho0-{XyXbg9g2=413C522bd1n#Ge&OIQhUH-3QDu$N0f1SVM&^`&?KcBuYJQrAjud!0^803HJWyWuMEkwd~Qik=?Q-LE@>PX)ox-2)SsxkF~I6J1t=j3*4r{oj*w)8jjuNk|<^bPK(I70zxtC}<LRQX}mW892>g#nz%E4J$cXhn*QDLDN1%G0`5Y#Vj_YO7G}kAy+5f(C-WrGa}T3jUBfRF-O1!h3n`sEv<e6w@MmRKYQ#LsbAlEVDmy|{lYU}@8@he;ft6m;F@Skm|$;uW#mT`GvJwb!Uxb3dQUJo+w|4&0$(iPBbu`z-P-VJq$c|atY%KAJ~C<)Y)9bSTB-w40kbEfDJ>Sk`iiaARBD8}9+A}f$=SK4(%-&ytKnf*3O@MyUWZEbiq_mA4iI5AA-+`IanD;nDr%pL#im1m7c8+B?@SXYlI?F8(>*M^XvyxtYk>$k7$WoL@h!~<mSqgVDG(ZCt-fq?w}ssu{6$5bpyD}_+y=-;FbMBXdM7fJvR2=askQjk=gd}Yot}W;)&<`<Ic^g7p29ein-rQSAmgmacO?fAs6O{~Xx-uuQh%s!R9Tv0<~l=e-J!y@-llD$SV725CS{gU{;NS_9EfmVbq%M+)sSSpW{{c7v73g7*xD_SpeJhE*$_1w8MX<$L_&RmHU_P7LfZnHxCaGX_d=hpHCQ@{EGdvQ<2Ff#v@KbqP%@!3Lhzl;J=HzO+o!(7yaOe<&lkLRP2wi!5j5Ifx!J2B<r{jVmw>-J+}xMm9(Hu;iFbRpemD+Xt_d+|Ty7~U?}+9GwY1LAQ53f6bky7M0o1U`qt4Yai#!757+aAJ1;+_hasgiNmqk|^zdX&gVJ2?Kt{nqj*~DdH#X2c7of@G2lw0tXyi_9^_%l<zOA#dPI8PT)Nh<3w8&NO|@DG8Ks1H+$kSr#6_Wl;|CxahsN5LUhMKJScOx=No=U$x?#rEQK?nKO}<oKq{1!_Yv#{@olKXnLqW@%JL&J|vsbGA5vfjTY?uI>TKiW_GVP&SJ*AkmyXrw#5=5*^;j#8}GjjxjNx7uWQF#%Z@zm^>YkCX*N_HhXpmbBEAx&iNFQ?;(s+7?XM05te->>+cIAnXqxv5UxqNz$XNEyr}`59%IhSBaqEA3mFQ{A#27nO9&DFVh2eGZ~wt+H17{NVVMLRM_XBd=d)6Ku86>vCLC)XIDXq_*=LQ@?_Kd1WZ4`JXr4GpDZ!ThzJuwdTlw#-^ae5Ajb*7Idr3wmkzxWo_wLCxy~_1divJ6ggqKPQAKg?DYB)^Ocuu0OL0Com*ha#A;mhKVy(ZV0o}kJs0YB8#!#hX;wVMrN--JSB+4>bvpHj6M0)#74nZq}CmV<IZ4=$tfwR&awYyp#oMcs^5f#>AfMx-4Og%_nZ@ti@U@tAQ~f^W7@O?4TxO~4v9<eBXnJ6!~*3#n%<@tdq#<Prtb$jHAD5H!#LLES3#lJ2OGh{inAA+C<8`|gdtW$;o?(MKO>m2gI-x$7w~`=02zLNT>#zqQarsmhe~<3oxb67z+af(KDN#9XNld~T^HmfmDHtLPevu|x7$fu8l2+eR2+Vt_S<=m#bzu5Rmn3@$Mn;Y^?$>0pDz{q_MRj4NoQjmPu0baqT)U}3AWKF;(z%W!N%ctZ^c#1k~lHNqOx%&9DCSZm$U;{Hvl27P<bD9IE*dhedA67?j1NHi4BU!_V?uEs1G@I&^RvGDIduGm5cUvgI=m5d%Qu>th!DG%H8#tb254ld;48fr}C!(LUvr1_7nVcXr<ELus$Lq2f%WMu4_p$5YAsmg#it<=X=9ui7<Dm<RL4%B+`%ODgEg$&+up$7<hR~k{v9{EFm4^*ygD~K|{{N}1S`3FPo%B{7GvlFvZQjCxeTeQq%it&EvAI*<F+!vVM)_$l&M{y#>qU!v_Gab7yGq~vH^GGsZ@{MoRq27NaP2U>K@}Aprqk;ft>r1gqBS{c4Q{daZ`0VMQAGQpLI=vBKuF8GnV7WM&U{`dR2p=q(YBocKoHUt~jJfogFpPcxaeB+D&+Kt$&K>NvuK3p-dUNxn*aANwqztFjJSq>Tpp?<*4Hb{Ys0oF>dSr-mhYt?)V-{t@B8X?aX4b`?*;2qXKm0!S*tg0a2zAKXuT!l|)j5ULAU&|8_S`R2u0EcAFKiu4#VO{AV;L`~cO0>BYw@`&X0iolW>^wC1b9FbD8(-TyOEEVibqBmQVn3wgZ2@6kfFaJog?lZq)B{=guVf0<+o~gPA<o~lyxEhZzq>l6DUgs_#87k!weFn3Ex#92gKv5_&+2|qi5ufB!f!YeZEHy#+>iZaZJ~s+D!2{^7uo@ac~*dmsC%h#<RS{QQ4YILR-Z=-BK&Hk{r_VavOf86)Uyd(J*D%-JFB&>(n${T=lKxoj#~5<B<H*>W)N}N;pIahPNKDC;T2>>tPt)B<f6VX%%`y4|jv7cLo2eW-<11TnQpx1dDACxNbd(f||#5ZVSSCG=zcnF|z|J!6_@tjw0%lgqH3~&ulb3V3m{nNC3qxpalfVttKsCSt^jsS-l=V69rBJUqH9_;HE>W#}$w0Nlnt=kvooT&{g5>V#0+4-Q&HBYDcy&G|X-Rzel#76K-!<xs=f}-bnL)_$fjY##`o5`r4(Y6g8Jo|B#@EN9djeno_^V-YeFo{H3;hQU>WwsZs_L@nCijV&7rNihLblIW?t6ZcD@ESqV6OJPo~yquQoQK~6-#A~i_Fae{d8UpR(yk#vyQfCC2NSVC)juVVRfXe1{4vh5U-BRp??27uvSa>SW1jey?}ArRWlyF`cX6USeajD_JF3|9$FbSi@{E+A<f=UcS56uY@gDXR|VN?flUChrWrpxIAjrX~5Br9);9VpiwjUB#Tqq?s%4!49byI9bTAkF8}c4ahT4$ihBZy^f5+MoPf5WEfPoLc%X!>@XqxgdBk6#g*ZOgx0j_?RV+)fZ8rUMWg`5hNsU&2SSl8L7PYjgB&6Yjevlqxo8IEYn<-#>iQ?Hie<2&Qp&AX1N9hj2W7Mm;v!s_N|ffhAm8-3b^M>Grq9Xo-<AO4SO87Laj!duip0D+cH@(soX#U{2yYGX0|fwWojS@*hxvM?nq0ev4<s-~u_qdb+%{7%)CJ|5kc3bDnpm^szY)`E!<q<AQX{I*{?ivDG|3=MkYAhDDSe-cyP~Zw*^cf-8$`GY-8O9fJ<D%;=XLauH@Oivc9_|1reH=bU_)Y{(X3kQXT_WV1-?vbSh`iCy%fF_deTT6&(9ogkN1|g<B&qM#UqRiU$2l3ji`ER13@+A9!GXc0D9GKzXjcEIJl3UQF4D%cjRZ}uO<8^{*`(Bjmp}JUsXPZ?XNy}7b{MFpaHZzEkZ^(Fu9P(TLcnMwTjX-HHlj_p(qZ`by7yb)7>XvC?vGxaFki<Bi4+ylCfW_)tJ&JXb3B9x9}+uJ&58z=S|w!$YZ#Cs(=|jHs{l<i9b#q6L_a}oUeHO8^XALYN9YW^GV9pNHnQd?xy0xoxE(yPOQiTnkLwnL}b|EheHwIc$8?G^khRcRL@F#>i|W>VTDz<o->{yr-~4)(K7dNwY{18(nU=Mv^gP?ppXAcGebj!$T{0I2w~atwm{|jlV-t6*H`@?>Go9ZVl!xv5#kFDWp^|gA7)?OSKsyf)HKMFc8o8BG~X^>&fx*=BnPM!AaQ+P0iJ_0iMdV~Yqfp3pV-Hf#H;v|pBkhls3pJK=eF8h%;T4#qK=OG@6$n3lu6W_j02)6lFKl^V1KH$4eGME^AF-{-}ff#r;Vqh9jZ^w#!`pa-Ly1zjq@}3DeTjt%PH_)qoK0(9o){MEP&m3Iz0eKxT1IGh$MD4iKQQl*;X{Ap-mr)6cw<;du#^4zZii&`Nl-_QGP`q;L!TU_$GvOw1;|VPcsKwO&q>&kQLq*(@$X$$9Hgha*Y3QB2So1YD^?D{vrViSwTMMf{vcxX5L7)dg#98$eXS6X21cpnoo>ZUL?t$<sVBmq_r{FRA-ZJGt5NH8*NS>Gay{T@IbW%ryb;o#BJD|hcP=$nc$D++RgY=llVC3E&zcuYjt_epgNAiO3eNq*4FeBc8wGxXP8ZHaq-}gEq*q$elR3*i{=rVWt?$|OPz85DsrbP0e5zzY|3SQVQdou1KaeVn?~ivFX!dFI3v!}gGyg7rMs>{Br6#v9^NkWgQC4rDT@izDA^@8Zlq^tm7&a8$yDt#3!dWLI9S&9e#2I)`m@zJM9+ZX=6XB`)UD=K&pZf$pn%jft3j=;K(<iSAe5xQ@>uLe8GoeV?QJ6^H9%loVFD2#TDI<tH-zaluX~=CYDQrMrBP@HGpy1#SrSs-xj!RkQcSk|mBdSo$rqJD_{iwR!uoUO?S~z6M9%;O&*Y^fPn$+2Q<Z2<@9TY*>frj8?Sry2PfIK5fY{mb0Uk;9#rlk6xyt%<_hGA#!_IVv`6Cf>rewEUdNR?1IS>yV-T4>yeU_w{UFe3MOr*0U9kzJ?W2B7o{Wtr>k<7CgsGEcb;^N<wy9BZxC2*c$qFm-?Z1Nh1XA<xQuDbU?nj(WM9(5;Jk{Y72V>Qc`xB+g7uYiu(@+<D56+3bgO0v(E3KITwTs2iVvPQu}x;m4a0;|Kn(fx7uXD(N2$hTyS5B+^13OV^|If#B`BQG%KmTb~%i(OUZ2^1~UXbfwUz0BY|=7=WaT^%0(bhD+9O{JBP%Kuh+*9c^Um>VvWq)s8?s<Tvb21;g#X)f=mgd7#z>=&)OmV6x9R<yLBw&aIwgTS*3*Sm^&L4U)6FsJ0k(N5s=$~u1{#fQ(w$%M6NBMErifC#SugWk##^Fk60u1ZtZ8cRl$JQYhZb<al`U-VnKzM#I~htGO0H|+%hXfPC^{M0NPRgdunx>c<(>+ZUCrMIZQ@G`D_irZwhz`r^o-q0ld6lbv$1(SYW)^+8=pFxos@U_rs$i{&9q0@aYfw&*Uj=(C#Nd+z~Xym=ySoEZBPZIl_>Sow<LdZ|5)Dg086EVSYfjN&$o9)1aLd@%=ruhPxMiO4!onR}u2}CwtS3|}8n>SErP&<yn&pkfps8^xWmJeU~qTYA{n-V}>Cmxfih&7l6roTRErPJJM$PZW4u%&n^LvyI1a%-+-<Ystjvdpod>pZjd&=^{B2`|DX$z68A13-|Ur!LMdTwnQwn6ebl0(97%6IY948~gm>e>?*VVX7Mkc1avRMeQbSwFT-hsBPgw;me<+eXTAoM}q|8q+T9HJQ`b3t=cHRpsQwH&Ts~wTnZMJTjh7jC=yS;1HJUG20P2|5glh7aa*(}Tak4M0%K}r1j-MKz6MDVWRz*A2PJmGDyS4T`6#?fgkRBm5tdfdmt;g`fahKZC%Yurj@NC#ji$HCF&m1>a@<i}1idWW=_0-0@D2F_A$iR_;l2{Yhaq_jl^p!wlv;17aE)YT2nQ0u0(0bQRbZ+^fW;?$aLV306!i`){Tgxcczf}h{!o^j7>qE=8CCL$2MgJ~_0dX6X!qJ6j38Gg#>W!BarzGh^Ss$-G~&<yn>`iq<VMJJ7^k@Zqzu0(=VxQS;R;v&>`J<#hszS0ikU9bQT6Cc_@_|vvC+!Uj9Lxhm)6L=rhDbwC}e`EL%`0@)md5h7!;*3Zn%AqiF$(CXc;%*e!A7gUS0Tx1vtr{+xLXB#y{;Y6|35p6jrCmf>aF%1J*)ZNc=)5Fih<QW2^?4V;c#<kg^cNKle2+BKJX@ANMxKiNP3alqseQvQWS2rR;VZgf12$R#*kUb+U`EAY`)>f!$3|BoIQyV8@d@_CEL!j0wJfykcaVsV5)sGOr;o!E~Kkq!ta)2Ey^`t`F^b9I43NF+N)9Nk06(iF~=RHC3hPlq<&!iGS7u5MY;1&s&F4`bOywYr-Ln{63=dNa|^281o2YKbhwnB2Mk?I7eM2^#wZ38;ZnB8g9CzI0p8@DX6CnO$#SD0&^6dxGc3yRc006u?|tx6@E|&nG%M>?fF~dc@Fq*#(~KPfvFHtS8;nNdFoN|QUBIgIPg4_(BA&MT@5C@k-+dt^l9JO)#%-gj&-;g;VLg>RRyB9q**6n5F(%?pV-AV<Wj+q9xhi1kOL(&R|Oow-AlaxeHPHa3>8!25~B4tLO2D@Vs?$Bj#WUj&DvaC{l?BD6Bit~(_^Bt!3sXHNbI7ucv<lTFmR}W&|`<-piLDg^HF9Kg2+)Hzp<14zQdUj6r?C15)$+NFNk3$Rr4$aTA54PMABZPf~RL4%eLJG0|%dzT!23vZv?D;y1X5%x`Mu9-Pq;&`o`#xc<vG58dv8Ik%S7H)Qca!H`o>tkxx%?jeGmq!PY==(~LnrLTKK@Y^apty-~h7uExKDD?P^UEQ_8EWZK_2`Q)J(Fbdd^3L=dp+mSUPebF2Ql-}UB8VJQIqIS2D9W^)To!e|QeL8Jqngy6rE+VMYIyV{^eRu@RE;=5~^Uumlc3dUT&1-+W(R#%AZC@eDD|xR+Ex_q{&k_dCNlkF@%fBGj>=Xz8FD|9OpbMfTwnVlg$N^i^+$FTd<1Fn+Fn8S?Or9HPw>U~@bDr80Dre;lqEJ*t82B=iLsS64Rlafs0ujjz<jO4)Wj1eB@@5J)<`4`e1*>Fcr{u*tq>e0Y=<P!i&Eb${NK^@2xd6Jas1zVTRSLraKWR)ttu?(Lte@SGJjF;UlT0a<k>hNZVYoLw0W|?N0V54CnPE|X%8`<w!{Tl_y1wZo?OH<|;vTM_9%Lz81a#W)RG(^{MI|(&W7-jwzWUy4s%@##$T7zo>sb?~C_1~BlqxY~oDvFmcD!Ge;;VI)nqrZUMBn@&cOT);t%>G68BUZ;bD}BFUSuh&C@)<?>X~$9w4o#8hc^^8+OY+DQSL2lggG2Kb)!eEV&72Cc^ZQvveQtih%+LtZpzVB>(vN+6vir0gJ8D6RNx98Bo=%@2ok7^)nkhBh?~fS!qo4x_px&`mTxH$DUo`>%?RssAt62bKvGeSACHITT=;cU)>hnRRLNydoUa{;F8o1@$wUZ6tui`?pJIurXf%{poAvP}ksw(stdC=XrRifz%A;dQm}sJpwA;K1njv2$B%KDbIbnMiQdP?0UxTWj;D%(shG8aUcv|kdzdS_ZI3`n`si`f+jVBe0(CCpWQ>y60D9X_2h?V9P<c!E0@66e>{0f&tt_y{w$bYpddTKN!a&4;0(5zk`IIJ{~hPfNHvEt?_l~HRhnYCx!kIK7J4w{9jL?R|j5ygnVuIRQ59VNM_CabIDge1a^m)2R7xr9WKoN^?3gy${_*0ZwI#=4wQ!}XrA)TL3}T&sT`VYSTSMQZufjMVnjJ5e?>OCyuHZjs&)<f*7PEVWKnqjfU0dd`{F&2TN9S=n5y)nKqx!|x=gKehU5^-))jVk$JlbQE2q{>MhBRi}|ij6!UGE<?2DXpW96B1H7%A9O&8e&I<S@4|`pFG3#ibTaK;ty!HaXqg!%-4Uue3{i0B0#%6g_j8mnaaN?eax%3RQL^$9vM}`Fh_J7ojQI>(?T{_P0r@2&E7x+A8_f;VU*let;gB{DsmnA%5z>RY4?9_L65JwQnVHqY5ZXgy@}@TakBKT7A>r;ZmAxu#g?Jd(lFO5rZ*rMwt%!*9UzDC=a<McLigrWsheRP%D=!g`Sr>MUNT#S&G@OvUA!#L?i5lmYy{C<&nIeWGBM{q)pnEEPX3F@i#@)Cq<Wk#N&a6MhEVA-&db;wG4BMDE+@P0w)~u{^6q2%0Lz$X~_aLgYGx9f^5X)(y$!!jC#&IDHGOl+DS5{GOZAP3Dr&N8+Mx^wbET#FhEDo8RGj}bfA&*qbQ+kY*lND7QaZEf@T1_eH)G5{b_4hbZn=S)IeU&+hC!9IajQ`6kHJ=#=M`3qYgyjhr3lW);)0$B14<ZmyLBa$FMyP-$peY3_O~F6`aT!dYKw+rE3PLax5ch&vP{Du=GI*eX2?tb=V8DPu0vHS)8UO<w*Z>Cr1kgZ(0D3_O64a#n?erp_8vV~ni7q4&4K!Q{Uju0`OtHLuERQOp63OZ3nFX;jMWqNuM3?lYgrix~TE>A5k7r@>_~?ysD?&9vE2m<{k21%U)YPh$UPiWQ)XW%VWhOY$3!^>+sdC5WPR+1{y;lySQ>oIIM)Aw!V(NrKiQVOt2=usFQGd(h8Wvfz;>Oz4#6rqyM$Z$Cr(WyGN3@w27X5VNXp1lD>rp&$6jg<XVj3fzRhMDCnizZ9;_Lk1+fgJjDb<O_jEuzBUzS(!G_)e6*t~SQO_CxKj45$GQk<`pN(^HxlyaQ^k`IF_vZA0*5~jYQ6|cp7>hR@KpK6u2s!Ss$*(fFr<>ZTGTBlCQ|24V+iH4}ej1CS@K>#yG0Spw0qF|cHnw%LubVH34h|Gk;m>5PxToO{_hyV;g006-dg#`kF0F_h=EZF%esXvq|@j^7hFlY~BaAZJ(i<En}%;1U6k33zG=>^+%E||j$G;&Y)BYWF#Gdl{vLoJh!E86Vx#^zvxx)uGOBsl^G-1u_W0p#Eeg%4TA?vf@#KM?-|1AJHkA8rm`+74%0t?fG&r|{p|6^g3ZVR9aewlB8#?nU#lP*m8}s-RA|i{;w>f|l|#yX9=q3&ff!yd=!3q6$2>!kPV69@(WsjgHy{x2Z5%!A?y-#AIF`qdBYJHR#jww&XQ!QNNDDK}+dh;ccTWE9&KH>p0_Jd4+{g51SE&0%!;m44>dD`(PPG_{3R})_G3i=-g=G7BEOBjp%7iQ%ptiQBdC0u-CurHDW2gCuus8_X-94t~j^%=(7XT0F6u>K=T~D0HtG&k+Zk*C;XF35?SECW3z6nQEQcP>uCEucwXcc%bB(HGiYN!;E1PkK?DhmQa*yVSjE6ej{oHnp`9#dH%wq+zi>d@T<Ztf2b@CM#|I5rd+UKm%A#*4lDLv%`%qy=Y+dJ;=}GdXmLGA?nKso_$*_i*h^0rHl5sj~dXC-e?*jVbYpyq73%DDBQ-KM8<WzCShKdklI=SSp=1*vQiu9Fpp}4lk3Fi9ybu9yT%eSf#JT6y-eqBv%>i^VhEb1h@-KEm{nI1|H9su#DZzvf|XS+r}x+n5M2d5}akG4-GRJQZpF=Vn+4GmKyb`pM34U#K$aUIFKn@j3TgTAxwca_)NJbM6ji(!L_;+NP5IhmTJV55E*7`C+*^s2!uauBG@plFN+Qjvne#^)df)LiO(8nlfHj%#_W&`1NBL=0;&cKy9OQ>O9=Z4vOjV9jJ4s>ob%c_E6@RIGY^I6q65x?=7mfkF$7NM@mjaQRgnCD~O%oz0ZX08oD`nN2sv?sf7i3c2-VoBRA!DrWlsjuxR^lH}>8;9KgeP)gAnOX8W;Dx6ze^hNRG;oB3sTIo(kbRLT*o~{*wqq`b<AU_71rK?FaMy+Ti-0t}O;>wIQ3_+_?6|-rabEtJ+?!jBQ8hzT8F#4@R!fsr58?dWPc|@n5)(MZko+>XZEo(XO=qenaUSIO3-0m=}HC92(m4k*nPtkUG;EvR}cvqnqCQK5SJf0uT#hPkzbeMRSy*U5|QM(r)3^wl=WCHsSt(flc#>qj*iZG_J{1%_io%oL{YtxE}KwlYDs|Yhd{!%y*){K+2t+ASv)&)t^qb#yggY`J%3X;`eO%7sT1m96OI%(Wxh{DeR$gr_`k7Sa6l+$dG1=lXg3-w=y4M#|xK#h=`Pr{K*MqV?ZMeFF`C1HwrW)$GZ)v#i%x-q@bAAef0xR-R7j@XQzaWW3PEvlGvlm$jMB_B;jrfHh)M$?2nlu20-l>y-9R=ywPagH5!F<EIX1J)N?D3PBnm>M#BxtvDqVFdZ3N)Hyl__0*ObaX|_hSiYmWE8R>vpceBnvhG|)GJB7hy+17q1Y+OGXK%ln9Nz+l|IFyaAxIfI<^KpqdYUws_VFVkwF=~Y_P9>GO9e+dHlO7H<@e8%;!W|4G~H5AAc9}>MF5+l+jh1Rvx*3+N#1fkB@^JJ1GzTl;{g>)#hO6PwM)XjW9v(AeP+ztc{~s(BQOi$3ZuFt&8N)50Wb>4=#nm3KoDFDz=e}+LdPKZo^FCz$|o-^#klzjL$-99$sXfW-4i0b$Tinnv6jWs7bedt&4u)WraZJ_uLJUpi1||+vMFkQvAv04y@%0T^nf<+oQ6~Do_5W5E5mzB-vAIXcdERO>Vzi`$2XZC=UphtUP-309$FT#AFxr#$_#U!y%5wugj5-$FWvpoFiV*K|CONOle0=9jQ7Il2rijRk*)-j`ql36x<2TmiVz15X&RMb|*WEe3x8{e%bT(4Irn5g+fahj%`(%+BthnH<mmWLdVM_I2(7JHYz?wy{GXfxITKj(mZk-GYrQvdnaKn!r|bDbQZ+Wcb&BWPu_uT7IEb&zyrLP8gQdz9@PdEp_V8{-6oG6fUhCO@8}WhcdVY&8f@}>EmlZNW8~05NJ!C&fX>pP4gnc7?n}0`0PAw#8ix@fJ8YP2!06;iH%;6NtAT-0*XRl^+)$Ch7$I~P0JR)-6wTXEr(&Bh^RpKwEtMs@SH6Zd1}-OI<?Ph++>C+_jRaskX1z^-H;%%^B>zrn>?Pz{)@3ZYeJIA)l2*rEX6LOY<T{M<nt!uCES4rxGTwgHb^>LvneCt^E3ppsBFdczE9>K>CalTW=6t5!J~yzibns9Repca=?SxtyUrcSMPtDR&0JTOd=mA%$f(i7c{4fST+Wmw}a1b3>6>J;T>R*FV6G$Ch;0&15d(i)A++wtjaenhnbMf0*p#v&PfB}ltH1p%r@#WFQi7Cn@-hTbz0vmu3WFQr@5hbdm4*B|vJH*4jpR<NUN^A=+5v8qqLz_V;kuJnJLSw~tpW9AEBxLKjhmhFU5AzwWJc#5KQt@oby}8tsnfis+){F5(4hg_^HJ0@9sgYqPA$)O;^m;_hm>}<`DKVu=7&<?Qq4a%9@jH5`wQ6?9oZXrro#&KSU_T8LjYoK)Y*2`<TLQ>Q5;Qtg-<MOCpawo4EA%o7KL+r-CI?{6t`mJ0R0mI)`*WXB&TnrBav)4}Y#qNnb-#i;#ppcmfR=}haFJhwSU9Ut|A#GS7kcwP)?(ANL#{<KNICO%Opz)-6Xt6SPB*ZEs^4S|(n%>OAJ7gjOm71q4ze8(8Gc#|(%?r5d2Y#ESI?=QwB*m4ct8N=g7hxNtQVnrvjS1E*lu6B9!hR6AVDsrp^s0SvoitbXgic#*{)K+WQU7zida+@vpDrTIMrbnf-a%I-bNw6@?&B@)#W5U>FeG$dFfPktXNaQ0xrVb^Hp__Cd)a{b!6P>1Y`q#Mb(?+^5&2*kUMnT$hYD5?mCB?Y<L6$9Eh(}nkxM4uE!<@;3i`E3??057S~VoyA!%`qr9TvmT+H1NT}h%OSxd?y+_6_!$oA7Mlkt9?OjnbT_B&|OUBEYhRQ%ZJr3&IBgG_Oa?Gx3E$)}@;uIkimAV(Z;~6OtZ8;+GDo;fRo`4{r#Gmb$wm0i&UPBQ>+*W?Ly$X$IU1m<FeQrMlG+IA&htt6UHLK&15uiKo;zt0xKR&&jN1}v@<Sjdy^LYZL2boqZ^K86npHre(XfL?+*4p#imf!{X7mTUZx9Ax;2<0;&v%7A=4Ms^>(U!$hI{(iue=38M-Jf287G=L}61>z>C(i5;(AtsxhdHhge+XYOO9wtJrLSSBpfD`coHaavZC)3;NI@#*k_xhjFS!<qo+z2q7_!F5SHbqHYOl^NtzB`(BBaQaL=lD=SsJ>vEpEQmRrbV;i1sij{BJDBy=x7@bjhI|M%E>BY3<H}^+)&U*Oy=ciGl@XT28bZoxAeBkg15btGax!fAJT=ygNJ_TyjUFV#99NkC~XXwoOByQY;&sE-&<n&}dK@^egeub5+@o`~v(ovW{nh)ouVks=;$A>|IOIEOr{K>0f?rDJyNo=7_NqIa)nuDP78lDuC<eA~<m!Fh1e|eNyn;HiwRR0Zy8<fakIVBcwHqaNE<{`dqt{f2$D=j1Q2jkC_z}+>r)J#2i1kkx=H}gOiT;19ry!Ov}rPu_9J}v=2n8Z(Et0vBJQcZakwrz-g2<^Wu$}m99kH23!dn)i=`vCHz70>eb2{h3d8qwb=M??99dPf5^f)%)>bynqwnWg!3}^{d&LO1wu<()Re@VGqaKM288tJ8<Iw*D|!1Uw?U>vK_<Y0chiaM!|#Fd0eOC7?xzgeT&yyXm?JSsL_-2-q>4o?jLex2x@+(F>(T9;?S-k$I!rbW4Qa7$8s^ap?Z&ylC-|G(=p+rZ?$`;a;4clu>6sH!Vx6<Cc9|_b!~Rr7dJglSBX3W-LvplDGVwFZ^8u6jiYAlZHX@XC4dKbqnbv^zD%eSXjLe;UBS%VtNxspX_#yT7#zcetZF>&#7L*xXtuE8D&(QBfSFeP>ru<6+9}KCTEOLnG7x@3%_pPzh72+yMm)Xf16riUkMh`H7xbpAK=>r;x7$Cj76|$hf!COU8s4ohw(Clph&rCe$*MFr5`o`dMrez%vnRs&m*Ct=Dy;R*A(sV2ZKL401y2pwtUS{Nm*A9``$L1N42=DrZR;`abxgPU-DOkU~JDb?0VZ;;gQFFr&2g+A<IPog=-j!Q}xBdXy(LHMFljNy#D9vfzLz>~zf;S6<I6&zJ=%b{!dsO*52WyEJ6ba?ENDJf?)JTNUasCn1S(1<VeTWaByqXU24<oIgr%GqG0hmYg)##b9th$pHRyoQ!$+I7$b9%I(1w?ow6t@EF%Cm!2w~#!X?Ns-n4lNM**W@Tkl#=nA(pXv6;&Y8}7!Osp_|~~Fn76*zA60Pv2ijJ=s{lex?E1XzkMokY<-cWUYC@>p6GXP9Vl54VmIx1b;F@U1x_=`OP$wVufRV@#bT>TlR4Wq+{r!VoMuDh56tFp0e9kHBuQ_TlyLPQN`4YrB$;!6Yq?qHaAjd)#>Nt?lK5f<4t5f_jXsAUQ)nhssf|mL-{LjU%!9TQjVwJutCe?gXYE9_ZnG6XRg=Nf!lZWbK9+w}@l9d+cwIXn1TpK1G_7G>%6%q&@AJUpr8iI!q(5cI0W<J!Icp5M1^0G3EBj9!Ru+Q0esHFjEDfmVg_j#qss57N82)m)^EGo?F<BAJ0ldivEO6mIOPPo+0oS_3(>2-9lo!;r+LNq_H2beysNsvUTb3r5f+N{VwhCEoa*tYjf^9Q|h5H_paoq5Buo(?789RjXrDeqww4SRiZd-Uaxu}X!t|1q^+6(2K-n%%%dbGBDZuG!^j?UY_bHCa%^$W%%LjWioGkg4*cNJr-XyVfOLAV%7TAjOt+jV;UcRVY~d-9obL&|(FSen!-T`Y>9c#AuRK+J=62VvNJ><dz!2MhsVi9-)jKvtghXCUl3Jf7sWn?pUuRTszR0)St*xWuUcojP)TnU8}htILqix0|S<aAV&3(QG7~r3pMu=so`Wa4Xgz6iknlBVzjZ&s^L^zFZI{VV;oK!-JXhlwVVHmDAZ1%L1<tHi-(;5#TBcI`%R%1ZinR5FCUzb%{Y!-c9(@=zUyAa1m#xEEmDn_2qu8Ks;L$E$BFmjvkRrzr<V{oB~k)#T)5+9(E4Pox(YI*qK{KtG&3-WW)XsopzD^tH>7l=2Lhnv$R>LPTVWvpORM8~u<Ly+!-|qpKHB8#uD5*QDL=pvT#j*O@Y=;m>GA7$+tWkCQ8@i}W2!W}aygr>8=g9n{iVaq#)fCx0SrMp{+&Pi{d-m*)-Gy_8d1|!TzXxuPzx*n6wki72a5hL7W#;CEOsp~L{OxXR@#TZ>g+iTg922Ko@`NwyBdH{_F#oOG!|sGt+;WLM&8wTG8jyJ&C4%dD^Q&1A+a!Q7mY(ga4$@(jC-2?B2>zH+FmZz>Sr1ni+nlty;OtG)Byi(^;$?7nA}|w<`Ct-h_(ccB5Ng<7#<T6q1~Bl4Dq93LE?wANNl24EGs$cspE5`aZR{6K|YtII6z)*FS_PWA<#UT``XK_>D}-Q7a4F%uj9Qjfr*huI2K~nfP7~wmgH~jNfaD~;6!U6J*d>&@bw}7QCj&%<fC(ase-2f%Ax<v)?~mI9-e9%|5Qf(<R6qrx%4v+Cd`3y>j(O@_;%XIm>tq+=uSh{SzpW-=W9rRO7BDG-E|LwL9u%-o|W^2y)s;=mkvw7LnL;2H83EvSule<W*jPhThfs+4&xI<hoVbk@_D#KRURv(Q<sidQ3^Wob9zN5YyQkjR0IKiawbh$vVh`OJi5;8w22_BamQP1mTu>cz(;4X6`SDy69IA`IJ|rVdO1NiHUMdi+C1H*|08|qzuZlHi5COo*$`p9vX^h=2YNu>6}ZGi=kD&EQbxw6B&4oE<NyDq|5pN@11<wT1JXH6$GsgzytAE8$zbHAP&%c|t#VfvBok4cFdhhZ3T#>Ah)nD~t_vX{H6(-zshkAn0Hd?1|0<W6HdeI`n9WqHWkbWcTD4vQ3LM7tswt8_x&+3k7^`U(6%`rnl2KjiW~{^;sgXspaIC8eGQp|{m*FDmL-K(@sk_yZU;u}p?t%)XSv({G82-6eiv+Tv_o9jF2$TnkrMOtc0tQe#ww9DYe2{#K5_oj1RsOY{-`{dWF4?toWTakI0b>)rnTSv@5wRF<x^CB+!(7~|;_V`+kF_ER&qv#v>2z;qNxCNeQY4AUL?C!~%UW09bj%-hemgm`Ot4erxPnx*A}j-Cx4j(~Ul{gm0peha4I)bod$2+GnL5>&H&T@qfdQ=pi4Z7KrPN`lWpQqWeAoOPoa{jf*~iC67p8@)Hjv7>+GFYKgV-DnC$=wNd|j9H*w1ahqU-8Pq9B4!azYftBh_-TE=;KKU`5=!pD_{<x7Y`EQ$Ieg%VnBs9yp)7l&<sgdDD(hUpljdIYN(gN`_1i5MZ(s5$rurV0TY`kQcCplc#CoqfdAJv!z#i|0Qo+*pl>4en)-;%x1>{-^Y4vMmc@oCDz@`Q^bH^VZw0?;8clZS7V_`pkf)vqJoJ`)r85YTd~ZdB9ge@n<CL9rfOkP)rxB28tA=DL7+kafvIT_kU)T!fifhjsXfrA6%alQs!%czwQ~^>v4n(J(?ngaa%mfsilu2#Dpt$1E4o-LP-izPJ|e48L#pM<Lm|T=nuXZv5UeD5gfIqF=VCB1V4KkCOkZJmq0_NC9alS7WdQm(3k3p#O??2A`D8p93u6^fh64I51qAwhJQ=BOEG$436`!pe&~84v@njGvOyp8co|o}hArQ#Yn3dV<x+Vgy3bL@MsHh5;3WP0eRJ&YP#CBsB^jXV7V0#@%xDH?@B+k`kMG6xUQ>EbGSPTq0WvmuVr8H1X4VedjB9nkylPXeW0R<=u)GBo-+ld&9*u)8`5daerOtOH0N!qDy1toKFarJt;Sr>7>z#n8vrN5S3p=|8uNa2)`_E#vC2V;!yK{_2qNvS~RZ=T#z_BT@|5(jKY6k3moXb~vX`9hl&3oSZUuxJ{oqDCPOqy`ohH-!3tYfIoT9TFB<0D4RhOA*RkOc^1_`=%}YK#@R-bV?|DGJQ`v46p!#1P=>DP)zvxdMg9cHMa};tSJx>j~}OuQNI4>hYdd=Gd2H5MSsowoDeteZ%c;rD}zYAD;PQ!03+pUYQ{q2gZ$b-Zt2if9@|Z?KnT_RLMWM#kt^pWgmXp6?w`MY*I=LB%yV89<xCX$U%i~4pPiRAJUH`&+3lWPyK7RSnSiuw$#Q~mbCi<0KYWcC>9ad?)5j0v!spJ&eKN-0hVAsdA-~uDk$GfHsf3gxoGzcCZ14CSzUVGt#Wc=u>Vfd#<IBmDO6twdl4IoUWrwHlwOdzdP%X~pHZl-@Ka*aqM}L#Ps3n`KMO1gPgebtYe}wETRPD&b!rrooanqP~)>xT@VoHXwBfCcysWUiCoRfI>bM)CS#)dBGdqW1<RZi)Q+#K0`{$!u@|Hb&2P3aWA*9PsF`UHuQrMr!jXG5PW<p<7RNrLwz``#Zq*C-v&W<KGZb0K|i-%^)uBWY1Tu_M*A9c%b{#t7f{w}f!P1tw&CUJjwNoNnuG?4<E-y762syMPAO=mf#Ae}@UA&Hwaye8v+xKc#+I2WUGCkofTLm|Z*Kq|U7U-$KW-dY*om0a||F^?fox@0Fib@n@S@Q-^WkGiVuoFd;)R3f(euvpAi3vndLF)D7*12<77`fc9f+WfI2OOg>GML!ea7ZYl!P(08q?QK(kNaV%78)M0J)czih4axF#V#|`hNd>ZbL(qR5Nuv_|OGs4-D%69xTa&yCkfpIte`J}(IPudsDsC3kX?t{9JCJyc}X>f+`$uNO{Z$=6y4YJ`iU>K|k8dS4ax0wvV%f8#0jQvkpKAkQd;*3Az(hd60(xpfC_J*c&%8iW;8_G86*xerI3k#I+u}|h^bRVO7J@sPti*8fjB||(oIB;ZVD(U<NcaQzR^x5H2%W`}!pOqMsfLI9XKgS}w#qb>?bP$jVl990-i(uM_y{)cB7L&{V(X9v5@;}n?t9WW4&}7dQRiuuN5JKI}epP+FPTTO)y<^VEvdemKaN#k)P813%r=x&Efpl?c$)2}l5?v~b_NXo!c{ByN2sbTkhz55b6(|&=9ygCLHBqKDRaFbrT6-P_S%4z`RD2@#SdBmHsW=Yh;^JcJm(xLZ?JmYi;Y&IH<053kB$Ez4=kfPlyKDBY**l_Tl8$LLE*U%yJO+pm)Wd-XroqOCjKfa&H!^+E*LyOv=T$CA^g=trBDNC)g8+K{VYkOGH)d^y`kiJ-C-OMR#fk};O#LjRZ{mzh8*8%@Pi;1D1-X)(hU_v<i4U~@=B8R~s!3+2)JHnA`~!c$Q!lFzuuo&((P$waS%>jm>(p>zCML<mR5d)IQDAeUI1B`g8ih91ImrZq2?hodAIpJ5;msH4D9-J)xlFkJD(a%z_ll~DwM{R8u4}U&5Q_3&7i`CvH^z}Vy|(DCwvMzN+37GAqs6}ML=|(LPQ;DPxIo>)0?#Sblqa4i;_Di*ue<Jh3lL$oG~Wiy#=(@ederK{{%j|=(cBJF&yM4%3Kr#rj%tjW(?nq?D7I94*B7h;U2pONvnHz2t+Ki`7fmBorV-hdY9!T-h_$&4q|$^i$X+#Q6#G{{9Ub+0DW@iV#ZZ>36B@&a9L9u^S&$(?c~BCJIaN{8PSyqe_vYD;8{2*r-`+5)tBHcpr}wUK+W<67!`0&et_mIwB)zXOhoxb6N7gy>YQkVR7+QAh{*JElXqeV6AJxiO4-ZX92gfB-ZFEhcLaI!&Ok(S9vHHMi`upiSthhOL^JC65_Jptfqb_6IIo;o%eBM2ur<9ZaTsful=a$}*b!@nlI^~QAnUk@MMt{>W6R-Gdhq4*CnIB@L6i$xrZbnxvyGP1%LKx+D)5tKsrXFWId>LoQjt?W1kUHiLXhG&O7`;Kh{qLX9<NuU%%8t$yN`F1ur}K=E!Pk>*7B+18QIeAWlgnJP<BI26GhQt4;p8Zv%8sA?I_2|6gXyHvCxuZm{FC%w^TYU>#Wx}U(`ZiWJk28GxN}SDlpDLFER9A-vE+u#GBwzsbc#k(;kLiMEn7lBI7BG_McN+O;rsIlUj&^+uX?DQ?@`Imwd-QBSWnoI`jjz7r_Pgp(|?aGrIhTEBW>#JFixjVC2jAf8k9rk$?&m{^yM@C$=&T8yY~Z_42}a$g;+4rY^XI^0WgaK0;Ng{G>bs#*wDy67$XV}1YE5PN0r!agNC}Psuned`zr1DmNB+fd{OqS+ME?@GZ`5jAsrcv%CQxLsXaIiwxM=IHHEQOEM*oS-2~%qN=~X(k9S*pOI0=GlA&5tRa>sMY6Vm6%50*h%2p)KQ8a32orc61HL=I@Em+lo#j2ZO6;0()FRC5JDo^7ysz!w|yD+n>n_6u!Azn!og;o>2Cv~b+;bq(D@B+u$Y;0&Q9n)h4%Vn+ltYwQO>L_3{fQ2p3s%+V}m92f26k@(ymRYm)Q68nT^b&-mS0A{HDbk?c#c4zuQz(*bXeFTrj0M4D)sWCmp_)-Eb#qat0IcXiWw0S+$`dl{pC%Qr&#G<;(YPi7z^+(*;H+9J6z4#rfel}}>T&F6jlb7X$Np|6!H%bN&RuAqrSu2^S$~pe#|OK{o>F!;x)ZUa09eyx1aKLdNK-iv8Bz447cm;43{B`!zJK24=^iI_*wd@K7z^=>{M~VPN8FqYz9~9Hw>$KIj&LAi63Ir=NE(eMen=JHfA7)gQL+#|;pD-6(hS|yNuKu0pD%fc+c2Mm`0$W0$P<z|XLJbze~vvk@rK60M09{$aY7p`4UDuGW>GFMS4D6VOamgqVNrNo#)SgI0Y&Gk4tPu+n~caN<1@*?WGt5en@wm&1{$YqfD9WLV1qwD!-Eq_e+MWTcE}w*oY5zfNy9$)Lpo=4m=2RNU_={?gma4+W)m&OB5;eWYO#xDK>`vBSw?o+R4$gSSeZ;_K>{KnB2%TYShkNzB*`wuUM#>Y3JR8GR>TW*fH=r72?G-2wi~$%goUYMJa17XHG||d4%J%AOtmzd3d05V-!Mwb?yfN!|6;aNVBQYxKbez0P><E1Z#Fmh9*g1x&{y$My3~VPWj!ra8jzxkX{7Qs!lvd{sZ+hEK<>iYOKYT7Sv5_xR;;RG0YQ+|6^L5)uZb#GsIVA&V7YwmOchgHWIPIBv|aPWi<PdafB04BYNtRFx^<YGI69T@=AopoRmpVwRO<{`|ALrH7u~~^vxo9`>hn*XMSY|!4$AeEbXS=gn;2JYc8BUj$I}#}rvl-aD&>M53plF=V=vgUeGRGxAuAFhQZ3h1MXu`7G?k^|9sg?Yc|YapsITCPK@Ix?r`D*nRyxL-K>z>%0Mjr493B%1Bm#j%9*23p_f+CZlSxiw)F?R^l>$l#gRDUY0RjUuKp+@M5CC^DWgo(ksdnUW91806<E{l(F-rx&`3}r(m7=ZykIf_bTRusxCj-;p@O3E0(DF6_^p!89!nX+mtrn6Ekp&IX5+s3@PvSiz;RNN_#;i#lTX5bPRfPHf#pyX3!6ZncR8Cv(_N~1)n?E>MQuB2s(r(b=+7<d`G@tW6f+KL(W;&T?Eer~oN0O6%zevNw^4e1gLRW>F{Nsf4B)IMQuhrNdn9Vf?kzaQK{oKM!Z5Kvw3i-2oOlhB4vUvuS+YTPDoahh;nw==C=e?*=U{65f6m3)@qD2airtj-m7ZVrsvXT~j@|&34&)$PBrxz%Etq01T^(W3wDq4f~F$C^^NZg9%k<u<W6zed}=$cw&w>Z>kUL%>8OUALy%L0nPMbfb#og-<@uuXc7Ga@K#C^MzR`2z+8Ldu8I^Sn^@lU&WKAf9l_75eb-l9D4F5ImVEKCp$nK-Mo;phYe5*Yo&0bi3|#Q95sH!d{zbo0wCz1&9I^N3JmGPd)81#r9j#ZF`flPN*aR@^ENL2x_OZzPK4|-<L0#0|OP}^7i<3t0auMaIs+ed@LQ>3s#}$stS#f2qxs`qMyrxZn4)8hdex-21cgRv-Cm7v)?Ri0(GP%A|lD7CBe}Jjh03sgC>whe-{zyz{2)hqC@eEidW~33k!}hRs%T)DfY)IcGhV+W-2vQiN-|ThdS@)<5*afllO`fB@!jidN)PZ2n(x+Yt|U|oFlmrrsu%&h)s{<Lpi?Wz6;<3=<PbD3KJ{SI@UIIDX6@(&NT~70Ta4kIJ)ijQ-RYW9^YsUL2a6H+X<rB-1G<NIBinpZodZKPVB5Cb~x;`k&mG$&o8({%Cd2(=3)tf(4dwt1Aa>B0|=ybh78ewVqc+zlm$`_V>`-z))U{KE;BWst4ofglEDmaY}$tKL%;)34)F8&(6uc;+iA;)#BBOWp!eU{@C|lY0*>vYd@rnriqx5-=q7JLK~w2n4vNe=qAU-9R?oX68liDfABBXIunO$zOZkgbWh_u)%cO6W(cp?H`V*TwN{?xEYQi^QnE-B`-wf7faT;}rhHZUHu97p8c&(AKIOuu6!K5Q2)sq~s!kTmF#lt}<XV?MeO5G~~w%|xA$2zd$plFv;nloUGBwSP(*f`|O3Wxa1-DJ9$#d~PS`NcJ&;A-0m;@}T4D1<>ndcy)gSD|k)Xaj#2;xRgEQ9+`@#NlzRjC)b?yc|u)3N7&J#ZG_9(tIi%*Ir90lR!o!!I)3p#lWfr?9l!K3bO>qJ6`GfA7<2~Cp)<(0RmVJyWy3|_)*aoY-G$~mv~eGuNVh;ge46xu6(19a>wT@4TNl#P1L@?O&GNQC->G}t|`6jYd-3<j(ny4&(VA>CKF@;$1N%*bYp5oAwYl2Wd;gLJFHM|rL;nqh`aaa@H@^B(A^#j1kN}>mh5t1JMu)o&a57RZC(t(aH`}uNy2<CdhbMB2i!Qqll>?mRJk!Xb_`sb#H|Ev2`_19Eqe{Ec8t?xBJgRbYBm>vYk+i0YC;;+ilIP|i_QCQKNsYHoi5td)^H{+iu=!&%Qg!1yX9hcC;1=v)Oz0gbXM{RUDO4L)*0-ea`ZGGqJ(rf53u5$#%qO3(-w{e`7*09Jq}2-zZv3fZdw-W<1>Bvb`42Y?nxV-8c727^f>6a&NaM%tDFVH4u>}0dp39nrT83(b~w21{u8YqxIiyTO+|Pm20G-%1m7IeSN0;}UAC~uiEP5%fVj$lni=hW4zRNTefQ|9>F~L?PSE_&FFUS5Qzu|UO<igl6s!a;D_rTE`#XcD5C0FmHhCFk&T^t)=XJWCl6IH_!3kOv_Rd^mB%7Ab+~uPrOfA$#e=VL}(h>4Ky?7B#F3bMVWpZA?92=~aNI{|Z{5q{3n4Tf1`vuF=1yONB_wf}iZomoK!gE`)i-2?5(d#XeR|5^;Lyfs9;ZeZ&Zi;0pR@M4q^onKsI_5J(B#hy4Sh^FA<H@nSPb@N(%E#Qp9{TnR6nq|W_?<8C7__>J^?`rgeKTLuKd>1?rFz__O&xVf{F=5>mt;N_d|t0gV<~iYQfE@9MPDupiqH}>bt~r5<DtLF>O8W|sPsTfs45s?AuUz8DG9Z%IWtE*ZN~MKmXy@EjiH)UtssSUxhPG=<cTQXE9t%Cw@0su1DT%#*q^@vZkQWVOmxIEz+NEtRLbPNYt$Uwqj|n5Nc5gkEr4aWow9t~6rizQAc}OA&-c9+8e@dA{A0`g$ebp!&E0a5sAq6)->V^uotv#<I8g$0v(LLamr_JMA@Fl$c{xIDG=R&u{N?}EF#Sl>T-dr@xo|t~*kQm?P3yTMf-&@Xx?~32o9(^1)tq8@o;TdJpUIyoejP`JYU2k*RKv3slfX&0B?`6TURrJl#w!}DI(TekGzvf(th^{)%faNhPs&B0gZn!rO?9rUv49pyyS&A=EWi@_u|f}-S%bPv%8@a(LdYkZ&CeJs9iAL10bdW_u*{QEa|J}62-pTjCFiE=veariNzs2T%PpJwK~kNV4Uwxk%d#fQ$;I!u7}r1S#lHW5-|Ur!wsN2u%I3D3?bxL&s7rJtYmlf393ydByMsJGel-d9P%ru@0gB?Xr%_>)v;zK(m(bztO0?QSZsur_F2=@+xc2*%%*h+h$IxR1qh@X@hlUGa;dV{yxt3rdbNgZz(aCJ|U86e>#AuA^`pq*6o2-1qa&+dkO4>{_cQ)07uSA#qdouUx@bP_A_6u}OD>N0?y)fPlAM87mAfG>FC{ZIM29nzTkSTh{$2+`f*X@i)c?x@j=~?|cgQh&~`Rh{D+}_CQMt;;)v&b6^NF5ci?Nv2aTX+SoD{aLQ$HspJW{?bd)6lypNVNKV(AI#ETO}B)xM$Ip?~!1XN)ZAQ(1Qu0ZL?h*-zn;Cf5MGKb=<|g4^PDAB7>F~?mbw^3wp5&ig)_KH0+!<yo}(zLrj1c9Y*(G!AFM;YqEtvv&nW1>&0XB8S6_9@ge^bSIl5{v$-O^rN|7&rseEX1PpS=R<7GcX(BIAB&_b;%S;M*R&2FSy1vylxvjMlT_iv7UeiP&C^0Wrc<Wx6mZ$-xPRyE#s`;Teq{q~NbI=vhDEDS#dJ(^}su-1+8%r(Y)(scS$>m3|5M=M*XMX+qG`Vy<L-iAP^?J<n)167@ROJ$pTT49y&wsg{hC1QE6l1x3>qO)#*<ysJn2wTCg}cz8nSBt4I8+tWJTbdIhUh3pj`cg2dVs6Emcj@Y9SBzf>@b4(Vb}%XLDlR_w%aI%vcIICoxYRt@@wJkNZaW<^-ow<{=^zNZi!c<0w;KWEC|cGuX^=cCEs2;)AH~JANI}2;kR5SiJ~|w*6C>F<Yxcvem6i;6O_|#6ra*|glO=z;9b>;613$Pup~(~*UVwit{YqZ)Ed#%-A-}*Vht8kL<RmhOC-8!ZB@Nu`9>mRZvV;-3*f?*zHw^rsPE-%b~WdbyUYGT6g?;2|6_1{PY7Q3y_2vQCd~aOtw^Z-aJYUuP(Z&;qqJ7ECgM|19|K=(7sz{Dud563Fb>6ce1@X^dvhke?x+8<O1rC{2i0L8L^9t96&1D)hl7(j_L(lVZ-rTYslf_+fv(U;fSVv#NGq)AmZCE-K^*+u%o@>(AXl#8!7<2hCScW&J>9UmTq?`)z*4@bO<movR?=JJJ5;En2t&(IvJo9YD8kHWh3qG&!0GN*2VbbJ%PLIr=dQ876pBY<x564ILq^i#u28ku@F<>nzaZf54W}*L#B;(&*NLsb?9}UZ^87Se*>!ex&cU^`^E@Mx4ZWjT<PX%q<yEttGb~s}Z0Gze#4bYh=cN<SSgayk4RPY`Rh7HO6KN`9$!k%Q_8CMrOyBv~P{ITDd!INPmuN^kPs8blYR5^W+dm~%#{G=#xkko#>zFvn+ajm^8X_W%_Fi@rjInmdd<vv1F+L|N`k^pb9@OJj`Myhd%iDo>^!Bhz(y-=ifh81@WST)30FO8H9hCl37C$+so;0?Q`IBdpIXm(;#Zc&cf>?=iHvw(6ZMsk|e7-MpGVSt?bkP^sx@5Q)ut3ldWWQH#j36CS2e?aasek;?DQ5c~^ZG%NYTYq71Mq!wHchi58nxBeK4WV8v@9%BB3EBuq}?~F{FQg*gX&t}f`x>Be}b3V&C1(gmF1zn6r-f}YPH?U(4XjHsqRo~C)1+3A9+7T&7ULzYQ67O-`xEsUU7c!o!C!2AAEf@p|x+AAY=F<qV5vTJ%j9k>BR@$Q_`qXX3<M(MOYQSa!;pHs&0ko5VeAH15@l}4NKx}UgVCWKPKQ{+`E+J#E+Bb&~#@+HaH-{Z1cTamPNueSwJI%+XEbQ%O*qWUbNLM@^C7-gCeb0Hq?6llY1gyX?-Zv+sUS);(8_uDS7$i-6`9l>yx8^6SyZcUqOlzK+$f+!s`Ll?99?DxFNmc7evsL%iTqkK*$0U3ct+iWc{p-cpGI-2vBw#D+6Hjv&qhn(uk&+Mi0DT#h}mg$KskY%*bPFlr1j~0oYXD9ow+F3!n4aA=C_XG($JiTphpSe0tkiQHy=xn8c`FQP>w%iKeZov)Vo#3F5#KCk)vHagRrFK^`*=5d70Kg!Z&t)Gim^dDW<HKKDcJfs1O8Is{+uL9P>qAq#0@103Li#-j*pLYWt)XeQefT<IP|F@lKT)LSIAqox)<J+Uz}I*C2}3B18;9+D~9>3iug7&5!bg3D={-?D2@jMr@s9WvKRIMx6Zy47_mPdlAzawsT`5Kab7-(XE~^7428s}zMfa)d)^s)ME4%YV#I@8#&NC->a0+B31DkW@YU(&v`D$D~70ivmiVrTMCMb1E+s(COjdm&k46OWOkp)G=Ma4xZL#b9+!o#bwWp{0e8!N1Mt!54eV^L@>-_g3%{|ic>K%Y%IUgL#~4Y>>bWtBOifTZ3)LXT-USAZBczM+|fk`MSQXAR{pD41iBA02ookn0<2VW@;fb0afS1j#K1|*Vu3T-9f?s;{*6oUr<sbM2>V<g(2RX==rS!0&dmw|v~Ryx2wWs^n!O_9D4-u*QHBhgfmriU6;w0?g@dO3twZ@EfzZY#^OBVoB%WlMUFXzTze&kz#VZC|9%(i-ilu$B&2s}munLQnEtG_o%F&E`pUtIkvd#IIU!XVT5pf%06tpjsHV@tMIh*k5gWbCK4IPV$z_~0sBhW+EYKl8Fq)L1ey3rdZCz>S4|9YNL&99|K$XL~(tVyY<g<L!qJkmjo5o!tDyd8b5%heR<rc~7kGl%-13G3GLDXK&r0VcwUFN_q9`+m=Ei?E1OY=+~cc;ogW<+N2f!fuS6ieVIoN{XInwD7n^jEII$NDV^fn_GBb_{`|bnX8uZ$&$6J0Tx1#wFgamUl}G9#QZzRD#f0G_hKx88W8AfG_4Wh6<d+8uDKWhaATY%y}TH_)uN~fkQ~)SBH;i`#v?@A%MJ7qtSq4Arovn;mQb2`N+k<YaZr=Zg3j!ew^_WQA^MKdUiBvOHREA?^C+y0IW=IMP0ta+RPntFhzIV_ShmG@6bZh6)2@F5E=F9Z_x#JFccM+NM%P`nNYRy}V>+KIG2Q?IHgS@+rtdm1zKyU`>73=yCJn377ZB<8!oH^HU8B|RU<3r}?7s<{SakBCF!OdK`rd_BVKANjV~6N~L*O6KBQUO{wYsqDe%AnFaA;UUt|?8aamsi*4r)n;<2OmzSaU8`2_WkD*RbDi1)KHO$FkEM3cXg!)@)2x4ooS;Se@I0zx>Zs^nMgA*tT|#4HPtsPVaV1Zd-bkLY!6oO$!FLMz*n~kc?Cq`Xog}gl-E=A}((e^_7+bWRq!Tm{*i_h-O?=;0lRP*`n_NzQuzh8@>D)nj4u!`v=;s&=;D0esSDEMJ~fc08^RyA*3B$$Y?Q<=7gnh*8HIAR46?&`Ws~#2`)QW_Id;E**ctqF%BYUZcEN>J@14pOm14%K1!!xnlfbeHB}pdlpLwZM&#J#cw7*-ZYX8`^K78gy;kB9I^^~Zlp9Mb(iJv&s7~@8iCV@xYGRjIxTv?*f6sLV%j-y=>_z`Y9xuMWQB4yWc%ppzTT^T-d}fFE%h8s>TtM!~fIP~Hc-Mp#zf@X{{0I$yf8D7PQrrJYmr9=%&izln+1JRazb>S=244m~WmEuCec|>i0M|sSE3SRG{2^&enpVe;kNUA^5mzh=g9_n#K~<$|3C*3p)E@>GiE<;O9dm_ON{nA0C{qOlm!R~0$(B-7bYlsB6p3#i1w=)KfOxVdQ;}vAH9DICDB(-y-)a1<hC?&(^`>k%yJexTDopdfmULX;beSy6(-&Iy31)wRX;kHggZhYHV51EC)mC3hx8*(CgmL#=i{4SOJV+jC0xHQUNfIra0CI_t2>puOER-O|A%BX_X9mE!S6Dhf96IFvjhcRo1>-4DE@V*UZaXBvLdALD_}A<34HV-2`r!#mS&+}5affiRLA0<#Sz(o;%GxvL>S{w&-NbGL5-0}<WX9v1b6z>CAXS3ru=q>hPbqa3FVj;dRYKfXyk&L`sKn-tqPEYdL}k$z3^wM&H^6<aODDEM5(fJ1MB%&x0Zl1xfFY`Il#_(v*?g(_oPuqIuhxIGq#+7|fIV@G=CK?te<G&Jpm*o82@k$VEnSk?PSS<2L19w%P=kzxiiOZ~^6#oZTB^m=YU$V{i`f@OQ3NHDV#_Xtw)$X+*RM&0W}YX5L;%c7r?B(2Q(@RFCb*XlF{jLzH$>LBFSCkDiF(L{s2j5V!GXy*(i4zNsKyq!=9bY3FNEF;l%xCg=*PnHmAF+;tiXXCXLIN2!$W}x-&VF*cozdO5J36(-CAD&GB!*ulpA7!{bAyZY$J^SUtkC*Ig9_P2PobVRoawu7y*URGpCz5<~Rw8v2zmrOFAi=Kvk_WnOYZy8a$!{LpLc>rHsgNL0>R71n*FyYWv9E4cq>Gp#y)lO@FwdNWpLmrcV*=fR$h4yde+YI3{GS)8l3PBipl_mNr>OU{M7x(XyDcCiFA1Egn?uRYI|Oa{Kz8qLgJMxqbL*tfw^zx;$}Jx?TT`z$5~jS_HC`;Dkw%KbFESEd9bC3alnr(SC^*!Qh`T=U-8up8u*Co$0lQ=oRBr5;uQjoXIrVz`qkD0Y<e`N9iiKsD|0pW}D3>P8QB2mMm}=Ml;08z;b3(SY}2kiuIN#%t%5506>^ioO&AG=juJnoOD~EqaA;kQ|+JUW^Zk78zwXwf-e_Ho(NV~ZQ`QF)TVMXP`mfxbKhg-z;WT9VOlsN?g5*g)cO{Q$P3xvu!Q1iL8KpRU8IuZ4L5DD_zGR^J6?a%Pc?UX#4Yk$YR3j(h<NerZxcXETV=S<mEswd?x>1?-nJ=8XAH2f2<<}~BDfi~Ly*4Xyc+&3A3c2@Bk@~do;>fNWR;*upQAmD<Lpxh#P`F$8`JHP0ILUqvSFzJ2h{lDpI?$qCf}TRK&3Ye!I<jZW|5V~k=3E5$TB7%tbh_QpxsT-Ga{Ebv9Gqr|JAAC6AhIA5d~LyBS7a7B7n<djALCzl@H_E%&ZFX*(%!-Kk80#Tr8b{bK!`5Q2sv4&<=EBK{e$&eu^uFRbN-u#t##gNKR5*^GbY%UtDRZ$c3`2Z1ew{?4+#6NiL+AGs&h)Ig{w!?kf{G7I;BYfg^!8@aMno0UyM|xn*mTAsQWkynX>F^dN^S^nfnc%NTB)0(!QOnhXi$^+nEhsep1!8*2g^^#IIvla0O%=t#93mNCS*1A3m8tNI19;YCp0q<&|!=IU&fW@m2L=_G2|=Ai6i8Cy#nmz>@Y)h<#OyKNHvm6gxFwE!sQg}&0QQ$R*ycnTaZzzW(;m#Q|;N5h-l4|82_qdU)*g(jG0k|QsPHCDi9BEktR5J~z6CXAtjKvM2pjT8MrTbJ<Z85o$w+0PfT;~&djHs*4-NJO_>k<SA_4tSE|%fx35)pv>(UyJ@&WRR1)a6<uZg^|@7+T^>K3JQ2>mhc&#^h#RiS&FDM+*3eIL;O@cgSv2gCcH>Quk)9+zalJ|3yOg^#g3L?AF@&?m|0>=Wzi_D{3Y#*U7B0p%Db(5hJyJgpA;*NP?td_!T5pis0ven_N#qN1xgC2VcTJS=;ildRv=tosAfy{W-%(1bLfK9iT?LQxj0k8KafGdq&=~Y<^V84cU4=*;R70Py8xG<C;5aBlg<}w9Ndw`>y;IhQFdp)epYjsoJiR&!a>ZL4l)e@Sola|Q>C-bzj{C?4~$2KJ05xDkZd__%U2=R$e+u-w@!)~3q98)yJ503hT0zgg+sh6Dod-Qp40|3D!B2#r$jiDmY6#N#KzFKAK!RlRylkO1#-Oxd`JMrPj*W>`EIq)OMh{LEvG?}#$`Kjl-dov*M1JJ>ciXFfLiJowzWmhU`XBr7j_o>i7aRnG0IG&@uX}*$#nlAPEnD8{O;fO?H7x@tmTn7!xi3$1>t+mx?$SaW`;Md9HzN~JnUMEEQ1QH?}cHjpk--{<tF>B-f3Pym`T5Cwc+cT8jcNmjR8%JgnX2%OcKV+W-fw%T&JTRymkvy)8dIlttKV1GV6B{iA$r7lIlv)EX_nY100?d$_5N4aR4{Pm>Oh+#=n5IATTYL&8T5Vio}YjlytwZ|CQU8r3fWX=A+5NEmT7vCruQhwYtCSFO@nSEB#7Vn3<dEbx2L|v^uhvI?D(b^b}M4dZyBRR`b2@xCE`o|HYjnxHU#z&bc5I)3xz$f)S9{H0OWuQD^zgDS`3cJEu0hIqB!jp*9xlq?C_(NPoE3gNBDG4|5%f;Q+z|%Dn~yO!SozB>jsfx1j#TVX~?1coGiq%xqB3sbYxmITJPj@K3lzQfkw998sh%@H<9Z!?I{&+A*sLC-V${$fjY(Mo4ItMeydjjMbSddVzq2Q#xFh`mhx!t<vpq)KgCQO=Rf-q)5DUoE*@OlxUa+E%7*jsS{TSS`Pwa@F+_mBoTZR>GYb0Zvdzq2GW4v7@mb&RUxZ2a*BzpXP9D&=lv1wHAqr^)vOspu_r*UJ~Qzy-eiF%yH^SjAT8ldM9G9<Y7Lp37nD41=$3eww05w3qw8xAFf>F8)GDe}K0rjA7&y!2#<QXhAnnn^;z&>Pd#3z&)m6wM^9ejG``rD3M$COdbdfoQ{k<zUN`L?tW<y)~_)YT(^xA{U|Nmw%7O6HB&({ivnURI?D1&i}<K=k*-V2<&BB9>XJltOq4eL*bLUyist_AUV!E*!cDGwV89N1f(0Kza!?8&8s-K*+lQI)`i3A@?cO8Qgk8LaX9oR?B<5(+cKz8&GpzN|oPpAp<4G6PB~pK=oLNgF24!ysrU$geurAF~*+YSA=Z8j1`Hj1}ue&r(*dj<i`^Mq#;9&3`rUM><%b+?dOah$*I%PkHPy@K=myU_5$jARlgLQ9RU3MI+6a!G%QGLY4kBRmu&NvTsJ;5E}f4U#kuF_Btzz%sI{TO%EheNt(G%3~T>@2H2SP1B<1&q4e^<x|&;iq&PYciQTlUC|gn*v8)@<sAC8BPf!B1E$%SU5-pvgfhSP3^%S{b<KO%%9XcT%mvFeDvRNwxZ>77D2;m4{Rxw3Fs=YB6JqfnSAZ8pA$Ddju=2l6&iLOp2TVpw5ldx~!#yl9LMZOL0e-T{4;N|vWn}WPzO2I((1Gdc1Vl@Ae0}Rv+9dhp7M#rxzd(Mga9LeG(E))l{jK|d9q-2$-2+Y{({#l=3hb4pmeh0kg00m~_+x*hn+rgoo<=NUDYR<waUH<w>QaU}g2XGyQ4!Y1`++>P#uCw^IyMSh@S2Cz0oYL8QZOHSKW10afWkzi5(T2ET@~YZI{YMzul-`maOTOWZ?b7cxS(-C%?}+oT&;FjZLj!B#(R^Fn+4^X%Iqdm{nZnrR7C|yL`c;U2KV4?>J+d))IgDWde~Cf&+H6>=q%(?ZhnSjGUc+z2C?oRpW<*j*)ACkRv(U`qV{f=9!l$@h)d+Nc5oa1DUG;RS7UQObKgo!5wE(BG;SwBwK~kiN%OQ9^+O&KH8VKt$90?citCckJ{LXr3y`u(H6{f5mo30jglT)sTJ+QW;U0tOL8dH<QwFdPNG_7aV)zk1H#;1NMwnUJeATIz)<O;yPYOJsUx3WrzxkSEz6~x~e{>lGLykr7SJuIDAA?Q7non7+~{0d43uD-nxL^5bnW69V5xT(1(P}y7)wwqx}_oCpTl(F<IU#zTv6J1Q|#S=cf3i_1P*F!_|NPY9*xgzz-?F{&`rLw34u2rb-DE2>!Rx;Xkm5(0LW#1ekB?wJfJ3>t+WLtBp8ytQW^}tW&wEIH9dPwDoO^#S|z1Dyj^Jte|61(m`^-G;~saz?!ieI9~E<rr2S>KHn`E$jD4EF#rN%=M<#}UIIU|10*$w*<Tzm-@1Qw39@^Gk%@*5QIfggPXSIG&_~AS%^uP8E@*>xOL~I3|r3iBPpx`S~tdo+919fp=BA`sn%F%dcky!UU$cp$U0b|2oV!2*k2N(4}Q(UK>EN3}>a}+g`1+QK^taOUTZ;cK_86Y8{?gh)}gn50@6jt?}zd8Q-2j#WZz+%6df4#3J^Hh{{Yq0SX9QAg%<vDUuA@+pV}A!8dOXi^+2Gy{ay%XjoU>8aHf|T(+%IvN-2m1k2gtB|N_C&>T2Y9A0kWveTr(?$5sC?(#^9Xe;VRTsEKG&{!6IB{Rx|6o`d;<zux(nxmJ+lZ*!bqpa=TLM=$-u~6hoZ+@#JdD2}9rh(w!w&{Tc_M=ASAR=hD6`UU2ILEfVOhngAw${j5JA3fZ_xqtR6neA+9ynFP+#TJ%_=3(aCZ}iVw)K<|Wn2rV^cyvWMJguBz%l2x!Ue-nQ!>yFW1!4&N)c_M-P)O$lZ!s+L68pl?}qtrvm=4~&C&Ynov2wvCazf^E9*&hyr}b-4xdo#BJ^SLv`U|RDKe(tD$o#a<N8~Gb~`nluI<<C_!KQ{f?Yy)oG{5@aX%SF6rUhMo^)hvX2Ba#5(wz|-i)=Vjibf>!A>&On7+Sq1qtR<qaYUKU??>){0V$DCG%U9`Y3<nc9BH^CkROjJ-Aalqs8V;n$q-+G$flgMCT}c_*9n7J;3_SY=EgiPj(d6Y8|_yu#0eNFQx)L5IUQ1Z73}u>PTxgwOCV<VWzeDe6oK{A5O)(AIyVO?KOGC-)t#>-DEl@7h#?H3x_I<b{=>|cwhBc0#NavEkTw{t;;T;=CtVqts24X_2|Q`Isvn+FVjQ<EA}b*H@&|$>7{9<IY=&r_I9U$bwyf}v{(WL`=T)sCTqT#^7qr42rx~vk=49}gP}f*Q)bGJFVSQ4iMfqUdZ|WQx$HRX4#^lw#yq1wfRP<j;ILuzwQpT^CMn=R(*r`B10M4St-J7{{u#3oxyJ^j@YW2GTnp+P*-6c0r@f^v)Qg`-BBYK7A!|NsCHbswx7D9p01iB5%!_v3A_kS@t?A`@sW30MX?au79hJMKhXkT&ZyXp`%hbx~iyp305-nlY1BY-F+MiFBRGzCVB<;<wy{-QdQhY-aO=I0ka%g#xWBI*O$guK^m(|7bDR}kXcu{qcyCMjS^tHt1=Wy3H<73AFD4>LsFRK!IeDpW}Aw-8U;^DbB^CLUjNZIjZBR0nxTaRc7OM@`<%+dhbxbbF6K_fbLhQ-IB+)&mN)@Je`yfqpY79ZB9gtnk0GqLB(g%UT7__u2g5f*|#Le0g#KhmMm5Zj3nv_@BFJ@650<-sDv3MH-5^&pDq1S65o3tHbJ@y>7I0lRvstP$VLO7*54x!laHZh1JM<E53(rxifJM9G~dt}CAeG4nOjg=&VaCxyvM0<=iE8LuA@X^N{<%D5o+>N>Fg7<%?q&ThHyHsM7$yoPF72gIHCHp&w*c&rI_Qo->Mxb4c=2uWTI>zE@Ps1GP)N*vtLvCNsMc=n!}B!vJ>Lc4x2B#Q8_h%vXr#Q}-kVLD7U1!CF|KGTW4%MqoKo1nIriuon3*O<f=7u0==>bT4&ka&Z_y~fQ{wxcu(CVHZecsR)L_ppoo$C^$3mrF?`ma*f_0VIk+@Y2pkL363O&x`Z)_>a5UeGH5I?>r54{#PRh@C2Z81Db1N`sBvZ&qhfdX|c0<_xPV0uVxG%&>bWbZ5xY>?uQGPaoljmGKeERg8`I*ZrHo90oA>%4<zQ7Z)wE$Nu4Y=rg?1wrRuwspen>DRJL3IYeb``r|{=;A|E!ssKiS`luaJY=K&h$e0MbBb~lBh(aO>3kS(*gAdEJ>pu2yHj(X>_!O)PJg;&6Vj|Y8)i+B@DuKYml2QQpY2SFA8H~}ea^hzd)SBYc5+UN%acz&cA|F%X!%<vXh%aoFJ`dJ*EU`HUh_acrhSR3R+)|%N}*Q9MO*>4*(4^|CbLi4e-m*2E5ApN4?^Af;&VhP!7(PLj`J4%-s@&3FX;~^tA+@PeZ7PGeXidZu!UUwxc$3;rv&L@SC$45WUFqN@oN#ASX_kJR+>Ht3{ZNwbh6R}tIL7ErN!q&o2p74Ig1M7vKrZRngk7AibGt>=!r8hTD!H_ZIpoJ111kxyvn2s&nECk2E)!CB3^Jd~rRt?<T_O=6#okA)FJJ&P$RlAFp^cRiNzKY2XdaDly>xBLW@O|s+j3)Z0zDR}MVg=%JJR!Dz5D5ptl(Vj8NO~BX=OObmJE?l(1tRUX9%LBOLdeB8juu<OKq%k2_QxtQqdTbSv?7=AWzIK}Li&X@5n9)-wJ<graL%UIeG*(@N}ik}WWls%`Iaon{XlBn#MKVQc^z@RL;Ggzbf&NFuEE1#5vuk_TEcAXM*#RaLIzE0#?S`_1oJ_l%kuYA?p8jD9*y1Bmc62W&laN<Z#K_@X0S8S;M&7J{>!WS$7o&zXgf1<OZSzIu_)$5G&H=`kjHOnAlz6=EbuGpP%ao(=p09t?lLp#P%XO2%V;RUbr<}?quHx7c_G8xKsK!PTT6^;b7PyZ6g6?Nb$Ya>=-u9*iuL-%%J4>edhGemd$d+;O-<8^p~q=WVRh332fQxc*C!wrYbH9u6tDClq%zi|=gK2PvIPFK!yy@N%|G6xGtP&KYLjX^{wdAm*;ySE;$0>1JVYU2z}R`5Qo6WfX&Ax+Q?Ay`r&T~$7#?lTEFWW4a!&ew_?CAQ0ooi0JyKta8AdGo0`O)YE6NE)g98<w_nRJk05-hQ-%EnS{l5=-?O~B{oh;ue8SIbW5WYK#Oos`sb-n)scKJbg$JbpoVjr)u^3&TWRQ>=`MdEiWNt4ALeV*<^W!kwIy-M#62n?@l5rn_>djPQg-{&fv%E;$iz4U?L>^YRLX4MhSC|4KJeGdyEsj_UgzCCy~ygE5(Iat6(?UXs)bF8c3#U51E;l*g3zIK`&*qUbi%9y#&Guw`W1@}~cXA(?3Knh5cc6Rvw3yc~O^`gq~a9jC`EwwQAINlBfs=LHheq9HTF^x8&Fg<|Cd=F5|?1hMMKjH#EPq^)i#51{9q;Vdl{mVzUs7pEX3RHYzaQS74`md}o4Gx0k<+mGNyTQ5?u*+oZ@a+hM819}?;j<9^^})t{e_KBfn>C9tZhzDOemM-unHOXxYF#pnjMj0|Pjt2a&D&J561u>?bifni0NeiDPRFQ4pK36cIFD=05PQ5EXLZYA;JUMX&^HqMGF3;2t1I4N6SfMRX4zUHiN(a<ITu(#!;{!`eH|aeQ7iV(lR=t(h#({Y9j(w*gkST1)gKEz+bg2*^)BswM3g<S1l=KY7+fbBw(`qxjG_t46wGxitzh-HKPcPwBgB<*r|tC&JOlWCS~`2kL+^YpKEPxaJgb(oS{1=Uce<3RR5rV;8p{}9LmfG2J$hTeVhs2*whBsuFKQ)?YSvi@+jKxD8DgAOWU?zs(TXVP($gGBNlsIg&$+c}iGdDE@C&2!lVphy7hPtu>fe0D?Ba*O<Wgn3lv;h_*m%eU1I!~)O`1HHA#R?qmYf-LvU1=~iBCL8>tmT=Ai}gmc4{0}zebL2*j9?7Z8Ql0{!N@!!UyAK@@LV3N>U_d^k!?)e6Drr=O+>L)MKQ1e&E;R#1i!miiI>J9LwN-0c^uwAKqiV%afyvyGrA>dVSENl#`3))Z82ac8pQ4DxD{I9BroyCgc_SH~MqaaA09(Ra%Gcm~%#Q^z!iq%Mk(Zb~G?n6(Xa-H4jdW_o}g0C>76^2XRTYJ_sgnGIV5-5+{OI*_YV~C-F!B){nAZmTNu)UE4&eD};D9+2T5Z8T&)Urnb#AJLfVldB*3r?^!?HrH4{u6Gq7!CoNTFER5pOeGyF>V?o~%g<ojgMKCIy$z}O+%^aTFMti(#3a6>oUDvuMU9OT@)W=8f(_aB~c=x_$l<&W>XC$DioHeVl{{;^y>~GHQZz6uSB7@}pSZgYKwkXBY5zJ1MQCE&<!xJiQK7U%eL+i@6fK}RWNyZ}?4-HXqbu(W({WL6E9%X4u+e)u1rYBUJX#rG~{?9srCTM<zjzPGwo9MITa;t~JqHdjS4kNtrC7}KRb;tE)JH=|GakBxWC@c7|fWy6q#kd@rLb}0GJ?nnLgOmR5FH?73&j8=q>~z{e1u5ZCbpS|?8p(>@u(yU$V)g%qO`C^%LwBBl&U5-CQbv^X-4;45M0hGQ@<l-!{1?>?+&99TB|b_}CQJpI&{gu>tO^u2ozD!yPV`7rcHB<u5y!cM-2g)T?`I<PhF(9tv{B0+I@`s(pXif95z=V)ld`k~p&~K*m@E))9iZOCtYAJ_3Mn>cxu_w~N%!r@I?$yOE=tj`kH)$_C8@ZxSpg9bNMPHF5`y3+S=jIeswJ;Ol;zpU)~|qqP@jxE_u+Mt!iPOsqJ6N>Au_#f!3{AfhD#%Bhz23B$f}oSj*8nbb;x{IzvRKMRA5NNHVuGBD4#AFM4U5I;|8iwf_6qI-%!K00|@P{4A)@F2MVzObJ-Jj`Oo}8O{SEW+~Rif02v7JEp<#ya_pUvM$uK)ef?9(rt*|2TQL4^B)x!UCrYVEMJ<#(Ga}S?2Fn_#R)nyNs&TSkXan%f@G5;#1_?mPN+e`RWxZS*;xC6?FpAl67?ySp(L+=LIoG8NQQ&pLEHM}&5|o7tTyQQ*G2)$OMG4i9*}@xOcz7y1d5btIAhO8K*n#XPR~ZoFeFxGbqW!$MQuP`nL@AVIkI(2g``%h8xuj{Ao|ZJAubCQU;9&eibV0YNXtNCX^S!l%ama&}_tBCYd)u3%E2k4UYGdsNvEPpK2=uZ=PTP?Ys)?Vna6fXRg({eGJ%_Pxv<B#$T1IR?50BsW^#_2oC~#O|CS7qZ?LW}4WxZ!Wz5!nFp+D0oaM1LI+ahIz9r;ePlWhw_dZI4k{w3y1Z)G`=Sj>qu9!}=lJ!p?#aUJY9tXfD%!=?yM1+QP<**=3!zTj3m+6-sajJ#&=8Qf-mIf{thD#rv{USDcPEk*7=mvDsgk%?6_Y}Kj?$}Bol+h=X+Ymq{%S++s>;0p9B9ZYsp$JWM%h4dBNe2#K>l!u<BGq54_Mvw7g9zatP+bVklOhY78nd7;Yc@n13G<ENAE43+_NL%9ZV#RI<q`DBCzo0h1zL4fJM#RxI=$aYF;%R?h7kJ3S3-6=AB~eaHJg^!FWB?;dT$EK|Va=$L+kZUsuV)Y;l@cr3+|ap~uZ?Tsh2X^|2*|!b_Yz~s1LYS}=D?)idmYaN3A$!@`%)MN*_sYU`IX^nJip|;o#`o}JRn(zpf>8R7R{p~>y=gf(7CmQk7u2*wX%QtccmV45#d<L_%|}2<XmUE2fo->3c#HwAK>jfOr^*!ORuUp^|wC2Xs>@SC{UP82T6PzKy27%N0#s!x<vFb7+58~z_^{$Lf5az1s5RKU+Vf?&ulnjHS%wB>EFUb3l)kBN7^}`f0L+v(fC?*SNrlZD5<2WDo3KxcPPyTgyz10Hwf)4$=;UCliC=%ftv#%peBjX_rR%#1Y)AV{Gf0~kiomBUn%hC15NKvDB;Vo2d;pWB%**!YsDndvGFp@3;D3RKqahx4?3drsmJ-dZ|NX>WbP`~bDd)_V!04DuA?FO3bwz^eviJ7E#||Q&}mEd*P)i!DNeDSujrGlL}^zr{I)8_OI9lIug8|au|*qOA6;uy$_KHuUon(LMvr0+7R*CfXE7p2eIt!tJ;SNhc11<2)?t99dd;ZOIVASfy9Oa-HWU#!$ujd>geqzl9*OCaGWa?TM*}9uT!D@(0oIcDG&PdpUG3c{S?JTEQOm>}CBSHM+b@P<$>4Hq=Dok6hTuphB=w6R9$dJDv@I%s{B%jzRFU>MKbpcO^0fZb_ZNzOYdRi!I`gvPQtYpau}rwely`*<4eIxL+P|UL+uFUCkmmt6By;C3>%2EpC_q8G#RekAp%QHIcR=R6Valeu8*=fH_mP2Iv!DbHVGMcca{CDfHni)&F{zhhpsL^PaZqTE7A%G_pON}!U&fi60=xQ)GXgJ(T{FHg^A~EA%~+Vt4@qHHU~{W-Zfya&8p&LYvhB3#Q*At-v~Wna$6)m!0J@6enCaLJnq?)QY$~SYvZe}KNu?OM)@>(EN7Yqw(dR%bHe)#wTRv0%TI7PE(rv&|o4Yn7yB!Q|sienDwJX;8p~o+pbl0G|BFXVejugd{9;}*wk$GnMrByJNw9gg4CsG9_A4kOK2CNQ&Uoz`niI-T>>HafAKdsMA<&J!TmTNjO>LbHP@ZbA@qPn38MFS7vMP&9wyHA;lP+0OKlfz%g@NIK_XbMQYQ~4JNU4D0!@rM!X2z^Kwuq8o0Hmn3Smmd)i7(k3=bx^K6FmC&hO^_N)*zmoH`%NesMb~Ewfkujyg6C=_nVQ4Q%}Z3K58lM|hj(v*I2*%?DXaWY$c{#^4So4TcS}o4Uuv9PSe@4ir-UW>zV!5uP9>!8z4t<ME-u4ymrO&Izf9d-lOf5H;E$b)AGLZkKGxa^@LMhEVv<ob1(8+E%p=s(3q8w|Y9Rb-u>9l%5yRX>Namn@C6Ft2R=~-+SFBb<`Kh_Q4O0t)fxC^j*G7GGbPe)O6PRgBT28+is8%*qO5@wCTI9?vFMKn{S50%iBL@osyJuv<vj7C8#4p^A|0E!AL#sjL8U%bisj$!Hij87jCb0O9`0Z{HE@~yL+S;5!69I<Bg^N51hDH*HB~L`ilFqQ}jKlW0+R0;G+0ff9hbuH+WX4d-MyVEJ?O*$5(073#RU#P%WG!kXY<iBi-ih2~zAu{*65TDL-bp3*R++NMw|B<6FMXRneUb}3=LkI^vnU_l8PbucohE}!=F7-6!ca<0<P>4lcnGt?0p%@QR@M|KNSvT6Qz%5r{;%eNO|AcxF-1=N1~ieMuIT|6<CknzWE(&W!%oOYH-g54{wjAx=HE3PkEeh^%o^-)=x$=lb$Xf&J9n*Pg^;T2=5fyLuCEY)_{MkOvb2BN+jdRH@>g;Kj#hN2;v{v$Eh-H#-B*(2M(lmm_rgxPKw>~SEVSjc6#D_{JQf^17?MY7BF^Ql7WLXWLyK!37Qrsfpw0j^+U)iWBowv+P+5erjq*tsdcA~vWE(+^Dy0*^)8-Jx%m00=qpQT=#iMPvuwvZ=f2QcCpcS$El|erf+8vnCH_{HCeBmr4>YtxkA%JdjBzQL6`<(4;_@+Uov^=jr(JrqMs;(Qy_h=IEcI|E3lrBv_B0bK63VzThNu#mrr4TCE;h69gMh2#sB^dWF#e{YXp#8Zasl~&pir1O%JBYwDo{F&{#m(Y-Q#9;J5Ya+zy7<ZhWd0PRnwZo;@>W^b&o_hc#wO=Atpu{u5Q2<7Q0u7qi#)JG7$_l_O#(Tt^#Z=M41p+elc<}@^yJaH-=02{MvR2Hozc`=DQ3870+s$N)|R#GLt^SeF|{N<l2RzW8_ToD@YtHBR$tGwfLt0bG?Lj88xG>`={bg?a)`L^E4)-*b<YpEqrdA2XRt+d#<3!-tb{Ksz8XL9ukfm91jjRqm(0a)`WS0sQX;Awq7sZ^(W{$Y=wU3DMZN=hDtPqTl@#;?+wa$k;M7~?)RGryu~XDE{XTDg(E15Ki1fK$e9|aMDY1-kr@i+I7gYVy+n>r3R(93!mjD1GhdKcdgB@y*wJW{9cx)ptZXazt90M6&WhRni*$)`5&=UVqrdEDL66<BuGSt`T^h<C_q;>czBd<SHgmel#w?G5%GDC^QSR=ysOtD?dCDqyhK51ybaf}Woq~EyfMYTDAPzbF8MqMSEfU*(ph03NyRnn-r=!TnD#+lq<V!Vvs>;(t4bCS-9B%Q&Rnt7o@$=YV23<XyohXpI{w;>63qj<%qgdWi~Z+3A$B9-552q)o@_Kn-j93pn?@oji=T{(m856mu$U$6MBR<@lq?5g9%O(&2QN<1b~!9ROpODo-&x*^bwNKjZ+lcxiB%z*t)XU~YS^#UZ2((H86viq2CjpY`Tc1n4+X9r1b`0~ZSDkrCKAZ(!P%s%qVR=3eQ|8nYqrAJGHmVp0J16vZ~d_n8$J$GA8m$8}t^}lk{Ulp=Ak}eQofIOC#PwY}uRW_1lef?BX`~whSuyYdY2uY>XIm21C5~_Cc4wE`s_y$ATeJF{jc;0Y5&P8A8^yjG9p3*zwE5K|;%?k>(qhu)0GAaTkc+v!5sy`4xejNu??!z@`hjr`?Vb-dim~fGxUm?q(;|N&t);ZM%Jrs#eGgtZ)OTNsJ;{&6Q(rc#bBA$vk?G%347Aw@N@of4lHI5rZOO)OM?9my{us0i&X>VEsp@iTayte`a5bmq@3ff)`ppk%qeG2hVPWH<1Zb3DOyJU;yzK0bC>5$C$_pZ>FAgq!N9=bWGtYHt`ka@yY2wEJeKDmNvxV4ee1(>e9J<nL^Z%)UyWf$&-Z=9A_BcFe1u{6o~qbztNo~?r4>FgzT!It0W$C`R^X;5bs$_vzw$WrdQWK2cs4S;Z(1Kfd&jn6a3^|HNlPRdcxwG4%ipNQK%*b8hQA67}{1>e%lYFc$_SjNxui=CVF&}(p0iWm+NU}F{4vj`}^445Xw;+7i5EPYY+vVLRRwhY)Au|xy$L=E8i^!41KmG;0DG~PZ><S#>^HX>CxixznPT1)B1;4#SL{rz`)X#}^D0=zCGvplGB-gMEAakxiY(qmr?@}1uQMT92J0lbk>2z`5nXIF>BAD@KIJ$5Zi$!DBxUZPl`ZitBJq#Z*He31*J^>E!0t$=F8!`3}0t=I?+TZ+xKgq#JQYXP-Fb<CYHCMTt*>ia;>h?5T&(N3IzgN8K-E&L$&{9NPg5~6bc$e_zWyq8_>PmI9h4&YD1cpLZ{y1Ay`$nMZh(1##=;`r=wd6q!be*w@NNVT^L>D?;KBBXIQaaSbR3c=}22&S47J?NSgC|~Eys8`Vva%JO5O}Y9;yc;B3lxST?=39*T-*GVY*qpS$G|Ts;KT^yQh`jWv%6_Ha$d~4NR%xU)^eFf|%pYQ27m$;TIRDd%kI+q0`<VgCAPF+bb_cK^h-j8{caNnh(f<U#lKDBvC5%(HWDjfLAo5#b^NO#}a@`SuWl^Z~0CjEvkIY{?%`o#(GK)JJkN)fLof#5z@GD!LiNU200o18%xhGgi7!a7$J7`XtA=Pp+3a;g?iw`SDWs<r$k=4w$L~8aoFO$vw==QQyT-Ig)4=p*IY-uISbZm_)CE9L*pRZ0`&ACA*&cn?wf$v}(ml!Dbf85U|%*+l8EGW+O$|yF_<jhG;GWA!(>CR19M`Zy&(;#owGS&N=_rfckoegnn<=6#2HKFq6p4hu36pfaEzy+7`p|{#9VmE9aLtomdff&ign6}shKsG8-bbatDvA~AZl2d$lSS>PDF?T2hdsb%l;|8QHCduK<UhgMfR!LxSRyh&NY#|O2#8;(*@V5496-je`d=!s`7p6z`T%?fcJ_111;K!?lc&&j6ZhVUb@E%H{K}Iz&1HQ`Ypj9B#80k&iWuXw-GvaU)R5l_3ot6>FF)#p9DDC!+pNowItyi9zi=+W9ksvdmMd%P}RvQ{8=#}IJ)4sI@L@yNB{SteQsR)QFF@ocAF8#twpdv|eV}1gmv*HK8vtz1y!UFdM1krU)p94*xNO~SZQ`mpdD5A6-H|$O{=)Zf3bl}X9;{T<w@M}?^ao6v(Y4)pwX!>OJ+-M7nkS{CnQv?}S){<^ixD7}}_$QlCc6%Ddm>u9baLt<O(MhB}S?5p58~c!2RwYGiirhBcFz`mvVIL4O$pZKpAy%ND?HG?w>n_XfvnV(Ma&u5Hmx<Tcf00_!wq_)Rrg%aGGqa3E46EKt|4Z7&h9Kx0pkvnmiGW<87LBv=?j0d5r$>=g^1MXfqWfCObhtH{p`x8>fiy&Eq53kkuRtT+Y8NU6cp_jkE_VyEAJNbKk&=H~@Ct*$Q2~(>S??LWkgEJf7R#n~hfuw`hT)m-{Y`QM=v`d!QF6Yr&>h_8tVitO@5t6`Ldz>;_kturp8Qnyw>;?6320mHbVc5UjiVIgw_alO!MxD=&eOU9UgoXz<OhhUpZpQPyqcyQ-p6aM2}6u8x-O{iRHH(wEQnTrN{!4NR4a7${CJu97G8ac0;oW??rJC=A(j^3QiNXZDU8m!Fvn->^8YO49_6nmw=GQo5=I9qF6M`sieGJgh5#DElOuJeM?|;jSNb;mL`WD@w+w^lS(kZeFZrM#j15-5V<1imum!kUpabGvwq|0D53?`0bSxGZV{1hSeO+O&v+pwS3*(<?EGcufM3=@jWECW<XLmSF9M54*W1djl#thIM9!h`$^hxEoGZGfnHV?gx%b?X~N-!==Hx=|;?78U)v2TC0#u5Bkabg4!fdr^r&;156n`rQW8}A-JK}jOb+arVVI{@R-UR6O~BK4Rsl@#T`+21-D6u>y#Rvg(h1maB&q-#|u@}$0-PlQrh#%{~kOOxAYiZa#<rN#-7sXChLzL_<Or6C-Wu%-DhM?y{6%V7o}lKNlM?Xqs5`fsTE!mh9Ol4pYcsE_Y<vL*6wKH(AHbp1rKnz4@D5}+Cu-;Y%n=Vg1rg4%l5d>8`HnzSV5h2Eh4MPR!@>HqEzHO$m{^UAr@jhk$)6)!ccO!@P!K##~PzuzYy0;J~XivW~rc8+XQqs~zXNBGg9LQA6Z`3b}cY(HlN4e7_D2e;5$x~VsOW6RN>ZA45)=QGsh#(<rnyAFbv<DYe%DkaXHNC}513KTN&g%E|6BsNfzWOK^_bVmev%$|z<GeGw4kN)6^1>pTg6@w@37Hy363HK-r2%Lfg9X~yiy0+KpnFa#7Rhy?h4rVZ0K`0~FXUIKy&`bPv0ka@dx+sxc*fEI#$gB2WCIB3RTvM*r<~wjsdMcBB-y};P3@7!F(@bn4Kqz+wV;{f!uvvQ{!JUUq3AVP!pDt{6TK`LJhZ!&rHo1oIt}?jJ62cyTe=+M({Z3x5Spq|sP9nsL$wAz^<mun?xphz(t23wES1#wqJMgp%;q_kBLGl4xM_C4aj@rO(FK^3Ky-i#fBtY^5Wf~HXHgZqKxztl5>bM$Vw4(T+CectZa<W51k<dKfXlnUOVl?pTk4>Oj+&giY#@1S4OkkF3AmA}S5R4WbU|G5Nq+|g+Y%^3vc2r140Mu68le(k;()uz|I;H}{EOA+uOCpcT!2ymNU_j#H^1v9oFDAJyQsa(Jb1H7=A2CBwEI|q0N3nOp@5SHEz3geIraVyZ^wFyst>0xocNk|f`-%lUPd5(LzRdx;^K$sIT0ma3>4Yj1tQc$>0YVd-w^wezN-+b&l;oxdgFE}TYO|>)X_|<czj_;B@E&}{;;y-{;p>+eb46aLH4;c=o$xU+GKLcFjL&z<#x)5Ow+4va|08&I4kiRd1G?DvuE@od1eRQHhJ<YGaAGn`FbIj7RJ2-==<6;;>>xNqL-r4FxtGy~MC6mEpSLo<)51yD<EW}hNdz(sL^i|$#Sl2f9E{qg!Y#Ny1`k?B`!@=V>j;Vh?JBdOwd_&lpY|Z;%p{v>1^)@?1T$rGov@5Aw0$V}JpSo^Xgq}>Gms5}x&|7Q5X#v2m{U3F2ITB^)F8MpubE+!Oj<jc&)0U^tZ9cBM*ihJ!9<FpyX`O{>@R8u7i(9rhxlZsmrEJqhI_(&gpg(&C<p}U&8R6UOuh}65|9l{zpM`MZX|>rUR#}kY8!kc!!`{`*h7^xmEd@WU*h-NNQ<p80kCgG$~hC|-{{;yiv@9ItwKV=FrKevHUl<VQm(8=zY(dj;jd0IAOw-?#H6leQ=%>4kVLONYF~BG{c|1W3&sk%Fc?3tk%%0O>BR#}*vHl}Cfzj$EOn_@QzeNE(vdY~JW~mUpxlv4(KYxs$|>s;jlcot)lm*|DcnvqwM@aW-7=m$1A)UdtllpJ$t@Y&^C+}oYWbtcL$Up^-eG*DEAyP{JYI&ZwJ2ob;(@}@9*J<)kb`Kuo}s*C`jPF`<64;hs%(?&rHbfl5wx%lv@nSzYQH3y52~}&9uN^z&9fB3UsP4<6$Xf2VLpd~StXEE40IA_>3ha!p$1OHrbSWDhND?ax=F7Of(D5^Di(Y`l6#6Lm9nRWP;}~fJVkD63qAasV!(4+`M2FchXFZ?EKKPW@~}L=`y|c290}w0Ca42;XXW#c-F7HWCsYoc%2D|gvp9I(6C}$PS2gA<GPlg)bAwzC2yN!BwE_CgW9C3;ai^G9%=vhUL`jQ5$eJ8%R8~p`v=zV~fOUyHr#m=h&|1S^7>DI0#<33niDE7VVr>CaFqO5>52#AkmT3z|Gl&)+8;R`(D^9yfh*du+)6I^l19g;7u(5aKp5mnqS2l*wR`dJbsx6Mb0JVt-UeoRt{~cUv6UCO=!>cHz({Dn)DwCHG(A*tp9i53`w?n?<)0mY!eGg2GY`RV!C}=*6#5<(ALDP<b4c5vb>*$af2kJjr^Ymg}nnJ1y=d2(MU1sMjQ+ecM*>lTuXnr!(tZ{^nEOe(d10}0VPrZNgDGfF}(LG)uFQ}UXy~I_M8#<FNx+A#D`R@o^Hi>kP|6(-mI={%>GJ;VwjgWCQj+IYX^AJUQ)!-3<xM;>MBnc$njorS#m9jHDhNONDej1R@k}f~)!FV##9PXqhbeU&1nY}z`g$oYu#_iK|kKrrfNmb|BYgi~d4Dq%9_!?<71|B4k`Nlph><?-p7I~MO3cIlqE8@%KSFYw)jETkf4+PVS%Zmy6*0pjQK<#l2vCQ73B%_DHP0M!gxJ=_9B*=pezCa5lr`<EJzQ6XX(Vz6p^PX&%(X}Ek1Vr(QqW^>B#OSY651H~AZfw?ElPXiuM%wlO+R*51@(x+>PFOi1x9_`5E;RYtR7Jhz>P|5naztYD5fh_PC6aK%WJW4nu#;DVLZ@@?YZ$RtJ>(hW>_EKOeOYyj2h=r#8d?d1eB0&j+Ozg2;RKY9SeD3W4$EE~!oka5zR!gQ(JeAE`=EiO{aI}sj}9+kQep)+EvrGRqXm_K@DJ^2`LDV(fjUVxJ3^7CaQQYF4)EfwMv$C>ih|q$zMG(Ia2)7wFGwO;eK#CUu}5>ojK1htUUwNhb%1~-v;aGi!Z#`|J>WENtZ1@Q=fkmCo=;FJr#q{UPvX+mWokzfKCioh%Dn3`Hw3-%(lB8YBB@Zgl%%fzrzLP*pP`%~vqy$_`n8P8hTsqjt;&Xo?IhdNcyDT@QzR*#E-oR+{x{14b{m8{m>(G&O;C=Y7)p$0Y8#kWc^#aEDN6^O{Qo`F`m0B9a<GY;T&AUX`G}45qA4dVQmZlI8596FqbsX=#X7u89rpR)9r!*n&cluACaf#AU0$G8-xukjh)oPO_Tyc{mdLc(Z&7q~P+E9`W;nMA<s^ETUUE#;LR58H|I9T*7mZ?VCJOXp5(97tGt%=pG!6~GLoFTjzxq61L8CGNkDvOaB#G#Wkh~QRZ4HV!xtt#fUUM`V(b*Zp=4vcnfL{Rf&Tdph0z2>GZHh!rq)F-DSjoUfQ`Dcnw6qnjTQKJiPzv)Q&V2SW^ZOvt<$o=_N(!H!2PomjCIWYKbj$a%9~G**LF6kI{+1IKmbZolZ|G8<FfQu2hZe=z?y+sxrpdwyW>Fm(6{OD>ls~f4-w;e-^B3pRFoim<&+>(BY8%R?UAU=?+e=U~;s$^(Rb@px=qenhDG4TUyY9?3-zPa7Epc4U<M-X?1d@Ti0bwAP1qHk(Z4LJor+7AhDYR??Dkq>@S!XUqA`=Ab;c?daOkoT;HMkBqx<CsiybNg}huQ6j)l|4=#E=Hy<W`=l!$W(=^dZjPWF8|sB~jz~)2EEK2rQqwx?7IB`W8U1Ihz?^te$VlB^hTeMf(pq=5>TMp}`K=UyhF%cOA+#+JDy6@m+y*T=6J-ECz0GpeIHd*l-EZdA$)kr!Q@Yk?melI%w6TSjwJB@&b!+kgP^%MVevX{%};lZ#XG-F!!bC4y-YGmW(QdQpK?d&9}!W8$x&GF>w#7&x%i5uVLf?(I4gaYDtc)AUa@6GV{srFMC#9etAXC>%R0VAd-Y)?cw*YpcpMIM6J-V|Gb3wZ4Vs~V^ozy15s&--P@xA--hi@Rrw)Fe4S!B7`q#G$jx!E#g6b)Kob~0l$rc;z?)?1G{3uF?_Wmoj)Pd`VheR%!o%?8_Mh(pgzKKRU?*(Qc)wptURSPp`rfQ9)5Tt1;Ly%sSs@ocs4HfM-faHCt%G=L4s}8yu+t(Ves_gw!_vxGWOu?vH1c|dC?V8+Thgbq#(7+lm8+H4`yd@hJrwCdSWb49silCXNQmwoO+6kk*8%yC{tKIH^G{X_gs`-jX`$x!Jx+5fdX&*tn!`0TM1-qbPn02f!#e36a>vV@N*RvBikGhA;gmEFy1l1F6c7zSe%E7{t%6Onnk$_5_*(}g*$8hyR1m<q1zRqa-L{(qw7s(A$#ozegbWlaVpjuf{q@FXr^2CkLX6xC$Re*`>C=iReb(U6`XOQrL@$K%Yq>L(3}rDUVA2)I1%?9wAD&7^l?0t?bhU<K(O6jGozKF+3Ob~=^#I)o*X(igfoSAJ*c72G&@MNDceZM-kx^{c3tYLYCOvD!5~0)u1KyuJB@i5(!<76~9XLrBLCTHc^zJ1iNP^6k;r_eU8Y35GbwS-BIDqOm;J7XF7|N~NQMgRE_c<w#fc4A6gk6H_=CHPIvl3&bU3~sC`LK495fx$w@~D9)NS$eHwj295EogO=_v#?pd5T9+tX2i6L*vk?sAKb)F;}J4q5g#PcF1sux&>)DEG-aeld|YY>9MllbKs<n1r|R9x{Pt@Kph)3lVYa2<FF+8RV4L7iBe#cSO_qr!U?emYlJS{0~~xY9*MM8*aRq6u?B29!__UEBZNrC2(vYOqYkuyUw=@Cjz{5Zj$5DsW*obr*t8oe=U5(e<fDI>D9%c1HmQ3!Zl;qMV_Y)<HG``=9J^{VpA5%zpMyf^>JeBONrYfFG&VqGc`96Y%20D;P8NJc9Uv6*<{(U=1u$N*G(V}#EHOadr2UAoeQCXY6M&Wrv)rirG0<u*Jr;9s()Pj|B<zJMF9%?Vz`#WOf3eN4S5uNx)~zfx!V11Wm8!(;>wt6M2-=W3Bq$YgGnD+=h1q_mOQhmhN=$yb5u2kvc4N1Mq0hz`wzIo@)(}i{j>5gTX17h!U%JZ*_0UtG2=NTGOkU0?0&2dAPumPWZLU!qxZ=fi!fL~-PyGsp?Jip0NJVF}kP5!MG@@a^rxgwzU=cn2-Zl^xC}iiWN-ti|$q~L0h<c*GL}n$winNUEB_!63cs2QfOMY?uy@62>jgUOodm~E~9Ck+Qa<xnP54NaeOAU(I-lukdFZ)8;<@1Wsvj)LGLJ^*t!C^1iY-7U3R8?o$mlKdGX@k?V38WhkOs}3V#r?Iv5xW*0Y^DC_;d7k3d5WF~o^WHxGI0_iFKP*+!7Z>h5pM4{bap?9T0lFK$Z+ZY(@;oHFNvI#?cawcXi7Dbo~S=&Q%!)@;wr)l9P7{6eRAo%@AxIHZZ3fU9c~s8Z!CILjMGO1-<EIxM2`IX`FSc|#zJNlIo{JPqsHSV5^au-A!(Fi^7&*|INfLwGtVZ7QUQzE`naZP(Qm(>t1Tth3sSnZ+frRfrQ|6@&rNR2Mtl!wsf<9=D<`U-)oh0O(rPsn&mA`|rSc?OX>&df{RY7=YjI+)2rZ!?leLtLGU3bG`+ILBuMEcz7(~L%2rrZA=AGP(qYe;IU!nVA!Bu5v77LVJ&IGmFt%rnYhOjZFJMPb9W|3mVg!~=*Q2cm<$#WdW7t}?jy$b4c3CkQA(j(M-c6cax6nW!5gVchBXebgN2COu8OLc+{Agv2nppOx&uPxieZ0;LlLkyc07y@mHGc*u@KgHRHwL~5B2@AB2VP^nVvEh_NkZPu30?VY1E#tsRZyEnuY1d39Ap++L?hzh@(GWXNK%ro!v`dwm;f0f1VZ@lC87scMt?FB32!<fgE0Z8_n3=d;0u@Ws9MZkOYq*Qaq|7I1Mqb)ExhUKac?N|{`urcIF-~JcRE{hmf`&eo=LR|v{v<LGqX_3v?2Z3?Fw=A$tjoDqOG*UhSpkTznsMO_8dlq(@f|CMcbc)>J~{Y6MR31&-Pb<8z+7Kg*v^hZOnrU!ut`E}4joz;fc7q3Nph+<2dN0~2V?)PB1)^<sLlQG3gmd8^i)MGpz{zLs;DSf{18f_VUqVUKC{TUCjCG;Zh{+s4B!4;X2`Egu@D)2SBDqQ#bh}Qd5(J?S0#!KP#T=kTI<&fd0Oy{z84U@0)>ybSuh%g9(#b0%V-=q0)v3Sy?zS-H5W8gXOjJ3Y&F+VvZ>Z&qX-ItAJR~-R4JnMvH~r>J}*Jp*8PQYw6Y!eeg_2#Jx;>5Oa-V@7-)Vj`xNO69a}~FkBKA@yk`!b!%e?oosfK-K%8o6$(<dFqeXEz$gLOSp&Uz6fB;0~U?~S>@ts0$!<FIax<B>FyHr!OCn9H5+qF#_aXZj2$XKaV*HvmWJ;9*gzp=0VKZ2h*C7gb+t~t&yXb=@YxhsB?g3*D+GumDtK-BhICOrnKyuf&M;|U$_W7il(_;UzPchSve8!=chA82TQ1wl~$7fcU;os!g8O@g3eQ1-EH>iTf4i@maF^>z$!Y3-admN=S&Ayj7rKRO?*LikaVRuV-yRR=2p*SBMx+wWQKK7cGWQ=~4SDz15DV9|VtJZAu~#`TxYU4R+^f<tSJ2t(wkLd#lz_!tqyO2Pol(d%;0oyZ|17{m!vOp9X<$rSd~X#RhBLDl?#&_oBEKoI8Pra(U{@B^ge1`OIkBZ;~Pvy)r#f=rGS{caBga?Ae%?g7=*^mV(MP`<g`UdslzZ(nI*VL7&+^cXe)3IS@FK#D9dH2AhPP;l$QlV_TB(nh$01L@j93wTgm2>RDAOnU`nUJb239jOSKt%baQ_CO4%pD_bvh_(iqAv>hZaDC1UAUsXZ@Zf82EtLGqAiC_W3|KV0tt}0GXnNZv(J_MHg)U(;EY9DUXL2%?q?BE8#4ab&5N+Nl1lRUS3{=7!Ak%sX`Xr)&voo#Ah7&f1hG=0TAN*Y<sKag?3s;vCp7jLJ%d9vMh(e5o)q~iNsCZcbYh&S|c6R1%ibkFl`sgb<DL)CuVqMEjM2t;yo)&!{!4Y~88Sld$(C)=0-Q16j4`;!sA`fP-EbT)rHbB<H3AazB+4S(WE+R&%6z%C9nP+2JC{c7v<Kx6@?(zL=7?`ZJRXx>mvo7cXZ|e~Qwf#V%Tks``ssjXc;sdWa6p5u}e2jOnckFm4KI}t#6b3lCBNRm@9JsfR^>!q_4<pDMK~1ZO8G&a%>_}4#Y(xS59P2cqyUYUEy0{bF5jSDb8&LclFc}|6+pOklqB327FJSw}MHxV;q$L>);MAHI=I*sGlI-k|CW%WBu?V2+@#tpQI9U+qOmKvKAq}Un;#FBwc(Cz5;knv@ht=TR8#Oa86B@S;Liz-O%h&_w+pepl`I~F2n?{oWumJ5VDn<a_g;G%=zzn@D!y7RN!j9-7p*o07tx0~Vjk7}&RVdsJeW*e&y`N}7p&v*dr|j?Uukxzal=l<Dq6yEYw3|J#S-9y_V9q)e2c`GZrVe)K4NM2^rsGDY!(o;iJt5jLE2E}Qn;K4-eQ;x;HGpihi%6T{#Ijl2M7We8Sn|w%;}00Rr1X|#1xk{N>hr6ZDZz$4D!9;L0!wpnYyi}iGZC4s!A%X>P&2q7qB>B0qS_R&y??~<NH?Z+Gg%{_8LdONOGC%*ZY?7Bw3o0OtAtB2Es<(bgBy*3lze*^JUv9ju|Npwaw;uaIa(jT{zq)7#(j)C)hArYJL-<jXHQVl;szeNA?}O4nIga_kO^JF8mxU(7c&M3ZIF8>>5eIZjfP;v0@?(UUy$@E!slXP!|wn$U!Lj*3I~AA7|h)FDkre$x>hm>JM91SgOIq<^Oev(8WfdSAg4L;prubvCO5eKt6NTcDM)6LYB}j*;a2kb_(!hE?&IC1H`}}F7paGd@`aZ?iABccQBe&O;-7fZb`XE9G8?Q{WV<SYiAdF@zmtPX2~%L%D>2`pE542Z!em^9Q|4O-9=BasFZc(BgH}tY3rcUMzZvuHV-UlI%|m&D4>{tO3=(L#*_gu}40JnXyhV<6R^OcL7HX16q<wrQT(E6TPsYX6AF0H_V-G-<r!(-bczPT!-gNVqnfqt`w8yIozMgzmOqINE5bI+MbRK}RS~L&ynj(w<Oyc@{s(zua8F-5fC!BsN?UCQryIHZ1G4;A-UcK}@PEkQp&2cdDcZ@R5C@p8r)nJP)-CZnT4ckgC<{^{AOpF_j*Vc5JNvU`ESFlD1a6Mc|U-<=TGp3I7s%XdchduF1|CxdpfMtjIJ?9QSYlmC3DTaE{9D|#%7iBL7X0L5)GE0KdOgKL&88M7ddMyWO;>oL)JwK=Yb=b<xvJQd2te21f_kP70F6S!IHXLKjaYv8t#rDQ-OE7*2qdB>C>~ioetDt}l(QhHS_E-DQN}(Z1v?waWHfo9!&eYkJ@&SE`tnKG9z(rHiYdY?#vMyl@BlOFk2|wpXFc0+tWHQiELPi#-5GDo%s9uI-RNp_GHQ1Q;G39hSrktzWT}J3KS1_fSUPy?JYBcT$owucQi76P;->~70yIb39Dd-U>fMghE+zTT?WOncjyxhdE4DjAbNb2?b`<?QLt8HyJ*Cn+u$kMX>d06%-P|25Y-IDGf8;rdnA*`K)@bq3=`3J7<@hE2BQJ81@WzTd!@5ThmFpf);La^Ol#7d1?pJV?}WO|MAt0c1p9jl_xy6JCH<6*$~Aqmv5$<;aDqSDwgMWjl<*m10ue;~>hNs(#%nA-IU2_8hbaA?8l-OlfFVz$fR6XOFB0H}st#n(=mgQE|U^cyISZ++Tar(dAPW2W)7C>3Q2yJ0takv}#scP^Gh$S1S;D&Sa@Kwd^J(4x_kG6J>au=AR87^m}KP>U#&Gc`9NWaq|EX`MRJjJrhR9(6VDQit-)g2wJQVp<YD2Pati5o2a)gs0eJEGWuvS_m=ydt?83BA=M-!^DqPIGk)^^llmtsV2Wr%}`f8o=_O^nM>d7`8}*jlpn1Q+}x{yqpQiA%k9$OWep2_kY+4dfpeye10S&KYY#o=rfQ9*TACC67;W(tBXHM;a7{H@pW1w0sGGSit%t(A;z~Lr;$$7cH_Zbz*y!+rrxvAqXSW%VM#=bt0FKGmlbbh6;)xIET7FQZb!$?;sc^!77$c0c;Q;jRKY`BZ*1+LS8D+jcuj2saBL{=i0~jd=j%dWJ*6Rd;yz{xmr{Q;knhumJdEwhrPg3Fk`DOtiylm8O4S~l%B9JTV=NNL>)AfXI945!dqee1v9N_SNt}H`IbTy>C*dHLI={<kKfxt!8c}l1L*6)kC467}p@VGUtVFgNBf+2?dcqp!j;g!h=!_}nVk^cTDSQa6NTqf>g-!Bk$X6v+|Bh-HAV;`>4NWmyK;r&`+!Sp>jB(TGeJ4eo3vydrxcid+g<0DNC7{|hWqtjkhW73=|E-3%DQj8|u9B8h@N;`Q>;6atlR+v(VFV32km4T3xsWzZ2EYONW8Y!3q0A37pKgB@^5$BB<D|t<KdNh;v3-eA!frTPX1X9?~V?_q)uishZd;3z~$9UY`Y+oOL(8HV!dvx>`XbRCJU2Kc5p#%{8*ICsLR*Nl6%Za=LJ!0Z<IUgu^iqnbq?<}7t0;^(cnfT?s&+n$yLsaqej;)FgTUA4onz2n*YGR2Fv58Zh#LA}5k+BLEhEwKL*R(;Uc1I8geJ3S2s9M8uyR2NUOqN|Q=1z0dgHN1Wl`VE@e%-#@1>E7%YS1suX6;%1*4;t&*IoB&1_j}DBAPN>l8>DXYJJxZFBXng=1<f0g+jDvobhEGGBYpH*g&%uOGU3UiihV-H14F)w=)aJuRBEt5MFYJW5>bW#tJHz?m5nDx3o5lB}8Q|QS$sLv}WA#wK<4CjpXQneLydB61$i3g0~BH7)(u$b{RUPIwiE^5U%Lk8f(Yq)5e~N1eDSKZ<th;g=T=4WXioLM5DO9qwIjFdHC(v*95QB6GlVZqdhFa2=Thw7BuH*Yy7v`>nO^<RxEPc^Uxd7YZUI?t{%2F>J5;vT;77v11D%I*A1#!-w1sql4&OWKEO+HO=e_4yCBq*uB)a;T}3^K#`)EHmJiH_EO@duyiY-Tl{Z304}Z1s3X=HfTDW$}PjK%q)s=rbUW^YVt!wzL18=|+EYz>wCv|B<I%ep%TxpE9T4)pfqWPFysb=#9sU}bw2Gt-z@Ae`E(zclvBhEai-iy)q`G2vGeuiuQK2PE(MA|6Gdp_QtS|o<R027SJ*xgrPm!n;ufk4|yIj`450xam?0-ZVB3c$!3)jQy0KwR1)(1@raV0jEdQ+`R5Vq{Kzuk2goY$K9Ee|j78J0U%51WFx6U&{Ec8CQ*7mCCH!74yq!r@pn$9sid8zDJ82S$W3P4Emow4x>Iuvb;;;U9HB$d)&u$_#U8TDSigXG&ILS0%$a^^8Ry2+G8)kXbqw2?R4otSKeiga+bQ`0q)j{Yl@2KdRoLy8u(tenjvl+svTQniWwHAF;bh}zcdI`{lR{#tWWNSD)hXcen98A*Z*Nm{7onNk9B`L$83;9mjm3Z9OQ=vtM4xz<^thII@5DjaAZKXP{EX)kzAuRAHT4BJqrp{p0^p!Gr~H~p21v3<4l0wAxr{bZ@)&*y9f*jXvz<lA_v!b2~<d@sn^tfc2gs<Hw&#GC0D*H(Yi`fw@OmHR??AB0jNOY=<&BurMJv*Qg~95LSy`njeP9PBy5V{((peAJhCVwWPLh$%BmCMAJU}dYc!vze5n)e>}gm@&+f+Mmy{t9mz5<c<TIHG;aIEgC%kvh8~W>TcYBtHpZt0V14J_Oee;t&MEQe(p7N0(M)FK-bKu3WtLqUuA@z~ByPz~8l(Ky8@4o0sEF3bQM}~X`J5?Wqkw3vY0Azuvtf;K^u4C)sT8tjqj}hgb-=~S%GzIv39K9At;2?(KHmG;harhyl9jt&L6(uq_!a`1^s~GIxUlFckVW${p4a~=6^tA|92>>zjeL@|F)Gyhl#G)Vq>N~g!W~RD+7fuR0s!-q}cl%FsMXAd!2Q>@72>Bf{LxU4bVDW89Uqe*^&@WLs6*c<4@h4m1TH6egyGGWq8tVwbSKxEZ7CG_?_Ttj91c+2#lG1^YW{`z`xKajHPX^H@Bn=JfO%`_5#>BZGyAAh}CgfxG(jcWow8XC}gn8$2@*2%-Z47=+qNDu$Pk2G=2EFHKi*h~3uL`dVzr`7JpUqB4R{4^knax9o3+O3&zxG;LKq7Lv|6(tymwr2#RRiTUe`mRbDJI|nngXEz({|-0i0ucVqcFWh6nupWEIGkfp^xRRfxI?(rXHr}vFVP_;;|bOTj~lDDAvh{Cx07GLZLu@Q{4#y5?}mPaAY0>7oM=tQ${QuV$G))7gdh09fC7Pe<;X-_R~e$ID?)9jxVB@U;DE0%(K%rzGcim=DelqTaNqF?`ZZpt7?CSO497sIVFb5aJXBEB7dtjC;qD;rM{d4<d*Z2ls<scmVWkIRUUy&3<omoX0-&^+2~Z*Yfkwdih=+J;k42g55zEB5&Pi9O9Ct+vdKkrCTpW}vT0_a$_+AvEn;2oGgb|>w*l&lBpE<JOPmhFFbuPiI=R~TYE$(($W0LjHOAnVVhQ6>M@tVtBV*$jcnVU5NW>nUVMr;ZOfsb;awoZiUO=Q(jbn0z0gM4^0Tf-W&58#jK;f+56<xcOu4k_|oxcamW*whoe9HYD%pcP6n!DF}x`ff2oj14kcK;sgLp)|=$-_KF=bq%{wf{enKvU>qT91Jy9v%_XRWh7>gYYrc)O#|~=E=KZ%}OZxB`Kk$&ibU#)O;~6x+81YtRg8-CN<EHDbkx*T8AMw(W$v@u0dVutj@+~8!{y=j$T6p6hImlJD2+R4_!83r~(OLQE0;f3Z3YASR+FNB6jR4!t{>;7oMX~M8g+C5nu3xBJ1&ZJdH8nt0fPd3eo(^$AOTADosa~K|Vk_CL~x#N0jj&k#?dB3ffj#Kfj;NLs&hzM<zwjsWmN)tvyIXaozkL`!+emNt0SpN57()eeGVV0s%#XG?C|<HtXjMLorsh<J`oB(5jF0ShM!XBKQb+ttMfy7T=LECG^oJ0`gq4=C={oR+|~Wa;)rsXcPlQ^l7`zI~T6Y10X;Y2>FnZeMyx>(pJKGz`yt>W$+cH1^Fxb${H2P2r7MdI(<>XM<#7wX*{7M$i~w~<BFoVPws3^9M!%WYUK&%K~@p%>naJauOX`S9y4WDnqmrNU#fWJN&S9Et5~-6icCyYy~X;_Le?Q(wc08RsH!ZRm?F`K+lD|6>@NewS5zn3G);6;JJ}CWCgrF=SX6*0cEdpN+TDYZNxi^^?ga-W#=LawD-(aDcFXUhH8W4&{0p*)dU!<i!pm0j0u)-Zg5oh=BAF?UX+h#Vl5QQaw74#b5~Z=20KxzpTz~-p3qTZUpuqqZD9kx&q#jV6)>^83o8RO&n#W|iE0&1e2&8m>q!vd#CRnS0Omuu;K4RHme*fbqomC!5I)Om#A#ge$5<$^E?SzU5BJF^U=x#XH6ViNW<N5b={yVF~qeEIm@NCwjSx$t3;yo1K*$!i%c-3A?!HkLWq}q3&_jA_jM4LC|u?k4J4Z#UCN!A<h&UjID!cQHF^7(jsuik7Xj&`<GMNgK{+qvd;ZrGf^W9%(Fy46a$FcbzZRqk8rPEJDRk>-NV*^8_(S}^g#ELx8w-Pw6FCeC?0YP~lvjypD=Y`WfF`66@7%<M&mku@`JXWd!P$!6xFWO?D}_)gTM`#Icy8aDH0v*#s)k-e{<16+>G)%AKUpJm35qFC4fPaTO}gLahi_?S5+)6BM`Y>*r4uFq<{+Kgqp4G?F6Qa*^WaP)X_e-F(Yg!6)FmooA$50fvJi<2K9GXpVGW-cEeRVZceYvxi%K^8q`tTU6-VwsoBlrRHbbpGJvd>*iP;Ikcx;mJ|-rer-r?uATB-|3;<ov+pAAA`=_MedFhGabkGJhCR=TL+zEXEVBl-OoAM6F=77JKMDvJ3i=kUGHO(N+28}5ST=6r@KXF*xB@r8=D<F*xURmv~=_beOop+WNk`$VT~p0iGzKj(ig|(x#_vJ`DmJqU`tG-c7~P=V_F4_kA#Ybz)AhKPROQknsb_})M|B(>V$0-JthMhJWUM$3>&5!oBeD{j`E<C?X~pB&ErS%iFg2Ed^9>27BCK-3jvXzmx=KV`*iX@vdS@`5pnq_j5j7NrWcgvq8a~BNCx>OIGT*k0R<%R0OG*|0}dGr#`3@<AR?B??C{|5UYl>DK|umSU8GL71}hSbfk+AX06vlcwgQ!OW7(kFCL2e{z=G!z4qQ%Ar9EY$-|lpAp`UdPszgkxy|NI|_7CECV-}ijA`0Q#R<OuCjyU<cQFm}==NdNniD)OZFPXKfORF_%Nv3Fo1{(z6RKCK;S+pOioJq36W(p_r1kwe)MuF_FN>Y9MJXjE?N%$VfGE9E#seJJ%COV6QYo2VwFAkZv+KxHsGwSkN_SW&-@g8%HS!~h4j@->#{)ESJVyq0;uDRu42D`|bTMP-x*ss}~-TmBT<(A&Q4>~4;!8C;Gx;>eEUgVRR=ucYOa<Rw<XJoHi`y%Co>|8Gwi-R*}=b47hEa|2|f(~G_WDqdG@*tA5lia$A=Un!ad8p)9Nj}@4BLQ<T02mx5lSyO}c{ohNG>{L}!3k9g&jiFsH6B(GAp?megdk8LAOJFg0002XTF`<}yB`ai<B4;?Zd4HOIO<XpGtocIU0mByI+7uQ;4YHsssJ9BCwaIl7+5^SAi^mlD3Em4NI(=*z&7g0qbX6eZ;OvIkvc^Idliv>d@Xo*&<5ez_M0%Cnu4K(EJ@XoqYVN$`QusG@+wO^je*CNb9V26N5Oqowkt|K7W1nC)loJ&Lo4dlT2H(F-dQwIs`9s%z#YmT3AK=bFUnzsP$?qyUp<l*3hJwb!RwG!Sr6sELNijH<TlK(b|*KmL15hY0DR64W@@9c$)y>3EnAKJ^+OaU2!^vr9J4t=h(1yK6@Fdy`C&;L$y%XTV<^GYGvAnG)N(m;iZ_mIL?0BU6HXn(v!Da6g#q<iW(Km=&xf07LsGDcb^Z!r+x0#W_f!^{k@?lrc(D`KG}&}k%wR^O>v^-Y=@OezTM#$<37jl6&(qGN${_<(kVdgiH<;NqetC%I(vJC9ywO(De#6Uvvtuxu>-M_C%z(XDs<GAdclM+}veOL5e_P~4Swc+e3ZOKJOPb5c3e)nbLpnr1D0WO$CZWe{<BpeR1|6VMM$&>BU3Bg858%3C#pDyQrepj+RuAa~1XC7d0WmFuQpQ0a*BaL_Sf?OAzjVI`zkU6<f2!^4QQ!8P=aQuMk*)gW?-yU7=)G-GsrC16BsNS`d`FAJS0;(u^+4P24#LZVjZ?<~Y~4w(uPO0(9GH`sCH3+^0{iuj0Hi8q4o7@nFGTFByrPx94f}`8s?{5q8P`P1JOXY;+8wJCxe8jq<u-JJ7WWP*^r9xI83ajQHcB<G+b9fqC$fjlqtmFQ7&oolz+Jhqlb7P{y4C+uZkXZ5x;*{MTqBrGvnnRb9ngv)LVeGdIiNtLu#+Wr0>6E1F2L*ggybRLIDCN&IanNJ;(f?ij<V@4`Qib%WY3AH%KKpCi>s#qEFJRt<isBYjx(S7BXNM(yJj8+v@6>F<AM80kpP9{4QHpIZGnx3<$feFoRWfc<h7V*z#;;sEd*m#<F@>(4R+mz#%+ECt!CH4ByP@zXkTG(WZE-}a367t$Y7ETj!FocTkof~w30kCRQ*o(g4riAv#SNrL6b4&Q1tgG34*fKBMAnYC#E2)RUTBWHvUbJPk(&?qdx^wzUNOiswy@!-$Ftu7X6wr>R{AX9d6VKh9W?^c>xfSVzpCm3d0FfBtrUeuz1TnuZBW@5_rw|L@|p`)Y<`u<M5{To$-kLjro3l2KZ)`m&eKWlJIQpC$3b=8W{IeZY2m!(vS=42pM*^dm`_Kz4|1Wg$`5>$}P_7t0eD0D-kRx;4|NxLu4<tZ_l&^QC>?!FC};y3_Yd+;(XYU$?(`(>$##faUY1QTBY2o?duDtn6-8`1ol>>_&9h!Nc^+69?w^zlDF@Zbl~vKT1Dc$orz_d3Vq!~S5vX9b-C_h83ibF99j^`?gJ?6ynf>Cj^H4<^7g+?$|;w|^XfgH&YBe?Q*|fjA8l1l+@p=F!UcqQ{4-7=ue!5bLoOa3h7*yJersCZ>o3BwbAU_XkVWfDtAV{mQ9{09+#LE@$WFdVfo7Z~RLn|$_icboXaaPby2$s5pNMsq12d_S#4NtqzT?&pbIidspyqz)>Y57VcxT$@m%K0t^e0cx&^D+w_wwQ<)%m<l(0|nhbm*c$=%1e7Kc!Ua_Xq14bPRlIJU6Qbn&=l&qH7M0&|dXgr%h8*qk$`X+pgtCE;$F(1I13<r3O|1suwMDc+Xb}frM77!@<-sSN*T*cmrnjikU$lfy2D3Tj&UG3_+-3_Zm>^v|aHUbs{ka(=7T-d;!{g?%&B>SYnNq9worJpCZJOdMJIZ`nPK)I1Yjg)a?_=QPkZT8A0Q9Vw7*$3)Xr_R3ti_$q`)929-qD&zc4}b|^MwH-`futZye~NiS5NQKOaBR{RJcbHn3z0XI4IO%S}Y;xE*FjZt46WrjOjO&0PD{7^+Gnf6f*mZutw)Hp;eH%<P{9ZlivDHQM6FSz!;m@oV$7hH{vr8MX}5p8on8=e;i_}gfpn(Y!nIuWQ(4_YSN@r?Wp(;*&6=m-FYO#*DvazRX%Id|qj(IRXqEcQt*1&<U>V?PH6$i7(TEKWW)7(_}L7zctySxWyX^@o+QU;mGO9fJ)1CUUO4kdT;3VJVN)kq*2R(iP_31DG7G0<07*_CP>gY=Qwo0k+%rQw4VOj#-=5!UB8bo_aEY7PuN|T1M+H(E6|9I|<t!F~9=Z@8oq-!<HDPv<HIb_5f?kdj3ubV%4%*oMxcwG-RoLL=^#Q48OaFhV@24_(5<S1vKiq3d*RwQG)A&HBB~2UGqHP*Vt&uqR)Ud(f}cWp$a9h{ZAtv<uPHZ&je8Td#&gmLZwz-2Hal?!MeTE2=k0>JAIrIP%CAH4qm`j_v}1y4Qe2A%{CP<>Cs_(XHnRif!^hCubY2>4(qv0w#*#f6-LNLzwPK#@V}FH*K(4ZeR{!sOAYAq{|rQt%?6~pE&O|V(~IPgN7#_h{CaoFg&wb^d#c&1;@4)v4KO-C4ZhM<YTvoU1(j27=d7_%MOew;QH^|WBLAIvMdWR=O%sRRpA!msZ)KrDp>MOG``W>umLk5j<F?7KRBBWv&BPwJRzVJm7bGr@Iojt{i=R}Q(cxeVQrER2-_T-^w-r=^e|WsblY#?aJFRecDb!%xd7opaiZ4>(a=jg%aG|fBE8Z}2#ZOQCFfl{2&7rP)mDmBCFhX<(7~eNjM7q=z>em9;lGv~SWW-Irxd{X#sRuD-ec*y1?MYob<=c<IKc!U-l^4%aTARB3FhCpbAw?qyyl+@%1bCguAjnozEN(7Og%@~ta|NdYm?+RI!dQWY@`_n*wgrTAyzzN>EIPen>odYW{(_-Unoh48js+#=;@t%2B1Js0c}a#TOD==5g$8uU@~))G#$`9BA+3t<{N|dMktm5{OK;D0PPI`4T*-jo+~I25J1PuhU@K35oG=HoV|?hbD2gL)3V(n4%7opxoSFxIUpiJs`On328(|v@`l=;0#CF{nG@43y!_qSthWm8(f9eB+tIFS5U?YaZlU=+{Py+$(DUEDvjo|g{*u`#gv9;atY{bKEB^A`%04ZKMeCoPh{3Dy8icnyzs3d{fLW^9Q4iuO$QK`h-gwL8J7x>Ck72#oD&2LIvGkqZ@T#K^%Z1t4ugUtj7cT}R!2+?Gk3MTVa%c(z_?!Q)v)a#H+F5V0o-AcJJV7&LS$CV7{x7wsCH#p+3Wd@0*Jgr$62`a+35>oP>hXvTrRY{=)S-l&B9ef2_`r|Xbd}4r`YVw0+6GttRy))}7PPb*M2rj5aWs40RKos&cXv+!jNLhtb9>d%7Ht1xNy~)uE$g2XT<ia-WhF5JLi2(n=2?N5)!+zy>j!W$<*F%E06Vn=AE(DigEJWpw-ZTjYa+qePK)X$r>Ye^jIl-d{;YA3ZnIsQW_P;yDsqo<ejA+|N@MywkRIp!OHuAzf6vC-+XxkJ~R%&Zkua`X_!$7MK(RL~o6&*;N0;4IB#JutZyo^0?({vE_YB>a!7Hcmtcr_kOduz9>+%qot+(5Ku^kUZ7p@ZEcC4%Kh5k{sZ>L*jh_M@KMZdelx*I-<x&y(#m*+R44Rj8ljYJ>P}ijgLqyI)a+VXBD44FSDKJBzu!O=DS0y>EC4focX3T6>+upMKSmqs}y0u+4lx2RtVSVg}1dnwkVf;GWjrxq%jc$B^TkU~F7)1yOSIh|EhI+=QjkgXx4EJtoI?h-AIB)tf&<Csmj5Fvdar<Q!UQrGa{M4}Gk?tSlgDkTV*2g5SUH8ZdnG6d8fMT*+Fv*V4$EF332A0b5az5V@kPZnJ+;PASgoXX%?c#D822<AwdszX?6WnWjdy(3N;Z>SBi*x&T)Mmz>H$Y7V8FYD9SH7Dk$g2&44~>=gdd&Nf;ft)_o-%fX|y#zGiIp06=-z3M@wWeN0nR`H?ZtJ6YF*%=sOG09`97#w({L`3fw<~G!f)w~k@!CaoPyPXV(vC)nCAxsE{2+K|-9Jg+h2~)Mp{ZB99z|sx&!Fb=s2714uhHO9*V90RdLbMbeYLY$kC}zSmRNmj{7VUCgHXI4ld*l?#KWeLtN!q)ba49IxoOXrYzgyb=G3x13{(brnz*idhktIdAHBmlXSj?)qN*xvG24Fv~Rox2b+UTqW*?xgqT21<=@Ae1i*Md5Wn76Oy+V0olIX#c3*eZ#^myq^Nw$>7U1mhEe=%31l!=h8z;EI1%KsXD|4363C+MI%*590N`089+%AvQuh0|*iIvyUUk<U<^(=xlY-QS_k#jReK$f!e5%35HrgP(#C!D=6SVWOm1U7Y*f9Lg#=RAPT<n<Sb5|`^Aj|3hBVbpG+VqGl|Fh%Q9UBzH0JMB;V!aBvTGW=%F#fyGjQ%a~bJ`<Ds0tBb3{wc7}TmA~CK(c612K`26+d9qMa^FeC}1NKv%_leXajin0F={tCgFF)Jz8L0p5I5qEldb~OyU8VB;(>ipkcp+8@vDvm-az>6axq<G)flkEdv7Mm7wvo9Xq4gM!7H<-t)G?yF(byzBwxTqV@pq6VnwAaJh^)COC9%sO@_B3vit?dYKMI58ahe52Zu;gzVed&@<Uo2A$hi?2U)bnP62RXt@xzx_Jfy=8UyFTBiBT%tgI@inCL$>GycsKDKjp#pPUnxqI%;`e3kkV<xEC+EHDvS#5{oc#idGykCz^kMhpW~&@>9h$ATr34Ikj7_G#>a51hxQV9*@{)USb=2&ksMd!U}Ij&`8^px@`?5yPv@5elTdP0oqk+^BGcLnDV!TzP^El;<0Dx+YZno5Dqy!yN=OkrA5yqOoFO~ltp(+5l-Uehfu+_N$*DGNL$CdWHW)H|rtP;5M$yb8OfKvhsdY1FirRC8O*0i*<8k_0u|c#sm~VXFItA^w$Tqfl<GEtDRAdXod)d%9@s1iktGI~61B*~SKR_{~r{Df*Y^HAy882RJ428wNT-w~|Go=hjpn|th_RSy|5veb`_;1v;M&e^GPE476_F$=s_Qu#Q&iJsuO#C{pwOcLCzJR3vsVuVIP7CGdMKKZ0F$UFT!xcrm;sOEK3tavxqfYkP)@dMY?gRtE4aa;*x@z-E6Ix_ixDBxd1>1Dsl75O+V0t<@8uDww5;-wh+yL;YCm<x7Oea>kHitFGLFb&~Q>;A}f~9UQfA!u7@bOPaC)U6cFQ+3|DeRY?786ggsZRGvJUKql8aCy^ZN39FQRP?f8Xz4w$E<q}$Jz{bo)<tmTcx@X!>Kecxj92yk}SLq#!;V(V&|oSn(sk3{1&$NS1B5P%Fh;JU*Qj8<NuhS<_+Q4Yo8G}t&VWmW!^;eU9(!?X<bAt6CgZN4+y^%G(|*>W{9wGqgRJoQBs0%0nQ&PqmVNy1fy=3!w^cp8ld+Wtpbim@`<u2u7OL28>ut5mXIE#uL_c&a1A?z2!kSz>ne69jd67!Ej9ln><^Lj6OmySOpKEqj}%VGG&5{?@HM3$)!P}pZG*L2ATtap0Q={2AIdE9A`h;Krel2abo_9BI+H0&fptc-$EeBxNQyoMc$j*L57xwManc|n(%>~<KzE>)$v#)@1^)1@$#Gnj1572;_m$^vXQos><IYWohTli#BEo7^*sQB#^mgIT0?`aU8BV-PCCZExf#ow$wsK6#;##sFV(7p&Vr_se*v1DXpsg-@`1Q%-E}^<3g?h6tfpqEd+iLd!;@$v?mIrB3?4q?mo(!ch){(OXNp0pvI0#wv(Y=cx|E(>Tk*(9&mq=v<2c5rWzEQWGWf>YC-x2E!O&(dNj_qSk*1*sGnI@m#+W8VZ<W$&>fF9q#3&~Jv=LvisWfyWS$PEGkD|ewZnn^vyV;rF<%ssfNEnp2oub4vgUUV;i)!@$+)ZK{S4y-}-4`-ZZ!W9hZ9g0vKGtF6PPpEjFLy6yE@37yLrG=1mpU^TUGk9$kWSkpIGWo(XbIc5p&pPU3$(hFZFr53|F|3VoX9w!m7QdSC_P@K+Ecq@M?e|&3))z1MZ~m#FuVY~P_^R?8%mBh#8BL-rT=cDUF96Fi$E}(Qm=0)Dd83d>YIx~foCZeZk>D6MhxX=+bN{^ww2MHVuLWEm7?y`Vt<I(9A5uJc0)I)E&kWd(>M*t1MORWo0|#8s)R%(^KMxfb9=eu_p8YS|mqS;-TmMpO?yPHnCR{=~M-dsXn60-UGs%9<9$lvbE!Q?@>9QTGQTDS^#dQJ0YEl%$6U-@bI^rzQ8??i(h#bvkOc+aVe-n!G%zP~-YI1jI8i<l-3~V$_+BZOVqTH~ipnl9P<YZ|Nd|wb{$||dLb?~b%z*SGKAv_}YWhx$Q>I9}-Rln~d*Q_d_k^#o236`AP*{CmxF@R?~u9&Jmh5F)ZC`Gcqm`h`I5_8S82$Ho3O3m`y4*Bm)InxX(l@@QlxP2)TV3fvH?<0u_7F@~11Yv&__jEYrgBpaXM#uomMa7Eg6bn0em6Ia*HHy0-+2zDCD0&%pfA{IOCbi&#-jKPmQ}_4rk~xG48pjo=4>iCTucw{3r`SedLN8c)V68Bx>agIC$-TKEAiavx7r`8!)caRhz_3OO7|iWtSORZ*BnO?oe~_L%smiEHxTu;F1b>S(CG=CWZr=pRm)YThA=Y?o@(NuyBk@e~(AoLnrS;+0)hS(Fd<$LU39{_pHw(KpAFFUz6O@Dt#0i;{5KxZpA2o?biaC}RZ#tM&>XtOD+GNL;*Gj^}l*@Tw3&*q~g2p6xN?GM!`!~)^@q~Z^;9r&mi6Pyw+#@IfbZH8bak*rvE;dOIUEv{mRa>+WzX>%Abl79XtKeZG$j-7DQHrs`;uYJ7>9yrf@)Lfa!|~wA6cWiu`yu6h!2flVLsc|S;BxAG5j#A{zKEwO)KlXQ5pB?9x;#VunhsopR`D^@TgH07YcRb-f?zBdRzp%+4b^Zhbd(Z{?!@zpTq$m=z?;QX0cw{8rUcP<4+g8_;mt^IvZnHhz8Mu_`02*i9M0v=&8RJw6k_I9boH{*tB3?Hh2aV-FC+9V>r!!`Izd=c>|3M0G#)ktB75dmk+N4=vmL2yE2z$y>>=;n6-sH@2G^Y6?5BY=!=(t01T_QmrD4PP`1=wN%JCd&Mc^dY7efc<t?%T3pkIwAlh#Bm=I^60D<GyT&*|Ie2qpi5A>d|S#fvm<t1zBQG$=~I4&!AnAw*O{*oIJ*4kiQ?&|%P0$kh(}^evnwJczrBzVXLX(*KVVVrH7cNE%4fFiuX;Ba6*0ENU1^O75_Y-I-uc5kZx|&*l!<^9uBLql8f4Rr<RNz#Xsr!OQVrQ`MHxqOHm>rbq-oLBJ0r^}*@+jsjw{X6GTlC@h)i8$n+qhm`zxUotx3YDQ7Rc%SpMHiTs)+wpQUlPlTRI@A`jPp(SZOrgg^!XaJZinD8tkuLW8YNxSWpJ?1}!t?E;WN!lp>T4!o5ZZ`dKB9%#uD}1HDYyiu@B372bqjt(Krt#gSs=_#d%U?<1@)ZQ%L1{YllhsQ_|ceoT9Ux8)4`ku$4~>MEAyG$$ckWeKbYQ7#$SA)oF6CE5Q?72Nk}Pu1#|CwQiYwl!UlVp@FIWe(xroI^u>}3Z-D?=PF*i)jG)(5zOCLkE#Fg;DB;LCC1Yn@ex#djv5uj~2@3Vh5@FBA%>45kyim-XrxFr7$XEiPtAKfT@l0yF<M&NtIzfJp&3Ii6jo#{sIKq95yrSoqaY5{^+-{d#G(x%`N2~xr<Hq5jT8#*4v5K1&m}D*e1qAhzIHbN$ZnQ6)vQRPsU1QY-0n1e^liMKVZ7v!z{`8Jq76sVQq}p}BtvGvpX2x*XyHxkeY-Pa?V@J22`KDa#P)SGJaQryTvhH>u>vb4?AU3S6Q1spZLjS>0XZT1(t>pzL)Gky;5dnj_QU}sa7fNKWV^h&xAOU*=O>l6CmbM%8P?tTN=;-C$S}?cmH@`Z?^4JCuqL~Np7y)m$n4AfhG5J7ML!L`1xvJB$N4z8(gN)R5`lrq71X&clNJ2+LBjjZtQ3eY|U5^dzj``s=(HMepbqZQ7QI3KG9$Htxjx^X6+&s{QXs%7fbf{=(>s320s#7J9tm$w6W1l!LRXNok@Gmd}&1LR1G?(V59yn@s(k8u4$C5e^IL+pzK^UhFZCOxJ<QQl?Ug4;zxz7e4*%atJ!czP^RaPcUouLUH=a*z-kg*byQ`o3?622#!BcY8ZW+ZuvXAMB&G6xw_fO0xxnK9Z1d;wrU$MrDoNsz$72+s9cm?8@**h;bKl&KY~8DxnDRpC=zPeh|Ak+XcT5jW5VH;)&C$<FatRmcr9(t-kbK~{i(f918^KWT`d8FjkeqCt+6Rvz0US$<VT<`Ef8G{e+6bq9<`W$W>gK`pDPOS_$(KR&URu5!B51Z|~wf*{X^Jta=O3l`2lm-yRgiO_d>gxC%QQGN3XC7I<yb2CRJ6P^)AT|h7f;<#90k)~$`ukBaW-@Utl?`lJK^zHA44+fp)lZlBXF|`!Rf-XokK~O%&U(JxI3%FL#OY$jrc?IBBEUyRG?}A7ga-MU$m5?mI^wVz0zQ9<-+M^X~Si%m6Dg?&=Bi_=0+<(VeZ~SR@gzdH7LDHu%1t!|o1z}qbt8JOLNZJL#=MvjLc0zWc_a(T67up@GC6OjF<@tKDnKc!v)zDj)7q2ydkB`*c?qo^FR*GEcn$1QFUszdlx8RD4L<UcJL~JUSN`vqN%hO%2;_M*MKM?|B(EGerV40BcG}_*{YG^H#EvmCjsi07<K_JF|gGRcbX3^}>jTD!R&Y&1*a58&wi3%;EHL5eFb;Dw{LdrA}+*SL8i$t#kC#z_b@L~fD3=M-PIUd10KLo6;Dme~=iWE#L>(iIM8HD@Hoj?&2#k@~YQ)B*|?!V0&Wj!5CC0tvjJ9k(Qg-zY9($Icc4tT$!se>+WHU7W6)$8p#AqSOqnRhNbC@?D2Y7Y7YhODtv;tF30We;iMT<0|IgtbPtGB`30?OYhNBeX^27$J%=4muJHiS^hzgDCl>M}SwCw4NXRM(l4V4<-^bigS*F>;VQj<B*#?Q~!hhsh>`u>18B~{+}KqF8PqCXx#BlnUlvF&hsHS8WVyoZ)-&VQtt<eGL|R0Qdqh0dcA?!3qbMXbUIcvLk3`jV7<{>kk%_6a~c&I$xm!0JU!P_w9J6MLL33;Kk0+s?$bUDaGNk2k#NTNw*lc#o%HMeAf3EJg`_7WJ|z7!7-A&qKt4-$^uGWP!2^G}DCV`=>hX8S)b7t0@hkKYDkzx$*13LBhMjuQyg6@bZRiQ#Rj!<UfNMRktb^dhK8+u{gjv^sa(#N^_iUHGRIebhl?^dz*Ny4Rn+&7moWG78Vo^ihj#bk~!Zu;5*Gedn087QG(FbC$OtTW`iH`)2gj$@tn0M+dn$m;aTzURVPs8u5wieAdmMyQR$G0u`!~_XdDYH||@m~PW2@Y}=WwaK~#171iV2&Qxx@q!t2P!G;@x|f6B$eJ@es-1x${rt-65L&Wqses$fT(t+46~Vo`(vyj{!?2!k5s?_P(MeyqTs@{QH!BkSxehGLvLj0lmDb*uL0mHv;i2u8^%D!82tqF;7&vQ<<QtnD88H?5p|%6EQ?U~pP}Mn%V0wIUPz<47xBO=;a$G)`yAe^p;I=BoepmvQYC1xl-%|p&^0=qY;3{i=esGJnhFs9Ax8JA)vQ}){@<hi<#9aCFmI>o;i8(Tf2`f(B&g4hdW5)*(p3)<wW?G{Dq2BJA-@wq$J}FvRtMKSDR3NF-4`r?Cl?ESp(AzSto^TEpebEOdVGgaiV95iR3BEg#JFwd^5zIbV4GdCp%L0-mQrn;8#NWy7*r%)yGbT0mIx9UV+tgGTW`$_z$M9p?OR3^h2HBGNZk2ev#dh6x0*74v9yP0p`G+Nu3qZ-p_#Jk^xqEKM>R1t98OmacOB=@@(95w&<}5uA>Y=Al|WCq>?_D>n(Wdxx8GQ>g=b6QNa;wh8uV}!(F;<TZIRG}8;X=d8cAvT5y=u!OWfJT-9a<dc-=FA0MV-<B&JY;^hquPRbi}gkNja&Wt32@5QLK=cSPswUhEM*qwGOl?fn(a3&({5L{Ax#XO)P2LI^I`4<U^K-=qVTAoyxahMz%RBJhgWXFLwb`I!+<_zQr}(EIvXU^3YpeN1*X)Os;`-qT|b&ok-|btzG35P2(}R1c=<8$DvSxAZ5g3;vW!?}8&?q#-XeB4-)aANn8M4c;l$6J|h8*5fBLqZ>YB><P$u1z2iPAHR9+S!0$Werii@96%!^n{T*I86ycJEynJ;e&fs+|7fxT1_dXs_=b=EV{z;j7Os=u`)SqIcGwA*4@Nb(8XW2?_*i%ivLlYMeX!h(^NE5Ri>v+`AcYj6WJ!h#h6$AlSNkPodLw<o*2|Rz58jj=>3&I=Xs0&?0&IHz^)UcW8a%mxqCaq+A!UNLKU60;sEU6Yr0V_zztOy9SjP-mMX1F3a<lIt^iZb_&4>cr^&-vpn+dtW5(%6&Ajz*-jn7@mm5Jt)OTgE|8-))l7wDd{Epb|VnjK;qj9u23ebcR#uhkKLw&;+Xs2PjWCW>Pr`T*}2;ilpwGl#CMN9?V=W%Rw0=0$t--gTrz5^;}tQ$=xpr~<A)fG5X|^pp(^VqVC0{}cf)lXJw7vUD6k+;PH;P>t;Uw<TEkR)beB7J0zh^u1{or5nJAu`w$wbQQBJ%Xvc}BPS`i{JG@a7|{kU1z?%y4^kAsGF74q9qk`3K*PJoY*BBVuUx?8>4dP~&Hiw?DmtG(KMKO+lD2pbtu&QyD~OzUz24(?sgOo*g7Ye~`pX3*FA6mzZ~zJDRoO8R9&xbEwpYomeVUl-7+mNz2v|002~{5o(AmbqW`*@}q3fIv=8xmkg=oqHC0??QYo#1086zUs;VF8uG?*2`G1abu-3SEQB^VXtRNdW4K9tpOrobrMlFs0F%X{+fTMb+jXQgTRrk^3-l9(C${*#i)J$98fh`a<YwOJs(hh%K`U6skW%J-ze;~|MMjYUI;>IUGBZP&k8J;ynSq@RH8obg=}GM%=1s?`NMK%#DeAj=L|&FU)h1L<LQBQ@CYux~LH#6^scFSRxWDUSnDW|^T3N_ilU#dY)bbibN4l>j8Sess2>+O<MN9ZX8hRCj$vB!Qe}2D3}bi7Hh#q=WyXDmLzy_@eq0_kNzN*Vzpn1<P-~Xlca=^$~v^1$ZQ}Kp9u?V;o@B!j{J5J4bzBk6_v0VgmnRhY%W{&@H6+G#7F7GE~Bv_JJabe9t+&DjLHZhqY-oV{t&QW<%YdWi~tuXE7V{B#phQK6k+SSsQckZ>)&G5GmcEqi!3h@W)te02U5fNTYJ~xCnRB%QZZbxUtnB4B?J8Y}SGyiY*T!(z6#b=qGBaA1Zod06WEVDX1@NU>zp!!ivo1^>7nCwz@lD2&p|}L0}monR#SR*)&6SG6iFrhqfLQE7cI>=>MSv+#$zAVkhWXjM31*DpCVC>UJDa{)e4`bkp`H=$?uv9IkrXe(b#!XV7%~Pbioxx%~g2Jn0|6nVDaO-ikjlkyAa~TdFXMdW_8q_YS)(OlJ;F1S6WOw<n<jp>k-ypxV_cUI$qbe7|t)X97Q)cB%wRb1OZ7hru?Tcl!ZYxU|ETYKFp=E7-#3+EE!b9-Z;V+g8v9nAR#+fL2I^A%3;h?$1cM&NxGUa3uz0js(!|(0D;|G}s0)5E>N^$O3R5ZfW#+`H0?UZua6#Z90Tdyw+v?2h-B+94mrVAh<g)5#ra-=}*68R69FBX(I0ry(f27t(_I7<NG^bnh){_v$;-TGbLLvuWQ&&R?RpJKc2q%`*)!I@v=PO!B|gnbAGN>r#;RxU&h$vkEic+;NGx%hk1CN^Yf~XAU!T222!xWC4|+KHVPH~GK;#HMqn>jKoTD@CUAZd5ba1Lhm2QCE=39vdzUo}fKBxjM~Cb*<1eV?+gx*~#{q--K__b$0P``E>DuR=0kL9EO^AHtDZsvi5Z3)&6%JPI{&bg=E>&h!*&Y(22fG<*x;vM;R2IrGRGXzy4z!LJ2{Mh2D&s2VM@*#xQ=)0FVqPw!Ut9;IGmOa0OT+VXz`#c^_H6+M9cYUu8hdD0#Na$|sG*J&a0&4MrEq_oy7xY8;bSq)Uzw;{boo_))&Ms>JUXW~JtY=C&H`C^vLWQ{|J{14;U{m|*Ebvig$;nZJfx6&rLh$?JywX#P=CbEO9$8^>9{5h)fM=0hc=!kL4#*Gvf8{U;o?UGnE!7VX9dXEP<E`4xCte)5Vb5ht-+8{HR885F2XqO%p;JYHA30qBCG<}@mq~{#mD!|L*CL;G7JiA?QO<~sU%)NL8<jiOtH#@|ATG;75t6yxxf7_sk%&kS$38xthZR+mT;irN^njf{oWQ<Vd`0%{25f#g>|%sfCl#YpH<sFFds>_YWA9Ia*5J#mV6BzflyZ-pRB$3+WvTcee)J=Mi+SMkQ?vdoWb!npWJr>D)a%49ck^+k~tm66@Fe6_F^H7AtYTWp2s(q<zZFvo_!F9u=YKqzIVA^(j(jm3NpGe<^Aizpe?!2WMgfs3tkpJ+w}h`%~}BSdf!-U!aJubLF2vnRC|VL^M?UFB+veLU7O$iKKS)FKBa#%fXmnD{mfj1x24yS#3@%_6lwbon`p*mH8(;$78P+~QM2LK*MPdiT}fj`f|&q6U4*X<o&UZI2O^ax!N@-bf~&_pgFH0gWz!y8@Q0yk%(FS5=Bfvzg2#^%le*bv-4>Q6?fAhlM6TJ*08;q@fbS+tA`qhHMYLJ63fK}>iKr`$2?*~Qm%1o`+Wq3X75}d(LxC3Z^26$K+CWzwx}^{58gipXnPGDJ@-*kCt&`~qqnc>%Z=)wVt_|mC(Ris&H&{IBqDIVUL)EK++=v-n@44`%vsxqK2VD27FgPLgz`E{<#H5_~1?YeJTjZGL5}$YJPA84p2)VtT+ZXOPPEfFk5WrGS=8e4v69|OCN!;^vdV8+Jr<C<*V`xIO9<uq&G}fb{nM04c<P)*gkFYC>6nfA4SK9{paxQD&&Tw>7GS1gj$?gUuz9YCz^}oVYv~brE>XMa)m9TJ++MTaHNiTp$wfM#y)5c9>-Ls3?Gk7d*!?ed74kG2TkiX`c7>8!|_|0YxMj1gR^#w?*P)t4ab_zr=`0hWl)|Hc7lH*!gzE+6*G;7UhM;1d7A|U`XDGCw5G;u$fJoeLD@EO|E@C337_sJnvxfI>dw(1OJX%rB#Jurc8Dxil6bPCK+XylfXHW~IeXvA+fUJ5n8H}S0kgqH-5wr5MuM%*#T58*JN=M>=_Wa1JnO7^m&qj;2}N38Q_$vQJ-z?f~mEcIvxNdNo0c5^SNB7ur)XWO(wssN@EC}k_rQO#ypOhdq`$^>vWijg*xQnKuLz5o3|bKB6Ve(`&C0C}WaeZy<Dtw2eW8sx1e2>=gTk-}1LpSG%y<-%zTki3gN|2QImb|jfy;KvD$!v?TL-G~7!7e;IJqJzpSs0*Pi8mitZx>gCiHfI|QAppIvrYzymEA`1w+0wq=py^b_45aWB+ifMr3s&tHA3~PI_=_lCzU96y|F|>430Al)2vNUoiX1o$Vfrkd9dv!5j8G8NTZzdRw13e6No5ZXs6iN;BDi$jH6Xah(g{78>p4bUCC#h)%D!*ElZ(>{h}cJrt<!|I0Kn7$Qhdjon`ji&d6Ekx45j;_Ta|AFYgLvJ{^jkF`c^UxDS80|U05%=t<fgl%z#T#(vTY>b?n!J21%zwOA-=ETP!c=ORR#Wr-0qvZC6riKU0rbbpyFIq!GmGF{EV$j=*-0|4WZLAcqyKq~;c&|5AbYJ<JU!xu+qvB#Pjru>ZDTPx6_!UQq948S3T2Y>i!+W9KiE3=B16?jRP;D-Q;+N&KgBzeiqA;Q*fr-wF420~DTnv)$!@BX4YbR#<d#Y?%ArB>L{xSE0ltX5Lut0=&|bhEUezQdBV}ECD&8DdaHpIVjLwJ)ZElzZ0o~$uil^{Qfn_3=6hZjcthAW9&zoZKX*WT0@B!d7CPklsCy~Uusf83X5=qW5SOo!M%6J199<A5|$)#s0H4Q57=V1c^<r7Vuf=a;;qiMe{o1UqGZ=-_QmanXbFR0w^^E+t1KPQbU=Cg^X_~>|B8B!zJU=NFi*@9kWpi^Ff|Q53IW((=&(|lrX4D;;CU*<dOH5ePe3TR?)E>dF^GRK?vG1)VbsOA8{^_#SNNhlTxV2ta#Mg+w*mlEM;B~X|1*$LMP*i3%&O2-qz9-kA-k<lT49neL~)85!y{J)M?Js{93+TM__AlYk{<oFyQ#!AN6rgF&9wiV!fjL$8J-M6-F4baI$<$l$93%z>K+{mjW+CJ$~U?NN5nzXN_jdxuyDh76yMpIwYB<#F%&g^wune@a~)hm0?$PUaU5{A5vm0>;L_*=yptU;SJ;|G(&aNLy7e|!FwmJ$W<n|u=}K`V{Hd}10tKj}(S7Qq3Psw70*_^~lgVu!z@0T-PtWLc1RH|UqkpbXP<coBfyYEf4Xx42Cg9>7g1V4Wmt1Q+2U-ahIi<PBUx4ha(E0&@BS389kLX^qrI9f8O(MMGF^?!_lA$}rBAT8G;~X$UnHxt;qHh_{<|E7?p!S?naNS-Rf#WQ0w7P3?Ytf<ZoH$GnvrfwsD3%2Sm^H-5sJJ6Q0UMnK_-BG-y)G95k)GNOd1P4+#{;a);++W9XmZGakvb9%(4nd0AUABR8^&Y8#d<k))ntIIs;v>ERd@MEGCrrC_!=6oXTan-wJ)IB@3(<DP{Ui}5W0^`Y2wA%%Y(=Fh77)L**Y!kMA4jP{Pd0F`PZ)maN?gZ1kHND83zo?tl*0ID<A7mGww5`n*{5G2}CXjzUV@6-jF7LHNiI0dRhI}57inmN6-c;FzV^Y83QTdADFjS{xS^1o^+aD(&^Zm)@>@H5FhQv5OUgK*U=P3t)M)nBpwPrZLF-H&nxJrW<P}KK|WL6K+~G|`~KETcbkjfk8eCKDKve}*7fGjU6N@yxYrv1nfND$A+|iQg!eniNgabrM_cNHxdb8^N#7}MpLnv+ej<)CpmM==GKT8e>so3xB5{VM5E`FtkgQz|_`_^P=0zH=(LJ9otb^s;#1@8Cl#;Xsqwl#HI54(|%1M1aV|>rFs!!>XeSomqn5oGY#l^^1=^ZjLT?kwmz&jwoH<xA7t7r3QMJ1C~H$C?ccsAXt1`vYJo=UnIqcjCD9C#ilAn18m@6kXqP7JnhNVi?x@F&c?pvI-^bKz4p*?FiL<`e&gi%!Qe!))DR7voe?B=e@$7WS+f?N9MfjX?;#Y6=pRotU?q3g_|+nMx}ZuPQT`rDW7V=2*){XiZTRaT02)mKZV3rG+{%8bG*qF_N2=_}ejR!y@*hJKtEq^l6Htl;R)CP(~DjD~4W@j1;Gt#fw5uS&-MSvpe&XPsmyIAL{u73{rs;={%`0UnCx{Jpg3WslUs?z;vepic+LM?H1v7KE+46YBcWtf8aAN)a{)K&o|+~3c&s1ia~0?lRKUKJF>&yGO9C_*O7;MhB^R<Y9{UWQ|C+Wl$mgk8-Zbz8o=>>H#^uAg%m2u;wcP18(QF$nom8jmNe}P%wZdgBaL4k06iam>IP04#42SHDv9ZAE-bg{%q%Bc35NM#4haoGk#c?kBJ|B!<QTup0MYLEW0PVHzRR#Wur{KAx5i21L4iRR+<F(qd};lco%*>9+d@@yryw!k^dz-Dwc7P)=CIuSz=@*`(<856DtZuLva<U`a<4WDVc%>P0&C|$zYuiJ;o#{)s1={DdLr9dezI4WW67F4h|F?6+@XLa=1$@?lN#k{qd~5M*#;qJX2dg@E}elc%~Qy}$C>SS2V}la5T7$8s(pWVM;^0exnE8MJvqRNh0jqVIe=kZmsC4k?vju#)Efipk2yd&Agd-hK_mnq1R#U}IS_wc{g>Q#{e3&S&EDwaI*z<a7m2mC)`(z6rlh2#%x#xQLiVD_0Dy~yiU$M}1jYj$$%BX5T^<Pg#ehWy4YAw&?0A#P1SRV_$@9cu00;yRoLfpuZ{s;)&TID5yfnyXcMdMip(VU_?k`DSO*5V|9^hEloRhc|jlc5N>#0MMNF~_ZQX-w`<ksTl!(>a1BYhGb)*h`C9<CPKW#znjuq$41lG(U4ooXW;qrTiK;;Gj15=W%_eOJl11swPOH6_xsxQLd7C76+cYUwgE^eJyqhmxAu`i*UCB@mY0ef&?Kb~fviGfn!+&xy72C@>gY*euq^V_UTI-d4v{ed70t(6M<2vltBL(U8%qyJ`GvnE1Z`TJPu!?VGZ)C^7l+u$Siq7!Wh7V~hV7jEGf;i|V+W=Yy@o(($kjkYr&Nd?ua{Ab6M8xiYZeFj&uqQX3i)L_8H06v-}+LxJI(%cXfP6BFzT17dh=BLgxJ0-}hxJe|5{>8cG1kQI?oHBJI|$Do0=AUm;mS#e>;;QMqJvv2#6FaY$xDpXRg%d;?hVaajFXud(j&=u(+QotpsIiX6mSR{xbggp&3sCYJZAFofN#PxY;m+d;ZOwi_*^c|<TT}ylmBNFrWM8dPAVPr%RA{gYs!($;y!02Ou2M>=0hy)C-mun|(ySj=<4K^6vgNJ1<UlZNKQq4s~6CdqhW*ZK?^1^#%A1>IY#Yn3SuX)3}MT_}0sxax=QnfhN){zO7s)%~BA)7B+GInjHP~Eybb*dhf2eXLEBpT0V6)(dI28`7;9deOLR9$Rq{7|&LGyTkUxR4#NLqu~TfeV<jgJB1|4rXCtVUZ$EHJn^s<=d%D`fJshsJxkv#{VuPVE2HAhUdA^Aff>U4G2I)Qo4}nVAdvt$*4F!aD<5TnrZYTHbPv30YO+S<p#sStZ|kHs$=O;8l1>^IO(D}kI3>s=VGCAL7~lr$Ft#)G@hqJhXS4n%rJzwutY$Eiii*(l7|cA)w4k1!E=#3GH6J^e3goX2r$$E4<H*G345R9z=R5Ov@|e*Vey1`Iyx*Z<wneA;oZu2K1A%}1H<y+qIn^zH-N_k7#A43HdKmi3=o3zdJlckPupGn^zs++7OMNQ=Ua)(*FVo4ajnDt>&2yie42i{{;PG(`Eb*p-B&7R;-z}?(q{ZS{7(0U`MB(PYnT6Ge?E7{wQHD*ovO?4>e%^9`&TDwVy{Ex=hc|$j@O^=zmD15eC?@=^_RN#X<{CtBj@4jU%bnR?~94}mv?#T+MK#lJ^hdo58e9}nHASI=kcyx$?v(c9Ss+HqVHbn_dly+b}}aS=_TvGvL`mOC*IwmpE@FAGWuHXO<fujY>>bLK?D?`=$gFxF2WLnTy51`-N^SufC%RAiO)}M*ml;`kU4efqPouvOjV0L8GI4DwC#3MZD<aaJ8Fa4fJ}qt9u5$P!g=6<2G_4{Z0k}lH<YfocA{szy!N!7>P<WrdpIDE1@mDMSv^bTSRy_yFu!gBCDO9HW)E$TotNc~Gc7DK&oZfBre<kajv=}FIx-C^7({>^0FeNxKmY|YsldQ6H1C5!^(sI_lA0>M5RQtdSUF87DOkZ|?8Dr2MhI0oP`u(wNlt5Q98Zry10PVj-91akJVlDbIdcYf5vRF`Jh&{j9^A(+BJL^<LxqC^o(9iDVaZFJ*%wmv3NP<o>`_G`QD{XDeN!Bv`->K5B`FN`J}*f|3OPk7yWgN<bxthB$HECnMEkctKPj@29-|4Aet#6mCAJGq&A-W2OrA~K2E*#~oY`>jf)kdj_E4p*L_}M)UA+_+o(UlfF!+>6_$QGb%9hzUIsW6XZd6G(-%^DnI=7`Grczy9pO#%1O;&k-(Mr$cn{YBlz@OU~GBw&oRg7{qN|d4!jMR8mSTc;J6j3G_Y%&r_sEpwhYJwmKB&V;E^>H8-f{>EXzN%H!YuG``T_`cpU?|_IlWcQ^6{BHkTd_(=vJYsrIf7Utf5}dqve4#)Lxh0*p^YR^L|M%K_?2%-FX*F$Bus&rp--*!s_eT)|K1Q3Wu&Wg@-&-^CSt#G*)d(O;Z6HQz4-ptRdY>^zKhKT>$#K9_~$sLyE1aGUzo*~-k$S+i0tYb5XSMR%+mYhJ3B-lA1oLt(bmy(E}nZfCM*=+Ombd!k(3INu0PRzUFC1@UPSc=k_Zqg6bcdu13;hvQ798AOqf8aAc0U}0tCo}2L(KkP;fy25C}xE0O5gT0wjP02~h+}0MG;|00s~qP!K?X2oNSfAP5#JKoYP3p~3_x0SWY=fC&dsBoLqpL;!?R!78vI0)z+?BuIz|kU$2YC<zh>01O}q1PTxcLa7kpf&MD(R{rgd%xV@j)m~*Ti<1?<?Q(@%pL3tVIJe7oJ#)Tw-DZ_Yi#hc=de@)>*+zao=!5R8zT30J>u$I7)|i_Q{REMnv*aXs*EOD}y_l)o5-xi1@Yr(6@0kbdi(msixvKN-$Z_@eGRAQ3ka-D=h@<#;C|zw<N+t_7!{^w7q@)`ZKUyOvc5jH%+4-GoT0y!PQKG)cx0uVbyzcZg-10`$TfL?MwZd)+bwr6?FXD4e|Bl~J^U-(_5y`P++WP?=m&(AbMdk#DbpQwE8i*M?#*0xYyxdsGws)#+DdnmrB76F?#<5RM)?a5bHYIfM(NGaVQYw?Xq-WuG1J@>}Qnvk8tuj?BdrY<L+i@$IkI0D-B|^PUg&{)?!$w62?mE#35D0)w8YNHpbq*Wum5NFNd0QqLvpT+d*>;=3z<5Upy>ZczwWGy2RqXp_yB*!1quz9CRgWVnE;h-l7DWUtT&kUu$Bs4fI%CXp5FjF+RkP-M$H}Iq>X;oe!|z6wg8-sT50b0y2~{F!+0o3vSU{ZhHND}*ny++!Lucv2EH?KUG8hM=*l;k3CH|D-5k{NiV2KQF3)=a*Z>w3i_bBEs$lJ<0POd;HaS7`$LvDDN#>|~4@pLtf7&~ouLCezm_%rt$+r1$@<xECe{}PQ(a*Puo20$nfga8KicF*lBc5V|foKNbzFqqrM(beB@(H}ac>)rl=85Pr48>=4gs#Tg8;j==x&J5kcl^2V7iCh|1Nd;G8u1(y0i-rW|7DnFW>>be&(Re%_9^Hf+i!H`iAd4{<OB0ezCX7l?qL50G^En@SJN8%y9!&&0U)SUH+$WMY<fV8z?1vFcFkK}|IIEg-G*UYo5l?;b!dBPNBx+JI>HdR;bK%frm`Ze#kCsk%lN63~ktr>Q2nP;!Nx#tjCH05}ZPL5_Sg$cZ7bZH{4sAuV!#N!;j1o!2`PiH<grCW9+#$ZGe3lIdF9%Q4X)=P5nqAkRM6#t6&f#!eP)tNPbT5*Gb4JI-BZSG!0e$&-nk!xAvU?mkOH-eO`O3q^sUM972C$EjIr1p`chxc;7pC854o$>0D;1X_e_m$#zjMy2rqt|w?A^qNygl!GUg`_a!Mug&$=qb#p6y!WSC}e!gpxIrJ=!7PXCyXF+PlN{v=e8k)>)@8?@yx3wTFXrsrnvz&Bd1Ep<TMMzvNw1=fW=1Bt286n`<1E;b7};o|my2a%*GWMpr(n+a9Jx4^*m2kCP%!132MOd|1pwqQf5vDkNQ%yE$>87p{JET~~gK+l_{Uk}=U8Yvoqz?E2`7DY=t*2eX%qi;0om^TEQG9Pw&3TTGjL-`<jR=HcP&UgHsIN7Z6>eAVj}^Yt?9p7B(6M#RpV%g_Fc5ECzCPCJQyq7>zq7JM97hIVyNzgJc;8`Yz#*KJJA)J>;S6P>YKc9N-!3Gvj6^XqKSHMs?28tOf}&)X8NTnycM*SXTWUhAX_)5n*O4dmWFTs~|wH>+0euPL?FGnm^xb?(%)3(`q%r|UYN7P9goZ@Wj4PPiY#4<qfh{^EWgUi9bLrLnOWzng1EGOke(F=<3w9U=pMrs?+ancx$8KZSXB5^v~-$}wZW^jdRSPkV89wNo3^*a%Ck%89^eJR%+#)}cPmzm{}*?y>JeZ%0M<+iTQ2)L!i4J6wkYv;&M?=4MmpOH|d{+`VNtPZ(>hQlv`_y9l9JRK<zgM!UJd5ugJL(|qWV479BYd;*f6AU8C~!u6;nkwh6fU8zta61m*dJQGg?)+TYmTvA?w*43i*ty=7Ab=U5$qc+aUSDq9Ri^|ol3+Gc}-R`rEsez|~1`-!0^)e&u<ipFx#lv$<vcJ2jOZ^d2#gNy(Y&1$u2@TAJYe0&Gi=*f&sme)=>+8<Je4dWSOBs|!a|)SVjtC&dMAO0HeE48Kd}L6HPu@nJ3yTa9=0o%0(Rio`OoQ>TCStKVY<W#w(#f4px@Fb0ogXSi4;>#_PbcZTTEOC^YwDfhE!>>!JGe9#Xd{Y4zn~0j*Vl6_669R2uFxgd_-T2;hfw40GLT3x!0>o=Zy){8UX>!Qv&~9kvtrjq+Xd-je0NgkGeOg_c02519I7#*p^+}a;5DA#m#VnWku0>iexLigxC|TPMw3QFg3&My=V?GCWL<`tK`yBxd1WyE7ZX8V(F{wc60dnoZ$*1ZkCg(X7jgiD&5)>QjOlPO1>GyD@H0i$^HC9@*dTd(zad&mH(y5Yv|R~9#1ypwVn~VlbH_<-p}RWrwcc8<Zb2p}?v^`!v_5go)#3Hrg#9g<anh83epYyq$46gx?sK;}&s24qcV@V^Qu-&<W=&>PS4@{?rDyNAjON$46grrk*%{%|@XL10+FnDmj|0<HpB)-nN*qk%!6zMPm|dh-jpg5X%}0Zw%ns!Huy_5EUi<oIhr%J3m-0F^*{A6s*N#(Sj7Y9`_O9m5$(^5v5!m_p%9(Uua;X;}Pyr7h6|OD4LX!VAR;Qchn+{zI4H8J=t-ZW3o{osMpN|GO);=-fd17lH9<Iex>ova(jBB%c8=MVMl#|Jw<#%5z>#K9;TbN_E&$HyBZgyi>us4T#8+Jn<p~R9AD)RAaYX>ZpbsXUu3RKWgfTE#*1q}rtXef~JY$zrBG#B-Z+0_!yQHepoZ8?)JnT_CUP;p5a4p=zNr#Znq!!_ZPFlFNZ9Q{&Mm-Di<b(c<%*?|j_*gTFac9PSylXnY>pjPIZirF3U{P-%8b*kMW8@8tOka2oU*=D^@T?_MPNqmhZU1U|3j)#kB$kz`9i=4saHK+K@EX|LE%IoTxfF+Vflr`8$PTZh^7bOgD8%($in(-SOJ$cu1_7q3IM<fYU2#_EF0*N3&!h{4K6hOH!z=H~r0Ru=N5CJF{FsVQRngD@7l3NT|V?wl0nKT;v1)(sggmkLKH7o!K1OU@O02mgNNyGtpG#*kUHO&vyfeDw3kK>~_EgEcq6mmuyV-z3|0000000M{I8!AZ>Ak;FoKJmmMMk3&)#M7s58tx%o<-0w5#Dv_NgR0GpiCLeBkA`h4uw2Bx*b5wk)*l1lpV`Nv<0>qG!j8Ak2+GuAflJt7qgYThANKV+EEcGFJ+82xZR*MU*MB&(I95j9cHgrstSF_j<*h&CkJVeo`lRG|3VNKwJ<;(#FC1P0KsH^2m!AIflzjD2+-YT$Opva$LX;(XB>z~RK$kTca8tbocGLSFuj;T{)iEz^EqyPl<@L~a6FsG_<tD@+EgNqd{CjU#3w+zHj)gjepyW7ZMcU*s`zA-SoAK26N;k5|qE$K78BwIU%Nqu|QMwL{4R`QO$wX&WZVcGG*Io?A8*Tg{Y+KykV89Zisa+E+don^0{qdT#)G9bn7uG=XURGqq&~a{RJKk|+%3`3$Px`Bw+(1_Mxa!zdfc$8V+1$icdqc8}8=Y4=={Hv1z~+uvdy&or0I>^E?e&ibZTJ8?p3H6%jOT_nOXP(Yas-1~@Vb^HW%k-w9vPu$!?|8KcqQ{9HR*~kCuG0lhG{f>uE%m#Uge7BdcGmHlPlV)-ky8QTc77F0xnrO2X*|g0e8?1V*<cYyzVA)9rRix%uj`k0PWy@yxj^AOvE%;u&MN{B21UGqNjPxau*seFz>*^86*1TeH>!ed)NwjBjA2t)P@9pbL(_{1p`%>%*cdtKjgU~oRmAVuy7n!l%WuK4DshbWG0VyHOiJwW;x}OxNyM6;01?ZG|rz}d%52%nRTz1mp|l4_O2}4`eX~v+X(Im57C|X0bgjl4F*NtViZ6~%LDodv#N*V%(C3pRuf|{H|;a4L@jD4e5okQ9{e7w1Q*bq`l3OTbI+Oj)vVlV%QQDhas^3>NN{rXU}ZlZ+l%Q5;3l=hbT%FB0KBn>bwr=cY7<w2o50Q>(9jb$-j^?UcpMp)&0)b7LfvXn*$&&#r*A7X5H#KCc{XlWQ1|dm4ZuWcBzGx9UNn#(bbX9_?2A)?OhEdPP@OtA9z>EUm_m+eIPrNVrUo$my-U(XwhJG2oP*DJ9y#bLJfxfnLOF2gZLvx)coNJc>T_}>4R8R8j`X^;Jb7)7i@qQODI4LCHNA!iMAc*^`VqMmN5{Z|tQVN6rk6JfJ|H(2f$e<x#b$Hsv6mB)XZX^Es9kyhhP+UB;OXN}7#>G;@zQDh=9$J9%mWS^kad_v;Dxp0oqOwSqQ&$E_SN(ngz!~>PPoTNoNs9E>dHy4>~at|xTDN$lPyd5*u+sOSqBa$4p)=wN=~`8b@K#IlpjsSaY3U1141SHp+r&gKYOzwP(x}2biDjwoFYCJwv~V|-(9t58%@cUX08iq2}LSizxYf)w^sg~QMoG>Cb^Su`UD{t8U;kCq&2S0PMBZGVzAQEk5bvjr`PC)0fDh0k!$+^32_@=w6+{RQ{aBl!k!o+Hy;MU=^8a)!2-aMA{J6U?ij&^A&&$F2w!O5J9t1IhWLfnOQ3_0LjU;m-_9b>aj>2g{Hji)yPKMcODQ@f=jyc45o6^O1%DB+ps27&pIIGPcC|7qfh^JuZR`JKeiQswz{gtoSNq0<Yqm*oQ+@~S#-754?!1x{ZBuMLy>R?TM6zmg{~BTNO&1;7N5(m!@kZzx!%$;c@)P^IhebnawL@nxompWm3EQU7rvm0Bh)sp<J9n*)W}OH#U)+~kv*te15yKYUm0$G^hHL1{wNxusF8%2(id^tEbu0m>JM{{FTRYMIgbynMzD^zKgyAZo4#YG|hQpHHR%E@zy&&L~<}&DUcz4gdp`ds`5T-13W@{dn6ph}{A+cSV85@xQ5TDl=P5U7<totB1QXEODo(;snRk~I`&S|Aya}q{-CahS-0daYkK%96%`3Aj{9nU}$FCwNh$h8UK71${uz5c;45ncu4e6iGcMw+foputdPx}@k3S=Zwi4hi;b0p&jCoW@<Rk>-^sR&8d$8Pmx9a6FV?2Bx}(-SzP7$Hi=;ui&bu9CQ7yAHXj-*bG9HH!>MOCk7!bl1DnE)moW?0Fo#{z%Zv}B60`@@#iagt!$_QX4)lEKtRwje<4L&FAw3PL5P*pc<WxSEbA*2euet1th}|NG*jjHdzEbM$d13s%+?j$xTE91*26o`1Je$!Em~+dLIO$$oKJ+IrBrpH=AF=I^r5cAwpbh%QU+~`Ai0raLcG8ZtOyMhwg!0_FzSv%U`*qL9(f8lYc@stgJ$riLUx)K&(%MBHyF?qdG}h=kwGQq`o^nzeiu}&VAnqh6R=;8%J}PsxkAL5to2=|t7HEc*=Kb}Bc0W1(xni)hCe~p(EL~}cJONxJzivVBi8{a5|ESgf|eqxj5jloN}9y1E89dz3vGPh+d$VsB+}TU7^%?rIj&tfAoEpT+QwFHZk}da&n<UPT;N*i+xEv;<VAghS&u_liJop^kbhJ_e7Lmp2Z=IRUD?&ft+>N-bsscYUThjo5xDz2IuLP3V|~v0M|{q1^WrGveE#Cxqp>I}tONXS6J%d9TQY>f=Do_Fb#HOyp5|S6m0{Lh@hvH!XIX?{jCmwZS0I0J$xF;w@y>e}=XzlS#3HOxt8<n^OYT%Oxtx~%82R|#1o*@)7pa9fUrAq-51qMk64G4K0mm&Hy3Z%w#Fk*YoeNb$T{$%An(_wY5`A}tVZs}gNRbi%0p;xdlhZg=ha;(exKOhnEKQ7#*l__%ZuWEq9qWKXW>sU{RYldk7m1E+g5r1i?D4;NURE=S?w)-`lS29>7K?eH<40zH-$ch>iRm;5ru>8Y{T#!{3lCvMcM!_IWK5pLEzz<kbWwd?<1v6L*W%f=9=fQzJlhENAaCsKY{3?%Q#O>ZgAbYfKOB)2+s3Apc7Rnk#}VYJ(*lTBbyUj@KpKKaxYYslU`4BZ%I_2M$@q9s#{G|X3(19>bW{E`IIV4ddInja{>}Epa_FbzayJO{&^nb{qWJjG!|&sb&sjj~PZ>H@F>flUJ8}s>f;7_Jz}l>H?~{KABgH5PQQ(ur+XYq@yWzNqM#HQv7(h7mR4f;@!|xtYh4!$ZvVVuw_agxBwaO@a4Y%;^sPdlB$-@CSL7ldGMvqsXW;Opjx{+~*1kYEkAP5Y0x7p#)FBwfEs4nl<S3hE<!RKA<YYjXn{o?mHD`E=+56beo!EW?AUg4j0DT%U6@miV7OH)W~3nnBM6#l6qn($dA+=`>;mU2={V%3)(4L+TYU<#0uY<dVcSO#_EDmlRG_H?`xtH|96r4Zn9?j!3--+!J?XuhWyl<}e$tT`NDQ(+2Bq<gF|BJlh(OGEM!lIa>COuPF9=K%&U2!Lmt<n_BkpVl1>aBnnBREU19i%WKZifRB9-=4trb9;q}&iC2@a53`c5*T2oHrp9T&MEV^`d}9+v>jpl)uAHyVq@CnDo7iBE-HLMiStt^D`$;KQ9r*b8j2=;{TV6wak9miTvXgj?))%x{7CtHe`^G(|4>VyA+FAQ7X{+eD+8IEu#)yQKC{(Rd(0gKV`JJ_MB6#wVUI5CTc=IF*dINLRhPIx;ns-9OZOnI*}o2)NulxZAfx$~6kDobV|-7?YV;I(r*<)ls`ZYTSF8UQPO4<~hk^8v7LD{Fy!I<WBebDqfiT%zIx^P6@bG-z${}F>;2>fzqV=Hl*ZTLodATG255B0h0@g;TB}gd=6zncdDd1<m3<2gMr3L55D5@S}V{5d__qfO+R|UL6^^B5)PA|ytWmze7Y9^zlwdKhTb$(HGQlIhv63899Ny!8RNqi|c=W4U_1;uyMP};#km%JPRFi-`e=T1_o5<5$l+VF>%4Pr2I68Be54klbMCKq}Y#en&@b}erq{sM3b?9AnR5(S-$`%L?SrB#}eGZCVfYA6~?cg>lZ7<{kkA{cZ4s))rYh@0gL^?UYALXuyqtslrGrL`Re)fzk-OrY{#ssMA}MfPc>Fcg8C;UY&)E3F!HH%4A(MS-mU!__5eU)jL59iG({t1QQw#$`&00O#xC+Nz^$92zdfS(QD}$TsgsM;rY+8v0~K6V@CaQyLF{>2NWIStJ<E70$<krmD;W=3HY7jl@?hn$#1mkU@8jL__;z#&Z7K{*S`;jG|mE-i(A-<y;^|Fv6QSYPH}`IM$*c3_V-ASC!HjuP+9Z#bwW-sGjL$@e`_Yiz+0eoltjHlPU{fZn7sCbk|+NakRok$n+JdH+()9nLtEtmNJO#z*Y!g7}^Z5J`wOha|h79xgSkU)VKVBBi3=iM$l0!+T$LyAa=b;>uu_B;O`WI-k+B$5Us3^oB?k&z;=_p918n2q5H>9rF>OM=uRH<OkL2uAO1as?Q~JNl4?TBjUU+=?DDK{3%jtf>}&rz&63$aaW9ibKS+KZ#d?0hit7cmKezTn<lS(8h)2XuPRd6Am*)QiajBxMdYD%66ituJf`B!jqv-tRZaXwzJ~V$WNpCYKlw4}v18ZrqT_z_4_vX2>N>Kpsif!X>1opb$4=%Sj^vPgUuJ4z=hSeanfuuzw4-%~kGMG6IE(%nF%ZuqTDZt$a*#tXGK;xt}ftH`Sx=t{UNzSjN>51G=EpdCuBs@hX61d-h_C5pA%~;>O*<XC`B-!G2)tJ@aUMVvrU<p{7gT5uC<Z~=?e0($LgJ%evhJ#q1`M=^6OPTT=+NkKg9;$(P+@<_AKK(R>qV}S@hPyIO*L^FW-p<2|xAZ4SK>~3sQKQ<+b%4|h!`XaY05-tQkIL>SVqyaEQb=DxL!kf~7{?3wdV0{qbZNP5stI2IWmhGqAg#a_`Z6$e(1@tfP}7Js+j>Yc3YC&brU5liPFHQ_Kcp|3zZ6?ayOC1`;|c_oQ#{a4Y=hyHc<c*Ehro4iE^{`pT;Gi<2Ak;AR4{0N(i*K7W5f6<*?<yiW0hV3d?IPdETMsEb4Z=gXAlVs_4x_GxzIxRl(Mfoia97;5SD(_2Ec_+szDn@D2uBZD%M8+wDKGdR4?}8L1+}%0x^yTZ-b3WJ=sp$-^+E7g?8`I{iIRxMr(8psu4*P^5UGl;8lLdbWN*D3SSZ>+tOUwn(}k(+>?R}vD+-n%Dba>WIL#SKSY+7o?B7Ol4<(N%|~d*sq8Q-JV-;a6>n>J7(z!kU3aGA?v@7f<=(S(wGleeu_^4pf-ASuJX%<XiXoBF6xJU_xKK-`o*nsJiuk3ZFha^}*9cT-=hyM-ZWjf_O>2Q7!s%!Y7_mtkD-}TAt{sX7Tjhg0Kl1<vLd|4s&0GPqC)SppV{rAVjw_qN2<M{GPaJ4b2Aq@tbFM$w4lP^&bD6t)1#I6Orxwz60Q#1P&?181V#d$1_{a*i)VQ^V6At!}q1g0wet6o*zj()g6`#|}ilxDG+JX$C6gfjpIeEM<%lF|exOpExZa|cgCH8%xOG(Q|L)nnTm<LTv$OQsa-!RG3(!L}qJ`e>m-J`G7c%%!@iO+w$pGz8g*8r6jCtReFuYtaORyCi$jD;M6CZHGG<et_AQgQS6QGio7uwDy*xegb@LGmm2!Hi6L1vfUDSq<=DsY_Nf&`;<O<(JD4Jn<5b#UjfE&Sf#|?pds38xD$w{vAjBs|D2}_;#fPHjD_-GsT>Q*aRPP{Nf_HRq!8VIZC3ffbmp4PF>y5@6djBm^z;5M^wuu4K+iB$g>FcKT&}hnRELGKrZ<*Npj7~Q&ON*Q~;po1xJf!Pn&A{){QWMU+@GZ{U+s@52E~Cc}{f_U9=;^7VXcB;mSAbqc<|a;d{&_sbc{{A57+lTSPtqln;g=vJH_+AqG)RFMxOEn6~NYtZMwVucB8O(Y;OmuD<29CxGK1Ti6^}xIo(l2T?gqZ<*`790Lefd@TkC<B6`$oly>k0Jo7tEB;Y!W`-OHxP6^>;d~5MCN=NnJZrN^)nrHdBV`lQZNxaf$Y#oZ553`6Eg$%@><#fM<7DjF_6i@4lgnt2&|Q8#X*d2p)jZqUiTw$r53Z1R^+5n)n<65k=o)2-ejB*?3sBv>g<1(e_cvM}Ps^ptyF9m<yMR26Z14s2mTMD7_>&zE4tvg>sfXZpP?MIcrL%8X8e`r^u^ZE|TnypF1ewnIDuP!HIe1kd3X+({HNL>D9z~fV%*3ma19K!uJy+}`M~09G5fURO=&6TLMs!1{Eb{TCn`G+@HwfThAl3{KV0NJ_;<2kYl3qldZH=~8$<JKS)(Q{&6+%!Kuiuu2$0#?j`j=FZ-O(nz#P>Ei5rU*j;d9?zVBX443b$&5fmZhnbAVkiqhr50^YZYrWFiVN_!~t>xQe=#_6{)nsPogb3Flxl2?~O!G^pdy-6$w9Nn0C@q;8K;9z5q}hUzOkRnu`h;ddHF;lb;!0g@W{)7<P<b0x0!L0-@-Y(FnDPtaTg_H3b$0_isj?+Yt*61iGTZLqtz^mUB9H#DVK$`Eb&TE|O&-?luuXkwq28ek?9jf~wBW`^Y0FKETuLRbLn+R=xM0Q*TBqUt+K?4H2_8-bz4&d?iOAXH#Z=KJm^#w!#V9}3>Slp_$o(l0R48jrUJD&R}owxP+)lol^D?|TAJL%2+?nUNKxossx>a^vH)D?-~RGu`N+3VKkzD|;3_2yZW!x{}|))8wsf*rb0spDA?CiWWJYvniOas2#L#SM_sli*H0b6Yt`fnw%&@p^b$0hg)r#C!r&}6gCQ<0=ALX*jtnE#C1Uw<H^A1)1P>Ap|-Ni3cpo6P&*OtTobc~z*%CJu&h8SBVaHfoQ10rFG!n~^~t5<h1F$d9WZA<HPu@czs7El(4-swY+ZoaVGb1l;sWUF5+Po7t{N$jdm4%b;riTWP_}u+1YB;kt0)>0xoC@c8CXJxS)089X3aDkhX`$&24f^w;1vrvzjT(BfXKVNQU<)HbC84t>!M9BFeb|))8_|p%0?S}NUq6eH4}j1Oct%Hay5Tuno<a)x(j0TW8=t4=jK3LmZmOpQ#8ZV2RK>#aEb;l%Jn5obn2#BQf}aCae7(HIttD=w!K!+3lcdj!1pT(0l0;_hfpW~8WIoyflU~u2j-kX?gW@yt!x8+KPWxbT4Oa4L0l6Zo1GfE^LWAYlhH3wKICPriwwV)QDvk}*Or9KfY!jUPk7VpM|wz&l3?f}p@BS-d_RPw`jB-r0yMOiQUU~3B&7wrXkg|1uX$C6*p8~0>AyjN>JwNfa7_9S)a!DC=1-p*?GF$jq4?8g?@iNyinKR!3-UyO)idM=f36cv`Yf%0D2cYup_<%kh~iMSWdK{+FoQC|jEJd-wG?vT<q}jfvr32->jA%A#}U5{gg`C-{{jarJwz9ejl3vl*lMZ4poNb5!_+D>z+fzR4e*pGQ>JiUibt&=GpzaT4Yl<~?oEg!v00{!T0CB7V`KN4&P++yI@q@wMtoJYmLgzMFUFq$93U(T>1&=3a@~(Mx)w6#wQ1Gr1m}UUYi{>omt9Rjn^i8XSvIs(_3P-PKo#{qe@(mT=!mOW-%a*<2<boSpkG`<QKZ=nM}<KdeN+`*A}6^KKoJzEXK^Z;hxP~&jrUcyC9kgV5In$hiiOz3aGiDO@ULzv0_H;#th@er0R-YsLfBG6rUSllK&(FnS^5#;*HPB1r$3URB%CIPOh4vp1kl4g&YPB|;2>CRsf=&)D*xg0*ZjOjxS;RY{t%%(J)A<eF2F`Rd4=vi0Qq>5hYC<_4(?h?K`TA|>Nbv1YQ&}0=muMsl5!>xAJ1i<^MfVF7@T1IjRpIR{UCG0aHKQq8XtW8eu{Ve9syZyV~fF~3wUc<Nu)B+D;(AE>g&;XL3+CrTCws4joPGAJe^u+D(Ssu%j5RJORG1GmyDVV@{1M#Rf%hb6Sy<U-|a;9Be_JOLwW%#$t!HQbhwpc;ICWzz{#|mFaycN=Y-MnRg3kcOP5CxI4#rz3*Y(;$HD*lL<M$7wW)>sFZp1ww|TcZHrQn5>8wJNhB$<^JN%((1l|5PP^@cksy_sRF}+02G{mU6BcegNN!citol;E@Is@8l+E)FJ>O=ib_-g6Bz6e!ACKXb-?(4MiqC?#pHBJ-8|LR!$T&HJnRxj+Jf_Q7<&Wl7}zoQk54GCqu?4L3J1^^7^tULnNHUm9v35KAJiyicjTgJV4!9LteoL6PYE8;G~<TaV6Qsd7VYxX_k;lr?=;Ybx|o>L(d_GKvb&=m-r)yYScSZ}K&hkBF5Eb}0^d_!JDb#d%rxNU&=pR~`*!`TC@asXfFBWmt3AH=;pH+KWnfyNP4afFe&pQ3$oR}A%qazw^_rKf1B-Ay|$Y*^rfeKvjpSm;|Stk%O1OS#no%ao{u&O>$s>-LMNz{m2=?|@}>E|=^0LRxqL7@7S#3ShlweRd?Ga67?2N^{Pp{O({Ok8!0pSwx}zFC0hu;6`pMJ4&8k#)B>?P0QSRFbMr}Lh9F|jO<6%=g^X(RMFZYBviu;vq8TrI_xK<QF2hzsmZJ{T+3mnPCSPl8%9zkX2A)aL5k}rE5;mqj8{+*mBo!hn-*FK`d=wM%ha~Vtt7gaENGx_C8HCq0@|qp<@9sDFWKmfuNo_~cz1I`&p^;XIYQHh-u$z2Xc9h>J>+;owq&S_nGlr+1rQu!;*8D6c1}_O4+n|8^rY*28ACc}mVHnW`ul*Pkf}=PUNJAscqZX6EvB|(z4*giAWaQ5AYtFi?GfPn(rte%k97vIaOBYqG(N?PiR|6Z?}R;a&sy{y8vu&+#PYG~57x(i(oB&i$>dz>8DL@zR!;DMxl*^Ws8(ne%P`g!DMQy98*r)vFSusf%Lld*js(1S+3LtY6EX>R|86~g@~(G=jqOoDzYE6tiI;ved0^V!!Z9ru`;QKp)Q~7g^PpKxqa#}rGbPEC7t8?t`5KTP^0VOop`4q|v)qhI7ozz~H=H7Y$u~C_CEqq#MNG-Q<{cMH5;EB5H3V#eN)u2oKUSb4j2enC@!!~H>823QBqQ@?2L)2F5IHCtK3e5M&Zx_@e&Bw|w9U2=7%8c)YLPqIL%ZfQUi^Q8w~0#7=vI;v*IcR$e@OLN%ihpr1O~y|iE<WTUJgxQ9_f&?<&CML@jm4M2+;-WbU%47#^>0ssY_DsVS?FK@Am6nJ&&YSpg<ay3M}R!Pr4JHo~t)HS;Pd=a@Bo36B$}=W?)Ckx#`C@;S77M<U7GOZt)JD@6{F&8w#Y&JbD_4=`l<NKt^#&6X=+^W&f=HMU<<E1%>|GMLZ1kWC-++n%Fosg5~eV--JeEbYIC(>S1DFRh<|P;-U)@V?Ca^B_S*!4+!S~&m>kE_04}_jsy%*0$RUe>`rA%Bh{vtlHybx6wX`S?7*Q6CXcQnUrzTlVtZAkrrs2vN@jBN@ECeo_QBqkD@j=@wl%mTRz;eV<%gHr&E&##1q_f{4ho$_-aOP(hU}~+7^1R&#65Cb;~r8y;qY^y<+Ee}Fe*b+ifB6C_G+S#WHl$YR;VEdyddX-;(vi(`8Jh;{r8T)=r-W2q!RsejR{~ywyDg>7QEODD$rG#Jq+o=L4vMMDB^<}(GatiSovvsZyZW@O>9<MfJrqAXj~&>Uca*7Zu6J?i$p5uzV0lAMHpHFxlz<nw~QKmKZPGd5Z>SO!1x@W4kmc>(zh<GDb#7A(6~hG7Y?JGZN&a8u*nWl7{GC4En|u7&V53<nl!p|w*(TEt@%8GqY~(5a<x96gcW0wwPGtjSZ<gN|M1x1qU6?G0)Agyh}0$Ie?H-tzZu~bxD<_!^5195PSjCmd>5+-f&_I&2f|%~f?(g#SW@P>c@&|TCPXP<Q_O<^iWXtAX|EYN<%-w`!ib#*rD(Dv&Mev;(t!0*HZoY3lccgvxkzVcNVrdn8y@6|313)hFN|XY)$zdiV^<`Q<_8BaVM+XNUH8_L%$3i*lOe$_g@Fnn<@;bY=5U@RA8OvuQZXZaw{|YHpo_3ko$Eh+*iWFk<9(|9PR#u>(auXdI8RL!S`L}L0>B2%VpkrBtWH^F?}oW2?p(xi(s%_5tpo%#a6`^%Qi~Ex;=_yWMItzeKGT^*A4!A}yr5%O5!ETbxl5+v5z`i03`wLG0d^xk;4xKsAE~F7My?N57NJ?eqNk+XYBj2X^OK>Z;5fxhX#Gw3VQ7Wi;{{y7ZU}R*^q|lL8gEQxAzh?S;?R8dQ7NT3^N?rrV$Y#`>D^R%Zof-Ge-9Gto+-1~RX{;XZLmN}HbDtbiNW9QRe4x2C_95sL!47wM4~DgR44<odHvdf)i8gf%f-~H6KoR~X%#h@q$eKfON%f|CfKiilCArRhvnNxVaiFc4JaV~yB2BlmPDq6s^ihPtTh%B0MJf{KZ1T-A*gtn%++WabOpg%3tEA8d{IR4bqMUbX$v8%#G7*R<0-KbNx4-Mz7GYCaKU`>zFqF(kxSZBU+mRsgN1xF$N^OUGj~3nSE=&2em7#tOR<yO2|XK$erjHVD^JC`ZBZkBC~afWOZ3>zxs$#f4^{Ri(og^OS&GWsDw}g?6%k<7h4wlGPTt{*jYIoQJd`}hWA4bC^Ua|Hs7k`!88j9o!94E0J;KhOpQY)2q#&KWc^?9SXLLME61)hsurQCJ>xudtFu^n!%)BDG_7j8g1?xSw78OsY1GNkw#NN_#lDzkBm=NxW5}gATcSXZ={+l;;AvUnbwX{{9NQoRF^y?2)Jx{LNE_&Inq%w~s8|pm>6op6bCiu9stius5RK%*VjLEmFgmiML8vy2O0}nH7;x>RY@H}|oR*LqDJfH#PNMq%3IzhyUhEgDT4m%>udA|ci`vc{rZ!_lq_3*gef0+*{yAu-*5V6v#D#fp0r`+&i;K{+E@Ca{G=HN*05rC=^Lplmr4waRt-$W@#DBBeT7Piwqdj-NGGu=b2>gen>{8(TAZCoot<9zT9?HU=|p2(dWie%Sx)OsEt6W_pFvWk#pSBk6+Y`E>N<409q?f0dVc*>fRsq-m9!dFfUzwt2Jr$t(6Jyr4?0N{a+>i}e-Dp~hq2QsOQj(=`4O98_}TXIAZo2^fZb%{1XZlKsS3lbPy`-2&Ts-eJJpS{fKml!%_6<J0<`+c~2=I-CtR)ls9O2E6Nvo`5_`I~$`BK#NF?(BeD=UYD^vJ0*CM~zUP(&|Wzfk$Q6%Ng!8v;uPBi(a!tN(5ONaX^?o%8}!Rcx&-xAlDZ_fw#aDG~tZI`QXJtliZ~2h@#(=*A(<Q*(1qXSHfy$+Kr<x-c8P+V=)VW!K>{yBqJ&?PZm}mh6c2oGSd3KUb#C*)1Vg%4kVT{7w3hJyX$%oP^Mvp?@tctrbY~{9>H-Bh6;)rQftvcR6lX0Iibvvw{<yZo7p?NeVIWR17?D&pPE*CRcuA~K)xGUf}D<z(|HQ<$b<@H#!2ep+7`C?RcI~cZ{q%C`f&_oa$=OF!~&o6uC+4mG!vi6c?#6$>@GEg9Y`ca>IviZ|1&^fQnBIoYE+ZwTox5fR)$S9C(3{|5_NY2b^V|FNp_HBZC?b>DP?+fnfpNO$X$Mlj&~q+Rl=nCWW{&kf`6NqF%wl|I7{i}3?^0$S!H$k0!d-NFALF4zu)69tGVFYsh}l*atSJ!-hZqN<wXYUwRf|itzg%3FwjIqC~D}&2}EkMt12y!!PCIks>Tia5w$cId7IKl6uYJb!pL2?X>tWgK@b^V1VKWIqS)sp8VdN<JrUU!pXlF8VeH98ud+?`z|9^GST<9XVtRfhPJhJf(539<XPhP(q{cY4kp9OAk(II+t|9Mg(+!Q54>U0tme#mgO<O6v3ma#7s#{wbLhpTneV>XSB9>@cGMa{`NlIBlEpJ0>dWCehB!vjHf-;cer4+L&;Rd`>zU}`b%=V22`m^{oMs6RYatlo!SMer0Qz)_EixQ=}KZsfVfjQe2hlPG4Q^PnyM>2|Zo1}9Thmdak`|d>1XA4yrC<|wnQb_WvSC}2v+=xb%h;Mm~6RoJlqP|)*fiG;oED0s&PG7zSQ(2h$KSZNYVDYsNl+0tO@Dv$l*FZFw)NRG8IrPs8>w~WP{|L=r@n9)4`wVe`Ed*qh;!YwSVWSJdfcb8SFr<PiEUGnO`R+0CRg5+4drL?ROJPXz!kN*1Y6#*QT`r;uaD(esC~!cr2_@|rQ~|)RsP#})8nXhoN}Igqo1n6k2<`Wfu_feUN~%h}2Wwn_0-Sv1mPdr!Rm}x$_vZ03xqz^4;WRATYA0s#w3B}#pwb@hgqxTQx82VP2vZ@Nrkq#+5b;B!{jF$X@f*rP2VF*F>qf+%k%-p@R=~*&$$6>K0?RxolGwywyftwjy{t8vU(fxP%3?%bd&O%>BY5{>FmgHX%T+tEth^6!Q<q+!v9yccXz)&)NmbQMk^>v@<L;R)qv8=NBjy^P2F!iYznHf0HovhB1(H)asMIBD5++kMLlo=sFg<pyz|R@NaY_@GfbyFQ7cYg7bxLU{2_#?h3@32n?{%_|MGLn)lJ1LNa>R`eMe4C>mo)e*9RRqpc_=kaOlQ<8P4Z0PyTDdmOX3Wz&H!mt@M|mGwnGbq18nf96dGZHmyB>R(0Af!;c7Tk<silQ)$J(py%adCN`hpSTBqjaBNE#D7)B=yD(T0!#4Hz9%xmmPunb3JgvI=-Oy61hhZ*#n3exoxu$Wzln$&jaP?Ec)Oghx&pw4Q#{v{q(&w}ZdwUT|G7ZOh++VX1)C@@XhU;@&c@%aN*I4?a62JD+h${XU!A$ae%#LxM;JD*5DOM6p3WX>B?Tsava{?v?yRN{|=5|oNNhI)de>B=?A0hki@VlTWpCzE>F@EShTb5BgF7B^hesL35df%t+S&&?wSN3n!5T3WjmRm`q2P~Y;cgz)8nXjh)E8n_I7$Hx2#hyDeh5_t#Y$9FI^&eX*a-=wVPCzi2?(MvWl3$UbUWD+5-@Ft4xj>|o%wZK>?&wllbK6|QIK)29Wv0)$!XJ}a5Hkv(M0QgD6_9yWdF-3_9s^#bS|4S;zw=8Gihgd<n%hsn!WQd)QMU7$*E30Lpro5@-?4mO$8P4iu5krTiqS!Y%)X|S}I&@P>D*08vFwU#XQGkxSqQz8uIptA6A?{*@fKTFOe@6>o23EjuLeI+qh4Vbm3)+YT+#$tKpj;tOf~#3<MNGL$@vOT9q(cn;w-3)-)W^1Lik_q(?w&ER=e%cq`5sH<n2rC1WJHJ2ZIyc83+0sZEh1ZVngt0Bh8LVorpOlCFVRJ1YaeNhCCwhDeShOaLpcA5vhNM8>o#QW;Hx|#zjkt69z~l+`<t&~Cv(mYJf~BgRS{4FCYOr7ZrIp|xH)8#*`d2T0%^rlD?>GZrfy(RINQ-Ay<YKS&90I)JDO%VUPNjiP}48Y3@`w+hyNC*tl(F7VmuP8?pKo$^CjqC^7?;lEtRZJqFH%AHXN@U?f+i#d6=rQ1--2Bi{HJ4S_J^7B^R>0<6wgO#t6k&a7;a=m-Fc~e~Jfl9K1M)_#O|(Q8_bhN7C+%4HwvDPW0N-A%@rH>*ESylO?6kx^<OYJh^K88iN%Z0aUXONyeh%Qbn{?8&4rMup@BE+PtoKa0+zwNgIs5B#Du?ny49p<Y@W<Rg?Dfn;<#w?m!ctvrHiMPi+Y8P+f>sl|jY0vmdMwLfLIe5;|T6r!%PG-G_7KNAoJyY9a|2RDgks^mmGwErA<4c~4^30w!)s6NvL>j??fh2LJkkv)Yfkn{2viTvV?|0q30VW$k=TF;koP2c%I1bJYIT(qBiDm#+%iHAn}%5~)o^M9Ak$Hgsk0oQUC;0szlJ6sa7YaGC^lXwEf&jV}gWaSF-inEchcP(Q{`J0vEX)BRLFpOZj)xi%=i2gR)05%~NN-5daDNZ3_Zlj1-1vu_Yk-|(ej>yi>Qm6-Vb_ji`S(<?IKhUS0ES3yAM0#K^F5^fFpXv>!3`1aq6zir)=_9xJJH%1yOhBimMJs<}{r7~Invok{{gczV4d4~?@ITB;XEx70+s5}YSiqic^FD}}>uGHl$lerp7{<{?UAWlfCR=?c-oxg-IyBACU^jkKqKficLvPvq)aL~D9PvkSg=%yzpu;r&%^kcwUC1!qi&LhWS1C#E!3e;e6!1+=sef$TmDXNRk&<u=eA9By)G~%<yNM(la5F!-q`v3dY4;1ymQrU}*(J_uYT*ukUQTASt>#^q(xOiZTD$vm$R}e0z3Z}RgMh?O(Z$VYmZ!?>adFqA{kN8lU9OlTW1T)Y7ozEuH{pT%y7o0VgKDo`TaJUx+LQ#|tr`F2YkEBE}^Fov&PtjY4FIIVlS>uC{sLxA`1NMu<yjJ)Wi|5AnTJhdiW4)A<&LF^7%9MsL<gw_%icjINYY%#fl)SjP8<kL?=vW2BEYw7&j?LjqB)I#%RhC2xo}hE#<-yQ}bOp=6KMx#h?9_kG;U`i=?x`J*OHV+^KU`^NTQSm~bTJX!H`wD&Br143S;afEAi`MiDOmU84}3m-_ZHGYjMM|FTrB*t+AOkVj>{$>EA_Ldfo;Uf>N<}Sj3{{gdt3~PL;6RV9t}&O?`*TIPwC;CO&-ebEn>>AQ~(OIB_;RPA0R{+MldaY_5rjbkIjRo*Y{g!3=br*=IW=L?VdHn(UU&yW5wXElo<~r_6u5c6LB;6_ho<yA+5OKi+-QP`N;%mr3TpTpZtN%`++1TG3122O{d@NEfZzQ_*s1`>u3@=#0>Ws(9Xlh(%4Rezw0LJV%0LDQ|nnV6XH2iYgW!A2II*zJ0~z!O(=mp`f&nVf#?l%qvDwXvGn7NsYd$7lk+i3g<K@nOdBFfuMC~aB;S9adk)|*)8c&=5C#`P*X$mf><lh786OCg=W=u--oauT13<h1%cTEnyT&>&V~I=k^inzT2X%K8`=hR|s&Qp*yM`~ULA|4J6xZ#i#N9{96VX)CO4jbnTky0X=?CL4x#<Qb^ShP1g8I^6C^()HYm$0Xe8f?4XS`Pq`tdQFP=4DoAF&S)#9N-r!B@#&vL&Z=7v&^oAg{k;p)`W(vGbX^DD*yO4SxJ&T#k%3t#u-?Ng1jwvmPL*=<F%_5HA;wV91p=2>bH>P=wp)hlpD|3O~ZB^dbc`6C(+_r2Ey5%hOdY%hRiWr5SR!{nY)Aa=mq9FLd*<h>HponKxBe_=r8s=(t66<_%14TJxF$P;{e@`nxr!qf}~B`uI|pQ!`Op)7^U<E4go4i<C1`&$foM6??1(oFfZ5qw44dK;mei9)qZ)92%|s+jA2CDyT~M+de6v6h%Re3Re*Cj$w;v<DSM8z`IU!e!ig(OGB%Nfe6VwjBLpu&5yQk8>Eb|eT)a<%tHAz2?sUo$*HemNXdmhN+k!?N4PoMSR?fvl3zkT=%*hLLF!LRm3x`ftZ-?B^P=8KgEL!JYZ%I^4^vZ-l#w8igikCjpL$?Vo(^C(7(C7=mh~%hX`4Hl#B2^YEX#uuX`djzK&UDl!k<dc8Ygeiyg-;V6BCn)0E(}qH&_Z)UKBNF#e&jb_F~|czrF*h$F<Q88*GswWR#dst}?qS$tMX*s*}^fXAh+xXcqeQ&LN>3$>mC*+QEf&LEO9s65z_BT`3`skuZj2iIc}m7bXGfR}n$vC^APm1Rh3DjFh;bQ`{xR%7H@;ixhAnxWQ(BI^ERP{NsANs>7woj*}o8p0fm^t>LsqO|%yS-~7z%9Tq{~WGljeU@(ncdEz~!IgAx=28u|7;n+}{bew{`@b1ClIBipf@Uw4LThT_g$s=H))~LUeM=xA%2SGHOM4`kzAV_vZEwUp!h~Qd>>HQmr<g%KJQ`z&E7M=V0?_lz;x!<6}Vb$UggEsN{*n(xdV)(GJ*M@6VL4UUw;A|*dsyc0RAuAHKIa&q5LXIIu+@x5Dxy&-HdU%QaK{G??DqH2(1>!9O4Vhi?R$7QaLGaj=(bxeX7<fN*f=PvfYGaK-JSF?kUOY|nAd83y3h}6c0|T{LAedgg`{Ezs3q}tmc<8d}(}c&lwEH2As-|7~((s8Z)Cd$IA-o6!OGk)Eb!E~Mv?5H7>T}p*)gi_gW$jgTNifs5vWVRfp(D25=6b|CAktXjJFR$xygz8XnX}<Oj@gBN?7$jLwHz}7!Q80QbzpEJ(vgp+8=Yoo(YJ?&OPu##lK+O$#vY^hk>Fh08XUmIv%DRq?tko`X&8U$GSpf$7p2{bV6&sw$AiB!L2hy+kZ{mK76KCz5eQd;JIBI8uaCjB2;KJzP!*?dLSaK*R81TM$(G;l^Y<h5D42E3b+SoYfTt$}cUCATvVw@9wf5*J%(O%_TqwHwnK`s{_p$6+=G1mW;U)(2!%RoyX>GX%CpZhpkq8@G@4n(UNLLFw=Vv{UnwQ-(^vUZr(h6sWclyjxUUH>;j}YoiD)d75QGA*U$S|&Q7IvbfRHc!W1mI5JHWyUDrYQM^`q~efJ1b`+N2h~?0MrzT){|5yYNg5_kfSxAlOUbNqUS{dK}a*XKqlN8(5iBz(k*^lbvmiK<#&95iV8A&b9+@RNuQS+0MxVQuM(5zh+3;ul81?EK-PpeuZCw!8K&>vEOGUl({mE>%Uo?mtbSoWZ4T{4KaIO=Rzkod7h@2c`ET2pmv%xnZH&{BQN^=`Xdp<poA<bI$9Z0%=1~*z0^8;iu~|gkqb(3<v!pjR$y_X#xME`5KJ}c&v*9vD>K*7GP+@YdILP5sa=_^Z85m!L>dn#`G=e~e57;ui1&G8v!VKTB26~=z_m2+(^17X#{G9{wB}<DPgCRX2*KOaF(K>i+L8h8U(CSIU(!7fih3tdDfR0a=Ma{AUfz*S(J<GB{nPJV3fMQg{{E@Yf=G;IB&7L&~E(GvUOg$Q<F%Eb^PiIZ{h<x^6Ep2))5{pvQ^G_^=6e_xXG%b2LdZNFG1O=|)5mzx^W7zCbAM_w~^tvh!!9r)n%BJm(OAw%2&fSa9vUPtAEFw!9YEJI^Wr)@U4WTQSR#Wq_^N)ulUJM1erGMw}kUN70^oIG>iu-yECrob+^yW2bVFXASiR&bQ)qtQ41)2#%C#JeU^FWYs4c#qkKb)F#g8~M_ydm4SgMB>1{ynMvu436HZ#Yc2+!Zp$!Chpdfswx?;Y=j-o*5iVBZw=s>G$+>Jq!5)zJ@-G@_QzI{gMp<wa<7DQ9IcUp#J`A2R6#?6D;=LMVKhvmExf-_}Ln&r8?!(@j(ydR`R_xE*Zq}X}>}Y6+M7}IV9Z#h8Ua~sxcFS$!#r=peNRa(Knpf%Km9(-r2~XMmV_C$z4A@M!36DlPuFF47`S;klPgA&5eITeNp!ff2#^1KNkzF)M4%N1uFkeefneyv2uBsq{J<%a}95V61jiV?D78T+O<j>u7(`pqqUBu+O7>LXXEE**L6ijHooNz(@sS5dN}sd;(H-d85z-39OQt^?54s@66rZLCCu57?&}JkZvg{^LQRQ5wj%g2b}-`L_SE~w&@RUe6F`t2v`9dGjtVMiExXAt-u3VpXp+@(6~b7|C>RNOA7c9O5w1NL_*~VZ{e&&hq#s{rG<1OS6n;$f(c?r@b1PfPtLK1R?=`X=uGp-C=aS@~KJ6;=`sS?p$7zq$Z98z{cAy$jJn1y90&rRyWPx3eWI0SqX6k_mhYQ5Nd%V5OX6*(?GG@r&^eO51l#vN>M$3>8ACzf#y|@ePS%BHo#0_umm+~>(LFVXz@Qt2Z=ss_}=WJ3Dry|fvlOyKN(QpZzVrm6H2zV;soRi3;9Gb*_y>M*S{3f2oTgLGr^hij7<S3JlxJ|!ZF59h|Sgfc;R@g8g@1(Op|3nCnQxJPocEh@h1@LCtKEIBtAt=(A=n0Hjn&+Wpp_0{wy~C-D3Nt13D&O$WfMi90`26}33_qc}tNOL8U~lHa;fhIDwt^&r*I-N}!!vDOl>|g|Xu{@)MF>|kRyB_l@3XyDTo&|x{L@ZB_+QZhkSr?&a`QIXhOR&h!uK+<)>kwk*A)PSA_V}eRR@zF7KT%nvA6@j150W#(>~wJBsQLq)9aKw@|@A9`nSXD|BdVazSe`f&FNeJ1yvv(m#GZ>32i_fuOt<selLN^7NcYe81Ut{Lnl-r(>kjJcK=u9=XVA5!c_`KV5^-`a{-k{mC(Mn!Rnk)F993Qv9ESFj*|(`Sdj+~wj()N?{Ai`pZMCZYy*l8zsm%M0BBi7SlC3gH{ZlxLY7M%`VOp=zoe7LpnMn|sX}+(<V9;iGq;z6Nv%OKr2_RdErbu=Yit70-HJ>F5I2w=A0(qErxg$*YSjsKm6>GR@Y<5|a%fyA<O>m^gpj5bMbhE9!H^0ux8xNKkMJPH9?<NrRK)W4<r%bsg)yXVu+gv0CS3BW=5XTF?bxmltA*6sB9+FLteuB|$FWWMq;_1mE9{(#@k52jtr9!up}z}N$~1yn&5Efr#E*Aw64ieafs;(q^(-Nkvw@#-cf{`ZNub7i9Jt-gu<)y3l8A5lg7pnV2DydYfE8sUXu-_s%8rrX!qG;jy(Z@Dd5|jv7Dy0X%4<!;(Ks2TB{vf$(>YJx?;>mF6-{oV(FJngPs-Zau}qL8pZvWG&}KDf&5L)Eb3myc)DO`^Z^2443+^Ps5|_462Td$s#EWV*K@@OEAaIbH@t>V1HWz`k5DfS(vzjWTU9KnZ9>p#>O}>~Zv~AI0oy;WAch-pFvrBYtII1y)K?W&$p+bOy3$IW#6@~Qtq7R}xr5p`Hcd5K^HODyY*Fw?m9e}JND$#&JXt2eEhvwH%%7v}8jSRl8jhq+%@pcv!0b{_+^GJ!5&@k){yq2i-Ktgc*$NF@UQV8eD7vi}-JTRapjB>Pr<XuDPFE55<9Sv%&QO^n0ZVNW2C?-~TSK~nbvI}Lb`C$&7*mf*aR=$dyX&k<BlVdoLp$#|x%FtO}cshTqHK!^z*h7E^K!x635TS@$aIYMjgAJf<1);VYX)Sk(CD9oi>uTik;&YQ4m*Gk3B(;bx&1?eW4S{9;(z78bHmYtBghdMSOG4Y+nV<M0iIl3ct^RmmCP7DN3?mPnhv2kpNPxFU%)eZXIDN66*x=8TED#kQWe@*40EtImc960V>C|mV*shx&(~IcPTq$AT0DaaRLr2SAHo&>YFb^0tW~c+CvskScUg86EsWx5&(+n&HreYSM*2DZzS^Z?CcE4MyNre}``6NDmb8M34g^rvPvrCdDyAD3=kx?WJcCu7<LkY!6z;~NdXm23pZqv0QknVhi9c4T?d4L{I$yQ^gjdrX&>NBzRU7OFk2-<IYRp%qdCL>1H@`d&oB~U~3%%Fjh5<;{YfwC@>!*0n^w95M2pa_)0fVMJa{So9B&9*If0peobLcXDQJ+|Rf1NpjSWf0RjuL?%U@e&YiIU+agNQ89n_Vkn9S_T1m1y7EUp$$X%5eXILGn{TBr^+M)5+vl!i<YmkhAY0`OKwYy`Pu+*c(795o7i>@V8<Y_{xSmV)=*u(>VTk*W^WCp*f+c;lDBU86_9yhWb9i&dgkTZngzf#<U0#OI4yit0ce@?1fm!JxMHcK8EW-lRH&$_uzWbwQ>K%eEt_1qzfHjsGfGGV2UGWmaZ?HqlF_MuZCQLWO5&Oybld~U2o8}jVGcP}%tY~)hC|htoaa3MeTRx#4CYy&MEIZdco@lY2MH(B(9TEFp+XkS+0JOw(25}7oIfS=by8*2LUaThY|n%`B&+DH9X@G(jyW<f<|xz?VGCz>%(mGpqQm@TZ_r7OB8@f9j_rl$&h2o+)7_YUO+h_&^V#PI0tihaMIC+d&}&=p4uke~1fGBvmT&ALIlCNrC8S&PxgIAN=)aN4N^HIFZTO|~bl|gQ`+@^vY|OMo-BJn<&rg1uu$D+=+A|7?>jjiN0g&p<mp|}HF#H-E81J08jFTLr@8)lz;rDeHw8&AM$+Xel@AG0qjuMAx#t>o&yCWTVg*ZWFKBJ%c&O*vvA8~ry`5U9`M!~zHeY=T>jd+_94q#~x0Dx!hhSvbN%028J+QaEi!$A~Nub>pCk?ZmzMwkUj*hV(Ivo%T}B4Q=Cdwg{wIf8NTl3IopLXwlFqfi>ZPMN>6J19a3n-m>Xdmp4Ze9~}xNi@3lT04Mz%3y?2WMTq`d36rsAMiZEAvNU5;X1+z{wGeMBrnrW*6X1{(;SabD6stzWsLerN(!ZUht1rYr%~7i4RrbT?p_PF!*S`*<C6V?R1LpOLKcuih$-lE#&WNJYr+J&nz6`KH<ql7RDco*O&X*a+Mf87Ku7{ibHSF)Pi91#O203q&{c7lM{ocHw|9A~ux2FSjI=XAom${r4iz~n5|;(U95wyDrDXj8JHzEEQ~A<VZaq3srNFZMY}Dj%86@lyCxU<ZIHb)sLu-2gpW$>ocj2>74bHgMVUH_jxbMB@!eD}m@Paa-sHcOUxedEH%*dTr-ncNX9`<F8SgUqAigv#gdB)2Va8aBIrT^pc^gYr+k|v*8zO5oc{TV$%i04x6=KEAgICaeLu3$6^&1TCJT>o{4!fcNmTVnlgIgUWo_%vQAt2ztKG&;L|G}{$WyUy}TWO{=kPneQ3-I*AJ7hKHIjD2%RYJzGIEA+%a1;W)JRTchHN!yRI?j)coeu;kTz5?GBPH0+rx;q;|>h<jTUFG@;M66IUf5<<wNUMr+NkS3s91p6li`YdZgRBk?@Tnk5E)mgZ=RTrq$KzPcLTNY^Iv8*U_9<2;LLiE*MUB0Lm-Q*>$vzib+s1VNKIw+_bm5<b>UoVn;&y(ohbtEbRiMq$6I!gKKGLhX0NK7Ti3ArPwG|Va$Y5QOXKg#XkbP<$WLozGGo>)fwgcTQ0x8yBzCwW%a<<<LsKLR~opJ0+(%A`+4M`(_QUW=6`+K2wo?Y@U`?Bnwiot+x&u;q#fJnaqX6XwEafZ`gBZYP2F<l>`G(mG>hY@rb!ZjD5S686KGpqsEgZz6LWFDkI`_m+gKzdWF8gv4y5zAvD4^@PBj>p+W!SMzye^>y$BP(9E$&JXrABp4ii`^6G)`TI7eOvHUKYIwn>moQ6Tr(Gjv;rVt1xL={LmDIF#Y5i0Jd=ud6fs7UA^zt{y@XThm!<q~pa6T|ry#A?Ng`|ZV^?gQg8_zET$gt&yg-FXQ8$qWJHVdBb7!@tbq8h<5oIev_|hFnbyo#`pC9H)9wyCw1aii55axLfe7?Nb&}<qoe-?19hk^TynZ?}n8(lHH7?5XAWzT+*UH1dOzyMw;<=OkTGI0uF#(K;2dHM2%*^*t*08ov;Mi9XYQFvT_Q8ku>1pQ{xO2~U?>K1b@JvnBqLor-8C0Wc_fo5#8s;zVqNB|Dv(REjAauBnRo|WJjw(Ag_FvT-ZJTD!CaPwQKoEnsdd}yLITaQ$uTO{(KL+COE%?*7~eDYmrWB5Mw&!yzuZ$Bg!@WLAI;Z~yE0A`N;GM!nKF^)r<m$_PKrZc7X71}L*Tc!hsrvoVt+M>7FZK52x2v^X)j-Ta;w!H$chAwjBCWan1NQKX<RnTeH-;}<9w#uO^5bvNb_&=hov@1kpI?@?U2L|n*6IaJfY$=tun;A61+|x&^G~Nw`?WRwBq`ZC@9TB>omXl}GL7EG`!h(yX6RJraQjpmbMWLBt>tYgDlkUb0e0roq1oI8w`%R}zi<A!loFx%%+yE$^z+`1zrAc3`hi<=+fg=xSyX#kTH}ZUHd7l2uP%6^K>=Y8SQ4_MQEE91_Cy!Qj&&SqcFPq!+At<ybq7pxg1D(ry#q=U~Q%Z5GPOg>%j3I_QBMZOGzsKW+4hR;Cbi;P<oe|QHtcWWNWXvTV1?;44b3_})tMLQ@8WfJn;s_cm2;m(%fDF-2{D8lmMqsVYWX#*ElK}}l_VYkimy=NwCvXR-1QR2dDMykfKN64wW1eK}c=**v&2@+U8~m0@b~deqc-8bws5enW+eXC@<(_tE-zav=99vQKt=hkvoxWY8@RyC!sdw^{6)PKhW0TU2ntH6yu`b~T+Jh3Of$p7^I%+DHP?_`o_y*@Nl8eUGwB87J-{}V@`Gsw3&O$+?u#w~|XPKG5CS9MqGVLVW$60ACe5-=GOcZ|+Q$)Z41<ZzgmhMaRYucsm^QGAwqvHOPV7<g6A}ggKiv|OSQU>U><WAqTrd#<}YC$d85C!I*v?cYTp2)Kx6IE3Z=tIUOai#}Cv*VHtEwHvFMYRwKg2hF0w;7wIXMZAx&@i%gWITI_5CbVH`Ehy;iR>PAj2}ceinu_~Jhu;P%ch;`fSRE2u83MbPg4uzaC@VKiFc=fOWw;(l6{Do7-K)IqitJ)QAaXio)WMB3^grd0R)K}`;;gjhFegy#};18^k20qgk)p%^-E{jxichw7!biRRo91=q`6NI@D{4&--yPZZkT1z(_R??v|l#I#P}mdlIrzH(W+Na$Y$&#D!w$d#$+V5no17+fq*}=bJ}n=vpA6F9k`V8bAGV0VqZD`z_9_?tMq`aF5Po5hI!|f^er_Wk&1R-pX5LXlacTBUv|NJWWwJRL`8mtHH$UvI_0+T=4FQ6JiRE)_2#a)`bg?v3?uJGBP%%}chhj8c?DlOb34p!Mt9!c*Eo{#A+{W4O<D!Ot~g*^|6hi%B`}nP&aT0XbeRg3sW7pylCSQ2UH&9+xxF;FctB291%CZ`M&W>DCMtUgiRa+`C)~THymr;?Q2vS0FGdLnjI#8OY-13M+nuMgchV2}+`RHho-}#Br%K5qo`**4PPYOIu}m|~O~8(m+N14xTk$y0FD>{A7cA%=E<deMz%P`pz>i$NL*IWuDyuP&^Xfniu0I7eNL1>?<7IKbA*cLqvHYwV%29CM<C#7xE(28ms1FQRkH9fV7i<W;o-zBaoB!`800~Il0J`0UA23<-LIZ2+S8IxF&e!m;8JsG@cda`fLKZrq>HQ2)`|9zZo3j~96&$%ngKwW&?`FvyHX-Qg$@eD{H^lS#@45FDDsLFhTe3Ed)Bh^C`aT{6LL~RfauN27sV+8U9naOt_3U-tBGI6;R-4SQnKu(c3lG0m<sa+59DYbB>#)G`miuO(Z?{4G2}(@c>56{8j}Rng*WA0IJq}f$JaUJ-A{~-dO9NiKEJf$_<pz>LzBT)0Xpq?2&lLTdXdkP9Y|ffCd=eA>Z0XK=GTIp1)GQ1PB+Tt~k_^6(bC3@r+TE#a6>w{*k83<l)Y~_BuEpPz{6HbJw`w?@6vgIz?Bz{LR?Br<i4gCsns@9Ffj$Hg;F6JFH{ci2eLy~5>0TO(j>KhezqhHw=I;$4G0p_l-Bb(fK~R*;-(zJFU|1^VMFK(c&;J?sQLP&iuU&G}D*J`lJP>j00(4ZzI9a$aGQMSU!(d^FfkX}n^cW9<^W#z5xYGt+!N=~c(RL`CiJDN16DbM<lo$RthZT_AsqL<U?`)OSiTI~PWLYdB22++24aFBixFN#emkl?}P!1Vbh(|*&a$y+uwo-h2&AYF2O8;OX$;ZFG6$DW3xAztMSm2Dds}`n-StqGR^d{DPb$*ENeu1D?E#Zakv^yTpmEMcT-?J>M!Go!Fy}@uZ_7B>yWu~mui&vI1+ze!lK+<(rE^7hU-L1n49rS!w*Y^FjivIulW`FtQr%7tSDFkbiC%^Z_`<>hy;q7XIoQs9Fa(kP0r8Tl58no)rIwv)7hCer0#qN{yRe8gQcqeRzO+TLe<;FYHJw#*O$=1KYF5lEvfd~^(JOA%=dGbt#_YtGj#~jb?WNv72HL_c&+_qH6vHc3Y+^9rkdO_Z~HRdQu-Ap;5pj?uIcw2Gd%KMO)<4uxH#iD*xiMATgNvow7jL5dD_~zCJRf~W*y`tf97CDJD7WkM1EW1)48xqEW$F|cqJew|+X_dtP%MnGPzsf?@g@Wu@<_$eu%N}iKkwyWcDOR!q;zeG8@uFwKON)mnh>!A2>FIeIx8lPN=gc(Q%c^qFI7m-=Ds8qt7%Lu&H5xlwdr&3QOf-_%YHZ9P3wvv1wW<+X&JbQoNP>c#tq)UOk{eTdKU6bDt$^W;L`QWO$H@kTi_B18q#n!Jj#1wnif;tXV=8xYFGvcBkaKk@4o^d1z#Mu`1XN3vu!(FM)=pSO`IQdQT^_dx#V*23SfU+WuUX2D2p-0t62?iVab<BV@F580<VKJr@6aVkyWdIrHaZkI`mWn8VPTDt>!-hR_Bk3x0hvm0uzQa{sHXke4as*SSJz?;yPv9OtSUY~>FCY(l0cj6^&W_ip<%Ub6@va`I@KIi_}a0o5|8frnnTQic)UbMgai^h-3HYg&<w>rQN7V>EG)X$t&4#8vDmyvaxFWM56Ih)Kk$d)2lJ*aebMmw{1vgQIM&iNU%>s@7qC^ofWH~U0QzOd0Q`u)_1!1rymvf`kH*xrWFRJ~ZKNgV1(R_(w8y$qVcSANp#SCX`*K&I9Xmrq1tLLQnE?xbQn?@P;GJH}S-7hYZHRhTwjpvsNpU3Bgf|E(qEPH8LoKAZ5drh5Q!v6M&1S=IW^#E~T!fcBcWLC{S*Xhxk&2%+>Ss21m>z-cKIw%ZiCx``Gxc1biR6JEmzM0qr5U>bM}aP@CX|mwx$~Y)SlW=MRNnJ%`8pJ+)`7uRq}^B|MDu;CCOA!LkpR)RUbhm%CE`<7p_7d1-^X5K`{C#<t@aqtfT1ZTx7rtSIMr%Ly}%Xm@V1=x3{(w_7bHd%$%bUzYTCpV9yJT+JT86@4BRvN;cWbd=TY<)e1wnZ6~G_{NzesDC;_CyE9TFYm8IH62!oNvbq-Qm58vkJ(pyf&6Scjsmwp(td9KN|UEWYG@Wv9=I<4)EP(^K`V|(Z?veb-t{~Q<I`3lUe*)T%ZC<aCA)pz|{gk_8qT&`LM#j4+|bsh<cGYHGf58$F+EU5urGDp`0v_k*y9a%E>Dyr?w@jy##ewV17S0_ubti=?WYtxo;tEK5pvm1=k1F-bfY2QMZa1Kr@`NgGNi*$eR@tLVpNSplf!xD&kWJyTmJ5|`6bA>oAiS1jC?=Z&WX;K4Peh7iCQ<YT$E=80r54C7c-QKvyE`27E?z*fn8l;FIT)GM+Z-(}JOM_ae6Poo~FOm#;i>~~|NiSm`ADYeU$pMt@DNA&7{y+C2>#L9b-E9#-y*1(^_5)P;?g|ny@uv80DozJ)V)iJ8)p|jJKN>BG_&lFP*`H-yZfXAg%TN|!dOVT_Y%Lm1eYA?p^>(Bh^|kQ;vqQ=E9opl!n?!`_Jg^W}hg44LYo>e#?xe>yO)$Z{6aa4$zGp|*vq}F1<7}D>$-@}WTgW`S>W=x3opl!cQe<pUc`y*5csQk>G*mq!Cua74{wGE@r?8_^c*L84nOxu(wctcO3b{9<&1g9{`ULUiMo*Dz6a@WI@ac?dAQSlx$}f4i`O10q`&GUnu}8w(I<=e140s6w(k0w35D63c1j<|2-`~q4_L3Ep-(DqQlCg3Be>QX)&gLuvHh#DBDJ#B=?h+@awLy<T?&NT!{4LG7;*PC*SMGvadn0-i%or)%u}+S{Ul=%%Mnh+S3wxTV6G*`EI;en}kG8n|8Q6g)bn;xPRq0e|IkDAo31DO4MQ?8Cd%2*EYFbrJ%xRQ}U}%tz2Dns=^gug(zHS|o9UT)EC7d6Rq(6@NtM^wJNB(v2$@MN=Z5N=erul^?B}KJ#zdG#$F%v^Ktf<ic3g7F|*x?hr1c#o>4{%Wq2v|;ElGCVd6a`L^vLqq4`BI}lxl;KXSma6San_^doa`C$#Otj7(hSpF@c>M27T!e%+XrM!PUkIU^cc08FKiF7M|gorD5L*@J{JX0yu<0*RODm!=J<DDWpDlvF6(d--}MLcSl6YFi7Cdihc&G~YT;dcNTCibqC4mI70|n{)k=a?Esd2cN5rN4VdFYvuuA1G06%gBGm;@ZuSn(?=za;VE0G*GgiiNtEo*Un;Supb2Ml*1;IT&^ZDK9tcvEmkf|w;gB(`iF(<qHgjkJ}$_*niG??*}t3INPH%+yXo5%0Pj;MweC#jg?b-x%YEia|k$XX1Qu&7Vs-?|d@FB$SU;aPO|ePDZ+SC$r=RDv+(!FW2F{uwp0hb=x@cjsre77E-okQ|pkzo37BX)_TwnXJ`1?Chb9pAWr{w0BLjDjY}6{)JS}MKtD$q3*lagY`h<^1tMqam%)ZfPYa>DbpoV*%od`;S^I=|my!sLmA|ZXG!fs8qMGv%!z8}DN0DOB;#nh(E5{v#U#o4BrJ&g&BkyrT+xl8LFs9aHsW1R}*2%3-ABi7g<4^U%y3O`}|J~Y%AFP?@j)^(&(0HM+fui8g%oag)4C-=u77xYi5&^OhsFv#V#FY@lFIkgtACk@o2kj{chF&e1iVvz~7K5Fr;_2-=k=Q1X)B<3TV1uO*JbfdJ1)kJ8oIc9$kPHxLc545DH5}Q`QvZ=1a?x<&A;N`K=wS}mLP1=TXpzI?_?0xd4&j|D|5J?$@&xIVKS1rFGD#cWF7Z!|lUT(*^<hvJq*Y9fm->&%`x7&yfTtqu!439823DOV_{Z-;0VLazHtGNJ*9~xTvw?#1q_|TTUOUDG<uX*6kZ-TsoFsj1nb{aY3=fd<C~XIx(gG9!=mPEJ;~MBtkYygamhMv?{Xu^g@g3&QI}-{qH<3*!x?qjux9X7<unveFpxA!aiZ)H|c*_@-;sx=}dNo>F%3>)iEamyNLOB~ec~DSk04Id(iOOtLkhITMTdbFdkTez6zS-^?bBV%D<{4ui2LTmFA}*PCOy^j<s*U#x<<el38g}$UAn{R%nb{1PPIXw@AH2w8VR@SOoC8QGLU1GA*)`6*^<#Fl-Cu#VlEEONe<j0XZP8h)!$4^D)c3%63VWb)CB@&JV|Y#tJa{N3Q?VJ1lkx~);|Lpcl6D%&S9#x?e!X75%@l0jt}JQ0o8U$k7H$%R#_H%+>GfuiYxkO6!td#9#d`!D<x{L_Vg{38gj;g?-<fHD5T;M;TgC()yM(`*-)(GCj0BVW8mB3V|M%H=b9M~HG0TJRGVf{2;RJ=0qjd&BF~Cx5Tq4m#fo=4<a6p;4(hx3YW9ahsjzSYyG>7^NjpoeGjdMoCmqgRcg^<`AS6@=h8+1Q`oC7nCm>7~+ivKS7HG&V`?Rd=|8kcfN>rT0!H<DyKm!gHL++PF%=mbx{)eWg6L!8zH?l7#P8~jIou-FH*(F}r#B|wSiQv@UgGL-wl;RIabSCpgt!rSvKw%64&BOI59s1*Bwwqgka1=c~myKY!vkN!)JpsAv$h#=kO*@A1!B7s4XZ*GU$7}3Q-E)xgR*W>nHBn}o=>PEaU_BpT&U25`s8UFpE!qu~kP1TUylzxOvX22-~V-W~~p@=^@COo%Q*G+?Qd(kp1i^<7wOCdHZybU=9<lLac43|OYhEu@=?nhIui|_U2tVWeyzBG${;)8jzNF>|!45l~s1H&;cLK&MV#lIbYN`vIbIW7qXtA1kSpR1hI{HqZW;1|t0xkJ!RZ){z^7fmw91yK%&>JHa%0#rN#I?*^JGw^Dv+RVVKGJAa3y7bodUt?*xJjqD`DhT2k?CXC~DBj9VJEe^9mb7G$eiV2HLK%1nL;^1Y76OWbf?=Wzv@{Qukr-rV^nomCDnum+l~Q9FKq=HNv{@|_O7q3@R7~e8*lJjXYLrAPDnT)qH7O61stSfp4oHFdJPQp}fx&@KivW+xm@@(7O;PR+m1sg@DRpsiF<DF&kY+Nv6AYRY6U3l8kOWT@Wr%o+AV6?1)yrr@#Z*P3Lgn(*R3Z`ctwm+BX%mGqm2;&)7#sJF2vyESEVP!+=XpF2NAsMH2gTy}g<#X;e-AQz791Wn4`>i67uPZ8V^+B6pMZQbf=eFH4TF@F4eSv}^P86mUPoJybn<y0^Re)BDs!@`X;Rfts^$aDxg2pH3W8=WECm5{Dt(}jswqPk9H!D~W*%j#m&M}fR4Sdygta=5QVNPdFij4P1&1h8c{n=za5UC6a11C%x1-B}rpf83V(92&$xILt|9DQA6WV5Cf)da$Sb)GrxqR&SakFEEN#jZvArO9EehGg+k92gnikp>mF0xCKjqlsLeJmySYq;=XByM-`8GgIh(7Cy#ccn@9Kjn8G;h=KyW>5k-vUIB?oW#h~1Oka0Wy5FK@uTu?nx$#p<gTX+A`bJ*Z;mOy_ib=_y{X11N7{Wu7-I<eUu%K-r^=;9rZj3h2RZOaF91dF7w`g|5DVyhV0@HfB>GFzlO(+ElJufKi2C*(bs2lH9kU{4J!gpR1^fG7@?Q8N4v6p_#7hj3%G;zJoWJ~%o&TR~8kNUgj*S-rfsvK38#5?qEz6GxBYXzIBpi>#Ln6Hu9>A{Vj0k!7+#94zj~NolPF{b6NUlMOG(`C1zjc23Ejd(=4#ErtUIq#VK%Q&ti|(awKV|u#MhSm+y?Grfe|Kya`^EUL)r(Lc?5Eu0BA;^W{zaE&z!Z#1VE<eA{__1UxUX@LJ+N}IP-c#WLh-6MyQni$OY{wyn2^oQp?Xlhe$T2dY&*7PX4a1?m~^bNS2xkNZZv|ww9?yzK>_{2GIT;rmGInbDi;n<_U3uu<L4rB;wF;iN9i3w(VSD(fL%2JDWKH*#@w@YapA9C134_3$7-7SP^cp22#<<U!RTUytJL*`zn3%SLGQcf1JrySsw&oHH8F{lKcr-X(a!g1M+q9K<xg8svu*h@A1#-GA~0(qxIH%eP?!j=hN5lrRqT}z4*~*0vf&Nfyz+aiZ#3>^qfrWwb(RtWxnbdD%?L-w{1{5yiZ!bKNQ5QvwPo)i3Mx@?H)ATGl13PqC=3PzJ(yiCmMP(3@~*yJ^^f%*+@$+ZDjq6x<C{(?m`p3{QvA(~iiC>3^K<MTC@#BCt$(xwBku2G<y;grDRi@-3sD71!LkCTOCe9xpjkxR5C+4nC{W0(%zfJ?$LkGU?^L0@10-o8CaplARFv&8KFSC!jE(EubReUAsbtU24Npf0u2he4J^Av%$2(en7$Jsf#^!~WAhIDwwinV&SygVw9#NQRP_Rho^E?Wgrsn6tK}H0G%5We-rvshQZLSb0K$?7G|F#JVFd#~p4>~J*E0nQ;hsZ1=d`Wrh@c4^UGsb4uK|x_soI^u{Lw3>=mJulRJ8bue<VhMN$FHTwh3))B_imqsfF3keA{)!ZjostEbggB($1%432VIk}L{G2^5(WNU8R4_+k8TyFf{8Zm!#sU<-1?EDcdxQ*_e=e$>38pKg8;|&{jp0hK!c>Qz<@{uavT0Glnmo*bd1e$pFMvPKHnE<fVkJ(_M1B72Sv+K<HM%*wdf=hkLygIzxUmsC7*;!DS1(q0l)v{Q^}>*4qsGtVejX9Rh5hHIll*{j4cZbC#AlHa_!5onNu-%{Z#TR`BbV$<$e=)@Wp@T=I6XLK5y;4m#<+J8Vz-gS^+Kfq-&3Nj|!Fi5Q<c&e61_fx9()24Gju*1SopP(9X~jPWBy3Nd!jv@x1)+lOR$3*Wy>MdndFS#u_NXSdrUg#hSI6sWMrkt8u&RaBnCLPm{v<&$3ndGWa^O!GFZ)vYScxOtpeiy5CoM$^KPTMC>a%s|Z)$t~X4iY=7L`(C=P_dM!1&T$Xo)$jM|?vV1CIGnd;j!a)6~rI@Bl6x}ZAR=W13oLT#qn-mMxzmg9EWq0d~uY>z?5~Jfd=XG(>BMZCTwsO^XCAcLRE)Xbf$K|&wLt-f-5Ymv9l#6afi%B?)?eDQW!`Rx;aj!Qh+j<WQqG%5&3*G5-I@+A5r^TFzr?s4Dr^rnYcNlj%ikDgrV_qDHsMUdss1-s_$`jkT44COaTnEAGUXIgY?KrF(ni73+anTTHceLkn%t7FQmQuwi7%-6oozJi)bWt$v!Gg+|y6G$jmJ3B;6+w~e=w-ji`#}$kQ1gK>Bj!#<fe?|&IL$O3umIL(15sEh9$ZwkQo%TpnjDM_4Asn&Z5iBiL~-D@ZK`g|j5%U^G!$n+Y;H1a&Ib_|RN4h&s?y;Eu+fH6(0zt8M{MM3d|-H>9QGi3XmnIZEweT)!={XNy5KNpB_e{Nxj84xl}w@940Tn4c4L=vsT+kk7aS}~0RjZW!=h1*MjEQIFjcBDsi^`jUW&7FIM0J|^=CLU1*vYUkHf;8Fc*bJH5yy=aNvMC9mO<r!pzlhF9P&fIFIV&P6OuU%sD%qjxGapbU7B~_Te0JLMKM-!vbvs)@8s=3jqq;Z$uA(SQJ3v+!N8JT<#00LDO5Xab<S&=X?(~2U~E^3;<1uaN*#9f<n_Fli4Jg5eUsln+R1HK#X2dq0v+{5R_M`{OH`9wf$jRsH`e?m9Iv#WZmPgV@cvGEqAo-;`YZ<L-XtBFq)l>O1vz|UHITmm|HrQ>dYFBPCfV567EwG^)|Mk*T|eHzxMw7Wo*1sy3_1_@3ID^nZgp(c4HNc+_v8R+dFRNl}wog<=f5vqPxEbI4X_6{~Cm@#S4pvuuSI|vI8)nz(8u~l^G4a&kQ8voG@ns=mVJts5I9p%Hx0@voHW49+b-D(Qq&piV{)YKGY$JR!oqE!$>8KMLcJuk;D)Jk^vwL5CDJxAC;_u7CAr=j8bN*lKDS+3Wehb2n5pc(gJ0fO1@bokqkqAC0HzO)&rn<K8fI1)i!juyuEY1=4ZWfPOIZCY(q1609y@ZO#g!cYnU(9TVZXor3ts;S`ye=lOl1aSSdJ1psf7;jeH#S(&8ohkTJH#QtLpm;*Eh#ccL5KijNU|8em-QqvN7v&sizdNMqf;oyHnxBwx!LUI+GxD??hXCp9B$a$TqqnhHh%4<B7$yqKPOFT~<(=h(d%C7Hywc5j-W-0zAhsudNX@jU4pu!IzD6(gd<kdNpyY$wXDcL_RkeNq~CK&aqEDF<+XZ9}R;0rks9j^>p#{q(+3Xl)d1EiKD?3r280R9gdUh)wA4fsdyaR5#4b-_r$B`%dSscW}wK^6SO=-HSjE3R2LO-xUg%sZU9(sXsORVMt*gl?A-ez+FLY7J>%`D^=s=^pDq)H5s0yYTaBk+Pnb@QyQv`K-Z8-X5#=&WD)UaLP0-7JY{N6p?D@L`z|7s>lBB(cTqIK;}Z`OA+;&nq{|Y1HHYxdwS4#ARED_OsyUJEk;gU8h5eu|>Rt&U5pPDntnRAsi@?S3Xz%ZmxZz78vEj8ooOE-dOh8$Ceq5IyrNC_mR=-47oT22`p7myDASXr}7G;zZxXw~wc5J}MKQg$m35FbXV|D%@Xp)JrWWtvH|6{!?)aWX#<^>Ii@|6`2#RiiBoTGn2{T#q2${5naT7PvN1_3PN3@h~52G6!affbdATlQmmPw8sLv#lo@-NW<*{p0^p>tXRyINmo0wJ_0b7XBd7@7jObShnFLC;Tl6ue$k%9fuZx;n4CB>XaufC6{i-kguvrGD#S+4#i$8BCT3KIRckZBA5ZU2>N9m5>oW2&(9yMKlQX~DZI-H6pJ#~Z#W2CGS03zyK?+e3BoCQLO14Fahq|DE%HDdwuZW3#}0u^Ja8oq430ctHv-VP79J&*0VR4VNo0*sBe1&U;ko+Z;66wT2U)`*DwPh+bgXnCT7sd=fiNi@<GH^hI{NZNF+!>qfu&CyKj6EA-@E`^6DFpdN}i2Xvx<gRpQ$MceONP`h!$wz4_he#+|yWTKb*00B1Gc<C+Z3X?Vb^q{E(GYHf|GsU+F=PnZmUg5anFPS#+2mFngu*Nk!bAT&B6&G<R5%yH!jy)<$!!Odnji)NPdkl!k{nW?HHW4}!8su4MZf+>8^!tdpZRNoui1L%lIC2RI>LUt~|3&~Y9589So_|CQE@?E(s`I^ZsW_1Px&<;mv%(U2M4X@yJ-=BZ}lPw_f`E-Ihg+KqJR6rfH`ipQs#zbu-yHv}<62JoE$BTzqH)c&FpqeKEzTQHECiHBWtpEL{{V0zvk>WJoz=6+^<u=N~x)<O5W)0`E+_mb~tQ+)-ii_WL3JT?mPmL@uF#Di*-DyPY((Dupvc--NkXCgS9Wn$^mFJSWw#9Gj-^sYH=Q}1g9@dNvRkl4ugkg@^SM4v+2=}G8mpCA+ij0C`lgk}E20t07(W(bnG-Kdwjd+e2Z4G`>7Eq5@Rbz0NsB<c#TO~Yhgs9I`(+1CgH#LvVWC8>jb^)er+_x!svE{$ISy)<C4Oq_IMgJDHUW6y#_b8vAG&dD)`JR&nzic(D63di79hc|i_?Qj<9psCZG+wg8yaBrVqfx0avuD`5u@7Fe^{K6)}+wcYomKncPIVW?$ZGE*wIHU=wFu(cen5RW5ErOchQU%EOP3l0F=H#2;O{rlzu<P{2n!BB|ck&h!A>Sle?7KhNW_fiOK@jDcHftUfK+us_(#gGrB&9IbUS_=6qT%2&Zf19`CheEd-djZ5$koPMI)6pZlYfpd1S-#_Md9EYw6`<asPi>j?+QLuKrZ8K;R_|qG+C)}#8v@_H6Z!>1u)y3W)cl>0OOs1=3QH<cs!kgkR076l*Q+tc_$Hd=q{Lwdx;tkJ`n0MB*KM^n<fl4?pC$GT_vAZpagA5Yx&1s_*l*Z&q^8C2bKxQ@d&GI=Gtz2nW@ADwj^z2p(Hj7!?$Z7P`31+Dc8Z0xQ#7ji6`!TyFnEbeE1s_1C;Z}O4n?sgIY*U`)e7u%-Rt(4()LX&wA^#(_vhkuAY1uIIjD-7c45EiXDf<Yn`}hu-v#>&vS633@!2*x&r&;_ZTX>*%*(Q3WSks$$ey@L}_UId$GMEp?_oY(AzI&lqLeVsmmy?<eS)E6HnygqGl#dOpZMXI5S}=Qx%-=T?fgbMj@FX`2G7Y)mW9Na#g(Jkf-lDV`8SH)J2-rZ@@)T!5}(r4JGQW6Y;8qSV6*b1M%exIiA79&w{3E+y0ms+L>u>V$m*Qp}{8q67{zC8$2hk*mmobQx`?KUKE^qMd|#GV7?XV@tIzv5Dn@MAqci~W&WjJVZ^uDA`ZuLOb`*fu~nS>{u>ChJrwN|;qU-+!}HuWLILoc0PD~|!P%Zbf??C1%IfVpNwiD~Wwn6$E6pu~T2d}vs#9h#xP}Mp8|F<OP6P@tV7U_!H2&P7fp9~<vfGUED>yoaA|64(2d6n<6UdPhJ_%fR2h69MytSR^DBa8jdxrBI(C5<a@9PLyLw(Z>pv!3??D2c|Ib;jI5o24ZR3x?mXdZJyKGY(RcB0<*Bi2okH&k;v0OT(DBl=+lty@rbyk5WM88pod#0O$<&4oZ$?_r{>c2uoIEOI(jDi3CN*mLFI)N@0ap;R0?;?^|F(5#Gr<w?d89PvXHpx|`Me{R4`2Yj_Jl~K31A`{7M5<~$R%?1h==CHOLC;ZyAv9KiyE(j=tOsu#zDlvFnQ;xe^qXcN;a%s37p+&hI!Yj-}j~!|==_>V!iBM6Z_S51T1DbY3ZlV(a9Q-5-^v`eA(8lPKOGU5CK#a}&OZ{g1%|POTv}xIW##khbyAsbY4g+sO!XQUzzJZ*|E(AD1Z~hN-&KMDp^`>E9xCYBm_;BOZ@fu@VdghHX8OL#+4FNPBJ*(5%8$wtpiHxb0^r0&{R6}&0Ph%75k)f+eJ+U7^t5JZvd#7B;osG+bg+;27e}Z1X{o7~KLW;ro(OoEN1^(zoxzwTw;^SXkAUS$s)dJ#7sq|BjgY?cI64CR4J}(f)rjVr#wUtoB7)3q`>lw_c(^79=Nb!oM6*l`G66isM%uv%6MghC~B$ZuZq-;vfaIXc0_Bh`1)h60W3E*mX0J#xHm`$xl4<@}YTp?r#b0Bw=^(R-h7L3J>kSTr5S4CCv&lsH>L2%+5!x7(d4B<l^2BFuY?ZY=02!8&=72PUm{&6~l&&Nn@)=;d1rmmJNwQjWvDWd+UPXx(Z(~SzFl_kN%(#k6YKz7G8|KNAbpeDaptdF>{b4CAgFiF{rz9vSH%n<2MyGWr(sbTC(uJv%+6G`?ItDPQiz#g(27vG)wdso~Vz<FiWSpUBtdh9b~$Lxh)UKII&%B&F^tbEKd8Ym^V3+3KMGu%{d4M@An+BzTvK#mF=yU8?y4{kSqV5wYmH_Y>9tg#go>0Wqv>ose^u%yN70dwyFu9Wa&)M4DC^jC<_yJ&YfvV}l%f@0(%WqT=W8m<Xlq+J=Bpt20X+PE}5zm2jZer#6M){WwvWCogZ#A!9q+%%sfGK2w!U2Hh0oTd%02wgqjB0TaBw0?zd(`=@aVVVOV?MIAekpvEhI|GXjk~utu`O5-L6^NRa9D)$#Y#Wy`Ovg*E*6Bk`yen&udzc^c-A?e^u%#=5cJda{#hwcH%!Hna7#2j^9{-@2c1TR8;!7#eAkcY$P9ATmFk{gHd73WanU}oW4rXk!?B|2I^5lrm`IHdY0;l64HTH|=a_|eylN(GD9PCg~<oIm;V?TbvF2kT+T94*f5^ws{qpx_Q=mZ~S%g447W%Ma=*l3A@4rm4?eK68r+{!3)6h#5`VEEBRf#ewm(1zD|2UPr^JO66Lm(@5DLDMI~d$;l#wXs~WT*lHIgyUJ#L3~hpCQW+2h3tzx%7{MnwKD|`oCeji$$>z{*obIBJp9G$G#^$m8MZ-~&Tw|l13!vH@^eK1Ko`ifs(gI;{}%}s;PhJWTwg_Y@Y^#M3M$<^)z$W>6XU8gUIqBi-z!7H&K+9v53bsrZXp<5{;B6pA)3RHcaeUEbSVU2THxb7OTZQ1^7qh(_#}fB+j?4)O3I)7IbP8cs>HF3=30BXR`TrWtU_N4Dc8%TbhQM7GI#yt7LT)m&+B7%SDvsEit;fT$=Knr^^KB_3(b;-@K`U^mN`rkL@h-IgbgIAI`<^e^5+cJ2T=zNMzklFlC6?0|DygZbQ=sz$ynS82=XDB@6i+JX&2zlMPO~OqwH*c?UH%QbEPa@_^@+G7yS(&Sv1R7SYC%DJ-7!`6pQtX(<bP2@(SU8;#ciK&G%0%&>xN4#Wa9;nwT#mlF>Qnj@3m*VM&~5rSnK&dI<VDFpPhrfg*U;Dq5Sjp_&NBt?ls*JHbr?V&l{+;?U*UDuP%XM#hZ1I(Gk4%^72>$y~t+S_^WFFy(apKV%^$etD=yDqSIdl_Mc(t@@WHtCgB!P3?b0o+!NxES4ZR0k~$PwW%|)QxtkA4&1Stt;OGh-+$MNYw<CzpZWO1A=vVz>u1nuKpZL46aqJ;?*rPba`3Ld5aRM-6N(UTT`fHTT)a~><(~I>9$>t;yrKNh8r^;Lf*(a85n%^Dd7_Ew9ix!k<K?Q+UW7^&KYrvC=RUBm1OZ#;bhBm`2TD(Ri?MXdO8ankG9?k8+ybZ=(Eh7F2<ND1_L{nU?0w}qEQaj)CYbOy=hHq^UTljsG$lp#IFl9Go2)|Z(VBvR>cq!wbj3m_#Ub8P?X%yVUXFYHDg^cn6<3p8)u0t;bZdcuKGha92X+P1cWypERb|o#NfnusXdPB7F&Y>jl1OZJ!aGJHJ*YAni5}Ft&%Z}UAMMWi!C|QOOS4`IR6608VYsIpr2I&ErQDOSRvx>e+_U1qr=}6RyUvXRbfCJ<18TquVclqJWzYOoNdB<>8*G<D*2Ha>vnA1urq^{FU61b<UpSac6T;~08db9ii6w^0Ha#obBX-iPz^Da^_?qGWuToau&Y!~eNPB&RlOq|soA9Rueo&x>g^S86#v*&la~Dm?B{z`dgw9BsuahR<K}SV~TQ*7j3C*2LAIskL51BS?TWc|(|4&+ZpD=J~>3omSO8MrR@GNJ7-_yaYexx8B4S4RdSBCP?TdU?uzFOtKNqmj;Nc-TLU*ifukt)M}PgqM_qi7Uzjzc61ATKPQJ{JXaJjT3U*9PI{HEt1uGlyPSSE84J!ii@L9oaS!h?=GVEm*d$+c)9(gw_EW>k1;w##;FxPBoRm6YM&3uQFH?FeX<vbU7IJ;zxiYG0!!ZeH{@huqux!j7LB|5&V9jIH-B29R3lt`S8x$x5NqK=}>s=n7^G%D-okSiYdoj07$iZ^0q@;1?#WW1cc`1Siy^7XuL);b6xG(s3?d?Ae}?gOw9B|Vlpah`}o4dO_f5f6#N_bn0sC%C)1HOYo<Vb5v65A&8gUWYR*VISLTvWksne73a<vxAUO1#b33Kd<?W0%A9$I^xg%t$ZKJPVql-s^{fUf4;8K#KnU+n<lgR?R3vb>PXl?B+4AayGDBATGhhl8*X$mgoto6>|5M41$4gu;~(ILAx23o9t&$DP%sZt0mpzk4Q{06$AwiQKCZs26H{|2JubF2bg1v2Ss;M6fqel{6VnNSO8QVm~AIylU`TsxB4%o?M97`R8<_-s~OPSQiT@kM6ClsY2od=-6$NfbBDn072=BZKS<P!4z_b=JK;^)9m_U(g|sxEi$;Kn-b{V`g|)ZGeyVuvJk8E7}x`Ur4T7EVeEecO5MTUiEnn9PXkOTzV)lGAs5eJ%=$=wF^#Z3^K}#BFSV}A}9)x85f&YL>WFKm>C96C=K!hlVU{zgu;D2Z1^${3{*~MTPHOme#0JKW0MKhkDL*sdngG}rX@*E%g?FD`$>Ml{5nqP2Dm+SS_z<s3o_Q5#1v&CCzjGJ|C9!j%BW$~f*fJzH2snj8IBMPf>dhi;q#%)^4;+<wOHH6eV{V}lVniWy6h7P2Sq!1&Te7obn!>5x<IhJffZ5Y5==83ty=7rg6EqJv_kT~yU5JThBXTWJ!^t^(|8g!JkCS_%KW6*O+AT)osb$WF9{j>^CLK|ToXYlh=2j&H)Ax*P!K9S>A@3$X}YS{8I{sh())987I%zDR^02F>hC%+T)4ffJ;_q+qB47x+&tB?+7<o+EJQ$55}{R{ADF)(Xgq9GtRDr^cF0@<H<obP|E~7R1<*VUaPkD%YWUF%lpI4(=si)2hGRIc+U(yc9AGL+$Olv0d=%wl+QJ77lTkarrW}iYSa0R=4rJ*Ued<bhE61(0X`7~nCXQvP9AIFl?aqe{Gat>=>RXITLxv&`U0vLHna(f*ZX+e3RcmNP%iY|NBeB5!!q>^dhBKBLazjA)3W9<Yq^i93!nxhx0BZBn=2=ETTV~pA7(Mr5W*I&HeDMF+e=e+buyYAE<URYiH`5yTvm{ucH94W0PxyES372a;hQg*wevanXerh4-x^9!<KJ+g_8QI;rLAOkk6#8m4Qc|54+>ILdajd58OwU4Z2h=2>6ppuN5sJ(`PdAQiOlj@0PbD7cv<QVN(VZd}MQn0okS3r_fjqNEPE`NID}AU~w%1tu1KB0E&dU4q%RXNS9=U^nvOUMW!);CsmZ_B?V3N_6F@e)1M~1HI%q}WK=MNdMKEhMdZvUoDn4RI>A2U$3a%^OTeU5}pwPPiU28c2|)}<u?C{EaooA*@mH3-Rj&6NvxPO0-0qyC&gMaLr_D#VWvQo;BbpFocEkl1`7cHYr|uFilmCa2bhI|M39#0`TQM+5FczUWimMyY<iPCD9N1;>n#JnsL;ZaN*z=jNce5zC2GoSeLR>JHpkl`>#_dl1lbt3-7p=MP~o0`<|o>cN@WNJ89p;*5+4M;B3f6S{BE@qRcd8^&VD6LIcV6~-Z5J`2$dD5=J&wvuS+O52u#V_(2tk-)0hL$SOdO?4iwOLEEn<494-X$P~<G_FAgn~Zb!T1@({pN9<u8{N=_ix{H@KPHt^oGM>}F<!U&zJ<n#hyVmbroI$95mR;8iJ5<VZx{Z7qZ<}gT)H8`&p=7p_^D%lGXen0i^mk2p*W}mCaR~3;AUANI|=k7RPdZfqR@o*QE_var8bt-?{SMNV=Io_K#bN%(XV;qIPbJfj;B1*#WaE#7C6V3aN^Acf1s8t^F%A&Q0LDLKNhqYBDYwrKnp*Mv6m1vJ8C*3lZ5Y#SzpAOUe;Ifrr2PMVB<vsA2I<=ZPpt^0Z;WsHWtq$QyrH|53q|ut_vf>745;XOweHt;c+$sXHL&71bN{<<R+$?qV+<d#RsJxm%6j;RtkkTBs@LElp=MhfN{){{?E@~g7$xO|ItQPTB2cj15}%U@FF0^Vm@NoZXbM07Yt38&e(|_%G)q9Qq}w}$Y(f1)V`_)7k%cl=CN3WK@4w3ssCji)I^GqR{>@3@4r-BmV6N2*%I>qu+Z3Fk*GksOnC&|pCjm|+BdDPcEBfkMivjU3dEh=@j9(;t#B7x_|+kXp>u=PXM~hS{RL^}hXz{bVgVTuUB)oKWNL!b*{cWt9AZr?l<<G4g&-RT^o8qSbTOBgRDnanSa59^HDcfVn^mr$auPhy#9TuoWDflY;Ayuae+94-S`ryq;WFtN0L#gdiGb@uSe+>J7SpCvr!fp(ay$?zfP-UV)33PcX4Ytj&BJtJRREl`qP~_hB;1LzL(Ys|7f6o}DdlFsI2qEAr=61(ftTPo6iWt{fh;6IbtpssiJ)k+$(?*_Bc;mg&PQf=NJF)UEyW>91&2+e%Tt@T;avcq*i~RJPo9FuJY_kTYDM~IpbbVxXEAf^ZAL7ORQn3;aa90WbMB?g(*ESTvdKrcN^fP3l>1<G)^3VZaHih~XYodPxG_W7Xs^p@8t9;Q{lvt`IGf#aA^t{p;z(-wu42WE3xf2G@nzy|gMCJi$4YjE%NfAEN@ZwTC?+B3zcRkaz5&5Ua?sbSra!?luFQTZHN4bsjD+RySX7oPBH)Lz+Hz{TW7mavg7p4^dTPypT-e?N_seBq;AUkX+YZf5A+A%8B5-QZGi`eTab<EAvYDuFPddUa4H;Kx?#E>djs44i!p(y-dVY}M=;46#18%pcr>VZnkQ0qH+WmnW-7*EhHlYS&#P>*PYzTVJ^G6M@f1|z;PR>>l&UZrBlp5%hht6ff&22EQ`VVhpLGF<)3#N&M+e+ohO+;b~2V_S?{wIXvGjN){N7dOrZhUYiUthWP=pwRc*EaS1Z{;oo%PR(Am|0WtE)_=CK`k(Myu^S?+Qrvb$h(!-Hbja$y-wtPZzUX&f+bYH2Vw}}9h3|Fr*-Mn70Nl|@<q+kb8Hwm6B=)rN*KXZMj~EN*}@H1s+^giy^Ja7Z(CbYwBI;@F$h37R#K0meMwr~)z@)F6|E~ij$Z+E#QV(dGsIe6`TY6}i#tcO!R&D?mLSyo=k0Tmg6tCT9cr-qz7Vxa>VN+@Z*rl1IevE?i+fCgqDZ}bzM)WjX-o+kHuIM%jJ@H_a#piTUcp5EHkk;p&Hi08I(y?3KnyW4$mmWi7)Toda&)UDlH8j3&t^wV8+-j$;ij{W*b3e<?e&D9!FXFhKR_p_<sA|=lDt8XiO^q`>&urBPQ`8U<OvQwhKwgs@P5?lOjR&ecGYG7lhl`@)b72T$TXIz@8c}B^V8=HbXvk(1+V0c57#8E#QfbXW&57}Y41Jx<%g?@2#a*-#Jf``6NK$7GSg24vM}U=y$auyFzrh$ctO!hO37It6#vY1L2m8h9vHpT;m}>H9KdDi-*5}jGP5+fJl?TL9+T}c5>a4O1M^k|cUB!cgOD9%%B0w$annAq(sa7T3TukckHoHkO+v?A&KhQoX5bOBFCTPdFm8qb@ES0rZ1MS~nT-R_<xkz62kqvuEm%4(*>#CKYYySW@FT9!@<Qg)JvI!HHYa9vrQ(oyk#p~=t(i4Ed{)LSST7Ti!V|Xi-bLOFylK$8u;?Ql@ucP{zWzg>d$0lCw|DM*o@Ims_3mUUNe92kOYVu^s>9+oDc9q6a|)6YwLZnXh-?VMOYyA^MBLu&qX4;wekeYuEdFXR)GHjeo|)6%edMZ{*p;*keOCW|3@q%RgEzrY+&9R$MCesiv6m;o(;yDj`Q#Fu9FN{9mjNpnZ=>@_>_5IF0auee9=}LzjgbnbU@1iL6=E`w512`W<irL9ZGT?fzb+5X2A@Vs=duWd@!dGeH9n{h>DLWD_XPg#G8n4_$f2@)Et^v27?ofGzpL*fP}=A{ac1h#rguAq>wVho(Kir<T51mHXz%Gb9nl!vXgis^uW8zOj>ktq-H9^i&E{Jc&0z&E-psQzH%ciR<oa`VLK?|qVoN=WQ&Q9Tz+kNX7LN8k?8x*p?6Rh0_N-1=o2I+v@@(CVb}{Um>M5^@2;v(la)`MbO!&T!YUB@4U4N_7Ug)s4Vl?wlugHm!sjryq{+c!2o{Vn8@tgW5RN0U&RtDl5Mm-?XbDZ4}*d$34$q<(6(`<VmDa39ypkUw+USB;QMM2cCV->*lLNM{ng8}B%1N7VFSnX()#fs;9aE)vhIExlMbXQtTSnmy7)@!?<)Yfv^u!p)z40Pm#R)%EgBe+pMYT*RHdtf08ux+}6C$&KE6#k=J-k0g(e6Mrv+2-(9zi+{Ue(hif+)^bH;}%(W-x7FxEjiR{%VM3r7p?Gbmx8hkC~vu!uy5BU#*d~vxX~Ew>NjR-jC6QQS95GxoHd>zdoB#7%(-C;I|wqWICt_BnR&^h+l$YPHOP7lR=_WKF+>xFncQo>dLirV9k`AvFSOy8uqCvw3^3r(eBJAWR&|;QMuI~)RB1ZRCkj$hkOBUwU%64r=K^3e=%IHPKM)&=?oKzhwyDNC=y-$8(#Ss-k61*NV_>C6K+MEE0yB0A?=*X0QGM!l%eCfPz_z%1arP^;iLLB4txALhXeqGfd}hNHEjbFdf&&AM`~b#4aCsU8Z2luQ9FlP}s6FD)k`gPr)YT@#QBE}DXf?m<wUM}_M;e|}Kws!^GM~iHpy%4>17_Cbx9bTR#aoyBW-qt9kQwr5<VPjK@wKUNzFo&*!@$|1oWvC$c`?38omgv>Cm{X#Xd#H4W<yq|QWo9J8>uAB2?q0WHwzbKIqfDODt2nF{`YlrTmj#4+-}NFaHG;39{(9v#cQquzrSZ1O%3(|xQkYX`g%S*EH|?oqLKg`^mpQjgoK4lRL|HM`KTU-rN*0NtSWwQr4vf`U&%&8CVB>;s}_2A@b@$1#kaA3KNRxKCiurw%r~X}nwY(|qD;;eYZOh}4(3Fv`b{)Z1l=P@*-kEqewHiWG4;o!^46gxksvC_j9-i?sU!~Q!U(fiqH;q=oeDaNF($(!`ZvDOfEV`AE9KI+vH0Fx*UC4n!_Z3u)4Z+d2#C?*z?CCfLWK&mJP$gPoVoVwSFdSuKrV8Y+Nf<1{Q^?OV45<2`3HkP!l`WVHY;U0QfzD*jMJW{YOo_GwA((*9Yu|Nh)?<(nscbxVfSaKDS)H3s#18>(3w5b%hR4pN+%B>t!m5WfwTlpup;Ic$ZipX_>5AY*?gF2kAuFMsg)e7dA!8gj}oh8J20wLQ?oY-^rH||bVNsP<QQ`GlB*f5cP4CetrGz{gGwze%`q(oYCm!1-e?OAW~-3$Q91AZr8);aNuBHMQj3X*G(T%(jDT)(AcY>VPAbPaeH#%dcnw4|(fpGQB+cD1l?8r?WyS{O!7SKjy>eMJV#E|GAVdc$O}70q!p+j0YzN+Aw8FP!RWL;@r!k5k;Yx7R(dppz@|v&!eH!yS-v4DsXpisi*4iB1FyZoKAOxkR=CqxE#}Ln&H&WsjDQ8{R0GMeqH$f8ZwpdS~i3qtx(~-Au5Ok)A#j9ZQ2oEZ4Tq}Bpxz+oHH0}%^MT0`+OMMqtSx$EteI*kAA*)p~-1UZGp+8xqA-DSk#7SL{)#wklVlt-S<hpg1LAD4mNZ3lEg~|hIb3uTLz}3NNO!=szo!_<$_jt|Uga^$g=m$8;IUldh+;mj=bWXy3+>I5OOEmhPXwueXX>6Op$zr9+Ey!YxLuZY6j)mh!s(TvYpkxEIFy#mUQbWWTAy`8x%5%fNWl^3+{?q~<ks<|>3Bavd;o5-Xw73d@pR5S8tT}JPDX$}RFH6<h>)&_w9wt?XtAVa3btd1+HU$_7?amT@aQohoMrU}fKJ*FR$MS77T3&UYq5#^=BQ_o~|Gd>sVix$NoTQGs)KUEymsilWXRO0=%_u;UDsVI|&)<|?0B?f)S5ubr_gEz=Bd129o_SciRo8_B;tfo^rQiQ{7O=2&pH@B!8=a_kR8YOatdk!e|GrKAZTnpLA6S|`*~3bj#Lz(sYi8Hf5Rg@RvqRIs+z~G9+?RVI*yoYdbStVE(H^DqSo*96#DyUuJy+O`&s#623euyRcV)jX_RbDlvqJB;W1+ft-s^?R54Fb!%x^P9>yB^Y9(l7&ZZIEd7naOkAAq5>E8+WV3nFyZGta$+SEJkT6YZNn6oQo9>|*bQ3|0iDWks{a+6R=*y>i&gvTrlIcbxE{y|85<*{IWte!5NY)B^kszc|p_Y!ns>ZZ}&KSS`jwYJFHt^9_Cn4QqXxdB6_bA)?q1ep>y)AZMD*-AclaWD<l$6Rp^5V(|c6rH*=K?ZgNo_Ng_!uX6J9mWjJ@VsMRzIA$*zB3%VBTp-cGS<i;nCeA3K&k5U}t01CA#}-bbO#X(ejGR5C5z)@|nZxJwaU(`kp|wt*Y;R?sH`LBkr&NhoVXO_do~yk6>@gRtUOWY$y+!l=+(t{KxnWEz9Jx3^sOot0w)kMBnSozMqL=oLc47i81H!mbFL@@IY(1b{>JACYx&=czp+Q~hzpafTZZ(}-`igU2<2HJ^>?j<p=>Y0S>vv`gYY-RTSDDq3vopX66O9`V2H1?|fHTO>C=Q$3017x7-Uym#arj8X*}n3NvwI8AM?1;k-4zY=<i`B;uk(%vS=t-Nmo`n@D{XRo_{}DoBsDwY56Cnj0aO*mm}CG~3-O4#ymo*wt$o(EI<&T@l7kHVPk5Ft2t(L?s~obT1Up9$0{5#NI=Mh|E_BGh+Nh;?5yNMDxSzNpZs0>8$(jQ%2U&54c3&r&-Ult4gjKRBYlGZCprQcyCJwR}is;r;9b~}Oqy$!4ZLNe!lmPof>W!F_YyxJ7ZZL(2%oj|ycXP$p^~Zzqw=5X85K^W8$Qq0av|A!;tQ_fFYC^bmdLC?}5SlG|_{ipkgw8=|$HF7KCH`aK^cV3g&VOr$%hB?|7LpANQ9&_su(C$oqy{Hr0W@tZBL>`5g;S=v0JhD!jgNqN3dm~g?Y=8d=lg$-!vGDC%C!r+sFn^pDx;&VA#<8-P;f2gVza7uSx<uNbGnZY7?El~CK3}kif^#*lHNu2$-b@-t`uMc9a4Gc111zBup$r{li5+MITvj)^&xsbG?w;92Ge%sYZ$j10}c%AVa3%2+c<t}#R{I`zQ77^hF?eeF|uNBK-w0dZ~e$m+rw|*1x_~>S*+1>9YvZj(1{nE?&lUuJ#Vr5gp9kZ!nlo=n{3pT9)Cs<Yg5B<G0uHD=Qi?3(_9MBV)7fmmT~mi(92W(=oa5jxqIv8G*)$akQcvu^Np>OTd<XH#t0H4oU#akUyN^T!GS9#h3Rf*B0p>iM{(vVU@jgY9{^jJIt;#b_BlbdA-n;-x}<1iO9<UiamAW0{?U|qGjpSKVk8$RhyP!wD?-i>aVOBu69vDjdP)p%wQm-DV_*-bo;BaafFq*%IaXT)`gn_;r{oZ^*?@2hRtML6Fa-oBG`?%l9m)Jn5~80fp{+u%1=#BoH-#3P*u@Q--67eb-ifqGD^k`3bhX7&kY{I42R`vBXc?$J)~oqW+HFJ6k1!CUY)&<B2WX1qQ!C~M(z}cW?+f&xmP=i1DZQwUV3dwXYAWp;%1hJ%UVQ{1KiDw#(fo>Xk+c|e4-TWkjs6%3Fis$ZxV`*uGzV0)at2l5eT?!1(c^KxEbf<iU7;9WCE)TehswjH5xmij?KW$|QXB%Y>P|ajwJ=@f1x0liKrq7^C;A*VkpEO}s@_7LXCZ<<q)kUt?+2Tv#LiWbVj2bw3fjRJK>SXRAl$v1q?&evsn9Vo4z{nj8$Y-;Jt&$y<uobai?uhG1PXn*yH?T9i{t^2)Kyc)%>j0e-y|V)_Nqm(G}-&cut@`f=r#X3Q^BAgE@7U(x{`kX=NB}oNN<7Z?4Dn+jv~WD7#ut;${4gWIUNIhSO_8XbPIi72nB)xNsOkX?>L2Mx(SPy5`yc#W84f;pPsfSEwL}pV)w(P$%`oeM&N~@s$Ls&zvI%ihCy30IYL6!4mBAXg{sPteikr+_8_tjYoiU4xPy-=YSKU?RwTt1M}+CJ&vbt6te%nod_gz{YL{jZJv|$N=*C6#)iNek6|+lep0_8OLs3N(9YtqyDO)U08WRRP>>X5Jk3k>Nl-#LpX_|oHK{&U%{&>CtzHzta)YSx7W^GW!C?__-x6lk$%p7X-vsDln$nVq)HGeXuU|7ef9u*s_j1|-Dpk!fH_Si70L9$(eM7mk*6-py$lq+3n2rd=hbh|JtTszedqt;Uko88sTrY{ctS(etZKa0~E^>=jNUx}PvhOWYTBVjY_QT-Jd<ddFFgf5s00L(fuWb!>tM@$3xm-M#%(6hjt(kO|WW1K%;kcQ^QI#p#L?IPouy^406?`E{{c5S%ptb9asoB|f}F5n90@<()1@%kLJOP~_?w>GiG3!=iwjR#y$=n4{d38_(HQy<ZczzpHoIg$2{ouJuL72~>z?>dAEyrbQe?oVKGV&v%{;rHj}t0Y&jMqztW0K8EbBPiRvcGAhE;JKn+;z7VqD;3B4c7kk%JvalVsHbqyirSPz8o?x9sZCb8tjn-Le%Mt8=LKjKir9bu(F<ImruD^WQlx`2xqXrWZi^!XD+xfL#Yll_P{Z)5FQbQ*NXv;(sUqp|2TXbt{{~<TEGd?`nqs4}$C(}YXJVsAsKQd@r3{4$7t_`*0VD#76cS{k8Vn+S9H6Uq#LtX>4zhlKi;IiK>Ox$gM3G1?&cOS{u5|rl96G!Q4P2@N`Q)H;X;J4))GGyNcpp|7BR?E;LXBA<vwl=ACEdij?u3^TwX(txxNWnqQS2-7218hotMh6FX3|5Z=<-4Q70M`P6FpO=?au1{)1v4zPogW+oqteok%?Yx`1a<${qu@-N+S6`n{K)sKM$6cfDeUuBTC?eh&YXuD(kSM+d-{K`S<!!$@0VX1j(hIA}mM*B~1tELO|dgVu@Ztd`;1OAr4T_*R6Jb6^3Y`Qv>dLsA*I<zkjH_Ymu@zp|dEQst|%l9nH!_fv%Zu(W8m*&ay;JYeOo9u!TK9u*G)@rxMK(oL{3vIe7cHMv*U_-mj6`F-EW0APSs<3_i!cziE^+Fwqt@xHbc#B?+FbV#t}*%Sojc9@B2&Vuth$u!I7nVNJ$0Vh}Edf7t!kyDm6K1t@FNi<Yt;b#s7?w<FA0B~UUUQi<9G$h0F5`RmH?MP)fMX0BR*?5F%f=tr?3a5HTdE%ckk-M`?ZP_L@OZk~;NxUL1Mk2jtOuQ19N6B?(#@==mBB$R!kjs8lgH()|FtO?bq6N+3p^M{AqA|pW;!2elj`rPL-p{fa;H_rOt-1MxsD@b7%evmZu{EnnXH8+N7FVU#-JzCzVQS}#Ebn*i|14Sta=53yGmoeet`FB1c;MnxtUtxP0WBnS_*iX#WrHz2yKXY0!Pa1_0gAlB#&npG!sF=!(5&n#_0WdkkfdZ4@zi+BGg*Fh@bflB?c|3bqsjjgB>uFI<Obqvp8r~%CN)g9hm9^N!mnr5;L~{sC!Vb8RXmb#UB^)g-kGZ2~<c17}l-z|;^n~U@bX!sE+%f3%`xb4HgLHC8k#GqrkSVqb+fxErxTu~zk?;n?HU_o1r!5!4XQ4T0{%#|hYJ}xw!F=%@3#`Uxx=7t|0uoZ#u`nsXqBv0n!-VA_8LlKa)MSJs|M4fajd?6CqL=~HOV!AR5u!+FOI~QchnyqT%|4YJ%C3*1Dx<UDE3ctGa<*C!p?S5{(r0ST<?Ij7v2uVS77M*XhZm^xc6fPNZfjB2YF`C_=2NCSl!Ub~aRh~l&lB7=UuN@(My5K2zsC#?OD{czv;bz`a?+DWd5Xd)hRdX*q0Iip<(i4_XW7^~o(VgXWlmSf)}0b-#1%?Je-*0ATX4HdjHCfQtvj6r-@&_Lw|9&lsY6&#Op)w&{mK%CYbFnb=u!yL)c^uEoA@NZmQyn+&VEh#1&yTP>!2~<ayV|NT3v}V>i=X=C6vxKN`h2^T>@)1YeE(S_ahmS;f4}x`dI`9m$^SZv{g9p7X46|{^S;Fr_HX{Lgd?)#HH@s(n$xB3@``qHMu@#etpkqeUgNu90?(?PZa(PK_S5x)36iS!|hM!l~HXgIz*h+mj4wUxrJdyzn%d$mvB2PD{^=YPlah;=Nb{X1sb}}l@r`zR?bdE4EcQ<zjr;EQ+4-hAT==G1WhRLCL&;58EHzqI3-k9&)s%3rH{gzFz7Hlvrp+@Pi*eKsY|K%nJ|gaQt=~rBH=WyO}AA3bJ1T3x2A1(yREihKpl|t@m!7;h2Qnj4{M!o&**!D50Rxlfxf6_?|M04>kYs5ss>z?M$io9pG*=yG%-G0oD3*d`(!FvuCTgVL1+kCIh?|PA2{`qAa0{lLO*8us)i}CO(q545_Xt4;NNVgeWG_Meq#J~fk|r(4tvk+Y;9j#jM_8D9%W@godG(*B&$vsKBKe}uH`{UU(jS|i1rfV49v9@d>#5;<Msnqm)boEW8(PWMCDIdSJBc|;6RLo_1}9hV{0wY#A>?39G1S<iB12d)32=Y=H%1gV^2S`EuXKax%2BI2?@@|$FU^F@QPJLwuuZMGyYmpDH{bzTD{?TAqQ?#&6<@D>y24>Wiy?tz}P**j0$=o;|$Z@nqGO37x%u1&|D;tMqS8^V+i6W#if0$%VTHb(8|<3s6qs&gW4gH%y#jT>P9MeU#2l!ku)4y(~uSIM}LkGD?^U#$Yd=}T*L{MW*@+!D-z@>7Jy*e(3gB%{f6%=>HwN|@X?71$U@G*DS&cFfXsq)wB9wRNpNtYB|74n2hpVgXv?*+6t8)bqbx~ZBGv$KAAkH-tdj&^-VDw&)$j-H`zWE9IYDVOi1X@nMQn-8(3iqhaVR;p!0kQ7k)BXeT#v=+i+$Vn#Olxbt%0fM85Iqd+_v;lIm|J}qhOF-C!-Q%2iIrdn%V-oJ1q!M#kuQMm*;yDS9#lIC0fHaf3H5?##1_;7r$fU*{)|U4>e7e%xA`Ud_z7<7VjdA)koC?2uinEYPx;6zM<_AQ%GA|z%qpGM{^|A)1!r(8TS`~6*(+PO8u^oap${t3ShhN9TMkm*OnTcrOU)ZR0TRth)*;=CqTwh6_weJYpm!$X|F8`M=B-54&p2bbfn;}EqR%eVL*hjH(G;09TjZ!nBYEEmZYE@AD%nTXh^go8e)UnPYYm}|6Z~R(^J@hXkUN85baGN?ac;_wWV}UCQkprSAjsZ^v-S$-xqsq5_5&7?}<`hFK*bqC2l=1JU10TIY%A2vk<u8o%+CmMq1Mg{Yrx`jn21D(7=H1fLmZ>2;&5nKSKlla&GyHASHT=PnlDrtrxYTxxSwe6bqDJdDVaJ&0SbnnIC8zusEUrN&F4|S&Ss<Cixgj*Z~ztg|dPOJ)b6ucxzl?16X3%&{o7T)H=C^F5px4kVbHD=x_aE`U(Qj+|OgVBXz=QuIz^ju30-qnw2ISvbMJ9x<K3?uxmUCr1l6cLUU8n_3DxqWEjy-A;av^)g;Y+`-hHu&ehV$Iay)hKkAEkPYfgCe4LfGY(EV}!E$H!A`}h}W;k>Go&0CsRG8sU7JO0O<cc8!OtByQUUaS5`|~n8oc)=IGvq8gtyIQj9_c%cK22DJfqYNjVkbIKEiLddcmT;8H)!RdkU*j_nVdrvb<qz0*s-}l#t+BV+hl%|o-E$gX&wfhHF+lJ)pOCAkoxfpR9~J+%6JD=<bXb#=O-d7JciC|^I%p#ZZonx@4rcD1Uj3s{vdkln>EqrwOJ6zF0U0=C7WweggCVv3&Uj!fj8-qSpvCyWLd5(7+AAg1~J5?jaR;ukqD^K&2xtN%(c7Ulrx+kCj4M5r3>%yFfQZhS#Ik&ERwCroNuHdxlvP6_RA4G5mzlG(&V^)P+YINtbiNXffzE7#RZqx?#S|+m7wNP$Ve2)_eJuiLZf<}+z=06A;SgP3u^O8o5)}?kP$L$z#?_4xR>RaIR&-0x@A&hl@OTD;DiI&)IeSJ;<_nhQlGTN8N#N2IUP8bhooxSxik%rgk5v!IU=`LVQxTTYy{^N5bi-*;YH7FCCfoJew`qaZ`}Ti)*A^KV5GS>H6xpt-83&+k06hrjF-&Z9PwNfr-PecKVkM45uaPGwhv6KAEbZ~JeX1+gFGL^YMt&mvWq#QyU-+=3=M`p41<gd9i%peF9y^m_n|m#C+UUAWE9hd-i^{cN(O0@rHC+KENiBd=nOETn~@2M33RZat&v0sCm1qc9-tQ0RS*0abxfCSr#V+*!{OX0Hi}wo(FtZic8v5d5gcCZNcW^dAqdY>7W-Mzh6uY{l`GlGz*k#}GE2CE{V)v8iOuEOOZjSaci*@A+I`Hk4&_jcNrRx-IEJ*5riNx@4a?Xm<VoN{3iRXfgFg-QcE{1+BJ6T1DZwoX-z-{<pRePLPJVL;DNWZJrSd`QZ6N*Fhu`w#GhmzQ+2D|QXQ)OzH8vwVHJj7IOaX+nO1#7%j|6g^N`jW>6%>;>ZXzm)rHo*zKZFrw2LL`bWo=UAsT}~2-Jr;@$Z;&zki+=i4ueWL=|6!MfS6Qg!tIB1ltw!p)gYTAeI{(^;-pM|a}K4u)abMX^%K~$g{AgN-p1^^<jJpXH&3^qAJOGrG9OxA67_~}LR5LoByFtwP)X@z5{6vD=aD;0Kfy6A1#2q>eCz}eSS{24wLaqpeGfIp&?zQl(VC+u%UxN;+B_Duj`7Bm<h}={bAj4H3kUR?hqvu=bta-icL-J|^Nz@Gmk8Jf`(REUwww6QmK1#Lp<Now{|i0ey1>fY?E@}n7!UCNCo>nlsjBQJzi0n5jJxPs9>JJrA{E%Pb&E6=%T$CHmIVZ!un$Q8&THW}v&{ViWetv1xcvmv=Vqd4!0U#r>^dze98spjIVN>!*~JLyPE^>(i7!HXlT)?!&6TlzbJ^fQtnRIv=C>vfEDnB1PMJ{wPuj2v&J7Q1Jxa5lgoAt8EbU`uws4=cOOcBu3IQ?vF;QXR%77<ypp%0g?asrs{imP}lbRKxHv`E+nlb>G?hN%{Kq|te$!G5klOqZ?Pj-fj5Qr>=2zIiV%M&&u8n%Heuj*hE#p$4ZX8hZAfj_b(KasC$8CKS)bDeDCAUV$&OQN?dX-SlCbKYw>=pptP<Jaywj$X7K2nMCeq=OB7FBk0vUFPn$S+SJO7=I$)$R){%`Hdw?430T8=gggXBnB;dgn*gw(Kl#hyJ&BUCV2W%`R0)Udk_kvCL6{xXDy;;{`!X@AYTgK6|}Ln0^)ZoAxIIbDiye^P*X<jLN8^}%RVMfof+ez60qgJr0@%(VcK)+%LBGna<wTG@S<cA231FrW|5`a@lv<U|0J3h7Ig=(!z`N9<;n->g-QW^{fS)ME9Cy4j<Hk31PC)mIsELvM{hjQ60~^+fS3Y=`=#DVaS_?vAp7<QGJA&^gWl*RqLI48*WY&&0p-))E|vVA!7gz5$!c5PwnT*nx$3bE(JV+>y1e3G8eck(DVgct39TNeSj@#ZclK4S9q*P)a<Y=LC;-iIP#!X&{u9~z<W<t_$NVawB?Nxdgcxr<0{nh1-~lF#C`GO=nTDw-fE?uL7$xB14K8l|33*<K0NfmXAos0~zF0DcW*o-#p6o)pk1`rOh|S*3EuMFN)>GoGPGkv=-ON#91j(&-3L003%#9Kmrr69$X%)+Yc4Ur?2_)!8a0tpgD>B!m!uYTHhGw>LX_KbeoH=ZLMNYa$S;;SNL0fi#$lz<Zv<3+nZ++ZLIZuZ8+GszBWsp8_?$lv-se!a}CLm6@)ckTy>jyrmXeuR-R!a9ek`sqKj3-RgD0)JU#mif^<#*`xz5eVtUmw-^d2Il4RA4UqMXL1{AJ78r_-!nn=PU)FGi-3FBI36*tGZV)WDjN4(%+0R`*tWdI`sa}&ovn#(;K^l=MX7Q-5PU+c;<5*cgD&x_*ZIiWsObaWP&&4obA1$K6svquj6ph>GjVgyN_DC)=QO1R%|{1&aNmGZ`nQX_dWY)#mBHKFfhHnD6PqX$>G-xj9h&)=chh{u4SY0$#4S`*;E5AV%b%YA&zUna)QUpHsj3)=MvvKS-{&E`xozysanWE<M?tBIUh&&zD=%nWp$LJJtAo%1S9KB2@Q=wT0|2Qroth`ekO#FaNe?WsXj^iubYHU$h|`8>xxf`ReZvQbU^mdaiS=f#AJCF+gDm>Ggl#VZ`mBuopbW-hQBE1<>*j1P}%#%Mb2Nl&52w<ee_{_mqUjQUH4x_s?-B-8rwwfA`|+BXy&le8~GN#6BNJPdh7sjlSqMCQqUd?a+U;LFyx3D5b7Y`GXyY1P)vGpWoJ@W2WcoLC5|i5VtBBdkZLQvI$1oWGZ5nD6iVDA0sc(0L}r5@p*2C@`zCVyJt{3+Mqh0uIy7H?!{AiJM>cGO!WC-u<F$02nJxo_8?=&(1Y8r}N!Jiij!`9Gn%vWU4)#-My4h?O-HA2-C90C3F>a2t{zi!X@wZ`*RS$q^!F$feXXlTovvF=R8i6({b{`R)XI<;mqAH<?UrwW-WBDy(u8mN4(l_AjntF8+CQ)ivBZhM!C)y#5Q1M~O##+Zf@7lxt{IwnVJXn){+KIB|mnMGc;VVLsyfl<or3IcNnNL+b77V%T`1l^+#Z&trjp$=NEo$k#a8I!0^Xp2R3abSE7o?b}1=>Ilptc!_*r|<mZHBV`CHFqf%p^U{Rxb(0S97XgA|nc5kycxK+qUM@3T)mAGfBG-4y<f?R*-jv<F&)J#50Y(yG`exneczS$rU6}xk%*<xaq6Pz+;pj5R7LVu#Of5lL6t3CV%Mv0KH6*zWj@x-cfBHNWLieCo<4_i8nx+Fa8>FQZ3&3?|&s?>MX7<VlJ-&-Z9j-1%6t&#V9DIhf8+pAjr64XSLbTbjr4UfHrHR46DHaAq8b2MYA4T#~GUIa<Qgeg|~tni?Opy0T0akjBFne6s($SPxX_~nr?nNZ>W$QKnJ2}72Z26D#*=#z4a-U(+z=u8xx)r3tls9w>G(zj&l(5B9pdY$!TI|4wsH)7haE3|HyGPBEdYg%k7mI9bHb!K463_0&1L$8#EAUhVuXb0000+Xrup#`7uWBLA8K?c2!FkR>5lC{sS(TTE)v15}E81rtFrHrmCs~L4mmerU9)13hK>DMcc^zo|z2vq6oB}@R+S^U~J8%DIaFg#A}IZGEy4d*(a&$6;;XjFq#?8hTYdkeZvKW5YGGTQ%xq4r-4Z6`eTk_t--IZsZ5$7c4Nswq)BqtO{B(~7W3}V=dfEJ#O?m8Pvro_coKs|kbKRA2NuILOfbwsLkZ>64D7G51HDauc2`FU0Jv+i>3-N+OUn8j)||dN|IwBV3+sS&*S#I#PE?0rvH%vy1yq6K1mFU=Z46MO0FJ}>b>6N*FYv&iI_!Qh(eq`cqA1TVB)?S}3;|A9%!9;%!CB1bRz8yBj53JQa9qO*q4PWgBUreyXM)Sk+|V6HJ9!xm5)Jl3?#(uCzGTG$-++7t5fy-a-mrvXRhRo%MdhwzQIte8pqgaroGKp8k9LTPs^NQ6RSM!eokHnmf?Xsgkp?H+1XfF0;<`1^$|jjvAala_5!#YlNp7v0avoe7T}lg45Dn3=sv3$lsuj#ko`|<V!1!d+3x|6XOcF34Sa4`gY=+idVXYn=ztHD=8m3Icffi>wPAw1%1oAJ3hlzwS%nl!O5PEKLU0ZZx;UpKD1k!Q)(7${RTF%BL<*N@rh0nX|{<rU&^PCX95eTreLJk8XD^RaJO8WfW!>r4&HVh+t8g{IyZmClk;e>utf6y;_L3wn2#~S(?wa@hGn0Yqz$Bj8@6^-kPK^rh>Vl8%9H`4k?S2U+NbjdfRgq-)*{UA%WkuOp!`(u50+J{|@j<x53<k-IH(3xZ0#=+w0ororAvsm0kpR;#}BfFNdcO}P3Z?rzqnT+j$Fw@x}*U|AGW-8{fm?@Y=Tw^Vs$vFK**ROPlX)p~JzyfK=?wyhnMeQAm7=$!9K@$yz5+PLW4+O^GL3-LCSrIRI&^$Xvp)~i~LJYy_%^UM<ARx5<M6i4iH-+Sr9!pYVO{*m9+DX+yijbHaYc#fqZWasI5%*^=Ab6p?#T0c<(_O4-nkLs3gJRIv@I|63#-lmVuG1v>;zh6^-_ObaCJt7R;>#RE-n~^rLq(dSvbdQY&Ve<wp`n5IPFVBA`CZdAO{>!V{xBGD4WN%cX+linPP}|1&^O=)5hGd`ds{?fNF?#~l<d5Y;7RMla4cW4;n#JMxDXv(2nZb*qq|L^?}5-k6v5h*#bUZ5lKxN@`*W@k(+9D&zD@^g%x<>`Z+{W{>nO4@YU!<fE=j*sEgehU3Y_B($C}Xlo3${yLdsVlo$Gf82p1Rm4Frdyf-neG)zGMJXfDer8~Ba+Gffc-ZdwCT_VHrC^>PZX7bo;ZLD3GQMI)?`&G{Nq0E88;!fp2l5qo$mcqxv!@og4op)?YS*d`MBHZ=~`#<APFfuk??Lu%=9B}-o(9Wn4ZDCzj#pGz*}5uk>GBRDib5gs1t8WY5Ac*E<GhLYF1BGH$Jij$C}%fc}bMU`vHQ6{nb&r0+mc2q(N6q6z*p7?<^{)a7=hlj-DPCPCT=J9x}XHP>eQ#U(Q)5Po)NU%e9Jh`KHZ7yu<ix3P?4HxEsXY1;k!i9@))AYO}6Xi0vnv!^hf;F-_Zu}-z=nBv0xYb>izLj2FRStG32m@r&>lbu(vGU$t&fpR4Oo!eOJT8w1v!F~!Xx6anPjr?zp7FV61y)1qcWPMt%`iuo%esXAJhY%)l_B)_IFvo^?>#pPvQGIfojUwa`Blz#=YLXZUs?&NTL|mdht;7RB5M72I_H}*Qs~S&sZ$8+d?}@4sibWk>&zIb!zg1%mlW2Q@VnYs<-fGF`a|h>h0e={V`sbLjz1fnXs18=AEC=yt8K3}LW!2M+8U!rI_ukriNt*?Bc&gGdIu5f;TuXgIN<W}sg=>=i_>}gyf0Q>$AvHo7C7<eJJHIIPIQ<`>!dQqhtYbyltXlHUuR*hxRq+cI)OWZJK;&V!Wa%q<W7_5Qo&%Ng0g2pXu^_a3pd`0<~_cU3Z=3vKw2UDoZ&EO*p-5Xfd<~`&5_8&k;P$Q7&y9nRVo%sRW){0f~nogWZ`ycomN6;%r^aoeecAx3t5pF^L(IZt&h-R@72_*s+t;8Z=ILUE@R_u+_~!&Rd1KFubIyq`JVsnH_jVa9rL{KX&l$w)#;lIa-<`!nU3%M>~izeT1s8J#tmEyX{f7zA&`SA2#&JQalXMAl+>ZACps<eg13SPFf815czmMy*jik<K(H<Y8+7#GvYtXfKtvS&nFpwJnAxq80D^!3qc8v<AdraU@qj!ckpv}9KXjpo63WlSNCd`!U<wHln9+zb3KS6-ff4`-5da3W18Hqd+0n58hK|8#>frAUyF_Ox46U~y);>WqL^mF0shUVGq2K&g*8ZisfI<_-9Iu=|h{2J0WlAK5w}*14FP3j%uX%ykD!iqh*90LEObnx*D1ksO_k#6$PJRPf;dInu#vac9qD<k1{2M}ZsV_Vqy!Uv^4d?$|Ci0vN`G1judgFL55jHKQrXlG~m2MY)EAWNTV_3k>Q9AMwwN<#ZrvK&P{bcPmwC7NJFMD$5`G-MMJ5*JT1~DTBF{ZB%V=^9VMR)06>!L+XrHLzRHkXiqHK}n(#PuZ4ihHr*1;5W$l%HU($*DZ-Gwjv9U31WOrs&;&?e^+(vh@51HVp6nPOAma#Cxd2Pgc6k>KsbKp>igMr}0pW_|2#y%^e4H9Ns2iDD<Gyzv`Kcdd@h=vdG^{dc;#IvA{x}Qa0L-_3Os;nvGdSSjReNkPmjE&wvdT2qKPl;76a~z|<B3+7Fl%7!y5K5zDR2m&iFQArp_}ZCaWp<mXjR((3zBc}q=t*Mn}D3>b=DszBa!E<Mi$jZ*T&@0DIC%B^4_#~%~XpEX*+vPhLIfszp(40X}&JqG>${!ulaQUY&IrlLpswhi(mGYDQ9e+lW2ghvcRjr1I%VM0Mx`bHDeDj2YfWS2k+X4g}aF#1gms&0gEh}EL1e*tp@hXAkrDR$;QsRhbF6CZ8mOq`=DANs{^0qaM;F=}?=*W%!Bh02|+SP9(hF~K)NnXW;c9o%^@gZE4QA)F~^2&f8DZAQ{z@9bz6>3iYKfl3n;^YBWYK}0fX>1ka%WJ>e!S$*qnPgiAj*>m@MrV@*JA)eMHBWeXzhiItg)691Op{5tYbWn~g0sp4cZ(mjvFggkM%cgtCnA|=>h4>W{pTIAFsYHc^!Kq>4qM$sL#ih-?N5tKqD+Th$-OJmq{0h1#Ne|HpLdko?%76J*L2uZKo*jTLXseQbTTJTkVp`=KeGR~huCu=iMYLiuuV!P4qRNyGyKzzai6$4+NUUJ;0f%H$mO~8`w@REmP05;E#m%_@*=Hv9xJQhY9Mm$xH6W?Z>52UoC6nTPH2FroVXO|&`3&BhPpYWzp=|Sj8OwjlKJFI^rSCc<wzjcFiLRMOCVmk_X}kjezz1zVp3{AAAS4G#P-nH+xk8e{e*%PsqK*ipOHU;vn!FQkWyYMMiS!a1nzuH8gq*Yu9uE_jtF9B$*oO5sX%t<;I=|Gg3}6^L6_T6GGt&#fGyagOTp;GstFIMdOO1}f0jsK8vst*;FqoglMUoYt`fXc2He|<pE${ABT4F1Yhz)r@aAbWlaCj!6BS@M@f3lU+nsq~i%NwRh-zPHee%%t{?N2%2#vkAk212F2#792cFYaI|lMNdOaB~SDzCy0e5$gTF%bMak<>-c`c||q=JY<z^O=@`HEc`HDm?2GyDs(>!ub?{#?A~joJBOIstMbeBSbyGDnb%C1K>VmF2)CsYz2IXpeH175x)+i_XnfMQFvwWC5{o!uAj!@86l-xgkOMoJpAfZ9=O%~3TZGzZ!q8+f=dQ!}4%m1`KGeUb16H#<^Ej!F!J$J$`Ww1@&qa!#+^cjv8J3wd<}6H7;w+GdVqx)J?4v4%@Lv(kp7xM*1VNlZngMVO^_&yah&dI~IrGHvv<MeS^1sC1x_HD1#cRf)qR3{4_eP5OSPmw&09#s8vDMb;sHrwZ<8xp_w5d<>qSPE>>pEL;5WWMPW_Ujcbl_RGRUad_q1S05DfZ@U#E82NK#>zRW-PQ*y23km=N*_kW?ZURbP1&(C!2-t(C#cyir>NGo6uY-(X*?B4@{WBYQCyZu&+{oR*D=kOlVXZQa4Wob>+@Au8?S;b!6*c;~7En3hxYB)ls0GU=em=e^1O6bAa@ovnd2AbL&oSvRC;CCwek%^&D|qK>OW(#IsKJu$Xk68`RX18Uv41hdz-i>j@MLTxfRW$iKtKx!PX+IFbW9n?QSZYyhJb^VGiF#;k-E0Fr1!9V%^`ENYpuz=NrkD3ym)D+7erBJvO=8c7U|WKnb?s-{_4Y`17V!73eUS{I8rns*^~r4nHqjGApVyyJ+JKsec*1sh2Nf1gP@reZHBm6B~KbWhIi4#=@{sW=!!mCrD9d@9lLd#w_1fii{UDRcT#%Isx!>JZ;$zKY&?$M->fF%OwgP|Do^3~ysZluNtEqq!8dM@?USIt29acTps)<a3U`;uiYIAH;~NcyB=q!>o9oy`EI1NEYy+p|3l{0b-$$d~t(ZU|!A~PW}1(a5@?@Y9)&7pif#k8>jP#(%D!s*<uMyOZKP8>jxc3`qx`rY^j`qm2USSJ%_YGVjkc}Y`1}7h1t<@Gb*1OMvbFvH(<{tnhU&nBix66t!`M~?OZo{+D^5X#G!$6rAl8JES-_xY7d(<cyy2YmVL9mT>J<wq4McsuNgsbfoUTxD%ilD5^&@l&%<pj^_CF;>@P6^CRNw3p!x18pGWRMeLejr%wa2!W^ooZ#{UU0YCKo^$o{Z&$u}#N&g=ZmtzfRrlyZ;3e=;Y_D2AAL&G(J`mS})W^n!Tjx6R5~B=-{npf(U&4g@H;)eftPCSwFC>}xp<XglEss2{I#zeZ#AbE6mI3qhflLj<GMPt9XeLs(6yc~f|VZ<J842{zU|#{~>Kh>v(<mK3-k<Z}vM2&kkKJ?xIfUH{NNrmbds48YT6aD>1p+SuZkslWFA;|js(IWnLiGa7fL_qiSIshlAz%)~53`7IPv2e>;$@zn*m)C)<oe9?TLBXm$#Ym+XT>_0{wk<rQ{r)A_^Aya+(w4hQ{9r<w)e7Sk8yw3{Qih>r5g{hzg9I{LK3VV>k!p_skk?hwXbcEIDAfby&n$qF_XThc<dJHHtznTHG>nz+DjE44C(m*7S&P>!Z5SaVKHACk!5b$~if`NiZ4Hpbl|EV+TD257htD*$Gbh;Lk$tUp(exF`<e>G@ESJ-w~tSmm`8e4Xfm*Tc;c}TD*6sC+lndu0Tz_2#;m%djJU8Rif#LQ%dFodLII9^UW3dLO}u<DNE+914^U%Dh>znDKT0R`q2M<LT>4AE`F+ZyLcu!7VYaJ6lv;T`78a#6SO#ANy?w*xVbl-MuI$+;tQ<1?`2C?}MD^g|sJW5%Y`^8PUe$fMx=W|IXynC~IVw+St}oTtRC26l(8dF&n@Tin#GLe_k`x_dz)C<Yt_riIoogjqyy`!}DSj-9~y<m?o}g@>a25$<MrZ5Zplepp+H79356oTU+>qeI2qa$Q^C$7D<ibq@m2Ajt<r^))+Xq{ZsdQ?4YzB~Z^LgG7Ds0uTRMH_|=H=$r|oI=O&J+HD}Q*Jv~5C}{!Ayk^691>dBol}6Nimv(yN-Q~y&xaUNB(VMyA!dQAevBuCp8oW`alv2_vFOG{JSSWz941CEO$rKGJlt$vLi#l=Z(mnCkq!>Mrc$R?I-u(J3XCF)62BKDM6Gq$*_WG+AZaOI;D%|Lm_nvNp?%?u@i-2G^pR>!4ixt1To@eb~2~9;chWoDkZe@A<*jisYcO)%E3w!2KK3yDy>sl~bu|5)jrC3qXQamI;=zK%FL%E1tV{R|-S0t@gyR-QQgK&rWQL|v;;blVweztgX1SdX9h#K8T^voVMyN}%kyLS)viC}vstb}(PpSu`}kn^UY6}hK_@{W2lIJvgEB>fYp?W{_v^6B+;7hQD6Xe0>;oyr7+@<qK93L^X9i!S5bmciQ8!8!xAj-##wbpc7)QoxI^NY%kQ)N!)upgI7}1-JwkPAEBGI9&`ZI#ftacKRzvX#oGN0!gnoaMR!67J#}0pB3_08}zp79>}4I#cq)CV1QQFP2nAj!Xmw_*UMo(Hbd1j%*Ik>z=|zKsc%WIbDam2V9(~=pE1&76faiQIgmn|VWKi3chiYc(^yEX7lHZ)tu<mSYN!!PG@s&vCSqlI1Wo<$4j2J_aenC<NK~$~lS=x2wa$_38X>;?L6Xd&^*AZ5$aoAN@53p_z-W|2_3%nNEJ;LR%F`6qFl}!*ebH&N=eWBh9<Ln2F+Gl}fT@u+bA_Z~oHGZBw6K7u1X<P6L5r`>8F63;a=C^-XfaFY0H)j;qy_EK90LoV?eaNYS{KD=d&JN*`jTDm4Ef*C>MxAXO^W|}Hjq(OlA9=dH4)?`lm!X;cVQ6qTP9><APzKS11baF1D7wF&@P`5=pzd}MMf%u$@Z|z@$+Bg1Mbri*gJCw#`LXa3J)OM$EC)evDhN5{Fck}`YGx*VoNMh-WL{!c)cU*K_SthlM3ou_dt4yAITy7C+Cy4=>#Y<<bncZ31gTCNv&cXCtDp9Yf`h}*|)xM>D7U?qnSb;r*pd)QCY}TeD_0|w9OIKrIuu6pKlo+%-J`aK9ev{_QmGjv$MV+Rct1mOa17^SoNwr8EZeat3HS;m)TJ)*ew2v3^teA9AV)e(Q$XZX0>_}(E^BR`~|wE<-qwYMnG@a3UhWFL@^BjOQ2e*04k#H(+hGD)=fj-tRZDmK&>yRX`JMY_g$Z`ZSvI@q%FpH8_kQ%!bSoG_Ly=^0iJ1$OTq~(6ml>jq@z@AjmtjK#Ey1m!-^!IOVk8HX7Q?wfUhr)L|BpQcyD?T9xrW9mh!Su34nn>i2g&lrpmpxQ|<XB47_M8*!*GB`8R+0{TCgUZ{mfBT#4ECNnVygVvg|f-jC^w5I}G`P0c2Pllx@~jC~O#L|;&q7UzdW4MhY5P{MWZLIC}7W?_T^`4AdnlY|s~iLjSI!lVqj*!rMib+As_8R?O|Y5{(s<t&{Q(2232ngonjz9KDdFm8l~8@>@dv8cpafwR@-clU2v-hyEzkpr9t@0>snv1cp6SJ#d(9nOAg=%5{Rd&a3op4?S6s&^Ycn^#j$a$?S2U;-R<nY;18GhvO)bi5q>sw--Yh-}(@T`!ycYO>Tt%^m=;@m;T&9B#+@{j6oAVzqiAKe3%)!r`}(IHO!vlm?8i^c2h&Fj0ZH#t8<5<J`gXiUk<%YIs^ndoe+h298;h&6Mj6T=DY|A89dP5X_XEND<(W?j%vR&S?!Bq8g>F&^<R|kc|C6(UlbdZKm>&MLE3fIGfu?MZoPYYaH-FOLmH~8bmk=3#fb#;**yKmXYMIjErOo)kIeKYMeSNVO*>_+^aO(ux*e>L|yV}KHESx$#u{&RnT=3qZX<N<K!AutQ%-1K{8=Pg274c|Ct<`QsL7T1%BOFo|qX7{Y4<Oi;~LanrZ_IU{hzzI2#|F(#yEm6w(1h4h=jTG)`%~vh@QhdtP}9_=amFfyIi#OYjud$KEUx;|2*J4K2)g7?jR@Q2!UB83{EutFxI5LuS)9b{1<d6YT7GYPq;`_3%o+0ck}cRPrkib%`1#L;mdt5G_(oli5ahC)zdOSF@6}r3O@!85EpYgr+Id5_jE<;`Z|s`0HYUplkOL%j0M0@*w|~_|wxl(@UnNSe?KXJ2wHbFaXwJ33YcS?ul*=ZuEue2G$5wP`JGi%%Jt%x*9VO@NVNKFz8+2>HmoLLoNDT)=cuDg0y44g~5)PwP*OD`#X5So)D-QHo!PLk4j^$VJc*k5)b;b{9^H)a@^DOATgs+SW*kLN0`axtZyP{B?MRD#Iph4=s}u4e_`U#+_4Bihh*V$B$>qa19uvFSb@b!uWCvorzS@U=Y$JGWbFB*A>uGnZVIe`vR$GbXRdR<e>-(N!GFPiGy>%)ex`i7k^E5%?~m8)rNeKIWxDj#1QUX9lt~S=>+ork|JyC?x`634SB^=zAEf*g!W(~Euk6GI%;i(3qi(RxHnc0P%OD#%$L+%VLq!u?q>yqpyou4!KxVxkF6arzw`cL5M2o)D&zauNrUcu^-fS-By_2}=Yn@?K;K+TZ(uu_AcCXnauiZO~$I<S+azsL3St$$w$38QHo5ANeC*Kh(*F^Nr8@ct&#;oO%d-BUJLG^O8BmOh1vY6mo-Bv-udd9NTf-5KrgLk}2AGI5tQG;j6?rr%MXhCNPDtf3iw4E`xqmsmGVX3U|d~F&k1Iw5!X_h<Q$r2A{R&#qj%3%l00e!`|YF3_cgpu~@qMEPmMb2?A^(bAO{t+IPC?wC~G3rp0ZftXTKHNS-6yK$TxhuXHRKG{yS;L^YztNT<!o+v(c(kX&>>P`6y907)`09(DjjI7Y!lX7mUP`F+|La@zub6eF580MQFdoSlts%YSdx0<NbD>O7M0ThR%UJR0`XcJfi{|<cOz2jGk1-^jUo>RDTYelD`Y#vR0B%%o)075Ln?fA@Uyl5TI7r3-`hh>>yI7{PM2XIV$0aZ{Z4`Au7!a)htw><Q7SBM#=iEjiT1=M^AQ7ckEKzV{lLqf7Kj%+i!*jT7z2z<ddf)4afNdZdJ-w^djdJ>*ZX!I@iaKw8ZA98xVIXu&t3xUfGX0X+%F%W6JBGIZ@u*h7+$2YxXm_tEH;<xn$Wu*53STJeIs+_bF|!^tf~{}eQ63rT&^{@s3ahbiYT~0|qBZpY1l1#`;jE9Gp(eqAgU7Pmn9CUrF7T*%hv}aZ*c6NIYvSDy<Eh?9gt;>1S2A}zAM{CDq5~oz@;A}Em&1_8J((+Nfa?RmG&WM$yUZN*b@3Y0nm)1Wi%Jl7a^g^7PNZ<u8YPB*7Ph@EdCguyn`$&L)D&BYQOF}m(X`5b&Ya`K4bIF1;6?(0W7wo}dj6!x4sh*R=C$H<$ct}Wg3GAdv`&N~9)OQxGUpQzu0+uBHJV}9_L)%)=1@g1SY(1*b3=9|7NY|d-*~p-33H<nQn$Ddh^@1gB?{8TBFBkk_QCP3N^+(v_eD}-_&kLmwSlLj!JidF*#2faPQ_Bdu_FV_^N66E`H`FBJt#vF1~OuK0$#DmF2=UF4fv})!Z(+7k3xzuJuwc!bg&}ON^j-IR0Z>8kYa2SpB&yM|NlOwCZfnIOzkF$XUWN3FC8p@#6{CT0oP6aK#+-v6kLd=<5WI{jjlRGV6S)Zs}&_JiVadILmjK2@i>>U+nX#<2yKOM;v}){T2q>@=Pm)(c@v04ZHZ>yUhH0iE4q+QPjR8oPJ`u|{)=i8$GH=^F58nl^>M!dM}UP(K{Z1t0!-l+Z5V@GC|iEEQi)aRp}U!fxW+)DgPG3^kO-#=B;9nIK#nSr5Eofpp$I6Dcea^w6BS(uKO%DfD2m+YtAvo=JkQObsQPr84K*Yds<8F?l<_~f#cVRl4VuhhkftGqMYx0Fkb8KW0Qnj%N-&{lPu}cCo#w%Gr@Gu*Jd&iZt&wiAEZyIo#wS;)wM12((3Nb%a>$CE+z5~+&H`G^vTVJ<%8GX%_u2FEB)NzHE!X0}h_UMu*jkT}rI5gI`ID-mK9yQ`$n9KW)nKM2*3;N|B~-uz=UV8=XxdH=BTbrD$PC0@avn-i|HXvDM)B(bHDw}$596V;P;R=K+9MK`FOG`pl(6mofi~anz`NFn0JLa>?|Un0_q5#MZp{F(Z35IAh+HY<5x~ls3=#Zha&m-UQG%!Y9r2`?JXAvW<<>!*+y#i9Fnfr&GvZZ=`(nAsLKV;#zlL^MQ2T=lQ^8U((Yp+oC<r*yih{nNn#^sS?@R`7CI9IwLJlyj7suD{l-aW2kw?*vpGHu*p2~G_-|iPBu7&GO4r&-~$hNZ_AY<B}q%^B%LSu4h?dlK(7=GUQK7K@8c&thuS~_o@2eNed@5g|+(+7!<NVa8fSZzna6TmcnZ)ax=k3|!r?nM$ExMv9?daF2oAzK<7QJ&q?PZ-i?sB43?(;QlTWx#6uV%|^&VO%%}B3BS+Oc{%KjKp{Za|VLnU~cM;HO!(V|IRgZZ3=8iBQ0_23q*1n;ImYliJQ!j`?UjFR|VoodBG!v&X%G?weYi>ho0}<4ogMB3P0bdpA+%VNSmCBsuXl||BftMcCZEj8O^;}@+r`OuFc8+JaCoDjvM?d-e5hvB*2TXw}S$d9USm>n^JU4Q|$>Woe|Lk-$4i#8o|C|ZoFbe#irlMs{dG<9iHCq$Z%L>b({bMQ)v}s1V8qJXSS#_S_AI+ry(O7IyyCbp>u3a(myywKk#78@*s8@Tk^=o>xgcP2r3a>XtM+aldENllS3C00w2uyrS~f5NI18I6bkFYn#pMNH&*<1n2%4%k8`Vv07_aM6=iqnwJ)M<vQ&>c1hPv;rmokt34>F`r#s-Qdl~MYOJ_wS^WYiZn?PWlGL5ldsecSPp8e;gq7RPbBSUi}f3|Eaq^fOWtQ{%zv`1w6;q*pghWjQSD>qo@I=BmJv1M&<wEUH+1`!iB7<%;sM~wLZp@aHg>9OE~25?-#?I56YXy4tI>v<6(@WP~9vVepL(xhfS;rj^I0?3gL99plYG^W}OrPU_-mUu~$7!%tE_>tQOTb{2#n9Q3zA&!b#;i#l(r0?_yCeJx?^$G=}d@e0yL(mAUG-PVEgivFtDyoDBd{pZ0N2Ybqtq9Y;vag<@hUJWDyz=TQv42!>Qp1^1*`e2y24mh);yC%CYgre_`A<OT*#+YT1?|nMoE-d@cm{Dy7WS4!n%vjo8V332_)I0p^os`&!=O$(T53C#4@^)YWK|!lOX_axCcj-d-FM(8pBuM)(h%=E(`!j{Ln&Pu`lmct2GftnhrKDUYrToW@0Tg6kv_VSz2BfNaBUZ0qfY}A)DyoeaWFh1#DG61Fo|`iAXYv<5}H>K97N*Y_!|%e|1L6Ky_^@tEWSoMoXAurz9_;YI4_TG8_H!hw7bH<5q&W1n~K6kk;69M-aN(tapi$mzLcO7U-X%YWCI%J2(v(dGICe3VI7Z1U<(G&@vetEz>nWEa7<L0I$m#O08`$X!#7$!J8#VYY*Q2Ywb4Ce>r{JiXC&8<m1yGcJ<iWQwkNtTxmq25tS}?mA`<8+Z|3x0>JiUxyrZImCvzV5tYPP0enVY;N)shY7*Ix%f@?*MLRe1!>b!W_!Y3_MesQTby2vo4!N9PLhcgFDT<csJC<U6tcsgo9o0MlW+Ps`Jckv+Q@;VhI$3#vJo0^?gHZP(-Ifbb?G{%EFFKb3PZ(e@hBkoo)&#sAyohG}Z)UPn<quU?Hy9<C@Amg^bxz#aF{S77QJDU_mEq~G|zLzN!8WF@4(N)o$>j*_{2OxrDPH40f@hC%_i~_e2Jc$%Wjp%~J`|*L4ZTT}v(I43*49HpKuUVDq?dKnwr>FTB=YU66Ic1}{N_1(V%<j4AKM_(-*}wcqthy!U3(fbHR`aMQX00Vf%*?b~O<trth@&x&qV{6-2Jhr?3dnlXqF=mSarlJEZ%DX(p)&0%hA-x%w^Pl(wPI=&8d=;sllU3Fs%xZ3g|((L0ZO<{7k?>!)AX}6+lj|@PjB)WKg_|TGd%ip%#rP5&Gji?tO3p4^=9}Ps^|VtNtFrFLJ?c(KCmWTzG<hop(#ZdF=Lm0Xvj=X7%P!q$QCW-f$$Il^O}|7m!y&joHN*de=17iWZqH^+24VF$<)2U&>|f{>G&~<@11bDr3JlXz1FZQ+w1Y-A1<U*fqqj5TVfZF0gUHS2`LShJD01O4GIB4ewFG3a9NpJx$F$hOveYyh?=gLXvQ<TCCmI7Qc-l<Rh#bKNk13!f1G?FhRrKOW?1|g+hj*hRXW_UHA3h~nA*?|js{VkN3P|fpGqp@5DiIj)A?fE#mP(SD~qf@J*bYHAkw)ZN2DTf9TIavfR;LHq49i&0awn-Xu{BH<7p-&aOdg;$+aSS6PIJr+*_VYA!ZOZd)v`^8m%RjN?eN=f5H%H-qz*Z1k8Ob*jKv}Sisr~6KtH(@`+Uc1j!NB!>Ia@%FD}Kw58V(l^nA4%nY0BleYIlKwPAcyDiJJgq5%0WFxTQ1~nufj6i#$4!a{J!Q#*()ulozoaC{es=F2zxIxyU{!$9)f#eDPb^w3EA(&zZMz~%!PEu)G+eS)_zgSMhK^E!?F`E<#l|lN}>u3s*+p#k#BIQ1w0dIKxnVsY}7fi|ue?9O*+6@SwY64bd95JAvfQl{*huL2o`UjwoZHelzaLE{aQA#6>?CQjMRgZ1+ViDoQe#FTmzYErwm$NIcv<;?_|8Ia@ln4Wn)}>TZ7%wg*A99v>I+7a#BH7gdCo?p22)7qyW<yvODvdKz4=lY531O0}xs?4+04X3{35%h=n8UDp@jU`uV#%Ad#1S%gwr)vUz<Z?KY@Q}HI4@r5zt8t%^RX>8{v!}QbNW$YzQtF_vF#nXbZBhTFY^)6Fi=`UH8n$cxI93*uy7Ut?=|_3yID(a$$|!AHyL{=M~_>ds(zKV#+6BMEr(<yF$LHOuNplrOI1)G{G_IIrnLoJ>;Sxabr1hGIUk};CJD%pc$y9)>uslBvYtXi!B+{k86y=<P*E|0N;T;t)bpCl{^xt^%cKZO%Zb37c>|d(QK3gpM+m$LSLWsUUdU4=RQe`LI!un7bcAKJtBTJOP(Ee>k7C=sV-s;IK9zmMq~5l}25MuUXpMM;Xa><2WJ|BbArL`M+IGZ4RPyaYrU=yU;59>Fy{%@P0l?%vkDL69ApQeXTUB~qclQi79HQ>lm8XE<umTj2eF+BE&Y{4v9A0eQ!TsE3W@7bb0;AzwMPb^LYB0v$!U0JDw@H<<FGc&eZxoVP`7{u8>LUnI-t?a<E8qK+K0Bh;CiQuGsEEH@GfJ89PCy3Z^ZV$p(clNa6o5}Ho<OKw$*H*nWE5su`%<{)O2BwJBtn%mz|VN_nX;&~(|)-|&Oc_q1L^i0Mr6{x+n-ClK(P!lyuZ^e3s_>rSwM|fHD<6<u0ADCaX{G-c=JlS_8hLBBk%)XNSg)e{+?DfPl^*1f@q;NZx+iB&Yfo+Yw9${AvbO+1qXKF$ik6x@hBZGIUkBIRjrt5PQzU!7na4pg@@MzpGTOap}L-6r&Geh9W*Q%LO<7=5_i7E7ejov7bMm$X4Dc>P27;yYyL$SN5kdS_B1w_gu4!}%FRBIgzq;Pl`>>5;lQa*Nz~GAEh4)WB9Wj&&15%zDKJp+^*QuHjyHaf1L}6Z`8awE4$a9r)}(;Di{4_^K8+Yo4%uoFl$hcR2&PfPuqeHzWCjPcZMp~r{XsY#{dV7Jrqrb-D`YXq7mH^XOV-oY@W)p6cpVNIzIHk51!`ym!Mm-4oMUjF74A}Ov!Q~rJF1FX-Bv2yy~8>bg-k9S<lDPVOP3dWsY1MW5SZR7Ry3Cc|7JN7i#WNtxRACGKqovGY}v}`p|uXxH_v*b2#NuWH4frDRlG$+=KW8PtO_+REje(NOny>r$WRt@nVFZ7$xA<nfqVivwj$vZKRs&l+d!INlSQt**8DN^X`LWfQzi(Et#(a=9Cspj4*1mI%`gGy70@7vGwG%4%*;y>Z<@Sm0TkA-Pbn!GwH!^1EO8IK0!{aa^m*Uit01dd-S(Ep>-OtR4I{#n&wO3`>y_J>vEsww`KT2LIr|FhA7B3f`*oYkSg1=(H=NO{CQ>YLT>0`QjdQF(JRn~$soz@zNTSsm_Z=RUb$X7#Amr$AxX>dcE_sq<IZkSEJj-rUD5X?{k&C&Z%9IqmXY=T#0@hf%IZ$m|Q3YGhl{ljV(M8(tmrZq{s`fB|*WlAA#bgw8fe*b5-qZ9S5gB=<OF+wfj>o@oXG7#5q@3K}uAsMlwY(FzZD+QGS4`h0{GX#DU&z*jghm0P!KC4;7wt|0d6;t<=Vv7fN^kNJQwq3zOhG<qU@Dhzmw>z!Eo_$|y&`Z~^RF>~ql@CW(b3D&ts@i#9Em-I3k63Dl&ffT2)&%&!d4&43n2j7HT;}SxI^tcK|47`h#|sa8Fkt}wF|sK<W{a$(SJbPbAV_n{$>(Or>w5tQ95ckyYL_NR~+Ft`rBLy&lf6g&>_10nV9$I(lT6f4=`ff@W3!jC$w{6B~Pp{45wLEAF3vQG-6(-HSS6_u@Iz@o(kxQnTdu3>Nu&Cc)5vMQiId(n$_d2y!>tV4@Zm1Q6y{p7V4Joj1XzNe1iuVODZ|JoEc(5r`Mc|5FMY~$%e)>ey<)OEBB@rU0%9EZB<|P&r7qV2BsUXo(||HMAJL`Juw_tyaCudRY8{Lb^};Prx$1RC)zpQ8T-#%B_ZXu!Bukmn5Oa>Bl@Kx>5A5wXd$;&dKiFPs{vMiN4G~Ov(SyvPKsbVw?a@st-J&L{cy=lqV5nq+p+bkWJ*j*dT`u_P>;LD;83W6bVdcng`8s-wq<NL*hT^5$7~GdMf)S8drKjDiUm4yL4@da+qBfS@tc&-ej>x3k`_U62AIa!0jq<4p)l<If?w^IjvSc8Yl)s013(m2+4UyT&41>VpU^Xj&y?pg5+MuR-vR9iAARcyv=dp4H{4Q&hk7dM*7NL`L0mN|XrS1>!SuY%>E6b^(yI54s&QvbxK2;xkz{yz)}CC9^p06al%wOwp>wPthWyCc^Ef_MFVxq$1BMs~)o)UtoSE2|7(@_5mh=#Vu#6NDHAvl?uVIBSp#{BMFeKn<X?VDfcr}V3P&Q;gYio{N|DWH~B<Rk$#TU1@g^{0G)g)r=a|Mj{lnNxSHX`m@r-78dQ|G}^3Dl_wre6`__iq^hGJf7V3Tv3!T#__FG=qMp@)$UvN@@HLB5I0QO$Zk{^pU4r9-$~pkb7aRsuw2$w8Q($MIIw|kpx?TqJZHQK*gEZgP-{fl$YdKKs~Da5eh8C`_7KZTfcIM5|=>|)VRxIP3)CK@VD?)t5_|=hbHfr3E`1ezK8Tvkd9EWZqFE?nrjR!#{GLD;`5-zU%{&UOY0dhu+A0bfbD(|H&xmdk0FKpLr{2P70~%?$GsBtj*t3*x*SLG=vX>eX1i;qXvoJML%8Gh9Zb!5SyKnO*Xk&77m8gvt^oIZD^3okz+aPD1nIQLM}^2!fy9%M)1RcF0h^wqtF;ypM+6kG5CPN>z~n5d*V<sRrSsnGSRGqqoHM9EC$eYOk=sP<-NwMyOorCEJ1SZFFP;tVH;RV={|om^m`0enDh#lT#5?h%yOcw-p1Iujk^2D1;!_oc)`2Eq{hakS2J7U#1fn7ceNlZhy_D2TF%%rdx<&j<1+wwg@sj4tH2xjoPk0@DKK4y}8Oje;v7VN?fQSswQm5={tIlrHcP#8cwraN9`2RA@uMtshK+ZYvpv-?hg-sjgy;F;`u9UhfWelt2YsO&W8pRIKJFSB*8Z^$-KY!hklLkyxp(i)y^3j%fP^50yIH*RhE2D~^cWZv-JopBy?YJ%%IjK<>vgK9Zx8#ZWd;(6)V7e1+CX9(hPJ1-@6q+;R1R~;00dceca5K)nrja7(yql`Lnt5cW3}M@|XuK6pJI6@pluE{uElr8s%cGot`cC-Cv(A?N>vh2`b~9|JajD%b4p`~2hHH*iNo?-w+*%_?jv7gEm`L;Bl>gZZVi`%#qBD6JmOUVetnAG)#Sq^$O>eRWWYiu-Ksrq;H-{rM>4FZq9-azG*stnNK*K5;%Yf0jAK;S?{2Emihx~p>3~wGrHA%65j-%6};dZvjO)0z)TNFe!V9)}trShZ{DhGb4>N4OO3V>Nv?ULH?f9{y!r^3pI{249W*@U{;nCHE`Pvc!zy|(^;!Eak(@J3}ILoZxD(PqVQCszps(|4^a)+T6~y)L+B>=-Z=I%9&#DaTKh*}sVi9zej&P9|}()dUpxr3dxRFaxlj?B6%T5`40Zf7zUPlQb!X>1$+S>5|D{#2$Ls1{a+vhtgf<0T^owvB10;zK%1|)ElHYb1Weq1mL3KKhXsLz{?aPWJzfiBEdr}sP(GWnzj(5T7s{@iD)>O0?s`t$1BTRZ^ryJ+(rwEJh!H3zxe*d6X)hlh96EAdM{<eM~{4O+{_H_H$m+)w?YN&tZK0{XU9m}acFISaD4CLM{lX_y=h47$mS1cjXXB>#n((@O1X|``-FxE2pI8@b7SLy?&oPtXjH-y8v7b>sud+Pmlcae%d{1Yr$VFNe!^c&Rd-XlaFLXWI(wu3IDDZFRfDZ0EDJRn2cB($Wm@Ke5eypb|I+3K@wJUF!JqG<HV3BFU{OVKzUc1J+u1z6lvE%mV;{|s_{UDyX&T8`<ewHW|9!|~k>7#JyyHf0CxX|(Q`Qik0%`C2mqCECy|MK6wq#=YPE<l~a-(z(+4NnTe8;T{Vy7TF?2SUdt9-12-sKGrTv|1!%EqY+vT+pM3xwH8?3xaGe4RDTNjY!{Q~cvq#85Ivh2SW|F*<k{z$@5m{%b;0x3YftPnuNKjBcf+a5d~kNkEg*UI3K^;~>FX{q;l|<c5A2h*&PjMdrabkIv<AQH8F43zx7y83i3EP;wkQWY56lS^tKg12B2<8J_S(LQzSw8F4W#&Fq};KwKixIX+I6>rloQxPQo!uRmKgmXOS)CLfh+iUp$(Cm1>ZGDA_ESAieyQC1E(WC?`S)F`@p%;^#S;PtUG=Im5tjba7;mOk>GzFd=&;!G->KD0@m2_l#khivHoz8<wA8<z1F5^-CIn12Jx<>I5LvjlGN?U~-oczkGnDEbH_TJgp~8KG28k#zIUbxm^d)au9wuTksUI3%&iE%k+ImYXjnF0sr*=4Rbmg@Vx-zlsk+l|4jjhKY%YU1_2~IoF^xjI5aErb#PhKEYGLRYU3OU>LaUSNUEFoAt<SzH;C)Vgbj9c}UI{6g+j4u7M~S#*WWn!<x4AriJBjGHa?IiOTwm8E6E%#)G$116&^^1^o-r06CwX_acFh(?Dnr)n6qrZ4vw;4JW=@EPwzG+lbXUb2knARpOw72twMApc<RERu!0@=@KY9Y2%^?i<Znv^Bzi6Dq%3`j2T^F=T^7jN?cQ1X$YAUV@>*pGbfn)-`y*{I?b?SO}u)LY7wfH@;Ng(8hdfAUR)i-uKx9w;Zdo-Rl$uYBri*SfK4dAq?NG1YIw~AP)VqRafP8t{^m^3mK<ZZz|*`osAA9MUAL^|{55q?<&`n$;P#q9Rk45@s#w<NObXk%OSJ3|iGN(T_w|NafFCCJj5TDR_A!9Zv#`-ic(4}P!uqeUfl;g_`(Qk3Z`KLh>JW>17bP&wa)4AQAe3dprIeNc&Hg=zP#E8QV%aBDPZlTxU9#@UP*7iW7leQ6Fn=P|jS__K*a_IS{x@ZHVTG_2Q)D8t>oXxx`I0Pni_lp<KGR6}6~O-w8WJGTV(x;xT&o#uVjuc+z`JW;5p<|p^+dHM(CDqNs}@}>Cgy-II|j+_7ZvW)<Ovlbte{w$lCM0f6Nj256;Q6xHYS=<Z<$26camMoho^{|JYOndw6nhzj))0TW~EMiPc8Ni!+_IIf3yDY08d3+0Kk5LUtU%uXzu5m+7i;WU0Kmt@2Cu8FcafT7`rn$lq{(U&br^H$ZJ*>`^2XW_HRw11@Q<pL<)=&*hkZaW_wm&VmT(BeOxY@vGsJb5GrPqM6$L_I}{Ik?<*^KF`@!X%kzG=OneT#{ECD6Hxz4AQ!9L~u^^05ZwK}U5Tc!B#(z+PTjSZHd2#Mu^#AMR@eMpp**_5lxoR7$w25A$-}LybwT0}Rzg=KsB5clTLGh$pmrJ2U&?hbV9iTly=dE$+v&b|eP`steM<ZWk2V<{w(^T?+i*qf-75_MsX<?_L{l1kHJ9F7dVLbW0i=uZj4M5Ahx6w{_UAjvOu1NvK3VkO`e<Qz{$as_oyHz5MW(daqG7Ik7N{$__DcPE=6*4iDMZ|Gc>s4T(NdQXXl<wi~AAIb4T)~%Ph%okBwaP1pDbV1}eYtQ%99d74E0bME*DtZoGwW0~wSj2Q7<`qgfXoDgULi@rJPpz^Vr`4ctX9|x6CzOAtI$SS$@wm^1s)tK<@2mRMvrOC+<_R48<ry7l3qg1o}EEpyJ;DW;%MDWS1NiMYHa3TWf>^~-(-LNLRyb>%nYmn>o35qrhMcFHdZ8HT>b*)^nhwtp6YN)&E_zugKr8Y4s9c@JplLoE<JtB8^|RE73bjn(3!y0H8%Z`5E)35M{3IBtY(4<W(hmE<okb*ue~$cGY`}faehk6R+tdnCMP}Ob3}`+it+gQ=u75Gk0bN+3UL4cy?d>1s4w#?;kj2zMGP@V^+Osh5pZ4|-N{o+0uJZEHs1&vLfe||eXCE@l%Eaqc~Y?Dc0NqAWhNb7?XR;Vz^!UoY0vQ8TyYSwS=x{|h?ZcS)Fhu6ujxOptx@M@4*kH+Z47Fj5>YIb7Cyuy6U1~UsvI<}H?@RJPzt2K3b=Gj4;T(CK#PXxHQVBCC<?TQ7OXh}Ep8JZxa4PLC4ME4nr8uTFq+D}0TmC->2jgu!di((lRph=jD0)HqvN$ncyFPK5y*k<6p6w1J`h)Ua)&6IHvjLlf@>>n=|VP}xmT=llWR3N`g(V{U!ntpUelx&5wvJiom>noVn@V&YkK&j?wkMsj#fG{#uw5Hgnby)Q?4DG28zGvKSshUboRE%c?%nIx_|atC%25dnlnEZEH>NH#jHS6m%Q8!K+S8{aKe9I;pB4^6v%+%1tn=*k?ny>5bQdZo8I~%%!}fJ6HN2q4?6NGao2d`{*W0|hHci=;0fIi8cc&49G}x4!d3wRLs{1V{m`Q5mxGX{>TRj!JO11WhL=7ddj+cV>7P;g#o5nx1|OnH9?<}Gi_AZ}KM$m|Rc}kkB8mwcXv1?BN4vc0l#-Z_)dCv2Uo*4)siR-WcidCe?;J^o1|CZhOdE-Qs}txSUo~7|%IR`0UGMyvrCU(6lnxAy!*#?dcT}XQSLUg&1nlubTyQboY6;&Z12ndUA1GzA1d@Z|BPAw7qNI?n1`1L)s3c5MX<8NvbP)0#nFCSsk%>tHh}Jk;sK^~Yisnlb$S{4`h-ybbrC@}H+-$@4VrVi&OL`UL_T_yxA2#ZOqmdfjpL{}5PHDFRgiWP5uz8}}69j=$!|_f8AT{lWOA*qPoOi-u08a$0L)pK=Ui1pt3V%a<Si;(hnX^_f1o`>MG3b<_l+Q!__5+X{r_aX3#-U%lf^beKs!O4Xc)Y&cGySk>;KQ)5AKqpNNyQ)?o0c>vfntFVhUNY#+mKl~7J>Fk&M9r<m+=YCWEf7h3!z1%A)93%7l4sG6mVkStf$@*gq(s|8+>scn%HutK=`7~gD)I?RxX#u4g91~R-iuB@JLcmhz{9-Dkv={@n#xtjmpl`Np+n?5!(!B7K%jLUl_wa(*-I*{nKrMCSZMp2D?JRbdH?fK%tpy^>v3@z9)ml9$anP`m+SoRS+}L{(V?tEi3xx2IDMP#b%y_(bH^dw+p$Ceh99ISKqwM1aX<LUyd{b`#=kPvGbiQ%9C@yI%<5AVqo5)U`_p!5am2PJ|wv&a72+@!Bs9yN7fNy31wx3WSz0q#5d?w|M{HvLO2TssdrA5Z<vq{laxknT*_6cUPMblR49_B&k1?O8(K@GB3VNc^dMy)-(ncX#nNTEJE*|+ESgNNDE&C1955xL(}1%}KZb5Y8lss(VymD-zjA-$sMrvp6n&_sh2bG+3aDHprh!WDPL^hbz`-5^aUVf#eCfrC7TGCfkExOb$gp#6nRQhr%}VAG@9WyqqX%ZW%ePRh9qk{%!<srBE2eK?gj4S`1B>>YuUTY8keN&@l=d45%ejD^22)uR2Ab5w@5Q@IvI$9K&@E#$-;vCjf#L&_QN_WG37&j8YwT`wTxn;6E1-dRsp*j5crj$7xt7N2<Z^Al28asxiFW7iO-qXo@z8{#Mo9Ia0M~2so1Az0f+EW?@^yba+J~%2XUCsG$zetNr<xNF_<net;CZs$?ud0K^y3N&9lb8N<1<wa2+!~XblC#_+fH=Mj5p`+JlyY<dcLT2dxI$lMSmD8fv!`|l3B!|NNXhG(cnU>$abK8YLT##{hWRM!ut&nQt95im5=5ibU}AYZ<>H_h=d*2{&e;V3>j)9;MMR^XwUoCw>Z}q-lig3?Vr^TNRgwgA69Z;ohpcVv6|9T%!94{HpeYwDiLONlnwm;mMwB)^<|I5-!P*mK1vOQbQ|6?CU9t&GfrZ7!5A9LcZ+qTW+bhOX&I=pCt}<w1+6~8k6Aowi%Sz|`;L#UjbyQ=YJ(jv<5-@_TFV9|Nky<a30KKN+qjrS(MztmS(5Wld*xkF&CrGdY%0=5a7a$_cMj@Fmma0%y0v_XBT|FU$NE^Z&@!^;Lk3>sAF&tM#vOdeXqcsg*xgeQn5na!5~LzSulqIJk+f+&-h-<NKLU&eXd(es7McG{mWCzQIUSDHiOdhw+BWi`6n2o=z3`!5+CO%x)dLn?KQ1TM6jvZ}l8(f~0DiVIW#{#Ip)#xIkwJqt;ctTJB@S$ZlSspWQ70E7KKoAhm&QuO@nDizUsi2t-63Yav4VBc34(-b42vLk2W>JU_(U;y!8cih)I5$>MXCV-QQ0DX?=}o7r_B$+Sbu=v;12H+T~`R~ot4y(&|(kI8~iqql6C+v-Jl;WcrjEz?;m6c2H^S_qNx*OzmgwfxxEG~LSOYZyyzG~MF}f}azqY^VV4dsf)}c97$0hi<d9iB(2(s$OCB#vv`66YV$1uo7qlAtV#%1wzJT8q>Z!~Vnm)6XkO<bQj!*=^Rbgw#oNnuEl{aatq$_Z_DNZ~oTP1-V|J*>g%UT;aW81FE#UyELp*q{2g@$$#Sj`AQw{Zbwm%Lpq4EcO$Nu&ad6{V`WIx-Q1Wu9G4$Ns>;O|wou)R*7MgqjWRTtlek5p`yVqD+u}2{1CqBC(=kB1MgGgt2xv1o~CX@WYqgWMZ{OS9_QY*a(U&WEHkxh+!t|VGW`__7F5e6LtD@jbrq~(RFQ%bT=@@egJow8?;yqWRQi!^wg!95bO?Yxjod+voI4|x*XUj_r$d>g~$1Vzu&jyfNLqaeg90>3@n5Y+W3ohXgaH78G)M9C`)FArf7u}(8r=CsI2z6Sy@jCu}v1`28i@KBG70Pv0!n~fD!%`<fiCPo8_4HE}iz%*Q*pSsR`u<HjHAGO$=|X^+*{ZU{Yd40oWE8bVC0z9^B{=ReJ(fhq6;bbl>D)c8tcu>jc^|JFnaQP28#rBYz0~!1;TCEE!NyAT}^X6_%YG$(1vY!%A7D!6_7vhVwr4F1>uH7)U(RmpO6;bFukZ<N`BNwTsZrzLkh@sNeXi2XNT{X0%Ji^4+0{Lg)w+IE5(5VZIYqN>o(N<RR}twfI4!Kkt$-4+&CVYRYH-rS-fx$$lGVIK@g<HCII-`5UoMcjQq}JS#;94LstcZ0%HS|F4!mI=FDbl7`WDkgjg649uBp!ALoqpJ87oV0ieoU<A|hZTgM`bB@Iv9e{k<biksijf!Pjh#d@BPN`ZUKsX-#=pOv)Vm+2#Jham;!$mIK&b89?k(Igy(*T63=pJju+!-KriU}kzhtB4NE;5VG^oZyGw1pII`&rVp8pNNYZIEmm59ZUE-O2NC4R^yRMam`8QC?6KS}I$e(P0-Y$3@Tur;Tw_48K;S@@%OJFO)1q@LqFFa{0t}kvqqLmro}6Sw_A%y%DsaISeu4h~zONg;8vW(Q$FVSj3?)g%190n*`r<u0M;l?J`D8?a;!X^%oBJ?2$2Am0j6lwFOk@g9iXfyz2=4ZVwv7S9+dAl;caqI-XW%2>o2j+2|et|NobVF>SPRc~M73tLk~6_30LaJ#Vmt#kwOP{M*tu>wigC#LLyN`RXw7RMT`|SfikK($WDzrVx<(sxhQ<!d#+~XaMlYZ(!#LKmq(PX|$oO;V`>J!C*l*)5?kmK<GY7Sv&^|`EHj2Fd{(0bFc)F<S&k#tc*X_>f~hl#CB9$)k`IE7{@4=DB<AlH@d9n*3ct`j*&FA66$?J3-tN#euA?kTs7wDL8I48DB?3Nrb%*)&>S*0tSKF7s)}qx!frl;p>pJejE1se``V$3be?C+;mWD;<(Sf|lx<3>7+#+v@f?1CjXp+VXheTVd%K6ot2~A4q+4>m)Auqcoz^gLsA_DJO&CX;=)OdMz_`0#qv}34e}HI#nRb;zCvt-mxbwL<DiG;8#!YEQ=#k*v2zg$k*8cf3gd}L8RS(o|ZkFr-x$0VUOFG~}CW0A!A)FowVe>X}1hzH9n+G1FHBYoqeM};&N7^%J#{h}*7(g3R_wOUIAk8%Lf%0Nfyt%J_hL_<@sR<Gj1rClMbWdi&mDZl`R~c-J)IqCW0$$@~Vu#Fh{5K+}_3r>D0&d-Jhu=<aA)Qh%sff}-L%~9Rt^H9*Fb93SKwo(`S}P8_7ebS&k^%(F&h(Et817cD2Dn070yR!6$CC#+)0yHFMjEk_G*@dUVL%@^Rh%yI#H%cRPM-#|^vop~o0Lf{$7g#fmiFYOjRe%n2Q?Zs`X{3(gkCaeud}%yth#!i#NAs`v1+gjfJ)8GHYR~XA9l;C>eUsnFr{YDqfj{301@Py^!s2&>T*zt+)Kkqj6;`fQ+=I@)>aBjs*4cq9#&Tuwo|Z+3DpSB=3*wx&jD`=){>TOuRwj3?&lj^8d<|Pnmen!Hd;*f;c9NU>03xQ&on24J`_37Ie?A(g4{(5@o$p3=j|L`M5yG|iI*y(0<uJoA&hxY>Y%@)ujHKTTvL_oqJ|#yqZ1V$XZvQjEgyB~Eyh#kq$Vo%)Q;s*Y8eTL3oLO2icjS{Qt)oZ>CC`4@C-aBw-gRl06I8Ol%j+maF>0abNLxe!mKf<(Grqoh@%;TUfbq~F&e7Ei%{utObz(Qq)ccjrA$etltk{dw-JTxW(J<mI3Ep`1MCBs1JngiY8@0@hg*BumsXy;MK>Gmhvt(Z#xGCahrHg5iKL%xB)^v*vU|&=RBmJY-f&;6A1tN;Oc|4gDa15QAgE=y9(%t>vW?djuO{O!-RaUDKMAsw8fPUpekfVVr?JHO>~c6A6^GN2n)D<o!)9y+XTigS7bi3)I$00fA%g}C3V-Q;VNqd0L4k2ukP0X#3}GyIIQhp~B|X}ZC*GUQmdwHD$*yX*u{CQsBwNv{t^v%2?)}w?pJ>~p=~1?O+T9+VbwU2>t}D{Hj^=pAV0BeK+FdcuNF|D@(y)(ex;7IZ{NXqxHmc?0tNPJ6x=K{5BSws<Sans2Ht80070c=Bh>9UprB`vO!1by^Ssh_vA;cj!YTbX&%2@3xsj@Jb^-^;F^k$m7+D0kPT?SLa5n)ZoksT)AsxFSm7{|A^u4=W8*El0}w!AWszM2)Pn*Dfy_|y&zECM??PsKmyJe-b9#v@V`OK;8RbQ`juyQ``pOf9)^AExRlaUj%&1`Z8wM@NUWv3Ppdv56E($9|q1-8H9hr&}Ls_&#|feA?2t=9^m3T@E6pDNgu2q%BGFe0}OH2&tnD!qi8teCp+u#W{%$lh8yBRSkBu99^}!ZC`(vEMJQmjbcMN8&Wvsx06g`d=xsT-3%i?byI$H5xQph;yXGYbnf`lo8+51mr^^_H%*O0Vp+7iqc^>5YS^#&(djTsru*LX_wP-kbh+#<C!Nf*mp+xx+h>O6r%$@moiaihBQveY;9(@co&Gn^jZ|`s@Bc;FzEFOA{v66nMumq$M~BmJ@j8zLM3TY*-(xRbokT8!+Bi3HY<w640pV!i6Qi6%ifPBm-7aZ-l*4lwV0c6wc9fD)CqmmiJR3Bdki^D_1_~V=yBQcqPh7Z=S-?=Z4v;jewVHU;s@Y(uAj0Ir<AHJ^qE=ePQ-N?sq}|kOGr?72qpqiF|N5F<y(iz#j%PEBi7f#xsH^yrm>|K?W^K}C8$KDEKdbZU{ue@?6D~Gib0vfK`TLLueQ?SU|MM3;ZaBX8jv$n1#~=Aa%;*0@NL@RIm6I89oNg(K@{MFc1N=B+^w;mf_;_->JV!G7DV@Up%08RhUGs?l7s@%K<fk54a>M>9mtj+W4^KcNlgj<3(_h?&@kMTr9ow5e_Wc<nWe6iThnV(Thx5&4`24{apNvsHo$VX@%M`l)H}}COJ!QnNx$Xw++|_@K!N#r@JZwPwc7Gz&!Gyt7;lngpaJYb=m@=3;SWjxR-}`9SI-rRfh+y$<4F%;hksy6Gvg!HqSSQ+}R{L4e;X`qt;KvxCEkjY^7Ia=L_))Z98d~&p=`1JjD;9<gQp>;-An=WB_8QwXIvtLNPN~stY5G*yCK8XT<6H$tvSHq)PQgxX8MS0NArc!Vqm+z`_KOgUeYFt#-rcA6rktubDaX-52yvM%rV%(GaZvdR(+3j?%^TMSLO^*Sf(XOW6W-&W6FhcwZBy%pBb8V@ITV@}wf~hB0SQz9pi4}xy=gV9MXah|OSuUX-eb)rb)W$dQMQX=Y9Btl!PG>j`>^^+JmEg1#-VwT>`s`bvG6Q3T*#m(DL^(Mls(UAjyAgB0fPq&mC8~aHegidt7@tf&gYV?2xpsCm#8x#5?v>qlTNjS5LMSl$VWxA)ur<9_RkPLN%^%;IPpX8_qw%(6s~LxvZqFAgTMTZRUYVb3NN7C{aSQNV{3A9#Qaqjh$mZioRlBMUXw2`=m({h+DZ}1$Q&|bWuk6(NUb3vY8A1;NKWFI*{jOH?W<WLW@{1~y9;@83uzw}_c}30gt^ctDCh;nfCqfgsFDIuJ6aMf$cAD9C7fUqfNQV9W-%lv7+67x$K!$!tl$G}_Uyw6;K8A^f(XO~7+{Eykbpu?I2cT(DdBVwbx6Pz0mqDha59;uB7-JG14lp=TxiY_5738*G$4rZF@2j5rz0a80ij?-HV_#R@$qCvFdh+)444k6gVA`8l5j*k9~zJ-WOKpev)Ld@&&T@@!H{@}a7sX%k4WUh(HOBn;dGF2G8iZy$1O1m!i4;0gA9bQHy$GTS$K$iG?cWI>tJ%zmar5|@G2^%7J_1`sHmproMckLR00M_DItEESjf(G5HLf2JxyS8xcjQ-Sd1KK3a(NRvHMa+=$^|k?&E+oN#cOg^Ipn5ZiFm(Lh6H+n*zz){+CYPnZEc*qfAOil<AOOGuh+OaN+Nq5_Yq*ge-rXX=J$3xf@10G5R9Ib&n1wHW%G^#f-Zj6?>^(IXl2kb&PRmOYH)Ax<{Lp4c(SaYesZJ|Ep!QOfR^p*7UwAh=-;{NpfTe<8+Qg`-#F{+VRQR2-62B03o$4y(c%rhd&+e%bzZNj8X1du;fqHwA)8E@RWu3<|KlI4LzTXHp{kpMLa}6$?Qy308YyEIll(x_ccu*z-FmYk@+RWJOILE_TVx1ZhWU5ctAEw=jgu?HuRDY#ZEhcY3K8)GIh|tl8OTCqWf&KG|5ss)P}W)W%~hTp338a(zI`vM8p~CG`PReL5W4Hy>*y@hTP8QQnH;9hC0i(ZPikZYLBbRXSlYSO-jcm6NPM`Fx#>$P^fKl!Sjri$uKudPvLrm57`@(JDqlWgT5<0t|1c%g${Y{^x8NQMLq7<S?yFy)wqtRBbKw$a@W;KWCtgz$X#r%DvD%jtGY0i27eY)t!rWYwjy8DHgppxjjtJ<MbsEWIjP)X9$n-KCRum4YTs27sT&7Nmpq(SZPZHA;_`0gNJKVDI1RCD9g`+k&r-9h)<8A(S{2(6Rh2+k)4&>Q4g`uFCmJS_*uXSUM0?`i1c5$6Yq4v!W!KLodr#_;$0nuo-iK}HlRBMuvE4`Ka=vB9ZnkY-{+;fTa*MxkZj=-WXFIAt;e%36e($AR=_7OplG?ToX!_}IW4AQBe{x1j|6b3GMB3^mAXVfhnKsK>|He#(nQfG`F@-8mEwqwDq4ph;w(iziRV<_{<$mn6w*Of}2_ggHp|)jI71C6tj9Payb|Y&aPy;Qfj#i>7sCI3bD%JgNt+IUTTg?a4m(E6TcUtPTZ?&p<YgNNEr1tchAFgX@d;ausot9e&Q1y{DtOs9&R;xZsr)P7iSQWAlomBaXSjqyb)mCi6x@rdWSw6~-#$)aCt`$>xtVgLnXgHWm2UGIQSjFl|wVdpeaX-TLmZov?AO}>{_tIkVn5a(H(^<_`IX0?gL0c!HtgH*O4TCw5%RnO4;w}&f<XXp7R)tx-PE>E<TbN$Tv&<O2CRR0=DvKUmQbl;$Xj7JQT3wPQeW+B8{py1yL`wDcVtF<sWU)@lc0x^*p)lBJrKgXvjubMd+TnWb=)E?*R@JBOl+}#tO7f_rr%$9Jff^1TtGc8*;;YM3rMoPzS`}BGBWtYh&92lc&2DWQsezoxN^LnFj`yZBosgwJryt*(v{`zj^q+c9pG;SS8D(tdei-MZH1g}n44Wdp`0kf}@`5WM36AlXXLxbw6Y^8|^NNojA%<U^il|?Yl@~1^vhysa@$6M?xb~^;vz|KgG)xuQaIVC&QPnMxT*fG6OQy3qrAiMN0fi2}Hg!nfr(-#1hYJV}lL9#KjT258{i7VgLZ`81!}(-%Et%m$+A+5DIC9I6?!m6vR%z#izSOi7m~u@?J4%t-2=Z&m?X(@X8<7H43hbaH16QZIkCfdor2qv>eNa-y0lTAiYPOn;>MbxV-ju-9fCJzGJ|I!hw=h5h{GtR8IG~6Y(gP5l1x5!T5Q20LNT7oeBJjZjE-)wuAY7mY@q#ZZ79au(tO|BvBHKhN6I!;?D5Z9^+JvJrnIE(&t(lli7@@QcHmI}@&6P=PP$rLTgc7=11F;@gMnV-4CL%^al@m|{fkrweA|kHs%C(~riH+9o+0AITy0S{J>zc6Hcq`#?LjHDco|7l@jz*GS?CttpJ78G&*eTWG;$j1buOUKQGB$9y$k_M%g2M~PklM1bD(k8vs%!Fp-E^WfF`Ku3JWAP>btg%E-Cj?RPK|nW7n3r*#-zIGyeXllwW(9vpGJ?~{PFw)#WRg!$_79_bTzseVU!MT{$Z4Rfxn^ScK<J>%lwr4-0er$c2cIVX?L@^YFc#m2%Fi()>-PZ!JQhwlwrC|6w|`_ytFS;N|thitC!h7(BmcY+R~jfqU<mIc!|^k#&y!Cb4$ugIW|K{!q{j<BlY?E&EDtMd()*n{V{KUrdCh#H~fGWPcQT#Ey0L7IyRTA+LVuGR|Bpbug`nvCf=T>1z?-L7jT5sCi~imG>#J7&><Z~3_9zBGvTOD)B3UY-ft?gF&%ZXO=ph0{cxlFlx%PuK&X{kwY=*JrLJ9YjS$+$N$s^okuZhefhjFEQ77v0Vz#r}>Zp>Y39Bv*4L19mFSn&Sbu%AsV@W)!spUJY$^KA=Em2_XOR4J|wb3$Z`dl&%I7QBV`6<))=crTOgDDvWO|`VjS1_5XEtStlQ(YgmYL~vUBbHJxA4a^BG5RZ~jFXu&kmRKsncws6x^nQ4K?8+_4wnrT7*2W}Iun@$M<yY$pM7lqZPs|Re#={o(x@fUBrRB*YO7RUnn=y0)@E%+Yrb{_#xDA{5A}NOo?S<hrs;La1*6$6_SxMIr=1;y7PT(6+Jwyxr&KaQG<2KyEm8iz_e8snJEuiz`++se?wao^YgW=fhO))-&av0s4wFf()rX<|_%Nf*LTvK*1Ig$|oh=q>(Wo_(HiPU_)vBVtZ1gIIrFL;!A47FR@(O7*jaOMG8OljE<xZFEV5j4*cX}F(WR6~cv?+6JOe9zpSfB(103gL8V@;rmNrhb|6LGr6L`<!_UKOWlJWNAlwG1S;oOM;)Q<aT6zL^w1KKT?r_@?y7a6WuEVYj63nI}W$Z5Y>Uqk=fN(Tgx37K2Mlou<}MP^yJS4ze?-MEK~n5&!@KI+H*E93B*k1mbWs9L<s}PW1ug!3Y%0&m`1XEgGs|j$#>T6j6YH000JpAOQeyqt)bf27QbdpBqT%B4eJc=q|>cUsiXfs7Q@@f%@H<6`S+q0OP#{`xArQac^tKolziE&tk*0+!<2@*qxk35L*T6+mnR??GkxIxOAOo#g5PP-mvW%ykUB>%tfKDW2>gl3OK?O7HU#qsdJ~k8K)i8iy8y%sP(GpIyE!GN#}Xp1{E_(#TTtV*NFVO)EQ@VDCAVRTH#PsskQ24-A1%OqE50*{<X*%KR9D$k;<?NzL`KV$jpQAimqS1ZkC&aO_;@o7Sv9<GA89?Wqh4H-T=Lr{?QG>91euCMuZZDjmBny0BUUt;|+F3&k}8jcWq&s7RYYz;_e}y=E{G%Pmyt8z{bSx9kTuQA<D)z7z-p}KRXJlnWiHG9tERBtGG)y-13Hq;*dY)?kXtiP8OMJf92{0uDGB!ieQQMYvvH4(H=zdMB@@(!=ebA@p=f12yU2$aX$6kh>3QNE>i&>c$@r}t0H0z?b~gVRv{^JtfH|1@46E2O}PGf`K$I#fr$+jNtT?>Jg`eh>j~pQYa(Dh%}vuajOB~olRkk;b_io1+DZm~8p8_P>YxkI;*u{+It_T+?!@Bd3wR1Fw>cu{l_amq`9%(Cw9`JYfq+9W$(9TYsDhADI#-jkR2e1qwxor;T?`F0&`7DcsOCn2<lna$ICv_}>7X;{4lsEgAIo&e3te05xNtg(U@L6Q#*xd^$ZIf$gaG@w%sKuw8OnmRfn{zN<b9;gStcVv23412ww3ExjfBydjCr7wVZ^DNqOf=e_YU0$%1FYOtarM|C1?7c9@=H#!}{$x)~}AJnDttPA3Ay66W}W$FC+?eju=qADt$e?m@r0fj5wNZt|ZlETpTKnT}NXAQ==5C**g2-Z3wqFXy&j^s5pQZ%omw9{awY<U|yQMsqK{=_`3fVW|scuHZnvo)azj(4xwj1Xg2wE9tX#&<>`(Z9N!iRRSnl4bN>d7-{$P8{8|UVFLPY|iAot&IPj@oP56j^x!xix`5k$+aoAK%Hc{N3r;HQ*h2h1B1@mY~U|tP6yVBp_oVx`stJo@4@PzH{(oiG<4BwN!gVD4?bFGH&_H7xs*}6irVZ*I4(3k3?%3TheO%!uLMd{(KN#S>eP{>Fd<|TusU22D+KL{NM-hNP?g-M;VkrrM{LBr>7Q8J2?%}E(<dS#Vygi;X!K-c3)TrxJXJn)fUFwh8tgaD1gW$CyqH+uvi8AgD#+N!9W`>zW|^OEg8A6lvDgr?I>I$UxON<8CwZklE~z`WdS6yk}=l#yI&Ba7&4@y@P|3E$uQK(f^I1;ZAmcj`MNJ4bxI{LHpdcwIju-SXFP3rtei?jM^%ge~nG)+&4&=kB7CvWYmz-B;r_c}<ME7a`;4Qc(+CxGY34)(vpsOv(2O^3*`6$wqhboH;XuD;^d_5ge*oz*s^ngVWVA{SsR~QUM>ytps%w7%(kYVbAj7Ud%>ei+F|t-kcReg0kG5$?Bw8Iyo6vK}&C>s49J3hV`}1(amudIV2mf|G1mT{WzHb;>yTGK8d<vYw8ATq}|+pg=F5K2q1h2L9+qK^>Xv`-6xJ?t-s4Mm^Lv-#LrqT>@l8bX)M@{-mrkh3?^dy+))7$Qbe}{$_-*0*{jn=*4?k!HX_SaOJ;)Qp(j9L3Wh77@PG&k-o8P|50XnsIsf14d|k;kwIXmD4CF~5#uEfnLqmQks>1($?hX2}!cJ*E$}8Ah6lYhnHR1#_!Y|4l(!D}=vL{ppOj-{sIFfaw(gf8ad8D=dJAV2>2?MbcCYYT*j=KHJ!0`b$dYYhGdeH*lE$b|5UMp9}!=p}bqtuAYNn8qKK8<YVCb`8{Jz}?ogcs%U+ageL1Kl2|U)q-s+FALSCu5rtAKENsZifHbN!@FIGc?5fnQn%|7BC;D)y=9KfiO)BEXw}3w#*X=mE*R)RMVlOO|B>V!bfpso+5=ICiq58>h`&A;z~-gmzmMhJX{TcY-1+`u8~QaVd<kKD)${!lfvw5T}eRVWvQQhViQkF>SHi2`YV{MH-<5#9HU%I;Ta;(GWD>J4ImWP^XXg`Pq|a8g7h5uWc_mB<X?538qDN)d*;TmC8dkRS!Hw&qC9kVjbg7W9+Sm1`tEb1$NHWK!J@ZIx?c;O@8s8kPV3?`lQXvx-I=jk<OMW!KVxtxNbJO6KIeD%P{U}DS4dveL#p#|LMO3FcmfpkPY_^OPabEq>M*0Lo8f?%w2cSlegdY;tgqc$9K@PT;+i<L-J)QwtW+8$QwQ1=VJe*srm%xI_h(Bbk@|rup>Pb4#K^!ov?=5^S-fZ{()=|2qqNghFFZKWAtQzfCJzQrd@!*Gkq!h;3SQKCE(NyZsk^E3UJEEG0GeYH@0AeYEs)@$zb?SN5YIDY6Vpf>)Rj(hPPh;SD1>3Q;eP2H;2})m$@VFT#JZJ)FSr`?=j7P*U6CP-8XMn}Ufqk{Ffo4<$xMi@&nMW#o@6A)TYn4>Jcl%N1utn`e0nI8wE`?36&d#%|L(DX&}f--@z(R#6HFahtN+4>Z!%j_lg1I^l(lY1qG;^C&OvTR>S#8=c3Sf_(DD|Y*Gl2>VXOSd{x#=YgipK~_v61Ny@4CSYF$9ZY5;596JC%5D?-j)5SJ!kJCO~wjvPUK_h6h{M6Nb6cmh*Z9_Rm3P_TY(n`%=YdG6T1zf4|HNzhb*NX^mol&r;z7mZYge7KUNIEFz<LYM~`{uCkEjK-4^2BYHFnkuYZGxurM{jZEbe>GSyF&z%D!!6m0;Nu0VX&I<k=g|?+8f573pBEXkhLAu{9J<hzPf<+aJW+Frd{Zj<HFe5^UE>e)FfC-u^0B|AlJ=;;lp8UpU-tZ1>5})RMB3OToSq;L8XM{?yQ$T_3mzM~84O$QFu8^|CDT4tdwQ|t@sa@`C#O-TM$VZ>XH!S#;e%MjPe*<I^5<5#<i{Et3tWFPjtA)dzi|MO2l&}3PrFTdQ*Y4qAC>Tcx?(tIOZnOF2<6X?MD$a*Y?=W%CSYnNnxPn$Pd*Z71maHgNZru=VN2+>SM&8dmZ`ell1I%iolFJNa`|Pw2MhiNb&fMn*T@EXlCq*=_VXl-qcB1kaF~H6$YL|_86uU9P0wVES(rzwvshm_gsC^whOcbYlN&=T)T-|sOvm&Z#l#VETe{8{9L={CaM}t?YJ6OE%X*xI;rilbG2FAqa1j0rI;K1w?cIwVR$Qj%Lz~-c@QCsXQEE$B@G%QLl%Y&VL|~PGtqdTuwqZ(+k@TkNSBe;li`H|R;mn0*z*FyE5vrjs1%8b&5-7jasSafboi208#feOO!-cYu?OuiVM_7Y5NNE&+%dTgbj9*%ni{2v9+LLxm3QP?!Wyjvo__<2Y)W(X>eh5pGS;<k^S~32pOH~UsDxpbMbfK@9rK%fz&gho_NWjCsjjZ-*#yfZbDCd<^sjh=UspE_0gY)!|$CN~43OA(XL4+#zp=Xa9C*Y#NpC_<4g;+j@#O~Sf`ej6l*_MA5RdEwny+QWt9<7CxE3ttyTy21LD2M?=JsYji=Mg*av*7Ki!wSy`AF&#`hjRm;=qrl-=pg{S328tr77B7S2*CFl5KT~GFYX{gks?V_Ow%z*LLLZ=?t0N2GXOplqz1kz&LpJ+q7PjT0doX|mmioPN}J-lD8Q9ac}S(5@ao=L>UnUrE@!CVB*zFi-tz@;&;puCUy8r^EuyyAc}<X$uK=kEW&#fE_X)ADfBf(!Kv-R5H0Y^O5yJ{>$hXj5l!qXNZx~FFQM455eGPlh_-rYtUtbsTQ~Itk{`*Mqm4X!*=(x5qE+r*VR5CqHVg(QhwUdl~RFMJ^qrTbNr8?!EZcb6#nUpd{yp@!tQV0~}6V{pX`%P6*{sW}svmnHcZ5chi&#{b1k6@pUF}uEB03%^nv(s~9mUwZ+j`vhI$-0>Bk3@JVMdWV`)6J4RK#LI`A&#<E_yOk}({A#P3?Eko%{ylCnRFeEJur02^hU>%lkL4hQgm~nX5B19O>#?(7*KQ|u-(IQU+po-rlBo;4>3|d{wfCZ$f!W~ZUsAB&Ma`H5^@wxAfBq1e4Oyu=&S<_u84mbp(CU$PhU#p1Eo)bHMT_@7R=@$_=G&&0>BtNLpr}s9vrxCMcBiDRv;bF@tnBa&fXj3_uykEC7fDtjvSYSQ!W*Z&vkF*4ZBq|+q(s7<+-}Uq4u-#iYWZxBW5`SScYA{D;=8j{V}Qg6wO{Y3N0JFUo%F2K)B=7Tf^>xONa((xY^?WMF^+^B5AtIa48cO{`@>YP$KEG#gp3AAn!Kn#I7cme7Y{iI6|v^{gZ!SI@5>qNO`)~psO~MJPi0?B$_{69i%5ixxOe2b7s#jM!~{CO_c)CkTwD3cU&DP?~yb|KnlAkL?|<K^IE!R;Y4~+?sjHy)_Faz7e0H|+c&=;0MrFghGjoSGUbXhp0jI|a=E3oWK~%fgJ^p|(w-XqC1{UY&ZBI5f&$0fw7McLZ*&VKKGiJbBgwjN3t9#gQ}TeClNzT6)EeTl7Ep_ol^Db+wugNmI7J+KI8ZAPPDEpCI3fLwnH&54o4!%@sNiIWJY*TcTTztI#=yy(s*Hr>2cZoN=~&uojl+ih-5Z&e9xK%ujL(URdsPFTk%90dK*}b#HlTQ5;<-Oap%h~n3;liCj@bMrfg0y*gN@VKMH<lu5E0_-3XU|YIgWbkS$Qn<M>BCgucE}0X4=~^;_IRece~=8PTnyrG%`<`9~<eR)E6SoFk#crX?COQ>es(7!yDCyo|g`j)s6+B8dtY6)dXGi^QcqVP{Q44weqM0<T~hTr#|#;<zoTS$!RUjHqlOXsCG(;swmX#|0=#VEa=FtY9ZT2;G~VYXrSidRHR3IBf<?6yP>3yWZe)50%1kkXj95bJ**k=HOV}Oou-nXIGd3$77=2hRSpjQ*#Go`+f~=gsavx`UuS_=5GTqe*~%bSvqW&P!jkkn@Pb36KXyltb8E_)>EzE!lpk`g78DU#%^z^$5`*rGz-wq#y10*z^dFot!%rf`g;z=4mL--S_!vy6Gz*r}A-k0XCJUP~31{OeNIM1+()d^?O9HmorSn3moc(9D3W)|+0hj_;?(N~8dkqCK|MasQ;wY6qjrkr{vkRW*>NtfXL`gX@pEyj-LS1bEqCyM)Vs*7t;LkX>mO!^cajC181^&xSO*#q9CfQg$W1@X#NiDB7D8rlx&WLT4zT-;^$`xXmE(aMnrC13eO~@AE9nRV?@EF-cw(9dHj}-&1=rmRpId>wijjHwVC~tznC|;G!D;-w=E4mWj?lrZa%1+Qeo<JLFfFRu*2UZo|2=U|oJkA!Dmg0`;3i`z&kk^x0iB?jr*9H_oM|!puwZZ+ieiA3I7XU|CqC6(b3s50vdk(0xB+Ygd(9KoUPZl=R9{+_59vSPa3Kng_0~}=ABj6^BB(rVC2FwvY;kuav&{^;Rw2JVnRo>~m@r-JHJiXHVoqCEy$%+Ssf+{3zd{wBD(3ea~NAt0<@PKCFK!zwfn2w3o2$WP}2aJyD?41csbDoI}qsukrXe%*<zx`ZBXLO$aoZDH3$_3GRWO@`;Q8jptnz0ooKakW7j@fd341eku&w1l2>C9G(oSz4Nf__3pUv0|Jqrdhxynh-gN+{d#<jD~stM;jap}NIqf-DYw@kmu3cgswQbOYZS;3bGa92r9;Cp-=iX1&_@4;HR}GT6A(4}K&o2x}lOrTSO}6HseoP(FAw09opZUTe+;)AglQjOW~1sxoRgHmAa?%3sj^HcObZJHilP{U!;+c@~QJtTtt8&1$Q0>1vjVJF$(Fi?y3Ix6#(AzDc0YYnCAJ&LVs`Kt9wrLB6*_DyRiLTw4XaZWcGLWS9sou$y<XP%LvY3tSIlJ<*cEIo20T_RG%K4EHpQ;ZB5gP9EZ!Zso`v4(Tg}(*dgaJg{Ds@zlRl8ja7JGZoS;n;h_i`9twQ>t@54edh8}mg*xTWTUDiEY)RwuR-c46d-$xsZn8{URzhAK4w$uvud3RN<yjt%gWr;8`<|m#A;Z%yJ6SfSWbO#_xWL6DL=a3L$m?l;0bj_HQPaARR_$pLXpT}3<FJ(ByXm5lxDlQ$?*CvurA^l&N@iA)0zX>m}qEj2a_*8!Ga@!+><Rn?4XA-8#3TQG}J)&WjGfJc@_*uFs@ysYAlfDzV8KaN5LS2MNr#6q!qpco92Ygk@`o{@p=b#eU7EQI7LmCP-}8Is_DUzDD{YwvJEpp)}Um8z%L!ub?~Kh#diVw^(%=1Rt@#tJgXprY_-S)PHhhM!Ocmh6IMv^#{|aLTU{{4WI8ySUq6so-G--ASwaR|pPVQx!Bx>^wEIP=P(HQ7){HxsjtSe1e=5QNcqfGkF|87SbsfB6nYoakPf8l&=!wC6?ur;y_()?rW=@4Qk1R?zU}c-CM{X*^RfDZUCq;)Gof@#_zbD2gE0<Q0O1R7A!BIHO#5qG~x+u`Y|3=ffR3sLtd9*j5@(&JWU!C;SW>slO5`ojoM!%RcPz${jF|+Ob-LXimGdWAi5&b+A2aQ=GElH1+kx7|m9UjyCk>qL)Bw(JEe4T3~7qXwfLK4Gqx1-))OflM7L<=O_Y1_DRhtQ!Th2;&{87IRbXtNyrnb-)(Vs;~wt*~O%K<x^n*I$fsld_R_tFwYdMujnQCK1p>>3OfEaCjhMvt7c)hcaJmI@!_P-Z96zXjLuIaaZhy#@dOFXT<AGKa-&_Cwmz_1!B~T0jAI^NKX~{Ht}Ntqz<T$p2mde--a|(4}RrX(Km=c#qFD5Llx57|J?B-FD^0qq8pnHn3MqqfHe}0$tnx61C_{@HQIwcn9d7&cPj^*#5h)m0`WZc)T=Dnoda$i{%KKH8Z!BrxFm-FN0W&zSgHNolC04sk#PJ~kTc#yZ}+KYK74Qx$c_UTB9FKNryl{^I0qlTp)Z1M2`}60t*1TAx;zl%oqJ|K$Y#4mlsg@3IN0ISfGojqFmz!bi^x5FWzQT=*4IsACk~xqeETZ9V;1mCNzx1&gtC*zh=SFe4iv2B-PcC>@^SzrXa0ZjHJfyDj#Vh*s>@;k7|m71Dt{(Gi9fiFe61dg#MS~}huAebf?eoPCszmmkWRt*3I9+Axga5iW|xjE1Drs_cYlcUJ_Pl2e^{X6&W8Ei9}=CUbGEO`1bvM3CMj`id8VFrNqtwL$be)Uz2`Q=|F3IrNjA9%Y%6dq#c1#-FEmUKv38{3Fv6AwBe7nxqq_qsRBCYcmy{pqDdOYxaBEK8_nU+X)~pe;*tyB2(5j!9T_L!EGw}Bp-{%NKEXZF1(PKl)3s=Wtz5@RfJ_c~GH!C94Fx6{W(erlJ1%iZfUyT5(msqKAl5jzu1Dg<@VDafh?gBt_YLFde5$}|3Vpq;i4^2j@l8iSwF$9gyv@+m{OwC-u&O3KgDN;#g&YB5x)-1`@zhtf?nd=C}mH?t+yHGw`C0fFq9x%1Q%Hke~$m&UiP4cC&vlPsd6Z<l4TGbARDE~Mv4>3YUGK{wL%-^vb3({KlR;m5mUqqIlB08MuUkeI!nlPWD!w%050PA0^P2KVWll<H$y-G!#9yH2)DC_Fxzz+mb`iwsp7yDNv%4|mgfXfQgYKRAPBc3;&oqLwPdmH*|Ihp(MbpNwCs?E$1pQa1bGWf`8tElNFKFp5QjE9Tku^Xha;Yr~^V9P}aEEz1DP|rb&W`hDKU5S!+y-`xy!7<5w{q~4Zk5DE13@@g!5hBdiQ<nxJjGsh<2PrN}mGdQDKyrWQV;CLENLP($4i3F@zgU!d;|rHTcb%MOL|Z)`vf43`ZPtZgc!=lOkbFr9u@NEW)gc}#-#rB?o_&fO!+jTyurty~&^t$aBVHW8LGoEBEFAD+4)wpWvO%}Yk;`4(ahl;M8Y7z=K^B&|6}3$(ZvVY}FDZC1`5R}2X}H0)7z2E-lcqIl-uKbWH1C#^5iIkvzQNC}b(*CPhM7SANVAP|Zh)<;@KoNM#;sgSgA|;rA#2%-`2>}5W>zZMNz0Yo&FwgX9mvS5`F~2_QLn4M*%JPQ2md%GLcT#$Gnu$=P+T3TS5U=TX8Sn5pwkbb_EXBxbl-WxwYSCHm^DkpIIgDQ!`BU~5uCVo_6_J%to22&2AG{t(C>ljTfu$())fuUcVc1xb8fFmHE$rh9bCjgecdmEb5pER>eLCkiun@)MG+YZ>^RJ0=7BtOk#Ung+6Zhpc78QmLc$FQt2s0fEX!O58W~Z{+)ue^Y4|N)kBZo+-;~f9=vbJxGo{I`E<i#Uz97D|9QCK3NSLw>)o)4>;%ZaBa5}3y@Syv@Sq<c)JyyUEIQdqVvK|$tOW_(6&#Qph#A_9pcC!kWWP-}->4SN}*VEb2AekJHHBh9@u+8eX_0SZ;i4%84CZv{V)qsNQ7?d*69C3cnq@oc6ij7RD(`R(+3+9JL0GA{UBH=>qdOYlcuxpYSqejPqZ$pk(c*w`MD&7eC@o^fZs3`c3k9~<b;;cYFC5>qb6kfa@yTo4_4yB6W%hRf??Or}^#@YEiB8*jx$kc{ucF{KFpDYJ3BZa+H(b{^R5eG(;KNEHcs`f+0=~xun8i{%t2ptjLk-R99I^Rcgt~%bAFUx2ZX_p1|+evDVu<7^P=!~QDlsd1o@jMhLYZV5eDo^OGXlrKjU?dW6icAB&6Y$r{AisR_1@rC*c3BU>XVRhwV<48Wf~dQTXUh5w_H0V(8a_17iNG7G0|b9{OXgZM+v?DkZ&WWpad1|Wd<~Mw?TU8|NuU7K;!4bLFNPLdh8K22?JH?-d)|RBU+lFI^YHJrjjShVacrG00b}4vF0To{I|>rOFQ0>r`-t3|CD5eI8&k+uKQ~C0B&5rv3=Q+|Yfpoij*zWrw(jZt#wN63t2Cy?G%qxkvf-o*tk5s&HPXT$2hZ+`8i9)UM9{u0<qA+gz9;I(lQcN1CfbMcm!ZQ&cwU70bd%JZoa$n8h4x}%^dUqpk(uAx${{^dsQ$+jy+o1}5X1N-l58RseuKD=hohFu8zn|{OLeVR-S48*60I6(Lvg=Ns&A=V;6JAKgiHSi85h|(P6^&*8rKCw3OIx;8d{CtKsX6Np0MgL<>1_;*=z>a5k+=XiMWy0XhuBl9R8_gNd|5z2arg=ZeB#tyUj``EUW~*VOk`Xv#fmbh;|%mLL;-&wzG0cYA2tvX-*b-QZ+^3uT@6fQB9Z#ha3I#F;AMxcLZ;#Vq5C5N#ldql?B?Y5nfr3oAGA|#DS?m3hrfwk?+SX1u+IwZk4)JPe}ZJ+wdk)Uvwj0MZ?Aeo+-p_29^4<9sHO5>X4WdSL4~os9|cmwgwT$Fp1bq!fDV)4JIAD7Z$RY_At7Ir<iL(K-sBY#+KLXntd9}3QhSk@bWpX5t9u4uA-+O;$|a)xKW01BMpIx=F*`(TJQQ>DRxAd4tb1N8Yr&Ds{T81Dd<eYCR%57v`7$88IM8PT9w1gQc@4)5aU2NHCS@d2$b*lO%uXE<-5H(3$(n39ZEY#8OV|~j?5;cW1eBDj7L!{za_^`LCW^@It-f+cxrh}Pu82hoTeL6VbMP8$?TKN34`X0qad+5v#dbUImtX2Rx}7`(CCD3XBpMj&}HxGx}L=;KXcV1q5hV_gd!!;x1M3;^s@eJytO|IZ~WMCbT3rJ7n5bH9h8kyDn6mJZtt`2G5n}w#XFpX`cBskDS0eOU7mEXWCi{ib&CZqm-FveTze?GpjG3fEB_)7GfOQf4yAWA2d6r_4E3&{N_BP#rppEsYJjm$#1|YAE<$Ll3gbx&TZJLoM*UFw8^&H{CN@D4%=?2l;yUuSvPZxSxLfXhw2uYWxtm49G$Q}ri@R){(#nj%*HUKm#BU8(1wh_Ss&mJ@cEEgZOqh`$w8e$QSkH6}`9gG&Gq!Apm^w$WmJOhWUu-kyxR(g?Br^ICx#TR&K6=d*z0Hv?`nn6wd(~3!oe@q$^+6h<!#9=@^L40hA@&KQzOtDQBB#Z#?(6Pc<FV+*h2JCUjoF(V<D%R~;iFB8MX`JU`Vz~WO}e|;(PdMQ1ZcDhzT@WQK^2+Uh<Of3tANoT*XmypVmnR&7&S(*2}!yGPW8){3;l_L@~3{KJKRn#0UpL{GO2N-voY!YP2)9LnBzhC?+{``M!SQ?$KC=GM%cKq{?C;!S#n4Zmyd9#`J{9aPq(2T_h_-)3DcFwxQ@h;IXjLzSQ_^g^J>%m)Or=8p_Z(Y@Y_TB(`%9+GLWJpkv$r_i^a=MXnQ`deThP8D3e6xV|?Wma+s5J(KNM5zO58P96pQCu8(U*A1(tB@lbB#plB~ppdE(X&sjO^A^vz_Xu`UtzMY#-u-k=vZlrbdbVqk#K;RE)z)qkM#mERVjc*nSkSB6cUmgiUg-Td7-OG0<{&`3dD?z6HDIcb0mV^U>Qg<V(q5?_>L@h7|E*AS{1xa(!ggn=QH~|E56V)FJD!VmMzgGQF!Z6k>#`@u249Je)uWK03pp<cgya$d$9J6o=By-88mDEBga=*qrt8{$Glds?)oMWa3@hgEc;$PrfGVOzxHwZB%Sk~)}dDHQjT}X#X?~L=DpoC_w6zO<`2?DWvTDf3%sVce=Ol)S-LX^Nw?z>cC(hPNHX!Ap3Qm3n{knWe^NnVa50RE@4!#Dsy%H<PV!0O%Ha7e{9#tCNv(Tn5s#FD<JsTHec@|C9c8(k(pGEG}@+>1lpk3OLi#+Xdktc*yFApqMk#TIwM!qX+vPDJ0Mp{KW59)B3eG3<TSXZ3`0e7?m38*~`#GNkp3P}^+yj;o|4k1}UIwUH{lso%dG!(_A)a8m-R_gl1<SN&z;6D4h>I`<_f51V0dN+|k`A<+)^c@f~DrPx5810sTjw!@5EqgKTqC;AV_uXm)&N0wtd<zx6qwzB-6{MjEPpua~6@K9_?IYk8iL+<Tii#l|Y>{-lTRMwbbi^yrT;1B<CFP|I(q%9g)xeYA8#tGLMW7}YWpOMjWb+6o1QVBZL`N*!kXs+wo!Z%NGfgtGLED7=Lmrw{QHFUgz!I;XmIY`#c&!J%$i<KpzaJvoxT5$N{T%>y@VFd`>gu}jixR^=2Sq#8rA_K1L@Hg>hei&l)h=Ft=KFT+4L)>@`b5fZby#DmmcZ%#cjg0dLW;}-1p-F6^2(j7BObGj9pO>dJBJ2<t<?{+wWDip?a|}XWxt^R8PK)dKW_1I2@~gK8C$5cm=$*t&((MR|UadodUbP9za#1nb&GgEH&7w{F#;jHET>fDB3;<!^@=tOgD47QuA7uT>Et(x>1J2AXy7DNZ1#JWhd8IA97#98Y`=3jR6ptS}o@&YCPYOsBn?>qWkHIJxHv6PP@4$?wb{F7iAy`Qxg~_F)+OH>6@SH%2lOSkR8C;edvSAKD4R?YrYF%vS)WE0|+LW&7J*|qs6ByX;7G-qM>)?^CzXmy!O#7PM79m#wzoUH)!=`NZ;Q?nbf@-(qD-npl$QO^Gtpd_Z`h_jSg(ZNbv2jXYOf6g^8<GvpY7zmD366Lqjq||R{Pr4~SyZJ=8JMxnblV9zJMxPpbd*#|5~yVYdYQve1%{`-`Y8_ku}jeYp#$3qk@K(yVMFtyqxwu11w`<%bn&Z$OEc6u$ZHyi;nXu?p%%eb)%jOJnkLe?=wb?RhsfAn?^Gy)a8`ixnMj%z@^p^-5%cdz4?EPJ!G)6Bi<2vvPkxIp3?SXq8;bv_{WcU*jMs2zq0>hal0F~5gU`1c(0^dsQ9caScXIv4ONm)uvci@rg;9Eb4Tk18s&s8@O(^dU{|0zt(a^pE=0KskS(q&?#~j5SdG|P)qD94onJ%*10Q#((Pow)DDJ@<nq(zw6XOTb9?$s&3?-Gli@`}w}E(_SJXb%}}D+sgxzKefIS-Oo!MD8#cr#dpOF@7OIBrEs1M{Vg|0GcI);A!8|f@M=$QBfd^>kF)I%@grXd?F0xf_^Q6Jcxg*#jgEYry)DCQd`YTZFPK5f=@Oe&u#DwZr&p?88FrvtW|CRTye)a4Pu1J9}H~d5d-o;O)S+(0HNu0i~5fF;|^s05O`T{pfrpQ-riLfSl_Ll2GOzseZ0IhCar|>^A9bVhfb_2BEX>S3)**9EffDQkYcoAG5^E|mZW7FQ!axE*r8z>tqB}5E|IDl<m7!CBK-a|A%m*rhTl<!k2zBA2=@VnTBU1g0{85`VG(aT0kcRg09|S1H=LzULPmt0VO?N@k!}hE75OC-bgMn}w8X{|;lAsi%x`x)OACcKLgr&qPq3Aw(KQBI%hbqo{#Mh^WI)nyft`zNj2ZP5=Tl3AFiBu=%BYjR^G32aTkt)!xI9IM2!UNr&@LaVFdF#37;eKAQdCcTtZA#7eG*C;y|tQ|ixK+>i>5cqaNO?)lC8#OXi~bh7@;iLkuy<5RMWZfwQ@q}V<-Bqhz>>txN1RBt3Qq5URGz(t2z#l`p3kx5-3iU5T9?Yo!kUe=O(#PZ!*#SAMp{A)T0jlHVBnuwSsC{um4#fn!v0w03hLrVKE;BdiXW_#}r7OEe(D!+_46J<DX+Wh)b_T*W;3<^lU5^9*&Oi#oWKD!NXzHAoE4Bgt~FwZ-+I2dd}ZXd(8$2r3l(>L68m)U*j#-SB_S$gVl&*BRQ(Xu{OGK2fG?sFXxcr$)ecz)mMgvufttKh__j(c`K*<ci%f>QT5HyqGAg;TGVl`Cm?E)k@1g<B^y)I;w5Izm_jYdv?v-)i;|$oljaaMh-}f{4ydkIGYiL;sWzchQ4Eq*HZfn^7W2jvN?9dqJU#<?CvPrlM6~Glc(8qYz8hrjiJqDP(?!?vD?RcNH-xPiw}F3*O!Ed2=UJz$>A-ky|A$(wnR|a_49g&8SO(b!Fg(1N%1lW2@S-bY2@lF;sYn(ViL*+>@`(=Dv<!wOL*kGFer<6bRf`pQ$w0-zI;%x;z||&_*_7bHHP;<wZ*30_XcrpBhTVhadUkQQ^ZI&$xq%Lqppgx>p_xrf!c~{kJgby?7fo2(=~R?bbNmL3J|zA@;Y5q~$o2vc4l0LhWJ>LVgQ5r+KJf*N2HARLSZat8n95UTqHMj)cu>MU3>HvwCLv%;$=KhvIYc;K`wou|`EPzKoPxLxWE_ofy{v2@7iDS=CT{|;II-s0L|&A@_km=0k7-a2)hZssu3Akss#1m<)wo0^B6w6pm&*b{a@b{?5Tn`x(p?KZ{`iui_k;M#<rk8?={z6`ow-8#^3O|jr#=$5rE8t(p!_-Z@B-F#$RF+=?#%c7AzezvM!F<FhKkN&_$HzAk|HG9JN%9lVn-6%k`|u=Xs9C9DZ6ydvZG7GgZ=+<PP~}-)itM9xyq0$=nh)Ql%As7d1?m8nBsdU-@IZ-?{Z9EIJb}@p3uBC3fs<K@#48VFwBy%+cH(x-p<Izk-bO*9xO^NMPVbiRN<{dc(-26ygv<~s82hcnsIiSwa(rar$Szv^6=VHq0-Vr>(b+7OGn&dX4D{e9rdiMST`NdSh=b?;4~5DRSZ)C*vJoHc+m-nftx8q6&wr-&}zgk)Hlyo9@jDrX*5t?=7cUuG(Qzw1Jr2mutLA@$p@F>EtrhTTmN+?A$wt09W6FF{0lbgiomMe2*Z=peAt%S-M`w0jsFTeZmv8K`xOGjGTlfyCE3FM{G%xS?f6=S=Ci>e#BEOOML=KYyub{>Z9(`6C=>xeYQ5d(nnb8lH^8jU*-ESO=L{K}NeN2o>JCqfiCE_>(pSf^?O)c-_pcI7-fcu*LrKS9X(gTR_L(-L&emnoZdOmV<wCvQQj()7La_4-?Uaa)uy;xv#UQ>TQ%aC#w|PqK*jXaz`7AMY7oSpL(n;+DbFf6)5_82U-TflZDaoUjOB60Z%=AGe+9y;x0gJDI*2skQsLyJ-;aejb?4viWM(^N|!rT$Zag9p0niYJlEN#$8zQ6?Y*Cn-}VrN{f%{f=!iGb!#T;7X__+T2Mh@NF;{5v%Q$E;Gq=g<tF*I=m;=I`0MG)26u%tCaJ_0cn0O|H=e@tTAB^kG|+rq`2PKQ<}^rBg)&jT;NlCXJVMd~Z62QcfTp@EmRp8zXHrf;&s5R827QG$h;r*x#-(0jqcOKubgY!5uy80sYMd0VW9vup^i(oh~~c`Iy}hfU%h3F}8F6w*UrOatV$Jmw`gt!Tg;-%=MomtbEKgludCRQEVH<SrD)YgtRhx$ru_HB7$VF)kfUGZpns*sP|<_JgS8SRjC1_E8lg@x3C3PN<Fn~dy7={dW>7Pja+B9Q%`L;8|M6t#d$h$zrsKlxmODUlz_DL@B}c!OgumV;-UC^!fN@`>}%}6KVZHIzu{O?WM`h5^l<mYS8>pO&0y>eeAzIAx#1&v`i0W~sJJTeG~dx(M-g!e#mng)P8sIVTJHw(VQ%F?A;X_yHYzsPs^$C{jZr&nzbG_%7ZWkq2#rojJREWyNu1&pD?L{LFd=@R>)v?M&s%5^_NZe?I^!QA<RHC3<NpY9X@@dZB&U1FE`SC|au+`PqJGZCC!P&UmKX*Rnj4*@M<C33x11MZh+O^JO5vv0X`yI&;no2Qt?n2~B&Q>=x}ToFY=Lk}u5Ka*=Dz3KiafFu4Jr@;2aJZ?_ZcDD&zY*rR2ZhS15YG=(GuK&sH*DAt#l9B0*Q2wL`S2Fx@GYbplDL1ipOIc=-7gjuQDwhh49JTSbr_&m9@|y-G<@yEoNbPk4Ypr_T}PWFA;}_vGZA6i&oEEi#z%GIf%}MDhqL`jOd5q-5>d5H3fLdVBKA4Al|OmG`V=)Vr>$3+xX~TlDQxsYb#{i>Y7}#9_wg_cu|G2NL6#*lbV}tH9n-)&4q;4_Xp>DGp=bs7G@1H-f~HM8de7Qa|-0Q#C-2jnlL+f(cmsYE%KrHaPH62<JNZBPLw#|$bq(>8|yoEY{gv9!Db2}8DE}ssYsv!iUV@0*mq;PjkiCDoPn=>PaJ>KbSi0pl6pV9A{G+EPK>7R3K5;)phHIUCUBKNffFLODtgl^q*c*E^x(>7RX`hLu*%Gxe4Mq{hrtlT*f+9!;KVq9?3RW>PEKA%iJP~14Z9=a^)!fdzg4?@VGvE)Z2rTIkHF3uK6DYV6D2ONHG$bEBROdlkX@WOlUFUCU=w0I=JQegDpqJAJGgaE#Xb?L$7G><QZpNCnHpPk^C*y6wwuwKZTIF>_@kNDm~_h1Y&+1LA!%bPO-yScHsj2MK|-H;?V#k6V8PMg9tMptd(7)dI>rv_UsH$jAPj<=F69IfY`jsSCCt%}{XzgT%X3$dowH2SrL+%BXU=Y}VtO{Cw5Q=7w;u5j;W6Oy6-!Y2-0Jf1Xtzin9wy<A{G%;miuo-i$FUK7Kq?A_+HXs4C&`=??k8RILZ;zluhJ^>8-dwSRncN14G+tpudzzt@nNDXBZ1?04(^+Quk#H=g5yRg!?OaA<#T_hOqYPBCpA=w^WM_5UwVxizAArLE^*@|4jMyF46gvqbu(=RXYvPpAjlSeHoAd(p2i0d;Q3tji%Zh}l$(kf{3fUK0{P-&5P%J{l>mES(W4C8XJuT2l`L3RA=M6gv_tHg7;D|^E$V40e<1$jx>!n5NIiK8{s|{969FRPOpoZs!8|oQ#xdYQ%CH?cpP5Bl+CAlVrz;@!EQp+1M-4eTf@vah7r>DmWDEy$NC&9uJ+kHy1m+gnZ=hW+3ZsHF7IMEq>>(RTMH2AhCYM}B2oS3KN$1npCug@yg^1KNbX$=$TXYFI?Jm}jTu6l+NAUab>XX{q;S!iyLJEsA2T+6q=t<Sq*3GVg1lZ<=al}*9l{DkuVM{?$6b0zr`oK7<^ya|xnWWW<O9ag{i5U(t6#sN4i{_>Nt%?Mz!M{H2R5;L;HrmsLc?&4K=lr*M%x3kG2y0LRzM~{dgvQ4cE<BUV&YFkZh^ZT$k;ei(yiTE5lr#XHi>PeA<z-~D@si_Jmf>J1)hNqsrsZW4wLFv^Nu!^$Q;$yI;1OL<Uy=m-#4JoO#Mb0?iFmz+tVl^Jdl;GrC+)>qSbV=Cpum>YBct~X#46cpN`a89M`b4Jevn$!>Q={~oC?Er^X?;^hJkO?Ya1GThvs9FfJLl{b{@y|7+3pmvkge4J($Y6>{dto-t&^6wG6(A^WUB_+5g+#BT@LjHREn?4pA@JU5o6R@x_QooD0oCWp@QSsj=ixXJ{0PqQS`WW_CTji#sxLk*9&I+tfVCrJMXo6G*CYQ%>@ZX5sl%jbNRL9Pf6|!z6=j#`tI4G2NCKTX?3i<uhrtKYr^c7E|nAzS2lw@;B60FtQLfPV$B6EBV9_jEM!<k`akFLExVIgI-1S)9YH|7vUnGGB?JD+9Um4GLC5iw!LR=j;&%LS!NR<re4Dx1w%mO)@Ab<B;f#~ku8ZV_D^TUBb-0I0IOt2HdNy(Kf-e>S#TF1sSWZnAcE8cLCCf>=oRhN>tSR$Ci&Vj{(T7=a#-8_8$m(O*zKhkQi>AMlvfTZKSvF3?c|toRQ8}EWJ^m3Zw#7qfMd^8#tDSb2hbE{$gPxwlM)4d)6goRz-wsZhydp#Wa5$;@2Z(stnrY7{jg6Rdw5%f4bg%g`;OY|zS9X&)^Os%y#UncX=_yCIru=9i#>-45*d&kCB>YQYKWcw&=6^Qpy88o_nZq>RA3~#EkUmJOP^TD@5NNys79YbRo4G{_j|Ngspo5gvYdWO4u6>*{a+IzhK;=_kITfaBFhOZ=&j?U27+ktzzF$@fi4@TUoUJ|hFUnXAJB>HC{d(BRc3$-S9P*_o0WY(><uo4NOjAau`}_`Wbz545OJI!w6j|eKHm+qpYyRvR!)#|PGZ1l!JaRFQksyzIRqNhN}^^B6#m{Knu;d!N`2+l4G`#?2TH#okTBTy_2Rcu$uLAJVz?(*@f>-weBxiK%<%aIdI|v<5r(?-MzEe8Z7|EifT&83fOd}-wJd!jF9_lYB9H`%sRVw1`a`J&LDXnj?Ojo7W-*01dqQQa^Jik;p8CzqJYCTRrHy=V(H@u|JjB0zN=724I2br3MNUKVBr<LxS)oJ5$(o$i)3;VrYeF5>#saukwoCi5O`ZI<nLlq+07z7EK@{25md9xG>h;t>NkR~m5FrG@QWY5TE#<aQ9`USjtzSlU+H8g>n6$fVOpy=+1YT%@$-Uh=)48`>*n_sMA($Kv3MSbVTrLHpIYYS>z~HS!bE5j7MJg8(WM^J$M1gmbik0e35Ge~GD2_~%9$d$QEaAikv!CX?IW6PWNzKVFKh%^LDG&h(Gif}8C2H_Be$AQnPf^3GbaB(oIZeECB1vUojs?LCTVuO^0PT>L6tU<sd2s4@I=LLgTpygG0O1rw-ANk?5QzrB4{<ggYuxRa4(-g3(M=)&(t@^lBtF8o`D3<~M3tfy$h%Ie#m&xlHdVKad+GCWEuDw=wsAT=?G@ePd8d$@iya&NQPE$mqY>?cXO(z@{fcMi`5~%ln-sNrxt&2(s+W)$XsZh>2NeZ;EMqmT=KQsl7BS7)u$_p{lxiwwkWi4nS1fAy#j)R@bcYd-;z^{H(fv3TotJq2ApB;X{rP`Gb5_d`nk@@KzR#zqGIeT@cFbSRZm1-QVJcV*LV#ixFNdKg#%ks`<zYvZqk3Q*7aSv*eJ-Y+Q;JE3D@V@hAo{ZkL>F@444b`k{+!OSuo0^w7UjTGS55Or6JjRNxaqFFwLSc|p3xZhCT;X!4~E@gd>04tJO~-MaDu8UBjJD&9DG3wM6_%hkFw<qXWm=@fj|{ZoNK@Z;%cWzMKT<&+DA16kEg*ke*5WHeV(^3xu+n*ss^a2DF--X^RtR2iF^iGbunJ_BZsU3<<F9NG@c&`RUPm_{Gc7;5^S}S5~T-<Xs^R4ZU+`X%u!uo36l*&!+k8K#l|B;3o`HYU(YOdwC56Fnvn_~ka^Pfv3z1JCQH!^T{Bqq(q3)`iOZozUj{X#D9eV*yVMufAr4l`C`p#*Uo##l1>+epYD&kXaGhV0@b}x5Tq;a2t=$6)MBJj=e`l&sV{@+y;QsMlt>PvKDTH|`D4TmaCNDArGO0|=G;E7NWXpq$9%K$}O@VrjOv7DiH7bqY*06D@#I*n^Cb7+sy{|}}P1VrEz5v7cm5$6PU@~456Y@do4+`{<i=W=w1gU`mK^<+WHW_#R9O%fmoy>xNRU4Vg9wxM+TbZD*2S4(e&CdM3oETgbm(ZEuL^oBCiv<`OsZc>VQbr$00ov>)N|hBTkYn_n`;A6)0!@&1fde;X3UXO;ffZ6RT_JT>#U~v@Z}&95pv8`T`WK?(EpTVfKI*9WQGAW^kw8?3nhS=ToQ6TATX<lza|*yQMOufqN*%#}LZD1O$|@i&=cs9ZQ&7Ib#Nyf^Cm*+m8JV{cRzwb(VN2~1MGq3&@fyR%uyy&G*80<F7IXypsv(O#LyVOw-$QxgdiIIAWO+{g$x4|ZcQ6%C{sBPil?iBRDZStjyDzXK%{%TQ@i3q)ctyBrS)jMgJ0Bv&yRHqf#%C#n=okEyVp!h5ajy~^;twr@aU6c%{TmI!(Zhu7N$`ssfRppH@=Z*Q34UNAInp(M1d+dYXt@~i+76uc-QnD{^PWHyZGr~8TTTz->jlBn<Y<zy#?=*L%Wr05<kOK57wo;PEC0XQ25c`nK^+0!ZG`pz4|ti)0jszsGvt37qVX8z37NqnaE+%>VDYzuz!0B_KM}h+9sI;L>>75#3#r}8RWm>F9_Nnf38Syw6W6tUHOu6KuEpzzH1%3&sYo<2%?&dl2ExUY`hW&x=D{S6BRzdM1^IHQ&MYP)<?zxVr7WsMFuU;C{%ipHl(ZG+(E1r2$~VK3ovgJ@qpKlB;%yZ+>Z3n(L^V1!-{=StU~i)dk;PQR^igIYslLY(voxtE4#rTfJ^}LO$m|t}uu4;ij)idB(=T0)yd6qVWe{6yiu67Zxk9^lpy3U>Qs8L2`bB2*=a?KDL-Vk9=Jik@`J%^s#8fgUV|n*mj%Is0^+8oas$TXprS7Ur@gw}Uxte3_p21NiyFm$PdrRHx81wsWevsS|BN%bFaqyMl+dN!9pxW6qLQgi!ZlRsQ428H+qRf&V4$*;ThYp3tgIlDGAtGYFXH|e8r2{kMBYQQ7L@H8J2l?%ewZPe=xYJCLQh1D&M-p(>w&8IiB<Je`nkU-LhoX%PcD*N297t6{sT*HJc1Km!r6f@VFJj8O>kd#VmCr>=$z2Bg^7n}m)(L|Ot_Efsfp;wDAY3WMqJ@SyFU!8Xgvot{^AX<=u6w{qHSheCU$FTJKgaDh`~MV6?{Vxk`1=t)76!enTmn4>O=*Uf(f)*|mDZQ(x24Yu59%HorN^fd8&w2%7i5!Et8;N9GEhDLd!5yy{CabC1p~)q&W<?VQ);$I+e9)ofU8t-RB*qw!%dQeX1qDrsccQg5($(41xlcMOJ$0_p=vQ_O9uw+A~RxK{ONZrgpge6NH789{%W<gq0CF)Sj5zC#$cK^5pml5PQYZARX=&opU$xTDqV?nA-yz9%$0;TXPO&5G~(d{IUf9aePeeN?(jZ*qR#C1bfjk<Bb94CJ58#=thhveC*m-rWZh@8rdapY>d0aryQP1;*4~cyEuiD#?!_YCZGBx-HwgM|pABF~9bDi}WQ2v=*k^rlIv%yjQcubh2-qtc!oR~L%VHc=E^o;ZxlkOI2)M770M(HpTATmr7=fC{#BtVf_Tnp<c?KEMkUJ@~ysRR&^ztSy-A;qu*LH-kI4$ziuZQerE4KIucAsSllkZ$JD}f=<umwpIFWzTg0UEbG>%wV9FXy$^@bwI#!CtSo3@gd9@mFXJV=J<?P!p6%+GrCcYGCk;{}{$s5_lkRc}{Q7O(U$66N=^j<{%(WLYfw<pcLOh`e=;owVuH6^@^J(N$Dq;(J@3qDdi2YTs@+EV%v$MT$rQ+0kxRGefpuWd=5lSZcmbGVG>D&N<d1fy&YasIZZkpoG|9&y@p6{Yl=tNCcSQnfq`g25eRYm7gxXVfm4<#iL410>YZ7cH})hEgRauD4T8XFLot>($&6?kz4i#Qy|FA;i7yH!(Fcv*W(v5~)FNY|To{$eZRk7|p=Gdk*K*TGm7<v6e=ql#A?jN(Wgg*~5D=%AY3HxW)MXsJ;DJ*WJw;zxqCE`d`_?q;+mpI?mP}51W*8)>&~Z4zG8L+83kDy!fojfQs5=BuSRPZ9<n-bi#hDh0ueC&k$K;(uTrgo>eJf75N#j^P$2SSY0?7G3wwJdYpd3Pt8hK_E7QVEmF1BU!@J)jY*yAHLX9O^H%sP7@?u3A;B5Z`5p}}OGv0JO2wqWlo$*?i!Cg2t4N*+dBBLVA#q;R0IWwyh`3yLem3Bpg4N5<!)E*faG^$p+x;XATJP`1pkw~1=NV@ctH^s71H7iV00q~|hIB;N@Ggi@X+rkX14C84|+)1}hh)Rqt`^_r;)ny*Y64QZ$~$!5Yoee+NO#GaO-fI8I3O|Sypj0+I>x6<26u*Nde$*?;_oI2{7)GU4>l+W1RX?*Y*3?%0Y-TgM)6|#Hbi6sp}-A%{jyHCO`576)l68zkaAjVRiyu0f-{fsA!Bl5YY5p3lbi#wl;JYj4YqoE?h@H6m@<nF8?tvHPIDOK1-xb9&(?SO>a6!WAj{xm?pu4c%3oi-2U<LNBiC4MnJEi#>2oz7_UcXAmj{QIFvxR4aWzdFlngT|;B3Q4C_wzS1hU$`5I83fPRGAt}s4hc=+c^`zG+}3m_^2mnCchmC`#Fh*UIS(cSkxD%QeZm$Go0}Dvb^ad?iksCsf>lq!ynz{jc6)1Bz<2R;oup_NKLDaGmT<}~iD@~r_UvLgrAHNXjLtltelbU#E;^u!J3-pCCLr<`JaSB5uZm}epfzY?mc^lt4OG_j$R|@3WiJIT1={UdX~E!6oDg|<Cpa0R&;|k+H@LO~FoRoe75@^vb2MzwV~l1Q=bROL9ay0+N9FVo5rs$wME`(;7Io0XoTGaA=XzL66qS_c>v<kFgy&d*E6YHTF(vUH`kVjI{~&F$M!CB=ZNks+vt=m`3G5#o3lh_}z0||ESj&$V&DCT{Rmj@a7wpBnWhlkWTEe*b9)<aWcw?6UB0Yj;j0~U#_A8ALvvEq+^umcux~}uZVRVA84DUQ;n>97K4YQ3ZeqasTYM9l9{>fJ8naqPEjtyDebUn&}u!Y+c_))s9f$Oj^hpkmziK&yph?z>1+-XbB>=d<nqTPDH1E7wY>~f#@(Opi3$Ox!1L|QI9><@4wwYG#-9V5^LVu1COT!t>?lXby)N?&5+H~v$@V<IKPSpee+LoS{l0hZM|tNSaK)<edPLG)QF1;l!2NEB{(_gYs2i0n1UE{C}lbU;x{H~9dmp08W2hd)ueUBC8MMa!6z-$%wVySv9C*Pp%pQr7?li@@(OeQKp#)ha@M)4ZL?Zg(6Tp{!0}2<PgoIz^@U$T76rPm0YDWI6NeUb(OTE)=)HV3!c10ho5e^hBqo!u;B(+Y)9UHlD%x=egpaFX-&Vj>jAi4P?m83)$JmkUPVBLiQ_<N-Oh0#z4iLfC9SCR%1H^2tz&DGlGPMA;=J}^*tu|0)iqNm$=ikrDwLkrXUEAcOKq4qRs}XWoqGVGROPJ)2S+eXj@JJb<GKXhdZG!nv6+~Bc1Nj+VP|FbTL;=H-rNI@L~fiVm;1RdghB1*;(dl&(QnpjJig-OL!hs?!5C{K+UjEfLKpz?kg00lfYybJ>eDF`ur$W$Ja@lYzPLRkYsGNHW6qorC!~E$P(5KW71LlN>^m!P=H@f^YAsctA=8uMVjva#kwUYfU&`lg7_{LuP|*DAqwRVR?8mlw&dFKEHl`c(#bND0mX@UY<@G*;o2Ok90m}X4)~uQBm}Xry#qM?1Imq+h!U9}P}&~+%@i<OHk}ks|E?qJdtvG;Nw~*~0_u^AzzhQ1?9C0;T>qoGJzPRsUGJelmJ+pNxm5}7ZnZ4KLs_tFqPg@a=>~VUe+EpW-5oS@)@0n+F#2=>HwqCJ7C|ivh93-?Z6toxZJ}q+y#IdsKVcmKR{QMla5@4$qJ)!SI#$u<RX-oXmi5Kr&Xy;b#<h3Uu(QB_ZjTF-_lJNLGM8gf!?5XWfjy$NhNnp01UNXDbe;+JDt%^xs}^+L`Mu;&wrba*K7JQbtB)Jw7*Q&m2;}QhKh6mg2S7Ot>CBfM?I-?zEjr1uIh=T;rq`2l%rl%%ik$lR%G>vgsN3aDENmE=q@f-K#Fq+y#<A%)7Ng8p`=Q?R9A$|6Xxjr?FAsQ$`$_?Bue7mN{mWP+NKfs?<@O0P;U(i6HIm$i*Pl7C@NIml72_gJ2zib_3~{J;WRNou<&a0X(S^#x6+>RdNDgZ&YfgDyxDKO8We5is*<m;l<F+4XJS@soUaMV3TzWq>m%#ue7@tMfe%J7n_oKZ#&@C@h-r(TO)|iyvx^oaZ;k9zkL+=hvfjso0N1^aoyp)2Gx2efH(69WRh_e}88)akTFrVpgJt^2MXxS?HHRRCK*F(yO9Z9T181@D=0E1^eoIn>L#cR8%4#Eh(Ej(#LiX(VAUyLU>D6|5_EGXS1PPXZLH0_nXu+`5D69Ygr`QA&j7b_+zhVFEEG1hfS_4#l1VNKt8dlyp|#qY1fLOEJl5Ud(&f?gX<E0N>n(dNlQ;A^2q4a9>(XEvgCNc^IRo^+jiWk>zo7rVZQXf$d>`nxhx5rPBIBP)h48BrnTKCUoan4-ITMW&$)P0fGsdqiv)<j^d|8oMsnG}I;Aq4Mgbg-M*^AI=V2ZSAnlfTgGv>;gdR_S8gizZ14I$ib9;E6r-TP+MvC76RPJ++9won^M#<CsYrP{|D|8CE0frXgHcl1bYILJxN36+aur+8(ns%_BSvX)1-5;KLk(u2P)vwZi9*%MzluId@ug-<e*(d#_BWvLp4}om9Re4BtN({2CBTGx#d@L5Q`4D3e;ch^Rf4H2B%e-n=66)-@}a%RPfFs<Ieq+xCQxfhq)$vONsI4i7T-#i6LbWu^`l7(eK@MV^xp<d@@{UjD4&@9*c_$F&gCx4JF|Ti*rrMg<)57Tuz@zyonqrg#V)oMFe_OxjuC5#<v}E41RX=w&p=3H)Ke+3)6RCln3KH8-b!4ncD|mjz^|ydE<(>R)RiI;Sal#WbRc@rxj-zEVN*qBqC{|504k5%xA{U!3fv==&x$)f@-Y{s?EjsxKXaF_vlE?_DZqfHetjHOJXS&m%}8)v`auXOJ8O<W(uC|cyej;_!tasgL=qXDL721R601m<~kuVfkOEpEM?DSElIKgxrjq0Xc-f5T5F!^Ji*B~d%gPq_5Y9lzy9r2=QD7%6S)V89mq|19`>-ceiQ|6G;#4DB3)zC4b*qU{3LC85R1kJAxTQRl-XX840ol+<2xr_Fsii-b45I}+{OY=&s{_XKa4A&NER@;HrO-_8w7-gPric!y|kBLxNc>9-fI0c2+Q)GjBMTs+@`wEclACCB|?OX1_&6WE-kX16V>l46APxr4hRzN8?Brxz!*Ku2jXvgI2_SjN)F2l?<9<F6cjZ}*LN6!>~OTU)b6j)7wdEatOmZ>f^?Y3Rf)qIQ)f`fb(K+D^TLI`k}~nTWzh9R3BiOL?E?4GZ^Z^`>ImSSVbdO)neN@?(ap>A5yhLAcKU=xY%<>X_gfB1;cD*bm7Pg&fPcedH=NewPE%QPvQ~4@5X-SKBf6$(D04F}9^+h&C0UW-1gHo~?`u0gEv>GDvk{jbY8Pk}%VWAIV$Dm}>4G4Wm$N!->4x$H;>>tl7xD2*c@9c0BDCs|dG)pyq(LRSm4bN+ieYs7@;Q>KC2~t0X)KtRyLx*=_}efDZyD<&a;_u^;e_D~_>;fOmuTtCqa+3*%?`I<(U_)L{tK(p*A{m+@yHaBUg}J>Wz;VqH+DHJN(*5XdS%3XIFRHB7hJ;FxFn1Sl4<Z8rWr5<HlFaTtIF{Dt(6LtvS@Uo6=fM#8t(!wt}{|q09c&HQ~C^#tuB4U`r;1VGB^#`phN`2j?f^+9(r?<H}**O>qEOMm;NQXwg7ETI(>|qTKlN7R}o}%+&Q6~fjM;+E}VcnutX$uAie)hIzh=(@Y5gi^jx_rem@c#kPu6TbI}FtNP_4q(qMsBq6O*#(FFu_(P`4`iXSw=XdfniNieaDe?VQq<_7DRs>FCrEsA*!u?706&4k$h4fHn_G|d)p?OJrtsa4+Ww$QbfFdy`avaQpTh1?+E#m+To1Q1MjE%_lPEeW30stKjtHKWDQ9P%gy9Q5XaHg)FjKqVsDsIy*{o(N-m+gw4b9=LG-InVqd{-tdKPlS4501s9z)G9VeodJZ6fx66-3`N%_ZS3~=I($R@Xu#MO5whQBs$S)^+}`3ZXUCeRAebo2rvKVmFB!W;)L1%-4;QGFGhmxDbRhzNR0t*hi%A=rc`(`Rhozb;bT>tDI1}_o(ZtBU)EhBvY#QulZ*;y?Y<aPPeCC648(DClKryrfE}`EMVLycW-EK)v0l_j7BK{Gko7!6_uC**a{J|-NeLSrCMG@ygu+b;uXR|qc{1{v@sO~j}o-~oWO9cz0Tag<#Cz!&&8Juk++5$HP#p(x^$_PB*n<hYi58BTh;$T&jhFo8o4u+Zc_<udBxMDijH(wN@Ji)tKu!-WObi(85Fv%b#3n{}xvifN&V9h2&$S#O8zP|0hjaTY^Oa8Zv+g`^3*r)5(W!Tj4A1_5Ye;k@X0?V(#Qsi!+qRCXwtH2V>x4kf^;?;Z}V5p#PNKg0`&a-_&aLA>&1z_?JNv$jNuYNXFb{Ex+j)**1jbi~gO~cX#_CYJ;qd=t30ad148c3##fmWe!N^ad_`<joDO075-H^fGi=#Nq4%g2{iL`)>m|EN;G*A1x_ocl<<oRhaTX&ASqFR#bsn)7Y4f_b3%(%_-~_3bW)iueblcVco&r#R<5jEEYX(rTRL&DdWfC!p^<ND6j(W3V^i{*tfB84aeR53#DxS1z&Vb3Sv-g6ffH#In1-eP}MiHJi|~>4Mha)1r+Y;%}Kw@nV<l9YynI%7IdNdq@7Jvi^qJ1WCWA{BhEUMb5_pofMS8C}l#1Qy3u*p;*<&9(%M@i=3?7pub7#3e2{bYMhrnHp-Gtq!-roCb?ARY&o|wJ$qFe612$ZS|{(tU!otqk;?nqMPx%<1EwYtL`AmqpITGqP|VRbQ4~Z5H=|EK#aA0dFDVUPS>}N|Td-q&ETW(8=u#o|%a6-t&q|7yf?$ypqtvJk`(s|tPbLVvGfsu-S$yY|nnLGadK7jI0E?%?QUkZ~!1s_Lc=P6iZL08pG5Vi{q)h6jVXLu6UGuFyv1k8dvI_ZhNxFj$b<*Bk)w!53e@eB5sqW_kMJ4Js{X{j8101BOZV?@lW!^|yaImQM$UZ)F>jC`r)V0p=n38ihjQ%01l<aTWK&bEX;yZzb&N|doULf~2CvqH!UMrJth?Z5eu}pG5FFrEO=wXIJ6jhTM&tLjbO|86jo#LCi<q5-o8b}BRX8~F|3;L$yBr$Qf;;q8E!Zc|vnyaIU1bQI*#$`)DI^M4S0M|L1J;$KLqtTi?*bon+wfTsr05<NMm@3mVsglu4m+v9i(1;I5oYM|iVi@y1P`YEL@doH<9AWj>257E_7TRTq0FTUxcqt{=(Xo)6A@gEs6_gXlJj_~d5DXqu057NQY<>3>z~N9EJ#PXotL94W^QIG<yl};!nCmpB6d&sLo5Y!P<+Qmu=ElGr`~ZjITq;|YsbM31ktszdn-jka>Cc{wN8A=ph6h66S)AO0M}CfT(a$xkVPMp%WpM~2km~!t%4)7~v^gli)-SrTR5cWsNXDeYmz`^&JDjD3n3b0edKoQ^buGCXu37<^*XLB3q<zs0(NEBnlSiy=f2?po#g%~7*Y=QjPnV53R7aiI<_2Uv1LGVN(w(+{hArGwx+87`DZOAB!!Thf80^@ZTvPt410ttAw!(hoRwY?<jwh6LDF8|gX3<H4F&L0z93Y{vT09L~e!jIn14YGx>jOE@lKmtV8?3kYo~~dCKK4~=LODEi1dg4;urBNMCK|fKb-6gsN!wl+P_Bv$4%t{jtnYuPe)Kxd=m6OS75n@=*g=(QuItYT<;HXR8G$52L(+puTrO(a4D$&(LzMSE<pAfU^vUO@BT++y?pS;yekgDy3UC4g6Qg%C_<6MaA@(lrvyOy7Dond`P_bKpuIE|Fmujnb3ThA`{@_<?)oWF++k{D~?Dp6e(*%^~EP@5NLcI{MA=F$Bap5>;w0F+LM}lLppSHQLiQ#QcU3UUxY}+n!Sbk(q%PC=?R)m&w0$*pU85s}Rl<B4b*v5smPlDl)$Os|MPhF|Ozq;&BMOL2RJKj_>^hyXRu?IIZ#f{rpHkQEtQ<2X_Jg&bgS%hoE>!}I#>Bl5;2o8IQ>du^;%`*w6lrw%!ND##=VRJVh(eS$RG_-}<GWaZ%JgC9TvMhO%p(OhI;GtL=eA5Rio{~X?0ir(OWOWwJ$hiF@qQggR$@l1}0%E%6xJjzubU$@Urh9;a2A!bx4?lc^+ah3iw2T@Y?!1ixRfF~&V`$oN?V`b7DM<QWfkYG`{z+pJECdGWdIx+EIp-ZL(hD+<27^+w?|^t-NU*8c1;Gmp<p5y*R96(g@XVrG1GrZUKDhlr-gF)Hq4c1Tb;IkS14O5_Ca595?GpUzZ}_SJ1Z|}ND3k0s1LW47S$+M@RdHAfAIm&$sEYSF;UK0dvEl-MIxY?hY_KR}K;husCa&>qz>H98lqr-U4Paa8fTsPnoA1{HVj}~0>b?&S36L><5NP05s=Q1qnBiLB`&_Ji3V2?OEjTu+fdPUd)0R*v!C9G`bw#h}FklTr6u15lEUh>J8o6rB@8D3d101n#;&F`p{%73<f@%}jH&Ha+$=Rl!<6o6#i3zE|<IA!wV@Id4O%9-!<hxj7RbN?u8B@X=L%JmON@$uvWH8#r5DW#Q9(%30EPgOaOQ&qwyv%&D%7eEq)b@QSVde-W4Mm$lX{c=+kksVroEG7?p2nhzy90ZR){q~S!1OFty%JC|(R-${(?kwERYB^uQH}8FP4I{tori>TFQtfQok-dMIW}2apIN))lCMrcsh*>Enrj=kt#JZ{yZ<o(2}K7mFB-wwW&wwUeJU3`<-H7xXcj+;WiEU^f)2kYkh=H^H=(Eg(vLL%i-9;L2X{aSt{h4lJ*xc<j3_8vNe3i!`k!aB_m|3mScJE+pX<w0CfO@#H#y}P%*<i*oYI+5W(1B#wVhM)H$&o$$k>)5_;w_VjW-q;Lh(sSyT1@V#r`q_rnjdnS}#$&+P{X|!mS*V1UCcc$L@_7%e=YAC^vH>>JF1uY*3m{<~ql&imkVBgl*-pqOM1BYD`#MOnR!vPYij-sJ@O$rIE2;Jl(#tu<OM-4NhQ$`sm_z{#W2CKE!k^?u->7fJZM_L6tod6aap1*qmqu%;hpfdeZ(NjP!>_HGR9D_u8I+JTe1B=r_(h&EYfszD6Mua~aV2M&n><bdDa1=~?39Zwmu03fA%-R^v&rOh^PJ%Iu*^K>k^~&Z6oej~;XKGnCPN=a~5lIF$kCG1p}2>KSrd3Q3qafrn)J#cO&zfn4GkiV2iXFfCM!UuLrs6u-Q~L!jCg466V<wcpbK`01tP;O$d1(vX`A4=g5k0U7#rYUE9#;;=yP<z@<UHl-Z`;M!p-?o(XB*hwJ~)xzWva5XU+cKq<nApQ!4VK@rz<eIWyO6SE;LK36svH4wO2EN!ytcIiGHjs|<YdBdacQ4k`OhV9_#B?1KS72n;Lq#NFE?WUq=(HyyTzB{!uZ^8x8Ef?n3pw51gXsMosF{o1M+*p}w+*I^-hhB=!%xfK|1&;xQm9c0Y_Z1;laX%-Pv!$*1f4(#l%oIGu#v(*+POq;BEA-cJ;B;w&53r)JeR<i8aS`5f0k(E=wiE3oOD2SOUniAjjJ`iqFWy_ATSSz1D4qXog`?_>ET$^M9}xR8=_Ovs>X*4Y0SyDD#ESM(KN2Vt*0b_rI<{@%0?dz6_%zLx`BD~-3D=O-23Wgq2l17Mxg>h7pRXu#NUjp$J_7F8EO-)YaR_X002fY;Pn&nbZg~(WU))9V7B_o8$FY?8Z9ArPzuBoIl~@I6Xp&)nG#V-`18YfFbc7vzhEHbxPk2wvvb}`$5;Sms`0?$D0JF53$|`YY?1$%GpGO9i(0#Vy6-D*7Jv>>r})y`5jDkRGQ<(!h90D^=-Vd8P@qqX1|4eZNo4sK&ZmI(1ju`|7AuX%^9iQ$>i`qPv9%;1%sW70N)3bh#6Fz5B6|}~Gy&+t^T!?QS$kvb4pmiemuo+OV?F1xQwGJI*O*GdL?OwLLm<|wAO~(hc80`Y-*?<Ou80YJu2LCl6bZEm9nRW}aWGmZ<l5W5nJi=JSbyyBx!GLaEL(;_IJ=0qBx27=C$x<0tWpGy9y%!*U^qp#8GQm5x6^GHS$9^l)P(0&m|jka3xlZP8Itx1Yr_v_2ax^NK%f4_rv_+7Dc^9Sg}o$&VR<)Mo@({%2UIhf1VB%~C*c~0g$LC<4jgw9-AqiD;-lx(tfmmn?f<etF}FwHfsFYwOc4YX;PZ1rrr2{!Dd7xl?eT#Az%sffkUA=`dB};gB*rjS_9FBEac58R12I*V6d0~zr?)9@FGLVp77;`y)vw=Y#9MgVWHzyhVM<Jo5wXZ57pMqOShdcHM#~{39W^7w<<svcJiEk&Ye8x?Qy|hc%=XP&S@(~wt$m0MkfD!iEfx2N{>A?tR81dXfOevdQDW3W-q7%TE_0%cHRu&<ox{vOQuZ)b{-+faJV*$%ORlZH^I4hMmj%l!6WFPxD-vN>FTzyJLTYz&W9l1U6&lzgM^WiEp~fIsQ0eSEj~I9>Rph>3mQli{OctAlu(A|;m~B{;`qX7Im}aWyLdNoXXGr$K49WLPm2hMIrTl&@pJ(By>By>r0H2T%PL$OjiTWT}?vMl_^dalMy@r4RRXoE2=A8g!#6y8^aIv5orG0PtIQ@zTs&PTC;r$pBmvU9$<S8<D{lg`}bqogcpPi{{bD*ue7fP`iYlsP^?`7o!Aw@k!Jcs^3WPZ@5>kgqHL%xT;6*N0?G>M+79$yf0f!|}nUt$yB=Sv=_5F!+}D3<dSD*9Ayn}Gjedn+5TU?{SMpJic?3K7uElvM1hD?GnZDbS>dY?T6?>392CuwR8jA->l&HmHbi{@ztRg_$#(ne(&NQr@0Gzr5f4E;SR3euGaMCm7_iFUkuE^loSn+63==J}&|QW(<8&V8v!3jtFE2&XNgnuvq`872W`|l??f77Vs$2`5vs4eiHAEd-J7^uPWQkLSMTl00NZV^r{9j^dO&(7Jp*>^*kv~qSR<^5HuInd<Mv35rzW<fEJ`BA9V8*Vy4~iD~i2Ly$lVQ1!RumX};ZggQtJEyt`NcZ0zPr0@Xv{%Y9>U@uc!bg+J*XhZ74)Y20w+rDJ{bC7OphS{^=yR1Sj&cF4y+smNQ=EKzUiS)U&T$ghI={Q6zkO%2cuhP=J)DQ#QdL6i@?CRoK?r2rht3%(sO?Fq*sCv>S7%B25Ab4J8%hhMQ=a4+fo6j6)N;XWF#ek;34(m1eIU~dXDq-QB2O*Q+lMoCVz#0~Pv!FGcha6HW-kWpe8tKV8TaR}ezP;)-Cm(#6Jl*OkL#=M40tVX54_2gq4TrK@NiAfC@GFo>M8{(3;5K#fudIK6R><mP^s0TrM3k$to%WBV3h)UF}wvxWrdWj6fmL*ERr+#F=zDtfN0Y|mGb9vPSz;{eYAJlbLb3oLQ%@q92-I81v7AJK7mVKp!WxqHusKFQ_@6bC}0-g*$4DmCpbA_IjVbPX0s#l}nQ0De^6;r|pDHXRMz!e>{J5qErTtIV<fPGNl8&K8>w#^%&$E)Ebuboro_9=~{BBt~&-rPT<fCj-1!A@!SRep*nnS*$#&k$nn^xn9vn?45&o5*=b2zcEs&(4;C>r862uLS`4xA|-m>gT+gTz2YZiK>)9^0ukR4%6tdIOD;()R-@Tl$}c#&c1)t{1*lNzizKV3&hC~a6UGWccxaSRLN$k6G#&aglh4qz!EQUX0HW>uj!LA<Pm7P7(Sh!rc;Kv12b=b8N@aY%#E}42g_dM6-c>M>|;~SLgAEMKn|?h4NSO_u<xH*igng$Y^2oWhEciF(_^_Efc$^Lidj_ol?w|7V_a{y8qa0i_5rY><qk_K4q*bt*AYMvm<=C18NHeQ1ptuL$-@SriT#0QMJe<{5#K4m;fjTA2PIBr*uvVq-t<NU^L*c80Ay`R4YrrUsdm5*LTlhGxIw9BNhN)zh@nVWCFuURksC6cloJ)d4kJ>9t|hkF^dh?wzLq#!{YXPAC!sQ^tHjJuN#P=CbaG3_oJR(NB}cGCVK`ynKsPfE)7C<jg6h)Rbg0Sa@rT{Fk7L~9fz;-{G)J<xAqFp{Hv*0Wpw?jcb;1;E4TBQvqftnPTEx*QB{3j|D4kGjFf~*%s3u`3F~#f4ZLYaXB#1UERUsNZnw_hBDJ@?i%OeIm1<|HnGTEh|`ooy?)bw`22-&%CqzJH*l`n-hCnoPeNNx>!$b9(>SUD#z%<M>Y-^w&()jF!OA?q(_^kvT^ZkBF%{usHxY~K{5&GsAgX#W|{QmO6)_00Zoys-Rrugfa9oT0?lOp%#auxTeB7TDy<;efh0VKweTByAuMKe=!6Gk@UZ)s6#kIIw5|Dt`*VJ3uaDC|z-*V>UQy_EH<!$27?%%LTIpBV(Tv4s-l*I<56tQpU8x+vNBdx_#I>bPmFczkAHKTAd&;D65LHdXXeb$EF&y$z(nP7XQ=EaK6LtTy+f#Gjbu)F<LejQw}!elxQ1zkz#4JUi+}LvnCl^3DyF$%u<Zish-9*Wn0U`$}7nO_^7$yO60bcOpCLYPF$0Xjmr?CR&0U{CKm2zCg^t0R#}WxUdgOiL)lRMDE?}fsWj(Lqb(Q3rkcS?+?4(zY&*F33H}r3b{g}GqM+n(9gLRYa7Y|#ehmn{d#4n6{J0LKa{xN0{nee)WK=0k`+%$cT=qdGO4B$KPV+AT2Vg_+F1TAi=H0q4gR_Q{Qfm!v(tnNZaTIo%h)_*%I}}*usv;c;6YWDg>JMe*iJj7{8BJ1>V++8NgQ{inSx0gg?Mtz9s`sz{*WrTblO<-9kDPR|J!i$WmlR(C_6*81sxm_po^ay+MDy-Qv3cW3T@t8*n2$`~N8}kXrP%(yap=Bjgt|5SrnuQGl()Zv9K3%Q`0(piot`rSD{;ZvnH_;923iw@#DR%)xws2Pgo)I;a)2<<>b|I(XaWH|(?s|T0}*oHF;n~=hvbp`Zdes+cUsPq78Y_<hSl9L9BQWx=K&|ExQy8}>-41E!i-~Zbk*J<^58{c;ecE8x0lV}omYC;?dM#zKMkqJO$mp;cB?gf=SWZayk1ReAfGx=Y-UjpYzKBvlm<Mk@Ozp>*0l1*wCXNX`s6e4YBYOC<2{y>|GqW#mIT4W9m4m<3wEMlGBw%wGm{xNIx`uNqcZmU@0@OG@^g#k%9ev>z&U4*Z@hCUjNm+{=`39V2na-Ugq%0-ER6%5JrED+`G9(P66gV?a7+R6&1(tk7QhUbV&r6uX0J8ZUR1k6WDTPe&EH`CRRKWd34A&ejN6e0O*M`!Fi8*J?-$NfGKHt;f&V^U-p5LhMj+-ffv=Q{L*IskTu7H30I;*(F%>s+_`D<cc!#+qc)>`D-W~>Xezk?`!SF0mul)fW@>HrLKB{>NNmpQ)D<+1}^Vf|_0e}RmrV=~fMJ<Pz>2%aNalbU`&=!UuDr+n>$GxYC4{LB;#^VxLpm+(M(mtB^SIo%lXsLy|TPLq^dOgcjZL6PbvK;7{Ok9q{5@Vgn328-fuXu64O3O!IbZPtAMoi{@_Pj*NCEof>vHo=wbXcNsy#mVBe9&5nK5e~K4exX@ROt0iSgf-3)cdIVS>X!;mBBsuRF4pmORxM!LN0mgIBX5P%)!wd6swdAVeHEYZ%IYNWGNGj3A&SY>Z&=DYdq9ITEuFs6XB#yCdIHb!)9bRSJNl5`_@)-^6a;cEn`aS6kqoAdJyX1V+qt<K3yr7k-wo4NQb{H1cw~*AZEwwg2T!+&Qiew4D%nWQ>q^T5V**(|An25o(i1fvnL8*K+BOI`P$<e#{p+Hi{(c1E!Pt0P}Cv~@e8JlwD%o&xa?hM{>eK*zSWV%PhtF3Li;;e)%B&rJCbnlhCE;c<d79?kN9FEdy86B<k3-54HWY)&gx)SD}Ck2yb9FoOW(z8AOH6#gXtk^$+7WkA!PJ!Mkb+hF|dcI<33yu7nmpUq4sYb<kui4^?<TJ2KSIET%+GssaY|WtoZ~)<QqHK4YaK)c;`#OX0N+~Nc7xE=dEfdN9JDq>2lj70IXo~atV9skXGy#9k5cp1c{e9Fq3Izx-GsX7avGf=jcvtpiWBFFzRISQ7xpS<DUuHRMJ8aCI$Nt)o-cYF-V0y<FG+$+_2+SOLS|`wZ0~#nxw{i_h9T)glZh;0V{&u`1Z#EnQl#D)l@xudD1OZ0m)Q!)q|g;%5r@W=2>Y$>aU6jNr$<G5SFnJ!`#^(5%K@RiXLyr1Eij_{Oh}^<;?sG)l}2lTE%ubdBp|pTR|$r(b<=F(jQG4Mq9=oar05MuB_P-Ks@}S!Wn7<rtWKortB+mfOP$GFOhn`1x<Wq(c3}n8^2CLV-^coOiT_A!Cq!KRCXp}28YzsV1Qq04=x{PEl7G+Nh*{($;f^TqAwQoJgElnfT3pyqgP*sa(HE-RQ0f}*b6-xEFVSm-QF(EyY7VhzdN^t+$cl}nVQ$=NLo;m@r}@M^Hc}7(%5iDixFOoGge5?lJW<K-}+i@xa9!Bk{gk@qEq;KfHYdP?~8(8(>(D^zKE-gW-I{jOZ90Ln$130f{AP-uNbn77$7rnDc3I#JZ7yEd>Wp!E9cmbR??Qo{%TH6+sIA7V6F#*Er{5j@K{Yy?|JeF&#Xl6rbJTMAUXaSir<n!91tDF-zAY9CCI?}kFh8f<O}fKbHv5-3K~x{H6epzhBdh(73VFHyK%A4*kp)9^0K4)?gY3>7d*eF1*kd7Od#Z><1JjHlLDolQ}}?q0iM_V&JVU|r3Je-1~Gt55cN>*Va5j$DxnM3VqMyVOkS1bXz;*+qA`RjIQ($8Qtc($UFw-^bzT<#9sAu6SMVbh$Nn)~a}53>zi**xFyN<{n;9s#y(*u{u8ZD_NkM4mPKEE<A)Ui`7T^d~Dxu){z&QNFS(85ASKkL|p1R92L9t%8gsmvESdQRv6MaF6H130Yd40@)6*jUZ@?=mIPc-v3QikNFP1~iEww8gn;912INrffi1t@+Q21RgRRxR0o^!q(%4R9vla+fg9kB9%!{L*RF{STHuANo!Wpb(Wqo!3=C@xo;nwhok$`PzEZvvo(k)!Y$XqWco!;w6T*_y<Y?rH`{K3McjD8Pr%}1i;Z~l+Kab3-y<etZ#H*TRQdU+31UYFXdE6QCHbknV4$N3uI#QiXKY@*Xhwf2S=l02Ylg+Qtxg`(39WrpDv$`_smDSTk{d41~y@bV#wIsy0Ji#!oUmG^<VLZa<BGF+4MQm0KM`Wfi1}i;Uz*!sWhSlV}J`W({`pKU;MV<m${%JdM+nSYHX0kVb~~2AWh+&|0jq>7QmC_$=j^Rs<@E`k9JLd^F=@)jXM6puDg|(`K#GQ9X&s6rO}&^Knv>NWNzq?CHkHi8S;}n&7*VehaXa~#jCiSjuQI*)3-S^`dy^{ZPA+e3#VAXKY6K`+o?=&E0*c&W0(FfzXCGWc+TcP3kssu(>B;)M5pX6)v}%Ek@0SQY%j1Y_}8R#$#*ron0f_0?277g$%xgDZ6`fE%ZLflgS`<&tjI1%m>~<|WP0DFY8+~+AR(kM-f||!`rT-Vfp7^k7+^!S?E&Mrky2DiLL7`BY};hMAH-qD6{tz9cERXaNMde*qEU|JIA2C?6}&O9*7bs0)~r9J9lOsDl5#xrl+#bp(UCRBO2OUj<&D~a29+hY`mc2R_(KM1wAdR1s%y+RvS+YO<zPGkW!oRUk?4pnqp6%*72r(eRC1`=UMRy3^3kO{@W!IuTIG<o+xM_UGG%|rkWfFq<n%unhB^XTe}yZ$rftbMf_84X+S_YUtBKVhs^bpThUsQCnHOEPcRmv|8!EM3Z*?ob)_ZLlszuZFrE7#RL7V(=Dk2}BWYd;Mf$%r)fL_T|yg^#{d5}h!LAojhxv>s9PZlVU{kDXB)}F;}$l;w+9qG;o+;wgq-^LwF!b$cr=1s>;-N23n)^Q1iD$&bPJ?Bzo1-o-YcpxfB7tfiHflLKfP2H&HvfrbqF1LXYAF5Ff2Cy~M{3L&^CdX<eW0$~LZp&6W!>cQiu*zNZYpMdzKPH>yHBJ~3d3L-d{tahr;Z=<4woIGBg(T(;l%Ah?+41|#je3_MboC0Thz(7S&}LvRA@^}yeJ?vLT$G{XeU1kv#-7D3Ble*K1?83JaGRc)Pg&#8Px(^S^l%PQgMLojWo66eR*YCdcI0x4YRyyMgw0R5pKJC~Bx<}NsDe*F@_!4oGFMB*E3LcF2=8n8&LnwFV15FnqQlbANYI2Hr@>d4yHYG0c4`GK5K>Fag=sqUi2QB)lE@h#R4@{n-top!!6GxR)G%HwH<MMRv5feGQLZXeZZmA09@X%CGCOi~p8#Q~?vEx@WJCi-O?#qFnOU!UkYa$_J%^|k4JRQ*uDtT%$q~^|u8AbdLy9B2#FZ|HOjlBLpMPEl7+s(0rE||<_ynhkXt$<Z<U-v=8Aza;!_@j;?TAmbvLQ-7B!I}{9jG5}=c<WJr}j)QFAd6jT*L5b3Uay__+fr<7G-i0M)=A}Laz%pEc^x=RGS@ci2lqA%&VgiHkXkFixn`VJO|O}P|hutYrv_hl6V9$w?NqjIX?jW@QPH}Zl4JWn)|<L;|2Xi$}_R2C@q0`rapp6Pvw*m6T-p(euN0SVVvX8yGz1``h-RPukt7VM+y_BG29{RTU@eO^FIj<agaPtHxIwnVtQ0)%No%l-npm1UIiRcAdB2e=s2JjfVX1L$G@WpP4hy&nbmaTbOtF{ahDs#*SdT*J=bB(Bi*?mF;+=85FW}7%Hsb}6caUteLvcJfTWV>{JhXh&KkNEhVyiwYzvfI@PF2g5(>ie&Z8-?^X;4g`%UQMhCQGi<pzjD&<&J4s5ePpDY}4Qb?1C4C6~BzK(F}*6mFe1|Dx}A<<vj3kXtXd_yLk7<kQNhRu^KE3RE;R&}M_C4xODbZlg;FWDNh^{d%F-qU%&vA1$7Cw)-Hb5$sGGSQ+ahWV&2yt$RQzqN0;0h_ez9j!&De9)EYCpzH*r=U|^!bko~wy+@eCKuc<2%RU%R6HL!HMuy`2;QF-~-y?G@zU?48L$>Oz(hM>$YAnl3D^BoR0aGR!yY@B^kj^d#r#pOo7gFSK;NQa0Ue7;7ZT8JbNQx&;TJ&bF-<A)Jm$!-wqP+nx&wV717diBLP~jkhBm4o%(osENMMo`yt?ZqNVqb|n?Zz_WKrl>U1(Z{CBZ;a|q5oS7eQmcmF!eS8Wa_;_z_A<p3Cv1!hLW{8c0jz6^U$TWMZ;{44m$kLwKnjWxa0{cexE#p=f32w3c3{5yg_e|!O|i}tKLuQ;Y8GJwL7j8lCP)+l6`41HvsIyE4mSr?MrA^kIvT>=UDjDt{A{XPaz!<yw(PkFQbmyJ<7VwU&I7Y^#FweQ}|IAIH2g2q_!!`D0A(k<Xm2inZX#`KOIDDYpTG>J*OCIssQ4=5$ed+FO20$JsLiuYA))+^O*4l&@e;S*xkpu>aZc3=m5zOP2*3oNnfa6aPIZ5a`6*Jc^fxG^!B>I9>;Fph{z@PD$nQ7rIk2dm8^<%6tYt};_+Ge=K{fUDPJBKFS5{)@oC)I)76qciCLF`SNXzpAbm-Gdvlo59eWi=9TENOvOV4OBwZpnf})5qp>u(-G}?`=!mWeBD^E!DGkk8WM#xT?s1qKABO;m8W^Pr`abhh2w-q{YNX~$q7RjOW$`Dc0LNh%XvgzyfUndua=54kHDm9sd2S7P>h_qaa1v*vgg$x7D%@dtBxsR-0TFH0`i0kwC(9k=fXfh91i9@AB;~oAM&iGQD*bYqS&y?y1s$#l#adRjfjx&J=bDy*~EfxOpun8Mx^S0Ft6Ewlw&4<T;G^<t<_$Pat03_Tv4GwTQ)DoD#{A?!wgh83cuvILMNYy+(sOCs%R>NTu5mtp*sX2GtES_OFp>w5d1mX<IT%@?ldj3F+0XhJ#^QyTYT-a+cs}spD1!Wx_O%&?qVW-OAN?%*tTaQgx)bNl8sjnT^8AE0uqN-^i#jl<%GgsF7QR!v?aZ*e8uFqHm4hD6DRlYP610!lo!%_yrtk9>#cSK+yR@-$-SQvlXqc5u<79x(Pbq9C?Vr3Z+uW;GPx-hz$a=Ba5>~L@vJR0Od_e|*TP1rvZ)faUFZmcBrs2wJPh`57W*W8)(oC2G8M0#B>JB+;^9Vz;+XTf_^rZ<z42kO<Z%U9_34lWaI`o%q~&!s=?3zlWE`_H+?B)Om&ox@YMO^YlIl5odFHBcE}F(faDx{h06DLqLrHptPLLEmx;w{rbU^>Uy^jOjsfbRy%PQ`VNE$-!NdI0Linv3Hr8S|IvwYB8&gxTKk$jODadhd;CmcuX<mOy)50W)8QSrmbH#7zfE<8y~gS4(#3)L1DmlP_06*9{JjH5nhw@1(bi=U5e?2^`MVr7gN&irRtetgFvXL>S$aOiJFm2opSSyS%UbP{6=Zqk6sK^zpyF`EbwrK*@goVEK=HxoM^Nlq;*`(eq8(`18_Bm;0Kx;#&iR!$$;7>%O>WuM>N!!JTE91u+FO^|5g{4-U^|ma3G^zzW~37_e=Lco}PPbOKiz+@5GT7dM9n-#DNW4<T(<{dLzZJ-a(y6NE;vX`=AqqR>EdRY8FJEh%Hm%Jz$amx0_gJci44mL9IDsCstOcH-i{`yt;D;NHa<OiBa_!3eTxk;wH|%TI@OM5$RCE)40GesWY?4ZEMG7XBn`N*dDpkp&lK&(gm&@lTwKeVBN&d{f#j;FxlL@J#Ry;9I=z<>IjEX)e=}jC4PTerz??;ufd|*C!Ml4_gAh+Z9Av=$QeRyq#dn_eKE#1!>c&0(M#Qt?zfzp6)4)tB`QS;y$tkH9k|E|;2*B&c*BlO1rxE*PZQ~}jtPZNmxtp~5CgpA$d?K3hjjl#(pQX;=NCMRz=lvl+hy(6fwFSRvM-mD4wg@c*blu93~v=TiLCJno)wlI;W7SZ=K1Gz*VxWL*BDX{utU0b|NGx{N+vq*s5#n;_NnnkO~E=vzG4NH;}le$^S~C}PNaMXi3@ekN4eTXs^lb9{hK8LY`Pa8-+WB(o*jQc$vc7L_l{s3@-0WSBtvhD8o1HcA)<pggO_Pn11&gcCB{TD>w$&lCx<|ZGyZh1@s@>#Idk?;FzZ(skOk+PZccChc9$RE+L$i{SkXu!$p7$wu-Te)k+W{}fgOb(^u)yY!iuz2k4(C~Q<DR+MP?jC>n>`KJJ!~g`>RlhOh8OvJj4|9XChM%GsIh4{<^U7BY{FC5OoHV3SmzHJqyGl&Kc2G!<P=-FW}Z^+SW}A@0%Ns2UE&<ehD6t^sw1Hlbk$B5S-KP>~29F@b~$N3Vd)pJ`nNaD#hWLxa~ma2f;3+eKTRz(L$*bnGO}Mi*AROl7zu5i!k{f8OFVFb&_Yh+PK=hBkd~lTnFbvGB7~a@58#IQ0sB9+_;6c9wpH+iZA&`K3vEn5a8*TAVml<;kS5qB2;+314@b08bGNia-#CYI!1f5VPNf0sTjl%MhEzBpaM#q10mS>R;^8h=M5i!!G7OYwYbptroA~0<YfJzA!XLoItLipK2`EN<g&&GuGjQaK*ce1T1Mf)D&5Agr`HWFpbB1i8@1%ZTs)uJ5rT~io_H*OB_<j_CRmR8lXc6+L!{YOW1Y&oKokIu_(QyF%GMdI3bc+O+*=ZsZz*aFMh8bEUT|<HkQsL?7%i7ZJdJ$Ur(mCrWp$ZHi2%osU*sr)2$z}0+Ay(IuVWF6YI}IPBXFRdkj6~7)iq&(q#O+gtksYJfRUS*N%Dy`b!N8M!{YO=eR2&ic0V4QvI2$4;Kb>Fzj;IKx#7oU!UMwn<QD=Vg%h;*K#OV3v)1Q_ci41-*b;U%!^=OuDVm9C05;WYo2PakWUEWH{nw9VBlfMsq*Kszcn>>#BROsQ34_r!%K8tG(}9h#;4|fj)Y`4Zs!Da099<1=rN(o}#NjGc5(P@sAb??WEu2WSAt*o!TOQ}r&r+7g<;3@<AWTKZU%owanbd{c<tiVRWecXWe7g#Tm1&4=mtD^xVJ!HV&~SZjY<fH=hnNy5K`#y$ZF7lHfAT2@8Vy$hhjvs|kN?7z*|QW1oemO<t}|?)jL+~@c%Cdy(asZ3b{|cj#WUyl94NnXV!Jd)b?y4o4XoX>z09dyEFyB+4fCk*fAaxSUdJ*LSZ_pOXJ_R;Tsn%cIdFnB6~q!*5(UQH+lR3+k9B)v`-#fJiSmv*_|H`*dN!6g+4afI^-^mpHbb<n+dtA^q#g=~!{f&WfNa&_r`vDsw}Js$l`gd>5L}}h!Y2ZT2a#S1u04$7^(U4&<rWBzokjgWiSG@&%p(t|TM>-o;Pw^^>d54yU=;&c$D~_eYHwSObjAvX*mWc;TM~&_z>drC@6dWD0HPw~s<SDqi&+QugI5gM=7zw7Ikx2qZ}axteUl^tI=u9o=(RW1*b2bqLPb1XrW(tF9HWWl$NEKl0$veAZv#ejqsR}p$ot5=lu<7xvWynM515hDq(H@P!?CLK($<Z$X87pvA7i0U(xSu-?^da8iOfiJmXj~wdW7et9=JdS!LW56oQpFp_a$A>4#*Q!)g2bx+n@K&8@_m%GVgO}Y(~`>+H_|EjJsjh4yRqOcb}Sboq&Gu8YzBxMj)@3st3)@vu%Cv8K>1k#USSq>CA;Dx=JGSm1p+J(V9K3FMm=QP9EtVoaVa1_57T_p?zzuxA0~+F9ViY?F<HQ<_VCw^0)Y>Xk<8DZ8S;~;t?2RCp9KTih!*6t_Otm@Gt+hsrt52ljn9HnQ!@Z@DA*u+Wh8tDx-+SkP4Ux{z!$!f~lVsJ?@p=Xj|1E86K|F2!PJlp@%pb;U<cDs9F9a>5B;H$$%6W_*m`884;4&9i2ZD(XMk}v|7O+naw}fkffbnabq33ospY3M``2Fev{3<z-Ub&&J<QVP~|+nbMk8Egc49b97>!7ZPo<eUHQFw?ylK?HLVP>lY96vKR&e?<qY$NY4*k#D7q4d(Q*r;&x8k)Z}0a`tD1`C6bjV&hdozDi%11G*imv9rXXT;>8K|7>J1ffpDqyWZH&=7Cc>yX)E^PqW_hcZbChYfOpFdlUfQT%WGVsSn`StUk)UkjK9{|;5V}kT4xjvKS?;Xqmcz<7vQ~fbb|LQnyA!DHn>C8Y&E|L$Ml|I(ps|yYOCy%vrHN5U%3EqW*D3*1QB?+X96Pl&lsY9Ta<VGf*L6mUuK0W>5ts6N5F$E3r~7k47hVfw9AIdlho`_KHp7r#!<^ZD)}KC@JfFAy`7xu~p2+mLFc3wxFd@|^SRXTwwd+Zp&09EQ_J%}2O`L`LclE?WKs6Md>`IdQx%)4QgyIs^s|B(%Sy|YL95W5O@M-7lw_`>&5!Cpi-Hj+0gmy`V;2?{@d>5DT6)6F66(-R~2c^JD*6dv{#}OJUFX?YivIc|=)M6wUL=|xOJUZ>VwH6Omqyl72=e&*#PkdO9(DlYDu277*7%U-URp|Q6_*;j_mJ_331H}%mVk&aGMqhb19H(Ky_wXq7K<YIJWCAm1QeVGtUkjNBOsL}smTR<dE^rG?nZb|HmydU3sH|hFYXjP5CxF6IP~!ITW9t;->y;I$WmR*Y`p0Mb_%ve$9R_Peu%LF{8R?khw8_Jo5~3SFYX#9HEHwJ(Yy`Mh#QYDG9Gr&1ca1-Ea(s4!=CFDz;sQfzRI5;Jfll@#77iaFTQA}c8>g(9bg&k+3p^$zYle-+%oR{H0#o8M!wPNDU%6>B#}=>^UygxDkp<-%<qU>Kq@JaM$`h@CF!zZ!FsKV`C-`Y#BN5LQC0nmW{oCK=dFeFpb>1}iAU-j;fE^P(7zb>@2v#E<%fv*dhqNr^?p-ZhNN38!%X-ls!Us^dWnT{<e<1#CJi6oQ4A%}5N`lAtZbaA=6SjTKk9U1pvdAPWG<e?CRdf+hL>oa&U0&Rs>a;K&Gu0VYPa0bc>9l?>fX7t7(3ICUR5(#=NXPoKil;VBs2D_H-RV!uwSl5mLiLKTOLTW!^%i**3qt&#X`)5Gk+!#{@IS?1E==T?C*V}wnH0oYQ=I{O=+OMm7-*zTmwL2=r4Oect+)1W8uZE?I)y^H^KH@%8+=hw81SvQQUHX=QA@~GbqZ8pas-G1?fJ10JG$Z^yD$0B3)<VOCo_?vxS4f_eTjoq)NoOx;PZXfwjn4ypfP&4sU?Qr5oW<=XI<2cG8>#_6<Yi)yCEFELKGRlI)8jq6RuRgjJXZ*o(E0b3>)T-<@bdq6ln}v^h2yhNwWa~AW8vwDj`n41ALt>(pcoWBxa06Kb@N$cG2sA7NUe2zYSJwGnS@`SzsJ%K!6&RAW4NGIp--#KaYuHoC{2gxRw$y8Je3hTJ!Z`#%LHzSVl&0_q^7Z<bP_@2Ys@n%le`tEB3`_`Twtf_k}WsniZ`3fd%#~aW^VibidxSPEFN9l0_K<VGjQO8cN9WuOr#j#FLh?QeRJ*{n#^bfXybZ65`JZcO+~ep5nk^&5FBg*7G{QS!dq3MQ4Y=B{%4|%gw$i+CJuk+F`=(?pux(HsE$TK2Y$>AhigS992c@`mC3*B|-?xJ7lR+g_x+Qug1Pfl@&M>R%fwyc<k^Rp=C&_tuXRRvb}OWbm)2;MDdnuS_wcLjD7;5nY0nSu+NDHCkZqi0EKI5(-rIqk%UuLqGPC2rfv>wC{Tg0Gx9U~4o_qfWXx@YL{lJNziX*A6~f167fr%UhEveRAagi^aOhug4C^@aG>9}sVTYY~0abB2KaSUjQ(A9A*6-@2R8oI51Yl>Ya)=O^*wO)@AEr*_aMj6Sw0glX>>^71m>5*+!KK3Fpv9gr2xtrr%~u@9JxOBGjjo*^mU6K|XR%^=z2p4_u9W*YT!VeG11xGBg~L#{$l4zP&Ql9E4iR{YkC&Xq)|#j}i!u&g;EY?7Avf8{0153)<fD?s^Kh{XIG@t~2OjWbxj35?;ZQKq^$Y}p5Uh~`qf|@jz~@j_JJgC;TR=u^%14l*rq%Bt#K8|@s0F{@oJeR35HDrL3}3(Ye^0jEepdqf$(-tvVq{dQ^&?~;#vgPk3RL)Zw~=n$gN~!<x}>gd@!V3Al~$0Vsq2e~Cswnyj$J8{j~GP68wQ*3(^tL*nHvv8aF0o+g5BKnaD}px_+t=*j`MRTJ5I5rzd4z>vH-dK{k{1E%tyO9q5fgO*eNczlGn{F^;{hRE_qmlJA-OL0*)6c7C_W1p%(Z+E!^-3vS_h@va^-16#){N7sYc9R0<-+(uo`7hnJxvA62O0{nxMi8eD4vik7S#N#Kr%+Az#8!yH?z0e|`z-t2Pcm-?X$aoUxqqk#U95%#FoYLBL@=Z!|>FRM)H39d2tUG-v!(8}H!`MnbnAtogkVvI2nW?sPoq5;1FUzzmMY#`i!E+7UeKhCXSf|~h)_d-TKt9-`gLuVs3Fvs<!+wZs5Y2W}0U|t6+46a0BT|1egmY^p<@F!H@ob*SZw#VbS);U;Px;LxLHJy^7>}2Y~$xgrnd>k*-A&u@TbK)jaYAa=ELLpFNGK|Bmn2K8(u(^~Cia=TbB6zAasP4|)nd<J0{GnSTX9G|uM~#@S<kT4)^Z;p>^9F*VNTr<M#0#$~<!9P-K#!Q^i{eSCbUK;Z!4Il_;9qL7rQFQb8(w>-n`}H}_oYSw-|tUV$7)ZfJ|FgHH}n4OZ?g9+{@?9?T5C^^s~n2*cuFWwp7n9)fZkFL@CN7)N~3HWh$NFBpo7uL<q;dWHZ!waB>&i}dqC9#UstwKMo2Q7gd_tLnErp3W$zz1uoNqa0C@x|P%xodfW^y#G<4LOw;)0$DuuvS&-{AZj?KpOxmn-ci`!!OZ?lm772LnN6R=l^ms)D+XDJ>8HGG!<xNhvHYJ{g)8|jRaxYYG?i%nVr##RLvTEu)3^h+TE6*LuUsOhA!VSx<}81|Rxu#s^B*niJt0Kp3#9Xh<E__RVh2~*I}LLbh<&z&}A)H>^bF0HpOy!fLDtZs3f)%(@8{-uxWUr(hw=bVzYJQ|VFA28-(3yWoSOxkvcVX>igWfqTvd5KApwo?(>He)DeapnDzpI2?ipv+#^=+?#-8|vdzV{d!ujGuvUv`wkg#w@(}G2Q~Z^;)Za`;g8rZJbVze*)4Vt}N^YrI-w}z%1%R3s)cWzri2YNU@3(B`T&IlFV+vk6{^v)_N~67#7pduxAuQJEe2L-22;MTh!`WmC3hkCZXu*_qCrJHf80tvb>ba%a$$BIZ^iaY0bain+LV^9AzP}ODiwuSXW*)eu?b_VP{v)mYUgTp3bQhV=>t0LtKqWPZLpKdm=unggGU{AWVw<Oj%-my{3zRSUJX<UAG{O+lU4{qK9cjh-Q+XJR-zG4~$vnwf6G$LdDLSqjogW(H!_3Xul`rP;RG;8Eqf2@JIOKG491@4_2QZ=|B=5Jd}#^wl(GqH)$Ekn5wPLCnZ<)k4GM;9tMkZ3Y8<hX_0whFFe%^D7S1`LK!)Ak5I5X)O(!Mg3!`AN{=T~r*Dr1-YP1Qt&5?+d~0UWtaJc++)$``KfSn|a(a};+}TPmT7;r}5#<ZqD5SFf7-P1?3`Nr8a&?K-0s?BB(uyUg<Pi^^x7`LJK(~DSVb6K93JferG3|Uy2}L`%Y_Q>k-5Ljb1h0ItxZ@2-xDr(k^~{aAeft$$rKL@4pH`WKe-u$da2I$`SwP6(`6}g)mQZ$ivt?4R<SUnO^^!v%tkB>Sc4(HZwEwY}N#eT(?}p}!&G^MhhC-dmV03g)B2!5uV*_<2>)CB@Rp*wwGYDl`Te+13mIZGG)&R8XcC-v2KwV+nb}CKh;hmVYn?&u4;p$D>;=2N?uRC)X^D#>^{I+NHctAvHBhl#A$lBZ36B~<d;D@Hd=1HmPVAI*u4_pQ>Uy^J}RH-B>XY&u=xe;yB?VKo!oI|1E1PLcN_&5RG#@n9z06vbVqW)K;Cgo5=jM6BZND;zYab+JB7%;4$sQg@}zQ03+pgO|XENo7N%d%VCM+o+tv@886xU$Rwp}Z>el4-#AsxomQ4pt9?5*HJeN(%@DX;b#L)`|VopV!hk?<SgXHuf!*(JYvI9aHP2FY5#$fxub;xhez^u~|{Y6y<eg#w6x~#?MKcOr{S!VX{B7Ge6NgpWJES)AQ3+ml{^xa1<~4LvLg{W0}N^Rq~ONLvpl4fJ7p2r?tTB``l11I9$9(hYbWU8_l6FI&55U9FS2rSZ6f#O-@cus(cgdFEm;{oyniZe&zMBz?E5njSUTqOwLHk)tupEXor7|MjFqT%cBr0BxK{g(`5ifR)3k)^7%d9NnT<yr{w7&<ZXMa%AA;mX%&%Dhj8w&v6{^cJI(2EKpoDLT+15ov@FZgSO*}yuw_vY7ZH(GuT;6U+!01iYiOhC@}5sxlTfPVGo3{GTuZGExzR{Q^RHiebNAK=bx|oH%q~%G)=7k+TZh1$M4FyS9C+iKm5TAPwUJu-xF^<F{I2xgn&H^+ka-!sezRKVTl*NMISjB-b8@5Lh`S?__cnNHw&~3x1@FJ9y(jzl4VG2+eoUX^@qCwH6yw}~>G9AH5B8qs*PpuktDVa6WVFg_UvmDx<4<CZq7srE^`sBV!>PLx8Hv1Kq$!)+^oqS!gNx>tl$1n@vPv+Rz~Bj+5vcU|dMO9A0Fyuf7#fcV#NmK277eF~oahI%!AO-#&V-2JN;EbDV-U+&!U!S?5D3V~U@#y6PopIYunR984pQeNE@){+e@Wq0bh~jwx`|QGG2+0(MEi(J(r^&Go020G*=OB|lm*V2eHDE1iaWk*31iwr7at+C4#l3Txw^ysT<$gF|G8L8c@q<UjFcI{%+-T=8qcod)Dw8`5!rTAA6%X3!#9H&yd|AnP4pv-H=d}@=!zJg-U65qBct{kl#v>}lN8J#*Q93##}Foph}JkH*NuPYk~Bbko+$aw7t+1pb=@Rmo>3N#7bt=AgumuDQXEEp2IG~TPuCYtK*e+^@uC4EZR(o$+x1EkzeqY#)=rz^HDsDG-(=@`01=4OqY^2!PP;@ihdbZs2_$tlWV%+4uviH#CSHe&=_KE0!DqKw77;L>JXI(--Le4o%&Z@`tTc3l2#V3Cj@$di>XXazD<Y0Y57GCm`X&UY6LB!R)<76(WRtJZ2?+$T|90nhnUr|yK}u~B?<V10C}%DYyCM+k;IPiH@y_#0pgoCErEi3Xrkwa4vG*EJI}mTqKIP!sb?YuMfz|vJ4fTh#8Maob!mQZGE#kLjBdmHs(SbRJlAiYXlqJs23gKtC9$m&4?PgLTlzyqj7?(!dvYRD@G|MzM<7VeUK~Kl?V-h|L7+=^}V<xtls;sJHos~>B3_vK<qz16`p`j6ZWCXC1;U&=cyUMHPfX^41pdo)}*UQ1Y$~cEyh}GEs*8dnyG~o|Xn+e&mqc2ZIOxi%s_ZA@Xwmucm2*hzLWE-e~nsi(p@_*PW9d3#=W>SQNR|WxSOQh?b*)asdTbmKFC_(Z|EY&HwtcnA65qt>`ICeB>f$Fcq4ay8ANGERVN=vaBC*t2`Rs-SDitA80FxRn8N7oD0$AN|I-<2%DAWjFmbwIAY*NMT8Rj~+Zv{hk&Lt(SozsG+D!&8U6aQyqb&0#;eg6v>h?w5FzzY`x!gPITT=e!+5>q8YUavYMXMXB21fTR>~C%t11cTYWn{Hnx1+<SGB;Yn#JCC@p-zN5G{`AdooE=7WDGq52nJU)udER0-PIQFv*?o=TH2OhzONMG06L#VFf7qd}-pt2fiNT@+8;K+5NPl*XdFfBa5_AuU9nb7}l=pci;m#v)yg^<f&nrjKb<>IcHfLX@%ixt&NyNzjhBql|&x#v=*Ie~q1LS456#>!tq**0Qji(4*nj^Z(_WLX#`UK8-bhDp<ksU&6G#J*~SB5VA?Mai?A6_|{xZb6Q^*l~%yn4~(Frw^bF*3YaR+o$^o6GP$5h;r(J{+<5H)23s@Mq9Is5mt04%A$n%$X2ZX%xuKSIf7N=->pTsM*Ib1w>T&M0pRx_P$=E})~#o{4l+F@1{@lS$^7r-iBSbH6s&WvY~0C0ihL@0W%UaIZT^jfj&Wmn9Z`qLvgRG9P8*Em;JICOn%0f_1`R-9FG$-1Jx1DFVaL}K2-!onFY;$mBVi45>S5h6wc-Zxy;Z*}0M%C%umfN&BJa2Nnsl9=#nbf{3A31MCpxs)ry{tSAL04r2i~Hj-$au#3D~HKI2y={z^t;HZjD9>Ksxge2Bldp!EQ$b6B$5J1yU5SJL04ztM1^Zigpq<W{+#tLveoraM5g3Iiu<VO{*;AiWH90WwU7bu^br#;@e?o<qh6>r-^0^Rj<vsa5xkL^kZcw?V$fA5#K7O3cKbac}?ug=bIaO%p;L@(OiemAu+;I%~zS3iK7z}=Og|rg51eu@XE4^{#6)DO}(BT5aH?6E;AhzT_ur8n|q^zV@N6-I@uW77Ml+!LZ|j9F-M5bLHmf&)BLMj5P->uIR&AgsXLE4fpJ?siL%gInH?{ig^R_#SkuoCgV9T4Y+@Kn>dQ3@-6*$ayvh%7OPn)H=&A0`XQLeg;KA+8I_?L%EX9#*tel|{JJHfl!yweah@-xTx&B=A+HOr|3Sgjnps1r**5QkfJ_?Nj;9|QAMDtr*yi6!nizTCAZ=k7x;oMF7!^u-EhLWfSXu@=gLJ4OS<ekyiuAy+`G*kJ8(qG~o{T&COfR_b>G~MC4f_y~RcmUg#s6pg5C6GY*una4uRM`d-9Z=$dwpAhV6py>lTv<6Qg9X^>koel@BQVF8omTC(1YKYdR#%ZCw3azmmDNptt1zr}Vt*fl?7-`*S1>P#(`Jx7hw{l3VSeG`=cz7WEG&yu;u|-6g?eotb~r{g;T7g0$);rtT6u?AY1yW$-T(rdN?9h;-g6aen6#=?pN58>v%BX>i)$cS!SW^#_u5tmk5bX1?#_kGmg=(?ib#I5rSm{_=w?RIhgVT+3>N$2SK;KX-nU(UEarb<W&<Z8_{x7D6+Cl63swTw2b@iUBvJyamUp|T#+P3`EeSc7_n5QBBmMl74#F?hN>*J>s$YV>_;AM~LOwS|xLYwgbyrV^L;Q<$$n{Mo@ss#gPdMS}KMWlOP~N~!$HY9B9I<Iks>rpkLjr`>{R5@9Jdro1h=>8TBhSEQs2^q*Bs8#7UYoe4S!modAQZ`S61<^-nZ+#41TfUfWxZNdi$Le44~CeXHVK_T)%gM}x<Q^Sim5>k@R+@ehG$twnx7<+Ml_d3s$dgcO-eICCdKPJuQLEgh;TCR{j{hqSW&*aMkcC}Gf0E0m8zi{k&u|IU);0-VELK^#}$Bflb#pa%E!$$yOS!L3}Y=ji)0ewR2X3R@`>FgYOh6!YBb$nC|uwdI~(T`C5DX#gSauqwcQWxoPCTDvD&_QLM>F|wqR#;ue~Btxpi2RET(D7f%l>$Ws|d7A0z?_sI0r&^%7HZIRU*!%t)~m&2mXx|A9)j06F^zm91n}1wq#bNU{pjfr%9TdMQ5=SMd_Slc$8)?muajyG}u5r1*bN4I_b1Vo4BuTqvMN2JF}W<W^{WveAq1u_ziezn{W@j=&T>b8q>5^`Y%dq{dL9%m!Frfe+(tVyo|7Q!AnMp<Z!idSqo9pfi_ZBJNf~1B#}0OdkIbkZxaK!8R}*ICWeOcO`yj4uBU?AHq8(8IezslOPOQE0pjVE#qepA-z5p5o$=t?yMsnhRu-B14M7Du~k^z=b&*Np8wB;;wdAhQNPQCt<Kp2Gi$h(C=0iVZ;z?4_D)~dGicS|W!ETS3v4)7hQ!C|rGBO6rFBZ;3}Y-R(kNh%q6E;Lgoo!_#h;_kuGyHfw&yjb*a&KqwqXG)nwi{^D2R6j-yDK-y6-#ha@wh%{=)AS!LyJCf*t7Xx)bYs)KZ9ESu7$^0f~Bww@l0K#PjK_y0JRiQ1Du5fqGUjS9c4~jFIP%j7?JQ1i?Z|8leA8b#))IZx=DGZ0*fu(j&%JY8Vw8MzJNzhP7jSx2n>^{49MT$+H+7L_tG7ulQU}k1NhaoKT{^+sUX;HeMq+qI>=!{Tp}`3SEW@loy3S(Tj7;;zJ`%Is*{u!_H5Gsn>$zJU9K|CrlE0=7WGDC8ko7eGr<D4tF74x8^545gd?O9g6Z)k1Z@)b_Xo4;wdZ4tYa}De*`v2at0Vh)fDH8&A8?Jqvo8bOxXf@?LHQ|U-iBpaGH~=MVKVv{JJkE&<<{BhX`rJS?SK$yiw_5-H{6ZC#78n(h_dD-R-h$fPN^DKu$cv`5<JI%hwj={QyFM?d0%a{W7=*k+;1N8fAb3(l!PC%TT=3+5H1bqGaYGCH-&<b+sqzEy-W>x-@0ix4!#yav<tT61Ny7^7pxaBQL#|?^E(=6*=Q5^D`>PXSE#Xz+9~GF1YRT?*~_f*<UrrnR|s5zz6UOb%VbGL~dV%zA)LKLJEp0zUSe2;GN}G_)Hsjy(X>oXL0bkH$0@Z^KsAju9mmGlrf~N?!yR%lmK~%EJCEZ!gXL1I2`wz@icV>Zko@?{a)0qAZU?9e*KfyY0TFj@lB5(iqW<fgD9{1A=bC7B@lgR%(2C$BezLmQAgOEN8a!NhjqBrIjA8ySX~<Wbacj(iqr}Y1yzAKrlB7^OJy-Z_FTBANjy`~fn5Y=8__usMr@2+`q}$@Py|)7IW$+aePg`b?9a~xm^{Go@j3q+RSryl{u5pLR82aLT%w_4`Ld6KZN|_!O5?@#e=4}G;8qJIupy6VmSJ4w>0iID7CEdDVs2sGW|Mr5IHKJ{fq+h5qOsRO@G_(LwSW6oU%MUI*cg~@Y6$WJj4t8p+Mil3<3kiSana^+<WwR63SHqv>2I=ZatA9nscMx0p&X@sM4R7Mkgs`za~--3<A&aBg|<ac7RCsb(YSRLVB0A<8BfB6nWzusB(sd{t96*O1{45-DPCB|c^pfRy2ZS&wfjp)ZxRj^y%@rt?^ETC`LsR{ctNAXe<S8Ro?hr%_`~45qXap$&-nABC28^nn7!Te!)3eqqG;Aoj<`80;O7=I*~c;i|G7N>#DiAM9zk#spiwnfg8_c<2C7?dvDj_P$eRE$P;LxRR>4>*Q6!aN&r5Ow!%_)~FHOAXiS5kQ6wu!!n_!gRYjF?rpTw(PvT7%bgX{o;xRkinSvJ?8MkF8}I-Sp_RbsS8Tyd|!dMXGX`FThc${u>oyz_$FSF-ytYik4GZQnz`P60gds(B)9UW%D^P+W1)D&vZg@^}h?L!eIxd%!FDooDMtFb_)KZQJaH@$6brxm}|O*Km?{Ngp`mVl)G&=s(pL?`QBYmfYmhzx<5$@tGgwk>OI7J3KbsdjI&=-^X<ra3Zv{PRre->5PLTBgTnwLTb-X07+vNmCK8r3Ost$$^vm3{4!!Dgb%z}<f>#TwbO<*%!8bU0en!ZC4j~z55!v^&DjDH2HuM^*O3ru3rK7EsSn!ywX>Ox%1dev^yD3VA&!?E$bJQwaBuV0!IjDnXctYG;N4~2exi0cj=a71Pj?efzi^CZ@-SckFz8L=S=JR@b@&3xA+K$Xl%#JYI<HkS7tcG8pizA2&0$z2;Tq5hTamFVn?Gu#s})-sNPW=NYqWJYiZVYJX`c%j0+WYSC@5Tyh9DGd)gQ#*c=c?q8O~eSuM#Lx&Evm~U8CMpZvO<pMU`1{Y(O@lS|X+y=QZQen)&79mZ|zVKqcYyoRJMTTmt}W0FYGmz$}@=3$GA8G@Lex{f?FKIzn#tgHq1CFO4{x;R&aanvvUZWp$B05Gu#=_2HP3g-{_2ci9dRS&UZp(FE*BeIC?^199o4Ug~=KGN*M~0oOA;2Is6w$+sJ1OnUmnMJ+u|T2~@l(`Cro@DM7TPj?5NMCmHaHKli?Fk?-Lz8hhA2x{f}FHNL_fA)XOIu0)=2Dqcmk8beM7MBhv=0Q2;`Mu=a`6<MeEr%Y7e>A1I2R;F6+l0Tl@7a;?tnHKg!W~v_xd+@5qD3>5$)un@sew|H7scmsHORxJn}Iy{4gYn^2n&n~EJbPtG-Ifn@*e6NIqfH;m8^Gr{TY!tQ2&-nFeP+6^!z*hTDcp&sS4wDg!2)CU!h{zijVXIpdl`LY%Vaf--GO6vtKLg-fOs0MizrQPKcIpORS3Ifx|+{T<ZGyc=YW7Sh6m!xD|t57A*9vbCJN;rXzqjK|uwTPgdIi0fbgqw9ACk{epWZ)w+JYw3FD@MXW)>Z3ms}zqwR$ha-Gfh(V^bw0#-mJ5z4qmQjo>htv@Z89bnWJ^ci*xLLXa|5wpskpjpv#Q;mQB&$ZMxbhzw&Mk9jQtqXgTZ6&y1mjt7hV68oya%}Qjad579GD$0k?F*PC{AObpr#l&1}{RDCK>R8c5IdwPBnE%?@i7E$mS1zHG$^`W$N`IjxTGc5|Qnk8~0704=MkNk8HK-wP=lOVBHj+ryE0;ZHBZobPkUp_~wGd<aOqfZ!aH_=AXYHA^m&l7xBSh(CNHRmx&$&;nDQ93Jg`q(8pCIbdBR}ll)-hX?FWrvsb#SUo)5|5bc%siI7y@A_V2Ik<F9RhZ``9&6oghme_M6VleL@8n#d?3i~PZ-2vJLH8nQ2(utlqF$Ca~Pyl?=1KU7=7Tc<7y1epg66ENAs+wcF+sG4x?|u+mRMsf9d5T|q5!iEY3ZjY*@9|jH20^|C*&(KG5x#wBV+g;-y?E2hua7gqFpCSah2T=!&(7nXgdD`*YH+Sv$5b~kkEIgWQ&9oE2Mws&dXkAO<|TX#iE@V*k_~Eim&ni!fV)sSCCuWNs97vj+PF@>S1{0i1&NctE$%Hmejr}JZMp}bt%wL^s<t>G8F|T6ax)iLg1wB~UR*a+)9piCjY1WayT368{tB*OgKhlr1BRFaG7pFM2@Jc#iShU*XcdF+31wT-Nny&MxWSt(1}d)j^*mc0g<Pmrr;G--Uz7ovz)C*vToz%Di1tc+*KWS+v?_0CT)QB&c|X9iyK#y$fs2yrB3|H>hwv$MgjY;y4RcmHu=_<Unx%SprjSVA=vl>LhfFKFnl@u5q3%+~>_;ye`EC@OV6<A&hcH!q2ir0~1!aD}xfb7@Mnqg6<NE4$vjNVZMhv^?lm1M*z~9cqZE>VplKX}OO;?<$p7Jb?!t20%s{4{?R%^qj3pWq3$W%`vy<t=2C+kRJEqIDP2K}(Z<~>ppN_a&+_M@^88rGwnQ_s5N`6aW!zc}*8(P<t-rrdyScT`rA2n{29SdY`k&=$4Dp*3zPz*{~1@GTfLoE#+VG7nrFwX%_Naqht72}?~TGMtE6tCp04F4I7SUBC!HQgAj{WCI@?#DRn$SNRpyTHjxW6E+A5(TK(#i$CUT_8yYJEx??Hvo|!wb#^Os&3tt@2zPsRilATPLNd~v!GkZu?TJ&LDzSzg1T<Zi_6hsRQQXO}0!I{5q&U0H*Ys=_$-^RR_If`f(V&eBH)%6x*rXOxUy#$Y&JMz+ok@2QWgiz4X+A;>Kf;5FW_NXx12Aet{<~uO;z=j^T2Ir_qCWTw(GKhn8F80S*N?Y0qy1w~fqy3iKphc67_Fd(r93vj!Cm494nyq*-lQh=@QL)UXwW~cvFrO$J*h32P$tvT57S5_(|q=pmff&r1gs9xpv%Y`r*crc37b%e0Ct40xicL0bvqpNK5Jpod&d6)L^KN2Q4%8=!7EEUJ$#@!XK@4GmA}>Nbxf@itq29jja9N?4j!EY;?%;jUNqorkkEb;&4|kMw-DoiKlA7LA2NHi8@9dEj*I6?ea_;+MX8iywV1(|ssvhL*($sO&mT3uQ3&Un08cBXj^VGN#X&B#uFVIOu(-cZaH1DNDBxpQ;l=j){$9?}so86IrN)EjEoOIs%JkZELBA8}(*RP7yLn5eCx^lVAXxEpC*T#!MP94U*Ll%7<{>SX)CVf6{OmOJ_}kjdNXtSBV0>qv-z>G3Hv0${j+&o|V#dO^E6Pnzwvp(uX<BBZOsdC<8?$~i&_=|0g$(^r7(;l3x>fSCA8h@LTwz8B20{Zaky7^h<wIaTrsIUxW0}QNj^oO`BnNx1u2?>G*7H1=XLj~CdYTAcB^4i!p7Zo7lf>e}{Km|SQ-gW8=GacDWBtRma=Uz7rYeRPqtH9OJsYN$0_pt+fs3GyQi+yGr@O$@P+&^bHE#MQC3BaaM#PBCjY}8jAz}FanHG_`(gq2#1La8#APc{5;TXP9|GM0jU|PjP7I*{KYYxPv1fclEUS-Y*RH~#8A!pl$Ck*nXf#x!yAO{WwlmM0#nwj&;aMwAC7J8v%2*`>!L<ksAbA}anFjm2mo}!H|Q2Ry@VGEU3TY_)WNqBJ{+lcC~>KV=AE=9Y@vM;6ugI*E<$A+QM9-{C_o(}yA(Ka!_HXhof;h$K{=mdDrM60?y+$4zWz_v4y2mQA{F4EmU*itNtuC+8_LbyM71QYGPi4AZ;T7q`_e-8&V0H|@6h44a=rhTs-@|rR0aK5DD@Z5(3aFh=S@f8G>W5Sf3u8uSMAsR93=Mf~$zd-ARXrSJOV=_9>1!KAeFZg}1=wLhq8E#y<V^`g|jCr$x2@DPnA}FS0CvRGY@~DAQ;@lb~5LO?v@b)y82<-<;5%%KIiZhepd-F2F{g+K<REe4+Z1R%Xc>i{Fe+@s`h{rn67@HQ7AD^cwF=(BcUxu9}mg+{$B9_<a;Zlkn%_J97g}g0b!0=ouff?|;5HL(kOs&Nfq^K|;kpYhp3suIP>I$OwR;kiGy1)|#uVHIEI=(v9m}a50I?wN%yhj)G5~d1SFQh8N2z!k4o-27_pKdq*T(tzQXJg>{vE&5|+o{OuGddSEY9;Vk0g`4kBqR##ki*gUd^XtsPE^Xf^fOyeI7UkKbD!T!EE{s}bl4vus}&<V9S|w3`fECT*?BumD{tcie*N@56<`M!BRHv`E&N}=K~|&X=q(u|0$at)c&{#yIY<&mW0j}E;?;6|Ne^Us2BSgpS6xC%5jib@#tenuvP1gzK989iCEW;!Zi+;H_??*;@y{#`Nz!NA2quYU5g^1Z8J7J!2+ZLl<4}TGOyjKP@O*aOd=*~*_wbgBd#n6ZvL@CkwsYr60>z*h3yl;jmlj&%l}r$=oIZ?JhN|Tt2ig!lu;(dmNFP01`VDsNG5g#ddR7hu5cRy`I5b1E?_rOp)&a7KbU@bd?5H<3qE&-UU&0GKA!CO&Z9{pwFrUo+HZP6vQx-i+j(ip=>zw*7WP5-iPjoQtL_U_g!zlNNSuz1~AMY-Rh1jhD5FXONRknfxXljvCqj+t6`~FLSENl?b>`Qp(3)*T>ZE!j1#5)=XTwk6zpWk(?mNC(ptw6?#8eUz6T9|C^1iLtg9x&76@t~+&*&J0VDtBx$I<p!1Z*r^Xb^L%vniX6I`UJlt46+vvfN>xhyCPXky5;&Z{NV*M^J^TanG~Z1b+u+ZpeHe_#Dz(i8S7fPF-E)*xaht?AH4QO9IDXksw*B>K2{9RG(DJSs~{i3*PZ%vdS=7Rbqm-axNjW?D&x6TzVR){3cDjh$5r<p)YcI(j&^0*Jc%F%IbWO|txBi{1`k28GCQ8bLFjK($)<hJmgVW0ok8Qd*$zxHC6fevP{hj`%woL`ToI?3G)C{9W<vXX(IOz7bjBTul6eLF)Hh$iL&1KqKMSWB;G|~LxS}uUQ$yA2F>j#7IVf;zp!!wiQ^ypzJI1j{-e~hX9{ylvOl<0(!9gD!3cC{t?9`&!xgZuQ<qoi`%G0mg!Md`!&|Iv=L!rrUfhjX<kT`1r58<6u>kU9ql7L;oAy(EvW}g*ryZ@LeOVX%-TYK++|JGYqfGMqjN<8jC<jvRF5wAs4FiwM;|DXp41@hZn+Vd#|NVB;#J!H(`&fjR{FL_ycGv16FSs1;X`doWPpS*Asr1-gN!){%F9UN?Jy_$mEF=k|uNeUSy9+L2rU5C9$hmv>0`hq4A`5UDn;v~7aFf-I*(Pc{J0K05Btcnt274y9^*7=aqMDv@%QC<Dn7skXyz|R#$aH@?dHF}nNtC)$fS!UnMDi+K)M1vF-XBB?aI0=h{`m3w?R{g%iEVx`wHq5+9?3AW1QQyl7ywKtJNqrjna`s0Z!R~FpnhvMT#n|BJzexSBdYQ9}2U*rHG24juB6(i5NSd|b>Z3SrE<mK&H@p9E!<UiR?i&YHD3ei3DW<)XzWp^)o3jU;Fj~<8{!PW=1{Ydh#xSS8r?K}<&H@)tUeX9WzL3%Qe0eTo=2_VRw(AHO10B7^$Yx%@z>wPgRF7C>daee)9cXqms}Zx9R#6OP*5DS~%-eSw5FcYAHsKt1qO&Yny@=DTy^@u$%WTE9Hy6_t4iR~_@SVUaeap-ir8pY!u?brTSRJhPUu0GtXOvO+STm05)G1iKzp6UBhII<Tnr3y_nS11ZD(zkCG}BfGt*kSqvei8xYmNf?z$#h!xx~N|tfhX$j$?0f3IjMK=m9aYeU!g|A#n!ut)7W;@`+GQ+vT36Qio6J;MhjNk8$3U2JeBh)K;nUEXKHroQTCpQ=|G#O{4v&_{8^5%|ttb3{Z^r!Wdef;TP5qh<J{HW)fuWRyrXH__iSo(AT135FGRiRHg)c(8`C#iU_s{?~}b2gKaS75wv~eBgIcxssMYGWxd+?Q~Af&oc6VEi=D)`xQB8msSywGfNBePTtc(eJ9`Ktf6;yJ=x0q0nt1wqX8Rwgd1l!+@-0k~<UQD@ia}KSGJG%OT4w`NP{!jLm0WI6G81j<+V73d<W?mD4mW#7%7HF7+9ZzdbF#&S_iML?rdCHQlm*YZ7yJf3Sg~$I3-JeHfhwsA8VE54&=R1!U%R<1>|Qu<TUhK%&%eVY>s{7IBBhpjyoP0usPG7oFUC+v*uqo>$lQu!WDnWFY>rn~HTNhCGZ1~`!I`77IJ5wMjR-tU>l2P<h#`R{UxZl0`0#=<!6uw>Fz@;8FA+*n4n6|hQswJd_@7wX1X^oew2lEISZf-2K@pMTBKW|?P^_Y9iSwk~wkEGGSu{JsFM%9QOqX}1@hvMvZ&+o`eso7@$z76~Mr6`7p8_?6)y{5u7g<;{YTZaBM{)1UL=u*C=J{B^&998R9lV)X=fU8v1<zwO84Z!7G;SmZ+mOgZTZVZ215cKFdxV_mX%S%Eu6^b?YqU;HEoz+qJl;j*Av`mm@0XH*=8xBDnk@BzwJIE1Ceqp5rDMyuwpVI3M}=f`Q%lrF`QRj{<GVlz%~V3^g&yFPkyS7m+YgTsw(yGyzPB8s54ADJzE;1;iB8;t$u;ltmNGs+-|7qy0A3K~I`4=ylwjEo6w_=sh^*TgDNqaR){BTPKH&tmj+AXfdGv5fE-HVXB%<Xw3kesP^G**Fis`{#W)K+I5=Qfkjl;X}b3{aoi(HRh)1Zq!O!lM>Y4vkXlx*|#NNz^fl3#F8()?u1RuXpe^rt3tYE_(7({%9c0;;GT`+@{_SVZ4idTo4J;Yii?yi}P|{Y^j%PEzpq)!vtU^j$H@gE}TILUtcEQ{AmaBAb!x0C~2rb-1JT3u=HiH)bq-AcQ8Ac*c=Vy!zlp7w+Znkf<pnd)(%A`^7|`>P#fnUAZO~OynhH<Q8`HciUwd$WOXZiFiN$c8y>@N-0~sqAorK){?;Txyj@poFQOax9z)w@dE#V%bbb$b&4|TbO3cH(P>wjLz<wrfwL5QfV*WfpdCCUEms>|n(P-RTZAe1RAn9sVASxiI5yCFpdFNhU21ep>oLKiP+Clbq_Pi9zg(yfyre%m36#NuWgYOUPoRJ>lD@TNC`fH5qK_dvtru{lcsP-9rDD~5U=z`*52`fi)n#YDK3AhreZMGR_O2;D@Am%LCNhImRjSZt3|}nF6?_nw2D9-Vnr8SD-{R0TFz6Q~o`t(x+saaJ)1Em<`#{&mkGh`ZZ}BK!i*82={tlXsm-_jiiC;HnpiSx^=i?*v9<btyd!d~rgvvD{Z@T+P#rspOJR3>fp@m`#Ov;}vnB+cy!nMC~o(M}%%F6v=?S*gA+5Iqbb%vF->WC$YKO|iGnw?zmq4PsC{Z8G&Cg)FO=c(uhwH|IYS2`aH4ubS)OR-4;th~k5lP(x1lrkZxJ@pUb`&&8=0eTi|G>*zcy4>A_mZDC=bQ4Vqi24UQLiPmBF=}!vQop${J*ROz{sXD>AXa0y8ps=}(w+}B?UKhJq@q=0UR~o&Ko}Y!Y<372i8t=Rj2#i(%Dn}cPy(c~Pq$IUPIRVY3A3@jJj>|^adxZrT;l2Wdu1^;4}93wh($fMRgn(gA||VCV%#q3Tr8ljroGRANPh+1mykCpQQVmb+s}+At(svudMvT*mp+wPhLzbh&}d1rVsk!)`R;L%SY-UT+0)#f05ae!W-Yll>eNi<yU{t<f;FRN%s@a?m5(%jJUvQ=nI8v=PPOR;HjPPt6Z$H<?G<oH{K3U9&)*Mg0jyKb`n+^V?QL*+{fWDzz0*vJ6<*T1QhCrq7f-D=l)^9ph}WvY_U{WTEKKRhQ8DgGL6whcl`D}mctFKCrxf_^>}s_X(;-z%8Yu4%YO5FyW&e;AvmJ_yBxRP>oiX09Md2n&HikNx%>6QeB)gnZ1HRj+4t!XK0{(UjhJD7Fj2kf_Ld=&Q*u8FNL(NpxsFWj5C-TB)v^K#!nO%n2*K;DHg08C4uqj*w2_qglJBqM_GBmOB_EzrNe{|Gh+Vrg;@h#jftkaiQ4T}$XaB7!l5yt%S=CL6ofj%`5`aB$UXMCTe#OotmtlOz$=mA{yJ6&gyQ2vBGa#$P0rI?|wUV)yo&!oGGm=-Pa;W4(aL37`)vP#*9IfVOEBD)wpnU*SORcOE*-`i>Am&Ch^^!{gVCBXn+KxlT6g-hAt{09?hLQhgII!*D~=T#$iv|=rH&7|qo0z=sw`;dn^%<hOk1A#PKo#TqsMVfcWgM5!^0XDv4M&9W|w#WBUvS(o`1khIDXlfglVabli7I$oM+BIPx1Scsat-;C_cQ676asAQvC*3nCwO)&&Ad}pA3lA9&-t%T4u%YzF+<pijDr4fk)fj|t#+Uy8bm@GiDgHI1WcR?g`HyP==6yg9a8L}T{i6Ox7GW(tFE@a_pz{5Q$fuq`UsNKJSv#!a7$sol?Ykh||5T}R<aS1XJ=)va*(snvB2#Uuc3ZL!0+yHI@4&f4H}nPlGr)0|Uey)VC^zwaK`wzJ=<SY*%U1QUl3^h6Fe)ubk4zZux@-MJpn{+q4PS?#qDLMIgMAHh?erg4j!u?m_0z!%Jjnf0@ryAzCRmK?vp&tyiqEsuA{l<wcg+;{5p0Qu;%7>zX$-uOsMI<37>OcRcYr=vLz9Nv47QA^sQy%(T_}~JL{&b0Wi)SN$Bb+fj7f*^i6X9z)aUVXG50Th_I-Do@|HZcR8ojoae*iT+d@d`mf;VV6WK?Hkqt4cp8<3MPFk{iTOgL_*}H$*hGZMMS+;F**TbN>%qSRZ?DEcaIHsB|T#Gq};?LI}W!KjA`&#-iE~uCVUz5Zg#W3)<@dN}veL&b_&4P;Mo^G12fMNV=I|Rax!Z$rQJW7dp+OC?;*3j7~_gbTKPS?S|Vh-KnV(ebF$+wG;sx^<&BO!Ff(Cv4eGzxEJXIo+Dt@-e2kcv=9(r{Vf^5G(!S)ZyX`<ai@_Te9EWa`A|3p?q$R4CN-Q?0W>X5Dzmty-NmK!dIk(Ts7kB*9{Jrd;TJTbYn}X)Y)vo)q$!Qd>4LiSqMXhIus*?h^&D(x(5Cfw16f;Lp5g-3b5sg6bVdxz99rfu%Mb93(s2r+#*KDXN&n^X-EZND8kk&HBI$o7$qj;s1~V)%72V9UN@<B6dXlx^sFmE#%jV>JaDP77mbpmN&2W`@9{nPeh8GJyDcjAKkE}+?`i?+@@`bgf{PbjCz{ce%g9&#Ef0@C~()!$jc!7^^w~8_Ct2sl@zoNK-xNt^?d{VP<5+Bz_6)Q;L$VIOxXZW)9$GpnW8?8P6hNBUTpkvisaWgd`0{-&PhpaP6Bhli}~3y%xDK(L!(f-Z}Pa*lIOUzWV3P!PzYAt%u<f54Edg>+H9TtIi0qDmYxvrxb;<I3jKeH^YEEJ>%gbpbn4>1_<B_QR2^%Oh-SZVSD_PSLQt$~+x~nbNkirfCPa<a>U~l(fHDzy(h^(%q47h$L?~w97b3X*QQE4q1~A1rxavnv?~2n;krdX)MDM_Zw#S(;u~Al8BiB-*`S~^!70ZU8Scgy&kp-E>JaShg)l@@qIaUit?iF@?pCG+{o%vZvKY!%$hh{b+{R0gyr^<-xJo<sLcnKFvC&m?%HpGPnC1e|2h{+j`plrxVV%!0P`Y`~ai#E3Vtup)$I>ktEFCz*mOobLV58sSJ8ATh)cP;Uj+^_-F4}0W>WFPnuENF%4!2hb}WL54$4x4bBI0u#^IFFm>4#Utl09ZG!Yd2dED0rk!g1^TEs*d@mU{faD0J40Vo}%;3Jk$}%Se+=xJ>EmiIB99mCcy>DIT(VsKdiU%hM4rx3S?#AB=^P8Y`Wj{@(zxrTyDG-fTDFejaWBko#6y`fs<VXBzH`a!<b>Tf%`{OCm&l}ZS=+8<^;G4a%EN&?<!(8eT`G|{<d5<b(w}Bp2<cARy3Hxn&1eiX0IHpn?p4wpb?%EW&+!Dbcq|$0KGQ?!MCv$=dVj}XrD8=vyu7W_cx-(>W)RPP-}rMH#1N^{U6C4odg0P5qP$mx(0S9O_^r2rDnIM{~+qjA-VmX_i0|!iJCnd9j#P+JJG#jWJd0kOMKm#DX85Y5Rp8_0R1)Y7~dvP`vE-)wu#lZEAxrV3r}<pbHpqjiNV#S5ycZuLz7uF^Rud#hSU??V2Q)h{Azf7es|zkOC}JoSA&WNKqPW|VquvEnIBoGiH|_gX40nA786TgTEG<t3(oTl_UZOX;V5w)%r)I#fT8o-e>v7Cp_Ifb56GCHXE+mx6igtLYfEtyJ(Sa8&Yt+E00s2#w_KkQrP?qa5*93_NxzDCk+b6{yMf~Dl4PJlh6H++3}UEy>Cc&}20zlNbvdYdN518r>0MEIaRc-_D7~R~+<}~vK)n{L-x^xpLQ^@`iZ@}Z4mh1ONCBCTVuh~r+O|Z7ml+fo@qWI^#%`9$9Dlm=DxB!FwG<s{?eaOJG4=-__rnkY_L2Z1@qz=xmQ^^|#k0G(5=LGy>7`kpb9Udxd1@}VEdm$Gv|ITVy~v#z_$d4`N<x)I-3Kcg6$d1w>78!0{UamR6Cc52^Z^69o5Q@$9Z9}rk-cvUVjF!43r4>z|M9Ca{cvGWb=34m6N{;D`9T&V#NI@Cuah(p9f!I2ZLH^Qj7QAk2T>PK1HF#;!W)C6gxoGLki(rg-@$+T9ajRHAi<v(gS^ooSnxRfjX8LerrPTp>-crsjtm=`s)Q^g6|zQjd2Iu^*7SvW0swaxJKzPqCeY5A#8|mCw<oI>Ebxue;@i*10>i&#{I;$<IWU|DkcWvd>`tO)Y5{&yXkCMVgAVX6m$_K%Oo-c%a1eyRl_#lKyFln_IF0qz7Bl!Z#^2i3070xojt+oukg>B3s&tSoV`|6b#lv=LRE0T-HSn9^8wY6MXi#nD;C_xC#GXel6It8n-qL+Hu(s6fYe%ySO-~s1w`wP%sHtTOSZslOu$oexfPmeB&svwWFXX>h+YU<7`oGZN2n0>YT<fxt_a*0TFO0<i9QL-vN+3c{LzP5yD@4|JD+84T%7?vAsLwL#A-B1EUi>hHtGGG(=5><=ro<^nk)otbzv1QSSTM49elY4sONy{h9YSBhPJ#S3V>68{)e#ptkj|Xd9aZ_=ee*Jd%n`X&W|BFLKZZHTzvG5;o?1OgkRZv?LIuy?_1hKuOZdRc@$n8Q>3`{A=a_nR)30798h7!u5nMm&m^R+?c_K>@v{!1GC4kJs7nHcawp|Qer;TTd%@;7a^rBCj(NqCl+lXxv|BaOm7bBLv)T!Z@U~93jAdk-CWSOjVR(@Hsb+D#M7BCaA@Tzv56DB**d`BprPnANncQh4r<h><Z^(s$aJ!66dkt`k9<0NeDEMCvC(cE!*w?+p>o22bH_}`c_o_8*0@!2xvCQd{vAON7UKa_Y!Do4G^=8^ywB5KEk2w@X8BkYvGFnSknT`BO$qb;y6$ys^GK!)=MZP|@%i~l+1w39kJ?t)tf?Yw57t!e(vyj`uLi{ckB6OyS#`mt>tK0Ta{_lSubs+CVd`%bofq9u}7LC=9-CY7Kz8hOWsG*Kn$zA7G9`8kxp>j1Dmr5=O%E+$VS<H$xUGf8nUtc6<Gagp?>KcgK7&y3{1Ggmdld)#M^s?0Tum{ga%WSc4|G=jB|5t%Ogm3WP)26T6wd~$PdfVlw&A36YM?!|yhhF#@K(ik$~IYydcAb>H}w_OGb)7$iXB`B%*B(46L2A^g5zdR0d%cNho`~u3g#;FbB$9RE54}QayW(XmmHHZ+e(WjM{Om$xLyKE7g7E+Qg8l}MWMJro?fKLV>Y-qH7s|^|Q0o75vo0dweOH^?Nm#`^G)G3LZsAS8p5{iPB{lUr#XTvdpO>j1fj}%&TsH$Df^fl^<EuWK2r6L{UD(pa-eZh|NZ_gJ?I$5!ILY|}gL5Rr1r#N^0b76_J_%Gqs*#mh|l^G*dFs=&1#(}E+P2jx*M6oPh0)n?xMgJPLRNayR^&mnD2LgwBK<e+RizPmONS|@YP)PWc{ZhzE6`|>s@;g5nR@W^yuE$P-f0?P!cqKPl5r#O;C5iuvetFIAEuLxKO<wI3wh<4m`*qSFU2TQ-=DYSGaUYc@R~p%yUZ;cS0)XsGPxS&h52yh|-uM5I{$7!?90q0>plsr=x>3<P5g$wRu~-=#fyW{{K^nxMPHiA*TJRKx0=S27Njsy!{YJT<y4V<NPh&)p(KKOb`cM+p4NHKtDeS3l@j6GF6Kc-cAmgW+$!z>{HwJ-z5GpIIe#4B~=xSs(9k<6`AgoetwO0WtUhs;KA5>w9q;7`*5Qi6l1FszY<_Hw&c=yYTHCNxVWaHBgku2#Ru9Jk4$9&olnGb-+WXr3<5255VFu&&<?}d>7AJVY|#k9c~fu8xPJ9j!bF7lsW77c5di<`0_zJq-{tU%O(*b=O-{B9l8=5dfGhp`I}bu@_(uSVkIe5ha*h|q2a#~=*=sYI$;&@Q0VgY4vD!tHl|C5Yd?1<og*6}t0CeT#c?#urKASuq=YO)_*o$kae2D;Fn{{A5{8aX?w6sZSM>MZ+HH4TLs|%@m{D1FZ3d0(C)dl9*0WVi!1Geuq+VRw$J6wJGQZ#74k3(Xp&pWihnjkRrW{IX}8NSuM2({QF=`mY%Pa?8|!$49;y*ud!zF1U|zVtBD^vfjv2C-M0E=N1o-;bA$89?MtC%aS0eyk~Uckj#Wk5H^g>^s`))a`T}axs{*L_zp)e{=CZD1<J5x60U)Q?p_cH0ttd9nxFdiVo-dsFtZNmNrw0-NU-P76<TAIxJMicihrgU7#ad1bm%9r)-{6JX#rK7{B|fqB8jRh(SrCzeief=FKvuO|)lC;r8y7EwlX0i<vmY`Hu<%Al!eB7hW>P2;7kZiJXu10CsF&UP7EC=EJC6wfmIMAno;q^o|3r#hNV#uReF5lOi$!<<a66erB(N9OoaBu@N2lRnN#9v%;JS_CZn|+)JA<PoRo~lT$QK>9db*La`ryiMA4&8&QpH@(J}|RNFfA1;Q35a9(Oa~cLlC}1+?A;o0ckj~KS@2J_yD<4OBuI2J4ZQyBo2S}W-?Vsg{mT`rzUB3W-XHEOo_^1E0Za}mcuIG29zB@Bz(v0@(~`uIa>v<aLpnXz9dSL%@iTBqvbNB!G^S1rPlh;>crXUZ~#YyqUa6nI{zeMY0y8>+BCh<rziYMaOj_|^Hmp+@}RL-8BA^#nKhubE@d>KCP(Uv@V$P*DUXwk&Y5UYuhOm8$LCr{KQT6)-fJlpuui2rs}M>S8|i+^@m6UnB)X4*Y1+IlX-ko(Py-dZqmJ)Hl~?I0p}#)mH+bmY(%Ka~4?MHV+eCe<e^8^!VGs(al6zKMOvz3L-_5)u)=&C?X6bU4oK!x_Fh5WmfNMWZ-JZF5+x%l#EenG@8zA_1in^l&GHelzEv@8D;z-?u94|V5Y9+p{C6MWtD1V;{J@s@3Ms&EjXu=+^>NZC7(SR9oYsBLKJqWB<$rv-}Eh1^ydR8d)$Mc&WVZ34`LrpU;Jt?-R1GgMk$`{y~tR)oI3L{Y+__m8Z@}gOo9GC&G&_RK2HVAmxAQhQwKJ!*fGfx3Opu>KzOpsmy`u)f^GI*_ekEOm#)JMTS1M}0TQldg?bJ8!=Z8_IW!B@gImVJrcP}r1G`6~$v-c6mq%WaPD1ve@AqU*cg=6CDdZ+nt2_cp=UwwIAmeS3Fzo1TBh1iKBq2qnkubI%&`3QKlrtkB8y*4_erH+^*9-fWnt<F1~F5p`QFETXdA+^6YaTyqBhP`@xNS#vD<yCq6dij~=8*Nr68(_|3+POPEr`gOhKbzJm$GMy?(3vIDnr56J&85jzC)DjTFry)_CV$7nyS^C8^rE21}Kgp73Jw><<4Wub6B$iN9Lg*}FhV}j{rLwB2d^Om6E+rFk@0BZqqt@>+x%G|~6^2oRK0i<PhHXJs5?U9>$p(QmyNsSfjlJU`+iqnkFwbjlZ>V0(_4}K47zdl7s9sE6aZYd40O0~NEPI0T>Y3H409u#SvALexk8~~UTA}y`t<^v?&75ufmW{f|OR#x?zY!p4N12y{5s5-zm7vhKw}q2V2CLVJd(&h5#hiE#lX0^f4WK4fDh}r1z;lo_v>xt%r7t)eE~E`O2XTwSJzN2?W`L7?0J-)=vjd{rxS4jQaDB{|up?ClEE+MvT)HR;REYbeZxeCcX;`AlWhj9I$sowc_;r=W=wr=1d=R4U{EMjbbHmzS%s^oS(`CmWkSUge`0Bq1H4~nav5W0#u@+eEOdG1nq7%Pl5HQxXj^V5_8%HZDM86j@CT-I&SDnWW-v4nKd-r#A+ex_T{ZbEX>boJ*CcIS9pmlMnKvHtJcD#Ml1+IU+XxHF3TE36;)&ZVjP@D=z#_+bJV_6ZzdL)&Xtwd;Pp8Z#(6_NgXA}YECj-Bi#Z5$|u@<|yXC^dY=K8PgEwMa-e?fgAuaA9VgVYbk0OOK@z+;`40W+FzVo67vyjRFnM+rcWe#|7`|<_J>(9`puBdn9bt<U?QyLo?hj-msI<sXKO(XWEuCMo3Q%&j2puays!$HGn)r_O<wCel775-$6DI8Rn>i<&*1t27ye}F%&FyC@XYu4#JU!Obv}9YGy7An_0#VA~@3(dtPgQx;P?;l-GJyvP9W($V41TqT7a+zo}B#Baz*qk)bcSKb;nY;(Mj)mOD$q@{9Ic5Ir|j{#rTt!7RJSzav%w6WyE?y`syxts8E!kV-?%XmEmo9|C{iXEyYjXGOc}()yy0JHJ$GIE<}34M_;Zq!mMlEbm^!KkLzC+-Ja+T%m#7MW{LTc^-X7vA+j!sMHG~3{hQ=>gGCG{TUhwP##lU>BV6XcRRBS75C{gb-KV?vNR>q%;<w~(YuY|#dsGH8L&kTk9NdNXYf0~=66ivBo(Dn_*JRE(3#S7)ja++DQ?zpz%_1rifbH09uon795*%HxjwJog6(RUxnE5xr$>8Kknb{xxQoa{D7{di$tl~wWpT<WP{t{30rr!`<O3ZtK*PJy?OJy^N&eXcO~NaZmd7!bdgY92(HRv!BqIVySwEao_rM;N&p{P~%tDxxFK=Awr_XY%95#S3WLo&WZ0@H|tz_dxkm-o7S2A(y#O59Tv5Qnr!q@UVcxLPwi{cI?CGyCT`nQI9j>0rcrO@a=!VRazPB6?WF02K~<cOMdJBu1PO2xQW1!JbfhuNgj$keUtiVB`4$`B`^oLmgVF^)58$^1(lF{*Lm9@)&nWDV($f62j#PImd1euXNrU<Q@e%3w3?6l)&X=7^60yY+s|W9)_vzUM6E^Ic5>n5^L~LwtMY1AihPKz`A42~t%})_1rBS(7EH<D>GngPI|O935L+oH1SVV@0>})8lDn^(o7sVT=+mH4MyZ<U=akGl~C<Ob?2|lPh;@DwEPYdxLrt=VfCXF{im>8+!@@%$+KzNoq|Cvg~1coM!dy&F`#?3io4XOTqACF3W0jJ2tg!u%)y!uD10`rZs+%HRr?Lme1ktGw<e%A6%jb34UkRN~y=^#$Q|f6M*KNQOa%uN3GGU*C^3<PB#lhe|O*1HFAQDUsme;;VuMIgIcC5uHrDfXwz&*(0J4aAm}2|5lGVw(%)o|rze`fX9Ycl%h8_mwzlh)Dl9VI0m6b+(Z<GyJW)3XkG`F0RsukP`ZYiUYqYLqLZAA4ax2$Z3>8~Qb+CLL1P^#r0Ra?wZrYcC%q$rmel4IGnbQaz>q(JD=}<V8g+Xp99ybE2Ut80{)DaX=qWRJS!ixYm=H}IJ&&tuw*59az1Yy4XT6(#?3;CQA$LotA#FWuo)4%;kCylL{3UNjNO#q<dKVopeb+avk1jhGaDo9F1@M3|aZdxoi385}6JvfmG=x*6yN6ItQC*@H^iKn(*usVaU0scZT#)BIBu^tvD$n?h&{zv171aG%4nw<wA8`*<g$i%lu45qmvw0tf2d(KL#L#qL5-WX7ja!_oN$m4}MZS;{6N5IY+?O^E!qF`s5#!d}MBnmYmfX&_4PcYGv*H!TGexjyhh)07MDPBJQ6mVIuh__rw+gLd?tDMArs?uv$2*f(F1a+mpy?cZ2sW&}GRdfAOajiUgbCM(SoM7fTIlqkuhk&BbbExgzK9}c<Xb~%G1lM7#tW5^|<oRfV8FGIL$Q4h_b1N@PukB!uld9MUv|#H7DPAI%X~Y=>gvKLv4k~f?K5PH;pYO3~={p2{h_JQqkxJqNQEn)L&4Ck#M{5<v%x6Ya@?<+d)UH|3@FEe&<`-7Ie<wM~L>7nO$H2tCBj{xYx9&O|07m%!Db+pCraLKyjIZ}|K1`tFX2|w(pui?X9InftTIfKeBqZX9iUz6u8u5+ACJpqZ5i$1Sv-41eI%*ku@Gnv`Iod{ih7U}SR098uW&NI;LMti@;@M$~at1NUla~=?)`l9FgeAhAO2tO;aNNkE65cdwq>Td})h}DVoOv}RTSnE%7EVdL-(3q-N*!!~_?Q)g<=Eih@ym=byBS2#p<eG9b3sloiLNDGOC4<SI_CU4l{_+t2*TXs7M7da5WGIhy@&w~ad*skBBlJDWF}V~RRn<3b1EHOrejO|=QF+SG5h8><W|v`8QKj;nr53R86ab|-MgjJUH&-`^jNG}g-yy70xPGvPcCRubHGH<*n~Ga^fKrWRQgvaRZ{ra`7tt_Vx80pCf}eV@WYHa_n9(tV<fKp9aehL8I;W<F8IkKuAeJIoXCzi<=7Y*h-4*k#8CseY*!j%(UA*BBIR7)b0f|~1#<pk&Hj;FwlHxA7U<&j%FTHZxBNa;(EYwD2pmeyEi&arT<pDad8r=0a$!}tyhcX@Jw(`Boo>Jqslw#O9uj6&3rFLf#we`ZR5n>ttQLxB>)!c%d*Vu{4{Zq>BLie9!F77-th{?APhDxurOuuE(L7P8?!L43P3Frx!KpdueE$xu;-(i8n%q2=qsu7?ailc&4&)72lZ$}aTjXL+B&ra!w>pol_|-7Ol3cQBA_ss=@e1eGh2qs97FKp>P!q3fiMezh>0Xw<u9Iq)_at7Ot~nUH;>3<4d&=Oy8%WsHLB{ftyOOUmzZu#4o~;wf-_b8;lkq`LC((%)Ra$b`Nv3#DsCW+u*FPxV$TzWKB`p3Ssj>BdMhj#xI2(<u9(s}nsJEa5sNa94Hsanwf<)_f!b{A6j|g97+~F1GMWsxot8LW?7lS$a;36e?vZC`lNper*G0+5iR?B2T?Mq2MHQW-($-)c}Bn*q^p;Rc#5D%$MBOFdIF6;^jgWfO0Q|%<4=vc;%5POK_zly2FzJH=2!r0I=;eqjDarBX9lVb`$t41<B;Q<|a8Fn%NcJ@4){jWk*Sa^ZbF!EPW{7W_G9~*nXVjN)1$^rC3VeksKz^5XUc&Z}y(M=IC29SN`Ci$-MHLNi&I}AG&EQ|uzW=?#j%N_`UTjBx7Q}vQ{!qIdBBTT5^@kQQsI*y9m^ks}fG)>YQALWN=G0fLT9Cs0VLXxA;DMBVUD_c;_%^3}44qt(^h0Z45=jtz#3t!`xZ4fqEH_;(~d0!)In+>~_0NJGD>i!U#3(S2Z3TfgIzyVk|X_(nUcCnEJ$ta!uF2<!FRxJsJOG?)ui<Cpg99=_iSfs$8GvZs3xF|#;C7k?521P*;)!p&*m=$BHAvt-Pj93_hKf1+MN8PcVEaBUV!kNTs=K+OnF#h&bH#8D7meZ1ZGm#N3gM|2A*xX}-Sx)OKgc1q~og6`%E+cvU;fv4&kkItUT}c0}h*Ad2&l7zh>f;J%!*2+bc@)G~H!a4jCrp)wgKf<T)S*J>U^;v~@RVQ0E$?u-#d}u=GcQAUFJY}(<P=MZx2n0=I3=Im9u1eoQ2<=3bQr<3SO!TjSY+H~;H;`^N)@6of5x=ZWD_aFp0@Cokp}Hxvm%t=8A%kh6D@IXO9GQAenBw*h(372L(#{fA5~jDwt+lo`P~^;{FK-XeizaBJ<Y0Vc=7!cWaPff?KKY+Dh7Ek{J(@^)UBI})hO>^zT5gb0n)Gx8=>nKQaew0Q%%)~mmD%*b6IHLwV}q)Bme{s5|Y@MB9LCgK_KREEraFcVA0fb4`a5l=c1Th<X)g?XXdvv&n})C51k7~m9Z04Jy7<U*KOj5XR*ifM~F#nGyv>a;oZe~ewVEdbRdEn0AQ}NM&O<<59oRY4a{p{-UGk$9ipG(`4Jt?l>ju&<whU+*@q65<{JDQAk37JSsrnPP`gMTEyw_BCY_U{rBDEsl=P&&EvnSH@}l+90x*-F9^lfUkQYwDNDU0Mu%?QrCOq4chm+7?F<7)E=ayKKyA7octd5#VRoE^rn*ac~9~B7Tq6s6JM2J`2rk+|EtNPTCfBY*0P1K&J9HLo|F5V-82|=`{M>@4AjW^8`p}TIkbYoWwrna+%oYRi|Y|XF36k;H(A=~$9w_anRD!n6f+JA`&2Rq~ff08PgO<p3{Z0v5I#~NdgZCXDvTE8_oEMo}KWs`NTanUGqE)y7p2bkc<10OS|>a%TW7f>p)syP||g#JTT?0jmX+vG{oFE1HBdTnUBi=blXD4Sc5wT|_h7Vw;i`@cNO{x9qXh;}MDbil<r%ef_z`Yyv0!Qk%f#d(VO(lr%{14(*%)!DSrz;Vkk`-2#Dm`Lg78V_ISs6gAs`b#*?oXM?<dC(2G8YFm!yTp7zDhHbH5)f-gIa4TL6S$sri+F?Hsd387Ox>u^$0QR!Hkv3DsI*X-lb-VG&?Olv-t#P=*91-^yT0C5-H=kBszakkv#7^&J1%qH9U2#sf|_}-0fITm26M_Hl}(kLO08Xx*Q{DFKJjj7xA%9rm5UL!2JcqkwGn0<Z<_zzK|u^<rGL>V>`u6zNLTt0aUR3D2c<VJP!%Y%yTDO~+ehn(`npk|g!?&ZAe?@hO~3KTxRjF&lvXk*$X^29vnj@RW+^-&3#eQ+?SxgJ)Z94Zf~DuC0g+;Bf$m7k@YD*BPrpTMie?P3t+#BwYqJBOE<+Jy8}WjA)1+YXEl_ZU47{GaO8r)23EVDX_%<55h6&jcHPx-&riBNT`2mW=@E|lmjne@$<0uWo@QzYKkOumJP7!~^_k)}T9_-HIP}8QpFu@{|Oev)l`Q^@j<+|(W#+?fe0t5m90y{m$4zaO10ydiRF53fQ0|FTU1qnm}EmYuOyZn=zmJ5;VMGyfS*C-OfmX^=NAix-75(e$ZI`Tf#y^F{s9jYWDbY9Ntayg{QP|JFjMWaDW#<IxZaKzC_77b=ZoD8(c$fyGo!bG5IL}gd=+R8|ysaam;kH&&UBxxXRvNXz}wKOm@)nkJkN#bZUy?877UW4LE#Ba%*lmOd5h)4Pu4@FO+`|uZvBFObw{*O6Fq9rZNlBIJ0l-B2KO%pp@oD9r(7(lW+8_Q<ULUayhES`7HW29V*F&UWDAQ2Kt!@&z@^+5p%!$EU^jRAx;3W-8$6bsWo*BA2GC+aEgGK<TGfeW1L0IsuV)~+mBql7yJcI;Kg8`-*}sLFCp`ra+0^Du%DMzJVxebuT8yX2Hcas8|c_i^sYo$4&H&6SeDC?3~Gv!r0A*zsNewjtJr1fy)c(S|`25XvHmjVCi=RU?{d#O8YTXVJsF{IN*?JtP5T_zbzsmRr{{OHbFHznARZc3Z2<_jHqK2F`^z8A|4k^-s#$?b10{?x@_*(^<3<Ea2?uA=zF+;O*XgotfSG9(u<;ec#fXU3adl>#U6=dC|$7+kAfO0y{2IA`PsLSMT1d(;JXde~Z4M17S3h2qWc%MQW%6@xmRF)zMJ_J0MH|Ow>L$kOd+|77wnC00}KFSy0BxAXQB-&4x}3jA#bTqJS7AU@{hvhV(WYp~kF}IrI$rXZF&aBbGSSW~q-Yzq4h?$YGZcZ5WawG;n|%wF_tI<(aN-k7iypZ!OD*#U`?>jl~Cq88(n*BXO|UNR|(@Y|z59*KazlVoEyhPS$0*NFCjawBotxR@#;m9z&c77)?-1<JOXL@SD@j=hWm)m3`dCB7ey3EE<{y=C2c+y1D0wcNt<ceI)?aescg8^iLD&-GFFx;Yb_^Vy$Sc3r8c5A{<)lvEwcJ4+Fy$1A|}NQtmA4Te3jZqj|LQ?=n_ib_gcAHGIxG`8Bs|;zBUtUankDXgN}zjoPXwZmP6K7aOb^k%=@cX_i@Jupec2Z`oqAtGF)}Fw!;=NlGa<AO+^)7~%+hy&@$x2as$LED>0>9TY(o_U{SUkXM%t<j>T{+Uh!~Hj0YAp<Z8UN?rBtE)uA5AT9(*9K6lT(F^7UBSg4htx#d*dPqT83x3ahkY7t-HGZw0Gt=;2jm(|+Cyg<c8@mQ%x$<HexrKnd|HO@%+A`U7W6UXXD&yOzsW<6~tGG70!>}sJ1$Ir}e%wqcE)pmes^Xf98ihjPT#o|-LXI%)J2@Db8w@@G3qb(`HHDhKW|xf}`+igH?`Ozac~b44CeKVundwdatkqrW@T~&+6iRn;x|LGO>pVSUhg<c^ROKj+a-H`cd-DyFlv73<rm0C*XO@mBrA$2_60$IKtMapphJ2bF!$oG%x@MV<3lX2qqGXwQ%=M8ZN&y590!KiBU^#TH9GJ%uvl_0(ff0#dT;M<s48uqiQU^<bCP^NU_4zzaB?;80oDvBEB}Y%j0y!FTNE`w#kpt)wJqQ6|A`Y~oO-9CADp4SLj+|1YiVYB#C<v+OIB!N?%?%Q(Ivh<x{9)mJP(qY6iM{LA_O3RsUTQOQYt*y%Z?1ICT<+&i8JBhSpRL0KjPpU4{wV)Y<RX3q0n%MpK(35gKg}}Ht7q8B2fAH9226zvm&E4W#@lc@C4;g<t>IR_%h|(>+7JIWmd|qiKcVomSVE8aqtur-GZ!Qz@Yck<3e28L$NZ|5YmKV3Ged{ESvSh-+4&^5vUky}#`mnoo;|cZb}<6MdpRlWY7`5r_srv4!&Ll*v!^Q)lIiGJoxxDYGJ}y>X;phn&Gs}VS0?KZ*3^6jw$pJ{Gz}P@WXg83=WMkA-`xJ=n%?p?wkmKd1JEDsY)8kQ-*k<w>&?8zoXL15hkCaK1`XV1_E=M95gMFM<0c|NA5ruHNx7*E_*bERFBn1Z7HOy<++&@~bXCLHTT%UGWtR55_{SL6d7(HLy{cX_5L8>0L6>Kj%d=cxo2X&u4}80U6uo-YRLG*5ne(Jy>x8q0ppNkcjSNS}F(tEAZMC9Oy<+!#cJ-YYzpIH)?y6gP3gs1w`hI2QpL!>%Rn%=`r<%C)IJKt0goqgFUW?o5EZrt9F#^WwNY_Ual0{`LMQB;6{A3#dzjVFd-4jX~Yfb7aUbSSqR$28@sXR85>&<3sqqxaLGb_rYUVbz3`bXVHlh|wy?{kb>ZsUi`?~$2$qEPr*Zu2H)pq#qWr>>pJnCgd@Z_~+d;`8eGb8V}M;*``>b7G8UPR)!r0dkO|cW3Y9BYli{T5qOunPWRq-=@pTUh}jN?qzN6RVU?2HCo>YKcIZfd#YUVb$a)X&HuI6{H+{SB)43b)ATwb2?>?ylXaamz@|q9o(rVx75~z<L3DgF<JQk;Gg@`bUXq|6+%7!t^>#O>G;G>kar{bY%DUN39ovSf5$S>_vI*tIWYH>E?l`a#$xh1;9+1NuZ%P&FQQOVkAx&;w<*V!&q4RPqm!$KbpO%`gKIz8nDBqfHcaxHg{jz`nN`XWPg%pA$RtLgD&<U*2h>CTRB*7*iJea_!?18DG5V)zLO|_D)ALW#*th`qfuO{}~<W{9mR8_z!`&E^!nRQZEmlBp!s8n?=eYQaX<6r<75Rs200+CFl$Vtb*4@80rmB|k!q&Oi6MkED+3^WQTfB=FCpfC~y01N{$e~AWJrZJS2BT(x1uFm#ngW1eiRNO-v#@xP;rKou{3tDG_GxX}qkj1-;hOF>}TFk@`fV0GTzU29yLVvapKYIsRuM<67PyIqEODH*iaOR2gAn=ul?@<j8sVj-;WJp|~2wAp0KL;OBWsM=lW$I;|BW97uS)FEtUu7`)@m{1UqdY<HDKimsmnqHnlKgOy;5Qk&BTjpwJicgGF-m9qS<Aw-pP*#?S2vkdT<r}h+Q9u5()`a<2AiiZlAo3qtAQb7-0rUy^PjH(?&zlzx-Gz<{mGjUOEc<XanAm9rf#X~QBz>7?$usbiR5=nbIN?zDKWfp>yYIye*3+4synHEb7j^r`Sz0Uc3A`1cl7m)a6Lb7!Gm(@A>4Oi=QhsoqNn-WYZc9d|3if6@_3r3!Tj>Z5TzP&9-j88x>?p79;#pqgw{^@gg1aUoTsWZzkSp3#QjjuZNP$O^K!pwILKg#?0igqg`NVtX>fiL1~x&%bCN?WzaGLyIofAy<I@WXDOfRG;a+zfFU0JlCJe!a$maE;?BQ?Js{?&9$ER~JXJak+OkGN93mD|^-=KA>ZROBkMv%$=j=ddk;|rI(X8rw&yJJUVg@R?IeABpk5Q8fyT%NlggDJfUqY-7DQE`>XnA&b#G42Nym%NC@JhfuDZ_tR@6p(0T(nxB>X$U_$jZNQDt|EFkQ${GY`R2IVb_f9Z%{DXtn!#ujki;jQZDJK_bXV(&@IBc~j&Q~PG}+(ib(Yf?<1E{xDI+L5Q#3xn8pG7usI82h$F3XsDHq#XW@=HW82iF>S(_~S%q*;i=P{r%^^Y>bS>bwKkmFUoBS@gUFk2$V0AnR9B`a#MC}7U)btv7AS)P*(%=!(m0TAoNw3(v_jh7LwyY3ZeE$9JPIeH-Og|B$3JLgIA5hF15f|s{Jn>}<w4qIq1{nfV^iQ1$+WT*FMmF#41g0kIo7Q##`$|+(5?Tn@ag9Urm0kpzo+1?@s52H%fE6DuVYr(LtVsOsvd<HL<mG}}ATRtR8yDHSMxA3V`;FwP(7kUMUEMl7Yr4=!!_VGw%hXyyIAEvryaNnaW*;N`sCzO_Q$4D~hBqRMH;U9<aEM=}u_C<2&NXq?%CBqeuP^D~kZbng?na1!Y6&AK_T67w^AGaUkuh4Mkq+%n`OVU7vOyImA7otrI1O`H`Gok^0O|YmOdE{pQ*1*obP>E*7QE=i;V|Ko-R8UL2?F)eRAiflkLixrEJJs7gx>GzUpD9M^GnopHY>ZKG&AgtuHPtEBxz6`pM<51#6esZ(^NSwHznWpK>D#DSs03<n2>_y|qUF9am8oe@Jy55gBE&`|ed?(__Z7rN(Y*vcaTN*2a=~_D1p(8ApiPVZ@MV1TP`3m(m5Vk~p>G7TE&EIitziXi$m1W)HI<`R#U$hQxG4l-Sd~iBv>_({mg+86kWn{po}l`lRXLC|Qy{vfA7Qvl;QTw_!&&8^k+p4_5Cne;%7>~TFHL-SXutwQ0$W!(K#k9U5a;c(m#mN;7aMlXJ^;V5K@{#>6F6=G+7Yrylv<hIxm^rp_^kH#jBjxW#(UQ{oRSMsQm_IvtoCc|bAdyUrPnAv#^;N5$Ol+nY@fp~#ZujH_TS~FaOY1JRAOEI-$a7rmDt-qoUW;nNEjB4gHXVW3RCWg(7=6k3~iipss*P3!l%*P6cfP6l%zHJhNN&c8|5G#_olyi9@p0@5;Trh96!OmH`yLL%O!*U+5?$qsR+hYv1h351pUk#PyR{qBw23v)Lyhm+AH9;+q(Fhm1zawGr>9V5lK(8K{RbLnjU8t_&tiLdn!88Efd#$uy-KL@+e}{DGDvqKD6z44Ksgkso_dsV8p7AYatCH#$4zZ_~Va#XRTpnKX&hU8MGZOJVxr|p~+@A)?DT?jA3lCc33vz#m4Y-7hY6KHVx{Q9|hlb)2cM;3?ey{fS)xK75oBBw$MR;mn2_JF0jT^LAFnF>tqQ1OPz^#C*DeV{Ls9UIVra4HqJf?k}joTCa<eiiTZ_h%$as3bg(*UJY4NfqlZ|9V`01-UFXLEs725cZdSd*s;$#stTpb+yshx55m^H`yXjWlP_8m*+7SHkY^z&OdAzW3qo;R;3bnjQ=(zoPX%(zpuBfsQyV^<OC6)G|e7CuQb%F+*Ga5kYNU<IlDI@sZB>jM1GOK26c;HZQmc5C<&I^3bfk~~^w8X2on23Vl;(b*<Y!GM;&*K&tAF=-UR-xL@L^Z7T6<A$sj}fgzJKx%rwIe>DrtiSUM7U2IBok~8wZtzH(2|jq5}aI)z#z8x{Rff)D@5XEQ3b4;y^e?O9>{#9LHe(hyebzAKclxp_}Du5bTuJ*Xt0XJCmw;l{Hd&p{ymDnfY+e6h{(`x2^Q@QIVzG3?FSaxyn#$#z(F8?t5%Hz0Y{?!W$i~WD0>GK;17A7;Yuv*PQM;~;^%eWb1SYvX}{E1QOURsf1Q;WX1fSz!u4!6jXVc=?%f>eZ2j%w2Bx6kOGmQpwMziB43k7P5H7l<0sNkvZ2Ab_HNNEL6H{Cs!fXGot@Vr$=l$5Hb|NAGnM>|VKpcHq72Gg1Kzri_DB$#P#0aeSVe$Hw;t{2&(lZ7ZeF+uyNm`vE!0U(2K<k^WJ2iDr%pP4XW{%Etvp%5Xn6l5JjDe1@iYK#SJJ6HrmwmGFg-Ww<D!NikgJvI5tbN_s3bTI&o-jszFQO$3Gz&svXoB%*y)4e&yO&#k$JS<ZHwWXXge{PhxsNS*K8}(r;Qa@4KuCF#4Fd^I;~0|aL>>$=wmvbX$UhT!*bX`i^Cp!wGdq*oLbLin^uXe5{q7z8x<iESk2zYp5ZA1}>>(jH1WZdaPy%fT1dtaZp@9mT6h|;7X$h;qP_C+;GfDDjA&=8M>Y}3e>@4a~2tr1}iU%#5cz4giOKLJSVmx|>%7pQ)KcO6d?E)er|7D;_K)t8ok_~uM;sSvYfjYmDVYJNzw6aLZk2-q@qBpy%43=#*#V2C{`v~tM;RU##+HfYUQLplYMn;}Vdb#FNTSH7`Fj_#UieO03X$wpB#E>WW({~-o!sAH$W1ltyuFfWNEJL=Q5&sB;Ls$<&#3<z1%i6%8G`UOdMXhvxnGR)+jUy70`c223peMV^-MgyvjITwo5bDQ>ntChg7EQ1_-;}aTrBrxsu*)Tuo!#N?fB5~Sqd47Tk35>Z@k`WQ&KRZZ^v<!8gQ=<>Ti}6o0s*-7soTe%6d(%NgY;T7!!<^=ty1qMAb3VM>r9OnI2d~48tCV3R2nH(#ZL2rNY@L=YY8Rg7uX$v0}Nq|%}PChuX~6rC<VxF1MM~?KnvEsnPS|A{+*!!_`j<D8%h&mODU0kZzDTsX{%t4u=tQ;RKJ;NHA`>qkI?^y_@KDjWB_7}DF&XDxx31>`F;`?p!`B_6}b77^MJKvgQqRIiKj7``ox+SiOWj-OWy^aE#qINfmCzXUuNyLRL+wy+ZlrFr7l@WQjjcW1f=!ZSP0TPpCs3C;Z52KM$4FXLxEeMgE9ofeR8PyN2E0`w6C>L*H{@)rmDG+Jb4r2_bqZg<Q&60)fjjYDJTj4n;1YN4MlTQ*jli?9`~FD)B&B%AQ(1!JbH%|z%X|X#Q!@7wiuTHD1gV%^+8)H)vC_Q;j*nX^B=+x(si5Q=d@AYTDD@elAFJ?&=#HgWyyndE0GIuRWVec95XMjYQR;{p$M$4*nCm6Z%}>teQfA%okRM0{YBfG&QT0!Z}2P!<x1Ow|A)m$?v&0U<r`4nu@J`Wm?qQ1n!_+?7|@Ip<|mYPue$`x+4AJs48$LQl6?Re7Me*(&Xf!0#2@x~TdXC(wi?FU;&QFabw9BNE;stHDotF0d2*7@(ewL~tOL}XW?V5&ruh`6?u8%2Ak#oJ;fZk-6i<fe6-JZXNP&>P-_{|+WjgJNmbf`_W3Q-5+*=vAz+TzsxY3<Tw*u#a$JpV<s)~#Oblq%9*BIOYWO&Rm7=*;Ca|{|}FlX(I#S{5?3>VJQwXC5;jv{oZ1B@4O4+!lA;NT9}r@+)w6!Y}K2AI!CvDJkzNZ<J>88V%^qhPI8CO<UU>1LHXu1Ff!jEN1+#|O5se)EQ02S?IbXG5yI-y}V*Q*uy@V4P%~@u}&RK=B7<&*6@70IuI1K`DHw<2a#g!6>AJ$rK-Ih`|$KiE_C}s>F*Fnv?u`??b+7LVLqksz&I&U8hJn(=9ik=Y)A|jRG`o9!x95bYJ6cn>;%0C(h0CMDg?__U2#5g{dbyU_maAeonwfZ5lWpGI`-l@s!m}0DRqjbOq#4KNhj|#{q;#mVZUc0*GMRlonx~G2N_<7Oal6;mSY2t9xLiuTFgmi6}rjdHwAAqJHv$IX1Qk*MNYSbbJ*>u%<pQdKfofeGF(L>94el$GbSm5Mj~EhK)6J_8?+%2`NZZ8Qc#B4SdUwsc5^XV&o`^RU$N1SA3k8%C4FGT1KYpOQKs&sQ}=7(Cz-P){oX#uI@hQQM&aT!-2aIXqteAvXeBeZxG`Gg2uqo@(~cykJ=<jLo~{BDRA#T0Y1XS1(?^xw|xQ%WG2J9c#TacK@0FP$x<|E4ywh5SObr<j)$jumYyXlBf|`eahVD1fdIK_p0{hvj+ae&d>idQ7|a^SJZ=fWY88P;GH-|p;3e%wnU)v_cl?pL%ZJx53&iN|ufE9~;sc~08xDV7KcdlOsoIa)kRJmC8^{dfq@>0|EfwYmRw(AcAN!=6;|-WGWAQ4?u*l;H`o<+b94K^%HaZUi@2&jjQKa)QOc~=iYL^?W%`_2llcJAQugYPQS#>U%sxtb7@6(seC1eXnNW=O+)%Yhx11c+wp)g^yB8oQ68x9c|z_<^01q6U#2u4PhJd|id%_wdp>_|Y;`k58Un=*r0%pg|?F^-6+hcS4qbq+fY|3XSh$8!=CG$$Z(_i!wtL@EL@%8L(E#Y?(Pl6GrT@Xs~zoU!1as*5%W;-=64F1Xj(sOp6@o?{R%YfH*XSLVTMaXT^<O%}#3HC<9M6Z34=LboK@*^GVF?&b>NSr*5?*K^qnd^$9NxfXtHl0c(FUH>Mr?o$muK~PtwQLn%#cS&|*pQ6yHIZeK_9*ed`MnVAY$z$7-2gd}MNRqG-2yXy*^3*$?Je7-*#eH>A-t$x-Gx@b2klY$vSM7o5D1dqN4b9W%(Ipz;GEa_PCOrv;8hF9*o5;2KNIGZ%mk;zfWGx7MNwM`(IjkQE^2hg1=gfxsodec_;*bc%>3{w>4a_(O!G{N4a3hSko{BmS4u*>K5O2SUAjsop#V$xP)<h$<|0|UVs1l3;AD5krPxq<_uF4V~UtoUV09*okgR-RRx$rO+0O}3NnKOsJ1qp8|*(EX8BfKLNJ1fi7CKM5ZV{e|j79^NV;RDr8R$(n0P@B^L%Zvg(qcQgC^t?>WTrg>`J;Mo=j7qZk?+0`}-7rEWv0<;*|A1@g(0nB}eTUX!c)>IazS>Fpkp%o*JM)WG$7`=%IrbTnS(A)n-}w|za(G`tmTOYq$M<Y8iQ~P!reC#M_Aj?N16-G_L*3?B){P>*OYNq>jpM|rN6F|A(??mR$K94R<q742*I`mXcgaxHd~#>M;S1)B@;)BsGFhTBGFTqzE|l=`vy|m4@~;yf=t$(TvsCy2c(o3(qdGt>w^Eh5Z2t(e!4<0~AZ_Y+uqtR<HO1wB8SDwtwLQU<R3OKU48+j=VWOP+Z=(0?et28lf`a^V*`2Rluc$4v0w&a#r+#@DGYroO7pJHtI?I;QcUh{MH!m=DYqd{(lGkfoS$s=GCAoR>{SW#3_|k9*&v8Q+dzbna2-?SaLS3K$Hx1z;qXWxV;@5#<d}uL+`;*Sm(WZzf?Q=w6`U{t(yxHwFv-MO7E0IZ7R1>NIxkpttOc0ZwNNUWGqgzBT9MgTs_I)u#7bHBsv&@u-_d~QH$PLuoto5V&XOAi#>2unLXDwnpTDb&zMKx>Xq`A$vHBkBy1hmMj1sLekjZnCAZ4Ym*18l-lLF|coYJCxsaoPEF1(yVb<fg~_t>kk30zN2-Nc4fDqCr&=kBiR3d$2|FICd2YPbF4rMV4Yt{B#3Brg@a`D8=B47suGt75XSc+Ci9~!(xAZEeweJ&kQ<sSZ+38w2V5+A$f@?6XFSo9HJ^Wt~d}tlN4Tk;+|KZk%D=zZg$&OzpeSJA3FoquNuMn$sMfUuD9@ZY#DkK$Lf#nSb+j7ef7v>Rwn)4fvi602x48zsbWzDk=N&kKlRqi#CXFYvm74?kVl)@P98#PiN9g9Oe(-PIf5%GQ2j>j)QLA!AQeTREt0AGXj+NUN74B25f&3C&Jg~usi(0Vbybs@o6j-=VCSpLjhmpRG3_?y$7rMR@bxrKBR%5^IOO@Wopo_+(my{-T{qzD?2_is6gW&11Z<TwA%y+RT1Q>^q$RV?b2Et7KY>;Gi;&8;)<gV>h@(UKgE9~K$^Fz!fRxG$&zqr4rTZEzSdh6dw~k^k*d%Vk03)~u+8s33!4S^<!PpI{ESY3B_1p3l^t`)s<~;y?n&BK5(k-1p)g3;T%C4q}*~)>Ks8v;G<1g(-@q!^h?b#G4W#zSNK-O_=1gvPD_=5nBh6Q~$4v!(6${>4z5mn3t)&aXI6pPeeXjgP@vtsCh-}5d;E;w1XmHJwg=@dP~d-4SY-&O4HBP>Mi_`ErXO73>0q6DdzseERWEJDQt+ExXzpF3e%Za-C|lQIG!lG>L0mK5*J90d#pGpE>}*PYPn?3u{@(qv5yi875~ehqYVngUx;M|&(MGHI9f6C9cm{#My?3s7l?!E;Wnm2rr_8X>gV`5&&$kwieNuAJybv7Ls3vt>1AGWHFsaG5tDiNAg-={)ujei&_*XO)2U*K1D8B!^{l{qkMR<1KB(3&1KE8qTWcaWwb&m9(Wh1DBd1nroZLP#t6-eRpw_kZ=)5v}u{o$=n&7LASTT#)p5qr_aN+xHypE_wj${;DxS_aO=%usIQ9|Ra|EoBLGno5p+lbKxZCQT;eT9?;Uu2F%HOoK1*BxrG`jx0vF;y1&NNq!0~MV2|Eiqs>`ngsF)t*<|&yXf1=q>Ueb@)y7QZNdSb@ne0VWMvtB39C_UktkrMB&^_{?N-qoAE|30ppa~Tb-QDpx;*tIZuMol1P<_(dqLD1+VQPA%I*RQ>LAs8tT)UwyFF0?J+RYT}Yd_b;P#?+(oW-p3TACD+obyPVw)fSruR*I98;#VUa&$zu6U#P%A0@1`&0Xu_?c-4CtAb|EFPh=cC+eT??SMO{ji4id;sjyxwqpn_Kk)qta2Q@&-(D%?6u4pKnAw{5aZ>u@A6VXJ;AZ__C)GkoFmtf%9dKCl5%bEO=O(6$z&MFyf=S>a50F)wsAUCMv&!xAV+Cq^X(WT+phaAEt;GM;16U9HZT1|7T1|HZS=5ydW2tW;t-f1@%nEspG!S7Hx_rs5~4oA0^>z(>~?(j-A+6qqf_DP|A@I7(s#k#o^P#D8d7_e)oFY8tXS<pK79Z>=1s=W6ia>IMcKOD^>rfjQ1YZDpUgQ7w#4fQ1|z&fN$T$zsfMF65xz`?ipbo`jnI&P2RT@-*zFdF`F09SClGZGw=f_8ZC9g@+bC5ulb(5TX8(~@051<@0jfP>0=0zQ<~&<^p<(W9MB)$%lQp-Lu4v1m|!J!F4r%x_tQ%We2)tx^B!0mGMD(ip>KbR+3R)N9g1N@#q?Wm*;;TaLOHD#Bd=g>vPD<28H(p1qhe-EO|gdLeUCVE7F2f2jaBmIepzk@4_(C2M*^R38zELC?F(#aAL=+MlPX`pYOR4~1W~uPdAo?xEr8slcVU7OSA;24>;ZBLGEG1UVaB!&jmEx92<e_I>hVkjNa0(B)p&YLv6;2e$qTA_4z&T(=ayF;0hDhRZ~DYN=kI0xE5u+jquuS))dQ2>MBZa+y=P10kXWBPuCKUwZy4j7q#Keh^0EJf;IOH8{DEQ^iTO=KuOfiTOifz`rBopJdr(c|dG8v&pPC78gv^Fyt445l@EPL4mSj00E336#@43PfY{FBW1rh1Az*e$DU3JwL(0#km>4NP)yA!0{VICXl+O4bHztj6BSxaZ4b4T6{k&KU+x-_7~TZA#+_S!#^ke7Y^k3jL)C(`r}?}vzouCn28emjIQIFq6nB^3&S)%vAwMib#V~RZqZ?Pkxj_kEw9ScCN9XQ<wb%`ayKQY4uzhOkd=O$`Oj|BCiCd5$Kmo*3{zMUNiTa3eq(hJ**y9hiG>gL{uoiWImV$GJZ$+(R-0OsVmB|6&zzPdLQX}|PUu;!B3rV2>R?8d<;X%040%eE(6v1OYhM*UzfgV2o<<j4PtIADL0H_jtArBl`u{t@e2eGDVnYksE2H<lX3+#q-Td)^JY-VPvGgvv;BYZe#d5Fw}Y4fC^SW~`k6p+}$3tk9Y*XrFu>wubI-(-Zg<+~(?hDfp3RVAmBL2xu!+3U0me#Z{97e=MxZz%uTI;~PiA4;owr%;dH-g8zVseA5E%(NEuG7!RpHLHg0Yk6X12^T!tlwoqH3@bMs-U^104*9~gmhY;F06q`_IH4I-gR0F6#r|Oo356IU(2--%MAizCAy-2xz!mkGKgs{^01~#6Ue~HDLu{hM7Nd#*ow(rOGeV@ZZ@I?C?L>~y(hH))QWQLnn3;}}{fNQjKKH>9kM|A5Zt1Ceu@Mg&UmFKKk1NPkt^kO57=?{9dv;Jj4U-xpA&S3gnS4mM2n`liAsf5PXx*TRu-7qj7B_$|se{0p)UQUiDWM5U&_pEtd}IJNjairv^q`C3X<{b`j8k9#0B4B{-|r5g7>?KW=D@&nRyY9Eh3zW7%57=&X@blup1~j<X0G1(N-eoA|FO~fLe1x<x5JvYlca%f0Rz`J_ccPa@5zOyLH>B1yEAS{aZ)Xk;B<0s6i13op``WA0oW<oG#`OorFZ;cE>-`(VQ|R?9H>u;7w*L|sh_6*FTN51-Sl5oC>kruvT&vXV0p2wP^84Z<i8@h3P{#G5L1eq`j~AURl3;~km0sL$%{Z}hV=dva5h!O6OtFDPq75SjD|61YP88PeB`5H%XN+ep+kjtRy4^2#%=zFXrf%~0ZEjw6iXgzWy7h5@ax!<QK;Fn3bpOP>@a|Tyt=UI99b((#i5sN!VozWGf@U&6JJP}Hpt}jeOkoZy8{N|aDU5y*T=<>8n7q$U57ih=rq&|M`}|7%Q89N^%=8I#b!|R&`GdsMVqi=$Ss;)0pvukVwN@ST3Uwz#0oG!=or(N@m$9KywHQ})}^xr8_D4^l23FoRr&kReL*no{zs!o5>SXfP%iKkXa;}SE0Hj-3sCW7p}88_V7m?sTG7OJrRgYR5l;N*Q;BptAMsw&Upb!z(~c5clDQ5y$ZRJ2r}5xhw~l$-5XlX#fRMz(7a-J(j{wt)=PZE5sj5DL!~c_y_RA9x09pl~?HkzsEGg=;bMdI%l1GaXh0XAL%*!ca6!0;((WIobdUwnkiBU+yn%jw{#2Z(TjWJz|rl(Q@#KAVRPaes2l{f}eZki~C&?ldp(NN8@xsLFa#G`#P9<8<YLL}Rca)u^e<hN+1qrmq$Adu1l^$+2VG|-_aZCN9a;2we4=%+>mQ03LV-X^HYB#=X<{Be@5b~vNxAd!?2oV2xcRBHKWgTo<Pl~#p@+1tdcQ?+Bx!;$6zqN=T4(-$d-V|K{v^`6;@RV<_b4ciz+FtG+-nKMB<N&%avampNPW`X}#h+&>AZ?zh|u#m~%g+3e-rEzl~&fCtn!|>GI1f`8C5B>K)s(}p=pFSlAUxb@A5>AC=to?KY+WV31j8pVkgA#?tMU9jHT<@yx=c#0mVe9B^{gX(X=f5rJLn1ndYA~7*9V8W|p}-e67-f>BK&rK)v8_tU2IwgYl|KT!2pO#o;TE0>04Ipg`<!_t$F*B7MD;=7fSs8#V5hsx!J?gYp%*UQfFc#KYibvn3Q{^sW(R)C&!h1Kz7m0mMTUVEZNBN06lh?Eh1?9-R=09rMbDG8{@^)z7#eqFvs2CaOi*^}?wu7FR1YvQ1Q2DLa%j^;lA5KMW)Sx7FV(L@eo=jB_`P&=QE3%5vH_ZDY7JVZv?{KE50}(*?zQx5m$0uFsRZ1ug%Z9|tb2G$mM$!ImYDqCDe_z;OgCZ2msVk&Tvzv8sbZbDo(se$-~~Q`lpyr44Z!?t+7<v$Oj*TN@D3e)#)TrO!xH!t+qUTK+G{E^pPy<r+s}?F!b+vK1tm<!5%P$TQH1->H!)UxPy8Rig_2{5a<)T(LB$-spLLW_P^|F<#iD9&7Rcfs&h8{5esB<qQc%yQ(ajg#VmD^hq%naYnEBGr&%pAxA1-RPlFl;yqTU~)__EPJBFRE}G>ituKF90~YbwBSg@?g3F(%-KqGKqoSl@#eiWhp0THLY|016}*E~+&5*VFVBZXx3fz9<L-&;JOoBE9`I9`J_|xGPOH_WUWR-hRKWDHQCP<ahmiG=ETTfJqC6d`HA}%VNwE5)5i%2-u8b4Lry%qUiu{EfRkdf1kCvCR#l@`_$TM;HDBAMa0|=xg1+Lfh8QM6dP9n8aHZ>=72l8{!lX~mMV~e(J|*M2b|VHt0SwzHtkOVYlfHTlImjTM^1!uqwR~eA~{UVo5L(7Wle+td%!jlJ*$rXmvMdXjoaHb9rJEL*P*Mmp0-@|<?>>0_hF<i<25KN)(eS!Zc~wgt~g3K{BT~b9jG1fAsd6$0*ho>mG9)U4}7cwyvJ1DL;F1KU{ry0Eq<01EtRNvuAI~~RJPNd@A@UAjpMjqQQ0mM2k^t-H<an{x{eSblCG0=(&;w)7yD{@s0FL%(;srSw)w@94lM(VgrlGrn=2%pS^Yy^7*KdlRHuK@(l-{1_>x8OQGlfE8cbEx!I@vt#N|5iN584U8MZ{JycRlC<OsC4Nzn`EN+!cTG{Fxu*cvglH*&%uWEPw)MtNBxCl!sj^BT$>1b61Qx(c4Yux$9=)2qhzu>v9(lO*gx_LjHdXaC-9ZuH6aHj<n{_Zj^DjhijkCyFIOM79*g1r{Mg7YPH_SsocXi}LX3LOUGE#TXmZQD5f?V@kNdBji7>4e`E<mu8PZ*+d945d9@hcWfRf?$g6+ageJE6GRar;n7cE0lY7&ch+G8v%EJxhcsl=*(gs9T>+j6CdRP@^GRVEeYf#ipoH7%^RqmVYg7$kK(8#H345R&j9i<eGK=kd|4lfB6y8t9j7GAn8Rxf?Ezcy^JaLzNn=%cT7%GTofsr}t*B1xK85`Zhp^a^G`bJi2Xu%IO9zjj$O}Ec`Dcwkb>+fNm>Mcs6`vJnD)+_#l(Yt_TMr)oHhFx$ukB0tuQ}r74EN)rH7d~#4=@5R0Uqie};x#)?8>8@Tyxx}03O`#ZX^56o{_;Qb(0+fau-wDlgYZ!^mgEAS17i+lyY2ykgC;4@5at*wFQ*&G`3X2nl(t|)FZSzh2ieU$#q|}gGGRKZm^uQwnzlw!Yehu)i511rITn1PjA8nda*R-O!mz!Uy+^fTm*K)X=Y-^MZ*89ij`pX!3QI?IpmA@uW?KQd8Im!5;KzA2d<X|E0Vq|vKe~sb3l6y63}0`zX(aFmVVBFU<+N3G49$%RVQ5Jvdt051qB$_6hv@K4v*9%uv5whbn2Q7g^EjztS06gR#X?@Pg8Uyh3v67#R;vXy8elOINQ(+t0;WZH)S-O*DVDy|83Am_L!UgvTZ>gA1aNcLi$8C1hb0ZTY|MKuh&u^Vs}fBZR|y6zwt9-x14W2Ze_&fkyFFqWzaocr()_3S>ETBS1sIIdhw;(s;JL0sEU@cK!Qez^@Q0{pp8%Fj-9QMZJ6z%AU9>tJ^_X}m^ACR%_Bn7-k><YB#1mQn=@CTaXp5$Pa<p&rU06%v9!Kse%n;sNn-Ip*C^LXU8)^gptC$yc8xmyz#+3$ZdkV{(7qGs)(Q2oU8IrUNcZ+&DG$b|I?ab1Niq9kav*wI3EFMN|&;kS0@y~SPB_7HRb2oVVaeNSn-@pM$Pl-RuBPUaKxG@(yIv(+@Rj%q@m?1XWLQXs{AVsMSUh9qvApk8SUS2}s8X>}&KUb>=9s<Wu2^>U89qB5DKrAn^PlK3|NRHXXLJ;}YHgDB-<%8JjL4gi}u`MUY7{S-aGPg9sW&M|<aq=8Uzi?i;u973hHqdFfL3a?$ByBPKt#i^pf%e)uW||g00?~aLR8=n0F%RAz05!KoFp(Yuvg#?VWo80liIPvS3`VW05L<Aw3|MUNEeZ4$dI0U?BKT6ipaQD7k0Zpp7ul_zI&-kzZ<=e&g)?`JzAdN3zVr{9`bDEkgo5lnz3;tZG!cv7**bhrO6)@}xrRSQFpW0~cWpnG3#Mf|an@riD(KuJ63Foabe~F}&rgP;HfG#t^VHIQnkgL8D~-sRH5Y++h|rb568YxDt6caV`TYGkoONdwaQY67xMGKSJc`F%bk%<WL;OS+_e8UJbdd%>+P^><L5G50yPN9a4gk2|-O%-`RjFy!lXB6i+r`{h>y`*P^bZ;>!>jbkjEW}nioDGaz6wV2NzNvB(KCUmZWaQ8Z_4rZ;PGW2L~Mr?;~HC%EyB-P&jrtp_9y=_`?EWNg6EnCEmP+wdrVXc$+Vlu-llR~{8ar=e~o7D7|rZqFi2I_$6N%X4(rxFvzy&_)%^ETSP$iof(wgljW@#efaWC;5j*l#g`69t*47boQuyP67|@z$1B#ZpSKag9vl|!h*u^>SSu{jIOmjoC0mq6Jw?UmEGSr>1c1jsz6V#lgbLM3lf>eJ4%-}a$z;+nflD4!@5wkB;LmjW&^^1jj=#{Ak7N|H6Cs4G0I^6gzP!8}X-F`ZispZH6B(4iyquXe(>+?IE){b+k<fKloHeA0$v3|B(6FvyZ*vU9Eq2`9R2Iaq3k`gJeY!$Yy8SfZ%Rb_Shr;8x;v61=QRDhpy-44Fg#~VaJM*xZh1q7Hf0(gMmQ6xrFSo$tHiY={6yBy7+-SzG5_%y&<?6Tx#WaySt&h!#fC2PS1A7~($G1X2feMW#?ESB_s9I?}GUI(f#UNklF(ne03qrjA&@E~0GbtJ;<sA!P>(UKz5or8(qQDhf2!k5|otAAchIoOE<!#NxKYyY@mZZ!@A3iCkr89j?uCb_xm4v&_iB(6A&LvIwR_P6Tp%fL<ciU%1k$j43kdOt*28uSPsD{1+H?N0Zimc%i~ff5h>6O7jrDXp@7`%Xia6J{`-)HUN^YDio0v*L}uC&;Q+k90Z+YgFaId`y~w#aHNfhm2Xw15l$Wt0S;(PbrTV2*4r*4|wIS#h(Mv;VAxr-HFq{VEXQB3VWzjX?2_jIx4`lEsU5Ev4sCyq>tx1t=RYK4Bf2SN~iFx7H;YNQ|5cZ_rlVyZL^C8*vQi#CA5C0Uqqawd44$g;EZ#f-u3~d%qD}u%h?%_%GiZs6$XU|v|T@iIh>|bz07<c90*uQLvib3iw{ZWLzwo-bo2%cGprFWao0(SRg2(F#4hb^3_zi6iB-r5mvS(1xl+&pfaamk+aCmL<@vjHoQ@LPdgFS^&2hjTvM@$ntvFA+A8nf<_|U#~U0I#&w?BSsp_hgRifX>vm+w-Uxt(;?NGXS|(0pYz1MbXv*7Cm<z}g-uv*21oY{_-E2ygI+_ly-)*9DB0x&fHKs+SZw$Q(yWb0|6x!DKFydnbwi4l$es)iKO&;Eoh7AJ*;x3*+iGw~emYtldr^zVY&a900U7+NIHNKboj0yLQHBa^J}O*EIy)8u3cz^GuW{=zaSC!}{bkItY6xEW4Yw66oR$**^-iZ&8>+qVx#4!Ml?z+Q%@@^@gY97&k%mzQeF|o+oekDCYKo+Dh=pKm7#5SI9-kDRx8r`x<i~1#*5dv(&*y>$PZBx|iN;0%)^U%b2RzqrL~$O#FMeh^wcmiXF4QTrVW8X!WNt&^l;KdZZ@SvPB<$iquE6pB7$luw#hku6DDj{~9f-9%zthG55)c_fGv6dRL*7V~k;Y9Pfa<v;e~!|Dpvii%}Gi19Xt=t`z!ODo!x1GNe~^ovlD+PRAR0>or)GCJrett2b^i_Vc=^3^Y?i!Y{rssKg;INyiTvb-Y_Elw8ks2P-G+usL<YSWSE<;0pO_^`EbiVEGjy!YyApQG9+*M&qUX9}+1UFAI~jB9Qa*Y^d8MYWt3$5dobmGV<6&7|fUNu{P3YZ|%<y62SfeFd)dE8|QcQEk;5?>dxN?D!X?+cT9t<0gdtX=xDS8Yt&#LUJ;J`tDUoxJE)uT1{sz#Wsn$_hO$n@BI-a*HVG-E_2{39!nf*YYf>v!KU=a&RAu$mV54Yi#%}AQ;1>5{7+uOSGLk{zQ9ok)L(VlP`Yx5_e_chwvKB?YW&gAAXsVbiX_t`|UEG%cTdih8!0N3-=){LBY&Qb;+*x2<GKSE7P0`?GC5Y%4`RbJ6HJPrh41<fQr6DnTOdKg$0S`KqiYfJJ*Q~|zKvd`?Xr;eu#gEtkumxppyG$xCk4<c233cb0j`u1y@Vo(V+)wfyyufH|1^56qNoynf$K+WWGsmRaw2f9N));Z$Gt}cy8<#Hw>1h9RK=QP!n6_$^+g~Y?D@QBTed-}`)C5oB<;=VSV4eLz5~Z#FFUK5?=@RdA6g8lfa=2o@)c09e%?dlVDJbj%&90!mC~?3>L@e;f2R|TUT0~w9f1O%R7Z8!ZA28^oqMK<!f#Ov<D~FyK0?AP$H80Nb0|f}c>mJPnlb_<^@@-HqIwYp&uj2hBxh?~Ah@R-})XZfb&2LD|<5n3+!GHRGZR?>}$*-sgypa1RlhK;~n<S_rRckNw>?<ko?Qbd8qM``cp~D}@#$-w!XLXB%G9;&p6);qyD(;i2^5eIU*S2yj(xx8~IQB2)Sv<a7>{&XV+4bK~?MDR9nh=2`lO0VQ6nxrl2suRK@F-6ZERVufi9)~&k{m<Q9ZfUdvlm5+H&5GkWrfL%qP5c`ng|quRDMvq6md;d#0!ZV9)WUQ8RK?#&q;#wduVDq30PrHp&~{eP(n8V_S7ZoyyfGfh;lCI40^^@-^#3^h(Qf-2^muYkgIT?F1VETw~16;{{*EG8I{2c+0J1)e@_d0qY|MmDa5zk#6jXw1iaB}X7SIDgw262U2Dq|SJAw@K4Yyhs)vNl=_bZDPDi-?5L%3>kP7R=@J6Ja0o9N9d5wAeDFT)jLRUs%sUyO3lnuW2A~po#6)DYzS8&8Q`f}IZg42hwvymc0ncd=OgUBTas8&hXGx(HdZ8$IeB~HD+!$AGv&sLJSdNY@y>@v$PNr(q4ia-_F7Q%_F{k5}Vqdav$CQDqQNnnqu+gk)o0vbxR<(t1v8kp4xmEezwBbtJS2Hm!=r$~W1@c|Sp&v0RyLpA@eI5cV07&Tj)T|cx*1^DMnj)vvIwhgLBl;Y;8+_^@0d5WQkB4H4JNd}pcr3(iGqFin*he>Q26)%9aM_e~02rZnBzRQ$0k`3!F>(kisV7@Z;U?6m^((=Fvbr%ewjI06){cu$)6IfaTTl*gL0q^bkOCoC5f?)O#2F4K;db@RQc^;y92Zft(<o1E$I8z6chf5+P!Z?)r_RiWq3~MZj5=AebFiws&z9?k*jUQfv&MfaV?N30^A#Mm`nINfGw>+<h57PE0L<Y8Gv~z1X!J{+Z-b73j_RG}D^^rP+*#CUG6SUk80b!`C!YePe>!PV3%*um??=aJE?HgX(kb;C8zD%c-ta=I7<~NUWlc<+LV}envA%0K;<-)X)eNQQjo6<;FZo|(5+2*tp`T5tRzhT^@Ld8!ES;PKGBZ0T^NYXw4&bT>2q)#`^XoS{ru{teOO{4;%8bDNoNHBC^0+(k7ZvRBmim6C>yp5T87L<YV%{CUff%&?4<}h^0d0ikSL@$OYEkYO7bQi9H0LgM>D~14*tD<0E?2C~MngPHB&<*ju!@Lx(*D_Lp#MqZJ=T4c?%ByW^5SLsUTvUqIy-~M?#|U^Ckh~P6PX1~E$9>%WKCO$mrA}%a#@teM#dtc-Ka->!yu!%uf(&y~um+LDQLnqAYLvW{ZJ4OhbHua4Wbyu+qZC>o+h(jt)q_R!&riTogYe=q9ESubh_!Rm*7K}$zd>$KsWVYW@9LMnVX@&#;fbjHX`yS|PZ28u0hz_7r`}#E!*YN&i5Ft;J9E-tiB3Nc?=fJQ5N51`xuD3j4uswoqW<#VqDVZ^&f<gC!Y(wSVUQqu>gj$z)4}d!073ZJk*ZIqsfpZ-zx?n*Qu~Te512Wvp6|`5AY@dB?bENrjEM4q%h(p}FsyS4VrDz0zhb?-je&h;px}D#4{oJr?)j8R9HCM8mcL_%H7Sxr?*-?1Az^c6#P@?Pg8_bhWUhB#gx`0$HbVJU!A{~G8$2~D9}wH?OG*+&#sw5{QE4K$GC5OCQKW6VWYVh$#9PVc4TJ9C6%DDP4`Hr%0r{aSOqh4$$kr=DEIqm>Gr)7s!I0gldAv4~t^v_qg!w8Cn|yBO)Fw`|SSue;CcP=brF~XHu%ei1Vp$qcm2>M3z|dlptLA|KE<5B%$IZ?%KvsuU{d8nuV_E{>8+Gz3_aPngaPQHL&IJF*BJx-^QJ%n{a&g)eP{u;>aPf~(An(~9sMZ&THggpYr^^FR24J*;KgQ`$g%~0&R|5{^NP7C20GqGEYiM>(j!j(N{@CLaN!B)bBbfLc`FH#51>BE+C0E9eXKRFY#K0ktd-V|E0#^73a@>x80BND>C#CT_S@QURU_I_Wq6m<a4RleLPy<Z5;i6r(?-bV9e5?`77U<$#%blJsf;3d8g2Y#27@}-Uc^elI&tu@ct_TB+(hZ<Z4}VVds@b*3s-%CqJxlXGOH>r40WrIb(d-Q8Gs6{4TN$*RT?p4pmE#L4=<>9{dTs@5F55#-$-SC^UF>S-73~->W)#A+6u8n38(*m8t3jwihj?Q#7o}CizD-0X*Qhf&vN?9&{o|e)^w`+vM;4!93vM%Z;{~l+VBW`3C-0+*0X(w!R#TQ6B^SgWm1iB7JCWvVGQ!x^iG96IeGUe$Nw?C^ZR}0<!))N`$J`aL)gG`oW3_Sq^U1PV)NVKsbkbIb3@#6)@td{n<lN4nBAvVyp&lbKguD7}m$O-V*$;3gx3QPHPy@TLo4+X63g=hzric8qpt+kh!2v3_voIw;O5X&P76-z1(1IM4=)@cddTOY}Q4L8dBRZJcBXSZgyxKcA>b<0nY2jA5iV1eTLVDhx*Fd8D5_f<19X_Q332HB4{tDH;xY)$@qq4gjT=?83w$gTzmeWVKToD$K;U>wU4m=}mYUC*&%Xg_a3qVM{nYwU%$ofe3pvMEo_ZBRDxM~+Z?w*BbD;C+_s;NW+ywCjiw9HDq(&(vG)hmTwa;_sNQd!v)97kx;3d)u!2%1H{`62eN(z9Ebm3(kfqK)u)M_L6isS$bCk_yFINlS{&BVR6BnIsF5$P4>otCE&AqzvOdK|&yJbh#!g$9o~wVsFD$YgG#hOQDfq0I2Q4w<`TnfoRL|p!Pt_LBYIy+R5vKtA8UA3l=QHi5vm3V%)I+(M8ajD$MHow)5dO&&)UqRE{C3aUQ04gNCtpO2EO5CEEIsEeLj{Gy^Aff~;J{#jN0|jLN8x98%RikJTVIV1eY7O%-g^rM`L!sQlQvIB}E~3<uX2mKMBo)5&3BO5QqOM}`PTX|AiJsdc)ng>MS^O>h*7BK_sJ9>UFxx=ru{0eF|1Tv=zr>i28GlFRcjn_+}V8Jtg^)}n1irdW*o2reE7!p>sPbmf}iSeoZIDr+NFx>M6H!L>Rp@-D;|C_Z)+fVQb`zto;taF&hef!S0pMKUS&OWalbdLrF=cI$XPVDBjeQ6@XAIPf0p@>it+j)RbetcFRVTT6tSwqdMn+`1cGAx#f~Y_=<^K)_#XhLcl1vZ%WS#>pq=N*sVb2YjCh;gBz3_%he8J2!S@vR%dIlPu&|v3Gzzo&^o)S)puU3<m)UU5pPdFprW0z(hf`)y+pPvxhI3hWdRhn|$uh9zqC7P@q>tL_}(b+}o6SZ7hZKU=IHP;sEFXn7q8q4LZAv`<mHAB97C}YxIoOBN;glLk-j(MJ>|TRmYpoZl)21mN~Wg=CF4DBk#O+d$P+#h*N2MhJzDvZro`bnidF1Mn*=)lHr0wv4~70l8Iy`7C-{bOowQ)?Shg}JW@&%)?^})K&XjCBS8e!5ikP9SriJhPy}#LmZTv-L`6iY=)e%bmcmdL2nB<}EE^FZ2r4*`1<oToXFIaoR%9rkiHWAdGorlqcsve7yiH@b#=LD>8<~p;%x3K$#HLzzny@ep*swfJU^YA;&qKo5Ak?KHS4Pc;dCtlB+N<Gu%V=btDsJQX+T?=@wOji2e$l)MZkGa`N^|utYO=SVJ|Kq5eM#o;d}e05?}ag!SIy@8h7TIx$_QJf`e;;k$b9P2>m@{VwQ#ocs?z)KQP0(Dr<QGd`iyN+>4T}DfC3jq16$blCMv1)b8RlA(X&u((ZQiTG@cvfvmM`E3hm5`+kcBDJqeBo|Hhy?uL~@%@*t9?4G_3=T6%pyP$YHjgVaX7C7t|iPuEOt-^%ml;{*NLA)aEd${&4ca)pI22PBE51C=J^NaSEtY}Ga+p)?-FP6AT~Gj;p-+Os1=VdoC-t3c4S<MiX~qlhtjV^xhb1J2abUcS@$k+V&yyRcfC*34r+#azzW8Wjl4%7?;Y(NhfHVa!4h%YAgSKO3k)&ZAF9k3uw7Hh8hg%EcJ0#EDH(=2|NyB7?*jL_8c(p-K!+6q_hykSdjBa9NgdXn5Q^oNXS8WzmPZn5SWCbN#os`<mP0Vq@c){{GwTj5+z@!Ubb-1f(iSX-7khX}24SZ!<9!h?T?vp@LN;8=A*?bek_O652fXX4w%c6aTNdJ107JH+x>PUCsMCRW&H4&)3T^n|paMUL@XkA75*iNZ<m4UqU2I#&B^!$d7a+dX|g3E03(0?Y&|WD>Jhb*IQNV#v1Czo%GxWS+aM2Dr@)QX|vn63p>Kis!ulQi^z<)xtVQoa=gvtzujHvVU2kM6Jz4CiMY|j*h86nnKE4Xuu=;B%@#%hIVc6W#|I0{dfL4zC<p`4Kr!<nm|-xCgRFTey=7*s-z_-U*MvMEO0~$gb`D|GOG`~m)#7yL;-$-A;L&{BOQKJ;KYq^izc7BGefrk!f&rLPb=swnPjO_RAn~XL$4DrA6fRhlLLkAqBN5~evqp_3!^~3>+S8+kk~tk4v5AglQ+dG7ri+Zoy8(-6sKoX<KBEC02_s<u5Dtz><k4_E7!>SVhdHz%i4e*U1qtJoU~C4aD3W0zCQtwY2MP=UNkIbu&5HQ&;Z%4#Ls`HkYLiPI4<4*Wh+&qg!F!f~#d)`Gp5>O2-i~~sGnJ49TAXlNY2f3<rP=Q&K#y1gf!!{68{<hJ`$82^|0@gnN-I;+khZe`Z5DYUQV>HymNi%#63lmHk7RMOOvG*Dg{eRn%_L<a<MhA)M}&JvFw!S>R^7b`7@6TrTU2ho5XYwCIRNT}TL)a=XYfD8Giz$Q&UC~2RQn<L1-2_H-`w0=832BB$gZfq&RPA+vCyVHo<j7p1?li2idi9a)Lm@-pX0IHWONZqtvR1wm0ELXiUHMa5fj@Pwh{X^dubkL6hWOpu=KnYX0R&&lm6a#s|dS%G@N&Oi?>}};kw>@SGmuXMW6iu{9f$5Z-h_MU>q~rxG?lON0%Fb+{d9%P>pyIN5lP@Cv`(<Y=KXoqZwC;F>$_D=N4JVvWRZG@?pRex41!dWDr|O=KGxpY5%jNFX)}aGROr@IFnkT>&}FI^X-#y{0h;xC|AL8$KNCs@^>$+{8px63hl(WwU%8V*9PYO-fV#S;}w1etcLgD&@gei8k>f%zS*UZf>X4Ghwoq;(1Nan2!DqEedt=&KmM5F6p^F+?4d8;<P5?n9{X|VBtMRGzMdb94`_VXetpt6l=snkUW`Yu4ZS$`n(@UEq2wTVBe{xgN{gTh!FmKn23sZ<0vn8Ad+%2cHFLCfLz(cU^&CWl&3(AXI_k$xUgnCK`)2d3e&<VM8(aJ4@~Ko@b;sd*Mhe0@y!ci`-*@x#RfOe`7H^G3B!wLS#e_=_pnjR8848@SOlpYgNUyO`$fu?#^(Hf+c*rWw8}I;SAwAl}1iAZGih{iMjQk?9vB+S@m{@5zU#*Ooj)a%-T9(o59il;XwZn$W{;Kbne=2pUdm6&i4~}wuK5Fq<&4VW@vH0y)Jc2~rczLpA>?o_w?W1$iGaRlI!+wmKAt`q_WMFtrSihoxg%O<pnEE7Mabfo5v!2kwVjUP#f`cqgs*@>mA%|3983f>FJXJlw$p#yCT=r}aV&|hbhmHIXSfTv{!O%n!-GyE?wQlE|U_tIzEDN_^g|dG+aq4n(MzXd0ctQX&$;h-@D$+cRmmx&oof~ousO^DrS;B{bj)*V0>l2lyuN^Vl5HbM7QYs8dLax52szb1=N?J#CYFEOiqs%ZOHdNT4*ME1^PD}lO6O0vT&eBKriE+PHg!@o))-9_fb*cz#Y{)y(^7Sy)z>CuyU??zHgEkqgV9VSTBVWH~9*>~4USyHWrf18k{Aw-1tj(hGGB?4T53wcQwXSfdFXuB5EKQ`-V&LWxuBQiNk6wc{mN^wN@|TJm=xk$9CMyx73}vM-&n=8PFNnsXFjzAHDlqLSXVYU*fVg*<p_!_oLKYm{x)w80siMYqLN`c1hwW|V%T+|MO<mzu{fb*r#BHAInVzDAMHv5YikoiC`F~AV;ma2ZOqg#5BZ#8A`>`WVdNQ>PF4FAa8nLx}I9&T$FfW6f4g=NhOZD*$OdFpQ4niOR;`}24W<V4d_f$f(qQMGFsrfh7W1kd_sd;qfu;?e<e3fXsIR$1Wc%O&KEn2JCxhn6;0eIIk-{EL!^O!sD#IHdWnAnE)MU4sFM&&+UO}b(zQZ!AyCebD+?ME_lvq}M|eMoPX^shO~Qy}Mkt?9v-C*5r?10auBPQC`D`3N0@m*gLp?t~gB3pny?o%B5*kqB5(ACA%k0?BEf=X2;hEvvr7W<mVm)%AY$vs8sKP-STZ1bjuP4ew3vps;Rv!Xbo^4{67l`b@pcNg%NW3A0ZGfSS4-o#=&FG6jhh8iSfC<&c+<aA7zciMt;^4st>eTsX_tiYP#T&H4B}7_r2lqHSl4(bm2}yiL!H$K0LiwNxsE0c>3|91oB+venZ)W&-#dB^eM>^d`rEN;y`?!&f{%A#12WwjQRPrhctx4ufS2=x>Dew6(AmarSNK*XfTUv28T5q@hL13P`W*9u+BIGT3&D#AMpa_e<ChNN7jT0Nh2u`U1WpYul{y79$Sqdta}6<wrjng=~>leAPHCufXUQ&>Z=_!I-*&n0I3!Gj_av?zLtdEPaXJB%nR>i};`5r$^NhMubZmSo-t$4!HeR&7>ATm3#p}OH6ziZd9{{@ek+VeME&E+IK$4tp5&0!2Yd?({m_(MNcS{`=u{HAjj%By;Rn*@)vSW)kc(H@jCy8qR8?7WtIedbWNY;|Ca&AkRKHpfU3khv;V7ceBDn44qu@>7HQHZvWMXkX}9OHI>YN=D5UkniMMoq(D`~B<~!vQLpjWwRdgo|{&EsbT=O`{aKd{SiZ%jI9JHwi1<(($fpO=eTA)sWuOmYo8iViTUx>O^w=oi|Tca9W-diN_DGAmiGZ%d$m8Whl^L(za_U~1)u+D5`I;@xkWU2_S#>q;&mKDvGA{3y320{_b)k|G+#U{Jya^*Eg%lRHs#^HjapM`Y_62`1>O4D1qlGjO*%Oy(8KA`fV0fv@E=}ssF*D{(xxMk^uS+#nZo*|I^vhl!dfAfdI0*u!5HJK5HD)Y4IDD={2&$XSxEC`>JuG{KxK~Izj3(JN~;@;ytB|rO&;}*lGw%h*=>1F;OL_TjPcGN!tlGthPPJD;KR>T28?`!g3HJ*jIfKDz=a6F`q@MZ}fSwOSV#bV_Rdglr}KdJ<`7P|ein^6NXMvN;h&KG4r=$sd@h@|UGFh81rOw`Lt-fN)PH6E?t_Y~t61A7hQfT5H>PzKqLY&e&iazKz6wLvRx#nyIx5SQ@{L*ft-z1}Q)*0S_;_}&uOyCZZa$o%a?6a}FCO(cW8*iM!K-vqjDccD^fC{)DYar)ow`)B_=^w*koneX+RSQ&tyWCAqHw!ENRk$_>d+m<J#c)J~jg9&Kw-1>6vF}GDIic80DH4KLIHs1tGvL}B^6)soXZ5>Kk-x&?pC}-GieAJ1iiDFYWLVQAKT@duHg_w#uVq-T-R?HFh@rJz_R3z>^V~PJ8uEuox+<>OAEp%!?SJnhJ7497tlj@3We6Us&Hp1_`Epq<kjF7OM?A&2e8s}DVUxn*==z}r!g1dof9RU`B^6C)w!Os^r*cy>F3v_FMrr|8(5hvL-)CIrd4>Xd;!;2E|bhJS>Em17T1xC<0@cJb&#$TU2;3d|Yj@V-xbph{u1w_-P{`Zh)`l$M@RUbcC2deIIF+MAqqMr*?pEZ8UBiX9r_V$T(;<JPHVS>S@+3zeeHlkBz0Hwh|T@G|kT@BWF!O~&cpG_QAS`Iw2F<dk<V@17}!93(Gn@@)Be!=V?XaQK<C1KPz|ChxDsX#euuCHEccrcznYt4NZ<&vk^rwA0m$KIONh^&8$)YNPfHD2E?!EaIhFz6qhQX=`V20reW%X@K@ve!}yU~o3u;qpjTC=Edy5DCo05u7&wnQXkpif=KnG5cR{oEWRQtJ0wvbf*L1;#JDD>C<NR56C~tQ`&iYa-dz=p)D~2s?H_Urg{R+c?-|Q$(;T1&K6_5gUO<|;I8B7z9}tUb6#Skc)uwEnc)JtJ;S!w3JHFv?l=ACKv=T68n6SOUu;BfG&qt^t_%F|@g*3K8<|<wnJ43`e=HxZ$51Doj0}EN*gxuM15vnfcN{#oPWM*((RbKd&9b$h&%|RE0HGguBb*J2B08O@qVKC>+X`3X8ba}wq#~pJVBk)fZ?AW0)BTP>FqC%wOg<oR9ChM<*KBcpwS+ITGsvr@8EdT>v;pnL$OeJAh<Oe`LC}ZC2OOk=bsE{p5azn4GyZ?dWfJzxER(JVkvFc7wT1id^xu8VYEiCo+ED$Z#^m_+4cjJq;DQ=yA7L$7o(8)DBmtmiE)|xizzDO`nNEK&2KDX-MN;tobZYWf(5>Xbp9Lr$^<u*ZyVG6=S{l{H*1-pn){3N<>mm7KrTZm%wnVA#%636CLBQou67%@_op2f;;bY@)1_Z%3`lXRO@^K6ffeY}T$cn!vM7br5X5)tCIDU!Ft65S<nzG9-L}%`#L{P!gH(xIl_1=(TiW)AU7FIBSxVDPBd)Lz*`XqQ^bH4(305<0u)L2BqvUdn=o$>?~r>?WCTu7VfZdrcRuhB{euKI(7S!oXWFInWDxD)PkD6zO=9v5QQin(P&TT|t56z!@GcecbyF4115_+uwR^3i$I^vQpocO>g%^eP_T5__G7Rg)rJNI`(~^uwI5-g)GwstAt;12`+a0JaFNzEG`2$@0IIGBUr3ay&m=eV2fz%U^WD{_(wcLb<O$G{iPJwSn`zqG-deJlu660W$UoQF3#Mx|5oyV}Y~ylFT#=@MOfpY|cfMqv{>BSN+2vPsj8t$H~q4ZW#?qXwKcG-1jaTZnP0>mMsY6Z0ZF}=!#3mP)@Q}P5!YeHKkddHnv|Puz@i?0V$7fII9?pspj-s+@|La%M$r*?+(O71L(xmPCgJ;q8j8XD1~}tyA9hp6$E1ip2I%z{J5@F^CXAU2z6}7JlrOXE|fI%6ge(l+l_+5sX<r|L1DFA-=G1nF|J|2T4`gq(>jo`8Y}Qs&XckT(d8tll=}J*nL^@Vj)MV_FqwnMix@jGP7&3u*=+}~o@?~`T$x=c4maH57c~CjQ~Z1;FGt$K_j8AlU69x%2Z?8~Fm{88MuH%pTEER6CqUe^xls}4dcICBm4mzS$)(*vE)mMPcsmypQHO~;XSW(NRnddT#aAXjJ1HczxB3w}HHLe}TUvNzOz^EK404tY&GsajS+~PYXjH7{0Z)gEbjO;`(-@{%uH<6R9WHT5|J;s6LB35soH{VWmU$!sH~lchIE?Zcd!;%lu5Yk@K{JU=%wYJY=RIqG%j4|T*x=#5dQ7o*V&cmV)n^WgxsjBbQr;4Eop3hH7aDvor}<kOAS`9{MbV8<EhnPozX1{;3$FSsl^W3@gP1s*lZ~3*<1ekJ3T{AxaQ{!ok^vG$^?#%-KoWAz8X%>fXpR|D><*LD)OQFmkZK4xTrBP1aGyqeWKeJ9E=*ClsU1sKLi*O}%Lseq_SizkPOgOv=d#LOuY1uMs5nDI-p)2b>El>6$Z$d1>r6j(u?yLv#rg6>iUgw26uhc4uFUJbs*D*fs!3ujY?1MmOs!ipImYLqo+?Ar<kMDAb~4`zX(ZK23K=?b8IGJhDq(anjz-ITV6eE3!=^8;_%VLDXwBKN1C&K56(GjP(U73d)oxtP{JA{GaWxkJj){dloKhw>-ea;5n?42l1>Fy|8&~UvlAto;1$chtvSNjr{3NTZe6<rsN($@N<cTSGKNT7hF?41>kQdtlU~!*HC$b?2Y3Wx2At-Dpk^~7G$eNZ{7cKN>jeh`@-|TE&R^_=Dmc8Wjvm{D~&J%BA14$JlG(!f+j3@z!DJ6Q_@|!}zK=AEpEtW^>w(~A49%KW)e><DBDcn{e$hGklm(nlsoKsj*-BjLF*bXaB2ty6kkN|ZT89Cy44IV?fsZpT|Jp8lqo5dP)_)N3_5tmCQ$Wbve;w7uakr@G0Gl@UU8dR1GWbx{YSDhpEvg546*aIchQZK{eQCT3y;vDbQKP{TW6@*<oHXMz6`eGCywg1t3ZVT&r6T+42DGURE90B5obe83QBn|{X@Lg5jr*arpef(PWvA)?afQ{mar}k?+;UH59<YEsmiD$|>!wrQi{#D5>>0KhY-3AdPA*4Nqmztv^?S>bW>lLpwS6-mR#7@&{j_DB7m*mPtCCXe9BUDt0>&0(@0UGHR*-IN$`ro*!EsRw)05z+(t11l{WoW=1FnD~6@JEx@B%{z2eQ{T^AhU@rWc2lg(g;Eu0)(Atuuua9hJ%DFE{wv7LHVw98MtBO-cogjtO3fn5;s3;U6AwM_F~cjfTnr4#3|04J2#ITZpgWBE#S;8Sq9Hr3%kdupXYsm!j^<a?Fpa9U8F&|AM}1YS43ATeF<U6SfqjoawGUXUp?CT^}f35m=l%W;%|2dswI^B`Hd|&2r^4Dj7(`uz8PHAbwd0cMf{c(Pcin%hrmtZa8krC21!*Qj~Fh3K+WW;7RQe6Oc66Kopi{^eUb3*-4#ry-l$THt<>~rMC4p(c8=^LWY(4SecEyHd;N8=Qv7QAD#(#@xgTu=p7wQ>$ZhV-i%)%1)y;K^7TuOHoS^9`b<7f@1sUTt8(<7^GnRz))|SqL0xc3<!{~U@q=v7`4hgCWs7*gQ6Xe@8T-n54oh9=F@*5r_nPqQGynacmm9Xrlz*L0y&{-?P{}o!Bz6h#TXmMlS1~3++N0Lb8D;#(m{-Ad;fMz6U(6I6c%m}0SOjJtVdY?$D4bz-C|H3SW7N*Diw?9!+TCY5k(7Q~gEohk+TSR&lcGgee)7Dq$gWL0K_|jx_>|B}+As82F2l>XitCMwxry>-uo)^1SKc)|Z*e9P(snqd85n|pUi-w^XZEP}j+*h)#1+0&Nr!#7Wc?sfP*_(TmT3AvacXd!4Sam)Huo<nn0Cx5w7Ihsji^9@OC{kfG8{VV8Ak_-PXVfb2*T4^e`HUFR+jfT*4()e}s20kuswAL6*7Aup-0An|UWB4UA%|RqV_qnlSAKa>(Cip$9pGL@sDQ`FiuBW_edw#-C$4%O0{AbvfoLtTTj8&zU-20`85cI#tH`8V-@T@d9dP9|(4vi)NK;{f#IK5JRv2r)XWo}!p`hG0UyXwC3LLdp9X9AYL{=?nDas3G<~mSsig~`}Fu&bH0N#g;(~hq!R1hKc7Ln*zKtbh=8t-yHO01rmZmkSwH6OO<A#qWz#BD)1Z379GYmqg<!@9aP%Ly5hq(nmoW21%DfVBXu-XM)T?g3po^i*`RjQu96BSgszhg?D}eKa=C*B+}4>cl5YdL@@cTwqh~QXHsDs?w2A{BOnyzQhi_ZJ;?tRmqQLn-j5KRf>}C^f5-*O{@$Y%4tt--n#1MOK+j$DqNx)`c}znUgL1WSXy3J=FExk+D8qzycO3r#D_nXqVr0E^?aBr<!8P@Onc8%P<iZ7mt9m<UPChBuo#Fzbg6{(g}7A9?mCqBBTg06m`2zw`+b)T2Ew+MT;>d>G)Sd!9rka2hfCy!T}K=11&3w^pi`(bpp79D9SRy=(UM2{DvTgAmZ6a!!3zcC89O9zg>6NggtOjtVIkMdnU}vD1yH?!Zc+<Ykx_r9ik(Jw40*BjIM~)ERjBJ}-?7tE6=ij?f6~P1=BBE|hwS_O#Z@iDqabk-_|$nLbY?hP#CbTfqjlia6t7_nPmO}kOkRl8e;!7KHMmdHr4B^s)}eDQ05=}nN;1gpPp&jxQ@NZ?VX#<kXPQj9TdKN$!OlmA*qN?Mn!Ll-2ns9Klkrljt`k>U_{+A8fS*aER`c{YeC3Ln>S~-*U)Q4y_RibrgyQr&7SgCbj|@y%s~Cfzh6f{M_kmpq*>fGD;uES*QizsJR<uZp`{7!I<oiL?+GLtkQMQW*11GSbR33I7aQ|7mo<1aYeIQmDk#*(}lNN?Ymm{Qp3yGbnt#KM@&9v#U$J2wV3u#U=kFQlX#ztAjiC??Ev_zR5l72o<swms}jQ?x_MB)AAm2Jyh?)q>W$S3zhxAq&FQRJa&kxPihO3aNCQAUUqNTO0XTZQDfZG_zoIUv)HhMS>>;)}LHh{$)G;4zrG!fP>vRktQuVhZl!GKZ5gK+&WhU2tfINod6Z7`O(;u8(pue?LaG9}6%z+IOwpeALy8Q10JS;M359+62}b)El!vk+|_84$-4mc&bAP(=Ix?*;tMiMc{xyOr<=}RcS1xdy9QyT%K0?P-`X<HaAv4chh6kfMUO9ESrI7=$CfAan@e|>=cjT{t)a^O2i2O0(q)_`>@g)$y;AQUW$^4qxVXug+WyYBH~Igp99^~IT%vw%=y>KZc1D;Md@)SGnf6!_Mp5frB&|1TSLhGCoD;v)Iq#{n?7`(G~(N1(b6oX(TVU<>mo&_a;LsIz^*(($yBLcr|$p4T@j#Lyuq3O!k-bqu0|50RZ@eDuVJB_GEQF<eK!m9b;zBVRbjUPN{3?MtIzS2GU(`w5N_D-XBgZdhHAnHZeRfdHwa4Xh&}pM#nPeSKJHPbFQxX~kCjdoL=W*3h1(D^*l;c-eM8bXy%<V85MmtHH(Tn(2$}8Y-GNbz?`3932`)ySYA(q?23t-7zzzn|KPW)O*o@AeU^9p^A$t0Md&HD+MdQKa_Ksi|&qG9^NY5F=sCH(zxWG+`yT!j>@FMsNffDhA<P1&MR;UQaTH*?Rs6LT8X$p<-01YTHMf3S<6o%X2|5DT3AwFPT*lw4EfViSizcFWk9*OhEDf29uF$H0)`rQb0Ku@rl#muCLgu0zMM0O3}O^>%&S*Kv#$PysS^Hlt`MboE_OZ4j@62OJdslO*U*Vl)yq?$gfquV_-ZPz|;;1FFB=KJgsqgkp3AtVd(VS178F8Rf8!v+H84`I77Pe@W$*V+M{CK<<s^Fm9q`<po&5;7!Vc?Q(dEpo0gFO%>V_`GB7MD6%&a8Q}ARc*cZf*9hUZiZd`0IyFbFun?`wpB-4fTzJ_sx1tSs06CjYUUv#t4bRBu2RQ$S<^Y5svdj2=Amk>`>+mdB3(-W1|9&pHT2bH<ub$V4?26`UMW>M48voNvF{zkhtPD_;i^CN0N#~)paPox4N{t{J>FwA)51vnT{PmHu_mVs*IoROGi-nu_ELB;8G3w?g5#1SW{;UtuuHg)=A-Id8yeuAt6r&c59|(ff~~Y+DJ<FKsw>aMh)fsWYzCdYD^^lP#Xf<D&`H5}*QAu3#J9J6hR?^5(9*KJM2vAAthx8&E`bf3`)szZb+90nTU&hGfcir0f6(&XFOi_dP`|G&E@I%SNC2$OnM<3tQTw!2ZcTlm)r#8geX2xl^feih74uRJMD69y_KfWVwQS|~wE#7qd*YPlUTV?Q#eWavP$S0t>e6!A)OFRmtA?K}DTpnB6n}r7L<acc7_itzRxQboXpnc6M4$t}W^$sk$Su`?R_7ceZcrPPmH7HbT6@I~+0Yfg8NpKryx~NrxxGR7Vb2_dpYwf*V$F<~$m1JAkHO-`*~x)?AEncB9`H2H+iP}N0Dc%q%rUOA?<$F3l0)d;+J)F`Vnv{YzX{;qK1{q!13yYL=NT+{ppaJ0OEqSQDagqfrYrg%U!wj;Zw{&<&#*tas}gE~D!LVu!7dr50TNeD>ulicqZ@{7=kiD2LhW4$*CSe<pt>L7n=-5Oj_Gc-H)~MG$<_Y);bJF35mxlB*SBF2<@+T`S*I~%{zEGD!BEAbA4^Jz$p|8#sF#`w4801$GyhEYz?FsUA^z@XUur!Abn$e)GfdlI#Jfs2^B8JIqDG8Mr#l}lCxEYs`gJjb7bM<?2ir;Lm|L$=7)wnu(NPjR=Y2rNjH5M5J^Z0r*E5ifdMq?9)}1m{x3}vj!HuJ4B9TlE=sd1bz<;B~OwUf#$ieGo<&Viy<&aa^kNhz;4BukEiCB<(a0$Rf4Rw;9t)TS>m#Q=bbQuFG(G({~uoMxs0lcxZwY#xyC0i6=lDx47-S#B!s5ML#=vn*LqE>&kb6#pS;xyxnc0#rId#I?A-MwjNq;~UqbPs7te@b5#^k)f$0zU#n0<K0=iQ@?6!+kU|SGrv3vPzdXwr$01v2)L}vZCT`%Qm(LvSPkjc5>oQGS!C&NhAW1K3d6{c<`t)QwWIa1mEU)E^LIAh`dxz<jMhpDUvzux}J7v_o5ht2$8!Y3wt!M4II3<R}GkUHMGcY#mpldV<pZx40G9&*JT`(zKqseet=<ouTTA#PwfI9kp<*Nx{bz;xKSL5@L$ui=eN7}b=|wdR>wto@?_Zx6$V}mW5_&$PZ)NkJG7uRf%bYE58TdOx+E(VkIg0odeON;Tn4%<x59#(Ib5J*H*`6W<*pO)idF84MfZd|d`Xt2^|d}9%|nY5bjZLY{aw>FF-E0;k`t@ggf=v61#`S@Q)<xAT?sL2#U+JO+Q>1B7Oa(v-Wsm9bsdQ$DnW!{(m^23M)zu=0v2*NA$*~?N`{PYyH0kaPNdALXpPQDsZfRR41F>#o8AraidUA$ap{@3Di7);BIKDcon9(+jkueYTuF90VPOMa`-OB%d{^X(WqmwaiAn{lnBcc@moHz7H$s%?=wOvAQ5Tn?tgHQI+}ZcK7`xs}d&<2s$0oN&oaZukK}W5PLy7LQ$oM9vB3*p>GG7(vFw2>6nFzx!iKFCk9+um9@V&0=fmFQdfN;kLw8EPQ&qbAhIw8b@G1$eH3LqAY1clwZ;v8ooq?ceXwtLxSAZ|ee5J0%DhGw}SgUw|b0j!i<Ah7TO=ys^KlZabg4`wrM4s@^EG6Fbmbv-QYzHQUkGy-!Eq*{&mH30L`cZ3NJM+0HJBtQxn5h4YNkWGmWf6@Ih992_g$7we<o6N>zY<-MFkD2#Nv-^C^hF0qtjW3zM{n*Ln(K*u9@M1^uRfwc=*~Q%Yut+jY<*p#?i>oj;=@6}4=%ZznNL-q&qBAtjL=$NMSX2RMSF<h(k86?*!zv{2LH@`4lvpW@dky+5mzx4a3Ue3=PyilP>6YGyL$t+P0EWZX8C&|aAK$|MD512FsqOFD2ONMIASFdpz_wReC#11jNqxT0j`E$_2w|OeMmgcz*VN4n!Exb;80nTZLP(uXYU^9>et+Ar`q$pTK{o7Ir_1_uT7C-SyL9{WtAx=~3MZ|z-y@{*G4nMthJ;`;mjKsCiO$By6pHcv;f%GpX;V69we(@NJ)^a?N;_k;ZCP3hrF<J_mC~cE@7BFyGXBDg$q`!kaZ09Nr*s%AS8qrqj8uM%O*!Kjd!Yb?<8c8A;ejHJ{NH|CI;nIB``drQDPyD*!nZ9Yq+H|I+OWdv?e1@Fl`r9}55M6i^RH<@hD`w&6Pyl-O{czm_wIgZWBqFF?5-Bp8r%Cn{>SDiy)C5E#_E%Dd>iAmHqPlbHoKf&Uq&h`=3#^zjzI!U#d@U8&EARUTYNHgKh;U2Nz|@JDqZ`NxT{W!l$J>y2(vDCvySF29b;ac)wnCS*=ahgi{+-qU18`9rKo>ik&`oJ-3(64CtKNE5ue<u>{=1>kDk4i>ZM%eEcGg!Pe>0Kt$x1jot&)R6OpP*Nx>dG)+fVhq<k7HF2SC|zOoEx`C6%56Y1imvR0P!jW_G_fgkCiXNrRk73@HQ3lGBv6{NB}LSIg*7hC!WspRpR6S~iTfkKDKX+|&tsUX4GJaB?3yr}<?Ih_v~!eHm4b8V$f*6A)>E;d*}5}FiBI}+6z`Gt!R3a4xo4oHmu6@tHvp!%RDb=xE~kZG3o)%xHI##p?78Ck`EVKrbRHgHk8TAbSJ&-m5CDk1EScG}rd`keF|&bD5gPT6nU<wtjy9xJ5Me@;1ng+{HrwAI%Cr_n8q6T%4LbV<8yzdQ8_q4en3v~t$ils5F)AFJE;_er}lW~Z%EzO?fnb_y#+Ru1iS>GWmvDrbGS^80ON`5r5+l&7`*9W@JKt<!1SIAe_M?II+$aLRT{eb)KYS7=;)PM2<*+O||$8e2lz(%*V)NwwPcy`{VDr}X_Ll`y_Ut>UzA=S%6Z-CO?q6e+#aZu!<7)=I7QZrlCu^)FQRio-D?#QV6f!;!2!FyGq-a71J{oy*0Af^%>ClJOUdN23uwaq(d|kBghQoMi59ac*?tbue{N{2DEb<=?rCD@+*YOL_akf(0<Lx4T;$wAXPw{GJyStJ0V9>uqs;xY%+pp~#8k-CzU5=Ku%~5*!YRO$iYh69Og#-o;Sz+n1`IGI1{EHbP`q>N}NUh%Hc})rQgia^j+N(6f90`fMRU516}mOY!zTT=Pl=0E|@XhOX<f>1T!W!-tPd+r8Q2CO*IQi$V1<JTSaKyS)!=h7MeWpmA{c2FHIiXFv%IUs$x^a^N@a+3p<IjQjKbTw6*8cM~BC-HRf{3xd56WhpKZidBZ>8nXsy)9$8e9vNJ?Diy1wFPF|f`TJulR}s$ZrT(mpvM}hVjSgBmIx*20nVdMm5_MH5cS}NCCewm35wPp@G8jlibzdfw0)(wq{E&fs=ouzyRsw_#{lld{z)53&=!W0$Vecj2AngxWYn){A^*t#)zN5^`SVkx(E+<A%96L@Kq3{R_mRY$RmVz0`E)iC7U7~9~mv!#-K$<bsHS<+Rt2;QY^EKjJrSNLrUG!%sXIi>@<k;V|zcnr+#4;re(WEIO6FxCv5{!za#7qu~d8mPzdwqj5_n}M}kZ2za!{CB}lu9T(7iau725luJ5GY0Kyahyfcwn8CiU161D!782y5!YRTr$o|rh}abql00o^ocm*c^-zW9q_V?#nIlq+PxH(;+08b6<1oUd>9rJMmnwWcKm*j&|ut)LTTLhJ`-Ozv%ET|%H5pUcrFg-zZ(KlUxq%8uU_}$I#%DSc}ScRQ&1e`l1QJGja0UzAEB)BZAMJk?-C(9gs-1J+7FX4-O^ogzrGI`7vlt5G37hC-igI0mUT@Sh?9tOMXoap6v+Mfx?gwKw=t0_g+S=MlJi!}D!k$n9c(g&VK_AsVKOTW!!QgZ5rPB5RBnk5Zy?vUc~+YD_<kY5{asU0nvIOa0JM=lwK2Y#G5Cy`YQof+sSzV*J4cE4$C&7W$LA+h7bVz_H`AYbcMYHDQ&TMsDW*;ShMe*g=U0uLaO5MUe8wKoKso`)qfFrVL8?9o7NHZ0^nnlu5JW_lLdYgBeCPeAV^AvD?3d6VqWY-x7<wfd0RSKo5G0d802~^R2!#T1G#t&6EFJ6v6ru<d3eZG|u{tO)1XC2rz>EZpAi%%?6buN^1OR^smMX-9c|1Q^8!ieC_YDxuCV@JcU6+9#7W>f;1*x+`DmCYE?hL0s_`d^u4FT&(?d+#ET&%J|acz~wqH0PxFgxUP9cA(VM&LNW3f!MSg;FzL-6=em=<Ff~G*6zqo`pDvMl8i5U#?Z6Rl&@Olf0UQL8-pW*^c7nNeQ}ZpNepd0PhXsQfK%&BTSj9&<7<XVh`2WsnjuGV8ceEJQtXB2E@QW{tR{H7G##Anf!-}*igHRK!tDKMh!X7A1`2PRuXrjJKu+~UcJp?0z1xj$WVo;hx@&Kk11mcE~){f2-#F9^E~c>8QuoN2DWLW3;H#z>uE4CCKC7ABqMPiG~8PH&rTKs+I@D`^?_ia!f`DMUf=xi-egmL;C$&W`17CY!1M-tOgDh<UP0Hp!*kW*#pd0Xs?zM}c`#6XL-4Wkz;HT&bt2N4(+#A|FPVK85*-||NoOjtl_4$}h!wb!iAxOlxl6&Y2h|Mt9YJg<1?Yo|vpE*GEbXkZlSaTlY%>{Gsmc#zqS{YG(rqA}#0O)`|DQ~}v>#(VspIb%-oxp$3sUNDNLjPoMWYdXn<JxQSmKjWOp~C>VL=PD=PMqh9xiWqU*5T8J~qEvdvxV`(B-PX+aZ?7PTL|_q)~wbDA6e`3e>>mYH0WCIQ0#F>MX+pl?HJ+VwZ#dr+Rtzy5`(^EkX$g9Z^-sNyW^JP`=#IZfiP6pZZ6znNMrCvjt(Nwlz{79Xw^os<OthM4uWBzqwvYHObqH@HN+A9(8t8EG*O{adwq{d~5QuP}VlOqrEWN0C+++r}C*5lPbaX1O68<K%2@ka{OfaOmF)=rIKJk)i<%)U9)wcnmha$8fpu;V~ngxuJeKF;*-ZRcL)N{{%M{E@SoOKK%YUEaX>jDn^HGu(b!b)?Y4k*IVSr23~Q6nR1=yt>5iDfbL+rX2zP!vzrjF^L*-xqn(`kEXAnsLjzW@cM{ZMbbpIwoS!Vx#l9Xjj!Ou00VG<>usAl3b<$NXwQY|YdQxk+CKythO%HG3R-3k$E0k5bL=I60(pWM<M2Wv!4CcwEksZLyiS9PYcn37GJn$q0;K8(Mbo~Vy|kRm@(jCCj1YTlXIy()R4CR7@%ZLYTH!Vt;>q;~Je)X~`=m%xs!%KH~L{d7<Dd;?{L(!&ypLWTS>9?0Ebf}?R(DGFI7_D=&8Czo}W=bNe-X-U7O)x@B{n;J|>PiKdubZ*51;Ie~Vq`Hfq@*xr>D})NGO&UCsk|x@!#*|Y0t7I4(+9en)PjvTo;0F14CG%q`GM2hVi)VnQ1_!(=qpp)J>BnjFW^6Q4zR6x;)jXFbeADPps_ma!C>eLo7kMghQ--iGqkG=BoCS#*{T#xBreTA2_XZahwB|Po*Eza>wNgQCWyTY%;l2%jOIsPChpMv--rx+D9V>T-cxToF+NVoMzN!KY@53MJBF%J+fdFCt1fvxu5uLyBPze(+bQ6fg8Z&pJrDKQ?omGaaX>KX-)hfJUJ)+KEY>&i=>-xikpdf)y2#=s5iA8kONQecEWMoq2v$%nBlkM1H5O)9uS`kW-w5enf1Cm3q<Zsu&LG*u)(Z(ZoI9x>$0EV<@phVUFEy$D$5k#fFWAfI%=)mP!&QYX7x=ilF4BUam_Y%3Q7K4=0-(7qvr53_sEsi|I!iWK_-AM7b1+Y87K=vbwSeJn&G40o|zrgWf$W2FystcBt_0r*IgiJX2$im?(=j|TT7pBG`x{@gHe<XKkdS5|IJ-<3H2!X^niYfi59>GhUr<V#X3tr4N1V1FP#`NASVg-^QDb4)fb8AL$w3N>C{@klJv0+sAg5IZKH~IIaQozCNKlbJC0_MN%@8oufAAc8Tf<JV-ry)9?KHH^H2&BwTw=QHSR1Zlg*$o~8*l^0=<(`7u<w`!+H{f~YjR4Z8cTy8W|3iv>V9f(yh%b=^R>r2BZ)Z3fgLBE!-j!^)5zD93QZE?*|I|RKzR*kBt=XH+krG!$tmx%32!*iyP^YB@-UXOVYI?yUM$n;-ljjrwX$&9j5Pc|YZ5bjrXp{>2Lr*y=mam}Q#BF(OFrBl+sKOke3PFPyqCwhIe7b|gi3k+5Tl`jlz-CYUj@HH^#{Nd$k8o<n!&AK~$H38=wilAcHJ=k^InGg?#r2yw3D<>nRdqUfhH}pzZ+8f)M`CTvN)PjCHL~Cb-y-@#2x^H$N^upawdl+1Y45Vxsqik@Yp=wJJiwjxLpL0kSV>Pp#6+`E=qwW;3xp^fMWD?MqV@9q2Mg^sEu6IiU<>54G29P-Ih2Q`NOCRAaw&Mk4>CFp@p;DdHp~Rt3()gwcVeST)FMI76`2d;TpL_X2VD3C$v@UsIW}U;UBqR}8yZET>!X81-XYxD`VF4T-pyg5(A4UlsrRfu(qEsD*<6yv`rtxW!BodZt5`?N$zXN87z3Z_vS=ZTgYfjfFjzko<o-b(HGKjYE(AG3;n`rBG}iyxl!0eNDS7c3z=*%7ObxU;#|nrP&hOTMSztdZ$q*exE03OukLedfH=oQ_)BfM>{3Vbe{SU0CmWfqnTU?4Is@K#DoKr6go;qN?WisdU?!>@>95L8Zt`3?ubj=hA^ZJ``hT#T%^A0*U+@NFP_WrH*6@p6&|CQy!aN3MYyNYkft~E$RzW?d*LiRY4Y#LTA{&X6_MV!TUY^(SX91mra*RG7hGIB>h#=pB)9ys1T3&OB&bu{woU0Of`;IgNYD5UGz4kXBnE?6!sKBZqk8*f7IDY5AWBsW4Ibc2>?Zb~2^=5h<e-A+3O8l`C1-qd-qLa9ws_j0}YqN&6<bw~+mcUwNss(VI>9L|kC5jHQp3xN2y+9YsfBfrFsn1)-wBGuXd$Gx#i)cKSW(nSU7YMO*Zbi@POHqD>+Hy=x>KLZ*L1QwvP4Ey*3Uk+@Aq4E^c5p(pJE)X>Z!)m|Q(w-IZDz#f|5+&fo6DVZcdvyjNJYcEa`!1i}FsB?#;4YObE~X2hQ6>xh4g)tF>%5D>IUpR+S4jw4C45j)r4l0tX9_coV*~yW`n3DL7~N_$K!{L@+sdP5IJ<0KVO@@t?eYi}U>!fp25{Q#^y1M?BO#U;mSiDqmMwlPKshwN0HSXB4NQHU*pD<DAZhJuy1q+5{`kaP6Ahv?T4qh(DnQU*m+3QTP)NH|U>w}IFA4A$tc!0H(OGkSEd?|o$s8D<K8(~FH`F2R6AFovm1s@;0V1RQs>BCBSh7$EDy-+^MY=&#>(($xB$NY(hwTB#?x&BW;2ON6gKFDpo3y3m9k8#0mCYFPkFEeGGFBHUJ+vXpBXnb%D@s_gs+iS+HvCArOCvvTUAEW(#$<ZVxjRBqC~@zg(keF+n9SJumpms6n`LS0GDNR~{fe+9uAe($Te}h{*RaSNjK8;7yY%b0D2C)Pu`?2-`%twI^qb!(A&(n+<@z{NcYVxOg*=7#6^vH5sUJQkX~xYL*1Oc6F3SolTK8pXH`P1p5R{x-o3ElQRVs6wWmS?Kc?>B4C5m*=R|mWqk6J&(<8n8t()5GJpech*gg5s=Ciq<-mR5)jc#}Gpl-qId2>~cDjvjM&$#_OqmJ2E095SZ@9Z?zngc5fCB+{-T*mS*NhQBVbYKmDQTqwZ<iW(CQ8Z&fx%w%!po<|PdrzTPn+)9?(CnGrjh{j7V6BRScR8L!4d`!g~%$2?72`8p_)Cu5&L!|H#BDGQbCSa>5g725^HDsuHy+Tg^*Q6Y}O~iVYOXDLaBJ62je_ODX@Ktr;d&6?0b)t9G4ly6(EBrTiu$};33o;p#z<WgY5+c-WnEh|&c-qPxHMSCif%Gtaq)zj|+8V4!UQyM`mni#eu>`M$7(zE0*!ZxwjIO=oAPE>C{l&5fPSbRZ;nT)v%21*Q&`@e}C|U_+{bD>q12%{sxMyj&aOnDEfJK}UFr8PUq<tTG_C>TYhFqx+!)6TF=K%lva$(pW=I_hfptkg;nF=?O%$}Y7<P$-Etqg?<b8f}=qVfz4F%W1%#z8$eyZ7SdKjI53L+J&F1<t}U_n6Ugw#q=ueZU&#AACYq(A}atBp*zme)ifN#?ja&PiMxPnos1!3y9eC=<N+FOUciVZ4HqV^6Oqm(<~n;?n3)!<e;dTFkn{{>a;Pq%3!$8QzcGzv2yAr0!?}H;I}*L+&XlMKd84O_;4}4U~Vc2s4&yq%?5rdKt-bcYBHez%Lg7{{l3FxykSqn)j{4|I36^^^P;BAr!bw^pE@xY3Z#tT3VjB!uDlb<dCq_jZ2gRb1%(ngRxe9b(ZXKY6u|?F#4wQEw<N(UVty8$RWc#`3!?esf{oUM1uQCADg47k_nO6ISN`8b<@4<fL8C+$$iFB$H;|90+Wis}8jeJW#X%d-UctZyHw=`E6$Vb~)8o2h#tXbog4b<Is>F+4`H$z77J=S{@FfO`r6K5|eChxa>txb<!CV2iX^<ldvAprZMRKcb)g|%@Vy~cw#ad<ld3sQK%_KA%KJn0n@PNay!Q+5{&j{u_qC9hcH;9p;q@k0NXhnCa^s_txbS>{}(71~AJiE!z06c_4B!B1Zqf0AuM&1F1f-+Vm{?65si{S0yFG@{1h#LLD&Y?!pT8E|m)UbGT@K40wN8$w>s?fps(J^cQFo0r*C&GNy|G}MU-o+;&SDac<RNr&0(<Z1wEcT{B$j5{nUMWUf+CMoHYC5l8=H$b)q+tQ?&Jt_1!2*904jklWhdH!P>D0pZS*2A4=6;Ih*qBb0775v@yG?nBzOCSpUvz=P!MnBHzT1!F6pYGNL>li7#w9eHdU9l?rC0hovvfu(V6E8mvx)$!PYlVpCSwAI!3@7Wv;aTc3iyp;Mrp=Bx_v+E;@&9qamfb|{-3M~kBgMsgp<u9l5MOrw20si^BDkW<Mi}$Z)3A4_Ty4~wL=*OG3OWquFh}Dd1?<`35lN9)8E2}N{5#xwwF(OqHG{ZF_s)9GN*;bw$j^AlD)76QD<plcHOr)RE$QMw#hf>2crRO`vgG`G|_(?8v~@sJ`e*E$>;u9Dk5Zz+7jIheDFb+!#B>M>?m|EIB*jT^qqK4n^HCB?Dig?^15`aX?~KrGab14mtxRH>1QhO((@YT^iTe9oS+Q$Sc?#0Q5m*L)Vsz&aa4SLG@vZ!3Z7jjr^N2WrRztqi1H$Iwaf0Sze&+a%v$@A0N<n#ic1QL5@??^ZKcod9*Fn3SFJ^(s0qTIW+PnONdouLAavFowLqC0a?}4)1i&WB7<^>z9V`?p+%?a;S}?;H^IQuzj{^h;Uda|RnLA~9)uloPXvZuVq~Mv)@qu%i$}>cz9)%XZkV2KvX$<-y%85R#Y9UU}oU>PQ?bQHwS1NryqPS4T*Zs8$P_FoSw0Z3{%>*W3CK6b55xG~p)l@R0ClEyYwWz+5!y8P)oz(bH3A5jLFQBSzGyIW?e~Sa2@jZW@+24yuD0Dqtl9BQCs`Gd;TIa5=(py?J754~}O$({b4U0r(j8HhCOfwNG119)DjhuuIDFDq$(_s?uSO-4FxyPfFS{-@(NXR_rB{ODxWE|4%u~i9{pQpq~C@ra#G{RTmUZinF4L5oHP)*5N43IrPM8&dD;;?SN#8r3!eC(nD+`TME+=}Zfq%&G~n5_CS+YtDYt)<N1KCg)pGgvM~F7X|4XtZ0jsdo1s!<?uGU~EoN<P*hP4HAqL&q2}e2)ZFL8M>2n)siW6a7I+K83Yni*aJ{=hT~U*d2YLQ@JY?aGau~#)R~K5;Wg;tc{Vk~Y0n(A;Dmdvz{@+X!7Ny`Fgw$T-vh8$8iN~C336QV!3=pA4U1qG_kzMQEi}=+-4F{b(;YbSuPhA_3I`^>PZ$swxx*k=hHSgnj9uL`|42EstdeN6E%B^n;CN9F0Q$M<r(_CK5D5zngMmfVx9LX>l_4it886|&vW7(j(A6jH?b2fS{2N&M-?!;Yv%k5&lWWc9Zy&ZfQW3b$F9Zf$l#|t!W;3EzQtQ+r8qdbP0!ZRoKY^BgJ0Y!9idwn~LRF{O*+~Q{!GpVqV2gq+o`UGhTo0%B1T0tbHX17_!9ShYg%%;veWM^5B4kFqb`KgWxaEzS$(YK2DIWS@3p=&nQY?3gGDT9t(ONZZUg^8%f?};)5E4x471M1&gW`7-*{*=A2~@bzuW0fp+x*GS;Axmi?=B4w2(m=PSDi+^1OHBjaP{(TotaIZ(hU65Z}kZW?44%4U&Pb_n_x9`odnF$Qk-yL*+c*vhW~WPRd@}n5_LpP@f*N<wqcayCAw;Gm;f^ktCZkp_lrSiEsa<ae$uYBKceiav>f{9asgs7O00l#xHuVzt=TBRmP$ZyM=yPkwmFC1PFfCst|~fWg9H!WmMP#6TbV_@o=4Vh@TA7;srGG<tu5IfoqzxLz+gVG^=D-7#qNcma<L7EXxT#FVHLYi70^K#wWH(Y@bN5D-P+&^W*^SQkrX{9ADO6o@zv$f<DZ<N;rU|&5kMflp+Z_du-1P+edO$Q^kpTSYLgUA$3<2TPGbL?^*<hfomAc$!Q2B`sQ@Gw4<uL`EhDrzJ|$seq=w&f(PL?vE>zrV9RQ;R&EDWylM)$2U||M3ma*bnYbKHn%^;BP15$PPlm03yUlSE7?1Ln3m|8x;`EBdJ1gK2CwIxc3fvFl@&D`GYjmE{}Wx=n{9h?{YN?x4aMSUk`06pZw0Q&gBD4m{B46e*htic`^ti9oPS>%6hEtUECD~-G%CNw3<d#~SQ62d(5Nnd1BD59jhTGU{koqDk9i@~JJTr$F3cFp;aOWBYCOljkhCvPiK7BO%dGSe00{RpB>UR9rd&LQvF2M7_uFF`pWAn`EIVeh*CXf727EJkMEJhnIyzKfz!rSuwq^1^jxH9M<X5v5KocqyP}urt*MKF!WtES8{%bGDC5C}?k356JCO5flX4Zt^OZf<btKdW&|Q1Q`9h9+I1QfM6YIvkV4JXEu<7JlN%2<+zT*(s1ew1bFxnIWh<QC*2!(PVFwrz~F?IHIWYT$&{dVu`|Tdu^=uqjf^QRRy`vnpYjUC)>SaZiff16r12f?JU!LBf;{zPC}SDb2;tPu!W{?-x1v{I#siBFkd?|NdTMZ70OZ|j#!qBP_J|mixRA4L*-pgfW!$I2F3sF%2)aGhed!trhi;;LA(!Z^wsgdv9|N7$Sm+cQ)8KMFFB8W$>{RV_T}!kgrKzb@u;0J7lJga<#>HZ99O)F2nXNwk@~s5-iHBv0_uK0a9|t|&L}~wL!6nAYWdXaU^ku=>w#QQc%rY{DoD&=du((A1mg0f=vi2zTx#)1;ny5V`xF6SteXRS23_qGbxg9m4OFkWt+5jpKyL5SFf&hXo>7{ejpl!ScU8Ops`ChNJXex}G_lz_q0^eDbfLZ6Xc7)L9j^S+y+7*cshYk{NQ4Hn!9_qr{@1X6IVrG^*Z!RC;tuT&&e0i=T9%l`jTF?d%>q+AF`UQV&KlI=L%}kVx9WTwCrX|!ui@*rL^kiVgVHPXA*q8}4T(U!6?ED9l^)3rKsJEybC5A4NtJ@_|<tWGPDgtUZ5xF_KT;`kvken#^W~z6p5=N65l<goOtzFLF6$@?L{C3CF<xSWaMM#o4RvYrNJZV3O@ewg$d(N&$WpaY+t%t;EOb=1%?d)1IP^F0=tpTI)g!Pe!zZP0jZE9*M0Pi4&Ke{>WNe$WAggpnOTUrw3#^>YrR|Dcer8*UA7ED9{SLkpp-4OR&eqSsxQ1(`~_u;4N>B*J$I%4EchjUN{5fwDd-V%C)S*&pOV2HL;)21>@V2T^;*vUB$EBznklQ#dz^ZpU~$Mg!XZV%XBULadf(!ibC2x2+?)wFFxDdF{>BQoA*b$~-M`a5WGsZ@2ReJLlrY_f}Lq`5!w2YFGnjSw?BBv<Xw!f6EsWNw*CC-gF$%bOdn>rEAcs9nC2kB~ix(*+}!17`j10E{mgzK8d0b4gRc%U_sVDb^h9?+@yff-|O^wYD?)xG<oCWr%!vVmx5;f1K-{l<Hx|F_`W<=mH<@1oy-jm+7J3MxzZF{YRqR&$oBBii6Qu{hb(d+j(b8qIqW(gbrX1Ey+b|M=7U}xM0mSxPgxEN9~4?B+6L`5nyq_ddl;uU&XF(zy=hts#tCks*F0ohsu*!%rW2EAOOz@3ZfNU4UAC!zhaQA!DSPUVV+ATO2#i&dz96*I<;je(=p~K8+ze^#!6!zhuZ8<2qZ4r@e`%r1qOO4HqiESnZqBdon0X4xObrv;R5KRZUvPdsv|Jaqhu%ca}5w&uDZK*U-fs;BkGv*u|wbuTqx7#JNPY<U=rs$9DkNnGVe~+fV?sxZMKP=#BH+5QtXyY*26L;INT$*HqE`NtfK5TVc$dXD0RqBMt%D+k{PUHSOeugHk&d}D)gi4tu^}^gN+D(4Vi(|kD4n>z5P7a;TD9%&nCiG;)FpgAP0m#5LA&4UBHl{Ii0s=>ZbaUd~C9YUJ+t;Y!B=CNwyRX%Sf(|u{@*JN~baRml_M1$WY!q6_3>9iFo*(N+ga11rz@KX$pN+RR)ESnR8-pN@ff+1iACh2gECtqD6h0_nLb~Ptsg|Xh^9_?qzOD|Izx@F$zX~8JxFDF{VOw4NdE(6TQ|HMMXe-RA}$ZnmK#?I`g<f&}@G&6AU^aryPAZ!UAFDrk9!db2`+)G0Az`PHX%i4no9>ZhXeO<~Z{W&#TE6zsdpS@yLOnWKwOMUAC?7IAWjEianc}yoe?_-;oqO#lcZ#{OT(J{ObVq7|{Hp3wDaZ?*Q1jV#g3C6glqk`LmK;Lv=_<GA`qsGcU?OgQ-kEDI1OgO=rI-N}di0RV)OvdT+cR$uK*tf;5q=Sc#1VyGb5BLY-u$sdtzgDdcUMzm}+rMSq7T#rUOO*_cF<1jp`D4w^9<pDwj_8xE@#E!IF;Ln-oRP2(a3K;h=}WELDU$|gJzgH>9^5Ib?1Xi|+mC%MoCtWmoOU8FuCkaW$%m4W?y4S8B<{_t6=RNjDH;W>liO>BVEAXaX(6cBHvrKa6D9#%Kr1a)fKf)1NdfNl9oFy9YIt#!HR*d16@AC^J#y+i)cH#v9pCtts96T(v4&AFFF`k@!Lfc@{BOYm-89|@oA92)42UBrFu>1Q23(-1H#{j&-%49oXIiq#NjJP-~xAb(33wbJ_g&(t`wb%9K;NXr`xuFs=<{a_t2uU-T)4>i4<<Wh*lcj}k9p%Zpq8Wo+H?qaCU2zzS`%^!9ZkITnO^j+1g5jD)xT9q#6J=vPAEI+Aqi{k{YE;#^z1Oe$<i(p#Okn$FlwNhZH#L6O9a68l(uH*14iRv;#q}9F7=vEmD>IBo<+Le+(p-lqv*m|~ou)<sk4Uua{RofVqhrj0M(?bNn^_zcLz)+tL0=p<YUVJ_U{WZ99p?|AO@8RVhraS==KqXouTd#Jqj~y$kVwTEC(Yo}VY%gg=YWjg*txHj%d6TnOQ8omZWhchOD!b5=>mJJ#-jEdph=L6^tW_unMPd}+3wM95R8?R-EpQI_SQe<j@~UUX*W6`RlWIcc`qCXvlR^g8e>ngX1~zgGh2=Y9Zdu)aVOYd?b6)_HorG)_K1>caIZf(1<S6L$);hm4Dbd4*Jl2VW*%0==*vmh}u1Pmp5{pAm%u*J~jD<J+9Gg=G^zstD7g&e13`fwc<j|eGoH+425x!!vXt2Y+u6xxzjJH6;I%>O)aCTYhK*>G2<!7W?6l*|UN>%84g*VBkd|20lUbzO;LF>6RjHR!byoz9ynXwzqU>7ch1K``eldMZNDplgVd7})?JR_W_R6z6@fQGz%mgo$c#DL=W?<}z%gZ6F{02Z*=B3dS)u)(Uir!*ETIwRiqOKj1Lj&&>K*ZzzPX0CTuyrW`~YX+!x^TTvcUE%2m>?jo8$b9@0;~wPDd1?y#w9n`Jd{7EGR9-l_73+H*)x?CrHBx@p>HoH!Q^${rf7(fwQA3X!UD^;jw`tbCwSB-`5g5lN>ig9RBPK}0{Rwr`yF<WPtL^YQJJfMl%hO22b{0f}I5j97h&O{Lya|PA+=tSOhrSW&KVE4wFi6Ixcu)PjOCSzJCoEGyL}Nb*6o|teD@f4pN0igEUE^s-_;fyVZ<`9Yur|e@8%k=f1DTvic!|r60)R)QoU>7b4T0#b1LTT^3eSVXO6-q*;)c{}H~KrDhp}Z}rorN!E|Q&Db7Z-LY8LsSB8|k5N;%!B04Yx!aaXyAP6e*}7sql)neX!(ZGvB}CFfbeKBXi(;qK_>UpyEDe4)D90i*PLu|2AwZ^(z*Kp@rXU8O63HrBda!Ywf7E}i)SH+2G#`W2eviPsalk;-z0{zpyvnFb^v(P=npRITfm>}Q6d2iIUnHEfl50Cc?Mifxc=_l=AjjW?1as04T$@CLeD_B+G|MSI?r4H-iK*G3?kP96H+**wG8iJl8*Wt$7iMiCIUZK4>C&47WvY=_>;USk0wBMy!QZIcmwkMh||n8~@Rf{s4BGAPC6x#e@qDUooT_2~GU!VVj=>|wHJmNAX=y!7#)Dy#L{=Li~-ENB(1;q(>QCa2RDuNyTAY$t=P;!4&>75j!>JH`jXBtt^3^@$|hNZIW748%BeT%gyWN?zf!Bt@s1(A<ANAs-fyM=FdG&cy+FiOqlvip};B?W@lA4!U3=m?#*Uht9rYT7`rMb7EF3Hz9sD3R?6H6KM@i6I4M?yYYpmE#V!rkv>pwIekElE+yAp;JHtt6Uq_E*e-q|yh_g333*+q5%@2_Q*ub|M@+_ANq6T=NBytV6)R1;{4zIAD8SuWU4BO}`rcJ>{8^)JGa_nR<bZglytN=}zlqw;Zj5u1dZribCKLIby&<CeL9#nuCgB5tiKu9u+`dlVj_lQ#=Uzg_(-J#o81)Q`FV9{^eRfzmK9@0vWOvtQ+9bI3{S!5Y2xtn7&Donaaj(eEan{^yB|1Jwt_XKVUERBUQsqy2RCLTNg$;eXR#<%W(0T<ExbdgYgB#zKmFEjJv%|(9GY*6<L=L=o7dSKvq&|u{MyN}(OTsHQL$TgX!PkB97%1rRvGJCLyo8%km_%R{3m6?hA=u(*t8UNuh;JN*qB!#;LjrJgK%agbIPyJq+<9Wd8w5MH3abgy(DrX(Yx?8<ecUBIE?H@DudQD-$<Jg2_Q;E21~NYrK%7#zUQPr*Y7u)x>CTBYsOC}T^D11+|B0<&Gr4$6EO(ZM2hM)OmwT`yDM#YXo-FGH*@XLbpP_hU!=NMFDl!1EAAFArDKFI>UJNUYc^4K5Zal@hamMsVPr^fTb>_w)=DfcyS~{d@rWA@G8aavp=%3jKy?ZtsY<UV1jlG4|Copa4;=!OqF`!BtMZ&U+@j19le9)60e*;lzuW^?AG@Q!k)p>8WR30UahX;oVCBbtx@?mh0*BPR5lKz@m231!>S;$qAhcH(8;hc*H^7ADmhlYd0K)4GYz`f7Hwy#N37?gDYl7+&yc)D(=VcB8ENglTNs?Lcb3`>>JD+QKS%eBy|%A*ci!6XXVdJEVkk<&;+1N*(Wqw5Io4$B9WnjzcAWg)VVu3}l>tisvRMw87jhO+O80iH6EF8+o0O|6<aI;HR@64?eRBlCAQ^$P^*{9eBf;H$vm3VL5aW0y8N@8#B+8LcS79sp?i&LgwDy6!EPPfqiufJjfhg}o%mbymnY=$bwLNv0CO)fWDLcrC1m$?r>;w?;h4i(zcY|0C?xAEXSAb>~Tpp7)-K4QoXaAJrc>(rJ2WiA^xaMd`O}5hdF5@a&|sWar^(>>*B3{){uir{fQIr;+&LahU#+GmYDlL;~Pb+GTiIM*51C8blnEP6n2}$Po&aT!F>$gHP`0^(9a$+P@UY4|$2%RQ`!GfnEAKM8|y$CMGTYr}*Ugj<}5$iNZ<gz;jPE=hR^DgRT0#^ZQ>dVG{4uFwMgFCY@i8@+Ldd3}q(ZI0dsIaR^>Goo_G2y-X)>vxv^2G1P&hu^S(}L-j1(zt5|%ZLV^=p0l;V96FO~mC`}4id$qjFO9N57JJN(DYj&rj6KE}PAi%d148E~nu3)&C0jp`T4JR9x4C6YWo6m<0v_;(_+9ofL3?pOR3smgj}%qM@*`VunJ@`JRS*fQ+DDLSxm_n!8)Tseg3k+82}5<k{wVx#8_AQ6b^C*x|73|Ih(>2gR4tY?6YpT?w{?^dN=J%hAh!{x>w6-*sl!vKr!cD5N<*<Ku9g@V9*ugX+TeN^1*wxn_4s&%I5P>QHI_ep$XzqluyB(!Tl^BOkan~T!UZDcaF{rnfZ?U)sYSJ%9+=9HYM}hFFu10ZQ2qYxB>BXBmwhYkMRNWe4r6XM0#plV`(P;t*hH29#>8IZ7vOi6Gc5ND1Dswm7ezpZN+wCa=g*RuS3{bKvz^G%)xG9s=1O{9#!*38US|V+T`kK)0y(vLBr4r%Nl88ir814KGme<2p@}4}l@OBc)mds1yA?v>k79OXESVrqp8k-%*7EQevixjpsAal}%hMH3CI7+%*Fk=RH1Ha@F&N(3%SOR$xpBw`=Q6AHVVAyhwYUx`oclGE+BqsK2*2PlAAnI?Oyqu;tv-Q56_=;P-ZcYZOD~bF-Y+)eH5h`Piy8F@p_CF}$`dbb(FLm!64}%i%qfKYMd^|p0N%^MO=LU9a0E@PR)V^#O?1lT5l|`Zsb=x?yZAcPIIl*c_-8W4Pk}W0S3GKA)cFSg)vXXg`Nkbt!2Tpv*vnNjK}ikCo+|lmM}7%~Q20Wo>6S#_ZMXHp3aj$v8UsO1!>I5PUFjS+Vtg#b7IeIp`xyU9g<9koKuaZJEg`R-+_v34PpSHjN=?&G44KYLB54r@J4Ea*oOj5)l*-pX{PQVQdZ(3Y{J2tiiF>80bRNhN{>=wAb*HoqAubi-4GRF*@2y5L^~v`dE3*msfh>Y6Rc^o#r@nkGk+{39qC8ACEhF=TS4v7ZTHv2(O!y%KIZxx(64?B>w|-or^xXY8#Y;}50vRnA1$R(Ugi>@L&nwxdxAjGG7!cUdup(`d(dSAiTzl5UopfRY6bY#{r)tE^c#g%o4MBpg7a=+7%sE%yYpNHKy_T6O*YvedMc%ApnF5Oq2}3_jHY7;`{v0WK{l6p{n6iZu!iwminF#D3(sFq$<dxiFqhK1#rgO;Md!pJ)!7R!J@<K>p33U6uAU8Ny!3l2y4N#4)1|omrM?i<T07c8^u4&?%YBcs$jvYFg`L*fV`ea>kD;pQ6>`yiDz1E`#ubMG^-pUY8MQKyPvlLpuVeoR>b26?T6`8Bh%^k!1sn$u=f`8<1Nt)TGXK#gczrT2bdp<=&tbFceT_B5r&keH2cD%fYOhg7)zq$X#^FS=zh5iinsZn|6=#3{5S3#sf1HHiA=7XZ?7js*5>8Ui1CQ->F1voy^(_@xQDzGVIALVlJgHra!-wRt{^o1jq5}Bzj6m4kP6>C{#+X3enlAytBi+X74MF8xMD)JZ~ya>i!jdM{q(;2BciuJmG=H3lnFqKRwQy}i_&utf0VYLZW`eYC5$`1~UZhYsr_Ho7kM^aViDc1g^)0jjF><AvsH2jpAA`GT{;h=7V9=7{Hx%FPx;u>%FwY>GQ`}-6I%96c^7JQF+6vZAm`S05<MHXkAeTm3<-hecVL#hkXg@KW*<W$PZem}Unr{PYg6CqhG%^cuj_^I+`z&Fv1f*2)<hbpX*SPCDwLYKe|wzHVzvX^#Uyz8cB00>K98&i{}=4(tj>B{`Ak=g+U`I1uGNyM=PHLRGeGptJ?S;Gi-^`hoMxXsBn43v5e+oD$pz{L`Am4S-S9sUYnf<`{2RiNyFNVDRD>Epe{?Uz-J7bw{*gf^YK?k8Xlh{tzaz{$!q<qfj#SXSRbn)8aQGz_ufV&+rQ9*_RDC<*c+?fnl1GNp0(W6NeRR5SDg9vVlWo;!FLNU53$OgaOD{5nmk8fRVwwmuT4{IvTjI<0e(A8vtG3keu^ThXFz3m0F1WL#?QGd3b^O2y`(?JGeds%9Nf`E=y*a4`IGV!nzz(f|r4;O3*GjUqkw#dt_C!A0FB)P8S`f7kl3f}DQwv25|sVlfAJR@_lqjPfF|nk)veo*<olA>w@7D<GGv1CO%vL~bW0)L?l3lTI!w3>%rsmjhTMeyLE}4UHlS>sIVPaxRAKDB!e_*U;Y{6<ECe<VUfMKLRQ#Wp^HS^9ng+Ny66XMUrsB#)0zG7o^1OA`nSvze&~Z^2_pN0aAD-7c#Yd!X%LA5guna4DHvg*E;!Aw&~|}_!V?{^;c(98Avlh`AP4QsxZcszx)XL4VCR>eCu&JY%(zDg7IvXLdr3n!w*u=xpv8pRLB4S5cH$36t+!gq_-Tc?eFJ6Y4x$8^ili?+DOrqPNZv4Tz&;OAmqMoHT_GZ?a{Xkp(nm5zH`FrS1D2IG1>`;%;nyo+@eI3f|!#adfP3U_;zU^3X~y&$`IvM35n!ymhre(NohfJ(HfHCG|c!HtCic0rM#QS&_@|@>}K3#IgRHCbHCRK;?uUu>P_NqIuGsHmK2kewGs?1nNm=3H?sftb>V2@dxr^R<~^{?KmR}Z=woF58iSit0obPBkVufNAtGYyw&+ScRX$0;y+yW?yI`x>iPYl!{8wMY0h!q!QQtiMd{eBJJpHa9wX4gPy_1C#57{~_WQ2r{SF74nJ=MgK(<26Z2`GCV-aSke4PBw5VJ{z1t`xJ69l-#tMaMXQAvS)F?KrPrK-^F9&^p#nHhRnU<&^?uwg>ina^w7yG1)PLztVnMHOu=ddjWa3?yHpmIbMD#w5f!udEZ3re)P1hU?zNNXTUGsEO>SFBB*S{1Z3_*S9Ywj0Po)&s2^(y)tYclxw{CUtG4w;Z{z7`)!=XKK(z5xAA4BASoNkhDUrOUMCte!V5VYvY?Scmr6?1wEn`Xyf4Sy_Op==Z^_=>n99v?-45s~W<K;m$NZDe(A+YftpcP9j3asF2f>0LGIj|nD=ovDLqZ3Bg2B><zt4^EQy6rpxP$s8&DnOrdXJWrjWr9YtnL_j<@@C$u!wT-bNNmPselg(<5Wj3^>3rw;_gRZd{@IzC?}%qOoX$3toK&B}6+Zob`sBFyEu#t3KQ0?#un3!Ot2QMCTR2!Y?3lxiccw;g@&COpE&(#y_Kfd{qOweh5e3y?5K-54JN%&^(}t1@=4F{||5AX!diZdHrJauJFtaRYdYKMgpWE#|m?Xu|;l(`FEM_9HY8IJV`=^aaRl~yY!VRt&*i$5}jy!!-w<{TS$}Y)7g)LA%@e*ycaVG9Q`h+Ngaj5fGByUkeGA@JB-%yE*!*SQKz-8h6s;Om+M<mATj7c_AB4L{SI4hLZHkkYl?a~Is=`1khjz%w0HEV6_W&iY{igK;d{x}m4eie#XOzgo5beBpi(Ee*K(6Dk|?EQH|D==wHIR;d7);4Ztgwi`zHlsa)zO}G{?!fc8NKu7u7lb?fD~mq5;L5iUIGxoX?M-wKZm`WX@Vsi-xUv7Mc^Wp%C42jMpz%<@S5dhRa3B3Oq~%s#wcOstKEOtqd+RV6X?e2A^%vj6=h%ZB7$`w?8a}7MP*yGS^=*+EU;~ft=Rwjpgbj2xZzHNqHJ27$qu~GP{R0pxP#MS7B=nBUO9w~6WRxo@h3<R2Lrz_|S+(~Bb3HPU)vxSNPw{}F#H4}-PN|p)%u1gCe^`y-%r$DUtE-1ur>SovgN&SUp<<%GzUYMqA784mQf4sf<t=R+AFH-T3b})5Kzxxh^_%kC`X*{r{Kr)iuR{ShL6H?IbPbI~1Q#>%Q@L{(S^{n#An_%juo^D4>a>hyI7T*SNKCe+4lmh!?OrNblvURc+KCpOU`xrv-q&Qm=-bHZQj|)8;IDAk<i48(QxLs_xmX6tqKPvv!TXU`erQM{Q*u-oMXiS6h`BEC-ig}qR$E%_n;3<oU<HYSvSCtaY^+9`a(G*oXdh{~mgKm|$XQ+vuJogfjEsMNzjTa)!1!mdbA;iONY&1#KDJxesXGVopXV~Q73pZA13eA%R5)S0<22b1kLt({u()XQKtIhHog2jRl=ycrc%F>FNhSXbvo4imVQ`d&KoK3i2*RswckLa?I!O4@kamIVLtT9~+j!<i?06;gYu7&V%J+d)!yBm7VIf0Ah~T}5n3mg@Db(KX2`-*dh;@gl&m5yz_#-gbaT-fWqIXtQeL1Njwz(%(7(JCi$%A?2eni#Q3Y)qq;C~dUS3d)FVl%f(73)n*3;ICqOUf{!ZLr=-hnS(kQpnIC26hgI?qd9n!=6<y2jaqcF?k}f6MPnOVx0CkGq=W(u>hDS<ndbrB%Wd1?ZWe2heL2!UBy;VeHkB$F#s#t3ezgQM>siXG)sfkki_<Z(|xx0zgzXKI6onRyMGXuWPD6Sg+jhDsEpwO8zg5KW31P$@CIFA!nfNS)XX#Dv|=u%30v=@JRJ;~XM!J*S`D`)u>;hdHB2pF6dH7FrTP?vdx~#{zz0PSNbSvr>40%Aje@?ev2u?H#Ov5dX)n(TFGf+QSpX43zz7+TjRo`}k!-K3Vg9GpDL^X$SjcIsPoR0ks;F0Uj%sUUo?vy=`%R$+HRb*W^J43qC%hgMfmBJEZ@#BfMJN{s<=>DWAwusIr$c|+6K&82pEIm0JX_oHG_*a;RUeEVspkigUmr`s->h{1oEX`+r7+H*Haj576b4IiLEr`*bD8Z?ZAvYYvO}n0Z(Wx8k}^+H2FO=EgRiWTbHe-B2lT!ul6OI%;e~EL>jU+>6BaP|bDPoO=*U<J_YNDV`o>klGzOfAdEJ)dhU;ADWk&fI5Q2*$egvW3LKkOvP*qTtmFwEThO6S-suN!T8hVRn7gYfvlL_SnO_ekA`(6w&hg_|o7m@r_Ju6uyIv`x8L{UtLZuDj6Cp$msh%&MXNToP6q_ejo<gk6A-V28>Sl7}3TVv<+DQ$Z5k-&iF=j!};Ku9M|=iu!<`f;um<JIg#8l+54r@pTZJj_0R5_T;T+a%mbl%E1jY~_N}pGabQa!=S#dX+z1=bQMakqnwz(KXR1Rl-nUym)<~uV;d=y)EYHTF`Eg_RTM(NKRxtO0Sr?q?Ci+N1VYMtf*EaXiqAL;VZtfsG{box;c^2Kf6}ZY%tD2n0<1EZ1Y$)C?+7Lhl5c0zyF>En8ow~h6s<2cX@6HGty^Fg@pL#$S|ss+OUU=aJrXFPI!7`<aY8E0iBqx&-cW(5CJ)z$s2rFIa2P7V`pKJfiBu%bSRDeFRjy_lk8d&i?A^AvP_Oe)aza=H@)9OX-6cq$sx))(;E@BZ<d9s-uf*2RU_v!2GJA;Pc49QxgX-^aR)z)?~2mwHh4#b9vt^LS5mA5&RMf}N4>w^H|ECPqu`8~5ty45)Rs4!WR$lJ#_-<A70s$-{-(s06bGZ9vgZX=3Mr51nQ{UT*e*@l*|XP-9T%RNVfh-IiVFKwA{G>O;I3HZCFt9;4-$BHGxSrdmhG>@+P}&h+1I>&uN)}`^-eDnmNUI5LT2)zlHlNvOhzMZ?dWN~tBcxw4EU3DD@#3=Cgu^KKZRptg!-cIHeE<zAAr()NwbE8xgX)(aJ8lZvKEK{_O$HM08nBMd*`+mXGR0Y4U|70s5`CR0&##0g)~G$XPFG&&EyzOT@Q6WQP*Vuu?q56Ygb=PaQA)`59$?Q^lQyFs4(A4dD9#cK`_L%^tzV9U!wbP4F$>Y_7YvZ6W7%yG6~O`QEYWXl{rDCO+xZ&<HcF<o9&jZw+Fz3JybrP-%<!=uox`ItbvizO9GF*OJaL32*8(qkZ`v(PSl8$0#92OU!DLC!UOX?8xrJL*5{;zxcnzCfsPBeKFh`@0Fa-&_QnnfZ<;r5tBvSTkKs^sXOH2nt)J-PVkA-Oc$S}~pkD^L!5VmTqvh|_a>L)%!9^Ql>w@ecwLtmO3fzMN1!C$Sb={8${uIM3u1v0v<>wNhy1(jfB2(S*K#f`^z8Aq!@+UrsM#&VGKi55ig*Hyik0NG8E2nnsrTkqK3SseaVL>?y5Z*e$;H5YmOVHR5$L<Nn<^XFo|A0-fiTq1-P6X*W(cyqP3_uqkj)G5+;rJLp_x=Hnq79;%f#5%KpVw>E-(|9zy3WYqhOQ<PLn`vd3tJor&6h6P(CJDt=1k=NQ4j8wGGv<nBhCWO5uXSEUCJRP|I=XufVh=n0FYHl+w}V;v?@=H7AFr@5%?*UOl1w{8(}m7qBCVvD<Y6ZfWwPA3Z!@ep&TiZ)SM+1<!2ImHln2d8*-QlFd2U$t@J%6u+%RcV@N8nf?tY(xYIiZu$@H_2zv{(-vUS=+B9W4ZH_29C2g8qyv_MB>fb6K!sYARm+u8OZK2u8Q+qwW(L&zu=;rjCppp3q$6WL4md3Eo&T#E4LN1Ef4@Kh*i*{-~EepD1Fax8fvgj=X2o+I1)b<YWWKyFuwBi7Kt+lHqH*^VamQ}TeCKPbIu(KET&{{u4rErKql+`Q*TqPoN^=1Xe%R@G;Q_O^bxQn!5r6$JVhcCpmu8K*5=sOHQ62b^;<)NWd4`p&S-l?{b@xy7MYB)=ww&E*UfGSv1BS}j1ua#*Mpkv}P`>NU<lSyeD&TfiAt6Ye5d=**{5yPe-n)5Mw-_fWB__zyR6RIdzndmVgi?rUSCzP;1T+TH8FAT(+#UA4*p}?dYU$}h{E%VDuujIgtVqF{@_M2UBX*?{ipI6X{Rb|_)YPOP;e1T@g?T`I@k~dE{L*GBc&~wNjAWp)>hgBP=fiAP!HJ|*8DG44Bk7ONM>j3n_g4GXOCeak39_UA(Us@n!4uJO(1zuH;er-C|Ah0Dh^c<r|-jJ?jdV@H0jMl)`t}Va8Y*|b=u3Tl(Xbxhs1MF#}^nidX<w<I7${<v9h*l(MLT*O}AqJP^0dS9GIF^qX-=~<jfAfn*OJ*j>d^0n=n@Vb%EnzFE9`J&;q@D*Y00is_AN!;Vg1s6u)w$+suar`@aeN%=O>96B75Ui5dB$Vz;h>Z^n+qG6qcUUss83@|yluFog2T5^+!3auCsv1Wxwle_a;9jtR_AOA)B}&$1(Yl!9Z7QD`UBXloLUScw0QtQiSWJ)4}K0UiA~CPUsG*JJnUx3t6nsssUIUmNPK{?^^ifZ{vT4pI)srC;7>7hI*K=^=4NufpP)xFQ8`rz9Q#!~XJNown7KGQ25cZ)iDQ5TEy3@W5i-5P)dy(EuUJOk_Z|yB!Wy7ETz~ENt{+mCY1lU+rpMoAVl5^L%q51<HY@YSqvaKhTT-(a=OPct<%=V9shl|4NQnHi@iIr++(TJR_Q=H%$_UQH-d!gb0Fs1<J`BMz7nKs78!#eh8>t8U@M6Q{JquAU4?CC%zFPKcl>+$y!zjx+VLU@3!xHYqRZ-YaL$>*~(pka?ct^B%hbHt08cU{|AEWb3nkG7R9n7gOx$h6a8-r|y|JPbHKm&0F`C<bpiP~op0*}WVUuQ%Dw@;HJ-R<+-l4G`spY5-Haw|nOp3fAC94w?o_X&R_RiK)QS!KtH#UGL}la$cM(ZCpc@Zy&NA2om<vF!y44PtIg^`=+HX(lxOX=7c+=*-Aa(aWi2_e}-x6`*&$lM@Stntr?i>%5TAIFVqUPdtW#!LfES7{b7ze^D$_P)$22XO(nn2KDcL8?GBk0cMGLeYh$SKoL{YQFg4Bdhh`*LuN<4G%_w?CFCK2;`k3-5o6*p&cLp(SbzfOqg^#m3D{?EvB{h7U3S-l2a&b%j$w5}>v$X4)zo({5ehSnAZt+fP~JLL_!HHqje53^T{nv`H->3D)FF!F)M+tIYyuS)YB11@PlXJ7OnbaYQ@0S5{fIJnvjavq$GM<t(<oo?C1Qbf|0ZVPTmWz=kaI915tVlNt&ek>4>%stOL|V@efC*7Mj}A^F3fYz3HbI_2v1K<03;CbX&XCS7zG%Ti`)q`V+=*OpfizC*afT<qnCkT@ydvqMkv6g*`KWFWMC!^<F_KsWd;cbY2%myO<M+daWlIbNGI)ZB;!+PsgWGM1OLL-b~+eplR(CChDy?=X~{Ff?`T<Fqm>1SY8Nw1^`%tC?!RlS@k1-*Fq}dczS~nLp95#N8Pdb=7@n}m1P1Q`E55JScP8uXd>0SBLHUA%6N(kYfs5p^9i=?0*pqodK<g=~l7-K-lu6+S^Z4-lnZ{drqY&KH=>QlU$bKD(wU8igq--BSSmbcK5KKX_0QEz%3Fso)?hOl|c@f<>bBzuw3D%h(Aj}WKN?nK#MdzCU62p<<L!Qc(;xL-)b_Y(%p92`Q!$H;qBR&kh4Vih{&st=KvA|b|^(S1b#q+3r;T`mipP1i=11kgpB_Llz50UKJGmc5+w~;5#*2a{as==-}IdK}+iu0glW8F!3ZI+C8n9QKEm<K7Eqn#nCp+3#3+~h81<o%)p+m?&VS6Caf)sL@R<PoK+K~|FaZ2#Xal6s+yPK4LvT=U|+08cDZGekfI3KR5_@}$Vt2aqtMz(s=wr>m88*J#ZlG~I;jeyX%)qXgo|<lXdSRNtxxcWIB=kip%CWl9Sc?PmB9VWrW0R6NoyA0YTvY}X)j{-6ji042c$!X43F$N#+s8Ln6ozx=tIyDn%>MAH4`#No*NawQ^F8puXIZ_#Q;-4XOIJg&PV=xe985&%_TZ0Osu_npUL12aBgq9%$hGkRnQ!}|ckIHmNiMnAX@{j0K6de0H&wWsPI8@&YxEU%d<1UzMS8*vd>%scXeHwJ_O66}n$wl(5h<j+)^n22i3g33T*Ant5HKJR9S<QBz)M&s*L-b-`R{TNywj4$aZYI>T$%@xMNb?o;X8*x$tB~aPdzso+K>g^*!7rr?9Z+v}S*U))1HmLZ|f)tu|l%Dh+GYT*2YB*>NM9gu~9a?hT4di({ceSqe-NE#I+OG1c6@w>(1#t>CFqcvxiwEZ*izq&Drlr%UO#XXmG$foIg)J%ngKzH8S|)}=XbP|3;A~G#uzxpLcp_4U&8?>{^<}@oy0$;+OqcR&A?w3*V{U-lF=DIva8$Dm38smE(BW7l1;rhCr3~jm;jm;Jr1zkbpVt5&HH$r;XrNWk!_a_C2vio*BHBr@RB7zh{gu}E0v{OrLM@13gRWv1k0_PTrttNIYlCS0B=-m<yUK=(OoYM{35GHz@r1*sx?_T#oJ<QT-%`T@+Y_LVegsdzfpA#VS0A}S=z!B?o$h=q>$&b%Vcld8k*=XE!CocM&k6=Jgh<)aY_d9ahLkK~EQ_CX^;cPRBjP==4YzR?GM03%bau6<kks}{0yfw!_yHPwE0_F}E_=b-Uk{!J7gCKYxFw{Bh@OzTw)<B5v8W`8i5bOa=;dXeV^2{&UKnLdSOX{e*8~^0?>jk5bBNwC{Mv;E*F6D-$S>teBddN(vV?y-7bMLmS9y|_`bdI8LrUQu@)-ZZcGS572ozrB9mY_14xS|u6&&%rNL*)~ctl8>2Y%Bs41(+mbf;i$Tb6_s)QsoAuC?-5wJu|Em10&;$cXeT6H!uj3*=|Dx)Bl9?z{}e!UwFF-bk>Sh+c|v=ys4iE3Q%$<?e8Q11L3eldQe2h05PVZ_eKWeKYPm?%RvCnlDfQaTfg;&xJQgiFA0VLXOJIbK6NbwLbSM%L?rh66vNGOrS{rVJ*^Q2<l){Jt?Q-W)yMXIaL2a>6eIndH#E23IX95EO32C{DR^3(_7O>#{^hrk}4)UJPOG%^bQWjnw4E{w<cDp(=+p_PWOO0fh}~qjCwLTBDEFd$bkplEqH$&@rP|H+J!p-+Cr$r9=Zu}d;BZ;y^A|C0=9MDmEiAU0c0^rQ9o<o*%R7GC8l~K51E5yH&}xMaiT6Kjvuv!+Ne2<Fi*$yexGNb@B>r0_AGl<3WwIJCcZsGNr#xALih3EEPWn1mlkmLY0XU8*g~Dt1&hxYQXvF~$!+(L4TbzlhY_{HkN3G1!PO~pC}Ur?QiE?6kV|M={^<j)%C<57r1FoWEaZ|Z3W#z2l^%-fX1mU#gX?yIPgW`(){kcUQip8@1T*8dwQ;ECZI$t(T?S2Kz^P7yEqz!qKqE^w<~_0R8&5X|H6o_|0$Ejm<4oG4Q-PO(CL2dPv@@`Gt8cs+hW`d`5Lfh7`TmdRq7#r@_7l|HG)(|(xUfRdfww%K;ww8Lj=#x<Tp;vMSjPPS|5z&uHy!;ydkXKFwBGlf_lt`^-Ylklx{fOVed<S2cJqYR7uAm%Uz1wZ&pN$H;DEqNdX}JJd;N=NPrO~D^7W`mQ-)aD7a=0p_GhbHI~cQ+e8E|&<%uUgEURa|h@g0P4y)i-52tzgeAu=PEqB}UZ8FaTYAlg1LE~H8!rThKc1ed95t}O)IVfc$=I(|2;sFe?D~Fk-`m0EjV{4F|<mzWNrfbUB)pSPi-3y28=u%!X?zWITfm7WXpJnzKC<zY91VDp(BGUl=`dOoe!j}B+QAIXAl3sED<!r9KT*)=pa@0Yjfe~DJHm&$E%!s0lxG+kP;Dj@G(g>qW`8Q4N<dWX7?>m@aW18-{Bpz1%g6#Jj_87S)9h~?G7$)Uf6#ef+)Y5pNV@+P2?BQ($6=k9=7`**p>-f4l9Mo0)E5kY?IltV}^KIBqbb;r}3DJD=Uh;&afPy@&VGj=NmLO8x09wS75)3kP(Tv2UDcWe4Jpl^vi9E8LHCSsH0AsmW87TbJ<xE&WTlkUV#BE$hn@SAVS<+&lnM^H6BeHb0r%|H}2%V`T$YjYa9qY_!B7q|xPPmv6wYrr{x9bLP67(krDy`#gs(9Q940Qn+&cWr#B#OwcIV{Zb;0kuQ#n$69H2M@W6qTzWx)D(SXrO`+K`AG5!J93&><yeIFMI}H92$8i*03fIzWr~HW-)<v=TAKpodaVw;iNP#lzPgFoX{;yK9jf<Ivt@R!X3ha2J5Cj(p-e(fL{Zz6TXWwM~y_Qw)3%oeNc#b;VE}rJh+Yk2jUHofU7|AXOwWH3;0T40UQ}_5Ij4JRBq>nHj?s)hYs!~)z@*d`ZM^$eo_;3pIH!wo~2x<Um`OHm?h$Al+TcBlf<_yxiqc`gWU;9sDD^mi_h4G+y5zSn(kYh*(94#m-l{k`P-qm5H%K;IO>@F*`bmzrf_0M)NiWX?xlq>Z(CQc{c6H65bHk#L(Xme@ZiZK#)Z-Uc<{&O*cnw1g|IWmi9<0ohU6+-hAF2JQ~-6BOqGFODS+2TL7-x*T~Htr{=Ju#VN*>X`Oz%W@#diVY5?2S@NY=tq}CoIbJ<+AmqZK^urfW)Jx0nA$%oJoK^w+GxbQhr++CxJ_t3BCrltK4_1~M%YU-A={=b(O0oQTMf!>iyH?lLrhjj&DGpiy85`JrRxhgj;1IQ<Q%to94pe|nVJm8Z|?nYF?L_-1j7)P`Z)G54{(*)upKegvpC)!!_fT)aFkN<gS@9?~)p2RjeUnAC8mpQCAw9ju$42GOoh;l{H3~gfcS=6w_yw&VA9CFw49@9v{#E?kfMDYPNvk#0xgpy1#_9W+r{s;)%gd6Q9_YIOw9+bG}0};Sq+r=ex&nPl}+Zh(T3~kpol4Pu9BcEIz9!*Bq(5F1X=tipjtwH9X?(*+IRa_=mZ285JBk%(RJ?}C!=OZ{u|A_<}`s*~8{n6Cba&p5gCCCCDB6LJ-Ln26O<btuDSUJS)u1hpBrIS$|d>RmXhfGe)3xDJ^)YzymoRA~bU-T=HR6t`K7J+j#d>;H2c>pKQV|Ph55Vg$U(<hsi?!Vz<Rt=AWkTpX-{00HmbBjSUfA#f6wx3o^+Uk8s1R49jeKHFn8Acaz-HydpfF<rQ)|f*9Ug*CBxhipeleJYIk&+28H^MlfZmEzkY<RK9no>U2^G8blekMB@V+$YbXpfP9@3SpRbEA|m3*j|WgRXGe#veUs+<!TOt2n;`ppAWiTeT6O9^(dXg0I>S$$?D;t|=>)Ixu0^!6v{`7jg*-R{kl1bFYO-w9H+A=oY{*b&36d^FuWaTSkgT^B-6$XF*Tvs`YcO&FCSv4d`lD*vtg`i^Lzpa+71e%l{t_gb0&!Zbkx2znJ5$HhYLPG0BPjBSNR0`9_U;>tkW1;4lG?+%>S7@)f;bus=h=9+3*T)tBHwz&Hd?_XpvxZ5hv*8GKF{ibG?HL38@LThQ(-o4*O516KpZ%2l2)km``f8UaXKQGVFRNPq19<nsKUDFM;!DQ~z%2sN`cd;6JXGVvb2r?9X^{|g0g-1K^XFz9Ba7sAG@ri=*!R+54jT5TBlwMbxSp8$2ymlq<%`sOEabb7(@eKL9RSxt}ppm?VL@SdND6Q<0``NsF6szgdFSAd&9ZQ$VTru78KY3hsx3^bC&s=svaMI!~1H1Q2f6L};w!U(cQ*_FwaSzjr5I;?9IX#H}U54p5~MP*;Fm%z69wF+M64>zX6^w|aR+L>HT4*ThDyJS?21Foq~WpTx@;Ne6}zS@R(`Cnh84e177UGXXRGXLez{VmlA9N5;wDENi$-Qld11M2C9jR_y5@-o`H)n7QpQAK@D5C7Oh(H(zZzw+FHvu28WHWz3V17iZ%yla>zjh|~FUvtp8#9YBgd%*qZVgw#Lz2oz}>wMuQAT|X6;v$eU7$esDCH87#cwiZ~EHxL4Y<$GeUM8Blw3`wW@8Rw6&QsykDnMKx6$5;luH@gh0$lRJ6=QKK48z6UXRJ1%4Th9SDKO<|*Ts146_oU11u^W?XYQmd0LceqKsDd(*lEdzHRNFlxDO_3Qv#%27i3U2m09hq5&$hL73~h=|D;qNlmR_MYilRr22+@7ukVd*t_51>yP;$R4}x|vI`cB~goj`o7LW1mDV)TVf4rDn#g~crSwf|Io@+pkW0qG=RxU3L(eh~uG&s7HV?Yr}dYRqY1w4#q3MALU@w8@Dlc?H0GH@R==o!d@Vu!>JNrRwY+yLE6C%t!3xXR8jhcn_s`#nD)8alH}wg^txXsjn_6T&2sBKHB<)`)LT(%QCu7f+3|#Z4eQtX(oK5+7oX0mUW=>5?2bxe4lu1Pd}uHc%heCLSNLPk{akV+aYX@tk)ogLD-tP)PLm>&JRG?W-{2uHFOnn=Za7DkEL3=|V%ip+9=zK^EIN|AZgd7g3F9gd+~DR8aO6p(t6TjAc0V{bFty{^QvR-oR2HkKy4TjZ=hFX8<QHR8$(Zn{Or`8fRviUq_~^MSEr8Un`jx16Zsd(m@zWFq=x3rzShYS)R$!Hc+>yZ`wqzFucKcChY%U+MBvWQT5<4I%>&Ed}nYfZl~(E#B-sHPy>(-D+6we2GCp#1fG6SNGR&IvwO9P?}DFa&|Bpq-j0ygC9e#zs|)G3mJ*MUu`rxb?#!lvA7*+G`RbxH`a<fUzZL0U&e#I40V;e|+`u#O@JSt7<?HYsl{4kEvW>!uxrwNEt9a(1vVJ<YeiDaN$)n#AoQ8Q|I-iZ+OlTj4!1ckV{U+FMr=Od2)5DMUii1y0db|nd^V~2IB5STo<Rt^m!Dr3wL*u8zJ3A+dLKsb{xqcV3Nz)|iUO07o7cl&2Q0J;d-L3Q~9}B{-b(rWm!ONlK@36&NlZ5T)s$ZAwn5ff^bu<KXS_{p3FiP@`8YwYPl6hkOV&}CgN{&4GSl}h1n<~o46O&#Z5}S<v@i6<A4<0A_BBtz5bXj%tq36Rk{%GksyMIxKPvfiJZ%BV<hU}FQ|HjU)Fa6q#D)<2cQhT^uphie8JEFlD%cs?JQ@2+Lu!;kWzXJ2tqPkFv_A(dW3;2r&8Dvwsv6s>5&M;uKGI(lU3|Fe^s$JN)xknZ`bDo(DmjpFTJpB&?NR(v9u;ya>ZSMGRS_Wm59aRUu8%h)kmdrkO17cn4JlDQyWdX<4n6ney>tW_bc#KcWhO?iN>W+9hbQliO_eEvqzGflk79Y_j*NzZxx%3=&Lueh%alcUBwv&S36LEf~^(IDj$+JuY{~gf#BpjKf{8Nv6kg@(m?GrBSr>YbF%iaFQA*1*lyU<z%h<q1jH@l<JV&+Z8sXamH;Xyp{7?3k%1m1G<=!z4?XZSpQ?V0sPWtf`bN6~60f~YI92$AcMss#`%#YLBXpSdmk@4KgahxM5aSB!0R0gZ`B6}<KUErRrRBs;Zlo>&eKd-CuW_3VZ0YJ9obE*S$2rS1omWZ+0jAG6tlAUgMn>p}2`KpxK>Zv+;e>YAQpgyL|*1Il8b#SYuKVTD}$PUTycW^r(}bs)Cw0|644wcD<p*s^cpn3ctU446Vl2<v+G?h|uewAJgr$OIH^&C2}8J$*D|1w(2@So}k!i(D(fSzcl2!I~vxmxx4F=d(X7SL)ImlOi%mX+7@41_W<fr-Z>h@Xc`>nn^QopGc>A5`4?gm_;8YU`r{W=S0Kf+Sh(dB}m|3!H2)wo`;IB?^<9IxW~YK4ka<DL*Ov{=gal;`uu8Z7-IC)t4{&h4L>=duimbrAv?ma*u16>g8_Fa?56z2)<pIPX<wj4?$g9M0c3OrL4vO`l{S302>W4|><GT%WG$x|iBo~cimpvH8VkQ50Xp$W$wjXs$zz=_#{}ZbeoNq*lpa^sD81Wg#Ckjcj^?^$--4FpY?L3CHBv|Y@Ynx0o!(92l3#pecO9(H&uSQ0Xur^t^?U7N5zkTggg`4)>nC(%{iTqBd_~{R;`O0{viPtVky#+D9d~E4*Ixzz>UHZfUG4OKwmpi9qk(u&di=n6&f685cT|@XF*Habx;83#rAEe5qI&wL9W;KgLCaTT0^k`VIi$f`lxhhdwP8?~=rkO*USzuRCn-s(r<;RSDLHsp&Ym)3G9`cRjmPq)eScmtq#erzKg+92U^?WCKQj^3&k(DY=DB#I@LI5G^Iuo5r;}4gYBv3fjZ~ENpxi!%1Ajfa0RiRMdg5!VhDCibA-=hXy_yQf;#V>?Vea|P>)VbKnAig^h*ie9MA8$IIYb<j*7tePF7MARPbL!u;C;h_@i_C+tmDdY(%N!kI&F^JY`V5K#!|<e5oFzy3daHMSL#_40mh&`d&a8Ya+k^n(Hgs*61u__uIild0DI&FX#ud%_8pOkEYIX37dPjY%cn58vc~*Oh^8o#os%5z;S03tPgn@_34yc((#qm)1M5Vd4;~(H@VgiY<LFs>Gl454*i#=QsEg67w51v1_IJ0iahSPsPbD$cRu15L#i@k5ORHyjFrRve|5<~zjY@(_`r1meU?2<sFb0Ro-zfoX%k`58!wv5gOPc|1R7V!B!Q%gHo5cOKFoRCW^X{d=hTURR;J)KM;dvUZMA4x$MxQe%#R1Id>E-rhLdOsf<Qbr>v>%Ej2Q-nz2?<lN)tKZflEslH;x*g>ODLskM{Y(1SijN%uVFn^1cTzU)yrt;>$6JG-(-mD@u6K*2zf$a)H@f@36rbaW7i@C0GTkv(`YRz-p4HsH?E;lEw~7VS#kpn54_y@$*>zy?_d>L!*cX}>j}6>-*+dmA-m+N1oxq^$IZR%9q+4KkgV<L(E?hjH`wR<eEU)XG^W1y-Wo^g!Zn$!s&`^WbwvWC^rfB#W|WQ<-IG2}M$;0Y8eUS`AlUTBZMs0vQ&9npVBbegzYeOkuR-<zs8_3zS#rZbXmoj6m*I8%Fz<wmq<FQa&5&z)%d5`n`2{9=OMr_d2y+39+cScu+yA^lzFhr6B=1Z3OnL3(Z)mv#|3#|Qlp9D%&hFI4!Y6WGy8H-e1d+v{)Z%fKwP3=sLKz*nrV{k|4h-E|<qVDIif<fC$+P4;$g9WgI`FTS|DGi|pKdM{kea5BI43;7Gz{&Wycjzes4Pnp_glg=k%JHwNKcw;J^`=_J^?%?Vz{f{3v}?QJ|rb5SU|=&m2^wLzEinuR83J%NB3dBxUJ-T*iuU`y1yH17_FMPtb`mZ7c!^2em5)BB_C!?1iAK$5172NC0j82ubYZ9!~<|Wb*B#rjbYV8sVERX)<fQnhO7@*eID^St!)CmXL4@5Rs7!mNDhomK!0>(SR$@K^!^9pHawY<YYHqFM}hOR(37o~rcI0skDe9&R&zh_xDQomQ$+UmEqAA*ymnuYL-o&27*S-=5mtk{>-~<jFr)Kd6T<)vU_uoHCJt|nfEa2}J@S3&g&2f`tLdzyaw%*|<XpH5mD?~64$Blao=mn*U~kVGK43H8-|^5{d=Ur-7p~Q%73>)C#V4X0H(1)t=>0XXm*VGoYTp6z>kxwcrteEl*cJ>F$Og2s-#J*9pHq-7J9{Lg`3Dz4pXoq1KMDJxm-pv|9t7yRWp}ptzYI-k*A82?Z2)Ufs@lv436Ed(gg#(={y!LR3vH$qu`D=JIAue?{kJBd81!&;9-Cs6P*vrco3d1HipbkmUC&@!*hK>kdg5WT7R=+1!1X!PzYQbd3=bJ6oVLXjECti}7U|VNAQQgyQPlWbFnkAV%VRkukTd&CG72t&!VuVzkqoYY3UzNn-TL}h@K^sSKVxA-jsA8wVM_p9RX6_#k6OWD2RIveGD};joNAQnxslReIu*)fc~h_>=vL;RI~CW5$nT&n+_dI;|L3y1bRY_9-8b=@#gUzGFQVQD+Lvze7`rhJ+~+Sgc`u*q&sjvy%DD>G1>kDXKG@8ZJ{OP?){-@w=Tc`t?oovmUU}*6!VZZo<kII*=}f$H{QIA774eW&m#aZ01<LDb2#D#exlKZ5XmVWjnL!70`uubhz_3%5xRJKhT5KL=oj6!LabVkLux%@~{sTG=JxqbNB_Pq(5~u}Ym!u~6`Oyk?Yy$2tb}Gi=ui)wSf`90&*l%zEaapbDFwRu(4pJzS*;?697ihtp5e=6T3*Kv>S(YYTl7xsuOxaRKhRVb5n8ZXduDE&vQEBx+4-`DXP;{|%{53EDQTZ=r6nwh}>!-QA61&G0QpGBuX&5)sLI9voGr4z%9gePr6vgf~XX>Pq6z-~7y=LF5*anl>039ga7gjceun3)4XH>W;$2ZbO)NtsRGF;$TMxlZj#Phw0X&^1kBUg@r8}G1b&sf2fqrA%1*Qa7#=fRWRZg~gd(ySxyaWaWM!xt~2qT(N+v;B~iD+X|}1fkKAnhM8#o#i;<C_j3-7xI0-S*n}%U2pj5IA}m-1LCe$Lpos<3zb{m^?pthpvtev>#BLhMxgrk)?jThXqa5lq<b&6)1f+ax}>QR6Y*f?`1@yUH?7-I|9t0OfXq{$46w<9RZrq~j4Uh22^@|Zt=tTYiLBnV6^D=LVX!eyD%co#1<2Sbz&3UwqdpMPF}Fwq5h!Ah^<qNBqh}}T5x9hxz4ULL?p@MQfM``ZqD47EHVY2*TeZ`?k;rwmyKoTnyL+qM)yjHo@K+yPQYbuAYh4qO&nSAy#0?_;OYSty3ZrBqrf$qh0f1u34NOx6Iy1R9Lf}fKxDA+sFbEO^G(jMc1QB!r(257hOpXy|&>wh$r&bh3cK%uFW!HYMZ!=+h0%Ui0?~MHJB-Hd50T^S99{F%e1DFGJ1I<*0d9pLN`_YTbove-k91Nx#n5bOropdd~){aw(bjo+%u*?03TvaX%m$znRBi$zAFr3pm+I;$ZBOSZtSvD*d$)ANnUNZiKck{XW;)O0eU`zMzblCC<d}XAIA(wP7&fR9Xe8`)k(uwGi1?y}-<%@5pd&>yjH=N$%M;fEF^1X%0g%Lv--||SKTRtl*LfGB8wJa<uZc0^wk|nw!qH9I^Tt%V|vRxq>W51@=N%cw9IJ1aPMILQS_jY!qNF@1hI$)if^13Rf-rD*`&H&3wF@{}}kajUhfs{(MmhQ44Q(VEBHslMx`XawuM```wI|Tz^!m+b-)`QUBbm*$PgVV(at@^YhwDQS^_CeQ?HsW{hPP6uc{XL{AiV1#>InyQhrlYLe(s$Gcsh%z^yoA%E1tX3OC9^_fZw$@Fxk{)~nRw4YwXrrEX<96j%WxT?h~k>B32l;&ce7!z<d-N=YGW3jP$rU2_|HlFAoL_pm&jM){Mug~YYbh^mXjf+)c%AWr1PedWcZrja!(9Xhb%OgoSXSYPqb_>B}FM?%Xo#nMyYzLMN?sLl*W0m$UGQ)#B6k^v#!4QZKzB6AhR>z&|NQj)<x7@P)|iF=n|gB=YBZ@)-A1myWnO$q*HY|)wTU*`3BiA*H&fT(N(`)=-Yh>1Iae3zi#JSC~K+DpVH@x-j%*-<Mc_Rdu=)WMOj~k7E;?azFRuqzfvi`Mp@;g@Yx5Utk6RfbUESMuU==xlo3vU(0-)zxs-LXF?y{I<CKp=M3V_i){?Tz5<!hMp?mLS@{vr$mA!Y(1JSimuiIO)OdN#!5sB#QvM5SR87=J2H*W-lgzlrqJRhW92L}Z;DPt<SGM8mhkfpno14rW^Y*=VxL%JK$XS|I1{j9?Slt}`njnp;DN<FPF!U?<MULK5}v^G<^9(TY5-Le><?neUv0D%CS=9|zHkt;TLY|A@ZHoC>ps?-JHe{NAdD^0JOVQLkxj*1p576n=XJV}&G*d1A4IOXNZI;;*1%flXzM~WVgoN#)$qWi!0?6(>f|MFZ?`glE^`2PK>U$C;E5&uD!Rz`!G@|rcycryVS7L^aDxi>+&yoA1*!h7nd)BEvwD8z>a4M_2&>IG<j(gMrDXh<jl1!QO_7np#AL6H(n2`u3ApaKS9AVH>Sn#7mZ&KYI2Q#!5FzBr?m@jbUszIAk3dp#nL>tKU%(udXhzkL&a_4pQDrB7;Ujq>Y1)NC#q&idfAc0z~s{X)QK6dX8^K#0KUdn;vyvf3!Ef2`8l8lTJePgWaeeQs?}5N4gUUM7;BWUfXgb2kZNyBM6CMH2I7!(xgFYD)MLod*x@B!NDX{<4fvfc)}wITSq@-bg3`GcYvY1kKPFBl_7BmTsT|L8V<?Y1d_o*#gDS&0M&%&h2D$wj1JP991sWM^khZi4q;XHFrYU)KkPtxEhTS0l^mC34t7^Gtuc-cz{6yj~l9}VE&JLni+mTp_u`JIv1Z$CyUUZ2%lXPolZ8Pa6Ow=xUfK<O?xaC<Wcxs*ImK~RB@#Y$c;GDdH=UcKHS)=>%;F&`{av~uTMt>t;%At%$~IOgY*l6;75=$Ji=EPtbt{vUCU#MFjj|(0OFylYke?PWqmRgrot|eCBho0ciwO>SH%~o;ll4$GpsfjM(B^w9%0^3$G`ZW%Q18V_*DNBAI$xHB6y;EwvmEhC<*k?T&Yw%n99=(AWU5mK&a|DWaIKsAcg)Yv`67apbrKB0GKob=+hTusYL9?f$p2PhMtcEj>mH;4#b{yu_?d3+4fbjbz#v~;RfN9Rbws`-PDoG4Z*8j5mXxJdO$IAAsGe*W_M9@VUNedo=2nTM)<<Q;;-wv&T{K^I<OmY-{EK+O_Q?DH&dLbGvV#HuOSdziY(NX%c)ow(KPA;ix2Bml*=-9Iudi<f76Uz*yclZtd9JuLs=JVSV-?`srhL<37rOcxR(P`go*(JYl8uU4e5%YAT9<T;dK5kLBh;+H~d_qfdDcUgpwRra;H~g4MIDv_8#eu)z@)^`j9}NimNL?6&uM?VT?6)HMVhK)zz3CaNt@T76(40t76L9ur?~ztmufS0%LaYKt@&HMns3jaeXdKM=Nt321!UnL{tnxRS<XEHm>f~fn5x-Kp$6uxWt91+LE%33RkI-LMx+FE9I*ik1q|DFWRc}u7^QgaW&}E92KX+V(Pkz6M7O#D7c^q1r>yX=lF7Qv^dnombz)7GXDMkN+{?E1r4D<ddrcvs?to&OyvPrv*}hyu%I6p78)WNT_|hqjd0wL=b%9HDj$c<&jq*;W&D?Tq+Rd3*~LAV42eR=<|;nIv)a^zO~vc2;^4TH_4-i|g3BTu{+vuz7dY|m6PHVeDD<aKRyduU{x-TtXx0S<2?J%x3PmkSQ7kWnVye0q8I|s?lm!VS4-A^Y0}on3gCv4^d)}6}<862^u>SVYhG8;#nmn$Hp3)FB3{hG4<;!95aowd4NrSDwk0!1$T8aq{9pHXMA=@{)Hv+dUIMO=dOK0tr^v$|C#{rNi25ge~9JRb!r~bGi!$|wZYJo{<?DqF477zm67cxa*4VQjJyyU8a#E84T67tl3DM+T2CvnrWGRlVze!7Sj&`@B~aE+6<P{!90t7y*p6T%2*lo;@UpD0q=`?RO`WCVxxmt~oRvn*4v63bL)7>4sOO<a8<+Ot7Ay0YuxhcHFq*yrB86sVH;ctF&>6noqS4IUmEP)vAS2Mr!VjloP{?gwLDYmTHF`e^ppFvei02JQp*5m{JcOmvR~lLQV4AaIjUdwO#H@oZFIG|;_=-#kT{&=zOpVhIy(?#ILE!ifpvPLF6h<k1?A!-mEHZ-T^gT#D+>I%Cf^X#`9>WpFGo($wrQ+U1AQw5=n*!lNPl`Yxjmp>x}FIyoQ3&bKbw3MqYA<*X2577Vb)e(BG>iypD~4e7;ldYO;aqG_-q^@X=mPH#Px+^e+IPHtc1kT)RlFH#F4zMn7~4=QyF&cl@S{~gRQ3VrUG?df9^3l3=6EX3>8=@-s@u*tTuk?(4a?;qOe|2oc2Ydxo>8VkyU{Xe60ze4rB>aWu0;Sf7d+AMm|x~xy%KeP^fg#GX7j&lv{@z3@5KmB%A7q=N1oVAvQb5eZN+iO3F-rmywqfu_uSD(twCc&)kqGy_h_*FWLZ|DjhoqBb!!i~lPL*pQ)gYUpWcVV60ww|cU#MK&7CUSvN`V=Gzzc6_SJw`~Qobc^4{G1bO7bcWCkvBtQfg&j|N+=Z~B|iG_sX~KXXplIdbkxp+x|K~wAOXSm!#_G5>QYQ7+{+E{MP2D$Coyxzy~u~;aVZa~LBj?h0Iai*iJM^*hGE!Mu;_4rgLSfqUoyyJ(QfE^T$gEN(p51PF~tDE<7!OKO=tp{tTRHNjm7eKH|lB(B@N4HHFcKt$u_KJ=*{(I8_yhv*cAK}zqV0&gfHZ~m>lqwZFJO}!G3i|93U`vf0WKrmyM@QVz^mdA*5JZ*V0qgSKYeq$lHOlu_W5P&f(qE&6di9QHI4v1HwYX!h+jYr#YVvL+45zNn-JpX*}3&Bw7+S$>$Ss6WkW!k5Fr{7lCfs^4PBu=ljX=n+;26`@)^%@M~WtDZTF(yDP}OHosPN)%1i&W_!up-`pXebOA5{A-XP$IHYI23ce_dWrf(Uo<~Hy3M-O`XbDinCnEFFvYDpN*4)s-w}}H*4vvY9`an3&^^nWsBE0KzsoY!H;JlXXyDm8TN4qjtN5;Y(FDY7)^(L&DD9YPGUt0b&zhBm)yXM2M*1PpLz53NEv{1A>w>nmr5JoCln0gAKYw0)dCq_^7pZu76L~9ou(H9pV8tCF`u*GHkv9yZ1GOblthb5yug>}wIrr9$&H%TPPomlcPSUSgC42K%44$H=1D6JTp1rZR>Bcy|f9u}NmgP&0<@PzfBKmLm+w5m$Qznp|`_w{g+=uw8y$|-&NOPIdrU>JNph9{x_{b-cVGS)~&DB)Fcv7?O~POMbq^LOf1&f95?%6mZJpHNc%$$D?)EtaRTI+XTdSIKU>ewEQuZ;t)q_4cbF8usVM)7!SQy-1g|FBj{V*bpv`>MuESMB3x0T}Te+E0z+I&@GnmLg%+uQ{nH&FhzvE;E(>K&Q_20VK|e?WF!d%U8^0T)imv0US-{gJLkc3;nrB*3r4YvUSH1TSfprTiZwV=CNnM0xtK*-q<_i$A`Gh;*LXRa5})K1-Z4TilfEz)CM>B>TCk*G{F_A#9)@?mPlI5BBQkJ992^^8e{|{5a@yO_kl>*ulzwPvFlhz}9v*1WfMmg(@KG7<oRG>Fity10pN#SAbW368RqGPYStEtEN-EuLrTx?Xd{>ZQK?4|Pd~;HN=++;U^(~#1KCf?G&N|=L8T~7S)x!BxzK63yY2nisrAG<B+W%Oov`^A%qgSVJ#(&k)NG<&h!y4m$FvWJ!l5_ZX4!ltr$-UB+*)rzb42lVtU5(3J^a8MTs06sFF&Y2>0MG)XKmZ&Z5(xzIa6lG`f;`T&A2foA(TYz6)JQ256~ZwHWhCMVBZ@d600e`<002<rD{KxDLGXU{FLisbxTe8Q#d4yJIJcVB`%-DbM=@Rl5}hVoUGp=B7Z86aq8H2$2S1a3MMWsZQcTgh*51Q(R+|OZnqtETBJ!!u+!TFx_n{4D&Wt}rrQ@zNcwrT7F`<>OMh<>6g~MoQ376-TOlLF>1%VA_wpuxhW>t5)yI7yxRUmTm9lGu<-Oq$UIeA&}ckn%Qp(s+HHAXA;yZFt>4HmE?Qeg8P4R=)y4+fShvGnBpA^-_B>&{FQ|Ime?0qL$+Nvr0U?5T_1cZ7Rbgv$z&0?6qSx>7+>BjM*q7Mkl$cj$tT0pf#x_-gJNdCzMjx0o)Y4#AOb&;ihrknvMDyyMR<54uSk!{mX8{o5aGMMjt<Q>i}{<FEtO2*1hArcqYkRM$~SZi_o%VQY~%e4G0K4pjhl*A+oXf9!;is<7K>;bR3FNxr~+5K)&MM<I$N1re%$aXw9T9!wf+X^Qtk)CkjAiqWU+b}J@J4cZuHa7~}brrMpM476UDNoA0r{RLcWU>W#e);ZF01X={ywi!}~#^jPK86_HqY%S%QE*N~mMz`FTV@$VgY-(FWZrDvFpJc`g4Zk#;Ho7&c%ATb|T}wxU*~?{K2>fhjbS&q4GwQm|-Qh|MrI+JVm8E7`4+3|F!B2we2z+1yQciB8GQbnkjKb#VL+E2F_snO*jl;|@NRUP|0KysD&pfWOs*;Mks1>=Mo+t#wh#psD0P?I0b0MuwZ-%eGfGU1CEHo184fwnbfF&d^HkZ7((v_!EC&5kOrn4wn=Gq2de{?LSV@3q=zCpb`5kNY!)DUhj;^a#CIU-Sr6cj)+{m(}6uP#r>f%6l_JE(`p0{#ORv#DL^QdIG>GLkLa&8WG?8LJAijwS;ah(49cgJ-@8AxtSw!ZW$2#kkvF$lP3YRG2iO=`$4QQwo5n^%FuneKQ2Zl&fTSn*6SQ7rHmne6?9-LVdC_s>Y40EPfzdt58Mmj7LTCdYXE`A>u4=v$MUGM7ZsP<6<#5cI6S@xDM}6k`d$nd8L37mBDqAyPDo&>gHBRySvWK&ff15!~tYg9)-}hGQtB3wZvXOwx_!Y0J=kxVtB8VZ;I!=DO*^o%du@MXz~Eb2EdfnMRl!gi)mc=wdO0Ki8@`<ficcK#l3XyEC}e`19%loAlTl7DL#uJtoi(w7Jp*CPv9m-zq{eWD1rNvJPgO1`#S0I`!|E`5I}i#@!Mj#0Zcmw8w{L)Ftl7UCT2yJ*#a?w7F4D|(w@gACWRzd;S?!A#N=LB3~&jZcRt+VD<2&C<<%5`&tvvq_mbkFcOlY0z^_V8Zp=;^2);4LDYxCTa&&5ODo{kGMARV208=Z<U;H*2s1?YM=84y()$dNVmO|~3e0u};#T)N)OOqarnexfZk4{a+npg_;ig)fbVYlmX%UC8_3o>HJbvjnPL5G8aX$vRghJ8`$ui~wfl;L7eGLt(sIkL}1%{2gc+u;}|4xip|ehw7J7%75Sy6U&HuDFg$tMX8V_PC@#aP2Dh8se%Nv}O+i6t8pf_m<43>Wq;<6$cS|inDtd3ov$=#2ffPZ2wh!Mj{r$+c=}BOZHy?V}W)6_;SBXOzA@c(y!SsLPth|!Ugyki>hP9fSFn{p~O)I0v?%#^d|7r-my;Ta)Due(`7ABmuHMmKA<Zd1zKk@Upr9}k<*tL!!2XP@=qZPw7~;1kw663qp!uWR97Rd;3sF+n6cZfLH}=!ZWBlkB*EP;cxx1i!At9GXc22@p`p121G(D)V(5RUVD24h#6+(D$m~DPr_(z*Wwo$A+GkN>Vj6FjqqiS}by1HNodWjyVEZ7X%9mFj8Zpt=O1j=9|6rD61>eVJF(4d?XTSw4=JL|@K5B?Xnmc~zi(9um4UAl9My!-V)p9mGMX^K!DS>4^P41(LFpEfo4b`?vyoY})6`J-JS1=HcO<i}RVxE5K(rv%BSJ3`-Bk7<*nK@e7+5u%EIfoorA>j?=9c0HvqlMRVw}y<pYcke)MDbo-EY1xa!Ia5$27^XXR5+J%fqX^bv)EweA`~wgc;hA~=*N6xa)$Rj`7fYB&=AvRw$QR3j4|9J{uKGoRok(qVmN4#exeS6aB`tXvfZ>B0lv>d-{%-`nw1bQ8N*SJk){^L+r|L+hFlsl`)<>`?bL}+G0x&v2-PEJ(IHW^4zO_X>Qx@!C!*`602?@L#3^olmQ2Cwi=#JnjhS6|CR_ED`P6lQT{j*xR}|r(4U`O<x`a{~;z}x-&TuXJ4$}?#YNJqRR6+aIl7T5ZV~`khASJMoCOUj47eJOI(VPyN{@pZBwms4?d{x~4?k`YRgJBpgN6D)ar*ILx=`Nc@S^N9y(#r$K_lq6?8sZcCZ{4Z<_}g2H(I4bWpUv%gLs>wrb8?QHuZAszxRVZMF#&&@k6Mpe=A;%Z86(y}EQNp(LXrg|<59yQPpHC^`;@#nKxhx&>e`8OAT0yb?ZWQ7TZ%25eV^v<tt_Pq3u%HG&}ZZsID*+Y`uMYs1j9U0o-L-C{l0&wPGabw07>UWIWvGki_1aV{YyWzOn^7Q7-0Z@v<Q$G5lD^ueE35N<&oyB5ME2$`0B$l8pO^B$xMk};+TGzM98DQd?!nzLa$o^2$~7joqyh{>a-en?vNjT?rTlIB@p!-XI_ml1Rx03`SYWx;fJUtMmWg9g!QBq+7VP?9Y6`K^MS0OuNylkx~s_P5`bRQ7SYrgHZZ0%Z0M&N!|v{e6yZj&^h&9rt0w8#kGUebb>C+JW1s27{wDX4-s7$WZF8*-t@;o*s^>=`=air|Gon*WBl#|aB%ljZ63ucfDu9gVp>gQ!bNCFzqM_S^54jd|KuJw;@_*n{)~&UngzQmFuG+i9Z4e(RE1uI;)v(fbXsUmVawLM2w7!~?5sv^8(dlfjqeYdIK)lVMV;g#rMYL%Z=XV9noR8=7z9&&?=wj9tWQK^z{7VMMGfw(<tN~XYL|CkGYHlemN!o1Sp3tI9zDb5(0(0t@ZJM38j3oM*fOT>;!~~8@D(x}D5jrsbP!;0#sNq}O$KThJNAm*_UCP(uuFaL)0U}i4%KyZl>%f}qLYwLq{))@RyR)oCT?i)-4W=p%|1vxTh``VvjdC4iT%7hFK-<gd)ZrOVfqKW5)w|g8Jc#v5@YKS5P3sG?ue&O5mnX1CbILBlhX@kd-{Ksdrd*dz&<^Q8u&>XwFHs)evP^e+)S@8|ixkkna%^Y{H)%ixengR9YK8&zoeN}rao-#bI|~g63=3H2C4f66VClP)*i*s=%J;ik5EvYqGZHW76awf291$*P%4p$0I;&kWBh2pdpHbidmBmx=1?ONuVxp&VhwV|Y097f6?dbglNU*1+@4q{Q2|}Wrqbd;WUe7ajG|5Cs_i+A&ODk3#y-OOU-0%~JYGMjfRxe2LpK6gI<*S1)@ZB2p`k`c={}^dKQ@~-tk@g>fM?Qigq#Kr+u}82QVKT-f)aa`U8G#cdaWi7g+eQLF@LvfdKo3h~@NxMj$;k4GJqVjBVJK%kC`uj==T61n#hCC>XIw=ComP#YNciQlR#4Qb|3cLL6C4qxm@~L|UpbG<>mfpaYh*vHb|Z&B2^n;vwbiaQXX@qQ!nzNcPB9?{Qx@XA-~CV7woJ~~h*xhts^oG&;QAT&lwo9K&cq3EAZV9dmzmT2<ebqG62*A-%Sw4?l<*xrJPXBmHjRq`P18=a;Ap9770zQB+xirbu%-+AFEPx2+9bodNDt!UsN_&J1L5QvS@{)(93@jyiXjB{Bu83^pF=$(oBNDw8%~tkYe@P}RqK)zQt}i+#i5xs-Eh<(Ni(}2iY(1WV{BwLGDSQzO6^!OklG7YJK8mjL)v}-CF9NXmKa>mUl54S#`)XBwh;~z`g-I<1(27Whbvvp?P+3}=8jhoR$Dt%s=b6<6^TfS!@}>v^HJqD-j6H%x&*YKX<?YP4s&>0IF_OcM59yJN}7JgYCc+9us;S(^4&^dRFB2($IIR>D0xb{+z9Q1aC!t-51j>Q!L(bPo(PiI=uUsfe=;_ZG93+$>)8hl5^Ix;+p8kwrXA3UZE<9`e~v(6LRLVSc8g)FQ@g=*jPNla#N!c2IM^P?gzP%|$Z@poy|sSUC4IC3%g4NX|Cm_}c`;CC6RoZ9y$5w_AM3n#;D|l-W^Fu-_e*gS-|Ak!-8KG1^}gz_{{+9#miheA!{(bPN)<fy5a7FAI0q7g`#vIIX0;eyw!jA<g#9ofHyXw$%YgiQHCG9ubnpjEly}bJTy6sv5G}q%rk~dHueF-(OliB3(Om$9!^f}>rl!aw6zS5U9ah0&^)Pkhl|<O6@y%Zi{n*Hy4d<oye&Sj?)R~;{FGnX$YJl|3(=8ON3{72IlDvmJd}b20e{GzIK9vx>tGT3IwAm2WBeWWjK<pq76bF;t`1-t&fCLcle{0{>BLFkvve9V^B$hn^C|z}<Reh=pk-0Sk0ZHxfNx(_B;Jy;=Y#>EQRxagn052#7VnUT!OZd*IM8%`T!55@tC*D+&od1(rF3_;054xUSuAvAVlManR&T3}OJ>y)fN1BQ^pUj{lW9w?L#6?AqHqKx%udBVbiP9{^|NjkN>asL|l&jpwH}LpX>&z=6<|c*EK|U1OAl7n<uwTIA-0*13nhw5<APw~?)CG!+D!Z4sOh!d(46|zO${-3xF(&-kWmMg~HFYB$bXLByDF^LA<^#hJs+sn#)05ynd!+>Oemz*QcHjWiuO_)De8_{0_ya5nL6+E&?{HEVZp32{5;NPz3lTp@Z;&y@LeG17_v!236|m2PTfE1u%+;Je=VHLm*U0dA-sT=ig`p{X?nnKzF@Y1$D$PJx`ePAZC0M~+#!&kBgq@9hxddw03D>pC1VN38jvsxU%1S&}dRW;XXcUFASUmuUv;tx)&pE~#*HlERULlwDr-DACTh{W<1mEPoW?SMdX@e`qW7~t$W8PtP?f&wL4%;!=L19fR8}ru;W%=AhBJz-kO(umc($$*0p2V9nXyapGrA~G7eK-~$GIdbhC_)fDU#?M*jZCO(`EuYirL;-Tx#7z`-pq(C*@D&}Ar~0qwp-|8{t<-ihCk*BDxzp=fg(p66!=SsAr{?f@&%25n|o~V$Wbt~1`J)C5_Jv<kaZC)(wDaUONUxANWO7#@03tB<_|3#6uoR?t^uWg;Xx!eP?~>5$&d><(J1^|Lz|R5BaaA!U|e0Av)jQKY5^1uVlPlcJR<J=ecp-6D680`@2CPNiY}t@lCfS4VJCgyT<Me%HXavJp}V^yR?l^=MS7$%vQbZPZV`Y_LXJsQYS{A{XlzPf3efDG;E+$Rh2m=F;+Vv}&df&y2pTcf&z7nll^*E1`rm|Ap0sd0HaMuLI`gxBMRI)UvYo}|E2wL{K_I;0u4^k81sME#B`}O_hbgb^&ha?LjR^M9eI;seZ~BK(XzBMKVxIiw_lKNioY3p(fh}!@^1?E$Nav+CQJ@Ldr-+qx=yLnF=k}o^Eu_UHQ`dr>%(4|JY|<9Yqj3qYNV=DV*Iy4ua(*peb}?Fu_I#vUr1{Nw{UjdpU%@mu_zvG~xSK^ZV5hf#6T4jSL|XbNGW;ozow<}aDg4T1+0y4*ZVK86{JQU2<!}Vf^CjxjT^2Nuc)?>igB&gNkwFRiM_uD3-I@}K3u>4Se%R;hOeS}Z_S71zd&ZBt0iV&eDpEKhUyPDPXU>1;Wk)HrOtdPaVbXAtZT8@oqv`Q}V>vn+yAs0Ae+|Bdx0ZA%sig9pX3fcC*|x!`VI09T3yvU7eQhYv7;%^m$D4MHd=bM+_O1SHp(=Hwdrbqe2w`=*4!!TvWxcEY7@Fc|wPa@DVfusx$;koqsA(mH{K&E)fg9{!CTeK{!8Ow;hOTK0y{ArfD=y7Lj4FCc!CrOMn}+J`Y#T$Otl*SD@1@56ScFH*AFc^V1vzby9=%s6@X{eCD7_-xA7+5Iy*pRcKy-8sa^SRx2+cdYGzYs$TTFDel4GMH!-Ga;1YYSmd6Ga|IcAjvB@h~7%)w^b@1EJL&Z-Hf80bU}O+o=!dZS=0*^!J6eK~Zn&>3b5ktFWJKj$u12p}c#PwtImE^H;Z_>y+||4qS#J6@m*j!<b^#$_T6_o$2qbeSIM$C^UGC6yk@jkcNujQ)3cHD%F>wT4LUq)F=US)#TzWf2x7%B=*0^;-&46uV}`@fYmIU_yUsB)tE}?^FD_8?!1*`jRp?U+`aFymh?rfC*}B!MpjGHx~$yb{#iB*%x{Mfnpq?yj77Ir%Ta9pc5VG0_!)hfGX&-TiS0AMH}=D-N~kvI})F@oZ*ZZ7$t8>%&*ntP_8Ug9*lzqJ}h$zGIZJ!B>b5p_F|9CWJ=j2%uh1L+msli!NO=)XbY$ULagZBX)s3Qcb185O(CKFNfjFzX&N(R?utxu6<WMjokTG&lD#Zc{`s%}%)z6asD8G0?zhdzYD&8dPf<<eOn{NO1{Fh3T2oL?i{(-ZW$5Lkw?i*;VtPRuYN2v3&J#$fhs6RLo%8oCxLYOuM-posH$$kEE<@&?&`Tmltt}2)4NBmIlX;CSb8<QNt_6#8=kFt}Qge_WKGvE>xeCZrZL91-GONa)vUId1k%uX!K9SSSSh!quX$y72=;f5s|CNtn+VBmzEOedWRx~Awu|SIkQP^oIQ5z5$`idyYXy5-knH0DnMkHTZLYkDeqV2KeLPYb~9=8-C%{4~8^U6hPi&a-suXG%)ARQ7Z1s9phOc*TC{aC05R|35-lIA>Rb~+R#de9>Ip_aA@%CHE#4p%Ov!mPi04lK{O(J;#fT6bvdFh;m%W?_{b1(xvjkbbVsDfWzBxBC`mB!s<~6(j;*23?B+(Y+1`?7HhYXEuG(iJVxJC^WD-$RO2EG)j2JI(vR#)%ee*jmR04Xu%zX32ZS!74t6PcZK|gAm>(dhz--xSPr=VL!h6f$t@R_NqbAMW2lm4kgjGC`}My?iayx|O%gzBf^F45MjIOSj}~V8in#yQQl)=xAD#H8pp08&`f#2Kb?{!$Gu%f;i&&1ne;Dj<wr=_i>Q<ktbCG0|ocZxHyXXVrNtHS<{;sS}KymM)e4!vouF-*a8#eeATlLt;07U<1v`61dYVyIHL5#Y!pCG<PxDtP;7TRjHGFG^H7XFW<erf@qQpd*2QhB!X_#QWjDyQCwgy0)mUx@@0yO6kN?3r%$j%{41)S0Jr!APO3<#c{4E}D9v+2Cj)CZxE!7NpWUf)B3Bl3Aj}j)xsJA5<xu?u=wO*hpGbio_n9Y^DksAW+#eUq(M)kX|sY1#u!uo1ob(6dx5vM1p=C&}{KH<Okk(p|zt`D_e$~E*iO0Odt+)Lwz7ZqXH@ZKY9x^YG+w23zI=orV}$D2h%U~(8#;&3;W>F=T!BfX;_#>sQ8|c1UkG6m>2w#bmTKBLESNdSgO@k9*csd-SPkI^oeegQ@iXX9kID=)+0~NIM4>?Yz#%knyUQ*)*(Gq6*2`&vQ@$8f+8X&_yyo$Ur=lH>JTEddL1(&I$~XWjf3iHU)&+Nv5U!sDB2bx+kVf{`mhaSYKmGKfvshT1D_T|YPE}VO9h`d;1r(`ai^Iyn>beVICcxReBK8)xm_anwuK*yWg`@_u`hU6y`8&|3h<$cS2~DuOwa{ZykF<oJ;#(9vYrVaJcI}QTuAT{2e?%*nyvoK>;i|W2%r4X!6DPk&H1P6$1uH=^ppJldU4F2UnrJED=`r5Vztcj?9!`+^o{h^x%JPpV(-1{YchaRVg<b7D_=-NgxBnWQGL=;B8XmzYv`(!K?o2kr_Bm0T`_%cE7xwFvZuF^zww&^tI1^8Q0vXlC*jE>?i@)sYreZrn)o1H&Ryn-*E9jV`7rsBFiD79e9fpcV~CHsy&NKUltx7^WXtYU=!ZHdG&>KwrID7WDJ!nv5t`gn(ER10<}B;gO}fKEsi*^iXsNZ-Q!Nxpco7hNGEhF6w~Tp?>XO}U{?Lv{MuDa6ylB<uum=Nlf1wX0aTVq?A8oEU3`U%>Jq(vl2M#cJQ!4LM^Z(5$inBv^dzTy{+X4sWsQvNH&1D!q1BfN4OR##mQ91hDDC(&a|Adp%rxdH_ZRw-eJ>y4AdZD>4LM>WdrO%qFB^KpUWkE+xH<dd(_(RA0V9QGm3v?sVTniXjeP)5SQ<WaCcBPU64&zWmOK?#?RFoK`z^;W;TQ#tYHCV)Lt(+fpmE|45)ld<r&rPDHca0vE%{+Kz6O+R7T)M-TAK15U1fPov*Zk^3-^6BL4Yv{{tg)sovVoPu^@pMI$FbVZsC)*61@qih@l#rLYKa{hx5#@ODGXSE!J~NThU=U>{NricMLHj2$sjy367P%9{+B#_RdLjcbqg}D{2mlw;xx?C!2nALe!j6fGgkWORdQre7HR31NE4jE#i4j#k-+lwmwQ0vJ9rl0?J>nPRzvc(yX(tW`fT6RQC@fsZd<OzW>N2tvT@)5$vi{fly|mK&_1;clW}QDv@G_Bu0G6Wqjzc1TksJ7nfxHgpai=)(Y+p|GuaJE$}I<EquVy1Pw($h)SiXp+C``&IA$GmF@rHjR(Sfp+VKuNcgYklPSKtIg<!u*^jr{TR`}Tt=YSc(AO~Oc^LIqcsGX&g0rxs1H(*Z7q=&nV-g{$6qv}%0dh=b}n0302`slpXeMe1=Fw87x3b3wH0xVulSo4nxlIOiYQ9W`-NXL+oXX<@U<S<2SAEBk*8D+LiW)k;8wzJo@PsRV&nZd_Qu_81T_7kB&|BcYTo-kLR(L2NrBOx0t(vs*7EGba(+oZ3`ON_j`jQ*^^5Qj`r$mvdK=3B_+jdRRz3Q%!tU1tD~^TmplYGKrJi`PkLT59V6fQvMTvg)j}!ep8E#OfQf3;r0QaZ=oeC|`2jrVLOeVDL6G@J6_(l}cw0%0bhU>&rMobX1YSVTm6<pqLF3{US#B=Bg$>r8L}C0zgOaMdenlUBS&^Vh}s>eIkk?u=KV}<NPbOL&|zq*KDUdtv|8EK=*-#jF$Z+Ey5gE^8bKQh5H59fBfP&ys4fk5cT!z1ICkkOtIB5dATzv&XM|qsJd-+`_F|+V$U%L?k1vmgt~#<&9xnYgdYrHr|3|Q@6H^fX;e7^M)vN-Kb#3Xu_J|VS{b+#I5}-qV0*+*YxKWm-kTU(VBHbrNc7Yh+y}7Cy<Vo^%kjMKg`w9lD&8B{4BSOOr?~fzRANX=Tm3o0dlS%7RJ(ZHflpM{*+k(PaZgeB8b8<PPxOV~t<9%P*O!=M*kNau88XZ>DOO=N9aNT>XP^4ufiwNL(}(O`isPP+kN8&Sqe3BNKB?DGqEI-naBER0z81ILe`E<~gA`&W7t|TliPvj9Spf*CdLuOjEam})w_V{8l4aMB)kL5UFRDP9A?qD{ZSiSkZ_u?hUZ#%58|axj<n}2fLc$k=>xgL0QH^denw}o>>i$lv%)LjGcCr;rkU8+w{27`5;Tg5?0;AHd1+tF>WiCBu;$(&qsu^E1$kZW7!gNaiK^T~GD3G*(LOln^uL^YNy~AUUtPb)*wJ?qYN>=M;BxQvoRTRZWC;e**Iik+k-JoDV)e{nXwY`w2B8}0zY@$c3%bel>F*N7dTgpCR-ybiGWqM2YQ*^>i87AtbGgc<%OaSm8k}%2B=IXX~=^Mdailas<hgRndhS3RE;dW+~uFTgzgtRi(mx@7r>OAt%y(jc~A~R<@y1lHbr$$?Du`Axs1+3C4aO5#c#nRTKyYJgoCUYeEG73FIgXRHItM$X#sv|hP28Y7IvmH2+H2Up^uM@^q(oD!whV#}#W<e8taiYlE#h8sE4~Z@K2~VySqLp(R8)1P748Ap)^QA*E;Q6zASi*w`LJGY)d$|lP-aUW%mGN*yKe)2%iNtuzlANh*&riR?rMb)SZ@%^%eC)D(si`4jeg#C%uOD(YtAxG1Q+$5VHZgaAQzi?(U(_B;x2FxS+DYt%9eaGIWM%$Wi}r4rXw5AFcinJ}N2|q!1I!p7<8YAA6SUUXgwAAwO+1l{e}*Ullf$Z+6Ri@btIMUCv61}PUCqg`<KgLVgOFGU+0m*hT*K<p@KsI3Hap=O!tjw@Af4T2pxWhwDQ%wJ2Z!P)3zj#3dbqoXY2$^5wz^`R3eaF(fh<G~mqp5fw6`>IN>t!cq6vMz3%d1^=<vOW=B73LkV}kQsp>E?-bb`Hk&%;uhpdG?qDmGce~268VeB0+Qx1X?43+zY!0<g;M`S41KkDlC`wfyd!PzrW$_-9!?oNmQ@pcN;h;mO3rc*A7tYyT#{IwN|Ka6Dx@^%tkLO<`PkqsGOGK*sNk4loUm7q7;3>#u3I3w%rJ9hCc%3pXIe=P`S0z{ltP_Xgld;I5s@WOFuCw2F<6${g_CRQ|MElDW!GYPqxlmMn5AxT+dC-|8w+S$wTOH95xrmQRhma|Xc?u{K3+3~!;0gEW&mxyCImrt`TlgIk<e@Yk}n1Kc%uJA4m^<Mb_DiEL%`0%zj*FCN~1?zkD+1#sVyhNQ6L-<z}3T%JO#;oi+gNxsrY*s3)*ql=xJ%@m}vqZ-P&R1~z2WHJ-S=k>tQ_kgsZ)-O-bTaVv99iJkZbq0bY=-GB;l{zN!7_Rz$@-P52Qqa-N(m$AsDAX~`5K8gX<i8J(SuwZL++?=SnaS)-2_LiyrAdP*!L6RnM~8cM{O6{T)u$jA$T|NdJBmPk7}E+v1XixUd3Q(E{F|J14a4x*XDT{)BY03n+n(Dv!2b3cR?B0)m&&LD9-(+4E&~ff&L0C(8x^*I|WA35Oax<*b9dF)=y|DFxIoJ{iYcO@k3ca*rXQS778OV0^tZ1SnZm373Ma!?SM-BJ&~dU-?SghvK87j8!d=QU=9vp_2LE+7^J~3iiL{ZwGmk0K*+Vjo4E>osGxGvF;6-{QOn#D6~=oxeP|Vp;C4lu$&n8yl))-ttGE2qG@ZR0cv)RW#2Nb3V{a>p;8^5OkaM<&hX|*5#L94zaujrT2vcN=A<1H`ceHXFvsZTy@jFfF)SROX{>LmB`DJ<&(1a~}X>7)PSRU|9TMNtvz(33YVH2Wye=AEaZ!51t-U~lb)+wUDlD$}2C|g(tZtU-{KbuA@1ET6fhi2~l4yN~60AX7<7FeW_!!W&V6Lwy&olBCG4=(A*p7%+LEl97}HMnW>9FsJ%rtztj3FaiLjOTk}ZyrAy8vw(arvV}achSMBwaHCjEZkJwST+eKP@1st2quDJRt^?0lGC?mi*#E5E20BdfWY-t6Od&wTCQzzq{fVAQUI5lH+Wr4K_kh{?tU@tc7}b;nfB}GHJH!3ssi16rXt5lD<hiZdy=+6RpK;O6uTEE`LhkGuE1<$d`<t&wNmYRi;hLsmO54KpNw)Q<`I&8P-n0o-K<7(z{j{<L3tfiy!4O!BbUS3bZ>u!^!8&!Z)wdzY~FDJGL)V@zf8~znbMyAX*5srGQ;aE9WN$Gk4ZQNft9;5UXiQ@8%5t1Ggb^Oi<6g*TWKy{tp%8Tv{leRau+Dws&Q=`7sB~!iqXKZQS0BpQxASw`#4EoX|%zf0SE}KuYnANQoo6hkdP@yfhEU{I{5NhzA0qPgoemmooGU{Gt%iKsBTTsWFKw)BmzCcdZN(Ul1&rc8ojxlcPZ}Ihw{&$<&$2CXGan1J^^a>6C#BeEp{uEU>!g&w>%db>5&6yP@wy)UfOpah0`^{K8o%qBN*G^<ZT2#D}qFPlhJ_zK!gORyb<8j!i^K?OUB3yQz>VEenaBet5;^IM$~yLSN3^3vK_Kpq;y`ZO^}R2loYkq;76p~P*t?~D#R8vW>+`)jTN5E{$G7i80ah)WxUeV0DV3?05u|v%{nol#WcBgsYwc0llUnr<3uAMzw9(1RzWY;mkHZFPSOE1D0u_vK%PEWUC|1pgdlm1e|v>24*UdPt3Ra7pzEuI2wX*oU8bmWg%$%IU7)P;L3`bwoL!W?v4ejOj=3@w{zK7K+?_Fd)(d&jY2x_u12eHwQK%}7b1y>#`pmA_Y{dfG!v|g{aqYy}WwvYK?!e7#=p;QnF@(A>#1;TZ)&x&9WM!w$&tjMgEKJPFaOyuT>&7iVd+1d6ScOfiu39C(`|jjO0W=ovq$c3|QNkEC5P98y=9KO)dXsmUnoF~FTH5^CQ~khA)+fZQxaej<yO`OcA3WCQ#5F#Sa?o=~J+gx2N;OO<lGttU02ZX;R5z76$zz|jP=T$lxv<F3hnC3;{%dqL9*b=p7_-8Twr&sn`cD^NT_Olb)Q-fLRuj?PwrX*sIb`%UsYuU4s{L$tX}Okvx6;}Uh8JY)1qz@NoxFYIL9$jKK|?8vO$J>)uUU@aSRew?VN}M?T=ac_Ce4Jj10NuiJ}ZXZ44B7@%x*VZ22VC-`>a&P&k+pqvd+u&^e6UZOJAK~Cun#~=avx}?WH{G%q{=G1>0#aU29CF>x(vX@6$*Id`cUOSkWO?x&AR9uC$GpJM{_N9~jFp2ph#~B9vjtk2_bvZ(I`J0{7;~%@Wn3(UGY8l{P7I^9U6aS`AFtt!-j7^;O1+u9yObuDYowz#}^0VuQ_Q9#f+~EfsE>D2(ygfa5>{b_;i?;VPvC^d0gc9rSrd6m)$3yAl)%s2LzjeBK{NC;(9fSBTOP&E?}z%0$r(J9nAM=7LqZ8k(-CLQJ|TG*0n#r5<pk6(NH~+sh2yzQJJf(zpFt0xRmD?}7~Kg~(D@_661$|I(0(IAkx?Q~M2+B>F>sFsLke#$G0L5sk809m|PwtRf+}11Nfse-uU<5C^Pv@w#`-orOo@aJ}C3uDxThWHNu#iux>x%YDQok3s-ogI{h!XN<srzse!lrDPKe<Ld@z-BvUKiiGF%QiBTVN9)0(04N`s_GjmM>w<`Ft{!)wQ>IUvcmeIgd`C~zMUfj&mSYD%H@*Ow3Mge28=zLH&GPx38=hfInoWRzLBo|q04|~`{Ql%Cy1|M!-;{5Soe^=h9#KqYKPz0@L}}6IcDwVskDA3HMnVUYQ$+|!Wk|;V$R~CMF?VYUIPpL3t%E<K0C|AgPZVgVCyfz-hF1I9o$O=0QA4f_C110(W0C{0AqrVz7Ql#xZsQpNR9i-|&{e>l!$2HB62V~4s?>rf9%=_o-d6_oO~K{!lZWW<F*@iFCqe%Vz-Xt157be_!%ZzqK!bgVyq8~=gnso>sClT6&|-ZFE7WhC_tA~-I59IgRLTi;`PvvVr3iXLoYd|frcbn^V5|Y|9;Dz+X+*eb@-{&o<Bw;j8*fS(5wicA=@@QsJTWIwC-3H073Pq%Ia82dEHc9dO}Wuvp+kA7!M4|@&ap{611YI{6Xp5+wIPBF;weU68YGC58d14ZElzxrW000CsIVtP#U}`r7hf{U^pgPsH<UnzaE25S9G{v{g%@2wDOki}4#y-ajyR?dI~VaUQ`;ZTbv4ST3NNmH$OC%^AyPW_S0o}Z<@A)4jQB@*3hk;1bu&MYNW_~<YQPwld1G_$AB|C6k!Yb?JoUE)fQL<LXwOWJq8>a<kH!RCxl@^$nTkf0mpEC5G#ijz7`ITqbOKc%7<7|Xp5rA<X^D70S=>uvvO7h*HJ(Au+aAjS^wKcajY9>9_k+y^HGpt*A>cDXZs2A#kZkaaSP`IQ;J&S2u6o0k7S4er%I`|9LZ!5WlS_9XfF5EA1Io;?*O+4^XBI7J;QSej1C0%rvO{Vi=dYlVWN}jeo1f@oRyH1k2BST!3F1*ja@D2WnN{T|T!Pf9_LZWE6gshprrBJo1#DeQH-0)tq`1DgFwF0Mas2HaJG_g#bIq4o^@f1tzX<I9zmJJIFArH9G{JeTNc<!xrN}v~hb>`zNvq)@kM~pf3bs;#*;!1D)2@jolxJV=g58$1Sh!PX$Rc4e@}6;s4@6X@xdHN3=v;DFfBvEL#iiPUX61u7O314iiS(>JdKW+=SQBRmoM)ClH~}W8J508E)ov`PsRm^;D6L;tHB2;U-L^N<D3HeclxPN&7TQ)AfdHqKI_^Z<m(m%d5Frf?ZEFeI2xcLGLowV2^ei$HAX$SUSwfHCX0}9D)&IWc*PT{m!4d``r-8U{t~-hQE6l+{!H|h6kn*byQ6$q|!w{7f%>)iVRljJh%&COcmOyhd9_%^-wnokhfh!Be8506`8_ofRzy+8U#W883P=+6}pB`e)rp-r@Eh-afBU?Kh_^0L}wEW10y4MoMaybPPk))LmA7D<W+8e%yLgUx)DjKDtJgq1r;qsN$oN1AEN@a$Q4f`L5Egy~?M1He>|G#f>zi~k4=Cw<q9WbX71!}Vo;ATCR9b}k~frwHm?ZOuC2iw3Br~@D6q@eNqF<ju!FZ)#uJZ{QsU&J`eb01lC6qx7(4J)|DG~vWAYbCc5$-|X4RJ2QtiThq<3iuF;D)n!jYVLu3^WvTy{Je~U+9wg%Y(7rX9S7-7$<x&ewyR9Bw<|<ihNHgy*Y<-e;$tSYn=!@7XSZ`@Z<Z!d<H(yBhtOdqN@8N2_9Gqsu=|DN)%9YY1)>$*m^oEpSA$aYSS@&mA*PXu*=FJBL-+_S09a?($->NZqiA%a>QIUV=OivQM_agx0NM6HXCe&$-os|pIg(P8BePaqQoYoZNee@u)!ih?_=K@RiK|MCS~>ohIIo}708<kUb*wAZ_1*}>xM@RfeyYL;m(vO}K8TP|b^ythD#UL$D(ys`&k5&zPR}o{Ntu20u@pX#=R~u^e^Z<TZp6C$Eez^8km5VObv!nbJi|<;C_Ok_Nq1x!Hy487R{Uyh8JA+(ZF$=I=2#CpB~>YO4xA|+jaQtW6VEmQ*T8(CH^>wKjge&~yeqgSWRm*ndV5f+1Yo@vHdHO0P``CtSGBefb@=do(M6h$Ju@Wkfg)*cOwNEP$2?(_(kysdBzZ&(^tFo|a01x<{4g2|4Dzrv=sw&0TZAx>fy*jkWRdP{RNxp&!fD8GtFuvaIA_!bG)L2lL#f#699gS5f=dKu&$i$GjpB2}8h|!O6>oYr%0cy(@wV83ii5Vt!jLE1uMR-4>_6@~BdjM^o_C#aP<vijxLXiIJ|=C_511DCBpSQH9GKUB_t?M1sF2C{v?~OzBd<>c@oSy?Q;|_+%R-mfXIBl+JI%EB<*`<|1LoOWGZ-I#+YRwy_IXOB!@xc<67^#kMLm1ATbADrM$f7Z!YK)2W37Hj6y;4B4bAL)WBB++?_m+~`==hobA~kX=IhWcz~JySc0R^I)LKJmq3XdvpQ?pqKC0T>v;C3GW|a}6{tx4P`QLdJ9~gcUzKxr@6;!2t;eXAeS2>r-b8cwHWA@hwzvoIaF&bY#Swdru^Tj+ax|ivMg)3qRiFk3M9A9*X`)Rc<_K#a-mDbN(Vo;&>PkMi@iRSlBL)Uoh>s(=W>g_!yjvEMYWDd#imZEiMkBTSQ$y`%-24tx29tr@5Fq2oQAQ#thjCCho@B(~{(E9awKb9mg0^59+2y8XjYw!RJdDoYMbR>qN3F*R$@^HB_5HsqO(<}=PA8U)XugY~DhnF&yL(s+3@{>HHFwUv^dw7l=>_)~X&<H9kU{HIPe-u8p7alA$^B$0+EG~04OD{hyTt@$}9~i<5L3_=fWpr?KBY7D+R$0__siON<{ySS%Dor-R=rl*E6@<{<?p5z<#n-Wz>RmHIG&>}^>0u&l1-C?QmR@fvBJ-T1tn{3V0y4Gu-HB|pz_hz~==qM$@q8iq`p({nV%u_-ivIjS`Ec~&@H#)lBra4foDd62P{#@J3uvXAVuvNGnqQd67A=bLD8uQZ>aux?)il}in-F%iX&4s?412)(%{I5BoTK!O1wY02rgGKNA2{g*^X{}io+gU3j}5L*jYb^9aegf}a1I7bHjDabj3dbSdj;L71K2>aqTvl(tY0#Xz?gZd6V!PpkqmM#&G<>2b+8W=UXaq2XR(ObE;*&Q=Py{?xGtWF{jFCtJh(N$+&NwZs=LLcF1(oD04QoBXdxrxUgIO1NfJY!E81bME`0MJk>5xA*IN-mJyo``RUZuQ*;`a4Ex_p(jDJ{J^<o?4(@6r9q!Hw4W(<sFF66aA@aravjIR5Nz)*THGA_%oW{(88S#J>^j0RG?3OMfa@t^^m4*kmj65!dy21`BK{*QA<)<Z*+Qzrgu0Iv(znr5>lIGwPc6$&mu#<$=srO~Rj&K-5AX&V_Nn*O#DIuiTLL;6p-mKethaP00q<h=3@WF(mD&dEY@sKsv4*JwUn;e>`+q!NGMRII<Aenb6nn2PwWK>{hZpm|+dDB;RHoCMM&iZyWu266*pk;}~yQn+W9bt+i94ChV`F|$i)_;?f>^gMK;1Oy_0pN?dAVY&8--*Fe~pyPF3{RlA@{R!p)Pds)&icgxRnP|40RN&9y+W3FGC@@%!&G>g;3Uzg=g*77W&9SxVVZL1t?k|$7VxuZ45a&v?u<k3+NZ+HXdMlua_=L2vi^+~y@|?|ZNy~!$H`aBEGf55bI}>^s?_QT`S(19H%zP4wy~WFfP)vs?MXg$szXeoHy@|Io$=4!{D|1t*EW_dSs5+V-&G24gvvbV_D39y{gPHiC?68o!7r{gqMWTxz<^D<*S#yVwxhk$PZgvyr8Sbazz%bzX+yTh@Fx{aiFG{0RW^N&FEMFAwJ0v)hhtcHIiwxRt@35k862S2SJG(k!3=pS;v<I%EGrod1+uPiO4?E7n(12?qQq&b|ffl~km8U5Eu*(7Mfk;GZzcxQ_uUEmr6Z^omO>^oE^<(e<+Gk9kF0n9!m(mtoLF=nTaIT1i!7bLETV%4OX9kgwOkF?R)q515{HcUY$EzY%N-m_`uu@t=DZDesL+sOQcUNd{c+bq5Szf}0iCUc~{bKshH4O~w{HmmWb3dfOk%E<2<H}VEG<%aNfM#nRI;lwhKdOX`aUiU{fc$W$ue({K76F61CH*?uwTS<$ZBZ=}Y}t$W!z~`9^PB$ZsNNv=wKIisF@fvp5`)BjWfOc!@0dA%bc_=@pIP7~sZ{un>k<h#GlOq!@^oRVQtK-K>>>^zA5Jj1p<t)@1&ax<_%W1s-waiLZsGPCo#n&EQ_~0FUc6qTWX((`L*qSv4;h>>wm1p+iNI%+SY)NaGH3<*aswvDh9Zlu56`gywuPHRsp$|%cfjr(?&v%86q<d<JP>>bgKe!L<5rr<0Gwr_{Q=-8;H}$2Oo{ZmP(bNyl5SimcbpS$dzaup+&4eb$aor8!rebUH{u4#H+4UC%+fCrx`u7l!UhgFIe9^ndh9WwWA0AAFblz&;?>}~0-c{7k*QRCO`eMlRZ+e^4&bp|T|8%q^i`UBIX{1kj#=&-1@*mzT^HmDr8e`u@Zm>KL*9Y;#K0F{Py86n+F6^+n|>B!6Ji%b&6^Xc_Xvc)5Xd<@Sh{2%#K!qf3gkR847ivo4zigj%K&F`&DqTl2b<GhOo6#B&LUgjq#cZXOh8Z2>Cb(-W!#J}!$7<Q4hz#Z_S?Th7g?8A;*JVbK9qST?5IH5+28pZ#5K{5(ONjAYPC)0nmS5(8%P@LwkUMYFjXAN6}c;}%l~SVcg3{Ib-amD-rX35<?nWPETV^PmE|9Rv`NTvAmx3Qi<5hB3)odQ6bUfN3m%d^JD|d<0iC=r5Yd0iKBv|P{GhpIj)M!edo;<(87iTBN8-;V)QKbb+vbG`t*JO{6;X`OfL-!^LRBf@F1=apcp@WK-ZSU;q=NQ!$8T#lIAR~nw}M7PtS?HxduqgEIa2caW67(5QW`T=*mr-69s$5UNU(?wP&Ma?Y|SA`751Ij=-$)}$K^0|g^F|NtXNELFdH%zR(PzEY$PfhP5Zc-T@^ufaxVZ9oAME3Js?8V-WExhjQslEfkGbx5zkR|zF;d`IkQ(#6y^w#0&@=PDnj8e$*;JE1iqm)C!<>JovI4-e~}7w$q3!Cw-vFe);^(c4u#I!zknP$$UrwKable0h1)Z02Vt>d5ca(*%{^nafMx=Tz^IMVTh1rVpbi5<dqZ_qG*7i4IE|o-tJlK)uQ2sQE8t)^{&RFy%sk}0l+LzYxV&M)t`*ga;%0~>6Z&U^43&=(nk{dppT$;5xhb~SpYsYNG@rh{M}T<E|18i;2)}a23&uPyChQ(AJ5Q2Kavz`q;1QB%(4W15N#*MMy|e*jh@L0d|F08OdKgVmLUSQtd*L%>EYK4DD7)mq@A);L34j!3l<`RPR#<Qg78CI+e!3uowH?QpS4mI*f;1-yjuSZ<264n?kFECYg~xz~SuRVhY6bWSgLWinsLN+#ZsW{e+wG`Tl@|Nv@wb_k=!2T?bhF&Iv;szZd*x9IiNb!Ab??%4r0JK7fy{gqD;)IKTflA6X66;|2r|U-<Kmnv<Zu><!ATvLj+Y`h7}`<>An@Ous9WsqRVM2!Gb{p3rft`Iq^QiPVCBq1U=Hj=%GzVu2zgCe641y8(%Ul=enp_MTs)<MULwnm&fvmC;i!wfR}V|wEHLiqFs#z80s~O;Ru1YxtVbAN1=AoF_=?MTqDq4Xd0Nrb7jN1@_H@hq&4&1>8O*<SZRYd=2DKv7lpAR%o5ReiS&OGEoSCp@JhoGp^VUgE;-7B_GI-(>Co};*e50%>7dXI8F10X3mt<MSG5ONxFq5{p4Tp~i3^1p3BjskhXQ=m@Im1a<mJyh*-7KAnJgp6@m~y8a_3hqZnu8|FsH6inZbx2dcnq~kZrp?(+VHldo*CwTQD_veG;L_$*X{U59}<$CAYA0Rqq9#brXh&O(?Upa^S&dUpJOSA-A^#I>?#;ES;$|eEhmfe)Wpm~&KSC4jAo&W?5EIeuYHf92~d`@qOfH?Ct#VulRgoKl<kuu^LX-XbMhbeRQey-_I>NYf{MumjQ~YWuX0L1amf8qmP8GxxV4luj{O=a1p{9`aW@HDgCG<DmO*~a<Xl&{ceU(7<pB*|wq8SlXmbP!JCp)gs`ML6gV=DPcghbI+sv5?WwvBRDY?IZ?PL!;W|!%$wH3)4>P<F<!?e8GYl$C-%0KpIrga;f2M92RhNTYL$OIgSEJ-ad#CRp8<rMmWYfFLwi<w?R{()WBwBJk~LQJJm3^^B{ZKYKO|4_p?FjY#GM21#rw<xC*9Y#PB7oY%Cx<;X;oWCo<cC5KIlY}WW-pnHWu;5yT{b&Kw(MndWsS~Nhq!4FrhdO?M(bi+KGloJShK&(D0kcqdgLeGPh7Bti8<UM;w+eayqaB*{%FV|(k|W$nxSpJLyB6P{p{lHhe`+--=4l;p=t+Rt1`<BTnwiD*V*pOuNj-!Ipg7hjx>KUNzEb&8PZ?d4Kv)y#d}vpy!$kR~4n~bsUFff3Dos-8|3a?b7gef8MPW^P0?%uLrS2NQuI4|_5nV>ci^{piA%7BI_A+S#wj$IG;?W|EVF<%3i6U$R<^EdPlOO6c6~Bd0S>V~gPLo<BQ;}Su@X$5s90*cHoCBgmaPeLoxEk9eu0V79BbuKY()-kyJEGgsF<ehgP0Hp>RY4Ic31ofgk~sWl8eav)AStBaOLw%lA(aB)oG4PDv1T#J)!_-lqj+kun8cfzsRT~z32t8?f!d@WYXoY_QiA&OnZ+g#Nyq6NP*He$RbB(A>)S-xS+>8^Vx7}Hacw)(x{uGET+ne54bGTm+;(pALU7|jzUwo}fR|;NhMOv$%)H9za%#4t9bs5rvDE79<dCqatBr}xXusy073i{kvVQ7V1W(K$=JvS7h4|X$I`t%nOa0ZG34nj2p(UpALeQ)(z)W=u_a5?_1n;UN9aW`7l3uRLDZ^L<uQy?_dJt23O@Q%6#(&*rr7%evVTPjVB^d*FS-}MfXe8B!ggi|tz_6d8g?Kwgih*ahk;E%>ZCVLKFPEqZzMi)0k0y|#*>1Hw=ov)IOWbJH4W&*BxT}*3Y3Gl4XbtpVqP+*WF*y}n7>vc`ht!K=F=a8AGI?ke4BtB9j?ibTrCYk8<wz}p0qn_cN(NM*oN7=HdYS>$+T7*B?kW@maZ%(<Se@H01F1MqB!2ESsVJ=e5W1Z>fr+G(tOePK63WLyOfp)(=g<&&XWCwdTeQTpeGSVCEAE3+dqQP!2Rw~OlH0K#A5i?1L0Qw)%eU?2lLF$a)91--m)Id!gnY$1fl30pC~HaMt%G&{5+Dq6coSdi6yHtABWu?SOpFBQrN=F4v2+LV<Akii<-&tDKqv4pELEU65MULw@6OPj)>av@=Lppa9zvpG<++Nu60}d;(!lm_(*l|fA<{5ONj>kqMsNY5T55J6{|AicJ1iWj?C(ztr0j_8;A;|qkqJV!63h*#qH8F3f<Brr5G{HUsX`}#HQ?HmWNCIv%b`+O&8>B#LFCR+y#if2Q6Mw{TR6J`6bwfWO(d&#(m0euGp<7cs;1FxygAgvSS_RB6CWwJJMCWQ*33{zSX7H^83Gn)=!k#5TYAs-jELT`Bf@wm*2T3Y{9kuwi2C7*5|zAvI@To_PqtyKMH3%tYIL0|j&_wJ@ju=FVgIZ7e^c`>v>-QT=vq?@uKh%4s?e)|aQ|jY@#no_Le15&xrGL!v75e7C0SbmsD;E9)Z9Bs`$!b0#nHMVU(s9dn<l}%m}!xg$rPmQlsNA+$2;h8eLv=n_Kvc`?RJ%6BaNT2ALBxw;Ny-EbbrIa(twe?1;xxPi6I{2G6JWwm0@0KXhJ~Ewcn=xamEg3Q|}Zj>!d;Iw9&;nr~&G^@j<C{*u2UsA$Pm;1bf5BBV}K(LB#qJ>37102|Y%IN`|Be-1aNvA2`WxZEHHOyHGo5;HJHZQfeNc*ZEZPn>lYq;+q)0<zaN1?I%4O+~2vl1Bic5PQlV(Z;{ec>*-M38c6uS@@)Z*Kn^Y%=&qLx1gI|53<sU#?^~G(uoCXZZj9NN^vDvEpQr*LV+rcU^x)xGAw@QC5gNjhe_LW_AX|N$&{@=*p%lCp0Bz~jcAGn2)@7FG0Ic3+TyDtyf+MVZA)-+r{&QS~&#vNiW5Xn<Qo2#C9QG%$AE;#E@(<;lMt{C8n!8Sv%NbEWOCyYE?|fdy2^gy;CE;*p{(e^^UFxO*|Eg0wMWBi!mx&#wlu;V)yChL~g2ZW~ijTABHe;o!+l?5*DBuY07lm%UY|Q3k<YnF8ai)%-d`JiB>p^kR-m==u!)5O=EBpyBU}&iwFxDI;t*9XPa&~|y6{ViXg`&$_fRn(v)<$d;KW!HB3|I>)V)zX4#f!Kh;Ktmw(EI|Rl$VIE@98esgYjo~!C_YnqZnjGTM9i{z8~`eRX9BZl0r&7Rbq$gTxnPUaN*54W*3Rn&=h%QRr_ZKI%RMJ&{_M7;Oi<VoWW`I>YgC$vlBiVxaZBQOx1VGX9gso2-w1-{(+t6q)eJLI0*%If|m|%;CL43{6`GQ_{e=I?`jM1UjY8oeWU@ijpE=@0=Bfhw9S{5sX$c3(VI=p2L1K>2hMdSd)zPEZw4apJuFxpD?KLves!cjlzo{YY1*jXj6snfG1L~Y6ipJfc-t}tGolOj2;99Mfi&(aV<E_Zqtq9qAV_B=6qw=rJ$?ruk=*e%JxM9x8vtFoL;kjFIj}q`%I<oiAmphcpt&&{9VO3;NB(Y$5Keg6Ri3@CJ6k6gXxmPcE7YBm&>-pg*7R=fgPm+B#6s3j*Qi?5=bAcp{DTWEXmXEtdoi-ej8UX>e%aGGz8bLpDzVm7^$eZKywGy9K@+i&TrnE`o1=!0R{#|tXtq1o9=vY^D055o*Dd3s`!n_Kl{Qfk@1^W#UPwf;D_#*bY4t;v^O%Vf{Z!l<e%rTcG7}GSp`&#nK7c7=Zm|xJ7+rMHJV?b_B1_WP8m^!1IcqUGp%t_}&Dt*Nk0@WX+*)b3KA-3@A(o%f2~>v8CiGRx`Wi5Tlkt91*8RZ)`a-uVbV|A`RxQmdy#Ozb>IlaS4gq3%O+eL|E#cK^D>XQaxaF+vQ%UW}JnPvYz|kCw_}eHpR~v}|SakafBF@idU5t-OL=Sjgh55-<J8xJ0Ec?cAipV_fsyYSmeMbyHK11Lf$9lF(h7PFvhITKDT*ci*&X{^tzl;Nj)>GzO$e3Blp4|*HNDJ5=)3M_TL)1<Tjk(JbHA{`n_URBTuag)4cz~l5#_l|EekdCGF7r^G4I5NnN|gQ@OPh#P^xOY3QhUpL=w&ruJX=#{t%CdX?@4JpQfxq7D%ugOVnC_V9W1%Bfu(%_$DShDLdT8qpE^h{XSKt9Oy)1prBXOwuI;tyigQ9w!IY73m~eT^q#fuHLkF^Ygt`lhvZM1-r!i*O&iy}%slUk-!shxy3!h2X^TM^$Zr<)AW$*>L2YdGRy%bUeI?wkVjA-@?F**dnlL^8vzzloRxHmsPC2Fv=Ac<@Q0-Nvg8p4CUsR<gZ-$yGj1))@COayyM5q+`abzqWzNF2qd*CMV|fIq7^vcq~q6g3pghOkzwph2VQ^K;0@gU1yAf94_SYCg1rhOI7q2Wev-Rw+0xFY3*y${8i((P9`~ZBj|z2-=~Q-@=q`ZOvF8tN^k365d)!)}eO^Zz&w`$(#%#1AvhF?{Za)aN3&dq+dufP5j_pi9wNRt8K&3Q!gr2)V|O?Tpk=&-^I6_e|m~DKi^ekwa0v<py<Z!AS;fP#q#EikH5p!G_o5kMzgqAvAUjOg`>=WRdHVbz_Kl|G_;lzl79ID9e`n5f{nA!ws>Osq`7cr(C99V$t+e-2gp@&SfxQQMNC%Gk~q>l?W)gzG5-bR0C-ouj9~Pj_=XY+&alPcv@3XG*;^{nGIK*%*5Tn5P3>_Ov=&fd<(}9c+62L#)^_H(nZ#=<fgre#w}lqw@TlIFAMdl|dRwa!+eKXaf-B<*dHp4}NDoWMts>Bua$XQPs=9hnUy?kpd;v8!J{?N`#e%o=iZSFP(6_h3qcqw!KY@ByIXoxMo_DQ+mkC}@IZBzQa!)PmaS#A5r={IJIx&^41>8y8qC$x^HLyi6NEd7eLb#u#(#A=~+^())@G9!rPg!$TfV|(hp%T_vP~T{LHro?zST%YF0kCJbn@Ib+Pd67)-ZMD_T?HceNbu)%QVWh|Q*zrvhcYID^k0k%P$Jvqt+!mPuYD(qV~V(|hHs61cG9(Cspa<u0EF}#?|N05%RnjdWd&L;L9XzcYO=TPyI;y)flV^7Hi32w9Vv9PpyofB<V#WOj`CP@HOVF&r9N@rS9V!`i(p`~vL}wbzB)MI0#`Z-dEtb5z_8>C@db;y`_bd6V3DMI-i;fQNq9&O6AXs-<-|2+W`Wdmk~SZ{+U?c=yLbtk(PD9eFQDQ(>P1(LZ_QS{9p~6cHMJ~s6Bzi=%p$!9N~<M=Q`{b>Vy$8)5h49XId?-ZcmRe}B>7!GTwIXU<?slNxTREij}>EwPiBDbpJro0IKDbs*w`XO?*`+cMOCWHFuSH5pRbbHYpfiuBGdGO?w00-C*I<Ui9mtQNHY?>A|dD06Ps%APo2El=F(DAc!2?DdZMs)NDB-u>|HZu<wRi_oQO#7+3VT~*|9R&D|JRK5(|mIMVGp^5aRKq8|!I7JqZX7qfKxLkGhbGjk(}<*0XnS2|lHKIpCH5O)5iAlVol84j*vJF{`oC^2i_`2+5r&Dvpl8dW_k<6>`B%bY)8!Bv*VpI}F?maMxKkgWbX?txC^*<~hp}645h(?mrb?f4}nQBMhOgZ2`uY2c&Ha+s<*!m4tx>+UgytA4o3%g~SUS1KFT8hCY<QBS<wdA?JrWgyj;*&qM~zr3eWjDDFNGwF-=6y$^dfVMjFPI9cs&@Y-07;o)#Kz>wK8k;6Nu5zv3#zceH3Mqn=~!x;tIrR}!pLMTY#+KYV7?;iqeu_sn%zKs66;tw`O>hJYf=n%p#hZn35b5;RvA;nEc2ledTUw&uqm|;9PKFZ;a15ermC1(3+PKFgdf?EJ)Vk>QaMGIepi$6R<r4LzscV?EUh3PlHwT!d>GCvl=<)IRG+OhYcuN=*Y<hWOKkB>Rg_`TzV2MkL@qU`|)F-Xu`q!~9URALJr8S;<>o+Mx;(Aomf!A2sK_vjCZG|z6FlYVf#$z$H-_xo*1-$p&F2<fK^-9SmEyXp;a{*Jrx5QbLE;N8?j0mch?KmRwxel!tn_)UNN#JuG%6=N*>LHxwk&_W2^A<T+D;uM~*BjBs}73vAFCHb0kyp%T!Rc!z>BCm^TZlp}^ap1+bPNGJEyQ$j~pAKMx>W;?<=OyRBd-4>jHviVkVrEWHM7VI26HDL75m02?`ToNQbc8Raq46MeC9$Y=Cg_}2Db!r0P9pHu`Cc-XOR6Zm6tQ(xJq6|&1T5i%rAm{EN(_d8@fs|Bd~%aZJ$B?#eZ*LdW$zN%zYdx9Fp2aq-OK(`qXwGQ?a8nh^Aqq^5b^oAW~-fk(n$TBD$`5p)bE$-@WXT^P7Hb@$={vxZ2`?E7%mJ@Y4jkEe^c@r^PJkpqhQmZ9R&J;Lq-;4YJPi`pEh?qJc|!pg`a-l`#&MD_*hNV*oR;4<G|bji$18pIzCu;;D`T6fl&TL-0|L!FLHE@gS^mY4iZ?2ESU4n!&#6Kg)6KqBAydFLR#8h3eKHGZzUMCu`m6#LeMOt^+KkjqVy89Ah6?2K=JA|h_>74_!fw-4^j_bo%ut&=*Gg$`gbb$HMbJNasmhH3e=~{6QqNa12>_-2`3b+hL*5|svFfE|4)$|Cv>Hw6RK-Fp}rVvx84bjOKERKvv-Q~d%60XM}|UxH<>`&e{M3wx5!fW`mP@DUDynv4;skRZhn!p@>$$K4gqf`9^dB%c2e7%lovhbk-3B%Z7twk!YonX+%ati7Eq};U2XtJCtvg5r|E>|>d9s7Q8>CF+2zQCiwF}|)4el{=HlU%wH!H?J|urY|2S4c8TXT>@U2OtY?dJ~9Qq^;wXkdxkXnH&p!pzK;%l-p{{6!F58A^iK0{&2K&f0V<rj5$MD_DPpqT3>ldekBXUthpV__fFiJwDjkd6f{&L3o<KwRl=vd~kcP%(#Dshw7f^}!d-MlR}bcZND$)_*c{ixmCi5NkW>F9fSS|5i$ZSK0M16ZpWYSlUv^MY3nXV^spWD*M7rlVU!O{FkWa71xA-<wafM_6btj<!_MveVl|v8VQwnFdkq?XG^Yigf14R1Jq}L-J|X~`RSeBx(`7Eh1aSmCEy|GMmQVWiZRY;iW%7LcB#r0yu@#W2d^K^TlgHnsF`VoTxs|8sn=I|RRCu3nO&etp`G`6e3ZOCanGFF`KkKJGQ}bB921;RhlhI%1(D$gE^c9Rd#e4twRu9=crjY}6T5egnT{5_Y~n`&L1BC94Ah+VNxl{OlguF!@OL~g-@=PY7v=NaZY5ZT-H*K@V_~hv34sHf(3G${*mKe8IJe>zq*0QrMGVS+weq)}tC`TDYO06^n8)pS#wh#7>Y?O13`3Dp2L~}oFW}sdj?^HpS~_P+p#MWhO&*(sudl*H0JT!EkFF&W3UNSi<Ih(3hGJE5-4V43<k{COD@5T&vg{dtt@?#RX7_q_9D}MOv2(f=p*JJa7h%TO*x&0Q*X1J*ph?XFCLE!lCk^{Bo8N|3!v{3hD?{ReKS)8e<!~c9U6I17)X_nruy4|ly*}Lg$KFc<<LtOI4XC8jL%@$;4qOazlg!Lgg4`XroVGxdZ6L~wI0_znum0COcoCL$ox7sm<Dnp}#aCLV`+VK{6q3qYZ1dI@EM}1b3YHuEe+WoQ^i|zKC6WP=z>g1U-UPIH^R(vGIpIcA!!{K%dfeL$A!EjnDW$bBt7E;~f@rQE0FSLzpF=>Qg%Rb9e^?;Y3@Z}KCX}iP6SyKO4)X$PXMBW=9pOKl%Q<p5X-$Mj;Hi^FX$Nf>6JV2~D^na8M*?4`BOrUmPtm{6`bgXgXWGSTcWbwe+TVWmJ2{5)`YS=DJkGBOD6saogP+yDEZguCJlucPk0uMuWcOr5uo<j=^VnvL<a&R5^urXQ4a)ulK`yXSoVe+UZVQ5FLzQ^fX(~IqVHP2s?ly&++I2}Q`O@9OD_8f6DDOe|epWXEu0vfUbzNhh9Fcwm-=zn%bo(^}ivIk;zKYncp&0KnFmQoqv@bk<Ko_SFBfhtIs=&NW?ppuD);DYFMNcKO-*3tXA=RqYV0MYyDTKjOo<}F(0Y30;OE49$uXvOdgZCSvXjo)O?%J6=3j9M0uY}{!%{z(@+cr?f3PLhun^0|`o5|yh>$!J#1~SK9(&|`MwH-C?Zvb@NQDx4I_zo)sX4j<G4#Qht%<4YEq_{kA#3G+)Q)~Ixtd)t1gnkRHioD_G%#;6!`grEIv8GB88h0NodMb+6^8{o{cjK|WA(1ckGk04Xa%wVZ(0Begz~GxZUUz3NlYG)5CL%OZKl5y?_USY~P)`#OPu)x-g{QZ{mtvjHr@JB_cPu010*eTiIClr1xzAZBu!kwzz0|10l?Phha1H))!jmYwvf@Dh(i|{-9r$2b58l2vUu<Qom=P9>)3g*&e@&acZDi)BuJbU|K#?N)Zer%m378pXnKY^)zAHPY#u{6<ckWEG+F@ny5B<G4`F<n#Y+&IDw`S47Y6mhF^@{MV&#u@Da}0+f#D2Xbg7vXoIS^-~rwM86&jVhNR6a8FD7yR}#dgcxY~gHonDncG{p$!bfsjIUD4;7UF)5H$hz}a3SNU9AbBb#80r!XZ^uwd<hawzelr}>kbwWzeG)_LPB7q3sM#AEg*}txY^2V9fnRgF^&$2VXJ<GSMk3AKZp<kk7YtRl>MCWGx&*0@o1r!MHf2tdY9DNZ~9uwvI`o5bGm7tJQ7!Gh+o7@bh>c9f@z>3$}g(~8V>z*Ych9175P%)KAP=E4nDI^r$gw86CPacpmQb?2R0^DCn{=G>Pb5-Mh){kq#boDvQw61t1c(!FgmCiW|O<~2n0iZ#+n+55u7g9Yk;=qegct}8Bnk8wfeAYgU7cx4}Aux)^-oWtjvDsvTgjSVmGHBqA38kIR7@Q4QFIp#m?>Rb2<IK(~=Xvl6l6{mKyHTY5sl+f6+{hmuy>vn!xSp0CL(t_zz^V-hI>_7;L*t;j^8S5jKZ}x%msrVFKGw}iOjHU;_aYJ5XXZswIgL%vPJY{stP05j6LC=Dj@-g{7ycvK*aWOX@dw)K+|o;`j*yl9@*R>uRD3<LmQ7L#2_J}|zP|qNpKUZ&NRR|6vnY>OsS?CDvTnDMKd9LQo5jRBa0Jg1NBLzn8!K0%lpYJ84rv;vs?=3yVwEpa;z$P{ZB|Yeaq2YY>hB}}ziv2nsD29xV2B5S^TE!l{HI7qi8g~ViI+PaymYJ`!0?H#h6JJyy(LnVC0BxEE%mSICd>G{ZUp~*8>Vt~Xi^utgx^;Uy1;6#=w$}QiYaSmO|oZ`k%EcPB``>bFDISF5(%rBMn>>6(qO;EOoxR(?jz<QFyW*$9yWo_KX=DV{DmAT&2Ov40ipycqdwcZtD57r_I5`I(!3e*<hAU^*&fuFM`4c$jZ0LM4RwCmB}IXa(fAEqn1l&;+hcL<$FyTs&ge=A#MT@>a2$1|KoG;Q5*+d0mTXW^3k4>{%vslXkCasYV~D9~2Vn=YY=*L(^(u7c!Qs0h9D?$_>!2811~PObDHHE?V*Gr5TpxCJbj!H&+hnJwF5fIhY~RJS*=32?CC$C#HdptDnzkoRyLXdJJ8m!!=63u8h<2b8to7eW98%3P2XO)u782+_EH^<WS=f*_^A2-@f)@dfBQ2;n-7$v1QiJ{kco`NWUt_s0HpXBJ;F9B$X2I^cl-@J9sjD}kvv7kEuJVQFF_RScS~bk^9$-Yk!40(^>i0Vd3z&7GW2K6}{v++Kp1F|w>#zg=zdsN<1|ARJ5a4e2PmL6%jMTM(GqvyH@4)8%Q5s-h4%0QkVug?vODO<G--<bu59~HD2tEw*_otDPPi)SAk-B%A$7B5@Py)1`p5~S<NCOgE(eYP{GDB{{nwxEqx9lzHjGO|7vnx0rvJi>P2jfd{K5W2s2-l9B4r4y%hbyKQJ2s6hWWbXEfkB9Z^&DlVWdp@cgJv>>fz6U%Ak-8V_>%p&A^(w!7OV3gIb3KpTl@+URP6guHSJ#&Ymg;8Q7ESA&W=3J_T~KO`E~}&5$3!N!qLmGeZ^oWQTK;L&9x!f3?IEY+~B`-l{p-k`>{~o&qdSV9PMVm<AfikLiziW2#LD@fA<eC^eEJt5RE?vogX#-^#n^8O}?pr_s!FM{5@M+oprHFbKWZ<B$Kc;A(HK*JHxp~IOIs|Qdn%5kZJ$!w7f!Y3j2>(C1}`P1%+-y^U*~|c#pt^0{4Q39{Yma@83*Rf&XS-hCF3Q#hoc)@C6~ukHZ9++!o2{eV84DkW=IXGO;GYJ`3d^qiy!`So47VR_Pl-NohB6G;HH@n7hcT2=J7G4_uWxInk!-#e@!lo3pXg<ivyXV&4p$0QBbC=sW#>+-^IngSRHpgntmO%zU)NtsN`631IaB6`c=LSLS2#zx4D+faG}&mxBBs&%DoI#(@{FVz$|@l>XI-a}H#c-;7VJ>&x>|>ot6tpzOB1&FYI@6C8p*6p9<W*JFa$avgPc9->-sR%Ip#>(}jW`*%`iesm2lEoKZZIM)3sW&3;YRIn34A{66a>s9#LX?yS$_z9fEpm1TbKP~ye7F$q8E8>Ak0`p0W_16@YUI5lRPp#8$9}d^CsbBngSwjh<VrO;1uK-8^2;V7$2ui||9@^*P^*zs*Gl6IXSR|7CYorsjVg_$oVdvu%ez$F^!2JDYdmLs!%)YF}FOww@9rP~EI4y@F^{1z6_S>BpaAh3J$)8C{)Vc1bCL0Vv3YI9#?VpTjQ7!Au&!9l}!q4ci|NNd7`&0AG9bo;)@Pbl^C`;TEI8Z?PxPrA_pPTxP?Z|Mpw=T4~%<hvI7VPwpyPVkkwl9v9uqmQETy&P(7=8{9i_&5OZ>D9Ti-33pO~3_g=nev3W(VVTKxnGg{exlx#F$TDaRya0X)@Nf%y72$HYU<lc{Ov902LOuC{7`D*`|4;7(R2w=?hbVKs~2>JD{pkCCEcP;CYI>Qq4<n@Dm0>?{)9@D^6BWvbV9~*#FHJNF2)9%z#?Rw8Vz5JHCfxG4@;2m&cs)SL!*YI|(P@^l<%3LG98{u;Ij*#e7rTz3R0iO*D)o7#vp8uwdmDh#V?U|68wGoNy$E5+k1LeB!yC70*(Jb{uiMo#kmUnyH-Jj$?qDm)SQkqkS?y5fDq9WQ$_0W9I{>^$w+yY4Z<Ka0#>3HiVm_U@9;NiRNh)=>T&K^YyPXyqYN9CdZKBurhtGd)NRp7GNVH{*P)juzrNK=B95iuR~`*hhEpq4#E8s3gE?hl6i(d7^@w*G>rY@k@$p5?lgoV06M&OK_@(}H6c*2GlJlW{sw*R#|K8dW~rk!0sU;Q;+7pk{f;563At7nbV2(;_oWw~<N_73&1j-7NbhaLC26_qBf$~J631oQYFxaWdTx32%%=#UmtCuuRpiux*v1qt;o@kSUvMdVxWVqjdJR3wE$Oi;*DGjzjCpt_l@+~iE0X={0gjuQdhg7{KyM@ti1c1~hPB(4V5+u=G_)-JUr4>hQ=j9W`no$e*l%O}ReR#7YGPeaBpn$Zl0)j!{v@pcz#5G~&Y^pFZdM&GN~H{~;l;s%o>ncv=TgmLR<YJq0^%Act39Q@?ddn}QCh5GW{!=6Xqi$cF-qoaG>`2kvc<LEZpO_0>4HHPV|X-vI+s5wS&f;CIR&uaVyvgeu-jGlFPyUQsTihG)VoETr9m17O}~HrpgJ3H$2-1`(>uiyall*1FcXK5$nf`l2S=k4NfTWFdddvl!CA2k+E#MnhCc|82GZ6mi>NID;?~CSW!H+Ru9dmvMg4}&6hfo?sjZPU{-HhXkdYsjl@pJkYbJ=aTy6jA37vJmIs|`Mk_%C_D^J<eVJq_X{d~I}<w5hj>lmq|>Zq+HcsdY(6{E*A#w^OqW^U2YC5n<I_X`Y{uBau_;U$t?WZ?5Q-(dzou5^A0$jrCIfp+`=XtLjIMw8WNlWUJKc2)Z0LT9%s{`_V2EEFn#hD^-qlPLp=0&RkSY~^s{vl&e4#2Dsr=5wuCRKBsn0yhcItRRGPd~Vk8omHULWwThRGZ*9GE?qO`OzCY1lGFTpfnP`tJO~$wj-H%+{Fk+R93}nqZPU33cn^ac4QHmA=em}-vjQXFyQk~SJ*8cDFV=$<<#r;^lEdt<05eJxB9&&yuqTL^g&a%V-HIdA-{{#L&xQdAzkYnxKTN)UArc>pqa8Wrz6E$4U$f$k`LONa!v5fRoyf=r8RIijfY?zmj>RpVS^^~Dv^E-;TQHf4Y@3^Y-t92u`jmy6U?MG4OF)L&5BLr9`!W$4{*m!{?yqs^=*NJop~GZV!#@cuXWqQZu08}S-g9~fQbZ11V$O0NNuPJG^Y2zNafPn|Ce;FQm6b|rU;$G4iP2pGdNN{5gYPL!EY*AlB8)gVRFN3xD-AU;GFQ%>MeRH-J~MSYBwW%nlg0R7%Gz?1kf$Lklz}lijth2u2-r3tY9hTD&NZtVT6s+~FM$n`|J8|qY>Kn4eQF(U1Z_lqzZR@>E#+#+krKWZ;5tZ*njUbJ0yqN8Oz2=qhR)N8ngMA*I|T;Y%^~&=3=JUt`**B9jcAD~Q5yHq)%2Rs%&}oE@_)@)3%@p0mk_N4h;|95$w1BPuy_?^H3*e`ZF$dRnK>*=&$+>-6shG&`y8+aRnlox8;}5Y(y`m=-L>zM-yG-j0!}ut3=iidEcQvdPl>8v+1V_)+XHkt&OsFdYLi|02#hG-V3f5`u(eAtwso~LlwSRwl}<n(O<JX)a&R`@xSAdFwG3!znH5^LiEOilVJ|p1-p_l}KoxoG<PwQn_vmuXt>+sPusNs-CXAH5Rj@&%3@V7DHboLMmu=dUk2euwOf=0a9T1uRfc7vMDZ+jhD`x2^Bhzy!Rzxu4+Y2IUIK;n3r4sHs6`ITGMx9MiM9KDt9>-6YL4!_2mq}+c5VvBy|5=AEdNoalpX#D&``QKi4IoA01B}N~Cj%(x_Z?uz+}n+G?jizm=<CHikDyPj=BXe(``Dyh$e4YA&nw!Xmmwy2MYFU)FnO43Ww-JJKmYdabfi(V>32L;;6seALBtB1-m*=wrO%4Q)xQOhvz`5Cn6r@KC(Ev=9y#sDecPV<i8u{&f~mPHSG^)8=QJrU0!luc)hOER7JU#7K~~iEp9er2dKIrFrj5mME(1!Hn^9S4zx`wyPr(C(PfnH;enudUo+)HXVP+g9shH?8k5^591c+A-@glnqX<q=15F?Le!1sF7lJC#baxE*|n%n0=;*6NV!WZbCiW88fC8@6qVLM`b?E(U5tZ~I^A9wgA5CB=2C_Ox%Vr2)05Tsyno9bkP1#`%w=+eyXIoXy~<d?5aNS?OYAUcMG0L6<$O_uRe0REqozXCRg+zI$!u(qaW$s9Xi$!hXstek{jOCYC=iY$YH96<PoRNT-%b(xf8dB!)@Q`}4?h&-U`Q4(HFekJLXKhDfHIh1uFQQnh`pdX8<&o*}+-JihrTM@A1s&RdT)z^<&-d^?D24ynMR%E_^3?Gx&RcOH(Se||vFd~GrRpEW`b=CiTNI#GZ-=Tmc%MZA3*&GE?5{rLh)?8BYgj)McQkVO0=>*Q9aW+ZX8zABJ1)*=nYei-5<^Z>`L1Z?yq>M4wsqm?6pUA|v$%Mg;XS0t<VF_ClfVb1?$zbU1EE!Z(H|eM36Wk89LFcF(<Pz|ejAtZypcsQmtc|dDWZ(1nCLG_ktLP-oWg$yT-axvPDAeH?(hIE}=7F-i!08>jX4EY0`RPvogh}E4pcK0cIj&e#4+qFqrZVM6-BM8gIJGcC?-N~%`G6$Yn_J~^e{EMcR@=14z#-EqAYitLv}~E<>%})zX?>#VY-;A}CS}$-OWR5`EjNydcE?7&e(TrOND(W@y@JBYSdOJ=3k%DO6ZT67){L=htf%;fNvZ_FJ%=45*nM*RLx`YdT&W$_C$a%(PD+LaDvWj~JGhN!VO>ylK!M!f*mzh<O(IFMEDr>W8g}ar9n|Sneb;l_{U}RTwSJOVdLsxVNyPW!$WE~sc6-H-=n)Mvt+6kDGmbM}8B`iK*E?-Wm0VxMTqr$(2nqoZVz!D`FU~f#EuI7m@Zm`9s?|?{2z|fy&!T$SL&uppq+|mQGvtn9PW3^RH!b%=rVWgsYoA02gdRJ#7iw!b<uT?(k<=OfFRwNGQrUxf;2gI9Ci3zWR6pZ{VdUdLwf7^i7d~;kvf)KDog!=B8Mq+u?7rrLz;SS6&Wwk-l7QzryWdWwOLAngi3uE*hc3SIBtRsnzY3VN?Zb*{smlJ6tb($ga;7~tN@-)WyT-UtvB1iB+h|xw#*PU0*NgrULh^f0|AZjlK8pFxKTAV!6?KonEF4C0IH?jy;bJ049kq)qU<>{laCu-QDBLiShWBSZ*k;a<)TbIV6xe-WuH&+QooY<sx$wUjX_PA*5Oq)`w&^IIvhPm73bS+One1d3@0nDWPjFMRQ<SERY~gDJQ5?2_a>J7!bz-d?z{b}YI6Vui<!B{wQ9L_HRVQyA6Q*8FLd^3`N8+fFk9oa<3o@r)&-*1EpmTEC2O#Tq9WJ}Wa9u}un14plFrYWG2U^h0u1q#jF+CMwoKK_mVPolr5S%!4;K{?Y(clouV$Wy>2G0sznpIe5l5GB?kiM>y648=(9W3ZE{(%`aISTXUPEK@SDFIQ6RG}%xsl3dWrbI*R1pAjU&AoRX;FyhGT;9}CtWg{~(-Wh3-@Vb7WPKkMx4Si%%>_@edZ0wDkV&(Vi(3JX4@_@5-|`I{Wa7Z}Hf*l8Iw3SFB<<|8bPma0x4l?u07D@1#L$?gPnH7+)^q#jbEwPXg%so4USlTndXz7($|eVtq!b1t5U|89sdH@IuPSxw(Iiixo>U7btybbd^o05#5pHs<w$V03wb4I{C>10QT!Y-o7o(<)E-oL@jN?1Sp0$i7PPw*dszO+e6|@jubWj?4v%t>gOR$72t$7}T5?DD!-wJv?@(77c3^gD^a%C{WTnC_XLnX126{<3ZA%*>MD@-cDAn={bwZC5`Flmq6RN}v%Rbq3|lCXXO;D3v(LsdpO-_@nzqk}2ou8;;KatcE)htfmLjbAPv&wlbZUDTT|h2r@vA0^%)8uEzlfEU><+0!}}nfi5eXRC=DrlT`-0LuXBaCQ|GJE7h}6Bx>ErI>IUCqQmPGyr7o`b$G;u6)%6yq^>oYysN_TXo=UZokb@s}n<_P4Fx9<C#0E{D5@kG)H)!u6#J+^eLXMnh577Cdi~~+B*M0k*<BeBS2WK{BsBAlv{nG(OaUx@<CyY@**R#-bi0C%zFX3dpNIL4Xz0!>sXB^=IXmQl~TWJn#%I5S?bsNB$h+68DuhDR+D)E8yPe_^uX}X;=K<XqJYX$3X=Z)8nDc&@3pLusbbb1z1b?2)f(nq)^Q5LNPNY(tWEHKFX=Az@|9JKZN033Ls<KcTTy&Ub%o)5h!q_ipu?}HqNpS${1#^O#V+-RF2?KvH4A-mWvhpD%A2KE#82t5EC9jh#1tJJIrLADE<lHFH&H=QeB=KHLOjYy$X4F7!XhU7SwH{Ie2eBPC167{@Yqcuk<~=JX#8r6l>FnYk}orqCPsvFvBpmGGf7DG928SUF#QpPy}gPQTVGs`3lLkiNke?6AOFsY5_KDEbIriC$JhBspUXvsD8ZptDbeh(k>M8o1$k27q$OI@%Ryky`#-I(Sg!x%WnymGl9W`7sHn{Q1C&H%XKHsAp18rsb)R?k6I2xZLZ>fvPh`2<=Sx|{XAfCZ@>VOk*5?j1&|dR1lM>Y9Vovk$bEg%LG%qK>(K?*i!=2{SMJxR1yO0;`ptvG`qdxi#5F4?%JYlQf$Vab{Pt5rY&N9I_g1gCL*^AN&?rYNq0z3ufR0?6o8N#QA#pM5r&nB?uug;K54$WP`;Ac~np$A<R?OZvieXRDLW5Tx3OFB~sgtZX@;nlkQc)>>>G|d+g^=gcu)Qq4J!Qk#L#V?}y!1AU!{FG~0s+~YjHUgc%tSN&&hn~ydtWszbwUlctsNXD_IpxG<oYiXc7LliGSJw}~YW8X>aTi;^e%&WdldN2aV3?X0A|@KfSynM>74*dWxOiRGoS_FXH+9@6s9vF9Vi_QsPO_*ww|f*v2Kib8Odgmz_@COZk|ASRQDN@(LQ?`s%D36Bq%~k=5<TM#h_1#MuBPsuP)O%hK9;hQ8m1eUkaK3;{}%Y0jhNw<s%v~XkyzKPxbd`<0!jE6a~Z$GP42Y%e9qed*<<?@%Fv5w16DSn;_{inu+<r5t7pyJwtnBw6?!j){QI}{&OU%^8ZTLg-|^m*NS(eu0i^GqcHXf_XOr^K6wPlErzw&N83#$l$TtUT@2~yefMpR@LZv$oI`@a9pyF3}aC1mA>`BM|61uGK*oPh2$&X%NaL?l}&boU|wv?!b6D%oM;84A!coQ<Cz|;+6<J!hUGmZQlVQ3MQgHnND%uV@8fR;Bd0!ZeUQknYqGW55UznxcXT_sE<N5$$0-EU*k0qIl+LeH1!a6W1&8r2$C2eXI@886DbD~0(Aw`1b<(3d%@V~dMC#YyraOoGb>wuvtx8SDQYY1DZBUTF1F2UZY5t3GY&2GO`>RJ+i-#Ci!UR_!5(!z}edT;wUmfS!6-s?x*X2iwlqj06jumR!A}g3f)i=_0<T5DgF!hF6^c;syb7?{J#Lc<yK(oX%K_wJH0M3ca!|_@KM0=J~unKwlo;{{K`O>h9Du_2MT?&uxv*Vt&_yB_;AVf2&23Lv=$&VKD?Ch;#*I5$ERaN<_jU*h9#EgeAi%;qnau0oIDHH9I?4TTZiPxgHmt&yz&^w(n$BnhThlu5AVsrcY)$;RCu2V1<rv*qZsvlG92|a?ZAT>g+FVIX~V5BId6WB-_~bsr8o;H|Qyt_iL`Coak(9(teKM(~E~mg93qx^q(7*Xg)hgLPXE?!kuUxEF4o?uw!g}669~fnv8|>n^HLui#?War(tXY_-}k5B@b;3nWyR*pLbzaLuRZ7RpuO9s>BBY+Zb<%Y_M&!VosB_ah<$v*b~eq)D1f)%mCi-1>Uijff<nqqbcj~2>DNSuqdTy9dco!JuLEB4-Vt1tn|S-5|%t+k|`7_QTC5Vgl%jrG%!;r5U&g@w}|NFC<PG9!5-tl2&MuoMu5SP^l-1P+!qgy_jX-r!RYMof@e%S4U(>zdtCgbt48wed2N-QHenb*e-7>S*P#;4cRcpcRyjF#oesQWRmPPZ1ocUvr)_Mh|LNzN(*eS3lV(FMag2SL7<8HRIza(#G8!ha(w{mv@Zk_lifGTGrfIxPEuf1EvXyNIzt_C=0W)uSx0tCf&}7y*XhBFqJfGh|R#n|9AhXFe82=<JBrKGeU<L-$m|$067g(x=Da-HZrCy+kG?0|O%9QB{Lbiu~Ux|<}7-btOO9F2%ZpPdlA6i<>Pz6610}B-~CjR_;#;xkYR8`c@a~pQ>v4JtNw#$(m;6ZV5z8-a@!;fxaYHHG{Yt#&S!g!nOW>siWsGrm1epKskhLk9*{l`Q~mZzV+LrQhnup8aAzIe(xMy*1r;I+je-v2anJDL(#U&P)J%rEoVTz+igiWsr($M2txUM5Qs4z$Zk5zIq~NIQ?%_*4aMv13z<sr!8Ti;nsJ@=pmBy`#y#QxHsq1BWu?2m7W~eDK=5cCip$eyyk6HFo~c0T8<AJ1?@7op;&<f?4HmjHWw}7~dMnZ%&9NVCu0KoRgVn%bETzaj#2V$kS!Hlg@aulpcwn8^=9>KS4>Woi$PLn6M01SQ8|L3w3{A){i~87KirRYiu2`>Vq2y{_T#B?*8P}gQu#1*k>WxY~jH>!1h4n+>8xGfg$4fG-}g|_vqX*z$0nYa72!<8Wsv`UE;?fDeXBe()7P#VxrM_Y_AOrw^9`-iXk#;(6NOCe1zF8*OMjD>#3EPxSj{r3!oRG03TUGZnjy(33H@ocE7fkkxO|wbEmqgzF!mjSi6|anlEcV+6DtU0lW--z<!*-Jx$gy@82$qwI54*TXnC7U+hQ%PgB_cMv_6E`umVI=bfp_B0~@kSGyqGNV?RJ1*IG~^wXi%UyTQ4**LyF>MIi?;KN36@agoZko{_c_I~=h;}{Un`o`fnD=E}wsQ48~xlYB&9K}QeKni6~KT7~N0^jR^8qw3V8yFwG<49yN^q<2DYgGZ?n|y7=BgI}sH+yxOaKF;$Pwz;&PnuZq4W2J{C(7z{>S0XYs(+N`Qi*o1B!Ugi^{kuFb^hO*jgADD5ixf--arzr!v%Y8+8n5aV-gWLgmT390j566&-}gvT~U1ZEHh*|`{yR+LbE`o#&~`0#n3u6g>J*D6uTCIi`p91HxqzHA0wk$)`^yN8Gj-D!i4PcM{FQpgLS!PhB)T>fue0TkQo?l5#$PV5nZmAEJgV5f1LJB$iU~Tt6L<$2lR#*0%k^_=JQB>7RX-<r@-3nl1EL6+dh+7_d3fQq38~(-Txdpm%@1+gVpbWJ9?oRtgaZ8L&aeg0uoYYwkp@|dV?>nz%W%;w85dP2&Ua)eO&lc07ye`qMenP8HfK(E`<ldkQ{%%|0i45K0z*v_wSB&pYNIdov0L>V3_4&ph*%)c|G}(6G$MAK+-)sUYWROy3pa3_TA4p_!c<EoiUF!xmrOG(Y%Uz2|R8<DCPZKZlSdp{t;iLPRrwssNurPfrF?Ii8;tqMGqf9qH`FnVYbKTST~e`%;vc!AI9YpXxbIo71rNrf(<Fj1V=`5*}SnFt0{=bPVxfm36?{?9!UW6Lx_&d=tNmOyW06r0jf!Y^#|PSmQ(*eQIBP&)dNevNvTk|gw;)@5RjxuKFnW6M>ioMur~b9{8M6OvKC>eT=T-D?pM#V4?1fhiWoKo;IG58;mlBT2rO=mIKmZW5KN*8`y<T?gA8YUwKAs4AfqbMW*h$(6oA|Lbc>@{$0t37*|8=6jZ-L?mv!jCDtcr*NMTrrJ+~HqP%>kD5=|KY$DC{A+23q_if72!OQ*YyREY-=SOySVn@n~vYvK(&HjWL<&A8&|Y2a&O1SP+5#L3TeF~k?iO#xGJZl<xCL(J2SRGrhfe<k3c;d-027Yfscj+{tS@w4YU5{4tCHwsdN4?P95<&i0NppF5wMHN;S&!#)7DuSib(MJ*UDrNQm-O`r1>*gO&nn&NYuY}Br;7iP0uVNrU!+f<l_AN1|LAPvLIUF5&hd;(<Mc%`+{VLIr%&<=av@+oh%k*G^hiXr67j=ot4xCJGk)=aWdTzB;hwBP0vXTCB?yHpRAjejAF%5u3=i4LFz*J&mpS^{%OPQxhVo+{Gm)GH0j0r2~?`B@c(PS^E87IJ5LmjA&mK<8HMm2)gGwAN+7#r_QLZ((L!3}or)I>|?eUg<5qKv!tit4$6chH;<`=k;)gE2_>EY7(q`K>U96F-2BQCc0B(&W!MO3XCbZ)<YffvPV<OYsdmav3j@UXmEeNj9~Xl;j3+sC=r(iBH1dV=&^+aq$+_75EsBNP^MW_v3M!GjAV^6&s^bgrY|yLb&xv$BBwhPHOov(CzdC*b;Ogo4tW9f&vBQr5gaORC^ovPnmy^V3IG6+y<b(Kn?(MV0;BD%Nh)=dG7Kb-h9Qb%?7#JztI0)y{-V7Mp|+ZA6);jeT=8l!#ZdL8WYgMPtZxPr}%B(nC4Q};;#)^t+1qcR&|*0VR>)^1IxO#Oy);b1gp+EtGOa}9kdXxH6AF2r8|k>bBkcLou-pib-L8L6ly_@a0z@maXKZ0PKtKmhr1XY!o)hp5qm1hge_K->`i!7Qa#w^6YCM$#)MjK3aGCg>`L?NM+yQ<#ml=(pW>fZKN28|Z$3*(`a)fuU8MD&&%}~A(b$jh!?|`uBWPgXfc<h2?9V#gDKDrF$+l)M6U?;0A%CK2ZpMaVL;Sc0#_XKrixC$_xm@9e3N*c}^ZqqS<v@w_3@v%q!A;!Mt|T?JUPo*RgRwt+&N+V797(cu|6y2GH$t6bD}D09CLOENBLpM?Ctz6SlBv~r{lh|G&D@8RqyN%|E{;<Z0cg(^J)XxN8tbx60dxg@`SA6c&{2veNh$H?p4A-Oa^FQi-i`6zGV$fK5Ns3C9O!(b`*b`|1+u~d*~9#jB}sMNw^!wD0%v6kr!R((o=WOxOeVDQ<YY$>{fZNbs#9_~$utRc25~ZtshDU=#EYW*R3}%EJ1u{+j+*EwMg)XAH~s>lrf`qDxK_H@a{OMfYi!s(xE?QwJeKmnRf%1)Q($O6J`t@@*)ROEW7E$qKtbXR{S<>P10Rf={AY78jT#^O%YpZnfHNyKe{9nR-Lf6u9su-Yz+&61GFSQ~p<kL*7k|3rX7JCgryk_;fV)iiovtRaj*fxE!n`kLG#R{K&^+jEew0S&so)jxaa<<JClgfx_bV1~&eVaFfiO?9!t)XW(rMBEJ8ZdbXxyTiC@;VqaKV-Zm@%eOWZqJ=)9RlRnBX14r(D5X8@jr*Fb9$MD3*x^oTAdJwsd>DOaTl=R4Omc@e=eG&!&PlREx4lX!nJ|&g)JWb7caoUd;w?jFHst5X&jM?=ucbR-#_{@8NtOuQJZRWC}d!bXGjoI8PEyMhxkw{^@_1>3}<+u4Ips;MWAsq9dyGg~Amm{Cd;v7lX;}G-8df?aafVOD@+@4r{%f&%b_BtkneG-Ss6pT<`<X`@^MnJOZTEUppsfSKSVo4nDZEp;^=2kwYo!q=VcLr}NUfH--p~7@t~q8>n^HTgcembWE>M)_tbA=YU~s#7-kXFTe$kjjnYcRE{kpB^AADicBzRGbgTlyKw!PF1wb{c93+weQO?P2f5{XDp|HDr#jD$1mqE9@8|ifCCRe>QVp-d=~6x_A$>B%u;}kjGU|$iK31GZKN*IjK9LSYWP(Wn6-Vr!xp3f4IZ7PZBaDO6sR)GfWj1n@vgnNTi3k0X(uroDl-L#TaalQkL~&We4ZhqC=Cq8x-6zcGHqnmti-FEbT$h_IE9fw0bHIxR+MW#ZGRxb$LWB2tT|aCEch?ItTdolcc;RE^hPk1xM|YJ%#}kCi2Ux&OG3akxa&9Gjsbm~Qi6X~332T(8$DtM$vW_*J)DFcS%fIFn<bGDCDiX0+>N1WWa%%Q=<EId@NW5bQU+mp8!ykXtp^%Rh*qK(yul4AD2oEYS0>@|0W!~AL+1~2t!4b&KswXXFnMm$Zx<1k4?ZeljMONr&D59J`RCD?jJ%by~VN$6-crIGJlE{Pe_tmA^JtHO$zh)DLXb3|9&g`b@ZMMP|LimCVw2pVLWnpF+NT}8vtnoCI<=<_H?Ae<q09G6dSnRqUM*a4MS8BI$({9IN8f6P@h7;mz2^ap?dRU|4?J22<4x{q9Ue{u-6xRmqJx|o|>dJ*p?)67BGKc2Uub&2{qN7z?-2aVH14=J%CbQx4m+aWkSl9*hX>M`00N&B1ZFa^Vc!Uw!y}H;9($`U7U?x7$oRN6kWVCG<hn%WyP+=0;v;&3xO12E#wIVjWF7;5@u^~}z(Q{boSncU`o|i0lVCZqzLR<1v1|t}jb#g~!rvjulf>}B=@yzgCJ|l&5FoQzZZcN`}s=oBQ*ACNNFhcv=2mVebem+im;z(n>@cqXH)yTj_WR^!DKb2iU#`WNV{SE+X^yfY-2QJVvee=#S+hOq(=VKY9vE9&wF-<L7(*6Gg=*g?XN*!t$nc@#Sp4-btl7Lh3D0=Iq$YwVlvde%i$-Ml;`w{}N<0L)so`7OX2vtn=psXTGhHca@UeV&s0F$ORva3f&LXmj12QEND2mwo$KsgRJjuOwjB8j-|M@gi@v2~(dY3$UPrH~fZhfotGnKlUqvt&t`tzO@VFXGu){NiDCqL_XW8m*qn+oILT87n<eiT$QsE|oQAG?j<$VRtD5*fRwx(M&P$aLe5kfsdm=1Df%Qr1Z9ybI{ZD09?-Q^R88j_0@9`wNX7W^-1nbG{?xAx`?K-xZcGvwPvu-UBzAK3TlTxp+4pT0s}=Zx9p`&aaCQ=QC00Cb+M1E68i;I=IYx(Hz@73lZW@j(Fw@H0eXN77#d>hV0xDQwQrD8X`WK_M<p741){%TaAreRqS6(EQGZ;Oir>517IOA-=e=Mn6aw;bvIT&K{vra)C8Bg?_gssX@H>7Bmfg^3!vhm(#;KmnQVVvpI%;Nydmp0t(1<->&tjkg-~GnlFcyOt_di!ae558CuDFROT0VzopmIv*DAW{wD74$y=9KU(9_{u`FWWgDBkRc+lw?*E199WmHd9zihf-I@arfhrdXE+Fim^}|E*6g?-nOO`wzY<)m85X~X>@??TO0iSA_3kuv9%j2yx)(UW!FYQQYvr}$DK?SJBk07sslw6Y*J61**>u7#Z+NC!o2#9Fql8&Yfs8*a99%)MRQAFAjv@F<(Kc~zuRTL3tIuh(uCs0_i7;9$C%{Jqn3|08XDSu01D990~Z0Y{SZt%ls%YQBv)u^iD{5@u$#Gkd)L7oBV(V}@0|#q_73nP=2H}zcr`+dSCMuAzXot9&`Fs_sDF(Qs~iiQei2AngX#LH(k=-rrG0XLsIYICmu!=B4AbSTL4{OZ!z>*g&xf9qSgd@@`~vp^OJ>_#sUPysDFKN=omFuh-hcDVk-}M0SN>YxEP!{;3xfkFc!C<H0<XQ7y=iZB-SlvCRKk^XqXdxM3-ni$AoVsUuZ%wXv6K4YzWgEs_|ApGTR4TE!SMoHjG|9O*MYXIQS!Aajam(3yNH=F%?7%wln@`rHaHGwg};z!5DZ*85FP<!4)9+2;Z9lrCbN>}Bgp)xz8fkc+r5(k;N2;4733@giU`dwL;y>Ms12N}>i^IGckTc0?fzh4?KZ?ec5m%JpubRkP%kvw%*LtW4uUz<Ud5``f`_PfcX#iM{NA)Fr7pt%|4aX`1oQ&k0__46Md?d7Ml*(mqIgkG0T5;ls{6T5p17Bbg|h@*YY+s~00K2XnEPQSE?|&yvvE#Q?Qt9DSZT1=G$0obT?2IvT$cS>T7WmOw*f%notOeQFRB5LZ{;iPaZXb=V7`8KzIZv8!%bBXKfnM9Oc8iE%UdYmK9PXjzR?@ULb+_VG(}bCmXYOdB+#3Rh1thN-t13>1J8vFp~khY3T*C5rGccD-UQorrM23Y7SrNhH!%i=jErvTG1LYF)s(A0-B-AZse<X=b}M}=;Ark>RWSPMoB`YFq?I`K1Y=q!Nvf)ORZm(NskD(<?>XZf)pK1*eus@~Wh~|D%B3xuUuv9j@rW+1>2|Y*!ILB)uEbH9i`n2rJNJ1vb1^pzFRQevvn-Ed+3@wKL>23NL)~WM`rTkoqmjENHWOr=H}Lg|K`v1s0ZtB*7U2#6m?S`m_z5mJI0<;Yk0wQeF5=Zp;BQ1|f8Zpjkl{|?Kmv;K^bZsML*{dM0@FuTV*_JZ9Y=FDi_@k}MdLH#HF2+$u~sHSVQzzHLMJofYBUm_3Q<13Ll?NYfn{!MEt)R72`zy?E)u~-T&1G9QsZhkXcY1qv0FM`OGm_nbgOAqJ%R8LK}!?T8Ge)zf)iOr{7hrf7W4*_^2<kian9eUm_~k#7;`Fb5fDf`dG(XDYM&%~D>;k9kybY62kU&4r;9928=gDrI2|8<oxFV|WreR|u1J&073s#f(wNqu=dQ_lC3J4REtTp;Evi0j-B4$AfNJ!|SCol&L7lfOONJ%mf-KFgClZik2)d~V_I~f0e9WeIRYvKZeJzc;L47AC4&qMa0hEX!gW@-zEkK7{bZ2<fH|%>(`fvA2A66;p<0YAHhbR0$Z&JxVrjc)nt~K+A<I~9G*c=?wf(jg<X3svPd_6n&K{6_f%=6cJHg&DFN77l#*zhkpRx^yG%W#1~&m{44`qBSQW<t}<&FKg8>k6xOa6c>YD+>K6xWbR_F&;VRoML66pXJr2Ss%*!?v{FxRb2+tZ^utJ9deacx|=3$pIDltY5II5%$=?SgPu$#Rlf8euD)vbBt!RZD@ogPs}&?sDM`j8eB3T$hM(zH5C+nvI7+uuCU=VOz+KlvxmfRhdXTbY0KxR6=M*>LMMLrG58$Ksqp6ryCbJx+;!1DM$yG=YqE~U0r=joly>|kn0l~mQji!NxMnvObGl7F}iO4uiCU=sdW&||83I~&n|Cu;Rx;%iOfq~)xA!*iR+>XV>%=jyZmrh;9z^zPQy1HB>XW@2+fnXwT#QIbuchVu4RcU6i_^pmX%iuqC@v>twRft0r7%(m<s<H{)5wuah`F=h~BZReXF!Vq8tc4R!DcyY%f4;9VK9|y?l)wsKtPU@EXC*e;2T|kulNG-GIgwQoC(q8GG0OVvj9=?}JL?2OzKEnoB1Du9Qb!#m@SmkIMrwW0PTU{7(kH3UMrfpRKK<(EgMjj(w3CQrQu=S}d_JF(aw3UvN?U)r{U>>m86oO?4kr%LMjq^Z^U?PipOp3EKYxdhR0|=AZxVSjzNKH^PUM4xu+Y^Br~8BNJ@-<&8j;LMmAr|x6GA?H6h;d{D~-sPQc9oiCPbvZf9}P96xul@(m`Tv#GO7FpF^ZV)b}=4`4Iv>=Ml;pql-O?Tu_Y;AB=PaI*CI|B#cydUuMWeTtw2GFK`jiqv=x2Prc^TJD}0c4~_1YG$bz5^rpU32Uq#%^q6^Fjmr_%C%xLww#B$Hj&!Z*uj2K3a(c8XEdQy4Ejqe-*?x#vKIZnlP&O2%7xk<{84v6H!7al<GVb)yO*B7Lk&c4KMT1)*%3RBLUFL1Idx2>aS2k627gkl}L}AiMkJ<V>nuFE^=sE`xNZc=WIu+yhdqorrf8~((<`*X{n#ILCVZoD8q<?gLH<N);Z$?%Rkb;83FB~K0kM8sNq;W=AnR*$RG_U~-Y+ynF$0bGF)D%6j#F_{m2_)T)%?Y5W2PP;J6tyBEi75*_fZ4);q1+Bn%V?+SDHXF0N=0=qx8laArWlSW>^6KRNN}z-+ztw_Nixj{OkDv8bW2EhC?HJEmc*p}Np4Mf(Ba%_lN@EOk7nbexf10mlt$t1$PGpPzDc?1+t_s;$|{v>vA~YyZLy(zJP`e1iwmO+_i8j6<{vG7WBRMc{f{*a_qSUM71*1<`qAoa!}D#{2z^2-r~Nr$v-FHJJ{tM?BB}KFD&|=jH!cku7vm&angG|OsOLcF0T-$_5UNgMK?O_WP-ulHoaVQ1<hQW$yTwuPikK+X0trt#e$k<0>F<^};hX<6O7E7jLg)9?onBjPm{>VtDp++5>+$Z{o>&sg!|^$Z39!aRqtR$InT&-+qlwg8y2X2M;qhHM1Yo_8(fLz1|4|?D!<k_LJ!-(4FV??=E)l{=X}TjAuFARv6&hB!lqd=XqTIB)yN<0J<NuxhqGMmM8NtB7pba`%-OIe7HM})kh+kAHBFA&E2FT<Psgnp>3*G1AMx4u8P{HemIr7h+L-Rj`pU-EqNH`3u+rd?+EBF7NWA3lIpYA+{(JJd4#>S1L^K|>dkRZGmu^(!5Ri$gN+I;uY;^K{-SJh7UaNZn6q`poXe>K0@fMIRjx~F1(&RBY@sOGAemt5Ukb(mCj7_W_1abu#n0r^!muR`x4;|#kncJDMgUW+n`tLocyYu{z4GE4x~Vv=kO%Ab#Cy8=}%!;LR%UNhRdeJ4*j+tg59Y~!a4l*xdsMUtyI9k%DKF;*chUS`<dtTHA@<Jfp+WI&iX7_-Y*Ep#&<O#~22&CMVSF5OPW^HwU+l~}Yo)URW@9hbj@u_e-ITmy;9gbNH07Z@I>hy(ZjF6U=ZNuB$2?iK#s-3SN@G?X_hcYr+>aPnd_0vI&>5P3GTm<0USBSG~%U&aW1GM|OXI?jjO3uKuJC|r(y6|hHWO)jPUj#RIY!dmBi@xj6<p&#qS@{Da5&KZ#s_~3*c)5K6R#{U2x){hd!{y6wiXilNIgf*+v(W@7>>z(QF%WBB}s&e^meja&!Y0clAhJ9@LY(hp+X<C##*+cPl9M&-lq2>uaS_^SLOw_K3Cyt(=U!p!ZRxr-_-!6QvXSI}`Bxy8F(P%V}!eu_1MTC<DR|lbB?SustB&KWrX%5klG%^?xGCG&ez)48@sH<AjRNS=5#LLvrFE4ujJ)Tb0=}a7U%vl@OO%|#5f=mU8y4O|o<*eJm&`C5{?&ZwZoC*@1-fZq>L`mQPO<8~dO%=cZ5DxHg+aW^T$OP(6Xo(KzUe@pcN7A{Rk^6i}Ez-lbYpt_dxLP>M>GQQy5ooP<di&&j=%)7pLPXNhGdLi&cL||TEmDOIGRn~3-|7qC@vOOF_|tC-F<R{WNFh^>FJt4V6(%793%R8A%?Mm$jPPj>SJsn)Vq!QnUx1Y+LON^zU7S3EwN@7sJ4gGb-=HZ3M21fugZaegF2&M?))*Pq`YVi$4L5PB<1}-Rb3D|HLPXInP_(FHGc)F`BU~B^C^$M+6*ij&BI2N^P>3ox6ICcE`s0IR^LT7zjm5`}mACi+#Q-#5C>`}^rwFm$Ty*=eQBW_whtnqNOizM3pw4Xd-&50T&7S+K)5QTO;7y;_wFc_w^f(XK>d`^#xB<(Ki$Ny$gmzURXX)4LUG{IiVM0QWzKCfJ7Ks)_=Tc>nDvX`JqfzX8Ew!h|<CzXV2=UCHm*d99auOmkr=7%xh&;GglF&)4f&Ef(mC=Ldi{>h+3EE61^Whh*h-W{i^q<D~Rlan8(M673?N8}$tE5muNoRx*%1U2$q;9!#)maaU)feg>`yInH>pT;++PEyl-?3#2)ljH%?T-$vPnZy|U96-yx~TyGAV{-N0303@NyPDJFcL}QIM1{ne|2%}=2doI=~jW*FZrfNHxQp>Qdy2`%YVX)@!*-;m7T>V%6J6!tSq_21VR>t#IT;6>h+<xM)j2_N}-@7RdCqzH+BaJq4cW{(?e<I4R+GY041H;h@aPHW3F->aiDznvOwnR9(%feA2$8hywDQWg?U>0Mi?y2)lb6C%D6H|<DM8In^R#niVf>Ao<7$D&8EVCoN+C*GwyuTF1J;z@t*~3SA}8aNk<iKcuPxo<fPAe8Ci*bPsLisllhYJ9Q(9Y&W65~u)3sN3KTfM+#nEK!hLCZ_GiDm&e?EgG7xuEP3(w$jt+~Mjm!~yt9%qYnKYtxo1v#L_eopJcA#jk&V59P2wOwWB?RPxYqhc8P<z21dOg9T4{hYro0TdJE)NdEqR^v7tMUlP%^}ud{^GGTH0TqKO^TJtDyST+BFh#yr7jiGeG3De8YAdJO;5o!BSKgCpatMh_ge~yaWD=n0D$+=#%#k8(Af+`K=$m&Z)4{G1&a|JLk7z=w_hcLo&~~w*JWMyv;B+snNGLQ=3MHp4z}UZTA#o6%500KJ4KhgO97z43WIAMol(r@GN}f`2P~^Ff<*?T{nZ80)Ef5BTmHi=ZF<V^p~RV6eOKKc-D8|V#DFnBfsR<)yBn^37;l`U7<Q*NeLk(ej(+RW8_JlnS;qq0In9tYWI4b>LOoP?a7ToCXCV>01!}rg%Jkr+RTV;bh)2;nSpms@nUVq9I-NtEQe6rhQgna*Lcf5lXIw(M@GJ%U6ARK!yM%Q0ip(XXOH?ML%WWp4i>m*7dy?OQENf<>qrEK(Mif&>eQ7<6L|qIS5^a@keWawk9CF%n#9=<nb<3JIGU@zqvBPd&=&B9H`=yY#GM8POz1N3CIuR%pm8`R+;M$QRMw;Dv^I%F<FL7m58!AIUa{cHQSzxM7>RN8UXK*d0yuC7B<K1SFBy`67xb`-ZAsvK)X%r@6|78HFrU?3avA(3j>pnO~i(B92gM?Yls4-GJhCKxDEP^t`PI<k_%=j-MsnN31Pr%+uKPoqz_#Y{e)F2Jc#-Lu$gS~t&Fd9*v)Or~^2hZWAnGGm%jW_^*bgm%kwlH;sC?O?2WNx+BP0nR$(vC*WFRWG<N+VlND!x@afHfI3mG=ep@QB|xqVMQ=1Mc}&!0gSQ0R034l~h3x9hy_allH{yqoruJe!cgz7N5LToYn3;^gA>XqvcL=-h8t)pyQ6^w9v$=a9vtA>8p9@&ps3SZ5Y+R&pIn&B-BUAi@)!~=N)OO!8DHSqZT7-u+8h~$f7gA2Wkg$3ur=Whiq++i&J~iqL$nWJXbk!qA}#aqOJ@myJB`x@A*ChzPNF9{liM3YcUW<Ni>lw<9-k`5FVVWPr`ah_=3#6AzY{7MhNhW#7TPRW|3J>$H*Fj$Epqx-2rw1I0bL-N@HE+qaovE&qNK@M)@n$F-2>!1H@KrGE|a#CU<(MQ0yBzWoj4@hgqtSz$`$bP=)p_D**EGP}D`oY*;)P=6D;H=MonT3x?flBPeVVC~<v*h_trxeLT6<(9*yku3u7ZbmtIXP|Ry*ycm^oC;+Gl1fJX=gpfQ&dck|d(?%UJzY#{g9K_e%0o9Yy1HRqv^{QdM)=Dv9%<BAGWn55;gv4^I{zg($=Ip7^Lv*u|oXJ&Wt74Er*sypvG*|-GvMv*B2grvm<m?SnkjRV)gy{rA#iG9b>y>Aw^JJm>_QSlDo4eS!WS_8f%W-(IxTN97UXW%YlOsF@sZn+9wDKj<YxheaEAD<E5kXD^_pGL3Cu7qeydD|E&x>^d(U!e{Rj{OpcXYqYu?UQOaleiniMpjE88i1=<OPcmI?2Fu)(e+i-N(p0et_i28GliG`3pie%#ZFBP*Ze;Up!uKhsaKZmOw!t=pJ`BM7k}qBH@B%;%RG*--GCb155r0+}QjHE<tQ(=P0$X>z}i;!p+Q|&5e5_rx|eTz0(0TFge-#G@LoZSD3@ti#D(8&5l`E%K{BYXk{fDVq_bgQZH9CZ*jDJ!9##gF|w2&+Vg@6=#ZtM-6<_qvxb$RE8(A1=*qV;0!V3_b$yNjzFO09Eur6o@s`w@YV%{p<Pe5TS5=+cJvJS645WR98A|Chlj^1*m9fbbM`n1I1&_i8YkT1i;SWZmQtg{OWw1YM&e$I=sA!TbG9fU?t_ugk&DI~yitn0|GH8867u`Mglu=CM9fm?C?ekm9ek)NoonA~O#=`3{3{{2_y22A0k$u?gRyb1tMj6f^%IFw{{?OSRjuv>kqo`VXZt@JWWN1eM<R?y0$x&3p%_5{DEM6<uAN+ySe^_TK1!K6UK0yHB-y~{7)vZ%HC>>jAC?<5=0M&iK*Aa3P$)bE?i)!1dX{Y+*Dc@XPRlOnzI9bsvH*=&mh_Bx)&H-0F_ixVo{S6jyf}iAA#eJ=Hx_|d@1t;q=Bww?Gz{vzj<#KQmaM0jRrGbvS)!@1h@G`%&gh!W11AG62X<N9GNyj1swfW@gQ&`>(te&qfds)>Cm&=K&$OFgnZo~HK(uMY8V$S#DBwP`=8F3ct2X>tOyfvKMY*}MRipE?tfGs!8?*a%A`i5j4A;HKSbE#MQg9<3tXv`bN<8uRLr4PG!{nEb5O;Nnafun^cO8%vbSg8C76B6m|72t1=b_ORj%LCFCt=O{uMtdjf6YPrdJD+K{sXszO!-^sNNEys=_WVMvHoUY9a9((AHC+QK=)-rLo5T{PAW0zd{FtPZ)k9*~X9Q#%{)T?gfo|5k)F*0x#X6>0V=!)s%||@=k5**KD|=!B`p{7H;0!BjUJlB5vz)MbW>1fZMU35?QNI~DjXX>!z$t}L3faeWHqOj${K^c-h#0E#=1355=|)vg+Ue#<0LcYZlw6z_X3yNYp7JIILzBqn>ube=ODo-|v{LZIBIG^)6b$*9({xIo&S!7?^RdpY>DHk&geX)~#DYDLi3<LDBd2T75LYmNun7l7tRJxn^m$Cuxj}k^Cf+wkjPKE6WU*M}8F7A@gIS~KZvS3Z8xi0orqd<>=cy8J(y2cvY@;g>hP!6o6@~$b)&uBD=m>pbQp$20<}`e6CGirlxE~d=b~p!Cl+E*8q0P3bcu9CD0Y+*>O`szRqz8sA;j30F7f2drQ0LK*{+FiJKP*Ut+vXqbU&iKjXRSAIyijS0#NDCXI_lOt$;1zU^mKYt3lfm*OjG4hGJSy3R45A`?JBS*EPgGOlO~Hf9f!ls`HvOSV#rAP+m-Qmbglm35&#V68f2J+g)xfR779Emd50}=jQTER^&B+Z4!U{j(2#*!AS>HBSIJJiAQH{;^3O8ID1bN<INn0r9$}`a=RtV1A$(@mgH;393_IaPrgVfB1+pVDNHJoc)VWIguyul-Mfyq0K-rqZEXPO3z3s}u`U2NIBU8UXGGy(%*YQ_x!`mc$*I=>8S&&gEDYw1_c_1Dlza2<o$Kd5!r>EDP767YctOahoq)FbWsG=cA9pcq{yq!|6(E!dkz@UB{nM=KklTy-IX~f_n9q9xS`evP?3K6o6o=JUB`0bvNK5q>)Nv5)D07-D6$d2mMw~_+<I~}4LIA5L`RR1%-i2dZV3|)aLz33&EBCm+{g8%}K?P<RTu#hYe@)mh<<93hWmvlTN<|!tR-8&;KL9T2}){v&)y=Ie1on;f9aEiiUpuNHz4LxdR!90Wc^U$S3HWI4~oa>DtMY4L_RKz`x_}z10FGgmvQiN)p1VWfJl%q<P`6_am6%#ZRX(az^wz%^6o|Qm=Gl~f7#d|?+U;+FFat}(Bw@Ea(nS@ZZ_q4<^J$8+B53|V;+AO)S?KlXZUhlsr(AMHk7;i#dXvfo76^-!9-!Q6yb0=lqTT@y1$?TQ#1BL!J=;fx{v^GwuJhTmrDFi2=vvDmL630d7!OJeq`b==?wS}{5N*-df1EKs}w}4Bt-b@3mO|e3#yUVI8Q3`6PFtaH9lv&KAhR^C24Mb<=g^JKR&E0MF%SMg#H(eX01+d6d21mF^uiHVd0V{)6fecVhAV(1OEXnQ7Z6d8^A8y|ia@_ACAbaD}0aESXBMOo!rXV1OprS&tYWG{~#WN#wVdmJkjm~`lI`+SvVaohM<64-?;|XAV4gZyy5?l+j3TS$$df4oaBadY|&04$|2z%&A|Gw&)gt!HD=@cc%4Pj21t*aGrm~vtC<L*)6#XavNfKE%w_7ubV<fRI_1Ve*oTjLGOhoLo5sb@sR4*HD=S3r3kpho6JwL-iECp9+7x-cTx`f5<fV*sRs3C(}<rUPTMqa<eb()Kp!(?cH?aaBLu3HDzy>_6a*52V!Y_$1+Ewx5VWitF?uy-gTNvb5=kY1YHm$8_n=I}oHw(K6De8aKL%TMqV?KwUXW6-a<lx|(;Bw+eDB@AQrvVSuGJ(tCF_WsdwvvYRrt1)#25PXsYC9X(FXlXz8Nh3VRa1eXmm5D4Z!7V-;8Z!wU|s;}8|h+=~pAv*z9H#)41>RpDu-L$*XJ0P}8phoXz$KuSA3m<`~&Y{dG<W2<1K|-jbBvNrKzrW~(ssj?OK=wCN;<z?~X<8VOZ=Tx4#LiHKicpCRk8^4&*H{tLh2S?OZx@Iicw}?$aw=gb*(w(A$cc>>;&eFKldeYNgIY2ROdQb<b}AxOg_YCr>)Bg#1XE+^9VhJW!l1HK;o_0)(e}TyTZFv`aOze5j^W@<WO2!39XYF-V3(ZuD4p!jk#1V8IAfWGsdt)Y+BQZ<BMmdF&-w<+slGud(<sZxVW;F*`Dz1ydnSx$9!yHo)E;)RNTgu}TB-uFLwP{3#RkG8abVnNs2h@p`YX_gdwc(@Ap&CuCz^Rv7IobjeJ|`;wJtWGc53*T)ln-zf2AZcWbDq$gX?NSL&k+iXZU~c^V}9G!46RAOcj-UdD|qd(y6hh6r^MWer%{h4L>Uql-9#P+F8g-HfK9)?`NQAP;txF8GKpkC3vg8i(9hB%D|;=-PvSeB-Zb7inWWxk=T*)T+p2HH(O5fVt~A_58ky>_ps}<Jx+R9bkzQyjx#<D9V_GBe$75VcEhA_UNJvrgWE+`@u=<3I4y=g<7$e@ZOX$wjgCkm9Nq-$8*|Ym0Q!E6*~$WJ>!O1#X(`8sCXmcj9(*(q+bN>3Q|L&!ocbI}X569xMVDbT`tsK1PIGN;@j$*d7PzKwfeYy1Dg!IyQE;?^8976qm)-+*8;>j|{~W=c7lUJi5$8z^Zt2a)X}kU3(IkM$>!cg4CpRAJIvFV0d))IIX}=EOBT7#Po!q>!#s81dslrPiy&M2lWp0nn0uJcmOb6V;4>{d37^z*8#%cA+${W-D=nX;x<l7|`F}Dx%*V>LFYZUGw6QRK$AtCIy#FOO?b80L>dv*elxShq2s+Ufux&M8;Tn;jKrQBU8(C~@lf1@9d*E@Z6t3ff_U9nv*_l}^k$);8Ar_i><ec8AZyJZ$xM$icP<ZKFU@gzAa<U1Vi54W0NNio{W*eSdKT*cc%r$MW#=M+d@9y6ueq6I3Q#y`(mQ(>0m{1p8KXiCn}1CM?EbNKZp;?i)|K$G+Fh9iv|b}*wD&<s7{RZkz#1--Jejy?0H2UB9Xh(?I+2&I96T3|jem7qrFwsk(TKkyKZo+v_O%#R+ywpqcWwrhmt9Bs{vP|{AF-l4)8z$8}|yg(f@9A6#Xj9R6$p$*>!f4xQvb*y>7Mv-oL2&o$CuUnc|KO7ymMNNxRVBC^+7aC11Au(rGMvxm`%Xo|0fslz;$|s~RoUa@whJn)OtXIM6T)At+M^yFAeb%Mr=y$BoOM_-Z5yk0gtRdFiv85!~J{1_SNtO<r--JD0cm|Pyv0<DqA72F%5uj2<1y1-%HZF93KZFaBkMq$)cyB+iOCc9RrZr)D)S-v!YK3WV>)-G3GI|;Wfx2M_ZGEM`e-&;td@E<|^MCenu5cK~=pr@5#PZtgZvWL3Zl%+SL0iRFw0nZfSBQq|44%R~;P)Z?V!-sn2HS2%oxT&_`t!TeI0dZ{rt$lwG>?%A^rmFDNj$Y4_`vq!vaBe2NH!q&j-y-Vt(*%^cfDl3F0bHEc{0|watrh;U;_?=nmGUnhf+L0R*O#|w91y8O~j2$XME5iX9;-^(gwuZpLA5IuThbw1`*|!4fEGNTw-D-O+(-8)jb%mBlKR4R{K>RRk5cjKBIC6`N8cGME*+Xcej?3Gbow_)l692YUS|70mh`UbSEK$K;{9cE=YamNQwk2BRLj_yTl=@QgoF5NWHB?B|4BAl(n+0=;{DJKo=6jl<<2;VGuOU;GSeO9;!bl#kf0nlwe0BOsNAhWF(s0O4L?wnOP66Oc9;4sw_DD4(?gXglWkDLGf80{^C&PT;_<ZX&J*1Qy^BOL^_=ev5<Vu_kH|ZOcT`}_q`;0p?gStwPTT39^PqrIsRK=`jYkbOBWH&=yKw9ZZG~!=ErpS+$%Ljxkp5Be>WE;Xd$ximF<$Q7ot;7VKXoxUphiWP+q6q4C4@52z)lCj)%eJC<de@ll7Ls%?b~dE3^a0yRfD@hfa|xh@2Nx%7v2#RiR@fK@axu@OsPB5Llbh%F#Ng@^k+?H7#~=M1-X<id~ZJ%ZNxp6<~UdRJydxD+rmr=@2qtuRu?+#5bFwDeUGV!mQZ--O5;HXydWuVoW~ByE!eTxS+g{-rxmjJjoK0{JuC&@4G303V5Z2!S+Tl;g#k^d_7#qDt|y&zRwJ!i{SBp*}rZ!dJO%Zd@eLjD}>IX1t(!WYH6XGuqBxp%zDS2bG#Hw-C1E*Y?IiQ)v&b2!%WINe{WPKF}Lbc@gHd+0Ywo!e-|C^j;RZCBZn1RF*PnQ-g`02e5h3CKhZ96+Z_puUJme{RrqjiAn<dq&rcRmvu}il=A(G3)g2eoG(ykCT*%Aw6No*5fR+1reVM}6Ad}cyQFJ}h%|Mlc?Ia)(#U53wl49g{Tg9RAOgOVnp&=u^wgI4n&0Ab!nxAB9Hxt_{1z8?EQma5xR|L^g3ZXltx+8$XK2j3>5FeD;t22KK&bxbScv7tdh)SF{nkW;h3gTtdCZ>&-GKEMMF}_Cag)w7_-C#ztDbmcM+jdQ6#)<1Mi|cP$Ekz`yt2`D=NF&H}AY<VQw+Kld0vb#a&RUly5<QWD4Nz>+TVsP1@5@()u(-Vy4AtQ{c<qD%@JxwibGaaXpmD7u_Z0opyF10?9<;hYa<+dEqH(=uY0!|O>q!T=*y8OFnPsz=T@faJar?KKUpqjGa|e+)rbP}X&P5QABCbz`s1@nU`)=n*44#@HiIUm{6)`s{ns?ohUvfD<NJI72kXxv8Wr8kVWA<Yz==&~vXZJ;u*rmgf%G(<Dq^I6}r=Z_`SL?;T1s-23VC@V5uTK8@AxpNdR|MGY+D4!dzreZCa!~!Nt3+7+n@P1ezkP6Gj_1NAfXZKl9BWS%cNB*{c$=p?fNS(+5&}vM*$L6D+0;1>y~!NI{4p}3I_JGKSMh-E{1t#SObMH6dfne9$EVEt`^?AFUJvXX9}4!4<5b3$0fadiGo$tl$7Ys8peUq_KU_4Tyyxx-LlW0Q%flSsv|&3$oe|on4YX-7{uzfI%jb8=&W+YVtwy?cVJFNvi9aq@bOx$0Is?r^bsg#KV>;@9AeHp1G<5GbPm6Et64FN6r-+dr>uhCK0avUzE6As%HkoiGbQb39v2cif2gqsqajAD|S+^Q@yX6>=N;^CAo;s@>I`^R@Pjo}-Jg85yfHhZl0bf}HHs0H}Mz>)B+3P>VPT{c2x{AMKo8nnhF5VJ<G}a{CmuIBMvQr{2-1W!wl)k?$9<p-v9w61z*s?BhBbAz6wvwLy*?R{zxo^Ywy}yA7lWn?OrM<B;qm=PG70pF1nvR0e<al5!FI||tDg6t*kyre=Mf>NC7hMa1;@OdEsw10q$EZAR^Z}Jirw9oVo;;|1fo^hS5uT>bKYK4JQL5rLCcU0OFHc_Dqj`s|kfL-<tG(=&hL3zjE)J9Lj#&Y}qZ|awWY;@Q48n-M=#(_xWeDE|XKqgg7Jg?tpE8dwQ2clR?|4c&VDV8@k-g_r9eG*l((~TlWiDz>I*-hqng=h*oeH-QyyF3SHl!sl2+QOU*P>M}7ShK6yOVTGTWtKh)@(u=Oll>-5*lpcm2gCnT{%6Ouhm}8nL-l%hecziKh&ssD3m|CBHg`bZk!>Yoe5h&Ou-f-Z(xKPj+o{B$8D2jxvb-BNYv>>i?vA~=Ss)_jJ3&OkqMKFE4<>*)u^Y7ngTN%;+d#!zbi#PxjynHShKLPO|+i030IPGp|Wg8Ol$5z)1gTxOp8)83X5a~m~U!(BK`w$zD$j^UC%i<>jFn!pI$#}89*KPq>2l&k-bY^T!oudqD7%IEB)b}tOub@(cpH>S&1;A)!v11pmfl-unNZFU3I{oD-Fb{`lF60r~#@f2K^L$6p)n$*aaa|QPw0R={s`>vwu8`78-^H{}jC;=Ldl2J1KJ;Q_xb824Z~8NF{A1hJE`ajYb5dfg5F@Vc9V>RBx1&OQ{eje6Jb$4K(DqNE_Z}$BK_EL{V;VUacNPsf>BUQ3BZeDdXExLwgYy4<}t)!+#I7TLJPf*d%xxz60lpv0Vml1^U&VP9>aW1IjokK=Hzk(*v~*6Koyj5F$Hx@*GFcp^9h?w9<uZ^Z}*54>dcR$6%>(KcLq10ijXCU0mT*5&GnyREg!`EygfoBzdTh1&us>T{>$1!-%u;cQB%E((~UmGlE<j^NN$@_7)1@-me}BVbwLR0&hHT|BDN8sSt(yf%L9XVq{QGoSs2RCQ_vA34?A$h1&n&>rX1>miZ3`B=|ymf^@BizFbBtopwY&NXx95xcuZb`DAGhH6q+Eyp|F4n#heS-SQ7h+!YHP4v+Gx6_UaPSj69~PHO3o0KT)k{#1*hNt9iMy-T&4I70w^U&sL&q`JI{8v;;fyp-|BVK1-lh_D{>3WF8c62joKKcgP3FFX~Tc?V&7_~d9D;LJe?D09*0PQA|xVKK3Zt0}rSQ{ry}xDnu`>PC?i-gS*;W3B*1z`z)!+r_1BeJ5e1f6@At9jy?Bxt>-98h;A@F&X@~DfbP@Jh{VHigv@H8^h7^7#>(hVTbpTzS#UJJhj{6Z`1vFg|nrBO~W%$*rkkv!{6<1PE7mv-?y%>fTk~H>`orj7ZO3(?R5Y~&L>Yo9^QFs_v$ks3s6);K*1kMWf9I&UenXp(X>son>PH26c|3p5*$|xU0y0vqVzO6ZjHC3!69wbv~Id#v%awC`>|2ea;u;$SuaMR?tEo80dB?2MZtJ&a@_du$8CV!W=Xixvf<Xymp&KAUTO~B_ibXz>JIGgbedv)aw`?F4gPj$R<nR9YX)Le@a$Ns+v1=rd2dkKAhpNcqZ}{^^I;7ZJN-aeUxa{oFXJucRZlLM<<Ri?WekTPC$lCv<EnNzMHVk-cPp&i`e91Wbc+Y6&6Fk!%<0_N8f-p~&mNh+%Q_LxHe+l&OjGh6LFGJ75#Ne9^Kg5h%Qz}th93dlc;x|AJ@Lg(_Gge7@u}uhlr2I^emX<Xm@IJU{%C!*Y5EW6TVQ1;5OK_DdZJEMn1C|!c1maNm6UoI+wFwx@{#$7qUgS&2WwY2nyk=mP*5Bs`w1j~8aD5shbm|H6u?9so;-lyI;M;8ue4W?O=os1sPG;Va#E-{GPfonPjI(~tQ2W&FtV^{8xS|%7aW|asmYG-V=FG7i+&&*iRc1Pn>$aC9o;4#ei>u_?lU5A&DlrZv9~vWt{a>sjP@AhQKsrLPT5h$lhYIzd|ypOklCR9gl94!iMG8Cgb-DL*dgWooxNZ$I?iYGK;91H_~x;Ac?5RU7Z8&+Y)Iga=7q7-6$<>pP0zW8JsG)}q|lJqEk;lPke+3tAgPi-C_FC>@3+M$NmX-xi%%b&Ce-+lpTLo*A<b?bS<5^?`BN`EnM(sw=eoq<V&hnM0$cZzEy*&0n`3iMfv%{1?Z(XlaBL8zI@7Ud;{X{lI13d(BCKlM(R8Q3^8`1Tj7$97tVu8(E#&*(mI*|U8MRC$hc-lpEjltJHyoD7F$h!`97@BQgbGNMO?%uU@tO%>xv=m*K#&#LwiLblD>>1};gO%SY6=q^RtAuSG090<6Nr;F9Mp2hm=8G=$R#1db8l>kV-5JCGOL6XBYM$>tx^8|2n&8>a}~oH<}6@AZuA+meswuZeT--qjchjr>=^rBe5{3=N)h448#`q;IBhhe#a>UVR$b~ERJF7OsmATh7qOb4D|s%V;KaM2_#itJ6Ns4a_H&N;T)XWX8El9{6#35~GGEz`K$>0zkYLD0>_lL=auP|PHjHYcnfrV&BzPH2?dGLSd;RkD;RuTNkuc<~LpnQ4AvK~J21|m(`#WGmByf$ZxGZT4IQON~z1OLidHkMu`>=$s%Y}6S5Gx631!n{R4+EvSIELlKYN#xlf%%G1kA@KD9OJ1oIDvrwCG8_wW7Djh>ZXxDxi+wTH_@F$^fX|w=83_6W^q&93Z%XycOhawqR92ZLA)3zkI}0tt<rn20Z&}lu%uKJN(VfVe8ph=dIu$JdgA}Ky!FFnSY`oK{I2zh3^zHauV}>()uSfMI_9xPk62uQ5FwP#P;vXBvVlQG6#;NXGl~hQ#C35Y7ZFGi=TX$%OP(yAkytefbBuGcTo~9JBTC01hqNVj?+@VA3;9RK2Kb@}*({UDEui97E7BeaquKdFN;NALNT0P4)zr65103}eW;%<d5{W`-;AWIG>bLy~US>J$30xgfrJ3-x8PWZhPB3^SxQ-mRQKP69m@&$SH`lZ(Kwo@C_K|eRO*KyhxE|PS2dg>K&|!bbW_Z2~{%~~~CeavLrw)l{s93vCHlXFp${n!CcA<`A2)Sv-shXkKv!de>*G;nLik=4jLT)fjdQtvzsd_L!BPXePlb97D2-lI#XryvVV&XYmGU@2haa4V3SY;k+1s;jUfqSu7=UUxWy=9ZbZNRQ{TPsFj1*`5omn=FiXQ6bP2SCYj1Q*>SRG%*k6^vZT04IB|lLveJCzFQ#!a~#F4LV<$pcRY!dd?*aS+E<fpAqlPxnYplZQZ0eYbRBFqqPtO*Pf!~qj*Ee_f=exbrluqYu6wfACO|>8R8MXBJnDD0Oi$%eHgiQEMwtBGx~S3n-(6BwC<-IVpkcZd1z~Qj?ut5nbabQvjjfSEsEeJMOJfM%m1_t(u9(I!j#0ys3$A~;V*u5U#DZ7=i9~W&B53E=9+_80wP1p`P=RMU~U)-gO_v}=}TX}Oj!p5T9$}ox*5%@0n6Ln;vr{*c*Y|GWnWD-vciBiH~8Gr5CT0tBrj(p&;dAgV6t$h(v>P7v7?1d^gSpIdVICx39BNd>_-zULfQQ{VpqM`5i0fK9py%3RRc2jQd+IsHid6RH|{Uy7-PR0SSdw{Upj0$ayX%urm&jA{y<4B<ZeYt#Mn>?6oQjf!Y^rnMW|!lyyq(Ab7~du<+@ull;HGe84UA<&ogQT)g6c^FfFIKWrY8f6&G?flSu9>7vzY89hA&H+cs_F!5p%<c#DaWA)!Y)vU+q)O?r0GL6ywkH&~*P8~|OQJ*LZ}Vp~9*>#;<loF_0kS(7)@3l624Pgs%|a~bZrq}ya-*v0We?Wkk)1NZ<&0s}4sBc&5w;oQq_VNOyr4BLDTBPLA2Hc2(K#VI8yohxDbCXBLn6Jf@wP6k;>I%dZl&B~(@8OkF-WE4Hmia$`?W&3EYyn>ae`;Pqt8TjkPsRsRN4E`xxTJ2*HGtAl19vm1kdnqp4L5hbl80JG^(HfS>drhFHRMx|S{l9jB-yzJ4Olp7>8d$G9d+32R@q@565@k}4BcKtCNNkt697SlutHGi%>asl-8p5?C=y+Swzc_aMpzoC#QPr9%=AMvTgq%V42*(y71j7qX5e@&f4)$A(<qCI#!A~Ej%b=yU+tW#T9%9{-MA|qR#GZ`-NFEs3!-|(qjN3S_)Kp^aLH*LU)+1Q`4M=)KIR5BZX9$ji(v9RCPUqir;xBBssdv~tgN53cGr5V2-%ZK4%J0oONvCEhKt!x%j{a+7nE(e=KmRBwS94)8)<JE$iC73{yaFZYj2se-5JTOj(_6J3H;8q9_Z~R4TR`_s3vO%vUngv%oJu!oX_w;vi`qgu$OMpyD$SxTL0}#>m1Yo_BD}F#R;-Q&8}j@d@b%3)FW%ruoXedyYh}A}9DpY;W(|{iawQ%YzCv8t8P&<Uz+8r@U2b`6TPG1+M@oxCNa{LR5WgwM(Qk`A7(Tow^@8qbDWLAMCxz3D-Rgd*fn7i3g6m{#Vh}l-YB%J{t!;GW60Xqw;>%6=9X}IU2p7qxGJ=JWGW3!qOr;lBi;dfk#sNY!#u==2XP-nS<8?5r=%>HD?oFDQC4TVoq1IY8{=jsSsy??8v>g&b1p5Ac0WmHQHKhkYG;_-m0mDJ<k}?{;Cw{RUf*Ht7YS7q*k7wQ3l|>U>2_oV<g72@-8r>cDwqd6}eeoK&$NQDkS%zrmhJE$9#d`Ho{(p-`h-ajC5L#V!s|jk#-!e*D8Wicr@SeleavIOd8_yyv9S|{DN{>EJXVuUCMZwQO>;vL@H34|LpIN**17wIY<&yW1moYvrkVUY<G>LK$*6w}%WUI9Cujn?^<1DFag&PO}9%WR<L%q9Z1U=Jc@LdS+*(Bw_wH3f=1yG*xMQKb(1rfSx8MH0y+QVqeiHf-cvTSZXTvQ`-ZKctqnKciE_=5RqunZK*79#r+PQ+_GVQBiMyoQt)*Ol2bhm#SCPCm)iO-Bk@2kafnjaHF22u4@$nCvD1!mkG@&2+<ov=0~nC_=pzc&qkcW2t6~i={8?3s}|3ow~|$P(ajn0VsRZ-|CYR#PPOim>HSKCSvI*HXS3ucU17sR0F6M3gQ@bbLBA**o%_gFBM*+sD3<{{yk9{wZ?RxJ!Q*xF=MvdMisil(OD3II(}k36$(2?CbBFZAr4YsB~%{9=~+49#1KzV$JH9(u8Dq81&_!1Q3`WD)N;v8h_RJ0n#@!4@aiCin>*1m!SGUe*u%0-B)egX4c@n%W*M`GqOl=J<|YE6;|oKf8sZSyga&cZa=_>eaev{`kfQ?mxnG~+;}tiWJRSsc2AeST05j{%VrN3CT{fyD7dxleI$>oGY|r2QKK$4Q<a<*RYJdfM@?R=nn(nL_FwEGAO&q>4YbKB%4|PTmk;uaR&RFJu3`RmP@#QXqL#Y}B%x`SByDQN4Zb*!S+;Fv<J#7994BmZsYZYS;T{XF?vO;=Uy7%QzT<HpFnRUcV%MFF*6+LEM{FjUq8*(37HJ4UJ%UnZ!Fs#XkG}4Z4*)qE|6rz|)#;j3m)dFZ~(ry*^9Y3f*m)Z^FRN>^!c%nu}hdYF9axrbB7B_bzlEE9hIDoNfj(T=*Qu!Yo;NPq!g<A}yq)$h=J+NLzf*dv*TYQx6tBVa7>qj^H_Tj*hh$%aZ41ox3Lu-1jY)Jfzk2!?gwL&YjbcINZ?RG1@(Uctgu|rDo-m!Jh7vBGKb<VUbNbFSA-{C@x6~r@TfdwrgvY^ZHI(Q92e?yRX3V6wi5CG1*OO>f(<2p$^2Wr5nqhYFpBWa<8btg`|q;1@RBD_GBAV~>?@8jX;)dU=e#2$T{!%fuqks`9kP^boa=vlrX+QA#lO7P^vet)%qJ<R_MerSQZ;+vw_b|t3uYsQ!ccr~RpJEzr<BSHHiE#gHVY-6-T*s`0hE`;hpiZEpenp+$M>tgeo%8`slbTa%UmtBOuStYRO&Zo<13kB*{h2`6|(AOANQw)Eg#;K7|4FX__srzvMIDS<rK5TzXoeO_Wo|~F5$DO{AfQ5rFw4~rkNjR)@W!V;OEUfCIt6-3GXeu<#Xmo4EH@MgFjclH2Fk?=ShhK_u@l(patE7>#K0@}u`(VrJ3cv?SCS`#of^H0i{<HsDc9d?5!|t>ET3(|3(o^g{AhkG~EG7q%?8ROFDw{tEh`yIIcIt%|EnWdR9I5Fwshabuc@W>BtI`kXfbgEK*|>;>ozdQW1E0Y=kTHDUAmWb25WaHdNXOL#J~{^z<Yi4Qr5E=(t8^7_!{ct_x9DlUSGZ_6P%2q}L*b?Ci-K@A?d<Oit8%==-kj`g_*>UwjgIc;>SqGA8TJ7K`R!*-tUr%<TZYEHEk~YR53GmbXE)LW0aLpVhTxHIe~%ihu$|_ceOeR<k;c~~wDvfaFNpu3>a`p=<r&-){Js2Z5!~(RxVMpKq(WuOxxxEjA1_L<#tGDx#+f|w#vYPh?KW6UuO`u@?c>n$K91)}cBjVgKfE%fgsGv@j{x?+YiYD`gofGbVn8@^{S&we+h7Se$NU>AI4q7f5ydHt^!kgHzJM&1a+XXzqAfwK+|gD%$VrA;1;wXb=q3~OJul!TQ4)g2yCDmI9id1OW`x%kxxv!drZD>A{8ql;rEle|eN#aaq7+I?sM4#XPGP!!Sk8Fo|A!AmKVM)r24oAapIjJdl9gh3jqifk6h*>?%n+?q60fN!;Fn4fEJ48W3t=#u({gq158o*rAQjHYHNXb#xB?e)12$S!ScjgN$E|J^Rm1qO{BSof;?~q$MUG%;6tCwC99#l^jPfFV#wVQTdDw}~$P@klKM@w6LbK?vdU<8CtYQ%UPm;*1u8jl@SghsB5JVoA|HDk0I#f(HK6qFKF}`9lLD4@P6<^bK=XN*xc9Q?h5rFY(^4&;kCPkg~D-#I}7br(2F-fBJQc09xESV($;fiaq+Bo!)2p(<on%R3uItwD@NwKdD@q(1{V_=IVwKPyAAQBw$QSOggY5o+EsYtT0X>dlC!Q`ZLGAYb^j}C+OfJcdro@YYVE@OT@=+D<HtheZ30&@ib0~1=``rHMZ`mA~YNS)9nnFmpuGZdZp>q*2BJwm(_mO%)IEf0#^6MNeDj_;hT8d(Td3+QE4U-iV!d^#zw3{pGf>ve0_a#g|!t5Q2UHc`W`gunDNYNs!dVhl0utse%F**g`!hg>j+JY%vZqzS7rz&DNis0_(b(t{7RM{$<9a>Uiiyh6SE;#9W5|KezadU!zM^~JDX@x5cd>eril<I55Irn+|l7P?{E=Zp-8Yj?uDyWw#&^2vdO>L4&4AE{W=WSCdt7hTvW=OS-(L+TOxBc>wVc(eNG1~CD*S@B?1Avf`0pd0?fCl&M~wC0Jf5b4jc-7u6Uz;e=PqOA3Brte9`1-D)h{h$0-{^d*Oa-3P}g^#X;_1h}pW>v#lA`$E7PD5C2)9Kc)c`$arPX*m)#!RM`46>fU7Z=%Fg~64uTzB0%n7j*q^&_ghG4a(N#7ljZ@iH9aC?L(8G)X1$abh5j&-W1=g}&?L06)2?Y)YEow2nh*uJhDFvLg)NnQ&c&$BfPrLQ*{688vXo0ow9=P2;togJRt>qY8+nUo^nc;hC_Wv}|b&sJQOAv@GgRM#0G^Ti34W`n6>Pq9R7#2|qMCu43=oNm3Z6#%Bqzw-1IOU7eP!!W$|kMOWMFO6CR*Ubsb<5#N<3p}nZ~=-M_7bdRWt@_g*e1>Ld#z>uuXC#Qht(q!uV7hou$im15h;e!E;ZWMbRMiJ4_k9Z=mK(5GC70ui@$7FDwtoK@n?HxAXSWry=spj;L*DcdIZ5&5o|IqTP&{{{A-Vr#EOEV(m7*t})E52l?=6x#{i2%d*I^8a_h^HJ-CHesJnUYw6Fdwo~m@%2P@|+E;*~^DBDq_8&+_)+M;|IK*7j^reDWN>?(`7!t@-zr3oC_8yo<n~NxPT?rp3E>JR=5~!TBTmn#tjU*`x6$`!J{=g)lQ`)MHBaYfV&+&yNIirsR(b+yB`}cGZdC}T2BLSskuP}S?f<-UBOkp0n5`bH<K;p4z*N?Z&-MGn?y3G3N1uu?=hel<*V9OyTeqB_uwqMtXC~1VRFE%!l0NR4#vQL@-J~dNOiV`XQ;b9fVP+kQQ<8-KrhgF#{Vl#7Wxj=Pe4R^=KlNPrrvdH_e!_1sObizKjQPlT0r`PuJ5%@;HGABetL}+Hv&AFOt^({&=HNsW0d%jZfnJHARAVErl$rrYVurCB2*|-w&vJs(}<v9YU2l-iQnnPA<eLzBwABu!L+ad@x*i@f45bQ?KLPAYW9Ru1G8Ol-z`hpK|ANrCo6cwZa^Egw%C&iotv9Bqz{T}v-5BozBOqaKdiB<#V%;?m<#b$L&}fehYa=??0t^*RVotCtv?a<E+kM4#gbYOX(AA0#ValyG}*2bHCGd3gRPJXWXnpM1J{eegoAx`^C$VjMkvpI9~$cB7XZc6+^@^-ikpR!$uGUt@H!OEG>vosf<Cz;HtAv+un&~+G+DbGbnvIb?~2qf!m=L`O1<n@oIx!h(^~^Cs1bTEtdIx?fC#o=kuOc_;vS_rgixW)UeL;;pT$I!U<%NasB-*3h0M6XJtrD<Ak`89R@wc9!KAREFJJjJW*TAgoU>Y~>u0csva93_$INh{^)ek{XxUh8T+E=Bu0Wf~)z%ScW>)C2%C#ycMO6T^c)Tta1$>3#4}~`(WZ1=yL<gF$oqX+O&FU3O5%&@fSZbR@AFMkj5kPFQFSw4_(1m$~D8ygV)L?lHexL^gwIbpa^Iuhv6%7N6dAY2>Lig;6S`tLB7Q{DN!?mZiu3CY8-V}r#anWmSZaGkLM^DpiZn5rj-&T`WaI6(p&OhdaeqH8-7^wU6PEa1cg9QOJ-UPUh6qq=7#l^tjbwQu`Z)L3Y!>?!MI*_erilEflF5`q(##2i#R#Y0b^-@QzimSo*S2?PHozzu2e?0wzWFt?r(Z!sOW01_an-v&hc|(!if{x~aWT%ioo2E$U?)zDHB2F<{P)9#G9++jpw)+nKSK@xTeW+1*`%!Sm0J4S|;K*H8j%Nb>S<he~M4fPt&;ydCTq(5q$!<k4F7X>e;+Zd`Gfg`$jwOaI6u_cv)zjzBI_v-loWOBBR*;Yd+Ou9F-o1}zKri=Ao#s;C=3zmL1bx6hoAM*!2Rv4y9X8F;zO1JD_vl=8zls26`)rq<%3q_5y#&7AdfX|*g9{JdNY`MY_#jY3TF1~=Fy*^9PgT#A9WEsL>Qu~;9D;AmdaTSR6tbPdH;v|L1b#<#z%j#vbUT2z%;%`eZxpcsTkdm(;B+<JQOz>jq=OK(NEehR3b=RKPWM*IbHV1Fu)FwHKgJAdDil?z#T%j6$4n<yvkd(15km|62AualSl197>tL)^P92?ry-&_<uYwOQA~Jbqr!aMpD%0le3>H!JNP3t#e1!>d_put$Fd8}+Bc*lp<B204i~Wlf9P%Br4xwCV=9`ucVIa}Q$5$(!<#;va<oO>l<_Kp=`)LG=N$`I*Um}8c@lr($xdk1G8~Rc?(E@TX?=Zf-k-`$N-RqMe!}a(u){s|@1|2g((FJ7u3XjECu;Tvksv-bPymq4<Ff(y;%1Lr7YA7EyyI3uzi9xNsEt={f<&X%0tbW1aV>0`n78EXs9M|j!B{f{GWS70agBI?7ZHsl3mCdjs$R>#GQ{A<bRnOM}f+gi7i@%;i`rrdht9dz4a3I91NdL@!17L5}Ihia#uddf(kiHLKnJ?^olFTWv)Ua@fb$Gq83NR`@anEaXj`oZ`*LlEApCe^BE?y&YItZsh^g&895)x-<;iNBh{Eoy5lect9)3k){)>-H7nzb8PAmfR+7z&c5m>LU=P5WKyKyT^4J`zP8-KURlOO2SAG(2N13l%V0+|Q(v6nh)+3wP_L^KJFAc=zvW4Jccwb=yH_jVhr~D_5Rf)|IW*iX|Nd^6UzL8Iz^QC?(xwKrq@RGy~p@@hLDcE}XMyoVo4QZ9QoZjSWkyTHlfCKes-GIdTIjnkD53Sl7?g<%W);WV(eFYzf8oh^m6c*<q&&F>d)n%y{P9_L+>~c`r8E*w#ik1LV9%xDm?Hr+)m$eS(oeBf&b{8#9udt&FKKCPRi|GdlstFgKw>p@?@vIm9vmJheDpf(^MxPpdW>A93`@RHLJvYs@c*V2RS@^`lumneZmdd*D<hPYvCD^`B>nE&7q%GEr<B;)5Qowfu*%gr{O?3O8<*-iT0g+z5-w+fQR-1B{V3av>EQ4F~FH|9&U0DE!q)c%Z=k%7e&VBr^}ZJR=F^PeRr4JZg5JhL(JV0_5-0qgIX1b{Ln@>~bo-v;RQ%!Yutx;4x2|_W(PIBLBRQZZ>InF((D5MJzRnsALJDO7V>s`%pQv$ckuI(0@*VMRHykPwyrpbJR&OT_;lR6zG-UV`<g@(DIT%*|-UN9iSMYPG*JUgHfk5mpNwSL7F)(>+-;dtKaVosV?sO!*e7iQiS}1&)QhRtlr0}AQrYj98+vnR*QBJSM`8D9!E&ey}@pk+>TIM8v^alX;auohSUpxhJLIUz4UUyk(e~7*`gtkUM|Ih50v1qy=Zm_8b?Z;yyE8!<1rX$Yi}_KqWIW3Y-5-Kj<uKAp|ng16&%YYH6^!&%yN|-j)TO%#o(rmLZ#GC6!QM7C|9x+;?bMTeZJ*&4O)edsGQLIY}zsIX%4voOe%jOGPGmm9VklR!qn_Y>L3KVV<?7=@o#pX)D(R7BOy*QT-h%;!I_&j|EiAKF6JwrY2!?~oIi}cG-Xiq?<lakb_6n7G88iY2#?sn7pzIjj!C;-O>~+xl?Qq&^eP?luIZ-8vn=M$1rtPm?>Sm^$?hSDW)0oUYhj0PnLy;r9cnhAQwQrC^a6oHU~JK3zAMX~v1ECbMJ-SNGjP^ZX^@D0I(COqA@fItftZa<%Od#m`K}xT&$!vsBwD~YYU$?YWh;iGCjJdKOdxov+DY#UKR#oxQPVP>m_C6;K7-0Kc3sc;0$~6c=Y!b@jEXhyl$3~>BIihWQgnVm3OYxhT{A7oql;Sv9#EtI<kY6f3$-gB*TtY&78Kj2Sokui+Ge(*#A9;p9ava(^I1D-ADM@{04C{=BVboF6dU4k6)=h5srIfF6Vpxxf`X;a)fo?bXd(Q=-livP=aOC-m1|e&(5A5~V2;@Ya21$v9${&L^eK>lC+@Gs=^62Gd41H?hibI=Eb~}j0AF=U17w9VIww2}rCylAQaGigpt~ShW_)12i=7$*CmPAhZ-_g0IdY^jA>`XE(wBrUo|w2^I1X%x#~kp+CZ8M-_5^$5`l}2a)5uH48&OuNmk$S;wdvlyHRat7PxMKOyw6`5ld=M_q8ONBtZZq{iGm;aM1C;NNnoRb0Z@i=+nAVM_T^`pE3IA2JQpI*{CjN=CML70XgoFlJ{FGmt5x*??ApI>-Ljz)xrI94_0!W|Zcf<a!o=)Zk?oSimmz_cv#$z_CAk^8W~^kR3L^D^V?~Y*{LlB3Yw3E{0g3-SwvL1&Ew%7K;2gNXQ`%OK|I1S^>v`iF;^gzKI6shv0w{NQ7zfLd6VNome3T_sT;fW?TVrLS3lWJauEd>#=}{C#?m5uYz3B#7J}t;y^DO{kc3+i6F>nJie$`yU<P0u^nJ_ouWXa%9txzZ0C7NCIGW_{9!wxykCvi%*#bj%0@%!@bY9Hk9IG|?|5zr(<F$kB>uPafFr$qsLf0shYD+M~7yc*387f6%Yy+P}=$iCvJnkKKjnReb&fqsX;#nkdJ7|pM7HHgfbQZcxerF=Ie)Y+V3c!BC=8CMmwi(H~|Axf+5>+TUK7N$?7pT`Py!yeGAaK04HGBu8RYUDBBAH&Tc#BEIP|H2Lh>J#Tr(EQ3Ys0q02u_y+dFNzHGye*S2xd@pa5jpBGc4<<!$B`NVRkw#K`JRkqF#jc?Tnn753PCU5oG~PJ#_p2C3CQFS!kR<Fm>1YIc%_=Z4d71&6&I>-8!)OcX`#1PO<BVDCgBaQWrpz!I>$LE^l)!tN6Rr{^UK_O+Yt0KhFPe}N;JeL-Tjb=w@`jvtyBa{L|GlpmGbI#N<8CJB?NAjg+{+%u{d^D`$W8Q8w~$W68piYyu;M|L!OSFcW~75fcL_rvxyZO_#-Cqj~sZ14*U>~g}QTku-e2?uzY%eW<iKsLIbZmjzB`q@Uenm9v0oF9`7Kc(Ks!G77}{_5Gjad<pVBCT)^-)h(@V8JH<nzfpYPX-#;FTbsjhqQi&c-SiZ<wCtF#7@$U31G{TMnsUFh<s@x<nc`y?>Se^}m!8yD?sqFFj<Dl2jer4w@5R8+BNUs#a5p83Cc2NJ|sW=m0E#gc}hwAVQY|)<V(RIuXRXP)h$-Ohc6MKR)sy8wa2G1fieMTNglZbA1D4qoz_Y{X9oop2d@n2SM-$9^xC{sT3st9G6iR=ZLy&bmHkA9(J3a7Rr0xoZZjZR1j{(Y&2bTWV5X$F00WdhmSx{s6sA)_(?D*K_tV3-JdxI-uk@JHS9=o4<YhD!#?*sewd-+^q(epO0w^Jk&bU>f7P<NrAbz%4H^G4jqbwl)<d5HmRQ9)mnV<0gBqzsVe*jbS0B4B1_4b|XwVGlBnUChvt2B3cmCsiK-l()MHCQKNn$wl_&&6T!9<<?}RI2jqdgRA2Cd+OaBQQnZqfE)dqnzC7ld{ELye(&lOh0NdLomY0eiLlFpg9t1G<0uAt9emd>Z*~6N7mF5uZF^DdH_}8edSG4lA7;#tIEvtd8rx&UAwkSl5V(!#+R&Cpn><&Dn7B6I(yar^_7Zh&|<gl3l`-pa=U$<p~5N@!AAkk<sxU<oL2~Tlw&|)b>xMNz?)RON^$&!t^6e{}2Y>X-UNi)mN3cql0SNTBRc~KFjQVP)-N9J)Taxn8saMxbMk(643k+iB18<8}j2u#HH_(r2$PFPbh!!r4Zd%&}lE?KgZQov|y*Qg@g85R93FDiZ&i`3O=(jumekP2uEtv##&RB1ogqS?2izkV5*d$>Ls6Jqo7q6A-T-vb3BLh38P=j@Hb#6CG}bh0+wCx({rs44Qc^BnXenL|24edI(#;H?BX9rsiGpMr=yeGi76h4n5<`$qy7^o#AO(Onzv4*itXLdfWf%PQ`*t_CQp51q|RfS=7i+C!hic%8t2d*Vk|6NXk%7D99%0u1R2kUT+|0H+0i%<JbX8{t|2<f=~0FuAd~pC|QYUqaYL)geSEu66K;Q((&9fB#|};8)dSDS>Er-@@nmG^KG~p+wUiqLtV5uZn+rV<?trAq%cgPg~Hkg0)L|9o=bq*363bd2|#fWTV!E!P&h6s}h*aI=`cJQyAts;fRcvk)15GNCe}jhn5+nW;g(f3u#&vGcj#L?9dX#NNxu{(3He4GuJ2dG4lYswgAs=sVu0K&_SLw(8F@MFJV%qkw3Q&hRmLdSC-*WAe3WC-m3%=+=+FDuv=k6VN227q!BP9n@8X@U1uawPA%vu+rI0a!`xo{=eUl-eR(;ol)5iS;xP##XYFhM$vwz~IUXb|X$T2y;FoI12GlVYA>z{d1(~wyo2}_vJDZ1V{bv5`<hwP=t2n@`^NxRhoktrPm@^@gWMdwsoH2}hq^y#^V(gebZzbXi6<0}aW0>lU4PhAcGJ+wWPt$A7k6OA4n6}U_`B<!xMg_8+ky$q3QL$u}IU~|zhLjjXPE_$0e+^}e5g<0A?6jKm;jGp93G1TBI2OUpf)xLl=9B4)G(dn}U>N<GBpSPGWC;fOkRdI)t)iZDK!2kVUAOP2{X&Lpm|@Dc-rd2Pk1?PdTcL|&SC)bXo@}0TH5M&WWmLN2&T8@ZaG3>%;BZ|TD8|fsNL^)4P_K!mIOua-qoC>L@9@tv#E&~)^~CIWfL72^DVS<T-$mQ~66vaKKWFgaQ_=ol+Q|Ti$Bj4uJ3nCXhidt*$xBOoKs{0&6c_y1>bgzTL5)||@W81dAW||9f}!Kw4!wsIX|B`B8wX;OV?bO@P_VMXB57OQaQgk>fN^y33WDzO+-;oE@b~w$p#jc4y+LjjMlSsD8SMR8Eri2#+=HZ^Pawl5Qep!;;-8guX3a)Gmhq+qykyv}BvaGcz+Q%hJkc9|HJH2kdR<+KYk?drk7V#RZ+l^Na=#^jQJcQ#@{VplP%DuBxiwV;r5Ly}I6i*pC|+3aO-<3gH$HjV@<fCPL)il!UbrqLQ_X!do<faQ#K_O}*2=r)u()n8Tc18f&@7FoyYxwOdpWBS4!P^C<|R9jl~D*gD0i#$+OrQScPn=5qM%!GxfG>!8|y-vSu&Lr6B}ZG3<DFv=r+igjwIiF^`&LS>5EpNER3m*4!EM3d#sUf+xg3iqlu5d85(8<8L;EXj|%VlfB&U)eaqDlRAff-gDO2r37(m2vK{#kzj#W;D6ukdG{eVX(1fc!DmrCuKm^`*@&`Yf$aG^cM+P%2C(RGMT3l?WmNnfe0&3Bda45h6qyu|1I%EZsB|S%9si@_PmEsB;W-RwvMTW+`cYdi8pUQAVSc1Sbb3n>*ph<%c>6@ZI7H<mo<q?vMB*sH6kB~#5IoG%`Gby2vG@ltmWb<F29Q3VUp#EHSZGh_1^j2DWL+jzJN)snNV~iL9951sAYtA_gpPr$Sxk$q4abktyLGpH~5HG~5qO#>vi3@3vn_a4*0<V_J2qqlEd2!Xv?hDbXdHMHrsjRzV@m?jPQvgVXL^>I_1`vL*#qz$v4%!deYWq^c#VJ4(&f*1CR8K585Y4_#UT=Za!2<5oVEu~2<cB~ph%j`08%soL%mH>1a^4(<JnS5#RH5?(lb!JuKz@q5{>|1D(t5gR-zpv284{}s(cLU8;%uYTiH{O%4e}LFhXcn3-iSuh17uaE$%WHXnD?IDiMBrB5wvWko{ic$3a9~{LzMt^YqSzWeRKi>UOR3gTbajY>CvNN&99ci4%dD#60IayP02y;UTE9VwI3(B+`Q|ed&JP~_dT^sWkmd@JwlD&Ic|y`TD!uoYdv^7o0$PN5uOP(+rZ)21O2D9G#aflfGj1hK9Y@Mz?vx)O3A*$7g@2J)xiE*gKOdiiy34NI5JKv!hQ=D+!Ej>IpAA@Jc9}FeoPDNVMKGt;~Xg1>ENR#Mt-c}XZSNtv@ErOZt_lJwdRI?%(ZzGr4_S4yB(ac5X!F&2Dqo)*ze+9PGLTeJ3VCQn6aP008xF!ulDooIkJQ6W(2WPm^2(7ZI@LMnV<N;o}YPNNvv4vmEo7>Q3yylMBc&yi6nO?mi{4BIdE#@UAycrC8XygUg<8JPshvNxyE37tjy6k?9V&4He`$eIf~@S0hCY0t|8g(`?6gXMyj~HCx?W=)QNsfk>f{wxN;Hz-|~(q+HtSq<XZx)MuYKSL*wVqg+YTq_R_fjal`WS@D<pA^&BR(pkg0gn=kK8S*^`GCf4jiU<3@jip%`|+tX{aR2QPsIpxvf{XY?$DD{@w#6o6N!0gY#?=U{E5cZyEtO&`lnoUrRFvEk-aE|tL9l-ojq)aRcP6s>V3}1i9Cx(ZO1}y)6XOqNaeN379RDIuIB&JwU+cWi2$fv(IvC}DL!OAtKVXQ`Zo|^B8nh*l!!`28mRNAs1dCD{&Zn)n&@ZE+v?0l2f9x)8+05dQ6QJD?I_OOj2zb)L+ILFZ9FLT2@F5z15Yt$R=OT<9H@0VucABY#J$>i05*u=qgrxA$citA50oF)K5Bcd7X!TyhY^94Anz$OY~;&;58)s_wUPQtw1=YL;Lly_!~{F|7OligL){dBRnD%$N<6VbIkMgoRy25o4PIUaK%>=UhJbi5c*#i#xe+K=fo%vFjwA-^(DR^qkURo)&ICy-PT2PI^>6duXh=sCCW)rQ^Hh2YEw!6kTQYo&={UwIAdI<=6U@XV1L6L9!p#RtQzUp~UXBKA}+heHM$A{)kk-Q_{~?D55TS^cvzOw*(MQBR(3o5f!i6R(HirZ5L6{TRWe%3Q(|y^M`^@>oj=Mz1@;$T$#!kgg*fRcWf0ea`B?lNOh6TuWR=z!>X7+diD(O`~@k!<b%9u3p9CUB-l(Uw9tSMQI(?>flqFW;2ChtI3vDuLqcgU7Zq{3o7dlojD%w=BZwqHF+TRj)ELhVO}QqkQ(2Y2+9CnCd*o;j7e>QS38(&-@x~RPB2u1B07csaW9_S2MscWUN%dT%SF@!BAer)_nsunM;+UY;sZ<x@0yb}3z>;1H>G^<%c;>WRQ~?+tWXuEEjuK7?8#0mmu$lW5!o#!6iD4*=O8J_Ex>DfIJeh3H#%aZ+AO1+i!e`UxR_9{O4o?9SWh_P*RjC!*ADVsjiI6fkmm??cLE&F5idA*?ek{LDBH&kE18+aZdUUwIHUK!(XZ&*PZznk<qvzsL2kKkP?FTk%wmVFg#Y;75k<2bNFM>+g@KwVn9Tgb+cp1?92!ND1X|My)jlK29-`#-wApJ-0>}YUL`TPE6++i%rpdSv^x)Tj+^^0ZD?~Rw)cV8Gq#xH11m!(MPw@xmZ=qg{vAU${qhG5UB+o*vJ{X|rB@D7osfAaJsNr`F+gK}*1N-JIw4g_9t)?V%u9`4Z*dl;{o*z229DJN^-B<#@rhuAxRSPotbP7iuyOqFK2ec?S-wlpFt>CQWtWS7yBplCdTbk>6f?vz^z(l0pBvo6qDi3uJB3AoBJb{I1X&F!amgjM{^*^A>OJJ(N@x{u@<b4GNK4LkSHFloJBX}}qHyoyhbYwYaGD$6pXTyx&v!vk4QB&g-B0iqBAd;P2rNhJe!Ddr+M+!?}tQ{~^#vJ|phI-(>gNTfr6^S=I-H2_=Ro=&mzBC=_hQHRw!;X~X#6AWzXIbBv`pM<`d)A!nt`^-Ncb-jBYiNg9gatyo+@Z@P{J03A$q1gG80#djHqysW`ndoxKU~~sK7)H}HG?*gf9c@rap|~0=mr#ZKSfy?Tg%mT0OYSrC^7>(L5!9VM@KqQYdIigj6B8tV}3d$mr17KAt-4r`@4AN>D}W*0<Mezwhv4E=9sRCn}C65WML|<Q`Tp6CRUqd^ly|65AX<8<=TVrYLOi+WkM27*}C7dgF-L<rn~E>OrRB&C1nvsJHQ;vV?<p_1qZ)NSsZnl$-S)4JChDJ=2RZ-T6%OC2GdF5WkPFEe>om2-G4El;CKsF#Tnyq!Numea*!WIiF6x57{QPUbOdJmn2nhRF$wJzxB#Y{O*eZNxXGH!wHZzwp{s!kVa{8T5dqek-ID7+sO=QNQd920$c9Xm4*`jeTJIN%glGNK%o?x@!(QwH!=QS{3+GxC6<h0_lVU(9*AZT8a`Wah?p3dgB=Xjnl+XD_!=a8K{|{O22|tp0lT<&^N<ztT&~60xsn~)NGB6Z&y#xkDj}8Mqreno1os7=I`~YJowC~>y6YzlG9>rnR-LVp;2Omk>*Uv7aFoJS29S7G!d&yM@ac0uPkTcJP#jI;yPq>3PTRJn=R6?_Q<)`<VsAV2O{rr<<wTj^q^!Tx<E&F=1=elK<&@oe@R_M_oTD*+u@A^X8+LZ&2TE;Sh!WDtNE!3k+=0{+1eAf9885XeZ7#QP`v7{)rbHGNC5HBlgbhs)Htn-T~u2XoAWmW>RkammmyO8i6O(3H5R0S!wgqR(cES=zyHZ#aVSCC<Ib{hnB6EUdn+>|M-iyo&$2Y~Pou4f9G<qi@A9OXxYp0}IAnz;Wr0Sz!%0fqk7#O<r-lcoMt{pp$hUd|UpLv1)qr@vnfCJH@Bnph!&x}*_C1eV*ZIPWl>t|sd*Y^A8rSEwU8Jcr*8<eyZjTW~%T`sC35QM1?5!_fI?Ci!hjZo$BB!k6T$q1&z_@pmoybVgT}IX1{M8q#a-B5@Q#r;8zvD#icdcuZ2AE5VA~Opm7EbLy~V8WI&3v0>Vke%E2@U^LWXLgfhP^UTGJxnx0#xUl~lw{$@+?E!fif|vzyt$3XH%a6{MNlY99JizNk7NIMRn?&dfj83-gL7a84=rl9L0OWJ3I!@+}8!`v33LqAmt<5h9>BVo?Y;dBC2GlpA=SP64NxjH?&_9_qd~|=1g#?*D50bvxml5~70RBLPaXNKRKmW)HE6Gs4#;{oZZreP2_bsF>Z94)YD9Ll~GWGQ<7P^D$4G9tsn~KSyZe*Dljcz?x04}K*C<4~fLT)bIC?U;@?liWW>EoO?mjF3h?J;rJ;uRG5MM{yHOp>L{J{1tWI07ZDGAQ(Vt$y(EampML9Y8$n22iYDW(jGfvmC_Xap2d!$et>w^yT!PP^H~+1nNPlS?OJURAODWw!$FfL~Nbx<y1-R7)|s|)U$|*V_|At>agrqWv3B|;D+Q($zOIRyh~owOg}##(8{DIpO*z7C!}C}D!9IkZRbsC$~w}-lWyXk7j>rY{6GSjd+sh%lG2XF?ME1EfuRH5TC`O~bRx!3-@SRMuxa0nzn0068n1#TCcxcG`o7b3aV}i}6n_%3RaJx>T>>HnV>DXq6swi=JdvT2kY&@+ocZ`oMjM5wrL{KUwYoYTgTPjIFsMh7R9Quz0ER2EeLG4eYK1j&%s~v*?qp@XH^8`<BX*lxe<wm*2K&k1D*@6zU|?F{cN70t(1jex#~A6CrV6^pZL!cf@wvjq3y6O4i?tD@e#MiO?5|uA=y26G`MclTyX26If-*GUDw1G_OB};cr}4F+qc<Uvs(1m4QdHP=NfN2F4AHdCABhE_FS9&&a};d(%&bsvtbA*t?2Yq}0da@p%oQ+K2>XrZBSb=Gjko6{LBUjb6~~hC`U(Zw-YOcZ<9O{d&VepZEj#H^3mQx-LZmV$AV<dz&MbKDXmB6aYB`=B7XHvIVM`568wEaxk}f}*(+FmkuY3s<0DIg>ud<q?8Wef7;mHWhJR<;(O-OhVD0|yngM}%$Y@2+y2Xq^GTU9cU(Kx9XGvQ~OOkC*eq~s?>7a3^>wKi1>_lL)eYQd!0Jch!H5uena6tzHLvM{oAwTemP126+7DFF=Mslx%vVecL{>L%ZjuGtz`0QH(y4;3r9>20b|n}VEkSeyb-uaB&(YFq-(R_4}>KQj(W4c&hDr@{lO>edvel2<hbDg5vOl0IIBb!nRpV9t`OfNGLhqoiQ0<-@-A0eh!|1Y|zmtL`)GmF&ok6)q;LBmySQoOdacHGzd}RmL8IlS-j%IWE>c)jW$)<Z6xb0spo-h0&FCSXOXIR{4~GONNssp}{2#H~|)5og!`v=9gX(@_Sr>U~+f$k$U5+<fVVri_HRx9x#9jOQ7+;Fn!$sRJ8m<sf{qlWS3M9JyxnnVtN>GXrxqw=pvO*F{bXqYB4E0*ybOB((aDsyG>KJ0c%z80muxB8Ly3@3|v)`RU$L`A7u5U?QhLIoJJf)EWzmkVm(-_s7k(y>saOKW4p>)ctKo=&#VaZa6w`TbT+6z<JlWIyL_&)LObg#GEf~h+2Z9Z8C5nfy{n&tCO|sNsRaEo(%a;={>>oHHC4*~%Km44m$3}^{>4SI`tA$14yj^+gaQ0&o@u$u0HR?Zui$@y-#_oIq1*%7m+F^nuKMSD9KC4cek7^=)6`ON<G+VA(lj~LEDpQIm-e(=fyX^pMFP~=U1F~gD^%0Tl4Bu|xpTW{K3VNzD@2Y~_?RrkzgO;0#zEK~>nAv0`F9egnP>Xg^-Y{)yKGOOR}9=hw0(FcU03xdE8L3p!{U!&KuCYXvIAZ{4td1N)$$_!@cE=@D}ZCu@h)=GYyZ(-IB1{u6!#Kx2}f{~&HgL}$U!%h7tIiO<;QV)Kyjq)AuFr#iTgvGb`3!f|3pgvgeS`MXUFACsyWMgzYo3-0qPDX1euQNxP;Y`Va%y$%|rCk{<8e4Ec^;^4O+AXbefDdVBTWpBh}|d*8kQVRhRT@GzJTEtZl2knFP|8V;hk(;F#6Om7ugSa{^qdi(YZr?{3Tqn-?3y-E;l)Xx6ZqucQMJ3)JIjwm;ynU3lf@&^_B(p7!ZO9}?&ihqi`O2g%6J7$&7FM>pLmp!8NvF2UAPfxkvW_rO5iq}dcl`p!(+c}iD}o63O(8Fa!yp{J{R>br>pVBvi58r2H-df~y&=*1LcR0%1UvYszO8;^snx2+rwC=!$7?i|Q)c3+%-;fM{aM(+8?N=XGebaa+io%x0@Jd_;EutqI=v|&d~&jZ(3Tkk^scy*OwL;i>`E01NO#JmH7;-fcD=#It?dLjACjnS$n^AFNr+2TT-vJG&ybJ=GMW9^+QaL+3||9g^!6v+h^3++{eCLS((XO&@NghCmvem<1z^Z@EwB(Wy0=o<!<!+8aqn)`~2N+H``$TJo8f)T3YuT0X!(bwpgQ^nI9`j$-FXEs&=Ky9n-!89La8GXRZg#L*T-JPKnYWJYnp3pu_L}_n~@m$h4B$k4DAPK!yt8&c<;8Vzsc1um8%*7m^e?=^MEG#f%3O;lZIPA0zws>}L|H~!u)Nj6;;hZ;{9+U^ucVgcVN8ePq-<v3aU|UDo)J&7{WKHk=HYE9Cwx>2cSJtVt`r+j#Ee*-ZVlsMyTc~sYl#Um}d}(rnLYG8OY7qP2jLy+E2+8P|0PKc9ip(Tj>I63}6&JtHnlDs^#-j|{TU556;XehlJcPyjME&J~ts~dqhlQE;h*pYaCoI#C1zpC(LS$WDCM8~h+;lheWqR}+op|zH`{WYM)zsuS8F?pw(J@Z4c;->f0+6ThFA5iX@%FLVV$HRv-%Vf4gc5i|f#G|8Irp_QR=xIaY?S#?2=1aIcgvVFOn_<)qcHGqKCgX9@D8c42Ro5P2NSRk?nj|Tb55;3MTRkm@J}Bn(prJ1>^LWf=JOpdTJbizK4H==D<Kc}R(k+GQCf1QS?DKGSM(1tilCZUJ-VXWs{NU5gARlD<B?g3wxPj!I58P4c!Z3-=&w|H9sYD4`@l>vv>vR3r_63@(m$Rx730>J4*RlgL!6#8DXhpz%`ocj4fK^N57DN!&-CgQ$M>_|HBVc&lTr%pZ}SBXYZlJt@?<pP3FtrYTiPcZl*XGR@Wz>&nvW42XHLoyQ^PcdGl^C<ifC?xNUWof<|amaPh)a%{OkAjsfU%@Yw*=nBD;lRbScU)&U?~R(HsH&gvxTBxJxULK6_IINAI{ae%|>0#U5jB>6yE&7kET37v4tV9@|KuB?nj-CEAQ!U6G+xS=-yz^}^QtBTD+$jvR}U^&yK^n0M<M1#_rKAt%_T-ob0+!Lt<*ez+uyWj0|!=jH5AdecO4DuIo_J0Zd&$fhn1GpLvH9Km0Xw;?gMrNh3QNw{gWZlGNhKb2J!p(K72d|$k}Iw*y@SvpI}c_s}3+~FrcF*cC>Y-Zi9e$Oxx6N(r^hF_;z0FVMVu28FEYU>7CQ3E&OJSA@K@E{~wtYnPs0)}m4K7#p5Ik5DYm)1!>WVFxfH!wKWsf-oZlthEEzYhS`49Pb7fpj}t;zS~BEN|OW!7Wbal3y$eh<;YHo}9&H9=hro|Idl<ep6>k80Kk;*5%^e=kYlc7JC)ZdrDpxj3JI?c@>i(hv9A`dMIdY($3N31CH?MCb325PU1bF6<ed))?eHnKdVL3g$--3{i4}(e3hYWx^n=6?R=e=j;f94FiI1!-VZE~RzzH_3B+J}vOdlFOWaXHMX@|DYY+mRm%g8S4Ww8|0GpKq0pXRM&1GO`7nm@h))}``p7YikUV~>iHx9}~D(moa&PMYhx8BS7)8!8BPzhoX-yoTt2w}S*muOhD-#3bqDVCs%NgK<HO6_b~>655=-Qmlh`-ql>l0!-0sMRsFvSJMw0|-kwqHCj{_tXwpbnz`@W$Pf@4HuIqkesURgBXx@a<3AVT%v4)UsjQ3Hp`1V+6Hd0mIvxEC{3hS;ZR%ruJ`Q+-Kz&KTOxdK!U0Eu;!9ym(}T@0vh^URIZ6qfUa*BG($;$MXls#C(9a5<FNRpl^vsP<dQH=Q1E%cflWC1}dEZDh#SX-L>pWIO?%&)Db$jvBLqF$Jq`ao%T!Iw!Yb-eA9Mx;wmI|i7Xt8X41FH6+W5%nDzAPf6dlz}9*qQcA{_EM^0k(GXBr#wwjty<*8KKwcf-z>OTYPmotqIfPs6Ctsrxf{Ej8~9i1Jj4wG)>oSsOp0stlF?yH>4NDNvp{5CY;eK;+H^k+yJARkr<Ax(YY3JiWDyDkj~-Lc<~(DLQi_<U(h^0@aC~VkvO2^v3uWhOPbTQ{aDLPWaLC1HSOIAEM{-iY=LXByGPb7Bt|{bH)-*E7rwJ#(iJP*;3D3MgUy&D-*8ScJ?=rJn~7|vE@L6WO#XS+YmrVFVQ8Zj+z3F3!00Zau)uO6nZ0EI>?HrXDLrdS<(o^Ye9?wBejYu$IS|^a2Ka9gCJI&>s7N-_`^ZLF<IQh~sM0Kk`+0V4<pcgSi2|}W!%(<|@Jq-LhDo56@wO9FW8<3r$k{<<lbx7wRnrC<{0jcF4w;c;@)tb{TFN>P*({{fUe%HZbw2G>UO%D^sD0L8z_QGM%#8KbLIZfDvftM^pY^)fEdy;@F<hH%8&F~HD)GwT8yDs;?QrPGIY4ZtOXmNp*9TIzcsuUr)cd#ItK<9f3+mCAlZ1T7OQ|HjssVRKGCp{@GyL&{DPu2lYdb8n$O05So)8J~<9+ovrg*q~ATPARg8V_Vw&;*2Tr#SofsY=QQx)vqKyGSA+52%<@Pyhxx|*bgZB>*scN-W<kj*+J-Mf@{c{<V-P7o8Ektt*5KT$E|XIfQR1^fQ<sd_cLsw^rVPdxcvA5M}pq;sOzTp>Jn&{Tp)XOvCN+)Z|O>kSyEg`k5Gi#wMKnJ^W(H7k#Bdn5I)`a$tr7W-D6m)?Lhe;hbO=i*3zBs{M5_;29KXZd6Oe4OO0f#{zJwnU%0ffjnGigu`T&7gr;{~W{<W`bBRRB5a<At=FWfjZKpBYh!j_1GW+1YjH&Rv->o<%JOASRXnY1a>;MY*AzPn(%L|h3m<*{40%*y!$0e8bK8!w}nUXN=B$b2IdW+6-;K2v@HwDWP(VWUbDpWz7hBlR4uP<`CDfzSSiCeP~E)9ji5OG%y^=P^Qc&;tifu^rD(b0i=XO<!prjsz>3EbPdxYU4X0|UB@alc@(+81Z^>USb==Eo$Qh0-TSaHx1DOMRk38Px-2yXKKy=@S6#KS*05)CfId2|||A<|B$i}v*a>NVlo#(VJmjU~D22n4?Ih>(!M*Th-oWd#*q}OH7{Im!QjFD+x&j9P-%$e*Fbu^0Vtd9Z=DM;vV2y{+)<E^7UarK$()PooURbgZ&1-QFzjA(^7pv8m*+s6uy$5+RgHAZ|bsC|AVd7=Q#WGR|gsI2s&Mw*O^S8!uzY-{41+>+Z_{EHr+=<GI|WN+Q3VY|7~4juiCy-)^k4(y}{kd6l!g>=@c3B3UyB~dWX^DC0<l6H)T@gnaN)3JD|yeQW5202X3&V{^&BvRG7VC_3?EP}F6lV5wZ5*7|0b_b${KFF$sE-W2<u<1Eoht*csJ4jk%E=&sI)R4q-?0_+lK@M^)wUSS=84Vh*W)Vb3`7gNvWe7yix5Q4G<91iU{P2c)M?5423d-CK;n72g=fIo#S&_q*s?B0hPCA^7l5U@sAwK?<QGbb~X@J&=Lyn!Av{@cCk_7e%?u=|;8bo_)wc5jrZX8#9k;8$smk=R;f%PnFUs4nDGH3H(rs8EwfGp=yZl@om*bG+lqkn(d?1MY*w%R<ZCvj0r6&;iSr~F^p`L`p{lFn721sVi4f~FMYG>6R2@9he}c&iz?!4HJbNKDZL%R8~2Ahq)(Hz#Cvr{_bC*4{)-wcwc?&CzFfY*r}HJ{`(VGlA1rwq4oPR}Og?D-t14u)?}Yq>c-@D-PG<{*9F#vJx{9e)ZSZq+BoFgo8CAioc3f$6~cDpH`tG*Nc@~7#|cidJd$K%rv0JS{V=o!4N6x9I4Ua+8xBnzoq)Nrb)Mo(s{&$H<Cxx6Grj`;5h?(7FNLOPz1OTyUnq<Npsw@uNLKnFS6{hY<3m5H3eM3sX-jkaKQ{s;g?TQMD7x5*n%05R*o9CGwp|MZuv{iF%pCkA<0Y7%qC70*$OYyDzT;8(hPP&mgtGfpFlC)D4#=TTd(c01!E3MBP7$sHaF22QNyXpE4jN_M|HKbLH0=CPB45`d#+@3lb<Wzz5+cnQxWg;7%NFDc}|9JngoqzGW*NVirOf504SvHy!M2e2jZ^N?dOVNwVC#rnQzmFnsXNuMCnKw#SEDTcP)<Tzp~St28mbbHE=w|Q6$5~^1u6MSG)aa5OKf;%chTmCty}|g0NhY*@$4cyW2^Te}v4YJ|7rv5e@BQ9ovA}=m*VfS$&Pq7^YM^J@{)VJZZ`M1$y?-G~#C#f7evf9Y63KaD?$eYkudcuw)wYOGJ(cRl2_S*R&pq5NCj1R|^E7H?$f(8M$5hw|Y*4hvxvmIqD+lNv0Ks+RX2Z)9=!5XW`V!^A6<lzoXwX{Lb<6^DSNq$pDNgi_rwR$cbAY3IRkzvJ<9K#G*pUsYGE@sDVo5Ow(Ier(C3}Jz`j%bRZTnV3&-$mXTFzN&($;Z4FcxdCW{k>j=SCk}E3*0m1?VF2l-%%}&3A&^wW!*A__ZHQzePh+Daw0-l>DFA*0s0%*R8^_Xc$r031t_xX4DC#-7%$ff+GH3H}cr;nGL7D2ui)JbE!0c181@Hl}zzOm|f?_3c6Ebv_H*3WL>`<oN#{O@1bdz~)DGy*}f0jQ+VabvLg$=o&Hg5dfABYycBpa$F*Y6X0h2^|s|7ES%f^mE|Mgjgd^dG;VyDHK%~8tgbrfSwWvL6cm>Y}K2_4j);S<rybHM0G`jUYF66;+QMZGd(#kJ8dzQ`-tOao`k}>l)}$ewrE%Ch>^K=`g-{B@@4^I<{h}VilxOfS^jEZGhqdJ2fQ^AFddDBJKd>UgJAw$Kn3DF0EXK$;G;VYKpbA5p-)+gk>{XM{KQ&Sj9@Ab7!0#*xEb4V4ndl*{1fQ~MSdEIoQYCIZ0igpkS+BXH)QtoK5ukfypJ;HpOVc{TW4Zy+*}IA%3_T|VNtK+`hBr(p9T4e-Q#ySr{{vRkSk#o0dyf+ra?i}s(BDFjAH5Pjpzl5?kxMPa{CSRH0uRuU}KZ&<zGAIU)<MhhF};d?Ua~j%t)LWEmy`y7y%Q70|^Lk`Hr+-cX4ySL!ie6Au$=Yp^EOal(=elJO?42^Tc^5gd=kMKX6^Il)yzjS2kWZ4c;Qahy|dqqBj%Q7l#1c1CP5HHA~+3P%9XVW}pwA`9g#rYgUmOoSWK@oHKX@Eq!?$jptTdZ#py0YI;}uvOWJp2K2fsCIZs?i^q)b|LSj%8^+*!_a&@tMof3UvlmKQRgnnXbC0T8FO{-&OVHs9)JMz?K8$&cY=hzX4pJVGsule&drgxc0&^N9pE#-c5|WORbC09CEC~~s#tefop|VjiFbC%oHw}u{>tDOywHv*E4h6Wwazde>jHjHy;&isB#NyqEu>O^44jR-4HJci1EQSo%o5yeJL!f~8a9L#-#Z|OdSByqL-AE*v_0<$Ir94d)$8#y*71cPMvc+-5@gH@bt*IO29%pSb2y>vm$^gt-1Ts;#5qF1pa%C(lQh-^wOLBjFEh{CuBK@|_7J!hXaN3SVA|-^q1sgwWDUFFY3xG1q#W?~7K%hGwJJ`)ziBhC-a;taK;ShtMt~_rUXB*~R&c_7xkY}a=#gH3wl~D!ii4G|urVb`zKHGaMjLos4PE^Pta#rsdAUZ7M>;XekdoK;>V;!ddly!5To4h9?POOd`|B*4y{gfkgP&Ar3+fgm@Qz&~drS2EPrQz%h!w^BDq*o}H!FRGvKWLkHjD`lb+?IdaOT>WTx<D>4+gu*6iz1OOddIA!G-%+t*O6ZDhqG&~{W1$l^+v*~nwyBZEKp1QO-X2#jm*l3?yF~^PZOq)AOZq69_a;rsgs6CFjpIM#!KAELV8qvYILwd!NLgA(uRu6!}GnKoO#iWM3l!r<7Yvv_@REH8^;4IosRC`q5c(nN~g)qyS4S7C0GMnB(tC@KsfyPReE)UK<D5jv5q4UZ_K)1I1wj+_eaErWJ4I!c_oGSeW8n=z7%Llu93e(Ew{m~<K1xVNq*F@frSY><TIDGwID8i9X-PfqO(!c3}8hAvZleUZ)W~K)Hsf2_Jar8Dqjp%bMpP22@PBK=V)sbO5uD<NO=T=wN{ZGot<H2*imS&%(*hJnntoG*j}<jqno<~KQi|KZ7&=uZ)tN@m<%e_NJhnPO0ry2@CZjHOs434|762;zDg8s#Nyg&G#!L^Ftw<9^I+oslV));o?&wxt}`h++74=S*M)(;eWiJnESWX?2PWtLW+x<cmZj~ZD~(QD3Q6ojV|$rCqcqj0O-k5`rf{#NsHPd|w!{9*iq-We!P-uelGG?W(+?YO5o;DkNz?IsdBhW0uKVl3|3Bx0#rR=$U_-7Wf03%W;fFzPT9VNB>{+c!;LaMlLRvOo9Y}#F-|uKpL{}1KjSP<ib<&;8s=RV)KecFlK~uE?&Wu|K4eZGXv<LmdbOqu-b6LkkgV5h=e2av^TvuVxLr#zo8Xg@%4x`H>YG4?I1_l`iCyB5c?<N8+(<H@ZgL9Cm;md9kaDB_k0|?hUFDVI$@u#JM;<D}ien&wsqxY<dy}iHm3mVc3kqRZAbe3~E#^SAD!0;O)p+41$LC`DZTp(hc3*oB?k2^0bmcBKFuBsCA3IRNHf4VN0+NQe%#H7%*GDGj}_BcKU@e6Va-NPPM!xh=|FMXn)W2+XR8G1^@06!j4lNX#~c?>X8?Gyh&7bPj_sWncm3ZBc}D&=ayyJa$(%SNkf6H5~>x$vyy3re$`2r$~*CW4_cM_nGXpm5xh?S;c%4_n=VFSLvWfP4AkUKTi&K)aXm7C>7y<PW=PjN%m&QG==9*&9DHgbSFx2}5wwNwa%-Sy2qt5e63Z1@&d1#xJn+^UXi)k?Ej%74*k5;k{t=6Gl<n&?B(LQa{ujnJjh=!8*De$poyVpc{MzsiVvEeq!)4_7az-k?^=YZtCwJgn1eqJEugB|0mc+xn)k~n;Z5&C*={bL~QzfLu!sEE&ejp7z>OK3j|2crBYGJ=fEeSZ~P**>dDC0Nwj>>Sx#_fGgvEn!4+H};E8>0wpR;N>}tsB5s1)3QL6%Psau>m2z0!ux)cS&(>!qm^t$!W7TBl&mIjSepa~ksH^?TD3YB|X`^}0OPd^mt42dboK;91{d^O|?#PSFHA73DrjjUstpn$ssKX)6N?v`s3iHbS~Yh>c%aaXwpw*ETYUvsbwX79otu;MD%CDpOG{+WHx17N6TiI2=ShKDO_SSX5#mmpoe#EcAr<>@A&HocALrbT@8)L;I_|4jxE0wQ~-XarBryC}W?NIlBa!Srgtl73L~8am1fryX~V!{<N~lQ(~)Tj}gc6ne`VeItW?Y7?BCNqoceMmEkbk#?{8)jpw$Kygz&;<&KV;_FL!V6){od=p=;R!J2gq0!)LTaqG@0o4=z4r68uK%utZH~P=x*iZ%oek`Ey^5_`yLa}#U5jf7_eyLwSTiiU0kuaug0aZ8+k9ZvZ^|U4eKNKk`q(zMGSu-fY4>E-rozkg;E21M7<3^>4*amsp@idy9-Q~^$#-_rV_!aZ>Np-<Kzq_jg(C$I|4Kj-Qy^)=`BLyNW1DvA=P>ZH*yL!Q?esMQ9T*UhfL8YQ3qTG=jlK0~5G%>Z<+1EpZ`*al3JRS)}0_$k0lq5HMFof@eU55zO{?8<P)b2<W5T197J9KT|jj4q6QyuDWSAi%gt*Kd|7&CBcM_#-9Sf~~Y+*sQ-z~aHa+4I(>i*y%ZpUu*U;STat2Shp=>j;b4*`tf<Geb~=GI%081A9oC?AZL(<_V1Nsl$$l+|y{MRLkA0N(2phgDMzt9o`25=uWAJFYrmRUL$xyCvb^sHdHE{oGnO8<eS-_h3t}%l>blv%vOZal<y||HZ8Y}rMsH_SWl>vpH6K-Px531cf<uI6g~{6mijK&Bepyqk#=y8v-NZ@TbO#lxXY6>s*tl?gCgKEvB0dl^Yzs#)wm}F$XPT~WV9|<4;F?pf>5(j-@z2!iX?|Dg_?}VELWXE=Y;kmfZLwDvmJStiDV@rsiQ0{eX&z|9dUR<3R_YN&vcY6Ktrpyjf-Q3gczYxX?iUC?HTtTAmV(<q!$VK-3JIod7}wim(r)!Sj7Kfl)f|7V*cUKk00vU6G%_J?7@%y*y95o0U5*tD2dp}{4@erfw}@u75AydsO5k(a^@@AqYqiCWI_^#0i~vT;H2jN3!CcTsldnX44Nig_bq^(?TMl+H;BH6dFJrcQvHob6{1{3GkHLpe!HOC2ujKmDfjSIMs430X+R$*2A*2CO0&D1%V}DI*HNVF3@iv`K%U;&1`V;G{pdn9cSk>rPfWm$s5{~A-5g)Sn1kRcgO>!+=)s8G=Y%+7#>I4%86bKFtw`PGN~^+1QQGL;ZB9x?yxjE4v|+%R7ttwaM09g|Bv6kWD6-UZfZuxhHWP#FwILOi*YBvc9w-IWSh({DOxFgeB5P>OE5FA)!a)>vnrGG(sdYnB%!_VRmW&2judF}pDS@mB^@n{u=UGRnrNv@@Cd?LhU}TplQ9!~Tj!A9Q5n3`4?d<NseVz-X1UI$d&YaV;U3eV*i0mU&6Wx&gX|m(pnnwU=(SaBgNIF)@eB+4Xq8#fH^@G@I0OqYNITnM|F8#p>s9m#_GB!&hd2Y}mpjLe5-P4lei+FPwB!P}cf@D2pRCu8EORfaIjcXG~@*X}UtC_+6Z<miTB9F<ACq-O7-BJ4`X>bl_EdFw1q|M#(9yZXSs;608g$A%BF&bLlWl7f(NrU0|uX^#!nGon&tV8jb5J1G%Kw74Ez*?5$VT|>Z`eZPAGBCcvFe1Z$g8(0ynYokU<VwA`MtN%?(WL`E<b@tJ`uy$)^(tH7?Z#1>gx^n?r5eYSzL3&wRM`aq)=bI)=oCBF2H7Zeo^-%lWAY_F!%}e-3qo!S%;5>M;FOGNz@#%I0zhn%ky<<tK2&>?Q?q%Q?IowM{&qZ#xT6hY$ABTUjM7~36wnS_%DYHxx%M^L|DR7T8X&$=4M*}(q1d%|afm#wDnpTf+ekNySnDJYlV_@e1KI0RedW+(ItV!C*XFoq*U_r0b5N(RN7w4;l%-kEmDnzhAt`<JN8sJ@*X>9`R~!u~8P|~RfpXfNuM8?A3J)+q#T*{;)zH5AV=Xe{)FfxlhB3tjIYu1ZP_d?4Pi-1wlJRrt_vOE7%RY&a)-Su6xu+$V{lJx98Ra8bhG}um=-m__lABdFd-Jwe8f5-47jkkWwKKKkTghb~Eg~}W^AA217nalAZAnEI`a%sfxkQ5?<iV2hJWiv3m`E<?vGWN}*f!)$DRmxvCFrY)bUyGIXhJz=5k6Mz{LBb+L7G3&O9<No$mu#nNEV427~<2aEs{bIF8yjX6n2<e6_uy2EZA(@^!nY@T0vkZ2>M|-lyL3un8{j<A1Ga?yG~*r$PmW1gv922wH;bG?+Z&wFIO(lvgFVjRM}6166bOEx=$BOQ6-lMy=Gi8w&R-hAG$MnN{1%M5}L`RV#Asd!xGMU%-cscQKKexnmEzCHHqOdc<W%_<A4vsHOzS07rfMkJ{69jpc>19TVPYAG&X^`Qo&*f81q!KYiS=o8lg7m22<l{Kxzb$7C|KBb_z@Xb6!+xaPNnx&pfYfbr_V{M&qO_jhyXA3d0!F$dqzGNpq9!`_%e+u(9Bw3FUQ`fKgF?|8zT1IZAt%3?wg(UrL9$@^8#^UijX^0DJUdW3=aXZp&+a6Q;-AF*ox~<!FNG3!QIL2C{1EMr&_C!`%IdQ2ky7UWWCBXcJGeEn6&<VLJihUdg5M4k4T9eOf}Vbi>8IP)0rioUFr6YR4cYzb_ekl4|Y?gG9QfB&;!=>Yo>Jz|M4eZpzO9*^LgwT{19Zn?U!8e!p{6JLb&v<Cxnu&v;dW-EQF~v;pmyi`N_1G!z^zMf6T;EfdnsZDiDTiJ$(0=(gtG%1L|Vd<m;E4|tq|7G4fTtEnM~pN#*PkHHN9frxh$H^_Q{7)yvi>7dJS#49k|{sf)$km3TRxI+`_=LbFSjho|1vfMn7j5{lWI{LqrTp^qC)gDwo)t7q%DAn>g=RVj)4I&~5S2TL9RL_5Bcf1abxay^W+7~>Bbhz=~9FWMNA)8uxiBIoM2r`53;A#)B{+v!G1c7~9jj@%``hOG~T*XWPpZ=aK8xstbK4hg&Ob~BgaY1e^m=d^5j)pqyH3!VI`!*8L7L%)~D@Z`1g=FbBu-`&+ZfcqZl_@|*O)x;@*2#=y1TVn)gI$0vw?x#ea55Q{;}4f|WQF4Zcx*`+-$KmE8xP#uHOYbB8=>VhlAPpXI4bhYmDR3E#*@kbL#zM3l2!9@xU^50$Yy`H<Ji~pHq2~1-Fy_OuX=*p2r9_$^Ua9%&cE|eC@IwJYn(M>-XmItikz2}CU0R8GUzD{+DEWA4HmTWB*{A9DI_}_O_LBp;Ydkpi>A(sVXzcm(Z?Lv2dvJ?=r6+Ykbs(?v!(?n^^v^RofVUW`b|o`GZvxH-Uha)l@KMbnw-vNf+&O_#c;s{K?DgK@ST9{K&rl86V2a6z*B)USs=JNJ^5eQ$mEM>)>ly(#U;46c;?-~a>0@iLpKQX*TE;FLJn^DxxZ3Yk*X$?m2P;`d`=Xpv11eD=uaKIZQm9?DXf~YU2ttUdW;eID6<QKO)=t{4TA`04?IBRe3g1szgGWb{FW<{6Ek%dkSi`W3z4(R*Qn}W3GSVfo7<PA+e7n=5-1cVMjNQSRKqhp5)(<`NB0AnS?5BmCaEnL?puud>pNJi2#1)=<{Vqe5W6Z$F1wHV;?h!jpsv|mP&RDza(|Vu^)v6UZ#K<l65|O7OWttaX&?ikWbwroxsz$J2?Zo9t&c2wzCkHX=mV{-b#Fpk20%l4RZUGO^0rpqWgntG;2wlVWWV>?`63aaiNI*^bdhs$iWxhKV4Orjm6SGx@nC+}Z%#Vrme|Y#AbzmuI$6@y3?ouf58&NdGsltzAPQicF33?3!_Jv}6vKWOUlE0QF`Aq+9M|LU<$SzBgV9U7f>2NQPmD9=KA{q#>1FWZynGaz>O>yJk=g-%-ol49`M<`G=1WvP)MnsU`^Td@I_heKR64wYg`FnAf|0N8;|KZ=95;ZKZ93ojpi8~fN;?{hV<1+^JqW@t3Iwj1Yo2QSa|6Q>BtF2|08ymYDMeN9SN?Qc5vh9&qj*I9E%k<;dJf9QwEPUKR~BRuqMLnUDXv?(5ZCdb;^jh&!B5Zb&@vfW^3H=TV}RTz7xV924MfIo>lcAT12>HX?}2E3s{c`;3#u&9OPV{Y@mxH6xY9HB`Y0eL#$(5G`&^NW<Pn;|AY_59k3z~kA1)dDiV?Ku8e+cIkArT=MVSsL^jI-LR+OEr<zpmXMgqlIDo!UBLjZVyy2vDrh<bBAB19;60LNc0Zx%#n(M$`Sx%YXBxk=lSr}Gx=P%0$iBSN0mn>MJ}ClrwJ?KkLUP6gcy`)j&m3WMfGY2@jeTO1>>$9&=R9tf(KuWbFj#j?7#aTV+%6*M9-qSN86)I&K3lI%;#(<}z@DB%qS5&wV&F9WRN{!VU%!_;vNe#m<Kc(6Es?Jy#WA)5|!{u!L;o!~{NBLra(9da4r)ub!YalSf^Pj`CTTIdnfKea7mf8fQc*(Akfp`ZdsXChpu`BrhEDVE1m9cyM0*A9sf(>$gFf*boX1ss)!Q$#L9AS)~wgq%xJkb2(+Vu(W*bzK}Fb}7GgzL_6GQmqP&O;9G9JfsX09Y2Tu*XWo-bs<{b#ckp^=V`eQNKx55+Ys%6J@QFU){4X|dUI;s`M*d5M8TE_FY=dUJiK<YODH`Qv@#H1^?SJNig8R8n`Xve7O@IBGJ4a>DHPKqJA*@c-GPFw?3e)VN*~-%^#M>EV2q&zE=B=s`NfU5*ReMR%_V#U{c<#$s7^mWPA$6FpicyR<86y$jV-u%q1GS^F<76xTD|Ej^(>Y#ud_&KYFt}!n{Ax{jWFM+do@ZRFf%>S!&Rwgc*nqpoMeiEf;}8n{9^cin>5`}^_;KL6&a#brP_k7oUV_sK$|sC#Vv$H0|)01$`C14yaNHstdJKe&{R!|4Os~cKCocGkVgfV*hEDj$c}}`-kD@3ubHA9j#Wmfhh~vi0=5A}0XP9Q`Od7QRGc%KZ?Y-f*;paj!xDY>BzIN`SEnL$FqRqF%VEiN$4jT_mLrY~*|hKCF`>JbwLR8WMZA4w?<(c4ox0<%L^`aqnMTVJH^!OQJ@xFSsVkasos|&9e3YHoaejBs4O=7fFzMsWQc}01N_KV6&8OZgBauscF6~aJ9U{4nJ}hBDZ;Fa|NN}Jl=6s*M3}OUtXpTZdCDYjsG1z@XSEUeHIZPwDE?|-~*%wYvD2Hq8DLYstd!&X~U?AccVMM|R*XjL=VW6-TFVYZ#P;5YPP83jp1qm)xKmfr27Z@%uSP+1b;X=g%6GsOQ7K{!oPWYhF@W8^E1CUS_M#zAIMGPR~0AWN47Xy57w1U<_C)6=PhyW;PgzzxIKmZ=hK?w|Sun91ug9;3b0e}Ms#vF2(oy@|92@1vt6%!74&_Puw;kd97g2A9*L7`#<hK34?3n~~D)Sv*sTfrdU5OIj8pkYEo1qTKQARHMQASTGbz~Sl1IHq;s5<F^%RmKmpkVcn|7&mSc3SfAk1|5Qe^f=(~0Kk+M1so6@7Z}WrISUCc92qXy5khxn8sGkG@lNca%WXbvD62i))F$sAk`lA~+$QhM8M`@G&sir|o?I1QGL}xK_xj!1RIZXOVk@hbjaa#I@wC>e`(|u&Dv3uTmYnazqh@5NGUKDHkbWH#eva)?<jg^9k*iEnhlB$UaEwPK%4clMs%P_u?93<kYh>10>NVGi(Kcq&5_{+x4c(89=EgndSXWYdYOOlZfJBv<#0aW!$-`ak&<)9z>BZMfA1aa5Khm9k&m9rxN?f8kF`Ja#^qx9r60RXh)vnI$sT-5;%pdRcsZPyY>*CH?HZ_`_YD(?2{wlF8!(w^vKb^y>^T${c61V$}jkU;5K2<)Q$B1JlXZ)QkFFT1yR}vk^*D6+ON1U3ECPP<|NsP#?&qr>4Gn=BKDU%T)1P~>8URHRwvR?Mcq#>HiR(V@B0XDx)J`~gMG!(kI<Aumx6XOxlt>i@W%#oPwdb8Fls`-t{I_ll$)aGY;=j`^Yc)oAOEh5>d9TK9QtMph)L_}3|zq#yIe^H+dap;;IkJRRiIz&gFXg2iF)V>|@j%bR%)t)O^?yQLsOILLF?6aS*jwGHry~gLK^SaqyQ*N2d6AejEZcNjW(r-ss9J=0WXp$?juAVCiD%O;dMsvnnP3P3M=2V({&L`c`rZhyEPU}J%8P$F+G0sT2?q5R^7*NSxuhM;*{p>v!%Qqim@m0N=j~SYHCMI%<=h`%$YZoG+8EY3SZTgc&+q8eKhBiARru1h0jCl7j`C^(!DF<s~Ir>wsQKyc^9!t@TPu{!TtqmEB`OnCIvs-FT{;yhkZ?Tu0RL;@U)KFFG%%oVF2^|<A4jW@41mR#I4MvaLps+n)w8Hp^aHDb_)MM~%OoJ6Jjt(aqq%a8;j$<wvOfWujm_cz-L7_2mK?UUkvIP$`n4plmY2fji$@G5E4^xRg5;zV64#0501qD7J@ZrM;4?K85(F+EJgg5{YvPA}oPmu{JeINn@8Wcu&;IKghh6_FqWgU(~Z6FQ5AcG4Ll{f|j2_8`zl{7$r@E`#K$H^4lRhhYHwTUiAj1c8)Ok`dJhvXfdCY#CT6{PE0Rvd98)UsFzi6g{@lR3GX=GW<2$4ugHLb5Xu=H|p+Y^JwmKboqJQh9LHfDrk8H5*&$u4dlKMn$Xp$fxVkUEHbKiT%5H%IOJxVszEk*oGyYqDqwsM^CzDJh|6m?M!we)fic>L}cyIvFE$p%#G)hWnM*{lRZbVM1Rt`26;EKa#KF{YN$$*??*&t*WG5@YyP>_KlheYGo7=~sUyC8SGs<li&7-Xb(JuZq5CEFhh|#(Et+4|v&~hDoUAl)>nUde1T!-M7#I%8LNSS?XCcQN^bYU6m0}bJA0DJfuK^<fBR6Wz&{+iExt}r+VqSv>d7Bh~VC&c@l6yZ{V7Rs!;~x^dwk9thet>c#L%6p!ePztg5^m7udtm;#ST+>V0XP}Ue6a=Dvct9Zv#o}<gXfHEyjJw-B8%6mzUBYs_M(;p<?X8$7fuH|0K?TBooU9W3gZF{;ng)wBY-!9r1z2D%rf4^u;l+QGm>cnR4hIWQBr@$8|)g2J;WQyS4B{+9U3W}p@4Y>*l(FzfhsH`dio%m%!h>5^^@0c21Z`%1y(o(QmF?k0LKwrUQZAGGk_{a3**7k`C{^fmq;2~iQ=FDi_tp5fo697#;Kr-fA|lCV87j*JNXwHTJETTiwRO*odG-ox(@F@byOU}s<$^8AfU5<u5_U@6Anlv0E!g0Aj~!zidShY_OD<DDlGqS^QS&8u5Wc%&`iiSSZ^p9VyIzb<`h=DHE$4!q_O0q;R3j0HndFMrOB%eRl|7)9YFT{k7o~s=Uz@5OB}k*=prmZ1zs&CRw7xB8{Oy3HKvCDiV9+JaN5lDhOrVz6^0}KUR>&O!f<>>3|k-?BWWk;kFSk^hXNz48twxI;XLJ{;fQ1R(vzD8z%t$OlbxQb40c$Dz6Yy2axI*EW)5my(0N&9%GsU};q%tR@CYX$C)niTbEb^0T`N7t!JgahFiVWBcCwZ%6~-J~RE@RJ&choNBeVvQcHADzY)+T2dn?}G(zeigJQwNSV}shDW~&eFW$+t*nu`(=;-g&7G0V8*qc9cT>t23y;2>3eIol^9lwOU|wX;|GGQSjDQD`S!ee!@-Y(OYVOu|H0tseIh;o`H$rnXWtbeQ!Z_q11UAk=i%y^(gK3dZh%I|$I<8*o7D7hL0Am0x(g2)lzr`GM<m<~iXY*x7S5c240`%03%dch3Z9JkR;dC8iQf_#`9`8%zn+^PyEFw4yAEf|uzYcpn}kb$Khk7>JO+$*Le?Kv#j!2@eb@6%HT<#Ej@j$oKyd>hJyg9{cymdv_ABHewJ@T<k;2EXa$CV~&EVBW*E7(c@7+l#nxxej_M0TOz<j>^^YH?30g43OSm?7p5<uu>b)hyg4K`D^EZbXdl^lW3ix6d6fwTlDl4K$o*92`+Vq$4XeGnaAJegxe^lPnGmfMj_OqY-}`jSn^R_>dll8A(z4M#D`zfg`(a7IW=(-1kvIr@=f9+*hv5pNQwuXzCJQR5v+15|5(qUZRGwo^YlcrV-&8a3V@j^n0_i9$35LFmJyaTV<%D@ZSq@MxCs3n|+6>FXO>F(tp#YQo+zN2ym1Hg2L?57eU1a{Fq)$axTj%Y{oCLogv%EboP|pXX!2Jwen)&aiBupBc5FVg45G1cJ2w=bqz9fPc0+u8~q-zd;C$xM(K;Q7f>nPwD7b$fL4X<{@<uvV0i1(VOAj<M<N<-r1XzKXB_Ja!(xqziCCzeb8ROna|<m-32FngyR-s%uQzGF0m`DOhZP^;g}T-&Cmo0*ihrN^H3^0pHo^URCoM6>{C-%qtv1TAcRMSFK}eO)Ogispn`5h`wTMn+S|djeB5&E3Kv2&=gh#W-)AcO9&v!}sMcl*eBipLf${=4xj+K=yxqO@N4xpi^}_yM^X)RjzL%$M`5vXOf4qSfbY&vWdnl?<PRo3bEo3moOBQU*9-5mQ@!EOx8r^{Y)89Q9RM`$raK>6T{w2@6H6P@NlKQkPPiuZ`SimdjUz;np@x<Gm)Goj35SxKT^ydURz)o6WN>68@8j_;AILeD$Y9H4IXdXD9NLRe9A+g-XMqx*I7*dPJeU}F1pHO8Vo>nd-p*NS%!h6@-ovTrk?V|VXdh#u9;!di_D$gQ`IB+DWvXC9I5D;pgT3h6F1Z*5D@Ok*D9khS9H1XE>jR)I<@R>@SJP6@9;YN%+An$NF-t={fJdN0BtyW6G-1+B{{z9g88=XTH$9+K?-GJHh_En0TH>x>K=eW#r?0~2(T8en#`LLhQKqnQE-&h?I;4oITVz1*${hd8B)RHorb#EDjfJRg@iVQ3%q}{*%qNXUvNmo{tM0Y(~OFCw^LI~t;pUtcrxMMK>$+(58sjsJkqR?(}-Y8@kRZjosQcl9l!t3K%fDe(glvN``{dLPL=w_eOctK8{dUB7LK<H7!<TrlGVV~ONx7y5IY%rhx3!Uv|TvB6l_NPPx0rOOIzuIXCoM_=}AhzzrAP+cMmb6^S)xry*NwNrLN(K`A0I6r^PF5EL>w-B+Xn|ir^2>)kGcQABM$rP#G+xeN#{gGT27HFEykA!3{u_+=o8b-_Nn@z9+(&JMI$!Z;v=k$|()V;;9NPv0y%h3c`96AC!+zl}wsD2LufCBpyD5(7P_?=<|P^h5YZfeQ855Dnxn>@P%S57?i~@^;vt(X3d0C*m;G;a4MqLf1VWXm)*PHt&`Q+`NjTt<u^%@WmmC87S8RrMrzj&+a=V(2}>j#Dg{`|rL-Beqt0;r^v2C_;hy*KcZ?}OSjUAf#Fx96<K(YU64#4h+eiL;y;+GEcmzm-c}2aVoa80}0vJg{AmpUQnti9q?KCcyftwjw!mx7erR0^@wm6air9LTJb673U>iOHkAHYglXP{+S9(}q9wNSFaX4>~;WZobv59_U$_ikvjt}~%Q+9I_m;A8j)zcYOOf;q^$lLX&=#a9oLzy85$+<gCKsSf{K(fx+|pjl?QN1juX(w$e0#lHb5s=gyZCz`uZA7lQjsq3)i1STv@;eI0+i7TS=zx1pA`<|!$xvfUN{U6w_E;%Y&`udEa$%3W44|qW4<7ve>(@QmZ`%)^*JecC!J}d)%;0x9wh6=GX&?3fC89H&oro~dy^$_N$CCAeDm9b<juTh?q#AAWy7dT0oxE0z;Mi1W7p!ttpP_}n)DGP4S`+}>d6R>DVaI1C54>>5Kp`45Pg8Z3Lb+kW-$CFM_V4LjzcH0~2_GH{|RzwReosyPdg3d6rdYyxtw^#k)$~e<%2)GJ;Y1Wy<07@_W9A6lfQ(lz0X#*&|o70PPJ%~Rs!lK}V5$uSpi1GYV>QJUfva%g!DwveHB|qn;dgpfjcG3mTMA;60>)b1F(xl@6j@iN3#MA<BQAvG?m+3&)c{-pshi{sO>r%^kYt*wQsl4Sj;v}YfLl|1a;00w}1*?j<5;^)?L|8<^PbQQII=t;@-#Gi}gDiF$1;&hk?EJJCY|JqL3ygrf*AJ%hsq=~`|LJleMjScpDKZpBIhJ@h4#B}R7cB;9lOL<<N~;ocey*tTXzx^qG=_3EFofqyTS1c+ICa*;8RZ1oVGG8*XW)pe#a`vK_^lPhH8uh#=8|nIrP!i`P4qlBFRdJ~CSv{7D!Z*1qe*DbH@B&hRa?U1SR{B<-*K|T_R3FXfnze&1m-FXx1R}T$d=~|Rdeh7`{B|<)%JkZt&AdZIKkQl5nY%+n-p6LAo}(Lp~s!IkaulC+6<hb<RXqi${6Xe6Xcf%re~^sTBph0awV?0IhwfxAeC7(V8g=KmrQ&E0VMU^|66q(7&SYY;3cgHtenJ~)KVO<*MDOG+w}2e>0?H6O0OQ8C%!)H62Z<Z$;HXj_&bq3+7o|UqWw>z`Wh_NuexFjeuMc0s^GalIIAN6h3}I3{Wl;4Pc&tcS@%29{iTgGe@vUE{Jur@WG#p=;xzl6pDK?0DMv;;TCAdNS1ef=dq5R_@u!Y#@Aj62N8Sm`^~^wozZ35TVUN8ae_fttTJf+C$k~I*)!zDDZTA3<s3rhEcAXc;lLn<AJ$UtW=S{dCyPX9pTEM@CKjAp)zc=n7`{R`YZPJe_k2h#Ei-_R-;Y2<scUSCgM+LrnOnj^Lc%*ii{<v|10El7w3Yd0hCE%ux0%1qadDNqYt*nheRu#<Gmsk6(tm{HnFtqn|+~F;4K+-zA1yb3Dbwcl8S%J-Ay^k|j37BK3fTMXtk)`vMqJd0MsYszPDZa+brs(!DGmLqE7C%lXJ$i*!U@FtFZegPTm8-G9UIijG=6t~(dXXHLLER}?u=+27QD?tbxB|+C1o+M5bgxUl$F=r7nav_-t{xID5EAtJBWDnFQ+8Pu@1mS@kK)Tj`1oC1{!n9?+R<fKxGh8aC2W9@{}O)IOWMj!`D(R8^mDDk2Tjon1(IZbiRchcPIu=J>}CJ*<VI{1(X}g4P{b#Qnq0jEPaBqoFH1$Kgr!2v-9+ljAnShVYLxuV)7Ox(E!v++$po1{FxaDmDBzc2#S!ns5i}Xn5u^zD7htmcCPA^aVtOC{mmchOO-_=j@)rJydpV~U3U89LWbyN(8RFl0GrjzuiiJOv{e+57k;2)ZcX1rpTUV3Imz_R6xEcybjWZ<qSKp4J#%h}zNRM$o%O)?dDKN9!=2)xtJRiVAtw>*a1Ddr=GsVY$S)1Oo^f2S{`J_3U-?SAwuS)cMg~~Jm;U_YU|L7(`%6tZsDE?t!-p^iGM<uP!nJgeUG#;R3;9Y~yPA03ek?Sb;FO&09C(civ+Aj~Dh@JonAbZ?Upfk8XQ=ae%*I%h6_vUB+;E`YXr`+v+S$OQ#$l-+My^23Kc%!Rq4{?FV1+I7*{^lRbfb906ukHT{9NDR5N7O{>wGI{?sKh7KOE1P3$m#v(!7Fy)2Mq*)aa~5OFozZBUi5guqdBC}58y+xfv8|mC4M9O&+hjDpGW-X1A3OW7-iEFKS{Lgsl)w;_XM21ng>q5^j_?fQ6rx#%g})zOXAL(M+O#+i@XzR0Syf0R|grX@esw`dn!8cPE%|NJD@Bf?aNM^99TPEk2seq5==aPja*@6kTLeX2A!otzHCBeCfvqXEfi3A^&>Q}Si#Goq<%Al5@xWMZ9NNNqsqhckOXwcv-Hob)4XE96p!Q?c@0gmV*vUQn12^`Z-AVFD&!qFZzy@@aa>5LBXT(f$z4m1oD}a{a1D{;HAKIAjKgBh^?R4uI%fuPY<dH5Pd7<VMzszk%RV(5dQ~5Q$dP)gH%excrP)udJL_n`eS*Zu=;i)SApiBH&k2L|xj2QYslGS#WNF2n(Aym1c`392NMp~B37M2ZVjgj^^X-O4f+7%q_^NNFRdGHx-pM`5fNbcW_~`;{`BdP9@HTE`LuyCrKD5?RipO@p_3c~H&40PxRb`qY7^Vnz`7b&yAGo9b$+LYg@sNU^B`<|Xm&Dk<n!qnlAiK1{lzW^1^&pS@bG0%5Q?JGj=<$1Y;&8kaSA<25&+tQZT=_>|kZk(W72J3hahD{$jRKJHrlTy(WUZva?g@Zz@{NLMYsX_Iz1^c-fdLhN`%w4+eXEuadCM)qT6MS}4XE)P#d-~I4qwa0BZeOyMIs=aI+v=RRx7r=NA>JD?6s+K*+(R8eF>{wMymT_-i=o#uJG%C$_8Vamaw~N5U{&x!}kM-^x-ebX~n|x$^&qv89wLPl)Kc1uTfU8@|Jd0s0%G<PdCW^Q3gwxFZ)sGv}D%s3$*_1tkK&}Kez+$pCaAfCV=pJ47Vif#qYVV4M<19j&smmz*Oe)be_+|A)~+F+<QiMkHO}DQX}M?0OVoAM<#?Qg|}`euuhbkzh@SBXd|Iq#0|!;iaW>b!iOHxWXS|#)ve~PlXL-OtYAdhTlgu{>ud%Fx1_fne!B}RUn9S>%T?K7R5!8<{8M_U)OGmj-4Xh9schLXY~pbdo=MT{6K%SysJYZ#+U8ruoQuyKbC#X;F!1DKR^Z*Lb&6DqROX-rPD}SkJRSQ+KGR0p1aM1M6xEnzF~5|ThK2z&5Lmo?UILlU=JoK5uG%VbqDeL!DcWZq1g8FP<K9jGRk3YiYEyyhJ<uWgdty_Jh8L5O*#1F(KZ-lo$MAWBN*Uo1z&@FTC?^XOGP<2U8e-~~_Biv`TMYPdF%*4Ej<+BBwfij!JoO#s0A>}c!kyu9bja16hURR*8sq%FfCXO_GHWyX6Lobr8lYSmZ{(ri4+@MaLUb2E=^QnOIV~l{w7@Ff($9xiVLGE4$=-tTH1_Si^ZZ(zKlmkDv>>k+8x+Hl1*QV?UNuiyDI@plj32<e$NzIVtROMmgLueZh0N}|NL2-lG$L&JPiYD`VwV1}yuU&(IBkBSpp}005$JDpZSKLy(VAyTrWZI8`WJECc0T6z6&?X`P0g=U@~Kure}hmUwg_<VS{RP*_6%RpVLJ;&CKxp`4hd2YS@Gz&(MwVh{s0PKI->O$6OZeuS223le7GfyEEz1TlV?`OhNZHy>*Ere#o!r3;ae2v4~o#m<s)hzg5WuJDNsCWL<DNZ;3P$Uhq$fFu;BaFAMO^36i||ZJE=-uv3No37gy+nppOs$C>cV&awvp;8^AX;2X|MdaJ`Ox86la<Vm~yS1YLU;Vq_B%A}-<}xC@8WmfH$hzG)*=D$Bc1u=%}THo>TG88q0+f&VFd%gjOErZaenq{=8~puPvn)YZ?3zExluA_05IVTI|A)U9#(Ry|xG!#oS9L<!Q=^ZuvSeI1wmCtW8n$Xp!X%D<av|HY*HY?8%&RhyGwcGN(@oiSgoGC&8l)`j8&=BBXGl_)qgY0P$8B8gT5Vpbqi=lTOenN-d0b9s|H1t8+qFnaBve0b~r7P~Zk4qF1QfdbjQX!T#^2ld$v+wT+T`)_S3(J-T8oFsZqO5E>){MeJ!f0cR!<OOYTyI||1)7_*RDkf`+0#(=rA247KFhdh)k_~wF)FkUW`=pl}zaqvgvkFWvi3zzBm<|X-vh`1^?Ey{|&Vd{lb@<3S1Yr0;F~})E7afB5q`DrzWgp@BKz!WJtbpP4>cYzsT?y<L1g8F}+U{=%qUALDK^C(vJv2%+ToqzNwvVxGSrrj2c^ge;5|CsK8`>rzX9?s=P$8{Q8l>fgXW|ZUqSF-``EdYcKVmW}EX05W&~91%l9wTEbxUB^hJ8Y|qUw<eSLi*AJFkQ1;8<kl*b|Rlxu#@-14Q+Z8js1h#WP3$sybz%OTv#0E7wYoaTkGb`AG`;xwuo4U=1yUBK0#yNWkVTv`9n}UmS37ulA4*fz#CQBSnDa>xs*J*~V0)X*WrESycY8*Vikf66gEF&%phPH<^mgm}(j1uf%IBdV#+|Nt-Aa<=);4ou)&1TCkO=3jNU~M*nAHFKY-r0<OH~Iq)*y5y^?38D3$#1yRv9aa)(*;MbC~X_+e!D->mlj#l6(DH3cyZm&jPhC+0s;PS4Uy*HnhMQmo#GT<_E<C9G~*xcA)uY_5R?FuWd0^CJXL6{vCGeI)KRahU$Lgp&+xB;~uhz&)VT6Dz{hiM`)SMlGhNmm%Q_}rkvXP)|8rmz|ORrfN>8ro^K%|mPys?tOlh&_emZIm2ADxr8!gX%kx^F;6WIx-A2=A#mFJCm&Z03c1{I0unjy62d|a836VK{ROv6!+YZw;U$|MNqztlNtpeG*3ch@Zx|(2%Dnth58s5Mot#Sp9>XV__8QYm3?6`WsbJmO6{Dj54A-E*2%-2r1pm?wdueNr3+c-F%BNy{H8HG3ZB&>Eu*HFY3$2~51Q*wf#dhcsM&Atb5cXCDauV~yFi!EcABLm05&?bqY~#T9c2a)Y^sr80^;+}DRXL1kz+G1Co}EWMY9?{7;G?5%p0q*)=!K_HzllcZV?}_9p+P<V9C<(nDen&s4H!M)a|^G!Dyxfj6Bb>hOM2;aJOW~#YiUGtN_|TnE7~86PKVJ0NjtJ{op>7q~ydnNmo7UL)yJLcze8OlOahl&SIWwt)#t`{G^V=#%8UcOk`J!9JD2V5;^*lB5dqKdH$$Kw+G>r`Jk-hbqe{RqJ;~))?#91$@k-#xye<nNW+&mOhFy46QKRGYJO|vWhYpP-AWJAiVAPnTVI9EY6{~uqM%GQUkU}7ChYzi5UWU_k11L#!3a`LF*8Z6OcugOPa=*|Wq(46iHct2ghwh3!zZtKL6Vu9(ff`-n4OYIcdLXEiZF|>g@E(3bE%qP8_B@rE~%=Tanq?Hx&+KeRdW6KDhPiMqA+QQVad9yVd<BJ%XqOCxwx5STPlP&8cKpZm_XDi?3EP7OU9_PAGPC!92U^HSbQUW^*0)?=oALLk;aGwTaVnGw2L161xfFK(=!64-bNFWt}^ArUr!O(_)R)9ZaE<{Lrx;SELYC&ob<Z~NiTK~D@{LHegRM#R>Br)iFF<sVN~#!wl=`Jt!acDVq9zBX8hV{G-vQaAvC+#G)Y>dNH<2!v51(|)t0z?A>NkOY$Fp59mL1C;-CA^^#X<%IZ?3q{FegH4ynZ@QP~12sRSW{xGq`IU=?bh$fA=zboc*^1NKtMz!|LPFJ7;Ut+79rAb(HKN-l9!`$`$<9^&=;nUT0dJEbBMSg?b(=e(^PQUcJDoO!?uXd_VNh*C)XRj*hlzxY)PWrMK~g5+N`gh?`j(YR3o27?)<%9+?*g?0*Cgut67okJdkHAqLP;`xvW#*jZ^t^~pevPw--zqBLHA<9z`6q6|FY4stx$l$~<zHF?;3u+Lrt@vNvrmgtU&$ocsoDUGl{pk+93kyo{tu0`7h)Rmz4|0k${~$H;6DtVU>G^>Mht&!46je{9B*4kH8ZGC4S!pr199q<PC?ibA;z+)^y3)n^LTb+lOS2A%J}Q^W6^sEmJQfwIK<bckgF%RlLC`oo!1F8y01$Tbvm}N2`<qPJi#4E@0LgLkI5-{9nZ;=Cu-}kE<x8P_DQ%f(?~LVBBnsdHDqA`~OCsSM!6{l^@GRx-QXi~l16uruElKcfW}E}eK#P-{bBzmg>%d=+Q*v@>!`vJe8;#%CZp8c)f12O|YB6>5bj{X<`tcy<h3ji%TS_UVOi5o#Zp!iJ9hiX^iIfnS0^I_+0`dKOq;n@0Ek>LVTlV*CpO5nIIo}_YP=Sh1|J&tL)4kuL`d`yIrAO!!`u$`1cZqU3O3L}-Q%FhvbR5q2-lN`AAOHjs<4@Y%k$OoXOt|=Z_^DjQJNR%;-zc%)EL#l2;M&F{lQM^qtvk0IMg*f`R7m*H>4Q62!iE{@5RGsk4wbw?ALzY~kmY1aasSK768_t5?U|Kznm@A6_H!NiRpXGZ2Nb*TdKM2aYMaBNtwjX?e_l)#_W3X0yLxfK78cBrG&BzPlQ7ex-Cb$J{lEXC%a8OqOv%WZI%{2<){ZO5_Xt}qMxq@*#)j~pjNYy3v~ThBLHS<3kAMI{AvV}=tr@ZZQE<9L3aTViks<up^UZpxDAkjLr-U6H;ZynGgfPna96vWD|Cc#xFh%2o%$FLPiFOLZfC6y=1%g0G;GoKY!UPDc(WKTlN$4nODzXiugaFYXRt&7}FJzY`uBi7PUGG1S(A_nFlZvxDQc}vN5=IJvMhGpJj%Bx@G|?%k+Ynu3MhR)dr!T*Mp_FpECo!>Cg4EkP%ZAWrH=O_U;iEl!eyGnl|J^B<E+fm99l7Dk_rLJ*havy05)apPailT{3<z6eNQt2s%>|T~G8W<xNR5wz(<*2n)rYezrzq)YM>^q*(pxsAu<PU_hC{-PL@9MB?FNISKS;TRQ$B=jFbaFh3IDfWgw_7O-C`*r{Ed*)AJZrORVQJwPT~QD1hlZ<zeU+{MyF8r1-?();17M~uC-R*@B_2q4mH^$5<81sR^3pqrK-EGdO?UVa|HG~_<kq#=+t}qeEuM$`n5ZJ|MEpZCV<EnpEj!d?Z1ntKa3b(*d_MD*aaiO*k+=PPm3XKCbd#97A#b#AlVAO>)K!q2p>dwKtajex&{rE!fZ_wF0fFcnJ4fCAO3W_bDGD(X_+OuuBOd&ilPaId8*B9HdTZ*vs-y8mCu@|$||XOxMj~9U*HWcnK+i~;>&VvHc(YbEOjeZO)4xFkEON$sWJYBS(Yh_#j&Egkb<ag(4VBq(y(06V2p-DgD+e?D(*sAyjE(NQNOAC!oimhFGsQ(O@lXeqtTqHHjig7>KMjpm`20JMZLf(PZJXvl8FZ$>@6n~6BC&S))-e@E6hH<OI(I?v1Y<N9>zA;#NoXpSDSD)l1<CNEh~00w%KrGH8|TmsMQ}Csts3~N)}^`Ga`zQPmhdGGk>~c`mlup`c%wgaeY9+?O=_ds)U0CjTHg|2MH9$S2xWpXPH<S(n+3{$(LYgnMKzPE<V@sfj+!!hlT(<vzewL(h~~<n;;HAG?xs`rMir$f{k4v5G;b_DX-DQ8S=)K+MDsEDXKEImhWJPEomvd>#kZmt-)R3hZ$Tu7yFI_x)r0qBBdFu03gu-AR+_+bI{;Hd|V&cp;B239Js8r?2%<Fp<0)EiPl*Z5p=m&Sn%#{#4;{(p<eiGup7464M%rTM8t+-!qP2mYo@N2j#}ed!z}>-96@1=BUDc84GItrkP<;z{gATvvs463!&R1r*<kEim9wnntzZia-jAjOV@_1D?|F{TmP#Je1_c{XD5A=nM?0?@)*nNbxjz^xin`BTgbwnsk&N-pcIv%v;2fh*_#Sa=Tp|n<m!ChSD0^%k23Z)oKKRVTkyX!gti#akd*Rg@p;iDmejR5~OxOzJgih&F4&PkO`#XgY${3lVOkt#&<3H1$PrfI?0V0CK7v+@y+$oJueWa*A)sLDk=~HpOD4*=v4{4-QLfPJGSEv~OS;F`I@F%3O|3%4x9-mVeL?$qp?%eWa{HKq4hme0B+XYr+BTojxFhB=hE|V-y&gl1QM&vY~4bMUwMLN!HjMeO7s?bX^7n0{f$}0Q~59X#nk&}h)@dl%@UY;q@3Rze{7PX@;jVz3;reZx6)!nd)wsCaiSJhUvN+{Pvk;GLx9V?c3ds=NDyN&QkAT`;jd3#V%5^2)=>&w=lPnbHE_OS@V;Vko`nDR-&42|3LQDiH6bW_aR@2d-p1w(6LIj7N7Iaw=CFbP&M8n&iem8H=&%+lu1y9_G~{XR7%@1>kHY>_lI1SJdM1J<2HPIZLM+O#OyMjeeT|4B^Wz51cNkyx9$**yGTgOp3t#*ZY6LGD+hGkucw$(u!`Z2c31-mnTe^`jtM%3DgB!Wx9qL)}z+`?x!n8(W*Mi25DEnubloHkyqrotsyQ`t%V~$?aiFnXPyA`e?d5vS+)goEZ9exO++(BGZP(OH~8oiG;}p>x6Yjwmj@j+!4lN#WXakmC4i%88Y;%nZ<1txk@J5NHhtF#bD=Jn>#nZ$ul6>Jkup|;>l#7XJkZ;+tX-R_kuqC-lR6=m0Q+Mr=oT^BKUE-{O*^Znn6^<G#Ce2sk&l9l(mDYs1;J{Hh!74lBRqm8z!6!hdrLwKeaz+aOJ|-lvPiLv(Jz+Hp8-5btMZgCv^hDi=lwJHbqqo8E`NxmWQXJKb5y<f0NAEriI?bfe%LB$+niHUwaeD)i_QwSxyt_I8D=3(EV$YY2j;^6v0f_w5hm5#+;iq92T~quAj!Pt6G+IZGU`7R;5l*1wL2CsGkp3T}oJO$@crUk!+RII97CVnhRg*G)<4FVGYB2Gfy7AfRU&ejwW9I#xB7d$!t}rnEv$c@pzmwb>^z9l7OyjBb$tbd#b0_&bW3^SPB%FccM?BRbXvu7X@XrN^9$>s%Zm_xkVrZ3@E_`qVtDR@0CB`CU6R<009-S1Kyt@4~PH;7%~A<z>VP1fDU*B53Yc=_k1uvoQ(59p<6fs4+lGjfcXI<_<(zG$A2&gY6h`>K7FtN4MC((3Zzi@5Ge>60W%;!QWOZ63VrSX;Xyw56c`a7<_0(_3#?+n0Pz#XhmMdCUOG?~2I9RbC53Q!7tkP`Li|e)U}#hj&?z7Bs0l$*3Kj8BI&dl!MN#N{&_EZ5gOPZz?eH2xHhk!JfR3O~o6_BZqz<toW3g;3KqCSYQ~=Tuctm!%f%!T>J;c8Q4-If&LYDyL2w|5x{?r{Wyvdrzs*{bxr8q4ep@?mYxxyNTu1XsncRj8PTaH8(Xx&NgCDc8#-S6FLXvN#<k4d@7RZOHhxkz1X6%%x=qD401I5m-V#}$6pFc-m?i@+ju6}H!%oCL&<b7A)ZM?4CR$LAWPoI7kGkdDboNHnIQs1lmh)Gt71YCGkWRD@6c;Xlg<0jT5C!313WR8{3F%vBu>8D{3#@YD&@MurkwA1kvF*9{Rz&^>RpZZ<U|;nNCLpym~42^n){9RQi&_aGdVXAS~D8L9Xkp+iiYxw2#k5<2Pxl)(ubzQ$^H*QUm*<*bMTfzac?_y@EasA)qO*_hL^d|x98kWM(bsBi(jqkWT#98yoC|Nch`DAENB&4I##3@i|U1rPc@>i1YN{n$?jCW0K}V+nsc{zyl`Ik*j+zfK35ctE1}Nu+q)c~mjs?WXAPr=<?3<thm!*{9Y=uj9y)BltW%xAjF(Y<HQ7{(-D`WoEZfVbjot8gXYb8*N7v@liRIl@%Kxudzn=t^y-60DP^=eB!K788Uoit;l+1>Pp2^?dKbfA$-WIsf(Ii(p^$+&wh0BR*W*4%vD`f_c3f455`cq2CqmoRGj-wuXSq)d{?v{4v4F&f?p?XyJuB9*ydAR9xa-X+GGQ!m8j(Rxv~<_0MkGKARZ9PBNBl;8YVFk#`zxfp-2==kHz#zB}`Q)1(A#diZEk<000QW0098c<#YpOjMpl}q_Nz2=#~YKy*_NJq#s$z#OUY18zV9%yOqDC9*JJZqH?mFZse=(GvIGLP&g}$k-0k@r{r%Gv!D4Cw~)5rAu`M4@4d}{1~O^badR7|ji(@eTcK0I>*M4P6tUY`p^i^%@v(2Q?AtHbq5Aw{=+ya}<a{YR4Wku!N3obXb0P=gdxf;=1cB!zR-S5S1f7F49!G>sY?E_xUZ``IMq;U5q#mz0Q&$#3*@^7%rVt-al)0V|z8B(@zAc(Qym_Mc?tDn;Es>=OT8dD!)Zi=?^&9+EvN%d5eafZy#sCgQ>P>~A03mo}r4w)>h%A%O!KC7QQ`wl~#I0G*2uQY^HurUyF%V<7Nb+@zK@aWlq_5S_T^|`B%F48?m5K4fA1}8;j9ZD|sH%~I(|PyUEgmN&cQbVsGkXpY1$gvpbsqPAD7BO>THyUx1Ug&N?K1+W#@9jc6bZnbpE-tkulm6biTcG7o7~z6#w%ZXrAnBz`s{4v=vq7aueXO#B<+a#^PBun;?M$@jvoR4W9i#pw=C)*9CL&0RqkjN$A2~N`+UXiwQheY?z+?8`g{Mo`6Cul%k_a2Q2-HnB?{bM2wEHs%)^Nl@Zhgdb|9533J^R}(M_%vZ8SX*J@m~(dK0;pWdeHk#DdKLIGaw1P3@Cb$${_EVZ^t4)zIw?StdOHORw1_tXwyUx7T@o+e0i-E_Ez08=r(_Y6hB?!3y8Xp{V=djX9;GX2uFk?y$-90AWKo9s9f{nORVE`}eX=e?;rb^j1CF&p(rNJXfnq$xd-B)FD*+%kG%Z&v?L(&@FQn_l^~{5}_9tyT3#;5~W-!K;g0Eww7?v*pWbe4+BdH{auwWeDCofNY~-u)*)tQ6|H62W!#ptlt?<;L<$9!Aw5T5FG8!v4S}``qG_Im=<>O-Lk7Yn<pjk|RZrjN&bRd(T!K4^8AE8z+f;g6X6EWm&_MUjn{H%R&F5}s8w^;~Rb1dqV>F{5o#d2k?D<&|Y0Z{~Bd|L$>MUBG`dL{^oyMbqKpzjx*FBaAGEwx6CM*j{K<8%UC&`h)oSXI#n=m86lOLxK6A8V+KM7msRCOl5A~80Zu;=q0-kT~B1BxQR?+_wmCmW`UZ93>pZFmewZ(TKG9TI9o8yOd)iG{8^2$iwK#3S9wrZis85wyf7yxge9>Y<J{oh{vIJ}FVTn%od-Tl6;a(DO+u)-3nX2iN<`dA&r5!_fvN$w}Te8c!qJQ_vRlTJ7r40vBFUg~i%IGIU=>(r_>vz7fi&NAeo<%A7pCUF#YMRsoOP{7Bl9oVB5~vto6jyku%jawY>4AO)~p6!50PFCaY19P~t1O}+5P*fBU5S(PI7k^r<kOp#be^odBDP3@!OTK#R<h(w$i@m<ou=cH>#XhD1|7+PQrAR=~CBGqC!;fj%chtZ@+f9^YyjJ7D%kII;tiA1dwRc^=wr~=+&6(+WD@qoX*|C@6J`c?A|A0(T#3<-+!Lh1=fNv4k7g{)-_p!ZHJ>66a0*VjoekEAeD?tfSvC7#zyjcxb9gNYPuKlN0(Mo6RPQXOh@w^JYxiunWwbH}s%H(-7Ny!b>_jPYRRfAkzGPnJ3COEh7ft~fpO;d<_JPjDw}QDbz02Z1qM{wF}4Z0H@Iwtq+6HAV%0mkL8z%dJi_frk#~=*cHhyU{=)e;G3{xWoOt4gmt+^$MgCN=CBrQ7{4s@2}@F9gY04ZQh-0dQ&K;IIv4$(c!6sqxbTqXrrU)7pNv9+9nVqu{Jru#LA~af-3N?j3_z5dv6j|46L77)fsuxsO>zklfauUj;KBplYKnx;R7cht+msMg)`{Lfyduc7>^^czmy%sHO0HdGCK;x1sMXxQps<Y1H*u^8U=$7$#ClG&T-y9Eb@Lc&)K_ACs~63UH1gXC7Tsag^F%IvxE}T#0bRYju(DD5`GX3(<)OqY{x_(J^gGsA~(5X$Z)+cIwJ3E5|nqRp!oiGm#T`Hdc>RO30^$@q}YxlW45l?PIp<38UqcD>gARwU00?QW@bsk6-TGxU_fB^jT%l)K~ZHX5$%DpNjC11!1gSE^~-55iq)fey~*c)C}fWqCoY_Q4KeW@+BAP#JW-;|g9X}bE3PSvDHga`pM68WQIw(5o%F(xIGg`*w*g9tbB+r*U^MfK<HrCJ8%`vnIm$%#L*xIemUf7HS;(&osSId41%{T@o<JdP)eL|)v_SS0T7e{F^?s8Q%S0ZHh7tB22j7p4P*VCC$1x8=vZ&Z{*bFW*hq1H(Gh4&Hk|2-KkQ{juCg$kF71=4`vsgPo%~b;&{-sUCvxo>z8=TKnp0cV^2wz5|R~8~mD<uzQI2&a=l(`SKFXA9*m}i+ibNV#B-^t^R5;n5C;$<{0*&WmkT=z=aYPOLIFYH5Gj26C_hwcOBt1Qh{DTP#t#reGRa#8@=8>oR5izGu&%!X(^QCPS32>8Z|DM6cjdSI@bag=wM*W;fcV!qHRFp>yQ1??vFb%$v9v6&b^Y|_+21-ii~ox}rTUG4Ml5I6K#(~GBcP|RqtE#o^oc#Vm_-vv?I4%=ZucRWkX$aa8$6R?)OflYM3GglN7DO<x+XE?Mf?Gy?)v7~F_ibalYR=&ylSGwVPCDR-1frSCUO4}2cFtR3fdx!bKwUh^IF#r!>QY}h%r7?maG=c2wj9}z^3N)dX+_Bk768FHF!G$0XP<-&@-f|WmwY#60F{1l_qVeJyLDVe8zMrj~K>~^s=#}5eTF>cb$%9bM1yj-DYpuCnPSZq)L8{up`35)&lvu<~6)RZ~d__PVjqT%F8rQ(jE(emE?+&VR{*t13sY7Rjv0IDXc39|DGDIcO*X0`i2cX491YQ|IB%pHaqEEtf0qNo&&y;mek~OMfh8~hBu%YhY0mDq<=t0&DED_L2J#n{6P+ckrC5x3`5tk}llbjc}#olCTnGB}9>JZ*oY@ZU1tsbCxa{nJ8HA=1`_)r{86Zu+H|2}Q?!H?Jd?Hh>kUUW)H8eA8wZPacVq<~?h<Q#=s8PvST|BI@5GeFXHiv5&Rt4%kG%4fT<J5aeGqL3EekZ!3Hd`Mt3=^!NQq6?JwxK~rx3@igAuMB{szXf<8#5n~qr-HbvXdX|>i18?8Y0#BG-H@CQ=LOH7QGvG+3nCf`vC^CcDnmsFhgfvW&P5#VsyGemDM^z<;Tk8w4*SMjE@G$lk+2Gg!BYNr&Kv1<(l*p7tBKf;6LBI1P)?^(@PQ2ki)n30tN8mjn2Pp~BWK9^MC`~eaO41VfoNc&ijCMzDu=_<pfB#HwpIj8JM0EH8%D_^&|j-{+yj?Kq-}KB?xVVC=R39^U;&@MzbgXV%qT|A{5VHVRlT>C{VFekyt&oEP9+u1ChJgsE?uX~TY-YQZ8wIGkOI6KHSUp1yV#8nREEE%$~pFfx%8Cfc#y~Qf!|7qacS&R|9Q^*VAvi38jy7X2@@;YQj#Q=>Ny&7yEtJE87$Z5o8>bj8)#{xOZst|%cU)d(Gml9mnQ-6b(3D)&t990(+!-Lhxf~*31?en8Z8<+m?ijsS3j;JTS{)!@k#c$O9@z$YY}s9DwW#AfOV%(g9H0hY05U+i+=>|bnII%5($7lp;*$7<DD`X9Qa(Tsu>7wR5OC0CjK03=<S8U2ey7lc!6Zo4xAZ(E@uU1sYdHiXi-72Y>TQw%73&>Mg_r-tsn7Vo>)<uq)y18S6rVcfip7FZ#YYE@hK#*4Ci9o=8{^{8IQSmnH>l4`AHi%DjCX5isUGfDe<{0MS!KkGh9((dI&)6+`L9H9q;foWt5kEC_zCxa<;1_iI2CvMzob9OHqU%Y!oGfPmVcF7&(<$#`*`;IA7O@@y}U<(JM7P6(dGa^jiTuv735%Y)QH?U+^N-?I$i56jLc&jF~757Xt;D`XB4Af<|OQl@39Ujn8P!d*v2kuF~LxL*Z;>QNWuse{`M#;oJC#&eQ*neJ4>-2gF2^oJjdnCI@AA!33+nRv$?X<dQ-eV?zM+DO~^MSl5<ly=l&VFK@z?<F++*^arB~6E)-FDP9Omi>?7Fp6}e-W%+?rs0mQ-+~F%8GR%1AVMhVK94Uyu{xc6l8oz1`$C$qE9YF05Whu|d$WhAuOJQlFEmS-@Ea+}$+O13-1Dy@51Jw2N-Ok^{kT&u&4EqRG4Jh^4?laWw>DZYAYGUxuYCBiGFg7BXQS%rsr2xhIhnj@E2UIISqFZ&REGiBkFz^xzST&HNjbky<);ytojO!ONxO}`?1s}TL09T*=&4`@@W3!;lz@ub1vIBk77w;8(>y!hk&(Sr~RIR=>QHD4LRog+)eU{r5b^$;s{y~Pi$Q#B2o&gb@glA$!q-<UM`@drk;`4jHzJ(Qz4b#{&Ly+Lj>HKLxs6G=;JlNR`z2fQXI>$FOo<Kv+FknzOZG7V5iD->wZGE964k<=b(lT|@q*=47K;A4@xkjWHTcaTNVB{4oI&f?hxNdKon5HtFtn~lyp0li{pOs9F|1@{$?cg2F<;h6aIlGxdgHsyOn^i*cFSjF8zgFR`Pmbz0t%*p%WfDt4pLFH56&2^0W5mDn-Fq<ouL>&jR}{^8IXU2Q|L(vur4{~&zsTkyn%?N?r^F_7%O9I~AMt=CE6u==yLn1W6fz4chrdqUwNz0c;WJ^k3>iNR>5n)Vl();6mFY5=m%_^Da2(UhBUSo@G)1Ul=F3cdrT9UD{1f~kUj<R5O_7qS1K}XB$2fO87Yov{P`Z48K}Q=5<PMfT0+INTll!}^pfn>27yipSdWi3-eL$j~^kG*48VO1#U}c1PqI}q=&64vixUZjp0%@ARYMF((-VgF*z<~*j-X;AS5KfpKYx4?j0xyLVKr<r%w;2u~nb(WoH)YJF2lG%dm$Z6y?@BfArDa~@EEDcFDEaZ`Z+Y;;dSe%}QWj@Ud`3dzX%uLNGK$O$%#ch$^3dxr)Fn+zN`)mcsaVDlSfp+KLbV^G{vkyM4`Lr-^A(29g>I7!_8<t%zz7ti(<{2x2l`Uf>%)17Dg>)j1_8*rxdbr~+a0cI<ZjhTwvRR=pDHN%rUd7|)2dcR@mmdM<%M1EOhdfU>zaY>sNc@NMSEX&82sQM3#e0a&Q*aJh!Ad|t)IzoLqfN5If$}ba)Z|;vV3qXT7V%8FDkeC{Mclone8|2%5sv^!zG~F$zY8WrTcbOu=q9W$m#r`=RJWVB@4%4q1~-av@}DMD}0#DpDaaA`g;S2mI~O(<c1I{WEPQg=V^gx3~gvf?XK2y^x@X+A|fI30Z`Yv1gw-aAq`gs3i5KGdm@IFm)D`MBKD>*mhX;iW>G(B1GSz!z3@+WExuQc@Eio`M)c%QUYnqo!D?9egP*e|TwwWr3(Di>5kXGj1rjM8kKnuq-w*D2u=9^Oxb7bU_^mhx`}cZSoEXeF{ZQj}i^nlNAvYZ$dk;}>SYO!I=(t;`yI7Zi00nWU#bgx>na)9CI<0g^xs0=)0tg-kN`PsY&QDS~F7)=0M1{19emI85y*nqX+50ltYEyU>R|N~u?;;5AAaIjKjj3c7raKJ9_vU|kUagZ*l5OV6g|lE6Xn!&)tM+-QoU9gV<}-lo9HZ0+mCL3L7!4q*CaUpcrx?iSbhbo+j}W@CjK$u<uBWikm@l5ZZB3sn!{iYcr&QH4Rr!!Ik-k4X!>3Z{09bM1^A4mOk1hkEsxc~`yJ!>u`z>UJt69G#@j*c=iv*ibJ;WdAJp%b7Uk(M9I}(GlGXN5&q=rc)A|If|%MpZ-prRvoLr(E<dYKg7rbW?}b_j2tI&Bu7tFvBY`UA=*Mb_^Zul5rS8CRV7ukeuc{*xo2j2gif=yvj;#-EwpDaxPV#wI50+Q=?yr`kh$Z>st&ZY!?k#1*u9+X@CEvCJ536<ln(hTT>A75brM%R{i(_*HUG^$V?RQF=3!Sdh_tG$tO-lly}~G#n6~JJTLDssSG`FNrwiF{Z+Hw=q`E#})secyw-x$`%P;NanNYOb>y6#QfSiYw-~*N7Y=)dZ_v<3r#t8bgUUtWvvR4oY>VIArWOil!9LRaaz-R6B0Q>P{1Z{mva%obY)0(<}LQo_zjFg<7txqWx?V3a)#4HuDXO*+YRDoM(*|_V{R5;hICr&$1O*Ho@+(uv6kyq;6;epfG)?6%>M1BNL}^=h6qZb>gufeKf<+B^@a|)sf60XJ2|svuh$>deCEv42o;+U0DBEI^`;silf4=S?T{k^0=I<VMis>0-pD{F|D)Y(K#GWY-tiTGmry&SXtPOhK~cm4)Ia3R1CSO6pw27p*Si&-Icb%<q@wIh?Z5yzvZ=*yi3j0410cu!%Q+~X#=k?TuEp0gwZMArXjXs}OW>Pz1)XJ=#_$Y!15Z=x&$WV|&kUX2i0{PmwbRt^Zfn<2>xb%$NToVM#l?D2=+?!Z!92jrkL-NA9U<IF8k3lc8p^E2nSYeFDZj;HUKxB2fsn7+Jo0U;tB0^-=lr5ZEEdR$&uUyVGDV@P9QUb?j!6c?#=yKNHAbRicd`E4jl8>J^*ExpAXIb1-msY~C{em~%M;#{e^M?E0DgVQ#r7ZzRN>Fnt4fE>6|IUQA^~~nLRbMV3H?rIOY(eXm$IG=l8*nt&)-LoDB;QdGj`2wg8O*T|Kb$`nh%=!`7!(JKOl*30g4OZ$v6j8vRhS$9GSjwfZw)TYO?GJ%6h-c@5}EP7%DD-R@09$8CYIcT(G!}do@Gb7Q0>Pgx#yU)b~&%Yi=tHM*z4K)T>^$cUPywdn<r36R2zXhwr)Gn7Q_zz<#4XAqx_H`qiJTk<`n2n05w-xuZFC;jolhy?nV#h-m7ltW(c)8A${{*{Pd0Svp2KT4Tqq>ih+X*4Ue}`chVM7^#Lds-@cIiTRkrrtg?_hi(A{RR*nW0{n#zMf@b+TcJdcD}3S;k02;~s2utcC_wuz=)|U9=RI-5S7tRg`$zEm{i$As%D=;*M2Bi){FYZ{m;fff87YbABdLyC5>PF0-PL90%8M??*r85;lOXKU!S(Dy8k0pLihjy<GFsb+f!iI>`{mNbCs}9GQ-C<C-u8lY?--^CXbP!AoI6TrPf6PnbiB+~rPjiZ+N$%tI37^GI`CeU8o0da|DHk8)4+Oy&piR3pugmd;>1d!u&3*+0$HMqBLUwe<XKS9m1Wma_*Prcus)V5VAPs~d4^>Ks(`gSf?rmhhAio`g)tyS#T<ny*Kxjf8k*9VAPE?egHT!b!sRXT2z-!dGDtP?7e#8r(8P@mBbTj6Pl_7@J)k<7_31ePtbQ$RDAqvCCdA@F(oNvs)3R+M@{=*(6iRhh72B-HO<rcr>A{HFm7|jm!brHN=R8l;7})P2*_hUT<$J<b^$f5>(3SS)ng~pkYlRQ}LNbixx<kvJ>|sqGYnnvC);0<OsmcZ6*CH%U^(cyrFg^Q3{Rt`j|6s9-g#~nEDEs`QN9*u)==Z7^H`t!|YxBUj_OturAQg8Gvx?&tM~b~ATdQMsU*znAz;&Dwe9L{zcfk!tce>vI;+-EcikT+|mL*x5iJ}T$E(xAOI4dN&g?feFYse+r52tu0TE=2!N~G0ncNMt{fO%>&N67%ykE;V~YRSgEbEUd<O>JfCIY+6s0}As_-dv}z^7%_Jf5|M3R&ByOxP6LmStAIgg$_*8do0{VE7+l1Ecw`gf2F)GomG&*iIV$|hoTqpY?OSiuT`K*&`#=o86nmEY<$;0jxaEaD5zp)GRD~l0-QZqIH{<X2KXGre#UzOmOg~3HuKM+IzO?~-B#!lL&3)`hB^NuBXp<Xw>}l9{nniPaE?HVJ$!dH+(*Z)((ES?G)ssyM9$`E6INc(;<{zcn1Io^cvcuUS^}Vrh{eFOA=C9_(+fdkLJQZ|=6VMm!Hpaep95XWUfEQ4CR3@n6xo6!hcVkp43>aAEy2P0t5Mr`0u@tUkkS{&*`I=0hfb`{H&GLV&EnG`VTt@YOZT1;W9AqMBLUfhBJE^o<KDtrjZ3s}f<50M+pOw*W5C~bd(lB`7@it-ef12)cW0wE6MbIG7!9{U1MDuy8MqDP$uECYS)4BaL;$4cQ@#mOd>kLePHaiH7&;#+=Tl7aI@=PoMo7$H%eTigzCWBbncPzpR+?AD8?JY-_1Gv_VD}-xMFO!MPK42l6{CjqqY?$nS^XrYS~WY=r6Qw!!E=Kflh1$?aCTD5ijMobf@6`m5u|E+o(cE$%Lk0%#}NRX`Ren3&vEK12Yt=t`UsR*v#pPy+YdZfz~$!nM`lR?Gn9c~_;aE(W{_m2c@RT&%!8@!nn4ib$JGF=kXWYSPglQ@^9>F!?thtrxRaa)ZGy^|%FRyB%wjN(iW+Mxu=5H$kwVF@R>)kJULwiSzwC6>f{o+25c<e0whvaF#C~un-_Owkm4l%S1-$9&cR@-}?D7`>g1Y=4{|ObptAcSLofw7Gi$&E@!%jE*H^f8;+F>{1%spRv#Vk5~SYzW@+eK#^8Xz4JF^{Xc4$`N_9FV5am-SqENeQU+!De-}VOga^)f11gx`Qu5Cwgj_aEm))dTNLYjKfr`WqG~ZB&jTvL_Q4rQ1RqO<Sm@Ii<^A)XFugk)ME&?P?R&2jGlBR<B1|)&3u{WT5<<WF=kUeCEWplFdl|W&2OZ6_QR7f3l-lKPF4EKP;x_`ggDSRT<)|qRlE0B`5DdYycV2ZD7I|=V=pj;2JQ~(?>J9uNM=7x6Y(zs0SIj<0|>)w8ZtAp31>)x++LtPu`i+s8OT$(+M2YVHDB%yVgIi$B_@qVzrGY;EZF5r?&}N9Q}pgM+n4TUw`^a$>rtb!^XmqXweIB>^Y@in+^b1AL5JwLed&<!yJ9Xl`9;c=k}E?H`&gA+2?UXfXmd%KWK>%vq|NZ=(pks#A4vaM>)aqnjDA**VRd!E#DD@+Yvp-w33!Gkiu0?fG<c$1c2P(ayr3rkiE{zeDRje%R++r?k@)Llijv;48Zk#tVMyVPnm-Jj7)4ni69fQ>;vaNaRGpIYEM9}FwWd8>yi|q}%G6~-8dzou^*DEixd~O(!(P<2D%E?5fe%DpSo>@HDm<WGXBb-ju-YczFZ5R9RI7jmg0g~vgxU3gY8Wo%@0L1TOr_=C2&!>H{IrQ_uW+yuRX?d66hmgcrC(~r2!pM+k#K0^bwS)j1$)vM=a%B2JuI(9SsFaQ{)+hfsz=B&k6ylt2kgk)CqbfL0n)WkP?K{gDl12Yx|1^zB*fBp5EJ^Zn2|5d?_`5f9}EroV2;O(CrO71HW3#_12LIw@V9x??MVMiittci`6fM^WhCO9gZcW`@8NxPMf7)JuZ|TDxhtMnb|MSEVL!0pzWdn#aKZq)kO^AhT;IR<9t#u?%D<<}BbH_~-C!g_(e%aq1T#F0Rd@L1q}X4M&4;X#=R>g6>r(@y+!*tv*vDAijQyQzJ!YdC2L4%7h)Phg@jw*z@b7jN))FO3*xaBGxxgYLMvRv<8Xp0)H+DC2;NA2hAbBMnY&vR73E6FYaGCFJ^av)iN>Y*hIX(zSiU#EoS+_g}J~n$G2OpXbK~=_0p?jZbV#64vr7b}9Tkbb*JWmlXto2Vr{zOsd^e1JSKfnX5fN*!gthig4u3P<7$Y5?hw}`#!DR3FjBYAtts1E}Bg5V{8iAShS7aX5s?Y=o{lvP94mdvjhm0;K5r!0e8izg<`p^g<&v9mS?r5lHkhr}T90pTLl8Xg`8z3DCo9TpR$K3Np!d(H2H!Nz97x@6BP=am8xtJ_n-wN`fYh%7`wxF$-1Z5d?5hn`H+D~@(=aONq|oSUiK-KMigg#0&N(G>1^m2TfiFM62JlL`B8Q<?@%S%LBx^{R&oNxYiq#zhUW<)A+;(<jNKb*&{*a(g!X9R{Bq6;T%R$Bq4;5v@$^S@Vg@Nv)*JmD=-#JLvzJ(YW_}x=K(QCkBvx_v1qGx03}5pXx>scR&j!yYfoB@7=7FPAsHAvCmk5e?@c<GbK=VE}?N;WM~z!-7}plh_(8ph}l%)M3LDlvb9IbK?*CAT=s6^+fZ1MaI>w#^%w~LdNVEihX)vPBmkp9v34|{5MmCN4htBNu|Jnwa1{vzI$DF7c3-$hy!Hfsy|f2Qtn2c^iekbPsT6uD4KRVQ5`YNVgCs|-Iw~#bc;|Bhh*S`D1jtkjalYAqP$l9}>4E`mBT@iz8wM3_GI(G48Z1y^aEEkJ&*gJiZ63P>jIc3tZL5Mk0ZZ`93Fx8mH3U8IhAW2Im2#<rV9ju589Vb5pK{(I61-NhrPca20Ve^;2xw)~J4|_2{0&l?AT@~vSWmk5bHWQJQ7u^f`cgdfUZ_RGvefN3AtN5eU10VfGybe;9FV%tV|w8nd{=s{RF&^DFP|Y;BtvPHdg5Rphw;Y=TxeLNw1qDN{PBvvR>=3n1tG8@TUf^n&YG0ZyZ25hzIQ)Y5}wTa`mjS*zaLJH`~?@*mcP6c-@pgN{>kTrDvokanm&;A83vo(2=&a2H$|h97{FUPg0;Pybn&`qrDr7>EDQoGEVM>>mziJ`4M7=bq?^-S@G&*r=9nuemly7n8+HXQ3nlMbN%p_v^oZ{4**f_dgzH-pe->GEj*G6Q_XIi2%NR}%mDw!dm^3oSIAJhd33X0rMHTvq2M$~)8VZ~Bh_uUH65{cj+b|6&Y<sxqYQa(|Gs*_o5Kt^xpOQL4P>H^qZ50z^7f2}wux7haK*bm540mgJ=V^M@QFpRgfo$IeM_Uy!;_>!m{#M_~`A!F{`6pDPJD6~H$TFi%BpQrgi=o&sEEae8$B#wSuAGq+zTv9-ROC?R`^5-wveZAKd%;gJ{mcF`(cgmL#Kf6~;WRx@QCY(OdL7V5$?+%);)wD=X2Wz-`;mlJJl_v*rAtm}S_SB(D1Xb56LqFO(vR#T&v-_-%K{!k4^mW9JpcI_4Ujb>lQ?Px81Wa*=(Jm9cTQN=pNdA8gNjvXGTR3R?n$gr4;tSq=$>J`M(>pzo^`$E<w(>OQ3$)cd<LM^17VMl%q&v*`@%=sqcaE36LRW`T_wa2$Alxr)xB+hsp;4@>-x`k6dVJ6<l)d<1XeV|QK0hkk@b6kFMy;*%dp786TYrTu@oPitA2mP@&4wWAc`mqkYRZ9SU2lKuN?c;U`%WH*yHJoTV(joq7><XP`g)rXs&;1M#Hl|{FQ+6YUT*F_l1SS(gd|gOX{3h_E-K;iMe-epBrg3VTL_W_7W<X4cXe!ukd(<zjethA3#TZf0P3vJ6w&E7#;qKg4U4Hv@3lm62+^UiA38N`DD@H5)n)QKmcN9J`bk;j3$sL<<3}X9}{9fNcPfL>K=6F(rR!VhRgO%_OPI27OGO_#9tg2I!VmkWv4%Fyk_gfh34?rMU5WtWBU3iizpf<o=ohq>%X`GF!C5Izvb@AEK4X)Nlx*U45VrY7sUovHHnGf^xE3dM)L1eOp>1CB<Rd+KBN-gVwXopdaYLT`n9mmm9&`@Jy_k5ar+!DhZ)#a#mO!uLD4BF|3{o$3|>ku`E42O*1G$_Sbk$<u6%}cMBg}M)*aAE5O(=<FAr!ju=)60L7PM)KG<f&cRf`I-@PBDd9ZP#ai04>z8n4V+PgIad!$Fs7Z5sIdYgDfp39Y};qJDTg7WQPvH!{+@JPR{l65YU6QQ~rafmcozID(0Gkf4;(MsGYRRsx~cx?yFhrMMntVAuLJ^AWho(#FRFcH)|hhU_@GT<lsw;@>_%Kcj0mtcNe%F~4&9Y+<&8^k<JL+Xa*V86_UlyT}Y$60J*(#l2MgjalxN7F4?QhwZTb_Yppkb6zrsXWWhXoO)P<Q|OCrq!|-3)0ilvBURzq(ifU<^k7b;VIHPto-?3S<yV6xfmDcW}?=ND<NkNP1?aIItZbjKHD6~?+pbUL=ifK0!Yx;C5<_&mvbsidehOJ2}GbR7}CvnNOWj54y0`W(|<8YP2w+kZ1q!e41gi+;twH_F2(Oacz6Y=(yVo(FHv%c*OC^fz!0I7(a{c*49^1wH+nc0iKf|?eC<xTCdvgN)XCN^auz_78miUCnhRY3^Z%C#B^YpV=ikuFL*}SHZ;x0s)+Dn)KSp`f53jf|*60To8tgQB&zrSQRhEHOMhEC05;KrN&e=b+Lc_UdHZTRKG!E|Iba7T!k}W;9Sa|9_Sf+SDD*V;BxypMEiElXPk4LwTl7Qx*(RiWeg_1|RJ1;9_VhO(>lB;zO=BC>*wO11RHYTAxqZC$>=z9J(m-&o>!p|2F0Ro|&aK(D$g94B(lTkD0>WKM<mq2VQ*+wCBMAeY?Cug~p$;@|Ak9RU&fFtxQQidt0##ijlaH0P1q5f89`lTeY8*();m6_Gh^i8WZ<O(*|P5VrL%-}PbB2<LqiUTr7J^=N(!<PH|-P9(_s8Mp)s;6fh<juz&>##^O{4^42{h4?2x~G-HvWuR5z;}=BqfPW!&inl+)oN@UA@~3ML=YA(E(=IkL?sxo3ySt?Ubc6ToZGAQBwwL%#J)H@5uf#)>p?f)qu`!S^Ql;ds(P%pS;w5hJ@}|qC6$HZ28w?4^<++TBl>Uq$m@nsT}=(1Z#s@{g@uWDjGjAiF5WpN_1NPc<<dd6;Pba4|Ly{~B?Z~m?ytBnIjzT1fK%`t>SKI11u($m>@*+~DPm;_1RayS*b<|+7D+EQI$)4MdrITE&92D);iyQJj^mHNP-2@lpFEls@q0G@(M3h`2$3T{%B!i17-j5@=Sc=g!7a#)qgx6XF>qL^za06Q1K<-rEw3ThV+p9MvInrpW3$odik=w;qpFDaz0_mAQ=>W3V)he!1oy`&s8&HvENYfVfp}|%MvUZRywA8k7cRt9CH1lYLcL$<USxELLZ({HK4RAA>*;ZM*sY#^r3m0)c;b{M$CxI5g))~J_GC$?@Q3@~9e3l13#L*-zOqiqS(cjV@J|EjdT)efSG;^cuOan?c8`&^&br5pK33kZrN&n=$?O8pDE=bP#LSq-V5Vd?ZyX|7Q8gyCnvUh+S6gL97Jbh1XD|?PZPipOYav_ITY7$2D~ZFcpzgBtV@RjYC(V>Ai{MEYW%h_bzZDDxHPI8>yFw)7l_O>zITy0~M*Zj$gAonFg#@1<vLpmA%Ufu#6xWvtVH?Z~@Th9(c9w>MZuIBYV2Y#NnW?);W`Z%Ht3``YXQXdN@EnyD#9b#3YNzn4m*SDo^Nbd|@SMv7rtoB6R8}Bg4hk7gJK|N5#nhYa07?#4fg>2?{pK>$J*Jl}w4}oo@_p1a)<;$PL!US+v|_9Xl2?Y+7eiw>D4QMb;qgax{lH#)E?uFv-;lfP{47!&Q~@-Z%s<0km~#)8&AXT+d%FU_7OAo5(U0uHcv%{;r8^#?;EEG9oWtQTBf)T@2w8)LGwi@>X=>nD0-XuL4yy9T&V-!Zv}$~Y2lwH}!h;rrhi%>4Nu<t!P~F-XYrWBj-EIwMgJm_Y2x%Z|x+FRd2?{elwV3PjOkg8^J^y7%p-8KQAViu8)K8k}m95cKHk}~zttQxzmb~ByFK(`Ms`T--1p2W1<=AS7yHD#Jd%m)^;6<2_lb6~Y<-U4y7QY3df|0oVs0wQ!*?u|aWU{!&7AIR?Y>}DaE%HGb#QImkoetVP0+49W|1cC(Ly%PCg=OZx7uR$=BL7bM9Yz_>pC4Fbe7d7X%ak&c)j<js<f8FmB5y(c#ViCV3L!j%c}fTG<6?@m%C>ypm<i6hts#Ad@~J(3jleYQCI`^O(8i3LhU240pypi#v5BjpVJz$<ka1C5%(M_mwTo=aU+&&RFkrOjc*oyecZANjrNpRgKv`5=5*HE&QxPYKe6YWh2m-h1CFjTwN~IFGVLLDt4D{Cg)IIRF*$K!(R{p|p=I_z5B|306oxErL(BO9W4IAngnJvx@ukJfp)0HkDCzXl7>8hZ9+aq}t6cxX{xoK5#l6SE~zQ5M#c8=%XVX?FzL%l><a2yjtZ1J9VO}L+$)sdr^<LSK@D|0%R9hBl*rA8;K4>8vrW}D9>=O(wx96A!gHK^4>;n&k2F|vYaAzqkHW<!YQ_|wop&2zfO5P<$lRwnZDC#foi80IN8clLElYz@obTo{1|<&APoB>nd8ybF8*H2$Yw%Ud+Si;r|3mFTy`NrCQR@$+_Qc<|bpP|$28P;@8%aDt(nICJX>stKV^QS@{xfU-*EYGZt;U1j7knnF?sUSAVa<+i+J^A&2!zRey9o<-CsGx_~yDqunolnSVj0?wgf<LjZQWd{PBL1=K?f+p;X;{ZT9Rc5FCf%Y_nAi!z}2Tk%XKa3yT^uv;T#F1@M7z5nm_2D)`wjcmSHNW^d3nwNyR}+yQ)WaBXD}fFhf)yt1RzB{^R<w##Z=oEhT#T$hO){1@?{C$nQPJH{eeICsRFgy<D9n{g!FC@cYFn+r6$yy16|1u2(n>|K-j>g<H0pX()6TOI4M3ED)mr$)T5!R)yc`u=Uf*#mLbqXKi$>p-Di;>6WOqGNk@K-Y&2ntNR-~6&$f58@&}XX7XC&#-?bKP(%lBXxv4`nc%O>Ve#RVy%2r4Xlz!!>r?|+8$8dn^|H4&Y1;hLElYNJU16s^48tzPQyXvIgTxy+Ie3r*-DdGi7<wp;Yn1$6Nc@3V~ipOVB9R}U(~^X&jHaA6}c7V^v_91bqzpJRD@=Uae_cPrRUt=-C2Q4Y0krOLSnXyS)Nw^)idD#O?B!Pe9XS>O6C8~*f)6KWiAaWq?d%<A$|*<49WeKw4zO3SH$g@JU69H=G)Lm^&Rl-??2jXI#n`3{a~->jNE-YznM-9tyHB%Ub*gVL`pw3j63+OVk>FNPOCm8Oks{`E>szCRJZ6!=d#mV{&<EhG9lR1z^l0p(%@ZGg)FjN;DXmz9Z!JZ?FFE5lzEkPqwVL;T*QUjEumrRkeo*}uprTr%CSg^b5~+%!Pw1eB8n+_keFtq2}cZ03X2bv7&3AIvD5YCxCvWRI%5+EBFxp_x~alZ~)oz*u{2W$z8i(WT>*Ma6ICtwe%ce~dB%%Df#x(|QjU%hG^gu@atrL@HBS-{T;Lx@ZqVe=W~~-5N@cuzQ808bud~^)yl^DAb{+t>c+n6;Eu?y45erBGwXq^mj$}io0>&a-(67muHl91k|l8YJ`>xM*zc$Ne7powu;h8>(SfVc@Nn)@;-|)DvBU|uJ6IMJ`93%Cp~CWE;nAKF)7E~6)cf67nf2;OrC!Bj_?K(H4#lITK`I11cV|8`eoA@5j1vi-tP<09aFDP88EFM%h!C;4gD$lcHyDGS~=2un@h$P?89MR!qS20jB&1I%xb-m;0y6{siJyAOy+G@ERC8=7%lEWhn(72p{ip(_GCakOfH~B>%SNeV90pj)}^$jSt}cVSjhhYNgb1_fZH#aYKzEfaBcrTq6k(oWyBKa=r6F$gAPuQz!1dUSsI%|EJ4WK4~rhX44-RVgN7qZZyJLI>87fd5mjO!>p?9?AGP5JoRC)wgeY*1UJB&pa6K}7)F#kkBrr7-D}e(<J&mSefL2w=202k<>@{RNo=)rBUV=;mQCj<gnjoZ3?WBTt*EjXw%|%{cf^e4#EPvU!mn`|$00_^~3?Xso)YBVu<(ZlDukFX|T^v9XVzZi}vfFt@OV{Tu)gP#U;?I=8C01KMbp_dNbxw9k$E28Xh{$qjV6MAdQm<)X&Y4SUcZ;PJ<t`Px=9F;oiU$%;AJd_<QZ`+TO@-lza9`q})CR8PQ=>EadZ$E&Cfz&(tk5R!8BBKUXE?69T_c$_wL(5H@Iw@1HWrZL2L9fdSlrk+1-x8ney(UuJhKNh2FH+~;bYY^F$lE6TDqN~3OyqGMtEF#{2%6=y$F(X{?Ax$PM?9=n<2l#_>0e6h=-e0S($Z7ZB&V#`>mV7@|~K-TgZ9#yAMi<Zp*f59cP%+ZHzH?7tv)EFqRb^po(t%(?@MFvbtM_YNld&iPO?Nu6K%Jp4(cbm3Crei!xl|lN6KJQ8|Pea-JhRR<V;{@yP%do3JO(+X#&3P-UYfckPzT0wOD*lb*L!vYy9}?=Y{#)k={5(uDvB&fTCk{I7D1LK*v<v1jhd5qB+MGiPQ)5M_k#u2bGy_AZ3P*(l*4RL){?+JtT2J&I<iwN?!*{x!0{E+44wA0A^y0{HPne1c74USkpQRNfcyu5mC?&#$P~TnJ7%3^FPP1lIagk*BA88?OrjiYqhSu<}OAgL$zH>@F1X9@|iL?zb<aw?D#Ya{~n>oV!F)fh)XfJH12k_*vVaXW2a49s0mWuyZpsH)UQ;LsIT5CEW2%qRvX9lQFo>6}nT_Rwf%Sbu(UQG)cqKM^0Rya~Zl1O}t9aQ7_y_=d0imdi^#z-2}Bx%?{Fo0`3t|T1LZYyUx8&W$IbAIp&=$bVlv`QP2Zro^Fn65b2im8Ahb>zF24~=M@fW-#>s*<(NTnXjtQC(|@&zqn>nxg+@2WxVIz8sNM(s8_=^=rXB_3VT7vj>or7#3tm+}r^6wDJQbQQ`mY^KdWASS9eu1kvTh=Ga^VA?w@-&HM0lE5F@=+ZU`y1Ym%qo*p{Q<la6B9$Z?HErCm^iyh{d>U={?cBa)3XP!9am0hNvvpM3vX+D-nzrBfw{`B}6B>_eI9$sONH^!67bud4*0A3`8EnO~=DHC=3}}93HPdO3Nkx*)vji(BkONZn;c^Q~PxM_|*1|gF@<WA>%;JPQKtN*ZB)ZrpFnH8yZY((+jbB!eRvR@Y~ar@6MKSfyY4YII)}Jv06G#$Af^MS!_z66^$i@@&gf&c)bLjv20Pgpb?k?$}tuKDlw4tXq4G>f6nXZ<t@}i(kLTJ0Nu3>L68TBQj1E9gc&2AjA_jr5eJY|02EjQzS2n29lbQ#zV_cjG<6^)-lDfOS11Krn#AD5e0<S%c;qt{4e$~A|FLSSBuYsivtKN+)_qm{ih@8s-@rsBJC3CB1qYIo{FgSlX{wb#_iqdzkig0m6L3-%Xgq!|Y?LN8SDM(?gBOM;oA?<0w*$8@LNx9@!V#LGBINFsq0J~oAhb<8Ev0C3S$3nOgH|6rMBLQB%k^~}BLyqsQw`8hjQWV5zSmiT2<OCPpMA&|19X<A<gWvm{o!R!B!H#L`5@tZ^p{ylNBEoh)`w}vzb`9-kfD-po}WWf3P37_EAow*evSku>8VP4xD=cLH{Wrwz&aa#G0}EMvt0hN$sF7STlgeW1|@u@*pjk;*rW!u-ELvWd*#&nZ)2!a;dD@ZUZ(W3Fno1I&B6sIxmEc+u*6rC<%=#Gv`9ZumGddVnD;xas`Eoe{K_iaX3uh%vOe+HzB*A7=PwO~$JG~4zj*s_h^Km*{~6fsmPMNR!)6-fFi24YUDkjdtUAntAW`h7Ar++&5H#3&`=M%A7JX%7MQLrY_68|*+jmDMFJ04<1<haaHGX1jfg^ViQ>7qe75skW@QA>|aiXsL8%^QqA6j6bW8>;5Ow3X!d43d0ukDbs3|t$7(Vk*flrW&clMXGJagc|oi3yF_O-_%MmGLe#KWS#9GsS#yFK<K=dZc*Rdb9MmzuZVnS(waQ7~kwL{XQ(@jul}~`_akxI<!M5uG{1()FE(Ja*9qA{WkGx&iUmMdS~x0+%J8WPV*3hYIf2EyPax{X>7<P_geA=DIy66+?D3OCw_Bkk1Ih_p%4IkviGABDdL^-gXl49v-1o>A=tqGv74T=6Vpe4q&oxrxMGlh1{%k$>F*3anzN=jvczqh=^unbPLU<CAduNHEhwiesF}#EAc0~3B;T>Gpy}lFvCj-N@6^3&AELZZEzL-2rt7+sRR?rK%gaWMM75RyK?6bT(YIOaNl_LXW3ch${vNY=Z!YZBC%mLWKkRr1vuH&mLcK}X@sLbb-pOj=k$jIANEoM09V*cf6LcV>Fuv@uVQkQJO2BLKM&QiaU`XS$qGbETVkJgy{QQXj;>cy`Uc4-ApWRB8z+xlxO$3E`LV0*>T=~LBV#$D+z77V&6ls094JN!~<369GquncQz0FXmQx0rWCulF*cer4_wH$^`=f+j;g6NGXadxyxp1~88N|DH(&Xig|*aT$Eqxbmot2VQ6ujpA|BwT?NS+7yiO7aP5qOH+>$ur<4Ar>dU4Pq!I!e-=zS7PYxu#%c_p2oo#jT<9pOF4yKdFUyCwcI6J>U%a3F254Vk4DtdBRJ8oh*6OH_r$sYh}+tja>gBosB4B#7$&Shw!E+5>gRGC8J`>6(gj7E%}1NyG@G>L6IllAQV%^$>dUvd1423JCNsy$rBv{wtj|1SN!T_EqfHOu7>3)g=D)$BT`3IvdRx1xN*PW=ZOu@Hug)-`R!jkDANx3T>4gJc5E?F(8Y}Ifrzlv23Vt=7@COnHPRLIG<ovWFUCpr<L(Dw+sflccl8s}zs47uVj(8CI+OQ7H>G^(43Ck}$ju3G~6va$8MfzNwIk|>PoyL}rF1+-6=^-%|GB8IjZeZw0lrQED522OOE3L$N^oeX+wGLx(dE;9E#Lr;WiGiOw!UE<E%nBo7E$*<hn@-=7!i$eMJmc6Eb9KUxWVS`TblfNMh<j;+m`#j>WFeIB?^wCb1rUjCd6y`e0@#gbnNVC>8a5%SKi0vBlIK5>K3BM*yTDi0*~2AChS<vg?vBjL7~Rc)N7Axnst#gcr0R=2jp3GT8@OqT?L{J}oS?j5S}ENEc47oyRu_l!|G`RGWa2X{#3~@u95RXCDWsmj)NK(c(CgIWdRSCUi}0=oX5B`uYz7OZXJ*Ig@dMy(7qfq%GdR{z)y@rdU;Y;&hi&vv9hwoEKhFw)PmkP_`4P>Z2BOZ(65-m~p|x@+dJZ?zbNOif82Ab%gb7NUHReR5XvcoUq2UzdkfAftrF$!)DKMr2^W-GnUoasVBmH5-5l|ix7l(XIu)>5TpHC4f56GYXe{$a#6hW}7wtzHfz91L8RPz3?;@*i4Z{wQ}Z?gmEqx!sKyiJypQ%z6Q<8A!o6bme398BJGn@NZPY=U)910}S*Mpjd?kZZ-d_e1@QrlA%V)rk$aq5hRD|D74B-eXVWdH5w>eADfRhy6#->e76O2YTOtgOvM`1cRk=j?fZbF2r;WKucKfoE!)nKM=j**x)*&{f69KjCC+3eUn{DpTR>YCT8)9goMQEj`ktDX>VZfTisR&MYWWCT{vPoA$UjFnr>1M%BOWi@;&iDCYtW=`pt@6G=;M1<P^G;pAfk#+flQfMqty)MsvW}8<^YLOg2YPTr1s(ywZ)I8pfCqSbCt^k?9R}y<!mx+-|2_Bsu~UqHzX@X$VvJx~oefaE8xtWeVy+TDXxEMgkE`nF|b?uG5W6;iiK4Xhq!}V*tzYCDoynT6HI-rS|N-2YX3@?*tO0z)~w~BX-G?I|P-OI;BYo73aihfRIR%kNj!v2E@Az@-w}{Q<ZZfxpxGiMvD}6@=1tqiAXA#Y_*l2E_<N~%Z3cr!X%E%9j<>QRBu+Pb0ToJv;d~j+RB_(u|%YqV!B-68W7o45A$VO6eEHVfZ4mFwfZFPKVZu=+$;`<JAmoKw#WuXpVpgO2<EtItY=Xa_$p(aZaC|mvLQoE_9R|(Hc=`N>`keaJV>6^trO8Q6q5`M?t@ke5}aWptmjSns8iBENi1XT$fMQV#>y5!D-@GVI9mrSGyvA-Sugz7g*@7b)DLk2Bh|19nkpuhGM=pd@Xx;#jvSNt2gA<XDPYZn8_;(o@QDzB&0YGQ(>D$*LsKB=;mOZXv-t{<Vl=#o`~?n;^zgTqbtdiIN4<>>wP&}rgq`R!oDfDnB8i?loKe`r32V7TC0{|d?{Ne50souSbs#~$<TfOXr5{`Zjy(l9EQzaDLMaUH7kVkkrd&5wj3?N;TIP455bHdP&1qEJ73t9@m^%iU`6@p+j*J-T3xs9)3CJooSe4M%(R(yPNOXZdu6W}4xW@&8X^lv$C;dKigamXIVERIt*6hj~rA~r_d_*tCoT7_qvGG=m8kqyryi7a~{AB0~M(OS)(eQ!v|A}T~8G6q&@w0cxj+Y?G3y?S@k@UZZ(;}fj?W0rWi?`KYGl>KdhK(vPEm^E$X)z`^GF4IJsqxU^cYH{1K+8@g9&c`Y*&GWx0xKA-AolhF+~eo5$9$a8p#|<K5xj%<$RLp_Y5`PWd*Q(Nr7e$fq-d)u!+(2^GOvn!LP#zHwyr<MO92feophQ_OHJ7yh1h0MkF8Db!cnTWG#rTw>I{G<H@Okwt+rz!Do^36Pf=)LjfJuF6Qo*3Z4xgDFL+T4)Po5DZoe0I#?CUef{7#FZ>w#h$XWF<vA)uFg1PY(6-kz_7LvHgy$(10@@r(2yn2mA0o5a1p9qXOS}3x4B|=)bbMX^_Yk`0%VG6CsNz(a+le3k5W^n_u;!zGwahXk}8C2^llp>DV(c(C#lZvi%sXz&<rejb28BAhw%v|sw$2(l0(jg&H0x>Ft?tg~PWUGU<FgJ9I?;^=royQXa0CeFHF>%?`s*8Q4p9<O6Sa@&-^PBm}hBuw3?t$#x&;)DhB7O;k@u+AT!bv_*)e-hm(ABDy1+WuI4M{Usn6@Pp!*sMb7uV#5Aic;2x;W0Rb*vKqCKB9^53Ei*nMIR$F6yyVm2e5!6H&%6KVkhQ5RDSUcV-NoVKA@Pb#kYxCQ!)BfETsTv1@qeEDQXZGB!*c!$K-G5;$1Y$^6I4zZ^C<hhH&>njssmj)4h(dF8rw-i87%MQ_Qh4+~EnBBjGF^D!KSxzL@vZG4A~Fxb=$aV4R2Dv83XGM~Z2a*>oUnH8oSZ1f;UTXA6Vm8NoFF%1Vh`UTfXQzfdgW)#d2f(#5xRVRS@l?2<JFbcU*G)H6tZVW8hKV)g{-K<?9#b@E<w!-<~cj+A=HbCuO2jK6!I=f!~S9^^%t(~+j9lyYFgZ<5f*%jRmV;Y7fn*J{`XX<}chE3Nz-Xx>K9AQqd|NWX~L1)x4YoO+;nY^GTWA29z)WyRSs>IGtx$~**<%{+C6_U*k{1Z30?n>b^?j6e5oWDXb*f;(NXE}evj~t;VW#?W$)&t6^tasn?l=b`rkQTE}MG)+Qv=qoHL^sq}3A{dLLoQ@+IRXRvXW1s3@0F08cTxT|ThKe{cvO*F%ixN4jpK*k>&vLP3aR#KDa_0T860d)S>V(=ol8+8j@eJiD%vQ*S$Ewu=s~OmrqLo=1TzRCiOwUKbQdM3Toq#gPS}Gdm~LGK0f@DO2q>DBPnlUQu6KuCO;RwdWCW#wiT1Hw413)mSs?-54aRfGHo`XU-(a)zggcLIml%K+Oaz1z%uXV}$n`U_B1P0{lq~r?__$!UW5BOh3|b&XdC>=W)M_PsP9c{{uPxuk$tQEkLBEllju%V=MYHp%(D}#~e%&q<67K6={^oQ*AR}bYns5PSwt$Ys#WypUDZCCR<Ff|Nh%@JcLAy8{QbwGDmFYno<e1aLZOTbd*K0CP%*Sfit2Q~9`Rw|WX?#N2^%5qrCD1w11*{1(>aHXBnP9BA@V;GE_~;b+Ow?qD2QsYs$=3|Ii0dT{@PKye@ImU2O)u&NyHTjUQD$6yA2JsxyKEE3&cP(88R}>I=aEwzdtiK2JXa<PpDB1`AVl`)09eGILDVuj+`vVqRzMIQWQnRGC6`+7V6|K-;PGv!=puK>4#Tv%EJU{9V+pQUl^5FYzfY5kx}`hvl!_tu22`KIn`cJ<HSN-)8|FVn7|UJ46Sn`~*S(Weg~gHBfO`9)Qvp;$1{oG+3)4g=iJ9*XHIik{gqaY?#{&o--`D~AZo!x9c5i+Rk@LRr(;NemSB$<ULm{^|rBTonECNJ{c!K8k)`OH%nVoNvfFW)Mkpcd5B~(*P^oxkj*WuGM!a&51D?N?C8mpHe849|Ehpy3k(+d84&&~H{qNLpqvU3JYVHrrk$PDqKU3XWZ$;h;r|1g_Yk29Tj4{O=m0er4bbw542F7HPkGf0#L7aOVoVZ&emCF?0)4A7SADG*nV(=eNgSQ}oTh)pr>08yN1`<L<x0Wo${eWnN2nVx=i?K=40pJY8Ol>j9P*7a8VN=+L5ssv~n&x9ew({DaEhgEC-%7Cj0-)Yl6=IK0R($29FuyM@9(wU6gst+f6X*@TpJOsokOuOp+Xf{5!x<kP&KJkIx0;jkH2SJ+>fWfnJJrx6Y5#$c*P6Xl>sopdzDrpkQEOPlHmZbzSwP(Z>3auy;^(R1kNC3v504^d0evA}%6iV<j$V3_B!cYbd<;2L*5&dXbkCcvq)vOy0aSB-4rku)HN#8UjN`zriPbTY;ZXs#~kSNQTt^;1CGI`K7`K}lgQV6tgBH*lfv?G*_4q7p@K!_wjdr`H7_@wtwQyxj^Z#W8<7^LDGI8W;?x>?uvEU@iUsF)V|va<B*Bfbk3^Ow1Rtk%?Kav;R`td<j80bPws+U4t*6r3*%5w$RIw5mx*1gM1`Uf9x%G$VRhQ;W~;B20jiVZ%eGj-`0}O-(CQ=j9PLONk*_#(9`sSvYUFE|cF>qm46)-fBx^8bK_SqW8|Sgb*+-!r!B*l9YMj2Bv*_bgil{H60S4DEiFyt6vw8aqLFULDnWtch;ISkq=V{1v&E0n>aIVGo?jC$1Tj=y#pFI)rY;2kFy8bdr2<I_rW6i@G~zs;ct$}w`?wq+yKtH!ZZ2{Cpt^ou2Gn#Hse#o`%qTcqY^%l`h`2ayqkiQKiAqf|K(NV+UT%0UU3ADQRudAm~AT#s|IAh<?BDg_vSqNAk9(-GC>@8T>I%O4M<8{-C2E~ee;<j)PFTy$582^<Q||-Wff6R1EWF>)DGCTet=rJ@?0YllFu^}>mzm50x1<V+sq0;^e^9n_V04CIFa5InInP}Oz;AE1v-$bUgZ2{!%AFQ>FhYokpv6!bD`nOkxG^{t0fvxdNwfG`|`8#{2@D`l5kO7V5$p%pao74)rIO97Ejljas{ZhiOJYjGYRM=N$U5B(gSce$S~w42^Cguwlqb6i6Vn97?RMU66rn<3$6LFv|v~1H9K_R^k?Xq$YiKnP+DeaWW?z%I}(K#1rqpx+YL!%w1d7g_`Li?KK$E}vur@xPs`70G_Z{j!wXIl97O`Cl6DQUgJl$m1qo$jDIGEIE7rhAoxI=gVcAbP79ft$fH)Rtk`=xnZYu!~&I7VjwPI+P=!zY{m0FAhUnWIgC_Et~$_CK#C0XKyx+s)!2uHGDGC0Wyxd>_+c61mKqUoJzCgnRLIY5sOv!myI*oE-D^d36hK$_(#&vy7x+LhpT%$;q|%LJx~qrj6Xae}<{U$(?C{|x{fZIidE4GL7XKLxm2k8J~XtdqEZxFn;~>E{Sy_UiH-u0)Edx24QEv_i+vqOLZfN2-;kb>6R7U>w!qolQ+g^E-}kd{*&{$R+d5s*?5s5EcAZbrCdLV~cAh^gAdgC-A0|fkUjaCd{i`F5+L3c<haS(FL%7HcB9M2Z>#35QdeX8l43wEwR$-VY_Xr)JU945pz*q$HOkCjPgjW*>#lh-wQnGn+DhL47gU@BEMjOZe@(r&C!Q+o=&;yFbPqzoEyExE5l=$H5es(F<YGFUaxn)pzkj@>E6G9{3(}>??E}(dMmT4^l+w&2n`97A`%N7r6KHcjZMue$vhwx)CVl_j@;B4gIII8S=qZ}w}*xi3lMO>&32CN6W}}wEaZ_sdjREmP&=6dAx^P8-Xh!f5o*eFCX$24`Ec&mLHBL{9#n$J>E|QC+(}n&^9q*=+;Ndh=+J_{d~oKXz8~^l_iJY-cd$ki*E9R?bjuMbJS6h#d?xjoD)#MO#O|M{`K9HLs=3G-jFOOO+%&E)=i_fe@jx3Vtpzoi<n#9*T8Ct1DYlApZSZJVUg0uz64f>-56g-b&twC!;YyFRHUg!eMu}r_cfo<E9A>Ab^AI&3tHJ@!*-IH1qSQ;kl@dX}Sb}7CdReKJG)2{|hHBFMZ^qfXEYO7&;2PZC?vS>EeM~Vi8Ar%aMCSmlK<pIIOx_qLCf{t@mGO1hP_lq01q%bL-q*9a4WNF^;27(5Ehk!|0(B^54=h$CqM`_{LnOtg21!z(q8E+n(Uw-^(Gr~my=W#o-+S*SJ~*kha=co{XLfVe#WDBIrKH#8dT7p~e}OqbP%&pUGUkT80k_8@e7VbBZ!s9lFvBx_eC4=c?nEvuD{h&DV48*)X>=@HyCH%J4Eq{9KkY45vZ$5?4=Plf{1??g&!@stgHi}6^9ffMeVcy5*s8ra>7WJ(BOUl!>%{WFpCkgnu(ybbqp`@VukCw~8pJNL+W^dIq^W);M;=f=*Qa#{aOh)5s>P51*aSvEAju5}e3C~MWCu283?)Ee0ho%)O#cYPL>3B@df+`b1Q5M8fhX03<4E@)Uu$KEMr!LpZHnv7yP?|%_t9;Up)JV1zo{O${6E@*ZTv#}T0;Qb!+abasQ?6zfE-jDvRES3)6;d}*!?=IA|66XS4(o`@8dF`7vOeD15<&_idcovlP!nt%!yiiqLv+{u?(0TAOzmtP}iN#xoV*?4&e!_**y=2wSIIcBz-K8zvTde*G1!2*k&%?=&jEXr3W<HL`ZkI`VHM2y;1IU5-{<<Ndx{_mgTATA@fw3-y7u|&|biv;l<A>V8Q;=vdo|l`)&3DZH@kl=K=pceJAOS8mmYVYV|rT4}@`wv2ouk>t?prr+8`DEK&=xEncvvOnx!0G!XRIecibe4KeAM-Gwqzy>RxR1)|-e!{uMK*p?Uj*-&Y)`I!8B8{0OeM_!cu8iU?Qq;Q7`V07k`C12RUoUpX70r1q5YK}lXNZI5t&(k_1bu)S^@-rMlS8HklzYnRKreztzgRF6g_&RvEpc&j(Mu%tnF?_6kj2e#dC;w!EZpl@%VDnJ~xi<UQe)Ses0iAh8gv2q+N}0tmXON~~N(&JXSVk$5<&Rfw)yD0kFNYv)RRm2?&;9=vb|WKoq;>OWv61WsJJxm(HaArd`y#cZqOF`f_}>MZT1XiZ!BCrFTo_=8CM_VK{n&Iw*1?ZdS`3jg#p{W|!q0vH6JqKLg~(4(PHzXP5Jo)&D!pgk2}%?-Rbj|Yhs1c8@*xcTl*E6FSin5YwBInn(rAB*&W>#fGIlFL4?#us{m5d58DOqeXA`)KZq*)DrN%Eyft2eLKz-i5s(>;8p)7|Ylmooq?&y!WDDTV*P0^5rd5;8V{ho<4V=hQ$EVBeN&wCA)bnDiSyK@yGZNnY0tyg9RF7^s=B3ho?&11SsE3w~@G2@I<^jCQ(uXD`sW0f7*zKzvnZ5iz~O)9roG;(p2H5pj2BYZT5W;<AB>(Dq*773jbg%*d`_gpEh9_pFH5;bi9UXvt9Zk?2(>@IE!o@Uk~OMDe%(-#67KW6%lk9Q`li3=4^Yy9*9h3#O*@!=-2W+q686Zakg`Z&}JIaan8%ObigX;O|ZC^hAw!i2~hhi!?g$MTuGAWZ!$T*C37*rNahbL-j#ZvcZ!#V*QwVC9De82{QbT4ur!T7a)%!zy~Pbs`=#@Rt}xA|7U9S5~Ks%o9a($-$3MN6u||vkIE)k02PpS#ex4e>fwOLXp#CRVAV`%C5Stz7ROw<A-3{wtV4QhW%_b`W;Q)1-h$^RU(h}QC%#q=*FuS*lKH&T68`NI}^~b`?zBRk5TR97`mGzr$La6!WFAdfED2bgmuN`txnXkvOkW@(`jRwI*eA#F-qWl=B_#j(XyUjId1+I9$A)m%X=w0Fy*VNKLVO3IJ@XINBO+Eu!T4RuxU>D1sdTw77dlFJzMLyT-Xf<(PfhdBTFb$1QNFOOhgC#YT<4IlG+lKnD_UVyxK0LY=38vV{bjcDtnd;{7uvI@xEo<1qV+dSat&Fp=YGjlfev$o!nsU2@5n%%2UbuM>4tPJqquS+;Ux?a;T4PGBAObSC$S5TE5#yXq8hCS<DClW0j6HJMT(JfO^FVu27kJu+knoVzQ0{A!46d^qsztK!#wV&c<JT^E2z;PQcAjfmT>VTbwY^zEHw=F+!OX7ZgTX2$KfctyzAN&;%2<;K4C6$1!CzHn`BbVqqJGGdJDQ(LubibB(wh3T&EjQha_wgMyF5u#WT~PmDFU@A1{&7{RB7+@|ZkASeh-8y>cC5Gvp~3V6krmWPN*Q}Ls8jGwxHEKP^OFWhW&U&YG)aiz2>?7`5O6}`aLz>|rUGGXae3p4f0ZobGrvuAIafEbMBQ~yt;>-1159p8vsP6LS5p2?VQX|jJ1<9L|3lUVUChIWatdc~$A6txjtlxLr-5|r6aY+M{^#m#$cw7#;;V?ZEYIYhO#1;<fF%)MHFv3_KeA|}3sJw`}i0ISgekyF#C)jmOujbS04_BpTJ@NM8pc7(p8yWDQZ7j&SA_z*|p;e+M~`GW6CT|WUt3AREZIF^8LuNJJ0I1Jr>PHJi1P$G8p>o^;*t0|+|O8*P;*c~V<&9t%dD`^oQAdhI7`#J?vo|eEN*8&#w%``M2C0P+AFd9zmNbygNp5{pzBt~|gkJ&23v{$RCt|G?SNB>bX>enY8`0bbtBiGbAyFvxE&We8|-6M<Y{k=jQE{p}q1e7@(^aO4*ue1LSVQF5lYKC~>l4obu(7+=eh!4_x2)D;-MX#j^bx{rfJwtt*E}-T|p<83=x{zMo;((@t?g6s3Tw3WwGuwR}Q6`ToZXVAJN2XmMio^dmZe^<{cm*X_OLIkJ5Ch2KsFx-o+&HqNNu?weDtC>NNC2fuv{H9yehs}2Qtz!Y?qe^S#A(rIgFv}kH)r^)_bk<q!dp~^6o0{;{ISjgmnHM|!5R_Iz?};|2DRQ3T4fQpvnncjM`owcm6jFlW;GT({gDNluL?<0i+a_*pPlyUtw%X3gGfGJPqN8OrAAV88hm5%=9Lb)B#gq<zXy_MBNbDV*eO+lVudGzQfMK)E+ZMob!<zzD^wuGQz-$fIOqMg;xLA<m%qqPTy#y)bplRVksbwUb@{E98z8MZrZYg|N9o|vHc{9k@D8=Nr}d0=Fm)K?#`R|}i-LR98az1P_-vViSf~#BeRA|HS+)-Kkl=|$LB~QNxK80Sg@z75geUpV{3BAL=GRbmnfn5Pckd|C?FSI1Fd^a6H_al2htiQL^KDFl0M|QE>QyjO;o!~_;bAnebq`F9l{iIWoSjUsMRu<gAtZ{Y#?JBx%x+Y<cH$-pEk}`+aF;{3WE~Xw-$=zwJ<fLCjmkoQCqiiPP~Gg3X0{3)mdtZ(yuTo5Fz>_|YgoVr1Me8|??nOWBUm?~R@LH2`+_SWF&cQ_zR<QYNZPDDL({E2gEAFxmXrE#f^djTd)m9YoEq8-LMY<Xjbo>ZnT4CshB&$p@}2Hc7vxO6l~nTaBent9$L7C<6_TKpve)d2(3FXh#8QZ*s;b7yOV=k@>!XF$$DK>7r0P@wm|HqGOt9KDS`Z$%F&=mMv5MB}9npYz417%N2dPiXn$v)GX#Hz@B51*8rQvLDNcs102UO~gkg*jEAM5A91s5&4T)kmtkxmM8_IM4Bsf$=a`;>twLeoxnFz|T~ez9T8s;a`)CX(+)2x^k{!s!zP#SnlxM2pNEzCpj#vQ8=@d4JQ~Vkq4}#PY)Hik@~ZUfMe~$Ih6ubMd}3Lqi@1m<gWRDf!6QVVSTH*0IcGV&$AbBi{JoPFaBuqH|yS1D(`&|F=qUxdfmL^*^k<58NbtczK0a=HF1&X+ha?EAPqMgY!pXRcyEXVbkiLoGAJL`j?T9R=QG51_HLmt_)p+q-1OI@ZxpzMcUaY!@z3+P7$KD8!^bVJ|o)+XiH#pE(+iqceAl$b3r+KnhYc*Z47z<pl)Wh)UUMw4J>g&^oLUkX**wZ_$rME$;%YS_efP=glCvT3j>}#UPxm+SZB>Q#}+;CF*$+%+7{Cj^xDzV5YL=}>2M-ae7oy1P_^nPVAzTIPe;c@(ioH=o^{8kU~oUFzALYXmb)0XrUOp%-0C*>?szVYmmP&Me#-ifPuX{z&Vx~~VRx383D?!IahOzcACLe9Dv)o&GT?34GK7z+XC2(BMM1&)s_xb6C5&q^7GXv5ASWY<iZ$p(h{K45-rgA=&Tara<`~|cl$<;x#dfzMyK3cwd^kEQ>Dy5Y{gWqBT<{!3@g$OZ6eV!%HuULUYv}@cEV~c=jl9HP=C&jtx#)RVHok_84?mgGC+bp6VP!4h|F%pUnYrVyfzUcxgMfZ4Ow)y(-(L<$`sxOIB0f}R<1X#?#NL-2tGu~l>ETf?<>!c_u;QsSbv!Nz0Eu>O>s$P*i>m#Qtw=sjQ7HUC;lI7T)HcP@JEpZ|)R#CDxM^}~(5)dAl=ZBGBogh6v%+EY(jlAmKTL(%F#<R1umq@5arzwKEx5K<LjGA`7I0PP{#&&U<ZA}2RSA!eJ8!Mg|75AL#j0<CFP7|kwBglIa(^hPR95S=2~mR#WW8TcSb;-sO@pz?zi2m6Ze!g@74oYm&eo~j2*<o+WB#L#0Zn|5ayB$AYD-hfUGFB6-55=MrNztX3eF(mBx3-SFPr4W2pn8<#f-(s7WV|hWXH;yZw$0CDUkWyc$p2g-JCYpsrU2ZLAzv{s~6~UM_J9>%~E-UJhee&V#3OHBbm=;Nhk^0B(nX_Ma%F44g;Q3#Ulx89H(6gs;DYXR0ABSDzs$KyN&$8H)0Nfo<bhZj*^UY%49O!Ga$$&fdq>Lp-<P0Ut2oA82s*bPNESnAZHf{JvYVN*KSLKPHCIRrJY1+$r&M(T~gK|*;h8;)<HWI0)VR6W(e*S)O>mxil(|TZf-IIF~k5ocG(sMLLCJATd8g9x){#d!%fxTq;`g#RZ>}5w$vFlNFmuunab4#AhLy|nFx&!dz3BlL1_z5J9GochUq1JBjYjrS~kNZ4Yf<SaVe<=)4VP*0Q39uG@kZ4uM71@s6t>NuF5qA`cSH&;_y6tx{1{{al;SI4iJV+P6L;}Oz322lH0v(rvBQs)ey1PBf`2<49&!)+6m25fBm{ZgDE|hBc;b7O@<`@1ENdoaM<io-?ycH(4GpVjx1Llg1Z8lY1k;3iD(9d<T11|q8n`-dt@o#RKJ&-oett6ltBP%C%uQg-R8p{$B#2TUFl-|(a99W^aKHWa#GJ_LEJ;w+~6?v;e$DyQ(xx<ajHD7e)%~R=%`Vigjk%<wNfoBIf5@fkpWM^@U$N>@_9ch+?!p-r{KHZ!`I+9j*=+q3;%G~0gxRsf*Z`eCK905LUyC&RlFCjfOH3D`#**anDNTMLx7rLc#3T`G&u)H<U0Z(zyj&ZC<NZifTW{DKm0ieLuSV49U`WX^1RkGT#tK%#f-WJ@w_u+{0J|KS!})cuPy2X*!aqUs8{$!ur<rxu@%S*DITPj;UV%yZ0N{ZqkZ6M<!4a^(otqf8$ZqysyOA;3X>rmagUaeS{TpmuKOq;y+NhGs}<;7)Kdw-7a2&XPezWTuudz~1(!N?^gP>kJ;k#v_uC-U%N0ZB-@Y1f&r|8h$Dsd{9PqG`wHg1tBVc!KYJ+am*#qr_c{Auuo(jx;BMNu(A%L7oXY{!wIB9YI45v48*M|?5UW|<A!$`yMg?K-RNo-zqDyP0pm?a^Ct;a!+>t}=2AQ7l66NTAFxLy_eJb|+cXO5%=>5jOQ)%>(^8j`)aA`xCJTl#y%zlVG*#nL5_-9<czcXJ2RWHNkRwW=Qkjjaf%P8(D3WBu=@#hIjcsKMnJDkC38)&h<qrBfWe*}}h|7UErR_#;ru{X92vgPy4155y4B&=*90!^HCS+YlESf3(rBLDM8oh?KU>6L2ZIjC|}szf#D{pB@mRS?fp>HYXv4i@5he(9sLcL=PwE-h*spSU{IoQORnky4+2c{ZlD+%AG1%T^x-;F$a_-g9I7tHWezhq>Gsv7qcz3Xcj{!-=Y=(5iE-pgxTGL^wRS7jphuc?%nPxYrd0#)hq~#^M|$oB1RANchncafgA~>&ofqm+r^T9^7r4DVD31OWWdgKT$Cj>6xI$0J|!FdJ_lL=KhI639+h`6oyH&(1>D3~qve$}qu9)TUn@Z_*a$dP*q0}2YOe1A-g2fq0?w$6qMWWLrW=}`*&;*lXz7Nzu^NIKe05l3S8i#+!~BXX@ixpLC@Lm+nVNLC@<64e65SVr@fUcbWzA7AJnkGMdMgP+h%>DnJ4H5$5FHmpBo1eVcM7}CqViucD}!uZ^YY#hwE^xKAb`jULAsf%eln@)h1eGd`=Bv=Fs+zCh`X6FuPj@0LG(XcMnubi*8IQiNd#PMa@*lPX_&<qmrU0{eS`Jo9IpC_jF-+@YlxL)#9cD&ivq|B`M-#cnzukC#zG5JF(!<xNrl-0H*z(^gUxIgVtg9iENtVb4&kI3=L~-L8Cyt~cF#cIEOX-m_I1a2714~4x(sc|f9}}Xlp}ttA2MM4>Fp~e(uU;U4cD09q#MsINN}A$_$?@k_;iDEW9K9R$RWoBlS6pTOe<nFCoNvRA1AyC;C*Jw$mh`PNl{yZw(+1RX^WOi_3o-Gs!6Z1kU4aVhij2jVNA3b3E4b5F)~(q!e%mpn(C7Rqqx!7DiTC#{ET``K!eWhR?%KNkWgq1_-@`2vKDfB!RR<tsL~Qo^XJ06HWe0o_T}3mu%$?e{tQ(Z34fNlRKdK8c~#0FSk2Wx6AwIk>GRl)6_Nbjpz7?Pg>0G`M{f<_&}+%7V3d}gEam}93ixSaI3DG6Mdoe~UBPVF!IAoEdo_1qZ~A{4*sj8_J7?6cQ$NeCZpqb}RDS9_y|^$^d0SW9TH#B&RCKox(e)XxLw>KSli8ZnG*pa705?Wc_4W}V0Pg<=Iw;D5X0$dvYyd66&26!<>bxr|!D@Jl@(+~ohs^}Vvr5E$D>ZEae{Dl}Qkl+vyUYWp=Ih$#A;+HOehUF+y5YA-Ndx+fl1XtG#1M-s)3*v)O0W5HL?ziBOmtDi!J?j`c`fiL`32Q0B9788S_-TUljQ~ms7T$^w@bVt&HUunwN0Wr76PIiYlerxfoAt&TJNGJB2FWhT1!xDm*Bh>VOz6>l+8#U;s^51h}uL;0S+<hv5*zmi0zR-z!e8VCkbq1&kT|8(u!|~zx`K6v|(8ZmV-Qy@+1cRUM9*f3;kU6TXPmNTK-{2tQM}?S+Ys|xd?F)rW#R8W<U~jIlVf@$HW2h0H@s-@Vg@;4)2Xe8np{7#<E@Wm<3_HXYeMK3!Yz1_S%Bk)#fwbDO%KY`d;nJw8rZ+^RG2-S>{Wk%sz}Y8JBf@F$1KZLC~(?RD7_Aa!%t)Jh4K9bv`V<KYUqCk20*$kfoTt=g154Wv04Y@(=O8S(j;^#CP0ob<v15NW}%is4oDH0-SSz927CPES;51oT`wXnFN9^04(LGtYLWH!lx><l=p;}fDS7r=(eTL{NIUe@ERC%oXx-=u5^TcEQI}F{IM`(H1}{XEH}dyCluK)X52rzR7e_UBi8IJ4j_^90ddmJ!k09md+f0%OB_Puj4f-hrzJWpx~aAYr}qH`d-Yt^Fdq<4UYm6YqarUPK9&XVbV#e;_;V+Lj&BbF;Ou9yZ}^pv$X#3xUU1;~Dt{Xxkn{efkE2967zJ`d1kQYTdcMSl5jXs7>{IZ5t8L`)Mj)ui+6@)%f!q;rRm+hrtyUru?<#d77FxxiEP3_4qB=XGkVI5jd-AYpqZ9cdWi`j;du%tX38q)?Ga)dZl4Py0o&g>zFtD+IOX~NQgx;4kG3HU1babJ2RD+xXPAy$)C4f91XZ9a@xNjseG8~J2MJ@xK4>aU7=zdPc_6^yzA+u{8y=xcgB#{Jxo{dGKnsun)d+QOVsDmL)CX}%h5S@A31S|st!Ys4__)j(nW>j{G^-;pGkp`B*)ewVIr78qOxXY{Atnd5mY#92@cQLMC#fR|nR~Y$6wl|6@V<JAigi&Cj2lndc@V~E=Xs03zKO$jHIdmZ=un=xJb-Ns>IbiK`-dr$JhMPQ-#=!~4c)XJ+5j%EaWG2<>mn%v-6ptZX>hged$=|d(cR>tfzymDu07f5cCm`Jc0PKENL#?ZstSm3)!IVdgH3=XA1d>+Dl#)zSxs7oNkN~I)VE|(QUH}}*zt%d}Y?{g|FtJ+m2Yr$(?)LIrj5v}rzriRC%8AN%^LAs`gEn_R*DS}v;xPa6`*h{BW?A2N(K3jveXaQn^WrswV9%0&QBmp-Cw5<nqZyZQ&Lu`ug28g=@xhma4_<J_V}Wrn798;gvJQw7$J@F>U+CH~%l9wF%CRUm@f+rG)M?N2e5Uv6b;l7>`No>5-V#FrIgnr9eaBle14~St$hhBz$If~-b1AO7oU;=8(!BrQ?+Brs5>Xc*!3%B?^W!eZHYodl^X*85;+89`jCtE_&R3)ZoxfST+4p|qSg5>>eD<(+fWmZJe&E2oZIA5z-uuuqcimFJ>D&Gd2H$<|OmN1!{RbtB$>FXKJNrZCAVPuB;0P80Rs8z(edC+&)_()3bKW;Mv^+aHar|}W-I-*+-kWts^XKI?yIr#|DDj}#M4!KHv)=4Q^W2|(UH(<kC64y?8$7!6lT@Z#+3@wBZMo7F=<G`Ge(+wqeNQC8i{_{_98QX$0Am0MFfceIC=?B+W6}~3q`3#=Aj?(?SA>PA6-h-783qa@5CH%HBoqMoiD^B=;j>KXJ@Hq4jl_wO;R5zB1-)ikl2ayR<9w`_&#CT_`AZi;bl=5+HthBQWb{In4mx_ar)mKR6B6q7cnRg-)%>(p>&mr<_K+rQmymG-MErOs?07)+Yd`7p3$w0q1T<dk6Ij=MdZDchZylD%9YMQZr#0QP`r-30pD}Q(FY~Sun(}zoZ7v?N!=#QmdYsW<8HAadXIJr67G~DX+E->ztj5kO(pCN>^@tygx_c2Khx?CIs(9f<(I;Bs?*<A$|ELy4RcB0c6_TXgovulFL)OKW;MSz-W>t!X{S0aEBk*bGE3kL49qq$<xupT_W;SuR79TTHW(<J6d_Hvo4z~7)fRAvq@Wsn6ttzN>LP7s>cw5RulzQ>Ec&}iF?_v(}ZO*Q^L6L&%;EY!)s9TXH3{T!|_LtT7={6gtg*uVkqUhT^!>1;odKX1N{p|2|@u`PQ?DY^ow0ba~&m{a(NPuD}?Mr%5+BVT|b6Y<mN+j!VnN096o{*Q7B*eLKhjb){B80hi9;B{3CT^0D0$-JEV75VfeJ1pY!WY)b$M1;i3>oW52pZj^GHVZ9-W6A}n8F%Epv88}LB^cXHE&^aX9}8`PxK`Om(1ebyt<31W}JLqDj7Pbiq#lcNeLU8np?0lAp6igEUid8EG|7<XFpYm2Ia2$LAD5@NIGGkhW)n%J}KI;uhvUYeSlCCDr0_ijos0_x(2j2)73hn-$uq@2Y9k7f0YjMv`^A~hSewIdWG3S`&AYxNjSa4WW7C-N)W+o>`W>>rHTNUDH;$0adRvo`i7+0jgg0dw6h!8NoOkJhRS=n8}kc*nf9j*I`F=*?NKxuZm7-kG$u&A#Ow$pe?JDXE|?TPyp>?im3YtQ7nF|vrTVzhLcOr!C5AM%2<#|=Q_7HG`|C6aQ(Q*{8hf;~@_=+?QYWgHLlwKZ%1L#64JH9^50Aja68dN7X55@$G$B{Q0D*Iyf@;gcw2DSjkllG&m|!AX&sJJVq;IiQGiK0@W8fovzah=E(soAF_V`^QJ{E)Y{_R59l7W0+4VWXm;&tGHI<A4DdDworfDN=z_Nl0hkP7(Op()(&E4RVjdEv+}zYuHBU%>f05bTs9f}VfhwhEYUI*a)Y%j;Cy)8&4Z8xmtLE?6{`b0n*TiNmS6c~K|#^(h?g2AY^{g|(TVS%4cRulPS~Kq{q|F^kjvcT3wYE*)oIK_tm7?#*{el`7fm>&s$9wKW_6^fH$E<AMJT8ljzJ0qKxr%Hz?Ael*Z0)<SxwW?+f!e%Jv@0TEvlx9vYHi-#j{&XRI+{>hlve}!6-k`(yJAYJKpdZUJUe>%yAJzQbxHI6*N2tZiHUUS}<D}VH4wbP*cD2J<s*v3V08-b+Nu$On)?Y%#9OfhhtybftPX9{$=P1u(2rXB2T-bt{qli3NZ9QI%jp}eLmGXjcVurj7cX3ky7tTlgf5eMix=BSz^gntx$dSC5^#xP`wCqs-H32Q3h`@xw<-?V)iH8Q@jI0$gk&Cgq4Y*Z-7{ZtB>c#lpTjf4v}fQ>+Fvzhmp2O)6kOcMSIZ&|Qs#}u<p6edJ~Kx(W4dr)%W($in$kceJ31~nN1HOkJz8kz|s7wlMZ<4T8R;$R;z`ZmDIg9)22kV`_>?sR3OtqZrxFmW{+L@{BU>mQvZ&3CUapFn4_N>m7?mDD020&v8Md|0vBIjfl&+4~U5k}<4)>GMkfs|}S3URF;i^M>ad@nQBI8UHpSkfRn2EF-FtbUly~R=`C<eFIbR*TKu`7}dQzmuSxRjKYNn-@}7k1{m4ueW$exeS4<c(#5x^hsqD-2>4MBnW*b1|Ar~P$zan1&d;qRaLo@5PmoZ)@xP#S-Vj!V!CTYSnMhSflQVJIT+=U`013qNg7o*ZGbsr|0jHJm)4UORKusl^Pn7bqs_&OS7o6Ra(`~gN&aSG$9=Wd72&)jhpmTQfuzjCsK_oUN4r;^O|ARID0VWE+T4>%_6!v-kY$C1zrAE5FgO{Z)&?803TKob6sGsQF2RNUZcFkYsfvr|Db)Du<^<8F9B?8$<sBt{Jmoqa~PLoJ>>27K_1ZJnPTu$q^nL&-Dp8TYF%es113dgWR7@|jH2eKA!NddA=nq1Vx>@E{6&VYnF!H=e%P!e=*$zG5;TiB%p-A5LK?ihZ*M0E5_F#aulLj~QAxALvrN$taVKU~G*=nzs@-`=(X1Q}0f%1l@y1m;i%$8<5VrcGt7f;$G5&LV`V{*ffX4p|6~O>G!-0DbxwcSKgwy@tMp9ZAZ>A2ir&`sL(iL?_A9uoUi(dyN6Q5<$eKv!#B0iK{E^V8g&0WC1_yZEWhEGY6;g&8h<8(+2dy+l;eq?3~H;I2I|AV@hq@_EK6BI2$HEhke+mTRSp(*#9=^a_E0PdN0yt+5*1c?$4t&G^@r3H82v4PcR<IQSj??rk&lOkfeut=J*UUhYdgqy1-Ws6*DD)W4tP07d;MA7G^3J*&J<QBW8r0xm)diEWZ+aJ$;2ReNkk0VhC#G5hRC@&Gk|7*zEgXSEBff<hel|e}E|a^a5gT6BIKreBc!Y*r<LBh8T*yfz=YUcXkoOR&3t~*JDndyKsEd6ei&!+yhFxC@A|-ailfE62McKZ0>*1QP2J(T)iOhWtW{e&Dw5n=(=mZRr@%6<M-E`Lp&q{_pnlf96PB&Oj_FH{a7LYqp@8m`HB6Mqqsx{g!lHc$`x4PG(UuE{5-(>56GEW{0Y6v^bzH5)EH}ccSh|_sfkcF(i)aUY^ssjQm<+lr3zt2uKFia*c$R3E>K_{TC3oCqMT))8%Z%~W;G|N4u7TP(Pv7?>B>kgw`<p`t--2QM(KFoBO6(4w$102QmJXZ*t@;pw~jC!<a-Xh&=5aPr5efJm)+46N{Qi*s@dL7iD}!Ur01Jwu0Fv%s1iz?ip*m)9~GP2t*yAct9>~dgW=?)VcwXzFo|?afHJOWZ~rUTA~Xp;y3An7tl6%1=y6Sk8QCXNt#DZU&=};d1n9&OvP~r8H^8)VF2Mt)F-=Fz37{S^*pP<>RR+mW800|iEW<}_&cYVOh1QhFLO1yE4t923=itua5Eb0nxY%1ttB7roE(FX@HbGK8OcM6?v67MQFH5w#L6z;Y=*mT;8N?U98c$Fr6Up*ZjUBm5#g!KtG*8+#tAJd|Y84)klZYLGZ*_p=w;4a@UozW@AQ?ysXlAo({PdemkbdlopU)-u?SyD{gR14siUzkr-;l$B82vRPNOuK|p_DgUOs{z$Ug@Uf!Wywl2KCwt)mU!sz0qRNyipL#ViSd}bGc{ALS|caj;`4XRPD#1f-xNF8eJNyjY!Z)r~~>_z#+tfbl=dt?&3X6xKm0mJy6qBlA)g1XiFtYLMY>fi#bc266Ahax1%5h9BaNOHNq4~GUQ+GFSN6_X|FQzU3+qY$eZKxpGH6I$kJ|GViwkwYutg~LD`B63rgeoaK}hpxs+ak|Ba~>Fg*E6tVOYLqw1nvk7iUw#H{eNBfg)Qz%xfl3^B+=aQ*02z0^zz2pONOKvTAGXoI}YYC23)d37U^V4x$PoLEuOvBqudB*{n|pkq}9dwy5<J(t{uOC?rVYv|43O2TD%{!?x%N-u-WB4+SkF+=l*Qbd9De}2(cg~S%|#}<1SNioP{rjrBr4Ze}+9ZySCTSJOneOo~vgxF*rE|;q`STEWbq}@^$Fj?jiZH<W|%A~G_7?g_5iSWL7cvV6sh!Spqot?laQes_IsEkLQ6n;*|`oL$fAn?0o4=66;X0zMuV}5I}ncNPcAhRM>(ivW5MnWdy7%RqlNQAMYgzD>;VW_E`Sl+50A)?KtyU)`!bnPFI0GXO@j*^9inxzAc5D=!dqQ(vv-YyPzLK%}nCdW811QU}=@cZy=k-dq}ZtCuORz`^Z*?kFiYZ;eP1W@|@1f8(`YI^*>v@b$t<REHsAnskjc9D&$A$Ntl(v)&iwb6$$xY%>DqOifBo!iv)%=)-O#3m$$^XBCQKv)~6ftNVZOep9mvA?;VB$*_l)_Y2s?0pjTw%F~)e<GY{@(@_()<0fsV^9~SagnNhU5th>WmF=j^CS#+yDb{RB!t9$ZZFp?s^>f2X}Q*g#Qs!2Dk>j$#3cSxBUIFE^%aqPZTl64ChApaPuv_1eAd-aBZRb!es|)!5bN0GP_W7Y7&}N+6SU1umKruoE*SxsD<15o%mRV1E6>saqs;ixy(K=eQmb~8+NAeaoZZxL4ik!o*)o2jfCuN+I5>=<_?rR@s58}Y?KV7Ij(K#|!5)vWRH4YtGGbxg3HsR9S((wPS0_#FsV!uY^Q$y-S)sOx2}a$LG#65)ZKh#-&p9d!H4vCnXH`a1Tn%aM`Np#v{p$NzHN?rOCYlIh5<$D*LR(kDPdTXtsp-R1Cxd^e9Cw3j$pb<8S07$8(f$bF;@U{z!0^Y^(9T+>rY@Qxn)Kxhi7bP-6xO&yRTOFd__s(X2sjaS18HR6)4G`DtGql0t!s$>O^>Rq?+7Lk&M8|(ya9PX#(k)0LVM;cML0)s@OWBL_kPkR4o!poOx6j+2f-k5p6lY)C247>0Q!BohA|;VX597%t3IEOu0aF5+TC|oofg?mg*R#G5L7`CB5ET69~(+`v3v~G<3$`frhJoKTjC&3V_xAqFmg&D&ou8yc)$yLiEm?6MIUCUE67yL-=eL-JQ`-7JGtF|GdeZOC73k|LI(P+DJE>-wy%<EMkT;mB$OAJw179=rwyD4C)(YVq$Iu3i7>bxDr60P3dKQ*>{*lPT{4Ufm=(pdYCue4X?wN=xPxX?<SgxJDC@b9WNonly)HC~FSH2!j1DD<G7P{KA-yt*9!TdR?|T>tzhd8>Z(2uMllqhg`lq==84ukDyJ0>SlY$NS-S?~R%{e$e@7$L$V8p<#8&fDsPtD|yqyl+*>JGFn;99eI4bg%NTPip%b3TE;qUWHR>bZTdB$BiI6aJzKwJoY&aF&B{pfCWCOsB_YAfnSqc=cx5SmitLu}N4&st-<IZOF$E0RaXW?T;2nBAv`WX;b0AmG7>q$Nm1dY+d~|FT14A01ODJU%u}5&Mt*VYTca?^+w{PLu3#p?2a)(SbWV?ls2q)!Q+LmIO=^^T_=_(Km~x7%D%aoH812+>Z^E`RSbthnZi*Gq9LXvM|*jrVKq1sU|OQtwaqy2U|b%d0pDNagc{83pQXt?@x1%{Zcyt43&}h03SI0|TAeNBxK`1=k#U$e<2uScOE%_dN8YL9!_YFOk2Hzc+4~R5WPm9fARSIe*h1rI$d(u#LqgU|DKq}NNl)(_b7_XWdYxb<xbf{_&oQ5*OPf+-6Q*&AfXs`4<U|K$#$WT%rzWA&E5_c`De|i(XzO%Z#~vFXP1&6u^NIL*n`cPt=WMLkk3&J*?DOZ?P)`;HwJ63kGQm}q)V15X<y;1K-#V`&b>+IQ7jTSOiwo1_#cG|80@tuf+@Hq|#GJS;=%{15Bs&^yq8@4tif={6AfeHq+)mTI(|K@Crw@M)CT8IYW)N-}Uch`ce5SHVY{-LN0E$Wtvpfrz99^nmA^6XA67DU5jcx3)>je0cArq5CeVeq^Z-IT-L~MZ(3fm~UI-$azi!FW1FQ}^SXTC3MjxqfqnT$~Ru@OxAEEKNsLqRv=N*tbY7Z6C4GrT8Hgdwv2begDhM2S-TR%=+mOORcJAn!T58oUnEk%Eu1`h|Kt66(nqcQPXS@_0uYmFL{@0jo<xA~)ifsl8xWmzf}Bop?DyZI{lvG$KU*)nJiJWf}sX3fs)jYWg`g23Of3(PB@byc{zf4x-+ylT{dR*tM<t??dzcE|~@)FYxZ0o7i%QU`{3uh=9rK#O@jp!66vh3*vG&XxyTkHxQJK6QQqt7ZhQk<1Rb=wX{iL5M`L?3sarV{{!7iv-Mj|y->A=<1Mp8?zPj@yqf?<kKZ@FqanrM<Akqor;7y!ll*??K~sn!!qJQN$PO7=Gaa+>=4_oXpM2u*L#aOY7)yz|^<Z>M4KWa6FCN?_g&@qOoi>MG1px+>v<?1pXAGJ6LmYMXLBE%XCX`Bc&+z2i;Gn7wKW!UZXUln+LgYLjG3>TPd!6VgxAFhws({}vu1EO@_!slb*STHJ4qAqyLy{^9)}0qZQigQHn)1QZ#3u$GxQ}TEe-&Ib!xa)tDr65FdoKfVG1c2-?9}tVJ_@iswj!2vE(*aILh_+(jSnFpc)i@n<2MvfgsvVgrC=&gbd@%UV5l7Z(}bxc>j_G+W^h`<QmSRAO3)nEjMs+-j2-X?i~tCgPzM;FVn07Vi-<@a925s6rlshPCE>J@@d<zl78MOwzW8f;dH^%bMGzX)g(i%Rr=<8LSioDg<DNT`Lr@yA%L}MSx}$Y@+uT@ULBy1~8XZ)@OumP#MV;8i)Iuu#s0k7U)os;A5IdvqZ%DI95f#S4jf#O8fZ`oC{S+Vjvr}zP7sQBIChL)U=ibKlUxg~zse+d1g0pKS)g=l=I%?b^(#rDH_Xdk|2+s7I$4Z8lm;jy9qdSFPKM^*YPQ@C9DT_TWYLF@(irc2?yga57KpmKsuZ#%eoI5Jg1La!W_2U%<@(o~L^A=F_VKNAlILnBn2Q>__s5(u0=Q{6nE4DH#N4Kf>zUQAb^M5={@^oqh{eREC!B*t+OpWDxL5~QiLD;u4|C=?roY2dzL|He5r7Qv@gkb__>n3PO`i<5=#pi#9Jl4&6uMU+dM|W#1jEd)_-+9Z^ESCf!`WRMl>ZmQ5v>)%r)5_pSt2Ws2DV{8t@oFwbh!$JDyvoSdzDk%%e4c(#7mldo29v^?7FOusShUE$!F^fXQ*8FIZ3i2KfDPIiKyk_Cny<ckSp0FZQ5wehtYuCJ0{1b^lT8~?DIib4+w|%#!&W5;<}9M;5dx@5p>>37x&ZBg|FCMW3{h=9zVFK1J`@LEm=XZYga||(ol7XfwS<VBonlLh;ld&W;2v~L^Id05z`Bs87=3DPNKZRUv}vCz$-L!NeRZEtD(5&mPfCYbcDpX!%5}Fkdi{XtDK3*<=4x5?#@=WvG$lX2VlvqKufHpu^CSkD7c%%=lT+ujk2d9S3@sHKeEuvH3i%=c-Z$e(m125GP9oMwpK3-VfHH$yGvU9KO14>@EL}9n2y1_KmgdB6-7{|dg%)JJ-0S-~Z3qJ|O>1wHqh{tq=$9raTz$U@Ihf>6I?}5h){6adVMWwhCw&|Bi&x4GTS}e>N^k@wIQB#hSf;Q)_Z9(g>wO)unJQ6a(tlBD7#s0s|2QQSa{Uj#$N#o7R0TPC=yjaJh(P;g?X7O*Jc^kXF#Khs7wVAJm+~4iwIvvD6)KeDnf!zfE&g13iaMwAUS&1za{i7pBcA#Laj=2E41~L0;z9Q+lBe)xqJ)g{2KI=(-sqY^)rLh>>QpwED=-dNaFBUu1kYLzNJ7kxGxb|tAWK7`h6715Zs&rjv}ItXFL+!TYlsNdiXsHbo3omjqWSaDkfD}rGuL%c3+$Nn9i{n&FHC3z?PW^!c`A@oDaHil|AjB!&casW#?JZlhn*{Vq=n<mgj`wgR-mx=k1&>+c&)W4nlbW;DD7be1F}Dg<EQebMYA&l9vZw_HM=q5ZIL{_pLx$Bxfsev(deh@JkO;tBt(uMsn>ZeT5IlMq^=*8e8qbEl$6%^R!=LOY0OK4vS%_P=EUHKTEd{bW#SKNn!9}{V*=BHZ>{#@#zJ)Q#N=H1#w`<d9F_pjGs3B;pN#r@XW%XMO6X)Y`ojEk26D~2YXV;}JN=>5(xcS8H>g;yDt4OdK~y##0BuMA!>O|ok3Ut6u22^5XeNt}Mx4eD8_*Vi*n7)w*5j1-be38mLR0U+V0B??^L-sF+|@h1PRUlHN*Tr84sYElBN))2s$JYz@qn07_e{DW)gBMnfkKE;K7%TT;ngBHN=s@<KSH*Ux<#uwp$e>fKoVgCkY7U7*-3eV((da;1F>))#kRZP%wbfh==Mo{&9aqdJ5ov;4udtu^D;=N##YXVPvxUj^pdyybJM$|$pqYtjn1ENhe%-8y=_P5q%`j^m8}PoGQ#Mac1tXj8gQ4DPi%08AFcGjDUQi?=UhFrNnU@?!&C+(!LkK$rqWVLR*oLMR6syn3K2Jz+IljUilEYvhLzfycY78QRoq*1jycs=k!PPqE=gnbDjn35Xh4=?|BuD4IUVZ+sS(G7E2z~a5gO#LcQGnWTMEk7=db0DJHZsg*nPYF$~siZTZagp2Q3w=KOmH-9OEq+oOI0b>Ji(w_})etS;4r|fhUMwF%6pNE<8j6c4bL)&HLp0xU*l0;$Ey^O4N0dC<4?W;)K?8MD*KNn<vn(;O^iVcZiZd<Vu!sz5!2z;%?FDa9=b~iWkw3poaUs9Y+AUT}s?A85=_1NjfJ~6}g(IWEfbc%GI@0wLg5_tF(GH=k5Ew5xI0!u?bOik}bHdc|@!M_M!;7=^Fg%)wPR#+c{yA^{}dZQJ1p0xq{#(8!_|d!b>QK`S*>DR9YiIi^J(Q<vI$ajz_*?U;9j6u3hyCsFli+NUT579fV~ke4W`zgM8^#*wbyI3?n>4N2g#G&bh;9iP}1=5Hbn!!Z>XyDO@kd2epwD7v?AuAz+d+&^>je8NqCt@1sx4(G{#6GSv`)W+^wm`0D@9PG*A*Ebt@&Q!R(0g;V?zg{U8p_SV;)Jh{$@yRjos6RAq;w9jr#Q0HVh4X02@3cmL-6XuMmP$SToma~VTrPILw{Yq@Cz6Tunrd>kiQbhf^a`~7tJc;H>>*W}uaVt>QGX8((;tB+9`jj~}J&-r(S~P<Ux{zfjC&O-+IN{I3>?8h^?&r@6AY=^>6YkC;hL)Ny0RoD77TMY@5#nSQ_y*+~FI(=DWUcc81`y9n&C8k+R@HF<7vt)_LGO1^pOzxZi88VOMiB|NS0`cp>GbJLZ|bpd?q_*v@=r}a(++1lCK%+zR4$IMPaS6)lDz4NPX%1r@<?%RV@BB`LDVe`3Zc0NF)i&?LgG&{1@t*Fw~@0z#K=Is#p6t(rW6Hvm0@7@@`G$vnT@L34S5)=-{@cwU;}u#4I`LD>}(V3lR%QTQv{q;!agltV%W{xon*uy&=Qx$^2@e{=g{I`&mMb_Ah=q9CaM+$g^}YgrcR_`)KcWr$mxOz{fZK82y<NOoN#cek3pr0S^V(UXFB$$&c$1sKH4^+*{K8<+mC^dCOC<Vz~h0>Nn_Tf9o^=YE*)z!l)JO;P{#U`PD?ds3!PG+@>qA)q%HVTd{T?D@}C6dDQ}m}Kn=-nbS148@Jda2?RV6O=lBUTTFjQyw-6v8CpfniA>`eaTNW+d1_6Xd0}7uI9Yz3g+Z_D=|G%4RJG9+&ER=AezSU!E1DOw|x$gejo5{vPRqb2tQ@oC}`eV|>C=b-bd=8U4$s|)sZ%Wb`>LdiH3RFc2(*eH$rU97(+x&b~%l5-|XjL?K7sMs>E*ti>suUwfqnS{Uaz(Dz-82>+9@2U$ySk67_ue!&nn`(JJfP1?c~YkAeI&t5D|;DBI8(%XMwy)^hj}k^PMxCfViCnC9MYz4!%l44Xl;;?u1Q%ZDGt~a2XC5LNm`y1D%zYSQp%%Xp^2dv7<Thwzo*WS56r}2NgYyUU6y@RLp~wOlxFTnv(ltAwXDo0o0`>}n>#N!G{vwBMWY1MOl+~`&Ih9|oz6#q4~eIALfd$FY?cTXXF820qhe;J>NIh7=Tz|#wGiwQ4D#G5TdRs)IyAntsc99>h1LYd`+P8;j`!Ty8ziQT-@VWIeQXkLS{c0sEEjv5j;F_*yPetZ!p#te$xH`=c3cT5Y~V(aBK<6gWwBsuS-t4El%Qs%5~)WhuZhAP4z#IoA2TGQVF{GLbTTjw0CCV3guksaA^h3l9g;|8S_DwhKq?>(kK=}1^NJ|t1d-u&IjLEM=8Z-pBg4apjb`FpeRsRnGQ=xk``fIdX}euE5p?n7{iN^tOUYDWGI7J(j|L)g4_ZKU&|rA)dPxCnFTrYVhT(%tzW6#?{cZV6^2%$4cfAxKUeH%$5K;&Xee;4<`$q)o2)(co7fz6@NDC4y=;en-NC@{Wg}$T?o*7DyHM(!|t}9_{_Jl<0r~onhPsmn&Q6l#x^nUSzQF)|56>JPN&|t|hHKrtqr<>{s1zJiaizhI`mt9TP3;2*9YjOGQ?vR@U_u%HiC=bSws8fsP{oWSOl=&cKU?z46F+$t8DWuJnq$y31#Z>HOWJvL~?V>ArMy$KIX{u^=cXPXK+ZKg31h?&Nd7B@}525!qFF2IgoCp0^ANTd-13y`XaPoJ-c8N}|P(r>F>es1$Nlq${h{#{xpUt(V&AZY>C8<V1si!TiuO~{vXi*}jGvtnwYNsZhK+h~+6495FI6)#JFM1#V|E&V+&3(m}%bgN2R@`w}#7Fn_s#(VE&HY9Nmg2J4<}F{wUw_M&>a5w1OM16Pk12}`Vbu5_dtABsnoxL5OeUIDnI26&`=PN%^4fVK$SE9)OnEy^o6TPPI2;dE4+Zhy5kmd(jC3FLuIDEtMfts^?M9<HWhN$b;auu`DAmU3m;@%qt)3wkjs{G)5NjvMg{s8zt(lpbX>HIr7n}%_(O3+d)11);nyEA_rbd56!-83z^;+`ps@0@;Ygk08qHzL*h1sj6Z_TdO3Ge$VtH71ndVCM^5r-;CD`C@yG~H{JEW7=~>MNSS0v6gI_Co=NkNb;()V<BJBH{cYbdujYn91IbGQ#&VMr1>G61&K<EXx-D6;0p_c&R1UzV@V;o`$b|LwF3^IqLWS(sum+2zU2~KBwGcSh*TTJLNI*@1uOMsY%?H0RrjQGM@n92g95<H*?0vS)qvkq6Y6TvP<Zm`MiHiRuwT09S0HA&=7jR8D6M><70fSjq&gPWJgnr-7mt(QiemziP5xCsQzQf7)!FkSy5K<lI_t=Ns=PU@H=4i7X>CpXWvjLllGGJcW0T*)U(P;tI;QZwQqP7)U?vwJ3@ZUp*JO)(meC8Dw<or2iIO8z2{MGAq2c9pGz5$F!^778FE5WY100_Fi$O?<N5V&;lX<IM!(p*qe|}0;`VACBhR%BtwWXGRGlj8gF3}83E-hb<uc`*HEmZ9KI{OhNilCrHcH-}LSFgWLviccEZBi3y<dSqtdXv#-vv%P5XjKDY|$Z<@%LTUwCs%jV&2zarA6Aw&nnQuETR{6WmzPfnMCswSE+6uY*y7G4ypF)sfngxOt?@rK`M+fv0)}kXdkAwyX&;+z?>HSFr&m>6vfU&B9%>EN;3AidlkD>Q*=SChWb#D0o7C!WomvhBb_oA9xj*Hl}d$_jPl~DquQXSJfZK%E=P!nHe^l}k_wl}Z4fKbh2s*!V3%o8(YFiT)cJ5+$N<y55DpB(LXnFc=B(XTg1nLxIcdI&f5Yh(vbZnk(G{=1?{IC9E(_qs;E?eylTu{5IVuYGO`Ew*#RzBTyL!67L>Pbn)&)D-03glRn@x)7p8ZaoSWw1})#+Fqa1*kj?P5tP{z<ubKE>zve5EPI6QpRm71V^fEQvU!SfHTR;xohnmeBIXMH-5#p4A07Dlh7@oUBenIK!B^e|(&Ert#mczaGyl(~hkUWj~jYAKZ?tEvJgBy?Qa%kIkk$Y>e1wIPow&f4;FJHY5%kLOl4)%>iFxkSBb-fA9L<omDg}G$|8r*iypKN*I`6(LgL5>D^~2q+NYHx$4c8G(Gq_zKLeKL&5^)ex+HcL|T_`Kml_w02CG?kcb1~fH)uzvnbQ|1mQ=K2oc1};wItX5YAyR12YUjf<OToAQ%iV01dGAT6DJ|$v$5JtcinH60G%JM+?@DzO=C>EC5+SwSz4j-T@snoxkNiiFwXW5GD&?s`&-sp7W&+AiOI9N&W|FyZ&c>5Y%=dVAvl&ZPBVu^z757d-+dWzw47B23s#g2;CGpgOy1H%+Do>3bkF^jcMm`S+*j;GGfC^ulg>tSzAf7W^FgGg>xGz5GpFw6LVX$HbiacTZ_%CP1wt<tuL`QZ8wqprcF)!oUYJac!`g)Y~R9KxsNy!O2iBq-D%Tsh%gl9N00ndMY%6GM0tg13dGG5{Ev~l9$$V&sO|EzPn&WhdC(Far?bVH-TBmpKwH6KDGc7vOmkcbfsX;CQk$^j%IC1uCaZ1H!oH5N|7_E+rqjo1%PjL{v#JQ53ghlthd1h2t}1|5U-|kjAcuoRRHw{y*@7B^q+wU!V0QO=s83AQN)@V2ILtv@{9LE(LGgGKceQJ*&}hiw4-?TgPv~xDw#+kcG!__>w)QIl#l~;xQd44j0bi;OC#yg3txphn;MC}QpjOD;g?|O(Wto^#V_?=Dx)iYkiB71*-yRahv8rZ@i+j`AD);BA;6*;7{J(uh-ceg%+S7u+C;Wc$;*V=>H=-LNO4eSa(RJx%p>f{R-Q;&tDELybU0f)da=z~g-Zva3%Kg=0ej+D+Q6E_kv42^|yRuNch&%!H`eGR_)R{WGH4a1nG;B!oI{MF76S;5UM(nh>#<Jm|-fcDyogB(EYam0MbVXX!WYh)GsJm`FA6&XW7)zDd#8F}W5ft7Kl7@hX5keOBLhhYs3ElOqYX1maasE%`V+USLBXbQ;+M&JBfz7F=&3CM3U!Vm)XD*kLm_vL##&^tX0JzRh=kxLUZSIEQ?YBkyKj;Ew*nn;04`fTuqOs&|L!aLL9>pbJBB8uPwL$DOy`8dbl?%3;8oHDqnSTtM<2Pbq*vU%8;w}sr0Iq{OJfZWZsD_kyTL<Ns9eLqIvz3&(5aD1j{+|^m;3&EiaE0WE@c?j%ArlRO-zRkS!H8_L9!>BVGn2a3gp9J@5CKD`K089)h(}h!t_m)DYTQMdbaantw^-v48yi^qpyEi0j)|j$T8d$1<VlsJ;kz2jq+lfSBL@B}A-G{bTehQhK#lgv@%+x(PT)X9VM~uufp6N03p1XlhYsk~7&g{}oKU7UE$zOJIU3s`B`fo6brAC^0X3ATP^0bzJS+t8HDg(kHcr<WS2`TyV`ARc+c?(g<KK1Q-Zr`VC8Sob+B<hTSwo^nW$0C-p4Ril+G!$Mg9R|sm(azhYLKb{3PIdniJ-&N)W6>Pa#E`9!g|Y2Q0}W2#x}3F`i<8-y+_JAd^-;A+g&nkr9VPJ>sCIhU{HoQu5{Q2Hm&D2Ec&y3rZ~idvPdLrrx<6t#dl}N0zkO2N&P~!7kboEq1{*HH^ZkNJsfzeE(`$>BM5M7()J=6=J<5&IT0|=^1ON|%h5kIlC>FTOX?1vPDm`^%r50dtn)1$LXZuqn+Oiw-r0#VmXmQODKcFtI0ZcWiqN08En=E-n_GVKao@YJ757kY0de=gzK4jngp*xDQB-2ZZwi>YfBqoSYKB>Vf3X?xQ}U#F_4g?3az%Wc#?8OJ)Ixb+23Wa5=|F8~+`k@qhhy8RkytQ<dY<4K<(D`>YNUR-lxq81Kme!XUNde{DCOy{z)OBa1XmG9ct5B&eAi1*w{$0h5Q*pL8{170^!F>?I>&|&;-vVi*M}Q2(Uy>l%&F5dwC&eSq-#q!u<x&!9#O-)TF>JzmREv&oqa!OMYhtnW{0Y;;qgpNEnh?3CGd~X9=t;D6<`FS>BR@EkFIXA7w;7|Lh0E)@g)CEKDsbaS*+Pw;lW=zsp@)dlpX3m;EpL%oiLg2oK_JA(5x50o+Hk$>9=(9lwA$5c3c$a6xlN+PmOTS04^aSl-x;y*IIrdwB?=&G4^TsROuE}ZKDCI=SUXz3WOC)KDZe}%#J0X)5&hN7G(1O@uS|14D!`Q2iHDBX>PMDr;kE8O>~5wGae(i%_yX*^|^Y6@>)415ab<Mh|~@g=&Q#{ap7=Ud(HcFJK`RXX_pno4=Gw4`tsZcN4X}^pbMMC**!O|cB;Fe5b}|El19{zty9o8={epWk1WgCq2nPH52EhAT6vkmp3mzH4DZ$!C@*$^#C{=OS7vPuI^DY=B#YStFD;OZtx5C`giniZ^AwT_R!)!JiV-G(qIeBs?_#M3D1Rqg{j8SoWwz&Nh=I<`2Vci)Op@1z{&l8ryw{nUZoC^qP?wK3kXo)sd$xl`BEQcaZFnf#N@HY7u9QO;;2}c_v05gEW`$v)*y!ZXxZhu-a>8qnQl|Gt`5~VBnIdiqW}<w5rM2s-?bI6z;DjYrvqInuCv=h<be|-pRUwkQWCSRpbtu{c)zNW#=-Ol2owjD>D4Tp6MP1U!<lJ7n!YaA~$c%KGuM1d1`;Kl?DqcABev)T5MzCprwx5h9FcBd1%wB|*cjCT=Zy7|Wrp#4thf7o@gs`|S#Q2BL<sOZ8|L&Wblc@Y4&&3mAQ+WCY|5+dkjv&0wP2sMVkSs4OXI;>H__(pv)}1EJ%#2x`>tdl)BXqKmH;ov)3FY~ge46d}$rbw-zO*=4hMu(AfzaVR&^|MF@(Rc66yM_K5=hwKGy4A!1mA7zRHU(mW<~k^;N%K2pnuFX|4~}gC0F<|2Dm-BL&57?{W-W7&iUd0v%sp9ZD_}k_cTpn9hMYvPo6PO6TwHzdz1zT;52Diz9F}p3l157p<Ccou5OIHW>gJDy+Ib$%|=Kvow3!>RM@iNtQ1uXqKk&Pz$)Ngbm_rvoTZDuIo@^NN5#B>t#?_1T2KE7$Df|o&pn`s?ZA#_IdmFI4T{mgj?{*BcO=r7$(?9lH-bClQEnjNPM<NctxKwk0S%wBAO+K>D6stu#&IUnj4Ep^0_eaKYJpnKf?HOTALZ0z1uDD-{wK>S*AdRrE(xjahEjV$A=m-~ZgktjXQ8xfwtM!`I_hGF;L6)*w8bNFi%wh$;!aSCO8E6~s0K(QmwSo83V++^UN_>}uPl^U#k3|Y*I9pU;v|V07s@(Th8N(-P6zT5Pf|42_TsBh;TWZCWaqQ9$vJ^@Yv-4$n|oACx>1T5RIsbk4cf3P2>GoYt~fHhy$k4Wr%o{Hd6o;EtTvzu{)j2xr_r_Q0TD6#Pbnf;yPq6}6)J6hb`X;3z8+waY>L4gZ*LH-Eb{r~I_n3Jxd`<$dZ$71(=@B_JQf4`ST(=gku_zg_N2-MO14h5HrK{#7$V>};*TtID_IQV?tZ+x)Mx`6qU}haJNvF6j9ISELLf<D511Ff!OmFBzQ1i22F(jZEqg`*`%az%qQko3I+G|){=GPPro#Ft<0J|nVGq|ADeB(DY`KlB@azqTI0$H!1Y!M>0p-DavnE+H)I0r<Ln9`8vi0-DCn}9DGhB)kX3V<1tBd3c2i~E4$cDS_4IV`ufk_T}vQoEbkv|2}SoYo?ZC_k>P?D<9pu&wBuE6i}r)GRS&JfNYID44CN_GL%LH@Q4AgP7urC36SoNvGVb>w0t6S3*tanp2IFStQy99Y*`x{EqRbQhw(yarKHWmbh8aB0Fn2wP(6Ut5kZ6gV23U|eBt3pB4}vB|*(C8vHL-iXuBnnRIobP?~e`(-9Lp)X3UoD^!=cB?3dlNx(NAPwsb8><@|QJF_E*46Z&>AM-yX+4b(=0ELRX3&Fm{Q<m*B(hFMpe}=iY>xn9{*XQr%1CYa*|T|@IRs7cdO;xK68jGForl{X)uWuruek0auWQ!IdaT2zYR)Ze&QW0RmBk3vMC1BAF;_Yu+C{o7J<O<VG`M*!%fg&8rzRaZps^}K3kh_{P7(1wig_2yP=xgVrqUj5E%G#}%hC#nch@oE!*R3AOANV;FdV)<YC8tP!)a&ByA_xuIousIKiQACgI?7hlC<|eev%oT@+dpa=g0)$Gtb0(#3<p2HQzMf414jLVa!fSN1G2t(i!D_vFn14KZXO}n8Df%5W34@<W;gD={*0K7XmjN6@-XpIo{3`P=CI5xRl%Fg1tz~_-N;~f}41C1z!_vO!TZZZ2`3S-gSwvo7+sT_k{+*8PDEy(GOy7OG8YQa3U)$5p3%lg#$_xVcf3A4)~?89SM!_PSRR^)}ZutYl$SpAd8z!4<dHlHTK;|A9Fi%bgp+~{LLr&;((7KkzLCzlNu5xaHGzDe8iQ{Lt?X~G5WPx`q-{zveBK@RvyvpbNFu)7F4Y!{tUv9%4z)k1Zx7*!M6FU$Ga+^9c>DM<W^lY5478VH&ZCc)9ohBq6p2OcJp!!6_nFY6k8_s7eo3!mv4&AwRpaF0rDOb#TM9QpyaTf*s|)pKM<G!6Wh#y8TVBqn-pkbn~(c)n#z!&6P5(X$%&dTQC(t1Z+?iZsEkU3p#P0(378ANBM4Ne9Uq?kvJJT)?9w$(E|9%m=UU9o1L54!eEOE_J$ORGC#6$^OBun=cEQ$s>IHm3IAfzdF71X>91VvtMH`8K{(xCROY=p)&bRUy3h8!7-#*tn{b&&w7_Q*o(Wr()dQE1w;UmfG>SuF8b`&f~hX<wGM{G9BrdF*Rk~9G|=BLW&*98>^H(V8}-b$`(?QOIu2zZaEJ8*-k?S7xzhly`l<l#W{+wU~|cY@=^QLE5xt31UCMDK5OvJ@dzop+Rs-C@||lH4PL#GOLZUHEh{^)~KnXRR_p2R{eXLQrRzU$AXE+k!|7hE+6>-y|9hox7euhoT=10`-%zdV`;*A5zCih3phDAVLY`XmX{zf*f>&bx!QWJ15d#rw9B#{(#PC5@15t25iKTwb(@NK_>FSYBD1pHLL8w1Tr~s+8jffZ?;G_4@6QXDq1*efM-q_;zu8+jRyNp<xxyn7jLV$a3E78<rIK1i}L1?>I~~J`t20Ugk{SX;4J^+6oVbs7D}YTIx#m8=#(+cHx5^ep+!RdJcw?{tgjM6gv+kK>o=6(0-SlFNDf5#o$d)y-dsA(V}eL1U&V61+h(yD_<Z2D?qYp<y*WE<+%JK`NfI5&I4AfM7LBe9{xlF5-T;C_VY<<N@BLa$X;c$)gd*pB7Uov<CyjcKJianp|1&8ZM6R#?J#3qm_3)t+;=!3ElAe+F5L|BC*f>jn6Lxi104tgi$0=vi53V+qi#+Bwcoj*ic%S5PE?Zz)ko&dTNPQMTRMz+QNXMWb$p#Ma5>X15kD@F=A_ThrE>Riu2}lB-v<0g{fCB9VHYc+68;_aor`>d!)pA+P$3q|mmHQ>oK5Wvu+zx_+^G$8d>WmdXH2u1vm#=eS=(=0bA|Du2P>_$h<t97N@qhZ4H*wykh-va6h42h6<J~&to~&Y$*S{!q$Sb}TJ)x2kj}&{YLIT&$#cN1C_5BSBK1e%b@#=*B*r6Abg=Totyn(NO%6vtjADGQp6hxJ1T9>3dh7Qz2SbD`+qpT2Uu_)aMn<_?vQz$+)0ZV(`kp0#;qxguANOjA%X{hJq4=o1ih~Ep%@$f)KW(5q(8;Z!^B?afoF~Q(cbE{nh`$(hpxYGDzZk)*k?Ryfks+CuZg~|k_81}F44{mu?q>m#*j>usKS*%)l35pIJp3ofj1=JcT7Fp;SGjE6_r#e~G@Ezcd;9i(rIRV;c8Y$s@2)@xmQI?jJ@wgBLAd}@{x>}Bxw(YhFjMpX&Y2sy(Xg!#07x#_7=uQ8Wu}@^p)F>Yj`Zv)ArYk5u8l|l(qMDxg@Ww`Z*Y>WEBmE`?$>d6unrd#U!pUdOKhL?<k$gr9lrpu8qF^z?v-ue$srlb=fg)~|m3;*bw5!}wc=1lrI`6?`1k+j0j(ax40bnj%GlLiqaZGxq5^+8;-CpQfZ6|YB4GmFk_*o?Ok=0x<&IyF)I%6I<KG;i&;ayr;#N&uFr$(toF?n8j(<s1g9#G56Z*U*W&#nO?t03LwaV18BIW$jyE5U$7v=Y@2S~hbdGp&)YM)(k=4F0$2;TyiysvA_A3G%?r83m69#WW4KceK>0ozgF52l)qZ>Z%bDbfm9%=m9~lK%&QC#?(F$^soBE2pyvK3@nz)_Do9<46CbrG<0pso<$?HaxMg&?gKzKRy)qLeu2{u75wW7mAa$0v;;X+7yNw#Fcfp;4lqc#;9EO*J<`p5b1xY}jUW68^1ZA+H^;@U#6rj^4K5wqykLhH?LngePBDlya+2tV#db(2tFb@^m%xSwewz)^sXCV7Fq@+XFz1oQDt&>w!W`gOQ2~jTiW*$d0`~~PfqUfzun8?tyWfKg`I0IPrZG*JFhOnzXpdUAsh=u5x<Qi1aA-uM=20QWRHfZkk*BL<VbrF`+bkjO#yMluZko(Mvlgo$P)LM$l(<@WK7fF);@ogT3Hi*|#1}G7t+g+^F{fA`ibS}z7Auz@?6fg7mn9*2-9Jm<YMU8HfN;*jSyV<LzLDe)Y>N`W6a8KZ%<ZtZCpL(<!4Q|MFtr1Ggnh<<NU1AI)R9QA*qChN5aW`gNn(3n7*7sw+}GYpcBUlBg>Vg7)suBZ?uZ9;N}&@qG`C_+E`Wk_1E|Ho0{p-;c-TWg*-$@<2;Hq3f;(ckgf8W6(a%N2k`t0hWvcrcR~|Eud`vi13KuX<T*<u>zk#=2py-Nf-R2ja4KmcGWj_!JKC8I$R5Y>X;w-AZNVMKu;$)(~z^z7=j?xS-jw9}xrEkwCtpW;3mxAn5v@gJ&#4$)w&iAB6y7Z2%_y`Nojj~DFCBD;*op|`2oi9V~er9<Gzg!hG#2mqT7~k{v{!uIz+e16#Wght2-XI!Ip!yibfCm(Ws-O)NSRvj^+9AY%lOk&onW+@C4nUv}GNr)UVUeGN3fKPyfKieN)=3Ymn*<^S0y<p6eJ4tA%u(zhBH8dps9#DW<TI~iiF8A%w>gEHQ``<uu66F==4<4JZeW61>Z9x_F{V};ArN@Fq12*SJSI3NpE!;CbnmqnP<L*(KYQVY6@(mcZIJeoPmeqvI}YTZh*j@r`=5g}(0LdBXMPO@<2mB(OfCHD$>p3t%r?Nu;%2~^^<AIUwO<kL5)QZoXMnk{M0oU4c3zXSy<s%8ZS&BzNqi+gq-6x@aA>3#VX25%$>0P#hs^8YFA+x#AUGe@Ep7XX^y0;>yi~m{RFq9o*O*C`nUPiFn&3m4m_X0HVLga!vH4KEek!67!6=wQ7%(ouRZ?{+Pf(zFNjlQ(RZ_RB{VF>qTN^k2ZRA(|L${8pey=lG#3X>xi-q$l`3JlV=JWNRThqHUsI8Hg;tK;wNM!wP2Hzy*BEZZv4Rc`1L<h-D5tYyvxVx8^?kJ38yDkbIa(W$Y*e3yG5%eKWSJQq(9n6hxZ-p?@V!#K~Yk#*&!ovZN;134fir<G_^30w<h#W-sz!yDKFd6qS{r8<d{C*YS%5_-4I*;F(>0b0fr;1lgrsZ=n*ufAlFeU?GUiA<2vKRYNR*fKJ$)3mgW7x1==W5lrshlfY$_m<{t>(@B`Z8i-Acku6qy{Av0!ieV$m8d~6WIv_?2o+f&;nO@wfp)1#yznhpWc4gtLg&_iq+ofsx?l|;u|qn4Cp#9i?I&;UZpwqqLU9|DeMrOn{n!wjumfeOxZkm%!q*Ytw9UE>QOtSi&#*r2rBRG<n`&VihE^|pp21^g?H89Kpja#hpLSPqo0wn?YLDuyFYfSrd@FW9M3D<jY!teaO*M!d(#e4o>e=6-`oiM2CC(5;(853!qL>=fNWjLMrYpbd8eo(*H^u55VK&lh$Bl}1UFeP{4sH(D$Gma+)30vbRmeM#iYdiOpnrIRB*KJDymC%>X_a&^*|KkR^rL5c&$0!7PNQj(w2p}DJmifQ@IGI@gQqOo<9iu2(BU?0TFc~$wo?TPRsgILja!LvsVCM-VqD5@B*0Oeun`{n760TCm3x%HQnfb@JW&yun~jpy#J@R*#8FqMjswZTS!BnnIfos=4%eVrV<n%HB`pdCs9P#8S_o*_lP!~aw`To3}1QCU@tC)_C6IEK9JHUNnUT2djZg7UNw(!Dh~69wf5`$iw#&Ocnv=km)fc|N`G<w2qk0o)cJ(g4*Bh=jDz4h&~d~rX9^rIc4#I*I%jc1qRj=Y%p_*zMZ0GUlQqx}xo?2J56$h#jckyt?$6%@mM&hMxBH5ryKmOP#F-N9Xu)eTy$MHT)4w~F0(9Bs(&JdvVCphiI{hFT{C<=VTv5oSRCd{#z5Vh+=&5=iA~Cx&c~_QwWAI6!YKRlHO{1nMTTj4yJd;f#DI0j}^}gg7>=w}qVHm-WplZDJQF}(B4*&hT6G+;Nfa}H}P<v+ci7QQlDleF&pEDS4|IDP3fl(a=hA=JQXA(wNXg^z8|E+cVbhJR4m>+r;g*9%i4#T*V&mEli+{lLt$K2WdUmQBv`Ed?J1fAbCUUuR5v$pBCo+f}yyCS6#JUiUvGv2)T908dzURm4->4{}<1o&9&@5-<(1aP_51KS=5P&}9U$ARj1@0zXRvPzFL+TpEl&xmfb^E$w3qRwo_1*c4%X`sW-CV%ssa;eaQI$;IJkx~{qIs+vYX20X56IS1IcDbtg<wA_B>)3q4%n1)j-PS40^PTN{3~}Gvn<ILa<bqoahPfCq8&zeSU$OTb4`+B)D7?DZsjkBufRAN)$0GlE5Ci$41Q_*RxONABw>vmgC3R{V4r(C`sRgKqORYu25jUp+VEL4gJKnDtUFkZQ7h8iWahuDC@T;Ox_a384A@h6e(?A(yt10X~*^pk9=D4kv%*?}0DyvMLIFl>Mb-eB$K5qTn4Ax{eDa3lObwTzYWio@1G+i*5Eit#WdVLvojkzQ?)3Jpng7h?n#q<Ak9QPDPhN$4+;($zWLq5$<B3oXykkC=e*XHl%#|wMu?DooD5bX|Z!~{JWs#CUh22nc2(S)_gQsecc=3y<#$+bKwBmla0D}@IYH|W--cUh7&Dc!UTDp#2Zc<8@Vk@ZC`PJr!qX5}?(3{<a-Un0)=9dMA{f2qY0I9OXUjGkkuAAQa6FaVk)z-}ee;pM7U@9U<crO6%7i$D3bKeB1SNoS7E2X4uMbVE!61(+^Ulr1KsA`zCUL3vkkNr+<hp+0<>c*<Bjqj$bg5=E6S;6Y@Z!Kq+D83>0a8B&Tpx`SaO1??y?DgkUHOCi}L?7Fg*0W}XbU<bd2$aAOyJhh+om6p}qDRdK*f(i~MaTKaTX>%eLI@sWp)i3M*+ZzwRx_H<+a3~p*00G$s=!Vw6!lq4BzVuSgA&z{;IhfeN1`Tf5L`<(@xtq92jH5&@!|zYNUlYn6b2N#06*o+m_#`)Q`Ic6IFq9U}3i`dGe^u!h2LMYhiIa$U8!N!(&Nq?U?>lK5yWHc=B6Y(BXKZ`qvJIF>%9iuV(hWLY-E}xr&aeNil&CUca0`d+!sxGT`**P`TuB3gU%m@JEaI-?E4Lfw#UWSPYgAJ*7kJ&$Aw*2VRkE`R5__$UF@V6~Iq1p)_f3*Mne%&7_e5JGj-h7AuQ+%_hsV2=2U#vTo<{AZnBuPog@goF_*}Gu(R%Y~=&`k0f_keBlD384q2jBo06XD#HqO=z<vWipf-UzI4CP%6&9aIUA743Rbqzly#QGsWrB)HB(I4?M{AbLGW$0X*+Q&w6BATvdZ+oA%K?7*wclJ?LagdpL#(4FCeY4`-Mwf}$fQ#58u)@F&`3hi`dyx40<!KzshthiBa#Nf0U8`skLF_b)XC1YE6|BL7(S)5T2E0kzet3p@93{1&u6Ykcdq{^_=Q(r|-|%qOS#`vLs^*JXC9L}}SKd7@{!~^V1{JL!Y$nBCU*@a%L=3uW$CJ3bZ&kU&xh~!^^*63X1H)#)FK!NtF`Wgc7}j$?sY+|{!C@bkuqn)t?qcRPwEAG4rqqWg7>ue++KXEQULZPTi~sFO5Sj7w`O!8oo{H)J?GYvE1P$blbZ28T>&I#yrAfr+P_Cz=-K}0};hdbA!OZ$Yi2m<0H;~Kbh8Z~x;TUAhAB^Okk6ziz-HE{*+2FXKtTZ}kF_Wk!SjpASWlDMkn<1K8%zp*LPy;)Kqn$;?=k}Smt*8<Ztda)DYB{tui*x6Ml)|*+@KIHwI)XKRQ!nlSozYPFs%zRZ5IsdhR={sIn*MxbIYcrn%%Z&DpnV(>-)=Of`*l^C3l16Iby05kvv<#5_WUSZ98J~RX7Dog-KGCE4Zsc9fTC+7rATH<Ap&7DL@Ybw2tQ`y{jD=+*MoT$kR7tEI{w*eV3R~zRC8PLG?EzlF&~oba`XA^Al4hT2z5y7Vfk%h0vT^eXk5g*#?8p$2IRcq-Ve=YJ3jYY;&++=r8Sm~+wiU)7}QI5mx7WmTscJaXH#6e2~v<~h{b_SLjmv3Uxu82l34;igg*qUxe=0VHz{bG?>0dL7v6!+l(ESL5VB#gp%jCNl-5I#TO`=CB#7Zl@V0P(ztC7I#elLh1fkwI`N_l1*R;6fX5ZYJ%mpJ9Hdq({-Y>khR{%>~M8VKh=6riNWr^}SWXC_wC?_&Y)Dh0@H0Vss(xCNl5%*du{gWMvULvsp5D2kdLj{|87c;C<!On4xVyu`-L_=2MMamF5|Beb&Yr1~zf;XV2<ne9ZPKJv<Z!MNjzu8KBD9wP)oW%k4EBNAYf~98&R<%SzuF45b{`R^_$5v{wBvcWrFyMpz$!@8aCEPoyohlZPY7WOh{(zeescA++;r+0%M_rJSS?&Nb+NP-;+@^-^%>S`Al&5_ATq&3*QxQ`V*;<&r{+V#SP#EHfGjtRJo(y4xqGHa$$wGmf#U_OEk8~$sij(I5jj2df6W8BRowN1KEj&4Gw<1QJyW#$L&RTDXY<5NS6wvFsr*ai+zG_KYNGDE!KOmx>IL7KHIJXM#tQ$w>z!2S%`3!+9J5iW7?Y>6mI<-X!B+x(ivp7F7xFFjvyiZg8qGX;%a$5N0BhmBwWR%M!6-kRZ=GmOup*OW`&e@rET#`ZV<<|Jw?2GR4Zap4Gzsrb3qHBc}o^Hkpmw<R7LmU!fa#7bK0cIW_hX6%JShX?8JOq%&F;{l8W<(QIM86BiCS;osByltH%{m{&HH4)UQW<`bqWnK9zJ&bb_P~5(CI+f2?l{<j;3KU4#Cj9@-p_G!?JDjg>vW+0prZ93urSYP%SFD&aZ5rQl+=LI-76+}f)~tt)fUAhb`kH+ds>za(O7|k<okcb5`?ig7rxZ6mCoJxSV9+KxFV|#N>T`dz{mQ>0OSb9kL!DR;oxbPc(=0f=a=c9hB{h>lGMq-qNq77t4Rt1R$YocyS~|u$`q!5S$Z~XaT74SS1KXJLQoPLamd}X$-+`3<gw#C`ICRfFYdyW6vg33pEDE#E<0m1AX2BuRv>beeg~thuTNwb<W9sT=W5n$;<fyIhJ75FNI=lh`8X2dc|a}!_rsG<AR?AadVs(RlT=HZ^TCr5QgTf@k2whn04{l*&NSJOGAo$#Od!~$Z9JaMjMbL4h6pOa?ya-{XwRV`u`A0%a<fMRk4k&TB3?sG8wcKjyH6Bi6Rj<Z4JlFyjaz~9gS*a+fwVL`GlYgRDQY&CK`|ZWoFB~N#~YRa8?BWN{h}Z6qK#ISpnpW}TOr@Es82KiaK9P5ZN^Yp>i`@y>U%BXv(U@W`+@9bz(zy%*RJ|zUv2b{NEUDt`O3a+bbEr5OBAi0r)wj))4Q73YE!wxJa8tYa+JJzP&A9;>uM*68;-}tU;XSQ0RYmbR{(ka?hTR=J4vW~N>t-#X4H0wv*f?By6z9s(?>_&+$#uSylP(HlSJ-?`YDONkU&~(bZOIVsm{6@Vo;>f*6K9?w!TJF0%xli<P;S#?qgX1-%S@Y<DzGJ^=c|9d%%U%f3?T30oK*LjX_Wd2|CAodUMAT08Zc9>d&b*aH^)@%$b)I_GCJHkQDQPJXQA?x!NR;MeN1PcEK1!BoeAjWYUO4zI&{H1~VTJpY1p=#zCey(*yc7vf>F<6Oi|m!foO%0K_S2c@T3zkwO)VG8|$wN*f_!9~J&Yg;|AGY!!$>zw(;PlUAhU)JBXfHe*Ci16dQRFtSjadY3?C77)r%4b4T#wo$s2I7x+?2gzEQ*cApZj?E>g!6`h<0ZZX9Iq*SEa%{GZX^!A6lqk@=C`mwC0&XwfOH`2vPT6g4_U_#W!y3T^HQbu|A~@@2Q^)Z!qx6RfMcyD_@x%RAHpXa`g*8hGaCF7wVQ5@{r1+8LR7bBhMeZfe$`|kqy=Wk%=Rj{0oBMbHwhPD9$t$)RzIt0JQPNjzR8c+N<Sr(|M67mnb;1DQ*@#>ZYREHBL4z^VBtsn%Opg)L7_DvGJ)%YgQi88+0pelYHNE!%zh2&Y;0u15+ZlEhG4db)Xwal&6do+(my5kk?xhG0{#r6HMlIW*)Q*B&pH1qmTfnv{LyDt&@wE?m#3S9koUfF-cjcrO4E%UWy)FwjRuo-I^kb>vB#h0cVug`(-0ys)fq4|<A%ZhK7CQw5_PNH2J4ow`L{4i(te=Beev!F35U_Ols<5T*4C{pmOd?YH1Dje~?a>BeI%FckT^v~N28jK*4$q@2h!!<8_b2QL_Xu0*r&n`ev)wSGdg2a3w86G*jfMv+K?sQO81P^ystbP42iE;Fj2fXZ2IDB0E1O|OlM?2EZ6CYhuGYE9uG-xKpTPe_2GJK0mXRTq>g`u3J~1J+u<uoDwjo{gyKDk+$g=@8DR+oj*QKq+pL^}Ac|+&c)u*G>WXFK~oxY=jY{y_Xk<9HX#ysbjf&1eps(~V$C(@X`n`6yH^0G9DeTQ5|_i$9PHkZk*%ZyIJylemTv}<T#=deZmNA0ao{^L0u5ClKKUF<n}&=$p=2Nf;hpFSqLwbCFN?5D9I1D}?0U9`k&4-m>ws<Inso~0t+IK}lHrf)o|BGaJa8zUs+%VrO#4(RN7JX);7v#z^>G*ab^(fP07={Y0iWHrB)w&u7&m~K?T0MnDD=np){B<Hi>I4+%#c0P^ge@%m2YI!1PNjAWIU%@<70Pf&`Kwz$@C8G+KTVYqPj$(<g9x-cdhT3@o3Cb!UdP0sx*&M*C*HR!_X<{#p^iC|uS-9$#U0K8LFEf#iGviqb)ck7gM@D+HlrB3r?utT0eRBgmEBH!H3!ShQYwga<ID_0Ip@x)Rr1MXHk2as{tE=WC=`nCxEUr-Bh!sU;MLMYAzehcnmU;;t=+<QWk3aWk8d1r!y{f7n=-w1a>t%<4yV9Wxf8*dinG*+%DS7%MHl@-*f;EVEn)?vC0gC@{%Lfkp2a>Z}UdfXkHb`pc+AFkJXj!s^PO@q&(~ZMb;^P0mZ3mV-CJ1@n0!m}k=Q^8X&`?(%2*%i9R=HewQdke*v1M6iTccf{ZB<1+*W*4Y+K+eoUt1SL{s%B=bPBOXwogu@jF{@$2+6jj7QP`^v)&w#uBARf4#BI+6c2c#phioG{MCh$0`FXhx9nsnwjU3kYnni0B@73rEI51B?M9Z%cr&8Z>Lawb&|L(J_O&;2Vh|~;Q;KMaG6107f?DhjQx0D!r34=4=;h#0Ciks~P|nZ3BKaD8q=UEa0E7}u1D#y)W^q);Fl)@xQg6s}uV`%fY5j)_4pPau(<Zt&B!TeeR3km6a0y@Xj8^QqOIl?IP#qTZrr!urGgLD7UmIc93CoKg^tLEJs6f>xNRo8@8eJCdOOJVa#xUxXZDehka9$l4GVgxbX}sSYnkmcUEJJU9bQqZGHOXZdv4Q?opqNKlho4Zy*ZatO$PGuo+ntT!nPtu&3@-NjtJ>7wu|L0k+fTw^k31=!a9lkS@JMw}O6sgyj<~zU&SMRcO8_M^&kJ{bL0Y|vou`pQt)AuInF&-WwlKpm8hAVyRJD9|lD~Q*6aoOFqp5Ohis%vnMM3gPB(>iH>Sm<;KXD`(ih?y1Vu-XCB!}jM3QqUFNg`tqr|dJnG@?&<jqR4V2_k;WFB&*ZJRiM?jQMcUkF3~y#<bc_mK@GE;oCp|N=94+({y7?A%g6DEGnppOuP{({Fu?5n?)fZ#kxYgFv4iSkiIMZBVg#CM5u?-9a#(ZO-}gOAn492V085l^@#W9bi#_p*v>CO=R;}YDRym8Jgj77k#72u`Wp7xdn%OzxNUCM3o8X5EJ?9FVwu77-}B0N_F_S)K-h+^=ij<Bm=jU(Ovle$8Q<WazzhSo6jiQVmaze&9+BRoVjoq!I9V8eFQ_~r@FD9p#jb=PYX#RDbucM?Wie4%OKc39tJA?L!*>u6wsl0;9G8*#kqgBvks(Bo;7RUOYpzY<<HL4LmlE2;1$cZEDbe2?6Pouhe`fAzL~|t>R#=*Kfwn=2=Z>-?&p6td_l_sUe1O*wy0<GM__ytXvpdFIu0Lg)z_$c!p{1Ejm^PGy!=j@8byFUt%9wx%w0d08mb0$`H>=^TiM9Bb#*Ac3qp1|*I}Imo#01B*jC_=dQ2mA$U1+t?z#()#Z(jxNXx8&~xdqK=JpaPi<HUlDRZC&h$F@)LSJw6)oMU(EO8%OC4i}X)0j#++L(3~!;6T-GewzqwsPk{BI@BBf0BpTw{lOl{VGLjO)NB`t*Md`_kNENTNdMX|OJ%!Yz;r}XRHZ@eY@NjhMcFlP9X>frB_p}o_y(U)u-KXN|LN?H0vx>J(`KwnZhleJ9>ZERJqR5`pe2fIZ&gzOWToIIG3T%6ncRlaPDA0`^)D_&T}hVF6SkIGiH3QrX&aw_{}ijOT;n^n$QHf&i>}w2&5*L@89S~{42eI4i`S06ALx%LZ%Gczgc;Inf^?KOkATPVpwL(8Et*e(5SO{W<;kno=!|xsk^1*hJSm?I#>4MJho-Lv>6o~4AMwzM4k$Xl*t(23Z%4C@X@4v@Agbd1Y0gN`&y|wtcxdLpWsTW0j_8=MyX>Hhp<-?SEOivWivNVf_o>#Wwj{u+P#7r8YryVTcLWe%MIgmKhj;HIj2+DQtAaLwJ0xs*+6vOIKv$EuWR5I&J$#i84uFEIYhFVdd`>k4lwRbNe=ZFxp*TJ@NVX+eLB;*q4E6ZLkig}E!LzCy-#{%qe7&j&E~|wr54ptz|7m_5*<TRa>)p*?24AJ50}|t$z?|cVvf@=0LlH{o$bKeGu(%)9P1#+Bp91PE%eP6|$^8mP;;Cm<s-g(p;H}Py6!f-S_i0i5;NPzyDi|bc;GyBB2c0!CX0SNB<q{`g%~hAx<{Ro6X0j@GPfNLb+>9!hsO6L&He+5#@CBlsssM5kk)TY+yP*8edN=9N-wRpliS;+uN8yrzuwe{$%04D$T#@C_<WT;0z5oqTL8w%<GOC&aqEf$L(liXU8ojyvQaLM$U7<e0@YN`5s__oGzfZ%#c<tnL>Aoa=4jqFow`hA!%YItgZsLD~grY?s??^_Xq|BLccqDw7CCm5kbuvpQXR7ugoHJy;z^Gl*5(&UB1DjL1n=!^NP>zKZ>D$AUCq%lrR@V@c9Pc;*%PbK*=@rEc*>xuBH4%)yS4;z$xN7y(>B&_2OqIBA+TbY@Z%^RH&oTH2-$T9y5uoB$n5rLYw>!1fR>M;x>!qoZyhWBpP?kzL1tx%yxpfrPm0W3Kj*U3;A7K}1PX6npth9+hyi6tZW2*W}ctK&Q-23QqWIX|4M#<9JzPMuNP+=oWV!JV|Tk=E3r_(n5^S4PXspRqXnR9pjd1!m0MLk6_km4KyD80bD8d9$JzYx$6Tco$QR<jGCL+yULiD2W>7p^!(Z+rwVP^{knS~Kzo689h)^OGZD%^)_JamF^!5S=cC0F~GXeyA;|7~LcvO6A0pn6riWshYKd$+sfTyRK1;B@i>@&SfIJ(A0Scl7R+>GnE6BgJ;<59zM-Cs*w+S@Y+DKr1>jKEKgAl%H=tBE8mN$aRI=nxrAI;4}u9t|NP}E=@G;xhTyC36B^pKDJbSy!o-?iit9Am+#lhtxd3|2@sT;*pTpL1{%2*&1te|&mDwos#u2qZui#-;mLpj)yWe(-s6)+|<M8qckNopS(p>Q9ELmGw*NK+|?=6YQj*Ka8f$6>rg5dWI9u5?{^K#K|fRa|LQDgb22R!Jyja)iA>Z)o&sDxuk!JSwe0nu@aYJg;i==RzI>5?C+Lsk9TK_;BzUene<*QD~ODT%EZ!DRO`C0zzMo|yjYsi|0wrIrLGwk$ZqY9P#91YDyeUh(kWEp0~n)yF+TDo9G+&J7S3dx^tg5SB_fYwrN7K#QoADVSthsuGVu9H*!j)(it%gRw=8Odxi3M)yGdipE$>)%b3W02moS1i6>=zp*Lnc{RUX?`DV}>Wxi4yHtge)cjzj5MEp40?91DxvQXy{pT?gv<;nHpnc?ivC0{(uI2Q_6X4SlX@PM;F-vuGAU)532ldygy2c+wMDV&17!C%Gt^Rcg=~?(%+T!wjY&DwpDXDyKmU?7`6s$>XmPs*U`$3Ex=6RaCnKL;$N*lF6UY?lauv>}ClAX8iZrL3IqJ`cy-+i+!<hZ_9$Nbb(s6zd9nt$^Ljl(?2K)}MAqMWT__07>3^w#@23HTUXeh+(m?uLy3RnS3XjD9FenDXf-J!GU|HDyUG5|>>i$y-vvwc??daC!Xg&h}#09x?3UR@8MYc9cxV=?v-!(>yED5Mjn)j1vIS^b1@>qfVybEaZ50707uUP;FB}yQhAJSqD0{lAN6}rsxX<p)LPPNHAi&>n{gm5UoHe+DpM=a1+TX<`u@KZejJM>Fq_<MnIR9+)xG-_Mw3f)It|MK{6YVH{6{!D0py!+yF}y!3I5f()nPCZYt<w8?y#x7F5J*c-wAfXLP$E6*4iGq1aT<*_18@E6J7<-%o7s3qChu7t5BNg0l;e3sPArgyu?KR3~b1AsGf%)^Cogz}mNoy+^yfFW*(cSCv6qojpwKWXXO?PoJ&VDhs!oOT#1BFDPa0fh$Z_6D2*H0)tAHJm!zIddA7_g3$^8Kf>@_+nyWzc0SZ7AJ-xG%#q_WY8j4!b7U3KGG)JxHrfIyu-ib`44(>e&7(&+3h7<1f2HtL*8kbDSN5v_1L-lFeTNtKOkX<^IvJpDTUTdqrD(5V?~f3EtAtvUBSm{<B--eDg0jcX2pe;@M)u{>`fDX>q=C2#`(Rv`7kvNA4hg6#Ng?+$dSv{8_O2wzf1@SLLABK3gh})GUXh(cohoP0>T|ktH%HTGG}h(!XR?Ri=&pet;+h!Uk5*A@ySN5nk-@4KLFM;20a1nxOsw6~<2B!ulHRyDFkZ;W|FBr5mIi<p*KhMVRCALED;9F8n=tMRO^!5$-Kx*If=b&Z2d*T#uTd7G0l;z5L#wVo<sd&g)787gXm?@;Y8c<d5A|>Rl@)z<a-$wTQ6>UzDV9IT!t$@Z;=+;IGg->7&+43*fwR8Ts<3yC@pdo@O2*QHR*x^g_GXp8;|Yw~Dn}(AT}kayE$f@iVT}Hng)cCj9UMH5CB7<D8~r=nH?nMmb006F^(FhN0qqSTG0lPijjVX0U>}cV2&66FOsoqN3onp}&1u(?0y^9c_5~^6Nc88R1*L097oj3g_9U1KU<5EA(8S|_8u4Gc{2<~AwxsBNfSZ#D80sWkB49KF5ix(O{npKt868Ue5EzL9a3RnwtL#V_et-yQa^gV*dOaO4Bo>I70LjHe0O|m7eQe-Lt^=Y5L2$u5mGP`DO@?(+^h&X9h}?q_;ED-|Yq+{3;9NH@HqcdOH%vDvHJ1#n*5S)Dqx>%fbctGmw$yohF0##iPuG$?+RI^MX3to8^b0bqdPW}mW;7Vc5OjmR@#1T4C?T<iyvRO4Q?C_#O~^C!u$$@knErUZLNt&GKe;oy`*D2O=qrr4P#F{DXEG82awyyZ*S*hdX|laF|MwI~9^S28f5r4)E1Ggd$*s8a*woN>zPTnWYK60#0szc@bde^)mVTFaf;-2nCP*4qfs~DC*C<xEUGF`a6lD!E)LGha&l$ID9gUyjxmb*&y>QVfPouM^f==mIfTFTSr;#Uv$$(=;n;#eEc}x-pTK8h5I=bm}qZ3c=dldq%`gUdDqM?}^`_+>t%B=xn+()|IEiv*h@)9|u|C;Yjvdn^Xv`?87rLw@Jrs6amEop=;lEEyB4NYJ~br7|iQG^9_H9H198_{V$i2$MChMwv;7fx+kyA#kIr114f0Za66q2SC~4Nx;FQNxIOl!=;d#-$e(6RdoB@65BR)j+mPv;7T^DtB6dRIC&(*pQs-Bu(_c?2s~_irP3qxEHb%MQFcD^SJt&7z}<?zQ?uX$^vgj$h9<YHTk+-fFPoo7vfX@&|Q7QdM$<HMF@_Yy|5CDv6xaujS4_wj%5rE8*#-8mp0H+zBWL9WdoFk@QWwIN6qj?)7qXKUjYQ)1;a8-Iic+Wi?Vc_^c-`v7qMN-oqWrL1pJ@W>0T6>PM#>3!vy}xq70pgm_mvUznA~>YlGs3lhp|5mk+?^>KJF-tRFC|xIz`8UHC)1jmS)zaN69(6$G7GU*c-%X%SZ!Ll1&06BD@VAb@M)5J7iX7RAg~HvcW0a*e#lLP<Cl@v9y3)OnO*YR_^%y35o+Jzf^|l6mk$cKtAR<|;VR;3NsD7!x!&F>p~daNh|7$<i<$o7FCfoBb}rV$5IdU$a>H7kWHWn3^afehOW%glHbH_X{n2gi$FN9p4)<;RWgK^rm#+bPSV#m_RJ(!UGlHiwYlU#jn+$?i9;e`oj}aB&e@{LpcXXNZiV|da;uFVz!>kg8VJ81h~4bowiaHrkcS<65Yts_0DT*_!eS99iW86Q<N^26OVELGW`6+7!aYElJ)9zhN2aQCFP=`ksd@p=Na5xw%Tniavt3PnSt>Q{vorRNY7EXi<m%2pW&lNPlVW4*)MPoO#b_q;KrLNL0<hl8jXa0SwmaB85Y5RPes7>grH%KUgur;;xM*jc5>+<qqvu=KpeUKn>I7a%<Hbh+SVOvlWTi4S*?7X_&0LUto9lrbRuVzboI(1-fAjMQ<SFg>stOLOWho&2#h*!aE+;*-IH4M`bRMxdenuKHqito#aWBa(+Vu@!eGXMroXVF<g^2hW7GMdx;-2+xcIZq=`SeRH(cOaSDO#$C66hbH6EkIE0O0+kSA}^<Ud(iVB_hg261VuHuOob?Vks;doqbelW#P~he_1uFe_cT`B#1B=)*gNbFU%vt*W4F)bW@Ky_63Ovi<O;@R2h56Y@Ri?<O%NK0sPfJi21RAk51l*u&iB1TdXke*@H4RI>Qk-^E4lr%<Cgl9jQHQXG7v=w`Cfcx1&XzYI2lnW<+4k3v47X*DI2a)yISL<bz24ypvKjrGl99X!9;D&~sr3h%#KlfH{^3pla+hh<ChJwyJJMJk<ynU1QEZ!Il&^MDcuYa|LSz610D=v0;Ys#mg7p8HImzCI|P*GbJRPQ>Zl*D%H5RxYE^cr!w1CAn8ov`{~zG`e;BIctWJlK#Z($sl8a>RhG2Hu$33)7-2asW9{DVOJ=W=yi12$X(FW$PC}NO9bmYep?pAclRVt#5GtA93+-|?8cq@B4e#u9c?jd0hyO=t#^AkAme4G8ax~<CDcLdR!>BXE-DEjU~7TbSfy*sPSBt@G|?FuWXpPniAAMU=@cak7G)4Q6nZnH6N_}8Y^SOI;Nb21<5dIhv_%tV6s!;ereOjxS{)VV{{L{G0LqKljRRQmE8guT)QWadurHL<vAYjLJs1H~!om$)Z9=A6i@M<71U4ODLv{*1+~{VnzvT?#V^iWOo&<Z~wPSSZBq>DLZh_-z!xG_QZK^c&-~bJu9v_HW>pQ)1=%RWRoPe61FH<`R&jmE?qN66IIz(1V7g5k0y%zS6(&f6ICPU=e$fy60i=7~vObf$^kIp4%+~aKqiO)f<*h()muoo>?4Ykb~KVT&dz-RH+uf_64^&Y6|s}VjjhV_2v+Vwl9av%k}C8zj#+g_-lU{`luid*Xs)_RvwBByT16INO7{7gbC9~D@6Yb)F#;gDu_tNQ!~*6ba#v*U+1h!-1=|Df}Dw^fKEuqfQ{fj)FAmt*UQf@3M`NJCm8lRlsd2<@L*!kvgG<xOzc%sUek`_Y)n%pL<EBIg0~NBhA6t;H}&RG8$RVim3T*%M0}00aB)>aT^)RE|TVf$5ueulK2O6Dyu-wUAUe(sq@LqsH$}G7Nty#Xv8}RpjgcjG4N|USk#6lZ=*oYZ4CG6C-BkS+iQ8S4hLnO1@rDx6o6wEi073asYt*9i?9d=eVZ_6x#w5i9vfS&eH7qF2wNY$G`GoX)Ym!Tz$&L&r~Ki=}!4sZz)VWAerqTdYVkXAex4*if^w=*Cg=EpB8<rg<#?@eNO}b3b6_B36_E$pV6Q-VbG6w&1dO?{fedNEId^EmIh6>=EW(1iLP2mY0S5Rslonv$%;=ENc?lo8tiWY<f4{?WAzTs5r)<!Pm|vb*SnMKj$H`H*Do4fS{2oi*CQ1Nam^00vkL9L;qRIJ-t;|{#5<zLyp9=Isw7KQ07!?I5yeRHld7F;am=x`Iv0Km;p+O&FLge;@hwB5f;mCp4G;rXy*BFh`;$#;q4d4@dtg(AcaT|M8ncbjqBft7m5b4YE8K<yCGHm|zVLQFyaM*WU{kdV+{%6{^k^c<r(EVDPl@)&S>4`|eVM^iu!^aHf;<RCDflSIrQJg<avLQ8@_1fheh~?eLoGlNA9+NHqpEg<D|~P&aX`^35pO*D*Mg3;ZdK+Jgy8uy8pUzUI+8v-{L>Z#(e>f!%|0u3GhD#qAFCz+I}<u)k{%E7rzLTB^@4Pu(VVUL{gv2~|A}Xd`zxO<>i5|qJ{fkn*0lz(_EQ(~Y^bj2rE$*|&nKV5qnPbieX_IEbY{Dzo&|PUyRtrcu->_?7S)Ok?gZu&&jN+EbF|g$AnT7p%T^9Ll@a$JlF?#i4R(AjmP6pKJi_)kz*hML_JME9^*<6_e$mdw6RQID(r|2|t-z$OH*bk0Z;G}3_E}08r;5C3&00YdwifO*afyA&P<XYW;@UmPFDcJgjpJf0D&x_Gk)(r1hsbWaiq~!!CF0K3o+Fl)I}u;oQ5frb+d<|Z1Il$gnNjEZNj=YkiSEHHUT#j5Py%=gyEQO`v4%B#cWNNmP6I%PE(R6}Fa9AVTloXNv6cV#->+JjXe^_v4B(Xi={gQeo(kVj(VbKZQq*Ii<8G=9InT7AVt3cKzqv@zb(n;3p+^lNuS>Eyr@F9h8tD-gQlyDm!T}Yc+-1~(m$oyF210I@RcrZ#jA6lh@>iT3NkdLS7$O3X41pg&$2Xu?Enh4|VFEM)zikwS<B)sa^tyeH!0N%Chobx~u(b3$0g@~PryVW23_K^xen0!JYvcWNv>+B{qlA#m(k;QVWW8u6P&C7R9_6%V1hz8bxp23s5~LuI?*^)4tF+20q5|Zmc(0umm$-&x>*AX;IA=P@Pk|>~v<Y+x@7|BgYyRdw;qs_}?=3hoM;%h;$e?e1Z(lbe3|3MchboU@+i+IWo^Kp$42k#o7E|f_f(}d<10AIP92+<nkZU?-kT%Zf8jl5l5_BAJbfbcCBdVMIGY$kGAkejOx|nj#vL*xU1IP!&lpF*iQ>yfF_eUTI65?uHsnP>^LlV4da3C)#KybIi&-4NA@T0H_qN_Y4yegB-QSbzs9avF3lM9bU6)-4I$(C{tM@=VftKMECRA;e;JQ>QHG*CF%-r!bZVapomOc8@8fwE1F4cgDuXPz?pc&b?dsywn>`bvh|yuI>8)23((`hE$4tWDIIBU{)Jts-4~aZq#&rF(7G3WjqP$%)8gtG7fQ+hADo>uFBg#%9I(qHem@6fZmDeMSj=u?|~q2@fvk&WuM`rOc^;dny93D<Dpas5e7{g$EzCl8%5uV$lINC-EeA9XH1eGU*aCQn3pJxY{^cfAgrj7wzPlx&_k`o|(Mwl*a#izyWD%_VJLMdVRdV|Hs3`|0;18>+XnvqiRLsaeL>K+EU5(^FW;{JRZR(Po|wnJk?1eAw)mWna&k$0~2o$C+L6kVn{;R$sCZvzfRjJ0+oKg_238!Ylek}yqYL@qPa#ms|HWf4bDT3Hvl41kB@N4#T(kGyID}N=FK63>i)|c@1hlgkd#9%eSZ-o$0JL-)1oZqj^H;YL)dkTJBI_;H=05jQ5(P!5r?hX#)_B6CXNYF^{zO*rpRe6jGeJjcBM2%7{79}@F@i!na4Fb@DMxY7Fa!p>?S~!M}|Mjm<1V70)R#xygj%Hwj#740s@$0{PctR2SOwcmpk2TPSBx)R8Apd1cl3<(1ut8R<kV1qVu03X9y;77E~ig(rZK;$16R4Jd^(~hjc!(3WJ`fj)@dNXAQQZM!>1ja;d~_fYyC3+;tzatpM(Ruh3<e5NQx)mjcZ{rt4ix0cjy9U5S@YT%9Z)<;pe)@V0uwxq9A#dG~}u_0Bc}l9YxHewP=6G;d4*^Wm%6v`XTP#zKDGQc+f<fCmhAax0{m7=vRFKrZdYB1F_U!qb4)n}Im{5e(zAlTXB*OiS=>@7x_jrFrIXVWdy|3UHOq^cJQ_YJ<7kl0{0wwkGz8pfW-Ky_3iS4oC!($n03<L${NBCWLuwRMvODu-ApQC6Wf&)mRpa9W&;!|Byy`g1KJbc4On8F}PT0!|T<7r)H+_o+)I6PH2S*Xr#w&V;Z37vJxadpf6m%ex}C2`f?{=>t5Xg{Jy;(?KPa+!_R`ca?9F9$KYiNz`dJ9&ZZ7p{0xi^ZO)umBP>B#h)3M#1x;<IdX2Z9V8^dv@HH~_8Ol!76E?tT5}IgQhdHy;hETYfW0E9e!h9UST7Jp%eJHJmbGX;Z5P2*~v4}w(%xl0K+x-4~s*xA5OTBr&s08z?zsy4L(dHb+U(T~a3j>pWeMRC1ejI+-nt}hwt=rj&frSS63PYp!^ZHdeko;3lKJsy_7E{EBBAE4?uxXM2=>hoJ1BH}j7Sxo1Wu2R>uH#}?=UX1T>;>{TUx(U`sL>bbeBdSLcJiYY#klr0m+CF*N}4K@kHodfT}%L8`AHXVc>>7dX*b5!1Hs}L2M<axBRR;FETH=^Qe;Z-xn7b`IUl3!@{p1zUF?$;D4K>-A81~5=>KPUeeKJm2X9uw+MTE(4xO6HO@uA{k0rB9wM~Y=r^F}%!MdneegMT<l-Sa?hz`FU(5qf`VLSNGm_}8_G%Ol|EhYyqtp~fq8zt^&G8aE`Fo`otQ|cRh4V$ara2**eTk;RT31wE~`@ssGLEXgtad<4)$%mWMdImeO!bC5py{gNdRi^llI#^-FcSxTC_JHi@*ik(P#6g79mb)nxu-|`I^H`276Yt1AZ^095eG9tC^6@R<@IlZH9(a(L4WV*4efGh8@N06SW!thiL+I2Q025GiK7v9l`o@#!I1P&5*jZBUqH0NB12){$s@xh@F+#csjnWLMZ&h<nM<D{Lsy}DsW_EEI;_#UN$Kk`H0WEGukwL#FNFyhp|IDbOnUg<Up;Bbz1=46*zEoaOBix?mPL{wykp~Y`lV1%me(Q52bD2aVrC(hbu<}7RLnM{fjGpx?lY+*I=c+}l@X4mLX4*AtNH2k}o+7F!bM};{(hNTUjPUGnF*iwFzktto5VHM)2WRP5ha~qus4!*BWO--fnEQF|$ZF6$53>Hsa>#BKx2`P5D%Ua26Zjy(1G!k4*yOuA*pM4SI4YoMGsW&9+n?z)4srBe*s5KGyIfrHMdbs77Mp*n-*bcT`EOCtt(ahfv-R(-MLSaG4*3ovAI_;qAK5u`SNdI^4<@|IC!#{iG;#<4VL6LETo}R4<Q04`>#k|86`7D2|G0t6s$}J>im}N)N52`1Qq3hG&$^((X<@ETDr#9}<d&_Yf)t_(yb!EykUEZou98%TILg{~G!p+#MhMicLE|X|`P64OO3s~bQZvvGj2gcNm0TC7W4!sLHW+n|F!7SSq?8IY+~rsxZYOFm^RriHZeO_N(wW@@BdK@aF}HQ#31-D|&XXnbw~pR{N)%RPWhrrXBfOZa_xg&tzs*Czywo@>f~X`<DL+$_vb-QNPE*22cbBwZjLjKMuq^5OX3%YTY<xMa9X-_5#x~k7^R@)?lyNnD7j`LS)IdC<tg09`?1eD#de<w;(8ykJ>-m3zWgH~EPaV5!utqi}?IZmk@MWnB*3VH?!{E*QF5=`zzQ1s+2yzdyo@k4gDNPUkU%T7BuxvAMk!qQ55Df7xc}n}&r3&A>v!)d~9)7Y#0|5Rx-3+>vHi%wVgnucuN_K(0>NCUqof@W@DTaih$u?SC(sEU}kyGp2!0QS-X>?WB2*~T+IIN@DF})pXBr8Na`Mw2i-ER+Pv1+E-i5pm&gH$}}sV<VNm78riu9%!VRz?gaZgTM7G4XI>6hm%KIiy;04Z;!<<2pac+7_&zm}OYj?a!FGi-_ahNb$kc<b7GEW7@fqO0?u|lR?I`pqi<@xg#;hOPOzK_(+*yCjeGla5|&Qkd}-<q~-iNwl+6pvj%<aSrF^bXA;c7oqb{<@Qx~h$S$G>>ui|{t3SxK-z981=3ja8#bT{(NBL4Xi~wc_bx1%x?#^y~^q67|uYqS^Ust$z{o4>|7L?8kUNyy05@dKg<NE-uq<m%{?_rhsb1rsrRwkt}8&{kcSHkRG4jB5<AWBQ_iEj-wNPUVgpd<*o5HWwC1lM!gMYWk+S5u9WRtvgmz%o3G1{`2Q&wz?4rI9EEE4x#GbR8{{dv7VmN1b1(%B!^22|qOrj(5pz2UGCr7mF6*>LB`!&&%TdAu5C*$%87>7c%J~md?LOpaIqy<KD{rM}x$!`>hERnXiO98njFMv0U-F9N8^?#!8d_=c&l#f^MrGQ@IbZsCu3=KcQo)M3@621Q2w+%~dlNS1>8R6+#Hy(A&CH=*~w?D3&&o`}&KX2TPijdO^)^o;U-ehMCU7Tl{(OYB@xQV(y8kB3QJdLPC3h9<}FaGqo)GMm(qR=q2wZ-ci^?ohxTL`m}Xb3$sg`po#aip+7(x8OjiN(G>=ma#E%`Xt^1d6T8MRlmn6$-GyXED#|)=UZE}Te20wtPE>pmN!~%#bA1ct6xKb8VY$wm&$ytdz-s3AJ8Sne4W|ou7gz%fgSeg)4jZH%BV$&;mHyNH^#y`r{GZDvE6%b&{QyZB^>Y!7<IWCxP(MH;u1Dc}vJup!V^SK*rR*-`DBE{Q+j8sw0`CLb5(kkyH-P%!5p~CNG7*o*<0*juwLsUkd%b}f=QgsbY$R7p%n);R>go}&SL2;hF^W;kzu%6%!W+r9FuywZ%&ViqW6~^b@If>flCyWdp?b5lE(~i(fVME(4F*MPQ>m4alzcT7d<)af#r3-EbKt%Eo3ARS_2XPytJvn;O+TbaM-ENi(`HAlMj_@a$DOCC6%9gh*yR2*Nb*1fz~OxY^9&svX%auxRG(n2b{|k3I53Q_7+-qzSd0BkLe|<QY^^G`T+zg*C#wfcrfi5og#`5B%5m5eGyp+#55Y4ZB<6gL#ugCvy5@5k^sDbG+U1J(US$M3B#t>gBdjK*amDa#fg22TMvqDtVPT3Nq{Wfe0nhnafL*UMfgJ3+dZxd}Ht>%XN<Oclk6G*qe+neKoM9eTWTyys5z;f?;~tI@9(^SY(AORC)pox%Jqq?rDC`M+1WIVV$7aLbYhA@4P|#a<f&>(7C>zdOLORyOjP(d)P(y}FOG3CvBDaXdcVx;q6jyWy-UL6erRZF~YR?pqLJcyxKQT{7YNv3h!Ds+h9r>>rYhmy`wldGAdz+tlVFub{BdMEUY6h-eEj`-fGDp2cgiNciT)03^2Zwg4ehFnqH@SHnC5pUP|I6iGw=&d+&=sm{f1!^lKhpvQ0y>R2n^*lXn6?#bTeRxt`8N~|9K~Lk*HbmDv)i&RbBa0e;y&+MEb>P66n6CW$z2PlD>OM=Zix3|*j5;va~0Dj!hObrL>ZQb;c8ZXI43D^41svbNY|YP<~~{K&1#$fTl7HgJOW6^T26_)ov~YIArHL~Zm3jqj&cYE(ldlb@I|FS>p?*aDmB0xyVi%I`+M+0VC8FnlF@y~_VnMLdWdkX2Tw!SYkdnD4@HwXr`#raM>1J&?1^91AZ06uyHCOGbr=u07X#d~Nt|9J%0!eW%WdZo8kVwlrImA#DJS_)o`yLUB1eQ{$wB)L?1gF|yH2AqMaR>kCGmFL0R~T3q8K#`m(J@enm8F`>AOrruqw=R(l;FsT|*#5$K0I)E*nQRA!Jl~y+Ej>4sh?8z3CD`)iq8&{S;XxCGd&YC&7q}niWQi|1F`*Q*)yk;Gm8i=F$Jm`49ZC@dqylCb06tU^xE>*&D>ST&TGzQHxW2s4zPZanNeuDzsXDxvk6<2!WDtz7NEU`Od7=pEC{S8F+@@=9*GwDJJCdL}!wmqR#DbC*0pxT8I0H_lM8Tl`tMyAU+h{E8yV03KokYgI34?&~%;#p_bpcn_aN!qWcZ5b&_p#cHyLKQ@v|_4P=uDSlhgk0X5*T+>3}(fE9pkLjKI3E4Nwg6Xh0V)eG%1<ar)L#Ounf2j95a?fHQ(-mQVxNe`|z+4<30ez>0b>W447oVUKO78`(#oKm;Y^3CEBB0jk)WFlWuQe?x;IS#O%PTc9;89miMqjH>c+<SZS3-1~j|8J5ArG5JUW*_!1roy7-<J+hN++q17l0jMq!5R2n_>SOEk}$Z)K0>gmLrh6l!$?RW&Ugk?v9q^a(jpvd%zv|_yRGl`J@gmHt$B^;*Jtqe<7hcXK*9G^FA6^Sw3z@*QY|dRKS`AG4j8Px?t@a5_R4OxhYMxZ$BZc2Q1sHjyeL@#(48buy(E)$LXBho*{~p0+IPXwG;4vjaG*3N2Iw{3?FmRzDTM8w-nE4ckvPtU>g(bddY!m%;kzlS6Z^U`I9%7u`G#X`v%9eTQl`aTHR`8Ru~Q*-@EpGeh^x5Zy#Zc>1MMD+W#q$NoCDx${8O~D*St^WmCQFDpsbVzS?g#F91yaN<_@nR@`R5Yl<rIoF$?F9etjrNVXIi+2n0ss8$Ie`snYVFU<i=j&3grUX+TZxVa)!v&!>@w*Sc8O&Uo5*C*oP&to>KJ7<!Aaw!p;J9qy$4Xcb|Xe-Zq;|Lo4QU5P5XhP1A;6LM3d1Z9tkgqmxXm(w4yp}r$F)h!7c2OJ7WaIbMP3#m$=vXRBigROr%CqS=07UkoyEjqp#JmtML<X_k+mbpjPYAioUdj@g@evHV*M?Wx5B!P)<qCAdoPZCv90o{pO`!2OM)V!A!H+#6h%<9if@=O&E#UDwcq&~@kiXwR|JdoWsv1p+SNOqE8c!4khcNh6Ac9Jv4zgcg1y>Kmx(bu(ysd9PU2~_qHmfS%D3RJ)hV+csYrlYfD&A&Q&I+8a3qP$uRABnp0R#*I*Ln8sBdmm*o2?EDj(#R7LaJHSd^Wj1rz)V{WOr{lX2`K@m3HBs6*=P9{bF-QwnWMCqOEJGAXiC?=3{R5pu6<rP1TNHr88PcxNf-*BJdd}(Iiyl3(UKO!yRU0a|KFgjV2J1=vheH36Q;V5>CDlC!eX@wg;rm3;rjhNk1}d1yc>_b?A=SQJ5up>yANY9LUXtfY$8;x#_l012_)p3`#HGEh@ei~!nQgCkey*G9BixUu|yPO60?WeJ0E8;vb4Z&N=cF%WJ(;kGh^u?)_0{Y!3I(%*sut*$_xgyowh8LQ)+9FWd@2m<IXv8D>$c5)TfRD4#vF%m9R$I8QQ)YogAi1g)oiXdI|~6RNGJrKt85x*W8yp1_**Ku?)k7N#=DYVF1E{Ip<abxwyThBOvNm0VNy>MhWCu@pdcosGG;6rDaJmrxw%CQ?X#ud`@Ok=A~qD>DKn9n@*$mTQTg-h8Rqq&qv2utQr_mTAp<Z2Y2sui>w1JJf%hRcy>Qcb=f*D<=f)MzK*GUJE>k5w7A*zLH3t*(1DrRO6p`E`y&P_{Mx6*IyJeo{|lWwdGhR^`ZV#}?4MGT9Uh00)X*NCEU0iYA`%+n4JJW{(b@RC3?HH7zNZ<q0Ko6J6A>c7iwvLlZwn3CPBy2cMXM-;B_pFeCyxp7Bzp!wToR1Zio)_q{cJNEq<4IBHQLAKTc8cPKU3QtpXs3<pH#I)d-6sd(4=#9jpx4Ln6vCD+%50xo$+x328Kkgxz+}X?YeO$2+)+PDD$Rnpm+AfEWQlJhgNDsjWU?gchq7h2}D;d;8QW1q{$-f(>0m`-^pT}6b7Qn#dUI#8x|1`{3_kRaQ{}wKXm6VX`Y)BH3>3vhHg|-+OcM9ZkW=|T-x9S!E)okt7ll}XM9NJ1@Q##CUrqZ3U%GY6Anukp!yc@(eMkmGA5g{giHbhk#dn|Pc1%ToN@510sjeah&Kna?#>OP0(`#B0je>WX~kBJPrNwbMsyEWj7csDJ+VuI7`<DE05Nf;4&ys(KKs=mJDyu<4GeLUcNt2{{vFgq+P=bgxO(0!4z|ma*wDy5fsstVU<qjQ-<oGe=u~3oNjQ!j69QfVYV{dI)K0U&L@S{&Uo(EyTf8we8^yF^Ub@^4ood;ADq7UUmIs^_!FD(gy4e`n5HNaCtk55oL3}f2w%}~Dn+sYsr+9uZ{?mUnBC2{rmI*xrc{k)1I1w3lFkZsnQ7f+i&J6K$0Z#BfBI1#gF^s3Z?zXc1_nW>`Du%cW%Mk=BC;BR^01Y{+$JgMH%@z5HH-i*`oGq9pG1GtARN_MNGPU_DHo^;pND(y;McIZ9F)rX*)e8XqRKJP>GFW#ELef_UAB&4@!_}~8lxMKU(XOg=$A4KUs|TF)O4qxhzE0f+PHvR__m;ede;PG#qw)mT$bPC;r~`ZcGdS?`6X{W$$gW7257ff?zrzBm%G;vhrG^R<Nv=GD5k`#OY0Z^svM~-DYRwhqbpmhonavbiOyn1<P3N>#D#)DbyGjWq7q0y7?YwxQSawFySu-jZZr^{TDpL|8Vh|O%fj;F@K>%~wrWH>gdQ4MLlC43$F{CX_ZhT|?$~XMFZ02$_bYuclwLf}hFh@1H0^}v)n9xRWbp#3ywujgI&Y(*4q6)mv5gbLcDwSK6W!H-#R~B*LEpQ11y<pL%&T`8_H%>w-LPogDPmZ#WL0<oKMieC1|Kuo?2Pz1VLrP2oiLvR^0y4%xz}5Zoys;-<0kTv;$=zh-Q<#j6(aJZGDr6;7C6bRqAXovuW!r&NFIUj2ldNJ!yg1lQ=Kr|U7sMUSXkSLuF1o4y3@gmH385Sw*h4d{6c4AlO~uw82^MsF+FopZ17lz56fvdmP@9n^R}`nP5ms0r1cv%u=2{?$)6>7+I)>Y&5c`cEiEqDOQJ|CG7b}DYBD0LrWuv-Ba@0yX(W^xc0$7Pg0t7(AbjcR(@AdKzWors+Z$4T7mbk6eprPJmBw!&cvBYk-M`&0V{5eXXLBlr_(zT+>R=}xH6dTl4q@NV7Fm!}z3WR3h8!jY%ht`^?(~*WMw$eBD1>gs-L9s_0ns|`jqlT;!=#_li0W%W|trO?94uTub?3;Olo*vL!7r)0Sx3@VqMnssa)Jp5D=#r6!vriEocB)k3@GF6JrDrz9ucJ3*02(OeCf$P?IKsO(+?dvvSh0_U_aSA;GUt@uaW<$t)j1{}1Rr^6U87KL(UWv2;Ezh<lUh;>{2dUl5|27ly?MB?@Xe#0a_a%G^SOb4Xyu4P6Aqlaysujoo<O=Hv!jUJua8^gVjPJjFWrs2QZStcpgYw%#G<!k^fOIw4W62n0rWdo`{V&teu5e0=7ExC4{SVuH@cOFCcG<E*B1c_X|TQ5$z^^;5|zj4sv7+ZbAciy>)%3<a5F>x;Szd|c~Iu#A9-@!e9Dd+bpv3`N6yM1o2wSn4=%SYbu0tZ(@ocTA;SJq(r=F%R^jYFo{JC1^Rd*jevzguPENLFI-f#u5F_E#s5u;lEz6m=3WzplyDBkjMsV0(XH&*>-(_ub33tYG5h?3VQ$U%*O$QZVMc7<J9?c>UY_=e#Pl6+QpABMnH><a>0F*AO)~L5U9an{`0}+0D@_>Z}AwQ@&r|R^Z=Im{3Li@n(QgdmF-A2sftsV3Rj!_?&W0pt2CWYfLD-|-<PoMVLTL^j1L}!;H@0wyY#c#%u!aP$!Tml~*JRboO3tSczr)ep4p{uS<h&cqw^IL2ybX2mf-M&?xvcyIdRZup0jqn`NGbjK{k#M@<hQnU^tKcBVo$0-~;SQ*nXbh@~Ms)g7b*9=4qwbDwN>9FYZRLJoqr(DrGvj&8zrCf5C~L9QH+DdWtW~F5#WX!iCPk%^i2n@x06{$TCjS`<JeQIlEnzI+T~4A5%2|;{3*G<U5_~v7Y|YQjyx%UEKGM^QM(y>5*)#Nmq5M|LKnW8Dd@%eq1!8>*M4zY*2f-Q%H8=3mx{sBKy-M{Lq;SW->d=*=9u^2LIE?0<6oAL#J&|u(MrfFa_is5<W{mp=Fy2JWWk7_2RgepxDNt4u>*fyRNkQL^R8A_XagIxq$fkz)HE?i^e&mP|Uf+p=RD5Yxte_Dc>>4kc^EUDM@{a$oFCWMi3gkL~uCbBAjbAV$$Tz`-2c{flV5kgNW7Gs!f_|@<L#U||l>Cml1ro9Nm@OKK8X*Dxz4=B$z;u)@QzuGIZWm@O!%FL{mbtPC5fZJ1$A-qkHzaPwrjmGyUl#V@6~*3@I}qz`s9TJu2>-?Eug3vlBSlJ&i+ap0K>bU=G0)dYgk`b(3~aKPvbN}V=uz2r!Tw;wx|%U@)m9!-iGgI@DozI*8Pk?ax#rOZ)9_p9PGBD_Na~hHd=63sjmmaSE!i!tKz4#4H-u2_g%Qe9QNpMKClXR?RmA&52z75Bsj3?+kIO|5dFlrt?*sPjFgne3U*bQ%97~Iy0_SjcjWOp}Sn6uvebm_w%agIrLHxKccPot=S>Q&7EEAE)I`CAHMYI&}!*n`?43cB?m8Pg(4ws$TChCyH81(6wFqeNlG2YyFH9~q9>`aB*jPEzO67(@!ryy}de%9bM(w)4CdzJ$>qc<d(5p8Fpfs(mfI(Oyo9{g>gH?fK(dR!X?%HXn(iX0d`x$UguRW;=BWAAfOq7F_Kx3rTzAGiJQs?0R{4<Wde?5{W0(<+XhEhE#xY$bcA_)qZN*aCnDj1dePztL#^eIR#1j<o1OrBIv)8gwCSLckh8QI})E+;ScyHBak0tIYNuUIYjk#%3}LAmbq4)zYbFdk2-rI<TuP$@B8fkX6t0`6`syTz@vL6E{<}6-N;4mjoQ4!%*l;m$~0}Kug(!i?A!E2@DQ8LvE>DQ|&?=AVEn!Qi!U#-~?N4+1LbT1GjTPqw#);-DhfIB2hy~;tn(M@KhwJ4n<r9>>otb(VK6xH4LXRN{7&m$;}J6h@qpj=m5V){5*8Y)7T)BlPI)*!rk|j9grr~yh&IB9c)K>@qwuEBSv0m?LoDX3A7P5;{^-*yt4g6Ap}6-0p=uh3bF(eqZP3VQ-2eb(P3qnLFl}_3TXyG;wz#n0P0w~c;iLtxRn2F);ifj+MLDKV(?sLkbBUeP6p}MLflDmPDl5X{YS$_v|(BMrW;41_kmegHVCiTi3tAB8t0+Ib<j`9&dQ+P&knC-Vs+Vd0V;B0`mCl6s;$Pg!&#jLlxNF@WM7Vng2xvvI9=P9sn@j;92g|k{t(*u+k?l#W^uGuXE5khj*}ah%ylGIf^TH8O*>;Tuf8DP_>X(`{g}%6i_mD^8;}_6^S*L`*fN@?;QWp%)4aGPvwsg1Sr#IRVLu3@P3x*2fy>}p1MkOU;iveRoWiOpTpwTE^LSQT>?ot~J)5vEWO!=9iJb>taq&6w)<qeMsN9`tOrQ^i6VFX!SXW?s5kJ<TPHQeU)HvDoJZ1Ivp_C&+pGNnu-72OXV5c)u`8;FWWq@l&LUr#5b13wnXOC}{F>x@d9)jpYDpBA@zqBWoYLYoXQjYEFwav1$RBJ5@OCd?#O9gU*Q?H5y$f<_?8yk{64ob;f)gN&eg&bDm4qS&jY`fmjZfcbKr(+_4CZ<<TCdqx*w0GyS*Ae#!2*T<!&%n$2s3U~#YZj@HZ?wuJRezCkJ&o}JDpX7mJK&N!2j~-r%d)#0w*CJ@2-23&h0ch<1=>tQbaBbc+q=@K%*e0?pp#c_DWy!w$)+{hOCZJ=qsMq5_yG6-=>RH|rtBh>k7q&w;r@@RQrUhbb0Bo{rrUJx)_=aq23EYV)`bQTSK0_ADxI*^6A==#T4)v=s&7^D2o@Kj+Ilx>xmvlyhY)RT^u{Vcz<7d9VJ}b0;a+O3eZtv-2kKjF6BL}vJFUBvw=o(oC^BlfYp-o?yWHk>PI~K<SK6yUl*!p#l~!)|ZX1pU$W!2BOmzzilQj?^o&Je{PJqWM$?!Tl*9Algb{tPE{NJor^S<OVde?PMyRPdr^xlTmWs_7UjMZv|F|GJhPx64ne#dL2wC(IEX`HQLF0JK37Lrl<yiH%D<zlTifW>m}M@l-W4i<A#c%@GihX`5;8nIHmE93wNSCJ;FGBPwYDxl~Az4uC5{P+-&=GWTtfH)Z{o3cx;%FQLUT$`zgbD+AN9KB5WcAQ#jduupSw|P=Isccei9_#ii3M($7y^LrBEZw5VH8y`6&jIKTDm_5X4@nudJ|mGhqEN?U;FEyFK$H1s%aYHN$H~N*<n-_oy_R04O?%4f)lY7s8?C5|nkRdrUHeq3B@<_<JXzl|EToevwOWthv~j`6%qI?QHaH~uc&4p&*4g?%o{mTJRT5}Hh*F+E-QBsnQ8G$^C2nE)S|yMxXYF~)Scf4fBX9KS4v^8Os{|QM-E6d;MWldGyYYgi(#L->W2hACf+*BK<o{F_7K=3xds|YM2D2D3Cd+o%b@N04gd`#&B#ecC+NQa5!Zi)D=lym4tS#&8wq6yqoz2{~b<fK4^4F41`=gW24*%NcM<=Cro8K4e=}oKOjZe02>-4f@mNz$@x|_Imx!rcL&AFOg*_zzG2V#Ppv`)WtJ*4wf_$^Rc>Ycd3HM*c<bwaE!FICqEM?7<Yby)ORdETF37pUTRiV$KXk%UCkQcV6+_|t5JJQ~!q{$lu*SQr2Q|A%u$!|CQ#I@M%o)NcdJvRW7`&qMCM$1nz=cEObC8m)j?#GqkFkzK%CN_*CMsl46P&gtIlx8<$1a&x;Jo$%6Ip-+~V&xyf6&RZvx*S$&`V6}oGohdT#$pD1pf5(9tX1b7Nb25^{T@Lg1*JfaikqKnXAs#=>_~JnJc;zuCW$Ijy{lg5FST=&;#82%DMh^VQU>U1Wfqe$fI3t0LWRGD3i?0jztCEiYlP&@ro{|Y?rwtJmU$6(v;VJpvV@>vfS)qvFcVw2sWT(_yV&?MvDJg7Wb<7#7(-ssHln#^82DRCUnMiU1u|DL-OaOSnh#CJ-h{X3d2sokz8Bl_al>MKU#;oM}HVXh00h2HQ6dEWJilhN)Fp@-Z8s~dVvTB}GvAwm%x)hb|V?F_gQzXO~{N%f$8+HM=7gjN3+&4VXUE$0Wp6<hFv^aSM)0l$jRWdDYKnAgZ4V8%gT8fWhHjuep8HYUv_)@h3c=tTX2U|_G%7n(&;)*qVysn6!?&L<FSU(^_N`jOB6ON5yr7`|!-XEn$U&x|R>Vol;5>bBur2?J|M@kJT4lT!LRI;<&$~L3~*HkumB)o{iVlh0|S5fa%@C;5?vMc;w8#s6AZBl6tz7T#G<2KZb{j|lSq9)gi>b+7To@q26?o_ZS*LOSY1YqO-$J|I<#NDUY;9q1wT}OAd6WTX;)VlOgDSjoM{NBP294i@jF#OV;cuOw0A02QwMPZ!{ZU7?+qMNMw&-hXE{JWn}Sq!gSXLop^@tom+sG`S%=m$^4v=Bu7cL+;ENbMFf-&DDz@al6k)LMgQTnH)fp0f*j5BsL~kf~wfBAYTX6{pH4oaEGQt-dt1G(#xb%1sT(R2aq+Swel07d&Ir6T>EUYYNibEJ&M{MOl#h{S&VHCE8*^KD9aQZeBH!5w{BAn_`SOb$TN(z-Z{M^5y0{Lojve3WtI67<bBleAstbV!4(DTx(s5*}_F>@Ty4Oqq^aXb|XI7rC+VR?aHWu;e2ZOC-B1#h4MM|aVz{yB-nYGT1?1UKTI<npO!@@9a*eAy%e`h6#c*WjD!Xg_<WzCJ)==hO9JxB2LOKEM`~v;;ay51^(Dy0r4#%C>5yv@Gk-DgA}pF?S7P7|PvDfLWy#~%N6zyQty%d;L{Pqi<ZQ}c&h4k!xdA`@(PENO)-I6;U<i({tt-q1LoGlQO)Gr>bTp7m&o^bUSSQl;!^!H(7~8Z`&+-j2Foe?S^|oyPL!vB4uvG&&vFcx@tKLd3gzd@u?4aJ1S)Q=x6hcrf=4$!&uKXU?q}Ir|7w&phS*X4Sp1ooKH79ckEdM)aJuQFX9xkvk%0p(YDasmM4*z^XT<oZ6jn&x;u4gO@R8|$21*k>h#lu%|YttNRRJFxFDP|!{J~2mC&jJxzJ0ip(6W#OMl2$vNTAnMNkgm@%B;~!QaTi(i<~TB}sum&k`YP<=RH8CB&EJc@<<dmN;^~|tI}&i{mt_o#B2`&Armz&nJQ*$%^sTawB4<!(uvPoSs9}FDc*en3fJ9{zHmlFydfCG8_5s1G2%y776N}TG77H~7s<*l!&N`Vm0;}e!7c${Z>KNNZo;_PE!c6?rGo70%8cp=OFVLVJt>0q}qu4p2r86)p<`#=k4P#EB5Wurhrl(do^8a!&E0;a4eEnGGvR@EIT|?yWWz$r!55wK70<q8#1k)RdT^Jw&Hz+{IcPVj1;HP_#{*+H410N@TAacY)7mb1kVlp_4$}-Vwj)2=`8B&a+1UB<dl>SsS;;R;62n%(zYGV}Dqnis{?6YOJpGoxSvFDdKbKBjMQ5*Qe<mYP|n`LE?+F5aOK%hI6{@uD1^9;Muk0bD$)7m9O48OEDtkUPK^ASUD0w7j*D<P!MIyP2#Ssnhp{mJeAQJ^}bt&-46MR0*VJ`x2~5S;eE_TW_kYho+R6)By134Jx)JzQ<JsaZdocRmjgHq*%3tW;6Y0N>$bEq?imdp7}Cg#)VSTD;u}(}93g@thtp_%-8z`;oCHg>oIUu`qrKlhtiju)9`br+PBbltPO}bmVUJc)ZeC%1M&+grLF|mj7J<A033=yVR+D*^M)5QT<HOM$?B6U4dE%)|_I_0((WrCMW+4ib(1VH^JpJd2;!N;OdL*gLvXXBm*9;Zsgk#2~q~9)E(1D3|5NFP@Vjh(GO~48Ujn;oARoC-qhYKWa9V~$bC?)(!}iTg@13aW5LfdF~Z19lc7VGEE`}_NQ0EnaOFah`En(69JnEg{$QS**W-*13ZM1<hG$ebZYOVCc8XWa2u=JL$+V)Xck=(_K?bvJ+TfC7WTU4R)B?4TeB-R8_*EYR$K80YRX+lbWliKUD+kxYGSN@lm1(D>2>>wspiU(9K64AoD0l|B>NIDG{Pv~Zuj7_3hE5iW+B7>mfdf)h`usm1W#Kzq_sz&uZ>kwzWk`t~EBc+KZ8u;4WZ-wwXkYVjdsQ2XxLDQg>haiI#h_cW&AqHQckxVU`EVgk7Ur*8PzZ{hYiz*MV7D|LX!D^vZjL87j#{YR=JjtHeWeOc)N|(Wi#q7Y@#U*6@9V`^uw*+|#QaY2Pq60@$Hv<mb9`sNZ<z4%-m&iHodZf`R~d1x_CI|ld+DF*xG-VCRe2W8r!dn}<C1ufuV>F5$PFq84UY{_@I$Rg3yu1AGV`5XRw?alPvav$;zzCb|7<w_do~#};~SHf5#U>)o^twp;LOt(ubHyvWrO>18$QU-KraJj;U>L<xt=7Qm4F7}rc^q{Fd4e8X0~0E)(eEyz&*X|qa;&)(OerC_@Zt%?!;RQ$g6SZOz{N^?C}KiNth$rH)eV5H7p;qhdoT7cg2Q{*{|GUwm+LSzzu1CV6yT|N_{tcY&R+8fNJ^_zLX1&3ng0B)F_t{v*~SVtSr#SI*K5Lb9YTX03`{OJYD?cC+pPT>J1ZjYWnE9O|RCZcKq>LIKrryVcHqB>3)`a4~7+ef(EEEQFImV5OC`2TXeu^5CpXq!9vh@rVdk{s_b&TiLC@nBjLK=J_TZb2V(GSp)x=p)=5M*={^MTJ0p{nL@m{J*k@^>_iM5{%Sx#e%J5OENp2UH1c6rhD+B$|eScG)k~{7gALwhs(gy6qp%5nQ2WpX8uq5dlENKhZwAjTuB9&;)ZTvd!VUF}nAob(e$jS-r?5cWVNun2qtA{3%wDmuu`qJSe#E6KY@x;41?`ux%@$4V-d?^4RjSiR5zS2@21Df6DHV;eYPJZKQE}SE(eemaIQz1YT$X=se^Uwi@#XlD=cscI{ngqWN=OY!kvvb(w+?*wg^)Fk-C>|68H{o3;^3h3-CLc)1(Z)V5(t!*VvT<Asn9!%Pw#hJGN#%GPudbm!rq;3~l3y{}vllc7xL8L7lLoYKPc<8Nbi;5R(<hmI(^H17b9_eWWlRX-Dze+MBuHHM{Xy3u;w4aW91o@sh!8*#X%5p|6N=v>`lKa`!d+6!jO|F0^`9)MPO!DS83IIv7$I{}&94;p5(7@==mUw%Pa$bA>A{?GFe#LiY`p&k*m8H#B(a4SGNi}*STS&0@O+mQg6g#vo}RM6dp);GQ3FU~5a(1mWSv86Fm0g_I*y096+B%VnH2h5qi-=S3PZYhh)(?gj3Czl{pdi545O=nEV*i*K)Wly3ShC7Y87K^2f2znMFzAGV;@_<eZcnbT4X{Drkz<~LOU>CgxD1Ri&&%=pwf~2Q<Sb`FNlSmozUJFHxY8aVG-4^Pc3^KmPq1BMaZz9(w1+UKB&HT{_$t+r?*86LTn<pduR#oj*UPG3_4n1fhwd2Ok!e)j9xb(0-y|GxSsuSD@s%bs7EKKr~X(zn^Gl4CE*C^cj+pXH^`kzTrG^pLY3WyO+)UmtLUOYP&@IM`CwVo7<O`qHx2MJU1uckpCH^iqr|tcY%owlOJHZKQz12`6hEg=-~EA35Mk_JBXn7~j!Zf)MT@tMFF(iLg*39FHm};0^?c&6B%q^|>6McNU<OC8g#Lv`Z<a9AvccWX2X9V$W0UsHQW*Z_W%RR@Qyy#`2BscI|0BvM<-vEfZ+EJw=7=<{Hs3oRfH3UpQ`@OtIZzD$x}d$=aPPed<=S8<?>EfGRDMM<V<F5{P>^l2ec=-=diZL4KwL?WIdO-uYwVtZ?Iq9Vs6R|z9I5LHontkBlv&q5YT~bRe83LI2zgI7u4_ferEo#;#&JT&S<C*hRp8eX?)7_=%2Zm~e&J<x$JH74)9hGRQe@y=mWtFf1iy}NYkD^Bt7!5!k#V0=(9cZ?VLB1lD590WYN?v!B_Z^Xuc^(cVddNdl%poha`clbY;crR62CshKq!bOYG5Ztl8PXw72A+$ue^KeKYc&=M=9)n>L3>C8&_H|ij97>f{c<MY}087!f=y?t{C{yu|=cr1@Zqw^J?zl(JlfG5yNKYIWZC5YIp@xQd+MT1gd?nWaU;B0r{7z?W|RF8ciiAm(jE+N(SvnH3P<`Tm&#$WLgrS!lD3GjKRcGh=nQzru-7)8?GITKRD6nMNKqx4@T%|3Md9Tt8FILZPI8fu$FO~E1u0551ONQwO|-7M434G2b}2J?Uu@_ULWLVXjJ;JbZ(3F1d5Tz-Y!nx;q4A;V(i&AHpm5iVQS?kD-aSrZQ@f{>x?n_Z^%`g8I~Y0Q%=35S>q{yJE-YKz}X66z3;lMAsVIF{|eJrAPA*2wd+EAFdV|!z6AjqP_otYtgwdla^JiTPBOq0T3iR8ck_cu05ni3m9?yF^9i-N@E5P8=(~`105A<(E^U-8%@Vw&NTbu6Q!#WlQV0%o-bsH8L74Wi<oxPJ5c^_NF!M{L=jUWzF;~Wv%Q*1F7rEQ1c!ksK1P=CYk|YCw^a2}^rLiXifswe~9pZ$cW=;!;1x%e=!zBj$Yp~G8{u<=?yg+|~iSlk<rL7d{6^*(6Cbi=^a_=?ZwgZ`?WYp<=IL2{T`+9qmg?B)RoGVihx(vc=%d54@qFxlwi${#f^*H@^J{CTRPYY>w4}&appeP!e)|K5c^RvZAP+7#K#gdq12YVOah=tQOnpnuNcy8fH4c|+73lKyB!NQl{OZ9xdz=HGgx7<*Ke=ntcWH1b<TM>0z@myUrk0b@fQt)9lx3wY!1{gJ8*3=ZI3P5l!^*5=}WuEwB{4qQ?sBlH<>3TKx+&uR)|Ft2K0JT^_F2T;&e0Rw71X~~&p&np-_*zC?Oq{(8s23r~X$P=;IQ{q4nyGou;{4S#m;RtWRjTk>gVDZHrwic2-+Xw7$c^_Cth%TPJcSKCwzAC5dGN~UvaQBSp<zx*40E06h;5$r{ic!eSlR)te2rt4a^VVM8?qCcS-c9dV$*eBVep8H&g=QZkw#O|A$u+gO>2NKz2;IxA{ilw>tUE@+HB!P(EQz4(#}qaLNS>y$auA*r03P(_P&`eEVj?wSxE`%pq(r~rO*V4ukP}vA<((TV#b{2m#h%t&C$Q#JMBjjgCTC`!KsIe=sqRUlLm_MWUJAqXFoh%$7qIRTnZ-ocP*u`zHYYJCe=bENW<Vd8_EZ<eN^$^ZNMXWy%7XaX+boI-e4y(c;@vOhr^BBKPaWP#x5wT8AoiWZ={+}pf68#C-LV@AWRYdR+fPe!Cthc1F*D$qim(xZi04%UKxurFrnYwY%3A!Q*wuHU~z?~5rWgmv2Tv|CldU#jSSq`y_xjGQ&*K2q1-bp?j;84Sv~Vaw3iY(PJjuGCd*l+h*OWZAv8jb(P>m2pptmaWNDVH#XxFtFIv?zljeV}fK?2XW1`BbV}{g5+sr7$cGlb2iV3T-#(~080{SnW46uCMW(jxeJVIG#Eb(FO2({BYQxS16a7w)KW0`6}bRb0bDUMCv8ze_mftJU9G$&KYVIHz?3Z)kOkkjIQO(#%%+y0aL=yyGak^N{|EbSiJQMW@At-v|zkXCQLvYOPzD?D)+S$R62eZidfT{;dNPfApk5^tn>;oHMd0RNpAHjzlN$G<&@HF@9Yr{jKv)RVFHP5J-788vs7&ZiFWf?r1((Ui(k3V@lh0^;@<|0f~!KB8gm`t!q<7`M9Md~pk>IL6c?pJdI`tEd=3W0kza%mo+v*06E4mFLnvpj7_~1z2q6PUT4|Mo{uhxN*bWj{qkIzBLwHmr}5^P6x-RR!qL&7S-%&omI`zr2KeSJkUW3(~=+8fft!g?3c4>%v}Gan2TZQgE*?NHv`?60^JT<o)RN_b~sf^z80=`VKSw%r&8!F(wbB%TF&!(8CE458x-I+cs~Lf%bZUzx3hluL=V7>V)Ntc9gi&3306a@SPlGlLDcW98f-#K&z0Dy|JE%Fk}qoKhm)Yh$=GO5ZPdI_0wfWpqMcqfvwzu)Gm(FGD0!ZLzZkADFDO2_)fjef_<^NOYo~0>eQ9b=R_%m`7ugyacPVX*<wv|G1tIi@_ee8A@tdP5I3kyl@D5EC>zraj9i`i;LpX<G!u1%9g0({Hl-g`zp)TSjPNoVDX+sm+C#B<_INI#`KiV}o+#3D#fAf4(8th|=ySVK;BDJVXX8#6anD|uqOAIDS%BCv1A&n5yC9yamB4C7^Ue%%+?jmUk=Z!qlb$=j2)?z(FTZR~RasiC9iK$R}$(vkVF_CqxMJ9VjT2uBTn;281I?9_;s6sbykMaWh7FAaSjN*JmAS+43fa=6;Lgm`j3%;Mlxp7a!Z6TNhgExnn`8d_xiDYGH*-`HV2!bt3UrxUe`vw;_iBnCe;HDL=kkf-P(N9g;)`ZF|j(vfMqL#?tY5>$f(e-}iM1>!+Ha2-F#)$=XpdJ1~HQOM}_}Nt9pcL?c>YgxmD87U|I3T3Hhg1@B1zH1S(xZgXO$Jo4iOA^2$su~LBbUYhg?9st_oAGb6vG5C*&&1#R}8IRIF5=-xc+xO<^zo}7l+ceYpwGo31!k#+K#iDHSIua>4@HIn7JndvxQrOtE6nSjEOq5=@d;($%<vLRr7y|^w}SU?tUFN0Gd+>zE(=>XNi*KEQoCU4g*B+Lw#x?pq33{O~!MR8Ay;{M}X$w%lhc3djYj5JdLIPZ|;^|!9R#57LUdHgU2jQV#?W3px4}FW}lkh<FKiq-uV#M(3(YX;8v34gBhgPPT-5ol7$4!eq8IJt6h&^PBAvy<(%Xq%vBDCKtS0G@p}}N^eMon>53vPY@~*2Im13^9`j^)@+Y>-#>cP?tvYXgD~1)EeWE+HLfU=gSg*n<-J_t~p)Ud~dOU?C8)4DP^9W2wFR{3$JlX2UyEWsI;qoP+Qs&N$$OG#*9_{%@H)^>8q3LSLBp%QbIdwX6z6>B1%d9=au_WHWw|<hcr_Iio07;<&Phz;vIn*(#{5e5lhR*Pd3Lw^zj=rMGgrC0r8r7*k=HIjkD#u)7$mXA*5$3+$C9*Lft?CaCv&`th<yaXb_mHtQFdcsKm1}t#BVnwh=!J!)QhO`+OA9mTN$v<6=FiNSl5R68DDIdYmLO!ZGV{$q$|tBGYOc)%J~aAj4!;iB*hUsuR&i^b-`bJlr<U=SerN4D*TBV<!?!>{I^kqQ_@1SAeg#sdN}?CRh2->}x&$QW4Vg83ow)XJenL$Z+nLzj4?vA(<N>EJGz>&}fMA6a&gk~kWRAguT3up(HslX9kR>w9s3V-*ZP;y!w|v-FkRTba3!RX_to5qXV=+w%f;NLVnkrk7dSN2aSO5iF*=8#(Dp2y7dtG|WBsx(%LCIba&x_g#l{VQXWY#B80A_jBJ=M!6qHdf<o_9ttHf%nL3yR<(O@Pr1aN?OmEZ$Va1*lH+Hg-JX5Pwyu$13i{AgJ|y2Iqd3fZ#iNRA=lF@i~&AdbaxCCE4o{CRBPhEDo_qF&PXPN8#$$S$2&v-;7$o4$@T}hA%dm{5Fe$hWtSsJy)&_A;iZwTd$*;81QlKELKTiZgjVjkyXHKV3~G^OL6H7i%5}Qg&#w{`~!6CWT+92$gN+et!1_sVI)Jl*0P2lC&%iGvvo_x2_VrVJztgFP$LH$OgKbCgmcMfCW6ol@KgUG-8u4Q`4i^JQ?5236<1?rQkbJHtzG@<Y5v1NuNp>jsJiJgCh@++Ay;KvK_)r5{ZgrqDw%x-Vt1CXvL)b@Bk34L!7aXdJR6gz_Y~3w*)IjBX96j(NUMA!d3gX7A)z0}Gv-p?z!fw$7V6Gve!brkm9aV9R*%Ze`Yh(bn?XV`FG$34Gl(>!i17A_9*uyX-$$K2**rHmwn<5mDcbnStK(_bC5s!*N7iw39967c5`hWKDQ6R0m9|wk@UQ~)KZvRv)of8FW;=?O&rfJhUT|BLE`P<TI;$)AVdh5t`C<D5L;a{5Ni~dmP?(@LXomRS2s`qF{&G~wP!Ot(o@+5JEo#7iTjKqnL>0z*Mpti#>oF0aRd0x)irt2&4<l8$uyU?lQPLu>98h@(m2jZg8m0yII%HdRqdsfyeM%G#XA(Rl!dTs15Bj6(znymk^B_=u0}^un>E+fac#X*@;S8GFw-RvRK<jpJLCw-yz*$5-QXM0!csE<PcKwK0B&9C)$Uy~X@2;Lj6q>%sf0xhzsn_1Mvs8(mE0)xUd)pFlSla`8(ah81=(HJF=_vZWsCtcSRT8q1zGjKh>)pR%>|vZp$mR{SQ~Mr_)Mc^Gj+joOwO5gfl8T@|Ka#Lbt3yx#fVh$gZbTYL0{f7aUKyl3)z>`=?Y=bqX`+W2qlX6f>l|c8*h!v+^62V0B%Vb)-SA;_3E4^1$hu^d4T!8V5uF3<N`fE|x&BR<y`)b=k@>G4xFjn)bJbPZ!}q5;sb>{_`OzjRZVJT}fn|$q8Od(}gY@X@>45q(qW|C)mcR5DkMUbG<_M{(KcD2dxm(iUql<mWep5xi`jY^g4q{-!{@E?);SrCt=fmvlN|2JYy5A9qu}#KJRqlr&v0T~l76!fAA~HtNr6eu)zo0&RwqK<nR(8Q%OL6NBu7MLl_DP+x-H0K)A?Lggl4Q*NX9rsUIDkm}S;&G=NYbtB5fdwI22n_m4=oKkgqGHXg&vkA6R2?Hni2kOat6(?5-UdYhO@AnUD*SgGp4J{w*qT>9*78HR)q<A3@^n#s&m*{G-Z20<kqNn4)k7Nk|Jf4z(W<K=aUrZJ%M3p#BX`#wy2DUnK=6|9KiEJYo5Coux<L7v^%D>3a?L(h`8C7grzar(vFj)YMaY&5<2rf2YPnGAop#{gR<-!(p+hzjb5Uum_Oa3)f-N5)Yv!$(a@kP+P(%|3eZt9bysZ?N(?3eK+S23-9^e%GQuom;9rDmFNp>1tK=WRN|aK%h@#(kCfVc=kXMyNYuUO4Vz%ZK2Ujn}7r<8HpEJ?}PK^VYG)10q0AF+O_K>l}4J!X7=>IGaNBN6$SfjGi#cUg!`yGPInvw(~)u~Ns$u6P)Uih?-w<yMo$2K{j<?<WIN**W!o45z%uD{~ypB${uQL;)c6FlIWU-41pFRfvDznctk7eOV=RVV}PiaH`^;xQ$f4AVp@RZwxH9|81e$Eu?aAGu)?7#lq!!ny-g(9Kg<(lRDFv>b&F@Z;GKOeqDONb`Pfv)grKu9cEycn2LuoS_wSy^U}SZ;O@dg+;U~DT=J}TFUN^8`Sd4v=C%8{7b){T_OIlnhdK&^fSFrSqZzQT<Aw|4CU-Bd+03;mi|=+=qKFE!H`1s<js@C3_9tD+G6ws&?tV%Be|P9k`p}Hil{5dg%hCyGis2@pC&~*dLwsM$pgnSgL&4F0QG6Ykz%+Kya?b~ZbEN$QjFC|sj|OR&1=ry5q!0=TV!!Q^ooQ3bus;Ga&9TShCS^dWit#1ECX?=mr=v2)H>$o8W@6;<ItSWz%k!Lz<Ulf{#$)hlMykPBE*8~vkMdaZc9I1bZ|t49fVTuX(=lm;W@1O?y=!LU=jQvO=VrqguSLvHr=nORrwf!O-aQZI(R}Sc!MnN21TP`^2U`)vqasZ89_m(Q7FB&@Um+0>IPOVoQ9**U_I}S?V~xRI|_wx-1;g}<(hfA|Ig=8{w_zDYE#oGeL$OCEj-_0pJ>&j0CEk8QZ7DjtS@QZ%PlFALBAgF^MOEdavzaj)JR^GmCs6>OGLT_TH8(%s0_1=QLtFHv3-NXifx8jVbs~=xe5=Os^%t<sQgQ9;1uMB`gdyxp+a}klW52kLGFS2E2{~8Bf4-9{9HP|pri_eS!mz{Y<%YOO3YB5=ycv`TDD)o+dSaRp1i(mF-oQVMX2`}4SBza;98qc=WKHYn~xi(nH~)1a#cDp#b=|9HSA4MRmC=tH>=D<gh07COe{I@VV43XN{!vz@Acg7BN^o}Yp*0H|9$dFcewDB15W)~pX&^1_%1@E&$@F@rI$2Uf<qAXdu4tCx{vq{j?3!R)qg`p$|PMxIX$q6bTm*Bi0PGdHdwzR7eOYM-)!NyS6Xe`lnS@+aXm4cW^Dqq*N94t-3*53y=-TK<e)>BK&Dz9HL8=FLb-!I5OfBaC3aJL6(M_rZs9?f0?&BF!EGZXV&sMgHg!sGN7d{|ZQ8g@b&ECJ1<p04*P$!&6UE>Gk=L0&exhj(_c$ha%k<3bfLcb-*wiejEuVo>53LhWcB#P?EII<yclN?Wm{;iWL4yI0HHJm-A~!fSLj0$BVA-XliFX*RpYisoCXMpava|8WPtv~inXw}fp9q8IjuqOdG?0Qvb2#(Y_oZXyuOeZYKAaI?H@l<wY1~ie#r{1i7U4%jj7y?R>DK0d`E{~&%8}hnn#N$@%w}IQcnGU-?~^Ep!*tEyV`RaST#+)<`P_iTbFvDO+tRX8c_*g+LQ~d3^`km?opa79C$dO*4@R@@y#j%e$q(?px=l}C&fWwAc?2{^4OlwRkMWwJ?RLpY%F=k2vCk>$VF2Zj%OP_^5(uo911L_qrrWU_J4@LPf{r5xWRJDUHq5^!((7M5oX6tuw!aK9l5$aDR*Vtv#LRy3^+MyL*BHspVQ@|HYH5j+ZT7E2D_9;S^dXdh>Yxz)cB<PmMU(YW{Z4k*h)$Er_t&*G%r1d*_++Gj5|#nr{AZE6jO2q6qC`La6GUHxcv4uFlgJcwXKXN%3jgOaI{0B&?5kNQvqb~??rZCmI@|@T9wfT|*^Q!d$bh3ECBI8Ny6ct@Zp-NniBPE+mjAFT(|M5vDRp9^K|PFyoeI!XRZsY3#)$Dc-T;WH@>f5p?Sc<6H2)oSDV&Rw6DwG<b2j*rlTQ48BfTG0#&GK#g+N2h?kJif{HNUG*P9%vY=+46tM$Ydlu2&DiL5*PRunKp4zM+izx(E+4{8`zE;Ughv4O6ee?K_T-h`h0OliXgWkh?l(Q%1RHaaH)+7r}FiClA^UJU@dNaqivw|qWS7)HQzTNj8LcdVYuuL7o4w4mM;SzsMd`u4aoEkhrKL(SsTYKoCYe^B3uKuG35_iYICf!zdPT+|CL*N6)|u2qBYs^R5?yiCH=$ROmc<<%o+$`4N`H`%@}jB<*o%+Z<EaSC4N@WawFq)ND)ff!WHC_W$0)u79uPUxy`n)G(YQf3kv@Rb`;G|{CK;Ec~noKJKSh3X^=#=BJH@sXf>3YYOFjb?%nkklSsc!_(L79=QInS6(%;%`o|o%q*=i-uFx4>B#Xq#U~F(vXf3f=zlkb`H`Ky{x6J7gLtvpk6{Xb$Lt_69GblrDredski|9*SfFLQmAh=k%hW=2`;30af7F4nXEC;aBSkt5@O3=V#`^q8EB@;-#4DyXQhmGkdRylC0}Ni9DhvSy-6S3v=Nnig`5`3sUBJN#)GmerHW$42v-c0<7gBBSCf$}VUt+(YY<(Df{D?h82aUlPE26Oo)imBlUQ7YA*nES?*Jm^4kWJOQFKW+v_+>aLo6iAvqM+yrvCl!=$Y{^))ZF~X-+vf=zaEzc}q~~V+l=6S*{Bf41dyiov}6{rzTdi;rKJ=PwotKl8<j6P)kybsIT%wnnznObo$~A`9TJRYTDBlg*u$8&NnR$(HWEkVOG%&2N8z3w|WNaWXCv-h0GIYb;_JYg$EBZfS>f0RKsj2+d^kBbq9I9LoGAFA!(Ob_H>kFQ91j4?%3tz&4ow2m^0&hUL-BuC!!<1JK6IW>o!@a+XK~}R1TP0nSyNu?2@Y=yP+L2OJ;BOG&zqFS68Q^kxt59)yQ~ylKIT~Vp97K6ajn)FRs|Z8neq7+y18mdg}4l6p0hP24jA3(>ACDx-zrMZuJwov0YTrM1y~-8Yx?P+rWZ#9w};Zf7L7#)PRu6{6KL4p3{9dj?JbSpw;wT3yZ9W=a@p#p-lpb^G%`ij7X)~u7?nHyMIMN_<|71RLP%Itsq}Lsw7VLg<Jh6d-6-FxY*{;vHt+5f)!(OLW(o$Is27fbbZM(xf&}d%a34E^%vJPak0#fyQ@2`HYzFvNY{w&R6x}TBcit2s6{EUhhtzZ{Cx+kgL5ETk4f9q{4|OG$QvMUQ9y&hlO({$_J{2N%f=5r7cp}^PXb7*oducaN(om}hL`UF&ceUbMn*81plO0aH)2f#b2fK|z3Vzvr>{fzP*g*c(!!^egS)a0p3OwKdW37ISD%m#e}fE?a^GiM+dpHkO6ub^tOOdNUEbeR3uyq1uto+iJ(=Zm%$h2>uji=hEYjf>W_Oi252^OFz{cS$jewv^{3>b8HX2&cn*am7iher30BU-(Spoc?8eYxDg;Y^%q=o=W(j;Lcb)Hil14>JUAus-|8F1Ke!R4{7plzJV6L6$rgzX4FB>YdNUjq<z2y~q0M|xvs7}Vc=O=AvaC1Np||KnlzOJLf_7Wc?6Z5qZ9$aigI&UMLOv;~PF+X%fs-Rr?su_2#?!e>kaP9Wljs?<PuSGl;3skw4bg`_{RRRfNzT>*&eQxW?HqT@{yv@(b%jORB&UK<4<pZH#0Z4hKWvt}!J32QPQOrpxaQVv}qI6ujAIoi`*y*rU?b$6QIgAjQK{~kW*f*EYbGPW-x<H3qivO*-A*`pi=5{bmnYawCTK-u?23`r5#I6lj<8(o*FC}Y@YS9NeWOq}M%`xe&l=o2+~S{zjt2}Cj8wL*Gs>iuM9{{G!D;L}^x-A{qvRetf(O|jbW%)t?f0Hk#mO6L2CRR2280h9<^@)9z%1_1Ig1@hm2j000Yte0VE^z3@dume7dgCbaJq?gm|#wEqhImo71Mc(+>{t2+jw@HQGzjE^PGkRrnOw-c3c}aQcS2)pj3M>xEi*_kLK(sl!Yb$WT;e+R?DCGPWvZFJLgHIWmQzMJNTn@>k-7J3$1Me+s0Cjpy(bn`i7?}==7fCdMuq!m1?7(*QUVNbK8TKr<$`YEzoAbD=C;NM*?UShdx-lmX+vlju1oz+!hLEk01lp&AY2t4PjFMVuyd(O?l{Ax~yDi8F64qj)a2WGSF0c|#_$ovUS}C*Kosd-C0oz4>F}nd|F(S_i(#+y7?QHNC%;D1W0OeKnN%rUOM@i{)JA!@%!;f(|OU@Jt=8cF<-9184EyT5yT7?$3D!uP09J$6#($wTOd_JS*zSydR?RBDq7AA@^ONx_$iVV;`=}{c+S4|nA398(>&9_|)Y0lvpOj58|mExf^r$SD#fAjw@08JFWS_gKb1WdyUca00fAIbYZ%#;5PXZ)CZhtd4XJoy5CP2#L_y)k1B!$~K~u)V%mii&ls?vm-GE7u2cs2s|%l}Y>paCK!hdW`Zo;0-y!1%V$A0bOdvhhUhOwqV0DoZNH1kakxW*8h&mqC>=eV?rPkkh@$Df!nMZ-&dU6yd>(YF>9|`x&A$Sfa<Z3X(}UFQ!{N{wUkcU5g1l&$GHGvi28iX!6Rf~VvKMCqy;H)(gz-mQfJY7o!xm`?@0~&R4G~=v7Zv8Bnuqww=9ime1SfY<#I~pB66r*PhGj>MBe6g0hkZ)YZ5TA6C*e*E8XN;!vnhAU1)Y83ua=mL>=WVx)r~JTr~BKm*_;^DCUKcO&Ic<Uj)t;cU;QJbIFpO{;w7h`!`wcVAgWdB?p<pqMj8qNV$1=Vl}P*W6<_2vn8rEtb$(UsPA?LA|9(IYCo}zZJ<I1S#BbLh@ny$mUZ@z*Sz+$y&Jj}U_#$?TKu7ZV~XWhd?PIBFwo@C8wU|_P#$oRjfsicfnq-@VZKg*@K8ObYs*I7n+Xg9*=J-fraA|IR4zng06}q@#?{r3^RBOzMrOgR#)Jt=OXFZ*^fM}K=qr1oAi}?Ll~57b0|#Q7QV_H&z8dO^+!+@+0Mc0z8h2X3EUOs>Vijtu1t?m4{c5`JiH@=ER8bK9C17t}$Zs4zmp;o}D`P@01gy-14dpfQ-M#_qrx8QN|5Z)zC*;qvUzLSE(m^u?%oGp-Zw!%iy{g(%dM76E?j!O<>J68iKNcn?M)3NpI9WQ`@!#P5hMHz-o(n?5_PFDY4Jr^+hta>$_aB|c^V~%ZNs9~w!eqrN?!m|LN~)1`<+`LN{I`%Ge&<H5>|oj%VM;s;FfH=ra*MejPnClrq*eE@yciq$ud(5iNI{WEaU6<NI`HWg{xHrn1$dLEzn2uT2)oyk<H$w)IeHHu=y=ZK3tE_Z(toF(2XfI!3iPggq1!2M3~8yr3TA1IHRhxI-^X{hDP-3)V6hh(IJ}47jMym!Ija}wyE&eiJ3G$DG{pRLQq(@1I=W7xpoE??p`oWXLCuu_o%^<;Xfr}Yjv)7Ge+j#z1kBS6!n6*b=H0;IOjkYv3ML!^|JhR6`-CKDMn?W^*CTvB@q?lfc`u-_+=@^XDX4%lm=&9(A%~Z`=jrowpE4X3>2pe(IM<hF@;Jiuk&+D#UBajWl%viVB0wFQN&+2neIABRyrd;k6IQ$SX#xA{I`$Jc(DLq3kvGO!4L@~DOat<rIEoiXJXBg73#!Q&Ktx=CUY(jYJY$lNfE?UUM)z7J+-EjOAHi`I09Ky_4gAle857$4DJ7*aHu<=e%}S3jrKc3=|FkjQJa|)u=J46~$o?aFJob~~`=jtmK>^lIo06qJulboA!{tR6!Y&u^SlWFkYw8jdl*Jp}mD9@EF1!w%y0nXQ9!Xp^F)+3z7D%QPpRurbe6hFA;8q5U`uzvo!IMMIt#~ZF@%Qe1Ix3E4^cNUT_w;V_0rmBOI6s~a;;nq?743)l0XebGz1@Y@75kBE?>DAaZk%S4)e=mR^PePYP3CG4)fL1}AiFgqjye(d=*tXngJxR)PVIW6O(B$hKzVoMK_2(;K~b`w)3SET0YpnhJSri4U{8o$5*CR8bmuhMfDf&fpJk^Zzjd2DF_2Dzk_3MDhX+^^7Vp>m@X+oP?AFXkZJfmD30gH-n=TiG$%#7if@#H%p-h?3fR1`Pm+J|hJTg0%947CNC7N?3%@esA{c+Knum|0`BW`J=MORzuG3v5f|EBXSsa0)s^jo<VBl3E@vsn|k7`W=qe=jvH3eiBomn{$Y0wM*z+>b@B(~%xdP3T;pI;}w?xUwb(l3=juv4#^wJUIFm<ToFIwjDz3zm%W%?;bE;*g|l7(tb6=0^{`@?1WXr1?myX2n<dn#4$eMZ!NbvL7IWp6M<y<_RWJcuKrr)DrIo&0aCFF!4}IX?V&eg;8LCbB1>FauQ58k{$t>F;3Bss8;|MlD_&Ddu&JZ%QaB_#>NU!h8AUh0Vxn*?Y{e*m6!MAMpO5?X{u3xRy#-y906}bw%Fx=02`p{UbD1Bh{ihoXq`m38`}g%cmi^uljkR-Ab65Mh!Kwnl^3$0VGJ4CM%Y~HjPA}uYy$GXZ0B0r3_HDJhUk;_-&5tK`gr}T~4}1T_QH|gdE#W3tC8-dzZ~lK}ch=;V>PhmYAc_1)nhgeoq2t#?A3!Sx)*e^#TyNOKY;JJcm|Yt*`us=<3KXJCiqUyU5iQ{7g%L_uv~lDfFSi&+jz6rTp`|!ms3VPKoRmfaS8og3$HB-uJSBZ8&@!TTs}rUC6n^_PZigMxDJ%4jpaa3$jeuP##$rVCwJcB*Q3w&^kj@*DAL7p@f2@8fZ%13mgB5pX4?qM!V}Q4M&`pz5JuVH61(kqE_ux6AF_fr))1>ckEjOP=F4u?cn0H|e#)s>FP_po#_>KkH%8O7Q6yN4YBG%$=W?_uAvw*`!lAoyS_Ts@+@I+j3f1JLrL{uUo>A)*e7wSmT08~yW(>pQ@+*zFJRx8L+RXF_+@g|qDvGD0J*gxrTTW4IjkO9~n|K(zBk3H+4FQSb;Lp(sd(6!2|2x4lC0N$vz>rBc&)M9mZTsxGtC(DY8!q_by(%@lUzQLH0TbH)$ye@XbqO*e<zdm9lyle#|omILd!Q?M<bqkx_n)>%jOx93G%)m%1*=Ll<bGXVuUSe@0ed*BWqk#px@7$)BbUV8BG`+Y+p9Qve5wd|g&Z_NFG)1rD9L7+~4)IARw!!*uy7`}w!fi>f5CnlebbSIWP$4djRWg;u`~_lOE39=lp`gyS_jHcu-0rbG&2k+cP6EZ=O+jM(^mK`(MZNiWCGrB*ngO(JAVxP{O`q7B80+v?j?IeBqQ9#2P=@WH%iz5ce_{E<GM@+YIVIw#7xBW}g!z0fVjsjwU50a|j%L>!f!4t)VOapz?vT!0nF%1^ysq(^4So!@&bd0|kH*JrjxcGMd7uC77d|Kw0a=u}Ndq<MZxG)|3fRF^*(t@f7a!hKX2=%G{Hf?O;=43|Q4Yk?=@*5!Qo1-qE+#M%+CEJ2mIP}peFZUg_swV`tY!W1^?jGGt}3D_nwo73ASYxTj1)HLAZTMLh997T{E9u9Z$xBYWtkcV0{t(>P(jAaITUtjiO82N&|T6ztMgDH<XTscanC9C;z*~EV*I=7!^hIpKM<4PP3;3c+i|Goi>&w{UWV;>#NA>oD5#7sNnKO|k`LhE6<dj%CLdyu5Q;a{w1CSYF0@ujjqTDh|AO-ijl>S1sy`kKPzkuICcAk9cA=k>Xgn}oN9Q5c5-_G%LRo<qq(aoOHF|=1>k|O~x@%&3nlLL1Ec~naUNs7zox<bgee1@?m5&00nRyxQYr&}aITIWxcMsX-Et1r<u#&IEn`FDT*iWq0W&VR=CO6C$9deXMs>c&$BKIq_0-Vn*b8fdZE@uZkDMTq75PbuTbIesV`Y)WJX?hrLf+@io1NfIA=vISnrM}>-L0<>$wgDNQN|E@Iu#WND@@B;UVnA^t<uFljbX>Gyv~_b-@8^#E(Ok{cD3aAnOOe7U=JaYw4?N|TN^H2D?TYBN;n@UfH@MRKx(JZ28f3%UqerdCLx27Ucn9jir0^bxcD>=TFE?&J`~z@HEv2kNbQ)RxFUDgyC4}g(1#aGRzco7Vi<P`Pf|^c*0eXA1RPnb0`|tMC4YL~tRd=0ukkk+`>qQcve?PZ|>=BMZA{2`b&q`Fl=zYZWBnx@A2!o%CYc()X^Z&sw4nM(u+pUOc`29YFA^tc$aH(^9>|u%7sG%IQ`@5GnfPj=z*w*kAR)Al8j_64^0ZfLYu44{Oz)+lIDE8`&e(g)+qZji(wtPpImGy7iQ?Zj~HGr~=WX!}*4Z=7ih4+~aeqT6rx^^44i>7C1zwZ(#<%BmkY1Jz)X8-wdB?~I0!^iqUAu##ktv<%Hj@cp_6Yxx7uk0d`rqR+SG;QVvASylnO1j=3(jCreXLVSd2RVB8p~)hDNij6Xj$|6p!)HSQxnbLuXYaxB!Ac??Qb%E9NS}Zr5E2v*KpVQ$e;NfRVd*}n?v1CUb}hn#NT?E89os<C=y9l^kN?{Y2$lLpV^;nn@>-)SXg&IG{xO+#*|$0DZ@SwAf0hcM9KIqRp0=32x1VC8EQCpLqM5DBZ&rY6-!gX|B0$>eMeFDtA~WoVkA_OK`O&7N_y!Qu*io$%)Dl;j1<|p{L}<UR@$?g^9JW>K(Y8Q4CK_|Nqy+l7(WgQ6ISU*Z1K0m8=w_ReKVfi@lq>C6<@d@<cS|Y3%Nmdw;(aY|@bN$viDR1rU++;dBh0IRj?n&)65(X7){~+w+^k#nhWD*73iWSAJK!w`prVCoBlAjSA1DI;294s<&<zJFY*hsVTYgokq@D=0=mP)xLJZ|EGXb@G9JCa1dN0XA;8YYW&ar$ipm9SKstd8yPz!jFW|e2@JZe;-(uKfY@(}gd551$;N?ZN*K%sBWgOd&o%=5fWkZ2+7mR(PQbsjUgH15VaIX13xsNzfz4r{uyAq`|}xFq3%{vfUR7vP+Qju4xhe>8uaT_W+rcsrvvrs^AMN-(ZAgwv34jaqnw9F$RD0nz*jp05%^Ya;WbBsNK8!)e7EO1(3T$tl^*yZ!Xo#Vg&Dc4-qz`kfOV5s4IM0`-f#lw1>7{k(Dz!zMipd}_<l;V+LHj?>LJz5g79^{Mjo08Y1Rxx|X9F1ao~hBzdGVP%w8lbe9Jp$<GXZwQp^@XCS0o3h_>kAKn*Q8mAer14U(deYr4enc1m?L>MY7{ePwIV2(9nq@bLt~uYt42LTkc!<a=J1ATO@F1bL4qjT!))SJ+lQZ9|M|<-LJ#Z|qn`W#X{O5@x-H<2~x@wIwymxMB5b86X_El;KFmv<aIP<FDvHQ%j+MA?3+cV9e#=v}}n!adFIs|$lTCyYg<ANKd_q|mUSq(`YIvXZ#xx2%3VP0D@V#IcXANa(H>?v7Ns28VqQU~e~qD`+d8TKmCc`a(D`d0X<6*tC(03OsyLKd&($yjp{UQ;7lJgi)F9?je=fRD5CxbQ(=?|ae`2+vwdwV5c$#%&2Q_LY&?!5-=VprwC1X^$A3-GG=Q`F(gVF-Bd+zs8c7v=Nhx<wpZB5cUWuO`vhk2>iyuNV_yER}UFjam_c-LJdj8M!awpHRh`87tmQ_8=X=E)}3I_uT^^pcWqx((*N9K$u~U>=h*ItC~$usWxSWlU-Vt3PJ<@pAUPcj#E6a%Z<R2>F$QcX>*>S{TyJbt#Jx9w`|N?!CBl?D_DEGab4?4Hng@Jib^)L3M#M1C6X~{E6OHJK#gU>Id?>YAC$bc<Y#=hJZ8A1$Oj>szgRY#`=zhNFbj|(tk+SC_icEBmzFcVtnW2UknEh7Z3!0bu2)QU+GjzlPo(|-D;-Ap!i?Q%cXAuN~F<-n+eFFy;{E)vPAJ{o9MA(Wu7I3y;#6P9$LpRFF%8+IrOgvO;k=Oz3z(Izd1+PkiD=asrejq2i)kx=aw)Fv`&?8SG+xxgeo4Q7l3w0!N8YIL=?Sm+MCQ!kJ_3IH4p(KDc?6kRheSabWdVmnGl<tY?hSgr96rv1%>z+vGH<n@88&#XN7Yh2m8oynQMviR5-aJ%wokq>_JC8`hAMg9q<#|{YNHEs7P;)ozhfvU~zigvvvwt_L!N6H3wFF~<zLU<nmgH(GdFALv@)@%9;<9*FXAOF7Gp!4Q!~{mgnqXG_M##2Cy{jdH`j`s}kF;33u--X(DTIhUIm^MV&;P11p2+4o>E4P_dW9yM7nZbYH-9a#DDri!nnP?18q8MuYe+SAC5f#l*-*YI0rXdkx<4%NUZAd>9st(5WCfI51ONa4",493209),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",55303},{"Dynamics",27011},{"Geometry",136104},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99102},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3147},{"Dents",13913},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R80"versionTag.Parent=hud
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
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end})end 
G.patrols=function()return street.cops end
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
if G.posts then G.safe("posts",G.posts,math.min(delta,.06))end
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
ui:hopButton(G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0)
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
guard("crash81",function() 
local X=R.origin local function pick(name)for i,m in ipairs(Motors)do if m.name==name then return i end end end
local PROPS={"Color","Material","MaterialVariant","Transparency","Reflectance","DoubleSided","Size","CastShadow","LocalTransparencyModifier"}
local function watch(list) 
local w={n=0,what={},c={}}
local function note(p,k)w.n+=1 w.what[k]=(w.what[k]or 0)+1 w.first=w.first or(p.Name.." "..k)end
for _,p in ipairs(list)do if p:IsA("MeshPart")then for _,k in ipairs(PROPS)do w.c[#w.c+1]=p:GetPropertyChangedSignal(k):Connect(function()note(p,k)end)end
w.c[#w.c+1]=p.ChildAdded:Connect(function(c)note(p,"+"..c.ClassName)end)w.c[#w.c+1]=p.AncestryChanged:Connect(function()note(p,"parent")end)end end
function w.stop()task.wait()for _,c in ipairs(w.c)do c:Disconnect()end local o={}for k,n in pairs(w.what)do o[#o+1]=k.." "..n end return w.n,table.concat(o,", ").." "..(w.first or "")end
return w end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE","ORBIT"})do for _,speed in ipairs({50,100,190})do
index=pick(name)spawn()straight(0,X-640+4,1500,math.pi/2)local w=watch(rig.body:GetDescendants())local bones=0
v.speed=speed local tilt,high,hop,s0,t,gone=0,0,0,v.serial,0,nil
for i=1,150 do frames(1,1/60)if v.serial>s0 then t+=1 local b=rig.bodyCF tilt=math.max(tilt,math.abs(b.LookVector.Y))high=math.max(high,b.Position.Y)hop=math.max(hop,v.hop and v.hop.a or 0)end if v.tumble then gone=true end end
local n,what=w.stop()
report("CRASH81 wall",name,speed,"force",v.hit and math.floor(v.hit.power),v.hit and v.hit.kind,string.format("nose down %.1f deg, body up to %.2f, tail jumped %.1f deg, shorter by %.2f, wheels lost %d, failed %s, left speed %.0f, dents %d, looks changed %d %s",math.deg(math.asin(math.min(1,tilt))),high,math.deg(hop),v.cutF or 0,v.limp,tostring(v.failed),v.speed,#rig.skin.dents,n,what))
assert(v.serial>s0,"no crash")assert(not gone and tilt<.26,"it stood on its nose")assert(n==0,"a piece of the body changed its look: "..what)
local moved=0 for _,b in ipairs(rig.skin.bones)do if b.bone.Transform.Position.Magnitude>.2 then moved+=1 end end assert(speed<60 or moved>20,"the sheet did not bend")
end end
index=pick("SOVEREIGN")spawn()straight(80,X-640+4.6,2300,0)local w=watch(rig.body:GetDescendants())light.filter={hour=22}applyDay(true)local seen={}for i=1,200 do keys={}down={}if i%40<15 then down[Enum.KeyCode.S]=true else down[Enum.KeyCode.W]=true end flow.protect=flow.time+9 frames(1,1/60)for _,q in ipairs(rig.skin.sets)do if q.kind=="lamp"then seen[q.cur]=true end end if i==100 then light.filter={hour=12}applyDay(true)end end down={}
local n,what=w.stop()report("CRASH81 lamps shown",seen.off,seen.on,seen.brake,"looks changed",n,what)assert(seen.off and seen.on and seen.brake and n==0,"lamps")
for _,q in ipairs(rig.skin.sets)do local p=q.parts[q.cur]local at=rig.body:GetPivot():ToObjectSpace(p.CFrame).Position assert((at-q.cf.Position).Magnitude<.05,"a lamp lies beside its place "..p.Name)for s,o in pairs(q.parts)do if s~=q.cur then assert((o.Position-p.Position).Magnitude>50,"a spare lamp is in the picture")end end end
light.filter=nil applyDay(true)
for _,q in ipairs({{"SOVEREIGN","taxi_t3",1840},{"VETRA","ambul_t3",2600},{"SOVEREIGN","corolla_t3",1240},{"VETRA","corolla_t3",1240},{"MAYWALD","kiri_t3",1250}})do
index=pick(q[1])spawn()straight(0,X-640+4.6,2000,0)flow.enabled=true flow.protect=flow.time+99 frames(20)
local a for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then a=c break end end assert(a,"no street car")
for _,c in ipairs(flow.cars)do if c~=a and c.obj then c.hidden=flow.time+60 end end
local dims=a.dims assert(dims,"no measures of the street car")a.mass=q[3]a.wreck=nil a.hits=nil a.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}a.x,a.z,a.yaw=v.x,v.z-40,0
local w=watch(a.obj:GetDescendants())flow.protect=0 v.cool=0 v.speed=100 local s0=v.serial local mine,his
for i=1,60 do local was=v.speed frames(1,1/60)if v.serial>s0 and not mine then mine=v.speed his=a.free and math.sqrt(a.free.vx^2+a.free.vz^2)or 0 break end end
local before,after=100*spec.mass,(mine or 0)*spec.mass+(his or 0)*q[3]local nose=(-rig.skin.meta.dims.front)+(dims.rear)local z0=a.z frames(150,1/60)local n,what=w.stop()
report("CRASH81 weight",q[1],spec.mass,"into",q[2],q[3],string.format("at 100: goes on with %.0f, the other gets %.0f, momentum kept %.2f, pushed %.0f studs, looks changed %d %s",mine or -1,his or -1,after/before,math.abs(a.z-z0),n,what))
assert(mine and math.abs(after/before-1)<.09,"momentum")assert(n==0,"looks of the street car changed "..what)a.free=nil a.wreck=nil a.hidden=flow.time+9 frames(3)
end
report("CRASH81 heavy goes on, light stops: see above")
index=pick("SOVEREIGN")spawn()local post,heads=nil,0 straight(0,X-640+4.6,1500,0)frames(20)
R.space.each(function(o)if o.post and not o.off and o.a<1 and o.b<1 then heads+=1 local d=(o.x-v.x)^2+(o.z-v.z)^2 if not post or d<post.d then post={o=o,d=d}end end end)assert(post,"no posts")report("CRASH81 posts that can fall",heads)
do local o=post.o local best for _,yaw in ipairs({0,math.pi/2,math.pi,-math.pi/2})do local free=true for k=1,9 do local px,pz=o.x-math.sin(yaw)*k*7,o.z+math.cos(yaw)*k*7 if R.space.push(px,pz,0,yaw,7.7)>0 and k>1 then free=false end end if free then best=yaw break end end assert(best,"no way to the post")
local top=o.post[1]local up0=top.CFrame straight(0,o.x-math.sin(best)*50,o.z+math.cos(best)*50,best)local s0=v.serial v.speed=95 v.travel=v.yaw local tilt=0 for i=1,100 do frames(1,1/60)tilt=math.max(tilt,math.abs(rig.bodyCF.LookVector.Y))end
report("CRASH81 post",#o.post,"parts, speed after",math.floor(v.speed),"hit",v.serial>s0 and math.floor(v.hit.power),v.hit and v.hit.kind,"down",G.postsDown(),string.format("post up vector %.2f, car nose %.2f",top.CFrame.UpVector.Y,tilt))assert(o.off and G.postsDown()>=1 and v.speed>40 and v.speed<95 and tilt<.2,"post")
frames(60,1/30)assert(math.abs(top.CFrame.UpVector.Y)<.5,"the post did not fall")frames(420,1/30)assert(top.Transparency>.9,"it still lies there")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(20,1/30)
report("CRASH81 post stands again",not o.off or top.Parent==nil,(top.CFrame.Position-up0.Position).Magnitude,G.postsDown())assert(G.postsDown()==0)end
do local g for i,q in ipairs(R.greens)do if R.greenUse(i)=="parking"then g=q break end end assert(g,"no car park")index=pick("SOVEREIGN")spawn()local cx,cz=X+(g[1]+g[3])/2,(g[2]+g[4])/2 straight(0,cx,cz,0)flow.protect=flow.time+99 local box for _=1,60 do frames(20,1/30)task.wait(.05)box=nil R.space.each(function(o)if o.parked and not o.off and(o.x-cx)^2+(o.z-cz)^2<160^2 and(not box or(o.x-cx)^2+(o.z-cz)^2<(box.x-cx)^2+(box.z-cz)^2)then box=o end end)if box then break end end assert(box,"no parked car stands there")
local yaw=math.atan2(box.v,box.u)local bx,bz=box.x,box.z local best for _,y in ipairs({yaw,yaw+math.pi,yaw+math.pi/2,yaw-math.pi/2})do local free=true for k=3,6 do if R.space.push(bx-math.sin(y)*k*7,bz+math.cos(y)*k*7,0,y,7.7)>0 then free=false end end if free then best=y break end end assert(best,"no way to the parked car")
straight(0,bx-math.sin(best)*34,bz+math.cos(best)*34,best)flow.protect=0 local s0=v.serial v.speed=80 v.travel=v.yaw local after for i=1,150 do frames(1,1/60)if v.serial>s0 and not after then after=v.speed end end local k=flow.loose and flow.loose[#flow.loose]
report("CRASH81 parked car",k and k.parked and "gave way"or "stood like a wall","my speed after",after and math.floor(after),"it moved",k and string.format("%.1f studs, mass %d, rests %.1f s",math.sqrt((k.x-bx)^2+(k.z-bz)^2),k.mass,k.free and k.free.rest or 0),"old place free",box.off==true)assert(k and k.parked and after and after>25 and(k.x-bx)^2+(k.z-bz)^2>9 and box.off,"parked car")
local at=k.obj:GetPivot().Position assert(math.abs(at.X-k.x)+math.abs(at.Z-k.z)<1.5,"the model is somewhere else")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(60,1/30)task.wait(.2)frames(20,1/30)assert(k.gone and not k.parked.body,"the pushed car was not put away")end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE"})do for _,s in ipairs({84,110,140})do index=pick(name)spawn()local e do for _,q in ipairs(R.edges)do if q.k==4 and q.len>500 and(not e or q.curb>e.curb)then e=q end end end local yaw=math.atan2(e.dx,-e.dz)place({x=e.a.x+e.dx*250,y=0,z=e.a.z+e.dz*250,yaw=yaw})flow.protect=flow.time+9 flow.enabled=false frames(3)v.speed=0 v.cool=0 D.impact(v,80,-1,.1,"traffic")D.setVelocity(v,math.cos(yaw)*s,math.sin(yaw)*s)local x0,z0=v.x,v.z local rolls,high,nose,t=false,0,0,0
for k=1,300 do frames(1,1/60)if v.tumble then rolls=true local f=v.tumble.frame high=math.max(high,v.tumble.b.p.Y)nose=math.max(nose,math.abs(f.LookVector.Y))t=k/60 elseif rolls then break end end
report("CRASH81 roll",name,s,"rolled",rolls,string.format("middle up to %.1f (rest %.1f), nose %.2f, %.1f s, moved %.0f",high,rig.skin.meta.dims.height*.4,nose,t,math.sqrt((v.x-x0)^2+(v.z-z0)^2)))assert(high<6.5 and nose<.2,"it flies")end end flow.enabled=true
do index=1 spawn()straight(0,X-640+13,1450,math.pi)local net=remote("Drivers")local x,z=X-640+40,1440 local function send(d)net.OnClientEvent:Fire(777002,x,0,z,.4,0,3,0x9A1C1C,d)end for _=1,40 do send(0)frames(1)task.wait(.03)if flow.remote[777002]and flow.remote[777002].obj then break end end local a=flow.remote[777002]assert(a and a.obj,"no car of the other player")local obj=a.obj local w=watch(obj:GetDescendants())for _=1,8 do send(3*4^5+2*4^4)frames(1)task.wait(.05)end local n,what=w.stop()local rec=G.trafficSkins[obj]
report("CRASH81 other player",a.obj==obj and "same car"or "built anew","dents",rec and#rec.dents,"looks changed",n,what)assert(a.obj==obj and rec and#rec.dents>=1 and n==0,"other player's car")end
do local list={}R.space.each(function(o)if not o.kind and not o.post and o.a<1.1 and o.b<1.1 and o.top-o.base>6 and not o.wood and not o.parked then local k=string.format("%.2f x %.2f x %.1f",o.a*2,o.b*2,o.top-o.base)local q=list[k]or{n=0,x=o.x-X,z=o.z}list[k]=q q.n+=1 end end)local out={}for k,q in pairs(list)do out[#out+1]={k=k,q=q}end table.sort(out,function(a,b)return a.q.n>b.q.n end)for i=1,math.min(24,#out)do report("CRASH81 thin",out[i].k,out[i].q.n,"at",math.floor(out[i].q.x),math.floor(out[i].q.z))end end
report("CRASH81 PASS")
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
