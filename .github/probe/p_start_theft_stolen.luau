local PART={start=true,theft=true,stolen=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpd|$x0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCL7`0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-V&QRSb<-grEWQPyiqtk;y}1iAW%a`Q!tYp$yyD6^v|xqQ+CAH3N(QC$K<T_6~M5{MZtGAD#<ip6Ogr048r9#C<`X5xkqC(;ab1l~6i`V4Gw&jiIe$-w!}MN&KR^c&Gf|?Iz%@y|Bl%WGm36DWi;Wvrv*Fxx3}V4%`l)?2Zp;Ul_aI<NVfGu9E6sQ?UrXro?+Gw17*}O38Z}w5UB$k*buRuy}c9cIi;>To?-1tG~?P1rS-40^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX{Lug^hyWQt5NoJ906-A{z}-0Xl)rigg%hSl5N4VUW86+LP>H-zII|@zZs+6lLU(t!iOp3enNmtA<u(=Lu*d=cKm?o$WC3OYb^)jNv;l}qM1|yv<zJ?2^K<TN`_A3JoDZP~_oE~<oCyjFnRsbN=(1veultal*}3w+_sa;0_Eo)<1Wm@*_p1N*!pwg4e5?u*fiPIKqLIk53j|kD47xww?e2H{&AC_IXJrnZP9c&zq$0+_L`{VX8jfGE@(tgebLjp(Uv-sQBB;v5g)<SAEy)%4r!Teb%a)rBe$#&6tgian)UAo2y7`j9G!dJaO3`-P^r?HQ+k~&*>0CP)oe_I<4Izk>$Qz&czkbj2`T0}c%J&zv{Gh|cFtOrN?#G&yoxkUU-R>6lS5W^;aWoY%yKE>lmtq)vE?q+if1A5|yH==s0rUxto@Pain4mD1iHm}!GMTt!Sq9>QWmtt~A`<z~O6B^?8*J*}>TBobR=-<6J8sbL^SSU~T&EVmAcIxFDi}oDCSg^i4HzsoNRS%nqrrzu-^_hy?bO^&Z~Oey-v_<Wz5c-12z^MTQHE0c(17s1B6Ht)`Uv=Vh6Qa9^{9tE7SdrXln9Vb^J56N_1|@0qAGhlBMa*;JDt*8SL)@GeZ4o|J-MI#J4&uvDpH6NShk_iy($z)N%&m5K4<mMd<>m|fU$G+hcFp_{5o~tZO!d$Tw=t(kFdhk#QCXn?9aK@&?rjqfKwUvaVrq(YVsKJ^JCZQ`0ZoY{m-MrQ2~X4pemRsfkKpk6IO-k>D-;&X@^S(E?K;=P3#CQsp_k`%L`xg{Xz{Ojn3tnizQ~*Ki_?Ie(wt(5p+%lgTN?B$)%(&tLLw#EBA{P=kcF1e7(*N{r$nz32K5O(?~>2`{jg=VQa2~&vW%%k}`BO0;-xIgUTtysOMm?iVTZ<X{G%kD_nPH=UrA0kuo_G6&OUO;bdaPS14~`*LMBf+qL`3z3<m&1~8y9F}uX5x=(p-;q%q!4X!G$y9=O=80P;$tsogn7#uDFLqU<yT+fW^)D@w!Yo{wm$D=TbO^o1e@0}F7@X-((OH2ld7mfx3%e3ojUM7JqNWtQ|Nd@PUc?Th^oGR#2w@rD+#7is8cHfq^B==)~Poc*~hp5B>X_%+4LMmdDQAp@Ih1(-g2=wt`J^^#lU@ouS>(4D47g8MOoBAB;D67+d6h;#py62$3K7c7qZ74PniU=7E{0P^3t||0>jBDL$KgAQ6LPbO2^iv>oo$P<PN;#|uH1ks#4Mdb6!Jl2aCuM*%)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)Y7gO1T-XHcA`u}p?K#7RAyMh$5k3l6N>QkADi}?~1Pw*`b=57s6Veq##sB(xhXVO3sSGATfq_)G!I#d|Md7F{R;xLNX*CBmt+X&etcbN%NVIIF<v~>vA8WO>MpyicwG%G8><N{Kbj|!vhP^N9bYC_T6h$4SD>rfO(z)tG*d3q^0XCXtjWVnUPzQ`mGAF(cmUU_-4Tp)<T3VyZ<78Q;Y5=P_j}ypRj~3CBgN9{_OdKSeAz?{RB-)ucNJx^d9v(PVO8}6=gNQ1|#KF>hurivbQLCj56P1)E0D#uAFpM%Hjl^*ZNlu{$Q%GXk&`6U~<g=mrNJ<mar}L914b7yXH3Lo$rcR6en?y_w9{?<>41<M0#KYrcoif@3lV!^INKOwXiRpBzFeau8rw2*Ic|I@&FliW~&<G>ugMZQi#6l94+yHH(Wn>N&(I-Pkg96Q=gCZM^GGTTwj4bMc3n+kK0*D2Z1gtD#4S>lq43$|bADKQP4OT}-?65iwHk*qKW1%TU5QQEx9F!bPSXd}Ih+JSYi;K)+;UJ*^%X3NVp@BwbDyv;saBy&Bd_Fibk%ktrJRlK8<#7OsMx9Pahqw3JVe{U0>hIfb0AVsTOq>bKgioo1aX8h-0(&-iNTj@Y7k=^WE?m24k4xrWx9j_x4H9N^&uKO1FRk`zrPZvKfWyUlJQ|V?es=>dpoPcNur;^m>w_1JX4Cmdp1&Ym6clFRLRGhye#`=h-mFCNPRB8X0{{d7<B|X<7z+pEGO17%VoN;)xL`CGVlXf{)Jz!nSEy<F={d~35>dzU<W0+dmwa=$A}JR(L7r<>(B}Ecvz9*qEB{J?f{X97rc2OF5fG+on6+{%F&UWu2BiO{PkWtbWY~KK0e@)l2#T44ajRdr1LOA`^I#U3E$k=xJYGPrdUYlO(u*$d^kVTm+T3hoCPaa<htk!MJDyi`w~3rSTiRX;=zV#-0|=N((@jmu&c%5`h6vl;iu{6}7w8!0$d7E}-c)&|j^HzSw>_C@%Lkb@VzZL#|5dii6Zvx}hzgJ>5j1lIT^wAhYgJb~$2X)Po7>4IZ-I)MEIj2ZJKPIfjTgWo-&>)w^37f>_Sd*oDg!fn_$_~4q0^!!(o_%yoXOj2LjEys;m(lToD^dO$4NDT0{lf(Y+PtLLg^p7q%oB*)s62+nvo%exQ{SHXF>?uP1_jJ`p<6SDeK?_Wernca}m@UxJz5xRVDE$VG4neTD8v`uZ-l|Zn26hL2fDqkPr}H>Jx;Oe0(Mvq<c%pfdD$DhV1qA1*hdmThjmK6fjH~)5kraYPpKFGhnmu+w|h+3H0oFr!UyW*czrd12Y=RF#_lRRB@GCrEWRrG(sNFIIeCk#LpE=XoS|h;`x&j5rE2G){Lb~1NK-X5fIG9Lp-KVhR-pVeqNc7;#h~9A3pObyr;?bz5~n~$mO*`#8s^%V%??dcvT@6Q&djlU4SbHb@vxEMi!KH_`d2mfrpKe`X0AupjiC1$}2{!HYrG753_Vw?8ykC8v%o+GJOYdo<ILfr1Q@EI`%-%P<R=uqstW}@xP!|YXk+TwaiKS-!zh?h-$3&%~!8<yA(gd7AhpyzDOA~t3(cRtqdTXV=VX$sv=<_R)Rq5iDS2kj=r^l!r^2OPDRPgu%Mf**F2Zfk`jrLamjL;m{Z1rr`q&|H~6W5nyVNWMcBii@PYwK-m-j^%S3S%##Bn0<{9+|`j=4&HGxd5mn#)OQ1=(F0<>YZ`3|~O0v6Wu1=knaeF;+8`(VOugvD1tnKfNX(g9O$*xP70*F3vvCAyR6>C1_EcK*Cb4nW-~t_wzzuV0Q(B?8rOKr$lrdNaiF?=}9(yHAEYtf(|BzCxNKxET73$(3vfR$yDnePMrmo!&5@TAM2+dU{k9Z(>?f!D7PzqlB(B)fu~Nd#3ym@IyBJYF%WJQYpcs%pacLiB?O(gnap~64v^-S<JR&>c8+Tt_06d1YwfY-o;8-9}GX_8>NgDPsFHNDD&@J532JXF!e@#eMA<5=vJtPPpv#wX}RcV%G-Xw9i(9vX=<MYd3tz`K)yFy93JLzxX25OHcJP@Sw}deO^s|~92o`K+nhw|DEF{eRD*F`pSBtzF!9DbZ5;s3!z6MuGY10!t*ctt#GtKL+pOudyA+n5s9PoxRkSjRD`5ZCyH)EAI>kl`SIU68{BB1ti?aB%TMQ}#nTIFSc`C*~bygY~kVUj?0m=a@{Fsp;8RRxtC_iE^uCx6l4T!6H=bY$PU$ki(j^i=qvfd_PT#LoY=VhI&8SpJ$=MVQrh_;IZq@EhL6BuQS9kFzj^0@-wre~+jTw5!*-6Lc{lF=TeAlVU0zQyoosY9k4DC=H`<-hnZhKHe@mpo(v0M6&-lg*GrWaqW>DF!JtF>&;QT-h^rR>#)c_87=;mP<*+)du=^-T%|?l3=?s6?Qr0D_1uj(c~)Fw1yqa9~QeUWR4&wdy@0Hv<VdA50;Ea{pS0cXlgGd-ZLbxWtHXm@me+}O!%pmYN1M)^z<l}OUyl7mvkx-fr`%rjBaEbg48aRiOscIQFf!Zl-iRkyaSE;uq=6lm3V@qRSDRe(OFwXiEEfzwGeR1Ozp-L`MRYp*!)3?GT)p}B+rpr*Fh9-QIoM%US=U#j$9;LFo|oAC~lZ4{5&G;y*N40Ps;wwB{D{`*RXpmu!qUQ8HhZ<04Bi1V3nmFE;&tUR@zGT=H2OnQ;Et4Fz2&NhM9&EFDr`tdT<=PvuUN4)>&U8|Ji{{uD3=Vj(%3znp*ULpa9uyemq>=3c9b_;pvBYi?k9Fdz~fcL~*^XYdpNsLEKdXNT4uRtAtxLST!oS#5s`YONMuOEZ(75c(ZU=WF!XpzygL5-sH#Jq(lht?TYY=bNO@eWQn<|58acg?Slk_kr)ip{-2}ZD`(Ry9L(#?${;Zu>T{%ixiFfyFqJgW^Z}NFy!CZxcgjYK5T{TQ>1U(3A85#^!-rKEqFp#QKE$K~Z83nP8D&GRnYLY<?MzT;C-yyu-LE7da?xN$v_Z9RlX}M#C`v?QxDbR@N{ZELkp^GDHIpvM-Ih<7WaU7OU1aDWwfl&_)O<7%P{v~XDK)$Z(=3p+>rfx8`UnDezna?vMIx|6kQPRS#<xOgVJW^rt<@vuse&%mn|oraI#1M8U#SM%U8I)2VGCZ3@{iZ+f}3pu<jt0(T-M%e7$58SH=m|Rpfo`cbHbHf@W4HcjF6kH3-hgi(J{5xw^on9<F9XoUBee=OXgd9J*q7&ohqN3g7vbDdJQ-H?f`uPq8s5pELu9RcSHe|ttb;ds(EJxr`_UBy+u9)*uZ{RR~MU-8Fi;=DXZW|cmaz@<yi|R_ea$@c(_hT%r6${B40YG;CKWrfw%V@jrJd8FY(phakE~TZ3??K?81VK_=mOW2Q$+g0sHG<3Wo4wc9nB5;$YE10j2GZlG6=s{!^sX`u7EtJxLpQ?F(t)^NB7deN>idBgZeEAY>CO`#61rHY7BvMoTcNH?DG{lVN243uXZ~qu*~%c_;;4s~f3h0_(aUgoX+i$U@mFLHL~9B@Zs@|0#~2>frOnboX4N3<n{-kqZ8#aUer5BZc=fD}+B<-k0DnSyGvN6wqX0D<-Zpu-_!M#K3E}<D1t$1(=0oJ;fL_tJgg`A5yVGXQ1{6tK{rvqk?cc(MwRsWk;gOI>}5g>1xiqYyZv6pxgpFH|SfcyF%{&tJb~0PsjOdhfC!@$iw0~I13L|AKk2N#IJ!C-vht6fi>XV!TqUZrv*mUT%LAI7nCUA79EA#Md;;kKqNuh<r*50LWTI^t$QgeQ3`9K{iuBNh`Ef2*lI<T8jAAW)m(HsfPQ>^g*1?!<FH2+V$Xe~06<Nvg`h9(5d8DOZ<T>5Ou3}1p3wx%lhqxPz1Vu$fPRNjN?lozGGYNezVQN+eIQ|o7jFhxu6r$>&nO)pbKK+DB~eQHtd{bQv`QK#CRbcbSb_Twy`xy4B)XF&O&Lj{jR3`db*mfaCwxE9V%c^hwwNz6;vStK82_9Mx5a?dWh%)4x}DnI<Z)X;BD8@edmig=2_8flHq+ZY|GSF*8%m)kSEyS?J3Kr;+s_9xi<#Wb?LlBv^V7hK%_t*H8RmcK?_<yxcrk=Oo~@U@l-mMAb>a=$bD&bLqYRnIY{|=f^U0r9rLN-GZGS<T6Psd6Bs1a!EGjV(d*q}C%yR0HdkkVd$yrE%J5ah75SIfaPN5NRk0wL)ntwq-D7JhcLdx(arKVaLcZ}Q7?)kmXc`gviF(vC=6@j4Dozg_!shX<oy9<&8fixim_-3zdhN}wZbRqhY5yM0U&!Jron1Z(Q?3y}{WHMM?0#dW1kkeXWaOj_)B-P7|p%<Sl3Od9oGniCK<<^tA$>D;ezJ_t;ll_<-E%x}Qky8N^N<f`k6~7XP5NPlu{HQ9?Zq<a{!Vik;ernukQ%i4v0}<SD{`>6Tx$^hRD?1HohC6CJMzGuWOHX7%w*!yqVR&bA_JT>D>&jtBel4uG9{F_~4L-oZT&0fEi^wp<S3|P>0&csrW>|5lgApZLD}{9@HN5qM1FF5&Eh;chdM=$J)rjr|BJ*{5u1(sVo!}y3QacNd9*nI0VWP4%+~a5OqT_ky3x3?_TSeoDmT6O=9F%X^65%oq`JOJmf)dVv`tV7p5|WNNk?=Z*x+B}}mHFd~&=G|EVxes&7bR2QIy@oNB$rd9f_H9uv2f-Ug8o5j>*v>rMV$kp+Lb<9R+p}aBCApTJ_~l%kg6h^28<Giaz%R#@ze>nh2Q&^^08&IQWPkDJ@UqqFXvd=VF*Fak-6}EeeO?$D;$B3v`!^MyiG9<2OQPzX9Ff|A9Dx&=e;T=HUON$gi`OF1VQet;jX`b8V|rdQ%b>%@mo^N^WP!q+wQc!H>USmV74V$EuCJ0MLu(~pgVx4Am^c(=+4x_p8zAm+g5DHX}?C9a0-hutJD+BDyK80M-a(PvSYSf`VML?qb^`qY`)6FK+%t}?~KEiMVheis4x3OWyH8`xY~Poo&ss5EiU*8f^MdRnEofiwhq=+_Y!QAF34;~k=W=zKk@HRqu|e}OVU$fumbqIhB8kZZLE)&(JXJkTd<OF;^ac10SN=syfo@uAWo&0{WUaf&-VZP6~G?l%r}lYk)f~He(JYS*m&TS{tFK%Xr`tn<?p^2g%C&c@b0J}VV2h-GSfOqX>Je7DP9z;xirJi277VV%F5pXM29#T(wyTDkHVaXdzm7FW(gs!66O!}-(_UnLB?K52V(JdX#aORPCFtufY;@4#n38#9Q*3GQ+Z{K+`!*x5Wyqm`Bg*M=$jc&(@9Wc;I>PSr+M7VrIj$2x4^hi${**Xw@gwqEI4XNePv2{H7V9MtdBiK4NBTce1Qxh)Wf!;6F|55yIOv|JQR2*zgSORWr(5Q8(yOyVk2$&L<#k>R!m_pT{N7*gkyT-tm30Pf7$A4UWT@bdL0$Sr)A9>2C)pGVXr0!hHYm(mfq-QlW9E}_LXB}7?|*`fUss1uRp*N#WP%t7hx1`R1MAbZBl3;FT!g=v$23zH$Ajf1l~6?QT%I2+2jn8bi1u0dDLrO%!5zP>5PCU=*2Ho<3DWVWVZYTcAK5jI=i%rS;uXM{%Eg6?4l%gERYeox))w&8*3bYAyu@l@sh2PNk8BOl25q8Gd=5J2t{U~4hY>nLiIMzV!1HABf>(%%iKXNYDH=`UXuQUxWPkiK2D?pQa55m1`A=itZPh{P-KBYKsQ`XEroT~^_E&VNu3j&d<#^%!SM|#TZYruOmu%l9ymNiw=S~{@_0b&LNa%=R0ABtOkx;?_e8VM^RI7ylip#PQ!eY*eC!dRj0=aLSP6ZBOL9NMo7&1m3T@LgL1%V0L2@6di|8%=hZc4hMf~K2x+Q}k<|Nq?{b&IuZtL{5p$rrE`sYe!%M*^ne<I`V=_H@ws8=^2GM88!2*{X^>_0#GtKnO)qscB+#=gY4_@~V+2ml96bx97oX=cdGR5mz+4z`BF;;CHwQM!Is*bfDO!c~ZYg*1Eds=Njs(#7Uj<+}{B23~sm{;m~FJ5QxlT7rBj#X+%*T>jCnFPu`pQ2+`26;y!vpW$5UGQCoL)AQ!xw6uNJOL>*?*4C94o5Vm`$9{#f5nBywS=i*_p?6$ry^7W{?W?phz#2l-S4|S^u!bwvs#YX~sDh$(S{C@Tp~KPyU|=sRF7#R(+9Sl{s`**M4vru(akURUPJPf;*SQGTI)$lVW48QJx^iFV+xdWu{Gd^xggSk-B3ycl3@{btbOd+>K|L-d>N&XlU$&MT)oQ}F!s9luiY&2U6~vOV;}t6hAGAfz9&YdEx((n#NcOuey_v$qy0e1TrKoJJ0R3uZ*3Cl!YyzNKh@9W~;;)W`P;OUPS*s8N=*E3Gff3~(QBL|+a^1w*AKX0IsWf7JdyuLj?Q&tP!$@rA=mASzMdkz0ZG7-u0dz^Ys9r^B>e+|Ss*T_m5Rlfy)<ol~DZC^{Lf(}EB3JwBR;F#XOtzx#sM>$44p|xU6DPeOLAT8YE{XgmZu7zr2OuX`m0P^%@T+GtEBPXlc!Bs2(OJ)xS3p89IsgN$BXd%uQvsDOLO3h2{Ss7}=1R*zdy)zPyx?cjJD`M9)jVh!@~;jo1Ay*=(q!=%7dG~2Z9J*>(mo0Tr%x-~f2U}!ZvPi6!h7|r51r_##53BtozT;XaoF{l|2rEaG%9K<w-dTWLpLh$n0b!6IW+$))6ZKy07_mlksh?E+{vFKO{oH5FHN*iWKmrpK>IR}qRsVmhjUGaQE&q)RxR*AUh#M=Vh-XL#Jwx&g$HYl<`N`tyvAl<#{^wk(6Y4>9;B{`t|$hXx*aSuTFIhacuc_QI$U-lWcj=lfGyq>4g$lWcObWJ7C7zttCo%(;suteQyZqhSEqvGDEG7ol!`#)KXcljD0QtvG#az5n*Jg-OD2)X$#<J~sYPG>h^eaReZx1dWw)}=O|%v6-2VQREFLw>whx_zM<*bxNh0OkqH3G3TZ7xrXB3sXVgu^LZ}|8ABKb!{M|!UdvqRfswzam5&mk6?FMgOBLcOF&#h(7Er`@RPa6svdClPxhx3%*r^6{`J3Szjk?spf)!G80Nx}Re2pm@x(3c5+qpq0aG(jKEwBKqqarj@`Re~vC560UL+x6VT|r@l_4NTEB$2~iJrEV~-2Ij#oc<4`1P_bD>S2?%1lAKUSDp{O0t){1E{g{(emQ@NZf_ePsAGD=A$iCy@DN*3_MHR&)Oq7X1`P|;i1-JY|kAVEsNhD_5{ab#z>0bHyw0H&N*Bv4rgXk-#m2~1&yk|YM`Nq`_&UK}B%lrp7MgnX>mc2vok8c6_C09F9-B{TiF@TsqC%Dex}lTwG29YzUg=1JLOdwbBGy<5&np+_l~A>{6k93lMH?o+S6YR3&+E<qRa1Ot~V_2E(l&a2gcB9KOdQ?pgszfy6lPQ~qR8R;0UabY;tE!w1#nA;}P(6o#<V7pkf{)@r^i3+WvU@&WzFCsy-Yu?h?xh|CgbtM8-_}fVc*|UMo%Dax&mdW3zgv|k7OZ9Ma!zr*+8bW~%O7GOtI}PA^cj7``7dmy@td0jV*evE7pOek8ciZO6C_YIAF#?HZ&yBTSz6oUUzEwU9WdU)(kHc6z5|Xb~QE@abb8{#@NDN#4LmEG_FYO7N?u@>3#{bBYy?MszlX+Ku^EXFG=m|Sg@7^h&o9^5hcR#Loj1RvhZJzy8E`>kg!jA?Ck^_P_?BXy4gJKv3Ij9&@M-Q0>tpl{{W}tB`sUvNnZu2F%f|KP7Pjur71Rqk05p~N2FDHnWn?Wg+$n)$kNFZ`kgL^!8QhJ4%b8UM_ftIv;8WI4yh0utB!wJ`Ep(wp(jXj03<QEx+AN(%_`ZsUv%{nC5_cFa&O+h@tBI_0vrY;ml-xo07ryI_3X~XqBb_wWdrB9p<6*ktTeSHv-OO>9UFCRa##bK-Fkh0_9jHfzDWiy+02$&X?wCP?mjhNrg=UTOW2WZ~{#Mv!lShrYaP?vqvF2$aKo^IQd=X!8@oV;)|gW6ye=>zgkZqnqkRC~7_Z+DkQBt<H1jxz@tu%qMx`cMk0stby|6b|oPdb1fmP*{m4!K6Nv%Dc5~)RRCE4O?o3JqWz(tlW)jl&ggniS-D68`zO@&AX$)>PuK*4Cpv~^}2Ib372%Aml77kqF)?A0TPYhhLX{uazN3igiN2fk2F9{F;)ILrNu9sbmdRjn=U(06H|(U+_|o<Th})W-o2abIDU-%JwMgi+6E~wjRsy!Hvu8hv=%*(4UNru=F_JQIz%H1Sr+SQB)^aqJC^V;(L&WSOb}=3oTyAJUd4*fJzQk6_*4@9CovWqZt2C9kis$_zd=Kf?Sdh~+e*7h>QV$4SE}$GxHl%M(`hNdx7vC~irK4=|Av<1qcsgkg|aR_s6$-Vhj+SrQunHX=Iw$Kw^xGv<;30gUODMRNdkGc_kpD1|Eyk}T@3NJLslQiW4K4G*QC*IHc7SI@41f96M!jl1`pP`Qq*OCI)rPHipWEoA;?Kj9$&k(;!NFt3u=whMQLZ6WslWbG7vLDVKzte)BO!IT4W0|nI6ZQ1mA7$N$zw9c6)>Np7n;}=PK0ggf&>S0l+FE<W&~^)IqtM>(VA6t+gOUM8>_SfNodPAp2W@998)XO4npX9>QG!jd6;R2Vw_mh*ONX_<MhQU<k4<7*_ZFKKm`ICAnWL;EaRUsQZcz-9~7uyKMo<+MDI|-0CQq3{+sy)5Fp8J;YgYA{0*t*0f2Ua>6jy27|CccfA!+MQ=uy{&HNB0id;T%^QL&N%L0~pf7qN7c48AJb;&5B%Qk8^}zU1jj9UXJL?29Zw>9HcluD4zOg2ZX|W2U2H11xKwC`5IRxL4eAgztP~-LlWW$x1xK-*3N}S4w0KGZFpj>R&`u@J)Isgf+i1`B&=n=CEs^A3`pNBW3kxg{HdMCFXBVd&7cDGT|$g~ii81kk{WOI+759%d&<HQi&mYI28k+J5oqtrk_oV}$&0hP7T=yt4mm(5NFA_3KC#9UUN2hy?QM4>8(Q^+V|6cSxF5x7&l+V&tX(vxC5!YpkNK=2x<{^K@5i3317As7ND%wJN2Pbm!(Mt3lBpVDTn3+a!k9Xc7o>8`<ISD_{zlELg-@j<xWaS{BHF{n1c*3!wUqTbRms;HSImby2FVF~vP-VLSXFPGzeiW87+Oc_?gJ7KJEYU-`SnPsRCagBIPo*|VEZcM4Hlpga+b|jt9FHRIMMD>H~0`Pa|K%=S$F5%(sJV6vA0A|r43$PV-p=D&7%}Lw|9snHx9RQZQmW6dA<#jK4IkXX;y)RTS6{s|rp2jKY5dLohfng?X$=lL4&go-fPA)9BhqO|(?efjtXPjz0@uRQ09P*?px)9{WHMjOz=`o~fo+V?gD5DC&_%q_ReGEN8cbqV*Vf5Ybgj@@Yx(rX=@PuD3HWr<NIH<Cnj~mi30t8W_DWtSC9fJ5k1y!n&8xH6&fj#n5UfsxIQ3-aISU$)DHDO6J?eq@XA@2GbP+MxRax3TlrdtUzq`f%XoJc1^ZZ)_zI*#d*@yr!xFLOONIiNH*2A=AsvTfRC$j!#|v5hn+SdAJC6ZO$}H-h;0#9$e*>Z(Y7g_=oeoc)P0nnX-$nPG6elZ_J!GBNX=z_10UpS?sWi$G0GiU+XX;{vo<;RiZAY{uKZ+$16!gK#+2%zi!YDxB&nlHlPS&;VLCB$HQs(^E}V*9tU6hX7K+e`@yj*y38fSO6-#krnfF-1j(L>7c<=4jP2ZL}mshY%Bb^B_2HU#9q4P##Fw%^at9i8t*xia<LT5QJY%%V0Sb0;9QQ!TB}i2@Hpl}{?11vo%uUBKzDdqEgbUARJ~Y9m})#5MK~V(#mo{yR&gie^=Y-|(K;k-alfmO>4~q#VPx3cb&h~^J7#QBXt|#bfyzXb<z+_D``^j?27~ajiV*e;njJ(SEw-E+;Z8QJuDE;z>AgoHf+odXJ{!eS@+z7?`&=xNvVo3E`)btv<_RC)D>|LnuuMd-&o!7oV6cJv0YcU64J}TmcXxS9NTI83Dt1dogZ4UG-TF#%42OVQ3IQL1sTc~|YHCNxMM+P3F3EEKbT<tLv`~5nN6_duEKps6@Y=tcBHTj|FDt=M@1arPUCx}+0W4G^3{}<Tu0YNr0$LDnxqY_yO`IF|Z%Vlmw=m<4w1BaMq+^AO0<narPTy$l@TqQKo!$oai(&0l!#2<OFV^A~KLiL%V?esM%-k71{i4@#$YNW)%A<Ov!(W>PTJ~nlmax}*lL2932IV@mtT7vbOtQ~LYrT!Xw;B~^*8Pj0;ejP2R-mcMG#7Z5vw^4ptCkR5oOSGtR>f;L{7E60@)=-YX_3w+<WJGGnpKC(mN@z<^7TH_RhWf9-TO1zqG4FBpRFD>4cyJ38(je~Rwi`dnDz76t$UMJt3a2cpr2j_%FvcwPG#!`<1G<7P|dlycH1=5M4-H{HEeKzFh|hDJlJ~Q3(ip&i3bNs=Cu$)>S}b-9+wR)+=LGZD?JBbZpjEPaK~nXGJ#b0(Oc%;@i@-!bXWRDju^^A4x=&C2G6GmwinwG2o0E24qI$kv<OK_pIC&)c|!u^?+fhMCq3&_-v;U-2(+jy*q1vNP{@G&UNbL18=JxO(T7K?u6Z}85Jp-Bf09AKv14>FnvL1&`@ZF7f(AX}B@{{-X|Mv00rHf7nh2cjq_6=zMF8gDItsA01K~<~nND(CHvl&PH2^!qaDJhDjagyjLrB5e3_t5lT?~tOlr&}b8#p}0`4vufjzeCE5N}f3Eu!rq>ZOfYS@{N<b@f!?Nh$5iM$`6K(9D<u#a2TmbG^&Go#C`OG1FHddD-_<!fnEkD51|k#t#MqTA)JugvW!Zn~O%I+}q^dIm>p;E|C_0beLPq!V9mcNh9-f%~q(J@22M&+giD0SC(QqVP|PqwYiEm5qs2pJyQftnU^Gj3!24enw<#ET_anNf-jLXgoIc&fikxoXT!57SRBItw(g^k>G9uj%iX3Lgm9?C8+Jak!U$lPeK1hNL<?6sgWy71C>f4OLyCxqNCrt-45Q8j%?|8ZeFZ7VBP_(FkPs-gz+vmXw?rz4I?W!0H%i01I#fLX3%$QH0E@&`)Q@a*_T;bf5N*%T{;14ie6pYq;0f&{AUW+1WXO~Ti=FpSy_GF_cp(Q&3!;>pke&&{^9hhh$)TF^j&8Y{-N@~g%G((W$Uhuf4NeJX>Ah(N!n>Wz(18`8J%;V7EfQj%RX^+ls&p8!TQ^K{jTJ$%d*KSXi99%jUN~<CgS~*jpQ6t5<tZab;g<l?-#2&>OHe4HeJc^$Sw_S-Eszee!nbP|**^u5|K!&Gb05P0utWa;2w-yp^`q{t$ek~UXB4bT5ytZ$Jbr+&OOlTSKYu!M6puhR5l_C)OTZoUykkQzCW~H`mKCjxbEc~3xdj7Z9ci(;^_w^W{3as=_l-L;eIxcN--J`h4x%%1{BG|!sKbRfXdMf)!9XlxX-ZX=nfu?A^_H^r{sVD6K!N>w8!lJIxi1dcJ^+4epJHm^Wb;!GrCo#t8W9Q`eio%Pn`eZ#KBO9N{sg+7YS;&B{Q*yFi$HSLxjmt*0r%Dg<dVRYZ!?({x~0{DuBo6cP5lDQ)<VtM;v;3dF!h!`E*+Df>R1rRQqFb3FNW%*ZQW*hlqUWA*(;fU-AaTpT|^ea=F2@K>9Cg#@_IcPammxyv}Xpty|XA?0hD>`p`|lp$M9ZIv=9kQ4db4$^3!=<J?nqPf^OX~s*=AhZvm1i)-Wo3g@n_^Ml3o~xAopaVHOV8kIG(RVV6t7xn(bAw*!8(LgUcEcG@3Kxzo=)bAWFDSe!5}b`;a|EWra0VZc6GCvzZJ-)p4sf{deMKA&eM|KhZ=#H<2pQ-LkSYH`Wek<hvzl%v;dyB)6UurQR!MG-hraYB*Y3!aP?%76ribfZB8`#+_Db#Kfnr{XbVcX6I{34rmvNEYG9Mp_pL|CmE?1^FeV80D~ugpS)RvEmQpGB2@*HRZQHVUYPq(g_fH2fs#T&S8_ucSqXUikrb5z_H2}@I_@hBS9?aUrqB<(ESh)>V8gx%?p^yhpS*siQzV3*~^EJPhZ?sGvy#egPKF@9O+`o4D7Zf$*^_AmI~!K6wW95GYl^qla%#>-FNFD?KdSpDq|Mqw=j{>F`1nA;iXv66(;*m%))O*>S5Ma(JK{X;*#7sNA$H?)SN<=EanZ$?RV9f6_W{YX0p{m);dHKrXhB=wi6@?Bt7H=gnYO3kSaUa{Hm&5j#p78D1Fw@o0fog9SHwT;J>$S3N>gI<$4A%xC9Y>2M;>LkB^#>9BSWQl5~eal5=!ZnRlGytKcet@#!&w7mrR)rF14>SkfAQDbyH6XP&Xxs^olKJH;vBx5uyl`F^Kq57BV7-~KRi`&Gf$Dwkkm3pntXP`g!F_)@BS=4fCCxe78%-Le^w9*gIbR*0u>h$DygZ>+n*?D-xfB?Fq&=fIw<HGG7UKC+u2G6R*!*XmK)BfF4wuraEP(3;0HGLpUUT~al*O{gUxqlEE<AM5+W60+#a{RY%38gOk0e;A)1QPAO1x+jx@qJ09qT9nafUy*`m^>P^E3j~_ky0zWziV({1;wG^>4KbT}<>UBUjYqZ~hGM^We%lHNzK!gax(n3i`>deS)IW(A>lJi^6{j9=>M`0XJRt8pp|Es6+~m|(Z?`(;xlFzwZ(rN1v8PAm6aX{s&InZ+7OUiq<zkgbD9;74)-8DjLhr2*J(Z%4ALohrubfNFd(B>y)%rMJ5O3X=Iok`$4G0aQn@R5opL($cf!;E9vH!l@v6}5GHD1myby&+)mQ(mQVbEa{#;Qx5>YhPAsdGr&MFM>=IRsj`Qy1(kY^9r#C#IidgDB_X-0L7``nHv|tY+z-rp<0Su!L<MESLUGe2q^_ccnPQqW!RJ*L1m6<14i!ErM40U%fym_cedazGs=|S@$$(z*9Tnh<2{XGiUz`g)AxaR`uo9A${Oi4{F;AM24HCYY0l;B&8>MS=Pgky<Up?IHKts;8s2XyJV*X?NcyV$DCp>RrA~vm;r2i<u37`|2Zcm#LaspO?8+>{9bKxYLPTsaC%n}=Nd#4-PifrPI}jPzm&?`X$K~H;rRk*t<NxITy$=7)%~W+P{RJ`&GA+S!1QTo=$T=4+fx#cwQs=?&s6VE3y`z%3#?Dh7^*RkkQjZEAFECr1cuj}#t=t8uDTOytgL^b44Bpxd-cpmpQ9NX4vjeUD)*)Hb1aOAcaVhi*MJ0rqhMR_^hn|MD+nnqq@h6WI=OTKw$dF3c+<kqz53$|^Uq5J8mbAFtk{$8qY&P-EXnmTaFC|gt;@u$Hq_0KiIvB7P3!wP^B=`G;g11wEs8Q5D#GU{9xZF`U+f}kh;r%QIc90yA1XD+C=!pUTK<*znx#%{Bs{i`nLs-p(T0n@jnXAda@;Ic<M&DhSjSn7zPPjB6jjRPrt}T-+=XlEurKQf>G{YkTMB<+n)Bux^CY23HP{#dFY`ehI^NpSASSvFE}~rcxA+xcuNuyf0eqDJ`f<<<44|bQBw=J5wF3a>1k3=)0LK7y)F$6WHmTkup_PgteHlqTa>sreUgia=dLU_pBFZ59G8NKGo1qJsh<l9$qD@AEGLkSfVx~zvRZ7x^kHz!*Gg)d30k%VE6w0K^h4O<$BASt3gcRBcItY+pC`pHypz<5!Riq#_lFck>Ej%IitbLrudLs)tM&i%%#=!ANA9id4zv~+vqljuOisk00=m-jZsuFJhfzqfcOll%iQfY#a0$>w@W`1x(u~ya9iejOoj=ySX8>YH(0?EVv@E3U`h5GdDfKo}64L6}O6FNzGJS;yoTPO0`gjKzw2&+_{MP9<16XfG=Tpu$fLxLts%7{|cGo3jP@^%>8C!4$ENC-OlLP4sR=|uk6<{%7943&_3yd2po8dl@O2q)%eQ>|KgbwYAbnP#&U{OjjvmBi%0F`GPMavL)PJc4Mrp?h2#qf<m9V++?X?KO_90P{485(&@bf~Tg6Lz2e+XRo6IOp$r5e>~4;Q?XwrGim2MYeL~>biUI(p`&24W)Md+EY&Qh;Xk)iGWKwlZ)PDZO-l&Xi%v3=sq=8D5i!a<Z%7#}cL@=ykS3=|XijxW9)2aEj*6)Cm~uWWaYbBESbJ;48_yVq)a{jrcmj6I_J8$!K?fzLDjGLChkbD-$|u)Q4P|$bMug^<meeB)R_jGYqwN1QjOg2x6eV{?$RuZU1(`t@mtFz|I~R*MtHy+;93hQGGR54ZJ5HBP!()+@o-{-abKIzQ6Nlk;Xj4#OvX|;dUWd_6N}E}N$mxha<Y+2K#f&Ati6JJpNd-j1cNQNKs&!mU*nXy>-Ae?~%ql5J8m~@bRB1!L0`Hqp)lkNV(8^+tJE>q<a-_OHC2J(dpmS1^YlbDim^z^sUG9ibx=ob4DPlPm9oJjVSJCCM`;2cgC{guT9lCUg<J$l?v;t@W;uS{Y;ury?ZawKzYM4y1UPyY+vWHgSB3`^^5iDzZ+Ke(CujTi{nMsi`;5`UDOTw(P*JBifNH4CN%IXqkW=ksed;yN*<XK#4{&N|jxkgI#$o%1VLcj`Whm)w|$3ye!bAk{IDhrCGGuo<`ode?#1CziKsbEY=<D85r$*>t9f1~fv3+#tJtYMRp#AwR!udH5>2!iHI`)N`r!2~o!f^)Cl&BOme7%((%+iTxpa;}r%meDKLZ?ni{9rkY9Y@oN;C0q_%Ghh?MZ{&!G%73CS%B-U@^&(BDJc=z4V(<Z2-*!oJ#52ZYwcqq#iC@H!+D<-r)5=LSzpLmH+f*!OycFhP5`OW-D^{C)3-lnsUn(mSSemK<2Vp8*E-JoDUi8uCO2FQM?z8IJ6mHnX0?X^xkzs@SVOE|b8)X`DEbO5W0S|cAzYdI(T<A?IT}86diN5Q{^N&CqTHv1rj!4xz&Ln=`8Gr;W5yr3gf5_HU?iil?`DrvqLlq?RLjU-<3DvxU8jzE%cRj;N>AM&S+*EGDTP3#U3>N}bBG_h$`yg@1<pM>o3lKcE`vcQJs#AOPixiuJFtmoQ(i}06F*jy0-#JuQt7SyFH_0@8|G>WBHsoWyt)(X-Xc9=y=el|)UEd#~A=}~}nvOjb(8@rjBmzA$9e4MM1+_&$%vJ>@J+;@%VmRY_$o%7gW{>-gY7^Wrsug>2Xl{6#L$h{o%IjpxvwVp&P#=#U<>Etnqme-)36l1)h>5wpn+UY?0((myf-wnrb36`P><3uC0#Klptz*?6<x&?G3AIcqWgQ2l-BXU~s#vii8twWN|8;}N0$iL$qFlF9KMVfZYIV@eksO4eY1fBBoX&*cTpw@n+L`jq#lNf59L;f-{hotc*~$Rw`datj)&tRC>jgJB(A25q1>SRL{Tmnw|BGIaS>;IN?nZNK^Uw-&zKar2y<I~zqhdK>gkKey(0Kb0g(}NebwiS%`IbABX(|ngMZlQaA;H+kN0Ky<%_7Q=x@It9%C07Vt#Nv^6+9UF%DaRVMoJSqATjdb7gnU2Nu|Q3U)KsO2FTZBeWt}mE@O|eZ6xvDd0G$RNt{-{4<eV1PlvlL5CIc!JWS&eNDBli&cO_=ybxHgYpJ^>7M=_gu6-Yxi}gmibTxs4+HCy>zckGAg_QHDhXryl3NVt+CX($g!1g9sjLmulte^h?ohY=uEDfH0IZ6hu9oigC87nrT%}0bbrgK+KYz9p^PpZn9Ni_~5&1Wf*5I8|n47M7BJqiZN<)^T13pJ92;1hT_AZdMbwuT(6fVD=5eXyJoQ~TwOUjWSrg445H*5(86ToL7baV`%e^b@g=#`6nOm}E5~UPA9u-_gEtk={RZXg@%)2MS*tS7@qz`A^|FDe#O)GpMUin=jtKT}emLk_cASV}Vus%_vAGS-o3IBS)b$HTk^F*-dscglwDJx*yVT8`8H*%>VSkMPGk=6kF7vY!yY*R{h*5))3l?-n&Gs>EY3PU8kpZ1ZF+wI$f4-To+3e`lthkCeav#hvw3Pny3@5vD=aRltcN-s+;>(5SkZ-0uq7#l!4bLi)R&NG6OAHU`7DWgM5}k3t()6Qx$QjTCj%;)8Ikn9z4snav=o*d!9{;IG45iVwo*_aCOzx%v5c=9X&Mz1!V9WGv7|c@<pAMt1S4SxEZFB`W^|!6e}W=hUv_kadGem8K3L;d6HoMjpZTHrT}Xj%1xq-L%MkH2y+?z5JnpEd&PgiRsLMx)MSd2N8p+(?rAEY-hpTp_kChT+v5gUd-a)X@JcG{f}9OLSWU9B-(8+<&$Vv<&RPY>Iay1=mttMc?OZQ1p29{JF+xZy{bm#P*!{JY;2&wOlGC>J*7bETcH^hcozf=)I(-LBUP%o7+42yx%;P9MkA~k1Ro?Ix#?{2&<i-`Lrm3H~z2dB;03pIpZ>`qzHj0FNO@j`2OKDaj=SOcFIrU2=G?ZRvu)<<j83vPwj@aq`h?e|!GE#@h(bd+@86{ez_g)-H5h(MXVH&M+v+(1}X67YdNHUsg!v3nCLTBQ71nh}|%?*ATU3lJx>Q{92`V)HG&huXtIrQImm`98Kk8u-D%hN4G9s}aH@DDtHv$#mbu)rcJPe9L^qpZXCLTR}`KJB=fk<Q)3wDSJdV-3;LEfi}~O3Ae>eN%DC28av(z5mTyjTgUc`yLMah)C%Ogvq$cri(-f^Q0RC-^7h1V4^XlOH%tyVPu1fz{zj)tHvX@l~_oBS+md?Sa^@5Y<>R?>EVthD8VZXP?5CXeeBq($ver1V^NVAE`-hJw=M|8-|L$VZa2nI!_pm<m=Lqftqms@`$T2Xl7CdDA%<^W$IEP<LBHW#LMt)gSD6p!JCh|i9cr)Jz2gST0B13td3j7S|INl4D%x;3ko{)U358;{YrviZ`4)6+2+kf{9KVfrH>yd^!bPQXl>s-qZCy=o|JxZMp%zhJ2YAsr=p6a+VZsL(E>8R%IVC=WgqluBxvCz+eW?1U08L*kb7?qw{XCLkSQst00q`2b{MQWk2LdhHtG`vy0hl0>c@aQ+l92Tma~RjE95&!~^V8FK!3(zsk5_Xh|Ff?+b9^c&7xklF&@jbon&wxEVcT}vmW?J=(-rtn3Ya&@3=d0k!gFV<E4bqET;R$CkZ_Pj6be~9c`;4Z3$d(I&LKxq8;7bnAmXxOjqEizVWuGs*n3MN0kPjE%~vuZ-#Htu6$JKWJvu=YEb~PzjC0T(MbYiFzO2(~S?V$>{+`;wzzlcSXeJ2DOy$;90${}mg~7vpUWKM0tK>$EBu8>K2iR2vG3B6cKvoQ?#O>Ts*ioucs7NgvdNtgX7yTPo0_ylALj-x@iBT2MLslT%tARTrcq4iEm$EIe=1??BNTUabER8Lr=hF|uFPdjk8m6oQNfhk4lgkXm(s1231%5x#rGmNM=J%_`5XnH<<sgSzyNMf798^O&7_SnY17L#=5BYnK>ML`0Y?RM~R`OR({g|J<oeeQlbs!=|P+_Ep$W9H2R||pa?@tZn-pYp|X676B20aR{{RH+b!H$o)knVoKTi=AO#5Z33NvgN5l=M3A<O1p^Ff!d_gu#8mvvXD!`VhP;l&+CoFXiZZqf~BR`#@%=$VaIT=r;je;voA~!LYWlV7}?N3wZJ`CWgYj8{=Z!+Xw(*qsJC$C_1jo865Va+#8CA6eYyW)2yH|7Jbl&qed`rJm3)LP~s}XZk?TIn@wsNDVUW=gXr*HPq9Ex9{_xS0c(+mhYeIj#JhgCQAHK-=vi)BtRjr!1TE_p7HxX7VYn@)0Ri0N{U5Hz3HFFv{`Q^<3aNT~-TxR+(gOI}HaZ+H(#9N6_#-^)@el7iQEVQUfUB?+faZ8*B9v;H`~s(9JdgmJNvOa3LyL83e&JUfJE;!@JY+y^C2+enTpH3}aQ4fMeFpqPTcz?=ETX(^d{6vO`^;;gH!oYjgLRQ|Lp;_)i>+VUqn(u>f(~CEMRr_G+XPsG4I3mMy1!dEMGziG9}tcMgX2wG)<k3}e#9!kDQ=$PA^bvMaHyVKI{Cf_(@1*ti;fT2zaFJ}36&YShL%jOcSQ^^G|<(v7yp3Ze8c6;=H)9Jea3QF995TbBFVrVD|={>;yG0)v(!;y%I;K_WR;2`?>I|{WV}ZCa<@@FmP+7Qf}ioSN~HTFitk6BPQTWSq+L^=5LaZtvKyIdIriQCB}G>l#JAl(SuKPpQWIfq(1<eVg1TgBZhgUxRWs%%QD%F-D)MRebB!a~lX7rEu*pO*SWx~B{wp69HRY1W$<TpUpgGz$?^hjH_$G~-ynaI#Y|lC~jKP`^SS}I<SxUxQ-|)*y?~F##{`&r?3TSb;`$E~4IBj$DFlN=yV9Rzk@(ja4PpU}#9T7ww;1qDQP=I$Le06Jl1i%|V1(UMSQ~D#`rb0-KGw82-0*OU-f*gKQoDoSx?dCe7E-x_ilMRmPHjb4Mho8$Mx$CA@NwbewTlXvU20?$;f^m~1jUp7;))U%S+FYR({>_zrf5B`3^=|<p@zH5wAsKZF%ZU7d%vr9nF!`VW>-C#U>dVa5c;trT=7Xts@U>?(*zio@f0MQ4O+Yl=^=^@%@P2j~AH|U6JvhTCr5@gxZa-A5!~_fP_2*aglNYAoXW-Y46bg|!v5)dveiZwWMV`3jc?bo*{?`4uc;t(!HD0oj=`;ZM`l5~`8AR7J1W8FHO$K%F*2F|s?4P~$X=hNS*x*1E7IjJt>g<ovD1mU^UUC&M`Ue3!K3%~U@+iH&Pr_l2bzhiA(A?(l&I*6UCoWeN=y1xn_-+)>%^E(cI|b^4e7Lye!EsH0Ad4S0c8rZ?d=y+{>1vrO7Ece&!MX^)@nz<ThwR+EgjQov=ZKO7!N>AiRLkH+x0mk+8GulMeZSFJ7%r{ZCA9|Wn^{>bbHPD1yk+j9xN!P1C!Y9=lG#6OAUX|O*997|D|02_obp~Ts|TLWYyBrSHduiSHY2ndwf8z3q{wsdWx!NG&4UANT!)%V0o1OBw2C;C`F2F2D~bo?ciQ|ty37}mJgB*4L2QuJk}g&7?b{po_gEoNAmMKc608TE(i^)uo_Y1}2FzgtGuMN+p*TnsAvZj1Xe6iX$yJ7ksf}lH77%|pmnZ*9pa#V|cmZf6WH;8u9||2IL-(NvK#e2|w5b>qA}A`l7@Zxlz}jG)D2GGlRd4HdISN}!dJO0ByUbR*xv{rsd^;+l)Tp8yp<mroP)dOPhKa$~@!=G&-BMZ$QBP2(y9vMdeR;~nfL#<Q#T(RcyQ@x<<oU!8f>JFs_;9%nCVwJAe}WtfBZGq2J5h}$pV+c@s(i(F2{O0`Isq_i<PT~dfP>un&k#LX0wrYzV&;B3OqEkZDJgrI#gVE5KK2<mq*hQn%KuBe4EUJu{3%fe)gTAX9V1KgzznbLs^z*pHwP3k!$Cs(OO&EZ2Ze$A|NbVlGW?M%*5s>Nw?Y7C^p>d8L@{^gSbIRedmBqn{PxI|@i4eS%Cb@eE~aFASA9P%geL1mKbQT2S2fQ1^pFK7mrIbw_$FN$<1DF;{S6mOb@<G_%?dnzvt7wb&|H-=`!&1S<NB7Ky5j)m;dh;J9FW2?UI^SUr>BJ#5=Z`&7a=w#PZPbK4ALH)%y`@k`SszU+?lY3Cy9>GF6$P0YI3q=%Cb%ygoLZV8op>?c=ODJHRj-S6&?X>90I!ZY%N64OlZgrgcieC2tqJ2bAS#;G{#cyqeR~T`)7or4r2(TR$)4pGtZ-9JRZM_b$A<#6T3xrcbB&0%2y^Z5Ael<)H?|K0<Z$40-O0<#pCbWZ+yb7l~#nCtRno03lwj<$tXC)#?D8jB*%4_$zdiM6hOGIeNa_)@uhUWwzN)l!n2X7U^b!x+Gl0TVJUd&Q~#Ww803U&lgq+$l4RlXNF<O+Gicy2K^z<=08q^LwDYqv0(X=h769?kAcAZL6WCirM}w^=Ntz8FAP&}R1ulRB7(fFJh-7>-?ws!9(Z*8S2Miz&&^B;XKXXdf$t0DWS8gJ@5|i6X$&uWJ&CcXZ?sDux9BZPZlZlmD%b6wYkz~1UYn`%0C+(B2`vF1%ab)YBu8!!v83N(~gH5f?6;~LD^>lHqdDjMn1BC|^4Bw0It=dkA_EfJ#0|^lF<;aMxSBC@$94J^vqmkjS6(4u+{Qv*gy*V9>cbsGS>oh>Bo+Ky%X*@_k0C53B1PPZTTPey`W_X`$Ca7o}S88m4Myz!Pw*f<RL^SD#%s?}^5)e2%KrncS91=k?B%%TY0^(rGT1ycR5kMLm64WeRD`81X9KZmX;9FO3aHs4L0RxDHgst_4Jw=gKzy(NzmGGW?x(*pPKzN|gpn<{dl_uX?$`)e)f&ye-$GGZgN`M4uM^(ZRl&=GV1ql&+-^xeyl^bwSH2(jsTo5&{0ihEi-g{0wXZ#dtI+=!gGXP;LaKJ<3fwUb5*dUWigMD)a8V}KQX9O6Kad0mJBoPe>n>{dra7P7=3`8KJk%5jG=?IVq)&FNWwXBCBLX;JlTInD=&TQ1Y@76bx;p4L5(A&x9j*52l&e+;pA$y)MKp>=Q@zs891PKxn8-fZB&+65=M*6~$(&3rt=+?MEG5<LD2DNl6)>H}1*iL$1UGddh@(U|=EW%iUdb&{M9GcAD`G03MdJ5ji%@vP%<*7yiV-Hl&fd@3;0TRH#LqtO&f&>X5)O&9RK0pBrNI-%FjSCMGAlGUf4O%Mz8Uk>@1th=#3Xq1hsj77CjkLx1>Z#sb@s{$vQq4Q(30FyPyQ3)I6T=9_YcuLhqu0$k95AX=?@3Lj%r5JtQtv9SgeS&Qrk=6H8-0wTtYq$IEH~$xI~9^gq2qP6g&?-n<e5CCm<N=mjxtnBg;O<JhK!2_^ZK6IB$hr#W?>$$Ucp!ov{YJ(qh|}_##60S+KA#xU)q<@;ugI)1I!ZMHUL^xvAjC1{PonK)47k#aWy~WmS{&)?sd;j(1?~f>W5zrF~Sd|Krnldjgp#;h&{*xy|}T{BB6azQj3C+<^9HIMlo+tqRcFWalA0X{}0N<45yk<hts7GN^ugoNz(_MRLMg2kxZPs;y0-EEQM@D<Md<}-9r1tc%i~S`vGCj)T=TVx)bJ$dGU*dl~7X^uee5=UaYsnEaS0q!C$t7vqL*wdSBF(g_XS0&MSFCT<0C-dTj^8`!C$$6KlSRh11KzD;CYK3LhyDIvgM@e8v`D9P_g?k|X$XeWza>r_MOS_hbWNxaq5&Z$z_1XMRxPcdoT@>sZs$IiHeG=gtlVk2dqaRy&k8J^n`sZECyv{Ljk<I^1E*n99AWjZwmt$~@t+Fm%h8K0QtJAszbkY00>4?!&4cYl-8`j-y@Qab)B;@*fDn2<og`h~pgIEGNI)F)Ekp*-7n+5(ZSYw%^$**l{==cOfH$my2(Q@~!8c<R6@5b`s|_#x0)TCe`qS5Dhe!Y4I>BShdw|8>O2@ami-EbR5-fvD+f-SRD&;$}%;jESP0kmizQdZr;>r*F}3#TJ+8nl^v_&ILC3QT~5(9S%d|cRhLJ#@lSw6h@ciMtJ73U3Dfx)ega<HxLM_K3PsuQBEtDt)|(UqRo#<Z1$>tEfK*HD<mSe=PHt#NF_Ux5!*C%IxfB}aVJr#6U_8Sk7>ehwjYUOvnDh)2U4>@>FzdbFM?PKC%_pHUjc2uH=z?+qxurW_$QU^cVryd*!5Z?&ACD8p7b*XsL}{zO8C#rXglUYJPBO9*ZVYR5t$ff<FGertr>6UtW|F4;XfYM1I<@F!tKrDbho!9CkqQb;Tkxp(`8;{Y48yzWds16qM5~29os&$fVdi8)iSkKF`i-t9t-Tnlgtqo!wh{Fg;{$y^GTIt97!UDwEG2xBzQ2FQ`%S*nrHLkL$@<lkjWm5RgVKeboNSia_&{9gBX-zNcq8;3MT+(f=-GA<JA9i5n0W$#l>o1PL@kwJ1A><5gTuj;(%|0`rLs-r6?&(sb8%wQj48G4e6AfCGRlN{!kH~4<%C|r;WIcOrg(CkZ7EDdBY$;6_Pu7}(itHJ0zBQ6-BZ9pc!9y15O$q}(DLo#Ih;Q}VZFbvSQ-+&6&92<cQ|>zmimsAzmPItqivT;hRel-_1t%yKVL0~u^i5A>mJM&CGyg%@$R`T<4x+}@bhUdQ5um|G_ae`<gu=qUOFF~my{^c=_jOYnlGxaGX8?%OfWW@J8c_g!B|8VyC^7=A}P<x^2Ij0rQEZMMwEX-BS&wgI-#RZY@uo!`m?5zq&ht1`4bKm!yu9$bBSDTiNZID4B6tzF2Lc|-idma91v*G=?;y(-g_+_yi&EXbEU^&GDl6}eD20h7bOelo8Y9Wyb}EmjB#Hou_SfWbk=IL4i~X>Et#fsOWlhRY{B+Kb=39IaWZGIs6%A8yw^tb&KNxs%~9S6Gk&?=EcLY(PfzJdNB@^!REBy}`~IPHuYF2dOkb4JWKJeaB^E4yHT}qw6qtioi)#%T;NugY{J*xBPTESUwWV5uQ-tZ1DV2ez8ly`gNHU@^V~=bd5(z5U1I&m}>X2|yU{=EoOvU7RaFryQ`ByBU(CA7hEZtax1{D*pFzlN1x)3^au9C6PpZF8k_fg*kt;=73*=)a2mjy3qRnKwj^2>6KU+`ud`_;54j*&f%>d-C4`0O#@n>>$azkuQ&!vKPoDP^UluRRoG_~Fm<I2`<6FjvN1YBPHi6WLon^44e86R{RhSl_Uad#X8Bz9BOcOjEXx2ZqOlqz)?2V_{YN+2!Ls<+jp)P_SA`P51FI2zuAD{lFSe`=<b74WA%l02h^}W!S+(d6tZK;NZ4)+-0*ebbo>P=7tASD`BR-FPE&#qL?oP<BbqniN5TjE|+U+5Y(>iEek$K@(mded7gibUvUn{J36VVs)9OW8gB$IVqm<g;#PxfXlQsKH{o=X$xY_FcN1v=-6Cqy(zLnRY&M!#o3}O@OA{@PtW=s<X&N9aF(?GGFG6YGTUgaw_d=J-{f~>}E|cSA*HsW{Mb1VWzH68iG8-K7EZ0o920{=XKo_V|+qONo%jD&x<gN$2rY0Ym%<X2zxe1>jlNWx1i+h9m$Hp~w#)?rjT5MJff)$(bS!`PD>*npYZQHh04m&6}g*_AV!n|BpMXkCvj4f)n^UJwc)wa1;zWGxa20M%7EDy9S%etm!sU*~@*lpxhMJ{qGh{GI%I&50m!dEq2yIS=d=QfyScCV{uH95<wEY~c*D%T{IC8?yOa?U@Nq_SQHGl`e%d;;fBF4r2@LJ-1(8!bF|?{5Uw)N=AXqF9A_h0V{n>nFX+6hDLqZs7r@8h?eyLvFfm!-?92Tt-1%_JFzw?aU6PMDdH2wyXJY=EgT1PUV_{mBw#;0e})?imc>6_GW3muc(c8q7m->?v$l`m)1IAY9+SzR{C5@S#6v<iqNGg%1rWYoRSpb444S0^fZh`vnGH7(?9?yB9l%<BB4AElQ5GX<iiWq$q@yl&@@Ryk{M+f7yu9u00BTi000seEJ1Te&z|J0V9H*hbH*mf2Vc^qms2^%E3Gh}TqDB+P50_Rd2&UVpXY5mR+-lk4`81TA4EH6R9DQ_=~b;ovVj?R?Jh|*C$pD*dLvl%7}FBCUN4U67xNbK5JL7jx3Sh5I?i8nYSvUO(iH}F_W8n*tD_t&uvB<N+Vfark5%7Z4-yI0crwbK!pCnNZ9bWfs}PZ`%`Q~6A#~f+&qd*$%)&MqT`zHyIqRJrW$|JMcjHTR@tMe@6@CaG!s0zWQ@R0Lk=~)OY?pHxx#Qx1W66QVL`jAMTfH;31;x)wCG%P9D2&Cxcoj%DqRi}+6K!4V{^RjfWhE&PMICb^D39nb1SevxvT>X8+%0t+<Myu(7Q8#FODg#v;tc)%E)Al_W@cLI13!yl3X<aB*^5UoSE%a6ywhv|se3mZhgSSniiI6x=q-dZ1bM@;6&PxEjJ3p=V{XVN0agnbf2&v939U($M}H*H%y`%bv&hcb;v!HP$N{h=FR_45YiMeVpa}?;dK;+j+9(1wO{ryW&Yp(X4>=BDqVdfgS2X2XKP@&16z?ICgPSIXj}Rtf^(0-2fEU`fp-!W620tpXBrX9kqPz1L?Kl3K6aH)%B@{K-nZWmsdX*Q}dVN~d$B}nl-Ju=Gp|pq4{-1@F^LL;XVVDyOM&rA{>0`9`g)+F%8CNpmOGXE;$S4#)lCcdg`2x415D}7+HT@>0*sXCbp|h<nHO+>qhlknYoJo1l=K~kcSeXhj49bokiH>y_*8Qx6RR`oEB)dmZr-hQCO0Tp>ouwd_@%8k5>7^La#RZkDU0KXd{&*K4Dg=-$=fhis1h(Q<TjVc8aBwSYTu+3SuKlC6YqrG(t=k+qm96%MG-G3Gd^H(VkWGGW=-(1=<%2`WRBGb&`p|O6q|(Dy{NG5AF_zSGzvqDggTPaPBE1?dLiZ?aISM*BdvhSi0S5vxbgBp8Q6*>)#(ZeT_e@4xsVsFW@H$In2USI95=x{&s><UIfznCfp<(rFI@nUUZl2gUr%2D#z4{}BSd#L@j=M!!T<c()XM1PxXfTOZ81;nBxIBkrm|kWe;!g*KQ}S?|Xr1|_6jk4D*mV@ux};I<=TP_WOa+bmU}Xorf;k_ev7BooB7`AGj4-A_v<;3}u(&mHjwT1hL*TG}WMt|yUXSsfiTO2}#`!in2-9Z?zMmdf$IbC>*gAq~I1CvV;0Hk+=<Mh+(LG{ivNX-FN;6E2mWXppT)Lky!;cahyVz<wNl0uxeCaFgTr?(KyA~QRWb$?%VN49HHH%t3VK8HMlGldkHQg&OZ$w>arGhx(2t1@Vb0S^c!m|=KX{)4s^+c!PA;dUr0^!yb!Zj0!aIa4wo-Sfso`cp<u=av%q#BqOo?3dcY43JhAYPBDjWj;{l!E?K>*Hk6Cx~!s7W;#EZkn5SL2+JL12iH#8b9DDfy(!I#1ZK@$1{SuXMt+SAe-o~YQlWhw3UqH_JOsWagf|JFQ~v&$-%#R(%S+~d5dYa7h;+adT=1_0eGKWM^9<RfT#ywBpBpZEj0moD2%4+(xapMh+wX-k2=$*trWIYBk|%u2q&V6|I3Km{kh=D`QVX#W_VTWe;Mom8X4s)7}{2Rhe~WoQeg$0FfAd|cBRX%iomkW<wV<hjphLU#ovKP<UUNg8}<phJq6nY7rWp}(t8acN7r%CzvQb`<73A#eat5QX>&W?MuBmE$YsT5fXV&WjKwV;7Qnc-C67u?ZvasGVH14`^qC+lq>0ki9m|jKreYjcIi8HP>2ja^{c^HtqUN3o8(e;p$n)2BrDq)<cX1lenjCbUgUWS|dXsC|qr{Aah@c}SO_}(IYrO4?>F1N$C@H3n3JO>rAySr310R@P6QC&8;U`4a@Cf6#vW3I)Rie=trO7Dxz!>G;r8tu+^Jd)5%{e(6kg?(lnuS)u$rvx19xf&oNd(&wnE^46Jnd5`ch-~nY@2qy&2&V{-WofH*W-gEUFa-xAla#5r)Hx9F@_2?9z}Izuh=#ovh5w-wqdNwkQ%1jWeQAE*W^Vf)*ycoH65%j8m5d6DWC`x<p-H{0&)Y}y|K~6rdkocI0YlOcYsh4|6igef2bT_(>TMb$l=Nrsu3mT4)Jqsra(LPy4U3P$k-<S`E->*V2|z(LA8bsT(i4`p+idBc!G3MqpiJ4+m>%Tq)I1@CB0T7o)H7KT8>y8Gycr6q;OL37PglidVUcW5bl9HJ}fJbi%CgigTO_LEA9<k43Zz8dwaXY2>AsLA-{7%{)7R@xEr^+$8vv*H8Pt?okPf08XZ)esq|z99jsi=os6YKH{k7YruWTcpXSYH1&85A7Z`=vkFwbTCzJkgMSnMu3~oqtgueTbp){uI6!bp?Jh?g;v%5b3{!CV7-pUZFmNgHh%bGM5Y|T=hqZD?GnNUY^pe*rpZnk7}ZUs}@G{^0i8u3D@y6FmiHp%uQJWt>GNl7*cIqFFsXq=GB&B&9UG&yM5Z@Z~uBB%21(&esr+SfmBHk71e?T#PuEs0PZjO_J}VThyp_IXW?fer3$%|vS=5?#bxm<k<?;hhnx3>@xoGu<L2RbRIubrB%Lj;#pOiV67@^NFYv$`C!N&W&G^@j%4FeXuYEBT&LD=oiX0j`#7QDoyuc4rtf!7xb+fj^RK{VCs~mOelkGpE8uMXZ~n+h`*QOyN_0e3b<Z6=k>L>O#2fJg9u?{%trnoaGQ$iIKLY-UxK!nX`@<Xp?dH1!)T~-0MzIKtDOO5gEwgK*h42ipmcT7{xJpI3<8|ab4i2V*<KnI1T0wy+vjQc474jmwLsdK7wnBBy=b-Zil;WG#_R+92w2ho-;Z?1<0k-q)=|sY%j#4L-oAa<j;_Z8tDF6Ny99<D_!pM+730T5+`7@y5T6J<!xawld5BL^Nvx@3851Zl@PgEBC|ye`Zkqy%Fx<pG^6fzQn_m+bCV<&YSeTMpdDsSddH+NUlv*SYIVY1N)kzrV&)VQJ(G9D(cUF5!%J_#h+(2C01)ZSs5Asu^U9BsDY)U<&*Bv6&e{RL!v0-~9K=6h%0U*1NTc@D&092iEq=SH4P!KRd_48WZOv9ya=mt|vtQll_=$dFDx;M=w%%>mm9v2Fum$wq=&3z(9zWcoH9&(lMBkKytB;o37I8gg)qDWj3l@~iY4J{r#uTEPmD75q-(BUON3{SVM4VI!yI$(1Hx?R**UwW(>GfK9d-hHvw>A<Y}y*Kdr!kWtqSqUT_rn6)>a+I~-*BC=57bxl1MQ>vHVx5}}75e$f7uA_c8W<$|uBgLB-^;n{V$tvb$0zYm%J&G#MZPZ<{i#BM;v+|=6^AS%mx(b-XHlp^3DG`!Qup3$q;pMm*2_(c*mXyVFyq)OXX4#_L1hVt)NB0Cy4AYie&ofM3@}8Q5Wcbzz11uFl@wIAVS2kLyUb2h(|#2T3q@2)MzHgK$L{BafU^=mF{F@9o`4?iVrlP{R(eBL`^CFAU~cFHXe!HCLLDqXZucqH))6pyru6V<jvK}IcNV*FaDOBD@%rK2N~EUN<^HUeD}7dNi>~g_`1a+`!@dZ<kqkV}HaZUDhYDPNFM*BU6)w7O<S>rsD+}2ig6itXd&t3}bK?6cuy9;*fJc}a5>~F!D)yogx#q1*MfgS;0*Y?LgK48F!^`iTwB70`S9H><q*Rc0WX0Jx3Z><!U62hX0OyQ3DqS0rvxlejMj^}=L3KVAZ1mg^<B4-5hyup)QOesLt-Q4bv7KWvfUbqOis<C@SS&6gUv*BcIacPkpkgy*+!k5>+*S5zBO4qsE5iO17l>q?$|Qwe`ycNCPn|DiC5S(s2VU?68GBFR5ADRdKT1=619T7vVIlXew4=14j|atN2*Scb8qiok;_VbzglUT<39YFQI-e?|o)_`ixvei2G<Jwfz5+VHLPQBJ;|TIw%KY8H8_F&+!e4xr^m#^RFA21dV@cH>T~WaZk`#f5{KZ8qcR>4D@)?<h`;$}Kebz6!es-#05}pRH)9}ZeIFP|w_(yj_OoKtUr8!KBoJkCCWd3`}`4IJclV*<Az{d1#vOgmQ<^CaL_phz-qe%9s_Ih%Z&pE|Nek#`9;qkCvXo#FyON(AWLr9ni3>DwBZ|`34_I`pN_<|C3*aUNdIM~Xgp`w$xvLvzWK6)ZhFAIZ?uDAqA!}z3OO5=idq5KoXCQ!nTzmE0h=3uqi{MT@_;yVq&6dMvRCpLXktUGSuz;p+!u`3;}X^aGTpbp7J8!2e4r9s6TBtupmblykv`IIr})M96EUL!b{>P5II4Ae5un}Hr@MTAc+HnANmn*{VZvRM~6H&w`bOxgp8$YrX53UwGPJ_+RNyCG;Tz%yC$im!}?iJAq;bl;4^!=^Rt-h(^}qz!j#4esum+aMhC)XJHlcR~67I(^5ln%~@X7EQGs^!?@hd|O@4BYJ_AZuO=q=E1wB6`-~e-3WxAaaIwUfz{NCD&UJN_JlJBRs8^Dw2XZK%;lH_2Fz5!wc|3{=Tj~P5Y;3%PStpknS-J1;(c)jZR6elNAZ|25K`$bz%TDb9Rs3V4n(U0$e|;*@oixi-rCa8)O@z&ppnH4bU5#kK(eyWC;^|HgMAlyX$1AZ!Ft`F>vV*!zToAlMX~!?Pcj!x-UTUcY23ShS+By|j5XnaO)}R&0-*Mp!FG~PYzXq?q^G`kk<cpcjtP`1XubBbIq2_E--?jkq-ty4lPq47^kDqyPc3V6JRqp>mC-Kk8Pci&HnfS!`PVSLE<~xpui$w3P^V%6fQvLunlGfD+ep1>q1Yb)fIb`Z1lSZQYL9ihQ%hTMk_anyZ2KiZtGT+zd;+!9wwF%M+CE6KcL1qKZMZ$4qW>}r1B!Oh8N(v)Fo;K^n@iRu(>h3SNG6Am1`S8SbK(L8Qheh44rh~JcE44D_-S)|4B~dHW$re^psPa(PD)-sMdUpdaf`K(k`z@Qm=Z%_EIx5Zz1!r_3c@Ck?-pcIe3<$s&tW`t-^A7EHxg6`IIPe5DZF1)FxzF@l9Gd4!HUjhi*8*V+hZ3?njDHcRozu3If8g9=%gTBZ`gj-vvVYiX0!`4@u-inUyI#$Yqq7Mt1@tc93oQ#8m|}<?iO1ZdZWZh21hL%gU;}m!*3hagc>SVWhs#zzE_0D!#>Bt%v0pDl2+>`x8D1eiL+!1Bi5HGT5Bj^rfrq5pI_{Hhql0MW#tXvpdOlokj4Y|$X4UmRgrIFxdT2+wFv;R=aeH4<T#}A@J1>r6EJlXe>^4`bnDnNfdVJIV85)b8O4kX&`xZ!=<fR^0t_2Hja~?u*UKZKXR8@$G(i-Wkc~{e;B4(pkItkV?xH?l<%EWrgYu*GVpTqD0(xxGm71-03MltrZgK)@ckv_Z2mp*e2$^GT)2U(1CffTFztMw+RbznY8MDw?E-cUjhTUD+nYX=9skjQ_t>{UsO&8d#b9maQhlJy^U5azJpa46_LV#;gYC2l!ZWBb(5JLJ{tnr9@LTY@WPMDS{6BM<HWTl6<+j4Z;4Y9y%gkNo5cu$_J-lYMgg=(j4?wSw5tPN+Lj)Mi!Wz@699xT*^NsLy)0DqENy!i5MmyY&e%n1$xP`8CK98SoJL=<%%N=toLR0orb=QJvUM{@wYdFg0_i2ivlRS5t9hb;&pyPS6fKcGQ3A&q2WZ1R_=ofc!d_Njfd-<R`-F_+nZ{|(WButbmyz&f+XB6t?ig4Lk9O%>&D6H<PI!ks60FmoGn^}i0>V~}FfN02pGLi=YByRXDt9<58SCr~d_5<lR4#*Td0vPHi{5WrQu(N=c*%+~l|q>*x?RL-^9@M4F27pD+mSx$0m%!pvq01ByG)CbjjL;)xM_7BCsI^`V$x^e4nqAJbIP$N?$bDqGdDqou#L66|Tl2`CFYKsL?9ysaDSQ$QZFX*^rdW2RzwG+4;4<(NL^N0Bhw<Cffskw!u%<Tv#1%h)BFvPp{@MbH8Xm~qz?pWbf*qLnzEJFi6>^7|uXD&o>gf}RZ0%Wtt1BPGKin;LR*Ie@sm6M3l=tpMJGXq1hG*Nu^jbF*X=(uM<Um48$#|u0^s2KI}3dz!`#Ke)~pV|f`R<981Q}h(w>tfG+78+_q9R1ScpqWTZaz?<HrSJK8?L`P|=D-q`JbgNy*xXjbE66l!f}pP_mdt{|?N#TQV$H@fmE;&Y00I@x`PSUzisyby?K+;X5i7Z?RROHAc6r>*|Dpuvct9~yk@*@&dQYoVAyult+dkg3M}m&@)pP4YPtYdZt%i>Krf2bROx}t7-A`710Qf5@<mXtN+oB7QdkP0s1A+N<3EW_{p4M)vF!;aKI%OrfP((>t*zstHVfdCHL`39ft>}D=G*blvklK|5C&cygj_!qyUjzxPhr7yeHn|{-M?pZeDr)DF@76vNLhr8}*EdK;C_90f)twFMm{6toS?4fGoiJM;sg^*SWeD4A#FfWM_GKg1k>Q7-*xqVz^1|BdO^oR!Sph<!8lF*fDZzI?=a8h52G2w>%Irqd+ed7HFefH6-WAj0DIn1VKu*)V`J>-v6v|HKll`_tNN>|22VK>JddK=;wBc0b?dxXbglOyIw(ocPyPG<x(5Fl<tL~@8aBdw5r+|meWA5qHj7l$J_7B-EW-&CghOsDO3x?XIy3ziqVDo|{)<!p?SG#xSE}92jyu0%%P@BOi*^je7QoNM3FPA_cH$*~dWf5*O1;?1`2rn1G3p?#g#@q|2hWz{tG}s1<o5jC*C0j8Q5gLRCrRKkK#UKui4XMa>TgJvN;AlCPm)_E4D;x_+qQ>_m7xNj$^7*y50%udAsK?eKRi7M_n@+Xp$OpmRV6d4~idZtl><X>rCS%7K^xSf*0f(M^6PJxH#!`FlM?Rv9h4HC0OT0;rw8&Wfu_+w-RJ!B}E|Cc0tMqeep$j|57r8;Dg^i<071pz<3?7>W>-?}N7tzHm_6|7#d2VXGHzv=#9ZyrBUk#hs(F!NXlmdX}3difOoV&d|h`&35?2u7R`V46-1Sgc8pEi7Fx?N~3IO1`n<+l$0Bg5dN!!$60&Bq^uB?rWUVCC>Oz;-*7?}z_?^i;Pn)3hTHylvsnpCp5jXc5Tv5>@AxHvmXjT=%H*mb01~0Te67?b^WAl6Fh5zp~Yc%P9KqYvnyB?=++D^P2g<0c|w;j5~B7#MHYDmD5vvsz7h~0evgtBbgQy9x&8WUM-|GDnA{__y=67UwS|X3mCcbsS;T|jAC7iSb{??H}2+Qq1Ctgoo9kh0a?Cw$Mx3b(9ET3@cc%Jw_>5)1kx4I<%s3WeI#$>oi#(vgpRJQhVMH~w@7=?xQ(rwdh4M}TFk*!&n!sGbbSaCgvH#oVuyd$q;KR$e@ziUNF#*DpjilhU3{wK^LZBEh{Ptm3=4v)1)!#4lxYF?z-jxa%@u+#SJRS>X)KXlY^%GqDgzsL$UYgyZi0^fU>IUX-2l$&)*Nmrv&mGe)|YU4D*(lmxv9Iz%?`(lI>L1*b-=vmLouo-|8yH-(oYA_2t8mJpl~CcAea+z4CoF^<9{?q#2JluT@0rh<VHIaUcR(Otuosy@$fwR&`K$`G7N8(lq3Tb`oJ?>i-Hs=i7k}5a%N|&BQH;$ewD+3xxtHa%u}QeAyBO=IyQ3Pt0D3{<w}~jtXD&HQ5U&-4D3+0A6_5u!^p5FNnBCKSKM(k1{1lz5fR}fgZJC&F*a-r@K{`VIQKtXIXeKSuq1J7cLy%b3WG#AoOD3D_{T5Q_qEfrjbKn27(!nB;VXhjrM~i>aDzA=gw>)DmldB0NWBh@%Q755u=YX;B?gJmm;?*cy51pJxbeEC>}9ZL4Ig*Iy)Yyu%27~Nh4v{y#a$4q`1%EMgqvcSew&T8b<2EiF99XHIW32&Fhw#M{Ru@qAH*xG6EG;~m#ngJ$XM%$waUb4y&Sk<m~!Y4D_E~)k|Es977oiQgOjwtheKd9CS&5jnH=W%AzM`Gqhz-rrgg*c1>TSBs+p@un5T2?dha|F#OKCt<0Sw{XV+0vC3-5apHKt?UA!jcN$i8J`$URGn~silMZ@o$K)kMWfTAnC+Phg&Kx*rXUf3BRH5UTuWY+xWAOKg#I1w8h#F@&c(bAUlzd@SOC?d_*ap`GvhD0h)=Q?M+2_(=eRUcD5Qt^T13b19>{DrnV<QM?P8zQam5+*#4a|pAMvZsY%f>bO)<F*#m42PG#(F)lt^#UKrCzyibTS8D4cg}Q><Peyr2?r8;G{@7ox%q2!dZNCWW7-}sY`ruGB;R>b!fA(pVJn<WXaL-a&Jab%&N)KN>CL=sNo@f*Ir$AYNy@QQ9F{>)y5z1X;pIu!6g%IXGpTNH0}IYt^u>&D&jM+=%~S!wun1yg4tmEF9_qd^6ntB?Mp*GrbL57~G_N!-Ll*q`NXL*=z~TozHCFA1!xKaWErN5jSwNM-mTS-CHV}1}_-gCtKTRmu-(C?R2;hbT+rd>n_<7*`LCX(QM2{1@ThInv``R>B*GlT=SqNjHr)2{FWX9@~(T7R+;n|Ft;-^BEqxnIJazgiZQ1k#?zO8+o^JPZi!xFK6H@TPyT2_1Ur)>60qasKx;wJ|o0S*x!u9osV7aydWeZd9wP}EY0#$01OnBhCXWlBCSh2-DH01kaA+sMsPZn=?^RwzMJ53nzjCc#D63J|sSEs794R4Djya3-_liHFinV21^b9popJ2lv(Y@WIw|faq6neSzNW`(s(A1C2=N707p^l|LNPWmCiNTv=*VB6lxglanP{Bw>K-i6e}CGk~X{F4Ia?!z{+9=$hPlcB?PpwFP7!@`D#z3R^TKQ$}UR1GBy$=Am371A?v2iA(OlpL8d!xG1TD1TqS?vS}y@%HIQe1=PUy(&NvkVVw9SqFd0+yZch~j^~WU0{?NiCjZ8@qxs)Kv1GYhodBeS3=>SwkyGdz>_l4gfZDKa6%9%tPCY+MEmaZTe8L`IF7BU(G2k#>aQ$&71^cJ4CPcjMDUqR{{Up8fwujMJK?ZXvI;|cM=)|$pMo);kuN3DgX4qZpN}<$#qbl!^dLkK$#|g+NzYl(NQx{?QLt^<i7XU`0%e%W@=e@FSH!CM`ROy3{hY@4alE5;ryQ2#=YJ84ilt$opb_q~PjRXA}0S`-iqzDsDg*%jJh#QAWOrZyixEcQI4(tfMj%{u^LwIQ_a8(j<?FxIH4Oj@jgy6C|_mknH#$wZ)MOtQVh$s*UvLFB84d6yL5ah7hMZA@yDn`5aNScUw5p83s4vFr;QGgmVACV~`)vshK>>tEo*a0??r`LibC~OIws`oc<)u;R07h%h3Db+%M-a;i&R*u&L%F`)Wp8oqDjN7ROJ}eCvixNf`V{>x$$4WlHV{g--b-XYk)8uvJ!_0W2$YBf!msNzE+!$wCrzb|UXxsZ7g@6g$L8l8+TdO!v&6Jae%It^k2=*h=9xPEJXCsTpL*O{Hv#Pow5KuV8ymfM^v=HzWp%<`+_SQxVSd2+O3bRDb?$`i}DOuy{+_%uch#fLN%2|AdjSEMXpp0-)S`z`1Yu5lDGs->5I0P{&!8!>`RBN+hsiHz#%^B7+W%nHc5*iT9lW<s@uI74G&vb?@M=s*0YZas#``odxp;I+uiCig6Ys?sVwiSPBZ|bcaG4#@I^k~EqHm?4~5VJEzPG7dQqBu6E)W8=ML>mzc-_6hrCE(h_JwX?*iG2EQW7`9SiHE%`>AMp`V8&NspgU(|1i!49(4#9gP?=ePad|Eg4S3()t2kF-Knt_SD!Y+3Kt$rE;yOOVW%-A>M+=cgpE_rdKYG|%TaDx45ge)vJiPB^2)Y7C#?1;PHMmQwjeLb7nx)R|qS^~&ovQs>v_)x<VX())m}(efh)rG`NAZ92qJt3XeCMN*pqCDm_dGo~wq%{$#PG3WHub9$u&l}#%_XiTyf~RVKusYWeTdCGXT$@^(hG7Y(EXOW{}I=xZgJ?YCp;EO-iVqej4Zoqfs>71*b893@jQQ5wyigX{J+aQ=)t;wb*L+8hkhz&d|-^|HKJdowJa2Y3<;~KIEI{xv>U~&Eu<MTr_M<Dc9-;}{VTA*zkJzw*A4m+3@Og(tuR@`1qzCT2LWUD-@*8ne-hck^ymrDb>N?EGowR1SZ(}r`zP`lhVHP^kTNnG2@@a!p6I7?POOo){iIk}vk}0Xtc#4lqB8oEzZ8`6n-w9rZ02O35}sp0g~_67*pIhf+gM4DOUV7WZke>`v3v11Nnt5DrNS#W65l;OrgbvA9@l8^vw0$Y2?k83fG!rXb-?wF2#GrOQizDZiNP&uIZ=?g&P9A%^X4PfpkHcM;@drJZ(z|)>A0R0sXG`}MoGpFx(aM@-^ONP<GT;$Auq5K(5aE+0kzc%L>a01ACM_2LR?ioshjuCV>|EMsgoNgx^-d=aerhIR*9%0sMatVYZ9DIg{(_ZM&Np2EYb%*c7k!a!!$p*jeV5<ouZOv=0=((kzx4LI!ff?K2ZrK(HUlqbGl<l!cityZq8!a6C_U1Z&CUh?LOQl8g*+_2&kfc34H{003#F&TVhToK6>alDe-Tgcr0P*1;j2xOiLs(=I2RVa(am_2MATk;{BcohZgG@Ve`>gC^Kn06>=FejNEZSI-pYtAb5)1F&`T}GFKl=7Xwe+m=CSFE)HGZy{Hna?W1A)TK3-}(tcg{0lEl@U@T_i6}7v997_iJ486HQJM_$D?+0GwZ>s0)VbElxcu>(Ga)by08*muq98;^W5AvpqW$w#Sf(wD}N7U%TgT;G+h)3)}lSz&hfJ*`9VRFHeVVo0-KE?f5tt;W~+zdx;Bl3?c{VHWlL!<Hy{LnO$u_<ic7|RDWE`n7iD7QW9J<rb(RKTw;W$Xof;@Y<tbJG#1<>-x*_6&$?3*(Lm)b5isAWi?P)uBPQ1{%V04oksyURhrm<(-|AB=F%RBV`o5>fq2+3&c`X?b*DBvV)u8|HIGd&g6w|APSivSYB32@Z;PKO7%|!fIk!`ICtso0n{Dpg2@8#_9nGQM^EGDDVJ;V`-teX43!{a?Z`%=T^ych_^l{~z3SHvD8oCGXoDhnJO`uXW`COoxR2E*>P`p3e`c<W8wR#abW3>kYyPz>=^+P3dN&}4YTc9*lYKM0sO>Cj;gKrbn8upj;i&kYk_EY4Q&?J)F7vzHig+@AN$_D5QB-$p4!e+3E##~(dALN>8e4FTwmp&=ZIuq}L?#$@Vg4Y%INFOlFQH<QIh}N)356ls!TxOC^cx5VGB_4o+$VsvwrK8`i|hwp;;C_{Q1)DdBx{ZsD2X{w#4Vj4mpoYba!46~UZ}!tsRodtL6^2-R`v^FzyXN#heM2zRgWW>Z(*Ap=JDhtmR*393WhXYfU#hba};Pt_fBu%30C7Kp7dBQx5`h@X)caj7i`Zc4i2aRGKD!c9?feoSp-j(0Ca%@z(A^Z9}TuohUtfkW#Q;b^?tOBT0|fyB$qe*p!_h1a^{(3UWHU=A#rRfF%9Ii=1rQ|M$%Bt;Z4e9t#IxWmzo#&QmIy(>#rp@u4p16sNcckm8%3yGJ<FWY(4$VMFdetHm0WJ$ka;I<SP~0)H&JUuXvb6y2^R)8YCDe?Aw5uG3B2D`hyk(7uv3Ha3Us^+{n2Svjzjh<&}=J7axs=9Xl;Ule<&~P!*;CZ-2*q>b6uI{0%N09~CA|E6O39*ZYeBkz3^`xAEwvBlJ-UKu;Bx!v+|9s-ksG$9#EnTG<1D<cz5by53;)V>=V#=|>ayU;)9%a#yI`ml$&)d+>0h9;&X*m`RPyEY)98h2w7VDuX2Y<lybA<Ps&C7430kOj-bT3bEyIV}oct5>XB(3N3O4EI3?()9cKZhb+U|^YzKp-R8n%KS?%*iE^<W!^2zUW6NqA;R$EV*io1XNm5W9yE4Q!kdm&zx@Cui_3wv9+u&{zdjA)ur8}l9ZeKc}e2_ynhW_wi*VbL!=EuEc=K`yUZnV&;Cf{lZST8*@Nf8K>;e+iHQyBe{bc1J>R)Tg5bo`C1h>>U*!)r>``j{RXA2Nb!VH_w&oGvF<XoMn%mDsQ$wpt9A=c|3$P>Wnl9vx>BKd#qQ1ee)n&*h7BBZF*M=S{bboXBjWtj!TD9m|09u9*wkIgLSrTRjldjCwy)U19GRAm6}fdz+1gc-`(P!3p5}SiLF%0G~0*;V`fsfLs=Eq#7ps#!e~(O$kEy?&fdu=5UJx8@5P-7ngAexlwZCJO%hcGv&*w1`lM9j4VPk8Tz2Za-${rOb8`xIG+b%G@^`UZEe`5Tbfz)$j$hg@528E;z}^zC!o5pD*W*E1mp@VrGZ37({8?!P%T^kaj|>^CFkP2Cs|`a!z@L}mPa=EEl3I;9G>75Udt?iNtySdddzN+NP0-5NLEaY`NY-w_^UVWchC^rU!%WxBoY&(p{L0|dUwPc^%hIs<EWL8(HrCBW?|K!`*%iq&M&hv4t&prq-GztSMNX)Ik<O4WgICL9k+>bu%m2uqX(8^r4hm2GQIF*mUZ<obJkH!^p=o`4MVn}uv}T3dsd(R&fHvDy`E5)0?*tXno&BM2A1a+YfLmeo;EWTap*v-?0qJqwq;P+y0#&<sOdSd2qxWc&639~<()EThNM=#1prRgTNc?S!>g@XQo%pfng`~C+QG=}D^tudCjs?SQKlO@TJEt4=n}GJbu5p{1Cgzx-{Z}6nSu!b%#Izd<o_az^UP3%JDChBt^QCT1H2*vScmfMw!s<&*Xp<Bp*}5}nj>-hwZsM3NuyfaFR2AI_I~QxcF>5<qIklsLRV^(XO`V-)X}nB;+WaQ01OW&-w4B#TN0XAPrR?a?Z-R6qQn*frO-NP**pZv304qBI=`WnDl6-jM4|N3(C^F7;22T1DuvYPAPEtgDoMX}<eXaMm|@|tkm}lH8&Xl-nAG8Ff<uoqXtMI3$zjmSd|wuiXC5x370HH3<5KLz4`P?w;e8(8JmD}z0a|2m4v8=lF&E_Q)WodTic9Zhh><qTzg~SgpUF#Xm8YW0?2&GVfC_Zx6Zo3k^84CiD-EvnZS2sQvXMn{jooaXow*xuI76&}5^MZG;~VPc1=!nCBH!pJPK_uBqSuHaSQbap0RQASf+c3M13{|L8wKtFF^6;E9(B?k%Ez))_oMAS`ldH!gj$07T8>ph2azoX;S;0FG1R77%&b>Ro0@51PkGsWzBsmC;-zo1W)9LsA-8f<0V^3OL8(P22`?6oO>0(K2cimXewdQ4IcWi1mnW(`T1(&>-SN|0Gd+N+91&uzcmjLMy@7M=w!uX_eEu!7&sMg-6?94Wzk!}$u@j8co1Q|?%@%`l+DF_tf7y^(_A6KgaSWL3hw(9ckYYc`H(HZ|<&~R8fW6qV`byt<NsCA!y<o2)fq=oQ(_;OWfA6?YYMf3Bcuj{`cnb}>yd<G50ri^1_=j7!`x@5hy&0?F-LuW`0C$H*yj={u)wLd^D#*o+1yn4h7kyHahQ1Q0iK$U{>*3cH#j_3c<9KH4=OUrFsE0`WnTtS8ofzJ%C=t~{#GZY}=sr=i!=C6hkMX-$We_~V=b~s^?Yd&};~@m~!C-`ja?zTF9dNdo<UY%(D+o#B{|fRHw!#_I{={fl{|$TrG5B>thz~&oR5xsoR6Xnw#A*E$f_wlIrM$<yl-Lu_WXKcZb(}~d*;;DI0FHu&0q!DVSH+*b_goJd0@%2L>B-CR0M2%0D|UZp8D<thb+D`wNbTVz;tdzTMM38KO0=*?11O0{20XxzSSruSr_;>wbPHohsK>q0>K{y`Z!&Dg%Pk@p=Q}$C*Xerws5a=31I5Iu_fxs~n#9GxR|bNz#Xc=sm&^&|*>zKW{OOy?FYa6$43S`CD>Dp<^HzlI7n>3TfwWnI1}ZOLDp4J^Xgf0E?$BXa%n(d`l|cJc{zT(>mg?5je8*@NhMyP}@S|{(0oc5OAhpoVgq%ta!i0eCnKAWD@`PPD7BJ3<I01)vrjHgPUd0Pzc3eAp0H7CxQk?14%Ql2-VN_{{d)#U_8a)pKEy<w4WTPTH(tKQc;(fR{Xu0nQ#D^WXK{sZ0#tg8yS7!$v{CsT?&6&F#jbKrkWsta+<$nJpgxyg1ma!gnaG;zOxv{mjql}jWq#72VGF4d3_*U65*2%Sp*3Lo?@@dAFqRQbilP{-PdxWTwyeZO80~v}nO~8-WbT?f;8hb6W9>mdqVKr0QXUt}1v77B%B6r|;(^y&UH9m&&poLk6^=2)4VkmHf*E)Cilnpo<SIY+dmSBvm07#XVGDG^1IrXMowzE>;x^Tztfy7D!7{1o{|7Qf;&>hSr(;-p^{yG#}Vzu&%zu*?6<gezP$o|?)_{(Z>FPPXKIB_DB9~7)$x}UoV_9{?HTk0xv0*QergC}oCgP~bNxeJ{Kl9mFibdg!vLHqWYzzOU^oQ`nWnE0tea|7!$G#kPnL)!`a?z6<gj*MS4TXJU%QjK!MXa%&zUDJVNWC`aLP>{d95x(#t08)f?=ce7Z1|;sp4K*MG#!<k5|9;F~Z%DLy#~ywWnj>0>=Ju2gR%UD>zo{}fUzTK+8{8j}6^y!~I}uQU3S9V)e9K&b1}l-kHX56!qz|~6sY>bfGudG4WdMf1{`@Wt)sdN{9iJ<N3wzINeezhr4FcB*($?*r=Yaz~MN{XGRa0W}CQ(~g7BRb{D_zh+R#O=x5deKUyw+)mNQ^6w09|uR&nBV<AMFa2={fWzE%}}{nxM=1D&n4zQMYt4VMGI=L4?CEH0ud^u7!>BBPn+n1bZW6m>33jErl=<j>=9gQkhm^?m$JerhRYa73#V6fYbO#oQ2tdh5SQgbl9jShe1csx&)ehCF%9i_gBgVz6EmJ?c2xqRr;6c-AZoc=itmq^7<R`|NTVl3WIaX+51gd+-zZdvRL|AT>ICiyL<@Rf_u4VayBV~1u4Xf{UF=I%QaLq70`?9%#Vx4C7<EyKvclkx8ZvjDlzuSq9t-w^~82kWYr;?E`Eo?pJhM8r?Btr2n7wqSTvq!CzJGoP0f*VG$4f|XKAP|8$PWdwxy`Jk9<5+bMxm60o#+?zmH0oMv>Vf5-m@U_z^;wD36h$3D`*6K|;IG-d{|&pw3E!4O0<wIV5abN&*o#OOJ00ib+5Pjk#VHpk<b(nOd|&TzQ=jJUd~a+<vN6G{~Oio(cQpB|3*}bef5FKgbnSqyM^e3>tL%oW7Afw!SJ$hvbKy;S;8_UEbC<Jr$<WQ<{JM!&k$tZOpF1CxEED;1GU0K!;xQr7RlIq0Ox@Wi~M-_i^DG@(UENbMTr2NxB8wH0?)`Uu~Lu?@Q+t{kQ~v1+EYz$q|rsg8~u-XX)=;j=+@x?fDr%(1(|U9~#>8b5YdurHjP@g51w<NRs)2>Ac@0v0@E>T2dolgneVx9*f6R3!$cM;k^cGh&V!_|07C(C9Sw*qE0DRp|Lc)Oh4%*q}~d>sAoXWckIb^&{@-MCT6_Z$^JSLc2^N(Qi+^;oR0kAcUZ&MwoCqMSh#2yIu-%2<+f3~%#BAN1Z&w|zfOYu)Y~!&nA+imU`7|nTnejzfdHN$_w){iR~ALzZ&Oqkn+c6Eq?@JhYXm3r`pcjr3KLhRTnL_4pIKbz^hlhYsE4)#a0sZ33~N{m41(_$i~&;l{nN|+>Hh$5N9X=v8+LU50BV=iZvr707gp1<qrKnnzli?(t&@DKN_;8#<uj<R$_f)2o{)NhP7u!QrF2>yCe>0?HrB9Pu_$h`U3JdLUm|zJvUy#z>FLcI6lj2>)>tum;FUTL{9^|8u{<tMLqOMzoWwA|;pS$<@=TGPK*9z}%}PEvkq;)XYgWmY6*WI#3$vp41lawoj{*k~q>Fh3X~`>=$IV)yYS;PH0q-Pnfrh;SCDOKEdNfYVRWS!TUx!fb6I2K(K}ebkCTYgz2V5g-$wCQZp+QkViS4C33okmm*?zXI;6W7mF6()`Vi^v#g-Hcbr4D)`!M+#z>psRpKSpJNRD5)hPeicCRSQ{EVca0Ai6bx(o9T9!r58m|nX{g^u`z(Q9gwEpt>&PlKzrUz#XQ}Si;?=Oaj?~gsZN6oFdmE91XcyITwR>^zTIL2HS)b}H@v}k5<+B~4i#b$vFys`#~+0{>3?p4lPsblkqvPf{ppy^q;<~_!6B0@EZwdLC5Q)5aBjS#iYn!QZ$(kUrTW*69+}GcPbDJ4qbrB<Vi<Bxn`9lp4oJ0*fg!td8d3v<YYjq@A~~JZ|IG+}H&0OaB%Nq5LtW-VAIT8TH>%{0ra`8b-u)5;@|Z?saN1XNf$!qQ<X|VrojT4@m_rv^8v>3<eQVbWHZjYES6mHL6MHoW)fPcPM^mL7ONlL+g~*T)h0<JDkS_6dq0LVw_K35x{lr0|bnhfP;J8M_1%$s5Pzg``){d@`u>TXeg3Ci!%X-3Pr8!aYA=?Z`yWPp}J_1IMrL%xN^Jt9`ND?*DQFHhhmry)Aw_|H!amgqk_)y$|IhF~Nf69MWQ&wjXvm-kK{r+j1=jvW6*!Bm&Z8NSA$m(a_d<l-|>%I6&CQX%-leF1DoUUeFmNuoDhe5Bf3=}sL#;hxOJ+;xOpqx*4pCSo>QvC)OBy`F%)<Xz@l?0rIJ|}xB^zjj_U}_%<#3Gz6vQ8;6b*UOOH+QOmj;I9G7zyZN4@pD@JNRQM3?O!{`Kw?*=Ks&5w7`By{cl$j8kX{Z3%FWiFFWnlQO+%tz+9oZt^I0v#~QBD5^;s_8u~3m8WEj8iQ#=A7!a`i1S9D<jAltLyZL%;0n1`bDPtTd%d>P#LJkdZ@jFfEX7BHC$&H+rK=Re)>;MGDLL+uhb=?&1MgbY;(J(mtE@#gOgW}BG9|NuIfL^;l2oTh8W!ENJO-M)IByx4ku*{5RGfXI@)1a}goQma`EYBQJlR@u=y#J&HNa4WtzC)|3|E#HQH`x%Sa8+5kOYcuxPrM|Agxzsh;klPY1O}`%<hb$1{@32fmbqRxEOh&d5tfX6zlk8GeWp={LYU?=dyYy>qr7e>-=D~f2ByLqW1cNWVjSu;{rZkcOu5Z7L*HsRx5QVHAM{(q5@oYtLe373VKTG?u4#?gX(;KIPho>7%xl*+Pmu;;H7V+aNvAabWczipnRC~vug|>4`X=NoFMYr7%KvyUA%&xp`~;~m6ogEvMR1!^i43aar5fSeNTKNX80$Brg^=Cgp8~S*Jp3{1giSz`yGs^51#Ifsdp<Cctx<+q=ByD}7y1yWiJuH~jzkz9r+>e^+eD2fxSC&R>ukI~ld)(Ac`wqoM%az1;*DF2^Chzd#qxVb)-xGkGTYR%Z2Tx496T%_S`U_*^f2lxBjL~6JLF{pJBCnJQQ^!V0p{~N6qOL>UsD?$I+%(7bP+mp;5RLwurGLti`T+hMk|<z7nfap2O)xeDLY^Z8li?35gjv!GARR06bBMJNIBXUSOVJVej384WE=(Fq7UR+dZ7bStLR1V*3UGpZMsKRc*<`g0QRpIpTI&5F%I!J$2c10{MER+8+>C|>z|EEA}RK|_n(`tp~^w_EKA#xXG`vx?o8wlh}#KRCtAdbBmSj8+h{@WQ?OIR4E?HShf-}<DI}$x6LFkiPeTUyQyI7WK`%Yi$tfcCQz-weeX&}M-CmIp-qIkaMgf1`loHP_i3u!$bkVUqGAf_HDrF~n4K^2Z<{6+@vsrQO+9avEd5oD&`zX!;<oL;|;Ipr_ZPqpiP>{0)y3xZUo>Sux=a1qI4FaapZ1#N^%>YcS(`Ewq?zO%sI1(_U{ax4m20^DW;)CFXJbmsYQ@FB4pEsd<Kks$~AT&0?Sc#P1kPh_VMXLEIBN4$kbT;t~ETu~H4;`yr4Y&*t|N6*sMHLxk_2BS{>4Xvh!M-FMq=cO)A4~vLCHJD+-T3w{Cm)GFQL{=~{EJ8PhDCAUqtVb-iFS^Q<?+88QQddImFF_sow8JD>*Kd0(mUk)pe^HA=V!*o#KCkfjptpCk)s>vT&Zro68HlW^Ip+b%hA++a`?2g9ADo;Z?Z3lyUyV!%^2RMu%Xf96P2Dg`t+3b!|sZWnPMFe-?<{Ewkf{f!t0ZOVJ$Y|8|UI(>Wc`f<?Ctv?1`P6ACljgb)ubUwV_q|h*B=xX}8KHI8p+4R5XkfHst}PR1ISCjJV*qR?u3r44mQ^Co4Bi%Gb_dM>z2{k>Ipve{ZLRN&>boaeG$@H6D%VdLk-SW&%y1YU&d<4H;LO5u2;l#V1;1zXZ9**(<0fj+{<?h3%1z1$|YpH+aCw^1Roi0BvcL0uP7$P4#Ousbk4NSCd|-W8A{Hpf>+|t(ww*SbAIH7Me9qBn4-&pho1L_w{6f*or?vVn|_W$ZzF0kBMmv){S`g1mg5@3nRncn2(*~pFC(&P{elzA99{`be4OrM0$>(e5(r_83Ky#U@0rWEU69ie^b+l*|!%xN_AT*vT})91CeEDWkp0piN!uT)qIodDhe2i0uXotyaLw(%HG`?e?x>02a`_G^|xE+iw+7X92!I76G7rOV7@~K0-~h}T$aa4es~7br4{0U^xBXcanZ2W$1cnp004s_T9^t9D=><nP6AA;MU7U;%d~Vl6c8PVhY>R2r>qW@5@3oT5=|*B?zbtoqf_p0#|tC^;_t1cC#SD#`*+{mHgfWIQ*O=~U9M}-+%WxJa&x}zYgf5fTV<W;I5n4@f7#O$MI_`t+vMebWaspCm+6VFp1az&ZS9)#HdcnI+}+qaP4;%#zB&74ZM(nazB0pYZfQeS#m8O5{7>JIPi1W-el}dW%W$(?V`jZss?NNvIJ2jc&v5-V)+32dgv3NdYBB@-F+2v(1yMB<!yAeGdS0yBrbnW3*;1dVxzs`pHCU-x86GAblMu>)jAI%`_Eb4DpUL3I(D(y%fZ7X50>}W>EF(3d0Mgqf(rGgiiQr>+GBPqUNeNWfp|W~w_TA4!U=bmKf`<eV5!C-VecyRmT~qaKZmoKATm7!C)BW2wK+p*Y%En^JbYp9RMmM3!7gP(NI^*2xMx+|$B@0o3J~Yd+F|`z{8Z9l!D9`j^1`|{nNRq_YYWJqqemt}IM8BDi$BX&1_&YMm)>>-0E47wt$Rj6DBcmfDp(CTg8mpQi@s7u;#kD*4wsrOor9d7Tm(wWIG8zB^fIKvr@m2%L3h{R59ztECW47LXYhZ|e#sbSt-F;^#dUKBXJ)7TK9k+jnRp)4H*SxVq_iwXvyAR#m7#C>oZnxcjH_kd|XCNn|%LCEKm!Uj5G$J5tNh%y4qG|d}7pqy%EyZ9ZWyOI?iiW1<r7Yb9k|dd|FQq<n(^8{R%QYq*Wh%X<QoS@Wna5MBVc0krFnKb`uvSkQ4Nof52&9@npAT+yVWSIKJ#f+`gVV-i`g}eYr8c9XYbn(^Wfm4QOvUH38v91r!Xl-GS{Q}7IO*W1(E^ZBAthaSmnUf~RVF2(la{3m4kWcuG>-xc{)RuF4+mzkNFoU)jl7YSQ6C?;K0cm$kekgLFdB_CkAerN(FF9?T8VJ5VINDnu+dU$G>x2Cs0Ym^2M`?gkzpS#j2-V31zIL93K(E{5DpE<F)6E{K%%&aL^vVR35mzTV?siyg+Y{f9ZLx(9@fB0OxSNk$;HG4hIn)k^p<pRK1vxjG!iteAR9}<l9<3??~@lbjVO3t(A<y}kAcxJgq_J0?H~|(s6)N$tNgEtyP(3UW;3?NniI^;uGus>t@&<%JT5y!-?-1)ANTR*)wU0u)y(A9=3rnrQ{Y76>vlr}=<{)(WRCpgMuO0hzq1)LowJH2AFcRo<pu82fqwDXF-2p?Y2cQP!<WNRZr+;d4;$N?O>;3CFpeA?>RPdRbE26)?48YVn;cFnnnchKx%6n`U|wy<%yAC2I&MtS)E^oiIULTyfcmqV`HR087#I&24~Q7L6c(4><@cZ`<Q!eG;<sr-gVgDCCOQ|MM0U_~v~8cAo-H#$i;9U65KK@&G`RR;SX^=!bVn=Fp`(Pwh5G?H784T}1q^g5Dkvs66%!Ji&Vq^w4uygXN?b5F5W!MWu@e%Gx^dFcl7-;LN#}xBqZlGQs{}$qz?m>3m{&kz1eLu@D3tL;Dui#r;wQ22U0|$<#RwjU<t2D{Fkpf4aFG%PB3M{7P(*+j_*?KK&<JScvDSzJ2P!L`$B^P+y%i6~=ORD9sWUg%Yk+fMf$o^C(b2s&Oe!`8+aZ%kq^1YrGHNqDjkJK0DRID_qAZ~3M!KMgrV)DJyG&0*Bs~!bh-ZXbB<X1Y02y&8kM$mi=ar0jP%M-LTnR)j7D~v-CPVTbhZMpwI;psXLY7h!JW57DYds+Zjiu%RdtlK(v5O3YWFVnrl?>ZhC~O0>p#WrDLMR|Q5S@jg=s+w?hXR6SViz3@2?@){5QqRl<kG?}LPFLHxfnf$lF5U)BV(_3jGsOFYBIxyK^ZZAE6Z6w6_(eYrLJztG8eD1U7C(LmbWn8fDP*Z4-V49Gv~p<IiR}eB%*Uu-67<}L1K9=iq~eXkOigI+B|UZ;5`gPf_UB{VI5Kj2_wmPB%{|cQVLPCuq-4J5|WJCOc{xRLh8W-2M!hn`&hd0B#{7*4uwDfiCQ0z&>MwRCA<w0gh(V3y%Es|LqTa_S)&E__mQ8Ch>4P#ZIEL<)1_=P{GgYwW$W|NC`GBQPlXZ#J`jzJXZiVjKF$_@x=jok8LOXZ88#pG@xdNs3bc_?R<gm7fCLh`)M({5s%5lRhlMhs3XhJBk>?p<40xD~PIf6MlaYtQfSg=LEg>P6kkEn$vB~mX)RJ1(#$(yY&5BA2NHM^Hm6f%kqOw#{Sc-+oM>DF<5)TctcR{7d$TW(PJ&h5W^cVhW)z(7iNit<Nx{QHCO%&FG3onyeHdZ5H9wZ0#K8O$3S|K%J;Q$gb3Bjyfy4b`;rU;OK173nP(sKEYx+w=>ma@!7`SeCQo=IoqQvCtbV`#@7!z4ZSM$eR`3q{zb*o5J!^-)VAA4-EVT^>yjJ6%uLQgzwwyZjPWa^fIbqRb|Bz{k^+teT!?q-2dOl@G9E>R=!5F%*rAh!Pc(*R>(}D-22+T`enF)<@)th+IB7Fdwr#N>U9*9w`kfYc*K0Odim>_z0o@V#iWhZZccBkj2;Ta;c?$U5Ei~d2{X5vzsDfbIWGe=;<6{-}J^!+qHDwuA98fxY`n1@~>RfhT07~bs3qT^~%QYwAZaSWlx8S$i6PwceA(ivprpZx=mJZtWDW9vU5#&)3s*B$L_`UwJVhyKYwe^U*FrXQ=Qenbw8O?QPuTp>-PUHw>i|$Zil-KalNT?E@#tM_xj)bv8lSMTWwqGZ`O9|7MphC@8V-Jb7a@+zW)vpe^tM^bF1jy`?~A2cbD5+sw=Oq@4Mdh_r-K==#FmNra9N|$%~onby+`?8+&vAMcsaU$965XvEeUbx^BE&voo<66B$#`f)her{<aR+m%q`M7hU7!bnJ|->2&!&-TAidbl2M3zwIukqc?ZR{odQHb$fQ3sfo@x=hEM~hRJT-@f$j9jkRUwC#p+y$JQ@L_oj|_-{Wx}4vywf4tCFmdu$d>Q#m$59%{x23v71Y?_S03cdyC5oOAcr=GA4_Zf508&fM16xo)q%Z?3j7Z#(;AH}uz4r=O3jjk)nUd$-@_n5m46j>D6fztI8V3}NUaWXbB*g{Eq<OP9&$#M6-y>V_^IMc8mz-iM`|e{*Njw*OVt{kv~tWcMA%_NB_o%xCyeWhvszmF3iPWo2s=j@w(hWVoNLrLQ|=?f%+YXSbvfVHu1Tf(*uDVhl4{PpxU=u}h74Hpf;i9IXbCf`y_QIuvSQFc=v%B5{}qs5Esey^II|03ZM(au^^QkcUJ<i8v0UJPkiYLktnf&x51*EEK756v80P7=wTT1ZIF_K!OAWpf~`WaT0s=e2S^j3YyvbrvhpYem4&Q`$Z(I6d_E&!>kj1nwMmfV8B{dWZH7QwrM{yFZXzxB7hz*KAat-cJ^MGfR>EPUk-FOTN7q&w0Q_%0Gr9z2EDFvFDLQLOqZ}^q;Rjwc+B?$dt$96Yz%@D6P$l7m!?sYs=k3g2Z2Cj*Ur6f*D_f58i^}qWVO0l1L$f(*60DhO9VFp<Pc0+?>tP;>A;MUbz6o@*DyI^?dDlJ+Gj$yLv(?^gx^GI=o?|Zr!dLm>?`47tG<B63AB_zE%?=j%Eg0dYWLHh_{Ks0Yv1SOCa7!}==*?C3Jb~{b{7QPKp^MrxljQFBaRk2Vo1yP!EbUgzpukOB|sW%k;GO1OdK9RX(@#TE&DZ*L@{_#qNfH(YSSRI|78m0jeri`^a4#qr>i{M7LW9X3MijeZaNTAvaN1uQA~TX@}rr{xSJJ$s0NryCSPF5GSE#5<5Q>KA1){`kbFye$*9hQ+a3+TsX!$8Xb&a?uz<pdA!R-1B(|U+ff>Bt6w>?V-yj49NO?>?mbsh@jZ59}4a`?NsjQg~ch#S7olM|Es5pnZM*bhNs~~z?mPKZNJ2h2OWL947hmLzO6b*%B*<M32uy6`+17QXKfKgMdZL+>9&b8Td!-|*3A{~?th!4I58d>1f;*nN7w}N^A>vn9Is)|i3!yc>-SWp9T3WUf0F@LEbX`w<feXE=ps07W*W*Qg)l_A~<V>O<0rsHI)2w@IKkaXC7fbh6#zl8LMaVjnT4LXt}G+F#|TRPY%-tYP1e02tt_G(c2qyp9CL9I%OC4OqPgkYQ~Me!g3vw^`y8+s&O=Q{53tcILsjoQ>%(&l;z;qM+6KC0(6KhS!bycHJ&8!U3K$dy#CUNRk;g(ew4@utb<OD`deh_A)(u#|@&tuzjXZT&<Nb4gnC|LB`t0_k&eG%s5PJ72X&**3d^2ThHb5Tq(?U%vFKmw_cpAK=;9go)+Z-ilrUfOS1IESxt;Y)Ma3t$vOJ7}pT4iJMwevZ+}1F!D4uvuja41uV?Bg4EGl8<u7Z%9T(8DAP^wrGHmedZ&Ps4hT&%33HF&N+SqGtOzJ-LYevuzKTi2Um(;C`g4_ov?9+P0i4HTupqDO42r)5iL4VJ!OXTQ9We#_)MbN~KVBdHrDJ}-9jrpdt~wm_a5ywK+#A)n5C`1^VWqjrOyo`9Wxe?`pg(_i@N~TR+yj~=Cl*?K()(HB_oTs8gFs(EcNQ2>MI;W|Zl%Sgo|bWLq&wg%cJld9+vW5rVe5dRn>5<NB#-*0gsOP)@Zu=aO3J3yX`u{(9}uWH4Y>&t(7`99+FLUFN)j;!MfTArefX}%j_hNV!K%<xb|z4~Qy(lml=%}%f|9+GEYm-5ss1;}VS`BFc*d5Z#@!bC1-ysnzD}sAhz(?>)5+N)$D$@GixofxD;|o>3(#9(qp6jPSm?Ne@auidN=ZQ1t>;ZA(=g@fZIN>B*Op9hZa?k5Nol}dlh~VuhxAEztQ8#m!JQ+^z7({$47EzLKk6hqaHU^w=Kt)?{2gDFrN1*l*FwTwztq_DdF7T=9QA4cLv4xdDQUyp@F7~R(M85kh0{fl_3iUZV1`<VdM>aA#UF5~XXX;KnNak0qg<L@*i`t?oc8#6{^c%<zySedXsc^V$dQ;QgWJ>77~07L0bB|vgbrEI4nK#4dxvh6lz9<ErBp2(h9tbgUs*%nQ>Zm5BdO@^-$t9{%aGvvk4Edg?#)Q7yF<$|R<^kZbc5-)#7hK{W|oQ9{Fuk9kq`<&L1LK>{dp(tWV0Kk3wsED#<P6hqiQfD;4HHZm$2xVQhsC$g1vxO5E3(PRT2bmx8sTaJ<CQy*h*0!vH4fyOQ)uEX5%(9tmqj(0*&;eh^wh*0_w>b4n$&wB(A0+WZS<XDZmINo5?%n7-1Qu9Bp7vKpAC(Bane)&rF)Qi=6L5CIoR-H}yZx?LUg0<w*b@v~b8^)b{_|_|lx6u^Omm|H)?knnf_OR~MeYFiWw+j>ZYJ&{S4+*;SIHfv%;QRB5Q#@(;$qg_VP-Mwnnj!r5x&u_H1G;WiyZNj*4|8~ZYABod0A;(15c`}s^@=Y!znN(smgXzk%6Q38{0oRg2$Cp2*-boXmbhnhLVxkdD@kChbc4JGIWgA_ir99qlkYy&n)j6}+?(3})3?3vX{GOp#K`0!kF#{CH+jM8u9IQ6v<p)ghS@sew#vL3+<Xp|`ZKt<HU0b9nKNL-33M?|g&PAqAdDt3wm?}n!=OUkn`K5a=2){FX?d^KvzGi+McYj-PR5Kr=Vk_pfTmN@AVmnP22s!;RL;VFplovlbL0!hFdMhC~>jxlP;f!x|P1FW}!pr%LZWnaJvH^VkvP;6NhyKq(wFHM4+E-?r^AZuTmwP+2rhw_cYUo9xsOtdh8u_MKP7>hDiA5^4S@TuergffA^E?{stqLkI+F!D;;%c2la<X@0CFeT*eMbC?EiDa8+8O7FQG#b@blYpqY{_vVgB+x1!9avAH#z}nPXcJ|=1-lkXfCqBKwJrXHS5MG1OSY0p)k4Xz(C}EoIPg~?`_Y-=f{fF`8HO>nIw8~4;h%Lp*#!NxY;$$8iLbD3vu+wnJK|?m-7->Ka%`_=$ASW4AexJdRL__?R5n|IdW=-JtZ?C%O8p4kDJ=8mXWt~*i-nZ=0fp?(=ySboQpT5aqZ?pcR*MDJIry)Ll*I-(_pTeDw84Q9`Zd>bB?Cfb*Gd_E-2v9Dt9L`x(uPOQIr{1??yoY1%tVkgw<Xyn?;3vh28U!UFwC%S1anS)C2<7B#Rr-_NirW{QAG|&HB2~qN9BLI?U$r|LdS04DX`oJZcun@pYI>h(1y=^PF_2cc(Dvqp-aJE>>J5?cve;4_Lvan+u0J@8Z<H<;&k+?g1WGss2_8QKZ)r3UOM@j!Z3V{C|C`PI`0y8gmDI^A-`$`<$M4~i4m+jmlXSA!l4fJ3N_|Y%3BbnA+8q6^}A?`#E&y^-{)J*2bo|lkOZa}afSGk7*3=FD0a2QvWsSJ4Pyp$BXoCs%|yQx!2c`)p@Jr}YU_-Utw9>W9kx72(c01MrBahi?R{yrf6~zlIOF@LXiAI3w|`o7wKx`H`4-X%#u|5LJGHYe>|5>khssyDv-fRnmif_fKvs#~7}w-~W9-Wa9<$8w94l<o{*@)Fr8}vPr5Q4uDq{MYx~zG6c?K@XBq!dg37X)Ib1+Z&;8v*`bZ?1e7}8@B@-NYpkyO;vRbxFuRh=<)6lUjp%Ogfw2DcQ9wG6Y-cs#DvwH7=a8m=@&k|L!IL^!}aeHhY!_9CLK_`V~ZTv8U^eV=+M*=<d@KXu`f6*_&}zT9&7D+Wr4$%y?DU{Dks!KbTMju-UgY$Bh6$~zF6?;nEh+;qhOzMEE|vWTFn0HZ>kEx2~3yCl;o;;llnHP@c#<T2IjL;yof49y*abdDY#V~M&C*G2n|Nc{~w;pMIg8y_L%LgZ-!W#9x+6@?3Rwv_a;0PWFCZ2iJ%eve{EC+V~8VQRl4EE!KqTnLLWw^VcVrR7IO<S^zxx5&<&SP8A8Azn>#laa*=W1Tinb9oJ2<`OgUacL^X4BuiJBE7H6p(mU&T?dhQ#Iyw<Bb!*tqRk%98O^VGe^Ama*al#*{v&|keg$)UzOEp;PMv7lPJ@XTHkbHfO)rGww6;TW)8@VLOZNPp@2RIkV^TorLhyq)DKf8Ek?F{QP3|+80pPtoH38ufGVm=*z)_VTareLpjDXRVY*3C+8PRB+e8|`kmG_b71$XT!4lrltIyqGL>vLikgw%h6sRj-e;a*H-19R>or;Nq9z_}`PZmn+ep;jqd2r~YqQ+}gwcCd@Wd3k+)nSBeyt6+nLr&=U6jZ_<9^tbYf%t#I-#k_*ekaqLQH~XToR9I6(Kbfyd5F}xgf$m4~&(i8p{PA^McXAyFai_GCR+d*7-;{vBgdIKPS3oJ|kY3^`79i(n?-fZKB3Sy@l+^{gjEwclFtrB{G8Nh^hwKw8Ha{+v0LVCjW~PeC31gSpCK8afi2Ui4z3RGnSp+P}gL|ok)Gx}N(%s=94T$Y<zFShd@Fl2m)`rc&yc=ifj9ndxL=_Td?bGRoao`fiu1#`_u4Ql;G{U1aT3!F18Ebi+BT5A<&JSF}xTxKy?Z<o*>nEK*=_$VY^-6glgw~!em3>H1f4tPTSgfCjPF@Ym>AqUv<k*6h!)7k60~;FBQv=IImqr7Sp>$3ub^(66o))@24~>fJtZo<m69ocZ#~y$<tpFyj=uIb5XR+BDw~s*QH9!=hT(7oaVnB`UO6zNWk3mzNRlYv;yOcwv!9Mk!dfE4zWy$WGn3A1{qi=H8s#<;GJhfnZP-6OC+okv-J!BaNyq;V%8x;Tv?dY!gakvjKfUPHWL-RyDQpq8Xa%@kypelad{%SjR>N}T)6iTvye;(AxoX<?t&&E(qK~Ca)qgM?+C?P*dkLpb`3|(h>V_cu`k}SklV@3s4kRYL~R**{T?U}unQT|%ogYbQC%Wr!GfVrq5n^xagRVrUmHZpN7^?dxR|M%}zdXc9SR4w8yXf3B|8<R{qOxVHSdE*|^Ha5rY*nGRFe{mM*kkA+f#iS-g3@6xxy<@3QeTk=YM0P_;V@6+1ly2w=y{JxmcckEgIvc{nPP9i{|B3nZ|D3y1Y$O}Zv&p|QD*FkiO(S>OGs3i-J3e!E@>m_~l9>uSQ3C><*5g{+d0?=V57&Wdh>Eu87CaGkm>7QrrKHs|L&7Z%1+R17r7dbUAwh9HEWoUFQ6f%))h0IA;EY3kYp15ef2m|dC?YSGEFUh7I!WB;kM2sMk}GLn5^I6^dqAo;LO+dA+pQ>eY(0bm2F_h%x8vL%Is_-6U{kv(=iXaX8({9<UtV%heP7*v!3!|7%}G?;9;X#YNLOkm#zb)q9z&I8qr0e75v9C;6%pd^<nr6zWRs&N!}vDA!cnazU>7$6Bwz_ZGxzJ$=lkINRyj|nm+b=gPl%f0wYwPNS-RKWFePvSgO|_C^2yC|K0-XNoshC>eRq$oNa1s4OeKA$;~lv&MBP3o8C;KFEgUlC#vYJf4q)I5=Z+QM@TCLo;^L|NpWmxO3WqxCpCbjH!cW&_+f`gw>gpL0Dh71kAWtIXR(nar@SDl~&5&yh^ydXjD@N%B1y(9rwMeM3VT3|S{-hqXtkUG1qxKMz?KKn)3BAESU!ci)>C_TB2`LuZ(A#YLIIvYwq&&>fzt38PfiU*Ll`Nx~q++mNjKBzcJm0*(BRD>nU6B398&O9`_O06~&2Y~A291dz@uHloSaxUZ@rby#h{Y|>reRT9rJ3|}Yb_ABKBLQxGf@LpMAA3O@<J+@(!M$e2S1U*_$3=~^d>i%Sv7(H^r;hakL9<6Eq3gU@C@*El`a@aMcR;-f3;6BABHxj>BkLMf=4W7hkO&dnBBb8y6*$Evl{Q6!6#zPJO}HynOp}XWR%%HMCXSl(B}L8kH)qS#>n`J^xo7dN&yw!@}eej0348lSCd1k;;Lnd;d<82J^osdY&KI~))AY-d;Ms8DH|_)fxMqkDQKu7wpY|9$pS*;0|d<BmB>@39E_6WQV8L8JR&oJFc&#-(tMxSV^|WuI869dciA&sh!>V)l1?slJb_~J<B3l`1BLY7B0*6HDC$~7`>2gxQwlK`Q{*l1?Q|lb1qgErzMfNW&@SDXatUbeOKl6ZQm*g3A6}f))HYr1A$%jstN|OFv*>l1AS)EGBeo$%Yg?B~K)6^YWN0NOBNYrJ#RvnQ&j;7SX9gj>EZowqPY*k;Wf<tl5uHZc%;pMGc?_JBr4Ff$^E|+${8BG2Zal9UekanH@7(&MChW(rJ!w!8MZpOkDtQ_sSFm<I7gC#S_p2F|e&^zq;sgYP7*u@aEe(;NT2CFDBfPOvHh2ti$rvDnvPdgr@-o{h%GKfN=$N&h{x#iZB<sriY^*HL2LlZRvq;o;5PXP6FQj%F_p=2(YQ1HSgF;A?;)IU?SD1vM@Gm`~-u2`qysj~D<osQZ(NghNiG3cyG(ifH#eO^VLdKMAekmVtcqPFkR%R5sy*iG~ma_ca4jqF|A;YYyi|sR<ibkXNS)g+s>1xcM2>MCF-B7%|kLyFC<YnSzFfaQ+Wv{cOrB}Y;+0RFEbI$u&!1YrB+KtNp5dcdMTs*}u%6J*pS8^&Qv^&+XD7AfDco-?BNhdSnDvyjptAZO26T^Fm^7gb{A}U$F?WTFoAX$!D7W$96^bL#pDKU3$bA?O!YQ-2KcQk(cpv27;T1SCpI$|t6qJ};4jI?ZaP{{!wk3%3<#FQ_WAOt}EuNg(xGCuZ60RlpNHSiK|azd7dJ%DFO=yzdK@x!=fyXeJ*pi#c85H_c}ancC6`z1{Vi8<|-r%d-TovUF{$&|}?eAm%aJ&S%5#^8TMK#Ps-;gVY2$y0wk36?*V3<mOrI_T4W%}&ocZQf-I?92&^4z)~)7bI{+iC!AhDWQ6UY$F2<rkLF)Lxa%ID%NhEdIZ{tigGB`Du<DTYEe<MG6VVzGbFJkpbk&eQ`BW^A4rllFw%hggUDy096mNd9*WZnu6#oeJi@gVh-7f>O#nIK2#bGs*=UD(G9{85a)~?1ar8$MVNtH#np48;qwPtV8@BKkmV`6ASJ|@{l$?GJ_y<#hFZ7%&xSGTYk=ZSOTg8GA9=LN$<pys84ZuYHr}d#n*HH%QM34Uu?V>U#EE9m>41#@hL13O59+7%~h2p_&Ov7#BVTuddS*KGH463YA<5)G!P-1k{2jITAvJv=83=~gp<E8t3SwOs32CKZACVE~N|3N3=fa2CkEw_*wz`JZ~1qJQt`Lis>{?g@$Wme69aKoA`HNF<97^*%D(5i$%w*DX~w4}egvL5Ic5kRgd0J>fOibj}_l>=%a@u8Wg!?&FrD-(5g6hJ{UQEP=gHJL47&u24A75;8aH4Tz|_|tKG{f=Us$Pqf^=t59l0C<(xboCaXw<jZ^1YLn}aT-_v;>a0sB^mjy0CdSmCSfild)I_|j0$i7&N+r_tAE{3O;@aKPVmmAFahvp6I4(AwW=eegPU(71_q3rK#Q<Mn#jZX|C(nV))LBmWRE6}(daBnJO0u~K)HF;MK1e)ZLHcQPoLZ~&1YpY&Yp7qCp>PTOc?MCs$m<-7%UABP=N?!x!Q{7Bm#oupg91!f60wWk}`MTC#7vbYf%Q9NR#5wcfiMCPI{CBuWF(j!Q@HVd}^Q;n%d9TQC#boGzb|BOmd2&8nYwT<fvwHioVCo^xKeLai9}tFowS*X6Gw@&BY}1IbdfTx*#0v*s310doVintb)<rgPITHH6+T=)#XmY$U=2SH#E`lSV*Spq*J;Da?+x7DNY_MlNUDXU*0ruj6beD=8Z(4UIj<aN2-f}<e6<|g=ZTWU!8E|jf?kQ=wPc4{Q`Xi614IU*yuZiN$r$tMMWo_;u^a6U6<vMZs5JjC^v97Q6)r=UC4Wq*4N=q7L!7XBTzB2ro&;7;l%X*1HXVp0)KA`k*%sh4;hPM1Fy%iQU#Gp8~CM=ovm1Oj}w7U2H(n}w)dF<h>6^zJUf|?zy2c4_!PN>8sPVcRm#1!Xr*oT)5|_x^^-3E`w{^oG~A_D4q$IE%5%6&Hv7^83e<9KALN4uj{3=?Ht4c7WYSONNh+N1{PR;E!_E?`&7N7hBPgk7QwD!#{ggO7FHe|3eh_yJ2;2cA2aO#SXi?X#OxJs9U1yL4fRT@awy(N%(&)^tD6LrKy0dzc?kieb>2t@9XScfuc*HZ^g3V(iCVEHYM#*Pf)^s*inMn<Nd^1I7aQR|0wiyHCx2fD$)dGIkNR72~i2#aea#|pbdSloWlO+Pg9qab0kuikAWy+3RoM0kcI#g2HRUdi2JN3em&igxjsq_#u1FfW&xXXKFK8$lnt_88nSx7P^MjO9S+1=&*3}0HBU~*{y-6SS@bS}~6AiiqkZ_%lltKYwk;>?n<`X$KusYxaY4yd!BV}-au(~=J$++S3XYCgkHlK2Ub)N0mPJon6eVcFlU%XK5OptqY+mz!1Jwhs{~acEi^Tpxm~eA#XBw<I{9J-&KUod-;GLlQuJF9`66rT|4fl?4v}V9e786(=7q#PsrYSa{X?a|b1U>IO+V`;veB)24wfg$RX+Z9)B)G$>(c3Lf>!OeCleZ{TsTJ4J_%{fHI-T8aV#WZRt2sBz|=C808wU3eIDcR`h_tw`A;<-4io5k3BBP|g21XP2zg&;s*A%+V8BknUz&jvH;YIqe8t7k>=<5V>7k?Fxo~1+s3%jtJRr?wTi<Q2$ZE*2e>?SdbI|ACf6Mk;^sUtY%OXJSYV(8No2gq&)N_60CBm-z94u6KQ=Gwi%5&z8)S5jjs6DM+~r*QjjCCOcdgbUKulJ6ZI^u;8y%x@wtYJ$XCdp&GS-%MhQQm3X4?_g%p#`E<od8vR7@^Wd{WYclRhPul>Z57DsK#TrO(->hj4Aee-?p+{dK*iOSf*<oxi@fxu^`VYzc%WoM<a-FxMscLM-P(EIUvyQGE=y0N<8(*RG7mQm{~Gn$bu>I_E>{%sdaoxg$#IKfK3voIOVN&bn>aHR;RC+Q5x3^L9|)0>g)Md5Ks7#g(*Eh%p|tTnow1wl~A!K?EH23QL{B$P|vtbB``omHzk%uBg8x9062Abvq59rejIJ*84KfzBkOq_{Xz2<9C63u5bEpox9)H0}R#54gqoaYT(N`TA+JR*eVK&_oYRwyj65CFyISBSDI*aNuitmF6H=mCS#;TQvSYOfY55#}Y`%-8^P_{-8hc)u<h>VgQR`deHt45m%e>(eAQG$XP^2Mn_8JNr_*&B+TNb(cdpisP%qRdoBIyRYQYB>3LslWP`+w@f)G`Jp0Q&fy74IXQ}s3e}Y!o#9Nj0Mq{LHQW6Y`AU!P=Y1Q3sv}vl1T2ghVBk6)HMoUw#ruUl+^$$4jn(>x74(-_}jS*1hnwWVgm$$bn76G{nBU{UXnuoL78`~wOwgNV#snDO=Je8^bb6Dt&o(W2cD?H@#Kx324V5Oulwi&}1e=!$KW7h2AaA5kU>uPos3yu-#b3<JUhYp9uS{e}0ns+2v42))c%r^4L-AXwS+j+Pq05R|YAn#0}tIq)jxb?z!;6|>X{D#J`U~hw@dJ;yds~lSPx)Cu&_j}~9{s=V}Z-mwM47X=<!+6#Dwl22t_u#aN3Is}m#+v<Nc`S?Lqo<21W}j>2BSsUG!Z*-kF-RZS!8B?HyeiWNsme)`<Do?Y0A>|!^ctkxfL$U_X%+ywjMPR6>HTN|BpCj!{Dea6M}}QY<7O$O26;-P*EZAl_^3Ia+|I_8Z^zU5#s&{RVsJTtA3<TBG#wZ*^Au=D9DFkt%Ykb(X9EFX(@S}jNe9Gz7mU*qCwm&rDnY%=OLTM-8c1WX2IAvW2bu-mN%5^_W@b<x$I~{Bm=1P_zUl~*WM_5aa9S7v2}%{zRX_P;jedo<&Lz9Ye+WCgiUehXK!Pl)kB11tZT`!;CbW_esPI;=dBEr6G2;tg-b3*GzA`AtGql-oRg?8nDAf-jwEi&;wCZ!4nd)~K?$vq8GZ-u4(&RI7A!of!-Q;Xkv$%@bO;+@IIlk@Mw#(>pRxfrHewwX{H)Z2KqoIHh5&WogU-`Q-8Sba(pC)MhOiy_$Nv_Q$5evi%%SuV%FY8Qo=zED0`-ha1<~cyr>m|_VXGnMrVEPYr$4GzF61Lwlm(`o;BKM7#E&|2#Ffk;L%)fwOu@8T5hoqR~!&mQAO!Ho8CK-NlT+^-)113^B%rPa3qj;4=h=rA-aHEyO2b@xNR*rPqnmi7H{ydJ-ZV#~$RS}5YQ7x4Cjo$^xQEt|M9M)!$J7h59H+R^7?A8j6svSoO0xRxbkv`&J$flW!O^n%OaS*~cJF8An?#O=J#zY%IV#T*6nAMa<HEhG-la&kG%~|F5(JoKVUn03p?Ef1|!XPf+_s?PPVKX&@51^NFj8De3rQU|~7{{H6dze$@r+1ILvgqvGWVnd*0N(dS{xzzY&iOHp)h<JnD7I~Mt8jf;O0m4WukB{5xdL=6hh~VfzjfB4aQGJo-$i^*H8!S?5dcasrM~Ayvx28;d{i0oMez<|X}4d-n)i9>*Bs_<S@2yR)|0`QN!u0U^T66fTGJ{*amLy5c>j1l2G_`DMzzcU`jJdJHnf(K|D?3u;W)rxdC6pyBzX?lu0664ivUX6{7ZkX3A{iVTLH9DXB7io`?Q!+EVfwUu4&E~(QeU5F=E+z5HB{4o*YgrUf5Os#Db|%JxXY(rpc)8xvK;%k1mRmdrIO!O`&|CwnN>)Mu$XQ&)g*M$_d#Q74~Ep+%{=5(&eXPr?W5y9<eQG*simHmgR62kydj#h`>JH-PD4MbUfBPs1gaMCZ|ihH70M{7>XH5;lufXAW?(W(R?*@u9cJwm@npZe@d%OzLIrThS?tzob9<co=sMaT^o0RacogIbgX}H2$3Wjf=YQHlGtJ_m82&Fx}eBBA}v??HX}5FZ4M#RTh6`C)e0}A>Gl<z2lm1aSgD6!>4CTPOdiHnKW4KYl{gdzfR03)gh|i`Y)&Q!jZsnnj4JJ;ZZ&r!`T5thebrBNb9R>TQ3AuM_lq=TWF0x#m6SIG66-1fps^6el<i<@2Q!^(r`aeoYK+^XXlBd-RKjPH6~HR+@0E{+0r!99NXw#gnN$XeMt2&jX(w?qP`sb8ZM1@rXBM4I;qg<5(M$zs!i?E3;k>ZWc+3pSIMAh|Oy(F&4?upyi$#3*R{}`~em^>!0+wI^JfB6RZ$e4sawFLnlSB?#@YUs7VenTl4_`x6nBC0RH+X6qyYw5PU2mReTCqw1>vfKTLeoOPoc)dBTJ+k4VygX11ZG!@V@Hg6oFwDe`yvNZpNnY9>>I5+fDCG8P-QRkG(jcDk8Di_kjf#aT^^-=o?e`8WItyb>Ec4*B^iIXZ|Qa$ypiGxP9KX~c_N<#4L-Htlc>`>ooDG5cBcHzukqeIJ|@D0^Vt9rGP0m(d%Yv9pNl*%;c}^t`X!n^QUBO)voXlf!`wkxFdlU<kZJn!%1^d-LGMU3ju(o<k{fGn(F2ahnXCPa<}ZMCG%bie3mUNqEq6T)rS|J8aU{=~S|!$hs)SaAD*wjkUt60|zBzc%LB%aNs~ID8RbVXM$6n$EHC1O<V2~G@Ct?Xa!f13?Y#GWeO23*~o^bV-#DKX{oHgTYbFN!*kc|N52n?Gw*3B;^J2&sq0xLuxE}Tfp9iYm7G04GB9Vxc@%x|1cl_tF6ysBL(^)LEux2!7W+e#;(Te+w*)`wHAe#T&^oWd~8jrutik8ZNvw5ZYn##xAT0zEQ|OV5(bpHazn=m!{D;XlqdphQ|y6i+7>NgOD$Ss`e_r^?s5#Tp_M!LViD6K2aYcr0irqWvOSL5T{`eq9n0(QC>pxIXW*C72^pHrzwd{1_Oaf>g{H2`BUNuTlvPKw7`aRCc>H$pKfcyPho-mEjY)H`fku?bAGb+~3%pb^;1ukgc^HctX2n=27zRMQC-I34gt<qu>x6(_Xwavc03W4V@*L5yq+P6G^>exeHHk#w`R;ev>W%qs8u{iA$x*WFCh+GHo1jsl#z1p?8VIs%T6fIU*Nm*-3gc*sw+?y=<9p3!EF|xq}WAAH>>&{!=4e<R?WoC_w5;6gn<*;Buzy*hJFsc)`Vtz%#K7M{Fh_2o)oP%f-Fg)JF)s_))znY?Qys^iuyO^55@J;>geFjyQV<j(muIn^I%Pz9hJ|XmU41uWNo+)<r+zBM;N%diWKD7!1^=b4Tz~-?Yl(bD%%~rp-JWMmkYPqUG|*I#q{#BTxhNkX4<+x2>7^-V0jrq2IC2PBx3Uk-Z(AuISwi8icsS4>+Y!JaK=}K9PRIFLj0;ZY~{^44dZg;HM=@Mf=7N_npz@k}JrH7Dc`kZ-N~vzPr@5qg!;-X)lnAV1D0>hdx?pz{SqPggpFJN8npSV7hr=VpcvfYB<qlY>_#KLAibVb8dQsNyCHG+C=xhH?zXwO(z1C29HEYXCfr$X{=zikV?b8M}>E5h99)L=N=}b;;Wbihjh`MDHzn%q8n_T@n=THdi=2i$wTZ4xQyb;cT8)fpRlZwXzFLMVIl?NTY+p|hiuz>=I{NS9VfaGmjzW5O%IFfiDesEfZ`oIct^AWg+lKOgJ8RenvUd)C458!Iiy(|I*rt1pMcfO3E4;nje`FO+^wZrD3z}CL^rj`qFEoX)f!5Tu<H?$otvEf$JF=R=x%ikX64t0kL`7+fQM$yJ#m1#UKN7t)E#)<`lBNIoQHh6fSAEDDKgKvoFZBHh7;YxqD$WFj(`@3q*EfwZl368KCmt$GftIITGsW>dUkWz1>$EblIDs>pX3*S(gf9cch+VibA~mc$4vEzXP;B4g7Dx3j&5DVjg#RfLGSs-k#xe)JO;UD#q3gY%fRXruETK_3n2BM!p5xAlm*urF6nkyF7Y-kF-1mF?nOAaOz>Y0E$2Xl`>N|$HK&Fy>ovn<E{_}$$YX8oc?3NL+0KT7*%Gk9^b#TXyJTa)iXPgQd*U8lV7bSA$<|=bHMWGxq^$8-GOH~hH4Y|oN>dCFWgIE;Ile76CX_2E!G*x^y=xLTIgglO{7U*>EhyiZJH>?f-2vp#_V%E|q)fawwDpSPAA`;OOydGdk%>o?8`So72IrF4$Wcshs}7)BCJ$X#$9d#Im7_?sW?n*^$O9LTcYhgCrPa&RuMNe-AMF}+;FV2WCRVJIGSex7Ghq1xU*|A4IzS{MDhX7Spp{@vlA8E+IuJ{#(Xjn#m?e~fDR`8`$&bAs!~RpDzO<u`5UU87Q593Kfd+rBj+G+GJbieg>-#u=Sf&VSXE9d?{=IxU#22*0E+g+1zL|56_-mj7=LXmJ0EGk3`Nk<5&<yB9&)#c;9FznE@0en*GrW#S%=g7LFwpF@-6~hQib$PFpNgF;dyBc(g0Rla84?f?MxTs{J(+8kecT!Kh1!#Fe$r&F(Yb6Y1xNDK5JCcDC*|SFcAf<TgytwT<C#2$w1cv%Fod^xux`!#hql-u0o~Cc7GR25fize8U_na9-v<V{BP;C_n%QsS^(n^L9Je;Vj}?#Bmb_j9qsXoNN~|OkF==hUQeS=UMpcqxu$ue+nqIyB<EOs=OAdq|ofPK7nl@3)g8%n{HCx<ixt{6c5oX17R-xFbyKeB5ROT1>=Eefv2^4_&*(COjC`9J=x7hlWs@WlkxWbk>d55z)C>Q?Va-FfgAIoM7_%tjUeXa^jCl?JO;eaS$(`pIN8MGQ335z8@vprO`Gez6|zOW(aY^~q9B6M9yaoQ8J$*L{aCzu9|{M!jZ#tj(MZBs9mMa5|}0x%uWb*#GY-s&%d>*Q4bw?L~6XN8%&#zV89#7`?dC%^uUs4RIOY#Ru4TC+3bqmY#Bxr&n0s_rr8<~6CUH~NJtTkk^YkONj&w%+or5mK03C`bePh{lPcU3(vcOUy=i5$Hrk*v2@~KD&fh6(`bGaKe^OjL8Zt@awGnoPNg{jtOaMD3}59j;5tXl*l#DD?1u*?bNooqxr+2Zv-;RPl{iFcHb91J?SDO?uu_+Ql;0s@jVULkmJlm{WlW~w(P<8!K%S!qX%6q>H0d<mn{|J1WA~K`?<K38dDkYRyUXr|L1wbzJYd_R^0KT4s10Uf&Epep*=l=GE7O^{ke8X!s}0+M^dZ<ke;k6_;mp!225SZ5rW)}iKrxi{I0*hE!bKWB&g)xa%r2YgTcJx)=|cZ3Dqe9Mp}_7TCOnVct7+HEkqV(3z&G@UR0tZe2`ATb^_vI$4?j{T!ipxCgGl{({kld-5=?*OAJ)_9xBkNcY@mb=GCPeB$&e#0PgBauJsS<zo8H%pa|%!QgA@QcG#O>mhtlu&Rg8v?001wX_$<Rx$`|Zj?RNY`ok{I?jdFNZSD820MiZlZssl85;~y7rqfd%i-*3hlnczS3UG@`WB&e_s1)aJKo8r-tfq!_3eU1;mWCy@rH83`__f$$d@AE1ye4a0&ciaj<HTQs-mp|m-7g<H!FYF3(V83iD}@th#R@_6GFP$cVse<wLksiFt4qu*@XIFJ)Vu&%lOCoQ57aQA8bCe|NF&f917#ySN8Gr-lkfl%QU;Ao*2>xHy$>6pOh>~0E4j3NsjMQL=iu1|Yyu&VFs}L-J>IB7|DlL9lI43Oqp7&uCuf983<dlU$3zQ0o0*QoUO!a43uh{QPd24~JYrA0Jzx`XbS@Iqt#5%=LPAFVck-u9v17We9&Q!>%}Q8#txa=|tG>pHkwG@h&mr!Hu4uy&z5Q~?#HL3Vh9oLeTNx6@N#4aS)TVTio^n$|?*#u7WD`ViXpteF6pMV1)=rk9k(#2bjW^;yib4o;bKfVr=+sPJ<?4u1kWi7RZnCkA#G0P`NKMskq6L)YW(6%^3M;+LS&t$>+XpA7b3m~7;;uom$5oW*NKNwMk%NywuT@9vg2IIf-DAAVW=FUzG&*ltzefh4le2iNY|02T-pIi{)D&R|6I|&jCG8SIews_Le@NFeMPN+=?XFK_FBQi^o_=HgBxCi?T;&H7(O1I<xziA9Mcxju=$h9fBcwt6tmMc}p4PGB_-a$7LMK9KGZZ8uJVB)O)j0CGP&-Ie&jZtU?CKuiM_3vh)QQ)=YpYDz5#3wg03g1a9dRX0BZO{<3_@u%FHxY&iUTNWZ($g*$5zr%os#1711^oj`Ihf3#c}>tiq+9z>Fc#$^VvWzIQ~QCrv#U$>8k8$RO&pmtMqi4B6d|h*dY;<mr42c*qXGv0SSgGS>wqn?I<X0Ng{rh0;9}U-28aO4r$>hOb3u8t_%ev<m6rNT2Gxe>Fp^|L<%UjJbflRVHDY7+N44lY$vif2oTDmTV|NG#)--+Ij}f!EQ22^rD(7ks)`XGQF#9lTcv`jtu*-sIY*BlJK&2opB!$>ZJI#<W!9WJ*7`nHgif(#pEkktbQaczkXE4_kOVB%2czqBI9V*!TGs2h7KCFId7_!+wt)^qfwXJaBtOlj3A;<)O-_#<SVdSukJEk5oeRy-Dh4^{WU(|UD*T|_6(e`4<hqy6ApTFF+TP*sN4}|(u%&0h{)=?5!)o}M#4>7u42kC&jnG>6DP{mDa5TMxrCT5EMc~wdfQYm}0?t8kHo($G5i7(|Jd)J#!Am^!#OtSUnK5JTpJZMF(oq%lTWY$t!F{Y9CHF_YCqO&?+Sd=_T$$(JbkVE$s7h1V{_=GPF@xs^HXv}P3o@DnQyPt&S0GW0yC_6csyI{^i(;t0lQ(KV{Qw4s;zCOn*O+Ay@n$TP3_okFa3?K-Lo#Wf<w21MN|b1Go&ncJKc>THC)nVlfkGWm{AB8Q$Madou!=+9%*6FmB?<#+PQ_f+g_8{AZYmdE1!gC9;%Q8vHQ@`%Nru6I92x+^gGv)lPsT_CZ&n(hlP&TLt2}M$>GMEy%8_KvmkrO=n$6TV7br3yzzLQFeGXZg9$O-c4%_Bp2!K9~WkRk$QV8t%s0#h)X{X#S)`q5vz`l~9XD8M8u=^su`nBIyra`4cV|*E8`PA_u4t{7QIpK|gz^fJ>V40Lt&V^vCYx`pP?R`9L|9w9BF_7v@E&0to%hgiGJSu`Ub(-9Pf1fGCO!{*&^c2mW+}r$G1+1nqsB56T|F~RJfpFqj7>PRFq4KKP2>pr8jc<eXIKRwK2|q1QPATkNADJ!3!38abqCSnM)B{T4PkI*#&Vg@}F8%Dz=0#J+Z2HpVQvt6ozy=O{`Uvzr944Y~@+<lrht@YXNFk)77Ams6nK|5Ra`?VsukhcLeiDl;e&9{AYrMJ>dDLV^Ig<$d^)pbI3c@=V6dDb;@kamIM8_>h__oe#8Vl9JI5FNAIg&cdcP+I@OK&il&g8oJ8@sU+8h3r(z<&w12dFKQ?FdjLgJJI;OsthM-+eSRH#1Dl`|-cKoCIoEE5kS|>qy!Z<L38tSj<m|IR+@Y(`=G;)8kjV=&|ATwU9_E8n75F<BbbE2G#*gmk_5Kn6aC?DU@ysW9AT;(Ix{0*&#RZ87{}vL*kqseEQ---*w+2Pe~#5@q$o8NbgOpTxCt8Vn@GmgPxsMnqiKKuEv}TFogNzy7RWfHfXWyA6Hu-8U_sS*0V!i*P=H+?|cNZLa3ft@oKFA$wE<z5RfoSAF*#`)uP9@J&Dv9#7yLb$%+7l0#b0MF(I`%(tE!=jEW6nKpxxNv<mKoNdx)Nof|oDeJ$`;NSDYfEvk^lW3A_v^yd^&KOoF`FcN`%l5xqLHlvxWTG$%x7Yyx)gX?Ks2*HP@mR-^du`}QUJeBIp@flBZmGuGb!}cF5&vY#rERk`h+SglkHqyR27!jP_`F99IOQx7T=!P&+r9&oOw#tt(lCAnZ0{i@-(6b<@n?xq+0`ip91i}F&GY=g?UhXe!^cu%d666Jly7$4GLW6r8l@ly+4QUx*H4K-W0hW=mppRkl4ep{7I}{OFwy)9}5?*&)HB~sWN25WSIun}$uLZyJ1+wsGE>~(uvt*1g{Usp^WAc@7=>0cJ9y8`<*rcx(J=f$DC|cmD424YgV$yv~n?At{2_D~LBcV`9qm&4k0B-j#31omVHyS3%gfZeCW+`(93d|ML+~iY<Jqpn57qGonJq|Hj#)-k6$Ya>Xi)T#N4=VEl;f4d7PbrC`8{kv9>w+R>8=n|Ug`d#I9PmN|Dz8Af-aswrwLcn`N|RMPOZ~Jw4NEb?=`$H$I8(U>pgzOHpD!aYEe`>0*fK;JX`mZr!T|<Pt6C~6;l`-7H(7lPWzc)7@5pLVzm%lja60`|rWk_{C#_c2h;pIDVaw$FwK&l5U_fS}qx|e5aZ+TJKrf)l0mPPZ<a62xBu(AUNc&vt#<TrN&`t`BBe-tUAHf*_dyey*EzyKn=4Gco2nXn5880<XzZLL=(jKtSLj~_W8|WvfMPgj-9+Y#`!O&^tL%n>_eN0N55<}e+e@;}yA<lx}UonCCG?9qlhqGzea&8x*3D)r4a@0!UW`ydp7+cV$?`$(^41a0i7r7)PBD;zK{pjc^U-uToS31I4DIAH?JS<zvt05yp|Ndw_>|tx!>K%b8CJwV=j-$Goh!`7Iw;-nQS<dS~SBHvQaR!;xFC!sRjd@g?XB1NqwI(2EP!FFsN>|%$-n%3MiI-B1KfSxbp5^~|o^+15F8Y(9$f}LNIJG(g<-wxpAV~+dWGd^8$4)s4s*6n)8nbffov~hM($@F*8POK-=+(iWE@^#tQ5tZI>56BWd0?{Wk0o9DE(=yV_dY!ApoD>gd@`P3{1ovUiQd#?k6#?Muh|B?M?x}o0m-%im)TlSaMU3{@kt+uG8hk{dj~+j#(w;^&3w&2m?l3AMjq&_GI_<sh4|hAUa2M2du^Cjl*=UJgOK0U{fB~Q-`ul0@t6nDE(v&+EM)e^Df)j>!!HW)vvF^@V$-25I9&n3mF1w4ql@;adgL?!w2gcWTzSaTs|opaDfF+=lu5TKnTYGaYv<>pE9-p*CDj-T+)87(o<|!U;bPq{$?8h0+ud*#&hO_|I<eRId*7u}Di<cb>eg8hUjYNan(Pw^P6(pHz+TA3%7D3T;}*Pc7Q!5SKk}k&pTzkgZ)2PsjIl<U4!R%@<+5f<@uz9~SUj>qS8yaJOZploN1agGWdcQq5ULA19yYPJ!Z+ZU@q56l_ts6Fee26L4Z#U+>hxM}(%^X@95Z%3_nz8F8Fx<zZAFvh!1uT8OTX4dmEWbjI#ZDPH#}Ehd_w)!I)kP>%KDvg4`F=mb3D(PqF3&jw<G--F<&Nes=AG{TY*Gf)>EH8Qcj|ClP1N{-HR+iJv}ikx#0MabK;a|d0Q%>g#jMt5Jf`a@kn$ERbbqn?i!DI!1qfMOgISI3XwpS()-s{kKRW+T7%)h_K=8%^5@NJ5a|U5rl9Q8Yo}SGmmPc7mBq@drm0gE9NP6vf$SjOz{qkkiaE*61VdCX=O7@x)zG>XPz<gr(P9`{UqCZdrbH#c@o|K-8k*WI8|^)#_GVkI;dk|~oyj~dz;GuVi3|p->co}U32Vw_NeS@sRHJN<UV`nLD%SH$W|I?<@}KFkWBWcAG9!PYDEtr-gZ&q1uv0<vGz41qjM?nnW~H*xV~k~U?plF`&y`%*%Re_VsFk>mJEXq;y)tSnWp(y$>9%0=5)nIY>JGn@3v1W0AI>&liHP|p$T+OK_3J{{;<#x>e;+BL`H(|c%KhG$t)A=iuUt@%F#wuIGX_%nM??;I91O4rY}%rdcHefbrnz4f27%ri=v4zXu?k+h+emrMjr8m`E>xc;u1u}~d&xyq<uq!p2CN?*wAe*sqj}7~@<47!$!leek9V|GF<!#+PvXJ;>p3PkHr~0+!9A#nCVu4?#O~hWhW+Ad@LT;bO6Awc{31E+X`1eYHdK799SLw(WkJDn1ML2w&71YIJ)s6xI1z=q?iho4W~O8XG#u%BD+v0SN`P3oKT&q`x+J%a!S@C0R+G<8M(C6bvqQR{;SF^*+|UMxv~9E-Uvv+<AUVyc98qIM8=-hp1RS~m%CCqNAwY8q!vRM}$9JTy{2d+psAAlNky0j^QYs@1DWqc<1_V3-Hvu#OL5IcNbaZ{wN!qoBIK(|%KRw7&xCZF7;i*2=I*UqZM#r=xDt-06*Hqh5rIBNfH`cQzOi^@pFDX@G$T%ew?(BHKD#cgpDmBF-ABn#CL+(DppIZ~ndor9TndU@Op1sIYR#9HMgw!+X%4kDJ#t&~OYP4eu_M+Td*a&ktbm~TrTE)JhobxmWMP#R;R1s%HT-}tTtJbRv_#}*tP-9?rz&zjy9wZiAAp;21#p*G|c*IR)LSgFn+56bJ8Oyhnh)jv}0&YfFrwa+`(Fc->YW#RSH0Q#vo3ggzHls=|bK-pMNOa*3T1+NFC~B3_Is6n$Ohu!iyxOdfFNp-nT48-03oK0^Q&P^5FwsOGX}5V3G()~hNIDH<bHes4q^gv~zXnx5!41iN4XcW*7ByWaF2$6rLnMx4GUb_?+EUzjQn3h)9;q^=iav~@42_OhX-+}Th`jO6oK4HGa5?0<P*{rWYE$&oXiDVTRF$Dwy*_YQX&?=AH)><W%~L9))?6}c&$u6zccmOO3sZ?iOqL>w5r19LZ5cXBa#2lISIG%Ugc~odvnX>3i6S}WNc0HLT@<WmWvPvIIirT_J!7d$qqw<N|2)EKnZ=9L@~IiA?WuR7Y-W~5CUe~)y&=d`QEymkovcRdWN7uAGp(E9S~|0`xmc^gVCg%_=})b`T7A@&qnHZKFdaqLsQ<AMYSn2Z5~C2?pUV)fIhv#6iU<*XIR+L`qF;DY$GdQ%{fm%CJe^FtS8G<M3R-4{Nq2;54nq{&xj+>n{rwzeOq><zuAEG*MU<?(j3mHhhDH4;M@j-c8S@#o+96w{0`f~lR<7kJH<}x!zs9{P!y#=RQkQ9jBBTd(A9k|hB)CPqGBc}(A+(3a<V|h-9}`tFLc-l+DtlGf3h^+mC6^~L-{dmWS`iWHzbHM$<YH+g6zzuM4~askR$d|=vo7oykxWsmXgDExL()n(6E)5)druolGerzXHXybYLHAVp%#`t2jk|GK$fdTkoLPU0S!Ctm^mOGV8MZNTxIr)VtXWy-C?sX0hB7q|??F^)XXI}-A(qoZliM8PjN?KYWL)nQuB@Wm+Kf0QPO18sjY#P=SxWP1SsXGsXYPuLJW?r7=`mJLR#b7sG4V`kHKnLir&RCP-{VMax(pQcRpum~aOOla{x7f8d}bURh232dmM2^+L}W@%YeKQV3{T5l_m=~uu+kI;3dBi(fCLFc9acsJaVrdh2@fccV1WS;AYcN72SWq~L@;=$g9JKI0S*8JFu?>4TEPMbYEu1ndXZ0!{^z7b7m|nu8m@$|fwUK<Sl&LCM-@?t<n;5*f>@cNQiCF*OL|kn(JW~#<G_Z;voLvl^v1Xqp_-tTQ!(R5nPW<7YE?@wBil4;W{k2j6P)OUQ6GX-xnpyuW>~`BD~HjkROw5j_+@f2bwZ)U?s7^4dfcq2zvXcai>z63V{K|;A!RkA=ZVHsuXW@j+RO`!e!6kA#h3K;D4sZqs=`Atjgii(%dlQej6H4fb^h<|D3X|z>O^BkM&j!)%PV*qT9Hz0UOL?-Nf8Ogls58_;(Vo4Vi;qgl;ixDd>B-b6$O2gF!dF!crE5rhcB1<RI9vIWg0QbMloq9CtoDfI(16^uhEr-p$|udeFce_sML%O4o^V<6IKBX6p5l>oXDD-89ih}4OGa?gu|E^Mue~?q=pd!FaQ7m!PKxoKo9^x3@%CwKwr#mV4?^We$-(5kIatqeJF17i9?;;#n>F`s9T}`-UMr7z~@%+dg|%fKpGj6g{=xmC+I`@ZyCtkidJxQ3u!x$*J@R+V?i|j&*+7dirwlavTk~{rO{s0>IH!SUv-Np!d)QOY7iVEITBo#2EAmaY+*F6xLVNJyrHJ}pN|NZ5DF5M7jjh%-41HR`p;;Fofu6Hv(pB3tokl$vm<jfP$(_yk|>aen6skFs&=R|4*oyI2=&kuc`M_FYRtqZih?1x#=?3;i{5I$QQXU=3lu<_Z`Gikgf)don{5iZQN><}QMD1b@jYoK+`L!lf&;}_6~~`Co_cJgD+p+|>;;?*b1X-<bzcG#c_sM=()pWpW{yr)39ZxK@9}hTJtz~b?G{NJri4!1>`FG&R-N%N56CK9C-LJi1A=y@Ft1?hAz+0A;pRdXB&(hkh#&t>WNpv^9#D(EjFEP(irj}_<PinwTf`u_#HASse0`hzri$86CqOKV+H_IBl<D#7o}~+Axi4yTfGsVK_ND^gw}w-R8=K@-URH70koiB+zZEIe&dp104+5O)ZzjeB4k!GoMlifw75?a3wJD#|yRoQAcuBv^8D}z-Egqo7Pv2KEXdraRS41ZAatBv0O>Av*NvO#jH~L-Qq#AuwEcfKZp&AV-cWq>ncQTg-GYNejkH>=lJ#m(p7^#t03q=l9AB1E!MNc*TFd%TVl+_algLU|!66g#xiMd7QwvBhE6kt=aKc;jWHyGD;nMUIXWQNSTMJ4nXY)p`fDcoX^^@24Y;~bIcqdr0uNTy=T>%)MVx;SQz<aKE+G{V4!g2II|;~4v{5==ISS_%XVppx12O6|LYS2^2QMYf~mr!oV>`LB`)Mc*aQ_y&z~UqvOx)<}~xt@hKo5u(@iUuNH~W0OvInrS4PgYk555geG&&<OdNIU`-K3s%ccD=>Y>PY_q4fZYOG2&yP)x}UHfnuHJXfh(JFSWebqvCVd)kJ@dSgXeLl{I&jqI}*IH%&RwuEi49wJq@PGXX*KlLm9IQJykv`^1Fq$W3js!p+vwO`IyCd;^cw;s9|sN-m#%!T4n~67s+-%wir|c3XtO-9k(J8hxaDxmK9RX{qnbVN_Se4tpq_Uiac=UkyTiWcf^%1B1SVZKeNV3qbwdILmX#q0|~6Bbyon6STZ?}eQjDt*`B3wD;=^ClUM`k*LyTceu7WqKsFejB%gb}48e{Zy8typCd>(kAz<e9G*zwRbbpO0QZi!=A0d1tD}u&Be`Zm0W+_b4C9XxemS=0`y|<NM&^Zo_^-A8GAcFI;do+c38K|u+L?i`Sbu0M<YUQyLF(%WYS}5?v{%B--3-0-%pO<r-7t=u!P>#SNU)2VJtf;yo8-HWdINyyd<H1B`;}vpIs@hvp=6;fyw!>0|rD;DJ@F#f+f7P(D7|kqSOULL8EHTeP=!_z+if2&7cm}Z?KTIXh(|rGJ1-@ps0qZ%rr6FEh`F5m-q`OM0Y4*#LcCp8=Gj)|NOzTI(Mw|s0{`>*~b@jBx^k>7sh}pIQ=O6-Te}akQbjvwA_61%vsa6-`rDr4u4e?wKg|)tc87l817q=_5*4)O!#F1I}KI=Wauc)i6((M0beX&(eX4TJV2OLsXrZm$gzN>p}ftNjjPW8FNEP>MQ6|T#>S&sPAp$u36E0mh*Roi2K3@dW~(+Cn@dP(ku)<8l9;OIpEdhL_!v``NWNm&^J^tA^zvzpQ_z)Hv`+J==MrRmFO9~bLkhjHS(LVxGL{IRV>PiauqA0+r%xmUl!=4G;x?;?0V&GuXU+6XpuV);hPfjm(k82Yk7+P7{_b3~q&=%cK^fZ??)vfDTknJ*u2MQ|qUdJEt{kMd|*PjfYucBPQWZ6LyrWo#y4?S&)ZhdfNDp_4k3NQ=Cq$Sisb=NcOLA=?0>A|Db4Os1AAM;%TILC7hI>F?AbHggP`)Lv{>Ucj)B90$N5uo4y~=DeI`8U8^NFfPdErhtd#`Zw-lNv4;X<T7|YEo7Rsh1E6#?5^<yHnt&5gAwXzwkLBP0-nxQqE6LrHhaGoCgoQ6wOYRM8pEVMVPDFx+k}iFp6B6Xd<VVRfai7LAYuTmJ?&+v(#~}Zl*OIKqiU_<#+oHCxN?odvp0FiU0*7Fq{zHofPDaE@NU}=n{1{IHOj9#WCs@_%$!(LDkR|&M=o=~?ZL-K+kaL&#(3xAJG`;mTA!MQ_5gZ~R`>%FQ6~gWrko{aWwaAnOIay8iymxCi0WMxSQpQnJcNL}&wH=`2B248%?11>rMWxp1OfrYet>ue*Q%?z;pOE;IK`Ckop_7<VJHY+<0FoYaiASl$+m0qi@?P1f4>xMd6U^3BN^4gdRrmE5s~i9219eg_8S|Vh)ns`Q9#H}Q6GjfJq{50fQS{5IJmjGlzCSSiDxgvtUMJUrfLje-%{hyPHGHuPWC!~)9s%qPcuCw3m!UoL!mX^DSb}#z;@NhkvZa8oOHHvT@{0+&2${#Uq`19`prWjCn0F`sJ<+xB0;50TCC7xhfCn`!zQQ8n%quyF04rJAGmQZXBpvidE}`uQQ|$nJ(7N{IYnJRZvvMG6XC-l0I`6TKKT=KpIwj`N*tW7QA92`#>rT}mkw2wI90|r%wL%XH(ZoBM8q5vl5ePd(GFjj-V}fkbl3&i3y-Gi`uxbCxy^j)+ED$mlKeH5C8?OJLWm1moTutj1EM6WzWs}PsCtg33G9^mb4)5{mkyrU=}@m{&!wO-_s9z&VmZNN0hN44-X6O+Si<spVueb}kMI3-E~EGekkm@#Wn?(=Ul1u3;0kl=UDa`$P$@X+EO3W5(Cil$HE+T^iekb*uF!E~--h2q>|EDPS_G1?ix4SIZTl>b$2M``Mr+a^DxFLgADHO-6N)-@&auG_LO+PmRzv9}A;QetM~Yq6iO7njFh~5_zfm)KZJyt=jDK<tmVsD$!iw9Ui%mfNw!VsN?up*wOj;F{#uU5bGYS!HFCy_PFI2LfzgFfpK0Adg##x%;0uX~ig}>#mU_wd*afrNrk7oo%dI!a~nb|>rr?)9{m7Eu-0ta(G{;wQSc7(~9P=;p0gh6ionAQVkZz?{X8?_=tFM1>NowEYV$?bnR*zYXr=tMXu@fr8**tWm}qhVAuyF4nLvi2|6?lfdK%SHk^v!8$jI;tg#CHJxm?YPIoT%(YM3ICX--<z7!?Lt!#7<O`~t0;iYvI{X%!N;vYO0tVD`3W77M48eWG8mC>3%ytA!=yUM?v0FXOpz(X^F}j%G_-PCLVWAWO2qm^%UBg?Z%pch)H|VwCa0|<D-r&&=C%6zb6oKklHeMN7J{<06WxtYd3gcFeb2T#)~ndx|3x5aLgr>x$E(d9jUm?unM~S>Btf6%C3+H<7stav_>~v*GlH4Cs@@Aw4E%ht3r?}f*8sOphIuNy{8i&y>@=+D*WtK)*_NOBC#w^Qzj`iPx;j%TuovPfaUu;c(Iu$VZ1K5n2pt2@TswY&`>xtzBu`VvZMFP(nbmpgAo?yFA0UlN=2=vzbIo^<Isbto0T<*CI7__CRFAvKmUm*tN>ri6=xnKSY`20e2m?Re_@MGY)=^gG#S1f=fjQz2x)O!UZ!S(zy@#SRohmoVq}!ANE(w2Qo$1SYQIXC8ycX4cyN#Rx@1@W%-h0fT20XzJRI(Ht&Bk3dAQ`tKWIvfw<oyNkEH#IK<OvH&!GNm|;siz>$RoEvxC-5ULS-J-_&XUToeJof6pY+3k}Dr{s%(n)qvxe4i&NfpNd6iPsp#7j+0(=XM~lFg@GGm)#oj5;IG!K~C?Ye4*zPn5d7jwG)9{pchJk-GMOw@ro#P7ST>uA74H*iCT<!(yUjHW>wGGlqu7dEw%E2gsLI&8)H`=N@fFj2w%;ZGG6nY^e#>ODD{kN<NBs`RuT_-N@@i)?MZ>(Jj|EBy)mK`E+nQUR02qOM(8tZ&pr!eUnNtD@X^ikm8NX%`BP2<Wf_lg-w9svkx0l{qry#wz(L6=wv@<W%laT<DPaGw0T*h4l3fSLBLDoOz~kH0n<=(?uz*7%xYDg615sUCK<K%p{gH9R$Xi3Ku`YeWE)Z-{Vxc-A_I@5TH2GeT<BBGyK{g+$HTEg2j+t9uNyLb_};wr9ft5QFaXO}!{j|DzmAT(=yPm&Q>n@W}v09?B2z$7EdP-$JY<h@;W7z}hWvN#}eKmfG_zmek^^=KHWPfNs}x?SHts9iO6`*`0G9`>K&&ZiUsIsKCla=S0|ljBnGUF;f>|E+~46JW8jSfPCHLQ5{t4F%w$M<p1?i@~4z$Zc0F9`RM2Wg8p`uq(ge=!r;sL0^3n#8$R$zP%kVwVPenkPd|%oJP-dZLpPJ4=-xoQty5*GAoxSLmIFPA;H*0=0#S9V)C1O+ywBRuE7L%G^7QvFw2T7v&tJgWSn)kqlC@@1#dHHOpULhJTU9I7xn@_Cr*8}k1=*@detW!Cr+S=X_>?vsnSQ^aP+j)*XXvwuU2a^Q#p75CR`>hx?d^R+zmhUkeGG>L8>Sed4+&g4ElJ|G*y((*Q&QJ!64wO!$#qC!o%pBdb!wL!!l|Mzm`1a&hU{s4Iyeo=Y90YZYpa6e#&lMr1xpb(I%d$>N`_-n${FCBQ)f%U{5TJ&5c>riC)XXUk4o46cE%Q$xO%o1Lwb62{`MLvf}VWvj2J%>ZE^*D1bB1IdJW;h>sidkjGw9K{e(b!<xJ+*mYF)#5_X7eHcl<us5s*FYpT%;EY`|T%_GEoxK%t-nA9v77|ktxy0U3Y^0w0~HQ1C!7$fLUf-us^p3x>%AEgl)#qW}k^u`TuPe2Mor|V-`%a@#Dy`in5W&1}h2=bZO4yVI77vLZ(KbS7`h7!p*=O#CY2)t+uB!JXPY!AaAh?%V)u0X8OUWG}@T)27yJO(}<0f$~lam$o~fNrfId4S*|JZc6MV3*j<M}gwMBsWrXbDkPLRmR#fF>ekgAt@<8OTDIch1OCFmQ-fJv}242T@^et7+M^7omfJ;6j<bMUD%v32r!EwTA27m9)9^ieGlT;R;j+&4XwP+$YrQLl#E4^cv&FQ-!((6;Cnn|pP%|%@(a9#wo?N6gCiI_#sgZ@u&@)9nPYu~-^xw|hD3=)b_u$Z%*;qiPa>egF^;TtkL4+>31aDdoKCx5EMw#p$;wAjz5?Egco((<1{vi-XYSQ5ij+pb#(PzrGMr*qEb7g}Sstr143ERfUh0o?Cc{>CKtK>pYvxbb{%I}%5)?OGC25-oEL)a$-tfy`#j`W_AkhED!edV|f?ef>X+>=6T=sEPb-)2b-$262mVpT&fX0rL)veG!j<plBOT(NbQR~6lB@H9K$mJc>I+ZT^DOzx~QOiy6w+jhqD^Alk34>VwVS!8SB&CL?;k}&#bw}SdZN<FHr$TZDB6ruq7hL`$i8+C!$i#^qTw=m7Ds*nmApR&2qxkd|!A<lHaU~HwHL)3K)h6_l?9Y8J&Y;_v9XptZ5V)NT*{V5bdeMrB7Y-oQb=vGmK>5?r2#Zr1Fy6Jqw)?w6k^=A{9BSpM2ir9b-XuhXVH6Q9R*L1<-|<+Y2l{}U69%qh<>_J%p28UaAS*>(AbnMK5BpKB{y>Ztb5F}1v#Lv*JZiPcldpr(-;RNDq$lfGL3ei}Tx0NPmyQAJyf_~i>LQnpeBc};<-DmGFl{E-AUPWc&)fFd<p^ig715!_YO_A?J)$DaXrUCQhgMYNLib$0(W&G=LxbU*0J5B=N&_h%BrBB?T{`^}oHFi4oBvl5;lIq$QE0`cJ#R!F_<%Ej!&WRa9Wgkb16O!R#CP78%n@%v|KbeJ&{C(pAs@mGT?3P}jXY!KixfOjv$nUD1o599i3P>mw&>P;dIMTCSvEERX^h%D-KGB{edyl|9$JeR1OM3&)_P^HyNVC=fV?YkiHXkL-8-d>j7>>MU4zE||4aX`1e60I11|&3BTSXfVLI;ZDB_*%d`bo*FNM-6Wp0(bx*(Z|>Vy%2aHqhQ#gCAQy~lL{1f+t1P$2aqfjPMFbfWsNa+;}QRqKH1Oto4xI3HK5)+<1PyO^pel0LcwzNi<=X%-a~80~^lUFu@2#2cxRMY3?Ls|i*`I1Cp_9g+?NO5LrN1Oqq(brq;knq?yi@Xx(kB##Zf7fn=0pgd44#l<2T7(l_+k`jmyl21_r1|A)2m47Yg_qW`TOLi?C8L3xQz}Q50CL$C}MC^r|uG_W#U@mS|@pchZ$6Aqu=cDb-bh<aQBwdq!DUw8JA`rM+*17_xWB#afWSPL#3sWh(-Q~C*IF0Dp!o$H78AO&G_CSN~Q>Pm9MyiUyfYy0L2o$MO>M+!@IJZK+YyJ*S_Mn8U<Kv?X)52AoN4?r(>Fa~oA0HpFefi?+x}?W`Zu=EoS631R5p?n+L@_*4Ef?#;gbEKf#J&3&BN1_nePBDaqvN`qrl}?Z=X00Rd0swm+VSa2XO=KW=#fszkm&&eOm-rIz2^z+?#U0b0&JQlKKgXmKU;dW_h0hHg)K?%<agvpz-)FK@O`W|qny6)66@~eDPlmdFyTH7_^7)a3r+$R%RVeBSjbdO7>v3V%PcA)iThnbVyYGvRjsHN&Vk;`6a*>+5SSVV0SN?n83;q7n%V<>S^?q1pb7;;15rJfkPr(9h&4^r<tmq^L8(|;2Bl&_)OJM|iv{wmM#U#&Gb%{6Tx}FI9Ku<Mtq#FT8xXdD@>~n11(C<&@ze!%6Fe0A3d57fc|ad$p+G<=U{fCeX+9bejfJraNJ9aAmI4BOJ|Y^ab}TGF6&0VY9nf|@+Y!+qP*}*Nnna#v3V}eD#w^WV*EJDvRgi^6MMYJ(R32<$quS-VBDNa4pwC(s0^93A!gT;MA#tuQD^i$<m@37_#$H^|DPy%@Dy4y9YS29R6Pg6vnpBZ04Hlp*P^;vjtS4eqjR2U4U=jrgn53QRR!}sVi>ue$&U%P*1^hv#RQhYl70SkbjucKAX@7-Mc`(NK9;DM@l#~i|{^rRoWq&heB5}ZSM4{bGM2kS7&KKIOSZL9)f<@y<6*U5JAThA0xFOUBTw4N%;gE1h1Gt$UmLjCdOc|lad#5e@K#@R-bV?|DGJQ`v4A1~Uf`<kX6cfI_-biim5J3^TOl!*V<CHPV*WdiG;U{RO=KrYZubH0{;>P`L$#8yM5UF<sL&pMOq+CwbSZI8ZUpvSx9lFY6yXhAIp_(5EB@;Aq<?MibToJPS=da&0*k?EMoL5Cz6Gi@4FX!iH=Vc8K&OBjuyJy$#n&eD8+O=dk!MHg}N!=fQMvU~?ow@1bhjHO^Yveu|V{gND`reS=YyZeRGNx2Q$`MYN&rr5^d=6i9m#|_Q=QkCB@Zsaj$&*Uz&CZfz<n3jLr|-2}S7lHw&gM2U5Pv_DUh(^z^hGV%R4t;qlLbTpru`#iXQ66GCKmRVMT}d<w6n&_BotFJj2+oMvPhl5Vd9*`yPu=aela$5N#7eX$nNNj+#K0`{$!u@|Hb&2P3aWAR|f5v`t*pArMr!jXG5PW<p<8+1n)`qy+3rWQ97Q@e8M^BLi*mmr7qn@(xQH1N2+N%*6{U=5x(zl384ZPn4s}_IfTw~x~;3R6UV!$#&fl7gAA(C>49PY4iiY5|LODij3;z{O8qhp&~g|c(c#ZAyK=-yomu<8g^p$QMEW5HX!(8D_rU<YSAJH-pKW4I9ma*vpk?&I1P#R~bj!@m;&kTCrYO`=H?$fWA(W1%0NReNl}Xq~XYy&990H|&Y^NeH4t?ut6snbdI2Q66aadbLHlK~PTuTx8al`v5UxxdmGMGOP?3TXSjBvK3vK>E-+}to>VBAfAKI!l5lXhkqm5!Rwbx;{;;@}RG250!53=;_WW~6Y^ARAr-hQXSUK{b1Ioyicq?7N-G*#DH})9KP7&iFGf)u8_@U3z41Z)iHF)Y#atp=^_m-7Vsru|NqQ`($oL_c5wh<We)UUv!=NE*av%!GR+?Q%UDHxO?merq2$KT6W`e`K-j4#KS^R|2Y=facj32zGH;$;ZZ#>Fm_`ROdGMcQ;jSpm;Iw#5lqYfNXM_@sewR~MXsnKad3nX>UQ?4>g#pdhM&|s{uo(ySq}~}n*nyBP*6WS3MdpvnM+Idyd{(9Qd#t-x@@#*3UU!{TG$W`?mj9|C`LUFt+gk@APZ2$pNdapHU6wf#eGmRnatELr-SU;U5t~$mvVkb2BgCzlMX)T@%LT3Yxb_$Iih6}j%hhA8AKdx28a-J<6whfu<=3TuoM1`Okec%p3E%rDwiaBp&eln+lgU80KNXOd-KbUS*xLbrwQVTMBL+I#RQF}eiqU<Sw^Og)!B)sHk-GCT*;4y>@rS?548X0rdn*ONoJ?iM>@0o1AjoI53o;T@5yK(9$9zsUF+0vVJ0TY#8fjpp;2ISqqqx%iyDPGbppWz!vcwq<?un_%@^k=&h6B>Ot}6k>Z02BimHmWPA`D2tFs>uit=9<Y{!^4#*sR`w&<=lkF*}?@h}#n#lH1K6>}a>#Es3kK;6Ou&neWDC!Qzb>l(4IyY71n5Mi}6Urfirl(lYZ-LOB~$!RpVgVeLzc&dU$*%&paiNa7&Y^nCHGpqt#Z}I}OrdC<qoXk`iCuCQukyJGz*5)#giUYzRd&Qtp>|gzGaMbIioSO6%Ls_m)XzU_l?qa&oD1aeBZ6p|Ts-mQwtPK74=Gl)M+kO?_?l7vWiGt9l_pWf;062`pb#nk$g^dGA?`ynaY1rM7b<Vt+FqjR7mL0plqpLOz)7qt@S{S?8a6mXVE}CkiYYG)oWt?RaTX&1q2aeO<Pv2q1&9R#wbEdH;eC;1~8RO3B{{H0i?)f~Wob>0)DV;yJ^p>n+!==<IV?@Xw7|Uq%HytzaiobR!n}M78Ax28!<mm2Zbk(wZq&z2tQGPd#4C8C+akj&kadzzZFj5JrWA=d7V=jZy8|2&n{s}$)PdTUT=uDyX*Ry>(&j=ZOJy~aA!<HW<Dd|7Cj4PgN&3LiEhm)gxDm#Am>y*!*45pJtpA<&P@K4fz%@5;i7T<*YPop`hW08Hhb4%)!8@r<{jYdbY<c7>LHQ1nZ3WrnSw!ghCTS7oML@577+8){A`|}821f4~%icmS<qmrL%*TrJ7p0FeJDPxRIohSXK{~lXPDcK`O+SJ)$oKBre+TKkwD2L3G;bR}^%V+u%cDHxz-j}XhhCXY`!@~nol@xFmfx@w&k$o^m6dMS*T9=I~v0VlYwNq6sY7F;P+VL%8Y^(U9>{+!rE7oc-FgQRsG#7Pas|8bga2c#aZHH<KW35=qEIzsk#@&>hRI48Ew)U2)D#%4cwWg}JTy50~rrMR+L`{{gNSvc&RL{B$iBS`KJl}#<9ayZon#!YIR6VTnI4+}RR2Z`hGrQWURR<H|l|)f!InjHPr%DxGww@3#d{`X~4bFvQdaPi%tW}@2Y_UWf1#||mu;p2mE&H~zwa=15%$LhDbGAOpqg0k&f{^s;1BWqXQ19Y0qKqjNNj9{SPy@z-V6rMmXs1xcsFm8u)F}WfdQcf`2$}MP%=)KE#p|=Gn?N$INdT}bRv$R4)(XWr;Ba8Wm#%so`<dhKb=0xHn@O<aDV=i{+Gi;@ARg;a^6dCv*Vt1^&qjA4mJ|SM9E|`DLlbf8#{)(bJ?TY^MkqrQdX(><w|Tn9Ngej|>Mq7Y{33sM+}#m3CxdT_4$<un{huQoh?qpukvJSq?2szH|K6j~qhuj`!pVdCq!}bn`{mD<Jj897PeOETBn<L|WX>5~vcR8X4^F(HFE9}t9#@>u1}g(2?S)yC4CboLNidE_$c9BB;xH~07Y-;qS9M@BZ91Be4#sDKfzenl0Xm(~j0`kR*#H?fFu(?Xeuf7pl>QD-GVG8$d^n>|CX<GJ@P~BH=rA27Ww?ks7zyVVF-#}gi$&lTS=C|}ivkHqEMytksZ+UFwqj{C8U+#v0STEZj>WQlOd?5kFE-PFSrim3%dChSaCkV-FbM+^<F*^Q48p=xFP^t3lA1w&v=6GamYQmDIu(Ws?7v}@l-*rpG=65bQ()c>?LV25KG4l(&^MbKd=ZP{1khLUQMz=)t+JjLDh)_cW*Vt{jj*Y?Rq9kT706|*y);K^l~vP3YsIQ677zqUU4f`&|D33Dg$j$Y2bRlc&r~r*Mzbk^(RNKFX4cZwKm5vbwNoAm-8@WA8=lH{6QQK9Rnc_&RO<{`|ALrH7hQxaXA#QZsn0)k7WI*`HYnFq(p_b0Y+_uosnH(F6CF=ej3SlC##AX6^jN@IITxE@%l0v-7=UaDNJzC@Qw_PQOXF0Qig*00z32Uur=z}tD+V>}i!PehR8=idr`D+CRw~9CApigX(=Y%W9ux^g0(n3lhjBjnWMWE^i4G*xI5ilT;!y}Q)*xd*fdLs95eO3m063ch14w#Fc;1&6U3d^*LsWh^1EVSPScqhX+aVt;jeWw;V`V`4b?pG{78cYt276ODO}mGF_8E}P{iJS7^2G&(svs!XiIRX129W{<8FHM}z8b;EfFW(Y-=(@3Q6yTJwc$(h%v4nRA{0d?KEu~NeC}vD@e@+9wdou~TE9nHRWzL@NrFQ#hY>~7)LwNmqfnC^Nw{2)G26H<ybsjTj|!3*r<Rj_a#!3ed0~2R!%8OJJ19_<eE2oVh&Ev6`d|n3hEw*?hZlI2CDFL>Nnr7TMdYQme_(<Lr9OWZfj@n>akyR^rz}lgYddGtb*e&xz#%2WYNtx6y*@h3^{cCGQv}fql>}QJ8jZ<8n(2VqHVAF{GJ12UH$hxNk!{!T`q~W{6VfM8jX`^XD0FXA-8T~0h5Xd2=UUY<t{cP<jfWaSNpL++-*mk7zr!ZcN@41eVnJbY9y{uU=?~Lj0{nYCVv){A*n+wqC_WtU1@8^ANHIDl6LYL$jji6@#(sJ3Q}ry#S-ri|w*RG$QKOtUuh1xw-92-4Q})JKu^M0V-udR7fE!vpt0)iM^jHDPijn&+;Xi;ateRL1tnl`A+tfEfX^OpTA~VI|(cOjU#<!m#4k7XIe=80ujTBEOz$J6TKd_5ula;IeUw#XLvm)u!0e2qx<c0Z2{Z+0y%bD6cOQ`e;YELs@x+$HCpw1aGtp^o7Uou2SK;keOs_Y*o`2LK!xp_2wc!VwbZBVyx+wMQY2oP<6f5}g+eGlqxy)jA5>DPqb4{F2jNmA)@Y>(=_u+msk%1lLvfBOy^qIXRY8FYxUv;<T=kBVsQ#$0`T7LFg4R;<tcU!?E(cZrQ?d<2dN8=ESfXx^3g*uHNwj{z%O;nwD6@EVI_cF*XnsE=ortY8w$nwb;_bq5?)b>32W$mu4mu?Y809ItXt9RLHVD;U6>I6~zc4niC^@1mmRauk)+L={^$B3)ZY6oXNo2*r51*UoTaT+<afY?L7#(h!V<@O((su*}ZY<Sk}0fZC}&K1wtaE;y`rSo+FvCnnF!QMjzk0-&AP<!`dsqT=|5wcNK3GL(~9_|DFTdnI@b<1gR?ra0uXOx6G4g{CyQr9DYA^laaS9E2&4rk$mI$2>QS1r2{yJTxO0Vry|_JP1idoLun^<dYfu_D60~qi%k3H}`to{&ip6qb`o^GtEDb>ud6uAl(>mu`tD$1e}E+<EJVcP-xy^!rCfz8X70A<p7DhcxIOhmpu?n=O|U;%Q*+p`~33Pf&}AbF@S%m;&HPG>$(5Gs&!qH;Fl&VM+rg9Eu!I6;I<NX4{}k=M36Q2C2=(coTjm)N<#-)T{K<8(FI^5@>nYX1&mxkY6$^y0RXmUi-gy<zfE1L^o1>M8?p5r=t8q?_@6yLKK%Q{E179ebz0)}*z7Dhnlc}9Kspx=s`1Xx)yu8cI>CaRF)LXhB~AOQ&GHC2FE8@(8E1jk49V*0cM%6`@`V5NICor!R#QV+eu-~)3~aofHu!}QKp>2!8H74E6|XOOd@t(vOY)WqJ``ipr8$_t%pB1P?0Qkz83n$8EQ-+)&Gu~rjIfwqx#+4?1n7uQ(N>|WI!>`V$zD-VjfvQ)E&=c-a%Ex5=U#3VysfBpfD-BpL$)UO1XIeFD<i3M9|^Q+QRD9vdu<koCIg&5`~ZMMZis6+{1OsDgWQYf;pNiur$dD1Ma;38T1`RaNPQ(c1o<!<K@iLYNwb@%ctiK@E7EzyCG5f*S|W=$cC-_@E#_8(0^pA}=DvmhfPig^%cxkz_F@zjQ}*?h=Sdto!V_rL6GI0Sd%UZ0)E3*1slo2(y9)|@Jd*mCURW6PT?XqjfA->Jp3xs{Gd@dI`98}v>NVmEB$PUz$=CBOuu&UN=+Uas0G$xNd^Z*0O3c1i41SMS1U0+TWShL&Lz-mkVAw*G)b>(x*uLh@EaF#<M=33iNzrYjwU-K{sjRP3XvRrPmGYg{d;8cPnv@6l{y9H2b_3k7H*#z=%4dLQJnfgs*?S<OIa!Y8x29N;_f%e9gF`%J`4}hw#ngrz+f^3Fd|@z#6?t-vTgH=_*JQ(VQFHRA@R*Iy9s=96ZHa-lDNz1C<aAh7usm(eQWgK^2^r9kAm!!v?-lp`sIocAcDx+JrMqJxg(Iof%S9A0SNe2K4G1AG_9kw_iy|o=bJw3KfG47N0ua|)U*6&xRo6`XhZ~zL<htW%(V&>Gq_Od!*o)Ulp6Rgdy1ACwD#!NpQGyPi??i{{(6P`0*ppV|7FlF*Oz416&nw^7lr>dV)|8C!knHK9GYWKi5~nVZbudw;9v0~fCR*`l`-}?nU1yR~YdS;4>sq#0Z0chsJLxt=nPij5noNTW60h;D23#*@zz>;bM`_rV1NEVeyxnY&U0MOVL^Z?)_<Eoi$+DFw$TKoaxeZ)1oks~1Qe9qJRYnOQG=}k#WOr6}s~~a*Z;f;$W>7>+!eenw&T&2}GgiQAPOQjTxKJCn^I8TRB}*E&f8O{`3Q~AGaX^S_%9tTxJ<YyJ+(*noAEs7`hv`6PLmj-h=!<@za32Im-uGZihmdQXrh=>&ySgE_jRy%LbwtL5niIi5+Up-6#qfBHhq+AO4*Te{5L-psT|am*$_+Wc9gk-Y+vRmN9Cd^&V1pG)odUeQmXCD~OTgu@bNH{-_>#bk`9RJc)Eo-VE-E9qJs@CK35F_)FIonB<eieOgq{L~X#&)m`Y!lEYJ1y15hPg6?9%$Dr=h9LU?zt9FOKrQ9_~V%oqnhfJ!cQ7BIq9z6dt_?QA$_h(P6sIwy=LZ+oEm3P*$JgLFiO{Fkj+4AMWruSWUJTn*+bKoxiF^EO#E|I&M!BLVF_Tmk(bmQXEENt1ZIyov+E=o0Z2*l=H#|Okk)mp<=gJnC@N}mvAAaZf5C)UCn~MkjDhTc@r4XOmu5wdQrEsswk6~8%wPwM-HCO&24P3kXbL`0Kfixdb#vGOV?A$!9EvcR4Pj6%#w-tUsC-C$iOE~Q*Lr%wr0GO#d$}yXjR4gQA=T{*1gi~m`#oO-MUrfyo)WiMOw-lz<STJHfnXR0~z^52N4(n#+cy$aCe=1tZYNe1xChE7O&y6)#gH+)}!0p)>i9wA!sa5Z9)vEkwhy9fkBUL2V=SS6-`~MWWie}8XiXF!-^Ss{4NW%NQyFrA`e&UMeKRq=ME4TL9N=2L|7Up6AlP#&;?md8eaK@l}eIOnmH5NpC+!KrbKz_t~QbbXp=>|2#<@-k{WZGF6x&opV?%r@nh-X0l<*0Z(O@~unc;fYnrpTql^9`j25TWzc#q)CU~uDCnfwB6CfH$tx2MUM!fxm06~5Cky<WJHuCdezy@t>@74Ri*My+37_H*FAcXq<IXQt|cf)_6pLW06ld2DYK}vj-DwwuId6T2rc};L?x!f$*cD!OLg0I|UXPX*hP-_8vP1A8OaSQ%N#u~*05LbcX!VQt4F>tjudnT#5SyomPV5w56O<D<RwN$;vB2++9*+UyIx(Eyr7h&ya1)*b9U<h=pzwSe~WECLz>7>1m6^a4AUy%*uyOH|8GW6Hkm~ozOwwU0?3jZn5#XI)1YsU^|X8QFac|4j1SqQ>Hm&vvF*%T9rg}$s={0zLqh0NQ~^&)tTHgx>gW5=M{`I2$=6@w6J4AH4)E0)~g$;4`_q_WSXJ1&xsgLi^6ltTdd-cS9;-Mb{7_jAhOByp7JHntKgNuLHmnImJpH7cCvZM9Ph4)c<>_U7FZW8`1?zXc0fhH=e`hFT_Eg6(l@yH6<ka&KTY`UtzMG3lHQYmtE@12dEz4EY$mgO2|VBPjW)4lx(S^>pnrtiBx1F<LsG-!`M%CRk40WS7+ooBL@-On0^;>*^IIA<^#z5g;fs>Fmdwa3Eo-19I_|)Zc;xRi`Bnykw(Exc9QT1G2uNjq@3jMKNm}KW%O2R2Dt~Nmw@)9^xB)@wQyifRyHTV}`ZfW64Xk$6~i|xaCn_ilxYYxuV|6qEAqCxz3@rb2hBHcagt}>K{Z9ss8btc<y&I&v=>cLFQ+jpIQBO;dXI8N}Kq#q%JJZ>Iyl;>G%gG2HlX#=d$uKV&TfWa&Hsq<8OxCX2L>p30C}NB+IXjiO7#r?grtEvF9@64~`Qt)EsHfet00G*h>0?EN8?vkxV0Gxd*@uK079L1#7GI=i-3!dr}*)Z9MpZC;LQzZ+&RoyvgQYC4`NXDtUS0vMLy%trM=k7uX+5XR(SbKv8OiVC#LV*>Ke?`XS}X7exIencWjekjcJHidy98*uC%#hn6x=NM81X6)<2I)Jff60Z7;6)C<^PMSfX!<Z%ZTsztap;&px;RjewVURzn6;-B+8B5Gqg+C?|0s*V}*J=b=2m&EGh7$;P5Q<%o8#KZb(t*W0=fE;g)^LqJ2iPs~YAdiIx2*L|BhPGX()h<<Ey)vk7rhg$9h?8nc9i}S$0NF|P$X=U_APawx^D4xeWcGzOn#nc=m%7LP4IvUZjhmz_>8ZtLZ*0trPh&5C1aa`58N($XH7`9ghA5lC>2jvxx9B>IKYm*^UQWCTeKp?#ZRIKDJxu3@ykSa<!jVAh7!N7Zf2j)cRhq&a6VX+go8h+lGC!k`8|2y61?0Ei_D`*7NZZ$<fS~0cV|)OdT@eW7Xx>ztVwFWF>h{p=OLsM~H`-eU>iW)E2bA>?Q9NBF&a#6cpQAzNLr&$y1M12yNxS!WKm-P$!k`!#%&1@2kkcBD_l{~WNk$5Dxe~NE5WrQP;;Q<d))|8igNSVAQU1@(2!woP5GHJ>1VCPL@IEm|>xwX!WX?0t;`bSi-4d^$8~~TXS34zcQS@aWa2We6^m#*yrLnl(C4g3N;uSE91y5tIB3p^QkgpU9!)DZ5^z#bRi9-xQqtDjSF^NxTV+y@$rA6Z1Y5qq~YU}&YtVYX<Z_lHd4M4Gwi`ll?5VrCpqO^swyh|-<Y$KoOhB|?hwV!|_E)=H+B5vMDLq|1gWzj8JR};dFz+1q^sbhRGIKxJ0gnP&irMRmpRjZN^ov)aj$RwS9&X+_rpEf;0WC#AAO-ip7kmGgX^%iQZLsRf(^8~DUuF^sKrm7gKN%Rtqm^ZG^VKwSna1s8_KvFE+_c=dR3XS+>I^=_rHgpy3vb{=7vr&N93rZ_4t@0w$t+_^oMKmvHiV)#-cA*1Dea<eeVcS^8CA(3h_k<vRA5=5M%A{0K{D+J^pnHz)RauI5PQcI7bWq5>*h2}An?J_jtugQPG6y{4L|Td=IffZA<OE!g9E5@=0$6+Y5)hs+paoT*PiSbyEE7VwT1j|ysOib7Sumg^`sCnlRTT5}^J0DLC1z%4Em-)bYf!vt(R<2}BJN|gaO(rC5wU->E(Z^ci4ZOz)G#aO4kvUsyn3%m>Z+TbN%&Ta*#MA|OOvcVoz%hhbkv<1`z$Ar=~#EZ0EgR#A*<r-+pfBR8W6U#?@8E<^x3h2cUDJYa=XwB8YS_+d6FQogf;`>1=fnPRvUIT_7i0cQjINSE2Uc+r>t(rp_pda-K~X<opZw~1A+`)hT-jgvw_&Ux}MgPf)=XswW<LN(^OWBQE(ecl>ce2-^Wb~2HEolf#SXBcE2I>ZJUA;sI!8lQh*IK5^=WH$jEvcx+HvvVAldW!9C?jMcj6fr-^Y|`$|}6pxI*u-Xk%Uob^dyO+2{eBij%9xiRdBe>8Y9?5g3{FMcaj!XRV;U<xvyTjC*#j`pchPFVV8)o;gcg|25NziG>+^TMOQ7dP0{*u6Pf>nL(_TPAVrIE9df>8-8lM`;VwH2n-wQ=L~&NrbXGJB;8Q`USc3l=9%8H_18HYb6@tA$M}5T*b5^LjxyAbvW-<)H2;swa1N&%X`&h>N(P9fR)|Idl8(H3~aEfsOBMNJkfLy4;6%#l$&e*{V~j8ge7}4lss}wdbVK~cWSK>>_Xh%v#!bs+4+satJ241bWzD~@HKww@D!4*ip#)G5f_4ZU&y@119lNhmv2v9{;lGowiV^)qu%e=h$hPgphuW)h*f5-p2pV~F_8n|Q4a8E&#jO%N-V|_s;MTzB~5^1O36$W>|zOEqU#IA1*tkB#x+^nRP-~7K=ti_sC)^O@8o`~Qmq{rvZ+|;WOUXj3RCXqva7Cef+ijCG=9q>iP@*HXq$>yD1+@An3l1AweO|$eA??sn6jRM=|x{GW2Cy~uTqWDJkjz9AZG|^-LC}ORueRJ+^55N+5jl(-Iop(hn~Ivr>WrTKqG~ckqmOxZHok0hB*%%uWB98Kp}U&w|Jr_9p=F|Zs757Fd=p;3s+K9u=d1Qm3gFUo7ajU!e#-8Abdb}9t~#|q)Lq{tGyKy&62Oqo3aX{5a`CTunA&7B3AB1Dtb*!UY1bGAk%zs2=-I3bP^R9Va#mDdk4P1Y>K#v>`|0aJ|yG|fS2t}3fvVo^%Ee(j*tlQ1qr=u8t(}Fy>L*ryn~Sa)KEt1?UL+vl4XRX#2T`P{*q*rG<uI>U}0qEN{g|ZfJaRh`^GrRGFs%vW>y~BLc!A8my-i+Xr63G0GUBL<w$D1{S-<w$nO?nPFyeF7cp92<|zsn>Pc`!tz`S+154y+yF@Z68CyFVMTY*ou;33-dEG}vRS=e?#Kry1wPn#h4i2bp4zrC0N1H~Wh8P+ohvHlHw0*%v?O85JY>1EU$;9_)GYtP<DDhBRM*p$zP^A@IYJ7u69!f5m6GR5eNG0mz&`Wrldm>^MsfraaeLNV7d310r{T0&U8L{I*MLS*$<?%z+9Fo1Ic>g1np8P6a9U|osgL*BTs51J3Mt%=@Ln?gZQ*^GdM_%@?+tXT2Ev1fvQH3^<IWlN7<1-g79yab)`Y^k4qxL@Y)a8=hKbAlaROAG^p0JqVPV*bVNJNWYM5B}x)ig;+HqI`J`9&KFY7<XrqG*fD{!=(aUtyfJ|Nj^b2HC0T)f2N7w<wgT%{*ge!W0SvhVa&)v|=c!`waAM2+XEs9tNa}EYcT#(2O&%<p`+QYVJP8MW5(&B%8$o5IhP`_z~Wp>RkYjx-dJzP9yY`_UD6&Z<&x&CNZAQ9}1*S#H+Nn;nMPIyLPfvd;YC^-aRwou<+zUt-3LP00g<!21RYj+lSz$hvU+~#-X*tQb|USI@PgY#;^wbp1<D5hdXuZ7Wsc_zKSr(ICu8N5WIy%^SnohW{%nptm5%*+cekx3(&e40MiT-+%316P~MDQjggk0Nqs)8_|0oy4)XN$g`gEpDINyqY%&;@^Be4)3GI=P#@BE;M}Y?i^u*#nG|LDi-;FpwN)ipjpz+`2k)=kK*rj$}GUlu<go1D*;rXSfU@ki-uC~ShgY82o6)0b%3U2$xq0XZZ0PeXlK9`E{8^&GWtU5uk)i2q9RF>k<uyixdZ7B4!V)`sYJE_J}yE*Fkp`;WJat)eWDJCo>IZ1BKEAtutZl$4G7s|Y{&5v)g1GFF~xqw^FuNxNYOssc1w@g@h07jk@Tx8rqgWtRdn_LaImfdlN*z5o<`wg(5liXgA1DQ$-F+7xpbZj4Mc^J%_uMF*-1m=-#tO<DZ4wz9)mV8;VBZ1tkW7~FD^r&k7`U~F=FNXG(61DBxYFaB%od0nAX%t!olERBx)|URkWWavPeN}A|wGxe2E}0G65-2YfdZ%0XfXoMY4js4T5ZqsvS~R;g!;jt%sV>sP+t=%Y5WqLk!7AY)Exfc89fU*?7y8F5#!x^Y;dZXAiT9u_*urBB3}}lV&liX{8q2CSPPkj_NWMHJpNfH;3dxZbmd{%FJJ$=ay8W@7Nz{9CLV;{$0ID^y$=6Q>8+a-0@M&W2d6K8(1yKRqQ#egiraEp=DeSuGut+2w^7i0rMt0ghf`ApoUY0?4)TJ<)OCn2U+sKg`CFO}dnH%-Wx|{bJgn1i(8Y`nv&qOA{h>Gt~#V&vrmRA!zl@u7Eu_Ax?|MwtPASuHzCXDuWH6@gD_mIRuKZ!<xn4G}Js~};e1FTr*P&wH<SG50-W`c*S>XLj(c7Q&%trTlO4r=jIMhnW_?z~n%gA*n)NO^@2PV8St_5-7LBm%cHrbRhOWo08Db&^qb9{D+RlSv-%)%i6d;ldE7Hf5fL<Z4n{P=tnyHQRsm74vG|;!3b5K>|%=ZsYf46OONW+}(X(W0LL1NS^iUl#M3=EUY0-BH)|@*b>zrE_f)_Gu_}#)!@&m**jF_IRmA&pAlDO@-`Eo=IRR*wy11AbpFm&Hw$f|5z!(>(H~R#RSK${DtRVWROul<6HLF!Vga4C^w>}F%uj4j=&jiT4gKgD%}pbO{H`DjyM`&vpa2%A!Z@q@+8Um@$ywO%3@so?(&>4%IrL15BVWMBj;Dk{-p0ia(eZMn7O6O1=ve%od$-aw^0c+qz7ogGY8gWlY2BkXd8w$BW=e7qDz8b|%z~3X;BR6OgpCOJ(p#enl1p4Odgx4sSQQk?FY@fj=hk;A3*v-xfMiq)vC!X13yNxgE-QKoRXJ9mEtchpnFH{5Hc~u;9mJ*i%M{A^#MBC$DLg-`L+^haLM!<H;_fVQjxoO(?+F{}ru<*TNX0dc9xr69vm|noz!>xzybXL7(X)F9AWOcK5J%Ze3HJm;gFwq8?T}<S$QOdPTWbRp`~HN&`wLhtsD$`LIT3ff{sRJM_mZQT7&0G@85?uRPPniseQ6ws=+pO9I6~HtLbQ?bcqw{dM#2wS)j(b&RIPFsz`5>c9my4DAYdA$4#L8G)D6*7Iv0+5BL_b1nL6IodQbgh2({4?jh=uwJPrtT;y^oaB08g5NRnbAvGpiJ>SYYyAfj>@)_|3<Br`6*E4u~sjj@JE*dfJ}>JaS~Xkk9o*cw9aCs<r@GYK}Vq(^5pTna9*B<WB^%!guY4A~4boW!*12E*G+J6XijO=Azxa$qa;>O!fo&>>D2^O+akvzh||86Q$0>B+`sir`&eiH~$H^kHGi-8ve<|2KpWSpw{{i0u{z1Q4~Rw0fv;y-$$aEHn!cToYq?_^DWQdEb;q7Qjd8iCgHJ=wOglfX<j?UJ&(ub|ovU|8)qH&rWn5$YF-kE%b}t02JJ4cV!m{!#Kewy9v9;s+Sd20_|q(Mw*sQs#Y%z5nm6z)UN|k3}p<QJy$koebI&lKO9>hhPCibCIMHpv*W%7Q##G@RW~B#l?|(|CyvtaWgf;_B~h|gvzm9*O^hS4WtHmes)2UNHiTtCE;sJ3rap+;Lp$U?o^ORWv8|bZxt@{m4=Fs2h{D_|B>Enz=qFWKw^zolnZ*X%M6d2zJs`B#u`DvdY1;QTa9Snl$#o&@`r~V0;@%UamLiCd2L2jqE(;{J=sdu8v9_sXZDl0Uo_cbQJv{%R43M@J4HI8nJTYl+zy+%ga$`#Ym*%wSzIY(R;g^a{lM%d9_iZ915C(Wt_WICC0EAV4t+I;EN*ph@7OC7QWhYiYnR1P(3Q=OVeSh&lU>^81bpy2Ls*ab|O>IZz6*trpSz7RA#4Q%_FB)ASI_;2Kk1|MVU9rd1$3{h2vJeSP`oUVZoB@<Bg(WIbW~kvt+b%3&Ii-K^fUh|~j^`MPV_q|7NVHNNTqH`(Vc4F_7dlBwCkqz=$lK7n3mLqc%%z=cb>9{*pMqMLkJd3tIt$)EPJNn3GbmYs0~=u25P6vBs<yH|7m+p#NHQkLLy@xe`W+0Ab7rkBF%SK*^I2Clf>1sBw}ns3pTwGRyl;$BjP0%gB!xj$X>%gz5tHk-jrqqx4D;|yNH~zqK2{~YVO&dy)Xni4elMmuvAi!MQd;81w;Df&W}mZu!`esq!SAXM-u+2AL>%d=pi#A8J4JIy1d*!+xRnjp;P^M9A_ZLzVeZkU=`YYgSeFC2xD0<hA(US`D-@3o2cXKcRc*X?wjh%j#yaYcU4};LGTCdIoZPKN(1d{88nmuGh7T}41f_On!jlW~a3~RH02HqA1rE5+L4gnxd2yMMerNbC4;k^2614bV+fRic%$Q2H&x842P&~K>`{Ib?1eP0P!~pctoO3N`om;`>#;SWKJUx)IE<K;o&dP8e!ijxC!Vg$M4ikG;G%P2vUm6^A#6GGIL8El2sA0gJ%K9Fu9nhhR#umFK?GXtr*CEb{-P9%rq{xI?l#<nHhYRdOfNE~~J{?$*Wr?E8tX2W|no{b#E9t|_wcAmf!@GXwil$W%A~JUE#1lyR!r4&4*FT7A4-BuckB&=RvHk<H5n*@=yX8GI|N5UUP!_^ZLhy+_U64bMi_2*tl^x<hsU$dUR<iDKx0TgRsYaT}*|5qocF`ZI)vb(Wt}4r~KF;V^uo+k;97Yj&lTW+ZS;ipXV=Y|E4LnD;fe_Tth+2*Shdmrog}fq6H`r1Buv}r-3kp|4gKgHlxS%eMV6`O1o8qCYs}EEdBU)L@ST_YOll@y45s_xKAfqO|^?H&vyOp1#&~@sZHkrJ?*Ez@#2X*zPJ+VX)%eIzEEN91=UK_qp;UnP6ofAY_jw>h}_nb8BR;!x;H~%XL6@?7>%LKL?EXzuu$?V~hKlBhp`7kV&=fJ-B6V&J@)%CG3)i)A(PZZf1r@4|@Us_Wzz30@#EjHNnz3|bnVpRwbv<Zf)S9PSr3D2e}>?Rud<b<b1$ozg%I1L4K+Jpw4DS2@R$G%Xo;iu=$6TL@t%0$V>)G5QpmaxqVoHFX0bXal0-L#b$w8O*NG49ruOt^FLJaQ_j5wHb$RvKJ2Ur2Z+Bzh>VAA4jgQ_%^AoytnQ%Ik;qZr0(G)ZRjWSd@n8(w9DtY1&B|a5l~b8J=ueO~JMOW*xVph11wlD2J0=axCu5*Z{>RKo}-n2LBbjiI0Ia&lk>Ed)m0L*uV3nP>sy@#IMAMIj5(@LL6wOP2N6-zjhW5-BMFkaK#q0C=CE3OTh?NYG<?<zEP7p#H*tz)Q9X(yFZ`G3UZ5#;JOJ+67+6Fp}q1^dkh;Pf^W&J(Ho?+kI;0|-hz*9&Zqi$T2h9!y;+}~PmZg&hEv#X9rIeL9Vd_IlL-e<HZhH5rBj#j#-RnH5e1A0+t(&m2~^ax9LRF}b=3#V98D+2IxJLN&x~?K9DsuLJ<X>xW)~pq>AkGe-bkvyV|56qj6}s!H|LrJ&H`buo7y{J;{WTTzt0(yr-|AkS$!g$CF;XeY_1$f5It-?yBoQovQ<e1WrqOWVTqw!S!veT$I8wvzs(fT&A?^*K?)rye0Ycn;A!_r-uw>c^w7;d9yb$(?RJ<1NpM#Zo)so&jf9oqlMs4(A&5J)Q{l7y=C#rYXJ^|Xc+*o>TeLH6V({ng%`ddq3iHBEONP?!=vgi8E$E;AOd%=u45rLo>p_6jg(U<$dkC%2PCS&O_FnEG0&iK`>uMh(<3^ZfV&ftum-k@~cPW<wni*bPxsW(S9KR>dm(?y7jVC;nK3-ORCVy?Hzcy0v0us7CBdcD;XX$1<LUb@jZoYfd|3pZ1l-*P~Kya)v`y+wWGzUAwtYp!h3tmnu7^-W>DZU#O3uSr%b7pjeC#3_hZ)5S4wFRJ=K|G7jpLovbz65xXkORarZYI*;e-Jaq?+y#WWOOo?iI2c755+;6P!b*;7E#<zgajkK!18;Pbbk2?;Lj=*|Ki(kBiRHkn~Qe~C=XiuU*_o?3WNyxn7PiygYsx0#!Vyn>ie+et~i+~*8lvQcx?odsatiT$gRU=C&Btjc2uttQp31d4L-%<{3(~!VD6%~pq|UYBUWh0l#YLM+hOmmP{=Bl#;!0}dcYu47Q!9h3mvB7iDIZE(Fg+}^!JrRB7t~{n5tz?9B}Mbq*Jsh5YndZLnih>wkVBI>S}~k6eQD54Kyy<VGU8#&&vdkoEx@pHb`!2k1}g8EhY-t!{Y}4jNRLR(rns)8EG<tjJ<CU2vH2IUvw5qn@jzDES=ZGe~kVnWOj)GgKVs`f3*g{M?_?#5V#xZP&O7i-y(%etCrOq=Ka*^GphuhPCc18x?$|(LR0vR<AOyN%^m3*jG#PzcN$r7b5i%NM~^;U*0m3{`*TR*8tTaj<SS~qG~^N#>Fi$z*o&k0$;7w!Dt|0TV~N~^$c@9y^aQBRM0e!jjBcK-)&9~olMRH3B#h3gAijtyuX^Xuz`01oLRsV3#^bfZW%Y@RZ~k}*AU@mS2SLjHIO{9qKTALfN{)$=?2~Wf450oTKFyeI&8)-Ytx_j*m~`_qO?`s5fW^J%IEI4Ua0sx$et+c;z&mJfHnvq@4P~Lpcc+oPX>bkq*TXk>js-<e)HC5jxXcieS!Q&-nHozbqrU+{NT_CLbR!zG=1>GJOGAr&O5KeoAz?4LKj^ZU`EOA#)B<-NW32`NKSxbBJ<J@_RnAqt2DMv=naO1=-*Doh5B3~e4Xs^&Fvw?uQ)-*@N+;u>0!21ta0q4|CrF4Vf{-ux8;0xU(NQyn!_dWhR}Nan32uxIp6V?OgUB=4$(C2E@=hf*UyBXC?cTxhhrCt_%LM3usrMS;;ioH*3b#dG#YfI$QT-4S8-q#p%Bq|6#cX0iMu)Bv{<93QG=9ByH{%L{IN(?=@)8DoeTTsxXhgi+f!66nE~A?`OOWpM3*tmfEH`X{V!8yq%^~-ZwZ*CKnNP@Kw8oHAHiEl;6&qO39nGB``f>-x&CmyJUtM5?al)dIC4h`2Ij8>zfFB@al(}xqd|-Z1AA~L{e>>&g;*)q_*o|sgI=m}yF<7xc^Biag^ApX9dYI&auuubxG)DNfGeU1id>tH;B27dZ!&48s_$>+M82rS3zq$bBdVmQ1cUD6%I+I7LxlnZlXsTP?uVBb%Om`@kbDW=Gyei_g1iSz)Rn(WbF*1%zkJ}!_i}t6Ueo>8##(Pae4!@a4)0xTXG_D!EhHA4@H{~LO@5_BxDa3MfqKS?&<E4|R<(fDw#%73rlKnt>5aWFxWA3C=5_WSFX-xh(oHxyxwT;ZT6(jSt28F@IoyVil72V8YAR7$2dPkqu(NPTX?#{tqqu}$-a6e*J&=~`sT!`Mk{$V^L7JC6^HjgPqB#JVDDl%VA0)Buq-c0dp!d3k-|GjqSLg7lD-SG%$<0cWjDoFyt0@Ip=5d;hZg2%?EUbXZerjhkY-r#usd^TnXI|eBz;+%w?-9i$ZyLum|sVf96>KX(B=>DA?*f6-e4pV7#Kpek_0a5iqM2jlt1vpW1SKon#IUqTha`v<adL=w7sb~2Yv{QePT=qv+*nndkxa)Asj2&}3%@Js2ZUoE0T;@I4AjgTzs6Vzm(+vO-?gW=x90f#7bIICOeRyU3^6*wMvbHhs!YP+sI34}DBYUC7S)(ycj4{0=h>OffkxJw3#*azp4>OU?Osv^dh*RH@Wn21U&AA0C*O-EiS*wod)|jS*VVU~d$`5?5Oa*s9G7@|{MUumvW-NS`?7_a-nD6iF)XZjJ0SxZu8csEjp+B+R3`H%Me527iP8!O$_P=?X>sOKsY#;|IGnQbVA>T2jVjNb@WQj9(jp;Lw>%cx9Gc8<5M&$dZV|^*r&vEs{9bCdc;9!5Z9+zA!Pe~6G_B1+@Io3CBqB!b}`g>}hHcU8$9#GqgZpY{YPp(>!WAli$l-J(%&&LRZhXjiqnn&Pbg~fjSdqfq3upH&AWUv)1wU(JqHc$lYQjXu=T;N}sucxKU2Q!q;$JW1+rojW%g0EazZTL=rT+30qX0Q2<!5RRf^G}qw_bdK^KO?cIB<MwLrNQ1hi(s=3SezvyaY`mCa}}$K0v8@_3;`1|MOoX+o1qvegoKVZJWUCZ2q7?K=KT1Jui0(|Dl<1#|43=nhuC^SMj3EB64|DCa~s7b%;n^yAtyUid5TG*k%$Yd%mP`ZQG}~$Y{E5NRA$px+BV%Jfcb`zR+sN_JCKQAEHnTV$=I><_QbA=^-JOvF04n3@qPr@r+gE&{1od?EL2Ejeh<h~Uk&ccdIy_9i#sJIeZH0x7b)kR<)qLYnfgwfukcO*_>N<)#VfSQ^*ec{Y&>9Lt}2b=_sob#E{X}cknM*JdqP4#tGa4N<0=qOt9=n_tpF+t7ziB6UP}jps484(pK>WM?5yqC>3cEATHl=_MNwBclwEnFyz8}i7PfQE#*DS6VgveTa$E57C_v}a+jp<~|3cghSt2I+l?%J83JIfb^r2)k5}VS8fWps>%Mn)v7Vcr?S1TW$cB1_>#f{TE<6+H$rXyKN6P4Aa`ES|4&A2yzWz6||TsY!gaZ#QL!UTmq5caWK@4FGM;h8`Gs#dZmN2N$Q{#IctHE%qjJJ~Yx_Ncrow3hBBuuA=wlmV>gf#55y*=KBIKlq|W!7Mqp_vv%>^pv&Q9YBFG03=S3M$cEKW88-H!jPWSY~?R8sY+&>&WMtX`Gj9Fb$`9t1=)?_Z8mQyN*WY<DEIkbx~?o51Y$T!I4htEIEh;y^BOPMe{eh%*1&c<iI%h!G#F5J^N`Gb>~mvK=8T)&r82`^`<=(9^HfriL{0S^4n^+^E}Y7N{G$Q}pG9R4{g3Pw6W}T;CsQHSc$p0DM@z*oct-cQAzh7C#@lIe;y4cR+eC<S{!E48QT^v6*{ENr4vBO76HwZ=q*UmBy^<D5=q5(rBFq1+_Np_OWjBA3!hy?K6KtsK<W>Y^oz1DlSXYeQr<$(ag*mP^RRF;QJ(!)P1PHpxW!M-tYAM<i1vxvh@mXdd=*5udNElBdx=@%b^$#|4NTp9#{4FZgmjxUf!b1qOZ8fo(ciT2cHR#_}D0(K_1PuDJP5!`x=+k%x`LfNFtpwGU(C-m`HZ-)6hR{JPSsR}0K>93DY5Iurd1?lmM)BpP&+<EwpdmuM96Cn39Lq^av#V7)-#4kOR9W7Xt*v`EYA*=B7lC7BQ!((hA(`o`Aj=|ED@qYX)q6G;O4@g3Xi86(`2gte6AGo%*<#TE_?NM}i~8)a4Lg}b){xL3TXhkbDC9+$#TX3iT9oxdDRUQPM;abZMfucsvV|2fJz6b$vSe{o>}Ao!IEvZt&l%9)>kK3zqN#sz^7Xo=N1g7gA63v#sl6pq+M?-&q?jJJufZ(JD9x}#{-L|8kx&fdv%19=vB`s}_rc2zjqUx{%9#SZwXu(ZSY|MLtby}|OWQH2lZmGSkxzI-N)_;MlZLc!ssT_*ZE`G~@7ix~{sZ}iEO7cNlLiDX(0?#%o4+T!ysci)(mx}Og3xpg*kXAC4@#$^WE<%rjj1zozdz;!b!7!*OLKB?9{%%fBoxoXqYln0W__xo<&&X*g4dJoY+}K_Q^=Qsi-yw>%{-|TD(unxG>Y{IJC6&cVrF8AT12jZm2mPlND`}ctktp#P8LmW+m*)D-6CgQvn)aP!KKJp<D1Mw#|;`A9_eGf`HXV7mWL*bHDDj;jU1=aJnTslhA3wS$XG~Sr>}?Ab|;LjX&k*1SMr!>TU+v4V$H1(kZ7T7{DN_Q)l%Yu?Is|{z%OPj&(i`NU8qJrVZ2KPF1ZFV-)*b$gL!g9O;Ivmik?SR-v<29X+VmA{)Ae!aD#z+`6(VAuU%u~PYU!r*pKPnWDIAa{piY=ki<`~=9-|7t}EZ(oPj~G)Fm8pE!+&}3^{`ut)VE5NUjn@ZuzW7bNI+cTNUSYu9mR&Oc6FGu7>|zzQ^Z8#n*CZjMU6HN4xHUp?sC`m~{98{(a!7VzJ9gRCP%Gjt`pJJLroQDL^M@Qrr594er`;A-o}%$cP4miiyiGdOO{D%{X%LA6w?{x6cJJTL7-SR5-c@YT=!iYT`l#SI>LXByuiYzP9+)WWBta^lGKuk+kqbR0x@9^4eGoA8*?6N%pLCGqsdNC!P-on{5*T0*X5W35P`i>w^{)LDF-t3{s%N=c?jMafUC$S9leyB&q_UsTCpQj^&jJYRp~X0_n0!I_O=UXCCL>etR|Zk=d$f$b}`5v5<wxa&7C<7Kxu`_mi2JoXiIaMys_(#umkCPkxGyd{w%)GVNV^VO=Y3vSb+||9dPm9NT+i`_eT}WuOq76&2>$WEx!a2SHYZZ5D4I^#By|YNNSUM<MsD8alEj)tQXu$Whg&Hc1GQW>W^n4bTSMbf~f;Fh7`XGvNDbcm~{1%w3C-<z}@Izve2Lf;E@h9}9^Huxgo?qu5vtm?+jDCK)))Xsh^%ZBh=LJy(A$UgpB%g0}tPPcxTfmOfEdr|c+1BOehKzGR{JO;*oyN~bQXT*c04L(6DuTz8nTUqIcPr)|^UR6v>o7YYkdfaJwqIh~<4hBy=yJUBtP9iE9V>`9KEj^%Jw!-h<&$Wl6>XckA{HHOktU-*b>z!5A5hcD$R6*c@Wt-As-jAOB)^0~r4lVqIp6ho615gYKbziSn>p?-m;Y{J7!{EiB%E30VTerql1-pG0HrNyhwV6}bvB$vY_9`ziAMd$&KXGVvJXa<)22vX7YmxWbkO5bA0T4Rrt4W;IiTN6Hg_>6@_>{)i`YZ@usNxhS!n7i7M>=+ESR;mFr$1Bd~Q;nZU(qTfi%gIbT#UhGIKG+}rI`GVhC2qm+y4}Te%!*b}@;gNAHDD17Of0kanfM-4bf51V_Nz7CR7{asX!}kl#y&DfkHbJ8RGxRV?rI<#UKP#sjr&;s0g73E*gSnhIh<(j8=;_WcdB@=Lzm}QWvntnP@)iJ0$n8th-phO?#qARy#vr#wi9HO6-C$Y_JldYxE#L7U_VYp!+w2V2yrBo;(4yEw5?lxhk2dK_`%ymhw*MM5NBgpm9p9&3fss$y3v<!=&r3{SqPoFi@4KU8I>3%s3%V;)owyA&NnO+gT*u+?~pWv^vk@WSIB6R7!H|1*;1oGV`?oa0n4e4#7r6eUyyjq8SMj!`^2+&(H26z2HQ?905O=7gyI(B#}Uawbj2+$f90}8l%JaOt(saKh<3Ms_Dt=ks%uB@G|AbRq?U9}i)vofsZ^Cs;f<ro<OO=Bh}r!2AxS}4oi9y&coq{-6@H}eSSDewH{=~e$49^z6@W=W7b7DpP6Le5F5l*?;UZMRaI+s}2vy50E_lqE;59OH`|><O7B7azJ~^d<)J}HY6)E2?5xGNA-fIwb4wNDiE9Kg?23-va^4AoDyR9=5TikGT{GQ2!=d;-~kaBa87QZV0VX&4(^m%8XeChkgr_bl$qf&ZqfvWF~`6p!um3CH+G84HB*GUF*YSLPgG2<cN97hwk)MQ;3O2H<Awx&?Qp?knR3OW_*uk2q^kUFH{*L6-sxY)V)bVc?a-WTWqK5_^euyj}sLZtDL>8zg00nujU!>yU=N7uP*o|1iO9T6cRqvyv(xjX+;0P-8(gU1^Fz0=x-G1G6!loMLOMHio|8-=K(+<Z@vz&66yQF9kL)18Zf=wa<82T*JhWSFsj{9rKzsZu@{ur8=*0|cQcHK~B7G|xKepfM)6XDnD{6A%g{tjLt(j?j}xNQ#^akY0&^0U9-TE5dwM2T#qV1SuYRyOI?EBd}x&U<oa4!d`#)cY?8ng;+1``pMW-!eae7)GKB=C%^^EwtMjDh8o|aWty6&`q$axI^}TPdc4slk$l(g{!Hm(Hx$n}TUhYye^P}y>k!3Hg#wO}lvrP~$duhUGU<6JPNeN`5J`+blvHO2C2!~rrs1k44e2+(_=~*QC-KD#VH5l-i=XwU%G$;Y4P3m;6pytTM6`%pGckO;RYe-k^5DJ>vOmkC7aWE{fVocyGQSthr4b3NksD&XsjQbgt-Bc%h~g1nm|`CZ#7o5$?(JYjMa4O@Rv^(BjX2hnM1ry(dWvh2;W28kJZjokjuv=IV_zdRTH+0Z2=h<OQu+}RD}3)q%$Hr3L(b{%cNsCZKt{w={Fe3L%idSGP#iD3bQ;NfSj1uJ;sAZc5->@(wGN32M!C{!lh@TadwUT_K-w7|S-O(<6UkzZLtS__sVIrXKU!}tiiSS$S5IKYhaUub+!xn)u%wV!%-%^#o5Ka;OOG=O0$W(<t#ri({u%j^^UGwkv*j3}9tDsaZS>;7*M{0K_~@;D0Uyg=fN5|o^&o6wUyVp&J*|3%KAc?~QiCE%9;(^sRg#)8bCJgu7@A;c+_8GAA9B7(HbPudIwQz;2yJqh;h`b@w5uVDEegPp(1L)pSS1vv8&RQ97g`ia8-<T<rt_9EquwVHoQ+JjbkHy-&^ZzLGf1foN@|n?+CY(soAaZiz~z1sNO%`K??8&sBYG2O7Y;X6Il>j;5gzG|IGDYI(vGb+4UnsBXI}p#?6O+XmA};r^nn9Wb<VBH4zf^0Z)s`(NHFzj=>bzE5@r#pB=%ztgz)|nu$S%Zp<>**;Jeovo-9i3y7{%Cd4SU%)S+#6kg&TiYy1+*Ne0KU1~DnJ=cz1PHYVgRTs_#x=pUf*<@abnvx00(aPYq8hgP#QMzb|?<cT<w*lhw{M-B@ly2@iW{LC#CtKuoC9-tppib(+?dG}R<Hqt351<5e0cC)H$qC+GP7cIds6(3C^zQH%NcZBGzcDi&_!cEEE-xv0%Xd9yf!k;~q<&4l!kDSdx_{J^*2*3ZpkKFS#=3xo#W|*O(6DE!)>0}Ta-0{R0y>E`=Nrei~fag(~$9OLj2|mC;LQXZWT?S5#qa8mW+kK6BhN?G=aKC|EPb{?b_QxKrc9d5mkPNSs9OP;g-pC6MIR3a%e66tO<pZ?{nE6kkgSx@j8p0Gbibz#jdhRQ*!b=C08Mfasf02JG5#s^Lp`Nwy!r7dYy9<Zn;BL;vK8+9?V`YdbTHJq`mClVS*)(s)SeVOszmWBMC5t;UJ#m!bhHqP|nht`!J}1O{LVg>izM%{ntP*@z|3GZoO(o+uq|5-A=S<w471)@Zsaoso+2zy`0teAjTE39Du>xO=H?n7yaxZkPpJ7#NMvY=TB*EHeq$j8bZbXa_jJPnysMbcix@X>PW)-*7uvY0ERn2-Cwxu#a{SkW!L|4>c`(>HlXkKkUoutRyoFsus3ziWx$7yGQ{ij$82m?w7>D^zJtFmgiTvOO|+5XGJ8K<So{fwhMl#@39X;64*Y%wpw)gAYelM3ovP<Yy^q)PQ9wDir3nx<b9_gS}jgjGZ|MCYy=^7pGYB`u}vo@ke<93K`|M6d=e?7-4(Tv|xA<GDGYcGYp+5qPpea#mLuNKc%&aY6OOCk}R76K*jHvfwB9gP8CpN9q{<@Z_YKZT~UIK6l`MJ4W0<2B#a43P$8EY5Kb;%cs&0pOa@gOa(v={YzB)U!j0o1zUu?;kHnSgkNbo!GzJ&bHbZlBL<b-N5gv?TcXXDdsM(vucLqS!9{1RYi)er$c1(&t|nV0t$Ciid>Lwrb}5|gc7g=JOjtS7j-G?%Zed@=qgVMtoNAzQyb&M2lVK7~DL1f%APvbuCg%zPhx8C+!T<iT$|CIn>MO274(YFTE{*t1fFS(GOH5fP^%>hFnZ-y-OAmtQ{PxO@v{M*Hl8{VtN8^$I{XNW7!3VCg*_{A+_QQZGmA5xiONj&n&N=`k`7_i}x=F&T;XA4^)UZ@y5=Xxp`IfNH0LL@%_g~%45fvBOY{k)%hnqF6=9g}JVx<JP8}R}HsA4=g-|0Cn`cvRI7|f*xcmA#W<%C7E(+u+qG!GQz2?{;)$4SEJCv?8|2rsBS#7{=ZT-&B<{~}(9r6ZF?&d`|sQm!qjd%YAxX~~t7@{4!K-NtD7fgJ^gtr^o(0csHJ0nD1MYAHK98nOA6vBipH4<hC`*A`i&I#ryCKmt>!dPC(F8=Jxck@t)`uPE?}UQy}XY$F&k5xim`#1eeAZdw)qAS!0!hT~K|oXL2)9s*3&<#A@=S8Jt&7>`F$SOY85-l;U1NIknMv;tZ+GVCT1n#c?GTrd%sDi8fy4k~G8K@4p%u-5PCH^sSvrY*e86|ukokPsixBztU|-8RKj<{J9K*r%;N2~3Fo{)bwnCCX#9m?3dESKAa51CpiCR9}I^jW|;ejB-^FWrYhDl<zwAXG#-%BuxziB~0%Ciz2jU<%V!-2QYcxBKMujp%I`!jNY~>DEaXbB`tmZ70tmjJE9~8YV&5-Qk6kbls~OJI<^H^S;y%ll(in4(b9)u1@vcR+Mgt6QP_nndPV*;7gqIB8;yTc@*R9LJH^byUc10VF_bO@C=%l)s&<oe{8$-JP;LkZ^QWNjWxi6E+7miS^l2V`$k<t?r)s6-r8CLF<ioQ5cB{x#yU+la%k9P2h_E1tBg=<T*Y%9j-=bu#>~u(t&9oEhwFo#hxuBOJy4mEB68wuf2tE;T9G*KO+W+WhzDS9Ew&`WS4XD+Dl2GsE&Y(*Ejcmb()|EW{ctzrM?d>cG$FIM<pi*+6vW_`8KQ0KE>KDi^gi1432p6D)&6rM5-{0Lq-A=69GQ7+D{#hImOUy9MBO-=cxA-4cT=F`<->scsjQki-5R<N)0;xVEbD0_%e(^7Kf9H{kcje1E{&Oj^?12i{wa1rN__he{>na!n5)OAk(kOijQurzq!A@v6%cUpuRu|IWUoI*?P`mYG0?@c1tUx;xT_}G4_5lELB!8APW{*)E(?NC)_%e_iO`|wZPSky7x8U_b3K<+sgvqB*7s9?Buu@0-|E-WwZ2+bwV0cflSdhC#CMb19z+UUpzbpP<!al2vagjcM*8<lN1@7HvzE~c^HE}#gq?t1GI6M$Q1+Te@qjU=lP_EwT`0YlU&lKihNN(l<Dp?QHw?x1FVU{EKLvgAC+CV0+h9~M4be@dh5gDIoHNnGD<IyaK-E;%vHLv7gk|OY*Trx3wioxGIxpPJxZv&m@G;G|_GPQ%XS+~j3Tv7C+GRDrAGnXdYSITC*KBamKXFGV%$9j|OcPb+gM3JSL@gs;Cg_fs5Eg)y##+&7xnxfsub~cnQZ5Ngm93{WzSVc=s!g@?V%<1Qe<TeKtT~3H;YP=!G&Wo1}5+ua)x8_9@z-XF9Vm9hHaR>^<l?&njsX=3FI5^J=NpjCtic8%vvF~4%#(S`DY5Qd_(VOdza27x=eeaNV2JIa<IA#%#S6a+@r>F3z&fZ%`(Rv?t^x+q*OL_I~Z-PPsRM*JK1?`5AyfrXnh|xiOX89bCR59@5r*{Av+VrxfAsw)wGDQaoPCav6fz?F_tJ(_RMw1CX{37U2T?FD&vuOS#XoDHapY;#}MX?+tX!+eIt>b&!o|zz^o45JebZ{xNRfPg_5v$z76TRes8I(^X$&^XbX<m~$IB16imq4c7D_8j<HEIv#G~b(UWeC`ho=D@THVi35vqH-AMFP3mbD_k?$IYx?U&1diZuY_N%fiRZA`myZLU`_!xDFFAo_`NA>rr8+v)e3&p`|Ksv3utshAx`4R)6l+G{$R<Y4(B5ZwDW2y|?hc7j&3lU;&iapg$uDFmL4)pt6@s*}WZ5$iPf2;te<OJgbN5Xym9%8Jz3~JNU6wba~EAQjyWH?}M3Qf7V`2ysQxg#1uN4_}S(vg*_C2r2qwwcL*(x3xurR7EiG)I!Bi7Uu+kF1d@s3>Uv6>)K{=DAvNSpH_mR8CEzq-shkt!v%>`>E-#M_vZz%ew<9$l`7{;dh8`2M8prUu;ruA}j{4n#J2UGwrt!q@CrIH<X>pkNjfY1y#a~&Fz-(jG@h`3dKvxHTt!)fIZA?gGo+pD@BOuaf^>%6USE+blm=fFs&h7>Q{A9Y|kew&l_@51ruwxh=ae?<JOq2!7P~F^9GMtIOtb>D2Y|~IetH|tKpx|y36A>qP)Bl}(E}AA8Bxikb(<&onsRkDCLyn2;+E8aUhaVFYy;PdzGSLSxrPx>;l7`if|8g*r$As!PT~B3EkgpY_%u`ZsshW^x_=80p3&NnX{TTYgQ9*HWppih_4*I9@WOSU0wfa#Y=G1nIO)!PK2QgCX^&;fs4;4)W>^j{$eznUi+{y{uhJ?H!z6{L|1eHw>ZYYzMQ4mB?1`r%g@%f;oW6T-PCV*OFoYRj%Z#=?B97Xc~q8QXdqjxoJNaz-oUMWiytZREa+dFDQzhR?tv#@C*v5rKP-pu1S#qh@=M}i~5_S5R1-Jj&?j<j(RN?U|bLa<p;!XB!Ay9A>wL=(p|bgjy;Nd`cY1>zi{6TA9D^B0Mj_HR<lW3aL+_!-lZlxb#b07wtqCNX|ufXE>BlN#b+j!8htvBBIx0>$-V_vU?Ax)^i75o5gIhF8fL(<`4Wajz}{3AGUpkk+T(rV^<V+tZGU>t2N>qCskv$IBJR_foMbA)&Y&Sc^plRDyL<z==x5W}6Z9%t;W?xaj?bTCB<DJYUfU&E+=d5*^+TvCPNfrWsDED}pn)IYth!E@UPq+>vnZL*$5tC=dB)E+<j1tcgJiyArmf7&1Dbh71FG3_~X}bCs6n8>n1~hSaX9)dW?@f~v+gUs%ubg$4c>D0(^4%rL>}mdoVy7U}>Jh?W%L>!BjE?;BzLSV%G<rQ-ePHS1iF)^I*L7}AM(j~+(1HpWJWa}_R~EAMW*8W8A(+h0&TaXU-+-6=F6BFQ>4xPdESb5{PN*iV1sRzoe%sSB`AZ#4%OPeH1TSiv%JBD0pkUscE&y%3RbV%yo!J#yj;ZGEYk{s4&=9fY=^3K{1;N5$njKv{kK1$ZTqfc67$j;u9xfN|<|S%BbTJW=Q_;N6xt1ygwY`GBP0?M+O1R-tJA)KTE(DDXs+!q^!JXNv5cW1tQ0LD}1lYjc`9pv@5qHZ!*G((Q2!43G^>;IVD4@U!7@n<?(NO<aSim2fl^<}^Klz*ro-g!C!-=tvZnV#N3+fAj>1W~*09;6jL_pl=Q2(Ams^h-=t?eOjc7A6@;gTfsVurs5TiV<8AFmzh#Wq4|Ny(&eW_OMu4HEYgvX4Crp|3X-b}%^JX*3lFwwBX@KP-0(MZdX1_kGIZH};X=_b7~gDc^rZhDTZyo-{=&q$B7y{<jq^cn6qSV_#Y5vX+@KI)n4ZR1Na7=(f|qrsKVk>+hSdL*NC=3YL_J;QgLopVnXRm5hPP)1;=NpBg$}*%rnH~xrQl<CN`#uzC0{5%E#p=3d(b~30~->QZDjAo_mDv^tKCcN;2D|43URZID`im)$i$@k3rcC_$Hyd{>Pm7Ac=$LBU;>e`2fT&zOEckzYZlQI0$E!Q^`(U-v~aa?ZTsw2??R0=Xotz^NI+2n9b%y_#u`F9F*w`MF$n<G!8R12N$x4Ov#s9%r!_*E#ZwB3N1|7OeF{FKK-xlW1Cfz(nH?q$`YExy#)K_c$#XQ~Cb<Ep$js{{pxZfR`bp+RwtW<8cB@?6hWwNJ1BjXx4UIY>v+A<++Ig%?HUY~)c28tU;;BPF<Tl?*KXf52+MTS;+-Yv(jE*+&_q0sqEciPM;O5ZEX!XjAG)O*&GFaoAfJ)MT9PwS1>iiPJ!MjLu(<^7wnj!lJ{*4G5fWrX5oh#wE{2LEVqd>7mL0_;JWg8j*dHjGV3LJJ@VZ77?z4&Q~t_a0pr{PGtJWEi3r=?hZ{TH;TQXdiheC@_u_CKiP5;*M3+k}+>r5oa++E`e=k>VKrw(f=;9?4)CKVcLN!9#q^Ilm%$lkQGK2@%VIO5$B!7Q&eHuZ$&8wUWYMY-Cy3ApL<lqy=Hu1~w1lJMRZ$p(>#9KdX#%&X4dXu$fn|wAal7iCXuf!kn<ACP2gyB!K=#X;$bJbx3id)b+vl?Dp9%u4zs;fSnYxxr15;eQg(bOnARB0G=EKtt@7a){xqf)Up>8z4Jz>jowH1<p@_v4cz7bx49XPHch{gNa@wAHo!lW=(_zu4Gn<{ruVOBrO(<cJ4FX#;M0oH897c^Qs7w;kZ$D8-i$FO+p$H7_g#T^tH<K$(*s&}TEarT$@;6eRt9O4H>HP1bp?|Wqj*XMVJtF|!K*~z&$J_;^QC{!ABGgWzpD5*RBFFMi%BtC5h#+{dA6VJR|KpMft<7aOHh=2J~J128ti?tc9FU`r73zXX9zkADG#0`h^1&wuJ11pcpF*M-wmd=`Gjk+;_!Os=j?<iRGm`^@7IXw3+5Y@aTswhauO5zBNJwnn7rAw96D*6QRkO$nkcdL3Hg>0fLuSt{WZ{_BgNLyR48Xj<M^4!;o?03T@hf7u-B48ohgLTXf$I0rZJ|R8eA7nEkeQ6A4S^J8#^d+b#pEVDAF7l*_w&$S7@(}fNa@2q92GS9%?}5{t$&Pj-Yx|?gTblW(`=XbfZj|LhyCAtlenypMzZR-VLp}E5w2ZlM7J$n5Cp)1*oygdmoZ2D~9mL=tBGw{T{Vsn1hLbz7etb^l_IbW&R{}rl#To1`Ke?nv58iNo--B(cJhLOa~6U!x7sKd9M|J?8c2J{$XMvCPoM`!t55_z}0E0J}P$s3l<KFlPO}sT7UO<vXpO~Av!oM(ed}j_j$4|>b^Aj_3Qm|<XghmZW60}44Ix960>`<$6j6iCeP<0lin;jzy-Out_+SrkU~9yALM~0yC!N;k6l;Xd81GEdLnu%gRSWIJ|u4w2xpsAukm^g_Bm04)FItD)k3Y8^e_OpKkB+5{mEx77K)p+(hivJSITQwmbgQM^sN_kaHwR-=#cf(=`J%hZjOJ<RRW*iML;YX^>7iXsm;P4t}}l}5D`Z2L(E=zL*mNxO~qTR`^`hMuhkjpHDE@0cq2T}rK^>BwF0ORd7(^)uWka7T>xwc|2oVTKpYirbL}nT6P6qVSG{IYW~C|8el|%Fd1vlkg(69t=5)<-_m`Mt8vYLJD^|s~B+VB@drwU)1pZ!r`PI`#+}5++6_)@6^Gb;DO}@~XAs3wtcY&&JDHH{6r{h7C=u(fmMskpZ^#0g5tdZ$p{P=!_>+WM1O{{VOsb_M=c99c2d}=f9o|0oIW(JXR(DrcxlXFSkgol3?sl&o%c7#*xgzB)pmgGR@mPOQnG|@f-By?&h+#OO(x|z@dq#u&<;jEQQL6dX<JhG}0*1NYMuj{gca(uE8?ensRjeK`0LjX9a_F(=~L3{WvQWG~&$X*_dRDhgel{L6CFor;InQYcWU4Y|0#N@E#HUKNr<GApWUUZ6A3qLC(JOP9j9kaH|GF#1xzBu+L?`XNH1tnZ9!7wxi8$gY0X5`Is8t`&F!1s8B?4_cx6wD$6M~*tKOycqK)1WGq<Do{}xqR3<d^!s0Yq4re{3UDJ(K3AX#NxoA#|Tat3fu@FwX=*Ha<n|n@{5!}QA4C{LX-koqFe|}Ov8y;AJ&H?9RZzJr`YC*G63O`ZYCBqVT}TJxQ=p(KiklkS&{t?%O=i?@IihBads%b0YY*p_9Tajah3%M`QRVojh8^wIE7LU`co6-18KJ`*06OXWguG1)p(TPJ!lKv*nyD|s6<m6W6^DfuEM}Jdr(^gQGhAx2zi*C^I@(D;Amdo<ynq}Z3UXmx4-@p_!6|N^ue$yw_&F&8(9rSGBQC1wpWPVWMiTEPlK=gPdLlwBpdzp22h@4FPx1=tU!Dj`Xy+U5#Hv&Y5NO}&~yjU4E0~yRtZMYOSQF%q}p~Nwf#DFh?;Cvuf{xV$Etmn0C4Mx%X_*vrN~&0Kfo~2Xu=L7wrOJCub0oY<8)jDtZ}W)s2mVt!*{}nV6B^Zmv3w*Bk7w5v@P3tFs+I(`3Be~cqlRMSfUG_7mWx;B%KZ=M(a}ZgIN*+J+J^keIlPlJHYB(k~>CT&itw}2RZbf*A%E8VxHu^0Tl~`{m^ORwe>`mXE<)D`p|H{t~QUBmYLwo=BuJzhV#F3ClpqLt{k+jM!j_eu1MMalUFiHqx&Zi92^MD>{kwk*)@*<yi^@zrTBQ_NY2<LidnsqATob(P!rLQX@?cTZ?d`(eu8fVk6K|ZILn>Lxb*weDa5RoG_J}1FG09ylOhPFm_J4%O^KCo6~c-fE3fu_B^%OhK88XW!9>|k)s|LoQhUT)56G@(C7O%^E&q5voZHio0Msa`Z=N#g4^@kxCfE7QN%>t9pT!D~C}m#lS%MxU)6*smn)J)RYF>^_M|nZLrlv`CdhN!PjmXl+5=L$nSMNC;11bWk%4bG4k~2AElFbDo7g`;r+*2(3ft)iju`mZ=&Z%R9;7i0n-Gt2qe%bAXkJ=iG($paaZCwKaM+3NLnVrj!i{_6y0LQ20x0O9`TJAQtCb-V79ui}+fw3^(wf`$0%Mckxcsbs~#r6Rs=P)SXYJSg0Z_Grf1_@gBWNi3FCBwO+NdnQFD+XOXOSd6cJoq395(#&n-TuMkEUp(Bu9+*fPzr3gjQ|cDc(h5AO_)P$n9g`vGyxj-oL(HbI{h@sf#oM-XSNB>FUOWbuf~O(-}s`~$Qsg!9<ZKCFY3*427_&W{%klHOwzzz+;NU?fefbVh4HWPe;wBdKuJmi_X`PK>1SX9LqOpjELcUv&^J^gA~2-L0u=1&o4N#@A!Jx};+XXfRa{OTRmug9X+Jb+QqUu9!)I6ao(W$bWhh?f4;!S^rI&y9#N5|=pylc>KX8l55ET!MkU&y;PGk$o#0p}xcE2YA^?YE$DI|K(t%J!_G{JS>q}K@N@L}qg3|S)c9ubV5W{N^^wcjc;ob3u#8BJ#w&Fhe%vzUfB#x>m)J;j}rLbZ_70PwdYETHQ$7|FX#3P9L!@fsdo>H+2oFF2^fhJHW!12qA4N3CcSGp)hXQCPJ6ptFiPnuic2uIQ!co)LPbg}S_MOLo=V(S=sD>q~wyjsrC{S|VDuWH(f@^FLFH6@hF$8%np=a6EwAZXLlx##PO0L{ho^e8S3s*#r@OE^WGSH?)8p<@=Jbg7;ALp!ksyHw$7LY;1=PeRc*Phe`0RKAZyV*fwp;)>yYd@}gK<Rjj(*9mf3{0e)8{$Ugl~$1#FM%<<6T21a))lp#6&3vlTDaXR6!_#%+#)5AR#(!d2iOz7MWnoZw@12%!;72s5|7ejIj(QF7n1UQoN0{sE7x{?yx$PuIlrTcDKTvMHS&NLT>4xhH8dW16@yE==Yg=$nBjvj;k7!<*zZlYO9+uaHfyWUa44*u)_Zy+hn%zZBifvYp)VwrrXZ(|_I(B#DI+y4zE!9%l1NFV~J4Ykyl-HZsa(lDTt2{rl&GWIZm@|=VdS##_bRz;s$XMbFVwCWb{qmY6kFleEeTOiK*`vCD;gQ4!=l?3Zstj=g`P9}R4&6%fz+~<E|tH8)9Kf$b{sMKhltR<ci3^dnT&II{edlY?{8TnkIkVuwLG>SVnD2Jut_A|9Qo`xJ@lic9YKV2m>Nc`&-q`mqwt!ALZj-&{xHUq%_av)6HxyXSqL|b;`kR3>J$i5~A7cLufc>n&i89H1XNZt~Q12Gy%>ko#iK2PPIhzt?s4=2(ZWI>!1N>K`&;GT7d!@-mEmN0cJesEL1|4gh>!obcvr3km?lxmyG0kxh9&nr*-L!Q$F>MtF_!j-PiW*X<Kk}L2VqJ7D*?_l^ND_#~7&}8_nKAmICQoVzDM<SWdysyH0bhxU#6XSB+m`+zjK!vdgms{ZlGI%siw?<;&z*)wo&XL<aJp@sIA&{ofLhw_*%vxE0kI@3)69F}C(M#Dr1lQ}*WSnT3yE|VqR_ACir~zN9tjQioF&8~3fX*PV7Az1Fu_S@rI07x9LuIC<8tED9BN3B3pJagVbQO+JC&s!43WQsSZabh?lFL!Y1V+}Tj4atN1v4vh`+&d#>$;z4c!|Jd4H>&>#MifUwG_X&D`Ev^eY}x}Nu|Em7XU1|^Ni7+7pZ0hRRQ8f%GCymhMZ|cnW`q9yMh+GAoYS7r}^JDQEqT5sac)M-e7Bj#{xr_R#(jU>8V`7K}XXvz2{~fs{37X|9Wx++ez;@ExXEXa~C<l@g9JkSP<AN6dKfJ7b9kH@i1mItSC+R?1A2?rH}Vo$AWZN1$G#uYUJp+O~ru(0Ckfy6)Rl-)1_uoQ9CCz9IGjnbGe~33lDh~5E+O<U}~!ItKtov=K?}zyqtsq;hw=EDqwbC#is0<N6bxT*Jk)=RA`arkB79+Ku9Av5d~olGCUzr>1|h+P`xEFf(oRP=oG03CDouu0vCE&5YuB0$bt|3O+>miI5LJL-MolJBnlPZG@FXlKP8|XBc7aw2Hm6_1QMk6Z`1MVK*;S-<niL=;CeL9rU)m>K~$JxA~+?teTgM3KK7%D5b2|mgq1n?@$dh~T4Btnu|WP*38Z&j7y5DwI9}Y$L&XzLnOow7lL4X=B}{1|Na#Xf@R|)8b#>9m)L4x$AS`G~CRc*CKf9d{s5fXTxS29wLPR?wHWw>%6I8~6%ynUA&{DDgtq&nfM=vm8cC_KdY(A%Y@jX}{Cx)=C{oG<jWlJ$UGqQ0>0%C0gbw2}KYwuxY7vVaX<6qi{7ftL8O9I&$wnIoY?-AgIDODl;G=goOUNL-C0<)M4i{FTckP@2EVy|GiNk=sup$3*+%BRg23_tFAaTIpXh6~ML=L<?ft=|~)?_;>b)~2I;!-tC)Bg|47Y;9C<=L~vG7IG_>Gy5>DZAF{ph|s#7%qnc%O_+}`r%bA`JyZNeCeA(#uHo!)X!Q;@1BEQWqfXnt1ElEDrfas%8)$&vp+Njl9ot)5&75f^8kPv*hw6=s=E%i!;@y~&QUP`pCS8wGbTn0GL@X>cD9G|nIBS`%S_I^Y<Qk%6-w3YjvZL9{D9^}O#mh2ehRVv^r~`vFxoH6<kM1Jo10qo8E9WbDpdBU^aHbahxS+5TFa5i*BOnr<cst{dMknC8EA%=lS#-n_4H^Py9fUa(!nOzujX0ous#&rWl4y(u!;SR3owpQ|9y?8n5Kvm8(MK@Ey88bYX<R&^4)*c~;Yd}No8bIjkw<n~mM}$#xRiJi_XBPV1a&BAbQdepX~lfJ>Iq?yvJe_WG^yWxQk)JE^!ZDtzsJNQAWcRewbeSyG@=rWkd)^Tl(q%o`BULIGF9$2Y|_E@tBkbgdbeiB(e3rzxc20ZSpoiGAFb+k(7DRS#wZ>TX3JH(yx813rp4#dw8~Of7`VI#<S1=!+Z755>Zci)8GSrW3?@W?1kLW}caprv47oFhMLu?5LWA?T#ib;Fi!)3o=Oje4^=s(GyteymhmB=-(6rMIAbyN$Q=Q4n6CSx&dN|>B{N^&YO}?djeqcbrxCxHVcd@$B!lz^XDsn7l2`1IOB8~hp5Ca(2_y|b5BZuS<eD%FIzGojo8X-L<gkyEC9DNuYN&~SUVIPtclmW#gCdy5Etp6K`upRdERY|IRPl`;3U~WYv;u?ia`uYXvzvm=pHwc9Eru7}yL}@L-eQCJe<($D2?Z&r?_HpA+9mflLU=SX8=Mv_;93)ja(bTA&<G!3Y=^v}~VdsVZaX0ZWmk9(k2a|GFzi_oDj@0HS<Ln`^AF9+2(HRw+hcul*5%t#!YkO{)d#4?!h@lS>4NgO<k^a;c+5EXLIj<eim<L_*Jl_Z%=|0oet$qbj)=zSSuj~qT%R-v_ZiD!*l8G0pU3K?)P;qF+o{2tOba*Gs|090tZvXV7%zni;!t@~;m}&;2Edj~Qkyu{Eq=zizlxHuvlbUQM)JoFAqZ)>GM?}EE^{dd7NVbYVP+qNDKRBLQ5^z*Ac-Mp91irJ&UT6$CsS@9(2H%HknJMHa+VuIG(R%U~xGz}Ihy9CSt&NVP+PsLU7g?5U50o#So$NE<**+mTrpIE5kMHyYD*%tf;7u>;=+5#P<{BlhA0_^njA~uHak?HqoEpksk&at4{Gi~I{l*w#0Er`s?}9|(jBX|zX3ALi_3<2oD_?31_LO{d`+9T2v8p*xbn;G*TU=MZ3e@bQ^F<A-pQt<Ye%-GZpw46i`OFJEo)Y0**#j3*$TwxLdWTtc#2#JnI!CI*MRH|WN}^ChQa}I+1ZnD|?3NV)AN}RWoifJ%26>rOTg<}i(T)cZoKyrue7WyZ6hI7zD<?cwlcGHOd)V-@mYmS??2mo=g|Pe9Y3nmW?!g-yO|{0dW?B>8;S?TE`Gl*$ASeD@JLg`DK?EvmgUYxDX^OW<HkKJ}?XCW5a;u;h|3a1GB)U1!d;(Vfu!gV)nVGG(PXQ1)YlEtcx`!#+fI1IcFOKe~LFE8)V%_~810iIYHy2m(g0`bm*%M$ZI~fWV?lem@f&Zhz7KnfST9E15m+LylqvmGwJN;N6=2MkZCp@gVQzYx^T72mxaPhup-NbCQW#PCuS9WdzBTrTNAdoXSozs6oSTz7&R#-RKFV{(UcUvh&RfqMPRdjAvQB~8_EnFEBmME_pIlEM>GV3&(ykH?4%Umi=8{E|IgPEY$kQ9ec%OGyVCE^}k-00+?13M}53SzOkvg)+(?SZl2{hao?{rt$XJu2R{w#mX|*NI!sK^RHIRMuKju=6pqzb#W@Ic(wjG|j$Hc6-tpUyDIzfa4m2G@r5bv^x8Qc-%y^fHlVL66P3nAn8)lR1R}=N;ouJJ~?tvEnd6zwS6ZfewEzf-@m;z;*L*CgLv;#hq!EVdN?Q9y=)D??L&tdqsf62kRjE3!u*Gf1HNN4Tv#g2^+}C@V*6j}Np<n(1`6U+`isgutXDm11LCp=WeR^W@@mg?G}JuWGxQ4)z0|gx<QQ$Cud2#ATKQ{vM6U7={TKbI!M}6#I<Ady$_aBp7)-mh15P=*L0$Sr+d!hHX13lJhm?fOMwVFxijwWh*L0>TK_Jn9`HW{3z<ekLNtUo46o_N#N9d*Dud=L?<O9_gt~YrK?mZ`4!B6yy(IB{WIeY@UBd~^rwP6nmOtB#b82S*d97I|Qm_@JQI%Ww}yof<MGiZxpbikY2wM(HlZ#|olk?YZJ#x6Ym|NNsL$uxi=klaHeF$(UUj~6I8g2e{ID4984^I%FTGmSy%(Str4lS}BDYd`?%y?A3fS|OPGMl}TQ8lXU4h$13GZ+IRQph+!>95J#|pBK^=8)+lV;64NmPhJ)_ZlI+Gg)gD|tua}R6h3P<`4wHuwE@0Cos;~Y{C)G1IHvOW21`ia03z@J67W)7iEcFz3gKTssI&dpJWFu}Wb&vdghEdb_<>*e{e_0KgZ;eGQNq>R`_jFxoNgRdEj8aCyc-BN8x=;$bzvxJ;`cIlhFjrVcf=4=*6K?5$S8Y%prNGt7x0~{ZMnFm>BpY_@0bV{f5E8u>w@S%=?-?r%AkeHkJqax$PWQl+jq*j3yOJqCgoZ7IsoWH1sSVCav|MVe9p_8Tu=b;R%Z2F64W?o2uzs{=O3;gq5*&v<aO%?!{vYglWlT|JM^5frxKQ~PR#e<OwHI{G^oFqtbBnSRiT7Vq11#JN`yiS(gfn8XVXHpyyc>kqu@MA;oVQO*$JJQiOsEx8eSKH5sM~3CO9|GeSA{<0++b+TIG{LDw)Ea84c_2xwrAs5+EuHcwHz8QJbVeU)HM639rR@ivG{IyP5jKbRM5Em`MG*wPa)ur+$Ftf`|kLd3mrhJ8VA8XG6NsD2a4+A>yRSMRtwZ%y{?^&!9{fk|`g+PSpab^C$71`&-aQD~h3Y>)4&$#f>U^Dvsyp5osbnjYsv|N3Y`uD~aK&0_zrj995CgcqWV_!i)@QSeRya6+?sjE21G;^a1lMEAxSR#J=+?_C$<qn^Y&SYCpV@Xh3NH`i`r>yi>(Kh7z(3TcEPY&Hd>UsC6%iLi^(DLVizjYH&~u8ox^dYp5dt`wdp7N3mTz{%lv;Y?P&8u<@EZW1W4r3j&VWMiF*FJ9gx)KtKvi%pHEj5<+NxOevx4C?Vy<gI_|}!p><o7g`MX?LJdX!D;2|JW|IRLI2VL*z1f|FT7-JgY)4nZ0hH~un`(J(0h6;XsBl>R<o$U*ErMMsd+IZn>8M^nR(fA0c-`=*G@4zOmZw2N%B?rrf-MvWYE~>@3bXMIs%^TW&qSN@vq>8RDdLO6upZkvM*_Yj*opE_${{xAY$`kLTJh}!f}vn9*fv4)vmk*;+?Yk`J8a$6bghV+ubT4;rY*tL*X&3;H`*g<-q8ve*Rv*r1!q6Az)?V$7&7}pc^qq;62^oc<{YA=+9;ro}GgcmobvKe_L?YWiGegkyqzJm>rr6cV&F%s4*)!gS)@P^b?ewWHJ@6S_ck~T?$~D`h7}UD6~&k#{xL9QOJ-bv9)MtBS2%QIb}bzIfBnYYKJYJ6tBuE?h7{mhzpCzmKM#qwT(uBjb;`>bdZECVr7OZbu5^{PwJ0+PP~)^Fb2zy2Jr#SY@pkjXN@U8Wps2PI!U7w0bCaWDogMUH6V?)4FDhj7y!l~5Juwv!nXh9k7zexkBLLI-<)xe`WoPaQcg`GduIx5$xU?(Ism~!STNK8$^hB`45nE*(DChLjny5Q(;ZmWFot1Rgb}852m%uc&h%A9Bcp7yuHF9d__#nGz{|y{@E*=y4#ves-rmZy1<5aP{^pF}<51b$a~s9@7K@VZO)31TGxB-OIoE!*7XP}tR#}L+#d5HZ>(J?h8Joeomz0o>j9cZQ(4o%=X7~*4Tzo)b%6kNx%HF9oA9PC4n{p%Ldc*$hsN(mqT13RDL}qWExbl<`B=~5M`AmlY*#-d-4fMPIw-M7tkE{LF{<hVc4UQ*JF~L!ptY!sR2^A3u62hlo+#5gZG8#p7+vNM>7qu?NslvblTPKTlk@P7^(kFLxlJhYw`8A&u(QW@r_h&9NPD!IrQ>xMQmeV`>boq~IpTSJs6sAV~VBIg0l1k0(`2V5D@-mF)D6~KrjDl&d)D`+zD}^oYbO>7SH(kO_Rpz{tsLbu`rBC+a<O~e=2zqr`J=+s}COB>Cp|2mFHIvZ3C^<@rozLYijtYB)?Q!i;i3t~$4GK@LJ^im!lE~Qhk%3Oep>c6J6zh!&8wnzh`~@8^d6O_KnUgFcpYae<!=^D^fRNLXBx_8>h$ln@(Jacxh6MsXaOePl0XP~Q4;}<uxR|E5PNT5<oO9bIdsFBo)>8~{uO<{QH<faKr@6^uATU-Rkc$V!Hxm+y=l6K%;x?UUpT!b?!Q}dkf{4$@4lFV>5dk;L5)6!G)@KszAG`i9cfnjF3Ij~Sn8lMOBJx<|FTP+z<agb*Rx3c;uf@OW^q)9hXybH>!phPlXVvl~=o~*MY)7qwf0ss8D$}PsiR5AM30<@BsiityN^hU-HOlz`6h<7Iq+&(Msr~?Ze0H4}&=gTZMx~<KOnvRy7b3;2Z<^k;tvTO0*>%9)915kCCi5hhMit+@jbFuvv<fNq<A_}~YR)$&oZh7Q<js5=n$QX@9RB52@k=G5<|yr^rYg3kDE`Odw_khyOspn2x@#cNwx_tyxI)jG8*i*2Y^xYTUgK0ca%R!s=ZMHxyO8)Ew68J5pHXiyR0${+mIzBCBGjj(HG+>r;8^aE^=XQiBz#?YTyj&7=-vI^`(1_5Vld4HjIpf5IJ&h00Anx!IEa`?C=y7-5pf(wfqZR)M*~r_p5I#Zhn{kPZ%2UpZ?M)fR7yMnzz_UV4qN%ufItzRsI+EM>EbaWD0Fkr!;lQDSrIHA62}<p+mLnm#DW$VVVKC*-21~BXC3g7p`3#lio=GpR^SU4>&~G7I}AVU$8>Ea?D7}tyaA2ASp|9M$3#uOz@tHCTI{1$@v`N*Fg{wu#)TYjv&Y#HrL~o#-gw)`-AtDBB}OCvtbTpH2me7mmG(8}n5J0uFKZh>mX&dG@WMs#mEZ@kZ03^0u^{JUoA6~6Op*eX9pg0i>W>9SvFLMmj*IaxPk@B#=lVdx_hrG7=L6u}O@3#JHJ%`_43lNRCa6x+Y9d{Uat}C4`c4fTOx<}XGU*|0sqo?dxs4lM_q*ROO1EBj>1To!(lCnPcfQ)n3b{wt81__MDyUQYp=>&md5*HB)=O76=2+oa!FT~3UCR+?y|dlB{6{2Nwl;?K^k#<8Ri3%FMcLY1ou&bzB#EJe9#Z!Wo?B9`8C9?`CM={}l?b}aAiB!xlqqW*@V>L2o_a%QwC+pIJXkSBCW<OE-=#d-Rg^LljKh=hyj<6rAc?t$**Z|hC435w;&Lb@#mlJ6V=xqT`CA0kwdABO<i`#2?ibuL2clYw3||~yd=VJy{bg?_5upZGcVbcOzn;6EKAA)cWr9y+^Chw}DQLrl-FXFLoBhg)718V@yW3Q~AKV`fqOB6Syy#0V{TTWEmGxXMV}i)>7xiHbV2E1Y&f6)q5#VMn1wD|o(Mfn;Fc>LouE<VarO_AF4nVH$>tP{UqXNukcKWvr<~{x+OmAtB5l<>R+Amx*%BhFnA{*Is3fxUMZTzxw*fYfWk4;9Q`_4%GMIN>jKb$jth+7@x$>LidG`>@oh?`epxGv4#b_PMINufI-gNu;K<9kmrabAJJui|wEON@Fw8dhD!u?=obz(Zc;JYK^w%aTN&22m}q=GO8bYYulpenFfrOQB;(nwWcFN=UmD(MkR;NmdsQ=^?Z5S}kFV4G|B5nm9VaVdYxTP7pf9ve>0ujKTu;+Mw$N&5@obWPcD3WWrSM$;i?n#c;r4?kZ<eNlIX6Z++xC4ajN;>68`qc=ip=%gKBRhQ&J_C_oG2GbL}m?!F4(lS2wDwx}$JB3lmAa7}oXlC$n~{37)fMyXC>F;zi5_5wITDBKGNc0BB4q*=1e_}tw*XiQYP;cpJ<uycQExhI93yBBf2>>!pzj?0OxBEiczertIN5U9`+S`|~dQF@Iv7^+L6iM>eIRXwtKsu36Mt|;sw!`N}7lr#~loZ$GUku-uE6y|z0!*0yOI{f%+A|R6ENz6rfpVJo)502B%HGomi`YIF5Di(8kQ5Y?7nJZ6sJFt<WAH@)HGiTsM8kbTy$x2iTBCxXo*-K)G$||-wsuv=OC;=VySPD7q@Qc1ZXa=9SOYTdwl#=@YC?Tn&sT>IfCmOb6Aw05-*$fK}`<4<3%!fNRnDaoY{O<$U0dl_N{%)0!1uVtcdue$GEMTy79B2Y;3D#R?j$`T)*C(X>0E<3AKiAZ|w`(3A@gIbb5vfMCC*=?gztk59hicvE@-U=#p2QoRjFdJaz@b?!14|pV74XSM*-})vy+}ApAGqSkTY<!fe*Xw<mJ0Wc-A&-TeZTfo;PAeJ1;%TO!ONFgK+~;)U=%u+#B}aH#i(vhkC;u2N+in&&vK7@_MU>edp|7bQj`lntcd3#JO7A@^A|Swm*ZH~QJVKXlfCYY8uzT|4L^T`h35Wbs(UNiMNWbzDlEF;9sHVX=}mTaFB1v%t_H-OT!>#Rv-aQuLFH6VnK13ZuXt=tMb-2@r9`!i{FXCz#rGpAY8uCkI48bW<ynGxf^76(DZy*!%!!k*WNCpVV7CfV+=a2JO@iOI*uzQSb9(ywN>=FYE@Bt%;{*{s3L6AqckOpO{e>6lZX9_v1j$Vn_a$~B`^741)@xFK`A-*QjKo3zp}5hPaEeXZ1@zFWjqld0uug6RlDGYk0J)Ytb7=%%4@)({fFW^0@Jz(R&flf%m0#F`-T0qsE8&~I*##vXHsRQE7}C1nKoM+|`T()4C85-se_g+uqh9bxzpCd2Bs?=%7IVN5q4a=sGsBx%>`_>F4^zmVgoZ(I2#~f0dWc}pReUrhuPs4tg?Hn+QS|zNNNvN>WQ_h=2LWpzZiw>HRqa*YMsgabxkA`ah6pmcyy<H-`AKG}rj8O89-=Uo{l5$qYPueb1({Vu#KbNHqjjiTtsF;y0e4>C#*RS16ucgYrJyb=V%|O>&{l$WepE&!PORzJ{z0KQA7M$=9vHr)0?o+w0ckIRo|=T@s%9j6$_@;5cIH?eoANbMHN~=E`^vEj<nqL#=Ffe5ylX?tdG<<iZ>mpBotq&UuFx;hVUVdL>q+bcYYVf<08jWrPco8`;$Z<Gan1o2m7t5oFqz?#fbR!Lc3fBEcJ%lUhTW{6!7Q?bYS$DSCAC|z9wsf3O9NjGwtxvDN;s1b#o|}mAR{v4tlc?=t){r4Z(2~17bFM}7VBR7g6Fj)ngQY~E}_G50_727<g!;q(vr#E&`nC66FOiFD5V|>j%xJl%fx$s{*05oB$Cq|Lz<T3b%Llr?4`U;-mvikzSQSb>!f|xDCTzHLG=qKlwj5dEy0{3x$wL=N`d{cIWB5OJ_2s{%!O;aTh+VwnqfX{D4M<yx#5za^K=5jv23s9f*DGqlx%{=cLV-I-8_V+dtRzd-JDmrwIa=WFs!a-_AbYfH(WL&%UVB;m`r+tmzcu6VGl=!$EDK3_<;h<hb>3naYe+R{SPU<)+|r_R4k>`CiY3#RzbC`(JhisVd1&V1lA5VFIcVw$Ly!w5k85=qEj!eCugpyXik=`)e{5umU8udn|ny+kc{P^7ZbGF9C+~RsoX@XqtQr>Q`U-4;ioi!xL19?BT;<33>15W3^VFYt|rt?7``>)-T;4yag-WVwM>|TP%e=v&fgCji9mIy-I>`Qm!kfHaZpJz3*-{zEaEV#nM`W{Mr-y5)2PE6ccY6GNgK|CGE)A5je0{~J->*3ihnVR5x=qoCk8<kXea9tw-PgmHQKvIVTV+6XAxD`{}OzE0Iu@6j!bnhH%s>EsvQ;N;hUvf{%Jkn{RUMBx;(-7zXq!pV|2nSE3sF>Gq3`2RHc4-cc?IuX|Z%`<P)eE(j?^JQST&UO4y1%;9q2t1~$~_i*bzLi!rV^5*?;b#_m=Wj_noTzFYe2kB%hv+f@J`#0)d%n3qIAoHJfTM^CL|T@{p;=z58)VgJ{|fm>%JHyWIr6AJ}$?_>QHjyOTJ>BWr@!`R~%(dl_2u8NgS+};!xo&iMuI!PysZW0AB8MN1Mv{HL!<W5ZrDZz}fyj;-sGA%P`A1-4+_b&xfFM3WNlQ>Q_=Pq>O1Vx}Pl&AY@Y=|etpltG!s-J=Z4~{xAbztt2eE=UIS_}blS4E`lHb8m2KyN{4j66%d-CYN4%(Brn26TlvC%puIQ%@9r<r7^5ve)z=8wv3C+laYSi0&Z(->-*e(05^(?7_2q3DmZh-JN^)l40PV^WFPHtEwZvc->UK@Y$sX7Ai%OT&YMkdXToA(%e5iS0q7Yp`y->;5&52q4c|(E5^*?6U5}?K}GWyvSkeE@dDeFm>`Mj%c+Ywbr->PgqIWxh>p=S(Sex}(7`;mubEWt^pn!@={Q)Rsr38HWuHCHtXT#oPFvwO)*KoDV8qVbFk>GGf4mtspL(J5pu<T3^&RP~2Qx|=-wsktTd}Qe>N*3LJm`3Ot^t=r$ikR*kp||+JWJ5hbwdQp3$d|QTs(CW>WT(gwm^wELsQF`y&!zJ5<#mMv2j;IIljCuIlOBCTQ<JuLyX6n5=vi61NJOvpoqr=kFlB6y9rQHZ4Cbnn|e*btlMY)daJ))9M3P9-)6OSxg%<4wBxr4iu5Sjp|nw6)#*fGmg=fO3+Mdtl>oXi!|ag3a1|8>m$}sk_I2=jv5qGNq<Ea=|ErDbO;bk)-(ke45U-L8{AyU_*k&G)9N`VNOeIT+q2*_(;l@e$rsAB%2ITRd1hQgz*aUW&TH|-Ytyu}i<P?K_Fhn`f`<VxjWA7!F^%%EpBmXb3`)L*dX&FbE3weG&Q-r?sx9@!wCCZ0O*V%CTal~343>szpQNm<@w)Vox*HcQi5wfZ!JuRkfi5F~rv5PULcoI|t1dxj8hpJ`+5(pt<v62=>Bn_7$fkadjHYT;ZC>b6m^tB~m<<+e6Q|jP;dK4j5_y@@+<**GCOXe*X<SJEmNax4-;#*Lj#AUgx`z$@Lj|;scPZ><8m3(~q2`;w@S&$vSX@{0*`f4G=9|kXB{fe$<>>=coX2h`cDv$vA!qxzo{x??{emWaIy%?nT^nQu;8TP}gl!g?Fh>Ivgi+9SYzG9;-eV^-t7eyNQ!NoDAfsmP5X&cTDfe*gnzf-Uw#3(1L<R_=o4@=`H1Y}LkEcIu~aQOWIuBXtC-$i#`P>W<U7PC`cLfc6F5nI>BpyWj`;IDuH=@Tcx;t2d$RJ&;kSLpwKxY`9B7KQTZa2@yt%lcA}g&IIM1+}#Y%iWxO;&jK7*Dngl+eH8@iLn4;s8G9}N<z}P)xTP=P8OVg3#jD#_h6!dK#4vO_xw6<MX=HzQVI%Lz{x{W39J6_M{xdte>!FLy-xf_s%89&8P&Q|LVN$_h^OJPl{O?JiiGn?QZXKzkU}hx$XSEdekHMf@Mc$;oS#D*#%?(b3%6isIIS>pkbG(!VltU+HaGj`tWB=jC<N`O<1<mu8l@G=olY77hZni1;&{A6H=#!q*FI+e;Y>$Vi&P4>BuV)=NIj~#ad--W4nbJ#TEY&DLxY(wl)pcP&&%vN=>0&tPY~xhX(OP;Ac41pSZGy)r7s-v-~}nsw5Ut{U}W!DI~H#B*EQtDq4$i27Z0k?8hwlahf5n-z^8qAAmW_ns0zF;kUgOJ-ohrUH&{0>%O&%K`0r+0QM#0!i%UaVVagDhdOp5HwR9^mp?uXv#T{vphP(u4V08QwhbIFK$w-`YZ&}~#0T7sZUz6QiywG>E=lT=Qw1xokMh%0ib`^cL0oqJwI#=eh^P%x^HXS6V94ztt>bOSAq2w{LxXvc(B5BYWX-EFO!JY&HJTDj(<f?AdB)^rBZ&qL;_nThuvGe5D?vjQeAMYq9=7p!AAVZ5tL;u6s6L;Jk7a>>4C_Px%zOa?y$Nicon^oRrMIIi>$26UqI+}z7*Jyhi{8bv~V8ebI*%FZR!lVV&@uzAo*nNq*BCxysVHK*Yh)=+W=8V%s#Z&8Yia$>=5SRPfK5Rf71e9e4HEgDXv?>o#e-Gpe;-nOiyz=X_xzMhKgYm&sjov!0aEb`#G!Pv7rJNZi&Mxf`2MU-5#ll{MPg(9L{uTSUK~&MQ&Tl+gX+kyPFXI7^ge<_~fFFavxwK@dPoUW;uMx-+>>4f>@c%A>A>+xYg=%V((Nr(P6V{avJgG0s-{IMA422xl`Pq!m0fk#m^~RRj8>yWuHvF|X1l#D0q3*{r*2&LFA|66qcjv)x&#4@(XK@UcXIV%uWz2LH#_{v&ICF-2VniPTVrT<sm=AHO{fT(5^$>#~tSRzPA-y@Q7oLkXK(H0oVNeSLZ8ll+Cwkgy67eCi_5iO90(Lps0hxep#_P5O-Ht_N6u73;_8^f8T(s3WvVbLam?tKQ4TfJuDtxi-hO=z`VE~n`uzvz=Q*kfFTyN5ky|U&5L&vZQ1vf6G?@l;R`T@A;>3g8d118q$TX*>_^)^KT*o@-d;I0$XyF=w*2Xyw_6Dlb_9K074s2a!Z0A19e72_T=I<rBhvS7pBOfxQV*o6X4e?(R;dH+{KqrW}ITwt@+sLqez^lmcuA?yL7sr@AY5jtm&e^>4LdsMKC-guvvT?Tx&0#J8YctKw^6%A4n+7l1F8onP6DOz9pi7G2MJ9SJqNlz%A>Ye=_l+;&_B{CH-w=g3@Fb{3_^kalt%?_}bR{fz<a{koXS$R6{exIb5AR{<iZV?Knqzu+|4VBIkybi<htK$FG9&LYpW+UhshzVI5&$XG;<~7hq8=F?;>n9ILVXS*Y4PJ*V{i;lm9wZ@}6f(Jl{It3oNejtOrdrd1GMi(L5+5(-eQusW8c_iqn=c8ubO}V>PRT5|W2$G(1p3m9hn(Ko&eXkLJ{&3q^xNJ?7?kDJw{tle5YgsNL*#?V0K*W(0X@Sb;OVR0XNl!$Q+QVS?IFh~D2U9+X?EulOl(0JhKO05%9~c~BEdCMQr$<z3z^Aig)M0tq$u!9<yYq*!ws(+{ifmxDe#0MRQ-G5g%EX*A5K5;SkgeOaOkuM45XsM0*>J(#C44WxmCkpng`HCmDA-XSM32V>FIdM*3=*t&Yjk#@Dw3>Pi_Ewd#Cn~uo+w&M^$<oLOLL%kVU1j=YEQ;L7Pl{Zyoe=Y+llFpHx^|;Fmi@e13=yUt5!7>t2-(e<F$_J}y!~2ylg@$12!Hs^j#b4Phl?Lj%)>QZ$Ez@(3WbJ}4853e{46{1(+#2@akra3#4S#zP)1zChqXDhYg`M74fe(`>TwfTV{&Bad_3^#6Xtl-*9g0-e4UW=$+?mQV%sO7)$r^xrKDg}L}zu`|$dE37jfBIda009N1gz<$(d)&DioG$ks}TG9=hmXI8e2-dLh>VJ4DeUpqf%M3kf%FPRKKI43zP?B`=7TN(_n6>oLZ%#L;g^m}+x;Pml8-*9v&RY>n?XXIJe>n(^@cj{}!v9(a_z!xGf|}fc^7tArXwP1tbPNIN2re_8%wqtVW^JK)?S8yfBPLi?Kp)@v6lbPv6F&hTWLN*EWuyP$e)okvM#Zx-xWb#!bb7jJuiwLvXv)<_iW(cloAAhG(pw?wi*iD;!u0a(?}0kQUE5=%zLx;^T7)x(j%nY~<COX<X?WDZU_^1lMjkxy&1r`NlQ2-q{%mtmThl|Xu)xp9TkTAnZrQDpaSY%XhSjBKs1x`BZf_1tS{bUQX0%_b2CP$7K`6Gy#OC4|cW`%sdL9S*tNE{6fhg|fX#*>ByMnK5={jlQMF~c&49%LE<Y}{S-78ZFn?vE=(*{m*wheb^gYshsG@gCd1(2Kpp~@FHd!qw%y?jHQEpJVN-{ES%ianli1QvL26DGsSIRN}&ylsb`hyQe?1C!<@w@AuccOU+SGY$=FIY()9vb|j$m<T)+e&L=@r=VO#J{9$co8k)6_9Q8fUPGsArYn2QOu-b-e1sV(nrr+pe=_Wf-`KK-_c>0VAUIz^D0^Lz_^ch&1RX_~3IcbrVqKzVSV<4}8gmLOj`Uh0s&y0^X98|^(0gRep7HUPhKVbKn2a=;QTv*kVy0d$<I~n0l4a<S)W4wCLZ$Fwgi|8l;5!|Zwk=<RNe&0j^0UGn3@yhdJg%_`ArS#MW-AZ@k*NU!CGS4H&!VCt!;=+TSDzxV%7f^7*;VJ8r5T8b)55U3d4wYN)*~?EKPkBg-(+yrppkc5Q50%g%)}=U7!NXdG(KBggJO@7AHs3Kxl@F>A{Ad$%`%ul9dSje(?vT3mZXs>ql>u&pyZbzfG)QgYfm-?{S~Ot4)&H-NHhTIHl<*9+M`tr3)29nN^}rM0N8+LDoPeD&z$HV-`qA5R04FmAw-VYz1{G^+g4<%OJx^W+f;xDdJ*iBn@&?k&~V{g4#-S-mp>d40zH`=Pwd+WXJG@F&298s{TBuo$wenOS5OL}(6y}IYqC>my*4L*h7g5%$)@b$fGTy$&lRQw-&ED9f*1wHTBKnm#+KIYsvkmSB0Y;MU*3UlmllXK!dJSvEF1#5Zt~o04B>tZh=ry;C_@$W;J=f6&G#?wLq_4j!Dx6y-KfZlyXFV(zieU0hFQn08$|P_tj%}oJC!+I?qYuhwnSUe7620-z<7ZdM&YQk^Ta+;SoH26Sd}LUw#H23!OYwf>V$qGVu1-GY+-qHTS=R+nc*%MOhlxL){(D=k*1)IDM@T35iGCVm{~{GECJrWG_GWd{Vakw$Odv~m`xrlAW6(R2gb<bY9&E;)nPLzy}8BRzpNsCkMNE$wP*;A5+#CRtn-FoyZOAso@w{eUG&m?7H+OI9{#VA;i|jLWBEm6$^#DT5C4_!|B=<x8`#~H&#ZjBJB8=1kM7{WrAHQ}S6DngI7GfXiodx9AZWXbnddp_B3Uu{LdavJ^i`|?OM%!|3Rwwzy$A@^V_qJK;Y422x9qY8ye|bZ0~PD4h&#x=nfE9aK@%mJR*}VwrYTP5=TGkZUy4!EREW37y?L@}!K%mxJy<x&hK2A1ox(evC0oBO+>_UVSP7hmfvPk6UmOuflsOs=Rovc*mJkpInx)pd%Ls3#V<$%z?+#SxU*mT4l8hK^@{opr44*mRsVP=c2qN#o!p_Syy+z^6P6ZJ6`0?*Q0UmI-zyD}3;)h_+pBeOGp^L!}vyGP=@J08!il}JY&5MP54*;g_8f-%0=MwwZ%FL;>sL(V(Puae79<mRS3Ke|WIU|}M9=a^p{@_^PASrgimx$#mdIW5DF%y6s=?Q*JrTj(#xA8YZoUTx6!AUv=1(%2xKf+sx{AeZA`QpHpaPAAi5yyFB<+Qrsjt!5d|ITI}|LX6FThyT4CK}kA2XqY(8e?{R<lwWdRI;EoOZXTNOpF0Vk?>wCZ8np_Ywzw01vL@Mj3omLaF(cC)v1wzg0=`AqwDF+j7XB9pkOlDGg77=dq)?q(FU}LAq_$0(G%9KaPO=J$#ap-liJ|nthgADo)uyP4cnScq*oGehN-eLm|d%@r9A*B55!{qk;5hX%L&u2O!PY*H6!xOA0kItqJgNe%mg%IzjNRcjg(P-Utui+YZFlhSK~QDE6(8)sgp!@6(1_jAA|{QV0L*z8cD&Rv>|SciV7$cz!@xnEfcV6lzk!PG-6gdm&Ei`9zY#9;`ytlhC|*e;p40WE*(BnyFqr|VS?jf$akwlk#@*Uw>O$wH6MEfqiOY2xxEou2F_EbJ`w)>{jg$wHqs5@u--?vL~#VzUk7(>cPy>$!j(`MK8cpi#MXag*dOZ%MBqPRFwFY0hzuC1=CEQ3mk&|UGg~sTnFN6elR|bFa*^-iT;Znqs-iY>G^X|OkE+Z87zNH%py=ty3=~pARZy?welx%fdxH3WiO{iW`E4pFRjyjUAPCsv?w~0OuLknal6VL{!>mT0&lga~);~4bg)CHkI43sT`#zy<H>|_okKg!gDKwS1tqabbJI*w?)zsU%n-VA1Mb`X$!b_m&T$aHVP<LwXT!K}+ryCNt58X7>s<5IA#BsrsG>CTE>r`k}D6WQ>2@U=>IBLtf<YDs5yhwp-bRDrSfx$&i9)_Vk#blXe2eht|YrSAYq}+!QjqRBL_0c7<4-iJigq@3{s4=o#LL?V!zyOvr^sWWC!-|-Ud^Yn|!+EuV={5%ePt>k@38CKrrGQ!wIadI0gUmVtCP5S9WF1K$X<><lG|&|d|AqSuYqahwv5C6ImX9^P4*M_gG-{S1Htk6kk17|<c7>|7mq@z?+E4MNMl_M{nyn$)k3lz8t+}iulYhnBL2xK!2^iNYo5c*3)~JnQMnX5Ww3ZgaXz7??8p0JUF1uTa*^g2qEg(KR2Rw_~K3f{4jD|4NGolb$3+5#<G`KWzybS2qO0%vo6EVp6+&D}B0lGiH5TQ6v`YsjrU5iIb!hu^l2|hp=xLO+4P;%5y`=dr@U3@frUE{{|_d4Td+1)eCd=u(80!+MIagBZWMODp@NqCfDPSxCEyUhtw>cYWPX{olK^OC?)cx8OOG<qn<0%!P6?k`g=QT&t9P>?*^k02GbocaI=X^1bt#Wow07{3R2IUhbsB%C&4C&^S+67zaKjIU{MmVjv`aQ$E{5kNq3<NT^b=-F!#!f}^D#n$XcZ^Rmil16n9txo~L7{iK(hXGT-tGtl?rD=U+>i@NGquZIfkhswPpw9Hx4b5KdU}$!{+-kzzQ48m1o<9|B5%{oT;}Z2Mw1I?MXtl&tsq@b#>b!?*r)!{EUViGi*jb7Jt`??;*mQ}=qNCIu3Tlxfi3dzbssoJ%-wH-4yj*$YpC{d43=%h9MN*G*=kKmc@qN|+rOCVYO<n$YOcCThn@Ddm^vc%fSRuKEF}GP7Td!B8?&_6bXe`q0ti^E_)akrkYi;`1RKn!DO}cGG2LrsUXVJHQ(@vKJ(^dR+Y{ohAHZSzG6jFtd3Br#S(2Ulii?oCaVDXbUI+Srn9^G_qQi2wIW1}kh{axgqsgMZ?(re}4%D1<j2i6RaWnAUg36OSS7T3_w>1{$UeT5^9VNp9TAxsW@y8~*#y+}krM>XlgFzgQKw+DVe$09fKOv+(qt2TvxcyuEcG16j@#f+LGljrD@jCv44_5iKHDpN`+rIfPCo%R+gEsf*o!%hT_1fB#@1S=OZR9v{L<@#tia~*~A>hNlI*9#pF%8lkO>*H(4!moYftw9eJ)I)lZY=u<n;nKsQhr__Yz)%sm8;|nxdUoALHT31$XgI35-Ww3-8&;rj9PojS3=mXdB4Q%K1_U7_N@Y-VG>kP$?OYrl93j%8H_jqOCIlS|8N#BOro)}{u#eow(y=l;68v~nhJzmx_K{Bp%O}HPor;glhuVN34;~&s5!_h_$xsSRTttL~P#`k087D+g0A*}^=*CLL0f)<CKtUvvQRxgR4G=Ew(}JPmf&qm<9UZ6Gwr8rt6466)ARrfuM}{{u_=w<=abcEON|Ip^(u%%}`J9jI|NFS8jWdzu{<CY1Op`r-Q~b|FZ|IzC8#b;!GJj*feBZ3!`ZrY*b>Ew<cQ(XquKz5xCHE^bX5U!1#&6%OoUXgv?f28QvGvAWb2Yb_r|N&AH~nw?sovh`ugjY4r())3D<<>Cnz=LEb82QoMO4&ZZ(XMQnw^RH?`^Y_vA1F~W2W6+nfm7?%h!Bn)NS5c@29$UYCA4!Z)@AH>DjM|h?tN2nVs7CjN4h4ZA7r)g9U<!C}Q(hn>k{{DGBBEU1aXr2t|az=b3<@35=yUU|i<1(F*Q=#`(+0)-w{B2Ne#D3<Q@99wy2~N+1GiQk!;y+w>tQ;#5Zk2p&io$+T=W&Qc&G7c%5R2&(X_5u&hhQ9wb21q~Kd3_zJgQ&d?L8bm~nNU2bmSz`<c9H7uZX+-HW))o|&0U{~^C;%CW0GtApL^6EVdh8iWV88;n0W0Bv{U>6<po$8~cTa{4Ds!3~77rc?gCrgz6oViR%d!=*;ejcP2n7LRrvbx+F+v|w7-}ht7z$OhS!W{D<-<XbE0x;D$qN$au|i2;oj?GPhRm+WWnNjHN7acH7RQG}9S3wl5^~U~<|PozEI1Ae`(_TgiH5vbJv*z(HKJ%@TO3xRO!!pl(%#lw9rEEa4+uS&moi+=Tss|;Z9YT*#%~(VhNd!gv^P+FF+Gi@-;;B-mYJ*#73Od5aql#lrtDU$E-9XE((_Mz`J;@a=((FO&QvM=bEB@3q=>Q$QFoG^h!U9zI6wrNMH2@Mq6HC&)J9JqZ0&IMdtsX9wC-X@<sMBg;ffrl`CVMR4GL8ZM&d9xNim&mTTS!wo_#4I;$p}4mAEi><;7wB^v9PvE;}xJ6cUO|s6(MlcCO9UvPqNa^EjE(hrU*6I?VYTHNQwMt~2ntG^h#GMIu>eTsut?*QGyeWT?)`I4n=)LSLWCAw;A8=bj?;b!nF?Y*}}crriGsmMRUUNYW1x(k4B%pGYAxO7(vp=i25X>E-Jix46DVQIjU^d(!H<+|81C0K)^ByZnR=BN1*Ax89i7>wmB9hr4T>5)6n}>#jOxdYhV}Gp{f9%%`o2yPEHJCaZov{KzXaucb2fbZ))VJYJ2GXh3=3fFh#TcB7x*uD0jriHh2JY*}@bzTA8HiP?*_e`zuNl}`sQh5B_mFjyZ}$0E5nY3=0DP1!A|uEd<XDJk<@%1#&Myk49(%_=3?Mw@h0B2l?*0avbyA`KI6TiOe0(2b&`XvA$7Z!S8WKq<4NsBkXZhzlq7uJmd)PO-0E8c_!l@p?;9uk>x=$x}FDopeY@^etj(iX;l_{+6xMd~y~wNu#MLQFqjIE6yt1ex=slqe#-wU-~GnIvI}S8dL61{Y9r)uW4>Z^XAKYzsmEO)5++?f3$Trd_MJmJKOm)&T?##@o5b+`xiPPj-%naQ|%{BdRGq;h==8(G>@OfCj&w#Q(>`a-l%VO8EUN%{cV%ww!Gc^-8pk#!PH<ug%V*}z+gdyh(du70RjYyglT~U2oMxJP%t3?0trMS5oN*x1rvm501g~T4JZjj5TXPm7AS}?fCdX7M4|-~A`~VpkN_c~FhvR;Kwy9}Er=$O0uhRYbHD={ENB41fdff_DZ+rV983`aNJNnZ5h789BB6nTZM@cfee?h9-m~oOu3Xz-SZh1xuC#A!<<?vf|4{uG?;H7-y_Z6<Zsq(eqLWXAJsa{^DF0!O$atFQ?(eCrEozg@e$b*5ZD#1a;yS15`cugX0t9sIr^a|7&XGeVU;VCkmp+*{XV;epF`GtlkvyBw$68+RrKqx`H;vD+h*G;@b<6W?P4^9wet)+IaXG%CWt}<gb2hRD193CN#SF;aGZ&fjWyr1c-$pJ`q_!wE{;GEEvpM8|cw$6^dQROsd*p?NF;pu$Fa|m_=tS;V=UR!HVcExs3$340%DbA`uNt27T+`Ox#!t~`uu>_3GF)&_rc@>>5!K>^#+hWSt!sT9vg-16Ep@SL{>c^9mf4ySMao6jWkF*zkj7caT!gfDC=efqh>9VuF$XX%YzVV=>rb3iCOPr%L@x{?5Im47Lb1h6YpGk&`*9WHWaA+wz&Mzv68*u3QQP)bqqW8Z91I<NG}*$lF~$98l6Fc5nIi3EC&*ZHW2$3&EpepiIREgq`1oDRG531fg3>Erd9=x39M_dm*z9xrlDsZHMQq%DX(MAhH*|`$h>;<&si)M?$UTJ`8rvw%vJXX9)3<rL3UT`G*bQ=ASBEwAjib-BX$5177MCVjI;^)PHsd?{KDYamN7an5@0-g5Wzg_lX1#_sOrF~}#@gp|#O=1%Nt)WIn9g1!xJ2E(&#`XUTq1a7GUvi}2LkEqIDI~DLquVmC7}u^Bt$be!(WLBj|77<Yh^loh=49GEYxA3$HD?W7>om9Dk}Pyg|q-&=0Z9U64}gTzc3UogxK=RM2N5mmCJc3Aff~Y#v)w7iF%Q7C(#_2In|LJa=;)`a1ts?87f*D&N%h_yOZe`3PSP#RphO5=~^rwID{O8Vd4VHFt<d<l~h{R6cw{$PJoHP?@w)e-U69VHL{FQ-Ru=A(V}<JkQy|&2m}adg8I-bv;YVY(1geb33T@Bn(V*7BGg2t^Fe^%2DPo`gJ8?akgO)O9_}(4+BQpU>pUtPE50b^m*})hM9y8QmXGaPp7ZNam1~z|U;DD}IZyri3g_5OmGRU6Jz8AfXeid&v=UC(2_dpTgc3y*z}Eh-evmaUPgDEME)DYUw@c1%5w7KTe~%8`xv9_mdKa5{@mftOTW^&7-4U{6n!%|U3C8K2D#<jJu_kNVu<_yE(%G!O-y=FAoR@IYd})=)a!m$Xji$+@ou`eqwY9dW9riaT_;4iY+Lk}s;{Rmw%Vx^!(~l|jl=@4P;^F1sv!UzinTh+XS^7ecCX%D8QP?~-9!v*E<96DKwmf~@9kqC#3{{FdNIG;ljA|TVL$xoNu#Ud_V=sDYQ<j>K`bS(@^?;8DOy@L7tt}mVj&y4@p8v@6Hl8{h&7Q>7$5F{eIn2;W3U$x%aAa6)g@j`{Ls5KdbY!G<cgSatulH-Y!7yV>&nicXd#0GIbwQjA4y0pexAc;FW8Twf$*CH*?%+hAqnm8Ao1&`X!@Ej(KOi28jPKZ*?X$!u6<OwMx1)-TuiHx9sb!?Ss@L)`8=Hov<0wYN^jBPg$4}|zHjyys9|;udZu?ktFvmVI597`?)Mm~_iK7;88+Xw8+@{0vw|hkm=Fy*DH#^I;<^D0I;>@)i1wBggV91Kc0>pA36dezJkf4^AGHXQzXUV+fFaLVvWOq2yPR)PLw|(vRZ_DRY+OF<98ct1V5%RD!YD>+0k5jR>zfTJ9<KtmQ=R@MpF4q0omb130ZBgT}b>dRjkQ|=F*VG$InW|ZKE1pPgvXu3x32EStn3r*zGby!_>bY9(YRjIws>=$OuI4uu3{O;-QzNg7c^boA^%$Lcxyam_ed-G4^3R#!uSImmkHR#LjoQ+QU^@?t2Ya{o^7Y?V>H5A#gY3B9uFIH3J8^dX<>wX4UgmA~e`zQEcu|bLjgy;WW_VLPjHjowZujdF4fNd1R4Z9unCZadtwL@IMbI>Ak1G`sDca>@-Z^lKzRJD0&dJQ{x=wCzgyp_{1gi0IZD4=+_Oe@-E$70f8mYUMgESf?hkES(=-S}m+ORfcGvOfAA@V#AJTQUY_8BVY_DFw`@nrFun-B8EU95mC2XRCoj0OZl!i%Ttu|$AWXd1(cq)_Y-9mYJy{$>`$R>i=0{$*7>Rr{#QVHwz4P`}Tg&BTR7g9rl=2N4MhP$Clv5@*4iAq%^B5kjK&b~T24ZsukMS0kllCAHHrmGwKL-0eX5$}dG*&(rzDMF|WbkwRw1)8}4Ei{rt2i9^ZbWJsW7P%?BG5r`LP;Ud8UXaa&LJ+<k(pQGKcG<$c}FIA>#BPM;+obnlALy5Ikl+uxNYc{F0(NmVf+$JuVYXw_?u&jtg_&5L7kdkCnOKB46V?#>x(=p52`{pQbs#nJ^v-nNsNlaFp@?y-T$22pK_n0|bWW1`36hNXWh02B$`mv6?uhnO3*_eCo<le}3BbwiS`kA_Rd0A8JFwJT&#fB2oSMB)B^8Iu39~nItG1oaA8!;Is15a>a?)JX@M$O$tR%Yb>dv#e0g_?mmBNm*yS%K`VI~AHkCa^S)hX-}Qk45km5p62^%Zsq&mwb|@?Fg6YN(zYtgOCGNKp4)CBBQ}5MHTTc&U56&`WG)VX6Dazn6~w55y82BA<KB0QZQtO*i&JEFicQj8eLSC(zP*BJvlKaZp^I9_FG1~I?}eGIxFcaMTREhGo*z|){=x3-SwzW{!|F+Xo>2=!f<e9!|am)X;I;Ha6BF$jR(kuwFxP*1j@j;AZa`tkPqjh`8Y>{!8(qcO@4B1*GD1ua{TZym$I0jEqie%`px@*6ZKaY@e*0GPPiq&IGBhf%14bw8t1=l@v%(V%6@<4Pw3h7G@~&iPiB^w94v5&&CAFwAM@I-&187270qAIV-_vzRQyM|LJ>F}jJe}5$FV#m8ygCp*XF3Z+VPn<V&%uC+?Lb1c2;djD4LDicpwZ*BMdd}E`m{&scmy<jWtsAmDM<fOB0=z`VnG_7JDN^oFfcK@CD7y>r|MmDfwT~rAopekc)`T3HAQoF7@xZ^IeabvLLz5ok$Bh?L&yI_E`S!XQMAN))ulzg#{valUUQ_`+b^0IO%Vv-8peeYu$P!N?Nvj{s)^fJNT-*a24?`8JW^=D%X3pJNGvg#(OPZd*sf0^h|A4S1H-Xqxy5_*EUuiIZ}T)9_HmK)!{avgfzj%UB-qdIv~zvyPxKm&itqr{aI`MSbPK(m7)hn9aj@5AGT61$q4m}xcA=Lu1zr`(zR*ZR<+zF)U6PS9w>-Nz>TKX_<A3AoaS^aV`P}3>3yA>U7!xB*C7zTraBW})7LRE87Dg5<A&zf;l&Nl21(M%1o5=Fqi=89Z`WpNup2GPxvcINjDF|X_ozuZSyal+#%6x5!9ro!5x>!ZgpCF$8x2g@Xkfuc0~%0fDeAb&*}tcW&r%Hm{@6DPwc&`yi3^O<(17uH<LV?8FWIDVYRcqWYpF41ms?SNeVOefTLY%ibf8B)jz5aXA}R89zq-2rGx4$ULY?bg`YHvXfs0LH@5QFemZqUaH9Du3vp+F8^|H|+2sm4#QFL&#b;DLcRBrPxD1xR?D_NI`jJE2Di{_-bM0QdoOL%AV^nCVkczel2p`w5T2a!kv2M!=mQ1F0Kfq?=E(gF;oNMryJ7MMtg5J8AUq6wJ;=czI$R3?u**#-*~h)g`EMrr(DI_*q1*A%^<YF_s~&z$?1y}4Z4XO!>B`Pu6dUvM`ao5Sv(|E(owg^PEQLv3<8+Ps*BBqyNm;iKr;46idph=|t9;d@4G?c3Y^REb__%u)p*h^$+TDDS^U6)EC=RxdOd-`iHTOUyZ~5}i6u2it`U$I)y$9F1y<hU<Arvkr1Jg+}{?<!#IDn8T0}+SJA(irCtfNT;8A8+UYxsMr12t~tH_-b$UW$IK#j8mLLA^mK}qtt$Ws1VNAh!$1HS7L!Tj5qUTq5EMDBALJp5R|^lsqc|l^HarPABf$^?0s#O(001BWq3IRD8KBnbmn04KF#V%8@8FYxH=*vjg7{hWj{go4Nk>d3iOZgDE7Xo}fAwp;>o%7bh2smf)CUU>ujj1S9856~Wy_F8%>C|a0?gRgt*BqoYq@Q#b#I<c|2)uk7EkLob*@FCP-d<)^X$8K=13}3sk^{jMJb<&e0wr;#(+o6_bgsKU8AXR*W&L@0o(g6cj;x1hX~g$%$wdaNF=>%SX@winXigVH?k>Uf!D^gQlp+-@|N4>OfQ>`*TJYDfakd|GfKMmP?LQzmR@VpG2nUY&DwwO?Kx|9YPUySr(s?zcu;eBYVIU!qHEi@v>dPJ$S`T~wy#R(?z!30j;VLnxrD!X;3n1~b-5RD&*5c+F&K?*@nybj=BTD4Pg}avWE>s9hl@RUE4su;z~-Q{33D;x9p<$%53Q2d%&NH+)E3lER3Y=9JWL;Nw-_m2G5rr4D?O<Qv)6U>KzGd8I*#v{2Vk+mNPUoBk1@*|Y*Sz(V7Bk+g#;P}=z6aeY{!{|#e~wS<t<t~EnjkB(L1cIK?U#_YmfizsvuK!SH_ymalj=d&4G1O7fwnla`^&x7_2kO>t6X>fBZpZA%a__y#vZcvU(%X(eI<%(*pv0y8&Ev+L08(B=rP62(!`;=b2S-Igly#Ew937#uk-mGI@Scmi+uatm4wtZT{tUlV2*Dz0_<~6+%E)*AffLN<^=8ux5ptQ?}2fJ^;II#N^pj!5DbO^>zrRn)&@%dRE4MquY={72z*x2k{6ptZJn}FQL2*WJwU8kgbmnsz%B0s4{~jSekoSjRFd@Jd(MrO)pYR5IvzLAFO;TMBN}U%vLwgjTZtlb*2!AG>Cov4?qK+_TC4<cU$_99fHE!K4%7X318ZBLQ@Xxv9_!Q25|{C3Dp%P6I>j`BS88ZNzY!l<Djq9Q_3ckWDclPy`oB3fi^{a%l~6;knSu~z3s&bhfl_jMKDC6pS|yH?d_q2%nw9z5#hK8*V!*D9wquR81k#G#>+Y_(KOSN1;2P=vAo||Bnz+gIL@~e7Hv##-Y>tC_`bFZ{C|GDt^ZbX-7Xr@*e<VPhTB7FQ|@F*#MZAVCFxRfc5~UzU0stnIY>ysUn}Ab4@A(Yb4jVhdm=7M=JR^i2VoaTl*Za0vS9I{0%;J0HDy-R*{n<EN^}b`D;JFl^0cT1{Z?CfPSbQTHB#VCPE*{^T#RrKLXx)rF*{@al`MQKr6eg8$$ZI;MkZhw%aL;#j!hibjge-i!@~rEFJ2gE%O3MlM(}1*v4kzWapYwop~H@WkuX$fRq^QyhN*`b-@~(xX_p6dWhsn~Pkf{;h&m4cNC8~hAkBNfo<du(v0PA1{y#E1PtowAfb58BjFi*Wp~S8MY$fQB6pd}2xXe^SjtF?th5kaT(au#j9p)4eL6e%FSPnby+JxAaTi-7n|4~V;{9L$?f%`IpbbY09_naG!H#V;^4Cc$4Ju$UF^s1DWJ7|O2%}Qlm-1cCf<}nixs|_3S{E507>!e-2fFxaKO>ZAW>{-w&zhXETfzL06PPKM>Rf%&knS&jvl@!3&q$&7cU~BE5Nvsqg9#!N_)mqth7@G`bH--n-V%j$j<OYvtd~MBPJ@;xm1$+g9fWlI<v<eKRtmw`76g!tW+kgi*`Mc@Sz6YTp-O~iK#L4OyT17{=N>u9egr}9ClW??W5{qpO$g!srZ09fhy(x)oVzArfB__Dg@ju9-2~RSLbs^33!9ej6alm}BG_f?=P>~>bsB(I~=y2_>B@_<EQEe4+_bi&@&`=|_m*_Y}ro-WG<T-KV05L@dx>lY0@buT|WHV)Od8MFmO=2Y=3{2}0q4cE8y71VD;DuteJ3!D%SBP+e2}HnVLyi$I30lYsmKd8+7zAQ=bAUiB|Jd7B5-Cg($q@^|u{7#ZGCyXXi2g6O-W)6U#gz_MF8*$fDwneDZ!(di1#jvQc-TtE(-1B+(APFrmbZ0-Ldw(EngLL%k=aC`=tC0pGnEE05aPKAg*y#&C9q^^^#oLT4}8H5HfT*eC3h4Qi-1UZCVJKoDA#OM5ek`{Qf)g?FIMDVmBFF3TU3^D4KKV-1o|7>DIvTYyHc%x2vC7-*OeU+5)%>;d$YFdoGzgMaAfajDJ|qzd!-Bdm(9k4OriR*0P+y-HT0VS>1MCKQbY?@q6!59t)$neBe`o5bne7ehjjD!KsSw!fUp3vOdQEZ-&2cuEsBh&yloqW=DAh(ZEd&Co?MWCYGqF!V@HdUe6-?gvr<>R(MA_n$ZK-()*pa-uoz{9O}OITw!d3yGOV~T_6u;QuIcCriN;S*s}f>66W6N;Cx@5lT-FVRIC!1$f1g-j+H6NBOe^n&;0Aj;BcJT=d|btI-38uC4SSX<z{1T-v0Xvyi(hkz-74U`$K<wm9Ye%_E4x=|@rUOo9m~mo`nRlW;01v@x^;0{u+*4b`SZ1z6Q_?B%ObGtvf2AgSt#NLRu(s>3e)jJ*cucnVdA9k-t3t0`*mqqg0ew@Tmog#r@C<Rr4AR<0fgQ9(h+`&V6as_TczW3KrC4`S80{M`a~{~yB!_lEiC*vZqHLNP0ZZ`0M|5J`WZ8go%eW<H{vs+<DJCB3N%Xo&IphHV&DWAyn-JK#asf|{bI~-UIgh&l%C5TgYu0cw5yr);CFqtL9>I_2HKNGEObtB$Ug_)Ir4v8Wv9}cd>+0mS(VU-6OI5qs<nf*6HSGjK&2tf=hi5q2i9c;+WbNgX<i1A?vhrm?cxJXXcO)wT--LRv5wqi0UoHuLh)1j<)Q$3EHagiu@hyX2SL-D)M&G}{+)K2p{nIlj*Evwnz)m&wne@7+TT$r#3&Ic0GI?APh7)DnbU^PCK?}u+j9Y;bgjaks1fG{LISi?9Krl2QGLz=U@}UXzOMl_e7jD(mz3!OH4oE-;<S@tIy6r;n0aUDVu=?O9EDVVLb%-o&87v)$?_U@$KH0k{Rfl=Ono7>YtZcOzf0w$aa<UBQ(EihyAl2$3m;@mYgA(@VtEi`Dv#7wMIv)t@s`Zd{GP>FV2q$!f?8S%JId6h19cNJQ$?D((!<<nM^u-W<mz2FK6{=ub1qC*g`UaTKHwhVezoZgVLyQ`#`Ah*Z5v=~xfIa>_^B{H(5CJQB*_vQhi*WPg%cJ`18{B;fX&>Q>K9EPZ?}ndUr=p3tJ(V+o>wuDVE}Xeioi`sekH}23$|@%V?`9PVW^(kJ3kI6*U!JaiT!2P7LUDwT15~U>1l(j+H%x!R45^`Cb&g0oHan9eiXGRSs1zi)S2W5$UUpd1rS%}^Ap|DPsm07tyAdyqXnA`iB<TFQh;4#8TUAajkJ$JW@Dd_+>iIOK4pp~3(u90kYC0bg3s&&8mZ!iWvfSz_tcuW=Ksn!lQw_EW&ZO~-eBrJ$V^@b*_hGuEhAx|6~-U|P{bbaRaMW$D*(+yK&{h9(Eu>{$eiR|0B}QKHRL)9YgCJvTCd+HFeG>{4;pEVngGmyZ@%GkB~%;2C^<50v8WZ50*SP_7o<~w>&bj5#$U=i=QasdA;xYP>m}C#nJCwk$6^hKGYU_OZ0P4ETi6?x(KdXmFa~uh5bQiUqg@_|*o`wE31l#T!S|diERja2T*fZzOHR7<`pAj53d};U&9KUEcWQ}JMTDuL*oay@$Zj`irEoKS!>jr=%($8ve|z*-&Na_+&V<w4|D3mK+7*SeQ+TLp7`-a3NG-K9US{H-l8yLY(EU-xp@XQV2|<5Ze93Y__-mIcp$)>Ngu;%9HyuwoJ<#zVxp>`wmwj3&9R1+s@EA+fB2Eo>CxhUbnZPO&jdvOUuLFy=Bf$!fWf@c@<_@$Zi__?G`Tn46Ja7$czm>Vs?o$1u@-p3Ci~Br8^zYmgDvefusbpY>S0@-c-_!59PWhyT$H`#}1BoLoPGTtVp1yW27!9M%=F2(Wo>Iup{wZDW>KS5~nX@9lP7#{8!Qv<<as470h&(%`SBdUyPwxv;sdjHkg%j4boha;mi@{T-tx!3wwpLb#9H&(ow66bzQ)qM;RiI~5<pE5^=rk5}s}ev^4YoXuwV}Ltt%|7SoRbv#E%>AHrHJc3RAMc|hJYx+wBr?8y^g=Yp@*|XxTeNI+!rD?)D^4HZT0EpD!)|(wF>q=XBami-OP2W_N&@#|AgB!V?jCnAo%IoUa{hysPbG6waF|zohNWE;t%^&Vhc;z^y3xEDUaOf?RjFKcBIcCp1nc~=`Q|Z)HjB|gpTN)vxh|ho*@7`KGO@60FkCbM2$SNq$w1Fwa8J^+H>lcG{Q}qFs`H?CbOz=g-h9Y%<3C*54s7ud-J?XHYIl4UgoLX!+l_PucJsWu3^i7ir@Qeq60~UB~Yx0SkL8FTE8=uf|3GPWic`#+XXoIrkmJ53bb5gEHI&tSBrD>AfI!I7Zo5)3ru3KWg^05dfW`IBkwCGnsbBSH!hcNPm*vrFI{CF$wH-=>@Gn{yZpDP=J|{$m9KvGfZ!M1h=t^dDrWh-)14#-ociilan+)k$7w!7W`CJd)_v2(A)t)`A-F}?{I<WpUK~z?L7_ZBY55z~&u0X5p%iENx?Ki=tcm2hD<)wh%S#+N3N_{v(WWO)`D+uj58VUk>anK!6c_@P$RGd<dEB=bYKOPEhPPu4)3%<ftKpv-;iZzuuL6ozom^koKcHNiRa9o0#!M$2-4#!&tiB`GY+%&32zks+m&YY9dh;xgcrDUZHSIcp(`&5#PN@_yW1Uf#W&0YaeWLV7;Ew=N&JT6JoE?gEpNwDFm01&-;l7#heX|dDet)6RMQ=I>k^ovxib%fU*Z8@cy6UB4%ln_IAHaJgWNFfb#KD*^u4wQI1oE^8iBB_raR!@#C*4=26e7O?j$U0gqGUt+&gqD~u1_;*auqTL7-z|jv@0Q|s1nO7Ql2a}7B@4yb*VAS2j`Ck17Okq3l)iE!R>Qn2y{H9CT59C6!Xy$VYCe|SJq)N?VY2tYo@_s75E&BZB;FI{Q8wJW<0N$2&}e2J<Vje2G%=r_$x~i&Q5X{(fB25N5byst=Sb?oNJlqxE%w`O><a-xC4LfNo<dhH6WnU>pBJ1R>k*@4257F0T~XwIB64F;Sv~APETjxN_}0ES?LH<ge_1t5GhXhluMl}r*{WHMWD9KurCCR*-NMT(<K6|;yvLl%>*7{{xL<tFnoP)T087_Fh)w)`;4Q`BO8aM`!5Zsupx5Z3Rw;@PYd55sXH4EG5fI!eA%e!BBeXP!yQEPUb09Tg34>EG$Tgh^?H!6hb~cQ;>DO$ZMTcbb_9fg41B1x#uvIAowh7wmor7u!W!^Ze?}SBs*SK+wL0}!=3pcussoC)P;N-Z!2LM=QD>9DyI+g9A{fowsdIN|Z<kegM(dHq?Wdc|27X{n60T{`Z|idY+hYjNj^)RaB<q*6-Qes<EiSkXIOU-qfg@h4szni~z4!z|+d_P(F<X7e9J@JwwUL*+1CZ<-Xwru7kfa_$xLw%>(QIl>?LwF#+RGXZn;}O)S~j{xQTQ5BxvdJIsXV9v$_Yv*IsK`iE+8BPmqnw1vt#(}%`yRA0Q9Gx96#m;qRw3j2X=B%wCrKqcCeCR(z4ZnT{4yMFN-UwV(}Oy^wo+-McqN0@61L7rcf0WR;^7qpndjD-M7>kmh?BfMN2XQ@3ykVUd!uLfbqV!1kT`6o!Wd{^8mHu0@Hz&4E_E1TJ6hnZxy41T^+gsY@-fq1Q^vosGxGf^$!BcA+j3^*2E=@g=I7MHTiV`>DwLy0a>4LCL>fGWMAbs(|!Y-1Qe{{f%K@H{)P@+cRaaolFkSXikMTXjpYYhvs-WmAd<A+6|=?8=n%1>vt`(zR;boLI=&SpR894Q)y=P}n@E+9JL>T6jC0zZd{1ho`98nVy-A4&N-;@dDrsIgY>T5Os0p=H3bypbL6+7({cwMSy`dXYoKPi`#cIVAuyssXmG(uZnTm^G$e>5&)riyaN_Nb_4&rmAXL8i+>7m@QSb{eCfB6VG4b@1#ZP5u7qj`-D4{Tx07cgf-C4L@?_F~n`uH5$N1uQF0EoCmw1JW!6nb)<hww9<-%%2MiEK`-p-sMCU=o0{*)HkW<Ik1;JNAF)LSr2YJEb9n09xN6Nb-izF7`?nKiHU|E6^F?A9;DW8!()U$uwm6`v$JV4+zOEo8*0mW!`>MvsoM>_QkznhgZw#4w?Q{dFiU&OvYDE2NMU~Kv{bF=(`~9xp{1G@3^Hi6=0AVyPi$S2+L9sJG07k3@tc36B`|vAtzhG@#MiV=-z!j&ogu;r_AZx_zEPOEwjjS~HH?ffG`O2qz)a$?EkL=oL0AbZw^O%lEIX^T$Glw&&Q!yOo4`QlnNf*e*rvcp9x4FnaSbW1?G#GbsZJr<nQCCP<~r;Lu3*-dCuw&cODUw?{cR&+2w%^YN13%WjNn3M<%O(irKGaXTsH$@gO8MmrA|ft#24z~uM|6wGLf;FP9mP@*~rb(s1WBmvVx?QhWPtbR*LzAQDkm&?OmBMxs&!$8-1ZlXIGUFF`-*e0&jc;jm9Tsx--SnYf%rn+6ihc>tTy_2<YFw7lYv!t?0I@v-lJKB`T2Cwh@zd&Ct>gK0=E$dRoG4!s*N)T9P|G4n%mN)&@gutgG5r9eLyp^PGgyY70Qe_vX++e6Doxt*GO`6Jf*$=%_6^Xs#=6P<-2eE-dq|jc&*x7yP&S1;t|R(ITo4SkEGrJtULWz>Opu3WC_|_HuKwyu>~+RS=~y7eP96>HY{A!64wQL-6~-)iMU!<k$!43;L`~cv*~DOB)qv4Z1$<h!Cpku^Ba!Iat!+8q)@*c};Er*LfdZ4*7$egrG6dK8t})3WS#61H39uW@{1AAnrQ|3|zXxBG2OTN{<-Synq)cG}vD+MC(FuA0}wm%)ryV385>N1;GabN)Xr9&F4g<YSNGWw&uEg1h**5=oBap`7*|ZLQTzjib1IA2FIm@IA9Qccpwh)ZYxJ-x`&+jc}R}D1wEw)NOn298d8@c?~=+XsW725Z+J46!uo~g5%zI9nWBjMaLNi)f_*Fu+bQeXs<#3A%QcV*v(%OorAY`PwcgN8V=^)97wobBtnsDnm(E74V!69mo4?wLih|u%cU(Zy$FRU#fGL;tCClk6@U3h^nDi41d;GS5!y6B^LE~EhU>vm8h~f<+($TDen1w8Z?jLQAg=!r%)L9HPG{~#0ZVo*tk2);Zt?BX`n)TNCO?08K$-Ww2-1W5q!dbOPFio_jPqS@!*L9|n^)*dotewXZ11;w<s=zb7B>TDsK+20V47CM|^<QUO{5EjssRlvZRS>8g>+%3`16ZqL`hP@Vs4g;wY!~W|TovKF_+Qm>0YvRnjS;ycVZDiAF}ndFt>Ge|5={x_q3a;+MrAnq=#Xbm!QO~+pH2^_13ytX3QU;aze}C2b|sQwx>c;*?eT&;r<Vc}YDAog%!XWyrA-wEfV5UNv2_?1kVRPLvKg2Fh(D9C7ZIkj>H#XR1)_|W%{S-BWqg7ppPUFM-cGiPBcwogs8Et6Hgp$<jh?DY?)J&C@?H%C$EH%UQlX~by7hREShph6K#lHH(GUc^Vh&gSLWMUbEiVt&0-xMGR+~2dqMAUthR+B*ug9h5AE>}K77fg)V0cqb;*P~$@gR9ge^|Er_%jWjSk}9`bsMMdN+s&F$sE1nnl!F!L2@NAiu!g&C!o!N%r*{uv*g|mB_voPdlGa2O)p`#vfi*1kOiL1J7DM;80zRgu(bF=twREI(P8v_Wu|=+N3)hT7^}6%rpz-MIAOttt+X3Q;GD57T>BhEMLvy34xn>BK;KW*zyprG6qnMFg4X{T3nM#Dz8<(aMs*8wj1H!I28>8l0Z(y0{Mkv_X#Die^2g!T6^Ew-$YU!`$3%<)0R~T}&C}HbG_#j>444H`I%!2r<LqKlULSCEXm-bpXe~&Y#Ym_xwZgHXP&msjhx2dQz~FEBBh}g_pV^q85_Gu;F9LC;yI%*u6sHO9DoaKq!bDj1II}o@{PTY}8)lqRV3<o$#8jRqtdPe$vq{bN1B8$2P7(FxMG`!tu1+&IJqSVH%*aud9Ge?%@WK7BuX#7aSze~gfnSud!98THpD&{4Zt3=cF=V&Gxu|}k_|q6ST{endUr2_GlxzBa*zqp5^M-_F_+Vz^N5J~C!K7_9d^j6&tucO8$su5fj&d8M?l3Y5A1g!Uf!?uo6|SQg>4*XB$>f@70O39Nu;^hM=N|vLp2I!^w;0RU7A#eBMvOmyI&%OKZWL~_ODXybaC9f73C^wgiBMin$bQ>;(O#f>KrhLv!l+Z;6U^Znv`x`%e^Oqh4zfIp$-mFFayy}j$LhF=ajE1vPS#$ehK{&kXt1gAio^c0I8jJ;e?)}*n#m^`6)s^YH{DG+8l`U~orz|8cCvtC^Eq&%Ol;$u=oPwgH^D-1Am~v3&}d`s?5O-n3Ej!Q<@l7x8R})2ko%f~m=2LRBT!^Z#IAswgFs)OU3OcHA&|r@Jth}=UI8PpQ}wgJ%Dn@P{+8<u3zv{RMe8m&RFBF}v9Zl<)-?bFDZs3}I&rX|=Fv|JKJ9Qb8GC0M%icqrH>)%|85FyTt&7+H*GK4@LQ}`9x{<-}Qn@};8337~k~{oi@33y!L1Xb3t5BpZQjRV@R^wDh6>$l*6`pRNM+Gd>`qYt<H{|}@mE-qh_+IlYH@>5QD;<n8ZeSM8WK|Dv%fvKd-e&>PK<`S2{qGE#!H_xZRZT!1DcO`;GXuTzinMQ+)q*U8a!SAk@F>z<=p`@ZaEbwH-@LiN0O4k}t>b*Tx?QKFYw2e#yxIh<gP=QpY?sc%YN(j=KWQtadlSxrA!1ZJsDZW;EmJi>YA>eFC>7SidqkDdoh=%8FFRwUnRwt)tn|~j@dl)?M-5K%wInF6nH-s%-2A$h$B@h;8DwbZ%3$ClxH>EX7)741$13k7m=FfAT|jImO#NQaO^mukm%PLi`L5gi+OM_&`k_`~X;Ql?@0y>V3NA!F$BOQ>X)IAIP$%q}Ivl#yfl4WN!4JiPGwt(|X&kqS#7p6PJ;La0tWh6@G#nJ6(sdQ8%_*j4|6(Q(R%i%bQ*w}gVg5gz@gN^(9MS&)VdKaM*WVexxh{;c2a^Hp5zB$?Kr?tVr~4$vC(hj1A|N4u2}f?e31f{q+kfjsV29$a*4eNqO+87YsM9;Z&nm<aPFD);rJxMm#=58APF;IsD@LWDpJA3KFH!d3=fc@tgH<fUNV&w2>lZ{8U-VREYnGad$sxPKQEj6R3Z3k4@YVB&%+6R4?oNd)9pq5>CgQz^cp0JP;5}dosFzo=Xga!Q_(TNBmpg@72y6}z(bNZd_d;6#I5FOR&XK^@Hk2)g4R8^!JONo}oS0m`pivH?3|@uoNKPNj5_Fge)IMnE2I#D1ZZIA1hPq6xX3gqGHGwt<3O8pI&`%m9WcN$%naEYTk(_n60)`pzG>SdxHc8FeAM;BOGWxCNET$gs;C-Lh(si>|Lyyv!YA;FsDvWzfM~rQOQSK060QVwOGMZ>t*LgjB(liDDlL6T_S;m}sF-NVRo&hoY8WI4G32H@b{&#N34Za7cheCx({j&9a5cb6d`9Yr$Yi_1`lw6FWM;Pk+u@iL(bSsHdEknWrbLQh#^ONAT(a<XIxoL}#K@%}4EJN-QhhoA(Sqt|as@7?2B$x3G8*v`2;$+oLv=((pdRAp4%^=ogB4}0iqDT!Sxq)#UfFn>iXJNxMVq_cG#)I4+3nGE8A1qXjrH}vM`)j^TE#+M@Y3RyPvA05d%{pNva5!s{DW-RrR~$RyxjvUobOCKt7vfJ5{*x{4U?1YY92a0FiuSS&(y57lk1Y7F@Y+Ko@5*^1xqMg&7h-dd#HX0G=icw|DM16XJP&?N2YqB2{1CD+Bo+<e%rr6fk8ELt6ERsY$<VHEiI}UTFs+O}tBE{+z;m1sNWH43NcX%0ByE9}7Vo@RwBJ{Eh(<Bvd>GUfJ=IukI+tXAytU9hM1idDO+z4;JS&<J`ps6rpT)?_<!Q7unMR~V8*%Pl?NC$|_pM5Y19@?%;Z<Xu8OsWF6~tdDb(yJlnkAHF8i4m&z2b|tMAe2|sme*}=;d1C`ITHPE1(dtel(NStG_nn8f%jsCkjP=p-1bvai4FZC$drRO<K+vqm%;VXx=Wf(7Og7KHIP=<OdQ-e1<7{O$g)h@MGtdwN|9y^76D!NG0wU;)xI3T}@sMuh5Tcr&-W-EoQ??hnLJa&HZ1Q=n+)zE|oDNEG&9wDSOuuVW}^{?~}XY<}zXTEgD8093kZf9ss>+tmktJcq*~$3na1L9~;LV@@Curhrs~CRa#*+w%FYd!G#Jj9}Ne1z68jl7{h?$b=v*yF>r&Ii258$tOAg|(Gm}f$(O!(-h9B3fFv6BXdHPsh?86cl_A_s2aVY!riY|2#SU=aOdr2so;PUxnD%vj2nC+;(5x}>GTwp@C*}MT;+0@9(=an!h{}0z40sCmc<gzqvQ9hHf-}TKrSCd<%Wj1v?<gJJqB1UkhCKOilF*6Oz{iVTt2mINL&DhB0GLrc-M85-W+kLp8%x^he4-R*5BW`)gSIr5V`b=?Wf=q0W}XY_m2zU#xiK>zWqeqnVYI=Ff#qQd&ssE4^pu(yMH+&~eJJvnX#AnkBP1^ZZa^M11!7QA`WDdq1!ErO{#PYg^E+dNqgkurtHzah^5xhI*tLB6idTD6CBo`-pYoX1BjTq(=dg+d^KtO<IoRGoAa0|U*n>%!B;)YZ+>XL=#FN=q+~&O^ye&LF9(W`C?K8QhjH0o8daxFL%2YhCRMt4;#Fc1h!@MxNYxGeQhp9&C%394j$<zWM(eo9tLg5W>wioUxS!_N-JWK`_n}Z#|S6EHfyx74r5~$$^3nniherQ2%IMT8mkh5B-5`;;_*3R$+;h>+H8*2`syf>V}oXexryxX*9bl%UBUNm=im99L?Yz%!97j3`Esm}GD?XwEPSmL#7e?wo#X)3#;^+P)9@VOIBVp}}wM7?telS2kI7#Pwk72HWDKMcng{38grJdp4$+SzhBQC1$8zLUm}kxnqZ%+(}ihdWyvYFG|Nn%#B77p*5D6{}jry3fAJNw2Y{0wCbUKawO*LZoIDYcfTzaGM%y`DWO>J==2hHuYKrh6go&<Ym#-^jaTi8o0v32i~WrpiwP61t<6s)wCLiwHOlxZMae^$hsn5<en4HtYLT0pb$29G!>kqegj|XWJR;%?g>!>u1nuJn#wJ*ii-W{e8<s24(I!!)-ESDMdAPbT|!7LXk<{-i2+SM)&H8u>kd!nPnW<#C`%jdW!MibrR92})DHkFY+|wtf;)SpNi!Eo3LX!}n#zeFKnOWBx&(E}ZTdAky0g~hf;df@%zlmg?ibbH1uyFQ1DU8YNEb~Oa|$QlZIZhg_gZ#hig`I0OIcnvi>wAf{^r5VVxeWOsC>?6<z>F_TC`#0^$!y4@n_SZCo<3__*xBJ<(MsngU=@tQVqq6@+CLUR@<T-d-`X+)j)uy#+EKda7FphVAqgfh`JMeP2Ae%P=iG<99>DV0N+H3ashvKD?;{!1iDzMudO228?g~b;7h_A4x1Odrq0Gh6`fjJrMXt{lD_Gfyhl{G1O;?xv|dFGYf`&Vm_)tf8>NFLq@~{jb^IZ3V`D46dTLg#)SG~Df2Tu2WSg7XL=zl0>oZHx9A(kXS4l6LZ6UQR^a{*@ONWIewgO31xJCJpEh06Rzr=8Z^z9@%F4EB8k&$u_h)nAcu7o7#h?JOj5A?LXSz8cEH8!~Ke}tAuRk0Tib42n^`ozMYQ?E>*BhD<OoMc<C;&J%i;6jzjk*Cekvbau5b+YKDFYp*GhE>i-zkmm()@;hkjK2EB!VPCBCEr+~T-2GmgAUZGxrwtzjlh9yW%@z?6)NG#gQj&2TJ8nD5HNeiIr(_Xehb3;1>YPo^c2+tg6l5-20G|--iy+APe}DkNz?KSz0ytf2;-@{0B99J61SsJyN05JOF$b@{uF;h1{+(^p1|D-BzC}Y!W=2M^S@k-@%LT8lM+}#sG!(g#sG^wp6w%ii81nW+<EH{9lV$-a8-8}y#GGN)VCXxBeK#G5Bi)g87|v9S`zjk3a0#9fQl3Xsojd2NH#^k<k6ebj|?FIn$TgyA0-ZOt9j>qV{}qy9_C9>_b-l$bwBssidA6te($O=@V&hjk4j^6hwe4Pob^?c9WR+_2ym%OZgA|YOXttt6WzkI+9gSeySVipXUkGB$;u?=Mn4*+2jfpnlK%GF+zOSlS`J<6X?v3Ux_a>zPuEzK-Qwxdnd3O6nIDxh<ffeWAe5~-P0$sREPduJ5VuEA@W*vHw;9Qq3kErkO2vxm&-+c*Lz)H-w8uOko5ZW5Ppjylq?~s_8ePL-3<a4&{#BXWs*~Hx1EC%RL0AP`*ayYT&JCD4S=t5bC_{LdIr>#QI1<AYm$`zDL{(_1arS!=7sGadLq}cx(C`>w6FK!D&imC_sd=xky0cka*KHaRcz*bs!zmjpic&LUhJ2jG<BnPfZ^C3O+Wd6>?C;0$5bD{&jM;Ot{3XJ2Sw-8^w}%BrNo&19VuV7+z+M(jvmF5_`N&KMAjt;j{Z3B{haO%P)174;;va^4BUOcf!yui3X1yzI!vW(=9Umh#A)n1@T%-2ED|nywde#XdS+I=jA9Ko2AH$F13vPzO-cczaD?rt}*~BPN%#pNK+j2$y*%`y%#~b!3)H90Kl$ZAkE*A0hwE~46zUS1${c$rC9^x3?)MeB+HSC?rO7ip4@x8cS-sEC$A|*#071ehW-99}iV-7hFU!8qndk`C?TY^_jVfF|AED;Gvy6-x<0NSM%kob^su^##lqDY~TDXr<h4@Wh5{FoFL?lv9uH!vb(THk8rd4&ez)T?RaV()Yq&qyYQAsOvH))Xl{_m+jyoO@MsNi=>eMaF&}GQjQ1DZ(vtPuWc>$vt^_32YCfNq1UIX4nTTg8xYcF!K+v(jW>{z#S3{m0}g~P;s@mtq!DIb-2?>)E1FJkp`u5KnAV5PyLY!q6Grqfcj7^ow;{aPA9cB)<V?F!nFYQeNYA|mm(fSNrw<SV10pYZTcu@TaTt#rqogVZ&KJ(vCokHafArTQ5t*KUXg|nNA{ri{J#aXhnm&a=)x7&OYU6V;h6O-vvd=xMCAHKtamJ%m&apH2R@+m=@$%oO+Ls6)pS$}Wzqb0>DSO<*41dUrc$#5M~;%>18xGzX9)v?u;)J&%US;FP>fN6zl5b$s)K^|Cr^Iht&;Cmwxw40>HYLIpb_|;%@3-=UXWmou)rrkGz|j?-*~}@KK@z;HpIQG#Z)0!a+jYq`S;%WTvrR{fE@CxzHItvk#`CSc>o?SM^36v+1+L!Y1S#s;Hm8>oA9>j+3kh$>t6YJAy@H*#k3%RciZ2|sf=Qr9S2gp;N^iXzIk`ia4((rgI^jACS#}<eP}~j&GFfU=G*Pa>On9K7Q8KXd6}7$Yj5?@6%A3qZwL_tN%y^S3=O;lHxRdr4NW1i7@AnLT!@IAI=?T+jKvT3NRD9@s<bfwT@usnbp!9;lj+Jy^iS!>IA7;DYrn;qcwaED_8)z7AUgfToO-m}oCg%wvfU{%f)v?+)K=9;y;;rFvoyfrS9v!UsTEt3a>7L<e_GH)pSTW*X#Sf3lsQBJz){go!9a&5sfBF(i0>7r3v`b7uGVa#$SAoap_4pSt7^~diqcoM5aUy4jMPfV$CSwA06;rkmCZ#e{`q}@lbJ&PK8<`Mm8uS71X#b9TmtwV$`A$a|0CZn@t;drDg1SyHOR1YTho2Y7v=s}>p-?*fzG=*FIjN8AQ^0BIl7gVR~%4-sqiKw{((gIJh;nu#g4_`N?}lT5;jBSl0rsqn|oC^nu8{%Y9izg)9r&dlr&vG$_}353DK}B*8k~iY0f);tHC3kw1F|+xou2jHo_2?f+sR2P!*4t!JtZ5Ztx^Gt;P6~E>RWKgBReI1Evb)FR`XrE-I%H_SG)Vq3t~4Vj93Udf;(iBb45&5ZXP()a$YF<#fj!*WvZ>Xy>k-d$95Z0(se@^6qGl><ky_5Yt;yzk?s*Td*zl8^|X5%=&CZ)_N!lhv{=_W9GuYci6;;kGl0*gvYa`PoA7L2JR_iEvoY2#Ce(jz`+()J&c0$9_s8MBnY$Uk9#u`?Rgo$9Dgagip8kn@w^sREUvd3SyQ4+Lkc+TrKTxDzAOf@=&m?q?Rj6KY!@o;Mko|?c&i=LP>X0+2lC=eTJJtsm1(1uMBsHf6TRpQx=LFfpfy7>E@nVbXaH3a`Phwhg-i_*5M7$vR$2Iyb#|)XV{mvR+A5fy?Cbn2jxxsT3M%`PJwE>}PZp9&MmqcJOPuWX+YF**`W_Sr;PuO=>6d2J=Bj8=j3`fijogHytuj;(#5n~-AA4TLrEGZFrpRiSaxq)2w7i8mBPA<Nz&;|(urW#Z`wZF%9UDca7xBB)z{MoY8VJ=JPx>|P|4+NHu;;;bl`I}Ms2!B*fQS3w+zSuJ6=2~Wk8VDC<*yx3m5O9EJ`n>UW(6^-lgX3xHfPt`>2L&+&4T(?{OIIoh>_?qyd@9OP{ZRA&Qmtji*?AbR$Jx8O9(DWTgf=5r5SHbgByfNY0ZSU|HsI2H8VAQ1!x|31cV=%LvVyOp2d&lL&ydDK5e;ZOzU*?27YU6@zF<~89f8qk1#C+HM2QukUglwQh$z7-ph33dsjeeEI@`GtU&*p;TU>gmg+NgyB7%%kPJCeJOW+5EAHjEZPi@Vg1vLdMbYhQh2uw&C%mab^srrf3pGlys|D;n0XNF$OOfyIS?<^G3!zisAtgg5^(ys|iRCI)I~{c6gF!<1dCPpnI{X4}k#UC45b6X$aceH3Ps}LSj)x;`#JRV_G;{Rde(VYUOv$-iCY%-PyklkM3Sn*@`J$?bQ}rR9xF-RzYi$zh4}4D%3lRa~C3*n7vg>9fRW>W30dz_4K@f7M+d7%s*LEe4^OF56+>sV>dm|2aOV<+b0*nAJFo^lY@~Eb93-8PU4R<PbG{q?9E{_&ByGlomV5jxr%cT%#Le8XHsyGHH;8rhkBBVXPR%gGx{R5uOA#{!ENX~_1zJV%&sF-o+Cr)r(Fpf__<z%_dAd*t+2_98iK>%*HQ$>$^LYVyCJjwGMhfZ1zE)1m*9A!TtC<C}kDy(g!V1$5U=#NSZkU}Q-VPYdleQEWS%*><ICQuzv(Zd}Wsc9hcCFEsU{oypEBqX@oF>@}$oc0+mX?Hs~ez!VjD8m1+Z;B8gF~lLf&eB%M0}S%i0CT};R(<BN>NMRpwDTotZwX2ua@dpyP)Vy{EQ4d!&M~2uDQgRFKGcCs6Bm116+w{LrQ&yq?0=<Iaus~0e>jVYUH*0*6soUXGLLX24Pnse{glqEY?)UQ&blg@jvG(3q(Zaw*Ru%;^+@hqy44Q0)&=2adQ79MZS~55IB4*J2mwwu-e0lBV2wqQkuNf8{19s}8az@og<SDtLMvY!BrRzsIl(=fvFkLcuKdSMZB_RJk`c}zIjGM!aJXA)RyEn>6}+5&W-eaD+u&B;0oA}XUqFiCnMOU<Y##_rgTd;4JZU{Oc;UXl;$#RXp+IlXY`k(LE+#kZp$1w%rQTjqXh)!cH|t!nJ(!Y=k6PX&dN|Eu9g44P9P@oP{i|hZzrdXN{X4<<SF;W(ilb@Eu`X=_{=77nag3?<#!xa`yaKzsL5c<aaNkve%R(}d2%)s51<M_R7@3o(5Cb;r!4M)!@o?k}22}yThY<)}RyO>*9E!I9^Mk;gEYqhoX=8w|PzpRd1|P@T9y~_&v%Q#_#)2&3LNMd)WC_}Dk4DhG^7o~m#K-?1y38Ts(?=?g^J$mlG?eAL(WNmIx9W)ToR?5E3{sAeDHWz9XwafDD`JiVX#Wl|UNpX)(IPpTpvt;-i#bQ|I*061@5s854&Tz_5_w4w^TuaWfA<*->CglEa`5DsCxVw&Yxe^YpiQJ@AD=hS#L)^y617Wg%)glbZ3y%p9_x`1V&AGhbd70vYe02AtTEG2!RaT}T4xrfyTf4Z==zUmdIw*jyqxWDYc309s5mGHnc!lQ>q5+<pHbx9?FzWWYwe-LB!5$Vj0C^Q8}C!_$bt$1^6Sb-rZIv~Cj>hy@)HM1CrAW=Y)1N&DVjMH*}I}Si9l9{^s;yrXG4Kz=J`R%PvMNMwTu($3W$v#Tk6B#XFr&MGo4d~d(h3x)~l_`qhnIQNe#nV+&5v0B%eyiHF_$Rf^a<0H`kE4rE~hqNSRmpk$eO;W_Y{eEWnRe8I=0mH#6I3YsZon1PP}|Q_t3eJWxa&;D6=+YjC@QM2jV!Z)5}?^T<W7GjyOO){#rMh^6d2PStSYRoq#0kvr+?ZY7cqJQ*F9Pxt>WY){M~u9k_RR;-!7Y2I8Y#am@nABkI0^cT=?6&8@(8Zh<8HEXuTd&iX;&}B_TiKqBOI@$2;ZJ)mCRBl%5PBe?cnl0Y|L4NPc`+<Q@fod&`LUb3$cBX^P@}eFCx1?v0sNN)MQHElvB?jxe7E+$Z#d%A=f29DSRMAR82g)uq&K1bO5l75yfK?eo0WvJiRwj)B>igXQ)y@}Sr_NzN`^cYKk5tay1c;|CFo0MuV~1@Wshe{RozE07k2U<M?ir?^!EjNS){_i=e4rz0MGl1MJz%BhObcc7*q8yjoFd+j{5~Fjr(C**)){d5G)2*&(w2&G`OA6wnvNq*_@#Ar9&7O}djCUtvKG?t-0hgUp#J})?ZZJ-FFTK5^L*_M+E=spf#1{BR&9g<y7gO2r^07~z0T)+m&L8EEF)pLOC+a`od!e=SbTI{>3sS;JO5&m@{6J3TNNFO5Bnk5Al5Q8uz0vn=Y&Uda7kekfJcyHB;;jc9ur8yP!v6kGBCx+#U3=eYmaXswsG#vtCYTwT=56L%`L9h09Y#UODkI2f;n-5fh&a3j2vUG6*B@NiLhe=uhPJgH_7G#N7iSu9chsy_-r(SnZ9Xa7-23T;GmK_fNpn70t)UwbR5T-Rl(}|-Kg-WV<hw@2Ll_UT8UBdXV&zbdX=>EKa*q?zS+o^L9W0PkWxu=N5qg}LrWVZtcguZ5#-GxsR?HW+xp#iEI>>3Bi#(=poD&?5*#WbJNs%<o8~RJY<7qS4(e^y$`dNp(NF)|C=p_u<Y>VC#LKgn^LhGwX7AR*hVv7<msInBu54F`*jIuT7C$OJDVSM_vDFu`^IuC4S?kt-F-iJy<hwW|*k*85VmAa(eb0_vEu0ER;u9mySum%4#BVCYN0CNQlk%RmM4xZzSr2LqS=GedXuA#v%KAahmfC*#J6ioPFu}#y1N#Nk<yEjNu|@Fy#Ze|Nj3&1$VxO4*47-samH;P<!|%EoYn&?$y0dL-rbM0@O?M4|E&vZ}#?{fbIajyB#@a!ERFN`*&DN}D*OJaOLvIFQ)%uRJO99FxQz}0wOK~kwkrppu8o;o1L`?~dU8QFE6iRI2krIb|n13lZk}!*uC?zv?1IK}qj;D~RoM(52=p4aWcK7EyMa%`0A0}|)O|q2m!yQGA{)Ll^c@h2DlY!n&LR=Z)fMPjTj;^|E>a<cG`0)vW0n@M~<0)?9bp>O$?da#DB5x7H_x-6F1;m0+I(|BGS$W2dl_Iy2L*PP?uDqI^0kkh-v0Y*84YU;NcGbum+V*)0j0|LvR?w$wmcs3_6u5N*>b*L<=5hLUg)d26!8c@LShN<UeGhR7=d*O^pmyyhWSlB<3Zlj|fFlv&YcL;)@hm9y%BqOYd9!J4rNb4+tB6Du4|gmvTnlhNMAJ4XXc)*~mno}xxq%Sbh83m-<@YML)~7k)q|X2-Hx9txRXd5o;Ncnz8n<KOp}Zt#UbK5==Icu+ij2wyX=mPH{|DFoAI|+>jrr)-=J(rw6f3~bWwMW_un16H3QX^q^v%?>UE!JT28R0?02Zp|Y5f_&-J^B9`M<=xa2Z_*tlj!pQa=^rDxr|Mxuv8~D&aYXva9G$PCk>PTk#2OCMBtJ<hMHP{@544(uyBlIoD(b0$bT6;ch#Tz0KPX3qgiDxI3_NZA(wa+;ScisR|%IoJZAyd+45QCdqcj+ybN5dLg8E&uT|kcjskt!1N#>gh=d8&x=6*z*bwUg~HNv!*FN*&7E=Cax!F$LPXZY&B@ZTDsvH%=h!P7LE!<oJ<6)Q#)w$%OBi%BV{fEb`J=MUe&~Re>0jjF*s<xCW$V`3QclO+37&-je;b^t5qM-MSg4q-F>7gPXYFRJ=Rs8}CT=R2b$V0Bxsq+L&i>Nt#Jy-rmH?3pf>=5K&mN|!59H(y3Epp5g%!a_w6^>d<PX&AyKB6GaDqo*V0yIBK0NG#;>@bU1C`wK`$7nWNKj_suT5j3kup?yt_O!qWS(s^mu#l6gyE(_<%o{WKszyF^&k{gnRFvrX9>=F?&cYufk-b_r&*ATty5;%UvyYlYTL%Q+0qzgTU(>W3=T>T4iR$HC-6yqSIESJ!Ea84lf;nA=gFL`*ea_f80UrSZr$FAT?$&fnrqy2#mOYcd8{D_UQuyD1ZDVx3QU8c#Qm?|LduhMk?5kAafd3O8IhD3`jvWcVYUBK21W#7{X?wD<Iq_cd1q8&8oG`TVq>h!51rKFZ#_A%)ju>M#jzJV0<ZwpSOyXtY_mnWL=>_%0w#EFuntIl7$(|uAbfO~_7e~-VF!b(ZPc-2<L$ZgX`U&F4EB@LKekATuR!rZr`X_S#3oqJO&zy)H%5#_C~f0H{(W@GJ5i(8Yd2M;<^Tj`ZvkHtmD_s302+sog@uO|kASw78FebEd684l{GZ8QH&HA1-kTU#ZIALY=>fXbd6Ut*2IBjFegoTWM5X1%tWzjXH3EnE33-yJ4Qv*;HV+sQP^?-(=K<Z}hUUv05Qk*@S1yCxSM`Y&<2<|z%;5ok#IEzzc=R;~4GEFP?1m%ly!^ns#1{<~kb!LIXcHtJ!Dh6v8hvc+ml0^z7dV?G{i@>?Er4e=EF%8Pu=p<hwXn;+?+*m;pT}#4_qc&la6Y%OSDWK*_ZOMZT$1BWPLh2er1OYL3o|sh$m}L-<*d538`0lGBB<S1%@PbRzbdm79=?oA4@3`F;ec}mL;m-?*s^rfCsxE8=-!)n9ixo#8c6*z<c3l~K(sNe8SRbScrXQjQcj9#3XS!%Lb51jgH|yW_T&8JX~KEt0!a0~9lf2p*4prz4rv2i8Gva3T$KmsxMfJ=MalU+;&WXiN&PU7Cn4ru<*DOo)Fe~ZWEI0Y@fFXA)+|-UOHxfpmfH9Jg4U$t2R=<(Rv!Ndga`&!^1qqdt}pCrN-XCFF>5>Y>MP8gbw5wA5#ouRmnEs=#+U_y%qP2B6!JA>g4JHRn1;T4CqnANx0RokJx?H-O;C-LN}8dq&v*qg1!SoQ)%C=GY4boetKVQN*kQ(_lwgZ<^l^5}B&kzs-AqXea?-K%&pXI$9ui^_5=?dXa`E3yJ|CWhhI%5ar<QR{;C$dD^FTQ~9tm&<6$Gch<;TOwra*2q!8k9^r1!Mi-KtTwg92b5qL1UCw<6X-I7pA|)?fiP3`qI|2lllH$)_QW+jbWhUCpZP0x;<WfvtykEI6dgo4|F$rDGCZ_bC4Ku8jVozvG)U@D=R;3xk2%!(LhfF90qD;*WViaw&!D#P20tQ&4U=@oIlaCZYvve-an?T;%G(-<okR5zt~YxD|bqmNB{L{)z1RBlX@xL<lvY+zW`J<6k~f=4H4(QDfwFLbhMBW~(=>1vu7k@>oU^u`{<qt9~SxJyxsWOS6RJCB$ZTfF&XXL30%Y^3@9^=6=EHn8ELHJ{24f{`b#KEKbK?gyGpsF$N&0Ab7UN#hu}i`H;V@4#*SU*ZR_hg@4g6-7vynNQ~HJH~DQ)f^8xV`)*^hUjI(#<z5WM_Cj_TH3R6VQBuw9m?J`oO_-vbqKPGv4ZlW>Xje@`J++N*$eTM1&a!#B5_;g|G{|9(bRYPzA`oeD_)>UP|3R=Qv`cC}YgnWbn(coSel{939N6Abx&HL-$C<bDOt%`LK@&+JSa%^+J6^_rbNT@uHbajV<OMkrq(TR!tWG*WGE6`uDa)J4%G!6&3U#6rp>GNi+aH?~lgxz4KbXUu&)|_JLjxvQblMMkkvxE^t}opJd>?U=A2DUA*VO4A_U3>}iXql>t-j<oJM`^%rX-SH8BeJ;d^1rm!hTc=Z8P{%g3k*rWj?2O#HSoj+&+7Y##3?SLZ+HEgyz=mdsn7Yz@zsCM-?FW#Z_Vm%r2_*AB{=JS*@@P&&3F9?Az0^1PCex#E*}N#-ACImRK!e|LB$VYj%kw0HTQ58*D_?VR}*`4!9axC8|%<!<*ZYL^hw1o8>Hbh^%n4*%dpc3j4i^9VH5+Id&@X>SkdEbaH5FJ|ASofeQz~qYmQ7IJnP*%|V7b*qzspB<9lV(m=?RH3)Nx9LnSm&=*MwZ5bLY#K<d8M{TKWI)rH`0?<N6r4@qV!XPXUpCJ)+UBRk|T>>tE3qku*_i$}L%`r2`R)9TpTrJy4l_Y{X{`XT=3SCB^AJ-((4{3gW@&8=nJgZEZ5`;qRaU21eZ2q-tRbDABrPBdhZ#II!uS%IEtJ5lrlHVin3@Mzgd=)V<(#TIoN858TV|$Wf4E1IUczY>a1hj1$?_}b9MZ5TIL6K~Mcxck{%XCVSxUdHrC<+4J!8FzilIohjCBWl}Z#$QQE-S<?aBio11}Q)dgaUg=sG<HU@2O?><m6R~LvQyGZ%2wqcHa)jbt9}04gJ01k#<qvyFO?|LH}ZV9W>$#rErk8VjwWj77b6w{<k9}3tSmh14?j1ax;>eYw1f7BvOx@spkeAdJbR;=r?G0r~#&-Rz`$!p1wXBc&X~xx~P*1dWg}<8Fb^@qwjfMa$>|h2p21oB3bMNX74c_5PN5w48&84)3OA4gY=I{9U@qYe~iM}p|?Nz{G9<{?+VTv!nQx81e5;94RswC*SvBOMDQhW9UL?3H`;OnMW2ba(17Du$`haku>iEkNMLq~+%h19&)$L3cU3+1`eAnH;mF>RH4K8oY-Z@kM{K|i&B37YIm2a%1_WnJai^#Q@t8r93_JUgsog(zQ62ck2iQPqasS@Y<f{-^*DDCi%iAvu5}Wiupn~|XzY#2Kg@?h9C3OnuecQa<fGt+;9W!34f!t_EQ(T9eI_AOaX5nV8UFk*(j1%V3Q&-z;5Ob-XP2m_Y*HJKGYSTUP3LGP|nOo_brbt9TXr!q$lw3mxF8V<?smd%d14BgdgLh%IbbbDPOv(H00Fq2W=+<1Hr9=Z1=yPoCbV<I*P!DZL<|fcg@1EN7ZMPb184enH2EDMgwQNJBi8HxbjM2Wq-^Y_OxH3@aF>|@cd2DYu-{;nb+zG!^r7s9@h20})7SI>)1)WsdvMM+o>C2`PgZ9Q@>|3U6DVlnD7%ss=>7!LK4~N2d)eAoaqMtuUrmd&7>H2gKdG}vo;Y;a+;v|9;u9}~spu*&E(TOOeyUz?PA4nm>$c9gK(`i@xo)6SysbCIN04OuiS$kKELKxYh6<5e$lT@^+^x>Qb^M4+A&Kye%6=}md^?=z%j`+6B{MP41Xsb5!-g?%H+jcUdh4vLHiOwR@=HagfADV7DDsM-UJ3FK>DjiKO$=nszS}SIlT_^%3wwrgRejiyjTn%ueF4t&ew_%%m?{HBKX-LqwxH^lwFb*J8I@A~eTswi^|2d7)wc=zzxAA7tbRJ$age-t<V-gqUeo(Cv*92CN1_wZfrH901CS#*?oDcd{S^Kx+%~VFN00~Cc*5e?p(nQCNzz{`$*g^D2c9rRFMIl?CXD~Z?T%-6t8^u?n<|P|fHnwqEN=KH`S)YTN2OQLg9FK+EJ0v>NQ7)k}?;&!P+(9T8?YwExCH|iD53U0od-l`?h)97{k}IBP`h883DtF~Y30$mag-RJ~2kB3uj37E<`U48ehAJ!E7v?psqVBVxS#qr6Atu4yjK_vskOsC9h7d?CNN&lxZ~9vs$+rU2ElCn(ML3O1=s}&RUPwSyQT5+Z*d>3{W3RRBk_;`LO>T-R5;;7iYjXG9_N5E|J?Ty3Rk*;2IE1cMaz=XDh`dbHQ85%ek8y#BJ%5C?;Yn862!%;eT5%q_%djvjG&x5=n3U}l;NhFOS@Io06QG8Ig|Tfk5b8)M#tATA0Cc#e#{xtkYDcO?*BX>XL7B<$I^Xx#S}kpl`xcMR3NV*&_Tf)tuIX$qb{MpuYXC?n^uLi!JRK>XNnh5$2;h3z+!DnfK!B^0DL|)usqnw)56}2g?V2|uDH4^${!j#ip5rw43{m1h()z3vOHleZxr$^o{Z+96{#NOA*eK6BXoPt)E$R2wxGxn4s!teIHJp*<^<Q>h{A7-7ifeuTRW-PtdJSUJQ}eRUZgjuM;v#YwzW-M0a1A39qeCk_A?H<ese0vIotY0qsyL-s2AKG$j%0a>%@a@&>Lm&K3Q~vnMez_8h_fVD(KXh{bg8OLg*9@U`Q1L}@>hq6?WISHVsMHP_~RcI3dhpCsnm`po@;)BVR3u&w^b~I@-JSX7{oF#D5Vp!jUgAweV$|Nq`xC`a|pCNljQ+2DkU$@9$KSvx;Y|Znd&e%5i(AMM^F2<vY&=u+Qb)Hu-82t4>qOPFEm+!`?+3@zF&k$=fOJ1;*%OKe^P4Ls0NAW+2wyDn6hrMhkP>>TKV7O@bpo{4N-YVvtalckjL<~5FzlH{rT^nnSn-OPe92A%!n6Uf%udu8YroPoK-|{VZ)sU#$6G@e(jM*4E`p43AOpl`q8zrT}!2coNhvHkJjaxGQXb`tOL@ABqJQ+u-Ww7BMg-XDb8C(ZMv?HDtN=4k%Y@gZrt*Ue}<b#R^^Wm7n1AEd-y7$(^(ahL}8eBRitbWFRjXQ)_n<n8qkWNndSBT@z2(78{RugaK>pszb_^!=z2W6N<+Jdb$WQ@r`w{(WUH?s7y4PmkL__oB!e6S_|4Fe*x8?8{W@ACx!{FPh&EoEm&mWb6v$*`6Jb+jB4ThF-@7Im%CqPA%pyAE=f_yYO(1)&F&Qbi;^R37{+78eg;3?H;TbB6rzqXa5h+1Y=kbfsi^*yZ?Sll}6H0*lqgvf~U&s=G#C?gpT#GlC%Vyo)=7WsCZ~ufR6NG<r5Y`1@zM}ug%7WuCUus2oLH?az7;dB94XH}ENI})|SG0MM=Bfqw@&0j#JTXA-ByxywU*QgM1+@DgKLO`wTiakn8-$S7?oFtjRwNT<Bh?2}`pwGE<nQW=GGBmtUNQabYN<2wPoK%Mld=r=EM+-~X+k7o)!`}|uA8BtGg!8dhSz4sSa}O-_?Vh^AtzA(B!}!0|NJBb&}5bc8UvB-9ILDN!=@5W^8CnlxA^#qGa){z&$rpSi~o<qoow-3ZeUp6?PgldA3iASg$*~u|6q&BGG&Xr=y56MP2FV#?tPJRd6dTPekrVBz*D`tJZXfY=#T5&{he2S_^AOy5iEGt{IVCXMd-fqZYATyT{`1cO82}QqLFb%gEI}qP*Rd;_z&VLu6-L{m3=&m_KlQabH$VMHU=g=>*}uyVV$4Q=G16J#MD*n%jDVV0nQWv#wKQbi4+hqOypEBH)&j9+_A)HyBlP*S0xLsLlO7B;P2dIB|YhJrm~nQ7p5SUZGy<M;NrotFG*RsI8iETt;Q8GXz3LovhY=W)cPPfh;&YG-uRqaCzZxtJ|=n1((@IDgcNw(G#~JgKMIWOA_ArfBJoZNeMk&kKLiP3G;z>y#Vz%n)EaYxUf5^Bt1$9p#EZB|N?JCA(janiHG9Cx+0}>Wh~G@JPS$^$+es?ulS4)JF;$@-tkHw1y~kQI6{5X}tsZO!Dc*~;)vA_I70u$MBe?|Re){p`BSB+s^b-_j)CwBj_;gfPc2{ily3rX8MU7bA!&{>4V8s@hD`e1P>hkhlN(!l%(>I;dr(H2%nv9lGGFBzVL^d|aN34XrZiiTJ4<m(RS26Q1(#+B;*NRdi_=i6wg<EHFHE`?@e2{$2lyFP_g)U9_!pAJz=&iufhi(T6Wp|8m(0`TN9T4g4#g%{zI3L=mrZjZ7kuRdF1LQb1g|N*sRZu^d(VI~Dyf#_z9*EM=<h2G1p&NyI?g?|k3T0`ufq5m6n&?}HnE#u4D?^6_GU#+$qc?#Qs)0%QR#z-6ZLh5hN&L>jiLZ#Z?U+}Z(`dKU5Xu+eO$3Tb%6Idf`L1-<Lg9r0PSY?z{D%RT&msf%%Zz<0l={ZvHKcd%xKV7;Ds6#xFny&XwbT~?gG<)-<FN{~q!@wD^A`l}eT8o941N)a3~(i*FYqVH_gcchUFqqus>8a?!W+s_AsJeDV@?rO*C;d89XXAtnNPqeBc#!6Uik(lmrq3k>g3@}B<a#aFZMC%wyZ<HUc<*A32YaVUg*szZ(a;&HQh&=Pt#<U4~S;e1-P88$eLC_&O=XpW3jYvqEsg4pICKh6{rJqT9JaEL?}(|Lr-uog+Af3Z(-e8_DdWtXoN<}XMub89QTW-FSgo|c$VCz8sTx@#No2zjx|G9;Kg*AgA^)U7(PhM0nFmdywRbkWBiR4&Ujt@8X5Q##ltxPIDVD#HMkfrPtAcv41yr@h*J8Lj&wa*_t8srkJyUQFymZS=^tLbPouZIC#Y&ihyMJ*VneVYYMwk(ru~f&l{l>h&2dD`B4k5k7<tu<FfXPq#A!p!?BIFweH0U#R){wNV9d){0lZVq2F0x3Y*QY|sWTQv=Ow{KUo5Gxv7DdNfV8>$_nu!l#~D?h)%l?37Ql{}o>>!S&%M$kjL@JEfl`!ZY0W|#YS{r8^woWW4V{q_XLEdUk*$xKKmh*!gc3MmX?ab=TD^5;NatM`Y%VNvlUV|q{`Vg`@qfJ{07d{qz;voffdE_-MdKJPn%dj<Ralq2NLRToiwA{_7-ThH#Y4~R{@xl?yUe7few;;elU|M$%x=<Zdjb<i6IWS)E_}=6Zq7YA6Iu2QQHqVgLK*cI$V<EoPz54}B$6H9IKxyi2SUUwS`=H{0tNiWEs21;qXbu;MP6>{qy1}BAdRwoAq^PZG#V7>kr(gn5H<>Y<3VPJ85KU7^<p<^5UK(|HN5UtP8wS?eS>f(1=@GR<{Z5O-X!sz9cgEi5|xiX$*qP&qr9g=cx;u6@Sl>EDW0aufUQbvpiJ?wM<F$FbtB1!_uuXpHq8Ln3QrUsMHDfI3ech^D$huf^7a%QG(SZ_Ay`S!qme5Ei9ZV73}qUEL)&rqg&wYJIU@dM{ohCdNLXqI^gb1aPFjO>-Y*$2d9?!?ba7p8gElX!m-x{4P%8--$H&$GY(8jUj$5F$@t)$x?5T-elzMif1G=c5)DKQa9w~RQNmnGjTi^A&qQTw>FM=6`Q+Djh;mRO}TeQ#E9pL8P2+9_cnDmY}DEw#>X@5ppvI$SmwPRKCURvHQcU%J4v;YZCk>pw~&`M3)EcYsI5(EzotRV#!P$fU;KmvNbRI($?hDQxk)+z3fqr9yD3d^=%Dt39Ag)8X-lrT5HjFXb0mTq%S+g!|)=nbpfP0uoTo%%a;4Lw27b9oCF<>&#c%uDkBwS83BDS}H<#5Nde^ePW(aRXI7*+ggE%}&ZJg;Qjc)hw7{ZZSGQ0UqS7M$LVTjH2moSQ$N|RyT|E!R-iJnS7emK=%78fQt=rq!zrORkeWWC0t%G@G@OUEbDg?8#9D0tm~4>$Xv*~2jWH`9N>j~NKu9sSdZfm9fvJEn7Q>qLYJycBfeTe7v;Y=yaPk42Y1B~1V|`GvX<wS`3{0~EYY~q2Pq;kP3l&-Bu6(N5~X*+*dr3Y^2FCBCR+G6r9>d)EO9ciO{JIyym3j>Rz}3fPjT@Btt`+6;Gbbg+Yu_hu4M!avvcqMn)q;It1&KDw7@gzUwZSoQvUp)SThO6%Obd?)U+Vu`o3WP-PQ)8Z}k&8d@owU32J`(RJ_!~J!6?=wHMJ3x$W+H8Pik)l7c#nAJGbZFc7rDzaAj%O8Z4aAQ??{Ukqrb`eQHHql9Jv4A>InwEdEHm^N$yiCZ>6<X1-_KA6=<h%qT%=;Qo>LWw5v&MDe@o`T9i&{GUGp<*rTv;Lh@4h1e#tH2~dLD-O0@3BW)`?WcML<4DwR>1e{=2kO45-P+vzh>bPodN!GyIGr`bpL>sn~5QS4&zraD$okg?<e+31)`uXM{e<hwV9A1BLWDl&Vji2g8wou5|%*ReU5BT%s|T3$cFLdU1n2o8&!qgDpKTc0-0n0;{+!Xf5W<Os)<cWWzF~FUY=wUzy_!K5m<^5!<VLn@ephSvL7NXkbs`%uoOz;Ya)I-#Nk&=Q*-FyiKim35fFLe<&!s~jC7Br|B9?f*f>E_S*(^TE5V8jvR0vuLj4Ky2#7;d*rY|K_FsKshU7xZ&<fmz0hHRYwS6A*7fo?WO=E24nfHV)fO~-pVdZu?0kxr<AIVJYps-PQ41XXq$_3eoVprw$6hdo0Zn_2@*H}<+EVIa4Zk{n34gKN~K|Yt~Omg?Q95-=v-2iEx)eXRdO(TroQA=CPoypMYmMl!gEA!5JZ?xHzQBhWIesy|75jQvj*`Qm1dr0F;6++RHG#!4n+AkQP{1+_!Gp#izgXTSd#Nrt@1B9O-xyY4Ej*E4UO&2^&CW^Uo`92~!qy8c0cz47i%dDflk*xQ3TNM7VX3qhz1DtJ!utlD~F^)lXUUqlvg4bHn!0pjxl<0xF_@WJApkfu`yB~Pg9L1R>RrA%+bEo+JJlv51*fgZ3YyfOB0t~B!!$4{zx0Ow#AIJZMg3u={5!j*uxGV{?qgW2hPOKHarUMAuJhKZ9jX0BW#ez)95G&$XWpWJTIwPW{OK6V}I9!6*x{FCBEhPMEHfV!^@e^I1T<~$Er2dFc7BYv~upn4yfQv(K2tCds3{wjQ2$caAA^eBmrmBe1b^HZ}j;~!oQyWSbL-`jXrYJM?B1jsOl^fv*z@N=*NCZL+y|~v7k=;t2I;sv=_-SWQUn$<WV3Uo4_r~S_A3+-`*Eih9yTzXb6>@M`<N@@#m3^DAZ*F}pqa-zIf)lDkSL&NZuJ?owz&<MBnP7)2IeL$P1hQQ0M-DS#O!yKV^YFdTXtKYoJ}V+>p;x6?{AeqGAXtKRFl<+#6|GTmNij8z7RX4_S)G*74=fU>EcTV^a0G+ASlC~2U~7H8-is09aY*037e-4Wk|9gAVlM;TFS_kL%kX3!S-A8=i^&Y}LNJg5>LZf4oLe*GTa>CB#B8sY(Y8ox+Hcpn07Kl0vt8!~9L(?=I`^;&=5YU`GEe-qkB%Bkdyz)7xK2K~rx8c8zh=O`@gcy%xQPDPM3(+-HZwF>KF-Nmz`g#75!PBd9lY>H@s3|~59AIJZhAvSonADNk7J@7ptc5d*Shfl_MZ)#(}{Coaa1sNCn>4YLE`tCC2{1SbnL?>_&g`m5jA+6w&Y>Gpk3l&vxig)p+K0~ApzN&B)ZU!P^O!s5kvM<iq$3*u#r;waaO_Os#b``?>Bjn@09V0S;SXKjy4GN(#WpE-dI^W1p}YAob$5>-U0Nnx~?cA%!OP9?xWoB8jV!3)_U*C((7m-yyOosfqRKR(sw2KI#CXLh2V|UYwHnbD41y}bY2H~%6iHF3J*wHEVlv5W}Kj18w8-o2Q<#vF?k$~S2iuvYwOlnF(ZoV4r1uK#0{Gh#_5xKM)~uK=mxM>Qm6~fh@mD;l=&U1q85j#H{LMcjXs2seV)3HXJJDq7cB6%yf<X)!oJ)E6HB2v*3oXl{Puu|`zQ?1V0>9Mr`8FpO6EF(&8*|vd*A$-+Y=KJUBoy08Tne&%+rcWm9>Jc07t~G9PFe=`NR-s&<b_62u90GtAI-|4!yy=w_B<l@CU-YmdDmiU;OC=<(&uSc-H=!C=+XTR-Qmf%-UpLpad?UtffP!^L9*hmIISnOg>*ME(rBX;kwM-f@)o05%VvQT0+K{sC?5|d=S>Xbpah@!Iz+>zo=zw=;I#1XawSl@}5iAec-pz$4$Z#zXR&q(RnTuY9BenwmJEmKajoNx~v@dy&LI16aC&1QTWQF$3;COEo*lZvcNiZVwVGV2>RMt9*<1sq!(SdS0*57Een7Qr%Q<?62uFC>(yRiP2aM6h<DZ08+eF0qG#S-u0|AY-HB``TIF&Z4M9u2j}`Ty#;_R>lRRs*O<r>@%y1`o4}p)Ku9D)lsgDfyI;FjQa=l)G0GdLI9R^uvtcMxde710Q)`HxDdmb)RFZ;}aBS;8)wwx~T$BkMDd|k4zeEv7;E6}8z*(2`fcaR*9v)3%U;^Cvx-VQ-x_SNR|w5&p-aM<eCCZZ6O96;)`;~*jLnYp2$UCO2#FaJ*ps1$NKTuuee(`+QW6i8Bvv+y86y>=T6cuJt8g<!|6u`JK2ox5(3MnHFh<z&}r5;yBZG+B{2B;Pkfj89RERUtGr++sowr;=Z_#<e7{VeEOXF`5Z1Zk9ukLp4Ii1&TI2ih>~bdnF}%X@+SH$3Ui)3s41m>F*a0^y7dje10QFVan(1w_Xty$$!qURWUH@JY3ERhByE|rw6!^g2(P_3PmbUK}Ym=Ec2KF@<<i?$AsI=5XG<nP2CsHY&<e*UnAxzjicn(zZLIH_42rGgSpc-_h47DWevn#X5R>eIuUE3R3dAl^p?WA0jSOa%n|}kwi1PZ`j(!Dv6ajg6mC6YIEOngIPlM&3!-{U4@wL~84x_A65yG-N9M<4Z>?(!+p``<TxFGxRNKH`5yc2?C!WAtX;rra>43y`w$wLtTLkAVeQ3j%o~%_w1zerbtf?^grV>-d0^Y5=3xP}^W8+Yjk(3@lmgn`;yW0^5t?CgjW|F>{HHNJBcsgqm_(rwmIjCqq*Q_28Tos2w$dQ4@ETme2StR7e(}f`!G1;}1mG{O{XABd-+;GUNrPI1wZ_&p9a7%<a8rot`eyzadI2KgqmNx!-V0585+&1+frwhg-Oy?aI%8jSaLZ9vUT>rt16*OIEkDu7OCVX;?GF=C_d_fxW<D_Ts7uEXy^71BC|5;GbuS4wUdE)j!K#V^Dsim<mK(uF2xBry0-mXS!q@zhHyGBwB@qLXeHD+2gN0x=})mh&PW@ojcLMavBQA@0{sU9!Wo}aKN0|i%Vhx4h!%K9I^@e82dGsYg3njF@&>Q`5=xe7vqf3O1Qo^}OLQP+vp@RR9T_60~lyPKlYT7*)~UM=}k)Dlz=A%Dw$k<SE9Ly+MwJVh&t`li7cOvYBc2c_+yv{*6^0>sqZlPkJDNwm{UzyL5Nl1=L-;XpX}c2+HERtZ$9Z)Uc8K?Jh7f&07QKgoO(lYE8cU*DZP!@dJ;j?1VfC-MyPs6r_j`B4(f(|<-9KSa!=H2=(%q@?Zyj(f}_+@L*JePK^7M(k|zqE27;w6^?Sf@bIsz>$~g0tSQPoKPJl&=BH}o6P3G`0_xFWgsw}CBfu58{`w_&eb`P!-zIi%l*!!1S|<_?(a2%?kDiMbQgh-loF>nkc+Y^8))fn@XUSij|2=GWaOk`XI}<|Z8j~e=#}E3<5q$C!pVLF)3vVzi_>Jo6i}y0xUEuxrH>mb8oYWDQk!06g*6SodK)=A*cxWFj0#}TI!^H|hHWUBU@yGwDHT#fQ3+IO3k8jaiPwf(9bQR@1>MdWg-jD6<bS?ZjR7x&PlX>X1;zr<0~{F(P^s&{l~IXCi602Yl*}Ym?1#XqvE|HkV*ur3!vO?CrI^5WI!)?GMh8yyaDe;2*_`e`6vN3S=AC<iiTC$)VJxv(oj$$ks6R79(k?K`d;UIv3OvAM-QHA6gm}130(cp#h2WtNarofopLc-u`;!M_Zp{_GWQ(qidKKE=wb+aK+RcGjFmZbgbn%!?MB3E_V7L|Oy+Ec%=8~gmOMdcu(m5zRcrC9}?U#zvJR453aDG&BIag_}bc)$j?%d8<WA#SZ5am%_;^o}`oxP086KrQTD*L7r==|PX&>5p|S>XIi19>w?m}r&T1T88B3MS2|J?@@@qzp8YvVD2<|5hh{@?~a+gIlMrR?1*QYeD8$0382(5z(W9P@p?FxVx=sjc&a@z>av_p~AU<No*aVkUdxWSIJd8J*8q|rjpLjT=%xe4gk&wfka|_53ZDSsW&m$svzxj!}G{DZ)S7TeMZv4V#<8rX5sGtwVj6VM_C}#t#*(XS4mnYb%}$ZHuWM#r8Eqm|2m@%mg1a2mQ_|F!}1in2z57w*b%^g+PXzS6*!G<@s<XFfXEmgGa@3J!fuiK9Y>SHpfQ{V;uV3zGzqiFn&4<Dt0y*nk}D;i%gnvrKnHTGl^EH$h2}JWs~kPSh31tdTIJa4=ef+L!W6?-GNo+p+-uvaDhyVz`KTW!jf2@VLS$4F(GjV_uPA-_!j551u|&Vp?CNN@=Vac-aAN^|Ba#|pyUGOPo*JEor3pA6=hE4E>KlU36@zQkri`P@yO?`aOFqbFA6a0HkS)r4fc^oG>CVm<5AasDP;7Rl@a3$k>~=!QHfB6tfsv?p!pntLO{o|Z04o8gOu5aSjY}@7&Q}@H+7}K37@1997!&Tv?EX|;X?<%W%rrUb_k)gTJyz(+^wcuf9|hOHkqG~F1SN~Sd0ZV!@1fui^f7ZQn9nb1)3a}IePCM?T}oLD^CogOLbei8W8;Qh%+HERX^DIo_Xj&&Tkt|0-`H{mf^Jmhx!fj<8JE5D-YO2aWw*#;;g)@?8MXxq(Hih9hwljXN~b+jx(9zy*(M+mt5r2u<w?mIH2e;=w$%`k@B<GWgtCTB%L$E3y(!nLiMNyFg9#U+m1-hn$I%-omBAU)>?O2Y)e`v$P=*PJsSxCZBs7!0FlGN=&vC7OKY+)yZ7RM#;Y=i`kDfLvf_pgP7VFri3==A~g&zLO9w2X^twXefwTfg9bejUFmoUZTDX?2w^GuTl&0h^DxKymb$k5VwK<};HvqCwp&p9n9$cQv^gN;t7M#^KBL?LWucG#b}itWKayKz|y443V=aLN+`Y_i3*zDT2=WFUh`YsyIz{^PNTiDgnlA{qftBV87E*P-}BrFg$`2{o^I64Lg%#y{=RGbhS4Gr$2ej173e9AIoZY1#$}rrka5&2Hc};yLWt(wv(Y+8|Bbej_9EsYqDe9^fcs%VTWX&Vj?Ww&M3Qba!<LerY7sk`AIeHyh|l{xFX!$|^r3K{>gTvjYY^XTXkdpW;d2Mph<;do2>tQnZY=v9%RNg;*<*^EU5`=2|{)dmi5OVZg_s6wk4p!>Q~8|JiECg|3E<s3|t-aTXZ8kVz<>cacv2&PQ0~7G_RlJ{=axdkXoYoz1OotLY<h6R<}seIa=yX|4t28bi+V1%hZi%l)Bqiqr5+A&w6rV#3W;GV~iYOT^~a?>0Y;>AYt42cVv@emmHR0mDW;yHOAR!m>alWHh+S@=rDT@((AJnmo&{eWvfVfvzqlBO5>n7>`a|=Ngh0MW<&D7&@U^l_O<zzTJyID{jVgVkr(vRMb>FOX7Mq;_{l@x#JazfA48UYTTn`{A3zLfNvZqm8G#LHhdH3Scuh}p)Crev%scr)uRVgZLX??5B##x)S9y&C*ZH>*OGf3F}do_xC{1CZ5*eb^LZU6GUy2@x5;(}Q8Qt?{iEzZx!>bvYWzqAR5v(paLmeTb?~F(<7HcjogY9;Y;;a7ApNK{I2?~bg!n?y*}+AnctT}3d5Y-`6KW&aLM;GV6TtBj6lgGWc7wg)LrMM6xylC4Lb80>i(?)ABGmnj4u4F})H&tTcwmBE-l0GlOx}rPqnzMmT0{vR4n=q~<PpsTjL3uoTHOEQ3b5(35k!Niv}<rN8iq0ieogg`6|_QjJMu4AsfB5@opzz90bpTk2>2Ooy2TQ@100K(*UL1ZhCx*$M4t^#z}hRG<`+{DKUx@Gyn=Af1J@S!kJH&~GH|*qQVatxD$z2SMYlX>HEh#bDtAJ3Rd8unZ4Y{{z_s3Ns_Hif9PRh`rZQ{P2e3p8YI4@ZVgi$YbL-t~lXOv7F~~Ih;ZU1T1{V=WkX}bmOPN`#cD019PMKmY;anHFmF&<2h~wTm8vQ>BaK3NpoOW1j74r<UbG;AkIx46e=A}5DCy`Y!6<y%-5$pIN6dSZ%nxQ~mKf^8`BeWjSB}~56wL-U|aROLEVh2JaFBSItbASjG^mWG0uMsA&<N!SXhycCO+6!3@4(d=PBS4vxls_v=&bkQLeIZqaLNuR>0Fnqo#(}r{m9t~B-Ej=It%FHPZHy1SHZa-<JABXktznL&=};uwknKut2AZN^4#lm0p>++HsTEhz=4ScC`?eS)!%5yG(<09+_D@MBVCn}BK2yuv1_vu=ad^-W*bih#i^$HHzt)HWzK^^Rze=J)?5`6-94R#13kZj6S}1FXK_(%3Ty{b5)OuSY&T1TErSf#a>MPotd%HBjVc*HXcw)1*T9ZAAB*D`xY=0+s{qurEA<Y|uda`mT8dl*50e}R4{c1y{{o*#>fYUrD0}~Ps!4mK)SdQik$b@)nzXcQ9)DC8S2CHC?R=67e*#cJQ#bUZ~@ku9uOBPtXw91}F>rMUUT%4yu?NKAhsyX+M`bTIgupPWu!;hDL9;=b8kUTXL4@{FzXDuvnl%J(AC6DX({%UfUH~ty`KApqcy$S-_Z0f8Rka<!*b&JBm&pf%ujJTAtcskfdMK0=`(*ks`XV4kAgx+8GXmqs<O=<Y*9U!azD1MrLipnPYjJ)aX=+HiM*fhVc@q#hdt%=bC1Vrjt^F;*_8Zp>R0M?K_XvnChCHD7eIpVTh&Zs|*ye$etBynwl7~**qhCTQvBMY&HJ2Ty;IMcOW_97{+bW&TlAq=<?@}g?lHE#o9`=P3;O5%0ETfa^QG2y6jxZ*LBg_nk*4Ud$QdK$l<t;Bs$cMIgk&<U{pq#ekz(7Y7NYwkllC)JL4?lYdsz*6d;;lPotj1kO$Cp!<MUgBR))XS*`(MEz{JBIWoT*)NqtaaoMr%INOYX+`zhR`eXacBywe2g3J0}V$lO-78+sQ9s~M8K{5bs;Q<#y}@_r4rygWz8Q4X`75GoppmY9cwwT4YquD$#y<`2DC}Bhk+}T8?1=OVAh=_14K=c2V~0!zk4tgt&*pjcgAabPli0bvB=rf<TjRiDU?hTwBcCu;C#vBk>a%2C8-RxA@plzO?KNs^$-9gyb_$IrU8~40bFAQ%3y&#Hy}$yZ2$}q5DY+o?F*;|=og7@z-vMM)-Z1Z<CS=xXNqSidQSG$?(XiLk>8s()t}V>fD3`b%mb$b=>xZNJK?WJBW)O@g_`G~^5v7*g|}ee&T1pHWZZk*8hm64)&tCPy7p#cn@yZNsr9%}5p&dynlkiX@o=q7>#LPI_k#;RA&ZZZYer|6vRw2?yZPInAr>HxbFp<4@++T)6{8_$@o{Xy=FrNB39%QkEEwjMcag>;#z2(81-ZMED|B0tl}aT+^BSs|{WHRjny#+VP<#;a_|`_~D>!{%SMv4!%cqcsUKvh_<P)lN-sDW^+y@%ck_Z+UgTbum+rz`<Vo>h8w{+(zzbEBQ?axGl;#J<)6HEl`Z=XbYI}(P}GroNPD47R$$!tdOQGL4n<~;Danbsh*N16a8z@LEDtRoN9z)e68mxbd>1a#y|*QLAZy+=qN^hugbh6SOd3!WCU+Pav9SAXwP5W$hPZI55g-$zB=cC3|2JFTQogpmKFbvdS6;Ui2)#41#YLyy3pc=yBiQE~vGaBy+x=XrQd6a0tL(6Lmw(}2;pp>KW8nM}h#5sOg~M?hNSM)VV5klT@lRN7kVQULdIn}*+)$prr9c_i+863wY5(G(}N)EJF<V0S{9Fl~CQ2k!GAH0T3IL%bIO9`4*bz>09fF)~OHgac#VY&O%xG_g7&q8*~G3o$JRSIgn2NjspQAPS0x%QB)N<;D^XiMIX{%auMMEoj^{nOuIcC(A<f=EKtbp2ZhqeV-?Kq6hqYAJOFUm|kg<{3#`U`XDeo?Jm#&;#d7~Z*(PIjk5tOZ$(Uye>H8fwF)045%}^xK)gR3TlU%c9^DAxsib?qd77FV+<c#PFMCvvn1W&m>_C9N+!plHJarm@;c`zm;_1eaT`rGGk}4^Kv1&2%l3Yv^Lj!>Uijbm5<<X<zufdC;Iqg+DXHAz=H9M+)E)i43GUeZlo8dGN(`tZn-~a|R9IgEK^5MTfn7X=sH4^#x{xjhxln<i>)<~TnKHK-|Yaj_;<#hA8d}|*{NS#Uy<Y9btKArH%3Tb>7FVG#b0O6GV^F>R8#2zASG=YA7`<yLZsI~DzBvQRvNas^nXXQvS%0*|L$vyz${7*aGYyEOYchujX=on)9CGbrcY3*rbPR0)4DVwA1+PG`O_f|ucKnNBj=K+5}-wFhMBa2xfRZ`=GKqMsLJw^yb)+i%9-Hf%pHCbWAu!>=_;*e1|A#^G&3sgE^WkNn;Il2Y-=$-!4e*8J5bzM1D_pk0f5}^{e61sQr@{4~|X{EDOn#1F9h#YEk?YXdvbup0@LVZH(R6=2e(r0c>l2P~4t$N-oC3TO6z|au@z)8i1fr5ixmmwlTGr*NpIs&4xbkhK8jS><RB~cXp&TVIXF~V;cCv{HyyRAD%)_|YjF;@5Ykc8+E|Eis{hfzL60ltJXQs`EihP*$-x>HGg;UC)fw&Oqb^|6f6K}-FSfS|j^*6iA1>z7W>38$^@-P-sl_X*uwV*-Ej80^qB31i){8RK;GJ^Xjux?ym12tUdiW0Vzq<*xWC9i`9J&BUx+?t35c0wOqY0HOfh-VR(d-iT%E&A4}fHRFLK0m#C1AE)yH5>TLGTuI~iN7&R>2`Kg7RyyrOI>QrXo#0z&+!+oI?&L8jD8z^_z=gLG3V}0H7^5UXCMZDOOK4+t3SX4<&F7C-mRyr0(Ojl?A7k}tpMw@Y`L#Nql0N5fsc`^5NI3ZEZY!N{;jGUOE&&j3a*2^W|2^zkzeWhXKQ@HZ_H0x*pOoG};5DC7{u`hGg@ncd3P>)n4(W8K_Gy(3SS$SMv&kqemC>a{A@U@A=hJnhFBjxr>!gldy803pV)fWsMkyzBi&<$YGuwye4xMmLD<LF8B#czn=7*0^KIq;2s+931rFCm;V&YlbbAlg??$F%J4oE25{$wlLcC7tSF2qM=o%0{QjL*8t=$w?(N(Db?WYFl?wIvo~X`hScizM3qq)Q^vRyrt66Shwit)RdZRxD^f2aFDA>4MMqHbFuqQ2u?G(<LNQJ5I)a@`KRta;iPGAPZLC-RGy6Q<HR`YNww2KVob!_0!a}&iNKLM{iVC*3lW&8ZCs)(%Bd?wf0Sy(zI<#2?^*UtMR!~Z|NQt7OaI)K70i@pOjz;ZCB941B<Xm?81V#eJk5m*rIh<A<TjgduEy>s6J=*xqUD)j{glOdpF~h=VU7*)I#XsL-a>|+J#yl=f!6auSV$d&)vE8j_wW*9UKo43UOHdrE>@J)=FpuMjXQRF^DyXNGps|evD5mY)IcjkB(Z$W`r&g18@evQzMhg7!_=^v33#?d_lrlBao*6ktkFu?UWvW+6f_%cC3%m&cV9_2MR>wYq+d$+UQXBTS>cG>K@^Hr2P}Z3R{J;)+r&&N?TGW`9%*_^7A((^Z*_B38oV$oYLux)5__L`lKFh50xG!`k!;j@Owwt9y)&O3p8N_0>Z*~k+P&#LOH+rp*gJ1|NnbJ63s$y4dk#jT@fe5ZFG}GhQ_FMIvz>uW!R&l3`?T|MpW&Oh$VrTemZO(i6a$2&(d3^q5`_#HR9+=XU>=<B=KJLhlZnzxMvjI<anCcf><@x)@`aNlV)OOi%rNh4N)kqHTPvxqSvW#6iVu*s7rY$ilSOq6;5S3h&vOfs$kdyyOvGS!Hd8U-Al>uDB7zYhwo~faragetij^pW^QPg1x*JB=-o@Pnkky!hoUIzvFLt(Ob)mQOgG&mqlV>Xe0*%8Pv8WpB0ZgYnTAz18|Yd_wyrfSCw){JN9UN%YIJmk-0mB)5jkn%RX=ddH9`-vUX+XvUQveYslg(g6MCyIa;R6FD#AxaLfoD@&iA9d_ny2J1;yq8W#V+*t;Si5y{8Sbpy&x~##75o)YNLDm@JNZ8t-;GyDoJRv-^%ds)wlJrj@Z^@<$$E@H83@8I1-*zxd*#C+v=~ea@u+x=%|70(fH)>VB-}d19o_F6Prw`EGWcFgy!9_qn%k25ks(DMVsqLabHr1+SI?C|t0%;kP-v4LSk{3H7cZqvc17ic{hIM)8@2Wi`MDPXl6enOKT+UgKl3zUGQ5EVlKd@7c#s7=hu&mH}LD=6-G~-Quk{U^vtpxw8s2`H>wF`~>kK5=WsrhZw{0RGs^%j;h^;hr_{W35Uhz(}8Km^aVPqe(z94IT2s!6%`F-tPX~S53U1GZ+g?3L9a#@d0k|reDEh`Z*H}@v}%s6;7;f<)`%m~68)+Q;w;8#2RA4l8b?8BI0Z#hF82mN5x@k2;leEJ3G1ehQis;>b15GX&xYlJLD|;lMdl*&_@4^|#bz~_{khd%<QnBRMrjMBZEi%tE8{GfAi%1ss)ig0PV70*Ps}-xPtcp5ui94?KV#>#e+HX^4FsD4PW@B!>JH4Mp!&OD5VFUq8ho4v;kpiRv)RClhE>DMUV9gh#kjd;92lsf?{qMTW)qCF0D(KVH5F^PY<ThvEr=mBEtF7%ay`_-_o29!>$goPED;f}BN`U80GLLzCf^wgHd0FxjRW!JSadA9Bcyfim@vF^cNseW)*jVG4d$@bt|p@0YeB^UlH0V#QpE{C(+y_&W+(nzG}gOP92PXESpZQQ6+_5Hur_u4H3GxElEsp7@80{??Pt2-)Aq(_*l@<tw&vho1cnPAP*fbzg=(rLjixTGnWc#*X|Z=UiQgQ~BWY!DcH%c)44wDGfN(P|%TP^qbx_psSXIT1x)bKIiuGJLPxt+*!M}6vy;W7UJD$_dx$yJoJ#I!-EgoH#H~97l-n}3|z?&}V1tJp(WZru$?plAifdus(ob#bmPl4uv`0h*!7U(?uSv^9B4odsgd3S2O4L8$(L@a#y7S{OCLffE|${8X22dmS|xk&f+Z5OK@*P^0WeZYOdec(21u__H06PKcZ9vzhibj<a5UPQs0UJMuB49GdY8H<YQg5gaXRp*rpMZc~ZTu1=DE4_JQf@0~S;i4gF=<dhD;^LyJ7&lG;6uTDG1+zP;tnv9;wdeQidozCB%maBb%SYt*c^*d3dao!}RTaf}eYGEb-A08M^5(4{i8{NS>LBSHithQpKGYm~v@y&39*}L#O?^7K9#8Z{>qf)({&gApS?ipw8)N7_oPlPee=|{ws))v^&)T=F_2Tr1YHCuH`@CDd1ttu)8yr3)>DEKJk%I8t#!G0ag3j|(LPA2S;E(;DJ{^oJ(bAQ8&prs-?Wbb8$9oh=(xY8Lp-6W~(H|8LyK|-yPZzD{c`6$g<8_;9yxmFct|h5Lsi&{e`4qiVb!<F!Lz?x5hDSc{XSF`)ju;;jTkH4Bdz4OmD59aE%B+a0;lMcU09}qSLhsq~2SsTp3^6F;RL745t)JGQ^}`3<Y2avo(lg<sZ%OGoV?c%*+y*z(?iEPu->u%|u*8fnyJ#14PE1TxXky|S1+_<^wl3?0hQ8dGsVB^xF1mwhsqtKUn}+V)`Q}D$L1b~T1s8|N0*FU!7E0n;yx;Xrzl~#UfzcfZi-s{x9ZHixlB(96HrKT7yE@H}xXl<f;H*hQF~tyz@jv+D0s@19xfz%arh&m=o?nm7bf|8=R20SBAQ<e=8%u8JO`#4~>Yzk}DTmIYfF*0%dOk|iG>UTG6I8`r?`aOkI~)s&v@v5xaf7yC=^AczAB(;g{cu$^tjozvG8Fy%^L%w`ytf~pxTdZ2=L`YU!C)HCiw6h2pmqHLoi~jobglV;r{DBTIXwK`V1^!_>hbyGqvzF!@_P;+cCLrJbB}hVXuW>)A6<){R^bz)qYwW19`CLDzq)76QbzMyKtPo=vW*A10mrq&IGulcG@i?kLj2%+K-?BYy-uGG%IM{E7d@pZ6_}>q7Bn53^&y=$W|sZjF<UKG2gI$b%1q#CO&QO_b~O~MKXeDP%+7~7IvHbR-&wbNJXI(<IBV>O^ue+|xYbBuTkKK6)VMn7&sVElhyu#bn;~UPh(fu~biUprhU?a~+?{NT&L(|8UlFoLhIvYsxeX2f!Huecd3ZT^O*G3x`4ypbCtbhMqlTqn@r8>_zjd#S6_Uh0vHqyUclkZr01W}7FaRJPl8MCOcsLx56FpLQq=AUj3XsLe;Zi&<g_8`+Sb~fK1p)&w0t5g7>FZ)7yFnDFd=^{mT>Mm;-TZxXgN#^{J~%B-<bD>gixn7gM=P=o*xbj!JO)DT8N6MC{roI?Z(q9|{g;J!TZ8}b=~Z0~)5OK+D(6B4Hy`9s3P?+vWDoFA%OM7f{S1c#`eq?3XUaAH>GxI%T;~i(5HBL@N{8*kOI!mesB|HB1^&7*lW{cL44-!0&BMb#p*xF)3d{>mE(W9zIJetEZF3_-?V?8?p-6iRqf3;{+Q=9qE!0|)7P5?0&1v;uqr6LDc-MPrv<>u%Bvm-dq*9va%44-Mgol=1KIL}#Lhg_g@t+Q@m<ptD%fL`5218x6^&Tr`f45aNB2xkge%9RMve5*2fEgn%O}Yf>BSFQ6q1yJu+IxW|t6Vg6Yc&+GcdAGrC1lseNyzr5;izts?GT<t6=(rTguV0FMix86lGG$+FcTj%%3045%m>iS%meGNkjG9f+&_)`*9w&f*y<Uew1NcR@`kvIa00j^^qb`4RYN$Ny|hQ?t2V{jVQ(}#%R+h~DgsrLhUQVE&cHRvyfoeoAI2hoc&-rSxW}wAH0(JYdZv=Md10I3B?ANnX+m^RQ+${*kx-Q{1l>UoS+;>Uah$;%X~5>h_cVL@+~R%vXxHc0aSV&}0_-S87lx>Y7X?vyhZaGb2<M1U|6B`LDQ^F7yK+R(8<G`UCpeOK8i4l8cS9qH>9pzqFdeLV?33eRM<Hez=ZMj)fJl;TEYz|Ui(JiON|KampmyW-YgTd>3L>$t$<y7*&Mi9tC~hE;Uuh$1QWY0>C9<F}vAGYSRu*`N1Zr1O$V?0Gw|vqV*N4gX;Ek^iAh~DoX7;S2B8AeLN84CFH2ZnpQ@H2Xq59$6)>?G$H2HDUAc*7D@(F$r!|@#OeFZo<XaEoklg^bIY5o2@EPOg5fSDdH@G(~uZpCO$5wjPFe9d#YiUfm%3C?Gsl;^55#19aoN%*Mi39H~~!|-$fGmY&g^Rqc;2AYORWknFhWE=guz|Z15a|2cxZw<C^Kk=Pk_=_+VN2`2W9$v_jceIXo$5GNKPfJ?xB5=6+=uzpEK}V8QkN&_br!^vQ8CNi-B2%9(+&$NpE+j#{=M4>j?-&Tf+#EbTZ0EZU#z!`2JL15Oz4g`3Z5+QZ^hIk6r&H?OFs4^@9sswdxUUHZ5B7!MnHM%flfs01<ifYRlVF?>taZ*IjXgPkobJ${DJ!kXFvv(7lLZ~gsQ@kb(wJ63A-)cTq>3~wl9jO3n16}I9qB`I;~~~Mb0UaemGpB$p;9V=qNoC))|N0>;LKg>SYLyrXAOq>=F<T=w9n=TtJ7-eXeR#+U8(*eJx^}scKiwp&)HH|byBh{&_J~*_kH*oI9m9kAQ)QqA>$Ejam4Hc(6;I^O-wt_DO2ap5?4b-xD)AoxzzQ-He+f4e<MXL%?>FxQk}<RPHH{1w7L>2F{i`6+7$jPf@x@KeKL-#>HQYxY%O~HUgDcEc@XJ?Z&{;yi)@D@QwGVJnomU+S2YxsHuGU3W?xaqW4ZHu&0R*^{7{++8IY5wVvf*Wrb~(+Mb(Yij83D6=?NcD`-nAC)!yA#Npe}~P%-Mz)HWoVCqlPW>UtRx&0<yGIt==ZpnQcb2CWb%a8|I87&U+I+!Zrge6zMGPEqFAoLn$(<fl>uXuM+`y~srNd-G1u`s|lN{dKMfd>+MMAXQxniPRQPxESVUWXD!<SbPjp+pSGUrfz4;Gi}#J!-^44ot0SZN?2h*(kklV&YP36Tc+$in1)8-K7wmKE-70e2~h%XDR0ad5rssxi(T<{TgVe^r$e9CBoR3uue=?b2<tfZti_lfx2FV(xH}ueU^zHHZc$H#Nl*&SZ7D)MIeILSW6!4oFNji(Vf2S8z7hB#1;zrE7?L9m<x45hOY1a=Sjcb}$y+}5hw5V<e4*gJyJ0DIi4jpP)jlp)EK0HTI``=?<iqiyNLUidd6mU2<i9_72r+nX0Aa{RjCwJ!D5{T-@Zn{z-Xb8eFa`Od8FHapPBonRGJC|zYs{`n{NF+3v=X#V?}^y6Qc1Ff4@WJ^Z{ob43^4V1x43bwZw9ow-DmVQ(}wEu0J90Z4KQia&RN%{@>vyX9B<QuJso2%KsIk21?U&2_4durHCXHI-u2SD(17s&hbsf-ss5_=EJ%Z>>`_g=FVmY6KO#b?OfTWvQV<Nlv;jRTILn>}Jun{aG<LkZWn`VZ>1yd;k@^*>>|TIlsM8DgI!aHNCZjy(#UX1V{14YrUjF_gkOSi-2&}1e-uo|KK~iismpcIXr&N{^m3_s(#&0B7q5&>`Sa^Q2ZM%|1_@8(Mq=FdyKpf?d+A)u4@~9x6e3YueYbS1l`cV}3YcA$2HyS>^5FynhM8vGi(>yv2VSRw)O#!(0#=P{Ju7kAa*nt}b(TO)Ymx2XkKBu+_0ShTz>U0NhS31;>Nwj9c2B6JlI2!@6JF-(xsxJ>EvQstoaIR3mvW2@+<a3AELqBsn%mG=7Tf9(Q1B*Mwn&kqe6x)K&q5(6-9AN`hQf+pl5&Y*wAu=|3y|s*=D_CD&jTVlI+Kp{p1hl?m3#r-x>!F|rjdn8D0<P&&{^MIx*p_)}f6UcuhC9OWcR1;ydIM?o^JEbAMURQfNDF5md7VW*Rzu3<P8xva(X7FDr2?mqCFD+@0S3`CAPd|#YJhB@V_BWQqZlTU%PUG&<v_JKhkSLg;OgG%`>VmI>1v%0i@y#WOQvNVE*3w@l^sF`s>+n{6|){83LMtP{=;tyB50B8O_n(L5N2z-Z5--!zlXS+AXSMKSD3`B#HEUeJSFjuC!m0N%_QV*<4n43<?`dy2v#(<hFfj%G(0>wdnW-m2u{|Ya!e89NC*#64&fbhHVJ_PM|oOFqKmE*QOp>TTAp_t0r4$3%vq!u5X^r>o7#jnUGMF=4;n+QD~8tN#}2~OH9~5dUDaO7Nfm>e5^Fj4-(k4%`~Rlir$<iUKixYP+AuysT!ed4&K7QL#UGGciT*}YfbUB}K<Ln!`}VFG^fVdgN1#FYI7rl{s0hte8^E`o=H;q*5Cdb-WKM|^9{nKHDq6aC;lA@Uip>k?Y2yYWHUR}`j->@K{A<*IS13)2&!rJ`V5Rwb{OTQP5bpWa0#-9uvB)NRJ;N~|jRvHkOl|_xv@ebnKQmN-wfg;%i>#R*NS$@##4PH>ByDfvp6RJHQsTS;uN&~|TT;H7MGqqP*j|aa6X=wGV7O@oLU$O)*H`v*!^ngw1un9kMP1I$AFfaQ(sG`&qc21ps*T>&@?b^FJIIFnQhG$v8MLsPYRZAfL6l@&lNHcE0@#cdbr_I`9E9F(GVRb##Mqeoeg`W;+0{4Oe4m4GA^d<_nWz|T`0${0Q%-^twhGbp?jwF?;gsEjeuDkG$GPO)p1EJb`%v(mE)B?eD_KR3^B{WZ-U*ysO<jKb35dw7)~xb@eYlJ6U0^wS9SHrz1O$CikBx#YUyaes(6b>}n~t(1pw{P6<w5a)B)o#~qGCjJ&=~4eS`1Kqo0b3!1dq=(No6>_?12uoqdf2Q+e8T|{zC#XO1+_$4h{D}R02M$-_vbKwDnpU9XeQwf{acBlyr?@yaVh!G9-Sz6#T9ns@h>p76A_|ezAk~4fr+6^MJqgV%~jYBRvw~#R7GJr4URkT{UtyY~u1M5E65kKxwse&5uQ$Zp5<|3tebgg;Yl1t{)u%{j_I{lXQ6!IM+c@@yD;$BFU~z;;%eN<~bCJC2%WJ9mDT@aFpX^v=7nFUvYzFhiEW8O^c1X?XA`q72kS%y-V)#Dg`)!#Bmjt;#(W5kSL9F%b>2;J9tVqR4uEt_!T%m2Zs2T>taFwYw0$13Z#Q{VtX`z0r|5XYfguBQ4DgA_*Uy*hVGp~{&Riw1^M%E{e92wjQ;)Jtfe;-LAru0bg6$g4^h!i$!v_vfhPB~%YdAt3yfH`OG5|xEbNaWgB8JGXYXa=`T6PtCex|yv2&>VQKn}KpAimvso)+!Y?W0%OXBl7DC#7U6L%8c*V>0fwIf4>a->5;7SuDlsyB%Tb4%+{<&(g40@1~}7z9~zm(M`}$Fdg48enA&!fd$H)?d?wwe{|3iccQL5xbbV48c^q@gy{9$u+D?Yk9#wk>(IEXWVT1O~O#MumAF%$#tZuahY^;)sK|MDy7Pk?(|bj)S5U_eaG=&vtSit%nh~qrG?8TGSL6b_H1(zPydf&n$R@^2miAIgeb!n>tNCZ#VEWSi(;iPu2kKlhk?bdUxu};iNwNzS{*#(IE)i9x^6hYDc+hPEiEG4=o}*C8VUSKG99Y|W>Wp@%t22Oc2c6HqaAuN);_tP9qrnlRVeY7s2sTEQi1FQ`lmde!X!M(YZQ+u@8_J1ec3p~gn>ecCPlf%guBL_+Vfr1e4$*hp`uMM4fA&nyyyt_n>Y~>OJepj$-6Q`V$f6NZ8)a0EIs8!PDxl)PPfYx!B-=Y6MX?y&h80|DopqZph%q=|MCyNTa7d$XQNGwM7XSf5q4{&kCdDX^F9Er3oe-cA-%`1!meK&&c0v;ap_o4F#!XMuSykrjQykGUbq2grl_2zK$>dTJM5dLZ#lA(RS8Zza88_o*#DJuSXaF<otypK*Fk%L_9&E1SJJDh4|f|&>seDTbD}$Yp$j;sAiQCMXKFPvm}AxSt5;D+f7#^pbzj>4)g)3EG5fW|=KFdzGm0IH>}Q1rv1RO0@>8P<6L)@Z?=xa)MWMj>Vo$-C2OLKj_nF{{@!k%(T6+Piz8aCN<l>oBNvpr`EfJLq3M~2ggFey?ekqt0{Bn^T(Su90W9J488?qLq0HZ@@M2Kaq17TA}0XT}vy%LneP}o^(A9V#^x1;mJXDs%or~n`?Nv$Co@(}C)X|T-ApYSr0rc=$VP_X0F=?S4?)$d*v2E&a*9$o5^ZTajZWG}9xIHroLPU5ss#ciO~s6yR9BLqoAMmQME$o)URL!%cyt3<J{Tf!6J2?pK>1V~ZpyS!TMeQDR!Rn*y#C{8Ie(%O{mxR7&^wO$;Du3j1b$tHXB@s>e`J5d>m6wR{W5?GhuSf-)%BS3mrneJ`L`o%%jP)5fCs9BPs)mAYKhAZRHGJ7;{Xj4)*#obLEUi`a+t^Q*5Tji@Ru{U|t|G^#8mgTf+bk4D+H4OZ--Lm@BO*OlOh7$`1XGE=T*TJmce*PpOb+IMr;&sFT`5Cz~&A+9I<@D+F@E21=C-DEBn{!wgQj1}!ez)ZA3T-ZLGz1C3WRD7tY;y*C(%xI=Hw+AY`=AL-y)H0rfBg4Qe&=o0BH8qW+7!J7M}?d>GH?X}!@A%<5;zPNP0*G>rMy*47;=-+s6blPaJD5L_o|K#8jWf?m89*_q(o@1hDpl?Kowf<7x;pMd2<4c9mmF<NPs+~QkPxCKxIF>PQxNA^f;_gFq1a5O|~#(NHMMj?l3CRxe!8QY=N(NsXVB-7MlS>=)4Z0`te`}45HLd`9TwnQ7j!l-?LYS-^?p?6{(3*2%=Et+|d51rayAPTZQYgur9hrO~RLv<r56v%C<F=6Wc!*TRLrj!@{JYQh*msw}3nB3(w+1O(>|4!g5cOQlXidwKUAUCv0lZ0n;ZM>`wjn^mc@m;O(+&6LRkzaYkRaF^m95ezaxUh%AfwIt&9b-(--fFke4jB)zqtz>q(RGh?I~{Qq+T9s$ZV%)FCLx8_d)v|P4NyzJ6OFTCs?z51%7A$<wZD#F@l9-J0N5GWFUmMU$k-F>_oJX`O0>t2CY(1uVd{n9M=lG~1g468F?vNq<|QV=e%jFTl%bH^fDdYc3|kS||36ai(>vBp)N*NlVVimwHQLys@2oP2qQ%sKr7dSq&S2#be}N=+5((Is`T|IuH4YljWX`tq}}!{B)e2DSV~g{)nzzRBcmtI`ZBS;89+1}N0`q1cVNUZBV6tOoRcLW7=Ok9O)b+7}eq0zqp)`<jIGM)nq@Xk3K?*CLXm9#F2-8}ys3Co~T9o6w-SYI}^ZNdu;Dp1aZUxZi()kJ;cNI;o^Ire$DdtF|*IfLKIo5zr6(Ay^?Z6NwVN1#bkd;k41~@i8zbnzW9l<3OHa-N5twLd;-YLJ36FN*P6i4M9q(()~QXaEK4PthSX|fS|rNZUi(zJKwwhR=3QPT)G5xsGxNr{5lodk}>wGd#-Th3*mf;DSouKxxNG3e;g<gAWDhWEGtWE?#zRwQu6fNBE>osvYr8jW-&etlGE(-Jeo7=c4$Nja0T_)=go;#p`kSd{s|I))X=W2zmG<2z<EGfZou6!T3hfCe}|VpvAh?1?`z_gA?rz#j}UQX`pV1P_I!{iSrZ3zNz8Ae*<X%M8uR3}*PsS%0wdW-lip?N=&wuO-mIKt7hm*&!j}_?3Tly}e`~HW<g-v;b-8o(Q`!WA#*7*q3o-g7f>cH8$`=VMOWf(qcmT-AFNzG?S=#Y`)$HKW)*026hzvP-Cl_iNRXL4=aEu2OF)=331XPymjISv)Ouo<bEH+2b^r%}di1-Z|m`Jz|M1A_%2qw%OBGzs3eK-(pD?ya{i$#r##rNR&+)9#(uSXz0fnuI|T$aV7vn|f51=zlR!)?WO?AS>HOm4WO$q}^8%M`?|NMN9`6%k#rw=>38-&*ijHiVB?iVP=3hMu@eFwMRnX)7A}q0)k$p-EA15|2aPrvLXoa}!Yp(5luX*MIir-@Dn$A38;orHbo@Wi$w55@bc9+Kw#GZXH&~5lG^l0cl0kJBurV%50BS?tYxl*m+Ar7DC-YD-lB3SgL71>%&nE>$^$LU%M11Wqa=Wf@0TMr{^PR{-<?wO%s*f#5ZmUT%{8ym*dHQ3%kH>rB_Dsp$m+DOP-H|96hD-tOy{hD8IWQhx`x&8G<jKk025H3S_ZiIf0}*I*3btTp@xekRLWS1uQD#5Pni}o+v88r&RJgz5CCVqhRUN4L2l6EQG-9HB$HAxy4-lO0_g2=ty%)3{O7?4AJ-S8w6Dw9b`2Dte!mDVUgy6H;}&FTlB=&XK=GFqeET#1>y6u)T~6+W#B8hAv;{gPD%urF3y6dW?9}nf|W<-J|J1%@^tkAqHtG@!l|a$M)R$E_EO}$xZp}vg*Zi_Ke9q=V>iG=8|!#3U-=dASY<6JWHgZ`gpsCqZ)81U|1b}vcc;Vztc|kN1K^d3j1R-0%24xE%^4Ai3MNSV3iGk;^+2C*D<pTV1p%mNWAs&7qP3@04fpVj$9xdrPoRCJ6hi=N{A8-&2guns`~xR=)EoFG^XH*3bzi2W#3Q<Zv=detqRosL46BXrbKs~Xc5QJuh=mp~vk-01t6ipXhz~)7JH6umn^lv^##7E@1gzxOeMM?P91fo2*Wi?jbm@_E(JmWo&?+CrfY569KvQ1BftQ0K9&Y&Cc?XbjV>hLaD|%UD)j&z>*ghOy?KDRqP3MiQS`$4TiiZq&I<@^6M&4n8lq7<qWmD{8NA8LG)qQS<C30c$fiUQj#07kxs*&cEb-xgk#>Roi_+%6o^BMYcfOevzHLOBVGZS+?6bM7@$mAggO~zB(!{e04!*}r#q$6b2tJ#}HJrv$)=&lLu!bQ3s))z?UrGU>fo~a4hh<mkDO>G8ocs}q%LT5{9q7nSFM~8;bZeOAzzZEXs==l@z&q$1%T=o<vqW{y`QFh=N0K?zCcllbVfllHy<s@<y*^aceEan<jsnpQ6(t-Q{vo!}uZ`Tza_{{Ih>SzRDPCA5)RW{h?$z4XQsL%O3aXDxe=@8Nz7jcC}72+Xa5mYM}Xt1pxiDW03(fYmTzzpfR5XvcT7P_L@L}MFNE)6^gE)SxeIV7(++^g!Ek_k=K^=fv3U=k~P$wzfL(0S00|GH;#Zp^%;ZJby%){JkXF=NGg$MyIO<w>`s2%lGsK}E?fy#Nx+Cb9JRL?D~O$W+~{R+-?u`E-AGbvumXQz=*&vR9swaOW1R)2?AuuPDgLR$~C=l-38w4oGJXTh10N7N2U98EYf=>gD4u{b2P*(#n0K-bxcIMi>{1!s28bw(`H}q5xt7=1u3Xaa=b<Bp6ro^}|_Qc3@^%+>%|Lw;Fe|TPsEmWuucWWdRY|?@2281nMKR3oMcV;^19PDV(Nnps4-&mMqL53JTi?AET)bG`vdPIw4ec2?9mtIb6}->H7m#S*A2{1q%hY@;Qf)4J?qXdE|s@Nm*l(VyZIh@X;o$GFjJU-#VMID8Z7!9`-$MW3kMzZvCU$NDOCoMu%RyXfT>hi6i}2mXVHx^G^(+Hy@0r6u52r%f;irpfHF7U2wdt1mvU@hiJ&JfR9juOqo0Y-Hy}wL`zqp6jdu~MOF22ZBloW_x#T0bcako`Dk;?tPb%`Gb*|?x8koW+vc!><sJ0H`Eey*e=Yb>_!T8Zy`qokO#nEpC+^9UHohKmLqGXlxfTZeh#B|=8cf1+)aU~CU!Zwq!C@i1jsE~g@i!pjA)fQn$>K|E!;K4Qnnw|C!g&R`ZRB3oiQTo%lPLPvH-+vQWw~um?9Iyrpxp2X<OA$Gp<Y=`M3pRIjs>HlEhAUZ9;ES+ux`Qb!`}5S2iUNA2HI(msgv%lOo__3Wr&Vw&k~w3KN~kieqlt)=o!_%z*WaJ6eEf`*N>GSAk%E|JD^rCBvyEe_7e$o%QHFyJrEL#Z_r&)StP3+_I0uPKm9`;DHCawa~L;9lJe1djS^f=C!BxrmGgNReEcR>Z3IkUYQn&N50f*7SzZ6z9$4d?gdiQYn+y}w2;E;6Q@mI$yeyEp<Q>S#u>u)S_sxr<q_Xf3heptG{^j+Ei~GyN_lTn6&a;1GBCpBLTk2O{cxL?PfBymi76i!RzwYW7E+dX!>AQT2f<EfEQK#>bxs8NFDdMN1Id!x|?fn+PF__F~=i*VVoXi9tg`;$~-Hpfui7V&>tEli#Gv}Y!6`RXd`OAT&dW7a5*{4^?IQoDKv2r@4xkS??q(CNf(~vrJ@4bK3kr-f$3omq{ujsuGCaI)bQpTA9xz*Aash4q==20}gxb(&wBTg-9opJA%@s5~e!ld{yJpMzaaw~RC=2Ew@X52ELRACySy}K>(Gx{pzD1`#ngq;bB;5Mb`e({M+uYzWGu~2VvMd$=io}P53O25Y($s(+^pPplT(%kud#*jia-5+RBWdi9;#5Tqcq)7KfX{R$Z_1e{Q?6425CQ|?-3Cl0mrL^+n@OA<-mlfxixs(W;b7`mlsffnOKag^4{vP>D0`Cn)*Xjsq?v9bG$O#Nv4OwNf)-rncGJQcXE?iT=@u$v|gzt&hG2#0TBLbEKUan0$Ruy7(0d7&ftVAu4Y)@uJJQ|ZxGhOk~j1IeXKJ%p^h0ujswZHbG<hd}2kM$Aq>Uq`43_iNZO@`>Jt_M4|okd*|CcL%7{vawKnwq+tr*6VHl0%ZD>2z0j3FP$%E{okOJy^F-5SVkfM?~0h9m?hcdo49qf#`gF4=0u@D+ohxTdkQW=T3nq_(v<d%?;IyBHhwo4ra!nDFvOVt4l4nR3i3?@p?#++@@UynxOiQ1@~$(kuF$6aDu^LP<}YohC^~>FO1SZr04SzA=-3HOO+W}+jc_~`i$9U0z$m6kBcq)AIM7i;lKy59S`1+d^~~nV>(PF5Wy&+TI$jnDIk*Pb*gGDn7S=O1^SDB(B32*@B@RA6E0+aD?7q%vvE&KyKNf{7WoVLMBG`RX7gaB=&p?0+gwLMjGPlYb1zb~_>AlZsDJUvfo3F=xv+;Gpc5Jj2>fcIBz+h$KP(`Y7Y1tff1v(B{6|C`)xqGAk$chejW9M<-1GK6j?N2Rg_HCkPVAVwP{f)zi}gy~XR>w$XVIO-5F=9Rs?vgZarE#Z4;x`&yCIH{)f-qc1Be_h?S&!S(1nGH`7Dd$h?XHqjU;gHn(7l!97sn&@ljuZGp4;@9~C}r{$@;bgbV_$J46f60eZKe&qNZOiB`{FW*xE_t}k`FQzttAG}kS@Te@OwjW1q02iD3TszeZtLt5i4^^Ons3UCcC3=fjmC*I+9Y~8VhJdK!6-Cm+mf9p|4O^}_E>6NKC`wj{1n7E}AtZD()1ggkJ{ba#)R$<G6*bBJW>SF#4$$U^XnMxod<3u`K=HBxE^6eD(!>md@F-Fcoi3)QNvd2kZ)<~~D?0^1Shggar$2}1)`)tMRkx*#=bTF?sL8uI{n`}+>g-Sg{DZu2P$xzUX*01<}g0Dxn(kr&N7b6kp<5ST~opdByH)RUnC*t*ZWY5U-1KDzqa0rYcr!PB#Fco^TKxPNp-N7_Nl)lXf&LL^?G8{J(96^|yP<^emysp?TvdJ3tzZyS9J`STW2HE4hM)uMJY<ZA9w%mxB&y;UHh`^Zk)|fC6r5fY0w+xXXJU7dvENR>RfExvsHs7-d%HS@j@80w^QVnxTK}S8?B#KPG3GpASlvZX0lZfU3`#yTqD87RaDnh5*y@A}WT-7uOGO}4Qd}+5AF+Gl=7@_SE6;JXQ5oN*0PUBLDoaLA)7NEUw=wViR*Z5p2KaQP@A^y;B*(r#BmIchZDhc<MJ~D}U;vkf1fcH88Y%}83^9DcG3t6MU=Kt9Vrd@DwL@gL<%@T_h6?1R1j(I9=#y>aZ3mkaMk%ebx3DhNAZXPNCl^Xgq_pdvQYg5NBhQH}S^V^yOp(;8#(V1Xjei~xB)33Gb68GP(3nlKh7h}YXdpWCVCwLJ1wZ%mTK*QVBwvSj2iL`EYotukq(uLn(oczf2D1fsu<peG1Yr&SR6hH;()$F7Q%sc`1uScpE{k-=pZBUozdzM3F@XDN)VokSychN4!a!Zndj>rU)V3#Rw1R)#)G6blPluYX&Z=2Gvz+)Fq=MG9dWh?dA%8D9>b3AI4?)9uQJV#l3JP(I*#hrM+!0T_n;9c#YattHSik=i3pyvY>wW{vxYb&w-3t=UNl|va?_?E6C_xHsXN$5frd@`&kMROhS!!3Vdi9~L;F625Sn+)cNS+;V$XzjZ7%(HGN@@@dTl7s4B6>BOYZTOFhtf~P~t=ZrzrGFBt%FsIdGS4d0%FBMve6$JDdqp1-lkq5uuMlY@n~rcbw8n;++UvAqHNiz-?6C_NRB%kB*8y3zwi$Npydg6+dPsT)f9CH+j5b=_V|_E%C?wrewlr#djl|16FbBL|wA}1{Usjn`b#~jE3$GiyGXV!Po}P_hw7;adjG0G2ocz18Zs5Idng8e4|JHtGaG52wgXy?4p4Vm-uQSYFK+-sp3YiDA^d$*#YY<5CwPwXrT3JW>c<V&|@mUu=LI}x|!<pl>C64>kO;ITICyWf38Lvz)P#JBnd+Eq{EZuL=x9zKf*>ffGON)qh?f1UZPe@2RK{acz$)sYM1j~R=;s!4s?ngv!mBpn_%R;5cmBFxJxjs^^%5rD*xBXkJhuyZ@P!_Bh=@URNMUhAH?gLn(gwkN{a@DtXXXcLQj0fSfavr7Z&WPUyTzsk^{~KVc@8K@ld@0_^DnnW_z;)$6g!Ahu6XF}qUuH}l`GbHHLV|F9<>&yp4H~thSM=MZ8D%M9sX)XVKrI&TNtsc&`sER{OIQSmI&4qvf7zh0m8KQef3WNot{^LBG6~d9AG+T0ekI}DnLo;8anx?qB6lTLpH<Yn5lj2$MDK5z78aO$K#7sY19vT*D29vGX=1g&aD}ou6_NQZB<4M>k$bYq*C9>dxuuSXB~d0p9le1NA2LxXHF!C$yL-H<Gk@Fu!x7cwj7YBh5>@5r4<ap}d_xwDWfwW|X8s<7(Myi&6HT3bur+5&ey<uKE9{yqT_8!rsH&yg(o23s;7d2`%@@#34onZedtwq-JWy$PE+7kobpy#9t*$s@jh5#rm+3#7mV_RBgf+SSU))EW)WS-2^cC$Nq9xs0bxi{6UrJb^JNgx!44Q5%d{V^ieFXvviuVp^^h+i)6M2U;+74x`ij~Af>+{Z`KUUloh4ua;h{OP3TmW;7vTZ5oCiW-<`Oy`FgXnOQbdIHj7X3g`xx^uQ;ZI#k=nu|WvVRuDPRR^VoW7>zAwbxHpP?|AzRj;LPR9diL}7^}6a#!v#MpH%(ZheXm7hq*hzF1nGSULqaUBL~Abb?WC+26xYJuS{Zg`}&q?;hlj`HIARe=|ZB^w0Kdpg~3<SV*+@AMiXm@@bDMH@*@FTdlH%c<UlE0=QEJ#px|_JWpw3a6eu`s#&xb#5yV1E~64MwADQjfo&$2hv>+1q&xjv8lxsQiBg_go#!3n+qlZo_0eM)DZ8ZdI06vK3b%VgzKC9%@PSBta5y*i>rL{<6KPwrg1@y(M73*#MP?A;&oairLR_dJXZqiD+0MITll?%4wMW_UQl9%qH4?GnqWFXKht>@9K@$ID28k?DGo9O_44%5QhY}!rWB-Uyp-?7dnNDiz2ze9NL*CGR)|Nya27xXa_j+TJ|l^j#4MmPq<iz#0(t2jW2|IgT||jx&<IN1WxXcGJ8{1~32cJ7vpJ(oSTo4;ou-`!xeNt`x@7}hTFnM7$o~S6^LcCm+zXWWHSP?!*vgA?gf?zy6ioYdr^ujx0u-340vb!Up$-D{<yqg8E)P)_kF9d~-0oTwz3I5S74C?AhXbCAYs5kBo$3<rL$UCUE7DrwwiOyv^ySGc;5tqCsHpPPn>e45(?pgefz1kfb#n#J>j8!7v;lnwF!2|)Yi;uRbP+c@SE;R`wKC}I_~{e7&YN0vS1>?sCIdESNF{Mw#>M5%X8B<5zb_pm)9hzjgMqeKzB3+mOPQ$iY2&`<u@C6m4}(#{+HJ1t6Id@B=$%R>pR4@ohBT__{jT2cP_Qq1iug6n$i{O6)0+EB{wTtUK{ovd>|1&3FF&YaU9_!)Y!2a29ob>3&O%aPtgG<1+TX-1`(?DL5qV258F^qvndLm2Ekl^sPA$%(bk(^dV-%8qa0DhEQ5^T?sSK{Vu@O8F-S-a6X+S$NeA+%2Uu}4gcn61-r7Ck>^M4w8iSe79FK%k$Ph3Y#IT^2A+hU>_F8?mC4=5Znq$13lMPnib-(J8^p$cZ4Jh-GeFK%u<T*j#;H!3onU<Qa+_W$j?Bij~ljkhHiPos4AtCGotOj9oH<r*ghd#A_bS#Zb(@T$8O8%%8Ll2XxI+y&B82xd9jF=>FR+tivsa}=&AuFN!lSNSnpO<1&KB9<nzVX($YXtaoXrU>H6rpcbHQGnXDBekCC%JG2`nk=P5=*LgRA?!|dCr!hEjb$LC^XNdw1IRVXE)MbjtQgK3M!oZE|6l&51vGk^_nXq95o3ctD<DP}vdJ^08*K;P>#BnQc_`pvt96pph8gqA8HOp6eb|Yhg~=ua8XNz4Z*rxv-c=u;f4LyMtuP*<YKms>_rR!!!d2DP0D(Vk$%{oSw6MJf?mdkRs*1}op%hd0$C$Ah$#eh^K(Lb#IY}o0f&0+|o@qG|t|!kOr)URw%WY21VJ^vbrG(u;nRvPcGSslQugNt;x1IBM=gq(t$nqAhWd^2`CN4FIm^4u&nNtN9CB+j>8V|KiO#)78ze4Qs5IMEHiMA%+#Nw6!PdE_`2c<mS9n107GLM>(a3fxUf*OyrN!IP(pY@J#_N6lBY&as!<w#=6H{cu2B8w|(<>odL&<@2)c$V#M-$U-0LI`o%yDFqIrTN}E9lQ9ij1wInTQ}%yMm43sj;OJUMg;^66BpfRZ+Lnp8x_q5o}xK#1x{_k6wPtP3R<aJ-oatfu%5=@G}H9Ei8%Pf)1)!)B56Ezq2gDHts#{ijmFo`h6H;iMGfNuW(orP=LL~k-^JjCcHuRLn3Y%*EqPt^^#ILb-d;*Fg?HR<H-uC%#dVrU8Dja^1zvy~!}}eMX~I)#d55a3P6QVYp6;sf#HO9|p92BC5G^g;`^i)TI}r}1$&K`L76!gr<vXcL=}y77uy;eh0s2_w-mVOeYH1a{D;pMd$OcE$HptCRv=!a-_{D5G7d>!EZ1HOp6r1*$ilr!nS9E%?#;fdWK9&T>w@(lIHBH1|MqgY@VQI8RNr2gBFW;4g*}?O>O^G8DGUk3mlx`N}V8{54_|DgGQG~~S3-u5=83mi0QCbLOl&68ovi{>A1u!LblvG9_8$>00Ga}!(lrrbU_~H_q67o1H3)3>1!DS*#4*CY8vE<5JB77FkO&>5ZaRTlHVm1|p!c|<1Q;`*q4kUp9SO7)OzY#qqKcIYY^qgxONuvP3hPjXArJL*doH>(BC5mm*iUbS7#YG!R$X$;J<%Sijc^+}~+vf8E<$dwZ>n!*jeBhk-=s7-3z6SadWNYC~s*J$KxR-Q(&UH|^(69XDVN>7!TQq5(aIxB}8uI4rQ&KFojk(#sR!Qw>^skx+p@u!+l*5EC5v?@&vK&Dv&HS0nq-dIy0&etF7^~rgI(V69wiSG@r<)1++2F=N4l)gn1EL|>6x3~XO<k)f6&O1Y4x2meTfP>j;N(D)J|w1b9h1{mca27!sWMm!N~-@W%>aV+K#xo}eDg!Jf2xfoE1MBkk>;++8WM#7T9S$J50!T#__@d6r3e!DM-a(IRg)`-pTG&nENRF72SrLGNb?FxtWv_9(V2;$!g|HshT*uH6>q3W63?3umNX|Zza>rHzPc)TWD|o*B+`VSQhd%09F0<Tt!!rxQd9rd);Y7(#;f3C3kzRHIO--K->8=@KpdW>4wVD#1GvIeBoA~Z#w8>5Tfq6KZF})k<=uj;<-j&&oeE3Fkb3VOfvUxU0II;4&xs1nbC)Btdx;b0I@}j{Sp$4@xszGL_8mV4Yi=HyUIQm>kv*<I3L8)snPlG|f7(0hgc{f(=DmyJn`Q%#RLDRmd*Qj1mMOOH4kVU|F9smpC!GI3P)0+^s&}M7a&^~M{8Q%nW%6lUgTI3%kb!64{Oi&fIfR(<gUI^F#9+!7Z9#E_j?x{P3c{ZOW_=8kU_(-H7hvbYVX&cn_@@KkyN36H;epk_YC(V$?>q=rxmXNf0v>G=B&3H__)p{~i;6P{3gDD{!lQ2D(7NPJcx}EpP__Cil8F7^*=73-h128(NF_=-`Nw#wn9##mih=LZ$=<;XI8E;3tpB_4R4NyM!Vd_K;S~wY{VamHBztX-uITz}RfeR^#B>g0HztJQ29?4<4gZ2%X0*pmtOv;ce<s>^MlgW~R4GAYq*`cY9`@;&bAR{wi+_q~Meou2@#KWk_T7=JjnLZS!7hDE173bnp;620JX>@3hjRFWnfe!zwcj}9d@d{qVAPTzed8E{$MWO98o;gNgHc{bc)R+q@P0fGPhZKR2u-E7joX$<*Q$d(SD9_I@Xj1AI4}e>vxcBL(m$6yS8Ccv#JQxByZH6eol9{EfykVTY`)bX(?-O|mSeBariIf)(YaZTD>lHB!-kzv9egW6u<m7p@OUJ8mn<U6G$4ZuyM;eZIDpq<<CEQo75aG>{YDDvMwV*SN?D0%H1{(0DdD{<NODYFO{&&ptB}XTtO$-vC%g)Gn&%b$Z|NECe#_@hu`Ap=Gl;>z1(eOwV}J&ZW#`Ju|H`fzv@DFJE-=K})2!*))DTgJ$G}_p1SBPx=Y_O{>eJ{uBkDg_cI?Skj8K6}6$+)2m89<yNx*{`O1EbF+~^U-$UN}Th{Jl)!(~*^*>frx2s<r<9HADu6;LPsRPD1HSh|qj@J)iQUuV_>lo@kt;L0L!o);PIz<+8#Mwd_=oz_;h+ff~U!nDx=b#U-P314Z&rDNa}zy7D6@JYO+(&HS)7&;eHt#i{ao!`JX9;q6Zvr2E6P+GWJF<-WubflhbgF=vuh!a&>4q!s44!-n=`w_utRlegVh_6S5dONMwOV$Ar6YjOQt!&Ki-sesa^}&g~t6#6v5~O)`Z9dPasYLY))~QCEs^5lL0GxZGMrCOT0<&Qkz4OI>Su>X5GX9!h3ire;PhW=6&BeTo)s7AQ3ei-I)0yNq;(Gm;fn@8n&9Q%w<hFoHP(mV>IvGA3lL-pLeO0xZb~m+{g2eyFKVx3%Jhm`y0L&ID|7#!MeX*d~qAPTXnJx6Vwt1--SF1f!m}>8W(mt_DL<9OyF(->dk&A65W^5j6OTq3FVu(7oO~T?9f*k=Hur4A&hg}0Yg{$7-K-1>`bF7@$N*ynmZIn4mR;9@m^gTN6?uK7N0D~6P%#*;h7O75B806}X2y)--L8o*cq(et;V|UCo8pO|imy}RlJ6AKtzYr6H{VO=_?GEuSN69h%m$Y_niFI}M`nXj5qD7_s1$s*4UTq+CUbCH(1NN2MZ2+)ZZyepE1eLSg{zl1ytH%E6C7e6G(LZLvRu5h(N{))7v^DN|6ZvJFXH6By|NTVCH8_AhI?-@j1w;YDxhC{00$9IUgn+4DZ)NTT;7%aB^wrq=W*wsbRF_|f`uSz>cW6Qv+SZ(rqqBRQgi8AAZ37WRbYbJfJRfibvDr>?0qL{m(hyUcRJC6?`q}!9VMP#6k1o)_trS7FBGGv4WUGf%EexioUZ+cm9aLngf)FkBADzeHT*bLIYJiC^3e~klk?~XH8fPprhV0S=6q)}Id@|vD(V@V>iV3YKOG@7XC75nL<nXB&ElVZn;O5dZ2d=7QDw05h)`VEV9n*Z`=0_|LF#6m`!;XxS0+@!5F%nG2*vgbG>2N@u_4x@w`lwADE#<iO<YOT`CA|&6604Zu^C*^02-UI%KRyv4L0Y|+Vv#B3Up2%4x+_>F4gadtpI35P{l`?XmTn6)=Zj#7)$x&UN|dxF=t<lAGm#$jz+<AVh#eL}$OW!?2sG^<uiy8~MsFI6E%t>wV>3@wV|XK{MFaCpED_tVJbucmfUKyBKz}8Vlve+1^GQp<7|@gpWg`?I{bip!fI@f;a8k0^r@8_KJOv`wfDwK0wMDb)28`Pu=Hd8RQgJmJ;5ouz$u+AXB6mHtxUXibJha5bcXGN$6`x2*0d^MloGMO3)Q>E|d<@BE4(Jp0FGeD?q2dDLtK=1B%TRI&1JOlh>#{*~m2?@3J>{BhX+M!xgZqbK{r1%uF3<Hb492sd9-EoMgR{FWWIa<px<GJBV)ac-ObA*D`<f#?N{3X6g(`AsQCiLm)X}`DR;=bNiZ*L6nO4q&s!7r-q1s9kS=@4AIx_cvn7EBb$kG|xfyu#cYtcX63w0JOiuJihu5Ci<2w2)&P%QWSd*UrgQZkVkKBv_y?(kX$70LA`!5Jyr@b3V_f~RJtJHPY&o~tGnS5#Y*P)-f_>FCSZ)yg{an8s>NAt>yfp_%yi7InxpI|c0!HSrw>9UGM`AT`c?`s6q266o7w1g0c>i7(+$MZ|GRJu$82G+d;@1rl#5F_Y%$DKVE)+cxM)upG!+A1f96n{vcVgpXD08ycak?{5N&;GCabn<2<VPYW^qjgjRHnjP>{ehlWA)NRw&TZx1VNz#y(yffTLsKd<o0m-;KD3Xqu&xtfPK)fm9vVjJK8!uHCB&b{rY)IYG+L&B0v|l3J<Q$5VbK9m(i`?Rwiy}CrV4r}hk@;bnf4YM5hrr11{n5yFnGup5zlM55koGHKomR{D6L6S`0v(Yf)|Z%@nkiI0W02%CGkQ;+@s|0x5BOy}p)xa|^n+*MYj4+sqZah@`f||w4>ve<(Z5?VEG80ZPO3aQBYIA@1Kg+nd^2gS;a5Ru!{EM3$Gz+Qqp1m1@H_mCI<{0s^2D`vI-d-~fk_I)*Z3r+NB!$`%j}aDtDK$*5cLl@k_)(g*mPixs35sQlhR%`4>r}XIdCC=5n);;+@NMk+(L_Giz#XUT$r9iuWTUFtyg<u1x_V%z9z#{0C8h?mqH_TzqBu=<z~trnBxxL|9b77XFc0yoSnDh*DktNg=ozsOm_HBV~yTx!N{K^WzlxZZX^p@voYz@E4dB5w#q;92YHD#NE-sQsnA7$LkO2Y`cTh!(jy!97Q0nHA~kj&AICD2hC6${1Lzvj=u2Q*^jSN`H#M!TGyL@Qp-Sl~Q7STQx?lfRls>cxekp?d)?h3)iA2h>@%7hX`7gQ7USnzcNQj^|j+P!ufejvfV?O$q#@X&>dgVs}q<*nRw*_J*b|xIgEz{qXF)vwfDz$o_42o0>1x&D(;J_X{Bw-lEIvs!HgH`ixYlB6F2aCS5v(6rWN96`TW;2X1Ac!$z7!K<8=ugSPw~vMS(1|jX<&j#|Kn>-k%r<y3ZaiO3Q~U-~r{lxc{PEaPX-FXGti&NfZe#r5TEXFjw5P)!4j1~E#!UFU0>DWy+?U6gpE?QlYySh3+ao+(`pxFzHyWdVxLG-tGun_?(}3~4@B)2t@nJ$`hdfmu4FOHjlBAf8M8c|F>~NpZ1006Fa52(FUu1VhaFzIprjMmCB)s6lBYb^zg?!sVplh~Zg*XPQV?rSG_sZ=lSjB(G^Od067uE(TpyI1JUrE3kh=~BuRr5^Xb2S#AH;zVj)5cdmAs@6X30Z*onQE1$BU2m5==Ta-Rp<w9D;nleYUELvP@Uk8GK2>2OwH*qx(w2iU{Q_?Fjjn1qo@fa?34TkNDs#DKYY10xvth?c@R|s8$_6;QBj;360zSPu0v(yAl4)LqPCIJfB=U$r>k8`fCsLy5BZm!1ufo=24*-+qq^7=1YM17rpNdhF`G~9lKqIHka>8>ln2h2`YXR`U#^K%_#GuxGo2QKMT24+(RxO}vIT5PG)s944XqUdun$JbQdtq>wDOsx^vw#&O~mZ=h<x*AYC*@K2O~&VkZ207Hy0)VepMaBPN-7+O!HoMGwWk<O$@nft?qIJEtAqEGhjj-p=afwaktQ1uC8s}hm&7IDEQ=Z_A?GX*e%#rabCCgJ7LBPnA-^2fj|4hoEl)P0AjEu6^8aal9y((B21YL<s5EK!+MYKqF&BcP$?eGOC0Bdx-|U=dw~h7T?C?flm2isE@sp!OxY|hKTsL%P_g`dh?x*t-v-*DYdMTC(O6<DDsgfj_Mjm@Xb|hCM&%&|R*AaqzI|P5FRR#F!wiX^dKLZH2*zL1_UW;N0SPdd7*+NWB-(R#)B$?2RZ_w7F5oqcu7mW~EuX;aCl@f2Gq^tF=`^FX-+4z+CHHtoNrYo8))oQ2!o34!y>6VFmm!mkWS6991?f_HT)escwZ&Rc4%iQsa7H(|K=HFx=|`69R`dp7s-n_a>!@a|+E=tEfeFp{iMI$QI)WI_@^=k6jQM%%T1nvRntezeHcsiQtnpMmE`|&l(Gb0#b#&{B#w{fxiSz`Q-dil_gwsX<6vMC;G)UW#$BXxMA{g1KAURh-TrcMsNv_I7Fzd;|DU}2TG=VWmV3T0AU0C)yH%gWtBS^=E9Xb-;<|Pm!{QXPJ!3!)B&WB$dK%aWJFCO5dE!lMfYb{_QeHegkiMJ)vS5u+AxRS|90dl;ia8hd>5^*GGJG<@?Z12B-f4OWc(pLtBZPjpDY~ABI_`nX<V6h+rxaVeU%z9ahw|LbxxU^ABgyS^@Gpt|KN={iVJgWe{AKoGhz3u3f1UvR8tvi%k0!nv;oQ4qEatwMaxVjwOVe2&>;zIYmr*sYlZCO<SV3f>7=V&D&Fk2iCTA4W(vh$-F3QbyVD-$r0`jc@OGN$IPKDx}E6QM@}QN{?h`mPr;aUk-)a|Ab^@PU}a2-@krDDr0<sFNI+K3(B$SY0~eu_`J+g<X9HWy%mVjk0r0bJ_9AEYIu7q3x*^$}#`9mJ_AK3`6}9wm3}u8r>Kv)SUfc*>+*tug2N4vtiJ`ch}2`eA=7r$*Ykln}8vk=u5=e!B`cIqnW-^Fo5yFl0~J(DaXx;xtY*<7tlSF@oAa}U6j7x?B{=(?#=KS+6OH>^cI?%`ye|2T3xf?!4F)Ki2;ExMDs{6oVRZ-XZmI*^FR!Ia}XBl%Xnq!kj^>m7=SB}!4i}@`aTj*+D!O0%F#(to%^UWT!A;`DI_MtFC0H)mdr#cf@$6_0ceX128~<dDaI?t4wdR2-$0qx(*r#CM-cmVgjUrVQY?{yC8`z(Xc#)R_7x(pIf$Tw1xstA)v@(1iYltgY)i08Prsdm^G=0ofMV!qpf=db`Q;Hobf(6Hk=0nq>cx2{`Or<AiekIuIZO%doI(ayTARBboBEUBo3y#FSn8FRG%29m9;5(d`}G6GD!Tjwg_Mor!F{R^DcpaO@>P{u0JI&VSzSRnsAN+uyk4(BIVm+h9^=Dd7~CK(OYieFvILLHKYPhXVmx)prqtJ&7}^{lrrKj`$E(V)&}YGooxqKtJQuKX*c?_StfsRpd*%EqxF1U})kt>VNZ(o5HfiIs6GMgrrSDc_22JlWLDK1g9s>{Dv*gCtp1yTVUIX;Hf<@7<jz%+y3gi=+0?+0-?38YhzL9f=d!{gNR1WvE(#aH$NB)+#Ex#-E7W0%;tBD<{YA)q5Ttq&WSR+T|Al>3{nUW=?;pizp96!e(Af1&KK$NN2lNDq2djQ0*)v22~22|v`5zs?`gMO7v;Az*|B*L(I)yl<Xh%w*Awiy=C=!4Y__#o_F(C53Qb@`eZt-zlWT4=Zq-L=re&V?x}Zrp5s#AE>Z%RXe}Q)B3Npn-N+g&rKj4R}e65da1F6z=br{mBxNEu=zYwX)j!j5SUEH1Et3_ID^VbYhe?!qh~&#}T3n#^MY!!<c{VJQF{Pv$LH?XE%y)60E$@%;87+7N@ANR)kgYBmm<DC_t%H1N~dRO_!m0qMY^TphK?DL@S>g3-m7K_=MIPQkMz<-}dAzx=H_^))|G;w#8zm;z(g>iQv1DHt+=*^8EevNa6`KBr*B~SwbS($yoIchWS=YUaS|r0AMO-iZ1ZKpvPk}9+F4xPmMp&ID|&k=|5E8cNd{0oWS%=)jT;>dM%qw%t@`UqbS|BZv?~e24qvxbv`N4KEhP8ary;*&_s=A9bWSg&-#PE-+1PVhr?|y@|@t{Di1mk-v>#ilMH@XBD^K2B=A4F46##HO_8COhBI!C_ikM<SqU4_2#y}&?i}~AfW@%4m-~_;U|J$27>@>xv~hx!_*%An_@BRmn$*rOiV0+#;Ud1K=S{GIES(yj`&}-8ZKdGsxE{YqYQSzK2;=z1TKXGCGeB_4ELE`n-*^Xdqk&=n4r&+0oed9Q6g`6*-}xE&Ru`WJ!*UUtBUn>v#*gLukb};3M65g%m{3)?B^6DQgK{01jVcw*#iDIZ{P?$|bx7khyyKAuwVZT&m@bj(%H2O}ETS{z*{zFvt1#~|p+oCta0DDSb>f4p(u^l|$RSZXQ6&_4_}Bg-!mh@0QtYP?1(<=|W4@|yl&lRxw$bVVRfMlqdtz78*{8tAf}V#D2iq<k*+t1E$7jHe@Tu((TV~L>&Ef4g1kz-%VG;7bLr&)*T-gmcCj)o41CZPo-cjpky7l_EWnHciSe+`vAN>Y{8>SWxObpXsY8e#c10@8JLW;(_+9VZ>kK84uh)PASo~k?(Q%XztfRhFfyZ~Gp=EFqQ?#7Ctibhr+yHn>rtjtb!3v_xL+d&yP`>3|!oZ(xQ(4GJDs)7~TNF(I^He;x4!EL*JO^1j#CC=**keZB3_JLqPa=7TTEMk6g*X9}t?r=ozHrHr86U}Q`3$$gy`;egljR0~SX=xE-1qsi*63=3~j1x5NQf4&?n_<Nav`Ll2cM`z-{U`L%X&(AM@uNb(P3;hp20$$EfO`WTW1Ef^Sd<C~Bb0QnifHjq9{3oalNXLofB9$BI>}zAQ0$bY#C)oiWD(h(L)hQI;1xAs&i?a9?T<O1lEN?v07Im1oW6@UaDyNklc^u#9O2Dq?my{+T2Jei9?(=JBHM1Jh6AU0zK%_?Sy&!dp_cMkI=uGX=snR2qQ<gZ5Ilvg56+*aS`Si2<M5^A1&n_2QE8xJK``lO`2|f-qZNc7SawfhGtjfb2K{EtM#W#xqNhEI(Is9IWg!yMS3z_dcmQx<BU$Q(y7{BMeWBOE&o9ko2a{hXElnupDbm<Pmi%JYeg{|&jYmTy<mdpuCG6QQ?MM~t-(6klOeZuxz$y$uIWilJ1w{)zi#)f2h68f0$JnhA`LPt;lDHj>gtOiP(Pu53vq(eJ0ikZuOW}f*eX8P6!}v-c=A7T(Dy19>8zsZxD-;CtJFY@OCJe{*)ixZ0N~o|Gk?BGWCtVjom3OHQ@_prcAoqT9yKqy?p&oF1`dsbM&htAF$CLtb@)gy&KTUjjeT=M%u}q1&3QQpgChzE}t>h&+Ue&N=9S=t5x9d%edyYg3f?cRe6$L6+9e3$cg&Z;e+}jX{kOhtQnk(EcMzURm-R$xTzM`RAkF3RCCEPVxW5r!tam129^7RE^#!C$*x>o`Qo$tlFR;YMZbgG*i@)H8Z=aYFqf(+^H#)@d9rvDTKxeSDGAp=c{v9)gXV&4^Wwt;vPBeji1mcqvpwt8&Ez&^3uR*q+)W%J;7qa9O83oI$g$j&5ISC(sMOQ6iGm%dy<CJ_u<pAk=-soKC-OxpZ!a0UqHAO8-Eoq<xI8e-NmGi5HN90O>$Bpzhnv(tM#lWr^R4Yb!C?yqnan4lOe;<e^+j#-nqT6sB0SB5J73{`=BYIzKoHXHU{OlJs8)MJfa{-mL^_u|_S35AuBhemxGM~xy_x>X#NdX00-nq`s5B{oaayvW3O!7Btu30k1pyZR%CEB`iey}|_m71HWTmA3yswt0H4Ge%%axn2ZB{YEa5R0f%-^HR2!JCQ1zP|Pwt=NDh@*W(%Q586Q_xGjIoQX0*i+oNcdSm>9@%mkh70tT;CU5tcvDyVx9UPB7bI7I?}S7W*!>ikRvdxs|9K@x;6JwyRkRD~VjEQh1KTrr;r!|$s1{N6S~cn_W4L>MXnNb&Pbd$RyY%hzgc8Z5i_f;4Qm%?NB^G*=1o3<H*2nRE}rr=;@3QZkdkI~-u=Fm~z>AV|abO+nG3vAa?<8Ap+?z|ELS)X{Mmt_$*ia6*JVhDw+FDSLP6GjCP;+wFKqt41yuGMw>(I!ZTZUw2@=p`k_rs;-5g$B@n^k8O4%)@`w4P7LA2`Rjy-)I~tvX*xeE@yHtE!5bD3A-PGdL^K}My2~PqH(<9srZ3Io7;_^oq#=;aK<4&bkJA!y$?0gdAYoo-HdnTlin9>Zgq=e#+)1;L377G))K))12mF5X9L`nwEJ-lpJg*6sisANN$mGP-f)HTTY+&)h99A6fguQAv`ddYUKVHga5=X6#zyw}S;qjB!OyEy^UYZ+}TDaHK|3Xjn*ixHruZB1=K`Bwupsxm_m_yjxNp_h}z=ZJ|DwKAfs-faXpGAm%nGqy4x)1Q1t!>s#Oh{YIeh9x>7>AmOzc`rW1ie8{Xr~5p5nUv6f-3%F={_PxK<c4Ej{zoD72?BztA|BQx%6hiYCiOjA(Bx1W%#nn&;E2^RV0d>3Wh*Np<Wf-`ASVuNFUu<P3p<D0JPd;{kva*%i!5@JQPu6m5?ZU1;o64xE2u^3Wx@bqPG4g43t7Cn!s23Y)UK+PS{v}1JeY6D&Hl&Gg>V4eCVH-I|F#KG<`Wtv@=|hkL{X)ImVdd_6;b;iL|0wr^hKh2&g<TdP~1yFjYCeYg;Ls#n#+w(6O#L(s&SwKUkuo!gGLd2qTiG2criz8;rhMQeh7DUct)bD_a=GRP(h!eP=RAb^f-ouv>%xr8>qJr8u_MRvl16-yid%pNoLM@r+cjDrv4rI%cD2batZAuMlY;$(4S}wRBgai0J?Y36;znlF^Dv`uL_DsWD&^?{)q`$e4i!{l2-%eU8oR`ZFJuVvKx{Ca^ODxIa}&W3aHDv5On-G0R3py{B3`IlRGgSZ=JoI~U|3?iLy6iBw~Y_Ac|oFp%0l3;(jAsGYM+=40kEV|D+5(1pFwskhOUyRhwF+~&$$hfV=7rAo)1oM_<5*Uh91)FtYNnc58OcZI0B7gq0bY|S2QqKh5N?=%3J65bH1IqqS6u7nj{&s*}hB}0=Rqsz4lEKz|Cq*JCycOf%DKAZjtx~O<kOT>;4l?$l=H;RQ$EE<w1U1ZTTG_wk72*Wijh6ADK(wAdFN4~xtrsPtva3MNe!@5F|2^;_tZDM>y68ahL{UUmjF?$*-4Z)tw6r$}R*AQP=Q%7}}=oYF5)Io;8^Fk^&nUwoYzW2AqELuj<!CE*hQ0m~M32EjuY+lKGLZC9Ovtx=uFJ?vqqw|EK<;hE07>n*osJ)WRykzk9S@yuO{eLj$l-_)_NeMkGe3l+me}A!D4i{a1av_scx-<$=InJhkpng#JVN}se?<Pf-BmJK$(N_XWPGE7k`Egs=^`8!aJmgVK2R-oHmXY2?s-ggKe-y`h41YV`D>-nDa|8GqkxHz@&tw1d6&go!lOv0eEL{PoHm)mnhwWnyit{XDkUxkYxu$F0!jiEEA5pHpmPOGZD$#Xz;|-LcHYOHygpcb^K<^Y2VBd`C<gim1$f2+&Ka(#oxN!BWD#gS6@l8;Y?5nAn>-&)9#Wtk@g=t4hwX>i0X|F1|R{#EUvC6E;%tMEqNdq@2b!0`CMg4iS5Z;Gm5WoIPI&>#6E%0~;ns7<;{*U(hnaNaZ=WF7mD(WBlOR(q?kVL7YX1DSZr0Cf5zj68ofv<O^n8{L}va-vQSFg{8pVyY}csyfC81FIR$m-$JY>xs~bLdqu461!;xZK2&5Y$o#Mc5E-*v_jY8iJlFXG8QwgAN<Y{B--vW_zv2lIX_oqlhoI937S<zvfT`3fXFUBh-kQ?l4)>Unpi4@eD3YYClkQ02sjvkj#T+tp3&wz#a=8Q+S*83uhBRz&Lj0hT-ez(f9XzT2>$4CkUy*eNKGUjAKSK-|p#M1qdgJjVsMm0>^}euLIBT-z{6DW381%=*=<~A>?X9{M07KNnX*Qb|G=TJQ4aKwvT~)UEce5l_^>>im7K@vC~m|a?Gygbb-IaAx7TPQ%9<2$$#&lCSiTmGF@U+>i#sD`<nb!dV}6r^5F)sitVq#&p1qU@S|GcH%Sw8J{NHQ)vctK4~P14Mk>UD#a~(@>;5#vuQCY`xN4Gpew&q!CUp_Pix0q1JWeZk(nA``IfX~1dq?H~6S6Z;)PG~6yUt#4r>F*qf8e@W^xO-NDI|}2A%kvjj6#Z|zOgG~{#JLDfOTzvvs#J+gOhy3ll2rE`nt_zD8Ihi0z^RF{_|BphfOrPP?v-{Tg5o+gVysmOjs5tMM~6xc-J*_KU)<hkri<^KZaVLpn|Jkr-YP8lLmy+P!K-zpIuR)d45S+Y1xyex|(=ZgJ7Id$PJ_Q^syja(G^sHHTgMOMdN*+0!5P`*M-DgHYt*a;(;~+3^k5H5481+o`rLrzdxAIkJ+_uG8n2BrP(b-C!fTc5$YAWAwLrPQmO%2OBvN#zAJUW)~4}FX(yW!sB87Bbk!KH1v^SJUPBXDAi`t%zeK*QT1-g3TxJpgXnNLd1bKXdisF=PLE_WTYgBzLOPo6<+Z4GD2I5JGB%>=oV)x7~U?yo&d;WT}M_lzH3LLr7$%H@4`038bT4*4aQAF7bJRH}Q1-aoMCsbXsIUi|qFsM?r4RI4n3eUNX-p5+z{u9k)Z4oe=o&h*+Pils_k@C*(K`Z;biW4g5Ou%Gz5Y&$>q$9nbmri9^09UkXT=F3x|C{7uq>R<aYf2kKKq|WovORH|aHD7rI+Q~<ivULK2$XIT$UotXzAlsphRs}TNulV6&w9Qr6oegPiRgFBN04Mnh=Q3`G1z2|%UCy-u|{E<LAT8pnQA14F*xu3y?d~9X`G#GX5~0l<(GmXQK$<ygB}s?rIiV8gUSPs5+(lO<iP$VYxsAM8?pTDJ@pj+=@>k1JZ+!hJQ1<HKEcOM07XBR@-(3>q6u;!1$uKyEql3P+Fp_fBD(fUR4hCr0G%^5K0fwrZ0yP_JGL;TO%*-Y8vdBDnei7N64>a&rRl3HMxo%aS&(L9u`|$ZFC)tr{l^!n+_eR05*#kBye+@<@}x%h4>;y=9u-Hd{XOn<QWvRx1Eo<!m{h5w2|PKiCoBtY7q4PhfHFlc3}#~!u(XC?7z)P(*M{@Tr<@qa;qVLa924Z$)^WL!45S-U^)vT2QYB9ikNPMN_6%Lx&MZa7j$dlx@S~{Kd#pfGx-b1c;%TQHkw+u7(QE<MRZ-o-5(1J;*Ykj3Y|*SfYTozQO!*g=Bxxz$F>~lK_a57twL(0@UX%zpMmuKM$j<!&BYk;`ex{&41siN-05OJKel@1E02xhFa&zS!ohN>%9k9|QEaj7Eejhn4v=D`z05Z1#u?pfT%i#)Iz6xK%;IEkDbs0mT8mKyz3^ytRDJW*R#4Yd9Go+h_sS`=V$45piR1HHUQre1Cg(g5a+bDJz2Ip&?aZxjlxEXrohzCQViNpx0aqKG6m7(MoEtby8MkwIH_%NYxC(eD+Y{dZ4$2Kk`aX-rZ<C=0i{|Nk9;||2w1vxa%TD`vBGQ<}v#0jOqhtYyE!hyVx41{cxQXl9zcaoI#;@*FP<)CJScn;suP93JyRcC^wq*X+TPoQA5G^^tG)a%VSAlsK;C88v}5}39a(w`n!0mu_wqx@hMP`#33Esd1W?3mYR$w^w|_iW=t@4^HXYy=FH${9{s242v|(!<?|7in%i8mvm~<l-a8S)8pc`9VM0lwL2zwTC;Sdy<Cl1z+?;K=2-9z8iiLI0FTe4a@lIHPq~f*y(h-#OZNR{)9a>@GKnE^p7ynTp>vNJUb6-n+2z~qU1?zqT2;n)c?gnTgIR6aKKth2rkIn{i87-GZsDwn2ZWwZR&mQ=fvmq-eppQp(ionZTz^LW<Jg;ilSRh%i#;`yexd!kn_<>D9QyvnaYgu(D%YJAtBksOi0Ru*2AGyCwH?$FT|qbg-?@(o$)Lm=na8`6$Dl%RII#e5+`<d08Q(qWn0S7wnW;&FzWXl-wY7^sr38Ue<r4Dq0uG6@GC9bPi_0UXZcCNYqC>q67Q>ryuD;pGmIpO@pCj+;j8`W9CMq<;Rk{u1VQ-T9q=9`l47a0h?3d|?*5oY6h+Ts`rghv+L;nBC`IXQr=5jx)Ant$CiB~S>>h(2c#V68I#y$PZ`6Is8ImUO;(~}_kIlILlO(F3Vlk~T6V-`}0CyHaur8B-A+$(5q$z1I7DDFZ4gQ(l0s*OyQpThi-HhcPRZk32VJ8I9Mb!m+INII7;t3aOcr9Y9t6JBM3;@qDzDe&`G1L&b3>;nB;J}z~c3<Y=E2aj$Wnd%udU&4eJO!xSpA2}%;{z(_B7}3np~M%;kvK>-UvSoYoB&;C?GQ|-sCDeT!D8aU&frf})?LJgK21Ft@00YCknM=Rs4ycBhX~Rl*<tYX926yGIpK%1&DGO-;MG;B1IGUk0(G(~|3&_UXk`(oGTkp<88+KWiTiOJTpi(*T~th>`}`d*OFp#(lMi_w@5N}v0FleL3Y`HQ)!=9=fEF9Y+hjYI2doAl>}QfF{{zyPK7&3AO#%IJtX1-3BknUHX!!do%RtGNhyJ_H;{oBI8*YKcmeH)(nCg#D^=@G|p2Tv<rQt;2KyH8#UfS0PRCT!%GkttNQvdL*J3cut#}Q#JP=#%*+_BsYgn;D*GlhguoIL@Nnps70vm7y$3D^h~51r6X*2F-gB5jy2MT`E|f{T-pyCZp13^cObubGlKFN#bmDQ$TM6rm2wfzwS;xy?2HtCr35@)2+D<<BoR3s?*RQ7oa>l18@K{17qI)I8Y?3}0-s3X3(}vf$z|^TAecb4>z>ScfK0tT)919#%^wL{H#WS&2&T{fdfF7k0!I-Q<`Nbpu5|FB{CWYB4iKUNi^!Skvc=dLiEOVS~za-PamdE8^V|2A@hwQKKr5+I!4x2D@+nZxjGRBPD*(SUnMHFE>1ER<RW5vP@ULaZ3k^o}SN;5**5+UowWNxmZw+Qy3BIsv2kdJir=i0e=U9v01VHcVO_1l*DNT_o2TsMYlloL2NykF!bStk@`W2ywT3d6WyIMg3hQ((HgZMS-Uc_)F4NMT*QT~v*NrPx81^LXFi4_H<<S*Bx}^8tOEZFXq}G*ZjX34W`iYD3&n8X`TmnE=w6}pbX6^YkXB%RT>jBT9iy}XmU+f#ZiBMO`}T-?W!3VNM1dw|7Md;7<$rT4VW-FMoh!kW9M<~MN#FjloPSt^H(f^RgqZarBAw#Ku=ORMKy=BC9Ak8Zh0Hgz5O#3P)qx-{aHIklY?)j_gy=dXh*5n4U2v<Xd;l0{vm5HsIZY604UP+>l_6yyLkTogl@S&<l<1sX@*g&;tqhs=;n;0!py)(Sffvi5AlV3W(gsg^cjOb}3oI?(Pq{hzvgAOuiZn&!1;&JHF-q)h_9l%`zrtHwl|a_)dl|4aU;<rOPg-1SFH}cX`Km~4@wJ!WENcj7%I0s}X8hSms;iQ5+(B9W#NUz@?zgUph$D~)I(@lHahy?hMk++|CG6dDedfXAJ-e)pAHWeyy=dBKrwY=$5)ZV#LF<t;>PxmUI0YIPVL>h%j?|AygoS@B@#N|Qh^gRhh2$zUb{jsyE^)zx%Ff?iFyBvI(={?M-f+mM4h^BuWLX~wIC%85mGFRx!gs8&nObd6Ug3r>#{HSQLvhRP{2?cCD8d=1)XzZf@M79moVS0a_`L~HuHwS8oC1{BXCeUv!VJjR^kcA574-KToIU*hDaAwFa7RkU$y3#)@J}CkX_!?C&x^Pr`|t+Fc3*fc*az<679~#(Ba+QHz%h}EKcRkn$E<0!vz|jEjz3MT)>EM_<|Dp#?R@5c9qzIVsCeM};&93kwhE&_m<6kQHbGo<u>j64M3BmzEkw$CV=S}lZzYW*6%1F8e8j-=9ds)G-|x~Z8Rism`IhnMg$HQ@(6gt)DFmO9(ie$6af-t#vZ&B3V~XnARz;NU8%JCWa)M)dv{qVoNn^8ocD<+qU-7~DD<}qEpB37J$?__QAHXoA?WZ=FFJlqZQ130?p0x{d?uKs`1A^~sga$K>%a5~XE|!Ri1~2O|?iBXYgqIWh48>Mblz_Y=9%&HW-UPGUmFbeB4kC5GCj#eY+m4pb9f%4<pZ6J@yc3Fy>PCn-x-E+!Zw>4VHh@h@d%<CIgGER3JGjs*bdP}d$1S|tfF;l%Ru)AjID#Mp5yAY{CoWZ+O=h_#fpqZEb3ECv`ExDW)WPK{wVt-GN_{t%dd9muz{(i;K8U4u)cYL2P7BQS{z{&xa!s$57|wxga{tE1wnfkRTEf-z;GuYQq9*Djv&}ZAEA{EM9%f3zmyt^tvowkAEGQrd$P%r}=6{%@K^nby!PnlRaQ5ya2c(SpuZbpKwp+R{4^%9&qLO<CW1cZ$61TPLd1jzpgOEMd&7{N{xM|<3lH-)PaMr9Kro?7noA}40ondA5pDFNo7k+i{;j}P<t;!dt@Z$4I8(JK+m#^A*va6eywzu@XQrG3vb2)@dlix6l)<R^C?ODTcxH&P>RVuz34?6F;+L~8}zSfFG1gm98QTU7&54)H{V%~<(7qQZizT>3Ui?5TrY9iE{_r8bCea*8n90R?eluAB9mir~ygiqC_OPjPgZo%>e$xrQRW!{91;b94VuXP#MF*`Is#na!y$A~3fjZqJ3)Yi*$y1d&~Es1plUU0+=*3W~*fE22GFklxSm|YP*D~gTt>1|-JP#m05f}xJToFvMCIgBC}J)Zbqz9@kC&CA1Vl7yI%B2wfAf_jBh45GZuOiY5)2COKA*4lF|5A1-sKuRwx0?bu!2H;~pnNNM=jV~t)$k=V`Tgj9||59xcjT|znL=e6cz-Rxox$=mGsmPlmby@}d_H9}>s7Ebn0?@6%sT?(;_0c0d4Z4qLA9?<r$6Wgq1?NHYjn&dY#bb=A(7tb!?ofdC-)c5N8`H&x_K10v3W5!$YVDkKyyctmP0v@k)|@kYHW1b#=x)fL7CaM`8zv(76k%!U<O?U#2i+S5`F6=}tm(}z-EAi$?B{qh+UB3)_loIIUk&j7dTYBq$4=r3-!SG?vSBaS4Eq}<C?L6WER6t6Er~WMS^OAGqZ2{q3hRDxP<il&lfEM#NWxr!T`s)$5aC(R4}<;HyC)NG4t~H_7SDz6!Eek?Ks#E{5xsIQ;nKixSyr2LW!vd#1N!BXs3Znf2tg%%H^FV=zJ)XZQUD7{9pDr)9@~^)R<Ms!+_R)pwPP>t*~?++j%iSexzdGky7erQ<{jT&6<t8^(sLfJ-HdfRJ6FQoE=39r(wOaQDYk2c-;Y*0;G|(m>sK%<GobNuU(H%&Gy8IS>}@g_^7tEw;D%Tu95*IsKWi>Gy8Za8um%o^oAB~G&KRP|FcYnt7mm|<!6n>CVTA<wKy3+4Dg)1EG~WVyqg7V>1n1?@TMwK@_8}Z8|6~KNNM3ozjgJMu=If#CE*mf-B%D$msI~~}?bk80cNRpw<&Uy}^<IjT9$#P+@E^=<!hz@7gaY{CB%52+Tfj+(H(ak>XpF5CXfRR>u`IcS%N>{v$(PDI*a|8Pz~#=80>O8d5b*i@mvhJ=+mQ9BSqq|Af>J{V8;;6ji1n>GP+*JX68ffLoIdkqhJ*Leeqx@hMLsa<_cv6+b{#82zI6rM?8l@Rq(dI1J_{`xe=|(nu9w`t==kQ($-?oG#m4(ZM`?|92zd&9pAV6r*^r4z?EN?0h7bw!0Jy9QPL4*^55Y+yBA#d~Vl8kwN}y&$E(m4E&vABc)dU(;5;I*@nZidhniyOKuq;|m1<?8I4BZ|#MDd_D2#&;yFCk;RTs^PfXmXs`?%EVo7Op$J;{8i^>187ViAJN%)d{(J2Y7B+_}enzJQRw06D;!-WyZ4K8?&D}R7OK$O`vH%!JIuBydfrvo_aDR+uefB33ufPFACYfd@vFx(%%r-r^RTKwd&?8j8Eq!?sxy_p7D?7jEnHdV*1;txzRmzg+c(_EB2e$HvVmB7&g*C`rFRX1kfdN;2dMZVQuNlp9h^utfPAdq1TG#lrD0#+URc(<pQKWF-^MGJhPjd!cq>xQI+z>DP}1koYWqufiMFn)C7Wt4nrHen7{iEGN%gNVHb0#{e$eaDkr=y>>j0jX<=_K4etlaP&KXMjanD(FiQ+5j(sl=0xbqxwMA8Je?BstUsfVj|MifAJepV+m5@QxN0EEYKn#Td)9=;@u8yJ2mdve=JzCjzw$%qPY+C6-Vl$+r8Richx;OMeX85d9+9>|X{~9M-;;ln}ay4-xLf{eL`Vnxj^^`)&A_U+#-Ag=i9j6gd6&dZbg{0>W%CTO1Vjqh5JO%{<tk)N7<w>1F214jJk8<rH?&16p(%b<nMlZjQ$b`LFavA}sgy@5R*Pb5NqZ)^Sn9~T}WePA_@*ds0n;-YQQII*5gAf$&qo*@;Mdk{3%5%k&Pgy;p8_<|W<EA`ODC+j;&4NhIKON!*Awow@jI;`-Bh*zH;*O%#m`nXHjByvqXd5Ii&-UfJ3d^?R*-FU#hn7`L;^Ky3SO3bTwXz!*h(%oxwizGY!O3%iR%&)KK}G?nGuWC^gw(IJWh_8~A9hrIRUawhb4q#*A8NLqSj%j_)Zk4Sb0}^eJ++lhXUOKgyBC3-i-w&UjiEKE``zZuXRT`GoI$j<W~s3V`{A&5bt36-a@ha~eL3X0sVQTAkXf4@<(Ca|X*f^qTGfs`BD4jHz`!vDvukd}iA#z|5?KeXwMNi}o4%9hwV%N?SZ}}s`k@>b2LMbCz_Z-jYyz&4OWf=5hh{$*spJgT`!Iuec}{T0(XOvUU7#g6hn4Y=+2^sE028Fjlst7QOC5yAn7qb(xqaOh*CqfZR42f5)qk?=6!*=!*EIw=V-ItnO5oHy>RB&8UUgmPfSj9|x4c||TgSaH)u;3k#rP-2IVvSN7*jd4$II^rf7_B`{*hyvbn0Po)MEXT0yR5JZ5VuRy;W^7Xvzx*XC}(^T77zmOugN$dC|H{9WQ>e0^;ByH2W3h4cgh4M4ehwz3+<dU}OmsYe2=TI<r)`ckFt(>*-772f=4C4xp5e=$Je$lPk=sX}2T8BtVd+G>nk^0dhnjSSjqk(UGUyWiwh#wH@NEls1vKLu%>40A#3nP8$Rlg0Kv=@iHU%v?IsQ@?L^65ZTQ1rGK4J;I<(AkzX9iVjBrL1@O(fWUR>Ip-LZWFZc%EgG#pi&OFs8rxA(ghc+$Y!kE>Y;qt?Tg4r50yos7soS1z;2B{;BvSJzq@nU<eqcT95dIH6>6F7Ll!@RRc7+qaOcvHAG(&9TpYa8sJaMwxOPOD->t-LKLMp@_$SN|efr>Ur&r_AwoX6h`anB#i6k8dB8^&6UCuOpP(D^aX{LEu$SslCC4bI&IvK_}8uFK^PY(wslb6(=u_m$lk;ds+NIX;#UvLb;dwj`j$_1~Ee6F-{1L0|37=A%LeAWqmWY;?V8@TEUe?D86Y5w&^O)J_$D$hC8zy#)rW5ar~XRefq;y?5j|PW%$hQ#FC>9!}<*vLm);SV+0Qei2*cwGCVh-n(*+v4QP*xFVLO_VjrbsKGRnUuT{6@M_11sJP5}1IQ*D5*&A<z<H2muC?#MA5(Hs*6CTi2KwvO~Kq4ZJ7oK-4U@XRXjoQj<Q>>gC!NVc7OmvS3Ha<*5MwDPKU`yb9l{1AIxX{KTavpPZCSFwc+b7)TR}dS*pCGg35I7eUxa0JGRMgG~eJH|KWRn$#x=WyfTyX~=`?~OBlJM}I&H-0>!WD>ZF?n?qI{U-kNwLn91DnO&Bnn46U-0AirsLNYga=)^EQntSan>T4aCx1Wp3sAatbwhlqiI4UVU51I$y!vFH}LT01taGGO!dNqr622skSUwl4G1j>f3AlLthK-v(yC*m^@@=~d=1(OHyB{uDd1K~>6BFwYNi1@Tk?E|FPkX~o@-!x-}R@1{_hQ4z->)ML}Qm`0*Fa-w9_?2QL_);VQU&Zs#=gG5pX^Q^>NFH7y&sTOyEAgkrfrwi`19=0!nrTf-UNV<tGnVQOsqPPEMGtldzn4y!SvNv3-b^u4xZe$V%`SSJMH%4O&^T#}dsr%;REiT=h<8u4si{U+VY3#gGECokHK0(HilD-#-ETKeYB@L*I2~Y4U<;Zvk+4g)y#U81tN{E61u7w+HfU>AKFw38O)^GBjfBTA%(>3w)q8mvH`K)Xgc&U^pAWV#h#wm2Yi2+*)X=ty+92i!Xfg8*dFR!r`|i1TPn;0EIvy-8X)i!MVo5)Zgjl4`PH<mbpBjkN3c4vKBEMhG}`Exnu3^-e9jjQG{SC<V~(>jGAup(aB7)x#RgR$Zed1f>-FWlbcAs)5^}21?{Swgfa3(TCMm_W6z~FYDS7CM=aoq7_C@G;>|lRl=sGt0EStvx>whlUI1=Ukj3DG-Mz}NQ*y1JLZW@Jux;Y?pf{x*+trI|mL*GSP;-p59Vjw_q0zM?rod{q+QYcSDHgh4jiy)m4#90}K7&SsQ94iM-+`+XL0}eRne>iCvBU^!uf@xzccorgM^cnV1Zb-24G{v@xm|J4ArkS-??=KFr6AQYRy+kpBlY1!A~c`$gyVLHv$R<7Ls=I}VEO^@sjo+~|8goz+=C0ndMZte3mqTNRg!QEcE~lAAj_gp5D~HVyjbUVMGRF;gMunRkgcxV=XSBRsO*}^Elh<h5$FSII$n`K0dUHtT***4FeqMlC$7BR?+$9>$h+ZdLwERl9;?t2NV(hm;Oz!Pwb)alN!dYsZVnPa6#YAxMXL}y4<M;aDjau^Ygf2EiTbsaDmF{mcz=RzVUQBN{;v}icKYknB=dsYq)PeR1MrogTO>3w)vvgE?cw_p9IY(8rf}z-I|d%h2}$uJ7rI^%G}H)kD1y^_I|V8D9+pl_f<rI4ZVC|<s@9*DjH%Sp{&3smX4k*LT^PM8aAdA@T+*#EpbB3yNZ7RpB!h~Y*;7~^TujV8imdr;*G3ZD!2pw+s$pqXfSMOaEz|9+bfWPInIqBi1=TFHU4wyqS`Gri{UD%M!GX~l*js8%c%-6S^ihK8t?0~7xMk?cP{B?|*g@6am($-&@i-MORUI(iqUYD^&(Svkx(;k~yqX?nAjFEKIE$s<2Jp{rVOZ*6zfEd(Mp^;csc<ys$>@Ti5~Jl*q^fLdOn+ZzL0366F)Bzh_TNU*h}fX2qD@(N+@pVGO%85^BkRJL!`=CKh_sJdbTwXmtm(xB4rgIteP|7>aUM_jd;2%*Wx*wjI$~Uz-OzmqAbc*f8EO$G20*fAa$i12(}roB=w7-ZMU)6L7x9t?IR-pq1ZgTRy$+}(NhM@lu}NqL{kG^95HM7C=2gXL+$NA^wF^3;BM4GEu`qt(*(I@)^G%t|@d~_><$5J^&-J3kEsN9)(u_u|2r!cH*&M%i0)3#>s7Msu6Ly_;#=z5GpsonkxGC~1maI|e;IouduBoy;m>h5RF+z7|uYGt1P#mnS%;TBzGeO1SzMV{(xlEknEe=vR@`NW=Aq2vPLwQPoqtrLg(EYHN4)qpNS1998Wg!)O7MizTTBh(m6nH05lJ0GJ#OE-<4=s!+P^xUC>HacuwnAq)v4ARo>OU50P0^ni7<=**|5lT;Xc;`PL*}5e8NXj)0|`@`hKaHvX)WLe1^N~6Z=<ROk;arjHFbmzM1W?o&RUM677o<}QUnDNr2L_Qg@v?~aT0x~!(MLp(m)qblKiC*^)t_9&1T7#VGCf4!`hl^yuFznM*PyFa#p=%c*(6+EDQ~|pM@2TC5nw<n1+7UsY4x2z)32ubts8KrG?qY+7y~e&my;KL3yPopyAYoJZJ|Zj-J>Yd$Yp|svE0FLOBJSI&>*M8cU)*A49#72)Ko)KMj&7b?CPyg}O>Pll5E9GK_ix#idHo#3X{4=0`fBw(=Qq6PzL@`A~Ne@doOTWOoADi&&u3K<$wz_o!rgEm3^WEv0u-P|PG4pao7H9tjq8FV#(6Pb7l9)rxWslV*k9DFc9R7lqS!l>|ps?~Y1ma0Ux^6mIGLGEZtB<4mPSme;^-!D-vs1|9Mdrpn^Q*V;H~oiWN19B*}%BDxf+%d~%344%GJh@sqQ(2}884BKG10GqQqbpXez0g~fs^_A<dIeWDC7R<~}YCxu6>gY`jrmfQ<i>`uFbe1EdGm%+4fC94+(G(jCgcr}MS+!@i;OoC)RIIA9mt-S>YS^R$^PXVFtD&5p(3N^|AC)!xLitUrpne$YIL1&fBSYP^3>8Kp@Xdw$&gdU_>Hjw(4de^QP!2;H9F#pEGW`_of={8LSSUrOe~?^P^SxeeM~qsv$I&u1#(oCRom3}wp{Ru<FVE8|&7k!#ktQgD;cWuFVgY<9$J~zz|H{|Z%UnRe&lVVxr$EA7f`G57bl5p-m3>@_VR#0SF=EVyKOJ63h>>bt;SI!C9SrD#PRI$Y12frf^t4k!C5FT58V)4nO4)v1DV5tq|4_V>_{GpN(~h^OXv@EMiShNB&%7hZ5F&XZ3*3P*KPl!73s-PEq#6p){swkS4l_hVs_YW7>@sh)DpiRHqewO8l!OR|xiaFxKV_UjK8e;t6X6_@3yy?W){;67$Qdi>n1rN8l8dC6axCiqa^6Is#?OG*`3NU}7L^I2k>m6$zWU0MJlrp?p#)Hv_|3q8j4E<ViO~2O`D?{EH+U^7j8&O6gJl5>*N|j#ZkZzjWo%pMtYpf<&L5y_<$yq>Yl#YZwou%C`w6qq7euLw|7b3nin7YMq|z4vPN@<(2IHN@RNJoYGKolN7x%)W>12hIrV81YO`6lKo))o-kb8mA_&C9MDQKdzxomcj&xDuYGVLqCqEAVt<66E&*YT=G{MnsYqa?)E@pt;fIH-5!zaNceQirg9O!c}u_97K**9@^s(eO)AZ(RX33i>2@uchW#G5s3a=V*MjuN+7N$HV$*Rq~fO6~!zCLn<a2xKF-H^fxV$n}%?qadJ4!x-gA$MEbr2ZkAsVC;B)X6kMRFSh;o+$tjfUWjOkqcsX8o_I#-0I2o9{0jEWCX8EW(abL=C6g**f_t}SEgP;h*j@eX|OpNxY2un(~1uw$4GU0!MWN?YC|F2rAE;QYwaVQ5hC8{s4cG~NrTce3~x<{m2nXnEORh-{P`0VWSoT}-oaYn-Y-e{ZvMG<S}DWjvr6q`X!>KUM=rXEndObRWsH}{28^#rT_Xx!A=XHg`AfYPsx2Milh+`Ogfe~;!%s9IWb4>{`0#HeLDKjrJU(C}XO_k*Hy>B)I7`k`U#pU{^zdmxwN%e(SbXKOP2Y0#Sewq;6yBSPdcijzjMY_^Ojd!vjvQ&0>6R)&)}pd+WAQ$u-FtkGmK&9K8h*y@!6Jc%^s2k@5mvfa|VoHt{N6=C+Z1|oE5T5W;#wmEEQdS@(qO+dpSA58dl%4{3$E8-@s2@w}chlZ{X7tX*_yT(_p95ygNFrwKF7qj;c(~&X4H|10OXeEW#s^N-+Zr_tG<4qONq_K~~Tt-ix^GJpP>)orqGG+4ya)84ac17-qd|~Yi2?;?W$YCgtF?3^z*ycAZe0))WNckj{O@%psG^<RUKI^QQUG>evjayNOI<Hz%!IT)@LGHseeiJrhcyVuvBECd|1gVRr{q`YtRT{m@T4NM*JhZZM4`UIX>EQiHKvRXBr%KzE@tf%hbCLNcTKpJ_J{?6@CoGc%S(z8>V_YN#v9R`q)m(9m16c*MlJ~zPYOcrM!D<U2v%^1vg8(Vz8Q2&t2VC|nCe^LQ=`>YNE-d(ufcgY<$pr;;Y&?k8Ja9BCj4#nN0NkcO9us9G0gN~G@JxjMzy`)jBabK6fM=Wttyox2WJ($pN;|4#HW4m!H4e_E(jsp)oj%sWeNwA`h_?py$ukNEmJDrav^gH2$J=3Sl%d-nWH}mNV2*AA|1n_^81(n+VwWeqtCfW9zLLnnnE$gDvwGaApQop*@cjMEV^jslV)V>@PJYPuf3b%>vMN<AfmjZ%K+W}spl>KqF;%iP8<rK>USEGz57aLp&5*umu~=M^`p~`_fjj%NtAf?acfyC`&ImP%NtfJ0R>kx+{#P_UK|sq$A+Ww3zO1^R$XeS3N3WV}nc_@49XC<1mHCVU#sFQ|>y<`02x~B`WDJfWv<v{s1bE|!AFZKRLBlvue!@Ir@_Na#nXbprm3`UsBhNN9b2AQ(`liy^O!TF}I0cGm36$j!-b`F?GBgUATT--qdFNpPFV*GLc~U$7qyjDH&UA2lJpFSBdYjCb9w8;?w1w?E89E(wS6o?S%9tAP{~5{f(z!3@g5dYmdA?8exLzbh1KxoW1T67?g|rnkn!T_<&7`7naI#1LE#)_8tz|?g?atStz!<QIey9z|p{t8U{aw75B>~A8WU3&_50#l#-Xbt=@?lAEXz6chM7@*%DEZl>3K9c25gGi$-Par*3bGP2hAdqooi{+|0o_PX2L(PGa}J#-Oh?)!U8^&4poToA(bZ>q^n^s<c#hn0G#Okm@W0j5djEhee`WZcUf)1fj)FC2_m0XuHOy~j>&*RgFIEBVPhbO5i}w`)u0SDwkbZ5nwASk~{}2Cp_;;w+<y&!v`w2>yG-MKF84Cnm{YGHojNlTANhSgddE~-bDHJM81>%>ZP;0q}AtLgU7g~=MC&_RMc^gjF@pg6|{tY+56Lj3?=$(+_^a7EVecWX%fVMfHJ<jv-i^r2eRkYdP?jLJ0u{@{k$ygh@39)`SH){n!Q6p<JAu4Efs}hyDxQiyVq~o|gpji!gzE4^!(6x7#h4svUi`{~Y$&<DT@+DR>sz#I94^xP1_amvG_<VfxV_o9GIE`mz5$MsFB6J;HY)z<-KtmLwP5<nT|KUL&<&7loxO_n&sBIZ4w^U<dARtQsT(Q+r?{C(IdrF}W(Iwz@9RL=Mj7JiO@O(wZb7ZYU=<{uQN83QM5LPfo(pDi3&f)Hqv09IFOpOyrU?WB)9MGVF0*o5Ru$oHy#L1mi*_0Cjf}rqlRKw?TZSdH34dBkneXoOq1qpG}c~-D{Uu%Wk8M-BuA5716(2*GN;J-F+G*$=3fqQm4nJVlUcws*Vc|A&@$k*+TCy+QYZpf_^M)F$Gx#j4K&qVZrs4K)RQ-0%dRfRZcA3iO19}h?u+9S=O!O(*-Smt^`YLKWRfl}~>9;fw?o>XR2V?ybjkvF39Q%(?wFap73ZK#wEhxNPp$61`S^9f2GIYYI<xbl+9!f1Mx5mtuv<}zAL<iN{0)c?nhtlfs5NX%8*h<+7e{^EsX1S`}DNdU^?K1=vcgk<fxqmeZLl$-*}Qm|kXBtPh^&AIZplXarQpK`V7J|$nr<xm<g@S&+mJ8Joo4bZzSc8e)nNd!acpW|-jg8|jRnQnR!_Nq#Xt4}HrPrJJL)yGkkt8&Ro0rM)o46|wl|Euundo1{_LrqL%xVrjmR}nKCn>(t_uUfF8G*PD-UE-5ty194`QmY0U1gTlQI+O(Bj0&p%hiiimlzS1%dpybfX#gmnL}@kMV`JCYhk2PGHkaa|ML`Mxcv2aJdyBIr-#I;}7dB7rjPUaE2Q<k%J9J;MM$)cRufYvGE!na1P}w*8s$Z|Yv2JnNL{1x#nOp&sDmODhB1}M(2C;6e68{=XHlT^fM`95B-9>N7h}cryW*4i$>Y`iN2Z=b4dI)w&sl<`x#N^N{r6o1S^TFsi5|15(DIW~xJ^~L@2q@b;ak%Jeg&@J=0UU5b)`(cr1d?t3HFKxg&frtsq)|1<M`?3|Z}EI7f^&F{!A8w6_n`jI3A-TAstnb0Dtt0wVv0)cip+UNsfVO(_~)rCGa0-X+#p5>rpCv&(a(NEes0fIM%HhI#1DDLC@gA^ybj3quu3L{jWTu1xa*~;99anUoMG`LWl)%*3>ZytF0=`b3V4LJYw!K`-;g~TIB6mLGFx5c!3Hl<Jw$-yiD-(G&EO<=Px~Sn8*U*D5pu^8SYWUT`3Wpc2onwa5k0m;=EgiqK`7IsOA+Jfn+~`zz9WF9HVP*|T`a-_hHGcAQC=3>nAygc>j1ly%lW}Yaj#;B5@Xw4d0{qAke)8M&+Oc;tF|Ve?WfDFCX~vKI^vqc=#(=d^(1>Hli8yAr_;TLBagg?zsh#`$F%Nk?<SRYxg~bD>|Jy$_-}i@gtCJO$73_Hh_y*6qrh#WUgq*&bKKg8qhe%EB#|%^R0|F}@UBQ7_$PovC{gDz5!qNMeGI9r0~u=vk@HboF&0jyNJgQP34<W7t%QlVP#h}GW*krX+y(!X$uFCj*sAS}Dj{HHd5MVhV;$c^sgF8r4F)rwO33TF(|jnlBsH2mx+6>-XaAI_PI%9q$Nr4SQJ@b$C@xee7=Hh_Nnrjr9VyTRU<g%=vJ*9eaE83CZE917e;Nx+_mz4_*P?~cK~3$*p}oU323_tY9wW&D>F*_o!1TpOol2IaV_&%ZOo?zoUA6-udY9`Vnt=vG3}Nh?D*NX}lu#F7i~)q*mRUx>=bpi}{+2FIwocOB>bLm{rO2?<e|*Zmn@WLgGv6AJ{FeXfWU*WC4tQq@@GxqC0FoU_X7N;bfLn6ZM*`}Tu!{??B9ju@4QC1rf_^{X7t`X<PCcTm-_Fe)?d#xd(@rZyo}&CVkHl*#vVqDR%+Zdp<S*=kcF`eG6Gmz*7C%yco;?V3&moWi6K({D$jmeReqAVhsH&SB#0?2I;fml{DUq#Aw@_{JW%JNFJ2Eoynq#d2-n(8ucqzf)kfMz?uwofH4V-vtkEv=%@wqz?rv$Z!;JN%my(@mCjg1v9q%NPuLk!~>6QQ9`C}MG`iQD)&hpR8SGUZoZIX{ZThHNh=j{UNF>%~E6fqVQ%$n%Fw(dyg|9?3+Q?Ih8?TIs=<+=kjx8(^k24rQO7f0zB-NL?}yh$hJOlVZ^Ala=DL#2)3YPx<}7a?_Hv^CHTuxG640@`Y4!^aJ}*hYPb2por|IZ0$25Bc@t9`ldT$$9KGC`5N_mG}DTNzgKF&Rf9)ok_#t?M;lbR`g+b^LJVx55tX;>yG>&WAjr|KJcfkI1fm2UkIUJDJ*bt$-N}-+mZ7#HTbMeB4Kys4>*(+avHiDOXx9;k+S;Q!+OE&Y9O`L=z}Dh(iO3KKcPW~RiG=L&R4|VESWP+|a$ki~8jAhghZACoOsC_vQ1OnbnTtK5w3L|Z{Os-H(sa*!4ZEQig+cj@)pe3R-?(A_dn27laMVWy+reja%Au<QR|GEA;4S|q(j{cdzl3rwiudk*;rpfH=Yq<9v>Sf~REb`bE@HS0>H?3WYd}tfeg!Q+atUJsh~tE%+AaBEJ=nM^AgAG(2cD`uzx8&!fia+io9t_xW&%G0TE52dClE?64!;69uF6mwo|LY(s4|*g4KXNL<B1L1Qrd)?)A8EHvlh#6=!#a_Y}Yk54_$@>#ivw)x8xo-h$5$Wce7pGuR-fis$3OHW25@C9z%#x;csi~tbgiLQiHe3jpg!BzvV{WRCMLs0DOHU7SCF&Q$tOlh(^g~hQ_og0^{Ukf(ih3ZY<zXO}Tt7%qnWbLtL~VB-$ekQu4<IHk?1mWVaX!(2tEIwO~#7YjKzj(lT;bM_3W`M5PA5>cxN-%HPyS`@w)iApi9MXFLspG=U!iX;JG6#1XB)PkdLZg{+DAzxiT@2;4%iVubTJCZ>A4g0tZWj3w1<mTZ#Q9Cc}byUlMmIq4`aMc26vcjnAzH`$QuKbZET+Y#D=rhqIQj)jA34U0J*<4v7qoN)X2ryFFtbxA)BsA^uNycm_s(1zO9jGYz=#~7hilMnHy1e!d2eLyN|l2TQ8HNM#O|1faN5^qnMyZ;(<V9RG8_(O@PTP{vJ0t3c^=-gp%k@2l$ZB$6N$pxi!U}q(<V`hUW{&5LEBH8)~NZX)R0U5K9CCHFrS{A)GbF9>E;ip*C#b5Zc2#01?lIvpxg(P{sH2`%I)We_7UPP1SR}zUAExW@_L~hi{u%F?a@DqeYq%ak<pqb@V*jj{l<Z&W5Nzw~3vTW?k;q2H>g)c<4_8hFz5}^KFWNXTpL6<KA-06iUA?37h@@|LJ%|L2|Q2#dB02aC$8RzpI6PcbHIPG9Prb}%5cy3$3ip0E}y>Qx=0l~rv<p)fMJS^t;9-GM@3btZ>CCtC)BBDro*h%%;Vt4FSX^Gwwzdo632GEZsaDwLb_O8oHLp^yu&-+x7v*(BP{cCw}&tVRHP~%y@T+CdAb_9A@^*vGWZpP`%z&G$**^JMzsEB+aXwdZvK*wG7dCu~AypOQgZnT7?8RBS$px3rJVvGiBP$E=%98&}SF-at%lv1W7Q%WLt+S`aib~6LdXPl1)o&)s*v;!Q@M#bTDq$WK{!mt-h!ByBm!iy4`Gb!2SfFXm0gunE!pqQYLkg&L{#{`rUhA<U2DEY@)B|X}ZEAP!_OXlG7WLLG@*qXH(lC5Y}*8t{1_x@_-D{Y%JJ<4`ZyW69)F34ZqHAOnN(HhSftS(ANyDP>SsU%TR8rD%w*QV0J9Zn-6qgpz?svS+Et3<ULB1DLaRacd0lWsv*v7D}ks28L+aiPHVszO-}K~W*3Av0=yR>o>qNtK1cte2AWr#I7T8;P8|3}%D_!kUgFJ4|9+VQ*EJMr2ImTU%GP+Qw^~kUCplnMYsE3RTU1I6Qpn#svm}9Gqw3pK~70Mkd1%DVE-v&*?T~L3bCXj#Rh~Qyp<0R7Qpk4erLqhP1JGdbhEOlt{;Zo*dmZr*NlR4{7*5c_Vz<(zoWDTF_nYA*Cr!`23@-Nb`Js>MRJUqwT>|N5@vmr(RxJoQudH2~}#ScCe$>=&H?a`}%ui`C80q6dTIfkisdyon#v0qtH3+W*GUYoARTJ&^5ys-_iM?bH|t7BHz?GQRPtIG&PNgWs}_<z3F9B!+y<=PKQx4-S?)ye{UM4%Vl>t>13Y0^r?K_J~1>uebSxolo84pndt<E4My_Y>3{RwNF~Sk{$G^s3+2b>&!N0rOlUSXT!xD5iGV~z8t^^#($&etT~Hh6CXI{_V;&xy4t!#ib4W4mIJw&;jgM}4jspvi35Okt_M%oo+c-QLG@DRFMurI+8@m^nMprCY$SPnY+y+P*)mlk7YSnBmPyj(v;o&%`08uH8;;B41A<}N@wW)B8$f)b7+P}W0SMN#d{oKr=JtjZ}broL`5+XF(tWCNs!zW|&XLUZ^|3b)f!o`{?7rf8khdAhiQ-=7Tzvywp@x6Bhp+r0W$RA=p{~to?+A*x0%!uQ3OHq_>qzW0}#~Gu)eh<dSljG$%lG#t`6!usCchF~ZyK5ft|3W!ul>F2qOK#Xd<uYu_?_mijWKy}`boz_?Fuus`v15Bvk3VCi3}NIKr)&-}ZTQyVd~+E-fAGa8W0X&4yT|ut=eX&9Z|T2GyFdDDpZ+4x_hid{l9p^TDZ4rTyLT8Lefg2&d-B`e>5LwC(n%k}$PYSP$R3|;f4y?P^lqO~azCdmA8mgVG6$W%OqsHqkiz-wVmEvoCoj8{axO~=pJ@H%ln^qEFMDPnQSIpg6m(uF_(`;18dCIh=`1DhDb@uIQp3O%5BNehdyH)uoeoDsr_|`SG<_;;lL$xEagKr$*)VTYr(mbHi#oELkBAJCk?7*0{UXF-U+u%bclW8iDW~d9%4swaK3t}XNdz8{4nTPdQwY-t%^6n*NI-#L0TYZyOL&ieO7PgxwN0%Xjx=KN<WOi@)c#Yp1S3!ZfF3cm_NLXa7O{$gE#)Lgc#k!g^nt{IYLe|<m|BMqXD~I<={l@_5?5S@)HXB@k=+T?G!-621`8JwBL&DLgtF%st<gpnHn_0C1qx-U4H_&e^Hnuf3FmXkwrO>lbSfq$S4pR&Q!OPQOscEnql03y)ur<9_RkPLN%^%;IPpX8_qw%(6t3(GvZqFAgTMTZRU6Rf6lOrV`?ctl#@6KIi21854^Ou2I4M7hy(V8~&<{#0wUr{2k@;grN~Lb4)(;T1g4kdrCvnW|Rb}Az)hrORwTO(}g*>@^v<`}Ulyzc`3C2Q`kf0S510E1Uqecoq?PyQ19vg`XtY8vAdlWW{5joL-3r0K~8IZsQ9cZ&>9Zmoa4y6=KJY=AO1&D|U=%a*#!DN~d4hIts3Ya3`m=F(6Ceut{(0piM2#A6U%^AW0`VSM$2qJt;-zLP_$e4tHPB0)IfP{efcrqav4+sYaOb67#V7x~~I3S)54alSf^RcnO@!5C~rDxOe{y#7x93YtsaYjI!j|s?!gAqb;!r2hvWGqfTj$2|Bg!%Z52N?)qZ#Y2oqu>DfXs8b+H|+{`LJHo*#MC}WOcN8;^qh-KEtpWi07>-Wr-^;+^p5KzV21p9n!x06_r>Zt7NZAxf~yliyt(^C&fRkv#(f-*CP^AldfrR9$BmFBPe_HZa#<jm+yBzZJJT0GX_OIlOfnnNYbJX*8ZP{ua!T0E&JwcxZKjdoM(1uA>BQ)Z4A(t6tZXj2@roIDKWfHas#neruu~ml+}TpQK%UOgCS^mnWz(85DWU(>vRS4V+*E6NU)6&{)1o9fGK6tDx1s$+VK41qd~zm&DFhUNu%-9pX87=@!+rVFrH?VnT?&@`$(nY1NC%#(@ZOvxZ0Px9v{^#8T3fv!93Y@%cBU=>CuRDae|}%nQ~}s5H7YW{gct}WGYF5lcjG(#00gpGI!FJFu%VB9BzD>fOgo=Xl<9-^HK8(iQrn>5I^5dJzVEF@DbL-an~k<Z^U2WSmnZK-UT?-sq@Qghzn34fd&{L%Ze#o2a9^w)D5e2S7gL7m!!%7EsAaewd%r`njn@^gCgU&N>CzoP39^(LXC*g&C)voSvBdf82HW{uMz%A;P-oe;ty-#4?Quo<3)fb&5p8TTlMf9OW?NQ;3AJr9c%G3m8Rll`DRds;L-qzG?e?}SJ+2><2!#%L?)2I?5=A}k*IDgUOVzlBs3DfK(sI{TNn{5r)x=$FuIh<oX{)+06$XDW*0nHxTamAA=qe|TuNj@iq%n3<QaQ|{i!6a8>+V+VyDB1e(_raRt1@bBae23LA|M$Jv1=WZCRfi=v#QoWHTGH++YeQhKv=`T8fy*&iXAHrGl|H+FiuRi#Jvdub%d5;*J{hIpG)?h)FqEiO6R=~+s-F-Vr=)(xtwp=v72q%mw%^wq}<{!oEs%2!r6}MPxzpelizzOSNaIufuy#r1DbyN+c>*_az;x3Ue8QK+Ug`8Rf|lUWvzc>%T$=zMoAe{sPfc8D>)Qu-yv!1ZmreCLb_7!$4+bepEZ;oG9Dgk+eI}YO;x(6b@yU3vi1Qr(1Pk{C8~mI*M_N5-S5^a%cs88d@z0KYy@|wrC$41tD3h~H4H;)Pp{eGx|X)*PaoH5xqbM^7}kR?LaSAurPH&yRIK{ghfb<|K`dnf)oLqNv98JieU^{%qw!e#ylcf&9_vpu989Kz8F^-`Vzs1NO7_XPA7Oh-!zg)>1FGtKX|Zrrs*?3|R&!O2jA~iX)=HF>bz!z)Fb8rO2&7uv1p<Lw>$u9QFpJkp^%lN`>7_i&jNxlyRfDOr$iX8Ogr|*Gw3O58lB^Dtim_jHuzV0z7t6CBAB%NF+X*$3428i)D?NRTb)=6u)ehHdNAI=iwW>aKr>tgFR}x1hJ$)dR2-IxwSk)!f5MN!MD&1vy)vB2C99d(1Z+4|tX?APdNDbsbR%*-fXuLO_>4Yr(IsN$Nq|MSJrT^4>`eeEt%qU|s_ro|RrIBApX4n$(#dp8-lNCGxM{tY3Jj07apO9a|pHF=J2rc~L)P(xwSXt5XAv@1v8qZ!;hHIbdKI^F?Ps3D@4Ch8X8CBg8$z_aEwq!b+MOAu$2_}5-wW&k;J{`+BIb1w!n0(`eQ%3(NO|Z~uY}s%=8C^?exR7>?Ej^Ch@}qmOYqnL|IiW8#?F6P=Q__w^QX4^jExDbx!*(Ik{xXHG|IK~yNf(XyHP`ikoxA#vHQ3m71KPLymCy$oOcXjy6UBy$2Z@P;iG%f|Hv7GfcI^Y2*ntHs-mRUSd?x9WkxkE+$69HRTJ7fqhYz(uf*)&uwv5Dt2QNUu2O}G}I@NWER>Q;s6)e?3Ntp)hjoPW%YA&j$u%LKT0+Ry{fCvbIBtf6T01fbp6@VZSDI^FLcoY^NfPe_nJs^P(L=b@x9#COH4^V*&#2{91#l!+E00WDHT^PtV5Q>DBtuzwVj#iUsP$u((ZBbeyA(1dTX&!h$X&ss?i`bk@9NFk3bhYMTJ*I?&C?H5cgn%d|pauekbVxuzT-%guM<Edzt=+SG(Qb8RjbPU$VUzJT!sCSe?c6*kPv#wsB){0(^}BMgsPM5xm7=0T!-lUPK3py|Y^b={_uPWR3b&Bjvau@bsv)Xt@_*fQqEwm9TR$F&c4gfuQeU^%)1y<P9^J)=rq`HMH=Q>n^t9IgG<x*rj^`aGo@o?C8vyyx)#zq~Q98K!hf%Ht{)Ud*{lAnh^Hc6~w;y5KNtwQ;-Oc8zY0=puY-Sf*XQ_(@cWM9=hUv0!J}>Qyl#-?N;Ob@e5A=9}ytZ`4ll`S1FOgEfxK8?XZb^A5$7U!=7#po<q&{E2+56mjZ@QGHKj!Vv)apt8h8>XN>4iSMP(V6@G1=JIT(W9KyB%=lczxbOC-L??F#y~2%^-xvM{TmN4M^h{!3`bKQN*CLIye%I`ZTQ{Yw!K05gF4_C);%9$lDJ$%Fl=fx50y2sa4Cnrcmmd1;-GfeVo)@Ths`X2q2i!VwE~kj~BC@-Bw4HG)-7_VQ8?~-+Z}s>Sj7z#)@!MQ_FW)ll`F#TavI4)pd@_Xqhy9E?EaGl5=0aX!`yfwdg%4$|h*4h4K_krfLi2^U+jSN3GhWuk474>ZQYocQQtQ<&<$Ua|V*UbR+Y7zFpT18(_#FQGvrn!-R#C9*0gPi_pj-BKEUyv&NhCTQCZvj!2WVU~Q_6LU~CdHIiDJb<uon2#j6yZ5`_M+C96DBu&%nj|)b#UF@^F9Zowt2rX(|%$U_CY<4)Mk?EnK+q`dy^8dXn?K<w97O8Cq)+oDczN@TRN&gti7Rx)wUUxf8eHhx04>Q^<#3qkFkBffP*<zs<j9N2kImkX$ttRTrMz3PHa&cQ9Lv=$}2%}-V$|}iDO0p?;x?~4Co#|;Xk~Mn$(Wb1CF`ZyBuz~~tKtyq|B#?xp!Y-0ZoUSntQ|qo*#c3E1!_Zib1IaCCT^09KWuuO7CdH3WK7|jyDg7~=4<An0E$Msa$&h(@pBu*Y%BY|X4)hogtHDK7r>V7*lWL){!tA2^Y_l{=<xm^eB9`q3lzA$T2TIevU6GJZgZm2|lvr#mTJ5bv4lrc0YN#Z*=(QRF005u?lRy9*9u$fs;&3z^&5|rm^#KIp$kU6@1k_L|8dR|$1vAnpgFt}+0T=-WNdTYfD)r|$CbBb2=ot$gpK4MS1c)l^w4apKfTt_^Ni)-@EIA~PXCNC=S-5gE6DkMld60tBnbx`(+zt08%yvW80F+qiNkKq?_9yu_a9&JnbYC$=0Clw^0{p`!uP}|FT7%z9fqsU;I5+HVZTXuPcK7xO_*netQtnYu<99F~$yC5QgzO38Z3;H7%Q_J}I|2_;vlbOzf`um0xS4J^)P~5*INNuZ4l7D9S;TIC6(z5@9G`F8Gj?ip25yL?Jw!5<#+$mzB1<}>_YxRUmV^lHe89L78Et-DMgu&MQ}SP<X7L-d=sj>;0Z8FkRkQ#P>Pp=Fxbu0PQ4KW(CWPaXEN7j0Va1R}1nz-{MBjRvgQhST#V}GLZ5;u2;EY>n+mz|#z^ZJApbG$tJH49Z7~rGbi^a<W7!&Bss<;_pk~NXbMX3P*zLa1vn1;e$tq~Sz+Zs_+d68|YGWF-lBv$9S;4K}Pfl>)+we=KAA-~#$LH$!5P8*#?Ri;TRY+=SkUeLACgA1oo#9LvNBmiZ`MxF;_$b%nOX85O7lVMPPMld7jQr}0EE8gUR`%s-Bv#_!ntDSt=WbayZYle03DUz*haIaf=6dM*qlZ+YzW^(K9>BTPtAgmwJv3_4_Ma-;KT<B!zo*@1Ci{W;tb8G<AE8y#K$hI*8X2fAem8IS;<J&3YI9OUH#&}8rn$7kPfMIX3fR={gg6iu1cleM|^>;-`Yve`e4PvjP7uWJ{F$2+TB$1T^y-FL#c<4TRgU-pXv^W;6;)#1S=g76E{Hme+7~K;9{PsXE<(GH>I%JNUCa{#jK*LAoE7Zpd%S9uyWbb?|jjK=<u6cm-yV!BXKO5vk3^|WRj&ZogGkX2~=rk=bsm~H|1y3Gsm%<_u__;FayMb*;x?62_h1_~^^x9lgkKxu~Fl`JZJz8#f6Gi6NMZM(FO5w|dP@tIp=Ba@uGxa9X9~2`DM*q0{$@F8?5hI30agP5FU^1+;&2}1$^3<Q}hzBA9uu1I5iL*DcoZLaY05b#=2?17sOGr>H@w*>T1xA3l8rSzZce4w|!V+V^AC#$)dQSI9I=p%#l6XGzcs0$?aCm9igw7_1E`y!=Mv~vzVjSu>+F&D^id3l;1h;}s??~{G?S%M;%xHU*;T7(IC`<D29gHcj-6v!~jxB9%#tH!qW!I_V%!#nP@R#UidYu}0kM$hvlBQ&ra{xsF(?CtDPh4XjghxpCW&C~C+;xY*B@c^;XcrLLU@U(x>~t_pzcLIRsbEARDsSCjPE3nc*eAZYhqUoLE6zB;G{=vqD9h<<piYFY)4)<JxaCHQ_GH4B;nN^<bVHrxG{}J{Q2?ZgA1A*+TpgOoUsyLbO<iG)w+q{^ESV7$feRn{rgcfV-by>e8^@n({TzscEv7q?+?ALMTl_=|tzzu;hG7{#!9@H&F(V)%wdnT0+~B>DJ>uFRDF?Pb$80&bfJ_iQ^o$^k8+H<u6vkyixEpO2L<))&>i_GB-Ia>QeFV<eK%Pv*cqTC}RLvnpZ-|#)ra?az>?nnkd0d){qV70b$IT#y^b044bZqEO>%?N2XgABsVlsU^lyC@ek7R299wk30Iw5un1ZL;^qwcq`q=p_3-ici+OSAxS*rg@C*9y$7^{Cr`R6O}|$%`qO&r{OeBtWoL&(n>yNsNw;u@RO^q1(UvtNQW*l`9|PjU;EyYi&}R8)0niWb~@vj4EQLxtj@KivpoPNNL?gAeblki@vX?TWTWV)1h0P*0ioBa^Xp@2U0niJ4#`b33#C<pM5nqv2jTrWc<ToFAp&wliFzm0x}73vvibRm3;@*-R(bXD5;P*BH&Me@g$NGeEW{;aRnCYqrFW1!Beggc!LDXjDGCnI1uXdd%DNMhTkc*K`&#gWc_8J&#$_(rmP$fwi(x0_tZr#3@+FMwmk5KMv=%Be#&A3uMS<`vF2TcM2y=dov4NW7W#Emr?t?W$;#r19C#=i^Wyxyl`)u)Ew=bDm;<ecC~9<46%zcck-9LPaM?w&vH*qRNk5oGPs15)+GW(B%rGVL?dS)kCt#{crV96#Xg-$d3X`$6do1EB!Af&M5W&cWOeM}TDiF}kMHZ<fQ1_uq<QxOCV`LZ)txvp7BNq3CG(V<)Dh;Q)4iER~a>P)-<dKpuOe0{RrO*0Xc#K-COW~0zu_blpSK>?xB<9$}z7p~<3?%jW*A;LtrKg5W$?3!?yAo9Aq!yw`3`$cs$d)z(280K(>{JDDhF;0v3+7_}e2bgD*%_jLW8*3wtUb^hChTt_^@QjQ_ynKTlT>oNwU6O}=jdctG$yT$=RajVDppFlB4xkyUp7WQni@wJho4cN!v&so_<tLG3vMcfL@pc(*!YGdXk%~VO#D@KM~kg&%(ayOUDM+J6jW%wqpE5DpL~2d@ChEpeb3iq2Mi^cucwAs?PgN<d=OM*#enDx>Nd&O4zr<_BS!$=J#SYMk=u@3PZp}O&ihvbs1>@m=CsQr4^D*GUmmZ>J*aeyr0i&NO4{PZ9E}V^K3qd`8N)C~g4Ux%eabKhjuMeF)f?_>^(-vDJe6yf{ExE0#T)Doz&z|BTQ0rIErk&j>XV@4F^|$x>-5keuU;f|4WZheXc!6(ReXQmFqQMfa+k2ef7`D$kbLf1|FJSFL-t1>o6MDTM`Nf&jOXcPA4QukRNmCBWxhnhobRKt`Lb-0uXcy^*t~KutXGO@6mN=e`!vEA#_Y#SGeS-hC7o)D;|*t1me0fQ%*0Q@y?#;dR^T%LYpglA{tu3^>HWDn0BaGI*(ta-+eM)M*Y#_SPz35~aUPY*vIhv|uN;Z{=Y0)1174GuQ>!Um#Sjr6$!;LPy{aRZgH9VQDdD{uIObSJ&B!Gxy>>cO7D%Hw1@>wj3tXmwN>4(pef2a~MQ~>I<Za0?`wTcBy(Y=xi1E2D71SmMAd!ioCRc5<enB=<6_kfhJ<>NfhBeoUH(I6(S`B&P2+t+mP$Qi0r$XSgpiHs$t};@+CLH3F9BPrBXAgN$&@sAZG#$;bi%Tiq+^eLU4deMpm&z83N?GL47aBjqjYJH@Dw+rka1OT-nIt$DPGxaPOu?6~my+=)IL*+Ho@Eh)Lq%!)9Al&?f2l?tN)c9C=C^((nXVdMeIv<x)p3s;2k$ARQFxkN&o+slw<;-mQ=;`LWujF68f41Sxuw5()#AGi{83_S{eFO#Sy{;+1g_A3SyxvrQY-m@S+QW7s8rRW@Nv;EgM)yF6<Zkd(?sd;4k+ggslr+ZoC%sQ<nr`XI1fy+4hmKJ_4tHhX39b9E)yJRpw$zfH*_rJKtk;iGyW2TTx}DcjY@jct0*P=Z4-^Flq*PqGn8I{^-017Q+s%{jT{(-?d|i)TcZvU-pf9sIl3Z85}qQvD5Ita@xUge5{E84<S0$9{TYNxz~d(_3W3}qY*NhW8aSdb;29+KBB;>7`Avw)fs@Ti_5&akVml<%2naSFcs7)>VvbS3B%#rhN^^pP3ASnxaUmC-k(?<P6)(TfA@I}!`dz*h=X_^G2r<FDAl2D-NhQn#+@qr&V*l|GiT8yAb&=lAr-mRl64*z+g;_2SS7+a#N`(wM5{w--G(91(r7)J{E@4mU&w{r2fl)1moYz3}vK_n5;e<417#c?m_tqa(X%SaT0;Wc+_^D4i*F0aGl9Qj*$clJqm`tT0P*@eVX+ldgt8V;pl2o%Ggd3MPYV|zFK)N0gtdwk)Jr@BYp|K`|(AjLJ%M~&@R81Dv1!zB?!ovu^d1IJ2YfuAaO?dG86<g*9oGVOs%R5LkU4=F8bl+#r>Cupn&{5PIbqZ6q>0(J~1*0{E9@3g2mKs-a(Jt?H4<&hc$5%+k#4$qtz<Lb%Hfr3xI~ubDH4Cy=2`M8JK*8$eBWm?F0@8u8qvc;RXk3TQtGSXh^Yuw~i)}qT1yh-V)gdDoH82w9C7tTI0cl@%EA}v}E7S*c>`YvivvdLSWBO2#my=#_?k`VkwBm&{&-mQ)G_NpQMcW=-$TW{`+~vEL=9!?}hXm2(B-1k3ekYzb>0@ld*BhQaZWPiEct5@|Vt_COr+kFn^q26_ro}Dm|K$@<k4F-Am$8l|EPeTT>!1|pvlW=CNrpV~*B6}3!}+*f%y5LZ{e39^fI8DbbCKnV%CwhgCJziyZb;Nwx>BWAj8eR!U@qR*=SE=`w@WC68z9A<@{8jb?>drM7qk@iUAIvdw0W73XR$`5MtR(s+*w8VoE~j_X4+$1he%Tw%M5$?812jbXNYDOkig{*Ly25jcBh6$Vt9PASWBQhYB`Q?^0@*0aMMCGZ{E{|^7>@6@J7P<i7IH}Db&R$H8jCJp41dcT<N5yoaH%)lcWz&`@kuEFfFA<1j>j;uHp1~S4uZz_iyr|-crHIgHym61+aoUfhYr~Td^5Q!Vd}^@dWkK)Eci1?(hC`uJc$ujWGEu4JfSUdGf@>w{IzGaHT>a#KhC{O@va{;Tll*fg_?iNY_-7dWfil9BJ5wE27SAEF4Kyb0hV(gYr=8kKX8fUPTiR&2+a5#Mea`rtOk4om^v4Y2-R-KHW%<QeWsW&4g#3(}bR`t9^ePi`TCY{Y&44)eZ%rlC5rK?gY_q|0pncs72g}G5#ne<id2tTpt3m@)d&Uq|jPeHf5*UR2QH`u~Dc;d^Wx=(s=X*0g*n7ZdDs2X#QR6R2{we1i}InyKkzGK_wdq0{0?~|0(5cT=Ba2Af%APPB+O<tUgKz5r<gl2Zckq`=4xZJBhk@Vt&?*%(d_dK!Hh8$x2%HSrrfyq>`x&ww)Cz?z>ZRhMlsOs*tqg;}44uE4m_CRRoq@Vv^k@@Q-$?jPUy=o)<R7>0D$~F|Cwj>rco}{_zZz&&!4Bkladi$>L3!&9lKQNE`;jXMFh2l5kt>PWhiy&H&kKoJ5*c|E74AdwaU)UIImdfBIgYXRAt3#ui?zc>+%vqnt#D*V3E-r@#Yep;XN#ztEDik#?OcI2Fz@Eyml1xENGRa{V$>SNcP2lXz#JF|nRNZ>>8U%CJua=gt<T@6byNauqTiab66B(pXtYd}ND)8E0({cn#yhQ#E^&{}duTBp9m-Bs6bt5mjrUC~t+qC{Yz@!yO9;D{2xNlx)gA?M_ez{6c#u=h)qh6|Cy02yy5B)}5_@mEwWb6(Ea+bFPPEA+EF)wG9#ggBsCRgzf!2e-am8IH<#8BHmP&7s}mhO9>@sNu_pVvKvjDOsQ<Rj&KhdqqD}JLN3}+2UxPl$MS6%NoEi{4j4#2kGgrHKm+Ch0x3edm0=%x;ymhlux4ZPKc^`|kUTXMfmKM<@>NkzU@pZ5I?-bz%mX$A6Hi95K}$le9il{z-B<Ifo81ZBG4y&h4An&{cZ<aM{L12GZ*}N7yWQRz?keWc<LZHsN+aM+F=K0s{6NnlOD0x*42RZ2Yv|ckZ)eWzd;M1P6M%q<@oG~FSpC;;cu;E;<JsBzR!}Ahk=chCz|bwcDQNJ}*Nha~aZ_hPOgC<|feV5_%D^$cJE3Hl;p^2|YOqlK$vEQDiTS~|pxUpzAnNlK%o?GXLCf6DFv(IpVyn3<n2nbrFmA$WL<du|#hjF&DsM-(H!oq={sV>pVmC<`&eIx_?+L+EZB}EAOHr^)0D~>?ToT)CuN+N~^^F5{9dk6}ccH_;CGx?lP4clJ1T(JmC~fzo>+alqxrHLO!|rM)D|lHUv*CKvVF?$Zov|RWmi~Nx&19!xEH@&e*7qT8I!;F}^^ot9WI9Cr=ppgW8;>74g}olV+NsE7;kW~SoIjKgG;cnRdCbfoWvP5**3GK?!qWM~3fr@ef@yEOxFAIL<+F8fR498pKO3l1kR+TcIJV4<8zZxS2$_Zzx?33b#?+|~OrK}mmAXO~8>$chzq2^6dJ!PBBY3cZ7>bZQ)%4nwA@OE@qtvqVn=F+DgQ5{f;;e&2Z(383jhP9}#$YnWCnzo_uxzr;rys0QW&;d(2w@%QdYRQCVS0l72!^+d5JU!Y)c1V{lqeWru;@J<2(;nvAi|uGZ={@&w6(T|v=6K#yHCN_5?D<SN5v=Hi;^^ANtSH}$Tb?cA*iS4xejKOuDD8|et88l0I5aZES?oWkVz~eIJ2#X+qo(3)VfnC(V&L$W$TSh0ZUqruO$zNsBGXNl_mDy)~inxTFB*d8NEAVD)#3)ur;Ne({U3Pls|B^_W`8<`%Sw7U~P^!Ja4Y#=d<Ga9C7uX4>}?=q95nf*37A5O=r3Sft8Dk-Qb{b2SC{d{zWIb4+(aCSUbOmY7fN4ttJ(c%gezLEpo}3j!?GT-Yfnd*SYE!3qwh^H<vP>hjLOK<D|eU1t$sDr<G;Ah&RxOK73%b(f|0!NIaRGh3AM27?idcb38;zE*?h0iNQM4;r*lUL;NC;g_UIY+b9)^EZv7x!LZ$qh`or=Xo84JTeg9uge4|I<9~%&3Sb-5z!A4Za_pL_4v1YPjveH}s%M7k9-p2c0SYi>Ro_-;hv|-@rS1$vDu&YczLuotf$Cg#3GoVLbRp{m(_J(xj<tw;wZ_7Ak-jweCp!Nl&}2W>hU!jGWhm|yBP9eR35G^JzKBv{B@0>4{1o-X34weO-eW!c32bHCAfOaCVuB0KQBVGx<|m`L;PeqrX*S?T2H2K05(Hr@jVldx3zllYgFTusjQx&34z^fhI34P?f81nT$+kO(+&Y}pqD~qn`I(^_l7JMG09|-eYuS?QsYekk_^Tjhy!m1dF$)_X$VJ>tqzIC^kE{i_J2Ku74l4Lor7prUzC^7zK91P>%17jV=iz?vtL+Hke%jPPeTSs!Xo8_&7sEcCk%|7Qo;e)v*G-h2xQ|--+Er%9%%WK(Dj78BXD5&0RaO-eS6L->Un7|1<$)+UQ@YCMWs-3#tO$;4;Kwvmw2J3i*?9xy{)3yu<9g0<Tx*L}#BJ9RbfG+`T=OBs9XNLnBE*n;gCH{`D|X~oK_U{IAw){I6*OZAG5M*kO>h@NykEFZYu?L>{W0l3Ny)PHtT*Zr2p)usY?bv}KZle90It2I{1XGbTQ$K_8t0p$U1mxKYv=bt#tv~XQqYqf?KqJ9q^6R;82ku*NWRO*NAsscjmlTT31`Iu#GaN*ZMCYSyaFPP)DYuej4?-0HCE>egd#VdQ$ihEz?Bb#zmfw7!?C+y0jZ+M{GYdbI3q~!_IU%uye-8Ft9&0sMA#_v1owO=GEe|an1;(4iMWp0=C<ZY^$;<oO6+(OrqRIYteA`p%A}X2Z>V#JM3KrY8B;G|J<amB`WNp?Vp@MtY-wM0^Y-JxC1A_{q65|ntc>aLCG?-(v%PE@d%l9xTtk)-dsituEWt&`ntb37T<B=&&Lk7oE+*Z$ZIz18{gsvcl>Evw4{KSiehB8%#nwZLP$o&N#;IG++?TI5O3$o_6I6yxp!{9g7&vM%%51gf;t;)^pqYtrU{t$;cMb83Z^R>xXJ>q;-wi@vFz0n{pW1109j&xEqPFQG<P1Kz+bTDsi4W*wb@p(1K88X98FET^;3&R`w@XI76KW-BLTylxLstsRyZ4n!1!7F{uHVWK>MbcHe1?B$Y#@_W>zJiMvQa6~P)6uRcIA8}EY5%DV{k86irCI*8%R_rm3rq6Ta<d|DVMS3T7`GSXnPz`$fM6K*8S#vi1xE#eMtydBeJ~?@w0j=uL}Y6p4~WdY<m~LU}r3lpa&XtUAzeYVD(wZJRGo74@+ocJ&#z(@tL8&qmyAQG)7U{LoTaSR*9Nc!2f%xx1^9hTpnk&E6#;8^#Xi(CruZuc@L*e0TnIBcTo9D01f)d?9{#vCT_<2BmUNNZkSqEjY@?k8n<kh2KsPz3|SN}WD+Z%nVHJcj!IX*n_Kt@_8}uD&3`U|N3yQ^$QGd&9^BHHP<@O|ZgSE7Pw_pVP@#$$!}8+%f=E9E%ulI?>At%O*M5tCqe?6>X1Hw451$pThALtc*@vR*sHQD?J!QErl$JSAu{StLzf(jb`F<jM8;?|=jj9@iWOjfON8xopah;o*N@-Ca=pyD32oy<V46x_0m=O_@>k#B7*)AEdRlD;W*%B%k5bdA8KoTr-A<)RkGy@^!6iZWLd_6j1wSE(-&Weud*m6OWUvbHMVi*M?&~mLm79w#+3nTqY>apu%gdw_D8^8n4OV5Im4-j~belU@*xP<jvAuoluK{2mdW)p)}fy<j!!6%b|-Au9Noqy#YNZXwWcVVMyY3yLu46FC25O$TYDDsquHqe9$Mq_pk7EQtV-E>qmfW`@J62hZf&|r>f7IsPU1`;mCZcbwtlvquYUus||IJ4vk)5`t0Kk@b^w;zj9G6htt{rF43A<io0X3~b%u*3`AvrB%Yfndr<zRa!)OWycnyPU1)5ouRdL8b;GGcC3$l4Mi>IaY{56%EqoK|mgh!jfUfqN+D#vW{hbTQ#T{gV01h9(9YN8t2oS)7wI7`FNW_of&1JeNsv0Z8m9p8<Tc)5~t2DHLlw+W|hPs<l+goibk%PJd6P1JVj=p?HK-e8Qd@Nw_qL&!4DTaTukbkFeW4{tQ2)0FMvX;1_VvXx`qs`KGE|i>R{uqLMpnt$hHOA@(St+;3MTq%)N!Y1VBkYlB6VT6TBuf-0+~m`pffeC@@&cvz0yY5>{Ft;^F=Y^g#8qEiJ8YrdAQ>asvSk2SFnE<!rF_wyYM?eoTgW;|ba7>ITV3`g55SL&K_lO=%Dl5wb9vEj+E?TnVjguEw-{^Tr0R>^ynEg!jv$jkLh*;ElT?c2JQPH#973z`!4n(gOtY1~X2>iT9!WWoYpco*N;4+#vNh$G_-YaY9VbeOQ2AWaU@0zof@7su=PFdyz#83LxBz<erFO-vsv&yr|`5q6E3_|E{gjJy~X&JYgfTl;@8i)fcc9n1^YeaY_C7#6^P3DcMby;W}bS!Q<ltp*7_VWJ|K-1-Lrr9F~|ggJm#|qR6+Eh-};%O;E=jr){;A#7Rz-BdF@vjT!fRcQonb1gpoFWjF~o_RgsuRZmIH@JV*EJyvp{#>59S{cI^oW2K0lb#v5%D&G)sbkbKD^C0T&j=)1@ex-JqgfE*Nih&mBu|Vk~75}3G6fk8$!HIVm@A1egSf^tu>NQuPgt$ev4T2(SPPhLbTx>j!nL>7EB-Quc0sq-Ap%RnJ>T~!Qg_(NN)_B-xlh}3eIE{VO2-6|wT_BUtUPrg^pz~4)s8RKPYk85b*#}lu$j6uAl26+jk-pFyDhBu=LX;vXk7S4k(h!m{ybe8~6{X*Dh)129ZI3YJf#Q6u>a-J=937x{qWQ+Ui^LA1?D5^!Y7$-!D|KG}dkA!`L?;(Lv0uVZn9#N=tMARoL%U|!p~<I+K|TdKmTy8)<5f$ucoa4HmMrWOlA@>AWLWTk2g_qpGG<HWG>0LDt@fFp%s$ARI5KBE3y{^B?FvMblaRsCL4%M6k4_kNIOhZo*?Vs=^(+qaGxuHywOb0SB2or;>su?<%aqQ>ul?Eh#=jk+SD>P^m@F*Z!K5i=@CmRrTl4H&;l4Zin!`E2?{r(Eq{r%0rBecSwIDhpZIR$CS(5!O?O8<^-fFIV<&X9-`mztvVNJ)=i>kPnrLPeHt<FYxbxn{!4e-n9`T~fA3nrvh7ge=zR7;JvR8E%uR=t;L!X}b~QCv31N=H5}`=w1mShe@dax13;UO>a$;53}H{JRG3N)@qTCfIz<lhM<+H9sf-ir=JecWkm|%J)Ws89BKHPDnu4a!2bI85KE`&GwED>{wRn!1nxBa$m=20-KL0qu(P3)MD1L*8<aAN1|vmxZpIZM0=l{a2meG*N`6HI7H01H1+1$C&c$vOdqsJEMC~JJJCwUa+?=^98qsJG}G}2{5BUplnxeH<O9~1_;)txJxi26Ax0DsqLH---li(5ylW#)dJuhR8a<^B0J{=f-G6DcE9wK1Fn&3uG+VBjP87GF`rYnOoje;njDyJ}?x-ZjB-?NLh0$P+2VuWKn2i}65XS!`S4fFq<Hq?v7ki0pN-|yksXIF$rOEI}=_0v%M{y^jh+;;(B#!3nlGedu>?`9|oAXm^SB!=|C6#p7&goB&NE*mW3RQ{n2-#gsUM7OJSN+-LKNWYGJu1$xn2*X~K7~t+g&NCkg#udqEVA@GtCB#(3a|wag%YcZmKa6L0Lp!zeYQ}fjTiKswQJ|^{=DlWS;(hGS@%pstqaow{+a^{1sa9~jWECQP5c6Kk{0z914Kx>WT2+IUWc;G3M8=-b9z(d11vhoPlzscb6K_<g0h7Ojxj`TQNyVq5k)j%hJFx|f*J?A`oo2K=)wM}t0YPbB4#(OAJ(pbOaf%OUepG`j&H~Xa6EEZ1+syrOXgn5JB7IH*XOgs!=;{F4YS8@<Le-93xo|l1nw*n9lXLJ$*zJ5yxvgF(H_l*bTGN9WzPvd#mxQmXpf~N;KQfcZtRn)A|AmQ_XRMd99-KNi%m=#I4-DZemW*;balnze(8FWKO_RM`Ehu_0s!`0zNQOUvCV26vR(=~Eo>(mhOkCa(7HBG`B}{bo~8zsTqZE_rfoXzMQGiR#)J$5JsGH34k9%m@W`WFN!&@F-2kMW(0;y$zLqVYhML*9-P^6tS|FSg#1_KXpiQT1N2?(MHOK}(S1FXNf6nX=Mk>lp-HEmgy`nXPQ<z&l;}TvTxnCkr3~q_4bB}I$0EIzXlG2|DGdoPo%aKDa#pdH27#=XR9dG2Csl^`)f-plbUp)5ZPvv-?@;3a?RwADV`|Q7PEA7!EP$;&{nLIfFfoN_rTb+$le5&M^wJT7qi<H!m;1BF^FH9l`jw%hTgbgRW2D^Wa<gq{iy<xUoT^Za|?~5I1XJq$CG<UshvC8vHf#CFS_6YB7Crkq>_0D9V%b04IW=O`s&jA{3#L5LL+}?@+d9a0%p7fp#Qvt%ni$h-Z=4R5C76$NQWKg+vn46TDLCjX2>Of2(KH?fDE^e6OIRP+u6|_y&lyy6Gx`T~z^OFYs7`P)jwtzulVl#acDpa!9sRBvZarB1l)k?`8DS<mM$W^6nB7&eOt`m6H7=Wjs`W=VXBoC$+5Hm8DNhI9DH=Mn6nFCvJ#W**Hs642aNxeFzANvl-ABR3eKL(B)k^}cRwJz16><@GisxTYxOz5KVn}`<tA|}aerjRnQX#U?RIB%qQsIW6o3za_sL81tDQm1kTh+J5RXJ9uBrhSTW$z%;-N_^O3C_+`D_U;T7Y=u(#7aN+}5trA^YNQ7s2#-aJwJyMP*<mEuxJm)Bqm~2^0Q8i;r4=0{wgM9S+aolkTYs>ei^i-1Z_qwS9av^gc>*^WK`s{eMR3Gl!*h?IQ2{9+{lav?!jeD|gE^-!m<gY95a~nn{D`2M3E&<{SMUI7z89{BEULqT43rt0<J}1}9{GwSd_-y?5+G>;3a)6VCPVLE^Hc#J(h_`sp##JTk+WE{ut2k;qq<raMIhl=n&R7WmZqY#%BvSf_0%&^p*C%+>iJhe8Yj}Y>EZ>D*~lnduc>*0wCtGk5OA6{eaesfk>2k}LvU0*p~)w=A17DJC;u0J7y{kYTZ?O`4L4MjxS#Zp2BwcBD}DZc2Y;_@K>vX8rF@9dcXF$acassp>||3@Ih*MD^$J(xs0O61<y{^j{F}awMW6f-Ou?S&COlg>ScQt~<jwUoMLQM~UR`9i0rOd<K8*?%F<LwxC>L+6&mn(!mwhLc<`PQ;iU^vUa3!`^%uYA79Xu$Y>n?tL%yMF$QoO@Byg4!gQT#$>KQn20FTv>jgkXT=4Acg#mCL4lq?16l7X;Q}nkRBOkK#V%9ege5H`p0gixc*%n36hD?j<&pnH~553Fm8MAcv;#QHfwyT^f{E1EHMd4j~PU2*WBEh~yC?)j>^Bwbi9j*6CK}h56&&X8w?PS#No1@O$1~Rt~Jb`yWFw<N%GhaCH=F38Lo%TS5*cbyY-w(c2fj?<}uVx!)nRX(h${gA`cc7Pd_}4`yJ8jQO&rR0yX;j{1^o_8I#Df950yJ;@DoP=?9VtlV+%gDHWPX}!P$Xdw$i14sgV3W{>#ogeNX;r;|v@5hc%T|PlnbV`^?_$8BctF833c9Dr7zbk6y*X|f6423y@!)8*TusKPiv%z1>*a$8I$EBZBAe*~^DikTZ8FU$^RLhWllsJuK)P275X5Xu6L4UqqCW@Gl1-2p}a8E*^tzdI;b=no6R%U!zz9V({YH0MJbukxX*ds?x@1Ef(dL@X0ns2pnq1OV0Bzs40$49hlvpH$yRnTXS=-Uz<tS98Ek0R~<mcqeVosF;RJV0Hy6V+#;I4kKj-y(Fb6Hque=&HQYM7>|vg?A3d>vGL(=#pf$Jrz%{(TE{>!2B`*oWT*1#e59t_Up8dDbYB48vbC2kqtcXwqx^<U#f|$oV%r%ZY;XDCmo%|Tx<#|*I?8#wWnxjp~#7Ghb{n0kiXj!H5-y$2`Xu$k)AVOBU7wwiB@n-&Yxqg%~6R`8-L~wQZ@3rbIhl?#n$`GLWcK!hjCGex$IAWD-XB4&a-TB_q^m{&<9H{X1%&k=xdTQp^z_MHs<6JC(?(R+Q`COoX(hw`C!hI93eacb}`aU)@U!w|Ln`7HnEts*b|^^qT6#9;q?^WSTWmp>@4yIWDduOXw>g<e0#o(!NY1YA4Te#7IUJj+F_4?YeB-WF>cF0Jyv-I5tpq~L(wh7et#*o>Q{ajf@GG1D6`DkZlqRK&{Mh(-oCVSJt&pJB(Z&^2$wYM6dlIUinR6&z1(N`W7KvC#ka_<K*h%8S?$m35}?S)1~~=ScaGlP`XjtRP5fYgch9iv>D;>=_yOhU24D&Vtzobg<Z3Jl3!Fpq*iu5Gc|yT%r-Mq(v>Rackc1HhKK;-mrv!>{&=Ot7DYZAwq9VY&$`>6mWcQWfa|XV^v2L1)wDK}zpAs%1SVM^}3E3{C#I6j_Ayv!<c-nQyYOu0^V{ILaaXN<La<i%~9+Iq}-hNhuBB=aNtWW|q4hY=E-JrZct9aRP<$0=cl!7j*5i$bAz@<klv7!Xs!>(jPj2XGU)i1;eYoE5?5AgkwUnuNN=ku#N7a-P`pS$9n`bBPwkNe+2eR=H39I)=zcx)bWo$p=!eW}k8_$B!-Dy#JI4MQ4CiAc25@FZo3ZB95#f_w_JP(@$&?b5BKkuI?Y?f<iKl33#1nokufmO0Ksr?kNYpwh8ZQ}cK+Wms>%>>_R6<#7F-+(LAoaOT$hK|4=2jVI*5@O#ECbgB+^JL7xm><I*JDKgcX0(MT%LTqZ`VTR1yd5XZHpGbO@aRy=5Iym;sLfOm8!*NSx#Y+#Asgc719Z@zjTLEKT`ZMv0^&ow^kss>7QYvAxVhtpK1=s{^6YYwOvRQ=k-h*ug{Ko2Kv*?-1Z&{{Mh6akrV$hmIBcuD7fY9t6AM_hv`DBcEiz{P8GJvg+@TlslYZOM~e~koP5sIoY>}`eGnT=O`0a(an5x};`%_Kd<#07@fy4WkfBU?Ba0*N<Yny>p1D?T^`ZL`y;1+;?T7exzheu<ypL=iuvR;FDpxWHAK<y9*ojaxo0IU#p5sZ1%kIANT}B*588`c-3WYF$>JELKcPcoS{|DbrLe$>c_Yd({BvcOB~I&5_n-uDW44B_wi@k)0mes3d7S)=_CP52CI;C4?!@3aK>s<r0Tha|wNHO)60Z82I0<Lwu8$&?+RQss~?DX&B2dF{q~Ifv%~<{-)CXAA*GrjUB8H{qmOMu1F%Lee`O?^cD_nMJKWBHLKjFX2eTk)6yH;B2et-8mv_K0_1LpF!*!16J@7(f-GJmhMSm)LVcE*(})-eySGXyo<rxyUWJ8`khhcM(iHQvGE31t;g1esL$XFcir1P{yFUfCbliVs>xxmKqdsj%(5F~Hf@uY&Q()7vLr{U@?9X8!oE>R!1BQ{AehQmC7)>`AOahq9i({x(kHOKPq1=K7J!1gf`vu!331x8?#FkEX<8SnsSsDOX1n`&|c58Fj%B&Xv3641w14Z`17WNIX+!J0{%v5e@o28q??J%;oAZWu=X{+od9*Y)YIN)GP9VrN-D;wtV?x!UO4Ge2rg5gjHx@Ve(VX0gxRd3mj0!6&;V=8Rh=uX-IpV}t;@$)o`GZbU(!tRM&`v-wJjok0>oD3pMJcbwX4E{7>pZwW%L2ST306c_;?NXB8^G}U?xFephh)%*rA@)Z1s?@;HqY<sXa18*39#o%t+aJ@>?(;(XF2A>MPAHa$ySW^=TX~qs_lKB;)8=c_(0^iM3l7^f3T^!h(F{I9qni>Jha8tAPT@*R!4&{904az~dp`N3S~!P2nr?8N&W{}Fpc>}5mxCE>MA;Nc%`Lk=kT6K{k^k?7QfK3Cj^ZWj2^)m*O(n4?5Y~3{oYxLPuKL~T<EEnGP(C{1;^lt2?wAphOChjQm!5#IKv0@oeKrOrd(UD;%4I1HDnM^z91U6Tm#ExdF;y$7P<_>d5MP4P4atM2%IWR6bT8e~Lk7}`9?!}vE0#|H!0=K}=*N!BQNt#W-c&n7;Mm;g`_#_nwSe>f27lM#U{yMfz$hE}rRBli2!%Vbs}*8PRL@vTJJtAe5U5P5?AKD6+=o%8KY%4|GTD>Cg(=c7e7lax5pnJF+A_xCaV{(-b5;)US_;`0x`4~oi#*x}MmUspKqk#*kJNm()#@SHYCaPxp+C~!o8n@NMK=i9DwE|Bh_)%ql4sMBjS`_ertClzrbdI$kXsan93mSY8;@J@WksVruA^HBe>ke6voi(1Zbh0YT=J%@(Lxcs2B-(5!bRduVzA?0Bt~yvfp|~;ziF+NG<Imc9|1oL$>6?5sVNT;lHf2dGt*M=X`g~mv7QyC>HK$A_-sA6r_KtaOBt*Zb0r_gra@vxV%WZo%so&y#-sjS3y^b!s?p=-Z9#+SC_ybCBEsLQ(HS2i8PDdwiT%yoY1Jn`F?W{d8efCW)Mog}Mq!4Fa|qbhx(IYD;KwXGO3hpgYh#=H<dNGaY;{Z-bkA_JQ7KbsM27{XH8Z-&w`QZ>#1z^!w;GcoS-Nd$=pLR**cucAU+!ndXJRGv(NG;kC9ha88DhiWTCY7q(vmh|2L;>IgP;1r&PF9Ut--5rREEsq7{h*Oz+QPi3OQg4;px)T1OE85XR5G2XvF3jaZlQFFhm&y5c-%Bj#igj?iC3yjt>$^pO8AvHD+N!lHVfMxY6UQu(~hQJh0?&B*F0Reny!iXdXU$JT1$=5rj=&waya(@6ilO2wUZ0z7bs=1Y-HlRDN7YuIGR^IG#qSctU7f@a}Kh^ayC`%Reib?tRIASwO`k+e&6D%B4I`0$)8)F=Zu$>*l5upp!q{0|9sV1TPT0dZs#ngBEqILR@nFr;OZG1KgcD-OZOC69CxI%P;J~n2sWUpSrn0arr4z%r_yboq$J6Yu98|>!w0?Pow+^@t=f>rDXr^xlG{uIG2-%B_ht`pl%(cso`TB10JNhZG`j3EV{PzQ%-ie2`SV9g{pM`fzp{TP2{=bAIUk!(8D43LWkZHS06#Ex1eJK0ptQUppcEE0vwua*&LsmzzR>8NxOCvq2nhf$B#Z~xdkn7)29t>-BGhOCCVXq8N}YAIAq}uzoDm{G)Ed2g~1XPEs8&IA~QgPHppCu25mKDYd6|UQ!x+IJYbzI21!xEK<|bD<4dJND30P}yKcN}Ma;<&@eJWw#c+~2_iJEPsO=0q`mv|tj!>#$Pgj7q1UWp(zmcMFR$o9UgB|gGEZ9UMAD85QIC*k*JLHB_z!AJmB5+?{T5U+F129WOC6d<rZj)x>IsRfP1Vh0r#mP?VdXrttKz88p{<(hYJ)!}Ps2-!qtaeq5*!03XzuTPI@}tU%lBCW<m^?TkUATb7%@x@&Tjm>$y>DPw$<{3eLhAi0BT@Gss6{QVIEK#Y(XJbIpVJ`>{Gnc(p*weowGopAu|~Hu@UF+48h;IGQ!VXr3+tV@x~#{W?cuKl@J%#-)@4&a-1c59@*iQwf4&K0pvi(o3~UBqnI|z_Xb!xcL(s{flEXQJztA`h*2te^cmG|8mJmkYX=FjCh$NR##wX1Rq#9jvOGlc@#(6bQb!g>yi}p6m3s@TCW#BUDr#{+(BBU*1m_|SFzkXt$q6y`ZG6M7dj>p1{h3L>XAGjLMciZ9^V}Jn~5vOwq_zEC^P(&C1c1t|=E%I4&V`!_L)l=Z;7^r~iAU@}uip-Q{76^{!HE0zK?Uzn3X=jiCqn8)tBv8438XQ8xgcl61k)6)`8ds4F&fCDSyLdAdh-E;WrzTDy+tr_1QK30CqwQRguSHbvqoARQwMN~D2zmr!e;bnmmj7n?p-Ig;Y8a>;i!zRHo)yVs5QXF&OXsyOz@K6#5Hj40Qwx)_QexRy6+D-~<xB;_1mL49a83lpWzzeuRC#p~%L>rSRdskHBM|ni1)b>~x2a>NCr61G5D(JZ>qfP$QGU<i4B2EFIy9}y*y|`+<&-Q#?EeWKNgII1pp5HtF2EGck#F5nz<|FZft80ZCZR-Y{1{F7tgwe4X#0tM#-`R~Tr-QomqYi9tX<oQ@Hj}UDzKbj0xg7nSQmf*4=f-jB8bDF`>lgpWf-sGP6nM6wu%B5YI6qmu2v^lu#xQhN55HPXil}Oh@BN}BFTq9mWbP=(8k|-7Wz({{r3h}a@?JiOA`}93tqJxw$haI<`4`BFsT^6pcHxmIu+lXmU`x%E}+?q9!iKcGhyyK*vs`wrF@7)KY9=Uil^aZW%)$FGUVsagkBBEDrj}}ZNrK@dgLsBpsoTQ#7I64m5qu-slf>-NF{j^vjYbI^p{hs1!dA^(WBN<yX+Ju-OVdoN<@i$emZP+;i(o~nl{ovXxrZW$f32%9$*spg<#;6KTFIc^H{NBl72dFo$0Q!p1!pjD--&tHWGw;Wmwv8XX+%|He>s43~-F8mmecTwLD%edwu2orlj*9&L*@fEHEKNzWuo^#EjHhKm*rR*N!2=P?NGQj>$x5Mc`r(YVumjj)!|Yub|O3_fL~kHq>NB1y=w<9i6qw9pLcx9G$6m&`gyh!QI)3HR8cL338?2+#4y~2#SU#Mh|geK|VBrcm0_V#f5#K1jr+hPC#!-9e<J1$SS#D;{#!dCgzBabjrP})Z0RMo~umfsfL~W1ua}`!60GC+O9J|yBMENtmPGIoN_IOm=AZy8t1InI1>qYl8ap;O$_h@FeS*0b{o?5<340XPn3Yppm9g?iSQBr*te3nU#tbKMN36>`<x9=1^R+bT6{c8C&PQhI32wWi%uWC^U#ea4kiD@)!#JHkanZ9VQkHQh4S<IKGlLQMXh1zo>`UZy(C5f$jsq`RRw%Vw%)DggtnFJ#^#iDCq7A<y5+HuTgcyw5f$w9SeH;h!yuzbC?ddU&^zS|N|>9y{jEEperZEE?wGq>t(I)Gzb_%EGE?nHv*j~pH`I&dAr&m|WJECw)_&EKWAk{Nl)#<vD7bXTWwz14zAw<)sZAu`)oJEkKK;D|Ap?cr7bow$X3EZG*ogHuqH<cKuCjdq-J3uYSa)rK?ZMM}rrEf+K%?J97&IP+p-D)uK}5k!RjB3|paa25z)xA6pu-qRE39X-@#f;}21<QmgaHRSW;jI_ve%r|=Exfyj0V@RZ{5$zc;1HOp3*w2TCT#T9Lx+>+bT{Z(%5NL#GLDA3F!gqmX71|cyqM8Iw*!+2an+=P)$@S{~jpPziv^Sc+Wu8bRA;J4B3dr;KUg8yhzsRQFwZ4Y-Z|Z=ZbHLNQEkrc?#%b2_7=GOU(!}aB%eEtqTq+%iJ2x3>u_ZRt}YCQeU_Oh+E3vQ8LfFXBw%z<5?=yOX^ACslX(!?|<&TREl+4+>REU`8#<9Pf5efoBR|E=K`Lyl0y(8t$n8Orud{veufN)jo^sW)E0sCEu|S>lew0f0_e0iP4)X~7aAYraNz3D+`<e@Vf&fAn<BBB@1f_v3iA2Qi;N@CJarTcvYXBls%}Eh&*@s`)PRg#lZLA{{hq%K5aQeJqVpdzNtv{`DxBJFQ3Te5<vGC0r-r<oCVY=e5>0TtlPaf13RsT3P@(i!29i4g1Mg<O;R?o&d9>R5y&!sig-K7&fuC~6y;=T!4>=}%$o#GNL>R3%1T<0LS+&OjXPh<|xRqxkj8rY{dXW-FU>DPxs)n0@MMRykAh3{%3Xm2kor$+f1;KwtpiCahDiAH2sncAhpuEAvQgR{_AB7LnGjH0h2n?E;$rx}(>w&iW1=I%mF1MXV>klgykp|&mZHofLQdUxM4~2;9c^h--S39N4Oj(NVV4@6I1gy};dkWWbZX6;GM=;}=?YNWi!@x55T2QD3z7^059AY2udL?Yj_gg5eU(tqjSkb2`uo@2W(_RKP4!?K6P8#r_2c)4%<rg>2^W4YCN=!Tm{^5W)dUr~ND1WE3n6cJd51i5D@R4a(gg^vd5Dlzb{wL#W34*83Q7mKaEAYs6Z|26x@B9$y#d`~7{;_HfP%Ul(I|4jd5uW}ZI2_9d*73^7So|sX$9t7on1PA#d{3d#`fH(q!C)rD!r|%>KoOR)tHQ<W0le9&dH(mkpGT*Uto~Wgt#A8MmYE4~?aPn2)awvZfoS40n^=+p#0H-13>si?I+F-iddhVe$TzcMznBayXQn~XWzi1;Sjmm;yJ4a!X%hB{{xNbXAL>tb5+87~A+=CY=PFL1k1BPfVsuA7Z37~9ZzBTYh^T+*;b(Z5z9S=DdO#-!Pf#v^0V3qadQ3@>t0@`>j}X~~FI|SXOG;*B5KL>2M5n>Dg;sJ<>6>RI9$M~-36;&Qz&qA}#&zx7)Dtck#uoXXDK9Hyvu@gznhm7cw_6EmJ?v*j-Bn(pRw$p}8jZ2L4a!Q!2B?ZHgB7e(=8M`qSso%x|8$9o?rp23;PCeVsI&R|PgzNJkM@Q#6mzRY&r>_VMF(^b#WjtmT%^EE#I*UZDiy(^2MUp{?0FE$RK%u^^E*0LfO|<przs&NT`kt4MD46?kjK$W&ao8Y{b{!zemCmu!Y7$$pp1oLHoiE7k1VPSlSCO_<SFmhy|kmA4-ZfYng_n8Pn!`I9fl{a1v3u-;#d?$Dk)e+3$2%~Wmmm{X+eear|(BD$ADAF@9UJ$x49(zQ0F$m|H(z~?E0FL{YW@a20i1j2KsDG3EITbbOxuDN|wuAUY|A|vHv-W-KSPIDjs(iN0am&=dN0;tDdFrC6RRcRdQM@2_VRvkze8`*>BnQV>0OhPp(p-;6QHYpR5mYymP?Q-6|VfJ7)2Bl5laWWr{sytz`%~oyl|9=avcg)1ugxkgU8T+4`D$u+^52jxUWjQdPgH(wlcw?5v5M7-a$vi+QmWo?**Mx{?{eeQE48WC?A8Gzj_t;^7zS;P~}oqhl-FC4Bse<m_ASDC2mHbk|su$`Bi*y?_uaE@J*g_@+2S{OB3|A%67swz%G2;s4N@Y%hMu&?VfBw@BKzUNY<UgWC2<2gK09b!923up}E#uP-*o(>J5klahddrBOqu{xC*a3~Ck0Tgrv^1)60p?)yi8BxH!!{ePW|z!IL~pmLlFAC|y)44AZ#ld4Q!J|?yn@=lkzPP6VebV{)<E`?H~LQ-UlQaoV0d$&NjdM?YAum?1PWl7@(@2RMOBUcS;@oC!G%vu}!x)DK`y}rHH)yvp$D+4B9D{@z;=PHwwV-s3x_~1$AFviD|Pavp0CEWf^16&-EiRJd<FCtEYGnA}gCe?%D#*W;ye!#Hk748R<lurpGM2JKc0SLTt^_YEP@a3ZjT+jvNH5Gv)@*$P@phcf|BB}ktj8rR?JxZ^*-7F<kD(P-G@&(tf8w9X+ZjTmC%E4*@!!@EHTifaRmrLQ3OZifAye1gdJ8&7v>`5vEZAZ&C5P|Rw$M~6i9t9h5!6OK2w??j<yL?Py0){Kul<sX)V2xS3M1aVg=~Oa8I$-UJghwCEqKLI`UhcSps9s{KJbE)B_ggR1a#Is|=N!c00QV|-kN#bv=M4pvmOty3nL1M~36%7Ftx2lsIC`^XDwHE11|Qx)H)*d>Hw7pqZz&9Oa&e8^nfAxSTH@Q&foX?Em|<9bDo)%=<HkQNvl68Om-%IOEpJIw4yC4yz{ni-eeI?$m{wvfNNum71-6toQZy<<bx4Fg&r)c>=p^Vuu4*t@YHY35PDilcm1l^U^BHjE{<fak&}f}?!bUhGu%+3_;>*NEc7iaYwId_@sH+|5eES9*iBcP~!z?}2ulIzinHLHVgVd`z>xnZuKI^$;KqOyOO+xFZ$w*B}@{-t8P<8EGo9bYM+X~NA22B<$&7d)4i)5_fpRhTr0IHvsA{}XJekACKZnK3CJX$K;Ls&<d=_S~~K%9ClpVZucA!KI{yD1&u8Pp`JZR);ta(84#!V@_SLXDfw<hxD6(GbA0F&6yZjUcE~opyIOb^0luP*-%<o)|pg*8{^mDRz!+*gKFChCyUNB!J%WC0OFH<D(H~H=^$0z;OaC<ta|20sIj`*}Ix$>$OInnkCkmx}^MKPPE98S~axMC+}o1wD9|(k-<W;^ni6JFKZmrlM^X3r4GZ!t$5)EBxYbf+9IN`6DjTRi8nQ6m$_x=i^ypirgPJCC8R7FIPqyr21&&M1Ga=Msu4Hqb=F^gIA>SoYwLTx2vY@&I%T7?;i%so&&_0hyW0RoI!eNvw<jhBmlbB$i7bt*plf2>`1FBIc=YJlRlEtMNgGO$@4;U1Y#xw{+=|u!LL0={oPepUQJN>Z3bt1bR|Ws=MroEoCw*h2G)<lva?u9DpmC4@2QUUpZuR^Uyl^!9md99YVa7RYHY3=bFIRj35z2*V4n(j4D_1i?6Tm?m|3jR*mRKU>7VRBBY}DphAdVG#{4xDZwd{}LvVSYh>l$T5bE<}4=w~ZgNQ7uV>MZ=!x25Uoov{!-TD~i2o~k9XV=j24c^g`w^O=NgQ9wfK3sS2tc?JAYRjU_3LBR(TAx@1GwNQprW{Qe#5eK%3Q>CeAkkyB&S##JJ717CO*!BWeH*Qfj`7_yKC6O9rDW~h91w!R-tLRaMbq%729UaDq?TT`pLL(!3SGkiDIk(Bts&u03pbs`OI@;wX>m!+$7dkCC)euCv2D4X+8*pvcS|wBf%7_f?Xz_`<)J@i@;wev+5zJIj>FbG<8O{ohCk(E5Wpr3Z8LgtEAXyJ#QcT)MsmvmHqoF)-!^cax8ellD(RRzSRs=wanuX-EuX?d=wG-)VVEYl;DGE1Z&Zx;`#@P*<dAu(6-(p?G7%YNc4}#PRy;rL&@|z0oL>7_bd<i9)g`qT8@#@7?@i~qIYQN2GU&uP?J5C3`@OPmQ1%stEmIq+xXVs&FnigVhqv)1`KWtnKPCbt#KWl-rQg&cmJlK<AV_HZD8`C2hjuo<>!&G7u4{}!&*DDkj^id7tAwVSRdCiE68u5n=>$~qUvlo4g>?+4a$EjZX-kyTs(%v;|;IT3TAe;#xAI-erA5w?A0tmL8!gP5j7&6>;)Tot|7)L$2O997kCeyVAHOvsA_#@8^gvA|k4C&D!QY6lz@jb%^FEoxe%01GIkh5UWQ^ks(U;&*ynNwdGnC*s%^5_Y*(st-aX^SgLH%U)N00fD))zZ7Lv{J08hL6Zn_$_48weU&@6EX?IKavsTt+uPj%0`PJ@Bd{PC(rS+F^rA)A{MVCZ6qNQ<_=z#0q(X`+D@G_*g&N@EVtfIo|Said=#c*Zw?3!gZ)rP$F?3>2;v972hIEg)(y1~C88c4+aAL@7*MBdI{IG!N+RoDe(dvn=Ep9s>e)rO2F-j{8bdzU<<aOpWF+m^dnnzd6ue`^$_jT+RaWewEaGb7P?m^fgT=R{517oPYcrotGB)1u26Dkkil2*BLFEL)7Y@oL!n(+o|NPIq+dln$VM_(8z4tpP9V4;5gj<k~<;L|gz=wFt;$rIVLLDqaO?VC<v3S=4A0iF>D)c?1S7E77vbRX5J&DCF-j$4hb1+u2IidD=>6vMrS`|c*zG8%ub5xSrOLkI&^^g^L&{V=^=F3SJg{RsC;Pp)D{8c;JRV{!mG~Q!r_~>X&4fL3gPdT5=0wnW!mH2Bo70yGHvqAYz16?otS7gB0V{yxCOqC!9(eZfC%0Kv7wFkhxJj@{cw!)IW@?%r=F9=95q4dTj*Do`FAdZbG(vdYU8bz?VIs5W2#$_iY>m2+TLdp0Di#{P5k+9>?jx#R`th_QNInpM`Xy(ybL`<B@?j0zy!)rv0tNAGN80bCo_@x@9=(Lcz%=Ttw{LH(OQ)bP)!Fv9IF4i#fUIu4kNmBl-or9ubsI4h#dRj0#pr$v|Ep5gCH8B|3aKOBMesy&s1Xk8%l#Qj7`9a<ylr5$;-j>;~p|^G`>+gJ-$l7UzDc<Y>M|i*8AapZg)#NQ|48{!F!;?k`aa4r!Mb(1CrWI&`h!QkJnpVTdZLb&zotraov@||p_$)R;WA1at4A=D;%U_p7`2WonYkJJvJD$2!{B|80%F&j+U^Y_|^hMD$2`O=&E~hO7+AY+iAb>b>Yt;ZmkPjdlB~Ej%1fcc4``2aUccaFOzmh-~iLL=1w%p-TBRXvEBWedj+;w*kWxmYNWcdfHhxiM_Zn`Yi=<N7iQ_1AvpI%hCsI^o4!|bq?tsTf2rxdk9e*kdSo{}K$=cIWCS(wo8uoW`*yG?LwA*LI^>dY0>RdTs|j`iTvf9x*Rl6}Vp4NEhbu;<aTm1)S6djzxFMpb=m-w}g7O*%0oh;)ebK!P^yHo>SxLHnWI@7X@bYT8B0Sa-(%y$Tk(5;mBc<oCL!K$QTrYe;JxV$p`HK;eT8Z1VcR;6(qqxf^i*K)6A39p2*PMeeWBEl6I5@`u@EDKXtV_tFK08DB9Vo`Mv%^Ytw`q(TW`Cc_VnX^yYVqsY!7x+<>FlM<e)I@feJXBaKVpotraPs)KB?{Axad*Bq~`mj?so(mwyK$A(ood<-unGzOWxZk9cPnd|X1d!IqxIXZJmZEBpG_HhO38+CFf0U>sYemgFt@O@dfs^Z;2u03;NIRRdEy)-Q2366@YE^<Yko;lI+nl3E<-GpC|3@OWj}{A7#w7;S7n@aHOXVZh*9$UBy2TlL3C2^4cUt`3$3uS;(j)PTMwOt<fZ_DDMTW3b6Xk<3WV)7E?<B{hdk)$JElUhLTeG0^%HS32t-Dv%y{h!8+LEFY#&~O&15*;5Urs_3_83nD(l`i1#x+HlF_X<i*WYCoDcN90eE)C+npEjp(0f6qo>4usE|U0%sMe<TEpmJdH!paCU0M{vH?D{hSqS7|u&G|yAYlxM?+69O)^Q3$f@}7utP#*4EQI%D-u#Y8o8o@jRr6U06NxpNmST)`X))|Tr4X-NE0{JgAc&KdG(%VVK6)7OM9elggidn<Igdx(*&M>?umvl<;Knnv&<ETCPGMn}?C7L&n!dY*XJ#TN5(j8PtwD8^tITsPj0=e_8u*UOtm}#5%JCZue)mPrLmRTh@krCd#vrC013WH9H^<LMplCkoGzN>0FW&g~SsuscYL784GgW|q2g5@*_}Uah6KOs(zAC5o_OUdBbxkys*)lJ&ah!f6v7$U+sRXI-b-y;3bgyI7h`ZTu7ch$4GF?Pr&5O?2x|xZ8th%|piSYqJkfG2;sCo&Uz_l47wCWFePZmEUhH{`9eDS1LZiEhvk~_*rVjB%QtWhtax+f4$x?zEA0X!lxcP!aw_qY-pBLf!X5Ax+&*3&47ElGFaKOi)wW7d7as`Ru)IveR^bi{tsVL+MN3+TtYkm{bB@NB!vF(2eea#XZOd^T70tq9u$*uX!43UuDjCIKUW1uzF-K!CH*R9P!ohE%$BMe4HCtAYU*A)8#M%oHoVeZ(%}&S4Qdxiq3gq{5>Y5aSKKt;-u%#M=CW<tlO{rrt%@xK49E#^L^P1nPyPupO(B&_csGwHPk0fb+DpC3GNF{w8@`$y4yvUko;nd@IHlDL#-O1JZMwH0?zC@#~;4Oh%sN=;AE~z<04|!sd$KIl)Rrrd@b3B^iG^t(8rOf|!P|i%n{Mj7_!$>PM~#aYGKFZ`>~$c=zpAbWe2$z413MX)TdIuDP=v1|Rjw0bQ4!`JoZ;n(kMCA`n;-@>BaIOm^4c6|H%-C_@j3$76X$%^APYqF^JfE?GSh8}qg)hE^T+4CHg(5SJn<-lX$AYDfXdMD5iYGu%3Kg(3o??XDTrt9QKy?*3))&DrsQMp(l{xc#f*4yuK8!M~guD~*CsqAZ2|wKIA6+1*rcqAuQx|5uJ^ZO%3e5#v#zsuf>M)EJF8BKgDeJJ8~aBkx*<!*#(YiY839GkT-xAA8BJjz;J6#I`y%0B1e{ZU+;2&n$K(;1cv55zP-_zpX81Z6H#rA#xpIjH$f~#j%!yj~#44*tdsuTomy+2sYMacs3i`K)+H=hNQj5?ZFVa@=~E&w~~FvNJl|PY0MC8n@%&h-E~%eH7M%e31lh)-e(x(eGzr1imk}S)^y;Zr7rsGfgc&B!>aj`C(54QCGNl|EJ~*gehibGlUc|*=p=(r+kjCv8QJWb820on^;Lu=#_{OC%Xqgs4p?%!+gzbdn_vB<i1QId6Vzh)Az4?@4akX1wYmx!!73|?p*mjL=K;|aG~=X!cXOV(CWN(IqF4Y{R+MTMg4VS4rt;l4-HIEZ7i(Z&fYCg@wBd5nLe3ES^vR*)mZv7k7?0B8V5M@Sdu+RAKLV?Dy4a1{s3rb0ihQ9gwo<=V35Jh5O7psb&`xwu%qKd*mlh3|{rm`eO!0HRkUo+JYLTWv)K}k5s!$PvfCL^UNjYEVh;bxQUsHU#lfPN$YcK_hp2y{2o%aGH2eJ$27iO$fgN33GE@sr%oY;_a-W@N2Dxqf-NnO}xq>G?38*)nOdNkvc&<0w>QJ79K;FYa9dh_emfd<5TzW=7W{)V;*YQL=faikA{+>ezy;VOes+JuPX)q?!982RIFdqh=>yjr<Zyh%C(X1H55FeH1B%#v;-sMqusxwOpLIHxi_SJfGk(IP_>P~OE~@n61$%Hp?+)P}S<4CI)}ZMJijTI)L0ogFuQLq!^f?o(}JW*k^3c{yHj@TfRj99aM0V*GM+k#GG{*URP6O3i&uuzX__X;cXJnU`{#8-&0adqQ0*zGJzXmiaI01!V?+#?!o%mD`}~Q<qdcX;ZS6De;Cs`(Hq+%-p6cX0|uFX0-XW=WYA4ZuoR<b!85<(%zt|Q*2Vd?rLpP-Scxsr5e0#MpffS43H+<LZYUa5j3pes2lSf`}o7X1{gorYgQeqnx&!v-497kvc@S13UfHG%me`DtV1y81+2IEV|gG-RhgVKbhMj|iy8c`;)9HDIVgx>t{QN>{=B~#wc@Gk#P+G13>jXvRd6s+0-$xbAgPl7FQ&Mauq>?ezlqACIa^J%mUNdoMyUh@l<ew*Ad)NGLk}ReBkjGGjaxpgv9|FN!NyV((_{)sl^4C_yG?@?7~$c_CFKB13}e0rOLvg_ae#=%(L=T1fNFbae_t*La4WMK?_7)zFw6OXh$@R@a5^1Vh#BLIz~I4y=_RS14Sw4J>{%1k(@!g9J(5gFPivws`qP-se060g;}3mC6EYJr?Qz}e)-%`^Kep4HYRZn7kZf`(#-@~{tnvF0TiiqFh@0QZa7k01W0PAP$<N>138-cq3=FEuPKOXFQg!%O<#UA}Y)l0Q>Pj~ja)tuQ1mUFnvI{ObwzTLCv%0Xsed8`_omj5sS1XqDYfeEaY5#%=`w5D&KXh#?;tK&4!G_j;ZA*zvaoPT(udb6Ox<Ki}U`T*y>9om&wuK_5cMwP=<qI5Rq)sY;!6Yr7uH>)(K;-)Kz2K1CAi~R7FvGB2-0g_LTs=wr2ZLdC4lN4HuK6$@E4YS{WT@CFeKO_2N0{t!I!ogls#79MU%#yIJ%@(}!fV?xK+4SCL{IO^ix;!xQv}xwL8}TMB+~^XR#e}q%DoO*!9Z+5#nd|wC}2`y8ujP2q03{^jIbO-!;OPUAXkdnIP($YhA8*_i36OKawMPYBddl0x@hq+>!ILE6a)tbCS5OP@Lbr0XV6{TWnBq@dYE=MrHXHXB~ECknc!AW6zqVZ`hy&-O|h+Bmy;(+-L`Eq1`#Mv0RRgqhLF9(hJ?@@<Bj7y)n1%&9|^^vK3(O$(!<*whTRiLFLS#?Nd2}ueO1E5Sksn!+rG}uF;eo^DXnD|n1JiG&-C>slL&doPi>mRzs_CPi<Rf>FVAXn$-IQT*aHnS#dq6TuzJy+qR59{kE=?RB!>*~uGTbI_ft#cC<hwK(ukrw(J~2|mNVvdNZ?JDSgme8czCV*G{6gWQTWufJe-1Rc~0^sF^T#6u%Vb&eA9%KBsK%#(SrJrW3>x`$~e$RxUs!<DIw9(352_5nn|94b9EMxOhaM=zlPvt4tRYpPb&a}D2{4yBvCn9QG;naUc$72??toAQed>8F^Uku{2`4bSStXe**ma7<cx2yrx&!cBh15QPY0rP++eY%U#PDal(QA{AE+pt2n9Q<HEg~*c&zU?y_xxC%;SUN(EZgzcSU4qP3Q(3n<5r0{$nu&sBJ6qp^LJk8{kQIo}mLchU&2tYTLEkFj0`Ai9?>|vlYuw(`h*rv5P{Sfie!XeS3{tk26A8QJQ{+;s6JtqlgKdA`f4W2a|^7N$fr-BiM<{!_z}(iK{ZIAWp93^);|^UhsXfwV>4a1qON)YFk2gXwOn?ri!1Wz#ku{QJm9duzKfk@OH(U-!ry@;c-;e#FsPjW1mGK5ZtHh-^kO5oNk&+jt>O$k{_!`jM=16%8gEgi5x(BGvEb{S$swP?wt}oOm|6+Dk(REI)+h<;1~)%^%%FvW&6Rp>7mj)^D>KzJ&$i)0POpY3Fy#D8YpT8Wk8K_KoOCvixCOmdkS<{6b(pNlyUT^1l40y)lnSCM3ZJJR!el~R+FgP1S-gf>cS&D=sXmx<CF_{R=!*gkY;j+^_gu;X8HIPYW7*&sVo$9E6Wrpy!|IKkWfB=u%i*m$>erOP-3}2Z{GW4)MoX^Z07p&-_gM-J!GS=;0-+)nf`(H&p8mr<luY=!FNVUzehD)jS-~^5a|#pxF65(Y=WgSp$Fk@Ea%!4Wpcum>rK9PC7Jns`Kxq!2aH;wQ5w!c`aN)-qe&dC2wq1di-?_t*-)mXq&dEzpQ2`&!RPH&i8h;(srILy+j<LbNn)P?)n)hOgJt&I@$#La1$C9_J9bl=w{q=?QGK*?bu^`gSZ3FIaB2jh%b0Z+;~x(Z)`(g+c5tKX-*nx-v)c9is0Np21br05VHH>)6(17t7k3)l5S6z^ttezC6M2X~5!f8MYX&-+ab)8@1S9W}GfiU5o<DQXj~iJaMi?0<T1-7WoeNTAi#a6d>k$lx8_|w_#gvMg<Hx39jDlU2hXu-SF>56Pm0){-r7|xm+SR3+8Xt4zkCe@PrOaIIoyxHFm`l5KQw@3H&?Hq^#giocLQ0^#mvRa61~yZYmuX8eet0%983Lw(hYQvA9asf5ru}|<>4%mU3vIj5NU?7&JhB*w0uJe&bRp@AL_?mtmvJg+zg>6`09}U>bf5AU3@=rFs>SB}gOlxOBz3|vk@#yLxKlK9r}^^#@_X)t5_<fjXO*8kGYHF0s6Cvf#DV2Izd9>+XuXJXj1tHANq+`2xq>H)7(4+dMr>JtW`Q_AKfQzLcm&r8#*tZ1wBYF`JU~<5fvUOKinM?vy`hfU4+@&7I{b9`{V`*^Fhv>ah8BAqFgfbA@nAj>#$6a_KndxO#ex)uP0%Ge6LGm9>=LXI)O=`X=5YzE((iip{bxBNX^U-Q;-owTFSQ4>j*?pH=5E=@q}M#)j*!oe`6OCDmyYvjEW)J6F^Hm(RyA8*SYl4LRS{-L#{=W~Y&|7mkb)r>HrIg^iPkjeEQQXla^4Wv1l~82g`l<%m30$lVBg(r6ZmGd$afQ=lYvllhk2B?0pJ<E>sOy)t{Z=+B>RK{G_<iHcC4Q)G1dg*SSi;!kt6pUD47G)XDW$e;R_E-U?9Y*(;^H3{0$73oSlq?J8obq%OnOn>Cq|s27eu0V~dL;3YGmOFVdFyG^uZNT4*6LRpTdi9dv=oya$djhZF3+)@b1z6W6{h8q|wd7v<33{Yb^^B{y$>Em}Ko&o?1<&;gg2#-5RYt+yg&s#ylL7_xD~K=Mtx7zNO0dz<^pmhPS7cT%d}daiv(z4p{EtxSpYT2{AReHBP6B!wK*#DogO^F^}JkO23s<Iv`ckZ^O^Ayd2~l@_JISwh$_ll?*d^;OIOGIWzhWK&`{n>ZwoK=SX|>cudUPOu}GsG*fj_vn<QWXyz9S2B=@p%6}^18&_sk}W6HfWoxy;xPP81I;28{jdT#HoIQmZ@tgSDqaI(b2Iq{$1mC?De0ZQi4+uVW<MsHQKXl89C;1@2wFU*=W+Phli+81vRofQxn{ovQEtfJmc@(~flP$lmqkVpsF2UkBH_fau}Jx6=wFTpz2T41E(@uLshuH{%XC&^5ZX`0LmfYdll6)sRVBb;=fQg9@JvEvv8)q9Aqn}ng4VamTUlnatH`ZX{Mapv)HZ>NmcrPY&JqF~8qm?4H5YtZ-JG*amUJzMs(&WLePbO4-rnmPAG8&E*jBQVs8srJm*!9PPbsVE0gh>Bl$aT#=!AU@<KnVTI95}?VtG5P+R-w}y$XM(ir~R)N^zlXX<U%ZOhH-Dy)xCFSh}Rhb@qg(#91sSbG9phLt&wTDs~jzY?DF^5`LA=&hv<gw^2pz`(YVDY(Zox(+~thWe*{S9raHd=7wo<b+*YUFL(N&5(F(Ves&2}$6v4Q!ZH0UP$V7MhRx*T`s3thE0Tr_lAjJqKq5u5?0bC(z-yIk7(;%&e3Rrem7@yC%jH?a(xv?wLF9ZUN>s%KdBguPMqP@#z&W$X+jSE~<k>3>v_Crns?A)M;a*r{GmRltnCi<43WSIX;qe?x0|ShTO$Q%BL>5oX><=^!<cx?PqMC6*obX4FU3A9g!;c`Ls1Q(4BvCBwDX1t~RW`@}iEXM6VcSrrmSDb&EeoBYnYGnZsy9Ew11+H0KRzi1pVLqBv$$LtgaT2YIyUYyC;dI9+)Xpbon@}Lbyi;4fqq}^`jN00ynh3Ajzb9|RCz`I13D0Z2x{WrV;}GUs`^Dg6(GT;rGOy31AoStWy6@UpDW$~kCkNpK8SP_8SOo=oqlo!TUr!MQD0Tc%wk&IlL=y+Z+hDU8SQXCtp|S$`b$cR!*~STEFqXeaGoiU#jb_}ARH|qF(0JrC-kq~uO47~M-8mfK`^95@ye>Rcmtb%2&9Erpwh;!onAaM-=nbr+@z?B=$|6~;VSf{ghF=Y{qeYYAoQ_+sfSiAIfudWOY*C4y2$fgW?YHt8IVVE<hOJ_5B4sZQi0f=MPAtLX<*w3*~$|=*oX)(%@w=yMc*!(xZ-6Ql(N(>WzxaZIb-r>#qX^*I!=P?Cs9@SxZjC4ahv@*(t27e)Vt#w%F~nRqzdj?Gc4!X?S}cuCgy+-u$bBxL|4j+krUS$TZG?fd^qoRFXQeaYTD~1%)a?uA>uzOJzY;ca)Vv`mru-mz)+**3gR%1Jlziq3gsM#;)44?VhN9^8a2&AZ>42*Whwk6S~Ok>Fys1&3~B@<Vck<NZLhChPWMblzC6FY;Ub`U%vurZ8n$vK=*VqOcD3E&fO}#RT6xR#q#&>#BADM`ERsL0&J`V+3~@kwUEDbfvr@T94M2*lnVeO|jP)1&f`m&%xEOK0iJ2@?2pWRGqF!&GBM8@2R#^7Y9wPm{R4z};DS7r?&six`S}@{VpfyK>2#0Y^i78bok80$D$VSg7o;%=fw3kai2jC*Eq$AX*uI005HlV-BL)!xZz+txuY68P^-r_Eax<R8lB~ZLS^?V^WQs~lnEtguq1+dxs&B?L*kJtY?vHz#^8vIsXUICYXqn3B36f7uq$<hRCp;{ynIK&N~scbRf>vljY@(5U143FlIMbe@UwVb~Uup7sl!m$0uwm=HBVnNAjc7+mlA!1-<KQM)p6u*DcDF(YvV+>_8H!$Q%k;MdM0P;IYmts*3YXvNr_;D`wHFP*p%m<)~miHs+I|R;@uOk3CU`AzJFghxGAJrnM|Aq~G$8ej?a`Qim>(EIAb_zRaz+)3bSV0Zdv0IO3dM6S;&*d1j+b-q6I!k)$dMb!OHRwcgz~`O8N}pbYDZ;uFj6e2!hnV8&l)&Hp8c7;;2}XE&j`f#Smt1IrWGYdoE%VgtvfofwoOc_Y;Y^PhQ--l5M|c5d7}e+?%WU#zPDiP@1YYAdz+}zw2hZEbVD52LYBQoVhnw9Y9L-CYyk7@4j$tTcj>(aU;qwqAYfu`RL8QL|V^D!yx?`I$L2)#=eTM;$iuXz<T}78n5*b%|ha<hKbFRLcE<Z-eMqa2H#HL>2+GP+{ET`CPg7Z=fG`u<Tw~IO{(P%QM4FtnANcha0FyN`ny`ZFyEd3r$MV6eSP#ZXY!M$Hb#OtOBgeNG~dx1huDQ(u-fgah;@{}pnSy0aO7(y?d=sM~Mb~q@?TZ<zDIp-!c&q{NXrekGw%|eE_3qIOFTYT1n>gVqO0jnLvh{MLl18Vrm3uyqkBqy|@7;QD-z%5;E<GpF1nhX^za6*bbCMK98!Rbtjuf~sQGT)}^gXH}1?B*Q=N-Xb`TTF8TlDW2OO&g=&BmGV_M(yMGVRZb%R*92j{pZNnFt_;XlU~)bnMyg#nW&_lW);?}`h45%(!NYGuq9Zkvt{IB#7%WeHbdL`3Q#NykBL%Mme+MF$SuwYI&rIQbQ~<oqgdV@G3njU<i6W9TSa>$6~pW)$SPYilFG04j4bC$H`*_w1W7iyANSJ7j%|5ve}ac_Zc4_y#_0qpt^;Okn1tX%ZAk-)H1hOEJfCg1T_u1?w?94Wnt+IhIX7^%OqP8$QLff&f@l79%h+ztF{AF-_h+@jWp>XDq}o~oag?7%wL7AFDZ*OM+&VN@ZD&mvW5|-x)b)oBJb{pDg+=p$_m~b~X-~CT;&r&YLcb^$F-HFLe+^%d$Nb2QLed&99#Lg+`jRhN-3~z+nN(Hcq$PygpFsp3{HS*fOD-V~LAE1M`!8e`xfINQbipXSd-cy9CxXp?)^z_@+!Ee(5(o@Zu71~fmlX&6cIroEdX$zR0tOyOQZ4QhCy*n3uE?jOw2%i7C%>DC$B77QFhD@E95cG#$RYV9r5ol#?9R3Fq}@V3EW`9Ste^L5D?Q*`Dw$vnO*lzwPq4*>m#$74WC+g)t=*6pkM{F3fU8Saul+?^TVNo)bYkGB(JoDWXC~<gJ|a>&3S?UK0Gs&>0_B0xiJ<|nDEwZRfS8Uvrq&hCNFjJR-U<BQakjVl<b!XG;Z}kva)<WbK!y+~;0aRJ7EjBWs3AW9N|ny<m#JoIVx1{Sl$}uO0O<@ISL4p58)1Ej(^2$#7AzCd$!K2eBN?whvu1XvU*~pl%IM)62$=%N&2CBP79b4AVq|ZOMz030T2yoe9WzE*oX2bpUjd}a6YMGzh8G=!_=g_HI%$DV@eAwLWC{W5!TSPU-f>KiQrzlME}z?rgO$g=B9Pl1K(ISaF%|pZG`u6<c+hoAkR3_N-5%y;`f5Y;yzuy<UfC`ju2fkfzN!6KOILuFD<%f`^V<zd!GU0_t`fUnQ7uPj3pF@@;)XObSQn}#a%?P^hn*KRV+K!g{3D?QidXC@#Lszdj2RTUQw?Z4F+Ll7S5r-Wwz}pf*?*tO@a0IfFsKu;Ev?G!6%!?_^nCiFkhZirVhHY==b1>pe~V-??T?_uY>Cd|At>MGw6)s(X)CO%>!**YP+WJyrQ(lMv#*NBiY^GJ4DPfFJ`#mo{^XYp@~KhBU?=582VV0DmIhsjf(ngQ8np?N#hPFyXn|>`u4U|oU{bT(;;Fq)j|bZfzKNZA$VI!k<#-|+d~G$+<6-OAnJG;Z?b-wBPt=VgG0;Hyx3OI2*h4$X`2TE3WM|~jwIA<k5OcF}h6<KtxPGjzl(Yc=?jp1im>wBFmE%gmURdA+T0Gz8+lWga1)K{b&ka`14yR)W1SM&lFA(k5e&&GMy*B`JQ#}i+ppGjJ3b7XlWmnTm!m3UJEE$5gZa^U*7cK!v$T105!Q$l0psZk|m^wHi*<RWBUPeYFuxT!79J3<)UyTn&j3|SX4bei#Yu_xN#ECoAb7sew@MEPshiL)cqyq<nd<_z1YEYEc$(>9c&_LfRK?ROQGzUV&)Pa><UVBvS5w;Xq+dEWU#5B|C)U77=7#J6yow&^)u?{QdUlzZh?f}F}T`SeBio{C|^is4MI>i^8iv&bcMY^EZtYba`88>nORM)tp{BOf+D6$d+4~KnA^^2{$WC>%TIm{!q=$E|n5sBGz?V1&-a#Ca8Jt&__q)?1=P4y`vdG+JAO=6R95v7`)o4SayfFCNS>Om?|2)VwQ4N;jv!pZ8@mySM*C493`e(pdXC^54Ri^AXH0g5{DJi&JpGH0I`!0EKtUPT>gZ;+enTcH?+$+D06q<@=eM%!hv*k&;lQAzD7Ah84^Wx0<t7}IM((?8x=CIB(=Yy3q-M=f$+mU;3H;q3AGXdGKvys<>{GYEk)!^kp+5wmkRd@oHj_ffNkBtz?$3Wb84v0v=h7aR^x)`fR)*`S1xjN?N&up8;^`V1}ig`VCje<$>{Y?m4ncVedYo#+HR3RMf4&3EkL7K)IeMNYbjtrK49rSOZLh-ZwbUuf}?-GHyxl2Wa>W%`fGp_mxQO`LKVBYnsxahTtz+;+~Rh*WpaXb1a7^#KZ?&CVt+N;#7xVPFVJM1`b*QR#SLUL(C=!8vWX`8$Vuny$9|UcJvLm8IVx4CZ`5<k-Z}h)3DpbT&7R@PH;dBuc!_2H&aB$Yw4XJOlqIPA{z<wRIbGU=YV9%0_?#Cf{?P5qlMxT-I96s7}K-bdr2tH_<y|#LrSPk0DFgfn=9`!D?)L?G^)kFHI#>cav@+E`p(fG@NttwdO$QwY&4fFIvjr+>L?$auc?`2OTk0HlfQd2(z^d?jgIXLMt?2I#7HI;rMJp<g8WuXPg%{%l;jt{0AR-sluNXwDP)tCilq(2gLeK-#P~TseNZ2>ISsRP(rk=fwA$B%FGklyY`lbSbr<HVI7SkEnp4VOW~vB{QCA3gWn{1#EQ#2BYpYKy5ccibB^^*4rC@Ox37)z`d7bNNJpK3(|EH!>7Sv9HqwR`+b+eRwFG?&58{@vB?O%peD&T8x?nn4owu*?^?pzt;GBS=Ucx#*RMDR`_x@mss-k~7P(zfj_GG&k<cB%Cv32+#ndCK{_PRStQRa@K=i<)_Pm~xYh<|Gml&(9fQJxYiub?IxBSDT%<GvgcUg{ftsNdx&+cl}*%0?z6eG?}jV-c}i=Y3VjC6Vd1ZgefVUh|tqJUEw<Ltv;c<Sf0(o>u*qwxjy&db2($&#h0sG_Vyr6h@NGg^dNG3j;2{uJwvH=YF?eD!0#9hq%cjA{yL@PL~!<9Nb6>K!dx-ObVqV`}|#l^|_S{!CFqF)a03#qswTNhBC`Xf9DV{E#M~E$$MRqPM{=J`|X<8>HCLBnl}1_U2a)1^Hy^gbMzdb1Ed=hl-5%n%0Rk8tks?v&gJSco6F~O9{>VVXAb24{9|JKPY?AVz6VJ(t(`U5G+g7E!~29Ww>4m*OH?Z9qb@PPUIa~z7oBl|tQeyO@Hp5UNtfv@QK+3Jki$9qd|Ut=%E?q>;pXkTki9w>=7j1Gl8L2{)h8{UW$c6qgT2ushR8T1WFw0RV7+#+YV_5BFX6ecE&7_&{%(*ZA;W~#0g?!A4}fWHW+<waSPMe~a&l6cKI3e~73iStyA0N`5Nuw7Niv7u;VB~`3cs-;e!bWYHOI};-tJRn%A6<H%yEH#>2}PqqT}xN`d#gSf&bzb0?5lg4p;_h_1tR*)!k;|vX{Ah=JY;`u<g&Elyv3=!Do(IZO41&*Z^zo2NbFg)Y7GOF=XM9iRQSI?wdg(8M7B;uuur?<;({dKr{jTyTTPtdE42m0PO_l+UoT{zKOdp#iyUO%`)*#euZ9z0D=?Y8iuuXZ@hIa;=7QCYB}8$>ehuYp8Y-;3?+Y8d9}qF5&AdZA(avFz9TI&^hiIhBh6$%-fRb*LkrZ?eo2Ii-_wZZ(aoasiB6sFZKP`F_704=XOpSQX1YCwqgIK5B%FRGB&!l#CHPD-RkrLpH~#CcH{DttiV+NjS(V|AdZt+)U25I{IWA&M`RstLKqIL9wN~ucdV5}iMqpdE>I$!F3Tig-Vm=NU=<sOYj9)>p-<RL<#{L`LvCOL&otv|#3Kx!;Hxzk(24%VLGh@^{hH%m=pjkJxIYM&+ae^GgahCz@OmHb<t#?WffiV`0>o?e24x~j_E;Ju?Nj{~ILm}mBRnvs?V@31%_D;_&+gqcs66q0u7Tz^4+%%gnOx)GZO%YykA?RT~ad`h7fXcp>DyOurJOf}~>nhvDYgqZ7i;AE~HzUEddT>V7@!gRiCbk4C2%)DbTP_9Bq0#cU?Cbo_0K9^c!1RgtMwgAuDkL88V&zPPDvg1KD~xVcnN6EvWO}rK=kME@touX^gY|uMnF0qIaBdo&b_!d(u!0n1-2OQ{v^X%SkVnO$_m7Ta<F|&3=p>nqG#UH!?J_P&(U$&sA6Rs~su#<JhaobQ#!vgPa-R!z7G)q|ayrcD|M8=((8`9!eJp`EZ+D=6*qw(aG7oHFdU-=o+T$AjrzwEj#gK>l##xeyS7(HeKoUA#x-gGlY_Qtw#D?f#UQVwLY9XbJtbtffGO9D5MjmmhZnR)ds}!RpgjNfb^uU7wm=DQF8|?y22)+CIH~jb-pBwW`1ia)Djt3(nWvP2lNtv7>hDP#4xJq|U_ufqbZ-{VMM17Up{boY1Fg(Sbs=nxw-CEd_HpKbl3H<Y_dk(2*9hR)sXWKhC3jC=EAPT+7PlR#;)B<@cXk-ms1>u`p^_yu;cS>gv@tE&|0yM6ZtEmS&ta~&c8f1WK=>`g>?BKP~847$`r-1cOa1W9yiBEV`+>q3UGlW5u4u9VQ+7?33%DO`Vd)ad|1@SpRw@1QB&S<cQ{ZcNu;t+^|`Uh>9bid+=Ac%GzOeJO^fI85VH{jq__)PHie^>PWndQ1wu*K_;ypfN)NnUkHnN%zWXh9nRlsfKgwlPj!V$4|nbNcm<F2An*tk5X;1nKUBN{viA&67o~C!Q%z&$askib@snqCxax0WD(M#Ppa)m%C+0KNJD`V@0z5ch=j=oCuq@ilJ60@NfnGeD7g&vB&L~?)Ww_iujHghI(nEZ}s#Dcu~9CAb99R>`0L^NwTzeCc1bAbvUiXmsr6@4rg;8uH}0EO3>z3Mk1Ja^3vkktN~Yi2(vV*N-XW&Wj^;|x@=_D>u`mK42Ju<C=EpQ;1eC_2)3M#Cd&UMz}VNNwgcm^i(!PPup<J2auxh}SM*=d1j7{n1kg(_3L)3;^QSl~!6TH+=2`(UD$Zj_d=ahLTo4>>MHkD!JE|Wih~PdQ#hxb$#cJ6euDPaCe@tpiPG@+>t;d&Bw`U!eOe*#+4Wt7FqR$R+4li3tCK4itSC4qF>(c7sGrRJ)x1K&aBAY4A0AHpawdRx!F+ZkxtM$m90uS)hB5)S#mG^-lmQ-`}gYI13jhR6d+&di{Y;Vfr<X@+Sm0B>uyf^De`qjnqavl*sLK0E81{FAuaIpfV8M=LUGMrn+2FgU_$b9sO{uBzgrFIA<*Pk#KMKB7Pu}Q?z>(c#UWA8m8mzdXa-hD1zmxQXsHi;CF#UMwvpEU`03VWBu<pG=t9G!so;LhsY`@xeK#0WTyFAT`iH=5gPFl@II2Oo8~(7&oD?iNYXzXg#5cq<c&62d`3yB<VuH3Qz@OH4oMxjh76cEWIb@H|kPt}vQGYrd%9%ET%HXEt<tuFhYaNr|&gsS)qfBKGh*1cO>nO$WowX65W*vTVY+2Zr+Pkc?f93shIB3K^!5oA*1fySKgHu+obYSP9@5Uqg9TH0F_}630^u@W1~SvgKp_l3tTg&h*Z!5XzLv<wjZf$Qk>CId*BvEmZzP*fNcN?~a*<$!ZGr29?J=X}{i|`A;A=awN^;1RWqbd?j!b5o|mENPFU{1Hf5uQACUJs7E#GrDhG^NE}!F4^_MB;A`>paTDcBx$MTd(Q=WBD{JouP#SOn2u-Ud6F3`&gV`Ra#G%U0=qPpJqaSvH3iqbAMBk?N-J(WpR-^cKT;~j#HxU)3fu^r^Hu+hN>o2LR^~7UZLUHwnMRf4iEn8+KfcD#1@|8hXiYj%1>L`uX+LxLSgP!maYnO?IeBo)}14Q0hX$#0jxU{t{oUbOU+>vWq1e^sKjq;!rQ$$lIXq<^wi<ZhfHks<n4HJPQ?!2d4=}huYfn8G~UAE31#a=~>6n)6MU_4y0o@wfVf@WB1@8~FFmq$0d;vU`S(jWE?mX=ui=bXEf+|Cq^+S3!KMZbkfxnqhNqrSZusuQGH$2n56I!X2y<a}pP`7MR>s1&9{IcOBdpP{&0$hciomLD`Z-ZY7}gIQd+F0)JMMlXu?Wwiz@Y2L|LI=1Rcht@@p)rR~q9OhbPRIP@-wG$aeIUBc6LyfGGU8%k+46gxI7U&fw4gy{BYZ6L8obH}WF>SC0=%d>WN9~GZpDApR9zJXxEp1w;Sx~G?-|Y6OC927%Dg<x37Xy;dCzUM>43l9cb09L`RU5ezWiJTsrHkmMi`9{V3Dcp;fxSkDZn$DHV1~fiyq(rs4U^~YCBhV~v*^e#)rDbi31cbD$Y|2nz^{Az-94bL=P=qFv$V9k0-;553t`F$5aYAZFcKT;jXl3^3F_45;#0}bpcC|%mkmCt*@Le#mWuk1F%uhZlezuxbmFMRTCB>3qpW&vMq%_Lb>$HPXM%L3{TSp-o|Ac?n`-;Aw&zSmwBSLFWi!nS43qdXNo`wqGFi*mw25T^Q97*Xo|i64WsWqJXaL2=_}p)fu|c2B-`jZ^YV#mCd6w>Ryr!0-Ak=_6Pz@o8X7H7DyD~+UvCv;7G3D=^Hvi60d?)Qg<?R?_v=v^3wgwg$kNTb|c%hKcPMc8`NNC(puP(TtG7uH3Utu&O*a5eK3@psi#4{|xN8yU%A+8i;BQLY{rT6}jmfwK*ik8T;2YlYNVT$MW*QsbgUrAuW<*?Af3e_P{LeqfZfq+fQYFL9rg*_*zAActER4UzpZ)crMhDK)D317SUt-10g`<ZtRM|*92%6g+xs!oBT`vTo?iayQs6h-$^Qf^k_*E_dWUT~2lIeGW~rH=sCrOSsxA2YsT#~*<DP7wHqEmjVW=e|g^K<{)g(_`8rk&HQmkz>`M5gg7yBPcob!NTOJU4XtBOLUj0cwrqq^V>}r#Z@qp1tm?7gpGbPdQ<SpnBy!~K#@X-e;GiS+nSWfd#n3muGkMVNHG@S3GEq1Mw&dVp{tmIrwS1#7sbXM@9yaa<tW4@s6a+CM#PPoeNy5!2)(UeoyK?)kwis1_0l8}FrI*uC3=zHSF~N^8v|X;aNV=P)^V4jdl!cVQ^|R{gi4X(Fdd%JH2Fvnkkbw1UaQXfgY!g9eYm|g$jax+M=WfqHK=1B;XA}xGQs9Bfb|k%M~Sa1vn!|6++YzvSoYnIm>!;L)iV?qT@}}1e3c>02p5swkVt$Is2(|*Z%i<5T&NpJ)lvqIB%z2p8$^5rvwhS|5soIzEjUi(8a#RMLxT4PP$Za~2u>8-P&gZIEJRe)gRsKDIRMvNL5YH|5Qv@CkBsIi&%a+q-}fdK)H+<P?}&!oQ5DLrnABcR<8d~^l>CTXOb5bKH!bu>af~4CL%0;C@)YmMT=8nDauwcWlzcRM&L?Y3u(^T_kNtLu365V0)}z8?T?g|ZenwJWH*p&gCBc!o5P4+b>V#Dht|KV;sD$O~j5>)C{)iO{4)26YjJu#z%m<DqJWBaVu4i@?Vx}R>&u2fbGq9W061s1QtWr86b5slXz%l`?_F@|6!@g@13vB8Y4veqd2}lo_yiC&Pudxur#T*us|KiCtb@BQ!>z5@ZP{3`^gZnX>0?&h=r3nueHUriWc|^>hZ3gVp+LOhf_dS4~2x1Gfr<q><1Eyjot`+!MZ)~1s`P8f~z4m{-lg+7r4*M>pY0Yfy6g!-?X>3>`_apNkK&R7WjFHBab5?7r7ppz!T6A<<yY&&LlOgG=Bsxua)QB5~Q(x+MxM8~>88&(!1P`ZKI>~&NoJx)tad`x(=H98JeCbs_DlA)NXAbSk7;w`}E501h*~C~pFqP^A=2+_S#LP3jr=(P&UUcF@08uCtGSK+nA$VlRjXlcfS*HI|)a$^Ih{aX0!qPfJLHKz!_eWDyY*YC<loszf$>%`a<`LVa8NF-wkaw|mu`C*<c4INJ)2^nchVSMB-RWf}Qi6FADRzgI|KYwh1e+KUbkpV2*tbA)oW*<qn{%w&FSehcW1J|`E&Tp*d!k=G9LHEbxtw0;O(iCYwqgI~i;Xloe7Glmr~#-(ohPdN6nQ%wpmlV_Dgyz}y0MT@M{tYB(!Qp;PF{9SrI%|*1a`jbab><oTwy7YKxoay<%6TNSYS?^M!}#Cpcognz&c_pHMNZuv=gVF*zu?(?f@OyfWq5GtO2Y>7^hyfSQq;oR)MrQrg<NMH^M8<18w6cY5X!fuI%taDAAQ~dLk>(xjSd1I$$-HUHQBeYuq*%{^T1)+|dS>@5V!Ixxkjyc_d52n0O*uFb`TrohGIg7lT8Z&WmI>J&dxBr2iPwXp$B*&Cq_8T1tS9`K6q&48QG%FZltppAw?U=%HMkBe?7JLhwL*LG8?8A+Y^f<y@+7%wBUiXOvB>G9{g^G{D9-yzMX+>ve8SjoN{T2MagF=3fZp>6wjC$2=Rv3Ll!STF4A?E}YJMX`<3gWRPex)7**N1MxB@nJM!auYqZ<BV14C_#4%?))HfHb~ZBHIBUt^$Y!2k9y)-FJym8y?P{e_nh=j*!*^0|QhW;jgRi|StT%u8A(-m3T`hU;seA<nU{?q4)qAM?-zNTI6buY`0Hhxx(NgX+wKjF@d*ADawc?54;Wiqr=-hOuh&uy)h}wp#=O2>3tlUCbb}>*7zFirk8tK#Mta2j4I&h2D4;hmA>n{Ry3G0z<TE}iRaueaGHu$qgbF}jzn?iIXnW5=O6+C_C4Ai&)WrUMBE;|`)<}JRA^xx^Z1EB*RB(})OT?1jBnQS*)ISf2D*&A$e5`hl0CoU8`Qy5I(dp{hoYH}<mC@|(97On^;q7=+vS;>KepoWo8hlFVJ$f(NwW~lReV<PVa6Gml<LSj6d<#t}qBhrv%qIf_?#b$Ytss$w5G~<)qf+&sqAov#f=!zO}$mZ(HauKCp!!RGy;`xgQK-`tyy-anyYLw+fTP{;ECM>vt^-fYKJaO+X<w+r--m(MS5A2$%Rzad8m8q^F*=a?Q(^bhRt}}MljZX}#_^=LzxTgm#qy8)(E%HPT0^m>W6by;YqzE1sXZ|qj?-Gm#!8c%j?EY;LG9O$7$#z;qqQwb8$1JtA>m8o8F0^N=gvvn`&l-QD3jWcpn)?pZkffU%`U{N5a2rb2lF$68X6%q1ik;n&OyTT&=$1{yFg`-=@hG>P+$K9*Rt0K4L&?;NP=fRuruc(|GR8`dnyy^2BwD+d^gkzAi(msu+YSb)3dnuuPTO@&#KQ;)06APGTnCh=CaFiLv}ctm^fX??Ovu;+y8bY})B$eGi7z;TQV!>sF1eM_<3k*b3D$mcJ8|U(K<_okvarngawk6C*Ne=?O^9-Ynai1nE+flznK4Jy7M|ByD(n5NYds*j^F(0@I8k)DpmmyY)RhXWMXRZw2IDiEe|WZF4wE+`7*;#)j7CB3-_&4D`?q5!Hi2prR#^HcH(l;GX2u6fXO2biUG*Hw8a_)xFZ#VTc4I?oI#gT|q4V^JWru!|Ek|+0?p`^VAJ{|Q1=iD?RknsMa|In6k?HpNn2lx;e%!CI#1>q|m(a+(js^W0StXML5df(QN}D3U8w$p03^xMH4NCR8;Ua;>Iv?4RcY@zlzQBB7owx8GAWsagV8_H!j6++%tZF1=(3r~fkm`!Nn?=Ok>d-OlB~+GLRs$kwy{87m6=<9t&vjg=#JxpDN#^5wB_ck>gmn!UBQ?sb12Xgqt;oAt40HsrXk(jIFSWW;*9+6VPE~r!L*xDs19i{W@XYNO>by3<3s}Tp)JD(W;X@y~xIxChi~Lo+9cXSzRqyaHMK?|>e76^{ASeG>Q(B~qCiND9|7n2-f;8Io1X$Hk?}At%*faEK9jaW8p@+07v>r!r|8U09dM50qZE6|erUR5a>r5JLPahRs>CRQd33zZUNl3Dt0^OHr1ST#`{JfnpP;Id&cK2bAdm-=GT%)L<6E~j!tS{#vr6jzO6eKw8@it8XPi8Q?Zo-MX)rJ|cVXTbesm#vAu?khIc_#@AxDcm|UxgnJ(`*@)mpm<wkmP~23gw2g$Mb2T2~pjMR(qfpe!jawc%$Tjzsi4DV{oprxioUPX8ArwJ{H)m1M}{6Kry0}jBiINwv|c~#RxD(Lm+R7Dv@M%O}YLQvp$c+F~$XEt+<vBm>SN_P^}I6<Kt?`k+2gYxLUc^OX7dp!v{TCl9PRCBWtQ1Xu1E_Y4?UQk(&HiSHVHNETJ3qvPe*Y)^OyQ5Axwfc?ZHD{N*=HSlf0-GS<ZJmO55ngEEB)Xy6f>O<f_z0mJTy(?FQwkjI*leAlC=Ilr0CxbXn99g0g{Xl`elg;9$>0*l)Agq7S69SdxpMRlA}qHQd-z)mu%s*iQHU1E^*Ayw~~rK$;$Cy|mGg&>)-;LKmXB;YBq<DN!K8L2kVK`BY^4sY6l^@bGrEx4%&fOQzd2@rSEd-J+JCq}qcQMq3g%BIb#U=S(^r>;bVtS+m%{jec;1;S30kKi+&sFRQpR~r&d33CXqp;oLQAB($62_zVnqAdH>!Aypy(+Y6d>oC(9($t|H3}OnTi^B?ZL_C~odO1_)s?Vh#{xJ**JxQno>|n+T0+{?NIkk{IO^2k_TZz3HE%RgIQ85876(EnTeuP1!gFn2I4msrEjO}jmZD3eRvlT>kjOA&D`Y*SltLPv+@>w_tsp%*uM%_}c@dS9D<PLP0;K}2q4HgyF=uCd{b1;E(G;Id1z<$J#5NRSGl`hY6p52K9lXkO@0{=_S*+-WHr_-i>AdQ9aW-KsD^{EK{3FX+K_J*}3Bw|zYn<=cBk;g{Feh_0V=>6ZsLO%d?loeBbJ+u$;yN%;r2_v4&E&-3DPE~9rq1q#sfTd-iBDO>2bZZQ{9Ytw<12gEXXg$k=u};$#4<&)K4%eb02d<n5EgJ;kr$0RtQXEf;&XJ+gw(cwSp^-AJak?XDI_WE}hepvue;Z4#v|uRyF}?XInU9Wo!tTKP^K_9nxu>n+_Y4@p{X8s{i<1(CstT;2<2n})*y06mbSzT7&16k)u7J%@Q5B~H4UR|%B;$zuxiSR(y?L`5U52W6jSf0>3CHscFM-i4vw6c@UX?C^I;Mo%CnUsUBUHH7G%ATDv*9`SisTFLn{aVFcQq)3D|kiECnIk)<*@Yg>6BP6kOc))YM`tUf(*tqs<DKua*`GdeOZ>9Uj_J48>V}}{0lt=((`XH3lguoE->|YrDy+t$D)M?DzE9IU~|HAB|xoRZ)&ze@sNEFu9wmP6{8E}SE;V85*dyCTU*ib99r(>T5e=7B3hYRRl#WeKISd#i-eSE0!ou097)iSh}r;Od`dkEWM$7lG7WWDgt88HL7**o?;Z#RN?ZNnYcuP9us)3$!Fhx%Mmwhp^oZH4y|l77S9;4tNN_-FdKjhN6#hWC0h|G`0aVNwI9FoivE@5pKy)^61Cy6Nl=b~<Z5uqm1c<hEm4SsF)aDJUpeUva5q$6}SkM}jZvJ$S$7ApGuB|n7=&o2{8FH1}u#>5b23>&<?K)h@LmTc@=Df|DR0$*$0(k~w7?x(}b$CFjsgzm-$^;PgsoJ32J-cVh-8*Cu?i)EDkU}-eL~JG}2cY$b2yZ!;KrMO`LJC%9aFr>$l8r}yybNFTP)w%Nsl-Dl`suf`-b%HYsr0thMtQRNa3!`6Hw?J{@+m4Y>QPP^zx}b*xc~Ya?A*n_v;IFR^~h<ILs1@&3FXO=It-7EmJT5SjsX9pcuJ`RBFQHT0AYl3eLM%QO~jXr<o`-4Js|pVuPfIFUz3o0V8Z-=OeMxI|8Y<!W+DNS60BGu1$qJYt_lK~BM12!B9wy82r89WUSC~e(eHFE(r?yYuebjz4%KfV<<qv(-s0I=XPu8#xCVK@gaI`7D^HaPKW{eTc%HDct+<mFixY)=s|ztWiRdPf!CeayxBx;MWR{#ZI55D0fnDh|9yl~@fch^r8bmOIhX)T2=RLLX2AhQqFjQ5_4EM$A<>i#Voqy?DkHtObtdg@lGSR_7+>E^!^+GB!SY0-TJ#Xv67mky8cu8-%oFda}&P?pWLi;8kFY5AwaJ{aPrG76s(7z|Y(yN{EJqF!ZeNH(Yt8MRV{Kb`3QcCOB?-}2;kuyFDDC=8Y)QmYZ7`wnO==VjVpZVt?zv-KIg$fk(P7VpK9PVRS7BMNc85s?XdgtRS@w{Cllo*(l{w~`uD3w`-t%_lbe!koK+1sfKt(BpjrF`kuL|ML!R($(j`k+c4M_dUjyd=l6@T%`oxKrPUube9tvy3@Pj-8a!nW>p8<M*vbB$tUSP;w+fDD13)FDRn|KM|T(Pp>FNL|FMfi><VJzLE(CKHf)(iOx#kCz~iy`{QDlXlunh#Zb?&cTj&RJe<?d;dIycI60K85k5R!j@16q&3Fx)@z{0s@sUoS2*IUPl=Mnp&Rv3+k({aA@{D3~RsVMcg34*AH>*rI;u{x<8P)cQZa~?gLsQDg$$f-s?@%vaj8=D@Z;A5)DTQeN$!HA_ep+jhBK{N8vdZaG9FwimiOF7zGDeg!U7Af{|My<Lyxbz_X}Q8YdI`}Wa!$)7t9Wj--Z&_s<>k}z+heqOMFt|Mh&BGjbb>c|DYbWOcaYXT>MLU|Qr;5{MU_JyvtzP;eaofL%3`fQt4z8-dMP9{3__?bBLE=tWy=39p)8@zmpG**Ul~QCm>e2`#ReJMBeN=<{*Sp#@?K_bH#1|ZMrNE~DC8QAhKC0wDlv(4D1lsqJ-Sz0(OAmv8I%%hwb<$b%W7+BDnM4*P6j{-kXM;jI+<eo;8x;vKSAAMmr9>ruVsNz=Z>33e5_7<zj~w}5RfpHNH*Lza^^O5WmB<Dhh#2n9E2bsY&sh%LVNg-WMiUCCOA2p|Nhq8TN7nbYaOg?SUF+EgOHVO9IoV=2<<xD3i@A>oRmY}8m3WBp@Ia*;=-R58Z@w=sO(y%{(Zy<%3nW!q10A1oaLp3gxX!4ZgE$^h4G~uUY3c$8~w7XPFji9mCFDHCPkg_B4Ud068x3Yi2cuxw$2#s=ACdh^(%!Z{&2oOHrCgH(n$YfC$(<d-hU@eWew3yP`sq1<kKe%`X_ec=gH0|cO3Y5{CMRi?@D@)UWS8k4vlN9lc%vvJ`i@m4u=Vlzyxfp7g&86InWD?jQ{Y!kwAvSF+9TqM@9z%9q0yg4G8@c6ciK+{{(x?e3y@F^2e{V(0*XR!n^<n$A*R`YarEV)^Pf-(FjE5E00Q8B}#BOcd`wn!0It^UOxZFOOl5e%qls`5zu<Il_f^Z!ZM49$wxFP+cAn`?v8Uh98ibzq~?%58!gMSK<WeC*R`w}0z=|WDlJv^Ec@%1W#09bU|!}^=A;yQ`9w(~eQceU2i#;Nqxe>0yd>LOBh)n^?8cY}OV&x0nI#{ANfIf_OyabCE>h~fzqP(u=U<PQW6xTu>EQUFad=v3F{SZqeJtZ02h^7}SfYBQ*%66zn;Wz0)8a?9eHXL$;E>;7nBMsukLTS4n;6IbLyu>McrfQOY2{BTrK26n@!(0Jtq(c>-;oa9jGC}Xje1fD_2J}RiHt;EVqi%wX;E6Lts7uKtci)qqbSQnLkbO^{Gi8^snfgX(w2%)WXobHoh`+etilKS!-hgs2AdG56d8LZ2ebf_KmZsTj|jx!fG`#fr->Zs2eiS6REiFT2;+rlY=-3^mazykh%hiPAR_~UAOShu7x!N9Pi_{NXS|2w)mg^*@Lvl*#()i{!MYaD7X4)<pkmfjoYuuiHt6QH?)qfJFS3ZG0;pGb0~t&)-#_xqK?L*aSw{*>r!CR+;m#Yn`lRkgPS=Wl7At+V*DFzDIsx;D_wdV@6$d_trwY6tWi~pX8BIZ%RSO;c1<;GCPrf0>*eB*+T*O`LAyRr)2@Am)kT@8mH4yf%H|L{uNCH7Ns@?e~f+b2glTt9myBU73%puOhLk$!JS}gEyL;=DQh^a)$=o{HsQ%(aNpZB~04~UwBpI7+qa>18^!fGx>gPQPh4fzUI*(UaJj`(fp5mr5*=)fF92~GR!1juJc7@=*r5zWU}&Q)b$Eq<vbWLz46+0B^43B)zmDR$?<y`GMbV=_8CG&uEIdq|L^RT?+%x`0eJ$$-#3Weq54P52RcIx+H|^J=C4PI&U?kUANe&Y-NuE8M{(&QL)vWN>fa!GDa14v!_`?1t=N(U)h70NX$g_ZBGfwg{l9QN=hGV;iU{bxB<vw*Ih-TvUqu!LP_5SNR5L^gHY{#mFeXyH*mhC=khS{r0I9Srt3%0%+O(mFzbw0^eW78<aJhAf33aD^0~_Sc-q!SPh`kR*PEYu6U<C-J%x?9|o4K{ca)vbMzq?)`8h}PbY>yR;41;(H0drz(CaY_GY;q{2>g_IOK(o-`}Mk{vs*J#@lj^#GCz{=pY)@vwJ_|?G3FDsd$j%kW`D($v~Jvf|zsX-VtuN*GPh7R&zo0U7gV239>0=XPg25QL-8LB}Iak;&8SJY6$j#QYJNr26q+)_+$l!dP(rz<8lz`CthL1?Q%RZ8)XJmmJuBZwP*z#Cnx&Un^0s^e*|m{qm7lR6Mo1JinuGn+DVfT3K>iYr3!cz?h=SrC%I0yqMEkzn1*x82PMmY(EIT$uvkto?UvyB_5gqn6N_Upv=HapIG**)!r1FIL9^H}fvlJ|QN~RzSM9oJ#dW!Qn&oVVl3d#?T+@XuN$f={`QY;S0NOyR$F-xH-J@8JD9(*2*DeU!>5n|EJ4OsrYrEFNip;XCnUIhC#rnVuMvUA?G&R285*};BTrl<(=jTtnnGY6Vr7N_q^QP+{=_$nk(GW@I_d3rfD5!~J9s0_sPL@{WlOCFN>MZE@Z)7;eF~hTnI%LH*A2|ftU=jq+r9`J`Y1B8Y19J9)+X|>NQrZd|bI<e19{6hH!WH!x8=h0U_GMCE?}*RXZDGMOUk$)3fVsnX&v>s%s@YjY&L0H^Xs$u&m~B4YAI<zw&!;=^mLz>An$(8~T1}Rtp}*U)m2X6Al)wqn(Bu#(p+gnqc|<0C2Pn#(q7qy08ka<gjL$)7chMN<xmK0?{2Tv^cAm=Fq)z|2tRS+aa5OJFf`)iqWDG7}I{N5|@%jxQnow2@ZNB1Yc?^)NL!QE)0R|vGr<~&Mnxd4~yo;Y}*2b7eUkFCKYM*a`5f&qIWz9@nRGzpH_|GcH*S&)^?o~Ff!dz^Y^S)cg)1lm!bWo<7)Ii!G8a2ovXsYZ4wWjZ^7JL>u=|_nXSDX(jM2xNp>0OK1gp8ON2zpFmcpL_d3u`Uv+sS8EdD$#hmSJQqKz<mCFO9KjVIWf#j$vS{e46np1b|zD%`6e5I%hu{oge^JHh<PhZrR-{j<d0Kh9>tDEp!{g91I2v^=Zw`&!yIOb77`{0^P4u9(7Y4)`xUu(%>+z?K(pg*qX(ws#5gW&QN>uni?3+-DDk39=KwZ<XPZWkSPjvXhuOkj=r`S3fB~yI!!2HLg0z%Xc!&@BnD~t&vnH}{MR^;?TUW`oHiwgpz}bCm!nisgNYnaK7qDXA+d@l8PXJ!nAWWYxap*L&S)U;#FvFu?Mv$2*%`K6Zy>amiK@zaWPYnqLhHnS9%I>o*H*7!dWh3zkUVGf$rN~g;k##KG@z&~i;Tn*H+yAzNj~iCL^na%>tc0HTMSxhhg)g60<8K10#iaYHc@tTcWW4GRUx0gh91AW=SPcYAW^~RO&;pqb`BoFMr)bN3pM1`7e!VgfgenNLn@)0Ihij(QG6II_m5w;*?53o3Ei}K<{jUZoYr8s{c%)z<^q&+3Dys|j0Bma1SVOYcBhXo?Ao;?v{*c5rUs9M_Rl;xzfkL0Wp>iA68d7p9ls8-+yv3x2$QcneL5WH&xRw{XEBkj<b(U+1gHNn`VXKcj&|x0^AzHVO+!#co~9%Tjav5)RN8XhbL_!w1J1^>pR9I2VO@~Oz%F@hqMF9gxOYn^lH?3{bQ$JlEX@w!E33$2wWwTy_RA+Yk3HoOI>9FSMOBoCTr3(`1Jxih)0bWSW?}syNq%_KWEiRLM!q#Eujxz*(4}6d85B_<%(RiyP(87tyzUy=R3phCO|Dm}h7WT?UJ-z~q*j6DJrj@{H``6RUTABJn`{0~sthvhu<R_#d<auP#PH>R-6g8L7A3FIsIO4CKwoe+&V@;!HX5k9F@9|;Mw&|-<*CGqeKUp%P`O)xo#kHpirD4GVNJeRqA3Tq7bTWWzEO@404SiH?rv9FO*KOYL>Vz7#X!mC8u9`Zq|uV|>@(NClvx>2U7tPdOIimeTKw~+{D>e`NB~b>2{Y;c^5VJBgvbbo|2=ig1wQE|Oz`nhKwliN3jn66q45EYUSw2cv~K=>ZUepoQ&wcY17z3tw!g@ILy0n*yFShzM&*QDpKpb{^w-xnh%4(OD=UL8y%ZC8H>w77Gqo?c`iFqH{SE@#fT=vM!@k_rD?np0yoeqM^O)=?JVl%YAj;ZNV$XCLKMTO=wV|Y{DUrQr9fcUhijI!ay<6NZJ#~u)@D=b({$zulB!RT5CJWh9r=oN-!K6o7xK4apOck1r`XT*F>*Z{BLBh76Ky776!zh^7PkpT%uZ|!gej<BzM=Avj(ue|dC*~oX`jn9NDQ>SRw}#VesuMv$qBJaEa?Ip5`hs|<{00#!v->`Hmm6~X=`Vw;51x5xAYWVG6+CG*draZ<RL2q%Re4eG@v3R%eLWk_svE0<4F#VS6{rCW=1Mf-88Y%*p0P32PSm11rB$ihR9E<!1eeORGLCO9jUF-FQ^TmRVbolr%(gwY^jRec`Df2D$zrR<fd(|is<_V;dSv2U#R*mQ{S}rvz7Y(PvkqM!(vf<Jz|b{Oq3fc!D0&IUtUNT*3ulN>Kj{AyPQ6BOobE3WZj?*`Sw09-q{O<QV;`jElYe43$gTK^PYj12tq!Fes9uDtl#2s1SMg+PF!(WPlVt-~lVFdsupWVEij-%wl5+h~(+?_t*kZlARTjESz1JMb=8N0nDJlJlU9u-Thd9J7gfyo3ba7+ezoW7urGlT6(sBc7nOknZXjwL3KcoX8mz6<$5VGmzX^ZD>03k4T;ye6)_u>O^-Mx;@e6cdq+64V1FJ9`Y3<8AyWC9MJ{znUa+7rB%<PG$i(Pr1R9R4J7AgXy2j~FHLt^>c3i{20UGw5j*xvnVxl!f-QD8~Sk6f1ZHzBMjZgR27Wr`G2jdI>8SH}DGk=6{7b<}jw3Gr3$J1r-DNx#B$W&dx+XZ?<r6b;tc>_555C9<m+T-e>k|;<xpoF=Sl#K}Lp@@Op?Wz*1c?I<O!;n*C-}nvw!TqR+^EUh5JTv^+(AZAn`==Ieh8XU7l4Xj|(+l$UXc-5c8?h`tSTgt6(2TVk=Oqhrn^YZ&vyszuZp*#HT@u2PLNI^&`uwML`wsz8ou=@*=((oVlVQx`QU#}xFni=f>`qz1y6jZwLN_MQ)F6qP)O=8E=XjCXnfx|eWL2RIcl+my!8A<Ccsy%N?{^TrXEXy{<o>>9Amo_CJYcw_$$32rNM??MS&K`lCnFsiVGE{dy_lisM0TewpLInxWy1CFsE0IM%?>~#=^qof$`-!rSfgdJHaG^Pzt2zvnzOPF30PyotDeG1cE`+b}|D-q#`uCSuiA#C>4!OD$PRmy-6M`;71$8Yd<x4HpltGV&8p*&kfc=0F;gH1&`u4hGPJ4F%4laM!c>H~CQj)qcu9T=y84j^=zFRUXS$5clhd)~wC9;2f-=?45Ph7iO1nAc?nt<Qvb;R4{t{f1hbUMO4sP<Y<iS`OZdyo_l5nnECjy<Pfs+3tUFXa*=p*c=59=@K{DN11^?TrU4aKr2=pL2wEGslr}i0RDRejXQC1*o|f669HnzZ|p#k!gOl&NGfB`OL7K=MF}cjntP9l?aZrb&cAmoZI%C9aF6bv#ACc<btj7pvO|OGGIFZ3I9Hw;kyt!Cou^N$>~D=Y`CNhWRFFIRbC4>?9{O~j=R~)!X!n0sVGICf-}8Pw03O(+d1ADA2{Ua_T;U)|#`PiPe+q#yKo10a_!aq`Wa}oF2V38*b@sw~b`7iC?q7s#I1O+~KkzMT6m%8@nQ9m4XZSZ%+&=4H_KbG&c@Of2aw&;BJW;y!&G^>c$2^R2A_`BZ<*w9pB7*}RW5`yHRPGmp6k`?f^5RAX-W_VS1F_P68KD*F=QJjDRT4^-(}oQ5YEEka#4FV*ply=};;oG4EP;dp;f0w$(1=h4q;dIagSLJh*(@0R(h~=|;Lh?Rj(Y|qeq?}f@A1~f)yi*77cH3lyUWUcB5`rqeQTwi?xs#x;dp2AHDC-dyf=*@)|ImAP?nU#UTY02`HUvAP^)Ajo_EZkz4*|(!?LRCHN-JnD`QtvMXFR*E4I@}Z9!L`XUoticE21UJr^Pu1}B+T7@!{QTPT?Pzcaycma$dS&szY$%286yiT^gXMwO>x{{$lzg;~h4wQNGJM9eV`YeuCt`})Y87yEOVO2UD2Mi_2520*L<A}Q;EEt$g>utM}=IBydBJ67O5gxrJ&N|5<qYT_`%6Q+@x@`vF{>LMKwUykMALt{!-K!phIvMxkq0j=z#DY+wcJV+xh#KlRy)alvF-05!RuV?regtO|9Z*GtwsZxwvg7h5i-SbpkD7rdXHxD76@>z_)%PHT>lBU!gDV(h-!FQW1ub`$m{!2wVc%S_jvrgazbq#mi^K%V;ZCTd=**xfDc0MniSr3KirsmKi`%TlUd*B<OwoUk(`<@*M&)Pm2FWlkfmV3Z0AzC&=xy%aclNu<+>nZ9k{4jZ&4qKVp{`s$ZM%a2#ARSW5(2Nh<l+#ha;j~{OWwyRJ>p#op0MFmjfJxosq2rI}*TQvxPRscEBb*r__y`rnZG1Z)Nz%A|`*TA%`^_N?JM75veqIARWuy+8EJLpde^I!o101#v(4|u1ILcS*7wicsx9nJ$Z8$yaf#o~4=MVr-Q0lqv6Q(vm2uv$R?J_y-erev^Y|US>+G(}wGT0#1+Y!k1=NK>9#1R;%%pmiRb`*xgoxxbR`Y1*)gYt-#5K|q$-p*TC2pqa1@T=%sqy%I{F%ZIA3RELaT=|@a8+$l3$?{UP)?fv^AO^tk#>hRdbO)G>MryLrOhtz~c@ISv73mswP!<^r(NUPCK?B~3+RY#eZ+sqJdlPx(?dE5NP1pDVHTC$2)63c+A+lTMrh60f5#oO!OLA3#D%vv}Xg7uDtj5rFn;|V4n!`s3zUfTjZJl}X?M+9d^Ygbzuz#=pqCXfqSvs%N#YE3Q_-Hyp1x7Dq_i?ooI{tXOA-^B_iM##k?3LUV)C|H3#Cyv71SFL=5CU7+Wb>rHhXab(X2ZanSM0e|WXyz$7MrLQ#eGU~cfhPc-HowZDFA9VLjgEn43bYeNE-;N1zS}^mu(1}gB|xzl~HVWH}WL*T^I6$$|$bVoFd;|1VHXhC{%fR1aK6vK`K6A{Gg><fM`ee8swUB5A0m2wQ=$>%%wxN+)_%hWJlPOHi0Oy8nj&N`0@q}vQ)VAR9cYupbYiFPXd}nzkD4-93Apn5JXkpB_T9BP}5F#1+%ae<wlCi5;Mv73%=Q}Ab%3J#i@nI4a5hyP3Hi#!HH1Yz(r-rh@s6)ZYInUgsS%K4Ri=KCwh3OQA9y?`WyH7D>Mv%+r}u)G{j+`eTV~x#juNd3_stnR#v{EP<%^T4ATjU@p$7O6|J&urNgU>>jkYM_-N|;^)g5RD_PUdBM}x(6hM@AZCX=LX^aiUH5Q@mA7DeY2K06DOL0*`xiA)-QY1cI&hUzCykR*(M@zp5Pm!n|@)Qz7_kC7baVX}B9&0nzBura)m_74F!?GJ~5)73~+BZz<+?f!~f4<Bd-Q3OH|2>EUGk#lLOLpd*WW+K8`p=1Im#ABpxDi3B_12x?kYI%x=93AF3w<4}oN85z=GtxKb>YJ;8~Gw9sWo2q{ggT+t%3m2hrcWCu*^r+KuM~|)cqVd1gJft->F1*RI@VMw=Y!wIN;`yX3CQp?2oD^NyRX3hxKSbM!Jbu+)v|H0`}_RGrk35!-*iFk$H&4(JUK{1Lp)T%dk{3k-&*Su5}3!bQuQ<>;lw)f){5)Blq*zAcQ0Yh(5T80`%QbOCj5o5EaqvvAos%Soe?s-=dlWJbMXKTs@z^uF08B)KI$DSCMXOTo8#gbExn#(0vl=Q%h^We+sR;wC{PRIVzhBd+AGs6os?%xHYi(IeEh8vAxjGXce>p%H7xuMw{M+90`{8EVzR}l*8FyMAPG<GR-@PO^WaUmh4?U<b;Wh2xqUD-<YUGmHxDATI3G?JtkcrqCIYX==wx!LE4|_iTpd&(x{UFRHH3Dtmcoc54gL1pbivBz?)Q2506N16gmBKjpe?HYLfDTIjEv`v|$#Bq|axsY1<8(BgpEok$u@L=}CQSmx~DnD-9!L9(TrSUkQhI-UmWGdTai#xrns_DkW|vBg5g+>YrbP3CwT6BKcbZX-(X!s)~f*xbsQ23C!?wl%35mft;S#9u(RI(h{jo{}$XfDw$u9;~+Dfcf&Mt+QIN#xc@AsT+}u>Rx=p<P?aDeoTP%6;e$qj5{1~XCc^PCvuXe)xiFJE)isT;6L$93a5(A$j0Qf26<$oE&+etreKi^lue5kj-ePtJ_)M?;EoeItG7T=ZxYy=&_H!sa0%9nB?to3i++$yLzs^(VNDt|=q@Yky`Lolj$KPf%V_AUd0Qa4J0%oaZ+U(6;cv*fXQJK1L*ETnxIV{mLQ)=x7C8<)NHfEP-pj{1j4H=qLVQjV|R0}203b6Hw<<wbEV4$d(dZ)6mms^23#~mk?e9i1sIZ&0uBwhBx+QzG@`{D^<-lI5h@bvPT6%l;-dbZ!I5VDsG^Oc$RCJp9gGGuWBk;VCQWm)ray<#4ovZ;6a*V!;DU&Q<$1Wa=JPvyrVO?LrEL%}Ig+qmf)l+0aP8W93HR}5X8M}=YbH?s)Kl{R+C4iryn04(ah^=bG*ed}^pf_4@DSkMmKt}zgn5`fMpbCo#~C{mF;gcMsDo}kE=hMUWPf}G=ZpkYi>$jO{zVqE9=P$;>Q!7nS46Cn`1N<o&ogYj--@{?AIEYvq5h&U)~ZLxflmdA^eyGEU>9o6V$J>%X*3BDLeGANAzIP(~i<00=OggX>DL{y1^@_UFH4UxnYBe;O~9$OXjaLPbjM{Q?fKJ?$_GE(<`R8g@Ax)w#kgmCZN5lr-X6N_g}X$kHY00_<$m{9*L3+sy|O_Qu1f@#JC=6v4f@VB3b2bBd7qPT8W-XNECuR5;u!v$j4p9c@jzm(}Tkc_=~YBH;VE=Y9?M)-Y%ql0i*GZ=A{iC0}wjhSY{L+lR@DM*}T)#G9&`6#{8#<@ij4py&b5nnWxD(x?pGWH_biZh+zdlO}ZgY{2dSc#e}{^Shhc<bAh!^QYu<16bxXKY$X`uI3ai9iJg0V8vk*zOxOjo6O&Lv<;3bS7O)75%mtfMIZ{M33NEfjE{JjnWu{jIDwwA_G2W=vet;s;d&c_oPbq=mK3Ba}8S)(CGxLwlbTg)xC6Y{7svBwlP(x{6mZ#m+VKJ_s$Xk_DLACldF~>aW=<XKX$x;fg~zYeMUEeMr{QeD_+u!hJ-|+9Y#3%wa*m(-?=V%cM)Po5sojYe#Iet9d$$gIt}zkxUf=Ur+z{T8~@~o4|G)x(-!r7G^`(hrULB5#RymmXtVzd49KFi9F0rHXke>gGG5gM;tn#zw|-?&SXQ+hC+UFz>cQqn{whn>z#?S^(3ny9Eq6#)o$BFQqil^-&?h~z4wFz7!w56+LlRB|96OR|8xn;09Bo-G03kU1H5~rOi*5aDx>nHMmT!k~f9zLe2eu!cj9taPg-`CJB9J4B3Drn};1bRnFL1{k%h8WImVGUIZg3N#2giDf1NG7O6m1Q!g4vhSp$FMLTv1z898WX&_Wi=~Q~|GT#sg%{#tztx7+5uk`VuB+P2_0d+}6L-#pZ<O0`p#TvhwVs;K)-sY$u8yMDh<Xn9-rm?p$qo8;iR@u^B-i0r2h|&JybiVEG|ULuIQC5T#UbMM}k%Jj%bs$VD;{jpK!nxS;Jjs*RhIuC-_D=5@!3L*e7aYPlA{vK1h&s1esycnb5$BG`3&=utX7ev+$|b4_5wS~<lQqcg9OzjLdB{^SP~bfv*z&?k&^gdMza7#Ig$k~VT+(&W1@BMj^yGlk}WnlWRvaI`hE4SM<oN?ZVAX2x7A-(q--!1?Y@&E`kIIHqcOvuf<Pma#S(qvhaXT3P3zsqSZ=1DGn_Shs)(f}_(JP&#6*=gr(gM(dq7)I@l1M_Y3>8?>{^GFSyYAdket(U>GbEGrcxS&ZU2NQC|&SvP5W<Xkn*U!)pWo9+IjUvdE89U?MJd@(lAAdc*dnP))Vb0HH&j=px<iC|nslxVJ?qrTlDcuz<OHyBjS07f)f2x|0<K9#OoRUi^%nuA!W5k!%}d;m>>*iS`@LIr{A&66&EjN?ZA;|ugb1CV(3ft|VxpR0{frCb3zLOlulIuN_Fb(~wZc#tsd8ABzn2JUGs$O61GQoX@5C<)z@9KxdY`|OkL<#3tVx+IJWn7ya|_fNfbRmamtt3=_B5qSfg^-o=d1mhX_!ymjwKp}s--97K3U~)F++ru{+?($k>{?gqyZ$xM8k%a-F*%xXL;giRpz>D9YHWAkKE#OvdR##KtI7VI;*&UjZ$RTMona0>lAyYUWTwkasa=%fkOR<uR5I@Md7-X2q?qQb#hlM8r)MDUO%IfZ!b!fgpNTAC*`$~eCar~r!2yRj`iG8u<XccoaPs_A;S<ZqvQ*>yLIP2y&YNuMf*N=^vWz~-gW~5~+vO%8b#1v@iQT1T4`ykrQPr8Ajc-g;B*z`W}s}pBt#vU7%{7tF<xR<$M#E>Mul9@}^os&1O775=OE}e489RdVfe!ucRD_jVit*>!_CuibKPsPeRJ+nVSYA5z^C3P%fHPm~{o=I-@Lfd5w+0=RL_de$=5cK2?W`T?gIUk=L=d$)ZKRcLR_W@(p(OXY8qpb{-s@+fYhy_j074X{+W=APxV-jdpjj?MDZebhV!cJ4-<4r^+l;e)lm>sl^7@*`>`uW1lR=#%NV!Fa1k|!LTn5@!jnOWKRiD@63fOOIJgDPD}#^~&fvdSN8H>u9`hSdv>RVOd7P9e6{qz*eXkKAh|Rcx~|ZGNWpV@4!nuNtJKcR+`DAfuN{6g<IP<wq=Y&?Zk|5QhXENIbSL@)xiY+W@rHQ<PcW5~^vm{8=h-`1BprZWR0&=bh8wH*k_#DmBiYHStpu;zf~(h$LG3RfeYGefY#b2W09TnWk_?2eAk(591!|s*X@V(EtZI(UlHK0gpDI2lRDG456O=0I(_72dy>HG?idO_dfY=F;DGS%!4+^e56Mw8tDmL4#37t<(Dq!G_QTzagxfyIn<-1B4WV6s9)u|?9WzR*+WJCqV~C=pLH5E;q>>)_Bl{<pJi?2R~Rgn*G&%;gIC(m@>!8vf(?X5*T!)xW4M7Vm`E>5uVECtTh-=WTyrs6WxVvJwKuvCm8}j>7rQlxrMh3CY#PmFt{eDeM0XLG;}5I=3gn-lv2hH6HVf4ajK`>-_QD~|LU~{ME;vlG)n&y^q<ERfoJn@k3LybOWUxXeZP;Yu<yO8UQ_oI)SiBNuzSm|Ld-PElZs5v7V}amn+{7^NT6>y7{|0@Uh(Zpd&nRUgB?MD2t@-WTB7IS_{Fu1KqWv*Ed9@^iz1Fp8eE>%6;v>0_A|kCtz;K=+NJZ1g^JLt%EU!jeG~2^3@iLm&9q&r<^;Ur1ux!nK?~V}oUQY0lxX?5_1!)MYp53%{vXC<>>@0Pf;@*RaAS{WQ*RXymzjAk9cr$VQgB{84p0#N*8lI%IXe0;Ckd%kEjPdw~0=4c<#pCEn8DMd(-NAFNwS58ro&OMlLBbwP8L)hxE^9PDc%Ak@sUNOYA&kpVW)tT+wm`N$L#sJ7NcAbTL~WD?PVz9m$p~4+E_6)jf%r1AI+L+<@GxNu4Vaww&NMQ(8Z+G2Vil>(APk2bZ5h8+U}W>HnE?RM3zl5xmq^D6mUo~instMyy4{fiv9NA=jo9xKLV)W~**1_z4X1=eW#dT_T8^8MFoF5l={cc@GuVUe1B0C1udp0QF>N$Q{IR$w^XN4Uy6D5?OX`qTKj%)#woi{FW@In<Wd|jlPsXIBaQ07s)2CBZM7F9(sb^P14RHAdX|C2H;P&jbv5N|4xwa>y%2w)cF*IB!MIo;CvgC`y#SIVYTye1}1#u68ZygiaxE(O0;(blu9mQ0jMi*(Kk#?80j}{yTcBEUoJ}A1N;>w5lHicgfz`QQCm`F;Up`^M?ZE^&Oy!RPYVO9Sjc8vo@l`emUH`HGrHMqH@VvC=xi*JAdKUfAg*)qa22|Vw%uUj>z<R5@>W-|UxLPkN3obDtO+SN^Jlf0g^Ed>R*o1g=5&xc9uYCDN0+vj9OFeQ^JHzNV8Ngpa=*k}xz4&}5a)uptO3E&XgfH??P_Lb<DuUNw~`=bj*85CI7ZMOOZ6%fYBf!joiL~a`TJY<`2!F8dBARAZ8SItND5UrlEO9ES6X5Q*25gOIT3&dt0m{RO+Z$H~4Hb6s4mDk4l#WGaE6=ZBM3<BbEh8yxNm6}R}MZs~haOG=Tm-sH}nSv}CG@<w;N0rPEk5YFz?I=ojLJi7GvHj=gb;}F1-5i*IObP7)Rt9lzN3%qw9JR})a386xZq}acmE=COC~cvo{7MBs>6210$Oq1wSo+wk+#{@g@)m98=TB*7_*tvYKa%*0;nKw0Nd_Le1vC@msoUF7`>6~+6$4n;lhy^La}V7lNbhXkn`CF@5Li7)o^gUS69S8;u2;U_qvP7^S;9i&+xVz^>n4^dY6B)!(If`cU*8pHPbdf8j<(hHi-hGlji2atNT#>28c$YH2%;amtDxU54+bFwsT%mvHBAG0u$Hiy4{?z*xC8liM6)mauEK=Q0NyV5HtKew8jdBJw{=l0XB9NDTa|r*r@7ymBio#pXlqj}YOAeEBaKV&l57)kx_!+N0W}%iBMgH2E9!p<89pUqe~d8iAU$cT2^(IIDQmy<$q~_5nW{58EvZm8XQME$F)reHkDt_f8l4H?3+-cqh<o!*+4X!wpL0^MX1vFF2&lH20^<iwN69MV$C2t(U$DToJzs4?Cn&ew3>@kpxR9cGu44({YLxSG9^=kEb2ys5O2%meXeM<)<Fr}qJgAq(Q_aSH7`6-I#Zq8@et}C3Q!4VP_;_+z^`SZ>r(_u@P%(B=3cNeJWLt_!lqx16l=o@0RSXAZ-${zu4#ibU%B<~<#@u$?bb}@v`#ISR{W8Euqn=SGzU-)u@>qsae!B(PCdg&a-iSU5VjjZ5vbr75nh!N~SZ-iCKnls(s@B*V5r?#k%KiViWJsl_tDr|D>odf66qx`etHjF6R_-OrC?p$o(>a3FSrE5FOJ9C&tOnV{>4~65C>TjhIF^S5%Hcrh?qS!R<9$y`t<Q9kZHFI1&v4am)OAEcxfA}%LE2E4o<m=S1YGn!=-n$~n&O&Ip#Hu>=Kj&k9(bQ<B3w|3>`F9jTB)F2p#i&kZzm#O5*{$lbDy!8!~*!@)NGF}E}ahXA512pJ!f#)X;RicuX?egHE6l3kfv7y80wncX8<Zgc1Qdf$c4G-psh&VY2HB*@;yY$z409#8BQP4KE4-|ouyJCfT<EjQ`_(i+j2a%m}3K{t4a7EnB*yG4KlCL1p_!R_m3Jq>HMj<>MROsiQtU1@C@+a{cr{v45iX0$+q!1L_+YHB^w_FDtebqm*JUa`L$g_yNCYfKU_mF?*pg-4)7%Xiu#*+(&O~(Zy<g_g~&%l271<UQJ^66VOSM(6wA%G$G!BOuB9R!w}bvFh2^#RrhqbuOiZUjwqyweQoWD919XZ0?Jvk>5M#S^X-jDb+*I%jG6<BQw=XKLJo`gJhJlWUQE0(9GJCk|&Fq(yc!6$49y{ZU-v3Y-?rV^=)BnD5T(CUbPX`6?L2gRL+s5Px!Gf;OT566A@TP?d$w;Zb>!!GaVD%afzf(fpGH{1P<?7$Zb`&|gAM}JZ6g1qGvEiymMWy0Z$5j6|Ysm;1#wZ&*6wNlMOgdyr6fq~JuEz6=Y47D{g`3KBU*zvnNkznx3-k=&6+((ygFn2SNFUu|Hqxv*HPJOV`9k=OpWvNmNB(hPH8%`oiBaw@f<d#VQRG%@%MaJ#OlUeOZ2BC^yI;T69c#qzh#rWzw_;X*n_^xn_VmC_7wF>XpTc3NFC`X36gFR>a?89H5(vl?Hqis}D4D`jB-O-k-HwgHr{Cyv+W?=j`S^B^w0DnuzlB1o$R%6PW})vxdkM!Yt9&cJ6c01E=F`-URGlG_p3CVjA3_k$c2q^=XMPm654%_+6DLGJ?4-MNp;qNiM$QH^2k6T6tF0<{rhrCI14}awJCX!{(3x@@{ViP}@lq5~C^_kwD`C6rC{p3iZw&K5Ak-%cw53)5r2}En*T5HpuP<)^Mg<PTj$r+3t`(NreSQ#OHmE7v(OFSt5+1dW%s^7cSQ^&@^Oe_z_=ayI1&Z$XC>nP#YELX~;s7e@DU`O~GO9!50xjIs{W9K6-_Lo|V4oxvhwOpiD*Hx8LAi-u=?yTq)e|~@*HcO;PHU1PbWGIkdf<TLpAq>C9HR@T?Ni%{vxWT9`s&FoHk`1~@He1asJsljrwxzx3}<2oc;<Ic1_LW9Z8$2%kKw|`A0qAiLi}6gH{<*b*v@q@Q(R2Vp2CbK=ruIF((nyOnk;#qhzByWmWa3kXP_+QQ1OfUkde$2PekX{_6Oe_ac+TM#HKL%-+zcc^G^%bO{LB%?n~68Y^R4UTbiHSHX^zHiigq~DAs-pt$fR-{Q0HNrpBXsH^vO?k;oxwC>KD|w<ljAC}zfm66gMzwu-I>Fn4OM%H@D}xi^6%@#<ru182c<<fK<@2&k-aaha&Y<QmG7Wkb5Gr$31Z5KNGWaz}SH3lX|JQwvAlFuSTr%GJp3IzFV6KXUa$dp0tAe`J{}Xhf-x&<U_ygk91pR+A|KBBNmzWE%mF*%?n=akx%m>VSm$HUOeU8(ZjBxfKYrVI-IqHVR3sEDMU7Z!e+Di4Em7F7e#xumR%_J9{2w$yy68ZYwnDzklX34ewIrx&7go4Xz!Wx6E^~%Fr6X=8ZX%&fXcQ1X3!B-@ycZSO`@6N`S6OS#C)WTI^=N)Y09w&im;e{~%_QwL*`pgiAo1fXp9yxjZE%{jURA^>NXHV|3fXZ%BCuPBa{Z-U>9tO&wjV8$XRWBD?s>E-=c4^vGebg9PF70j%T5epegIf#jA0?xMIdhKkoJV#Z&<nP`$*7d>^EEjCZ3fiA9SEaC*)4^)8H(5s=)8)Igk&y)QEQ8~I8jUa{I8zk_!DFUc=mqKWt_gz{gbBsH1CymwEu2yg(gU%T<P?1(Zo{sbhgq0C|T1{Qj+>=F_rqjinT{8`HC)as{a?29(ld7f@0ekc;w9@*`(Y?}IXL5}N@Iq%748Y4OqUX*W|9j#X|8PL<saO}Rpw+iO5){XFpKu{_R6so1!`0Qn;U~a_##C=aYF#hQ04TfxPm{6#ib#<CR5YV4ogn7kvWf?Rk>d8`!7{ZXQZhvoKdFI-q>VY)B-Y)u07woN-ikR`v+WagRN}ZDvq_x*ty~8GeIZ-IM-rSoAOnL+78CT(3_YRrtZzqQp`1d)d*X%!s^i}eb&Xe)>&ciWA}k~mcop(ulY+DC2&%J-lM#hX3OHCYjiKsNV`Qpg18AgX)iC^y-IoK7m!UGF2L3n@^#&h<1@ufBb=y|1F~DOh^{qLTS2w^Krjo(*Ndsh-`=D3ova4+a$a<JTj}h;cnQS~~waoIzoma_DR9jIrQEL|8pT_w61gRK?$Tdp>Kg5e17`DTBVK1Lu`jt?}f@zRu;hVEW73WPc=C%X4*pzgocl9FT%*vy1$|xb7Kk5zs5hD(W9gUkL=ItMCS!R4z#OM<W=z;-DI(N4F7La@2h=n%#1}zu?lLAyk^ZDUIr;4}fEhZKl*W`gLzJR@n%3deACOQstq1#xV{g{TB#ebqMHpjb;Nc<mTs)XcRU_g&Mak_)w)IN>_G$DgOpC@lLgl5jcj%DRB{Woc9VUowRUpfsZ!v;}R)k4Ze2A*CWm;lw8-s`3S5ZRTggF%^O)pLfDG&eVaa!CdY1YerIdzw{X_^ObAJ9dhLy8{M-HHnAaC4r`7z~2S(*C3eD0p%{t=yE%U<2Jqv7a;-VgB9y75c=cHF@z>#EWW+|t;I(aq>ae=0lyAU?Ce4H`iaXv?O?sgzMWzoFt=Vq7c=N^PzCM_s>C0hWb{F4=g}CqwT14jwH^pQ$oO>!b8dic+$b(vN>o!*8}FWZ`11#jQ>yMQSOfShM9}zcbcNOZpk&JZdm0>ppcxr$T^e~$;k@OAO&D;+-d-#wfcAvq<a1n*v%VV{s6;46?0t1{)<_SzP4{^L4@<a;!vQw07k}U}PT>_P>dF)kFG<IOz~cGg)*lHe!aQLeLR<ef+p3mLv7n3ANJq`;{;5-2?H=7hMJCWy2-Z2CZH9%(zn3{fZ#QGfJtWD|RayQeS$F;6NBFM3e3Z*9=~{ZW9L(OL+iLHc-CeS6L?$0}OlxU;9?B9&v?qnkI3S-_3rh4aXcr)^(-N6TCcN}qD(h3MXxd@dc5Iu3;M{5><PnPvb(-Hx*rEAJ!i$40W!%c1$-OKC4HkeQ3q1q@c=fJxLeCCBy%^%<(`&Z&HkAr6xtFpv)5+63(U=q#NkDh^c!;fih<9>qv^x&Bu+b=JGp-#68j^m-;a$Zn{$-|I;)&a3MD?roYTiXlD^qXgX5y8F@a~wn5>B3Bo1H8(obTd&u4X(QwMFL}J6v8iFzUdmTJn&e@PGH5wn%3z9!Tp@JF^*3HEnFOiYuw;g7<}+2}!j`7q%UOPY==YzGUJC0Oga=zLRaAXo=)iP;}sfNhO4gfc?4jNmR+}{)7)ff*(rYIl#IfZ;=tHi%H5TIc}rMOtKveYnB%#tFu=@EjrqfpE)=DJC~@7yW|FKsWM?v^QA`2OIyYv{~gytsmmd=U#v9h6vn&J`;-427EBmy-Jvsk<~asjt>aG#L#yPhoqvXj0ZxpO-0gw^n6?VbKR+cEgp}&}Y4CF`|Nn51`)vLu%P&8!?VMUnbc`1`df+!4X~r7@TDpXIjXqj=jZ^1E++{OjQz4~%ag-+*F0`^=5b!Ag@lB(ZTWzQz38;>;`nFV>bcr&~ARC*KUY(M#iAqj>m4GNHvp;kQakhILtXkVB{?Bt!l~r^#)7GdLhkVW%mF9Gl*P#|^w+j-Sf9hYXU}nYK6SA+s|I|w!9zIOD>pRu|du5$HP+h73L8t0x%;_Lfqe{<MxR>B4hQ~`NXrd~kU$6A6OESnBJji0$;JP~4$d1)&JdfmhLpWp;DtwBh53-U(IOu@<E=^K~?0ydNvy-sC%#_QfB@+%5Ll>QsWN%!*Wsvk+Q<=P*a65&-KoAnLKq+`#{!Dw*ef%M3AC(#?jqFG7(?OX4AP2&!B1Rqtk^o||*riClUYfETCuaS$?C7t$JfL@qI!kmURz`$`$69xSbVue>8`CpIc)}(JoXvN1c1GTPqvBOvJbr6WU_=3IngG%C0UT9Gn!?#+bXqMO+ZWBrw+=kW2&9^~%Kl3jGwquaN;a%?9kWB4HM?y3AorxFR>g1KtAJi!E5&0EifM^tv3OK64u>v>Q;r_qZbj+w`(qyOt8Xl16Rd4X#@&Ihrw=91Kn@_d4@Sk&fL79zpy%|MR_G9a<dUccs&PH)rNIDjp6ROT^XVvDke^U&6#mb}9eKfY2c0~6fv8KdB|u;4-8%T@aX1%;F*hFSX%g`&OhVQ9aH<M2Az~{fBjo{7PE@u0E1=}Ne^Mby>h=E0l5XEp&!?m;x@Sp!J1RMY7gOTd8XIz&WPJ{3icExui<6!I$v8`gAX=sAj_UA*h5?`sOln*UreJ6Q5#&==CMi*pSe~cEZgboOmZe@oD3mc@rve)gKp@>jSFBjA#qi-!inJGV3c8tOxzq*tm&2GWE?;R&%X<_UoZF<Xv1aKBXa*XqJwGIYIXU-r8}*BhJgd?3#CehJo1tb!379HL>nsL@gGCED#O9=`IXNQuI)drN2&ni*uoMq*S##L%Zb9W009yQ5OQ3;YRGVk4BR~w#7tTDYYZb}UgPnkH_M~HU*|ottc(liczub{x-6w`C^M$eM;4KqljY8b|er;(0CQjEUSk$1R(BB=POtp8*P1mK2iyMQJ+sSy!BAEy*ynzQ~P>5?YGsML0Ugn8ux%zQbW!L)_Oq;BoM+qRy0g)k3H1hI)VnqO?+&8LdVf3x_BRns;+00rJ7?W!(<qa}N2Xe6B?yMAW-9&L0x^dK+fsL1nP1<3|iYi-mT9I;maAj*B6?z>RV-9B@kXe11mSUA?0=DhwDcZ^r3ts}^N`w{xVfc=vq}nT1QvN6~_3oC>Q6E5y!=Hb%N)<Asiwmk<k2X64!r?g+N@bwXWV$2qu#3h5X?YL{jx7m%1gCI162^;{S)@QTX=G=!Lx}9OT!u2(kv5CeQXg7fKRf+BfRj)Zt)a{1pJbK}`X_3ern~j=grx`${ikcb`Y}_+HD4-&k;$UhmSnA{jONtjmiiXH-%qgRagxzF6D`J7y7T(@rPk;t#--B}EhPo41MGGcLdo4m(tbJyDoqzg_vK)kh*yKQ8X*>rc_lmQ1WYL4RYVHw*FXIRxg3iWb=fj7X9{_n{2RzW(`W+*0fP{ZPm6OYAIacHGH+V_^c2vPFUNSf$`#b==db~+?dQaqZ*F8Z{|r`3JK$jhoYWl@ZY)N_`$Qv^_R1!4`-!7tlb#6Li37C+eEbq&-zP&)J?kKK9c~1ha73eZ)R=v$G^58m5ja45G3+UfF{gM7GM)0zOr?Hm+|{GGT35O%T;}g4#XdUbR?<p&<DF5Ugc`DLF72RpcR7qaZxuAhFu-dUPEgDSff^eeM3(0>Z@l9SHOe*2+3(-p^b)mxKW2;!p_KRN-*<_(EvS3JJmJ}cEcDql`vsx%MnALpN_fe#-(VUF%2Qr%-mv@(*7<e0J@PdOXeHl9i~K#PTa)^2+xT+ZCm4~&N)mV9Ui6N-1Q3*9pE{M0+CeSHCPUtTvNny?ekzySi=pq{#wfUSf)7RN>a{zft`1j=ecB89Qx01+XBN!rHu94p8jG!4q6eiA6@JWi<IdETbid(gHMGrN*OR<%0Z1>|W%RV6vzLc1We6wTLm!V^0*3hXF@@iZId<2Q@_10HLYe=Qg|D&4%5`Xg{O}=#2sLd8WfAqT-m+4vxRQzi4fdY#WWd~e<<j7&^?R&ty`x2(b=1@6r<1)or;zlA*2Ov503gkl(Ni{N&v(c+tt_?kycT4Zfv*qWv<y3_2)XO&)D>s*Mg<8Mm@%{$9KznZPGLgp)@JwXS^h{~!>;TKuO(XjS8f(-+qZ7i#ax1&fdy_pL0V9LsgrjVem<zeW8W5(qfW}b>57CWPQ0rGIkQ_FB&C(=4kquw)5u!3C-aZ~1<!`dX`$yJE240PD<FGfI3+8ST#YEUKuCEx!^lkK`j{E#5oW-O5wqr=i;{&3x6k%%qK!MPBC1>s9dNM>f~<^-snQsFteL?FY3l#Kd3BB{to@4_4I7v$Bm4oG-%CNkG9V@+Vfl@nv!_M2RJA{CU`+;{SV{)TSg~~oXS8u#7FXfly^uF)mxj5PaqJ-ekB`{9Kcj1&1Wf-u^==cr8<6(qB@_)-7hVeBaEH3%?H65GS?tNU#(iVxebn7L`V51|sh~5)=2p6CLW08fQhDD?RGPrpaYR}%#D5RP(K%qeqa7;agvLNVy$FKrhfm}KMlz$t&vet8>wyf;Nro84fMyeVz*T~6$0uX<w<^H&^Owaa@&K(JtOk=`P`hs0FsbJ?bf~N+ncYp&1A8RyApn!d%CtGvvXd;N1<a3;aB@g7;6gQ~CrGP}f%j!!EA{hhQA<r<vw>8bkULm_uk)b^yjI7sa-vZ#<*=2A`x?41H1eiDTv<)CkR6u6Pgmi*)`##p`oU73%WTQ2V9g;DIV6edF__w^N}+E=5{E`28s)ZhIuMGFlHptK66(7x@o&KNTnzc^Y~%-_**$g+zyvH%a#BS33%P(DA7g2&tZGJs5e)nj%mY7LpRd^<+C`Vf7JZ7jOSMKu{dLrkWYbI%HB`uHdi)7NTrQaO#uNr@*ef(lx~Ezr*>hk!DE7AwXG^_+gYiZ8m{z~jwoOYT0X86@EA>1KS~W4HqIQ~oQm4OoOL9^o{TZ9Ud3u&HJd9dJL;$SF;Q<9P&>8#)*!&+8ousmZ3+q)nkwY`3Xf<P3CxiL-bG%A#PgOkLkY`2ek0Xf8yN2iWL-3Xn<NaAlE!yOs0rK5k6EhY`2`LMGCQPLnUg=W##_m#i5P*H1m~YQS@?(IvY_;oP4VC|!ASFCSlA)hWV=pvP2Wh09g(RBZmZgT~cL%Kd@;@jz&`1bh<;ycJ^XD&4&C$YLhF|0PKfch^&`UP!i%d$Rz5<GBC${BbG<FeEI6j?=h$n{Xu~srI37twIx&PMiixieh#R-k>V%*SCHVDJ4aM4<j0NSXuS-hy>XA<?k3O8mdJWL3UT1Cq4oJ8a_-!rlVUFTw06>@UWNflwXz*cjXd&E0RWY$2eM3^)~bp9#A>><>Hz&8jBcZ29@N2*bNn}et0{jKE#iLu*3@aoQ@pYH%AfMXAD!T0SI4(yM7#PUn!6QrT?v>xSRed;U^N0ExlA*x>)^XM4pLfCXcL<NWZr)Qnm>J2P|fEWR1YS<!c`Y);2kI+`jGX0cFS6s1V+b)Hky&>Z!4*gzTVXEc=Hueq&%T?yA$!$%$W|>JnzTN7Z`QO<T?M%u9NZ%i2ZarwTd7BdM!Q$gIB3NUeOzM7dwCBVAL-DZ3XWrDGpI@90BwEqz2d-DyjZeAw=#J;)bAICsrw*f;5Gm1`%sq#q6LsHQ4RV5VFDt3-0}|R7gW4dqUL|aNQGT`^f%LErKyWs-<4V)rgM*`zr$?DtPceGm%W-1PTeLHUI#|zm2Y_X(A{fhv{lq9v=0$h*t>lRS)nI^jm(jY5{72RF$xTwzAFAPy>JHQ38@$I+U4#qr+!S9LnOP3~M_Wo`q-UTV14zA$(uw&xg~4wr-g@YHKe9%Uy%7|!#-yPKgcnh4%wFFQk(JG(NpkEI2}r(tp!C9A74jKXj@F7G;wMJW(m#cY(}D6cQR0kGo8Uyp-`G(1_5LkFE{yMztR(4(;8&C+ep@V88&YyDY^#!a?!b&}OPN>eB!vk@7O!Z#;5~z{2K<I#>_Ls~W1SW!V2sG9|7Z4Rg}2))v7Jc(k9_30#l%4*rZh1{czizf_oPatLn|CY-Wa(ct<lb;%j2axUG>pChmM^!3}NY((T`}J$DKM!BrIA)fV++BCtxL#*V;Vf9RX5DsK1XGDqimYDZr;<#Q7oZI;JtYw3+^H_g$pds2~t;iWn5<?f89qa8K*^v{m`bkJi6x=FP=A$a4`e&&ByG9}EHxpXdJHfBRgXif90Q)@FQi@L3HRFr69N1O?=x6|kacG0&-9mcI7E9w)EZtY`tP8(h&uTE>bqGYid;{xeh=jz_I^<~!eG-{?08auU&({MeYnI5TeC1e<s;&H$z`<K7XmaB3WTGs}V{-r@vu{)K(+tV5e9lyyQSv3BBa2zbcCEn7(r>8KL`U61kAvx|-p$?FF-ZwU;s8NzuXxNAb*4%aeN3-2B(b%!`Ep%*pHBfiYoq(uU)L_ucx>N!xM&OSmToCDqrp=~2a@(2<jl>t9Q38!<@`bF;Io`(S$lMsJ+t}+hI8jO~b$VTi^quA&&jvI9P#J$&;G*G|``XCFQa|X;=<pgzo;H<!dPHV4f>|k3WKxP(D9-qyJen8A>SA<|6>gYX_9i;c(*X5vVX(U^<CWv22QN7~2fT=yXpio2BhId`=p7^~XMuL%NR{9Q0e(K(lEG9VrR|$X09VybEJkr`;vyXm5E)}hrVJUH=X|S2%0V3AgJzM&@>z_lLO3F%C*fho}uz#9+e2ykjpW_5`L)N8pZy8OHV!uM2l0x7PLXlAf{v-x4`8GNNH<iV;fhnQeZgJ?%bR`lOU0KxPmLJsOigRU3gi4E>u3jT6ku(CdIDR1M=F(#<l9J#^Y`JTEoyC=?K!&TV*B`lM6()YM6<v?onO|dZ>9zHO-tWC2<x^@}o~g#-x=#(&3*FF|>s5d1r3*D+mI!+}M+uaZ;jPM%FmpCIn(nhpp<$qU!<yo4p-5Wy&ga{cR$^RhE19v?+oduHN37fA?U4}cU_E+u2)U3RBF8$-owY+UU+om9=0@kcIkdtyy%5mkjFLJwPDzNPa0PfeHC$~tDf{1UtDm{3i2lEwact)uidoR)3s+MbaFjYPK8FH2uVH}4T155ayjn=i1+GmOy!^G}RJ*f<^D>$>2iX-TJ{;UrhW+P2!c86IEgz}GeNp($oW1VZKaq&NfAulh5Av62Iz4f5afilaiUC5!(15VugTzJ<-!N9n;;$(ixesW!Kvsjp0LtRflYf9Z3NAoh{%2Mr4i{1-TH7aFVh;F-fP}||THSV3$~;}|twygH?4tn}iNcc=1;3NT_evfEMKETinJk2?l)P<&T4J0mXaYg{tEL5}LVye*pW86P;q>CdS3ofE9x`02LgM+2Wvu$(BO3mzSRnNKCmJHyhMqSZ{x22>A895(M)$L7l2Hj3;1!QS2?N0G>%q|fB2<OJ3j_@#a|Oh|RCE5Z*aMcs0fx04Krad-tGFdT71=(j=D4w&B5E=K?K3yzOO3B#((^JC>{MJh3M|b$s5u>IAcXf5j5tC?K-Qh3)1`?pf#<ZZU^jJsDzcM8V~=PTU~fFbAd0g?Ulnoubm^r<lF(Cx{@ir73@|szG#JtPnrRC^O<u^=P$cPmjRVnO;L*B7hs?`#jjYEv?AGA@5O5p%>;BO03(Vstgf!6%;DC8gX{Fghz|||M8eO_r7vr5CMobc9ahEPfma{_^7+o6-alNMv)Zn2gWQDgcvV`b2o{Pd^EF+)>nH{`_x~@5it6&#z>K22J_6_@_gbo)4%LJ>xZ3@Gx2R9fUK74AdgMs%ZLq@a&T|{3Zy2tUw9L`rr779=MasW16M{@1f*Srak(DcR~Nq<ifMK-LSC;CRzw^e9k-Vj^nCB#=hEuL`?&6S3W+u9~j5Jbmgq490HDZi;~y(5c7O8G%%-aMh(SzCoMJ(h-Jt0s`3Ect9eG}kJQ^6Rn^TLf&e98yC3!pP{txsR^9s`$aH6QkJiPt;}y+X7$a%}vT?i^%S}lFD78xWc_Rd4o*&1tI)S^yvw&qA$w<iHqs61@c(S4`f{Nr^F^0c8#{JU}jCjTM?k0k^2javC+R!F>D*b^Cc8)ZcV9Xl6mIyv@NfbkcK5P2wedswR^%5`&8_B$s_YJmq9{a+BJrT0U&UJzr{Wjf%MuP2r!3BWiVt0YfU`>0JEik7RA^i=Lkh_W=@@X!0}X5bUZk!Xq~X?!7|UhY7;*_i@hm-gi30Y0Z_&YuP$VZyin7k!wmF>L~~g*M)q8qqVp_xKd-uZkNTajzXdwUk9{~7E1+p{-+j=Xz4%c5%JCBcVakongn=vA`y=(zf(am*bfQTD3dNhZWO|CWs4~ul7p)&FU@++g#7hY|dZAB{R3s2pHS|R_24R<4IB5pUVzDk|WQny=b|~V&PTymyl67&}NnF6SQaG<Hnjq#R!hY3l&8dZ3GffS#L<$+`wK_vWB8toR#XBNcD7<@mfUiaHdDGa4!;4n*aI9T0W;=Y`b3~P*Ey(MzPnZ51@|AVF$u(YI`W-~4jjfoevx6e@Co#-yDiYBR#xCzXRyB0Srgf3g`db6QGMW%wHd$x!GTNGxNMJDAX$L!5^0{PH-xrqp0;MKZ&C&KJG<anxfnd$hHca#Wg2~XNml8g_<|<Y)?3|$R>lS~sfY%Z+#VMv_{TFsdM{>v%7t1DJb~Ea`_Z$dS2eew`>Ex>tsVfcw^ix)6Q??6-BEtlRYjmn=%I$nS0{o1A<5tq;;WW)AN>z?P?ST70lJ?*=)n8KK!H<_To-ifmaRP7Q!iRyx4D^hQLw?efN>+V6<ow*wlp=)cb={n%MRA=F3AXPn+6@dW2*Q19rdFDAo0?ps#S*HYUHLfY$uL?7B<+|Ogjx$V9;N0k@|w+4PJeC4A+P1NK#;iA(5CLkEigwBxeea={BQHzCC|_QPFpk|C5^Ase(X+CpX*mj7%e^qg&xyxUI3p_<_Tn`Ot%mB31JrJKnqoNDmXa(zZ!7knf>l883|%Cu#Ue3uHRg2f7sFkLKbX$ZrTY^bgd@ZBnb1xbpr(Uma=!BEW-n4K)xUmc~fz}fPvN0Q?XSTuv$h>KzVoW^_w~cQ<-K#xykUPc@^|qO(x+^^YOtMhYc2FUDVV<UqOjZc4V-Q<dtE^6B@{mPbr2Ac>lBfXF3uoUiXXnKU1+eO=w{GTX;XA3q@|BiJS`sp?WN$xX?e7BFLkYQwplQuzNz;Ltt&{8;GSqKZ|~Rrh7wt(BQTQWr>^%1sHpn&{r1G3Xh>?>z@*F2c8)MH&65oiH{m4q)xAynJ_xfWAm&y9u42Bl?wrE`T>f_pdmOwX`BwTs~XZ0d$y+yLJ~)ypAe-wG=iT^DNXr2C|~e;jrFFzp$4IpGNqJK<WDmD)gG5+P7}Bk0uKTY0*+>wa)Z8f>MaL@%<p1gK&BI?S`k2ICRAblr87LIukBGVK(ygL^ucfSy-k&RFqNGsM@=vooK)0AMbk@zfhHKNEKLO`D!MXIABzL7gc<Xg(uG;YaC5$cVPIlG7zc|cO!`MD3shALjSOlaNQ1$+YL@JC77>mjI;Pnm0+6}q__eOWJ?lM|A3tk7zm9tM@-Y-AI_ZWcQ*$oj`(CLi>b6j6Dp+w2aHzYoRL@5tz6LK7j{Da*3#3Z5#X>^N;qZVk8l-4=6KDWcJYWxy9pFe70YyM8LZQA>es;Y6NP3IRIYGG)fI_Pp0Qu8(`ad(?)O39Km(Y*Sn|-0oH;cQeDq8o>Dw~H4$dC~Vf(If{xrt4Ze&{1C(%exKveW*xUHAKeS@&<Gk`WHohNnh!?z3`_y+K_(a4BnEnS3A`Hdn)iqw2uB4xa14s$9Rz<#elmxz;`RJUkYh1#RDCiaYhSvG?z3|1)Oh+w{F<&9%_VPisG#-_l*Qz3xrh_w<k33|~K&`a}W@X!YeB%AP`Kc7Lv_?)x78roDZR>3cVK<=?hZydFy7nys<Aeu@G&P4PhmP@A9JzpIU3KxzLm{)NqB!911)Qi=)WPX;2TGaf1<V*+M8mIao@HZsq|0j&uKRfYkJ{x#};-fULMs4UC_RXbFk##AO~I0XmH%I6bm8BM$_0*}@4VV$n|kIToo&Zqy~s~-*5Q}-pe`{cw%O*eH<rXMH*0uQhkqiEDpT&{BFtSSZbl$vZzWY$DwCN>_lka;E<$bpFrG}*vO1}9!!xy*)59nnu_2shQX_OZRSl2_Ko5Hnri^`lt;*8)3X%^X?{I@VV8y##rYgdH-=^$*+Iqyg4IzFP=J&YJ7h%-z7M&kqHP9cv2I<KF7yeBszd(LkD~L8+w_MYHRd!#_$n%y5%+ucG3&qN3e0mcC7tb7<mN4W{Akn6tOJn*#`E4Bw|~KX3na0MVW*<<>_%O0P`f$ssM0_%4b^<)U{TE(_BThI8VA?reX1oQ&RWYNt#<29{xfAcgb-Mp!7VpI-R<5=fCfa43r~iO~C~thZ-9l78n4pg+H<6XgQisqX9b{f%~+Bz?Z+{Bh+ZE^V9KH_GE-ng$965Js~%YnFma!3Ys3dM8X!s(4|<M|h&$>vK585)^B<)B8?~cWj~hsT{R~utwcx{T2@Ot=lSfHEwXYcTqd4F6-tjvn{r6<KyMhgE*u~ejUG6P}74#|LU{9_S^`H0uhPS%GzR)NTgLgjEV<)S(tOxRG?-o_!Mx11k1zrVf(zBvTptC*seQw{d{jnyY8as_2QilU7{DcOW%Je<9Xu9N&O8MYQx~dBd)1yG+Z=bE0FMbBp?G5G{`6}($peNYMb|7Kl=-iM!GV&iqYQh)Rrr4u1148R0a3lc1hvSM^Q`cO~%f}&GV8$!NIBL($ve#Uk8fXL6HUy90%_p!hveod@(G}qeU@P45Na9p@ISiVp!4wML-cu7BC3Xa44sa!xnnLecSq=4UhJ6E)$5s5Cg(sKv@qS%5t#bu`JD_R;E%>Y99qWT(7nfNaBLyp$Ix8HtoH!dG!L6(?)~Qr#B|e4nl|!M$ws@VrO3V)6@0tW=wMZ?pT$6t8)AMwvF7&>s)ff0kYM>rvD<&J*%yD4i@M)mw0}&(;ZJ${K+M{_5kk9T?NYo3lv4x+QrMXe#FA|Ka3$y&+60Z#&xG1vs6blcMcM1N2NY5|4IAYtQQIj5b(Zgc@sLFq^;ZSPK_~1;@^q?xc6qZ`PJ3Y_RUAZD97h4U2CjsFe3wmcW#xyibW`#o=XkKm_@=-e7;qxj!Q;{@=L|G)Juh`giXw$t}@3hs#McAdUf?RVAn?_!5XOGXh+yJ-=|^=9Bb^HUwx*JrIJ9F0D$kTt3S4M9BX6A>6)`cT^^%!UoNkTvF|=%f$W_x*>*Zuv^GqGi12KzwedijVHpVk?nxxa6lB16#^8@Pw3n`&%Zq7rmh3w2&56IGaIY=Rl_Iq={xrGOhZxxG&1V<m3Uk4A0vXnVMM=O43Ro@^j|CK&XYnVuyV<%9C3)vJ#37&07vj?)Y|Ex#alvREQDqZjZ97T2KlQ)5{(X)bollUD{&!j8BGOAF$+_F!c9C-=G08S|+)Pn#97c|55FsLiyJBS5HgN`NiV-T5uT^e6JQz0}iojGNaS(O|{j@ndcZW!u>8p~H{KPa_@%AnyYEknHt1pW*2xL{K$djHrZ*1k9Z5Ql;)iurUTQ*Z>{gB&fTq2Jmk#?!<&5D;tBcJx|ud8ND?zDPl3vsOIT5bL{##0n|31Yh%b%l59YUM5PwCC~N)fwW}zU+?py(Q&r$&h_!%f0!$BX+cNFKcc$+McA{#m@^j9)0;9O~2?ia?L%mcaJ@9=i5s{n<+PqqL;BA9+K)q_&3@GtiKvKlxNemqcCO-8BROf*Xd$iysgtg3hYKR3eJ1Z?(8EB*}6+wyN$5zW%af#nV~KNMBx<^Vw+KOaRKTZ21*!o!*l`(5aU^QK2}H~J&E1hGoYw(o1P<oUHGk9>PpnZ)wy<<uKqs6S$B&#Uv12+5pDFR4H!fkC_X69efD`C)CK}WSO}C@2MKNv^pFq`5`d_X@Bq;yIcSk&*{(#JzqYzPsl@#R`6=pG)@GA_Bux!I!fu*0y>lhK(dFgHx`?zKwdHB0ZT^m2<EGi<wgZ+!tR%G!owh*%^I!lN5RuI!0+CFl$Wf4aAK7c(+xP)@ncr;ejv?Hsxwu8E{3xCMvlR8Hy-UdlS2uZ4Tx}`ChHoJc?3rrWJknZxTGUw$fUCHT93^HD&5<iVZ|kcAfBKt%+m})?k~3Uj(~eYS{uLO@_Hs~HE%v{qIc6I31UI}f2FNZLzqMUE)#Oxv`N}LX`JT^r6%0x4J5TityPkz;!J|8M>bCD_J8Lt)gPZ1OuVtDC=MRz8<ypr(2fn-(u#?F-*ARF*hva7USv#Z4OzUZ^#0Z#faIt#*{Bg7K!~)moD#C8F*>O=qIGFQvA&{B;q6~OfaCCnE4B&=Ra}x8|TpU86a&)EzX>bG>D8tR6*Su~I`-r(BwV8wqh0{BSvZy$&x2E%CKwS61TqRc)g}aozpHY%S4}q4*7R28C+J=Q$J`V19W<$870@nAexSK|e6}O5dT}9(sP7KOGq5Rwd`*G<laE&JE3_qyE&M@wH0^_c{amnZ}=4CEfeFIijvVhF0yhai#PV-vmv<R7q_o^a@$du8NTF=p5%}X@;zS*Yjw`OqFgm`e_XKCg_P4H^;0_xL=<mg%IPZR$e?9V#<W1P(<%?ARsGey`3m@=l;NjP@wcBQ&aoifqp^RX5#ec9iN+*;M55N7dgV8cKKt$!3Sa17VOaWC)WUGsqQO4|}@BQS=t7G6;#g@Ud#*<*=A<MOySR-@kl0<eirW3GJEfp{62y6Ya51%x`4@X-_CUJr{WRyt4V6)}OSYj}A9NXeno=dkMcQWpAFYNI6WUOWAERtY@zrl)oSn-Ip5qC5d}-p*(n7%1Aa2%r(#WqX4R9;1;=TtUY}YYYAYh=X(9&gEczGKDWa5yV!}o2%Lbp`UMy0?&M^A?Q^nvPdFgd96rFwomxA<IqSMlGbe`0CI8IlR;jxOK1oYQlRDTImw`~7U}F1tw@=RySaMU7db}<2=`5w2#R&oEDf=vf+)%|Ni#QTA7QICkeycfLG^=kh3;}r^c{hajs|AI1oMJS5Dgd*%y*)az($ibK}_XHhM6&2({MsV{WDWVfqdLiu=AqSRZE2TuO6*H94;Uw$Twzqs#mzt?E*mgY#0_kJFM_>YlZ?UEgonx*eNzvC&R9T*8p$D+5C?GMQ_z#>fhEBI(Dqq0tK=}AyNC6y5mn}Ann=oO6?Zl*ci~4RBg{-1#K$2#-Jw#L_(un*rQkh@pf@yQ{F##7#|!8Ibo%8UqFEQ_Ac9q#l*Psd(a6y{-Ih^1ii>ivJb*dp&JjYY-8dL5r=Q7f?@?FmGI^*W(0bh1O4()qCEN$g0Wo6e~H34D<vBF+omak3a23XVg-HCYlVj%EI^yER1FQZSq5Zy-a~sy4=Hv`zu8m=@D2^asnoS8Hx-~eL3R<Sm0>$k7sC$Bs(8;;BGN&@cbyxtxuhm$D{L@oZ(&~%IP7+Mjm$TG=BqD0X?fy2ORXwu?S^B20zDC(KNzW)bfABeMFve`Ps%8}&X^EjJvENI0WZb_xwC2mmq<Ibc?zT!6s-FUk;f|5IVmcWHhzZCu$nD?5a~OBUlbSDs8v)F2Q)hV_`SFCY<DV=!B$@~GN1g{C{snXXvQ1;XEmM-b@L>B*X}7tw5Yu6z!4gI@wXYKf54%^c@Y!Ida`j<+GOZ@T&Q3?D5lcmpx?ACM;8y<3SkzNZcRT`XrbfKP{-?o>Dx;c7wQJa8%nN=HC%AzTE77wzp{4;3`6j-yT{AKX=x3{R-M6`JQBy6Z7vHKo-fvJZF{^JVT|sY-=(=JN6qk~F65iamX^(6nGdD!XF5??eZU|b_3}3j)@twq`Iy4#zI0M2J@gOi6v&-;%gW=L28o~~*}}|Ay9p$voDSrESC2~f3r5TGrAp{i>MGAq+vSYLwl5vqc{h`tp9>(RpoMwxdUDmuPG4ASR99@YYQC<?8V*xemm-zr+9%B`h#&3^QmjWGFY35aF<lj_T3!J<J~b~bc<)Oss*J&|PG#(-0uCsvHYaACW?$(%3!t}MtkXg|tVuV$4d`)X)ksD@913XJI~1^Z!Dp|*bU=_<>Ma&l5D>X9{1h7mm&0?p1-3^zfA5A=(*jX&?vwoJTxgFI&a3@rP0LOY<ZY#QxWz;;o>(N)dJoMtFA@YF#F%IhHVGO7f%*GqPa4=_B<_#EO9Z(t9w0D9rjrJ>X(<V*+^Q8v=MI5q1K8>6p!d*}p&MTfEPKvVsY(BVkWhihp_jqjp?%L`?N@mQk}2)a7HxtsnIO$Uz`xbwc&9S;iT!8oL9l%L5Ek8sEb!PS7J5!jk3RU%>$%sh$_AbOrAEc2<2LX*+ftt87Qk|@<AkPh;X!=TjWK|OK76==P<ZgAGuiI=62X*VGNBp>t=sv)$J9i*M`#@Lr8J*Njprez_HQm)Lxb4n$2w|<dF9HyguVp%<I_Y0LK%Kvt@ho@L=WrO2zn1o=C_27rA3dQF;MA`Tj?H6)TaV_{oD++O4&kQQ|}3yqg%w7(0PvD2lOGP<YQ4bQ0i5oOm^5#UMV}<XEk4_R0*ewS9}`u^CMQ>SN~sOIz`b5lgIZmRl;bzKt!hrlt&9Fz4rPEQ0uj}HkMlj81E*K0$J}LTgCEmWL<&Df6xXYbtmj$AQ3L^b5ga2219ffq<94wP&+*ANEZ;^ywE&TMN$B0Ry7yB+ghwoQin!(hyZSmxtl=46-9e{0Js|>YiS0uKpz5u<inECu!tsAkr&-95gT|9j;c%ulYlL(glQTzQ@*{5tmaV27>usLgT8=xndi!qnmI8sw%$%<`}1r+K{)>U0qG)-$v_|2y{Ac&y?TT79l?lNIy03%wTFT8bVBVNJ@*i&H_sjp7JPFWO`*Wx2y`Obf<FD*uP3CTSMsRQ1J6W^KcPv>Ee0wWG7G9AlFZ)8i{<ttF$pg2Uq>}~Ox<2)Kc4~bvN3$Y@KewIAG!2Ut>2kz)INJz8{#N;)U|nv)@{EmluBbqLqdzR>6;jIVps3IMk>9W)#4Bc^$8-A)=F}Y6YNZuQZipD6*36B9FwwhEZqH4{{9LmPBz#Risq!;4RzkrUFkG?CurmlS=EaV9*-#y1GhfI`bdz1p@0vNP=c_$>ga5t>JfSgUPJz!ZHWUXlW$yY`imQ6BgIGES!)ISdh@G5Xi$Dpmlyc9A&f#q)xR*yhsZxEKt49m|C9jf;J*zF<2Hs!=Ins~xP0IWnGpML$%}cCJn_;tfce$pYe&p}JH>#Ocjljs|A#ncaTQVkaX2#wPpZdVC7&pORt<Rl!azYDKIP-EmOT8lMf~I0WL0ml=7+_<5`XDC!m}m8%Ml<&?fO5VwVO(K>rBz~QphYMQ8|S)qSnT5R0Wl|2PGTe;guLKqs4N&$2=F1LskqC2{}~Z5p;<VEpu9h1@AME0b4VGJTipH7gcey$hi#f^v>kcgWxV;TE?hSgQ2+#+Zk-#;|^zmGN3bx7sHGm+b>&6Tg+{R;{Sy&TMPn#GT~8d`k=%}^;?}a><=>kN}ou3Z;F@GNT+LkL(<BENS=4L(9}~)9>J*+xumO7vI0fb{I;smrC>u5##yoOUTyDG^##-Z(4m||(*yh$iQy@m7#6!hs2rk|whzVulaU1XpF{FZVxeOpjCC?iUWGMhV9>Br^8)hE2!XD<w$a%#=V@)%J_{#%NHMHO160nGGYS=7ycIWlOMql*G;51%w*KLMVisJeqi>Cx7zRLO8$F>drS)tjph!=K&zMNGs`J244QM<<Gz=&H)=@<n(^N*9WJm4@4Q#kBGp=vQ0cfGvN;dXDH5r(d!4~WlmW&%WP`Y*K={&|rZVXLi4B+c#3v`VI55TTvjt!7py3VnC$QY5tGtM9a;c<R=OV>I+CGu6GLrrE;L^mU}N4bMLq_n`)$0!cq2UQ?CgZ5U(Mj*u;L*LLc{*HnaEzLi~AL(u?mq?LPZev0m+T90sVGYe24jhf7`^gQd4`o*I#Yv}SvJb&09mk(|C3gKG?Kw14IAs2Yqq`JNHU}Y;KNz2sRG5U5Iww7iSL#_VNwav7p6MjN!&qp!rclh`3(yS+-hL=L%XDL6^aM#y@hBkL=CRaTnOsc*ZkwarA`qT5A2AVu_$Az(LT&>K8Z>A(0XuKA#_<564kymDt>%Xy>h7mIoa3cg1mvG{6dqY}6}bhl__QgYSvwtJbCMS9sp8Ca1;A@zV8nJ#xsDrA59jmxayN{U1f+K*$`iI!0t)GXEsB6xeOf6n4!QbRww<c>SCYWv-JE2=aA{@hjYTqhz;n4o52Wc{?FU2+eA~uc+mNkn9L3*35$F#le0;QmFp>MENe=2u*t-d-wZtu;yK`8px&>Kk)_n-56m&Ok;JA^vY64)?zSES&G%Xa;AqJLF9iqH`lyD^Nrct_ufcu$tPLL8^V7M+eq!d6UZPM?vO-h4_zW^T%mZFX3;9xAo8n8agRG!DOM2V^7Y7sgn#3b+n2n_o3;CDB(^|n)vZ`^$v9kYi}$Ymf{vl?|&=8&=h29eGy@*~DHJH9)&<1itl1!6<(kJ@C;wgCze4IiF@AHjgh5^p~uPznQyYtYT(q#SFAx?-3xZ75#j@7dsVt)v3-m!0(?k45ww$KnW6Xnve^k^_&Gkk+H^&I4#=3|*RCVXf-XL|EcUPk%`&hj^B@a}iN-yiaIOpJV_d+w6rj(EpR8tWq>qC29;4hdv7$Xw$rKh`s@gd$B99oG3#u+qT$4!F)C&h(@A^1SB(8tyI02*$a;`bOof$Pl~983|^x@2hqa6ro^MkPJ&qHgd*<tI%-kYN(p7B%Li-mXu2hmkF_xYfA$INpV2~_W5Q3D`$D@~IRW*Jjprz^Flz%yLRVgTe7en`in;~0sHQ1Z4Pw5`vZ*bZ^{Fwh+Fb)7JkX;5dws;s(8obD2G_zWjq;6jhr3}CtAwWE1A~6<k?J%?xlY-QMSI7Qx-iw3pOH6PWbr28o>aX(Iebheh$I<~faDFplatSQlH^<z*xgr0&7LO_5n$J@B$(@yYwI4nF9u`qADXAHqf2x`nWrC{Nl&F+3$7ddCLL{dnnqlp>fa!Tx(xz<C-#_?n(-q#?0xTcUP`O~0GJUd{zIsn{_DbdU~wK4A2RT`MtI^kbsr9n<FKR`&3;*dAkWXdTv%NUK_j)4R!$RD8Nop4mraeEc!j*Gvh>0ics!5-mk@1hlmh<~ytytw%!Zu9GcCOR!F#kUBIfiNeu;W+Zjh-*6xF-2H=DSg5_n9*GiRaf*jf-!8+BdF+yp*{366Cs8c%dAn4H$0;ZBNIC2!sLgNUAPt`JXbZD!b~hifR$oN&s&(=$iCV9BwtR!jN83*Mu4{nuE>-@RXT_8FX+5i*Lo`xLL^@ZU+xHR->P=g2T+N0hwQulm@WQs8WPikC@{fwM2`qXy*5`w)-+apEjR$>{F?qwUiaY)i5;q5RJ}Ooo3iOE%!A+w+?ynKP~a_?P))@9Idkl%PAZgbx=}md}L5K6}8!Adj6c;fLhw0|6&BxZ1|GFLfEIJ(<f{pq{XFbLSyzc5XYYT>cuUui(Y@L`L)k6EiY+gzjz7y4HUa6SDh*-*TG{`DI~uz76(KM_Fr_+Ak;l5+0KS_Y#n*QL}KC#qHoi!fM{kChXRj1Id!tC|p^YRHM4pc~a(w6#FRJaMPbljLLqi1{J8a?fJG{pzJ-3S~G71OF+c0+cZA(Erq*ub9CZgM3nd(zbL)$YFy!L_ztm9tI(7ZfmM=8x<JMwE_VxJ0u_=Plz4PY^21@e57|yk3>iuh9AOzoCG<WywjqelMsC)7(gCGI!6Qwb-l4~h^`jN0K)|SGRSKW0u+}(3>4M5pebsRTT?CH`cOoyH%{BEVEZfAMAI9^GQ`s)N+sopzGe~Zt>$iL^)DZBUOaurYcpNQtEb$jA1x>`xm&d^~RCp$5s$I7fWX695kQMW&!lOU~SIBWd4jS!`-lPS@VjLE-=Snaj^8RX7)?sznK&NHYA&0aTQO1)eplEMaX?w+$E$TL&_0ajVo{LPRp>@;cXx&6bY2D;%S~n7?b=ziY-5$M#cd%vXBX_R<>EsGbsw3B<BC{I%zhfhkp(kNodMDE;(UaMUPfg~nm8sN#_p+hBxhF_ho{bAtYFAMU8B8hxZ<olG6w2vYtwze5DG(J!f-O3P`)Cx5v!lrId)z({kI&HM$AG6XqPn2V%=l+^0oW=3J&&847&@&e;*8NSL%|od2>D0GRbwRGww>zv*!j($e?v&1EZ7Cl9|;h66Xg0T;6i}rGk}ho?UO@h1?C1IUh5rJ1sfrf+XN1gaw2kt5(B+El%2b>8Qm%M4<0agGrewVu&}tXx2L*cFv7gUgv}<nJ?+jh*4Yb3?OVYOIR?LEnEGu6ddypO^yZg?KE82|W1(AX;KtoHNM+!r5!=eHxUnjQ*#y!SC0?`vsGz%rS^0Wh43%}<G{G#yB%VtEB?gebiozp;qc@1VSh5qdjCCB^5RYDKPpm8a+w5ZV;_urmh5}AFZM}WJ%<e`H6rR8a5bn-&Zx<G|JH_05V>9<!P*j3oi<2MC$wHyjf{>yDw106%Th3aQx;eQKQk6P211~|Hp&SYrHp-l3Z(Pa23}?3lY)ezNZNSAeHZ$HLs?&&Vfe~84oFb66*`EN{8R@jjm|J2>8ysBLQLCFn&O(IP$DW=I*H4nv(`qEAmZF%oQ8?o=5nCMlkgD)wZW4;9{#1f^>|uU22$QElz~UyoE6^nG!dyjQU+j2GY{VVFs+Q7X)r2^jBN0rBM|a_+n{CX-PGlM!<ix$Zy-6lqDo6-gYAiDM^JjdtcWq#Y1iO2lc@2lI?fIAd&p6n4S5ww<<uT)9EJmuXubmJ8Y$AFcKmg=6H;T(1<zV)XgC3rPJ)h65i+l+;(jtLvo_#6NYcQZG%aX;;0Y}yKvH@bzqcl8quHH|K`N^sD@U|v=nwWkk6LQ{4EY?)1i)XZx7-odV`%-((AvW*0%<lVrqMHbrW!5;ce~<6BkvpTRAz?}#q6R?V#7QC`$AO&>d)y^p3?ry|ULRfvvYf555nD1da$}7dS>>%+l%PIdUfD{hl69(W)>Nz%Z%&FKjPQVQzmIrCkBek}5>w#q49eLnkkEl(xQd)TcJTByN}XE0(<|9V^gBsC*t6uHdX2w`GFcC*hbTjEMZc3`jv#@I0{yu;#El$TC(70t%P*jA6WBcv2BIwcP-eW$;4g=Z+(3v~uYs+wi9{HS(s~T!l$4yc^vb|3WXBPW6dw4HL&OBoSzJGn%c+xlnp-yD#NJ@G2wuT>YJkg5$``}zy^#!FgUYZD7C!6TcI&M1DQV747zwYfuz}wGSnwWvFIRA}PBjHWk5Ltd=h}lQ>r_Fktxm{CRK;@j^|D0b@G0aU+p>tZyH(X>6HVc9qdYAAdI?>z4*4J~H*<cK6w!oooHZX3KO(jc>Z5Fj2B3+E#XKDGFgP9=32s(FX}o0!xz3$S)<z|+&2qDBNg79e=;>a-L5zDI9ZKEMj=;?k?wuyN<*9QaeJ00K(LlN$^uFZhZ>1IJHV%i$s6(d%29R5|QT}B(m2^_5AFKG3Q2CCXTGk9U;r(851aYzWiz}n?vW2hF2J&(Yx+s0-B}0alq}j9V|5X7hU0N30WBvi|l`y)7$Q}{tLQia$3s53pv|or*1<oj(4uv1<*M$QP_p)*MDaxg=7B!;feayaXM_>m@2r@Xj;;+v5-}dg5>6`b9ao=~iTbE5GtI^7;Uw-;;fCMb_xHd5St<eg%OrDACD4>G<BvEPQ9P}BFWsMXA;$0^N%4I6$4ho5qTCS2pyVB!PAzQ(?QU`(_CsH~fL8B8oaypz;+Wh|?oiTsZ0zB@>pGk(em}SQHXGxfK!s4n$Er6Uu@MMxH+(b}$Y-+$rpAo~pfT;-y@rmpg5()gKrjaK3)hhJVdrTbWA~!Xk8z{Z?qck1aSP~zClCzKwwLLUQR-CLF`Er91)$k^N@$%esGbWe~#mFNWGWfq9J&o`p^L))}M+Gs^4A4F|mg2VNw}eIpF#N-Mr~D@mYB>)sJUb{Ft+Sm7lXLD+TUFiIiftIZWWcVdsd9@U7CtG@#U}I%kPIls$CMwxIWCWhq$V9%DFPXOrWSQ^T>{gtKA{EZIqzG2>=<t?B40yt891<;!hfA4JZTsI)-XciP;#opW+5mM)U-^n!>|?UVum5WHMRREerA`o|MtLYfky*`N#P24cJRdd$*Fb6t%{bpF)P(B{ynZ>edo66K15*WORrA3%E55q!ve^|cqUBGB+aHe<)=j9!WMP?g(1Eupr$zo^eOhuDx@jjB`7pRhP?)r1f2}FM}yU?P8u*OCP;gdRF($+`!8Nt)y(U|an*wq?Ge3r4%Awj!~GXC2}-(55*C83RKs<2LNWgd**xybNX96D^%9PEwI{TK^1_}Mx(XxBf3Gl3wjPR%s=<Zi{-Fpdh2$hKqr`xTpO&+RC0m>*+o%uy!sb60(4M|)iI<@oam+TOf&tyqfGBuEWS4KbVdKw4&Z5#QnORV{j-zj<Bj&fYIMI0ffZl7x0_U<--Fq#v9WNYeJTCUDEDNCHF!D7N_3RK7AKf-a0*Vx=Wvlc3MN)9-m~1p(hF^xJ>|V#vw%8rKybeq?=@uBBAR&ha`Grl9_s;VPY^Y{5KG3F%Fw+#$DL|6i$N-f;F4V#W4#i}ysmy^#=iCbbCQ$6EW|dpSp4tQfsDfu$l3=EM=SXTv<n$lg*YDD7c67V4IiF6NoeS7ZeUrGxgZ6DxDO&%J_xldbmL!jwodkI&4~^>lmKi@<A94W3N_OibRjd*_{xBG7{l6zLxdFH7eu~qYi#16<P0S;9r;p=lTdR^}@>2Q2F${n!v97onPFC9gDv<=tywtXK1#HaUi7Is|1thm^sD2S7n#1023b;(y;E7!>`jeQT{Uhj^dmU{A3=b_p!!~se96|?!Xi#*Y0rR8!&(S26*ds>F!O}tUu+D~!m&<RcCp)9&qAJw4!*quYbp7gursu-1G$syxv=Kruq?nuo#4>+z?QIb2^8sjaa(#y(5YP6b0aQHhL~7u8!S5<}Y8j{TUU<u-GMS~yeAg!C&m)|v`=O)1YsCWC;bM7N5Q+FDSCU024lZxs0DJ<B{W_HPWq6mV#0#08-7<ErV<Q(dqwM;EOgK^h<<S@{HU70IS^<R^4A2ER0-CK4cv>rEt&5UtXrYOXm|)HiJY3PYr>f~XSmbRK?Nj@7CA65LB(l<M790{WmY<B8G00^$_s>pn;cwOTs3H<-S~NmZ3typ7rys>ruhO#`7pIz+5FDOK{@5pNKp<oVKf41Z`_G{BlIr3ycdJQ@!3f|;_E^#>l2;IC?&(OWN%dvSf~&5O^fhmTrrwQfOT!oniiSZU0OE{cW*;VF>#7eCEcY}NgwT}B&E;ilIbZMVp~Ry!GDK@l94rFZerQCG81nsSrb7q5Z<U&rZ}ksRLMos$y0j%Z&&fSrZS=E-2$b2?rE;4<XcGL4WBDN@y$rrUJVKe2?L3KS>7S_On7x!E!BrXzd8@baRYzlE4g(`iJw(Z^m1b!qjAPuAS6-gEj#YNI0L->AinUmy4{lCYJAJ-3Z}JojYaAN?FVWE9T;6UEQL%tB7z+<JiNes_#q)N}?YO>iCl(++$wPg9P|O^c#K-UDL0I8-{sEXmVpXw$NBoF87{~HiM<jIpidI7Y%U-a$l&6w<Jgg(r`XeUgnt$!0-%s>CW_&kcejxRj41HfS;60`;NupW}jsOoTSp`|5-t&`)*PFSxLjd$sA)qhfMShO5QiNLV7blevI6(ZF>e;DW#=AHsu*APfH^ZWaSeTSznQAPZ?8ck?2Omw-Yxs(D(Lbvdbe_3Kr=;fr0am~=;2+$|=PLRRCjioZ*22KtmHC~T<ul<a*L8vu^+5XmL~^*nHZ`M7AW4EqiNkui(cB=J1Np7&1EJ=n+Y11>!;lTNnJcntIU%dKJ>al{nRBlpuU-1aM5K~*Uki22|GMt{Q?kthn@fq=|5YQGQNpky>=@E2tODy|#g*!Y%h7X1`GnuVQpwZ8;o5dgre<jYQbwQ^8s`+zF=w2wlK7WUw0O65$BuoiV&=f9zRP~@SMkm&onn;962}n0Fn<vaI3L46ibLWA)d@<JmdCRh6=W*XZ};=}g~Cg@FReC}8E~KmPMsBlfw(~@TucplJ~rGhy~Wa{&`DVW5-^#igPY;<|MPHD*-GsU^LI-BIH%D@AfP0#>QNDzDE69WL3oD%1aWvuxQQ`1H|Q!uIgRy?StwVb=fJ=%f51|p`f%X`-Cv8QuP}v-iF{E#3_SQFe2etV>9z33QFoVgEzRc;P+k3vx27<aIN750cWdN95eVZN480jq))qw66V5q|aeOob-x?6+mujlP`-y~v6A#atZ4)hr4F1&kXy6tqHjcd9Ztlx5eYOX3pl57cJkdz$J{la{ng3z$oLKXKY_VhhYaQ^k4h$Wc8TL+p1icw1Mae%mW`5Kn+Bue8Un}s3`KUSLF)7>M2zbKXM$)rt{Bjx3_uj_ej?^*jetjLgI{InRRpay*8M{yAx~$j@Tf7$%!^?&O0};KH>F~q(aqWh7<VxEptQT0U!YUf)3;XcvD_9O@IT~67Ylln{NQ3le6vV0A&hy2j#z$p;-1%=+B2`4k{ZMAR9vncv1~#A?2ZwZos3PgQS_hwQgJrQV)k7_gcqSAg2i7)^Si+&@wIbtadU15|NfxdCp?U`NX9vvbSGe?j#Uc<(QGAp@xpWPt7Ikp^uMX&motLABD1V2kqf}xG-3faH$kQae!nxi+=!f36!)jYoNG(pTC8(VhLb1^UMsp%95f`Zx(++|NynWZ-;}>eY?=3xAf*%Tq5p^ZO4Kg=++fijk-L|7oUS~6s2#O!o|KG;!)1N3{0uXJ|4i~V74E-U7ikv0c*jdlRLmu7fj5{O4psv1kD(5lb1|DJf@v&R?y+C?>1S3HfW(M{zINh<#<#2~RY=eeem6~|x5E+Jkq88wNs(M@<Zkus8y7bQBPGMAO)JQ|8E6;=~#*vP<qp&Z2e!Q+}80_TvSyRq6=7vZiM3x_cy|sht*5-OLEBbx~6J#Og2gqYafJ7#YuF%>Nr{qN>cv%oB(-5V!1sAYTGLibf;Gi8wrtV>B5U_FI$btgjf|rSS1ls70-&*OVaE)2lPmd*IxEO+tK=_F|wc?-05CkM+yLpOsuYg!z+_K0U(!<rWQTlo;BYz=|QO!d5X+HgUL%?gI&Lp0t+f11-8w5VtQZmi3|IA9Q^f3QFojTc5vM2iOD=ZhA#{^@YA;8`rf`dhpkf9iiF~fkoPrzBBd@UOcNU^&$$UX`crB=8B5HP8tYQaE?Y7I-H6|?$DoW%gTEQp{CWcs644B2ypu|3p#Ke_S>Gm&+z3zFuZfc+fIWvP2Q7L|2?ncnPxHUnuhrZVUTy{(|(#+jilgY2aP84-?D;6U-_`86diCxH(Tc2VSdo?CTgXfnnShQ>bG+r2v~%FIamn4a7;b3MBdZ!jAOV*nsOSx_?VjE9c1ShOx#LHdus1s5)!oz-Ha=4co|(vnNIxM>-<>kzG?qN8tpMhp!(#V4nFYZUFh04~^7FBETqN!0-^+c`cL!JR~)8x+kBgLny+U~EPfg(8IKAD#=+vVs^v)XHHIq&?BYWYrmnwbIx8Q+42;I|OWC*8_r~L1$>8s8<{T0GYb!3v=!;!!x@GSn2XrTz9%#f13Lo)=;_cl+&~lsq51tRgv=}nqcl6@xQrr?Ko0GAu!=}vcWT!CUSHtB%=25-$i**SgAt~;4N)1=Uk<byMPbLkhcDOHjq4KxG>ZN&_!y@u1zc<K>1p1zr>s|1zt+4CVe=@XUltur}Kxk7`#Dm(@SYzJPD+P1InI9K&CA0#!fq;d+4@i4^&t7HQCGyd3bKUH%l>j-8{|@z*o02L5aC)1c*fj+8-6cAUGW==^)BBAiY);h*opiFTh+RDrR;u3nTB;=54I5_#t*|P^5#nYzvPLMj-vj%)JreGJ%&5kvt97FG#K&R(XW6%|MzD(4hp|L0dGvXPkgaK*4Q6c54Yu8~!;;L)M=ifH}j|+}q&9^hm*CP3fMQ$-okYpI~_!wJPRp!L1vxzSy_x=&SR%kbiC&u$0fZVDZ;9Ld@|Z&ek_F4p!Kv`NdrD``NhKBNO}D9}d$m8dsuos~4%hC>7JSSmXn1>|K<&cXG8f{3+SAmr+clT-ryMl07%07CT(Qa0ie;-iyTPRQmnHBhUC~=BR3E$(t!R+sTC1{moqv51YFZx<%G7Udsyiy#PF4UUznY(<;&kjXO->qoCWx2>weOf=#aRGBlH>Kh^-L^gGVb=1`EcyDmK}0$|JZ2GsY}DxO;hQgO0=TY&pe-J3%W_kczy@Mol$QKS{s$db8_SHS|p+&Aa$H4~uR%|sw@nkc-TXugz#$aY-A%-d9wLX2~^E~wDa*5ubhg0>VWI8oGSH9UdP6Bpc49a1}+-@mDxi(jfA=31lKGNTzt2IDA@`Iw__MC~q*Cw+rur?pfsg^$R9m2l0xHe%wY2b^3}B4UH8sxbDN2kLt>SB$@O1RmW18xYx3deu|^@!hD|ik+=+&%G7F3z|zi8z@n%xE$^lkx8K$Yp=sHwm}UtI-=L<A;`lwU<Re;M%a!aAH1bKH8I15vO2nS|0(PFJygP}JqlXTZ~{6{RUL!wDX0-RY*kft4pPe@5?FH=Iu@to;N{~{9dpNlXK;G+pWd1Bp)EZo*N&ae^1w31CbTD37CTq+ZLUNLsH(6D#avKS!vj$3!v9}{N57yj(Afg)+jTpm)IVAgNjl)5$W;(vI0>M6_}xNcaA65Y(NTLPVp@I_6zyf_&4sH4_@yXUKN%STImJK&Vlc@XTjm3O2QeP$r}Sf<y%y`}UVTXf(amc`H8)#LNi@E3(zcHFsmGLPG(8$Y1D@<?&F64AvvmH(MBXam*HmcCqW&r&fMgaxGc1R(S|7HcaU;Ri90gSAfmDq1EUqT`(y=?hmZCIVaUzHBC}PLoW#5;FOqMTmavI!^9O-laFtrEkW9+*YIDx4yls+7m5DW37KUBQRCZz>za7{PVkg(x&g7%D(4@fFgk&ZXi${^&4K6c+hcwc>kp<Oxy$XuasxgE@U3xJwInGX?ldun#P>z5Y$_%u3rHU8{`4jJbY>~}H^f<fP(F>eo*(p<-xxGTM?oojIqB0}T;zy<lgeJqMzow;6Wv1+RD*R)*X|0$rJ5NMEUo7$uccWmU*Z528|Cp&~MN%`ASK6b|0v2y!JEwk$~ctPv=(wEr9sS1<T1DIW>!i+pwrb?apQ(z$aAPsQqV)`Fa$_H4Qz3HSI5Mo$^cjB%HCswEI_jJQBK&ZC$SIG8Uz=NsnN~JXbZVvs077(oU@V|$?z?3uAJJwSLj;Guq+a&6$#Cga4fNzro{vv4C1;MHK_J@U%y&zh*sP!v&_|C`&@^qCHl`Lx%^OXq!==NA!n=;{-Yo}7idRF+u<<#9Ge8waGXD8IKj_tdI)rC2ydfD%Vyv52KhfLoJ7E-asJ8^u=D%NmjKn67hOj8c#)Z6{B3!v^`+kz-oY<C`5EnX;22NaZzYcx{su@O~gS9W|b^Np!Jw#!3|22-a?O}3}bK4t#HI{sA;vJw;|U2I!sx=ao&95v0}sx=W&^Z~TN?USt32SMKc3Z{hOCg|esW>_x1n#Y9{xAuWm%GxMT^@)lv1s37=_lD9YH})X~MSd}!tIHpeO|DrnU%Fm%q)kpOV+Pe1t@}E&f_sd}=+h_^E1<q}FQlmC@TV3->-<Q1yNtHjMFadax}$qP{Z(*)ZHR*u?cPx>d0up}(9&wL>twa*omvOIO;F!syepC%qXBty0h2e~MeDjOmNwI2AxQR>f_5$980@Nmb#mPd4NOr;$3wmC;TVUq=hAPj-Z+Zv2Xsvtr%Z-~Utlqz4uQBNjTN%H@7)H(<jRg=SdlO>_0>tDG@&~I?#Nf`dX7c{Uat@_YWWIV;q&vT@pN`oa49l}8ILk8X$2_fw`^?KB}xVzK_dW}pgYpDXE3-g-{aZXwSAvoS14t+C%}M!el|3I_t}cl0^~FLMyla_U*9o_JsgnZb2nOJE3hrYTzExdB(8RrFgYd$%ab@C$oc_kxiq<SSQf!I$RLtX3e(4~t0*+>KTmb7lt^sJ+EtZ>tieg5DTTYOo5iV)-x-}-PLdHr2#5TtSeisvLjUjPm-p)ciLY7|jV|NQdQiAxuEK+~F}loV{n~1?4FMx<lZB4^T#-#*!hL6ANErt3wKX#^xe{8AkyjjLKoiHp%56a(we-3e(yx#s!Qf$oLI|b4%c~Jso;HL|o~vZ*#{Fm<=C)w14dtYd$z$PdB%t~}6Hi~*0G={l9&boN2ai7*odISSo6fb-_Lyv>`|L4EiMF2&i!F_ql?*dHj2Go<;3-P@%t;P#71RDk^7dPb=5l#}nyq@Mo?U_`a`Bm$Q!K7O+=Z4n@ONNFG(Dbq;oK<vLV7v8ajvxQ|5{B8XMNjN_$iwIvc0fzKzE3E=+eiXAo?Mq+!!iFEi-dKL^eOb%y2@tXF!2ERob!)Z4cp<BYA3)o#S%_(gE)hkP3o~^`gvf!%pasj@GEk+i~);S=J%@q9dfdoa!`BKr-;R%7_8~2^)e{pJI#gwT4&sK4$~ACa6fpRP1<rp^Uy;flua^;y4pUz#g*y{N8v?<vS}PaZu*v*J29@72b&3q^^Crw`;ZmB*xn&Z1y^KSwLC@+-}wJFnN~I|0*SD3trgN1@eU8Xo6^AhHaF<b0iIqG6C_b>vWu9vx*=cUZvI0{Mf->9j%adim@yEEi+2*PLpCHko%$X<Cs#UVA2;aBvp?DymMtRT<*U9hVpmt)OJb=!!HGkD0x6B=+NS+1JU!AzeR0Px^hzJIaX$rxQ5~bHIP|kOi3>(-~F=S68QQy$?5thMjD|q1~2XF=t<_$X`$Yzc&O_Ov1m7QkT4R5Hwv0rhxkXZiMY$_Y1yDyG>(pF+z2Su31Q>c#Mt3<MA{D(i&+XOv_9+^h$IM5b$4HBOiKn5AfSBMF$xP2@d_ui25gG4{+jVfDV)E8BeUlh8#yj;ewZ(h6pxfH7Dv@17f%2uV8R~YlVsMag(_eu>iwYyJ`R6m&B*1uT;|s<1MQMzd9doHKO@gVIArZ@cNS1e>rQm`NtSZb_<LrXn1I=(mlE(2@2@oj+-rm`;W4pIxhW_$$urZ?2ar*vKf^W9eA>WAahT<(gV1buxqh6!d+`sCoYF(Y78X>`Gv$__xf-SLoEIZ7|0J`xO@3sSl`e%1EYQ2{9VQpYRxAP1{&T(4Ahb?v_%4h7NK#988EM0b8@10^i-F9$I^@AKWK=K>iC85g6ve?>dDYS~&)R(uf^2W-Kgk-d1!wn=w{%CGdVk;VvO`42g97s`$wz@A5~c#l1F<9|E*<**_KAgk?lla~aEcN<44uR`UW1VG8?R#xRar(gm6$MVA#Q`{W%^RDZdtDfWTowM08+MPR``}9d;PrdeP1|D!1?RSpqx6y&wqHj6L`5D59I(N*k1dvg0L(24&PDn-=QjfeINxjS8$u0TiJH6YxB>K@{wGZ(QTTectiYT1B*v$gX=wIKW^qTOS$bc4_wW;2IW_;DaZ|5kP3YL#0G0PPa5XE4ZV~08F1rX#+E+QY04us=*8+zSM88`kLm#_{Yv8Y#g4d|;kYqo<jYkz<-<5N160r)%4$ckXagX{3+`OFOYrK%Qlxq^h@>J!j=oib70^hQ?ff(npk`IXG9q!B;|u_>fGQH-sph2&daafykc@pf^V}(K$`INnbLFyVPykhoijBH!cxV7OqrgimEb|8j*6d@59@T1&Tf(O{1Lu~(72_!^f8iw6;1!zuVq|KQ5@@(NFSXZ|_K3(Kxp!?qy^dD{DHc%{_4FM@M<5*ySdoZgn5Y>VW@{CiDk9-kh(u9`_6BV>&pfz_kST#W@oZ6CK`=VxYPe~80-is&;O^k5x^+&l1;v)APgjB@>F=AU60ts=-ZuP1H$9Vkuo<QqW(L8gpaQfvLa>G6_<4O%BubLn!tJfKj6kBufYSlh+511#gH!ncPV*6Hsy=$Grus4d{D%i%?V^5i!+L17?{CJTkdXjvpM?=K50nU8{3hCthANN%VHWcKZiu_yIB?6&L3~!%@EuX<-Y^o0DK^SiC_SRCmLuotgWzcEC`^QmQt_lBEf}hgu$Axy&VAq3hAblpmO&hQgF>_Z0r`7hI+4gV&R>y?%2kY|$%^b04ZLk@Ox6o2FlOaZz`-pjIv5XYh;H!NQ$`o8b0~mM%xfDB^omfl7~Q@YZ2yx3lihLf;EfXN&e%BOY+xB@=Cf*}((l$<gPI92Mfzxsc?t4yO_i1`g{X3By%@Z-dCCnlhd|6bWQVY20S1tm+EjPAyxL?fRrID0z8dq8r3_wPbkJeq`I`|SEPE(#9Uucc&DDTo=WN5u|5CuJ69MSi7czo59wOs@fcwIp+RmSt=~P7w@eH>C`{h`z{%q2`FWqZ6cR0CCR=$APyAjF3HYG+dvHHNu`}72G=-)b5PLAu=GU{~3Asl<jEBi&WrT`S|9b^G?`qdwV=6NdjssXljlpP((@Em}qBf4Z1n4-Lk;+o&RPIv0q;8!@P=sUJMOkCt|X!VA)xW)*8HwxApGa~w91ewZE1B_EQ(FPBF*3hH&x5$zt>y+=2rexMw3`qhvE68}}EYAOgyBTfkw8(ei>?H>E3&#S`oRWPVOl%%{ChchkwQpBDUujDU`65-A$H7WF=dw<PUk!o<^r<((rc$Z~Td2U9Fgd76k&RRLh;8oIsK*MLKkoYs-{_>V3j<K7#Z?s@1@S7X1I7az=4uLZQ@TL>!3&|xkIN-wb`2Y0N;$EvZ;$VT4+pL*%N%XECaYjD<6j)MEA~~pZ4pl^KbM}TEe9U$5(j}N<#kTr;h|jpxUd}qw<#*sCnZ5_#XK<My|B5LjV#GA2K+tevIM%4;UcmdyGCo_h^zFHhb+|bc>Od9Q>jA9UGo2^ag%xY6@<${*kn*+r-32Bsv(@?IXkH#v9AChJ<B!diY(dAhDkZjd+(N8R}lYUujlePMnp(E@w}$s4OrTO;PeuP_E3k5+e}XWSayGk3(Rfg6;38;;dr<?ZR^LF{74Gx%rp411~p|DmP}=K0?OAn8~dJ*dmoDj@^}iosQ~ALOik%yAQF=bvbgANt7<9W^Aw5wmDvzpB=z2^>JLJLI(4ZOjc~XrLC|RN2g<e{1!=`^XJYk5C4loV@x14vfDIy{kI)8S3N!beqa%wQla@%EM;2U&CsTGRG4wD%dp25fkfJRj4etrEfXg+wmEQAXE%pko8mn3abPA2+1A1mx-^%g_6o}wP2*m(mwh9R5)56v$T<(oTj<&K?Lhs0q6=;wIxGMsS17Y4biCR>*c}AVlK$8psIOk#gpL<MWnIs&XX4Q6mY@jr>N;5sF*PMeD8fJxMW%owpq)esj@uUU;2P+TH4#MLEjQ91X`4~Z4oKu(Nf4G4@?b9}b-2u4(ruA6oi(-gGR~mZtz9g8mHFv)v|0w87{E_|<8#m#@%)3p54Th^ObE_<0{_6LRK&i_)$Y$98lQIsT9BWY|(o<ZIg9{hWQo<r_Y+66la88<FRhcy<_VnrVzd=V$9vLlk(lsBF1RUDbu`g+ZCqoPH^cZhw*DW$f{5s?+B=rQa@wasxe866+1g(rM5c|M;KgC})1{}v}7P2uWiLPxbH@Swfy0UsobRB82f7!T{xK!W2WC<=_eI&ik3yg2}IS)C2ehyfkxV51zVeVz_qPz9BX0mJmH?Wjh1hXP40DZiIUfA~}%@W123$G#%Lgz$S&_c#`NeL>1&A6co6Qgc2HiP$|`FtfQJh(tNWoVTDHg+9QcAhgoJ)ZEqJJ?ViW3-1<tU~BHf+BJMm_vnsvP8n>o0xDUq09)vTs?MAS#&xmwLM$NWL{%K*lhNKZ-z|oE;-B9)HzyB<B3ilU0K$rw_O=TFrxN1%Cn5#o%`=W)|H;A;QpMbN3@3CzHaz>b*TnA=mrh6M*+HRAQLqpbJGC;%+vz8945d)g>ftWUFE&27p7g&d-+XSvgy5d@1<L$lqsc@k|;@cI1Et>2nj$QECCAv8v(v~pB)XNm!zMbgH`2RUvy@!cy+zK-6NH{TO0CjWU)xnOOPw*oS$VYX>ux}{#8}17;>}pqTheV7N**LIf7AgFF|O566F84F1MBPWgH<CLb5!Mo)ks+SrZBd3>Yx14;&;-#)9GCz;LwH0!qLg5>a6~a$p=8&htDM8V19`F<}@E5C;|5SI`QtOd~ao23i^cB%1Y%1gLaWnvTtf0M{BwvnZMm4YWimP#S2EC>jz}f4=|JZ9glNL1AD-9S=jb86C%A0JXL9j$S{$Zg%wi3VBp?-$gj7Mi&2{3r(K^AliE_Kp-5-<Z$>#O1X_}+v+`a^ZB|${swuR4T0<?vv%|ra<r2&6>~l0go`&ZJmw=|*LU;Dz|3S|D*s|-BmE76MGn6D^#A>BuIm=x=P&aJa|}Jdo$mWD$JJvs;eUF@n98dJJUYDG$)oF>HWCU8EpMsdQ@5?%?U(Vk@7DGAFWI4-viH`y2PL?>8x#I=-36KVJz-P{5VWnuHDh*O*`>NCzY20bs`}XSeF-w#_b?}Z+nh1k>e$K9HTGj=>_8eGWN6cjxaF@CqhuMwZN06DI5X@sn-I|ffgUw*UwYl0;h%fMZ0(1+_~E>eR37{e>^Hx_f^2j0@B?C^>!0-v{zO@pTT57e<y<Q*+<*J{cl}?NK+lEh=*yU@$sA<%puWcI8kXk{crI(Bj2|UgC2?i0SwD1PAQN+G!7-$}+z&e=^rw)<U(wPr=A*Rw6_+2!Y)SvynooXM;JjylyL_?;)1mJJVf%nh_4L`gH3sOj?4NE-JsHV|43~*%q)tpV7Gn)A?%z^TZ*u1<;&r;4%)-BY)l=)FO;-+Mvw9f`{f*q}s^0w^zo&Dd^b4!!`dRMfY(>wz=`UHgy?u}p3a#ywky)I~DU=-46y>%j?tQos6)9=r>8pt+uO%Yh9Hwn^8}0GOVV>RA+Ow(~kK3p?Pn9WqAjL3;VY=~@lr*GkwIdms-rGnWO&KlosoS6_a;&!>?C<}4kFBk*(c^va!Tx{F{duiT*GKaT#Y!H=o2MKUv&C!?=Gpr|9jYY{355<<!T}<hq>208!(*x5eDB?Uh3zVY8Q*&WlcljL7AO?xqtdW0lSN$^<T#a#2&0$*3K<bB1ONmGL<PtS%?K7z95!LW;GuW`p+Jy`wOGaX1LZ{s1hG}gFc&6JI8cEJ4~Y^Xt3n`vhz|~m7AG>00g(_69%}<Zh(b1mtV;%hR!9ZGg0+Dz7?TN5hJ;LD8x&AhW<)j_7TSmsD5OAR!2-!ShB6pDP;j6l1A}s4V3W6_3QEwGKTZ^7nL3KFqjk%c-llB#JE9(pTX~!#&PH4(WbTr@yZfvCo>~0pp8DuX`?e!>>+csXJO8I9N8O*@^ez6*JZ-eERozv4dp9<Jo@Vbl%<gV#a?xExAJ^5@zp7nL&N=M<?bvD4$(u7ge79T%4Z#>CofI3~Ir+b7U=#-c0_!fExch)0N!@#6obB%1!?z(qLtctQVJwb8tR%Nex~dU$Bm-dp5D*QD1oCh^77?#%h<OO&Q<Misn1?uj)-c9KrOv4ZTe4X|$!~mujA(P%DS_2i?vn_`NqEaGZCLjc9o^%C#d+~<lha>aGYmrI?_Ta1cIz1-53c5OnQ3%rMTf|VpFU*#9{TR5B5qIiyVLOi(hSg!+NmqJ13ppmgkLJ^-9z;fRDgwnJP~ha8Z1B*m?W+b3+DP$$1n}4Pg}67&(>&+hHkoONYGa(eEsp{T~tc*L`Bp)5z}|b)!<_%5x`KHFwUp67gx;cS{ku<%>i5B5&R9o?J3{;a_6keKBJ`IX4RUzN8f~=I79m0bP|iYi{eUf5`_&nSHs@1aL7IXmui6{f1g$jzuL|BDf~-yA*Rso-bRknS2CGIs&_JR>ni*prO)gcoKbqx+p+XS87)G9>TH2WIfhLqyiE_sLX{mEi7-S^2dL>qYmjYAV-K(*wHk?Kokx<s@`ZI(wT|ELPB5MBuYRCrkZF1gg7j*Y5(#=s<Qr`f1cE#_S;C&%=XnhHas|UkURL2>lMs_%)xHOwKhm#ESx1!Q#7u3Z^y1+am$!t5uw;{pTI5<K@)JHOsHFl^RDz}6!9!J}VngG<G&#;cc`|&rpc!*h<s(>|uF#4KpDt<2z%{RqfF;c3Yi2@+VI#6TfVf$j+<!~hDN-~<eL|IH%O{^zG=~6!NlbV3C<1!;oIuh5DOecBXhXV9pT2~0*}0mhoKg4TU%PF{xigpMdNKDsMlm}4zpRWFE0!~7_4?fmPhI$6#?CEAv=|p(Et|;&RsVI9d`5a$15ZPWM?$f~s!gd75J)Vfy_*`c|6tU7!{^1~C(s#_+eNM7_Vz%CXhTt`ha9<?h!z#i??A@2D5uX_8iI{cYJZ;bWIIIDCe{T*&x-o3=9cle#i#;I5doLHJb{if4}Cpq^{)pQ3CN=FS%Zt}{fx{rjPS=0!?Xro08a>vIwTzdOVwZ}@`cRhf`@}Eb<Tf<SyV!Ge&rWlZAc6bOKEIq%uStmZodLJaBK#~QmM{PB(@-WwY6fjg4d7uA_Y-n8<uR)XzH4m@M-8wwC_UnIv^X$)8a#orY(%nm)(t3@+ZhH=buzSc5sl^=$|BlK9bg4@BD1{n@D+pe3prT6>izFU6`p1&9Q4ot2Quq4P3&e`B>2&R-MoXw4b*OE=Rcpr%_mlBSn^M=(vBt1i+z(owmmU`6Q&N+)q@t)TZn_->85FAk`d=X!s;{GNZ*@-V40zOs`}ZK+o`Ia6)00R$z8a<K#$r4s4m~b!wjzHQpHv-zAmBH&qFg%vO?w=tUl3$~#oxhl`FvT~V&N?*0|}OKVDDCVqo){gs+9eE?kh?)?$AT5)Q7@<H%s=Hyb<YCEZ(Gg?a1{S7NS7X>?&Zs_@U8h5=4xoW9o@YY;qclN0>4LwDVb>9+g7LRqTUPN=6<7j%?V=O-`<!%~q<^5~JzQ~1xmGfKZ7JyS)Q^ICd`a~`nVZ)Qo+T~K$g4_cHD@^gyJ;n~nr@u^FA&fKhIgZPRIvygPvt1?|lrFGdZ*^}?Ys_LnGiN5%RG$MnlGEp}SJ-X!s>DZHF|r7Ll+^?W%LE<Reg;Kp73}}-<6yxl%=Vil!XbKF@INk6Q1J7!6|!OzSikUDbr$Odv3N}I?{~$13dc4+rq=Wtrv!4pQh=ll8u(EcXu-Y`4O3i3d6!-*vqa!h3q)K$&98T4n1^3(5|h^Aic2PesK$Drmk&&1@m*|!{hA)Yd-RuQNWajr`;uJVl+AFNMa3#eH>~P#Gu|H(68+6Nc<EZCQdD=FPwV_7ivOHNui3Xtt(e(&fQ}MxF4*li0t-5HI_8-*T-`RvMw(vyi34J1EH((Kr@zxET+<?X<RW9z%!ApqkL8pcC6XC}Ei%$;oqgdgw0AEq9e<SjvXba*Y;6lsQF=Z?gTT{&t{A$D3J8tX#8fx}Br&J%C=0^oy~+1I(9liGncPhIIJm61__?cnFbyJ%g;`DSdScUr$oz_pt(s%Y1#<uO8j2R10hv^U=dfuz#Z>2_ms~0_Mh|9g;4oe26zJCx<fmZn-OC(X8Gt2AnI|xs2iYFv1ocOaw$ICFB1cTy2zV0b95%*T?l^`QfJ7deY$ql%pg`=5mm{57p@<dai;0WJ{Ju*i@CVNY(!bR#@Zv{Z8?9;xp-rO=v+zAXRQq*d5v11c7e&0+9sk|cQSGt8XnmMTp*W^iqbAxETa?U+8<6-vH;iXJr@}bfLE2r3{)Md(@L}@QagJCFnik)eyeu9hh7e0H4uUs)0^a5Q;LPML*twW|@iA4O1^)RHR=wrQ;x6<XWd-xsM}okzZ^mpBh`czKp8pykec}pV(n#wpVCO}?dfAhuJ7bL_84{eFX^#Z?{!D+{u$UpB3l}7Lk%2Ljfg|QU%v7VGomt-d@5qZYYMq77H_&V<m;-#B>Qm+gULPC|-;_!%>P$D8J{1^(8o<s*)gCu*d?(;bAF>{;uTNLMr(aNNZz+jKOMxozLabR4I^<n!U7z%^VlrV7I{G=E(kk`IpoziswvH0pIJQx^27c{|GoC;yAh>aQ>-14qfQ<BK;B69i$7p5bv=wi~42F+-Bdl^cAd9}G2Kdd~i{A)e@WHueaT-$G%Rsu^&vCyT3dJOe7r`Oise4lYOXG0%L3queCB{U5t!@OCHFpv5wrd09$GGLHL?h#Ui8J3XNlF`*CAov%iEoDBv%)!~7240Nur=Q<jpNu7eUa^lH6;_iyf~$udMhN#Xy-{gS+~|!0U|drzgjm#)gLdQ&y>b^OAW1zQ&#e6zt!k1JCNWMwy-uk*d{GFDj`ahQG6fn%le)_rtBheFql2&<x}q6Tg;#zCk5xnagNt>h4C5VpljKm^ef8yZ}u163Fd4s4n>H3apLGp1#c$TLrrOv&nnnOU}U6aav{?n3%2-v6~CmRwOf;Aaat{d27@*Oj&-nvL0-m;{q76Rv)`SwNF}zT%!Q~_tYpVFccKb%2Y7MUfqqXOryE#iwm9)vuq*7IP)z*vy2US(=!VMIEmI_7RtjzO6_&dtCHcxsa44jT(;+-8OGqO$F}d&1P>T9mdro`dXsm3ofPSpBc)mLKTlXAZ#-t0$SqnsiI>?EY&qAoaSAQzWuI_1or?WZg{(O|4xSE?2m0IxIS$Kp#L4A3$#NSc&{oAL`MJbG3Dd5>HYGzjM2x(xQHGzJ`H4C?$|GWBROL2wvG|?mqU_F?(krD>6v_hUtz(N8!WXT}VG~?OtL9%S{w&R}XKM^~Tzd0r3|A7_S5a}&VLkeQ(o4j>74hDB}KOOPB{mB$<$ca;*1Cx@yZ_0!Kn39p{wp3_&SZAoBb(wWD2B__9xmffN1EmNnxqAWBGsUDa;R?ts5&u+}CMjEekEL_TuD%#bb-~X3r(-k2P$u-S1Ft_!1)hE&0#2Av)IQ5Z_5;Q(O~68;XV)#OBI!aA$=Hz5q~+2hs@IECWxxPntu&d;ZhFg1zmbp4GwY6^wIi~~^`?j5R5HZc7;7`c@-jzW=M^$Z?S3h2X`FmWf(4gIP>jty?)7q4_Fv^&S(!5-kiVL^k100pwX!lmN=#M^@Z4%qhlFSp3cD}^su04l@+v)+G02UB8k*rBDr6x(+112}N*f%u6C%Js;IJ*ye7PcoXT~k`)i2h{Bg*kyuiF$EEYBbT_qyp)iUeFdD?FsAqoi~*4uUAkupcY(NlUVpL0xEPrDn13^8BuOv=FBT4~OwGS{Lkt4@_S_&j;aU15y7G0*v@6F5&bc`YFM7>eM{s)r0aBt@L@6bXZ)3ZgZ1p``7|Akhs6XfGXMv_qn3)=>SB-GG7p#rvZdJlkCf(3IVpE;G%g#2}b3YSA7OC6!)g`f0JlCiit=vQdwmj)V2Yf75-~NJOvD(Ug3M}=Pj=-qCf<WR}QZMX%Iqpwt4a?uDetXH2^dD{GBuh_)f!E=>(392L#V)p0c@Sp5C59akL<Q*X^2C{Tx>zAgFSh0Rdmg!iHCq3n)Ba9%=|N=*zI<-9FQaa}sTAp^~!$0S=}vrxWcETc+T)LMx!=PO|MKgh&|LBeCqq2c2vQ1{aLpT9FFSl;)v-3P#KsIBDyIOK72Q@C4H{NtpXaN|nl9!hl(qY|#Vs8kzs;{!hTzM!5pQ8+h3m__!Ra)mH2<0h86KKs_F&l}L@RXdQ`FHPG*#J<$}j6<LgJsKV?=k?<N#aGTH~5)0DXe~(rM^BIV`MKTbZH60TBfd+4XX8<om#CZV)C6lsE*{xTcaT8#V_DV^A+l6|ux%i@VIA4L$ADQGJ@L(OCFNV2s`0Q}qK0j4^3{kbj&oI%Rup%B86ZJ7P299tyRh9n0c?H~RR!ww;r;-~B+`O^Bq|ItVH2&IhOFTs(XPP^op;`YfMaBNsgxg0X*^R!qV6>OsMnT-GL++)bjFmr|bFFP=1k0K8cS!w=7bc_TPSn-9HUDuLV2|=q(V=&exblAi>`?zy<8?o&&wR)KSj4F%#~vmnD%74!*BD-UL%*$mjCd=L`q#JQVH~1dCX_?<nxZ>1cvC+K<C<wHpKXbEL#+`2!eF|3fS=ib?OFu~)uR6t2nZP>l(Bp!Z$hAJ8Ii46yVpN5fZQVWflIKM1WeJN%zkQXm?YK>E6H93YT?XgYgZK$KZ=Slq-QtIb+e))M}z_kpaEZzx+c`6P;3Gka<1HQwCvu)$U9u3>1SFx1<061nu5$epyY{!$R*WD%t*oDMe7JH+smEM<h_<j!T*+#EX;zcmyrRf^~<~!TFBh|VHC{Kt9MOiZ18@kjZ&{d^!a^l$C(8QClzp8-GR}=B*FsekO_D1VXXMi8sk_!!+-7eg-*sYM*=$Z?L@lzZGa@`lsky;5V;j$fS?g;aw#^RhB-oqkd8avZDjCf*#cESL&(J(@;8y^ZalxVgj-9{e&L!?!7&z!BNFF})$wr7+bsgXb!LbkZA=R3W&idXkmDK$h2U?oaSN?^&2eTB%ir(A=0_IJeNATAAx3u43h`!ZWrc{#T@FJ*iwLW@Sq|26&FK)ZI9M1)NK82Ntw|INto$?uwQTgCEC-t}^xhQVQfO;bgw-+o(3||>|0k|}I!oh5f5>f(0KigW)U0gF!AlcK4S`PEvbGdoiK83P+4gGwmpgar*04r#!|+?Ayh!h|-{}Y?UHU04ad~66Rl$_?=a;!sJ5#vvubL=B6dTSF5)ne;g7mtsfdQZ+zHy_y#pJU-B2}xRA~Ed&3o_rZR0hB12Ka=?Le~mjvF7kpA<kh@sjj;c9}F9pL|{7sikv?=ZzLHw$;87oFR9oFV(IH4^z|h5j>*8F9U+Bmy*eyB#I_SRl;_AAwCL8DX}ER9<0G=G7P0+`7igr{!>i=r=x83<s7J9Z7g$Q?2I}WvjB-2j5J$7tUSlt3)TQV7BJq(n&AjLQ^u+3mD0F^Y4w1SOVtla36txkk>T7&<M-n>4S@$Q}0<|5HhY9+d#=Y~!vaxKQsV|426F8!sI)Sm-0DEi3IfJxXVgQD-`Y6I=K})?$%sgaw-a;_1!C-a)OaM%ol5qW7)OWE9QdV-*974TPD1`BhoS^%;D3=VyK0%<UKK6L*Lu8O!Wz!WV(E&h<YX6|>kbxq)IjQBrWOpnp7w^UKvezPyd@v*1q3B4l2nB-mkr>RBGEQ=6nL>uH#hDqkoDl3+kr*q=t1?L#Y%d2w?Nv(8^m#LTpW#2tQ~EtUztOH=Xlok@)w#77sh*vhQ^RwkWP;-H&Z{whn5BqY)E0Z`zS$O!US2{`RM!-7z;LM$Jqx|p`Ubx%_B-<DNYq(13|M@La;$ZB0w%*f(aC!F4iAj)LfR}V0%rWx9ur0D%c>&GgfG1ndg?w01B-Z3JFe%5+I=49?fbr_vMlopnBp~q8~P`|+B4%tQPQkS^og(731M$s$*Oou()wutbhwu@_}05Bnm$J$eoA|~lMhsmJADFhS6Oi%T0+rmuJwRPGfo-{XybNc@TP#dM&M*cK@iK!f*w*qutx0UA-(P~h>MeQc@1f1mQ`0H)f-pe%!OI)93Ns#vB>K<+&J1)Xu|yVnaW$yg9SBWH;Of-Jq?TnNM51eTv{bhC`NcfXM!z%FdMPO0OixUO<w`UClCG>nDNi!nqc{6iZ&oNsmi?$ZUTI5Op0j=l5bKw1kqJeDs`@G`cSwP@XAkOHotz?PXoM3gNe<6@c)gB(`Yey7cPh3QTV@u;-5KDZYf5yxJh$7Orle2ddrb+pvx|hGHoRqMD0MH&x4{mJEWMP;RZt@D@-5TR&jmry3(T@1TVbkm%%(3-gE7KEc$Ww&PiK^CRG)xi_uuQcH2XWS)A18SagT36_E|IzCh$ZW|4maOuEmwaB^ioE|Axs*|H&1Qx#K0>wm-TSR$&k*Iw57a|$7u%e>kAWjW7BlNG$bifvn>=1$`gNs-DGgkXEXGv}WV9{F2Q>+uO*X>}%mbI;X#tA{9A5ZFpj=J%l7FXO9M8~2#_i<(yd$lJRGxvvKrT-%RYQQ&#4YYjX3x$ANSHZnp$b91=6b2L$39?ps(i48Nr)QC6YIhR755bB@>_75P(J>V5tg+$GFE2XfYIgYfHJHW-mjkYeEB@1$qP1(Q{P;vPf%0YV>v7eBoW@J`}$@a?yHZVqCK+5M0*%hNG)ns*x^z@vsS)#J-U5S{cuds)<GY*7tsMWa&yHU5>`mp_wL*lLdIV?up%XPIH{=qnnRma%$hg;p~LfnQ<@wgZ<-{?^|DVFsR5=_gL1?m18qZk9i?HjXoieA66+FnI_k~1QDiv%H2t0s{jqzq<&FklrXTSnp{7D=60qe3*n+X>XOpZw-4vqM?^hMRu`+u!Udy3fR_EN%O2)L~`cBo>e(zpz+tMnIIOP~RuK-&Vs36mD8riU?IbZIh6QgPGXV(n>FL2<1d~JIOXtV-$BzU^NPlq6aDe#dn#MT4;a!kq9-`_l!=kaBob|_NI7nrWKkUB{|~T;Vu|d^zeX3=0z%*wUpDZreRQW8Rw=o;?T9+ZlW~brpY+<Co>%%N&MXOM^(O0xO~Q=q@Loc09Hpd6I8@JgKxs#vv;t(P+uJkE|#lT1LF=Q{MCRwvsEmn<mOi8Eh(-YLBV`|;GH>5c}-%LI-}ROZg*<A&X)EzmjI#R#%D>yhz1T~xNHu5NA_O5w9uKm0f~tF%sb8vkeY`7N8kb^xLipFNIrpBu^EyW9kSE3`H;>)0ugn%SSlLfE?V&sq}~V}c10ne_I<jN*0=Uu%-EwAZ$Yx-iYH{Mj8#?m+7&fP;W#vebSeni9w#}oZVT(Z?*H+<U8n)AD3=eUNTdp<SzrBt3f%V+fw6qiBNBgwMSiSgFsNoCKR(xZYAu>3v$n#tlbI=;A_1Uh1lQotaC9Bn31uzg2)m4@7%adrO8eq%XN+|z+9_LgXtSstk%)2gHDvd5wcSn%e`4ffaWw;gOVUD9NC`L_PcgfQO+>*!f`Xu5O^|w_w@?|)0zA>~8pUc&ety(_JGPTz$4bJjkrLBb37RzoN9eSF04lx<;KM%XnQ%qQ(=t$^zbLA*D#;!;&@sBNAT2a#GX5P5VAG{}4JdrRu(TypWl35(P^@~_Hc;J+<`^<C%!oidno=#S%Ks)680>W0pJJ_E-89~t;%)f$z_-Ln8{SP~q~gX8c-s3VKy$?<Rps({$99-@gfIwLHIyUWNh3j+SVP-OHziQ$0tWsY|C3^k5uYv=5OcYa36d&o;dsg9E<aPS)yyvr00wK#1;TvI;w63zd)a}gFo6M8<J8+>kysXJl{go60bYw%xq`y4ZHH6fJ~7Y~AW!<}eAdFcW~3g$7pnk3B>}-9ouxG;$+QGOgsv(eg>smseH<0l5l2VGSRo1;PlGQbtD{U+94?+)5?@%>^>1k76Re`Qvg#5SUT#3^64s<)c(vknB--$@d76qB>Rx%JHN*}lfyXR}iKIlLKqZ_V5<?JGg6-nh@d28vEHY{vHR9jcsx8o~YSJ_-1plHs2g(q^9RTkD7vWn;TJT1{sIt((<fWUYFBJ3j@TCzn8}f{u=zFNaDu&O)WiCu(VsOt}={m7t<OWlEgj@uaeG<1nYE_i;a(jU{z{k^yEOB)==l17u@fmU;TS1+<8<oNHt_izO%g=LufC5WGv-Sy}cPyeq85eY3nk=GoD*b8L`e3U>2%d)hp0`S!M)tn0I%Gs8>hOb|q%;)L|NQ<eJOnvCWEg?c65-yws-uJWcM54*RuFfLoP4N3Qk|26lNcncoIN6~69n**tKm9!jTx($Nf~;GbnXk#fBlXzoo0YaG2~KH@M}tr_sH%aY+cU34-=QKtv?A?8c_8wgd91P_w6X)RA1o|x#G@H_|!M3>Vcf1QMF|hOtAASb?_y|^o;*C8{!p+Gkk?LrIyZ41z>Wqw9!kYMux9x3<+8Zcn7wFwC2z>%dH7jI*Ypl9vL2{7#?pZUcW@uBv`gqp!oG31mYq6k3@%{FM_BF1#V?*C{zJLB=b~Pg^O>TA2=!Qq+-D`ngl;b$FRN6giGqJctp~8ZEYs>7ZxI5@iu0>{fRU+-OD3Pyvuajg0^_^1kuxCXFY-+9bbeUfWZ&`7pFlmXKA<u04~yw#ak6dCtIVgiomrNFV<77PG2c;+CH87P$xohV;*5G8rC=3Dm8ZIU9t@YNXdj3)Nh4}CDLqh@A^?%f5{l`>&vKN6>thLU(4ndc7`NU>T07!AEy~aK*4ARzSA};H64aysMUy9=^wzEjEvFKe1I+wJ9kQ1s}BtAgmR!kK6#oueaBN1;ou>_A=kxG7m5>=e+LR$KQ*kUI+_tm3@kghevN5$d-XNP{elmk{gP9Q*2jYtP7(F1oUzjsgbjdHq+8e*u_<>4Y<U_8YL{1JSy`a$SA}jW4CH?`??(xt0L*RP5emkz;vh_s+>GB*S(Qjj+afYD*P{A6=aH3zuzZhu&OU^xw!L0xcL>v8L_(l|<rPLT5V!VlS#dA{vdTNFav0GbhD&M1YIoy=6iBdKE7t@-Ye?%oCv<?4h-e!CjcG6`Rs~SFLG;DA?`^7&riz*@eY*K^gzBDQgi9Et%VFcH+oQsRI(3t!^O8%EFR=97rPENCK%}LH{BgtE{9*fUi=`i@s<xx4YK4$pRmFvl{k)8@3s)lE70OJ&dtC+4OW+#ERc`VU@K#Z)dF5~_jn+JH`sR@0wQt|qyn)haC@Oy{tM8Qrkl--Y(#w2<mA&_4rZU~VE+49@bVEY>VKHd2=#qt%2C1o*Zz0s{N1`k1nu{@8fp9BWokUDa&afC{HHZL1Dbiqy1eeGTxJQk~3x;UKqJvOppdCYQ6J-tGt&>OADvS^Yg3X_9ITlK>nSCe~l;%ZzTY*-A%Nw~Cv!?no0zmZvO@J&|A69@^6?>YjD&+Op)WutyxiZJ2IeUh`Rg_PvJ_Zt~ADF7Lwq^Uge^@m{haeFI!ByueX3y?dMDlT@@o0ck*ZqSlXlm3kYw;>ld;<z9EWn+at{)J2C03A&7|6r4ZS8`b{aWjKP|4+NjZ^#PcI!$>cT2Z5@51>AIXn4PN$t|t8bN7EdI&_7suIUh3x9LVX#Y$K&;$zG!<;K-H)-QE^K}QxaKCvQn^464j``525=92)tX1M6C>Fs;Z@l6z<YKO43-Jl(Ns3f0la(ow>i5BxP`<2)B?zmzCuOXd7{CboIpf1vz59>M^@RG&t{B8hsK`2_RxZO3-X#E|Z8?}TH3hdK4HcUn(>T3V7a%P=J|0lDHa1yg{QtVl5_F3EA>Sf<E=1wyEI+ab(eV3`R%VxDurb4J{2}*aY3-KKEQW`_>RoDcrr2DCsTdJ8B)6nOew9db_zJ6Bau~{XOy~<eq+e`@Ld?J8l5bq#6}OH+SKXer+Z5pNnVDE+^ztT6Za<4wGsspwdhD#8n)j$q<}b%+xwim*LAjv8Fb_(-h!_8sYy2IhOcOIT3b~s_6383nuA$)Y3XRqwRNO@;GP8=KMF==4#9AlMGc1i2U7fMZzy)O`^r~Q@j&oztz;3cfr7ecq45*oxhQ4*wTdDqnCR71u_lL%pQX(h;KoM{i@D!|hOfumY5CEej2t~}(c}lRV{M%gn%;y<+IweDDGIJhX*&9jWOtGHDB#G=wY=FwEMw;oqrDKGwKVdP969VFOqj_`luhHEeFHKSc8`)x-S}9UNmD}4lYP<3>cBV?}PTv1Q?m|wt_)G}_L!9Nnu96a?F;Mf3uT_P}GGbp_eisk(JuH@gRh(O3&{?MfAg15|-8xzYn;Y8QHkunIYZXT32Bm<x0Ze&EP}D~%mNf!pWd*Q`gS?UHWLS!(C_F?jO-aMdD7_JtoQ9;O@M0K!APg9ZZ+@38qg}}2y9f(CzL%*OU!9LURg0c~2DaQb0XqOnY&1lLs7b=wd1ufW|2(OGCj>H_i+s5s26izVBK?Z=Fb-LDCA-Ca+~M5Awts=5-oG%Fh-mA5(G)9DMG&ba7WP;1iA+DMXhs!ifS*^Icd5>6xXttrj^_>yhk1Ovoi0AeHTSH?Z2m`*NY0P^7d3OPkFi?a2u<9cfE|mV$dg*?c0G&ingG)tZ*rx1!MoZ^z~vKFCgzZ4qmEO-pO(l{E_4XnPiR?Rb(6qq`h%_vO{=-O_RPxC=)n*QV!@F{xf-%KS&$FuUcS5dMLYu=$n=|p?Lrgbz3k=MKRScb$b|l-K*{@ELQf>BNR|iHL0zxNxq2>6VnW~|hZ1MCYqP;AYhSAtdheZrHA5}KUH!LbQ0_`!1yrl9qs`#yQkklRq1h;b8eIK)vdC&rLqAn2xy$Z4$4d1$&uh-BwLlMRr-_`i1ccxLimajdZB`HrH#O1O_xegHxN4XPKSr;2)DPj<u3r}Yk(u$X-UA=T_;*Wbwe|>Vs~LLW{3mJ@Ib$IjWzgZp4;RG-2w^Wv7n6C9!=+#sa>P0^Qwk1{`{<rc9aYm(@W3m#v)zjmUuBVH>d7WYt~|nXGFiOYEXut@xumK`JqQnPlR~77lzMj_WN%Hz^G6I}qGd{#%)q7J3|tI8NMDQ_%xvB7U~L-Q`sT;2QC~PR4qB|sh#)8l>UZAaVqjbqTY)tVb7?$o)RgqG7&VY!<BA&YO)iOAvum=2{qa&fh}tC<_j%3-Y7ms$Kn_q#+4Gn*_EM>)E)IJc4z&X&w@ZtcrZSR-*F6T;LqQY?q(l01U}VdS<AB8nS@j+6t6`X{)`1=Xd+*d|aUs<{t*!=USp;K{SmIL~X{8mbjzgD3%?O-2AVGyZE%xq*AA&iYKIc17CYJbLA}7TVZU_5;v*M>&eUv_kH~>u3LSD0{1aZPZ?HqfRWmk57b(un^r!FXF6Hx?W{Nw<FRb%2pK=4DFIlxHC0||LzUPj0ap^Z5i#kyklw-Z7CNRy&^$1|3Yc(t+?C_T4g)Szo%cYxHY56K3s^S#l`cA6O1w^Vu;;q{1rCP=DHIK47U#F4rcEZxmP-S(^fC{`NV5{h`Ihk5;N7g5?T$&l+bvfe)=njd5@7Jc?oA|#WG5UYBsR6#UDY@f<x#fKjgvgi8C(Y~7W48Y<k^=|lWM>F13qBR&!GvXdCE_trtXd#on=I+=386wi{{f*hKOMKlb5;dmOXcrw^u~XIu>^0-uMX4txG`IE)fKkQ5x5au#Qz&~Ie$opZ6%dPL@PHl{8bz$DVhsL-iW-gXb-VF1u+(qLso*2CBDE~N#b&422Dv*+K1|ePz^rJlm_!@M=@;6N**31IY6No>-_&>SX;_+h4aNJB3=`ivh@ArSXgW0QPG|IqFC#T(y>P+`+iH=j{6LGA*z>)d(G+ISuEYnmFSg2qJ}k!iSSf|WIe%&rQ&I?gU&Z%eW$$_=@revcDo|v_w&#k20jP4E!J$3rWy}(@rO#NOHb?<VBKfhkWY?l`1-%s>BgVdVunJ8Al-UA$!VDxvz|<6VEQ+G`9*F`H8Z$YN`196&O9Ux>(2ozY4U?-f)gX3eAj81O@HM%-p<!&w4@^oaQ<5n%B!i-_DciDbisBsCK?qC&5CRzjSH(J6_xDA_G`fMRyln%b!c;A8)R%p|??LRbf;>K&s*1gc;lW-wwWQ-R3bRy<w8O?+3gt{~E@pC)*6~RMLMe|9b1N$;=Rl&_T2ibBk;<ddHvcZQDVOWV7N+s&s(gbMs!CO@_f&a2&+|RvD{;`_f*nX`Z9>v0v@pct(L5Vi8(D2+RinBbC$5;(ZndpBkr&jSP8i3@fuwdThOMl$70jbV1Ok0To~GhK1ci}8Ku{;oah!;CjgTsN3)M=j93+S(Sj#NSWmaiFi~zL?sxC*v+OR>3YSnOMbt8l8QoCC~+bgBDc3ll~UmMmTr9Y(2e_dNG&vbv6lmSl(1JC)5a2sbsO<D+=z~{c<=jhzsY+1FwY}IM-Ped?G1uFCEb?w_NU{9{Ae)p>$Re98M91qLAJgO)umk=Dz$frfe3TfD<hE(mvf#vOB!GhHht9`0g8)#GOQd0}6E8E#Bs;Z1@<?&=5JUBsz3`pOuk}7F4E(WBWED47ryI!ugr&Ih5IZ|InwxptpMod|#tphDosRo-j+T^O5h(w?gK-cyC`Rsd)g{tL&3Rg(wglv7yE*cNrskUb>oro|>!W*n%B0+_09Pwz>CAm7XsZCWPZAZ?8Na<umh%-StaVC>x(keD;DH!Gi#vb6fF`_!!`tmPT<q^qJP$cVOV%Kq6-MY0}4iP0lfLNFMB}~IgmBn2(YUElQggh&Rn2O<UsTS5&rE=)QHLO{$$%@lTpo;O(#S0~}wr<_6F0EYw&ZF_BTmZN*nd*pT)g^hHFJ@#oT*=+M4LQ))X<Pf5e&J!?2Zed`<UFn!IA9S%*3r=%9q!560VOhPUC;&#0zWNB?$&l{x_zt1I+<SMmHk?=8nz~~_*vUTof;9L8dk5aJSr6Ia;d5J7}Kb0RX~7JZN!slj6^$%Ou`yjrjmg&05DJiWHqZQ3X#Srr_8#bxQBNS=SitdndTePVPI;C52mYKC_Vv*phk7%JRP7DtOjH{=!}rRBX#KXvBQ5)-%85PlMz55GeApAwgBaxKjV{d(w7~*Bg6NW6uvhjjqu}h>dkR8IZ;Fh=3|5j^H2DmY#Ak;PM6u+DZkl1nFEK-$Ma)2WB+s+>AHN-`<r_7`43VlUz9VlH+=Fv6MgeABqXD;1h70xbT~Yu5eU8gML2m`vXn7SD*a8$5mGwm(+DADx=-c%cM9YDZ}`)jcF&BaUuY2*KKdNSU+FV`KR9<bKlu;JcL-UorZW^{0mw%P42XyjB~hr|sWX*Pe!s`g?eWEjP|Ek5^8b@Nq0h;0zS-Q}PU(FA7pFhx$I-ZN9*}`!K*q#JhXkiH{k@x+{ZTl5QW}{jeRD!?c8BheH-0mHGEz7@%7soLjFiF{n?m0H*wY`%pBaDfaW)1DE|<!QI2Cgz8y%zL%I=dHB_x5kO(@^vY21#|tQj%>F`{grvH}n<nXvE!)ASDxjGUB2p7(G7p#((bd#mz-cf39Jic!jmdI{_fg9h`1qRW^Ql!N?jA{sTcVtn1vTc7}<<RnfI`jC+L;6xC5DYTgGa6dX8KXSc}N5?viPCsM2V6o6Z1<FX2?`a4$C)^e+Lgb6jEFT~cx=#sw1<F&3vMH1BfQI*}o724(dpYnz#v~QPb=7c@(169r^5BGfdW1gdoBtj&q>)C3-!V$(7n$~C8K0eUzr*hShV#j9kMX0c$RzE4I_Y$G37bk7--GYPe#uPPyJg4szF}XHew>h{<kyiM&ZgYnQS#i2MmqofX>@;_f__P=AC3Jj{bA3K)0@7t)4A^rr<`&lrR)qd`re$eB~ut7gxuUEqNOiBx0D@c^w=u0ogHI;Q<jved@3RTll<+pA-~KfQ*Zum$}Xk1zx)UNODPzs)9C;GxSQX-W68){GQZRAH>aeunJKe-PshmT)JI1FBAiEcAR0=_!)~p7z{d#9N5^7eq0pLB#%MUE+EB=3R~mE|Ed-`bU{<j1#%L{c!hu-XAm|fT7#QxYAFdD|jQ(F4!vY2mZgY2Iv`1^}@aG&cEY+0$@3VSfWmsD^|5tK?;%=~EpM&5-2ofJ3Bse8TXh;c=5^&bOU#HGA+eG@PSK|<YSte(bY2U>_N;dhyZp=!9-(F+2y5%{A@H||t){|*Z0kDExEkIZb3xp!25p}k^@i}EzJ!P4Q3@%iZOO?V_e{aWij!oyz5v?a?dYoITuGb`m?NJ$8QP~KooH(&xs;E+{DIrax@nA0zF6+c;u1^W7I?YH5kgZZMBZK$X*!2=C;XQtxf#Hl7CFBg|=ltB|oC57h&bWAE1$)PJW#qPoG){vNVmX01VZze3ZA*w{O;|3?i`A|a+W;oAN|wa3Kvr}O>r~5u@MdIhqMNhZi?r7=X>H0^H{K1lqj5F--3=GAvt;K@KYW*FbODO8C8V+|DvOdq?SCeA$c(?u)707=tEsL;T7i;zu4@J60vU}^h**oQJMHI`GWvX4vW{b5M2HX<ih%27sF!+cvc6_0Fxbb72E;bdMdt!zN(Wkvh!fej83GQ&R3DkE7B^?QOq(KQOHv<$zPrF6WxnNvwbRvu#O9*bQYl-m)sfb!7>1iMx>U{yjtHh-bXP+_rqf8b&`qnJv`)pfW+I|(fh{b}Qbi(9ibDDP(&790j#EH<>@e_czvtMslk74YQXN$l)u+q2s23}jiui8Dax2xYR8=KiA5K6Y71S8JD1lUmj@dEubQ}|=QOJ9}sgHHib=lOG=v;BHE3>8$D5FVT*L7VN2@xIF<x)#@_5@;`P9mv|H}uAk(CxjMr45JXSA0$)&*V&VVhkOjW|A^9Y9`El<nAcp?KT5DXz2Qc$zt@_Eho0iX0E{lJ8mYWp@npM=lJ+1F#6ok_)I+i?|VhCc>$mtsPq_mB^m($AQ2EGlRy9*8V|^X@^Ca94wEP!>;ohs$x%wrM2Mk6EHcDm6pGM{BZ@GB00A%<5TFSFfywROm9p)ymDCj~2yc#))_-WuaMfLGxbS^sB*e*iJm+Dw(mP|iYdGxmB5A%5*b&*Lhbk-|?%&9Jmm5<cMl~>tmP`dOo*)lQ(rwUxuq~0Uy00OFr=f!}QQ|ow*|MwBaLdwwc4h$=#%Cv155yJ~Y|x@$Zu5uk@0;Wt&gTpKhB+&mS}ka~F?z?F=&vt?R$q(PHE%3cmof53jX~=TL21gvGtdH)goy1~H_N%VWOm<3bPMt(O<!Uj!>P$Y9`GrqE;+~ZE(d~v>t?|3$bl>@1N6WfB5;d1oHY{C$kz{}KI5t>@*^*L`vOQhAkZ4|0aE$^Xf^S0y_)qT8h=lr4CiOpqtqW+%9@}TZBp=U%1n)632AgOWeHU+1TD~%pJ9+lU*5#O?&r2`f4-wOl;P{M%Vqv<XN{>l_lv2bk_w2UMog(GkUc5bps!!`Szh?5zzh$F`-l^fB{CcU+O)i-F5g>JpD3h5qo}I<#56Ncjz0(1+j7uRyzvoi08@t>pdf5v+uD*RAD(H5Rb_$ZvDBKA=&aW{oa754d`Wb021I)s%U?E0^kk@h_jXXTP^KIMYcDKS0Jw=|QXWZaQZKOmP5-AD$fvSQBYrYI)Ae`Msgii0>Y-S?y=~R;=MK*s!?6XNK1SAL>u_Lp(es$W9fG50|D@-E_@_1bE^5%vI3SP6Cesc2H8%gfT?nwH&_owM!?Y4sZ$cYPsxwn?E*X#)!VPHtHW=pUz#R;rQ`!f^H3F&M!bq~4lG{X%?x;mZmTCV_qO)u%3~-GDBvJnprCj7rIaty$)v||VYNgl?7~kaH!+aR)sSq*p;uS?@Ta<16#4XM3(5k4Z4mcN^Do>Z-guzsnMY3sDiy(@B0mC2J6R_ibQsgCyvEJiaDa?}0-@tp^O*Bo~Huts&)zQcU)N^-X>bC5UYk<A13dZM6mtA%B#eveW(&G|Em9zm_JLGN%f}=636a~SEeNX|?j>~M8XIQowDSN*a;Do5a8^s~vLH*v8=}BcCa2fs7ty+Pe^2-vXNyHlPrK?m!-X`=_A(XSoyppF%kR{j*4C*dR;JV_Y9$TwpBoQ@2i&6p2V7`cnr4Fz1()YW~Yd2^l+sTH75j|@He6!Y1!sfqPD8Y9YDDpzUO~|k?#d@ssb#*KaHHWa-9BYHty+Kh6TFM)(=p0>Nt(;L?De44kS3QZptF0_&+ts&&H{gS1r=PonT#g8VzSAXSg{p!#kK$drNQZWe8z3^n1f!sz8r`(<P?5x#x(SwKjj3$M(lJB{velESX+&i4)gs>3AJM8m|FFafzWw1|pt|PuJ{}zkB&>9VM2OXaWDHH2FS&uPlg;|WAifF)RuBqurc*Mk0f_}z@|LfGnuR}*5vECYcw9vn07|Q8puDQR8^EMoy#Go)!xX6X(19CkIT2ZdbeTM}8MvYsj}mqbT<oHF`R)>^loAR1TW@)YaUceCcQX}h6oAwLESba<F<PcniRoR}ej&jh#+UR0S{J-7E2Tp(I%NFkBNxM0rrR}azvLuDwDFwa|48nk>79a@?S1uH5JC&%D0cd%vJNlxTD^R*WPi<U2s)5|jp><6&J7l!mo$C;2FsVA18J7$z1&_kj3pc?3_3mqEvb_%6=wvqe`S}yql*&v*-maLdHfyA&j6xpHXow&^l2=OWuP59-9<=#Q9Y1F%5MOC$A;`iHTM*iPFnIIz5(4UZ$yPrJ(ZdW`X4eh2{t_egM5j#Uo&3id^^n1xNJ+7mZ4;}Mr_$qOSzH)FsBAS^ow57Zq43oj+FSKYeg@Y(G<e_hB}@WJT42Hq~fR&F@jM#PR~;S=wSFvKk0L|HF{9GL8H*<4^f9nQL%z{c@7O{BY4gYqlG!MR0uo75I52r#j|NltOjvGJNIw(1Zx|_pKWriW^8HXfJnNgJbd|8IT#$Rd3uppT=O|m7K<FaSzPnpPNKLls;bV?M<(~-!0O7Td<?9OO}S5>);tRi;*$enxK~7xPAP_sTJ?MZB<)={J5}wHNA0B_k-@w(f9Q(g0xNl<h?pogiuGjzy+DW}stB}8L$qG}|6mc_)51+F0DM9|8^itZmqR_QiDcEn6qkZP{P@JvSk5!1uYo4WUc{YO)d?0=k`{?*u1LF#&Pu`6gy6!j)Be4-3T`77u0>py+0ZCMnjT#`@=os7=4|k+^DYGo1))}JPDNn-$Nm><RHr)62ba<nB6VD9$2y06oYkpe^je)RnHI8BgeT>t#roN!+{MeInnM}wLX<`*z6Noov6!#T6pu!T%8Q;sOOX?X*`Vh+rX^CKyIY@puq_-(=KKS#JP{^7jbAKQ^KZ5q`%<?vj(`NA`m~<5j9CF&=CW3zdXye}-uJTj0S~WN?|u67eh?hU%Z3A???9;``4~xIUQ9FF+QC6*P78P*9CS?hE`iG(g>FgVH)Xl7>op@M1;rn-YaQ}Jza@2ek-d^6jSMq^q)s5Xrn6TZ+v-1p<Ew1)9@hKMM|$?}{O{<c1IM9fL0DLAM<cMkYYS)qd_<G6HiijN><AL1#3C$eC_eRD&>nB1fKsA#1GU=h4|KY~Xe}iWedj_Y!`&6y4jSbnY%kXEx<c6|$r!HjJk4Cez%-<UuKPo*(8``sViD)}4GAj=?-C(?B5e}09AIB!mrujpT_^3fE_2^x6Qw`<g>-pB#7~o`6CKWhZOZvS{e6<9R4YKEouEK(EiE@+U}^(f4JhV7I;I+h7Y$_U@vz!pv9yOFUZu+xo4G^^d;-N|lCPE-Fg#f5^S%p~hs`PH865N473-!86#r|*<_?2XI11jyP!7OFpsy;Mt&%=^ty0MaM>mKIjO+n_sOxpt*zGH7M6M9|kLQ&~V_=4}glaWH%J%jM^@jo8$t>Zto9@M9ek0)~kz2_^j;Cb2bU-yUzHTZ8`s?g=abnvy8vv);*9d%<!2L0bT^g0!X*A7<aI1iJ`RPp`p+RB$PJy|3;{w;jzl6B>2Ex*slgTTf5lJe70pi0*)wrQ3Zl6#~lwSGQ#0OwA+V4ud<iRo<g>Yj%3op|BlUk?3AURSF{84NsK*ql~l8VXljtmHJXV|1|C+~nE6s-KnkiT{XIK)_8xb)Dns3y^;+g$x(#Y!fk3v}T}K3E!gaXa5)1EnsL6z5_HNr9DnHI+8JTYwz`=7r>pEbO(Vzsrz_4)#NYJ#hW}!?vu2Xt{<3-(dW}Vhz%-o1z$c3KJ`lDCi8Tg_vLbCI{EKVJl&emb&YAwyN<Im#<;8xJ_;CsY$aL1Y*yn^mO^Au+-j{H@ms4D+@uJ+*(=AvOZF|buOZkY{+A%4k!uIfkK`C&Dd%ciN{@TR;8&&51FPswh(VhgUs){P%EvLP5n(WFDcn^e-na=v5y`rcNBO=T$T&rzB#X_0<BRQ`-GBLKh2A;Vx7>vA;Vwi5H@vIAs|JYfm#ilq046Uoyvr^a`#7W+y5lS5VT5`0w*It<A~>%zSCecs#H%+Tl)5lH<2sX<_T`5Xw+fgvxP|1@rl}u_08>8QA+O_3^yo}=6Wp~1kg%3bc=%ZDzRosP9|*JuKyIVP3o(ny!YMZCd<UDuN`E*`sw~h<*=RrUdc0=mr(OW_R2?KtR*|?m_u$W7u+nD7!23LL`a>+Wov5)k6A)$L)iQOb5;mmi)uFAJg{X$l^IHVQUgB#7(0wY5u8)g8O3uOp9w?Z1VF(+%C~7HO!~zz5p3ANdEgRD1H&QUlNT)FqJZzb9wO~KrDtEqjWJiUKKGk3q&|oF-<Jx*HZXr*_y_gOn+9FD5eo1C;3c0Rdjn>)RG!kTKN#&Zgx)1^F-c?f5Me(USN=3Rei=<JJ{P!^$lL=*%b6GhEz|)Ernlk4si2#b=pj$AgZi2Iff+Yvi=Ix7H#IlrV%IbviD{{KdRTcUGahx8#i)Q^H@q~>tm4}~gl~u2M@=UIyF92T8G}oD!UdoDe6pLHQ?UrNktaKDcdl@j&zJ;5pf}jc;evkA+Eh~PVWxpi#rzZiLW?e{bwKl$w>%WsfQP~KvU(b>75TexMrv8+MI8i(XF7o@bplx^kPHM)<uAb2EfwniOno2Na2W>+4wS$H>ntfH&)Q}SB_3uHA3}EjlY~?g<6gK|u?|&NN3&oWH_{QNVqwdY;pI$a&MYUp^5iBemEO)IMoHHp|J>o+dOy-(mu9-qVmm_E4t#j_$_2)A<Eq?57&@Zj9@ZUeUgmX&@Vevx%X82xo8XPpBD}hoYVBU^0#>ppAGLtQb|$?fnJd5*9F#{Pc5J_J#wwZ}T~S`)YytYXSc}|$%@0b}Iz;NjED~M_UeSDNyp<u)CxZEkm7`O1LnX4E85%8VuIMhxt(SiST|4TO8V@lIPF)#Yu7}*m67XdC=vGf@BtW1yQ^p=3;JL7b5xgDwMOKqOqDBtyIaD^cmc6o%7l21M`7!Z#Xn66WR=QDs%)`I{3}Cb2P?)a-pWx2SbSDz>FHRi<=(jkB_XZ7X3%;!%`53r|jf+W3RZh<IPll_Pb$*z(H7tasv&0;wSKv=bf|F?4AsL84x_z+!tF(H+oT1niHYQP}^#eQAV3g<V+o~?|^C)VHlef~_clk+9F<;sENSou}ZiH4)kL#?==>1=3Hcm^0@*;SC7G^>Doyi&3{7lqi8}K_M3-H@b0sjb)u3P*gqwnYZxI=_K&SU_>Uq5SDaFK>X!pWgT;$7>ciW3OJya)hO=!3e}i>53JT1iN<mKsAz%sI${mGYanPRK(kN1|8#Id0+e6|c_|+t^QfA|sfm{P0@JFdB%(wmNkv$-l6nQD+h{y9LcDXAIR$+uk?m1<n?>c!HoU6#ai28v~@=ABdrxG^%G!N-poTZt2pqdhkhy+Ba6I>?qeSI5QIrC7*bb{$)kP*{z38X-CSXEyR=5ojPz=FGcA)z0Xvb(w{lZ`AvYHoah1eSlK>d*$>-<^<Cq+ILcFf)RZjeQvR=Jp+r34+%+K>dBtXQQ)L&~-=fGRMy&lqfG<M`#3dCg5{i$IHjx+A-pBjgsjWpL*97WL)*+mCl7MJ5IGwddEePfoW&Qsp0iuZ#2A|AS1T)5}d2Q=mI)L!TJk!Gc;^4r6*H(l~imqAucBudt+VNIG>~F?>d^{L)Wm=-LN8yJrai|jh8$)e~+My5eT8KZHbJj#Iu^KL}yrt#?6IYj+vcEC{l&fd}?dbM8nZO>Hi5m+B(r1RZl=`|+A_Ve&5!9z~0>f^&=`<=TVU{%>2srC=hF9Y0-|_))eD9N|_<JE53SFg_L^8gw>O9_zjVYnVv>PR+>>fR3!IHHtU=gyC6X`=J56qQ{nCW2<PcF2>8-_x7^rQ+LtVoaX<S{;_MMv%)xib9udmJ+k8Q;1+u!V)?pXec8^_~ZMk6cx__i9`*!cEp6s%^3M46^4OQL!tOc+l;Zs17ecY<9_k*_Y)6w!-xaiS^b;C-r{VHUy5z##3f+;WYrn48D*eK7L1>QtbxBRJ&y}P%!FAUQM+q@`}Q(2MH#s7NY2Mgl?EjM#dyrwImlxI3xOOhJl0?_CVd7;jxp$T%jjB_$#yV!UubE>YNaaFlF?x82bV7<(We)I^ixAz<bv)AOnjxv$FzXumJ43WB6c9M?;@R*e{QpVG;1fpAcBaye7KR8%BYDy2C^M<<h{IaCGADi2(xfn+<ZokZnhqfz>^yAA>`qE{`^IC9~QGix<ThCJzPu6gjp4o?}AOGQf_Cbo=P8GTme+v)|Tm*7T9s{#o<hB3zu4e|whI`;L91Mlfe|1#Q;+Rfj{4y+o|*7IFg@#bk3mvl(%pR68|@Mzd+J0J^x=N1$aNOGsNPqn3_>P*qdxU=jgU@Zew~7=zG^rz83l>gwn{Nz0Yajfx~S!B2;4p_L@MtQ3Za@Xak>i+^JUr@Td@R8x72lnnjVa-lZ4oXTBpO|g$K<5u6BC;cjC0lQXYL>(q|38lM0L)kfs7_ZFL1XopnSaf(mx&Aa~)N7cDd4~xPh%rQfR~?z&fjT8ausdb9j`9Y4)eQRSv-{)<_CCJmFFw=(yRaInodirtT%2`aX*XaThW~epF1&_UIaQ#h_$Qz=+c3RACi*tmjX(fhQ%WEvZk2(SmPSo6e$w8v1x48}sT%r)G8$s>fQA8ayYUhbE3i?3;+24eM=xuSwowkf0d;8pyHs@G1`!Y5Mw6Q%b~r=#>P}TV;FFrfQ!^AMTMx3U6#uT+%wXPO)6Rpvd%C0I({44a(sGX8+WmIFC7=&s+>h<a;p1DTinWUs3_lZyBguM9e4J4C(y7Z>$3KCFh6kPvf&t%nL#=_H;9CF1@sXRo()UU@)ify@F*IA{odnDQ>py+~TKTXwf-eNJvIkyV{E_%+;6~MA=@esQ)C$rsM$gccP-t@ta{!9gE9-%mM#9VZ5f-%AA;$_EB{h*eG=o8KpQNe>9nn`=`8ugwVIU--$JA^IE~mi1CqNbS))r1eIOg~0bLI|cBPC8AuOEL+W`MkyL~{RnfAyW)0ni~mcBHQlmeNlNWAH9^p9a^tQ1--RS58*ej#IIo0;JUpu`OAW%=i0EC?VA|pTI?~l@f?_o<!l#Q=ivNQ8A)-@k&=PNnI3Q$WlHb0At#i=c$j1%tZ`%hRk$<gCBX5$rsf#&e_d-y8*BWsj4E!1+abK<uJP*ee@nx6J{r4Z5|FzM|fWmR^@o%o&@E(%}Se~ZX2cEFI+NEI@r?b11Zf8CN>78oOQO_<rg%2kO$<XsfZB-nl^boNWpA)f+9sbZ0d~uLk`KUcrde$W3vW>c3lR@!4&MeT!m7{(@}n^cxpV%icFaUJ}=!Ha!idc3NUa&V>OXB<b|0)`(hQulDHtEn|6&UeWjX_QgeA5#nu%v#v*BlUAj>hEr=ev$ALWcdy%mWaD;=ZUgaGKX}6-+VIlyF$d#4GCb~%Q)0gBO>iJKYO6}1%_<!MMi?#iU&9k_p!eX2G@(}sG(|r*)dWUYJn-GuaEP`}IohJjGg;?<qjm_YEGjB1D`WD>w=t`g!DU+H`1^X}SgS=VMCtNI=#*t3R%xvw`uVN*xo?<L(uHRmN6CCv1O-et0Xf8oSHVc?NB_j(?!uEjlLvJD><UG9af#H^@UmzAUziY>?&(Ft(t?Awq#{CS|>><A|XZT56BLhH(F1g~LR2m?1z@ddJ6RA+`l8K!oxNYOX(FLyC1^1QK(5bB5oMNP*4t&g_pynjjw%dmu$_~v<&{P~s96DUQRbrUwd%Co?djt%h3p2CQd6RsAx5YRDq~(D|JYQ?b(t>(`Sa?CWpDq}-{qP6}Xs@GW)V#FuG+j~)aG8sMQIgRVM^eo9VsnPj0?8!2c=F#whG%%_<Q}_nJTNG(UagkID2F?4t4fIAMBdHOj4~%A$RT2|kBM<vm2jGjp+g4YY9({Fu9%6l;5P|8EpEbQC_<N<Wp$Ce<w*mI7(5YEwC5}?O3ev(?-eB8a(d}X4`vrB8dcf}(#ja^Jrs^i?u(<f&^DtM5AYp1wb8L)&l1VrNLXS(lBP!}7jZs*Uo{{G6skkMW}!m_bA=7oQmqKk<@fXw10`+~dt3h0fSy}vr6WZCbUepl5K(r9tyz*UAB%q+Uxq+C9okfW2wl@7HJB{$u<ZZme3JB!4C)_+{~NDxyY@Bv>;;<jB+ch3R1nZ{Q%#R4)DvEnIXdG@RtF#?ihd1ZBbA>Wwy$zxm5p~{jWn4j*5EE?x)HEU3<+O5^fRpxgN#F_QiNWHaCvi=>pH1L@U+|B<r}jHWg1-ba=_ZV0igaR+jsGvaW07pCixQPKE(|Ovi=ZJ0!Km5lvBDvvOdDp@GOuBBbIm{pzJ@&l_$aUFvA#3_YW$*Bkh8xguCT^>F;4t0W$g#qCMu%cglK$SuH?2rE|r3X8-_vcLZ||Mh>&cMZZyMC?sw>@*3vlowTOLMmQ;@67~*&abYbV`q{5y4>xdE5}BzeHd&~Q?%_k@Nh~5}*HsV%35H@^g{B4!)atLo2yYPIgkyZqoF*#$ON1UZHLdPpQ#aw#bASwG@W5cDF=I!q{U`Vn5$*n>>kk1#!9yHq_v4&%57oS0AjsS+P$_f4?{ne})f}oL7U&_MCOhXEfKpz|@H$X6anKj-*sXa-z#O>OJ<fOdEs|>z*E>A-ELSRHSJjPtFd^-<i44glvbj>Kmm=0<J|<Y)H*OiteP3BZ*`>k`3B?;Q%`ZbG`Z0kS@>6RA)xILTaMoAoC)!)u>}$9UxBh@Kc2XCbD?_}!Z>*Co42ho;gs;Mc?N|&4em?kANe*3YLn?C)FUSB<_>sJB+6a9ekanORR?t(pDLR%PTpt5@hFW`v#wAdyEF6(Zc{8{;LX(9+<UcEMaU>`d*a4?m_G2_SCO0$GNx3QO80b54!<~=zo@a^<ADUl~PvLy3IgTHiRK8?9($3|-QRa#e<wJe>@`<H<DQ_JpO-mmCc^NK>Y#}}(HnPf^DM<V}!@5Fn?Eat;21PNa+>k-x2w`R-7u{H#?%Tnk>b%5GYcW6^5X6fZe8$4hUUQ3ckH|p3N)gHxK#RX~QtirJdUp14)}GXgjctxhtG0YTgC{+qgHmSv;a7<I*EZB+_4$u$HHsm9!0btb9YaybIPQ=$P)Rd!bxe?CY;w**UX-VT38<A)C`t!y#(oixJT(usBm{G@c=pa==;^G&n}|28q?#hAy|5jjNXfvdcku0JWOQ;~OZ0<ufR9azHKjLY<C^3s$K0jdnlTzb9fsPZ9I6$4i*4DaF3X!Gfkg^P;b!$@Zg9x3O}Id8R%um2q>N;e<C<cwbI}w|%Xg=CVe<*urMn-lOylQ^<awnTtj~I^vH{2oH#KNIv4J#$@Va?Y{JoX(G|k_55WeyD)oE<Yl0bw4Cd&%}Xul@4?F*x0cL1rNu-uZ@5BUvW<Xo(u{QtJ?4QtzO*}Yil=Yp_>`oAqD0e$QG<Q%#4;z#4|!s~1L|1o|cLkzC;D;0ndI^GLztD(s8^gY-h_}5_$PpjNtsRm{1LIl0y4{zYSjzKl`NpvTO_EM1rDEl(AOF<<BR=<`F-PzjGsMO7bh@n>_jG!^y4&T)_z8@>qcjdAe)G&+G;&!?BM8oW?{GQTVh#MevO8|lLgm%|j4kk4X1#Aylkp)1NSdHXzZwHRySYLQ?=;|}1v_{tr+%iW2o?x}{r&78U;zeM^vd`!T<2ANJGjipsVjH6%aC0_0*@*ysu3VG_j`rC@kclGf|HS9DeF<kM^pA0AA70U)%F8DLsziZhtK9DE0O4hA-N4y9TI9Yn{41^QOh2Hjtto!m<>bOuSPY4?byc2Nye`z>GBqSccgQ4s0b=`)<uD3Skr-sB!|`6rt14H2o3FDy78DgIMBcO6ntPdzW+WJ2A9=@SQpo!BQx8CnflZK^Vcw2FdRAvxunn<xP6q^K=aa344+DV3Pjg>4y(FDZu#VQ5UTC1e2I)j~c8`rhKtu>}^W9C`#AwkIQ!Aq|V<8GZ-{n*Vy-bOM3oJ&GXHRG)l+jsU4xad<2rsk*Xkg9O*S#78m$X!{PqhJwcs5-kK*^iBgEQ)`C{RFFOSS6zHLsOfKAh5`S$Qu2N|w1a#!G;>d5f@>x%Hc6@H-CZ!|B_DOR7sm6b#7uaz|AxJ`05?UI6mMB+9%)mS{61%zzs39iv#a;d-|L3|p`mAVwykh`7}prZmE3J0o7d@7Vel9osA9&ws`RBh%ww)1#~q1_M;{`$W2@j_}OI@u)rCNK5`%C=fF0JT*kQ0MPqBA98(Omls!DBKC<#H9DbgjnZG5lrC=vYR6y5KkXFHsDX!!E@23J+cZbtY9?Uj>9OOERNK|LBPOEZ)`z;`+}+`<KI||CT~wN^{Wg+EM+8kl%o_g=?V-Ta+#Fz<8wjQShw%}r9<Kx$6C~QEcs2eoN+4W8CxKN!L>qq+2#&*-)+eE>N0dwPtnqX?+B{#rw;hFBp_}r$4ed17vnHnxyhQ#+X~R24&e@eAQXo3v0F|SmqVuSylJJY0R6?G!8(p2x)7Y{g(_n$8izv_1II<9-nk9HBNy{<0Ql{fnaLCi9wTq5or=qeui32mFx4Y@apusPjn2Qs&k6@A=GSj+!FW#bpws1M^;7$6eZ0{(bZ~a4oAqH!8t7<8K7#l6W;Mx>(10DQ;8{z_xDh$n$iPx97k&0;s`G=|e0vZg5geJwP-*L0Quv7biyj=GjRhU)c`k-@_D~dp}zc4axp1hG1yAr@@*BdBqkna#1m-d1y+wqG4b_`lH%~DjLvw1+U6S)=+)HD~ojw0Y{^UypT>H(__*$&Z^y@m&HMjT8HCVtTO_RHs1nB{R(NFCjHWl)35imT(6BZ*g>^~C?1q6s$UeBmL;EI-QheD?7~KdbfA=g<r~7PR^;;`IG*lWWs9tt&N3Y$pRyafQ-H6_v(FJH{u4B*Q~q+Y`ytNLi%!3_Lk>DA2vT%5w2p&!P)YXqA7zf3GYc_b7~>&&lz7i49Y)%3s?k>?O?l4)SPWO-u|utj?@rU4?jrbP`gmZ9;Z73U27zKPduDeN>^a#^Os>F5xw0BWj@1c20mA9(00t@^hy^r$Qr=(YyGGaFyn-6Y;uIQTPkM<>ZiDAef9rlkPH@U-~296-!OJbY*Uwcz_mXb?{O!*WCqn{MlTk5=iQ>$N@Q+Qe#2K&J(pE+!*mB$xJU?O(rHed$mQ^0?BT$Om7baW1=bP+yR_EFS1utocjUo(h~cEeCquyzD!y_bz@k0UM}l*cX!Zkv&k??{=dj-6VNNrn^!k2;9i}b<E&{DlgNCIBMFrmRcLQc0?nuJsOXy65*y2Qtx@q2OY2!CaF3>E^+`Szg`c}>W{FKm{u~Hp5qad|UG>l`qxryd1W=ijm((gYZ^SyDg0J8bv**w&$2{@Y_mXp#G1~wi8Z*k8;*X5Ot>YeP8{c*4AeUx+W&+^EfIby@*T^r}al^#^HV86q)mF2lp>5Rypy~Si_tCd`{K0vQZ(F}+lAk{a?7<ep++^-0K<8BNdWi^rlp^+s(;b{OsDkgzi&r?2|5KWC^QDhV^mmr#5_10rH1`~iq_)J%3t8a{vLpAreTEzg7ehz5>13cl7V#$)cwg>6yeQ2ZGc7C<+ZYn-#u4LtJqdluRm_d+%;|q!ly*q%vx86sLCjGEfd9-s=-spBVCzyuZ7izHJ^`e~5f2I_jDcMmDH0Yi#%If2ii4hr_zpw`d5x{)r^2ax2A!MPqVXuPA0C{9<qb~R;DHC3ydD#cGyU~<d0$;BWht$aA;MVY=yUiU$mEyYI5Yvi0%58^zk8pTwy#iA7({-6Ckusc@pRqL@bxgmJ~4LWstzYbuuIL*t2mZb=~`&z<WbLB!6ahZdOOo4QP_ybn)~gzGtDmV3zG+wqEFk;WWl<S&SY7HtinO3jYiHernm2_0p2i?Ui*#q-4=kWUDWX(B?<@W0P|Nc%LT$<ey{cp7*R2GG`?p*V{@CGXM7pW=&cyQGXRu%N|0H#UFRW}_fGRv0eesPg}r#lb!tg`kb^D!#H|uo+lKCvI4zus33cO`w<bRc6+_pMY#{909;674<={!E76E^V4XUFPU)3K!vQc{Jl1=Ex#e}yc5?$PkIMPX{Bs1b^s3y)(ez-G2O@ky(C`obiahPT%XF930L<b<Iv<!IZvh<ym8e~0cn+$CCA_oOMxr4p&ql!Gf*C$abtbYL^Kco_~iTo#y0{iuG_>cP-OH4ZZSMdq%L2(-`5{2VJgXf%Tj^1D|KBo11$MnBi!X$pFVTx+x8yq%2%A4%SFeH(H^%S&=(IB{S48LWId)bA&Q4t+UW2jHXZa4a2rq!uu62D<3x4GnRJ!jhnbLcFsot4_W;@$H7yzI+}S;#RvCf<T<GHw_nc!F7|7)_j?NEF=FDS7;8Ye6UFf5xq8R4Nw77Z}<fmLIf_JnjAcP?3K~IF!4(tF`RYW5OW-Rbd3uYF|O7>2{q|bC3ic2R<)UBJ_b#`>OEHZ4{65+HHUZ|I?*tCK}n5s7@_uX6Uk_JJx<*D%CCyKyGh0M)1e&riM#lNBvrzTpFoW!L`Jf@MsUK4w>imK%82AcZ}K2OnhmLZcm?{>tYRaZW6*4Kk*e(j+Upn09|<m6X%#=c+@<#e9P(UO=Y_p!hCQEF1rz`EPFeBp9HJ7KTKmu&i~*rB9BI>WdTD|mM(_{lBMF9i*@{hS7$jyW}g_~#w7zl<Ya{8iRrI=Q4%R3ygM<@iJYf8C2p2bNvZoFDm+X2Y#^ws{qsm9CpXK93R5jb$;XgZra^W>6!R1{k;D-bLNdNGOU+`pl0(2n%#Ih^B#6t=AJo=bUmi=W_Z#E1m7}--c;Qo_OkHq2)F+Y#P6juMqJevoD3}H(AvynCX0Sf2<vaI@>tF?QzXnh{=PXg-91`XOShdBR+7DCa6UL~*U`o1Ov#YoC8`-M;x-(wmBxto*smC8>8v%yi|7oXPu=XO6Lv7=nLiiUYa&koRUT)Y#O9RY(XsET~(cRQUr)iI1p;RZ5#nX$$_960l)e3r`*E9P7FzXMe@sGH*ytD(~3KH5r?uY>PC#ewHUbO&9>Ppr_L3um&OCW^87cyLTE;+pI6ECb+m7i-2N-zz<gb#J4^CS@|QT}j2yKA`>@UK+8MOFi}RJ39Vx$Z%Cd+t1?GILbwXgxw=W?o_?EeyvF(In&bc7>NxSN=ONpHi)NTB+BME7eHcD|IO90hQt39N1i!Z`%-HVIp28P2kGCGbpB>_#;C<o4_0%Ex1zI4H#nLFJC>0d*&)iHDuFbV6OHuNv%c;|A__(R%D2?Y24Zin*V(3$0AA`aX&V<<l0n2Mz=u09afZ`RNW`=PWJ4uE=U{(1QjYoq@*(X>B^UDLl5nePRx!mp|0js0o!lfeO<RX6QJQmR2y|t&f9qn>cwRbV<yV=vG%Fbo&_TxK>dcK%ugkMlXL+QjwQV!E{RU2j28)0iy+Zl1lA78xYP&tO0KR^CXHp2U68vaQSCWMYLp8kaU_r)x@~8W)0(SbfwzMOsJgBO0N3$jphJX!rv-i2G!;!XV)9jv7&?j!wl!^iQeAPLvKJ`x4-f-i#oG)zG&Wt;nkIQg=~NlA)J?!){89n*y00D;l8eKQgkk>H)=8DYdE{>+&5oxyZ-olpUo1i2K4}pvhizzWAdBJ8nYG8_UT%ks69!lTbAyVv1O>PYO=A0WTzMw-jSmw%K}-W8se*UR=eg+@h+T9UsWgZ~spQ!XP(IRjaSkRGrE_Q>1#s{LQXYoo3qUaX(qAlvpTI4OZD=VI!)doI3g;7&pulS@J1FY8itLU8;K@695tlm;=c14qtyCRleBEE`9w1(@KABJgaD7JdZNFW>wh5*5WRE<+{~(J-z7wnVEyYJiQq}b;*8HT?m;es!Cmzi-{*;+Q0$zRLqHbjzw(di@O<dO&jkowy-m==gd!ia;$x*~|zQ=6AVh^<aZ)_(gi}RdKi8y**R+>dvF$U3rfmu*;s?$leA6#|ca3`~ql&lVC4lWaZD(^DXn<%2d5haNS3apV>3m-T@_h6pe8Jgrul|C-?%FJfc2{W*bb#Tn)X?i)?%lu7%+5v%liIic{^UQ)8R{pIstS%*4^M~W(qUb?f=cH8_=(&bLyH^PG#lq<-9mHo*{t6gE<CW5?!`wuq8R5Zi``+62%PQ*&JZzSFo1Wa}CNMwZfjO?;$?7v@2U*WqR?|V6bH!C3hTL%R@}+5y<NsPL1iwfFdk6y=(75*4k{UYI@H>eQuOm=j9K4motEL^B&A>pt4#TUa@mJq)L=t=U<2@&x);!6tNieE~AdGib+-TcE&Q~9iFQsfF+g_W}uyNSp6^!Jni4Lgn9eEra7=FW;??E2vvbqVlnKofXNzeVP9<o6!QFko0-=CqgYf&$c)30bO)g4-9&AdG;W=@OIVewjx-2jpjq?#{8W^DTe<Pvq@ade)@kHmx;D)0aH$%U9<qYHgG;3?vl(y%6_y+mQo=<OpX#gLsx7&7uy=G&ush_{XWD7NHBKqaN>&cke8A%`r&*cz2j686|4pgd24<eM!hL=vKiSli`(S-wv~3f0NAr?yWF0C`f#gHVU${W{}XT7N2C%6lE4g8uAP`HlJmfF{!S>HS@m<(NU1|NjD_R`$j-JuYsWtOq(Mo}E*)bxbfETIxAxmUKsTeE%P!{sNam_Dx4jQS8s)J+_*)q4XgB#ABo=8ZR<VjV`~hSqN6&sG7bI(pK$T=IOa63d)=u>KiBl@SyDkILzgKB#_Zm!h&#+weG&yc4;_KmysC5BEnR;i!^1H;l5X`(!%eeg_MFc%*Z!Z>)4IuayJ2?j}phRj&YL^4aN~BeXo<lr)|yAn?&7ooHT|uM@%wlC74x?rQqS{!2j3Q5u+*CyCER<_f#_fu>Sm^kJ0#RT5e7?z&4$RM2aj7QDk<$wNl!sav|OK;<J@31qH;;d}8OTU;PIT$o%~XdGqb_k+51S^e>Clp*h>x4$@B6Wed0PKO_WRy{|o?sVt6EAJNcDVAc!w?k-g{-3uKJdHLA5QnY>Sa2aT=9Q${VSn)Hs$8`O|`hJRsHokuH&`ZoOR1_%1lHfCq*Xz#;VUKV4D_x~kAKq7k#>{JUU)_Uyd5=q>O{saE4o=+QM^C#4semUt1A6dgp)14}e`O~oKy#md@oSX|rvUdrmRPH)*2J#hyA1#jv#l@s8c#>527he_oQ=o$*y9Mls#lRo>*O^%O7mT;GV9Z(Qt_mt->SOSjVV0&<(eX7hZQ4i==E1Q#-k}XYK?!J-w&!8R-QS<2e#g?_M#3tt|k%6Dq#-F@roXLtT;N1=-P}2pC8tF5w{x;50NstnpXk(L*1DYAG-;ina$`vxFT;7l=}nW*h^y5EAz`=?uFQAI}_E+=x5IUtl4E}Cch&d!-F*2fG1LY3V5LY_ft~G#mmh-?0#H!gu$X2-<@E26%cf=e()E=4em_M+Ku%4IbTBHh~kWI6U#UuPaF&t#~_8tG%eKVo<JMQFTjsw^6I4k+<G{#GfXcz$S|`WXL^G@UaPZ#Uo%OYpTn~}Ra=+|=gKTH@b^yxN>yXR;l&!R+3-%0h>SdaTyIxW*r^w-MFn1{AN10Cv_U`b{n~`E!Gf;aS7d8JEg470VB5f^#o;#B(clv06=<qB#v>nAZX~KlL@Ns!neRUiGi7zMO|F3kwE^8a&uF>h(MwoO)7g6MKYb{tT(jtp!`g#qg(4Of+lB?*&O8=$ea-ka70%1He_m?^UJW|Ofa;vJgPS=PdZ%*D@gq3078=m4B(E$^RQl|KxD5a5t&ay>VHV6uXQ4|A35LRzx0y1YS2YPr_WbHy!-mT=Xg{w%4&*f|D#rlX$C!qc-O5Xq&%4;C_Xz22HQ^oez~|jD{WvQ=2OK16phUN);nzhLg@3cH4;-0+06cs<4;FpHh@iW?jWmf=bMbUx2QQD_KNG4z2{^8u&|@zzOvnKygI&B*h;VpEA$2Xws>>4`#!nzyP<($jiouIgm<k$WCGbyRR)zsu!_b5?K~ReiU8QB6m3?~+>~lsf6w@mDme&XPeW{3*#=*$l-`X}=t9F+_We3T@W)T^vf~?s3)&W$!xvSh#hh8yRQ7JZZ4b38gFJt7n88{dkceuS1@fC*08mP4Sw2bp`3{>Z4JbtSVU)i|rUV$;xs_PS79qR?b7RF~dugO@kZ_m}mX(|Pp-*DG#?QX)oP!WS>u}twr6Q+5|`4O!AD3e6y=cu@g>>CCUbEd$1%hhK)lWA^mG7U$m6(mZ{hN+~nVb-R&-h^2i`h0RN8KFpqO^`Xx>8~<@WU~0pOn^QzWnRH34-9V<Rl6woq+8e7aSnD;o(Q*pr1?aLA`MrmD8k&wX>SS);PVdPW;x*jVVXk{H|U-F{p;X$o{aBFn*UV>8<OMD;I<WkX&o&M&W~>Q*d14Mkn;&5-2{q<^;$XG6z4|V@rL$G#XeF%+y`;PKB=sXNQN1#!FySpmc%bpD1S={t~;X$*&QZ#1(@G0v^O0)`r1+=>CTg?Z%#oj-P|eCq4HE7&zAcUNo}s!&ZU6KXx_5J8IU}GZWm0fkMi-*k89_o48zj~c2_zU7!Alm#%^M8PB^sA_!~_2teiNIT!f8jh>0D;V>Kt1y2mS%G>(aj+BK0;JscqM&!KJ?mG2+U{=@1DZh7kK{h>NJQqk5{3z_IdUV*k*0~iH~iay9H_o3V)9dFhDgfY1Lxo}BlbNVU<^o<c`3|C;A+`19Pdg3Z?k_9F}yHP<yIp<yo7{&{=$-d#IgW>y3@Gny0b4!mq+xkGOt~39k0hO)jdd@b!IBooCIOz!~zib$|VVvWpAO#xR)Sp0D$40%yd8|gnDDpuHz!n5jmI1$9Ksplnq+Uex|52v^pc3d^PKADi<`Kt5W#+{A8<iorS6i{)R4&xBc5Cnid&pVF>%n1!pOld2PdT-apmCs94Eg5>y%lqU@u!|>%Vh95!@AlC+;%Q$+xuMgLiA)mKd7VhF=kv~E%wixk&i2d6+yXq3{j|H_`075-V{tS-Y!~~YmufpgsOWBc9<_c@$^z5r}#Pe$||`TK3P7X^^0J67h)M)KKqy+Xx5z^0fX79-vbXo#=f|ZO4!xCtP;)`aFm(XJs$@a3!)Eal$n6QQHuC1$M?o}tHk31Sg`!owLuz-7W-74ILaH*9?dRhT!hh0fJ^XJ&Rf6lQY|+T8^9(llJ8&L@cu`i!ew?*!~_?O2zGwrIU-GyQQ3f0kdc`*hnj>x+ZS4W5$gp|Ep2ZT+MK@CW_i{TXqZ12+8qzD$D}<RkSIyN!WBopS|p^wo5}U-1sWu(+ZiTd_$$awG&bD%>0x4EE)f0ECyFxn#9`80`9oB}Npu?NsHqiI6D?2S4fWQGS6T4&%muf%7viom&<&DFJ%-cdM1oc6(=)#aImmLvInrQdsWk%sq=FHj_ba;<H8-`*iQNC}>icJ7d=7%($Q6#B$8tk4g_RBmdET-9d*>c6ewr5%nH}#4xg8`)pREW9NzaktRV7tx8nSKayo7tg7e~%5l2)X2#=8Dj9osG{<b<f+;K0g;ge=@Si+?J+K!*9D`|Lk^zHq*0*OD&CRFO|&rC3C%d-=I(xgOp)x@)o=%%(uYiD>(#6#mOPHK{FnE}xNu<}!GyQ*b8tLu4Lzkk0t7A<b^FAC8~52k##K35~U!cNrw_aQN#Xi@C*n3OFNrgf_E+N95%tnZm>dW5avtq8VVpZ%Tk9g2B8hdybiUA>|=5qmjV-wQGTicIlMtoY|RSpsyjJqN;0Njs<(Z?TQt7VPZD>p@qD=?Z8B=h5C14?q83+_ciI?Ya4n&&Ga&zd8X%%V9}S-2g~@Qc+XQC2bv_`l{s)9@#_gNko7v2rm14;zrba2gu2SRy^%YyTR=(SQv6f4zt9GV)PZe&vZgV;ma%~6v^>(tP&H16&H*hiMg!)OEU_Ob09w73<N$$&G)ktk3=rRq_ZT&;hi;#!iDLiQocUvES2ZT+dq3I-i3o7kYr{6Ekl#!B#T*idU<jV{dJwa})cUDSg5+}B0?kh+PS++qX(ATsAhzCP+??4jC+SYL@n#l0Eq5F1Lul|IzF$6JTMFq7EEYh=tRkiKLK%;}_1NB_0QfRiO1PV&Cv8YmfL1ME^Ct+lJz%~WV_Z3wt2IC&a-c#epmyO#=(6Dq01Ty9RJJE!?*vnC1tQ0&$8Z%rV~@e7Et%+|cw{Pd#^`6M(q9Il!t}SHsO1+_a>Enf8LJIFx}YJRT2Q=HtKvZ&1u-QEyY3+fKBr+8Y9<HY<)<SC@fWz8;H#E*pyrkIzX{`4`cFTIhNT6mKhc%SLO08qUlFskl~aRMJ^k<DLQr&zSx|Wh2m?+I^imvfCur<}V~0;{Y#xCAfMFLQ{pEE|Q0zG|woH2npnD(=kIw^GaUwuB1p#NG#iN-4g&(=!^yKQ$!G9)nXXJcCSA(2KDk=aFyB<PgLH^p%p?-!OCUT{s9#f>u7SaEav*~mMH3Gl{aEO)vHPis0u0}8b*sJJEAbuD|%Hyt^E)Q1B__<1^hla0$JDTgFp|X*lh_TwhF_w-30VQBfo=&uRXIaAVm&6_(5qLX>+{Xl%`Z1Ljz>WzV@7KhVNd~Nn7ojIk^^O6AVj%#bMawX^0AdPl>Wr>4Be0tijV2E^bG{jM5oNH<<!jCtegc~x(7@!W%^u$XNgjW6ps}H#li7)LyEGeyV9cFnxf=*6)l(m`u&5S+DtcN9bhE__eNS1U&8G;^Ky@$MJpIeuMrVlI0U*@>u9hz85^q`J)fG=laGk<Vu&~Flems>*6aifnS%7wxTFzCRRXUy!*}g6S6XJYN&;~O#G2YL{5Yr`86a?W6HdQ2hBTkwJ@c_RMrCV)zooylc^Ch8b9+z4%;H$y|m0b{{0866R71Jc>$8cUzwWT}Kkn$MLBa1=<yRa`Uqq-nQY@RGy(BqxHQ&9t!bhl~~_=|I8`p2FYx4q9TkYs-lF`)ThIK-PFIl-fmz*HUzn}89?ylR&o+rYZRx~g;717X3XUs&aQx`HOQ#I{@53?ZRAgf@=bZ}qb)-W<LRpmi35=8$oPheU`*tTt|jT4uRxKG!eCC#C=n$vU#up~(+}dOvIeMALpZrk`?mwP1&B1m1s&%{@Q+csfi1zV6iAaerJSFSe#(dV^i)SYTl3+?Jojwk!=bu3Qt-CIX~-4T7kV5<50e%##c?(cOvf5RE_(gxHRJLJY3)0dTkE_{fKd;S1cm_4H7f^;IG>gU+&<ncPf$+RY7N>+$=djebczcp!1K{Ruz!NFb!I&@fe^b2ZtQ(*EK26AGDlp@_=yv6HjYqor{oPj5FDHX}%aF@EmM;Fu`HfusUxzbwQfR!2{khj5v1HT!c0PT^MMB{I+(9<lM1EGBwrnV$Ls)y=w^6TfKl2!QkOzRV4N)?18n<%m~E?N~gZWk_-<8gZ^4BT+<rbfS2ub%^y3rC{ABWVYZ>Q8XswGg1po&c{iRwla~ZD!QZbDxz61d|02k{v1v$D_61|XppY-cC&=smhemi(oimr(l2d~MTIa4&>hxwl_stq>@3q*HX>%Tv*o}q1_CoG=G^XV|HgyNXvkGJ6ULAtPeWduSY4t+V$m&+ucoxkk^CMCCTEXaD?%CQ?3eNFB$Q>6f6#{kHs;||cIF1;4sGLLz~f&}Ouj9|5P8@kpWuGW{_Ig88!(JcI_HfiBPu4s9n2~j`{BrCzgDUz3?%RP=Pp{19>K6=D&WUoo=M+C7t=wr^(hAa0fQKDe)zAX78SQCu3%khNd2vSCO-#xX7+W^%W?bcI>6mN7cDsoo7iDo?I&9)>M_iRpG1yETXZG!6sF2RBgZOUTQOS0aOR#tLk<qiu}74O2=h_n=;YZRrrucQCiFMiHm*}bqd)D^B}Pwx3>8|PvZBve15*LS*F8CTG&BW<-IMKE#~BID0+Q$Xgbh)+^xBTcfE+j~FUnG?zUh(jw3D9ANcis4a5*n2pj+hEeW{Xt6!kHk9LGjg4|SkKDB2qxM#ceCLWC0d5&vlwF`^#hsM%4N?vQZG*RI;|0a3C4-sCOmmwl1NP-IHpaSOfSF1&d=DC<K>gqxZBkT}#6N=O_l{-WxeU!%QY*R`P;r<jxvb^fqd-P24H=YYjR0tOoKQ=taFYUh_})p=rPzf~E$5EY{fIu~448s#Lu#AvV%$i%SDg&+<ENCzXHQ06Z1`Z%$CAUj6%#?NUCf<F6UWC79dqC(~zoNjLy;R(V7Kmq}kZ6oW#u7go|grYz*#-s=r6cZV)T|iecs&@(&tc)0Qq#U@kn`K3P28IP;0xQxk#Xw?^R)ZOM8OxxEn*rOabkameqMt&jn$7T?%5}Kbqk|#{H)QPBse}sNmKJxj9sNq}T8Y8g7HCGUHznVg=68({eq3Ul&M6MVchQ>d@#1&Q5EcA#!p;^PV2~d0XL`8~V6x7scfIP3{Fe)y8loVMcO;L6Q1)46l&&!X`c6r?7NF2lPf7v)#Rudw&27~Wg^<<x5->O}domKMBm%0DVtoWL%i;Njs01Z&>gV4k$Res54hy=u(7RvE`#4x3SO<Kd$6E^(>MP%}hF29VJ)@IPLn>p+VN8?TT{2-lhvI4{N7e(CmKpj+vS{1Srzmw}^{J5B2f0?C@Ti%fcjx;vF&~B_RTz>mAbvv+)9eB<&S-}%ttSq;AyXx+h~5TSe8qEOEiX?A8|yrIsLcZH4g&&(VID;FJKA`X8vE1C<>tEBE%J+QVt`%Dzarj9OrFw&C7+qqG32`De(Vx2wiK^6x*Glir|Q-8g-)~RnxXTm44t5tmM0;$K5jyI1>hMpIae!<=4-U({PaFsGTWjALT}7Ft9Ml26rXo<$3*SUyQ|BT+!m${wMT><rTNG?^j*?6CRc3FY;p#nHZO?j#)R=1(d~%;`)_rwC>Os3f9JbLXe2U`{&KMJT7J1^qBc!oGafr=d)RamG#5TlbrSSur#1<kRCI4l-|KtL#_|*yD43|3&6YVjG7iIQf?<@B_pYMZv!~#z@=IFEsmyEtsx{b7+mxDY7^RR&y13iO^=Inu&<kJ*NFQvqGorE~h_eTOriuiIY7h!4Pm6(gqJn&}8xImoYzKFZuX8P#W{&$T(7GqS<Z#sV?x7nY7=`Oti#d#92F=11yKg~<edbaAM+9npf$YEa`g#wK=WT2-@t=iKXqr*-={;2xAJn}-s2T`3M<{_6U7dE%v+Ln%Eorzj);9@z#iuC^@C*~gAAH7~N$xGKqN6FI_;^*Dex#br@Z)HUaMtCvq^KVDxvSPBp%URGyn?~`NovD>&!~<Q5k{HYo9NV2`4;ZlKBx=b?LQ9{JkyP!0iuVFt-``^%{Jf|p7w)|e32B4?#R0=tOteTl5vdQWlMFQ1^~`1(0rmH*EA190W(~nA|Ne3CoximsEq|#k{}uQfXN4WL39n-`rvq@6h526*AuP{q8_usER}348!nRw1*k|ci7>zu4l#AdXgxVv7E*GhhInsJJpOA5o`3^5{CmOx69#Vwg(hnPud;l?X<mh!$sX96cv*l;x4`SwC1%L+vIW`XbjS@)Qo?u?`|YZ~WxYnOs$;X=avF#7^6l0c)?!0a8{veuVX;aC(0I2}ted(JmSOz$2x$<I16;xF1ht6h$yBs<-@e}?m4x(-qo9ZDTju$6L5|{uS$D!3xS@YdaC+MfB*kl1&^xAIyP?4uCcqHqq+Bi7-ESpJeB92m)cE9zBCJv$*;6p3Dcnuo^DnFvb*@GNc?P><KS)o2vt+4)1CtkdaMp=#gp|j?h+Bri6j$Kk)EKtSkgysG^PKNmla5vBGQL+ST<YD7NN+L`A!WC?erBti5Mj-Z`%o;Kp|I&4L(N3$U6g6%gJfB8u340e!~IQ9!4TzS?ac@(e=EH?f3x&vod38_Ft%^LNCAhX^aMN?ZzTcJVWEmJK5yP(=ZDmixSH9-XfI2oLuxP~t^QL+k7%*<_w~AKxv`s>i2E*3OAXbQh}_=!JB%rc7A{GFlRM%y7%o4(GeLS6fMsQ^V$jW_>>NYy;P8uo+5L2jSClqAGauqfEIu39{Cd%dpoz9rTeS&#deD^4_qPy#kffsB!V};>gv$8Oo7mgq+m<C=WCINtQ74H6--QMEijj)!@}ptz-(@9j^~Mz44w~Fx*$(tXt#BMa`ir%3aTr~`$Mim*XP?%Guy9Ri;b%U9?ByS#q&pqbq6!<A56AU+#$3pTvnw<+<<$0nwiYZWUy%w<4lD9@HKMEX{c;$rD`(%&pRTP=t)T>Y+3Ez}$RU?dVEH2le!5z!{*lW6Lv_dnR45?!`70$T8aCTGk7Qi8i+(bvczAL&>nj(wIS}?6x26sLIqz4-w}dljgjr%g4XWv5!oXagV$H#;<nJy$F;s&e?_X&Z`8U>T51EP%0}Xr}n8S{N1*E<qnPE6gV4PeLzS`^8eJ;>|IJ2LW&P`Jczy|iK;SW6gc*+ym34gVqT&V)Be`3}ch5u)IQKQ1639_e7Fw@Wz+j;*DsmI%)v|sBuo6x7=aAmWA(7LqxxbZc{EBq|qn#2jja!F6b8kQ8ku=T{tNtUmBtu)~uru_&JleS34@Y(^4iO3fK9%SA>@v&G*>($5*yuPr0eswu<%ICwswajwqE#H$l4j`fup$M8PiQA!wD7H(1zKGBnxx`K>bH(63-iJ8AtVB5gSgIqYpPY&h*|}UDtO6~XGVcoOZus?pLpF3NFYUXnFP{jR?hNeW#teEPiTvcEK`zL&vHw@D(LP~Is(Ms0nI7q`xc^5s_gc>HntLbeAVc5=cRiaYzKBd+QAR9`kw|>P?X)yvP-gy{rg5NHZ%F73U$8Mt_l%2&1-Kw7_zi1LMU!ezbOel)i7gcGe<Es)ywH(}S0}IWHWrBTi53jReq3~X9bUxLwfHL=9W*)rzx2et_b0T0=Q5gaKB<*F?JJ;cJ*@!_hgOn^)M>CP;<rSa&Rhv2QPTW2+9kOz1zbfQfMrF(8V1l<PG!a+KXG{>NNCG!<fwKV$7|||;Tc6*d^M9r3({nkknAbQC;~!f3<$zma;vR4vuY&p<--ZrJ9<^Aav5|T;7yX|$pK<9$r}rg>vOcW94!Zz+L9=~yQaAypC4AR-uA7Bana}_WGIeUL3FHW|7d_xh@dedbAj8IPxb~LliNOn&kjdCjD@Jlquc(mq*;c*x)r3ZE$0B7)pY)v7joRZBGKC{rou7K&~8NBM7SO>23fmNA5yL-IgqQF{lxvEOos7j9qfE`VE+~(UU<q37mw5t;PBc5Bn=fv35t>yx<E#WS70T>Cc(3Ak#g?b5F@=G@wke;bp9wOkbg#a(j+xr?z53*=^4!(_)9f?fLVJUP2UY^ZgPCfdYQ)cZ-CsVggwL3Z}~jxaC?x#M(@6bzD>00nt55bi{B2n3n621f};-X&kjfVf(l1tL>;fn?OduOdJDSlwY$dx<5-nLR7Br4fS#T#V_cY|jR&SS$GXvaxQbUXz7KOl6?swNU$LA<0BBfe1KI-oat~fB1_UZ9?1FZXgzr*T#=g~mq?Bgy!K;Jn&<kwqP5}A(87J%GJxZqLlD(uiMDW1cBU}n8r;`tS4V7(}S>fWLw_;L_dc0x%iYl}7ze?S49_f0wBJ2N$ya<s`S(3U!YEC2j8hlV709uoPOggcv=J(oj;|TzC!g_gY{y<3Oy_~F{WRiD8WsztGkRRe0d!WJLW#lw1J`z$J+UjVhE*_9=%=8iI1?>&ZYosT!&Eac^Sp4Ptdc$Rrj?Zuri=~lW5d=XfW^@-dH11n%RpYViTIMtjD@=lf1P&=5*fIN{j%TxysijX+`09^9x+dH%H|aY_jpU)jJs;12f5m34(9NRAfEZ_301UKk?-(UTmyHf`8E!Prx(2=ST%#L#(r@dUgVYP3feKYJ*|rt%+eZ)w$g(<S5RgX{^yw38ZRmSpE~BF7HPX_LMG_AJy+1%B)}@3cHL|s_uCo?efERtCg0%^(p+JX+&pI(VgI)*$r)iCiyzzvvwf@Af<VgXIim()%qZ)Yd7hemUY@QD!*+6NT!Gb=iQ@Y0upRj7Uj;XA9`7lcYtQTDjk^R+&7};j5n5fm8ts}^c3GoRKnq{y<RJ!S%w}KRrYpekz3h=tOEI6sI`sCI&ctkoDpxX%JC8ed(%CKQ(eez0)ET5NB@&)Or(iq!)up&7|-rc2370szqEfzj!nG$w|(~1ARnyQ7^kXyV!YQsDWfRiF4+<T0=aPvfJKa2p|z+Gb#EJZY72!TzvQVZlF2v$lL!R^;lfM~leJ?Rz{ZxT`)0qFTqjWEl8(5e0xNwq8J)L-?noES3NDs2PG%@r;*ss3VM$8bL6m~?poiw7lQa{IwZAktk--&OPwZ`){c+J8h)#m+~gM%?=Nh!iGPz@WMYd7QkW&nOt2q2L990>}C#s1D#9!RuoO;o(~bd1fv?r-z!+m=4jiKMXHuG|OghgwR3UaCyZWPe4j_7h-J*fLWCP*T;xEc6E|&e9wZoJzGC-_@_`c!>Xr!X37eDkLW41?oWR~`;(i!Ug8GbXZJ!tH2Z_`B4CB4c_Fb)mDP*phN=K&U0Qj;BqkMpGDXu<bTWCEQF#;jk@Jk&;r*}FFWkSA^8?>2rbPZKSKu{)@|;ucO_LXp`<h5m474VRu7BwkFO3vPH1Vk}O`L$x2p+PxcrlYEbB9u>?XZpodwo{=7;;HwMCHz}=Y+lS9}?VxKakDf^wk%9@9a%XBGhTdc1bji1Nc+A%Id`ofWL`|=4u;1mA}6LH>4|k_32a2&HN8O>krryth}wYt3a31yXUMFdg?g~^AtW!rPb)Vl?y)?HxwB;9mAmrMR)Rj?d7?HLCmA?*|ed{8u&opdWYk5n%+u)yqZDd$y`S!alp<0qQz8Ydh_$WC4CJc(=~-AaS>Dk=5d7ma%Z)1E3k}pM4F35HhR#{ZlUsB+WyZMFHUy2=c#a33VGLuq5(b~c=9jcur8h8im^ErhT+9MVyp(yM!w3Vw3BeO>x#Lm3IOzCIgRXNXYQoWfEjDXpkcoIz4MY)X-L8npvUIWrUh)f0M6i<DzlZg3II9=cG@Kj=To_O&}@4RH>n*Tw_6pf5qzs`#}{aO>4%aP9t06$bdqf9h#kp1G#%sXL^$gxhkP+Q$}<J=bA!s!y!e2e_^hu8t<`K9LQ`uM=yEW1$KXXI>0)-f5nwc$DWhBq@6)s88zO4^Ai#Z6{AV}}3LH&O;|7Ul1OhsjeD&V_<|;d2?yr2X7?YfY$ly!`*|TthqVbBLP1#})70Cw(w@!U?qTQnPy8vpOF0KsW;c}B{VgC?23-nqoq>KE}=O%y>d|QxqQlPHhbUc2>rUS%OFGGxA-Zzhh{A^|9g0o6h{(ix4>ZV0Zblhh*rEc%VcWxo1D`!1uAUE_cFFg1N7Mnlg$MyWHk$-TcoR#XzzOsR$swtxmPrZ-E4Rb0UBEb}}oW+Aa{G)Y>6xDygN!}HuN3Hoy&Y^LxE&J=VxLUZ+AAaJJd9fc0nT8CBE(zMHbUFXTpsME43$zXA7IjdY$c+t;@!Mhl`A>UTu3a@__#j6uyb`53n!4K2GzIaXX*SeK1kTFfbkTq-7Xu>>9-I(r&WUyaZQ_+q=pp-7`L#DXNbAB^h1m6l^uikx3&>g63{eiwX51fU5*Ybvr~Lmi>Y%$7*<a2W39kVvd=Y=(sqyeLIJ8P0d5><H!dltpVFBDk9lK?JW<l9YI#54}0IK8x-g1J5QDtgqMsFunLrNd@!7BbHScj*d*JIPekM@cqPt85v5A!+RFcFzG*Cn!$fy5o>h&rM`)6Ct@HHx|)P2C#Bix{Ma6eTPf`GyxRl{C(YOi|rd>y*MQ;<i^Rs!Z@QW%B12!r4h4cU1V-)zGPEZzeoCfjLcPv)kj6RHJ4|%#(hem`fA+yNjYDik>j=a$~iN`e`9bmk){U>l%4ld&>$QWvL>j3{JFRGf%3McA@*D<vxk?=<rE%)uRfjd1k1#GU0D5?7~66f>{MsKtO>H4++!=&y52>jj^h<>SF4Sv;cc`fcYzMa%<}oYVls?VtWCe5;ucvZ?)J<H1rvKjDi&WfsNtzs*1l08E2y-tKYme6PzPKO^RpwVVQ}@-SIYG?9|USYfiVJtlgusfSaPER}COri`_0Jjyk8<_eI%#+^>n!8pnIg9E7{Yr_JH~qomhrUoJ9+SM*R+nyI<j$hm!tXd<;E#2eiL$L$kdljb?Ekhc$wApbo3-+z4%QC;Mjq=$b8<~#`}MpC|{#~!5PKT*R47w}Wn=GzNz5$}-sJttdqmA#dZ24<1o(abbMP1aJMprs$8+;(E;%rxSq+`Iteuz}CiJT2Q9FGd+m)%PP=+bH6$E5?Or@Q~30BbK|VOE1PuUi`P`(>1^uyvP;F_F_O1B2vt2FE)W7Jr(Ju+Bf0DJI&rOmVkQprCt3mciWyefu@)JAcG8?AJd10TM(RO>EhZI{#1}{LHip83y)mWmyEF0obaP8_8NqVBDlecWbvH`TOP1@?Fv6osP?S{5}jq!?p%EBvoo`@V;=+F4HClaYGnV!{FZfZbtd=LwN!XqI7YL=8B!bwy?$tit6xgsIb9?=_#+0E5do$u^cfDTL|s}$N)ZJqt<!yAk6?PMkuWHAzPWAPX3}iV7U{%Kfp1AOmT1QXASeYapJ;*-``({23G(~nV&kvD^T6ioxe=Je*vRRQhbKlk?;eJM_yT=>o>$)vLq^eg^=Tlj@RK+9Ds&Z%Ng@0aOsViNn5y2xZtiRtnp)qS_GP}XeVW`8psxlYSo<nFa>K_<*zZBflL29zta+kyIu+Yk(Vb~({qPi$bBISFx#%uZ9_xlUCgER3y#!DMm2r8dn!3$8td9%Q(ENRNF6brBMw?+OA$8`|{^1{a>D_Ey@*4ozos{*T<_x0-?U#DeQ11mS;yJ2pBG8m-y;L0$d0}bbR?)Zc;)QA8Fg|P%G7H||(0u~-dV>K>HsXp+18{m*Z9i5~aUfoS9vG0D^ZyDqKdM{UC^o>%Ve6T^3P#2XUA<UC5Hz~4LHDaY0g~B*7^k5m%4{U868-UR^NQcY)+3p!jDgxd^@MO7E9Ex)rL(7HOs3?|Im5F&72cl<4z!M?t<TV26)YW!{F6@f|4U+xR`VQfGGF_4+Pv5m*U`BvOPU4jVLugRCs1ykLdjn}+<-W8Y)gD?bs=xQm{8u_L#w93WAQ7SnoxNDyZXw<MNI4|5X34`kx0EkGBpu@riFeF!p-~R=98zR0BG{CC_L^@t#ur7E@*AVK{{B)+(f9Y<zS_b9TH?k%=_5^?JM=jpa+brJ!`h=cgZh>hO0Hoof109wNEackN{H62{HtzC;|9B5htI?pKLSd7S>Klb7j(1nz(N+l0+nt(E|XqE*nS@=r|&_6g5)gd=9KHc|I^VD1zUkri=4hdIK6HB|%;BV76Y8_q4Du#8uyA%En<s<y4$Hm0Vka>nW(-_bR|K0(4UZ3N*<#Lf}fKxDCXO!w?Y>`WS4`21Wpg<^WFRl8rEf{=gGFwW4W^=bxosc6Iw)Q)818AiKMJXN0$8qo&XP9K#HQVBQN#1C|4L0~`#dqH?Ww(zX0rJ5DLmDc?P_E;l4HRk=J|zM7SdbQ=bz;T+b{=F{IB>DVpL(qXYk{wx-<$@mlA&8Kz73uS=7mhRo@u;mxHWu(RmO}ZE7Za-W;<ZV%DMfAvGb+VuG#kbSFWrXe<M&9E`8l$xGJ%`DK5knZi@<^jsKB+1yu)A|xVPH_)6siIxN9dl2ZWZZs6^S~9tc7Td{TNm!)h89>3nTs%d9*Fv+u4yKk>tOrz&bZ&YZOmkWql)WfMuQ7vf3nsT?<kmrBbY=yKKl5Z*Zm!`Ep(S>Wlnt-Gudn@6){nGf?5!S-R>$=x;i7)!o7A;)7Lv+7Vj$<U{+Q>qr~%yLX3Ko5B7bPLxFjKgXQu5`5E5)otlN>Vs2HmmFTg>9K+lM~0Glfw8xS=Hgr>RH;<FZ-ClVn~gLr7Rhb6jZkFK=4(Qkq~qOW8Z7xG4V2o}?6B~JGLdw`e@<cup(lB|L_WzoR5-u(SH~Dbm$T($NGY{H;RxxxsU#V`=C|CDhe(GoFqfR0`9)8(bnqlaDPzmnLSCa(J=LPAJh%ztNMKwb4L)KzI@DFI8@~;8DIa9^1{}KfqE}@^O~&*S0|ni})A-z*H(=dTDn|dT!K`|P4%O*Up0(_=$}@!w(=zJvj*j~5LeK6?7=^2Y`s<c@Ud^{m)>5B8rOy|=D}B?(>61qH+H(4fvc3u}q_%5(w{*ULrBZ&4vdT%}vkyX9p@$;S<%Dm)dYu<jMmYUJ`;pG)Qr3u#(Q9=Wr+joGnoL--m2@>r1Tofx?!A-AGh`@UyWYFzf#_PM*X=D?CQiZ)VQAf2HBnm1SXp<zc_}6&bRRwD`QQ{Mh)EYuEz_!Mf-K#oA~+f+A+tgq9n$THe&cP_?`I<(piB@D*+^ZZtkcu_BAl>4Zu40DWVM;n^|%8f(5tF}>4r3b0SN=pG~a~=VQ8_rV^`j>ve7G!Rh^mw|MP0<S!vp8^HeTOrDFT2V6jqBpcB9mX>tks<LV2iY@X|*`p~F6*W>X>(c_U5P7hyn|JR=V7MtQXPm|Ke>*>Vz?^nISiUUXd2U%7bj%ms^Yn<_BF2@2a_g(?g<t_BZ8s1Y!o!*ZJq#;T$a6pPLRVP6ElNeYIhC@OLBw#~BxxfS@4T_XtN<aZ02o)$m14$tgiA>^4Yv+tI+9{pZX<wYt%J`n!C*L|ct-T--$bFE(IO)S`{olR`zj}Q6qGNQGKB=WO%CG-Wv&m>U>x0wU2_4q=D*>Zvc<?|XAp)oGt&|nYYNNFNu}W)ed@kQVS#6y4xwRdUFzclCGLiHob2&1Zn@Jkk)!^JKl9)Fg6<btHQ^JqXfdJt~B+y6FUzQ9OAm>m7VR#ur2_Bknf_~_$5&iTEOFK}3fWlf+Si4*?SD^U08SbldI~$$shBy~Tl?xTp79BCf2+>Dp&G&XfSEM5h)xzay4T=fI=uXISIu)G{hX)!Y0J))y3+Dg0r<vgg6q*?jsFU&ebgl{gnebP$=ya}%hU?jMLq-MqY}#YFAWy@mU3Uu~(8ZND6fT1^o%cVZ<im`eY9D@Y+9zL>+&&)^tSF1cGJDeA64Dz4!Ji;)_=Kl076eNQyOqZhVXDp)fr4kEZuP-XRQ1VF7|LoOO9U~!bBKFs6gLpWh2N`YNNp~h&_AJl!n~i4fAK%fF?0g>Q2!Ml%>8^Oc%pl@aZ<oc5=f%CQmJ?_l&2dg@YEtun5gFp9nCX=8v4`Fo`xHNJ{SfVnDhha(-&l^FxZR(-8W|qJs}GmkLOMt>s8m9^4ptjH;SufMOlRzgi}&&g`$fz!{vtH#aaXu2D%<l%v^=cLj$wBsJXDm<6+OEQFJ*21LIqp+I5vz_rtpGI~51xV3>4$^Tdfd6W)*eS^<J<afP~aITh;|Fl>red{&2|T$ZuZnJ|et@4sobnzi{%ovI_B>P%H*4h-qFZhjn3LWe0x+@?U9Ks9Jkbu?(uAvKC=qBZacr}K9U5@y=na5xA+hEkZM$Ccda#TZkd9~XOP=uXwwF~bxhfj}3nFF+R?$wFCdwbk0{Xw=1+6)3oshebh%)F_^+j;f<l&5NdpE-dB;4{T8Nbx?d%9_`aG9jnWA7!)A_1qH<u6E$(OEMw}n538|41^T#(f=9R$8LBJk>bP)~8Y#3gI<->1%JH~yuzb-{op(J9>WkK(PkT_Di;Ab~C{E}}7-7K$Q7oV)7Cgt7#<Ai|jV*Q4GG+Yx{f)4oDHim^0_iP>sx(hCLwWN=VV>;F?S3?)xs%lmAQBG_5D|?oleP9Tc-)W|u|V=FpNP#*2j~!G{Fiv7UGKZs#XXk|NyA6xE}nrWwW$l6i`N<D;c=(x^_w6B%_1HCoIFt%Sn=)^mrI8z^ruf&IGvpSHabXXO6aOXgXCeVWM!fiohFu7Vd9Cp85@=Et`r6dBoYm}!2=L_0fZ!id3)ZLx8rSiGpzphP-bB^IuZf7E_zBs&@ePz-IuQiM#y!SLL?5h{yvIujnP_EaL52RBnsKS(Y+D4jlq%D312#Er=)Mz%sB>tG%+BP%;%`()f(xL78yp`FIEdoN@KUbN5Oy)=)RCA3Uj#hM)8s<g~;HpuY??FZw-<u<w;!RSsCTS2Or6Z7SK>2qTw1RZ=sCuBT~_v^(TZ8&L}b90Ux1AX>UL6$a|8)!}`0fOTyQ6HCTz|sV@t|k%&Z?`cSkdQ|PE&*Tb*C6NO`+d-qNtD#FJDn(mz#<T7v|A>qKH0^~k$AQ5T|rUG+A81ooM(hY?)gJc$CFp~opf(wZ(j4>uUNP<a%hy)P0$)`OXasBaRQ$zP2esd(!gt9mpuC);1%?)`NU04y(xYHRl9Rg_$C!zy;fOjFnd)#U2zWQQMHt7RIII_XPz(|p1hrupC42ESL`4=D!;n#N;bqJl?p3}+sD0aSe(N;+5%PMDu(873tHTFw??p^d~#cxO(%gD=otQHMK6{$PCl``_xQ^~zbOKrsMiyU$XBK(WAnuzZsm<|Y)ItE8#O8Wl}UKWKu_e}QmtqFz)v}_z=dv$t-b02Gxb!_CjTI2hNHu}Ggv(s45X{iQ-@?ihZDBWAAzE}NK`sQ;HBqDa6v{&??by=Uje`pnag#GX7j&l&~@lX5vpME>5i`k41&f1E@IVnEs?X@99Z*OV;(I`9Wt54--lVDbN(Ju`|{3@NsH}nRNPQ5x<;YNd@p^1>w!GGYOYgVVTtRqvU;$jUc6X`%HeGQU^cbGhc9wVetPWbj8e$I)t4iie9$h*PeK#>#}C6o=35+8l|v;jgoKu8`?I%)?p-O8pTh%mu7#6vor=~`4Y+{+Gdo9?~WNz9yak3j;t6UYRCSpo=v)mKQxy{yTyEbBI4d??^poh#y(4Dwj88@eFZT^yIxD4rso9wdNVj)-#=8V-y~h|}D=5E0YG7)lzJv1;n7>T`8e&Cr|cyE>jDVq5S}{MtsDAzw!10Y|Qmj+!^vTQ@_51kN;ff0WKnmy9Es#4xM6!ii;dEj?v@)vfD}ydyZ9N`l?%BHl&1*;1J>+Q8UwNN|8~U~s$YH0RTK=v=8INh)p^2ZZc0M9V@Z`Ftqug3BZ!4hgl!dJNDlSJ~vTUnS1>)8jWAmd<vDJIUeKzC@(-zF+L76mHA>R@G6{7Z@_xOXmLO5Ba3aK!t?px-0UKUiB`xO%=<kV4r$U@h++;0!2pvQG6&eA1#|mq?0u_#PBTQ0jq~cMK*mV9H+fP^SBAGT`rY-D;=EIl6@_MqkpiLX&)I2cWhFuqUudpGf|ZHgTA!<X?}0kqigfw*XrH+n_m557g#7-o>v{KO9&&CEIhr2(6#iN_Y<Qh`cHn#ouaV}rs#}}5Db)YIoRSZ{!|z>wM=7F`><rNr?Ae+kZJZroQp^#H^P#q!H&5a5j9dBmW{zsS~WBbCZ1DBHxWrVI6ntJqio;_>py?|jVG+AI>m2J!ngZ^I7##<LulocKK&(3-*YezKHtNW(Eon0Khh|jWvr2mP{Q^qE_Sq$!-<uOeEv?o%6U7@QF#z3{1ZybKUwdsyv6b~R)^9)>?+x9*RL{K>dmoVyx!hgLDTX4czWA*wioG=_T^&z5?ey^sQ!|(M}$3oScc?qo?<C23B6(oFLZuuH5LAT3|mC#4*uv*>TLB`ABHoTOh%GS(6QPPS`5S9<x$mTaOX&PF5DQ)d$A^V(d)~(9E%i1cw!EYl*vqsbFO8P7U^FyzsR!c#Wh}!ro<=thIft7yQDizhY3sSlNc-~82?_;gXiI$@53Od@Q4lEkO#-c*B@Piw4C-rKqQc838f_<989`F0*MD4I3Qs#Cwx>!J13;_g(7@3!Y5<=I^9y3dDXgvbJj?qt&&Q2TWSBaKi?^(F6FBW5-@N8<BV@k>JQ!egR;J*v(o4Ft;<>G+d89vg|J#Uf6Di8Rwyle`l9qG;aB?~E0y+1T5a^|6wdgsS{kXPpIKIG+z__NGFoyG|1N^FDI>X8$}-u-oV#IB;jXK3my6!jY`Pl~FzB#%s1%r~F&Y2>0MG)XKmZ&Z5(xzIa6A@@f;`T&A2dRV5erX6sG(XYECgc^%TPoaMjRn900e`<AOMbHq$4(zct`F|HWI>k%qC_G=eIw=sCmmZYdVir02z=z@90`JRmr}3)T{UChg(BZL4ttcE+I}TBGgFi7|BY_bx)99kU>Dau^+@*utuu9*$4pBxv9fc%Di*{T4pBw)P;8h-DQSuR%4j-P-1`m!G?$vW;2x<`C=T7YK`zu!ff$l^;>s&8RinY6QoQSiGz1@-}LGWxLvzaLHZHLT!OE=wJsWNK~rWzxepS>vy%p|JShlA^;_JNQJvRLH<zM%ufL2B{7V5kiqdZC6V;d)dxY2Y_-%&W8P<d1N1CL<5VUVZx9gSxm+PK4T@IH8Rkl}Q3+b4sxbn(#!^UapBMGTRv)XMjfIm9IZM%`Ow({gg&&24J%yeP+0mEq%s!^l+FWu$AbSPL_Jad)6e-w-kzIShCd;6F>&XuGT1_gD3)J&|8Ks-tK(O?pU4{$(Q^xG&0c$74w(k6WxgG|mndv=KLFgpc_(P*ZDaK`(YIXbN>P;qy)AlLiUg}{GA=L!sfG3#_Rq~+6_;a@<FW&*o^rWV=~ssm!)cF_`=7t_jN%;c)hmSTb%;ijc1QZ2UjUVr^f4#=DY0cL~wRS`%P8LA<7FQRIbG%zC3h*T6n)B2ymb+Il%$bt7Ij7zQuTp`E<7v0oQ=sK$WR2fS&;_c|V<|f!Uq#a#1BgjIFlb|#ImUB-vN5b72sHhufz})E3>XX<yp<U5a08&aX)tVW?w)##4!>_AZ*Oojud>4l_vh-?QXTm@EHByttuUJ$Nu2<Nnh%Anc<P9>}!XX%zx8Ae;7)0O<Ajec<u(9%3i?|LfPZAHNGu2Y}LuIU|<T}juBGJ(my58Mjf5_e&rYw%t9n&|2`5%Orh4aK<doD8oX1yiZhADdacys96`Oebz_HBcLroE810Mus+RF(D5Ofv~b&-^Pi<<O;hFh)lRxfeN|1qJ%E0l3xE7u&iqMYw2(wa;MG0#4QRnYsxUgqJNWdpHP^5yKI5A12NI=X21F1W@+azb)%-VA?y_V1^T*#~~(zMpop}7C1)GR;3zb?l~`GQke8bPQe0%OYV`y0N>E*|H&;vvBaV8ycz}IJRbkm9aSDW7a~0a>{Kb=eF;hfp)uwZWSTu!j!qR$NsP#*jvBQXuxLdYcE3#`b_LSWJe|8V8S1H~(y~C3LvQ%K?2VtbR%rY+7R$$lf3#`6%wk!Iy?E;Egz2?bTd>oj7WQ&OzGAWp2q4Zd(-Bz)8R!L4gSs-EOocr5Bu413S%j=y)La6<Jsys6a`^NP=jQ=A29rXRrE9-6Yuh@cT1|cxO5qk6g6_jy?T}cNf*|`{pkU79ov38xsuSQGDj-PLP@Kf!RD#)I8gDKiLIhs%FM{3_9+w%lF1G&(7#tJ;z&HC{BBd%MV83R+2+che6feMn0jrJ}24;dJlb1MJ5YW*qq{s<$?x$RG9p?=KI9IBLlk#Tq^$SAaS0G&GwzYMY%sYLp!SM4jg6t^-0d0OjNF-9@deEzgSgO~gp9|2LNi!~wYoKjgbK?injU+_=1>KrZGB|4;pIgKVIKXH=MS|RNfN1*PT`>3j6i1QkKPnNB`|0AHvu`tOUD}tF7^D-<pa%UTR$Vkkqf;2XKFN*?slxJf4h<su&X}&r>K~LPxh)W~5p4*^;z_uG(Yai7?Z<@}mFA8Wn$_7YLjxlhq9rk<P_@9dr%0n|pmDHpp~?NI2u=|;*s9v9iGTQ1xkBQvafKz}*z39*70mQYoo-95We4pa3rPpx6z2%zZHF?blXI}46%TJs2O&>fDO#|eqicNZ#pq+L8We9@$70#QUz$0&)RAaZKt*yj7p_<oq0t6QE=Tbq<|j7^#X#n0K4-Y+$yWsp!jm#>jTbE|!x#pb@~3G3Rc*&&N#vjcw-og$LdXRk$#xUni1t(qHJ@YPNU)-kFfc)#*&0<CKY+pXLu5>Rb`95gm8erzU#A73_>YLE1)W4e8bHR=E5CX46A>N7{NX^;_Jrc84<=K1{a<?V*ND`GM`5eI%ALB#+I2cHk3`E|+IN|4s#`1N#$8FF=?t$W?=an<w>%1UMqSKbt@SDH)bQaF08YV_1e$_+as&EI5*2~ayx*;P^4jZ6$ydeluT{(e6*e|-#9JtF=_CS1y3vPGiupc7=Hg*}zdr|nDScv&R5#8yKgVma@ndMEdo6BnYzwb-Wt<}q;;>E6dD59*O#E*nu<LO_JE?3dW4txqqR4NAvasO&KS7*@45d{$N|`iQ3(BLox&=WD>QFUs;Jko~VK@OP4dNT(S1Vkw1Z$w*kf)d&vt@NC=e!9S^F*#%3|f1(|Mn({tb?LNx-8`!eFjZm4#I_y{m?Q2E(*rD0QjjzKs_SRE#2qPJ0<i-%2}~OFKslc`}jAAV>?Vv>F^SpEiopL$L{hdmQ><IH<M6kIJmBU-c!|xJx|@2Z(ZHy(ZCfLZ5d}(jlar3&>Rx9VN?HSuO&t}$P1nIEK1vvVrLyx2_fghuArqGB4X)oh6#h!&-<Fulqoh~Xc}hvr!o%g0wzU_$!~giYI35c!Pw7XMY_!UvvuOnHWI+K@)5__mEpHhokQ2h5FFKY!@7S8V+{%eRDd9PCxf&gm${7l<ESb-?dR0E&HR1DhSC5-=deG0?P8dxxsd*+88(Yu-;g5zC_ACv%OO4_jQ|yb6B6o{)ooJkKdC|$A(FHL&dI(`0j2?J<<F+Y08}Pk#gIkZdVz7kY0L|}fsB-olk+~Yfod}`Uo`-L2$KpXIIW9LD0YnCtM24lEWOKa*O#O?aG)$`Q6|4hre6XB>X)suokvCzy_wuHxf*H$10^i_kl`dL7=0+kaeLJ8P4460divG;VoaBUVH&hPOD=!`Rd@w|n&|qMS#~v>$|`>y$hCD4*OETOGzfxIEiio<d;=J7APGoW0uEPB2f!ZlrEjR=c}}3-J1pxxw5cAX^$PKtVg9A{1z8G_bgB4uVg05w^#mhmij+@(%LeHr$aQ%F?J(#UJM-Z>i2(63OAR!n{2c&sTqql@=t(G2Ow1#k8_Hu<dJO*VTuN5PhX>M}v;06xV8h~|COkzA3$mNZp+a|{INrqu!l25WMMItwe$WRX94^pg-NGHBK)VDNj_+D*KyV17k>{~y=Xk|q(tG9ZsRCrbRN=x_0bT|+#I5C@Kpp}NAxrP5+6Xpy&+`{e>aWl}Do2S+QDU70LYk;ddWl19KoK;o7ZCJcwbqdGhJz=3cZO2?J$;@}jkJeTl8A81-;dxuAAvV)2utm^M^J*&I>xE;`a&rg!FQ_Mu8|8jssIS^Qo<<E!%7)^#fXz`WUjFXu}zv7%K6cX(!9;NPw_n{rvJzp(*Z$eTqY<GIbPNcMbGu|hPi%%BViYFMn>LO=COl)K+xY^*^k9;Eb}K02Pg8i4%l@DTpprS_jiI*^r=Udp?PnA|0UX%FxhFs1TaZ;E{EHXKSQ7HjEq#uIAMdJJQUTLc^A$qGVQa_CMm!;ly}ktzSGBNVVrAIbOwGJMMPV#Xie?udn}CwN5vM_OoLxqocVW~d^k7KK}MXI%!<b##NZ?ozoM2<vQuXn#=ss+C@b+nvu9;<DdU2Q7DYS_>An$G1Dir>QX!njqZykr1iC-TWOsu2h@38_MP?(9kd20{^#%n=nqYNk*2IXY`v)jlYo^nI;evpKz#$t|-rjYMXt2=hBgYGXNOB{N^3_I+Cg!#V`4h1u+EK3D7BbkYBUy?)U2En;ksne&B;V{(=ZI$F!qx`N0i5kv9V+^aZUif_{7g&yU#BpBOq}Gqm4{I|7Iz=7SzDoeGU;+7G#|w25r8~Y3!pR8c69nIM`B}a{hjhj)qu=&G<>d)88jGLPcl}o3Y1grKqs~(N80}R0f`y1fH18U!=z62#=B#z#6U>H+aO`EW*iIIb>@-dsAn-c23f@P#{}3O|649(Auwckp_zGda2@oX$*D)Avqb>M4YoI2@f^Mhi)#T_xAogy`g4ZvgZ}#ey@g)pi$`ywbz%W*;crIZ;_46%o)Z^lip#uPNH~V#2Z|65Fvr~xjk%ryt@65GDWbsedrcIHkO)EU9DH|0zO4L0ut%M1DeX+(d?u5=;4OzwbFGPGkpQmKg}fbB*F~r#)e(A$0HpCry}JF_R)02BOYQoEwLr0FLg7)4NLnc|>ANSfC|Eg}e$Gi^&p`OvgiZjqO(GsD(%Dz@O1t=G!(5M&3?Slpfjl74C!>z{iMA9XOgzZG;69)+m_wEg-x)~ELRwHdvK}q<lrKc|+zdP<HRF>PE!~O!O0KhkLLot4%F6+EP+Evd7H2I*GQARIk5Ym!^vQ0i%OyEuskYn-Hlz<DysWmQ2tzC#N(A|3am|&ChgRS82yb38^Yi?ehjURbm!~#+yu}Qx_V!U!$qL{2cbLJ;<cCvkRUco=@k?gmToJ~b&V-KaSh5dT3pIky0&cE`$7*IFf0?tp)d#Z<)D=~hF2&fzP1iVXr8V*Ud@zleF?b4))aSxbFV)cHe0kV3H235OIzlLDLa;tXjC<-C6Y8D+0O#)DG*JIz6h_OC$L#_RSPgbBQ9z`qpBnoqk8hisS-kq|lt5c=N*ZHUFnsnN_dT4V2<Treo&aNJ0TG~SSqQXhlROe^bGw3JAcAfB5#rgf;B*?eGMthAB9>RV6<pp)lny#!N3BPfF7kCE)~%vIP*ilBfDyh<vn1G?9wQwPka9$UZy&58_{G{X<WN)XdJy@kYmQU*+aUHRleNj2U?+0oXG>C2;6RI`)%Ngj2ikXOTYY&idOMDHAg~UckXeqK?w?giIA9WyM%A$4x+taflT=eSknvQkL=jHz4##POz7DE8iUgtu^BTphoC!rO=M$WVoS67QIvm``VJWvIW9XI5M}bkm<_?P;2k_jm+!sb>q5g}|76fo0X987{G+3oUO?aZ?fOEl^Q8^le0UU$mvc!s`EwXlD^z`+Rq^nWC2Cja*{HYQui~K<=g5v*o%w3?oE#Q&tGo^X1ih6P(Bq9pGHPn+DnB-w$l8g(bq3w3yhFSpT(eMlU9+F7Wub=mzHp)i0>C3mnNo1EetZJ-Hh7RWbQm%v02pJC#sYnjqx|$O^nngM&SKX*<Y)1se=Qv@~oKmZK?Ls_-1d3@UdvI_n*>-aKuxMkr#>?VkClnfV)3<R|@5GOXFCI5wTs~zu{ztf2R3rOYzw$U9aM^Zi0}7lWUSJUVaPz?xiUL4Ez7mqhw#k=QanSJ!<CA0j=)Mv){!jhWNWk>_4>4DP^94}OO3vtY^8l|l(|P5|Ry2~SZ79&6^(|s)9onOf)%T6#OgMG1xz+h&Cw|{b7@M}a7ScF`E0XEK<h9i^B00Yn@w*tT#d>~T3j%*Lk9e1doh`V$2gB!09{yyZ4gBf$|H^I|0F$O0g@uFuw{tlqItpBQ8n-m~!mdFZfnSNPr5v2HjlKwd!p1=ZtQUMN=a8d@3NlzhL)6>76iE^#(M`?mK%9d<SY(Q(5|diMeQ3<7;DcynuFMlo!8f5~LCmq`f7wq8tq|?Xgp-iRWQV%_rEiRTzp)%0ja|{g=YIy@+F?sy+Ej9RZdg0<u*?f#R2H8g&7w(=g1ELFfR4Ck*YH!Dp?n~N@AfUwjlV19ynA8+@rbh;Ot<)hX~gZTLmirh$hF9c?^1n0h(zT8HPjRxgM577P?=rs(@As~n?W?^8G}00p#DQny^^oXLkuZOhf;`7LlT3ws)A8QZ~`gxb7P+@LeTPu>i|;zQ5)P}?-dlBb;va3#!2^27@+mu&NVvl4qb`1XGNm%^SCa#%PvC{pPpO+vXl?!;bR}cp7h+2#DOinWhG}fMW&c%p9|AHBhn))6>Q%B6j4r+4&cE?ag&69K04iHp+R4pk}1p}u?3F}99h$VByk)$d_i-eEm4{;Y243mN*B()KwD5ky|ge=IW_1=G1mde)(DvX1rbl|=`m{b1heb^zu?%HMK5;^soV+ZsUIkc8fZ%Fu;}Zz5)#&TDST1vIwQUh*qMqHx{SH-9zTB1@n>&LmwD17WzPA6PHpkF?(zL67)=X!^YPMN5McCm3icFW+(ZW@YlJSUB2s3T@$x>*d88{|-^PI3m3NEu(;YTil^e=hJneV}pY_+63<{hkFOo=HtA2y&GPE0)!-*)df66NXYE?+L%%<$*j|+2})Kr$AgWus)1f%`eZa0M^Xl@}6`Q2AaOvD(=TH~xDp@UV$Oc@y(b27IzH(7<~z7s*BlH(v>=Cc0zr2owFh@Pmx?J4)iW@R-cqYR`J(dA6Q$ZCm-(SKT#DW^*1(rISsdD5^$uS>PQAPs6!xmns1y4u6v2petq`_6DhB|cyhV~?BRYL>1d`<@QWBSy_SF0JMx9)z#Iwkfl?oO`Z47U%Adrmhll+yQ+oUZX4&kZR7WEL}LO3O?Q8$dXvJ6jT4-r<+5#Xtk;fb<OByJpKQkkFnnE8){kT&ahS#aDZUp!W8k<fhs{Z0R5?poTk+-J39dNHj3*oedXtAk6QiC$BRcIgy%5aW<y*woP6O?umsN^S55YEez*qdPNW>%U`mu>m<ZsH1vS?m=#7zd<*Bdpp{!_rN6DbKv<d+YEBPM2v6PS?{p~ejk%^9$3>;wktua+Fa)6n|nQSYt<kNG|%Wb;u@$Pl%TO=c4JKn6T2!|S^kqHFdJm)!fqXKEgRZ82|j1^2_mFmE(3!qGqK+Z@`^g{^RA7$Eznc$*@YY?t<ixzsVeW|c3^eH57uH7fLpwCVc!B1Z#LV>p1>9Ftz2C)#MN=ycUJBzHZ9~8;zlea6AWET{)fW8@RsB;Txq1Yve`>UBM{U;C7*-Hdv+#;h7#i=lZ*MgqqH!`}2c{KT99*4H|m1|I+_^i&lAx`q}GxF@B4|tO*abSX9S;Uy){zdsxK~lJu17B@s@Jd_v7+?T`|9G@QpN2KLdYr*V-6u|qe}P=de<%y{YPpgX?t7N9kHmsB<FjDLNNKP<Bs<B+K}0Q6Po+X|2d*yx0i)}X+_v|OST(}-Zm!hTR=NyQsGQ{-zug(#A3+;*UNS=0?ihkDy;H@(%PC8&l#@{1UGhQQVjB*$47iOXYX!xNvUM{FAsE^lKcmfXJss*1)B4XTqRJ1Nm96-oFj*e-3o_02y)38slNXY9toqn$$n7E{cS?nFpjXE;BD5-yj=!U~K*K@Nf)ZgF&$1aYV?BWVdWJ@2eP1<HJjSn82d$|CZ=`Fq$OP#4!GoE|GWmv;Ux|hkqry@ZT#Z<$u_)3PX!4296#mPXL;a5ZpvLYEpf86@MCTKMR4_=t-v}LTgH;j0=1KwsM(v7p#M-<7nd{4TSFbLkgw~B;QABU7>#;LY-TUG;k^wWBLv*7}5!n;(S?7&yITp49(+JpFhWLjjLZnpBM7KQfX#-sP*{-LWai6hcEw^L8V1eO%_=Y?tGH(m<V?j33q8r@>@9Nrg7lc6Q8Gfa`5RWNcz>0Ylj~(V1uO(SE!9_)I37&%qAL#?P48~j455lJ4@EzUjKj<7%%uF%=gSwhASd-}a?}N;bN&YR9Wi(-Cw#_IxGiqJA`Z~;!Mx2`-RV()%aeV=6Q<toIEAk7BB!citIgs2ZNF{#g5V(F}m=ccwCuiM^nKWD`>o4X?tW#v_O@oi$4s5lY90O|g`MD;Z6SO;n=gnH!>x(9SV3%7ApyJhKfp<BKmL!Z2;sakwFy$EI1aH6S$en2fDTb`OJ{4Zl&RMf0dbb?<@|0y&=y(K$ehMzXdFVM^uhyOMu$>C`Kw>S|SbI7LWrr6oqR+4TM_&q>4_&?U`;KSvi^Lm%+awgtX)Oji%1c`~L95;kHrU6(6;QGfr<D)X(lMeB3}#B@{bc^ZMMcr<%x|YDipW+$o_N&c_@*&fhmWE35>)#GU(Sn1UuqP-RM7(Aboi9FJm0SL=#|~_=OT7!TNlxtR$A%fWojm&9N_rSQFJ-wHjejK^JcT=l7qX~U^Ev5hUCv|aO_s)@eE!{asWvVhc)$H>S-0h;087?q3YuvwhhmUxN^m$K(DI*qoK7<weAdzs43OBY~O5}_h@2mSe}1xcBKj4Zb%?Qq9${Jb&hX_**BtBf>_ox-5J5G&|wd5sK%394SdObGKvUOVpY$RBmK4hL-s9xJkBE{IKbl*y$r`yEYg0E-0o;e$rvW5j(}7wBR()D8i1>g>uD2Ru@_MfS~bxuW?h(+1qH+Ht_CJ6RaGlFVV6bb`X$!{>oRgEzE@-sJ^iO2kQW!8%^>#}R2sWc@@fn0E2chM_S4ILc&<X<uf$T+TcGT~?*mCfB;eerIx47pl?@Zn%1PWC?GY#fnoUISu2!ePL;m072R-8#=<!7B{lLz2Q!pv>G>~ob+yFk^y2qD74#^Q0fk~h=Yov=Uk~yYu4Jg(wZ{WF0rr2@%^7Jl5Jj6slLCMbwlr6L<Fmr|H;ER3{?PwXqxpXez&YIv6%&AO*-`D7Rcb+tgEtPIKU&W0PrmLt&&|cjjB-N<%%u=ocYeH1O;^>MsZK@#R-P>gCBY%%{OeKG&aOYGMQ?&Ubq}e_r-vurk&=lBwcKZ@l908x%0?yQLil&rpDH`<u6zyvda}F5=EOtB+iux`salWy%DJ1|+p4eaN-a*SSW`(ObL<M0_cY2q;1s>n{q6JRz>s#x83GgIeFdM2KiE5v5vxL)Ux84l92!v49&kb9fZ20ze-eZgyg$(Vg8h0Sd7u&aq$3Zn1)0rUH*Ssoh^^7j<qxm8JvW}=#6;{z$ZMdJavtdV{+-SJDMu;zUChh<+3o(5;<*@a35$7}8#0-X|NH~oxt&CZh2bb-@bx-M<>-4SlC6pNFX0SY?qrag=jpNGwKW9|Ie!)S1z<7o})gJ{;fBpP`@#fxD?0ZaJcJ|mgs{VkvZe88*bMaN#W1tDQEm2%Yy}_c?Z3iWdhvL|2daUDnFsI@hRRIbko4MnE5(s>^k%BaZ3<A#yTm&0%T{Umo#&*C42~fPIJ^MH!EMunE{`+!lt9u>x8b*Yh?>dgVz~@8=|8Yth>1>-mN5^a)T7hU2t}5_pJUTfjn1jAK5TE2*_WVin2t3;nb!1j1S{OSV)HN%*`5fgn&(2c&65H&PUU#siAA_2($;-TOPYofy*ZHUjNSROixs@m)4otyd6vC`Uarf~oVLKoNywwHu22tX*7%x`<LZDtrO#y4#K;dXtc!Y%6b+Vd}sv}e?kX6Wf2cJiLTG<-#*%~g>oCgO=rVg<^5t5LY#UOM`wBl$$8KkC1PkZ%rr(I@Y0;S!ycGYBVJe_~U>wj8CjXcAs+pU0%7+0CokeWD>VZ^b=R~<NYI8~T*(SH~Q+8p{-7f`k8;Qy=I4t4aS%mJj(zffus-GP3q-I%1jZFv>vn$d~zvk4v%W^5EFP^MbbiY?Y&GlHOFG+aI*l<YEF@jy0Ed$yKBo3-!N5o4A<RQ}YRFs2NXcIk|Xh&U5x;Y1Q6`E9OlYfrcl3`ud<j1|#poxylO<SN{dtx_@bJrgADJN1cT5Xrqtc(m;))_-I#<Wuo5Yt#Jbo?5WJ{O38V^x%zl3<NL~H@Wpa9Gb~Qh`!c?`d&iwf&A0@Ik#P9r*pv}26Al|sFKEWy8-Hi`NcHDSG(cddJrjy>o3;Ui#6*m1j#iL1Xffb;z|?hol#S$z?=!-oh*0*BHI3Ppm8kgqk_=8Ud6vIDI=)QJQfu_sP7H9aD2+G4zp}lO6N1zuQ1Z0WrRiJd|EHZtbmFs<&-}mo%8JIoYtRVvyBYPAAL<s7UU~s3B43_%F_1)?-xADy|7b`5238w|LV{FITN)vE8qYd9&c=wyKtA3#$yN$(tC^+;F?{{FDSWTHS*=)E@LvAYNn%Az}3aNlzv>EB73j9V(fT5?QI_t%i}xRs|r_GTpG@>iJ*;0IE5g5(h7u|!x{C~2V{!uFae>tI0xh9LG=wJPhui?A(E}$9m5W^kt;xiMM%uTK%BOEhfbvqFELsvN4?Nkvx??ANYMjYLv_&H$lT4}M!tNC>N+^`_YR#kq^IcB-N-WH1_z#eH)h#ELPVlMq!ZY-QBV`f!u5~Kf*6aVvs193%o}vWQk&Z);%~#CLNoH*BY^3YLy~tKaUp-r3S|*v$C|ud2bfUD`{`msrfg88nEi5-<Ro?I%|64*8F^_d-RF)qx<&a4FXN>}!kvH<=M@0#-bjzvbPygg9oiw@T@_<tC)var4J6MK3VnS-t|m3%=@+R|M%gLs7K=vmx^fqjo8OdyWd`T$0{46)26ZZ)_fu>UEp{v7VA|zzxn)&eUj?I*g1<7*AOs)brOWm!4}pq?H9`p9@@Boa@=?L=UPqVr>Rd5Xr^paGtL9_dpR_V-l=a}UD<?aZvNSyBG)GTTAWkRIF_HNd-TsJKb7od5x6TyQ`Jj37O&y&c!aYNG__dqyMhCg!zx(KMFk{AyCP|Th<@|+AWk@37j613sJ-O~iLROj{a(fOZ7srq+>KjISZBsPCXE87E{4@jvMR_JuI+#)Ki#D52VtNSP4W%Bvpd+N#C{V09r=o{9*~$x|g4RIkfB)4y@9wnEM+&FAU47nSgDpp>OKD4&b~VM?yln#TfnFv+1W#Ul$>RvYDNPl1V#U1@H#+%dG6+`uxAkNTv5xpyUkJPDrnl|Fh({o_O$fGHeOxuzC$~TlI*X5pgkWVYb&9rlaZS)gg&r7*pNPFsS3EEoAf%6&;|@IJVy4>zo7pP@=$djLnNQMsQ9bD^2k1?pMD(`3;QAuQ<Q#{i@Ym;IQ`!OQjSkzRxUe2aR2??mVE--BbN)q8*q{r<+@!9`CCdOtIYV^`X;VFl<>Ip*%3ruj+A9FK_?@S8n&wfKeP$M&0y97pGXZDGG)`$jEDb!Ptr2DbfFC{p+l1)6hm|jvx1CoZ=fW2j%CqRF^SxMi%GQU0D+fGG&`qOEf~Yp>q2K6!XVUvGz}?o7nk?ecXZU5?v`HMca3!Aqr_MXdIrCNAl-MgJ)7pb1Q$6bS@fxKtR-N8eHSo7+H=l>*41i(wG(?f{U1VU?YVszS72GQB#!Y%eDAg=1#}h%7RR&Wq$pHr1qWrDDMdAl5G<JQ}bSbkK$7>5|QX@o~gdwKpBfl<g(2xuiyiZ$q8_vOI*$F!sp3P^}wm>hRDXQrt@hMI6LsV{1H*{L}?C!<J_~ZuFD`b2br^l0Xz2bH~qNB^QrA}@WG@~68_fohoS{Ur1Kdvzh_@srdAhQnIT&k4+3&>vC=&{X2>y9u&LwD!e+#VwUw@XhdNE47+rff}n`d%xu&(Lv}YAL4sV-h+;Xyy70F-lg`M$Na1S&QN0<pbG~m9h)?Hv=R;I*Vusp9W~Rau+v_g>Zf~Wi+sy)EYMM3(3E%Jx)@*GHp=DKmyWMXaECa)$ie>jAzPM$&&N8Z@!E^<@AX$Fd}j-8gAmojpgrztyhyhnn>q9X<CnHqbqF9FmIw!!_wc*BgHNIQT~~*c=DV*;Y`H(00Fr9iI!1DXS0>$;0}zLTM7@o!E-Pj6qtG|m0nP#V96RGi=uv<5yaY2ziq@5D=9<DscA<7Sb>@os0d)mf$4Pg2bRc0uXJ{niUZ)-t4TCeDe5eh#oTc_gf7%u<=L;NK#))hYVdy>JVt76A}W5p3f>DEM%c|m_ZiPqzgQP4h7K%SGoE5<Bo_c4(niFs6i*b;Vw$9TY7%|cL@UJ!LZXqBKS3>VOVG>pGJ!#klkt%ZW#|<U<c}5B0%U<S0wlA(-`PUe0mi}G;UBwmQWLXMjjnRVzEk$x;>AdaE+ST~(SFZQG856<sKc5!$C;;6$sx!reP>cV*Q@-}X*f>v=doBh6RB#AbI1^(d}fW<oURC45ghM-8$NMcnIX<_$H1MJbmBdX7+zh7Z3}>xwSw<!S($6}voTBs$`y06X!Tzdd*kFdyS>)^t-@GUNv)Fa&I~!m02++8^0M%gQ?5mog}g475zwUx1$`<8P6KUmlx83KDbRY#!U!>KSaeKK6DG~{2V?qN9Me&x=z02Wl`Ii*pxcC{Bz6QUz#OT3)sj+Q<?*BzHna6VPKbQFq(x-G`w5*~bGKdMlUC@Gxh@31R;><D$_RoFZ91Z)X(EYpUUghFLyg{uLejB#HB#H%RIHWMt(a|Mq6TH)(Fas)$7&yON%$)(K~JitO_JPoYF3fKKbc1K4V8(Q3!)E<k|Yqyc?ZN6kN)2*0*tB3v$tQY!QF}}pQR=9dgeJ^BD7^X{e;7}rSdaBH4T-+f6MDel9XMhza>a~fdks>v_&55!s2i0_d3x8e$^&Sa5stNq<WZpD~0jcDnJc>lLQ&=^hQyb2vTgV;5tz7O=sf!`Ep#9Hb&w1I+AaIwR4vIM7iSctK?~;wZRx|e)l}lw5EcgnVt5@HKNZP2&UYOb#Rp4Wjtn+5Mv@YU|Z=0BXft|W~+3a-k~hyt_~fGG6|=DIbj0<Wed)US@nk!2|(U~E8n{Na|kC*c~Zn?-!AjXy|7*wL=z^euQ|AeMy|nb>w%DIrR>jWyEQ8}L$GvG{4FmnVHNY|Z$Z{&A<WcC?FDP-%QS>t92!ft)qdT`5dCE~JXL0%q0I^XL}S>jJY@wqR*(>;>T5k{-zXz(7e}u3oUQrJeUX>oOnu;GD0|;fK|%hV6@<AOn%gpyn&tplhI*DD6%zT3!s1o1r?V_p+1K%qyA9M#7de&XyM{*AC#VORgDrdHy-%9!^@<XE?H>6|r`&y-nSyn~gs38_8!R_4@5c^>ZW93_HC(DJHj6S;`{pBcZhVH3HS>VW1`WhS-d#lOS^mvc1cFr&PAsGAosn}jJfaHhuP$8m2@TO_;5Lx!)>oEJjQR%BW)&Wg1Q>4rh->U>aPL-=pyEaM*84lIfPR=DUMoN|?|{)ijRaBox!YJE=Yf(zTc2Z+6)<iJnKIhhh}L3*2LY6-cCm`pWRPMe4oDIK$Yxao!IJ?w4NWFR29-m>x$_e`bl|8v=;|xy{#ldJ9*qxN*p#P5j!OuQeOkX4PL{N~>P5VHPN*cu$^;YQ-+b+(1lV;>KRDfzlk6(CbI5(A<P=C;UV5+UyVe|_?hoEsXn9{cB^>ann|FsT{F%|I6jbK$WdG)Ly!E`F`1OFN@a8on%<<hEER|n7jizjxDrj!PmOMMatuMgNvq^jbDaw-*<pTV^A)*Z8*CQ_)B>9tio!G^WPQsE_uAJ<&;2J~F5agm4-|$NP0ga0_q;ZC_Nfj9-Bdb=WWiIF-Sm-mSI|K?rh_Hs;j(DcEEokOCTxGZlWUlg%2g(WJw0bPgU_{~iX^Nze7?mVz?Q#H<XU4t~5%4Y<0R&iPUS<=1AP9Dy_6xD%y}uJ6F6&pLt24R%RCq-nAq3n%e`UayDqaRJ`LNtH%|MWXp9RdN7%T(98ce(S+)H6XOYZuD?P203lPFfJkp#lj_VNzQF%Ua6QB?BTKb$nHVSsoGfo=Ak10*7VWCMSOiyEs1*H!#Q()esqjTGb^e#dk1E@e76vAW|Fx|LPnr)C;ndkt^Ox9Dtw7U)>WXGuMlg`-t8e<c)>t*8coCZaw-W#6}Hh)za0v1E-Tovtm;EHBeMC+MKUN$Q$l(bdW|q1w_*0HxZ90i`o2t?qLU!&LD*6MV1V;UooKfM3Q#Z?KvIqj2|Pf~45_{}0Q74$f0X;``H5-NY?==*;({XAqCC?4O!^ycIxTt;O#+6SHVm)|rJgf}4E{ruo)}gdzqb{ESxuB7!q?wyLlC{BpYb^Et6EZq*h#D>FN!U|tm%q+>0icOe?#p*x%JKg;R^3C&O7Ij?0~@aBtsHCBdLZ=Io}oC%#)%&Q|*!7JY3i6&95Aw$9lFgWPhV`#KWDd90ro-yL+T+2u?VQwHf6qb3we3Q>KSAv?3f{%bzXQHt-0O$Jc?iGn{48vlmQQwE|u6du0X0UJ<8lteJT$9O}$_&?)bY&@+yXvaSCz_x~RpxwAU^vO<rk(zl9AJ<@I|BXTN8s89sQyRb2IgQhO$w^(zz_Lph}g4v@X_DYl_E{2vmG7;s@V{cZ*qZgw}hqXobp6q(u#vHJg30|hs(pzIAy%5g;FR_*)$`Oe62gLEK;v(&7eDZ6OfCR4@VcQ>+G`v!*69=KA>}{w(BYg%ojyobM`antna>qM+-8r$Y4sl*y8=cHdq36aL{QfXqQ!ni~93rysE+CwvO|Q3}>D1k=1oB6Ftx{g7ugd&iJxk`c^9WyV62MyVT(A!B_tpK4253{vD{gG%zc!+?paw@0e(NNE#a{;K>1wgHmYa<z~lbnk+_O57DyWXng;j{z!~$TNBCF)zb3m^<P;YEOQbZ21SgMcUaz&IIh!+V23@5#gNu@y?Oou>!vrHuT==vpn5@BYurIPjksbiI~>^vA0Zw9E08={CbMoY+HO=PP?3l^sZ!Hn5-vx;#ys&%rupTQ*o+FP;ZL`2*$OSaLPuFnaSMc{LzhguNE>duBnYZW@u#C_*qItls=>LA^J=f(kBZe(TOp{Za`-UW4l%#e;4tO<lWAIrn1HF0#qj@Ji~Y}i4e1(UavvM_!ZmrgCAVG%(Yf>kt-ESLexH09U&S}?V++YQ%<3SeFOw@#M+TyEl@L6|RjrwE7lg|#&#CV<_d$0fFopL1IHkLI)u4&-wW)ax-m&!#(*m4haaMSDnQLFBTfdcu4=5ynon6gC<;MwyuqAfoDmXHPvL7&tMVsHVy%HbP$rZ;s8r<c;5uRI`HPDPCT(~#Zc0e*G5xWOGj1GXoqFfD&Wt$6&Cl<1BStXuK$DobMT%kl*h60>G8(FUA%$$MdZK^nriVB@0gPK|Ji7Fi0w(Qp!zCq-^XmecgV`!roWVftni!Ye<XbThuNecd>VS?fO<9;(DI2rQ1i-rSC|AkfDf?XKl)FytwN`WcSwVT3$b?tX+{>?{)O$HC`3j8{<79c^e*10Pc2VUG#cxh$E&G5g|Ou}6(>##fTw*@u}o#XG~DJ5nxPiHzzKuAW8q3Nyb&3(beKL(KW5(>|P)d)P+1eAmj0vXfvnk_e`|DN>lmWyKn?9mG6ptUw%WLPZ*LdawXzcfTAHTf3m9ZXn-Ez0M^DZ)Ir5hb%37`fG7XRI&J_^;xH;r9{fxRG1Ily<;5RfGw!9Ij*+dYT!`{_>F@{>vDR@s0Y@wvP##J9_9)15J+?E*cU3x474j@2H-8qe^T0?@ifO*6)E>JW~4vy*SrI^NXfqY`pb4Pcu9AmL9XjjRR~|ljMn|c)G)*@)P`LpA8-YGON2Y1eim4$*W8dh3h89x+Xq&!9GUl{X)D83lcbhZ9Xd~!W!%vya0qe=Sx9G9z)%PtY&>Vp1c8$**fJ!jRhX5!L=cXrHF2j7j5=Kn8g$H(?f+A2dJuVdoCE*wT&Ng2lW<gx%{qj)GaO%&ve*)kHJwom&u(413%p^qlDxS3TB6(*K*G$eQ@+Cd6{jjGS+ojMf%qBcfPMQH7&xZR*nEDxO_eDxzwQ*uVXO{*v$lX3zKNAhl!+0utZLly4&)K6Q2Ju_WX(t#cFZUiBPooX@A$~x!LA;J|TWhW^caPhBQ`1V}5`>9N}?T&PjR_7b+i7h~Xt{(n5R%Jn4S1!-Cam8D<i{7G?Bk!s(+b;6laKv~2mG5Ms1x##IXpKH&S!?k%;PdNm!hpGhdE9BOz8oKV2?Zm8X`6Drw<@&i=jRU)G+zp>3mo$e)Di&oM==6Cr;3$Unb(F&<lMLIwyzl${jG4rd;piWLA0LXOn<tOAUIKxfIpv6Pa>ylz2G)rNg<Gi@JTs(09n`<=eplkTtRoo4&?m~K9XiRS?G;!l;B1lG<#+RN%l9<9+gu~g5c=<n%D~?vA0A8*7-gai|F2voZx9EOmp!3Sx|2V$wMTq*R;S1$SBkgHM3}Iw0w6$rwc9WEnuB$r1(C}c)P*!8@9>#F9t}Z^f45YXcIIi;XMFT#)`(+rU#<L3!_PyEuhI5SELkecE4E|~$UKiIM&1O43owT0~3QmB8Z^1#uq*Zx+9Z|~EHZzE03b#64xZdVr>|f{L+ah}P?TWA9c@YkTNRXS(DL@9PoujU=2mDFlREEE@62`uXRhFJC2V}st7Co-nf^uwq^O`U4%9vR>$!SRx>$sDTZ0?9PJChSK-}j$&L6CwOPG1g$*@aJkJbeZ|13D1`5((gbN7-BtuPyOc8*jbTex0sYLKp=A)sle6fFAh8Cq(be2(}#3QRo$y{%S!gNUX-}>-V&yU5&)Tx*TnsVyo=2dIb;8U@DiS(I11j6tMOuIjp+PG?MUFm8+Oh1b^n;SlT4tx$=BBT;Ex+<@UNxkYrLbgla-3@7)VtFiXCkDRWXNv9Sp=)!FG_Q&g+63b-)asrMmw2J>2$E3UaBC5})WV>L(fBTd4Wn%Axw06H$a93(#<Ixs8)_u`7ui@?!EX-xo5=GRC@$dEVJE-BFoQpWO;w4i#xQ>p;`efal~VizK#u*YsEHCAj2CTt{dk>?OO&5Nx4y%)r&f5U)fGdm`Fq9hQ=#8eBhvm|E03!B;8!-v#oZJ2>;AyWQ|g-#0x1j|FM{;&m&_Piz9YF``ExA#>*^7K9sYLlHxhFZ6`aP2qdN0*q2!fVoMT!H#nB2ZVTgxM|DQ!g?T12iK@NKaim+}=ft^ZnFCCKzJT3MChpZunE$pcLz$<E`vdrROVjZ@7%jnq*<Z$i$;g1pSi5&p{1L)Om))c#{!Gfd@sFydIU)HX!Uxr-X)}eCTwMjMAtQ-NwP+d;$DHO<#o}r1k;BxW)AK;=zdTtW8-k5<4~-@xm<~r1m$7$*CSN_pCD&<;XJE6CE6hi#aDa7vM1rev^$8d_J-uOH!!NjPeqdM>&IUZFF{FtJ3HzzyU7~Og?EmxUXQNeFuvXulX^Qm+K65{d3{oI-O-i$Wtqa;9g%Jq#TIiCc*zhe^D}=@o#aG%j&=fl(NX`hh@+TJQfE`j4d;)?p8b)o7^ck=SD}hneJ#ZAh6bVNGSC79aA6!6$W{7Ll#?ElL0WxruGNW(S^5i3o#<~bwPlNLWJIEM2*m#K$|`Wxo``)MVp4FK@qrHeLa+T5YDHrYsbI^E1`$xS>?%aGAFkqB-w^ulW&Z`&lkFoshY3`qidH3v>P0hf-lMQ5~A8P>?4E-p011M43Tc4%RBAo=mTU3eWyXWUgg*Y`9sO01z)h@1gIh3?0jP29N;HT47QhAn*dtB{%8{p7sEo#6L|v&)XN;mIsI5Vl^=vi`_2{WJR%G@m@4!zP1GlWbGg#@>4&}9=_RJX?iXv3?{HEs#xUmH7IX@FpPnT*<I6A%MS*+7w2d_n@Knjy<(0Iq0+kPC-plGLP)-3nVT*Dti*K~feyLh>mAa<BUfu$dJ*!y?owrRDfszLA+9*c=^wHndDMQzxCWfo1T?#8-+?|@~9yV1re*n;?FV2C|*IF)0?!hf)S1Exc5F}55PWE>|&mv?xSzaKKzv7inkq?>CnoFZZl&8a^2`p)&=(z>N9>xT{n8Dv5HAl$IN{3Aqdg3jx6UcO`=nRY?=4yl!fvg@NI~OxAurESR9gB&BtUBWQpbIg&iTxf@BcA2xkk^l8@faxHg=@oJ{H=x;2KG*Z)jB{Qp(=tf^iXQm_raccQysvKh&c!qFkf}WWi*7z%TxnVS(VV8=#XeSMw|9`g2L3jY*ue-jlA{Ng!O+esx7wji$ewdJodesN0mc2tz4-TSkMz@XwU<5(CR9MHeYhPzJ?0EQg%^Bx%xW=EKvR;W$UsCrDN}lxK6Ttr0-Fk&S!sd9&nLi(Urgto}{zdqp<UJEJR4t-UIKRqZ0fA)I}H6M*S_W6HK746Ysq}by%{e;)$6?=!=WIf^Dxr*`jf7u|I!3x+`WUa-Nj#z%GNX;pMs&F15vNi!0MVfCJE0kWzcCLMDTyypmpf?1CS545TrnE^Wv8`g-y#Kpn@y(uC7!TwDy;MJ`*O#7sgTpdIEB7|OIikAO+(YA3xk0OX0LCs+-(6V$sQO-w>#FW`LP6a68i65>%tu%qZRW0(d5X~`(*kuI$S;g*8TMz4T+L1tt-k1?ytp8f?zP6{1|A~Fo&hzUKinp4jN#sgMSmZ&QYd^HSmn@9hze8w|{GdJ4aMIDrB*f&q3P5i{6shN+PV!n0mXt$RtPfRDu4PKU}F2y6AR4%v4R6||h02jSw5GrkKeC>}&A^IM(6lo!9vVd{k#}VU5mcc>EmNJH5|K^{%F?+94vTm7M2rwSFUBDv6E2p`&GY_vtuoE$BkEJK%rmzj6Basf_?j?K~gtmV1q>6e;vN}4W3!eu}UH)GEl(JdixSPXp&>saxSji3KfDgGLVPGaYxFNZ6uNSE?=|a%nrekq~b_tlinYY^$zYG0Z*oe*AJ|I!M>ogL}(%Da#jc61@mxYE2V+l2%TA4RZa!Uj$hgJaUsyOrLz>k;Lni7%;oKe=6t91X%+8<L)15ko(yT$<1h{zZSS$A1+c4$U;Zz^X*wPi~IGs(>qu+)>`8HzJ^|52fjEvItuL>X0dfX;167GA!g7ReQ!P(wF7Eg3h%KP?Ke;)SLO8i>0++-O4rY9|PbJn!i9If^#~bALJy32NT?NZ*q!b+O$O#Fb5e!A%x|Wg2j@RsQ!evx*wSF&d*Mbi;l;xh-~I71V>)r8N}fnY#q=aeNX)gp@ZwsWOi_3~m1We^0>v(bGOAJol$Ua#^F7s3BDf$&WF)6)Tg#0`^&sWm$-SWlJHI%ln>AGEER1#lWI>Tq!9h(t6i@7ZO#rz`@qD6a#G<k?2lRutj^nMs13_S#+*!mUNXlghB~WSwt#VCa@sW!^dpL^gcn66ha}%rcam#G5A{513OyC-i~Q~gZlt^SrC}l$v4vMK%`H#B{)x5_SLjl17W)za9J+X?c;azz1Dnl$E3wn<>J8PD(x0gl?aHUnF-TX>Nqlx#dh19Ya--?LgI7_3X<1wCd%D+iK87kR6CO}lg7y`i61zwe(wh)kXBS0*2Z^{4w_W_B=l2f4lvUmoazi73Dn#Kh+$P3N{-yVYuqqYMVhe+V;FcL$uL?^v#@fS1|F#-Zt~odhrZVtxoAk0J>e&A2SuKaiYGk)m?S_V3yJeyQEM-NllT-y^8g~pTB3iHNK7pCr`l8UYf{T=g3gB)DOF|K{Zk`gM;a{jy<w_;Ddc`3gx*{SRj;j@9}2e_Frg(P0$_zd({U0Bpw#R1ujM<1dO+@BG`+kfFw#Lht};AN6k(r-_+w{Ja=k=TQtE`F0^0n3n!yTa>MI@%Z&O>(u|i#vwVOLsC-sHmY8=OFW$x{}4n)=93{?Zr5ei2qLr*p0vo^ZV29=H~5V(;jK{r49m~BuhOChU5y4EfP*{x59k0KEb0kSgD?meM-Tuv1e^Lg{9P$0Hdf%ip0f1A{2sbHv_A*doVTY2O$)tp`*$_ZE2%4Gz+=FpXWR1G{xSSuO=4{p&|hw}+1taQHt;Z9m!rp+KPP~IrY9pnt$KeN?S#_f++JMSdJoW~?-F&jZw%;}%BI@C+s*!K8xG(q!CpSx#F8OSyvfdWsIIe(1bN6eXlUHhcZrFp5@3Lwwj(0h`5QIl>L2&avO{X{<v2d|S;A5{oWmY&t(DV?#YT`yr_deB;Z4S|_X$>(2}rC`WF!Z^s(@iS)RS}_;**A%K9jq`--z~GrNg+x0n5M!|CkqTBw>AI3?JD2Sfh@O5=BuxRQlLc$z05sUJOZaFRjW#DgaB(CT=-^Lu$g=nQJAThIAD;Rw+{3cxC*BwFNoF4hGodxewy&^r7xlSSna%3l61-MKp8z3j!h?jMaClblaoPjg81?0NA1i_Z@m%K&UwO`#<t(TtDz|%$7OQ3O5SpEM!0h2q)}L(32@QN91{v+YXWA2aW;$GkE4sk5b`AXtOYwufaxy(2G@iDE$!)A35i5SiAdV6174-H}NmcR9=@W6bD=d(!M}Cu?KsNzhly;@@+QGR$39xN)u!+5Kiti@NBW1^n(~Si0$>TaV5$N7xG@U%h$)~4KOec(QSnfxYrjF9IcTmzh{#I0J(%~DE8j?z5O}vtE$7`UpC5jCLrYR&HAP`|mQYznJ6XFWKwq)gp+?#pNms+T^*&nhNG~W@IMcE_(Bhv(JoyZ$deb+bc1OYZ*CtCC(N`<Zhi_Epfm1XUO8AYYInoH|eiOA1Uy*0XIup-dJaOA89P%wOTNGze@N$F6w{kWb1f@4xQ-3(pNU^RdXQ9QC&@T6m-8xsX4(OT{QeF%KHp(FnHZYsgtGbg%`j({XQaoN|F{J-|KE&7D-3{~=9>R3KzoNSA<7BPHks!?^<a<o|;`Ttb^2m4?9|2@sW&~dz4qAN|IxDG_2DWk8#!QI)5iih{wAvLG>=Ej&A-QfU+K-Jo8xE8WoAiW1AEk|}lEu<QYJVY_QZyE>|;j2YnLQ_B{sKj4K>E2OH>^rM)v{RH9zMNKuoof7lDH+#&f~|p^APCO~NyJ9-6(}YxlbG`aS#mhtSuyi!pee!BxC1x!kA-^(8@ErfTSo>}?@||Y<QkyQ%^6Ci<L0S;6Ef|oC&(K+9$g266GQ}Hk^UxtRng-W63UQ^(6+m|{~V|M)?n6oi3ZDq9x&UBwM_m1y}nze{h1*vFXhDSw>+bhZ2#-ogZrh9yMTD`<R>x>1}$POb)*Nu6`{hQ*?J531$q3UBks$n>cH`g{cuFR|3V7su$44!C&p}FY9iYiTSZ}lj9F8MP!9?ZH}O)wb!|unUEFtdF4|1ugy=AXEbkyr5z_is3;Epo_?Hi9J70EbWOPIF7XV?;0s(;n^G_Y%d6t#aCmTkfGScns=CGcOy`hqBuYdSRHG25^lH7Hx@MpyPSuukVn^W%qnt)byI}Zm3RQUfm>#9!;P*)B9!h<Sixye{%N+qb_s4R)r(<DwKs(YM$Zlh7+xSeY-M&Af=e*<)))yB*{_M994>@%$jDupzvdLMa~>Kpcp0F&=KW|MNoi;|7F1|~QcovIJYQBvJprNY)sXeh^-3?mZIw779B_fs#0pg}i5p%|H2z3zyEA4Hg+Z6*KDgn!xWB%gJJNHlwP=WC_K{*R|7wNn5f%K<+k@MBgrU{c7&C_g({oI3#v87?kC$_zRo2Ti+Y)U@AcpiOFK0A!1_2oSe|mNO7A!|qYCepBJYz`5SI%8L4?d{!a>4TCMd^q=oMB+4vHlaw&+CkSXj21aPOaN7)mFbW?U$L=m%SPByGJYDviozGXC7R9s$q)YQ0tEO;K<Qydng?#9ipM{`qRWb*C$?j&X-|xKwiz(J)_;<TUdZO&S4Czgcssu?CtLdSzfCX-<qWan%Fl@e!F!10cSR>HCx-v#V%1>f_Sp~Ulu7pJnAMf3F&WO}2UdoA)0yzah&7Ey;t5#FXxT&)BKMD^0tK68Ibb7g1{NvW*RfTZ1cdKgt4lBrU-EZ3<HOXA#`4>8#o^@K^P5%grzkJxT{CC|_Wqz)15+6UKxdkWgIXM}N*X>D)uI4YmI``iI9>5ZxHI+@!1*aNXVhkE_z9bu>QI9!FEegw#r<Y!&F7w2TW@)lSO8_aZfUW+^$17JiVG8d}<<Av@kqY<3F6!)>hpzL65%IcET(=z3w>f3zAnHO#>yG<?QbgHe9vab@-9_u*DE36Mq^>o5dUDUvyZ(fBQ0_@<OId<MVbR&vYP-dJLd9;0e*7Z287c2&2{MMOdkBJm2Pi>ZZy)F!y&H;VRcD#)YI3#%=xS6G=ER5*VA1sg0+nS5tB=><fJ?-K%i4BGK}P0)I~@Ubu}3)H#-G1hFa{8$0l*N+K{u1A{+J;{;QFeQTdotyU9YGZ96U_{=h;=`DPb>BBmw#us&k0evyw{mMZITow<%v0d|~Gd*;BM99Y|V9DLUkgu@8Ih7Cl27*uM1`TXrM@Z~`xBFf-dP=`a(hdsw(FGxqs`UrHV8`w6;XYCP1F54YpI!S<!B6y(^SgA`=o4ET}#TLBTk{Or-Q!6Mhvx$lBTLKh^FFtkfMqr&QkrB}=jrad>fDi&a6gru9%k@_XG2)WP8_Lh$^_)Du)I?I<1cN;U(PKfU^QJ)<)0p5bi34JsGg7S^9Qo_o2BvGm%CS{x6KU0%xcrv46Gh8^rXMQHVOtsUP2ey$K_$sl&9((lu3IPHg82mEEHv@%W9j4&P1oGQ!hQ2iJ&hMw08Z=s_Ive%C{{5aBVnpE79+TA{uobX^T<SB1z=~3^%Gkj=ALbtyN73ZVh@)D-S5+J_;ocA@4+Uv6X%?$z&}VvRpz~?MpSBBt!$7?r;9B9vh7?wT!eF*mi7Jla8qPlsjUDB^U?W{wsg+#R<)J=8hna58%vkS_F=9ANAX?~Khf*b^T5w29f09QAv2yAem3uK7%HZ5<iXn5ga^yXhLHNn6eU-te{#RY3On^RU9s;$&>+|~md5Y}A;8lCOYlEvG9^dWZRlMqpCC_1(!b8wBvadr%v*>TJD$ioYsLy}X?!3B^zAce6bgi1IAI1(HK=QWajr0Dt_+$ALe?e0y>5Ld9EKbLX$?@%3g>EqN`K&x97}EUO3Vmkd`2`CZICFem!1d6~4LWPi_{DCwtA8RxTQ1Wwm&RFEM#U?+?Qs?~E>>YBJkcIr#=)N6=H|IbkJn;CA-EH{rP=22xa5}i?}a#%TScAis$81_SC%K}b?a;+HoTX1jnFLhZQya_!0T(iD%L3V!fTA)I=maC1z=eg8{u0tbal~2<g$2veHyvah*Vq%G_DFIIVQ0jN_o%nOsupse?OQ5mG4As$;x{H5?=1Qe1%!<+qw)qN@JD^g)gj}FiDVktiLbNriS)$)^OJ#3^nMeRKE=5Se@0z_oW-465x>ltB!X~ih1`8;=Y+jC!b44!2S3#eY;Llf|_2Ino<POsilybjWKa3WxAa24ZQ&-?#a^dBKlPJEuf!qJ1V(q_&)(2AnnnsrkW*7@NN9?Sc`2CzQ0qGt1Eu7nBVKzRR$dsAGl#Dg}N?Oz_2D4CtBYTx@B8U(lN*9Pv5uGF^hZ`jA>Re-I0y2CdpjT%8GJcrV)Q28-8`hW8w2<Re9G~Jblu0_e3HIug6&h!wi&MaE;mM4t>6$=0i<8jLd-7yn8d53yR<c3;;=WsIHHx$+4&6xdr)F4WD#^3E#72gq}dfw5dWBW1Fe2RX`XJOPx^L&ghkJ!0-(w-|FX!2#`A79-$>JDFyGnV&n74ywLksn_1AuSB@6+i-c$}gln`&Pkb44SEvv4<zjn<mE&P#*!4nNo%!I2FFAp61Nh;YMn-T+eqMV8R~-=r%3c<uEnN+dH3g@8V%-tRvCZXVzltk`BtipXI+A#u#C!syEVBb+{lCQ<!tvi|lLwb0*}Q_mJ&mtd2!(@Ni5S8=6%se!oU6(8nGcs{*p$#{yq91ni1}6~8P<o#2~pwFaFp+l^y~%++aKk60uoD4W8(9M&^C;Yg-;Pl(=N|sgm5m$dzSTcT)t(&41JM#f*DN_x~b86<FM7=hy2+U)~lZq4S3vvP;DIB%ox-qAg~})StIp-==D#L{}OQ~8?uL?9ZIDUq@tUUoIstz^6eC8s)FWHgoGd(x8R661O{X+-#wR5Av$w8S@m}LU@U_1Fu59h$Y7kv1<un*=x-NygO0CV&l!8%2`oRr5a-s4_ku0wIv;}HN{R&?F;npl1&70<1@xLEKtxMl2OROkHn#y5IfPJG_6Ti`pRi{pnd3YG8_FqbTTgoZBxVb6PR0s2hg%eEV#9B~$qZkE%VAVPPe57WWoF2?h%pe}!K}ESDpeNh^`{aR($V)3Urnu-#AUd2EAYaiVevN05NMnzUEyC5Vvsm=q**t4RN@7mHTjTeFOsA`&?Ez*gWa8#hx_4>sgZBwihg|alvk$<#_wCyifwy3JatHwGlG;tcWn{){hfa!Vhm5pXy3L=0Z1zOC;zYX4%{eh0#^mf(7fd@6=N*_LG($hp@L|-KTL`r=og-=BiO4P#nh9tCD9uEcqwfb#x`OzV=s?t=%q|(qTq$M9?MdJyQzEUKOMv5)gAO8j9k<&cj$?4t)|q=KWnE4DPK61i9_F*1k6a#UoMEReFX7iL)ak>S7O-d3<G<TrKu@PeTx9K_Pu4Z!?Yiqn0OT*T=RniUWM9HWs_P<+<p-x*70x?(^_KW+oond7`@)}nx$1b&0G?-!n#icPwfFWOX<mLF|jAGUlIBFUlgxa7QN9ahbn73B|#9dPt1o?X6P}r4T>*3_qGL*kFVa5KxyeCuYU#Q0rH<Nkq42}K<xqA%Mb4?P`&vG?msdN@&+kB01eUnf%E@{z(gZA4P)Q+(#Jt99}Mw<uI})V*kLE$Av+-i^Ryp#PG0O-3I~tk{~Q>4EAm&uH;iThi9@a;Mxc1hJKS?`J64!RNq;41gT`_CPYU5$x)u4!j#}wOVO1coO_t>~Sd>=H&~fUB)1L+}be$uJ6w$51&GPS&_;qbXHmd?h>nhY|rwZbR(-Lo?s0%I>rVSw>3sq&Ro6kNa9WHcYMlRHKbD^FZ(l(w8jl$9<<Ft3T2EN?>&XYqS056#U>?t=n$G6HA`1%nduP&@9&?Oq!X;;4nNPQRg98H0~OT<0>fJG@E|II_@q7%+7LU$=pi@@TP5$GAa4<Bn{1m29om<3+=qd7Vvh%hN^qk%JZJhrU8@LpOk^EdF1JS>!>ILV5iu0;|Xhj4sD#&fQPpqq#EE?=SAC(?6w6UzYptK?0nu&P1?1-2eaHE?N7H2H1R=Mw@qTt^Reb!8`R(E?$geFjcIW?Q9F7AmF{aE6k&dV@Jb+0UX9bd{x=tv)7)&-aa6+#zmOI*@$W$<lUg7337#J28nItlJYOj4-Zz>slM(+lW|aJ}E|iRcPvF=#`M`YV$Ab{3-%Nf5K8PT<DdwfUE+tn0SI?^rE~2fGay^ErvQyz#*kum2u0~8f`Cl-|J-)*s<a8T~%tn*E`@}P*J0{!j?$<1)X30#w;DonTJ6GVRY+Syuz76DVYb*y?N(8=ss<Bn<+l^LZxi?1xB^uS^N_h@J4G#J)<8o5Kzc72Xz8XNx4{YP{PQR3(hIW)%t1f9*%Qxm=YswFL>=QL6%NN+x`&IcXpIWAC$J@K~+}B&6~qCkGYkPS_&m%jKn)t@4B4B)2|C&`L4E-Uxo0;8<R4CY3qb|15Ri%-W@E`=yaW{5epJ4S%VQ{QvgWx4Z2u0;U@i5+C4D!+YyEt^Nrhsc|Pn(wWYEd!LE5QA7DooQ<&t<GqXPbK?e_CUC3uu84(P%@|s9@P$CL3AZM;<D~V5azR%rNx(De78CIx_QRsh0d;ZPdf}${0#GVI-OBJ3xA0rEp&4}xRFc~-A`os8jxsnIavS!^0W3bT^!salJvmv4P15zf-knjN@q#zpm+=$MHq@<M^H<6e~j_~QQpV`3KtT;B3pB_zglG*ezG6?EG(*bXqn0gJ7V|<vCVSuuJiLo)U=5a<D`_9L!BU&eR8`u9nSo_lPE!27cm3TioWBgX}Sc719v)F(JI~-<%LZv9GqxGpIl|UOIkS8hNtXjb7;E{D(xqjKqO|wQH_ql1ym^x&%x;A2UAg?6|l4k-QBy0_OaZn&KN%%g0BX~6pMYF!?gH7Qcw1|>nxNq&OP?53K(+|CJehyVyL+uSb<s`7$K`BE6SP)6ehy?~O!pHg!hy;@{9B^|iSls;;6xZ(i$^JH#a~376*OtETfDKY4w#Ob{ur{LE=&gj+5-cMOS;->FXSHH$@CDjq3ow#57Vc9;Oqn*2F!fhC6m*7~iFBLv*B$VK2a#H6XD4i_((zo-u{nTgQd}In+qRMq{s;LUq`n7hMc~$`%fZ)y_7f2)Qg~R3)~;^oHgmMeEgpgPU6Dc8!7~@EMi|fI4|j1sJ>sLIrxIAt=dLxc*qXno-r^I>tQf<5Q1@Eh9}xL`JJv|}7bIzF+QEmTxDGqnYaHJ`i>*Cxo<Fm_b7w^JU=U4)u_$yiRmP_9m}YUc2l+HfmKcp1@|hEjnz(x|kRVqHOj-<4(|S_lf(g>jCl$HQHmtD<sBN05?Vg<X`=#e&4vPa5PAa>FF27b~p6y$yuot+H`1lP-cvqWBDF6CF9j+xb=%P!e?sY=hvW~^6Dri@pOayj!V%|dprm-~B+I7QoJ2R^z&yz*~ZMt*xpPe&_O<L5BLQ`xx&+ZVQo-qk3n+p|GKC#&K{7r7ADhSBLbED?2V1(dcx^U}1co2yOokRm&2=d-b*h_5bqU8zK$0?U(iE?+W5{_V!KGTofhPuAH%XxOAq%w^$aZCwGD-pHJbP0Bo82%*Hyj_hADcrnJ%$aQ7nG4dB2$jcoV&|z?bJK-~d0tj{tqi2LzbT;dFR_qMOX3j`#XOi~!>&@Xu(&n#pp#b75i2?ELxfkuI?F8|3pv`mHeme`|BX+|;r$k+G%wbFH@Tbe4Dg=e!P>*C7SLi6QM3~U4q7E*0BUeWqQTtW%R<*$PDiy71Uk47afx6=@fk6M5_q~hVXzKcMr7MyP`b~MW}*|#|5KtTGXcyD6N9HP+kC-I<i>l**ovW{xg9fyhZk!aowLLu;hPN%6r&h`65B+k!!s)EmdxGB>FxcpL1?{<Eji)sykAB%P((eZiUYQvAF<84cSa$553?|IG?i13#r)bQv<uH&_-b`gZ}Vj?ucRdu!yk)(EBuM!(9k^1;HqLqQqL&2Sxkv+A{nS;>|B6mi(=}1puY>8-K)1(q0X5&^Ysuua-hNXk}6ZAwH+@O8M||Ek=ctkFz)qOEiy?$GfCA8^mfN^)o}o$^o49MJd%k&9>&u=!_H$JJ;>9hMK0a?H`3B-Vv#ib;SUd^v_mVmUUoCfY3QfOx&WX&5_i&2x1zcf{+Nj1Wmzqw!Ml=tK%$dq`!qEIBa}eaZ1b#oCwC73=Qbf(66FOKlJKE2ImDMQj&Iwr%~{3B4>H!d*-NS>DVY8)NhG*v=9=zSo3s*=nUbMkeeK_iZ8s)Je4Hz@8jrtO5k$?j?qi%ksaXL_YQ;Ld1<evSMa*g`R}NenERI9nvtoq3Tr7QJ>r^D!k#0W<)|_mz*=d~WZz3Pc-f(xQxhq<2<u`(pg{NxYH<Qw>Z-z_K)r&e4>5L8};hUodqH2l>5{ZN*6V7E_;E&+miUQnd1R?@vrt)f}SP;VX^uGi}hG-z-HUrSgE{kl<LTvZ$!AxjCgUHwK5k<$139)$~5%?x42-b@Q{vVg#$Nu3a;V{V$Lxzr6ZcRx1KW{0YZ*|%M_G2o;KftwFBB!;~cSi_vy%`hFYgvtRXQ*>W;fbV;>s14J^!(V<M1dO7^o@u1j){P|XQyq5DSK8p=sGsZc7=UdY43P?P>VqubWY)RSTNih%40E_>o^-9K&AZA5Yui4T@tc9b+nxoD|BuF?8}xSf^r`5p!qrjDc&P#E8vE|hFGAYUcpxN=bcRV&x<|?5AeiYLB_~n4h1)xTo$_?UwGW>y8iIeuDNM*H#upik0!#L+<)MAcXWca^S6n^HQ95}PGHMI0;Pu~Tg@aHrsmDFb{1KJA-%Yc28pK)9)Ta*{ZWM_Ujp<f-`3WJ;6ZXug5<3GtkAbt<@YlW61nvTdSyWvb9x#6;lDbh{Y7Wm_)S~_H&!Y<1BA~e*^OBubO}qz{<M{RI<f%=z`mUu`RfP5bKo8L27Ko6{@6$r0<u?IDz_>$9%}5WzX<{K%R60DU91dgt(5w}2wzc$&VfC$OtuXo<#7yAs@dkGsHHw`>v5`30<wzM!_xxX0-P$bF>?Q^P&(vVkaRN#dF#g|mo2Bna99<NPYRJ>rZ9d9Le2&Z4*A;2&{I{$wQ&Ba0k-3{84r9^ICQU3aF{iB@_#{XXaJi?7=k$W3kY>#FvBDo_vNcMqs3AEM_Gtg*_B^mq2k-?b>&cid$X*+@W@A*tb3N-<3}_$Mq~vVq}Va1Xt<^1pW=OkFfTjvof<ojvzcb}p~Hjo(y-HpU=CYF`TH47Plz-aCy(2bII-m~gG7lJ17Q9)U(+L^w$kZLAe}JQM7J0Wcx?Knli)XJ`>SmR-_^+rE@^rL&=Ij{*Gw#LuY4M3)b(JHyQ}?7WSEBnJkW-V{y}eH@~|Rfx6D1d1C3F)VTL{pN(!7bAG-0SX<LAap5+3}UCZ<A)U3oA8|xP^JRnmOS@KK7=7dE%;<s3l&f8~A4<nb<iH8yk<CD_cg~F2Ch>{T~oD}WGwqHN~UiN~wRX=c7t?xvk#W5z44sJc0UcM6pYK;9G!l_^eYe?T!267AQ7!h8ZL?L`~y`((To~52!(Rv4#4%i~I*gSOfah00!`hyS;Mge9?IjZ3I`meJ-r2|!A{$_p);JO_9R*2fvkaqc_Vfk3nZ)#B;6|Bm^vS;oroTwbLGbqRhp<B3KFo-xi-?h7awbuwEY~wIEWr05D`b6Eh4uUw^F5ntWwOtlN%?l+6(5DW)9#MSyJQGR$x-jAlDw5QNQpbmy<*j-3`|_$d^eylcrJdcYIe?uM6ao8jJ`V6)Z%@a|Mv1)QR`TQVz7`-#6H~Ud%DRX<YU*At5CR@eT5Qk<B`f!&0jvE9=_cemf?$D)#_ptO(%=bH1w6u{@u)ew&Kbr>OK6pSxRuB1>UZgfz9XisPolipCtt;YspeP)Z%s-e(x-!3Sses_Fd4~ihvG*Rm92mF2Rxw9pG5}&(tF5Jr8Pr$HdRUnGB&8RX=2aL%t;7*OrgLd8|SUq{Ei6)Bx-29fmWQ%vWP4YNg<h!QGux>3u_T=Q%1+}jbTxF*aa7pdc%nsy32`2<^}Y%On1v&GdnSEb3)s=-bN@kAc8><i%(GWl%Bt~l?+_~xS>32l}9tTl(u29hv^hjmt9RWDkxIZpT405nCdyL7X?)vRfznz1Rke&1&f0hgg-FwKiR$0(|2X1Rlm0*PpX7ID*kXIHA66ZSh{R@s`*|#GW?Tw3|4v=u;5(%%|<^PL&O%P42ri{LA7{k7O!b>8yB&i+2b(UFyZu*!vbTsFw%-Wy<2|OlAt5nON@A6=Mx`ymV3_m+HnU{?yN10q0!1|6*>k>-(7zLo={TF{(deZS#A~lqVWn+P0>g2K%>gi6uoHx-xTW|!UNIdA57;eXG@s~*HSQL7c+@rsSwgZCk)edYh^W>$mc!Bj;6LU(XV^R0~r@!I-31wbu`0%WVPnfH<JiNH9%)Y$Hoo`;u8wjA$t;ShL4l99S&&*mE@29giGc%v?4%Kh%16lfUh-yYTPh_fOUQk`r2v|j4;hoL~8=>Y_{T-y@mP}R9X{Ym%<RKQxwMW2}es2+gB5HaP?jSE=kGF)e_8BQt>>BSL6M1fo{v&FrRYR9(=8CSFuwkVFOdVyrZL~zTndIa1py}YZ-c!SJGok3|i2DFlOMHRO)Yb8%QuvPjK91>b)}=18pF2VA6YG8Edy)gQ+?r(onhg07JzVTegyW<m+`-!G0U)ui6twRf*ktBI(HbkPN9y{F7$|plXB~qK59_+^lfSQ7R8;y%)8`c3QREKNmL(SjCU4D70(bPJ8ox8)4oE3vV&3@dg{~qGev2#6X&}QJ>~deT!>y!-P5dp9h0X!0@nnp)2^LG>$uW$P~c(#W=XeP>-ta>o|?U<BG9Tf0rsZFE0+uCe^!sb&w4>O^dHg>0N)hJ);|An28xLs|8-_pv+N;K93fKM$@JH=2_W;He|qYQw5RJ)@h4H5i<dRnA>P<*%7w2YaHl#|K4bjLMS|c%QaHQKeV15JMzP7CCd>4g$c(Euk9bO$!B?59YXm@%eAV8c)0A)*goGb0^it(@^At3I??5)I!4ywoQ@K}OVI<MVV22dbF@g~u0_f6_6rP5SJWHm&?QP-WH<9RNGEqFS5STlh|F6;K*#(LXtE#8Mw8W{muoA+*eOD}Fl{$>fBw9B6bh9$Lm`Ig%SFMO0>i*RuWWIta~3RWQV(;I^qHy=^8vE+FgICcR?xO`d?YvRJAHWSVqL8HX9)2y7+qL%KIttBTGI8J#*cljWg)I-okLE3Hy^gu9%cJPYXe9ZJQ~5RyEq2(=-GxOZCnikBZS-2_2eFZ*WDM!0$gQ!7-*?s#IV2`r3*xuGgRASfS82{OI+2^k*VtR>?mhLV3b|Ichx^^x_+1tA8Vowa0(9vP#qsl@mySN@_^R<u)nVRD83m3tX6<n#xaikM4iC#B(bA58nb<)$VBX0S3l3IFy(gV#O*T%6~86aMD0i84fF3a1wH&*+(_=9b>Q{e!hfhkG72L$2@EwUUu8c!xWe97yaUM$7;ab2W*W(zcQ3(j$un`e){v5F-f)$L#8<HXBfZe*g8~Qy0#SEBg;;GyQ~jkHQQ$B`Qe}%YG?mEq*%}n7XBhDrLEJ&$lAf7N#Q##(=B8}M3hoG&@!U8D7Z>y)kP0CLjuefZYyPBZ@&Y9<fl5fpZ)E<EDPg_nQ@!A#+JEQUzTnC&RBWhvO6XM*E|0`$d0@CHfWKH~q6?NJ$UHUF47eTJ2|M`T9D;v1G)&U(zhgBvq9v)4fS7<T5Y~kM92-KB|6iH4@EGH;RM<)&R;chG1`X{cwg3%Vqgh?l!SA!tkVR?!Ob<kq!rH8DkO2dON?DDHFbbf-LUzZ!yY?OY9>w`w{^S&vq2o%zVyuMhX;2lkoy{e88$jpAsjor+E7?_V&xtOl&$2xQTWSf$?pHe>bgSP(=>*idNvkv*2WQJ0SCeGEmbt_&vr@};fi~MP%moLIhrBlhs48!LxCBA&9-Zag`h8;pGzU?n!f4{R3Pf|upj2_xN+h{+SxkHK{S$G?MAJ~y20_yw0FU5^y!U7EtSnKJH9eMMRj+owouHM5Lu`9A;pVPOp}CwiQXmV8l!JeWadf&2Zs<{TnQS%#0jrDwphbY9KPl?`Q!J|H&bmRrf%p<1?8a!p<bnSZzcoANVTez=FZRfHuwG2?0rc7KD6nvwEXrVv*_Zk}Xt%!%VMwom;uM0O=Y>`V&JVl-KX6kc0Y#fQ<0)JpVvr9aR#-tUaR`Z2awM)|BL#BS4gZHZ3p{)<cH`8`)jo!iTNaP=(=gP~JltQZ1Iq_Fjp;=&<>s@R@KkR_45AWbMY;I@0L;*vcs*j$Sc-E@pk`8xc|`l&r>1xc9u#zP2sz=$g7D}WLR1Q?U{FHE$}jV5Rl`S%c;$%~+3_Lm18@k@`)dP{1Dtj=fELB_Sz%kVJ{Ke~d=0jACE_WKkSm{(+qw|xQfzoPGxW|n(5m+F>l1*8lZA=4!;=#$6C(&gd@XKALls!C^gPNUeXl*Id0AbyeC^_r&NetgIwamIUR2@QdsPYX|Gf0&W^-EaOaH+NYkC&uSlexj$xCkKyP=5#xkprd)DYwh;gGW9uH~s)P+E6)z9X&U?h8R=0=7pB;MJ%qNg4h)O6|!l5=05-Jqf8jvikaL!+CTcf)e104l*w0*9O8qIn!e0U|(TSCdF(;&JxHvVWqA@`NV-i^egluLiJk}1`fUg{_luHi)JAg29RWt*f26nc@TdQS$@sdO(|X@ZotH1x&OAGz&Sw9rdWHALB1{v1#YKS4$a*h={7*iX3dtwnz|YrJ{1@enbzLKrn~X>_Az!HvC9TLsJEUBmY&X%p^R$lt9(w0Q_wLiXmHk{kyF6et2`q?0!;&;SR3x{l;4xgjYKncx6~xgt_MyF-hmhiDWc&RvNgnZNCnL9KGQoL&5&8*^HVDQV@jd_K`9B2OuPxC2ey$Yn99MIx-da&Kh+8honBPs=5vogZ@#LxAlq*Bwc4^o19zs2OE3x{$|CK?SC777rS-trvxU>I3&gDTHErt{T5c>R@gCcD{Z?~VBXd@e>17HhASg=#6Bd>YC+vS62y((}z@89nlvE3XD-MfBu+Pc$hd5Zv_}dQa2eLjiCq;(kc^J);9J`Gt>x2pOs_p}T+8*01ONl-@$qD3~P*KIM=%HRC&MK2!zW5(yN2MAi$s2D#urgWPDvoz*&5+S6URnpkLH3%1`03>+<FSWIbA0NkO{tRUi`Wg7C-6ZbC_;o*@#=}Nx0b~dWC8p+PCFU(QzEkQ2OvOHPd7k0vl1!U_+bwbQB0_CTm?)^>5ypyA^h4U5duY%9od}P8cTVL`D}?=hV{z_%l=jD!~!@p+n-M4r39)Uf5N!)ak?7IaO}zb0k3SEf}9S1PvV)TOvbZK#|6Rs;1bR}KDuJ;-?i~?r?yMmWy*;OJf;|Zr1I2*90b7H*t_kwMRlFZ{_?GYqRsbVLpHLsF^ST~w5ix-p?u3YEb5Ha>G@X`|HxMIBGY#)Hf{lm^5(_TkX}W717Ic&n{)7rZe%Pm_N4aPWdV4&4hK*?NX$z}OmM>kQN5OWVqn&{Fbt)@-kNL0GRS()7}L3;zfftEdmOaup!2lp7@@LfCt&T_Ih!-t(17PmD#g}tBQ+|@?u@MPH4{;cTtGR_lRk7pFHQ2sS5P=@4y!y`=rS^1m#NC)v%}Ugi_s7dJoQ9z)HoKeSO0>{N%Fj3*TLmkP8HCF-F}CwJB(k~4$t$?I2wlaQuaU}x``|EBPw_c62|rEwZ7R{Iv&A^`x!)exHcL&gtF`z&D`L9p`Gjw>vfXN4;0eZc~UAa`G3KJhDS><MtZ=^J$wC$@|U8EQZ$36IHw?pe;FoX#0S{FBon-c?jYLCN?qm+9{#%Go-;iW#q!-7RY}&@QM%o&k8NIbg4F}nk`0-hjU{dc7=2)JGxEJ};$Zm~uDjuJRo4mFs7O+0pQX1*8oKQTFA^{$C?$uc>3Y&Q@K9HoZ$8IK9xqlfzU>Dy8Qr7Iam8$M04t@S4IBVVFs3?8>;6tb0FNdNfl8%rkF<~yY3d2_9*LqP$BIWkeON31QP8j;F|kHYD_=B^F*+xG#8{5<Dfa&|ay#XwM^ja}8td3_ctJqP>m3tz0?dPDjM8fGd}m^%8KN(_Q|OnFNKH5ZBF2Y<S>ifCyBn%Wo2-#4Ljt+>ptfPM2@C>rF4yk*r-Dh#$W3kj{mdmcmnaGAR|5E($bzb(u+pkrGki2MCA$l0J0hol=yO;mh`9jE#RipB&XO)!^QAQKROO>A^F)&;q9=KgQ6PJiX3WEYb=>16=j(K!89JH__MOeHv|di2xX=Wh+}5!PrvMWmr-Q~5%v~EbkUNv9=vVyxaa~%V#b9e}^v$B%9AS212&eGBLUve!@!b!|r_&q(^XbaK5vSjIy6Q$aKMf+2u6gP_{32cZz9T@gT1oy6PAs?jKmxhMf#pD92>V4gV!gS(V4e2@!h48bxf)v&Na<LOM$FZ>Hxs4$*W~W<tXJySN(##%*Ay^3UGm77Rb?}19{Oqg!;?Ulg>+D9^94zPepM~AuCZ%b)2d?DXL>^*mGvd$UDkyQ=12sMaalj`e(vcmrTvvvf3RLws3EL9$L%^kB}ZX+&|^hUKG30HD^@BA2>%YVN#RVqq5YWM)MufADw|bEBD`5!i1;y9jN5DYtEx`NZKw3y)diT!b{~O}v2P4-AlRE32}$;zm9~h<c<W)lGo_#kQ(_`CGXmxm`LUV+M$2DKl#&ISR*^Cx)x;>PB5Uk4KNAV5p0qht`nx}(*xTzJ#nxvo#}&j@&7&#bDeAp*=0V*KY)+st4P<vM(*tu+A<B2C4pEvoZ)9kPe}VcHNo#tG*@GS^dAz^u%ZEESc_Npir6PgV0){H{{s0A0*_nA}!;@=paqZ{9@dRfHzcls5ZxdOr()`jI``J4d*St+iuKD@6P_$X|f@Oi4keJhT9NuBhBW=qGFtiQ>_HgI;bWs%&^j!#Tc2Hc)-^d@$28cCmeoy$?@8sjx$j9a^fwNffom6hfo3Ute1^536+z+2}b1EzCI1jRx!CU#ia%FS!^H)pDZHLRQX8uj78gPTI3OH9>s6B;zPcdPh(36`fB-z@>0O8eCeq%v-?r5$SPxdNx@6-sl5utX<mrq`Bxy$0A&Rf{!^!85YCsPL{!z}VcpF~eucvg96TX>ag{FLylLY%s7hMeZA_nwibPH)o>AP4rUJBd&jj|W`{UP%_rl3=@AXerJr=PaD&PCNA8eLQhpYG>$Ij++$RCz4$upI8PcT1~PDncFQKM|=2M16CgBP57UOSIIQ7tg<wB8>K0MHp&a|uB1V*Ek*zI6h~KsBv(`5g%;AC%GU_X6IIfU-sHqw_g`B7c7r!KwCb&|5G2-HRNP2j1VEB+$DG+e;-++3ogmXUKpwq)H!{Ir!4LyH6t#TDgbl1fd9|#&vaOF*x}xn>lzo47kI)BTHoGP3UO8SuX;7yxC4kVof}OV!$!t>2n_l@1$Z2ZJWX6G{hC<B&U$EEycfhhlE1}ZO<D7dWDJb(R<-Iv1@q5yizl>QiJBlHGc15GtfB$)`<-|%~Gbv@{aQ`F)J2_OVD{ltqDA0AonYbo1G#+t2A5zfncThw_upg$Pi>lciy8sA})lf|p2t72A)qj~+aHyJ?eFGD9gbuec>4S7ibD`%;bZ|b3bd9-(tHUhfgp3!B{mM1J!VyipL;5z)>YUz1Yx9C%6p*;EfmO_xV5pbBJHIrZq8FN&)PZM?(1f41*&t5aGNpa&U2<B|6{|Q9Mlef34{~%eV&qwEm+gS!5u@DmWRl>erpd*;Q_*doNwbK*DL4m+2*az+2XTV{aqn=Q#60e3UYw4v#o9dWqY4eOEqI|j^c4C$Kfqkx1poh}{)cz}G<4x04Bu@Ee`9i~cPS;}njO<37@&wE%P_D4=<ByaXA$@2?mB*9N$nxR_QC>zDB-};gF0(P&YPVrtSzUwv|P7~&eusILECq-a(w&QVw7f@d}ByUz6a>~g%w(8!lJi}mRts7+RANtzO$&ZmMieQMV-Iqn&QTrV6DHT-k`&R>$ABb<w%BNliu?MpWYfK{U{Jfq(?qciLTjUCB%Bd#@xy3V8byro*kver<A{?K{Ab$pMuKeEEdOnbEUC2puf?Wl%Ses$UM|D{(NChp@*z$qsqBL%E^Zi+hA{qz<?#RVse7D4eoD~<OFlw)y<V2W(aQ-q8_m?!HoD~)YJq#LY=2N7@ktl3q!=L2aB{>5ss#q;7a|Qfo%>^DAZ2bKYtOnyRp!aOd&u#8F*YwM2LV3pf2a-YyO8%bzF>KL2c<eyt<Cacr4!SbfvwdGXs0UGf)!RxW|?MJlM#Bp4V9=piLMO=wYF){yJ0+^BvDTw3SDWt<#w<tg7de171N1^t9Qg>X!(+=667NJ<+V1OKq_)BSDw#q!TH(P0EG_D}8e3I3Le~i6`1a&{PU90}tqif^6S*aN(`D4qz?{?-pR{3{3`gZa^oJkmvKeloi#jLS+_=2D_h|X9>fB31+y#f)ktt_6Ji{7>oJUUg`xJkp@ZSR+%y#F=Tt_>I-}M!qsNOyGV%a)n!c9^yku$3{`NZU|^3TUgE>wZQKzTeyWPpdD^gR9{U)BHE@sQfQ|y=yn4o!5<i2DsW1er9-`*A5~f<$0CS^(5OvNL{fKU#j8sN&`|A;5El;oh?oG|ux^8rCeerAZn4L-j&ud$UVE>xT4cweKT}kzZ(1pxr7xLqUD|Eo$*PMSkKH^z!IeCzkB6J?QLG5(2@%a@fOV}n3ETr?PKRR;y%dbPI)JBuZPC<YkrpL>W$3~kx_gHW9%ESWd_;rx-kR<vc4}io-fxbV>dRT4~Y@wNp5KXsrVtk8G<s3*f0bu7ib50DNEmz-N5~)iw1$&n|oz(UuUAh^5&N%LYN`lhe1KZvS&&V>^XPcliT-5qouOG+A<sMSWUNd`wm{E9L`tN6auR9N~Ept}|K0XU!$q5hMgt_MjpF9$UC=eqvP8OS$U`J<Y4Nsv)Q%7WEGGgsmu{?e-g0k3FMlSz#9m6LYJoSn|a4QKz6^25s;bIGM=@I4yt|zHQuYXm4ZWwz=LI4^_1U{k+VQD@QC*gsV*-evLLoVe{Q9OmD`W_^}V%XvbYaV~=(S{7@gx0d!1BAy35Yx;J^Ulk%;r)z6j#XzqeCrkyc-~?Eqo0iG)U>{=UB48amKlOLT<zw%O4X&9MM!zV(2v2}{pvnY4`7&=YaK9+fZLk-!QsG18TYIC-j&lQFOC7FtREE;2~6QbL&cdx%Ec(Iibp9UfKAm*saXOjl7U_9su56{Cd}v~499R5!yj@)V0{pyD&+?w<o-b;bl7X233m#8{$WSbH%cuP-yoS|nGsfZvL5-QuKvz5mr9GFB@N%toYsvi-JSp5gk)ro7!eAGK4g?|FI<Y}sLcUOI3^L194Kde4`Ak_{k-ox)Ag-uX_+BnS%BEX9CZvbVT{)ox)=bXrVTQzma)$=aH3i%-%R?{{jnmdWie@4hw+6p;|#;b8;jlf8jQm=vpdJE9;n2&Y}l(W8F8*)7uVo==_?}e{?lq-gH+hQ617PAz2I+HB492<$UvXeXQ9~Ja0{$mmpqDkxa~8MJ)5&kHj3^UcmE8LaVVT0F<5;Kw9%`Z!Rm`YIYb;*Vb4f8WT$d%uQxbVW(-r(qHR99ilEsocE<&h&C4`2Otf<WGvh#i14*H67+~-3_x8!w(<fYI@m}bovEKaKKiMip<_xpg7?7U?r?sBEzyvQy0+95T9oaPQ*%5RuVBcM%#|Nl|cOcf%)@H#U^Xkn@uy6x{miMuofmUMp6TV_N?Ta^?hMO;kAGAIsA|NjnJ?#OBU}3b|Y#*^>1yB((n`b6{+?PwCX?N`}tZ}C`HjpP190X^}=D3%NWe2_BX3@$aPg<l8V>?=Z@gHLr&t1KWr<Bz6!J-G;xTVV5YSiOYEb%~^-=qwncEL(bOGFc1Bs{YR(xmT$@M_)uXa1Wp4qX&sNUk|dQj=HnsSlmC5DO$WMDVr4lW@gQWJoM-MpRuCe2C_yN&k^%06__7d_h@LWso8jY2z8s%L_n>z`EQ}j^oQbWzw;wo<`vnjLRx?;7~X+-n|f~&0ehu8c;H6c=8Oi_lFtF$P?Kg{}dmS8EB)s4ci2r5bOyM`&K49bt`rUo&m=OYR#-E^>p?%v7wgTxaH<&M!dxrNkakah*Hx6+o9Cy>*&qdFn3fyH^a4;wATdFMxrw1Us15<GZGp_b#D}^GKN?RUgeSD(m?bBXaggx47^P*xT<J6q@#V?<~7M$lk%nY=CWHiPH7&Cr--FnCxY)M`?!jM<Qn;tGTC=LrUuorY2$EoxLy1)_9}7!p6!Q;hU5+VBt|P6-mrTI6Mv|7c&n%@xIo}!LWv9tg2GC7OWe1v07glDAZ}{q!44hlZx>Tekm!HwM_O6MsO+<kO1qREO%h(c5glS3PB_MdVE<xim2tkE`hEw}oDJ*1XSU?TcQw=?_ImWey_|95-CW32K_$4s=sTU$gt)9As$z3=m)ECzZnzE2S*1_Phi8a9am?WyfRYs!V_?7w*l46l<5EWQxp+C8CJSt>rd1gA<$@``+{iA4OHNTTwvUwku$9sRL7d@-Smc-`Vd@1&WIV2vL^TDD<oQ!D`my-&IN+M-gONPrMHHbZOKJ%Bk90gx8OcdaKL#2x!T`Gj9elHtpo<_#L0vjv#|pJ40)Hj*Pkbi%q{s~b>J6j;kPQH4u`;Z|5T54}Z}0n3>>AvWtM`lfzYg#UenCmg44MaXKDP0CsyrM;Od#C>Eu1$x>GxE>?d#JmrE~t;ywwUxI<Bn_OCR(Jw=%Ftx0a#2UtMQ_Ogppm8nggjtB4*HO(M8%_pCOE$(*Xzdu%TinV@DNflr8@P6=<BB9cYnE-DTpv5vXM9w#zkD;OmU2#;!`2cw(+ctL70R6u=Wuq&-LkrWS>GF9&`eUSe{{YVBE-+YjibOd#E9+1{gJ`>AoqG><E;pSQwjnTmV`TEL5us`brr!=5Cq~Ka{nJ`n&)9Q)l@JtPd0(r&tFa~pyFZW*<m3@U*8&GChCw;6*@QO$tUja1GI^4uf%$203*6YAlFfb*FD>_H3nj=Z1?XMQg>O#~xb<!vE+N7hDo)tl~=LBRjmu*Iks6Q|j7MClJ(E53-q02Wlaq(1Nq2EyU@O@n_p<Z8cEMHJNZv?4eft6C}@uRJSYwlfm$8#BvLJ}X6mgJixS_hXebO(;7lE4mF@OhYDsn}L$hwW+JCe<vE!s$5(>7S>r1jvN&pWNgKVr4#&&gzIR|2WMzoGG8oZYmlzrQ;}yhw7jPO`&CG-@6Gd#U$QxNA9nVnqcm4iz}y#Ejllb)J7iOqu1m6$Qv7g#4Ekhq$1E}Wg@ar*<bc0h^C*Fih_y?`dK(#2H_YtMo+d*l0M$|m%sCEg)=r|{@9}ry8Z64J)mV|jM%ohvnBZ@B)_x=k5zQX$KcEDQa$M9g?8Ego&S^Al*d2@!F)L8Dj8Itx-#hD{3}Ngl;0H)cpN*)C)KNf-~$V+oT(EO@tEf`g_jWmU}@3c3T!#`X}qafelNffa1)#bm>83@K5y}`6WyQUn&36?$yNMB8`4-yFeAu|FK42KOi>A1o1^cr^1-YODs`8pv;_3U+fq@D){g8E1iiPmBD^2Qg4zrYG`HFH=VatJ9%2-W_Z1J3luE8C|2@XXctPX*cc#D_ozCj1#!0DYvc?dO%1`G)o(`J>>Pqf7i9bz1EP7h4C=^nGrmi;~5%^T`9u;eH+tOViWyIwpr9v9adHm}qfL~4F?J&qh=LJ6iy+2%N*Gm9!{iAYHRi);kj%b5(HanWTM>>=qPBOy{al#zHd(RN^5he$CH`oC0sxwHun*#C`&bkk1t`6YFMl8*O=~>kE;WOZUTzKCg9n7x2tk#UgSSD?XB6v48*8qXD2NK#3lCHNw^Vla4L#~^W;Z}00bM8pIJS6u1KF=DG&-zo-t`l+>+h&!7Q>GYJ?Mq8WxQ37%tK#5JhH%t_$N~`=Z#F<x7t~=_FyE=CiFbz?CZ=?%Froa9jS^B8YE1eHL%&MsL~9Ub?ux3vtQ?UjHq_jQFZbp-U2Sjo-yU^LO14{N(3wYESIF)zXoA@%)mVeBCxb#}`LM2#zN}xPkGH~d^#VzG*9;wA@S<|VI~2nq5oOs|`YiKVFFdBc{*ChtmjEc02&G~$kwY+1Im(oGsD%u;V_QG5e}!N%u2%|jZevu1K`5Pg*-Vc(ZM)qdQHTr>@2JU8?2TaK^8VI<k+K!ou_-Xtdgna$g9=jI@iFf*Zz(hjvvl<I1#$!W6BTVNO7|AmKjZN><Mqyv#d<UqhN)*wrruW1B8+yIR1O?Gmx*3Ux()gpbV=I{BPQ=(^B2Z4ZbtyO*)3eK-Lr+Ae8CM`CEYe9IkSlpzG)6_+`5<LpYuoi>P<6%4G#qzb~(|gAG6B+lU8c$wk%4cZlZ>bW4@B&>i(60jZ`drAQjPZs#4eITBJsCM9<!<N)3-!Nh#C4HljImAD7bV=cuV<yK3w6f8#cwx#i7Z8@+{-0SzSyx`4jSC#R6WQ|G?Tj{5_TVnrM8TDwF0I+72}A&;85agcMh+{RnqsQ?C#BvEjKO<2syHh`;W#E{pe1cga9gu<tL4k#TfHoa8y5=4h&M0Z`ZWq#B!1V_G3u887P0P;q_OBW{Q84m5UReu*`Q0U@~IeSdimae^4G2J~tXkWy@-+$t#!KB|9Y2u4I|F{4f`CoizX%5JYvgeGrPOLBA!CeikIm5+(vw5g)+$nEkU7k{U>~u7?ubwbssg*%m^F9V`c&#-N$9cx5Xnx0Y{<DUpr!+nKZuArttx`jU889W8m$Z1-LvA}&91*?}P)tpMo2j1vRb-9XM*YewTD}=z+SEq&J~|Q}5|94CpCp8MShC~<$N5G_;!sC15hs4v5UKuFC)F$~oeH_aZ(+F!l|?FRlMv8ZveLuebY$X-ur(GXJe;Sr>8C-X^ivTn+Kin3ribxTe}crP*`3Ch5`%u&MBadSrhpLvWCLb*r%NL6T`TB7<E!43@YZtL_4XcsmuxtHvI;E8^%bJfv?r>qbVo$P8^K%`5nk3mF6K)Q7`LF>xvx}-claaJ$B2p`9mwUbFBvMz*JT+gs+guOJmZRCi-L++iphAR+g@9Ic+c>i5M8(=GJ`-~WwtM-XXa1L2PrtsR)}7ir13ODbP$MgHsLS&nJ_4I`)ozE6L8!S&3l2fPza3bumu206+r}<ONMk+^IRLA0Q3A7EWKgTrZ>#AkCP|itrmp;>dfVgwmw7y&<K0Rp2g^#zB|O<&@F~_+&_tctfdkfuDlUXZ<!D8B<PglQLQO_Q@GpM*D3I<HQM$~f3_1n#@CZE722#UhU3PsJyTUmaHXn=<L<{LHNke?6=R_`TnvASm~Aa6d~3}f6)eK}=g|Qsw>I$Mi!^xKM2t3s|Aas8UfNj2rZnIpraPG`oF#29g$Bw#c%;LzygfqHi)aOL1bOwHS1`|{Yad&~$ZA@~9nCFIFd}kEmtNmZa=P7S_7Qyy%jN|5-_ygkFOkV}My(lbc&xph6BN!E3oh16{0NwaD0`E%C`_TLA=6!Tu#<J`|BhvMjPX7%r<}+~+Bp*==I=-5stW)a&4IQjz6EzE)Lc#DfcK9NXB!I)x(KAc!E_%&sVE7RO8UL8QXmiGOIDF{2-D>lNrmFBVT6oMwTF$97_A5v{SWR1lFZp$sUGsysRxNc8LRRf-uvdrQGm0q7TQ{cTL6DPFT^S+B!ap`1-pAs^`>3Kx{2lKT|$d>a~dE!1iV&L59;mvyfW|jWAoMN{lP^gkmL)6O*n;^K|=+$exXlbTsPQqrR3XG{Jt87zX-Gu^9CKpKN>y^D|Q^%7JpGu5DX3&D}Mom;@}nYgCw*7jA<ohP!QDbegQ8c^S&bhZ^wU-VX4AAw8mo!YNMpEa4~=d>=5zEOvW-|NZCvMP(1WyrCR1Z4$g4E4*r7yUo8RaEq3-tZn!wNL9zCf#Ue0@A5cCdqmDA-|NX&HiD7U@f*neBz9FX|E71je4l<rBJ^3$JJ&=uniN#)AtB_O$D~Qu2YjTeazGKFAG=wMRLDr0F;}`+m8^&&(;p+^YBBet2Qb;u*%5+&N8!&K<i$?uOb`V4?1R4fiFGJu=Xw?Sr5Mo$CBUeOhQ8aT9p;>|}yMD*}{%EsaUnf7kv-$z=yr>P{KbWuvQ2JJOckhh!mb9svmju8VV@xpb1@Hpa0_6gWat?SfXQ=MyK3U>gEEUcYbge-TPy-0m>|pM9k+^_C%FV_(MYYFmoMV+?uVo$<4_yOw5L}l1T6%ytu(ty|;+>d6^P(c~_)?zI9_KW51m^2!=ZlwfIownQF#sT7fvExxSNRGC+$E3OH+th#D3{HZrl{(?GOFB-1$slNF#9;joBg41;JJ_?)VS6~fz3^!G?3KNn_%0nv{u`)VpiPiCceOcfzeI<h1y`CnsW80dkRM}O)%ZtE~W1T9L*gy#+qRC)%gOp)kzy$axtxwB30GAswXXsRLa1t_l$9k>bb5Yzr)70GL~{R#nKhcFEz%na735Z)T~+XqzH%`aTLa4HYm}~ecr`b%nifKC~fMj%9~U&d^su+#X8?mx5>DEGnmsT<SvPg1Q_QHe0^e&O9YSrCx=L5;0^<rBtT&B5?pX_0^s#NniC1Kh*u+lpAn(`S`a`5hXxWj5CFw^`iBYsAM-gpfvKaav4OFyj-$Dn#c9)qlKG5yN!%-8tcAf)m)jtk(7{Z&8cl?!LX?j0&;@R8V3^xli>AwNLQCL}gG6u;N1<qB=4Ko;3VDs#D;;lTgMox}t7%m&f$$JPOA;gL3_r>U!HFs(ex|8t3wnb|`K6=1IOk_nOd~r+j5(Dz1_6+G^6DpP)jmn~R&o}HBdu)C57zl8PZw31HavIKaXLQ!I(hp_$_ih_Opzv)3(}1-r7x{P&s~%AO6c5rS18qsT2y`5x}nC{0M+P@uO<@jf;wMW6^shT1y!0`OCli20qCX}u=jh{<YP9yt1?RO>}zS%4eBc)aS(SP4`4(D7!<$xYytYiqC3N*o?+i}(to>G`mjn#AFs%CJ1pV<d6U}5H1aFawPxn{6f!xshQ_3zf(EGBvkoa=&(3`hjLIVO{I#A<U2E-;bk;I9{ELp&3?u0>Twu^MN&K9C^nZhq&@^*%+QIy~!m1tI&t=mXBT?o8^LVFoij{?amRFl*eJJa@Tk1Vlbr(#(8$aE2$W>bDZko7#Vri15>GP2;ce)M>S|X8D`O<&5`l{WN4Bfk}ByG>FR**!cBpH+Nal4Eeex_SJ7D#vECfz=f+$lZ;cU{lKV!iw6LCSJL0H*hR;wH3cCSLskeDr=a6w|_BmYYyq>CHJg3JF5=C~opJ^u50KN`NvD3mnvF8dPK;nTL%84uXXN#z7*v5)3sXpz%>Sm}LBq#7UCn0fY>Oi33EWS%Yyq6%#Y#uN+=Fb=3m5Fm36|Vv$^h+u7xDVQ?9&4@Gh({c%~8W|fM!TOEUz!GG%FWxrsm5Qio(Tv$*PWfQt1Xrp}d{d|x{2y5M7=zs883n!dXy1OL)d|zXHE~Q5qffc@39X|5TMr^bXqQ>_pD}4J?B5Nc{o}E8ql=ayezt;D5RtbcBkVu6@h$tPTjygo(KTBhT)cT^8xIcKMFH)a{&`9Nc`qj+`0p&w!C6LIZ^xxL`d_E_oBog72w*GYcFY+KWLe%*jN*tn{Z$A1y<CC&}{O9lRkZK_!@kt<0#<%qATZw#-5Ei;R;dFoSz2{y^S0RxJsgWm<c0$OfkHTmnXr&POQcCIb-GqSD_s_lfk3u_VL^?#Qg}Bov<8y#ii2B~fDnCNN=R87LV|1}ckPE8O;e(KdKo@c7h=h>p?#m1qh=W9U1D63knl8os)N4LH1exwkcT1TF%QU^I@3g^HJ~};SUN>_&!uq6F``NY_H^z~!HT_k*UQbSs7KP<Mb+AQ8S1;QR5zD{azLv>`!t^3c6~b^>=MHWd?tyWqhi;<zA&PVqG8PRkg$Q#k-*uU{)vm>*O-$KT(Op<ol@o<YBRyuz(VRg`0(74`=O6-!`^8SDV*GxuXj0*?{PEuWqC`cjxOgQhc(RG~j*jnQFfQuF$m$d|X-oG-^F@WCIF+f_fyo0O;J^na25?*w#7#ZX6HBa#;E_O5$L0o56aXY95)`!{B8e#tFk2Wdle^(*8SPa4q++%)p{TCqR@@lX6vNSk-G<Ku3C^{KyD{Mvnda0Ppg?y-gl7W6<ZMMq+MndslLs5ltv1O`*7|5NKAI~{ellqj?vC70)bE>=o4$=*=W!8~Q7E@kfg8&!Hj|GBqCZ@5VU*!sO{QJm(c<@|ziQn7Si5k4yR}e(z4@yjt<Ew$-)4=_C!})PpA)v8amM#YBR^Xtl^$QcJPTunr6J>9TtrI~;JOs`AP7ysLiGni)kP?%P-z?rt<Z$i{1uM;7FK?*xCveirb(qh!jq0)bm&<6dnHczCY0VSV};J|sXM*4*e<bhyil;}8kXbTqijp8<>B~T#05BG(P%Up4F*$D(P$#|mR|ARS9pAvP61dgWOV-2&41KK{BUM?K#wBu=8N?$AxnfXQkrfC3|D2Hf(i{OTuRi00#R;S-Cf7ljq(3ZZ_%+W*o0hMT+jxctnOu2&>3$H_u&>4im34#tl=>^K&k}7)<XCBxDn@a6jbo~VTSzk=g|BQ;pg+2DiKb_u(}&ug}QS8?>XlFs{85AV;8Nm&RuNWNIFlquL}vndlCC#rmHGlgVpA{mlYOo^t`HeI*0S-CL;B9()g?S#fA%O>()IL^K-`18$~r&#k}O|=BmS_s>66?w2B)O&5Xyds(BT97a3!ig|U05(eYZ8NnBOmrd#_iLxo`ms1}oCV^IEdJlhqhau{xWS@Vj~*6lla%Gsud%3>QoWgrX&WG#|h&FQc`Z;i3~Xz?<`_GX1KJsQWx69ePHtihNa#%iI9`Dh}5q~>Oj1($B8;&~~R=t?YF9qP9+-Hpq?!PpXMG_FAeWr78U2MY`j6vTmhf0y$ysHDz)I`<0y?k)oe0%#_0Rt^DsG~ndDWa3v8`b}_!AKhO(a?Tc$2`F5ReiJZ9XiYAq{DxGokHT8#eDT4;7@;4lr1Fey7|sci5%}PQ8`H#4G8W+jd{{q96#LWQN1-`|<`UMdPDig^*sgb`!!MhW{T0RX-TWN#+R~c8I}Q8T^4WxJqSCY|d9sJ%>olxm7DCMva<mrWe3+<R5l<Q|L4QPbaI9dQ^S@pAT+eDLJxS7NdZN*29tF#Ew2BC)3a;)!!P*JVqo6{>bj?4_9~miwxrmU_x%34tLefWF)tZLlrVS=qrhaaD(ev-|bgE8g;;>`R%CK&-NWB$cDoE75j-oGT-3^8=qM<Unmor;)DnxX8v$>lQWq}1Wr2zyql>h}mSir+=2MBc`6R10(BRZUWSpxt#k<R6e+~-SLksh{PYn`>iwZc(OpRb*YKx@6z+b8EkH@y!KAd!xqK?1S8%Lj#8kt%GDQHI#x>KnlEthrtI({BqgR_y#pAybYoW7DV<CLsa~xuo^Y2wY=~@M#ZM)^lQFUN|&gfR%=Ubk_d6IC%tXtt=*XjrL8yK~o3_443@n@`=w~ilqy!FEFh2R~H!>ZsJtOY33g1c&OQgXrf)1Xi>*zX3SehxHJTq(CAoE*le1INMnLBA*$d^M46cAj}DH_<FS!779BTM-l78(3($a}bkw7r;=_7#(e1-FLB04KPMfGRJqhZ7I<wV(Pff2id+x7J7Z2coH+@>y8mObw<2+ogSC0-_#|>C^B`)@u+!NYWfn23uuXowM^@jNfJ^JFMGb|D*h|Z;|B2^eWeMh6%_f~38kH<3|eDL9!KQG6OjO8Q*WKJuI4FP#@uOy+9SOdF-;wYmB%@)m7QWLZo4CccxS`p8FPU%05@vD64{-TQ<yV{@9-BwAVgp$q(A(WNA>`2{m<*KtB6RR!MJ@z|xY1VlpYL#(Wh`(dY7OJ68<=P(|TAwfhPE1U=MPtPL(S1IjG|mVEuU@F6IJ&6;03b-SKmZ&b6G`OZXfP5<<2cX6J>;QDQOXX5$zqjgV2Z^clwlENlwp9t02B;pk^nqmpQK>AQri;>(So|%OiRnpfBuUy5Q0>=FFhs!G{CEK(8gAV{w`Mo0b-xsVIg26PmynjNAXQe8s%>@v{zW4X|qO7DD1a(A0Z$_*ibg?F*)DP?Ybk?+B2?R+u+gvR{rUCjY$LQgM*a#^N`RAcLH&iV0529?pSR!w8_^jMdqX-)B>x>pbk!`ONETzxqzkK2)a`bgK%kx&{=+Dfga%f$6{_A#{)kA)_z?$ZlHr><^c#~AWr!~Qw$>jDYVCUz}C&}`h2S`iL+lQ&DVaNe-S@d`21OOuX@4v&V0b@vrxFq!+^Rd=()QT^cs9T#SWy$xC%34y2|INafOg95>oe9DEO#$urc8BKXPf*(}_=S=G;PEHE@<5^My7BV)%JFz^%Nyf%03q@i=9mJE`FFQR#K`DDd7O#*{fa7REWJNm--P{6VC}L){p0M2fcoiMUw+*qNYAH(ZKXt>NJ+OY89pd;0}p22ATT1vMgtJUEeP=+8>%vr;d2heYSIMD9OWNP6@RNzn@l3uPlQ@sQAj@sQA?{;%zqJRGE1GxL%5CW~OAoPpGr;&&uUOCXUbSN+yUa>~n_v%Vuv^I^tkR$v!;=hLexcELi|XXt5`Lb{b)b|v_=RHVH`pfI>(9T5d51W&`H4Hk<BX(}>lDWj#`G6a}wN4Ka5R&7$(aQhvUajDturSV$qHcwXqG)C6D*8)B1AP`tLKau%wK1sE1&{N8~tP02a;9Quvf0chDY(GrOBb^%TAUI$RnZf;<*Fa{Re}APqtdLg$^(Wo0audiGq)(Cq@;qY=7kZxUC3X{{N!3xXm!b0?J)FDcfb!RffKEuCCZg{Cen-d&De*&Q!mHg}FT0cGHEKX&wYV^oY&l^0tr7ur%%G{H7i@-;_{ovZjuski&x-`Cj?4<UOTeor48q%SN86tiBojWu$+V^9z0bAsMXrKLIrb3HNthTdRFm@&KeR4&^j2BRU2GTKWm1zqgb$7HGtr3+Q2l$Wvl@*A|0sv|_x&in1uZpL&5?Q3VxR^IydDCw=oolpjcIxTYDm+NyX|vvYOh_?%3FZvDrI~?j2uqXl^JDMtSst%^ETjt%UIe!cQy0?12G~J3G!nG2<{u<!4Y~A3IWO*1o92x%@b~f)GHFF(I3o3;yoP;Xb2wI>i}OFXc_=n*p^osB`P0bwqH&p>ZvwLWFdD_REr&ev&(KnMZeQ>2b2oMv!QcP1CKaHrAimf4x$ZJx^CG9Fg_baId#nP#ltJdyHI(qaKWsg<heGYKq-L;12~AOYuowh34(@r?JjX)=henLAMqH}!Zz%S37kV{KoTIZdZr=Z`?>7Z;wGMJ`NzCqB()K7UxNlgS6US~pVQYfg83pT<@GVE$M45@M=cx@t10>$O3hsqsFDn-Vk2D&SCwKILj#0eAvMsT60nx3pkv!Xrnn%jYgm9pu1s*U6DT$s^(x3$5-`1P3#GSsX4XC3<v=GJkfj^k+l$2|jXU;&X%iux^%UgaY;0%D*MW9_Ujli1_cKh;bK(rffT~|MH@(>Fm_ffCNb8Z3-V1oba!1fd`?wq{RQQX<cH|%}UFw+ml*>g(ScJAna6)L^GuhQ6ywd518As0YKe|z09I{~>6h#3k$yli7?R6yx>_nhM1d@U76?a4A+A=Fr6f84<w$`W~^B<g068n9QU5=~-8L~r%rou-*=NpG(89#{|u%0?i=w^W6?mZOV6}7Q9XY+}w(PIy3UUwS-X69xVDonT42tO2%0d-2K*VVrT%SJN~;bCJmFF&Z`1!{1$r6Iy!T6E1C+;LaPe#G3BRi#JcrCsWBh@kwjwV2jx@_6}ZO}+WIWP&uI4bQf7=Ny|Xn+Dn$fV`!2HaBKdus<9#Esz;_WC7=}!G}9s((!{4yIT7Y&#m@1nltx94;YO$3vmdn<apt+(Ak#ES$B!fQVZJc#G(6U{xfpZ_#xEEWa#{+#N~>+O{cM^2C!;-484_c2wfoxy~#fKKNo(NjiST}A=n=i)6L{;e$j$s9x19s%?&(*$_(X8fcU`)0_+sk&S{Wz3&d-s@DDuUq(tjHOfUuq)d$DJ{*7)n8=a7*L&!0dhMIHJ4SYTbgoLJ>7(dE4a;UaRmW-;?*!-Kdt8#F3gVTGx@)?Zr8fOD%hbFi!UIl0MUb{&LXY@gfwG7xwz5#fzwQ$zgL-JL%2@GCPmiU7~j*AI*z3U;dWE1Z7U?OML0;qQ@HL!v(h&F;NnRF~JW}B<VJ|*h#z_j_&Czr9zaH*WAm^@(J>o(-9-dzYkCf$6>Wx^_fi4jXA{ve9FU)?sPq3wFSN>`bStvPd>pCTyX_-~@95_+1vaRy~g7pQ;*rN%|WSV}z*gc7m&*Y6_4+<?Rjm>ey%yky`y#2S`Ay&;hWUjgOz$UQGb6EPiVQ7k2@auoAKeL`j!zsfUnGW8=FG{^+uC%M6#s^>2jU@=Qe2<pY%x6|2?f?oXRxsidO2vG&m>E)9a&<}~-pAnGe@HfDLZ*-$;r@mDCE7l^-8Z)9xY#;GJKMo>G{@4?b>tjPBwbxb@*A7nbhMq89Wlvy_WtH8$1HS=7))Y*h#VG5j)riR85a-mc#L863tT8<24XG$_d`Cr1+STV~0dhH3glnSrWzSf7>TWD6!`#m1OTJ>^rj@Q)T1oW8qU0_A6b|{B)8>@^%I9qB=TXkw)UBg6Bpz3D!=f7cN(;t%+mCCog|C^fBMpZ`ERWcP`aDMK>`i(@4ez_<#y7G_vM5;Ohae!$k*~@q-oF>94GHiPlW8-+dHm#nbTbb;<m-yUaH64l#bMaqeSnD)GSC-JpT2Ly`G;>%60af4+fgBa$D&~QvGU9nQ!*44uMwV0z-e^?6HACv?g29k`BkWu2jtlqR9iHpT$E-SEEZAkw(gIX0b~7L>J}I{KFGjCWp}m-kB-$l!SiD?MW8;|5eYjx(-Wg8RUGgDPPFw$yVjToM_CKy=E!oQ<9@hV0B41~7&2afUYRH5vG_d_sDg71I!{8$Skvqf2%fV%1eUmKy<o~G4jQwrx3TIH$RI#Kn(eTwq!aJbPPW|pDlZAuCRz;!T?n$xFH<b?uo-O_(a*Xq3xd=0POz3KozY@kcKCo&j8x~etF3*u=Fu;jqSOv3V))K-Eoj`^qWf46u}>OFbY+uS-p*?{i*-_roucsvi@9Y%PFVWfhZORG4M2Wdnsm0o>r*>D0XeNGUdaFwbav7m`Zc7YHZ)S?)x$jYsRyG0*TIHCBQ^?<iYd?4qyy5p0Etr4f<x#lm!c}do;kgjdLaaE7$bd=8fe8#)zvVi@rBl11gOg>1z0^zMIrE_JU(de=Wx;dF=WKQMipI?Ob$i(5v`HHHI8L$uK*x57$Za!6UmT!7fn9z7{dHhc7MAu<t-7cY{0A`!Q%bdCKEf$hCN{ng|)hCu{l>gUe3apLF@C-`6FHu=nI@n7?2`@y7W}aJ&&l~bI2Ec=lg1e;GYDlG-))WO7{KYGR|ti;}jv0{{&fFal~pRI*?f-ic?Zwv=vwYbBo_&7UgXz4epYFg!Ud9b4@Q8E8wHy<OoTFT)2N!gnh5>Uk3zfDbuGnfi81L;20N;c#m&o2ngraVvE<*4_RV1Wch&tzuon+vH`T7L`fV6i;-yy&+5x@BCNoC5#qS$n0BB{u=U!7X4j;=gS`VH$)ay8E@xo_9Qc2Vg`(~?tDHenkVDm(A>pU2!Awd$UAIRlI<q2FjMixGZq_fGG}51x+DZ#>(hm#{d6A;qQ{P4t2PFYxQBAmF9Q85D_hyxm%6}hjzgO^hrX(QG-=_n+w12NaJX3~1m<7K|1&P(}#7xE;)X^}p?AvWmFaSENA60|ayvuzp&rId1I=*hcYD@{mg;^9}h^|`jO~(lvR@B5ONe06FJJOx0x|Sch;DtLy!EzytnX3<;iir7{ynfVp)ZWl%hyu8_q-;C2t?#|6g1W;{nzuExp=PeRrtj;bsOF%qF@cN3*U55c-a?GT10%i0V4@+TXtur;qInD$Dy&-bIvwhaY<65p&hFeHfj%YYqarT950|0-2ZsG<LGz)K+HIfiOr>o$VvvF>#>ljmk$rTVepuB!+2%}_L%9P%!YK+OZ7rinuW-9=a*3~NENT6RHOf`<HndmK$MPfIaV7w9uZ@cJ&YaAVv3YjGC%4FS-3p5UPG+Gu-8|)01?CW5nRsw9BEu??{zKJwNV!WkLO~Ln$|EN>)*!g^aC@Uutt{Y$J?2fst9lu+Sz>MU!gkosET5SbN7afVw-8-Ka*`8*9HrJvc=-~q7Y>q1)B+uFoWpUQ1>Ur9W6F8GV-h=q1S+zHVmvg|RO6^PruFe}0QowQ^!b!?W93vfqamdNE4Fb{w*|)oHut2r(qON~W`Pw(kmh0)H`}mxH2Qj;uGhXy1ILsZ7D|{Cj8%|?XFEUewRv}8Ys^gL$}?j)s1}(lrm_N+RfkyU4ri2Ze1~Kz?L}-_a)CpgwwSt&;;6WXsjRf>hP<j*d*U?q7yPg&n5?9=0dac;qp&-<l;kWq@!~epC}JtAYO%zCX@kF3X_c7qo-~>pl7@QKq7jCE|EnDbV<%3&c~ky<;8~kq_`GV*DM78O;q|QJkU)QBN!$_%o=pbVW1=wHg>Rh&e&X|fTcnQN(9$uzZ1Tmo#k-|jU{3+0BFOv*i^LAUNF)~Kd!X(t9Hr&RJ2UBLpm9-}MA#{~tW+)FtEvcEvQHU<i;zCrtlUVjoaCI7i<s@yBUu`uN#XBkVR_Mqyw4=RGbONMC%`0ULmG8#ms>{%dV4yCaJzm@74LY%Sm7+OFY~$kxvWax`OiVkWWU|p)J=odL%>QMlR-l2<Y;*QqRIgJ4T;&xv#j~DgHKdbuI?vTV*(>Sx+?Y{LgO#AK)K|2i82{CCZK|E8_kVEw~3v)P00R`&&UN=ti0grcrXr=W#u`Y`;?WUVID{Hp^rwBQj_*a^9y5Mr-8a2@U^$xV@BoOlK3?l0{ZKgjgn_2n{`4AQneR65{`r4+rUS*wu5)_--z44u+dWC&mgU!0X0ayd1m<tNHUlo+}@5jo!bKl8!wXs=q=7?zWb3B2&KtqPij?e@3hz=E=`spJQ$cL4}Z9X(A<)f_d8G?;skN*7`S2+rqQnUx-Rnr`)6W0NaL8YyzoN9*Nt~#KUUIrCd6HXVoi=}z+Vo>nZ_`hRzIPFdWpNkCMWJ<X>lK|jsEAlrGl5I3(-g)#0dhrwFnk_<2*Bw5)$UBbUc9tAyz6!EJ^C6D7O{5kTfAahuj*0wA9IGNiaOQoD(h{TlF~L*T0o(p0fs*h{yVtYV5$l5XFEo^n|y1I!~K=Wo>^f>YF~4GBZ;eWpr6F5G=k3bLeLSFZbeB;Pb)L7#81yB5<Dhog-!&B{=`Cuh7p~Ek$ul(y0@DIK&b#Lzx6T)Y*0})L0itQrK-cVsg;HugO69*7#srV7J<Yat%_~L67?%I>*EWsYU5EZW8j#Mzl-7QJaMq6yLgK!=iQ|6^l3X7|EK<uT-bSAo+O~mtZxn+->5Sx&Y^y?xk=Uc(TV;LzAJ@;t(~~7%lIh>8Wp@mq@UY&=i<i$n>25-2)uIBssePzlsuVy4FT@qV^RyToz_O+jEjTXQm<cs()$~g<NWx=ftg1hd^|6H%#WOgn!H}(KR3l<P$q-tt>s{t8iLDT{&f+|JTR4b6^}y*{Ly8uGfxc$uzYxEFD73OYFW{<B2&RCmL!qcn<kjKNw+KGNvIm*>*GP6q}sXpC7cwaZtx!jdPvS3_~h#orb!%glhM|2LYtZibSo4WQSl2jy{vOk}cx*{Uv*K35cZmlSjW5aaFMZ3TPqMEFU}^cJusj<RH<=SXRdrMBIpa$!A!pOL%*7+aRX?q-~W)_vIOa2)2gVMm*&25-Brj+V;&}$usa4CHV@o8ov0bV_jMC5Y?{8556i@^Xr5*?6o9(LUA{)W)u5X4(KoDKr9W^Z3%y}QyV}jLH#qg1SHsm#IHD95{K2rqA&WRu*442Wds?zvQ<f<o0j<jbRaQI8Q#AOqo`?y=Y^vIsQw(C#$kJ;1RTn75g>s>3Zv<#WS6?*%rZgCAlUi4%ChJLa8Gqim?90(3Ss6klSWw~hvQC7K@39>8n;?r<mY6_gUKhX-v`^GG%@>e7fdn{x&y~^I~E|c@$Tu1tDy@+mu#?KxD0Xz%8A$CUi>nd7t`T)FV+<K9+Bw@)?ALXg?t~cREoJSPDOqS-@ycz;|L@HhP$#xj6--^0C0>Z=LMGo29QT)+D!sC7(7z0C3bwgJ8RWB!i-EN<nTcQzmR4SB09_`NNW$@u8BSy0TW8CaMg7dGxyY~>9dQ2!%GTJY~t9ai<}fU0WnKTMU7V8amXl5=#YVV1#wCvpxG3Su(g*6OT{7xR~Yu8!P)bR33?#!@-#?sL48VkYZss~my$@18$vm~A*TE)-jEUs+Z+9a*vc2t^tRA%5C9|XK~s*4K;{3kkh<9jH2OWUT%Vm}61s>MUIKm8(q=MYUHTaix$X`Uyc8ted0+2#mKc65v8Zp~naJAyCTdL*WYs5TLE<f1iuOFBE~35Psn^?$94WTK@LXVI^`b!=plpgOMV*N&c4UgZ9P)Wqxx=-Gz?hRCU1dO$0!lbrDKGY_453%k2*h}EiJ<K#C{9KiRz?G$ZPr3YccbFRdgS=9D(TtD65$?`QtN>-!0$GP<EKyfvw_00OaVIw@DZCQKFAbA$uw!E2wuq|iFHcNgi6KP+|rP+2qpQar9{FSze9Y>EnlhlE&JY|;buz(F@RC7z0teOeHBDSBWTQSUi=hXal~31-3enBiQORavNNlhsM{VXWyU=oq($nteo+b`rL{cPOo&vL=|slr3fCFRJO?y5A#AyqD)KY2iw#k15qfU}5bvw63;}VWLl~yvIBx9((I=+_WK+EmKcKnABUp;<{_&0>`B^RFkDA**_-HI&Gq`Dp=KG{H<ZST}h*Yw%%H9JWzqkdo>vv8@%D00_T&DdCC)OfpkjB!diq?uW0*ZHYWW-O+f{2o8gUYm9SLWSF$ZxeAo)6bK5`i@E$v8o$SIPa{B=mi&J>vWJC3Y=&aP4r7+W@Mizf;pS@d~N}*n*+E6;eCtLRj~7{iG{f({BV0>?%zF9Y5GP(Q?4_FRkRY`jtqv@Wy~pVUFj+MuE!Fa*iFRhDHirfV|nJJKzbtGa&(`cka$98ine~3{@tNA^wsXkwEoccY}0-PVfp-8qUh8O119ECb+a_pW@BOFI^ApmJbDcj^hi)@&m$HjhT!d4d-T(Inbwq#%<pZqQXe;MIeQ6f&9XbN0+e;W1SJtPaD7OGVb`U9kJ(k`Gy;9-wa6dbkWFAJ4rH1AVh;^DMW*woT_l7v-Wh9A4jUmS7GS>rYv{g`~dz&>qjS}MXYTFsl;8ua8~V4oAKmut97|px0&I%etXDj`f5|}uWnqW^mz;Kn@SElGonDNdfNQeq%QJEiegZi#Q~$LgE3#J#5Q(W=tkos0tw`Wh%obE&vaGZ^rP%>UoOKf{^-6*nnN}tU30C(ymFQz^OhgLl}>7<+5drrR%Q#59F7QTcBxBx%Ch$s*yR5u-^cz27%3Z*(Mp_q=WbF)o+=vbTr`&hqv7$Omd7AX-hAwZ-gvJ6eAxbZlSiRL<B)c6qU{J=i7@I9OnnUF(kT}CgWPDf`=BSIS}fcY{?F(o2^g%{aDA@})BCZb_FZ0*E9S78=_)TjDC2`~mkYwQ-VrHO?`SrgGTEI@XF&ibF$$b!mmKFi*Yx<O0^r}-DzxT-Czc-_;GOCzKtw+DDw6(us=N4=j!gaS!t5a2r1gjtlMmq~x~p&tf_E#S&tAgt1sF0-^I)`w#IosQ`0ga@WR?wK*Sbm}L1xSd;Dk~^zj8{HE>{Xq#<V)gnVXQL|FGzh^oPJ}9#G`>uE=BWy%}c!X=lO$5R+t!Q7e#3%@`c#-6-prBz76&YY5!QV}`&91*b?i;fTOVCy)t~E>`#==+#6kjcOfcxU#eLe!oK`1?9U;odA(RCODzHnG-T3<(y?XhnVKwgSKvyPM|SO4KeV`Dl*@M@umEG<m8xowW*&bbMD2SY+_pe>^Z<4w@cXz{6M)by|^YfZRDUrdCvMHnCTv*ks`v|HD~EVwN`f9L_q<Uyag}Xi&yBt-w!opr>c+IqTmmxuNWLt(MTYl8EY>>&6Qu{nx~IpIn2F;EIK)(2K-Y*I|<kTRNfIAxiONKijW}D>kmoLBx1nZ_t|Jf4H}S9u}YR{pj&(Kyj&D%f%fh-BWqwzkxS0=+cp?|#2|{&1!2$hfe$d|ZAA$%+L!Hb8`=6sad|oEaSi{0-97`ndts7T<MW+qUWo1Tzwv6fd^#&(FP~AyMxoRZyW+`eEt_B~lVhax;IrpxMT&}3YdEE=r@07J^`5EO*{Fkco*4pF#~XyrBlIG~PF1c?m@4g9TG^5hGsfowbu4HZgX0FI;=_%ION$3sHBKV`O%o$1IWtc;S$5t+q09TFAR)|oje857?JXz!LaIfgu-=v4#7c~ah2iuJ2xf^QW&SYe&MS=XzrOxNvu@!6G7!fXT9;VedfeqQXu$9y`T-E+(xj`Uw5bP%_n}7M{K7E@zqCokJk*W+VewtD0O0V3UA1ywm{x1@n^mDM=NRU@QCFB634R0Z>e{<hw1cArbay2kbU`XKuQ(+jY6PZ?{~QQ=br;a~cn2_8X^tU`K5sbf!S=#aJq%O`lfx&c#sQw7h2X4i65Vm*x*=o}I=Grrx0%BKC4ycVUf6Hcj^SOGem3R`5IzR#fxcZH>IgeHRvs{|A6?TLE4=@-Dgg1P;2V>{UmJUHfaE3pd=+}j4)rmbmUr@iVw5DkxAaBknCqzzrhYr_$1^Zn8d?og1VSujdJZFKf3sjZ-+$LSxB@6YDvO%*H~pH(1Bb7R7<r!b8<OxmQ+rpMxff_s4bcT#sqjUpj`C88(hj<o|86?*wMpRQrbxKH9J<u5RI<RqbR3PN623!jsA-Dn24=Nlk@iWTrq^9zEEy`!1m3|-a00}Nxr@Sh(A>Fg@5lYPy48|Us3}CRv5-EqU&+)nPWZ{ql+_K`-RUsJ{^V#XP#c)TAxX`0Q!NcV((KuVR6mP@?&O{Pv;oqxx}!cI1g6cJE+&=Ptrj0#2<Ypiw{NdfiNxj(uF3CZaoC?eYedEkF2(6uz&SgluvGSk0hQ^-D^gpQhAS{|)MEqPc%42+CV)3YL^#A0W9^uxK0d;!^HLDsa`Q2bJw1_*`isI3RHxE;u*pv}b!XlTh(>U*`GHCjK+1GFg9s+yIJ6G8ri!Ni@bhh7*;HH{;xz5IR`o+b2X;{<rzcCMZy2|o@EkcZV#Ff4&*5OP*N#RgmK#?*2jOx8p(KcHjOd}NO+5t`se1GWAi9o;<@i^`EB@&${0gdV4~eT})(m2^lN=FoA3;{+yBh#ob@B#><sAeE5bf0H>HZk3kI#i1WVc0hF=BJ=2eOlRv)7M73~!$W4VKA+@SRzEbGb{vnW+(en>^=fF|)wx$}G5&f(IA11w_7uddc3ebFw{&7Ib|8;i;;y1G;>%xj<M(PQvH`414|fMzALN2#ner(2JLBnBi!e7hF?73UGs)sV>(J^>R_G0YmleI4A%!ku&k0)aXF?e_k3H(8XoRceAHsn7)lBj`)C$a7y0L7ipdLn|#0!QlGxOrQND?Nn$J#a)>*Ddw0r~L|Z_!W8<J4HgvxEaUl#GVnivLYw!6yfDDPw`U)WVS2cDt&7<FWha39i5|@V7>Y0w_@Oh;z^Q6_eTBf=~2_nPy9U0O#99rWTL@Ipz*lo>yVI#_^bn{3U&GfUBAm|@l$Vy^ZN|-y9oHy+7$j_-7w+Rj-!$$;e(jl#h>q!d*_1FPfgq$1XMi6nLb6et81D>cXC?Q3NzGz}=l;6L>emb(7#qfej3Rt2WeOOvQkIv#5;%OHpyKVt{%K_LO$G5W5<f-w-rqcahAq{)^<kLD;7tiBWO#q2O-8qF?R-1J{Joh9x{V%AGAv^vdL{?WzJ@ZfoZ}lUC$iyK6`sc9DS3@E|uNRdhNVX9H5sa<et0d?f#-eCu4L%G6{{<-aMK{x`tXBJQu;YCo^L}fnIy*o}4GR;6NP*yeM%)kqT;pn7w%TycJ)qMphUQcrKV!R9V#QbODg*$GN<6e85&>jrqqK1bOmVV0Drl!{eMLyrA&fi6<mDMKAmFp4Z7XYBn|-x$n)!oh0Lw842}%*3FlN1Z-R+|m<<;5Z>Qm${@0cnIUT;{$OL49|dd;LLy>d2ii*OBSrPyv%uz7-iC7)S%>rYb0METoN^TSqPnWb;>Ko(a%+^w7jsTf1p9yO753}KD>S$hFm(?vr=we1~d15-y8ncfu*5W7ru=n_JMfssO<N0D<Q-hosjpVcU4dFL3ugj^lN+@?c#GnedK21GM(!ECT}S_Coblg*OJZxK4TS`9k{IX^o;vsAN2f%Ki8Qf>J*QRXP9FeNP(nMfp0Wj7<cv1Ut+>^;jeC-!<r^)KOTYDD*3xWj-<a3$urMm<<fd5+N*{xB723$#Nl(lP!a-7ka%=y;IX4m^!qLk9qm&B~7@d|-7N%h6bG8$iU;Rx!peM?i~rT@kQk*P#XxE;7N4Q&Z3fI|s<yD&`aDqNe8j3l;J(O|10Osp>aBlO?J8UNI{;2-kU=eYCn&F{!>?l303Zc2s@XtuoeX1=^6wLHxB^=Y)1w{l=4%+JMFA_E&Xa{Z@@TmqvM9TA_nBk8Fv+fQu1hwm$D86|A!niW~ax$^47?)9Z&lXmuF8o|&)ocF01fB7V$b0qmyXO4sQ*hyjUqJ8@FH?xYUgs2hTE?YYi;lwX|uhdNngX`^EHat?Li0}^38!<O^j23;u>kgIo*9+T6KWqePT7rlQnz1#rR$9@V==_&(H4_~`;T^hTSsU4ES7Wf$MA`p<LPB#a=|IhiXn|v}Fc9K{LX_hS|{Pn1hbrNZLx?DVUG9d0=UU?C7gD7J;9*;Z1#C62->q#%e|5Cayb*y3Fo_)j-G*<Hs#i9*|@d$b$u5CoNFy<m|@U=rb&OW!WK~Q@SNd|d@769%cNS#eq(q9!I0&*dH`xz83J&x^Dla*Y`POFB6hTUOu#QqjLB2upsq9n;zec!dB5^-JP6n4tGQ-3jQjQw6dP$?R}WZQ%GaIltM$!ca?f)XL*9!E*UjG<B~!&Opg+=&2d^^SG3&(*xosa3p}U$<uYB=E#Y<>t!_PtsULchHYx`hR~*SN|zFF2LMOl7z3^O9EzgE}VM}x9R$iIppHv?I9|s^d0HI{d8TJ)N#?V>dC)d;XFq2TNh{prt5@?Z7p$bu|$HLCmeM$g15piI2p0N-;!wRTHF7UOOwfD7e|!KM-zco;DaKh1}y$KrImcOb1y$_w4?<L+cq3VST+W`vueu?RZ3Gj4>5g%4yuvVVJ0cM5V#P*%zkTKmiHeV$_bXp2zj0r3sB5ud=#zdWGvD7p8WtB_{QRFP5o_*2q7*${4|(5%-uT)N3^eiNmrdA>5MT5uc01f<|b;2K+vItd9pw|c)M_S(RtCRHeibhRy5BPYw?=CV2WB!8Q04bfXHm5i_7vJMS7yvFlUVPJL%%C?OHlE>?ZW*j~zScDP%^Bu%>9UJ*3`{GmT8haac$=_QuI8CH==_-OF`gg6Yv9C;6-;jN4Pl3cW<#6Gz(hCy2d1GdK?nJ+JsBh31AH*{Yac@_{s{$PEc+{*7!OM;m{9*fbOz2WI#D9FS~rO5`t;#<llAx`?IgqqA5O-ru$1w+imfYGkZwsg+!;)lC4f?XoEDoPYiaVy@<DF~&gA&(*PzjmUzv>5Q5cj8IU=&*?4WkDDPKu_qtA&@FpBP0!V9CtojCE7JqFd1IgDUkkOxQhWlg#wyJMUQJ+ioA$Q}EF0b!oKd&Vy)-1v9MJC<J6><cNeel^wqj+KI8uP888d-NKS>~FhOa2D97Mq~kVIaleAk1a+Zss>uj2_tB6N6?W1INRIoID7tU-7PDajdhXH_A~E`(56&DizwbQsuoLM{p6N+#Ekv)kPeL@w;cBbU&UuEUqL#P667k>#VDN|o;{gwWkf4k0R?WVJKZceL&Tky&TY8Vma*vKz01o8o?2%Plo&E}1|GS1WMsB*q`IPI8iImc(0uBZxrs;#YFs<)EhYv`T00v^rouc%5{t;dkPTMf;H;_n`*OX!!V5!mKQwla??k!6S7bKf9~%h_lT>_-U%wz-CZbqOuHOhxrNdbEoLlNBIA}Mu>+p8zGdt>{bclgl#LVwxm#8iDB^$Rman`)!xoU3_Kw5WhtV2g_>ADtIL7kPE-(Nmz4?dUY!YkrFxyg5^9lb2`{5*F-@|93o}lzKzMd<yvo+q#y<zRA&eVLH7j)>KyZnpA`bQL8Y<|Sn89e`U1vinQ?3ngNlQif#20a6UMk4hRU6TkSl4=^o1CZ!bCA_x`EWmph|AWD%^!38W~MLDlP3Eu8`vu3Dc@~;$WWQcyQ$rfTKl@zhB+A-&1(-QDKI-SPdp&xr`$P`ya$nV@=(ei0?jOYsMO5VAF%m=K~Q%~u3%BMYrdt|i(K6NQdWkp9)Btt%X|eCq)Wr>&8>0|OAulVr*$%Bx=h63U2LGHgyaXoQ&+L6TKI}Bs`KhbAiNjl6kaNXqUCu!XzV?K8nu?f(oSoOsM1eXxe>GP5Zo6Cz$8DS-Wr5`k%|2lK|u$Ju2MuN<KwKBaN)!o)OfY*az&yaQeltrbVR~}548|*4r44^7|lJxdE+z-N1Ug`Qev!>YY1Y=P26voXqGEWmr90C+MCwcHKgn{(B1R}4N(oNkfK0BwAN~X(SE{T=hBcH1oD%+F7i=pcr<w)gb`DxN*m*JYEx&zr~OBjv~lfpmU>xfg5k;EQMvs{8LhkdqBUR)i_`IyKbphj7#Q*)i|sc=02yY}z(Sqz|HyZuzBBUqAA>od`1mTz;QD)y0Kp5@4eNNdr5jSk6UUI>%>$eNat8k<;hLZEq`I2TRhcEdY!wu95H7<?y3bn5wc>`vREt7n-H=Phhz+?0!<wJNqJ^#@0vJW-Ly~Dni?&1E9SX5c&12S7wQ4pvHaTcj@eLSMAba@+3Dr7zHBXF5>2M2@%`vHs-r|!(B4WI;uLv6}8<~5DQ!4+10|d0yB<_uYp7fzAFBS1+Jjg-O*wUp`w7N7QS*dgrk{*m9DLQ2*rlAobIfSau!G^xAe3~oBf>!8ridgVYZ<o8$LrlrI{~)B~!X3Hp`GW5|tj>(%f=*8T_IC&qHv>JhA6rlwgA0NRUiYs-=5GiRPeHwj5dy$@7iKd(t&1nwbKnM?Iv1w8Nrf$-Sa*tvmz<g%$ipLLK}j+re2*J{t2X<*B__dJ1a1WPkA%pa23j?UM^Ey6(SCk5E7eml`~8ds_7MDQ`k`~E>wS<SIhP36Zv_Jr;Iw@-vvczMmlC8c(gHR804lFtg)KW^b)l)gX^Ls)xViBl*bUp7LPzY}(J|piIGz#6W|f#lf1ms&2^^~%DU5ILqhHfX-DUWTGrp%n*$_Y{B=qCzU2$5Kf+SpI8eSlI_*`!odEc1^2`e~`pvB=&N?wwspNzMV!eXe8c0wM{p-J5Y-O0n1WpJ+;@@31U!E<v;KK!B#7k{_x2sD%Q>Ct`x?^j#xE8rM(nUo6_{G?-e+KFFmmtnxIHaqijMp=b&5+G!kht%h+Wbrv_u@`pvV{HD?A^ObDn41^aXr+Qq`DhEONoAc^K|#4mR~K8X1N%Ll-hdI&cP77yNdgFOEn~qSLPQ;l0sPp_v7IvzM7kRj{w45oO7!<hdG%^?3&JJoy6BwBSKw%Np;R*UkiwJi7iFO~jr{ctnsSbahMY8X`&+piq@R_~)w5rMGtNOC@|>SPv<?yTP2$w-dIKr9W!L{14q+t{>9;Xc4>&`-pj$eR4MJHZ7o1aL7bu>tt?9aYI(>nN7Dg3p<8z7`JQ7U0{F~{W_aL~psWS?qVJk*Qd}7Zp`eBVfknfGd`0j;Mq)Y8KQ%vb6(PSrb+zg5w)O$;enuP!G1Emb7hFU%9?bp|>Xx$18kkrb6<f!|Xx#_k6wug>+`BXqIn0+FNr(o|DiaEZPEHh!2Y(Hu)ft}pZem<B>IIZHwX9&6p+<o24_dS+`pfGO9!rw=5QiMt2Ym3~VG{h9fU&g<cFZ}ea<h4+`Kti;<X^DxFl|wD9*RQ9IcmCh-fj}4x@MA!4BK9{+Ic--dsMq~2YMbIqu%?;EtxEMh7zOvTO9W03u!1LyDR8>2UitWU&<Bi!GdyM%p{Y`EhNyyJse-Cb4;{hPh)0DnBrFA7m5b15ilySG4>ls`SuY%DfjUO{r#^!Rr(hoQ!8Fp0zTi(E6I6JV@ly<)?v_=|!vAFwS;VzbLVUGptQpWu<zl?Y$5>~ZDZmF0qd?NvRs$RTQNHMFY&maNrEf#}MRR*nC=$NY8Qj#Nvt%)0V$3!?(j+FyRadK`I7Z1V!3)=83EPHnpGt5JFzeXwKMh<El021ttP$^aH9rm5F-d1bB>yI1Rk>yctThao+8c_)_ADOLHAuQ*Cn$wE?q)W~QShi1!XHhP;WDP82N;#T1pTdiGXY&e>X`{qTOWnUTcXt?j8re3x%+RnA$%c{UzkMfC%hHGBm*$c;nmYsJOSUMMyw-S0_kNV!Qx-ltk<WW7<)t=$__)y3UvzI+AUp`Pz0yn4%+6EzY-doQDp7(fl;g>4M*z-9q9MY!e^KZbdU$FvWf8WYOuPe5fGIja?JP6q4popI$Hi+ov33dWmu<*nkZlpHoS&R2Ysy{_8o-s_&#2HnF$ed`3~6l{)ep_7Y#g#;cz1%GCw;!E}tKfkoG+S<3++Gf6*j!^nKCgj&g{ZuN#L>h#(<5*bT1gquYT3Zky1-o`>8-CbDi6|MpZG%4uyYY2nbHw084Unx@&O5kyo_#c8-FwGdpnAmu;#to&<7e&!%yc@*Zn`fOaQoj+9VHB2JbNSvVnX>;Hmz>eA2^;8v_pRqH~sASM?0$+OB{2z%cZ@DgV*_gbM{c209ynp#BAH?#$s`BoR;U-wk-1bRT_Ng(jpU)K$>I!}3X#oX!sw_uY;}nZcX=?M(h7v}Y*%9=>ipJv3VnHxGUtKkLNFG}Cd!IzM@ImI?N+JZP(qDgo)8UzjVYLKl4T3!KS-#ZwC%eUi4`<`9;rcZf1EO7w`tsFi4z6O=wv*T}^a}tJShWu}N4A|J*{C8dmO@t<<WlMOf=%Q_ml5BWCt+(?_vjdDI_mzb6=n6<CnLJ7e~Up}J5SCjPlsf7T>!u!ql#rc&?$ofVm>LtL6TzTKtD<&P)4r2QdO9RabA@qrm|qQPUam(vVo<T*i&8oKPK~J=kstJ1s+6i)HU{w#=9f1?q1EbC&wI#d8YW1^0M~=7tR2u_Io<f*dmO)s1n@@L=j2~6UhABG6rL^vGU-2R{K_t^(rEoMHzTq0UQ+Ywk+!2e{Y2HjL(xnelD&=2y0loi19dj-oVA+xqAYG5rNT!V{;<)s)yDvbl;z|q9mTy=!*C%T_Ktf_aWSOn2{Y<fTjk|0`Goyz-72qW~&0o-jaA12zsZn+Q^72rUNeL%xaSZ%AJF#5@93ab!`&EplY+=i@D6;LZlS7m3BvHJ)VG5hhMKdCHc&O&<cZCVmPt@|Bt1`(JR$)50BCA;{f=hQi#f(Q2`OI^U(h5H@O8QDjooV>EnR;)2E8vEyax8a0nweF8!D|4y?tcpX%CDuoieXlas602z+BNDrIskU<WBuXq-gZkCHH0Y!=_JvcF6_Fg=r3k`lkapR!fcR;5M+Ayb=P_)P8*y&SR<T9QO7%H)_9b`Vb&ROBYS)u_A%7o*LFQ6ghDpH<%a<u$Yg4*e<xq3j04uQd*CnKHS(iBI~Zs8%|Ury)WU&iK6=xm$vQb|QZvMHQ<2=zoZ{{)yd~C15S0c{ckKq;5<Ci6MDXs|ySVvM62&rGsG_Igxjj05<psQVLpGA${NhFqCjGX5BD7Uy3R4**8PD-F!Q+0vh~v9a^!iQ2Rm1!`fAcLLS$V0zkgs=8sLdEJOAKXbe|tM@I`_srkF2`)#r8UpB1wS|Vp$Y{)Qca|@cp@C7I&<;fueOtAf|)8H6bX@VhiXyYKj;n7N2AuAY3Y)h0hZc(8Xe!54*rruCngTQLMzigREYUo2Mzr14-o}hL%Z*^6PeCWtfZorsHmD^rsJPgem>(<2pYAHtaEV<5bgk>Xw-m9FNV#cY2F!;aMAEUh=qG(0I%pe(BcI?uDW^yebYgwDW_Nc60+yYj2QtRV)BT1x}i|h~&ByPGe53){tPfiWSmdVfmc0t?8m1164mlLC5V=>PjYO$a_RLL$$rEdfHn|A8%8DU!OaHW^oagW5dTl*Wnlq{mBDcW<aHtf9>niX8&iZKU%{)Em>e?kW}{)ePf536G>0d&#?jW;PQoLlx{U^o@M4;8pfto83Wv~V3r*=Hc2j%<W+!pr{&j2&xfT462oQ7`1G_xmfK>d!BDmF$nFik58mX*Rx?vwaNGn#;dJh=5XoWPpI9ku2Fg9%!>^JnVyCj4fgr1_`QcDaX^&IM|lop&wM=FWrawki8!g^q7Qem_Zb|3tiizfFtW+7zlBlOcLHhGQBs2b}%trQS6r#huYcZaR^yc?~9XV*viOQhxf^U9Ar1_d<oFNWjvPO;0+XQy(D_)zGj{-H=AB_>fC0!qANm%7(SEm2M-<|TQ>zOofG@A0d>YvamBAK$<21yE+v&;jRN)(m^tooQ1}RLc<@5Hri9{yU=hk4Q!`?!?LR#=F<Q0`NE}vYs19KSDDly;)SpnrEl>9}WY!jZkE)xCX8vfbFdUqEqZe;pNC*seTr9NH)s9Cs^Vud*<){rEEl(7#&kCN%D>YB-)jk3J<y&1DGk_fwHMgxHp~sJz!cNJI?yl*f^|WNpwI8fFcpL*#tojp4Uw}Os1-K{A2N$hPhvpU&JXn@t^mc}eD0+<^Mjdv-go=G^M=%VEuEa>)jz0LbhzF%EBL{T8lbIq66*~DQff*vC#klCzMkzWDl<+(-BF13gEYW@%HGv7v&lH!4a9_M;5pwQeQ{u+HLQZUebIkJ_pKi3UblFi=G4bKjK8%&eE2A0CkI-qU9p3|m;t+Pd|JmLMK$hJuQ3v5g+$^1(Z^IIW*K!v))ig0h?{GV*9y$&&5jgZ?Iro({0Q&#>0=Gfck?=>iH74({=YP;v*VJ}uMp?*wQv^qVSU&w-JMsN|%@GVzF1eWN=?WnHM7Elia|H)Nz53(NjJGBNS1m)5Y^cxmS_o3{0sOhd&Lhd37Rw9^3$YH?8|wi^U0Cj!M(21><+GaytoV88#Sz~c5xJvs8ssCVR4E~`Nee-@tOaKz+FHHUl+>yxG<=<PQE*ycfdzOk;$oQ;F3n+BV65@)Qa5i(|EiNH>N=kWIX!B`gh;~@Yk80^M(h1fN(~!pLrE38Zn|9^zg*G`!ul4<3L{~75L#CZ8mgxDX9srWajjU|WkC+F0Ibsl@fa|YKAaIe{t}0PGGojKe8*o-cw1+dyt-IF@WYH@X$ed`Iy=LyOTt9B@daopM;Ys<8KDwF2T~euK?U1EG4Uj*CgNPTLxvc%j3=f$a}NJZM)sT)w`}v)Mk@hQL4(~ua`e9;{^x$f$RL4?9o~%*3FubFlQ1U3K6E+z7RRiZkbI$MQ=w8N8W4tBoSk4p*rTR(8;uV*dOK~S+s-uRAB15U>+W09Ox{G8nx(*TA|_7_(Z2f0Gllk4Nluw4mV*7DNoy_tVbJnZRV<sES7mKPxHxWDhUHPKv9SyW`5T>(Dswgjc{YJRl=~F^@{%4X^nE!&1QLn-M;H<iin1tC)bTR9I=F^Pc*O-&?`u&jXr0#;qS5y+E3LC<r0Ze+bSK9#ubB7kItlrI{*i9BGgz9-0_7sI8nsj%Mp4b-!z+ELgjkV^I3wt1CvYPzFKn-R(~UXlq(<Kp&9(+rOPJ<rg@5&_Nmgy;356pdy->?Dscy&U*4f`2JMpZ~C@yh%VD+oB`x5C(`g{F<BneX7{{{cI@okpJD65nT0fCOSY=vtJd=S_2#NU)7xpM@;x5{kC3si})aOcJp_WwWig_EHh_C*gpT<jY>4QiH<2rOAlf#m~9_-iqpJw{teB{Q$Xxx{!023GAY<zgV;N)EypCcwWoGj=FnW=3^kd3sF;oguYcN5gRpcc3vaX=PC<;S+_Ve>un%JB3?%GikGKJ!ghy;A6bi^*$tRkry?~Y6}znA89dK5_u;?eRLsfcFQ^lnDm$h!#;aWcGzm-pXHJeGs&*(M-airtwIG$q_!pSi3YV1OS)`1(q4ngBl>^TUEMw+SKc#pDTRd3dFG2URAuY6W6uyYgiy*uymflB8hOujQ{+h&6DG0IMF#9AT7_N>kqEQI+)Qwx3+<cG<V!tvHlkAmkNfonLP8F0wI||LX)jnxb(O&^=iiHPw5O7j2z?lK#%ZBS9TmO}6R#FUtmkueIW#;|l&9ZXh%)Kv=BCS57EMj`4Hu|J@Tl5J<5e&|W2^zwG6W%6T8n&xO5$w3e)I*x0VvJ~w-EppUEVP%5fDD-u=1q*<bV_@?>?__S`tPV6ox)PPUnlNU8y4~MgpG!!@f*ewvA!ojv&jOW<|YYb6ZW2vfbx@e${?6Pf-EX)1Pc$q=*+A;>i@iiAYrKEi2|cJq`4Okeyo?kLvJ12o0;I+i>mDPd~-N-s#pyzx$l|z3J+*nRH%cX^T=6NQ@`Cuf_E|skos0h-!>#*L~UZ(jftBx)1@vf->+xdzKJL)7nzHrSP%4>{?Fu5yy_55abaxqP6Q#oBHw~k;>Ltv&$r8Nm<}9*?P`6Hi^e5=ci`2960s1tjhIXNq0;mQrK~Hu40$I4q)7=+i+@Pbvyj*lhis_e}YVE2E?Q>t;JY*>Y|f#Gw{j(;Y257jpoFl<jQRyF+E#gKLb}<*rIuiMTPUcXwOBgvZ`ZxV*GuU9gq9g<4v%eeqBooHv86%LboUWAR9b4yjQv4GJ9~z@M-GHHqbuYzXIMcH+Wq$AewmvSAAfccgq9)?}0K@eV^%6OMy-+A{f=Z7OV^W3m4Qgb=X6Bc~a$uUf+f+_k2T02*RTPs{9^ClBH|MG#!Xvr??6luFPa{?CWU}g`Y|(<#CW2<viq45%i23IxGv&J8}rV7Qm(5*AGwzf`AQ(&0TOfgC@bUu$$(R3@)rC;Y76z_oH6ZKfg`{kp%Ne$LeZ%*&10t;d&+dtbmZyuFxZ*Pli#zcj^4)5!LpzC`a56UOehlK_4lt=|ASuOj(wE#u+5m7k*kz%U2*xJN{(j_aW5twS*aF0eD=FbY}HcIIg*tw}u2YY);!fbLp`R(n^tnAH|PEk!j2INdlt6XxFdvm{3b%4;(75*G03;3^zR*Nz(d<sW9dL)I0Gzs7=A`sr+aFZDmU65FC#(ijMvl3oR==2g;W;1*Z>>33Zr2X`bsoxdK3ywnH=gUO_UL4Ol|&cR1w;`8MKwm8*B|mL-Q7Y;uTcHHVE_7?3q^r^LQZ^Hl{uY*nZ?^QypT>Aq~8Lfc9Pj*Z&O^b;7Eh-2W8aI0cFn=yid%8UuL0sN2P+3?wx+7K5T{56kap6sP*2@=dyDsia3)KZ;O9!x$JLtv{cbPO04W$yZ_A>t)2JGyw1;}RZJY)n=Eq@|;R6Gs#t@O@;u>5kC`3}O;Skb??z&?SW9930OF8ciHwt<MLyDMq<nF_+Ra1%hvePagy!vgp3^c!7vU|1^P%BwAZ2DHzBOgfHsUjG<@{EuiYv$W#>r<<s$ce~A<edjPIrC7$nC`FLxcOk{!JyAvPK2v`TCj-4I|<qG1-E1QbK!r15p=S(_j**vSi++O$MS39&oq#!P&d3zyLw2c>=LXCu6#hC>>5ob^R;oGymMe_=dXcKQ7>G~u>_ptzE_SDWuZ^WH#p4lYgIfbAm5jg0G5--Wft@z5)$(n&P3u<NQUEb|a8R<VfMJN+Z=U0#!)ZvGL>bJfHa&l!*zzJi(*Xb;wa>q`=PEZe~W>AXVOhTK1TuE^w1VRRZvM-i-40~d~_%VnAK%u@ode1zrk+@B=eyfq=w>kCMt;JIC{dlOfxBkWSxC@5?xTPf~E@yAd)~upzVot{nWK^ZF^yJ_9Sfyj|F)TS&A{%S$Zg^A9Y~b6<$=i@qO6weTDnx^jG||jEc+^h{1~Umm<k%Xbd~TD?0R54dycaGKJW^*&>Q-{25klYC_wHyDc0nEQ8&fSjFsz=58Kv0cU4cx_lrfCy&;Vt$rqf<5_I75zPoG6q?3tCH>m6VLmRmd$zZ}c!Wl6DXR5sh*2}Q91&gpgOskW0y-GRsF;)Tg2qoJ7eh4q6+eJCgOKB-;fZ*G|^3O8tyKo}O}JL_{`f?^`vgjgczMVZ_+nLs?NXNbn83YC0hJcB8DYBK}MioWn6uEGu(8BsAvB?-}K8=1LKtia4DK|_1tMuJuehOt#BY=qGSv@qe{gBsPl%t=iphGmM=_l(U_QnD~cN>Qa<gi(dDGvM{Jk*MrfEMuZh^Bu8-fK&imXj{VyXqA2ETB3a`sNOF@bCuEoW5SAEUYOtuw%nk2CJ=mO_{iSql2|o`jcL~S?vtpc4m73jcK)e6COhK-RbO(lA@C^Soko2n{(nJ4pS}mfNLhMp1^USYm*y9QsjIs!xC(u=)f$wcjk9Q>m#PLHD-t@JZ2&*p9_<aJ#uz-<fKcMcTg^6YU6vnw5b+x6W{_ONkpQcO%gx&`SJL1b8c4Z@$|Sh4dw)dgPG9o0!%}TrC_L-nsE~Kc-(3Cz>+9Epjip=&<!%e__t_tI9`~T8>_jV|30<YV{p2870*NeZKHqJvWx;CHQ#;CNdZEm?9rRq(B@}>;2_v^p1PUdZEiFHF>!2`Haw3WgFPHPMbdgA)4=1fLNa5i?C?3*oWz<9)sn|eEq>&USeBmh-ff%lz>I2Jz^xC36J<EgmR#pcx(m)K$Enng`N{zh1K00G}DxtDD$C?1blDvcx<ltVc6Xo3!ni5+o?56P?Ipw?^V+cnh+Hz{KpR&Z2?X2h4z(2!v6qcL#!=lt>AbrL>5EUz*du{GSCf-sZsnak$uyentAw5viUWA+%?!U>@H?L|<C-7`$o$<}^b4jRcYcFUrUj07)%W4|t!eBOpcaoJnYIDYr?<aBv02YyBUc8l<tq^1-<r~8WM`mErUz*XTh(3W{YhYC8x^K*%e(5P<ku<8#I7g1V44;IpYJ3_w9@phzj3N=%-}!TuJwbr1CMw9`90F%||4(3xR>cXAZ#HrGXSSbQGD?FJqy~neNeHEZUJsYx(%%zOLW3%5V-6{ZG^RGryPM{A3A9<qlwIc7%hn`|0o7~;Ir4V06hhF-#yr>EwMgtnslqvDj;~~wS1f|DZ_Ho-IV&#hnredhCR)Kkxg!uuL{0TB3f}!Ycm7yC(E>8iBseN{x}L#Z<k&Cq;^pn7AU=O8iW8|FGH}GX(N}n9IRrngmOnL~@_^4KMuG!!aT8ml14sX;kxU#uo;nBOZsv>`I(WCE03Zeb)%+sI)!M8CeZL7OC=ZoLAOiTDhQ5SCL0^gy!9P65v5PMJowh=>ptD<V&}@WN6F+1CdwHG!F__DHa@g+{2>wVka-gvI2X&p=bP_O0yfJ;PjK49=RIv@6)|HT5>n*w(a4^4CsxHKB!VQ*p6?j6vU2S!|Z<&Wt3)=MZ$+sW86$qBOk=3=RtGF^Ep8-1B(FS~5r4Zg5ygX&_IDp7eq5%){Tvs#0&9@p)an2#}n9p}>rIwK_IyRWOrVlG$qT=Z?ebPMR&*}(A(u3CQv%hz}Q^;VHazFnGb<?S4D>l%rqr>C)Q{3y`f{Qfs`I0+xL&bhWj8>$QZO{|%Btdz9m=qi5GOTb7FeWQCGA_-3xJf>^b3I9!8?6kpnJ}v`z!Fn=RIusI{;v=YE_NFLfisd0r0M^x;6QQ8)+x;F0<YCsCCh-y8Fm4aDqrod=#*pw9Pq=FKh)Ahj*X)kStvt0**b97?v+pNtNF|@s_dTVpa3kIZrhucBfE~d03D4bNG4wlC2r9$WB#y;Y!>$(@Rzz!m0=Ev5CxO)D3D`cO~^PT2^Be6I26b@k6<CqjW=;B;RQuouFDqQv_m$dpBY`0#lNB-q@jKRA%EC~@dc*c5i5oztpakDu%7e`Cp4loAZIsNp4-Qhdd*S02%5{{#E4;?<Q=0BFFOpQs;SQshis7RT`H(TnUl&0O*p1<am7*a8=zHxTKF`xS@*@_y;4i30D=mMd6RCRARd5?C18V{&=1~O_=QuKQ-+D0#R;k~mso&^W(Q7Q3<H6Hg+*$x+DdNnL+mmLGBkZ~m$-Sf1MH-AGO`Uh?S!P9ppyVVtl187DNgloKy*0U*5x#;QhRH-Too@LXUDSD7)r@~GORVf-$p5p5jJo<`pDJ85XPEtK0RIVeCk~EloPB#cA5HwDEy;<VYqW+0#szC)tA7Js&4R>a+4fn-W<!wkV<-fc_~hH_sjBtrENSV35tKAt#fz3&-`+}*M%QKL({lEg>jX!5?uG-$lG)D6+I`p!d#$M;puyp0ZuYJGeO(CL!krtuhnrFS`gBSO1^$pHIiU)=GBr;_Tiq%=I;A<=gTIp2_ui!C(HVusjGfFSFqAsfO3_C)Dm4}n9{jq9^4*=7=(Pwff6GSPHK1R#~6MVJmYA{Qai&<rUI<i9NUk%Ho&5^3+86GwiB~Md8oml_OuZAT?KzZn770I2Jd-W0#qeNSMTVn9W{IC3BrlVmR*UUNw!CEn1PGTBY!~Vjl2)4R4BF6@Z(?z98PGMJm&-CEO*B{z51Y{=+sJmcbR|Jh0KS#(w#Mb5@&ih0po4BGQ{X%|L_1bBx4NZ0FomG;63G8!!(cIbj`;+(xCEu9CH>kvh<jW9Kaaj4oCo^%L}7uXR(U2l;R@_J_cqA8UK7jBWd^}FOBgNY*?}wel@2x4abrSRL~>U7M=G7l_KZe3k$s?U=RRUg)6`J_FQddstXY4kmAt-e2*<NO6h;mUO-UjB=*|D$1whJ<F<ha#2kvb!sd9HI~W@@;mxg=IzavmVNDFvkivE2*|44iH;e~wte4~#Nc#IWNek8^7d>tB_e8}r#p3K&Wxodj^Z-d$I@J`cU}G@s!02AQ=KI^^N0|I$r4_Quz0@NjWm<;Y#P@3WYKFPYJfz~D0k)w5gV%5qxy0towqZs7X;5Q0+K~RQDx<xlM5x}uRX4bIiGdbgBMry@ZeFA&C$9=5H59G^!KM-ou2)gh1jQIKSAp1%_uu5h)o_a)HY<Ti((#$BDvaId7UoGkH}k<_cvr-zHi+3g**PVhOLu##`V4O=QNK6HQ03Wfi%-*d6f(&JgTk3!$72zT_!I_W8$Nvp>PnS#@)suJ%Ir3<^1VtW5`ebEDQKCRh39rQ*v`n4wHdc{;W_hxGYVc@T<K!iS4Ky?P6E6qyhq862sm|E@u58K*MX3sDSI><#gT(Ok>&AUSL~pCFcD+StbVSEcJ)yaqpMJt&!Suw6T8F3QtSmNm75rr%5cIXU&i{9Jj<oTubG}e00x?%j&&?V)p*tDU)%<84vPUB*TTpMWQ%nX+Xwl4)A-!Rt0ub1*(j<CF4M0jW;`$Mf^A*4b#5ueaEBtbqskU~uMCX#y3Q;81tHdlW+P8~0N*fm<j|}_X?+G!6=Lo>Aq;A6z#<R>)Q~LUTQkNo1tdQ3gdT&_3s!>Z1d1p``%|QNeG^))5l$g(Nv@lL4@@#&8@&fonXhjA#<~x%dU#haYjzfEQFI&h-Ic?z{h|Ey=TT4{x2r%T*4d*@D|>8oG!gw5G|GHKSnmf7vKHWF8P56j&bf>jo^2M_&4nLf7wSu>Bc}_cEk-KlxP2@tfNKXBq7dS!Fnko$dPEHl!sLP%uTQ5xGn-Jh0}A$>*~_=*=e<<Mr+cHfqHAX_+T)g}*(>A>`@0!=QZJ#39j&zZ<AIMUy4^s!C)_R!s_KHN$S;&!^LZ7~T$%K2y;5iS9PvCP2#ZW@?`#1h2NDq7LpHAPDLpe!#tU%_er?BnH|tn)y78|T;$%5}>I@L%?jbgXIXFM@>cwWfCCw-Lsnj4D5Q;y80f#<eV6R859~)7zzDufRpf(4DFu~A59mi)i8(2@(?5nUl!19egY-sW0v4Xk?1wNVr#(K4XkTupR_#L|~fpZ-YiQ_c!bA3pFvr?Nr!N?I)cxIucxq}h>Ix8i7g({w;@I}K3Q1|57YS4j!ScuJ*aoum3kF!Ak4+>s_OBLw8!AF@qR#4z0mJ?lLXNf!lBx4ffFwsk+;5nfryQzC75#P@a!OcNUyVwx%+1P?ah`?2}yxSc1^q)K4mZGe7W>5*@sPePa18+L~%E$>McGc7EXuDnV0?y)>)-&BUZ2c8>A(G75$5wL2`4C;7VvT>d8wEJArTLT3({#0_IxHDsKB1)*&}DKjE<)mD1Y=K(E5)mg=mAY1G_V4P30$U+e06Jdpba1{9XK<}bPy2A0*X3FLk(Ei<+?%u!gmSf&4`L1wo9bb0U1zhknu7?oPzY@oI51crMdIKE>kV_Q9k`q#Iurw8JQ=xJC>(XG3gRFrUJE<#Sz|9_GUa}v~J025Gf7M@NwQqyJzRsD<&FB#jKc=Rlijig<krni<nRuWUf?JVj7F~n0blEtX<#;hpkK7Woc$=-J@xr(Fq>2%`S3W0y<1b(~0S28fXUJG@dctuMkkcdkYD1#!_5SW0R8{Bz;AxYa7vuAqW{Ak<f`uk2Fe}1ZWMyKwHGp&1f6kWbn)1olniHs}+Qh&P&RSO0;HHxtihBc8~DX!ZcxQL?+4)7onrd^$Tx;)e}{L26+3Skaoe~QDx)BoLUqWBkSFnV!)Q`NMCAlbMtlk%dCqe^%gQIn|-6n;V23LD6kG&kz}VBIX?Q8q?6;Q+*$YO?j5Dvz&2ER38oJqJz)n-$A@Fu8J&j@0LB*E_o<Dc?1g}i;&9nBuoAv-KBn8RfnDZO1o$!?DW(atiNO%ZY<UmECpH!q{qA2Uuj5&U>U^gupO$tUPais{Nn|nld3P4M>hBV?{;@Y5_tCTG7H17Z$DX=Y2%<x@NIBHsHNdpvmA@UO5oaWco3XuZ)LWO#tia^^tn(E)6R=4j8^a9mbWEK`8#am>@oG_{8pV8I%`dPxg+fRyb1INU)E$+Ngv<A6F+{9|RRHyg;@RPvrIRL5Y^JAlEfWTkE-d11Is{?VQ2B>-;o-6903`Oet(wADS)dRBV}3M+d5cGg5$8@HP{V^2IOuOk9Ly>hW~tq&KlSeGOZ|ctDDgISqUcvwMPUa?!zkaOE>#M4fdy4o92qU5&eIJTY-sC;6*L1yUf=g?_7AVrogvX=ZaGx^(d;!7;6nLGAo+(Sx7wmO70U2+)P>hB$d=yqiHPp+C>u%>4WVl&k?<cve#ejpmEwOmK9f}DL&hRsrUxhZ9Q=u~hD*go%$RniA9NV9qlRFZQaN(*Jd=kpmn29L`u2aTmuJYO??PUNE@nYmD_Tzc^CPfjnxO{)Pw{%m(q>TOERlVI)k!%&NUIL|y~<DxSZP#M%E_EjL*>AQ0HTSfwV6wTR>0f^2{4S?0P)6tEeVpf))zSd`iHw7ru&mG9wGAw7SdPXGGf0k;15_Br&IUz^HEM%s}ki0hK1^WoBZre+@fG<n^mBo=A3hv>PM_tMhC?j$|f8VDdrx!(K4Mi+UQ*AU-Cp&gsOjmeCLz`LfSq$Qfv><hcj>e7&%C^x8Sa&BpSF;N|A~`lBGzWx({9~fpU2aidemF89dLNvaU-94-bjK7wZ>99;`Gh2T?T+{HPY$iw2d>aJtm0bhI3yhEN1<hL;5uahI*3unAca`>Va&R1!%?69kAlelZbMWLifamI|umBO;N|Q_<A>>1Z0e?>*48=jTH%CY{cC0Si!t48~`MFp#l1c~k1GqeIY;P~3AtX99;Gc$>L5EHWkTcN}d$U$z!#Uf|uQeMUr&F@ySc&FjggtvLQBBtvn$3z~R?TPy+fo!U%vQ44GQTS&Hg5pvuT5cv$3=oeD#VMxy{41H3T!A5hS<2QlY_)aiwVc6E{w&)nAt<GyurXs0c6*U12_hasMl)9)kYecL48CtoMEqHI>4>5<^=J3_xEFkdQItId2IY|2mz_ga%P0U}x5^^9jBl}-kR*W3Cz(VJN|5VB<6u+3)MkueJ;H2gRu%~DwTm?)I?B6htIT%MlMfbNV6YLP2^NM9Ozcw8DFho)oFTmf5YO^lS;**xUPwOw_v3T`qmMh*IAda8U4AsIU?*tIp<UlOvW%mjg2I6va>tHS+CdOMc@v39Ws)_@`c(u3!y|#+LJWi;0%gq6S&zE86XA4KBwMTfE6Zz3`NX~#fcd_^j)~Z9Nr)@t3OxU9W)7Zi1bka$b<|V?L?fs7enSOs<7Ycy@sdEUA))N_lk23-;u!-$20?;j+t5h&GoN&{ex|q|*;VevE8!(?0tCxRPsE;cTIw>|%G?1LzK~+GNlKJpFT`-sg+sEPXmGI%yld>ZaCa#fbP^|(>KA=4qloD|J6TBTjoqbG_LpEg}>83CC1(2k-nm)18hTgg6+6W4%Lqrsa^_rc^D)|!AYyvl#6q-T+^5_`h>J%AN^+}UTAHv&Wv`shX7JPb{z5Q((3g#@E3g|CMQzhk;Ef00(4^211DI-Hywe+40kI4!d-{Jy#Z$!AG9fg|GUK98LZ)FG(Tw)5P#4#Y#CyBEMi?~~(3h^seXP#XFfn_s-a+OaCxoB|G`x;!ifP-BDmN^`@V3?{FiN6O65X^(94-;#AWiNSDy%b%*!mR_$VmX+G3)ABU*ue4MFKvQ3CV5F^(iu}lQqIE=LL+4uj25YEj=8vRtHoaKkTidJmv$>GA26Dd9N5|gpJOwC%&=CHGG=8@HWPW2|DcwWwxhN4B2OX&!jHQMkosW!prX_TZ_VnVk3AqO3`oTCer6)flK_e2ptFJE*~MPpSsied_3x~#$iQ>hEQq(IcB<ZedOJU_P3?5%s1mTjo!exvew;y?t5jP13wzx9KwufL|BFk68|oKx9d^Vb90qj3Jll_>0g2l_Qf7exwtvE}^>Pm{Um%}ZuG;JSDLR$Jebi_74^m5Y4R{>cNK^GtrDWJ0U;5UXQh40IDsDq#7D;zSvQWJsCk~N7#-ZUw`eezAWg~L@;R9SL#(mA88Eew2wt-094!)BV%%IXo^L6DU*=2hOy<-4yqRzwfY`n5YTmfE;Rycl#144+~n;nkoG0r1IsFs)Hhp%LcHa2jXigYnx)%M?C!-e-ZRA`t`NyGya*vw;PLJm<ydC3|<wEs9T59kWq9_?i{4v}<-9Ihe3;lD`fkZ?trj_in>IJH1o*&6Npn?W<<#4Zh^N{O(V3&tiYiaf+YZJ~^Qp#{kRU7$r_K%r#x3nng1JoNfTYyhyp@ye3EMgwqR&ct~&?o8>voXLo*S;DNYuGF-R4H8;a7x%<)zYB~Lo;_g<R|c0xiTO^=e2Wf5XP{oD8A7qYT9TJB=<cZpBkgm89z|eSQ1A|C7?_dN7#2X&h;BrofbvyMo9>&bR9dJ(?+ilS(wvSXTW6;F`Gl)Pn=}Rp0eEa#p_8b4=bP{cK-)9W1l2Nf_o5-s=#&&=+MJZpvWQ=Vj2}DOz3qce3yFDgFAn7Kx-Xr7x5zqHy*4IerAi7AbOaZOohQQ=)k<zo*pe2y=zge7jRO2*?elW`_-u8#hI}_6S)NQqW_hQATt{Y}syo`1sv)l|jww}7ARnYx3dKc!%7)-ONV82K$;#qfVVGC&7W_%!XGz{yEHqOQIz3ncPYlB%5ScO@;q#fSvjM2nkw~>(q2c{I2kHt$YDP1xFXe`ZA$2P3UPdTve`QW3jtkLmP8I)i5}Sdx!)-(bfSj%DV{ER;GTMNb4E+-c+?|0d)P6+qS#BSXh|+$H@mv@j5`f}}K$7yQ*3C5|ic`o)`b^zQq0Af~PDNCBctBtV5**h>u+EhorXcNjy5E;{0^EExDL6N6dip9-pUA#Z3Vnm}xSPb0V2h3NusM`bY)u1x??^J$08gzCuH34$l7Q_GI}=G^*&2O@&uVm66uj5Ld}$m5qYI)ZPaggtj5^U)6v@>~>UMyBMH(Eg*WjD#3@hLxE*SJdV?_q-DJt8~`JaMgAwmsHky&{l6sl`6VPQ%O-IZd;3ETAXpi7uoY_!hHro<M|o6d$FUX`BHiE;O}FD|3G8o&Gok$V$H*J09`ZynWCgFGd1QAzEQ7ab!D{?|gJPklp^3um1KdTjrN4A*<GDx-HW1kFQ0aLjJmZI;@wZ>p8-!a%zDyf8yzJG#FQsv?^Xri*ja))63m4<J>W+K3tk?f%K|m9%){=|t3N&{}=7MO*oK*ESow6;CMf-s%rv=Syo@(?s@Q)Ya-kLlKmxRq(Euv1)&2<E+Cw_gHk6(is{<8z(QpCO}xn9sRU6Z(q>P<9}d6SLMm~cuMUiChh0QRQu<ZT;VSXH~ipvNJT_o)C|M!?8aaz`Vie|8Ky*j<4C{iUFoTIyZ(BiGEZNnV;y@ok82n+>j51EZ>4<#h78_pSm(|})H2%7orzPfq6VNN(ZojCd7jS^f3W%>br>-UaWa#G<KN9&tyQe@U1JW@j_i{Zf2F8eY478wr#W8iKPqc^;+ht+t@cz3wcb0*{Iu#54D|Ng?DTg-5R405|7(u)G|Z8HOFOJPN*ATvHd8}`bhppr`a+BHBb9W#U2Vsb37|nMw7a<)g>Y0P?kA$6ckWvL;KK#f94@|AHz-)R!!G5S9y3w=N?;QxC(`=}$*E&OYwC&45pEZ7o=6n7{IxFu5N<lx4S3e$_gO`zdg6a&-$$ys4w1QT$<CE~o|#5~9eimhMv-Mdrd)TdzaB;q!wlxhsBTt^Sfqf56<Bo)ZSjCsUcn8TyosAyHUva_N5)VuU|#psP4Kdmvr&>cLTkwri#El)4y2Ac6^Ecr2Q?V_I|9O571^dA(s{H^%|*q=Dpo!H+2Vj3{@PtYbk)iAb}UX>Vyp+?KPRO7O(lzpA-F<mZ0-(A4_jnm@gW^O=;U>A3~|iMtELz^=eu$+B&!$??~G$UPzVne7MnhIlA#B9y*2)62nNpcE;&j{u;CrH&}4gtts;_TcMbs9&Y|<tvbCu>lW0QfZG+{(ia@J1Ne|YD>k})*!~-3nK9=KUHz9B49w>CTd>>0wc(Z{R6MmsHxC~?+13?D+I&r(r^DwR9EqDfN$U&G|S*JZG`|~jp>vM6JU1HFARFW^rpG#xcConJ0CHheX_^BwRnkz^~@W!fTQ(LoQ`ejY8Mfj5KK|*7ps1P-pS|<ivRzw2+Fkvx46yAvHom(?3o_rf_Z4Jufa7NRzQREsYxIC7$o##~|G#4a`=Jylt$o%pQPhrEE3g(S)3}jq-x|!6*-}U(UL1UE%SG(fxrRKm^aQS^O0`-^-^L)<a=+Q7C>iL!5`pmWak-4^-h`vSP`2zc?Pp?WTrN*RdC@_3Kh=l?<cl$<}!ySu3qlK~Z;r^{BsLPX`{sDkK5%QYt=Mw3a-?Ha|0w{)Y8){+tK^tM~Td8V|9CN>l^o0n$4ZNrfAv@bI_+rm~7ewwT-x>q9cl6fA$Ef$cE@I0=z4Tdaw#HqRV_P|N8dyYoHy)&J0}ybxy{WWYyy_xL*vrBLRje=99@!#(n@mBr2qg|p90SZlMzRu1NEsNRMHLz~DV-zwI817`s%LtIInnH^stehQB5^eovN+uHA-e0@F4&2gnDqP}HRGjrL}pnMv<+#oi<hj!Cq^~WH)HrcKz!$=>J{^s8AcxU!AiDBPGx#B&e@KNb1PX4Ut_}tQ~?U7*Rnww6SYTse50(1K>6~GuyVmwvd`2YJWaI6nqFG5@`?*oVWJKBPb$5#St3kTgJo|KTncU*uFN;eqI@F+d-ElXC^rk>ex9Lig>jcn8UUT7WN0Z{_z*&nVFhRf+(z=$D_pY|I0`_vc}QW#YRtrhU&nu#lo>8gf9w;{(z^MOesenLb~*Ww2jGr@`4N^_?IZ;TC==*urchrhM8T(&{qzpmS+9ugBG9%F%k=TKc@X9<Mrs+<;7jDIos8C)15{CPZAE?cN`UwlkIr12dau@aC467rK|RWHlL&I`Q>w;SZE$C)#>Z#w%sBHfk*;P|wZobWE?}X@bF>^k``)i(f`HaX-!(@p-O!p1M~AHAl7VAhKG33^mBIJ6a#O#Q)dhD^Psk7y>r7f$UPZ}{y@9r2*&rqEK1vB9pd*>#1ld44GG$$!z$&Jsqg9pRV8@`JI#+a8mH)!yIVZ_=#)(3=Q<>-)Glz#LrphP*jl0y$56SNC-ZA6!P;@Xn_2?pzkvf-~4yO_ZHB$A@Kv<D;?QcnW=}JZZ2Z^L~Duwh%ABwG{exo)m_aCUA)M>dv5QBkdOEjrZphEWxX>&FgB+a~4fadrHK8QKCDiMq;g5`z_j8iAY>kH!<khP$(U*u@CqH=hZ5ePAe`jDI;aJJ)|Eb5J3)9NOCTu-Rwi)eiIoIDw%kt`ZXU(PDjWQ59O!QRYU`C|4^+j5{x1ERE2Gs{T!jR=bn#!_-vz|~Qy$u~x8=H?~yW5($?=GiHn_h6wAZdQvFsHFwpDx*1yo#%D{R>78d7S+EO8CQ#*oIR^5Uib}MC4TrL;$E^S=l;B0t~)y~a1LB~lC<vN7Lc$48s|i$(YKQW;Nq(uV)IzjAN6FzCflXD5eTS(o}jfu$n1d`{J-Sqa6XMQ@ApyQ6pe`>beBCG;36zxj2wAABUlH<&Sb*`(zI=~V&H4YQ2BgApu5TW-TLbDS-{CIjMouZ7>0I|f&=RYqpbi0d_Y@}!dTJp`0f}aV+7;{wJ6{uI252MJw@|jDucbK!F1yi7Tg%^Z4p2y$L)6J`&O}2I!%|89h=W-p?5Kvq@$~`7sznUf#vE0@>hu&rR;cm>(ddLl^YoVx+F2~j&V|I<Ps0-Xt7jY@QJuN1gW8uLf+50RCgV+KGPhF#`bBNlSc&tvO@zAB92Q5X(geH$wxM4u7?_WwIcKgN%@$Ir6Ql7M6j$wYz$fxA-kAavX{+hbK=z*0(DfqlDoSMbR@oo$E0C*dX?#i*Cs;nz$ie$9e7{}lzO649k8hWM`XWc53?|ogRPUt(T#rv0UvK-)D2OyumC&B<XAnCHm8(EIlz7gn`8x`L9nM5DzeG+20+C-9vqO(ipcDXpJ#dClB$rGF`EZ-6+hbsU^#$t%loMDX4slY{jH^a9$bF6vU%E`EJ7_3bdU`Xr0mM$KR$}sbb5gv(a^CGzMvAPc|)FlxT_+wV$kSF6hXkuZi;qVBok{WQVS=!2_>@&^PT0;>>bopf0oD5xOR4RYlQ+X*F!mRDRAb>_A9&ks^LOoXM+T0R~UVU(s5hu3R1VY%*NPWEBTS*_x0LpGnaukdtg0958Oyuq^(v&aw-(+I+k*4<%3$I=U8eKOmk~`l{rAj86p*0B)yjn-_f7^Lsb{oRB10!+Nk(`qv8=Tjm)3GKF4g&S}kN9Lx5MZTUZtsUQKt%YWY~;MUDp1rixx$(|L59w#E1jm&~Xs{60yF$OVNcHVqHb3fb{u(>~kg#&aif?1C_`Cs_#1WXXxrSmE)s23xwb&9FpBB0cF}2niFbGC#z&^*TMGK;a-Z88%(NsWzDr#+>@R=DVA7R99acWRDT_1jFZEb(K#OcXg%dE6ZT!VKP6zfk|4wGa+cxGH4W;+2Vfo1B~)6fU@h(BQS5d2N_Ypy4!b=0h*bXZRYi9Qkt{A33%C&1jRGVnclTP>c9Qdv4Dy<*fnPN6y%YH#qvk?&*Xc&&>&w+0rt8-4mjaid92Q|B(s9x!M@bVJAWTiZvNppEFw1I%9?+JfT0}J(XzTme3~$Lt??nOA!4L!pfDiCYtD_&SGZm4nDHnR&yfr`)UFvmQ3@q#Fs>=0PN-HS)<1;ZCR%p}J#`D<fQmwE;GM>H>6W=i1~eX(fDlH}g2TzcLh&0e*SLjj&es;C4n0>UzXp4hI{-d9>VGC;P9Ua(v1N=VhU?JX+PfA&H{c9mDqbw=9!~ufv;YN6t{g$$x@i<6AKL*>MoPzUHUPUr`n8T%sXdj`-Ewi@gvhIBx?2yg2`3t}`j0^TU|M7<nQ+Z%yCBq#LiET(5`FYrpPO;JG_3&qX*v#}0FCg>H}M{G^kweSnWnz3pMNq#B9<a4-!WyzT4C{Vwd*3l-9if~`Zu7?hDshM>hT?`jti;_UH=x=klotwWZ&&$7qLG8&)#PQrkqM35H<h>2p#Vk=9<h|%@;s$JVAQD<Oh)5eP^!7M$H7F1b?Kdt0Vnn^k-t;xKRq0#PS!^vkOhfmkD4v2w|U|i>9HMrZHkpSt;_27>FpKU4w+nIHNe`P?}9+o#D0i_n99@zL|fb?k=Shz?D_zmBM^#uBFNzoQ~cU`<a<a?#<D+KuXtN1#A+mpy_~fN&(NIvEJ#9oOckAAPlVj$0NsZ`wtAid%}n_&{z7DCN(kzGzyw9Ru$JzML2`uWE*yUyOtxcCR+Rns6nNrNdjh~BD~#X2MIK@BqQ>#p5FYpj?3I*khZ9-N8nao8Ed<kB5zq7rcfBGFS457+3hpZj%YWE&2{$-a~6`EvkFWX;_w@Qjc9cZ0)}P6#@^6PjPnk~&q~2{;I(G`0B1J(q?hyJAK~A=wlTwnf$BTQoZ6B^cbU07wh?x5Df}crSfB4r`z>ah@(w{~xggJEco~YOx1~a>*0(aU=G30-j;crL-0A_>-3P{8eCo>H%Wv>=8O8z3|D5fa9K}9_Dm{?q$f?=r;-dzUEHrW+yy1mN#%hzg)JTw<0LVFqXK2yowYAz?ZF$p~YPR>TjaaPNKQcqF$)h45opphkf&H&%Eb@8`%)&e2I4lt};oHK5lJ@6FghNhJRo6;XZ`~$5JfHej%!%(ePcB<OOz)wT7gg2sko|8x`C)0!2KmxebA(9p6=ftR#$+iLU^p2zFoeuT@UVzDPu8?Dyjb+w3a-^A`7bPbB+K0_{!t!W!Hq);62Q2-k-Dutrw{7U(Q39c&~ArBGiM%m-65c0bhvaZ@UdE~S242|LE=J5aQLdPx-^%m;&d-HG*LajQ;rpFoRCL8X2bOcSpr>~tiTAVuQ>pX7Qi*?9(;PpvWOVVo^902fRb>MF9f8pVv%&WIV~VKQsB0`FcDc{F9;hk=9Jhm&<#}~b9Yq^h8h4jUbXBG-b9_$EH$imq{AUfQ1{Yyk24~FE>Ng7lL!Xz0YwK<X9S}P7a{ee5bx7|PnTdvVSUXI$0wX}xH+p-)``wNlz_uf;~$O^^%3`GMaB2rA7^Nh7N@zR`9HEuc%rgNXTL^u%+9PqiOQ)Sf2qDGur%S$uops1lzrIAb$mBz(>b<@#F3_ff!i`{dkHaM95K`d>TNDTd!jAx;?bC;M1x&S{rb6qtKzJzh0oGLw%+foNWe|B$zr@j-YKb$#ANV{>#hqF7FrTYM}r`6an4@QNgXxBjpK~3*fHU77VcBkidkUg3=7Xuiy9St0T1JQlH~Oy2{(_=1b>WJGlY_jx)J+>(_2aZ3F}{FXgKQJmRg(m7zQ_h$TL^q0z~}#L#6U(2+R&A?CO|+xY6u>rpep_?ByeN={AI!oL9KomnL0#l&3(Kc&&|#S|tf?^}e=aPt25F4i3{1m9Ld+YyDl?^yry|MCTAqn?<P}P?ZM0uAuyPkW%=Z*<Y1xYr7as%A5MTn2pHy1Kw6OngZgjkMeK@3m`>IogE-$sHQL?a(rd>npWpA*sf291~zv|F*26~hF&-X-~Q%&fsCNkNMIHzN>ZU?@L&c}n0ZCM7tRJoxJuM+bdGB)nK~@_pwObr=0W2ASH|jOwT9rG`ZLLP^qN$<g~D){eZ?X{S(YCEQ;Pln^u{Eh8K=#qD@RSW3vuy6>3FG{QEFSM9VgkkfN;-NWZ#Sg#LpgS#f}D$U@fnblGZ3`QXb9EBF17ySkrg<!o(B#o&M{=;$iglVq6|FVe2v_KQZ;(P{kmDO48@|Y+1J@x)g`TLRzY;4wym|E~gk#xR`{^qOp?zyy#BuR&WW+PX!QPa9XX*A9G_t3cJ#S-{WfGa=})hSrFr*DfBlA-{KN^t|ArxQ16yQ>l+<0!cOu)ohXn)(~k_~kVJ^TcFX`(X_A*^gFhtN0JhshaNXtPErja;P)c%OsM69icyHS#Z=}$cA+frv9>G`roDAtg%!O5IIwQ6s<Ej>OGyb8jR-gKoL2UF)BS<~?NO;qPr%W|#P~W;j8@7qzlLj8lpYAOxanlv;xl&ebWu^9ZSJ2Lb5J(XPEqV{lCy8t-Y@gDfBSJ2qojzqF0Po;YBOjlVaah0x_KEmGmm^XlvOC_niU1kErS3(8$t*i&p^aKZoA@kYlHBu+e$|^LsQ|-pRsjk}wTyYDqKcuR&KGq5I&7UR?x|&Tdbzi=dx`5Rlmx4cx8b$@n}8^u#wf6x$oTg9#g4+rcs5{sMIu5JB#js4#UI5`%t)}&SG!*#HGW<Op!@8n?F|m<8bPE(7GAc~pCo_5haRL>Ecrmqxyxdw2dwku+#z7SiEbEVNS$M$y6VC6rk8l$o(jJRep6NWb^&I@@#&XHp}&l6$gKfnUhTF&<)pkbR$|HDKgpg*X=g6OQ`KU8)FeP3XO+eqO5|wqFv{(6Dbb%WK7^)Zpb|NEnGJ|V^a2sMC?OO3mkCqsPT`|btw-!fQv+AA+kR<r;vg~d@JhTU67Q`P66nSF4?-fOLMILPPJt6NPT$N;B5zc_TwBdH8QJ<!RD-gL$T+-5Mu%!hlZd4iKCmwkXPmtE1O$M)mOl62n(p3f5{X0|W0o>G@wn@(fwRKS>pwPFhHmd74_NI*?4;`GuGdJ_RRRQ8o5Uw(8>7ROMKTo9#!Dhs(PG96!9MCHDVg3LjM<_mdT^U>`k#^kgMiY#Qxw6Q^R7$tpQRpk@9?}!%9RdkwbmGVHK&cc=IC=UjL?by4~%IzB?=;zHO`S?cRC$7IemPS<8n5;UKMw*2FsrSg@EY69%Nia3Ek`KZ~))fI06&1TCLhEfW6UxzwJQN$q?%!{th3x#aXDy=coR2lyoc81wY2rdD(n2vx=BgSA>P5>d)G*rfq3%%P<?6TY#+2u_+#^e*LjhkbOo<GKm6ZeAbMK@MCLj2CZ~j<cc=<#TilsBF#Zwwmgl5Z+e;bEZ7t@4?xBceO|lZ!0$dVP}&n{<b#arAUGN`^hkQ-3P5HL=3rpA*uQW@zj||Hkw}UmD4$AfmD}r))_W%VAWj##`?@D^|EXe)cbRyRKs2ph3fs1^wfSXZjR@7|-#v+(;GI|)g4esntX-+EW&-2=q=x$YR3J`Di(v*F<2R1lkx@4>R;Gm&ZU?pvns_KTn{k8Eh0%4jk!PQhq^CXo0MQdIIw#`bCh3H|%~;y9l%EJuz#fuKCTte9`2mCX*r7{3aW>j2!R8)7hJsFfqFO*)((!=;8&s0x3lvh6)<90^USFaDhUx+*w@CpLcQY$=CtH3bpZvFfCKX{cWw_D4%|^HJMo(csA`$BIhgA0{L;tL}j(C7=z^8U@spKU&)Rre98V>()N}f>VI}-%38hPGFDTBPLbOc<c#-3GoK)+6;8hXM3aiTRvcuR71Q2`($ylEbpJiwx_niMQ$aZZr&&Xu4L4O)8z!0jpVtbX1?DqJZhb=0!OUsRr9=Mi2^K_0Avua2$-X!06vgX8!-Cx)Qhs3dECdzRUY4>`axfs7>aZXBgY-m!(NrS=&!X83;qrthS?n_n8T`(Zssq|(JLdnjzL4#x-G8II$D!9-ztKuy44Kw816((%;KsO^D3ayBVq(}!xRmI52efTO0mbyDX3@irmBKf#N4(Hgj}`<j4r>7jd;<AGL&*=Gu=W#{9IDw<tH8;nf>emlAw2i}#>Y3x#}4AD+T#FjoXkUgbfmF9LC2h_9!uM>G!e*7VvfEhfj4O?Pi_t}Jk+?`w)nV60sk%`XTXmbS#V+_GlW?mA6!UVhGDkqmwdfXgWApqxRpo$a}X<9do5N#U|U7MtY&&!IQMjM7MOQ&k(lA3g`ljG`<`;6px4!2uxSWV;r&pf2A^7=h)t;b4&+6#A@g6R$!RYndS6VWdik8r}mPQ9IViCy3j5)-9cv7)3wnk)Nodm57EMRj5KXG!Y_TMLQopoxdYJp$RoRSF2P|2<8P+Cw)E)}GdUxf5}eq^(s;<)pcFY6Zsc$9kVn#l2slkH>txyWkPPRYnl-0zAelRiHVNuPC>51nMB>AE<lDNsdq;U5KV&6g973dl|Kp=ovS(5$+M6ANQQ)Yj(W126?CBfh^sJdkT*^fXS1<Q{lP{QoDEVBscT>3vTVCMC9?)jbsr)raLNK^~LGX#A1S;jP!cCeBctg67|%=RW-n)<4B{QcUd~eQfbhRcdVBhK^F2nv-P7+6Yz+38Yrf~ZdZ%EQIGX*)z1vto*5FZZIsKvumPdZbI#<<Ai2^{t~J59@Ga>^57}Fl8f$)cnIa+k_<Tb?%^Ll)Y-!LjrAbQZf>qX@0Lw%q8Fc2_YfEoNIx{-yY7qIFp8}~`$J8PB8#nled3#FEG>B$2^Z+1v%1BP$MK>z;$*KOx4CRtjaDO|7M%?j*F?659Rz@jSJjJvFw8Afvk*-a*`2QeJ{t^`5pc^LgK~(H!yEvgdLMTH?{miLusaPMg53_Ijh~wQ`SiN*eYc<x{^J8-Sljmqz*Ey@>*IVW~YU<Oh_ZxB=he*!+kw<XSfzxp$I#;EJBps)bE?9!#EuswSBnk&;K*`(-D%a4zL9sTOMX8g!vjLp~5jh5EZ0JPO#j`d>JgN3MxasoKv^IbuB=yT4X0A~QW<_@8Q3eY_ESgxHGmkxmlH|gbjljIE#U2?7=CQAi5_cwUxLM*9MN0>CeucuP#f9Z^liQZaVpXWYxtC~JS{|-js>i1E57^d5Jy4(U#H&M&b6e^GQNrU^M7;}q9DVGpPWS*v=Z7X}2U35cRAPh=S*Ls<LMBhh!I1UaZh4MEAoi=sP~XLttL&IwcE@Jxrq^auYllFdAfT^aR-&`N8z;;$x}i{XnmdW<9edi_5)_;B*>-5*yf5_6d#P-Bmd}LNpd5c1)Qrbn*bQD`3Uazc=`|yhu`OG!|MIEHHyxTw&d?Pg6-3qy3`@A@vEx3n85^<3Y2t(isYzVM;LU^Up1b!j*D&O1U+~@wWhxxFSv8gg1Hh(A>p%khN|nIa5c8G>wWSe;H^PbN4H&}Mz~PJ|Jw@2%c8Yz?r&$zvfVUrN9ZFvO)#*{H7>y$)0r0rDS`4E}J5tJIC40-b*I@B0=+Z)RyUObX0+y&E=B=9+<%pVGvi{V#fRj&iWp~dsvheLf06S>dKsa+7)0QWDi%Q46ByZ+n<pj{wtlBpUfo%45!_rgGiKjo{7QolVFGGDL+Qf%!?G_7FnokJJTykgXA+4l*uNl(2+;G7l6b472v2~!7UNdO(_swH>Q}y=3pq|x~+8UEbzx0ZH?Bt&6{_+`kIK?0+AcJ*m6Miu=@M}l4*LSS%(A-W{#!Dd#b_;aj$k0f8d5uAc286?Lm|mOqHc{K`&!pPu{Pf}IXz}PRCkafROYWAbpW#%s&}Ar$rT{HeWfs3I1!o-=2usK3Miv9$v3~@5mo9Hn!h-sM&wDvLDK6BDJ8_|We!wyJxG+4)(a;02b!VYy$1bT5F=SP~;)CkH`mxynVp={uxu3GAVWtIrL7Hzj)e_&?DRD%Xrk3fG_GRfU9ew;yhb4~a{H9j7#5ax^g6ZH3)aC;(f3!Lo0&3sxV~K@UsqfwfS5y-q+TUg?E<~atJiZbncH%u!T=rWF@dYlg2}EIf&1A*%jH?kNT0(Larvk_&7D*Dn0fk{}ju`#3Tw4R2s|gT9CW$zsg8E~uSz<@C<y&ZcQYC|@uKD0kM~)$B04!OO*HVaxc!SO!?g=@@?WCnXI}*iQ1Q3iI*1nn<>hXjtU?vUNud8GqOP7X;i7ftiOO8D~Z^_JN>1IO_3vN%;4QUqnWorSn7t78=63GwFKG@dm+CZbVWa@19HF@*})Po+Zp?%&w)Udo(^)aneOhqS$E113l3U`di9W`~tAO^?zraoq@eL&B-sjm?aZyHbyrDvJ~PE6Geg0nyisSlu()h(f(=`sQl%a3hMslVxKViU(m3v!L?FAHKBHVEEYvIA%Lg^dgU7J;S$78616bi~Ysp)r$Z9=o-II2td2Zt)B*wB@!XA&mePhObmNsbUn|LIvK2tS3`QD9hyY=JZn3MN4=YME4Ia+1r#nf>P0H#<kfs+^8EP+Eiu{!jLkbYdZ`g=bi%K>U<IPkU3iYgT41Fa1&~cmWL~@*_b0^70amV6$`G3bD5hnOQ$mC*)5DwkYO87Kvpwi%1=I$2s?!jWX6-rMGY$pG3Z&0;MZ}mSRE5$c$@akC2Mi4I9~QN`jK13bU|IS!9(_@(F^_au$|7l*$-{BsZR_HuqpY)i>HB(Le=>rTk(j~1s;k;urw`V^o)oon9#3aUQ68U4aGup@{pR1VCijL*smWVo$x)>BeE;`&ibN1LX*ho3v+n7xWJ4ZMKDNW<YG#J!swXajrk{4{Z`nl1BM@FcOA=gHJQ=;?1OjM)~K^Y0*JoYrh?$;lVPVW{)=I+j}M>7oC{ZHRD$l2a?w5pZI99G-H}l9Cs44Mvg1&VDtjS$aVAI*%{UoJap=7azpLQ`f`DOzqWK?14;4K8yn8&%N6@(nB()D0akujgSjb=rD@BO)0d#}1Y%PcGga6=uE2z;37NfE1_iztDQjqOB;*qN4pZk$WxNved1ENt4Xpm|XzmiSyMg-_F?7&Owf7pC_dNrW-#+n&cO66*SqJ@0obR15)5cK$#;{Ar0z)!F2t>xTVD$khxXn@2UF7kLIHXu>IA+rOw3dA;In0KOes9u=oE)ZGL$n<zN;WP2Ve!*u_^--n{nM;s6y<Mjz5*7A?-6n!3i$aImJ`|bVMH0|wRbr;<p$6T6Y>FM6wpqI&>1QWH=J5|NFMvQ6jFZ=jk%2crt0Y(>g6YmD;UHz2DEdRSXHgV6nu*XEdY@-%PwF&TJ2%tL>slfdG305XX@i=5qXDV6=t0QfRA6tw{-<rJFtFRiU_m|Ri>nm;C^B3CGeP&~D~85z)kXt1hZ1xsvqsE~ecG<6`j{sn$$u%bT*g2h5Z+L;;Qwg<5?~dR?=0L4OuQ@O=d8ys21E4Dg^^^8umhRv+2%y&1TXQMLQI4FoJ+^wCVGip_tk40$|#0wK8~Qfs3FC!!^;%SX_B1fnQ}@-6RdS6XDgSZVn1H9tsO)a;SkPXMU*;>xa^Qq46=FP;Ur50tP+CZ$_<mkEtVU^Lqv(}btC{WrTkX%hGq;;ws16gp)xA-U}l(ODLUx3*RgNaBhgUzxQX%{f2(^66h)}oCbfs;k!kg`u87U@DOc+LHoP<p1zSpck#G00K-)Byp0t15$|=4=+Hi3WbNp!xnJIo**eir#Y)`9MD{gf08E)eD4n%C-_XKR&`yiw0BckpAtj{IDJL=Sub4+g~2){{yOIQcJ=V;TYPAWf6mEvMUzZ7_xDvaY%-MBQN_8<!|7N4?OndB$+I*pl6+uP7YUAy9R(mEh*D&GiW^`=H3Ycf#Hs<bC~x0@9SVR}t6KDbos;^SVF5Zyrbm{G~{3{mZs?t(=Kt&g#QGSg858v}_PXQP-FgrcGz&VdF3hA{x9#a=2djJ#7ZoYErBucmszSK8eu`XYhM(1bpme*Reth{)*Zo%X|m4+J1m>5|aY%(M=(_ef2*&EWf{;$#C6%-Uma>Ydbm=!U2B?59xbwv~phtfD0!TCzGq;@{|SXck&x_#D##jRdg}bi+)mRXOOEx*M}gsP8VaNhx{g=$1y*R|BV0v&CLWKK4))0?EF#;!b>K57&_{Diluu_h4LH0Am1K0L<aE1m~e3p+QIZ(z)T&h@`wJoKBx*&-mQyl<!9{IvF!Kuw^=rAL)HVv}J<t*P$bH2STk4?VS*536a_&et<j+Sxf-@*CT-HdA^Jhx@0~JlXaZ`xE9DT0e55LoQC>(*ys%+`UqJ_F{2@)IU|iu!=|71+@MY2qo9KOSXKiCmWZLz;6jX$$Qi~LP8TjP?ANu*SsxRt;!s-=nha$c4*A@Dn58SV5La47Y22ohCi#saozWSrvMTLD|Ii^+8SR{wzQ5`IucO!b>@$e-**IgA&*9tWuOo#qLR#DDyTA46-o0e>s7_JHK79GFLhvV@`zGnEV0aa#lD-@q9up!hLWG76gbsv<gC#^7gVhulE@uMoX7orxX{~f<q5s$E-qAg_t?|+K@#&*KtEDnR3nip)X`S!M_iy8Swf4<_IOmhGdhAF^yoGeq=}lem*r1Iv+A3-EjNHNrt-lH9&p4$AgH61Wjq9q?7=Xi>M4c4l2S?wIVqOsk2*AjMxpfzNr0XdLd~}l_K||UIejU(HlE(nOBQ|5p%8q~=-;{$oA+~`u00d9?!UUJ+OAmnx-MObIxT&s1#N1Wf*i6yoAtrTw4o>~<9~#==pa4f=*<ecFYE%hj5Yol97=+*@0Rf0%h`ei3XaF`$kfa0lp(*^g(zB+?YGOaxHd%v{7JbDNs!&|)ARXHwe8=$r(B^fE&{E$LKSjrH!ge&2Nq=u>)GMv%ui>BigLo#Wk56Q(Sj742cN3Cg`2PoxTycS*S0iB4B%^@ZkyH`qYP+GaWj+e8OIDDe2;6?E@_pN#|5fWvx?1u8o{Ptup#KWd)w!RxchxWw;uvbM)9S9My%!sx{q|aRVF{*R6LTdB8P**-VN=EuSuOTvJ!OhkHxkNxXtv*-r&<>Qcx)JGW}lnIZt-{6rC~X^6NrZf^0R2@hXK;b{XDk$+kx8uI%Y$|TtYa#LzktHzXE7cmGJ+mzyq>Vk!{&k)pS~=S0k_iK0QzdyP%#n?3J`35C}r8V&MB;ndqO}mqn)hU68Zvi+#Nk540axy&vBXL+k8NrEqRPFlsikPCwc{aA~9#pu<lP6xDSZuYGu_1ex(@R?Rr|pkHgraB};}fY#4x!oLHE7KjXl_*s|uI`nTCM#&-G#B8glB8vIjP&2awNqnLZ+tfcx@U9#bI+T)~<<9Hl&hrutU+8ko1XRn0WmIGcegf$23{?gIpyRFXw{ez?&#0}!`T|3u?kjQTbx@7QI^VY^(Pg<hWC8%14k?}JYK!ZSZmH_z4t)#%n5f+9tZ|nzE<eZ5pU>Bu1S+14B2_g)DPYSJEs`LaFAcn+=oCo>yi_hAtps@Ko_O$xH%2DEeF!Ko3bKp6Qty@WhmS`ZQp?L!z#4GNfHgy}{l&xSf56tpk&D9ZJ>zM(&!?3vQ?2NuPogi-#{SU|o(-}51x<M4*N@JLdNRC{b~%xOO@#Ln{`y*07C3o@P68<_=x9x3Nf~2X?nyKH`Wd3mjL!S6!#5OLmg>yLsL#wV-6K`v)4n%1)};<$*8U!1<*R_ZWl~V$4jxS92q`Gi9Z1hy<xbqNTn}KOC|Qj<b~8-V+-(&fXHA+gOzyb5QB+&~yYV&$;C8RU*8Xn&@*&z9RcU7)Vv&^M8~vXH6uRY!RYb=*PXJ0U35U_eW`II?w<;?GAcD*|?vdm|z_)H2O6Z>Gv*@jGy5~NYf+7Olu7;(b8U#?O^iWyHKA?nwW*WZUhgEqw5r;p&kM8iv8mEe4EvEEw);?#{wwiFJ1md)DGg|xJDQ^W{k&@bM2pH#M-ip$g|AU`bq=i~KHX-JWm=0Q}M}gyWeAGh71G)gH^-a9#a~Hrqw{uKMAfX^ytcQM8m+~YQo0gVeTHzBU#!f*ubzFP+XO>l+D7)doWWhigTyEopnj?=3m+<Q365qF-)l;;G60Ld6l9w;!(Dv8aGYLo-pN_Suo@s*{&gIf}?gU0MI8*_o0b%k3R1H1iSOGh;EmyJo984<1k|p_I)CZisc{;>sWs}uq7-zW*wkGXpQKIBX%+4qVRZ@1_6rpYYbQefbq6F+iYJ9FJ`XKC@&-{L`g*PuiG#cS+jU=Y3;O{Ao3SG5$&zEdSX)@0ZFy$tp{7}d<Bbc7u><sV~7H2)|(_;vlB8pQA5}Upx4Q5T)o$LTmeI=2J7VDWHr3G?HYQ0t-ql+Vsl~Q6TF?nuBrZ`e*OIEyj0@2L9Ci^4{vviqsj8-_U!Xv>}YWZ`2r6RJ8urj%mTU9fvRF%pSQ-D>;%klLU{>Vh}z)&hBOLcA1+gg_qp;{y%GYeT-A>tP$ebFZP<dl6?QS$elbXLB6Jb<f;hH~+ZJv67XU~xGT{0+vSi(z_XDruMT_7)NX1zc4G%Cv+$B+q494u5O~dc&I(Bf9*`YUd=PhQ%@_hxC1q9=$#Q8>SyMUjVT)DsLgZtn;!Ekl?S|+OX-imJ>3$8DrdG2DPCy@2H`~OtdzUDt0OgVGA{jdQw+<T)xEHvYZi_=y3Q9owAkts|4FM895ZR^Z+a6%1&pCyY1{QtWEjl2=3QpMfemdPf@1hk?HP(%mMYaGQbA&{Cztj?5$lN1xWDpEIP@`@>e)yVu$PlDFdFbX;WPk=+N=r*xl9!Aro5C2M%!nUINud5cc)AC0!?d(E(O@wL8v)bXrP<2~oi`jxO+kAcm~sOeZHGM*&+1_O9wYZm<JUVk?ydZv-a3{BpDQL=Sl=_2bdxHF3_NREu0dq6FZoPx4|%Q`<Nn!>A)vbxYhUn00Hj=flm10Xdu}69DbgecgpEC2q_Mn1=93@hTlT8Ok4!8tuu3>hJUz&`6Ge9ONl|Po?02^Q=aD{LWV?EVot`H3G`)0A(Ee23%bMwlbDBHNp?*kf@8wsgxrPK=9$!njoYL<p!ncjCpRHzr%SJVgN#fXGunBzfQ*5V&&2HK$@C7PmlujEJokK>LG>NGKCpjw0FRFC+{>;1fGRTUC+;g<6v>h3eHFR8@^f6?>1xQedjjJV!!yHMwcF<ME3XN3Ur|m+^}`dt?}Aoy)+&HDwddJE`iX9!dk3vPeFeuwu`w<L@X4%zbZ)l{FS&DL#Wy7!)#Dky}=UvZBUwPju?P*wr*`~N08Ld>(*g(!beU&5Mtp8z`C`VH%vOYj!-Os)ideX#BoJS$Aw^s5KfiZ5i+dZI5}jGi%lg}F30V5=D78mc8gXb4Un5)J6`xTo^*`DjV5CW7f$+rmf4l)^i)hq(-T~I07`RA4I6MtQpf>>4BDO{ap(mlb$GiXB2p&$=HdSzOw9n&0LlO~XBeHBy1Vvm^ad){xJ=@y{$!0u)7w9g42#FPY3u&;z)s=?1(oT95t&SM%Y^P{J)Afu5=Np^GxXB1!=tb##?c=Nl5tGJ2?-1Sri0kjyDrRH5!rq35|%)L1Qh0~P>880UWLXC&mlZTq0&FmoDq4D9~%i_X_+jc5GEILuv8spL<PL21OrH1#8SmV=4Vj3L6>113o{wyG;k6;ql=^oQGQ3sQK-Bk%t-r8bRL2hAK47(ESO1b6;*4b^gj2-k32YnsFw+qo)Lybr8e}K3FO>R*#QU?m+G0wh-rh&;X!1&QbJY6CS`2IH9lb!6XuUTj6u^lp6FXj<awD4fpWPnlT)FAlVqX#%h@Qa6?AOEc03HHj==#Kd<(O}#(_d1+|eXNHz5rku?<3W^QXhRLBRn57D6X6mLpUqlWQpKEF+vyR$|77;g#?cyopQ?<bo2<)3JCnYOsmVgMzyyx()<T@QV~I;Eyr^<)wKzhdI4IDxo{e4q_)fb<54zv3a2EPY_DDl&)%Rq<~*ITrwXa_gSBC;8yoz*Y%~a-zoMJD{9YyVZw~wXhCjeJP*#J$`^DPIX>d%1%7;&2=PXu@@bueC4IHLa>IsaLMG1<rs)k4VzH#d2Z=45qT0^|1<aPE@8y;ak&aaJ_$cC>brO&M8VLtm&@mF|sA7+y$dDLH8tf1vA!!hWOl^b&$&hyQ1sU1`BdCnoJK`ucpxMA+3>0Ayk}*uMJ0;dM9yx}4<AiD|rH;UWG1_$tZAHrP)s(UwsV=!HgY=<c#RjVP`3fJA@Q}9<mDwsWtQpqdT1{?xi3luECun0JVk!{|vva7qg!zgvr(;{lPbsAIYgc)@sTBUE4cXYo(Q`(@w=sN#M}+xNfjG<$Wgp1Sn<ODvJ%s%=l+9%=C3F$!PQ3`8%|wGOl>~{gU3sWOxQ&BQMrBC!`|FGmA8X3SB<s-CMoRXNVL2Oh$4{{|2Zs!=;6$=*1Hr$i6`s^p1h^nhm}5aPG%kpY-kLoTb%-oDUm`BDGL9L0k5)u(WQJ)-f;i;4+@*#LjFAo}h0?5(Mythb3?uXr3=#=S;<#KF#Y8080iQ$e!R`SIpA2@{o+qz>z3}7i56s7TZ=-TA6jOD8Yq-h$d(&hXiwbuL*RzULohuj+{uqf8HFG=+i)s)0uVz$81Lme5)@)V-6*s)<U`3bf!OO8JzHVemNVru9-UAz@T#Z*|Rf<tMf#v6ip{}?06QN3cbaKESR7Co*n+ZMkVirR8af<sHG&bEKeuUg&f$b>9Dvm~Fs;uH(lwAv_`OPaN2d7)GI(!1l-rT$7Tc57~g708^1y-ZMg9BN<X954#_8?ug-J_P~AVfmk*}#$jOQL~x>g~CohO7z~>%HUn(nGq|JqXp8!7#_DEQ!Z$ibnf_K_Fn4B7iUFyjs2z^D0jH0PA(>7tbyb`>rAni?UeuGBY?6Ct1fdl5ePO_>q)Cx?O+fNL}8q@EPL|(IUxK(Xw>l7@Yv>%;Lsp?#tw?K68~sr+VS<hIVuvgbry7sVJn6p-R7Nyp9<2ly_K*;QP}{b?N>35A@tT_Q0i@%)i9b8m^9gQ6NTgqqB6ExQO_zmGG=;2@?5_z0X4aR~PRtOHsx23g>HDBo40+SbBf`{;g^EY!z1RyA+)6t(EhF%}DhcEa^YsOWMcN26AF4RgU(4`<ES!;)*&fv2~<BGHDP?XeT$8#G(&!b6YH_t{>Oj<a#WfUl|C-l0XxmBvCHF_X3nl%EWVjC1MYL7z6p1UR-YPPn3ndd0W%fa|Ub%(!!~AHa=;@z{Y$s>$tc&`30EhJUM~M$YyBRTfCFD^dFKg(E?o3&ZKWKbygot!Mv^iH3TR;XS0-<bxoR@Q$*jJg|Q(<Sf0|RSNb-i7p=Y4KQYWQl=lRChKwKM%u;AEhn5j$JAf68=}(qNYE#d-#kf7Xw=<2o2U(x{D4b63Mt~C3fxdwkat|T!GHU47&D$cw;G2Oz7W1#ZG$@I*<pAP&rF+vsYaREEtW#@M12`h{@KvK2HT$XY-Jzpm$A67GMPFnwJSyDD2tePb)scZ;K*KkJNZFS$C%@ne>;I>n(h7_mz<+0EVP2F|&F5fdr$q@fIhd+82y@N@DJl@3P7xY+P<L+jTv^AuYk`v}@F7#~Q==xAGjJ+dV{g1z9FA)Oav5TYd3f7y6mv;f1Ug@IY3io`5erP~M_Wl0P4PYN(kA4rns%A@BH=-GbtF4CubEp}gt|dB@wuwu_TR+wWLxE`)Z9hCFDJd_;2J>EVpbD<AlBZ%s4>?67Vw=S3C~n%w?ygN-Dcp{iMccwWFnJGOF(7`Fx_9ZM0;X?i%$M@b28k=yH<W1(1GC#A&KuPh~&HO?pLWl@YI4#EK2<RTXy4BkuFEsOJn(!O=En`3t}U!ORqT1t6IP362S~;JbBK3=@7m4fZvv3OS*vl7xrxhWLIz2;UZ+uj?e!$d;g(zlzB{69=re2?jI5=_onTF{Oz1QbOm}x40pd5sY2UdZIXDRtU|>CQrMGS;ZrzGT+14eaF9$B*6Yb>#APrq2KLkq^8fQR5k`Z3Hrb=-Dn=b4>z;cu4v7T*a(yC>FAI>89%%5jJFn=j$9`JCaRs!F^Wlb~|E|18m&Y~*O6FU^6>lgwi#*TyWmb;cG%U3HMFGQ%Brr8jx*PNZ%y;$z^FvV-$S2N~j2Uzk2@#N6!X2_4`xSwJUCdW0Ry#*or08r>H_JV``As2^i@R|P*uH;xLUpkH0_)WZ!&!gH4Z2`VkLRv>zT&uOCPsHD6ikYkqr?<n5Yh~*)GY|NGyXiTP*M=fBvQ9hqQByXV!>bv+%b*Xm%?$sa#X$0Ojsa3e+i>FY*PWToi{>~`o;4-5%LW(!^5QY0%7$dzskSrp1paOX`JPYAk~JCrV#mqH!-!NY*%tyhji*}kk98u1KTD-Wd4sIQagTO;~Z8^YZ7Yhj;cy@s7ijdbJ*d5|48I!IEwTcOCuCf4VBxVmk@2k-r>DcJ)?xXh!&e<dIe6opY$5n-aY*?7|+%I_E;u3X<%5BKC*`2-7A{B<BafAQXS!m(0BoS+}CMp$_c0b<16Zc=dSrl%T(ouf5Cp8W19P$;Ax@r2_jPbZ@80|FKZ$E#`YHlR&#%bSX<J!Qu*+SnbQ-rqKecYMA$=pZvdR{<-<yEcz)j|CW#Y(&6Nkxde2i5UVZz$j%Psg=_2O%&km)xR^?acj%~gaR=lpd<N4&3@714?#L~x8c9YSPEQ6StKV$Pw`olU<vwHAn2!SHw5i|oc4S%-#C$=`ClF8k%^U2k$=Z8-1+rjg^H-o=yJs!$dWE11lK^YAOmwB5MJhndgQ@JK${iBM5+s%JfpPQ6M1liW+#rXyH@aatcG4kH%rS0!k<aJ2mh-0k2tiCL#63VcbKG7G@-K)<d+owR~Mis%h=tf=TFl^kn9Me5orThv8|D_H6UBt(XJ)0MmUDqB!uNLPR<v<nBvO4yfRR7_70tTw|0ktpncIk0aQTDyRZ5e3udv6YgGeEXS@Q!a@o2}c=z&paKt>V^FcPieAlN<JcO4xJ_k-Gp13RTk1mFb8DI}aYiYjXt-i;Ws%dTTh=4EY)gm6t&qU!n?VEy-6JKuMAEOp?FP0K|+B<^Ru2R<`n|?GizE);DyTI|dp%lXv7ha+r++=osOTTv&$TlZr#goB+yk5Ul2x-F2x-<WmaH<suR}=B;m$@|KRraq8d1rD*&02wC1B1F@;G19(mmFoZ}yKo;vddDqqhko@Qj)tivn#;yz|(Po`F5Ak)O>P^<5;Ph)qw^BH>vN%YN)l-kYl2(`%`WVih{|X%dXzXD!bzLx!Oho+fd^Vwh-T>lLuiBpJ!=I<;c0y0`BU`{FzHNc2JS@<K0Ed*asn;X*7>h_j@!IZN?LMx#`9{}Gs0@V!pQnhf{9}B}mz7YPJev0spM8)-vC@0I<b<~2`9JYbj-)Y&`<Dpn6+|9To#Vfreg578-aAi%ZCwg;cl;@YvBsmnmq20^OBeq5&BV1#`ujIW_<VUxb6AGjBT%<ZK@qmu@xV}T1%X7xmGY)*+6VN8I*lC;{oath?15BdjeoO>HfS__&Bi<#9#dHoiImjMMDVe^pLurpvw2hH`#x5j+cfxiiK<&6-sjdgt}IFb)J-v-K)JiSH`)E^U%dcA9e$x4UR$_C9*io(jZyQF`vJjU;suN4Xs29Vv*23VCTKwn7QV!GW}*}0-N6{pvDtfFyXg;N1?>MCxc%2b_-p%~Ns0@aaQ~h|x<wCz)17hZ5q&!75qc!`_iK4)VRwg^{tu{;5~o{xG5qUlA*vo*FA%J2M$?CJ2H)H$B^RGD{&nCRVmaZvA?1UAAc(ka*>y*pfS@W`L#ZWv_(^RxX{2b8)$ov=C3#Hs!;4&H9kVr3IrzlMpnwaXAa`Uw?JFspxhUSSaDWsoc!H@bL_JmA!?yS$^CJFrb8>JV1>mnvtU$<B<BIGQ38_vARKYz#Qux7R<ck8LNeG;D!svNajj)BBt$Zi`2iJhQYWbT4687dDJ(E@2Me=ESa2+YiVcwt20HDGhTYB~sn|i{*rf+%>QuYlA;Vvcm(@0$Y)1OBO8TzI_k4WJ`i3QlEF%Y5M=(Pctd?ZHvpOLdA3w_8(ukz@d<RbJMU&0?>frh;EFaU%Vs%nnnk?sMgD~F!mfCF%Ts{k9m7t#b1`!9I)zYN%}29Nj9`h)w7Nq`awF#a6r!;GKOvK9#A?b0)P0)#$LW06|`opRqETt_dy1BCV<d0HTqx|?E~u)w)VG1u(ID`mews$m3ll&1jDmR1l5?Ez=mQx!i4ygj9Y5smd(`0ry1?65ie6Y&0oe(-AZN#kOA&Kx)jB3+0>C(^R!Tqx5~CXjs6$krOnd`&<PK*Vfb#hsU52s#*gRCNW&Ui_qpUi49~CFls!>K`ifhDs6w6odeVy`dujmC^xtt&ILD`Oblabl^DbqM>7~B)iGG8syZK+AjUKK7@b(q5z@*eeTbFpJ!uiHTO`K2jeZ@9+h(+6YU+-_4sz(*xxz%xqOOi>dK4QzMrSuy^wpeIw!MTeRNMVb>x3^z4cb-KJV3MU4DH2HN|Z7H`V<$O}xan(>LdDMZ`|^yf(~cv~H7yd#C7r%ZiVE=&$U{xOv>^toF$4%It{AfB5<Vkd_dvm1~)b+O(w#>R14xO$WM)h2_kG)u6NKs6h7X7q=EIq76vJ-4cHn?@~rST?}g_C_pG6IA}Br8jVJyaqBt|b`)fu6=1B=1ZA_??anYlA|V3!Xk=h8E+7!}HQF;C(-?fQ7MadR>qd~Waw^deo^x9?O&SynYgrr5?!Vi8-L%h9l~3_LX?*sc%B;5|mv{Hid&=s{o@+Tg?Z@hkYJvN5dGe(cT{u*98K}4bC^fu8%d&Crxw1_j&5vbd5p+I|YndcT(t)gi%*dT?NCFC0L`@uwbRu!oOA&`7aS{sFS_NttX`*VsJwNN~yi|QlyVFGET%ZV0I2YaWW~mUPiXZAuYh&F-ZLDb{b6Jz}sCXQK`hb*&x~ha2MzToZvqq5WMj=KVrZz`3Lfc!6uWm8Q=m<J1WACC1tZs^qjD|{?xufLFnu65Ng10`{RIkmn5gj$%+WO<y+t_yZ$H%+a*mjv3E>oO{N^^adE^O&?z~OM#KFQ@n)nXsa8P9AQ5D@Ap%26oNW`zeUJeG+ENb0PWQ9y**+&@Qd>rG(2e8%RkCK=#nN?1KEszC033Mr5YfG_orwHcM7$pD#Lt+^G^@+^yU0b`eFhgr-4h0?483i}>)vyu=T77+;~Qh}btC=#XCKIiCuG`4^5%-*=y=Z-kND3j%b7S_kX@g5Wto)PfNsg((mk8F}?dh?f!ULg@0PG|^ogir-kkj7ljZgA!(0wLX<Nn*}VT_T9Yey&i77dZ`8A6YFzzWrUgs@Q#bhxp|jOhg{TYYuFIjjd9xPNy|^r2RJw#F-O2)Y#@2k`dUSH*lzVmq|k*VZI+do5u(Pb-SN?2M3Ma`om+$L+RTgpU#)B1snPy<3BYL;`BA`93^EU^H44sE+ad3a8oIy0#DzCnvj;hgsDnMHazY+2pXY70vaCPbMbKDV1q$g35V54x{Qo1${>nUA-wd$#nE1|GHUWaGGK)&m-IN(SwC(|Av)UDNzx*{fC$Ko6~@~UMD=3rB`I=-74KKNt2h4S16cDafSG^P1(?-A(LW~NZi#cmmEz9$6}TysgOm0D$O$usvn1ok;K(H`srW~`H}EH!s^8;Bi{sBT7gKHfJ2;!hFw~5jAMBR%iuovZ{a?5VQtn2;l!SdUqZrK(dmvKIB$I&Co>7Pf?a|OpvL4vN75iwCBk86`5I3i(s~CITdIvmQhq#XSLk9t(F#%p`_I==>Kav8vt`+?xw-FX?&kQ=Z3K9~}gOHgyt?hRDT@#U_3L<g{Y(+*g17VT-uYh`)wt5VPO)Cq^8D@oe6oPbRPV~t{*bDZ)Ecb&(?Sq*rz7SU#VlG?z_6pPowpSo%1~T*ikx$CwVzZMD-6@h;+#5r7&9N`ChGu>-rt?@FBHA+s*x{C*ZMDH8s<l8PjsypGW192$R$(;24SNlVd~;u&C42)OXF(-;XA&-Ad4^f{ja#gf7Mu~{EEa(a(0d)@RkS<`+ht^Z?N{~X6xn=39-1G|c`22gv>~Lo3N=2bqG!8>4g~mPs>T!@eWZrsoB*%{IfR%TE;MOq#SwFQ=g;`}^-ZtuGhHL5<iMj+<qn$1UmW*;_tLjrBZ@NUL83A*-{PW%rS=<>7p4ZAj7`1_C_P~^8C9EVqwpebaF`(pjA`?XdN)BIon2dnYTAK@f{`J3^JK}IuGtG^={Th7smWZ3+o|Glo&3_Oam%qtC3X${I}!pciY|nS5$5sbH@>cZH}NPzk0y^GSCO>d8=yKN82CNRe9@DIR=URWDxjV8ya)170SeeIF>FrxzD201LsiEnm1})@J6DwOZTiO=kX3sBYJsCFqI#ZM;qK};DOa=T=?Ftco$r=Lg$fy^>Crt6nXL|qTva*wwVx8C!Vm(O4^$OIiI4)P2@^V0l|?3|?Kn4JCH8jP{8$%O7UfhSQcUg2<{M_38_!G=F+Xij#k?V(vzdYg@lsMw%`9vCg^fKUatjKWDd%tOiW!?m=@bq*4Bv2N@>yG!bJiSZ1`R7tKyO;oWmXlnX-SwO5>UO!3=sWAVtNg3@^uHO%r_<J5@nHAf3oYEk5mVra+I0d?*+s`X!ihH?;xBG3=%0_^@=9D1O;m?Y#+D0m5k(UX%cYaVipf@FqdR;T(BWzmn!2G0+~tq8swA4`jfmr{q;UW;=!`yEr&JKRvJ{lxD!TT3$0yMD^go%dHjS#TpcdT*>e+=$^~Am9iCf2a&wuE)zSSixj~n~<v0!eF0~=Zy<r-!_M^M82&_4_0zuouc4uV4nqQHMa{(A?^V)ZcRcJaLw%S)`jn_W&W^25)448>9eaK<5Hr9zv8ldzuc+V_2)en{!nx~=3t5l&OVBS3UZC(~ts|<A-TPeElk??~2bgAxu{Nu|vYwjXTeCydQSJG^cRMwF)>V*^)$o62M=q#M#49l2|S%ow$5^1}*<|-%X48uhW6FA+L`YZfc?+{=j+_yy4W*r;GS0j2>)lA~y-HxqS7R+cE`9L1Bue-Vz7RPgiWJSn?xg}ti^5>0HXoGgz2M~MtSaKr75>|CWu8<#}ZiXWC0IaOx!C2|w(2b>Sn5Yky@SSscYeAqRLO2UrF}yk=F=2~%Cx}q=3wZAG)A54_foJx!=_^g8Rk<AB7=Irq{vq&<@FV9{&miYVvl;a96AFFlLzK5!^c(ocZDF7C^19lR#v5@@T}aBIe!1H|2(J3_$d=Gnq9OY#n}t1Tb)z9zcYnpJ-z1P5k?Eg3oAxY`AOEc87Wp2--PTmrtM^huAeZv9wQM}_k${2s|6NkA$|^Lrv!=w;BH_?=>!4y1uX$7#<xJRw=M`t?!GQTw`qTN9Z5h<OP(yk{KyyKCHqE9Hu-7f+9m7yLF-oxcc}66at4<;B{rF4axgpF46fy~kig>NLNgysxsacN#Wmh(%ua~%jE&=?Au?%d($)`$JBUyx?S<OZb#m~dS0MNjT`28xD2rtwhk$*PaqgdZ2;=W24r45ZWkNrFT8<3KDDq@32jI*|cuKfW9hPzc=b_Z$%;XZ|%3=Br$yvbyY(ZX3Q^(1%P!!CzlLbcAIH%c-TM<MaLJjGn<@K8rV$pqy;CPEB6;5ty0o+^F@jP$7m?q!4*T-lQlLa%{~G=>!L`aU+k?%|I`3^&<HezIWTnlgO&InCV*axVtG%Qy{|%t>4K7QS>b3lvdtnHiT=Y{8iFaF+cfuc4jy+%t`POmAJ-#XNGuh9kEZR2?X@1hqJJI%fcVq~<u}lFv6r1`6zzrWR;Z$&CNhEh>|<n2*DLp0R}|$YMRxkgw1;y5TW2b|h~kw=9BWHt@^oZoR1%kl#hOM->){^h8KB11_Pa|HKHQ0mgf~KntgNE6iXFpoCzDYOynZ_EE)Tah|>+F=mFH2&myw6d-|eqZtb~!OSPVQ_T>+&3`6HZ>>wR{lg6{R}wG|K~4r5_!fxv?J86%MU7THA2K71(LS+uq0ABv#2^4}9wry!jE1bNl<@8-(!gGIF<Jsj3m4~E9qu&evLosZ&mm|THoiz<H7qv9*^*R6q%j2ulr}6KDdaUz+y)RJC7y|15YMt8bF7o^Hd|XbLC3t6z{Fen8;z&AU0{tq*A?X5omXsn_%Y@2Dx9&NUvzLe%^#nEnk}<)1;mi-@!w;xuQ7rf;l6c{@|1(dv5GB=Ew^JJLApbdEm#@H3hU<gwR$So;@dNmUn^7R#iUX2p3sp<zYcCo$ceCc&eZVTRj%-Hu)PGzzlW2xEW|O4!$s9Q6p;Ay2HEV^po2^Aaih&?T-{sh{FbQ+*kf{$j0z;w2r^p{%$LFM&6r%s$-oDlbdIs{D17L9-BWKa2~rh4vwg(F{y<Du!vB^(B4U`?pDr}m2Raduz#=1B=^F2GZ%r4UtxfQxWbMevK<=%iHxqa6x`(#|HEZmi;xyg2=YVKg<Len0Sw1Mi31kNcOx*PuSDbKY_Trpdo)*}x?6V?u_b#aMJXb6?lu8UmdPqixtqGOqBQO$LV~hC7Wx7Z6@EGM~_~VPkK>kd&g=o}X1#k%uteeaP5EET*{SqqcN~!;(yYFG6e|Z}^3E5VkW6QphG%p#uDRVojj<E516dkKciK_it=-$l=28lt}Ktnn<%8aCA%UX^m;`XkcESe19Fum+Q01#+DfN|xr09KyMgkp2o>m|8U$?$MK@}R?N6I@O=!^!puZh1VT|H6rLq`dgHlDxU<hgaOFASP`ZZp?D#oO%RH;=@tutVF{5{GA`B?~~^W-@Ckd3ox@v5*qdAS~N~gZOtRxbZHhf+g{MXgs!>*0Q9SH5{%oJJ<XG@ob-`cKn_r@Ce)~k+YGCEij}fE6rj-CtpHbVn6+hl6@Ve@$da*=&K)E8{_Sg>1nbA?Z-;^E`2gMZKtrOgi7gqY%%)ii*fnfU5iaOp;2AD~L`!yA6xTxk-A=;}<>>Xj@a0d|m1vYYcnMZ3Sr#>IO=t_yMU9e{Yc)k4bINV{p2ZYtDO*4-EX*ud&QeK!31i^jDY>3x?UY+5g!(R?A*0LgHjsk6$!cxiByI`O=Y({zSE#V$L`~kvESu5=_%4)OHInnQ($Rr;#E?_P1~$j?VO0?Gp%3YLI7k!vTRaQGRCr=P$`JK#iN!j6-{eJ4{@Yo-i<k+-4tkW0{7cd#c?^lW62}ED-8rrR$hUzqE(6gbc_<TW&rV-tQl;qK7PL|!BKngKoo4cv8&gHI>(ZVHn&g5)6DQOLPlh>dpJ-&P9S!d$Pn8M7We+t;I~R`V*`<9jm20uH@h(WF*wRGIwF^Fyln#1`EpW)}LzAA*b~7KMY#^&wYu%w|y#FZA2j%;D8GWjE5EBx%{qQ%zdLjsX%Vc*jBGfIcA0F+02+gmVR$|g4O9W~4h!|&v5wv{n$W4|XVGA@pbmGvWzMAf)5I<;`WB`R!l6;AHhN0c%nmtZoBT%oUOMp+>fhHonRu8fQ0>3XH16qrS)q8+Y(u@w*Un;5WyRMib9aAgpF+dWQ6_ykMRN!B9%_VZ?2Y{-%Uw<DT3rn~{GBU?s0>9HmLD#14KO;csPcR@|RG2EZ)PvRIUGc$4B!dILsE}$)go~F#QD=ul6IC19NK)h1>g{L_?XDHmyVD>*aWE7K7dQ<}r4xSQ5qRggxu;lwE%glBFM5X1_??9kaeVtI1}xqS*k~U(yH8bHwO@3>M&4@EPqTJY7;pOpmy8j?VD%Dm2iurRiJZ!ZFl=5O9t+kX{(5970}KoSN>Z>6ED)9200000000;fVo%_SzpX~xEdcyl82G76^2*-aGL@H>8cD+h0AK|;57q$I0NMcXWD~Lt-CuJyPfj)z+EQi0(Jn2wiUc;Ls#>vhyR-ZE^N(Iy`M$K_i^G%S<k#wXzvHJQRpj^fe|FB>`(_Tuje5vqbFcYp&Y*xoa-CD<*_(8*+sTaQt^9S)pP6BU6Xc1KVavkT?uFlZe9b}U{=vr9m*sQc{gsvRn+Ez@8A)(U5=6p+L&Cy^hle5qL*pi8FlXC5#{^goM98MH`=_9(_$eYyb=9bDwI12rpRs!Dcimm#pnS;u^1bKrxsM9*o%?`HA60hMCc+mP%(DUb0k7n`zqNE2kbr>Q%g^7t$0og<##=wLZ|?mODkM=VdgzWHJ40^RWIIFX-P}coe2?zjE%I{-ySX*V-Z(<|`dwqN_vzye^ba!m9&GQ?$+ss{JJ?!lvU$daM)U75GV`h7OMg)TBV|+Eojgp$nR5qW>pzlSmy$>$jKgAZRTmRo+N>=m8h8dP(G-b1=dR;&a|-u4b|tYhaiEkb#i}`(Q>Hb3w-4@<%kB^EbKX=r+?REkI1O-_lwo70=N?W=l@icVbtx_6E=4N0gg6?aoVy1ufk9df@E+?)Wdmu2c`S<rMWkwZm}Tjz$c93zBd5`(q<R@`i4swF@fN={765Em1UM2p)Law*W<6oF+iG-|Pa~erRM~uG`+95kj%g5-djAb_%jV6|``^%cQ!OkLM2&Pn4joq11%T2>8Eb@RfL|^x*L3j~Wh1<;AZ^ZuIUiUvF{^{2(>-(@qsn#->d4zWI_KX1%DB<J<o)KpkzsqST^uYlv}^z1^X6iAjPKH4#&*d~!hX@^!}hN|hU_kWe9t{@&g2mJ@4nA9XIF>Lp^J{aeJ`8Sema?xwKJfz%-m#<GvXj3{#<}KxR9hxVUC}**vG&UJyyAJuIB|KoGbLrc*3x6>@~*WM~Ddi_<$80muLycWPlAU5owc&(TqSUBhX|j6oD%BJXfP3HK@r)_M{AY-Rg72Y4E+;Q1d;9pEGA#tI`BjmNKV_Q%o4hx>MO{I#FjH08uBYL;4sg)IvjPEHq4z4z?oT+iF~%2zw9`q8}dY;_CvqF1?ugwk^;EQOc|il>vc5p;cA=5mE^&0r@P;1UYdi%7zqWzZu2AfYOopFjvZ>4bKl#JYqarzIa%MgtfLoqnV{=mW+jii=?c?cd0T%5CHQ~02m$*&chLTIG_eG7zUybCXoj?Woigmk%e6JZD4#NbkMw0LFv@I14n4r=w#UHIm66aA;MXU2w#-*tp~XwF)-;ZPJ{MxNVRg&wWo7#36Z`Mgpo0=M7IBR=!1C=<8{|1()kKB-j9RQ2Rv9uy6z(C%b#1qQhLYZ_!uuShb1v$F(Enz`PR7V*(s&I;&ul6?295@C>L#xllzUbe?>ZqWphiQ5Hs|1=IsUJe!+U8pO~y7&r}JsI1&gXbVVuVXN<?hk9%BonL;Ck(36VK93}t<0+{qdGHbT}(OjqHM?U3?F`j^kX;JRh;29YQ)8EUK2j(eP!Gby_B^qKS{cF>V#8L096Q7T_>=KM8FP6lROx2%9*r<d;myd2fU%ifbtB?y4b!-&Ow4?(8OB*xz$dg2oEKLpFqGOFD4K2HMPJnis*yfPY5vaysxMFYBDuru)uMO}W8p@s}7U9;8%ZXIP7(nZ_7d#lh@A4)`ir%jBqQ(y?$@-d72mxfkesxGJolpr$B~HpFg_id3J%Y2s_+`^;;3y@I#U!D8ok4D<CkI-ot0`-UN|G|x=V#2YyHKZ}&?sYSd7ysbg}xG{hA`^T#}16=+3}~gQ_jmRZFL8AIji;fwfaiH<Lewj&sS6usB^E>hDLr3#FE!UV@!aoh51VvV~(*E31&nN87@t1S>S6R;2}(*ka4n|e{)o^vJVyGMOLiNA<ha5s-&Qb-i6Y8ke4prT~b!vOV^25VaeL|**vp3VUC%L6w+sh3&S|1e@G`rebN07(b2F)7;WZy@c1rJB(XCeBCsP}IFcsro>m0oJ^fUl`x?s$XD}CMRP3O0Rs8NqBD+4hU+ggfWq(6B-yEoagw_taET^)7;k49{)XW8KwuGH99i5=KIJb~qD{aIQhjy*aHutZMDD-&6>h#kSJRERo5v#F;3q(9r8Qt`Stg{n+n%L6D!o3VPdA-+HcM_0+g;WMMsM4I)gm>){NuMdfVd8NMsY^(x<z1a5K05->q0oGPE~(=Z+1yP7SN)xq>w0*Zilr1ih|tbjc(xEv4+x<r;V6(s?+mU79-MLp13-u?MJ4}|GEgk%KW<!-1%>(5&Xj2qAY|_@#xVw+0t-Yqn2%rQW}3!PrE5kB6QP`JSVu|%R<9(8+R0AHiH&TC*WhNxy3rxq{NxSHDzq^nr@|GkofI2DRW^clmjvLiuD)5XAJfT3kJiqgL1n)XRD=22!t6L_ow1k?f=&O8V4C{hO<^M=)WE5|LG1Yj^VfD3AV<Aj1N91F@_ICxuOE}t#Umre#m-)*&)2h;x0vX+OWP#yk8*?Bi)2>gYEUMIT;7y`edj!UEa%Dfc^G<<0}Sjp`?q?_`nOyDc0Dr(2@&Gd>%lH4P1)Nv(v4MC67OS5$%TL5A~5-X=x?%`UJ228KRb`J)p;k?vP#lg1`fH0xN|hV;vZF~jewt~5@)WL!BMj>3rajvQKx8z1N14?p^bvzb=O-NT*XSFWjsY!<NzHf(Pag0cTuPttpW%D!b-wFLAq%LMOlLfshc#^OqsbY%zJX&Pr{5?U<u{SIr3>@N%n4lSBWqY!{|9=txy#=9*8WM!iC2+EC!%869M&9e`g99$%KYUWJ|5a!jgX&L@uta8T>i|gZ4-<@ALuMwOZks)5%iFGs?G<W-{Lwb0O)#@rr4n2zR|h=LfIwYmf*;^0D4UuTK|aF(J{+!u^=Z0Ces+-#9l@FdUA8&l>KC^U;F2xHyhdM$kb44I$a`+4RJKGD+9#Q^ko%o8;?#Ho3{k`1;>84*2l(03hil9J$sDuSq-V6fW4Bs9$mUyj|w@Q8#K$G)sp^SKIp2*Sy7V*UJp>V0Y>ON9qAKUDOs%O{j_Slf-(m=42q1-P@I8uP_$Wu=TUzfzGMM++a)+Jogi&?I1i)A$@x+1a$gmUTQ_%H{cljU$CG~WR0ncDVJ(XSnp#k;CjnbbWsGd@R?RG4h(JhAjAo*wuFY#@2koMZ0Tn_<*Y@-f#s*-%`@}Grbp1T2>b7ejKv?p6IuSRb#r7@p>QNSq3V9YbXJxSUc<sd!!(ykjJ^K4N3vL(u(JmFSb$aW*>teWE%--NcE!&X0>l@-v}5LcG*x0;hevtI3)zK5fJ0R0i*D-|NNK<9d?zf}yYyWKax_;WlmfC}L^r+;dISao{YA8Nrh&C{$pl>#WGOt&r1#d4@p+<`@2ynQU;Jlhh#3pB8KXhnNH4Oe?{LOsi{B2jse2qw%lF7(Z)bbYZ?N?<@5*R><UvJY7HEs?75IgTfz_<AOEORvM^xmjB51>FLRh<Tfl+!YPZy4sOWPmKD?A0t75bSLtPk|`3!K-b_WoK{v0P*+Nr=~5*h-5ux<yG|(|92bp{Ew`-2F+gd3FZes1Q%1?LVXA6O+c%O#<%YH+a{{IIehevYf_q&&m^Nr&R1d???OJV|zH+fL#F+1@?C}2m9<6fC^^I6_J5h5#+w<Tm)qqT5l>VN;w*5R?YGU?@LK#(3OZO-o#2z5<(F5kR<(_0-PiTCJ`1_aFpPJQK~W^yrwchWEKY<(XaD*P=5?;X428nV+Bia#Z#SAIxt%aop2Ir$;1#`X4^9v$pJe<XEsxdXiy$|q9N5mHUuqa1fzYV5;L@`OzYy4AiHI2DW9bG|I1EEbd-=4mrzMnS<C}(7jmDpZ&k4GAF8=l)@99j^<jP&RJE8H09k}7i*jDDao=1{pln0;Drp|zW0po=$Pj^JxMRU29ph2cJ=?jZRmh-dQ~UB~LWI&$CL_dSrVf*MW1^<=ogeT4oTWtK{BdurR)kkK$m>Y)&HbwTwI!#<GHao{`fUjz8RlB}!<tRW9EnN;14&4iM(PXWa^km7d}dAcD-UGYI*~IpwTa@XHTz7Y;SHhuN1)}+ZU!x;R8n=^`tBY}Z``kU?0sM0$iSjna@n<48_{Q)neBvs&qcl)xq|fqxVXY~{TIP+mWaN_g*9~=pL@K=EW#dH;S={AuHEuJ0x3V$nr;3oZO4tb!y2>V;73I(?3Qd>A@^vwbuVxC8GbjX83*%?b?_2Cf^XV6n$h^QDeLa7FZ?$mP=rbt)QuLv^uyc(R4S`_)Eh9Wjt1Ou+tv<<%N4<J&7z0aPwJ{GQYt{dJs5x}%6toy=Y7wDBBgWGPpDHc@djlQ=mG${R(@fIl?Yks+4|y<92Uy>(GcUPZx$6+OOPtP4uJH&&fj?c5Ih}7=tNym(gn?N3oOv<h0h&!G@r#73v^T=CgWgD6A(_4PTX-n5<tfw1Dca0FmBy+)|>!S(FPNSWay$2^L><>TeDJWVSn{Cj?;nb2c75CWRUSfX#+z8lhbi_zK<~KvcPM^Zk8ewSq?OGc%>83%r|uD+<>T`y>Zrdz?4A@8;R&}oCENy+Noy8ZeR%O6@uqd!K%V9TlGJv{(=95)moD*XpGRBkt~Q8D;t4s(*X~^19B7*G43W_U<XvAW&?vCOSu<%Uk*uc12FHBedR^{DAZ*LXF!26&?MVjaA{gVJ<JniFRnFf_4|#@(i8gZJLi3{;d^hj4zGdmnh}k(eLjWlqH`0_qpk9Cga2_9&@z?FC<z14wl`GY09Z|4QmtA6NL6P{u5Rn--r5~&7w&I@!O?m9IjA?A{!-$DjX722WvAH^dBIad_G+6#q^_EF?3r$ak($PKHdi`Y_N1ZX)6h90y3ALpKJgj=9rU-V>=4cxV2lA`<VJE_gV$>rc+Dy`!n}&-vI8s$v8LDWEa3XbK?&^QpgEQb*HGi<NMr##OZ>Td7<Qp5ueno&g1IP+<3Wp4MvD<{7UeSj5g{IZlMXYUayQ}Knb3;L7(h2olj@w#*Qfg=?z+xx!^lhHWo9`OC3}ReMCD$E$oJRBzb=I^V6frTtIZ6Ya*})Dx>fSd%xQ8OCKe<TTRKWodIx4lZ<U01NCmwo8e8N|o$?@79qtl)DA|qL6k-7`0Rn&R=yD>)qku=M^qE&^o?Nh#c?WR{ru-RM>Zee8&lw#*cq|_0?hd-=D+ofz1D-xTk{mrrQfeN;1v2jNG735*;x8IHe~9k~bOtMF!A`jmrU}I}`tQgaC6XW{a<u#()`u<jO}mI4NKr#1^B)>>DReW+2hjj96ccll--PC(O|aH9OD5xdB0sI`C887n&bjtt>?W`9Tb=r}P56Vo!lq~HFF9QOBiVL9iEWg67k86z)h~xBRPVg^&Bt=M!>RYh3>cHyI`&HKfFRa`WEZ(qRcj{2#jOqX()<&Qr<$#CgcX+XlZU(5+6ov-#XL+pGOlL*2UrP!)IpQHnQ;y&w&}Ge*zuW?RrP|fkj3hoy(|X>d>=cHu^x_cqF*hiXA=G{#<2tfitsx`O%T;rg%tw!95Q-B*a~D#wi69Gsr+Y}L7qo=wA9{J0GtVF4`~5}-N%QLXIK0s|LG6z6g72?jFaE~@;w&g$^l>Pjg_%1zCP2Cup-y8N#ug^hb}WSpbUES=d5mvjg&~g)@#c4(|xL(tCne1tyMb{FR=mL3&dc9&hT966D42z)c^0{O|dx31H0hDB?Q|5kv%{zNd!aK8(R)(E6l5}`9O$|*e+&mUF2ym)Lf8T59;^zX%dH<1s~Ejdq@&7xe>Amams-Q$@2u+M#fA95CAk-rdDRAuM;<sfZ!A#r00g9%w8L^Bsy_WevA}s9p7N0ntaf=?s^O-y-kRr-liqo0^Q&@;{(6{gFaY|->SZ@3&41ll;bp2D8VBj2d@tn_s=kTuLf43-~JnLf3xWb5+k_Zq|teC=u6@zRr0H`c7$l&au{v+QNa+^-^m+m&&1;5z?T~8M5lAkFC?{3c;do;(u0Mz%ijuV9!s3Je4irhTDuj%lM!#$se|51?>0JKkj7mAn^2B^i43|6aPQ-!;pt;v*HcJY?5QDs`;zls8&aIZ*QnQk!RVj%G7^2RZ?hF>YXVPn4>I+X!jf{-HUh(;VXx=7T%(oUSf0ftJ~&L?>_Y5@4D2cCUS)3@n|f@euJu%j*mg)7TNz8=ERNm+;%;^G_%9vdnHTBFA8C-UG5P)kdEu1$yh!LfqcI~b!bJwk=qxWwZpsFZK<K`fFndj^0)aD-vXWum_c}wyt)eTEeGU;?+Ghg&0K!kNEJKLFZM-7B@<Uy4OAW4!YTJIB9;;t?f@ACmfAXbU4yO&A9Hk4c4GV<7@QXm;e{Lb1{mcT+l*FE9NINj4GZ7drlVjvELROE{M)K$+hm}ns0!1vEO@EWO3N#%<`GGCgz1{Om-0lsVZ`3n+tCp00%SjOYUG!2#6^EoeYP09nd`F^X$_!|6$)?D>@UyU8hSclVbjo1iM?T<6@OLEv`A>+VyaSC*MnnX6@0pDRSBfUUJmeQcQZq~$9v=joL=lKs@NF2IzhP-<wB=KoJ>P2fs8j+X!cX;WPGoj#Kw?~=&8se}mD%AiI9`>CHk4cd$Gn#-0`&@lSPs@u4rG4s(H}hly~88Gii#A{yBWCOk6ogfX#tTtDNT6ld{2#}TRZ&R<nlV9ciWX?>lJ9{g{1>d94bb4vl#Eu3IQe=@t;wO`Bh%F*LN9yn6dl!-uPF8%NLnhlhY>_aV}1gM<rM+Q!f-e$({C=>#!X+R^&_+F)!BFxwukdJlt{)oYX-4y+$tR*`lf1Wx$xRsG1qh{QOv;;NQ_denon)CwJ_wi6)j$E1dKJ(QQ{!e4ri@NtQ_Tt74o0=qTt5u4!%OWFo69iAT~3EWsTJ6;&uJIBetKJ{HfI3}FgIaXLJLuDk|-J;tu=e*zRFK+rnD0ai_{-gwsSV+$tidlC2&Y%ro1M6JYg8h?rEPKlo*M9Yvv5ie2NCn5ZFc4V^!C#Rr+K7yeE!jI$q`9mKmD&#vES0ybPHoL(#Gl#$)jUP;K+v>>~68pKJ(XV;<t{GhUj)Zu$?0PM};*C$%!B)*CwPv{kcD_qv1H>J0GlrByWC%7<pH3qgS*t*k0Q-vr%yebdt3az|jhMI0fYio64}p*6I56-k`mTb2+Ono!S^ixvoJ^LzH}6H^ro3JC#|-miIz`iWlozB6{}2xV8&g`p(EH)R(bTypueDvAi$!~ou53M67(!t%kVLEtJe^Hyp<J6KeMV4u?w>8`s&AugM}sfwlNAimbMF|~?D;~!tRum>F9fS#1F}FEd)qmdA-|SHpjcsv;G~cnu3spV7wAzpf1Kg#y0}4oQ<->SE+0r8iWZTM`)MVS5FIxWvIY(nY3Z$A68wrdbrf2;hb7vx9@FM6r3^l#7S=G*1V(`oTs9WyD0kM4K4CKh8njmt!;lt6iVaG<VMfSQae*hKg*nsU+0AlS32irE3jjw+X4_H5J!TlX^kU&DrW`C}VI*_)Ypxv>NTT9G@%bSJT^Nb}I_^Lgu4`_thi@`r1eYqz9bK1)fNW-+2uXp9Q1O>P5V{~OcpuYwir;_~$pmPxF)sL3%*g4ZUOpV0N{iCoiT11LN4ArmM6f^=OUr_qIWDvHI{c}cz14-7W`u<KW2@_wuvCG+VO~yq5v#dbnVLA+i(yg(Ow0fbyvwh46%Vg?@d)ELq73DIa}`%*9*aqrMp}94G#iz(v-CIznC=NY)&@Dp(KvH2A-`A;Wdjov=OZ6WCNRSwja~ZGsB0!lP|PtbaZeK$gg37qWK=ss=&_pHnC1(bR7A27hxgF-Q9{}1b1B^?04RYYDFl`h$>`$(2BVI-*2xtw%|Am&d;d;w1ICTAVcP|aLE5qlveKMkubfIvro4FMK6|T^HRWvy90zTyU~o3JiLI&?>%KB^3I<L8)DxNsw;&L{vn<k8#14G5q-syeXW#t2Py@OLzge(hV4V788q`3=3G<Kq(PZ)ZpIFH03&{|W&@q(*6oH53wfA2NyDSSZjn6OUdbZkHih0Cu;sYT(oZPZnn`{5WyGShyK9lqqUO*aAAsqM8l}7q^nS)eCTVJwSx&25+OWD;9N0IO9q{=hOF>NCd+>rl`u58V{*N(}sG)hYiA_8q1^-yvM;dhqE{-5M%<u0aDJ)n4GmV$QEY~cPdREn{T#r>kG7wO=$`XB>y_{ocr>W6a|m9q?g;T@H%Si$A;a|>q;bNK@Y0<;WVdk<@sh&|6*U#^a9t~y;!R5WbVWx?QYEzk)~ND>CsEB!7y!9a37<_N2!^I<!ZQ)eox3(}eSjfJP*bSzgGg?@hzAe{B9R!#N*$OU%?>kPm6KG`T~vpqSuC7mmlK}us(f@(%4uJ()>(_hO9&*OB7Yjmy?p3TZ}P!NbH&(d-Lggp6l1{D0j5}0>R1U>}*q4ND(&#E1$5e7fFM*p8hgBY9-4qIkiBh?GP!ZwN}3%8+ml?cU}Vr1cKs#4(e;o(_Ihv&LW7NL}%10L!;GZ{cYLSP{L3gi}HA=&FJz$Qb0>&V2tjp+<De^Zo_Iwln!(fK(%h=A?qz|;eYD@u&-Wd6Gd`AQL8BCKufJVapLW8rJNYn@Ov6j{VuIhY3Ppl1G!C=cT!_RhO%vtpn`9f=549Nql2Rd_?mtVgf{49*S}Obm9w6xU#2s1fPEC?NlWb-S{v5=ZJMOcD~Km<ReD+$P=y&e|9zHtm^%sQ^wrO@9(ghbYyjy&IQ95xzhaB0$_fR-it!!*o}~!O0-s6&=N;XgaW`a%}?GMmjz=j{~r#r;-XBUtyCn?*+3|y{YOuV<pS=BU$`t)vDf|i&j$^Yyrq$`Vl7Z<2_z59k`JT`f{HXZNZKx>p>Zqp4c(sB`s^>0qr37*L5jJOV(SDvwsMX_roT>Sob7GI~XSZItPF+I@5A947rL#D9pM2YY<W+VFhzt1)}Imc6z^o2Pp8l3|q`p6%scIemAVF>8KY<LR>m-3e*9}&dgcZ)ysHJN=;qfU;SGQ#hWO#ya4m|B%|w$_D;94*3%eWcYV!K$lN2Jk*?PMfwb<h{In1rCqsF#a-z{x?=r4du4x~Hi<nQh>)r2FDKd`<&5--Umh!+`{}A7(xyqyhYaO*%TTZ13dHXgqODu!!_6iC07Rq_iL#lt>xEiG^!K4PT33g%V+CoZxk*6hI_chX2j55Bw-r*FZT1yuLlNOHI3J16pL&seJ-vfs>$Tk<5nAWtLYSJjsBMH>)d`koEH&D8R6TmN@N`TxM-kzu2NO$vQ;`pkl>J>dhJm?_k(<1`u$Od<oeRFr$0|$?j{FP?$H0TJAmM}br4GhrvNWt1YT58>V$pM2OQziv+hyYB;{gZX~KrjTE6x}r~&yV{HTXO)?<fyvsg6(*P<7{tqyiGm&G01(7#d$_b9=Qt{tl#KT5XE$lTrvrOWdiy{SRCAjt$}h1`K;r%v#3<mue~C^d-RR8kt3`?4_dP^Qo;Z&LJX?@)%(Sm?{dHpuIp`;lJ^`b;cP2QRV(b(hxdbZ{4om9KM?|P0kNADe@$dY;Q~t^hLzH5D_y7#`uB;w5mo)f-4+Qz7d=syrF_Wh!4FG7@GdORrz{2kE3DectIkFaG%}3cPbw@am@W+5Uu5jb)X?W9;-)g8cW=}u-c}*9PR(WV;SAsve@;OPLszJ&{H;;|(TqxER@)372i9e^pB`7V7$-CoX-wf|dt<;>z@xWlaBGP#5#twYTJfw~lvKzQ&N^sG6gbW*ozqKXES*2-)C(Phv}T7TgOV-^pQF0PsVywA$pVK#Q+29u1L`pU!n0agcKT@c79rg#S#(<*daZx4+{H~BMjC4ApFt`tgMAK!$Q1_pDex04gJq1<7`KVH0&bEtuWsJd>Xk_x7AOg1#d-NqR-_68O26mK8)`f1k)}xQ-r7OK7_+}R0iV+b&cLS0jtVGFx04qSI3sGsw#dl#<^jT(!j)*gfqH3DH1j(l>J6!Ub9nOSM=^r-;&tvwLARG<oq-}sFOh!IP_)jJ(x!^_St;g}M4ChzpSmb;eu0sQ>h$Z8gt{1PH*4;zVhIqj1Jwe$54v%{b_vI72=oAglR1_2pr-`7xjxHGIf+o~6hwH}44Oyk@M1<}riyI3ya1ftHT2vZqlddm3{KMa99LHo5k}4^gpNrw4$0au5AH3rVGsZS$%TfD&pPu-nh!VS!bI*Sg9*WE!1vv@kwZ~OvcIJdXkC}aIcB&3&Q2-<$+IJsRg9O)Q-f&wTPa~&o3JL?$DfI~eX?it4&zq?CiHj0E`0DXn4b9?B^$#pzFAYySsT&~?W$^y&b3AK%zQ(qAttY8U1NWQFhLB-+H_-e4}bM5Vr|c)KCHMIH$3hu0@0Z%X#w(g2>B09io3s@sR@=~RaEYJUa<flvS#a(r-ZI4Lci{jDzAsI#_Qp4Q=-BD&{2^c)Zfh>(hnlMP}=(N*Ky_>$acexYi2TEN(c!Ce~jpeCe0pS#U9c0g__B+3c<=0z)DN+A=Q}qWRJm*o*v-zRsH$N#P#&l0H*L&Jv9aChp+|19@R(Z5`j);oikqac`S#O=)5JR2FeNEaXw8-wWM70XqoX0*fqG*q=>QP{cvY?Ttz+wj`Ui%27hq0oT{(bhmluP_RbNIdhWG)0cxS;`75vCm*5(hZYbO6$rwdazl>!8pc(2@aHoOEeH=OGh#!XMQixGzn3vx8M@feJ(<Ka`jQu-MQOI(y4Y6DYdro2oafPUUCo-l=m)|*WogCzr1Oc{g<-q3^RTONgGU~WRN+DfAc4v5a-gpN(1Zlhs-zyU+s{9=@9KPZcU4*WkvKokF#}WH#31^2P#Jw&Yg7l7U1>S6+hN#987*b>a*Z%N7j><Z1$QM9$>I--V(_0lE?JR7Ah~BQ4zJGg;w`os%<j3IXk{lGVl5874!qH_I5NLyk-&yi@DyJEQe6Jb}S0Q8B&BFjlC!Ik_h@1}s+LVwRKk#t2ZFo^SJ}zhT9&0g1s8b3Jg2LkeJE&~}e|}<~UKYJHBF_5PDq_?OvdxQ{M0WS)%gs$mfe;Qn!#qq?tO1b$qX7^qgO_M|SF}7_CR(7ys&P_CJ+2gH(1Y@_H%%l~Nm*Ny?G}znUylFAwJiJVx-#}@ALy$7Ni8~6o!uaQv(a8&NPDLfvb*pv@N&6mx#)|3?>!D`umel)4qCshIZ!B`((X0)ge@tW9~HJLtEKs-+%|c6u8Ee$qHwZ|9~BC@{r2yg{*DZsAwxGmX=Z>D4L+DzL|9Wn$eU$7{*O>LY|x;AVyn_D+h|O!)QMEEh-e~942+L-`}GhYV1owlMxY7U^rmCV3*06bsF}DdbIDtJ&OtP7v$%p`maSi5wzjI88n{^+3xZoi4aI=Xp+iXOT_#!9*(Ad-$Eqx9^8A_wkxVAr1j0F=YdxVh;hrYf<#Nw80QVcxe9*fv6AqZBU?@yqwDnZ+Vw%W*X%ac7&;5d<FE-5=iZKw=*kc&KyocMynItvs0yPUpM#g7o-%q}Z3Jt2FLPtx#kcx_m%A>i~R)5tk-;`9WT(Y)2ZQEMIvUh3Ds0>0b7=^(P?f12;H4N(qV_Jj33jgv|kmrMib>$MpnugXI&SE3qqp|VsjR!r+ck2h(@J(m?a*zAe>~v;OJg|o=MvLVygf9!xDD5ehz9M;5EZGPtEI~P&xog$V<T<fF5k=>{5U<cd&z(wftxtW1I61kk@WP;_7)nvHeJ6!lnvwoSYK*$D$FN6E3hN}H$96i3wc1YGBP&~?l*=dKCEW{sRtYu9eNLxZd6Ir9pEOu2G#&Q|Ql{-4urJId&Zl%Vh=D;3vt+RCD;vs(B>ARm={BSqOWoIupH25NX?tUL>ArS0Tf0XP#^Y^ZCiEDsArOu5!un5hw>_a6eeI9d>}wdzUzN&-`0&B$YbKE`7pscHC?Ev|gJ{|RP|EhEPrB9`PK8?}sSDXEl`1tf9BfE2UY|2(<CI2__ep;H{Y*yk84g#cjpUu~^KM?_Oi;5>ByMH71Oa<LLy`PP{4;FIluweW5Rl8orJ22b+n~?qa<)cS7p*<bZ<W@}+Ba%I8mw_mu4ib&ypXS;G*c`bf1jrBP{0MmWb$kh-+Z%2J|PuZ_}HQEQfYn6cp+buQ%D1S;ed{>a5OclUZ>^qmJvSJ{)(52L{x`zfS8ZN7RM#8^|28>?n~#p11>~-l^_dbXvnD29n)xXvQAU7a`K!ufC$841C+2Bpnw4k7~qlUbUvkhia)&Rpt#!B(!O;@u{Sqnh!RnOC}}3+JP~e6h@F~clulA%Wu1>DS)(gjw^EwT|Kl9pqqcq9RVpow{M0$trMwk)nH6p&zq_T>fVmUmU3;a%j@?<<=PwmsNeKD&ZJbd8!ZlDSv??1LRnvzL(Sv36yt4YeQ@H`V*5_tEWfLU3F}s&Naw<XQWnHCG$v(Pg+7)U%O|g&|vZ635*-jsY4xOqrbG&glZCO^G4}t6+S)ai+*2M#z1%n`juLrxW;(%x%Q!g$c8XL8SQ~DY%S{}NwZ5aq#drijsIjKqpv}Hh=uQSBc?b3u?2yc+mfOu{Pf~I`4y3aa9ko1lR4~~cLc$OYqA8e8EW=-y1Eys`}bEjpo^-oRG;v5yLj9UqJvqu+X+L3LgRGlE~poGt4sRz8$=g$jam5`QVLp(J{xm>uLP63Yz5==QeVgd^|=m-EhgNVWtK?RM%(*j5?J$m|y{lsgdN2+qt4?MBDEunh?6h<&1KJ9isO~Pv;t{F|qf>eTyNRb+mss%e?kS1yeciJg(;i8hLl(=Bw(mEq`!di$v;IKSs)uaQ48C7e+C+>xLC8mplfzs$+34;XP0OLvt!<<(H5Eu(Xm616?r|80!BGbgASK?Al(-e^+3l=B4TqqP%zDrQYaJ^b^>VQv3Q}T#=1y_==9hJ#s0|LtlDQFPk7Cg3P{UD+tMD#T6lrx0K0}!GrFOb?sw1nKw=WZ_=(?HAh5R8(LjV5lL3HGVGYD?Gn&_*U^PnK!i4_7%XBSa@9N%>%RI%Tv-63UT$qA9*8fk6MFm7;}`S0j|b2fMbB<-sya9PFxRgj$?vEly~*#;-1)U!-t4UN|sU=m~0Jk(NeSrzoSw5fL3PQc$>Nv3Lp#TYfT-d61(U-O1J|$yw*@ODS+VHWgqHe`8rzw6thtI#jxwV`F;+9^0-^Uz@AKu0MopS0k11AH%+K>y+N994IT<2WYx0EI~v?QyRfh&E`m;UOU<8wo0cZ@BY34mq@5InCZ0|&;YYA03;w0i9-T;JQz$;Ad4eE1VV_@jSfcjKqXC8Bt=Oi0V2u_006)M03ZMzUy4{DB}GTGOwMA~z(B;~@vG%MMEzj7Fdb@v&aZP@ehHw@U?bD73?Ed=fu%mvI!px$IS@JdR|0PM)&xcpz7Fe31H$ct+W6Mx(twS<C#@*#`14nU{Go)?951;(VE^O(x8Jw=sCOFdW}@BhFkpEBJM63WmHXswJ5sQu)ED$ucfIM*SZPaaBjvt8@4h8M?!W4v9NoO-<PdOqA(aW}S(e>Rp0(&!QmYwLz3STf+-Bm0+~P8W%{`~Xz5^6Jsx+qNr>``~x9BkBZ9S#v`9dx0KL5toAiiBL2ZS<p>YMju7Nv_d3vBc$8D}aFzGc9Aa4jNK9(waWtx`K<G$!(~etIf6PEJI9ehTj_lp4B+S)zZtq-B6sdF{u~lY$r{Riixmk1Wa{R*w*WOyj*h$R@zUu&hAPz9Ir~|MypEep3QUJry#;Z|ezHpnD0PS65*j)gNv1wOf_PKk2OlZ(T5vgwqnrCI!r7HY(b|M5N%K-^g-AS37B)@KPXpfkIYjqq^WX7m$%&a=|9xgb+*lLHdR~2MZ2Ss>i^U$PGxI%aIYhZzR*r@}U}`X8N>cZo|w4yUYn-G^*A8JcFy0!nSZrQq~Y?+XNgFrOv{&;7_y`@w+?(fb{`|VZ3RXCZj;_oB+v@gmr93KDL}?{JgqH*!UmGoLm}%$VpYrwlvzhX0{V&CrQDC3RNF)V{uYNLKM|8+=m&NU$Sl1y@`)k+mPfwz4a<&B?j8&KaehBiG)@oB$VrUjQ5>M+g%!+kywoP^6H7qItmDHazg3T=cJ&ho!pSpE9ni~(ceRJtbp+7AKxm=tucsVqt_;9mL)gjOP(+aR6vTN?@kyj;w^(aR@^GXy=*0gKicRS5j@><S4A(8lcAL@w1H5=fW)e@B!c7!rS0^9W!H@-A19s@QDCAeFrur_4mrFQ;jx)B1#Q!(7bemjDg~o%nn(?`N2`%3(RG;kjFiz-%n-6AXu_tEq==FFC(SD-CwGL4`D6I&u^rGh;?X8<eT`&X*X$vXPJZ>Zcc8kL02f$dNkxFwoE~VJ$JX+J_yLD)3vt0=e4uL2>}JpcMB?9(&Yg{#K^Da|APntO+ErIsM5{Fe!#s+iO4Bvd_y6egH2O77`XNnITAyUfPQfQM$4K#ZrKdgDR@yC>TE(pM?g>G5%M%2P@|mTv+~N*!#Wxu4jFs~siRdKp5t%s~qXFw05~nx7#n&+phW57?m8uJjAjUhG|1t)Y(N^=h_1S*ErmjHeQbh=V=GQ+ad;a4D`IIjK%W+VpD8UBWH8)EyL4ajl*M#7ps9$A1hepWD`^KDIb|Y(SLw9phZ~o<!zY!EJGRNJfM>T#?94BZx1=&g2b`kT)_)R952>#?_pgadzrr5>wX8tA=W7EiVwG{b3nL9G<umnP>jw+seK|rG9e?W8-%-gNKu#xD`3|n!zK8?TSmZ@XDrX;+?Z#yJq39?_~Voh?YhoR-7io!d3yl|CT=oH><EJ42k$YV26Z?Tlt-hOZfO~xM9LN^B;PeUQZX6&iB$Fwvc8JW>z!ipeHTdK%=&s%dxj8*x>y<Fv7NUkkE>Hi2S^4~A*2K8x<m}vG~!BEFH9j8Jp<4{*Ds5=*>jlg$Fb&oM6>}4%bGay;V+|o$+J|LZf4j7!YK>mE{>v)0}!8cl!EXppI_kU7SO8n7Oy?d>HoTEw<AofUwZCM1*)-~ML4XBhU!a`zBqpvY{3St!{SK?qZN~$&t4=Td26wiC8-k_jlpF6P*T<bWD%VUpu5GTmU9AyOkKul??tM1}GF7o$61Yz1*0HozoE2x269s>{|5d?b9R*A$IIN*w6!u!%}V8NdLAi3norSg9MR`V5ti$b=pam7{QFik1!v+<i_5^O4s*Xxu0AR$3q0Xt=97%OtGca5O@518k8y1a3|qcvjlhRv43O={#^0ctYs6jYS6N25YOv^lZSSKhnB=tJ)5v90-ZW*#$n*hISvFM`j>CQyszIwone$%YJ+uzD9`Os3>Kp;cl0-D<L9ATp;==TkD9!w10Ju?D`-B{{V+D}nnYc-{6RJPIzhiDL8h0=3TUS8q38`#)90I0BJiYv{f#v~}vc303hFHgSrC5(lDmdWbPVxd#He%CGS7Uh9EJ|EB0s#Ik4`ZS`y@rW4Do4}&3hwjom<CY5A5;RkM#vB+yPzx6B!BSl)zPSuZuO7nJ30`)BE@p0uNnr_mav`Un(A(FM}<--A?U%)Y2&$}F1N_UAv*cn(v4wkSN5Aex?tJA6JIjl5i)OJ|E=okeW&Rjll<;nST;EWDM>;nv*XZX&Y&qfs|vDqV0n1330^=qL<9LPqUH9%n~Dko@}N|ZOx@&<u&Qys-#5msTYElGZ9dX{jikoP?!ln%rzQVm<Hnh>f-(E24?P>33A<8M6&`I~1N9Quk$yZMEoQouN5&MtyjD5_9PkL~D1a4ZI3z~+W^nePUsQsbh=!E9gYnH^5b>Y(K{N$E>p2q_Py=kT%67?i}4;Lnz<DWRT!*G2##Rh;s`>Z=H7(XLC+6Wg{nnPetYQ>t{xcr1=jDb~CXP3xKk5TJM^O(KvJN~eGMid8dgZ>FJmSN|o@kkKWVse5%`&op#u_P7IIj0faIU01%|Jof+PMFD-Z<F3wMekx?poud2^Ua=jZ9*fAjm4eena+kLctY>W?xNc`r`UE^d)yw4ifchFBG##8{Dq<SGp(Jo9MMdvr|C^W@dQt<I2w48*6p}`H;*5&sECIpN_>MePB2o>mnB$cd=<vDS5U)h0BA>F4BqUlR2}}ikjQt`KZs3IMhZsny1uvqlaHpynQ0Y*Su~}{o<$)qNMFJ_<$dDLhLl6X{=)hil>nmX+A5e_X7thTnj0PS7fudl93L}5~4F0}~v&hd8lyV7M);1s{EiPbIX3&S&cMGd@(MqUs;pkJ_J}^qo&%2iZBxRrridM2-&ASa;+U=@%hF&M?{>?lU0aZJ>2`_g}Th>rM!|j=?m{(G?lQF7{ann7^@W)rFI4YX!pt4pT`T{=ln<0-b2k!hon~RJ8{!t?%un4~}2PIezgJLP3qY)$^hhCBisP=xAg7Mm5m?9m@N8h?G<sy>iZQu+fV8LqFMCxAU`ZmwLFL}R5VC#E!mN7AD@6h-b!Y97E0b?1&C>9-+D4Vk>%`@j7k=q*9Ry|j<`;_`zY(Rll%4x=!C}{Uo0^8WA0n`xIv4QLy^TomhpX#82K<`F@5&C@gp+Qh2AMe>@yEu&tAQ?iF6N6fFx{jFISs*$UsT2!;)GE^ct&}p+$qGk5P+&~3B7es&K)F}-?^J>F6qz%fv9OpX*jXy)7Razk$*99ao|wmOiVyzoz_2T6=c`mKW8|s$%t(>jR1wm);!=I6Htnn$ub97qyvAZ+J)fwcBp-R&wR`6WHH=tpot^i#WJR_GDC0k<a~LCaHd#9P&w_)jLlx7G;s#0ybFh3=jQEXs<!sgt-_yyJ<TGFIMF{ODY(=SHDBo^a;TkQv3mT??h&UjKZU&`01QRDbUs~a_rwda}e~(x$+d!*6Z%!DFg5_Wi0a9O1e-Qgdi0FQ<i%!b?(*K&wE)_Nwd6NsAB!l}BOJqG4B={7t?#_`~P9(fKhjQOH;T8L~o7?0Hqdk%;bS_e5C{#;=Oj7cFmE<XyD5;DIB1X%jYno*Arasl)2Y!sN6wf^wA`Ka=*Fb_GHCZosNXwK)9+6F?%=D7ThDQ5NXmpq{+0G<dna9ON+o6A{JMzz+-%;Q&)M|)RfL4)T>Uqs-*z1|!rMq(CYqu4H81_;P1w12-G4zlEy!r=J30Va0NPvjw;0_Jd9X^I(C;V|W)KMF8Gtt;QbodwxV#x6RQ9B~Ox6u-deZ-qMcKVC?w@DpMo}r7%^eJC(Yuc`72P2w1r?LAc_CYaU!aIzx1I3fG91G#)ZowQ61B%+;5y60_fnq_R(W{60>r!tM9ZON{H|Zl<H8@VIHnl-QN{?(CPrUr=%llriA7+>`t3UA^*C;s-jkpm4VcWFK6k;lZ@|Ja}ge7ricT@@aT(TxjDX(()W?cLmjehSN0Z)~Y(=h2AO<Nh^e!l(<-W0H)yWq{r1Q;MKD#QSe%$t5Z;EgUf9D!-pn;2*iq!AIhdM{t$9t0S?Haz?M?mAdaSJ5q#i_r9Cl-DLdo^u7Wp53=Ypqi~$;K|>dFQLyR2KV%v4m==j;76ncLbvYe&82Uf*uA3srI%F_HLQXq2J@K(DwJE++0G2@jO#Pyrvj4xgr-I`HV^+l5RXz89MWvCowRieH4|cSL{`oh^%EFFqcWJUMG^Ss`-=5TVNwt*eQA5Slpkmko@I|+*7S3Jkq(;DF((I|;@~43V`1Z}g!r7K{fwCpGfrO{{v*4GmCor09kQ^GaFwL7a)^FdBel!z!vk#=mnY(W><1)C)B1t~2IG21%abJ~O$7BLz1bjg^r>Wf(5e%hC?24J(%_JdI&jbYcL;xpV3&88VgkFgSLfZe)aQqpDH)cTx@{2gUNnE|4~SKFx*)M^RB8Je+kn(SpxJa3tujzOnKKf>8ZjUjjxEXk&^W2W3=^<GkQ|JZ!AC`!6m=ih`oh2vB-*1@C<*4V6hs1}AGnuVWJ6;9W?bRKIq_Qf)t3g@WNR@MVh;Ow$Z9hE>a{j>n7XIDi=`<F(RHrXLZe(O$rXBKtA>9G0cqSyFrw<*iC)ozE4yPuG}JG5BF?$7P(<}1?s8(FQrjugK)MLV!!5gv1}1l#JoapD5atsl8pD3x!lGbEJgvKR!qX!lP`zLW8^FDPTcWo7T6z=phok2(IFo{`ykZ@9tG3bGWkzxO2+hCv!CAIo{1E92vy%Z!;%<0LB5^qScUAM{X)~zm+LRF?KOv<xjOegeUKiMCg{q7-oMaNoM;WFU@mpSAzu-jSJ!34`-Q<j#T4Lk8Kd0;R*I9}F>SDx)2!@OZn}0*??;jHD5_|}v%xZ6%Wy-ClgU)>e>EgoIG@XgTSq(m_xhK<(B++n(`vj0Wckb}d@Q`r{towTQ@iv3OAw0bK4(8WEf-{C;Sa0oRW60luOGp3#&{HCa1(@~fz>pSHQlUncrm(QmVphpYlBcKrG~JEVJ#W%DEj*2%!DC-moE79+3VuB*`S83t-7V-4^ml%3pXf$RGQ-myedAYsx89-!O7V#j*UXi-xDhx~v?xZzrmE1jF?0f2LDePJbDJtIdmY4-_V_GOE$E?!%3Y`Gr5Ha#i=<}ghAd3$DJ->_JpyhC`dIQ;-pWyq)gywHj)bz}_lF(WS}GhCDpr2(00fQ~X1ud%9KE@h79F6WV})>aqh~mOkYQG%_O;cChz?pgkcC6ggE)i-xSZ`AL1L5=jNOTZ0;J8vf(%ot9Ect4>{vCuB!ySNj&%1)n>asV+ShB@TD~yl&lS&)=c)vzJbT2MM$I%5%6?dor2$j0_5H&htoQj7D@bYMAz8mA$s9>V8w-1Q-}$Oi2lI;ke!ilsyu4z>cI=1onl7EPE+u!FI);uWaWW?@I^314qOGCfMwFF9Q4h_ElIHS*z5~mcGzr_v-@Pw=B-qgp)w9p9@VcwCXJd__@G<5A6nUN1n{$h`F9`V*G!u2VAl`obE=)KD2Sl~X75P*RX0=n4d(_l~s)CL}EaP?scBVwTFGBxIdz`fk;Fh9}A{6-Lwc;ECSS&S?8CcYQ4wVE8Bs~?RtXqIT%G|#+y;YP>Yr#u=woSYvWJ&u3s*siD0p*s^so)(7@2q{78}kBgu$9a$-n*Z<iH`9B!^-qhT)G4+_`YzqA$(^IT9xiz^q#5nY}In5;+YhC()8n|ekrL(vR?ajWKOCUcOALoKDrfv?dS&l2_Df8Aw6mKGn(QeEj<46;axD(2(lU2z_6clAsAjQx9myd$s+Vb+WSu8q)u98GY2Wr#StWzSYm1c-sLSWnnp+$IJps_=tS=cg;=Z9sxGshEqNQj-_9Jrw0>tjC@7v9Pv%K(q;o6`_$A<(Yo0u<ZSYk3KNIc_#ePPf#ReqLE?d<8v(B&c>_Auv2jy3(kDel|)0Tqg>!O{qt!D6#dHJe%F~ci6KfBf`jBFm}<(I{o?SLzXQN}|Sl|Zx|lZ~9deplZ8rQc&>(l9kP7M!Sn=*H+;hIa$=uA_Q*n%ZDV?jZRx=vUw=J-qm|^HUBf(hpW&GjiN8>;+nB{ntv}Sb3x7KoKc|>wf`!F4@gk&Js=XQf7p*>2susf0voxh1gkSiwRWZ&GpTFfYD#Ys{)iVNXHzG`rkjyLU>Vv3&oSg#aZE7{r??NT&}SS+s58xgA?qjhxGRN_G4tJo(0|h)<e)s=~oA31qWVjG(pW}+eo)@o)!_gi_RY6Zn13D7ZD(93UCBt!w0FU$9rTD6a>O<1@<n)?r&@RVq$NjvXX@ZF916oLRtz@2HAZERNZ-<`ad2Jbw1(j${dXzs&v|<Zj=e=P)gOkP!`RBkv8f0(X>C~qNTVNzN|`u@(Q=?#bDH@UtKsAvG>Tj&hT466*ViJthBE#qTo-oJ2%vw{z86y#77_=J=d{Lf%k4o+`N5S^O_<yw95?V5?Bqzyg$m?P@1RVAHW5|28T(qduiyb+nbWA`)J&mlPId?OUil;tgupYY!3wKf3d}$9}Lfyq`z5DgrW-fb#~M?b4+_lLX>|>)kxm=_*tk#?bv=wmy)4?0X=nb0Ck5A$t^)uB8RS8wgX$LDSjF385ak16`l1=k^*-=J=nhi=|m15)dtQ3{!%jv0LQJcp9Eat1*(e+lJ85XhG&qsR*$dq3%9i40iIC6wcteUj4cRk2Wy%Hzsv|4LV0Dw99N2)e-tZ@+YsFAOXjl#Ix#}T=CbF7_N}}Tu_>Pjk#gcSEL!YHlTB>$O}WZWGq*;1u;oJ+(le&ddQp0Nk=+}AAy*9Jp0L7qA?HNE&jkaG%o^S!He({!qgOshfqu$|KONC%9|U_oWF3e%@RWl@G>!l0;5b{$@4!y}U*3`1PXh2>pB8X~WCWQzoYUZ6Nw!&A18BC6dk-j>TV!R+a(ZpipfjrX4a<wEOb>msfhz*_)e%#Evzy-1;aBpVx1v<RhT$J!y65%;-fR0+bPNzz#9n$S(0y8nd$-d?)@BhG)x_}a^~ZrrpAh}JLtm2by$A-G2^UxkNomZ6O628Q7~ugL-b7bIL7~YJ4(9NYa@quW322!HY4z>O9W(<Et!?Jxhq10XQ16@;a4Fn5E+A&3glZqTQ*zxQpi#@)&*;mY{4>suV9lOtl-LiZU-WaW?LcY30HFj1mTnd&%;DzNKG;}ciPX)rO0PJJ&TVlk&=H(&BLCfw6F}6<6jpWz=Ar?NCH<E*UT_zouA)OSo0Jd=5m+qZsdtvceL{lL#x=f{K7_c;yw5C+qG;tbLNb+M`EeNI^U_B9`)LTazA4E6NjX_{4ql*p-lR9?V}Mo*_S^9}3tSp_ZX~uzLXK(?v6;;nwj!q3f>VAf7C?x%MIbxAx7$_IyFtN+maAXPHMJb!e2F<V0K39n2N%h-x2_&<Dh5YuquLME1SpUCY(n%usFmh43V5c2jSB+oCcBftW*=+fZMejk5FhNsLx8_Z(QDb&ICK~|nw;1Az&!bjGq|vecgfPut#@n42`h8S8Q9i-4(LD~*42o+m0AP2yE6-<`Tz8#HHM1?4~#s>smuw|MW()CHHPm*#jY>tFFgereT;CZXJ^5<7!04W^E0Cu1^yC3fh6?XD(LBt_YdouYVGla8SND_j-Wd(Ol({h$l;;vBDOppO*AOcij;r-R2~Q8R=<?M7tK9&!+5q^Fm$jJaOB|dJzzkyHDkQbaU2I`f@4ykV?Dz*|KT*WI)k9!xq%gse5zdqEU=z)U`3@vv^CX5{%HOyCTQh-;H<jq<|V+S|D~pmZ35nG$7+_2yB;?8<|!CTX)#iUe$|FE1qdtxm^FpxAENx}dP5S>E{PWNhpA%WJ}17I!Hh-36B@pdhED)cFx5Gkef0E7MCf@oACur@9I@gUS;N9Lt(h39yhY^`XaT=5v(5o}BKR`15{3hm&cIlH<Oc!O#oa5>xnawiO28P+My(8ex$_&6f}-o#fBPv(Mt-tWQGU|A=gHurgEAXjXrve4RS-PXW<V5(Cg_)mguuk_&e&j8b>sG7+sf*Z*5H_lk4l?#k|&J$Og(zkSPS_Q+e#bKFEdFvBIYJ0#J=A=*ZR#bNu11vy(zYbIJ47n%b;+P3B5uO2UU6W@z)Q3r@PkD1D0M|Y#EbW0_<)Gd8Cr*+R_8sG`1pD*#%K`Py!KILt^|STnSt#;x@Ls_zC^e<+Y}Tf?j)WkgW4?zRobJ5Ax1FZ(d6#zdROEFhanG8~@-0SvMuW@80q(kszEG=%D%wZ80qQcHOwI8)vP<vxDa-{e_2co0s&L;>q~{-AG7(;qXoOk9~h}T;%Kf%h_sdEITl50s2WX|ErL17}xz@kQ3(!8~h7-37cDUM9GJz=-|QL4YKN)m}x@LVH7tNsmhFaRU$VI++<yW+)RhzANF!S1VGWCauBpv?^FmlkIF+XUYl~@(7o(YSe1ht_-AK$ib3~^?I&YhfbmNnSZB4xI|m8BuC<^ERB1=>h%|vI)R_FE!HHVtg*3>3l&E^{4Esj(LK7{pAxg7pIF#CLyuv*(n%o3Sy}0t|zI&lCka{Y`pjJn<EX@8|u)4J*Z8x$BncEM;5(@;|SpPCHnV$MB;G$Nn{1Sv_Ah6=VtPuShAlvbGIfu;2$CEE1o214Md*u03>G3loPF=#ag^a6URgD^ZNwLk>d{k_I@f_7F2wmg0_x2|}Og#yf<OQ5T`K6%Ze5=-!MhnNCL$iwx{q{zK!&FXQUMdlloP@Cq=^<O{vdEg7QF~>SKq8cU3Sp0<=wwM2vv`@xP9sxQR`55d$Ds(P+eO&t__~vT%^s=i-=UUz*JR@Ny0;a@=b;1+p;t>V1Vse_9)n;d1pg3#&*VsK_HDSWxs}Lg^PU^62qGWi-<EKyMZ(rJqcKHw)DhXp@Qw>cXi=j3J1_^^y#9xkB=~nEhEmU0tE%HNGUivX^@+S{C%14`oE53fVov%PNshdgx~gqCpZO3siee#|SNwVi94`>m<^Y^H4&W?*b>cS7r%G|L#AK5oB;E|*gf^(=Qmb6a{v?EZx5yI|WSskrRag3c3p*4iL6$`fahZCHLK59kD;CDs7R1;`s3T$buCdY=ce^M+72<|9%<5HFW&4*E?EOgnGjOB<%GC}<2;ETeC0Y}T`x+9|g0rFIkH<3MVpR#B61+u@h32}C3}fOFG(BUPB#K%Z9EU3$b&}$h3i~&t+tF86869PaX|5w;TSPM1i?Y9Fb!K338bS43m2iKwLq+uZeF<w6vCe4*Zo?Fs0HKPqZ}`W63Y?thY34Km#6=n;I#`8s!i|eYF4ecmjtSi6(GHtpcUVV;_24|LCozXd>ZgHYXH`c-4XOr=(KjQpZ8HE=F@q4!%azxSX>@z>;VQbl)vdFk+gsWZ0+n0ijCGswl8FNGc*Y|TxxJUfP~DzPcu=>uDAphZ;P!9?<&x|%-01c~qi(N3;H3PQhBkVO+7W)O`1>Q=OR~i3kyg)o{=mJ6&)#0E1nx~?6K)JDxJkbrG;9FZ604xoxT|kaag;iY0j_;xqM^)T@&dU(b@P-vNCLWDaZ9XOUn^B7xgaQ<DIgzVsSol^3HZ*1GDH_nt?q5ZMDa?eumBa2jpj+x59*3?_TD;3Rh8MQ1}<q1r4_kp)Aw6n10k>cp=JBB0kcX%-8Lw`6V2CWe1p?LhmX?uQ{w_%i3K64HIUM7E{4Zz+p@2ltFZ8uElyZ@21c7op{G)Vi7+<-s*t-#O6#Q|)v}nLpYu+nf=ma)OvS|)oJqol2$4!8%p`A=0)X?NQK6Q><C`vEt0m^UtCw;Xn8S(`e3wRnm>Ji$YVid2!H%2&NR96j^nejuF=(frO9Rxc!<l33D316<)#XSy%f_~}ddSF@1nd;FmG(~+$ySydq!~eE6bouiYWaEB7LHe~<o(8{NP45FK+{?&AEH90J_<`<uIQHiY>GHwLHEbV{1i)9a<If>-vi+3iCKub(kl1F!32kKz=>H<EJSKOUIzLRi5{-F^U0+{y|^u^_Y2BO$^+_q({<mYnhViSjC*~&Bden0b@KlO6s;|Xy>oBijIMtoIW-l>U68jo$QFh%>o`K#vGMeh>Aa_Om~IenFN7ZPwymT9N!C?^U<V6qK=1MH?~JA;1J&r}$}R{eoRV<NJ;&v}`Fz6i|C@!$yZWj9BRiq?(H=k~KZS5<ED6Ufi;Uwo-04km4m1C`{~?5%Wf2EP=HMM7rY@P-i3oXt-ihWwc#4LeW*iZ6xko^pvbj{H0T0^>U=2rKe`|npiVXoPB^QTMFA^eAtK+SLFrEu3+5kRL8F|Y1A|b<VD{q*Z9&zeGHVcuZuAod-yU6kIKgHeZjpQsC0xbT^syQ6r-(#}OOh+sY=G|frNfRK8J2dpK_1r5Lw9#+GCcbXsQu_R&2S!<tKMH2>#+`DqzfRFJ!EZ|PrG`LS-p{hEfAI<*@Ndb1D&OM}=fh-xbXY5ttWo^a3UtMwsOj<uuu+r`OQD5D)2IL>h5}~>5f-zIMSx5x&J<7l`5B$an%4*)RVEzq>$4(l>t%PG?2cZIw)o-C*lM!!fdPi3jnF3l4OlGAFfE$_3ofd4w)2u++LZzX{w}49p;a@i`tH9)vT<MFn)wKN@L-3&uArxcg!D0gkpf@O?eUs0&C*Kz2M^n0;PpHlqKg1RGpsx+tu;b758(w6)!-S<l32oG<Wcy+2U+VOKO%MB{KL2+-gC&XUQV}LvqqM4OSNXE)iE||TFWhRB)8MPbb!omDp!Z=zdNSk5C(rm#J;*waqV+$&9FD1JlE1o&ZPa70~TYhUQ7Q*NlgH+2VL%jrfox|C=QlBukg-ppsHZ#sOgUcfwI%6aS~#Iu*7KPWTfIrUsIyQs+se)Hl|C09$dmJ6EGTpVwg{F)gOcjG^^aXhT3P*-4F6!8cU<sXU>uYjv8b*;l9Zl3r1z3^75Q`=i_Q4iTS-V|Cf!WcQnD&wES#Q0{}HluYG+H2SLZP!X6DCjQbBpDh4^X+!dJLz~ZSb6iZ_RY0of2@u5}CCJ~o<tx;ejX*Ln6N{`@Y*U#+Chdhyk*Lf7uYalhR!Q}po!j?Idxz+s|wU@&snt>229?GT4x>LMv9$QE61rdZ4`SCg1&EEQ9UjXK1ZbnHuIzTy8>OKgs6j~cU)}se04RAiXD={oYqc8+D*mvEl0PScTt@v~!oN=DmK0a0XK%jST0*if*oIekGHd_H(mWSe%=pOI3ohl0M<=cPi(0CNpc5a|+USieyMzFFZ%b?uz_Lv(38FGa{#aTh%6R+if*Ijy9hLz~gX|I6pMKj5@%_V}}hZl^z9u)rT!8f$ma=8!l{cp`>mYn11@jO+5VTzao7EEz0jr3)+A-zmJCZEMdBCTALkMQ1a>(Qc*Ea}1bTiEmx7vv_TEjymY4vlaq1gbp7=zF!04RMgp=`-f^Lvtj}7l}*ZMb`UKO!9w<A{@p`GXCkXfm$0(Lhc}-^sQZVQ=-ZpxV+W()(1F5%{B=Yo1kk;BDAHKPE=U$&8NF}kV4yYXqr*;z@Y^KkTwS9kv&M~;$84y=%+*q{-^E&9bpx?RMCM*dNp398UMmug5_SVr6~|GK0=^K$FomDn<oh}-tsR}g=R1Eb(751`YwQ>4zZ?=zcZT8p+FHEdeB*(|71+Zk%954e-)4q!M*@Jv~bZ-cZ^+kjIt>=Uom}KqaFm(U<c!&Z`PwxgN#(g9iX`+@>mA0Wp>O28o(afkrjp~c;Uop*8!xyZ1>QD6==x8^7nvL?X$@ZqCSaAe5)a#9xX|fL^uSE0*RXQ1$p$)zoh4nB`^$EoeuZ-G%LTUlOoygD?Q{H*0RztUC*|;tkNhc0DejspofwZPVOUz5y00n`!)4eM}9USCEgaiLkewzkcD=AQpo$6ytRwd<Q?7x956h~*5)<-L7TlB`qY1M&}ntp{v(Ox2DJ-krLC$^*UuWg%r?4B>MV!PV49pD0(|Yt39>jpP&%<;Yk<NVERda~RT4Su=}CMY`c(3r*w`|kydW)SGQrgD5j0tL-nLIn>fwDv5j|}fpZuB16OY5*1HiBbt)j0?foKKMV*|R5f1k`BPWGJbwxAXHjUU>QxyL!)#m~y@dc+*@(Zs3~ZcDM)3wtc<vLmiSEcjPOIhBp#1+#wW9dS<Z1CegCi|m%5&Ug%-Z@QP<3IiJPR5`~uww_aECzeDXIqZ-__Bpts;LaD^0s^uv?w{aHa`a;<lt79(sh6A!nq?E_lL@o|8Kf90OQdvc^CDA>#>y%T$<e(*2WC@Za(m<g#2;=%iZoJ7exJzgR781?QSJIH|53?`Mh}sj{V2a^FY@--JJBbZkb*N#j^joeHN)TlPk(>%9>ee%KD7Mgu9q56*KfmMgvUj*f)&9gjB;TSAb82iytC0Br0(o*`UvCCRZy)uotSk;#HjV(%%}1xr)Nx@xeMu`lKS|6p@lCXFB0oSAzij+pFabF1M2ra6HY)K-yq<&ed2BvW$YGy#R!*^yIYc^e8v4e9Cr<X3+z_F?y{DoQFh#P3|a%@9ypRxTl_1aCrR~1a=nta#=6H^8SBi~O3l}RWM+IaiVMSM4r5G_fGNYy8*4Awel4xFT0?mptF0<3izUhPCk7BPknL2+w+LG_Nj;wtHT>ZgM|UaqG4xWykY)~*WzM9F!uE*Xug8W0^wX2uOY}(Alq0i>a_$58hTKsYgFjxG3p;m$;!E&d_CFZ7ibEz7r5nsGxKY*C77vZWGycrh;3hKfFs!>{D#C@@Rk?+_7iq0icyh%eQCG~v<`VmLOu@<NAx?|^UCwoJqyEUwy{t^WoNMu(7Lr{>gz5Qg-<3kv3ht7VcbNy6ewki~&}9ynpYJ0*vCc*LA2h^S5foEIP^@y%zt}a#HeoY<5|3YM`3Fw_yl{)!ZUygB<FiEcQ6*AkaQw`0p$YeJQQie6{oBP021x!zkB_op$KN#WD_u(5g)35+;Ux}d9v}>-osjgf!U35gb%8S)bnF8=I?Eeo6VmK)RpYxKX74B^Je&%ilW%;>B8?je3)dEw>#brFb!#{hjO#epkQS<TN!8(yT1?{eCcVpZLX23|bK^aQ-mQ`p6KUj7M?KT$TLWSFyaYL)8h=CT&Vq}kxceDZd6fkvq+|D^6;z|9`*eQ^^hN5%OFP}q=xcL<`-<R<RxOw{BZ2XwDjPteT`D>c!{Xm-@kxaMb>lHS*B=yFtfw9@<RFqO0CGM5+Cworf`m1C7-Y`Kp-rRl@$bm*%sZR>*N!z(4}9adsLK@D@22Q27by=5y<gNXZSjaAvXDs{LLJ&)fhrP0w&mJ>Pv2H;>FFyxr@rvZ1Jkgg6o@H?II{vV9F~uQ8t^KY4T=rToY)7KT>j!ZsutteE+gBla`)hZE{tHuum9aO7CQG^N=MW};-W-Aad9)?6`_WdgOIybP~R*rxg`E@Q$oXy)<L&pprGDT_o!^ic0<-iO$W{yji1N#EC0C3`aNri2DiI!Sdgj6Y%rei0=^_!v1FE_6aou%R|55;@Z>Q*T0FMqMi!(iHpVRR{bd1pbTsrG7H0`IY$wWD6qzWf#RhWM1o_l#897EWp7lKrot3iM@f=@x)E5~o$WGlp+f126V3JoEi6g;Z2ds7^sh^(ol~$Y!@pg1#9)Wn!on{i$thwlbD9~Sw%w#YBk*Zb3uqdV0oUv_*4`3Oc;R&Qr`2&tg^KVDbq>u<e1Hb*Xaf^;!`bfK@l7cNEzZf4ve%{m#jb1xL0F7V-4d?X_w&k$H)Wn{kj;Hb|Vo$eIQdUZ<J4Q$r>VGPuIx7MDzDRBx-Br1}4MrZ3BY{*v4Kj_V-?%9(gu^X@>d)64IM00@8MrKuQo;&N3b(+E4fi;SN(ag8bRNi`W+DW*n*E?j9LcZG$B%x}VvU$#n+j$LZUTL<77;NBjAD`Ze3q#zCV(YHdJh^F0~3_M&1i3hM7tG;yRwb0A}u;nZax>R73eY<8yd-5A1GI}C{$lBV{$6h=>sueHH%gJAphNJUFAqXNUY?O9eEe5D0tg)49ujSr|h-EI$|cE4!hbaFXzm-$o=Jv!{wJb?y>0d)tJ=Lqf&=97gx|-51L7QT%=}MwqHB(QVryc{E^;gYTVOEdaUjgTRtN`G=i#!>A+=^0Z+sQ6IKHkHcwy)_5W=-x267ngXc~JXkFMz(<L~{|D~d1uV)?uLmIXF$U|-iqGGAMZkoL>@Upr4#~y?(K=D5MDD)}GE7$2kMLu-n|6&(5n1dqEOv)wsLe@F6&pO|_xv=+y-Q;EHgHJs`>#lu1|79OPDmucYz|cfL!T6oEn~>F4$MV%1*NgDvn3hv|`eRmDmJsL4$7x!_kTp(D1>0+-i^>5uA&|PaVu^dxSZ>q-Sl)JEM}x;K1o3AK32+ZV0c!J1YXe*#0x)3mBTK*;wRrt9JX209q4`)V0o{M1aVhXSVH6OOakq>f^iXhNn<EN0C2ar!gmxv;<rlPvhn%ZrMpuRmssI(Nqc!$hC*|$ejsga8it3&vwZx@7zze}5_i;Y}Q5aJW2)KLC>XM~}c+V8~^MSH;Ho_Ya28^dl*0uNaL=}v&!M+G#DBH-JN7P`b7`gWG4~N6ilW|G{60PD%rRkwRMwsa$-xfp=4IhgcX(X`ljc1sUY7njOkf5gS+bhv@%9F+3RZ8w&yAug|h`Euf1O*QCkbckflAT_Mpu1;LmZz53nwu+cuhorJUN>fX95V9}kb?THMG|PaTmcvX8X)`@+8VAWaTmRN=Pg>7$m@Z~izo*5=aMN-^f6}X?WEfcsX#s{QQTQ9X_(i{s>4QGKT@jv1}n=VYA6%WNW}<3PY^ULr{ghW?BD?CM&>0QE?GyUJFwrpYml6V{?*D}AW3$u>iKZnYrO@L!X7Wgbl|zs1#1~wt?v-aL(D83^okObLAe$Sj-Csnwfp6vm10)h>6wp>5!%D@`)Sem5A&d2F%JSQrEOidGUD$-Q4dJUVp8mLzvon?aaORk9gz`5#JV`EmY9xY`({q@K0UIE6eiD-xH)({1gpQX*q3R=x-K#>If8oAC@{Efm+FpgNDQpu)S|_rHblUWzuNIgfOC|NK&Yaxht8?Cf)*!%$c>&7NTK9uGzbH9(P=`+92&pZP+Ju0AZO91vE&dLofu?+eoJ;Cf4zIJ2@ZR%7l9PbcBxmAYrcD#Pr*jnvm8wW0XI(F(Vz!g-&}2Nzs-YjkyQ~Jo)ncG;uW0@ecs&sfgmaVT+16}_54<s5r?Y)%Pt8h#WaVAwN?q%)t5^GSqa9Oxg`2-u`g17PU)AUgx^=Gq2ie?omZ2~cFfqVF-!=pg^WqPatWzVJ)>FgXap|_%d5j6cJ&_5R3#Y_2U537Fx93N#|MrgVy7|0FLJ?$KaB#%t?6sPKSJl9h|J>A`JogXLj$dW{hYBS(0XjtDGdA2BcdI`quE0_N#{ldE1W%Qjb%6zOi*zD87$lXQ~ibD+(Sj1*;G=j%-Ig}W;kwB8-)=$h<NvgS<z!}8}Mfi1Eq}t%<kgqtWLyaWdvL;#+kBbFm|o(*-&kGERs7d)x%Xz(T$Q!t0bkB2)8(q+kr&Q<aL+SV}=X@X{S|I4oQF<sO^dSa|9@ht}@(Iye0y_fPob|4)nT}yyx-%JIpnpa1x}`d?7%Et2eF`{$;s0p|HIw_MYYB<~~$Fm@~a0APRYAuIZF;%d$&IHbx0tq4FRWC>XY(?Ae+LR#j_Yb{{?asq;N*;b9-W6DSf-7EVx{(rDl%9^w1qVK>f;`dLLhp0fcP4hS1Npv_uyWqi8NhvU>nKul_)M^>KaeXtiPiQVA`-c1c{o;&q9$lJ#Rv$<MF2^N=^Cv}Ch$50B;O@Eq6^+p?DyEmcv2sk&6CZ|fQX_(4=;lh;uS{_*!bb<<Z!pcd`G=!xtK@FWG>8N<=B$}yR&VP))bz)+pUK)VTRbC@B=T{QlmTR2~lGCG*+-p;t2*il9PV-N3#&gvmQ;tFCjC#HC&*Kaodq2_os$qAx-!B{y9rqR3RF;=`P}2SjLDk#_#ofS0Pf1_aoj3#6k*s98E9Ty+BvbP~VCDe+i)C<vFsh&m==q}8x)eotrFUKrX8`iF*mSYJCNb%q;FMiVvTl(DD4@gU59GgcF~|_1YGOr%m&3%+sNG*yAAQoOZqdQpP>8HxFFKc}SY;D=ZJBI8kw@h;=aEB$!YBSnS#}`M3-N2%j9-=jf83Ub4zhaB-~``98!Yp}8z~HvPNnnEcr_1CLs7)4;P67cp<0~zhmX?T%@#>-g(Nf~AFQV($H(c1ath&}iAe{VI_Zk1{Ib7fo8AFQ+(2LkG!evVwTbX>MqQpJzEUmp3p_OK<wP;H*0r*5_CEp+v-na1<uc;Y%FiMo5w#&Y<k?c`!b)R`hT|e|REwbYDIv4@_c`d-%Z#mw>{0fVe00}Nf-nI`rxrzBbY@CD{3e~}Bn6PE;8;Bk^}6o^5%bbn^o+l3M5n^g^VVP5+;l!l)8q-~#qr&?dm_=XXf7Y#|Ap06Qt?Jwo@&L%#_h}Z7Ye%b(+y;Q5_}|$-S|LQ<sYTVwW~H7zt0-Jx$+*Yhc_SevXJd&WAByNM4qvUDtO-TPv6AnVZ7CL3xm<<<r@wGf|ZaaUk#a~#0()`+Nout$zEv^CE<tlo+IL>4|gu0;~(uu5#y_NhhjQL{G5QGWr1)zOkVOKZvvqA8*%zN9PtwGVG_=JRqg{6=Mz?AR5)d0^5(bx_A&oH&SD`el7{m9IGNH8sRXWwi_4@uNSrt)^7dRBDG+d_QH-Uhb0#noX?C!t^G}2R;4~O{=Rz2=VJ)?Onmvdl)u4S)8yt6X7t~QZ!7~a&0m#vra3AYo!8dAj9XQEPCB8u|Wl<6^T};v<4Wg<zs3a`!&zQ4<e(nXKS2Tw9mV$|T;xpL4lZ#lr8RTKczT#WPV}~o4>iK+F{CGFLrI}x1rXeCHk{t-KVC^{9IgF`jMnW#NDELsn*<0NYXS=$vsPijI38NlNq!_hty;xqCwJQr2<MM@j%G3vE`5^U7v1Jt}%cSIEuy8w3cjIljFt(pV0P(SjbuY=VQYuVmlm!kOp{pH-HDTf9l+-A>hq4|GjG5e>AC?Y2G-mR}8LimHMWI8a@gw~eM+Jtw+9a|k#WU0usJ}h8#yU#agtTRgtrHepAC|uko)qmz1#@WuAF@@q$r=ca<gWM#S5cI=iS+pB%cTuFyJx!}6k9s2DhZWZUKdZA+BE_}@FjX{NgXeu`(D<SmOW2YX}j*N#6yK0(BYF12_~YM_wNV2$69FT^8-ax1D~u6H|G)4eOO7C9=NvRjKjVOmP=QBP97GYQp9KLw*Bs7hGMx%R%?M9vtxcy4yr>l;k1G{f<2Xf<-bC@bGXJn7pQsX@Rj|LkA0r0NUk%T&m9#y;J?^>rfQUi%@2rA1mVlzW?myonRAR@k0+CR%vQg5c{^H~w_FH^9cD2b{fI=6Flk9Vq}$Lt?=L)R$?*a^!)dc~2{(ioI@A<~Ap2ezQ#qg#<eJzOIP-T*bb^*0*&DGa#Cth@ApXB(HCnPV{<fUuxnfRWv9&FwC%ICgM8P-iW%7~TZ{o?_j{&WMY$dJ$(>mWc$LBa{^-5cVdau;60XnJk!XDIM3=Nc&Fl^Q{SLb^qXri?2XcNc`o{TDG0DH=-DSitR;z^G(=jGpxX~Mq}Zvm9#1tMg~jmp#RGrx~EN&BB>^qB0i6uHzBQPKqmT+UsI;dF<cYvJ>9m2v!SY&<8ObNd=g{{U=MmmJau+K#pS=0<)7MA4(H7eOZ=OuonULc8?VLWwhFGlZr?{F*WW1;i74jk>?0<8JtLVR<7Iam_wzWv3ZAc3Ffvuxk&6VW}@{;(;!6(%2@)$-A#!$+Xox(J5zJvI4&cAq-5hKg|F2aIX{#`^pl!>BQVlW42~iMXb(f39Ft!PJsJJDQt(MpAtr%jG6-N@KX#8Li5HQFA0dm$!Aype~5(Ok=}EZ&hT>AKhYuga&TiA{;5i8;t|;~bDK`UPCbK<DVh9b#c^Ajh|;j>w5w0VUm^#lf@qv+^n!A~5gxL{g5c-RMFdv@iB#K`;UQcZbj6`K6Sw_s>(LQ$MsKzTKokrPE3pl$Bi)eR_^gbmPq8Jn-5m6~6<!R88xGJt0rfuoNroumwBLO;M+8=(iB-mcOH^(c{*0CDQvi?H4XBB5D6raAmI<}ArL&Mp^|O%@5sv&P!shu~u?xP%oL%}P4Ha9l(A_a<AEU-LJO)L+pywb499Ml|r8!*5R*Ie`ES^E4<$Pjh(+a~jU~)n5rEPIIV?b8U6O&Mfg(Kfgdn422P7>%Tw*JPTKo1Wdfn#Fsw7=|nm@P1B6?m|eJTpThA72U+K8`CG+8Xx_7}~k0eRsidLA}vmtfLu$_`6pCo_i?Gtd9_RI^I$*O`>b>hA+xJX-#f)%_T;qV@NF6{c4nus4?lpvMTli0u8k%M;ba4)U&r@vVmc&G4E#Ly;}~+XzvfBF<Rj<Hz^1Qh-sKRY5pwYGJrd{|Hw8w13v`Mt92d?<~7cRL-pe;R)KdDW84_p7&naIHya?smT^;HIZmWU<&2x^m|<BX#xav?&oh}4fJ)Hs>Cc6nY;<rcCbB(2+I~3B(I9Q1#5~z3FZHyz`4`KT$~zV`dcvQ`?Kg(sco_b>O;_3@3e%9%4F2705~H#_D*zMmqMro?I1u2WAMh}KAkTthGjWD4G;%=s(P5U?CQc*)3x{x<0MC`V35m=Y<%PtjJr8_xRjmL%)Urnv;vjTc!D?J<x}%>c7v2%cis%6yG>bs(mlxBL6{={RR;Y4*M01;NM~yg*)i^sFL}vBrhzxb<Y{)*u%H8PRayKTmpkhK0D?r%eGBARM%c22LcdDE`v<@a-&}_uI32X5U1|~Uih|O^264V3KaU&K+0`&KZ$f9iu(ylM%PKDVcK8a?W23s;ORtbde*6ovq*+cJb+e-{2%qS6qJxFaEvrBhQGTh04`x?cCoU2g-xZg?kQA4s@+`Ag!XZu62FTV((sl$Pi?o#B!r&Y=&|Ftktc`?6j?2QxuM21PHJ7$~Fz)5(gStY*{nH*9UHVrJ)*lBhz45Eb%fcR1M@KzL}7(3~t{N6`fSB7z?_+N%QNaZ4Y0#tO)MKbUFl*zw^Kl@eOJff1XSf*cZh-;f>i$Y9RS-kaZVk}U_DT7+czRH=lBIX_nnfV9(05_ztjkrmZ^v*2)6gg-TMZjD5(dwzkveJNB+bWa$;sH?z!<uB)3+@^(kEWdc;lY6sPi;q2-%2Y678G{)C+b3oO>G05JOS3PpEU3qb<Dut8E#f=dP$C3U$zmF1gN$=D{6OyX9~U!U~GY`r}maoN-2|4>~DIuBo2#aavGNakpPPT*p9f8J|K6;l{Yi`H<P4I!^4HOvk71YefgPEna^ex1>;X25o_l23`4oC*c$ET<x;A#<UB0e?Uav%3+wATH-^>U`KkSBlypRTsFRuUq14i3d}B;SOFWs<kIlw#eh$OY$#D3xlOiVzDC6eNr>vGMnMM-XbR1V{p-h+O?$LBHQzWk50^8u%l{bCl=MvsxA(RJnJHD4@0wVQ#BU`Xmt5DO{4?a=MYfsBDuC?w8UjMyisvOogdmg^nPdcVgsxye&*Fih_%uB)Q81#n~98_4C42T3MQ~ZjSIAT<YzY10ULo``7+IRcPu>9_{U&$OA&w<*_mZyy^+YiM-_-C|!_{X-ggbQ<=V1$@v8Q>}p@g1_!ZcZd?nk=7}c4WIYdRN~XM|IvI*7lOr*2r6Fx$gQ^TbyzBSnmI=@6}+t;_{PX|C_tnOl!5do#!C`d|zsDN+f(il9HV+YwfgJ7m2QB8}83CJEpn2I(r^2kQcr0@}xucOy?-X+3LsHsIHx%^@14FeQO6t(M}r4-#_aqZO%^NU810%`NxdU*S9D46vn9Pe&_+O5t8XzrF4uK5gM%!hJ}Zh!srs0j)*I3^D5(JAQ*@%fq@EfL=j&KwBl<=ht01f-ungDC9CyReI4?zA07}43=R_?9^kEB{{Q>^hE?D8FLe=d9DU^C1HW_yX(lM3^yZB~;I%q%0`-$o0$@@*DYh084VK!mq*Uh}WB(rEzOP@)n%)%C$KU6-c*+5fC#a;GW;KEWb07#XI6y2YlT1b<$`&z-n-A0gOI3=M<b|La%QX%e1`Ys>2mk<(00IEF2v5l&cZrY8vDouEztNrt?{|I0!rmN}@LOsq5h=|QjyzEkz=|7KdI;t?kx5*GJjq3m(pDa+#`D#YX%+;ePr<mgrC)9&p=Re7ehSwYxWJQ_RjwHX^h?cuzBCCH1vbvZ>lm9y2^LC|<~u^c4BMObxmcbkskKBs-suAH&;{zJp#CNZ)OqIi@4p0i9`mNkp<n80V{%jgY>eAQ#veIs%hiju@OyAc9Ij)NxN#Ql+PD*>L{bCAJt{Y5Yn$+Vswa8g+ge~;)D-DiPUSFNyKj`87zC7e=)f@xS)2k^C$vEFR^1rZum{^Qn;@n;{Cp_y5JTQhr24zlW?v4^>c9p-K+Z2LzGl)y{~1ZlGw+B6_DW)R^Q&bnIH8QH{D02%L{|mT2U@Ls8sZR3vQ1U9rjj5^b0i!$1?a$jTC)+1ymieU*G66g3{)4)pXrmYO%BKTm5M%V(5Iz(%ek*p?j#-gQ7o%L`R!Oz_RRDnDr8DFPmp;M(@Qn2Xl{iFSKBpr0sicH-p4i>9WZ2TueMc>f$bw`BWSttjtECs8V~@(qIc<G&;+N`4Z#vQ0kZ7oG-iUz>AP+O(QqR4qp7q}x7uJ_B@AV`#BBLfu+jPqyWP+fWHyH`ebBUOu}pkphiQnZE@%~lKr=Y0;t&(fm0=A)pkiXkf0_cCrKF(rFvRe#lPF)#>T0wR&~+aUm#w9o>iwEv3Z<uuCinXJ>?!=<nBS#DNtguSb8~G9fPHI(I#J;V!HR@X9(diVWRJyO2>p^O-1R<m=t`&u$KZa3S#u|)?XfK<f5Q@upu#*n*TyB*%o5vxi#Ofe#1Wy83v&B21!V2m)H_iph5vCRHZqf%3oZ@7H8l-fZyv4*noPo*)>Rbl<4YdJDqVE=8cXIpNAbCeop@-LUsE?!#R39^izWASJa4HW9fAuU+{%f9@eD69>a0uUd1DOKQ3*@qGQXp)7UP&n8q*lTVfoIZCU!W*Q96^<B1>)`Wh`)|QB}+IY+~erYxl9scz{AJs>7xko*L~Io4O+AJ%R>efQFU~bI#CznEDGoARHD&s+&sztSmsKSios~v1s~QETmg$vUsvaa8vZ~k@G@+gP|2xj=i)rtQ$xrXhr^3IV?uNij~wCg6=suOjBba`+4>So=-i}Qa(@A9Y*CCCMN7BRv-w1VqOc;?FA0XLQ!^7!9+s6bvEj9LJQJ&&Qy%amJ`6mhCEd)2)PS5+eMJCu5}0iIy`9FB0zDr`(fKX1E#{V*Kiu687{@bGKlqv(_T*71{0IA^qV_bNJ>x^01#1@e<EYUj-8-=hh!KTP%+B&!;=M2adj*+UfVwAP<v#Z2phf^iX)^0WO!4wO?cW<t|)%$zw<RQvz6CAy9rt0n=Q=el8N-qRQOJ9FQOR@f|=79m0GjmSA)Kx7o^fBrBr|;O!m>^1UzPMORJ-n#M2LOM2DipE1ar5y&VEpz5Oy^RZ4rjPY4Did(hnWX#lYv3ib997OKzQnfOC|w;k1VpD%SV?JZ6l_3s;-lI=|wg;vs1Z2A?Ua`p)<Ie8VuGeOaq>xpFVIWJl(5_yxC2(kngU{H1_&vD(0FLCZ~zFFTR4BOQz!H~vpJwZQP{R<0m5yqk=70W^u^<pK`!$`p*F^T!#R}u98_k#-Vr?ivZQksBsrX%Ne<XW=b*YS-|AV$X!O8tXnEJxVbt~MK(Fid(h5C12pNRkQ(N!?*f9zMWGQb!S10gFL|2zoP$*hqw^a-_rgZcbbl=qS0k)k;TdJeEA|4KgE`LR$pfy?^u-h&I)XBjjHPYn*zjKn(cd%WI&$(M>ajb7C`PQ0}wScDq8nfx>0xA7jd0qH)~0Sk_c;f|oiJH#*2)V6RGjkOp5ZbtQY9wu>*1wT`p>S*mrW!pdV7yJFmk>>SjLXAX*W3vnp4IZdWWVvl1RQP5@lrtXf*`(f9~K@dMXaj<pP@P^{+fSx48orCJ1%@{<*N_I7Y3R^}7x9OFNa^o`X#LfckX}FO7F_?&Ye0k)o8*h}UY3-HR4KlSqgEmG!+!rs4Bi2X_26@W`qXs5my~c7-E!o~pJK0g}3mT0-QqE5WRgq7J=KbFN#N0n`%K<9Z+)dN-?o##QTxQ<_MdK_)gkc8+5@?%&E090f)WZGvD3rw);uKg@M^9QE`UsU4iIjVM!JWMj1F0z!;D^1=_-uKnlaEbM?!q)C?4clf?wks%1U4dmVnIY`&S|PacCDvu*~g1rmj&vl>9;#$^#Bb?nM$BDzRMohOl7NkFxYJ9;aYfn)Ym4)R&_d|4@-&4jdryMP}xaD0ikl_K`PF&u~b{jI#S4;cSk^u;H*`NK<*AZiH&f}$CXlE2^{E7Bg!jH(!kEUVAeIpZVHsENXM+8$-XU8#+8d}`mA#;IzEqxgn2XXmBGsoA>zu8bi^U86`1wEwrVwo-aY=<<C^?BiDM+g?e@_6e8pQ4r?HS-cyO=fshT50t67O?X*hzeQ17X3bS6~*b@Xg#wLk>}*7df1F{100^DJ2n$h8{nlP08J!qx^Ze?0K7DEqZokn;;)YXpEiF8uJ;#XP-ITI9F9;c_F;UI*hE;8|$+zQtb{IHE6W*AA{cF33FBH`(D($2&YdIA{UsPEAA=7b(jy17OXS%}nISNEPXq|1R|;eNO4ni~pl~Hy_T0L_S(N@&F3qZ&8b&Rfi<G2q9VTPRyiuL#D;$Fn7{uv#nx@{k*i|Bg8a-707aIH`L}jKhl7mGjH507I!e?G6oI3JWLw_wpx2eK$$R$@TJX+tpVzGf}kIJIJsX)<Z1D3YId;Q?2>^iy0Z>!rAYF+YsRA~<Vd6m!n6O;?5EU@bc+zC>pHn=VUU+S?^I1d^S<Lwef{uE@hJ$IK=qI<w1zOJnMpAAR)E-0dX}uo+fJiMb7Q9>iYM!5nT%gw_>jkxB$)H-4kBC{5=F(9o0dA4BH+|m#azX2Ae*W8nw!uCg)6LUkN+($31kpYqK&(N`Y*ifdDqxd!Zg$va)s?i2HEQj%)GVB-71LLe2lLm7&2w=O4WUfD)HpQq&5kxRTg`!ni0sMD(S%}18qZ>$kKqc3vuaD74TCfmMJFNIx;9IpCkbPY4iWv;8P+QlZc`P^#fpQLSW3fumtpQFG?u%zqrCC`br~z>?EE{mcQVGi?siBpIQ5)Z(KpPu=cFQRS7XKm#pPIJQC#NH9nJiJVlA%mZ=PgvbgUoaq5ZmvKxtq7_>7C5R}>t@xz?GF^sqc@EH#13_4~{NAywr4JXd#0WKyuUZQ*iQcoS@vo5F#AKA*4bG5q1<HvAEXsJGDBRIWH@p2=LDF|E{ktwChaQ0eegc+}c0?Es>H1hx~GRZ9}X00j)TIHy9+%yx5H!lGJY>5+U=eXZ&!l;!i9RWcU<5VBPfvF9R1Rx*fzAzJ_wjQdqq>$gDs^%b|n?D1b@U>i;%}VzNfZI%VsrVp<i?`v&Ys(ZQk=42!!AJWpR1G4igw7U|OKj3YS)`)8LRP>Jj!ofCUl|&hzYaHi`IMOa{2LCfL-|hCM6mn!(3XOEac7vHcX{1idnCDU=jPuS5c)>nEXKDAG|@~|H;>dA{y&T137`px-fx>&Gh=x$wTPI*IuA&D`LT5EKWtg;{L(?~_fnF)#C7=`sY)ev`eJ6WuJ-++g1uu>e=FE}10)iZh~6d2rXwEx)Q=Z^3Rw<^YX+fs+z)J^6dv)m!YzNWW#MxKkXbfPE<efh@~p(2q=ce44x}aCPFFH9v7Z65wnriuS%aS^jA#*SxYvU>cK&uxuy(b21r%{oh%I)J+D5oqjjehYt3AhOPPB%z+DVZz%-=x%Hi42sx+EN7gq;kAVCA4k_5J1buG}18|ALS)TVypeCc#=Ol8d20<uNZ>lYV$X^x}MQyx|x|Iq@?@cO%J~K=1t+dlUf6pHdqs$|U0muY)JZ9Ch?vt3PjrM7_sk94itonWc_ELbH+1HxI9eDxD;p5@w}fu^q8yRTNSXK}u=>1(u;EgiFJ|$WYC_$eHL#gm$zxA8SY@j4mjO6@!Zhi>rf`>Cra<mJFuPd~hzQbM2t3nYQ$}JsBosqm^tE7(xJb;c@;q`1uZXran=no#(N|u86kXK>5%yPUb8~Gcx)R^Cg2amPh&5238g-B6!W7(8?Q}>*Av}w-o&Mh=E2eRIt*1EJ*~AdY*BP1nh>f!qkD66)~z)^Q>wD>{%cewp<mDT-G(RQuj_x7vSfaf}{^_(X+9iUY-Y}5%;KrC@`t%adT%A3r^YFF3>wag|tFizYG6(V%`wokq_H;YGkDPHaT6FHEX)E2@HXJys-LvU}q&kO~BPK{&$Wc4`EYj@QYHiTJ`(U$;Ae@m~^6A?AeK{Bsj-wC&DHKFwuEI^ANXB=n;v8Yl*t|uKq%ecYsNNUkfzPSc08-evXKj0KJV^tcI7UE>Q7T$rAiR0cfA-vkyu>>+D)U=gID^WVIX3dsI)07RDoFG>!kmMb3^$JncgoOP8}YI4}o|lI5g+i5WOZER?^Uw^~<Ur5ngQ<U-PjBtXXOmdfF`xg+N^(d-J0#hnle<MY#|XD@c=s@bc`w}l8PVfg69^c+LzFY%6GCJ=lF-(*Cq#~Y0K3Z?Tuy&Bv)ceIH#Sl=w$fCzc6hm`p&`~%y#{87`tSn^aEp`d_)tTTFkRY@eVc2Cw0k6#<+e&Cu;5XXv@A+Mp7K^_$l#9z~6Y*rtMG%4rK0l5^i!xhH>p+t|wg4t4heTu70?Lfky8q@&q)}h$Md)j}fs?Ev>i204?h2M;T4f&Uo!-;hyuf&IKtM(GAG{z5;M-J;~>n&yEH;nwYUpa(#KGKWMGSUJ{G5rr?jiy!HM>jBHfeLny!nDHo@uZvG03aC-b>jGh&0%DQPV~!p#0*Q|jkN{tMaP_!&6`?BWk+@lN{kR*?v}cr$*&q$?Jp#(EIR1U2m)WD3+eZN^Fq`Co9Xc%D<u5Idv2=HAB@UKy)B*Fh>H1z6P_mle%1o8O037MV1Wd&ZecW&8_RuAeavAkApX@f!6aCOJ3x7_sDYnmj=c>EVHkPIhRF{d^~itJt5*%~?TRJt6x&S<h3J}L)eH{b{QW!U5D(|T(TLPCN3e~-NwuTwk5(9dwAv-ePh32enlq4r@!mVbb5R!P$~NW_$^#1jK)sni{v0qK`52U1w9dgwRRoc5ghK#cI(NG~&J-&30Ec0z8e`1RKZ%4{Am8T#1FWO9Ue*)L^?<pP1Yz@`mQHo@SEe8R?&3)Iz=64sc4vq=EJ4GRl&>FkWHG{1e(uV;nwZ62xffz`3PVP|kG6@1K=a6@n7)jR=C729{;0yQ`P7WIUrN&Vrm)o&l!1;J)|q4;h3321FuNchmxs0VM>7nGoL1(IH5Ud*w*?l)w8Hj(bS*-YXrk*47RlPjyPX}~{<4pv+I4&SxiRRb1k^JXhDs!hxHnDjTx68fV$JDtf}$Sd7?8IY6<NtpsD4j(yW!(BXWtgpkvN@X0bs1~j(K)P=kVrm5EZ<vxY*xHS>vXp{McznGeJ{6PmNvsAQ%`u7~QNc)O@>_(R0nxjY~;ilqZrPBRPMn*N(<g>B`Gs(GzKlRd}vsw~7$Rjl@o}N+7UYVd^K^ZO~Q#oQz08I5Ry|KmN@wNS{m8PuL}Vb~>5eO!YQq#gUt^Z|rbfF@l;P<g<bjP+a0-Os{!hCw3!pfgACdg<9n$D=fdQ$q^Pr<OpsI-L%!VCML~M$W2zBqrvQkO8n7RDh&6z%AJO;5y^EDYJ&a;aEeG#NN-53yKWEf%q-<YKGaZ<GOo`Xowe^u;wQ-PV7`b`0=Z(X8zQ9m$6Ei>MmhzK%@DBX7y9g#+T+T@t{vtAWX*B;1Ee3e$YO14BO+Flnp`juXlnh44N@gIxp`u`9I034{{|?#80P#hc0h5OBfHRD7iM%q#8v>e(R_C>pECzr4C%=<x;o3N8gC{#5caQpvZE|R)@D;2CUw)h1^OGP)SoB@Q_-K#+qS_onh(&Nsxn*a6?9KVFU+Nn6{<CSGs2WaX8F^@-D*xRwoO^g_Fw62`sbLW0RBI}j8%oeisNO|`Ua&u$TQP9>?!IpkFi0{m6T8YE1vn5h@J$o!Cov;*Z-X_J$T}6=oZ)sq7wba^b5*#9K$z2-h`5EG5gUfiyKmD!{ZqYfN(XdU@(aMS4kmOjo2!$kp;n|MlMnP$8fWKRdlUut(jc&43T4#eklyE=ORcCP{vI?A3)H%l&!6Q8V2616hCM4vD@NYTvdAf&Jq9gz{p7H=Bsd6++EkLMAom@egz+nvRz_YAtl8jnO;MKh$wDG;-~nmD|?ek6zpzWT!z{$?c~6_;Y=|VE0m$nKqtk1nf`x&ZI?1>)E%|B6Y?%nyU?R*p*zbfO)6co+N!WVE~YqHH*c^();Xn~fefw?+scWNyLmhT4Oa5r;FCFt6bcBG6yHoQNiqOY$sS53^}Yi2daTpN2N6!#<N;XLtuJ02VxT(H!52`!M2v<rWh{{j=NSuob}tR1B%Z|kxplNMih_3x)^gW1iPZp(R9!x1h!OupjjkxERZ&F$wXM#SOjJ{`J<)S8`e<5Hh!9$2^sz)kY5EwCp+F!9c7}VTVRMZvJ#1XLqye~B9IYEcI{;!=I8L7!Wx~(?Eo*{~nt?cM6ThEp1Sk8PqEOH@p#1a#1}v`H;CL<adj}Zs2Dou)H{+i<_R+BeZ5~afS|PV-?1ULv&}v%`Wkyc5I#IPIZ4HY&(n__<9<{YhFwK@Qb1^VM%^c!;^HJ%w0VZ>LRV9lG)R3(`ziX_vU*#Sn4Z(h@TN4>HiPWyX5bJ;OTTWs~igvgXo#L;QquYU;93v>q)$6ZW&vR`qQX5GQjQ+K`^o(oB>NYcklRo+KAPdwH!<IXYD+0~O{8o*E>?90bEG_hVt?SO>lxMR+OB#CL%u@gL?XU^3IYv_v00Zv_vX5q(aGp7pqMIW%2(ZK`a=+|}cc!76mvs>0gDpr5W>U}VUNj_B!hBz#VOmI#8Orvz)z)WA$4&<5w6nXzJ1xeh+BPYo6RY4AB3Gk&{Jf!%lI*R#8gUw!n3G+x<VSvld1ddwD5pT4hk4t=8(;4wvMfeheb}QewM>V<QQ8{d(P-hjTkbwL<DyX&g1JyoAJ9!rslztx5^JQksKm)4uVDcVi<#36+NOz+q$Q^$L()5(2$u^&g_9vgp-?EDo|Qg*mJBPwEu(ItX4xdX+DB21yUYxWoM9~xT|<(Rq*z>`mnfQv3!?;%Nd{q{Mgy=ST(6X<4f4Hg-3>$k|L)uTCegrFUf=mZi$Q)U<4xp4Br+dPODBP=d*D^C*#j>09`<E+Q)0|@#{Y}D)NJ#Us{k-;b)?qCc&$6H;d5KVklV_|p0A)CqZ_EEA<^EQbaw84BDH84SdEevoZ7(;3grSq(rI8bgy_Z+X5KYzsPbm`2qifp-v{@vwo$_fAix#@_nQU!krvjzv<>0F!8fA_$V653Y%KqJlNHb>6pVxvQ!e{G$}c5DDxRrPa*OlnAvI7U?8lgVSR`lqmLOW{LgEGC7vp=sx;m1Gg9-}0C<|~`)^x~DsgL7*R)G#3VTVgMut3}odHDKHW7J?J9<}}E)OO@RgK$4WBY%JGV?<b(f9R46pLuuvJE4#XR*LN28+0*FX??a>;<`n<BI6dm)OCCA_VAgdJ4mNS8)nPccf?7=C+$-pl7FVu0?~2m!<G=oSJsJ99eA@MmD=i2oAxw|6H1+s-HQ>-(2f5+w2$3!dZ{F>Y$7%;9DsTe7qln`X2okj`W;F5k;ZtN3PpaaG2c2`fZW3ZR4+UEH~j?j>FEr8`Vq(3+r|OnHb2>U%w4w@hTCGy7(#KWlvL2|VvAme_P$@QL&65Q?h~+&Sp^sVk@sqiJ_^L}DiJ+z5fpJEf1sm<=~H$N+jBj8kp96H^+2McNpd^k_Cfo4PIEl4IonNnCfFTrO}yyyUG%4-CJ8|vt-KV;YPfk;pinxDhQ-iA2Nh;;RW@R<H?9*jmkhxeAqwaMu7CyT!)CGduTaoSvBL>rdj8pBQT~}KV?S5>a@l;spX~&v%3C(#Odp!UM?Vy6=p2ayEq9JUr*ba$)ED8BL3#y>Jn^z9n%_zdYk7IuMPB87W)}l5Y1t`^DEED#vqwTa`SR8yqNzM?DyecRrx><f`VeFzKAD=!{&v}feHM?GhfH{x)@2G|_@5axx!g>n=2L;2T~w;Cz{Y@TMM!L-9O|QE$3_%|F$-9Q<BeJ?RR74({JbxwLCDK_XU>hb98@ru5eG-W$aP+K4urYP4EYMO-fJ{Qdh>q>V#Y~L)>#WQi;KLA9{xI7K^R15nESS=EKB+U(Tgnl>4jv-TEmT|)M5JxYVvrT1mzyxH+@W^Lio6fFIuO{LW24Eey~B~j3Lg07vsqeJ6f|pW_N0Y9qpVv;_!e{H1?cNdAd=+Bn})}5n|>(a!Z;(m`bZQ2QCUSB`CBFs^tbBGUyMntGkYfU&c(BRWdEc6Fj#<d6j>rHuk20^}>V*?5jl5ZE@Q>TSps?2dw2&#(hYS?h)Wr%(SnwbvY;83q?_pFbO(3PbyeLbi=xF;`zcS5j;Roz&(C!xoE`25sWQl3D|q%BC#;4_gR71(|>mg%=Qo<mhD^yIU1tmTeT4%FW@rry7AvNa!-P|o++iR&Yr|81!`u94i;(-(?r&HlxofJT*Ac-%Wjik9W;%2hh~gj<?pQ+5!Q+`FhXKqeoYnuDe6`z2aq63k#{VR(;UXz0u$jYFmCkn=ky!_vNM;}Qm7u9D8fRV*d-`{r?>z<T_kt2Gy=>Qz(;;YYw)(h#`*=JUUp}r&=oVFdtw$<XV?1|lJs+yAbl#kCGHzBO)g@G3T^>Zc=0S17b61=JM8-@-utto8UyW<kySd@>*dj1$%vHJtJ6~jFVP6c;YljA$Uu5FIwO9S(W~zVOZ5=T^qT^!kM@xOb)-j}6rMj(Z#JD`aTE$H{>0^wQH&G^OVf{#O|<~Ji8`MM5$2b71gHn~wWRk!USU!)zyiFepty$#n<2q<7wHTVFvO#Zoy41K=5(~S^Q<R3r`x{af6B}i<AIPTSEK6xo$M<OGT+M7V0;&P(16;2y&0xzz9-iR-P;vI(&=5w06+p@Si{-P1a%~7(Modh;hzSN>t+#}MvY9pyBZaw;#FaJw)6BO4~~#JhUh!>v^7s!#rv;mvT&efAM6>5M;1i9=q{y1gHbOU5NwOT3SE0lPayaSccF3Pie+#5DhS6YclyoK@$FD)A$GSNcZiT;+TkI0DV6J7{o$egan43MFut??IrJ(A<FO|{-HuYooj`BX%L$HcK@u{vs01T$ewEs-Q>N+U+5`Xb*Isc5uK9$0mvQ^A82JL90P>S^VBArugd$v>5bta=wpI+UtOS7jfpD7BbtVH=4=G(=Q0ayM%e2@xjZ76Y?{QU(u;(<&Ic0a4RYl7V)urQdW!9`-$09t6tD{$TwU&Kp?=1=?%haz387xuPXFKW~h*|H2%=WI8DS&aK4Kf_8Nl_a7DGPI)eQ$tInlY0nn10Pkm*)tD+V&tQjlgXj_{5Z=+N_A&v{jZ7-To)9xlRm}4m*>gVD)mk_0OavWM7(IFKFzV`;WdKS)jS%eh1``lK<tTPdnx-CX*}SqUJg2TQM|dQ~Cm&dDJKYFVJx;1~piV_Wr-ON&u&=_ec?Ho8ng$jRYAP1y12(n^0&$8vNej$!iz`<mW@*aY`09?Hp^fbuD>r)32KN$W2_R1*~Sx%RAH_HEu%`h;=jDCJeM_p9_<FvNUDI?jnZg-He-(93oZ*0y41N-Nbv|8<Hf2B>@x?$~!lL?0Ai?7E~6-K&-R0LA?U<015}!Lxu3V_1H)h)v>Ams0-$4_|%Y)#2{=12&T2l<r$cI#g%qEZ>{%2DUUuYLMf_}kM4(_Sv$zCj=Q7xoqw7!kW@nB*Gn=D=84ukJ{ZF*f2+3fW){a1@7a0Uz1YceO-eeB@x7L<90(Nf|M9QX2$p6`S2HM|n8H1B*ijz;2%v~Ft;x<yoTA-UOTn11w_WiO{^>n|<bEix6)iMXy}UYyaeQQsr1r|AX!GYZMqK^S$*0v@iIM~wCv{+jrHy5hQ0$p%BAu4}(2p==-ah<CHOU<~l!m}pAg+)8F$||JFfoB!`s~)QIzZjwi5dZ+sMq@q-~W0GT?u1OUaGM2IkMc6JDLEcn34WkY6&K<3Hq)(mnU{U*OgKZ4>oOSyTmmFAkTKHAg<sRuMegWokeuSPPftK-W7bk-eh>SeX6C9APh3~U}<$6wbVU|)u1bDx{tyiUQ3Z$FIac_bRq_@P|+`Jta(6$Q3nj&^h(Q9Bz7V2=QHbyk;*<&n9>SI()^zp(y}a^TdH84Nhwjj7daN93_F!4m_+<u=x_{YS8Vt$);MgKioTviRG&7^l_{m0;c(*^cn*LR)Y$G~{PcX3d|r7AWUk0m&2E82pphi+J%_Ld=6(5&CrLT(5K}fB$fnIk2kl_7$Y8+TOF#9_88uq*f%D>cK$CQ7&KA916`o)jS_#h<pEJTXPO^CP<fWKEAeMVz(sh6ACW7oLhm^Gy?Dk7U$T-iYz2;P3y@I`tTyDi^c^nul%K%m3|4+i*IR{P)>L(5pSE|*IM8F`M-iT2RZ4pqGJ_m=6+!ag+My6qxNw`A|c{33Cd(cwR`2#}umpmSqfv3ioo))obOaJzjiEYI@E6hXmN_9{@?qWuy8n2j%);&4-81A?!QS1w1i510?#6`dnF1Rk6Op$`a#`mQCmf1CQMiSD`N2kOmywQLe)Ez`SvG)}Wq|+$6Ca4zG?uZbd{-wM$%2-%v^If_uY?6P85)7l~bFNNHr~Qbp`82Hi!{xr|4P<iRBV|?R-GajLkML-~E{dR-u1w#qx)v#MQ)@-p0koAu>Y{EIEC?sEA>@s&00|Z`nP1&WO>+cf5Od;8x&I~WROEP+Z|~2Yu2;v0pe5`B#Y9I!gHYS)YbSQnA=O_0cS1OdYGh?-?3Aa%Q6v|w@=$0gLOuh2c1~JK=<EIQVQjQb7xS9L3V2fDbx-|Sq@ZH+8}w<(=+xd0<^4pEpcK<aUyXg|<St>BVxGie32{*ba4Nm@iBh$~y<3a2Ct`IpZR~hzO03vl+nWm()H=1N$rPkYs(vIO66S^2&{?9fZjJ@G<s#=l`jy6500%7h)m=g@r-*T{a~&5bJ<)}nR-|Kub}N|CivEwup({)&`<$R`T9kjYy9h%DjYWi~C&R*SIw5|I*-Jbty~o!Tpu05~W!ccGhL)S}@l7c7>{8vYHH#CH&=bmRJi5$Bl7P-S96$t1{U-SoQq_ekT$sY@2_5dwJ|aaLPC&%|4T>yKcb)W2x6|P>kEchc=+DYw%HcIVXDLp{COu@!X+a!Ur9QNsB;=-z&skdOz~kV&d>b_&kAieb6b{Yhex$XC5?+4-?W<41TuD$Ih)~juM>2^cN?G!1wSpDjv*7GQl&ZWoL&O#*PUlX5=mB%i1Y$zCGxt`{fJq8Y@je*{TU%cf<34lutr5dR%P)(`&)?cUXI=lu_i!NXg+H`q3${I1?=MylG#sRNX~-x2ql+l@N_*|uqQsQ0GaR%pqLR@po3*cB4E{5a0j@`%Uz_8}tX$FNFPyB&Gs%6y<$>0qa#rabyJM#RJ9aiKca!e4paI1QSJl9_9cm!i*g@39ITI%Cqywb_nFL=gZ;ox;k`p+AmL3;iQ>zCUo^QlIzL1$D5$3{!0{SKeKfe|I1_F9u%EzEAN`Ti-i3y-x=XEa&csAkiM|eLY$)CC(yc~>>Mpl%csRwPYR#aFmemCT%KYR4M1L0ZIM>3VW&guV+nY}uF#er#?hk2F>$p>V%G>&Jq^L@SZRLSZG*;gQX4F3>zuRAxU`E(e*;g?=Ee-gKYLI>+*r_|q)b6Czg9J8p7vX?rtkiYQ(AxoVk@;YIBKJ`v?chVc>7um=B>O?NokvnHvB-N$%uM(<emIc_2XM2<7xSV{h^^ib&IZ4_UM19^Edbf^mQ0nq-n%~lpnpMWW)Z{n+3#~X2y6m2b8(>txzG;SbNgcmeG6E`spiCGCW(sVYQpoL`-ZR#Mm`?A$2eX)%zeRc*h@mKCPN-|sPIaHH1!jd?f@TzP+8^1N68l$TK&6}>Ic;<y9~=S$dXwN9MG$eD4gdfE00ruMjY0k3wxzZQa(V2EHvhfQ?%#fD2q<`Hzhi$;!UE(cV4x6>g(g+s<W4fll#=Y7n{38PR#i0>;5e=Um;s0ZuUiL#jKVD|dK*O=%~o%-=}_%ZkPjUq)E`es_dj0s+=QekzsIoEC^RF?ykIPvJC27k?TgVb3e1aBJwr4yAmC^r)J_l!RmbwFiJ6#5alkef8|Z=wv6eNXIibB6$fn1m*tH;b1Dl|^y9-!8&%$9}tGXCBnao6jlqym+Pu(n2(b3_yQ`yyhJiYg#smV;K<I(|rPRf%KUGE{uWm4C>Sh9&C-V?%XG&js^nR99seb<VpMagiPHV!+jXd{JD!c~*9O-dQCr3}s#v(7C~iUeg%15(PPSf6>J78h>QV!x-(5RXfgLAecA*>+tX)eujJvXq(Y$*glz!jz&gnrmhjYi;hd$iURHEEJ6rD>FA*thJUo9!s)tI358!98YHg({yxX)CkmOwoC?-Vq&I7(PlL}X9|yqePBPpARe6OO_^F%%d&xjD{Nv|1#6$hI4+*YbMbKeJ?^=&F-lAszx%zo&-s1q5-r+T3B3lW7CW1bXUCkooY~K!&5(A%%m#vTLTD$fut6)qLF!o$N<+h1ja7>c%LCG^R3P;TWff6)qXn4evkuk0sTxfb2z7~H62L==%4MlFD%zeNeAod@Q)1qhY?Pcmg}m~0hvHO~QP2RM^#1hm!3ycV-cEmWA};jJ3Qp}F(8tCnhK<0Gf}<iIyg<Qzyz~eWBEmgep)1$HGeh?{qx&ZBx)OF~O-LLkMVtL5WGlZYk^2&QKaZA+$)ogP!OmcV4HOL%W64Q6-BL%Sk5!()2w(OzS?}N>Jyyfzx4T1b4%&lR$C5hMMxsqMFz@%)=tLM0&ckI|77-*cO^ZI*T<4~nAZw-A_29w9kFd<5>pCR1Sz0tzGrOC$&9W?mKKp^$cD9^NkK~8YJDV08O6<*p{;Q9>dNP8atU?(1t6;lCCs!yR---0^<YelMh<x?!$y#f(<lva3)F&kEv_|XeNRlv8(unB{x#N`DBaJ?uS-vEqFDG$+jEKD0kpTR+46HYI6<;oM9*A+`j>{uHx=+nAZfET^DJ&G0tuk-<F#h^mzEtPTdQ{T8HFiW-WC)|i2f5?Q%~Yp~PINdX6O5{8XFV|PNCHo;dh_I>2VciGQA}@0*kSJXhp3n#`XeDKn6*)_CI7BEO^SDjiYQe=m{@?iY}M{tuc~#z`+mAAaOJfg--CR_p*pwDiZI-4uT`?_b`Pp6sDcYzXn)vG1sOi>Z{*Fub#JqrN;H26o8<S+;U&Abqm1yqj1k$;o3t#h>$(<xB>_}HJK$YQsD0f*F*^-k`-Z^0{}{G2)bIb@cKrVccejT=$$f^Ei(Rx!9wYxg$_HDT#1^(`kU)C1%qc+VJeJkGxtTqDoYRT;FKY1qBD;j{7|;8+qo#Oq*f^NrhKA7l)ewUP86V?o?Tdf+CmWjBRvf!ugpnPlfR^)uX`i@APxT)|zEBbp8WrUvE7=~~bk0ST;Tv$#-xHS@oqa!_%dO?=@4ha1sb7_K8+~HI3|_T!_!CmJ(%m~ke#@b^BwNBd^Q#G(S-%I>V&LBMD6<d(-jmOzgiM(Huf7a1;nYRi-xlVm<!3yv-YYx+0a<U}=oNc+RLQ+p++M6><ay9n%#Xndi*%EJO&<%dh*nZ{U6E^ElFU!qq`I01n^m!hL#cgwX@X^zqkX0cQsE0nW^p`#ftc9tZo?*ssi7cdlz4-n*qBI^uE{G&wjOt{T9zq-ETqjy9tk?2nJJ>o%ugny5ys+!#qxSmsZf$pRy=W3`{Sj~=R2}X5+k4unKOkGfdxy{Hi#9-l41E=EX%B@=-Y)Y;&?VKWPsUTNQPxuAE-giYSd=yAg^;!bMsaF7)`Se#a+RUo_PJe0Tl=7vIF-;0Uo|x4h5z=qoQzMq?y}NjBIwksv&>>R0SK-0O00pjRu9}=$(B|oKR3k4#nY68Bi0lpUgr@CjLpWcpk;)_k3LxV+szMjRa{zU6w?edO)c-A+3f_5eR5}SkoZ=ba+y=vl_JqGAb|Xvz)9>MmR(FkB_guH2ypF)#G_x+OgH4?B^2lgWIw9v9^pRp0?_>TE8`0`hY<Kqv7O3^!z!-lE82x9(?A`fc(;eJmKp7d)N2wtAbgdNtt-VmJ)u}Wq^VP=0G$y?%n6-qdj>9qEx6vdY5mI0CO+^6c!{9hy&t)I35neC{z6e0Z38F4@8T?2I1%s4`L{TGYUY$z<>-83<ekgLE3g|L+g2%N88-KqixY=(6!Mzi0azhh#yXbV<}1bD9H^kNV<TuHc>fe$bh^yeTRsTFh6X_v{jV*(twm##2z4Se!~H*j=h?muYMgKy709jLJ8$sBGq+~T3f?sY-`h2n6Z>T0F-1JSAydM0sLXx*>RQUhS+wiZICgM-(S_;*4thuY4%nqlW4PF1RVu@clE;E=~Px0K(k)?junvWo3&6wa}J4vg+OwrI5?J7{hR1da+M1O9I_nhp=xQcBT=Q8yop2BDL`mG&SC-McUx4bJJUw?WHfjS#I&uQRF0za8^^Y{n6c`fs_10hq*U9#<UkN$bl$Hoy#9i`f)OI(rW972(Q~wjP)N`+C{FW`SdX<#rW+B?-X(PZSDZ%qdB|l`X^e{60_kQ8{XHS)md8#<ZM%=07*Qg?A}8HtGH0xDw(e=4wnE*mi^)Askwg){OHRM*TwU0XF^s(;!pS*{D3R^PbrQB5GNX|(P%l1DLmwGg=UoypuAY1v(#4F%_+(1yL%I?F6}Q$+yz0`<ZlIHG*+vaD5+`q>MSEXGK{RpO;^%{__Xp#ya<i5yx-NyXEQDkn;2}t;grvy4?$I+Hu>z?eRU6T_K>3)P5z{7W;;8{>FU-IOshli48hcqF^3RE&OI7<Jr#;3V<~0CYAF%WLR5)(M&0*uXo&6tlK~va(Yw-sV7RAvPn|DJM_Wjo4k`|Y+;h3sA1e@L@vg~ULwpGbpdJzlO8yl70hyeh}O5EZO1{4C$!7V-y@_A95m2|8Fd@wuyeu|n(GIt?@R_y+_7AJTqnvo)X+7NpHtRy&rg1{>Wy1LE?v}T=E@c5R=L{l2m=lq8BG358z(d0%SWcBZ=Ixtek-Ph!D_eg!CZ5$G!VX+V7MM|KmAjQ<u7!y(+)d`Ji)>!6BBOJf%_g{I%eSEcQ8>s^;v=7|#J7afI<{T|s`V0#E(oR0iSi&B9K({7XWBq<vnv&sO_$}7}9e!ljif8L?u+nKqa(M<dWiJ3?*nlrm@j2Q!NzJ%=!5Kb!dRv1R$JziwTnF@R%&T<5Y6et$c&C#!BylPOM779oJ(HMVn<(pG)w=ebb)1Nrr|JVk>^CnWh^L%_mS;ar3VU5x9kUYy<?01sFRu~9>(>YkPs$70I~Lsc95OB1pQHeuszH5W=rSLtzk>r;s^^Sa{6igCT<1XvMkG6h1DbK;yB&iAaGJ@dem98oKWZ`8v{>{v@gaH-$CuSAL*B#)g4`%+8xf5;YHBa1(0?O^UK9#!^v{%J;S6IX^~0wU5}P@*OSzF5e|x`>mri%fa~ZpL>BI^BWa-J)m^PD1MV`JQ?yqXOVwyMMTi<z}?<G9+JW+1}_=3Q$Hws)&JWoOk4PLNZ4(8ThfSNR>9QglU=}3NK<}GU7KMK3L5mV;{udqL~@Mo$4RIbnpP+Lj&uUFo&PeE1dP=?RX69D2F6IU~j)G3#wTK>kp;PftY#$|F!H=`>|d`{vWR5TKP9O~yA6BFSr(TPC!06O$ubB_ek<P{H{lEWgL%+M<5!*xuw8stv?RICZzo@=JlwXGNcQadJsscv59^CAj+Awgb_y<-hBoBN8h(qP!sm{kU!-l6gnI9%lok#oMdj%I&*Jv4)w&YP(XdWA$Nxwoe~$x>rCUAUku%58}7T)Ul80el6Pd1y{>EFh``n9Lgo`4|K6#0!ARQIQ>WFgi)9tp+UWToivPavde7M)+a)i6!z$&bq(@TfuPJT9gU7_37$VNd{D%!T`Oxsf8Q`VmV9r+zb$A$II#Ta4%eAKjFOi(KjQ5@#~`fYyYD(hg6p1P*<m99ic&s$2v4?G^=Vo+2+u<v`$@xyipc{zZwQ&X$n$6o!w4g17P%zT*h<y=L%yo6xokid9FJ*yhd)&4PoMJLt$628U>aJ<4SeMk>+D-ooJgRj<-^dEXMKw@pO&HIXiAGdsv}_Ep~vYb!!8QM}9$WzmU)(v-U^H_XH9Cwy1(f%+LkKNfZad=T(IsR6@jR!1P<|!Y2?nUc*60S>k!it46V};?BM-`%oLom=b-}ko_7L{I#`zJ@}0mf2R7|)}|Lk-bec<qU_Q7<gBdC4`oNI4$8LLh%DS|C84nc$&^B5Q_IZ?F<zAG#reHv`6H!V{2Efq1g*w?>~nud?DU2)3FZHJ?Lurj6^9Z}Vj<V4h&js%mV^eKB}r-3%W_3Af}WBjO0+=rKO!GXf|<6-ax*H*M&3q2mozNsx5%zA=h6!s(tQ1C4ed&FTT#3SwE(DNh6Ds-c4vE9G#(SVM9=IF>})sgH9X58t$K@G<xUnw*$H9ucOmjW{A@aCw3v5qk2$GfA2}AD2oHs)H~8-YQ7;I>CEOIKv}k2{mAP|*roqSiuWoM`OtZ<%+C3dBNHzYGh04;zhd1#u`{Yx&$H!kW58<iB_h;y)S36{e=vl@#bBF7Eq)m~j>l}Y!LlB=1;40R<6&#A#RfxMN&mSaik=^}~m|l7`YqF>tzQ_RFlL-o=FUmhs@dCLY4SyC^nxc+&>>ahIjjTgT8J8*=b9Ewc#@?g!<RDIy&hjm!GQZHK9WYKdoNBil13jaXY}DIfQB^lCB~up@4^4HK4QF{#wV2CjFbk|g_o5&@kbt8laGjs24`gGpGE91QB&fvpk2Cyfk$kEV=t(=MdhQ3E##6&T8t{bLphPdpBL;#Kt;0>|9iguTLbP)`OycX(a)E*JKv_hB>8c@Yi132Ee`&^{#$t>v$%Ik3v@-a`YW7EYtXL6+*Wv%wvW^|;Q`)V6YB2$?flzH07!nxW-1uCe$|m}ry|eD?fygj<8#!%p7PpxDQqcPeid2QKhu=3qhI6?=saN;|8{IeeDE^Rfi#4ZBVTo$i?`N7Mfyl*nCCf$tM*=imUU59dO-)*)6bb^P*BRMiL*{!<thaWG<YmK+3fP9x)guXv5fp<$Rt4d{wZlC}2IRYd#C_O_wx0K3U!1i9sQizR@?GR~C4-<=v;PEW1ZLOFQA{OmNYL&f8Qs@EEYgcInDzF`#LDU#zrJT7hnp?GepYv*<3A0t3O2@K&X1+~XC$)rGt~{M9HvB-yVm9cxmqFuV@IT_W$q@UXWXeAJAaL~%|o>NXSy@(1c%}H)mh!wluU$qVS4S11=;)Csu(oveALo664+mPa3o6>4tt+Oag_2rdA2|6<0>92e3UZxUzAlpCT33?nJUiS>NamcR}zH9hYSdS22K$fmZARDw=fzp)RWPjFKJO}g(Tu4OJNkOle{jHD;%9J_MtBa|29a=>WG0$^tPmKrA59ATw@u&y`B=}RzfNB3Jt0q0ImQ&s>(KeW}GQ~MX>#_@hTDl)I|PDlgPmqvWmL|5iY+Wf4C0D!zN;TcgLM|7~ODV%s7awvo046f+$^x{&j7UQrK979Ej3f|9Eo6h+o@|ubFVP_OZJ%*%s)LWO1#7Jt3zyyWfZtN7I2Y+b9q3GOjX{D51AVtyBuNDZAxa4kuF4QecgBmTudvJEAm(G}h(dD?!WIy3l&ge`0mpi2y6X>-udpi{ztGCPA7J-Gh*TV*acgIAvXp@HANWrVtxWR8bU&sT1E0a#seeCm}=C#3-(BLtek8vH@#%Qq}4f76TMGSBSAtD%H5&2Gw<~72922Rsb_e8qGtz%VLOD_R2|T8_?iG*>aT*QBrW-$LQ>*47n=>@F3bnIYu^-17_=D^6pYhd{~j$B^*OO5tbKUAZ*7tA9Lcn`2M~o$PRZ8$xr4(+yUHZ4;_|#^T#vOf#%9KQiTLsFoBlhyGG=9#F=jt{``H>o4?G&(9zI`I@uX*z1T@W#}Nz%rkH`#3?QS+!Nb~Qo$7pY3<Ci_3>b8-vz$}rl;(WCb5qL2=z^(BYxC$;x%!;2x&qO-Huk$DHB|)KwBMm^u$y}<(RW<cI~uhewP7B_+)GbPmhd?%Um_4ylMXi~HsSr9>JI(=rC1X8z~-bm;;fkTwM^$E93Yj8Pk$s<*(vyYN)1gac7(sBX7tU4`tCqgt&u%>pp!bzCTOWH{u4xXPlv>2&h7eji5D`F!<5qLYKf0rc535sqt%%$FpkxXVUk6yfR12+Y5x@ZfS+E)XA`Or!QqM?o$s0JUwcfH<`{RD#8GNqQR{iBXbZ~c2av6(pVW{gFp*D?tr$puyNvP-0c3ORGSG(XKDMjv-}?*9z|}T0kl`ctWXl75Y=wwm=up8i)WDL^o`kmM>#lwn-P_2K6+)t-i1ib4PGD^icwm~8T1VyCW9A|8GJHBwlM9DqcP7O#JS-g7@Lu2Ty+qDU_}mBaxCoW$SvDA+Pu;<XhGuK(zS1Z;;i91#Q!JPG0UiR2Jxt&JNqtvsr%+;dDE3)*X9BH{g22_pJ3Q=hVAeRy2EM#pzo>N1$&QqTdjto>{+_<5Pv$CULpRS*vyEIvoEWJfenUzB>eJ=Av3&>^OD6`2qxNvHROI+Y{~CCa)!7+@fBTh&j!qQ3IA%w>O_Zk!fjIt+j+Y|De$`9S{h4Kzj%&yzxm}JVV1dtxe0nUyEy~)7RGFZcpTo_3tjn2S<1L<T$K*D{svXGhh(-sUJCH!X(oZx!`%PKBeV(*3se@mJ4ipukSqb@<au~WoL0#b9)d$Gw{fY3)`ru8~zm9^S!p7)?0UQ0Y7BxUWD4|ZUnltez@rEDhH}Mleo8J{zq>IAlA$euKqJ^>ytl~g5F~A$+*C4x8UI<0&&_fxA2FTi^oT3D1QQ17MJV-!>k(CaiuxuFvoLYb!VlcykVwhCu5>>b&x|Iwwz~Le>v?z=JDbdA!_6;ILr!2L^4oE3n05LEK$@rXa@_qp5t+BH_Ca#1s)QRhZAr`X{)ep{UVm!~RH@Cx9{ZvpmtE4m;@G^l$p^>B}(1f^90wCxqRE0*Z=MO<l3BhE&|6jG>?OH81kcXuB&}`K*w(ux&jrBhZZC1L5k7y7Nyk8<m32E=jMNvLmywm~0OK<<kf-x3gIh&;MYV+Lin9qc_h*QP8AdeGg^r%IBJJd#<p9H{VZEHn32E8O3jEdKo31WVZvJ|Qz(Ds){DPUlVY<bciSPhj6=O?f)(W|lX$ZWs*rc1Ximq6wOf%H@LFM*D@Alc;(CpZ|V;x+MS#GuWla+UN}iQz^UwY6D9t|JEh>H)W$as%lhC=RmAEN=gpY(6md*<b?R0aUpMuVz>Stb{5P$+wscY|`)}-_VLpprdoohE%)ntDqzTsc|gfog5<K@nW64l(jU?fanXFaSB8aW;3upsV<smMa3Qb>3SCyuyJ2wE81F-RZqYw#B@<6N`gjOX@4<v#7SqsE_xKZD*75W=otT_#30R63FBHG6eh`XfN3@rML`zE*f}mH=effV`wMtZY1-RjTIBW{5e78-;y|sg%d26bdO|5k`&aCP+oXzE;E|!{<e4HI3oc#{qA5oxV~4qbH^u^%R)4b4d;a8fCzBgW0d^v|?WZUwKyM90*sx!OL)s&<SgLXj7os<^Bo|4h%5Q1g<u-4oZ<3ZKmM?-A8FOTD-+iOr=}&3)N!Ct{;6=RRCQ53$f|#sPx?o4t>WLrTbfW&6&@6KtZ_*iLE|9QOjbbbGedcubIl*xxkCMWIoOnSJ3_w^nKLa2&`{y+f$y?RM>Om295m-hoesZkyolunkeU^hda_0sBrG-OgkVedLXkBh67}NQMzF@l@3G=Ffs(m_(xRt@0AI2$wwz^_w-s{BPHg4M`f`VOXPP%Huz%|n6-KL%*zT5+~{C>sv(Q+dW8u<c=+M|nqBoIX#_zwX9z(wPrh9KOW7TMGqegm@+#q9uKbK!Hy=&BoQDjan_ba+R7q{)z`A)ZHClNwJ9mqsYRiIsVk3H~}BB_=*>gymXp&vM2To(R&Z`V$WwUG|I`7W?{4R^Wq)%nAwC+TzcmVbLxx@MaN&UE8)Z-oAWiUMviankPP39FFXTxK99vWy;V28Urpes|K%kcGKA$g%zstT|Gh0mTPcMTr?W75SP+GwZp{=;`2o-Z{Fc#2_TI$q|{AxnIuvGIY<{l+JJYJZzFY82X?q`XaIs@dt~7Q+Tc2^2Tp+s7zg02Q39>19!=zctGpmBj&N>-cwC4nDfnPQ(8Q|o?uPo-rrpiVl!Em)$Q8L~Lt{@L`7ri`@rHvu*P)Y9|7*f61|n6?VNkoNNg-&~NySOdBJ`%j=i>Qr2~8^Qf|IH6XTBz0$QY^ZZhwUn8xW=8zQqpI57=!Cz9C8wSm9@hs@eg95_FfdAQ_dpiEn}VW75$CY@$D+m^qh$_udA9HYLQ>FZ?4@T*N9ec)h5Wk{|^I7NRGcAQYkGxRMRBFYG6WLq5d!Vmeck<O0iv?CnW!BH+Z6I_2s_ZJA!NjvHpd8GwN?13^c?4j%cCQ8xOIIYND_Hsoa$E+KdMJM?onSkhk>myZgjk89jk%zV=^p+livxU`^1KAiY9y#p)1D}=(WzD8||p|&pifdy!51(qkL$xlvgQ3gda^X5N(7X5);qN{ZCqj)GHakmVEn=U05=tjDP37?{M0q*0OfsS*&Ln+dwcPz_CT!L<tL<%eMjoz4#hd*n+oaXKgYc#lTRS-Jns8`!K=Dqj9qU!5C=p(N=hOf~bpz#3JYi0}_VdP(hfk1&S@gDLH(Fr(NuNFU;nxK`r1O0RpMARJi5KCzJ<X>JG{ca9V_*vcjZY_XUjT-J{$%9*4Vh5jKcEcN_5yF`l)QKh|3;9kB<|i&OCbuF}y7`)O@fj4j7P2$^REDX;RS0wfT`c4%WsgZGlTT0MJYBNpOOl<J?KoZdO&dZEsvD#&64oQ{u^j;cg?ZNdhyBkvVCXQ0|JmP5QSlu4o~`|mePQ({G`%@MVYM*;!aA(ag4(CR3JJ%1VllwnSI{qd$@6s+i_Wn-Z`&et-6X$~AI2R)9xF7`i?Gl|EF07(JN@G%@g2=kYcQ}&>yB@}BK^MeuS8bO4^`c!%xTPY%RJ4wNlmaMO|YOqy<t8O8D(>Zyq=$kMvR@c)X_5%VDurbV$`L$K_TTOHRDBoND)`$S1BklZ>`6_EWYs`y6>3a_d3GRnCOhwSvaM(Vj#d^uDHj!S=M_7iZ%LDpim4+Q9gTy-xB4bgXX!OG{NNcj+C1s?$9>ew7*jvE5Ku8!$CYZdO&St{UAsL(CeF2qWv*C=ok~v5n<%UCJv}Cf2k^$hwmQ2u?#v2?hn24AP?gq<#_Qi6ym06XIx>D=sSR($HBp2>u^;&JN`1!y~V*D6|Y1D=HCeZ?0|Ub;KI!uFn$;;!^DraH9I4>qWI2LVYhejS1Ze=@`UU$3bTy1TFm{O3~c3vFzst$4Na7Hq!Q1xAIu*CZHFIF9l1PPi~Zo(s_65Ti({F6AUo(+)uk7=!oE8fv7CeJ8-W)N(QP;ucOU;=1=hW_IN!)F><BmuD(7Dg;Bbl;%6X+`M!3*fg8;t5qaH~YJrK1b2)?(&ma|`ud&Q2-8R0)??<(~``6P!9RUL<Bt5KO*{dF}vgxIM`yUE6T94OqSK(cNot-Dz4tr()2kjn3WBO%}fRLZ-F?llb2jiyX9X6xP}&b!-FilP#fnd)tqYy_*TN0yY4^RiwChXNa&Fz?=7CQ$<`m7t~;ljr)GDqwodY&{KIU6Nv&DYpb4_A+i`PofB~6=>dqluBLlSa9cKMIT}2MmXmmS*il|4;CJg77-c{=T4;4sM9UdvPN$Nz}`Jc3i##Sv@R1~crx5m7$8u1^YlrAk@Qo?hP`9~n4~5sF(@?q>1w=v(Z;`F$3w{r<#XDm2$oNH&B5+eV&M0!${4A{6g%~diG|zn(^eZ<(RlCb8;*u%ak*_T0VmS}DcPCC?yWGK08I&1^F>ab68-{fi4OJ1fqVyV#*@LNJZin_FPisLGO?bz6~@~weS5-m5J&_-9ZA$r(dfl#MiJ1R*;Pn{w}AOGiIu!Gc|v3owYoYF3ef+cc{RDg8_9C~9D$%0ombl}sba|S&8pcnQzBI_$e2vbg=3NQ?-Qi}hjuxdJ9ssir%ZmcJt78A9t#5p7joRIT($<Qes>`dUA;Gv7$L5_S%!eq%_Q!cfkkb(s^?LbhRZ{Nykuj|$&FW%J#TUd=|?0MVHEH`RU%KH?mZ(@hodv04HEr=;kuzI)Ut4(gs~=X@f%F&=QxIL%QKN<bW}%%5A+&vfrQN!+H9BBcUJ&EB#lZFFovG}kH)R#!!S1Wxsw?@x5l9aG4OVy7ey21-8knNvF166m*ogUt!Da-qzN$BH%Vy(69}QYdP5eU>uOWMD~B;c!m}(RgOBb0?i{v-AD2ryu-XG@ihteyIIVtnT{Gfb=IL=nJ3QsvGhAESypD95pe1v&AWx>Y8R)vR$&`7SxfC(DPG-T3r1TdZEkz84I^FR`2ov_4&s^03a3RFhb>ccuqJ=T0Zi^LWi*9+74ZYrhn~Kf~j|>+X!`!-<4OC_8xx!D5M>6uNbiK^jPF;uh0AEQ8kN*CNAms2-5^kb5`vi}^DtN5WY3dxz{n>&TQd3b6cUp@-EN-#^U=fdyJC5hf9H1(ge_FDNS)R**Ot89C_hLu2HS=@p(?B!G7CP)b*_7^%6}gp`%-q9iszj;o$CInc8Q9?`KBoQK7}ex_Da3tZ>#CYXW%3CjsSVgMM=-Y(|N7GL8WTP?ldpv){`54bZc704IouOw7*xTbh;y0X21>*?MYdkl3qnVsuN|!OM}GFw)$JW7u+bfKtqEE?WM8&6#AG_9*vPdupaRyD&&Otx6H)O~xB;5;LWLuhO6t}@lN{@!!f3Y4AlH78ztHa_yY@{^oPh29n3V>c@~d9)Um|?>$~cr=|3ZkHabP<*Oz*K2FMV@aV=zlYKn+Qz#$v}-*Kt*h7MayMFI-pZA0kt^&0|hvfLqCtZa^n|S*45m&lU$%EV4CqMGaOR5+eG0Pz2TqJSEJ}NGxBPL@DJ4JkUK3!>RTZ4hlka8&YD%+%F-Df&$b#l>jUxHb2$L$r5R0C@BwhXGhw?>2m-ARP1MV<zm*{-+L2Ufhq_lSr)1?wK>TUDzO<Z`*eHH7pD(-x-{83EEFb_Fafax6oczu=B5n^eL)!NkOR5n`k0i#_6|4eMC@7xuG?1{$7x0`d+!f~*95R0Lqv(W*e%eF<#=wSd`ku(^gxl#X!^b2eN|b24Zxt6v`@5pnN`MfXB(s2$X2ioQf@D^$dBPy54LStwg)ECmyz))1A~s%?xKbo^DAzIOq7^V-qgc(N%U8?{ky3a*A#%jFIR^*ia0TR8QCrM;!wU`H7YQfE7C1a2oalb)#}@VmNnbT5+D%wT*74mbdvy>+O@s`JW<$)V^}kUR~$IeVd7m{f}Bf^{iBAg7^m0sLqb|W_*}H}X(scj>DXE<N#MLqj<$t!sMvqm08IFOj0bCGvAgP)6qa)y*zw&9XGw|+Fkk6r?Fv89#X`uB6V?n+!<G0c{bz8A<>c(?+Q%BHO0>OZZ)txQwRc!F9)>E;1*^^&f<BlxSG+NEWQEM4JNA$YH3%Y!!n)udY&~p!TAa-z?Ognv8fRk%6zx9doidrMbI`9U8;CNRWd>veFliAVUaTI8RxNm--t)CrTvyi-MuOs3Wp-WFN;&Azd}tno>-_UhH7`C;j?fbo%@Wv5Iu2h31@noR^kE)v+eBR_KsYn#)KOpKT6>Ue3it&<wHUd>FT`-D`w1FA7cC$5{Rm&f41E`4Zu`~;vpuCyAz8sFVhmo?40r>gWLx~Tm37aIme-HY!1$|}wr+noNgoI9JAytN3%h;;^5`JJv=k6~IuzRKZ5Qm~uo`HKDTV0&{f6L?O8$mLh?Iom%m7J_I?_vDeWlHeQO5kFw?Q&#bSZ66!dbA3tKVfJ>kKwSIRDgt1qrzZx)evdN5!wmndOL6<@i|H4adqq%xe}0%n7Z)#NzOwgJ4~swenLh4^ZpXp#ADbw`J_!ELs`!M$^#$C=W<3V|LC9j)NaZ0Jr915<ad9;(~*{T^E@Kf9BTn2m4%wnvJHIDKywkJxBU`&22CY9;WDzK`4?flv}5R1{2FxIGV?7lzVozP6r`xU)ldQbay?wBiO_)6*X=vBSsQ%epH7fwA`TVAH;N{mUA7_J7j(nu)x(D5-t}%*Ki_kxrMo3xWBDg?2d==E%AdUKxvKT`u3@-2ZDO}-G!&55BrfAk*^q6K!O564J&jYTqtm}^OXqo&&ez?ALEA*)m#Xv@=juvvv7K*LBn_8n9@ynAxkzL`7Fgmv`Vi~af_J!bb(`_nA0sCP8jrrOo@mru;ADmU##><`pV8b*6nt;Hd}CBDZv&4O%n!*R0|Z6f`%AoRngbOX|5<^hwQqCILhI@M4NKX4g8&T7#mOzi^sj@3Z>p5#Dyz1CZG^!>my*3Fg?RG1yL^N9LI{ltr}eALemWR1JABNsHPn!UjPF=THim-W6O|==V{3D;csP$7NuZgKi_gN{0coEoKQdV>;NH;oB*@m(q;0s!K#l0B#{+eKBk|5S$J9Dd#7<<MGjKH5E&<+*O!qk$>{bj{S^az6bmwZ%LM^aI|j4^ZE6yo;XM{Wc}i{{q=I=$D`IdQTSp?WQ4-b{az-41LPzn#lYvJl8pb~y?-aPD*aUJm6n5gQI6&BM6ovDgxa_vaxu}+I^0aGP65XQQo6`sBRP{#hvm-W7I$oD>D)(3|tA<l;I#2?ffr#eCX@8+0-oAO~$vE~o4Dpl92Lj5B%T6`Sn|4a2^PUI^+$2Ch_iLP=7P=7BFR-qee$i~6EAlz3awjkJ;AEh8(ivIY8Z&NA9zpMN2%W}F!<l5T^h4Ji*>sBThHgDsM*n0)YSaCw6=pVLZ6z>AAVYLACwU)htYChBvO}~2AFSF8WFrCq!Jf;JSx*g6R3d&A2ZdFh04;HwnA$oCfi^(V6;f?{htd2VDyD>d)*ON@GS8vv6}KF0=|EA|eqy)@J^N=jx;7QRlD#sNe~{Dquq@m%8s#GBpSib?5W3E8x+oSqKY<KWSG6K)661&_=dG6=t!OMraPoaX+Du_p7nrGGCgyH3|AbB?Ga~~J%~J^60bu>J1m(o-$IpA2%)v=6iKn$d@k`*Jh77bydeoU<QAs(iR+A)Ty}A@0yB=DZGR4w=Lp>YAEgaCBD-~46B7YK_WysySYQa`SuHlh`{OOtJH{t?`(8b9hl42AbE{u;FMpmaNIS?zBh5?3Iw{LYra%a*KDB{;7=9-awhIO2wXw1dZ`8Wg2dO(+e^ux2DKq!{mVUWJBP^w3oMXY7$E4iPY9Go;1fNRo1XIf~e(h@%>j*pjfc|4(JOjFiS5qZVNcYp=pKI;vEQCa4xoW%tMVA>(m{5sHpalq3u{6vmTTq#nRHIb4xZe=>Z<K1WseyOt!yJ=WKv0ZeAZ0Nkn`FlEk3|j(#&<a1$zwiMs0%=tg^zY-oP2}4H{0syDm^M?l%-DtG4uHcnzE^*IrfPm3T#!8$Y@B4D!;;bL^NjvFWFade-_c{0jzCa%iIU^>^l1dId&iSmZ7HWQkIsNpj;=RhNxLe}QlEza#PL}0tDjvO094xj1C-bAzCbc!Ckc>GSv7u8j5-T3miz%h*EgDP`bXiL4+#>FR~f^E5)&sz%}miR5=gzKT{3-RNN4>*3@T={g?LlIwnl17FvsfUHAQ8?{TLSHy6KkoFM9u1w=AWZ4Tv8SFd7-?!03(VSbCBWQRf(cW$v{Gz|FUU9dxt?KJ_WMIrHkqo~*YAiFqH8Q1zw}Af@E7z_NQ;Fh^sNL_(Dr#vYOAcW>mMG5-O9u^s2dSjZ4(!e_t61U$j8#r>YWa6nug{G9r4!-xSW;!wph;)*Dc(wNASM-@3y6R7BlH85f#qr4{dtQBEysu3f6XpGR9AmsBbR4$yR9v~3i1znk_8M&y~HcFS0k4&K+0blzNyMoVaWpiz6*a5;hlqqZbLp~%+4(Ns_WeZ-E5*C_)CP`bDQ0?^lf38SeTz2Q1YHRm}u||7>wl$*d2>yHJ6nWgAQNbBSky8k;th&S9#xi1IVV!JJfb-#T?;1bNlMh<QJZg&iOY)T-xDUOeAcaT(DIeR?2n0kIoD_>!92<Uno0%v-s<7N>J$L7>GHy%^;pkGD1HzDRx#ks~D@wt;F|enG2qY*UBcw6G&*yu1jQ~hWU%mxci*b$W-ltQzdH2H?e3jcBhAPL%QvoeOE5#_>*zzy=crCe?3LNumt3@!iaD&2=9Ql6oskekIAQ5Mq*0K)y)uZlcq>sk9@8yIv47{93WmR?vdDMWENG<5(NsK{e0ELn7oR&WI!JG@^!HyFE7W*49d*a5b6Qs3@M7Gq5ik}-JzbLagK)?5Vv0<w$@_OP6Ou`L-2+*x9@zRFFbjWN3u{f}R3kbS#md!^&h<0db(N9|p$3ptjk0<CzWxIim>M1i)u>n=uDh!WVg1Ct0FhIu;ofiDW1FT0^8|6x2EX|?ooHqB4elE;w$1Zs_tqNFAUZsa9zK8!k269=nDdPzm<l93aXktDE!=7nzZ$sGW7npzI3TOlIc;0b&F1MD!pKtIhWJ5Pis~<)&NboQLA9zQ(*uKSX6`7kY#?awk=+Wm#xdV}BQTzZsWW*Y_<c%R<N{5_d_gk{Dpq!RlH<?SpJcXiqXYSG1=Wsq;q}Z=d@#A?IG>8B&$k+q*B8uYp!L2r%sBVzmol;Xmkxq*t6NQ$6v1saR52a){U1itN{D(@o@fdeJ*>60=$kdwRbt7}eugM<Z2dg_JJX$D1Nv}_l#8Uu{(Y;o1;W;PnWG`>kjz12pV>eU5Krby7kq%tPB+Fj#9G6ZRcLtE>Hv;o4wE#xYWO#sky}{&C0PWxm18gp>g>Mx^F=ZFuPRk|8dhFcTQ1Si>gbvOC#f6+})p>wbFjF9BX@a3N5-PD^x^OuzyNZn{*JlbOXGv!(Q13OIk7U|rc{1*Vrz>g}^@|301>vKb7Pld&)|Rs{0|Ndeae+YnufCs=9;ZLod|ZK#)5jLJShAt2i2X#>jC59bh)4ZgTG|%+_11)rWq;1kv|5`lxvI7v0gs1}D9g^WduT&1fP99pJ3kH@qvYw{*p#Y+1nY?eHTPQ=2bqaGPj|>cxrTB!c3skC$0mt5y7~%jBwE<kvGJ^6#!Ne0MqEDd{}|dFbKgXKZc~qbHpio(R(YryV|ZBQR^e$heb3jH3o~0#m;$YWi1JF|`k;M3-jfTPO$=fkz-%js=zbTwa?~<1sB0)h*fLlU2_c-Z=hQSgwcLA%pes`~;LYRzTk7x^0dWc({|=)GqoKQeJR@Hd5|RI5IG|+#-`eg0vSjg|kWwc}++MQ2057UN=FI6sbaA~vWJQ!&5w#1@W_P-C&7sty^e|c745t<eY~@BdVWAbt*Wd@AcyvV|lusHU@!T6TqKLv;W7J#fm0N|2CbSFe!&tC}O6rg{^*A#rj+j%W<ePF+_?Tz36=zn`mKh8oU~uL5jX;{AshEH<#I8rEM!sW((ThO^5y@19Nf+(WHMuYJ%TsEsT&Hv+gOoYv6$i-#`{h;V{fKB9mON(!d;^lk;90NwIja#{{l626@04}WP9nahue>KdSpFT(ZFJKt4fjF3v)^gstFs-uK4-X*2!k!qs`!-S+LdU0*=;U2vua>ceQT4)c8Ht-n5{yOr8NbydOLo+pd1vn%rj&bDq^uP6NUMq>48_(t+NwIF^(1YW*8Zh^jeNdR}B<PSL6%T)a$Jq6%K&=k@WZptx@d|nYW)DsSlbw-IYCxFqrIaK;tPHefnwiw)`m&(RY49z+v+P;YF<5hl_l8#rPScpLViTaJ<c9D(I7B#67WbY|IrRNDhESO_#vqjUSee8PDP@4hdP;Rr^izOCweAUDH2OgY6`mJ+!@2>nYjfY}<smanJ`wn}2~L?uG&i=XYmpf3-WGNE6Qu*CykECzy-)6H_Wuq0+8Gso216wX)u*A^1c{s<TH-1`qz8OKJ`yi(UmnzvWIpx;wKAn&LVg<+;*-1^>2ZILd)k6Xdes3|M@G-9eSp<Wc4Hy|Cj6GakaJDc>U`R=c6rFu_*uD}xgiMq*RYuDTuW72j*1DfftXbLc?kR}zYE@{SNOeaG}CurbyY3=X+tW=aST7vb@(pdf!+Ol00u+?lzr5zV1A&|<NX5!wVH{!+^ZJu5d_y-*<K=C!;A8Ps0Q!|v_B&;EhArdZN#^x6`@m&Il~n6|Wo!zZKuN}~LvDtI*@)jD%^TyejK?X8A|W~(URlo+{cvZtcQ;@`;He9$p%;>Q6jth|++P+FpBpgWPkx39br&Gfu|Gocwg|6KTxDYQVqs`1&hs_p;bmBC^m{;<2i$-j4RpsQS(CfJLb1O#_7kg2Lc-}dhus{Jk94mFEE_FISO{=fz~ZVp$~dK1@pec_~5jUQr<3SWD-g0~Aan2v^sG7b5T;u);aw66Kr;hD2k8cAiAfA$H(j-4expU(3r0N@oko3W7O_!njJ7?vLMz<3x7S1WRRd^HZ-D{*_01Vnq-g>lFZFht3nXW~Nqm3)Yv5QWr=J0M$4!T1E3!Ln_9LOpOvSX|U!SiN30gYl-x7?)k~K>VReDSPkz;CpmoOQMi3W=N$Hq*j_el0SC45}*=ua6YYq4dzNDNnWKY&dRNdY`WL?As}rU9uprpH0gVgCW<=|hzE~oNzw9w*BQ-u8(6tvO^>bvB4^rBLo1y=rL0fKg(3=W*=RijKJ|tLZ}Z9+d)C-zv95^D_}w72pThc#l%h91fI&{ZW(NT4PXM<A3{v1Fct`#ZvO^fa?A#RCHszN8t$=>#<!Tbc=a_&u&1df*JCJ8}&2>n_bvaBi>}8OW@}+?eH^*NG&0CVqQ{11#K#vcM!_Pf%dkU4q5~!qUfW6Y-4=FEiRW}~BQx2bBP=pl)=wZQXrKV%XaW`O0oA6ojzKUUYf`7DpPEJsOeD0>+UBXWRotA||k^ZD*1t%TWb3auvm(1{zb4<a#$y*vV58Ut~*RU3-Wi={jNZ5lSB{fD}oFTgwS61*<iUenc)Dm+S4ZX`V^uBKf)+N9=Ww4_$m@N2|Xt-4{`GQCgZ}cv}zq3l4l=Aly8}$TMgZ4#t$*|j~I79_bm07sREVN@N(>Pz?6j1?Ain45s3{F(iFzkxfmRc3q{Drd4_HnlG2Br^eXiBhA1aaZhP<-olSi1B}l2${<)XVp6d(8+xjn~b%-ynOmAOYcbyVg2$3XjxeUvd(M_<+p1%9$QM+@ToR5RB0^EiQWeWtch@w-{qA1Lc^JVrxZAJ5D4f*J>aBlJ`m!Y|b*=!d@(hk?Fj#-aVop-Afq9$ya?kv9+4o%oGGBPMfr5g7g_TFdV}Z;Y;-`Kmb}0$zJtF9Cr$?HpMMCqF*3Y`WSFI`LYxN-(VmXGRBLdQHetP+_5R8d?W1I%YVHN$>wY#^B__Qb0n)|VJ|3L3H=Vb95bFUKhk6!JzU(nbBHKl6=gR!>z0rqBj)2xqyNnkOLY%oXDRpIJP#)zTE9_*BBV%%K*AS*SHqj@eI^7HKL+*o)@tKIXlVO?HVD|%--qj>SdEXb7wDJ!9}PyfLNFXlV-BX2SQBCsk<R($g>({~ssfdT3O-MwR5r%SU#k4IFs5K7I}Jje<Kxrx{BF>gr!!(lxymxn5SsGqAl5LM;Ush5citK1+)hqYm1?B?F%An$u9gUvLn|t;M7cib;p%%?JT4^|T3uW(m<X%k^jFC2gChyLL`Zy9^Mvj`g$lwvUxq&8mspoN^#9`*9o=K3a~^gA0Q6=ZCzuS&HH%u@P+lZbW*`H!K%>W_rz~4qadyAGm?nf8)yC`31dp}|7|BNPND{L4?XHv2r0QF;Q7IW;EC5)(i%`MWA3TQt+`USPZ-51@!u`r3S7N01>5WMGbJQ<omLch81pA%%GNQcWz*)d6`q<4A3JRMavV_R++o2kqqgJz=q%M^55V22N^#xPhHzj9YM;`q?xS3OPLdxWS!|BhFS0icWGH`V!k&K7wZgFQMwLXp(Qc)p!!#F;1+ejSX1wogDv-J*G1saK3pMnt{r=op`;CRQ(Fzy-HdW=m7a{|Gx&JGx8-z1GK2aW5F7eJB$a*~5dp*J=TomT_db*}C91J&3B@t<|!Vzt|>FvDx|9B`1!KP?_~#Q!{Yg0@K~_rH%MFIK@Ou}hl1cMp78B`tVZaA0#cG^FQ-ltH0NSReX>@Cjbu!Ekc*$nE#ohk6h@rr=w~#`ZxI45SK>6I1zF8peLaD$MrQeIID#P%Tf>nsKE8qy|(C^1>4X2i^+1EZncx`5g73;<a_-rm64yg$(t3)0UJPaC7RUPGdHIigB3F1_Bd!Q&;2`Bhe|1!M(lr3xXen%OA1F(%i85R0Y_?#21Je`BjcdpD&b$hBX;IaduziB>A!>EC6_ocIX8rkH5RKJ#_6^*-7S3qijnlCC_n+M;+l)a0N2}GK-850^rHC3ogiL6BBk8QJy^=a=e5@+Z1ZvY4Kt5K<8ET-)Q6)edQpGjLVV%>KGUK5n+sKgAP&qJ_Qu+M6t%)=<w(+S644x&<I|{fB7gDo-t%U4`;4iSlXXn=CN+Xi9i@R9)%km8jd3B7%3-n(O9}&9DcH|eBg$Is^FSW+vOAKau39uP4w(4o0Vpr`bNqM+j5xwEL@KP*QD$(gWAE`b|H9~Rqlk)TF8s<L=7b%!$4*Iq^Jr$`!<#HwSW5Z&nx&cXV7}u!z|Ihzi;d*v-PgZ!a;Kxcm%lzr4M^>MI~>dk7t{}plXuGh>>QVQKP#6^=tsGFl2#{4;6yt4(+)OcHKXs<Y&Gkqlcy_If+oQ2aBj=Js{tV0uctnclf44t^u3E5n1ng`d11sv;IJ)y%zp4u=kF^v(NT45APZzAu|DW!<sehR=R^=b}GI9w`Nh|>u@wj(nJzm&-tkCXbv`~Y-Dy**BMu0NE#NP%N~dl=7KMgtA{DGCACqICgb5vP}FULTEkj=862197h!5XzJ0>yleprLpnd7xsn3eEJ{8Q;{TWXH9KC9|iCi=O|IsUI%`Pr2EP_;iM?mw94)`fM1s1e)sq{%_vLOQZm@lt)WKWQm=}!aq#d%yoKheM^;%h-pxy}0wL(NfM*a;LmU!X&}<i-UE-DAAPH2@+xdMK5LpBab~#C5H>CfgO6I1S+Y_<<eU<+4J{dau!3ekqd$&&*aJaKo6^5pj8!pijc**GX$Ob6QW}wG*ZZI6e>T6IA1dU?RcMU-9PcSMUQ{-YVU{mQH-Td?o)@&@eKZ8R-UAq6SCG$6{#~^_<Sc{}m`3rQC-X(Ov=j4nun*OHA=#JzZDS4f}`ZFaj;h?=5D*#DN!N0OmADOaY};iM>Gz1||AJVgWUt!$lC<16df19UcwH)^noFsuui_CO`0UdHAyQKE%zZ1d{p}QwgBWi|K$fK*Ob*)<p*`ItkD~6pRG^=2E*$#)T&V9RB|&fe1Ru^Ma)xFOcYI5?DBB)L9!)R`-C%`yrrx-eDxrCBESnEPWxe8*br%$l!{@)iqrG5@4<y7t`qCGb?=CI=D833CO3+8K!?y>LMcuVkP%Wx^QgnuDbSnV1K~?SV?2{7Z^A<LmI#P;pn$^QBV!m%uBDiVR~oDd6B(FP0dyiR+(p3GUZJB$luB96`~>&zGZ*vfY{t)qYNPdzjllcKf6mPkpx)~*m$4i)86(5_`iu@h)%mE$XAS8(C7#dC4I#m-=+!;a(-eW8Yi1si~$gf>5H_8ruDnL6Ye`+cR|vy3cqaZ=}6Hi<bCPM)WbKxn$D*UPl(UU#wbLgpM%BN(gI7j?WuV7q{x~c%UhJ<=!J;~_6%mMNb>{9o~wy#rd2Cc0nBdqE;jKC?O7Rt0ybCPT?{l+OTivA!Mz|L)M1kOE;+_E^)9LCci0-=r0^{0NQagAQkV+NY*|ivqo}^WVj231kD<wjr~zWW875v}TGQ-YXfOKu69`Z+Ty;{f$H=K_%&G;vKubP{p<!X5p(sK))*5OmQfx$R%&@4IS90xwim{Y0ab1O0g|Hy@X|_(8TJ3)vK>en|6B|PE`jQb8F*{U-Q&DpY5%#k#XK=ZxlzD{0)`qEn%_nQYxw7ibyt&qr^CsxDOA=OC=_R?<KXj*WSg)mUsw*Tl-(J?4F-=ptO#uUh%yEvvV!mB@+b{>Z)HMglk8)sGGW#XTFjF%+qUkG@j?7>oxeF$nr^L{|f;_c!()1j2lr*xs@|^r&Le|-zR6BJFu#?v!m>2l|Lso`-q#9ZZrr!(e`9($1&lT+m2A2=kW|$b4vM)bi24$roqPy5x-bH+4dhsj8#Z?2&%wyte+4B%r8^aEQYpPq|YD@rE=7=DQu&frFt(@juoV-fw$qG$*O#iEm@^~<v0&h?C{<6!;fQr5>bE^5^6KJ&tdgd=UaU4#99V#<1IB|1QG)&(ihRM*d51z#<O+EV^h9i}~?Q?Ij?v3=hB#bgWBknA!UT4vIu$KpAe{5L^Jzp?SVzmI$8);>!U(%6Qf?!~=YCI0q#TNxW-ik+Ew=Ns4T~aunK!c#r***#|U^<>x2GoV6K?)c#Hw*K>loW93w)XK#)R<}uHgf1@ORjgVsli={a#2Br(3Da7SZ+Se05tyjSuP+!TNUn=*$*Y#QA?^ai8%eoZB9G5dn>kM=zX4{0m1<Tc>lxNO3`G-?v+7tlg^o}pF_Cq=-F@T9Alm=hvR0PjX~b-FYV0&Y15Oox*B$n|89uj{|Tk>c)c{ye3x|JQ9WzkLS}oTYmc~7b)A;%(G2eH(ta!E*9lE~Nuyn9o!B-)tVV)dDt+j+-(}PEW|c$YrYTO-gJ$hd(G{jS-XSm482v<$&$ON8DAM*ip2AHi+XaLkR@0^pXLskR&o}K&3V^eq5455)Nh};B(_Y-}rsUZm=E~1}xl{t*P{K86ZDyd2Zc&(KJcif0gv3Q{2Og_vVws!^u(5Dsinyd!MfN24Jz@TMLJGf@1hkUlV<bv)m{Yp^E@l12f8yqZYrW?E){CYq?077lGxZ(@IURUY`!F6I3HdA+@D4H6KW-?!o<SyIbf?H6KyH3;0{qRze^KshD_JmS@FG@+DxIPTk?sicV;m|_)R~NEoO{Om?GE09nUM*GR~%j3bX3?$xqnI}q62<SM^pmZ#&#dN?%v+q7V~#klqO&#N%N!6PMi+-JuNrcJfe!q9#wt<&W;+#ZA$*N!S%lb%w9>K-f#Iw0#Z{2TI<(foi~}uQ@$R?Y4xvRjVE&20EyE$_{x+NzPTA`TS>0CTw4UBp&i{~;@=wV36KA9C1vt$LFu6Z;6Mzr^NE$~H%gg#*0w9-)%1G1(a8BxU&*82cc*aYIeuFffP*)+e2y!;((Ps}ckJHf`i^4$UBTrt0}0KTFRj^moRdxQrtD)pm}=VLG~!P<7+uI5#cAu=vq`#ZW+x~K$vmkSu?=dS!9LNY9B}s~1x`7PO4QUCpox7&pE##cUvc2}eQ=*4a9Y=i!{{v*0#0Ecp{$N+eb;X|X94|1W2Og;_!O({r31CX^2ZlSKHAfVA=it*p`dCWE;!H^*3!N$a6JGZFf|*6D(%9V*>jhJ?Ajjs$CE|ny=@fxI#o(6JOIC3Ylot^a;{baxkvoNgLPbp_u^v#xotUVP);Mg!B-XYhgT;}mwb1LU>6ZpGD4Ink6#OEC}WwfpO6@IWpe3v<&uJorqD8G#AJU-^676^LgM3vEcP7EjNAj5D`+iorp~`k^JB-jbys@1Jp=}eq-zl$8N+(}bdmZxS2_NG3zc`gzuTjzRq?l=Hj{&>dJ;=Ems%r=8!CgLEMNSzSqP90te`bgVM#zlE4tbDx&MQ9R@oWQ!&``ljn`ifcyzSW#Gzc!(%3)?l=IQS`G`VyiSDFCIww>5s|q-^d|(3Q<SXSCa97SF^AjUonQCUI2FPgVLHOh6;39~{z?3@-W>3AG*}LwE-W}>F{KLH0ZnZIo6lg^7jOp3SbFPYAMoBF|RXBWhKNf?>?<t*zYo%i57nm&aqQypgU4mZYqDz#<8<T4|x4Rhw1pHZBt<x(k|1NPm7XvQ9X=XbWO2F*^yZyDMOXuu3;em#20Tm*Vy(^S!1{e_0Gy37=>RN&eRAH<tb1?SKR3KDSyw#k7p&wl0QiuVA>{mpu5#Zv>b?ur2p83I|_i_lv{iLVP_OF0Y0YgHe|FO+dS_}L6L#v&XF1#;|(4AG13j1kt(|lgo1>)}Nhk~ShD|i~CAD-m#i6_P{p0z>quL10@IT`=*;66brKzSfpHtu>2X5XQUcy!??S320a?vYK8IDS89XUukArTbZQZ?c@K<B{m&u#O1`Rg&onOQpt}2r_H!r|L&89dpPnF_%AV7P~9NQ#)DB`~EiZqT(Rq4-gNlsWuwn`){=t+>+8jg}qM$tHc3>=K36&U+NYg(sbdYl%_}sZfisl>ztJ)-0y}zv2T4xm1^Ltufsx8J4qJ&Ws&4*ZUtN6?SN!Rn4b8m7{P7GAl#IeB|lDq+G-V$F+rjw^q%uD5!$fTsuWuhi$Mdd($4UcgSPz$yo{0ZeM-+l<R0&KWlnBdJTVDNvNJ1^QsUbCZHf4v5?61sT8W#35nTV+HG$BX!f~eU@QG(3!@KJ%h|k}mZLxZ-#2EfZYg@iwwQW&<+txbBY{aFe1%NdxyVB*f?22BE*|u~(*&-graKGULjFl{HcBuxPal5QU(r-M6alK8X>c6{p0=Eiuz0jT-+G_HVRH)D(r=z`g1ON}4wU{lYott#auVpi@jU5iY%|D5Ku(}2M|5exB6L|5&ssMFq_^a4FF!a?4u5HQV%-TSqpYoxBM*<V_t=S2ChEh&ILS<4T8ry-0?jo*C3O`myiE(x+k9B2z_~21`!JA%**F20GquQ3?h}}T$Bt6(=&bc!Cc(PeG@IB2_{WbKT>t#MzZY-On&J9oLAizwKO%rT4Dkd4<WEu!!!57i4i-8lJ#_0~#R@cD|OzYpe?^C5sZ29U^H;nb)QvD~@^O62QyMf9eKbb6lM4ZGS$G>8zxKa(SP_7ZW5+tEvNVG#J>ykX@q%2UGX7s9p_=_T;9N=LzaFuF#Pd?M0`H?%C)kK^j%N5_A5;q7(LYh+~4jF+7hCm~rLpY!@l`m+ZaMHA@zpW63r!T<X6i6wpz|x5b501<mrfJGOe_D1Nr!kIF2Z|&sw?4b6>;3v&vB1H*F<bYXbxg1lvP!h^+cXe;9)cTr0)mj@4sQ~!0xQgy&wXWw#Cp|61a;R<p^Wz=*XcO3>0;m6l=Cpi?{+dS1QQhjn!bmtalW}z#<fbY`hN7gBVdGg%(QN-Z>isl1~qZZ;r$N6SUQvB<~IZ>Uh+A=!KfGSQis1qipH2iCtUmoB--ZEtgSKH`$MCy1SMr0aj|V~9ZE7qjfjf^_PJK4v@l0d)+h*-0Q-QLn1hHgWt~o6f82wVA@0PL_1#@>yTNPAgMWYluFmfHp&a==KR>I?<yrs<yUL`5mOQ~m0xJ&R<icqh46w>$e#`O0QQHX!ty|dms<Yr(pUmY=b|9RfZ|GLKFh>~3tPw8B!(YBy7)YOM$)1w?_@`M+R`H@-B1MLC>v{9BX(6;EeIKrYGK|rgBfi)X+K?7r=1@4Z0)RcmN`>bx$Ti3ytMSB%HD{Fe>nof##%99GqprHvwJ%$lhK3$GZ6Qx?(GXmp;~A$}r8&Dn?}G%6>jj+@TBnW%l?NY!N`6Ay#IOOECh<J(ng_=$X9^{5Tx6F!aMk}H@R*}sScBx+uZ5!}tS}JWDP#Wc_yoe%Z{vXi_4<B)e+ds`{Oa~D-e%_v9BUPc`Sxe0h?MKu&-Xh)IjM6}u1}ef9HLH!36g#=U^+IseO%rE8Vdlsi@^(FmpR}tU3hKP2owFR-$B6_?uT3s@or*#rectQsv0b&8#+f3Z)ip&)EprUdpb1P?pi@%HRBDDBKj}Zc>h!rgn$c~^4ms`dXKEa?zXbndW5~PFM`K8?i1jyFJcNEfocF3L>#S-ZYy4nO_L|0s`uB)B*p9H?|%NFh_2F9!sy1=n_SA~yNBWO<s*N}{lUr`vRQ&^zHlaxboMn6>IFLF;0g~6GGx^F3}kJF<B89_{~Yq<$(+Q*bDV7siD@|*XsCy5UYj)y@402EiOw`d*wLyKv<yalm)`k5as)}V!Sg>mlKuaxXnwxZ^DcmI$t%T;>^M`fg2Qe}Y5XXv#t&e`0bbsph;By{nHOcv0&NkJ*N7G=Y0f`h;VA8(I)&8jdKCmjZ}sGfs?&k*dbc5k1Dyd+N^yeg&bmQoFDaJ!pms}&44f~pnqLJ~lt?PS0fWf?6<!@<+#8BFVSBOOR&zHr4NQ9v5SedU!({9{k%*_w{=S_%x5UVsX9LXx^9lc%QR$T2!goa4K({U4z)DE1L(d2zyZ4`Usv#f(N&O^VQdc3<!z5oOxkfA%;4X_Szo4=lX)v`K)0|_e&wSD!-BSiW*U;Z?Ecs^&F6M10y;eK9Sz*)X_?(I=TQdXN(_?c?lM>dfgp?n!-|Lr#NfBjzt;BG3Z*xJ^w>zRm8qRefo}jMgvUY`I&<g_))IE}K{T<qQ1|&m^H|KAhtsufD5_|9hi)N}T!?UN`A)cdrQ;FM#dQT99eKApsWHh-$%-p^q1X$!Tc7mI59|tCaHozM*msUziyytQeJ=QXE;=YINUHirwe?J>)M2XlEdtN5GmeA}6F(CF#at`}b^qA7|z?)xxj5zimXFs&y<j->p2JB#9;V-}@(`e}H{;3WEBDI#!0*)!9Z2;o(tNjaX8aSXV0Iz#sA%rS}Ml&#JbCb*UTkKYj+lQ}`0X^q?SKHAvDFY;jy&T(pezKyNc7Dxu^@_S$Qw73*+qS!U3^33w>58ppfZ{Fiwv~gxJ2T`CL5Ua-zpoO3b{|FxNccUc@+b_UpS<isgX~C`<<6KCjmBLJG+G^C{xh9=_YwPpX_YV!PE?fxov`J`%N9c1+Wf=Xro8bJN;iREUQ{)ohJpx6+<Du#!wUz(s=T_?j`TCskCHZNiU#bImAjNi!R~5CNh6wM#P2zn{xQnD0Ud}Fn`Lu2SqPRc`KQ>{0x6R3U`?69JHhj3JmT*2LFL5$mCc6bL?S1XszDuUrq%~ptWe8$wN7FEfX9HDU3~^>K?GUL0i`UkIjmXBE(n&%Ajrlq;%Tvg?0K>NV;zWiouI?;;juv~A)RpI|3CWJ&V;&UFm!&ycE}Ro0>CRiQb)%0#xT-x2NaKSsw};WWDDm9Wav~|I~kVjgp@iPr38O-6%(iFOHc%_A9>`m&FHd8jLZMd4#o`ujn|Akkm7UCI;Y+KV?0VTm%no%gUE;mglbx@S~?m?z?gp~+s{FjG!f(04F@`Y>+K};G8rPJe^nTgGC(##B^A+(zWJ4sg4T*>twl4PlrgeYlRj$<ZNyhi5d%y@d&yI8#&!_7i8j9Wn>OAx#1}iX*nawhzVs_{mHYp87&B(_@y@-N`8-$3$YojxO@Czo+_*knSEgg->A2RD4<Wz<EwVCQ$OS0H)0!aI6$mVw(wZSEJJTPBP}MUe+76HtY#cp>U>gHIn_q_C<4?FNy0Gh3TvLK;^7mG$9mjJgx^|Rza~@8Ytf9FREK0x!N?m0VQFmY(KLo%(<zrS(j^H-(3YM33(=_*JQi%P(df?J?vfI_iSO8n3J(cpPwoo6lXz?goZmTosS`-<k#FjvD9#KWN5Z#*@9fu*7Pc=kbl-fpuntwblB*>=B8wMnb)aT<$Y&u;~8r26FfV{?`Tn)=H#KB9-7{z;KdQ0Aml!`Ch!EhjI2h*V7XP|1sZ8s^mZi<mSW<RmF7ve3-V?`UBCDymj1VSZ>1zdRqakfRLn)7)5d9venLqP#G5f;I$q)#c4Ntd#yAkL&Ik-6WML_CbmKx{1G^p|aDYCJXvXXYJAidkdJmL>BlI7P}`H53RN;euAUJq}kDj}1YBFhN`0E79P4uWsvQx563($@Ej_#$;IZ4Kjj~upSht)CIPG)TUyvW_}Pk`H|00JNARzj;trT#mi9B<NvHpY+o$90Ov?u887HEeM@bnIqO0M-|c5p1PKK4@T08(P)?_Vj@b-O?-k8o&RXYKU~l_OXa2N?S$&G%A+)e<QI{lk6*ub>2adYB%1KL|j6OpD+TJea3O^>c2OG(Li)Yo_0vz`n&0*J+$9Cig5&oblkAEuombC!R)WH?&^OBrc-;L9Q6+C*HoR-CqnJ?g2i<c~{^u)N7P1(~v_T#hcis}DdHdzrNe<vx|=!(C8+U!kJda0!K+-*;|n?}d=-ivu8jK1X4MxRG2u^%yX#jBI_g8sE^Y5-eq<4$dhtY#?Dw`L()ui?y-8OUr#;e<y*2@Jb%KD<tTN?G;G#eG27go7E_KNHv$%<S?boiPrGAS6h@bKK>+A=CF_?H&(LuzhhPie0fGz3i{o75XYUCo0IN6;Z_j5)TCp8{R`H^V?jk<X|RCWA?q_u{gC67;=EgOMfXXu|eUA^WgA_qCN!?ghQmyK?N?+-xvD^N?q+PN-8)0(*V3c6%D9@q&x$5rK3jdX_Iy(0n&hIh1}nZ6v?%}Iz1!P+Ns#tG+mt~Hzfw*r`MSx!|jIXU4+!4_CHjJCO8LGq8B9Yp)8&M>_l^_Gd<LnRS4~hr1Tpldt^2e9W=;6+i=zDbM>=Df8dKIrx?GYrefNKJxg^E>8WI|Fq^82jUJ!SdWbJ5m(9KhmNg(LUWtV4xTLrHMqtiXCy+}UXZnU|q{n%zEG2>(o}b77mtiWAg_5-N&}^CZABEHtks?^WS8gr(pbT{w;4G}9`(8Z1QC&<N^YqA5Tb<I*vhTHt04lR~n;>%9Yik`K><mtDzJeD<MNzp-4YynZms6&m0hBW&E#_Nj7Ak7GF5Yh{{rtr&`%d(6;lbb8t2umaWj#(m;$*p=oubgE9f1XgJ$4pin#L-LwF{(k9b>v46z6ke{{@D2jg{WYy)|SAHCoiQ8BWeUpdM+ZOcA@<k3k~{Wvib~BR)pqyR#X@sFT)`%YD{eOliD#(Xc6j|F!8?wwn%<+%Yoz><~f5G_qwGkK0pl`BXrsO8uG&{Ll4ebJ}Q=xfn1feX{KlEUd;qrG5|-Vf=owF+kOuAz*;@lBH*klEtvFcHu+MVpzZ7$#C^D*De^&bO0IQGd36(tv7pGc2T(1#7-MDo7?ZX>s@jBc5jfXn3hX)5u)OpVmCd2CB1SKzo(zoA}j@yZ%;=LXP_E{;;tk21Sr^tu%yF{6R@N66G(&m>Qg<ex0;KoIt<=3-gtbu)nhOvG}^V+-m<l>*uxe3DxU}fF!k^thJzR8LoD;KhtL3bqGJfVZA#el;WSne6w86n9irddRr13t278sm>yT6CcrviUM&pm+*)q47?G6$bT`a^@_KnLPrz;){^nqP}a~5{6ta>KV_m#<?26XCg!vIFO8O|{7>}W%LR%C(*)Cl_X+9MgZQ{MT148ZA56|14VmUaqu3!%!hJ%UIhYEfLowOe2nD^Mi0d+G%g7t|td1LB}JiZ+1>-lfL-ON$NuNZ(udj&1w8I|T5r<I4oEXS?rOKC1ROps*U5++XikXJCa~sDWtYc%Ar@3HE;BXKY1I(_I=r_hKu`+nA`V;5P%Uye&`K10qUoCxT=f*uY&tUD=^S+ItDbp_|tU2YfK#Q~t`B-CYB9n(i88G#%;~lxc}C1A&D`WDEph82)W#1pKrry@@vzcidesnC;b@@3WhyEu+PP@N#1s<}3n6=Mi>vPT5^AEE}mgpzE4<=CJKOIOo;g=2B@!E<qU@4P^qakXKG}&@q$*B_m%qCKyaqtgnVC{~e=;p-~CWcyBp^FLw^7(IPP3M>s}m(0uq12c&Juh4Ce&g4W~n7T-0%^*iKp(OG*iCaleC)nLTU0tKqF4H+Vktp}e}3byDA-48O8mNMPxoJ8VXqL;w0B*uI!v(cY&yF9209E<^G!6fD_(rNz76X$LB$PSBJyVA-($ka)W2YO$f8jvFdHsoOY?)pLn5W7qxoT7tirX}e+{(v?QK_VA5i<kWBA5Gj1vVL{u8x$6vIAEp8aU_e_kGU&^luUt{LK&m<eu3aaF>n(lk24bK)HOoA`H5QfN#OfwIAI$ZYbe}}uQDNwCznedKrW`7=aheH`6GDR@rSwxxMJn>!0_P^yf>izTt>AiB^IT4Ly&fE;$UF>s}QQkM6M<k*n*91k{@eE0)O08QRmbVG<dFYyDo1tO(tmMb%`Veqg4BFvCQ?$iy?j%vXhUntS4gBlaF`aG56sO0(bwSgVx7CYr$R)0FYn!%~Y_NqWb`H>a1<lNyCYc5kS}K9LUZaEc?A8zK%fAz87&rgO!3iLjrj!E6%83Xx=U8)I;2L&GQx&&kI0WFQ?p$kNN8B-m3#IYi+JXWaG!SXb^1D)i;dj@@d^uMQ`95p>tJ4zZ>+2Fk&~!^o>&l;epV_fexL;P6lW6sec5_d75L*^T{Q=>%(-xna)x}XcwIIW59_5r0c=A{RilSvS1?Pt+E9t^~F%y3DqX?a1R~{rK!W{$fAZ@r$fFm4JbQjXvtnW9Fw^>yu^Kb+wHsPuhP@>>gtKz%J5Hb$%+Dk4{|RGIQf*B0G6a!Sf5`dQT7;2S#xv-2+i9=<Z8*+#42%0qn2Ii(>r>}RR|EGBmli23wMHr*la_>ASFl3VD7Mj0n3Dq(n5agwZ6p^AWE+=n}fZqmKh{*;9%rely|h1DC#0AGO1*-fumyQuG*6g$I`rp;RzDob6hFapQU0|o$w$XLJlie!H)w16C1hWojZo(WbY^j@M#PYEVQ%OC#x=VnW-R{M1yQ^G<FmaGFieguSxO*>>Y{j6vR0jg)e#i9$=1DtTlokV&lmiW7DcM`r9$YDD@^U1-f%UoV#S+fFtSCkbrkRtZRo;Zb0((oB$^P#C=44i&*PmV*4EKrC+h?D9zUdEUN--+@l9nl?V-^WBvrJR-+na2k=RawpPqQ1jtYgy`sulg6D=zg_p_KMDh#3CvMq@&dkYxm$x-Q#SF8Y1>g45!HdK*z;hzM!JU%LS28*5{L9*Nlp``Q(msOaqvoWND=$g_Zs^H6WhS5uLLdS2XDiJpFht6T(`8l{iZG93u}erxl1T9h2e<^x10fpP9gC$FjgB1UeTH|693Z^$C$dv^=A<@#ht?adMR9!{Nf;8B8z%<?3csWZnzs$qxqw<IJEoFa0S2<!5p)IE%hh6GWUY<&bjAKmn#dj9;i$!#6gcS;wGq8SzKyb-!_oEtiP~!V1hg<sNXzkHFfJL$z65U<h2%Ny90FY}#j;(NOr4%(NGu_G?bFG}=R)QlB(u(uETPLE?ve7h)r1crTKB2F4|RccW*uhLPj{b=h2=+{T?h>MF*bcE$yO`nX#XVz-QW82C8HkH+xpmpIKpJ5v<lzbxiM1Fl{<t_6Cn<5aYvz&?%~YbuYQ|F1Y|%LDBgYmJv!Fu&DKI#E=q~VY^)YknEQtsEy!>wlGz(U5=TlzTEfE#Jm1aP#H$ljEy9o_!u)25mxi)ytq^Pifr8GsGEVFjoB$Q|sRIFb)Hei=cLVd>E^AFO97d-#8R*?TYa~t8b}7#YkwGHk@4u4B1RvL|Z*lQXf(@o`GDs}f?Gd>irBbI=2(N;Y<QdGB5?m*`#n*J#lBZV7J@2W$N9gRBUD6CZ8#C->NXhutbyI_m;3QrpWY3oSNKZI{>1_3wj1RHfb*Ke*`&+TBLnWSuP*k4T&-S`3;guoof4^fRFaNO2up?SJ?Qu;0bt~&2j>bxPp-cV`2O{~}x;#(xGRwam%siKA`FDL9kG}F>w<bFyJtgk*kG5F^5HPlHi9HFfBcr$K#rg=N`ks)G@B)qBqN0r8Nd$e~87(wB>2J=thN+@#MA}Drs<9?SL)K`5KrD8pm4o7^=%%tWP$jZ<{i8A#C}r1eid#<GbS&Q|MAV`k@NNfWQcYb<SuY$Qw)G*m#S6W&$$l#4W#Zf>x9Mhlw>8fMz?@Zryr~lC;yorS`r_=fTaFoGFwu9Uu+wJ%SY^Pcawbe;r#N*QgNN-To;XngL@UMJy4VfR;U^f5E>^gYt&sKZ=dNd%8z*XRvO01%zytDQWyx+r=q5VLaGcKKb70vsB-xW@2<Ho8Eq8;++#_Lh$m%)&ruzuGYV6<fi{|boA6P=a69buY)w8FZkLa9n($4`Rtv5uQ2Saps$8G^fz99kbcFYE1-GVb-1-Oy0ho6WE@qt<&B$1q64tRj$bW>mUom_oZ!ALP)6vhS>bvt)?m1u7y)KS`qW5`TE2P6)d)oeda{C^%ZOTUl_X!YNE&kR&BkzrxD{l+H5OaW^3Glr;*W}yUWLgT)Mc-5Ww=CC&AwS&HNwN=6D*;QG*r3of4wH3)NZ61a28T+_!@kKd6QI|o2N7Bqvvz2UaZq*$8K)Q&a|7=85Ru5SxA_ZJ$C|_Vjym#QcIQtHLm;&C_;xj1Z=i}S-z>JI$JY)23i|l_K^*veaZW+KwkZw6K_GW=dco#`toC746eY4(CDeQrro8TMR|Cd!E2%-Ek=XLK1%_k8eYL>Zyn?(gMP?W00;0j5+iUu-N1sa4tf?X1e@7zvQ2WS{<D9B-5Wz^j*vUsf=I3=Zn_@an97YHO3(2n3O87*rBHt?ZCzTa4K%0JX))dI}^8hVH{H_o@NSRWre!|<Vmfg(}3z2U`&ia4oVE)O(}H5|8|m06@Bf->smg|KVXR_r^?6jdkkKW&_Vv?mo76zre8lmxFeZo^+M6qo(1c-Hyt;_3UnS7pj?APqVrH{VS8E*K&T+?2)Bq|9l03ZONp5~68KlGop`fBua~QrTR&tR0#2n)%nuY*<mxuK*D%&NsROwrPgJk@k?*;~7(lT*SfCTmlalT%~dcWvO@cam5#9-p9mJIDswg!K|M7cf&2DIboW8JARZWFXgFE$fF3T0dNY18la8<3B=qqf`nn;9AIy7500~A3JxaM5C~mC-(x2OT&Hmp#%YqGcI=t#7_W~J!MXXKi}Ivk{aq|pHdwWd=-?nRMg_#Fui>i}>%2@?yY3G4Kdd}I4PH5zw@1bxTRfU`){LzPl0mSlaK7yNBC^%fS;a$NJ;zmA+i09fqZR=~Xa!xAZhl9Sfu6}o_Tqg#g%ZPldGZ{1Nv0ax`jl;LfiP2}w0eX0m!(?)2zD);%A0<Dh#Y+UTh@gTE-%n`QqG}Nlr|=Vycjpd)-+&AM!Xh26T9r;J*Kp}#oJX0>c{*BL_%07J`}hU1hKIY1?(SjWp-&ysFTo0n{j0qL9}mvVVKge<txvFeYymxHn>~5;fgkC3uI(&)?S_DADFO{=R2ieD~cJG-~A|<I5NS7Yi$pibsTn#G5UGkQt_A63Tu8D{<Iyzz}QkwQKbdamBvdZFN;<e@b6g4HR&D5;2NvnEJDn_bcH*@+=nDftoKto^xMSNvgd^OC%op=bqP4S>4tMQa_~hR^C?nCA|M{k_5mta+z>n9l1vBa6Hli>RTVw6y9E%W=FL<`)>0`hyaO|!Nlx6s3r7fYma^w9x0EuaNXdo}m-#j`%&_qoF9ZPr00Hm-ZY6iF$$3xi{Ux{SdcNlZEn?IPV?zilD+UQB=#=s)aMWa^#M2Ayq62k~N+!|jM9|8DT29uEQuY8sMAsU<GYb(irchOMBkBdqKRZ|prL<A-g%8uY*e5FZl=iE;l(w@OEh)5FJ6mn-j<X%-^?zFW(#mQRgf#ixQCTHtEvMOVd^!X^zEH26E?NTt(&sf1uoB?49&C6Y9Ly4e1XmnQDty1Eb@MLCW%Si*<#V-KtuoWvhSX(`QY8(QN_8oz_@XWgf=9g^r*zJ)-!EtU-ZGc90-?Dzkqye{UAi<@EVXVKt(JS2<N*i8$ubCXV8fyF-_pvGi+9A=1M(wky*x~WV}NNYrZzS>I4GY80=?^zwipr;8vUiz)%k2NQ}$$+9hIERS(!G^(8d7u`gK}6*>ZeVwp?wlAqnN)gknPBq~ttO?y4rFxQz8<hJ|FysFRBx)7boJItHLSpmc`(EAkS#t~MHNLLg43fCs^7K?d{9mLz`@h^f?-<bybA+Bz-Ip8b+Kb(5DSH|fcq-c(JqX`4utRO;%Krs|xQiEvOPm+Kxdbzm?uvxz~P4hDrhov)NWeb@Kta5|Z9^icqslmEWEJ9qa<#tD$bFDjpl#K6j@{U%IxC~_k5M4tX&Ao8pzsgj=TBNUHUI$^+lJt;b62d>K_R6w}dh`|!+<BKthvlFU?!PDtp$oETCS}oo>>|H@&8`NUdc$V#OwR)2T5VA%_Se%J~o2HqB!Z&S$?0FZ%?$eg^yQ|X#UH`e`TwM24e#@Ur`s{E1{15-y|C>K&<^KCX{oa$h<=BMlu0AbGZh3d_)4kNSOU^b7?qBsyxt6>(UynfvYMrb;FA2MF{(bR<vQE#$4KNV~J);k^wp^LQK1kx4gKU*W5Y@}`u1RKrDbAuPLYT24i?wa9l6znLWja8e%*7afq!z~a-g`rwDI7jIr_yI;W1DUpRF<^D{|T-1KY4^;4XVzC{91kY!Wo1c22mwU)B<WT!<IpXhT&r8?5A(1wB57*yEnUSX(^@MbGDlg?X(p7v&8&gV}X22A4=;^WeuQG!4b}f3V1XCSq6~2ceR09R<e*~UvGnvo6c^Sxoay1(inMw#w_CTg&JcU$R4Xa-k?ex>}L1E4VIZka@j-=Z4AZ@48dd?uUL^?4Xm+NA|ugm1`aL8EZJ2(;P|~GY=B3HRKl96V<g3v3<7&}9(>p1j23cHorK_Jk$h;iyJ#lVtwfCF@_oIy(poWVElyWXN=`mXM4FSPBVr=U^l6328!-W(MI&PTf<Pm-S94$!Qh@m&&`8<WgUL`$N0#NR#2P0}02Bd}FaQ)76bVJrfHW3KqBxBMe<HSOo>Z}UYhAlADmx^(0g0wa#~2vo8@`iwLFa|QUuN9+c%WO#ge$b}!`Qhf<qWSeb?Q~>NXbNYkSQCuhz#0@?O_IxjomX20WR<*zJ&m7&f^cf8b$>Z4WnfmYftfsqBFgc8_J0FJ&3!VoJ5`we<)V7_%k~kDZ2PVWDn>O7{4`H;|E<TE8ID%p&?7qa-YVMon=eqAwRvQ%IA^TK~#suNZqd@Fd$OsOIe9X_!@2OdAYZ_q&cQT79o~9x;Or(6c2tiF)ar6ia3J5w3%+90t3>1Ut}kUt@W2=&NA0NWeu(c0O|s|J367Yga<jKBb7k2!Ljcxgn>{>#sG$tJF7XlkRRyaSJW!hvylgOQ99madJD(5oBz^%BNW{5B6NP17jn!F4hVVbjm<q!!lDJt>Sqqo&i2&qfm2p>eZ^LvT&kAAf#Z6Ry4jd<E_@7&;o~+nOeYerAf`H2{&|y}4yx7v=?eo4xm&reFqw^EJYwo?b@JtBnt9^(^2L~fIyVdItYwigXafG3>mC(t@u5!;zEn42t^A0qhmc7FMx3sQb_M_*x=VWVKTie-UN*uZt>lWktREHYoqWx*<v-V2P!7J(_F_C$1g{a&oQZatJ>b%>bv1@1((zC}?VQi}F^|F?4lQCUW=$l!ykHi?GvW`LnX#wQqLTs^8#)UV<V>tvG>%2O#{}FxUen&h=&S{gkmW9bUq&Of()($e0!)1&l*FYw{eWc5H7Uqn%wZAMXk%9y@Qo*MerXxvaqPSEJaub!`G}Zp_aH5qGLdrvr^(%5PJaxUWQc0_%5xrKn`-NnY>T0$d=qx*2#Amd(&<%G7P<KVyMjD$-2`LnR%)!@G($ruD5Yx4&i6^Q?g$3NpeMHS%O=&K<g&3nZ5JQhPgyf3tPI5;dTp-$-Nu)^;u>F#;C`X2R|$dY6Zb4d47`5QmcXLSbM|EAUAc=0Y%zKwtToA6<IC6Nn~z%>wV^?py(sgHt%GW+;!=RxE5f+xD*jKPqgG{E_3>gJZV9D1%7<Bth1P<Bo-heLx?5grCw<G)+sS!-7IXUBdv(`~^-YxHZR$Z0!duS5Kqrb+Hq#`%Tqs*5A{(T(9hpi2C#)=|*j%aJMKlc>Iwoqk%u>%vBNcsvjKP-QM=%ZhyHGYxzJe`kneM2N{no=DhL;osuLyvC6OFBFcgnO-BSyWIpE#?!#F3*e3dxYKHw9sAs`4#|$FgSxpPodWU{R|J^C|Y-dgSv!HH;dEfR<;0a{ODcta6OQLc)NN=A8t$f+fG6lLIatt~}bY)W6>miAF;_`GTY>T@TmV+XI<*=!FkQp;m{sz~BkcWu2Kgyz4WzS}w`gH-nlGDxh~^0aT-)I5AQNk6S*<LC0BlsfJPGJIBy$)v*6<?ReE+596VZZ9-60cXV^&Rr$8;RyA)tmDYS|pEkHV8C3zkaQGrkW5{zEu2L-4<O$js(%IxNRmeMe=sT`TQ7sP;iNkh#10z0XWp%{xSPTfZv?T@kT+IeQSyqR0<9TvR4+u)`D>6y1QYUU40VIMz1@Y2;*KQltyQZ?j+##h?FJZf;z3&5QlN$A-8~o|P!gh_URZ<o882~+ei1UlP<a1;D&2XlQuFKoKVvqons>JDO3%|S^%zGWnJ#^rh#oUMwlx*B49J}kuJFzxQgCOvKzavif*oNLYMlLGD6M$M&40<62_{<`J-^WhVvL2mL3x9-Z8ZG&UsGsSJXyp_)O0K;!@EHUN*70n}qa%}7l`$z*U!2>|Qy=0Em1uQfauzX=VwF-?c41<|(j%dD08_?DP}^sm*oY4vH4t>w2DFxm%~LetL6ub#3v3Vnpdn)m+QP&RBQs!!A{n!U7L$$(cCP@IzDQP;d>Q4Si&*!kuk9S~GrH+&z89H2<I5JFqIB(CI8Y;D+-3AqxvGL$-nIwHO{QstOa7d!o{FFr_5y$#XTy!3yrE9KlZUMOQU63-T%NIVaBYfN|Mag+<C2=N3C9O@9*g~XD=J6vF)}u-nI}x{OO?Fa+Zr)+6tCE(l;R0+&7$kC0HMV}@cjJ~lW{tk&C21o!tIdMKM2}(+xqw9gJ*!YWslnnwV?<hRo!l{8qR|Q-6-4K=kn$bVnXA+3uy^q+PT{VS~gsPHNkEa@{03%vy^jb;W!udNY3#W>dm++J%I(9!xQ4UA;&kbwl0nxpOa4RL=Yl8(eG!^I*g4M^xpW+^1flh;d%!WH1AwdDx=ZWdENghYwYFZq~OA&3)>*Ws0)SJK8;IOcB?&hdLTAdkSo4TK#m`(;#z3*`=pVt?y{wH>=KTT=!jzKl3&}yfbVfV%ob@RT1HgY;`M%E^&u3!KKEwI5-;2K<NW&|cYu3IpyQj$j-d4<)2x3q$?c&;jj?06wVH%<&9h#hss{3U?~gQ@zRUQ8V0nv5-ncX0T117$yE8==3}A03P&;uS(ZVrHX)9o9Dn0D40j(8aO=m}QU)3hqVqrd~_irXzzo#^$;Ut?+smEVahv7@lfL*oG&8LQdOH7S-o3RX`KG4yL?Bc#V@^L(IQ{Q({j-Py{eibxKgaYzM;b<Cbdu-p2*J2TDj+wTdc^>eVsd_M!uq}u|l`5jE^M;^8`np^lFh@}=ZRu_y>nW;d%Da=g#B2fq<Wfd_-TF=ej=BR(JoBIobccoK%vO~>WZXlMjYF!g+RjivwRZUW;WRRPAr&J1NZbzY(3BLvRlcl;{uST%l?TxsP>c6cHK7OwHtzrk6Sxg^-0Wi#_5GN%!dbBUqIr=@4(C>AJ)%#?MbAiOb7Zx0LeF+pXhd`FW$x<1LXvDn>8PGJv<dYP@ligpdWQM}JWf0U5DQ;P0P{v?Bi&bC$i#q-YoT4i8kG|yd4db;hzvjYm7P@RqZ_kd8umPK0AcZ8h6`TLdx<B(Z@{@~2^jcGHrks@fouJR9cJ_irGHkqg^4KYoEyjoh;WtI#|1f=fkJH@*9k%JMb=_6#HXMfPu{ExiIr(RNh13dqaj|H4oMH|h&G9i<9k@MwMK{S+>vmSt7Zao=z_;rls=0IA+3_QElh&T>$X#o9a^^p3Yu$<yM`FUA5r%(FKLQDa~e^4xF`&gJWNtYdjEgP6zim0OPc|$NH0d2%WC$bFyk@6V~&1FT&xI(29vClVz(&*Y<i>cHwB=V0UE)o5THJKJU`YBt_Ys*Rm*$57KNu%t9GvetkUcVB{$=&cS0<EI*AFFdeK3sfc6wOooL31zit|f0aX|h-9tbr3t+@w>(eg`amX<53&`@g_ER)1`Bmt})@WAQcUz6?j}*p0Zft$X1oxzNyi=Ju*;jk`gbC4saU`S@EiibIUSvy0G91afGF=b`cWi{FT-+<jd8msB22a#J;G`3AJfj$db!f->rU3(0d*`wKto`)1h<S)jYq^J(=&NRPGq6E63p9hEdSYA#jOfzWt6&BVn#WfM<3@ebPWTbJ@<k<r+^1BD%4nrqpxl=@o=^w3Qx8TC!xZYp+gQp}Ap4753V-$ekIA36YlOxM4{ZSh8``8sfBusCk{T(#lVJ+^6Ji593t0=%FEx;V{f_Pp2x64oenRV-#o_d1{}Qoy>G)oc*t>EoB5IT8rYy=QCc<+%f_t&71@>iV^p@FTsCsk5%*v+p);)Mbn5<10Y{qBGjW1uHarMB%6)>#zI0na5#w-sRueIIbKs5(2!)m+U4G%)FORI24cC|v8{ICW0ZUaNFUwDQk!!x~*Hmigd;hFGYuJ20Oii?syOQDBl+k?cBP9~jdgpFp>Gu!TX`Ud=y<He!9u92KpGmV18`bP$S+~Wy0VPwX8vRqyBye{`w2CI(Oy7RT%8C$)5Jy|E=TdwO0m2nJjt~=#A;|R@;lJFvX?jo~yJ^S+O7+ajPaR(GlzKx8tm!5y-ln{nZ#KsW&{8eJANj_xWhx|<4jSVa3JOCFpeGavss>0?|NtN_<H3oVio^J;BeF{Yf$&KDdjP}aRQ~&S#xIfCg?iU5I5Z$=UZBv}zj|9l5|Gl5S48ayRLH|Y83y;l5^!)`FphmA_ZI37>;71ugN2F7Q@HU6Xn4;36v4%##UjZw$N*9n5sY+)tBU9Pb5@nf&jUr}I6iG!u*_1`0HA`5_0Uj($9hor#F%R*FvYkD<#JRcKX!6%+3v{^&N5jFe^$G!9uFlG8g&I_v-fGA)&Uray3*y0Lps6Mo1__`g&ier%(sq<3yQ<X(^r;jje^3Lr#d-oY<grH@XU*`f3^nk@SvXKEO8=c&6yO{PH~DQQDU5Z-Guk)YRfIi2kTIP1z{Sz{1K=<yd?U$hEwLVUxz`ZsDE8#aTyLOaN`;5Z*?ayuw6VbjKbmVY>GNjT)S~Wwug-&H1S@v94!pd%!X(IFs8rR5tc>~O+Z^#1(Ngz*k#+_YhK(ZqJTKuAz*4-c(>XCWlpHAx2RhP8c@aT?uC=86>Yy0+c1^JQ!=-2OL<cd~P09pfc*SRWw-e-+)78KZA~&%#cz|StjiRKnAq9cqaOR!ery-r55=i-?&TQckFak`Q^F=ibaoS!=m%0-fagC)@==5YDVW&<i_Pkc_88{XPKmQxm%svp{xOaTL3(4x9CnAnYsaIb%!^6seg?@(@%I5_e-pP%f{;QxTK6R%FGz*8p&*)Gn3{BuF(PL4v;%iV@lyWO3QQ!`CEf78p<2?9SBw%6CLN%SUn6e9yUQvQ&8fh_&dkleP<z1(81LxIZN{h%~_*u6i=(fVqO64_4@{FaxO*WT$MLP^|%3{WEZ%$Qk(z)0Tr+yGA(c1W;@H~ljW#(1uL6}SPnqaz*k0?|PV_jTgeLecPBCns>!U#e=h_vyo7j-bNdl`T)LPDze$MSCr;j`GR&61(#U6yzN2*;@@AfFB<)oBmA0EykxXDck=)1RBvgqm3DAX;U0Ql|6vm&A7&I}bBLV$8`(2TSve*>A+f8`Pxd%Zo+j%AYHUt%#k}D&slEN}%hB4s&e2h_~meW8#uUjZIvDnk^Bc*rTPKcxQAVeg{&XNv;Ji^77SUg>rVj3Rz@Dk?l<zyq@|7ckyO=#%G^`J}8x3hinM>@d5|BU48!lWFW#CXdZLeUXFnPH%HTcY_uPHT!aXTr>$OfUi?Un0y+@Q=1aUjnQ3~I9S3GX^`%;9@_Z@CMsgOL5~*-1(S(dI!+$<W>`qtz-L0v~Ib$RkO&3Im=z;yHsfSjNaZvp6j)Jymdh7yI&2q$pdUs~}sC>e*cP9T(q|g-RqO=_OWcGaP90W-#*xa_OeTimA=pXTx0S=|n4YpFJ2E04X1w2=H9SNL95aZ?)e&V95Z81PaRh`K%KXsz(2o62Ni(hJxz-s=_QXe|uU;;yEZL*HDiYoQEjnyL*0i7#$0ht6FJxp~)atz+m_pVfbk~E)m)s|x59}|6PU1k-tw6K<11zWrwKujpYzaA*CCg6Po$N=&WXI8vh$1Id(As2tx4olLgY1$B$fzy?+LYB1_pbr5DiE(VWzcFJ(C2&3Ntx+Yk9Ot2bQw+7Fhw^c+Ejs^-t4lzsMvCg81KE$=#qyGA<GX!3Q3RDEh6L386-Sc%_wZzPWK}CiyGC;=%-bpPTa=|L{CFGWqJ582j`&&ba+4~>p1{;(YzW5Uewz6Q)~k%e+!VOa$f#>)p?vCiUg&kyh!(&t!5_yNu^>(Y<1>>(Um{kjUAKKf661<1lQ6bmiZEDf=fkdodKHCHtXI*0nD_gk`7zr9Kz?21mCA4z3P4%S+)q7b0EBGLR5Ult-RO1V;Xq?ez5)a}1$J;4;>O(NyeMW*OGnmAP4nYj{wfHeAD=?Ikw?k5TxV_sZ*%)oW5T~hg5q?AP9C%{1)x1_sUnQX+2Q^vS6f<#g<Y1439(QSyEZ+pXff_4GxQ`I`4nIRFkl4K>{w8IZfBi%2_V3pGNHovHNLWt9<0W-VU6?Oa;fj_FxVk_G57IDm8@HcSzgoxOi+rAIHR9EsWJJY7{5d-MN@Wby#JC3YJz4)5P630tudgFFW^30YTR|7@pD7<(g@d<7*gJxEO3&I#~Ld$swpkO^1oy%1uf_g0g~ng;GTm}KqoXs?VS}1)*0nl9ecMkRO=3*{Omaz1#A7+v1W3ym>0-PJWT5x!v-HVPVUw3akSXA`e+5<@TU9emuBgxG~B}!dGU{TL~rq*%whv++2cd<mp+*El#Sa-H$dZWmN+rtYXl!XQDGeJ__VOi8(}rq{eD9By1<4ChPcn<T8?{7wGe&LH@VU>)pxBHO%|85mhmI67*nOX7Q>}JLJr;@y9HifY^|sm#R%>|CPNJa1We~dM{A$nD>!R#aXbxX<79HlLl7hUapLVba*SHc2Dy`Qz-U?Gb^6KOKHObNoFqd9x~*tOPLH=lFlth$#w)X+b{B~FYW?MY16ux1O!7BHRQQm!V{@HuoQSyt&2=xT^#-SopD76keM}(0bkfnz#FtQs!~5m8R;5g?_!}Sr|MQ5uiGeGhh$}8eJ4Eg^@UqCVtT)v0mO_icCYb;r9sIH)hoJ_Aor}Ii(7(oac-=8(@z86V)tFym(2;#oj+~KN(|optj`ClliF+Pi*>Fh!-9t|_wxTUlIz>}aS&bfC*Su5WKF3p`vR}sxfD8wMqm`w_Q-;!<3w{)YN2?={Sxi|VRLg-pCo6K3AxZ><UEu7XL=x$edja7ThF6-?Z?sZgkv`ZafPmHfk>ZqwGUZrNK-la7W*?lt*W{*x_4DDbp&bi-0F@+Z12eHJFyM2_l3xbQ?z+}1TDx|^93yY<LV0p)L|2}$G2k17_>Ik#q*;LPa>X7jtW(4PoE<+n5_8@^VIa2E^~e2(RuQG`70(I|ed4C7Lw0@S%v9mw?hBw?051aaJs#!?8of!(qYgx)k66^iJW=gOsx|44f%8kqQZ_zT<gs;B{u=tn9kpYDkO`ub5(;Pu5jq_?6&xUxMb;qkhZ1VQGrmB$*@k3108*fWc4G3*In)?c?i)v<Q)e7S*GKC}P`{!|Qn&AYU)L!-b8K2*%5hu+AoREX3Il8J62UMayX(*TB;F{~onaX`XOpoQAP#=wm20UQB4V6Q^k9WWQum|y3pg_-mAv9I=Wk|APKYz9Ei9NFR$%UAWx&lq^2S%;YL3kX<~Mp?4i*ksydn#XsyGRbhaHh9rk0q7U(SMa1i;qSs@y|BH{sBXP&Pa6tOU;NABo<{Ey>f*>JsYyheX^k9dYg8`~rmpwkt8a-ymv_Q3eESKs%t}!LXy9=qmkbQFDwDYSqKcIFTP|fSSl%8<5cDXvS3s;qGDoOX6U>28ED-9qE=3Q)5Cpn}(9NnyMgsdx1uvwgCz#-yDz@UF3<G8zDV*69pEp*)m@s<`V6Mtj%<DGNB2i7UH}^J?<0~v>OK^;WAS2NOl;B3oStsaDY}Laq5}NEN0e-3+R3JhGsvKBK}NKpBDG>bQFjCj3!(?uarp1RA<r?+KHMWaJF8*QL)!fvrc**TO5+&(ByuwoWgb7nQhIMZ^oWu2lZ7gf-j~T{GP@534ww*GFrKkAp(R~ov&J%u(5S_bW{m8Z!AnJBTg`6!1AaNSBIr9p-7RUXg|>S!VW0d$xy(PBFn!5ZJ${=!ibf2O<WCsEyrFBJ7bu<D}V&8^xRW&D;T*=R>N_K2xt2WQ$(!K$qT=nt`e?#$WNr5tQ^snPc+*~M4^+m9JpdvdtN<cdIv0}UF-HISYqRFhvtKAbxv|}^`%l7RWA5^#qONYQ%eA3Mbco3j4ht|xI=oNZdqs>RBDGfD-sCWA|W^q$s-3!g<kg@&sHoo2S-z9v5;ayl%y&#3N{DK>hb1TY6bi%XE;$zdJ?fc*N|pNo%KGSqdEB-@lmsq80W^%Hu-_Vj!wS{FGYP{$)d^mj+kVQ2NgTuMBqTQ<-~?nB^RnYGpu0T4Y6HEWm=Tq*iKt&`{~Zf2i#Vd%U=Rj=j96EnYnG<eu{kpO-3pxK~m!+3eG(!nqI{MvZ2c8v;cuHbcE6mQCnzGi;8LJRxA<JyXxgVBd5PqbVLO|(n+O^Qh57reVBhD>}GVCNL#;hePuwEDy0`|q!0mXh%MjyMi%w^lqej|VepX%H*|Ln@-wgheBKe|K}LQ9)hT@_v95LT8YFRtGXS?SB?W;+tP{ZnL0D^nzqfq7e~ehUZMH;O1ao4PN}UrThi051P<}R3g7k(TU;+lFUf0!isbV!(3=oEIq;iU|_BKng8P!|XX`{8%QP8uc16$upC1mUVVG?88m%gGEY@E1*?+w^z_!NxrY%#%(h)$xbSCO(xj-VSMl4uNXhafc29X}CHUK#}pn~TMo8ALGEr_ac@``r5zt{!F)9-8?zIx3a0!4T`}(bdmPtcrN@fv4$`u#<&bbqOdNuvldRv<G-a5|BgWeRpDbCUF~zCVzG7l5Ay}M73p=-rwf#jqmFxSX-sI?f()%x)$tZBoH3}>m$4-DC)D(5wI{kO6jl0<+pa%3rXITJ`HjIFQyqn7tJI2P1XMQClxjwEWm`*)?4f$B*KFF6Vt9MVN0@f_x~uSc^UWia42TS62hZx6sEeT^MTPz`LwM6ou~h-Qx`&Xg1|NH^aULL;VfdoNxeP05tVks`*{hZ4I?8TqGkO9h9&|U)IxD2>8Rx9iDzwwpJM^y`WV0ii%j;=DPWy?7QT+egbj<I!P2bAic!lVR_!*wjKhYgmvziWBiWw+eM4q!ZlpK-+Tok`KWGcGn-77xeZ6yn-V2_5tBm<-Q3sJfwf^5HEjx{J+i-4usD7A-voGR6cu;_@c~={@r48NnzAW6r=0_5{owyC@Mwn*WnIx$o*EKvh`+3Dz(E1GWT-)+GSvHOI>DqMTsAx9ir<;KFhG!g=KTh#xXmCZtq9L7PYLtwL5uA)tgURLrJsDU5L3Qw&W!(EKIQEiS&{j`E1X5pC>K}23`_zPWKLTLElQbdZFi|HIoekz<r^o`R)$w#P)p)8R0Fw}rcsP)csJZV6PTU2Ah$;A=W%5x0=tX^h>Vn(GzWt7VKBu-pw01H>U9zg|zZWkH<Sm2o;=fH!&~o_&vQD??Kql@%xsz+L|EKf@T9=-rCUXj0=*)cB*Go&n{CtyP!9_}mr7x7>wxV8AOkB!EbHJ2cN^~raj3a;u{jn<B;bUT$B*CNG5vd>m6?O5{otzAkIJyR{gZ|bw3{m=nF2>nUFSFYvH1|$P3=#uXBSKIKt%t*QixLa(I%W|qofHL9nIl;JCk|@PWx(|ty+1G5l~)u$K@&gJCQ~>KC#AHHovY3>atwtYW~&8PY}7Yc5p|{w-#Kus(6f+p4Kskwz@dIJoC1gygY@`#6B7xJPqzQ*I-Jl)SO<o7B;y%LsgCaENR_;TK~4=%Pm+E>HE3K9SFrZw^R`21tR^eQiYAh5V`}Z?i0Tn5w*?ltOdk41`v9i(0_Ia>YL{VuEJzx&;RE>Hy!6j_9Ix~lbEAPcaYjbPQcvZWKNj$A<B|a0duk#j1~bpRpd)35)%I?|Mw*UwQNas2<(>vq;gOb(m)||@ye=#X46?tY<Pad~RMaL`I;B*sjp<ZO#&?H@;`~XoMFEyH4@^=Tc&7<c^JvEAEj33=Z=MBntxOk&C579NE;VE)-SGecOew~=5P)g00)c-s3Ht9bFn__*|8*_m%&8A0ysIrlctj>zy%bQdAyX{)#})W81i);}MKY(<<NY5CR7~%i_W_Q`MQiX^X}d(EdzlmN$e8&s!pw*TOdH!UI3O%P3<cv{Q=Y5t;Z!X*iGym~`rcj;V)SLVvoIDq%(aSMO*Fb9$U#}1*Oj7CCXb)%lq$;mFqmEgr;+0`=~qr&+(~s5pi<xp3y9`{J;ChjeJ#d+x@Cm)PUJMtGE!dOTPK|su3(+>#%ZPp?Q^g0BqQ<JV53fZ(^IP09-z*WvIzoKZjMQa4t?yB-?$&JhyBP@xZ_F24QA*m$^E@2{qzndPo?10>-E{LmIjd`IW$st?1ZM|PL*IMn!&&PCqT#%ii2aFdR@YA+Dq9ST~RXxjO8eevI0}U?b3$xC-UCN4ELMO3-_v$!p(MZBRzyCEcAgV=Jy&U$M|^1aJ0X74-W~2xKPSe15vv_xe4#hY+TSeVOrQtL9Gb+8T1Da2QTmpBLW-=LL$uOc`#7lG<}qt)YP^~%ox+Hu?IWn>Bvq?nLil?A5O>)`;j)<MBB&BjfR=YGZ!#0Ln~!93sUmQQ0fJABE_cg`-_gIxdBXJqLh{6aH8Re_YU$RoG1uR<B$&&RkZ9p(gZjRIFa$#$>T<eQ<d5n;U`jmb)>N)73T_r=#J6av}$N_N)t~8xBVq}Wmv7jGX2bmaAv#3_zOg!pvB@ox)tI3hTu!0#M1HPf8#4>)5?LJowm$)!qSGGD*Q`Taqojj2!{YSoX5z9B}yZIqz(BE+holZB!o(|nf^{7??vNK2UR-8c(LoxNg^_P8z$_2-Mb+|J@Fqjs&}hOU+B~ds&fT2&qr8zd_T7BOFM9{cg%+F4N0LR+V&EZKrR89AEzLgF9!td)6r?i8g_o;Jc)frhRNP^lbks}JfzS0;-nwz@16hh#K_OfF#$E^yu*b8`RRw;xrX8F%o4B7Z%kJmf0Y5FRDJUZ%?mLrR11Z>?WU+boz&Sq>iRvrPSNQ?dB_@j={X-~htgpElq49moM9QTt~%v#h}<KAude9J8t>wzn$@HN?Hb7-iRZhypw1XXo~$*aWp<Z<`~4>4QZ0@X*$MH|UnAXAI`!+Q8T)tzMt7YL2>0f{@j!f8*5wawm7mwKAQ}6dsNGpY!?OaEuizGxOJ>9g;O!(LlKiE!#M~O58Oma_YcozOa$>nhk}MnC+K+sG+(?`XEA_Z_kV2fvyE_^`5-uv>Oz=hOST<U66l`4@6p9BT;*5?ap2`huP6t?Z>EA;0DH}D^l-r*uRoFoHMZs?xir1v46&|)J38mcm+LTO~HJdl0fF2KuI}zK0axWS{Hd4`Z%DWE>u}1CSsnK;%!-%zN@Igei)p#&riVpw)u(4oW5v{xrzc5Vk*`(G8!GEZ4MKVMZ(0w_C*-*p;IUeu4mut`k{wLOia@D})JUWCQH3|^o*7oX>GbB$ZP7-eN{P5T)$pPY=?p(kr3UCfTRa#<ePRj{ZhgHPF>Zh(A%q5%Eq7=Sq675k_Hcw=b2zNx@L>J%48H>U=$>}ER>cl0Ck5iH2Bi(um$Hh%j%>+G=L>jAUB=?+_BPg0Pe+O2@6HXyK(Plvujhw0)suwwf9O}?j7M>9qPMjWdjcJKmYe}n1FH0%VBB7GH)FuiKVH&|ov=;(aqL%&Z;j1bb*N?TRg$#TrA?c46!ms&V*1T-EOmT1%Jm)WymQz{--0Y-{H=cvf6d8R`JNX+*4)m71eoXSbnKEd{5w&~qxR}Z5KZ)<dgR);r6perp{upSK12X`oBO|edJI1QtKy(iUv!ca==oc?5F@cT!jx3NSvAhvhsKQ_j0*E+wP6DPLwM(kkMW5aPvA?X*lz7cFRoJ4(T?{QT)V^k4b1lFLHMD0+CWKNQobY1G16??0h$M|S7`6Z%;$syX4m(5Lsa_!7{!I0O-tZKsTQHBue2sdelMmhy<%cd*q&=-s*y4A+u<0&|^Pr58Y?U}TybwOmbxhbyJNA975IsRdC!;JnDR?pk*szRAm)=C#(>jw;H{=Z)N_hczmcBw~Py0@i>c#_L*DFWVKYTQaIWykOMQJ%d5qHG5liPhTw#kROEvVK^W!xE+U2Pj+MRIMmo7Iq)Gh1>`liA7fjCJ;jRH*DVkBozp%te-L0NdBaZ}CCo#eyAtwp}Y@dr3MVjUK;LXmQxaV=VMWGkh(a`X%e5_<_Ru{^FNr)cmIh`m(Fr_A2b<cTw~c&g3&;1t@*U0&m0r919Dn*fwpKSI0S1KI&3DqR5g?a1v3=Z+-XI2)bUd1B0m8!wwOV7a=G^Ht?jK1=*u$rGwo|4rriCa!jf2A{~E@{d=K$P7sw73)JZ8EPi@WUtM-NhL2E@zcZ!qFGMFGVxc?kWZOBmgJB~Ax{JD}0#YNa2==Q@=%(`?3A26Sz8$s>*|D+hd!|#1V@g0qm;oZR0y+h5Bf$~oA9IHW8wKEVy%^?sf(NVuE=YQZLAYQTzF7}2?L(eHG$JY{F4Em&U=o@WyixX^uU{SV%D-o|8g`WC5e$Kdo7HeOZt<!R;x~PLLR|efT~BHO@8oDd(*8`+l-Dpfz(SLHfBRXO_QFWy6)5xa^y%5gT&praGIv*9fsRRuWOr7+l0v%{gkGK{5HMQFD<uQjCPR>(BVhFFqo1A?l%+#W1lA1{?j^yXq%!X&1+jpV60kR^lH%&#+gi3!^8VlCf%}F#t_rr5GvjccV)jWRa2?{ItAWb>8k1NQ!Pv=pWB{fMgFu~l8Whj2OdKhb8c#>RXiu8#c;~)X*y2B?{e-XZ<GOk|KwFSAq$S4tOnE(4Rc!<=OMIm19}Yxpzjdb}-q&2$p_(gB=aAD?xaw<;H6yROdMP5sKzqCiLF)nWB=(FU_-|3DJ$L~d@CI?`GiU3MkyuJYXKqygRprp-z<Fq%%dNEps&_BaM|a)1RS=?E@bBS+Ou(}3qQq2Y+C1cp!o06!3t7xzppm$2yw*=FQ<Q;U#BbG%P2taSNYE_+fHMZEcA*x9gTQGf8+1W({yO=eC&5*nSWp-9TI)3DX74BG%wMBM7@rAN6?4j)+4-xR?#i?6H4bh}gt;ZP2v3y1*x?p(yrq0#k{6sqGI5ZPp(FpbW14vYg1pQa8ucsCG1^k3CO;Rcw!O@rO;}RwSB%_mRb)n(eQ|)|uTaV|{(qNEb*dXOBWWO{m`emOpMnK#RlsV!UNCq0p?1%~FC$<k6BaD4awEsLhaC-G99-;pof^&j<)V<PG@&?1!+38A1E}9;OxmzMhZzB(#-d9y5M9o*?gvG+@3jWnrrg7IZ^74WX`IKRCfVd%CK{wd%Z-BQ&)lQ%5y*|RF`v2u$<WEykuv_a;L_BG#*ZSpIi-Cg-lL0*&}EfLhtn`b7=f`0iOkIHQeZTrZ%tAIz~C-)quI0y7#na-kgoT|qGxlSwk6u}=LL{vvys0a^3t)x5cF#YJIColp{ALPb5u_aFDga7AWoF`Dz?v7?Y(0x?W%o}h9<LN#E$A)7p}|La1tFYr((3N(>htR_W)Cu8piRyR+O<+sd}s1y-mGebUNSOB-x@?F<BCgaXs|@Nfv?8bt3cC6tKcJn6;}JGhM*_SJ|g3e*Ws1ap?c<R4mxo01fBK#OW(3U6CAy?r|zZrTXfm##S}D2ffFrx*uFZ(V-kw!l@P}uE`4YPzu%n6!Ojv0(5Hxhta<{DB8T#4<$=VW!%=DbJZ|e%;MnfzFtDWDv^tfjlib%#?_-wURo0M*_bsKUXFjz9-!7RTo~dAk*TQ)=vu^qr3AT@?hqz0&%nOac*H3ROm)-7<943RVVXvY8`im^#*RCgON|ncK5dOwo$ymk9?7!UeT(C8iv*|*WC~6jIWZ4408pPUInCR9UO1*O{*nsF?!*Sl%YJGyQ<nmr!Y;H1$O4sE3|L253{5-lkrS4|k&eZYiHUhVq6|ZQvzg$m#q~=W%v{=Gr@5(RkNi!-)op7|vdgJgW2hU7N%9lVhFE<YC}6a$+O}wHEr_7U5C!$lE|$ltklKigvUSwPpqrae6gg`>hN+!F^Zo^)x^Zi?BTa~zPVax}-)y0NHPbjqMh2P+c*B-J9~1@(voY<W)}|;rnJ}-QID5PYC~Jmd#D@p$0I}pyb4^>q!Iujm7_gmzr?I@-$oT@-y3;IB)~k!XXldFP%&v@zmUi7>6eKfMu7J404pJs2<5Yuo;V@Ol7gOWzazS!cv&L%{wPih}u-QUvC4!oM^<OPgNs-Y=o?M(Qz;=u3C1#!EqtR!RYwbDo6v0XfBchB=eAg#nwb*{B_`j;@-G}^%><`ES=X6Nfff;ci;A$w6U9VSLTR-fC<N7fAOzokP_G6#Ld@ZjZ$|g%C9e;}%_ED3jCchvAC=Yt<*`T6>+f%wb`cTk`I1e-GmZ0o~;G1%-%A?pmex~i3?#q-^X?pO)^>*UNY41v$9jD@nvmsnhO)PrQdSV`1A&H#u@1@jG`$Pag=@gVl7RONlE4xpxpgww@SD*q;{jPx$&)E^BI&LkP&833|O?`acUsho(kydu<q{&Qc07XyvUlvb=qC$EF95O2x+&J9vpFX|-r4Ur3z{*jWI`K3%ZoiXiB(h#2kXSw4at4R5G+6*;q#)Zmz1GAjLbZj{o+0)dLY;+T@qM;?^q+h_DM&=y)C5Fh!oIddOs>FBmR&$`u2PTziX;U#KWwS-{Xw#6#sl!}z^JgF+F{*@RxLnu97_nMOgTYeWKXplf<W5XQ?l^<lTJqodYv*R4*OMz+Pd1lrqQrN)=)nL_0s8f5ENGPz0E@~0`1ocpB_Y-hG4^eFb2Qjk$`Fht4SYn_l<F-{7>8$-GI>eM-}3T`ADm2BjPg_hgcTVEvv@i&zLNHB&YG~_wGgs^2|z(NZ=F?AgMz@L&4*h#)6HOODXA&tX%H|@}&@%j$E3~6P6iMS`4Z}Tj&RV_4tU~nmyk>00ewBptSX_P0_@MKc6LcQ0oOj07<;)OlwQon)z~tl2?Om<=i#G3(7-VEjvXfei5f)%mkY&3sjWCA{oZ%{@Rl&Xe@)}_-2Evz+}zMFZKpr_sw}TN4cRF{<6V`J)Kj2K(NNp@<*uQE2nQ+(Y|^m(9Yet7vOR0`yUkq|8A%yyJfQ~fTk&?dhz1cZMI)v9lV7Fl(r*DkP5|(RrVQuyH3N|`CE?^AmZf*6OTs~L4A+-6v+CWYHOw(1h7=(qf|qD7Lwad!U8e8e3n9M=upw}V|LnvbgXTjE|Y13stA6Ui3c;XjO$>&Z$$P<?bh;0ZB~e(1??+Y8+;4$$4Wi&nu8F^V6034r_XvESemy?J93Mu4rlkrd=0n~)QO~t{+P;5_<Y*lSy!jhq^t3Iw2-idyBIx}>Q9b2dbGlhaqT^>y0WRvORn#*>kCS{LeTQ{<;%amm_x8HrpTf)Ixd8B0+<)N3T&)`-|Wi)SppVAmfu3&fJ5E|^X5Qkt3&Ym=lS?POb7G|ThQ5_NH0!aV0=A(I?*P%;5-U7A_*%Aay}_clzwYqP$jT@qMb~iSMuQ36=0OX7aq<fKqgjlY{t%}J@{q}Yyl#HF&{2*ktAJ1ehh`#xKLUfna6atlb4%<ts2q|6~@et$l34;)zM8=F{N-kjD-{ocAuj1=kZ&66JaBp*n+M>-y}AQ$${9T)KyxLe_40bivNv;ym{)6x^njX%Isk(6YC31-VNR2AjuLSaS~L@8okA#i?htCMlGAf;|L>%0mmf?i*c1NagI_?kst5;qLC5GS7?{CR85@|tuhQ)l_<U0!}($J?yO0Z;-CTMHWB(GSrt17y(`8sKb)2YjRRNm$$+?{k8VV^HoGmB_H|NX6sUfel%eu4JQBmt_agK!*Re}~Rc<k~X8@5Gv*jx`F9B=<SHOhPRu6aV$JUr+;FY$rqwB)sCN+|<GJNw}+>Y+))6wW1!2p5{G6Fj?g<6c}`Q)G;01^JiHd#1m?B&)b|5z*D-cGh~3#T2=#@-B24UOK!Av!%#MeiC7YYiD9%RxZ*8*`Vq(MR85w3OTuy&p40M)r>-J{B!PuER3*9eA;oXMA}Cur~8}TU*==+;(gK0-RhVpHkOViw8eHPsGRlvH9+psDz`W18V{=`jNcZQP~_!*Jl_gv|w##t%?(-aPmL^nq22)vF@3&f0E^ffrxNZ2FP>bms5mL_NHrJNEzvD@#y(MmnpA$#njRRcp!te(=2~bV)Z2BsyosrCKNrF@s4;P!C;<Y!(K-2#u%={SnRg*-%k1cnyQg~uMVi^tWwA`*kQiqVaKdGe9<OrKp<uSqLtVg)#cfbcn~kK7_PoR)0rEC)!etwrdny!Px*9E92haN!NrE*4zHFqMHBprniRuCcSuS44-M9w)6MmS6pJOjtw9jtLgC}Ub_FqLR1<+L<~oSEh{7~G5cTVfyr-`=*QrXa(=yiK-^v@f@Zsi#?D<I?5AcnPSF#u6)(pArSAw+hEPbMFVs3|(@=aFC^a6HH4h3cpt$^QK{2eJEj`%#l=9Hl2dJ%}5eP-#R5x7B;YRsG~HyT^>d}tjoIbab!-1+M4Nd=hW?A7b1vV|Y11?1I}KN>6M=7>bY%6)!bzv_c75Rih*IvU8-M}mMwV~80H#hucxy?C%rW&UYUE^j@3AACLd1N6W{ozPLtmC}_%<N^goqU=+;_cnM^>R0&!!=ri=K3mpKU*C#+wMY@dBA~(B7dZvql}yor4!#@K82-ZX^V8)*dl{nBuo`dz{mpQ1!O=@86t?!#z{V{I%_NGe1IQw*TURef)46_e=#Y@6k%H^1pftxhFegDu?ZbiX_>gu-R{W&(VLLzK{?$WJ(5s0}jS#`zC&A{GS)wa~5)lX@iU_K|(&Z4XoG@Q<(`uT(yz>i@9v+~HogT!g1kh0(*t}uU-k<U`GBB;B%Lr^yNK@<}V8BCCA)?qC?dABE8-SMpYzlgMVb(${Jg)ifFbc0a#m?ou_Qqznj{<hYye#5t0eW*fdmN7HAldyEcgR}8!_;B|vfZrgx~$cQ{zGSudzckMBe>$BV}gGV(-xSRS#_?mqFl?4{b>kwwj=t6XK;@7?yJbqiyj93!IS{>06uRBI;TMgroIqq(Bq-0B@>xIiO9_)tbizQnKo{JF~hi#)ocPddM?^<?Yj9K?`M$xXx?Ue6v@z~Az*RhJtbyI_dJcI3^>S*@JeBT_VzH?4Jyprx(F~-E!yzrp-27Xp)V%z@c{lXQ*?ett8TcIp!?(==)Jfp@>WJ1ody(r>kDLON-}kO0GI9YlOx``tFGh?kZ*KC2IvH!rK-Ob7Jj!M^URhZt18OGgQSLF@hFmz;{Dwkx<`2|62U0Xcvyjgd$S{GCh6Q|MVS1$Tn&=|HGfwBa`+GSyK7^3+~03I7^21Lff1eCnhs0#M-BFxz3pDm4@{+$2Dj+dvPS&k_g#;jPhc{xbsfdlL;}U>K}M}dQfyOc{FIn~zO|Tuq+GkV0YAJnP0d9sP{!<jYS5oTQne#D*xSe<)3vKKb+kVB`>h{@GN)GF6sKOT-2#w4r);Ui4kni{6avZ@@AWZmc+7SVm;i1;z9Ni7baycgLen;rfj~9<1!Iyw3-UN4uE}L?fb}SqkM@-QWn&P4OcJfdh{L9UL~GM6`N@UTVSq%2w*J#br9O=@AjC7#0iAf@pD7Wy(-PH0#T$8{{2JAVVx&r<JhpXY(u+}nFQc*<P%F|GWm>;4@}b5zq4m(-jPMfHNf^>mwXkmU?O8Yg#p#N0ciQ6P4tR=(W#N_rmbO~AbYfw@{lk_#1V?Er0<9ws4K;+&j|Plh^Sh*k&K@1(^rL9ys41-k4bh>bNQl1n)$~58A-0zH(T<E*CNpzBi#|uL@uxME&$=uaqsqTEXn`%3KQV2Q$Sv*o@STQCr~RX#cnv6e@g6Bzd@%}(WPweaAAc0B5yoqOj)#5-UF$M)1(uQ%)Z7h`h|g0PW!t@C`;*)Qb+iDV)Vz`KA9CS@BaN7P=tids%MQw5YkyU@rPctwZ~=A%5$f`HdxpB`{+A-o-othf1YZ<R$6k&AO5D($S|IlAzXkdMyo$FpM-4!#^fbdBb13!hv#leIklXuEMNvKHjY5aU?7O{9cu?-&ja^SM>rQ6;ptvL7o8cHl+{M~KkXF-^Ldqs<>|(-U--9HCQGl`(B!a0~@KK{pyf7maqp}&ln8GBKEaC9Aq2dk+>CwWY<<5@A1FT<#;rYKf)QJUOgO~;p8%`E)==H`F$z{nyK?RgQ6uNW|AbCm8vqvW=riv;SA7o&py5uMDYUP!Zh<4Z*@JyHsPX#@Vhn*_Ym;TcL&(DxQ126zq$`TC+zr^?}GP0v6j4M%JEs+A^8tV8GABmt60pku{-;@KJh4{xwt15&_RWn}dubJ*v;73G6q{VX&gdZN`$Qft(*c`sGM87j1cpui{dk02t*+JH|7Z0iGckm%%wuV8nv~})!JxZal&;UpJ3J=Eh!^oblq+5zcgRc5_hWGh)2XB3}>0Sj3>1A$u95&qyI(55Qj=w?LvlT@%KapAoY*T33JgPwUMC%RYc3e=2vOZeZbO$C0hb)IvTkd6*?%Byp2AQ_qU;`mE(P)zK7<yysPl~rXgk!#~q%qvey^!c;MBfVXna7oIA)uK$iO=G7V0NrmZ`sU1tAH!_8=yC*5Ws(~JluUy{pO%77Sc6Kk!%jiX}c{!=3`|fny|P0n{Vmm=Svn3XHk%LB>(c>qZuQCL04n>kv1GMV_8c8wuL<<t0y2>KSGwt3otJ=%2j&fFm4CrUnqPVZ?p)mibiyG`y6%364v=xii?Eyc9(EZ3f0`lt^fdih6!fLbXc}7mSWt`R+;W~`HOi^vQwr>#W4_-0S*!Qh_Ou=Izh&UfWb~T(wCJj7tilHpis$h!~rr@M>eV4Gna(J={m3{X=m_r-GG=K`cwyAYk<#Xu`XdWhLPv4W#=SraX!L4qHI-cTHJkf43)T1{`^vO&EQ8fr4fZGdPzT$U1^}Qp$0Td_$z}i&~6eEi$J@U;MoO^F3C5Eb#bfdUHDCyMG#0Mzo+8F0U}Juv%gJMU<VUK7#4Tjv~F?yzi0OY$jiwtacnN}NQfe}v9ZDSgNz)Lt(bJj<8E4e*h)@invUhvYSYoPmqR&wdT}+z`I-iIpi!i6z!Sf~XDxhfph6FB`6Dnw$pgvQXG^8B2SpUJaGbAVyEdU1wp}|(2;Cp7<Y_s-X+#}saJ79qtDvtICh%%HLdZ6O)}*@YY1FhV1&JiQZ@&(@&;_j25{$Gh)B_uqD-^WkFDo)_j9$xXVCJm5OW<t&?>Murnz~KB?=>38e5Sv*aTcD{9s@vZrdux{v6ca_hBdr@1hRcm@18`<JT`&C(*|zm)I0w!g>1biFF73S`JX?=gWNpd-CLDP)6m49VIQxC=C36~LEy}*MLftjZT!lJhC#?Kz1T{fn{Zxe;X7-quaFfo1?n2pThE$_5#zJw+~OUaBs<sbS(Ah4gVwZ{14C;-U&UGj_Jzz}<An{E>IL#PoiF`9{UDze5TD6ws^0}+Q@)xyQh2XQLhgn(<)^8t&*s-wTY$&s@wJ6jh3LZ97QInl8@kC)hVOeU)(~_BJX85e1iH*cEC9CgQo-6owJgaZNOQp9Os~4PgtU!A1ZmsMn&H_-3gn9NH8Q|gf3!sa",493423),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19811},{"Region",55303},{"Dynamics",27011},{"Geometry",136553},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48422},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R81"versionTag.Parent=hud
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
guard("theft",function()
local L=G.life if not L then report("no city life")return end
index=1 G.homeIndex=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})wait_(3)L.taught=true
local before=player:GetAttribute("Cash")
local stolen=0
for round_=1,3 do
exitAction=footAction v.speed=0 footAction()wait_(1)
report("on foot",street.on)
local a for _,c in ipairs(flow.cars)do if c.obj and not c.wreck and(not a or(c.x-v.x)^2+(c.z-v.z)^2<(a.x-v.x)^2+(a.z-v.z)^2)then a=c end end
if not a then report("no street car near")return end
a.velocity=0 a.cruise=0 near(Vector3.new(a.x+4,a.y,a.z))wait_(.2)
for _,c in ipairs(flow.cars)do if c.obj and not c.wreck and(not a.obj or(c.x-a.x)^2+(c.z-a.z)^2<1)then a=c end end
near(Vector3.new(a.x+4,a.y,a.z))flow.onHijack(a,a.obj)wait_(1.2)
report("stolen",index,Motors[index].name,"hot",L.hot~=nil,L.hot and L.hot.plate,"price",L.hot and L.hot.price,"stars",player:GetAttribute("Wanted"),"panel",pg.NYDLife.Frame~=nil)
player:SetAttribute("Wanted",0)wait_(1)
report("route to",L.nav and L.nav.name or "none")
for q=1,6 do place({x=R.origin-640+13,y=0,z=1200+q*200,yaw=math.pi})flow.protect=flow.time+3 wait_(.9)end
local shop,fence for _,s in ipairs(R.extra)do if s.id=="shop"..round_ then shop=s elseif s.id==(round_==2 and "fence2"or "fence1")then fence=s end end
place({x=shop.p.X,y=0,z=shop.p.Z,yaw=0})v.speed=0 player:SetAttribute("Wanted",0)wait_(1.2)
report("at",shop.name,"action",L.action~=nil)if L.action then L.action()end wait_(3)
report("plates",L.hot and L.hot.clean,"price now",L.hot and L.hot.price,"papers",L.hot and L.hot.legal,"route",L.nav and L.nav.name)
if round_==3 and L.action2 then
H.profile[me].cash=90000 L.action2()wait_(.3)L.action2()wait_(1)
report("papers: owned",string.find(player:GetAttribute("Owned"),Motors[index].id,1,true)~=nil,"hidden",Motors[index].hidden,"garage",G.garageCount,"hot",L.hot~=nil)
else
place({x=fence.p.X,y=0,z=fence.p.Z,yaw=0})v.speed=0 player:SetAttribute("Wanted",0)wait_(12)
report("at",fence.name,"action",L.action~=nil,"stars",player:GetAttribute("Wanted"),"off",string.format("%.1f",math.sqrt((v.x-fence.p.X)^2+(v.z-fence.p.Z)^2)),"speed",math.floor(v.speed),"y",string.format("%.2f",v.y),"serial",v.serial,"visiting",visiting,"foot",street.on,"button",pg.NYDLife:FindFirstChildWhichIsA("Frame"):FindFirstChildWhichIsA("TextButton").Text)if L.action then L.action()end wait_(1.5)
report("sold: cash",before,"->",player:GetAttribute("Cash"),"car now",Motors[index].name,"hot",L.hot~=nil)
end
end
end)
guard("stolen",function()
for i,m in ipairs(Motors)do
index=i spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 wait_(.5)
footAction()wait_(.5)local out=street.on player:GetAttribute("OnFoot")
if out then near(Vector3.new(v.x+6,v.y,v.z))wait_(.2)footAction()wait_(.4)end
report("car",i,m.name,m.title,"kit",rig.kit and rig.kit.name or "NONE","got out",out,"back",not street.on)
end
end)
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
