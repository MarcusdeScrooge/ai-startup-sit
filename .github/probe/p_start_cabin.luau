local PART={start=true,cabin=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpjv4g0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCL7`0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-V&QRSb<-grEWQPyiqtk;y}1iAW%a`Q!tYp$yyD6^v|xqQ+CAH3N(QC$K<T_6~M5{MZtGAD#<ip6Ogr048r9#C<`X5xkqC(;ab1l~6i`V4Gw&jiIe$-w!}MN&KR^c&Gf|?Iz%@y|Bl%WGm36DWi;Wvrv*Fxx3}V4%`l)?2Zp;Ul_aI<NVfGu9E6sQ?UrXro?+Gw17*}O38Z}w5UB$k*buRuy}c9cIi;>To?-1tG~?P1rS-40^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX{Lug^hyWQt5NoJ906-A{z}-0Xl)rigg%hSl5N4VUW86+LP>H-zII|@zZs+6lLU(t!iOp3enNmtA<u(=Lu*d=cKm?o$WC3OYb^)jNv;l}qM1|yv<zJ?2^K<TN`_A3JoDZP~_oE~<oCyjFnRsbN=(1veultal*}3w+_sa;0_Eo)<1Wm@*_p1N*!pwg4e5?u*fiPIKqLIk53j|kD47xww?e2H{&AC_IXJrnZP9c&zq$0+_L`{VX8jfGE@(tgebLjp(Uv-sQBB;v5g)<SAEy)%4r!Teb%a)rBe$#&6tgian)UAo2y7`j9G!dJaO3`-P^r?HQ+k~&*>0CP)oe_I<4Izk>$Qz&czkbj2`T0}c%J&zv{Gh|cFtOrN?#G&yoxkUU-R>6lS5W^;aWoY%yKE>lmtq)vE?q+if1A5|yH==s0rUxto@Pain4mD1iHm}!GMTt!Sq9>QWmtt~A`<z~O6B^?8*J*}>TBobR=-<6J8sbL^SSU~T&EVmAcIxFDi}oDCSg^i4HzsoNRS%nqrrzu-^_hy?bO^&Z~Oey-v_<Wz5c-12z^MTQHE0c(17s1B6Ht)`Uv=Vh6Qa9^{9tE7SdrXln9Vb^J56N_1|@0qAGhlBMa*;JDt*8SL)@GeZ4o|J-MI#J4&uvDpH6NShk_iy($z)N%&m5K4<mMd<>m|fU$G+hcFp_{5o~tZO!d$Tw=t(kFdhk#QCXn?9aK@&?rjqfKwUvaVrq(YVsKJ^JCZQ`0ZoY{m-MrQ2~X4pemRsfkKpk6IO-k>D-;&X@^S(E?K;=P3#CQsp_k`%L`xg{Xz{Ojn3tnizQ~*Ki_?Ie(wt(5p+%lgTN?B$)%(&tLLw#EBA{P=kcF1e7(*N{r$nz32K5O(?~>2`{jg=VQa2~&vW%%k}`BO0;-xIgUTtysOMm?iVTZ<X{G%kD_nPH=UrA0kuo_G6&OUO;bdaPS14~`*LMBf+qL`3z3<m&1~8y9F}uX5x=(p-;q%q!4X!G$y9=O=80P;$tsogn7#uDFLqU<yT+fW^)D@w!Yo{wm$D=TbO^o1e@0}F7@X-((OH2ld7mfx3%e3ojUM7JqNWtQ|Nd@PUc?Th^oGR#2w@rD+#7is8cHfq^B==)~Poc*~hp5B>X_%+4LMmdDQAp@Ih1(-g2=wt`J^^#lU@ouS>(4D47g8MOoBAB;D67+d6h;#py62$3K7c7qZ74PniU=7E{0P^3t||0>jBDL$KgAQ6LPbO2^iv>oo$P<PN;#|uH1ks#4Mdb6!Jl2aCuM*%)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)Y7gO1T-XHcA`u}p?K#7RAyMh$5k3l6N>QkADi}?~1Pw*`b=57s6Veq##sB(xhXVO3sSGATfq_)G!I#d|Md7F{R;xLNX*CBmt+X&etcbN%NVIIF<v~>vA8WO>MpyicwG%G8><N{Kbj|!vhP^N9bYC_T6h$4SD>rfO(z)tG*d3q^0XCXtjWVnUPzQ`mGAF(cmUU_-4Tp)<T3VyZ<78Q;Y5=P_j}ypRj~3CBgN9{_OdKSeAz?{RB-)ucNJx^d9v(PVO8}6=gNQ1|#KF>hurivbQLCj56P1)E0D#uAFpM%Hjl^*ZNlu{$Q%GXk&`6U~<g=mrNJ<mar}L914b7yXH3Lo$rcR6en?y_w9{?<>41<M0#KYrcoif@3lV!^INKOwXiRpBzFeau8rw2*Ic|I@&FliW~&<G>ugMZQi#6l94+yHH(Wn>N&(I-Pkg96Q=gCZM^GGTTwj4bMc3n+kK0*D2Z1gtD#4S>lq43$|bADKQP4OT}-?65iwHk*qKW1%TU5QQEx9F!bPSXd}Ih+JSYi;K)+;UJ*^%X3NVp@BwbDyv;saBy&Bd_Fibk%ktrJRlK8<#7OsMx9Pahqw3JVe{U0>hIfb0AVsTOq>bKgioo1aX8h-0(&-iNTj@Y7k=^WE?m24k4xrWx9j_x4H9N^&uKO1FRk`zrPZvKfWyUlJQ|V?es=>dpoPcNur;^m>w_1JX4Cmdp1&Ym6clFRLRGhye#`=h-mFCNPRB8X0{{d7<B|X<7z+pEGO17%VoN;)xL`CGVlXf{)Jz!nSEy<F={d~35>dzU<W0+dmwa=$A}JR(L7r<>(B}Ecvz9*qEB{J?f{X97rc2OF5fG+on6+{%F&UWu2BiO{PkWtbWY~KK0e@)l2#T44ajRdr1LOA`^I#U3E$k=xJYGPrdUYlO(u*$d^kVTm+T3hoCPaa<htk!MJDyi`w~3rSTiRX;=zV#-0|=N((@jmu&c%5`h6vl;iu{6}7w8!0$d7E}-c)&|j^HzSw>_C@%Lkb@VzZL#|5dii6Zvx}hzgJ>5j1lIT^wAhYgJb~$2X)Po7>4IZ-I)MEIj2ZJKPIfjTgWo-&>)w^37f>_Sd*oDg!fn_$_~4q0^!!(o_%yoXOj2LjEys;m(lToD^dO$4NDT0{lf(Y+PtLLg^p7q%oB*)s62+nvo%exQ{SHXF>?uP1_jJ`p<6SDeK?_Wernca}m@UxJz5xRVDE$VG4neTD8v`uZ-l|Zn26hL2fDqkPr}H>Jx;Oe0(Mvq<c%pfdD$DhV1qA1*hdmThjmK6fjH~)5kraYPpKFGhnmu+w|h+3H0oFr!UyW*czrd12Y=RF#_lRRB@GCrEWRrG(sNFIIeCk#LpE=XoS|h;`x&j5rE2G){Lb~1NK-X5fIG9Lp-KVhR-pVeqNc7;#h~9A3pObyr;?bz5~n~$mO*`#8s^%V%??dcvT@6Q&djlU4SbHb@vxEMi!KH_`d2mfrpKe`X0AupjiC1$}2{!HYrG753_Vw?8ykC8v%o+GJOYdo<ILfr1Q@EI`%-%P<R=uqstW}@xP!|YXk+TwaiKS-!zh?h-$3&%~!8<yA(gd7AhpyzDOA~t3(cRtqdTXV=VX$sv=<_R)Rq5iDS2kj=r^l!r^2OPDRPgu%Mf**F2Zfk`jrLamjL;m{Z1rr`q&|H~6W5nyVNWMcBii@PYwK-m-j^%S3S%##Bn0<{9+|`j=4&HGxd5mn#)OQ1=(F0<>YZ`3|~O0v6Wu1=knaeF;+8`(VOugvD1tnKfNX(g9O$*xP70*F3vvCAyR6>C1_EcK*Cb4nW-~t_wzzuV0Q(B?8rOKr$lrdNaiF?=}9(yHAEYtf(|BzCxNKxET73$(3vfR$yDnePMrmo!&5@TAM2+dU{k9Z(>?f!D7PzqlB(B)fu~Nd#3ym@IyBJYF%WJQYpcs%pacLiB?O(gnap~64v^-S<JR&>c8+Tt_06d1YwfY-o;8-9}GX_8>NgDPsFHNDD&@J532JXF!e@#eMA<5=vJtPPpv#wX}RcV%G-Xw9i(9vX=<MYd3tz`K)yFy93JLzxX25OHcJP@Sw}deO^s|~92o`K+nhw|DEF{eRD*F`pSBtzF!9DbZ5;s3!z6MuGY10!t*ctt#GtKL+pOudyA+n5s9PoxRkSjRD`5ZCyH)EAI>kl`SIU68{BB1ti?aB%TMQ}#nTIFSc`C*~bygY~kVUj?0m=a@{Fsp;8RRxtC_iE^uCx6l4T!6H=bY$PU$ki(j^i=qvfd_PT#LoY=VhI&8SpJ$=MVQrh_;IZq@EhL6BuQS9kFzj^0@-wre~+jTw5!*-6Lc{lF=TeAlVU0zQyoosY9k4DC=H`<-hnZhKHe@mpo(v0M6&-lg*GrWaqW>DF!JtF>&;QT-h^rR>#)c_87=;mP<*+)du=^-T%|?l3=?s6?Qr0D_1uj(c~)Fw1yqa9~QeUWR4&wdy@0Hv<VdA50;Ea{pS0cXlgGd-ZLbxWtHXm@me+}O!%pmYN1M)^z<l}OUyl7mvkx-fr`%rjBaEbg48aRiOscIQFf!Zl-iRkyaSE;uq=6lm3V@qRSDRe(OFwXiEEfzwGeR1Ozp-L`MRYp*!)3?GT)p}B+rpr*Fh9-QIoM%US=U#j$9;LFo|oAC~lZ4{5&G;y*N40Ps;wwB{D{`*RXpmu!qUQ8HhZ<04Bi1V3nmFE;&tUR@zGT=H2OnQ;Et4Fz2&NhM9&EFDr`tdT<=PvuUN4)>&U8|Ji{{uD3=Vj(%3znp*ULpa9uyemq>=3c9b_;pvBYi?k9Fdz~fcL~*^XYdpNsLEKdXNT4uRtAtxLST!oS#5s`YONMuOEZ(75c(ZU=WF!XpzygL5-sH#Jq(lht?TYY=bNO@eWQn<|58acg?Slk_kr)ip{-2}ZD`(Ry9L(#?${;Zu>T{%ixiFfyFqJgW^Z}NFy!CZxcgjYK5T{TQ>1U(3A85#^!-rKEqFp#QKE$K~Z83nP8D&GRnYLY<?MzT;C-yyu-LE7da?xN$v_Z9RlX}M#C`v?QxDbR@N{ZELkp^GDHIpvM-Ih<7WaU7OU1aDWwfl&_)O<7%P{v~XDK)$Z(=3p+>rfx8`UnDezna?vMIx|6kQPRS#<xOgVJW^rt<@vuse&%mn|oraI#1M8U#SM%U8I)2VGCZ3@{iZ+f}3pu<jt0(T-M%e7$58SH=m|Rpfo`cbHbHf@W4HcjF6kH3-hgi(J{5xw^on9<F9XoUBee=OXgd9J*q7&ohqN3g7vbDdJQ-H?f`uPq8s5pELu9RcSHe|ttb;ds(EJxr`_UBy+u9)*uZ{RR~MU-8Fi;=DXZW|cmaz@<yi|R_ea$@c(_hT%r6${B40YG;CKWrfw%V@jrJd8FY(phakE~TZ3??K?81VK_=mOW2Q$+g0sHG<3Wo4wc9nB5;$YE10j2GZlG6=s{!^sX`u7EtJxLpQ?F(t)^NB7deN>idBgZeEAY>CO`#61rHY7BvMoTcNH?DG{lVN243uXZ~qu*~%c_;;4s~f3h0_(aUgoX+i$U@mFLHL~9B@Zs@|0#~2>frOnboX4N3<n{-kqZ8#aUer5BZc=fD}+B<-k0DnSyGvN6wqX0D<-Zpu-_!M#K3E}<D1t$1(=0oJ;fL_tJgg`A5yVGXQ1{6tK{rvqk?cc(MwRsWk;gOI>}5g>1xiqYyZv6pxgpFH|SfcyF%{&tJb~0PsjOdhfC!@$iw0~I13L|AKk2N#IJ!C-vht6fi>XV!TqUZrv*mUT%LAI7nCUA79EA#Md;;kKqNuh<r*50LWTI^t$QgeQ3`9K{iuBNh`Ef2*lI<T8jAAW)m(HsfPQ>^g*1?!<FH2+V$Xe~06<Nvg`h9(5d8DOZ<T>5Ou3}1p3wx%lhqxPz1Vu$fPRNjN?lozGGYNezVQN+eIQ|o7jFhxu6r$>&nO)pbKK+DB~eQHtd{bQv`QK#CRbcbSb_Twy`xy4B)XF&O&Lj{jR3`db*mfaCwxE9V%c^hwwNz6;vStK82_9Mx5a?dWh%)4x}DnI<Z)X;BD8@edmig=2_8flHq+ZY|GSF*8%m)kSEyS?J3Kr;+s_9xi<#Wb?LlBv^V7hK%_t*H8RmcK?_<yxcrk=Oo~@U@l-mMAb>a=$bD&bLqYRnIY{|=f^U0r9rLN-GZGS<T6Psd6Bs1a!EGjV(d*q}C%yR0HdkkVd$yrE%J5ah75SIfaPN5NRk0wL)ntwq-D7JhcLdx(arKVaLcZ}Q7?)kmXc`gviF(vC=6@j4Dozg_!shX<oy9<&8fixim_-3zdhN}wZbRqhY5yM0U&!Jron1Z(Q?3y}{WHMM?0#dW1kkeXWaOj_)B-P7|p%<Sl3Od9oGniCK<<^tA$>D;ezJ_t;ll_<-E%x}Qky8N^N<f`k6~7XP5NPlu{HQ9?Zq<a{!Vik;ernukQ%i4v0}<SD{`>6Tx$^hRD?1HohC6CJMzGuWOHX7%w*!yqVR&bA_JT>D>&jtBel4uG9{F_~4L-oZT&0fEi^wp<S3|P>0&csrW>|5lgApZLD}{9@HN5qM1FF5&Eh;chdM=$J)rjr|BJ*{5u1(sVo!}y3QacNd9*nI0VWP4%+~a5OqT_ky3x3?_TSeoDmT6O=9F%X^65%oq`JOJmf)dVv`tV7p5|WNNk?=Z*x+B}}mHFd~&=G|EVxes&7bR2QIy@oNB$rd9f_H9uv2f-Ug8o5j>*v>rMV$kp+Lb<9R+p}aBCApTJ_~l%kg6h^28<Giaz%R#@ze>nh2Q&^^08&IQWPkDJ@UqqFXvd=VF*Fak-6}EeeO?$D;$B3v`!^MyiG9<2OQPzX9Ff|A9Dx&=e;T=HUON$gi`OF1VQet;jX`b8V|rdQ%b>%@mo^N^WP!q+wQc!H>USmV74V$EuCJ0MLu(~pgVx4Am^c(=+4x_p8zAm+g5DHX}?C9a0-hutJD+BDyK80M-a(PvSYSf`VML?qb^`qY`)6FK+%t}?~KEiMVheis4x3OWyH8`xY~Poo&ss5EiU*8f^MdRnEofiwhq=+_Y!QAF34;~k=W=zKk@HRqu|e}OVU$fumbqIhB8kZZLE)&(JXJkTd<OF;^ac10SN=syfo@uAWo&0{WUaf&-VZP6~G?l%r}lYk)f~He(JYS*m&TS{tFK%Xr`tn<?p^2g%C&c@b0J}VV2h-GSfOqX>Je7DP9z;xirJi277VV%F5pXM29#T(wyTDkHVaXdzm7FW(gs!66O!}-(_UnLB?K52V(JdX#aORPCFtufY;@4#n38#9Q*3GQ+Z{K+`!*x5Wyqm`Bg*M=$jc&(@9Wc;I>PSr+M7VrIj$2x4^hi${**Xw@gwqEI4XNePv2{H7V9MtdBiK4NBTce1Qxh)Wf!;6F|55yIOv|JQR2*zgSORWr(5Q8(yOyVk2$&L<#k>R!m_pT{N7*gkyT-tm30Pf7$A4UWT@bdL0$Sr)A9>2C)pGVXr0!hHYm(mfq-QlW9E}_LXB}7?|*`fUss1uRp*N#WP%t7hx1`R1MAbZBl3;FT!g=v$23zH$Ajf1l~6?QT%I2+2jn8bi1u0dDLrO%!5zP>5PCU=*2Ho<3DWVWVZYTcAK5jI=i%rS;uXM{%Eg6?4l%gERYeox))w&8*3bYAyu@l@sh2PNk8BOl25q8Gd=5J2t{U~4hY>nLiIMzV!1HABf>(%%iKXNYDH=`UXuQUxWPkiK2D?pQa55m1`A=itZPh{P-KBYKsQ`XEroT~^_E&VNu3j&d<#^%!SM|#TZYruOmu%l9ymNiw=S~{@_0b&LNa%=R0ABtOkx;?_e8VM^RI7ylip#PQ!eY*eC!dRj0=aLSP6ZBOL9NMo7&1m3T@LgL1%V0L2@6di|8%=hZc4hMf~K2x+Q}k<|Nq?{b&IuZtL{5p$rrE`sYe!%M*^ne<I`V=_H@ws8=^2GM88!2*{X^>_0#GtKnO)qscB+#=gY4_@~V+2ml96bx97oX=cdGR5mz+4z`BF;;CHwQM!Is*bfDO!c~ZYg*1Eds=Njs(#7Uj<+}{B23~sm{;m~FJ5QxlT7rBj#X+%*T>jCnFPu`pQ2+`26;y!vpW$5UGQCoL)AQ!xw6uNJOL>*?*4C94o5Vm`$9{#f5nBywS=i*_p?6$ry^7W{?W?phz#2l-S4|S^u!bwvs#YX~sDh$(S{C@Tp~KPyU|=sRF7#R(+9Sl{s`**M4vru(akURUPJPf;*SQGTI)$lVW48QJx^iFV+xdWu{Gd^xggSk-B3ycl3@{btbOd+>K|L-d>N&XlU$&MT)oQ}F!s9luiY&2U6~vOV;}t6hAGAfz9&YdEx((n#NcOuey_v$qy0e1TrKoJJ0R3uZ*3Cl!YyzNKh@9W~;;)W`P;OUPS*s8N=*E3Gff3~(QBL|+a^1w*AKX0IsWf7JdyuLj?Q&tP!$@rA=mASzMdkz0ZG7-u0dz^Ys9r^B>e+|Ss*T_m5Rlfy)<ol~DZC^{Lf(}EB3JwBR;F#XOtzx#sM>$44p|xU6DPeOLAT8YE{XgmZu7zr2OuX`m0P^%@T+GtEBPXlc!Bs2(OJ)xS3p89IsgN$BXd%uQvsDOLO3h2{Ss7}=1R*zdy)zPyx?cjJD`M9)jVh!@~;jo1Ay*=(q!=%7dG~2Z9J*>(mo0Tr%x-~f2U}!ZvPi6!h7|r51r_##53BtozT;XaoF{l|2rEaG%9K<w-dTWLpLh$n0b!6IW+$))6ZKy07_mlksh?E+{vFKO{oH5FHN*iWKmrpK>IR}qRsVmhjUGaQE&q)RxR*AUh#M=Vh-XL#Jwx&g$HYl<`N`tyvAl<#{^wk(6Y4>9;B{`t|$hXx*aSuTFIhacuc_QI$U-lWcj=lfGyq>4g$lWcObWJ7C7zttCo%(;suteQyZqhSEqvGDEG7ol!`#)KXcljD0QtvG#az5n*Jg-OD2)X$#<J~sYPG>h^eaReZx1dWw)}=O|%v6-2VQREFLw>whx_zM<*bxNh0OkqH3G3TZ7xrXB3sXVgu^LZ}|8ABKb!{M|!UdvqRfswzam5&mk6?FMgOBLcOF&#h(7Er`@RPa6svdClPxhx3%*r^6{`J3Szjk?spf)!G80Nx}Re2pm@x(3c5+qpq0aG(jKEwBKqqarj@`Re~vC560UL+x6VT|r@l_4NTEB$2~iJrEV~-2Ij#oc<4`1P_bD>S2?%1lAKUSDp{O0t){1E{g{(emQ@NZf_ePsAGD=A$iCy@DN*3_MHR&)Oq7X1`P|;i1-JY|kAVEsNhD_5{ab#z>0bHyw0H&N*Bv4rgXk-#m2~1&yk|YM`Nq`_&UK}B%lrp7MgnX>mc2vok8c6_C09F9-B{TiF@TsqC%Dex}lTwG29YzUg=1JLOdwbBGy<5&np+_l~A>{6k93lMH?o+S6YR3&+E<qRa1Ot~V_2E(l&a2gcB9KOdQ?pgszfy6lPQ~qR8R;0UabY;tE!w1#nA;}P(6o#<V7pkf{)@r^i3+WvU@&WzFCsy-Yu?h?xh|CgbtM8-_}fVc*|UMo%Dax&mdW3zgv|k7OZ9Ma!zr*+8bW~%O7GOtI}PA^cj7``7dmy@td0jV*evE7pOek8ciZO6C_YIAF#?HZ&yBTSz6oUUzEwU9WdU)(kHc6z5|Xb~QE@abb8{#@NDN#4LmEG_FYO7N?u@>3#{bBYy?MszlX+Ku^EXFG=m|Sg@7^h&o9^5hcR#Loj1RvhZJzy8E`>kg!jA?Ck^_P_?BXy4gJKv3Ij9&@M-Q0>tpl{{W}tB`sUvNnZu2F%f|KP7Pjur71Rqk05p~N2FDHnWn?Wg+$n)$kNFZ`kgL^!8QhJ4%b8UM_ftIv;8WI4yh0utB!wJ`Ep(wp(jXj03<QEx+AN(%_`ZsUv%{nC5_cFa&O+h@tBI_0vrY;ml-xo07ryI_3X~XqBb_wWdrB9p<6*ktTeSHv-OO>9UFCRa##bK-Fkh0_9jHfzDWiy+02$&X?wCP?mjhNrg=UTOW2WZ~{#Mv!lShrYaP?vqvF2$aKo^IQd=X!8@oV;)|gW6ye=>zgkZqnqkRC~7_Z+DkQBt<H1jxz@tu%qMx`cMk0stby|6b|oPdb1fmP*{m4!K6Nv%Dc5~)RRCE4O?o3JqWz(tlW)jl&ggniS-D68`zO@&AX$)>PuK*4Cpv~^}2Ib372%Aml77kqF)?A0TPYhhLX{uazN3igiN2fk2F9{F;)ILrNu9sbmdRjn=U(06H|(U+_|o<Th})W-o2abIDU-%JwMgi+6E~wjRsy!Hvu8hv=%*(4UNru=F_JQIz%H1Sr+SQB)^aqJC^V;(L&WSOb}=3oTyAJUd4*fJzQk6_*4@9CovWqZt2C9kis$_zd=Kf?Sdh~+e*7h>QV$4SE}$GxHl%M(`hNdx7vC~irK4=|Av<1qcsgkg|aR_s6$-Vhj+SrQunHX=Iw$Kw^xGv<;30gUODMRNdkGc_kpD1|Eyk}T@3NJLslQiW4K4G*QC*IHc7SI@41f96M!jl1`pP`Qq*OCI)rPHipWEoA;?Kj9$&k(;!NFt3u=whMQLZ6WslWbG7vLDVKzte)BO!IT4W0|nI6ZQ1mA7$N$zw9c6)>Np7n;}=PK0ggf&>S0l+FE<W&~^)IqtM>(VA6t+gOUM8>_SfNodPAp2W@998)XO4npX9>QG!jd6;R2Vw_mh*ONX_<MhQU<k4<7*_ZFKKm`ICAnWL;EaRUsQZcz-9~7uyKMo<+MDI|-0CQq3{+sy)5Fp8J;YgYA{0*t*0f2Ua>6jy27|CccfA!+MQ=uy{&HNB0id;T%^QL&N%L0~pf7qN7c48AJb;&5B%Qk8^}zU1jj9UXJL?29Zw>9HcluD4zOg2ZX|W2U2H11xKwC`5IRxL4eAgztP~-LlWW$x1xK-*3N}S4w0KGZFpj>R&`u@J)Isgf+i1`B&=n=CEs^A3`pNBW3kxg{HdMCFXBVd&7cDGT|$g~ii81kk{WOI+759%d&<HQi&mYI28k+J5oqtrk_oV}$&0hP7T=yt4mm(5NFA_3KC#9UUN2hy?QM4>8(Q^+V|6cSxF5x7&l+V&tX(vxC5!YpkNK=2x<{^K@5i3317As7ND%wJN2Pbm!(Mt3lBpVDTn3+a!k9Xc7o>8`<ISD_{zlELg-@j<xWaS{BHF{n1c*3!wUqTbRms;HSImby2FVF~vP-VLSXFPGzeiW87+Oc_?gJ7KJEYU-`SnPsRCagBIPo*|VEZcM4Hlpga+b|jt9FHRIMMD>H~0`Pa|K%=S$F5%(sJV6vA0A|r43$PV-p=D&7%}Lw|9snHx9RQZQmW6dA<#jK4IkXX;y)RTS6{s|rp2jKY5dLohfng?X$=lL4&go-fPA)9BhqO|(?efjtXPjz0@uRQ09P*?px)9{WHMjOz=`o~fo+V?gD5DC&_%q_ReGEN8cbqV*Vf5Ybgj@@Yx(rX=@PuD3HWr<NIH<Cnj~mi30t8W_DWtSC9fJ5k1y!n&8xH6&fj#n5UfsxIQ3-aISU$)DHDO6J?eq@XA@2GbP+MxRax3TlrdtUzq`f%XoJc1^ZZ)_zI*#d*@yr!xFLOONIiNH*2A=AsvTfRC$j!#|v5hn+SdAJC6ZO$}H-h;0#9$e*>Z(Y7g_=oeoc)P0nnX-$nPG6elZ_J!GBNX=z_10UpS?sWi$G0GiU+XX;{vo<;RiZAY{uKZ+$16!gK#+2%zi!YDxB&nlHlPS&;VLCB$HQs(^E}V*9tU6hX7K+e`@yj*y38fSO6-#krnfF-1j(L>7c<=4jP2ZL}mshY%Bb^B_2HU#9q4P##Fw%^at9i8t*xia<LT5QJY%%V0Sb0;9QQ!TB}i2@Hpl}{?11vo%uUBKzDdqEgbUARJ~Y9m})#5MK~V(#mo{yR&gie^=Y-|(K;k-alfmO>4~q#VPx3cb&h~^J7#QBXt|#bfyzXb<z+_D``^j?27~ajiV*e;njJ(SEw-E+;Z8QJuDE;z>AgoHf+odXJ{!eS@+z7?`&=xNvVo3E`)btv<_RC)D>|LnuuMd-&o!7oV6cJv0YcU64J}TmcXxS9NTI83Dt1dogZ4UG-TF#%42OVQ3IQL1sTc~|YHCNxMM+P3F3EEKbT<tLv`~5nN6_duEKps6@Y=tcBHTj|FDt=M@1arPUCx}+0W4G^3{}<Tu0YNr0$LDnxqY_yO`IF|Z%Vlmw=m<4w1BaMq+^AO0<narPTy$l@TqQKo!$oai(&0l!#2<OFV^A~KLiL%V?esM%-k71{i4@#$YNW)%A<Ov!(W>PTJ~nlmax}*lL2932IV@mtT7vbOtQ~LYrT!Xw;B~^*8Pj0;ejP2R-mcMG#7Z5vw^4ptCkR5oOSGtR>f;L{7E60@)=-YX_3w+<WJGGnpKC(mN@z<^7TH_RhWf9-TO1zqG4FBpRFD>4cyJ38(je~Rwi`dnDz76t$UMJt3a2cpr2j_%FvcwPG#!`<1G<7P|dlycH1=5M4-H{HEeKzFh|hDJlJ~Q3(ip&i3bNs=Cu$)>S}b-9+wR)+=LGZD?JBbZpjEPaK~nXGJ#b0(Oc%;@i@-!bXWRDju^^A4x=&C2G6GmwinwG2o0E24qI$kv<OK_pIC&)c|!u^?+fhMCq3&_-v;U-2(+jy*q1vNP{@G&UNbL18=JxO(T7K?u6Z}85Jp-Bf09AKv14>FnvL1&`@ZF7f(AX}B@{{-X|Mv00rHf7nh2cjq_6=zMF8gDItsA01K~<~nND(CHvl&PH2^!qaDJhDjagyjLrB5e3_t5lT?~tOlr&}b8#p}0`4vufjzeCE5N}f3Eu!rq>ZOfYS@{N<b@f!?Nh$5iM$`6K(9D<u#a2TmbG^&Go#C`OG1FHddD-_<!fnEkD51|k#t#MqTA)JugvW!Zn~O%I+}q^dIm>p;E|C_0beLPq!V9mcNh9-f%~q(J@22M&+giD0SC(QqVP|PqwYiEm5qs2pJyQftnU^Gj3!24enw<#ET_anNf-jLXgoIc&fikxoXT!57SRBItw(g^k>G9uj%iX3Lgm9?C8+Jak!U$lPeK1hNL<?6sgWy71C>f4OLyCxqNCrt-45Q8j%?|8ZeFZ7VBP_(FkPs-gz+vmXw?rz4I?W!0H%i01I#fLX3%$QH0E@&`)Q@a*_T;bf5N*%T{;14ie6pYq;0f&{AUW+1WXO~Ti=FpSy_GF_cp(Q&3!;>pke&&{^9hhh$)TF^j&8Y{-N@~g%G((W$Uhuf4NeJX>Ah(N!n>Wz(18`8J%;V7EfQj%RX^+ls&p8!TQ^K{jTJ$%d*KSXi99%jUN~<CgS~*jpQ6t5<tZab;g<l?-#2&>OHe4HeJc^$Sw_S-Eszee!nbP|**^u5|K!&Gb05P0utWa;2w-yp^`q{t$ek~UXB4bT5ytZ$Jbr+&OOlTSKYu!M6puhR5l_C)OTZoUykkQzCW~H`mKCjxbEc~3xdj7Z9ci(;^_w^W{3as=_l-L;eIxcN--J`h4x%%1{BG|!sKbRfXdMf)!9XlxX-ZX=nfu?A^_H^r{sVD6K!N>w8!lJIxi1dcJ^+4epJHm^Wb;!GrCo#t8W9Q`eio%Pn`eZ#KBO9N{sg+7YS;&B{Q*yFi$HSLxjmt*0r%Dg<dVRYZ!?({x~0{DuBo6cP5lDQ)<VtM;v;3dF!h!`E*+Df>R1rRQqFb3FNW%*ZQW*hlqUWA*(;fU-AaTpT|^ea=F2@K>9Cg#@_IcPammxyv}Xpty|XA?0hD>`p`|lp$M9ZIv=9kQ4db4$^3!=<J?nqPf^OX~s*=AhZvm1i)-Wo3g@n_^Ml3o~xAopaVHOV8kIG(RVV6t7xn(bAw*!8(LgUcEcG@3Kxzo=)bAWFDSe!5}b`;a|EWra0VZc6GCvzZJ-)p4sf{deMKA&eM|KhZ=#H<2pQ-LkSYH`Wek<hvzl%v;dyB)6UurQR!MG-hraYB*Y3!aP?%76ribfZB8`#+_Db#Kfnr{XbVcX6I{34rmvNEYG9Mp_pL|CmE?1^FeV80D~ugpS)RvEmQpGB2@*HRZQHVUYPq(g_fH2fs#T&S8_ucSqXUikrb5z_H2}@I_@hBS9?aUrqB<(ESh)>V8gx%?p^yhpS*siQzV3*~^EJPhZ?sGvy#egPKF@9O+`o4D7Zf$*^_AmI~!K6wW95GYl^qla%#>-FNFD?KdSpDq|Mqw=j{>F`1nA;iXv66(;*m%))O*>S5Ma(JK{X;*#7sNA$H?)SN<=EanZ$?RV9f6_W{YX0p{m);dHKrXhB=wi6@?Bt7H=gnYO3kSaUa{Hm&5j#p78D1Fw@o0fog9SHwT;J>$S3N>gI<$4A%xC9Y>2M;>LkB^#>9BSWQl5~eal5=!ZnRlGytKcet@#!&w7mrR)rF14>SkfAQDbyH6XP&Xxs^olKJH;vBx5uyl`F^Kq57BV7-~KRi`&Gf$Dwkkm3pntXP`g!F_)@BS=4fCCxe78%-Le^w9*gIbR*0u>h$DygZ>+n*?D-xfB?Fq&=fIw<HGG7UKC+u2G6R*!*XmK)BfF4wuraEP(3;0HGLpUUT~al*O{gUxqlEE<AM5+W60+#a{RY%38gOk0e;A)1QPAO1x+jx@qJ09qT9nafUy*`m^>P^E3j~_ky0zWziV({1;wG^>4KbT}<>UBUjYqZ~hGM^We%lHNzK!gax(n3i`>deS)IW(A>lJi^6{j9=>M`0XJRt8pp|Es6+~m|(Z?`(;xlFzwZ(rN1v8PAm6aX{s&InZ+7OUiq<zkgbD9;74)-8DjLhr2*J(Z%4ALohrubfNFd(B>y)%rMJ5O3X=Iok`$4G0aQn@R5opL($cf!;E9vH!l@v6}5GHD1myby&+)mQ(mQVbEa{#;Qx5>YhPAsdGr&MFM>=IRsj`Qy1(kY^9r#C#IidgDB_X-0L7``nHv|tY+z-rp<0Su!L<MESLUGe2q^_ccnPQqW!RJ*L1m6<14i!ErM40U%fym_cedazGs=|S@$$(z*9Tnh<2{XGiUz`g)AxaR`uo9A${Oi4{F;AM24HCYY0l;B&8>MS=Pgky<Up?IHKts;8s2XyJV*X?NcyV$DCp>RrA~vm;r2i<u37`|2Zcm#LaspO?8+>{9bKxYLPTsaC%n}=Nd#4-PifrPI}jPzm&?`X$K~H;rRk*t<NxITy$=7)%~W+P{RJ`&GA+S!1QTo=$T=4+fx#cwQs=?&s6VE3y`z%3#?Dh7^*RkkQjZEAFECr1cuj}#t=t8uDTOytgL^b44Bpxd-cpmpQ9NX4vjeUD)*)Hb1aOAcaVhi*MJ0rqhMR_^hn|MD+nnqq@h6WI=OTKw$dF3c+<kqz53$|^Uq5J8mbAFtk{$8qY&P-EXnmTaFC|gt;@u$Hq_0KiIvB7P3!wP^B=`G;g11wEs8Q5D#GU{9xZF`U+f}kh;r%QIc90yA1XD+C=!pUTK<*znx#%{Bs{i`nLs-p(T0n@jnXAda@;Ic<M&DhSjSn7zPPjB6jjRPrt}T-+=XlEurKQf>G{YkTMB<+n)Bux^CY23HP{#dFY`ehI^NpSASSvFE}~rcxA+xcuNuyf0eqDJ`f<<<44|bQBw=J5wF3a>1k3=)0LK7y)F$6WHmTkup_PgteHlqTa>sreUgia=dLU_pBFZ59G8NKGo1qJsh<l9$qD@AEGLkSfVx~zvRZ7x^kHz!*Gg)d30k%VE6w0K^h4O<$BASt3gcRBcItY+pC`pHypz<5!Riq#_lFck>Ej%IitbLrudLs)tM&i%%#=!ANA9id4zv~+vqljuOisk00=m-jZsuFJhfzqfcOll%iQfY#a0$>w@W`1x(u~ya9iejOoj=ySX8>YH(0?EVv@E3U`h5GdDfKo}64L6}O6FNzGJS;yoTPO0`gjKzw2&+_{MP9<16XfG=Tpu$fLxLts%7{|cGo3jP@^%>8C!4$ENC-OlLP4sR=|uk6<{%7943&_3yd2po8dl@O2q)%eQ>|KgbwYAbnP#&U{OjjvmBi%0F`GPMavL)PJc4Mrp?h2#qf<m9V++?X?KO_90P{485(&@bf~Tg6Lz2e+XRo6IOp$r5e>~4;Q?XwrGim2MYeL~>biUI(p`&24W)Md+EY&Qh;Xk)iGWKwlZ)PDZO-l&Xi%v3=sq=8D5i!a<Z%7#}cL@=ykS3=|XijxW9)2aEj*6)Cm~uWWaYbBESbJ;48_yVq)a{jrcmj6I_J8$!K?fzLDjGLChkbD-$|u)Q4P|$bMug^<meeB)R_jGYqwN1QjOg2x6eV{?$RuZU1(`t@mtFz|I~R*MtHy+;93hQGGR54ZJ5HBP!()+@o-{-abKIzQ6Nlk;Xj4#OvX|;dUWd_6N}E}N$mxha<Y+2K#f&Ati6JJpNd-j1cNQNKs&!mU*nXy>-Ae?~%ql5J8m~@bRB1!L0`Hqp)lkNV(8^+tJE>q<a-_OHC2J(dpmS1^YlbDim^z^sUG9ibx=ob4DPlPm9oJjVSJCCM`;2cgC{guT9lCUg<J$l?v;t@W;uS{Y;ury?ZawKzYM4y1UPyY+vWHgSB3`^^5iDzZ+Ke(CujTi{nMsi`;5`UDOTw(P*JBifNH4CN%IXqkW=ksed;yN*<XK#4{&N|jxkgI#$o%1VLcj`Whm)w|$3ye!bAk{IDhrCGGuo<`ode?#1CziKsbEY=<D85r$*>t9f1~fv3+#tJtYMRp#AwR!udH5>2!iHI`)N`r!2~o!f^)Cl&BOme7%((%+iTxpa;}r%meDKLZ?ni{9rkY9Y@oN;C0q_%Ghh?MZ{&!G%73CS%B-U@^&(BDJc=z4V(<Z2-*!oJ#52ZYwcqq#iC@H!+D<-r)5=LSzpLmH+f*!OycFhP5`OW-D^{C)3-lnsUn(mSSemK<2Vp8*E-JoDUi8uCO2FQM?z8IJ6mHnX0?X^xkzs@SVOE|b8)X`DEbO5W0S|cAzYdI(T<A?IT}86diN5Q{^N&CqTHv1rj!4xz&Ln=`8Gr;W5yr3gf5_HU?iil?`DrvqLlq?RLjU-<3DvxU8jzE%cRj;N>AM&S+*EGDTP3#U3>N}bBG_h$`yg@1<pM>o3lKcE`vcQJs#AOPixiuJFtmoQ(i}06F*jy0-#JuQt7SyFH_0@8|G>WBHsoWyt)(X-Xc9=y=el|)UEd#~A=}~}nvOjb(8@rjBmzA$9e4MM1+_&$%vJ>@J+;@%VmRY_$o%7gW{>-gY7^Wrsug>2Xl{6#L$h{o%IjpxvwVp&P#=#U<>Etnqme-)36l1)h>5wpn+UY?0((myf-wnrb36`P><3uC0#Klptz*?6<x&?G3AIcqWgQ2l-BXU~s#vii8twWN|8;}N0$iL$qFlF9KMVfZYIV@eksO4eY1fBBoX&*cTpw@n+L`jq#lNf59L;f-{hotc*~$Rw`datj)&tRC>jgJB(A25q1>SRL{Tmnw|BGIaS>;IN?nZNK^Uw-&zKar2y<I~zqhdK>gkKey(0Kb0g(}NebwiS%`IbABX(|ngMZlQaA;H+kN0Ky<%_7Q=x@It9%C07Vt#Nv^6+9UF%DaRVMoJSqATjdb7gnU2Nu|Q3U)KsO2FTZBeWt}mE@O|eZ6xvDd0G$RNt{-{4<eV1PlvlL5CIc!JWS&eNDBli&cO_=ybxHgYpJ^>7M=_gu6-Yxi}gmibTxs4+HCy>zckGAg_QHDhXryl3NVt+CX($g!1g9sjLmulte^h?ohY=uEDfH0IZ6hu9oigC87nrT%}0bbrgK+KYz9p^PpZn9Ni_~5&1Wf*5I8|n47M7BJqiZN<)^T13pJ92;1hT_AZdMbwuT(6fVD=5eXyJoQ~TwOUjWSrg445H*5(86ToL7baV`%e^b@g=#`6nOm}E5~UPA9u-_gEtk={RZXg@%)2MS*tS7@qz`A^|FDe#O)GpMUin=jtKT}emLk_cASV}Vus%_vAGS-o3IBS)b$HTk^F*-dscglwDJx*yVT8`8H*%>VSkMPGk=6kF7vY!yY*R{h*5))3l?-n&Gs>EY3PU8kpZ1ZF+wI$f4-To+3e`lthkCeav#hvw3Pny3@5vD=aRltcN-s+;>(5SkZ-0uq7#l!4bLi)R&NG6OAHU`7DWgM5}k3t()6Qx$QjTCj%;)8Ikn9z4snav=o*d!9{;IG45iVwo*_aCOzx%v5c=9X&Mz1!V9WGv7|c@<pAMt1S4SxEZFB`W^|!6e}W=hUv_kadGem8K3L;d6HoMjpZTHrT}Xj%1xq-L%MkH2y+?z5JnpEd&PgiRsLMx)MSd2N8p+(?rAEY-hpTp_kChT+v5gUd-a)X@JcG{f}9OLSWU9B-(8+<&$Vv<&RPY>Iay1=mttMc?OZQ1p29{JF+xZy{bm#P*!{JY;2&wOlGC>J*7bETcH^hcozf=)I(-LBUP%o7+42yx%;P9MkA~k1Ro?Ix#?{2&<i-`Lrm3H~z2dB;03pIpZ>`qzHj0FNO@j`2OKDaj=SOcFIrU2=G?ZRvu)<<j83vPwj@aq`h?e|!GE#@h(bd+@86{ez_g)-H5h(MXVH&M+v+(1}X67YdNHUsg!v3nCLTBQ71nh}|%?*ATU3lJx>Q{92`V)HG&huXtIrQImm`98Kk8u-D%hN4G9s}aH@DDtHv$#mbu)rcJPe9L^qpZXCLTR}`KJB=fk<Q)3wDSJdV-3;LEfi}~O3Ae>eN%DC28av(z5mTyjTgUc`yLMah)C%Ogvq$cri(-f^Q0RC-^7h1V4^XlOH%tyVPu1fz{zj)tHvX@l~_oBS+md?Sa^@5Y<>R?>EVthD8VZXP?5CXeeBq($ver1V^NVAE`-hJw=M|8-|L$VZa2nI!_pm<m=Lqftqms@`$T2Xl7CdDA%<^W$IEP<LBHW#LMt)gSD6p!JCh|i9cr)Jz2gST0B13td3j7S|INl4D%x;3ko{)U358;{YrviZ`4)6+2+kf{9KVfrH>yd^!bPQXl>s-qZCy=o|JxZMp%zhJ2YAsr=p6a+VZsL(E>8R%IVC=WgqluBxvCz+eW?1U08L*kb7?qw{XCLkSQst00q`2b{MQWk2LdhHtG`vy0hl0>c@aQ+l92Tma~RjE95&!~^V8FK!3(zsk5_Xh|Ff?+b9^c&7xklF&@jbon&wxEVcT}vmW?J=(-rtn3Ya&@3=d0k!gFV<E4bqET;R$CkZ_Pj6be~9c`;4Z3$d(I&LKxq8;7bnAmXxOjqEizVWuGs*n3MN0kPjE%~vuZ-#Htu6$JKWJvu=YEb~PzjC0T(MbYiFzO2(~S?V$>{+`;wzzlcSXeJ2DOy$;90${}mg~7vpUWKM0tK>$EBu8>K2iR2vG3B6cKvoQ?#O>Ts*ioucs7NgvdNtgX7yTPo0_ylALj-x@iBT2MLslT%tARTrcq4iEm$EIe=1??BNTUabER8Lr=hF|uFPdjk8m6oQNfhk4lgkXm(s1231%5x#rGmNM=J%_`5XnH<<sgSzyNMf798^O&7_SnY17L#=5BYnK>ML`0Y?RM~R`OR({g|J<oeeQlbs!=|P+_Ep$W9H2R||pa?@tZn-pYp|X676B20aR{{RH+b!H$o)knVoKTi=AO#5Z33NvgN5l=M3A<O1p^Ff!d_gu#8mvvXD!`VhP;l&+CoFXiZZqf~BR`#@%=$VaIT=r;je;voA~!LYWlV7}?N3wZJ`CWgYj8{=Z!+Xw(*qsJC$C_1jo865Va+#8CA6eYyW)2yH|7Jbl&qed`rJm3)LP~s}XZk?TIn@wsNDVUW=gXr*HPq9Ex9{_xS0c(+mhYeIj#JhgCQAHK-=vi)BtRjr!1TE_p7HxX7VYn@)0Ri0N{U5Hz3HFFv{`Q^<3aNT~-TxR+(gOI}HaZ+H(#9N6_#-^)@el7iQEVQUfUB?+faZ8*B9v;H`~s(9JdgmJNvOa3LyL83e&JUfJE;!@JY+y^C2+enTpH3}aQ4fMeFpqPTcz?=ETX(^d{6vO`^;;gH!oYjgLRQ|Lp;_)i>+VUqn(u>f(~CEMRr_G+XPsG4I3mMy1!dEMGziG9}tcMgX2wG)<k3}e#9!kDQ=$PA^bvMaHyVKI{Cf_(@1*ti;fT2zaFJ}36&YShL%jOcSQ^^G|<(v7yp3Ze8c6;=H)9Jea3QF995TbBFVrVD|={>;yG0)v(!;y%I;K_WR;2`?>I|{WV}ZCa<@@FmP+7Qf}ioSN~HTFitk6BPQTWSq+L^=5LaZtvKyIdIriQCB}G>l#JAl(SuKPpQWIfq(1<eVg1TgBZhgUxRWs%%QD%F-D)MRebB!a~lX7rEu*pO*SWx~B{wp69HRY1W$<TpUpgGz$?^hjH_$G~-ynaI#Y|lC~jKP`^SS}I<SxUxQ-|)*y?~F##{`&r?3TSb;`$E~4IBj$DFlN=yV9Rzk@(ja4PpU}#9T7ww;1qDQP=I$Le06Jl1i%|V1(UMSQ~D#`rb0-KGw82-0*OU-f*gKQoDoSx?dCe7E-x_ilMRmPHjb4Mho8$Mx$CA@NwbewTlXvU20?$;f^m~1jUp7;))U%S+FYR({>_zrf5B`3^=|<p@zH5wAsKZF%ZU7d%vr9nF!`VW>-C#U>dVa5c;trT=7Xts@U>?(*zio@f0MQ4O+Yl=^=^@%@P2j~AH|U6JvhTCr5@gxZa-A5!~_fP_2*aglNYAoXW-Y46bg|!v5)dveiZwWMV`3jc?bo*{?`4uc;t(!HD0oj=`;ZM`l5~`8AR7J1W8FHO$K%F*2F|s?4P~$X=hNS*x*1E7IjJt>g<ovD1mU^UUC&M`Ue3!K3%~U@+iH&Pr_l2bzhiA(A?(l&I*6UCoWeN=y1xn_-+)>%^E(cI|b^4e7Lye!EsH0Ad4S0c8rZ?d=y+{>1vrO7Ece&!MX^)@nz<ThwR+EgjQov=ZKO7!N>AiRLkH+x0mk+8GulMeZSFJ7%r{ZCA9|Wn^{>bbHPD1yk+j9xN!P1C!Y9=lG#6OAUX|O*997|D|02_obp~Ts|TLWYyBrSHduiSHY2ndwf8z3q{wsdWx!NG&4UANT!)%V0o1OBw2C;C`F2F2D~bo?ciQ|ty37}mJgB*4L2QuJk}g&7?b{po_gEoNAmMKc608TE(i^)uo_Y1}2FzgtGuMN+p*TnsAvZj1Xe6iX$yJ7ksf}lH77%|pmnZ*9pa#V|cmZf6WH;8u9||2IL-(NvK#e2|w5b>qA}A`l7@Zxlz}jG)D2GGlRd4HdISN}!dJO0ByUbR*xv{rsd^;+l)Tp8yp<mroP)dOPhKa$~@!=G&-BMZ$QBP2(y9vMdeR;~nfL#<Q#T(RcyQ@x<<oU!8f>JFs_;9%nCVwJAe}WtfBZGq2J5h}$pV+c@s(i(F2{O0`Isq_i<PT~dfP>un&k#LX0wrYzV&;B3OqEkZDJgrI#gVE5KK2<mq*hQn%KuBe4EUJu{3%fe)gTAX9V1KgzznbLs^z*pHwP3k!$Cs(OO&EZ2Ze$A|NbVlGW?M%*5s>Nw?Y7C^p>d8L@{^gSbIRedmBqn{PxI|@i4eS%Cb@eE~aFASA9P%geL1mKbQT2S2fQ1^pFK7mrIbw_$FN$<1DF;{S6mOb@<G_%?dnzvt7wb&|H-=`!&1S<NB7Ky5j)m;dh;J9FW2?UI^SUr>BJ#5=Z`&7a=w#PZPbK4ALH)%y`@k`SszU+?lY3Cy9>GF6$P0YI3q=%Cb%ygoLZV8op>?c=ODJHRj-S6&?X}8v<(dTrEK0j>c_t;Ze*G7nue*fC9YUTcregqJcoPKn+AZ@WsK1*vJ*q54r)I3Y`XEk2I0U?(X)MT>0919K#p`VT2d=0<r?60`s|y$ltgB_=Q_5u?RPLMfevVDBkpwad3){osnuuj_Wv+<6JxvfN)<Mv99dmOX+-VX{~C7=cALU*oq8jAC@hMwcw?1{eymjkQc69C?1}pC=Z*+Vv$suLIsIRA|X)$Kr6nhou8ExxTh=u0mVdxNwO(mu(yVg3R_ncH7iU=B&^pFTmS_Y_&|b5#<%0n>P9|oEVaErK{5gD15foc$7G>QQptJcE~YCha$6}ulA}~+Xo4n3@yeAz*hNP#7b~@vGgH_nN^{-TT4jn>+ACf61ce3S$<|$6J<)qJ1;qsln_8PIzBmx;>f&1St`7<c4i_*Ld@sJYYP(_DRlOD!G+@XSNXK-&LNp8@!NEcvj}U*c7`c1s|Np=44GM8Q<RHvnC_++oML`S6W5QwpiVq+%XrMr{rKW6Ui1*6}fs6-osRsyjVy#oS5m=%trb<s_3Yx;T7(ilzg2Ke)l1Y*!6&)lL5(`z<nyQ!}KoapNpl0e?3R9X20fc0OZ(Y5@t+E6G6eJcDw$>wdHBI(`50VN?;az!kB{Gh{Fu|e11BBa4RlYZsE$)DVgJfRExaz8MKm)a>O5sV$7lOfqh77)M<|q0}5Fi+j|9>kdM9+I*2t|nZo)^y@UrnA+C!$^tDC`ImOgt`78^XXQxnwHrn>Bb$Ox2whM9{HtZv&Q!hlR}~Tqqne!ovd#DjppOnUl^Sxp4h|hf@rDATmUmfvJ@evIEUW&HHYBCmBXI9}vBrd=9y2NbiiTy&baW3WS7$suo}E*JjXQVX+730P(C|o$I7GASorHi;ixO50vwfgl|w&w_;DVz>ICB_th0&y(z!2Vy{FPGf-DosvN}A**pL5tWIyiJGnXIE1r3(aln{_5k#Os0tznZV4~t-kwHTN80x*(gAy{>-~tT=JU&cpkX-A5JZP-|JOr44g9{?yAbC)qt5VnANn4DsuIkMdZz|tQ)x2}AaHaINdz$hMaDwsLj5^ckb+Zr%oa)qjT9+xa%X+EQyUI)9i7}O_cQo-%AEziYo%<cl&AH}KhUH=CNV(cd5L@dKT^>_T1X5E^A*v<=sva#w$Hr6f`rg?rmOe*@aU!pt;b0N8R9cFoXA9%TRjpLoiQ-CM+Lut{7`-?I%oN@>0PV_PUY%y1@>C)ex{=IrHAm#8Xh>7;b<bYViIzF)h*Kougd>QNVD=;%r8OV1@+6J);>S*ng!V;AF$+qX_aC1bt@r~IWo9Le<AoFce^MuQK-YyjtS)_!ikHY$nnvKIQdY8&<>DMA{)1xAQprv<R!?Tpt+Zc^A3A)rBM|0ny{mJjJ7M0K8{cSH3AL5+itDuL#d<r;IwC74{AN=)JG9lM_eE`KSjsEyJd?M?b>361*M=&1|AuS)g3UM4a7xkej7D=xhmRNtArcfGK4S|nj``U+$rDU*eWza>r_MOS_v8a&xaq5&??f|2XO3Xvhpx483t`jJIp2~|=+00Akv8+cRzsLKJ^n{1ZECw3{m;z@Lfm1@n99AWjgi8Y%DjPsap;yWeY&b>L^|~86O(cK+z56())WVt9Y~{m2a=Hk$&a7}C#kb;C604=v#k7X=g3^DXD2mEq&TFiwf)d`!43rKxD6R0+-!V1l#e~{EFa-4v$Hs-Ij#}?HmQauq^RK8OpV8psZ?9-wo$ri7`JR1PRCi@7P~FN5EjBDw=`2zOH;ux40E4;$<Lb}jk3{Rlp4KrMP&%<K+b_2Y81z4pRB?I%&tx3+W0p}GE`6x7}jYjC57pH5PtzLe%ve*ImW_lxDnxuFzijrk*@AZE(1Oci$JO^c5?IMTPHuXqnyb(=YjYznOqEw^Ej9VayZ`M6Ani7l#fP6b`|L%F1ifQJ^_2bpM1Kfo6llp9?xpc(gtQja!YsKkTG%<h^>v&1Z&ABk33EoU&MR_6Q!;CW^8em6Q(g@TFJ>uxG}8Lwemq*y*Ry`->U9YJQX$VM~kgk)u~M{TMbWkMyzG!o@8KX+Js2P&nU_}W*FX0-;-JcCt5A^>6~R+jWaJ7Oq5Sj(r<KKY3;>WEwr@{vz@5F7$fLAlF`=q;dqF*V=3X2^!@!i-hc9)PF*}vQ`WDp?4;?78KkcCWM#9=#t7m{BeARegf~LpQ^aWhfSzp!vBUS7fSo4*tOvaM6SY=`4-A^35fBJd%Y%PY)XF}SSLmIl&c%yKGp5$I^SOqE$S@P?31_yJloNUfi4OsRnBvKSwzW7Do&41;+4r7{OJ{^24v4xbyH9|Fa03K3A?!K{A?Dl0gE)`;0(*a-(L5-6GcZVL?y&NFE%hBSe<5bRN82`;5Sxt)?78nakG^7%gE^er)<v8xTI8kI<K1&x$D39};^)(xqO>B*cwjf9%VS+Ly>v!EFENp#)lZ1oG;dsgb^L|}x^R3vx7xOfhNCgr3Izi*F%t8zEMIK1TgyGmcue^>Jo5CGsuM!$#8#^Ip+9R%Nvp$Eo_`@xITR-OIh)DlrZ9Z72$3zWECdj@_Eyw01*zacr$aRMdhgYA@KV*r(4`(%kvVD#=W{oPx=2|#Uj-{o<)!F{V2t}xi7Bb0r?b|hg}8{RtI0H-o9bSiU`=ILR7YJS9Vl}ej7m&)%X{ra?~GGK(H!NCFyoi&%~D@$arKt2^z=`0ij|?>)V_a6-D}^H7Sk6cb(xpSQi})8Urm4VBt}KTtH!m65HRwKU;ba)ODk<9)!I@`!D_;^%GBz>RgKf77$`Z>n6Xc`o;a{$LMg-of>E&=esD4_QG_c+(ab+%0)|IddSU6VRH%?~@vBmy%t^TrI&?16vCyOV7uPpZ9|dBYr~Kx#{bo@xNP*b(Ajc?9!QA5%c(afFYhoDZ$RbE}=$3MP_8jnCqR6wKfbq|vfI-XDveMGmq69J=@hFNQ7XCLJO2=JlGkX^o*=v6C*k@QY!6sl}|Im=TsySx<Av*|ERko1`h{%Pc7BW$!fmQt3W#ql(w$hJSuv%(WH}Wcy^sZ$)Qh7Y>KLK2MI06+0Y+Ra_VG9xFX*%A5gxlJ2n+*%m{RZNjBO*wxgqix@Y_cw!V!jfLH$rGB`Z9{O*-)k?L5;FKhQTLUKBD6#(etnIGY$fIM=#fPT~KFC<0arl4vu$a9E*?<5fKsOE}-r*xyyX_?jkjyYeX$#nl?Y5&qwp?^Vp|@c_QYKnadL|PlRM82bD<nMJVli4eWaCUg=V~KeCbBW^$bDx=SLl2-;}GcM+3HW`s)~=AH}pKncSIX(Lr@+qUR-nY^5o93=uNQ<ITS=XSH>+=U~M$q$df#{FS^<l`PYW35;<+RCgI3D(Mt&sL_beEq!Lwr$(C%V7uQwkpxZ{4g)qT~WIz8^;#4+xg|(uWQ@fFW>yFN(FWr$!Q{pVHif4n&y&FyJGi|lq+%(bV*#rD^gdPSjI5rnyy{#`j2y;ie`4NyXG}H47)JbFsEFuSuo6UNz3J+k1)%Hy$<IRDYEkmoPVLX_PADp7%trC;lg`=3Bab7m**3$Tou16^E>YPNxw41kKuxQxPYm~-ysr_pRW6WqBbFySyGopq%J}`vqMQy{NknUYet~?@ec@exwhct@f%+NP-2Xcm;A`yOwIQfweeOo!oA<EvXt-AS}RPg#Ma(QpGzsLjdM>CI#o@bO1_Pgq9U9y>zDti^fZh`vnGH7(?9?yA`?zUBB4A^lQ5GX<f97}$`J*m&@@Ryk{M+f7yu9u00BTi0022&6hdl>Sca!R-A#h>uT)`vw6f8mGF6IrfP5T2i|(9>U4gz%k64RJV`1QRK9Xu2nZ5SwjKQkQSWBRLJU*b`<}KtS2u%~-#u{npI7ZDWAEcV3DFEzj?t7;zN4YM6CHaxao@s+Uu6%p_BsChxlR0|Ik1*=I`D7liLWH&sS*VtWq1z}qn}vJpjJC;iz2YXLP47UEv5Orj5--@d&qM_5{HXPi>plIb(!FR!e@CLSUGpd;yo&=A%)=}u;tUyU^*-!5$b^wfMrX00NKJa?RUj{9yk@6_w0~Il&&N|`l}Uj#>X@6MJgs&ixDaa<&uz+nZp@^M=UDTxK;5ja>c@YHGo$y5WC=F5nW_vS_*x1ncNa%zuQ!4@M^!HdPO||Bh28KtwDEr_7S<Spws4-|=?%%2z-Ze+rX|!Ib3+~ousUG*Th!MEYfYjf)<(i)X2J%TV|48nw?YM84#1r95C<$>L-SgsTxj5?w|R7zr-rEEr8zTpwjG*%$Zv#+2H!YQ(Uj);;fzV3v<EmjY-vP2LU=aDlXMvcL};!JC5^&o@Og<PO$dMynw`h!-S{t@@Q(&5p(tQy7QFX!s+<_s<<lZQj<NIV4&8x((jI1Z*%m~dCGxF!V3EvVC|CqeztZ9hC=Ls4vD70JFgg&skg|9}3~X?TX1Wz+B#;#T^ZPNow+1W;EwsA$W;Qqz9)>bb4q8M$<9cDs%6JOHEyMS0WxQTkfwS~n9S}L8#f?y%HmD3adZk_T90j?Kuea@sOR=vmE@5PCeX(#dV!J?TA%Luy4{!D!*a{tK5x$1tWvr}$+5;`S_K)N4))xDTuyF7cTkV3R8Cg@~u4Kc#Z1NTl|4zJ>j~qg#sEOCpht@kLtqxjZe?xYxv8SGUK@Rw^1D*hiu&U9T+@o--QIPNK%>x_typxEb+Fk^YDxkqG7DFH3L=|l%W!R~J)xcNwBUWfLphW3XMUFQNgia!d0!6<jgN{+=7NYz)-FhHb)n5?AEH_VVyDMUG?E}L+!#e|JuZ6V2+>=$u74$iVIdP82o^?<Nl>)a}+L;e&5%leb?Nd~XWEz=Xdv$+LD(JkA)@tAt%vmA2<*PO#F&aW*gkc&)TX4kUi(4aqYH}bR77pu0My8+P*^K`g4YFNh{GhReFnyNr{q$&cfW*65t0S1sp@wk*{t)y-B}pz5-4R<ROH+PT8pG6xj5xRA(tQat>;Msoi*2-%gu&LDOke5BMPu4EX`%5+ChzhHW5mGPk*L+P!PIOg0e(EM`Mxsq#?)n9CJzjb;34%gBI%+|yp>^NTP3AePjnt0LW9Ew2)9NdT&sf!_j&^H<RZo;9JGc6YcFIY)q}YZvSW!&dw19Z@v4~GNb&h*sr&<3Cr&CnL6o}!u|J6Crnz|+6z9ttpmDRK@n4P-sJ@6-j!4Hjo*}7wR;s};*_5B^iQu<}tz}gAN389Pg9Ij5K?SA)4sN-J-WF%dTd1qO5YvRvg9C97!29GndP-{sL{{h`!63gg$u`JiVl=*=9-SUX1e1Iv>Perrl(VHei#q^9coE+JU*6n_$^}pQ2T$!Y!=zgO%U}=C$SGgJ*tX(4RAWn;3QOUHX`7k2D_?hI0hXn|llj)06$krwd<Pzs`)g9quutgi32duc?3^p1>oI@?x`gBKP2Ng*8xe+aZ8rK(%kAhk3XIExk`=oGlJCEAthV@4K<3_-B&s+K13=Wzp4cT2VdA<lCkm(@P<}K&Rrat-eln8v%VP3(>Pe(RH7#`7<ng6t$e-@oKbw5q3~2{za;@u3DA)DrxvY1Om@_P*$c}_H|AY_M_RSKeo6kj~6ES}ztDbp;m{~ead|-M_fTCCzpAcEY2aKP}7Ea4oiASfDCS&n|TFSj|V^v({lX1T{XTAI&V}%AZi%JD2Z0u@!#7xR85ey?TEn*%s+NW&pfG6|WZQAu_(=C*}HFg?aj}MV_p|#9`#8bmgp+*G)7%Eg(6xBh!V%vMjwrP0VCNU{PYM54+DKJT4lNX=Zg8W6)bg;T;m@+z)fFjVBAN1CVzzxjuhDH+`^+ed>5scjSfkH+6e~G#rpt6EZ;|22~hcj1bN0gWc#81DO!s{sQUZb`=U`4#(({~0TH+mex*%}(UX0H;2t(3Ck-RZ6y?dU2^s(h1?Dorp>eyzqb<1=iv7@<05{1aoz;H1V|*epBr^CCz<xW{#TI8YuJi;~6$0v8uo)El@sNIpL2_P$ReWPCV;jN1tr4a*|q{@&`Y=l)h=C^XY`8zG7`DyTR$agqr>SOJ1N8I=-gz+2<Y?VG_qU7OEJ4Z{sBuoPw=$|eI&qW;4bd2V_#-zMP``tC_aNw=y~(EB*>;ObIlnfeU*b6=J7l_7{)x*m$qHHj|RA6(uCDg1LY;g4jYEZyncV#x?x52o0(i(4->;)POmQxrOFBIpNHp1yOFl2r(K>d8J3IU%*1ktscEa?rZpHmGBAPVwEP>s@i$*H3P2C{g#YJHF*p60JTM)axB@2tf7i@tRx#Bkuj0iFP6qw}`$ll~fp$J0tWNz_j6KdPPX8zAnS9B1DEA8xy7#ll2vIEm1X*A$n4s+r9+jhKS90u`tymP}*D2FU~cN@$i*CO_xFrXeaI$+@TtR;jl{p)hSCESEg;BGLf$*{L${vzgOcsjn;?Cf8=h?>(wu5_Lr=_6tV2jWxgWtFoo4?ez$901ZOb|hEQ&ys9w;+sPE?hqS1q>opr_rZ@BYJLno5KS47eNFooWX0GtltdQ(2JUm6+&6cP&Cohkc_Y*&7@K-ZY(?2Q|}T(z-|r#S}>==u1Mv7+_g73tRFCt!Y#qn5$T>QoHgefzKyU5|%WC;i-enG8wzw=L-_<IyBreyF@4jPU>5RS)u>5Eti^KvP@I6M!&q1c`YlwR$QpnF8`NOo=h_`9Sy!zb1SpZrK``_>x+A*amrd|3nLvS|krSCzB)9Nf_tP+Tb$L4Xe0!Dtk)G|7SJaKwR4eouK#6`RS)^sw;(Tt~{gAJ&{g)8pR*4VH<NpKth_RAnOTNr+o9Est#zR1IMi=2$)Y*d3$dH!)0h_1g0?8Y&h(9w6qZ2o8~s=(;s+`D}~VuS_$;FofsqEVP10&S<2^;bp>L|aeX%6sC~6mM6QU+OB}t%7LT1*t}PZ6`g$2?^^zZoryFa7<>@3H=-hzzE+VWiT~>@4CEHHxzL@QX!Rx-=wfKCD=EOxT1rk^3EcqHa%Gz&e42Dw+a_P6RH?e%JPR)iA{cPm}`%EP>206Hq)Zv=%rQzUXsd!NTdH-|uJ*snI+vi7rBv4r6NSRYALuw*Ntxwl&6`CoK_BlQEd`~LU$fX+PjRvYm-SH#LnD$DUIB7OeS@I(Fiae`swKTZ@dGX}{3~eTaM{GpP^on*R1=DSq-Y&{6u@lwWuX17G5|xq~?7Y$W`}q-YcH$?86!Os%(1SZI?RwQpZ?M&V@%RSJ89Gkda2Z=Y2MfaOK4sgwW0J?w58ueKRq=(wVy9*IM<m~0zrI^J+thm9p9ON|&ZL>sg&iDgKKyyu7r{3YfQQmlBjEg2`OEDkaPhCgMfZ&y%<+6xA)C`zPmFo*IaqW~JUJ5<PDvc_2s4AjGB#7iBAS(J-V&_{-#9`*QG$3dZ8T+g`MsM)R2>C~PFj_en$nICo_(WOT2AQ;@?nB;8ndCYYeN?D@RS}ZgxMk}%*TR74<2HCaE=5~$XL!zal50Hvu>gJvk(K`wa8HsEtwvR#YN<+&S^Kt%KR2oY}Sn1BFmrK%08`R10ZHa*q`D8k+4(YPzY+D;ys|N^X04rxySRs3%(#@?<xGZomlrrY07Va4&opz$hDRBmo{|$ptuY{SXfO18q-MNECZV`ZP6hiBK3pwQuNgGVjKgv^~FNR4spp>KnGWdNWtYCL4He_e>Zyr+eL;@i_eli&&cd0f%0)IsoJ9*Di}eMBJilcsEFkbXg^Dyk(u^?Qfiye_?6e+PFZZw)9`gZ{@4>2nWiOoG>Ct=Z7{ZUq*;-}6T_X%zc)D_YJRVcnNJ&7Oy^A9r%*x5KcxEpRVja1$ye20Q_lF@QxwTg#p=5|9`*|jkuz&)(F<q@2@`^$Vwm>n-3tQVPp}1FP@)c-7%u(?Tj{i?s35MaL@X;sPkZWRA=c3qmmq04o-}M}T+k<!f6CZqN*wjqzuwp#toED#8je<cqanCrL*nJcrf-e)`xfGuE`xo%(m|ibsGbDshFrOkg~qltUc4DJRMn}@`#+!e7-7yxc6QEdE_0DeWSc@oEn~bHsBu<A_%vW|Hn6hy!JZ?lb+L2f1SyY6M1hDdq#B4`hsC0kz>>ZjvX%z)CNi)1L0M3*K#&a4%@#Z>Tk-Ba$fH2oe77d&?ykBGCNNK}oC%f}l<%+6chsx+%}r;~RLenEU(V06#d5CUIV`1CU>XpQxNFt{N*f6pf#)-h7FilJ1gy#ep14v^ICD_%k3mM`+b4zGz$9Ye0F_t+F139=>{3us6>{Trj29_C7@RKV7iH2m{`r3t4-O+lO70?k?q1$86wc*fwkjYTnsr;hEx_>3EKQ{5GaU!bGiG4IS%(B}m3?9e_)IuJyU0&#sMQ#(xBVziM;PhL%bG$FyPwh|v$}+tk>Ze+y~xXY6|~J*3<sQ&xdtWxQ6CtbkaS~%COgh-wZON8T!HAYM?pdBa4wsGPK^3nB<v=Aw$nXL@%pX@|4)C_vaZGhx`nxhR%pr4RhO`#n3%+WSJHGLat;0}$Mc^$^$P$~q-m~vA?4jh%1;Z$`~cweNrorKrbtsOESR0z*^2c<tgr*wkpe2s)fn@ksHLDiZE}A0$;xg6h(x~OmKqhkli3<jybF&QsMf>uo;q$W`7UYeAl)IE6FwR?9B9w+3lv}WiSs+0PjuNmSH<8r&FL|S+pU(l+suHj&Lns-d3_R*_f*6!)<RBFOnE>`Y=yB1#vS!;lS3;AlR&*&07&s6=$kyg@z8w}S6kl%sY32BL+YpCeo?V(7f?&O5pD%4`j#!Yb#-Hp6)eSaC~9<dSCr%+1XEQf0f~Co>;=vaDOs!0F6xQ*af~%BsXngBFL_&)%;|B!PL*n`qLs*7RA4Zq5+ey5HE;~thrbqn+NdVf@K}{?SN{24(>@&r9&a#D&&x_g?U^KdlUF9NlH-k7Sf(hgp@f;fRYEg<vGmSu0hh|k3&z2JXxKv<Z|=ESabKDu3yS>?_$=Kf48+8#j)aioh6=|Uvve(R)E*pp>}}Akm(K*wN_f?Nxm#8gQ!fBC=gC64N{|QuH|sQdA!A-IkC2|dW~9?=QD8!BWa<NF2{%13Q*yYA`ec<87-lZoj~0lPdsvO>v2|B!M&2pF?E$?>9Gu+61=gwn(E6Zej@3;^!#GZ~3rhSzj~iBjfu^Ttg=EQCLJJ6XcVj2q_Bo|eAc(c14z4!MU=z;aVWS=b9N%^+jEjT<_#iU^Twke~Xr+fu5Vu1J+1IefBkl>Q@q;?uTdYh_)FzS@9^P`x(M>nR0<$STw0W65d9r$!9!Q(i-nzL>J_NYNok2K`4n#Lu&lY{K;1ec6S^)$6No(<9<l9y{>Vq*RND4q<3*$JPbgKf9pm``!_1#t-Of5dqs01C&0g&dUuMHyp=gU(C04N-`AcX94-VvODX5EBTlAvkHU!rzuY~|Xgmd$=&UKql7W&`eTMhCJIK`;QL%pMEi)j$hWg9<iPj=oLk_yG!uPxD}&HuCBp9C*1PWu%YbYOsXW&k*arlC?ZtmsZceUZEte$N7^T`M70^j*lS0RW75gj`o>x^TB8%<xHtubhSa+4#qA%AyQZlW!sp+uxUUAsdUu8)q7e26@RN31OFi9{eq%#6>Xw?&&=SXM<j!uz#%JNo0_FZu)q>f@OWyA6;d9E>C{*XE_QEqTogTmaXqy>_<-j-jzIFq`wJNn!6~W9hQ!bC2y=m8FfbJ2EqZw4l|nSE9Xl7V@T%&}Hbj-d0}gHht-59|u{f$56tV!cv&S#SK-E6D@bzonW{0|yNNRK;vxu32aj`T(JROeT&cEo~GvKV;W3=M{o;}zQHEI3W(m^`o81YYP!wFW85Lzgj72Swp^FG@R0U(ZfX?;*iyi9Upz!%YHV7x9q1Qv2&7nYnpolb0StKl_fnl(Y_*V9Yp#F+Lf^GuCqVVO#D3>^T03g>)l?z!S)zr}PNHxw2Z+|pVgOt1_+#@wG#!U-M_)2hfGjU&CMRjQCGRp5OeZ|WmKNBrttb)hF{4enM$$9>bYcs(ZXME>q4t3Cic)fDn_EM9HV1;{;x1FC_*{JaEj$XQWqH&rxfyn&tS5?v_1q%7=sJ;bnJ3zQ=wva?ojK31A3gaDfDO2jSVdcmU~xf2&r0_%6@@GGY<2%}RFaIK13vPd>HjfCI(E63#xk`by(;AVAagE}TuDSq}iFsTz}`y;m{aI+j?dkwkrJjuQch;=mhVKBD0GMl{Me7zZKdTA}7D6oTPAYDob-B=xxRnoIFQ9&8E(R4u(TfooLWY)RTSv>jWa{-WXnm6sJ-%NzE&-o18mK5m~dikJL^`Pch_ZTe;L3?4{ft(PVJ{IA7gBEw0Cl%z5>1WkdX)%ynN5U%*Vspv;IrX{HE6@Hx+O;ij%|u~P#cG40p;U*4J}P{eus9ZScJyI)|6EY>u#0DRW(BG<IG_Cl`%{Xymv-_}`ncLiFs^LK?I?KGRGsj0!I-e4eTmGyplZ+0&j1J8z;Lr5HY~EWGA^NkdvI$09#;(B(AbcQY`Z0F>>`eiV|nRaI=6;#jwGr~Px3II1C}4XcPsccCBAy#TBP(DwcKjTiSBj~ybT7ANu`J<8_X`&f+rad#>(e5TwOTv$d9<JV=<B1<3I0tzF0D!DlC~NA*P{>?+Hygj!)C2Rd6XpC|`v+mlm$Db$rnqR9e|MPO7t>O-1mqSzyk!i;59KOkppM6Z<(+i@Pz~%!~6hHTyNQiCwKQgG{LcXrgdZe|6sN$%FW>69|VP#iXgBro?k_+4*V1m#5oJYvCgvDlM;d@EN`gQCd?2dv88t8O%8#<^(H;7Xfy#Lz#ZK{ztE|r87-00*4C|<owwg1gaJxX)jB4!FdCigzUOIk~fUi(tJU&BE7CRTy1c-7<-nvM)XF*f1fJv`Szw6eI~CF1`ccE(r4U}10lZNZP*-^;#0kP%Ma*V5pT(~!0>=!loD-0t#RJzP{%)@P#w_&0xaO>%D+m`>M<MZYGMfnx!rg+7eKA<t7SNoEOF%ZvO1zSAkSro`hsT`N{keXizdKcKr2TqQ|u$DiKoya5)=A#s5SiEY1@MG3&(A_PS*PmF<>zVO+8~lT5{{dQxX<&*Qy%aS(Cnz5B>E;04|M*9iwFv@ax}GrNHOeawC$F@N~=%s!>24#VEr9?t!@NOFma~zFci|H>RE*yO>pXD_34^T$4;PtK9?*{Q)sFin@V0)r~paQf88=maQ+r_htY_DFagbkeh*r7gvPrP}*>N&zE9U(f;W+$CRHA$dSIpc!A*NI3sAk!(`BDHp>5Qj)*H7x4Af7HQLQO6T*CbikdRpd*I<oH<6XHU}YFyDk(_@DD;76cU=W35C~f+bL9-q*hgOX%=#LK3X6lu1>UEKABy2XS8QzNz*j@$dAyZ0w`{M5;^HrI{<!TBVKH7G`i2phC$G5T{a2jfW`q;D%MoSaC4~3+;4wC24E9)Dc{q4KFg-gUcCZ|A>$^i$&6<Q%IGk}nzc|D->KnHEwT&=T-3%dt{2?kPQ|-QcUwVVM9)#6VFvN-h4@kx@flDVGfLdlzg_1GqYD}($8N1#L78rYVr|gNa=b3M~;l43Ul6qB81%md$L1piZ6?s&FY~qHKOwY~6@O6K_cu#7Qqd6^tsgOlD94!b%1z*N1ty3-l?3e1YX*gZ$g0&{aDZLyBz%X@gh{dT_KZ{woTNWY9ih|R(z^$Pg8k3>okcph{Tr9h}^if8)AO^Z&>;ms&b|lROB+T%6cD=<6iN)u}W8)<j$eh<v>k>WH*G~X~AunDt@}%^G+I>dF?wZb-c17)XP9|Q@JwU;gUhLgEDSowlMLq2Mk$?+<Y<8CXZ;*kjdz=Uw9K=lJyJ%?(``<EEZPYO9O}KRVI>TX=hjU#s*#r`mm8y@a9;x`ia+TP!s{cY;9C8i-;|;OuyDSrK$2o4==-JcEFjXoR)A+81ZHB}6Z@-0rl6uVt<_V^K@tNWH#hvjwXme=J)5?LwvYO+;Z*KcC`krXrz_DtNx3p5)3(2>h)bO;ETPOo36E%Q$A})y4u_%s^VtTV!wxq-X98Z3ho227dDu-oIlP)<Os`6~oHNB2&c1)_f_rSWR7Ckp3+_OMhZzEPf5Uhe2nWNtt2#?mk!WrMT))ZFc86CN`lHe@O&ya<EKGHFy7CiaBr>@n-;qV+$qDAf;?G#X1*h1Pfxei2K6JPEB{3i{yjoT{{1TDC4kaTdB3VvQYpKBSzM9||5?hCX*)6Slz>bD+UJAYwb=qXC|Kbcg$Jj&vuRy;dnrs%2G<rqISQBIh<9TXqHnr~}a=Tb7GG_l06-_1QHf|%8Q{2`mY(x?bhi}=YyNPt3whr6Xb&&3C+W?$ezJruPRqA}N44(50VZMl(G%Mkgu5dctMi?(TVlv{2j#T8SK*5mHWG*9plwjM;SeQP5G3n~kKSX_-+XQH7L6Qsj}S~u_|<(~cFdjRn2IY{&?T3@6$>V~o`bCQ-M^eXPVanDtTbSbT2cFry}l99WYvB}9gErKx7dg7kO{vp8YsF7*yvtd5tF1k4Pr?u)nytcdSDfj^wEj6uG$<(AWqrt2%Q1j4`$bDdIEW`zQcudwwD<n#4K>`&;tZcfO1pm(heFJJ;do}R!X%+YU644qov+WKWy@PYcip75zuGznF?r8pZP^?()<|+UwCBr0v`*RAp27{5-1fa%iTVsQ=g{tSLhowY>HJ{+emyMIBVH6zJ7hE6aL}5QHP&6v1RVA|d*`MTe-p<$;Eofn`Xs6Xu0*N?Q+MpU@_l@E_<qW%PT`82BZ%kz!o=hY`@h{;S<@dqQZ|W=ze@QI=<^st`w4t~4>$+6d?Pld9?kWxN@i1acS`t{q>vrU%W{(drjM51F&MpBesd1oRBj6!uk1HXfsZ3`P4PnM%imByi5jDfxx`Q2|SFw#RX9zD%1&&H0sNIOKvjGd?mt4542Kr=>)s$>jvPi?sjUELBarVGJ_yODw0R(whyU1!K-N$IRA3-A`Tttg5)oY?VaTJAS=A&RreD#A&z5OUSj6BA6@^oGB28C6DQ}y}gA^W6$`#o$qB&AyP&x2Y?z{=rzKp{FE%Y%PE1%oMdfDh~TGEu_lU~EdxKCyZa@Icr!w~nnQ{4`rf-ntnt6}c0G&t?4~j~b(z)`^SJ%-;5NN6}&;yxMfE)Zr@QsgH70*)sc+JBs}%q=%D~5Znmm%^tWK?JTlB2ow|wGjH84l{SKY#png?p}nxtLY8Bahe9n;^BsCXV|v!OIQK6!FtJ1C_iYx3VdFxP8W<#8mexdo<k~gB2aI!1G73SAO0iDD68+k&bSkP)S95~>EZKcUaD-lR^CTSBrmF#7>2sZN%aMzy(^Un9#y)c_<mR%PSRxM!GBplHZf0elTAF$bM;E=e8&fpmg^g=}Jw)#;le?EKt|%^_GdFMvh1ZrTh3_*oa|v>7n4X~XX(AuG+t|(l*~FvRu=JgZ7E<FYXQ0s;$H5P@CiM0y3{+GWU^||nNC3XH_bSh07>J|%uZq@4mk`ZxGr#PgiCKO}?!m&A`K7{{<U=X!tV-i(cp`@o1`{s#G8J8cEALW;OD*ow)<(WU(ah4~b`kA8vQqVaE!v_qxG>wJUIaDBF^=XdexNv^dDub7?DX?_Nsvl3N+O?LAKL>RZer`mFq`_!2`^6N7R@EDCcLD~9h;{Ru|C9RzB1yaWO)TSDCoYW?w`f=UAHWB*ApI$v>TyLlR}nVTj<F~7wZEs-+7)tDht<}LjK=n0`%ZTyt+e`v_rp?GdwUt^cvqk-&(+mKtRGOqYy)e${-cRzBQN`GPh15e7hU;rTA;K!oU36NmmT|A%;}U=`}DwLsbfjg9iYU^54PeR(TSY-t_24(N+33+vc%DJalc?xxEYd1cmOP)6g@{jdBw(0-lIdd2Xzccl@MSu-TaHP1cyyUy%V*3Ac2wl9?4UTuyK@fC<lGQ)y<=aUkQZ-P>5f$EAf9uUn?Cc&u;n2c@tSg;GJ68=-WMzovDHyQ&tqC*B;9z64KAr@$YJ7#7(3E(^&Kic^TZ-o&jIbuop=T!eObe)C4`Y|z=YFY!G;_itdwCU#s;KG%IVE6<Rz->zLz+_!)k+<4aa=T|R?31Vtw^ne<^!fF}m_zw;#DK=M?71a%k^8n5}7pwyt4{pI&Lok2jhm9jDET~o+jg!RBP9f`3mJx_57>fweADv(<yu(x>pkp6<|4zY3Gb3?3lV~4)5FI_ZxcpIRN_4jM)7caolF%uEm7asK;DnD8^t&j1#k&u)iALNC^@AnRwS-DR3xE;Pg)JRPUJf2~+za^2CO%6zSpcy{6#p`bjN!QwmpHvd=K;c4ayvgyv_lK<tgHD97Rr>giG*Ckj4*dx;|}PYl?nP{_tnQn+jZ7lrgK3NHWou`=#fKLbaPZmwH-EW-y;69c-pVgeLhZKB0P%O2&U|=AZN+opG0o}){Zxu?){*b{7rQ{dl-}%DQ8p=#BmV4;RPJFoNEU6RYtyY&AR*YOK2i+`Un&qVzBsHAoz(@XjsV+25=}KdN>zsH;fZzfl@plW9~}9o%V15ZSVeZ$nR<y6VfPlGaZ`t5H`Kdi(>;J$OT}P3@UGXJ?1$%>I?YcrHqRMUxNGAW$rqH!5qbL#GC_Mv-8a{g1UXu2BhhK^*K<;=0HSPOyMX9%qs&bNZ#c+$rnCcd!%fpR|y>2Zh;SqVmrIi&`EF;DnH_x9hkh(5JVvhg7tc(1V1j_el`Dz0QmcG@`RV(9zb27F4!snZ*Nk1r1Uhlp6a<4xsP}@%T@^_){bl>+Qs2X!*7LB7*@Y_h%($aiN+|xxpO>9fA+WOfcuzlqVIGW{1525xFKN6G`ED?y5?WQL=QP)r*{N$s@73CG0k_|Me)wU3eR5Q25zjq3}?jmlwgqiHHEL8bV<M4g@~E<lLQ}P5k+;M=CBJn)k4ntlE+I#eX#|{Xxk&1(bmSmPGpQx7w(TA6r#Ph^AM^9S<^{2o=^~?JJ`a;ntog1sD-1zWqkq&X!Fheb&>tuOO|T}6{-(4NV2Agfs{z+iMXlr<H!e<uVE+yc!6Tv#&!T18uV)=W?8@Z12F)R!Dz))S@m*+{q1&>J3XG1K(X6Msq9J9ZMYXqGJyh(Xx)(pp0qU%;=LcslCS)%op!~Mf54uN0`XusfN_{C#y>m>CX2_(5`Yy@91NtF`)C;Y4l_NfSd)&fgx`<Ks6{M*LUI$sH_s7+C|#aM%xXw=6HSiYlHfo-p}k2k+oTOuJ6=O39}4G=bE!G1?~7Wti8->Q`$A1?1W7u0rE<D}>0c0SwXIucE;<o)OlE3|l}rslT79MBlC)_K{sIX(($z;d07HV&<TVEPGp0P=!=JPuxS-#h<0oPg<wm|QG0QVBdzR^-d)W|bnC@vAbht~E0ik9JkoC;C-?yd4;17H0IJhurz>ztG^D?~{c(^}~cpFn}I+_hi0XS7*e{2Borz$4a?3pk1Ppdir;LMn6Rc959-UTJ0I>P98Z&o4bTJ#F+zQ=G9WDl%v?xE`bi~-Tej3l6mSU658Kv0lGr<|pIm0qGmQ_&u0jCw1_P9nxdZfuaQM<Vm##HK~AfE@=VIKA#{d5AJtd%mVj!0k80*hs?l>`-R51;BYi`S@RLLlsbs**nS+A%N7OW7nBL4y0}r(6;iBlm7i^XdBd-gwRjI^q(CkcEy)kC?9Yjo2);)-EF*!Tk_E-iCat+(JTJArb$x`1*@57CintjKfI`YVk#qFI^AHIrAyH6fKGdp5iv#0Xn4tTX?@I6LkT&c%8aXLnA6?o`il_bT)-JNKb9QB`+PN4HV%=Ctw;ZA;wS5s2+%Xzqq#JIMw&sk=%nd(i4);%l*xIYrMNP{YFAQ%wnt-1V1Y+fno%ca9aq@mLKinEZEuOO6t8zZy*>f&zgDLt0KjKVvT#4vN0-YMj#R^V-&jd&K~qEteY?30yt!`Uz=cgq4#f!$nJr45Iu9woX{P$J+TekVBO{Ay4u%|bSXQ(o6BELO4a4)m7L6#gY^@cxSxaZOIl38N<6Zd8K-`IO_X+4L>;pf%3xQRE%`~uZH0_7a3(aLSIj;JT!0%jS@gxfw@F+`>k`k2-eG7_>hrttp!mBb4P$;22rXG(PluXY7Dana>Vw!Q48GrR6`W@s26UT28PlE&q>Dx2$Pvj!KMxEo<`#TmO<oCuu->iRJ$np7+;`7U|qyzuCAf*|>?fD%DO2+zJQ7K1D#mj9lPIj!+-SEI>m^UK$xQr|Wn<YUZ%!GBOiQZ%qXTy+vD2(flgUd>$-!m|mo~|ckr@;Gkzvi3{!@wl@;~D`CpQqMLMF2MtD|;N?sO=3@7_RjVMC@~3CW1*9QFY`o>v*$Ff+3n!Z&QGm^>#%*%6Qh+tX1%DR`Wn*P%bbw_Z0(k%uYb|RNm<uMoVb?DmwOTi5v@#@<62S*y-_Ry3Aw70JB35S2Di{;W%cf0-el+%Bi0!5CBgR0}i3oc9XLPyKD7vd6=A*UE@x?el5`fZnCc$Vp2*7R=bY6R#7xwXHg9Bq0p5u<*#M;_;rjdmyl+z0RaZc$vhJ0373R&)#KmMURm+ZdnlJhFjAbZSGF>OWP%eB0M4J&N`=Xqdr=6zG~)ZoqjQXSjZdL%I)FlirmELx9U12UIYwAqEn>fR*@je9H*R&fgK+2>4VqB;cXAlMa^Hi+<C%vmX-~2t+qe{a@q=LG{&|DPhbJ5kQILxa(jhABM9_tuoj)=AW#WQ(*?gpJ@lUT`=OgkGGv%q=l4+#v5U`cbf6TuoOMYKoY(>D8eu3?FSUj_sTtj!xaA))e1kMmk(5M<Y(D*jGVFC8Gl*l(a3M3=i!ICv(h!V!3Gyr}(M!-jf5I~TXFGs;TLd*eN$RnHdg@Ra?dUjN@kFx1c8KaibzLuj(=paIhK?ubNv<x{_3qI==Q>W%4?3!K}pR<mwmx<@wttmm85aia~)WAx{NKk6mNy4jzV`<G+>p-Z2oo}Y(Ye8B->E(&a55W?+ruO_a*Gw;9Do2E9E55*<a&O=qyM1sG37>z<?6;NeZv|cU{BNKqSnLEN|E9<2x!O2VuJ<uFPA(gg$$kZ{K#l>0{hoZh6H=@O$wp~XFmvU05nv-$R$t^hFK-bk6ff8-ArPAKs#=`iYVY~>(TE$s0*>hf3&%oJmxm;=C8l1J8vk(Tc3;ODwKrpRynD779{BFih_{P{cRI)OR1LT^V}OcDsj5#-($H6eG;uZRZaw7MS3FyRehklS_FOg;7j+SX$8rPIgcI|c6}7rrl$f(e7`P{pcIXpH^H_A3H4G|8__T`bsa=;uew+yL84Ma|NiJ4%p##zy6WV9Fbp?Sm{=X$pp(~uh>`#oq_1VA|9D`q{h2aoHP<6xhNY%q0S-jIzA;<?1QOZlqONl+<OolumUd4$dlC7mC85k&N9^ft!yK4N}yU+C)BLIpU*g#&!9>Dol8ngR5$-rg-T?b2(1gacfGTwL%TvTK}s6+#MHh_abq{0KvsHOUxU^>l=r&}zBdU)K+t;S#?k0!%#yd)EaalV5ya2>Dbk6MEcIZ#ZjeIJsWx@BGrgR*N-?&8y_RmoJq30^m&k3XfE+{K-BgCVjuwl2dEKMzFMeX$)e;7FS@bf8iZrXJN%)on*Y?G6-1h77@^SvfRE<&O`~Gf-1Z%Xf@cV)#kl2EPTj8m!IR6(k6~OvowbAS?-(4mATwBu`j{V}S`d$P-WyXZ7nL;$yu`%8nag2EY<AEybChz6?S*I7XE@xW~D6lcN{V&{7Q=3??ea1Dj7u&)$cN>lO+h!F|~A8gygkW;6hcbi1s@@6Oj8qWMjiqZAgEF$W#@vYhUp1hNMO*|OFT1qb$DDL1y}c8Mf4NvdJ@DL;kP$WQY-#=2Z@ZEXvBaGhpM3aVQ#Gud`(umy}7DNa#)8psS@iA3*MrMrRjL)~j2>p>>?FNS9JdB*JIr#84<6QM$mH>k;OSL4encP*qxSZ}lZ6FCJbcx}GBm&$;_xY|v~Zh2rt9zY6dDdE#c!l^gmviy}7S15OkH^?14^l+)h%RgP<0J;NQ_C6vo;4e)<Qml4(@s~oyO8z>`ne4B%gum=8&WDMu8z;^L_*Fp-rsH#)V5<V9f~BrvO(+_O@_2G~G-#PMq<8GOLDCvprOTcd9W>BS2yTI0@=1*=5#K-6lpDf2Ljxey7+Q%q)O{u_i^zCHvnAsUMXFIaj8>JlxKld53=iPEf(q!TXy6q-bXbb$Ziu~G-hlC4y@3wifOiVG_LGiT>Wx?I@5qN=1P#PVBHE;7^py*l2uP|7PL<)9<pwuHL;)j{=uL=KpaC%-0N*l1py5{}kj=yfWQhV?W~xw1eOz``Sy?N?pYr^U6V>e8(vCkBn8IG#^$~fjN`t_$mUMM{<MRGMU8AY9e3dnrJV`{>)kTx;=w=tRaMV=B$OJ^64v%!&ArSk@EkM_t(zl7I!AHA7WqJ;MNlU(<jV9=FzKXbKB<hxKOc>EQXb|D>3(ahzpKD?DJQ+$;2Eoe67`DQ|nmsvYgrhQXMJlT*2Ru;Ptf}5xc}6|gIN&(`k+D1LU?GPPjSd_A$zgC2v^s$%MM=Lt#{HFYfoFjLckAyle6fB>G`Dga`9L^xlDz&$IDbDEyTbgOa<*nujyGF`pDdPscGrHU=_Vh7w%}gwnVe0YVWEY1xgYGc@FGK>P6f=#4(sD0aLH$~$`D;Jlx>I`W=o7+vuKHARXy>Y6xnvjrW@a(@Mme6>nTh-<3nKrF}92^&B<hW!7g*uAq}c<<Sq>@%Z5iQsB9_x_mLb=)ZFwrC&2cE^3S6Zs!?Qih(zntBSwS}Cdy-CXeBmMcu=JSwD%3eFPF0t(Zf`<Sq=%ZEhXW^t<vMm1z{3iMPsg)1#6jsX(kpe5m#O32hUC*D88SQ6^)8#d16LBd5LaCHj$p9y%@?`s8M@e4TIL)4yJF!fUOV9pdoqF&hU`w>X5gsO)Z0Ibb#hxAMn+1X&alXXo+i79y~zb4g{c=dntp)IcS3^Of8#Ollz!+1^VTO#~yr~K$7SJDNSopz*n1|-usR@wM;INUxF(HNwNiG9iYHK!D0G4mm_dxKx2Li5cJ~Z;D>?s{9F|EeCc9wfE@SpTO{eeU^?zENvwFlpO(bP6Jg(9wMXkQ)k3IYTNtm!8X}HR=>LckU`Z=3nW$5WRcI^?FVjyt38}WCFX|c4^BsF~9c<S0n~5QB24#Ppi```onN}jEUd<!_`W;sJHQpMv8YV9qCJsk{u-rC$FLV152<ck3)L%(psCpxe0+2?&<D}?3nM-69x*&iH<VLxJ$(I@D`&FXqe6yl42I}VYeGQ>xUU(TaL}BNekPE4%<TJkOTn34=vtrFwKMny^kYf#NkwNg?f-(I4zJJ27KcO8UZ|U3-tZnMfAK-Qg|0Wh9a3N|&cIf(j|BvXv-a3)Ds<tmBp?n6XRhe%>(-cxKd6?pvJ*7^h!$ehjWMlQZTiL}Co2nj+)JtSZ?4Q?(G(GKkMu7%sx*E$y3tXvF!9S*9AG_o7WCV19kwy#yw7$bMEYB|430&JCqglxU7x`_nyk>Q4S#k3NtuQO{Pk_Cj^(}A^zq)uwxR#k?N!+Y`s&-vYJ>Z2TF3_|$pnTbOrAIr&S{3F%{iQC~J}CvSa)hK=!IWk;etb1fmMjcmEL;~wD{)m?ye*5)R`Jia^mvFOySp-PR~*Bp_ARMsbgzS+8ra)~{`SVW(2s#Eu!@%s@{I`gtZE_KDvVocG*b;SV>8|Evh<<|YID}}IyM;4z5~+cyEz}U2sCFds<@;(auHHrRStIgFcoN!0mfr6o4~1f_N)8z-k)1+phljy?e;bpPlAYS(;-a^B9>j={P?3#C;iVYaFRt-B(fncqdeWRnY3<=A~<A{g{9l|paSs#3eJspR8f`u@2x0GxK#hT(IL|r|LH|Ud35DMUJOIdX_Kr2*a4~5F)(CzPD6NraD_lfKqSMH`kfjP-_6tNo_r@7EU497NFo`)3`dpRDKwX<rPsd%0UOiEADs57O5m_~nLW4!xjV;s2lMC3Y8${&Y~R``f*WSJ?~03LYGSL#p;|U5pmwT^V=3V!vk({(yii&T%hM&^F17i|#2;~1wx2j?n(kd>$1$#ixWMx_LMro#-`epv0QP?(aBz6&YH5GCC^QW!n%tV<Xtz7q-A2IZ8FUs*XC9m}0)eGQs?^*AV<Z&Mu5_rHSV}TP2o97XFlRDx;-8|=YM0myVs@d9s^7m)bDz5Zip~B2XlzC+1P1*~t1p2eBKBT<rKhQKW|B5oAm*!?l%?&w=AqZCl7TX3!j;uYUWqo!v?%8z*rz3--m2f=fP_Z5jP(!!kdlDY(B@=Lg+6+M6)fy=fmq11ovc$TrY_Zl=H^a3&=M7a(j#$P=^=&4PzD_=odgulHFOo!j}ZUy*e|dzOaI%|gm$I;-vX}GSiMfNb)s_XB`7O2wQIjpykoa(tVLX5y@m|S>_&WNPhvPf2nKZQK0%bM5A#`)XWdM@wm`GMQp(6t%JMATk}!t`U;Iw<xY;vwxWpufCy>;16*~YSvCxOz6HqrrccXwvc^Zrj+sj!|gjsNAsE@%aJ2<cP5AFmtGiBF<7CEG&DT(|OGx##2){HRx=rowDE7!zwIF@I4)MU)`9Pd9*0aC)Sy-(8y)qi-ZW10>`DKb@t?g;w>ttWm7al%d|W#PF)L<GhlHAHE=p89J)$(C7NUkhh_#bBFs-*1YDX<vSn{}9gj%s#4e&?winlj_I+q5-GE8VXO65quo7O?iQ1MpAC$*s5>!id%{*$+`P2!baIxnULRtV~`n&gKL^-b{a9dfCsSs6=tSun@y1hl$sRZ!qg~@;$%C949U5hqOZ@zV|^SlKQE@=m+yakFd@aSll%s$;0gj$sYPk$Q;7@JaYv1C<|IaR#Kw9n(tpVA&QDab@G1V7#e_{@<c=hZM**A1>^*5rWb-S-;O4A#)&+M6)VSXxbdD9K#py3xo@(Nt2{O!oXjdA+oe5gBRe3LFTO&`#RD;efo_tBugJQ`&qxEbJFad1pVH!V*Zw?+15b*~~RXy<ay_3M>#R_?8f*(UE3#u^kVF7db4T=&7^Uu^~3gOHQf4T^rIq;Ph2iOq2?BcaJmMIG81dPieKA@1rzSI$>gn-CJi=>X3Lz)BuCV}IL{gy243oHTjbUzItR5Fb+FWv{jI$P*CtylD-cj{-F#x~C*D?IBr5diyFi%(#oo*0M7n`4}fRz7E3$qlx#t7TtD<svCo-ur(?*GpwMdx@oO$g?GtOm{}|hs!MmtivtBfFr(BU}&@;^(j=TVRnDjkwcknS0E&%T@i7dz^fs{{~3zgwV{_}>Ex>^_frV@to>Xqo^G#r2+wJUQ=^DKZ%T<{m&6B_K)C2w9vPL(UzKGidI^||Irj`uRnn9=bZrt>-Fu9gjeQhn0CMtlgW$8z+BQp@5h%#s4&Ce45zlFHnDa)lh7N&RX)^mhgk}Kd*J(ond-qyZlpP5+gZysIOolkq7{o#5aGpMQBr{yug3lYHdq21xN{Ah+VXTPBZ;%Fh)FRzP%7~+29PXv~hL;j1T0@U&R|7@{{JlPkUQv}t)^l(eVmk2&fS@l42V25U$OjW8_1wLvbT>Y~%Lzx~58A8}D*mOTdBd_e{Lu@v^;e7IetG=WO;q=tbLDx=b~h{o+WP;=i1ZHlnrO=u*7+I1W8!!^6ytgKW2EN>DqgBv>jZwZOt@FH)N(YfpWHt!EyvfX(3|WF;;wV}Ni&AmC~Rmn`9!BDjy^qQ{jj@YYNlAn!*{O8scnkyxA4y-Y*@>o_{h0<7yBZDVd?rtKYLzpW2odSW{7Af{Wi3UA6Lo?ciN&d1dbH;j*5Yia;H3CnSO(q1|u$Nt`)A<ES^&w{=CTf6Y&)o?8qU$rc9jn;NQEHP>q1?OWEEfO^ru=otB9H%1pctR4skNW<%skGtqO^I`~9~?3di|I2&`-#EsLbtFS%dv7p}y_684hS)MPO6j&~8THxW3>#2T?CUq<s=t9y9m5o~%7u4o|pHowM4ohrHz(VuYiMHSk3(AP(^PHYD5If<|O$;wAE%~kc%40Ik%DMsX4nRmA?_y+_8uPz%{E`H13X1s7Kts;Aj?R96oEOg#lzVjn<QM|l?Mx{vz$~c^^M6y*h}pLnJxX<3Dzb8kS_6?~Xm>?KM2UqwI@NrW>naKuiUJUN0=WXt0^J%SbT}Awo6eg%cF*acfWpBsB$^`7<c8Gd(1Cz(X(E~BakL*A1L@)maX@O@pd4}0fcU|Pc>@4oFhq!{z^nqJ2<jxjge_`>B`?#`=}<s)ARb1@lr052R7!v;f=D!_w7AA>+dtj5H+PL75s+`sn7+0?|FYIxV~#yro1JYl_nl7JvDVE}zd3E@p8b(|+mZ1uS9Ptc+~1A+^)*E#D7VGh+}^Uk_4%FZYyQ46vc{OXW8chrSL(JqTg|QZyHnQKuf~h9dt=INdnGf6%d&T~C3B{>rq3ZwcQMp#$`X}%<pv$=UcSNIU(Z&)*Hh895*xGSBZ*Fg#6*N@G6ViGJO<Atb2Ssg8;LY*jlIjJN1~J$s;0S$3UfmZP&Jt0VbU=Pp$y2lrRiL6w>8r;8T}YM+khRQ_(GBZGC=vtP>m>n^cY1uZAK!Id@D~zMn)zn!7jVp-e=y=+*A=*L`b0EAwfih{nlEa+c)<*w)@N+^1e4iZ@<p<zp>UJK_?(68_1Gzws3-GH=*el6bqm{;~eisv>Np#n5jS?8eYnlLe;BAxFs3onLf>6!Y%`el05RdZ(Q-`Gn`M<IMeYOyFb{iBclru75*!Qs95&M$<xT_$VlkOXtW0JW=Ou{wQ6zx-_DG`|3fK|N5<(i%CL+EfB+y5jb=P-Ai<FLcdkLK^K`wixyBkA!dqtnZnp25t7|@UuDiW@xA%3;T65ri&N6rGSv$Bl_I8f>!M)k)0<67bcE`;bhu!xtkdx8nfoSN<P#zr`5fDU4h2ujsO`qw4HTWDV1}iBm4pdS!Ry8jLcN0S30eT2cb;DGnQTQ4Y&#sl)s#1=tsmtRj)-Y@w446C_WkB>Pqv=Uy8iADe=kv+UE^HRF)dMG8GC6HLrqAbdQHnDfi>Q?Alv%)Dn2OJbHTaFPg+)>eg&2joIO*W15dz4lpwce9%ab&4l}U-{qy=}ufus;c^C+-n+w|x2;lLn^B$8Ot$Q!|o`uIrv_;~7pZZ>bgXf)D13LYR&6VO9kiEyx4A1Gbc2o;W|krNB`z}Mseg0ns{>!YQ!qdi4|mWhi323Q`1Lql>*yDBJ<C@vxqPKb0u;<50UkWdOSnNqV`D&fSl8dizPY8+8=F>#S09vuYEB^{iPT80gc1dT7q21-DQ35@kVdQsDeg4PSX8?>TfV6Y6Ot2Tu{2$Uc4kTXATx3-$Rpu+8{cQV$i6W!jw%2qjyJ#T<KPF+LIlUuWY+~>V{89#7%RkeMcgMsl)krSG2*&7-_pO5=!bLdAm6qKLcT)k8EIlO7|*@~vVz2KcXP~&Xvnu4|CG&EDj@yy|Dv-ef~hYfaCw#pa{m`@Ilb-wA%I^o@)eplx>Ru0EEO(JXyIrS{#=;n3T&G`=bx@Jwm_8%HrayT5sfc(R&+Bh3yU|>98JY-@lQ&?P_xtk|FA@}*46^+?8G)SFJXQFfA(d-8`4#uph>nl@L5a*_51OyWl5DhNR7#0`h1>V^Tb@?e_acO@@j>W{pMF9hyiVBJePQ`=-r?a49f<vL;k`fmT4n(k2RPcnv=Wd*IFkK<JaniYH)+mMu50*ek2sjgF1oH|=jO4C&357DANQLq(z<v^#?*aoSun{~C%S-U^V88<7;X)+}M6j@Epojo5__yFmpb^l>193!w1C<reV@Pp;Z^gs$xzMJK?RPWhY=CoNk^ia8^V79u7~S;Tes{(K8MT?7Mp{70lsH&#Q5H~kBVABL(<nXiU8biYlAZ_z#52+@lJqnHfQ&el2fhd5c_kwr6bmIGF@eYhqJ)fWG9>SDNFf}flZs0y1eKcLQ8EHT_Jk0yrJ4upfkgwgE;0;sfrPYGGHU}-)&^!n0m!(7P(XAbI*6g@Kp>_=0l_k@iw=f_WMyOsM1UZ2X;~K`A^1WrMvtLn@>u`b>Db)rwpu=~_DY698LfUR_{*OP%VTZnqBC8p*u0Bz)h);J5c3V$u;1E)gY?jv^Wfkda$j^3;mW%25OU%mvAh=5xIqkAPzrJLz`=v}Fc1pjc}TK4qz;lrlJQ7JuVbWCre*;xBoY#mjM_{YX@NrO!2<^l5MzDdE<8yjz@tMU5I~~v;}LqJ(5{5HA%YNzM4~q$`dBC^Ei5=%_<tYz*@&1Z$=4=1u&u>ioaqOSkG$~n(Wp&{VN;b7Lp~6VjJEXi`Fwt1f1FJW8X3Hwi5WJZ_3_c3Tne<2*;TU1k$?meifXjdHmYTW*jb@WsKTRTW8`^87y}+AqZ4Kd%4FoBFd!$FQA<dOB_y=qL9i};7ll#_ZakI^-K?mjfHnghSXsdp6%|xTSt%AKAKs~4OFT5a-X+y$=hCRo_Bcjl+J@QC6+=w-N-||O%Zq_SO%!m!rFls$8?2Eq50Zm=pUjtt7*Zn^4j>Ve5DY3Vw#kc35g_dicnNT%<<d6mCLMsmU73yg>5X(e6VFiGZ3Cvq;BGyJNqXyz+S;Wq6oHv)6NaboqfkO0O2e*2&#I^0@~dOI%k8*1Z6&JY#6g6j%tm*>$J3Osnx1B)1V>QmgY1|(*2jAbMI$4kM8%{nZb;u0CMC^c3n~kKM4pJqr71^h!=Oh=s=>%3r9lN*qZP~K0pZ0*D8FI5rMr~17b+&pBQw6_lDEZ7Ns>(XQK`<|zB=2?^k(YqJYT;<?X;PD|7C6NPF|+Tv>PhtvRr5By4=~_mZP$EyXpAZ_N&W&cKysPm0g?qt2cG5z0Z2tw)5<Fj<sve>b=?0ozou~b-P=yTh^4@*)y}$-*3L$w7t{YGiR+iWiGd=yGv%zpUKbmTe+2OTi3QV#@ei&zw3}OW8S>i-8xRT?%9~LrS|&dcFzCYn#<<7>DYB^Yn%VhZJFIVGq*p}{cT=;ZqAv%J*WP%{7=Vh<K9`>XD+AeYRkP%wOK#=Z=B2CvVFQ^x}Gc>XR347_^X`>?9}W`NefOWm%A}`$<N(9pPSRM=2q9=`KxZZThn*Xj9uR`fB(jqx%KneyKHao?2I{U?O1g+opa9VH|JPtJO0nc(j{ZPOjVoaI?Z<r8-D(?b<Ny79_QiUaE|5Z_iVV9%z~{h$42Nw-Wg$$-rwBZdDFeQw%U)*{eN3;UhZG_?rqjqWyae5vh%iQ<@N1m|NfTF^4s#dZQ7ETb+hL0ch;DFs%~ee<M3!|+vtF_hBDM5XbHOS0^2oVTr?S-csf!-&eG|pC|NSg`>;6s#@?AQ_SSaSwf4`fvt8@B#ZOgGRolv!D!7?XSJ3V23Myk1uKk%hUCB)u)8}`&{J$+@uFjM~1ZFTo1R0FQv=(NBPvNxj`X#nrnOm$dN7x`zfGDb=L!l6Z!N{l)so6s&kw{Gs#08iDs6=%Oy^II|03ZM(au^^QkcUJ<i8v0UJPkiY;|meU&x5o0Fcisf6v80Q7=wrb1ZIF_G(iFa(tQ3b@G{MtD%!*o{5OV98i%2}A`uLi_QyeA^bm}u-sdTR54TC#eWK{sgarvVxZ<4g2l0nDq7$>O#vS)Z<P-rpHhj|iU5QNPSmwIi%UT?sFf|l?YvvUmAnY)Ji;xcBZdDOr7{z^@(i3IoR>BkcAuYF$Xac@kN54ZC@R*kx%()=HVHju&(Wov0SV8@gJq(}VtbX{d+J|A2%YHI4;tK+&sv%9o0QOuoD^>z04g5hA-uOnhesky!=^1dz^-V-JzL9M9#FFHWeFYq~Is;rfS%MO%n6HJ#4bVtaTgXI9G-mkI_*O5GKn)^5cLmHMSOeznasiT2<fo=__cs6Kt#n`=H{loMiCJ`ivIfXFBH;b4HQ(9*oDUugtgz&~jfH@HPl{3*Zx+FK(}S2JQ1!F2Nvbs=XTIjoJ|=8Y8!dUy5ute)bIFd%gkXW{(o6@i#v^zmU{U7NT_BW7P<3iN2LS2bdN%-o=K4>*RKT`~F2$YaBw*0ze}L&XUdq0~Q7rx6GFoociZ*M3XVks?0N{Y9l#X)1h<bFVox1l+cFVm&i#b6yeUt7?5+|EOxhbZYR($(+B|ERgV*Mm}tpX1)^#5o(QfFa*6R3s65+}KlT1Nnc*p3wYuO2w`8Hw4b2~M=mzpA4DOm1unwu#Mwfs}&&|B?R{`eCrokiWd;VMB4I%*vBFQoxe3I5P&ZSfM2HZ3n*(!=YR%LKee0jt)Ef&z%;3w?vZ>PKBhu>3$@MlGVRT%Yc>BotDp(@9qyfS3{eZ?H%5Bw!&48Qrfvu`9&b!?A1Wf2J*1iw>niks6;Miqc*Em(x$Uy9^EerAJ}V~U(R}FPMQk>F&F4oG)}6#mjXyl*(Q^mIDG^8`jn6_VxGl}Egiy<MjCI%wq_0z(4<%NVE1h;q5A1KT9QS=ex+)KYRe>Y1WiRwI9HYC6~4078;a|t7~t30$%z27`4G*A1?v)Sc=9*cThgKFWc?frjDQeuwWiENGQ>&tFzYl3U}{ki1uVR71*yeb8<u7ZHkD8Tl#xwvu77`4daHo+4G6WF<he%>L=l8RECkqULZkWw{ud_VED-7j{ki8s3L(!T0o=x7u%K3UR>fZgiEI}i!Qr+lotTb&evLuPqplDC(gDBU4i=$OS{?3tINXsN?)_?9h=Xo|vC`aRI`WF|y55W$&|khg@^n~yuK|%!5(`><di^Zbds@R(gP|{2KMQeCMdSw!w$iIo#mP7q(+%+z`~CR<+XeiTu<U?hl{DIyl1G%LL|(k`@bVN%P72oQG)0DR9`Mne2Du3`=wK64?OQUcCc$w*5n$7JA2zQRM|QNz;2_k#T^b0plj{^dl<Ns40LwN>R`d^KRJrTqaD(vhFI!7d=8gpW1>VEwzHun1hzew;z^rU3$E^~TMF#6M6g5h|1?Z`o(P)#GS*X@QX!JhBO-cPa#s8v{IoXNzw#YE|OG_ruwjXv6Wx`<3OYW7xL;Hj^)(Q&s!Cm8I-w38ihPayfpX($VbS2iC;GgU*{LWY<rOz`0*FsWTzt-6Fbmf*l9EE8AO>K$zDQR!j{9RnG(M80-jMGAp?alHFV1{bOdM-F8#9zA<XXcXAMu_{WQ7$DAnAG^twt4ml{^>4@*Z~0~wAD35<VXyY$?fS;4DIBR04_Bq1P)nn4xb>xy@P6$^mq~EQmRr8Lo2+(tt>*{P@>f-kJS9_<3=mw%aGvvkJjro@6AZ7dqc}oRkoMMb%W`*#6i@PPMwM0{21G-kyr|$gvbI9{dgzsWHUQT6MG13#<P6jQ8kz%;4H(2ldvdGDL*I+g1&%P5c*SY)e;0@*Sw4TVwS^%u$5jPvH4f)OJ}7t&&DM){LnK#2O0^ch*wijIn<ML9EgMpNsLKFu<ajcQWzFWHjsD9DZ(;}IoiOEfHF#jV<7{{n3*(j7kSwgOc>&<uJb<**ngBci$WkjXkj^nQSAS_@wYi^W0g_O=95+WHH!jduTDS5!kU7HJ&r4Asi~~$vR6qG0bOq}snSsK<sXQF3o1uZjWofAf-}*|V@G5YLT##sl1Ol^H@0QgRwRTl#q*A?NAsCLln;X4l@ga7kk`XUqJ$-Va}FM>Z_z|gknW=$9irz9hZd2$zAUM>H`LGzP^tLPKeYbW*-+XfF%l`mLUB^CxMx-?$@rG*;=?P=8P`l0FiO;r<J6Zzw8B);$4jn}%5VfTk5QuZI~7q62W%N?BJnJy7=gJWD6ynry4Z0zcsHD~EUC}N__QTGSg-46^3|v%&#-CfuiXw2L%hu2NhUxOSpK9(Oqw`HRz=N8ho2$BceWyt3nVdb8XX*iJ4Uo2=eb4I3~1g4Vv-(Zm3@ICybZf_L7`<;$U<H<yfW!>x<mx<f~>qW`_USx4SFULRW-s`GtR;U&W_~$Fd}5EdQj0}!AFuWaLUAtT|m>}2q~*CW4x6zFAE{?$iEtIU_{8<sh$_v($+T5GK;OrXf)!jh5%7@|KT;2NT78-8nB)^jg$1k(I(1#3wG_40FMg9wMG01kDj1WmTaY#s)e#)q2XA<T=!QY?&t(@LD2ic867aSqL6*o@XtP;oPvJpw7EKI;%k_<SvL(O9P!huZW}4P9NT-@v84bTh}_3T`ZIYQYMZS9C`OuFu5jTOQridx6qe!UqHhxH#a_znK_QuE^m@HEso=};&>>(nRf`e(IoMxB%CZ4Yc<lx#-C)NE56!jwl8I0mYom;Y?f`4n^}By+X`_*Ij$-u|@T-(Ut{>#gaY@>ecah&?gIzNE7-ms7g1J+*f;fWa;zi7!oy^BsR6zq$WhNXIqw<$-`w-GT`B*vd2rNGXH>kX}&-ak1wc)isCog9bv{-5?WK;0}_(qBz-c_}>Jxd5f>}-*?ZEeOwd<(rAQ1@&n^<&QBPZIjRbDVrl8w?*)30A{Sokzk#<D6k=$fLA^wGXh-Fe2m5ImND+aK1xVp{`<-^1g^}h*AsXg)dqK@k5=s|MMR6K~69WBnwkY++F-h3@51q)Lp?M+C`aLhcR=y6}mg6X5KHw=YJGHs6msd+He-gMvxZZ4ljqJX!&aPtJIXF_C8kapA^$SuJ`>@G^HhR+dr*cTO5N}kcD&tW5wOGo%*a3_Kf!Xq4Jg7sefBL%X~Qwi&fGw(rWVF82d88<0><rV};qYf2BmVbR*SyXa<E-#YA6I*ELUPpMix;=83l|K_}jL1|}|_xpk_5?ky1*8hVC=Y$TfUf{J<?)>uK9s{dE_!t#7?f5eEE!R>-oEyFl8K8|ZO_=1Py;~GbiB&W0iW)AezhtW3BUUar)-`7b;N{Yg}-%~G5cKZwNPcdAwmrk_xmpg~QCZmLa9<dhz#u)V@`0T2c;sssKCL&YNzh6T0`ysrYn^bY2yJ;X)7HO)IU{uhJ1#5@8hh+L8-c;yXbIB7#9#gwc<Y9=3)!YG+&i~;tlBxTkxM<^ul)b?dUZpj$@ex*Lh<rCt#+R6?s9>SaNXah?&_0@p-7lQR?@@+yl6tm1qIOt>(eb40g-sFWN;QwZbpBLC4`VKKi>yhBCE+?6!>dWo8Ck3-mT7Y_msg<6Xkw-xSHNS;ur2B#(u=<wdcszw>pn7%7+L_b5En~j+U(~!qx@>_4@#Q_TLui)c?6K{S8$5Y)D>jcsSHg!ZZPq|=F(oQ>0;qH)pp1?ZC(a`$u`L3d;V0~7#Jv-5d0A*MKy|7WGWdD$o*R~XuY?GCm_5`2GXJ|9ElPnt{yn45wN(Djpz|712I}BhI}+cWj*pd2-lvn0p!daAcyLHeNOU%koGe$3WGyM`-`b8F`T=|ooP51I9G+vt<{Zvs8walg3P~k$}{wp4tBvSFR#xow{HXSI&5&}sWPOdsA|84{#JF68OZ^pm{+73S>1f{WnWY*6>e(iN9NZFf~1TJ(fuzzy|k(dJH7_jolFNpoGI;O%ia~9n-Y+jZbyUsXDG#7Qb#-u0U|uxyCG?V4VM0zin_p;k<p$rO!eSVqe8o>0N6x-=7~-vAQ=bH%uF{qA?-3-PXfXVkw2ZXR~;8G<7B0IaQkaX{i428xLZ7=1Th}Ya7(2N|AHFp+Os(jcH=CaG0>4nR55?nKAk>%2QCrpT1#%xPzJm~BQR>C)wS=Lv6j~>q7=a5>_8vJMc5tMe#|zpj_CYJTlngySIGk*wf1ySSwMoC&r5B8V*Nz<<khg9?z;j%$MUS4KXYj#*wCtmx>zoXG#UsQN;fXiE5J{es*P?>L!zQOtL&okM1hvq(FY);6=>p$y6Gg;*<o8_7$eY04G>8v-_<sl7$~t_wfdSLV9->fl&?=6EoE6W*r(2?-t_(ES+YAdrewF`Xqw#1Su3tMPtDjKbeO(tyF6c{$6MwBuP0~CMgw4VJNjsTT<QZbW9v!j)jScORC0l%9P0@exQeN@yX?-K`p%_cg_0_GpAQ-{=QGtbylJS05Rka)=t09AN>)$KTWr$|OV`nCjMp!`BmuFNlu<wx<Vi2P6{NCydxoxM6pR-4Abj83?%N*mUoNW17Hc$CmC84gjZBc1IiLUP`Tcv5UgYlt)eU$H8q2B5#v~yQ6LRo(-XITYi|uhcWWJ5nzc>Xt#Au8_F$o9}Lku?A-mz;_wZzj6k=;Ynn9)}g=|g)$FRIYq9Vqyr&W8A~6O9p9d}3bwKke=m*U1L;tnsgm%KI8-$H<*lj4+LJM_A5IUQ)-p<fp<;G)AD)j=0uV4-AUrLpm@GPSF;{fhU>{6T_#V^t4(AMYzSC;B~~iu|;hw<Rz|$0hpOxl$evM+WgHmc;L|A+SzpYITelw8RW&D<-?g=CyD(0(OpSYawY9c0xd8b4oJ~Q?57dxxD+*yX%|ABpt*|dR-N024nYYhm;^Vm+<R-)22kDmOG^rr%U8Ec@B;W2a}uH3;I!fg=}P&D@hP^!d!TyR=qoCvL@7VAB0}nS3Vz#|d3@AF7~dvXII7hM*u_DB0xT&s8-IOTz7Gy_mGkB_*&cEKgjG{q>@EVHB`WO=lL8k?@N#%re!E!?M%?onMJcQ1clY>;6h30cREB3d+L0<lRQGd|!FBy==^;~Y?g8cG0RFmk?%?=_Bs$POE}pXgoU*E>kSe79AyO$R{Or1HyNYI=58oA`LO|zk5+s6bwU^`>cB8nZ8Op{0eqM02qLp6IVY8y~h=c|kJ}BhmujxUn>s?Mbx}A{!uc0WBkQ?l|15H+(&U>Mg(6P|Qz0LMVfz6L1bzuhkebxvJgi#+*$ugWt5(fL#2#kEk`Azrx!9#P|1tEXD5p{HQ+`5|5tl`WL(3uDjFUq>!vO8dpi^R1pTHLa18iJ)&x=l~Fz5)^JGhFVTSsJi7lE0Gd9a1AL?U(a8_=ziwUu=M)_qoZ>svQVG0XiW!SblHVV#MYM!vIHDa>3as(wQ{<s~w8@WJr6O>fUfMJYsP;<U66otmggJ{SDMU+wuJjdLn$rIaa^T=Q^Mvo6NQmeZMn-FyE_xl(2m>4&zs3@TR6H1*qs=i<*i9;DA*6njBLVS0PIb-?Mh+`0Ik?wV9H#m)IQM>qpzCY`iH7<V~VWfln2&t|(tg7C=&9ARrI_B2TGuFiI51LI}O%k<A3kTuj8Z`F^P$^ONMo2jSDZBhPRW@4Orna&oQX&J~jf6QA~_6w;eVf}#bWsB01JQ5(HZDa0<OsJ8&N(}}<qAlMXqy_|YUTj`F&C7{8VVk}UsxW51Wpg5z(vFW~t&>T^w2W;@1Ro-R7SZKhG7($HL*?KPlA!nJ$(26^mr(j50MyPqdKe$$(8B}<IaGP77&h5C$FwmbPdN;ROK39<N7^qHGJfuSBd4QAh%U)c&VP0+cok%g?Ir)#8uphsE(jZ<Gy%RjB#xy3bV6FIk$~T$YBN>%G*u|6Lgn0~#sQ9W|nvt-zo@!c-@Mopk;6de*F@g|g;a14xW%^Z=BZsHcF{^s|^SRAPtt<C|S(yqS3={}vAyMxj^dTBeOzkt?XFK$$Wy>-S%3vm?5<bGEFf0rOyYz(p>s?M*U1jj_`MVsmrJ`FUraXdef^;IQ{C4;V8FSb?JRfk}N&-qOol%;-I@g;m4g5VFItE;EhM}q(+gB_WjRwYNfqK60YV@B7<VnJ%p})L;*T<q{lL=%nkN!Yq2hNg4ul&Hcp9SRR+WV=1>!$*1H|qZ*0FWM-c&b~J@pxDtaw;at?o@NpZ2P#aFjDMEqRfbM9T~Y+1sM)G7H`PP+gH0pSh9QzO!JgMvM%Z@ME>s59~L#I#O~a#3fJ<9iaLbc(E;~CiGwS&76sOH#F+Gm7JK9wX_?+ZB?CU*3xQajDNVQpVFUR;C5lSRbWBgm2?+7fz$M=Nge+a=LCcWP<AsLB57(9LqAV_s2L5G*YEE?%r4cgrOBx6gbG{p#GSbHZSHqemQ~thVuVYP>jD8Kq;QbMd7Av-gAvL;_3H^8)toKxM4CDvu^3#5?ou8H2yh|(4nG=>BYMBx*NMI2qdN!uHgvtilW&s$CGrLcRhNhoA)_9(J2DA}9<xtA293aiXqHeP?4r(_{Nn)4a9lofifXm<RkVG{)(t!S($iG4fd~D({ilYczd4@iCgo_o3QQ+F009?d1Z2$1uNFMcMOC&eolI>)3^hf()QF^;Ys)X5uwvsZ3Y#}Wy>1Ot{vS$S-nd}_!l~Vvd>B(8}Hi-q18MpkwiUqSAxaXD%7=8f_0D$~Y^+S*LqYSJ>SN=cP#m$_sH2}e>2K(qlV4gEPLhJpt;(=yNPq&E&6&JX(R;MH=R9Qm}vTB&2#HgqbAboM=Mj)0LNSfS=OE>zm;Cb&U*5R&3^Z+#e!%D&d$*q&N+%7eMzu49S3Rlzf=UJ@%rOOk`gqr`AhBaC0`Z`iE6n~h#RSExP{lTixN`H4kJ<uBwK(3<zD7yZ&MwsxM18QFJp;4!wx1H2fChB|?Kp!(vZ-qU*&K9uhvl&|z!fuS521)qvCqjJvhGLw^5jy1PLPWd(5S5o=^%kJVCo7=@U4d|29#{Zs&lzzgmHDm!l*vabVRa;X*FrsJdpH2^9K*HMzv!ohEAloc=weeCFnF^FDntHS)e+Lc&9@l?3r0?=MJOUoWa0d8&4UhWNoqc_LtDjYbReb`e`zCN%{=NBm;L{2bgiDJcib_}e`PY%o?7w~9%rB?40r?8uqDj6kcJ1VKm@8>sm61XH;*yU!U3Vb<i;UMfIIN>(zc+rsDn+sPjS#Y?&BzjKS~HzHSWz}a-?KFHAf3gz2)m%+<Hu!0+|UpdBjnT*Ac^WR5LwA-}5s4Wk|0E=p|<`0zwkA+ZVqUZ<1*curn@Q5Y~0<&yLwq8J&8Tz-Vtl%}?<fqCx2DFHXW}qB>(4nrM0~gyMD5;cg8%X=S<$Cy&Fq3JLWmZyG<wY1ba>M<QOYf(z%P&_#~&%oe)BGYyQbPB;q2#g`Y#V5{H#0y_dpTQv^Y+#SLmJLObGMOTsH8oK&jm*s$N;JwNyw{SPnBt*|$$a<3Q*P%`jlOm2I5E&7tBVi!n#B}@@zm-LTet!yut!hF~7*8SuOULM_f+$K0`M8jsZICzvCqk1fzL`Z~Z!)_O881h9;$%Wiy#bo>FLDuTjNbxKDMxG3FWc;+m;GnePu2kTWdwlGaF_ZyfW3h*&+pFI?1LUqUQ4xokZT$=>L+X4;LFyKNk5e(d2llH&rdamoh??I8*_9=a8S>_48G6$sdsojo-lKMb?$l)xF<-u4m&BZrmnl0uJ_Wq&L9Z`BNqj2Uv%rT(V1JpTCd9WXY(YTR<yp-=8ij_9d`-9h;@1e8`~x(dWFc1F3z}Y>8PqQlN#~(F;&j+>x)f#GX{^}OF2=P1^6zJ8q4Hl1B%V$wm|yo{diMMmIx4Mtk<hX9}o(EQ+AZ%w27E>C{Jk@K9bq)a)l#156<wV5<}1pw2)rnFYn0yFwo(;7E~{1p=6vGHh!VA+m7=yr?m9J)Y1S@lbERFTq4aId=>t0(P=a1-`|tU%95r1CCL4$NfihV%vsoDh1Z~Ii4P#uU(}dtzQa#C{{)EC>f%^D_w0OH_E)TP-H5ZG+f7E7n_W-GhZrdFJS`1!8iJF(EN-!H2|b@ZzIsy41AcWw20&FW$nuCr8%0qn3%qhLwxJJdjeIzQNyXQJ@XEF46iWPB8zkxAOa9_do94C@G87Qo0`)IxpoFCqJnCy}k)R*mfXBfuiV!*|5iJF%i82R>ZS%}1;AEbqVr4Ar<S^*|#Z|6eQDe`_cT=8!^!TSimFwf2Em@~S3#x^fqbFuTdhECy2e#GYX-D{7{1NOZa(jJsEtm-w$d(lm5n{jHH9vJi?V*Cn#|l)jwiEzEBvXEoT{qyY&Y&iEP!hakM8k$jc|?=QTjf$;m#lTX(DqqIGaBsJJuK)oa`9hZ8z2BmL2ksdD5NNQJLZE;)D^XYoA|lX=MpC(ADTa#%u6X64nJ`f9;==ea!fW;fX3luq1wEVT?z~?-J`I)HjE`L6UCBsxhVM6?UOC^&G>wCfk`(eim?U9{O}J48p%w<@6L6Sm6gWa?Ug}K8vv95--G9UC$&20#*u=L0z5NXMlCLxaYoXpI}T}ZYP*#>e-4Upg1LET`y`o@5T|{HcM(oEr!ycO$T)YjHzNoZh3Aqm<kTW`Px;)i*6nsaf_OsiuC5LYup;!3P?o-V@-03)tKRDLNx7cgTC#)S|AI<))W<a`lu9Lm&NN1$xcI#gjC1H0V$-}p6Lax2(*NZJaO3jhh`cG;_0#2A^#;@2jUIrut(RO&`fH(Mf)vZ)z-!uW%|WCq<$oJDPX4|yY04VMvLgk$d9395kN(7=Q9Dk>fQw@EL3<w}o@C>r8fB00vWUzY9VyOJA%1D3$>OG6zh5>{>wUi3>-Vcy8rl%0hgGqW6%wby*$A~)>@WKO5|?S8rCvXM3#Td*Z%yfqhLDz|(-9Ow_Ow*os=wW6$Eh}Irs__U^r|gJOOvjq@tchG4>a$ZrIz^}+7nh9Z&v2=Ir5M$Z+}%Z0&)$8TuTBq52v>%Hb_i&<!wq+p+B`%Dpeikvak(36Oa-Yc*5l&#wLl@N=ei27<(9h$q-Cq(QFmrz;vYRYR#w+9E0m~L*o_>O%97S9uNR&p2)S>63zI_HnPaw5;?%ydAQmEV(0;=>`b9i&w&KE-G#5fm)u49Ey~1#=>|znCXBVK96I;9E@F!Id*lNB!D=q*Xwdeow@1x}ht=w~+HK+P!BP{I3ra%9w*6xGSQh1@AByT`pL^vaMiY~qZ=lm*kQms(RcbuE>ZK1-nv*o+p{oiD=_(rNHOSh4bs|sc6aZ9$)J8P#{ip;e82-)wghK2`?oUkPRtcm9@<gQ2Hq-a`5IH{i&Bhf+$J6-+1us8h06Bm!f?%FH-54>`6KFsjgc!@qfvYulfB>-Lr8&N*1LFS*#(5H_GmY9RL7!zRI=ToAv@zHQ;^V6WjRMc4_+K+KHz*I_X*<Vc2irq|KElMZQ#x_DEu4S^tqSU^pDfv+U)fvdfZg#QVjaLDftVoBEQ{)kAtG>_=VV<ITUj7fc-RX);PUZ+@r9f>5R83a1qyOZZ8n_LWQ`OW;R6W0e~b^Uy7OkHdOHU93cTbgj1@6y@*!O4thb_WazfSYP(`37E1J9<Uv};6T6CGxi%|<d$5zFdzHwu;N<fGdepJ&}%3YZR^-~m2BR_toUEWFrhvt&_0`c;&Qd0hxDgL|ly$yx`Q`SjW9U$t366p6cB)kSN{fD|^q(5p2+wa)Rk<GG^-Ntj5oZ;zA43S6XJ0RHX!{6H_DJJ>wH9Hl%yjRLi#$FuPzbk|V6Dbc<Oo`%mT;&jAW92B^Xyxz$rj(tPBaOB$k3*n8kE58|!#AQ@#9}vA3ndq$rvY+QZ1*3BwOQmK8BF{p9rhoYwL+6@$5EodihEb2k2n~zF;j68V>TvEh45Qv)en?Aavry_Xd^zXc;E!H>ZMx^+Ynr`a<RE_tNc9LCDSuWq}Ykqf5U+=i1YUyIqd!RrXcWr=%ujnxnCQsx8a!NxXVxu^U?hD@o`t2o}D`xF5*8B_I)FMjVh*devb3B%Mv9DY&+j7e14WutRnAgyV+~509nhS8KUfYowXPpw#C7B5tmb+jcEb|fD%lpe|gcY;i;M!)qs3aJW(v&?e|!dK5xr3hp*cg43>v=XRu~+cEz|Js5X)2)WjmrIKv+6ABV=^8QEy478$@kl1a^m)<m+Ol*GFm2iPkw(Tt8H&*9s(hZbTHcuAXf=}&Zl7bw#!fG+B+o}p`>7E^=87L?pI%^4%uEt)A#EPD^)#m12shmXYzQI$V?U@EUi1r1f$GAeHF5`pGXh|-du+Br~@T_31TQTMaiAW_#dZOJQhGV?`6JsEAcO?pPU_&M3>tc_t;6bl-pt1e2ba=415)m#qZy^kihu;3ycj}#ALM#8Jf=@M@r$=isbX-4w+LVgq^YO*?luZEtJlHvh#!JKY7328gCWSx~__QwQgd+v>AlNDpvCLQ1$TYe5*>-QW&q>~0rQYH{dY$=v1(sKbFDl(l&`4xFv5z3$=hmhv(b7|-5&9KsRcLl|Py%+~d>fu#-;AuTG4{_Cx*sMn<4u|2bBhlty67&I^lR-mcloJ4>O8Tf<&EHRce!gw9`V7&Wo%ecV-f)V35uuD5MNY1g^6f%mT_pfC6rwn?9c=AjCg&0|8{c1zaWjfc#vFr6zD&J>uL9Rz;n4ta^Di2aEXJ2f-5_!A-az%=N&E&%_XulxD+qgL(aaRyKZOv@G><0Kn1u=F1>VMEPEf`hjvZw-$6$H@_8Xop;<&$RFC7T|(W(@%2m`SBtRhVl3MwZU$yAII`DMYOYiWh~U%@<dO;BNZb6?lsp=spOZ%A~#>6$6UDmkpzISL9*ivn}@HX3WuD*=ir_Ae34uGUB&G3RlSjAQ?cJWPES(Uh@ou<igvsF|Uay$sj{6*xb#H5nk4Lms=lLj7)fLAs&*oN2j>%Y&EX|KZuv4Q=pAsw?<?EG|5WJrXpC*@8p*K=0_DB`oaJ`J12Oz4rK+SP$;90ffuwMM3%Xj*xy1`MiYdrAzfoH2Xw(DZkCeAVUpv$7+Foi-dtp)16m-rrHJlkZ2sbkP(*LSZj+Oa1>{{_AhF@0M@i=K~zN0hy}F7wG&G1tgFO@p1am6vA9zu^cPh59H0MhZASd&{7?tgx8T!ejNDbrvG^K$Nh@lq-duqpFLa!U<@X39)m^b=C|8SqZEA2btG}cHPNjC%gxTgyZiz!SVws;bY<8qJzm)9UyrTy!iC(&JGAUnxD*lC#<3DAt*y=OCaW*Xt@QU+cyHeS|=#||fRm{T{PMmHvqsrJBPIdU%!BAlkhUpu1=~SxSWV&h5u>&w?A^Hhs{4K7Y1#&;5a_!I$FrvceIA_2VDM?X0om#{=(94cO?1D!s&vgrHNGLnQ$WA8=56j?KFrkS4MXG`lEI`V-KuAQ_l&5e#e4m_Pj<m9ohhTeU9^wj8F&Yw1=F2~%Cpdsi4klCCZEKPQTvB%dTPjM!C(3QE9rz`u$?$={vCHg4DS#ncYg^z6ZI-E{RKFJ?iZT<9^|r2#Lq4WG^48dVM{OHgmN=suXW1uG_m1Tj9=(}c93b#bSpr5GyG9dtB$F9D4zbAFIHIHumqh;W5+SRim_BkCxj>1N^rmLR8X0=oHQyFHH=gGn9Z-CWwWs}OMoQ#M6xk$z)GLv6T-X8R5ZRTAq#?wD3vvR_R2hyToj?+*Mg|8H_qD0dFYsbgy)kT*f0yZH{U-9X-+qWA|LBeg*A5&-h^}o4jEnt@;M&pTK8Uu~{4Uo;bHYap)1~zADF`tR)F$PQ;8x#MDWh|uKmc~0Ng76appN8b>T^5A4*Nx*Zq*@Mou+SVv;O`S)bL%uV?igIiMV-sJG!puJq#N3xWvzPN}~wz{h&>e@WWFo!%k^Zx=RK%&B36hB?^Vs#t+A8rpqNaYl;@dX(^tF9qNB~)U^Y)NT$=?H5b9SzLkeQTF8Kl-NS@>_$%+gw}!xS(_v!Pd}P!*(Pi2qa}a~_e|!1dbcIR71*x@%?uECk!eL4$A}SV-tVsVwc;{_e!Ci<-!+wqmyfwo^X!Yb0Oy=>=m<6YF`8%T<Y-)it7@YCVjO_K`u>;A6*g3dd;>sGPHKm`>RY{cVXF$Ut1=+VkY+hH{e(}uT{GT09^bk`CN)b&VER-i;8(Brgb$IlSfB|Jf?-B-iyYe;t?~5hvh(^#zgBn5}sms2B<(L!LNQR|?Uk&bHOSM9ket4pTu*sq$AHbkBl#a0LBeb2XoqfR6$8GrC>JDb*Uo0PUaj1Ywv&?-sKpkEcg01QfL~i}@k@1|ne7X?K(J~F0XPm$yS+L>M^sv|@OS>by3q;Cvi6S>o6rB&OtC5*gDU{ZAfmqw!Ji2iC`HCdC;!z^`0#GV~3hvH&Ok{4%n#3_vjpDiIw4)##??5wJ7jauM+%D)n-#C&kwa8=m7nGRSPTpLscH(_FZm~e6{!?g78Je<Yc7|haZ_6cb)AFRqCgt9hbIXMI<=o{Qh)rL0i&b;j(4=2849?||BLO+rs-BLZr`+IdD3>iU8#*r$%HPEs14>b#Z5bx+Q38v5vM(78=H_Ed=uQd;pCz-r1+wN~GAC(@0a3=EqMqYhYGXo`10^^J4Bv|;am{&z83wJy>D8j=8xtue1gty24iRq;Ivg#F_r_bVIKF4FnSC`bpj0yPh_*p(e`oM0iH$tP^tSQ<I&$S9Fm;@eJXAT##Czrq;zTNS@v{5NLRDH_o_=j8MEr5rpkrRy#4)jAJt?zJ5u5?bANjhDk<mbtGC_Hqq6Fp0TZ-C<sndZFLd}Hv_u3|*D42qVXpCO${TJS!6!nfBbp)~cVn(+y^%NQ`W_4_e6z1vE5{<sY$pbRosvUy40Q%@<)**(dCH5KltMKifyTtzk6`(e_z86rK@SN`eWdo`KedyUcZ;;cH@a7$N?01IOv7Gt7zXmp1p0;P@SMP|_GwDaMBV^B=doB{znF}C+;KS&PF|j|hO|Xw`Tf9)Y63$PW$Tc#T9i`wvhZ;gmZtQ|QOxez|V2sopg{D0dEJznnc7^HiHV4*CF#gaKs}j&O8o&a~JS!07N*@+h>G*G8usceHJ|VOHM*Tj(1)F1Q=I8jrVQ$IOOYVy3$}iMPG82=QMlAJ_=g6p9C<aftZ@dYr*MENM`(L_7_{F3!YvAMsjVqg{A1rtJ5r^1p?=LVDOnlYe&K}ndNL^(fjqh-o^G<L9STLK=-{^|StbU6vZc{aTfs`vOl9Tc~tEqC~4_r<&w#UM<c7U(nqGgAuz-)5CAQDB20z9pj3eKRFv1zz0@t^Hst0`03?(d5YL1t@Z&N;YcLW<Cyn8&NyvR=kCK<(dF2y)VZwQk#asgEj-q7jto;F)8UUhb{+7+gK4N;(KyJvu81bJsF73oh}qQgO6tdt<eo^@}awf!q<s9Q-C@kcm$~J~e7T+qr=@TJuJ!SY_d1=q}`}6!x#T+!~=Clf&}qrjNHcQJ8D*V{nO?2rq!Hs3zMKC)wvtc(LLXZ6!{5>BKnMg$1_G%BIurc*-$_rwj#M5bubzR76R+<`HFQBdncl7I%^_<n@hTqx^yR6-f6@0NRtzL*l>qra`Loz8l}ujvYBxPlSFm18K`fd>^kGT`PJ}#8S3jhkn^oF;0Y}O1UqHOFNj#f>U+D{Pcf-2Mil*=V-+aFaE&V$>`W$q8b|0GbzJ-we6p4KO{W&)V<^9IsoBhp@M@CfMLMyg<K-YZcs#}+2wcM{cXY4x*$O%`i@IWsahGVeYXx|oO~#pk~7kW3eobWDd+d0e^4QkF~4B)+dfl?Twy~x0So7fhXH?KsP!VGr!)ySS6x(<f$G#qpDwo`#rN<7MqLq<>wCwS?vY@gQvkTDZ>WwxsQ&^@6a)gGze+I!0xqG73DyQ&M>yW%BD24eU8H?7Am-}#_c%HY4DC<4G<%+q*}T2qx&oMPkUN<-%$CT3(wj~%c<daiB2#`KKQ4eR3M|XVBco!SyB!g@HM%Mf*5y4*oLMrK(v}WPt;MfPk8!Jvk?_{6aXSy%^qv!64f?F5DEfc-(q!Y^O6b;{NU!HjoHZ+hxR>0)TZ@S?nFlSTm^Yr73g9<Sw1a5@w3GsF2Oc<KfHQ!g9?(W0P6pCO;*Ypg`6l5(BBTYXPOg=+Y8WpzQJKz$>({xo6;fX}SkD2lOW+4aZZTc;C3?JB1=d5+X(ZdTkqlb#yibk@4GhWpP})QX{I*$+!*nfFza3|=`<`q{-FcLrc&orB;OP}3s9T=^tb~FL?cLl@bz;YSTXnc4{F>FU{92Rd7*~B7<rAM%c#ks-jXBDIrgqlxh;=O<O%NPbtUlpL8I;_Jx)6zD<u|*hHug#VPsxUf;h`^cLMaw`J=!}dO4GtfRt|HVmnaT--R=FKz@k%QyqPK?Y6;my;=7B$77}Z6@*{Cow+SwwoSXG#0aKsUZ_auL0opp89QFeO??rwZ$vUnQ(MdJQ`$rBM;XYMeU>778mUNHtE*l-;<Dt>HW%E5UoKFtmv9fJOP<bN<*HD&(iI^aYL@DuK!sL&+g#AN0nNb8r5@@mb^m|=#q~M7+=I=5F?BuFUn1~K)_+Y*p;#TDA083X>JTh7}$j(YG?c`}xb{t<cRVw5}2sgVzB0?vK<Xwv+&xL}6M9n-foy0Dq1N?}kk%N|a?7Ou(l^xN%^?d;1VzVQz!!!ct4Ur*~O!E>Kx~w>WMC}!Z5xdw*8rmu8eLmpXI8<zT#-%u_Z>1Q{4VM00`&d3p^nyb^fcZ<1dz!AAJv~63hjuERE>px^RRcRDU}7=}xDK-BKtDj@TqSFEvdVQ73|ou{*HY*x-ik*b7qLV7_z4pLBnc=($q1SBu6OOJ(>T37O@>GTj!jXY2~Ai=wzxN0HwHUI7MB2WS$~Te#@0Bo@=63OPB6>h-=q|!Rzm?c;sXlwA7Yo3`n4!cz98r8@plLK;?0@Ep|njY2)xXi6VI|<$BH2HZP{lh_&J?L+YnMFlmz5}z4cLak`5n>rE<i29m0-qj51F&S-EXMVJMV#?VjYNc{E`{$y<}tBW6|+meAvLpYwA;GqjFDPA*w7O;Lp(BzMJ-T`H~arDYJG38c0c`up*3>hf&qnKb+(9d=kPekQR*Em%Y1c}63)*1e0V1O*;V;9%*tqrGrGIS^VREm*)gNS_@oZKT8s@feT98a~7m550B$6u#bu%KekfPe1~yB7I9M*LJy&wTg0otoH<H=U;pC3ZE<Ue3~j{6Cd@`6xQFq?jTpPMuEi$_;iDe27U^ok@Ey3`g9kCSW1<Ls$x+L)pznnZLc5Z;86T!$?p2GYz2Odg%rceS}SyFQ*cNY?M^vC#DEed)|_YK+UU>3@Yx32`>0W<qluqL9j|#F>liF?!Z-7A{WOchu#8PHSFLc8S>8<rg{#2q&Q3hJ3G^epAQ{RqFCd3LfO}AB^6AO=)4<D0gLhIzZeW$LZ9KgmXiiy^togICty<%l`lf+E1_T<xPSEG5uW7I)qPSsf?t}pEGg&6&`Xjl(#t*C5k0x}=-C}Lf6bPKF2zqu>jSs6VnpeO5ZFw40HWbFMK!#5*UgO|}wj?*I(TQ(W-~m=s8Rc9kjCE~aB;K0O)25%{lOH9iPS%p&;IpolI_6QeSW~CZ4*b)ZFwCU4Cqui@Y|lN+uN}Z@YJ<8)&ijw!H64T#7xqZh=?<09W+T);Xm9)(+{gK4eoEwN`Ep8S?}^B4*&ST?Vk_!uJY^nGF#gcHFfd$vn{?}EH=7@tGHBD6Dt`+2bpbX2;1f`w?}3<zzS&>V=XkWfu|WzU88uCi?aj>LUX#=Nh7E=P0Q8d}viT!6QC;IzoXDdl^XW_?<gY(~!t@V2xuBS6xUDz(-zGZ#O(B4FUUwu^3#X6qKF*U=LB2!OYFb)?33VpO&AjdhEzm&e^9J5bIDLR?k&}+VAsHI>{9x&tl=%Rn;n~a}YCev?#^owd&02ZEU8|0y#xd@Zrys$Sgjh3<g5AX?N*6rN(nYTgQ(uHc(n15k=Q37Z;KC3cz?6y8Th~0@TqA`l7B*%AftlUpP=Foh2C%W^n14u|=fO$eE`-$XJ2D|DeIGA~YY3U&RF$hMIjZhx8aKGI(@vY`c+f@6av?)3JFaQocH9OdyZ)VO%LEg^@Wy*K<U=faGw%2wfP9D269Qe<>L58QN(+G{1nDyN*=-nqeA_pjQj6T_oS<1@pm5@1COsylImduckr$`pK#Y*H6`NK893^Q)AG(7!2U+ih{tCGgJyk`O?fh8z+$H0k22Kx%IL}Zk5>7KBnZ?bxlR1mAMn{989i`xUvI`+7($q4UG-`MDe1IoYefd1&skX8{fPL8B#;TdFT>wku&Q$aDR>_UDk0K+2qdWi3z|fKuvsb$zj8y56fS0ZMBY=cdzei)A&nxsS0_rBwM7#i&lKeopqU7YES%}HKlZ{&ASR_GQfW~_t^AsAmW2kJw6915f0Vlw4$q8U#84G$C2H(~$`msZqv}OD1uOZ=d$F-@#Df=2A)6{_26nHJ}jW3XeJ#)EILz)d^gy}B{RT$G(ibL-|D)P89H^cUPvFKq<J|EFSOJyi@vKPDVW196VUP%7<UK?qJ+8V7y&;)R&cc~!*hPhFjBvXwM_nM`EGf*)bOml}%C7w|bWWSj0wfb?$X?Z3F`$8VcHhw(gyMAJ&3&a}^Z1hcO9323kYOM<&Df{>YQY!q4HkN?b45)hrqVNWUf?g|VSXG+5*jehO<!P`KBTk<Q_`<!)H3IeNk9s~au4xGfD8sxV%18s&C{qtG_)^u<S4lRit-UGrEtf&#X}>9}Mf;^G^@iW-r;@>VJe;)Pvc{AP?GI}vN3X?E!)pUFhmQ6$MdBopy#lQOPA(w3%#hFOMi5zlJFD8~svD2(BSCyp@Q&cUO~(w*0(L&m&uc^zBAS<r`Uo7LA7#9h4&AJPB$Rr<J_Z$>?|-1*p!SV%wR@1tQ3pe(h7a}jMZYomHYJF<U;F`45sNqr%74Yd=F>zX;vUX`V#^sVL=#lQf6HGhrJE6}%VKIld%m-crZF6+jb7xCP}S@z2DGoErvTks5LfAhwWV+*N{6rzDzAo`#Qy!!`EZA2XRCJrHb@-SieX4~HATc=t!_b?!e@3~1YI3kuI6YYP``|WNHyj@ZH`e)MWmYeoIy8yo-M7m+pP1F*d$(h75wRa4Q`g-<1y1Y;^b&eZa`KA0%O&N1j-E-#Rf^buy0doZzOigRZyKbS-_Z;^ShMwLXft$$Hj;SfJcW8zFpF?-I-*-E!0(>WoBivs2yv&)VM6z=)5yL?0g9WXZc(`!MG{ne-gc^%7R~XYpWS&yhlPZmWO1e0C~0+Tye+{p!i51h$0vdf_w+Szs4T?7RY?fxtS(E3`QQPtulGl#D)0Xf@stdYPUAbF3RPo@j*ybD*i*k6K}>^op|&EXcq=NizG5T<tgevslqRc^4YjHT(Q=nEtswV;>vSd$*+s1Rz30>0NO%6210oV(yNL6y6^heXvw78fJ{VmV6gLZ(JJc=gA!*96>e2Bke){y9r+^CFKKnfsoU6a2j}v0t2!~(_`AAGrHl)cj&&<8h}!{!z?$4C1)m7QVpv~DbmhU^rg0QJ77@Z7d_VM}WuMIXA-5r%T#B(5neKE!2IabDN-d>H`&j(5LUV9{CrkMnl@6ZJ*kuJp{}8IfJ09-7x578znCW{stLN51oq9*hB@KZK?&<VuZqncZ5ssO5J@=j(NO^ZJ4sAt)<jD7z%1gh~1(n~SJUjDB;kP_TU}i%7be)0bipr|{aSy_H&*xUpJ)&2xG4Ce*86aPxaH@Kavs;4%Q}$CQeNtwkbCcf2(dk7HL_Iy3mgL}g$+>Y#VtIR&aM}Qm+lV4b;jv}Z3k~q<o=%O&Zov0L5=<%xnhTM*O5eNGRgdyVyR0qYz-o|8L;v#@HHhzp1g5R*(|e{(qnAf})|KAMRRh#X6@1=RrfL`<{=&&JnTmPI&4nSVFvlPuUDePU6i^0Nl;{NvtrtKu)TP8tfbwyKk{X)YEgS7UqZVabwqbYmubjzzF2Han<co|DtLntH*a>SAWN8U-_f(_Uo?e0tn<_T)i)NF1kpi75vt#r=7ce7#qA2_@5`*LyXi=x)^E3xqMvU34NnoY2ugBzOv(z<Ah0fJ)n~OYMWWX)EE;NMh{GnyiSZZ$uQ(`T|$xB3p#1I?)D_N|7BIulZz$zkUR*-R6Y|9r3T?=&6j2@XJP4giyVJY`}V<tV<_rG#CJ;nfR8qF9;=^k-8=5ZsyAlOujYT8}fm7T_QQ5FQUH_%cIlwuWp<8C9BH#f3#ZM;x@nsH_F3+yp2qQcV%Tn!k0co4RW#);-BugZhF4U*TNl|0_tQo?xY=RS$Q{nt~N;Fx;PGHLFqCR*_8TM#?)7B}gOtIOZohEXbBBhwA&G^=Sk32lh;k#;1yyD9<-=LYI~di&O_FYtt#USX~%)QvF))1Dd03h3de-=kcqc0MU$aNmm(%<CpO8iW6hY_vlzb~0k1WN?Rciwt4Zt#hwd4r$4weSFc+?1Ds^Q}IQO>Djm>EX+)E$G%T+n098bun=Pt^uhPzrHH2$tN;S!umHNOU=tXCsU$hrNhv-b&^pL)!QK@Sk%%n@W=aDz0W1M40f7Sh;3Di$D#BdZS1u;S30cVW(D~(I<2(c8T%cU+tFywk9*U$v4QCL)iBJh6A60H1%7V2RODNTL5faX8DB&7WG&|S6CUV6e{PH36Dp^@K?h>x{2tyggDPb+9e~3!W&CI9V3O1{56aUx`^DI%oa8w~-v^MBKt1#uOd;GT0#X>HW<Y6>HSHQ`(E-}x@BJ2(o(?C`NumBJ+z%?o$6hIT`0n{W6mL*hpJ#;?kQ)tuIV>`y?0^;^huw(BO4R0>@R>{L;WVA=4A@M2nbCD5+zFnB{9Tz+FGaPu}527FmB7_kw`C^aRxI*`y=KfS{H`h+FgZLu7c{CgtCHN5B{6H-@RMtmW7V&+?n_L2k&^8o2!&%`MgA5;Gib;E!MwlVypme573Bhe10inSuMg8oDcQ>0V$24Mst!IkLbZyZZp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xoE*82$hU5(k8t7OiMU=l+tOGpX^{OR48J1L_)aN$lnN@bVA5thtn?l%=u=HJ2=d?;53nk(0E6}*wEA?ZSF5jOnf6Mb4IRL!y8UFyUqGxwhdO7S)q;+mQ|LsRY8!(=&>+os7I7F5>XD(*!UvInh~0I3PEug7RHHPzxZn(8_hM6P@E(LEg_U%K~NGXhWQ^97S3EGc2IEJ#~lQ6rcR;;Mrm7Qz0ZIGo_B;Y2VS8v8_ollwZAP5Hz-pdPG~M8h6TGQ8zN!)4hSu>_4=ndDhtizWrd><#^UZS-f&<DN16|WJQnu&;kOWv7>5jLZH0&*MEbEUPMii#5|yFykERbDi#b$=<MF`pE8*Fb2caILtk2|d*tk*%ff1pFvm^T-A`G_>97;U|tq(m;a9~XgVW)D4OTHs0v-@1>j3V(LNX6X8M1rMK&V&#Z+8`0f1euYTG^re$D8}{}F(JZe@tPNDk`Q8HO~}XzVdaIgQ0M3wUWQx2_edWXA^s9nThmzZ)6hZP3@ta5K~CW}A#Og+Vvb?Li-+n#geF7MD-^+H9g2vCdwn>{>Jmz8!jz+s7L?&boC;Iej=`V?%U{GxSEO;%)1W+P^tTB!3pdD(phy#e%!T8-97Ry(y!ba3W-FI47abQ@Uc^NrdQ!{~5e?Hk>ZQG@JOu^Y!7WDeCFnO7(&Zz)F!29mirkxs1QOFYx~s9Z2VyqT;}0_;lx@MQ5sL7z2N@kB+=NU-R&EW7@w9GC)>?xxRAz73MB{+`aLE~>q%9Lc#KnZru2~H+p4li&!<u(k3WkZ$0!K%LMc_RNck%WhOz1aA<wR^ezTyJO=R)%oN%$?_2t?%y<#`TzxtIpz;oXD@|HGNsY!jME8^y@=X5I9JVHfyaBpUM(!<UFc4G(-!(Li$c;jOuHLsZO;%rrD41cN5u%pGGj5uy!p_WAzv?MNg-n2Ec27=a<eT9AGIsXt*S9SWud#VMoImbcqxJ1hic;Y;|O=@1K1&m4CVP5sA@1);5xu--u`>;#7oABA|Zq4!PMguRUDb7m^xilw=enEmY|4$g%^mLr$#{{)FOsI+VjE^jl22{2F~h~jCY%5qgYG{cS3$O~oDh!hMC0wW~}K?DFW1V8`=hzJY>1OcwL=i|3^!fb-e9|F-+oRyM|!MI9!-BacAlem0UN{JJ4YOyGDYkcX(C)j(yRWf3huHX}eoSwNHS`xTr<rF*|BppH$WpdR4)Nn<~8E1eF3<j0u)J*GWkUeJKh(p5yEn9RZnX+oSfLP6t)_crrROILKyJwppQH9E#aBt`<@5`bw!$p7F8eckiqG?Tmb?2W`KA!^?=y~ovUMkyie#6no8z-SFX8c%85o?L;wge=Eu?3xfW}d>?+C_-HSvpNV9b_?2k|*bHUJ<$Y9Aq@25OFi&i#Dc+&}n#zgzz9o)YRqE&G8~h=7C@zMXWm(KzXb^g-1uFo$q7eSV!IScX}*82Y?ZB5mh7f)lBC>JR|`5k5XxCCtD_x$UApbbnE8n;y=-yv4NkvS|J>ks2S^zO_;97OJu8_${ec8Z?kYseyW;YYO_2<qsrUW?ZA{wW6cg<5;}NP3oAA^t^f-dXH>2t*Ep6sI-HGSoWoiYO!31y%~(jh%dqWoH={Kql=9&DibkMtH$fiW$*ENU7MWnGc4EwA7-ov{UTT+i!@=?qVEG=HpE)^NjbSv*9GI)-SqKKK-3;l$JW|5Y`$%(cn3qzst?b<Sc7kFb&e6dy_IgCbYhWZj)8p{k1lY3Y-gUO7w|@!FSz%5M9z4CkOOe8L1uQkMvhr$1^P!E*{Y-T&U^|^wouI>ayT2WT^*Nrcj~}PzgGib~^DEbvFIORensbsaos=Hr>6kuUC^gu%>En55a%R7}weyOGSXNmcuGMaqo4g&=GbPQV{c)JyWWk4G#4aauIVnK7%mJ?W5|9kKC^&(xH6WOyBn*ouyyY+B1~;YNOD|b`fAlF!TMyGQIMF4vlpM`XUFn8GBq=-D6kvp&D&?pif82Jd(EYS5M@w5>gOefQbFb4ykN27!OCZ?lA)4(E;@rU0azIH9shu9ogai=GnuTCSggSYpEWYV^ffV4#D9BM0NGq|t^qdrLZT9qgEZq%cyXs`WVsc4GY9;@+s0V3L2_ytNF2*kGa4<|Acgt&Vke-d)Cf!UU!s^0K3ux0}Eh7qcxs_TdDhVSgXkv#0A|xoo8mHo81yIJa8j7Z%@BTZW%|R!B0b_L{XRJMcMWqQlPR1O};;eVbqGELpB?gqfQ=~sB{c7^JS>O#^0g&+EM>*!RlK{bGXA$JLHUCN1jjSko8AK2(@(o%4Ry$=HIxCb5n7XR8ag1wH_%Gyd2o^$~jXrf>1$GhqakI{*8N9GFCbz?$FRwE{n(kflgpdx1UbZ=4SoBojcE}!Fo!oMwlHHj+n`o85<p)b`oRU@n#`}jg&keW)yR<@eMg&p3`*^ZcI%lAl+NQAq2=c2CT<dJE5rEv7P{vy<pF5Xx>Gl415GzTjg!;^Mf%ce{arB8zp>g%4{S86mUt30;PU|-c*RQ5`HTt#vdFI=B&(rTm@rWM@v|Y!kTZ@rXmy^igse8JbT;Wr~oNjd?X}pvEWdk_%FrS4=d3F*%urFe9LAD%oWAR~aeZiE`{+)9f@MShU4Y<Cnd<RMVSaM|e@b1${EZd_Egg{#X27nQWgj8Lcf`no8x9onHX}GTNm21fWIKpn@3?8{t<C{r8e8EugW|!2yO)lagK;+|UC-sN2Ysx>Fs-k~t>-n#7OH0m%3Ye~*D%?&n=8Ly;ySW<AKD5pL3gkB-w>DwCH$=H@A0LHKUCRAaE8;dp1Pif0g1GnJkhPHk+^<47COETy<Ig)zg;AmHZ@LJ)yf_E~4xV~bq1XvEmT_h{nml7DxfHlQh1hBT4|?;WKE#wnTkUyuQ$|v8O_5dq)&mN8jO&ojy-i^2S)eTLVX&U9(kzRa6N{IWl44W9Q){-A$UBw}iT5S6`=(T>e;1{?EvNrs1sh_>qcpPS&|n1cDKDlD(yqLpgcQ0mOU)TVzHePIoKN(f%D<z7vXr)z@+LgaXU;minYTe4#y&5(>5Dp;0NeTq11EO`q?I)W)zs+~WOZ>S;Furrx3kxc{uiLk|6O8@vmT4tPb(@B9e(7aJ02{wmGEa$4P98o4oN^7!^7Wa;jD7ltdmNWsW+fdG!lMo__BrWQC_v~cK-gFhwCv3qThOWtk7WNlg=~im)gvK0X{WMKhxTx2N@}1bZ>2hBJAi@{cR4Z__y1tm<sy+0T4&>s6HlD;iC$YVHJr<Q35I2zO(=h<czzk0b+sl=Ut(hab9bs_sWj*H4t`WAA?n2*5`S}Xu7U9P~fQkRIq>HjMAMkjGt3Yw-%Aial!1{iW47UU@-Xa0_#%KrozYPj&)NI{h-bNW>ZDZ_;r;CeMprY&)^HJ{)c-X>3fbZC5y5$lU-`?PqY!={#jkzl}njS6dCKON#I`@w(zYs{=WC3cMfKosg|PWUv<Cp@U!=%Fkr|5?N=}fIaNg1Br(&UL?{`!Coo_bAXk-1x(BXnzp?`Aehbgufo4bAtus*BLy+F3#J^Q2nP!PbYHdLOZ-;O-NyZdV_P09P87AONP&CG^!}@*aiKn*`!n`Ip)N12T2gB0@yxh;LT@<6>XXJv%xA+vB|GB*Ccv}F!D~=Za4QzbnrGCuU{0-qRWG#6xa7Y))B?kdWL#7rw)>%J+2wD)zkdj^*vbe6?k?*hKWV|g)of%hXs<iGL?L>F<x=!2f#2DZSFx&fhUx+Fc*OlA9ELO3B`6E3bG77DxP}(P$F$b3zo$qU$8325><~G<9dc!~s?YkKuU+w^Z;XteK4seZc={E<`s(~zyU5kX&ffq`|`iU#+lL#)lT3rKt>TauzA)qrHxA2h_#eu=enrQ<3iBF21(H}gcPyXPufGy=@mh?PL?rVtw%k1?xVRm8mJc!xG60^5qs7l0!T{PgcE8<;=@p}C_b*>J^KQCCMc7PgzRIC^r1U1n2d<WZjl_Bxq^b=}No2G$OeTkqTw@wM-(*-Pfn(gSM!4Uqd#S(}8zZ(3P|2BA8F2WjJs0s7GPMfnUAfBS-vr~6Q!!w|}P5L%Cev-7nn3moJWjBE_y#y4OGx<X05Pp~VQ!~0Me0S|Bz+X5yE9^$bFt!%zpg^_ED(gt~1s1I<m`ycl!vxgh!E6Uy_)4eEJ1tG$lHk0zXyQ{Y6ZZfgQ6ciOOwqkl8)<pS4*!59*+LxPJ1_laC&?{oiE~SHJUIVNK2+3T4WZJ~6+NDrtxUHF9$h1+*Tt9%jr&DRM5?yN8;iGvL|CUkM*%)X@3H>Y6N^D-td5jos~Sbgaa%~16CK|(9ObQ!x<KNI-$pslW!gJS>gIFr#{Dp(Zx5GO0eBZZ@Fb<Fl-4btsMNh!O`r0}A(w<zWm(vhF}X_IQHRZ$vUDnQ4%0@KzHBW1_}~fNezpn$yd6HtnJmrj1sD`Y@W|fpBwI&v;#tq>y>a?xF{Ll7n1}_*&_yN$9J4HdY-9sC9Z!=T?O0i2x^^v_{(7m)R4sgsS=z&$OVq<+t_XbTD{Muid{5PxjO>A(b0%`y$no;=mKRQDD741PfC$M4H#de^h%>{{9tSC6CXk^+ZoK*hg^TCG=W3k(L{?Q0o-MN%jh0<zq`t?A2XqV^&7191@^pmS5ubN^Sd2Us$1D~uOEcGNx<)@*3dKQ|-K%CEGu|~KCOX0pzF;0qK2<Z<|8UFU;pFtlG5;SMbGp0sFS19#yl8bmk<lN<HJHhO1(OAMowjbUist;RA~qt=S?DXzvOf91N8V#G<YWY5<rj6pDxPg}CR1i+aj%C-Jb+<j%-n=+caI;~1~ltB+yr+<K})7*ayH<jre}A>iEOd|TW?Lrvd8^O$(wOT{&UjF1~c_|(nPI&utb7pGgRtnCT1x@Q?q(GrJDfAY|<j9sXf?e0FHU1_QBk_9v>D!fn4?n8OXcSM?!tAPf1L7{F5O;P3oZZ2vQ`vo_5PFqZqO&96qkzY31MRtjT(Ud)U^24PBZLJVa#d8>u~6RO9V}Y3wJU%VFVHRuSvS%B4ANU%ai0zY*p&crr_~Q@Pao)8tqYf^IqGv*|mLC+3GuZay6G18`(PdS)4TMct|k<=YzArgBvgS_EBM{P!b@i3aR);No_n1#*-H?KnPX^P*_>!(VmZU9Zx_X37$%m7JVf&XSsJscV@jj_8|EPyAjckCLnyS-nNY`2$iU*o)K{jWl?Y*WrAl>wM`4|B{o<Rm3G+!o`Yn68f^$<~;!UCYJv1I`Kp<&Ez9CP13aO6qk@-i<3gJTP!Ww`Zy^tsyE&0%GhN&4l~VtiFn^Z=hy0fP7VOA-PoYeoaBj$@YNVfF}Qqduat|P;XDbrX0fJs=w)+M^q*aMLQ*SFR=WI<p3u?GC$RiOk~9txfmWUq4RUWwtKz-0_(g{k<P{2IX3%&zrESdg%`=CAIQy1P!OdvY945A2L!7BuD`uM;HUhUu^0Vy#wcHnArT9!QtT;<T1)^nb>1NdKy)4iYDBd@!bmc7?DPrECDN;A>$_%(51zjf{;H`^hc87?IIb&zn*bID~&D|%PDN7Qz=VUrXxy$*K|NJ>)Y~PH90~g#$|N7w6muT6I65Z@2X87bf1FZ#U3OAh2fWw8{D$(ttT84Ma0|qmA)->M&+Jf;+NGn-`|Aso8L+wVD$PE!XO?up-T^d=@_ONnDTiXyeS2PevrI8?w`R_WgSkq2aeZo7Hswmf1{){J4;i6=r^)^X67;Nc3<mp>df(U@7OJT>TE_LWbmzQqEZ5JO`qY@)ml*c3wr4f@Rqg_?{17*4(bVQ^zzl#(}pVR04ZMv6u_q&(L`nn;tb9+z!ydOZG#M<6jJW^{u-OW*xk?+J3_2~#=rEj&r_v=(Fp=04Qojv^K3wf^HU>dYYaK`<abY}BUWatcIAuG*?1rLBEj>={(&+=M)Hz!}>)?s_}w-S6YBjlQ0q<`Xg-a9ynZ%<XeT;+E|7i{d1y$@`4R}Xwfmc(B91Df`ivh@>&){&GgMMiUS%(hTncMWf^mUthsIy*B0VMV}9_W(i2GQeb|b`DDx`q>+Rs}t6}JGS~6b+-g6FeC#3HqA}fRNf{PNB8Ov+qMmGyYw3Xs+T8~0(g;Ro(<0mzasK97`xi4mtTbr1A@(qk|A8KvBT3C3udb#tXC83y7z3062xqXN>_5=lLHXOzuji2yo0?@m4eAuYNZU43;f?o{uIyww0?A32JYRocOI&0On>f#q%9V($<~58F_?KMaPGYb#LD)56si*<$m+CejTtq!ck;v{hyV8~%*@9y99z=F(34It5`r~t5a3J_@@T);Gww2EqN`*w9~iI}ae;cxlI1&F626ch`TBF2NI?E!M_D#c!v4I=E-iKvK*EN2bPhibgQc}t14fmp;K7Hl{Sj(o4lEX~QR(qb)bd6<^`kWHpSughQvBT9zAuMJEjyR8(39(t31uan5uL|BVEPAd+F%HO4SYhD{mv%uxFRuslBZ9ketI2Cp1y124ax)iUTUa6itz-8|5*GK1K9-YZ_r>hh|yv<Or&zO26a}`oX;IU)bFO(d1%Hjple^kv>_xnB3>m4S@QTk@%F$&6v3_I$q_%8p%`uJkF)gAxr?l5C7xrs7$nhqzl54g{E91D)Ls2ytH6W1SCxa@Z=K|N7f(J`QGZ@F=<|^V?bB(}9H))=KekN5pdb`^0}44QH#ZPxjM@Mc0RR9^=-&)BH<vF4#<QU-{fDa@M&4Wx@2&;@zl(w0-8-d>j7>>MDLxwl000OI1fT;n12qG$a+;}QRqK%HOtoG%I3HK5)+0cH!<b$*Mbby7z!(){InAP?BD5I|lTl&nW~{^;snJEUa9vHXD#B&BNP-}NkWksJmjnX119cZzD($k75d3qm7s+Eo??n>`JfZSHu@o1Ja8LlnV{1tW#0SZzC_w{{jy21_mh<~tZpbCOmX3_nt14h@qB|223ML{J!%f%iT7NJXx3YM<2nxblk%Z@??ag$$H?t&NlYS|ZL}(%oxLelR0;gmCsPo&&k!1o`uS})vcDLh-;5MRX3y%j=Y!F#;ScDC_Pn~Ma8>uQH16t=1B~+wJsmoBy;@k@PuK7DS*@F@?2p=D1m>90wJnGdROJ5_z{`mNa?aLQm*CjpnbK9@zy1J4mh@g`nA)4WlYPnb$CR~WHA@1GJ8HtEnYy;b=5U$H<nrb3&K6fdd=jHRJ9iP5*W(jkI9_f?}nHqp#vJ(;PJx^eFPkxXWu!WPSY2u?#cm1=aS9|{@Z(P`t^iF<9egn*A#{u8RdNa!D`!2EWUY??c0}K=HqkxYpk?e9TI0#fM`>?2}rc6fNie(lRk;MHjAu&}8i>g*s3+F)Z<;nro0S8QtbAZGFybP2fQBCcEKE06eVNfMQ15rJgkdO-qh&4^r<t&)CQL$W_M#W-5)OJOfiv{xRM#U#&H7ZE8Tx}LK9Ku<Mt?s}|8xY2T@>~oi29d|(@l*zN6+9ICD#Mcp!+Ag-cd0-?C}2|?0BJrN5zU1$3rJG|eYOGueLf-@sdg+ZKou3AtsT&IKHCw|Bve=krkX^aW(t8om&Pp3Ue`4Za8;0nMMXtjz*HV=VWS%6x+1n4yPvfxX0Q_2UIr8{1DOelb9GtK!bHSWDL6P51A|T(>m^ew6pD$WdGIGR3Ai=MB3T?HP)VRx$x~TR#HJ6B8UZj7!6XX?n53QRR#Y?>u3m3D>mkk;_=8NT^w*Ltv7aM_Q%2fvsnGWrQhpK686Q{n!5HIvkWPnDRxHr@n<uxF{mqq$gaO+Tg?2L$Z9;`QXK1s6p+(0F7L6lS)ClB()WD)js1dlf1TNDd;SdLKGd(OtNOLh|gdXpmzVHJ@0x8ldq3p@@J?S8Tg98a397Iq|`1*Py)xkpqMF=ykDgDCUf7#1y)<jH9$mz@8PXPFy;mZMqqfs!4fN=0Y$v}{?zdjk@+XwVY+GaC(rc)7u^nY?>$m}uDRUX?-p8yEe{6HwFpph$Q2jt_5kljCj{jR}2yP4;_D$1HD^1pgHKR-J!qdYish1u<%UAt?NGx2EGlH~;B<|rj~fA|_P(r0((rjH-Sh0m>#`(%v04cqB^Lw>LQBlF0ZQVA(XI9)zN+1~Lve9>LPifNqRR0P6@k1r=rDycU+OOBDZmmQwI*KS><LA5xW+sHut&!kuU{w94<OEy)DsP1$DQIKi>2-#Vv+L6hHy=4*OrZMfTu`&t8lni4>c8@GlZ*Z76C-Ls*=(Asp4PDarh77X1tDMpqn<Kl=pX`(VzZf60DV@Ui+JI3=eR{;m(%r_%v!TzG@&o5@g7+l*-XA*GC>_scKH;2mA$@P(QkO2WsGr!8YTAx9d_7}?@B3RqxBvqcG(Inf&{<BmbvJh6csJd6u9tP7K{Yx(GVI@B0%`L<eIB3jgw9W?U)BNIjsheg_;<|q+7TypX6^qLI+oQF>4zDh<@a6RCj<0e`B@czwuw263!gztA5_p#j6%1}+$>IKRIfLi&{b0uf>1ZK8zB`4ZvnIrwpJ!#ADzjkX>tjb`mvpwz&P}+t5K*{_TgB_Yt&(F71?|^_Hr#HgCg={%KIswhWn#5m_HBf)=U%Wo6QJkODfy()5y(~Ndx0<`twPDXP>k$mQg7ubP%WuY2x4x6N)!{&xQ#Ed^1wWkRmCMl3`FmgKGBbI+G!I*>^jWvHvN{r_-fFobhK|x<UV0y7b82PH8%)+}PN#p=^_m-7VsLae)#(_Q~9gzIN3<M)itd>c#9AU8lZFhInvr;K<HY()kp3kNv>(+2PU4a(pnKl^BzFSO@Aq$09p!?N-BgjL<zisz*k~a_oU=BldQxk;UY)e{?I7Y55=N_*FbL5NNW<6<MT?j!;6~&VE&Wy-rK{NxkEbk!6?l@Ze%2z)lnj>W4=Gg#zgU(~>=J$t1#57QLx38*Q3`T!fnzHU!1p$At>TsK?EtOqI@II_}<%BHr1~=R3(@<fTwLrOd5zR~aM|QJpd(5bhQ>A_$q-dt4bnKq?3b1yVm0*aHktC#oMFf8VvcX78H4BU&cun3m(RLFB<kfCxc14>p+w8y_?dJK^8R^hICq$;=|pa!H~W+7TA9of;Sf(CZJoH^1DNwHoSonjoG?#62)pRM2SZXCZylWn}7Dot=1Uvw17XmHcSPF5{HgK>KfQs>P<7WOhn@q%+Gm@CHQM0Q)rd9*q{_k#!i~wN8{PGcidfrmEoztpb}{#bG31)F{-c69*<57)X39hYt#G#yD4TZl?}r!u3~C7uCL3R8_2XngMiOo&8Xh|GHp1#=J3()akWFceQz>^+=D0u^27(ttYCO^LQd|Y(@s^7#Mg?p^2V&o`|n&#J=vj?~NeBdTG9tOy|LrwQg$Nus_?$Z8W!o)U)Gws)9v1p`#k3<}^_m3W_b&-t`5mK-Zhhz^tiNRyXHjs*Dq|E7eG<8xd=BnMcI|VUWFQ&?xq=emXkp^-@kv`kJ9GS1UAz5iy4`VQ3a)NKhLI#+<4sX(#J~{(JN6$Bk`2i*I)r)zw5n=+k>!xNQI&#^Jg#fa}8Mfu#2}=D1LHcVwM2ucl0fqoHNT?(gWTP0O@~fl#fC-E24@9UK@<wb8YO3aK*AGKsCb#cBk{>F=lSu;S*}&5t?L*b~0?kGhO;=X8I6@_F}so>ETwbLEuIpIdrM*0JGI>Xb7g<d2MHH2RyKnYhJYJCxnP&HNA}rEqd|cQd+b**#L86T&FJn?{E5HT5{#;mbHXc6=DAgw!#6K<hD=!RQqE_P>8ZkN;E7DLXn-DE;+ppUyKv247FsS=g}UM@dThPcC!Gjw_yP&4{_chm)gxDm&IGpFbK*CyhQSjI!aMr2m>9#@8&q3HhH!b5h45`*7!$)G0T1M_n3?j$+9T*=1_5LFp9^$HHxYdt0`IfN+RV{)@Cdvcvc15xxjIi(VC>a=u3;Ki4kI#bP~SN9t3?7@ay#`c3~mwv<w`M~<|qv%@%@I+e7&n`%%FnJ2@?KGK)Z^e60Y@7TTHF6cMq;o<S)lrhTJ-~6!QD`=+X|ETD%nV%Kn#{F%{aDHVFsdoiK#|Sb~E~jcPG(O0$9psiCjIpiai?V0c=CoL=$;jvc>Cj+Qj;$C>?ZIiV4z(SsDU7vZDYN+KCKz{9a#F2&yxZDas;VFu4b_^e+H$p3E0}6mW)n48)*^APqES8TG$ck%?D2dIR()`>>S`>HdQtT-%i}nWs$pTwnAz1%tvZ<yuOx~>%Zc8TJXNyrGLMHDKCI5h1_#se9xq%lYt?5hUoKGx0UZG@e0f&o%f8E2w)R<4h#7-fX3o}Ed6ml2OAwM?jo>mS4eDW>Mx-%?BFTnU5~5@-2PUh6gmwzmjB2T!i#i2hMG-244IxvWkXipUv3Pw}brXojH3<NA#cBj+)oQ7@2OJJ;_|jF6V?T5Jy^cEeGwfy(?08D&+=cd8$_<Fe`jb36KG-$(l+v@&U5F(Gz#2z`z-4G6PW^buh@vOGh|vgTXhM(j{qr_Y_c-Zv*wd@K7z^=>{M~VPN8FqYz9~9Hw>$KIo?swi5=lqmNE{9)LXa%J|K6j~qhuj`!pVdCq#Gnp`{mD<JjA8UCm|qgBn<L|WX>5~!oZ(n4^EuY7@3F;k1I|n#nQ+~i(yvfB6C&dBpAmdgu|i`aTyp2j0Y5+t1_^eHXTh!C*w28$Y?GXf=(wiV*`y-QXoT01El!#H#|6@^ml-gVTat|!x?=tnNaq@AJRFa!*rOm0VC>UB%E8sGM#8KHi27YRf}OR3lNZ4=rXcX2Xk4ArO{{>AP@o)GF2RlW&4;!lI&vag#&h3Shy^+B6iT>@j$~Q3P_CGZsaZ!7^aHxyhV}J4f3OXP_4DpREyKGFl1o=4Wp#&?i!=<FJ`+1=Izk_lR4=F-K++EbJO69SQIOOzKW01r5kRQ^~7LVK#DG=k;>Nyo0^-YPW7S!xeIGC&5>GV)ilv+RhA0~f~2lM)Utn0RQW=M#aIN(<+Eq1nBqdSA%M|#O(b6IrKx}TmFH@wJQTWln4CB~mhUD)NngvN>GrAC8M6KbF_$j72v^P`l)qD-f9fpiBV}<^uBW6s%hcG!xMFjoJ(MRpo~9T@Di4mSRxaqVfU|Ni_JS?j*Pvn*t^vq~fP~b`HPw)-!Zc2Gv3SS7+I!wlc{=JVxMC1xUxd-LrmAXzT5C^)K^CBhKNX+IYW&$}aUYe7i;JmWP6yewyBKFLgcQD%^C4V-beLq)!RG>}qNvnXD#Drp0002vFaR7L6A45Dc|abAaX$G}!phMJPGrP5H5iuSQ3ylUAY%ZL0U00&1PKBFhXR6~c%cO*=yH#z8R_Q2#;h&_#s3)J`c5JiGvmWyI!6^VW##HPo>wM6Rd~5YJKF@^{{!mSc9bjh3V;$BNY4{DRc-bZR<AY38uOfixpC36qw=V0kGVs+ndQFV=>zx@{FC;ERkY=5o5Vp-3^N2<h)gjQx~GoLobAWP?OD8_bUH<KDh2Blqr_aX0^U3o`f_)^g5RofRsnJ%20xPTm~4AjUr8d{r!>iF3H`00RxJkX7o}Sf1VDz&9eOcEe~W+yKODwrEBnuf?<Yu3nsTF~4vvLK8r5OpxS6>?0LT*HH}w^3Vd}(de8NONeP2%R$F|`+kyJt++sDE#tOu3!2HViJ-a0`O>s?_P8HS=Ppn)EoyCE9oF+d*|3}-@>WY;&$i*$IrqQsU$-=c8C#Z$x+ygRZU(_eUERKWTx+*;HO9?Rl%zb;KG^(nkc?o8@hGrMt6j{%3ZeqE{payAcZig4M9<62H}2QUhCV*=<dN4s3-kQs-uT@um`j_Q)Qs8YZNI1+4VUt{dacroJcB^u6C*XW{zZRzd@7sSLN3=HWHi_5wCb&CN6G<!7<d?QILIgE)80kc}~u7&R%)g^1XfI5i<`;Qd3P#N9fS`f^MOvxg3zN71<dL{IO;RWo?d``+dD(wHzs>w~3XHTLb%nyCp9sA*9dIPb|@qP{RJNIPIz<R<ISud`bcTA>_4_6Ehxj0kM-nyIKl{TN8k@&F%&d+an)Lj-YQp?XV>Ut<97`$v;EtzU&BQqla_8G~_3oq#KvCff(L$9xsE*i%!$ZqMb>lFyx;rK2U<QzcsqWuDSAqykE7=Sja%5hVK?zxY-`gUFKG1MnBN(n*9EvS(;aMy{e59-U0qGYXzLA)9or@6oY(m*_?UisFbsyjiGtW+aHsYtFB0mGT)u7FKeZ$fBO=kqVLJ>M2`8`1WizofJ|{vVxepk@02l|=jXHJ%aeW_I)(p_~sb#&nh(oOp-vrOuUV%3(oxnY6}|?~MD)0DJ^(G_U^g8MFZGhIIAyTaAO5bi#{zoI_lP7L``VtSy<>OB-*3Hu$JyUPMc44wx>+B-&B9K`*Mt-@PDnNVLX8-yG;oHW8s67NHPkGegFJAkR=M=k5jzsAl=TN$4t~M|7*xr#Ye1JC0d(g03iZ4SGSewm}G6chN-{=_+p?JQqlDz)wi#Dd(043%1XfOFe0BrW~wjQM7kbA$&&ZLuQ}<w7}`za4c&n>C)TKiQEg35#$2(2PUTT_RKNMI;Egk8j`&o;Nmc&LU2n6J~9|lp{3h46}5ZBwYkEHTjGddSlWS%EuK|_1HhXabIaisK#$Y}4pgjK`(kK|?E7`c;p8uvVGPm~>fu(3hxe4O)SxBRV}`Ju`VN2s29Lac_!oK%VpPETlr^#ZnRN8;+APjet=;E#N3BPEm6}p(vFXRZUC?Y}7J5Jx8oU$1m%pYW9E;i0ib3!3D%5Kivuty(_7EmPJQ%YO(AHjxFDTiLX-<5Baha5sBx<3JI89Z_Yu}oA3QY+){!_k#_1>r2Bi}^<mp|vT!QTLGm>bz&I%YG#Fp&3D<nSI8Yfk#3`Nk=h<2@yo=d#<Uf_!8JpxHDCG`q_7dA?@Gn8zT0tR+`6Co9>6or-6iQ@p1~0&HSV?VuQtA`2vvpUaN>3Syps_&`MvkRg(2prjf2<$7)0e#F{bc!*!Aa1`!Xy}?nX)<Y4UGV(s%)D765+I!R6mc{ngbKg}e5TLR(A1>mW>R&Fdxe|#J?i`iC4ULX%!G)Zb!?Fn)giuqU(FSc~D+=OTUQUjk(su$K4!;u>szb{X3*eo!;w>`D;w_=0IMkz=e`s!k&;L_DLPD~eSL0aO;pFatF!YcPtez?Dh)`v_jm={`q3^oarKZ!PMUL090BmZ`nd}a3@IH>?l{HCtuC)Xt!`ePCR@x7@%$>9oD~I%<vKZyrg>78{L!xS81Jrti7|Gg7HOMpISGh$}&AyM4IQB0bR8U5Vb<o&&Nk>ksL{S^$wEYk1AWWf%!YghGPoB^DbURj9&@7{Tis8aDZu8XoGMAS=uO;0rwUF_m0Pr5HZ#HAJX6uRECjWdyAUgWBN&u!mJ==Zo?nK}GKAQU=T=~9-sih=_>ogTqy;$moetA3qh}01o6V!YL18GnH$SH>8F&50xly*2r$Awswv{QcAU?lf`o>M65oSc97t|02FvWO3MLmkT4;N=~I4Qv^gmV(6lE5@r>L&3Io=tYX=UxkapwMD>I3EnD-zGzwY$de`Wh5iEw*#zj{;4UhM9I-Z8BI?<i=+ZL#rw7B5Api{5QfcN<t<eP-JMkrkgf<o!iJ+t(Wgtt=qKU59qr>$(+e{$i*|z(!MrHMRpvp7!rR)+HX>zyA!J57W+HBoFfu>Z-huldZ*CB&x!mlUlIknj5N{ZF_w^~WQzW<rrYG&n_#CTqQAT<n?B`hY`6}H}M*MH0p>BuY#R84~2!|&q+aCihp#C5keqBrVRT-rk<=4YvehVo%ygWV_#7B+9JoZ%O_kC02*r|5cmJ=kv%TRqKmGJ<(h5zAQxo7k}GG)RQ$nIFc6U+th&2dyZ)LT*(oRW<&aS{a$+!u4H&<a5|hFtAlA=A@sw;^RXpG@nMO=)hPKU~v*q0c%{zb645jG72&<D%C~*Y^k_{(|gMXj=gohoz<b`??`Nela^RES)k~%{tjBF`>I`kD|vYh6UD=+@?kS0FMR6){-%PU4goGK3j%wL?hpe+N>KN9!y_zh^Jqf2ly$XNlaMCANIyyPO*2<P+l2x2Qw(rY-BrQqAfdNtE5dUbv!uqHrkOUMmajG$`z*IKV*oH{<QvxOJGhSGbFJnq3U$%HRiwql@-GHg-3i`x&0q<?$pm<7vo)2N1dcb(2boYY4rg1Myn2J0Oe>*_?VbGo^_tq`Dx)aAYl=|spARSSbvOSHXleK3uUB>bmr2Rtt8&qHC_dAi9Uf^?+i1;lMLAb+$06%V+P}$?DO+T!7l@sQN&4rnaMnm#BwRV=D~>`ylg_Lc?4jr8E?QY(0+!}YZPJ&>QKkZGET95L^&eV<qKn*!qzFfcRt`Sa1+H|rdh@w;BUS<5MBQlXh(a-pkuLH;UNchj@rcek8)MG%nM+RGkl}~rq4+M@y|h_W=J0$y5C5bQE2muY>Wp05S6<6R(xls)rKLdwTn6mHI@twEaj;HrAuTx63A|LCeMK?Cj3I<e%bKrKo(xtkOEUJDbj2lrQT@(33{?*7KJsb0v2-==vy0A(z|XjNx?NUck-F%BuX3a#Z$%Xoc!%vYDZ?Jp-gzyTV~p^7J`3TYLvbxx(Z>IYhhQRZmFByxY5ohOM(>4P5DhtJ+1NEKNot08)>oc{cMymlWHPF93Wgts^v|0PjiE!w#tez)6F78f!35M(+sv``!get_BkxY`$Z9=?$t7yN5C;TBCM~_#1`cBUI-D*AliE%Asy?;v*)L!;>FL%wWuVA+w($;FvMFng@(IV_tINV}Rtf8?B5S@;9p0%cw=mMU){iL9dy9Cfn)oZOD7XCLOUX-qJ}lK(+3gAOV%#-ZJ2UoGw;W_(Q2xLWr0QL-%Hr-PCzA8|{)T?u`JvWt7piLKsT`CaBI@#R7Gi}Qn~wg#bWj>fzL$M6E&OnalY2X!-Z~-C9l$O<*MXv5N?K}O4M%F6?*<)5m^~N1uKYM@ISm^o<?az$**4hQW}(L43B_oH8TJ5f3iC-_Q*AZd2Kr3>o~%O&PB9C35|;>Is1HFfZ!+Yn^xH_CKwdtSsfBWC>qK?<g7CBs87J`ql<uvla=m6XyPO~+Fr@wSf|xs5awnS-E?Id?N0vTab>F-xNK4rQ(UuKwl>pxAMDhLUbl7kf-2kjuk(E@tm^lvyHZpjPm^YfEu+&OqZY!it+vYq&5w)3)cGeA2RL3Cso`aoT7_mw?#uciFDNNfc@rv`UtJtUABe##}h5u(!u=GeJ$YZJjf{H@gqAaJT+HDo9&llBQ*k1^Og{l#yjuRAqAjb(9$Of8@PTP|}d9P%(01#s&nqf)7zq*Ix4IvOLE5*dDk1AfL!mQwi>18c{ICe0fg^5cxS}*<dhD2MU>9XPTTM;i9clvGGP`NQB;A>)Q&q{-rw=ms!@`Ndk8}9;5Yc!^)dkMw+DuISM?&GI4w8IE~_<8fHpJ&Le{}XQa_2td4NUEP=X+g`G<8w4<q~ZWoX+>9CP}QO;9{i~2OX_Q)G}?;>>h#_44iMJPxPS0SE@hunzNbg$Po2tq2W&Nm!W8eZm(Wm51zs^S3sAq9A-6Tw_l~IEU=$x?S_zssQ2eLcz5Mu|cCUjD0>q8?EdOsx1iQa7Xe4Y$0_3;k=%+i+?F#Le#F4MUVudrBVTsE^xjvWXB~aCXXtc|IBxU<7>yTOy{~TQch96d5m5uQ;>h&rz&9qjL6=gGQwtmdlTTqM>q6xHpw~oTgm!a)l`RbMy1TUxgI-1lr--gm^tE%%M-!q#Tisdu2ZFEEW>IjG;EtF+1wWIlsUM(Cc1x{vk5#q+q&Zv*Lq46PIUDv{+TbO}OSg@$?3N3wSdkOKl!PQ*vp<a=q-}9+mon&sX%Ako&67?;-2&!2nkdiP9_C9ISeXU>~PZckE?#Dh5DY%}4#fEY<0Gdy#3TK+59dG!-iFzXNrFgcGi0@5JnseWLXYTNkWZyh7z)RX_UX+nKR~MR%nZRC{iQ<y3{5CE8R1#Z6!wA|9p_*thoS59ybtYFpLAGnjy43)M5oGUyWCmT?D;0eFd9e2Ap4q+0mfivn@US$=2$2{2McC5(Ff$}TUQaJk2XB+;D?XAVpV83tz@(9fi1UJAV58jyR8$=>rTFv7wM+B=L@Y0M(pQmbLXn#VC_F(QL?C9hQoiP!|8Gw4qp?*$jKAsJSxn9OUIBl^y{KbvmojU_`fmx^dW4A)&tc#;17A<}&sz(&XF(;gjf0$wRD_K20Kr|FfT2$h4$C-^byKCB<zmxDOXv%{aT^)TU!?ayD=vTr<YV^Z2^*Y-er$lwa*+_C3(bSBT=k!(uYzKMbpS(ws2Z%*C9b<JKa9bUONdxgIz!`>Ztd8cc@2_xQrO0G>nw3V%uuAkx82k&!L8%3r@biDQM+F;g1Y=nNfl!*x8<4gKZ^DHh)Kat_S|DoC>C8kVHqNAwNZxStnI55<TH&-XUkkN(lDx_3^5`^Sm1|nLr_wK>mqtINih#zuhxAxqg8>6BzI*$at<&n9=&|@&_{P}!rBV}@6r*ydG_ZC#}!oO5~K$(wU~h{@wAGLW{EK;Jbkmu4+X-7wr3`gY0FMZ_R+G}8*Dt|{hZ9)9=UQ`Dy8wrLCC_m!Y$25wFlEQOg>&y{V7jLq*^jGi9inR1^Gx{d4@l4GH}>yB`RS_?zUaIVBR8nXP&?6l=qORWwfIzx~|Zrdh0Rv+*g{)3iRt<ge`)^U{(p$Jnn`k8t7SDLB^6pcirEHW=3YoSjeczqglFaU`)KE2HwadO#L70l9{;3^H!i#y8XW$3HIBxUYz={!h^L-83?$sbV&3CUat+vA(3=Oc){g&#UKP;DStld!F`RGvYZEMgmUj<an@qBSA8kBVn8kB=8rbZ6{S+*pIA1WYM)$cfZnD`G+zlFOJE|NzcXartJGm`$qGuvA)^Sfk1`;{mzI1dTx^y7Cj&k<wFvDm_<Ex-C}PAsxF5%4axR|AvTU9)s}9Cm{&^KO*$abyq3BmUztnD?_N#>P*z-BPO2x8@e95RN22mnOG`awi;X>m4Rkb}aK^%|!z@2{?05LwZ(h+cIi}z>jE(d8yr=SXuL95+1836NP=i!ZaTL%SF2<5vGPk@&YzL1TZHw*`tk}%2=RFo~&9)7Eo_g;DDs3rIxfS?_sA;cdp=1c>r5V&v6Z)S6D64y$QwLFw8?zR+`5g1U5g$t(IJ}}CNWlb6El@DLG0-cvm3>6{F;qAP?)w^Jtva!*Sic^%4#A+A5@OnVOzQU`Hm<-7$ib1-TJmdy*9(DahFuSwcO<7roB$3@+5@>ePg}GIVU@R;2%~+@;3IeH=vI6^>u^0-RAQQJUwro;&b&FPP8B5a^H7t?jLru|sd9u(5pjXhTq^g#fQ%0I$eJ?@GS$z52P$c-WG(|0;p3+DZplpBTz&J-B#mbWyW6LDNGtR;bRW)^r+Wm<rGhlh0xQc-{B*2a#V=GnaA;P2Av{4nF#c-E?Q>VdX&=(fgy2^zwLtMU#q4@6GIPqT>ZgFbs^anX{s+b&3Ex{l#P6+_!1j#@aBAz;#APUDCq=*e;tKuI_KL|rHAH}+K{{U$%jF?qW0gg9!etb|hH)L<=5(N@5p7JV5IFZb~2$dE_OI-R6jr@vvL!Nx&IgeepN3!<s+tZhzEjb-Uq6!O<31+p~{xkO|9tIGzbg-mylkok~_RM7OjMN%nj^PQScp?ghJI5QLON6Ge2yH1z$$6#cmaSd5`K2`!N+$8457QPQJ)=QXUkP$K{9`fd3$nw|t4)_$+=z%*o1vvG>@%nX1{*F-soLsP+j)6zj?H!jNH#}{%-Ju@&5RQY%gw0B(9CKS(=Aclk!YDdK%hvY;4ZwI)|+>@cX)QOodkDO;?IW{-|`6bP14Par!UCA2y|(!=NjVG8trVU_VU~Jyt~iNVc}_oS}o)L0VjQ{#U%)lH}Sz`chSLsoI`7UNF_(^i6UfytzpgguLF`k<GDiww?y$%qX}N08kk`JuX-@*5a%6=s2>=0Z7SX;wvCE)p#b5Ec3c}4!JSY09_0=1)d=MB*|N_U#Bcdj*2hc&UkEV7y!fGYXUQ<C&wk$VI5Cd|st3gH5f<8aK+7%uzhjzo@+}s>x#Sjv43UB^9@%Kr3k2(>Eo0tl=_rlAxSljUi*ot2@@o6{UtdF}=s@|ORd6*o3w0hr0=T@#IKHWfxiGGvS@qQZcV`Chqil*>%F;7AXCnRgllHp|ZMv6bO<SSk@U9fc`+9_O1u<cHa*|~=uiR(&)R%_JTqx7ZHizG2bJ0uATLC$ok8OCRGqJJTd1S)cP8pe<;9?gPI{fxM*cdh3hU`8w#4ZQ$AH#qFo#ys}G>|EJJcefsaz~ZhmIY|Np~|4{g0miOshZqJ-GJF@((21{9LeMcKDMg6u0-$k*I)QfcrpAHDlHGREp*Bf`almArkAo?n_*v?GvzWHOrC@v&V$r4vR0yQdDGd%EoOy%q2IYBCLq0hKJ2l?8_#@e>FDOgZ+N)-@zWJbjW6-K*Z@L7dHB+INDH##qeh_&F<SrdVGL>!h(+f*Ga(wZzaebEz-YJF<b0X>kg;rM;}>^}V8%52@?{^$A(EVs5&f*JzN;E57Qv6Dj}_9R9|~MnR8Xw}C!b6zK*dYu37-S60*-^$<%kN`o^soC47|}ZsVl`nDTzczK7X%o3t}__p;@?D40{<E3OQ|xyt1rRN=6H6l@wE~X>KrA*bH<J8qDYOYO_8Sf)ivyk79h^u9F9}-QYhZDJe!3La-uqbbc4a3g#Jx1Co8K7GscdCQ_I9^ix(8h$&M1zY2m}`X385N4)yS)8;P~C3|_U&R^mpNdwA&*}7N*;lLIzC6S=a(w*1!Gtk4tl$7@p17b6EBw=7@`9<(<M)fd?YjZYoekYkz;E~~n-p%QRzDm1BrmkUW7g*M}5KT=YnB6kd2ySQotKZiz@5itje^MsUPU43Ao-yIzcl+X(C^ja9{ov>6yVwBxDbUI__gDuKcp6(m&h`q0MEi~#%s>q)1f?ZazYH?4L;EqvsxICP0X6Kuuy+gWfJUi_Us1B?5YMqf#VDt7KL%!7;#3L`9YsYb<aZzwNVZt^SxfwzKA(Q8kca9uiyS2II0M`?>%ei<SHLcps+s`68YqlRrDm@An43@~Cm+EA;z&B2t1V#9)H-N@p7~>9EXdbf{$M>`zH^bl#|Itoyw1ann?9dlYNb*7n^_yo^e=rn3JIS@x->`Slj?gxDVsN(qzSwdvxNtw8^1_vpkQMmno-p*{S&L7Qif(CKkD6LDFvQ5$%;H{Y(WG4j?_0#H{w#NS63D7tJ<1nd6+psKF=zOXV$@9nzc+}__>&x*E1F7v%2-Z$Kki$|1XZ6GjTHL`Oe70j&6egGmJF1rcw2U{5ng5oD7VKUc<G4$x}X?55cpfl@f83!|QNw2pVX(d1xGxfDKqe(1U3)pl2Tj!6|xyy9K2nzAFclj>p-6$n5EJG%bb<qT^y?0?LI8J!K({su8RDtO7^Z8j2KcT#lxSJu`A>!_gYlXJoEc@dXa9D*WlWJroFl6ut{HRv$Wi?35;lqc!BNPuqM)E46)ne?s&&ibSIo5ND4AM4k9|IGir{s3HTT*i5ZI3QdaC@Gaz2PJ1+PeM|x1>lbACy$dt%D-zC@;u*q-_7n2US2W*4c;^YqR>n+Zo1YB$ObeIB3AiVq8j?k}nGi$9$=;KbRNZv^x~Ls@7Vj3>1N<Ml+0n|sR0+5hCwz<a^Y*Mtf`EJuxl($%gqgB8aaySO*qhK{v2ZsHjY!TSVTcSL_R-75Wd#95<$SH4&|K3e$e$Gr*Bq|JSRQjKR=Uz}$dM(?qjcdGcIS3r<j84fm*f?ZK7f9G5!OGRt>i7bT@mC8ckUMYWWH$>95{?+3kbvA>L(8pc2CsHGF1ZHv+b^EGV8pxcTf>uXI@GyloZR>FV2)J+hqM~!w!Fry$b2K@OzSg>$KCj_d;8AQu?YZki4rVPRn>*nC7Kyyc_G1)u;}3!xc`ZcBT3xH9$nF$^(ti<p$Xa+TjZUxq{qZIX#dNy|u}{sn8DYUUj9BNHOz;L^eZ}EQu-;`zq5n0lG1g@awo%1D5GkEsLn(^!$Ats98zYay^aZ`S?(n-pGT5r3en~V82$)<+!8<ormr&ZbM)4<%{-8`j4n%2iG4^2BU55F!2(|pcu3_;L@tJ+*m8%^50gvAs%2j{H9{A_XLl(+nESA3L4%7ZlO^rV4PL2RoU9!h~pVs=ar(FE{SrV%)iDwa$7RC?|D2pTMv93?gn<e+R#PFrdI3nie|(|4%U|Dv&Fi}+psSc#dZ$E*Kw7w;CF4Ru;V97rc0({P=U!THVd*!vx!RGjGFA$?gDsNdjHQm;5`QjB_e};%V@KA7|3&Oy@rsQVc6i8uRhV0P6rp^j07Wqi`n2jndF`88Q-XukJE-l-_<d*be8r8=O@vUW+>=N3^sVNA#|8XRc-BlSCTf%t>nm(S5jmX>9?=>K(1z<|DnlQ$7^s?AS>S%Q5d2AYu=XM{LPFly97x3{;NvBr`CB)PIMT{hr=0$>z61wWt$yVCFN^e>%OTW+8QodB8bPQX-2G(L`B?cg$T_KIq`;UMR)?ftG+`?D99lqq^p7^)q*`04KWcSUM(Q5Y&ZbNUvw2&>2in^A8nd`fd+zg88Fag^k<=(#J97+dFXHhRi3SCr(fL#p(<gl6CT(tD5<H^uHzgEYh3~$1e%t8>N+`mAn=1MWn?C}BFLMT5(xuvcr{+NfV)5)1}l;ONvXqk2Ej5j6EDnRvH$e|RR|KsI%WI3`2U5$0aX34lt>obx*^H3K-0}RpW@cJMO<#ggFG?sfwVH|83P@6hclmo@i!B`Km|{L@z0`xt1mwD;Gw<v%lQ!a(xK|K18)1Rua3h(35qnz?W%W=SZptch$A_stUA<fCiGivsp}v3@nS)@xu$)au;vfU3Qy)O2YPNfsq?O-?`SG-m0FaQ`!QFPQb7)pwrdbi2(B-{{%vVXN)meh0v~`vIAfM^bf`vzS)Z>KK;`2_|H-wo@bZ$4>Fx?78<KB<hj|hAkTXgp+G+bNcu%OUv<OYrp^4l{t1PpNKAiw>X)JS9VHo%^;K{Ddz;@xfZsebQd-u-x1_3W?;Q~GNIsFZ!poSK=Ix5ocK?Ew~6){=s{>j+xuk2nE>=!z1vnUw`-G?$(D?{ojuA{JhQsIkem5$3g5m=e(&s;>rnAO7dr1Y)VbK1nM{2ztursph^3Guy7JC3MQR}Gp;2a2X_Yg}S-_Mhps(?X#hu~+t-Xr%SM(Bg#8kiu^GTviHpc`Z>YTw&BKh21n<tsYHgj04H-4$0+%*fKna0T#di=A|HVi-=5no5&kSk$ZC6SI1LUR|V4;Pag5o!%as>0-9MVD&l~a=uZ23lsmG(fqEbZ<)BZ_U8jZ8--nG=K!Hs=<iOD-8+T0Z^N1XNhkR--yS1N4lom~$O4^tZ23XmZF|bM3OD^ct33Ej|$U-{C&<fkcr@c=t2b&t9zaS;EjkD%+$ht!5$EEdq>R4QTr?9jjSy`jOOl|j2AAarHEPRAO5<0!}(n&G5-9v-k=0}hr&X(SIt?j_mIaah(jE05oIsqg{;7+W<0zTX%e^PANV!^<WTR`)C`!d#38xa?KZm$_t{(9$oWm}ljEG0(bfFiv*_!j${HR9YZ3rjT4U}1}DY>>zlP`I_9(J%7Q+8|^ve4uetr0U825~=K&^W9{;9{^KFZy+m-FOr;&VUBXLp2h>c9y?d5jh1S1NP2~)%H<%GeOq&6eSq`H-a0s(D!9p+2YhV`^N8yiX#ktaV*J%Y4LFPlsv51Pz(r`ix)|U<g%Oh&S<<afVmd{o>8h+|g^Tr&pj`O?{8`_csk8~V0y%DahokppWF@^%P9ANNs5o>5v?d8z(+l=qQxzsKK9KG28)sTOw^oqV0t<%^`*6`S%%V1;$M4f)>rG`Ss&u#P;P1}o7;4?<rvAneM?$vDVFS8-T(%}DeC`VLLEH@<fE5Ra@BoqR&Z&Z%)3tCCAx!86!utBeV-nmt!wfV9!vhMD`SF;`K3k@-YX@+4(uIu4JZ1Hxof#kozum48Lwl((FWj``DD93O-_qWP{;kg(qFUY{$y}-)L{cYOLfFd=fer0RPGD;Ds~)1~2BW>D@i8^t8y6xoE>^kVQ|oY8#ZoYy;lY(D#i3Mr&P#_`cCpgM!xQOa`o9)NZCL%a8R{XNp}H=CV^KIhvp0hv1jiV-PR0kY^;VKb+2E`L++(%wkL0eV@iJ#-0sDyGD-(pl<N+Qp<2zA#C{uBgX6hh3AN>q_AN#7TSpdom-m`dq#bYM$WlSmsol)cHMv;>LA;2?Gb}<O#M<=uFbOdsFC<0P|k~rz`5ygEXT2SeQj_*;b^9ynSU%gbkif{jaXjAmRuI+82JXpPyS*LR~9}&ct>nafk%435V6OClAU&5C1HD&r(|0v$Xi;Z(BW>wIN{y+A3L@XFEUGpllNX=>5fSZ4ATz`<=`pSFL>6a5cLXCc@;rIvMcF0B*1sav*swxJ~4;VLP0o?I^p#!OS;tZH14q-Wj{{I<BcA`cRlxT^IgEG4lbc!|wLfArlc*GvqGo_J+u#J?8(xk$v0mP*{tU-wSdzlcTeGB%@#?B<|5%dD4S)xvUczFPLVR`${HJkRA5nCZle)p9wpC|@w66M8J&BbYjlV|DipYgV4lCsyJP_^xpuXY0%6axN^J5G#r*Tx5)*-1&$mSpv>BYA3e&dm|L>r5tQGf+CYaVd<zG2|i(wIfCbC)6dnaj#&9R`+H{k1<}Nw-4=?b27Ao^sxyPtLt1E3rJyXTrvafJEKo;;zPC-=GN_F2}MB+&9|6~0l4ODceLSVH#dChO6b&*O}EGqMjNugiim2hdZ(qa8VL2GslaiJ=QxE+UK8WdfuN*0FS<_$LA`#QSSwJUC7Ou?2FFV6%>ZC?KGRHDTa!H!yu}t}yb?nFETK=J6yUqp5of+_xKf;MEk<fb!{(^m@CJ%Lv6fj-`CzoHH_iGL1jqG>tmUPmE2Q@F$d)liIF}hrZZgJq$%rXH$U=2&Cvln2SAi4>WT|giPtkJzNfd~Of}qTe(X_|x@mg$)4y-E$!0)xzksdycLVdd`3FF!p>S+!`4U0UuQH~WY*EZvQp!)et2AJBGzS849sF=zyJ){AN2NY@MSqx$tj6ulp@#v_S!g+$_O+1A5L6@81)~C*Ykiqgy#)A6QP<iJA`l`jotcx#zB1G%x!e#-QUJ7`Pkof8TqQZ5VwDFNYg+V_8NycDGkH-QfJ(A5LA>)gxiJ5~&c^aHv+#Ab;STo>&EXafbJ>U8Kj}5Wp?^x1lP_D=oI5(2f_R9_t7gp44;W8;92uI(2$0cm4kIW)ubz5_9`fSOadlefe=MEP*JC?eG_vVZz;Li?}i34HUg>r$VBFusW7J#4ZkWqGFQt*ND;202$uKX>_-QQ#)q_EqRWo>wQ-eRy~iRL+%4dzcY$JgP&JI!-%8;ub0Z)X_alzi>nP32V(kA}x7Z1~*`8W<&sP5l}J%9T439^PO%4Lq%stEN+RnJQ{(WvyW7-6&UE*2_G%y^U%eYKc+xTtyK&$pembm>%)$+3V&{$2RsgvMBPJUKM_48?CW96n~I7v`r|dux@%r2CtC!Ep&*b=0qb2{Z2|cQpcL0w{pu+Tp{~S_W%uvmPXr=PBu-=R@U7AlQzGb!v<bOUY54<O9Ki6qt2rNpbM^!#W1*GK2;@tT5&`%coC!cS;=}gMoIl(EMG?hc(?~0ef{|}iP$ay(QF=lkT(=f0`)bfp1#unG<lQE{0bfVyMO5lODsb?8Mw0^1nNy9DDQVUHC9gR@FECq0>XNX&sWuX9|OjOXQ+_@_rnITFB}aL0*`wOJ3Ei8KLhKhSd*#{bgwH5K<!TWC9plQ1M}$4(Ro1;qXWu}t%xd}@-QexOD<Or0B(W=yH0jOv+!0+R?^TiFW5oNJPDI=mb#%39kA+fbTW2Ab}(DKi+M8ED6^LLTn8^bx1|1=j88a_Z3PugZt+m6GnGo#r(WYd{PMzDCuD8dc?>EpyB?DJvyOY14SsrPvKjBbsxFLx-Xk^R?Xr(iXs=w6>6xv$oE8<n%Vk^gVq9Pbx_z0J!?U!G=p&l;9%LEw+l|luTs3p}t}=~$8~CvpB`03^RM>-Uy6^9ex38H^BwHKYi#3`RkcP)(sb-6gT=LpRk6_YNZ|%tD-F<YaF0ecf9>@63<`UBrgBV#@HHRfmi!~-M9xHksYxG38PHc4S8=-wktTWG5DesVkNdZT4w`Tu0qrJ<09zfm*NTgfeh$`SH51-@NFcmjW5e5KLD`pF$kJ`TKy8+A=3Rr4-w@bMt+a5eici=iHmsS?r{CDuaP=;l+M>t!cV1YY8oNT5MrKWs;d!K=?Xa1g+W*<B#IUj?6Av6guss;GPWfMf6u!1SIP^EeHJ0@#n;?D<B-lDJg2mY)E_L9hp+DU`Kbw&j>9k96R2+k>)C^cYgDGF#j+NcC3YZWE)F*-?RpdksNcp5bu=n%qz|C!wWkFNo{m8o22s+UTs1|QR04p|W(eI$CI`RA5qQ!@*c(@;(Z%AzUPL_fl6u(Bh(lJ>))R%5PfMRc95Qm)&|<bY98;9O}A0B&E2Q@5&2&`0CK3il><1*{)2MQEfRJ7!%GVEOExsDCI{rB@M{<@wzkslFDUx%KX!Z!hjLZS474AY)R_U&~3MIkNRNHD5tGrKud{R*yvJBiHZt@~DkKj1yIwfD<`8i<q*^WJ<Lka+0oe4y>wJjkbGKqZ0p;!&-4Gj707R$uw;Qa;_?55R&B}p5(Y~*~!$ek*$8mGQXm(pd`EU26@+O;aTv`H7_&Pn2HVJ&*Z$p%R@kopStg0-MI^4&1Q+8Z2m6Pt}09z_0+d4&?uIHzAuFj(6~grDu~v@LV-#(JPVEX^43b6roqFmXI_0oCGt^|W&39~HyrDD|H1|MuU+BDYz5<@c9vp$EU;mp^?DDCz{t9;>Q}DI9%9rI(s8?exl(_}L*U6Ff2g>|wb15{P!O&3TTO#u&!hWQT<6bNPd^okmP1+E-nP-}3egj+jZy$rX#k*;fLA@=TE}Do=~b#h=C~Cy_^DEW?cXAl{!S$R6?F&iX1g(Yq_Ww-q$q=-SctjLM>pACM}s26QEc!+IKfFLE}rSSV9$f&*`f%x!$GvXr6zdu{C1QD{$po=Vcav}rb|nPJDYc&pw4sF>rw{QvtLm3Q^0pB4`5Pn8vGyC&GbLsD<-HWX_A|Y;t3yRza=ddYq)<?Vl8!O#9`Y`>k-E(@aaH=_?u?}79Mq1dS;_GLw0?L{huHq@L8%~_tU4eyrEGsYG$&Q-Wp9k3A1?leiZ&EXMwYZlqW-7m36bF62Z0NJU&l!RiMH+nOy-x9{AyJASGJbO_;+b9aT%48But%vlAu*2YD`>JRf4e5|o2Xvh;s2!XYJnM)CUcsTd2y&k$Zipq14$&Aj2aInP1Gu7cqi*bZP&wQX_*9)wS$Gsq`mrYshyR)p@3@ZQkqov{cVS;^+`e+N=!f%@Q(xaU!GzGxVfmjGt;Ne|dZh!@o{g37T(Nt%hQ(xD57O6!%SNZEq@cO&%z`@s@uL#hdai;aV+zDlwzs#?(-RaES=<wD8UXNE}W=`ybXz2C}Ev5i|e8iaobcDIbrPPJi0bjS_~4P;aoNkt*E3A0$hz(=91d7<CAC^G|lAu7sOANCejSpLzg?AayYQF)X_b>m)UzZhk}YwuMcyNKq(i=);HagYkt7Ks3(zy9{NHpv7{D^?jL_xqY1l<@!q5;6+9t)j^?z&wvF`cj=d3b0R5ZluxPpRSxu!D}14e~9IC(W5Qo8&<ZRM;)7ZXhr{&8xm9jAE|mk`Gy=&#ngVo$ayLJHV!_hfmZ_GsxfK6>jM1;1Ka$2viNP_1s(J=%FGK*yOu3_j`}F*l$>nm3TcTtH1|7eKDJs`$c`B&mEz%sz6D>8eQDRh&-t+#bd)?T<p=V5-p(c*>@$UQDY$Pq?K#)e+M&YU&rhOQ@1XTqs1dU#X4E9)N*)O(kBp>PZ7*f5ui#+OY`0x$roI<B)SBfxr4RNO+gjXYfOYI~Y*<KNh0Sazr?@;4Sd0TZr8nYO_vT@9lQ3{O5g>yi^=KaiRw<dV3Qeo`Zlx0RqFvsS2oZ~Kj=+iwh4D*7^Svtt7pyh`IR^eQV>zA{py@&p@(JQy8gR)$i22T~#zD**5%r3ai(2$Ns_HiM)J}!?1QgcVN|GDovlmYBXYtByVzaNa@8MqH7-)6?_(C>H;y!zo_5@eDqI$cwlm`3k#-#kZ<|xkJ<UHzhVo`=5`H!Ie@Vbv?S4Vb3RotR;Muqz`T-bEl&cFN6&`~UAiCrCYM~yT(aK3=LfWh)r+-2?{1bq77rV2}!6{zZz`b{4+uy>Rf15f~`{G`1t78`_SM_Kp<U7|W2j7%Y_VeE#}gX>txg-2J@U+4PV|Lh26Me-Hy)}4h5IyIDwlf*}(6qC5V{P49mu8#F`U~;F)tVW^$V^QE_RiGru&Uho!j=1b)WE7}9Anv&~ATX+x2pOFnlt_SV6nGxgs0gx5_YRSQy?iE&f{bT;ncatW_a!wcpi-@nFF5wPj0C@)U>1mkRj;63b>7Z6*Yw-CWQfeG;!ds!){SZ{M3?KgXUk~i+uW~3ud~T~aJbf%Xjrb4&UN-FcJdX)x|P^=*CD%ak-d^7;r!2I+3DCOjcrWV0F@ylHjh-eP0aM`nm@!^B`m4Xo})HVU$2rJYc*-{*s9nO7gE(_RHYo{IkjCvkTjbbRNTa$^KC&D9tL+|I<5d;eZvGmo-?<zjjS`v@sc>%WB{v5Ztz%$v@_PyT^y}|Iy#>=BA8?VZ$`_|x3e{Hic+zD&q%Qs?kd_=$e(OnQW@H$NsbUvD383^&wcd^g}0ZGPr(kotSS^+)9#khu5tCyVSkRg?@rqS$Qq!S(<_!4Z~@7z-36T`YKvJYNUFF&fVn@{bJTBuIvwS_RV9W@W#n$QKx~$^z%7h|qJ3LG<6DSM9r*F)a&a8_yS<1F?9quuyyo){|Ll@+=2ITR$Z$fyODe7#4)OicH)Xqr-|<r@EFbNpwZ*NKPnT)`+X1XxZ2(nU`jZ|UVBom)AT&iUv5&J3ql9Lbk~b(7S#=qx+NMY^Rzho2OLJ(9m)vL4(dxxmZp0qTq`n?~!J5=X9F>eq|6~V%L4>lw%&c?86+PPVV<z1usMa&t%M$yd*pPz>{GDO)%_OxYi(o{p1B2O*<t{FKm_ST8V1xmDlbQULc%aWNOm|DLez6{y${9HbEroRA(MO2)I1KND>hP#__Ae#Mi}+bq={|n^qu9$2H<FO3!=>hiN-3!PPTt=ax^CW8RyRiM#WRsW;I{<w7?To|T>bz(Ab>NL9YKDw$hi+5Q<!5Im*ERs_Tz+T_?hn;LYQPzT-wB!sC8*;IPY1RLwF?UsoskMxju$@Q=0Qba(gPN7W!HY-Lf?-eyN9S>38D$x8gI;9QM>I*CpU*0M|nOT0HXONlrt5{AK#JqV+JN_a?6}R~4PmY^|LjKv1<g%=ATz3DU8kMqA)tr@Xe`iklGDVB^VUkW8jc#B^?d#I3y0uWWRgnEt$ovQu-vEmMmI(Rcf!+%){|cTLngjX#@7YEEY$P|evnm1^76;R`njUf{>l(w+N@B{3R=VBK&7&l)Y16IGTIKN57fA?6@N8UkPxeC!*zP=K+V(COGm{q|-J2dNO7@|o<zlUkIxP~v<Axxs`}%JU**5wgTz)ahQTcKV~PwDWd+n=(qmPis^;Q0kIctk&K==<Gp|8&x~+SuYd_PtVb&<1q7|FJ}{5;^{>`Ft8MolUf#WWu2kON}mp!zLU^U2caj6y@#_Epbk2m+WkVQJ${)l!5eR>>HFUemWK@II4<3CqlGn?g3=Jwf%L*-L=JY%5w+L9GP$%6kGjVHK16NdV&amr6d54!z9a<VNJ`LB24~$mktHCev*D=#h;}0tZu3lUT<5yxaehMUP!Up=t}jl6-MwZ3$lmZ>PxgJa9mKAEq8}ppXx-Aw<CsD>jz#5@at;7V*obY8I$fBhb6gC8hlN=VU9tY)Q^%sO2P-ihdx*IV#IjRM4e=syQlSf^5!IQ71|esj;r1GUz+*A6F{E5;LjQ||cn|%6L8V*=c&iz!yzB!%S<*N$sCawX`>Ys0V!0`1HMD>;eMQy`6}4~{&b+kdlQNAthRV-Htr8VA5f)s)t_n<faD3A$(^VeW|6&)^!R_m1@y0cY<gQ&dAcZ3UXe`p%j0NlXNeskW1E@I_#&MWX%lg-traH!fNK2rQGHidvNMiC(Q;j=t|GsnUMzvxvgqOC)z16-xi5YWbnl4|FGb2CM{%>Yr;3B!EcywV90Y&6&4fq|!d{PF>Be!*s{j6`RP#x+6%w)UDl)YdrsY?(>?tAv8R=o|a-<-M#&k-YM?mQCN^u-)*;t6IBiZQcRx_23g7p<Q}dNLdOiB?ABF=DZ-)O1%KEwD;syGCkQ;yr^1Bd(Wo(W)&r_*(I{e7v1Q&gt)Wm*Q-p(P*K_EUUYh*I&*{{Ze={8hP}@#I5h*BVEagKH`N>5l<Y9jp#Khug!&Pgdz<<ZjU`$=t|A3xCOBfV1O=I$&bYiw60hbNZ)c8cv#iIFHHU97ys=*`6uRPcdB*!bK(D`J+G+HDXeW&r7MJJj4bC&AG7bWdrYwkkk3gQZQvWUL4yn#AXyOn#u61U4@65aJfPsSMx?Lm@@9kew4+f1xGp_I0w29z3^AmZ{M-a=fwGM>hPB3qA!x#O7?)Ho&wYZR4ee(^SV_NocgbS&Ks*w9Bp`L{*8*=Nt`sVV7FA5664&jJJd@^_M2iixWs_bGlFJEHPDD=z0kttSMCG_PC}rY4KbjR--7hW)>q6%pPKkR2ui4p6#?xy#sS-ZIqZ|Q`cRG&GvDm`7awX#|(O-gHdL((nTMc!GLY%*j5Sz6@)|RLbO=Tf2laW>>G1W^0Fd{NzcTK`X<7Hv?rj>1BjF$?Ep#ALAM9VG)Svlx+a2m|RTB98_hUDhO->aNHz=@&3YJc-sm5pyB@BA^M2PzcpCp7GSdkx^z=LH9IQSa$%HCButq^<M4A6?)y@<jh!LLM#j+gd40X%VDsPt(9DVh4yQ7#NA(NI0O>CyT6Vf~qd64zX}ybc10MesqaAoo{G=6h*7v=`^B}J_UOBwIIDBv9cFVc4H_bkr9|R+w&X5Sq&hA{9h_GO}x{r4J)R$g4wD2WYW=pUWY7S$FF1cb8~qROQ<G;P7#tM#_}?e)dv^@b*EXkOK2)N+F_Zp`)$mNJdcSzu(isxL=s9*G4?zK=PfrVXCgulfu-_rvAm|hUW*Hm^TmEI0>CHW$v!1AD2mo=D5{_XMRO94ayNk$hxAyP!}nd#&rL)nL_9({z*x7;9bQg^sO%`t3v=#Mgb$RBe@$m<Tij1OzfS0#HYu|)5WMC(y_M>J>=tIxMgdAt21E5NdXCLr6%`1XKYrM$V^s#-tYW_D|MUWZ>m#FFQZfLL+oa(xKG-BX6IWZ=i{va;201ugp5DRu&?nH^l`;aVN-yAB%o(-aL``wLWb41zNl!x!kY@!sk6<^5QH@6(+}TKKN{X{;nC}t^<(&0&Y};kP(h*Y^h%?lHNibz>uE%$aU+u8(Uo6AN)qEp|#ff48>gTr900wXeb=Y6qtFo;)4k>tb2}a9vEzY4!%#1_&SS5X&{U9nEgY`pj9V3LtP}R|wQyBF7($spA=$H@|0-wK7|Lc<s$#<h)L~`OEYTXwaOj>N$$<g{$-ye1wbJI#5bZ&{=C@iG8@ccbcVXKMmSY*m4#Z{*d#G5#IxJ>`V5gY(m>(QbI^5*BnBQoI)R{{(=67sqj)c$1XardZyMhs4XSl4CHBs05{G>x1*%U6@_Cz5Bo4h<-i9@bS0s8EJmo-D$max(-XAx$Yx+CY_hk#KI;$e~g%Za7`Kmf%Y}U$v+8Ab054;^L<3Dw%I(Bxgq*-_D|?#So(%UlJ%qmRe=yPE?3G7x4G=rU#vVja;cg_ja!foSKLnXv7!Xqw8cMr3^M_n?u%+$;2yQAU#A`FeZwu`Bs}r%L+7NBzK>pf<t`xBM9+Gp3PLGK0?);jDS<=(u4Ln^RH?r+9`*Tfs)CO(fH&)zE3k9@Uy;bjuZIS{Q*IBW$guXd;*DZx8hFoEkk2GdTQZeEH>UDumvzp_Qffz#(&F|0fVbEWb<#_&V!0;Z9iXB&co54RvXe&%O<YW=QetLt_bQ2uBW*4+%FjoNCug?q;}^&L-8w7aduk6Z0F-Kqdb8^XMTQ?@bH8i`KBJ>@H1#Z-tsH*YEGxu5IJVE$z_VitN5-i;J&4uCuMbxx*Hm!9}YW$4x2cp4<x98Gs*v0u{8o!8N)g{;YrMXmP&dKA`Tsdi*%|A^~EA3BXfVf!D0)erqG1QOJD?IM(h>DY!cpV2Z`9K9_Cr792U9kEkl|jdN97k35Y{n$<1`M0thSl;}L`utqleua*P_-6DPX~Rn;?n-?);uBC={2brU2s(O~w7Fglnjn^bju#;;-o3}AEvmxj^L&nAM7Ec48@W`SOj5CWi~d1#uMv1=6SLhceuPVQM>nQDK}g3iE9grx`>QQ}fptWZpMSWvZ?vVr(F;-}xYzgCUSj{^hz?z*ebnkF<!iXKG8H424dMO1C~4XFqe2q_kl4LDk8S4EW=`k`1@_v7>UG~mTvG;`-YE#nTbHKx7Vi3_n=ZUkV&Y%{3R!KXwh6+Eg#9y}BhXqsHp$dkkrcGm~{i~mKCU3s&2w*Sp}2n`qN{0D`q?Sh4C5v5%rQH;mldqg+<^JYBZapN4!F~rUH^-3+(G{Mu`AU?RpE?CCOs#ViVFQu^kj3@maa7ETn(SWQn_%~f6Es5Y2%ZFHe0IC?@LijS;X-@f?6>-{Y8Mx`>;%Am5s@#zt_b+S-KD3bCWsh961<<zvkTQDv=@pWpP;b7eP4C%n%BuQ}EYOE`i|}QGN#eci{rd<9h$hG2QgWWkrg)q1wbfscolEEjS4c3S1R1qX(B9wEK`1BgZ86rBedh;`JDu2v-e@%=lBoR+tM+-6AJdn(biRGo`JAb%oPJ~<qq!^$9l!XaI=u5|#s5~mokY4iP~|~;sd!1YEyTVl0vkahcH2)HnWTEOEuoC;;D(x9R?*hFnEiipIr2|Jw+eg!1|88B-P?=u@IP*!UjRwZXOlYe@qwFks7@PS2g&MbbmzxJB?^4(?Ww0|v{?`0pL8^*#jsC~ywu_HM6ol~29F6C%nKEZk*2%=#6wr=v8xW!zcPKC5HTe@$kfHTMiDp3HusK)U-iCf9&yVNV-FeLa6lD}3iveA<9lFD#P+`^eiMgQVQTJR7&WJsJ1uq&qLIMm6PC07WAEe##XvT$z>mfj1fGiK5g(uaK0!Qk!}I+&`*#fE$6m{zW+UM%NdiXdE9>8Ma;J4}<LaGUG&HTm#-w63DDtFsNGm&00%O3<7fTb`Hz_k7hf@6{E)IEA^DRS*!@FS|sRAqL*fT^S{}w8I<PiD~4X#Lcr%3kuU8rQq+hRh3+Ha7Hc9*kMIYb5>m&mW?<|APo@#e2jOyl2q`4-zmkN%dK)q`10RwVvH-BH>=n6Ft`QGl5^<D!OiG)PGf*z^8fNQ}_?-&r3}qO-nVP$a^&Fw(^WRJ)N8bQ>Eo(t{&yH8Mbpdc=+wXoPR?6g~}UDWc!gz)U>27rgmJTu>XmDFx^t9*_XxkRdh)G0o~TQm%sVVNy>CXlNGypC;jEgVsnQgz1o)a|IR>A+Ty|W!;)gEcS~MlxnuIPsAdilzdAMun0+p7?{?`j)RxKe!Lyu+xE-^0cE_+(+&sMnXNR;AZM>~d!BKUjLg6yMbca#NwKs_i8BG~B)AeX>AmvI7e|GFD5k;ObQ?p!cl1O`56U4)A-)x|79vhJC)0(}54ky${Q63<k<H1E-<O2sW{gyG@($tO6myg({CH}<V*bU%4K~b4G)6Jhw7~*4PCC1W>9p;+nE)A`8W!Wjk^c=oy!9F3t6t~ydVr<Tmw_&hm|!2siOn5fzRK=1pt#POgorn8;CZkfs<)AQE`@TkFX!M>UePf**SjL8r!ojT1^(GY&-1cIG!QAYGx6s^tekTwz)4{b-qj(r9T!kChFGk^wkVE*ntusAb0x)R-7D48qf#OyueoZ-QTvHayevjR6s2-D!7dILX0bxJpVD~NIJr2fz+$SDft$yeNF0ntSYggz^z5jgtX}lgUIQFYu;c`Ruc^kvh(CQ$3{(7(1you#8b1EwTLBu;kk?wB#%!`g4K_L%p=tzpfc}^0lRw?y0sJZ9Tsc!|2w-YvQlCV#bcFvkq|D^Oa4J@>cwv=!S%>OYKXzoppvw}njwLq@CD0<{-?>K?#W?Pi;++2?%BN?V)IgT>C2)6(08II?q}ZS^1lE4#4740^gi%ZZlNd(#E$zjQ#UX6CeY})|)TA&}pEi8bO16BhA!Un_aw`!-mf<g!{8$i#YWZVmN16rV#X%Q=xO_)IsZB;ZQ?V{T3PfFve=G^6z_3$BX}gk%(q@=|dtt5$y<;0qHwz?fhB182!AsU?_yKB_(E}D`q8DEUQH}wD&~D5JQ9Gv23~gGjwJq@84>iwjl8aSj!1)%{S|WSb^V7voQN$x<je;fnZzp=qErB=MXx%J$&_rpkEJ$re?M-3MhQOF$%YMKA>_GJ=sp+EHpl{Z8YbY^lN0bB%r7*js;swz};zOgB=3*0f+7!{{1fh?OM}_i>B}`kU1k_^~)<%9NXyZ&VvR0ZV0^Ek1pX5WVG5g5}8MAGLcgf*xZV;RzPJ#QwQ?$DnHo%E7R&WUyk}<3opDc4<y$V+Lsocm4ttJy9X&>9RjtUN5#X|&G(<)*sFD`SbVE8pDvT0e|k_@PbJMqX86{BaH8SS|lP_+5={=1H)l>VPH(MHkb<F_Xv?gvePX5!L}W2$e4Gl@7x2CT~*6BF`Cc<n<3q9H#IIU8rFs8=p9LYf>VQWCyf`XR$C0$o`|2bq_amd1IgdqslO$JA;aRfsV(hfj?NR>_DM@yx=a6(DDik2sh?9qyQ^2C`-yuS$Q=71`&$A-k_a<cS3pw|rhY8peEvGkgbWb~J`Y!DebBox{%JN!>Az&}}!Uf&Sk9Ld_E~S;FGZr$O<ijBD1-`!btb`AK3w%P_YQYH><A8USn*@#yF&NXn=#EE5Uj^b(PKA32~P?HDJvT>`oXTo$DDmp>B>tawq1y9<htaa$3oj^qd^NV&g>2NFp+RKU;3S_>I54%e5(JrC6rC)_0~Z=op$xx8QFA+hBh%#>e!lrql_q~3DQC<P%cn}LhNH9I^9n&uwNY`gL3q^UX%B9C`7)42cf&X|D-v{?k)-^~qv-lcf6U{Sp3J4Lm2!ixe<(}NM1jD!A~zL7&wjzS5~m`C#W-zd?ydV5w~O2ia~yc-`nYfcc^8V+G#K;1w=txUJL&Bmaqn>=(p3rg!UiwIW;eqgdR_>`EeqA4_s_9omcx|^>c0qH{gELd?a!`7C<hwcJ5;3iYAN!9ucEo$dpqM!z&x3Ki6EZrm3q8%CYH8oE|Kt{WRhl&SHNd>1rgnST>EFvH%I`D<$4&=*v*|FMKb~@FN>HlV3fWyA*PgZ%eCsDM`7i`Vpg}he0{}rt;E1q7FozqSu{5z+VP#B<o4*MhNi%R^4M)%SrHy;z4CXmk`pIyB?eG#hKOnWI|!FITk{IO2j;tLxBng1d!lDkYruAkNq|3&CY8atprfM9uT_fTExnnLnX4*|op;9neGT&^9YdYg-7PYl|_2{PR(Fa#(3tXaWLFiy<YK6hE0qWjpEbv5ZT)y}px0N~$7x@GZLQ}N77E3o5I<j6o*t8GAJL2knL$#K~yma8!VKU?xGaNON(z%iOLy#%y>&ZT~$c=r$nC)<1Ce-awW!$FitRx|XFmwNPP;3goom%*Vp0zNQXV3E=E)O)Esuo<4;aG@vaX4GbrXr@D3oAl&s(4!(1);r7M8EKB_T&0bH$)yI_7}ibnAuxWN>#7#QeNw|<zPO5`K;N%4Bn67199uS^Pga0%s-k&DITB4fy|0Xye2vTVMmI=dNrEIQ2D@9Kfy$L$-?U9uoDH?l;TXDnOc1`NAW41r7k8)<fN*|_c1tW9Kd7`4Wbn)Igo#R~eB(%LEIQ9haVGxV9mJy^Auw5-F!hFjPad0{uOZBnKu;qKUd)Y2;#giL!pQiqI7_M;lv*%oWG#w88h~m@GhtsFI1es@UJPS_s6f#_vW;|(k8m(yGp}H2rke#4EZYkvIcZ6c01;=h0Qip5tm+ly5GjDuq@m%o?>k+(rUCt?d#eH14z&*ZG8#RaVI@Q&NQY>LY|OM)32R5$ay+P&GrUldD@pcc16SkT@Db;CAv1=WrroiwzymSefHoNDI`=~zTEZvXFav<25Ac<?c?<@_CkKHWN<N8^%~_F8y77<*GvP9CL?so4U2NVBi$yKA8L;joEk&94|0BFw$|ZzEkmeVY7|>Zu@l$&3yU0xjABn&$(~p3jFW3o9;H2dKn#J_=QvHP{CdJr8pv0!~*~)CMBKsQ&RGel1tD^4n(YeT>!EPt1i!#p1c9Cm2ThSSc+MyanEQP5Md7%W@j=bvk16SFM!kHNE9{v>bZ~~9Y;p*3iZswY-`G>e%xU{A)85sQ)gfg>MFzlK<9dusQ`RFw%>f8E6e@iIfbqDS08%Q<EW!4!u_fD>HWSVCpf@d*$MZER8FO>pJX5^RqAoyR#hp|+8Kqu!eCV|Q+C3O{cFSlbgM8>L7atT~$Pk8&Gv_kia9N6nRZ$w6*YVD6@&mn<(eDDsk*%~+iUh*7&!i<FPnu779HuQ$cF7K_mnqQ#}wK2|s+E&wrIHQ4%QGGmt2W8Q4iR@~w$<xwNZ-Tj@|L0s08%)2ic~YrQ(rId&7BHgdRrbjUzfA5Ia*F2hAIU^GgO|>WH?Jn+8e-)j3eU}90+yKQ5;BE3QY2Eq8LCfIj#RKNXDD8;h$m`2(l2Rg5=WctU|VI&x5-~QMsT|OlIIs1_sjil2^YIJZs=ucHq<bK-E$Lr#P;hmg+<2dv&s~P$R)ZL*%mw&>RoGVuT{wfo{XRE67cFc*RmHM3RAg9K0iSTx$fY}+jMoopZ@-@5e1BJB2N%5bUo0A72F9?YYI+;PX4XD3P)@RF)WN%?sXS1yFVuNwHF>Zw6pjc$v4Ql`I%}rmw!ChiQCUbd?>kksED-eX4wl@ee);>2uLd@-CngNaji`!;2hRmr`@#<Yk%Q2e8;9)Q6eFdKRw%OL9`vQq1g4WY=WO%z-#CIVV5_Ah#@r2r9RUsEO(Oqt$CvRN&}=hXX6tR&RlEdp5!&n0R`lpTw;%DxH@d6v>VTVDMSd`Gj{~>`g@ISR8J7TT-W+moB~j?UncT3fA=(-+-@>l0;+P0Q4|O~hHqQ6OI_+3iMoqTVs7*Jnf8M@hxirLbT?x(ftE`b&qN(t2Z#Jntj(T&N|d1((?m+jhvwOs+>pKZP(&_LLKQZBT28x=-Yt%t<ZzmL)}>RWrOF3s=mgh1cZfxOGkT>GYcNgD(YL^NlMESnsa3OaC^8qlNX~HO2vQ?>{mTLzs`RBe;q)PxiD^mY_DOZoLvGgo_U;*_nTl<I3g*FuF$#l=yz`NC!X5Vk)0>iopxow>!pXG8x1oI$Y_T%D>>x~P#<kG|!D=Sx;*4+ct%XW0T!CFEL8_5z16*XYIe4?bG`Vf0B5s7-S6BQ|EMoYgyt<SaYh;l9nBvtovW_pRd@LO_+KE*276U}1lFK-R+;bUle&B}7gcygNE{rzYS`&|KFwxoZa1$uPEt2FAWwI?%o(2>2aAH%=dP9;fK>hesd?-;IK)}13HCUTeBlIHvMsEqBt>tC<u-_WlL>`KUlwNV%a>}>0#37=895Q8`i6SAN{m&BSbv`vdL%xIL5Thg@?cfO9Y#mDt#MW{#9@8}*;)Cv6Ai~5Xg5SpWM6jJw`NY8XHaWyrFjUli@=zcP!$9f)>x$=ieqmwjfoAj1=lfT_gj#9(U{sUa3?i!uSF<K&8gMJwTY1sjzR`R)fc<sOd<R3Pf$n+%QJ%AY*hC{%0RG&~63eg2OgHpy`#z;YzudMF;4fA!x$JVRg4-(kI`CytFMIDiH5sn9j5JtDi2xy0oa`Q%ixb~Ukr5roo35kUgdIoJ-86Yap-jUCM;I>HU^q9U#G{4{-4p&%%0?owu5bH>@$g;I%d8B+DldR(VffiIBD%O!hRC|>8rM6;d2KEm-3{^9KFb7UVS!WdCw^)651~tm3_d!h>ypIv)zBMTQ-E^S`fl$_f~*?!0}|uIu_uZ=BXK=zg7o}dwQU{0#*|l<FCPstWdC6~;Z8qrFZ8`__N=3gPtO)RS&hj6Uw2PJ=mDfNTX!&KT;s0k>(BvFHj7~>=SrLJm=W>pM5+uW#K7^GM4S(9iq)L(imIb?)FEnlvB^h1CeNQeA#1&pcTN6(kUd-r7{t~^^tc-qFA$n@5iG@6aZmCz<M(b8E-AFWJ~5+-U_f}o>9K`ei#&K%%wsEw_ixYtRP$m6papV#YxPfcng~hyxd)4eDkaSeEHm>W)#h&@!qB4>6y2I}TEF65&A+lyGczcDb+m}Ax}s4D7}K4Luzme;-8j}AK!r|K60Wy17qd6_?I0m?61hcXwcRC4Vmvcinpt@8TnRe}8bvJWCY*vZn8U02xG`Lm{-`sE)-@<_)RR)n!?}z+5C62s(&S{GN!f`_=A1TaVwbavNMZ;Zm|64P_Gk042$5l;UXFCQc6`7-bB^lw_0iD*6S)VD%v_lw465XD?if*HobigGo+8s55}F4elrl0d(AVw997D$Wk>NV?PzxEB{dEi28wNi+UfB%O#D>!u?cWukN~zO}k?tl?#}2G`vN}ndJorHjSdZ1POb5PPxaI#K7}3E}q%;JBhHx;*$LDW?2SbsD?q47%@(M*_sv3-Z!32_uTMUvUmGos1_e-Egd9ZCL?A*`R4QwSy+a!WWia4PqPJq8l>I7QCY90qzN%w{8T&W@~z#8yRQj_B3KL(N3$Qa4N`k#wL3vr)tOKI@|0VH;<!w6a+^8x#XtqiG{(N&5-awjRnQaG(<qk;SFB@p6)gLkEvg6=Z@sG{z|fSKc$6o$oS{q!J}00IB2M;()AvKRZ>nW37lFL4R)?mgbd@7UTtq!V|=uI3eosFbUOj#fastZzA7E@LE5cT)<f7DkJER1FUxQdWdR*p*N{=Rfp3APSyJo@X*S7!h)n(uRJbLMB&;<Vuz7roJw1&j4xgD{@I7jqf7lqh0qm_yq;fBt0muWvfM4#cUL0c5Qj)dL5DHdHj8ZdGC7cAC@Vdxl2i6cAA=y+)iMHcmsRFT;Rl!21+oJ!3W<$(NFO&({2{THpp@jUHj}Ld>oXH9kV%qv15z0ZBVe@Oq9;G?R#yt@{Ww}wU_*^Ys3Ojw$V`m%bR1{Ul0ZF*7UnO;}@W<12W^y;n9*|>eEA7Dtw7p9Z2YKPVIfxg^dQ5Hv80ZgDhPYHIW-+Ahd+^{cYU=;F16k68sjS1vD>omt4=gJw20-Cu+YaO8W-0j8$^pkbx>F?2cN4bu<}$;lW}}8t^GMZ8x|h+CKYPfIUsxHA7(qQ4QA^7ih_S*vb<^kD<B5Y{r=o5W&08o47%Q)<L?;j4F=0*#0o~8KGx>{p*i7)*^L65!qrqRjKuz`jWpdZ(lVPIChl+C(I~4<`BrUzI%XBN5lX-C`y9q4c0eFwnHWhissGJLGI(f|EOT+b^ySBxbSk4W?IXj$ruP1z=(1DOM4{xW;pX%ZqXrGR%jsY8L$<YM68F{bv+G|6B)tX;UPBnNYn@w+A-}x$d($=ExtjK{SFd3|LMS9gihYXafl+dH?c>hZ({p_6Dv4-IYHmYI7na-n+RM(u!$xbGS(vv-EM>oA|nDqvZtmXHhDki1k7&nMIxybMt()25+VQ;5uEGYiq1&U4bRjiJm^Alj`JsNcL-G>XG%$CnNoP06w}8<iiInBE6hNWiaT;MV+QDQ#QH(_M^wBha_<~*Q0+NG17K0tmAEWo9i03_$1yOWrY6Sryw%2zjKBf%2q?GW1bgskrfy|o3Ldin?8alin;0@8JC-01JBZ+?G&8ueG9;q~Ah!;b+MB0iObA)8rO9ZbHFr0B&2YbHu)I!OnXIXLAY#y(p%Lmr_gg>`3i$5=Ti*g%!a`+M`Skt+x;V4gj-Otq--;hcCBewj-6)7(he<m)*d(7lky$3M{kFB4Ndw~*?_?+8MLvr{)cr5vxJ)ZZKjQENc6y2beJhp<cMkL1dv#~ycR^U}+T*1tdvRBT1V}CLLV}c=gvQPeQ6?wpD*_?N_mV6Po0ECkZmjo?j>*|@W-q{lYYK)9<0v&(8~D@qU8(1A({&Pgvv=S9$h%wDJ9_PutD%OwirpNA-@pN>!tVV!SS=K?>gWiHrE@%e121+@mpwp2(y8@aBJQJ<3ZT+FQ|eKSdO7q(t2hN)g?6O~Btg(vXRfFP9!ioF=!(a)$TfSjts7sniU)l*!ID^64V|%6A?;$FW~y-AlT|O^d=85p?n4#ft!9t8A~m(B<kpBGw{5}WHaZa<<O?^y$1vLURF_b_C9y!oQ%QG<#EX)G-bXSEdfT?sQw}JD&rME5x-&Skh9ua$kBUeaDxR=573uc>Q9Rm=VcbmVwrD`BzD=*i!7sN)$Y#dN^TwYhq*zNdeN@fGq%5U(za(&6L=9tLBIc;l#I=L@_1FKWt>Bn(v9SJBsi<3>fc;bnf(E!rL$4Y(HDWJ@egY&LB>>uy5$ZD5z@ZKQ=xUge-DB^tepskr?92!XKO^UKd^UjPaMRt8nS4D-+SD%1g{u+)d)L*Bf&SqBLw^W~8$DkM4WcSf%<FNw6^|bJ%rpXIk^LX=);cA<nfomo^fV^wyib_jb<LjVUEHpNXYtEyd`QtkK_c3jfqPu3kqsC4nC~%UUemnI^A)tM%HS0<V(GsciBh^0ICdI@qSxq02Vr1Uqx{6V#_(;If=*=b;a<^T?tHlvX7bxHe|8KTHrhnWkN8N4amlR8!&Z$7ca~5`$d8ZV{${IVE4h4<G!|{g$v|Z*P%GLn=0m6I?IFY;pG)`P$|2o%6jykynJcD&3qGCv4XdQ**a7-1&rhen<$*=vAGTxFKR2gq(O|=_zn0M@FvdVnx96~@M<s-#V0Aq;CnCD~!}3}a>XLgxk;Iw5Aghu+`*k#K=m~s2aEwL;hdCpYT7o0UaIX0cB(-do7LO*EpL!SZ4~W{)G$L2{0et4Hrui)XF~V>hJnJ7Ie>*U_<9@+(56)9|v=w8eNBGOZB@D71GqT5Qoxp6!E|lqgX-34!kpeSuu*)cWUS)3Yv?~a~*S{RT-6CIcHNPEgMkZ{?IcXytT*7)PXz~-b7VxZAKBAPm6cgSiK2m)PE2z+dth=BZ^=t5B?JRs28LDzjMl<~GC<Qvir5s_Rqdr_bVl=s2T-!fnh7x5kqM|(SpfrpKFFq9>FH<#Lftwu69KR9cxYrgyIo<ftJ=0kpG3yj1)}U3-4z*yJEQ|tx!{X*c@Jnit=YJNlPxx)_T*Fn8svLF@-&wIyK*1D4pYfCQ%3+U%;6md~M(MkMA2G+Q!S1O$E6P0aow7?F@{8L(Su%FHWPgp<atyk4^H^RS4K>jnKe|U#+6VxS$-{H8_(wjSwXZdEHE?(h&!^cTXM$+gc@^6|l)2Fb_PYF>FUT6CS}t^v^-HzDU5t?di4}4npe3y0dPnH&LgFQKnL$?LeAS_wkr+Y{0q|EJy6}a7wtF32lh!H4EU{I}#N&<QR31tN?4+D4>6csykm--qCjWBgGG?uTrk@6^hWjYBBe<W2AF)m`mhUk6IuAgiSy6`>5G0I-N5{E@IxlG$YR)t@t~$BN^qlBp9(|;Y*gzaaJe~zAPusGg+|skKdMC1sMvIwyBH{;w98UU#*Dhbp6mXq@umY65$({RUhZADNRLU4n0o5pDmDm~2xuBuBMmXUUkc6C1rjCYk*wzky<w+w^X%|rLls0W30|sY7+K<pcTK&}{LbNgq>rHQkJ||LWL*^TQ|I+UN1-i^E1|;pEF&>Z~q|7aWT62;puVT)-F_C3_J6(^;y}8O2c}Lnc`kJj^o+&Y?eknQ?KXouhiyEB#3=xIEa(_1o-L#F!UtS0mp|e8#qRma6*oSZn#eN<}2GcD@jD;`!k!&+4WY)&@q$-A6y}fKOC`G+boi+Bcd3K7M4q5wWA%<^S12w+tFduD>h<InA42rJPI(pmhr&F!_H%{A359gwsQN(d;193mFx5i8e25UKb_|BC51>7NnL#+%fU7yM^p~~lsA>K$g5?19V$W{TWMazWhxWyIct5nSr!iM#t?TNBt)-U?{0IFCvuwRr~rWp~vmD_UP07LEgDqgapNcf}c7Jg)PxLErQPf7HiO%7Ed8P=|*F5ogEV5Pvkx>McbC#h&AZHrBKy+5!EqY?!&oiW6!i~YQ2N==U;rMYg7(x=@+gUI1o!ZQV62}JwYhwknplpfTuo4s|^`Q$5MZLTnQI}nKySmhSgWkD|OqyuEPHmHn??WVlHX=B~d`YY_yVG0Yn=Pyq_Ck<K$%tzkx4{O+ukOu(wh!g-3v~JMKsOwOHTB&){`{LjpL{tSJCDy<HJ48q33g?jg#^5`0I@l_<`prXO;W)w>AMxB>6ng=Paq@zsdq_0me*em%J0c@txOn47-uItVXRH@PiA+%fcaNpkN&v3i6t=}Rx^r5xdn(HZp`5UZ&isp#zkyC}VYbngxsT%AekB^Jd$mWmq!ZoJDzhf-hs!z`PXVXh$qjjxS*OXo)E`G*rp#&DprXDrtOuRcK0BIPJ8^q1lvfhyu67_!@#%v{32e((-q;S^p7HYNG`70iFD;Ypjq}!fP<v2x_cpKu;RTAe@<mC2-ClFw@J<&?hgN2%p`r`}+k+RFrkmK4e*rSld~i#TG1}{b$0tIarct$ve;TQir&}X3IqqY~;1&jclY955uiDK|8>Yumn6fCHaX+r5y$ykJ;{panz+wlXg8At?2jrek107DKb7(<iO8kZtQhMm+`)<~#vCy<hXZkpqfd7hAb(aSwh_}cpUldOv@jVg?BZMA$%_a7iSN=>3tQZPNZZ4geS-LD@;I*ugv<ryR#jI>e)b(Q0{HME5Q6B3q^@%b@RM;3*#ORB<nTl4l%6cpc4<xQ>2G70<N+A(lZ-WV)mF{k#3@2Ih2&_-1=lCo-o2RbvWCdNT&}^G6L^>ld+sIx{GLRVO?$YGUUE}ME_1Yd=W_pP?^GDKZg4tO3MXyzc&>JEMBp`m}OsA!RS?LY0W0pe&emlsTjkXyUf}MF+&=jFYDCZv4WNt-B#{CxykamwaEL!1O6bv~cM)6#|<DrdFh^lqyXNEV_ICd%J8f@fnkAia3a_3wl8n7+#97LJ8R<I14s6GNg1FpmzMk8{pp~^$4G$%-+oyX?X@j{nlFE&CCo`>4-fD1Ah1XF6LRufWLIC6F*Qk&9dR`m1&jPecj+{}0REE&)jGA$2mj7R!GCCZ_ah%e<zv{!>sp?<7{x;n{fIgKl!TNyqL%>=>Pm%9JFC(YOoX0%4A{_O+1H&!ltrl?Byc!BS3;^2k~sUSJTK-yyk$C<Hcj>wK?zRHsaR13LXJOO<$@+N@%QmhW{kZSg<g9KJ$=@*`Y$#}CFkC4)x8;$Is4wa9aSBZ+SI4r-)v|Kgfa*$e)bB+4|3#tzt7Rfi;rAhIHtLw@3kUjpHh#@ab#1ReVWxP&!u^YnSS!d>Jx3!Mf%|WGf&FS#aos~~zX0W{~-=i}%;)dhk2P-)sR`6BQQ##U95->g4?I11$@}iG(r57OQzf22i<H<BaxYXQD!=}P!F7{?%WP*xC6ha1^;v+XZiT?0P=3ZB6i%FJp>^Ou&qraU^@a0-e@RWE_J+q=4lN}I?v<BvAd~n`afJlgO)}vw(+|aN-N%gTU&*qG)Y``z!Z2}3YJQ&R)b~(%gZTc{1+;nx(u%+Zhc4cNXgLsJ-qfBIzsZY4bY62w_7N2&P;i%@T>`iY{;}2C1zzBX%q=V+?ou^Do;lUxAR4+|<ZbOSq+cCU8LUj$d#B2(Uzu}A_R+1YWHdSMvG<knT*dt4$G*M&5d>gFY$zI)|%!vDt_E%STQl4%>j>wl7<tLbt>e7txC9NMs0siofpDJsEmuz}en|%Fikno3_5bZ*SZ)EWrg7s$qeR_(NjC=5?G$sI!v#hBbTXQr1Gie$^s7~OBHACo&%rh!bHmZrg!{v2HIIS)Ic7*MA6q@*$@90}tazmcuE&_AAh5Gm4pBr`-sncKW#5n2{)^jIpG|#&=_=_=W0{$PSj!0}GNJ(*^tLoc@K0RzNR~9Ggp!j$#0FJ;xjKsn&pjGtvB%?Kah{$sPX2Uv9l#v00HPX`=Bg&Umz{lv6^r%uNl$CDNQPJnsLt$|#9|l?AcJg7g49=Me<kV)Hx|%``!kzQkk7aB;4p;^h4pidBKR?_rz6?PEfj9SXc=6}ukh2#1@m8Rc<s<1{S;nwlA_`(85kNTjZLVXe==N{&lpbnhKtb<_E^;58EMUSA$<~EZ)B%N_Y4n5c2#w@elwggHVp;uj*5a2~jl96b{dTOV!m~UdrGzT-nYBtRa^vqCDDOiHr$;Co8CjD-yPi$%@Gu!6PWISgzyTRFn?$7%dmDV|`f7|P;_5%QWny?HYol>}M&aAi38Jx8tWCF8&Y!#7NKrG7ZlJez+GLkU!W<xTMt&^|^uuE&rVd2S^Z8<`eltYRUID2GwWdc;h5eM-u}wi~g5SQ=coPtxqMCKNi3bF%TT}Dof?<WYD?#1*AT#|EfN+h;|ArO50Tds}tP!7av?$&=n9ttIf#0Y`Y9>d!sJP7vdvcp&T3rj~J87xJbR#FG)d<}11@-E_m*YebVy@|~#YZaZcuKG{#IzyrP-V^y;Swa&5!f;`YouZ6?kvx;{O-`%%%K!ZrHeF$d6BiaAeB|_S??wFF>Im#(a5Q)pg#<<U{<_ENja0{YI_k?kA+3!paa42bbb@61C(akrL_1gj(ohs#bJ<Uh-7oSAl*}(V~<3QmP3DH9i?`Y$1^v=4})a#sVSO&lr0T3wE;SaXc$01Ynu+kFbuPiI=R~TYM1d9H2Uj*w2sx{<G;;_M$s~Zevw!NLlG;5LCqeWVMr;ZOfsb;awoZinViVOu;u220e}Hx0U9uJ)M1vQb5HW}+W(J49_f=oT90`m8X6L&t7I7Y2H|6>sdprz&5}37nv)OoOG-XVo%KZ@srgc5=#H#mvq_{pS=2y3mPAkDXdQlBM5X4oISBQLvp5&iHe@PV3_XYjFnBmj>|E;KKXeH}p^Bq}L7$5X3>@fnn1cm}2(e>J6sAuGba;k7j|_MCK-{78d2FZC=`_ZGuZBR_Xn^KVri#ymstiY!IW{;lA}+9u49Ma)Amu<AFlbw4oqiqA{Djq#dt?#xoLbV-*xGwC64%Y|v2T+*oId7}q!z@{pJ--ZyO)|cfN4(#>U`5?{hU!K#j0|gi|FuKHARm#YmW?qhk(~=7bbS%J2IAh9-1B;&n0Vq`*2O08NYIz>~Cb$0|uJfZu8EC>+*mI913)NN5_7o3Ib^h*%ZLP_$7Vt6{7|DC;G}6_26*v5GqhErkPP00aPP-z&u3ZVjnOYmSbbvgO3C%2;k3PsCY<sEm(e%r1e<*w*73_HWSLWUXO@~s-IZ@S;+dst5(}&0acS_5z+&ixb4SNvA++PpQuJONs6eXHnRVbNQyCuFd^Z=tmXmp+TDYZMZLg<ZU+Y=w!Cyq;wfsk{5D!Mv-HisAd9Gm#zQ;2Y$Y>zK1)hqp5h^rnW~r%K%7I;Z3U&pbx4G$%)|r}2H4;N3;<XFAPFE1G#KCk40B2fsST>qT1%C0^NYMD^Oj5Zgd$=00VUlJskKp!2-YSX5g8kne^4}*-{1HMXO%;dN*+)92^-FLNWip9Ye52nM>}92x*Ck_d@}#hbpAV>f6mI#$dD5hI-2cdcJp|^d<XNK<**0LtM*a~T11p3)t&>rf3sF2+Po!?O+3o&2TC4Evc7nC#!I3WUdm9CY4Y}7t<gvr?QAKDmhD_~J2!03-!b+R8r^CmT@=a!mn!!iHAkYWwK>sX1Sp&myrOHD()H~1rt{Ze*&LT-e9HY9%-@mmn!DF}x`ff2oj14kcK;gcJ2WP<B(rj{$lllQ0bGvin5*mcUdu<Bk)tpR8(@hOv4c>KQXU^Ow_KXpc9acrW8F2a)~k`pb{8Cu0;PP=LgDDK;{G5sZxGIkrCrL$t3a3yE0l_p8yxcjEmK}98<Q%OviCLfh@&8j9xc|H$w{Hi%4JG;fi60KaBijz6C0-GNDEJfpf@4w5ppkNQu<E+?CyN6H2)ZM?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+0v8zx_f84_F~5e-LC6>EK*2>2NDp7KyIfyMPAt1^o<*v9Xr_D{3)b#^ap)gHaBE#N?BozC2I+TJ)+VVhUPixxuuyhO+v6QM51<vlnYy$28yY|L_46Qep@4CQz*?TO;u{O`bO2lwt^m$Dt&i4eX+tnByB%w9HA=6#?nROiITWW?rcgM)xP>^<;dniCIRj1stT_UBC7Qsvt&-1Vu@rwl6YlF{eDLae<6Z8NS$mAPA;%#08#=zfC&=7R-lk>EE{y&WMc{$SnwReflCRRw3kHm+m$k8&}m(JCK4poUOn*8_V3wvV-GadJaodh)i7~+{BZJBqyE4(5Nnj3YuMoQP|jyxGHX?jR%g_bEKv##LI|*#yoSjcw3F10Bw1mzWD{BP=z5-Ge>IZo+f=}MHci6!IQC)kV^8IaPc6|=9=PVoF1+&K@>bh12Yp6ee#_o6o-^KKt}%-(I@poBdCRx(SWb#%;o3E~9JF8;S#wJfK^glso3p#0o2=Z@+xJ1YTr8G`P+hkplFy2K@)G??N>eHn`QVJ~b!%6oe2|@Mr9ye&jM@36VKYOzDTts0*eDkS44@PMLE1%boy2o4yOWT0qPd`R_9APH6iciygSHb%cXnQjh;yBeTJOz@<BrWIo36K4zQ`OiGkcL?WX+7*S##ENvZG{K!Ql8tRHXYc+)oXgd9&F8lZ2=QczHgX0CO+^7#t{*Nn{dvI84JZj}OG*2^EUZB*aKH9#-)n1BnI37%31C02u)Q5CFX!Nrs7NcN7VHW&UDry+`ZY5$v+yIdv1yr9RO5T8KOzPUa*@Rq~HdK)O~8fXq_fUKOkS!bP_U=9Ip$$cgGov^QWA$Hc68xT%heynz$>SG1DlHYWrv%w{M!qQ<Kk)R0`>Xn@zz6V`I4p9l5PhgnI1Y>E<Yh1DIRk98GxP4nrTKXJSD_~T5MlM@zN<Z$E;0Pn;0c+{UcfPpAN9GK+-U)>l9XV^|Z&>y}bXahy%>=<#(?;uMlwy!L;<N0A^kAy^=`)=ktDQmG<IE?+>L@oj<hnaf9I55)tbzU^JOWK3u?SE1%Q-y#G*Qp?tmW}cY*GLjL%>;?qYbL|MWCD9y2oRvgky)d*VBI1bkvj&4#;zGi+_VePh+EmQ9trI+ea|g6g7hKsP{LTQYS~(bgpz72$e-)7&(^=7^%pvlW@enND93Xk2p(L4vImqQXmL}+8_cyjqSIhI{nDsGzXv>+=XZ9LN;Cn&gLzpHGoo?6&$w|O?zIyPH$cm627Hk+ZJ%Na(fqMc#PMTLC!RI#>a{<my_^I@F$+4ZqXCS=VW{@q;WOKge#`#EVzjuIXZm2K!h`rRUCGKCFlea15yaWjGaVEhS<fYWAl^-%`UIHa0#vX{31{l7m1hDg5iKZSI**)#ZZ8Hs(Yy;HMN1Ya9$*`=KRB%!eVoCh^~kJc8Wwk<9*L`((gM}?{R_XC)pqs>>?>2$ook0Ae%O==>%mjb+v|y;ka=eHBKspg#jd7;I&LbxtJq4rzPn&z9;6`-BZZ{>0Gf8MpCG%VI7mWy`}ZK>JcHwS^`1><se*5*n3toBcE0B0(9KmT2~sXLw5pJBEm~(Ai>HTS(~I)nkji`i%P@uw0Ao0$Y(>+WoVWPVP4O7JUYoYq$s-jE8OMg|veMtP6s!@Ng0`s^@<H$&rrmf*xp*v|g<7^BxSfF-7fer8@vpV6sS-KGG7YrQKkJ747|}DVGPNVVydINEeEuxx7n$L@ideZZNSrf>K-$R{v~dQlo=<lzK`Y~#dMC;58lUO*+dQOeSPIibu(98nW8IJpXff7Dt%#SX!K%*c`DBJaXBJLD3M({Rm^!AW|J9yffbNQ9bdvbwF!*Zj0pTGk2sJ$^6`Y>!3MtWrlK6-%>@e{K^3Z{6BX?2fsM>U+1PJ&k8X!^+Ikp}@n`VMdV2}YH5{)T}x{CP<R4>=Kpw2B++9b)DDrGvY*A;!OBoav$F#uq_X-{%@I1v4PJJXg_?9!>a9zbpih(JHLUcU=$lb~<H$P<hMPA;jl_%-|)-I!`}G|!-q>P<=Pk1}|9x;7H|Lqrnf^*k;hMN(&QUr09Ndg&+pvXX=?4Bw;{MxWl&iu@_3_Rur{hb~p%KnuY+dR+!k5}#y}&wc38@IWioIk^1aVf_Rc=3xf9O%Ajf<?MBwzj`UjO4;Z9B^DT^106KRKT=9y9Eb*Gy`*;2f8gf)i(On88OQ)G3FyeC4D-($QYcWJ(%DFW(BbWKhsA-5hlK}fQx2%hO)x;i!*<zCZID%8GHcTv^J9xhVlN4=x3USXWfUF;tqUr?*03GKJZzG6q1GZby@1<F+fmSrN4d5RJnYRN7G$=<`E1JbLhi+PJlJ5J;I~Oq6Ua88eFU3raI(5?uZ%Ehl=!irNVZMVNQ?!KHMUz^VGK-yJFpWN0t#3*@-$ThaO9rq=>yvSMsm7qP<t%Op?jVJ33%e2!pve}p8n#&)ek_T-WQ14J$@gMZ7A?m51L9Fgm^#{ibYI+Lk~Dyyv;wm2J74>>tb%{3O8g!BQ=jL_`d^*?>ygTk6SRG?FZ;Ofttmv>H=`P?d`qX>AnW$D+kQi{rtM|!j;z=I@K&!L1Tb%G}xUVbI#=|J=vkL8PzwpX=^O45teuGl<BNKVSi^j;OBw1kzC(4{e&{Tw^E3P&^LBieK7#o%n=XmNZO0pPcZo?lLqV_XXAnd2v!Mv9bB}X)tR51oAt!OU#70DqHJiV5TF&DoPSEj?V1J0Mm((H?x3iR?)p}r9Vu=|h3g`7{Ln(vdajVF<W@U9y)&_NvP4f@_xxlB0LTd8HEev}%(CiIHNaq-!w0(ImB>&x>2nhRjHDi7%JzW^D(Lg$?UZdl%C%9)G!R}qsI)feGQ#t=@4QG=xv$@1oe`pRu|bfnP*_}Bo{A{Q?&cC_1u(fjIATVjVH_N9(g<*p^f;?jWSJxg$KnrT)^7$Eh&8;f+c@Tt#>LqLS14h4V%kW)E9qE<z6&8Rkh83W!p2EsPAgi4#u+y~FDy}sW2<-1<vvxWI9|yZyxi?-+aXjK{6T#&{y0qzwsA5M5>a$S5)r=h^jQ^l?sJfh1cu7QCp|wWscl>`F6(<sYK+;nKRA6VD-28Da32@j#qX&v2ev8^cbbhk&QW%eu1rmd7pN4nog2Y}r(>6vT)@tC2h@tEaw{to>#t3L=+s2-)Ge-Y2*Je$$b?!5>=;_DQZ=ARUzJA1#eHyAHMwZh_Z<oU`)YrqB01?VW5U@2yTPgNED&wVnV_SNdWeW7-c&rPr&?V6(Fgu@O|)N!YO?!g`5s=5cMl(+j~T3hJiqy-xN!sC!<I1CDP^IWl#%}x9F&m0_af{eKj%+EB_xmCEA0Fz*l9jK59Je{-*(9N`kQ!lspOrxuQ;tOlOkB9FJW2(I4h&j(7>^rnvRHzKXJy|p3Z=<O|S+;D*;_)bV|;<p%Co1ttsNj4?Kb(++B>8Gj&|*ZMmM9yq&y&fOR2KiEJVB9=-7$F|dGXMhn`lYN?nmi1`E&a|l>M8Z!|a42XWmF^9Ad05F)gP2{@?cP@f_6x}2l+=Gg{>b9F05Utd<_|jbV@L~qqI7ByjSpYlG+Z1@MEG6bL3ubmikPCJSc3u_v%!Hm(roqecVBTB1IO?Ktzh~w_6h?T^tt0y89;ruJI*hOvSjhc+D7MR*11@IG4Y=IL#rZt(q?2tr>mv>PB>x$N45lnJf%=up!@mhO64?YckHlE)2Ff%ht?K=6Arz-(Mu^gDI{&oX{thS8>cL26aysDKIUoQEeb_=vQ2p-dsP6_6J`^D!bFmX0gDV848z(Y{_~#_71P@{mGU%~rwhd%LTU+w|89I;Z5^;5M2!>iw8qpm_jfvQgdS%@XlB7A!nYYp!Y+}Gs1ySD!G}}sx#l4nZ_Nh>&%ows2Wk{ry0sJ=fMI%Z9es{Ru5Ik<jMHR1Fb?)OogzP44tAwrqj>Ji98YTgl`11)_?hJ!*-5ftccen6=BAKL8OTJTh8|^I1Dx#WR$PN4+ExZen8j^HPGuJhlTMkNK;8}?bZ8V%_1xmWl2nQ36f2YB-5xhkrzm9G@Y8=lC>kmTljGWqij~Eee)M*7FF=trDaKa;wRI{z9Hd6dO6HZ(n%FZe4`^!N8m)4REXaNivPF%0@*h*2dXCAs!K%>g}i*8|;bDPS^n7~r1qy(d~(U7EhgC=)A7}QNy_(|eflh=tKBFRrdzYu(-fPYysT6govpNGYk&!QAlS-vE8AX>%EaITGlTCn#E#6a14{y4G!+J3EHl8IrVp3Plo-z<rz^mLqh0+<HRA?-8S+9lKx3{ODOmX(EKL{42}8lQCqbQPSX<Cwu|i}Fho#EWZD-e{miY&6Kzpla0FS!^SNA8~}Dv(-gc@rKIBGJp|+L?uR88fpQmk_*R*pnw63*@5p}Hk1Poox^UxEL_Wzyf~%k7dH+ptOFY{nL(m#Bpzw~%!3qAhsjxyB$5-hOfQt#!$*X-2)NVYWyDpxUG896VN+ekf(DUC*C1llHp>uw-S!SPYPEce&%Yd^1vzV*szWg^t>TXm9E?IDrI~0RoEQ<V7t^4I0Zk(+pA|-p*eg8bS5k!@^bUB@Kg6CGrzZ$PNSnAJl7radaKpd_l6MBPZ5VazVacqeazl<P1gdaRu0ey1bXRYuua^frI2f;Z6Vp2P;J3_dG+D*OCJvK*d(xv(4C!wria{NM$MHc>zqSxxJ4b*@&1Z^cuW5GG$+bg5v3@z%ov&a1>;wqr@g2?fKL@SU=*rX41IMQ_?uOaJB^tFI74!tt3$EpKdjD3AsQjczb(H8_JMg^}r9g^3ivvD}vmQ=MU~lW2O3&)%8p!0{sD{P7l+~~E0MV5r_{Yw#B$y`2(clPT0o6%sFGNl2;EO5=1DuDX(b<z^;^@MTDX9%bVm{8oJ)sZTi??4cXGgPrghDJ`pG%C|tPQ=!{<Ps5@olx=`V>x$1z(xYEkg<Rd{eX~$J1pnq4f*rsTGMtn^E!g`?ey;D^#wvL~njCG`Cas+GVPTrm0HspcYGb9Uc+V;`0Ud8=V;QPhmFoNXk<299S<fKs~8d`Aj3a0Z~G#7s_5T2pVzjWf!Q&n!a)CM#-nYG}jcYu%f*Lw`*}Z>_=-SoNdoni`lP{tRziZhSXC;M|nNDQmc$Xjjg9eZLcUm0HOj*zQU^h^S!Ma0L<ITfS$pTERn5R(a=(#Ojm9cZFy#!E|I}MYZZJr6-UC^Tadi5?9Ce|U-tx><oYc6^~a-qCFx_%?R;8pUmd|4nu#C#yCjIx?{O7t@bTq$CDmgak>|?9V`=u&g~zpy>~5i^;2=NmJ0}$Kg}(+6P3Mqz&w~5*kUQ%Nn9crC-+VY;n2E++#p1vLg&MawaDFw=&z`V=@!WWS?a^3KHZ3{yWzj&&@=y6`4#-pc$Y<#0;po<(&9!NM&xwY)*8vbi4>%(AnC7Jk5|D`MOg1b(!154>K~HSn$crM*d~-%Q5)N+E7~Gce!X8bi;P6y_0xoSe3^jkdbOzP}sh~6hMWw0Sh9E&EWJu*_f2(gHM^L8-HksRl%Kf}Dz=Db6<l~Vli8&344G%DM_9f;?qq0*NaSMcx6$OlaCQi56NnYy7Yvw<)Cl$wRhY(IPHz`SHEN9@Rj0Hv&&w~dkF7a1S_=r^+L^B%T!wu#Pv=Ve3vK@dw>^`X!*RXfSWqPGb7rTv!%8?CogQDTqpm}6F8Wrx$>Rhqi%+KH*qeQlolTr!3FhwABz0HjpQ}V=9Zo24lV2dmf7kQifK@-p>%O0*L*}1Nu?nqG>Z7pC9v|Kf)KP0(vplBOw`rvM&jrwG09H|6y_S52xRWx!hqZcA{9*yGyGIm6Ja#KNDu?ryQ*UZ-8wxbL~n#w%pbiUaq>+~FqoE(bSaBXYz=eHzp=K36k?MN1zMXXJRN@bqFNApZRw@&WXN$@36Du|iXUp$6^67t;RGE)Rbl2<E$3BoP~X9<q{F+s)W8iSu3D*oZWvp9Zch;?8O#qopI73+uN1#>8Lhq8x#9lQF4U`s^Qg4&>@RZvGzS%AscpR=+)qk<&jo(Uas<AZA2?3H^qS#x$)x3>1ms<#X724=~MlvQG%rLHgG<-fqE7JrQhrdzAlXDkCK>&j@2!f??iB})S=**uw^ESz#eOxGBNk*X>sT5%eH$d7>|SPURW2Tl8@CeSYO8vrYN{-R^)_?vW2AODEr(f2UpV(uBR5!EBnYOk)OA`Tp6v8-AgOh-Hvb$dvmRPgIx+%7fN_`7wD(wih-vS)$~(kP0=Kb39mk4!=K0(<Z<6{o1SMVKCp;S6Q>)csPAF|6i5!Ou@SjDjJ~V!71_{-j8bY`}(j^cDue9?nqN!dGCI;ils#3B*uE&pdboj7^lYNehR@b%n&>WkJ^o;y|*Z0logT{OLK@w>P9j+`g2>gKc%))THwCU1&ME(yl_mcs~s{)<u{GB{2}VyF;Hj->2|UWDX^yYfXCf_613=R*Qgyc9YaVe(qt^T3@%!Mnt&a@x_W4O995oCifvqL@>aWfY?Ip_j2E*Pex<zO?`<h1*B964ZXIoQ?5qrS>T6ac-PKO338|}NbV1m9*drKF8IyuXm<YoEO{<}nt*!zhx#B4Fzu4s@n!;O1ft1>UJu-Qb0#D@sFZxj6_34F?f4?XU67l<hNJ3h9)Ka&j!X+iwnuU_&|n97YA02RnhY0JbDF(xQINzsMav~kh<v#<+!$i59-FMtHGL#zFc0r2KitKAh+du2tI)UpHJ%{L;(a@QUGZV@_BDc%ut1!Ufel$eiu|JHcweD{Ve#UFr$Ie^4Xg6#*otkiJjB3o9sqDmg1*x=9jjDI^R?Bm&a$77$8f;Q0+bk%)6P9267(;z22#6Af9mp`^zbOWxD~ZUb@2<LhKmj_RvZiZ1!Bo8i$ThjDJ-YHP1s&r?({yv&sHo~M@}J;jI<Y0-UocLs<~T5_yjJO0GPochpZWKy1EM~|0=X)NTv-m%+Tq;0kn+AcE4q>S6>bTIi#F14dx-zs)yJL*Y-y#nRRFPFA_>oQbpP>rV|t)72p+w!#y(~1rKOMdVw{=C-Tj>j46d~e9Yn0b`C^snNo=3J4cqw`pQ$pxNOcVvb;>`Z^<vAf+`O}sbZNnD%JS3p_pY2o<%mS$|{FbVOhL&u*e=l>&~vSb8c8N!G@oh69z6AnAX({Qe_nP{PEX9Kn;zDyo(?PtS@jhIBY(igV^Ki;2B1#Sd6eAg>eAdQF&C)ULV8!3k*Rx^Eh6Uaeu<JRU#9420Pd(d+`NPQDAFJC0N7=$3X`ZEX7kh9MHEln&U>?z3_DeNr`?qO0XKtZX?mborX#IzefTxMPWU|(NmI#RrY=abJhk`|2_vhFU~{R-}%#6fXEVpFJgDu00tw*-OUayL0y{w#mp+f_{6C{VAltOj~JzJl-rFLw+CSXqS;7$C>`?S_5WgUhQmQx7={Gr8NFd;<m02Cw9VXqu@qDLPoMmhr$vQ8j)c!x(iI2W>PRT<_q#Z8(f(wZ-Gm0)m(9Kq4jI=Tz*x2^d-+rg;az74Mt^qcQqSx2v+Dl&h@4_nIHg2*j`ujfD;LzcchmwrMe+H;gLowW^aIAwU*y4}3&#pNO7Fy(M3fbA>Rx|un8@GPp-exP>ZnBz`y>SAu7yqS7=PY=jNT^iGO>nu*l-=^%d(5*Tc2q#x14$)1y}|>tx#Hf!WzD(D^Ws`eagn}NBszgG|2&G!inS+J4=+Fpuq#ANbuS<bJ`}P%;L=we6NC`?!x}m#=!6Qws)fMbG*#c3J`h=n5b&+qfd+8xCZ&!oha^h>tY`1&O5d&1bym1H(Q2B0>$cl25M><Bd{*$ed0j*6S&c*;gq_l1at<fHi1W4vQusYF>iALPV<Y_bz4`!jv>|V2HeEi;WHD2v3Zw5D-+BGJ0u+2hQv4Jv3r?xlEU%s@Eq%`fsC^G=|gC<c7aly{`~#?9QDy78&^6n=%H<j+580z=4$FlcVEzG+Rhy;cpB2}M>I0QA?LIa*F!J+BZ;IDt#YlnIp2BLvBGmah;SP2+sCNpJN}q?xiQO!m@4L6(aUw5CM4jLNGfEYM5fPdJ!in9v=}9v5>lHg`+gEv;OlybYIpO4kx3*FjEz&xYRPdF4|r^q9(JIFMDYATv^je95Od`#p0<SBB~UF&@Vlnh{zvTMoEps4S+M!)12k*cAq~h}IJHC^7Bjwm*&Q!+*2x)!rQV%f?ZC2N^OfTPzk1W6CfI$A9)H8Yd2&ke>Qoy{2xNu^xY{o}+8{+qMLJoB`w!}neVK4h|6`<Fisv36p__vu#6zD?$IOUl0p9`C?zjcUz2*{mF!D1$!l=l8>*7)@IKi=E6Z*GAG8L9*?cg#PN;obbM&g}mgH5r=P|`WRQqggP2x~!bFNhc*>|eY#=g(<*YR2-UT^z`9Zpw4}hybsuu#BDIL^nd6GxUJrSF9ctP}<09)!cW_`Ll~jQ#+@-PHw}Prwh7#*kgI@R%GSWkQoX6*3NymD<<q<n(AXsD3)1Ibb~p|`r#>a6bMQ&HC%LPCKvGBGmO{vbQR^^ufo6Eunv6`;f6B;o%abV5ld#ZB+7@KRG}s)e1u_E2vF+yG|$Vvsl>cO=2kSV2kY&m28nf-B<$)3S;qC#e#ytO{fYJO4eKEixxi`-#*bL;O|GuJ<Ek2e?i*=(t;N_Hq*Hy_=kDm(W*=``%v&USq4{&+h5kF(yZ{aogy+KT&izT8zf+;Ko|w6&(jO9Rtyo#v9curVYi=;voBl3$FCLt_DZy{4!MPR5>fj}*rj+<nWwp|v|JKQoCn@&73{*Kn`q_KuQ-c>xh$$Lf&(LP*42lsd*|TeilnW`o_%}miK&a&bJzN%uOM|WeBWf_28C;^(7O|{qY}1-$lC2dmjr2DfUdcsT$%a!9MoLH9xM5gY^NWzD)gL}Z?&C2n$DkkzE0^_+v&{_BDj*M1PGf%_b&*!nzg448rhpkM__NZ6kO>=I{`P{wPsl{EAAJPgPe-ew%aa}d*Jkxvn@+$jC9o=ZA{{X5eYKgJtB={HV@wUh?*x}2jX1ke)H~DmDqF=u?E{=EgI>I*aUauHVvJx%giu@k-7SbRYZVB%t5D<q(T~Lb7L8zqm{E*#Fj*ETz!@vJ{kdl@gd`d@vW9OZPW$oobaA;rVn$>7eJTk{J{i_8;kcWugT9K9MP+<7Ky)!rv`iuI@#W)235P&N1}OTFQM31eK}WtNuldOr6az(221ri7OTkjhM`@WQ`hR8%5Pu}P_tvNFFf4r9ZB*eK3)Br*s)J(JUUxxB0%<LxO8CRCp|J4buLE9}>;*jooB0*|?=R+1-ZmNcZokQD8|}vTqC_$fH$ekQTi_(%ZSJKz`d+Z2%NeK^Y~$`VY8PO}@ED0`IK4J7ti)H})bxVp_@XkgP?PP`yUIP5$S|Isd)na;u{X-;$3Zn;-W~HS8)lf&p;V|fI<oc?X|4}FTah5Oq0Y`d^c|g5Lwfp~t9xh+boj}sQ%3U~vc=x$@td|GF+oUG`22=B78l8>iQgQ{5>4DQor9TL)?s5dXqg1w5hkTiYdCJurt0$dksU^}GoXWl-8=0!;JJqYfXl9rVU{>Ae{4B?e(GlDNrig=^>L)D0g4qHQ8(z!yKY(=DC>r8c|KP5TL7*=%Z2gxMjOZ*lM;g79ZaaQToD^8#i&zkQ0N27!aNk#Gt^pUH24VLGij)jMZA$p_!wV!ABQ(KbdilZjzqJ=qXZ=`CEXr8bfJnTKby0G;oVfYTh)bcg{i!eW!7D6{>4=P#c@0mV4k>&>T;K;Wza^@C#c1a8bUauc&llNa<NohFj~vbfzt?}YjjOUJ%-EN2l42r{=5svB^Oh@AtCkW?AKS{NMT(*`g{i^M}=b5Zi=q41kE;cVapNbU>habC?DEvmclm<o-`F!7|}@|mPr&UR>BEHF?Aikt+!@EeJ9iD_Vp3PM(=T{CLMaOx2#57n+?CdknV3~5l+fDE-Z}w{!9_@z27S9lamk{?xvf9tBzCX@*rW9=|41+J>T*ROF>Vm*hk1}l<d(qwINcl^~SE2tx`-Z8p7}s(Q8#0ZjsoJ8zq=l8^USoh$RvcOjy`Scd;^+c;C-PK-#Mq8LilW_@otqUig(b(9vOMTAP^05u}--pRxH9UyKrNGku{h)jg@_1?ECZ5l>mLdW+<JMhY(X2pMU(PohJRp#SPS!_ROpf&YrpGmZ+7W6g-Q><K{AVa?VxFe^4!8vU3}je9ZP_w*4jA1d*O3MtW>85v7fhEhV+##m+CExmIK4bKY*MZ@Yaz#++ufSn-DhnEf>^WLdB3D+bid-Ib#2Nkzq9R*~%lv!#%{&nE}0W7Dy4?HsO0mvT7#!a$Lb>wIyy<uNh!T9op87x**V51X_*y2$ASOi^#h3k=fKccm39oE9-kMT3Y2Cw=M7z=|3a`3gaBbU2wKB0HV!m2+A5ClamS(5w$^Pz&`Dqaa$gn*CFdM#(cmN$!8<gW-5B}hs}1WC^yeNwiXwjeH2EL@ap2uZ;7hk*oV)$k94isX;rH-NVc#xdilJ(hOw@;rDH9_VR9PokyVW>lFaWI~!;B9*ZQ&ij=R$=0iKWn%xzd>Gr^7O_6W0n1ZEcIUpQT_NVjxwH@2H`pz)+TvrhIvo{=`btq+zHC_77V!BZtSU~*b?9pJh~3(sjwk8r(w>%z$yM6TNQb7lx-kx-C}1QADcNbH=OJj2{o>RQr=a-~KX;~roDK*C3b#9gIQAp(wu(hPHE8=q3LY$;+M8Cod=!kB6Enwxt?*sBT^wR&1dx-<^h<UXBO2gRNN{*2SjxWAso_;2r5Z8=c)eN7A@zpqxS_Z#EFmi0lx&?Bt8<8frM66hBt6fq<yO&d1wO)I8HBh;JkpRuaQ==Ofc+k`K%ps#EuaPiC?w_w3?9Av4i;Z@jPbcv2`8hwf%B#rvue;vINNA#c5ym4>;Ceg_i=7I1*N>U@iy<cUdmw&V<d5%jQLHZL36B|9Ck0Z+Cb0|*;Oc^>bgmCO4-Y%3Ujq#>M=h~o+RiB)JV$lO3<Az@f`{^v?wvmKMR<AV-t{x3RvJ0+ro@{NXEuaHi*!xeDK#j9I`yqu;)AdeGCrTb`eQel+Ho4`-#{t@%shgShaws%3iQTiMmAyYrve1RaXf<s2zwN6%aYkV&qg?>*Gc|`n4Tm#fyju%gkqJ)kdUR44={up{lKEmOwHeq0g3UyA+(n!PFrX?jWR((C0Kzg*T;~Bu8vHIK&GIvL<r5UouZ|+0SW=4c*9keR=dl1zPb^7ve8xfG6D+pyL=mrX<)cV%iK~hx=zhVz73&@Wnqv3)cUKffo9#nn&Qh^oOvV_`pEXxE2rpU}Na)urki(jXIzfKvi#Pnc0(&Gt!0>{BGHtKNx`h%~R_AJ|Q9wv0Znl%WXVW)(jR5z~X}!Qmt&j{oxbKj#V&D44jODMlMGi*aAQ!qBrJ|>V-2xDA6|A4;4WLoK@6wcO6x?9~}mA@zZ7-Vg8Apx{83$NVYxL_0yRXU>+tDHqCh3z=I88r6o$2$vz}PE4@;=Xq2ZevEzOISUU)86$#+j_B&3O{^8t{F5Mm~yr=RrE8}jxAN$AJ2&N7?6AC$#oj=mUUjGO7qUe7>KLnU4bKx$-EmbZ>eX?2Yz2h!uCTNFB!Au<TEkh_-R5*BAP``Hj@{qNNiA~vj>yXYiPu+n<5>iX`BFmUJgFEF6+Wf8yu<~q!u)+FasB>gg^o<=e*+w_8l7j0f#$@0IN@+;1dsP7d#M&eF>^}#=fffM)ar+Qn5Lb<$LFa_V!vlj0jE7r2dKe`m-I<&HIb55dBNTTXk^dNSc5;q2hYACC?<7LJ96J5<OO9%12QW<3{?H$C*Q(h$@pKG)=T8+uAT>6h5;mn|57u=Js$?IT!?5e^8hnQ%vwu1d6JksxBy5`JTKBYvPVI*sn~03~)dw~i4i8n2*Lm#d$_mnJAmkv0D_lZ6<v|Bw;rClu1&Neq>5)9dN6##r|2Cve<>b-)l94MlLR8>(WSKfsy*~^gNHZQK^{<wki1@(wri{?{cO6t>%$?Btf-@j?$N>S74@3bte9%v%&C9@-i^5m8w{5BJ8Kc`n!YC*|n318NbLlz)V;lz6EZ9miYkQGk!sk@jSwX78i3<BodV&-Seu4NMIt-WLNiP_veD(v&B!aqG8cNW7b2%wUgr>g__JBhr<%vKnauwJDw|A*4PdC?*1Jmpt6IBr|UlX1b@TAAaKNY4^Vj=o0EGthoG85Yk;Pe}4ztp3W+Tq|k<_OoRKni&%jSX|qvT5uowSDiL58RGV$H7H`%fO#IwE7%rjl8>)4eM1)Vg5u9jCheyKnP8Rq@}8Kdao}zB!_A-<LHygf#=~7OCAA?)<0!J*0u_H$8VKdffVMy3;dRJ!SE<%@3#l{QAq#-MXmMQJQXDyjPCjiIL6Y+&1dQd?RaDLmFK*z&^ux_xddg<E2%jV?7!RAhY9VP-7}PU64qr7LD^F4YF0<^AauNERj!-Vgc3z!SP}>xd_p!J^;yf%tHJS1_)QjVlAHeQfSUl|M8KLzSCP;uN@xJsn04)=rFA;q5PnuP^rGb%L$ofOodawv&0}TqE;Y!6F#Q)0&6lty?LR0O3Q~HJ<ayM%pk+D9B{J!#gUDGt$!yU^{aQlvdOytT3}CP-QRC40G;8Ky(?|g;q)z$wYH+{U{ps-!TeUwjnE$ghGK$`hccxdB+bdT;6-oP|nq<voSpuR420iU=b>d9sSAm+sT_Ix{2Alx@S%lLKz0SU`$0-#kd6}Qk!bHZsf;=?fe$$>AAj1%8)Uh3?W~xVP0hJ$f`z@M4-j<h=b{LOi7}q^!s5kimfZrXKM0H<dP_$LD3fKy(z|>8R2^`=V*Sa5p+H2z6)%e$vL~@b!V8`e=YYtgox*>!GQ`MuklFKxW@HCIR;+4q=({P3F*S1bD*@o+=j{5J;e5`Wtx_r|_^bRbZy^$DQuPDgQPFfT3a(v}i;lYwl;0*RM#*|LX0pNewJL4eoji3MNt`ZG`Ksoi+b;uKT$U9_1Cs1im=7k*yCQ&_wff&5$v_DtmPa)>Q={hO37RdhDH0bV{nf)GfpYky=jxYm7ShWN5r_t{A5nI-VX>>Xg80X_059r1c-+3@hm7l{@6mZv}?~+A^m9TJ+UfZ>rNiW}`T5EhT&i(Bfz30#D1%1?*VX87K=0h4VQ@`fF_)IVQxTiJ8Q^pmNdLV>es7oLHI!hECd{>atHje*l;^VDZzEz-7wuKSc2Nm-O$squKx)BlZGed}4M)c{y5EcE0-Tbg@_Nim5oElv|R&{Q(G+z+$2#o7nx}C*W+6~NrE^-*@nvBUiXq;~6i-npcKk<P!=s^dM)kijG`3foeLpUE4?G(Y-N@KNl{Vy}t(Pxw%{_d$@sau^gJTdu3btM`Hlo}gBo4+w=C_sf-*=|}P4FIML5@q4+TvK3JJj0x7W5-VUFa*u?FIn7d>!N=IzHM~NAm%O+o&4)Oz2Vz!D_5&aGYPEKO~B)v=~c-allDH4zHkOT<SG-F4>%%r5Wrg{_Tdkzuz|K}@%rrfg#l@C(INE;;6o@#3Dk21$tuaD&2f(*WKeImDJL9OrGEN}VUOUOx;a%RqlEH}Q9_BC>&W|*4`Dd*;(W=M7n0128|IAAoIozi!lGX{|7Q(`kO>28245d!MiumO?nm-<?_b12F5iQ5*AR@&5%ikx8YtYS^oPEMS&!8&jppUPR$sN>>BVXKB=$>Vi!|Pm12Em!M9$**xI)_DJlQ1*%iaBZt8#3?x&r7Z-|Rb$`lSYwpeT<a6;>s>{c5u_bG-`&FiF~XyW{Jj_pmAnC5gc#O3PEd3|E!Kiqm(E{gvFXpRFX8uz}!Bqy1==!?-hoV`C)auq8a6$6=|tLUW5q{&Jc4Uh?k97HB9lCCXhOw3?P+W$-zYUXS-Od-U>zER0=g4C+r#29}yL^Yn}6HxCAkH2zZ;Q>0E$cz}Gq@01q5Lm7{w2ktolg5qp>R9M7sLg@WwB*M}D7okN4GjHnX0$S;zhfvPvI;t2eRt0Hr3aJf#W(i1Bk7xLc$ca>9woGy}xqlrp!-1VFN>S-jOu8=>A}|w#*6XiFWsz7O8&&H5mv+^YP1w-mPHchVR#AxtdaU!shQ<3DI)rx!OSX{P`+Bc|Sgo9gMOSB_FAm=wQMfglE^&J~S~6g{Z<cmaIqT~(9j2V{yt}oae^sxem&1r%$^$Y4WbD{3OiiShLJ;*A7Hrz4DP5}SN4^4av>5;3C%^<;di&F97?FQ4`e~tFRCO^Nz*Kpz3%)3g%Uczt-}tk7&H!M@{en&NevW6CU762HA}ch#=xN)Rqapk3R5;=b8?2&M;X$84!-F{o2dvm~zAr5=(xW`Pvy0zyWV`^&*8V#bxQ&=z<CNU1Bh&S;im>2(ILQi;<>*G}m=hbn%t=sKMjW|MFqH`lGdD=Nqqv$0_^W?)tWr~pVuYSIZ`id>I4A>hf}@iyONGBim!LZkUtR)s<z+5FMO!9CmfmUS9*PNNz=0R24Q?NaU@Cg;ArQ@$(N%R8y_7Lfkj_o^D|w5DW2cSx+c<ibY=*$}=(p;|RdDZk$SJXRSjq@kgvKli&7!(#O&FqAN^ll6)xQibd{)~&0B#3}1^uytOXj-?Q|cuu9S;l<V(d7?L76}^O=0PAay(D`AWGCIgW3zk8g;fMW)++V$HrpZhEG#x{q4$qs4<s@$%)DP@`SH+!QkSC*f1)pg`+@4VS)XbfT;t{h3D1VhI%eJ?@@U`XD-|aR?Xu&q^BN|0f(~)kp$5VPke^~o~mwOLw)5AC;iuXoM_db;Pj2#)YHd@kWn+BP^S)Ci1wSQG50FcO(r<+x0PGuIQB@u&D$L#r;)wt2)D{;{0yU*CMNwign&0XAdEk=-fJ=ghM*}}F$Tzotd1JBOlT&-wP3Q4Q9@rdxQISH#a{KR4Re&qE}DB~w_)?6z!v9vI&G#yN?7LT8}KqsTw%|k?-w^ZcArw4iYwXv7C8h<jon>fiUPzaPk|)1fKL&twa@1d^z@NnWDq15sSXvo8~wgxDs-C`HPG@m{*x4XJ#Xte?#|WBG<dn|4ZqFv6MMjv9$3OV3G?ig!8J=|h0a`pJpQGt0Jl#Ir?(Bzp$y`1!T)HD+S%(xY^5kChQbos$~KsXdi~DBEQ0d_n``7qu`c@H!44LNp>!CfeyM?4Zz=4Z429gqUz!+V&lIbVocujNv>F>s8KTU=NT1X+hKwMcT8QO67~t!2H(Bx7SXv=Y;3lSH4FXc!Vreu&)2B*MYC}At0KmSSFAmUAJ9ZdRPL%V_v=-8>j~V_0i%r|GdTEX><YvCyHhW(5zwpzS$!shuot78Rs6g&bQfn*L$qn|W_*ISR7?zuX?s6Z@*0gqUv4G6eit|Rz49Q9`W|8H*v%XprCW^6y+N>pZS{biZ0~mY|uDST>4NGiKsp@Lg_~?fo7w`K7h$y97RWv;!3gb0%FPWmo(p2z<p+D6I>&h(4z{XemEVK`AzyQOfP$cQDsj#~iPt6KABy{5b<zZlIrZIpL+CS|PFLpl0N2)eB?uI|^8K*$R&|Tu2_)8O*uYAQ>D(6Y$y<YV7LBotyM1JK>7Q|PjYo<;}i2d|u2@R$9?{`7Eg|b~Rv2V$mk-`cEPcmPH7SE<}TtWR)&xeu*^8z<)$?;R;w+P<nLxcK+Q*g0XnFLQ_!Uh@}GUciz=T?GoAI!^Q7AOveA6|scQ5HGIcNvhfiv3tgtbvL0RL75nix-dJq~Srq&@VUz7W}?6!Y@btJcr(Zq#2q)LY336T6bOTTG33r+|0(+qa)^YK42;;5&UW;h>7eDZ3qD$r!JtV`dI2mddlG%+7h4;e_!>i*;#v^S2Lp{Hl-jk`3Mn*0xMLP#Mvg6)ozUjas@+Qv94_xr6<6W2K-_ILEb#h$?vWv^nIPsxyfAnWF6o==6&U!5hBV2S16~SqlaWQ14|9+k|b$`?(!(iAukQv0fEPXQK$dvI$D$0R3MP=VDGjWB?0hm9`xSgk+JSPm~P{*gC;&AZv&&R#2}UBO%MdM&};!1Ntu>F5PUR=D~fFANr?krlbE*Pb2qB+`L_k+*}5!AkSr@c8bS5cp5e%791Yt2I$zRm7;y~({Y=gD>xVm{a1=%7kJ*pGk#r{v?=uPwJPa2l^$yNZW@^+Bh%&-$2;ZH?n&4mMH#qZk8Nk6U^wf5m^QP$O<cD4MS(?o|Mcu~Yq*x1iKoF=C#RF`O9|hhB@OskFA_@SVi0+Spr+4v7aq<M8$Y*eECaA<(c)3_74qxZdyj$+X9+OH1t`8Uz_vIt2qIpHx6CC<*7!g#cR@L=iS4}dK=W_92wi&YU1)w0X7bF|DEjOpqbFQ=>V)!@+X1VWiP+$-F&~7Rf6jH9cDH&43DW0LPMG}|*u`cpCuooYAA`e0BpAg!k+{Ui~{8)24gX`M3Mrl&7ZHtZYQ`HZIc(emnPsTu<a%f`fR^7Hq<yq@12}K^KS|ETK)4^xkHfit6z|8@zhqye!Twc!WVS_wY(<jz~LwnaMWZ9<5Xe2}d`Ki|DyB;2AOk?=uA;e8d0GfbK=!En`!={}WcA^t62|IN;)$Yaw1R?{9j(tEqAZKcl1HniLKnOqx0_1r3^HINQ)k}ZB8`BYE*M5{sRavO~n0Q)ijR<CBN=iz~+;)j1WPfxR0C2HT5f}s&1i}M}OVRi%PaTp(D#7NK66r)Iw-zrSCR=J8>67TN_GqQ>aJASj^Q#BD;uR;EjZ4$1HqtTb%dH}wYAx@6-&OMMaqnMKB0Y<XXh~Rt85yXSE+a#q@)mU{sfn%M*tS;sVCmh*|MY2RvpzY~q_6y(SSybLgTaN(VtqW`^WIj+RDI%?iO{h*gW)_GGFo*vjUNpY-}hhZ9etsFQ&tuwCSM-*@(h6iF|#_h_>aMeScSN#j=On2*g7m757Pii7G}X`;sNo2cX^#Ff(Z_SwV~9;h6f^^iVBKkm&c)~aL(n@JeP?Hc2xl@Jhov0FMxn3A}&`J>C`<-S8YUqtcZlFaT2&Y1Q^zW?8M?_#f2Gy@6%n(zU{|B0nh@IP)WHi&%*45CC443`3A8<S7e9CgG*3zLX~Q<Jm3HbdoU!Zcs6z)uTP`I^?7NR?JBs0Xmd;Yj#J#OC1!OCBNFrWM8dPAVPr%N8W_}}!!sd0!02;8hYrsK$O8zjmun|(ySj=<2{stLLx*K9UlYB<Qq4s~6CdSZwz0q~FMJBNX))4T#o30}yy4xVDonbzR4tCRb!0-NDx#ij$mWZdTw5trw=Peesz>F)ETS@r#<N+)3o9-dt7|yqGKt#gVq4>fqV1jOXO07f<bWI^niC07z?2*eIoNS93kwU2q!Fs&<mxKlPG!<xt4=1P$wcMNd^G+?ApvvX7|_V@JQNZ{B#5BVz=udm7ZM%J+JrC}6^9275RqOpjh@5?h-)g~2aBcLU^bXF&hkKYEFCI?6FCnjT{PzrSsv(IEOag?w3+aDHawEX^Kjts;0a+?0mOwR0}@n3fcTI)Tp;gFh_K+f(0G9PDisF~U?>C@KsGiK_C9F=2o>gN!7zbg@ql<bIxH>aM$Bg6-O6`7MC{`O!{Xthc?<9efpM|;@t{&<qW}<`*L&!Te%kKpr<cEow@}@eJ>N=PzW#ach-)48UoS5G<J0up^<S-P&YS-1zEUw0FV&luHsjynce*dk$7Ro3yZjeFpF88)HO$3M)#Z0}?EIzus}nV`*P-(BYRq)U>reMz$82uC_SD5o{WLKT(UJ3T^)KFK#P`KS{L8z%bZt&ush)nwh==a|ii~TU^LW>;<o8_Jj)n_8(RVNP`=8Y@I~kMv^pf>o*%KSt6YuWOPaTml8GSAHrmhPbAv8Q-X&?fMP;^aReHUQ~L9Vvyt#0IdB0iksBzT?#7AiSlVH<`_PAt2xMc2Khy@6okL4_k@qXCQz93&KsC;$=9M=#OI>8C$WgryD&4Lpc8A`)GSX;kVEv5*1PJr4y}d`|)z7zQkez@PzxN&zSnNCH(<0u3UdzN1tqyX)7YfeQhS!@$Epg6mgbmwLIObiK6`J>%uIr}b2C;<4Dn0eLK#4~xj^St`d8@j-$4brUF&mfbabXnX9uEO(q~Vd3k#nP-{QFH^HJEU%DUeI1zu6$lzY5P&#<NHBl`nMgoj6`J>{pn4S_B1ugZ9|%W9RIHpPloYIBGWKC^IwORt8z^3Jr6i{{Hjbx<0K*5AZg<bpF;9`=aLycoUBqcFA`dQ$tq1q9i-^05t5Bif!IR*5C@gu2Gy6iSUg724i#@7HBnqv_p>K*Kbbry}tR#h@-sdIBNFk>vW%m<Qtj>w0_*ggriD>`!=O;xr(qlA%((jJ~xx{v%srfg#ipjHS+t71n!@&zqSgzVbm5GS9YP)(VE<6)L2!P;IBH^DzdMI0FHg^2SU)`vZZoZ`oNpx;YM@*%<x;`ztFq*9L{-Twh$v5F-bbvp%D`aZ4i>esqYLqBNB^asktgvL5lp@L`gH1*v36(3HLQN2~faLU5vOWu>LJ(3C+E=xTdJQW`xeFyG8Vuz-b&_qauwpbUZ7Ws@N%jG)Hb)R^<S*HYQx@8sFbEKkKeUkqiYSZOAHVV~=>>h1kc24^GxVvIUX^{<=-(THqKtHvPM&6S(M0T5E<2{{HN0t`s2AVgx@xYe(RZ=AU_E#88UGx|bXP|1^$WAu(%W<X50PD6^T9a&l%@B{cXEh6JXkPNqOGInTs-$|OjszsndH3eA}IwTU4Nqcy2{_)y@=`yBn=o;C=nzK3SbZcqEH}2fB=CKLBc=+1PBWrERYx=0RezOAj$*=3nUOA0XT3FHJ}6lf&c{o0fPk*1kiv11PH`n0wjS63?x8+5|BU(9zZ~VB4GecAOj#233dPkG+@vGf&&MU0TM_76y-ny0RRFB!XN?!f>0zhSfIa3yOn>tBeR-CO;w>%=CU|h@!Kv}xb->r8H_u(%XU3;zIEMZl}L*@^*Vajpaa=Pemv-d?ySDsv&8FeZ_LeyeuBu(S#pxR>l)9~Ud&X!*rCH?%O$^O9jwoR4fN!yygPDS{k@DaoI7M*0wdxmJ|0R}o0XEug3a(bwje2~2E~uo$cfz=qI7nC=bBcKE=H87FY+zs@+_}Ay<6UhdaKtmpjOyTp^hlg>qUI7>EH4DX+9b+A|g4KOnW_`1!gTWCpIhuHZa#f%od|kc)78VZSPduQp#0LME3M&jbopjtiR4=Y)Tk;GE_K_l*;5T>4e7(T$`LqTeZqmjj5J>J8mWO5jhc}M5x!PDrBft*r))(-H|$YsNLm#uwNG}EGUTG=4YQ&CMa3gNn#WLX@CJtY3Xe|N6dN6ewvpC`Rq=?r8%^O*UtSV>8okRa|Qz(>zZ={+R<X1D)xP|-Hz_hQEy5n<J77iM^apDl2<K?2u`?EJ137FYvgstnCBlpL_Diz&G(LzO-<D?Ii!W(jVjjwM428WSKSk;M9{LMX@RkTIO}VA!;3XvfzB42dkYqfgHdcan8Xr)%JB%J&2g|q2KNN*eBHOztlN7O^B3f8<sBzipp>|T^_L+xyh~&D<4%-#x|&9eowmE6Wodo<nR|}y-jJShCL^tXiAE<mMhK7tAQT8<00Miv=XMr5w}}|eC-q$z%&n{c9WMGqr*ysBJustU`f6j<<6X5%6C-?92-lgRTe$LKF)xuz!z!uZO3by1n{Uy0z}&*fo1DEPIwBg6$HSwWaAUE>_zGk(=3;3=lF5Wo=}8n)Npe2tLvP2<tH7g)VCU<4{JZ-^(uTYgPlx?5VhN_JL<whAbB;!8XCvaB26bN8>Kd9vO)4hcd(dz$8=4GLiB9s-(&=uJ!f`G#rQHzOu)!|r7rMWs9+{v`dbc0zHRk8SL?_#!t!Q#Mhr@+YB8fO3oAZV6GZ~IM#8>$&8xCF$o~F}e1S2)Ou0e@pODUYg;kclfh;Zm$Bnjt?j*CYKlX(OB^7AxTy3A$wIC7SzJ_+-chl^7`nhY1PkC8d@DEoKSG9DME-{%cY#5Jk76#4Tq)Bl}wRyCz&=VR|CJml?p-}6#mcn;<*L{H`>^Y(04XRbAVg{hK9C|NVvqaE^nMq<;Xy*q4AJ8_n3oplQH{v^6wdnibkn#=nhdd<a_<Dp%;vA^V9ROiAj(j+}orkiUVmDynHZ=RR28ggr6-bPnGs@oo>MO3OukCP$}2ApsxJ}l-T(c#Yn5|XaU-JGD%3s*n7t}DOA?Pj55OmxRuxs^J*KKf!x?quG<>?Px3Vx;$Yu<#{EyjpEBZSsA4OVXK#hqHT)N2DE9i`ns2uUE|1%dmUKQ`s32J8RZH`!7OFypTEVB>IU`lwabrz%sO}d-}byg4w7ZRlROwYNl>Fm73^`<+77ZT}+6lUYuX2n%sgh4fUSg=WPjJ7`NVauJo?gI_bjn@#SL!xi=3N58KSms+Id|N^SKF=C)6rJ9X`Xbkf`Dx{jxXth>tF?vYN|4<qfh{^EWgUi9bLrLnOWzng1EGOke(F=^z2wmQTMex~X6@d@z>y`RFoJBc^+L$eE}*P6?E+KaoZo!X$rMp(?>LnJ;wrD5AyQ$yy|rE93}GXqmC_GIuy?9#T|Nu{AVr9o*xCP8!021tk6i+y~D>#%@UfU(QWrp}kBs<*j&%Wj@9)>@@Vml<{uLb0fd6Ss|aLxCMY1s109z#%WRtq?u|$xo0Q8f4*m)RIV|44tl2C=rQV?rENh2ZOaqTriiEm!NgEXnm^|yIS3~yX&aU%2%Eg5sS*ztqbQ<V%_eujS0hpA%Vn&NxjSnJNfXkaq;jRlkD$q>QaA%R59fBFB^?gQz8R%;Te!3;o>N|N~&@a<NCUDFrTO6@sb5)(VRkNm*W7CVxsBba6Ei49zHB6#V2ng&xM7B2;-so@Mt_34{IV8tHYMp#3h~F>7-j$P22gQQuNUAk@a+v&Z`d=FI`jb3~%A)WM9Fh@e8yO#i3tNhPCVKITi_WE>~CRl5705yx>Eqad#0&92{VHyt=oKerT^s5!cyfC9zqtYoqOgbTQ_+lRBReO~=~pu#0i1#)yVSx(I{Ucz$21;yy>R(B}Gm?(1S>+-TB>NH7|v;XD{rLe^!N8RU{Gl2-=fe=!l{70s}8D)E}fbm;COJ=O@2UI+pR)<UA9F{Z=C6m+ko$`o18M@58Ug5>S}hUw<Z=$*DJRfw3PCcp|QQGf0@sV#I@N50lu>(wpD1jXHQr;pYruDLqAo|~}0B{NQ%^3Tr-FY@^4>&|`dHs_hDPV>$T_f|^(gxajhjOvQ%(ya9C{g%=E8ZkMuGs30em+hFfy@qBV2d1k&J2bSEHkihPPb$zbyGXAZ%fIoOj|M}T9mw}#@A@UZ_Vv#Wg+nec<#A}TPg6mz9jDY0j7Y9`_O9m5$(^5v5!m_p%9(Uua;X#`(1QgK3D=fhA<6$5tJ6*MO^2>U1_>nbb>7;`3*+gCSo`_Fz_Ip;5ziA_`|xlro?5T@X<%HN)zjc;h@zZK?kvCiT3KJ6JKw?_^I39HH@h(`*qcMW4ZER_P-4jl75R9z^#T^kI*xD+1te%FK+#ZOf`$SNG!)2qHk6Wmnu~hI>}rYUsKgAwZ8?)JnT_B}P;p5a3s^YKr#Znq!!_ZPFlFNZ9Q{&Mm-Di<b(c<%d4UU)*gTFac9PSylXnY>pjPIZirF3U{P-%8b*kMW8@8tGka2oU*=D^@T?_MPNqmhZU1U|3j)#kB$k$H;i=4saHK+K@EX|LE%IoS0!4gR$3M0Wra^eIPyeMIK+hD>)(2U>M=*hd5!_n^%NdgrE95{eL8aQwOA%O)CC=?1<AR#)S00{&lfCvXnBt(E9Kp>Fh)&*-!h!ZN4Mq@vnXafcYKqifnr~EpH4fje#C4syx6OCCNU%hO*&0t`>BZS_FjvS$PsC2Z7wKXgN2naxs0MkGK7#NdD#PN7EAW|ebtq<fO%9cyd<D)<&%|$#4F++(lBO?PK0000$00ZaMVE?bJi?QU~Af07{!uMg~C4x8Y)R%k<@zFX_sOL_rOCT)s)p#?XYKHKg9@5|IvZl6(I8lWRpAMoZ-V7Gh{bCvh091M?B8+q9=*j4q@l!*lFpq)71|x(ZzY=3s^4Kb$MgT005$=${nf079T0w1`Ns~_~fweqz#lQ0uF08V{>M~3mkAXJxAMaf<xprkHlew>4Qc)ZLjJj~#yPLC@dM{#~<-pzR#q|d%DtqgNTTj{gR&S_u1blSId@$Z_xA@V>nxP;q($m0Nn1OygHnZIwX_(?-xuTw#d{M#1+EI+MspSW<q|y2A<6rMEIi#ZLL(NiEAqR9>FtI?dMEXd@YgVF~vdirB0g$v2gJM(c$H2L{w<8$U%!JPpz%q7byA5HZ2;XrX#O=wj0$&m~s1B~0kOc9kY<;vL_8OB%Sy?K<g3!Yr6%R~&NQz1!e9>%zP%6{>;q6m#-VM?vxjKD_@iAbgXbQQd;e6-G0cwEm_kM|ex1C?uVGlgi^XH(6;Y}$g93=v~`<4~OumHhkQMqV}{ENe~j-{`uli=|=cJ#%AN!f{#OxNrFD{3T*_@;<$`9J0y#QbKiZM_*6`A0dh2n7q<H#bXLkG&e9c!SkkMCIB84EqJ|LrY)R!kN|8$6=>+KFw5$ASF*MC--11n!{_)3jM86tR>SZ@0V34@!41f9yULM)PFm3x647uxyzK8;hLhf>GmvPchi(e2^A<gwcMR^moAn=))-RYjWE$96ek+#UpgwWhie!m%DtX#gkTFKcw@ltJO}bZ!Ji<Acx10i+fZH*km#c3{4TA6JbUpY{rs(bI^ybLDjelbo_R03Zmw_;BT4Jqm7QWACCjc#LkFb~nGb)XU#bztcH~@$!GYtVHPUk7@Qrcsi#6-RB56Kq2*sIH%&>)19APe`Be!GZA`EHTS|IerJoRwI_pn$Lwv7ThND5u!V;gCUaE_x=QqWg7V*A}_CUU~aLQW_*`X4FYc=6bxfcZs5h}6*Pz_P37ml9|v?O|KdDHAo}>;ryup})ax(7VP>yEz4R(6EJ37ShfuFiD=k*7tqKpERk}xfcu{gS&LKQ_GLeH;OmJuN8)>%Mza0vOp}rlvW+I0XNJl%WB;=Kt5$)b|7XfcBu1Lbw$?+y?ixEipH9De(5-3IaYq*b1;IRU%`-S?eMDN`{FYPdr~ba0NlAD_<@*b?kSU4x=J2ZG)(PSIdxRb0cCa~F?WvHJNMZJuWT@3&5@#eFgpeC4MFU_)a+X(Ln%=7o;=08WqxSD)MaW^dNg{T&`|L;K@xF8RSd17Bb*;EQ9W4e63j_}>N9P`S_fpm=>&Aq7iDj$=a?AFZGsLlZ-Wj^C=!6cA<_~L77*bWBle6Xi+Sicz6qU#!lgGwhoZZFLpT&gwRMoYivp32a*fnmqJ-(0iesXY55TbmVw$#e&5HY=_kY@GgJN(cr*Lp(VkKZHxY8qnLy|JDLEMOtmsYepM259hhya`#h!7NK93$chHrNW5!As#A1ZwR_0D(FG82I5SW&tgVPb`FlX*8{5rq6FKpuehh;8s40E45rB{5?^dE@da$<mHYQz|hg+Ve7%Or-f*T*A{P<H}VFh!PBRikzA_!QoK@VIEqm-B^?_mv(8vK5gjxkuw)zcgmLj60Kg4M*xF)kchu(S05Bd<+8zfi)oi??hg<|*E#ieVCW0Tz;9x>HGS9dcIwV=l{zex92v3|{!PS3zRAB1s%KSWznS_YDti5DUcO?H8*=Ju$qxY+o(<M3U4IzT8j`^_`^6=%x^;qobBB*pJ5<ce&6}=l;8E7w%Vm1k8cc2E(AnW*0y++r1<N?`>7-84<7+_vmB2p?Z#f{Z@Zu)&&$1UNWl!-{8w@MgeZACFXT1#oO@~__9aTO~rZE_*aAAB4v(lY+0S8+G&)h#snS4<ca2e{MKbX{VE#y_ZawqZNl!(GJ5O^)b{M`L9NucQ7K5ibIQR$YW+<-MKUvN!JJ$^D%rD|n#0#9JwU&kDmECh06@u5kL|<u378N6mXRT}C#B2>(_ZEV{L0o_j5pW2fogV^M?)0?T;ovS1;NF$wnPi)1dE5}K(+;Lgj2@Y#8xSPtx9GN&4@<A;K}G@-+bq`&KTV!~cnN!;vWgIb*gnx{{(<fvH$m(l@*UHZ}yK1HznDxYqr;}LL4RvoIeO0fEIF7deCbn^BLKb~gKAErs|?q!W@B1=E<OtKR{e#5o%33O~}V)_a?l3!+oe|#~pa1XDjVxcOTC<?#0kR&RQ4vf-UP%$WqQ-oGAlOFS~nQdkt<jX)iWsHUIDILY<;AKMor`xiaB)y5nf=WJ|PXraCS~e64XsXKzv<+c-Zex8th%74`!7D-JFgu7`GTzE)7fUp;ObIXH1l#<uI<n>kII9-R>7SCyd05a>(Nylv%3g$?bxm)z%Vx*DI^B<<3c;mZ0>2@R^pmhQLA{5F-oaX9luH!vByru|l|*hB>rSIyxP2EuY-<($6}6HU2>L)<0KM*Cw$(2$fN%=RfO`!c_~P$)?{8KJ%5;#)Ev8+B=}?_&!t=$UTN58l@Nz7~31M-|nvD_!lbLN$t9T3V_UWp$k?RXb*I=}Fe|IY9=#DV>ro>-Yk&T2u7IK#{1*gW8y!}>?sWqupj6{CA;^~{Cad4JEsbey3Aqi^9@+eat9jL*`OdnIQN)Hm79Z`4PB`0y+B9K3!%(*qM3TjABWxze@``yyzjQym#7>{pYEp`CwEv5(q@YRH_0`b76kR-`55xRk3y67(+8~}LL0BmBLwLeevpS$aB_kwCwVcu4q%{(%ONCP<MiwT@G`E^GPF4zF0C95ozn~`&B1Nm`;xD5WXO>DVY8!VQO*DA8ErKfSJg5~Hdsq}iv&+DQro;5~}`uVDOTJ&B3T4LlUb+Mx6yAjv^=ZCcPGs>U;);g5>Lz$3<da3YHELbkG9F{wUciQ(kvt1@+8jQEfK4rfq>yMd_xRh~Tg%5vC=hGNrIm&UIN3|y2#D6I+ljt9D+yC>YYcK^EWJ*)FY^2ol{e6+bA~Hzo8?o;=RaFM`9f0(Zmg)4l1r-c1OirS=6Lu5gMhwrxI`_2r(7Wjqm=w&Mp^vn-O#tS`nQu{CiA6zX7_1EI_o}4?iG(#^7;_51`eY6n^NaF<^LvD<u41EmDNOfKnJ72cV}Xa9%?x|D0#UB_Z<sGEQ|r=o3IKHw66`2E18R97FpbkJ5-36ba@U+Ia-k8*#rDl;0S}c?QFs)$%C*qHZCFKPoLcf%5mEdQHUcH?0k{u3DZH6*dev2gg{~IkZ$tS@b~UY>+xn^aKd-2oTr;KG)C)DCqKA`K6iW=oMNFJovU#5rx@4+ByDU)1%mVO%HfUi~UaDFfL>|St9qj^iJRf=><iEA>x<@bjU{n<G!HZyNCs9Ly8bD4)yOtAy(iH^r#c5xBa@r1r)j!J*?P|<z3dw*o*5#h*uxC8yV2@LlWz+Li{nJ939(#%VtfTXHuAC|j#l93$`iUzd7}oFU>%!A3Y0={7+M+^<AT0hd6ei7;ciw=8472p*RBQ_$vLobnUe)TEJOI*FBU}T?nmEy_9CUL2DgvB5Ytd^thKJ{WVU|gt&#ZjGx`j;?bZ>F?l(B87p4GUNC5p47DpTCmnsCNlhtVEdBqacNQH-u=Q8y<A9)V$tCZr9yo4YDnQs*3}=r`t%hT|eG!my2{3L8)Ze)k;tXh~-Nf;v4(BXhlr!$Dt&d+-&jMr8fl%i(;hA7~BsxX&=bK{~wQRE<|f3n_)MXRm_t{`~E&Y&)~!hR5ezg0#sNTskl4T%aC%TVhj4*^KQ9ML|bz^esHGKOE^%HP4<`LOPVcu=Ne{xuYYZ^0&?iKpO-Q;4@vQK0u6G;8q(fvxLENaMa!QJdR5mB$Fl!S2A{;nbxH)K4y&$xwmHm3EDgXWmEc6Uwz*^DF;7y;4pWVSlTiirOkc()MQ8m2+&7Fmh^Hf?C;FmU{Rpay%?EF?E)V7Oilb91y`;v766gQs|Y%JuI~IfPy<LyfeDUlnTK$hn{Wol0`Jqa_L&MpT+ZbyCkafPm$tIzYN4_XxJ#(gs`)KPd45cj%C|o&An=PEVIkGWj{Tkh=^WgHELD8#k9B>XJIyDC*+)~obzgaLXiFo*W88n&d4_v&nNx&>9+=W{CaRFY2<+lg?zGlH8w5NjQr%ZWkVbhgr-V{ea$BdNpFE<kl|nzv-L%VznqE_2B`O*90W3(k&sNk9(dQbsV$BV-tzA+h2u%{#63}AR3FD^pL)xYJK-s5hn4NRGD-ol*`l&PGcE6ht^4e}XeV1|tp&K6JbwF2H*;N52NLU*+h*`k+b;eti4Qp2WkCk3Oi1ICH$K`BO;`Xun!bk-=Au%u42tQLzai^UMh3CBKa7Y3~%1JQD_an4&RsKKQ`9C!Sfd}(7Yf2OP1g2h$j^MSG7t<c8KF#^X1>}WBb|{t7Jik#Ky$0Bb?S@WqP7?O|Ofw~tRgSV^z9svsT|G=I<jm}lVzSsB1<%7>q^@5+AT>JlG)J9ls8A#uKD29}K#o(`VK%mQi4qoFYxp!-$NzwQA?yyR2K!dv#Vxi&yxj5EUBY<lyrTF{+Q$k<kzo?n!E?9*EGf_KUtNCxrEN!|+)r9_R%qSU^T~0eFXtx25QCu3e~n7KOvuInNc45Q;$f>U_l|@@u!8U{#ChRo>#aQXM7B#$Z*VoSevzf|2xD|DP%IEBeE5_haqflh4p~KD@63e}0*swXC!&Bv1O{18NMbTUyD<NwusIBYPy?wQ{yA7Khtb{#wefApf0><ybwbX7ki8G{H2MupR%gRwWIt}hm&q_)fWKQL-9b$4B}$Ybp8TdtFGeI}pa;Ej=&A_cc*f*zV6B)0BDfKdl@0=`akj4FClL!tV&0OpRs%$rR&>W&wXtPat;Ttl*+L>>HK0iq%4}f_amnfZP;3X@cc2!Rxit>DW4vAFU>TJoi^xVd<1+w-mDAvwPrqHy=D!A0_Wo9WY`?6(J2}^T4{mXb-2hdk^j{a^0WX}3;O8|X(9{;fgBlZNY;z|0_+^m%ART~K=6E`7h(>Pp(9P|V8btOZfQnAy8(ChsX{rp_0n$PbEQ+Jo$c5V=0C~$71Sr=~zEajtRdE41C^!nVOKnm%x3@wI{DSA%_j~hWE)X_!#ZX}9SkZbMR(V%SMvyOC3k)lt0zTkzC1Dn#QbHcASRj%fNa+u4#2*G#LGZ-dBm|Joz|@?jZk?n*zgr9>Bi(6VT<jsdA_TC}y%qWl9#Y>v<DL#sn_r0D;$lz>ir1nYmwJRTI^^o$62K63pdr9@&5V#Nfy{Z|E`Uh&Y_R5Rq6an8T1^yPK(f(ex<-`ai$BX>`Ixj{E+;{LOY^|kQ)hTX<JWnf9GIjPL&qz?OD16XNpKc7w*jazJ>-f~v40LCRzqzWn5_ri`c;g@juHy5UXXV4d+YXAd4T>G-gR<L`wHJvXqxZ;w~#e|dZ6kA%Q2g=_4EYyhnm*a?czeEMQc3$*xzv3(8UFu2+uTSwTddyoJLp0Ulh|!@gW%3>+v`>f|q!)IUciv40pXEIUe-%nD5vQL0@`Ad_?Vr%11t?=p-eh1vuajS7^;B<+S*@e;%rO-|GcjZkO6mmuT~mf*I#QVivMB@E|2>4F7ZOmSqMkGHy8m0sS?=lV>OOH%IFg=jf#?CI7*Vn`O<w#)DhI#L)Ze3!`_*k}%LPQE|LGg9j<RZFn;9#|2i+B|9%Rmsla5uz}P*@4U`HzP#NCQHslc*@{0$g5hw(-Y^4liJo0cCQ3|saZA-$KHblSKC~><_CN-?uKBxCe*&Ou24Nm@4wGWv9>28;Ey1c#&jtG}i(kV(eZ2w|XolcRu)$-g_mYLF!;Jhssflx?(5%>|#AY^+{eUJ}AB2X$r(^w;F1?GYEfx>E?4}w(tl<cB%{-py1>glTa?k*Po^?oZdU#>UPHhE|v_lCj)*yy`?#fneYmz4YSXzS2+;`ESjBxQ>?<liM4MJ-2WUI-6Rg$EUO>grfY_J9z*>XfVpZL+cXqBNI3?{{F6DE}>`uCy+CaKHG3t53O1+n=1=Bj%)VRW0@qI#zV9s@;Fsh2Ob@!=vIUKDh3+c~50owLV*i$)vr3c6-QqL!6l`$7tw!?VJ-`l8iot7PSqLaZ49X*mw=1O_p*YJrcKMQ=~bnN3hUDTr2}oE}36uY<LeP#e@thpsppc{`qyVA5)j!_ihdR7XA+3Y1_pci>qL*OuVwOe|RHirXIFZj=>ddDn*MhFDYoE$6mpE&FJV5*s+Od;TNF%4$p_$;|~-Y>e?zd$I(i2R<$QyiMRBX^nLM`HbKbI9no*|9qg$9Qzcxrq3FX<i;DdH2;9sB=zY%Rb_R##F2lQ<0qZhnASX+n&hU|I&bW9Vjbi-3=sg@1Cr<jjA)5V!DqxNvqn4`BoP>a(L%2lIXo}lQ52NT3-3CiHuyzJ=odn9VTR<I+T?Tx6uLHK>HKL>R!Zf1C3wWG=6QH(YxLz~_ZDtO72Nv=9BHl#KBi{c`%b9TZ_y=#I4GAseB&F5TzE(oxOGnC6eQVRTTiJplHCff2GXU1jl8M}oTNv!OL%TdVPQJW<K;MAOHqjXjAaF3f_*FuI~jG?svE5OlL?SJvDCo4(e%xm?K|iyd}3|bKb5in<LXk5OMh92{Bj3|ov87#+bYK;LIeSeyzQ9UuYfE^UMsf}x56Y;ta<XgC0yBf&<V<D0n~FCY>i0h$dO2A9f)-P8#Mf*eoRt#MrxfUpaIVWW@=mRW%7{5vecz4zX@AcoZocv2^;XM5xh}Yh&c&hqsbhit#)+V0F@U~BNJWb;ykW?KwXbfvYF|v?CW4nrK~u+T4Aedj%goAaOa;7TD_|UXf^A?8sf&dR$c#pq&QUfxka`g>W+XD;j^UJ_jUm!0k7mMQzqNnaIqM~=)7(5I#9_u1i+Bs%=XsueE@YxxItq(i1G{d57Ge<QYMy6CVJ_MwvqByl3_BprMyL-=X?+WfQ0Y}XV9l1=VHyK0s$b+%Kl_M;RSRL|64ZxEC8aLNjOf%blxjKB{aY$<K`%uGeIuz|H$79!zB;TGI9JjDGn8qyr_iks;1HZxa6fz1_yxEO*=MQ3g#9S_nV|gkrAI(GaC-Prb@aXB2~<p@)tySW2W))>elRW>;P?}4yq%f8+=s+&hqhM@dJh1P(_2OR{-E-m-w(2_hcl0*B=gYpXfB`8i0Z<DV^JBV^_YXc4Ev?!!_N%jtY{Cn^7pUGg5@s5wyl}pg2!=`JtGGWqKd|2T=Jci(l}0Vu36mGw)au<ZxNfp#!vwA6h$vm+~0X#P5Rk=~py^+8~7!u;6_6P7Zw*lyCLjx&o)EWZ^e<LL>6YKXPD{-vM$9sTvk2)TQ`Th7`2r&sl)pal&dxbTZm4a$^o)y1l`OByaHK_?lv;|3<^GZ%*Df4>`&=ukMZ0?uaEOK>X=MJzbhR&H$tRfK3yn6Q+n|LVqs7cR1N-cEF5y9_SmyNNg^(cCkTI?37(o=U?H+;KTSMc5TB58$59l>UHEM0vYP=@fCE6rwc6=bB{&>5ynWd37u^G%^S|LXM6z+yJJV-m*<%Yxl4Q|T#?`cp<Ugkh|+zu0MDq9(#-K41h?<-a#W|s%ndgkto{f1ysvQ95ZkmfnB!RIJrZBf7v<)zvwdJ_x~hd-RPTf0&!CDQz7T<EYH9jPP32u6^ZtgMe6V<98-Qh@flS-_Z)oJ@S}1c>DHbqThu{WQ-C;z5AIrg&2RM~wa~&m+1{&Z?CV@r+)Ynsh{Rh}F;rNf%9IvT3Vyt{xu!PAO;RgQD%#j$lk+jW@rRZ1atqYW<F}LOg!IC+J`+e%7J(22nuq1IS+AoKMTQDzu&>}_W#*->a9Y}bxluu;Wc<o>v|GbCmpIXUqoVC12t{s`f1hG`(l`8$Roma?EuSA4bwmHx{^{TP`rki&hjW}CbeWD$`?c+zmeom@UMxXKB%7vQl5{wZX(3>a+CEE0uI8~mogfX%YH-6Z547CC#)QhG7p+gSN2prkeu`77uAVgOuF1uJ`=o8HH?r@=54lw#@swfLAV^kZ&Nw_GB**#=mpSlak>rp*YY>K&^n+IUHu34+Mjx&~Q9u=R&CvVm;yY5tA+3(uP4wz;aLjg0fo_Kw&^>HZM+SGs?ewU;HP?#y4V;-M=(+$@(7B^z8kKjeVD3-=@o$5UiH)#8egS;0|0aCwK9WC^RY+`pMzel<6mC5BsO$uP3gAYQqOp2L|Wdd(`F^%PYS^{d+ke3&VK_hFz&6`crlng4@n*rJ9NSFQ)ashWjIa*>vJT(6<RJ2QOI|XX^6Ezo&PX$|Yky77Noq4Auwe$lEh%rG@5LBrj|I+!5)sV$j-P^Zx&xJE@r0LW_0g3uW96HM7R!h$rwZdAzGoEIeu&o<nj$y0{6OYYyc|UD>yo9vrQSoVRmJ}&9>$40}nIhDJJS1%#2953bs(fkw{^yM%x2eb2fu!?~Fo1U6%L=RN_kwrA)Sd1UW_X@f#dXK~#SG9NZ55@GR#WBb4Eq^&;Hc*~bSI+IU$#Iswr31S+pQZolybrOHr6<!=vK0V$8D%OU(TNqM&XYGLPa4htPVtbU8THvhpD-8%*?Gq3xXt;d@OyM{|`7Gz{eRb^sm_1U}8l4cZYA5Vq<84WIWM>%D@sG4)`;tJ0nJj!<-)@5+Sh*C)WrCYZDdOf76YI37KB4z+si9M4u+{r<VYnRh%Q7Hx=3;QU>L*u8J*Cz1Oq_U!^eBgvu=ME_<|XX<CfICYNwaIS2BUQI}Q@G|XjEl!~~?>2w9s(~}-rI(<F=t3M7Ir&#a@y$V@9au4Ml(Zq-N4$^X%dq4*Tlvl!TI&U35k&dL1cf~B+UI!o{goZYH!N`nHzVCkGE5n*LfR@7yDlgb70l9!roG#Olj%h<3UAD3VOdniZ&?l1)d~oL*Gpa>OZR-CG7~fkNnw2}6_Q#;n`fDuoR|Eou;*yt6<WF}q%zjvh;RpbXB4q1EtF8C=@yiGK`=!=d3|anQ)R$MVx^7lOOA}l&B1nGE8q+)@iFScW?T}&sY=z7*JCj{pPD|jE@@)W^8pW_B$_M_ay6BlVvo9~<T}&q{?B*xU4gbLpK|N^JL+Y3P-+us+h7Eb%PoS?h1N)R*fTKtD_3gBiV`P#X#E~sSvO6>9;|B302y`@9DAe4IA~>N5ofMLZ0bzsU|DcSEzC*3zAa<azQs+@poIL78%L9j$vDP?g2De7u1g&;4YHW8>zs7Md@0G&L3mag>EN>uS4`%<kiUfE5pb%;-ApOO2e>d5Oe6CI!k~;<GRuI-t467~<M`|*f>4hv6*N%7;=F&B~C^hOa{!^U)B%3?dr}!_^3NR6+z1=`lH38NmhN4)RduV#Qa!<t5538&~{96{Ul#hD_=~Hwi_P`lWkzdo}A6Xwh#H<>L#o@h~cDnzO6h?^hI(vy6qwCv*85XIV)~b<eB4-~kj}roJubTPk9`=A_&}HSqbApy`#MRx=C_y-%g0)3hHO5JEAesNyT8M(aK=Hld4alY66-|<U)4qilBO!}J=d)88qvBJs-VPWWit^p$wbDx<FD`<xYAiToxx`mN<5wz+nd-vxM1d#Uig)yeFIEGB2alru$9w}3YDzAKOPH8fAIW6p|6d~HCTpj&<AgS}JsVaW68#u~6>}xZb|s}$df*LZZ2(v9aItJNuaLimND3Jy)E;5!cr=i;mq>x+^2AO^VOYPAk>eSy46lBViv_cwR9@6Bz79dcIBgi%pXec|Y(AAcqFA@u4)9T~qjRb6#aG(hl5?rg?&}Oj&9jgt4IY33=s@O+37*O-*Pq{5uMzu}I|H+6|4%$d=PF21!nSyQKb%!Fqz(-NcrHrghgf&Osdv!-lB6iTH|pUW^jHNXuc)OD(vt~&@#Fn~BN$DC0NF3{ZxCmh2D%~KzyJ-uCH@{sa4^|v`Ab`QW5>g86W@nW=oux>8XGVAEwtdI5N+bH5?nA14`Xjs4$M*vDY5t}Rq;-5YMJfCUZp2Ac`t6*B=1lpI<GR0gobhZw|wkm)xhEft5w8FjelW8s~V(7o=i8g7PAJVl8q(g>3rlAB`4QSkPvO*fg2)Z!7}TK*(Yg;wBXz}Fy`|bAF8*iHrp|<5%|CJjp`LWA&kzXk>hc2A>TwJ1sgq&_adkd<Z(VC2Hn!Pi1T|M^BDd=tk2HmWf4v;UQJsy$xk(3Zu>A*%K=wB!Z&HaTc=m2{aCrvE(JY@V@uul!OJzA?JNV&Hfo?fA7QzSt*7>JWWy0ZOke*t92bED_4tI5H8R`k$W=0mlK6C)dhsdKb>KN!x1<GEYM+gG>U9_9qa_Z*8>J&c&3c)s6hMOLE0Klznz<Qp{jO)b{I~Py2MA`zKmcVyH(Bun$IWP>%YXbcqrmW?d2^&8&~_%q)kBj)z#%p@Zz%|;{mVR6bExr#lF)O8OB9`ibxNc8{T|~*lk_huB~E5D#%p%bhMA6aPN{4kM-YZTul<!9`u!5L>_Va+Qb*yF4QUcZ@Tge5(^Hc}a&9m*(JRyv8IairhYb89Bey)VJuk)Ba>d8gj|-BMhKG?pGrj0&5=X<GkHW;T-j*KXd+S;2S5Wb)HiGW+ujC|lYykko@Y*XR2?zz!CeT7m(dOBvSX%xutY#l>vFE0!_rM52&7QnmVw$j?2io7PFz-X1=qXxM%Z1<wJfdr$rgAO35gnvbX)-in<hF6oA!HV`yLSSF(T}Fgcv8i{2ehq7z|MC?N-$gLd%SjqX1SvxXLQz{xRb+hzr(l7sZHHI?teE3xegjjs+{28^|i3q9pv-p;=sazr46QK*zZ24bUgvP9{?0LF$n>J8*8r#cdiHp-xbEP%n2c|0m*3kg1WYS{Y*P*STp2;bmyFqyU&I4i$L!JC_3%~DX0=FwMiB)3J3OWy4_3+`gvjs{c`ZO+Af;~ts0=M|5CEhJgY0;uvr6{FPawZ%++0k1bdL#G?-}_@Cd%EgT5eU3y8t!6QNl{H%4eVoY|ml!NZ;{xtcYc2R-A`5xCqSKRM8qjPau`nXd^t1QP=P2u8RoDf4VND$y+9%WetCR#ZUQDn)Hi<az~ccniFLIIgmp0s?B6G2!E5>hv@l4{yge36m)iRUJ{lo-<dvsbNvN%T4C!le|Wr@WE*1|3D>I$a`oUrmwQ!${4+lGVTi$Du`rrQy6HZ<7Sr566r5lH2jstBQ$V$To%p){SBv6VX2(JZWV4aK3G<L4bpEk+<1Gt4Mh=YM0o#5IRHe<MLJgk=NuV9OtS~ZU>ndD(wb)+MfD%IBGUF9&o~_3MDma66Wu?%t*}D*oSn%O$(mjP;Bdgk1642%G;MOrV*i#(Z_$pwkZ80{t2~?furkc3Y>I;!{qTuJv7cA2TH7LDBzA@X=Q^<hiQ_F3fvQ-F=uG)nD8wVr1*JD=FfR@vSTPhI@bQBC83^tXd_#x<BB~z_E>--SMxd`3Gm-C3L1HeAm6jJ=RWGGSNQ>^`8Y%=yT#rH#4W$b%AvdD>EB@kG0b41Y#ko}?S&ic)EK?Nnzi5nw`dv!Qg#N*gaN1p@0LOe!+eg;qH1aaP1KxrMFM=s>sh#yRbUw!P?FY#be5tN;cuwvN7w;R#3x^POQQlpUiyXnnu1=fa_)+T7WmzM#xt}wk{NFoi8D4`NH<&v|rA8MC=BY`-C;!3})_s?IE3E=k@=sBXK^)r4NNGxqyF4_w=Ka1NZGy!B4FP>!F9*j+E*%x>Js~EEtobCpt&5K~6t>V8_f=+kZe*)rVrl=!wBh^Y=60yCs3qT0cI`<@*44{wv7*L?*nOl&hl1mMny@vNNH5rVDMFW3r(s?p!Qe9^1SWj70e?uuxe*|}yQq<)9yCx<ee*Kq!b#KqfeD#M1nPKoFs=GOWeO-4w8(WRW(ZOnDMYn*TS?jeA0XH<C5%-ly8{$6z}x^`r?ALcsfY*<*3tiNhcJ;Q5}GN16KzUMtzGIx(hb`L98&7Rj{uKJH2Tzw#@-LnN{z6>>hsOQUSrcet=hv&4oB;k6y;rv8KN7p!X0`C?+cT5u}P$}#@}Dm<EUpL8MAK5EM!8wK!_$v-#Q8mNc+YHsV55E!e|$ymUaXk`M8@7i7^oi`z2Tehvu&;GMt4D@{h#xhW0UlLuQRY!@DaH=fL$$4IDF{R8Mwmjd}zm;{Dy5x=!ZAZZdvIn$s{oMmvr{*VKx=54wQ308jJohvBB+M!Q<A6BUkPcXPjwWQJ{Q6fG@l{S|CT#M`q1rFy<E)CB57PZS=_8!zKBRACb9`6|n}dFefSF(ck2r`|-$MjjL8b?@9hv0=tU$kV+#P1vq4{-S%L>%GLX1yYxo3P}10U9SL|5vwnL&$!4qgaT0qP{_H~)c1#@P9A;E6_>l4jyg#g;We$PZe?E42{<+DL<ba)9fxPUiD78#f6j=-rsv{tp>*kja)wf#-&T>SJ+chucDjpJ&fIf;llpEaFYPcbNgwAOeOP9(0{hSZ7!0fWr=HTF87g28B?x6(sXlzJ)w0pPDH9HND4N_MGC<g%+V#nxtM{otBtoS?l=Xn5R2x(5MJmDBt2L%Tlx*RCz<YD3IjM0`&!fACP~k1H09~6Z<?KA{QY<IH5$Bt#^c>r*NPirXC2|x`4$xklp^r&o*>Vzk(6&le8>UxR*bxSGwT^SvcV-4ns9}<W7_kho?EhSk4LSIj(nq;4?Jf9VN|sadQfRt)_-U_n8D_()Hj6JcNpK%1f%Fh3@q8=>Jje$8<+XY6FXoH!BzP%dO%J-Ypx5MeAF<W-UM+2@=YA5KzGTo2W<~Rls)z*yMHVc)aT=YC0Tg~);G>WBEtSoL|G#(x36=rn*CPKn@4V}3p%#$CVb%AbK3eup^GJB$G4I}6)d~9c65_?R@0uJW9VH3xVS33$p*)mV{+!5_KS5*~31i&~baIX&cW9BlD?yAJP~w}xQII%e^FDBwMtO+|^<oIL`J(So2GiK>(DWdf3|_oViqXu>k!!*3C|h8Wxi^FW!7t=l`QZ;^2_D1^gblS*w+$@|Y!~8u2i^B&M#kd7d!%4k1sE?0e@BS<{<`7Jd%CbjLX@f~2b?l<+!k#yfa43m)xJmH&_t&<@GU*sIp-sa>qd7<7so{lK<WkcQTnd#E3KM`imqzvpQOr<n5N(&I(iM&M2E$u5FKv=0T>EIx!chtrvWID=BkBkd<KaXYh-4Qx>oCZP-Kj^B=Jd}Sg4xtl|}ocw@guyGd9=e$cK&Ka!@bZ;?L$siqw4Mi_2HBPqemfaF&S<V=DOHgI$7D4rOq+_WuK4)=AIZXQ_L8*&3jKG`I%5=6AV2uG-^%Z9se9ahEJ-$VyQ6Th17?^2s+Sz{GPC!kw$6_dHPJEMrF$;L<!$MkH!5%!FPxS#RI#<!C-nbkr;=5t|Ml^i$HD`eSzRI3+}jr?Fm7f3azT`Qv8E#}X?HzRrz$B0~tnIRT!Cnm~=YSR?x?vAn@^(g7G7An9_cfD4WQ<_DNEe1D9Z>bNKsO`)$AA`Wf%5kq3^YUqK-+J;b6_eymCfK-`_jSAEq30)_F;gS7~cJ8_D2?X*Bi)!7`vUo!d(hxIQuYU(l;@eIs>KBwv^vpW%h{W<x-44y<6wS>0{+@pmG$ZQP@FHvqEq$ZpEC+B8cGjYH4lU4}%|F)%@FTSpzISS8$Fd*Si(;2+C~3;;%IEmoD89R}5RWI;!MjMk2xm*IGJPH3fQ_1N8uAoO$u_&<fUsw@MBh4m-i=l$P{vyYV7g<X69?<@r6TM;2r5saU0ZN^xs`d*5W1S2i9ys&W*@Ubp%H_JMgC+-VEs2tWKb%t+*XJ9(?4d;NMW$7Ckho@n(V#&EDkaz1P%WCc>|xjy@wUj3?qe}r51BO>o#+?j1>n3MtJ>nX^wxms=I1>d&WiC#w|yO0#%gquf<#dqJz?$n^Pcc*@oF_S4CpJSHjD}6q1r<OE!uKrftj={XVwrp2xO`=?(mT7@9GOsTOVZ2EqLrssGbK?Sy#{Yvq)OiL`?Xoo0O>EPWTj90XX%>N@u?Q~uDwcPUxy_a|Rq$+Ch)#IbW)-li$8JAp){WJ^Nd$t*f~1u@|tL%Q=&8fu6y;r(@szF3(|wA%Vq%tM$!+Iq{8E6uo1notmiNz+2u{y$J0SCCK!esuU~f)M#3Wd+Be@kISGeVtqs?9*NnRku#362R|1Ek2*}%(P@c(+LAa;9zzW&6owJjGHeNC3}(G?(B0&?E%oWgGK4D&FSG6%=~<&YI^|^0s@#L#UY@}veaHcx2^O=Z?1O`P8PaNl^j2zJP(^nb?p{ty@fyvTzq40lxJ>i3&F#=IlnI*or3F>7&7Tj{s(a^SLs6Zpambp3FZGilo3PWa=azY8Qy`25=bOoE$Dt?w(W2aR$(K%dppw1&F2Lo?incE>2h8)v#sk8&&x4{`RC9`b=6NDM?BJ=1V^v6A?M!)Jw*f~6@o|fsQj3Yl#w)H%Ekn+OYaRgRHp-YGGDI9N_Na~`$?-KZJ_Oq0`A_dCH@0QE{_VE^i_QhS>qo1%+K75YHn&udZmh;!*3j=V?A3@TjtAM6lg-xNH^3tmQ=vK7D;oZJ;RB!O`&539Nr=HQq_^13yHpg@(odyIdmpYaK^zno1kLAa@zp!O54>qk_>`i6x?Wa1NUT8iV{MhH*g1Cv>K*3^ady2a6&ADca?OwZKz;`++)z1N{h%tChTHjJt6f`xs<f~qf`v2_FCuRsu-#LAVVZ9KwteK2-0q(RQ79gnrluY;_mwmI5>*1df8AY^I<%S+G~WwL-^#SWmyl*<dFeH2!@*Q^Tg`z4&F4K60oShDkt=?{ti--c7iB?_^MWILOo_y7v6fQ1D*Cl1}`eY8rh}9cPYnzU(_5G1Wo_&iUCvp`Y0sS*9M(9%!lVRg!DoolzV1QOR6PdN$O;J+Qp;%0nLKHUJgi*vFvk6R68KNZVET^MYLZp6Iber<H@N;jCHcmZi;gNr?H41`A25O4-tY<+>ydBOp03+S{>ln(voJ$3AV8zq|+aDP<<Sv<7o;YiFAC)0dxL=t=v+JugN0(;Vt(wh4CT+4sPKMs1>G315)f)8ggRa_krLv)GW5glh{+D7rr%E96>nM96|Vv#w+5;HhCatlneE;MC#@9?A$F(L|poQ&?w1(p_Yk}5a?yCgZ{ydL-s{ZM76B%7b1Os@?J2<tr1Fy;t00o=v14qe5k-OK`}bpz-5L@UV&@}Y;Zq6T>BblQHTxF=TKS{!Tt^pM$M#3h+$=kq(@PNP7gVQh$>3rPYVPSw+!{V{Ki{=`$1?(mNA#v*%;`_&V>d9g*aoKfj%I6#a`^120DxA5eD(G{}4{JyCMv3*L^|!;*0$cbpg=Z>Eqdt)7ma*8kc{*-O@-Ru8t!@3wDPy4APDefT}r2k%v4q{eI*EEo6sMFQPI;(gr%3<jR6~OOTEzcp>ki-l2E$1m6nmY<VIU^D@X5efDOUM@WckE@jFwBLp*L-H`O=#E8ZprElQ(qQ-?J>M7A)|6=_ciJ<qm*hj)<&X&?K8~MgtoC@dh0AHwIdZY(bYk66;-)(@+x?(<F_l~U!<xJV(c!n%|rCCrAItN$G*M)o>8YUvE*A*x!wr&p<oxI3u3KAqKzrN3-N9wfj-LLC3nYJKePDt;pAe!hdouEDfndtg7$!IxHloD@~<+eJM{l&jkkA?zeIOd1P?<U}FN{$nh3kbU(+vOp`E^+X$Go7%*Jy@Do+cVwiP1}FvmJS?ypD<xsQY4i)Zh9)PL)ag(Z;q7uf9woorV><>B4GifYZ}+Avw%UZvYnbuqia6E)9!-41c_T#Q~Fv@K`3Ha;(t&7YXDL~I*diaOJxL6A>;zd0Es{c*3nqE@Y(TDrpkKa#p5hmO6k$%rks)P6oZ#MQ2+n35>PK7t|Vy=#n_PAAlsbR!>v**-$k?b>NlqMCFa^M+Xh<w`Ze1ejniEX(6V_7&m&NyPByc>Z4+K~8f`mur*otH&lVdY$ir>_fDDwUTCFLgPXC&+Sv0U&s<wwyUg=e&#5M`3c((Y0WjK9QQ7TrGIi1qyUlO1ja$9B7A=dK6so^tlq=+32v#MnFNd^Gh1fxZS^1e-6x9b4dTXUwvcjyoGbnN7=g7~H-$Z$g*JHXauzZszoyk7yPu?FJms3JcY3?+rR9=w6d=T3%Nh=Fjw2hu&ewxCiU8%e;6yy$#`ypMUkr;ezh0XSSBO;K*Bv`b@reeE4>jsJ+~jma+Q%UhI+Y;(d+$wIoFyU|b=O8-B_e;A0WaOd&nJl|%6_UKfI$l>(5%4AqIbn;(8`l`<a+H~#tHeXwt*CS#1C8j}svI(MtoXt!=x|8%WijkcWF-e?_Ay4y48P^b(^6XG-OFXa$drvz7w>e0qu=(H-6ksHQWuk=%)G?GFdKii`v1_ph0^PNUw-B{)a%NX5-=z7lgWuy8bYuX$75Mv>)^-PNP2q5-dyEyw$N*wSo=HN!tw2<1@J)@-Tp)<`*`1LV{zdW)^)g8}O&TLih6$)u@-`jse3O9w{YS3jn7b-qSijQ^Yjz9;MC9P3$EaS6%E_ae9!xLFcGNR5QN)K1EjS39OaahH`r(N98#XZUf&|9e2IWAmS#+8?;<KUc-Bc<qT2pw<aK$IN4;hB@jVN=)Lpr2SOX`gW>H79>T-sq8s51JI{&o=p*&3r}(Wm=j7-NsBzHIhxUf4T7vD1<QGoU**OB(xX$fo7Py|bm6l{H_5H$wh3k~g-CjYl`>N8#tIi8$bhs1oZ!9tr&fzpKT*;Ybpesa1Z~iRL9IO0XGGb@gRJT6FaC<DVUakpNdsjgvNKY@oTRbQERk^?B5qgMkUIbf3sCAS_<Ra)~X1_b)DG@>Fj!`9uH2Ol2q*30D7m&VLK8nHYPnme9TKt%4<sVl+VP04oW2uF}`88O?#;N=McX)FyzG2ihRBN|cs-GIToCwuw8rDL`^(N=5!_8GQlT6ymj}F$9xA)YJyr4Ox~mqa<pcZaKuP{41~#2D3a*DKRn`aKe<1Kg9-2M>A!}QVW{4J3imFFc&m+TVjhhv7{sq_Y*m4O*ovU1ks<z4D?7h;y?=!i{&UeI_$3hrdaXghwlyyP-47{&v6q^ybP>OnU9W|zr_^3#INcopb~r%j%rE3${z@?9J!UBf(vhT<@I((91@AIIt)c_ptZA(J?-ATZFjLFj&vL8hdu#jsiw=aajhHV->bg@(mB!<=$cfmzA+&~+v4Kx6WJvU2C!QIfodCx?G(ddCn}-rIFe{yV?`t&&!pX4GK}cZHyaOY5L_8u<%=pNr|~J~TF`j>PCH=XD>4T_xU95wV?Nmm6%hNp1>k%AU8|NqVZ>(u>@*I*_*GMhIpE>aiX^UO;(>y`X;QSvXQ=y2xQL9(1-WO?u>bYn{coQ8fAj;vy=K(yzeX#-h0D;qc!2^?<r$c!))FkEXG_B~i4N59N5u%L5^tS|2Hn{zzWEmwy)YxH3UJ)|h_lNpNh-mSxzXryp<4n}4Q0dgjv+o%tXl~Uj8979H1c5+c7OYxU%`qW-8k1I27#14r$Di-Zg0rj4~KGP9sLfh<mb|pD!0slcv4}8L+mxT02I1sl}VGFF_Oo6z81oU_eSsR>OLUz0W1wftCAG%l;RcysFjsgWhE?mH%{9kGhGBONlpexV3%YO)0{M0o-hO<>QI0g6=ld1x93Ro3o2rU`yvI65_v^w(WEJLvoUUE0m;d9PIYYH=5ax0ZMCLjB?ON<0mckYM+!Xs3KqSk0c30M#933o`T*^H)x(=>X0_p|%TdVz4N5#gh}VfF=sioY$>maQ`SfQ8`g{oFJPxsLcUTj(%ZLbJc|{l%aOAtY+`x$75!_)EUZEW+?1IJ3seL0z_MF6S9s)j)K-Ktb+1u1)8M1k<+#nM?&;Q*ekrb9!xQS5^N+Lecs;6x|$gV1*-;Zm^p|j|BKby`#;>2oK?xB5bZ7@r4MPcz%Tb0}<C1CVyZB4Qn90WNy<jHZ>6DX7SBhvs3e9aL~TfQ#`lCTBiA_<mY>=i;aZk<mpDd>G^Kyf%%Y?2%bF$h7xidYFE=)xaWlC=`$?tf(qGCf@~5)!@42`I8NBhs0n*HaI!teTf5z=$y1n!+ywht6K2E_M^sUhDWSTf@8j*+?zkG&ljs{vilb!@XD*P(4r$6G+f_o7HqFu8^8uG1TX<eW04dFhos+%9MyX-xg_!(Hq4&p+<<o?>Es@MI@awSTRoj{vzeO0?7d#R|j5ZnP9ypb==wAoMtp=*X_jl&!cPcX7#yVyQeCe1Ay9lTEXX01)&${w9C;$STN)g2k2b^t}Ri`o}8lFe@1QX9euul-Gs)nf3%lLzpYE$o5;N?;N^egH<)1~ZY`HtLmGe%Ae`m+31lR}Icye^HV;8J&<VYR&O_*Mk7|w-5C_TkM}#4_Pw*3(;CXTjgu<iaW4uld<q>xdQXoVEvp8$prSoI!5`Q!=fehpbuFdiVS(wpAbWK^By^OjXeSqXFmb}rkQ-CL{fghDDn^iIKuLVf<rudM4e>Pqt+rk4S>|M=~iQ3$p71&?UG9YHZn6fb0W`Vv(D#|b*!NuRre=BD^!o?~4y@SUs4&f|8dinJL3-ZuzTzY6-d*ur_-Z0aCpI|F@n?8(05Tgb>M%FRD8EX#qV5WXh0tQ6y#u`kyK140Rl*dUqRok<o+pK+f5<wtFL0@MI@Wb>=cfuW1fnUP;l9^%GjBU{DkYRu;4PuhP)ym-<9JAC6qU2y6VP1EJr2YUKlaK-T+BEqzBC1_dWfk$A_`n%WY9?nsl)?oG-{gz#*VXooKM=DUks#p`FL3}a7Felv+hPM=*cFu6eH)VFcId7zr&Zo{C2N~x&Uao`5{w&V7U<%q%<=D$wjtBM_U&RC;{Tio%?Z^~#z#TCMIf7?Ax$c5h6=ag3Yf}<tPjuYN$}EU8_ibkXPbb=tSKo$k{W#s@y#L!$$08l+pk`d5|#P{y?Z+{)dM*URo7=Nrd)hL+W?87fI~g_>Nz`(Q4nab5j;>(5RYu!f$`w9YWcyeRnSDhCN%}|EH0>QSx||nb|RUf5q%v8tuL{Tg+cmj4vdW0phMDcIOJ;)N<2-@xXt>w=<`)=15K2)+kl-A^)nG|E#k3u98@}H)pbArPkWjDSMuu^y=F~m`oH9udaL)+x=E2qU6^{zBQBSMTxajqX?X<+=R`O3&t|ebSUWp$0etbU9t5sAyGXzvHpH!{MhX*?H}_B3FF_<M<}rnI>j1G|z{)v>%cIt;9sYxAj3Z7QDpBff_2#xv%=-PPW#nG$=Qil~f5>HXV-*)RBMEs4^4T3Yf~X{DKFBxuT*BSluYP)=#*4vZ0ggBSJ5>`P((!#^`2Et10RXoMj<veD96+%@6xX$@;|blfzJ##&(V9%Mj1UPDBX-#jeoHOkfGB@oEt#xv<sA86m<LwpuvVE(PSkATtY(%AWucf&7_SIY@)F@$|ICI<6S2`qZCeuL`i6<cW1bc`J#cuc<~Z%Y&u5Gh2<$wz6yA;x!F9@TDbHu!7HV+K`5%R<?N1qwd8=8nO}fY9?Cm_YM8{~N3ncKSyI`mt|MefGen1Y}%cdXlR302sL5WMPM*W5i>JqTjB9oYErSZB&DdDn<Zwi2ojklyv!evqereiL6bf&?q0fPtKI}G0;51<*>7kg#eN4EUvtpupoPwXJEm;)jCAtuOA_1@cT*nh{fXiWObf25Y-BBCzIi!od2_YHv;lSP=>$UIWLgF`uDaXam(H9f|a3&AvNz%aMo=v@h20iVAsR8$DUFJKWoG5bcPk2ZE6r)`Dh7#B0Fu~kCHW*|tV#{ONAH4)8F+M<bteNhib-{eaq;~>h#-b5lr4%71sG3y#tE>T$`2Hrf7w@6b(ZcbrYyU9>Fo1MhB6T4?70VzZvQ2^2MVn2<8NRx3>bM9eFoLIP|7<I4^jQ4#eSdPWi!Kl3MC$WBNGY3NQtbG7pd?-496kdMSSIgX?AV(W@!fIe;<q@VsF+dAbbgqVoOD0o4d<H?VyU?kk>Q=Hq76buH9bi5Dl*7yb6dFKi6)thYe)3`KP~J~PU3tZ!pK(g0J!xL(;vv1nsY4l{O0cz<%@~0QY)xxyky&2$Oi_KcM7GsZevd3(^y!>M3E5+nHfh&azFICZBTDLUN9VbiZOD^l=5e$2edkiRNVKhpcVe-T#U!8Z43TV)c<|CH*F2S(Iadf;5Cy6uW**QAQaGExHGubtCUjy;m$Z~az)w4!fR%&=?2JwgHKM#b%WNOX3oEML?k#TzDU{uPYzDMO$Riqrcr~x&71+BFAKrqlLP|PlY!yo4K<r|mtIt9juFU@TVn`cwnVthmOd)9tBsKCL-#Cn>M}DmggU;v%0D1ZiiBF;cG*BxDLOHlqzZkf@e;ju~L<QZib;i$w8y)Is&s^L*k_f^X21`jG!vnW_Tp6VCIQm=biOGqZ2YIJ1&4dX8S+aAZ@ZBDAbbMZCfRy^2b50oGPd2He|FMF)?r9T?Gu{#W)-I1@LiwUnxP~O?SW_5q^_G&N-GH>IHroTUCJ{-B5Z><&gt@DfvOykZ-VT%XLJoA}ILNcm<$ige*wFliSRX21vt=-S#>BYY8o3k>u^_m!P1(bLXjj?br_X?2l>+vk)tuagz(U;uPQ3i{f_-S+L4nc6pB9bab|^fw{%56kL4JDUS*)=?3SXHCG{tW`$)hW-#~d;PV;r<tGuf(i+)?Ttd}!L$G#kXsp=YyjOx$(mLYUsrYkCC7P<`2~%%`>x?;u)e%^6wT=q`T;(TA#xTLY?36lZ=H+>EYI;lC<*!wf*u9hmY;@syNkLj%ZT?~yJk$r>1=-Ih6jG}CHc`@`?nG+O2|L+@cwn%RQ2dE&&ATp12%pVl|;N!wjnD#K-X*HcyoY%u1tCDYLf(MeBVpnRo%O-QjrUqA{St+clw8amSOr1XRKFDK($Msq1$H?9n%B0|$gH$Aa~PFS@seH=wU;Ep)2r%h79(?QUzUjf-e=me9jffPoV_M%{5Y;aKz@6z354cr@b5JA9(PjS<UuOE{Sy2;WPH)H^m7ND{kE}D-S>P5@5kO7gNwCDDknG9K<N_pOWiRt;XwyP<N#%vC8jY(xXQ6YJ4RZom&@%BQdZ68FTr4vPjvq-~v*H`zKJU1)ixQgV)89*2@?_nNn?rOT$YB1z36cLN<(04}vkE}kf)b*s-0tB!Vr_E7uXslLzcc?fRoyFBU1R<C@R6Me|ov?y`KaIdz`^lKNm_v#Oe;o5ghAnN<6Qt(hs7xg`W2;A<LWQ)T4`TDlSmSV<5B-%<`?mluRpwEeh&`Y1kI?g_iKva@A<F&i(0n-U$K1A}DqF>mH#>E_M#&)?6;sdTC9799=7S-n+dUPLJ_lVw1Y`oeoHyJ%jyhT@mz=Tc+&Ki<5Sfeq(X>e8lfUr?=cGj&YkP)*NZ}#LP-!+Xe@&WW?h1b%u!OTBQ-szB<y<lTBTCfj0fmhX3tQip=4)DR-3O*wZK~oTE5Y0W4|!Wi!<Z2U1Su^qw?y7I{nt&56XocZsEGPRPver7P%!i@G(lA*T*e-DN!RIVXfC@%X$x;tPEn0V-rseU-2KgH>GD5MTG@D&#$iNwfnb%KA-y0(u!A~o&D$OsTp;J1a>81QB~)rh2~+Y{<Q_Y9s|#GbJt>4qL#KeU@}6^3;i^r<vo9?FZMQ~HN7C=Ne&h?Fm5v<?0Cv=zdMgz(C;{b18sn9(w_h8zL5@K!1f6B{4W-avaBwPB2w65wXg@T-Rfwy9Bf35vDQ#X)^<o6jG}#;<!XL4GVsFeuYrm?n8%W55_)=Z1jFHqcm1O)<Y>mF=wB5{BaiFYyQfal$eIc@n<J$e2VgrCw>7nmtr1jt^^D->yz129EilV8{990mU5&HFCc1KBOgmwz;BR}JtQwD{-XS=<5Sz|YPUaa6oxj;N@RqBv|k)0a#6-3AldHqs(C25`cXS`FRCuH{hKav9zTWYe-Enyv52i)Z!wT7^GoF#Ey*Hn#+qgujLIQK%=NBee{KModZFWp=8$0>@yOa3J&91qWc<;)22oZt5>CREsmtYVWW|6>Bh1ebx)mf)Rzyqj^z^VIa5^uwE*n{?2xB5z=Eq~w9>p|O?I?duZD)U3IQ_T%IzI+|}Q0a5X#HCEdJ>fOWWvmI&r1#1Pq-}O7v_dkf`D}%d}nbdIqBc+BVwI&{*FQf4IwCWabvu_3zW#c_I(?>f!or)~_!SEeP9s|k34}l+}1BH<cOl^e}fz1uDgm_^PU>;1-5S0|9tRj~eHY{uk-WAb(T*v@khlqN8g9D1+j>~nJ?AKCtLhiuFd!!aWpqZe-2T?-(o6FD-aeg`Z+{=Q>{TJu0Pn%}x(iNQ4-af%?Bsa1w;h#}>!qk$3udn2KK6ezBaMoE*nba1{+a9TlhqF*+xpjXX4<0n(V9oNPzvH*s?MV-q5+phS(eE6lJ(e$bVQBlU7M@2Ic9)Uce}&(W!|)bqSbmg2W02{XWg1OO?8e7%zlL71IADrXO`Blz5|r_m@}CT`KsHUYIs->A{Z%Bx9(xWrAfo3y=m9%dbU}8FKVg?kljrsLlgTwJghpKrPea^T&Xm2BP3ctX$gU9roJx}#Qz_6HAp%@9D%7?7LJ}X4jMu>f*J6-d_Fa2B6CnPc>n4MlAl$8RVO@l2z5_T_7S6-WRx45(<a*wWp(JWkkrIZ*;8&A>z~*_I9f`*CFU@<(L#Mg7se>N(723pe09&Scy_}z&+6I|6yb20-ulXjU944xUphK%XimQC$KU!AAbQfNl3!i71Qm^Kp@{?sj{x_7dlx7ok6+$f*4LjLzbcPH!#K1lpE`5eZ&6`%>gQ>iuPqq4Y5Hbt@Xf+T(2UozA;YOPC@2=XXO|74#`k&1zWM{9ULwve8-)2Gt{S90A&BycWMqTx!1?XCOASl&a3{KDgqZLMH%ARx4>QeU2z-9yzc3YWp3A5PUfca(eu^#1J>D4?(W6h%RxZdV(k^FqR8n8~l-t+Z6Tf8Zy`-bS2pN3H>bEWwfYGjCLFw2HcGAXMaE<(grC_ctlwGUpz-L<~i1b8xJ8+tPRZ%X&Tt!JgloSNY3MD{9b&cw%#1I2yuq={RyqRJ#j>)9I4%|Wg^5ifUb-H4oLNO7vWvxo;T;?8|<=p@z7ENyv;p(&_myW)+hm#lLHB<qSZj)}Ul)tLOgTYBR~7SW22S|8kNm&@t>yU6qCzNWE_$0VIuMSY8qItLzS?SDMLhynvkL}WBU_>a3nKNC0H@g$cS%?=G*E2qA*;6?$V2Ud0k5=Lr4c+p>Cv<rkNii@bKiGVP<SRpwbn9Ve2&o+5UZ%(6l?lNaSB2-|IH9E5=ec>h3R5Xd$YD~`{&G%MlwK^0>EC4+l#A*T|OCRWbBr0b2{(hTAt*hZJhmLAsZi~jP!P8I>sS!G`=Why~Lv5xgcucpF<8h>rTX7zz^LBb428^1d61}FWM3u;f(8!&|f(LMj#PL|=!>l9b6Z6`x=!;oV?;ZL0Q+2qIAckXXkRlO&&s0buFQJP@So3ApHhMfb`oHbU5zCGdts@W@)%t>q(cwzi2F?c=SCjkNz2qCO)d32ly%1RQri#*^Z}ir+6sAo^wFk0iXymPqga9sV9V>>=Sj{nWxtM0%*&#;h^IwGWLIQD}Za3)7&kdEj*nv|?EbO}%kt=}s#bmRuTqt<OKgGMz(zxQ@U*k=W?u_rNeFf<2d)5-$!hpSM7=Yx50d%U!fXK*<ksZSKa|6Ff-ri*?L5N7+<txIjfvTOXA_4@iH|R#tTr3QQKo6Hk)*;b_CUyqX5{Rg=GDRBvNtL~p{NS!4>L}*O=Z>)^C8J1A3vcvOM8&hn3{^{o5j^ITBxQs}G@GK|eR5etd=HSk*4$*AK~gb>o!*x9#MWz!HoF7cVbKdGdH&5yCx5$JEl=K*&hk~$jQs#d*@}$SSIKjUv#%g5ZD=T!N%*(A4h0c)V1O%9!IucNNniT}>rlQWGWzb;&1tCVUTP||qkPlw#3Hhqk9}IJy{mEg*_1MCcuhE3)$pe@{aPP`Ts{&XHF*;TiAji?;6FG%LPnv-W#Jrl|L-z`e8xSTWN6V7Jy;3Li}f-GfXyIV!;SY!@999UuJt<fQgb34V1$*N*Gl8V1OHj}mQ|#FjpNWadYaha(Ma_qk5oQ>^IOH0)=V=Y(f_wHv)Bw-Y(^l-)Wz$l4l`Hc1Zf+^5a;#ZL7Eyz7;6IItBgT0&^I%cN7CyI9Po6^aB+nt)gFw~r8GWm!T-Hmi_>L*>O4}1&@!yB<8aQNi4m;Zt4P@Iz)-MWVtEr`19tELOlh@*ZAcB}EMRfIxLm7{W{4oiVzdHS(JGsS@U26Oi}=64fz9=ma?PMv>a{Nwr=3(Aw;+~gk<p!M0TT9eB8Ks;MH6rA9&N+rjwCOx%g~M@nSsD<Ezl)p;NM&7)%Y`6t-p7XoYOmR<qnwaPV9Kl$Yhcg(1(Sykejn(q8));qs``57B%%QVXU}XK$Y#7E@>YY=J=@tJID#<q@*mH7Wnb!YDrWNI!a)07H4ux=j~tjG8D+_b#B1g&}i;hi=9(%$Hb`2jh{0+Kt~m+<$k+KeyCaiiY|9s<s_JzX$r!fB-^$D`{!>L@Fp#JcBCMiB<RmPpt+!FC-njgVZLWh)jw@kT(ko*tG3Fu0UX7HkA>7wzCkKyy#EisN#C5nj)1~rnCr|$g1oSS(=$?tyd8xd>2*;YVySFA6@oI5%Z-AMu1q6{Xgm6US*W!xN8K-enMLUoB<$`~--K^KNLnDhJ?6n?FX8DBwbwP;)Y1idi3yI}p^|_pOnJb6wkZvfFc_3JzQ@Z(yH0B_joW+@A*4{KO9!VwN6KN<+|5oRDtLDnMAaK%n_%jUlpXYPR5*yC5bZN&1Kf-^i@G7n$L50_2z<0*+@Cp}Yyz?8?ogGgmX>oEACw0+<%tBRIK7?=npV>T$Sr`IWD!FHb;QD7E{h0_XpOJen(P=;m#KPEHfa1f{;kqqA>#8(Du+J3a5cREwMXWc1}Q1*(w*+K!-$z0+OT><3;ZvyPw6AxY8KG@Tps75d?{dYza;ll+rP?|%5^z`*w&)Pe+5k~YJkX7Q|GL=eRCNUXd98T8n+qdSl0;P&!ApY9c(mYWS&}FlyQn$wXT&QRY%y1$-L+`L~&dNpu&TvZ$}ytm=>hkw>TeuM3(grl7`uY_p0lLXQs*F-2=jtA+h5jKBTXQ7H98QC^pC`aGgW6D$%6Mmhnif;-~Uw@A3i46&7dVXr4+KBbmqZ3jD1>F_(5-2`OKpnAxx<(jsr1Bgh-la*KOXURI;8P0SXF*p!(kk)=tQ5L=UC+GXQX*juR^A5!At_q4K@0DzT-g>N9JI9;zLsKriA_IyN*8!P#Ex~E)u;s(#9`6H<^7*j?~YUd*q+)ry1lCe7eXKva<g7&pq+FBehLhl4|zd<fu8t@)t<;mVbBp!005KsKl$_f18r5QgwA3<m%h|s@9K!lZcy6MUoJ-06n=%ln`GqUF!A7=@+K<iBUvfVH#ZXuSpTm#jQ7KLDZ)}IjeQvyT(@&^bsT7;iZIa;10qZ)LZk?2@Q`($UL%3%j~uC+D!r`R`V%6n3xd%G4dNKUD<gdq@r7H|th9$f@61CO~dCeE|-;%-y!=cv;|`<00c$ldsjupx-!XFQ4^ag4rPsfZ^4D31-92Q*K0DB_|GU6<%cSPUuX)1P}b0nAsoW6Yl=Giv~9R1E8F4iSD6)ZhWkN>KdDGN`{DiP4`_c?%(iosvut2y|*7fE5%Od?|ro2eLL~c0<U8D$vs%2Zf@zDDkp~KKe9ik{w2PfvHT)2zQ<e<Yd)R$IvB-BW~B=-#}BV-px0-+kzm~nvtcSj65oFm=yH9NWofS|C)6wC(zrZU1yMYJB)<j{rw#Zod4bM`8+IV>tcL&;bOL26ek!;=*~~_u<bc)NE{<P7%=KgCRHXDg*`f;U3tAm@d#wOF6QO@eMj}uuZ|e5bLGy2ipWicCY-LIkt%z2Q#r7Sh{Ge%;ns|s$fCYKize~9+*t%0dzfO4o)vddxD%m90sQhWv=hKCB%6H2Pu-D(av3e$$BhsMISYANU=2yb@#Y6&aK_CB0v4n%lGCNi!7IlyRh5n3JD0Xmik9m=1d^9d>@;U1^u)-rd(K5H3oCZ6bT}YwHDnbj{iAUnsR^(%YtJ^<iVI8!9dy<olnWku!3Ho^+rQhHN6ayvIZ!mL9!qm-7xTw+GMSqm_9_|zh(~ZLH8Cd~QOgl(6QW!3P1y?AbS(sI=@cBn2@8<~F)ThPnR%TFK(eW37i^R`x8Rfjn(`3VfLL*|^~Dtyx90?i*oK7^b~(wT$3@bo=94y;*p#Tb$*~hrlskX$xiWJM7$PW($8?$GlUwB+!h?W876K~3q9y(@*?>S{w0Nb!6!KdlEVO~@QZr0MzZcksMxs}vbmVr!Ecs)6J)oTMu($7wDGu9g4;AX6cMdQNvV=4$E`bV^Q{D~tYZF>o;4rp3$<A0Z8PuG_EGE2t`{i*d;9FijnVA$V+BL+3(5U)IfpkA38F-Fs#V65wO>W*PAYo5&n7box-%0o{j|=^&hX%7H?u`h#z)~qbxwM%j1Ql2ZY3(|)0xtGka<V2qMWlDBat9{N9E*fWC4kR#fW%<FScrr;5L{2Q_ktfjx<Q}R3j^E{$>^azU@v3dFN&T#%YXq#IkWWB*JK9&LolKX;`64cl>;X+-P(E?+}-|BMt)&q9O{DFH-PNUI<TD^Ix@p4(YZ}3nD6_wm1D(2^l?>Vy%*S;<vs8Td9o#vjW@&p8)JY7iHm3sn@H^6ZtI~z;m28!1a?n<Vx)lMPsC#nlIHP?VBp*#@=tF>yn~A->*Izi2Z+|`?ivy>h{<z*%Q<m8P>u=$-5EJ6ZHj28IWG<dC>?jWUOw8B>C}M7otiw{63k9K<mMq2Iuv*|D`G(2iRG5JBe`jcXa?lvWr>Ra0=5ZEKXxpTn|msvyZt6RTd3}5Yb|ln$$SPuQ?_Mt*y$)s-(ujAlye^Df%iy1Vd#p&kH0GMgI-i1lBng2eyvxv=ISaMh$Q)IC2(u>$F8m<N<7NJVxhi~dP_aBh5~_(52@?0tgMIMzrrcG?Q$FbZPZESvO$3F;se5*9bb>5Ig_RC^!f%h=$I|CaE~yIQ{uYj1poC3_BqK2oAzP+sglZt=E+d>R?7Sk&QQzdEE#XGL5)7Z%LY!(%(IZEI*gzmxU2zW>+ym&4B=HtAJ#FRgnjNY;@(G{HUPXZTA1vF<s&;D{>`xP^%dgs#ZZe?i^O=E{n#yFFwWD*q)H6I%_gKzcOV==N<DoMOVZNZzmP#or0oeuB)68qJg!@Z4i*P`Uya6EK;Nn91g#yI!2z%RohX}P9;sl-BsQpd-cki*QFzj!)d=mF!eYaj*-=$rWCes&rjS_vX+f$kL=p2kC@b8^dzpOGzk6NRz`uYJSy12h(<|%EnDlYyM-7I)ujkoI_ZRTnT#vg`xj!)V?c8}T$ZB7?q%NKRIcc!_RpgfQ6J-PpUj$lPnLIcUON!b60DvL@C;|X<2;)Sw2!xSO18MxIcL|Hhwr#DhXd?P*cGm9h?wyg}n>OXWV*vmt5C90e1C;~c1I%)|_GV+7O`JTb1-VcWbJUHRGW37(aIH-1tCc$Ug9|?)i;t0OMrXIOT=Yo0`P-i(79fsuv2_&kE1!l{qakMTacsfn&`OC3u_v)C80HP{B8^9kfhdCua(5?J=(eGuAwlyRs+s*W!j77*uF)JwJifIO`U*}V*qwa+mro-Py)vAW$tOtXO-{){CvbJ|Tn9SR69^U<gTbum8wAAVYE<sKw{+(zzh~u5Z)$%i6cw-XzNTO#V1GL$%G;4Nq@MBR`&Y?8xJza;f)I@A)8#h@g4fNo2BBTj1TX>q1hi%?d7uWa0(!VG9#<luC0DvG-A(U3Li(Uj5@j;12xXaC%HWAHtF4P+c=h-01QHxs+xGa?Tu4RTcC3|2JFTQogpmKFbv>qA;Umn5#46N@Lzlp(c=yBiadHr$aBz9(=XrQd6a1&*(6Kad$3dg7L*M$GGns~gBo?D0mWVXTmFP#pBDW<SX=rPyO99-=Z5n=GC=~dc=b^aoQ8cF-MN^#6Qfo8@f?Y~wYL+l<f-DE_^B^?ngNH-B7Xcpb+&jREkis!CNKnKBW8Q2wQ^i!VT0){dqOBV-tp``@;U`Kzpr0TM3x~^6q9NtR6b_2E{u9fUULh@L+(e;Vez7SFL-QuY()^yq7h`>&Cwd|X{Cgo0<pP=B&?fm)O8WFcV0hY9paI0MI^^EyQoI@`1I<?6i<lt)YT9CJ6+TWR@a2Vwc!xN)?6dPdx)H)tN%wy9G&MW8`9AAj2B{vg1;r59fdGBEC;DlgI*q_^xu+}fbYsXa7YLIoX@jw9G4q;aOcR3xfdP_`B1q*C#Nn^OgP=L>RXb-*ms2%As(vmKQ-fv7zZ-YMX(Fb@0M!741vDJ3{P*(Vzdx9|x_wn5`T71c;U|=F0&Aqs51;LO^)-<MuX4KiT)wprC8SOzCh{;oI-fdxvO*f)#S3(gEI>GA|9sKnATfvt8%>~J-#%wc7iw+1AdytB7Sj0?)>%11M={DpXPwDr0CE1Oo$j@MIiox3@6j>D^iSZMP}15{$()Qa;3=D<?b^6&!}nI4zy}s2Cxd6ux8Z@l5yq^MI;n9+A~KTj9%CdTYm^e6ZpPZ)nyfHlSj8~e;E+)`;hd2Ool1)WmCn~NBQLQW-2!~{PXB2?{+!aft{kiTPv~4Cp%b?fx_|KUOQn_0*3cdx&qMT3qifHFWvmQ}tP$!HTBj2VE0jK~d|zq(__exp`q60?{myM?eKEps7$<d3`@5|>N9KT^;4xPB_mPC?5&x>4vxiZBL;=2pGE(SPnvT4G#JW>Sec>P4_qO9d_4Tog(Lqc7p@5*f#@6iGV(XVq&IzZj?%mq>DEA57n}Y(M@*3>WH3?(gu^HoZ^F91`+q!9RbO=An8e^0ceC59QDIKNH)lJ20xZGC&1P2X76rkJNfosMqv248?_YSaTJeVL5S(xtQbUpwA2~>?MY5e{Oo7x&drT*JWr=>_|c%rNmd<=~{!@<F&JO%}YDDefj@ODBYa7GGaoFvEug~)peZLCh=i?Y7?{PBh**Cb6em+9TdSbf^(poLF<t<I;U&pljf9Ka6}4t~1ZO6OZR>+^$4K!lrIVr0*M4|~?H5kl{e4dJvsF9qk5(j5o9<}=EF0~DZ;;9!uzqyp=ZPIqdbR_TDX!mmD?jM7pWT}~7vPr`RTT}S$ILH@Ptq>f#>8mq_FGD<n2Tg*yJnb|@#cj$z3S_vaDB4MPmHbZ=b@<H$BSEY<EE3I2&6&26go)!FH^oQnNZa_lW_9t7}wqxywav?q{>zx1aWqj6EM(3oQRx0>`;{r#=u1&EROZ!|jUqsRNCtVYYw$edqny`JUXsIeFFohQjn(qPQ16sP^^Sw=&&<T`(A?9=$k<^Zpv7h`P^t+sDPb~<8)pz&#DdyB9-KW~A=l&1}Q$I~j>zr>RjNYiMtfMokHChOprL!?)YVC9>P1~lVpnyKI8oyF+=^hmptc6iNd<8h4q+khcLl6)w!YZ)~3*PpvY+GTA)?tM(3qI_bX_BD&oZ090!N@rNH=OL<j8mSIt&~s;p@R_7AN6S$YJHp+pFzADq02va=hi#AKRkSRKuBoBVfB~Joyc1|p%N(Z2*3Im#M(oo6-FsP#-|lFr0=0eN3CNsLZ^rUID_A*l1XKZ3O3qUI|&KCAmOZ%$Ww?+6e^W=N{>J7gpo)))<<dQ;Jtx^1SIk~T-G;jbSV3+q+Km_kMKRx{t01)twLGrl#pemEh&`zA_yz_`I{1gfDJqa(+Lz#>2$_v<#a}UQjfNWN)Q$O&$(pyy(4T89l!MjnotrEVd1+-SyC&ZoZk%599HN5|2-j!W}&wRa@d-_h%@3gx(OpgW7Il*8*V53)o7#*gS1fdJXF4X6T9#h?AuvwgqDnZuUmtU9KmuR)l^%zsj5txiJ2`nA=5NeskGMImtBco=fYJeshgs1<)J8wYF#yO8m5D|GjXa041-|TvMD-v5g4L-Dfyj6d)4FcU5zvD-l~E*U_9K+4(+m_`S1X}do5P8Mf3Ym6h%E4-R}?zgUevL=_VODEO+B0WD|V?CrAy_)2WwfSi@!mUCYSUwT9)SkcP(5J*Kl7A6+50dxvyHPO5m-4;*ui(1WZOB_o7awBdSkun6ab-l~fn>J_Jo5YiwaZciQO`&Hh1PhM9cm4(Fy0%hWK-L1x1jJ>A~!mwxxY{pZ|Ow`nBvzRQ7dK~X|I=e1)5wrV_LMn);!A&bOG5I48EO;D_hYg2=p<jFv(iC>b*gj{{f8D300|C6T2z5i&^E@$9XBYG7sC+j&QWzcup8MR}6L*6)1i2I>Q8FXeD)@p|%K#KESnKfHoZSWuLBxdm>!x6%<wuN)bK(3(@fn6?F~A3pBVu!*RHXA7A(QnrS9D>qtsi~QLY~413^%q6;BqtfbKB4@-i8N_hdSZTD%9jhen9XN#E(cEh3Xt)jmJ}UE~GxHb{!rLN24bk7MsrprWw;0_^A55Llxyje5GGpG_<ig8Wujd4LrT+O=||d8d>C(k&%(|!LOLTxz*;<syUW|JE6x|BMwDV^s6d}vlyoz?681nTm`}578aL#1F#5yg1~TL7B+=-(?_X8>-V{o5QwM40>Pkc>oX&hk$L>jCBkB}9L)aQYA<rFavQ6(rP4Mxvf!0*6BGnkRaMoH1Hp+s2l|OQ2l5Ge)ALpPs^Vwtoc7OPPq2YtTfnJ*YF_<;xf4`>84N=9I8}p>(;!^;0d6)Mn9;Cmc-d<&1F{%5x6A_rIrN<m7SW7?aT5sKxvi;~!)3#iXJ|nTp=qInB9!Z)7QT<gwOqfAVquYxcrD?WXaO*dW>LN~6C0@|ipGKXaxgj=-4fC|e^40Sxw{OVe`}EHA_sHWYF8uC?wz<`Ah}IzELEHUH0@xfZ+7CpMPt2d<uTEmHUU)}6+_5Lur_u4H3GxElEsp7@80{??Pt2-)ArVA=y1l-w&vho1cnPASTsDM3)NIl98FzXGfNXs(qiw762Cc|N7BmR?8I-p7&`BV0pV_3mZ6&J>Y&I0vZ{(3btlYa7wfrjp6>fqgMa7Td#kEye>|t1(-(doJ;>dts>P$r@&?}y!Mm3O2zb*ct$?Hgfy{f4#a-(UHxaic$*6njRz2^Pk~&C3U}y;dAmw7iFu_5u%OD}48Q@MDS|XycbkhK8jT96VB~bx=z<t1d;5Ll08XPhzE@c5dJ{lbGF&E@{kp*vhQ5Y_~8<2B+GZ+_D2E&^)s?HlO7X7+vkP!j&uJq=L3W}u+hYZKWp}QXpjEsz`V%#_ZQ0!t*8O-javc~6Y)t=w4@7?%yGY{m&EFqEK=Xn@C>%F2_RaF$@_0@j#bsZI6$eXu*B<k#Ps)M9+D7xqW`cQM|(Z($AgFv=5H}&b{dR);JtsM>D``2aYXRUL#W(>WDGtg}GZzgI{CDAzbS^Ji?UYs6LO--tDpLeUL0EOYULx?2ZdMY<o7~#2&m(UUgo#!V71%-6MANxIhIvSUvrAzUieGs<W&&70*_a=~}NBg2uk^Yb_9(LzUBc3i=&+}9|EXM0L(|Eg+*j-Cfg;Gynqw^_xr|Q^v>W(z)4i1le-p^`%&>t~=B(~P?m-i~2_>jbnRGB4FRS%5Q576ZZBlMmvhftKJ!VrTZPIdf5(E4c&T0eZyod%EgCp{BB`j(WgGX`Y1!EJCe?M{KT-n-Si9F~~zWf?7F&WehP3RP4*qoDRE)YfI4;Lw*FGxdbIQ$}|%EjgZRZ`07dJKx;MCnh4xgC{Nz(L@9!HVZ{@E#B|?rr*Y~#?a_a1V+=CrcR|rAW2ngPMd35_g$UlN8DzN8gSO6p_t-`#rPqdkr9E>z}yW?2jjqCFwZYYXF60jUn+`XZV?Uk=Zz&d^rldUD|L{<!PG-%O~8^hZ9QM5X&Oa2?+WVTuJ<%Y;~$R&McSCLqqsq1uyhW$x(`NQjDEPP9M<JzC>e`>{&~JSHQw8gQ(V(l`g4ZR!C)NEiw6h2pmiMroi~jobgkKer#I5Xn|`T>hrb=n(Bo4*K8Jkty!udn&mqLl1#x!{a;0d!e)Jz*i=I~D6QiRL{`ny9t^2>aXU<Ya^G*;@C5^1(L2kft?a;qL9M9!PA%5^dAZ`nyUZ>9oW%P2oi@ws83ry2*3!0A23Xx75Gs}MNn5`D;18QA0%mkj+wDCM_S3|M-Lw_*K?0lk=F-G>Cb-Tw?g`$JA#(qd4EGvXtTMR<M)VMn7&sS@>&;*sAcSG8kP^EI8>3qFM4A-q|xjWewolOdXz9M9h4D*yMa~&E!gdLRw^YD7`s%Vy{@+(5=PP%@hM-Gd_;tLs>e(PQtFC>Y*N78y3_NZvX;<$hkRXaptO(LeB51U6~2?fw|TNfA5{jL#5PdanPEFp^bszWp!UBo@3=qAV0#1_N?vDT>cclkNnfF7eT03aTciR9sUI2?@=JrX~ZVaU=-P{qgbQaCWhqYTVgV-Nym1Vn%U2mk`B3%k#9p7K!R|0jgXg~qKCYM1(g&s1~N4(1i^ls7wguW}olwP0YfH&vVFc-Z@n&H}SuXhNVGsn9&&)EN~ca4yZ=AQCD0NtCJRa@?z_OeTBIJI+-6HgAnt(UM`Rpj3z+ZVn8lSRqu63(<ZMMwX5CO@snw(i^ZjIX<mDJ*RlxK3e(w3K>D^@dZ1IVZvCc0ihUH9-w8x#tn_4(4VUSx`_J`TCe;J0#>ra)`_&_eU@$~^4+9YF+Hsu@Fh^I`hLfl&+%kF&^efzDj<6NjfLe}u^Csh=|WXyO2=;8Ipt{#jAkU(Yx1pwWyfWG0*e1hJR7Z1%~-{tuKkQ8CieHE)=KnNn{eEfboBJaev7Fya?nk_V&1~515kMe#pa|cTC7msdH###7iPcziwj@qI`om)U;#v9NrM+B1_Bqa20vkg_>Sj5xhKHMc^=qX|Lk00uH?_!VWBJ8#nOWbH<KXYR({JV@^l}O);w2Kk-!ML;9M(YdG0zaHdL{0a4B_$u<oBW%mN8n6Z6<)4wyYPOLIy(SrG(7dlFdq@GO=y2*Il7)-ntC7ryiByeOh#RomP08-xsbd)M*4|D=NQWK?ih0|%s!H8-XKI*w#|^v73eu;zDS=sIF5s_Mz=-Ait%OA^$ZZ^Qxk%s?34jlsRec3$gXL&ydMM^(9m1i(7n-tqngT(q`|I;GwX>vl!w0r2CBVofLTU|ab4dtsV1DdWH8E_}N?3C77{E%zMK*pu3aboc$aQ*!!HONt3dQ&5+j3Sq%V$8>vg`=w7vI-&uQ@`YiIsY@)-k;5c6Sp2WGCxRGuNxvovHI)h|iscElrwIeA#kp1o@Jmm6wpXYhJRNW+AezWvb#@OOv%<Zhd+0AhZpeMM<CWo$b7s$4N~)FxXsX<D-}gBrMGId}1k=kNUW`!1Vah%L_E<gJVtT@y5_K+}xYtC4lbrvjNL{}NRYB1WGE&so>{#NFvONCNq*ee+T>i51b~<*gO*O9wjzfU;c{N&^18%#{zBO*}7rq&$gB~AnW$EfV@@$NmM@v)RObcDyC|)_Zr4xo&+OiSex;t->+{ohw<w8ivk(_jt!-w`V9a8)VD&2@?tr$HNEBK(dN35Bu2Eo2c`@>3kh}DGVts&KUBA~ibSAmddL+kq1p}=PZ?<+JoXw^W0oCFK9O!#|Oub7eIn~6=~kupcz$#t;Hen-c7MmpBf!gjLXSD*Z>>aHo~uXDGs2#FK}J=EctNQLnP%~Gx`J7(KY;v-FMpKUq<-*h&|A$XkmKos%Rx~#^oG*%j!?=L%DpNhNpGUeWb2?Z3(!>m;#^=ff6h!Pe^0mi>*GbO5KTViatC7xi9RZX=vh-mqEEq2(6u$D_|QNZ-LMM|JdyR$)q*WvJE1NBt8gHnjxmZIp%^)a4|be=DMK~#7TKR;Ao8i5}yU>2xkAUSMkzm$SszD+E|Lk4cqUG?!k6d2|K2L<7{8#uBXjEFL+=J7O&MO6aZI!}ku9)1`_(vpbI^eJu`|NYU65W{-|2tyuXRE!ZVQ+?oq4`Kgih#-oENzND6lZ)YUy5rPeK`!Q2V|G=-d>SODmBaM3OxQT9N|G%EIBJ1?OXvMafToYS#VwZ9GqBa|exa|OHgvcLxJ}q?fJ>8hx3%+?PpeSlZrcL(v|Hu^*?HsiLciLiw{Mo=A&ilzy_b|jgH)BYbY(z(_rNeelhObzd&HOTtL=5-M?w-RgTH>u76egX+DAkMHL)k;)!KvF!6K*JGH%ShVkQ}(#(jl9cVEo_>h%6z@7fb)N|mQ|aYj0)|4Cz%+$elB?2vQG1k0Mv6aD+3;GfMd<X!{*$vMjiFJJLg?i(49qXw6;g%0~*Ta;J?Do=ty_#na@FrgYuJ2Dnc_8lajF9<Zq?Swz4e*AL3{>0jHqvr92OHo%sgpV~y&EsN2SS{$jDcBO<h<vZ9f2ewnFgRxj-FTxgU2sL*&#90h5F4c>jP9V?`G>wSv1&%L0noGzfe|Pban^*B>ieNY%0<T>&JhYGJ>#y@eeQRANN4O0lNU>ImKTatsAQ*DX*oibV$YUZ^k}A!Bfg*`)TZTVME=-CBBKYdUCRe>1&iye+fuTqFSgG`K<(SH(3K@%eGv4-C{6ZXK%QO7M|?*Ldpb`)#{j=(oFfcX2eU4!OH9kJbc82U^jJ=Qv~Wgg)mg+bR#Pm?q=5*JCJi!IByjpz1558Szz979(!jl=2G|Cwsi^ZeieVPHETV)|c3unl$%ix)yt;d>e>HfAuCDE{c$ZMfCbg`pi^Y?9^$>kg3Ys$J8Q2I>)3COak0-1kDn%K=sgye$!mnP>j*y<`ZWMQiah09OH59yXFKtmoH`ajc0vfyPmO?&!V9~7y{!@;IU{$>}J=9*L;en8|rxI|}d@>`H<6tq4RCp8R5Z^(vNiw){l!ufI`dXcI$Be<%@|@!hNJ+pM%>bo_VE#xf+$OAb`A?o(e;Bo{wOjXbY#LKXgRs@?x_NP8TZ|HyU<;s+4&ygn_%}&T7brp68Qs-tiKU}45pMr-gOEtY02jX!NjjQLthyv*OoukO(OnOK#$;@VrV3&Ea4w;b>S<=Rk-qhAU9Rl{Fi?jkqgIq~l7~xMc<COyNYJ2o(ORGq8#kEQT9lbNl3D;LufgzL!DLeKA&n3pH*L2kNC?tha1Uc`!!>ga3$D}aEsVkCXfPRNYMrQt`{KOulZgUIi!U$vF-_~h$o^nXA5$l?yRH|fnKVG#5?={;$+O?xGVsk*jUgh$wqV3PyoP;-*iCu8I%0UAuM2v*GsO;994^9It8dQESe`}v(!4zX4sM8KRKMP53bqNBw}wsOOS_Du^l4%D)s%$_2U(!0Qle8|2!I<_)GHv5R1oUeK;5AY#H2B=IB~4|WmiwO`B(+vdb|?WZ*pU_QO1LIv7iV(Y!xDp-ABI679g92iv*+S9(@vXdnQzb_tvdBgIY}IT`Cnh^kMNn`wVb$5p_}g6L6ceYQM@i?=Tk~7oOp0cn~_C6A;ad`Wy-~`lMZZru&`4+BBQB1-17^l^qlUlF%!F7d0YM2kua(nni=^3uq}YEI96X<O0LVVz=l}E3;Ck-%XUb_z$!oBlSkibTiz0P&wnXyq=Cj-c~@FdFam)669kHz;Rba@NTn*NQ3rz`RE%^s8WUvv7jq3bc-G98`$fx=K)dC*LnA4hV)2=7t88|N+Ce7T-6J^iHW(VWJs(M1MC$d_97O=i4mMsB=5rN@<m{Tyng5jC_Ut3ztYW;^i{`|3JH9*3Q2Z_7XSYs!<Ivhhz+kI`512G&sdIQ(IkmO<kc`Nr;B>g)0EU)*xrY}DBjl79&|1H!K(ytbdcjJaLQ)?Rw0oX=Lmvntk>|AtgBk~rNyt}#2y$xEZ6)7-NVwejp#QH(qZfo5C-DU_Om(N6-6;eJz^G3e9^ggX7RV{i5I9(e`WtYt20^@dsC{ON(3E+X927Jy)%gFEY-0wd<QyNhfoGnAopTiq+RkD=qEN-6dC>^m{v*{{;%)&0prlUwi7ut|GD@ug+~(3e5od{&e)o-N(+eRB~{enA}1yl-d9wHyt^Z_gi>jT_9&=>_8^^%@5yQS$K;dDbOKMrxc~%N63)m$6S1rvlR;x;&3rao$F1kdg|$}bXeK6)a}{?nhHUgyJm&+NbePM~rEKY%eU|nmFi&tc-A%$^vM=`Yo;`JA>J2pM9M_MYj8)&t)5H0xJ!DN>uD+u@*vzWc4ved{Im^OLN;&L|&9MCp367l&IX%!dq9e((5CPY)rTtXqYz4q<wpPhg)zBfGp;xmV)>%W+thr+LfLcS?4Y|O1M7v58s?!m*kyaP|Z}blmt&IeOB$*n%542qHcgZ&?0C)&e)6s>c7|MNO0<U<Bm)pcWmuMB}%TZvCfvDX)7Gc0Y%1cm>Deu&rEWT_EAYgDVMB`7nmTIr6xAv54JcrR=u(`sfBM0->e4yxP`%N4iQHYrBhU5ixLgMCA<y9=EgShma;--OSeJ9#wih`>VU=w|ImB(%hivn1}1yHY^9+(_(@cKuNDnFxg>_`aI#1YUsQc?HM^{o$QtC%}W07%cWs<-PGFGn=80>DQsXimWRwW|WfMn)Dj+}k&PC=`|33Vf(`dQX1Sgj;%6k~hI=e&>W&5!-$xjCIWq)8)LMemY2yv?r6Am4Lfyf^I|e7s1$sYU;rgq3Q)lz)`TRmjyh7u94Xq716J1ikkn+hNG`RW%^h9o4P2*Lm@Vi>op8#*s)DN107yj=w8fE=c_Q8`b~A65xZ6-1IDv;3N~cGv6FG13044~u><~}3lQk5f5}QJ^rQ=#%>WoVQ%*Gy(9ehSk#>EPVCLjsi@Za#Tq1HiHwoCVd6WWy{>2d?BjXM9U7-PRaa4W?P>!n)&}{ptEBLz|i|0OPv7Dk}0l6pDhK74XEc~CqGH3p5%t#tS^<ae?$0_(_n2S{qc$J<Twh4JOuS;Iyv!%&ma~%$wDqcE?k3$uo4x~l}aRZGbNDCOz#$aaQ{}mk?w8BRviuk&5JkcUBD2_n*kHUz{dDPC-?@gVwb2h$k3WZPFl#3=EIcWIyb$m_gm7-sk?Bxw_@iIKWP@pLKGr`|s35REytY!%TDZ#E3%T01A4Jzd@YR{lj^;hegVbU0}U07?>$4FQ^M71SufHJ&A??APZmz+~8M|Fw#$(DbbMPYj&O$%9%VZ>H7@V}@+%c1(!lmyD2SZtnNwrF=9OYQcPEc?~P3qcp&Bi6{z_+>Ebw*>A^2c}mvO~HEt*Y4b4cVS@f!|M6&LEMkroVwAP_!>+Ctzd1dAed4cY71FpV9IOxn!x0Lfr#~E^B<}PytD+#q+8j({97>W$+3cAnq#nc3f>XH-LMX<c3M=*X2rS?o0Nt**K&?CTjsdecl6-VsCwgfZQ0Om7F@(DuZ89y6h2={@YMyYfG&79zRR71Fh69?FGr3MX1~-=Lx>eUIIybz<b7&@2{B1nFcwm^lZmMINTd<`A*p$ZI$XKtpADwyum+_f{)h$iri@1UCR3ZE*l|A|vp0g@ycoIPQj<pnIHOE$q1{TRZ$s6)vFjp_d%Fcq!W@&6(;(iN+FGO&8)GgjIz4@ZHL9WYZ%Zc6ARf~e{*ppXSdBu;!;(!fgqAle&~SNAc)2}uu1{3yI}L&9?eHbRwl?gBBE5HNzrOxv7=#@;SC1M5IlumPTR>iackx`Vzu9<^^z}M{A+|?n#_(qFZ|5jJBIh-S-(kUS-7B(XxfD+f+okDVChT5$^;H+{{w=pv#Au)SJ1vZnPy~FctAwF;8}VrHZ2dN_I|#ILwM2{dOS9Q4bUO+zSS^6a8riS4pEAI5OP1v1ju5)UTlnzCUt{H92kbzH8dn{fGY*P)zZet=ioZ_U{Pi9ZfaxE=k->WRSv(w6YMf4Sx6r}tkLUkgILQ3}yPTta3OqX)wEi2RWZCKedc5~a3J0UJx7~P9Huqm4v9shVfF7F?)ya1hf`6C#zGH+Qz>BbL1@h<so)ywtw>JYsp%?1yMdV)ly$rY45%^mxY`hWpsi}QM{usS8Fbt)vdz)i%um4U=_P{OrSfA2>)4;^=Z&4+Hcz}o$r|Dfbk3wcrCrShgK0-|k70p+`$G||G*Se6>v3Z6vC}`pfF}tyZ(uv?ior-1~zLd<_0D3OrFdueVsg<1pRDF+31VjN-cXQQNx15tNXB7IdcGb`LwJXVD!njzTBu7*dX#6GO@uLB98ik$zL#Z4K&n2CK9CO!nXCAErlcze06v<E<`V5$w#qd4IhGt*NF(G^K;bc;<5hlPsxf2%&0j&Y@CrJ3Crnt7IJ{oxg&cn+BTjt7W-G#^c9U%Nv^SxNZuZdd>5hP4~M9h_022SP@^Fdij5;~xAqB|xUcR8n$-jgP|1|teRSOkqMe3zt0jxK*zwN9jN`hp08$H)d$u!WS3TLaBl$b!MEOH$T1X%iF;dNq+3VvWcIDTh|xZ}6WMaffg70K$=Ix)`>gwA()gw-crHexX=&9rAJ~7rrwpXS9AiS%(ok=41jQ7S@li*&V*L&m>H2j&k(ZRCv(v4OxW9iVj3@`dQ#im|I7*+~Nf6BifeeNLUvO92XPl!SPa+B%7a&Lwo|sJoTvgKaWmZIIF5<`|5`AiZzyFCkB|!a8FYsd^X`okWUd^?XvGes$y3zj0JrI@K*^4-<jkeI4Q<@Vhh3a$8*<$+sF?Gi=sl4V%8)c9llNf?|sN8qKt5AtxK-`+}qNxSSx?GiYCVv*X`Y3fWqV@ibREkV-D#LTeTv9$~*3?6{)Km69ttC8mmmtI8<ZDnVu|!%8Njv!?MM#rmCg4ixpORlXe&vQ*$0)=gkG_u02lA$<Ps;Ce1aW40aR5xG!)8k66wG=fBAy2qQ_!{#WNfSiClDIu7z`BJJ5%KvsEnce95$!$6v)cb*qPq5&(AU?<oF^79-aE(W+Nc%neI*+#{Ps2CvpK;^igD8EnTiA8$TJU5Ag)u$V8XeF^=>Ena2?*IK3lUyiM(TvcM=0Gfj5Du)?^!+w!t2V+5Cn5AbdEHN+=9y?^&3A8+U$URH2CoH&x(ynO&%M+{iK+mRS8~JFkd2-82vA#`B_GYQM0^D+@%BDq*+R-wd=cwhVBG{bP1uouUM1K|v3qf8Jymr&waO*ssS3=RL85@!O}>03IpAT!T0mtq38%G@X5K5xzQi7X9=_d8857NoZq@_-l!+D}W{k?vMv9s{Arc|LN(+{Sux<4)O}_m|cWnUyz|e*<6TPHoPx~G2)lAKN5ddw_d!?k904RPkF5uV8ISc<24|C|x?2|Kjh>yB2h4IDcT>$eF27{<{M!YuUZS>k&R9gpo3{f)+m9plB7N4&`=?u|7Ol_QZ#o(VrO~xqB*G$H|lFRKYKBJnLSdJf|Q}$1VM=(VjZA61&`NLG9j@`R%trByd927p>>S-qhAfvAlnj%-ZWsPyck=F5@ni$u?8i9oE8d-$~J)MkC2zffc{TOSzqk)8%sJ3M*T5~6=Np>1}Zf78h@I@K2)g@T~a^C$B6$`+BA>ECQ7Ej_yE|m8f8hrrmv;?aN3UE!Gm_bJn2Dd}Ry9n<_{IrLMEsuwRSRHKI#9HgRH;dt&d7Tir#3Ys#X~aukU_M6y{LXkLtK?kPs~v8N5{Sd(0}l{7TS{*7X`anIbYgZ3Efu>~_~b^pCwgf{OmYizRuB>WS8H?G!R`R$qV6r^OC|w21Se|a3|DcxU(vGIuIy<-VS!2a;|KVuIUs(UtmruB|NT~7BML^g1Keyyf_<ReJ7Gl;+}}wQD%Z{qk6z~pF)T_En_?1<wust=Gy1^_YpoeAN%wqNaNGc~oq|{>63r%PhE|0h;6cUmfYFRlB9_zpe)pdES^M1*^H~Tckg@>`zdH-m2OapBdx&!f9$OAvDC@$S32pQ;R#rQtj885&ciAGUjdy$`O5D;55wtdWuSa_V*=mf8?NwX0gM;&@8=tG&cO0Mk%R-ht_l(WGd|{n&&5<BRK^8vs3l!AS9-RA;uyaH`TQk_bs_j137O&yU$3p3c=Nrin_ks0RLRoYkbVbzolWnPb{w0|26qg%a`n|@nh=oIVtvs)Z0J^?G3jgPFb#*4(;ale&ZJarRr*xGCL^fF}sm&+QAE8-5ARaph-)c(nG_#>_z0tQ!qMC|G-9FqI%V9v~Rp=NAk+Rz$II_p#ioQ(W4>H0uMUhKbDEOMsm4$2&)7@Gp->;UAH5Lq06_5oVJw)Qlbjc)Fvq^x<Scj70S{FQu0kGA`KPn?hb!HUg(CbEnxsOU52S1C_bWb^d=MZ}0gR!52y#8FSrm^p83<=(Ao@Kj0P6csDL4GAZf+WaP;{oV$R3`>nN(rT$>8F|lRUb2xx}Cr07rmTrW%ZMfHn-fHw&gTN+lS^>v32FE4qLFigMN5Ffa*foqD6&Yp-xd9^bvVI1w*)=%j#SiEsR@G)BLVa#&Cm72!0?5lZ;GzL7V+sXkJJhqMf7hNT4|Un`FF?a$dk+e8s|WI0sDtP=ph4UOsLc&&vvIcg^r5a>nYLVtYn0!ZrxJIqC*LTI2^<e`I}5AjcOIiHd!g!(m65X5@sOhkrd%lUuMA+jqUy0W~JOAvmdK>e_89v$k^8TJ<B1vtetT&!*QR?-*q>`kHDVafNUVMG=kV^<$b3kSALFPExCLjurZ%{fGqm^{ku$-<X7y8w9JUEM&C~`&vjSkpECeiA5L%7{)x4q+GR9qr@zy)8$`$%J~eAGQa6m8-Ze&(r;iN#pI0W{8y{h8EiQx5z9xdnv!8?g7=rR6fc4cFJsbNGAwfPy5;Xv|MQ}&t1K+y&@g?@zYG_l@cwcx9ucj?^XytoY-+NOm-<1F;7tTh-ed)+1r;a}xQx}|pg9{hMG?Pac%<Je*xW`<GezvL=pzbYQM*`(;NoU|w3YFwXHE`5`tea(v?`B!gv6!yflZSJBsm>0b;YIySN^mQsb1&&L;Cd0-)J51Mk}WZn5!mTGL|JZH&>G?c)|TkPvTNqwfRD1eHGMv*NL&slImpEkX!v*q$-c=K95q_%i<{B;Bjioy6@F5=R0E3gh}(8@bQbvAy+K<%$eNIns*CvQ~flOyo*KRE&D3hBUK94o}EdN;FiDGsbb@%1(at0c&s<m;bH2@L6FWcqo*-P5{b3MC;M3XG<Pk{klj$}`U8_ynefg<Y@_;s9O*)nc8Z6l(0T@n-T6XeWnsoBCHcj>m{5Kko^W7}u(JCyNFD;`SZ%aFl{n#KuToCc-)eqI$Gx#+ZI2+?FEDZmJArG}2znQ+T9YXBA^H+8T-Z+q;!K^ci9ne#d;gOQTrpU_U9O`uOu)taT0ZExtdm-k*pHf-(gZ039bM6+88PgZ63pWuv7kGbYAe~>oO7|skI@&x$a(pm87Qd8P0@&5BdZ;o;Nl$#vn}mxm>{Z`UYcHxsRLu2{g6aqI-l5G^YY51W%2Y%58T=(;C62KBf_1yj;y&rN=r?{SQfr7g*$j<G+~%*Q)(s^aVM|@`)EaO6DakfoVJuJ>zK)GmQ81NK1Pd`O3ZO${2w6_+pkNm2|sr%C^4{Zk{k9NOt6*AfVZT2VM~sD3RA&{L`7bOL>u)Ypn6F*Q3sK|J_dVv35fCaajRxE16e^hj${T~^WccdXA)>@M29uRKG*})n7Z^^g_1lBPo>uaWp@)Apuf-uy<DD)pFe1na2ecd6(bxk8~0Nh$hHxy<u6tfamb9?dTuopymDM`zm7@~!7%LXut=E)XLdIb{=iS#o6bzS1;ITaPa+2hhpUM}Fg&7jtblx97!I;OD*6Z3ALTTvS>r9Ec#%{+!thsD=aqe2nHM$?PTV3+$nU%Ohy`+X@=E7=+C>_-)a{9EBLd!4rLf_}8Sx>K7F8JUhMXmhHHgU!vp6iX7m~Z7JPS3SnerV^UWQ~fB*8g+c>-LmfG&^@!UUndf-`P=F+bv1lI?9R<OumTtt*}u5Tm2FCGRQ|oYk&m|IzzqbFW+K@jFYj-?S!gd~YI2vF&WSG@`8QnW{t@FiBclEwxS#_X#`+FAPtS*A(7&D{I|b3L=ddt#0qo(R=G5nzpb_=~QJrT+|`Pc1)M=B&%8z3tSc3l%Ft&&K_-<kNpLouP)oaDb0rkO~wS|%zl85u<I=nUu1X+tqQ4v2pJ<EC{e*!fsj7wXBg?VbNm1Ity7yKxWXrbnAnz`QJz9gn~rw#CTci#X*9xJ9jDSQQL<ukBQXw4p#2mtgrNVpO7w~$_r)vXIeCiX>?x79T~nYk?GpitM@zoK9!s`-1RSCU<S=4Kpr$H&C}a-7Zaa`?2xQ*I!x@K~ymWEv;39}~1FFrHj;|eCBsN*1;?w7+%Hc2@1|S;_WNHU;qAgEpw)Y+WvYA<V{UCv1@9isL%7<z=VsF8f?Rjp3r0ngm{aH7PH`;u96Lig8kchwO*R8BQC5ofpZBiCYmlN^x*L+=Oyp>x|{QW+%Y_xd?zZ$4ddWFF?SE|(H0vY95w7#5r?*k|LAQ+)DB7t;z(}l9wV<*!xh@6X<<%QENIjm*gy(@e!6jRKy#1QeJx9nuZAI$<Dv8u(@O6WHQc$#O*B!Kq-0Jf0t>RF24t_x|qz~=wj8B*RHJkbf3TEo|33Ci5tSW8S+)Q^aSn>>O83+~A2cjpkO0WL=$3WO>Q`ZUha9nSSz<LAJi^`Q0^=kTbePX+1Tv9JmaZPx11tI&zd+BPI8mfMRkUXRP4f2tD}DF2#t(b>M?xN2J}Hb%--hu7w2nx5p`Z_tuS%5EiqQ?F%H%bT^xhby9>f}%E~O$4S%AmQtI>8&?@`zsR^>+?11P%$`jPPtf<Fno7$E`qhjX^11_xJhsk6rY7)N+%6p(chI!^1$7uy0oBU2d9a9C7vNE^*hRn4u*44AKGEu>kT)&#Ip8;tkE;_&r(eXVk5G3;oZUk^%&Ke6`fP8xF-drAXV7=Xe+KRN?6~D5qBO6^Npzny8mJoPAEnOrDIqTqPa=%mzL*al`l7e7NR{=i<~nfm#vn6v=-bK=2<j~P(uLgf`gz&6+0A>^ZW-xR&^xOmUOrpaX;BvWGFSh%xIN?WT&5#n+^)0U6I2RCp>EK*IydIO?F)Ut#N`G);f)>8XHDnob31;wAYD}I)GOlG{eL>@3#!JVUym>&*bug(gt|<-)qkroAeV(nWh&DNY1zi>_Gdo79xG$|J5d|qTcr1<8@2bnT$c4Cz}EL_BVy5F|$vHOFr4wd9d>3tAF$QJMC9eE-T3@Fx^td;(AK4z%lD-E7CY!UE%>`yrcx*8ZhOm)~tRiE9=NSj-ALq7yw3pNHck|iaSo!#Buk%2|1<SgpqMGyOimHlC5>Vmky1SrTY&mx35*ON3PVO0gBqvelav@38b}OSg{7DaVjP=C<}ZhZScx`M?~aym2NZIaw<LQ4Vs0>m5_3MmOCrG?ayL6?Y8}fvOdLRpTIp$iTs}@pTHU=m<Dr`tM=I)ZEZYf3`oz)X(;8xBgP6i)nq}AHNjMe!(H<DQv4#l40%x;mtCa2G0}!I_%^z=3<Gr(l7Rm+h44Sk(WI;|8bLxY)oYp0o<)bU0Oz$r&k%0TnynD|%S@o8uxl4}dOo#7u|XOuN=wv#z~B3PKvo<viLDcbF5N-x65*^cKYG^UXuQ!da3y{_t9YRoP}-lZe18e8T{`!G6($A`5Vmx32^XvA#Ja$6o6Bn7BJ(RK=5<-)L9)qmh&1%G+B$+LQGG-manB~!XQE!I!O^)o;_<Rre>;hX<EqKAF46p)(~@ua5ox}B14J0hEIFB(c{8$BFEUp((mCnOw!$>Uy;?_BM5h0`S{V*)R88M&FJYEzm2OyBN=P>WH9ZaX^k-c02x)jW09j7l4Rjpcka0#~TAowgtp5yL63SQ{uEgz`xYznpi*r=tuV?{@mL1m01|H08!(&x<bVNE?zHUt8N$IsqE?5+lh<Cv2pNz~T#U0|nb`V(=K#2(fPht)*{&Ckl@G#?`-jRxNqs*}iwq>W=^id4*qpBDTqrH)&TS_qtjt1Ruc}4UxoVrw`ADp{pfA|KTlB}ROBbp9OfbIiJp&*L=qF=q0jw;BE!4iQihHs&0vdc}P2mfp>Kat6Z2N*+VBue&nq84-*KC+Z28qJSt8{u>?JPM<v+wsqiAmUO~0TGJ54SUZtPB+TPR~)=|kQ=Nqo;}@JjAVN+U+BrDQST+ImU4r9Jao}jK+E6wRFARe>a{(cJ88tgLj9@{Wdvelm>?Aya#0VJ4%ei((_D(t9D@L10%K(5LK3@A>xOZf4xUo<0;QJ9wWgBD^-TCzL4sDL96!Cqb&>pdSCgP=Y(ZlLQYyi5H8vsAIt{ea*M&W0D}lrnLHGx2{GPu9JcH58Y_M?DXsMhgs2=Ed4&DI=fhi4&A?=yu8X1C$Jbi?e`w_~A526H9YVzWqY;|}~auIE$L4aZ_yb>@Z1W>Us_TWCB(cMdu5KvG1yZetCpYz^gXfm+0qS$3U1a<6ENE7W7F<rodF*)X7_=wCoG9lxCk?(XxGvo#oT;DJd+;JKRbT$4Fk>c}W@vC6e_I2nCIIu+!<;XSyXfl}g$D5K!e=ayQ^$Tc(Z1cDT_{*9830<y|#vqa9FxKvjDB9_92Y$Hg({G(27T1J>+}f&3v@#TXJgxv7%`M0dP3Mmwv-s#V^+!d=Q~t!aM-ClH+X9;_diD6l+1CMuRA>Y024Ef+71!F(K<kCs?CgQ90p(y&nJ_14)|@v%=uR-8b|zyshu=!(TgG|c(FW?E%KrqtDNIw#YzqVCGJIVezn8M_At;UeZfPG1txtndzdJhx?nHi-j+)OBi-^?)(UDYJ(;Kb+%}}rjJ{IxI&B((4J|LVSFZnUTH$kHNFWATQ)+!%c#d2Db0huL4pkT6lt-6+^V6n{M-)g7HLH^6Is73_$usHr;4`rr&n)g7Mr%WyAPl?sRKjW}TK4{h^KA;%H`w6xfwYKAB=k$ghwrK!r%>wQ3Tp!vSjApZkg`{e_uFAb_x@GbU&oef*<q+4AR8GdpZf@~*Hg}wq#ph>?8A6hb&ZaRLf^QH0r%=6YoZQ9SBrb05JaopXf;4(EoobW0SHJ#t>X2;{E{)&P-sh?G$5%;JQl%*o_Oh81CcG1P@=U?m@w~p6#omqW-%y&H#Z@0Y@<7kgs*yxh-9N1vJ4Y#{xM9=$*2`<zYJ2VEfTf#b4g2UVF!>Zan<f*FGtB^GjgQpc#A7-wE0<+`XeNpdL5`ntZeb7Kol(PjY%C8(XS0B599C;og*YVsL}a*T7$qlz{Zt#77Q<~Ymz$DyBNjyPW59PY-X$AIr{)g4<yD6OS|}LE@~V8&h9#1>GhANS`fy61h2u=v88#;IURtE_xmQhc|0BVFTVbrMss;Pr(@>-Xg*{bQS_DqpTr6G(XrbMvxM&&~n3c?9!a=6q&y|4!r)d^IAly!7IaypHeK*j9YE#98UC#}~o!|@4Ed@V0XYEOnmx41WGm&>uV1QvCVT=QS?wUh-H`73kiiJuj++?Afn~Q1<%iLT{`X&S}`q2}OvkwC|r4O8xmqKL3Axdj)QE1JSh}|sFsBj|49E^FoQ{?#CGFCUsLpV-eL8S_3Q`{@RKPd^<*?BbKDOzM^;(*7LKdy_NeUtsvhRrQRK|9a<`Xuk%Td{m*q$3>DJLDRA>V9uZIrbJUE~hOX8)|^pBsQfW9Fe<<hCc{cW?<a-O@R5X0xBAaIYpxZ2b^Na6iw2KCCyLU8nMHonY|O^HKvhw6KU`z(MdzzLhAA4LdB^B+jlMNHX1L_ZU?J+6e2?nfIbJG^Ma|`@5SIR?~*hJ!Hc|T4!FF??y*_vyo{7oAzQyM#t>~|5Z7r+W;NwQ3mEenwD3DB5!ffN<Q*5;IuY0vJhegLDV<i&KLP}dO&hzi*OiG#+lg*OAvf{N3F-_>%jb{^l$`>fVefwQ+wrl2c$+mih^AF1RW=II$c9XmFFedn(aY2H_!K@*S7_ieQt|&jkG=bu3LBz~1JvRnfLC_cd<g{H-{QUgr<)YG8Qon=k<koBNsz^$y-X?#`3I9XWJXN-Byswo`0y^soet->bUOjVMGHOu7NL=6GAa@_qqJT~E<FR&W&H;~3Sdg;Fv*Nrb`_PbX2kY!DJjm$sf$a^CFXG=E%Royfy<37mG)bBV~II)IrcT@rWIk>;)K_6&SWnNn5(D~XDKU$d{zQsw+ls$dqMO_emH$l>N(F4!9oFp4dWd-Nu}2T8F(fY$otzQ#R=|(i$gZ_onDXBR~y!?MjLTsX`3$uvQ6TH)LB>=_^Pem(`S63JPdtb$jRW1)iT06I4S9S=elpX%59Rlj|-IZwi6Ysa&<jF+Jxqd&@R?T$lTmyt>Q*BnD3bfA<Q0JgTus3qFtJ{s+^Wlnr1*v252&u8UW#`+|>|@I+({ZJFvdz*PHEbw$vMVi_FdOQZ*zef>K7^oNJiMma(&R*f399%hy7AIJq1DB9R8yF=p+&Yn0ZR+K-Kol9qq%Fc2*d^upcnDK6aOl-*bY+l*io(!raoks=7-GMQLfLchbyZ;FFLBJeJM1O;rDTA_wpoGEC_Nn86L<P=g>nl~shWeJl`XN<N9`wF{_&Hs{dyrE>0BsDQ$Za$&>Vq-9UbxOpMO+oKTISW8V=sC%8G#=twQJg&pME$E$($rEDu7YW<SiW@sAenagA|zWtf9T6VsFbcb;T86s9NC#r6`XEzf5(*CGQ|LucN<xYuWQOa6&8%K+uogn%D4bks6vsNQw;6QT}Na$CeGM(wy*6626$?7*Rck#S3ZV~tQ0c6wTIIpZ>XOyY%mv;WDlHWw3pQhBh?|Cy$e7)&9aSDa4VEen9eEfQEVRvNLPw4i5b05gne3|yh_P}?npuV=`JY#L7(&Sq}2F>zbhtS)h^%A)I~9}yO_d)$flDC|CcXCLca+et{@t0!tVr(>98Ro1KI2@sMXbFu!+eKrvt>hMu-4&fz^bXQh@ghQe9D9EN}>b-Ejm7<aa8}6Ri{KqP&6vA|;=6)RZ{9m7Eb?n{KYERsAUvLG5>TLN8LWH+gcY#D#YLh3<*j_P$H>_@3wAJ5B>mn?LdN|4%%%<N|Q#2S`$1kz{Z`Jz*~CQQIdK{qYXUu>6@AY+>wf4Ct!Wa(J9QS4d;#Vev!^GWPH0L~E7^;t$^RB@mRZg+BhUFSI#wy^oCgr;NGi(AKA2PH5V0ie%fI?Jypw-ZxyqyNC)DEsxl<wQ_$b;ji1&zkgg;jk)AAVL^C9rA8(AIU!$`AO770x92_>^$6E%tN*(9<H>qzY8J&HDx7WH_MbYpQSrHw**3j*!g!&M5wV#>1yzy$Vfm0!(LOZC@9^s>bgqsoUm{Z#k@YRs%{y{O79D$KH?1>?7o7_|t}JP&#0Pd3*a=%nr4KS;!s8*^yDUXkk^p8nbX)p4^#ESVf~k~#s?ehX^EawJn1rF!`FVx@(R{<$_pjc&l#pZXHMMNbK80NEW>w?3{P8NJ(Ns@>8BRyIyLvuKBw$Iwp%cFSvC`a29||=1COenLn1NP~pk?Y>>JlT?$!2ZKrkWAOCx&LFUO;xi5LpOT+&m3$8Ig)}WkPPa{HPYF?5^;<tOWHgac~C9l^AFFPpbD7<~P_z3kZ8iqa<JOYtPjZ*qpR%aFwk%CQEkZTisWmx?CXL$(uA<zdF^UA+uc8K*2@eLe?1mL9{gYj4o$8It{h8o2NQ(!?bZI)N$2?5_lMiZ)4!fzxYp2@T6%;4aPZK3p!t(I@nErIer7_d8A@V&Z^-s0S#f4Vm@xS#-*NJLm~K>h|^wL?qEW|b4&CHnj`A9D)r;%&9@_kdb+FDE7Jp90rzqSe{q>#ozHz_4eK4_SHJ1f5|Mdz(tMuoClR<TOh+3*^5~87Q@Hj-&1yDiYBZ5;y7Tq!|7ZAcJpDDl4{l19mr4yE%!MVF1>iQ+2GIkIgPr6P<DmU#kN)kDm?L?ha(flER)TRX^$#BskO{7X7g(Lmotv7V-VvMXzsoUQoB<j7M7fJD|7*gb=SetsaSK;aa~Cw^hK}jU{#AXc@-@A}GM`wbW&?tLnA7K}$OU303eY&Uw)*)Cy35XWO+t1H9UsAfP6ACNpiu+b3=i)NP}A-I7*|SdC2;*)yT#llt5eC9`yL&3x63bCgux1GrdzFBa#SaU3>17v1i$a~u%NUb8ujD+gHYxKjVe3;Br4dh9Z}oKU!02}`xW~3Rs(ql$>a!skXqZeXkD$<KK>SS+>TPE1K%<Et~M|-Z`jU>+<g_G@1&wYG8yNU+~=m-FDebN?bycjr1$NZG|4RZ*MobDl7r*8xElA>1N<^zSyQ#+;eMvH8XN#}op89V0wM+>T_gI{)4=Z*LUO7Xs6uxJx)Y3D`ds!RtPbx#=jSgJexevWI86Z=@kh?c^6Z|*%F=uF)`!X>Td*Nso_BGy^=u~=AblL@(oj~K=i0{}{gQl#+3}nwmZZ@DL5kq`k;s^K0`~c+rU#}hr|eSUj-j&jE{&ENj!EEf8*qq^%GVT!Le**_&zK_2U>uDYlh9=ZHdyorh%@O6AyScHj>)MgT%?fzB|$e}a^tByD2oB;;O>%`gW{@WawIuGYj9f#84y45=c^aUGJUw{u_HZ6VRj9p*wL|LQZmt%3`0;BDgV*OrnEHfw{1Lr@(~c8YP}6W5UV(T^ZeYPh}W`)DwPOeH%)w&vWO|^Uh~8NLMd4AJO9e;;}s+N|6EkDXto8JGgvUh*!zgpOiFl6&`a(8kqB*j*D=u*c%%y<!~$0x2bv;}*X?^|W@?(^2KIG|hZ*YEn8%UR_CZQQEYpo)k$lSCJ}Zriz;7j#l$QQ4{mBEs7?gSo(L@R%HDxa_fHJ&3;G|dnP}T+(h=R<079)}@;G*9lT8tYX$l%IZM7SCw;WS}RuQjV}AbmXnT}WoDEN*~AbTU|@O3x=rK{|_jI#iCIYK!d1d<@IZBq&PiA7~=9fhr2w<`reYQ1V>^BNuz?wqbNMU533q1<<yHpW#y^Guz_)_PH1?*Zb)Vrde<Rn<-PAmx&R!hejV=L2yA`eZ$931o4D@pCk1Ufhxz+64_``p3WWA(S?XGqT(%_c26&<PtKF7Nzy!#+DZ~_+;ZSLvcj{S=+;L_nHd}1$-ynO=sVvFt1Q?N>vME|*@V0turyVwSZ-o_$JT36=t!n|PVOs8$y)vt$>JtK8YzSL;s%D1==Mx>Tx_B~+D%ejQLu(mKD#8@xjfmWAk&6hZHcB3&gkS}K;oYu>N8N26}Km7#c~|<08|Qs)DUXZCl@?05M_@!Pe~v#zQlM%hUSzSVJ6sd8rID%a;Sny<M2~rRj(}?^eimL!&}1&*Za$GLZ(k)FYFr^A=39TfJKhycdr)+GHi1T*ZpSma^Pd9s;L^oGm|=h900dU=0lPK)T#6>F%pn4T^~R)k{sL^!pwI?jj^MIl<jP=G1A3L866UME`|ciV5!qhE(-0}7?28_;>7u@iLpf|@o=G-98w}?a&C7H9O9jBLHVjM@{RvE^62RZUB@qg`XZ3_Yp^a>_5EEqRRQAG))6Z}@D|M!4xceN=`$+z5zl;@b({wL;++U@W*l6OCw5b>(3?iB%0~@382ZnIr0+USvt+z{i1aD@KAL;lifj`DPaRH339Yl&M~Kcq1C^$HclM*RsZ->(OPp(Dh)a&dweNH$1jF>l88~YkBeo{^YcOT+AuU#6Ju^_uA0RvDzkYCb;3KFYS4AzQry&nE*oh|=UP#3e1`NUtolfEwTd{Jn_WqNE={YeT2P)lq-=i;ZV=`x80{$L|8~b+hbe#RAePCMlpzOgs?sR0j4<gN$y*A@|LWqC1p=-m4)&|>xhfgs^^j<4^o+N1pZKu>MSx}FONncaRwf~D|{vjmDi>L|OkXD<D^9CHEr~JW(dJ0XC#<;h@U66*<B>3_$mZP<#?fD)+*MLG_0$U!R-!Vd<)EwV5s3*47l1_P{BGcXd^0$IC=I8RM6XdrIV|7g=5>!^kZ*7*^$#ozHt5!th3Th~tYbZrFm|jo#X<r(8yP45bdj*i#iZwqZkSU?v!ePvq@&)*L;MA$G>U(9-^(as*!3cr_x3T(!VeHh|m`$IRAiS(W6bBxRnas`_i+%FkH6w3;jq{AX(6ELDLnIBlG;;82VWds{<OE$k2CllNhAlhVtUg2<?Ud7TS;Wfx!r|1CUT`!C3G_HCzK{T`Ezj|ab-0nX`m5OCNHf!zsXy-;90Wt?@)#Yd6UBbNKCtEXSao1uC}4SYWAub>R*uV|HzZbcv%D|7WS>TSTxgd=?%hWNdmmcTJ6I!;P`r!R?rSoA#LyQ>UR2Q+&AXzjlIzj*=?X*MMz-(><db3%QacuOo3O4tmv!Z!1$uq28{X9w`u})Y3A**MHt={!WWoDNy4fJOs6cHE(?mPfaRI$i6f!$cWQ_><RB6e=0?ZP+w=z32k%EmeWR0Tm!@z}w7Ci`+y7CEC8r*e;(A+nyO}9v^Abb-3{+4ZH)n&33HSmPr$#0k>6`B3Rm-!~;XdPx^A_!npezHmx_{@+6b;86dbQ!}$Mud;3Z}S>Ey@_7vdL=nzAb9*>YZ)PEyf9%{fWu^}i<m;cYHSO8*gr3=DTrN$$7)?!1`dEC)_m1?<=6G)+OWd!FRPjz_92EEirI+P;(Hb)V4#R*QM1s@uFwbnE7XX}iWg2RpFOhaG*NCM$=*k#Yjmy_EC|6dVzh#MQz7ZZHcs))bVcN0N^v30j&82`NK4qn_}3cmmm|PUN)u+lo;X4W1eIf^ii>fb;i)86O9{a(lUFJ^x_q#6%@*anhVl2-881w>5$J&%_KY|+Kq!F-v0f_71T&KBJW;Etp3}Y4nK=#hF2Y4UC9Ci+&gn}k=Yn=<`u%i)Y1A$nL!=Y;U?c%E>T8T%)2<_cg{G@m7MY<xA*d4!!l3DL7{8n`VHB0r@^pL9VLvGOGJX~0Aw^b^y7C@=eQPgk*lWWKjqT>DXlw-P=Oz0zRRV&9%{!)NlBDt~;&pU>l5uTmeBK2c4I|Fr;C0JRp#S88MatRphiG+)(ZcJzBbdrrDoQ2&7>kw`0W7|EK)Bb9N_`n36k^e~6s?d4rAK`=QNqI52=fFcYDUx0LN00;xfuA!SUQc~054V4K5NzR3{gmo9ugRAhClIwU_vJ$;vxTPAcsaiVO?tjKJA(f$*^&UzqmD?q6e~J05LlC!ZZD&$ZaV@#!dTk`CAD>3Qil_Krw8pc7wD{HoVYUdcmx&E6G!2-ZgoSF`%l<G_yvsGealPLFpNth4i#B+J#NN@6pa$Zv0?enAwr=ZBBwzdfLDGw!V%L%yo$J;q^I(i}4s4wP#lou;KzB=#vXfC0@;-UX%)LxGU*T#gOCr3K6x|Py}0Y0xj?!@mu^CYJvRk>geLiepjI!Y*%Ki6N=oyGE%Hz1{QCxmswSp>Jaa@h7uaZJar$=BE!l7osum>iCy8r>d#A&G*WXJCD}9Nv9v|xYJnn2RjfG)ZN<WN1>h@3*KSQ756;njuvI!ou{^i;0T}VF=p1N+h#)|UV`XJjtZOHKZ&Mt&+HMyxG3h6xFd~|oJFU?rE@OwDC{e~Q)M}|0IdLH3f6EAtmhkE^*9aP+URvbO!l;w9ux7ZxF)TTB^sOpdfC{7Y8AQrmIX_}&+Dx~H3ZOi1mBZLm_scQj=ayilcr(1xBbYh7`x;X*5}`5r!${jD+OP7KXJ?)S#S7=d{q|``Y+qGlPBvj+b)tF^3kD-(8%J6C5c>eB2Nx8T0#0igCroD(x^kf1P)5mUM$k|1p0S^oGZSClX2^5Uf<W)MZZ5U#0KdAnSZ+x`K_-?4Utowwg7A6M-1&o^jmiTCJ<o|*sNt7Di$t2-V#gp>c??0o)SZ1K;%PHgtx?ubiVf~NmEjb;DV!lOIec*Zz<M%sqwGfEemOu}@E<g63E41SEjy&Ed3s~#v|b1>z8_WP+o`mzGi03D2uoBScX4*;*xK`iLURyBMHVcrM#~FScupLtDus<;`JRq+4&>dk)PVKSvOukgmD9_^m*`B{2_tc^lGqorlPsxGIn`b7>7h6&(R1n;#I-i31U3aC?QhbiuUJBrm+UK`CLYuc{QEPy!VmrApnPN(JRn>390m7HNqE#^Edcf1HbKnx4$awKJJ@?$AdHk6o=3lMRs$UfP3a?ijg-QpGQ5}ekeEbTvJdLD6Sy{D#8lkb+Vib?TDZPo6elPV<jlp0Ogl$zX{ddcSY8?6t=-R3*fdh$H}-Y5s7+c2*;V=LpxHM)0Zc=S1ep+cpv3?l_gr#OmwexJb9E|xx**ZV)j?iSq5_~qo}sIG)b}(tNKeTBbqvX8mpjD#taKm6^O3)ux8>AIz5jTM#npt5R5eu|4c6DkJ+9FbIRGeHP-e@L>N<J?v*R8H<VmMW3&1iJD`Qo!k!U2H$|mq;R{>po7lMHE)PY|56L_%ebvD-(Y3=6n*d;jVVvC?XsnkKi08|iTE^u4ua&TkKjLPXB2`Cg)M|Vy1uyb&fmA(vMAIRjUd0rnfP^ht69VkW{u4=yzl?I?>#t5JTjtcj+)Ba?c{tb(zv05qZ`No1KBanAy3HxoAVLDYxH1T@sRp<!e1Y@&?VZ>f=Z9MaTi8QmFe`hwzP7)_3!qWlIeRoq-n=3*|^Q1mxJrs^r>WGeuzNL$3o+#>i+n|ishtRB2GzO$fIW&UJ2?3G{(6@MUPrFI;PkxU=(iX*Lq~-{7e~H#7kT#fx5^VjQ|LG-)&H=yuI8i|g+G*AG4(NTWMqI3^dNE`&T}8C^1E5DT8DEme=&9~MbfyT58pSl4>Q5M<<pP0WOx3EK%6F|oru|7%tpAgSwpRpTDu!kgq-z;+-4=qWWR?6^e$a)Fhr0HpnP-TDzmq+4P3ADjF4`toxyr*ykgO6V(+vYZ0Y|)REiLsSM~1NFYb%lI%2ya?p<6>2EUyHLQA4A{zkAvH_`qWD+l#0qgAkWU{`jQ+R=Ny9mMF06{1cGBNDXgyA&N;3oB>5&o9Ip0Ko%Aa(|fZC#4uCvcYNc&p%^@dglindSeE|MX(Gr6nFR&q|IOYi)Myxn^nyl3$!Nm^h@fYHh`T=nzSYI2DY96F;t1AEndxA`F&3cT*m?I11@aYwTl%JXU^*8o{CqLc;w}hC&_4c2Y`ye84Hx+NpcXvciW+$m=G^`NH5Ok$b5iS~@v0qv!ggqJ77h`OO&w$Nzf_R$Cvu3?KB|P04QIgbi*l>6HmPGYd;rXV5R6pS_ctq9NM@Hh&MLwtt3B<M682b%v~Dvd!@=20ve{)Mk>f+-MtI;9gwi}YZvXLCgg`|z*boW)-ywBV3)ho|lq1RAEf63&3s1Qv`rLZu<FI~L0<4a@aDjeBKnLK3?-!%zFLfE}b8zWH098sGN+F3d#@7%l^4&`#eNR<jhf$<GIN<w(=UD*c2eUR&6<=eeUd6H1r|q;wAGV8AVg%Z>jm=pGu4BA00i8)em5}=Xv(&{34VV$!ub!c)?E0;IU&n>8F*z<u*pP#a8@iDwpp&`iQx#!2xz^^&!tO9(?v`~lwk~az*-I_6gbSZRh=#;+1hotiCk4%qRSA~q%Zw8qsxHGcX#xZzhuUzK^F1LS_DE6A=s*uWF#A#MhtSqnNdri(S->3+Uv`@Y7c(<7Xe>&)^%b7TC-3?gU(d^qC4YI3*F@A`r#N<YrSSMv0A-O<i9*aWhJk4rFx2`jN9`}Vk)@V1-41i1+62Bcn{Tbb9#i$wBLxD$Xudq@1CL&>Fd^JmVN_;Z!+HccdA{MA__MI|7flWI7=sz^2-87FGiY2M^R#RVT_2pUL;@fp9*u)ZcNY%*!llvxM+<7C&zN^+a=un5J+NsrAU0MHbQ|cJ<^#+U-xyDO!J$#{lE{fjI9&x%Y~T|>myM)uH?U`SRXbX}E~m+)%sUvfPUxJgL?gv#6Qtx9ZF?VJWHkB&k(Z<6Yt&&AxTqsl0sro<N+r~z&jJ>ES7knIFw7|U>RFR%4{jao+DG>LMr3cLsG7vhZX}$;(?p*YrkuqKnraGli>?Y6Ea(#*hguUzlrz_s0mD$rU)Zb|4qu@lcpb$Rda@O)s;_$CP*tSDP~xrbUKdjl5mcE=^^))Ot_S4%$+iib@)Y&JrPD}j+3hIbxpd4M5T|63!~My;<yBOaBT~++LI1%9!i~Jpr$xb7Y5S_iFw;I5Rdp9%!Q|&<Qf>2)+AJ#0T~&EY#}U$2{Bt5hAP;O?^yDv78!O2+6m~PZuRv`H=8Cg$zfJ=E$x0nvZG|URT_lB%gV{~OmZ(n&n7sM_-ZfLj<LI=_<d{351U@6?9RX&kn>1DoDQbF7p;ya5Fc&iHq!?oPR>lpxnqJ#L)FYJ2!6LioV?p}7o+w~1S!R;snQqzOlijdxDme#UN-{El#5%>~+u=`?!Sc+@rRPc1VT<?iMCacoc*O)_{sGDW1^qGCb?i7(q^Y@kElVz=C_7|I!Nq^nOP-yI!Gv@nb_l`2x+~xJtJojsh%R2Mdp@7#)YTf6!=p0P-p|lu*yqt>kae?p>BWS%kVQTI=`~y$YQGodb0m~jP9944X&m*9AY4>&lzZGx+t>V#SpMQ1Nn0l`OAr?jqmLtlWAD<B9D<w$1zjA-0-TUmLsYJvDS7tkhMgIPso;9i;p*3Mk%T@74xV5MTJD7IY(o5H{%H^R@^~K41bxsNk>ED=V`AE923?z@*TlltC4(orZ6O=HS#>dB>r_#9MR;9PaF#0^_}z}#DU^vbWGERL#I9b@p&Shbn9_m?)wvMIzU6j45v;$fobY=p34J{@<`dzg08sJsoc6i^NR<!Nr#UH$->Lhs+!B$Cg)vtNR5A>RSJ}HWbVNb$Q9Ch_LTeU*UC)@qGeQso!;XTYS7R=vXn75gue_K!tM^BTFj-h=c5t#0whUp@l&Gh5cgl2B&u+IjI+BcBpl3ME0qrhb@4jv*t3yN07F3HC*&gGyPlnr|8!_L4UUOo(Wa!BWkz<RXW^+17R$>#n#{tKjR7YA2twc@OOzW2E0MFQOc@MrcKjP7ixU@r{2`Ei~r$RDH#CT4JlY@lC9n@T3I;qGbOOzZB7ct0~1uk3$$RfQ*3r_HZpfqyM<um1ruQR)*P%6H*HzAX~hY;R@NM{3L3v<YfcqhEFyJ2RV4+ij3MwvKeZ3G2)unLcFt<@lZVtZ+13Ey(Q>@pn=(c@2T>ai+(Vk%6DVt~Gih@y40w`1v`oWPCAPb&a%3ROb_N1yrK_(+BzY<hqGHyixyE+(Y%n>_@F5Mdl-n)t;*rW0HSIT4*0$VGGk(g`B{kD;@E9s#nS1`mdpSht4{FIQ)a7`@Vu1Az4WJ_5=kAm^jc>NVSKg+-VMAr*W;*Fu3RsPl!G;*&nQrJC#$K*?w|9QW^HvZS2t-NQ-|P3%rVD%kGrGqni7P-rxy6t#sv+Mz&v(FC~k+ZN}YK7kem?N&Mf6ats%ozb%2^P&E{d<@u9mZr;L!au_o`Pi?yFn^mBx_vJ(^r00x>pc$ZK>(GfqlzSqveOU7cWp`8EVQhz63%qZaV>wB@C=q%t1AG=4q*h`oMrTYWP?!z&k^Qa(nqQ?y0VR6q&*o6)W=zaRExHak=+P{64kL3>EM`h4zODY{j?tt(ySWzm8X?bRQYft(IK=jN0cdrqYIsVU#^T*uGMxWDxShNsO0|O+!pOIsoXbhzMcT^p|kl1*kcCj{l2%VeU6Rm^z(+FYK-}wX0bC<tUr}YWB8Pvv1EeyNotpH^V6=KFy3H3tZlrwJ88xhcWaLG)~d1Y@Q(AN!jNiT3jeaB@Q$<0>XCv{VRZk2v<0is&uygQt=^W*vQ=cR%eMeD(VE9jIBDQf?`A>V=%t^-3~q+*cZIXM7lQZR*qQ|FjB5J?-VDGAB^(5GKJEeb_UZ~R#k=`$%Y5@%(&Z`~RIg7QE)x<-cPTePgN@fmdFgo=YhgzeOB<-MH;V2G|1|x$75>v4Y5ogpXw5Z@Vym!Rs+414$z;ENrsM<=Y$3Xi#$w{SX%V1NZDMK>Nt_KgERj{=%tAFpgdv0qgnV<KYl!OX@Y5M4WkpBhHoUv?W|7J*IvIq=?fngbi<Uuj;w^&JCiO$-w2-F^YwqMdChD7t?3jk!Luf`rt@HHI^0*Qo#-b8RsL2WWyySN~N;c`(z9N_#ge!i!ri5fyA4?A{e}9Et4)Mf@qMJ!NP#Oh~9J8!{5Pnd=XNcZQRXs&ktV>aO^c6ZwPUw6ueHCjDA4R2xMdeX+fvRfxfTR8mRz+bUe-tqF7^-^0EBR`Ma|2twx~e9`&+p~W7qJ}4+P#e&wRB}rZR{)dEVI`fH0fFDB7Z<#3@2T`g)d`ou{Cvoc$B08HxP9e`5UN*Ha0AX4G*TBZpA9*<-S?c$-vGnu!3R*{9JRu?gGWH>aAY;7lbfK!nQ74t`Ai93fdJV6u4bG)!&9vr`D>DuCDpd@0Ib_?1vC}@Im2NS_mIq{^IjzA;b^KL4N%ey68qQt&Z^*&f~TO1mIeKCo>s&_613tB>elkSuRU3olDFeHS=mOQHt(8F&d{&upwJoiu^6<C`;5mLGJo2@Of>i9fN0#gy<d<BpE-P&g@ZOHiupa!<*Wdc9!ci32`ljTnHP2f$hAML__}>-)xA+XwbEx%$sc=Y(o6@uMyoaTqV&W$>8i+(qhLWFt+`lo0vxEp2q^reO)m#B#&HKf-;9A5rEOJ3?yr>jMdy)2G}FmW2&%#e(~A_lNg{RwU7Cler)#p2^s9!Io^;O2t4aiHDf=c$hZ5YOOl~VLgPwHNuUcT^6Ow6{bOP^@vzmw2)(O}MUb@G0A6wv+oVf3IxQsLUY_HAh@oc?P?tB$ZqG!CAq(`0lXHsHG>)0zoUZPdQ;3-_A!<z(T7>U&m_S^ATBb{MrSg?#$@h^lr8oT>iw150HM86_+*!403O`f_evxbf;$Z>bKgWvD^6{?Epr8RM`23}tXwR93SWqSp0=Ed;Z_}**ag8n_OzMLOig3G{wDhpG?5Fr>x_8}dU>2Qu_4uDUx`W#bj)yvDixQ}+MSov-L_@NV7u@LfU?@Xk;B!^M@jvJm2w1HKINPN-P<>KBB!@{kSP$+;hTp?ipnyz}*?;wf`;3cbebgmE2UcOjlAwRaf(Z-YY?czG5cgsY<)>qf)v{uaredi1C8)Uiby`e$v`;`NT>{}_+h?!ke9pD+D|h?zcUO~4)$orqHVa}vkd75JK)QmgeI`FsSEt)=i7fQD4ZEw6%ie!Op$TZS63gIn(1TJvBi0pSSMbLiPI=I+@f<^~yEJ>E@Jn&AW@tM$XXr<gUdjd_>vI?Bn^#vHd}`VOR@xa;0#&c>MqM?egmo9esA_254wQJP{wv6rGgqdQFYlh@08Pi~Hhz!Kn4}!g3#LW(d5tQ~Wr;tr$Tr#4WNZ6$@ZDI;k9Zwy3mCkV<j$Wc_DH}=2_HuoH5K7gWc*+p{}&FAErlq%JR`(41@Ue?%!x^sY;H%I{0jmUc}3jBkmp>;e16*3$2xQWojS5MCN^Pd188h>YKBpj`p%b2E3tCL34?JatTQ_}){mB@qrXTP7G;2ja9U+u^7SoWTGBAmeCQ)((i=zMk;z%l9vhozr|2<uf+IA0G)C+Olx_~lE6<E-T?B-(8@kv~q3CyBd;QWcP(;S;(cm_fu*;N)tFv5jy9pI9ZT(eaZ!150w9S_%)$GTq;N8Kz-C!yBIBBvW<NznC?+2_zwwJ(c^oY>etdtr)>;nQ%#OZ@(2h?kj;h#La#m%>mq|>6)tZ=HR(n^DO5gs`?4#}edb~r5MsD`#K)91zoTIS+e*12JV@hO!#y7o%cD?B6cB=<M4f9z>zAQp5R(!!KNl@-@A{ED!d!C!nQ(9mYj$)+QVlC#B03`_yBGoS4%Ta)kkM^c29=?dr*9FAXkTX^ZNNsV+5Sli>=&mz{2<(Ek6LVkHe(SH$Ki_+0OC#QK9mL;`|WU(vY#^npvM6?MA5@d{V@iS92ED*D(6(;Lw`s?rxCFk|>;N3+7czsDETCwv~$qL{&fh;)VkXGp2EJb<a{+~=Zp{SIfv5+A}qF$f#fa=_)5+kYUc3~Z>F7X<N>@bGwCuiQW@=|}E<GVILEgkQfBv_0*7eShaFKYFwdOw3A8gWAAFc!0s;pGJ~etBPW;-fz04YrbjNJ9Q{HSV(jQ%loOGRgbedOi^eb>%{^cauZ@TMCD2u{{S7cyY1MYR4nZ;lM4NrHqX+vNFx(QAU(%Qa#mX)KE8)A<@{LlRQOgq-n|!F#sDZ3^c)R8yk;Cp%sZd8g#hCA(MX{%CS1*Vqhg1I%G;Px@RxNl2*aEjAs<yXC@uBCpsA`Q;q_(VXi`#3JmJF^#s>mf*c?fHI?3%N`-d*xtC-)5s0w|a;ju-?Q_0mfYVYDw@d^+j2)EOa`Qeq57{<vKG1o6l4QHrU-=2FgR*NEG?Bu4x>5G5G#D&voFYnNqPT0-mWh|9NEYCOqrUu@6It*&WX>W&Pq6?YAWxkd;nOC7(m{%)Z=?ibhmc0gMJke?D>hEgt`;a45isgh&RD`Sj6yvlJy1h5rf%yc<S+3i{SF>yA@a6lzJ9dH{H`vRJ=}xnNkTmr(b2FK!6TEGuEgP>0SctNR(-C^|8#Fm*R1~%n?@ia6av-2mq@ENzQZHw7=v-k*?Ga647juvB@baxx=GDO<zF1rfB!;<1Jp|iIY1)cKU(oIvEc)Z$*2!&liPDYkxtWlC%M}g6c`iv;>Rs@rLn8lE%N2G9J;{Hi^GQvNgu7kqFm6+WM%>n?bVS936bXSgd|{S84WFKxw}7<MeO4jUY#to0?!he-VmHtLEv^mP32WzoS}9B(6nCKhNTqPvePohOuhxhYKY-a!{65aGaX%>MwiTnXRwTLI_>qJ<x>l=k|C?n>U&8txCBMbP}nr_=TMd1ulDXd?roC858OovPBeTW^Noa(GF7cCC3SMZ-Awwvc?W7+E3?qIvs{8G5~a5qs6ujdzMHKk6P|l)`#}%x*n5V8uUC&uDtgJOlO_PS0*0}Ni+K7IPTE(o<fU=Qf*lt)IxAS)E_=QZJ|rHFlmQlhWVuH1&zY=2!2P3M#-x7TzEY^F!-}Yo9fCN;>sa3b+Rd$a0%tTl{^KfAt+0*E)z1OhjOkcuZTL&ZKU~^8G=n$0e{;!-UV~mUuo2HZJP+$Ue5svIMzrJc4HdK_gkJ$r#TU$xSfnyv&>uq*hpw|M>+=-P@YNK7#FCvshY_K>xYzn5#h|du=_enycQ(Wqd6h=*EfYZoGClO1p+NzlEhk=bRzvkf9C(i^r@(mRAQ%-^x4&AQ5UnW!)uH>~E5l~nQ|o?;dy68Rii^tobZ4aFtug|3;BqOCrMS>QGaht#0--aYRW;VNm8FGB@wP0EMF1HM2x~wR#hjiL$tSc=q3ORr-bj_aYjpd}a2j{4W}_<E7NGx9JmMqdcSFmi=xaO@7*m1KQ%zPNj>$1lceyx`HZc1kg_nv8?5aX{V#pug@zy^ibTeT(rguch1Qgbdn>(I0BRybwf=of16nAVu4Kk~6*epB2Wdaa|ihM_Yku~AbsOS=A)}dwl9qXEBbmB<IG=fGp{WYu}=Y^C>HKl{k8X_daa^Un56hd=9{;Gv~c#DrW@%Zxxn*}gKWDt{AYkN9tH8n&uP0bs`8sU3l7C*73RaQv6sxa6rZLkx-_<qn7{d#{c;0eAUL-Zu8Dl}K=3812c>%uU&A|xH#jILD}9N91}77{aD<i-0TznN0<UN5{YANXo=>k_GPl@`2jLi4kP6iKFnZsYQ-$Y4G0zw``1XC$;0O~V^fyX%H$hbXoWQkKoiuWsp}RMW#5>GDEZ)Jw*&nxYHFwF@J<T~&jnPvuynUsS!IayCike>M;PkRmXxa6b1}n8+=FK8T$M6ZSv2aHt=L2nyN~c_MS~N6?G4U0Roo>z3<`>@{ezN_TOSbsnCp=pMK5{WQ`L{RZbh3Zahroz&sq1X@?Hgs(+Z*u821xh#CW_aDA6I|}6;sWl12Y5}w1!i+8rzmgO9mYBu4jrc|0cZr=#(Zx?vd72n4=!}dG|JNAW{rg`Yu0&drG1hjIo^fG0dtnjAx`fwBp!FhaIyEqcVN0GJ5o>2~4D%5d5Zuh{>CkJyb8>uv%Q;}Mp>qij6Z23cqw)uG#F?1#EilezH*}hFzCuJhIKIMG2DyPO6sFE9lfM)x(KWdQesAPbxiRen@r1&mK?^yBuslMgWFyEN3qI}Lp--$au&{eS<&@~l5?HELILRUv7^S2|AGEhwTpHo|3U_f;3t2<wWx&#a2z(*yZ*i@;z>Z|@hsE6<taO62U`sel&AoA3>SqI9^QY%X2c7g2Z;~bK<ZiV($A!dgo90P{K^@4i8RROGFVDO2`vi?gl<cw?KY#<2LPOI+Z$C(T<v&<`1J@$?($|#caY|!c9m<47h}7>*5SH$-%#|xZKtx;Kyc==T*hT*Yornt{#woff4=g&eHoJ%#==t7c(L+;FC|lNp1kMS1+IM)sTwxsZZKi44lSjBH?c=tZn^4@sQ~oq`a$ImmTkbQobGR$^h4c2cDC%zt$W`_LEUy6YLYr>Di;x5|7Vy~9um?SeEN2(zex4!_Z`>axaq?7UQ`pgG-@xXCiN}_Aaj%Cr?GpHURl&qZ54SRT@{UMsk^%9F-u($h;m^#PAVhYJ9&rq2g6e)~b<ZC0v}@;X{@3p=JcHy!7{tfnlxaqVSAj64)LUg@QKeSl-Yz8Ll{+7Zls&^_;_J;y`bC;sT>S@$!TCGLVf;VCrT1phF~X&dtk6%b0mzdOA0`za!g!1{UnEqNqa9XRr9wj)Q=D&Gm!s6*IGr&F798vSx6*zlr7x53&Z3Guh)>b4;2Yn42KpJ2me(SF0ftv^*R;W69*f&Ry@`4Ii(L?wH+<(CHhf>Uw47<-f1IDWpr79xybz5^Q+y`EUf%386k?H90#X=3NF#K6lgx4l*(FD9iCp?U5tN(EcLX{qBPxt*-e=IyPN*}A8bSQ%mMJj0MXWF6;4$sI8Yk>V&yMzXaN(`79s>9ux726@hCu!Pf^;^a2!gyt1XEd`wI~=I(B+<t)4|8c@npQ_FWzWVv)Sq=yWF-aRnc6kT<-e7Ps8B*FqYa~@j1Mmt}vJSEBVpo8c{1TpPQh`y)g1^aXrd)4p*%rmt@t6bg7dEH{0i+)c+XH7}D8qUv6=HhbJ~&Q0QmIC0a|E|0Nv_g51T8{J!@=|GT*yF!kymBb~jdgUP#m!eWu`O78v1X2!_iwicu3S+H0PLOJS=Nz+!{O$&47ozoNlX46AJ6FYTnf*x;nMwV4QTfl_QE!U%mDPaVKRL5MJD?XPx^f)wMp4D0tcsJiQqou+<xi05Uz$9EHevz|iNi}n_*ARws&xy~L(!6TC*f}@V*2*<3v{p(ZNL?n60<5(--Nh^#^EQgUh?R%5fhRRje4P@SroxtZU$%2~e%2d~<Sr-yCAQ(pen~iCLUrKMCgnYD-F!hHR_k1u7iVKXuA%RdBA2USKLjXy`u*@}w??aZ)%^y4Tk@Q$?bB5QaPt5!WV0oEkYE{2-J%{0W21v@SA?P>Rh!<+lns+H9hXX~;#h$ArVM|F!Nj7c7XQl^4RDpldSY-gA2Z^^3RxniSAf*8^UF->Bq?kF3+ZT@z0LCAA8-w%G}$7+QuSusH|CS^acaD=<#qs?-SWPbJ~?!5)fSnM!$w^Q!aoP_y+3Vd&)78=c~fYInSkH2-RuSisHMdK9nC!X<0E?A8-ypX`!X#T&!za_tC1-CyjkDEEgjr=j71gN@r_dC%+UVWPB<kPy4cnp_pee%u)zea{aOyP{6D_wS3#~d@kh^&!rFeiTetJiXc}_E?t)J&J9V9WODZAP?o2_x6DE(^CFISr?X<sqI4h3x{F8BHV-V`=Fz&CELAQte=6Ll7qq*8_u=Lgd`G%PUgzuaz5O#-9Zc5?^xq_4N$jH$LUZnzD9Q<LW=j7v|K%Jnog?~Lvc%SpbU~_fz%><eUGd-8v^5c6b9&-{<j21XVuUtr&b0A#S(Wb=Xo@Lr#b-4)^FF7lz?UOq|aDW5?qY}UafF*l`>eL3_NJ>BzVxz3oE7Ic*w;%1<F5!y4Y|{c{gT;)y1t${ZEn9b4Bfw>JaVD?jiFFRuS(t1WglG*Ob1qobZP)D0k9KL~q&Z3JdCW4bq4C~cO&hW?8+m%{7BiSa{0+RYf-a*0HxpM?)?ZG#-S4xp2E~Y3?&WtS7$T%$HeNSp0;l!XCETdO52N%&*AluZ!%)p=?ge%Zs~GzP2j-Bl8aVCgtvFI7MrJu^ePyv54+?-qRnJRz>42>;U8TDEwPh`=O2<;(Sr_YBGRorlya`VFSDFll{$Oe)Ezk9))&#U0OP6D8feJ#rQJHq(No<8nldn~T8IXuz?q)Wm$250@tsr6$AooZe2zIoD@WOAN%ELM`hD?tfEgHpImU@qh;piW?c(4XaflVNnV6hI36xp{l9GDmIBYCb^@)6Q8zaiV(wJcfotvm5%|C3(u9rEz>%Y&lv=lkRuuFmPy#CLyAMiw8*K9+2qtTp^30x0y2e24~S!*r)V@!#ArK0=sXlA)~N6mRq>2u{H9_UW=Z!2&0ILY5<Pl_@(2jrC+e6KF;eX1W$&3P06o4!8;cO0-t0Zs){c=$73O6#_VcASK>r6wK9f^<7Fxe%~><*GP40=}wTAK2o~8A{!CL+8SM6RmhPY;F-dD-`*eMPzWxYAhV~KOnLmKn4Q~0WeFqJkeZej%sECTyKSNvzX##6y+5eM1y*QvqL3-#NpHlWgAI|5ycjj9z$@OusC!-_ZS;@c#y`r~7^z1YrN6!OgXi;=n+L#&V!y@F<KJw<@R0^yza4@mAkMV|7b{dZZi>GAx%8PNM6zc}`j1!+>LPd3M&$(2W<V+&rpeZtcLljAJnSHxqf+i9#m)qTMcN}V5WaLm!$Hupd}t$X^mqR&bM~-1?1&DvFz}sL^@P`A{UJLrr}tyi{rdrotJV`frhDS@vcyQ@*c<a8#K!$mw}toaIz?eqX{C!wJYI1`qlqv1mNiPM8Mzk|a8Zc$xa&sx-!XI{CFeZ6-;`}1tvdyf=9g|0o6EGsVg9%<_r@uRc$_~)tyzYp_vSof33sX;!xkhW-2B|?k%6dieG1w9DCy%+w0ROkc3CUbXnmjUFq7Red#l?MTRd6h(@_-2dK0icj6D@SAjBUhE)%^=4`+rG(H(4JwBonIpIBj)lXPgGa3uJx_Ox=2sHGjakjC?7P=GU8^cCIRZ16e`ILV=mgP^b)Jsm&NGRL`7o>iE9%6g4%K=3pKH`5Y@c<_VhB?R{V>FzUC5;|yNlvOYs!I27yyNs>I-0c6-6?fx|SU?u?C;#Uvc<3EcT}i@!z_&_XcQ(x5Dy3W+1iQRIxaxw#4fr$%C;t<iA;@D2GU*^&Ve1A2k$$DsTY#W*@u1J|f7*%9f%a!VVTn%B3A0hLgEwW-3B!@hYAfrWGdO#9*8)d~29p^r+?p)&yA8kruyW;sM6~8idm{u$<HYUiCUiL5Y=A{M8T`4abuq<~S;H0O--GVrNKc=%s_i@?I0rHY1D7MSYqG>~XA0~!Sre$Wmez&?f&<=dufervZ@>%lQ12@z045mVS<c&R0<Muu?*8yS+9!f&IK%7vkOJ|dC%Bk)7P@mSh8cxEgYgj4^YFV3W2rLrmAdz(UeRMiyf)CRye^V!X#hG^33|M|Ia!v<eREKfn|jWqrxK_#`P3lmS%uMDby+wd7m%5^2(Q5HbT3TWCsBl=ripSK6+aIK&LizH?|V$Y?Nu=!$1#lt_OPK4GL%ST%|c3TNIiwGe6Sgu%L}JD*X5#8%6o~W-m=%c*{afyWI$s9vHB3Kp%$8kU4WSB(yXasxk`30TH`uatnz4XxJ<coalKsetV!jE?K2oxQp(4>t*n#D!)7eBOGkDPAP7?WXh{BWIU?$;eIUh+_^}JI84U@BGNS0`cJS+hZ#s@CicoW?HV9@oW_5U?S%ExTM~)PXzM?Xa&1)V8ex6W(TCn|&TwF&996~t->&-%BtWNRhQXd*Ee8a3kOIixfJST){M7;XpS?iQA;PqzAa+uJz)fXybB3)uAARoX?>L^#%jz&TGL1{||3{d`_KymN}4%YS1*6gfCP*>5-3-X+W_{pcW{rV^T#-#1^+7c0P-WIV@wqW5ZrUOUTylW>eb09|DZjgDLhF!)>+s|wy&UFm&)XnYHj<sWXf^84q7I5Kx9m*@miL~U;n>4gC$I#l(S&YMDt#;{N7LQb#75Xbu?!~5~Js{X!j8JOKaH|<H>K`6XJ)_P<`1$kwGeTY4Xa#4FP@It|dh06A{c+u%O!LS)%wmD_$MHL>(e;N*-dCB_`S4j`iJXW!jEX^`UxAx>N)|la^MXxsG92ld3*q4v8qg-lU!XltwI5~3{G_jx`Bk@#6)Cje#f=AvT#v^ZAQZjPHaHH|2480)<v@af_n<TZSp}~KGe{E=ametz!vSM~iMC2#w5hOi7#<#}(uF8JB3PO>5ecsZE0O^NovQlE^}uN{i^xID(b@4LzCR7&F1AA0Q2qp|GN;Ws-N7Bgm!qOEA5_B$RryuCc2Ly>s<QVRh3sI+>PbSH;G_dw)eyEoZ2OUKRKVFEqV1BzBQnDIxSMU2YRwnoEW=g)x>oQY6qE(^6+)h(MN$vbgFXRdO-3<0rzXS}xb+Y=;i7DL2mdrLn0F3fs28SNqCKn^f?Ggnt^ae)VgpwNw%BACBQ+~VJn=R7O=56`^?Cuf^K4UA4W*eTPi)EaAwEo|EO@RF<$WI?e)_*BbOARvl^kuaYyyaZl+o3%ArEHIyu%h9JgYhlI}jc|-1afih{6E*H%wq7z6JDECJfk@{JN7}`G!4kQsrO|yeKBTN|R?Mdne*CJnr7Ph?WoapbguDT~`@j#$|cHrNe?&oN|#jrs%j>04KN?u<yj<caVQR;9^o>)h5yRWz<zK!!Ilbmk-un%+}{RJ(}!3@?Fp|USUk_V;B=BtPDftX0(Kyv+25)vHQ`F_EkrWHRaR9vTL8O=4$0Hma}2CjPz&2s&X-qhVrd~DYu?XpH)+akND(Ge)E0SW%TgdfZ!%p)nW+zO84zLGq^9eFu6NX`*956S~8!4O7WDkj^1*{;bpB}FlVVP$2QEX6^ia|h4^_D4?ojQepH#=GdH?U2;>rSNbDb7b#ijZce>bl7D~G+fiOmF3GD~pDD1J))y;_J!x2{TP6A#LFaLSl+!PBGSekOxsQNPW0(2fFXIbAaF7&URlJxqi2<;CGTLZtYyD9FmG5(F2*%JZ}H6qf2*CItVD7rQ{1wT91HV~(sg0A1{wq8wkFmAi~50o2>ayfOt9k3|+%q+Gn(u<gdej{k5)-JT*DtveycrS;MfvM>?5cg5XeZ?|EWW)czA4#uBh*HAX_mmh#YR_kvKz%|cj=MK#)sVmm<>;8P=|`w120gs~%bBiq4=xn*tTb)Nc6>iq<HR}As4m+CS&lwI1P5GbMRAL(Oi<|V1O&*l%;i4YD@Th8&IsHBnr7KZAH&lTiv01NDS5%wNCAOCx*vM-B|v{~P#;I#4Xw7j1B~af2tC2V+{O=H&`HX(o=QzRHsj>xeBdoO%Ihdv=CboZN*&~d<NjQ`g6~Px5(`%GSjwe$6xcdrj_CD%9a&+a-?yI?PjZvi<NF(=QDxjR)a6tCP8Hl9KFq;UU4^YHyg|@0tficgD4q+UXO@s#jvz&b!+PJQ7(m^_O6W~+^J4&aFPxxicR@>}moC{4TRHi9{Tt90URM=)X0qdg%Nkm)?8uq)R(mWNqN(*Zg8c!(gv^td_40RZfT}x4m~yEa!exaq`{IRG3R{}awL2tpq+Y%Nn^Cr#H>fvVh2VV8#p?PW3^WgHO8uCJL2-lliz7WTI`as(z<csaAlOkfs1o}<J&#j}PQfL_2TZu=IpO-BegmxRR-4<aiS<mESP@HSu@I?&3d2gA`)x{F5&A;^PJO75Cz}=wc#IUM5?5uhF}FF63qw^+69eQVyD-6|mc>@*ecIK+W4|c17$n$}IkUSk3f!F#4|+dR3%kZ^z`|bS?%^!Bq?~5h8r$k@e-934y$4?{P)G7F-1T}`fbKJHHt7~&2*8k8Op)k2V{&8~Yedv&DWWf8=GvB&C&%;ydq`0W>2+VFOEM)Zlifk<!w*KckO|7~4yz~8#7!CtY!}2tY!IYulEV18w@W%Em9KeH%3F42<o;LYp6z9cdu~$G@N*e)G2j|ux;f(5-}*p*Ng>patK?nh&SiPD3DhkpC3i)h_|kR?o$WkxaBEU*PZ8q{e2gg6TebWLE(-dE#d$nhesxfBzi$VKGnR={xr;&y2VOC3AtWN;KPpL+Q7^4Zf(?1t)}!gdgBNm`Y*|RJo`ux*%ieq$Nvaf*D5Li_6VZ8?V2TzB6ezDY8dSoT(6X4KZfjCS{Q3{Zttpxj1M^y*V%TcBAX=7j><}eXHoW#Lv?XEs?J(gnO&%B?K!Hkv#5O8{AmXP4%6&($p9oMr>sHHg9)VP)og!!?+swlaJVvCY{`crZE$9`ymkJ__3d~=MAXH<-v92l79UB<a8@hkKHt5Z)Jmr_t$+%)K!!vHRJYY1qNmF{!Sd2d*qrRnUU<K)D;!IL8ItF?w6ei5}tW6zHdiHRuR*Y79>L*TJnS)-GUiA2*wKpa90^L|@q`n8(#Oku){a7kk9Z13(0|PdMPf{AWS%+#WDO8%2hOVETEQO;dCNC`zW*`yOX~xo3WINA@+v+J|8UcM55vlXOPIf1ZUc?GI5kikdIYu?6C5kP(T@}9*9|e19hb-{ua3omNJ=SVsJ&_2MsaBNp*)&}UtTYtpwK$w$skA?W#qKC#3;rFrqqe1;86Z<B#*>w7-wxCs#PG0-3GKimOdyMdT{}2waWa=*9(?3#C?2OiM`?Gp7~}Ls5JPd%AVGF<4A98X0`}(mQ~`%w071`@_tn?OecpL^Yp_`cHH*wasvS4kHSNYB2rHPlIFKW@W(Cu609DeEzbGaTIVhgBJ!#J(@838<s9;rtH^)X-f^D}u>$PO)$wk>QAzpeYKGG!Y3#FLUq1|DqA&j9WjSMwv8ES`e;75g%b;hUgn*VP|TB1*mp_~c>bC7yK*7RexE1$v!fMx1mej_PX&BwjkENRqHk71Xo3HpXVcX}NlNMQ?rU7i=LG(+K`an7aOgSV-3#lrIDYauFg=#{UlbuxispZ%K#PlLi)2Vq=OBp`=Gt_*V;!}!c+2IZa&|5kv|h{@H3(lik2Iv8_7C!UF|Q#08D@I;u>aSV@~T3({#N~wNc(I~fR3R66ki0!b_{BD@2Xf^khlS2E<N7&Kzu95RaGVabYqNcN!g)4kJ8;!tde~Y;#r_*gDvg{HP%$c{^ld42WqewMDUs3_X)EIHVnG(+&--4c_Q8-72365ka^Gh9H>Wmc;m{+90Of5-b64Ats${xxn&^8%$NZ?UVD`hg#$U~S~a9AFk7hWg<7A3x9aJr?exFrG9c8wh37-#$AN&#TK^EKKm2;mx%hn%}|L;#F!TRNMpve^4;bXOc&D9wtXcr_r^et$n<wro)-MuVruMe`ubJT6IVq2W*hB%@^GO#pREg<Ynv4O8}B_?4a(IB6=2eSZ^bZS|D7^$OQd&t_mVW~YKCxXopn*Lfx|1ee8J;U0Yob2={PEqaYt)t0BlD>q7-&G*Tpm-<n?E0epWfskqlL&Mar*s*^tA9u~fBOk3yJ}TuEuuefA25HRHOd#8@xqps^y!O?AG$1(4O{=OziSwK^nPXmvB+p3atCaLkDsmGTGAP{-*su*=DA7Pag1|vCd3;A#gaf~F9_0uma0)r^cD;V1zd6fF>&{0FatvDtcLen$X3ne>8YS+7431)_tM0yP;nNTlaIs?!sFFq7{;Y_C(6(%&im(j(pB}R=*!%w?h12Eyt(AvzTy$Awnya0wi2YVS(axQCzljDPR%ONcmy2)s-pQ$gz1q)67}*<5ERZ$gY*uAXO0DA=$|XI4jbzFp#ipg`2=)z6<pNJI?0<c!!oLEFM6lBRZ9EZS8^z6oH2A-0P6-au^zO8*mMTU)c<0Nma0m^zH5)&1o$H_Nd*L6dS3fv?n`R%m9I$%3uY0y8*`EfdnfbQNI2goj-e;U}6~kuBK(p2dNpc080d5mGfdR5|>P*d*M_m`4pwo~Y=CZ95DS$aiW1a-x^)A~>ylG@JhO{C~LTeaThlXiuSZ}MvhUN%kS$G6ArF^jcSSMxM=%*sC&YBQHaBgT2^^$Q0w%T64n&q%r_5(CZm2fdY?=S%yBfM08u16~#TSp2>BqaSFdKtAFf~J+d9_B)N-p(hvy4k+6hRH4uHjoX%%*~rOpN0-=|4c|=6hR*7@|ff>mI#~Q@EzmL4@AmjtHdim&K@l?ar*nSVr|tr3qRdTBI>ZZq^c>~dB?cV>7Zt&7~sWg6-AsD2|`mB9ro9Uc$vcdDr?uM=y+Vp<Q~K#imB0+l*D~iVV)|*u8cuUH|8QUo@g;+FdE1!I*CHrUgS6PYy9A{8pML}FDz?~7Y}54P@~cRva`89aR&=AfZ!ey2+jtiRc7Fyt{i*Wvp%R>yUl4rom!#tA5qRj=yD5x<=9vht$Fj&EKFZwY5*EcfBhkfNdj<hYUG(n{edYam}nnQtcrCxLBhM>N@Th>Di{dAgm5BUel-pZ`cmj`G@bscg*zUs{>uFtMlR3DBP<zi(y_`BhaQiGQ2`TyPLL__g##_h6TsUk96+4EQkN}n@jb3xw||!egS-4Ok+{YKMEzV?ca^91XHFG0g;t7Zf;_%M{%4D^^2qw78Uq=Vo(47jAII2GVQz&%@p7<~wmt6NT|I4I0AzN2kyf#>BxBXS+6Z^}v8x5Ez;}c-jyogNEHGVr3onXRgE+I%cBTL^N$q!iJNa2XeR^2i#YeHi#e&4yYdYznV1x6V4UA#>VNdGjs5fhHtuzMnAhhfUWqt7C#g9fsd!s=tE`Bl{G1vAI`Akp6&x3t6exYHSJ~F@u&-zm7d_eRw!B_$*w9J~VFupFXG>O`T%`Yihy}ajP0Xuhj>paPvf0B)sbLUQYJ)UQ92p-ZOn1-Bkb=vbopA$(3T^=`0WO$|t`11@PoakH=b3yERN;B(Eaj(~;qQUM!i5=GZztX`98aiKC(lV0PIC$B&{}%BZwAV7COP}YfP}C0KL?Bcja%khlqQDo-{gQxejK-x*^oQC~+pq{sH2FXr9NP51f?M}F0Mh=fs)FPZoPG!YK=d`c=OkIF%?#N>np(f|fJUUJ+XA1h&!JNb(-G~G=IV@isv*7H=<1gq^XMXhJ!e)!q71H>@?YyozC&SKyfS`I?{1(fqhS5Bn<}MG4HF{Mj%EM^dKbfJf1p848NRP*VNHbmsqTfN4Z8xDIl=HB%?w3KINu7~ooAYE)hJAm<pV^z`YlL;D8Z$RNyY)1;F0^VE+|wX6_!LtQ?0rfL^yIwUT6R-PBz0S_%@O(=*w*${vK|ECg_OI(R(9}@&)Q%X1dF~4^22AB9Z5Z@?AWG5Noqfl^|v_u}livlaX!chOvGa?rRZ(q9$rHKopDWRz;O5+(k2JqT{$Qpj<tFex7tIuyA&kW!cQY2)o4@Q#x&s^QDLcNsWGfKMV}lzRlCE_&j&>v!tXbG>r#y1<=zS$#l<@+?Y_`V?+L;P2{s5{KGT8#Ar&>apXYJYkg)rH+N%V^+T5WaK-Q=Id0ad_LSl|AxVZ`>P1*IKOZCxMdK?x&5^wfq3<^0R!0M=!m21E*|7?KaE^#mENHdQF_nlw0?o0Iz=*62ob9Ob)az8*XIJhFYf~f)5bVHXoN9Zygo4L-&@AX2>U(_{T96hS$g={sdz4jx(V<(c{NO>aD-=nLZU0^N#+f=WQn<Ty%-+vV%S(!5iMOHz30gO<c-)QC<D$2rFj8;bp<C|0Z%jlFM7lx*nQ}UwzN!#0U+i<rF6gA{!m|<`G<^C52H&p1NcD-21F9A`Q8>+~^wi`!5EJa)VR{9X+YZGg$}kW<Yr~~<xLC*Sx^&~|y;x9k1T5qahCo+a7Dne+FR(J8QI}oe3>W+N;mRL7bL|~^vO}dGNa&vkZYU<mFj(PhNZ%{#_F2_C5w54RYly6Y+2j<nmdAp@!q9`x%$)0ToUHGUZOYYa_t`ucmxFHHoDYo#RI`msHqhw0vMrfnCcy~laDx-*d@-<Z9HurMVOOdIGNB~|KDHg3U&tCe`7&g|wE6@lg%K=ic>Bb!u^Eu>k<@fRhWk~YIW|!OW3x}S8CVN<lq_6T%Zm<uxSQ*D-COXXLP*W!Mlne&nGu5e6o@GJfTq@_?3AedG7Ui1lPIBdkgRi!!eR6i#IRCcYf)4Nh$Wvo;jZHxCB05t;D*hVohkgd`~XeT&ko%x)`+z$>Q}gz^~(k;4@vgjQ1$b&_o&;qHc@$lGRtGrk~c$4kO)oNl5VVvQfc^Xi5h6a_{c`YeuwBSH}T5kvDu*ltnQ^2wg(XhX&#!|=gJXe#SK$vmVLpB@w^p{i8b<0PWkXYYY=$Q(}3*f;Rr9fgpk!N9*RIGv5c@KO*n1CS2Guc?eu(Alb-vu$8F|5Z~Un0t3T*^R{jvK3^Oe1f4;B_n^u+7vTfM64C5<ki$5&pRU}>{?NW18)iLkz5U?AOB&;yj-VvVtx;eQcQJEfpD?oqKCRkY1?eofq1RcFk$_2{2XQH@X!txbF)Eg4lHUr214CNze#_47?<D8vGDEQuQ+ke;d2;(1xM3yNmIB_!s$e^hQJ07xWNxo?%IU((zW%Y0<X_Jy+OGpA`O~`<-Fgv|Ppi=E)I}EqvP@ki`zJ|&fM{j<>1veZ4#56!S1#6~YC=Kfyj*W7lO2y13a5E3<<?D<LE<$=0+m;xc!IgJ9K#rR0PJJdNyN<Ip*^FO|ZZ(}(R@7PdtX-#^XWcA;JDC)Q=6jvx8jc#|J%d!X`6JV*bT0(Hq;V~=88!riY(dxO^1)SiOL@4Pkwhu5R2Bs;GKxLt<Y*3Kdu3ECJVX*kGxfFL$bfg_UCKY<rC$?uCJ-^kLMhe|%Ua7=I}<q{+={X5WD1)U%?g1I>E22>feZbu;_S)sl!jffN161hi-~(z#}T9m*pHXs0)$AIJ{tRygsn@O@f7~NYCMTUQAtuc7Na{F)I<7jiE0b)x|7(^h~^5);Rgjm%>z}_Q!?NCng5!O{n4!^2!Ep-OO4<bLtfFo8bk(3jRkpkf4#%-G9h&EkD=}P-tjwwc6y0wBxbn9_j5#`^KB+aB`MOeA1^=gN4V^}?dW#z@+Cwg<%axS$12mxG<~1aa{;zbfdHUoez*)xKe)Et;3bw9Bn7lWG=HUh_eA?oAMGoL&SY)o(SU*2{@qVhV(Zn7Z?^yshW9@pxvw-9PkjogB}a)$K>vPm`KeUoXG1^;_nt@lLeDRL%b`6Fw@l;CjWycr7}=(sV2M1O_(=?j*HmN$%p{tlmSD-qdj~B|hs-aGT$5OxNx6H@P=3$BoInaI5gdlhvpc>nz&VFigLK;)Xl?3L6f_4xs4^Xh+T@IYr0cghi20g@wFbmMy&m*Zs)Iw`Hd?}mW$cN#rKv$ct$D@ggb*hZ>I8yQ{cZ8CD6*bQ%ME;WcowHWj2%oI0DW?c#W*HzGwGzPzG?`RUp$KQ^PDtfeQ3$-7Z+MD{-Onv;n#JZpDM+wGveTjBZ6b+K;A3RvxiM=4KnzeCO8x_UCqe-w*(K&{6ta|*C)kZw-{)mpE*9tEwZvm{~AC}*1{*E446$>KFN10DeaBv;ST4NCj(Jux3{(170EtXcl2}QEH={c7SWe^-gBiDk^f#%17_QW&XHUbIeh6*&eeoDA51fZjO?!;n8U}YZB^hPjJrx6Vvz~-3_OMtGj#hwDA{^Wma_toiipu-sx|yiBez^r#HYC5Z?d6XOdM6SM`~^I!pIG@qH+4Mg%vQO4jf!kG*xp6>Eo$D9reK?=`aL32&KIgd$td!WInk>$E{KEj>$O}dqimond@A<x1Z(JS?9WTabFZV=DWHsn!M}@<8H!VmGDH8Q6F;HPCldKhOQA?QL&VQH%D!v!XOj;QUTf{-h1l{zf~1KIx3spZX_v)NW44vqTX7v3-Zog1I+oTaA*OlS&=nOEIup+so)ID^~-I5ZNYn@K2;6<){pV3W`F~?MSeN51Re`$wTNvXNN~0t{%~?!E8~`!DP3&{Wi(G2VzB1ROByyMkrFCL;x$4~;V%Q}3|iSz*R?Aj9T}<1`l$pw$vtW3K$s%<X2ZHV0<D#XTy=rQi15>j2O%DZzs=uS2i2!cg!?Nu*vr2KEH{+tT9b1_0``%uo)xstk#Y$|x)`7W8W=!62GA86ojZKC_O$Hh!l<Tpg2aXk?9sMmM4yi(Y{Wlod^cJO&~=UE;lP?U(Do{8lLO+(E?yDH$wDo7RRO@tI^xtrNW;4!kO%4k4m=fsG{HXvu&AXIh$AuJCq`EWLe|jne}6GUFSv)EbA)pd*HXW@f^+By%nH_QW;>GEEOvQ@?luGc$*-e0i~h4V+}WBBcZMO?*I?RbK8nzG%mAWJIF1U}*5`-J?wh*9<Am$+C^twib4l?GsCVWn>5R%;NLX#_<Ia?##2BIL<e&MKfo62RJ}8P9OQ{N8rC&7qM=}6ZiPx3p;J?OAV9SpW{8J+OEEmTJ1hfy457Dr<Nc&duG%Dm(lMAwR=w~&t-`qhIgL4T#64}}VK--}B0y1JDE0iIFDl09O=UDY_;Ylg@76I^OGY_*?lIg|>f`+`-GXP~NsJ}R!5%0<{ix+jQG}Q@m5Q!C6tH`hq8J~<3#5+>>8MN@8RV{1@n0E{~ku#F2#1(lscK$%_*nMFYqMH01m~0g&{#^{xl=0Z*kPEm!MJ3^U+6PVC4g+!E8bPS5Pc|G2bk&*jSsN2nM;r)tojoS!wh!OhhwzHTykIZ5TVz1~zzO9Cv_l`3C%(ro^A82CSO*j43IK>GvL3cfy|#EBdwo*Y{J^hI2A=`+WtrJ_J-hu~S-Ggu1MLkTA`JN!u$CWJ@2oa#tFJsh62gHMDr>dl@M3g&Z{hC>9dAKKl2&&13jgQt?fWN!cb&Q9BYS*fSjgc%LDiF4xuaiVw72h_B_O4F1Rsv8bPHkhnT@bCrZ3~s4LBLPo1;#jBy=W@XobCDpCcW3qR-j~?L-y@^pB1><2^#&<Rod{*%@PgAm2BU4eF0>2B6GLpHPmM)CdxGZ&BZx!DLwv&*<1mAOaps>*cmcXXTzL{8VS(2%r|&tv5Bs@|Kx$Y40tPe6B;c!sSAkyJ8jJaMW#>2cy#WM26(0d*n&7wCw$w;%4b{JJXK-j)O|sX}uwWzku~Zd7n(P&b&cZ89m;SzX5vt%j^bym9Ud8-<!L`SO&cnv*K=c%L|+I!Dt(#bp+a2tvycwPvdm_ue<dBU+3ZeuYL6P|6-~KI>0%mx+dHn!XA-`WUM{H(G0=Yj7I!1I!1#Rq0&5JG=M)i%8r&&%9K({N#ss@OI3zU{Qtx2LkN-s`UAHEjpC+{u}U-GR<EM00YvTg?q<YCFlAEo2f4juW`C`+dVhLj3v6wJGk&k8EK3JB>%I7-Btco&)j>_xCZc0IS_TBhymUM@J6Hx!slw)m4<F`5SyPe>dex0u7~A|XEl6$xGhwGim3-z03JN6|5MxePX;j=OiK;SJ^-%H!v1+i%Mxy3TBQwG=sbbr=?Sj`**H@I4@%GAi#+5ZIw&55jWJZS8$HNw@N~T6Z934P&!@`2}hUS@g*P4g3p`pR?Dhr)4kFjY<)!wYk9I0p=rs)}J6$}g-SnI~dhP0`6`nIuo6%l^?8~1r*E?Z+$58-}~tFK?O^sISVb+g<9O4Ez&{DY|o^Zb0-s&3gNdu*j+T0qls>e3nn21!Z8ESVbUNHdsXQJFe^9?`WlGa5Z^7`fFUY_cPKZgAyuvYSih?YA#mg#X&>#@p_FlhL&=zlY8u&$2bq+%VlVu?z@Z6jdF$$$chncDznT?+2ZW?*5(SgAR4wVU%$<vdWjxIeWao`_e&osS&=0@9oNo3mA;xv&(<ps87Ou&;7dx*|p(6=gu2qEG9G?8x2Fn$BBeQL>cY=df4WK(kv>Q)}{;$&|V%M91T2PmF8Vp$uBOmL;0N4;93R}JSZD<BvOkRQKF2)lR>j7fxrmC5Mg6O)#A$Fhzb=x6fzQRBP5OHoFp7`YBm-on2=O>I8rK1riEENlm{n7(#^Cs5j!C;rg|v$j;-jFbFgwB^&^3~B|wF2)LIY_ATn5-47Lx3$Gzgm**vy??cNw$FJ6nqs&n@x9MW}!CHv0Z^S9ae&N}LrB)=c|_vP{byJh3HJvkbqeX(h!Qt^#M0Ym?b@3~{=`njFj>c$cLe1tBWf9`*4kG$-SceMZ7FvbV>rN4#C%^#s|vt0Lm5(<eD>a&dc{oGsj$B&(*zmM<9?SAWCguEpyxt)4P7j@gYYX{$hFC)9ZcV6GOVSZ=muPd4Vd1R07-bUvjLw2wqlqZ`Hgv|T?+j~DJAO73t9DH_n8J|CmGRp6M>)Km;{W-|)SYdqV%pM<Hb}kn>$?jq=hm5Z)S8j_fJN~xE+-`jxLKt-+Y$sBG7-9GJd&uz<5>1ZY?{RO3HTXy&tfQwvh7mWv=)K+gCC9cpiatB$$b^xQ&Cjx<bIX<!eDI%lv+KBUo@_F6>by`WwM>(g5EWi&b)Cs9=7@4WATUTqA`45hdwo5&m<M(5?h|tnPLzw4mccymfSD>L4`@I#faNDl9ZVnaVptgfL8So`K*?k<1n2f61b_S*+swJ)NF&w8Eh&jrMgJ`tf)6SIXor{>bFpF<dlzN7w9+6zaBel0!~q5-%1710#5jN!V=I%4t)pTmZA9ykm<GlnqB>=mhJvHOP{BfCqyQfXB_HP&oWVvFFtC7u1&c*18Zt<jyVlfDCmaywqbw;4r4xaIVx4qOI`eYk0fn+UJ~}KYN?|B}X8+smpj^iud)jYj=a?~V*$UYL<cUei`gNZ#3Ipj}wgqyT9eXb2V+_W9mpiKJ;2=YOQLdAhWALE`>{?QZsq`AY-H-Sz5mO`P{4kl*WRsDav`<4VN~4u6R+&V`ATU(5H!k~N9TxWo=d>J@Oa&$(AuB2hSU?A?GE#twj&ua-v5|m)2_^wBH({e0k(3LhV8p{=0SHpSLGt>i!wJB_k#Yh`2MaEc03sq1`Z(caG9S$dX9LOx1WXR_Oo#_Z<D;3lp!v{rNN7SUi7|vD^dBgi54?6O-KK=Ip@9+-O38q101{#X@@Rx)JRlqwGM!K-bK#s6;edELG$E9e%*Unz2WYdwgPsoe|B(^l0O5>;HXsxb5a%L<B89Ud!qJeB0&2_flA+AUZ#K~AZr*U1u%qAr0ck26Ol?vVXoM2DiHV7MkeDVWsL3@KnNTp1Kmn4-!%y-0(CGZsKd{^Dc!I#>t?C}-{CcmV0gljS1QS&!@@0;?{nT+hm?UMi<eatQ{`B?2ja}(Lp`HNlvVWD6vj$u1q>+ZGgQBq^y(X@QgIoJG!U&srePJ(r<&|$+pD%Mi887MHwz@y>h>a!nS?{yVt`Z+>g%!pPtXKHGr;#Ow>5b08qGcnMA<L<Oaw7ldWuq&t-pndGThoI>!=429ZTE|<X<$FeW|f_c$NhL<>Ocg#89K-1?eCA?`tYMm|K5YD6bl#hVae<v8TbkX=i&sL+XMPYUdR<I2!~0-UEc}?I?9#K_v5oQO%iBciB;b2!@f8WcN^e#S@pe34mbdLq3`q8*W5k=lF&&ZFllr?StbtH6-tzf1x{icl~!+^>*~H@(&F4Jsh^Q@U>>(6yl&j?UUl9JMf%7_@LBhJ-5IKsQ2Ek#Zgp>RpqK_QSxguv57RVtsOYx(V|@<!=(DV6G5B7kMu*<kNxe{F9EHo)rF=#}Y$XmzmBZPfIGm2eBqvE1)IujT3K&3e4+3i_C#oARV2~i;5B)1BCMYB%Bw*BIqG9Zk3<V5M{x3#JPI7OAbCLJ*Y5f~F&KgQ)XR4Ch`7w#e_TH$`C*w$!id%O4nVor|c7B*2l%ufn#?;B%))5oM+vBBXige+MvNF`gf-;q*{hq70mU6d<6t-4;?SjJgN;#q0<*&VkK=NT`M(MXHA~DNY=n|ta<`iL1SCwiaAQ;@2rG80qsb7gz6l0<JSgU!d2Wm>8i(OoNu@(wFei7_Kfxx&fQc(1yx!4JHlqiL2#dI4xhwB`rcl<F3o3nm1jZW&k$L(Kp7@cn07MZf^zDD;am%Z1H`d~$5KRTKp+cku7oqGsX`q$n<5>wU*O&{Iqi_9Na14{24$B&4l(@8w2w=6R0=fn8*F^$<8$|@4ZR5EvBB?`Bsgguu?I#uVSCbXqOsQ)^Q>HmitcF^$fRFqjz6Vfy#i#b&-6yw7{Ar{im9H~^9p~;hFrZn}LG3o-EPBowmWB4;_)p(hfe#I!}j8W{mkl0Hra<D9w%=t^VbJArV{_REO+P$tA1yUJ38_c|@5B+Wu<!YjpOK4I$uZYT;8Ax~e2SFN7rOtWI4CSdlMZ?KxbTT8qd(CT}%*%;7`1D`1zp#rF*PIYF-NVa;BZ4|nPe(P@%)poz4e5+{kgBYVvdq;&?Gpl-mu7`Rp~gCms;KMYGlFv3Uu9S;9^K8X6|bquP@l)KBh$pgMk>;ZOUjZe4wiYLPjR?-5K)-QqaPo7bwt`JVJI4v%r#O;y1hEmN1SG7r==t3SoBFzpsCYmekx2!9F+9Zflwl?(cq~lOPU{^vOE(u>*8ibt>yQvrh49}N{rH|PPUO)sDY@&l;g>8F8a#Y3*EW==VFw+(4Un5(m8rusT#xwAMf(_i&4tAj^A#x#B=Z6G3;Q)PV@&Z;W59B@%GsJ67GEB-@lgN7?&uOR}O_048ON|^wN0LqA(f*%?47>9C=t~f?%{Z;=!P%jz|vQgOK6M$Sa!C0z?pjgP$zD<$G)kW88r0pkZ=-u_Ju`4{E!747sC&uQA+hZOQMk<n}GYf6X<|k4{NrY}d-95w_B}BI!sZu~DyMxa^X>xrIpjy0RO;i|X1z7me2OPTgRexA|@_(8qHVQm6V6B^+EZP2ez16dEucB&H0e4V9BvWam1#u?=XR1{1hAGnSG9nj{d$XZp4L%?RdX#Xe4K097<dtlJAnrXexm6f$Bc)=98qxG6X~Y?l-FmdZi~iCx$Tk9HyY`3q$iosNtWlgiQrn$0E=4yx1IgeJ1tRh9uAjzYo)7~lbP4LpDY4>+KM1yo3o29SUSR`4peVj=+(P(fw6tP4aLhy?=ss5BByeif5sSmLhh%EA~434~D!+h79=>(E#qh)v4G@foF*Sd4j8ZY?1t784SakdWmh#6qEv4he{frEIZu6as<4MC=|_3-*esYUHvk2pbHi5dLECvoCLq8+Uayg6keD&*!;8f@o4yRAkWb(}M?$MFtHO7V4Z=@UCzP5??kIRax@`WySrUo6eIWB6G%WM<P`?HHu8f%<<&p#41jzW<-<YOPZUGi?BV6vA=x&oVUYyM~Y_}J&^_gez*BreEneS&3`|r6czTl+w%WI*fc&ub>8$}GmUcPYuH=lof`Ih{Wb5l$2wZUWN@zxV7f42wBxTz#y|)c!VN6eT?e&43&b&%@uldi{D*mxqMtVC(U+lImHT*Gg8i7J<dYs9yU6OidS|I}qq|+@*O-)p``jH(@e(6nVklaUWKcFXHkc2kB2^7`?z2Gd+ew`L#tJlxt`=l`Oa|H7fUtcK%k3>k@9I`@Xe1faX&C>-&iX7NFk+Jpvgo^SmA~~t&`5@+!K0!Qo0o5Fk+QK0e&GQFHHkT{Dj!T9a3D&0MNFP5ZZ)GFRW?VIG))&}U1+Yz&s>*vrfPIF3>D#^CWhZG1{ox`S(1<-n%Y_ggMFk4g!yQ&A{h1Ii=ykt5sRE_(I<jtUMz3PXi$8yfIu3`>X;NebcOsb(Zp~Vt;W6ND~#~P-Tj2%s?@jpp6A9>0|pl`NKn{-$uJ?INp3?Y;scTKfq+nuI{mQK5C7$=T+9(^f|rX;lUXbeNhC%xC#x)YE&b5BwmnzIVOoycZ|g|XG&%mjT=JuOfmF4_Vc*tW$;#TRVzGI>qcjpdG*Wr>FAx5|a|Abj8skM`+Ho<t&5GZsDpJyaM(*YE%`eByEi=DM^q<R&Hrm(Zapz&dPWoOh@^UdH&ENx~CN(kLXXIvPBdq1>U&+)GtK@=RII24Nq?~*r)aY<qcRG{PWZ-77x|1w717jM2R=@-Y0Dy?XLP?s0gt{z}h!-1QCKF?x7R6x~?z+%aECb1_R$0{YM14jb*N^o6Iry?&y9nKF$M5gh%uu@DjoZ7r`pd4J7RC%|Xra$^&<il4IZceEq|A$ayX`e)7j~H&CcD_XJ_-tbJe0@N(xgsRB&5SyU%NHDUd5bxXK(?v1Hz1GXOxlcqD&d36;@$xDa%_lrkagtWAj1z$PgiNRZ)mA*~S9r{~D5p#xAe)vYWsD-m+|{B-rS+8UX+R0Fyuf7#=7T3B>VeIGQC{oazJg;Ruz>&ji#^DH^I+5P}(Kj51_q000JpK>`2<$WI9z7<9&2<|oyC?2HO!qpRq`C`?YNY(*HXr}K;$!3JZnsUS$tpbtQk;YKN3b*AeAzK;}>56X;4QuU$ChH^DlV>AZJ=mP2_jIcv0su$eg-pS+uG&0pE8#ku)<mB$@VJrhBtl#djemi@M*{@YN)5-rmp*l2cL$Xlk%z)J^#n;1!ZDIsu#NijwOB-Fr$3e<5maV3=K9<Cq&Ey|o!yYk$_6~c6nA`qfD3FQi@A^q=@uKAIaj&2w*J`(zxyv`g$ee+69SkQrK%8~K(#fw{3<4Gj@rAVIsM|yRs-gd=^;HLcJ6GrN3n%~!KgaDSFlDeooe%nz=OY2hwI{O7cks=|`KBt`;Kt1!$hhH83L+xnmPZ4?cz*`11b-WK$rgC~V;Z`GCokKjSCI&+JcRVU)6#{cW;H5FcVlo)>sW1t47a+0Tfa!X)*RDK6mgRroyL!l!Xt!Gc$enLhX751>S%X=u=V!1_JJtq=2lN6D!3>Lln*V5k^#;(8yOht+uQ(>@k9iuzz9ecOY({35{&c(Lqzx_1ZV{=d+T($*rNd3FanIKdFABXfn6|S7tL!3;iTsBoK7R@@blf4cwXgYH_af`*W%bz!-E`C=C+%TUD(;8hzNCr)kbtpsZxs)T)#~3>~woJf%u#vU)ves&B-6JNdDmm7@tJD&ly0sT3RQ-D_b?(ovm^sh%j<#V1xgBi6%!P3<&Mz5Wl^&@F)akDQU<z=`b^7p>qHPgYV;ae^5ljJS<ege;m^gW8udiPoZY|^_%NR1yW+I?85<oGNn{uW%uG<!N!neX(pZ&IWPiBS*{!3>O`nIbTY+)NjFlgN(R3S&-<05+vBWPw;{k^a5j<8adLAYu6!w$V|Y9jz{<<y+<r<NA}GQaKD4D}q~$tmj5hBg*RJ(L5C^-ofdq9YAs2SA6D?T<5b6!9GkyjWk$*%-K!j=0?M%7B9Y*%Rx2cRA*s{K9nQPf&5<K+WN-*gD^e7PwnS!7<Qk0VP6G_eg*BQGjO^uHToQMK>R*3NwVLs@bUy6+IZl6tqejJ!n9CY-GHy1@7;cRVo9~s^+#}4Uqp*y7$XE_agjulJF<qJIV8(KhCZU4SL{h+Et>?AA9PB28>*U}65NR9Q}l3Ryp0spD$7D%s^DkuOl_f#o8`Et+;4Vh2oj=4!nX{&yyt4+&BE@h8itjgD>1G@c7f8#G709^T)YFIuKS!;9C+~~<`C!^Q?W@Hg_Gu_OBE$n~t;d5&(0s)o)S2We)#5ENOf)8qcS`&|>O<J5dJdoO&c~}Z_Ca{B=%<EBh6V^*oId7c<I+VqL<joEqsE|qadg)ITSYkM+)~Hh2MoCB__JBV<!`Mhl4)Z%Mrz;>`4||z%nMJrh@x~PDm^9c&9Uzp!?`fh10>4w-gBqu($@=m@mS6P{HRIxVoy;Z1C5tZ7$l>ih<nrJnH;PSHJXRJHc*5yMAA5Lz$jaI-d220nVWD3$PE#k%nGXH3DBV2SkuM<mdol)>OUMo#wsYQlh#HUnp+bTmYoxA+6Wm^0))Ao4I$49|@NhVz`-6;n*BPcFw;eqw-2-OWX5n{lfhor_m6s&Kb}c1!C8*Mza4d*OtXB!0nT2JvxhYyIt<-U-GKgaUVT=sep+yC5Tf`sVn`YzbUrRd{uET?O9pc0=BJ$wzq}CEyVy%zUM?6OH*QJn?De<M6@%83RN(pmpwO*kn3<JOW`Bx6^*{Y|85}I`4NUk)YbMk^HHh>=}4#^Af7%<{eZ5B~M5J9hma=}2LKlkNL-;oS~ZfqzkG3yC>Bg^|YK{z2&L-_<}=ILB~Jndt+HIE8RS1u#15$AekI98lxfko1Ozn?qyJ{pvXF1|W<J)Kr0E7gA*_$IGuYEztE&{)A6lJJa;>s<f4wvILwHj=fK4=U2)c%&?_zp@G+Qb4}=UhoNk;{L#|$phR((4^0uv0CV$J4GM}+v;`&A1pq}+Kz2Qjgcc*-#u6#9g*9NTTew)Ws~3^6MW;??ZmaUMqX!}?XUG$gcPiBnNrFSpMsRddx=JvAx0jTjEiB&C;>(De?KJ*QAksyhRoRiTB8?M);N=z^$&AF(B}s0fj)>k1nNt+;%yi~bvy|wqVwqFX$?Ab_?s6QS3^jqCk{htK^57btC)0o!g0fB$QtnL^E>RkjP;360gzqk$5ysV3T2nAtjECYvN_YH>m+ZA+pb?i{~Q;kv01n5z+dgY@Yw8TFdU*36ExnG@$HiWzc5A;FY^pJJ&kqhZcZOPo1$1AzRFDewC~lgn7EbpMX|=NgX=fLvA^D5l@EX(QIwrp)R0o(>LzymZy`*ft`(<UQUiMkq5M^oNPqB`P-eihSWb0dN<fSNN-ntx0dVJiWD4leLMGkRtAWWK%QhalByiMDXJdghVYk3un3sl=v8nW=jo4RD^jDl<R!^<(T?hjXu0>O%7#@7qr*gVUbmC@u>m1fDtRI)nRF!h`K}4@|V}S5ly)MA%letDFaRe7kmMa?J1U@-|)3nS4XYVRI>a9o{$1kJ{?Vde|gWyr9W1i_~Z(QsJ#by0I*KCt@NPSlrVyToeBYmNXGGtLi)vUrX!+`H_8~P+ebK!K~m&BahGJ5bE-;~n~kla`nu{l%}$KM!3h+>us)uD{g(=rSGfXWs&Y)c#A->cSpBw_H9A&mmH+4bO&+`Lt-(SwQB;%Q(~%dWw+>_J=S=2gw1ZFG+kh3of2q|nVu9uf75>rcA9wYaE~0A_^^M%PQLbi}_#zXSvaJS=Qy%un-9!h@llSEo{I9WoO%Uo^_o({~=CBsL0XDK6v_s+lrOdsZ+3fmW@a0KMtK@(3i~ewOhUj+pA!!faIMn=^$2*)N{Z{H0vk44fg30_*@%ff(b%qan#DS9cFTdA++j9C)$pBeI~ga*Xhw?4oc?bF?rvAtfPG0b7ptt?bX}RRX1c;(`#UHF`*jNjd`}S_A$;Rxg4G51hk<I2<_HPeMHaL7=ijrjCGM+QY1&is;%gimlRRJ*hwwNC9hW&P#5s=!{E1bI>|X{&fO1EuePcOK}=@Mnn~F01;Z9u}dm(Cg7et)*<$Bk2-lLkWv>Zbv|`d#ES4z@+|<%<zXxPhWaXGpe)f0XDjC8iY*1yzIo~Wl)f}eiywz-DWJUuT9?hIRUIdSF_W(u#;{S=onR3mrAPoZRe*&wq|?hI^J$#?q(G90dc$NY3jzh3qwc2V0%XO^pOu;%7KAhNAEdI^bF8cAaau|iXz@cPAQBpDep)xsMqI8?qC*uuXI((|e-xf!@xmLUd+S7q(5{3h0>`_RZNNEq+A+K%L(^4J^N!VhCV!5`9tfRcz0oJvWqT}^6x{-Evu=sENp7hTgNoL_+dVYrOdPBt!xP8I<qxd-5Ei7&?%mZmCa78cUM1u|nZQS=UMLY)Z==}`0Gy})OB+F9S9--&Qpts#WY5^v{f}TO?JF`;k?{g!(_!gk+<Tztb=t6pzqoQ|K!;J{;+VZ$AiuZIs|lV;!C7E<S`#VW>U72@Je>5h-71dl_==hIsJg>XJWP6%Wc1J>wH)DD27%wHa83F;m(+VJW{(<$G$r1TPmCBK%;A(5VK@6F0Is%jA?N=k4XE0Yw7JW0y9o<zex8?<n*VGSq?Y862Oagqb01=#U>9SK&`Q4E<R6&I^qD-SJl%8aBAUrS0(K1&oh)4|(?dq}v?!n>`6)G{(2J`jl|l?5RZ#g&SH-e$Nrg*g3i~UfsN`w$bP&&ii40K*yED5`dHq~34*s0C>3l*psf(TrzyBEa$_;0jvkR3Vy6%{(S6Ox=TVp;Fe_rVl%#T_g|C&FWz)&_#7LDnpoG}4t1dD)3qIbQ5R)cCpuvhb>USPdimzWOqYVonMf;ffsFp&?OA_pJks}+JWqNz2UkbjHPjeY;7=eVmXIN|XIa7Jq@B4#i$a0(Zj(UAS1=_BK+mo}=ouwZ}pHt0H!H3tsk%A@GadYb34Jio0<2>};26xot^s2(Sj?g_69h2O9ug1kw<DZ8zJh&m;a2Fd4&NPg?%NVL>^vEIg09#;L)?>?Uw4&l>`=w={3DU|u!F6yVdcg$8JLnuvSBi%*n^9BA)&gnTV>2+P*`!`s5^7_zI811Z9Gze2_b?Y9IfaLBUWegq)tQ#G~AEkp_A6@P1L$6joP7s|Ct%cDh?NqaBx0L!Bg<g)&#%D}tkj~&~WNEXj+Ta%rwgsTBt`{FkfMa4;PW2(K<N`r3rbwG*N;$EIwl2ONnd7k2O7at<9wm%LLM*g`!lAJDKRx4`qIGctP_1-;U0@JINU#j1XW>pQk#{JSCY=pT3P93<-O=;hPFZu4-L<mqN5FR)2PFL}0?S@vlJ64uk5)Wz{oE0s7m8LzLsGGrRub6qndL_~EQZQol7kLOtwfP59+cT&Hm^Y%ZXg=t^S~^LGK-yy9iGa0PnO3?)L5mFDYm({THkXAA)4%;Nz3+WRY}bl<k>Y*z>_k{sSCkYnv>?F9B>xB6}IXXTFSYSS3ZI@#JS6s!8IQjIkn6lQ)d27VPc!$clH@t>Fp@oGPL0s_C#=ERH5`~URtJCWo9En%1%<iD+@_Uw&+=L)&f9dHXc0Hk~euzp~BPwVO0_Rr0tfaYAuHHmK2N{R%ZtB5sR>5DZy09rt$NR6I>1kY3bR6-A!4+s`?rs`tBdu**<V7&Rbo9f>>~NJ(j~RERLeKaR=s1?{Y(d($CFLV$kD+6M9Uffx+^EGLhY$gr>8kGdp(Q%@mubsSQt$+(RbeEYZu06zz2b+^P73`{ox(27xsMlg=k$-J}EPLGl2{ilDaYd$Hd0qwXyR*niH7FvZX0FhhZ&3JGR>RT7CSm&i=#&9U+F0oh{I;8ITLh#R)3C|S4rVqSGzJMiDH9y^91EV(j0ml)SyV=!I!u%3OU+u}y;MZ<cIdIVG98hm}9v9%{Z&=g}jGf#aCr)x6>>lLc^Gl$8@{u1yLoC_7xYEz~j{rBJSz|=_KCfoM#QnCnPmQNJy&|3ghp!m?24e9Q<PtCMVHx}1G-ULx(^)X~{0^U%EtXHl7VB!DCq|&8-{LFGe%2!_Q)n6%?8$iNA+9#XAilrDdRP&@Z>o2Lr_@7;aCzu*lb5gIWyo+w{vV;xx3LU~jy-C?{j-i{rf;d#AeNoo9(3)k!jmuhg=~=VAa<pBpZ;I62%p5A-`?Q1`Dj)2|oR5@{N9@;YYs==ZJLM)eG>fPt?DCx~m!*!(Zry81Onh<{#tLHr|E9rfRv!)Hx``mE3lUAzDLeA@h8&kjr=w-L9tp4e@yO6AsgLXBor)$}z}?A@KZpmsZ`O~C&y0z(a32}R8mtn-QcEzJZAV8TNNZ#4Zr=G(ZG9G%q>Wn7I@75Z33ChGS94!)WK}*8&#+1F_J+NUIQ5_0=i|6i#nH8f76f2-Y$2>^Q3(k}L6|@cwUWbSSTsf2yqTsb40f3&0&c8<LB!g4{U9k!^ESvvV}@E4OvCY6#bpd^Pq=a7gAbJ1f&mXJtOG?a<5DEOTd>rEL2?m@$UrdqURMAb3I;MPVh#=wZumQzn-dz3v_H~(*N2eyftD!8DZI7>s>$i7W`e6k=|`N!cA5dSMu*)5Ch54>!RMtbo>s%BS~(laY8QUU^MfVG9z|{fa_eI)Zh|{)cAG?4{4w6%8ks4QZ-7Uc<pW+Se0aag5*XNe`b6P=%-$}ei>-r-`bizO=D6o{Acx)dr#>vnl~R~~(`o=%*TWm;n+pZ`B=C_(mwxB-gF<ZHL3U=}%&BfoOSsa7l`R*$QK0w_z{v)v4kz&pX@3V;pT6hZSGpx$-71&MGlC;L%nj#2Xqu$zJ^97Zx!W%ml&HEl(`5pNGN?Mtz}BiLP7?j5l>vG2F))H2Q2Mqd{_K&FMwy&p%n_Lc6lNN8e~6MC6GkG5)OBS@2!yX+IVE^KD{@}u=tvk)A{yy|hIBi6eDSo=QW2Fq*&+zJmPv%j`YY@!fN@a}j_j()A>ELAfPXJLHX|2Ce}>e0kv$4F6o-@*zeGBlcTg&Xx2K8D97=27we+3`+B|5Na7`$4jjWSZ-R<dhtUEi`(kgd+F4$O|==h8rO!mVy6zNna!<Sc#>N%h|dd}==A@AN*vM|xm4zqV6AqH1V9_y*a1}tX{qOLfc2}1QWd$wwtpZnr!r9+&#*?{;AfUq@^N?cjS`yn-oU~BycFSegu5^sJu*#4Nc4yB)}^_tC+vpbXBI?AU-yXm6jXF7FvfrzFMx;&(odP`EoH6s=NtANIMv&vS?J~lp57jZ{R(PA1zk_jky#CXFp*!!+Dohi$5nOtwQZ?VjkkL0!UXnv^5HiEu8&1w+7!>ySl!LYIUVILKdWBa<#9G2Oy+g(n4DN`SRYOZ4ran_R244Uq;lY~Ehs|bnst>U|{W#{tp7fMdRNc9n&)S6;fFvd0XWg1pA{;4eKZ=jU?;0E<^J=4V3mofm6+jS(~&JHvOrj96?=BTNTh#)edLWVTOj`}MkN2!~RXqX2GF-%8fKMA{8ZRv=bbKxmMgoBoZ^w=gTMQuGpkEU#l*O|zAGJWgkrVInnv$y1W!U6AATP#I4<0wT8r^{jOI8$ldn+GF(Z`slQf#fYUe)>bp5A@yi@jl!&r|yeb0yI`WD;5_E*IKGhIs)aDdv3_bJb&@d9Kpfv9akV$+W>jh>sacnP!QV+0vwFPA_;Rz<s>8HydC?Dpm^9v9MI^MRSN7h(Gc`tgMuem13Hnr0nkhu97mUkx3f*ml_%9h%aN)C<4w+ueWSCbR5&OTxb?nc&P_&&ROyLGdI=9TOZn<wxmOa<`VV4DK&#lEmJ3$JmY}B-Og*r&rUxYQeG<SX$7$@G4CdrxpiCL4+R~8#GLLWnq`pkWSkqKC%UIDuX>g}iIyd*{s^q8j#nB|Kg{=w|F`qwBA#RD7eP_L=ZeeU?ePWazmLkrW4ahQ+zM5jfQP@)4ew&LE^UVUyOvHgbffg4v#6xW(ULBsD>Q2AANqxZ_)I$(eGx>THG0l<cP1k#1@BwS92InR|7>iXKhYP_mxg@TEY{J7IiHzf3GJZUv8HZ*^g92u{qLz1K$Fo$dV>0CWvwxwUqnhh8Y@o5RAZA+<FAYAt+C)PPiDk5v^W|&V{GE5>UJxSz%EpO-MC<?Ro#FgNseyiR8F$q+2_<6H<5V9%PQhZ``Fe*q&W5>5g5O32vpR&#B37xZdJxJiAd#cBcM%CYqpJixY7}zC3*}c?pM{>m0bhi}Vs5NQ5mh;wGG=$IW<ZI?D6;mDM-^msNz>~2e=l5@6ygn!!&$8_usBG1fKTzH=@Odv2Q<Inz2&$M%3gkJSiH<mpwz);&CwqLHdxLLoOKmjDK*i!_2AOrgA>h=b@k%7po*HAntAS+^D1_8`;TBZWMpcN`X%tF>#AS2ghs-HXE-LJ-=N8s+}WETt^m|GsbX!|4miKy=!c;ADWze$?*if4kwrO1$P%#`SKs;YU16&cQ>1?O-*f`ic}1_DEC&ch2M$ya0{oF*z@q7Y$Ic$pBUQCI%qfwo4k+RfeckWPxd~ONPgH?Ei}`{;>5F^<vW}@TyhIkBWw}Xh8UR~ccYd#1!uJQnl6eEfjb)+(ja;fT1gD%mX(WuVCyuo0_vF$o=-8RIIikrsE*+j2G9XlFxt*VvNDS+qL2s5S%2k?R$Q!Gy#KX!%XSvD8d07NMkL0WEf@P>9mttp7AlD?CP4F&YLjzw*CJ0xVKAjindOVN@oY{};#@^ddWY*WHOQaB9J3%UPD8ZG{(F?xE6bcsYnDaXU6-_HpVPZhttfE_)FiU72XGsE{gllzI<zp8lk0uE)YJe1+*W^frG6<PP@pcUaA-z%13WyR2>5xDt&MJqH5~<eI<K^*VmugC*_f!>M9$A$^`9#RwIXj<6gkQDBnc8ldfwE2cktG4luF#NGv?kAU0i+=1Tfz>pD$h_$9gE_(#!=xGp>=yaQXEBE=YwO;5d+`yiA}De%Cf*esid}THhp><U2}96Q|EOyu7}HLO~N4L@&ucTM)ypn%tB&Kp=#uJ0{*-V_Lr}*VBUjZpY<WQCef8JmPrtnFm-V=La}cH&!)VtO%F{zad0tpN%2?O-7bi+LkextM%4xgj&h}EydpF5sECLpNg0}uvPLo-U!l{%@?K^r(V3LnP9J!V*N`H_^#8BwC-s%BmR$EuqDTfVe<<j19;Ag|jt^GembD<w!cv>JIU(Cv-5~G)PcBPiX!N(Q5e;G{Ayh;&l85`7e<6qM*qD}a-fTV09Fqj7TfeyUNDC1iJfJJ(0V?)Ok+x;=7|0m1y)=d#$<V1f{63V47`g+(+b1;i8<UOB$t>n8ITcf?4>p2GI{orZmh@zx>f%ipBKfpH5dsm(hbOY=jl(`F8nqlul)%(!&2{{ApVm^dBy4mgMf(e+`qGdEHZh$;F5MsexX4yHB|wu>T&DslXn1TPv;@6@xa6L^FRSy+VH!!Z+zd)9iUhn8Ar!6A2w~h&wXGISK>VpDL%;pH<>*cC)Ra!Pv5J0yx|n!j)jatl-IUZ=2g6Q^&&q6SGkn^oB`tahYKj1`#u#;_nst{PHu`sEzMIn15uB+zT&bugE;4cFBG4GE;aq}j#@|$6Jxm7`jNc8Tc@8uM;&e>eK2QTBp=q^k$dg2s?B;di6&sH@QwYusllpjfuzvOnBr%{|rA9tRSEkNyYZwCBBt1<6PD43re00ch7sv#(SGg@b!O|)O)L!*Iw7l5X>|;PyP~^*W$|saYw07vx6=nSp#G43mvkb8-Xb69tYlkwl{Pgqg_R%r~1!PrVpg20Ms?~`Lr@`x;D4vnvBE3T{Kze0s6#!oTOPwJvzy|Uu36hH%*j&O-N?2NT<M$>Sq1`&{K;jF>0A-&%Za1OCW09pvJc_!0OLn{{Qo5(tHMD*}nB}oS^4wE%n!u0>ti4ce(obYgn9doWf~@MyeubXpH1ok^qCs_2OeY*1qxYzXk$bPp>sjykS)4rxrdtZzE|TDQE8KRbC%$L%YWq|8jmYXo2SH`Hm~1KB!7EC!=o6JS<Uaepdn_L_p5WZR?{v|K#p74h;Hd^17vP;?x3X|(nWkTTs-~g~ShXRq{5AKmSY85EnAIWUMb*@0mKO@F)!7S*+%xc?2GBX+zSxj(sfV=cv#VN2>&Vfrt#7WsdF^FBv5ClFsK~^l>5-qxzO*SQx%LiBZe1yp7m#x|p$*GL{#__{r7B1`OMt&N&gdz)HEAvY+GtY$9s9NP<$DuqMxJfHA|$K`<KyrPhd|C=vYp`09{2i*U@(5^UD>0BwbG-J(f!E(YcU)48chZ4F(_IL7aRo?Dm{uIoCa?5HH1#z*dykvT8;ADCz$%4D<1@07Z;tcdu%~s;Ufz_g{U`y2I!F-ew(=uumlTp`M|7~xE?m?aYm}YaJ>vbX<-(IzeE*PVPYdTIA|iyj}mAHfbED)3r&7B9bGOYIli3wm@RkTCkmB6^<(ZRI5{dj4Ax|l&cO}Fq&B|ki$P|NXElF8cpGxI5}H4x_9LNT-;MD<S9r;mOscy);+^IvrHgpD6}#MP%XBBy<yzxLi6isuSaq;e)>q7{P4}twNQ{OOSxiD}&-AC4Nj79miloGNbJ<-4FH`o|+y2g$D>YTQSX3Anqu1eKR=mri5gLtc<q*2@EK=)vmQ^6)GJp*p$|0^5?HvWeFv<Ot-8xdDj2FFZ%4_L!wfXNOTF9qDS@%kVzb;HO{6_+u0~)uW5he|d;&V_OkRxwVUs6DXN+nEdx)<zFJb7#=R)VelQ9exYI|&8yrS2kY&=8bXh<Y&wE*1@63X=As33(`qIM3PR(yc%4RHzOppSapqYyoC=zWQMu1Z3ht-t|Lm5ZJhMo&d)Kmr|eyw7BH4mHc@4?0)SzD-^!)<Ws;n4lsuYalb$r@GG#P%;CYyA4XI)=-KPd;r9TUut<mN>5bx?U{*6XEcXCe&;l=fI(@gDTvd!A7{{UjhQNReC*o3xNdx18GR;rMBn4MjEZr|lP4X^D0K&Vp4-f#LotGb`0#<|>heNU(HfI2{ME`l<R;*}!je{3dGqIwn*+!R%1yQFB+}sP#?nmtq%|TCwZ_d0(P4T7t7~F_E8R2yjX(wqPEJf{Q%cEg{9Ow6T>$4Vwb5h)5fekv$b{W+AMDSEL4Et5fl5deS|Heo;wy7gSSA$tJKyW;`)zeorln464`iXO67j^F4BoEAE_)Bc{@38ca+<D=Al_)luoI{)k%-aDzxrTxG<J~+sG=Q~7vm8=6a8usFpSYF$UEa_B`(rFUG6!+RmT{9)2Oz*Q6_dx&yxq^${5xMsJjHlT!32Ml9rvn?OTn|yz>3I#h1VcE*3nc-4LBO0i>u4TO$8X+1L2D7{)y(&nJs2{#uo@4{LLVEZ;wUDK&4{B4GhLql1)OgCj1-<!(6PaQH9$T2+#(gW}GIyXMQU{AXXf<)MsucQEV^(6GjG%ScfkYp83HLsbdVJ55z}(<JRWJlXy-F1+N!vQ<)NVr>sZC(eymt(T}mav4bs~5R7c58-WY`_ElIs2s^$0yM4(-+2cYOY7F8b$)2DtJc;Yv&uRhS=~Cwp0;W0d)VtC%F=$Q_ef13KzG@Rtq(sGNo2ixu%SB7Bj#<aPbNR8{X8^~*<w<fNkQ(xvePI6qT{ItN!@`6vy25Bg3u*)&d8IA{Kv?wecWibmDV_^<I;geBpSF-FSa<4Ffk9O+{Qa|VPYb(BF0U9<BDB&NTmQ#SOEh{jpn^s2l|q(C3p(O*ag*Bc0SM?}XtCA>nZ9-y;nmlY6vNfT1>k^A>04T&gXC994j)u@Si<;=%(+Ov3Is*_q$LzH%QGI>juCYE3$Qgs{8gHJ1V$8)qNQIv2^O{oNTS<a`l3VOO%5WdYGxG?^pcR>BPj(BwC6tv<ISS#O~`<inK;^=Fw#e!NJ3ns8jyhXO`v0nhPuiy<f}Qwu&-N!77ZQPSBRX4m4_Kgj*jXlvM3;Yk2Z?M{=GEQ(>NaKu<f9pfeW>nTUE}#3X*Li{YMvXfINiA&{dOqAP8;Oa83lIX`xT2xF3=Hj`Rp0&eJPK=A&`4{P^V3f`OI2o4P6yol4q<GKkOP5g|tUNO0-D_IJ=+D+78L>@CWNxO*qJe!TNpWXvHoopPCW&#(B9F^=kTY;AYT^Z0KrXDk~055b&us++}TOLM%kxRrM&NmH~mF=5a}MjM6Cx)CTc)mZ5aQOV{njy~J*2b&Fj;xw07o>qI*T=31?y_#Hcp>1&J0ZDi9@3$<R;SuB=2K&m9aZ2GA62Vh~<M?Rc@kJNgmykj2J1syqr9E8-vOz&${h)cG(#92|DWAk^LB2scw^}&1-}p@2kz!0@Gl`jz4^D6rMh0@o6h6ulAf>tiqiQ7bS?&PSFpV&Jf&s*N#6%s`tg2LG6f~V~a}FtgT+ikYH<k5vmj-|1?KjJH)pyrxFHSI^zL$iIElWT`(Gk2xPZj1_7x85KBJ$1>IgRod^0gK@%s-n0tK0(2l-SS*cJP=w)<g;Ml&D*0a=E@FJ>VZpmLM{@VH?V@dv3}dK|jt3tZXSgNEPi)K?nf(0Q(^K+2#D59fIRefb@Rspw)#b07a+pP@Z1`sapqLPwOl)5!t)WGT(GxdBRY!V*#5<;D8_`4Ll)#EjWU;Y`6&hrojb>2}Y;Lc+FhWIBi-~k<A2aD5LJ<oj2cJi3R!d{xW*Bl`OE?fdF|@h5Z7ji>hc>;P097eK@tsfhS?8(W|0vE=IDf!8QG#h9lD}K@@B7-IxqaY046ksgB$vKB7I%CPyo;i@u(tZ`0^tU65717TNx0fy>?MY*JO&K%Eg(q-~x;Ux})G%Y(B}Q1x8PzI!Yu9)DLC5^^x&%bl~)C?u<nR876s7a=i#6w3e#5snp$dGavwJy9Q1$o$f&>IY*-HlXU;j#WWvLn-1=NG=8F#^SM_bO<Tt1g%1RZKJl_A&WtRBB!1^m;vNJ{oU$nHV|?p2ysh7+GF?{ZL#ifwBnxU{v4ytQ6;W6`s5BqHL@<wA?^%Df%nxwhNX0e`?3)4Sxql1r&tvCgMm@^SPr9B4$5KF+PY6bYLda7l8Yf5Q`4&{W`>!9rR~G0n0^?=X3mpZA?(wN(a#RVXs^bc1DK&Up*-Ih)KJ;P{edwiKVB$imA>)#0LVL?xv&w@s^8=N_B;^-B&o@qP(yAWI}}~1hdrvIQVRLTxIO;|SU3wJj=fGbOxI+npI6jcd=c*`7A`My;j(^v!jxh%nr5P*hgVRVTprYZ`;_ED(m+ZYK86m5&;nX}hD>qVd^EQ_l<_T6JW#QRJF8uJpq?t8*(hdkjj`w7TWeG-2<9aqk-MjRJ!5aTGyR4*y3re~poti4J^7y{VPFqvo*+sCXjCxV?G(9E^Wg?0J|rBY=&Ka)$Q^<T4vL~He@boWxK;!tR{45M3|VevI5Ger@Hzo!f+N1nFhIgt3-&0fLqfbuN!jb{IRyQx75|S8*>9{Y`h%hFW1Qi*z0j`P#a;ReD7S_CR`C!_6&sbnfCFfEFWaCT$|@d`U9pvF)TD|C)i@IwA}^bXUgvv3qG1=A5F>pHmxLO+8*3)p?<@HH%r7>0)BR`soq|O0Z_mNRP93IhtCB_0L4AAd?FCqO!93<3x}ER-&5~)<){=?wFDm?w^fjP?nFx{Sdk8Jc5dW2wmX>@f)}hK!7}+I66Pqrr3cCKk<OBeTr)i|3Dwe6tLWgNNAArhmcUE(zV+xeQKI%%_-sPNs^4!AmJfZj2@Y&8|G>!L5VAwy#?tiN8wVlyy>g>q{F8fCH@dB-mB11#9@UY=#E_6D;flpMr%{YT=)*4A{K!*GV<>B*|3JsASTHThDG&<shnK1^pE}Ll0#=2R0hUBW$0YfTbo?&?MO~;#nA*@b9jBO^0%zH4%K-VL21dE>BdXtuEj?qA2HUUj7(UkReCZJV&Cj|YbA)oRh-Xdp2Kn5@u65*=4>dM0C_+PV8S7gO1CxhWt3t-0sUjP=kEdto$aigt=SZ)DBj3AKB?~yI|hd>fKFU?nZXg(VpLTt0xFa-L7LyYAG_h-XTsG?{OQj4ces{-IEok;2`kU%YsJIipSnLMC$TwCFzF(v!ll77WATfWO8C5sjJ65ir2D3!`oEJ+OW)jiaJ14DcG&zq~N&0M8tIVB|IBeOMKu~A8E1JhAyRR^a%r9twF3aJE+%Oyr%bBQ7oO)8;;5yrfv!<dto02h*y;wM>Asn3;PB4PnWt!pYh{!OJ^CIkz*1`w<hJ$uVFOLC$l9{qS!{?HDY6g=@c(SeMs(WAXrY9fvD3ArtE-GNk)0XaTIQ~bGfCIV7CaXI`FFLPxWt=N{CVHLj#<7Soao&$ewUn1?BpmOJ>r3vY?GH0V(<&O^9#$1gKgV$`-xqk?3>GV%7Yf+;@yK>4FL9=3=QPgN_hxDdnoIwS~R5*v15Ot*a7<fS@{HY`D!BE>codggI7srUK9>$S^hMor~dS(Rf_X{3Q5+Y!Dutz#ww}0(1LnT197?;P2*{%P(BC}plJ~-yL3>1(KV#OO`&5w9tJ?q88*p#~y1GiC)1#uner<t~wOiZ*8DFFvtq)0*7z1h%+@P3wj$G|XL@tK1(!n@uz4BOmFskfGG=V&^*kG09RwQ>eY^3=vc`_$jCIFFy!E(|o0dlf-|LXccOJUAu;6VEL}Jmg;^Y%PB}eUhF017?lzOO8W|cV<-+4tKA?E>4rM8N}W|=UzIP8yeArE}R;G3W|HE$vZT46gCi149n!hWfO|U0uROx3o7qFYW;ksmQW)bct@akERMsb8if|>#jB~g(1?ws*C7Q!61!UXdUQoc7IY61+p{M*=@yQ{9?5YF&w|GlbTCsnc_)K-Y(&u)$+WF-Avk?VvYgNL0!nA&w8!s~RS1=Yf4h{3D-Z_19rL16fdYTVR(NjmSscm%(JvOiQ>~5}Be@g;E8Fx0Yzjm(auw4tFv2}0RwOe^fue!}K22!I_YR2Xei2jkW`#40Lf|xJ46(`&GAd!eDy4g~tx9B<PISLjJGBg-0K_Ib)vX`fAqU$%`RZx-NP<tyje*x=UaN(&kva^3wpkYbdk!MS$S<b{d&w&vC;LW-EsA<Iz3&8xpMzoZRGGX>W%WLcU;V+7C8u3W22WR{!TRmmL9T>C=e6;<66GIjF_}bd#nTlsDeKZ9!2bGZr&$sxYY&;U%pQIt-c~!8<f{2A*mnQ;cW)AWEemZiWKVULOQ?QRD6F2HOByA@!mW}Uk&PV<-l}-P9&$#;Jr*9fip%anIUA0O5dJV!$Fno9r~Sh;Q#j<kS);uob`8)92<45$TgDFJJ6QzWzAAW6+<wz^R?>j%dOtjH780!&kVYdjA|}B>Pe!@&;cBN3=hPHgl&0k)vS`_Q@VSR9pqAo9brwrLVoT7)`eIn%jf?_7G`>V53qz0-lTb$%%-c}S>Cw9|CyAB6Rong|i6P-O|B2q$oM*QW2rTD0630*N6a$uFMjizfE{+epTiYr~viKaceAGUtGGt>rHn@kmPn`HMH*`;(W+Nff28wP91>Tn8rov`j-}Dn?H7y&Hj{=cxDCjP%aoAca=D3v1q-G+4&<D9ccv+lcK`(&9V3=NekUl7>#SS{EsT@7xL-CCj;}iqN-l#c}!V!l3)_{QJxh>>Vt-^FEsRsyHbbndF@SxG&6Le3wr$UH^3J`y(C3s+0R&G^BV<aA<kxE3?+`i27f|uVSt++|bXD8~qQ1iFs@JoX6+x?6&$7wn|^k!Nj{Kl5;fPOhogyM-YXmG4kYJGlmr4v~1I~#uYK>YZ@Rp9s>wR*FlwP3%$Ez=8VM$$hk0lc?^+ApI~gQ_Blm8&jJLLe}pV(=6iuA9~=*d~Ad4+PKfk;W>R_oQ?H4Z_~Vmbet6pE3=|vv9!_#BRP6tQx=uXpvwKK(rr5{eqhtJe!~5V7`t{wSyk*NV_K1S~q)Cep<>Oi2wLlEG03^PnH7Tf^#K_2oZ6#|8>j3o+=)zG2kI}-VU6f%%Ux&pK^Go3y^v)h_hNp1t=XsXd+S<(vcj@7>;sCZv^lCn@0*B?iNUGAayQjY82_m72q7dmJR&dE6|9zp44X16YBSq)<fAR5x07ZfHu|ctw3wGgc1n^FAkMm1P>Yg;pg%gCoQFM`7z@}phb5NJz)ljm)d2n(}u=C*n*9sY*)Bpn%|*ls~{=*anQT0z_?KAtLMT{E|)JBtKo<80s9(;d08lF=d?Pk3ik_wm;U@zti6?j+SBd4<yYkA%Qqx`vU)xQ9jHFOKekdd*~da+E|d~ygbcZf1ss)>V*;xSPIV0_9SqWns8rdat%C9yc#fwmFkmR6D5&i4S_q|m`H>wxD?vA>KBqvS5gnF&k{+*$*_$AU(D!ytxV~0dkw$81s5lRf)WsLD(7HMnW(%t$g7*!<Dp|CpK-3_n>OAUlkXrOlZwEs<2JJd<w{#s11HaU3JG6O+rexBcMXU*TKFswPm--+6trslqA&GTWTOISgXEOO~;dvA3er&SQf4{v?^9EpV##3*|=zQ{VVFQ~d>@}WPAT(!hrxWO8X~}V&A&ZbfgMrB-+a>%i)`wf8glS|6QdW{n+VfAEUZfgNnNvraVhzo;OS^dBcwPGf%o|vZ@f&4F)0RBi!VuDyFG-_)cvwF%Pq71ONQr3#f0uZ{h=p)+VPCj|*e4n`nMi=GjYzz50Qd?Zz)?gOe?v<=wjv*4PZ@zDWW|$rbPR-m>4-&iu8IuFGD`|B@)|TK7+RE@Fs08Rfk%6@$Vs4Z|MV$@1P;Co%_BR_JQ`OKW}LbSVR!LoYKY2!FhxxqMYh|AT2U!~h$FIHk*`HW?<<0a&T2buNC$I8w_i_~k`!3et2<129X0%FZ<QIx37j}mU5G;39ZTow7w1di2!xiD4AtF0tduP9@)wv(wz2twD8lnWGo16-QctejRXVRM7YqjGx~lGagpV-)YeAKk<2K{%^czv=4&oubNb+d8HLC78b0CXMLq{n58513)#+*`fi2dJSP3Z*CK$LNL$c343PSU$A#X$WVpIG_%V){z7MxBwQH=5n~wYvxUXKb#x@A(%DLVCx)EZMa!Pan<X&nU}D3UGM<5`$8-q=bsz+aSEu@vjQ#r3_7Z?3_TS%B`Xhh62w(M{3mxS9YI$f6I4j4Bf95FJkAbOorsEl_lbERcJG{9(TTbVONUvnzVf<B|3@W(IO3B-dbsLd5;M3aXM+57$|?Y1f2@rJ1w=$eXu~XCq0x#uerirI@rJWmFnyeDHtAKnTu!aWLr6Fz%sWl`)~z0$o$djx~syvb~M6S3PQaKJ@$}%)U0b|7)9q0AP{qMC}t6;?CC$gb_fO7(z-$VrW!s|7@hMeyL?J7cJe0OEWsZY-6U<~9x%4u{0Kp>7bL(W-iph>DM{2aOkN`;36s@z_&TXZWj(dEnz|;`uQrAc_sX`kKibr3+cxv;?GW&=*N|)^%WruMYN&lZn9wA|Wj8T|NLXrt(R@qX7787y6+{cyRi}taSof1&7sr$!#6{rk;C^!Y^UehKb}P2gwr%#4Th;v}Z^4DC@Nj1=+Yy+!wc$>54_Zd$0t$L&ZjGq$PEuW|LiI+<LIlN`X|#u1v>=@^soDQdh&ol0U}yx%#+`RPUVXVpnbM(>!N$d~L~&b2lso4xe)U=*zq2K~GvTx+L_rIfSy1t?Vr|zmpxv0;7~`Emh)x1+x}7gDXGCYMBswVsJk9W3BHak^TPSkLVDAT}Q*Y&DaATdoSV8ZOln&uL`7!mA=-*NXE=NoCd}Co7o@(v3RSo!SOVh$cJDjGT4U2(~-ovmPWFF)I?$uv6(Gd-GXO&0<`xQ~<Z+)t@y%e=_f}v3;)$=a~XXqqELS&vXxN1|a<~*>KRvMc#h4-dOni_Lhk&4gXJ0q$SKQcm4jl(#MqEaM@(T_M)7fbB^MhREl(ff2mu&ZTQye&s#e?MnSWuojzbLQ)6H!u>3Ar&m<V@ELy1<k*wWAS+0`5_L%qvYw1D-<K9ebc73Q>LWBl}zXPeflQ`lBceq44%Amzsk;^+=#_LqH<xUt{UY4#2|t8ZFjBa_CVZvc4ypM@uSlbFz^nOqd6qaL2zJ$DpXJy^Mf1s;9p*JqF;<8D;#E=e{<P&0~Iu}!vSXt5uG9$narHkDQ-o)a2i~g`p7?yvwX3VP8!!)wMtQ%ayIjFZL8KbVX@PyZaddcFp>^bFDZ<-W6qKL>fjCC98^@afPbVZLOoF2eep(d2RQ@LflCBoQ45+h1iEATS}m#Ii^3D0wlm%1%|(A{Pbzps=1IGcWgGIC2sK&=6vFC@JuZc?U+NkmGRo1af(?~8QXk=WQryysc*#5m&t4Srjwd6Krqz>bRDmg8zQ2n5Qa|govTt9QrR&iZJj+&WGUp+%EoAYqic~?!rYfIWIK?Mo@{ckgpzf=w?^^^qEqi3hIP=zO3h0JRea{coJ~SRPtFcDY+`^7bV0#056C+{Gd!ge#92oiAh^$nQ3w0EGvK^BpRAUk3?`Sp5)PRh|otCaPe>s0$FzMSafI2`<k}^^5N66EyQhuigznaFB=fS-kZwQY|qD^r8JXNkM1$vA`QUU!dLz9RC33c<L;R?HEX1c`qp+$5`xlT8q13%?YWLh!g85x;DBT-SsC-7*!t*E<Tpv8XXJSIy1z%8GBV5Djv=S9jm0wd;a(im<6iHKUx;y^i6R5&*0X&Jm#d<1_kfwJ8!t7Nux+EceO1t|k&2Kya3927om&pgF$MKoxJRVt7!Jp|egmi8M%TYR8e(Vq@jE?&qlpJ410BB@mW9?CDSXEWxKu6F84X39*tgDIL~5dcK%`^kk%=^Y|=Nmxhv?zju~!+>`1t0~m7!%5YHA7Y1hogV7ygB3>7uN;$4Y;MRDSj|KHE6bp*!*7kglg5|n!A=mVIK@rRyz()@6Vph+|0qq43Nb=Kiof^#dW?Gw181FeIBVKDLLiC=q5<12r=0P1f#9j;h-9q!6<|=wn<X&vqhg3E@4Z2T|7tY{M7J=3G65bfVpRSgWSMn=rMI3Lg@1bJ@rI=<W=uxB^-#!YEnLvR;GBst;c)c~FbPZS=J4Y7rf>e$gn#-@$+~GDN8jD!7`J@|!8`{|EAxX}>UEh^cxxi#n|e|Y;+ZEV0u6ZVgh^y4Jq0*G@+DX*zL*S@v(aEkWzmD+v4&xLve_0>Qs5V*4>nGe&yFEG<rkXllz<webCsO+k#rsXGdhC5nFtYqXXApj!dB|^y)#H#eJ2yTWYRwe*-);D0bS${`qED5rzzL<C^X&_FI^(%OG>CR2)dQ3v_L>ALgzW~{Y_u#IxTnQM`e@L2#)nhqgXrO>yfrK<6OR<DVLeCBFFQkX4MVk*P?{{yY{nB?kc7j6jIVMn<ec2foLULa~L^;+WM&)=EZG(DIFsy8Ii-r*=irzaQN&2lCufUyexBe*Sl}bP{vJ(>Q3#@g$}wq)MPYXw<5Kyh<EdO)$j=J2PTl!*~%bZrqZN-&Fy!b1qw>arkPAiaZ9XKiCVa}*~d|p92j7*V&3jOByTg=^*D+8KzR#g*!Y4(L#nIpB8d{bfuww^JEY=fpEW=w7Xv(%4+SHv1B?!?SeUH>KCxJg>{A?|7Fqzgmc{f6rdJE+ci%d$$N{H*zxgR&W3w>)sON2b{HHd(|NhrZ?#H5mJm>-lKhVc%${Z(-mi#!aRBJhnfB0eIkzAjnSa^yiqpEOs@iIw}bnZmOYt=J%uL5@H??VS~N<c{FtbelxWq~d5)=UNraMLOhE{I0$+WL*aU5q|_dakCiamB>{KN19OK~2Fs)>@j8)A=a)d{#g5ewr669FnhfBz2Q`Q?}Yd((xsFMy%>LWqR}OilsHt6QL{_Ge*z*qcdy(NmuesOfOAK_BWwTng&N7eLTE4ADDi<hmk85?m!=AqGt9R9c33DBmFhfq!?m@wWnob#pNC*5>QDbvfqbUhU^#q6^zK*aQ<bt2E5vD37xgOnHHJv)_<&SvS{8uWx#kkxKx%r5td%#XZ6M7_{27GJ*iL-uz@rLX&h#j#R#o}ttF)BFFIU`!hH<_<U@w|-~ZQp1Qz%dCz^3=(4Ur!r;05Kxq;H*C3s@%&O>yG?=-7^t7C$7f2lUXA>>xJH^n=+n@S6Zs^^YG3G#p@)08ys@t%qbfN`g>W}oKa6{$70uRjrl$LpKduzE@xekINzWJR78YExyBLYojl4KAK{9!mUov<?KxXZo9oY5qku(OK>SZW_c%KC|Nr!l8OlNPm*d)>;^iy~1d}g!tq)au6aBZc~AdtH&Qt^i)2|N2=pMv=$27n?GED&#TBz&m^%b%s5g*iJ_E-whNqeOI2PDjzZkKRYCmIn&FY4N!VDsV<-X?a<iQd|79tBi78e}hHHZOddDs!n>|VEApW>)12Yiba2P+5Ur}%)zI+6M@Ak<h?2E5SjDW-@o6@^&D%_aWF8C3d933A;=mxBvQ=H->UKF$U#mgO!5Y;Ybu15$H0yOPq+WTuF_51*HT)<UDlhHRzv{^&>vNdKsFjIH#B{E6RG=K!HbR2HAOvUCJhrtIiP?B>N>aGBkPr?+sgqyhLd3HN}wU$`%Og!yS24;~|9mR=NX|{R~Xx2ovKp}sPsmfcXDtA%45vUu4wQt+h#n8>H#ZnJ(kb;T4=qVblt`1bNN228}&^-bw$PE}w%8WQGFOvygeUCXiX0>y_;!xve64t0-oe&fb<86t$gZQ{{Av!^5X-Q=KdDKM$9hANSC7>Wic8HJ-`t>%VlJdCjVUXr(PW<AG>p1jWW)jKw^t@22)5K9Tt-K^O6r;LCIcRMigsLUVqyilUOJm0y(jZy7@J}q8sQ^l=rRe6vT2={eKo?3?2VPir-4xhgW|ElMDHf+TL{4fxYY2Op+KyC*eTFPaUmJBFlzT^61@P!kgJ9rIDfn=ca4iL_gS-Z8HX(@EROh_AYn*<CCxjK3w<ih4@GF7$PQJYWHY~aj3B!aKs4YP6L?hBT4DVAsxbs=}@UZW|tnw5>l41U^psuT#2fenWCq~wGye>Mw7*Q>PKy4}7=!|zKoGm>4P$yVO=X$`3$eYiQwK0^$zf_y9<k=UVk`pt?9&IUJm{u|j7Uk7H$z^U_bu(lU4BK<l6CqHR4B~MECWD!5Cju3OEwCClYfRREe|Wf8TbnP>y&Bs9#tj9^*)aR>*3Nxt-j3J+d%Y_$%2N~5sb{FOAzPLzSI|A3-}v++Ogf6_*ejlerb!Kr$oGFAcr6deH7h}D=;5T|g3hp1)_Ch@Z&lojg~JBGZ6#?ZL1`vCB3Vy3F*KkJG^KG6M~Ar0gxu2nB{<?}un>>2vxW7Xb^VNB5x(4S01?*~A~F!^fE$+TpoyLfo(Q<ezLt0*XJOw{f7rO@SSUtoTq|RGTO9WfA9DYNw9_@p$mZ0Cf9GdwqXMMv{kSi{qi@@%b30?5Fj`($U!JNS+HSevS@Sl0HIw%xycZT}%oil8cga9YB$=Jt15}akKoFugPQ3LmoHF?kx@~cwCeA9gJhH6BP0en?rcs(#lwsTc-0EzLvO#$!i!F&7AS-;j-Zc;=`F4vQHP<zW`1R<pTWnW(>0}ylrb@t_W|31o_0~g2Vz+n@?V|u)?vOo#v&^Aw0T&I`%1Mzun%rD#JEN<V4}i-GVMZ52rAs}tjtftTWf)OXLFKldNNhN3Ogv%FBL7sx5|hzNAquDU5R5wnzDuP9K^_f-gBy-K*bM_@y~eKF^0a=35Y%f=K4H}<>sGgt&TY3>&@NTx8FS>ol{Lj~)I9(7V1FmpHOXNSe0#KGtu(1xh01R_^-iS690x`y+gDg_xDKp-a24OvSXTC9vB8Kebo_Uy^^@O)mH;r=!bE)l)@@UJLaFH)Ya3m+gyF-+YjDo<qwo(3niXZoV~>Xp8PcYO?6olzf#E%o{pw1k9e<F~b#bSlfYUjuv4Q|$RBy+O=+ZbTWEkl99wT;v$H-1RZZ|gVJ@?8f2*l`}gi{|EGdjYV4LAy!lm94o0u?~Y<rFmk1EtX6v|f#Nl@jClqq}s^_~m%Il;+kS!VZ73w1H2Q8K;rnWJHR<FVfjFB=ChsSfkuAXA2Pq81$@HeLWk9*pqejm4Nr$Fu{wSKs;?_f0QEeSLr4Yb_Ad*H?~@UMN5l~HPt~9Svu5iCjB<AbX}#XVfd39m2W`19IR{{(G6a*yNTsBUN+8hi($m#$EIB-M3e65cv-Y=OOM-TK7*Yu!DG3V{p5L)p3Ng_I`(ora2V`ob#QL$p@krRvJ8RAKS18VLs25J(O}ynn}Y#=Wz**q@ly!0{w5oL2$lJ<4PHI?5|%+OH0#j8gzNvvYme_q6Sp3U%2JkhjJFPU!3>afJCud7O~`9LQf=_<mXQHdk90d`i<6A}8y1W%s6x@W#VBZsV7OL;KtjE);qtdFGjIN<pJ&(wfYk~+2c=_kWiMeMNXLo3zDW1s*-n0`xobj(37ck~D3BMw!s=6ZmVaLIjD)8B)z|D{pnh+q*p(+E%e^_6EYTwF_Z)p@KD(BqCGTHLP&Nttu0DU&tCg<J;#bgAm^9bdq+Xsdk}m+*Pcxl#Mn^l{v0$z#Az2UHIfW_6<JM=gpHEhfZ+&?$@mCH>)2rodD1D~^7YlpWR-iw!>RTm4V)>0Y*IXJoTffrw0L#l0x~<<$i0rFHETR5|0SWdoZ(LVnaJFG0(J)73jriK22qtL*7|&u{RS0R!`N|N2*^t7I1<@3l3tZ`i^hWyU2|vjb%`y~7Pfp2Vu~J#rltgw!C}MogN49@4SENV$>1aYrzUH!j{~zOP#<fju3et1xW(;)7@1rL_IBQao@;B@p;0|WZ77MZWLFXdGUi2{(IF=W9FtYZY=vnnkvlDUug4dpGY$)@pD<xAd8MQvRoL@t~?Gmb4_DK-Y2M{B?f&z~4rk_FR<cN{xH%((O3bX@HnkK{%6wVi;797-8pa>DABZy1;HXn`lN>A9`oMBdi?s3ic(nTNZHzY%%rhJU`x}=K!H~Ug!cHZ8M)rsOa>JXqDwFm?=R+^wMie{5Y*7RsuQX%lQP@@H+%YmCMbV?+8KWi&-mU|`PTkpHQu0%c?HM;$kr{l<z8qmRV5|?<<EOXyn)f#5j-SwAgenV5kAACLHFbuM2Zn4I`%VQ1Yl7$(4HLV4^9s3VphfQql0M39K)CxucpnZFm+;E<W<{6%#0sXG(<2mlu9j8po-}okcjy~8Dm%CZ42UGs5b_te|yAw2knqi7P8Himo4f)d}cx)RrJvMIPFx;j|tsy}~P4ov!(9muZike2Wn-IeJ`{aP8-Lx5>Gk$z~b)hlg8BvqKcSi)O^iCIdU-J?h%WxHuFxYv`3pWO*Zl9aG1@{laje$7w0wBwCe{J7_<ad)fO-PjzWAj8?T4<K>lmLMjDBy%A+4NH^Bmhhq4$>G^j0cbN91)^Qa)s(I;R$?mP3bwqjvUEND3ExIIZ%NA1BD_C`VOxT9lP;u5IF{&ogugLppYBNXW@nYyL6L>v2j(PtVZVQ121KEt9q?*MQkfU3n=r)yGpWql$q0t0}dA2ZJk|+zhOj_mnZ{RMpiIWsZAiMBCElZA9ma3P<z~z*TMULBu@K?SWxN$<8zp0h0JTw<YG_?B2}d6oUx089<O+q&+mQw<hKqzl3eKp11j7sj-WYDh)f_+J_v!>X=!sO*+3HLa4%??8JO6bQJw#(mQk-Py(H@;r<bG(m#P^CUAsffmjGpb5}UAx`pA$sAp|n6OmX>4Hgl1LSG=xNWw`i~6A(yJ=VMXr1+jRO_A=e7#6_Z7dsJo=e7$Z$;F<3dT42MtViIL>6RN?c)UZKcXB4p`REt;Z6b9fd<O;n;g9g!D-cz?myv#P8yUHG+&jL(j)@b;Jjnk!dv}4Y4yrR8e+KYgoj7F!mz5+n#VcsWJwzbVa&1G`dy7P|X7)N_oaA^V)a-5wOs}}DR7BjLiC)#NOHe1-2iJaMS;0Njtnj)?;?CTP^(CN?)?zk*3Pn0zpp)qh`FpLguD9?_N1yYO;u^VN@D>1rxeLkXo^D`&xv5-OH@&9&t2*$6MDw|nex&hc4j=td>%ndY^@^kGlEk;<0y&0`bT0@y9^HRpKni<5(zRB|;XwTQT4q|FvM^7Veq2DeUD1L+K(t|aR3#TT!rZ-|0Xb;Zt2gDQbmoDPtl?)-#Lx|Fv`^+=i<4D7`d|j^JQ*?t7=+EcY<dZfo^~kUuya4L#3=95--?mli5jjM>G??9EBH3OB=!Ade6STY)qa+wynhiIg*H{8s#{-tX(N_0tUCG+fG@isW%D@*;@YaPYO1s1QLQ}@z=PJ*2Yy`VSZp>%`5(L5^GUG;S04<*2sj5|`wZE#>6lOKFKufSpqvYyJrFw^71prutZc>#BlUw2U5mSjf)xB}*`C=21C5{$Bj1u&gCU5Yd@tF|LE7abZ#@C0wo|O3*{`|@jycc-(dz>R-1rBiPLAY20ce2z-=zyFDO?t#3Pl;K7K-6sbLX0(1EFnQc;?c!Azaz>9Oc!7ifobrp+qD?5Hj2|M=vAR}0tRB5d?aY<G5+$Dew(n*nG#mD4SqLln^FrT<ktz((;blCxWF`UMDK3s9=;BG({D}GS^|7%PT6*rACmJynJzoyrxAdd?%bM3WV9r9ti==ech_Wv*8Bk|4StZ7=jcYwjWxDJixHvTt)2+a_qMq&t$Org{&SuUCEi%P33TM@odb-a+NyPV1$Wr1#{x3b`x=bb4&e>lK@Rwa_3?mVS@UG0F|j%bs^z?OznoobLP0P@SvHqzXBSECl4kFwF5Z{_D|3N1XX^_Q(@~*%0bfi6Wglq^`NQ&ipv9F(?plq*eZgXn29NBEdLxF9&CBl6jZV--s5-XbGp|Z+O9ehRH>PO7IscBJ_lM(O_$}`fA$Ip7XpJx^sbhsgzsA86&gwwe(!**YiUcqOn{Z0tY-S3|pPitF{$9iMEF*I3RLDZN^5ARev%uQ#W<<6v1rOY;8w<t2l-R@r>45?LJ-A|Ji4UqGHRMv+bez$!XTj@n1}@V<uK0!!1#{kI6^fK8r6c#g8k5jTXUG=;B-f|C0HijVGyA!?7xgVlQG}&<tod)sxT=l=+dCa`?zM@>SN>A0`pkj}(6IbwEQZz%yj7;yQH8&tw8epeAl|*_0r3hdd`f}$JWrt#;-_3{EC4faowX34C3&Qi@ot=M=-lVcX;d%JXr^1*5IXciW{FAq@Ylx{xhZGY@U>)&uGHB*9<7;%ENZ%zfMd=G#s2alU&Ji7f=qvcipRn#a^2wAwz>z$6P?)DqT!`Zp1K}WVa}JE&&2~ZOv8`*q;E$UDuO&9#g54?9OWEV!YMNM6r8%|Z?5|qMgb`2p%J*(+X2aebpiQ>8#}GREc5~U+4~G9_F&GZjtNjb^o+Pl*J@t}Hn?V!?s8oa4SiZ@qZ9E@(<vU@vb7u6ti3wGqZ*&V-^{GP&o;5?4wpZC`mo9M*sv29GZ@K6QJgbM%-M}SdVpk)npy;#l}nnNq<g@eakEAcWDj1J1dD|En*J-l%AD4_xJ=*F$<(?QSwR71r1)<2+gnqSe!B>5&<31gjhUocJ5#H*vO`@UzH!%mq|woRddLCz0J6!ThF5eRH|!8#`lA*2&_|bp>X$HHE(BH<oM?h&H%4(z4bY!?dA9~b_?~eSs;}ZZ%heQ~|I!lJYXDe0T}myvjVs@~48glJFSe<IKhN&}B&jkPH~V)6KI)o(2m?Nwg+!~wr^~K8>QIsPZdRR}TKeZ!S~%){%o&xKY|v&@GkpMqG?f;u((cS_`2`2#RUp{Mm+m#dkGi_Em=gQs77gHjNQ#qn?s5=>nqJH&u$r?DwayFV-R8vaf#_dl@~O~5HXB=-^=FQcTyS={Q4n+0gp2(PJ{+i(yRK6lqHc*`_;1~UgCPz8+OGvMl{~(f1zXu-Vf~9uHy6#n(8Rzn^Cz+}B_Of2t6u^_F72LVAUniq-vVyVjBFJgnAZgx4w}d%lTIo}^d?k1FD!%|9*zVlP%N<;^S!!skJgU^_B4*vwgm_7%tJeB)IbN?D){pJVq(o&;?IpjwP;i5NuNSYAqNT!UV!p1WZKz+c8tI;a+JO5WI@(c%hC0=6A5ijGLMm5fh$yI7k}+VnxZp-<oET)E98I(er%aLb(Ec9=D7*2s7i^DTgI<KJccjq5qIj7VIf_5c290Wlb_>Ucv-U=42%M$unu7!sXqNznc@nEY>o;r`mh^IT@3~1$%u6RWoItapl)f8SvlCCuLFr%$1hhyQ>)KoaZa(Bw6E7K`w3DqWW2UH;h%ttX$0?lZAFW`T{giZpstfvuplbKU@Rcd!fC4vZ3{lrJ8rNq1rIc1_$EROgZ;)LQ_5e1LgdnvQwU<Y?d0>ia7|ZUmGTsWiJl~63`X~j2PPDz+nHjSE4WG{NvPOa`t-?zWsl^<7VAw<uPa!BSb-IGa1M_sVq~Xb5Xc{U6N&DA6)#5j@;0v+C|6}orECl&)|0<euk<?39E9wFiamZF?4X)6&h}@31nW8Tj6gO+L!yI8L2j#<VDkxHLzMsi>Hue?e97lZB2j}99a?-#prPRES&M;b)d~!Lx?B3tb{7{}KOvA3rrj+v@-46yy4pM`xV5g%&D84uhtRgy+E$mhkP;!c>eW1^A}CKDf(2ZJPzlC{rqCSrgyWRbNF940*^8-tb#kAN!wbEy9T+hF!(~jB{>(Uio`jiNG%bHPe4X85#CcX!G+O~cEUs^#vcWOX0)i($#d(E)!FwGfE6>$eAAIGS6AT@(2Rdbn@3ymqH}?HRk<aoT7n3RhjvV40t)UqChl9wC9B=5v4n=v?G6{N=Gv@e^z|kzR5ZruF@LK(801)bO_*7+i0KnRU;p9!?iNpIqq*yn8)9fjYzlOKroBG&pbqJ}*xbdSc!i<Z_@93xpT6)cqNvgo<KlMwdJ9mKwmB4Th1$;joK%hd@WHmUfLLY@xgSH)GdD?L0qQL|y$okM_Mic=*NqY%qJ{4tq2Vf96;27x83xXgHgJZLA1rdG0u)IwM$qNAGK*IbfR}@F#$pTsfw67LCSo?u*m>(5G>YxzmhVP+6M5kC2<U*cpTN>->a2f&x-im*asO$g(V2?Yq>HyBU;#vxS%K&buic5iVkftePg$;AMx(!(-zNj&fzyZ$g)(C`oMsQ!$+0PKe&;)e|%M3^0t=1#Js7gP%xDTQP^s(+h)6glsT}~=E&9zkaldQZMJh0#`TpAAo18T+oEg_VX+ESYk#sAbfX&WSpn@27zl{*PmV0Fyz2+FWS91%D1NJf6AXD<W-uT$AKc^WaL7bc106Oz#+Bvb@rPAQbqqtjp^2e71Byk2AXfA9WpDWQ-p)FhZnP|P6kF)AS&44qI99X+_Te^6;CR<Wsh8GQNVlUvu+`$H+A=Kv)QMVUcqsBIjOq~z)(BH_0l3zdr`0(6Ud=pU6tdLC7wD&AzGlT78M?HtmspVe))s_OHe@d!ye4@+{JO7fo7HJ1Y{HVtHb=Afmce3}#LdcN!wB2wOx0|^uyeJuneY#2Zr(FhdTq{)zg!*YRG-g|YuGoMG)%yZ}C=(sB>GI(F%6?&uq39|EF9yED!AdQ63ol$z*qn4<~$dkg7bSTN;pMH2Y#!{Ku8}T-ixu%vfnRlh&Cf770%-lJcEwQF!M(pA!-MJtBT5kNPH>y|!zm8;)?PGBdl$KJ`$rsgATwP{3d3&9r$xQjH{nvauM$0Wp$YwwZ**yhj8DGwX$!KbXI#c?N%_7ZPT_47J=<fC(y`fjE%k@Z{8Vgj9$-e0LnL}3_-K}$Wc(nK>wEK67cilOv;Y5d7A7V7E0!vTDM|Jp%1EUf`H9Yt$l+<JdQs=7yn>BaHd`H8Lpy5Md<UMkx0l?n#XYTnZ<BDntE#u6^oP(!#K?+eZmx5kCdLhK4+tHPnBBeP#lNs44*vs~?%rG32vqW$Rw#SL+@-MY30ji!ld(167Qs(g~F>_<>REE|u7p$dAHRQqWN=^hnPgUs`5YF=&>k|3~2AUEE(*}z19c-GQTbK=xf>hhpunLG+`@NR@Pf}ZEZ`H3xGSgfr%3>-Ch_Rof<|J7p2$$tvB3?m@t)f8yEI16@`gB+@3aMUGErvfAoN7jsBF~bg#b1Zv>4}*;$}%Y!(Tz5g(8xb}u>8I=gY)b}FX70p58!ovZSd~o?Zx_jOSnFj7(i>{3Z%>m0MTO1zAQk+l5>LQgooAf`l%BvD6^j3LZ&0~AT)XhI?csC(*o+Wk~(VR9<Wf=@YDD^YE~^4l@6$ETkPY+WaK~56ZSxu6pJ7{rI0^1z$pwwp-c27;){YTCRkIi`Ox0Xs}dlk6Z_ix&yq&AiV-E^q)47ItunOMMJ@T}ZhgT6uX&~>D4$*OG_`(C4X46b1ii=U5N459RgYsx#hjd^B5X)UlX3lOJtdR90*E12eHdxrl$yfJ9-AS;0f=ih-uF8Txwa2oN(<*Pqx;AtoXu!G-W@|nj8K#m^C*%5;HC6TuACcl-G)s`c6XheZR185y8UFsr4(3WrBHMt2kBu>$=pz%sgp8+;~vohe25jYDMtikH_$I-cFsS1j8VQ!z*<;*MW>|*MeVkOEpiysD*KOLytVDqoxad%0eA#bjW6d2Q2{68JvgFYPPF@4s>OHQ+WoX>(9efGheQAB5EZaU+`LECVxjSQKEX5&9bk$G)<y!tc?YCSsbNsRCmW|8B;SM=%>epPZ*zwV6W^G#(^b_Q#@ZKhl}|RMm4Sk0wM)>>5(Pnpgpfm`kY7P=JWCWAqL==4ToPCKB1x{d#AIcXY7rGU%NZ-P(-Y)#yd9ea#uT8P>?C%xxj|AnQrID^ToOgnNhhR@Or=tFj~;}S3{W^lXGS#v5y$Czkggw4vIc}AQJ7ZFI1Jxu<g6qF8J2L2&3-xeTd{O<6u+k08Cbr-cNZO!B===)LIIjjvmfxyXixGzLGX*KD=i+B=5gTPB>G@7S;CJ#AZC6AJ@@k)8pV7Wfox>p%V9>?SqRe41L?<Rm|dA-Xc3MFPT^SetA*5s)Uu$M%NDU>5ZXK9v5cQ($h?ZfRp-IBFtojEJYXTxv8*7GnY8bZMzg)i8#=S`S!`Q+XAC(-eo3Grci~!12MP@a3v@)<J_0`VH|yCYJzWcG!lVhozR|Z8-b&pwg0=__J5{C-mHR&2`usEhGo<P`@Ne2_3gcmvE<V-JDDKJ;jy303tQCftcbwy|u3S!=B6tu<Y12+zedm#xp(P7wS7y2em97L*h91DFHjBiu&us;8d@MAuEsmn>ZHkLQ8ED-wY93kfBUI6LGgn5$jVW0q8$xgH*n{EWauX`T)MT0ym98>o^-ljW3Gb57uP32;`V0BnTjrgG{?d_AM)N)pf1F%kMUp6j<fkDCfecf|d~**0VyS3`A<7$<Z({sRb0QOSehf6$qqL_fh#X2?8L3^+YScVN_)^LhIMqeozv>Z0R<DY=!Dk0XwFzkf_YyZYGYpx5(RbM%AX2C|70;n}AckMtWST>`WO0tYJwRhh4wuk!Dw+!d6(aIjj?UPu`k|6u6@mc89*VV};)-U}W0SalZv+Y?HVF00q9rJ@$wCh_Gn1Z+>Yk_2&^nspM@1>1c={VZ3(TsqP_Svt#s<=0fxowpyFYUrXX9eH;>){3p#Or{-}+z+)81g9#bE~#R(296g2otKLu6u(+t0TE`2V6$7I?Z@$RmR9z!_odKs)AQ#6limVI{+UDFHQ#^t%VEq@P4VqeH>e`K!u)vQU2a1cLy{O|ODLhFU?Wli*KMf4!38q-UwkI0*72I3E~fagcCeh@l1U$p?G<1R!YlH`0JFw;sR>UJA{l_?v5b-q7(sj6^~#7+z!dlNaxgk7TSApOi^>2jr7~xS#q`$`c&<S3uu<T=E#l^s&77?=Yy<CHeXfi9Fbq0cxK0Y||r0`8}V{xxUMD8&rEskXP(I@!2*_w(=|wd-B$66A+Q|Xt$r|c#E~5Bm?ytne-o>oDqLp;pf_Uw<#fFR8$il?#JSl-)8@fv_oq-=-ow#R8Ul;sb+iDXv!ILyMZ>ry*{u2IHcMHG?02?hl%T9i0}~_($44T1-I9UQuT&~N!}FJK`4dFzUxItZfN`x%pQXch(NSXwmrniqnV3=>+gg1Tm%hdojr=s(Ur4M0$P^Emg2rdH{+EoWL%e+;gz)H&^`5l_IE;byqiCw<eBBg69M~U){0Qqx0GW+M@~C3_w5#gShXb~uD3WTg_>QBfbR|Vr+jSIxze}EWD|%_r!;40Rt#4AO{FdkNC0N0T#q7SO$g(y3p%don7t*1vsDdzzKHEVBlP*QqO;A35TVX%GW7DC5`CZcxmjgOzvG1qG@57-d<fi>)>9?gsB1e2F!T)CbI0#Z8aecHfbD`WIzof$#-H8B1{ep}-JM4O1i3BFrs90g1IFT3M{!7{1dBJMo~(*T5~>@uky6vQ0C;<_IXQLz@%vww_y4nAgWt;UE8r4s6!Fe<fCcw2S(+FuRC}A_hByI6<c21Etqe;u9)anLVZqG5EM~q=M63QX!*6Uqvn3f2PPbf3AbX<#PqLa{%~f`xA6Ug3n9Aki-+xFH^;@UwOSj7n_j08j-ZCu!$&h6KVo?Dq1`Eb^+``ZeKTkaK0Z2v5@sZ#TA$Dq^BLEDTAu+@lox{Bk2O_CO!v+E;J9K9*{qL2E$R+}J>bW<1v`I#Ijt&X11g|k&5{aJg<rvVqm=wS$<vQh7NlB;~7*;+g`D|gO4=sY!cq$9pA8TYphD!8A=G*6&RP@Be7oJ|u?ye{%4s;`F8|g_(2I(_YLgbak2#=~b(^0~dffC6vW*Quhv>)g)qcERa1g!&i=0Z$nQepf7_xADf_qdtb;!~PKZWvMjdFda-03nfM7$jyiamvKN3>m3_I)@|>>3(1gxsXe*Lk&%EX%4V=7?4Zx?%mww(<N0zj+OLqST7ytDs-mH5lFFE89_owsh1$$Bg8B7%^)WxE=sUoEJxNg{*yi}P*Xu5fVBp>$kYx7q+SNhp6bZdch&T>2{~%C!Q&Uq?ebCr98X(#R^8+KNOwBIW^x63>PM?5f2pbib|za@zKonJE{;Iaxi4>>iVV!@oKkt-IVa*C^Qh|yXX7qdX#<h=DIQcm5eFDb?WimcpVmhZ^HV&$1LQJ*l8SG1stHHA*S9tIrrFqJnqadSFZPM>GROZ;r%@jpHKy&qjg2pz^TUbbb`T1%yce*YB~om+RaKzdh$Lw{smAb75)cOP-#wK$<0+*VS;I&LSD$qGEgSfh18kzw<&0cNyFO3m7MgY=Nd_yyf}JhHicwao@3ZCF)+?B9iFr~3YBC`w+FGG(aqh1ZcaTQMQHD&#=E4z^&;1PV-Ey&2x<XPt%|7CP+2HI_T(wKgL+2x-EkKG+RfAi3FFg)y8#uHRd<f?@9`m0_VaVw^cw55(NI2B|8W6+BPa#tLyd7@Q0pzRw^@GF7!ONHi16O;v?87HY-^Wha=3n9r_=Z&g|85y9NGnlRehVXYYYjhDFpW-k?D3_Dsdl&loU?K`U!9GuzokX$54rb*8`b}erb<FG6Tngv)#6dEgLB3AqS$7P{D=Q)dO?VpsTn0ppTRJs%3}N_W|Dygg|eeipT(I@Sg}72UU|6j7`bE&g)%|3M?CiX8EM6-pYIQ1;(0~&hX~)BZK)RB>#sNy-nA2Ka#F62>deuKPtm)!qw)=3i-yRj6qAY<cg+wLlZ00~NBCOnr?Hbvn&;6+gu5GfA{LIB_3Jkzk7awq$`HHLMxL~&kgGDR{e}T{C2rUbIAO&F45^u?KkYiaRK@D*v_XW5k3`Wyb<toqlfk{Z^myAB<f{D*q;4lO9A52K)=;yPUgy(6C8>dYs)S>6&X-_8U_A{R@XUqZxh1luC2y!zC!)|7K7;4NQoN3CZ6|r<Tl3gTP&V8#yf>*J8U-~Rm)SQ!hYg*Z4mi?X{$0Twnwmfc#DTJhu^;dqh~xa+xs)lm4^TRcuVF$SB03|PSACeq5$E#!Eqi|8F8?xmKnad1FuZwKGTj1@;h-3qKBMEcl&cojt`Nt>=+t?*u02@*5P1SWmI?YcX%KOD<bNi~`yv0r0Zpdx-Fx7?Z<qJmpl2^peQ@Ce!NuXnF-G|0#0Ly^P=!pz9-M~n$S>Yk-IBzSBx&2jfFr-!0(ek77pT{c3y0h)MZ{-oUKY_60OyJUL*RVqW+{LnA+At~T~bubxmB+^^iCv1nn@`J)<hsS7G8NTjAouuR~#QzFhlXnJ;g3Q4=FJdv?5xIZ?~6x<KFe0sfkuU+GO%%Gbz6usR|BuA`qul-(JI2!m5*1UwNsm%@K`rtMCL6$&Gh+rUCy+6r@<9fgXZ#Vm@H41U_xOR84)_EfxBDCrq#9aSHRQBCQk!q1WKPsNkbKk;_+pnMD?eI@0Iyy#j&PT*CT-3+)lxD50X|Fj<cY27sb5cIq<5MhPZ0S1qd=_0(ptO%HL|nV}iAo2!o}vb$-kxjHIa#}=B>f@s&CUj2zW;1dJ&mCu9aGL}6ww$kd~h9GuE9+^(^?5tQVji)N?JhNa&gGyf;0H7DK+QCqhu~UKYK=zaZh@gowe!f~<oG9Rq4d2}8Roi=tV{Dm7WBx#GzxL<@>z&_8<`+>d*g{>sP$-bP3+SJqtBX-PHBI6KuRH-yK%S!nEWx8?u7ZV~M~jjafH9vqs~D@I?5mB;lR({EdLHv{_`kRq3_hY*Bpc~M$hy2)I?18Cy60m1%=JV2kT&xS-wh7eh1?8M<`7Z#;pX17!f6<6mD*RwHkuPbWX&;_-Bg=bP0*YaiuT@DI)not>&~tQeAJnX15eyWLWx8!LS75JI0#stWoE5ZkP(R&E>PoW1*8xkM=pQRq>A)de{P3zo;1#-#85q0N0FZiE1@VN2$eGXMAe_e?$RZ^g>jgV)JxWRa}$ld=epSWQ!S*%);+|2DnX$b=i=&B<UG)0dYST*sA&oT3pO>kj)6T@4%LGUpb+NzW;T4~2kE?(y)T`c7Gbz-p@+HSJ4|9+Y8QREaRwMYt@G0FrVBGOE7h&4KGiDrCHs^v#<v314Y<y}tx119Vl!=%O`@C8qD7Ta(ZC62j3dmL4Kc2-#Z2q0XrTk-&o8kQ(MVeaeOcz}JM^>1Cpbe!YvJ&Tz|SHCWQMWI{6hS}&s!ZF@1-xvB{=ITiDxBFg@Tc8*w_8~azMnB<nRuKw4E^Wweq1Hz$`Y(Jzy*FLXSJ;#~FPav`c5;P6@PqCmTTp1-(MH^7CDV7FIGcBK<Z`>yTAC7j9rDi;r0z9U`D)Ven;GqEj=rTyIKqFA@h?8N-fJSu^(i4)epA6P}3`xwJ}+KEMpAJ~jfg*+&HX(xc_1`xW|+q>(hBUy`?4I4XWNxG0#j8qcw+R?(I>DxNyov9TM&VD<|rc!{ye^SCrtpX8zlPh+AFn8eE2U=S4=E@dPGo<I}z^rgR}wC@HMNPUz?t*M#7%X^M^wXbxhhp8<ZgML^ccv9=a6bUil{)|edACdq&9QV^?t)#}G*E>LYqf`R5Zh<D^;&mEG!Z|2kxDP~KLpwh#qOA#5-Wa;cISJ~#1Q(;37!ry#OuU`o9<sA49703*1H~f{z7J}|VsY(n`hF>*4DKjo=6LOw6F#a?EARb9xh^y~7_8s4*8$*5s*J`_H;7dR61EKujEw<lv!7h=T9ARos`bP51ou$E9MH)5p_E@=qr~7(L!O)BGV+yRn44muN0rXh`X+Nl#S->mvb<i!Nf}y@Uckxpd?-?8d8CEpppDz5bnIGY-hyGxq~!)R@d60HGy@OVII9r$HHCd1oC6#Z5r}5b%bEQUzO1qK2TM{F9kT;9qI{{Re&^tU%-ONl>F>xSO%v7i-O)aoJJOvNeU$M+i2*?Tk4bcC`>_y>k)!ewwTqbJbE+F}cGUe6ZuDXEXiwS3r+$7mcu?yFI~hLiyy9~6Rs9wtlkcH;i&L9x^k~40!y1MKzWSo(r8h-z)o=LU)6crk`VozG{fJHj+u5OLl5Fm8ED%>180nSLD_$)(v;9&SeZD%zP2Lg5El`NM#B5@RM`R!zTrFnWIvx4yXBV{0bvHz9IiXV<udNP`qfr9cDR2GJNOZM;m84E4VMXBSoHX8V*L<fhIwEN_`ww>6X2ncjtzAr`=jRQOUaRf3Kz1l|<_)3K_rz?=bH!|)KKp+>Ay;w<r3+%wK;M6Q$HzFwHObbRSfhU+8zH&kqh7VinmJl`Nl71{#Q;+w$V^u2_y&ZOE$t=o!9h56#on-m+BSw<%GpQ3lo`{%KTEYusC^geYt_T-sJ4^ZIsPemO2)J7oA7F|_bI{~`GGuMWY`0&*A%NpQjGy5{0n2C?8MyPjTSkwA?#0JjNrB@7~N)pB0`DPFjT3{C)|%+4vn}1mQklywvGkS=0}`ybgmA#GL}+E8w@Yme7LvfxmnuRT?E?EacMz1jgVO#sX10)?qaXFs|_{qEy|Ap5B9OFYmnw>dxoGo&>0+i;n^ac^-+Rt{|R8H?!2HZ(m|``u_B!sVXcja!sUTfy3`g!mUcRlj+LbQs7a)3mVr=-;pz|_TS5P$3Bd0P7r8&UXkG<w51eZk|HID{sLNCl{8>A7z~>1&^eP&NLeV*5So`&jxAY^vf2B|@oIY&bNeDw)u7^=5`F$cIZc!R!fAfyLi%q3F(&DxrY3w@E^(e?K>7esiprF}rlV(1B#-VYqK{}kUs?#-%#CLA*1B-iZpQ>yY-Q%ZB(HTer($9pFD$%P1pHow11+Q~MKppj_i%Si}AmcEr=5Ew;IqRdilr?F9PmC!C8n88Lo*I9x4oJ5WtxMptZ_8F%;ni(HKoc+6%8mr>KFGG(YeMYTmUq1A|Au|6=T(es<@rO!Q6uI(QJ$YnQO^4a8TCBFYV`^t9~+d8z}&ziBj<5U25LJHRLF?hdxQrZ#%|1QFV;o_VbPUCTU-a4Pv^&3r#w&9B5?k#A9=o}Q)CNqOY2$*a|CsZdzzaz$@8@)LTjf}gn_sm^q5Z^<iAF<GF3~TR9Y9$klfdDobB_P={#LT#jm7tk-#xMzv1g5cn|QCz21r-JkoKN%lUPP&-`({b-y!URWO=Q(c_Cz`XV!rR2E*m&xAWlqha~MsJ$v%&SpZAo_*o@o_74YPmIQZC0B(|V1)*}n)V2sGC5wyA;m~;NgO*ZvYlu`vJ%Ftt3yhIuSTAzh3trYfa7{?GRdT9ApbPaD7u;I?{k-7I13H+(=N2~%!Pc3IuI+TLo@Wh&j>EHvUL{NNr1qE8>rK1x1ovLfz?bea~_QGxNhZX+SI$)$HPl-PGI5<8R1)#gtD&^>V!f2&^OC%2#=nZu&cvY7$+kO6)PA<Ys9BfV4Wl>Et%6&O3nzfw?NqpvS|Rw@C2#djxZ8hAr#ho%Hi;nk!OOLQC{-;3L6QLaMTnrrZL0-eh3kE(VgR>cNg%6x{QTzU*$i4QP(RB-?&rPw_UQghIsOXIFR5Ysb0V5A@yw3lC>(ey@Nr4|BB#5p%eLCDBgftDBg-qaKi&4<L4##X1?jh>I_oZe3z?U<GQ4#p1WbpV>2{}qE^`(DBIb=N1+^wYqw4jwlDfU1awKf`{<fR4jOI~hHyIkaSI4rz;afOf&zZo<2MBnsM4iC!bv`w*u$18x1~RXZlG_2K2Ew>Q6~tio##=>TNLCh(DyeW7)|dDaQ(k4|NfbU&<d-?7)W>{-#S3<y3$Q5^rCTrHXAf&?ChMeu`a=sQTTuV*L(eHU9YkV`09zt-3Ky_fOXo=3cfx#(*Z?nRRc;R6|dHU$fW{G(X@H)F>sdx%I-KG26pC(Ufp)B_r@GQwS*N(7R2G*9{PN*WAvs+;V=F8HZV%@jWEP@Y2&vFXcq9I_Spz_=)_T^voT2&YVYbq2HoLsDu}P%LPZWg3DNk6_53T>W)Bz%!Fb}I7M&{?Zu}5+K^4Sz+8g+0?xS=pkt5fG6`&ce)ZZ;Fjq2$vQUejpcpXigib}+9BPazOm|+J72~S}eaR{6@=%KozH(^VMso5lejNTIZx%$ta$*javD4B_C42bBQr)wIj=-lS{LAezjs0Loum^^{O_t_x!JZWbuuJ>ZiHJ0o#a$9m7!+R_}qDb9-f3P^Iz?FU=;vgz!g8<y{wvyAtP1#KKNa%I-z8UYmD+GA!8KfiPPuTkMW&fznqipZ|Gc8!Hr!gt8hMy3D<6y5+Z);cvnrkY*&gEs08Fb{H)gfYAQw~mUIB7+t1)1iZT1Q}Cqb%R%aq);Z9`zZZQ1O824N%e0fzutsxi{FDpD2oCiuSutk;DhA#n68JwQ(T^qr@6<L>BbAWDk%b@Bnh@YV*&>=hC(~RF&LM`WCWtIbyQ2^6Iccf2F@Xpu}3#&+wt#**O;(;v^<O0R!=c9ZUKqc6-~s-@E_Yjyga3m&y^}Ka+Hy;0@fPY9cj+uu*8YEAP0Lz}vlP>WAapDTRQYQfLoA2TCYwWzN``lNIDOvGU-yh7JU%Gayb&vhF+%M9gX7H5iI)I_vS&$%n0(GJBqRoL<_apyPK)V3*56*(ymwhJwOP_&ReP)Uoed38DlFl{k*2At5VT{S8xz<DwV&@xKM#z{dVb&q-)yn)DnzYSQF#11aqA4Ee#FnzVwJNc<z%yv7PA=1jwoHx=BihsO_Sq|MwM;OTAuC8^__4-kJ?Ca{1o+tdG?yESXB!<=wbM0k0;MKzXXcMT^bhN*Z%T6607y?BQ4g$PSY>c(ke<|3Ud>(mF~3T^>7Ppj4ma9IC?Sq(_F-IsNAG^bFX4?Befcf+>P-X3;iQImSrsM#LZ=Z7ePh*;J@F|M5r%B)lBb*6hO#5XO8zplf=JA~_IFSF8;uGv`L%!(@!m5_meSjKACOPPlenD8;Rjf{na=V|E!OcG$>3Me96rll@ysODVm&NXugoJsAG@}QB)wW$+8&*T`3u3;V<O|_Q8#IF%|4Av!emK3HyQd1)2TW3dRXR$|$?8_+j9xYqXwBUhyHVhn(y4<nLgqtnyNnuPrANEAcP^`@79BD}|Zz5Rj>1d`!8iq7_$2^T66QLNA5kyVLt*l(1Br*wdMrY7~GKHhj&rCu&m^8*EM{!-qIP8=~<TW|CG>PNIEE{ZHrtf#7|C3%=?O>NQ9LZSst-6pyJG94TLf%RavwEgss{!3wOos87+T4nvEL*b+QDPK^je@EL=&cc+K$qV&$!$Ql+sdW52;c(x3=JjCc2lv>9Ja8s2DT1xS%p>cKi27Qj%e4(YVr@30KN3ZK<$M@Wg!BdWSC7j5CL}8X5NYB1tH<m#Z1%1Cu9JK=@2~dyO~}$M3M|R8*ny|PJ6E5pxN?ftm|tnI&z@8)ZSZKT8d9(_7rULi{pOJ2l(i@t?lwGkMZs_VR2|7jDG^hx-G_|#B{x}*w=kfr`Dv6T>ItF2}&opAw+661{0UP74Zf*Nf5Ui;H5llD{8@gMYU5^R)@_XAALk!Sp+mQiT+C1FBy*K)Dv_Q3%+{x90d^#c~E0zrs*ET1bYU;wynj?co|tKvC`Q~M`Uy*N|#W1U44Zp;BYHE_k+{ehGpCzYpwycY>0w9s5dzZt0fQ>N{2YqC>h0Jd=2c5C`Facz+d?>q2Zk3e`i3gk@g$SFwK}r60f4Qh7gQLzfXkhsHAEq6jAL-D8*1OO~Hk{qYaTnj|X<XD!877FPhkel}jkhJ05x*1y|zb%Y8XEeMr9@bH5^sJcA(R=r<aAZm(wt9PpL_mS#DzAFMw*#0mrAh-Zmf+9ayRH+WT8E<)Y-i!#p^(%pVLp~++@!p-iowOj4(CttG2yc>74cipElH>$_gDIWS!P!Fd7baoGn=$0ep7fD>Kb6&~SFH$QfY3tua3t)3~`S`@g^!CX31FGH$ynbg{szZG4OV=>;X1?H!w$~I1jWgJ}SPf8sLz8m^B}Xq<Kz~vN0ypE9?g5i%xEyA-M<@mv6{BPUhbB{@2H%K%K0G3}v}r3Rq!7@bH=qHwCOXJb2m<g2^#c+}G5WBBHh7U~I$Uf#NDKi1g(%5IWaEx8D|(mCDx?V)kVlMM1nErr)Kdwu+}2TNG@eAHq@rEjGT90iM*!5NwTOmZZEyMPMb|L6Le{tS{bE1%Z^&S8b8b??DuOW#zh|%~T?rcGbgSQ2sv>_bDiK8*PP+mUySO=&4AXAs>jFopmJmCiu{&)DqU6?bDs|`W&M6l<c$^U4*@MPo-<Uf0*$}W^jXPpYud7W)I2{QsgH-)->f)eFjE%T)_1!?~-DB_~p^P+dK+H$rq(5DX@EJnwqR5Fv=#vM~CCF<4MVHBm5GU{$|C$Ysbx9?LAV8Q~4#12AD8c;-L4RlU*K0o|{QFh@eUsUOvJN~2KWZpRh>Efnb5GheJkCZ`$#0iSA(Z$@b3r98j^Wdq41}*Vo#H*^m)z4;72%z>5>>OZSyDa(!%*Pw8Euzn5@njOJS0rk)o~u!%4<V*Kra|ko;X?z;gH5&7hqL>I)Y3uEwFqcQGpq;C!%`6v7I2#xZCLNJkNNxx0IjG{A|_7W*$gJ4nW3rrAQ)N<{M+x+^cFF*EFh~{!F|;Pi<Ek?XZq3&H^4v3=WdlISC-6$9q}rd#_Ol+=vdVl80cDtG+Jx<9;pcu#g1j9KrW{8^t{zKbR99y;u>fAto1jLE92AQEMT~ejfPXo-2smr$RG=^9M}<n25tbX1&hy)Z%liy3E=Cq>XHwetdXE^{4q7z=P@~)20c)R(qwH{{S;ODr3ycQ!cJr$G%worz_sk1@~5=xQ7e?uQC(4j7QBA8Rp`mkD?9tg<`Ow7*>2S%@Sm`EIFMP=1BRYN;S7dUCGH<<)dZUYCE%SSAGDW=1C%R^V}hf<;HX|!7??{<B>t*QzWI0580wOmvW*|ZeyU4dyOF6j_3Bsa?dhHOYzf*pF{x{mGu_n8CK!v0cU@-sp13ZN1?QM<{W<xR99MTm*SAFUAO6gwR^KSKedZOggEWSJQOZ&_7u@q2V*CU7f;x^S>+FfmLb@D>eQfSGm3--&dJ?uirCDK_0qljF&^WT^@Y6rhw>ABc8EEa^2tGZfi+d;5^dl8vmrK;DtvgU{7?s=n!1yT@k{VFQGn9vD!vOgC9@Glk`;J&hRei~RX(Se%(YGAb3XNWVBe#!a1=-&tY+iH!a-Inj1)ejV2%OMjSX91wA&Gye#8n`u0v2tL3kCFa2IO_<*6eh0wyDfqW4;?iyKa|xMZAZ?Sa6{eTVgmSkmlAf9M_DJG@*?ba-#t!V2u%9a_Au35{iC=30s+Q#VF8wPX?3w*jTyXk($iFa@9fgard8d>Jit2?`^uN%D$Qz=3$@dAgg$2*4$XkCDVyX+h(LW>l$#1aM3u%ZXPI9_9i=7PwnYEH0x5-{MTjouCVH0)hkOhYpL@_9vqAJAGrOOYAu=n@ZKjKV5?W?>79j!{gTLznR)&M|MA$u@on72xRwiZXthpmd$8BVOzCU8RT!J^CM}Zr6giJ(Pnwxjof2??I(ehd2~19X$BLnGpc@N{WjgcwUS1AYow7T#`#RfLN@bQ$U!Yw+>K;*U{_Nbr6O@1ZDA*YlkQUnAAH@r!usZy|HM=++h~*Lw$2k^0M6>*eSHsA?uFu2j8c-J6fkt^B<C6rQwVdrzL#L5S~mW5Jlqqb7#$@D7173^1XJ+Fjs=4Bg{l_H#ELJdo_8*fyrcu8^Kv5WbrBb>nF1tpt{(;9M%zO$t&Tl^<fhA$+vd+6G~B+saf;)kzzl#RRZ;oQ8C2sjlyOetIQ+>#vzzcepRdq!&k!7Z{cmed?(M}nG{=2M<uJmG(%vLT&jKCNCoUlKOg5M>_Wm(oRTeCVP_~wTh`Vx{SgQJ91SLnHf~Dh2r&dDm6{<VD_aX9nBTK!r6Gpung+$*p%d@>4>PYW0aq@t)@uuP;FBi~&Y33VM2yHj+OZC3wqe}{K7|2!2a?3(jnPI+&1^SCu32|rN?L+k?p;19AwvDG^99a^9-8;!-kFncb?mvYL-ty%*4cs+#M2(}PRZ|hdg3|{?&PU0~U1zYM8=pY_c+F7{=^i9{m;KosEs$<bDh;8MDVP+SsS(a1&OB|_zbM#_DDXr4m}}a8W=y!ill@w#K%*0~j#>P)>pe2-U07pE3z<QAnMMA{Ro<hx8nm6>B1y=&`BOc0@i1tqRcrIAGVJ_yR6D!jY3A&AF+VmDu=teSPf%`%xJ|ASgOy(Rel7DY0)RL&OpA{*T85QOSi4qJPMQHP>Aale?tu+%aXT0`DxmqJciQLbE?(tG1VraDa$QiKT2DQ~bI4VxwAOeLWJ1O|pzGWCRvjo?P85O;7(1MV>DaB0eh%58ga(d>$3tuY3D+QKiO-w~`uu{vCdlA9!NU>m&hQ?(s4YBYCLgg_RNs+OS=X(urH|xJa)qVN1j}Xetdqs>RtBLKsAf#kkI!82qY6AcSiMn1SnWq=1REJ=D_U67bULsn9~2;A$xQ!z(dFKHmUf^N$~hapE9F9S#Als!t<qapG%BQqOw|w(I_8g9?Z6({&NGhK+zNwf3oGAU05_DfMr$-<u7EBh!fv1I*<%*V%DovXYype-autYBv|yak3t~nh{UmjxSdtt-LyDY}A&0<{;G(uRDD!UNjz_l4o#1zs2{027oi`t!<`csr*)gjNv&k0RRW(v8XiT|!NFf#8RY%0NbQG$1i7X>UiU@jJ_(KGlhzMHbHnae!#0^J9>Fx3T77_WwguRZlLmXw+2$|9fCFEU+13ChfXd~12m^pT*#ulcpqS6nRw8qIHSp}O{;N9sLdhyy(l~~lJ&_J)P@e@98af1wD7yiw>9cyL@s~-GfMmMNcsFxSNAaMSfHCm*MCifPR|4Ce@Ps*|D$*igl?}GFX>>1x^9ok)v@k`otWDgEl-r;o7dduHULm#<!Q^=G%pC`?;A&-heMf{5B1e$gVB_z^2g~r!mq$w`4EPqQsFtu1TbN8vny)YN<Q1Gd07B{;1tgmd4rWUT56nwht@iqj52Q*Y&H}%An1ja1dkXA-<D6@0<tU}$_vy+6=UWh8=S7?t%YWR=Ji<_n+#Cc%yC7grZ<NY9LLYi(w3w`YC<|A~_H%eacSNYw49LH5UmxhwdCf3KutDL<JVAfs-8W)8Fqg-&slEE^r$N@9ik_3!V<&#uooO7Py`ZJw4UM`Ry#kI<TWP9AC(&j_ebpeNigc=#a&wdqI+W#P>4@Po(PWCxQCLKG_zWrZ*?G4ovg+ej0RSw0ok#795_&^1ks)K1hC`>O39(aB5jjTmsHrpMYs40K96cD;CDn}-usU0?ky;?ckoZ+=a1AFQhkX2?k-i1!yd1syUhK1?7J+8BC-{vqYrA+p53RFlFZg5L+JlXjJ*{MV+v$51To%pCK<klUj<VA9Xd|!B$s&hoHh_-9IhO}kD0dqmek*AWKh!`%dQf<m%D{11IKkq^3JwD=CXlDBWfHpD_@RlUm+a-Qad~kx$q>~zMO*^k(WfMub(~`u^uCo>E>xbG3mE9%j5%4@XCzR2qb~h5mQB@vQ{jP@|CAzdEgfSeC>XX%j&x8ZJ6?d5F>{C6`Q~^5>#Sb`(dkAvO9!`;YN2RK(ouxMZ#}Eli=+Q%{!9+_3fc!9=5|w|Thq2W?ih&z-^kafhv4Tr&$raW|!XN}l9B?&<xr4Kar6+eS{jgMs6)>xn<q%H&m#Cr>^ME(>5gpX1<){KC*wWVo1bC42LV4)nX|s%j7j<hUvzkdBVuth1)_*R>W-%n%O3O#psV^1CUDHvQ_UT1Ig5`03bKpTu3PL{+@j@*F4U9Tue1oJzFYS=Ev9>UX*wh_eMPknGp{t1>L|5~EuQ%o5JU|a+Jv_bwZDKHV+k01n046g<+uztx<+75H^zJ89*&HZGjRN<&6NB51qDX+p+&B}O7L<&%YqZ4^=e4YZs<My|4JIgQ3Hkr@GtPvB$MdehW!C&-dxm>Rq%3QU6$qJ|``N{|QLNFQ1W8d^fUtkh-uwac(MC_G9vD7*ijGw_)R{8WhvPC>f{XI7R2L5=Wa^b$F?UW*Jiyp4T+p$wI#S58deZ?fDS4Gc2S6N=ss_qI@ONv7bitlg*Oo{x168v|7M(Jvqm_nEz-S}`cdNZcl?Ls4-Oue4Ub&{R|6FU%xI`p^Vnh61!h-6+MD(9(24wOektri@m`d^;?d!}NDKI<*O$x!lEd&9JX;iO-ma_I1TGCnC%5MeOQ5&OsK>md;1-kh+m<GmIZ4nrHJkqoLzayj7YoCYpQJ_7cJAFiLq&HLBM|sx1XVdGFfR53LAfGj1IP!O%VS4vkGkDLTLNC{HiS{|7Vb!W4NAW8WIVIEAOPcwxk|C~Su@#Ssr4nx4_RSGz_L>yf&E#&}&x*QOfiZ|{sqli$EjKU^5cm6iw`;@?WJT|b)^4ldSXGS+9j5U$sjhyoQv0N{_*<cyK{*t71A!q)4#=Sve3%xKm<kR^>N6R~D4D_3|F}osdd?U`G-B12eqomr(NdR6&T1*euN$+-lV*~BKs)m06{VP-Qb7f}is`T{vVm{{+ZKB57e;C@J^BDeo~@3SSTaLLMk7)_wLDPB|5wwHR{tRCU@1iJdUuW1fMe013W1x}CCa&d1Yd@ClBJhvavQ9WYjOz6S7EJ?6~cq9izH|UgIl!s9=m6M_es_GlM?v5qUIg}ja-lio`LhySS}&qkznJ8p~gMg(1Tzot6WiY(5g0IXmT=v^lFzalhC3~#jLu8w?kwssx}K~AVe@cw!y^CgeLW@4AQ{IVmbIZ_veF%01{?}1zqH30@{y+8%f}hIBhV@FvFbE!(I+Y{}E&S?PRKT#7*&=8als43@Ux?ZNuHx2Kw$=SBb=80GPITphfj6DwkIF<_d0^2nh~oeGD^f2<E-E0hs}$0S=uNDJ(U<k{gcXX`?|$;G-P~2Xat{JC!+a^X8P1K4?Iok7w|uVQGe5hX-VBCF{@!6Cl(js$+8Z?4Bog|BxGS@5uQ8m8nf8VoNDG0Ifwtc*{Babm&b8JLHZ67B@JGlpV?@q(xqaA9^TAq*4jRNha#)x3k_lwV0{&w$(;?V)Jn&whucDcz^j5l^69Wr;OkJ*n+ssfBg-1F5}->|DTk4<TT2ercNhi>f}hBMo33XhmZhAfO}M2CCff1Sw#UPh)`G}&jD)_@x?m%zmm$%hl*Uw%Jsq5CnqATF#jJ@iSf&SAJln~NPMIOEi$}7F}R*pKbk3W&DRj16?CSkRAOm;b$La<)3r#yS$n<S{;wER|AmxK8;kZA&(1pQeB8qI$NMD=pt)aJqE`5MF%!pAg`LfvtXG^a+*@a`!AV3nfeUvoX3)^qOq5cGhXp(|t}7i#0v;f3fch^%I!JLtNCF8woVWDC8*CRHYM>~U=>mh$2$m?rj*5S@7cLwI*Kt#(nLm<6Ide<_s%mg(#Jj<5xnM?s!sG#0jT9EpjTtgf;lXNL8F&zu$Wp%<9_ZhaU+LA(_#S`mt3Icke$}@3IX>gcDk-J)>-UUL+Q=Cn#Ruz4Wz>y1Gx*B5GU#_kqo4WrAiwFGx1|LOy_0i-tB3p7l|@WS?M8+}qu%-WN<44Z2&Kj)rN7Je3`!+NVfa<WutPuJZT;-+Q-!w5(9SGhy0uW2FJl$ozGos+=23)4TnQ_*B&V{_s_$7`sT*54*C}QhbCeuADWx-0Ggrp%ONmAfD^VbGBuFUiyn^p1vjRO4rc_U@C`&|C`8|uRta`r8gaaZ^1jR&SDA1Ell&CFouS>MGVxD5A=h#8`TM^=%eh#O*zQ@U#WR39Q>C&Y3i|)pA*p0`|<0d1mq6DWxP0}lUId=vxCOJcS<rzhaMg3nB2q?#)-n=rQiEq3lZdBVPy7^>>4oNB|C3lmlePnw1VywFBe2h3PO%|fPXQMel=xOc6iYaCdoGW4S7~?-+8W`EYj!RzpP}cXawRH&L5+K^v6bBZ9P@6Z{g0jpQQi$*|T+kYnZvOO6r(^H*uB|l<tzFbs#$2SlDjExwK_0VTvVMJxOJRk@T7Ob`bYJvTQfL~KKwVA%KxT`S|6M>?LYpsfN{nn}mPRodbV3UqWb6>Es&xAQ<?_jUiM8F#jHw`UqXa=92La&-37JADq>>NW$3d`1_i8B`v+SNfDzR1!OFd9kZ84e(fKhe?10cl5sZ48Gi4@z1V-csj3hMT{@6+qGEnL*O<HiyHsuSO@9;pZfBuLpwhkHlH+@`u~VX>*#rb)03gc=eyBOBTtK0MiwCK3rw&gQ?rHTTv+In){m9aylyA_Ni^-8@|8nhEVdxEA_PjeL|r-W()RUeO{2*MfyTEgU$sFiqLDJpKEK5tF}uPD9pO8qV_4NI>l_PRDRpfras<8(J6>gFE^qMV)9RT2qb#7R-t|;YGw0;VAekrSbZoA8nm6+RZz`+0?I(C-!i@JvP?&fzn9dV<)w4+unaCn#y`#q+VK1>D&32zU^SR=bTqEmPIB$cmp?MZ$`b4$_rMPeO=GHvT%muWFFqpn=WU`^qMpC%COLW%14X3ydPYxovBokey@)OEX)dccyw@pWDqztnn5`ImPn+L*~+34Rf!TF&Xp_!Dv)|ioR`lp^6~^;Ft6k&M?mY<QW!B_)rDb{kbFdwvi+hs<{oj*2<J1x`B8KDY^<uP($ojKty@(y1ct<$RANxsvFxuOhI!YAf_a%sn2%KG#S`Ud<gs;DA#j78h~is`@l3X_OeSkW*o`p{W>qPanVFBc<Y*LS9&y?}7wPog-&)_S^RLItuV*a<0palh;_$T6VoKxJ`d7w598e$DU^cZ$v!WB{HaB9`r^Rn-`z~VN!6d)AFqP8(&gXPG?<v>3IQAcQI+LVxIfqFre@ZDG9if~Ko)p^pkn{f|(!q;O6ZWW0KO&hvO72vNsN^LEqGXg7B}TQ?1B}L|q@=uQs!}+t;Lynrb~<?~y>~8cX^16P_EPC=DZXG8KF}f-1ftS^Vp?7)y^3G5RXQ=)>rlpoGN!ZH6ZU`a<;%+*f}NHr%%hhOt&x|!(jmcUy?vlU%ZsPwx5sF63kMjqh&BF&#DX_@$=W-%yC$0!tQ7frB@HMNqd)){8jlFX(SR@(4X245=m&q;pxc-t3)xi@UMR{U!kwUN#C9Z48Rf*-ydoBDBl(3IB~?jQC5BxLto|pREln${`rEoe$r2OPAG&n~kk*t-@$V5<lPB*gu~xYPrqiB2<%Q2q3QIu0YXX3YTrAk&07jKrr<@<Fhlt+M?g^SO5Cc0OlSZ`t|Awa&^1}J=@7A?{aSF1FZ8=}!UH?vSAr0y}y`S?g46P4U^viK1rbWleKu{nt@VM*mfYIHPnIQO8NHuqkPI7os;z~&}&TxGc>qk_Q@*$S8FxxKJ5Ly@?MLR>8I}31sx&yH~-|+lkQ$+e*{2aUvxu2MgR0OJIN=!mxv;wk~6aBX)RLylB0kep4z{+%0|GI;G?H*?BBrt^h2Gic%2PT-iW&-3%uC1)7oNbn-;on(B$s&&4dCvk{%Ly^u63}{n1-w3DB`zj2aeh~ZPDy29l)WY(02?MHE2a{VaTEQj4U3w1cef4Aau)KETmcrs=^~;=?8SkU?D8N2v{AIjwfAav|FUUPG*bGPxQl_@=`K&djuD3Eh|Nh@?ZG0vHSke^SfyEt5#u+7smAmx^Iv2B1tYpRbbSe#`G7G?mqzQNK3#{ir{>k9MqDztuJcs#f-nY)u`BWFWUL||(vY;`3;^){4d%y~Fsw#Y+xp5G!~xR=vw!eh*g8#jqrT}KAgLGpQa~dibw=2A^@L3JP_9O9)}x+d^E8!aE<1JU9r6D378b1fbtISoF!zr4n|e)ho1LXi@^^+Y&-F?=5Z$M4ikTne=My2kZBJi{ChZdeQ<Due)OQQZ^6hPnBGN;eIUW+EywhO6N57M7fTA)}l;zlbhKa+?5qDJksErB8wJOc$-$GxsAytmQY6p8I3u#RXM@V_3G+Y}aV^DQ-^_vdN;Y}&gT&F<Ztbya)7$5|zb@EOd_=@<Ra;n-j2YbC}E`Bapeq$b$AsC%g`#cUKYyoeUtC={PJaI?yUn$7l3WZ~Ku2ihT{McmlWD|xS`*!QoLD6CoS+uz`O8kc$C+-QNN!!?LKo~l8juPXz@E^1TF?wPEx}A`fjF@x~V={H}Fb<4ca)eadem0|~Y?diA7+E`+ABN4B269>$)X9%y7{t<SXT0J=;1=sMOPo_(=x5_b2SCId&srY>cgDqyY{H$P+5SWe*oK2Uh-su&?6c<ch1%9!W(vhYH)=ab4W8BPL;Aosik6>t6%a)%*W&hmDI#`H_j`h-2Il8(QXNj-bmEpI7FgEA6a|wwqd>PtUzH67-HJ_Z4Ml%;<pJk73=iV`4APX5>xxkru2G)tx~T?kZAw}|ApjoVPATRM=5#=a02-=7GAUL~*TmQBR-^?y>51fWh#|P+%TcQ)^F3Coi`}T5CA3!RRVBv#-zpMno!Fy~mUiIp)GJgH;<PSEo}l|={+nOK+L#y(2!myToH)zPUa+pkhy9|_O`zy?F_NZ^L96S)Qi`PjtIB}D-c!L0G+Y<inv_<(>`QEDVY_<>v@8ezRde2?(&Y{7;1MxeXuiDANnZVKS&7`rgXu#k65Y&}{kkeDjlq)q_$8WR2lyrIrp0H@Fb?k|02%(Tqkv~F2%Sr?`+)07kWEV9X?e5Tdc5I%q$N$@f?IQ6@krbMxDoQbGG^=9Nr|MPFM{0h49Mjs<#%f}Uw14z9Qk(`5V?M5f)7t0@D)xl{fBS=0E!vDQ~kdjlhLthFl&CKUnN_r1^XbSEe9h%_LYfIZCs{Ep8R|0f@=d8m)Dl9p@qiv7KEZeMusb5$h5*zqu_m&tE^Rv3KVGXQ$jW@RC_|_NZ(*cqCv=(MOQh<I+g)lp2V<a-AYNCvSPFINEJMo)THc}XHvW^^{QIfcu+-iQLcn^gB3OIu6d-I+YE|%rc$+1X)tmtD$GX804zU&bX;`PZo>0ItBJX}vdpBaklEkM&i2`mFcst(zPO;fgtlu@u-X{=910hRL1*I_pB!SN0nCjtTW#;B&DoOyGj8mQ4W>Z)?izMW?x`!5%fk+9o&}DkT%Enhg=|v5-$L}DAXK}%Ezv(E-7&CwM1T|l8cVm|YM_+>%j2^TXjO;IYN+e_yqBn;J1|MJe<9@u46Jnmcu?w$O8@sQxvQy&j0FDoB*dt|=R*nvA1?*;ei66;V5$%rA8^r&%)XJ<-``JSfLdV66#F}_?E2ncBDn!wqSnk^UrQejUxi%X$(pX{ukZE5l}nM82|;J66cbT5s|FNTwL>`jhXCE4PXZc-sZ7GdfZWxSN@Ehdi2f1QF$H6MD4%q>xivv8KIJlgM}yOQKoL_zfo#q?3NZQ>9Y1D~aq(LE>J|;~YvvSx%ka;vSXFIJVyy1x^2a1$m7**(CT=S-=e>^lx89)vQUkpjT)FIEHW^Y<49x47ZCU73MvxFBMfRLV8UO}KDgfO9dsw?3AmaTLr2;B<>!N_F4?#f@3M^ovm&t9g1@W-q8$>9t?)&6jZm8_1zf7%cJVHeS@q9gpb~018G-c9b6DyZE(nN)V^)&6s3!v>;W?~~?L!q>x0-v?P{IC+9JVu_b8Ed85arzd~H0_T~bziS#+!jqM;N8uUxJQO4)G#M(m|IGev$~K=7g<471f8HTSz@U<fPr@VjQiY64?>)HoT#C`aJj0cH!h6i_@||Y^s<re8+sb*Grb57MPKchdWJ?;<b*WT52-(yr``#UL!K`Xj;9jlBOl}oDIq5=*#{Z%@N+h7@m}}DCk#)vRtJ{>s%P;k<<!9KRXk)?-;zx9$uPm+lWtd|dUJ~8VzaW${;1P_wSjD#gY6y*T}M3)TSME#ZLw&Q?TKB5r-CbE=%NT|I-hkNW!|klwfaZ}xswtk2GS<C+{?hSZ1jFs214#Li})a9-|N>FKHC67uI+%LqJKcM$GR{+oSV>hnX4TH{W&gPszw<E=={n25Ip_e7DQ`LWVIyu=(SXxU4MicXo5p#p0GGqD3K3n<u`KB`@4Y_zE+WgJ{Ljv1cW}{@xzG`D^vhiB32`Vs{-g#A9)V<g%ylHc!jOsU*S7|GiEkta<M)NN=i5A`g!7=J9`JcU1`3RI_@uZ9dvDY$g<6lLG!*N;?~N>ka^t)StwG%<40rxl<JCL2Nvvzw%`1@hE<qv^BL(6zuk_5HkZh^U(#x0zW%5=Tl^45+Zqm{yc&mBzpWO6=sPi^hD{Z@K*FLb1UW}}fs`lKoTbh#gF!`iF?EO0nTb`T3Qf$b!Z_xz9^ovND`f?(_oBuaQ*Z;jsJU&VXdnjJ=zi*F`h2j9)H`z!uc-RQIMD;pVu`6gzzOx})f?dsDSiGW<QchYX0))pLx!tn&jZ_lvU9-3x#Rz<;5N!?DwJS@5Yk$Qv5VuqCax9-n@0g|Ar6hxvc}P=;r0W8_xcj$Tn8b7k|N~(wXym$c4Re2W4fn=APq30gePeRMRFP0r!cA8ULOZ=m5Aq~D{WDjaHXy6U}=%6P8kraQQAYa*(QQ~{TuklKyI)bBF$FpEi$t(&?qO3o2zu$PQmYZ63iwReE`YXYUCuX!-yJC1n^B!VI3aEvE-=R=6xmHdpvp*@Id&)5LW-b=!G>?>vI@hh=lNWFk56`FXTG^@Hy|`K@KuA{@l?Ln>?A+-sXksvgJS3XbzM^X^ynib#s^O$(eyASNuPcK<l_8P`aK>R@bH?0am?HPRF}@Op9fJMgV%@H#RE<n4k(PlKQ*<l9YjwsKn$;mfk;N<L_z=&cE}FbjqDb++qJGL31xj+sWEP_8JOcf<|?+O-NHC(kN&;-RjelWm_ZY#I9g_DzXIme@Nxi9vWHsvthRnx0{<Uv;pL^uSCD;1$gk#++*6DATvcP-gR7taq=J~ZVCZppeKhtd}Y70*p@SSb<%gUJbQgSyM9z|g)H7Ro*vrh4Xorz>XMb+NBA=OsXq8`o+b20pV5K%<_D?vT)K3JEtGC&jBmmA8629O*aNE5p0hSx)5wmFv1Xo-V)XSvnp(w)`QoDj9}l%#A)ZgZj2H{q11q+%svSz(X$OIsFQ-Qkb4pbnfWOHj{jNfD5P*aUxSdQo9f}kH8e3k%f_A^A+3e^L(-#N2*quQjj#nAve>E(}yYWVk(#i`L7kbRPcbEBo!Z>pv#Famv?l2t1!cCsZ#()A~%{RS0tXsJ1c7rL?9(<Ko7T^`ZxmDsOp4T!cEIw4HLT5Dem2EJ)&)5;KBK4-#ieu79ouaEp+8THiL61eEKNs>3rj^K5#jQu<7ZmK}&q8oqhDGax=gq^fK?toD=zrUd0qhC2e`=*g&^+Z>es7X55j7cqHBD$uQ_AJw#Qsb`XoBXP9Spa<2mETRNR{=FPo|mmR)`K8{+Yyh$9!B3LeBkySd-EBOtfWqPOwvrEb&g|9R0fJ8gP_j(|F975=^LFgS(&s5t%_NC+Usdk#gR>k=^27rC!AK#!IV-$nvgd!m+Zm9+1Ot5TH5?BUfMPqb>LIL0u>}b+Sr_P?qLXLcrrF*`-WV-i{OutSL426)a=$u|@xVK{~L`E)}yT@B&T7y<Xbq^xTQ<aLzmcMu<Cno*VxZUaXZv-_{?^CEWv0fLcD`W8C*-<T+~_)dGMHmK*W|?o6Wn83JaMp!TVOGP01xlZ78eYtwmOrgr20D;y&%sVRUAsV8X0eQwHisn2%W@0{*jzk>A_naqLj*YR}^*YT+0>gzXUQ1jESSoH{BM+k}twZ(0Go^NlwTrs4&oX&n*M2r2RyzDryu}T?10!q)J9YQgHUnE5i3oCS~JK`ketI*pDWzMZNEX?Xd&-w{r;<l{`;6zY3iUZWRHbADM6(QSYV#R(*zjd`jzw+84Y!hW^kO8rS(e;0TIjMmo{AheZrl8vH4BDM3Vd1t>jI2ZU5et1hqkKL6QL{9sx&qTz(Y8nnWR7BB?ZFgB6Hi?E4vpg9IW&9rl5lGnhJhk@x`1QhIPby%4izG@Y&3g^!>L-aA{dHetz_t39Sez3qSEXEULAqXy}~4m5ZT|v(MiyGsn|^?{Paw{4U3a9+EEf&eRZR-S;*%ye~6O6)jJo3bsLB`g&SRCXwl8|(Pk$Hwh*k!nZzDlD$cj!kBH~bClgiwX7|(o;B-amyxuw!eJB1zLt|7xp+a<hTo<8IJl^rhg(IBjZqJ&%_B*CDy_bQWUU_-Jv+{I8KMG4UPxv27P!TxOI(TbhPl>G1+=*ydM6D>iPMPlx&>GZqv)iUX^XA!50L4N)eA2Po0B*}{RXttqyKW9LtbYm*Vw>5>)?(jrkW*APScUf~4to*K<lda3it&sj1f&K{rbZS;1l*dBx>{QiH^80To|ROM^NC@`9I{1`rF4~@qCKe)2<d7tLbZ;?-H?x^s-UOV0~B|&qbBxAWLZYb&oM;fmR^@AscKyknP!2clXdqn3%e-wN~ye<Nxpwzz<vdZC*ig@Ej&&@yn);F2|$|zBGfZ*QJZDN$Yzq832F&Kcl-7x-Br!GAKuj{La3hp#@+ENGzS1|V<yft#8J@g@DdMT*yZNfrSFqgRD97WR!&L|vlR-+c|+Vl#TCE4hgbh~m$F(sqxsaY?Lj?Q$;h3<L>MR0;pyD9kAXr>VYVH25)_K|19U`dDxW`2z7{3D3nYkBmf_QC99}7IG>n$k;qDiuQ3$Gs1ck)VK{~52a!7AQZ?w6@By1Kym_6a5Va|>A1Vh;+Ef!3=?+l#ge^+L{o4fw*CpW}_Gk&NZAp7KePsEc0{pWPrCG@RN+(04KdVSMyNU_4*2g=IgLS9GXsn*1zxr#P2UHIXaF|z+j*c%&${1kU2BL#lZ#{j=~*o;TYixOs$Fa7o*1d{hC=G4jVSbs9Z#uqMs9B%U%H{~|$Zb#*iM9MId!+Ll>hK49E4zY1-;KS;nfp3Ab;SvD&$vooX3d-0ezW)P9L0Hh4c;Up0(`OP7x@kicb^#thqQKd-V<vuV_y-cw&xU4{?EK!IE)>NjlucxGoNG1z)jcFVY$1~~&)&@`u3{I~HHWSPA}QV5sfZ+NTudU(6bX2lc5hAe>7F%Ir;j#Y+Q+n^9MvF(Cv{9hij=ckaSc)KoV@OGZ14VOgb&(i;||<RLYu`x9tKl-7S%z(!GYvrM7Frto90=Fc_KV8jD<%DIdzUk)btgTI}T-{Zhks~79j@z&)27%s22BXcfCOCA??rh?EgFY8K|2>{n5D|Hvh-g81Ak=PzMSd@Fo>e4@0Ck%8&j<^GsKWY6_QvhxTr5K6*kTne*9O8g#?9k+M2Em}E9g>MXvsgLy*1jh_)Z<j!E<x78uo`ydF0UI*weI)bmjbR`axk^OLKt-&va33lCpjqtZZ@S51FqGFg9Z>w>Mwu@@cNpQAd8jT*MJrddl(?nEI{ub37G+_QYPa(6!cf-nWTKe(e4bhfOxHus>20Jr2t4g337C?nx;ipDnjzVx;6UBXIB54I<TOj0w*0sG!7SitTD-2P<F$8=JvG8JTU$=L%NNid)ywdT2Xp7kw{F`2rSjg`*dz!=4;@Sc6T+g9E0Jx?2DMhxobF0`Y@#_pbZ+xhRrN#giseX2jdi<wt#!wg2Mqs_O|1irAL7TaTi`e96vLSQn+ZEzA>e`v;F>5WSQB0}_of@+q8)zfr)P)TFP#8mPgt|xxv~6s?s{~=T01V_H-$t~I{^d<zK6=LqC#*Edt{lgedy^D<@6DxE)s@-vOI|nMaHh1M_R1yx8G6petIQzGg*lR$Hy#XTUVmjdH<kq`BbK%HaXn%lo{Fq@`lD=^RW4%s4+36t{ipIbk(KTOOhX}*sO7ln3rc1#jg1I^oGYy^&Y#3E?=M<N_evX^WCv;{HQ)_#UtTqQvBbLEGeNZ40amOAX?6fCQUbFVBVA>7q+Ev~Lx{0#!*de(QntCEDadJFjeDUbg~`mh9Pj%aSqfEDGO)6u5D~(hX+C9ZI~dQ|4vcEi6cPJIps+#Xr7e+f(q+6jPutkTL82PX&fOYy(bF%+J_g|=0Imu{DLqv1h-@7~8=_refTi=$nuc#;Eh9(3dmUTF_OOE>u5oQ=J_GdM<p<7g=fQr(qL{UCAWR6~&mF-;tK7r_GcPT1*a85VLkNo03CqHKaY@sZR1X1~F+n(=&2aeJPb8IPkqA+==$0QU&N`@$%l&Yd7|hRONAoXQ=v0FlUo0|t&p;P)cMEp-eTAZfWLU~zZm7AhwLBe%%m!H)4;*YlB*->p?+o8jUEkvzveF6b-e!*UG>(y$J{Dc<54Ym9&hRBJWQ32DD(9+1$y-#}9Od}&c11N!K3D|0I`;sZhATdHO;d@$liR|`HcKq)MomWOVI^WqiX8=$6;p+FTO7dfyHvtQ@a#j}ON=A~k71FkARmzde^#im6gAcPh~7M@QlxZ|EaY6nJ{6kVvsH^`Jz8BNcLd%qYjTf572I^F+abZ8qVxWVthCQ;GA~`Vd|~IUas6=X1uTSAT<9~Z1dR>}_E^89nV2LbK`YE~9@jnt{lDXF@@`zpzDPJOQT>*O@YMnva_MxhKZ1wKCOgenq_CeJlenYjaG3U0C0ypZ;wh*AlU<A>HAD~ff9XIfP0O*cWb_Ga#UW$Qx&ZCKhln3tzK0Q9EjxkqfF`7H(<OiVtGI!r&<N02R+Ow!r9we{AgNLQjoj&?Nq&cqEMxw2rt6R-xTucI;8)!OA+CnDY#RgdhHp<CV2Z|wOE+aJX#dAg<eY!)t6Sc-$W5)PvFG9^cajsx5yb>GQb4(cXN?y=(eQG5!NbcgExQ}Q4bfvGJjFrv(f7pk*;k?2mv!jD?M|+!%_@#3Gk5!bcRW>NNpMC4$eNkm^~M*sYRKtJP*y?7^kd_#uTB@66Shmudr@%9<3}MQPhwY|U^T9h-1Ay=7}%yoFyqGpe=;^$5J*_OJC6Xy`T}&~kjAUB)e6{_y@)pjb&<T$zl2%Acw(Dp;pHc2`$n~~<)mvhjoqLwc;Zky;8-n&$01wcnH4osbQSC{PYnvY`VT!8(__mO-!h?zqvTum^kj6VVC2`<$Bp}1Io5wkcnSLCgN|^J7Y-ofK=N!r@|kqI_GOsEW5~?6Ur~Clyw3M(&3vFIK7_=DrkI(~wXz__I3uvDeNqEl1dL89FuYg6JZ>h|M-fyWFo@N_90u1d?YT5&*Nb%vm_u-X9Ve9^)at*HEf`MWO+$zI_3p#gt4KjR(QzezkSMt#W*pUnY>h4XLHm-&bLb)TuWgaIkq#awhAB_+8y#kQZ^9}W0(godHaq!_Av>UcV#RzL6ZcFK+`LJn(R)HPE)gZS74(u{vIw3s62d~}yk-EwnxHyKUr(R1RI4SCgL-n%A%cSj8qD`wQ{eBCV~~KMt?qGV#mHOvsDA~9J}^OL&zrDQ=izhNL{-X1wDagQs;>yhN01siL5qiHQ?SccwrfC})?)g>JO1kpoIy$5{>CAKU6*B_La!2X&8nsTsIU*(=6_G#x9$;UZI;R{P85;#=BybMqsK7LfSdoI2N=}Fw=1&eDipkC^K^LF+QXf*pXDza8}f$S$&eAquVHWKC(lR0pWnLLB(LjZ!S(DKuciP#M#e0%-CZN~A!$G|JYg>_OPN7lUt}l3*hYzx93_`;ZZX7I)qRwU!7juO%SH11ig~Tfl}4NG(R@cpq^mId3Lqw~A&5l~5u75XT~{63rEnE9tGi_+UKU5eTnzd~J8@Roo7VOhz0~hk&4ucR5N6Sr3$h^#$KtHfRGRv>%*r)-`%n6bp<-Ep5RQMB`qj?@(gZj*<bF<4|G&$ecD2aZzQi1237nIcRf|M78~!$RE|!-YK<xV6=YRZgz81G^<1lTpX$^`Nz3*hy{?gQZ+rz*fUc{v#_m+5OxtR+jm$93sCbr+ZI%i?wlYTM?PA|l9d@h;G_VWAeitVWa4B?KRCS;?}%D_zR?n#eWX?iXXzs=X|=;U7}JuUknd#=GPx1qQ0v`Bo6{CePWTw~zb8LT7z(QnIDUM;gltW#WkQ#cUh-@;dbRoXf;(?7QH%*Q4^b5JK?F|x_7-M3NZ`eO}(R419Sdcd#hWCGSHOkJA<VQ1!%d)P#@ZEmK`%e2<d=w-Bth}2yf=qet|2+Ab`PcZ!X5qvDE*)A;Pkgy4Kjcru?1rWh7_iXhv$`vz*YI<9GmL@oS!45Sx3M`G&kkULKI6!3-73U01F}oe2TBIzJiPnCdSd%!^f8u+aXEt+;kK9J)0tPLwgGg&+g{ZWrVHzX?DqT4RyxLGy=fKuZvab6}i&OG`(5eAVX9za*-Y36U%-asdc+lp~M|z$hR50v;PAc1`oywmo=d^nJcKJy*i*BfPNyz@Syi!ZWW8a@`UfZJ<`SaGtlzt{`&^}FnRW`OjjeeGPBV+-$R9<$yLovu||L2>BTsa%?i=HL!tTf*SZ)F04fDWZm1-Gib#BvE@6vzxFObgfOzS3+*c>LO}@hH^6D3lfPoPuxz&rJjjky`NwID<lx5j3h5qtk3q-Ml^;7q4D8s9J!=m;Oe>B#&LzIwB>4d2H>;-m5SYkSrN32&J8i8Fp?ZM`RLbmnk2wwrAv{7siG@3V~ad%0j(B?=>!FnD^pq&9t+Kj)o8x8D^Rh%0%WNSiyA7Z)Xx6MJ@4p`Yp9X$>4_nl1fQi*G20S7_pPZ$t{YA#TJ1pkV6m^O)H!y%WXUIDwIXDPxvK9qKWC}T{*sP{LmXVt=W&<5lk}7nZ=2_G`o|8hOo-Bn<63$VMg^EREMUx_c2k0H9OM-)-dB&_T3S0CYFD&!!3sAMNLLS%qfi;$>DTJ%AqYQ9{(s#t$WirCwfu}u=r}z<~b$WI>F0|&VRIo(ea?z)a83lQBL!@*J)LeddXT92eAzPY%0~URa4u`wwhakG_0l8wT&O(WG2Srh2V2JM7@OeI+T&AW-@LAHxag=H&eOy52KkwWA5qNLXkf8mN}DSZz3)>W?;VgnKnS<BFlAHC$fBkQFb7<7PvvKx+x^;TUaCbB`ST|Nv4{tY|HC3hf^g{(R%WQmXkyhTwo`6`avjt4JPY&V8r%gh5bf~$)?Q_>x=W@A0>xDS3QhVNu99wb89HsXwxGnGipx$<Dhi&$ta>{_}J55Jm^%Um|BU__}Q(lx;6X-$tHl&x^45?RJy`ZqV2h;N(%L-1PZ&6V$Z9suz3tMW0nW?QCy(>j5x_N+#N+WTh0gaa$jqEN2><Z0G7LVN!j~JQYVtl9qHfH2WuCaEe>%`Q<&q)&Fd_SiE64dZmPS7Cg+>TyO!Y-?(d(v3wdDC(zOETHTBCbf~8r0ZgKLuI1+&D1eW_JQ--j<fGuv@<((KV^#@L=OjLg-+)<_Rt~>coyK-Uggmwv~rHTgJtqB8v9pc?_wbavOmz-=gn98K8Y$QPSc!&ovbF_tCp&UA-cE?(y6TF2w(1*|{`>6WmK8(ma`J=~C26HUy^jdvl2nfRo)mzewBrFa6EZF*7h<BlfQ;I7Urse~&iB^r_OH8`D4D~3`N;InI7X{BAJf)i5-cH*jYJl2Gm4nCX#WJqodS+}esw?73h8yxN1x+aiOu?A3a6H$xu<~8*na=!MXqNcYqDtlu9;JLIb`-;ihtlPxsQc%{>lOuQb1`VdxBzVhtc-AP?^&Xs@;1^<MLwjmMaY(`K*_z(qS8X0@+%d*tWT?8goB&&wDd<=x${^%>MgoRFNuE4Fkh`YRFe3phD%4;$?6`uOK67s)Gew>^i$cTir!h*do3rW^Pv?cNT0LxO%j@wce#4f;c-H36M~AT{x812NXOx*XE8?OaKL7F<xS`)>L8d7;;$;Gf1=}xJwYF1rqU|wHyKmlG!CHolT80%H7+loT}9>XKw+p|t_ec=RyFj|HMIh|M+U;?nZZT8jynLkBMP*7Z=wl}2R-|}ZM3@+1$8Vj&DMc7MVz94x9T8;nVxu$y#nVzK(=JWqE>0EGT3&}kVI`F@VBEJ8K9=~J?g=(zry!RNCl=uo{teKPR=KNGU4F$m}_lHpG*;+m8p~tOG~Pl%~=xWHH?e6@9~p-Pa|`nZtmn}n&sYZr(SoyL(h2!tQq%k1_COgj$h;F{iEcC_;F<FR9~~ewliO9LMNEpZU=|jEx3?I^NeHR0AQk=cRWTB@mX**^P8Jk8`?}dODERmm3dI#A5S$lSYg;Ah!;b^e)k0~B}^&FQSs49S@DBd9N4L`MWABAK`AEP+2(I4HdLzEE+{YPYO7c%l!YWIrf?{xS5jteceLs*BKn)%+1T^R=J(40snKVq(s%<x)pp1-L|oi0l{BH}xo$-C4l%E^!TGu!GiZL)<g;8PblfeRh*roBt=jYp-Z}K0cv;}T)HcQJlz^G>-%&JzC;t#D$+B_-TaErR)J=m8vdRLiO(=bN3$Xdi^{0+Wi!{lIj4CB9Bsk6t1S6iVUGg3@DSUmsi+wx31dR+=eNk5w3B8=^K`z$zTnQigBq@YE`VDBHA|{J{eN2z~mGaz=xO6x4lM)C*QzFY0r83)8&`@ZA<lo!pzy}YmjBWWxDJHT2zBp<&4>Vt<3q5!yA9tV3*x@t}w$Jle?C7$!+zF)V$pVHh0rX3RZNOnMeFjpFS?`o8(%v-hD1v;y(kX3x{|A`Thj@?g^DXmMDuf_Z)luC>lfizQ$5t>ta~?NE9~3BJWxt8-HMSr(r|13=@RJT7JGHY#;URaNyoD!>4&LWvpwv*(Z;TX*KKYDWKEIggLrq054(S3g(|n03&Sm$I-h3C=1kU>$7~tKWlyg!4av*w~Ub!31zo0Vzh)DFG4K1pvmzj82<u%F-^X=tX`cc<X<&N8Vf6K=5+RiDUv?3#^sq$NLvjQyMxZgp&L<`3kXfx2}E`6WXwgqnb`+^w)GUy#26-%BIF$cro<YC%c{En;`?yfWYO(Ij!ZD8CE$f9FE6nOg@joaxsUpXyUzTHo^g#94DrD7_^M4DimuFrj%Q!?;w$%iESQGLBrd_fRydJ?ZHq3|(4L82J$?_(Z|Ao&9jV2wo@<`>#*Z>Bm{u}Y1q|82EI=nDa|jU9Psn^PtoyfTWk6I0J0^NW3s4=538pozJYN=wCT5k(hTHmoFs8Y%<-u$=NANoUrgS+3{la5&i!4K9<&o@Zz6&ue)%bg}dx1CNhEbLde}*7W6+>u_2(9WwTB4u$Zq8LGl|xL=QAM95n)CT332E)^sFz|9ayOZwD9I6jvh%V6qdzJf?IUaJxa?G)<hf$CA3;>oquBz&!sjaBWJ9_gw9{P1Sxjedad6)l8|g;bG=37^eEUxxM`$7`u*E8qJvX0+zh*p5_fA(6Ao`7R$Os?c^-MegT#lxrW(u|}Rwls?(X{EtIzI%$qL8~qN@o$L3vs^l318eI)P%{XLB66{uI>PC-n$#xPibrFS<Nl*GC7c&BptUqg)nezmseIl+b!~1Uv1P8tbpI<)T9xbpg$bf(}#KgHSS!yHtAk=27hr7ciMUY8N)1Gn%lG4Fa5g(W{SZ&!i{0mc{>^|=I*1@4e#?leTtfHP)CxFjT9fUC20{pzEzrXS>eBK%Clc?g59w@A`Z^|euH^VEvnfA6TLdkYL4gdw;o*<d7%DP=aDR8A`)WqQ0ePh}ddU#yaC3dYp>2Mif3G%RCj&7&#W!O9wc=Tg96EwinxqAiytf+F+s<1kSV;g@IYv=conUVf8&JB=@PMi6PVy5f>Gn$F7p^Yd#?s{Bf$#YDirn$I;ZVadsx0HkDqcISY)I8fdortzC_8G-trT$8}BJe+nW%$hJAUJdAI-$5Pe>^HWRb~xo4DQp_<v8mu$~mA|&+X3nW=U<&e{W*Vi|QQ^Gtjz};-vjt0D0-2eEU$$Ocxpg12otwVhv!fs<|p0M(;A*1d_zj$3zE8;D5{YzhX14vPNc)V#%>$s68zkI$6K<B%+2efq0o?x~nNp=rT|(98VDLHkT|i?RK^hky`%|_J_uA6!fDpJ=gCMbv(|PVp$T-N~f2gCSC}N2A^dcu@lc3zlrxSLn6Dw5w&Fil#ezp`BpW>5|YVC7%UkIiADp~Ux?o>L)rKn%GNLOK<Kam@E`WS*33eV5O!(bX@p<xX7dg2;%W#>t5^aY9h^s-=MH1&0|1;iJS3eB4OCU6I>=k~3B_*+R2C^zH$^TVrl$lsGOO?SS7mqq`bU8fGv``t`|rdJ;6xDmQ(rER8<Rc&Kvs`9_A?pFR`1uKyo2Bmr=_<7xY%9i73+2%IIhXgKiP*eb3Ge5jN@UHII1RgmBZ(1BVD??EdzIPuJV~8P(@73A964P?{-6^E>l_JQ{70?iUxaFN&f@Y*p+uRRn23)qUDpSM9@o)E|VfPrT2!UxZAlFx4Wc+_W8$s5t$8$!^LW>PQ9<90U7k4F#|nj1*GbzLm*ffVMVK{&j$?UDAO!|d8Ui^59B(}l#`l}pHgZ%IkSfWq80TwZQUyw=}ac`Q{K)D#5&~#j=W<GN&mX$7#|6s_EfJ6R+iPbUtEeYRZ=(sb5u+`+K#KM3A>~K3ytNm;k|YDotskl1-vHC{wsFs_9v4jx%5NJ`PNlDh$9uZCkM+^0q@D=n)vwzUz0XgWb<OZO$z{Wu<%<k2W!85qBKezldv~Q3((4i>c5w>CHya-^#d{xs0?kwZ0So8s?`#8lm^P_I!{mhH-Nh9_mi%E5CvoyB?%U*U@}*QQ<M;JJDmu2c7+)2ka+^5B|R`yG3rsKs^fytY7!4$?<l`~+<g;Ne(->dBUEpQnq;8LL{giZWHme<TRm@4Qn_ZS!(gf!$W9tKRR+kRhOU5Vu7{9~8B{gmeb;0YZkCT(BksKVFi~wy@tay3KF2i1HujKu7$Ub;68J>CcwpFhUo7_W?2@g7x-6K&(=3!ZOK9S}J+N=Pz{PHouJoZ^gqz9uC|nvPg_EXUgAvWd0SVLeq_eX9BR4YR+hvSC2%tL^?8mvI<XdLj`=)xf(U)n#=-p?a4jbnWmoZiIrl&NqxL%e4vKSHUP1Jjx<WqDU#sS;LsG%~^Viq$b>PiC8){!Wg%Ct(r*98Xe+=+`j`1;z%4L}p(;?GB#HyYao4?}Te`D)UXyKiI~zkuzKVMDBv>O$lpYeSDFGx*k-zGwyjVD0wO!JzL1?m3fTNtZT(a*%@sc6(|3`K2r{JUB9BD;mT>`Fw!<PGVs<l0Z`e@K1r<8U&+tK!2|pNp9z$xQ)*hD5Ri#h>G<JLjMIs21N51!?(wNYvHR0=@2;|fK?HW-B(b(r+cZV9lS0&w^M8Z=JwXmb_OL5I)VG9MimApjy@>aJQ|mRZLNFjBd&rA{{A|DjvJuhV-&Z+of@E~`nyU^;_x9jr&PTJVvXRl5D@sc9BEd^gOVxi&o=NSf*n+|bwT7KxAUSGN@evCdtot=q21>o29I$WXMN{ppsHge*eh73BQL$rwxs9b-V?&r4}PI}oRS6ucEVGnP%3deybv9Wc@>Xl-umN^B1{9>AvDdu&5XC&v<P}`jdY@{?mbn|RPs3}#C`%@b;+kg+h!O>{++IX^|)u7bQO~v-7XhlAnPs&{s@1ktZ!xJCbvk>&DY1bu^#2S)b1`x8<C70I;Qn3J`Zcz9<{e@nKd9)iv=Z4*IJ7)*lB}It(AkGOA`8YB$|5LwdL9-(O>J|2ry#7L7kY#Czjs&)Zj@%b(sleXQD65a0d&pk%d-*=)8K-IiYC>pk9Q(`P4I8d)!Y2c(IpeYi`NY{Ao<e6-h{R_jrh{eZ<#2Hd-@&Uf4*%XmgMq2U3ZC#^6@0S^PdzuKtNh%L>@5_Cddo5>lu)O*&y=A&5IBs3ts-)n+Fi44-uIMu{1ZC)%R<W)GK_45)JsRBXxQclOWEX=irE(}l1O*;$(brKWkB!F9EYF8DpXnNYeGS;kfyd|Dbho&gj0ohiSn_MJq0-X$xqg3W<dOe#@hY+v%yWTHx*dmpYPd3q?p*O5`LjamlPE~aCkG3ib%God;driP2NQ)e%qVr8^rdzR+&cebpucgY?9Q)Na$8d0SSpIhHS$DOZ*lFDh>FJ^1hQW?C|`;&${0t{S`jiD2BCaV~5a?TU_s;<_lG?#vp0uYQ*(d|;pFip7Rn}w1JS0?ns8vK~a|Lr@-{cJz-@=GgMO-`*VALC^YJ?;&}oA`x*E@^~#WuI2QO6t7y-X(>YJ|u;{_)Qds9Ib2%1bhmBkiF4?Z?y#ueL(fd-mj(7+9k?3gMHYPBy~#CCMt3At7Jt%pZx(M#97fWVpV9P_?PFRI;se2rrl95Q08+^sx;kAT?Yb6doIZ8{L_B1!k!f~pOEcd|I;vecvu<9UEjI>e^J)i!|PH7Ejm@-vW5UhjjCb?g}sDNkr`gXmnW)9`}&6>J7xpQ!7^u5B5wadE_SSL!+y-d!Nwu8Z{bsXl^`o$L{ppcJ0kf%WOw;cgF6ZFnW^!bmNYj|43+Ynq+#RwjU4H>Am{RK9PJb;YfA`Wfl>l`&yDs*^znzrd{ly&G_uG0P6xmX0P?YSl`fJoXb2!ykdco()gw@r!(fIhviT4At6l@>o#q5f)P`8uWrD}hcY>rv#7=FzvR-%y%mm!Zmu_}O@A^g?Q(bI~wWrae$TdwEH+?8ab+?#uHh=fQ_eW1)%}J?y8Du_E&2Ikz(v2zi^Mzs=R=L5<VS8;Ro1V}MDgD*XtzT6Dy_ce5zy~>7BC)Ke)rrHA*<mb454)3tfBf)&MeNl#7TE-78zkd;pz6V(<QbMD#N-34ai4N+{VtlFhUI8FF$o4Hc7qc)pe{66;_F$DGR>z$=;Gz6V`*^xTwL@EUU5+Kn+rq@6I<5$I`7uCY#xIqIgGS;XjPNw+y@gT=R-kNe25&kWuf#PNRw362BLt{LZp=UNwwelD}j3Z7CfIEWYJY8_3bOl*+k@u=g@3mZj!n2eG>tZD{*lG&QFHi3<?ERnxs`*D)+Vk>cH7!DVXAp%zz*t{4z<sDT!Uplo(S7Ix%jF?Foe<U`18EK{Pt`CRAj_q!wcso>D|`VjiID6Px990AEOqNjvftFL!zRz_>x1+BMeZJ*AvSWBu}5NN^#ks?MPP|B>e_`j>Djb$cFa#w`JXOOjs}TXnE#Qiqs>q?(zJIKD$My&@7Sz5teDoV%=_*-*8hq6Z)-j@BZ5@D~luv+`qE409IF+}1V!<mqKjK(2Yx!?~<&@D4pn#KT|iNU@$1!{yMzRCVw)v$4iP+(Hbv6amwqD@><uP*EIO352S4D{#{VR^#H%;AAW{&KpxE0v6sJ02vhE+KdY&0koHS8e6VD93wJ}z6H}Eht5dhx8?9T<Tu8_{2!#$0F?WdP3?}pCB;Z6dAC+`M=}D=MvA=k<|uUzHe`2>1J|WdT<>lirx}wzRA;vx2E*!U`^yn&#0Qsl?I)XFhc_m2_E9wdE7KyWQYYiL9hE}!cy-~6d%A|)A_$F~XDR7X6l9iBDYeIV_ve}pQODuexN4Is5FZ;C)LpkSJ2U0~b0*2kfS$>uEAg;0!3v_d6A1`cw)qIJ;N1717Z_%dQ+?8Kn9VXmWQXN4l)(aNvqJ6o(CW=+r;P)+3PsTy+EV^WW@({+qT4h*(kCbUCOGt(#rT?Bu9CJXr3~g$7V+BC+K4hrp{6a=R``m3Je9}6IB(Wy3tgr8*T>FUPCt<+o%FO+B48;$1FH~<KO1?A(POXD)HJ#~fN3szy|iVvi=iS^D@L8H33j}yNumGxz29K@GfBR#W8Qz(oVWRWWBA8L!C;Urh)?{qI7lg2245xfuC1S#0nPn#FqUCSpr`(7HUQ#&C%dQ3jeheF!)kd14>mx8-NF9mmN~pZG!kj=Z4&oqrFrb{*`}R1fR=!tUn1c9WcJiE9thasMz0C4on$v&?#E?jl-cCW0Xnkm9@!Yv(OVSb_!AAR)Ncc^y?~lNOM$M;JV#P2tjFAnr&9iTXXQjfEni2e_S#{*yd%#s<;$Vl;dLt%inBo=W`m>1(tPIqtD&I=*MjN%{>7VK0=nOi@gqa1!Fx3KU7`mL>QOLHdiHG$eKgH}LBhBN)oi^IURd@^%<zEB%HvNMOKpmsUzgj9Z^xOHe4YE(?|$7n>bJe%%RMZ?ShPowK>7AU_k!gD-3fL~P=zKALvzhE<P9e?X{@zVyWCy~efO?<#-)?zsrIgZ*b#M}*uQwFowPsTz;$zGld=BAXc_ZZ^tmOfP>MC-$NU>GOop^IZ=R>2t>U^~&+9PF^<p}u+Y)8EToDL^HOUt`IxY(?$fuVn*fM5o#4dqiy;9W!P#|W%;5}!!jzaS98CgxJk3&2QBEvdNm6E)0DM4tkOMzL|=yEGGgG0FAH@I~*Ep@yxRi9fWd-FC$-V|CF=wyR{H2aL6!k9h3A=|sMw9oVA{4s;6K7P}(;9xnX+|#5h&i0K8AY9;LXfJoyz3n=Mf!3|a@7J^Yk=%z}*)9G1wA%XO*|fIL+^Cyx3C2ljIAX#+a}g7h5g4NL?F(0bTSZwNhI>=@{Z^cKZ^>D+`xin=E6og6<iN5>E$t(g5c>=74Uuz#&Vk1kMI>AS@+F2-{mjeh5g7%DYOBxmoVHvaKI1%88DJZ+*dny33RJS)N#Djr+<{u63ff=;A<7_Vlga!l4e!UA7Czc1qyFhtx5z@sznI#vfwd}`KOmNu8uVdX5lTwfd1F!A(_CGvLQN}8lV4{zl3_FU!CHoQoj$aWt1x~qIG8+<hS?Z7cCh}Zl-Rrdqai!-nU$7mWsl#PNMm74iH5EFc15uZ#MR^7if*wi_MBYlzkvDs8*Wj3hAF92=`$93E1f?fK^+09JcT8Spn+H$M_Nhkf6rynMDXeIw-CmCV&+ef4T8|ZxAs9_LeoMQbkk1O(}NQ$gAaRzX1RMDD#5+OA!D}CR5R1vkAzXb;66K8MYFkJp>AC;(a*zhu%NdcJDqF@EHpK%3bqR;b2(kGlkiK6$d8fY<gnMkg(dSSs8(Cg+OWOlwexG+%QVlkfeeu29V{=e^H~zeT*pu<(I^LdsDR{(hwKcE;?yiIqo!Fjj#BW`O=(^$<vls7Ny=-PEjgRoF_DQDlEjt_tnO3=qZc9vheleBa+^CH3dKjM_$_yaiUWc8HwAj`p8Rzo@`FQmj}XT=f#RL%r0C8hT&mqWS0^k>Yev%*3_8>I13#kA*Gk4{2QH;8`Yh+kv&Mx-?IuGKCrk=s&?LpCx8P?zTaN!8u-R5<5P3}X<J%{??!f5pBMv0>LJ8-K?veNCQ=rbyMgsWZ1Xs#<7}PaW{FI6|ou4{o&0Dgm63xw$mq7NsjRDla6cIK+CWq<<;-fS8C}0~oP(MjEb~xOq6pvv|;-b}(k)q66`sbK7y*>5ecth%nqd)G9KX{qX>k}aUH|FtwCv|-e-zCX+>N++-(hO=ZDg@V+3vi;kQt)Bbl^g(j5X3B{9f>3ZyvwUyAK$5b)Etor2#M@}GUb&BoSGRpl{X~$Cc)YKI=_1%1<Vhi<V8S2xREb^qu}`)&IwNk87i~J@qc`vsbQ6DwsA5T^aP6${7!5_gEn@tKNo#c<t0ycM9R80ZxRo)E4jZl{B0DLN-#pBGc4Q)H!3c}sX=Bf&_uvgGg}+0K_I%vV3!y(9WYFqM*rmVuBO0vn%#B<g=BUyrNrh?h^E&uiS%1rg?nTxmzgz0&pPIwJ34``V<ruC_bEacpB;q7wDYa;u+7o$OO#9b;E1tXWcZh}7SDGr3E+-~x76|Ny$)2Ze0uq%RS2?E*{?t0!aEoX`$MD>X-n!vCOA4)agkxVI-!+j>ZeC&Vyj0igRn5VXKJ{a70|m>*~ex!44MVXhzC>{?EIY)n!TarCQf>l8*i?2BR2N(0Myl<Zqsf}3uoC2^*G7u+t1%wF=_#yd6OP<&&0{m%FNre!@;!eyAd4B&@$fti@Y@-_JA;m$DetfOa26<Ll8My)4bsx>KmW2_`O6?C;4;1f}E<2W|BdP)>!VyP;|!bn`=T&P}j>!3jP3va^9d8G<~cLwP83Hwj(UQ=K~NJ+Ix(MsYbnV#>mrS&(Jf1p6bidlk>LP(by1hGu{zGqpGnCMZ|t$6enlwcV<@dM1X2;fOgPm-7+&*HSpx7tZ5ypfspEs>GKVq@u)rF9r9d&@084J@jmyh+>A_ByGIJ8Xrpv!m|9_wS&E0&rTKSW)6Uco6o@0YQ4Ye3P#f<S`Zvo;^$C4<6o`ZrUtX&8;+P8g3@}Gyj3A;-qi6I_7jdKzXY||zedzeof%&b^-6H&x@g169QgZ}zzL%t=#iArb8pEYyRWir7nyHf=J;7`u|5Ms={<aGvGx#7tWe6rkP@^~&x8g)AI~l?MaQtQRc8d|)8GhiA;T%Xz+(cqDU7!e?k2t=kPHAIkH6WK81K3h_zfFuh-n3I%A2sCY@2tTBOE*3=Wz8_&sdhvHI3og#zm@%jF;VjR#Y3Ks#&rkkwGffwC4`>>Y!D+64Qb=ewAS*@z_i<aZ0WVE2m~`C29+Raem|n=q#O2#se1a4%zc&4o8zL$b46mFBmSokA_A;D&#eaL^0_1{qA5LFW88{*wj#}dfXw_8G?3d^z;xKeJcoT5ah)xD9Jazg(lT1t6C+8UtRYUy7RaK_XQ;v*?yaTg8~;;3qURQ*MI`w*$jK5mNaS@O*t1mR2qTZR?j6zGrfTe|SYj;k@({?;FYI@x9pXfRtOu$VYlu5TFc2$F-F|m?fCUS9O!vRDJE4b5u21_skwCJUp)q^~sZA(!xc-G|A&<+_A&4Uzfm63|#Mc9xbYnPG6!+IB&Pxh)z*BAEgqCMq+eYm%F1SZ3(*AB`_n(^zSu{<nXUE24PJ|#YwhSDzreb8I=OTVoEH(;{<3=!*<fcYeY=W^qiK^y2q<OW=1HaqgRN>jtby6MC!G;fyS;in4x60)YT$;K=LS!E5<(@GJ^7B%6vCy^D<rb-f(LYiW##=2g<(@I{-7KHTGhc2*<l7L3>zhY(<ETxF-1%s;JRF)-DYuJ{xc67_v~B<F!*9q@MQbMca~yQmZ)OU33%Pb?3o~c_&lydYS~C?k_wolupXNF^N0T{B7=yb(3ak76(8J)-e}xK43amP#BIB5zlp134LFfp8dO@xvOk2uSAt!$GEZr&=sTD%5_6Z?ZoGXKc=m)v+6p);Vyfq!<paXrl6E?<jga=1H7T)XKAcv!BPLOI{|B+iiFnLk+(+!!z|D7Or{DyOo`Nwn6y_A~AJ#~Vd>34VfQoU=;Wqot{3Rw-|FT&pFJqISqd$6*UFf#`njhjHQaOaV<x2AksDD13z8~OIi6@y=EYus4B1WiTRd$DuJdxBl;Ok6?iqPdV}rD^PxJL|7xPHAvX-4UIW<<JvsdflMO$ys`AnvM`h`d9H(ez@AO)+)v2E)3sM0c46x&DcIV6f-$eWUtLSK%*O9Chkd%um0%K8ch3ReBqLqBP_6vzWmJysCKpI;)~X6K4w?^AW*iafc&3<gqb=>wR~iI0Y>FFC$ro$dm>O?2}aXYcn}CY>|`S7FAzJ)6wL?~4br;2KuL{I)-cwN#ie!}F&|LWf)j)7HJP135BC7&iZ%gC_Mf9h@Ln)UG!rK+#Lf7Kq8`c-Sp`f~O3ih3raD{1!p;P^*fBg=S^Z8LI&AV7dcu)e&tzdrL-{Kuw1;uBKr#>{Sc)fvE3Ic%lH*Mu98OS9_0k1=51HLlZ6uzvv5cj1{Rrj1ifOQV3q?bU*wB9>9_GcO`6K<c!+Jlfi2|T`Vyt=KVUog2Wgq4KO`$4HzJzKROKTecQor-hqdkBn#|l+Bh<6lDhdZ;JiWoks?q+LjiX<2e)MwU_%o<<qqvxe@*s1w43T8DsU30qJKnOGkDV$FNLKaY?(}{pEp%Dbw*t_diDspGo#ulOxU~ikcMog~SJ_d1&9oPevBw3~ix!ve*Iec!KG|U2kfzcN7m|TFX&PZl_jT_Y?%xFDCN9uumjjSqZ*e&Dz5P2JF;Qo-JFEGo-j5Lu4z=6%4(x$V8V5C548(lgHF2=h(#9I>Vxl5NS%e_MukFJdjZ{6buHRYiQvMLPJiG=Fk&{h=GEDt<n{3A3Cvt1BnB*YlLsaq^Q+Vbr)34L1>EQeN~K@<w}I4*iLye?KO)B^9-A|sv^!s=g3fMS&IT;wZKB9uEMIv6(HNAg4fY|sRp(3HkGNQYR_NQQytiIN~HJ``xi-msUc6T}x3jSgI*^-42Ywz3511kvdcXngnalwY`8??Ac5INu>N@8=QPrd<1o6HCwLRg0nlNj}>oI`7P*2=1|rF~Xr(I+k#}potvFF{Z0Y6&%DI!AO5e6*Zt6TQHG{a>uvn5t8`<rKy+|i@3KXlSq|caDiip{yYIJIxEAFU@<+&AP;Z(WyTe4N^F+#eQDba=G^4oBm)T=xo`h#8+`~BqkKrAzl6ZTtveMRN6&uDH}Sd#(r`H&p=)!b_@3~WQxyj<No4-#?i<~!ca5P{00>NR7P7)bKnBOeD&{b+jQIb+#<Ud>&)jCzqC8l1te~*Q%ok@Kmw2KnIxZYlG!LzM*{GTS(*%KMG3Ditlq7XBK%ue1^>r-lUXlaUxdl>y*Iapx^n0T7=`ad{&C6}x!++=dv_MDwqZiKQ258#OfDf9p7apot%>6VVOrepPxN(KQ(xe_*5CJ5UP9sS~p@dI3nM~0ZRpN8^MeFqiWF}pq8dK6VU!bif6%Di<O?6R?g)651PYQ!2#8ONtSz^t|B8nf_@$E5HiMqJ#94_FRH4=apO;BnQ;k)W~)znI?x~7I)<A)41wRR_^5shHU7=#G60>PdhiPfSU-ZZxs_WBRSj;<Dz+b&#?4nZl}s&O4A>eBRvtTghjRb$tByaRArYK?g-J3K9a5+Tg?DiM-;?AXg=s_}v}#ewYUZ%u_|br4;uvaVP?>S0cVz+l_F8(fX|@%XAf*Da+4rQWKV1L{xc{$=44#Rh^6MA7~tm4R9>8;iYcRSeb@UEZE{NDXKKe~GZQU8_|5g_!}OStW-|xLB5anV$gPmDdo!Zl%p<p4fcPlj_2Ol^()6n@9+90%RDg0;DOtS1Fi}=hKAngl`4<DV&DO1ggpdv>iA&r1V;^ruZe*6U)75oTF8SxKOYwoKvPILZJI)+z=;CdFJn15#w(aO?*PA0&&ot$ThpmyK|_>f*lmWmWbxJIH}}SE~&B_twN@HZsp^C#ipeZkQ9ht!e!adnUOz7kriyF<WxBSvEu;7DlH%rl^dGu{!6KIY>eN7cV?O1{HpVu@V`?WjZ~8GmD^x<lIjJ*O55P5$H4V^@68Lb8D*exX3G5f0F^i`*cc>~xF-*T(|@i>G9I>jXUQlaCL?G3C4lD|$6SXkl_X>V?u(?I@F5a5@`}|kQQRm%$ZV0lJGL@B4FU40=E$4c{|nd@Ek3lZg8;W>9tZ`;yCiX%6ims^4Mu4pkC9h_-)aN~x7SD?lndJ+LPkYRfnn5RBudY8Vk9ry_6^}olJOKpqty13YEl{wBBjyw8>TexY#!So>~>4&PXKn7Lo~}drEpV{1vwr^X{HF{op3w-ScGZgOsQ0RIF6TIDT_Zo<97s$X)sbTWmTLD1&bXc(N-oWVID(i%axKgc1EKDH=W2n5FaJ>xbCW%5jmdcF}H4Uzfs?g{@hmUb{6hv6zaHB<xpY6sX~lSO1n*JI%`s{nB<ftui-{RP)KF0Lb{nqc#z10_yS#jP2m<eH#cGCHr_g=JW5YWdDRZ3tiPG}VwyyE7t=Y|P&?xPKWy3#)3~X%&T1_+X{sxoL+REQ`f1_q8m`I*592Nf>>0Hz_m*;|<L{7hoDpY-wOMuL&W_&Q*5KC1b7%XEBq!;H<8O$(i9aNGdstC|WRaZxl?wd1h^Oi3bdq!u%~D89>xtyBjN@>vDY8TZ`4Jc~xd4sVeCWFoD{T#39s(ZtBKdDwWssUy^S3f%?bp$<>T3ZWyAt2FkpFpgsP;#J`P6Yq=Atu?I7;S<pcjH_3fFqtiKbqyuNei91_gC?PR6TfOWL6c3L9)Ag)V>-1>-;Y7JzPh0~W77X|uq5u;QWDNk^#6ESkCINJt45V*;V#p(MisH3Lzp+Lo51R2jbDJgK|<UG(V<glb4OSEE5W=ijsG6pZ}=>d6=)IWUPh9RLzWFr=Chg>@w)D+csL_!wWjPyGaNey&Hkja_`-o3@y7b}3~_DW%AtWcEAKP8g`Gf&(A|69N?im{f`dVH_-)FzFwqDyXUzjSOlaNQ1$+YL@JCl?g`?9n)+O0m$5Q{90Gxp7kEf4;?>iJ-?26_wq3mCpzhdCR1}R;`?5yDC%6OG!|&#9N<uQWvQNzLVOKgC>-~%aTZ9GY72&hnB(CAVKhk5@Fvgzs(`>CAUnX3Yyz5q*n~oTr~K@A{gLz*nUjKYF@S|u<pBB9b^1Ru-qdu2_+OwOoj3d9Df7+ZZmNpby)%o=!v<`~2?fCe6R6z8CP_c^5f*9gs0rC=|Jttm4Z*DYH)4?!4%LRIPINAAo|Su?>^7gec;HgjyfXPnIBYJ53rF>VcON|WfmOMFm&@r^|8lK+?tyqPI1I|2+`h>acj{|n@88q@XUxpE>3hqXi=maD)_yd<rMqZ*-J7=W=^wY5elGQi1Q^ij%Q=)ijnM4=T-mC+?|b;0rrGrEbEfaz+?9XZM)7*+1lMeh)%8;oaMKhabO5#a$^E<9cm|aAALD1(JQmDjS#|>XlYvO-jEBm|sPJSwmIao@HZsq|0WAs#RfYkJ{x#};-fU)(VX-g|RQ+J_G{&NWhFf^Rtb9J9meItkqCpG>Q&F3iSYZ@aSxTuulmjZrD)_()s2+&QvL<|h5fUiju(2c@GL_7UoWK+SLkjTBrRJ*)(o$qv2o53yh$1k8lY@w9A^?b{Xebe(cSEDmbnZr52D}zjPy(t1Z0d-9GDEnjwzZG#t(Cm8Hinofh1ZXU0xk+WVa*&`4La6V^}Pgnk%S#G%k>Z2+oS>3K)zcDM$Ve+)y(a{s?QGviXCeT)Z^aj<9y-RMbSW-$3dy36h*V^*TX+bIm~dAb+4l0x1yrmGM2tglyhj}SPiD(?U=K-xm$#UGluWewV${DMo6@$O1bq>kJ2lXcydUKB))6HMejab7N#K#C&dNb+5Yx88NJ)oPN{$mEYko%3TXzMuuxh*z3}-ZkRpTNP$pp_p?AGK>yh+3r-1(arcRU#Y^S=f*Y`KtWs>yymh;Dzlen~Pa^EPAhiM!pFn}<cy;-vqR0>LvFrl|X1*M7?PDGfZ-RpBW#S19bZm0L1m3LfG{Zx+HL0F@1v;K-hee1SLU5y<a?p@T5s>@WnIm>K|t=sr`x%40oX_8;ZZx__`u+YEy?5{m{f}%h~B1sx+i$x-lR`oC{9_(dd&Q()^nz7(hzzz#o9<~qL=iQWb>u1My-MQ=Mdpp{77e#;ZPKPehi`=E}Ka}x2apa_ahYPh~aN!Zx)HPJYR<HmvP(g!?;vCH|We0uf)LRY)ncvmWfJ`S&wL*Z*Oz6V;OK*5iU)!4i(T4lb2Y<O%-`iCEgR$6&a?}Ka!HI>Uu+a3<V4w*GEtbXtDJ*nlpgxud+<lNRV;)nwFsm4D&UXR~6~m}#XsED&ff$ywKod{|lLZWdG#tvQ<FJJwaNo8<sKcYZoC^hFFvNf`7*H03hq4@Wcq~ivsFks>P--6qJY27~5$Hh%$3qcxJlM4N#^%)wP)-{SMxWl8G&=|(LKsD7Zi=0G*-uZ`yPGk|^}AzL`mM_C-?ou^d7Vpc=pb7iZ2In5?IITFH-GT_W~V!zs`!&jbZrOj&D{k{1q>8L*4o9(w7QlN4BP)OhCDs1Pp2E#op#Jp9o5`9NTeN=`n>!n?Q^qUEGR$#gGk<2Ew4hSleBfa-KjAqN&GwUANStOHov+$+P?WH80Gk!rE86K4Q6bJ@XoCZuwoMmr{_|`F=lz-CVakCs*X!WhVo0rw$w|7s)S9<p{_E=Evi)0H+psTHDK3A^?)^S!O@PeYrap#7C6>kK6cKpKGVliJwTQKfbXoUKelunYh%gjnzKV)9;0+$F0YEQ?@n={g6y3y*>*luS{tTGNO(5Z+IS$%una{4fO`_jF$Ej&oi+I54(+8Y=kj72oh7^OS#M7Kb%J|sX|5EhmGP&^tv<xSW^X>b7+07Kt`yj?7%UeQuv{pf3iMdn@nM~=`H#!Txz4Bm-K!rB*HiZ;xBKM8Mol+$Po^J80s;`Q7o%v@Qe3Wb=Bz3O^OTxwP-NCbWhgct#E^L=8OQ;O3^dumNd_riUAfFA3{YGupbDlzgoy5nkzL!w8Kfyns8GIExdriH+;m6+Q;Ebu*cJ5C=Iq=ZB5kIxN>1_<(`3clyOgL!%`>dNEYcv5Rh=SFdg{Efm2<XTFbG!HG{0}zOqumVZl`gHJc>lxrLs3GULK8n+PA;1nk~80>X|LXv7&3W`PUdvQRF3v?P}B&-mR+^kHXWQ$9Gp}h+F%zJL312v^iTcWS`k`Z$9sc9r*3s%bMGbwx`|2&kHvmefb_uzvv>@+#`GU*z<P2y&h;Y<)%^eG8V)`Qhf;jM!SIZR|ALgY`R59VayydoOZUa)5W@YTc?8*SbXRkZNYiZ*`0laAzODzYqt@$y{z80B{S4*fGoUXN^CP~E-pZQ!$3)cZkSFW0b)Gs&c_N#q$ja^dj=FWZqsw*uM59bOI?Y2xH{Jk)79UHIO}c^=c|pGHKL9Fv;l)i14Rhsxz9cigxW;l2rGdP_Td3H2!cq72nk43NZ3I%Nf9lQEZdc6^Ve3lCzZILAU{R@%GzwwkEE%=N7zl1rgyHSH@dtWSr?I(qqaP)w9Vg<Yuq%O+_p5eNR!&;z1Pn^1Ei6zOs-<I_dB)aN}H?UpbmAxeYags@aLnbCH5v`=i=sh$*}O?)N^U-<>jvfL6HU#PQ*t{M5u<%7sKK_T2z)ltQ55^mA63w<4^z?5)hC?0*Oc@s8NuCAH!|c8R4l!toz=b593bexa7qw=1mpDzOm3Wqkt5rZzJg_PNR#U(`<cf#i%M0JWOR^`Wq`CD;hBvRBg6V`L7wwHc14LOIqZgLXG8WFq}?MizY{6<DZ5;Fbt*D^<$hJF=@mR2%RY=4=|FLTJ3X>Wp}aH&Ht2}wg(?;VbhoWv0|`!E1F=IqXv>Nz&`39^~PDk^>8BV9c)JrpuFI>L}~;ET}J&>6x}G8_^hQ-ve3Bv=8eYcHy{Aer{lU`By}-fMrPl2Z_rOeee{s@n7Egr;z{tGCxb)BfvF6<>;XpOp(FdS9ee3FeM>(?N!rcs^b)NS6YWju*l(Q>_Ti#j6_eS{a19vDvu6lEtFX(q92h*bl3ZWm+|z0c2Gk0J^Ka+lpm0gzOStG<QBqy2>Hs;-2S$OQd@5q-bzsdRaKs5&ksxlLXMx(GF()K7{v!cki^D3w`6auAhY)>5OYT663<^vloh?OcrOdfB*IM>PlIw`YZMG$R(T=3jEj#E>k&pG<=O)b%wiAQgX^o%YKe$)uF3*WfBfy2C0a2M?w;;r#MFa#>jO0#?VOmWPQ#o>X=F-+^pPEtjW&%(!#oc7=d|IJLOYGzON4+n;5Rg9djh=L>x6sk0^-THH?OC7AD!c(gLqQk63ADH16l-6n`CSK!1XwAq@w(y{y*qztep_?rl37Ivw8s+lMD@q?j#!o9XpgLDxjTbnV~{?m+MZ|%0;1>^fu7hY62Ni+Tf~YXj0<r#b^dT!<LaUAlWHn=Kcc&D@Y&W3OpK#>hEC$~FZ!C&qnG3)59D)GQ0~L3A98d<O!r$lXR(3~WW0I#vx8RUK+M{`sIY#7rk<Jd-+%|s>dr=-wn+rx+$rc8RzY1_%Hg4Y3lL;>@;ihwnE}ntTaCR0LEbyzyf^y=o_K@ER_dB?8v-;>kQwL8%7~w!#URsXRl)P56)VuzyZ#S<UAz;R6{x4%SF~pxIHWGUMoKk)BcV%vvE|k1B^<Tb)(sc_lYF|IKa5ae_wN5@p7J8Ghw+qMV*|i3UpJ0$0WU@txC2}RZy8XOY+6<ePObk15zs4kF?K7-o3(}jznV?MAo_Owzt}&ng{$ay97;O=!FzAH26`4DgZ{cvW&ZR4B2z^#(3>~<JsqBmc;-nCtKE|&(IWYVfJ5BN;&1s(CxHKg^Ia1OII`g(+hl}v9H!y$C`Q_Api{R@M^}ag31QZY8BGwuLW?;M4Lsg2%-bw6E_MPKb(CD+YM2LtbNT#8`~$p8P*?=U?q*&l>~bp{PjpsgvMC&Ey19I1xV2b2zb*M9C46-E_9<OUda9-$y(iz4w=`k~4K|d<pHYj-zXImwgCc(;Y_w7rXrnnl>|0cIw$R6(PMvZm9zT8{dMiem<rrGsK5CL&r6-}*)qz9!WtgKGf)l!ry3cS<?%hTUTX@HBd3S-%&jU!PphfVOd&cU!(+8+EK$I1;a_tn5H4-6g_afrvY$Z)}jvwAOxz|%(ys+*GH3_el7gamnAulZsU>6*!?8UCu6~9O&d{Da8+}=9zC*27Ppd`CkTSMkcw40I-=z+3o)CP491)l6J2%Po7XB-&JwVJ@KdW!}r2&~^1T7wNb;o;%91@TAOKcgYlQ#;YH+-UjH{nZ{zp1|F(^_K+^nQl$rfrW`^J{6Np-yZ5R7YS&YMEy@tGpToi5Xtx7BMs~uBo2gfw|MBdqZ{3^X^?;fprxr=N+p&1Pz-6`AsDx*K3z>u4~=*Z=DRh<9@$iySbv7lNw906m#sn3)>8=X_woahCGC$FZJs@u?#n^2a4T7^GipbneaX5+um_eWDqbHl=q8w0P@Z%>`qq9<YU8)M3~Ioo79`G%+sM}k$z*o216Xk#^JyBT3^H5Yki3xl#lwxs41zDcWeCTY5VH)mhiX6t-A)Hya!Wvbgt9STru;<wq7RX^f8uHVtca^Wj-Yl@60Xe2=u0SQeA-hPF+Ilj#)~2>=wUH9Mvq}R`z^_1a#2WR495B!QoP3$YfE6KUu*-#MYc?@VR}O8=*|efbe>D+0}75Qaaw>Fs9{uqx(?eJom6!D#P16=7U9(23WEl{|A+whRSj1dpu&2>FyMQEE@AjDm`$e%$VZ#sv3v2rlJyI=_QQ@q81Er81DU};wx05Fe6K)UKY#`y-IMSzkp3LULS0H51w-bnpDWthWZTn=PH%G1sL44gIW#LwL=P1$NR{2XaQ8!m^FQVzx<an5UDX3l+z>EJGms405QrzAi-d-?G#QSx=xzzm0|VSwVX2m6-$E9e<d}m3+w)}rheCcgDgZnvwZzjr=aAH1h>1b<lPV|WHU6|R_#+449QnEiz<qm9!$x-CO_3WAMikpQhy+Rd$M)%DtxW4bh0wk^(r~aRD-O&u9x#INJu($Ugs^>ULV{TZQH?4*6HE-;0b39;s>7hgr7B_=w@w$V08hw_;B=Ggs0WWH+XVX;FyM1Gv=SLe>skCq7FPXr8V!*4W-o&W5%s-Y5%1m#>X*T(A;#E9xU@Ib6oQ)Udf$6Xr6;Fb91fvAMqJifNyK`BeFaj=gD|DS-LT7%OLh(zcfW++UjfC*1bg|={IMUP&U#*wuCjMZL5`=Yde_6#3<c8Z)@OJhFewcb<OGR@v<D(a0Q_hjfS2GtxAYmBIB>sz;~LRd-S9V3Op2YCBrVw^IDrX}<rmAmz>f@J%ob^Vfn_^HE|LP+VFS&B62K0ozhN+L3nj_SH}GG~<ZyNnVoMuI63)p^UD{5VGcQhcl<qgs3~13j{3-XJ5dRlf{U1P-GX2MsGVHDbQCQG^1{%NcFhP5tvO-wP40qZ>ecW+Ott+hg2C-6!Kg(Ugv!(g6JxB)Z`tM$~`y!|~izj<&0~V5i<ApRLX;I%8f;e0c@-}qvUI{m&WlFn4o(o_#e+p4U4i(#o<amv4wifP1$e$IkHTy454Y&DdS$qgNf9IX_!(7p~?m`37hR^^!`YvG|f>rc5!C7Dl=xnfJn4+hKcb_^Oa~4eezap^3ND4qfJl#zn<Q1t7va|31gUo;YPo%3iQ*(No)3r5_v<|?#r_&Y!6=BIE@>C)x?^RV)phTWqscMW@+);$@R;=3i?x9wF*%wmL`_3WeL;Q>GgLg~}ci12$htW#g8rFr$NY^r)!w!1#kfSM#y)jLXhcyRa&^WAxKt)j6CD&cw%h?j(Db}uU$Yk$G3`?IGIcG{vq2k3n+O0<=K#iKz+TvQRqq?8CyFfM<S`1A{f#wpC;?>xly;@^XkHNqgJH@GWE%+IRv@k@oXeud{3d$H2rQgYG<N;)C!*xb*0ZZXROJR@M*u2%GtX78euvgeNZpuvQw!p3M7_;9P!jZ9~u6uCUH3m8W*?~D02C?mRj*WnfXDOVqJuM-R5usMP1}rI&Bbg2blf5H5lh7WS4(<%)1g0>f2+0qwhWr^bw%VEw3AB^2Atd5Eilc7T@nKFt_ZPW#6_vYyxIHARkI}+Nn>WnK8p(w48&X2ksbWA6nNFFU1j#$<!S9v)+RxjbLkSy#`A-}HrEq7&kcBb?G)>u~X=SG&_@_Z7^5l{f9xsxKPV)Obe3*L{Iv&1iH?Py%CyDAX-5N1^mcHj~6wtJJgy{7q;KV97fYHhcn`aC5qL^WSA8xIQ3V;Q61^@;E3+ATL@t{+Ola|M<79y~9*X~V^Gg4oq-4Cf29$C+ecm+^P+Eh<dp3t~i4=q^bv*ER1fLHXu2uz#;UodgP%;z=mZbs#1rJS%ohSTuCpLA@BBIv3<!E6|UTz#Ewr(XFhJ@9zzC-G$Lw8Htus-L}ZN-h}#X}UN2;e&y1doYb{GhcZ+I@&=It_cEsY@`w)#Q^3{hW8~p_5f1X!bH#w-LTe%pIe^PeHf?o>Nlp2x)B05sSaA*X^Ih4e=LwF2ClD1VuXIwS0vqsMv)ge?w8JKB7|SWvo7{aDS#n2C9Y?0_>K>>0AEg<qQK2TAlB3xP;yp^yuQIg%vIUeVhU#RBtTRI_@VO@yRX?2?4sk_m_DRq_9YZ@dkPk<m^mu*m|y{3(vg*!#2D?4o12?F3^`jMX8-<BHks2Ipo(PA;qBOufH7I3@5c+IVPM%X2yWw~vKyjK7^a;z6sqvItSp_zq=LY{n5~w_xAl#$JRGCYKsI<<0`L7k`UgelQKMyygD5V{T63$3h)YzjPrWLKi_E2S0bUIufB2dD&)6bci-fdc{wE|@rI@+Otub_7O)ZXS(*fZS1_Kyh(5?UvV;F*|Yi<uE)w3BX7)c`%koJ(es`_4L0VjsV6<S6fE~3_K@LJV5S||Mbk)g7@NzmLmLEgLP#}EZ-k|plCeAq8uKo=lswl;PC4kx~T!v2|8Xp<+9^uupnH=gTJ@wD+81Dj-RfYj;AH$L*4ZB~(NaW1MkZB+&_f3RZPmKl45q^{cOb|F07BE);Wd7I6LTho|p;rI41;q>{%A&K=vt?^Yu-78Mb2}U{H%5IcUFF`q<>dRqV-4+>HE4U}&-JT3I<~|}x7Dq4(1>i|#XFNGB7d3$ItJAnWPbea~*G|UP*91X*K0Ss{4XA%;o`jDsp_R)#33^O=!X~cpIpH@EwfS~B!UDyeFgYY%5cnIh$t5TlKho;n_ax4SwEDM!0fXYsbfxKk7#ut76F~7{4llt7hp|sRii0BnOS&lEk8}`Zq?y45?H&8kNG;dOkk+gEHjw2qMg2mrcA=^)732%R5BI<&P~9jm{hbxQm}(&6A!gD{uWwD@tr;5~bL4_E?&&zEm#G>ly4l6vRJ+n8v`AgYZK3S3wG^Q?O}LiX0r)_%-qt2LQPEH^Ny<IL<&}*}vWf2p)OxxJLp-s9&9EN;*N~+-&5;Q&W<|YVCzoa&C4@?X_*U)4F0ekNuf%HHXKhm-Vif!4Q-r}``#UbzMEgG9L&LNfCBIa^DpM2cs<T}vULMx0&VJU(4&5+sC5-;ZiE5vck#CtI2~K;mEeQ$}%2Cu|;F1|;Z#n@jFu&nBb7qi_M>3x*$&3swk8~GJ_{bk+S=sLFw+<u#^4KW`eqdg;lisOHQ+wB}QkMk`@+dh|>ItHa`9sL-+?M#;<*#DO22X5HBq0ObHzVUWbPtVgxc(a&#O^2UmfOn7FNL}DwHccFE9=1&{W71gCo#qFoOn@<dRS*!On8^8t9b*&*sU2~e4ErQ;>xmjFBNL{lNA1tx{rGd$MpF?Pwi-Qu|S^((&y{~<@VD+V{)0W&_?{aI>(2EDcp#9j*d1(M5&*nA=B?JN1M$Qu4a>q3Z|q@t%gjv1$;bYax94H)FY`;ZAZ6Ey+o(`5ZeceAx4Vk2(|lGLhdVS4MB9gbF<JI9CXeK9_j5MhmKt29<4A03P?4pAeXwbwLufH3L?optXvFqDUB@L$+;_Ru9!_&QW1OBy+mLd<sh~l|L00pk=%5u-@>+_B;eC35#)W~qgu;Y;s=x}0+a17k0T{i_@n|_o3vz-#Lq8aG0mgaj^YVdym8(QmXna)q!WaEI4m>Dg)pFY{CX(s(2Z=Gqh%CN4jC9xhP)>rwZT>?aK#aV-hJ`)Y+=5>7`}J<dIj6Q?r93YesRyQo4WSvhMK=_tKP!fv1RBfNZo(*S_LH4-t6I%S)KU5gB0JQd&RoMW+timlH3)Kclg!{+1SI^vSc4jx}=<y4O#tE=2YwKm{cy`g<7tpge4BPE-r7TOf8C#Srm2m(Yh@jj-rR(qYi9cpP|)XO;6)(>QXB+2A^dEU?<C$8aF7^o!TuNAETvX2G(l%@><3<8rZvSd+7Pt<~Dz>z~exxwabh@_8@N)gv2VYLiG7FeI1qIlOkt*;s!^&77|vqC_)>yeGf5eB5nv(8<aa#D0ib7lTxbWc+E6nn%>%Ak!gh9XVt}E__>`4LxA8cwEM4Er(ihz$ILfG1xb_z_1g>z^QYhGn->=JO~5&hm~OiRPj|AE%KuHlyp^*NlB?#-hA=G>@#02+Qv5A;D$DDzdDd~}1g)?p@mB%N4SM?U5+3w9^+8`H!|9mqtRut5b;MnJHeGSiW=5Ac@&2_Kyx_#;gU~lB<0yIy_Cy8HuxryDR#@EL33W3GC*0vk>4K=bp~|1GNt;kAgw$Ta+)Es$EXQ6IwT`@pV5C0J<|W0e(zgr-Uzz*bhKsr2)LBx3y`{CKH0qdUV%Bw};<WoMkb{;hCjn^##wUP9Mw(Xn@s^y@KL=l0)Owyn-k%6@e<D_Fq<pycOQKJ!*PLiX(Jhk+_%e)<jQxD7Fn0ZARPi?cPbJ7>5A6?e7I|_HSgCpCz%j`Vnrj*M#p!QZMLa#MRw)iv?ZnaSkzmqh-M#*J7JQC2k<xLHv-;gmCUW2uKt|GH-iW!|Kcl9-A5nX3*xlyYSE$%6habxSK!c=o>7v%aJSM*nWz@J{)QtdyOhl*w10Z|zr?|Xbjv?>x(M34W-+6$$Kq+}6#R(wL327us0|q*09lhDf;i!5Zd%zHS6pbfb8vKdtpEOBNX={g%%IR4dhx3-jNzG+#dB*cpW5#>DOA_*s!{(j9*>~T8x*5)Nb&V|cf6i7rG-sqXl8oy^oH`J=oMaBRIWW(>FRMht!Km~4(uL*)eDyuolBSWHz?kA(dCQB^>SHX*{)Z|Lr&{o)3rcZ~NpX@0a2Xdjkf%wAk${|-8UZ_l3V1aRIuP7(kw0$-Pv}MovsLeWNCpulOi~+$T$apUW89)Vss|MumEkGqlPhA0HHc)Ob~iT;|6zcM5+7o@^r$h~-Q{2)+yWu!$IA=;k{z)Oq>@z_*o94P!kj2I^gtFY&F4$M=%IxijVQ|D`Gy<<C19<^+9uLDb<vsT8V%fFf1b93htT>O$hgz>5;6&IEC(4u<tj(CaMp?G)-Y|TH=H|Nayg`}7=_Zo_du;ctjkXU>zE{k6}U#|vaUb~L8`NOM--r3SM~-bahM4C2U=J}0d8QSzllu8gP=kz4do>n#yUiAYq{R}#dJhVv!nR<?)kyrI;<YW2MxfLa}@Y+1ft-0FcKV_g1YfuA0jhkmMk8Xcy%7mc1ya1il!&PfP>2R%ztRZ(D0%+M+@ytfR?|#3!O4KB#wsW^-#=9FMdne^S7Zo<&1jv7%)k0290}^DF;ahrhXrdQc~$V269=n*wWB@p%D;7sAR6-<3$<1MmXt(7jy~sWfm(LeJUZ(sQ(uSSbx&AaF6B(mRF*+HAMM{s0VuJz1-mv8KC`4Om)eO(j&?|U%oDJaJVZP=T2)b<+1n@TE1f@usTB8k%r*#qig@lq5m!6&KF&Hzu0yph#GbARAM#Cp!y-w|0E<}1Us%dgm*Ab!YzAfBD+9T7N7nq;XGq$#uKnc=zt)~q(G;<RJlVOQL=MXQbbvLm=)eD6ju@<Jd9JJ1M~)TJdXU!N#UA5=I=M=&s6~Zj-;Dpj0-h$*-9pXS;bgfvZw-(X9Yu^47m$~dd3n2jA#@Q?1P+|+7tiCejy2gc6qv(CdFDpPmz=fkX*T@<_Up@hLaS%BSRF5j~-1o#7%7vT9Oqgc5%M^a74DeNqAO2+sKTGs6jCnqC|%C2e79xFEXFmtc3-L@y&SmdE*q9B)_ysFo2nJSfdJv;vg(%J%nurWrYL;C$`_8yMfly8(F;A&@*5QYIYMk#3Gl@rPz34;k5y!yN2?ctKrM?B6di}If}rJZ>Z%_+$Jyt)e2gYPcOc8ddJApljL(vZVd-M3I43(#Pet|W{n~wY6VR#WEL_W0Z|KdJM^On4ihs3Cm4v#<GX#){#2@~c`py3wPIVywZl91Ku&)?Bq`FF+gs_A_>4k;-DPfr_w|6CH@!O3m4ji$hclIjzf72#BrlEilrM}T9@~)A3(rT<5Tkbo6a@CoH$rS2h)jV!I~D1j43f)&RisWsFfJBIdq7kw{Fou&rG+Zt^`U5$T}uBX*?w$lAQj2|cQZvDum}nb#>lE6G=D;I`-D!OY-O;1m*MIdN45G0utHN9uCiXiAk$BxAWXCmrlM*`g1&#ahONR}xNr;`T@k&)LHLlZ8Rd`q(BJU?TnF-U<XYx3R3N-qb#xoh@eJ!%TZqK<Eoazxfyl{Kdf@;=#k|LnfYXsF-&!m+-hHsJ*I#;H>O=P~I<g(R9K1cQzg4C_u<0;j918I45Z3H{8>0*g)UjnkkJJb;SfWZcM3+G>L$i}!#|l_HARMW~^_m1CM$}0tPD;>=Nhdrp06WX<%?IMrMU*tb33AWWBp%>PaUq%9QYhx(ReKJ+D(4yisP8em3V!AOSlXK)EvniHs~yaoxzmtZa@YUIM(`7Aj9a#y*G!mV&2I~srM^)w^g#O#O#{vL$Gf_nWJ^*4HJb#%=i>(DG-Qt=S|4fvWhX=KBQ>kYi9ak)75!fxj<5mCQH;i|eg0_CPo?$+ov?R4Vrx~8nDL6Ra6$pFQCL?+VZ?avZxqS*+piAXY>R1GQKhA`fYi5*uwDeLW&-x1Kw(oocp~e0gn}gK#As9Ix<?yW;ZH*}e5g+PA(R9dBt`WcFjn**5KZ8VJuZR~mM-LheKw3e1Aj$5`6@L#t5CTe7CUU+^{WXm8MCKlYaFua8yFF@VuCIp7U8RPZ-at9ubLKX*LNrYG5ue0fa!4@r3U5;e!ufh&2<9ulCqgATe4)D@8-lTvDdSzIdm9wt$0m#T;HP6umHH03ui&g)=P$OfMx<rU8j`(Wv0s%!wV;|+igixd8PO^60fmlf~of(J=(&=#BUx&P=G>#0U|>EfTpR3btKZ=buqFFFEpbf7}(>1Syr_9K{Z_wEYc98`cws-5`lPKvPh{f3sh?vb5dF(7({sn{Zn}`W^cvufDwtkS`Z|Gf)64TsSj{Q5Bz5U8K*jHA~=Xie!2fHAV7)*@9%A`{T_1&Gh^{ceG5a2TM#P2dmNZkgeX9I?t~~M%IX*~%ROBo;na*Ynwn``GX};OD4L{dHHc$tW*^+4)>Tm4xZF-?BSPzyo8>XrrCOa}swN(d$}3uHfu`uGD+nB|_x!`M&QCMd9lmcRhAExo{}9;-3|&Uk7A5j1?lF6#pWcW7ey?t4Yyv$@0u&s}&yw^K<_km%C82EJB(J6Iq!v&15sqA|bev&(3DT1S$Cy(%(pE#1Sc}wTL=fWGAbH)-GiGBI&=!D&7^Cb(tiiy|nbyvR*X99F)nScr<NtMG5K5MJNXA?(U^4in$JRvAZEo6mkJfffyk{ptL&(HKDJd3d)enh}UDtys;jVqOpF%=E2!mDRM{+anm(NN>lu8ycyZncG^NN+H!hU2~pH1tpq0}}14~zar^jnPaXrikiRahUYzb>E|#vpk}wLmb^4l20-$D_XYV~p26)9phr`ctvY1;urJj<b@+wYZn}RUbG&rkQHisazIzVaiAx$V<1(airJ{im*%tosPoeEuZPH)9gXM5;3Txr$XZxNp(u{7T#Qm1_O@kR&cMP599<unr9J~;;x?BsRBL|lHJkYk9Po{aw(X@s<$b0ZSp1Q(iG4I(k=W7seZ_BxjrnkFP&ciam72bfsWan4O(7J6{p`0>rFWKn)%v+Z<ItTkzQ-z&fK!=Y%nFKF84x|8023y@^dAOdcqDaTZJXQE}*zlX=hn^E;OIe9M~EXzK~yQi`lzLEqF~4x#I5xExPmhl7G_h5>&37ZAaK)tb@$lI@Q^+pPj47Z%{`<rP9Q42QU;;gdXQ>H|7~Y93mWn5}W1!+4=<w72@}PejK4-r!AQ3L2cDA$SL&Cu1A1ts4Nsn{X8F9{7X7wq4g1ES%Mf$Y*L5Mu;j}>+-bJ*7WV;ez(0D@Xd@peNlJS3NQ1>5&<qIc9DuQgXGYk>jK>Ys$56z;`Y<jOtk83a=Gt(eEl|UNi_*EDl%_8)g-l9(u_O!#-bdgRDeco6%O7>*E(B4z&+A7u`L`HNIr)VW!0SJtQ3oYq3`;O@9nlk62*}Sl!1Ro1rx{_=05resMh)Ipk$^UFRMuu8(Lw?sPwl)0Zlq$bh|29Xyd3Y%tsn;uW8)Hz#zZaAKH!ei4~fl*l?Sq@IOYuJfaG;B^T=kg)%#0Ro1qz1Tijsz2@_E_Df?-y060vC%`wEJNI9B7pSz7j&Z-yIWoqAhBXT<?$5e8X?3d~wr$|&?BwiWfJ_)SL0HP~n=a4W38z2@U9II@?4@boHQrl4iYXh)WU=bgy{LXOq0ra3iyFTU!XymIM#2QFr>YvRLr!o`I{gYaP%Fey>3sr~|$Q$>2Rkk~=1DI++0Tn;wp(ErHlCHRgXX&;e7W+~#)Z*I%pb*)0Z9|DA4O%AGB}Wyra2H7$hWdxVW<V3Wy`28b(#I<nvD`-SaRk+t+@3?!fs$WEy%RgrM?Yv}C^msoOBOov!U&8_lVOE(VS^?g8svwS*;<;~n_M4|pGArUQb5M%<bXw7ni9J^2z2n!j;F^jT<X4O^lDar&OiyQD+x=G{l(jGz0GzTM}4xMd!8b7f1=la3(v0ML?s>v(I~OF0CHsL>C1rQEN{ooq8T0yNGwhUF~$XTGp*BymnEG2h{TW8UGH~G)0QI`f+S%kUw=j6j&aQfcjI9xE95F}QXGXy_vpv5@U<_m1=V5y8FwK|Y7WVoQ3+A!Fm!%86CR91M?5Hn1@^PXD+FP-%ATJ!c&@o0LJSGBybtzDJ2*s}>&tBZ_n%FG2)Vxqg&EOFOEP+t)|R1@S1-ZKu1=YzE43+jV<DH})z1{i%Esv31J&AZyZ%NAswD`%OZ5nTpqEZ7>!of+Kd#RJ`-tJ<3|+L55GA(aKa71Fkj!AT<za{jg?Lh1fHx{nuV)3K^@$OSLp(UBhVTve9OMmTueqXdD0jE9Y{Kjk_>xP>wk5s%HC*W-n?E&c=NaE~^|26^TZ1KlF{VUi=at~Jko00`^%$3zpBZrV1RNVFvSQ<n6uWkVtVN+>&lL`rDI=Aunx06pTf^?OB7FShix|$pf-fu6lm0*t#_c&#Y<FSrF-@stOkkZiA$hEqnOlOZS?b2tGPWID=*>oJHzyGWk(G|vV{JD4Wro&hI3$BZM&URK4l-}vzwY<c5_n}{m-(;XvQ=R=G*AG-(1u?2Hm#0|PK>0B($`JX=*11OkJ+#=2noV#tdhbO8agw?a-?KM;D7J~P~pPZtQMzfe2Fn8Ef!?`nU+Jc4mDI%1oO=^V$hH;_~asQ4Ki9ZfX7{BYI)1Y&}`tc`IyfIrjy_RgQ7|2g2Z5HVvuCMC_?o7!^}gPi-@V$jU1+s;+;lC51#vzV1-Km;tSP5Ksz3Cf!&J=h7O&<r$s$a96*z)o0xF)4ypKv3wNTvuo@rRivZxtI)^DLf!+OSVnp`%^hg{zjzrTC%fZ8hnDQP+a#JV}UJM(3jHP)%dxa9zlKt187Z{AIMFGqU4KDh5VcsQRuQR0OvA=0ZwhTvwN)9Te=h+2jk7?AGMf-W0Ga$J|fZ`3q{XPr1m*8$xjM(702GXED?QKLL#~L|!9?56Q;5T;I@ybJ^wWd{dFaErZ03oO6y&c_DFRy2#ybw;khEJBTuSO7av7v3N2nIs!P-zEIas}yIU?A4aWuF8EBaxih#qf{(RhzfkxPpM#`eCIGVzw=uH5h^BBQuAmgv$gjr*-l)O~3qIIa_5j#x^2pEI@x9Y$0vo_&0L`mf&PRk&L1x%r<;G6o_1;33=b%Xf?M&FrFSrvXUw1G81WFiHuLM=%7|5oh`VC226>4`zre4Jm}3oV}iZPr(WQen><2{X_0{Rp+yI4Y}0Hp*SrKbVB4dK9o-*R^o!O3kv7viBVU$cXbu(`-@4`mCDux=fewGFo7Q|3C)<vWzq!js^W4X_O`P1@B#{2X&p(wipYQ-N4jT-HR2u1K3Rp2nwZux#O^AmHyAskymc4l;3#XzSpQE$xj0mT%(uiJlSmmQ=)J4Momr6vN&=I+4#-Y`I7P9k;oe_N~Xx*KtJahq2n&}O)@oJSJTVkYifRkHQ_d~jfha8p#8o}dF7n#xjq)?LVdAnD^2<}YR*gf$~P^z1N0)b*S-7#c*X<`x3!HRjPX);GpIrmy{*3l&7r$&OdZz#CcLe#Et-mJ$>B>;?eS=@)I@)p0Weh7D?nOsJ*{S3BM=KGk_dZ55PRWGT*w)0zhF9qb$3ZA&(y%w-=y9X3sT@f)NLRAR)hY^miICqRc-votrr47K22fb?Le>8588ORQ3aL@S^!3E7_o(;q-R$LBu7Lf^&8EfaR8oNQwGaYa*R1xIon`Q=7GYYoVkQlI~eJ?S~0<w0N%3abqzX$U*LsANLF`U3ZA!<j^;}og^eny$79ad^NN!8Zeg_+QiL)iADv{SU>SWh|!rk7q1hZsE{BiB%#N+k0#A|_PSC|FGv?`vI&lwpPnJ28!yL0uKHhWz$L^!i)d7hNmBqg}T^b`!Dzfu|ubiqwMulZgNh<o7ue!#XTqi;l9v$fk-%S<!y@ElaS6!1M6Wl9iF6Xim9mDHfirRY`oHe=wTlGo@qshheei=#6#anBBbURJR)7q%4?@yLK;}!8?!M{`RN%G!0Cq&3jslj)v^SO!QENo(a`9+x%A}lXeQkNx5F|sFbs%$PHjt^ERLf2SSYFS@1H+gJXARv=s4j#UUOZL=jhiQ*>WeU$W@-kh&Cv^hlq9b9n;J>i6NZ5@e*hEzDP(@HvopG{2H~?U&My-U@*{G{=y}bk^G$8Fo_I@pTrj^Z6h?M}oZ7L8w!$gC|`&g9fkA^BgE<6$(I2T2_xjxjh9mUi{=2Is67{z1ly7LWi~R54&Th!CmRQuR!-u+2!dt>vbzhZQBm2C!#U`|F|IUdhsHxug>^GGOk{A6#k&omq>m}ZBGcBO4}AK@ggoZ8mU!iqGSRwbROi2C^0nD<&|KZFQ>PUtTKCS2Cv=jRtg-u7^^TiJ{;BcD9nJ9z*LKwPlN`-4blX$E++XyLiy03u`_+R0d@>)5H;NO#>A=u;2Q;F4B)J7X(}WruJT}xaHXpn04onYf+r5v8oa-&n6pZ*>z&loD93W{kfk1Vg~z$>et6qV`9ten*E!nx<Mu~De*5xFx2SYiXZY^A-}vdWVU{eZc=MHU4S;8?t>pthIon%O_WEaMdwE&62vK;%cIrg+cLkQqM;GSP>eVo^$aX-9bBH<tVf2cU-dV(FFEKB712QaX;B(WOGrV1hY0~OiY#UK=Lw3snL-CU3bN~Qt?4wcdel1bBcHPHE!}!Me^yBgaBXmjdrIYGJxbOFWSku022d#ucVRzn^K3yO~h(|$l`?83GE_xmX8>sapm-k7_f4$n24!H?B++CGD(ZBN$cJXGPS*5HL`KF)D`J#6b{(f(`892upQozVBrl-2>sP*NVt@Dz2n*nVqY8j(Xecql}013;57pLhI%O!pL7gDQK^QSpL>nxY_`p5rQj6?jiuzhAf<y&x2X^4u_b{kN$6SOEd&^FZKvy;`|JGEcvb%MzoV+fGscnHV?255S!7m3Pcab|#=>_M`~QrNB~PlEj@m>I3Z)4(J~I-bnCWJ1UFbHIBO<PEh|bJsbP0WxVK{Nniol_A6>@g^a+9`BYPM^0y^#Uc`x_J|#7l_r`KSVg`PD4uO35cvv`WXo6IjnB{LYCJi}N9sP~EsB!XCvpCgjm^76ZQKzw8ej(wN?NxL?EK~Xv32b1OZu@xc-TY?<_Y>s)B4@CrAl3pgu*w*?)|;k9TWC&z$iXl500w9?jO{^D-wKAYA1l?#52YGo=qx~BBX<*x$a=>?tM_)Cn+D9AoEmFd*}oe%C*vSXvsoUm5ow^JVjH}yRAPN2RM_?=%RT7qhSn(^y{@eiLOK3?^iFWS2GgnY*8vLn?K8>@5Nl9HR(`vS-$?O)j}HrHrK9&&Lwn3a--dG%|web+*rVMi#4<oy)Z_eHYH+B)GL)?Atbd_su<4|8b+wWV};5nN`3k3wqtn$3!PL~DL0J!aWIUwK(V$dlS+}t>TM80fqy0|zq<iEcakGVkscg8Xfz!Id>)&C+Cc3w=~tU&V^V^&br=@Q5iyw=LUss8mt%upsB%YV@*!1BVm6A{J17d1x6jq=tH0<76g*a!%)IPoHTy9in&b1|g86}T<L*6_vQR=fe7-K>`;n_;g<0Dk6&A2&TY$YNcfb)M4mI&(CJ^Z?B4P}OMJ<n25Rr`^U`7Ve-NK+i`6{hWhb{_|lA|THE}i2C3Qz&BBa#YcP(DVYY=eGaGfz!?m0uLg`?4vAkVeN&xg59Fd=cqW-6}H%|4Fzc;hGz3-YFDs*gcjBYE5<^iAE8I?S*gq{0jU4wiHuN6v2N8?}tyLJq3PN#O<IAhSy^602LpIy+|>9`?o)`83TrHLz8<QTQ@*j9NmuJiMHm;;D4Fcwgt~`f`Z5o98CmCjAF|d@`&i+Q9>ZRiDRcf+P#Rv@dxTt?TsthtHuHnr+>M!OERO-b((Y;ffi;eKZ`6yA5w&Pp>%pAP|YiI^K$nTEXv<eQ`?n;4U8#R#P$It3_}P{9k9+@P+Pw8+%>g954d`&w>8u(sKLh~W6FDys?M$jm%`n*DWCOiGHHY&F?jLbUAyu-)5^S2dQi6uRo-qoNPZLz-T*eU$n$4m^YweMqcWsev~G@QtR|?c0mEh{6Qj!Mm}@_uETURS$NDf95y@adrSbh>V^SMPz)g(dW)v1FL{nVSXR-T_#ej80N`v+aj^^uN40Bvy=VAIXQfw(zUK~9axyXP{YzcelpW|7Z=-!19r`~@$D0lets+lg@%mr9?iKR;toP)t(8A&b#;qGcj*jYoV>pBF}5J(}D;NRTay95jXM=G&O9e;N*09hjx^~Xds)}{b0NS@<{J~pH__6(PxIb0JhibG(E8n|X-%k}SQhZp}4<nVWw?EIj5o~J`F(v53{*SZ)TF(&)PG?^>YymSq0pdkn@)i9~q-{O3b_K)kH1fgYe*>_p|M*`%!%Osoe#B^w*DhA@xmE-UsxC^Qw3agz74LD~j$5>j<tqBZDi{=gflN#Z*poSh|fbNJS-iI$^Zh|Pupm^JKa$}%)*Az_hXblO80f%yb`-^Hn_Zqs?#bOf=KqtwKcOoQr;|JF8X_jwIZYC67h}#dn%!ldKEu7aw{%LzHC%)~)^&yv~y`Bu?yf04^9{TIbfTa%c(|<nQ39#I5jB+5BT-bH0AZV2X!*_VvZ)NhZ@sh%gySz;&{Ve}oYxAE+c}oY%z%j8=1S0;aK}+LpYyX~tAGgt?u-vB31KrL1LHR}0RCmL|NX3eHVnG_dpER<)jh;*U0Jp}?$(BBtX+;p4NQ>14RM8^!k75H!8mGk1Garh~Aa#SK@XM9f<$c+7)<O_Uiet`Uu>;_;%W-a5mn7G5r#O0+h+ZO8drh0d3Lu><4i7XEAh{~Yxx}c)F#-TWKqH912<D|gy_RMQUXOhtdhXN&O)lCd1#y|ZGL05{S))!L9vi^MIQP=9%luUY4f;49_gXD+%d6BL=iCy$#dtBzKZ2x&@X95>GMVg26&uhSt44JNbwP79EfqT1%V+-#6TiE_I;su==`~|TIt4_ck1>45Kd88Ph3ya@MF#C#ZCTF}Tpy5xW9pRN<=srOAL>(pXsU6Q^~Cmt|D8H@SOo+jTx?#7f2Hn;dp82@onUPwi2gmB_Y5`68fJ+Ch~QQ<9)#%@iscXFqDVRNv_&DUWl@kQZE)#;s>Hn&)PsT50o3#H0;)c`p{8*+zL<vyVC}1W!iRmd`s+7ivyjmbwhxLCvpAYZ-f;73=TmJ;(4ReBe~00!e|+;Y(Gb&WE4cJ3-D4?{*lnYTNchJU)GzdwehSV&YKDi)2%ZeXUhx?FC{%s@jBwvW+Gu7{f-#A2G)OFKRLZEgFO?D^#wuL2NSzYxi)jjfDLQ)F_L#g?FlQF9p2ML_^OJ_u7$4f?x?pXFnP|p5r6OIg2nEIHc9_B7+Z@>39hKK*Myr+^p)J-%So%YmueP@|t+nScvqwyEmv-(1gF+UdjLFhPsN7Ur0g=X|yf-%x5aS{51-04d0AjOJYN=}?HjJgQyw!uR+8%;ES2HX+f|-Q<b0HR%nJG^&pdvbr3TI=Z@}tWBQozDT0<g0$42HQrB&uryLd8_I-+$=o=12@N8n*%M<e;zq3=9aE7HdRzZVxu0{8VG_BNFE};g(=xEtWyU_ZW~5{<K^fe7tRq)sZR=0q*5RaV=m2Z9yk?OazeBuYPKpGZt~r4}#Vw?_9&latfVVqDz^BNd#TAqWK-XbY~l@4&{M9y_4NBzl*XbOd*iWYAlF`j^p*si0I`pYQ8xR0RwdpXhWnv<FP9!w#a5l>uF|`hA~T9>`Nsx%gGGrER2taqqZ~Xr_-|TB1<ntR9_khs+`Oqtf7USgP!vxO!mFl)lO}y!eA1SmZs=+r5z&1Q%zQb*g=>023_uyc8Gl?F-{B_abkUQ>b`ZGdtTC`XPQ4U_zVlVx$%TyNT@|sVjj`(ay0VejVpLH{&Hh4QD^IgQIO-39J%8fMV>J;+}qN`AmJ*BJ2pof56Wh-gYa?3lNEf_Qnw_Gb?twiW0Inyc0q%LQ`x#iaC9hLJ~?lf=k^^H*vY<1yvJzR%sm@0OeHKej16!nvt}di+BU=1)7r4HD*hBh#2_qqrFSM~Y^jlnd;Ey@CfPkX2y}y_sUQiRj6xuxh6;{~?4+^{PCazAB@tjaHFg_^P28CGxEr^;f<Z1oPp#*nF}8N%TLX<(PpKv0%}bcMfEsu4nmO^kWH$!6z;pYWO4cOJDL+`bEcc%o(j*Q#+f1BS1D>*5GEc1;0GI2V*-qp~*GFInlz0^mvcSfJ*>?J|NqJXNT3YpXe<c;LaMIJx&MfuSLT6f4J&92AQ?sua-NQ}&Qic`*P&TqrAYUrluVH^DalUI4^B)%l+PE?!2|oaniU#p6dmFQ^hWXk&!rz5DGG%+|WMS5A=xHfVN*Hu_pC`yDF4vr)^j_^+Z0We-sA@@E6dDN&5Wx3;lg(pMAV!W5Di4SvC#aTBm`r>4^fwX-sozr1Fp?1~z!DMQS%k<S!K^N8w^_G&;@W7S<_z(U^Khh`Lk#6i5)NF?-&VzTTLn#OR+>$hdhyd*p=DNBRR(E<CL>hp92PZ*Em%)@6ObE!0_N{H-CL5`PR@lAv%}H!aZ2;HcpY-pFuh=%PZL8#WogW+1ZiS2(B%J$JX?sAh$8(fwr0ZAjG#?l2MFRWnXBxL!|L~hu<2zh&St3aNm(XO#%WO|=_$y^&4r5xFk#5lc1oIQI5<tT-qE5E>G1UZqam6`j~EtGjl@s00-!dv`+K$PiP;uzFSO0`axe1)zi6(4r>Ba0Hm&0(0`|rgYRz;A2oJndLH?>Y;5a<9kd0}Q_zUg3Q8<iMFzZ~=rS0^@Wg}r!l|lbnACP$Uk>!e6V7K4roaVrmb6|Kv5(l-!K9{*k-9-?p$({k+a7$$|WCgWp8>-rA8XeE$mMCIfcu6s6JNI`%>oTH~DpaAq#toTIjEbE>9sYrKbt*~IK*DayCQvvJ-c_sYIA^>pN#%`pe9(*HRS(vzLLgm)Vt>DrBO(8n6A9HTF=1z4nc)p{^^`j`aOt=#wY{6kZY?)q=NTTp8Ez6|x}2-&&WL=*6FoS(vH+gmy7CB^h}vINqQL0gO(qRlR(htinVq68(fS<wy5a4jQVpm(#vvE?#a%Br^Eb+vXZRV8H@1xPfWJoTfCOy#L4A6kyZmoUK;=9|<4YA|+n}3g?Rq7}FX|<>PpM(?W|`$NUq^XuAQFx3@sOeIIF-2ga3>E$(vrF(OxH-9S*%p80$78M>12Ut(Wm?GtYPpeJyqax&$H(PnoUyYS;wKHCFmS`wfUdUXq@X=Q(VNO&_jgttVSBa2^VoNdUGI5jIFWH!ORi}@_FdaFHo?=vd~U3ig-69#SWccd8luod8m~I%tl(#EP=?Bs2_bJ+&1Mznm`QC9Pogn>HVSr(dPUNb6Kn|rT9_I-`8P>&sK^h_JJJnlOIM{NP(hr>KO9JbYD+YKD()O+i<eQ$5&YC9YeKysRbXG#@Vu)Mbdf8nX>|Y=b?bsaYdNsDGU{;6tFcVapSEt=7e@vnQZq3gdR}VV59f<9g&C5_?qdHnf^O_&vOu;j4U!_CHR%*U|40mC>K)A+xO%jBW96UB9b3uzaM>3M1!_Ln%-M{k++Kx=Nok=j)jJN)aY(fAj9&n1I$VRYIG13H4u}U0|4*^EBFCl0Fba?0r^ctJ~;XU5eUV*1NrxVOG_mpvXnBVlv0utQAVHIApiiVx*I$J9|0->RJ$)jFiP$v2qP##{(tLoTPfeh5k4WL=sEPHNWzWT!k}QlfC0n$z(K-XB8!KI#lu-Gpak42OGggPW20e=U2rTG4-brH@epy)(Y}IKcx@QT!C;<+5nzH@tRz6?qr!Y-LIk+RJeWnngkYXUQi0MygGAwwp!)Our*8XMpAAYw1NwLvs?FFm4FjmHl{fVI@pZGI=hp|MqWdnwNj0|k&n`I127quLyYPT$C{yF%8!2U{WSy<vQ#YTlE97sH$Jvj_ZZc~_Zy`fFDN`}mLr%DOJtmW|>$}M=FfSLF%D-4!Nq>WAkxkgPr{L~p>o!aB&hN;h&*-c1=@Ry3Z@4hRA@h1tb(CX$OG&y<^}oXYeTKS0r=o{m`dzNzBz+}G(Bbwrgq$JCRr}amhJrc+8x&Ot>zq0!6c$DwRq(0X)^6vw@jBnF>+fH3Lpg2lt#uDdaCbK*{N=g}GVgoBs1hKkvytn@+<YfgcB$^kuY#ORRbN}aFF|hm9_GYvn=@ux9XlDi#@5Eoqv64ZI+zl-{B>%aY-6}iZ(|_NOZ!VEL~KN$M-1G5Fw*Pp4FB94_QPDvI5SKt4}ORCn_pnTw#k@*z|i$<y#s%uqAkEqOIUv8Tq`ZyfBX1%{a>Fz&xP9P%b2R!9OU+(K8M#eEYBUlGFC<#Gc{Q?ac!<!|C7-~rsmRu<41S7A9hCQPaljw&%Do%2GC2=PtU=sa;`5rGgrL2-rnwzO5Lpuc^8TzNqPx#R5|AtZ6!@kLDavhiWNg{mLBx`?>OQPeHnyK2yCjSPp6w>fU<4R+G*<95@YfqL&nrNQm3XItF;Ch?mw!iH@Q<3#TCTsbT^xYfBUMZ)=8PJoJMB#HWK<9xz$y@`#FBBbD>MWuzIf9axZTSdfrWc$-2(l7dfHuI6G}z7H4w`CHFK%x$TL2A1*{iN}723YGRD`dP3rkvpDOx4u?5&7Pjj+4qMd@<~l0PQ*GMVqn73@O*`1hNk6()JCl;>y^Pe*wBcMnb)9E|T<h%z`};rNV{7Xx^mre9u>YTPXRp=K72<e>YA395<|+5YY?9{L%bpL_6J|o;!<{q_5YQw|-0vVDOZDb^@AfNgS0T*!-t*O`|L<>eT|4o8{xX*|$I$cJ>AwGJTtQY7{-<Y*sZ0Q*!^_2B8hL5W0ELSP01zG#6(TDzBN{|$8U_mnjN(Cr@;oBeY8BrPloun<(^louT$n)7JOw5&5+z1fg+Kri9~u-bPFx-XBqJO^R_1{KjcgcM8JFi-BNYS-R_4jTnDFGt$b_~*0cGWdB$HvE4k&>>3OE)lkeuUZgTVs@2R=45C<g{Mc^j&r1YP;#L{ZVyP=pPwTaJ1iZM)wP^<dn}<1F!3;yPh-oxHpItNor^{OF!~=t=vwA$9BT7cM*hrzS()+*Uu^(U1I{d0J>+tGcW9_HJ~XJ<Z;AnBCpf<f1!?GS}7BzpA~yy4B=d!|vbCsiTuO&hYTvav3y4Ym{tKY;fn~e@8>3H~<h>cOizmkmr%qy*rJw-JN^*HbiL1OKB*r#i(P<M``sdE;Gk%N&nlLEI%x0-m~Ay_-qkoj#jMXwmLd15_BXJVE_;i4T=Qfa6A^1s$-}<u<7J&`coFFC}bpdOayI(n!XTpyv=#`z!|4jV=L{aA<`FGWL=}`_$9nko4M{KdDaY=o8Fr8(fVpEMsI1YMjwQX0LHzI5bpMOo)*4bZ!D5mobZANl*!N3UIl&_>B3DJhi~u!GB33;Hlv)km)8)Q2xL1bwJ5pDWia7k;WiH7Q3+=B<_*0X+K0wVZE_q#^33>MN@wdnuPI}dB27C%e7f{0Gg$NK2;Rc=xQ0u0{DYfa2jtDtEc-2iq=*lQ3ISCb3ZFPv(S@Mcj$z!@uL;iKGXRotR<HmfMupQoDf)WJWiz#<a#7ufquNb$PPt+!q8GTo92<-#U6-{*wc?=V)Ly^aFsNH@W^9hxf);CIUC1_EkidW4x}BXK8vN4&SRnb+uxf3pK1d(SL+_f5>;xDpfAmSP^aKin$?9cR@$dKE@`K$8WWOWLMMO10t22;xa%C%ET^|BEC|^IDeX@1HY3POv7@HMdwwj;g@pM*&^oro~H)cO{l&#R$BUb;O1dM4}bf>Dp&414)gQmRtM~Q)P1|Gv*3FsW42Z7AdAQ$o_&85e~!Ig9lP~j`eKym)e3x6BZfx`j^8w(}|o#3?}4Nr{CK-Wor=M~nkz`IDbEv?}4jQC;{(F->eHs$ERH81V9>1xrwf9!Qkya`9m83p$ix?K4UlNIYH?Opy}VMum_A{F$HE`sLv!Fliec<mRVeAn!diGb{G*>POYQ-;Q5*QQo&9_|{nnN9Q0Nyu5PpbrqAPX<(;T1KI+U=5EH3}!Fm{)H2?3Oy`4kJ&I?2%vK3q_Sc+CFF5M1vHdrZ#0%dn)u7i71RG-;FxE+orVEA!`lF-Hd*F}v0)llBf#VUl&R^adm*C6d&clRN-cv7N^oK-G|3uSgc8QN;~z<KCt0XVvbe8Hf6e(~Mmc3DY=Eu50~3lB09Vs-dc>kuyx1gv5PUmhSt_K;A=OjAHvBXtUCoM|f*rnFEBa3mcReV1yjBT#t+{UY3J9N$l(fLQZ<?FMygMOYM6)m1K24{`Sn|quubp1=^Bin1_{9n<cTl)40Jk(LVLzkvnGrI=pe@lxnM-{Pxd#MTVZo()QFh1}XFV+fH_iZ@<B%WPQHa>ccDZeEJ%OIyj3q#=Hp^_+tdU%-`uymYoIaON1+)`lWj)dczeVV$th_i_MyJ4*GMJ}UIQ|zOhkH&TZNEe!ldH6auqlyf!OweHfsRce*o(9ZvhXaJ;Z%ZunHBpL9KpC&t?4~DQ^5UK0hq+tjE1@Z7v@eh980p#n_f!IiU*g$5OK?ChMtuvKK!<mm?(}b&V&d=9o3EAMGyevb+MfGYrBB{<d3xN{YXyRL&@bGwucM&7pu@4^VHOx@y_EQy@Uo+Lf2xnuH0>Y(aC5OWd}=7vu_&hkcnr2^c0sD;;ane8`MFES%sT(+(R}&Lz{jueF*5ta9L0}gM@dNe5Qr@$ce|54=C{+nq^x#%6EW_t?x?MsBvvKOD?FmG+Eo`1xljR7He}96{Y<V8W7*A=87S(IIYlVrIZSX$hdQ|Im%TA;nVhgr{cY7XUNU#oP$giHz0SlA<{*JvD`F!*FiN+D3@RHH>+mza)DTJy#}I1Ed-?%Jv(l<oiVCw;3a33*pGu5QE-d{I_383==PZp_wHm)T?WV*OyNmUu^(s=azffsTmLyZCNkHwX{C6gj-@e9rjBE90SH)e-Zq=a>;<BC+#=F!1Qan8a4~D~Slk<_1SaAYDgE2N1zu<<ozbeY8JfsAV-`xrhiXU5PDJ+F{dFPQySuWx+J`?jFxH32QYgZy?b1YG`5V1CaRZY7<wnh{pS8`|PPko(iV?OR;KSmq;|yV8(m&jn{4hKyAjCv1(SmnL0<PyRu;v#N<LtHPOAk}cSRg2zaQrP#7gx}4Ai2-1VgQUkU^Ey<AheAy82wk8^rhE*NdpJY0)n~7-^y=BI&Q3i$B>|@i+UvGVP%MK8!n~`x*#CcCNdg11ss9yF(iQp?Hn+B6OJAVxb`S?zEWmW`Z+}E%F>x*;D_Kij;9Z({W{Z4?o-htNC-CSsF>kq9IPIA$3r$y^>y3oS4avm?dOr0_!cN<ybv>;6FMv}wyaOuSSOh%LWk>|54%bYZ>YwQbz7_=wjH*S-dywwH_otv*M{I-{Z^dwuE1gX|JQiyXj$uS74P+|!*TUys&Zw3EV}J~;AypAzmZB?3U8g2!`xWUj9s~tbw4`_B_G5KxEt=&ds072W6Sv~yk>|K<H~rg4)3yV+?9OW?SV09+%^YJA~RT;HQx_krmc}BA%Wh>N5-XT4SP~6K{sodX1?(s$5kWx_|a7i-SK9U3jVu>D@K*^tVuiZZLK9S5JbSdc5LpcKi=t|NsRH<6&f>!Tz6AntL=Ho6A3Q)EhM;uEv*G-Bt-6v-QP#SvJUN!sjP?`vdlKU{9sNG7YW#pBOv*4%DvZB$N1dQx)$n_wn=$US^Wiif+5q3LqI@Z9OUTogR|tKjHa}>=MNTE7#Tg9TxjSi2v2^$qJA*Z+6&2UF0HME2KO}Ch;^QZJ6?uECHRWAAbCedJRDp8%r#XiRJ9$?_bVuf9_Wj?3i|!pI1OXjpv41Y;b39cmSTdc_lmzvUkn2%u}m?<45ZX(RAC={p>Uvq{lHt`LE%Cga}&dU#~o6XlC@`^FUXB$2YaE0m7ep}CvQu;UdCXOIJ9Dj26^}$%b#(iz7O=NgjDx*o~P+JiuHT|42Jb8O;pn2x6begkKuswWb1d7l?n0mX<rmM;7YNNnW&jf<qqoxDqIr)SLCs9-}zUhK8Y!=v-=vXC(>H1@rIPZkfou^$t)@4bWD;#_}7dV$p>iJQ2UOnI@>LFsD5+8$iEjWwD(2=oBMKXnD?01=ui><%>DMFc>52O(3TUYpQE8mR^B-i0-Pr!N83_ysl!yOAMNs>&+DMJZ_1_6LkzcpUvgJMqtEN(WtLCKBqJuNFjYy6`W}If%dYYRQkBXsi=R$Uh8fUm#<E_2x)FGqSq7YtZlQdZG})sW4{v{^ixR0@_Jq`cA`oLkOi9akuv8OYoGO9=Jc!agnf?8inSmnToo5CaL90Y$5t&Wz$f-QZ+E%U2WO<oIyv`E<Rd=N;^66#xMhF%Y`LmcU^O)<OUD>k)Y+Yo|MwI-C;*LGpILl;>11Z(4T-S52p>_+ANfahCvt7x>w&gZG77i!~Cmfp9Xce+Oa^AheM5V%Fwi6D(2*Y8!aQSl05wi7Vs8>IVR%8+PbG_^-KC^x64&30TgULIv%&qXiMZ*$^H-j>Wy77L@$S18HTgL9AwZAmT7VcBy`fLH}GB|h`c|&ro50b#N@j2Nb1S}Bu0V2S|PjR134WhLR=3Y+C-%vfhPtm9_kAi7foJ%(~OSD}>ff-=GA7<W*G8}QP()Tg}ez(m3bO+uH)t#m651<O$Y(vYUbHYKR^14^I)nX_{P3!h1(K=-u2^j%eB@Jo=0XSR!H5+&e3_x9Fd;I5_r;T%fnT%J?T?5i8LIWK0<QGkMY7Jh3nfzOwbPTYhg0M0x9IXZfBByyiX8Amw&|!;xLA0maH4*ibsX`P}B_jj`+93H2Z(VL)P(||MA%vFy%8qaJnK7i3=-NW1%8n1{nKCb(7=~123Pvkr1~sLUAznh{gpo=l5`Mha$k`RRP(ZO3q5xfOrsThY5%&xj+KwR_t@j&z$n=bk%)OL8q(Y=H0I^H<@bH>OW<A|IAt16*EI<e<pCAMFmt(cq3)~ZIS&<4f;$a%()S!xH#;iYqe&X4X4pmzbx7>zUOnwykd!vbc0WD%HL3&N^Q6B;I146fmRJ~o94v+nyced3tK!qcccmbc8@f+IS7QoF8EbQuD+3#n)kYZGZFU^FZE-<2DLVUR^OsG?hjT=**<?!vBtu^{#=1cri2-?#w;&aJFJr$0fBHW({q(9nzz%69e{8_wL@+`pSP4+v#Nz9>)f17LUi7Mp&@y;(d>+hvL*grS1@>IjS(Ju?Nd+EDTq*pp}FO^PO`Rkd}X&WS1bDV$w>0jf8eg(6e1!n%!7+{k9sEqJ1euVqK+)k)}3VPk&O%A`EAB#B9DYAzFi&1>fr8~pxYKTGWUlebxF`4}uG7MZPmjLDPd{fa~Fz7FlAaTv&15<(#rQxv=$dF);dQg$d16$Gj>r)^QWQfRh@;ez06RzdL0G9G@wc{ptiwrX%!M21?Mb~*wDyPJ}gu7Y&$-jH-%!VL+EM|tRijc3<pV&2HMNEYV<#Is-=vI2IQI{XFNeY3v@&-qX$sTUZ;quVW9O@KaW7cB|f31y@ABf0h`AE#7V0_UkfR^3vP6**^*_fc-vTqABg?brKsLOuY@P!r<Gk-`+Iq8b6$qZLeiqrO&S2ulLUE2?4fzhNM_nMf4=x>a$q&#F|@E+PLM|o=;uSfU-yS);Vewo7oUH*0gRecUX5~=5|&v%Bc6(2xQI&1RDXgoc0bcZ_~dAuW9^JdxaQ9uLg;#_jx$a4YDZzIO7g>1jr&8Yksi{NMw=MCDaIp>=exqY44oF8Q-<>_TTdkw(g8W%bE55u^{IE}*GFWlvC|4{sqFlM199>9nZlPJB{)=2CkE?;06g7}Ci;AR!DmQSWb<6p#fjlgI^`fndBl!5ZMg0x1*_Q^7d7Nnz`8>)qNMMc;dXDgkzABsKk+NK$9=6i+w)c~NA;-l@dEgv8U5(E|-ZOb|-exAk_fL!f$uwSCR>CG33;sWqn0C|x<r+!*Tl6&P(*~aCRyR9dstj!q1YwDb!8()xwg+#IK9if^Kf)hl(Ycocqj@a!+$rW>PeLS;Q5*3N~4_h((h6HMSZ*D*!+6r9;z_8Z*v<gOtB}{c)iTR*LtN=p4b0c!`lfxzlJKnh?RT|CZ;yxhP6VgXz>J{Jyes_ckqVwvg_7N9|xLJQj*7!lUYA_8?WIV`{U3DGwuLMV<4IW;eFwoKVWP^xe{lCCwou#B_j4{5S$pgS;t<6x6-Kb0Ad~TtTHqE@}(&-6wMcMfcIHc%aEaSr^Q+Q{fdam&~9Z3Ky&N829A=Gxt4-<fxmb?R0V}pS_^B4#7L^@C;b(L%J0DHu|KB6zU^a@61D=4C5;Fo%T!8~MG2T1l`reGEg3<p?1N%+>g!pq`<%z=-Z?bIvPEHNH5B<S9Xa!FR~V-1QlV^1)XL^gAKZtAVcWHYu({NGfun7q*yFNGhh#$wfSQ5Odsdo6@32F|h_en(D^k`Ocs*@2l4$9agP35!r=9Gwx^Y1sdEiLsKrDzuWpW_cjgMWuwEJ_*f!)BgQ<O3F`91hi`$+R{cz-MLLFs;9E%^znQwnX^9Lr!%Hqo~(Y0_~K;U$JF8##7iuS_nRVu7_Kv^XGiO`?8k4<{Z{!Lvqn}y2CVBAPPV)GecTCGI5-cVh6m%JBRtDGc{0A-W6{z2N9xSurOUQ5vuDixi$YM?j&HaY>R#Nl`@XF3EW7`Mn0_*(34O<}%&aA%2+Vg>^qE!cw8C;+sd3wq^i^mn9qxhhHtXFWVjm+A6Q%8r$p;t5so3Y<wMB7dT7s0>8sZ(&j7{xWw1w@4e3Om227Yo*LGbOAgB+>Ao0fK(Q(X5fjenzD=0nfSa;d8^>BgmH=E5``PZx}7E&75$o%r2<n%Zxl1Kx-paG*xuDAxGc(?Aj+fdr1`l5crF7~#4)lj{#QgW<gvDuvRgt3G}OmxMg{G=S@oRW{_m`=5DGuxXjF4&Kqy_EL%oh2$%jdy3cX5t9q9Y$0?91)P;7G4HRR!5a;PwGA!?gyP+ZnMV8MyEcblBlvGl@#82_jw41Saf{=4q(pD3>4_s<C6`^0X1b&fM9rW#p9d86xsXCh4VQ;RR&0JKTV=9)*CCHR9=t%iUrKp^>z-@&W0A(q-WjxwrUh2wbFo1y*RJhJF-uYHD;L-yHf99EtSSTfgD&znk4g3!wL)Fm#|61{#g+{MR#UaOL>uzMg)G63uxu}T{u~b>nQ-2!e3qW)qmcEHb`_FsiPlcrQA?4oR}dgQJ~QVdXdZd1+Qp+&B;7hPfWn@uS1b2XGL>(|3z=U}IYP%*Z%6bw|1T;<|FGG+aJgR<8W?+!+C$=btuYyPdb;ZjiD3jq;OFM(yVE;Smlw{OPcnUCfW;%8>5+56=NQ|AmZ5)m?DITN<(Nc{?^f!thvvk;ltb>t??zjf&2kGNnN3;26r|!dGL#wGE0~|_OHE8x2gmkN0t3((mmp<!HwY?*OR6dT7Nw=<T4o8B+uoJJG?jo)u$`GeScaOEt56bZu<a|hM{$U*)jx;R#4lV|eBrH(Q+;(zrT%a`7+tV#=&~Ib^Tape1E<_r4-u7XxkHe2zs8`zfOESWhjTi&tXi9{0)9Y)=<AAHf-q{MNo0g1h+!WFFoVewsH}*?(oFeMea%Zdxq7Y+zo^PwBIw?53yq-sAx|OxO!ZW0BMCbhNcK^x2sr_k#okdEM4Sc?d<gxvI-J0F(;D|h=z7|pgy$Sgi~p8ZI5JNt=PTQ}+C;T+xpOtEu|A3(ToQ<{#H2LP9`r|o)sOAjf^Fd?V}b}w5#+36XjUjmGj50LjG-dZ10H=@B<{BcHhpNCSCriA-18<5xh%KyAkDW)4W}MvZ0$J7*-bx`<ol51lWfWtC@yBOTZd*UpI8a<O;~#tRhN&&tE0fR`s&reyfg2A9PrQV5sM-Tby0cC=K5$@%$F6sG^bg!*82<3=vS?7BDMTvOL5mrfFv=ZXX(|5Rv5(OY!195d&hBUc}jl+l7aibJ7gOmWsv?y_yQzAjvWIeFGb8TLvp%T%jqOM^f8bo!bUEZc4N3tEk5ei+oCh4DB`KzNmnA`R`BIF_Gs|XlsqD<37Lkmnw-BfL=;Xj5E@E4mjs`WTYy=v1#+*0|Crk@B!?F8<&h~8dm-rxU5|1lgnJ({roSkV#Or2p)Rj!a*G%(@PuZT@MAJmaR%kn!FU2g9Yt(}<7?BM}C1A2JAsI(|WsqX9ym*GAFCOA!+?%4US<4QXMV3S$#&=gk!knwEb7K67Fc;!#+5pbNh2*uTY>cT!Y!DPACg=&&Zw}H6iBFZ$65!E<Z;G~=PJT9ZTRDd*Bqc}pIs3%45))<(DI7Z44>-kB05H}^^ND!mC@non#0nHR3+57-4b+RSE4&uEij9AU0^IC0FII&b7naQA-CqJIR~cciiVajHBQ`^Z1T&&(WK)Vc=!D;-4F+qr+f=MHV)weYkT~I~Gv2qDNgKbFB~5YT2JXuJlG!=uk_uPliD5fVb3_<gR}HC7ch~?YDy|Vdq?^(SU6{kamY<)jG36781wdSHGC^(yi;I^G-#5Vte9e5$0B10+Tp+?PU%Z}<pDsH?6=pMlW}NyS77Jy8o)hPc)?>72E?3ZN?QA$a?(zqq0EIaowaK%vE>D`T+^<qA0FWOrJ)|?lKqrNV07#NmWqB!wb?)QHsRlVZ4kvk274aOtK4zTI)IM-={!5}2WSw(E0YAYi)ouO%C+{1B8~7a41H+4r*Ab_N7aT7YFFam(kv}1JGCe`ohnTEM$Rt!E)gduvp-K$1_%jL6NX|tT(?(hP$56EeVpR=^W(C6G0-%R7l(+-2kSay^ail@rD2IwbZk=2>xHb(tzP_V0g3v<}uoGQ}8t}sq8C(yA>F{7A4Ocp>WEi=rl*A!!0VU&!TMo4%$a#Kyky`)+(%QYmJ;R(6H;*&Jkb~Ij%$ZwO89WzV*gZS^JSPPx2`8c7G2!#~iwr4Y2c1Qsis%fbj~7<5fa-}LW=g;3v!l>%@90-uD5BD!_`VMQ&<t5WKakd95UWw#feypFwyHY~@c@eUT2_rYwq8D*agvmif<iG!<P|(3kqZJI$<;NE9gi7*%;Xr3Xr}vu;~&0@n@)O@O7ZMc(@V`<5<8WT?1zD^TmL?`;3CHL=U}Ch%I}KFk+aSHO9VRUb1#v1+?gGpI!INA^Hao3wyg3Aeuz@1lo&<E7}RXMG$78{B&-)&IxY%ii%w~yi%Q2EzS16&QWAhg*yH2M>ok9}34l6Frw90JcswzUz2ScSGE`e&*+fB8)_Xv;1ar()b8yCA1nm_Hxec}flcL2)<W!x6OWwvG^sFjvwIJaF4UGRihA?f<gi-3Ps*0p*&0U7{h0C2=kP%aEe{zumZ^$Fou*-TiMvM4jLeYO}XLAB&npOxM{KC)H|Jz(MPa0N&+KaSZ@*8TflL5|3MIc)nFE*uqMRygMDFL6lCIj*2#c0uBC8N!H#tx86wn=~x^LTo)TVWQ&2`T9<I7-?p*~eYD8zokKJOysIY_0%1bF5U|h|!{-X+|*w7|lZ8aludZ3&XZrh0Yc50|*nNee|tmp{0l4osz%J7=u;<8J0pm@d0r96(d|^`ViJ3SKwG&C|8vqG!ztdc3L-eKO*#qxXda1@6p)&>Pd*p!yGpKC3h5+7&0qpM%2$##?IUjHXKnAeqmp*rq~@Y+-U&QE|bW4vOs-Z6+fsj%KzKEZ#_ampxZoaC>Yv@gB%TQGkr%P6>u%3p?EUajP;z)qm&bE`5t$seFy+&dT62e2nV`|L|;Mgt&eVqj{O6IHLqz470p?#!A?C0m)I(1=epB4kkG$gsR@eKRV`XhsPLo_u^4oXyZHF50^r&Pq2S}*2}}bM)=ZZ3Z%7<raL;hdCA8^3*m#Kcn9)L=%4BKj<Wi&yES$Rp2<k$kRGf={@z^w%EX3OrI!URjd(pFn5y-2mx~RAPRT1{+m8A=1b0-~PUB#)3dhy3q<YXA~R<YRp*x`iEDLvkf(2?i0?-VV)qiD8O8h@(R_ez2jl3*&k|9k`9dmq3|<%(Ecp;T4LhJ<X)VsvBCtq4mcVq7iPDNvOYp;wT#h1s<t#vL6z2wW|>+BRS{$SuYxF#C^<OJweKa|h%f4+|F4>8dl}j3I9nlnuX>lSj}gj8HM~1dA+87D|Q!cgX*<d`0{?pF7JXL#{$Z0rJuVfa(YOrY_ikAN|lOb{Ux?<lT-zV;&peEZ3)5m`3+i6sL3l=!qx-jH<$2?DqMq!#sp}K{B1vf=>tEvw&3uq;RBN_~4Y_q(j7IHQKXH!#~mz@fsD%<H}7}5r{YyKysJ>&`jGFF)3$eU!yTAUe2~b@o#R4x|DRcWR*Hf&j$^(t5hXTxod0Whe_C@2UV(y8?IRRF|v%7o=NY`Kp03IbH%LRZJah=2d512owwSA!s2%fpiwy<8KhZjt%ab>gOMim`(21+xek%y6Vjigo|8<Le34X8Y;7;)YecXcSDV8rD;N_4zOWx~dziI5y=c83a=4R#SPhY7ogsghVGPhUf%LcHnrdoxha=6MH$4XabhXAJ{c?Q#uxc4L=Vna$b?i&`i?KtrdHZyUasaLVbq^E5?_aO1UgopT0k^S)+)tvl@6t?Y4*)&J#4n&RatfnhL?|FRoC?V*Vg9i|jP2xT3ARJgAA00{u?>Zo{*LS3gupBOicem3Yh2u>aM<bl6)B@8XwpkRt+X!cc1690<y_m`8)Y*80!Es>1!yx=gj;+*=juhA`?rkg{iu#NDX$^VyIC9x-Dq$`?)nOM*CEu<MaPc3mZRkjIEE0RBF|%iG?oB5V`CMUl$8c9yoplGjRo7yiibCw`?@0COs^Rb4SoC9Tj}}>3aA1R+#i}hr6dUhfV2ovdkG-=nB;T6fXqip6gin$chx9Xm7{oFGoKUY>6ka9pv*apmHkyhXLjg?O@7I4$7WVu1-dQo20ccI!xNSqoIE35C7LBXnH_bp$992+vm+l&Q!7Q1D&=JKO(47SjWJUtb*H`mg-PM@Zt<N60pp#SgI$dzMuSn4kFTm6BFmV48TTDg7__i$%Bb>Up^lEUj!Y7{R5Qn+7i?~5bAM=Vm|guZnH!P?<_0uUPv%&CTe0-ufIj~;e>O80^S}9jX+?qa5G_E$271Gsn1O?9;Q)sjK=D8rdnCB|rvXRer!nv`3|{zNrfPhC5%N?l0RA6rIRXdl04kB`bShu_Aij8KkbhP^LH+`$WjH9XzUMyJg>#5(sz?uk<1FBqc>Aecy!&ncg1_FsAT1HEn){;R+FBK%R!hv6@5m=oTCAd(gFpiWzS1nWx<<oo<{u!RJ2VdFgWK)&ok|xOvmPVajFX~kL<GL58Hap~RkRy%#qEjqV^K6YKcsG#NMx58$m{X0Dgi18qP+wRe4+|5hcq(kc=~<>M3Qo$)4lx!HsGsf;&3(nu`3eUYMib;a;3a<I;7}-aHL`N4P_Mz@+)1Q?{@rRPQnH<`1`_kftT=J_IYi~jxuOuB2rnR<bCqd6Nv$mGjVlLS6$>><%^S`FL04ViDPZ&Y;elJ*D8|Udx)gXP%~jyf6^J0E8JJ%t=-kp-{7fOnQ9h>A`O8$trB5Hk+qVBBC6DpUDnPyhEtEHyk_HSE%>lbXd+EZfCC<|`8AZe%?d$=dpbJ%UcOQWbQo;HkGbugvxksz*Oy=YS^s!f%>yy|{r5?^u=W^|)r|dG{ChPka>nXgWkliPhp%A+<gu6I#iZ&Zq!g@6j@W$7l#Y^c9}QfoBQ#%DN566pc9)*SRHC!|BAfinmH#-%W`{TPK-YJrLaGF(H}DW?Qef5O(p^sa?Cp?I`{*MyTb7ak7?%Uq^#49+GLlj^kgZ7_Ec2OL4}IKh^#ut?sD*R^V1izwet%nB43DcKH?X!&E=^M#HT_$QQ41UDTT$D&|3#uU{54r*eR(M#qV@^-f*$*U8dK$_0RU=Z_7pemu=L;5g?3-xq2|Km(WOOis=f{E)nZQ<6r_MaYOX(bBsab=3s_{4RfF`4HE6hMDbN$JHXLFW&ZTOl)lkFy!XXbrS6pZ#DYjxn0Hf=^8HZ5^G%+`*7QOB8W8NH~<@xSfV*Rz3$X6Uf`C!fFOzAvcAEles4uEc2>TC98KpqBOjsvbd>WbzU8Ypzs>Ed8ECq-bx=LS$uL{oGH1aGF9T~bRP5)j6Dd9N{qG38{$&=uRSltBN-#nFAAXYeZVYG5r;)NVy=uy}v>0b*8PJR6``_6Gg7GdnbW%lo^SqenEAAa`xTJ7pGbBXz%QxcWgIucCbh7B*X4DAHU@vFq)>h^mQ_l&#bF-2Fr5e^h_5=%kbqYZ*R-u~N6CIzVd*eBzfyA9!TQ9^PLo`=r)0oQh}rJHNIawqA!6^|6g+Tt2k8G`eijaxnOss$UN?)XMFBShAhU__`GwrT$WrijKaqQ`-lGnsKnD)b~}I-+KmqROUkHVr_m*FMC_(Nvt@kY!*pL2Q<8B6gIYZ$Ntks)PT+FrjZ}b((z1A<%;}H4NBpbl~!n~P9PV5X?&tapR~=O0zTS6Y`+YLY_KudeMSnR_zwN|D}&O^C`lQA$N|mU9zv|}9_=+v1LB$Z_RC0)87^$I!WgxP8h$_>OFZ<|oYWN3&3fja?NF_)pbulQF259EQO>`p!5l6GK6K)HRHci1C2^h%Z4@Zd%(iFWL4{i7)o4f4c^QL=+3*3cpBk21CB*shQ%ItqNP?cwJVyLXm{RxN2tO#4`3+-tsCze<16s7^BueM~tZ^Q-KT~o^Qa9s^E8WYG;J1(rpQ%Wj*UiFDtH)}%Vd4hoT1+mNBe#0q77lX1@J+y~8R0@_&R5P(i&E8xRbWKXmrqxHYrUm;W=5BpV0a_8kflHThP2qJ9-?~AE3+~ATAJ?`S&_8w!0Q=n_1uzz2X^W)eBULy4S0UXI?a{6&}m+oA0m^>%lSM4lb46X(KHWG;b|qxZ#I50q8)fzBir*wKvsj{sRZTMv>8vN6}N6Z)@e3sms`TYUlEp;&E!}27Ej#M`6V^5?%>Z!Jn?Yj5LSWrwYoGk6`=<?Z<FYC6K8{%8**<XE<D%wTxHjl%XLJFlQ}wU1~c&ixv6j|c>_Qohb4hF7PNfw>P0FnY8-O$jwb`cCGS{YSaD}^8Y|5Es`NtR`cn)_01CHwLPk>%1BBHA3d0~IMzGWrwE?`bv$Z>q-oUqRa9DXBw;6U34CIAyhrPA`mh|eXElO`-cu5XNb5tsguf&{Uk=>hiMzBAPB;xF*^r!S?L4TG^0u%xm0zWUv$$7Fa2Is|twQz2UPwo_Ur5N##j=j`7xysn-Nt{ne5eTh*KJ2MftM@>n>Q+$j2NBDY;Wkpf6{EE0urDkFTE12+H$}R5rL2|ZoKc}`c|6b~{h8{(Lk2yV;9QNQQHWzm#lv|tFgLo~=(0waH&Cb*v&GImk(LyrP}m0QfvlJ>hN)Ceg{3@7L?F;d<jF=Z<%38HBZYvZO7L->$kj?%mB=gQO0FF!m?fCYuIpu&i9w72xeKz|vw?B&pvApzXxY`sBEJ<g7vQ*|IOke(*pt^`9F)F{)?2p5_wv+#`P4SxDQQ4*B+tl>v#};F6ip)h-?Z%c?b0E1@9Vm^g{_W@vLu3GDN-4DTVu#v0GC?3(j8jRIua?+UXSyE+qp;gWX00K;f#D*bgmGGeQt>5S|H$N4i+jH=#5<NW4Y@<ykeHSV$fA_hp))8vc8tbldVXBhYd&|>F<&*i8Cw)pp=+|vyruy<`{+gDK+S4giR@~XylZI97FJewQ|v0!_~H~iAV%G0o0oG&xavw#zOa6!9okUoDjayn<YcWhq_L7n@S?glC(x=oJdkUM?4wsGU?qBUh&EjaXfk^L`<a-A<qP<^iHSC#9eIUP%zAi3m@>>F?YnbMYdR$M<hc@kuZx1=ErfDFJFr{M3e{-f?2LKVH{=}v99);acAG_V(fZj#9U1K%DphhDYru(&tdL@j#?aN0^N&@Z?=@^;>(x$vN+c)XTo8i)~<+S<T@<J>EL@^*!!fI6Oj|2-}=R$`WGJ<VxUDmk5<D6EJnyUIDCWSJ()Y8M24>xakwOS6!&a*j;qG~`FbwYNoxM~H`V3QInmYdVkh#|h$!W-+uZW7PO!#uR}ePFQ;kzXfL3nAlVyxVJep0?8CjN+fieItsQ|K@SyurO*C(h9vz+_~`5w=MVx2PXHR!uwE(#E*=9&VZ07O!wJ9-`t5Gq~+G90$f*wUx{_!jm@38jThZGYEB0D;T^D=QfTw!O+aA&u2a>hpbel<(9=2<x;n$_d}T_uN#@6v2V{7-7;aYlM(Goz&L1-2MKxVfC-Qp@VGLu}+uu>9qV5#&_xV=T`}%r4&wDXTL{C<!9z^WDE((Xf6RRj}n~?4{0RE_lGmq=B7>QoYm5Y)%J|m)++6c(Y9r2DU|YUoK;GXvc6mQn$dU+Eha~3;m0YNex1@`tX#bzl`vBIF*aq5XDkK-kdF=wh=>l8DCGb4+tNv;L)hQ`6HXZ;r4YVtDIw(=zt)BoR&RHIYpZ+-XMOk$Ihy}X1T=6A$e8%(kl=Lc%XjbYhc?!)*3Rx~VXd*f|Kopbp3>VwI&G{zDaW@lPHW?wZez2{>Gfr#vSuDe$l)0*Xe`zfaW3{sJpba8se7qT8cCpbHB#yExb{DBSDhCrFO#}Yvo3eBPUbHCVq%=tNZn?)31ML@H#KexLuV*K9j;=8g0g=?|I5%p{iG~6rj&ZIrJIOG9<Mo}`}`IvgeWP^3PK+e5+9riLU4r^^*{1Q$3u=Z*zxFGs1Zum=`dU@I!JLcGAWcc1gbT13l<?1PT49SATj<|3SLFZW17@$o1kfy_SO1e3vLj^kTF@!(Ao`+L<cNJ*NRem{TaVnSS5tr(M~%%N}rQ{!`aqr(<%FHyZq?x(qn~G`p+rnr^u*vm$usa|1`R#aY7g&oGxj%?RTd>A(S4yO)F=OO=&}){js`jf1k7~H#?=jtx~?U^B*<}D@#@m?R4q%W%Md%eYf)aZDsi$E3K5Lwf!A43t_F(Y1=qsjP30uBDQeKc1nHL`O{NmTzyWLZkyV+R9YHaLfX>bdTdFv+V;JryX~j+{Uwz!zG>RG^QCmy?k)d)mW<wMw|wgkYo*qDx9$G-`WPyE^}$hqi05%%2zRpjz<h5X@G(O3(YaV$DmeGHF&U4sI21Brm5cAfbzs~CMuoZi#ktUl7lNsS;@4<hF8{7_@PNzM!h~_Yl(#W1XaFO7yZgmKdmYEa?}<^dDt#%x-W3<d#g=;sp?8#&PF@Z;Fnkh#=pga&L4s3agocy=DS>w}l>GLcs-H+7x48`w*me3oofx(TP_o)Ex?@x>N(UXg_b(4>1o)x3dr>DwJrCEsVgcadbh;zgb(!?D!ij<Lk!ia(d(&;@I>LFy)Ss12R)db(=%A$`Rf<L^<-`e=rkgUkixT2AnibqgXjkcJ+NUISpJoIF2wSU&v4MQ(Sd$bx0m6okfoTjlX>5#k@EgAN-U1HN#%Qgf!sP3#8a=)t&C^^$Dkm@}OjH~@UJ0qNiAvM7T&|&D2e7MzNv;cY&F8Sry&gz&hWci{>S%Qbr**zeoU0VxOpN~QWKBzVj~x4(_V>nRw6JMLqYKcaE1?utrSM56#ZqP_2hBX(K+Wap8?3pSXHsP;l8Tee)0zrQ0~w7J5V;uRhvE+kW%T*1WS!T*h>nidNfFRsmVztDr%T>U0Sxxhq6xtcbkVuERQf=y5qTmEIYZ!K80#Z@_iFb}?Zhim#w1r>tb7+2Qbszh@pk-rkl0+@Ycgfr_dXI|7rVSVC(GrW;D}%x&VM%qq&^LO9ACX|$#ty0Hxm)@N?cKKl`9f?RyI=El757;%Eu{S!hV<t*&%%W{Ly|H4QVvGDel*Yad9tHErl~p`Bc|aS*)_GOKKoWppOf3ja`^P?#I{ty1PD(iPI<qLg$s7w_0Z56_@C=$*pDh6ar;5tJYd;jf4n})>v+d4x>OW6iQ^Zd5`ZH6Wrf7)wJ2rNEIKH$WuGxoH>KfsHvn(othdma<+4LIwjs8XCeq5pQlh+j9@?JOn>U#H+Z7YO|>?xkWlhB<dmg2zi#Y=CLSr}bDLlT=>;HfLV;rlr}`iu7%7=V9td?1p#)?pgq#w?ciw*npW&$V7<wfd0RSKo5G0d802~?*$b|B6I2_KBC?D(t6rzX|%8x|EXdM=oqA7?)EMy=e1`!|-0|5b=0FNb@oCI{el=&oY6ya;Aqgi8ZSFBgsBw-6k`$t=T%|aP#oPK*@Ism|*Y)m~RRg=nr?T7u(WI!{OWtI5JS((1ND^8Wv163EXQEk0d+Mhc-{}_fX;Qkm{6Ri7z-9^h|Hg^cFp8XS_C*hy=0g1gqJL7;eBAaVB=-1e=_qrei)RhxW{0xgp_~r?HFsU0(;kjf$S_n71xl4m#w!?HV08Y6-7%m7DazjM1T}^JUadfvKX<3H!KZzV|DQa+y!;)y-iLNi8rJNITSgK{EWoooY4%pwao?(0#%dQZi@8T6j%Z4c1dWc(^@6fKOsSP+6JykB3;GDr!mPN8@SPR0le+|PD*%P?qK~m%;im~3~S}DXb=iflRlqXtEZku~vgye|j0qVOuVCqu##}&Z-R0RM#PQOm%`r<(8Tj_C+qEXs_j0kcU1;NplRf<B!i2b(!g~#PV%kvSn87XwXC2K-Z;Eh_7B&L4Xj(WN>54a3hQemy2r~EdF(ja0Ec+yp>Yr+%ys%XktBwoo%Rm~DC1OmE)AaFhLag3c(BT0oCqs1wJ=9pK?UR9IVAL_2#<~>q0(&=OeLdAJr3ixJ4KMDK)XrTn|EL7yZfSUkdVJh`l=hoHl8u}c<vbO&X`iupoENBUDw5oG-yjnR*ZKco&)~4bde}7w9&QPvz2XDXx%g)c;L2f8Af%fSVl228^8}9KQU8KW1MtR5>WrESmx0ilvJXB<2oZSR#v&K}mBk34o1a0-CY8n+;`f4BUR*&f5FE%W3Ld5>?4Ui<my^lxW4M|%%Y9Pe0Mlupp=Ks8b`jQQAfI-|L7-%6>*py+(SqCJCV9DQG1J@A$A)}3R+Tpm0HULag&j4ptdzX$$xp?)JI*u7q%b^1osO5Af{nBO9vS#33UM!TT28FSVV&=OGrcx>=OxSAXA;v-ssPyJ7BvF7t2dHIdQ$&Z1h$SXYE&ak1Ka2wDLFkcScv+1d#psZMKOb2bzH;0SBl|**E25bj3V%mZADZ43#JumT>w*v@VI0LyA653@rQWZX2$uY>oee<;Ijk`~Yl+;rB2<#5_uptO7<42}^Sl??tA<#D^O-@-r=THqSSoIA;@?+$`8%e<bDwr{OT)+CvA9_f-F~KsvZqgLX`BKrveRA4@{8($Fw%MhDF_>S8OYpIICsO6pY{z1UU{P++3T&;MA`q)vaz};3Apu3wC2|sl=JO$jz%UdS(=^_2O3ESb*=jv1yGtA2+>!1N!yye$s8$h&jA*VTqd><dK&6FEr47mZ1S~dN5lxS=s1N=0l<vmJAcwA%B?d)sSO&{qCce9NfB=a?G+}Uwy|^04x<rsE-C~K#*h)xrs8iGAX)%`pq;?C00Or&<7YGm7BK92<g18P^B5lasvK_}t>1g;SzH4<@fU#{CRkkmx07&RSW#7{^JgIUGhuMv+JR)(M!00Sp4K7@7VyhzY-k{&NGB;)fm(Q9$eH#ol{=N}k}>w`9g*bRIV*IJaMmkHu}DlTH3|eW0cAmmqO1tC!x~yI`Tt<S?r9;W6+kc{pN+Zw@XYaf_(g1M!7rC0BR)SE)Q+BK%$O-=MSD@1SMifURZ=N(c&;+N+-6L{)mXrVpFaL=Z53`Kc3hpfEZ5K|6Ph@>Y~-E5t<7)ntn6Ki779YG?o%;Y|NY-v$SgByiTmKfx_YXP3(HtnPmi%W5DajG(uHavn?ra2zW`W26%2Q)@+kEahIS#;2*uI{x23Vh*CvHWBZ$e1-vCE!Gxu?zg*oOzqyTWYXk;Xtq$Hy~l~x{i6CZV7tfUz?TliMO+j&bMK~Q7A&b2sJtgUism8i~I&t)olS>!!I>eW<tV*aiY9LR2KEeZOdX+vJT5Mkb}v8JkZpf``?v$YO1CPYi%T3jK%q;Sr&To|Rzh_b6}gzOF>OCmmAy?e-BN|FO(0qL%eBcO=0UXE==KW?<$FJR+B#sL|*yC3u4-760qx1I%I_qRG4`R-kUKm$<B(_0i$$E+t3WR*o&$XR@fyx@p8@$D(~bOTqhCLwe=OLR3Q5Xo@?!*Dmw&V)vp5w>??@Uu{AlVt6rjh<+3G0+)OLcbQ;E413pC_xYByoQ9ygm-Zh|EM;JaNE?E*omj%cGnX+;K+6F%O>hNrG#|RKuDM-aS<KCz_vm2gZ+)nQVM54(}K_^UYF_~U!c>0t<V(wLOOamYKsPfnqjq>3E*|fY)HK7*cKaLi3@%LbzqXOz6o$&SnB=0iw-Z$DF-rGyv`LP(*+iuPX+!CgKnH$-bMc$pgqvn3pQK*J_4;$34=oqM461K0e^+XsyhbX*lI?u5NVI$lt+DFk@Lq}U6Qh;dxVk%17Bt#IqlXRb04<DAW<mELhb7E_+Wt8;w)uq|AL_(C)Ve&*T7c$){*ZLz<-Qlu0|xv8r>PuZWT}y{UFrOX;4_-DKOC8xK9P}S9TZQP^DXQw;u*{B_TyHKt7CA8#h#H_6Y@vntA`4L<Jn9{i4LDKUkDeh%&4viXz=QQ|qBHNNCD|Q<cmF$ob<V{b>Kay@RLjw>D|z|2ts3f|Z93`H!yvSC7@TsE0O#?$@;0Tw!d*N?wr|D8i3?+%)pqcFtn)q8pl(#}$&|Dfe4c+IqVHD+wPj!ueR(Ld)VVLy{eAw+I`J>*rY8(s)i@8;rkRtS<e!N)$sgFfpAL<xsdTgr7TWYVpYpaLM?<*Ih4RtIVE4_&P?Hw<(fNpERoyHC7<Ir^~wvi|>6YvYWLWUI?1!)()9&b}N-tGdfE$t2~CV0HrS-^uR$j;{}%ecwE>Gsx<ZEA!^EVi{MQm$OLs4n9@qP1>R(1Nr@ddxP*XRE~Uqo{rArZZMo3vn=5N7uqi6vO(-e(Cn51wM1t-OZ}{sz!lo(;@uO%xP}Z<bC<Yq+zv(=(+~UaD<^?_IgI~$g{bU5oJ>vW_+}8n(D%DfNmbQxIU2)~Jd4dlqx;mWs>=21&9PMp}eRHo>l*)TX10Pf*WnViw2DDfX-NIqLO0XG`(+L~5`#;6l=K8AW;`_$sMyrGg-3~Bc_fZK*Kv+-UUP&_<Lzuxu_68AGER|hz%ptXvi_%CW22=AeX-S>NcWY}Xk6A!!!`S=(IrIguMK_ynj@Yt5^bD;%$$=06#BfHj2+q0baOc~`XBbf418m{O<yN#3VEtk;Nd`7lAGmF4cyZY9Nd}9!65wpFdr14PGPAFFjWN?#eHb=lz<iGE-xqnqb~ArpvII4lH_cVJk!1E6SdveKcu;5PRH~Dpj2WqCcvy8HQo_gT!B31CQ~r^A(HYt=iY#z8Cv%StE$2)ITI2(kO>V<yuYzu4qKDLiUF&CYZ*a^A+x2uRys4STRMUX8O*1`vXXTwN^{7!cMk)Ndq0%%nEZ+Oj-mct6HBAQWvZ0<a2A7@=7kujDWH*0K=_1g#C*Qo?`Nr9qK|j188NI8+#d!g-sU*t6Ok<iv_&$JsDmqo;fetC-^RTP|4-)9zUNqcp<o3cr*3O$3#qbS}>EuZ2<kX=+4iNZ627#_#D%8O<)qP;YW*jUW_`plnSyGUQ$D1uscwmt@1KGt!63a-8&4RItB~)-Fnk}Qvk(@Arg)2)pFEdq;W;xlF=QmNQdpnahO0fa?R~6?D;A1j7er<@-*%88hV8*jIA@IKq1m(uU;8dmb!0w#+gI5=gbxax{p+c_=#Pg&@$nF9F&(@PoaIh%fQ-H(<FzM&OTmeEfXcL9llkvitOp<nVg}uVsLg;I;7ES+!9+Y0Ih{T2&NOmDqfcP@-^h2;l1oPD>N1Vb9-N<%nXoRGxqPwUbY5oVgc6f(xJcDUI!e;bvJ>)D(z?1KzTRZ4R(gBT`GPVT)&-D^Q@OJYrL`@!v8Y{f#K*QWxhSNU606)6v$Hd>E;>8W6>t^}EA0`JFz)TMLg!ziS8h56&TTVj$d+HF4z(sYo!q8Ay=uLu<kAZSHrI=u;a&o52WV?D<*M|v7!$L?oODs{+1%CV-ETF&*-9Q$=Z3$avl~xzb$rQU~V_H>O-?LMlPkA7|tzMAd{eteCycOHN%ZB6><I2V&ZEgp@5t>Oo5whaYyS&b9uObyCTX=rvCV*@g(=e{NGBLy&h2N|$z>k;$e$#ArZN@*keLw5sx+wH<00$6$ovbMy7wNPKCo>?DXsol6Ab=R=TL474nA&}>`dO68eIdyjuMC}-a{z}F<~LG21r2EkiQdz*-@+$DQ>7=i%TIcualoZ)HLl9NHUNt)D8eZZUf7nQ&KP2Le`Cpzj9!_x$ua1UV=!!l1VJH_qktP51Ek155W_zKaQ|5fPZYLpDcB=F_|#---yo&3qeNeDT1+r}VH3{-47=p)_Tyg0j<n<!_(|$sbl~n>ipe{SpQ&i2w=~S@Klwd5K`q#0bB{OO6t)S^yT%i7r04pmZ&}X8FlEo8M0P^jH6s{_iYIj2$}YCQMUhF&SbLBFccKuSOG>vA9FIG#+*5KPM9AEK)}lG835A{R5&m?Nz-BZ=J8Q05GR#fT^#26{^oh0xF`2t27&_o~E&A>a#*mnKTEa!*V2%T?fkXDc_p+4Or2<)K$GB`*#u>r!(X))pzC?JBA`4#tp-SL42JsLDl0GnMA=YKiS%F-oYFN6(N>@)+Tyv9tfBgU`SKmLhKkZdAf%!8NZY-S$(F|_^bsVHbh@1UPUH^oK4EN!lZ%kJSGt77oaP5{Eo`{css|c|0JsZ#b?*&>Ybj4q0$oN*P^Qbcp<^u(!Yh;;*_sA!Q<=+Mfiwb;?BezgCF&z~lllPD-Im8YIREUDa!4=k6J3hvZM~0M;j=V3@zzF6d05iri`s?<L+W^Za5IeAnA?(FE5>(+{sd2@In=Cz4%d*x5WKRX6QdcN(m^Um@4PJoQ?2-c`FUv`4h36F#U$;IqsrljA5IB*otIXhjuPG;Huu_V|{f;;<wcE0(_UwM4Yt+**xu7VTi^RhP3Fh*!q)>DQ-2gQi)ychT=_@ffBY@eg0Er~*0kS#6(kp_ws9ifa=Vs%J4|aO$j3>C|V)Sr6`vvjcGY14Y;Y=#f;GJq90xS~D&SHw40NC=zP{ZVm1l+bTSsup2BA631A+RiXO>})X!UAV>hxz>DN@L%`k%?~-Zv;l}ILKWg+YUKHUiUmwln$M{K-%0YNV93hBDQLJvf-c75ODC{AT)Uc^{RD-9&jpih>UEX*&ENAMiE;-w%OZM#o_U9W7)s2u2*IRbADIXX1}jK9OT$WBwf1@8F<l6w(GUch`UL;Q<G?n&3gq<#kGC|E&D)1T2e`BX%vL2hGO+65zj#IU>VWZN}wHmjr-$#PcLhwvPLOMCEKTi7-)ecdKn6jA&71VTBE<QLb7~9)1Ik(KnjD-W#OrYu@vO4^<7bCaF(kqoQM13Xh9fO0t*aGYD5`~L6hP<ikz<Cs|hBunzQKTDS!Qw&nUq#6YCuc9uRvHfn9ZUdI##43^C3Hxply6;8ioOPk-yv8|;1Rn!k8Z2Mk~}%sUAfVZ?FHfu&KvKp4KonW^ylQuEY>n&R((nry?=1DWVzU?&27ba5$x*m+a~-C7!T#fV9JZwp1)_R^T?&&x%K#qfp!WpSS+AjWT_0F5dEIsV>QkG4n-y*=q2{-;%RybazD-m*+)Lu`<l^kTPAyAUTekyA4kytlrxD=GS2Z#H4x#wMQ^dAGTv#b<6dtkZHJ{l8DsK2|{FF`&md<nWoW%w6N`6}TRx5J&2I3?6?__j*>BnZ`e@L&H0p4ZZ-$c|*C%@!+`rOZmu?$f566IMsGiv~@JF9-hR`*Y(eM0OxX&HG(T1vQiIZUp$bGG`2=;(d!h##t1XEW2Pq|6)miA+Z}-4){L#e<A;i5%*;YAc3@}4d?6+B4oy#p?Sri92NVAlQoe7MS{MjPL`}`s!3B}}?<r7e<Jw{^Auf*)elBxo+n6@a9<N`%CS!oSm>0Q!dPntDv;gWL{hjGs2czjHlQ4K|yLW?YxzP4x>B=N)YnN0EPDyFSLu{XMN$UL`CIpb0nh*LSTR;gwI$Kc~<~b5;sIZ)oyqKjEOjZ|>FQ$}lM1V0pW_s#pM5ZqWJRmc5fa4#*0Fe)>i=6W*cQb(m5#rZF9x0%HXytfv0sm-Pm8I+_quV^R;&gn!B2eY)1%8r3y2Z=3eBD?|y<WICQ08C{xDRyA#wB<dSUD22-70U;Y=CT#8>}ME6zHz<8lr*$@dWjV_Mwym{qOIR+xS6k9Zs`?2hBA`hl2s^9J)$F$1G`oDrbU!7$suN1UM?)n{-bNE(&2dp=&jfmcZ?!pnb6gV#!~S)|!TmDYdI$NC{c_WW?50GR9hIhyBfXi?*=d+<QQtdT$D28B~P8YTv>f2%%fiXJK}Mt>((gY7@OraR21xdFuElDy8-)8tlJdvhChh#pbr%Nrmm3Ibw*OJ^FpQ7;%AaqE;a}(OJKAS{)7p9klS{AKJ~xw@=;&$Cl}f+lgH-v?5ihi7ME6ah1t+D>}!;BJkkQDTbLXr28FtB@p9os<GGKBM$m!1Ey;~N0$inoCO@8l8y!Eu{}KculMy3a(*%gV7?{l_lLpEZMBW+^OggBYtr^KaDR>w_rC7?7=G?BkO6>BmppnsWd=w;RM3x=2|H-DB>v9P!M5?vb-n6REc-$0qNz4+o)~Gs1G}>*1#>^R+&Q7QyoP`&&{Y;n96CX~0x>l7J;+YE4}wG=b~E$U`H*~o*J2z2?eb7YJd8D%X+Z!Wmfp7R>kDq#e%K8MXoOKRWW6+FnqH~}OC+a&Ny%i211?s3v3VqD;xaiep8vO!;krjUxyP;?XAGD4Se+#~%0tIdRWl+uA#-yyO=fusRPZ7kGWA?mMW;z0+VDZ>TQAO=729f%{D#ca$W7Q}L>S2iRs*u4JZX1`@fI<9d(Il7p`4)Z4THo7PLEq@`Rul$QDuc7t%=e4hW*H+-v*|jHUPEgf!`o!8l8CTxkh$c!tetUGA)EMxwGy2n*n*COdWDHixDDcD{QHjimi$+xF?qwD1RH++wP}0^yEsj9jWuD^BppSh+Z1T(URp{EdFymFht~(dQ&+fxU-ljsHBF6_5Y9h<l-N>v48CUcV3}RwV&+E7f9ceG~-WUK|tD#G<}{>Pk7bm=#MX19e|NI{Q|_JRF2-_UdqX_Z0^N1(ooNh&0XAeBPJOIk_+w70a`%>nWap{6?z%q@@5;?$EOm((C*@)Z)Xp}G_3OFfVFfHK>16O@6tWfT#^(_@)gWIiVF_J{Q<oM9))A39Hho&eY7c~aU>CwTB1I1aDOdVpM=xHjAJm}Iw(zC+BF^$KFh1p-^OAE$nHmrHiKW;b@c`d(~))(a<KEx%xD6?6YL#e95RuME=NhBkhtN<Yp{}iO;hba$nli3@G`LDLh+36OTUVJ+|aHhLS8A^BzhTbfDhg$v6`4)S3z{d5fn`o{u-d8+P`3tut9kfj@3POnCK3_-0o4JX|+sSx7AmbgEQ3f1G`FNF2mdWPXI_J+U;Aze+h<#-5${QBQX;`RGYm(5Pxq*CFSDjU$Y{W5~?Fm(4&f=_SYJ~s~ogx>=RYyK{wwq?IValK9HmppZDdrXrf8r@9_OuQ_04#RReNvLK<KbIfo0$N=xZnZd;FHnGkVbx#cwXU1d3CpM)I-iq~aczXX-!#~{u~u%{gK`!4pYnOvctT5ko}*9bSb{dHv+q@HiCY~k(OSRY>SBz}GnzQPjnVyzAo`N*jX9J-W-B+GHSremIrUozZ;33_5c+EHv+`$T)GXfMBA9|LFxTZ^J`AxeRTOJrBx3>8Oe@(f-2UnLHX1cf>dpJwro)KD<L%+MyarmV(5ACVh$KHB(1D%yPL{DOP|=ZiSr58ZWC1DjFo^KZ0YU87E@FULQzl#3}~--bY+3<$y3)kU!&h>zjYv8)*n(62K_t`MZwAB2WMrE<!RG-X&K%uGyS3_ho4J2>c^x58;{9mJuBc##R8u^b>fPkkOTS@&1HpqwHB`eXf6Tei#jWFM#V(@?SFCJ9$)W#`-^s$V;JWyS}7h4}wkLp|1-|M=Rd7}N*MIZ4<t)P-Ef)jkC(=_js^B}vAH&ROk6c~mfoS}El}8_{X@i(bi-z@VN(Fn<FF_$G$Wz$)AlF@crvEd=eA`6ConhEKhNx4nxDC(pG+@7rPUVN$G7dMX<iNse*+F6GjU(fre;)h6bgTG98d%QowB-Yl6eQostQP)}BXLq^kN03x|c3l;*qkqI=_%yPMla=_ZH8@bDZPe?i)ZMd@BpRWl|J557;*7B7F08n_5LG=?G@E8Qr9VEr*trVqcS;s@kjW<=D8g1ncFDMAG`~!6Mlc-@{(mHmBI+czkzFg*zfA_o3)%?kq-?mX=@$K&0%QpS62wV95J7*Gnx2_++nRhN`wAU_&zLxMCjIU&f{gqyz0x+Tby->4IL%<F;c==(EUDhJ@SE`}gx^P3USj-#rtMZ@`eRJK1NWMxX9|FEi+fwj|<katdLsz!8G%95?L1O5~2xDkWzvJa<8DGXqRb81Z4mHdowU{pdJ<%{bEWfbyR^kJ$ZaEO3Bmu*<mV!w`Lt*VJD^dZl603n+-tE9M9LozY9y)!7lxqCC;aip{KoP7yek-MqLTm}_==d3-U|e%cG&8PjRs3TV1a8cRA^Ql>>pJVQ!0|qt2$E5R`hWR+wqW86hW@cGZHJfpV|nRBK$j>GY}L1WJ2*gDn>PS<f)=&!%<xL9^V1LbYHNyzcAs3R3acS8Z<VSOi`Ru3E)xW#=nk2X)4gnmu{@&?6p29`W*q;uysL8QZ}K_2#{#4R#brGkQ**D{XvTrr^)YrVObS`2e$oKM8Q26c8_d@cxXtQ}1xq1T%;`s3c2crU_%I+?)HHYN=9j0_N!HPw>9Pg@XoyZUXSdi;1w^0_*WcZ=GsaLa4JQLd#sWw9xr^nbIp~cn%K5-oQak#gLAX#y;c|B7iwykDLMH<nTWsB{DN(Ssg8h6OsHNFt2?R>sa2>Bv^+|ztvQnv$-cP+sX5d5pR{59r3;;3a(pV_L7VIsIP3D%|Jc9q=fIlGL9%u?tB8y;Q!50Qqw)`xrKoJG-PNaqFow7t5O9BIG)q5R=RSVv`4d__D#U8OT35B<{<}{@dSN1dFHMGyxzv$SoLjJr<Trk2OKWuuG0m6NNYEGZ1?x~|^XO2hh_eR?D&zS-tYv-xO$~lF0+2>;z<pz1lg!Fd5MpQc@^u{>xV<z_Ub~qp3Qv72lbw<ItV03jueQndned}U@p;ZdVfvG93R*9Ig4HuTwjejSGv#PSgSc0Weu=d|bUOMJzfVfM<lYS3|Ckm4;(}D)2BOXd+2T8oL!k!`Z_0m16^DKdY3Z3jb6A_K^Nnm{(&Q{Zjt{+iO&UB5ZWN{F>>fZJ$+```!7dEu5xn4Lq-Qp!+8)XO2AUS924U7ZPh6A(!4fW0g-WAbbVR8yN*KS;OKEuWqf=q)2pDr>ylf;pw2h}X4hN3hXBP`|DPlbm(ZPgv`OrMIcZhIV(A&tBPH|hv}>DQdv`~Bc1*>M8GTj=7o7ixtSX$LZ-&&~Fx1ATuUY6hWItF9_V`D?I+a)Z-jF*pBE1l*(_Kq_iz4kune<c-v-89;vI<z~_V6;hoLN6lsTzRbSmQd)3LcT}yb#BqZDRIZSKWS7avxW9NKDWysP&aO8=w$a`pHUfK3UfJ9)0`OzBqA3RinzMO|*oj07hc`4A6h{%j^zsBy&Gvxllx&Bx$zF2=BqI)12Y-h#d!_OjDa_Wp>4J_1Tp6^)<)-~{%gIkV&U&2uO`(8|+2}B^>txFNd4BqM_Q-1e>vJ^5BMVxRyJGtEw#lKi_39FgV%o_ls<<NaQAN5D*N*WqRua(pcIrfuGE&ygd#05H0v714s8Uz>+;Gt~6WZh7kMk!1$omRIq+wjy$y6D&N9P@8V<2dYCGV7AXg_y0CdRK2QvUXb!X^`f>QSIU-)%2#XW~djn<1)OGPw`03pVP*YS9rZYGBE&zSqqC96EjQNk;DCCl0FezD^i*rE>O<0GE*ia-m@|7C+tXWyavo0k2qZ(xsQVaiRd4oz=mYg1P!Gh~v*jDx2C=hav~$X3D7rvzwNvE$zk_lk_va)Ha!@<?Q_teIO*e<1$Gf2z<mfee8B|`etOWhBEgA@<>bU7Dm=rS$w%SCF?xH$`M??S%ls#$zGT=?`Y$R0Sdu(a}je4?qU8M=VLUl<m2aPlow{yc=lGrM*5<Uiiw$euo1Lt1r{GYT0e0Dcf#}oIp<69A^LvJd~DF<#(_}zk;517A|0AV^2a&n4!uZu33Xy)OsrEBd=oCRq>)}w%meqnmz-r8vjLc(sZo{`nesSf9qkzh<{Lw2rfycv%m5Bb&?gr6iaduMS3~SMuVCp`hMKh++BPhbrqi^49|~}fho5--v-P_s`6)(VPm~yDDDzx_kkiK3(?{@A6S0Sx?(D2V(XebLw!%;T&(i6fS$$k`xwAAJaQ~am-0vPqWrzm^v(Oi07Tn?W8P095483rR$RLi!<S$kjd719;8rWpayRb-lqbb%+EW&#|LD-UOGdGTzlkj!X)d5dfDHVzUlsbyQ^*^%@diQKO*m4x>9mguNPjJ&>#e->yW<Zy29SMty@tM8L_@E~){xG6au5p+AJUf-oy|c`0X&)ubhX;qJ3Bz+XvTU#;uS247<bG{l7F3r&S&CJ{hA>uHc`nKWnf{V9hbD&aK$rw-=-%hC?JLj}1`!`%$wHx8JY5%SICYp|ww4{Ws>7oQ>QaUDDzao%x)xfQ@~DSZFo_tp-p+MN6f$DubN)u$(SzW-!;%H1-_!P?vd|`^E59tzT7@&HjV6_03~Aq%0X}^qefbIYJ+YcOZrtck7TFI{6Z6M6PYVQp9RQQ-<x(Z=a|XTy8av<YJYmad#(%{FUjvZY2PLzx_jPb``KUBs3WW5OTi6SZTqnbf0=3)XpFk=BjBUWki;uu*F|h=rd1msH_%JjJSsjFZ_aH@H+-jag@Vw&dvC(mjabo@PMYc*WU9*Y7xR~^oWTKPL7RNg2R5V*W0}<m~<%f1gC}iEmiN+Z>9fxT~a;D>cP;>(VO3Q?oK2P6SsX^AG(#gQI7dd=tmXnwReiY=myuJiVMf+D2`H?CyQ`<jLO&Ey&4%2ZT1Bpo^|5JSOYzJ<m;iE8GXz<We&73vZ>&Bpd?@j(!n=r|4YS`nMz7S{gqsYm=k0Ja7d`iKhfC<5Kmj(PnaWC`aEgaFYH-<XK?RN80o41}8@ceufqRmBK)N=+h#-X!^R$8j&)#etn=jBE&Wmy_iY1Wo{lW|&%t*H~CVvyANiR?gBosw!lv|7rf{0F!dQzdRG{sIX9G3QYBfua4MA1d+>3D2fncO9X93?{4tpel~2Wc?(_w85^EswmRoq2cpFO@u)Ke}5K!+&<t{tGq1|r2uG@h)6WTCDAFeq?x;!O3$uiCSO`qbOX87P)x>ewVQe-g?5_Xx~DY8tD?segTkXhb`4s`uAxc~+gm5aW05n{Vp=2r=|k>%xQ3;h#InUtutLkxaw#srUaqC`@>m#NJ5MdhavIcBma75#cNoFdKtgrT-qM|>G9mm<w2b8Z6*!E-*$6roaCg4tWH3Hi(v0D~#xE%DEGMDv3kJBMWTa)9j6As^{gOu}v3!jYD$+TTKUdeYo6suByK6-S#4<k{NbkyT9z5g-%w<slq@^zT80X3~LY$PuJZ&bDxCKJUqz_`Lh3r-!5yZyqVzEJjxEuYUO06~Kv5qykv4Dnh6qmmXpUT<639cXf9n!#ez>P<odao4)lY6X`Z_j1+>%$tpa|dx91kmtnX0>yydLOQYA$$N>Z810dVG2GWiz;ZQq}4UMYD>SDt=%sy<2Cn!W{&Ii7@`mpU^1I&E#C!e4vFs6R?I1+d{L$(hY9ax|0bGQnjEDjP%Bv786`R;^awbV##FO-dSApI_@7sE;W%_LgC~Lv{!2Q|5x2uLe#EWNLgB<+4`Y9lYI7hf2cV=TXXy;#xRHMegizQ}M(M^}P~%=Z^FPzLq4t)rnTAh=k9Xo(dBiyA*<R3YEf*#Jm8!VNv4WQRA1omoK7w)2ou^c09+f&ykCL%^US<XsQn5pH^2NR>?WI&h|2W8}RNR<WYWCwwwTpYDK8SjtO!zl3YTR{h8_H~-#I)@^I9D$Z#nc-<VM@#<)CU9!uGD%1hPeC7cTVC$xQcRM*|a>H5AoKeKcj_1qCtff8Om%Fx2|vJjlT8ci-N`O#~d&DEtSn^zM$Yv9EwZY?bClV{mHm%NF)sigV2_dB4zd2Z#&m+0YyeSae@vZsOD5?sDzw%q}^8Yrq4w%8g)*b7kSP7h0)&KjDhPG?NfP}Wg)i$<%ZzGk1DgtfPh2C0KINq5?x3cGzlq-cxb)@HU|~B-y?e^*RfFpjb+mW$lX~{?P&NJ<pMb<5~vB?CLQEJ%vBiR=b!;fuB)L4lKBMCp#+R;ncp={Xj6^ee3iL}^2NrESX-aIE<VwJ3|jUlTb2*$@q;(5nNDxj$fBZjul`x;AmA`(o>X)iSC5L%#qLIqVK#N^q-KFQ@|PgZ<WrAUJ#6VOBp@T7gb^zf7rY>l#pLJ4?6DnQ<wGW*0hZg`ZN)3$1MWhNV*5m_JTvshJ;|(~zyQQh;fwJZ-1N)hqKlA9vpknd9^*jhBMlI(Vp3_&w|x|{g9k=QH7sA$1EVi-U@4viZV_oi%e9z}4(>gi+em_%Ut9HqQ7;2xcT}0j?%+ircOlM2JxqT})ltOP{pIf-@PgvWgn9r2XD8kEzSpf>5$-2@%<leFTIl3Ei?t6@d^IHDerz%JC!O|0!{9~mXr}Y0%=DP>>Wew**7C4T7s@Szb*+88O^oF&kKLOms!*1kMJ(WZ%tj#gK->S+b~0I<`|L!-A?GF1EOLl3hzbnMk&;tgPb&JsRpW*`nV<Azbun{rKH;a%m+syKFUtKWNj#Kdjl^8|zzrP)Tj$Q)Bv-QZbD=x{InzRzz&6&;ew-)i<>X!FZz5_3g!1LL4eQ=BAJnk&Wu0Mlgvc60xMdeL3Bn*J^I_olHLTTog%Gq@<gUuU_>90`0TyT!QCiiMHxOx-J&p(B6MKDGMgD@c&9Y!qW#JGChJbkRj$1le@l1h1K4g~lb&v*FaaD&Q*0?75K-y#Ie+?=5UZlPL!9Wc)9C>WX3Y}^Ojx|K{2-IZ<Pp#oqQ-CdJU=UxY;Z@`7tM8qE#5`mCo{>&#o#fX;Fx3JE#+^{SXxl=@*BoJ&(mXiZR-4k<C~Wo$lH{t12&gcQJPs5XexotpHy-J-dIh+dG-2|<&pl%v(oSemcLBBEUqhX15iBRCUtuiOI<!ofnLR7!j25E<@mh_s0i+{H^Djh0-$n_@O?2Qbbe_l?#Dw~9??2YbB>=-lRQYlMU&JpZzji`n2oqV6>5trtAv*<VHu4Vn+oR$U?@jzD{PAx<C8h4pLvCJSLl&vo8kI;AcGzlAo_9g^%r*uh38RJb-6?-rz86CZ=gXy5+b4Dac~Zgy_lNZTI_Fx-e=2=ScpVT0{q1p+klF))CX)B*{aKaWm_g;g&Qe8fL&$SHE>)Y12KsM2Gp49;%zQXh>NzKtbT@VU{U4J4oS8!QO(#uJ@6XJ8xSG46^dSDkX{0DJUSw4LF25$T5KG^@nmz>5HrTgJr>9gDi=6Z7sVHIPDccDk%;i4E#-j&eK@yWVdfU;O&~|Ac3Y3W$10VuaIf^u4mf_v2ZfW6k(ZZNQHO$Bnt99?ja<ZEM(ML(*Sl_rwJPp<nCSk9W#;0w~(woHHbSxTEn=dBOX(iY|j-^oJX5jy4=qAy0>zyzVxA!(O|8W2O(8mb<H6=Hv4q%&JLn1^rhA477-r6kfSGgcPdy&~nc7kGJXMP0qm0x{04#<*zbp0mL=lio-p8Ee!N<d?qN5@f4P_n(U&=nG{UiH=<!>QPgR3EX`OF-Z2)6Qn9Xi5ql4ZnQkTq){)?3f#9Z7^0vq!{<JUdT%Q0&G9ULyKEKS=4LMuYwdP<;Ci!l|S~M1y{%n{FR!~s(Id5|1a0uc3({ek@a4n(55WxOa~{l^rNRu08Fr=odKuuW_^|CE55RZi9)%rKuK&BgrI?iphc|pRcn&VA+JCH^=<2mijSwmR)fF$V{qfaJN5{G6svdpq+s%zXi7IO)|u65>#4=lQBm(-E5{Tb{&EcyGJ`5RHhTNB92++i8cf5#jq?Z9VD`uPJ_5F3mH0%>iMSdslqIye#>OjpqEc~mV9~X42A^-%p^Pu@5+01o<P??)&<AyAG`Vt6(52XnvjQygW?0^b5_dfkn~E~O?D7<Jo$ajgZMJ^ZY+X4wJ2O)|;t`zn*=985(5EZ|z28qC85ghF$YJtv8HWuP76W3{#;T;5gY|<yGu%99YQ!%3U&Q$m1V@NxeA_BRNzCFn)F}*7n@rR~jqW70p$Y;Uu}sXq6gaaU4z=0o6z3miMvpT+`8C+7?1yV6A@Xy$5l@vAW`awZMfULh)38z1n0$D#fNM6FQzYUePaoIqN{T!6q(xDIA1VjEv>R;>H-;~e5H46Kb>kE%Ea*$dnK1Y^ux)X;!*w*c#CRo|dXDkf2G4G0f9)kE%;m@VQd!Nl$^X`6Z9psMkX-Iax)Nxng0mj1NFPE{u1)%ntM%Z6qKGwChIWB2J@Ep)ueqXz*Lkt)=S^IJOTxu5K+0KRa5KwA@6_&jas<fMVhg%A$J@q<ijrLr!NR`+`slzFngzdf)(2_9WO}&XHdB`8RlRl2o?88*VZ)WC?dSE{L3$q*m18K`n5!Y>w(?T-K^OaUJR!MJb4NT6Ab21XEzZv8Ji)pfC{b}5ep#eicsINCVUZb#!NYs!LDDyj1iFj2k;+arS5a4x;1}xsQ@<66hT}pKI@jeLh52AI?aNjQl??Cfr0#)Pm41T5@hHd^kMGY;F=|o5SwTZrioFJAWj3I77=AdD3$*~y)zz#c(zmsMUe4&Nm;{zbbQd4YTGGSHRxs-Hjc*$etH!0;wu68{l_JO#PGoL<+iEI){;TvwhZgaTx)gA64ZWxc=4<37az8NC3*+{y#P>uz*09k)(=wXFF{Yd;qpMqW@R0q@?ghqtR$bfB3S7JdTV#%8z9v|T`jlH;L{lkv{{Zfqo9-rG%l8{G0m~AmX!6QS_8;TQk2fSTnxjHjBx*>Cn8gRYH>57GGf$hpNiG~^hma^M8|F=oZA+UnW5O)neL%UE9HmHxYmhl|<rgwxGTHp5T1vw{vwOiYHVkh#Rl8JuvaRdvH3zFKPyE|6(ws$yo`#H6RbjWpX)gi_>e~+Fv2=N0n&xnf8?2XY{&%oDPe%WA{{OZ_l9XdErGtq;7dyHR8YSLt<sGPTkkg4kItALpqFO!MFwc$F*=z0>So_G}$p^xQ9Z*?@NQQY>f%mdBE%h%`sC~N=Tzy6n+Z`r<<^W^i!$HT6e7%%ZyR$>pEe9kfP6V;S^-SeC9`8N(Ba(gl+0I1)ni0Ka!x@k$PuwnVtdHY;r2o*)s0_ns0~=iFSQQ#jL&i$P;QVkXL*j4D_N<F?AnqJCrl?5l1)o7q6u}<*EO;CtECv^p+;)CI;&dm|E=az6om|4|g4|H6Z}&r^nOD)4j4eU^2quF>GY+T=$*%h#z1-utNBX{1`UwNL`=R5K%#w6fjQ5Sv%owf!in-Mhj`cVtZw&<|7TqdAw>(=MgTBU=YPP<!r-P|}CRhxTXLZ{<UFN%0L)FUv&>--w7?eWzN6}zRu|oBrsbn_HP#EW4rXXrIHu0Z83dcs`+lH*Vj!}Hh1%M9(y2yb1YXOf)WGy8fnE#qO1r#Nq6FI&3Mw&-#6jeKS<Zpz9=UCm<ep4V(FYn#K6zqtzY_A805I!kI#HarB0)oa7T5HH(N9g^=(ffb!M0?EOa{=oi74??B@oqiks-K|8n)8F`(8pxqZ)?auQW=?=6qZCC&MAoU3nQ6c)1WQFgtUznI#`R4=@2UEtt!lyxQ{1V!jOE;2jFYB<R*Nmd_X%d0`e|IWpKOM$9kY;?&Js<%vSv!cn~sX#r<tna=pbWVTu7~#Jq0FabLh1?JuK51f(9Nh)47yaGGG1c#xTF7f!l1e4`}enW__kN;rC>*@Zn8VXFx}30TTu_xl#oatE*h?7&6xch#BikLZVRnfZz$AhHp%ouBpNrFR)yACO8TW|-b1sE|DSLdh3@UBJ@P<TjYi>4|Nv=QV+z^K*UP@c{oz+Qk9slJrYlk@D40LK;M$T)AGO0in{)^dx+wg4{%6ld^v!O#I~%(w|5oI&)7{B(0J^qbfMLq>)UTTBvKH1(m^2#$LQQo3CfCd3!U6_?j5qAh$hkxK2*wt(DH0d32M5{zshk25Wt<5%?z+4EWq%SxHgz5!##x`_Jy)KN|<<AjF<r;d&mMxQeODbU4T$C;IPkOVN13yofODcqiv}NFse^KuE}ajtu20sn&YPY6;LKs0oj=7;p1h!PU9nHJ-?9LF*&$K=sB6R&bhR0p3}lQ`rSD%o|;2|C;lq^R>H{bU<c`d=%4S5%syp<)&ZuaOeo+$#U2?8=7%M(zYY;U(=~cCq-xZjM-`EgQu2;a&kWc^SFbujPKIY?9Tkm`FZp4?$JnStaG_yB=11@>+u$IyL*l}BVYta%?iSi_nl<^hz-U%Zz>kec0{--?UmvN6Gz$82x^Fw=lTp<0>7wTh|JpIreue9XXc}P4eS+_*?Tz_&M<6OEX4~A<XIp(f_Jwmortwi|1Qk^%d!)`rv7_rMlYx-y$toA>6H*#YY;L=GyZtB^=(2pEcvb`CHJv#PrQLF)>)bpa~FaI?ky$MgnqZfi71;Nl;B&MH9m#|iD{En)->8ed<ob|%a{fZ72`-dA8Ao@G+^Nvruaau)#|Mc2Wb9~=5utGY4_bkjj@CDaOe|tH}<EUuD^YCH8sJ5_oEGvNPzRaR(*pCeRU~6I)?-#7=lf`<}~|DL(jU|k^Ia~ks;^A>}(QF7-C@_VjGOq<~)5lN$pb`FS6i&jk~RZ;4!^lKF7Bd!U`;QkpHk-v9e(9AA38*_Wl9Dm;FG(-71}ol{5v-Z-<;e0rI8+^DQ3o$g!+cfI?g}>{_7h!p+LE0Sy3LQjp>Nf4#7qH?Oxo63^9RluP8<V~EohAiCHzs+2l7#m~~xFN0`8F1`t5`LAo;@ImhY*M``-AOo0M5WMU?#e*^hV#+CY-CGGhrePN5Om5%hr=;lEpK~{nT21#rEi{dOc_`!gw|)?fnNsQhyk_5mk}}SDiP_l7snte`{^{XDuoxv=Xn6?8-zPDCDUQ1nG@*iHH|&kg3DX~tP{PeWN#{haJtqtt=(PcK55!UM`7u<`4bVtIz^!OO(#(MTNABDDfA#4gJR7+)a=t-VgNPv&^)!uLB|_t&2HVhKhe$b0<Tyn=E|D@qNbtALg3u9r1c12U5Ig^CzX3pH4PgMVLs5!zeh3Ve2Sis;9;~YIBbUq<4Piyfv`a)xWkUuLUbKP3Egc2UT|k$dov3$b`R(w9#2y|IbUTI|m<ce^CzMv)jtQLZ*T8Z~dRSF1qDq|JI0g`$g#f}|3)yY~Oa^W04_$L3P%|a+Pi~u0z8!TnWyqGx*QhTn3T)1y0n1aHWPAgVJo@NBGgv`8vkT{{W=rLb(frOwagzus+g%>AL~$0ut@X5&>1K}^N>3@GO{WO3Ky?GQ88Ok^;?D4M1ESQCu9j}lB?Va;)oPmX;26R_ys(GF{Wp~|Gs08=v(VI4dYt1vp)nqkT(Hgr6QXfT(AJQexTT*MA*Pioo&;^LdE`i9!huA<kERm}Wt*;E`fVYTXA(lyXqU3X7%R90YPQrzZX$87F{Vk}k2z$uYN|WMCnX`AJQanebisdGhE+il_Ij)|y2qWq^QQ*1bcfa^WUO;#;*W(E?0BCHpvnHgam4Yz5QsMuJ<g+Yfw@05JprQ~d3G*6mIHed>niZD=evSS<FM-bbOklGzHPVg3`4?19c>u5-_U3Kc=Kl&Sd3N%{UPHHPl+3iRc)MyQf9GhKGiSSA&OwVWF5rr5X}!;+Yj4kM3YGv(~sv}EiA^;0`FUd-$wrTcsd6`bH^Im9bY7Gm@a2}gFJLB$H21ImY?3XEGBubTxDoH7vg0HtZ1b4jKC|&lN4>*V5oA4#wKy4A%sYP4X*tFIDFxNCLdFeqL{b1{-R+dGo#HYGc(Ujm6|^yVXLY#hoQfu9;t~6Qu~CTe>74hScsV_8M#_&NGSn0egZW?Y^8{b^4K+);4$HFo9LUxg^esw%@{w@r9n*mG(4%`&>IQy2>;QO)I+$)v@-lTV<Y5Nd6B$e1&^34B}*G!eoU|aKz*}WO^7erJTky#cwg=YKkF}s40F^gw00#PzA+@B6pc9FkC8AVK2vcYt~q4+hjg$m7BbrKrznUy^2yZdCg%|*XrW9*rwZqRauv)h#GPy+*SaH%Maq>_2h^_nz1@!?yBE%7z$)R4Y4pF@V{s?UA9RN|UR%cXgNS7s=SD<5AvF^{jm^OXiz!;QLcj5V5odEP8^O3$<WcN=af&VmCr(>J1W`5y;E3cN3Z7?=oE@QzYxeVK<s_VCk{{ED0U9&qDV(_h+=8}|KH#<QQ<JX{qL4i75H$F&vY-A6^aF<B2Az4vcZqG2aEG*ta6bSt%&!$Z3B$=dHeU!9q({RnnPU8y?3u8esK0cOvp!UTe}EMRCl3ERY7yds;tE(x2`RC)&m`v{k7vHlqAG5mj?Z(qPrfC`$tKPVQvMYyMft{j{7K|Ae2XqKr~g!;>uh6{Br9gAfu{M+sZCA}WVYXw3smH&5&G!ao+7Uz=C<rN;XGa~p>a*y$cfSSAVUS+(?;q08ki4Y=haJ23L9FPE%zh<tfO8+poL^;KA}%2Vy<$p#kdI^^otTF6``q5`5%&=%|P+p`*C3>DIm;>*y^eTNEB(3j>*PWs)waPT6NpQ3M1qCDItIofD!*W6*1-><MP?`iUp|QbZA%2v48~FX|Ktf>o5BiQ%8|udB?$e!$<M5*io%tkO%}bB|}oF7g4%%te%Og&yHK$*RC6i&}_=IKh((sWa}d{O{4%83luQW{7;2{z-qf#+FG|+vOT{tcxNm|cXuv0RB4p>_!8y8I$0CrbuPMdC~zH&I7F|z@bz)p@qr3P^x5Y$%$PnaXXLr|yD*YDCym>qMR?1Z0J<RHplvL=aC%|!A3G~(fMFEj0>ng`Y8P`V2I%U8`6wgojQj&G4Q5%9&p`SRlDHx*U(7-VX_w3(dM!gKZbol=>7-GQlyC}bHNN3H*QWNGKnDpJZpbLCQ;AK&%Ul<u9pzK^TJb>i)@lYvZ%Sm$_q#@Zf8<1j&M9HT_c}H1SAuJsA@%&6f~^(^!JrRd(dkEhuE{!3?(o$c&9D1#3SU8-ut=VlL(6AHy}lC)^gAW>TKlJ^q?8Xx5Fe_~G^>>v6b4pjc);Lh?7&E@@(GAXiuDmRB!?9jq7oDo)z3|v*or82IV>RNFxh!yUhB}0VBPHl9&apEps##e4X;(OXGXW5mZ^+yhY?q9_i*a`9Nwy(3|S8(tu^#D$;!5$M^Wg;dfF?OzjLhy;G_0@y-V7_iQ6!&c7;O;10ooDV9)Ln<089lX+3e%J(9x25cD<!m28|9YlVG&uraGiL2VXQcNnFhQszMlzN0OW)R;V_T+XA5iI-n=c4Km5{uQf@59IBwAo=C2;2~Qz|LMr{#+4$_Mt6$`;CRWJzF=w=i81_0DBUUOsO3rMt&b}q{DOG~4Zf?D^!XaCX>-CqB$aJZ0^u9;KF$o)7Xv%q^JAc`jyH0d64%1D-S&vEKAVsHL%d6DV{*mLOhV2WsLcz)+?X)?5#4_L-`}lsMY;GT)^FrJLZguN^p^vMJM+u65_M?`n|TaD+s6)`pt<mp5}u%&o!TPsP|<8m>{aj;8Ou#%oWMlQT()q~v2+;30|rl&DkCw>+cU`-ZmABJF|X~dYOoB=@w4I$tPrz|WVcbQVf)@;1V#~%kWbthWAOvT`I|q}dLqecAO)4*#6WCQf_&9Y4ml+r28oTYOD>s)#QiR`{zqSu7ixOx(ai)5jq8}B97l1Fc1QmFJay@3Up0P2XxEo=|NYe0eb%7IV1t(btk6R9iT0b`iKD!uPAUP@0RQ<~39JCs5q6#m7gg&<${l0hqV2~%Rc@GNC=ladE#_$gY_U-t6(WjZ>n(M^G@0$EXlroR{kEhi55wF^Yn)II;VHbZ!TByV&5mZ&!HEc4ncI7G>S=w0b#1TIsqXrZgc{FuBVmAuq3>2@;mBqil1w@MphK`o3W7WG5*v<$!g0emhU~(n0#Ee-R~FcOq5*4?hoJx&E>IDW7QGW(sj}71&n?N24Sc}-!CerYhU5%Q-YR9DP5J8yHwMv)N#L<cc9{(q$q0od5-fIb;0cGHx?^fRIkO8XWu*qkwkJ(r7XmtRpbkss)rVoAJ3=&B-Eq;&rSA4BG@0x%R}Pm&TT}>&UBxt8J1is1hG3_I0ZgtK$6^d$DN%OISW9H~wg%cl#-1EJov&JCNNNK~wl*NvSO6MBs{=)7*O8KT{WJc{+FZe%0izK;4_d<R8{->7CBd$76j_1cmwA>t`d;USxd_J^xX@n{T)xfJO+K8_^p5RocW7{il68n9DOX!n{%y$;fVY$P>YrQ@5w@|9Y$zBLg}aaM?Oa$Xb*^RxISuN@evqFaXUS3p2aXp3<5?#Ngp|60Et(92m|p?IlrY*hCSj$9c|Op!_TUP?Wn8OL_Vlb65$Q7#pvZ1P`i0jG9AVo|Z=qOJ@&R@Fhnk7oyQpL3gXFd1s=FxnnERWO_9MV#?S&Rp{zmlb{7q<^agyOaSFCJ&xdjfG>g{>5J3vyAjzksIy)nI=-Dq~LiQC5VMyqp0ngj-uoAp1?7wO@FI{3i*<~ZHpBJR6^S~I9F5s~|!|J|4}@kLGqZuN*49c~wT4;ksH0L!gh#emSG)I5fUfs>1+v-Q!fUs0MhGvCH3x>j1)<Y_b`ya`5CTPcsa{(-8f!{>qcv*8u(piY2I5GoOU-h^O}|H1rl;j?yu9y*3h@V6|0E~Z^X)~Y;vNf%LxQg60J#KGzf*6a|IC;=zOkAX;TL=ThWV4vRI{n=+2U?NE~EtAZLkG=fQl%$vr0egk;;X~*2$){Yx!r2d+ne?>fyG06?p>Jmez79*WT^O<W^NAgX(u#lY|KXNar~9D+zHF%kfBce5*jTQl181FVB>$xHi=zbPLIVoOn3!3-3?McuI}gQLw>!RM81X<kN|<~rHST3pLcUhd%!r;;c{4`S(1_2JlN!5p(tv^KKB>)m!EfMJnn6&}hWYQ$N`>F(&>sDYdkwVBIFdt@f$ebhZ92p7MS%(D3T730Px@R;24v5EVv3ulDS!>HR8~B2(&OpLWhcaOtg>YnK>d@EG0pxzMT&C9QO2?-ugr|)P4B$N<m>SUdfK>k++pZb5fIt^2(ABCw=upZ*VWGg`X=>(K$r9^Tf^4(i-Vqse;o7CaZTHq?erNTLTJmtfuwf8VG{WQ;2qDKCqC9Ib9%MbEw2yOt6zOitoeNSYi(ODq2<Fy=4mrYQ_%JoH=J9cuw5GdBI3p5LK~FQ3Lu7pm*L4$PQ5`XEY+X)Pmaxp>|Cw}R-uxnT)GQcMZT}&kR3hcCBEBywI{aJouP`>)}Xh_kxyJS$P}42_5Xr3x@6drT8}FI(<5CM_y1&bugVEua}S{oG8P=+&S~?+7h!5E%7}+iC%Y52PfLRU<+8u&6K6{54UgV4!3O_y&vkfMRSUAT-moVSHR)oMN5HI@*kZ1KE27o}3msXh>g0uQV=*Wn+Jb@XN8;n_5<v7{YrnGF!IJZTm!1^8KcNtKE<=;^3B!_Sy8^1sY0b@WXpuCMzrj-x|3hRYbLET#Pt$yCm+~$JkPvy8kky+S20UW9Ycgp6>q1Q^LR<cjV{$ewq<voucLiz1p_vRWNRzH(&7Qm(wIg(<f)Ix#w<eY|qs9ateK_GNr{QX{T$WcHyh++SIj}BTe#;M!JI1TFTrv(WaVAmRx_(^2nR8Px?MA1^rqk#)Whf$dL3Gm4+eZW1A%b>i=JGdNI@ufWBzOA^emnT#B8y&49#s1ay;<(KZU(1U%Q@Ivf5)8Wg#>-C$gs^~B32Wa-|fVygzL+=sc}qs&z=k}B{|@`xs(a&MVZ4!sx`#<qQDL*L@IbHsV^ShPJlzI7)YHfkhm132kHV9rK|8lhTwu{16c~Qb3=y|b;N^1#3k*wDF5vE*#p;HeV-A@sb|$(qW-CY0L-$FAZj(F+NAR>t3-|Kg)!#_Lfx56*YG(_!|gu`n@sj?)td-Q-1E`hy()z}9t4fWwHb9*JUayPWl}h;5jDM3ZU?%B+j|;Tn*DwvFs}7H^gx!jQxJ+t%j3f6^?2}qbM&l$hYEQZ<Kr+Js*=YF|BLi#1VDpz#=M8&_m1GT-XKsVcNgRbD!Em+GT5a4jkMA%K6rgl9ZG>!-N}Q$cH>0Ko<$}`e!Q1%Lj)X~R_Dx<@-O5=*YLCrV+UOKt}t%bX#8vFSM+W{{^K;_&VBW}<y-%s+lyRqq{X9!NNP2*W8fp60#GRtNYjZ=HDpX@ca;I|Cjif=<zM1c@A%9aNhV(-DiNaSfIOxn=mRYn{+rXc_{i#-Wvlud9(e$Q#w?D%ji9}ueGSVbwt0LF*+mmTPH&8PKOTzVN-SV@MQ|EIF?K9!xUp|_x*D0aYuU;)z%c0r5;#8jAZoJ@csJ80rDGByo@5EuAEA<)a7W%mW{@t(Q-gbMS~C64{#rt}iy}jTonaYxXj}iwOcq@>KFa05Xm+}W70Q!OHxk9K8)Oc$EwBR>nlo9!R<v#(K_npCbj%>uAJNqBC$_Mm@1wayBD-rkWIYRz=nAx|@PHVD)F!Es0>+wRg;J@!CDBNcPF6QKG}x04nH-!KTFGhFvBAzdp?Xh$=&$@&0gY6c4d*D$Jos}92+svUJ4He^6rDXvpH!f9kATmyYB-5e){uPY>H@4^6=T!?>IH{vt5Hnk(^`ZGGGE_)@(Jx3&JfjZs`FM*M`SV9{6zs4+S3KMDnxynwFMuMY67@4!gyF~sdQr4Fd?=drev1qA}RSIIL>p7ZG5nzAV%JOmzQSEO{CLV2puv-+!c-&`~_<ql+G5lc)?8@=BxuZiyT34WBkBPQLp`AGqCmJnuKPxg9)Pro7<&r$n_~$)%#7`sjkNF-gPOYTTs9xBvLzo{zEkuT=qfd_rFA{ouEVSs^QEq&1ic-8&GgpxS~n*7jquNDaFU6%L^+W)SAg{W+MSazZiN~Zy?^Z(d2aa5h0SDhenOG@v&2+pn`yd?;6rL`W1alFs7m49X1M%`z5G8;0%J-We>vR+OmK%yYZQ2K0{-mNdNv!W1#O@=Dm$Y2etN!)uedBp;T9iwJ6Zdit>v-2FS;5@5Sf$?2Rb3WAKIw^3;sG*^_2=K7sG)J%w;9^DlIJ=ceC_mO-~@dm)Ik*)kFcSaC;QSZdqI)#8ESoKbGKT3%EXQ;VObAk(8hUz2BbCgexPGeL*<UW8JZP$%b_z85GZLQS~><^*~c2d6i!2!PzWPQGW*n<Pf&OLx6AQn;XrZ@x6~6NE<KkUhi2OaxidECn@(#!E?i&r@>9Wtt-@gTG!oJI7BAa4mljG~v@zT;N4#g<`U)PeXK<<i$83k#ep~Dh3H&fryH!ZHNp0@&d+??(y|ppYodGpZPqs!k(bgw$`|!T?*Shvr;&z=Uf;^_)IG8qbsfand7*vh|TFp4pAt&!|!XK=MDl<Y(vk+5KY&>HOlKd00+`Ei5$pJ27N~6I>d+rZpIfaQ<3S-;P)2wH4>TK6dH+(pdK)p5$hK?tBvo0Wo#qTTq*K=5<lCSUUq3mun~Di*kPEb!ueBRT_2ACpZ1eyyq@0f*3n5_Mqoz_!)QBYtY)B%zjY?1eDZ47b+a}UT-J+aHnNXG?xYVr$<9Og2A*Meva{S6Qh)@D=VztK0~Qy{kCLHfyV6$iL8Ii@Ud@<%+BOrkIAn*gWGCS!UID26@11Q}1loJYqGSROf?_c`o0|S58Q})S$M`B2js?nOycnvIOy2m}tRiw=a6pbWYc2!py8(v^D_jfoIPL~Av?7x96ON4p7>#C1@z(<AG=2Fjk+ppw;65q-Gn@hijwYTq28nQ00S%WtdGCI5l^rnmg?z9WlEe`ipQ(~PB`0V!-Vn4Yqgt0mq64h0)8CvZvq=3eKsHVfS4Mca49T>xKg5m{tyUM(MLP6z6MzVQ7NnK5P?v2Y9zTmo1+mo25EGd1jmF|UTdAl3Mm1i4zp3<f(*_J3cjoiekNe_#r9#uSn4UFI82Z;29(;g`EuZn@KG)R<Ksds|N_A#mSwc~UDWen~dmphI#tL|L!3(e)#S=dKqjQRamD#{aEEVBKZOz+9p>Y^2IqNXzYPmmYym}<_B10_M4;c|%5|XCU<$Dvd5~Ua9XdB8c>Mu5t+Zi6}x5ECDo%Z0kw$$0;V;r?GN|fSY>SjmK{D=pnxlj+004syvMFTQi4A6NvSh;`Qzs=ecZQ|#h(BorYWo2*0kk$zA1hEYZ=?K~tAt8z|0YuqcO+$W|>2mq%r84eIyo2Sf$mnv046lKh>~B#)KEuODSZI|)&3iP*bZBLR4C~=0{_J+zGlyl}bWZt6bf}VteM^?wFhkRqUGx_IJW>Xx4|ejKU{juc{(m<;MAR#X_f+2F0W$ydh6!e~=Hg=l3^-iLUkDfdnL2myJ~KMeXsVAWUbKShX7t3uq#IsDsid)<{29G<$)ub<DE{h8qyGdiFOt99HXK))oTDXtUD8dXv1Y;}GR$d>Y}P+6$v5hwh<TFWiRnn4t#VXB6ssQxUN`XMs0eafy6&|pBG<^{xwm8BaiWiyGCR?L&0J5Nv<v-@mir{mufr#et5zPQl`}(ab*R5FW|uL20=ZQ{1_C-hJR?veVrq^ndyJjaYM#`6j{_`kfa6$T4{J&iYWZHx#r6U`Aif!7dr)Gp(a>jzYBY!S0T~R}t7?xfX1H^YEWbIfnRXTlY9-#~hp|p%sN?o^u~lzwlsbJuxk)@q4?G$rDe8%=Eq3!_-s(JO-&AGw<MNpW9o+FTb5~rAo;D5VZza7}=W-ci_|hBnna-*9E9Vv~qHWe!h*!8&j@w6gBF%%}Fy1~0f#~zte&G7vpwi7V8N`1F267TkfTVm_4?IY_{zMHKF5s`K<tV=10%(WK?>W(;Igx-q3Yh8jj&`OwIT<>ALeUQoHj8H@XO|;(<>qNDj(a{U<!Qp7`7+u!wO~J@XrqXjT|r-n*&)jdT_iRiU3z|Ie~`aXFI^m-=XzXG?so$kP$Fl%_S66b>7qyg)V`??FNph-gJ{&Vh}kvkWszAQ1sdJ#hYN?S*z{3V3xc|w2wdOzn_{AwY=7fm;jwEvkrBsFPIzh-dwVqz6E{SWCf^CSWj~8m*SQC}YTrvB@lp!yrVC;F^31F(?qfjJK|)ww8R(zb$ugC$l1%Bk$$5`dj?t`YhV%)k)DLYIGF5>4zQVJEH8o*d5CK-9Pc^I`b@>q~1qq}yK=+|K!qwIT!o=!)6TD5DNf&3fNK3sHd}NzJL`^P8uN1Ilie|2}|5hlIAcM~>HvTL;Pc&b*jld*2jhJo&JTbuBJq$AVV)kawN8S#@1EuillR<9qlMmt*@hTcwA^ft;R`4*`tB%5MUTd>7rT>oh1-3|kn)nhxUyBg-`6}bT;R}|qpRkhQL3D7k9??wqsW4+jBTUgp<7FhIA-;j+Von9}Sb@edu@HIdNuWozi;FeT(`_AKJ-J{G&Dm!+gRbIi6dzV3sq>(A6aOQS-c7(IKdMD`CuDt*onhRd{VGmI*Q-s7_@9afC8)RZG3u!6SDFTD6@3dYo>~Kt@nNwcv)}|<-Z^8h+Zf>J$*z!en$!E-DM=NP1M$k}fdlEBzgMvLQQbmBxB)`Lw!Y+57&2DK>S>w=(5QV4*sq2Oz-BsPHVq9?#*olg>5u=NSBx08f=QwB)z#LiCy?VpDL3J7ojvU_IV6A18=mE<cz-T_pm!{tKSO_8u<lTvpLL@5UlFUWn&$x{dM&Wi=H9NFN2j9fX;#unI(-wAK)J;T$Nxg%1|;bi^YOLy2}$~5!h3TMwVDc+#jm8)gwpxX>MI@>GqI<9K&;{riM$ykLlE)pTCjQ$>%2eaJh@C127x0MjYm4&x|ShpA+0SRq(fB9&6KsZAF0%FM1rg<UUNXueWkV?$H5M?r%zS=2K`cO1zcBgrv#DQ_L;hKo6iS2L2!U<jS5d8qUbX@uhqo4CC@1jSC+p@6NQ_L#DXN4JxqYsi=$EkJxAP@^5&DA*MapV&j+RkNAP>(baBp0Z@`13B&Zh;rq$cRvlcRjxbnN4**L7NoTA%PC9hrJdU~qs9jMt+9?Vfa#JyN^WTUeE(!92kS+I~}d?Z5Pe0EA^Y<qu_=AZ!YdZf)e_tbH0S+F>{w@sRR4Q1~UlCpaV)?v3BE|~AzpOi3-ZdcLK7Yt}y6u%c(C2D$mlC&cm4=OW2(Y0{d76`f#eL|s>NDL8e$%W0L%@fh#fQYS<TCgJ@gOsyh=)ARI4RnP;_}R)}G-UI^B<Lrd#)*8|E-HjPK`H7T0q9J~)%Gz>5fC5~Msl|17sgznrG>@g3D`oN*fJ((tbN*-JKs84Q&d)W{?;9J^o`#WL6N>)PGVnlIb8`ZprFjnC9rpF;%-667Q_$_sJ`By8NN^VmpU#nMUQ(Ye3br)$z)c&(@NJ>fRB{!@71J?(&P5F>Ac8jmjG44l~2QHY*YlwH7z(o;7X>r4aAMZ5D^jj7;Ml6MgWNB08ZtSjWC1$z!N;RqG^ohpQT=Q?RR-PILgwnySsa5<aZ~brq8AjV~o)w9}ZOmmIHkQZ_Ua^x=qAkIHz^A`SkZjI(EymY*;LkKMRGtWc&&5=5zJM3tf1?mhRo@u;mr_%19SOF6myJ>xRn)hP){%oroS;u+H{VzW8>!w~Wwz!|6SKq%le>-(#3u7%_zLEsr$1<+HLPgx#H6%fh1Krc@OuIYM_tbgf9At4P#Awkt$G#(u3%s!yuMnMHgm@@QMSx3eQfBFTT#0qfk9*Htm~*48)j23S^#G3=Uzw2MIsq*SW4be9d8;tS5SAz!kL>x=wu9i{by@6$a6Gce)USvu=M=x;i7)!o7A;)7Ow+7Vj$<U{+Q>qr~%yLYEqd%^x5QWeDnKgXQu+Wa>iW!;v(qdrLWbcx|5oE|M0abzf&6&ibEXfDoGLY2zI`v$6wwb@A1Vv$^i%Lqjj*L+QAlXSeB4TB}WWPwr}n;RCMP$rU2_|HiUA@m|om&hl1h6?A`{_0p`=yJB43@N4dC;T9tH<cvA*Zh`yYM44?p}FMT%rAPPWrHaxN*P<mE95mw)l)5+N`s>`4unPK(cmLyqeGo_^~G;PUCIZUy#a^rdeO5kqUM5nDpEnG@H9U6%Nww6X%(aYcEQbhNT=#_D&MZ{H_JE3hPk#X^Nz0i?Lyz~OBhJDQT=s0-$I2#5L!!p{**pn^se+x8>dei-D}I~FUtBVw2<0=w{*ULrBZ&4vdT%}vkyX9p@$~ua>BP?z0Qg$Bb@%A{Yd9?DeGio^jaOpDIbksfN;@d!jiS5?6O2qV@>GZJDGeWBXMQ#UGqS6E!6AwmMjw|;eJG}zAlTRw3N}p?tJq~L`dj9dd)l^q#^}1DP!u&T$V*amhM&$9F3E(VWEu;>25@y@iOZ7vkwnYCJ2}|Qr9Re^|ZbSC+v=Uc`$y`dQ-X{cfbVQvKpZ7M*|p;FaS;SRcMdM6`MP@<sB^>-Qs9f>Voh;x2T?#rdQ1{wTf3qMT-@S0-XS!B+4c1j;t@7^73RIRtJXVVUNcnMUO{LI6Yj^{a<_bTaAi;c`hk^yq->c|9;gkSYgnJ{~${%qd`r1%^GLCnX9n?%5ra}f%m~=feR%;x=@5Bn#Z~$6&l#pz_1AlK;UW~(S}Pezkhc0j1)=1lz;+05GqiB1`=eNrb&Eh?VM3YJEhY)?Ta&78Q*jJ<XcClwbvu^xDPfMCw*A0|Jyg=SC21Wbc?RiC$+Rj`Sl-aHWv+NeQ;Vkp~L!qC15lQ4<1M)MBwzjm9j!vZIsqOR%vaG&*l3ktBtchx3(t<aQdv1*2_fFlg!n~WbP(mY!`!bvq)mzY*<V&K}`uiLI(nbJ4v9Aq`xd96rc$XMGuBI5>n96d=+#<UySHyPgpuZ1%gVuy3(%8>=v^Hil3X|&N{b~(b;Z@lW|nJR3A;zQ6xr)I(loqw-d^yo+6gQ)o2Wf2)5`>$Z<LooeqWv8Yu9%p^6IT|G1}_;Rh6&84##*@%ePJ3H_Py*+tRmWD^V5v+0Ek3-sBv$8tfQh0k@}DSSW`SIU6gh%=q{f2-ufjlH@){NA)rz9{+nbX3r)EEdb`Nqa*`zaR+y1S!KOe1*XrSXSD#JeCM!b*Km+9;&+52UAtnCsSc6>;hRL2kM<W+{;z*1#-CXyVVS<&4m;CC$vwP_tWt&{^xQGod7=7|HKD#Kc5Mn=$>t)AQ(ylK{Qt?6%VHJbOQ)eR|F8MdJfsRJQQf5KMU<yxDn`sVSs^2H-J8UL6%CyZXD>od28tTP~dnxm*PO|Sr?n~+na4)6<Ze;Z53`1PKh-Zif-!2<%ZzZt_Ug(bUmP$xsXi50<*iQxv<CMVb7ycbos)<;;)OkuCv^_9oTi>u{at>)1<8P%@il<On5u)YX}6FA`5lpaw^tEG)<!-_OMPxxh!L+LunFo-hb1KUD)PBb*zs3szX^9YgkC{>gK2MBy<`C;$99&6RHLctc?Z@Hl#~}intnhgwy#u1qn0P-Do%nK&FCFlH*G5^lGd@XvfvwBi*t3I*w2u5(rdrbp@zmBUvhpvBs{(Hm>Sw%nmqkEe?wVAJSDZWo=j+6>C<sL{xz>KX}0JCZnovL!!gtxIP!Aqm{W1gCazbkf=C<sv_>TZCu@}1G^Yvfj+JR@dy!4<3?0%N!dn)tJFxLmC>n{@>Pw;mj=rhZPj_#!=SFX8uV$7ic?`RbzQ{?J;#wS!h#EuSWrbQc#ba@M~g#UY^j?TD&ybpZ-fOcv7jRsNN+jPR#lp*nW?;)sxVK!)tTG<=*8tuRyP0+2Ga>9Di?bvUCXbv<CG$u^4&M=az7$hE)AEL49P;r<|;nIv)WXJO~vc2;^4TH_4-i|g3BTu{+vwx1x~#C#O2Z<3jOJm6;3Cozm4t@nw4Qe(m+|VLQ#uS6w3>tn5ynYMy0zeg@FPIM1yYd0EAxPAc<h!p10-gcpKgetiL_9VVI1bCXef)r!)i&LsZs%`EoE=NFUc-`j9l(`uk|&8l$C{;E)0CM-;MsqkAK8+kzvl6TWoTPD$Uan{x~RiDJMena@$nt99y+i(#bwVzt1eG<N%Y6blG}?hBcsu!c*&Bwlh=L1M&RUkQ0?zZN7@%9FV1SsCTS2R~gz3uq`XX}HG8TPWk}h*dOa{Rv@&GfE72z)ut@Kla=Ew5Ru^1c&vPWmzWSEL*S=%T#9=h66E8Tzw?kvq3t#vg_f8Fh$|m=ia>(=;HxV_fqU}890D|a6mEPaUVE<2sH*Xfw>=yd968;Zs?=gW5XDOp%PpOF0!!3nCKn~CJG)DK;R~y_VncX<JqW&?mhhGDbj?tI3pKRn0RwP9!3{VOc-~1MAIRU)^Hv+v<R<4gy*;v)tz<5o^8?xn0U(ISYV{7*<rNn{4kofb>vrgG=yK@Wz->bZhKBA=cCy9)<s((r7x?T6++CS0oK?r{keD1BNo3Qy;x2!^RZeq4pyYj@K(y{t*4TEm6qDc?TZ}p1QGs4YDL8N6J`TKrEbB2n3Dd#gBeDluQS`z$0imW(6V8O*Q?VnocmytZDS+f)f(SFw9)@{oSoKsPD?cwln48NM(KWq>U-5+rEfkLJsx7`Nt;CvT9@_d`-j$nkFfte-Eq!=J^s1={-@v0>f$zI!^Bx@X*egvN4>o^gwBnK-rmywqZrsnxlvzzDmNPiv$~6(X&mBL=`g;bFL-q7)xiok8Vd}~gPacj0|(uOb$Z)+qAC+tYe<<$21@B$kSsjI<RSDJA&qjvx8Lw{PON2^Q0he93=IZ~q`)YlT!@tT=)<QA4wAt^@}Q%39@MRDI)Vrhd_Vl7)1fZK#KOItfG_Gw_d1E0Gwwwsk4t$_4jLwa0AQVcOxz5kFbum3799?7uuc~7O9pu?+6`Tg>oSc@x+<n3rWz!8T#d=O35|wD<-=+2Rgf-Ep|7^^o;vFEemouv5rRPiDZW&l0PRm=U^y5K2_=w#3=QQ16Ob?h7xG<94|vKpI%>{fzq%t25;)V`{ZTsVvhlP@3^%JQgcM8bT6)U*s$16`c|UMAmPEVPJ-nN`*;1J>%COjINMLYaU~t>&H0RT4=v=8INi4oH4G7zfL`!rEo8<G6xC(9y@kgjN*o#27Y;Basew8@iPmbSgSUTGm?j(m_`!Y%CeZSaULGHErwW_P8D?~EeOXmLO4*8_Zz=VY8x-8<5p7kpDqAZpbV!wJW@hYq+f<#9ENqi(SA1#|{>PVffxuJz~Y!e5p92^rH^@(tt>mirNO?cPkQn|OX!Fes&cU^Gwk9K9Qj*NvnUQ)Co>rGfQQIxlXzO?*le!r|ocg=@it#|8hdiASSXrX9%Zgs3KA&gYAF!dHfZ{AOgp6EaMF?Wg9SfVd3J~R;M;%czPW&E+Uin=nbRab{4qdkRn&Pb-&GdVX&BzKZvuyl^O7!Ng89hQy3P+BoG3?iOONEZ=7FgQO4KjUk;z!TPg{`fDR(5fmG|8f$(-PglOqDL7*E2s47FJbzggK6;j8lHsy_k;bBM(HeLjbwx`;q@vmcC?YhiIs|c{!YEhc{{C9c@QZ46H3ZIS?{g9#qu;(htfXmD%ow<uQFQd&9Ps+-hMSi!~XnudfRrk7wMAr<zoF3Tf)Ur{Uv9PNPGOW3l8TimJ*ZDEtc>?=eJf<;qS*VMTE}akN%|2R*w(EnM@`lNhs)A?Fg-=Y47qX>qgu;5S|OS#`0b;ie2>jaxTXrMH5r3!I3hVX>rcQEK>TH%rC;QnsJSnqbc!8e&HP>^fKuTlVQS=`lJO*3dX-#)Zl4&=ldcECOBdPH^jlQ@%2ZS9xbQ64h{++T0&_E2M3dGpa9|l2MHt$=7f*RXy=4fzEFgZM)+imU#D9NGa)*yOE_nZ6xu4ObhnlEPy6$oQtDE^x<CN~2Qbd~=A{16tv@L1TRJO!Uf;T$b-t}L`d0|6h4ZI;4`+qa!ly4vj}m^h|FKeOpQP1BuTJ5N|Ei^tTKXG?HOBp5itVB$_wer?c%w3sd!;S2Wz4x56caAH8kf1~UCpL@K>>q?Xkc)NA{t#NYweA2+>iILK=LY|hs{q0$Pi`xmw2RI@4MN>Jpr(CtR$GJEgAp-0MG)XKmZ&Z5(xzIa6A@@l043|A2~x}Z!$1%7TnR0B1~^FegSgL1mXVCRA}m`GX{BEt4j`E49KvtFsohEFbX;iH|s??Z?Wa-`WsDhKqfGVx*K4xifHNxrW)dU5#e45&=D!V7+nDz(*K6Ii*-1L9Iz*0ILY;3S@=G1mz%gk^P`H#%Si5sw<p3i?k+WuZ8X&xL3CK0JUa6Y9Xh345+2k*EkK|RhUkt~=Y?@5G@YITtw{lXT7Mxl$v3NDD7ZT2F39g@?m|~1y|1R(OhhLsM&!0pmBm5`S3bliT$8hrJe(%*IHUy2n{u{qstB05JgF3ewJMJr!FAZ+B(0e36kixxsEi^gx#Mgv&VO_T47;mb&FuZUFN>3W$FptNEC<JI4c<+*XBY?o!M7v_5kfEDFsOe!zq52+-}aZF=>>TnfI8EPs#PC=X_jy-IR6SwX}UBB#&`lD_aaAUVL*R$07^5xRvz;nCgSTLtcfQ^t=5F*J{2}efbcei=LRQ0!eKbZW#|dp5BVIFhX87x{o7*W2BzJEjQ~z0&n<5;PPRhpZjm?wR4uE4cJF!_6Cb==<fInB4{}Lf47`g@ZJ*pNQJx$<%BwDb;63BN3x(=IYat>Y;7O(J?gxT2(19_>EBCQyb##2;lzv1gbySv>(STOOu=|anV^`o1&70HZv7nyPl`;z?$$EqLt2Y({mj-{0`SQuuK00n%X0f87UA#yCgcY_<TlQp1EqLUH)Wu}A5kTDK*Tmb5!}lenzKUI)fP{&9^40a%6m1h1l^g@Gp2HCw4qpP{d}Kh5SVD@jwC+=93uhIfRvl4=Y8qBZKz*1S9Ez&2mUh1hD7bm#la;Jf)d@O>Dksw)inBFL3K%;~#+wsE$iOT9LhzZw<8nsS#rO9E27qD!_<FxfpcIJ&%&*yZhvKJ#q6N4x&Z;BBz?}NYq$Q4W1avbC8FvD``6(ykt|)R4#SyhoQ{E`PHUVMxEATec<l6g6=AXVMGyFh|AoLU>fwmry6NxNyJ@eHXOBFBT;RNW+hpCarwWPMK!r})KK%$U;Ex8UNHqKh#bBjDgRkJjziUjF7U}OoNW)Z6@*TO}*1C(_jozopTlZ?%<0JK9=VoFaqs}A}{tGXB*X{Sy1%9`K`(u5_8AKFZmJ!856tN$}gm<|v!n{5c+$2oBU0=Xo*-J=M#w&tz`oYvWGM1dg}I+2)iR<%IIQ>062pmDHp(B#5U0UVKOu%X&^iQDi<afRn=T%1NYw(9zfievhvq1#q#l%PF!A?XQl7&?-RxywD&$wBC_iV@y$2O&2uDlJZ)dux2`t@N>$5XBp<V-auQBQ&S1RU*;Ku3~VV3!+%GywQdSUqJC@{F56z#6adSpL6Yb5?lifrbwB-;6;n}Fh-pzf1vQss^{3fFCEmrrKmR%HZSBzZ8zygkn~%q?;HzGQcQ@^W3tpEps9uNPB7vhA~%iC2ID&a8|vh!g}1mBqLIa0bR>!{0Y08yN4&>AlL}{8vpvvnpA--LU@?WM|6ec48d1FPC~UPwxl`9zyG}Xgsc4E|JHdG%kY*Kk<tk0rxH9C9_6^GAQQXT1v;Ebofa1>HF+u{sAjru!u>F%ZIL;)g5eWVMJ|mB*u`$N_s^ot(@Id+oLkg9nLR5)Mn+SO5Mpvtx{C$|r=VAALKMMfc`@~*Rce-!>7S&=j3%Sy;G`Dx=79i^G&e0#@5OoIr<egv4)?XB`>lsKp>1Zos(;7mf;MNFnv0x`HK^$R+;zQ16z|B3wKZ@(EBz)Z?)BzgKOR~s?GY8WAzg2Cu0_|a|1Jp+z`sA3Ms+Sx_O+ch4s*T0?wZHX;ohMN|D0igmOF52Y(7?n2Hy*MdK_<X=V4NNRPqoNZkLZx4yW--pMB`CwR%GL)ZD95B84Y5?$R?+RUIOx#m|)~#ZyBFuKta&`5DNVSx38aPM-{*4sT*mvtJ^jjxTHjz$5}<=TNwzkMuMhqI{jd^#3Bdvq_YNm8g>}lS)(f5<9vQAVC&u-OE(ux*j@cR3q?~s*nkPsFr%N!43LZN6!9a!>A6$OmYQ_2pL0dpWAD#25`VTz0Jr6%QO4Zw>E;R#9ehLBRDT`9{wc6))elgiL-I)mT`)q-JSdMNseH7b=f%OZ-{F4{iZ;5<KK!+m0aePy_5V#^v+mR}l*t~&=F~1bT!c6wjp8<asD@hIUex~cFjNr^PpiS4Xzvt2KR}&(Jz9*DW#W|#Nts(OcMdoWy}+B(WcnBg-d`|K-6>|b01AjOQ^CY3N9Kv%j!pVi*Tsv4$g*3VB`L9*qXSx0r*D$MOJKVCWuR=w-AE!jlbe-X%{GC75;lI!a3%#KKGdzaNvYv$k^%PBh-!X@t4r~k?MV5OK6r#$JMd3wx~^xI{eVq1z+XFZ;ktfnp%DTrh=5a_o?iyW0ZK6h1f&Fm03WB&Zo~efvFh@+ZJ?e{EbH9WR1YV5yXl%?F-7YOxb!gTQvK~xZS-mC2}YC>DM$P*+@Z6I>#`l%u_gxXYO?jMsKgvB18GRHaZ}<@02eAVL#E-94XyaoD7s0<AW*+^0a+P81=7^BjDx_54eO)=aEBU}0(X)_CGJ2$e%A|xL7#Ir67rncRUhC_xWI#T3tQ=*c1ig;z6-_y!O@ULo+X=|6BLih(8}G;TgT3zVj8y1^fCZU+**bQ@-Sc#wo31)@#A^sp-ET1bPrLNxTH(0Q*IKNWvn-GNLIjrL3J@v{#0#@Atj)1a*$POKSRm$h$H22N+2SfiTDw`^by=bYglURJpz2FT4Ss$udfYd1eH>iTkqe6oAv+#9F;Hz^e|-x&l_=48`)RvL1I%=4CSS0Mahif+2ip>ASV2XGvWb3z+5IMJ>z(pdlbFc#|^Xo1lLw_%-tDzKQ)h?^mK#%zGgpWc4LV@F$p@6qxH_PXMyD*WOaYjoT3vzWEqn8cJLoI+Y&VUL|BwbD&%q)fBbp&RC;6}QpWjyh|?uGXXXYt)X21mLnNR813=!{CGZ_XJquH=P5tWhRHGJc{nnb=qwldaF(?&TSThv-l3nKCZ1V5i=muF4jB<n>gOGxgT>Oe!c_lk<mSF_;kdN{pKKOffno9>4aI`36)R3+~Se-T~Bs&%2e2JT{up!nhNhWqDj$gqkU_fLr^5|?dCa!~^Ak7O_IcrUfTV8&qWK%Gm3k;VH5(3k+F?4%V-^lueUMF(A1BljcabK=Bo@rtZX^;mK6VeX<>Z_0yP94cAvF*M#ALIPl=!dq=E=?WL#4BvA+<_4zl`u$&$LMriB^{rk&bKi1=-0DJzO-T(mB*s<@zS;zlo*mOYlQTHoo)rlL!kqVGfj?8j}S;~#@261Kf;ajnXp#K1quTOjCDwc?Nyd?(GK*)wsR!6f6sy>MEFz~REe>vvwh|5IIF}!sK?hKTF^Y!3QraF)AgBG+?=E=^Yk$W_KuO03)wp}WO|{Q?HpX+@gC;X=b`gH!4V4E8?|^C@0W{{5UcxrcGvpJ)_r9~|H-}3I`f&(!)cv}uq}LXL4f^s7zdhz`zAzCrdsSWwwni_341VcH`<KRvH`jCYOgY))bNKV>Zsh~D7QZ>q#_@^ltZuw(OMtrOpHI1d0bG*;WJp8)UwFx*69+&4ikQbNUFnZG@Gi#h^X<|UtRpzr9WFDP3`++YL(bCQQ=jNlr*N8^p&StELb_3KIbIS&v5vzi6;PKJP}VTma?zrPrF#n#;-?-96)q<hCCo;GInen?^B)xX_$DYGkI6?F_?3f{k$`fgpUEDkgy(|!ppMo{oL#Zk{aWaiI(mW{T0^PP{ojNl`=TcDJWrZyf{;s@(cAi5PXWA?3mjgk~6nz%h<;ueK_G+K}(7%V(A1#cwA%H(8}y--G~N!!Q#wN<#zulOX|}0)J8xS1G3srO_5k1IR3wI3|_`9oO1E>@p~M<yh`SZP~9{mbm7O69l%<$5@;82jWj&tIWh8=6U424k98o;s4|WvgK=lNh6O9A>8^o>>4h2mhk(4jDhzd74PD5WCrv{mnEU`Sgn*4z>)|4FJNW#DdOsiBxjPsF^$SUU6bN}x*TDf3;_fAS<emDd>vGCtFmp58T>a7|(7GFC#+U|%Z;`(Edha#@dMt|<F=lR12+$A}0{xpw9<Oe0LcuWlu*-iKKN~b~vZ!lY&{=&S#+dGTC0a$*9i=eQ32U2rblD<bM{M0n1Lk@vntoqrr{&n2o-!Q}XX2iQZy!)2A<Nw|b2uOZI|Y)c$A{JR+dy2RJZs~bfKPI>XiL^u;DCBYpzQ&*E^Wusw#w!4=<Vq1KxZ8{A@dZszJFGb@QWlOEvjMP>zW?xCtapoAB;n=^62GcW;lKtKIuT|P*;c!I<KMNi%s-uxh!zWWL=~*q{CM}-psg`?2%5EI271iTM@F>xjO#sXo6Qv1r@01w7~15$rt#Cupuqo#N-kkf0~=wgp#8O5KS>=mnFtJwjnEB{7>H|iKiO1VIXM6#~%hll+ZU?6BJ|pj=2QNs{$?wJX4zU3Zo~NLgJzDzlLT~hDn|XQ)gT#jiB8QWatH87;V3x4?_~M|N40&YN2cdH+`2KPGoXP!-|cyb?6}NKb)%&8Uc84>*V0weQmZwU8Gd?V;i-{(MEuJQ~{F;sa57RIPsK@D5lv%!y!q@7LF_L;#lBLD6<~%P-q;RzCKa)x&M*d>kpb_lxI;KFB;rNydwJvSvDN{y6n_oBMlG&-tCh15c%M`8inP9d<Bxn=F6A2bI>6^mizntaaoCu!cYBeN5B;L54lx=lN_KNKbPxZ`C49WOnLNV>taZz02F{8t5PJc4vi3-(#LgxQ!{ljPNB1b9qqmqCC1)%Eu;|_T#-;OF|S)sfaLvJ#qZ)-3-9?!Taf)`LhJ`UR9dhUJ197hj{y)CasXcc|3SOyfu1yLG&4L9e>*oRVUXh0*SO`lJC<wE;Q0xkLznk^)vdqPzlL$pO7!CQatZQWP)3Fu07cW#OZ3D@B~)rsIsiH7SC&jr^BAWVO+GYIRn{OH$CdtsQ~GL<EPUpe{V)5PLTjQ`nb0RxHQCt+g6SE?<U_1QN7<EA_`JK|dpm52OAD10&rQ}~E-Y~&OweT)q?tbuq&?T-fvt`>-nH^mdsqI?m=k?V>q_618txt}Ks3Zz{au&$!8F?T)v$&pKXNU~2zS7KP$kLf05Pd)SwVht-w+0y@2^SJVzS_}Pb5PN(-_}7PBmFixkH3i@(rc-P2&}VR(J)YB;oXg>1|^HEc~O<;aY%Hx}y#1ulE=V&N`$RihfC3aT%aBKRefG;2Cr!rk9{!H4oioFtt1VMW*{ql;z4UJ~Ztk5R;xOkx<&YYgx&RrX?Elw)tk=(_E%yeS$%nd6AY$9sqtLDN;(F=A$!Q1|Og={4xatB$mMsE=N`pkm?yDw?{G;1|&lBg(3Cdn*s}aU!Wb7P-iWynV}7;T}((ovS9+G?}u0uD?O$fJ>TuJ{%LskW#N&##z5{D^wd9!qHZ(=J1p_~tpbK^SE`37Hs5GsJ6P#N3Wbar;^iN|((zk2=E6KFHD&7mg4s&*RwMi|6M(!0GUj7Zy&$mKbx@PT!sx;P>Uo5stct?SE?sl=Y6yu&m9AnaU_qqC*0Me!iufD)EuOaa7=2cewI3w)G<kJGb*=t>(`C?6Umea-V*gVP1gMQ66=bflr$646(}$Xt{6yUjr*0dK%k6gXaRmJkV&C6gUBpC4V$tN?s3cm$stQa7jz+YZo0oU4LOZW!NL(uI_{+Dfe-!qgN4(V&w{3gCJ-^vnO^G`rBHna4lQOcfL`CyYYeve6sa*Cz8XBL}cj(SjtuKB<^;EW`J*Thsh#Fx-5`TXJYpBczOah*9KTyrmNhsf|&3VKO#Ra-n1B<xuF|UzjIxgqtn#bbY{)N<4${ZKa2bF6i{{n=?d6n}DXBqoTm#$nAZIWWb`97T)3!~Onb)gd&J!+}bQslftlH0e!vM{`iQBl3n$|8H*#CA8U<Z95T+cVNjd3a^!bVlIfRFP_B#L@=ZwVjXhk3{ay6Sy@40xkpR+f|V>gz{B2wMx(7nxu1)l5m45P=<kv0RF62WbJ{18%bB5dOsh_ie_+>oM20{3~0E7@8K3pN%rlJM-vuIbo72M1(|P+*(@Up%&gB~y@4gUo<_;J(R)u%uWR1ohJ-VCv$`TEbP(>4K!E;3onsdyD3n~KG*``7DHJ!Y9T>_2D7Q!;p^`KE5EAeQB5j0PV9~-n2sgP!2ffg~RO||c6e6Ab=@UCxWw$Tkxi5||NSny%utfZ;V2M#BDTBbBMeOTWifsDig~}wl3kp(G--0%DZ6S>b>oTzwHB+sB@*oX*Pf*n@ko8fT8asF|=vhD`e-tqvy?vO2I4_2L>B7XmLSJ==lS)2{XBRN|nUq4u1AZl~V~Sgd@}+`gbFBs*+uYy{xAtSs0OWttXpFuLYqD)~1{if8by|D`ay9-#S%_E5m8`_)S-3nBACeiLB^@KB3Gxt7@ILMk1x~$`3c-DJeaQh_uS1gG-ZPk0L$<iN(wnx@ZjoYBEgkr6Jy7Nu$l%W!Bm8u075vpZHV&f6ie{zkM+F_M4{9fi<p|7}ZX|<MA{cvi1S1{lpef^Llnj^CU;QyHH1HxS_(8MSiVqbg<UyYx(`?sU<b!|mQf<doZ?*tAUKHex3!xldgWyo436&C!cGMPVxKOm<BrL;QHZ^99)x>{?p;4^w%aq1r?6qpa+;%OG^cg7`1RXzkFa=pAuVIsz=)f3VES3L?*V2sDpuRwhqI5ptUcMZ5@7V8-jg8&Bz<7;|=zIvIqMkwh7w^G#?1|iLt|SB)wG&H6to;SZygs+PdTBFCXz713Bf7AzjXo0<&|ln`@-T=2iLhu>vA8N}4!yCpYa=)?4K&w(2+1%JqI2Du=oSF)Y5;(r4gXYACz^oFm;#w1R7iMFY&4IF>YE{c?8sV8bYr*R?K>XsLJ1%^5V2gc3o^COSb0nga&?Ze++eFFF;NjxB@hzfkA2{}K-~}ZOIbP`rkqO>NS}wCF}KV=N&kvN)}(*_dxiNi_kJ&68BL4fX?v10J7xz(jc~O{EY59=s<nD=TwjW{(Fv<=75M@qi9mQI9LVVt;u0^qBe;GuOo=1F=(29sgAgv0*^9aIb;|a=O~A*m09y?sM@+4*{9Li;B<;`OTC)}?^hFaL*ad#jyx7?P!51D}OA@GrsEsdGi*gJV!J7p-a+Ne;is3%4PyL&;bG027y<4uP`KPidbUda)Kb4;iVB{RPUag<;us9X{Ku}o<S$p~oX$ddfMW285k5EWCcdz=Jdn<qE7fAvjz0EFKq8~<BnoC<yKyhz>2JHvIm2$EX&&r3K(wVOh%yLRq^OL^oqLO7cDBVOAMZ~u^Cms=Zd~YD~i3?zQ37P#=zch<SC2153RB=Dy6y;M^dA^PD(f9A_w=8yO<QD;)R#np{-qZ#|IaM!`zNXJA*E=Ap=3UD9OAbH$#?f4@8B9L2zS?;f`DXBHBdU<(5LMswQfH3nL&4xJgsPS9VMDl45noq?0Q9PXjV7-3snauPpr*v*68mQ3z1zeJVtHb*BFJ`de?x-(6vaCiSj&0CoP9icB`UhMZf8Wu3LQS-hWgAR)xb#R(|<&mJFXf$9pbNrKP+s4{NuO^!2x1_qL+cViYECF=iZKpl#DmlS^{>kjF^Hk(GOg8Q4gDI7JCtR&_)xDFzXHz{XEzXp*04uQm9%<b#_@8SU&(J_gzK~ivHJ*=-JIM{Xo{@!qW%2XQ!sQh?2XHWv|54=VnhA^}~~!e7}-KqTUH*V`3jj#7Mw7!&0-LgL#3tfGQ^u(P$6p1Def@-Zcd`2@~mmlOJ3RKEpLATE7qM+&O|tD^3IX%X71y{K@@tIpmPAwHQ(o9yaZ|N|DTc6)6geb<_xKdC7EIoS&bj3XBS3qEOD}XVJ`7T@+Z(#5wz-#fWyaAmv;VAAn3#SQF+pEgj$2==$wEX;@vV-f#vEKbA}<Qg2&(b)za*YtAzRu?}oQqXHI{E0&mj1wr7wS!*9DM5H5CkUs-FxkWL#n?Di(+h=kvnzXn=^P10wyF^ulz-J-=XU>|U89Q2vR#rYmQ`^H_9!3NdJBcJj-d$QxzOi()k^x`Pv%i$O5oK&;1y>vbLf)kN#HDZH$2ZorzzO>Gt&?8@^vf5^hN=-!c~27Egw|)bmWEx#DU{`7?bjwt&U@@>ZGfVXQA<_h4ng^<;5L;Gh=}o6tp-!gM+I6vBP@M1-w=P<OYosWcr+HF@mGM_2GO72pv7ED;-|Ugh>KVp%YW&`VQaC7Gu_(6^oga&cZ@B4lqsPcmu=FfKGpTaxlp_LEvafsur32{KS?Wr$@Tkx&M2h)I${~a=w>$6YKjv6dS(Ta!~I=_@|e7kSqkVY{o!mHq&lI`rBP+KA5FN0nY2r(A(y%>Yf2XSqP?TXI=;hlExu9apfFmWJKhR~FnAl8f(9Y$Fmz%?u<;(L^NrQm+MRBAG{&@Nr-Q;W272v>FUN+)*NI-kh<Ni|uT3mypV0h2E?^_=+<4~*ikeVM^V*f`7WhQI&Sex{P4pj#uk>^4{E7GoyzPj(J}VPphaHmCH8Z_=GPO6)9*KR4Ufri<fuN%wgZjJ4O9gmO$9(><`lx6~kxwezO2i!w48vfQ|EfjZ?gv@IQb7txs|$<{(!}dD-qiraQoWKC1uSa=C9*m15fWn8n$?7$4lGxJbwXx6_^RU6%G5yp)@+%^6LX+x>JaUlkN}BW45nM6Hb)-%L2Fui>Z{Xt`ejxKly<TuP?I@%&U|gL|Lhqx@P<*>t_0-l0%op4YI64sYq>rClEA48QiYFc{eNI8bF@-j0C1}gfnH(hQ0l8@&KRZkh3Jnp5a?U2!b!^El~)lG6`hCwM({{!#!QC-EUF|{?11eN)Nw@S>gc(1$u8;Y0AdieCu^Yy0Dp`fF>_N~<qy|+Ib~?TmQM4{|BQEVB4s8G*<5+o?z|E5q^u|KE21gS;Ic#H>e0wn9d68bl^|&vssD;Wl>2f1ILK2${v*>HvxA3O=zvO3w$SJDp9!qeRWVQuDlFHWQ0#k>Ig@#azTQIVUP6-u;ji^u(vU1WJ%z(k6t}}rB|VzkC8`rF7t^>j9mE^fLw!MqzL=dQI9pl-$v<Q{9+Y`|<@}18;>M1^qzvSpY~}_;AO1F(aV)!u3Ie5ijjG~IEKr|BX~cY>fCoXu@yQZ&n04xs()m<(&L>0$!izYctsmI1fw$`hdJ5^Bh)3tN+zh*77I}blHZe=kSIQD@5~$D8>p96Uc#?c!hh`r_S@8cwLj7~5g+FUR<23xD*y?iO{V9#hHyq^igs!zU!8Yk&OHXLz1Atz}BnN6HoK_jrUFwohY%xW4Q}e~x@$s~_H6-@LcQjTNGNGpQhGCPk8A(tEDfnm?h#QA9oZkmziu+(Lgsb8Nj+ZAk9%!D#jPHf9wz|z7cA$-10n#cVF)L$=)0XYfDOkZJM&~X37Ya&N(M$&^dO~aP44NC6`1#w&h)+@F21owRp|h^>6ouW5yeV$L>dE&>E<4DHNK^=P0?&6aY9dFc{sCB!VsSL?6pWQQgKkJ_b6p~i+Za@*MxJ}bV>*|#0*)iH@^@OvEMnANlmFWQlV^E9s=+!M7>X3nt=uF9?M6E9oMBHH*=gzf)E#xSMe!AVGp)m9DNz(G>HtW-#g2qFBJ?vI5+vTORg6WJWRob$`sWG#o<1R(Dfsa87O7G^c741Si^1}?bQjZ}-;|mi49*!jk$)2nB;j~oVX?&`zH0>aw9BN+tr&dW9E_?PbcaC|VRVF-tG8bP2ud5)xL$bJ+j4*Fqk_~uKripXPT5SI1*4`?K^og$9hlkcMhbUaIZ3Iwis3oA9xX|M0G&!lUFH{W;|FGunOV);I_sp)$GXWkEp#@7dmi55*8sMdDI|vY?xM%Z4B#0pBx(M&>K8Ie!?A=h?r2c-AiEoZlq7Hz%^OZG5JUQ?Z&*>lUAYOa#oUSKr#cXnO__MosRz~<EqkWL^uV<nkdyhMozQS96l>-uqbIj$<psgE+dz3g|HM3h?zGQP3a6S}eV$=s4o9fB4t1A?nqo1%Z35_lUQ!@})nZ-JdkDdxnt?ho;=Rx_|N99x2*&=mwa*k%NBmqi5H^XXw`Ia;tw2ah2rf}+U6rn$++s{`7GI$W!OAUy6m4<tnsAF4Jun7;5ql}d1C!O@og+gvRqGCHaHP}it!Kn4XZoUCUgndjUeuNMikp0gS0Xy^UT`9DQnJIt>7@2NY?*d|%Aw2d*<6gr5xF;-fU$~-NSs6w6zJ&!QIFiJW63h+q#VjFbK2CO!cL1^&qGU5NqZav7vFJ8$I(2>BzDa;Q(#D%>?UxQOw+V2h(!R;sI@Dz0N{rhz&0U*-eYCR<uTw@uy5gW#KtU|J>SdYo${(<5Xu3s2D+*JlOQ@odN^?nU_9y7ODnN;m?n$x>N6a1+w=$=Hk3k=^5N$lz1w}H*sAN5c_V`<LI)uYClgF+Fhk>sDx>fOST`S!#s`LB=V?@7<GUy@)n?vi859mxERCB)L?~q}9LEzOoRx!NFv&dz+JpS9zlrdJ6)<*v)3hnGNXKg{X;Otmnq(oSf+xS8gpf#V6uhlkce&+YFN6~|M$hKk!M4CAo_MM01fo-#P=STMamUc<*8siSJV4GjuD)sTWk@gUo$(U4D;pgJ$SrkRoS+%&pLjJR4d7s~$L_esIN+1~t{@K`w766%|F_DAv(aW7ME{*)gbwV^wU8}G0T)Y8E|4auai;7~JN2c-WS=2KmTD@dqsJs<!^p~!j2R`X-A2JTikXYyYx#ui$gQ%Als5xbKaE8+qMrt6wmKI#W`s;!g<}-qoYcx`*x2M>5|5L@1yo@?U>1Q&18NPUB-97tBZoKT-?!wMm~XzEo^n!9ZZ@KW1n~q>2gcutxt>gdXd*>?(m6dMimosxG4q6WHPYX1Yg5^pFFvBuPlA&Yt`xDIA%GHolEo;aSZ(DqxC5!=mJNi?;5q0A1=7*NOe<5Rh`dIykD{?NBQR};wA+XhD>g^UX{{6qK=x`*pCf>~2&NO-KPV#;#Y(4~R2)*ro<yP{Z&8O=q2-6$vEx+S>TVJ{CW3@6QKR{(!P`@F!>MTbt5`_TAnI<~RpWU6y%?sQGPGH?WIVH}k@^50WQ>TJ6i+mbVVcBzsfpfMlfe|ZyF??AK0z&@E9hnSWFnZ3laZMWW!wu0@?wP*DpnxrkK{4^RYu4w$9Ql%{Daw?$lz4^{8cuwFUX!-axuctMaZfZv|s&6dLsIbDy;qHIR2?rKLkZf-&yauUip_!1IH&nI~EI`NHyQMG8qCm&zy!$xr(q+!0{5{X(&jP5#bE44!r%64%u@MTkCRmwm?%^7P#kHR+Ae2VqyNpUt=0Xs~5pnI0*K6?Q7jU6+*97X+`<&sFcG7&<J~_{~y1c(sGok=Jk@93OdF?$DfK()<E0&OM@XlCF?z91wc%97aakp2a{|1gLFS_{2?e(LV225CCiZ<#BIXDi5(s)Ku{`Cm0hWnc^tA9?%2AE;}Q9e(2{GxJ3%Mo?zS7@q!kM?*NK8(E2{&XA3^w`zCeIMG?Ders}_ys;G?%zNLnFY%^thoW-SuBRoymN)F7p=E`X}m)$XJ6k{XkhAS+dGlYDn&YgWPFM5Yn_MP)kXg6s!&k_^H=zkta9quY<d%9y-J_;$Wz@cOY6XC-8OkL(;T%%e<iZ({Ln>FXJGH4PE<-!ev{Mal|Ef6H5Z0V%h)t~DI&dPXDa_jx1)K51i5tZfn-sHe?Wl@{VbQh+-5=}BW4x*FwRB6P4M$DOy}w`LMw$BT0vX^i^c>qx%=*0@>nN6HmHU!_i))&^v>@f|4>O)%9A%}KORAV4&PM?K|cS_elvSeRorO)#d|fB~PBSP|YKhHaHT#5-JvoYNH=qLdoz-?HUrKs~{8;*$L_^#ZUMaAm0O{v3WuQ-X@h*y+pk+Y2i!gJ@<&^>4nep_v-&7;`Y2Ry!M1+Fmp1_75hLlwQJ1O9+be=c6D~X(5`_J?#Z6|79AGT^xRwLeO4Zf-3s^Vv?y0^GttE_#iq#v&vW|=ePw4O=%|Kqj5)Sv_mX&$H0%(^_`oX2jhT)ed!!~Gev2g{N`6Y5<fI|jL8S)07HgQ-R!p*nHYt26zrI^EY{N3r^wyjYBGx`WP{}fQuT%Oz+C`fk4*Dt{d)ODi7lrdr3_OZt~7fBkA=znA*x#`w>saCO@wap0pu7iwOnjOF;rX32R%2bhG8_P0%rvckwns1L}*$5J<#=n6)rysrR$xY<FYiOek`3VT$V^JK%b*_WUhOIS&kUpGm!XYw}8aMJ^mvrv1^jtt&xL@_prAPMHmLi1H?(fKnMD#Q4R<&!7px=AM-|{a=F*H3OhqgG7x*AkTr2p8PV`Fo)SRyX&2i?MH4AT&;j@eulKCl2RykT2he1C8B`_;&Xk{!hz=Z;gRXxi_0PH)?ScEiJ*GUJ?zjY&?9-t4!e&W}Q7>AW=b%_}EJ=6_{_QzFQm8%!{opuhIjxJfwMI4>L79k`OYi0WsCE|6Ia}`m0lqy>341Yh!|No0Kg*r7g31=&+5b>F?%BSdsC>ZFfAd5RbFgd<VaYE;rX8E6MjGAlQJzX*KMb&wtx2MQH2aeipXU9(AwmqotVgC8B!ZKAm)9jnCm~6jtemXAP%}f=5yY7npQ4re`V9{^q!~l0NflAZ&#F~vWEXS*Ec7s^Hwo$@Zj{5$PyD#G?c;Ktv+}pX&J{xP0GA;3SC2gmMg*&$o}9uW{t{-b-4Kz0nf~7pQSK!is&&hpyQ$F+R)SsezHl-g#-|4g>y+5Iu$gRkD!gbOWdt0hzw$~;6~SIFg|hUiW}rzSkcGshc{EONb#r_^Cw3V5C1|}-_b^G4%M?x5i~%Lk_5=rb7>MDID5`z-k5rr07{Zi=Kqa2|ffiAEvY}4HMXqm!b1MFFgZOM2L<({leph#u9i=rmxu63*^oS*DPG?TMMjT6WT(q16Gw4`gJve(TJBSu?{t7}Q%kLThK16-&mC@Ix;eD*v6UA#JS#_uC%v_SqbAl{Yaj9$Sn%*JTL|#i5P>FrHR$eEkRKG7H43o`Iyx@C~hxYJwF6d=8cq6GPFp#^qy1Amyf^AnFE>Qm^BtBtU3LLJ|LomSKA%l38XaD33<E<+}EEi|Sh0LOf+Ci6VL~zq0OPsMbWP`92dCxciAR_E1yaD;DRBx{XK7$hbYNXoqv+~y=CGb^aEiKZr^ezn}u5@SA{xdBf;81x9JWw}n+4}pK8NJ>*5QmHt?e*sBNTWa#@8d+XC}n6nU<A@QarU^!+D1y3sEX5Na_Cq~OWR=<LUPC~^MJ(UGhHETRFfs`5zOdJq`?MYm;BtlB1jv<kl1U%_sw=Ed4G9nu;3n+C<9WStW`{9<|}==vb4<ayQ=a;lj^9-(ia5^Cpl=^>1;_3QwlU7(3vC!&TVMcObQ&p9Q!g&5^3?n0vaNI?7n;j_*p69{poBo1%Y}o<m8*&l(}0H?sN`$L}b!RhkbZX-vWpE!_z3rcxiybZGPP}qdfUqKCdfMe{0R4avD95^Ogho&&*b^Jne(wpSX*Wz^PMhzpo%rnF+1t3~A7r!F@;b7GwyV!PH!D8~B6mvBcNGvC~peWb<dZ@c)<jRSg=qt2n<nIO}|mtj-%a(Tj#LSjRMR<}Z6mw{pqvN+ne6QsZzBzG~L+p(0`G-GQoE12dMY8+2sp4T-itOk*npo*dpdD4kZGAa-nzlf@495N#ZediP(;51tW!B57?#la|lszp}?{OmN`HGBJ+bVeN;+^*T)iI}8^rhUBd4CHV_fGQBbRT7^Y}QeTv{#SYA-Q8p(gha(=~BliF>Cdm{1)ah<f?nWg772(K96*V0;ad`r4;EA!xq%Yt0&FFG{x9D-pR?_nV!Ic@5OF(FyPL^$qv?1R$Y<q+&e-nK3&eUM35$8Jgxc2%N!l*s9rB6jw;DbTr5K|r)AuNxFoO2<fdrTG1>Hl+w_CE(Cq-(*+eN^s+Ddgc&Y<dULxg!v?kFy0+)yYR5ZhAuGOj0-u)<Mc$CRYPGBShz4AVk!onoq{m;&MxnoUT@gf9?YYMV+F5XG4YNcttrd@{MUM3(VPir)dG)Y;jfyy93vJW`q99!v|xN0F|3AL)8W+)WRipS=Dx;gugyubibzGGrbZY;LjDuHVjtFp%H#mnsucaNrZ$u)^-Ilryq9r9Y&*pfjn2ku(Lg9`x^nAa-Ae7nZ=;3`uw6KoQ95>KwF6oa#qej^D#}FU&Wx#k$KH5ctjNrZQS;K3|}K&U$jB5+!)$Q4T4)%wZ$i4J=$&x=Qpf>wlKk<|Cq>($DLDoo~^>2RR4uj-TKA53T<zF_;#Tw(e1|8fnD0~_Wcc`0#4?Qc74Cj_5l*;QR^g>iu4z^EV{&*9c_4y(o9$Ws@0M^pruVU^VIRT_mdK{fTz_sY|N01G(&@0*K2ygW#$c#^p;9w!O{pkRuq&(BoB>gNM?sO24hcpe#ynL0rqIlIoaBqFVamw0|lAv#6lV(q?%X@bq*%E!WO0Tp^Dg^+i1yb28@vE4;a&z1OBVxhT)SI=s5YU9#ES7N7g;)ms3WLNKZ5H*`N0FOK3X9xRUz#h#Ye~BJOdmE=|XCxY{Em(Bk}3zQ}s+$JO%GKQfioT0dck!GPLp>IHL6nBSN_#zr)+^9ZwJZ}M1a+z7zmHA$ZRo2EM)6`o)fgKgk3kWqDaUVw2ZVDd^80CAm;vF5}NFOH58yI&aZ!2$vUVAp4{iLgev1`(i;_i`x+l*dppA#2um$H^0cW5z={v0vaX8eHrkmV9?5FVEQz4T@K@pY|)nXrKyk+j9i4zac)WJE)kT;qto#QMj=s@xai^_dt%)XPLw-Sp0PAGKwUB@?>@h7A^OzsT~|$B`+f$tBiHss_4G;{?5adrr&iY%~r(a6u6+C_q1Kaip*G?GIlec7NI0h>0xeY<gk>{EOE>NiAz4WXY6?{>cwhtwiDTCz0=OF(HmrP^nM-${@W?`wVz8xuvU=ro1za#6^G%Rq$j1&C?g6vTE;0Y#7T&f5*9mf+10sL#lD2eVvh)1BC13es!%h!1^R@-qm5A{MBv<k&+qOw_j1-(%`y9VLOG>nqkP~5aK^jTt%99+$Ua;ipsIo;GD7ADvQgXFShBCiN*Xy%tUs|Z6SWi{$lfaN2XwPnlILJEuaFs3j7bK94mepqgq)>f-3u9Hf9To%d#pyYRO$1~i`%D*7t20RC2cI|`Z}-6S>3IllwS8Rrq`62xY57}k})KN$jxw)yunx$ge4pC$A7^Si&k5yO-J>zIkSZuGVTRilrS@3dJgS>K;QO)Mg7w{M0wKOO{Nk-p)wc3+Gt(7;ZI4|(L-TqdN6`0MYK9U#&DxPb@7o6q+93`h2q1A#wYpsiyTnHvyTmyJ=y-CbB@46dS<iC{%T;ahHH^#Gd4cmpr1tr&p@_s!8>BovSy7PZOhb_Gf6Oon*w=qZ}Y$bR~}T}ajtzkL=`-*&4Ek_X4N?vkQ{0O)%8V&&nBEQaa~q|=bMmLvM076T=mu>yKAL@#Kv@9%L<|yGoL2mn?z+e)`5Z0i&(cZ3WY57h_Q|uR8fW#RSw<k@=+h>$wB{*&V9kL2;izCPr7>6e*U+Nx4vq>E}>UKCILWA>41ms9&q6Ez3@yxTaK1d=&LUM0U#CJtj4<c*O8-L1;fJXytb#<Lh4Dn7!Q7#%7wmBo<Y0<R#KfDmb_*f+54+%p3EphKC3qtBdI7?9?OLYb{4WaxUTq;OiFs8nlR<P<Jt>m{cH8*6%<NjGGV4CKy{vqYVB49T-J8VHsr1wel6R;H5ZvmPbiL6&7%2{knru(Yu7~pWndS~GszE{8Wsxcg^<#VWTcDt$^o1#P;)sUa|2u(JL@OTG5k-Zfhm9oJq3{dF!|80E-ItLkKI;kEb|mcY$W)TXZ++!FS7Z2&z@1gbbwN3c2sn;BoL*EU<<J$EwkX6jW+jyht9Jzgy1?6Ddmcl)8Y!ja<!{J*oj7)J5p6GycPCa^s7Yh%zc2_9y<+$8fb5LZEH-2E-})D7t;1~1>s`}L9dV!##^jQz34dxXy_xMn|eRomZu+g=o7-MHHbxblw4a~&ZYE4iJ^av*kiY=>#!VpV=*?14+|3qCe?HX=%4W)BsK`G^FB+|O$+LPZ;LFE#+4Q*RQ8+f0$redNXtZW>8N56iJ5cr1@G5r`eY)Keh5I=9j31;AB+Ue3S+@YYu{u<f4I;=;oks$jMdfge0TPu1edvT)?1XI_j3YI0UpTkP_l7`=UmpTBm$M;8F(AFp`1ajpE|n`=*@ivfy9f`<T@D-o}p4bzk`t^Q63D<ah-uonO~rv3eE~5<e79wIL_-|D^&-Wlb-NHe^9cj@q{?Z<m$l6^eV_Lmt|-ZtCSLVeH=P$zZDPvJNFeghpK4_Nq0c*3|!N9C<<l!jy(_#6$WZ@L)(pqCc_=eV%Q(xMgec1EyPl(uTMPEh?UkAMXAF%L7zMZ_rpnYi*{X4L+9Y`;(92YL7thq%#LO&Rzh^(S<UolGN-&FBsY%)kZ*+e`Fa36=fZL1$e)jiq1Q2^ch)9@Nr*CSv%iyp^>kgpGs?b+NqyRnUJa1RQacT5`junXrW=awE%=sF6QE}L0P2URJOMvpH$Y!%E%MO%{G(0JT%^Kco&bFyh+cCb@AG3JReqo%?W;_vb5R&@YpP|}O_V2rQ@QH#>4&4)`5;pO<qLc>cQ~;bGmc)oEhrZB{vk_l$xDK%ZUIVQ(q|P9@QLN?nz+MZ;hv9udB`^`97zHEWTISO!Z+IfeyL=KN?mPNFRub89(7g)qT8m*!qmY#f(c~+l<DtgoS|#56HgS>VHK{hb|<ds9`2OBegM+0F3!PH<682c+{3MGR|$b6@JaqBI{DopKMs@WRB!>eJSkT?|9<z-nh(bsT~6!Kyi3}rIJgxe24g~qc;IiIYK{QRfnmcJxPVu1*bld`Rt*otTunM6{fj-w&N*@=_7#;!#4vGKCP!TLA;e-y>^G)H=qw*EyE>ML8z{-@)`r#nTfqqfI~0NyIzWr1Dq^t}l#04<YP-Ct2;<3OG=*wrRb7#i8p4FgRAE$B1>2qI5=}>c-QF)jt#U6esy9_c-g;hy4nG&AG~4;Lf(lxG94a-B>W(&9xsE8X;2{i|)C{(v)jh@ZFAQ8?6F2w{?V`->w|A~77W_q>sACcR#%?X5-tzWU-_><GbN(WFkdVPAm00LMNky>-duNbXL<rvA>HR(Mij|T<h+tEjy|*MzyP^&d!Fxk?#bi%|h-r-wi;HXppRZ8aqV=A$fA>eqD`qEh-j+^cml3Ps`??hy0>=#jZsr2OfzMZvLT_t=Nn{zIOwySR>e4#~BBrbR-8u5ZuABw#;l8n`@dzU^t`F8%E>2HlhN%ze3-f40^6EdMz~tv@PA?$<B1FR@*bcT6Tl<tIP@tJ9pkVmi(+Vg8dXz2V;OX2S#$X_EGfF<vk(C&@rGVMgE1+DEL2XB5eDd8Vc=?i(0LMXu3<Df7RgZ|~(lf;P11l;^v`Y7vH4IW4Lw{C2Lo<OhhuU62-IX-7ny23;dg35zCe}?s-#Tx%+mk3SHcXTQyez#g#YVcZTu#W;N8R86quw&IQ?0;Xi$~NVDj)LzX(2#ofdKF5faAb<z`;l@Mf;)urbyj7doL~7U|CBAG!ERdB9Y>a)5O{~58Wcz2$$8uvL@t?*@n=OIU#c|Cwv`*Mo?U8sk|ieI(pf~S2wGk+Ft!h%`8mZ>0!9hp8_MQ<mPk00J%QGKw{GbeapcKy;Y@(n>;$021K0N*>d{xJZ__WNF3L~25v6+!0j6Brv>rl&+@{IRAWz17GorQtGoFW)w~UoWU?UTPzg*|#hpV3et#LVDM6XQ8Ded@O8394@i9d)(B)a%eGLGGh>#JXb@vr#aAxE8CNrZ_TSf(7N`JFaEcN6Hzaq=se$?EtZF4zVq3lx~TjDmw#g}g=Xvt+Iu44^ZOER1hxQlXCgt@UMjr`pYZ(yOm-3e$Bi5&ohh`Jq;5s%|V0-Qe`F@3qED7HL7$FhfD(ES>}Oz%!M%Evxtc2VOTqcNjGmf4T5x5f6=h5FE6T0lX`yi7nIZci>E1pnqIaOQ1e)uzn<-wE75y6q#tbLXfKEo<a7YN(Y;^<!Obd1aDIfGohVtS<4dTq(q4dE3)Tk_ZBe7+CJ(70TpvFz-I-LZZM1IBh+TVgfcD64gWs)?)AX=`Z4{hW0C~FUvAdXQ8yqIKGP%&rfOez-D$gz5Gp)N}(KN12xQ{G5C_Iqh~E-2{VDWIrab$>}h!36*iJ>Am&tUNmnN<<IGz?wY9wsLRPx;?D(Vdy_R^hbfm>3a`9|+n{LZcmEVGnk_nTh)X!wq#ddKSGx1u8(&B#<8p&%AJ>^DSH@0Io)`$}J)AVI#@I(4bzxzP|NClJxwQfwL0F&CC==rIO0xT%cq|R`whJXz*ziXAD7Rl`%P#adOFnoMGhNE_JGK_N3m{*>n$C0Pv7@m95MHzN67p?w^M%ev!(4nXAO{M1vrWnXZMB*$f#%TdK;19d+Jka5oQtU?w6cbB|RC{vr+NZpxk$hOxQq3owJQV^vl6;}3EmI{(p>h{q=*=~#dNXIVkwKZR2`N!{04v5?m`<_*30~L!wfrd*e#pI(ruQwOq7~v5i{ZJE2>TD&-?i*1=_Q(8s7@#`fXw@8MCatRz%v?Nu%4U)UAl--%^i}J`U26_*pYw&)$I=<MAdW|s%G60`HoIkPc>b$Ha<KX6p2t!>f)9-=x1TE4T=PFv87eItV0VqOnK);k*dbBSS7{%p0GZ;r<TQJ-%M60P{pd?_yyeGrlncibyR8^l+6~cDS77AoMMIugp8B20|Bqi>B@$q1|Aj`hZg<^H%F+~`O38)o#p}IqGPgb5adPY#$Gu%XV7Fmds$`NQSngoLS>k<gCwnEqkjc_H$$sKIi`(mxh_ZB4&TJ5E5Vcvj=(0MlN4nxfs>IGk9lC%UhH%E-*UAA2zNJhfiYkd((OX!w6m~d`_r)SIy)7pLg1V9j2BPoj}7&Dc?<J{e)Y9{%vef3L0y)jDZ>ckEK?U}OidsOFVub$q$V2Y>7>||aRv|~bf8fTZJtLeR3WkJO6=`iHYX7B^fQq(8uw<)xpRziG`X}>`?_IqG9B-dTsSs=`-f82d%olMpz`pPU|}FE{y%hB6elZ-KhO-T3AcUuh`arBtEINYbIXZZ1jjvPY|3LoQ2O(%UNSKN6d(2FYCcws0s*wnnPeT#m&KP8)KfX@!r}v=)`<f!=>5qWCL0u?fG@-<qy6{5d!iqV1Ixe*)`RD*9W9#>-IM=y(RczTOfJ8EzF2Wa0|Aq*fzaFICyB*-CmO`r`YMY26NycBf)xU|AlsD|nvVDGBZ}K(SOa?A6zuJX7nIn$(~VT4j>qKyQKUPG-{@pDE`vM(#dNxG!>&D=+CMYSzR#q0Y^|i%q_f2)L<lyDC3^+!iq@Y0md@?zqs4(cWOu@nlHGwP65=|(wnXwnZmD_C$Fg9v**~NvX}+U)MA>8lq9DR<?Z_LHSyv$3l>=<P5L)yiLWN#IAanh^%ogt!jiSP+;!~?qi3rZo<25>S;^m@o>d1Kyh%g3sm<!SHRCuW9eq7=K8fj9uA&0KVR&5}JC<>M<c;d0qjX?sFAXba?J_KFR5EB1-w-sRS(GZJyM^h4>^w`%H|G#CRE$V~E4OO;Z>QHWCIN6G{7QGy5s`dBRa^&V4z<&w<+4*nqKbD$jq0_jvL>HR^aCL}6vqxV=2KSJQiqG1cLu$A8W}RagKJx(Py{fgta4jrtBoYrwucvcFtsQDC8VhH4-xLyZC)t)_R!$3=pd!SbY`{BA>^oKA2+1fWi*j0-KGm>x`7%272{m0gL4G|S<P{rjC`jxrlNjSsJ0OO+p)wTn-+*c!^>_zv@*fN1ARF7KU|+`!uJ)xaC~^(d&h;5etFz|ce-ko_r=CfV<#-Ssj3UU=z#?HwA*-UNITFgW7TVi>J^vq$@mq&kCm^NtgKlBA7Y;ur0_vb!CERCXT6rla|KB!_-m!(N>jy3#bsRScK2I_t(`epetEHfHE!-C>oXT2n0r^1^E_%$JlU@Mcov|N|(f8k}k_uaipc{s<2ru1{Rcx!MOd#T()Me9ylkrPt%D09YVyBBMUnj<WxZ;HQD7JAlQ7n8kkgL_2yWpbC@P7a+yD>AmLHzQFu=Iqupm6#p*m&NA8ptOby3q~k>$^E(ACFB@*`wD#1yYR=VBam=oy_<%Tzi(|VZ@oKcU??)Rrfd#2fkGJPf9A%r-sR^w(?GcDwzz=!EdT0sL|C~(olmX&S~uNI0xM3dZD>Jwu3R+5aKTM(N$KD+3^?-Zv4B>)L@tjX<+pnnU&&ih`rcw-`mR=;))lfJM9|yk8W2AEvP~&x#vo?R4$>Rc<CDg5^%M+5u)5rgF=ksEkRS*IX|9SB2EX&FjMW5UsII&CDQeuI)VcjFT2xJX)*anpp~>!sL8Uw91&p9sA>RdNW@kHJBFQ01&b*zL_^9<kQf~r)H6Npyk}rO*JFT$#oq`(rV30mSO(4RM$b8$3SSNU@aC$l>f7Zr010RgTfC$Hy7SN}vrL*y!n<vPzy>ie1P#}=%`h2e@uA^Z?!pdhkbw8o<zusoe8mM*(`-Qj(n@aW30zSLM?sB9CnWRJHK-eyjJbRn=w`z2_Xxvcm-5K^jpC6ZD7yngVwOf-P!h#2J(Npe*{7<gs%;;PMQbCBBp9AE0`sdY1NAb!CDz}eP<C^rCvuqW7Jg?Ek>q$j9S%}xPypa?C;c}0Ie(cBEc^J6g80A67;~#jjSI7PdM(}@Aw2M=tM=Wx@-nXW+ct?Nd22jjL-yCRlGeKEa|Gov?`+wkT^s9aKX;gjj~~k1!aes6PR7gXe3HUi^B0iL{c8XhV2M#p<#FhuR720o291X=S&eD*97p>^VS!VC*>6`_o_Gc=O-9$!GR4(+)qjn=Y;_a*^xlPjL=lXHacR4#8P%%mIv27y>6ePj;7z_Ymx05gF7ha8+y{!{|5jt7B0|_*m`<RAl&q1&QUf&3_uBzHRaNlR`JSnkTT76LELPu2*`?!y;Ng(ym6tTlNa-(2SYznAfgmV!fFj70AcF3rcLy|kb++!VW@$UXFpp{oCqy6t#$8uHU|E*1@OTCXiA8)8)>fc=Rb=+@APC?k1|#}ylKHD`VSox{0z*U&bTeo5$Ko;s;!yeAa_J+vD@4A=Q2{RCJk>pe>e3TR5&)N>hoiWjsZ^pnR;oF?5R$5}4LfHlo#1%V0jI5$Jrg-&<>uLAr!qJL>$e_bMI#Zw6R1&x+3S9ZJerHThQ&m=t{f4llRa7Cr<jMS(XC8AfSmJ&?@Q@fkYj*}WMtr;_z}ljcLgxzy6@RUk!!i!$IR~g3zFmv?J`EFum<74%JRWp=LRvw0@R(KQwch_CDF7H^=#jQ{a8PL@k-_2d~xA!gI?MRPF*JJ*<seuTcJ3icK|?;q7j;1*wv0SO2x#`W+V8IH>qAFlQZ`3J5l&&#H9aMyPw%3jjY0<hZPQT#2=vGFPMYDyWnjjRcO^U3VO@|-{^Dsr4jRj|K+J!(8$%<&IG+*ZPbWX1Ws#AR$IVUS_l~O)yNKDmDMU^rc2#ne#tmO7pzBgYXOT>aSjXj!k0XhkNr=x*bW0x)Au1dAJF`kT>uaP+N%?;74>aZ;nM^V^Ri08a|voVr*&x5kw=SRcC}V3c|(_n0zl0aqcy2wU5sPIg_RiBLOmTSN|=Cz!#w(vHZt7h)ET~9lJPR@Ih-kmAlJUcH)aE2Oo&z`gI+yzo#8EN{-NhE(grV#?f-iz;s%2k-rKzqTm}32Zu?ast}hl{juBFL;H8m&9WpxJe~Wc`7JI+?{9$(I1)1sFDzxXD$*1a9?9g$Nw`I0b>~9M_$tTJSh;~lz$Lwb@FCj5G%$`*%hh#gS6|aP_G?jhr?OY7>LNXaRKK~3YeDt}&z?$>gVvFpmHQ{5+2emAX;;cYX@j737q6%h;RRELUvB#X_U?UZZd3w|1fyq#a?}^-QwmB4Da{K&yXJB$)xpC_e7j_80=Lu&F$E~l1v7#yo`lZskk7GQq&-s<GZRv&A$T!kq^dT*<lw~m(Wdy%h*C8?v*yuA5$d%cUiXQ|TSD8<A^u>HWaz*COT6{2sY|ZDC@2Fa`QuPAZFZW+E%&eX_YX@)UF-wKMR9I<Y$<TPLtQWXfLpxs9ylapUXc$xidKvgzoz?cd(hbi9cr1YE$9oKKY&{op2l7x;=9UR?3tvv(RwtpL9xhA9&8ujqQb?|4TsI|BmsfksYk-Y+f~w0A7d7%N^=D|iHdigHp8zRHkLD#;osuQEk5B$s3mC-G?^MI9D>D|8^+j@(;lKoiY6w9AstaWw)}(BS3Okx7TP%~3;pon@_YQQ-(!L93%!;4xNcGh>nG3B_Ea&Ak(g1yiUzzb(F8foJS2&9SPx`<;kyzkKacqKNkUv+5F^E4QK`(*&kZ;G38BoR>HPd|8A6$n_AgOd((RtKF-eY&J6S-F-C7rB@FWoYNE1|VoexZs6VXEvZCacL(9jeD3_*yt%&<!Rx^@J0Vq<-EWF%q*>D(|%-;qwVG^o|G3EZ6BPix$(1gzOF=*Ju@$>@wJ{%*E)eV!Llv_rnO`*AuonbBni^oCwGU@b#HS25?FKUwi(m%6tlx8f>Ppv=?5tzD&!>up=@`n@i5BE3W*;YlA->$^CoId_sq^3>;&fmqnsNVrJ614=!cdyorN*Qn;rHg+nG%RD(w<q-?&q%{lB?eYnJ6Q@+u7E?_6EDX2^m*@w3XQCZe-4BQ`S)D4oMKg!_*BnF<w2=RtcYLS**9wtdm)z8(qb+(N6tTpGj9LwGrI)iyrVSz@_QKKm$gw@}R{yYkQSdSpkaq$DG+Df*B9MmOiVab~cr|Qqt(~n~CMet0vAU6h7sPm3!I^6`07YZ5{8m2(w7tix2B&TQ`h9k-@0GFMg_CQ(-VVa-`x7R)nqsztP<f`<;gK;7>IM38RpS!plWqbuaXJGE`U~K~oSp>FdFBnd)a1*Spq}bIFGv@Dba5yBIxYslSM6~%jz!5(zbQ@rAgIjfcDbtGh>3X1?3BUvMpd5}K0Hq;MVyXb=#I-UUs7<XB<4<Pz9$ZdFCG-ZA_55aLJ&TwQ;2q4kd{p+ckgh+KGOUick4S53y(GSeOLsUXI-1G%stkdsii#Ef{V4{CLPrX63x`T5;W?j&#PyPdDg{C(EjoCwv+^2GihLFMM!@JNN1pP)ciFM~A?4(OpD=_ZrAl!iF6#cJ2(W$|Z<K<8NM$5%msJ3?K%UtDG`$0Alr}80d@?kT`<IF}7XKi8GHPfbhHe#x#IO2==gJZARZcbagltKAO$T1eGYbbBks0%4rlMFW6Gs&M*wz_fso>C4*&9U-!sO=;dQcc!)X%)-(}P-A>_wACpc*e<c$}#b-v|O`O3(ur#8~bK{$oS_fDKn-<kOi2{&7sZ+A&>=9NOA<mCX)!K2KuyDvKb^qXvw1wWSa@J&=fg5lrRd*-as}J&<3l^zvkZdT+IfZ9_EKB(@ONy&61q1aPw`o{Ys9p76F}>(BoyUadp)MlQpu*xM<2gMh8(KFlPlnc={w^7TaG7UuIk{)q%?tUmJCDkzVZFJB@LEjSGWg@Qlwkii02n$PL|7r-DdhQtT7p;|v6|CSJp!WB>L*l|*Ja1iiee)_;!cL*Bo@R%0@Iw8KfsqfL4Kjp9z2U@Xn4r0C)StLiB$61WRAy+O56pz3TOzv%0bF{7GS_y!$u^jpZg^+f-wbW!s0@6#P9Wa|s%J7;>l=jBxP-%$UPlKl|@(8+BbUEQpufCD^!E6Q1szC4Ru+;xH9xLF0%L>urZVOSPG=x<_6m_sfh(G_|g(ylbhG@`dh>9GwCPo^ff|sTjr@iLZz-OK>9h|5sz{DiHeYx3le6*v$mroIS_rko6Zqh(Y+x2Te>U(jMXbJ>ezCKQFEJ~sFzj;7LYmqxUBtfGRfqRt^=rDHQ4AaC2T#mxI1&Q%TCpscNVFs#O!##C8s9781y>u_<ug5<uNhmXVQZAokM0zz2AyWS4b*_b));OuFx#IXIl85dlRDl0xz&q4LRUm`HriW4iTslc`CYTEJgg_YA#8Ags*+(r}*xF}b&4~}TMWB?07P=ONL~E`-r6JKcW>HD5vQ)WN{gT5M-Jp8taH>@76h+@;Ru)wi<OxuEwu&4qCr+F@8?N?Ns2kzScCmPQDMltDeClQ>Ss~Yv&%bceRgmZV2`e#r5myI-cQa>k*a>*hOKb@hc&l@^aC~v1Gi0z4joU;03wt5zdzWjQJ2ruDVWy)7KjLH-%6rsSvy_BcC{pS-hR<NmvNUL*&~41(6<iVti9Ar<o7cw&<!Lj(ly~A6O8$0V&{VrV;@`i3W3+aF^W!6ffZ~`r+vm>Vl~)yK8;nf9Hw!g%)QN~p;P@)S<OYQ8k=N!Y$VP3n=1;ux&QVDuzS8!4yiitn@aABcQ*PyJS_&n~g#@VTJ<d72gw_RrzFS+#DIxqdj!D^3y>-Hp15QXW-W@U0=qt|9hy~@VcY_h|O#z7R(<WLqVa}kc;yo~N+cC#r^$pc?UOvP=D&tOo<l3-3U`J?E*zV?;SeO1!2M=GVkk3}x8VofZHjyqY5rujny<O3!HJ|E?&)r$q9^{)0D+U>((2E)Ey)~NvMWI0vdrq?gtFHw8d{g9Z#zw=1p16T8ug9-TraXY-HZ4q8C{bSxv%_G}hA0XlkTY2pjtT%_3DMB!Mwk!D)l`buM4})$B3g%iSO;e_>#>pWdNj3yv+1?SBB%q)Z^lVt`Y}X~@?p-C0m}Xv#>V)X$FO<qi5>+L(Yn%It9SZP43~~isgCFQ!22nZy0^Ib*_PeS;swHUIH?BpH_WIb>yrjm0#}7V{&ba73oGaFII=FyohSpusqLOPwd-RURffl_D@axZyB`F^yq#bwVJlb0LE#^}g8%=sQ*1LJ4E0U<Y>G(GA`l5<_pMzL6&dKBp7t&G=E9^op~7IL+kn+>N|_h1t0pZ|4J^M1U(h=sB}~x0!Sk`KxcfWJu3h<){kbcrY@OIHTgn?TtVls^7Y_aP+Pt%4TM^aqu*PI%VU6WayJGU-0JO)ZVk8R|4pl`=``SWa>aW{S5{sJ2-?pk;cUTVIIG4o^iLm8Q_j6~qd19KBAjj^^X(dAc1^J$7p9bqh2-c`0gU_?}6A&R%cw35mS9k6;Otk1Wc+mE($jEi)GZ!pIB%bFBcd;lv;;5s?6(F0>-5#&l9KET2nMcqhY7Fzy_ZqH0(B}De;z)QVBx(F;2OnK=Q@;gR+9)^+fBTPl{vf?`mk`Y>5KVUC6Z9qRhD{Ne5rr)BlE5U{8%i57HJLpuarc%$f^`W@v@I*gkEaR@CeS~5s=N-_SYrjJZE{oF#l!mzgXhN&ivz<sDParxr!8Qf&9~AHUf?oU@e8}qE;N;J>d6OnTr)K2QZAXp!b4jKju!W-YZpB^1a{Zsya$+=#_LbK>xQ}7ndV2Hs~ya>=?)dwan6JzX{WwD)I!U7XheW6$RxlCE`(Aq)2r*bdqcrawG0z)3pIDrBSZu{2?e|d4_0W<p_KL+gK!V4y~OW8ZIf^<Z#iF<2)1K!{s<<moxViv*Y+KjfM<=AD)EdVBTF)^w5dJQC9#`g_|vTO)@n>h;o@at&al;HE=W(}RT$s7JI}G^RxUjGd0FFU<uGl36@)lo*8nA@MMeaQc`(Tyv`PikPS&J`B!vh^{Nu0>F`pYaNi1IpIokU<@cJY96F<sPz7<L-Pj{(z4L9LH^`_#%YNS^!(E21Ixf6wEv`U5nREUj41B$)+Lf4!*9r-^9=(%)aivS~vQ4>Q%0Mo1!=KHYaBioh)C4Lxb0-PxR|0P;r6tJ3M@bDlr=nHNDZqP%PR00j%?3jHK1hQ`HoJArMKEVw_7m5LB)F$#ZaH!H&j&1=tz3nYKg?5Osl@r-c_+{h<%B#m@aY*}l5nD<3780`KVTOgyrE&~%nqLcqcHx-`zUnCI-k^-!eo`Ud@b|@k4gSQ!XpkKw;8J1=RZrEon_8)KDjACT#rXnFWMVclpnMiMi}si=UEK(A(@QP9BcPn^B_W_lYxrd>GMMMEn$ag<VDjhKMr5Lb7MJP{bRoy|YG)ylu?r$v+#?eYJOH-_`|i~`dRVVbD^ZGf-AKLF#G-&W)E}OHd4j=gz1e2A($JHIl><O|7|M+x*txn|{V{ROURgP*!Mju1nM5Zm_vtVKqs>y*wDPQec<x@T%54(a2IU28BoV1Hxw@Ax!MbfDzriXZJ8**1&|XqaUBUD?Ng}C52iK0Z+R93J{{xKD`slx5R<8jeXZ>86H+w?Ox4>hj^_|53)HVW;s#YwOCBl_tDq^+}Ut@yHk&HOhZMfJ|l?dq*yS5_LA8GpGVa<6T{5s*LK6d0-_J-yTpmRlTZs&|~im0kOd^hRu`er~RMPJluNe9`1v3zIIU=EuiPerm?(p_^|<NSBsBI|+!k3g4XM=Ehg3Z4+;o<5c!*bEKi+%5oD`LgJ(*<*D39?T3497KkGO;Rv!NQg}iSn0k`%4EIR&Hm%Eeyly*6Ao+g!#vTE<yHfZfATHm;eAXy04t_4wV}E?kO;Jv`rRFZTy93h^P=ql%Na7fqBv;0<B@8h9X&trv{7IsX#2*){*DR3+%wZQ#gv~FkaV4yWJ|?9=rYZ3*saAN4(?O9oi%9mhC;L$&6Ci^hg&NDDa32HgD(l$>$KX=+X<a>;Q7U;h~VtuJ}7vdfsOY_d<wYYuTLzPs8^uv`Xf)K`}0K~zyo^XUqQwQ>=jZteWNV)4ZQHU)iwT*r9E>Km)#X<lRr&_xfK4R0fUeU*5(r|zAZ7SgE)b43JI+LmXT^E$!M?lskC!`!GWN_5ghbA-87ECQiD+i5$hQzK99N9fXDKjGL!4?v&3$%N^F?}9ItXh_ZEZ^$JgQC>sN=~Uo@PJPyQwF)}W+a&GADd`!~CdE(!8sJ<TMaUN&MY@Z3(B|M5UT8h8ZX6q<SbKPIFKfb7(k=N1T!PagaJ&uy5#Vy3~Xi!D!zMoJ{G=j*`1aG-mZ;d_Hf*E(AZYqoh9wN%NQa<nRxFsY(-_K1L6BvU0GfkEIOx`(_&<!;wOS^T&lvgKSEKB&SG$U$s^DU38plCvS0GhDkJdJ2MZHJl@Axb65{<AIQz4$o^8;AgqIg<ntxYOu!M)Wo3yyg`2nHp7rUQl)q|qe-a#TelGH;L7iwP(keV8lyV{Q&`Slc$`O><h|GKaa<blh**IJ3_Iqe4aKR7pMP24&t;eQPR(57Y??QE$nZ#bDI2pP*wtD^8Tc8E93qgz$s@HS^Vsr>EV0Im0hIU?t?A1smFTofAUfGLn~xD*MF#!uO7J^ve-^vYclF{W72Cb(X^73VYaYtmB@Chy<9f)=-K7jpWMX#)4%c9X?l8A0DbC2)-M}8*RxYy}2tyxzB?Sh0K6J#DE7ZUcTT=sr=RZDEG+TAX$od5xJRoP~6?rUDc$q~z<X@~PQ|+_nks_BEh{qfYD<`ElfWnfi5hY|uP!qHp+qpKmkE<Ylulj+j@(~n0@@-s-4(^@JB_k*f+%~2S;hSM1xgmXC8OVpRGg;W+B9&0~_4@csd%dN>g2oOCmCK@5v3+**fh09!^e-SDL<Ja=awO&V`W;|>q66D{{x*IK;9b}s?nG^BK<!ea4Y^sm+0?9#N-oR6_BZEg7tsN;V^FXMVX<(%G>Dv?pKG~&bFLB2+Qu<B;R1aI>(jcSI*59-UBH)Ms;z?<s>)D;vY+<w^oTOt=UGhBdKX4fAVD!Ih(5k^R&Sz*T3Ig{hrSIzQRnQfHU}{9K{3GI1;_&E^yEHLXjHW-Hzq%x`B#Fd12JV0O3sV8%ct%Ysa551qXm*aSOI)b8u;UXNH;0IBLoXnbnH$=lLt?D@4~B!#;=;Qi_REF``6al2S4SpTKz8I5$uQ`>SrZycFC(4Uez3Xx?7VqiS$I{)~pJ|A~=6!x7YEbfiGL%NpnI_`utfr1hC$NW|OyRatB`~8LY8UrcE+?jDOA-!qJOjSNHy@&hI#&J9rXZHqfgRFP6#z5gG*d7;!X}Rv{N%1$wlKZ)`i22U&2jhKGqCQE*N?cwUfN7<OH*N)wBrM@|bG2iXW64rrtYu@Hw!PtoA7Eh6KzDK0l;t#WJ@RH<!PhGIGe*Tt#qMhr#$^rsfI0;YPBDo8>(MfV`!S_0En41x!dtgsgbGbg*36`a^?7S&5}<haSz$C^KsNX?*xo@tj2H)_78L}u9J41;wF3|QQ#rc3E3Oo&*KltCqn6&wRxnq_cW+$<utmR>_lE=;&L9pZNE1LMYGPs8O``3<^od&&F{><lA5?j*60+;Q9~cPJJ{t!U+m3LQg{2Ccu5PB5q@dg~N1Be#keXuM*(Deed$Mo+V$#m6*&D^+uciMllU57N1W*=oKrf&c|mZ(mI$OJ^Y+X2LM`*2=usL=f*e241z5DSO?+7RXtEDc9sb<I(=?M`UXb`ev*u3J!Fny4CLxzdoU0EM!k6Gki2Gxto_pjd*$MnQ&>l2F3{Rg*}0w6O7iHpcvE{L8#5YgT5A<1cRkn3elRNKARzN%RZrgRg%^O^GIPx)hQ~-@d-!0BDSw4>dy7vaa<C;i=+}fL6*i@uy{4@mpd#iPmTE$80f**DzsXbB9+Rr!lCi}4t~Lv;DHfaEK_3Wk#$K=hJn6-qG9ZvXVQdu?-u0TuKM9Pb*T3~=@{4si8H(2JBpEZI~+_EEFukjj2yTwfehf$xw7Bw4hZ%e>-)+yaa0mXFG-S)7Y><_I^sWmQ~;soLSWm_J^7n8#T=zXgXVkjz4%S57VvpR6AP;-?kePQjq_{|wQn<}H>Sc{Y%!UQjbLb*jZI>#<ZSd#^Cz{%b<lB(x&5C8gG|Eku)<dt&!jY7P?yXUz#)s#Lydvcs_q*&4dn4BW2I7;DyI#}5U-}Rcl{z^11|OBdq;XVQAQu#o*HH%=VwpDXYN3MRH7n9<3is$uv>H1_@J#?!`!xmywZc(%1XpmDiBNGm|b=^)!H=|D|z$05sgB)l)naR=*2&Ti7h7b!>bDZ2(+9DvyIjEPtYRmpH_!}cpr3yRMSJ8?QU#k-oBe}E{*aKp3-$@>bE*~YxO%F2EfbciFn4W(`EN;5#_dvlC|~=9G0%=YSQ5}TEEDW?rn156!l!^{1PS_eoqA8^NFCz;slN+OA$oZWQ4KiqUXlbZZ!Nk@(NcZR1OS<7^g3F4VD7TNdLCx$}O3LV6l@j%n8V60*#VGl_i9^X*FgA4a)I9t+elu!AY00VlACLjfb!4Le2TCw+v{l?$@Ax401JCawqH5bMi^B-PUsy@27N|R|n!z2=0t<D(1<ut(F0E;Q}KdQBOCTdse*e9vRC6$#RvYRfgn+Mb9V-5J}I_d(RqT76n-1`go5_i_x>wI~&kmcKyuRzwmVZC?Y;KP}_A1pbKDr{ME(NgHiK?Tl>TFI;CU%W=v5~0pb_OI9d~RTEj`=Z*4R#w@8<X{<qJ5o_xZTb2gN#W0EQ4Ex{kP9|#!cH)JAo_)lTX+@Izk(9aAfroPFe$KWKeSweZ0T|pQh!0&Mf61WDr+?<^s$qesa?O%Az#64W|N~)#dDm&!_U_qYrThV<4v=y<b0sEtxnCkl;lrW;=z(mrCmtd$*oVn&q5;gZU_z1`D1}czjO!ve8QP$w59L5UH3Cg%?oSln5^dV6AB7{WBEzUK6i#75B4ljW!q{KHueuF7zZS<+8aj~@D{M)|ZkXux2Nb4jxe#Z@$7#%qvU<%-kFEbH?C3!nfJ!=Ml<9EUV#G6C<p9>9z^uyn=AsW$&s{}sALD!RMf-}d4=*a&oz*;zR&|6w(CCK?`SY-yQuZ{&-y0Sr_Y-`JVe#hjvtUc!lY)FwWK57pF)?P{q8kH+EfI`SC%j=W*orLo_(rFx)A%zpe0*{IM5l>ZAJ3C8m-GIo(=~smSz_Ke<(ija|>}EF<Y=IJt&8&7VeOCXH(g_m{N+oFn9GvxTT-~Vo+E^!UnYET3^4$Sp;|jVs9{b+BVPD>6xwuccdu0Cum+Os5-yEz~8t%p3>Zmk0L$~56sYpr5MVR(v=cg4C6HVcZLHL&b^Z>*Y!@WP_DYb7G<vF$#3kvD@b$~Z%I3(ah6K?Ke5SnXRQ;jSr03G}TiNNVH97B20Wmwq^wCzC*04-UI%6cWzPiE<8`<fp82D>crK^qtf<O$rD_%Ycr7Zd#2e6hwNUowC`&w8r@8v8(;ax`Q13+FsBy}XQm_g7nm6+*#7Rx3%JAJ`|1ahH)nq7CiisR|!rT?P@8C&!lt1YnBRNL-QG2XfX>{|Iw78NNt%p6jvFUSslYUt8SMFpyB<-R0L~iIkis`XUI+;j<drp>Syi`46%ptNnKXj-mH>UBr~J5$7mSXW1Edr2FO1ru7s&0{rBX0^w(Z<>;wGMhd&dcv{7DUKaLM${s1=wGuDV>O<Nc1SA$I=8X}ka=vQ-?SubpMYn2wDoB9%8Z7h$j;8_vy>um2>XNHVv4y%PG#=Lg+_jHazYK^27AE)}9;8@VJRk(IUEHe95@5lS^C+|Qf%crQWt9QtYky1Ow#kT_AqlnOMG$*GFt!8#PoPgIn^W<=>@O_1re`(Bip{;4yoFZ2e?DT6gNX{pvq5eU4wuQ?@IG~tN_)QJ7w*X1WfMdmVSDrtyc&ol$?A^-t35fhrBhu=6LMKneYOGf=$-;3z;*OBu3=OLgni3~jpksV(x6P@*@_ZNAoIe{cNHoz12@+1Lq>!IZB@t~eD(h?4@t=LL>#q1l0}g+d3J0NE5{!&pdFo3yg|AF6VB%Tn{0t|j60jf_R7}{8?G+yGFss+baSfPD2IV|TB=Ob>s0tuQ%Yn8cPOeH8!zBKW=&1DoB@wm){}v`(OEJcRGrlDDj#hOC(uW9hw^dowIR>Q&(P{Zh_!vy4$FHWx~U_uc+;E2IX`e(UK|JyK`|SSp^ONz-SmLj?LEDB)?hYES<+WlR|-Q0r3{^q`aq){gorFLl_kE^H3fbBR7-E@cLFFkpD0pz)ob9N+v2!@72018s54!?0*{?=i}yCZ&idv$t)Il6P44I}BeT|GX<H3wxdE04eQbpFTRmKj#9Be_+fcaaL0MYTu&~`YVc&O{h+tnY_JRP-<P{K{aK=7@^e1&cK)_nIgB{jRL~CfyA!$mQF-Q+Mb{j=u-AQ%L0nYZ=gs_z4YfLIusKhx{?4%CO3*W0Q$mK!$D0`%8P7-q7Os-^g@k<=?sVasBuXujC@`KbGe8mrBQO5H=RGQ$cqqeOgL|^ngG@e)t3Y7`PS|wFa!NzV`Jf=+w<#z21so#M}#~*+bQN2iL)M+|WvYGcDDMjh0`f!z-mWUzK@1XjtN+N_olby#owf#v6H|D1iiZ4em&msF7vRMP*K(}vB<mDTve)I@4<l`)9+6k~{yc%BFfEsc-`_UwxO(8O#t)W~HZU)zPru5O3J|@@}`*zA&#*m4Km_VUx=>(O>0)!I)tAnZ99<!*{RQ4aS3d$a-yf$R3NgEH8Hs*th4Hx~}xWf`Q*1hLnN%)Ue$u~NkH<GP0(a~;JTw38O0{1!o<S?rPRrMgZA|_30&7Oj4fT|S`+{7b|JmG6XP~L>-|D$dPN&V><q>=XVTs6z=Rh-6X<bMAerBT*%_|idP)uy9kl}S4R<Im2iKGRAGn9d~dJR+A`qat_A)EB<&C5o&IsA_m3R40c8hc~{m!l_EETB4;5IP$%?Dv`QQ@|Q2$5YzD$C%{o7U%Xzk1)1B+^Zwlqw9j&~ab$Oi9IWmzxUM5S%s-=P7}7J@12*WmR&RkQU0aYalRv8UU}JfE2u{WBAk4$C(a9l{anGnM2h9rIq{`TlC)sREA${bW1bj>0SFoUP&=QROtHJqlCrnhcl$0n%>d+KJDvM7{1W^*(!Tx2N*1b0eh-Vj5J&$ti)E2+b^u#J!@7}~pvf59??QWFQrfMfxUr?%lk;`n%#I3-^2NYK?-})vTq#5Ln%>dU$9sCWZoN;!2Rz`r^ZSMz>fRXWVAfgQI1IvMa_5b+hV+Z8%LJ{NJ{xFmA{V0o9{3ZunPzv$GSg?f5)D>#oA1V{((F72vhSV047Db|(dP3bJk#BOWtr(A7Z0jGzEejIo*1Txti?Br;9mYOlm!oltJ+q94oN}$uR6Vj9E6{Lw@u0Zu&4(Qu=D`wgX{mVzHqV+0iC5o4qQxPR&#)XK;KRX$#C3qR8>&j1ER-tO1&Q8kwqY^{1_A3_F5!Emf=TYkja>izvPx`5m4tQY;r@@3ZB!+^q?1x$_^1F%_7>7sL{9zCC$Mr+hf7wSIxXKXz7az6r51Ry<fAO|L=!%u$MGWTO7_f$-|h>WU--4+GwI|UI*b`^IGf!}FO}r$7Mc)5Zfk79=}`jYWTerHxhn%2(q(wnp0q!ET=omhG}xL3s#)D_j+jmi!6yM-xQQhg<@o^_VC+Q@KaAE9Cq?Gz>U`mRqCqBIJL{0+i*%KIN5EUP0e1(REw_45HohbSyP$yck})u`UZ*ci&U*pCJ;qnAv9AdpI#z)bb2aU)q!j%%hgqK0x%F!$$8yNc0wzkA3}j5?zXtse{fU2g1_*MH1uE@PkTjLAQ_HN+yq1+hub4GZZ(vDfjc$3D^}3(~2^JlfHMZR^BHh(xUs->`dReK4um%~ocJV3C!~o5V6<wC0!xe9}Qi&vlH_SE+F7k%Ik=YHOh0dn3A%?W;%>rk{&*d>blE|;#8#}Hz&F6|PKtZ+}4y*VHgM9<xP|Zk)koT-s5tE}@FaFNBMOBy*XlN#g)~C<RYC?9cel}4`bZANil?g)=<5ES|+G>7g38~D5PIb55U#ZyJhii(hMlQ!Sh^-oC65lD(zjJ0l-41U~LSvc{>5i+%=n_D@=}-;tHT}4eVUz!YU@HRBlB^-+P%!tMe%aS8=X3I8KSy6>1FO|ER2l7oS)!0;70nWdrX7jGpXc8bR08;gUSFz|$a1;nmmY<mtzr?$TczY$n;UXZn{3a7l%u|iInDczou)j}w44B=bzruK8^EWF^+-(Lg&t)G1&RE@|Dq3%lVGQLVh{g>$6h1Tnrk7PtHJmGxJhvti_!}2OQs8_hAPUb6wZ!wf?o^+oBt~^n>Ws1eWz}Ikm{;c|C=fUIOyt&bM=K9^6|HCCcqPVwwXeTu=W5Tyq?R?7wAA-6JjynUhycA8WtK65d7J4;$@zZRscQ)3Aq(V=_&YRL(p-U!6fOK=vSrDUWPXD#&V5jqtVL5srOruvs|sW*z%NjTKxc!ZLgLTOZxe5$RT2xWcii^bJWfi(a{KJc_;MfNT1tB!q;_thF(Uv3F1D@%oQq#Wnj_>kOkP>u7WsH{MQ=n;DHsu|8%}erjKQn2XnUrni5!`yli$Ql?K~I^iNL>T@5mGHBFPdA$M0kk6?KsI^7r)IR)$f4~)N9VFJsmy89~+iS_y`ZiH(<kmUa{=jM;ODXrCswW=DZ2C~4F&4GYnO9IqwJ`=Nw2Q{N4b8EA1>+_Ya5c0q;zCYn!?FTTL_9g4-9{-@G)#=_ufc5F3of{Fnvq=TEIpyD|qA4$YJPs<A{A><BnZEWP1IuErgvw`D**OR#g=xRya+^acXip;GUn(xmjur@?U5C-@(egYN_^Hy@wn`~A+(o5eCx&X`${T_K3Us~UNL+Im8c&YrqY~OZI4D*KcCo2cMS1RHr~n~wHIb$Y0u7A<;s53prC0Gme+RveQ1CY9(TPseS?KwLYs=^B%{_+3)iotzPR0v8t~~Y?&MS$xK_B*69eTQ`Gmh#PQ4$k2u&sQF9bo+LI!EK-b)lD&I`F6nP4a0Q8^jqc6WYh#C4fa*vC0F%6K1Ix;jPDA44r7CwZC~hN&JOg2qd^bx`qXh6}Rmh=@l`NZl3@V!+6y#Aa0N~?j7<X;gUO=ET<-Gu^!Q4vx2Z}3)$%UJcT|f5BtlbO#gqX&Da}7nqu({)9f}-hM9iX!%2z!&R^6ba?!jcqcHsgQ2e-pw1`7<cU^vA!R#SY_QGPqDB;dSLb$b}Z<(EqwViY9xg58PPQyuBU)YCh?M3((#0(9aiLRSVwg>2nf)zSMg)ODXT!w&_$yaWxp3gS2mW#t9ww``6)9wx4QEWNK9*53dNcm=Nlv6#0O#)Xd_;l1T35WuXNBVUTDj_g?n}m!1KH;6)4jdd)n%MDveKq~<nNCK%{4!7uYq2fo8(kY4lJz$&CM6`u44I00rk-C|cj$oCR8=|GOcnW%W+TlTA~0YHt)RzyZS&6C#F=0&{>CW<m~vW>I{0SnA21`B88wA{JVLRk4&I^^QOjL2r4EZES`ls_+B3`gi-B!^C={A4`)6x}#ceDEAk$(XA#1beh%2h$0QLGPzG9M5XDZm$2$wyfp5xVZ0PHdIuCFUC0G++d3!ZZlt(1FQZRfj2TKD|wvY0j@n?SFOcHgf<ILmibbZ840Ir5G}>Sm=5v^+6hO7_zhHLZt>_B!>-!W)og7hJ-{z9b5|%<E3Z+%|~}A6V&ooy&hf5X^{ZkL#vYyz~uFYy~;xZ3jBMzKMX@E`0Zx>2GN^t&=UCNP<6~A5kbz-Ku0}!!ls_NjXaxz)Ub>3>G`VQD9G)nws*?lgd&rR7YAQ#X@CJ>j*`*2UcH;kT3kUHv9t#)n0v!iH<*)W@D&=*@S@=idYlB|K4$jyYQ+iO6QFY)8W{yF<v{)NDjK9z&MJ@UpX*?jhRYdv-NmtW{I#Q;FicG8Vpb2D8i5C@-s;N{;|LO$Y6PTq<2nA#I$##v+9c<q>d4)$ML*Ybj0?bSGg6<i35~JZwLd`e8N?JR&a$2J^9`BPbZF#OG>AMuu??ULldbT$!&bG0@{1PNuMt~pYlM5Lx1@ogbLJXa^@5S#vyEJ8S-CnQ^-B=+q}wXVPn7cq@2OBe!l}CL58K@W>q~~+XOR#bp4{~ZqymykgswMK@;$G7SEj1;@R?sxl1T@DJU@nQ>BwOo}i@H%g;CC9%z)HWIj5fu`4!|I%%08=5XovH$eSp8jj)6w!Ox{f%)v=NZY@G<AdFwygJ+zD<JV%XeN6+c*oNo5I7gI4^d#AxL}&w)Z%4y?i5x<7&ST~NBxa8f)&l<hi#M|!XsJzUvRMi(O?(7!Uwm~45-jhylQxCAqPFe+|KnxgXs07(obx_`+W`23sJyFCLxz?5^=&5+05=QRm;q!JPyTE^;F+xA|<vegt6wiyOcsL3!Q*2`#8`&PMAp3YM8fBmo?-6ykAybf#D_lo4~V={ZG$i%nw=gWexeK2BTyM0+y>?I5+2AO3Q#y?hL(d&iSir1M>i2UT%N5Hv(>Ls)GZuA7$FF=FKihpXN9QSXn=0$RUTqKSRZtP09r+t~%qXBY=r|rlGS0pr85fbk#^WO_O2tkru~ri(xo9ps_xOJ<;Wf5pr$lBQ)$a+=P3(K7R#A(pys8j&HE4Vuc~B&UHP@$*ukfWiFLZLrW6c&m3Wv{ko<8_a^Yj{xKp14qanr!dbXh&rzELm@rHtBGORS_yWNEBlx-A_oVAv7rx98;jGKt!(34a$b=rRPk1pvp{BiVSoL6|W#D+Xa{FdtsN-Y(QOn}dvVPeYlJfe5|DGVr$=9HiYo-y7S$m+e+mgWs9P@}n3U+Zlu9vr>A@4t}_O(k7+gAgAGtUb=4Qm0+l>mRyN%dI-#7o=*Yu7!GBDA-CM!0u$mdQ%dU8L^AKKl-ZOBsWe!@x9pxf!f(_>)t{VTFxDDWi5OSF`m7{%FQ9d9dih6kSDM*)8_Qg-a#58X6Pr?99w~+HYhjJUfP*`uqJa*}CQl;#s_X<Y?<>nDA$}N-^PvSsn(OE`hT3<jb8v3h@F-zuNJRanH0tXSnv=9q;2nEu7+FS+mv)4$g~UUJ~O5Y)Rgk)ef|k!zS>B{K*4+Z!|P^x%mL~A^8L;v4GDWkRS|<sW+W3-ti%T2wCUZCmyQHsnE3HRXV)7^ZKR<wlV{S1+@9tOLnpYTW|}2a>$b}slb?lR{i-0*o$OW$Jr@lYWiT+18%sb!W%5=aX!m?AlcufD5@C2h^AFU1YRT_vm0!ub4$VlvK5o5L&auPLWI${a{lQTFL}*g>8yn^kl0v<BoD_2BIC9QU$7VvI8ewV(tG>rN80#>2F`ds)k&2>7N8<6+{}MS07h`OyN1FY-{&b=99zn73|_%Eo7aIM=E!(!A=HWcJ5k7hk^$&s#j*6yew@vNWbOVGpC?1TMRyx7ISN6bO@P=yne5hDnL6+geQZ!|hD)g@|F4O^dv@d096vKGoBAR#Uf}ssY8pH+lxO-5dv`YQL}@^m;o2u@?;oZOJd$#`qM+yVB{W7|Zxmr6fo>EuEsu=e123U~HoLGg*KIm)R7FEbI@;4VFDlkD%9o}xm)$Djlx9Luk!-n2CxV|E`>tZ(sH1%l+1V@)yT;|R>F01X`pEtmV-@bhvz?!4NSClr9=CYl4I*N2+K1}m?-Esr>k6DKJ&|2CP*zZR8P(PmaUf^^#Xwmib?DQ6bTQ=uiT(!tNHe5jE&J?B$}XjsCJCe6h+bQV<6%q)L(WTwGR{Bx-?1Ux*{lwHvX-2vTn#ZSX|IUAmos9#n+TaIUIjN8ai<fSJeL=dRy-WtMMkpc26IPq&f}9%z%xLI{Bk&VP6;}TF-)ZaY_6onxRk*B9IR+glY_Q4-M_%<OTSQjt}9>~3wfByIfpar#a2qIgE)pKR^(_UVRivV+#g5o1A!C#!()SBbkF$lh|E!|4@O;v$S6WUG4>*KKGJDTt0X5={TPTKivhj_-HS~^K^MW1BD2VC8(Y=3M)<?b-vBeo_l_(BK%>APIBE0&K&z-Vm_T_B@zj22#jgJyxu{>(U-C|0TO5=$(!f0!_OY$cgUiDdVgmU9XhFTv$&?TLww2DXeE0Zk38m{K-L<wl7JZ;RoXdb~-CC04K3R6b_<9E`cdCVZ{aU@TF^Lekkl|`0Pb8}PWZPcKEkRAF1U?ORIwikliWCxsy9k-zh;@u3_LPtbTl6T|^YEy~J=n@?SQT2gAhl=}P+v6Im7Z#r#GP=kEL~G!Z`F^K7V*uHq$HkCR~L%3zUDLWQYOmxBX;&Kga{Z7%ogvCT!h54u5v;Isxz%^)r&AQ<##rlXb#WRaNbc_fgZ-PO!CF!xiIP;poGi19axhr2d#gPlC!i(H*u4@l6bB4Y_TOI%<tmV<@i12ND{{V+rqLM4Rsz?`mA=Fl$O#{5U2!Bz#in%3#*aZM?{5<=Q(Ew|L7XJET<;Y3Xv>mTAe-O*(HY|NftWGSJ9e6eJErDrL=l{=z7qR2iNoQDvURb5}&V@Fj}(KgQFMS!H%c8z+hPLJIt@77*%KR_AGCc5*C2M>2e6^r&D`FRYIaqzHkJQVLp*ybyP3Mp5_2&no34D744eRsVK^mI!S{Z(efj`@<e}PbP2o%?yq-<gLlA-OQegfGj9Z^Mr+^C*Rfs5(<&fRE!`zMeSvn)5)o!9`+tZ6n0^Kg6okUi&meRe*kas-JtyypP5I>`PyBld&T#SkF&_`Qed)bDpu@<RZ`<UwBK(s0FKv-89^FAO0CBBTe{zXwT^Rq){3Nj(VjwwSehbr=3^<RvCg@f5cu2I=%@x==u7%_iq^rPs1T4U+sXJ7+F^^D%IUxi@(xSf~*mBuv+>>S-F909_fszFP7!!ItZwX<i$e(hU;DyQOrx3X|L|kr|bdh)EJQJ;zqLQc<5j<bK0CX2B%`L5m5;hi3r-B)Zk2sGA+S8Eb^_@FbZmlbj1kJ*q8AfB{A?W3OUs)TuqL^3yo0|K^_{RCYOo5tpI`5|%JxfKi7sDe0J`%2?`ZQ;(tGVNZoHXON=v>R9P#^>KVsH8^l=1F6SF9=AR&--1gv;G73I=B8;9q~Fr!@(Y5a=d)FBk##{UP0h4gw_Tua%Q427(Y<3TWKR5TfxN+M$$mk__Jv2hUC43x<Fj`OZ$?Md|dt6-C^4FWSIvj#IR&oS%#hjl~4f$C&l;0_r<qFuY|t7#GRBxfzLKCT-?ceRp)OKb&bR5{3>E(wA<{<8>jYu9K3D*5y>^=}5Rd#O%Gk&nlAV`V-TxBXt)WcQ1!mPB9$fE0Y^LhAti}_R&d(a@3iK0};LDJ%Gv*{o^VG-KjhiDU2gbOzG5dLisNnC8aEsN&3n_zdYzfdr?{IisQem95GSsqdA8!7esTq_TKJJdQ>necji$IS|P-B$=c<DCYXI1CphS9GALn|&v%7DHWFJM*a~Y!FL3(<yTRiH?<qHgK-C<(RYuzSuQH$Q!t&I|-?&q`Bf3(FL=?jwIV2KAQKtSwE$o0hR{r_@TgVstb)_I@7o#d2Lf*v7l6sPppxX_;g~%xJjymRIZ?HBl`7Z)oDNDePJp^8@cj;p{s6f;^KDS@y-4M+x<{UkGf!xG=D(pjA=Y7ZZPkX!-eLXN_)sMDM*Y%diuBX(qxY2Hs%7KIDKG7?}4y``dTw1$h#N_AKJi}OKt0use-J*J1+iU>`U)X}yC--(O&kS@4qiPP84rOKe6fv87;U*D~sD}a(yXvf{Pfwh`jD<D*c3!11`9DLOY`!vZ8~!>DDJ#x90gC7-RUOx-Ez(7C<c_`PcMZ==$@%Af+K6uE-Y%um&nZ($%xdfX-+&nK(eh^LnWr@6QA59PFQ5mssB;|PmB_x$j{bqiEut-90la3uj{ilLFMA9{ii2Eu%Wc;8ooafp!6YIyLWNbIY#v;UqlCRKGN4dp6G&jOXAtT5c&2Aq-XJ=5y}Vb@EP21%2&;UZ;L*ENG4_qaFF~3NV7N*jmlC?wL7_Jr-S07#S!VVMV!Eq>(Eg8szm<ufvZRL{X&o;h{&5*Ja)?NnB>>1qWM9W|tvf(-2e>toIpo!c3-Qd~yg6aJ3!d`%*y<YF!JRN#)FMZed!HtqdBvKZ!<Avb$p4P#q1m3KdeS_q=*o%`w$DQv8E`b2mw|Z4FylJ`_YxlgC}ttVajIvPDzd(|QR~So8p;fCy3|HqI687m5-)v#kR&8vSh9c=XScao;&o4LA|CoF5UD)7PPr@!b!vN~wuR*)RI*giCZSTZWI+!5>QBTMK{6JMc)**&>8FrJ*;A2Fv=uoWriYV~{RGWdvqQ#zC4hcd8qGlUOaV^B4F*s5q=zH${VZ02rdYWupw@D7^*%iSui1G1s0y%e_C`eEzbEp;^X^UC7)4hXF{P{<T3kwaer<$wyklFvcKGw6j~9oamXOP7yd+cjQx|c>)q71{@X;0BRsr?Bz`zWSUVClr@SZ_CA-8Y|$Up*-7j9!t&#XToJV+5Whbnqb6ZenWqHh?=*$lyv9M@n;K9x$vBb?fT=~zmRd%<5Q1efMm34mG)U<ArbQRw>gxt5q@b8akH2Ed|?On9`9(=`E9Erb8+^wBdwK14>tRQ57Gi`mnEtAf8<wivwJKL7#}k@`4XsUqG*tuVZSpi{;}QB$aq>u#eulgu-0r0tsuY+F5^Pftc<2ionJ!;SwW=DL)&N=26A&fX=ZM;+f(#{O=&*uO^Hx3!3HXw7I<u!Zv%&;ho6ZGibjrhMDvlQx{^7e9XALx4jD>5)Y&Ihopk5)59-4>UPwma~D;{YKQwqXN<h!0J0wn4u=DeQ}rJ@(vgQnp;X2BkTb$k$gAN+%EcD*b*O>R*<Lo9`CY!S|l$OY7u7R@RROSqv+E(bFrS)AHg(+vNuADQVUI$neIvlJJGGTcP!j7#`?UT?L@e=cY2PPmquh_qTw~3l-eQu5<s9pbTy5W-ZDNcb}VrEMIc8HrhCUKsU)aW6hr>40u32o!bi>xOqa?r6_RxgYbrXek0(yzBSnDk7r2*X!q4W)=TJya1|$acuP!*u)|+vTl+H@H6xaIr0+@MT$e5t$5)>O1VE5kdO?$O<lWcP31S;v~H9)omIIX54)Z2G?Wt_#2%{qGgq>E}GAuJS_;S_v^X$ov@qE8cDXK8_><mXo?R5c8#MJP#SbZ~uI(&EDaW5>ai_zNt8VBob_%>*E#gx9zqIwk~Q;VUU>1X)<`qwXStx_6r3ZOk7JOO?q(Uc3NVn`<fzR|dF2l(;ULEz88J)ZXTY!q_t@wS@C<{|sk7`0obzq6MsP*xA>(;o{r|#k%K<MF1#%K>3h-b(EF=w+Ba+48g4v%qiLNO_+i_i7tY2km01y?-|+w#)wTUB5|!+p(+@VIE`47r<C109NW?VJSlwbVk#ps0`MEg)H?R-j7nufg)XcxX+YF{S*gIlfc_he8b2^C8e4*YBp>R^8dO3KmF7QO#W3zJGA?|{F=E6?{qdIjwzfJN-C-Bddiie76W9S^H$xSY8}84|J=7UfT%sD7jcTR>AWt9<%=~T81i-dSx^Q2^A)bZ>W1<T>6tW;!LBq|`fEL=qR>fxrgb&0eDuiHBjPlLD-1lwj70xGF;M;$y>!vs0@8e0_+m~E_4p&!;x0^>)s(7&tg=o<8hM;)mp+jha^(qoQ>!v<YS~6=HiB3x1B>YQk#E_K?Gz)BGN+*3hz(sD^37Y|hjUb&o0xn>goAcn7Uz|0Dr4fV=Q(DGVnB_;!n)jAS`Vpv^_z)J#0qB@`YL8<*DaYTlFA6wk6sFX#in3<iMbmfqHgOxnu%rfEOaXzaL4y_$%r9<`s4j1eza!_y38}t0tpP;#;&MUx-5!eeJP8Z0$e#+>KpCA9RiMLN-Jqpk>9nlyQ?m>YcEO7$bst+{0M}g}sxF4N<bzQ5AVgFZH3>5_N0lF;6z(C}k@iCnY|qn^+sT5k;I=iACjy=s&Z?#(tc=+L%q#?Y1wAiA;7n-M2JjGKSV1FKL~Kzsa}c3ff-Adz$NT=srqycYqsF}O$b3y}gZB?o)&Pp_ySux0MtV!y)XYl)V2m*)nD+we0@(uA0?x6@u-7sVi-)d(ItVVyel0z~8`#?c9`R00p?Ogeczh{OX^(U22+Y^d&KED|a=57q;s_vMfvExxSNRGC+$E3OH+th#D3{HZrl{(?GOFB-1$slNF#9;joBg49;JJ_?)VS6~fz3^!G?3KNn_%0nv{u`)qQ<VX;$AoL1qKX^Zt5@81_RZUt3TaSIEu*t)4lCd`Wk?vxueEd1{i&H&Va3xR^r%_i)oz{sjB8xJ!xU2(#^oE_l$9k>bb5Yzr)70GL~{R#nKhcFEz%na735Zbh}x@;7Je<H{vLa#cWWbo%_6tv6vf%mr>f(S#MIw@a3pP6zhCL-6rGu&0tQWkh>%{6JVS-@b!s7E)8G;bcnPD?jV3^LWBlC!375w0ABB-IgucXcr_CE84}vBg#c7=a4^Ax08oslUoheSV?Ku?m^!K&8yL&#IGU?joHlJJnGr9EdnJsuFc|7`8$=NuOhm-hXdpZlqI7(RE^u=L!`#+dG+lNPJ%K+CBEdl%g`&AKb2ASp<TYZi^z?Wu8x16+TTQEKNrVLwv?MW-&hVp*5!{HMX)4-+?qE`W>1Z#``56_{$c_<XPUWou03@Eg`bk=~Pm;ZroW<ctE1UC!bw0||MU|!v&mDD~j*q`i-oBEu!dEd<q)Fw1bYo2EOKZ?`*W|nsI=9{xO7)@^RUfu)s4+G`HM--giNw30&R13iqk?fkmFCux2uLyjx~T^2{oXbCm`(4hjM6*%S{ikO`btO~#2p9(2q6Im#cw`afc~)P&hV&b*!P_D-|m$@tWwg)D>B^<OZb2MO)A;PH1aFawPxn{6f!xshQ_3zf(EGBvkoa=&(3`hjLIVO{I#A<U01C=lFnMjhJVqqnqeeeh6~IyN&K9C^nZhq&@^*%+QIy~!c9N8pUb8(Mxx9G=J9^k^)Q?)SVq>6I>tmB46GS?bA1~O&zebW3;c^;+b9E<J6#6`Es;p7eCa=2ebw$shVI=~lD6koD@dYJl8j0CxLw8!Khv!q45T}8lWw0#?i3$_yROG#z5D4w%8~&9rYAk0WG1v|CSDx^eDr=a6w|_BmYYyq>CHJg3h6=gC~opJ^u50KN`NvC3>?&G98_c=nFX5(Tm(x4jDtjSB^YW-K;xr$Fv<8IiIXG?ga{c76NiULvj*dKDkf&eUpc&V>M90qVcOD_#Ui;1x3kOR(%?2&AByBo`s1=F%_<eY)iG!p{HHEn_6w#8acBa=g#|@XHlaI$Hp(~O&j)FQu+|NR{s*76aKb62yG!EF_cg}nQhJmTSmBG+;Un*C#76rbYJ7jP!nZ#qvPPoh+4(a@S)ZNpYkhBLl|0A?iBw2@h|)pos6zz)vouCXtuI=M`vR}@Me4H<8mXL5zq<JzpnNE;1QMB){@XgA&*!9+L?WEh)}L<wMIL0vhdQ4_i9@uI1$Msq==+RM%KGu2zr#bSeTc*-fjk-C(ywnNa)ErX(A5d2`-AU2_fonFiA+e1Jc+dPK|XyHM*Bc3g~*puN}uoM1Ejux?!|u;+BqZAA!04Wojw_#1EfCG_cm7f@c};P5y~2)i#>u|P>l{Bgfs-Yh(kvtgj9E5X23ukB+{HWa2e2}=~B#3z2?(Hkm=5Jx0HdfOmFHtZE%&3PLG+_&0LPKKIzqdwk^huainWae-*FSlhdO`VfjxTY|+ux%eF(r@-MfqWwN0#J$+HnDum&%&K=w^+ymoI3%ZHshbYof$XGbI6e7&EeAi{(R=XCL#*|GJ-Gx<EIZ>E2(qpz9%|S~7bln39q<*o}sTjZCE1FdJD}TH<zbH}BDlT4$3Z85ty`$s17>tX0F|s;EP1>@$FPbkZ6vc~j4tOwUsP5-JS>jqO70wcLtw9e^0|?aYVD5L3xPU>*&Bi%Jwa0A&)wSG;8>5<HIGV8A@QIk<Tx+-+6JC*NPMrY?bVERRCL&DE7KEhzNp3xXu;JWlliXyjk0#@zxzgk(lQ!Xw+)&i-o0OZrja}z)5R_3Uw^D%{%PTgMkLRI3TybHP;a*LqUEa~+_ocsT-2Yg+Fu(qGYoP*r^H)Dwon?5w%^IOkNaeIYCv5#~#u?uqjr?qpRC;{%@+^!QmWGUbaS$y<z;z!4p$S;1{y?ZY2n7`?jYFXonsA!G!ja#?%I_67!K=YE>Du1CQZV63$1gf`Ed9L_Cw%jNM(N!$R_Oemy3=cm?Gh`;3k9pLVL9GC%C^K>9*)mJT!1qcjYgx<U@#RGjV8w0)+^ro3Xkv7DFCa5jLx6B`H%XDAI=O9=urgTe6hYIWQh<)O4Hqd;i{}tP@y4(ONp9LAj(avyX)AxG5+7_EjqRZn->?fK_{zwnH6-#Tf=?01%)DNyasD{Ob(DLfv~mEeLil)xf}%*yndJ=|NJ>L|3mose5Oi-Q!%XW23Mi3-2Z!yxxeauy7SmYtE_Vu8#j{9)9vd*g799%ewgX1O6r`0)#kgG6&7#wysCCOhx6tpBK39B_^bKFh6`)!);$&TbH>seMKxE&yyWWUs>7tJ!+2%1iW?KnjK{C4c@=sW8Dp4*v3sY{@miEgTvgwuTl+3Ug<%D#7L#OSQ2um0+ZCvC7;b!7^NP{d?K^qO*`|idVjDlL7zl#_S&JlBb2@C#TVt#~TD;7#y;)&QkH)d_#K3qkYcOVqv0CV2J{k!isks?s!KK@&cwR~+x)O_4hx%<ycjNMJFt$V*jdK7&iLk)1zyiYp3i80czsva;R8r?YoqL6UcelaA05p>~D~EtR8gTMnGVv=4{U*4=kM1uXIp>^WWuc$t)uve=%KGk>dXH6I2Gj4xPd6QMl~%f&CT^ctnxtv^e54cF3oQ)_%_%gWux52SdiBC~y)!!wzidYKR}{;4^K-~+OKbk_H0)!`XA`oCO4Fj`$sUTY)3A<N2sKa0(OQV}VWM_LJZba<{Sei`v4U~V|90VXJ*%bkBuS&`iAJM&6fD!xDk7XJxVi@gYa^UTK?R8Entz%<GExR}0U@Jv=?ol%q|{ZdX((>mU@(@cpIct^{Chl|s?(V`?3lAMteY%SZv~hN5_PYm=*wAmgQ0_HsEqFA%+{O=5S`v^?q)<;U;#~O00B)UKmidJu;8`>gu0Lj>P9p~hjTA$h=3F6T+YaSzN8iDVcWIVSu0#C9Od-++9l9h@AUS`xuBcg1rZ>Tj-EjRvAxR&g<6p+Y>!cf{{B|K0FGzP?ZTgaTZpk@=SK>ea(o$^My0R`5?IJ3t#3-;8l!|yd$_Wm6BF~oq4@%=G*{C=I&1%3oIHZHRu&VxM*F7kpy|T{hD-i(`NZcg#nOe=7Z}$1tBZ^bH*u=tG;@!0Jk)GLG|?_hw5Ve<Gv=)$T$%w)XmqS7Y&Ok9q%lF65LIv{qD)NmM+e8|@z}^3i;f#BZ_xpY1aQDmI_l9*@nOBW==Ncopk90qr%lwEo&<G3o!RQYr>57MJ@;3qiwAJPn?9{;4b;);aUQPLt49Z|V+Sm|5*K?+?g{OxK(5lSm*rjdZ@pnYLXW<9=?sfR3ZiqVsz?>aPT$ce_Pv$b)8p|>2OpmK^K#6{SWZ4b=CqR74-g3VN)kHB0&8HmP#k3hq1mFjN@{`@gTZ|GMJwXj&nf+<F@BXV-CuN(V^{lAy4xx#lu*(cA%wEhmmR5Fu3UANV`8<1y2pOUF3mcRM6EI|3-Nbs*+MlGs$Bb{L+cR{aAIP@EgB={kM8sNq;W=AnR*?VJn#Vyd|+Y#$0b4B)Du0i#2N`62_$uFZU99^ATg1ks09&8Ole>O%oc{r<ZgIcMmtqMshDj{C<3o!th6|~sQ~~WNTWai93CA>#NlW#l%#Q-XSxrUZq<7{qRP@LSfOaYGRc61Ke<PB5=L3?NYwlDGWxuJkyS>bd+o+3oZhV>x#h}8Zm%RPl)cAZMnVl>Mnb>%|F&mZIDormCJow~oxwz@Uh2bxp`_)~#*vmO{MN?<<y|QA5hQf;0q--b2an$Q*V`03nb0)`3JFRfpBpZ_mi#I|(&`j}Vmaz%3eLnp!=#m02@fKw8A*XLKCd%GHBpal+XSl?uE*o{+dbn_fwouhCE44oZUQuh?%i7>J?T=#jH|svU|#Q->KEw6h&6C3+#ta@YupT4UinN4xGqXE9orN9kGj!7f6XhSGVZ_6rBZ9mtAGzD4O6*s0i4jy(w`VHqk(c3*K~=Y!F@FQ6zuKm_M?Zp(sF>KYshOSr0Ek;VIJut8ibTgL*^S-yQx!&EKOLb1c?=EAvb2rk!82a0^FtpO+CKg4$M&Yjv6@H2ytz`4DhTqYXB+(z`DX9t{s3>&7_l@{zxp-mg)EY{jM%@Rio3k4_;2U&S)J@&R_gk6>}^|+!k6{ExOA)OZp5R`qyWIRQsa(2UTaq8WHr74&L9dQF_l=Y5<qRd(;L=4LW$eWwK~Z^aM1+^a9=xK|_|WFaLDdc2Q%_63<m#-ijFcP}EfnWmiyY)LYftfGJ0@wExCx=wu8;CK6rcIvF4!o`wg<?vv2)QPv>TZwOiC+z7#~NSv)an2T_HItIlHJOtGN|0K{f0JuOjQyR;ak9qBvw-c3c8>OSrUbCLX4*S}r5}^|Bk-0;&LYe63%-5JsoOG!I3T7l-p$g8n3_uz+8%0|>W)j7Noa3EPp82>ySMdJ1wh=m)=qD?j_SCgS_2~(ZhRKIr;_Bzs=J$ZeA+@m0^kQ1%&>x^M5ZKnd2&Z^vdb_xZx6Sy+oES+B>A0^`L*>(~3QX<v^)=6Y2~-MI%!=Mm&nQl<6%s2j{k0#>+bK{b8kUERgehDF!7v8(2&?ipj0U~KTCReQ?G;JRMN5f+1ro`g2xpx@xY4LLgM8(b={Q*^xBWA-^mK;?bh3;r-RQl&m@jFFU@!ie$mNDkLELI%I~abm=&S&iK+1AIhQzN^z%^4<h3@923xV4jXl3elEwZk?0A{g75YLf)mt(+u2%|e4Ij&2WGH#M{xp)m0p$L*CA+-K#cJ&i0-RXx;M@}c6wUMuC*)Sz~set6jSSad)cVhf^B3Xh9)P(L`yCJ&YSSb>BSY|m}>zN!yAKa59`t&*0JVO(7eCLCx3*-LIX98toIE*&hpE{k^bMF$6siB$lz0)+q8m_IN$IiKV-G7qK+s!Q2aBYYtBoIUn?v!6xR{s_(TYY&*2{uNR@`GDm;De7{8a(`^T|8@;kGrD#Vdky?RR$C<t%0tq_<$c<i)n-=k9UFAv`wrflNIC`Yqp(({n&(V8t51dCY*w8hMrBqf27gm-puHfg>PX)5AJX`<p-nd)!HX{YP3Ij&Kn>7fYEHe)I#75950j=Iy;{^>oE{m@<C%A6}sDnX(Kd^2YsDPG@Re$T&|q9eahBUVb-h1@KTv!=nApWXY7Oe=fbyQNR&7ggrQ_s-CJif3@zZs3q@5(ZU8Z8#Sl&cWVxJRpRTA@JcFd;D7aRRmB15DZM07N3C0LfeXK3)Uw?Tcxl4j{5Dp4ysO2`@c+LlbG70pC9;1AjgK7~sW2=h0ntxODss^9B!C9VOxq&188D|4$BTaA_tb+60Ju9b!^ZkrLbq4GxZ2->2S~zRXkbF(F30xrP9sI!+$;E`5Kn|imYZI>cfRG@h09ZLb4J;!}t!Lm0jSl1dxCy1P4}hRcAnoU^&b{nDb}Ez;0h0$BLEMH)srVN-kI9Cwb(!!MaAm}Bi9Z-e%x`(nYG_-F8xo$m*w~!8S?`I9x=%P1R0$<Y-k5;a&k(3kj8bD#!&pi^P)><h&DJk5#N5b=7c@Cq=mcb1b&UndpK?MXzRh4>b3GIpAgJ7(FVg+R`;N35^@$B1<M%%y1*pG6LPIwYe)a*($(P-WupG0L+=6<6=ytk1DM$|Gd2V>XQlzMYm~=kr(>Nq%pNs%(!{3e)zR?XrJGCT*zhZ%E)_@?oB=v|#@(V?l3<OswuqC+EEhkn{c;tX0Z|j5w<?M-evD~to>+LssWW5fP{ecn(5nY|kB|CF=J6CofXM~}eH!?(l+k2HfY5!a91|-I>sGEsi!aNJk>u6v8h7)1))p*5%gjTu;w|aA8Va%+5vH<za$up%d;;nju;ls1-cI)OEla8xd&H@&$N(;{PX5}^bp4ZGb9}5>E;zw*h`aDbTgi3k?8tUiEji0<pvglgm6IMW)GhBzlS^xf4TM6JL8>XED=kby&q$4}92wztU!&NcWD{%w=|51scrGdT>YPzKjJt2HmCh_`ON=JqEax4lqVQZ^$MW6Fh@v8gE1SG5(nWzO(<Q_O$7PVfi6p&5Mpcq0!N?4j-V6h+|-9~@3i!-*XRqP<Zo&N?VChpDv;ZdpH$x(ickqFeqj!1CFGX*k=l9mB{8N#LPXjj2n;3%{uj#n12IhVr?WpGy9#E_8(^a_0`g!K<dHwT<6&gV&}$BfJ$f#9pi!(fT~t6NhS;h;Htnj5RWnGCoBR%};Ry*u%ylw`~4S9u9PZK9L`=ogH=@k~)Z5AD$gxPDg9E(or0-U$Vm(nl>W&5nK}#Yk~G?P}3JTTkevn4+`-nBFYZa%wW}eNla^%YmLW()RhUjPE<|lq}YD$xbEEA1p?d1=&UB-EV3)1lkw*?GR}^gI8(k^ki|g1hJHivvy@CRekbA6%8;D#H+V{)1=Nu1B`QoLGd<JCY4act4SB3!9#APq<etSmtcyjTSu?zf$BXWaC43H(bquXWD2Z?TE`c1B1M2Y45R>{Pgo=myN?HrKK@)N+CQeuQrD>BYm&*%h>X$FAdrG%z1q<Lc9;o;4C3w#xf#$t<{g9OpOXH!`>ebrILZcf4T&1w?`$&bvuuME3Q(9MQ6<p1^@uYI<P6@Oht?X4l|W43T<<}OYijAK$U2V*@#my3#^>K^ggH+FSsQ5<Q6>9)jc1%S$S@XZBmYgYxblS6%BUign&>J>eX+5y0OTfq53Q7!0yLP21f#Y02$*X+u37;foR%Ymtz4J_-oo5h-Y*x*Xi28#w|6()Q8g$<BSz<Y3=ZSmrNkyRRh#?IPWwJks5Nvil^ay6vy^;Oa(*)j!3FVhd;qb@$jC8PI;L@z37);C>g*aYQ)8nkWOD9)<8qNVAHe@ptP6E7SH)11(izHU5Egz4m6-W})74E`qBFLjZf=osx5IwvS0f!!sV^-+ElHBWVI`?t+wkw7I4B83SOn<kIO<;{rC=%}&BT;&yHUa8$Sxo!VxJB|RsYT{;+awoLV<BoRU&%r-ppkDB^(Vi%f3nH6ab(j!>1=`&Bxr=(&<#5s>IixSIU&oEzE+kCc5g$<r5B!#%MJNmAyb%uOod8SJ!xkE*LPUsJPhLgSoc)FsveCQkmC}CXZS&^cjBu!#gRP_O|sM?W&+%F|--mnsVf#1+k&~L}nB@NaswDP2%ff+?nSqBk_ztud!31r4d@T{u7@(296h`*8GkRb*MHwLL_IyY=fXr(7U&YYxd!W_<rfbe$S!#V6S#P=W9o$?I<%yiB61>&00p*jI#YO%XzY$oi15Y2ZAV6R9RYgN0C0{X3^wQx~p|5mF_=kN%Iu7R~g3ga^7(~z;mz7hV>4O%+a}dcBM{k(cN{6D1v2~Y0s*8Dp(aQV3XM5!PS_It3>*bJl`Q@*LQ?;No;nGKx_<AaOdIejaYTMfS0wHHxI9tWyDGfnxq%EqjhF^xu`g*T{#AaASWV^oDfA<vW)1Lhw*yBIWmc4rUMRtj%x#mMGI=DoY$Nzc4if*h^WPQeAiUZoy1J9@o(7Abs&BqDd+ymspMs&Qjx|E`yRaDTHzK?nqwN}G+P$<ZKSheTS00Ywn`(rXIypdOK(`?nPKG%zmsi613cT}!+-a27uKrFRKC0xh67oVAmLQjqq3?7m*@aRX?#DEq@ab1-;`!p-zgk(x}lGRX&8l-)_!P6^|45t25W&ImI9NN?c1QoeqiA5A4o~b61p!UMOrK>k|@nJsw59vG~2BbXYNTutK(j9OF#`===X0bj2IfY^*3*d(gV-V@WMo@cA64YvKsoHb(9(OSBj(Xl;Bxqa2_VQdcbh(W8nWkncE_phzc!TyUQj|VjFC?bkyuA2q`I<ACiKx!!t#qvvm5XJM&Wm4|!)^`WYC-YEcn(HYzKn1d7!XPD@s|F}Om^M;l~~gaS@-%I_jtKJ`ez8le&8@1maZqNcp>y}ff+Va09%COPSB)RB$3btH}L>BxkO_iML&<_+716N)P_EnPom6?)Ep>h;^*xwolY6Rn3DD|J+Zi1)!ztNcYX0Q9LCBhG*3ba{i}RZ~tN6BNz_^nJ7?HdVyPU+B$T+VB!(P2yHKcnOvPx=kfew<-OHJUhAI>dXtSa|h+qvl={@^Tc6NG(@ATf7re;LTIAvWAKHs$zag#?!7=R-3*|-8;ty##De}hrQzgR&SssI0qN-l6A4GE-yiT%ueO8Y;lDBcpT+T0WoD3Gq5(yUxuIsk3E0k|AKXw6OWi&w?*2+&*1pDhZFfH+gisjy#z|e~cAXYm(WJ@BfIHqqh42Su2#PIEbH78*6DNpnMS#QDo<>)V@8o7<>aAls=*=;u%K`)qPcpub{U}hs6Ix3d6x)(j5`Ve2&NR-Tw89fAV3q_$Y^_8yON-?({7C-f+sfhPDKDzygSZ_)w<y2@Xq;q-D9VMoYC(^aA)3nPm?SYg7v;Bt7V>GqN0D0t6P9rKKM96zl$^H(Z%lnJ`1K5PMfj`%6<2Atr5el6FpOdd8F~t(p5Cr)du44nCg@F{R-sK(8t1K57zh@95$4TT2c>y&+vXG6(-Ru(l&TD<iSGcji6d}=O(UY5aa$P{oD`)_=uw{~V13Gaz(bw5bD?N;bLz`(Lye+i27WCQI;BPiQv$n{B;;ryyG~;e1>tJki@ZY1%<+#TrXfSS1Ua=?n85+9TNWs42WPQ(UvH51%=`*>5(r#B&(a81(~Y}Id^QVkuIOG$$-u*DsWzZ!C^65Ou?AszhbNu9eGW&0&8`aIqmV$e=BdO9nn-dM0e+PxTG?3}6`<Nz__%CybbKs8K0hDC-|O(%DC=D0m_iAWMIDl9-)@+gwn}^xPodLZ@X9B4zO=H`#jm2*Y=6bcG5;qF=W2p+US+4oqFk>bive&7Wmu}C81rcNRh%c3e1vFN|KZ8%L-;<$N6DDpzwxNs^J#5DMt^?IGLHUY{%ZU-Db2g30>p&rYD%ca20j==x(qiG9+I^Ng>ZD_yw!Qp%XBt*ud68Sn?G5pThYZT7L)*5a?Mu3!yy9Cj}&DQiTtwx?H1z3?n^##YF)zKYrp3*@ky{M>U0;8(u%f**<QYg-X&^)q-prgUjIS)Fi7&1Z56oqsI5m?@oUxkogX~NWb+_|VzAee>V)EITum?bt$xs73=m>ztle!m`XjXgR1SlmxvC(+jz9{;;k!7H7K{GYALS=@xX1{?y_Kz85M3$BKX8XwQ3~F~yD$u!X56}PG?dYw18E#}kCd{r1}<V9IAngBCQ4{=cbu6tXqkK@N31ONFdXiY_Jry10RlA4Jk+F7n#|$2L({Orkd()*mK6zJHDp)vQQ6*S)S~Iw`*Al$(k*mnVx$}kJ+<+61(&Iz3-cj|wO^_n<P7~1Ur&2cWwJ|52k|!1l;1caNQ{`d{E8NWe7rI+M14E+1{BW02`!Q%C<S-4e4nud0;>Q3$4GOUxEu(995kw45V-mC$oYHj@ZQH9+&Lt2rbBYNA-OK(YmgT@7#EbjhtI1*H&GxerB+1NWgsaR)T!ybi-XETiobW_&aO2aDUJkeNlImVYb@iC8EDWUvuOooN`y$WDZ0Z=FA<53V-T*a+lRg}o?i^pLEf2Z<i`aylk`qX$}!85NP2gspWYl%N)&~p?3(S}9${zYi+25Xp_TH1a`vG4xQpQ6f0<vj*?`**JyBT2pD+nUM5}iKIKtA_n6NYY8E6m(o({Ye`tB@n4s(`x_0zFj?}eJ&wf*I5O>$t>pl3mnz5t6BJliY+ypN;jEG0+DTOp$?FbwX6?!rM&z<xy+i6M3*$#^+X`m6%OwK)KT?>+>T0hs_wnCGUvICvRC22CSe!kdf0wEeX8MW<m!8H3qo6l4oFDz;pY#2Qv*Z9C~9UNLjjilPwu-D=^uehItsNFgtKyPX5P7n|=q$h3@Psx))oudGPAbxIY6N{y_!r5#wVZno)7>4G(^A%3xzucG@c!|luOvZW#fV3$~IL_9OP3i83IBs+>XGbLLb@%l!C!k7!gZUCHY`86wa+g&^}zD6J|hORY}6ul{9<y|w;P+6uhNex%HD4=sP+mMY&%e_>%pNVAV`-&}oOCWxib!C_scMf6jGaUPxj$NM)6<7A#3vm|&EFS4kA=4l4l*xZ+H9jh9|Ik5`d(Etyh8o`|9bt|Z??7a{&BWv|c#4Z#%9j3=WTa$&q6A=C6>#D{LLVs^eJU8O$UacK8;k&TYUZ*iNiC?L-bCnmw=eQL$eQQFh9hyE20kTD(4(j1esERseN8>~_s~o1GV;yQ;hLTXP_5!lxzNNb)X%jG-R@R2zw;Wx`q1v5u57-a8T>)laY6j}<IRhfgF=U;m9VVeIMpI0288bB_<L*ysJvUwvGTEMOX&!ZHwm}{*uy)Mn7_o!?oO>KREG|<HhB!yXUT|C)q72Syc2YNu5i;ZO-@xryW5(~PiuCRIzHss^#D;XQ1IJ0UT&;eK$vS-UmVx)@8SFpo+@Zudp{c;M|v;DWY-I15_UXs8Cw$Xj9{w<QMCCk<0(eKV+p^D*0<5VHC5833kaRsNzf28k2PG-#~O|x)vG0)(dnpZ9H|thz(V(BZNB@4!71v<4Tl<eZf&aq1?x&8&bsq7&M%dVU&q7AZoyUdqd-XM(oDTScH`>K=Peb!sXX18y$ZClr(2#UrMxwzRs@x_IAHB{GUh9j*v9A!-6$Us2<KjiIG7K6Q&&YDREo;><!)laA8lNQ_BD+3fNLeRFHk<2CiDY1iAb$v{vSvrWwtmm><F!9m)WF;0ejDYP1-K`p4#7@k+MN#v{LHcIcUltL`5?Z7YzttGz~r~<h6k&Z(#q0-gMW0`jP&5lSr2!;E;A(pzTOq1sJMbF!f<xrBfp04+79?Pm*3nwfKyw{6D#uj4)VH6YG0T)cfC2d!iM|6%zGorWv<<tBeniT`sb;+MJ@5qkssN$-X?%3IbgcqXcQ5jmG(|Iv02<(EmGI7Oi>m5X%pRc}EfXWJEqVimU;j>XrDFZbJR->f(sz<aEhIz(aT{O`vcC_RUr3vuiYbfi9UKeJ~m;#WMI9Ej!6Rn$>1u*ZQ`Q(1d_M!6;YgSK<(5-IYg^iLHWjzE?={KP*x$`a|=YhjI0vEArcWr;Ib8zcb+q#OB#zbOK0G(`Uzd14^k;qIEgxYe?@j$g1ju98*Bm##VJggTjPKMN{|$=+#sxjmr6EIG^qw`~4;hDJZkT)Cn{a2v{e_&z!(XQl73X7sa$OJZLYLbb=bw)QBKRR!8$q#4hDOfQ~KHIGa_&mKhf?9rKgev*v+3xKCm(K#h`LM&Nd6u*iRf1f2B;CC5GJONzv{)5)?5y<3x35e3Eb<SnGQy?APeRp6lpP*tf^j21wEMxP<dE0;;-@`-G2h*iNFgL(RPm&067LZ<^}XzV{ldj_F}L6AGC2s8#|smK!5s>DmA&JV+1zLKL6k!V2l!dJ4a3);SC&da4EEzlCL837G`DRL!2X`-4r5FJWeu?XFnAUHE)UWX_FR=TMD?P3<(D6V%-+8@JzeYYF{s9u;8X?(u3=hoRSgKgAI)SnzCj-oTl8tBP%#7<VSS`ia$nc+w;J-C)^E0Ll?Dh)gRA{o|#e%+g$oozB$Q)7m}Oj!{@a|yke^;J3gWW73>MTad1VaAw$_&p0+G1O~7DgfMwNVIssu*OM*zG-rYEobK8l`JY#C{(>)i6n$bL%0^Fv%MYJ7t&cIN;wzO+oi-vzcjOFV2~q;lr1cSE?S`({rUB0&${IxAOjbCAs}q4TZewQ47sP?Mn9-IQ#a9h!*9|=N<)nl4)C|$dnUgLxjoc<<6$v_v@qlF09m#2gJMP&nr~JgSju0R?~KkNkqTx9+SNn5RD+7}1*~s!9xQ@XZxumbz;WV88Mh1w>D4udw#PcbU@SX^F#4k7w1@G9CkcJ15VD6)tc?TP94!RGt$yEz{&hoOB~58H#cngD?CAzf8D4yC6g<hhE<-k+26Xrsr~x~>!qi>uR9Hn|TBpCJl~4G^X_cMgr{E`(f$_rV!C{H7{e11QFd)J*AeWC`0pBQp#!cx5=EnJ{E9QKU>BrN+w=@hj{1X(il<qrBG5npgIeh=BR`Ciz`l!s|?r-`Jk$4VY-K`PW$!`FIH%-O;ai+n+e`ruG7^$L*P%q`BTlgI#%@epe$G27BF4jm0Z8>zNRx05TS{>A#rX{F{cu|vspsSHJi`Cgr0ZdP<nzaO1;so9aoZuwS3R8<J@!9mbweN=vpdD~Y2;7?JHHt`||5?dYkInptZpv!T*xiYmqG}=}6&f47%OP6Mx>9Z%fRx#@^3>Wj4z8AW(%gnqSE?Jk0e$cuYv^-EiB>J2y+J^TPkQ@jrA}rBdFXV0*}wt+=(ASJc=1x45!Oy;Gc9cJ^<kDW-GGGD)=g6d-XZF-fj3#F&vgml#RU-_F^TbdOjC~^>HB$#h;R8EwXr?3MLJse!Vg?0lsuTkPndjX%nX-C>~r%Ih14OnH=W@TlU@#uU|RzLO?}MyrmSowE)MrJ6|+`V9#Fp!d!^8mC4d^nkvaq6KVmv^5Z!lqu&UOM773?~+nj?GDuGl>5L=<^p^8U61%R|#^atQs$7C`7mF+7e)7fYRm1PeJpk&sJ;aQYCh`5tPRv5b*jLbyCC+sVl1&2*LwZ+{1F~o(>#U{w|MReh}&DE$N`@4kNKg==Mebxi`OgX}L0PM}Mt`%qTBC>7r40qa0$8VUa^0#6L*6NW+!s=!BbWR2&(W0&}BOEJFc3__`$uE$Vk&_TTaAS8J-&mF=kHE@$0fOn04Huk1^8(Nm`@-4aX4mCvK`$2wbj{E~e;O3v2FRHxEyXGj#*vq133RbbNr?ID2&Q+T2@yV4B;XPWlq_1eVN5>2)KZ6!m!<91>A1wh5^~Txft@$^mV_;;&#~!Iz72^7Yuv5?M*>kwZ?*TF4j{v#Ghzksqg5R{nm)PTFM%6g$0e(V)@GU&$mH?dmf_spw^{~h$4ErRH*{pI(r{dkV=AZ<dSGsAE(<wPMHQMy!fK|<n}C4-IEJi%`BLy*PswQ~2jl#3s=JxsYz!>E7L*ieO>CarPEfm@jc>?wgB%w`@QVf)=W9R-^}iC*ndp{N*qW2%zpxjN>~b+YFy{e_%0?fL>!;9Jrg5Qm4dj|zz&kkr6J!5ZR{Bb9ydi|T-z%h{t%Y`4oa)lLUe(kQ1T~j4Tgz(l&hXq{!3oiVLJZltA3~%KwC)-0$>6PMWY9<)!udbPf_#N~1mt?bC&9su$Pxh|zvz<?z%aC@nL+a*S@0B)wcFoJ`?PZP;S7)WG1>dAr|RsaAT?Y+0$qau_k*z^;(87CxS+H(W3E=GgKQc%dHmw|27(n|k4qc?AXR#Ag_j5r|29fxHl&7=PNAYR2m6X}b`7zRLhY(E5P^ViK|3;8qhq$u#_6n|QzJ%h7jY^1KUoaI{G8aAT9~Rg8PzMuT^=|qs<A$NiC1y<8odlsFui6Qs3ofg;8MJ06~}#Ie&sRFx)3KknDj(jdjFwXS!R7$yn`i{4;MJ6Fe}C|)uV1@9T#FP1qCu76G5Y)VPNg)cLQ@r6#?gp))CWEN$g$%`3*{4&7+8%WRG2{5q>oajJ$IsSg5X!;b+q!r<qIMZv!$0F1idX9q%AUzpqn{@>{rpTYc9KL4=T<e?_X%Mj(B&ol;F9+eH7UJHl)&7QT^4pmCc~xl!8omc3Go51csp9n}GaucQ&(>9Qk(c7m(T@hSCSwa_(23;17CpdOG8vB=9siJ;E$KmhJS(RMJJzzrQ9L^j(WOZYFV)6j~>{1#Lq-nNRh{`3JYrYm8<8oCZuh&E&`Wt<WWS;{{^UiJz)f$lDAycar=he=$8a5_~I^D`tORi6{HPJnPpy@if=xhkgDw@ZGP9x4u1pL(kd{91v#GC62n@^uazch!aQ<ogX+H@nSO9axB}fzGAz9+!9csLk^O2{yrnN!O{*Peuh>Q3%B$|9kS{^8TsAus>Ux1TS#sEB73-Fs-3JX3+<BlXx;1Jvtf#iP2sxDgN!G*55b|L5uh7;CvKpoP4alS!6v>5nPl5eE5K98P7;fVt2Q*qzqUGyO?9`)Uk}#sm3A#i%g$-K$Ckv^@_U6FrCMCyEB5u#mNLJl9Lknu+L%$8dIyy%~wUaeJoA%DK;BPtcEqo8WR43mbL3N#_}+{c=0w^$GyMu5u=DmYWWq9I}x87#nR>hSVs4fn=d0+!=RD};<z=7=YfHxJr3gy^+L>VL{c#3+R@-^fHquwZXE#u_dO&i<Pm59+(vNg=U9qj6{OhrLbm-2DF1pq+-sB7wv=5-01Li$7an2mUhL44dVSJLhkVswTH&qKTh}s$RfF#0zgTdLtpZc6M2laF>_R?V*V4tTu7*p{j1}^dC<#;EQ1ueAORD4>Ily|}u@3TFU-daV7w;LlThrM(!$t~WzC`h2O>=bzv~f(Q?QfauKV`s$XqriL^p%78li|*dbI+kRZT~R`UR-?8h(1gBNQZ`>uJa~UUUWd4{F@Ej>`2bK3*2D3RI6C76Q?$os4C|<QzsjE<M)DtA|Nd75`$g^{4d!znRwjAF<|+qE!F~jkd*iXoTgaGPp^*m^4E5>q``SqNy}k`)fnv4slJb)O4+6JW~OfzQL-g<n8jA#2wcb>v-76Q@_Pq|QWuGg&ho702Wno54`CnmcS(m|>>Ol3O%?)r=vQNi5aJ@oPlGkX<lj!hfqAi*qNFZT^e_f-6zaeNm?FXv2zrB)JXs(G-mdALws~QzHlU6P)>)oimEtw6!8WypGNgAAYzc!B{$*N@VwIxSP+^QbIOzhq>{_}!)KmJ4j~(Ob&1FV-w5DEDXQb1RGchw;wNuE6e?=z>N&0W~=w9x82+|E2<P^_ZV%?r7R_IyPJ%PTp?;v&vhPFH~Z<|C+1RZzq;Hq>U^9Sc5ByUJy@;7RJGzI?Hu-ra4PA3D*&%rRWV$lbp8m_&w6qziZADvN|fcm-(zX7>7v42?8k}SDc4-^5w>1E6~c+UAp7`d8<#aIP3CsoHH8blVPr8A=FFd~Y&0j0OdJ8s@|P(S&w)wdjZniN;B&Hg>vm>dzfcq@9A{~}RaFU2Rox=?A><<ta5vH5Uq0^9M%C;(x0w9$|<bHJ6S)VX_u&k!Luu!*h&1NRN^d|}2j?k6+iTKI~_l|iUSW^?3a9^VyI&~4Eps_WcPB%)O1P?aNo3tm>gEdpRU)RqJix<k1@ZI?zYtY_>Re7**D%#h2U1cqS-<ZM$nM2jo90gy}Rpd04PNXPHMMP#9MCO^u#Erb}*OP(8*Zog_6UprfNHL>YIu}i0Y5=4yGnS{hYx8(;lX?BG`2#YFkt!_8|06B@Zw7mr7ri>sGpBKM+^Dd_~rOa{Z%!8`~#_M%bWJB&m7x!w)L1<8eRm$&g>KLvp!X_=DqXZ9%g8U3r-@&<EMfeHJYk-!Zu$0&`#0Jhqh@UagtKaqi8X6(|+PQ`7ciGL8z-fGozqW)^Op0OI4i(4KMwOJEizswJOk^o_dxe@;Kbx0@ey8X-2&5$d@Gd%odQC}{AtF?Rv<WXGP-8;E1Q({3=z{ohv%SjJ+{On6xM7ZMnwqA=f#9Txqk<f&yvs|_voWLONK6OBR4WI`KofXDmBrUUQ&TEB?W$ks+^s7gqc==c1PjO_*nGG|8tJZmw?_0?{|>h=SU82@6N3IcFx?d=;p0K^o8lW%ZLXW%xU-NEf!;g`9J3?Li3gDVl;aplUR@+z2&F7kfGx`&o0_S_0l^0h?CEXE6+2bS$+z@(k&CJ?%gcc3nWtj2+#w+0x-g!-8JYOW1>wbT+G0f}%R~&ki%soH;Fdjj6jf8y0!S>Q+OPHn!J{Z@_oIR~YIw)P@81)Io>o{`+L5-Hj1d8i8K2A!Fkpf7O!6!6#wN@!n8>?`6?AY1DjiWvyO|z=$BA6jv~F|dc8Pvoh187OF$vQjYWY1gBgSvSXaWf5J)#>t;(TH)a3)vrO%N+=(gcQyUAb~@sY1g^d!ib1x&*WaSvP$_LR7;BRNZYHB1Rg3)Ag@h8eVUKeD>R<e58(}8N!2XKlLgE7z4*|oe9tOa8yZA*G|{#?h0y|?0$F7?Z=47;?1C}0e!50##fF#t<y0u=J6iFOInQ7ETfuYb;j&oaAe}0vFraB^{C+EdshY*$9n{D-)xs@N6BPvD2yAGVbE?0+x$lp_!tS-W|oKQY8X~_)heQ1b`pwt3tUjuxX-%l+HgbMREv(YE{98QiVamzc1@4NqT<((92nE)Lqglpd9-PF5egBm1~6-PwQ6)7o7B51eD?(v7+SvJ3?-SA6rXOB(g6yRCCjAtl;u7g5_$TK9UV3nx8Er}v`Tps2PDu|3l^D-7U`3$JY>X|#2|+T#ufmj+tpPTk`>R5LwnG#r2dp0T0$s7uMoeUFE+I9^=S@4j;+w4kZb{Cdb@a)o=r-=_Y@%|@$a}b=L=dt|LU|H7X-vAu)jleToULR&#?t1Y;Zwp6<()!K=BQs#Zz!#Vg&MV-UenfE!f4A&2wO9oH{sDU5COJLajTQ#Y;|e2X=pISyf5%#^2fCR5W7$TjDQnOkD)-A0;9)BZz7c(w>~>rTvAoS*@RL?f3iR*Tc2n*@t+jtI|P=pDS@wzZi@nz#UB>&CUrlLW&^aNz0$<2l(^a*|zNBsteEhUQ<l7<K{|(VA*V>SLleu9i0T9wTq9?FslqMKL6=;nn6gNtY~?2GWxZxsy&83(b3YW(1E~P!RSA_a|@SIDf9^!nZy^!9zNHZA@4iiLc$1#9khtYlM;z!sR83HQnAL>M;YPn=Ar3pQdwGir9Zfr%-4L`wu)bnA{T!SI}@5o`pbxE0`FJ0(kq}CJeib7tAa_#F!iioY~N$RtvYtU<up0b$~8sEt|U?yG{mBFOssd{<?p)rqek?J;<3BB(4*xmq-CQ_;Z3U0UM&g6*>yGdiFKg<)BPLtV#-ean^{o+;p;gT{X>YaW0AlIyE*1^QV$|M&ZKh*U^ykqeb!vPI+96pv0WEEr}8y`8ZMklc5$h2^!<XTP@4|_dPayj8N_=|2D|-@hYiw?o9F7se}XemsXXLszd5uX+u~j`G<GA`nO)CtxZzSR(zr2GW8e(2f^H>`4W?(ME;vWUE>J>WNYi%kbSln^I)f^0(VR9gs3#b;{A-rg@majLKWF5{e~UpA`ota)En$rxmiNZ7_)1IqNM7wW*O>Aq(P*8>!9Nr^2)@&hnk4^WgD6FzhLU_t?+aNkMyo$G6k5muaZvXU%*`DGsvbJ_kxvCRYY<L^aEg~-qp(NJni(X1$umaM5>C-OS|o=D5=*OyaH0j>WTHNQxnDSh5ESGSv+&`#CPi2kRaTK3B1N0R>t*y?2>~nLN}e{SSQ4Tb9ZUQuS&0{Ey>6d2zW=}B1GB<lpd14{6R|(S{%G$~;J(^-F=z_LPeEstw<_i2U=-X}c@e%KU_d-!5Z-Bfb%jRXF?zs*oZ(M`7cHZ&_mDUU6E(;idyWxYeIN>e9kWv5nPU+$p~_Wsn2ICap4`Vl7Em$DG3zrtIEc>kdh14H^r`+S#{?DS1iZ9x7g(~28T!9^BF|hKClFulTuKAdR4%{Qb{RWJneY<u@GnXFI$&0!KbIDLT`uQsT=s2}zi6H<h5E?%Kt@XKI%}m&L>cZH9@)qwAy(X~C<x?imLQxfOkBBXx26&-jLb1bJGTZd=qXQZ|5C?mznY&6AfAML2%cF?h@o6j0c-s<Q(H?GhwYw^YI0komvv!bdW|y>iV-{t;e@#+4_wA*IoPJM7pCv*&4kPp+-D|m+xk$1X^GZ+!$?)pb<t1Ajc1Eyd4oxW0pP9BBl3)K4iAm4VkUg2jp~kscv6cr5^RN3%__d@iQFUVh~{BPS0NwMt=*=p5^8Qo?;zhi<13*(Gm7|~zC7VHq=er3K|KB5VfcP>!HzkaDw{;Syc*lPr$LO$1ddicdZ@h?r;e7-tz&fzRfY<$;uQsq>J6ZwGi|O#z%Fl49=np)UU?HS58mcBzKgPTLs?@_e>hxZMCSMnk4t&Qn@GBz!1$O_ZE8HpocO-zCPjIl&esjNdDS7sHP{UyeIMQM3ApV}2g^im@^s0%QTFSs(kiF*@}z|Z&$>mqAd5#Rp+ry0p^DT0o;0Q4c7i1Q$s6ZiT`ixpwq+9RaNRDktr?c5dfAFZtTQ=%0UtIQrJ_(am96xv^j_m<D0Rue^#R|{vngXFu1L#uJ9fk5?eeRNRC)F0tJe_k`)cL4L(H2-H}kYlD&Oa)fe>mwLr^C49Z3ej@~W)d8_|glTWd;vEJwu=#_0$>u(Fs)YN1G)&zDviwR}*kzZXkniv-%#Eong@Cw`^?hmB{_53A)@ZBX^d=aprRezMI3eJnQae(TqO7l>X!%#!0vbLA@5pq+$)0WStHK}P%F&`8L6mL*xF#nk9((Jqy4xG?a>=t|@Xjpb!3#Rv6Fv!{D1P|?I1b7w@ic_%XHYgNd(dv=;khARQXUaA1pQV(M=aQ8`(T9Op`8ucS20z=4ELsf+hjx&#pGnMtIb(-%m08L3Tzox3aKQ1`gx%qG$6g-Gl75B7vwALK~^LjO-3OQDE%o*oP$CkZ!x`+z!;@{IvV~YeyYN|xhU=vdkMj-Qg`|28#b%$5tvpQc-(W?j-T9m2jEnqUh%le{f->nH{%?>Qn{|47egcPL$jdX`mPh4<8Med$xU_^QZ7j0HZy@Yo}26Xr5wULtt5nX(~N|O^!NPZ-3hXL4e#dxaieeUju0!M>)SjLJ?_LluUFo>bHtAP<$LJX`plvbN8K6iv`l^{pNL-I*fLKQ?I3q!8K=E0<}t<oJ=>+vMV0Dis2l;k!C@>v+P!h{oO;6J&AI4`9-A>m2itttQ!k^)fyG%8>SbRO@2{U(cmL^YHZXZ5QD^LLvTyPKgicH3{JqObbdsINrxRbP6m8O2(l>P(KTUgPivXjIDdSds>*ENJ{m0gb6*u=p{)Vac~9?Z5;fZ){2|;r)~wO<Nrv5n!3x?3+dj0sv}}IiZCls!OJYzkcyb;LnQ?j<*{7*Wlb}vnfhEnJvL8Z)I`~ZFWMRp};S70}5&_np@_%+_v&bZ-i6}=Gkc|gye<%BpQttQ$d@NzYtj!sr(px2r8RBJ7Y?~%0t?O`g22lA%WfySyEd)AO>k)yfW26m0Phtuz;D7C6CmcytDE#aBg78e_(7~lb$bY>4Mp(K@m594%8eC0K0x~+(b=QLUqTAz3Avrn0FnC3~U~}y$|d^iAlR$l6AE<aG*e}Qtyh*pQdGhP{Vq05;@bwhRl`*ThMz9Ut(EOp9ms?1lz|tO_Px+4IiNgHb4RikLF80vVz&%wnU=iHY!Aj?C(jISnuc7Ah0UmU$9I#Y3M_g-vVP2?xl8?mvse;d??0H4pNxmD+Mou2M%o?D*}t*YUxYpT)E27L@mJy7*sh##Y|C2Fu}jqonOVgPjP?(%^(?}?9lf?lXETKx2$Pi#netO;D9AxL-=vr(j-E3k^S<4MCBFcIj$3LGgE_MNc87D`=~g$q?jM+a$+>NTg<~B0$SXcFtSTR(l4MP9Nl&I)HAK7e5LnrUq}|)t!b47OZw5%B+PTHiSgb_2P?SwQRlB%{)7oxe?rw7|1Tu;W0w^$0R2Ou@+O5hoZE#Mn70NsJr%gb*7{)_TC)yh+c0%d0&G@x!rSo7j~(k=I(~oVQ7`1G^!*h^wNDqkYU7XRik8g&X?CcX^F|CJ*yZm+Of0WJvM{KLK$h$!9;mNLQuDz-!4{GKBVH74Dc60{I9S(nhmcMWA>D_NC40XV^qBLZVTL?%mzz*=0ZOcAKM=y@GD#>O$(Y_4T7smhqSzrR4n?xf!$D+CRW42>hOIDT-Ho68N002lt^flO+~KjlMlnH=>m|s$uWJVOa=+y?m*b=wE>+Ph$^3IHf2`$DwZ#bkB|7bwtyy^><tkEJaG3qJUC~sMG@tAxS8emrrqBfcd2pGo<A&m$z?#Y(^JK(SRzE!@Fj|&}AyKZr;5pF}G~m}`5k8?44P*B-2JL|OUFwq~+5C}DnSaXajif%HCm}HRxLA0mt7VRAF0M@?%2A_tU_4P6IK_HeQmJ|J7VQ&+5Z`K{F$3AHC}iFm5^{cKYP8EUB6k@bT9qMl{td8pz~flBVx8~E=@sbxPJnx_N^lX*bZD+Xf(Nf;px(~KMHCa$1D@-VVM38UK*P&*l&)hm-HwdBzQhBUE+Zr8eB+oRR1k{!rtQ2-q~-Y5)e0#(76ynsUn0hUWEm3k?umln(^QEFrWUURA;R*vDN*C=sEImY5c8Vg^G*>g?Vu-mUVONg3}dD8%4EX%5su!m#{a-fTn7W(2OT&Dkj`#*4+kd|H)Bq0=qep$Z_8aUxM*T>?{NE>deAtWkAOhGEBSZF|0g_%3p_#Bkq~Ip(3mVIk9E+tt{U0&McI0)5<wq9ESk!%oj~(^r4z7MZn$(Sr3xV2iEM?IX9oukzZ%xChW<1H7rgb!AXLEhdI)y(0nSN@9c7Z42y+;A1!7&4H!1{-AuRVJM&}Jq(dm;1Y`;Q|<v{rwk-=d*4KgC9RGN_3nHE%E>ZLUjaa+9=iUn0qXnQ*A4slvvfCWYhh>PV?xD=DJz!=THOI_$!`ZI2#s9QZ6<Pw-h%#$>nTZ{G%G>RQojQTFiFokU4(M`wB@yp?D5Y|Ld7K&T2E|kr?`C?RUfA)v2th*IUPZs2d6##uq4j*%tbkP~XVv(o?$U4TE0N;^Xq_lPB`ByjBHx9s_r3GN(5oXJ`(h4);<{?1K29&W*oq5X+9d(Jeg%fP|#3WFzcA0YljxJ*)FrJtz<{Vj(4AQyTgtH4&8>tTvu62OJ8>a8z_}}(1j7&OzcepgIB#&Adh0d7j`sC&8%p5ynLX(89Hx+6_q5%ig0=@(rdmk4{$Y{9W=q<F3%5}LhTtK`M*5z(VgL<RkO11#U$xZ4s!1`*{XD871lh86znAHzLWUcj0hqvXY@{x%*2(`|LU~}9I4a?gAW1|g%@;8o=s<gp^Vm5&fmMe$oVbd%qoPB{qB>a+1<5#8-gBg?9a=by=5`;r#TX6ur^#-doOy|{e+vwWMO0VtV(A{7TXs64VC+__{mBa>pK6W>oEELFL27w}QjT%&_qo{uOAeVQjw5*3k%o6k~JctpS7uK(OQ^|;Rl62n_LH6xcOR#daV*lvWBum>%V&e$tr>(clp>;I6aRwa6W<1g|am!U6xO;VHd5I)Qf6x0LN#+!Xe!-n=+-6oKlvSF9XP{$kTScP9C5T&i;*Vg-*SX!nx02LhB}7Mvxl;v&eItW{vDmnD1w%{M7qD(w199qc1Pm;u!0v(O{Jopb9!BF!Ei*5~eEK~t13c|5RWy)qF&BLdGta*5QtYrRvq9a(a$criIzuA3$_U4yDnMgMr<Fw|&nF5t`75ceFex<Vjl<Hp6`UCwaz{0j=zTnI9WQEb?0`&OeY#?_!QxJx{xD+I?5cH8cG6=XhOMSIJI~adK6?!zZe(BC5B9*oi>HEBNo||svx3?<B3;%g(%wWFp!^H!SY0Op0N*q8p%fCt{>&FUP?aUhjy))BMN*PSdF|+JHS&w$Ly_Vv?xv9WLSAkmT4nHUB95jI>C8f*Tth+u*&A`}Y+}v{Uz@rYsGCq}Ejtmfn>}1P<W&Y!%8z8?T%iI$B6}3<V5fy}8x>BhXt6D{D3s44`P@9CAZGwrkZ_Wun_tOh8cj`XHL$HlP;s>rXsaha;~Oi}B56gz_M_4TF|cE~q<cUDOmIGiMod+}^6n)PS^7EWDJM1T2BaMR?$bsBl3H}3qB{h5x>!_gSv#VRGv)3xl*2v5wgEBx5p3ECtY{Fftc8Oai)DV)tM+vBU_1b_{f!4JiKBT!JU{_di09Q_53z1gbbuJl#$2&@<c1#NA?%NS^R-Lpv#Nt_^1~G3t}4vgCalY5n8_x~Fk+=Zm>$Moi`;`r#l`3w*nUT=;<L8r2MIXRC2)`l$><Q;v-@!6t}O*$x?rIT<>Z79W$f4uKoU_S{&pQ2)R%J@Qdw#MT0_dC7-3+n>Ve|;Qaq+1S1AYOfXD~3jO!w@Z%iZG40nW3s%$PmaNDVyJE}Q+?eIFEq-k9JT{5W{AST94y|HpW7oFs-0Lcn&PINMD<W&sHgl%Ifrk4Qw$$zDJEt+2}?wRjMdv&pRtIF>w{qN)Acy95+j)2|4>#kEUNnqU=<x2O@%iy`WdzA|ev&XRP{M46yK#S(33;Kq+A#u&<K{FTZ^?}FMdJv#(50v=n`)oh76zD095(K!{!hk$F+xY5D?H-hur{{0zT`=S-&o==HLD~zTt@kkAFG)M5shzl>NL+E_N<%D;&DmBWU8%j2It~U=E^h9~nI6zjXUa0-j+~h90a(BL%D|F=Cjc8_^MQyn$Px4wcGLDGgOh4$o#=z(`luK1=NFA2(tSSZM&0KkTkGOCEM<P5O(5hH4thkKlA;s{FB`rLM701d%9*>37=CVA(6Qmyv=+J0c*f8^<0j(o%k*4LyA);9dU%5G`w&g}TJi#O1w1Z)I<rny++XvQd4_~QY|dvrZ$(>1gUVBZDd~?yd2c6{CkadyhJh;1W4&^lJs_!qxe}UX0Nl`O<hR<Fv4xTMC)kxw$rB6QPY+Un!z)v!hv0gYQN;GYh;7{Ct!TbvBse{vxTwQ)kS4iC;&l?J>O868_sAuKSAZo1afegBAw));HGq0&oU!DPMobQauIBJk3j-nze$?o<yMI+-Dz++YrMxOoTk0BARQ4O6Ky{;YS>*%<!d@IWdC0#=b@Yg(H?pQ^ZNTIshtIIn;$w)*27hKi45WF%ScwQ8km{Y7<r7xL<OY*3Vi0|m#cu?LMIpbw3W<0zau;1Z>2e8A3^t~KKi_n;=EPC82b>p~uI0mMgFs>uSjfQ<bZ~%h1k_t12)!nb)N&C7Wr9&|`=3zgnF8@R!$5-tPFZxbc;K0c2I#~>7fIYUloSM7k-`_9He(14qA^z;kLQT+K)E>i_otsS9S=w)SPA03RsOJ9CrMg>`0nJ?G{WEkX-cMtv>ds3@{zituxz$!fb*&=rzvIi2YZT|WpyV)pty(&Y0+K?=i0_kO`+bwQE@hKfQYk@#{Ao}Cqvl)BWYl8+|p*iD(|m-GT7raBh?~5s?D>5W~-$Tgai2m9Z{miKe!c7+-j9+*n)yu8PP5U_NT1*=hz~Yfs%X)GFyH)l0fyN$4@$49Tbq~IpFIwmjJbktYD{&KM~EK=G{zg8}VF8#UwOd228WZh<OapurFhlL;*%qUnF{md0ewxo8<FWBNBI5ioL1DQaJoVsI-gTV0v7C4k@^$mGUU(YRtBr;wodt{0?M5OajuA^@jwNj#*#W>R5>komIOFrkwm>h_%wdz*I`Bn(0)QrcWB!<{eV!JA#dw1fS*Djwm0|DLP>0<fX?2ZwVeNGA7n5dC&;qbnF{+v}r_P`n!y)mUZxHTg6i;xpBNeqU3=wj4jasC)cXe&MJEfHXEglz$^YV)z5w3!HQ)EXT%B@^YyaASbd_OZ4YU&`^e{~x|rAY77^^gL#FY<miTR~O!^`Ppiv!6lEMey?&<TkOwPg$&S4|$%E@;&I56Ru2=_}YsW<jagqnyGI$s&9F;GH<7TL9C3Z2@_HCe$Hp8Hi2kQ*{83#qt5be55M8Ojuxc}`Hbm#|27LBWJrwTg`dFku-cfjxXiur6O<Qz1o}bNU{ix)fTLbD>h0wXrx=4(v?2epVx@xQnIAoYPDt){-Wb)jlpOtgKbMf@@*#Td9FxYRrjD`x--1fV@<KFUfF&qL2vv3ioSsBUoZ74Q!siRso-EEE!-^4sK^u#!Qb$!YCUc8y*6!a*@-k-s9gNL>bdZ0D^a155F|8LvVI}p&lu5C&IncZ@Jn<8D_Xs6rS;E$g@h&*<2d<+0oHnK5C3<gAI5neqe3lwCl1++6NI>m+l<N1;PW=SkTJ6>T$(STyum3>97n7Hzs>1QXlfAw4Dr%#f8$l4xTc&q5MtxFNFL0mBU!dIPKlB@FF{x!_ND2P}3mMrZ<^mInllybW0eKrLRYs4OOmo4Pt6XlbW6z)3}4)8X<<-Xg*=`bUR_K<Z5&C4~@PHhRsiTBKH!t-7HxW`FbNu>I`C0{D^`Wg-c@(r@74mw6Jqz=Y(%F$lDvx^`3l7ctEqZxaP7v;PcATV15nMS+1*2AfnV59nuF-4o-zZ=FMR?Xsjf!M}iJMp*li&x5PtfOW|(T%IQ<iV`jv{(MVfP?eHlJx#ituZbSZ)0FJ_h6MtAtxvxu14U+t_CZuo6*U!Kq6%v><1OYqjYdL@i=Gu!u=ra7zObzi8tm#da%?Eb<ru<DI)HThnmW<cFgny=H<E${4lQ5p-tw-+f7~@`@(EwN~9y8ar5?2*kTM24oSlLB29G(1(YZ|HcwCuGuPlc~2!|?P=9~JAMQE`uR<mk)r@!0lD-l+Z9Erv0Oi{k&}@4ajq0lJeYi4NzGrCs=cVm)*ihcdp|XWy^gesYFU8VaEiU>FMIQ4Me1EWt7kSEMB-P}DmYuOQN(tL+bI+90JHyfI}X9(viDjTjJttstFLs4NBaqOE@J{9TK(<CbQr^FjPXUE0hM?0sVfdyumd>s?<ZNVbV?e$WqD(RXQ`-esLP=JD>8)e|Z62F=J(3H$1m?;`1biAybSuU7c%s7SX+?bCw$;zn!XoxLIWH7y^+LM0iWG8#z>$c0&K4_y_pQ$v_I+{qLO#1YKfZ0KU$4#Pu=BG<=7j`y<}_rgd|p!-|~kp$KAIW51J7%xqb5yAC%UQj2&@OROdZR#0HZ!npKod-WG1$&FW8R;<gdl0DW7U=4c+sJ{E__uDI1auMrCA`Tvt{FXSm?=UVJfWjPF49}G8q{KbO|9O<amFDn{~z$=V0%pUv%kd*qXyCRGBj^L*jFI;xeqE7Q>t7UoPQj2^pggBt){}?8(Mkld76o+NdW~s;JB_?Ks;w`JVm1piT6Kmt(7vsX|ZiEk4zu*ikRA|mGnvMjXw(?j?oLv?GsDXswpHGWwvX39@<S}-ikfCC3LRbD5Ydw;~J1=SP{!L%JX4g0b>?fwhgMoJ4t&k<B+f9tad9<I>xl4n8BqPZ#T*7>tsk$2JcpeZ7a+wDwyMQj|ybE%Krt5gKI;>Mc|A^7m9o^E4VZ`W#N)v{-Ts>z9q}p*coOIV=rHAU(v~LqX>YElh?I0arriAj>5~1IJrMG)ZUd(-O%LSNNaXa06+l%Cbig`!I3Q>Zvi^EOFkf9tT&gqFk`xjDzXIbz1NpoRZtnm$hs()+73-Q=4k52A!k&?jwOvketCqdu(|PcPbIulr2Bd>aK;%{X7)3~M_m3Q`a#X=7tqYZE(BO$dbE{-u%y*SuF|=Zo@EmnK@{Zd9G2&1=SjWeoKE@XF*q^pc$$1tfp{@s7!`jPndoJM9PCmp6*^U^3{;0>C>O^Q1;0>R^i2z&GMhDbY}_lUbP6z`M`4<DOHPs;Vq2^j>{w#p&cZLFbvfN9ku#y73dn*5gWxP{<IOV=3s`8C23w_6Ge3mELa0N*6H}tWk<qXdlNrx8WD(PhDs!E>0N5EfGV(f}=iiiv5WlU<c&k*f-4I+gW*=uAiKRJ8arz!uYX@JAQk*{<SaXz>6pn(%niM!aJ$goYGTOT*uD}a3^&L?4qktydxgP}R!%QoPz>j3z;GN;7NtbyfwpfN#hVzdl8L94mh8VCEfTskag<WV%-retFez}|L5=CgJ!nr<0sWOUA*F8IL+H(ww9#5_?onou-uDikjW(XW7L0f>sEJrGAD-H;>IM75TRelhfj9@qFjxA``aDU0)?i7RkH2~Md^J^oLl`PM&Qx&6A06+pjbd`fAB?mIhAGl<?sUAjlq}=B~ogxsvC^_{*2R}QVaqz-YJK-iD6<2F+@5fx5b6;Bh@~RuF6T_(dt-+vs+SBlE-j6hxAG{8X=bTLf6uHB%Ub(A9yZ6NeVJ|X7T?qzWwnu#oDVxkwe;D2sbkF}Rz%8M|2X#-137IN+f(G=K+#Otc9=yuLqjvJ$#mpliXg)re?%esxc*i?BM{GltAw8M>0e>vO$t2d9h@8>@;8Wu@bny6<$ehh1l_BpZdQ8Z~A{;6r2W1R#1z7;q<xQGs7hT0MjuJIVBDNUdlb#n1VD(De*EIM;8x}g7U&Jq{o=6$v<$r9vIqJPJSbo3bWErnHAbh$;B8Y!9dz>~7(uEP!e0a3zUDZD`O2wxCkwQ5t8|^oO4>A0wO4X6L65rDRM2gtSfS^{|09&79#H8{U2y5a~tlmV2$;s;P@rLmz$H3U%SFuTor~Xx}_p832*-lfeXs6STs62@t2!N-{3;|yt;joP};BC}=2bh4%kk{SUf{#*R0Fq-(v*2dy`)+;@G54HTRonxls`_eSC83snudSyDWXwM-lL1vcgwYLXi864BuXh~kB6k*IpcvA{8}MJx+o;0H^MR}kg-bDGXbFbbAFiA+(^$uXiP|6izuJE-sI(n6;N=q*;W=5o8Cbzrm^Xb;;Xez={cz*G60>}=r%HOB2KH76GrWyQYuzAYFVFT3e44CL$n4Y_1yXt)-=aqGsWhY`eEQwgl}e+NKgEbEovjTkyh^1kq-=?Y2Wv79Pw3ewIN6@8ZQQL};>_n}6!g2e(jsABh!pV}2gOkIj*=4-aQJn_hsJTg0s!?)*&}2W2U_omj3NGYDGthj6ETj<>hG99u0HB5y9#w2Sp>~uV!|-Q6#W582PBGHnX}=;E@K@^zI`bHYo;fhkJDig+I5VkYJJrb=h6mng~eu!YeC5fcw=3F+lOD=G)mvbZ_};h85eDnOaH4$IL~lhoUCiEj#{NE-BRZJcWznostNO7*IChD@Z9>)obXImn(wTf1_!!aB;;HnW@y4UsL=z9AP!J{vW#!dIGHIhEd~gL4eDOH2r4vC#F~e{(Gdf0LW2&TE7FnV+BEQipqb~Q_rR*m$B(b5?gPFR-j&Llb;k%P)CPTP%NO3BUykzg>{Vq$6H5dk?-58VlQ#r35s{ZaO1>eixjPbq2JkKn=S%j^H;ovyHjBN@1p!F}1SQm9rIVDlSSKb7b}VMFwFCOEW#g!r)B`WPTn!F$%k_)b=-`qw>ru8v2nKbt7;o|5#Yn~_z0sTKTFn-;xTRk06{^ENo0a+0O9o>H(meWcKKsc<H%xK`YZr!Jb-~#33+=A?TNTlSi=@>OD)xSkc*RgYt4M9HcgeKWZrBY(iSyt?)Mr$avqPZZ=g@KA@EtROZhWqFh8vVVWD5w__t20+2b^yl_2M~DNtH!E_cTaAgbIEzAg@dqL>yoHUX3V;-!*_y(Mbm(4JEWN$Dmrxot>?kx>VRlpvzm|3$(z0tPOS3fxV`HlfAMM@`Q8>pT@2&Jl6qq4o>CM@N+MmRZIE=#Yckcne|HZ8kqQHS4pr<xt^pfi>AL*_pBDHX#+%KAvP`RcfV<PoECY#q{7SOR5AC>0cEm@f(BnKX<1{Z5_!fbWBSNpE~I55=S(GOQ1^_C_<lAEMnu#!poNGM<t+#kJg-vgXKgXVy4=CFlyGWCLFJVrng5U;=yqtGk;5e+qo+Gg+gr)YxS%f$INc!E`ZDZ&Nfz42lIKi*<8hy?8vpVd?V-D+@fYWDKWdF>Q8EHaXzdf|GG8wjp-e^){E1zi<kj~3K-1qAc;CZNCe!C=yERon8*p4Y=rcUiK`OMpin^%fTJcnri!T8Bv`Yvv;}k)9SrSOcg^AXj<7EWO6#B<_J0uF0(&k~NY+63!dFtaM4~_&}nPJ%=mgnByBr$GuDdMT6yc~~=!{E(o-I7N(;V^K)j(^7%p95FJOiV2Y=`u~T{nlR#y}*~!m{7fyQ&k}*GhVd&jSd`B+yx#uZo4#oOEVkMtycStmf$gocqGTA_hHygCk8K5vPtvUJP6VKu7E<Bx9|mLY~^A+Hap2d$|_2qw~<E7Lpae9u});(oQ9-HDCV{XjAfH<#wFn<bG<y*^QjkgwUrQ}yt`#!kk*WpSR77mc=V83q6s5pWui!k2Xs`ke&Hgt8&*6tz>W-uw5tq;+B7c!q(xCLt#@RKfxx+ruRfFF&A0j&eO+X(_ia)x=o{UHA6^JRIGrO+q=|4se)^S!KgR*NL+(?{9i^Wj5Po|J00)rfV+>43h-2zood+NR#@Ms(R~Q6Tkbr*00iS1oB|zYO)Y-R@UG`E0xHBEfrilYx)*-IBZ#@j}Kwns-egFD~G<LYPGjB~*HM1vwdVZjqjd9S=PhV|l9xs90AG_kX@6>zlQ`Ry%rl@NL7I%m~Dy#ClmUy&POk!~2j1-{t*xrG9>yla)n10VX@FEQX+g{1WG#Tu2lRMDZC@#dyO^xo1^MU<8XX6kGMX}8GS{4;KD(?no_vji#7z?W)`9?OggX~ME`Eu=y6Lh_d>|vdoqHcNxWvQVusC7wjWOM-1{-anm#rHBzAp*SpXcFaZ-5@01l0Kj-1}kWwKbzS5Rp81}HKP7BuU}uf7mSC#Y-6X0UoA}(dXRL9Qf_r=L(mvlURiOVD_Ol^H((G1+$T~f61M&V-|z09&{MaGL=%wEDEyB`UJHC|!9%p<-zeA`62(ba8n0)^Z^z=JcGo8&x{pWM*d=I)t`SDkA%rp>L#iuf&f)NrR3*UQMO&tasNhHPSz`?W6Bof^4W6FqFvpG>0x^KfkzVsWFc@<OK?=|C|4n^LKbNjSUM9hqrMXrtnm8E_!<AIPEdgfxt0J+UwMMK6=?l*1-}ymUbdc>T%P63tVZ{?CbFJp)fhz!rHM?lfNP^M>bGH}}y5Ip~8f>&A$kiNQBu(fa@_J3(pR|lJf2;_V^fj`K4X*_Fa|g!NAwB&V7bmDxqIi!%vpU_D^6Uj|fl=BvcA%hCo^xO7C#+aD24yr9LpYo#<~ZGGD*0=q;an*wX+c(`tEY)PPyS9wOGyW=+ZOu@&bxbz95eq+y=#FJ4ICU+q;hd(sc%mRhSyP`?7oAd9k1CBUV~FsdFkMc!wKkP{h-JhD_utrpUHtA;EL>TL8S?&tZG$8l&jScN~q89B33zf*%k^ys2^c^wKuDhn80Y#zo?HYCN|2Sb=!yKtEv<r5_e@Pnp%GyO>)<04>ak0J|j!g3FbX}fHK6@_*f`v#<mr1O0(7x7iTJgd)n2RX7dBZW$t;7FlGC2#Hjt0sTN2Az^hBUHKL1WDF0ZuM;V*8aQtabhMMtGG_fk~P^s%Xv6|>I3L^LnNc%e<a=aW6O$|a3+of1eNY6_!lxSI2hUS!&-^8`Cm0%i*@u}5;(=lweI`u(Gj-*m6Dg+qLjFZ_>Afvvl5k~W8sO(NQ=zBwoi@CmR?t>Pk3W2B4i58}LK-zNvlR$pA!2Jr`kOM&*(SGTLLc4Jr89E>SMd9MoHGa`!<t?wD;RHAVtZ5V&uJ$J*_HP}JIp(6EF5p{D19rH9(~J<BZf&5vbVz!P7XbN1)rZTZ{C7*c)4B?IEF$`;<+wKo!j7MDhvLG<dlV_$II$dv8T>X}0rP;SHVh{<67o3S5J^@YQ`jnwk;dy*DbQ}KXu}3VP1j%!UYxQlBaB=)Fs&x?h&l0(j>~hl;ko<aIo2v3PS5@SVR~V+A58NLpDRvh0*&Md0;Xg^5P!_?kE_hG;xqME_Gs?N2tYF<&_6a!|00k8V{_F5rkE3MGD62=HS)5B$ylS{vtp*@pK<8pnn@?slN1erGdrjbs8T8)o*NbnCSd#67G7_BRP?0E3xsLQ$g5MUu$K>*0}7=C;68zG2QWUnVLx*<v5#~atjPjc<XT;~Sb3*+qPaGAgw$cQ1sc8Td}Xyv5_EQ@yNnc?Gr>%Bgu<Z}zo^PzQ?3Fk3x7mZ|K^N*dYKneH{CPLc`6lHTM}246oFb!=FA@u_g_;+#@GrIzE*imrh|2h3*S8!sT$Z6YRZ*OU`lx_!-wGfQ79{q15BS9m<5ceX^m=CcVTrJ>dF(AjR}%eK4s@3;G`#MaETrVdIVU%@Z5r-s#+xB9yCBO?(O>E{Zo}~iLL4-+ya0c8o)hE+{hQEg*1Trj{nSCE#~;xB~?fF4;9HNhT$`fgxUZuQqdWs{APp}GaZ9Z{*Y$cIcE79(3Fc{XGYHSnKjo8no3e83HD@nlK0aOaye-mtXU30KI@4mI5D7E2Zu>2R$U-#R?qs_JF>(f5ew@xV_=@GNE%H#8-eir7gr?LSD9sYnkzE!9X9dCR4cqH0+_wS&qkAr&i=22aNHL*c|(7w5@tSCWbbJITA$Y~LoO?EgP=nFVynaY*o(n{8kuMFaWtUbZ6AcQz|iy0Th`L<3D(#412I>9@ckNnfN?*m+5IEb(zv7R2PUNHHPn+d%*vN$Yc(1kFI*J?>c)anAw^!Hnj@<oQ$W_K;YIXham1AoIY97{P$}5`NuU`Q!S={H`On70iF0Pi(npE8ays2*)dD4PK>DIrfVbXw^@q5^px9eD{wxQC#@)sa(CKm8Bf7_ym-*pKX+_&9;G5QUslICa$gknD`p#FinKVvH1vc31fu$5V>;&aiGiYM}@sJ*n6u5n0m(}{jS|RqkhM<QZLkbtdvuwIq_MF&yGFkfs+V`j+n#HL@5>ci5uv!6(8!DnbM9?;rT)ogj=Ky1-MQK5fWR!|Y6-=w<K2{q5Oyih((rajJ6y{i*S2rvNq%X%9k!*HgR(Dz|Xk*)iI;xAxINa}6Z3MR)kKy8S19Y4*-ps$zfp7xqsgva-_LnSqGLG)v>Y%56vh)%Lc!Gm>I4*%1$s5BUG~DQB{{re?)l`ReGxcCtHY|W~sGBnh<4Eh7IWbSW+Wsar0YcOaUsmWV>Mrrt{{Z~C3p}A(QSM$SnHpUb#aMSv%9X66i;z;sm{n{0!<iE?{kTB}vKRNI^3M)Yi&fgaAXeJ2U>J{p1Y&1m_@bqf+YMXNxFQ<#s7&Pw!C1TEBK~-S`cObVr@$+((xYT~Cx#@W*^kH_ougGl1}u)_swYhk(sNmHftRuwOb}@{Q6yOhohusV6)J!~`TQ)&v5kceScLwW6^qBmuoJ?t4ELVT;dKE3H4SpDzZP=6S$0^jz^P`SMWIvNco<Sog>7JjQt(&i9OBpu`a`H<1rFE#XnXXHBmfB8Iz4jct;^^DI9%61{m<Q5+@W^CC{8W6Pn9U`EWSLKOozlJ0vRL$-)e=s88LPWnapQu3G@*;KCu;nz-XwzOgb3JhtL?(J9>h&BMVtF=@F^<YT9rv*7VAeNPRT+jhprj!GmrN0R-DSiY3Laj7@90`DaIx_q2Fw`EaFPrBw+M|CyOc61zHjPtMioURH9RjrXMi5*Xc<o@{0KgEIQJq9~HUFR9ec`W5*yZ~-pevl#&|{HY6u88ljE(0;SBedhlu_$)-IVJQkM51vGIZ9gopXtS#n)F<?z9}8`Ui4C)L-b>}Uz}yrdG|W}$IXgvkU;F4H>#Kq1cMaJpAKj5rSDt)SQ$F&PkVS*tBku(xTd=(r#y<6JO^gAL9z3WM45ruc&Z;TBqY0Wfpx^>}thRJ&!(yn`z9@tC;`54=iGk7leb6)V;$Yf2H#Lv2!LAyq+J23$Feu+YQC>;o1W(mOoyMTmH!k|&Pq^l=v0M0r0`9Hc0d-bdpO~hz_oB{LUjh_?GpP#iil$Z1Fiy`pyed9U%*x%+m$h*cKG<ob9e4Dw)aC^V+PU7tm~bESNFAPp_G#1cIM-AtUjzC4<<Jeg`A||V5&oKFLw5mUu%vv5_B0mL&u^T1n0nW8s@~48UZ}>?7vHR<IGe{@@yJR*X~AD@pTK!&Z<H_^XpS{RHw`q`%3;)~IucF8mJQU&kL-hW3sU`v(f3U&xqkjlf0J9q>cndxGCjx+sJLH>I!k*`{1`aLAemIz+4p!FTE=X(7b!4%r>M+tUhHAq?YS`(8$V}|Yjlg_K0>GKBP1<c?}JhZDCJhBhGy2?UbE|MZHgaC={dWWbS&8h;8_9NrM@VTLq&2)MDKcE)Gh`etbmPiuO(Myhz0TyAw1LjB2H6+h#==g5swg(ifU+0y`dZd`MUB%LhP2q?n{SovohVlEcN&UQ4w5EyteFnVb9s=nd>Id`TMA6*a^T3za2#tS@y;#*NysN!U(6()p;@^H>+h$3d~%=UmbHSB+v>!a3d!M;zpbeVbA74#%L9=xgF~!7|@j)m1HK_T5^twb`q}x9z>^75VWaS8jRQ;HefA2*_Ijdc(g?xp2)_=UP$V>#W~mTm#Tn>u#@X?u{dtVSkK^p&I9{R!$ieU;X<09Q-Y-jBeJk$k&fP3^15sp;<(D|tr$5_?y52*tYUjRV_Lpe5gs7|`<^?o={$VBwKPtLvGoiaj*?nzw!>DFY!5kBJTl6L2j^^GdLD*sZG$71=1{$rusro5MXkw(V}iI|Y4Vxa=>nlyitgV+*5+A4p_4b!EN6JLJTxY}UzfmTn{*7^G5B?gOPgmly@m(CBc&ndY?`oj$T|O?+{mRK_3!a=7LBh2sh?l=7@aw_esM|!kP7fsq8MzhAjRN~-IPu3wu<TVYkJk^OSK2doI*iRm1t@~#(G)t2fFaG3`V>$f?bSh$U=^9`mL?5JPv=?v}}Yt;RJVz*|(EbmB`{2WgGkQ#i5*EUfDxzu%&`|mW+`cm!6kNEyug=o*%Rod2sQu_<Q6WC=xQh%0Qsrq=sSChB?P5Vu*UiW6qtq7F)?&t2z;Vnf~)d`|8sZF)5{0YU?a8AV1r4RZjGMORFq49`oVtv2v+@^EA{gm7N|9K%ZFh8jf=b-PKrFZon#vt8s~1m`u@**!rcc(!pc>YYNRO;%@`5q!F@{dCM>Mk~==^j`D~xU{Q_-Z5$cX+Uuec_^38Mmz%BeROLu6&Y++e`P_}iQMZ9~xZ848+D)g*%@P)UVG`%J7XvPq5yDO6iDe`t4oxuw3`|DC6I)ud8lhP#G-@uLGn(-#HCvizdN&KukP=oGvX(_+3n*mqzUNeQ)wN~36J~<Kvv|}*LunD2VJB#-&&4h!Sx1r>bxGeP!0#XMohGVR2v7hU>8TGU)FK&zHp@_{jw+O`Wb1v6O@mPdD2!f95M{iheew9l&k}*)Hdn#|g%6Td*YVJsND6CuV#UfOt_(xb1|=qyUSgbtQq_>|EyAN<Hv`c5MnWjxDA?Y7CWz)|k;~6hv8`Ia$B7%@g(w+DWecCZ2{Ob5t+ZRFpGxnV-N>~7c+(@mjMYdkCj2Dd)lueB3;l;W5iR4*hwPZsIrW#5*Wdu|oVg$Iiq&pL!Vt66J<VL}*M)lgaM@4WrJeQc*!Bh5^kexPZ;K7X+-0PexeP7_e6<s#2jl=%nXdWfuO1Cl+TtA<!>PyVh9}wgMK7rL*as4J=O3l|d{qT^Hfwz3b7$hIf|+zR^S&L{aBzW5dOT#x@pCfyb<9O-{m_t|CX1?Q%_h+yf_BOHcY+^|Q_fECy+&^8hO*$uU9BOM18&((3!A7YOR+cDHefa>Bfi@$0S<Je$v8n^Q;1CYfp@hQQ??STDwRtOpr6*)z*d!)!Q+uC5o!Htc!m-tdg5yiZ#Je%CIO8uJ2Okk?uNY-<22{!V4n2ovXK37E;m<9CG6Npy`6!uC<kkQ%i>FSt)Q4d?z;Y{6UEj+zrmR`B@oBQ-65_)5SEGC5;;~B@M!fy+NGK+3NwWYW-mT~5274fmG+}6g2ILic&U>T=?nWAkR1oM`R2H@0&sYhg9Ndi`jG7)z}2yHMJ-&{q_g7=t0yVs8)<y1!DRA6Ls>M^R%$A)V}!~J!QRMQDc0<9+VUfLHAHE5!7LfWH=+`Ooh896;DT1sBn>0$bMwmme&p;P^RySv+q_T*H>=})vW1i{$)GVsoM%7)D|bpfmD9gJjjL53KActc7JfrPZlBvlyca6Ud4(#|>&_w@I0t&(qvvGe0{yjsnmG|^_%@yZR(#a~GLP;1&F(LZXY<4sahPZ6t+a*!nf(9;qnC3Im)1DDejgN0;g$$e?6OM&Tm&P=80BAYn{`m)Ow>pqZPG?7XnhU2Sf6iNbTRptEsTANg$mhm1`Ndu!*De1dPp}8*9vlQ8)yq|ixu?8H#I|Oj5JhGYXMGT#{)E>P&9k)vT=$U=RPj2;HJ>tmLNiTYi{T4cS&!m6X$YLc|ND{j?S?;b?zE_PX-n_usD4{9yc+gATyp`wRA*gawBI{bV;)Bj%iD3<jjV3)J-ZcWsA63h211}A#eX&s_v*;ho(8!#P(^jH6H0A(3PP`5Xhy36bzwDt}}-<?8Ay)O>26DEO^Z2WJyd*ELp-KHimi=ArH(fiCde|XyVlk3)E4ONNyq-X8e3>Y;C0RoL+VO!<(e=cpwxQ^Kb=IXHQtF1H!1U6gg?JVV1+>#CP&Cx^-Lu!N*G(bwSX~Qh=Sd=UA$iHcz%jL&3g|Y?3WXLwQeSRmFtq4f%@)yE!nyiinvPGR->1B~>Xea~uz@A2{2VXmao6mi*DG%+57^{rO8CIJir<LFXYoxq@1X=->t%r013TzsQZz8dibU$UxN*)1fv`v%z>jWLFGRVbF+m6hX8Meij`<JP>O-QcDTBNj0-ei8ttI{B~lh>ERU60G-`ZBNMK0Jyfbof!VJtN2SzP7#13vGe}?(g^|?r9hZJraJ0oOW{mBxY+a20sjIE~oO`^faw{pSh#RR@+G+&2O@+o@r?T9-`JfK=9H&Ovw611EW%vruLgZPCq`CiTcyvMjV{q@aE<H<>>M5pw{C$*6@%a;&>n7~kszcUY3BX?L){(_^({zVlTHXqD%R>-tj?wb1$%2m4(l`?k^mO_{o*7~way=qtgW*9c4B7FxY45hVE#4H4wLq96B;S~3YIUNXR(Kn&7A@TeW=I3#lAj&|LZ+#;+!tzbz0xNLhaFrZ`soU8f|D6huqMM9*j*4sb-yb@b__vJOuW%mS9fS>S66|4MSEtBkeG6PKWS}FwqZ)+Pa}rRqWRfv$S4N_6i9a-q)bJC+$ePWa$qoOrd2ibNLsY!jQj*@IpUV02J_^*7E}AL2Ggf~u;#MHWlt?Uaze6vNBuMFUKkp*9N6GY?8m{Y@T{0pXStI3KrnD`>jci{3#l&nkP?m&UFXUg)qt}J2%2wMHHnXBn5g!0Qfr6}Y0FR;u-h9O%;&4?UE|DnRO30b0={h59GQ59<}|3g96=MRb&2)wV%#LkIzwdLtssNqqV?nn=XNPT>8Ye$9zVd7(T|`fxuihUM#(kKJa_!H1&Bk>sgu3H9zn03kB$>Rn*a+)*TI-Y7){v2(A@%B3m`ZCqQX?+Sk$xcI2CjO1q4JnO1yQeQH+#@!{m*W#<AxCb|LB4I#{KL`nx;(;=n|ar;Vw$PFNE**O-;z0WpKmWiT^gztc`ZsAUzRM*{Kv54X<V$K{*8ZkeV@74`!fA(C%$HuBzTj{F&Y`T~Cbfn{g{q@+AoO^NA5*2mdg7hzNuucT$)q(5Iec|5bnRa<o%R2TEV6aw0AovF#ba|UCz{~kPh`4O0MvOp2ofCP??cZL1D%&#Ut2o8OK#4lCjj^*1x5mtzzW&);!IHjqRF#YZ6&jeH>kn*=AmKUfqFEn*|nE*crAtcaq!Q>^~G}>~?S|iUe1re#)HITWCyavat`exI}S-IBkTD(K<o4FE7bm=buuE5H?f(EDNs;lflzN0t2er6WHy|I%Pebe<92a^O=jCR1MrGTSQJMQ!%<Q;S(2m{Lhal#nx&H(rB(=g(cyR<&#a*Qm7Mj;ZCRK=&M_+~KLY{Nyp-9o9QiN$}yDNuPdN#2_1057&tA%T`J$@r7Sr#GKg$3_3~+P0{4h`_BUHg@V_3fr=<M4>Q6-&#1oUT&W*X+*o1ZRFi^C$rFV&MMR6Lb#{lN0F@kU0~Q7Huhez<3e~`epYo{2Ns)kOFpyFjb297e?)WlwS}pkx=xKbW_3#v9%bhGzef1yQWy$=u(-cQ`*rLa`wn3rxu6%xa1G^(x20^V_NpC*ZE8=jM@`6dZsWjpQEX!_W_D#k<2N|D45N)H-h6vzIba`xLLR7ar_}6|;}e8P7W#Y-Uiv}=acg3i8rX8;NzV0thL)2Dt9jjO44TfZNw;_1WZCFH?totB#C1S$UdWia_g_aW@+J&?n0G=#qY<;_+c}4lHi1Y46OOE^+DeaU-L@azi~17g#MhR`%Ay<Y`wiq3RV5#O`Ad}iY&9oAKIf~^MI_Nm%`S)bvPc-PpbY=8)we-4rV!`Yl{S)B6kq%4wP2F}wj!vOlO2-e2f4(mmmC*s7XIIjMC?YkZ%}EEui4<JizfsF;yhmKhlBvj;qr3GBSfQDEMAKtR-vSNzS=cB&vA2caF=>bqS}6^v}i3k_XA;NLwAF0G_6h2G?nTr0Kl|G3K4ZXJU#psSH`mF9;k(&B<GtirBeJ{BqrMA42Yu?VeM|as228uwI+!<CDs8t2~?$AY|6p-0N90Pdpnso(OAE58rJ7^I1E%!35lwdLo0tSTftg-ji<r^MbrYMno-4N*bh<+gf6A0OOTpieV_PtCVu5839ERFh>jNm4~IblyoCDvQ7Jh;mGik{tNHOkPJa&fe`J4HPi2P=7me}EzQ!Xwm7^X2Qf<+(RP&voJj9#m2mZ)C{;qq|Vr>)CtkV#a+tzP;2{M3sGSmgqHXEW{i7xNrZOqz3qeD;qI?_-4ah9z&WoaQuy@9N_;3giH<+5bblt2;I$|#5X9s>(v+o*z(gCM|}z89dUL^Z^Y`Q-Q+ZsMGUwx%j>VZ#ap3spc%8<hc!=j@(3d7&DK8;^I!A4Tj13^kRyAw7fBJ(B(#?q4|&wUFJ@wD$O^1ULAVXI|R^#G$WGrI^nUkZhbV>-Zz$;m!L`>7x#q)JH5zGKA4QuZXAb4PC!fOo4`Z#T*y4Fa+FMa$~S3YE=&l4zoljUoh9!a&c+)=$Y{#I@6mbr;$G(5DjasO!*&2#jrQC-*j$!Z84~jxAu3U7}DNLtF3r61@>F}%0nS6BSji?c1D$<sW2HCbY)gF#j-lsE*%aHK<<(=GFJwQzi`06A9H|e5f;CZeC2aW(x)|elz=EKtZ3e0XTvMPl)&7q;#vurI;j63YSDq_!TJ6NqkQtGp`K3mnM6Mt4MTUAgu#k^<xPUJ7&-pG&XNFno-m=IaoTgb^8IxzByq<JtA-bWGRj6PwHGB@U4(neio%(Zqx|fLTCqM>66~T^NuwGiPQWAfFNh0_(S&JPemU_(6i;?NXtFT+&S9KAnXn0&l1Guc+W^2IhcIc6_v}G$OW@8kTq7+7uMYe`lu|;=q;NC|n}|qV0*=+4jMcp$$4|upU+}V8Ss!!j5g$7+>*+)HLQwJIK(j9$aupz~n!iN=@?7ud6OlSChqfIZ@qnG=0dQDB4owl68;V4Dg8K^qgfz*|vOzN>5&&#BA-K-!<bj9l9wsHJHlDO}99*-(3~wpO%Loe7qECR;eybrp2@sG)O=tR}WjM=PU<|&YYV~Pv8AOlTYXqt99tm%m@cyZ0UFlm1R-SEQshrK3dWUueH{DGb*p$Vs>|<}YB6y>ahMXxdM(<HRtC3AF?c@15M#%*fuczh>;5$5Of$=GYZXFDOebPMW+8`xu?2a$01VD`6iV7jZ$7Kjw_D0~=CQ4Ak<k53|hpjh@F~DG4m<9XcEn^-|A+~6W&KK0rao92}uGBIlz1&lrdwIF46v<V#+w$53nt%vPW3;uKh;!}rJ8%gjV|l>96gPtQnl!?a7oB2gp(DWvUzXuwQRA~W06on4w6T(d>VqKDAq&6n)1TBuouP+tEtVWmb4BE0_XX=}afJ}DmO?i?U!<-?)C=|Cv)W4>@2T(^f!`EO-#b$?IhOqr;r`Fq#>;vo^H<&W^C#ue#7eCCokOk>DV^~$_!tU|k4*%KPF5+k<d^oD@P+;_VKsGx*hx4l(4m~P%x2?S^ujN=BESLr+ay2`s!-Ti#3Q88^aEFoTZmg+cO*uhs74ba@m{klfoK^2*%l!c^039B1UncBe<_*YB>JTCMlD9>V|?qO$ipBiA`|3ZIm)jg$UrQJ@S*qu(b{Z4oCz3kSJZR&s_CvklQ_3^EM_SazT;+0jo%8p&i>bC8J4^yHejzUV&_&zWqp6%pCEv;nn;{F+ZZ`q9Y}@(4ZNg#)fY2{2{zep5)kNZpD|lxN*>_+W%M5zp%#?Hc&Ey7-f!vtSJk6lIE<A-a;3X9FPpb_@6_t9F?|k_cn<yBg)t3#q9A`+V_{?%plE}WGelmE5@Vawo!|GW=JF>B5dc2eV;k3))T_R%1#ULQ!8fstYDM${b`T9zw@rIGnNj`2?=U|tQiK{TJ>-8rblu8`;m3WQmxIq7mljj%iU@PA{;d60Zvo~ZjNo{E3uxr&vGc=;uV-C;;cb(WNFp2=pSK|nKR~X{n3PUguV{)lCPS(OQXS-%v8R#tO)uv>8=D4a3Xm}dr<My!%)9f~UfT{0e#j^(5FEvZ9zl-G007hjB`}UH(k~qS*K2NY5ldnS(y&rw<<4;Ey;HODiG+npzAg^j>nWb*Pbcyq5TQL&v5lNz9(`w+K8kAdA5DT2yfa4-2i~}XYw>!2@D=RKct26){<asWYSN;cnTavCr|w8hgN@~Vp%ypw+6H$#_&al6aCBklI!WYNpv2~pp1g-h7LTTge4C`>?QI5Wq%(d*bcA}qGu7F=+SYHhUI7kiQiiipuN0HJ&@dE~?-SKS;zDi^w%VW)4qpJ20=|Y#hi+|&%222%KDo~nFmX_3RCltcKoUxS{AZpbJyS+E@z=!YwueqP*pGjqemvxAf!gq&6^{`Q84P&T&NNkBIAd%%6=KXGKMvf}s+_|F3+z)oful}B-jyH0|H&jdsyk?3Mp6wB!rPqPGDTkNO7*<(&j>r82j2}G=wOgn>MDdrecrjkE~G$f4+?RMmw2}BZ<GpGGAngds%<a+&9Fnqx1?wVasf?8aRM}B4!6m5?3xoJBEOYn2e>_d?{)B1V40Le3clO_eN5gL!UcHsc{kSP|6rHzJiePB8xG(%di&z14`ud%!5*m?AKWuMj0f5fZSw)u0Mmj~f)Ul2>H1L{0g~sORpd<{e5rl~63IZnrrK*#hyGzV-NCmheBY-cYO?No9(JdPo_<~%+5z*-cBv))yMZdurHG=>sDk}=H82|ZoyXHK<f*LU?mz?)eYBH3Wn`5;aW4YYL;|l>c~@7Q5w5?;y`+Y&xzPGFLn`i0S$L30MvzEA=gwwx3WYIc;i;-GiF|c{;b}D!ln4+v_ElHFgAMK@4MUn1vCFcO#`CUqQd0k=Nna@rGoK|&wQ^WbI%o4i^vHpYq&SD8P7kV^9gt@p0;{|Z9=BHM;(-&wou6RZOGXut4johcr;bNBQDLVY#=2%);E?Gl5X^P)p+N$c(QtdR$bv`7u{ET(>EKwBL^gzp&*F~9?4nf)h_!zyCr5jrrR~5yaV>aPVkT0)RxPbFYuJP<RNs#)f0@E}$m~7`G~Vs(2zZkb1n>a)V3jU3M`oia_ko0D5XTLqc(0P<qmXLLHyVYSS7Un_l_aX28##pO<+JRb+D&1{8^s_5b37&KK15Pr!2wLf3H%e+Sdfi-N+P+Lxi7f+JLHhZtT&TIOh0#YzUb$>gC>hN_GHBKbUCM&(7Du8WUfj<C0{sA^mAD{*Gi>PJsw!S=mJ>?&Szk!I!)j}bjU#Lkn&rtpQj*NbizI}=zC_s>`t&;2D#x0WfuwI%<xF14P4t9<HAMJnLp%tRcgrmZbnK^R>LF=$TrF7pK(ftjVXb+(#t_vZ3I|(K4j3Ls=c=ErqLOWL#{88uX^f9RX7WTT&L*wKg^0#GSvVxqahUl@hc<M@+IA<_9mwWkIaloPTl+4p+Ur5FpOFFynh)bn|R8w4y4gLkTejrpT++{CAm@n^c&phDIfNVox6)umd8~y)VJSHbwk9Oo_!d2r&%0Oc)P0zn$!s+EPH+)o_^wvck4QnE9|<#T&F^t%zA%dPUEQ5?O`5)s$(Enm5jSmBcvrtTDm8P;Eh%pG!sS1uYk>55t7nC+;mrEGDn6iw|K+V0y{YddUEK7lfP$ez5prvQHiF@fazxdis0avubH_Z5{xa`m5B_fgji02aV7zK3TBc^l8w1}8|wGSpqR5>9TDtI_v~JRG@Z5y75W{;Z^wmk%S~<rL>3aEhQU~(Z_@IRno>RXMgNfh+NcN82~Tuu$T99x4-APLZbe!s@EP&gc?9888s{e!0XS&>iJGJlKHQEL36TkQ!U;pb*>2fo6v8}QJ)tVwuv`UmTKtX;QJW4qrZx^)4nbhB8G{LDe^<PiV?fcfJ54Z&Nw~4Jw?&)HDc)yj@!J>P=DnnxJnPj=YfzA%2Gz~ue!9ae%t20<8G6llGL|IEb)Y{rflh}8nJyY%r9yzUO~aD?JT~7)Hq1s)ZJOYr=`%?lF*x(k)uY`H$~E}>n=Tmcg$xz`hgmgcO-aA0YORz&NvSk2wqpL!Cb#qh@J5g-dV?92aX@Ouk&Ys-Gdo39`x7k6ZNTk^FlQ$(SamEb1xUuxUKkSJze|RJriqqvl9KrU-siOV4ffJPSf|SCkOTHeD(0=*7IRc(T@uRFxLrU`bItFbX*%Fb{{rl{!-iRN`(Rrh;O+B`D<pYyv?_-HO`+AkDHRB0U$?QP53T?7hjsy+p7>=zZ=+4XA$QqgA)xt$Y?@1sn0g2bJMcOT=~WpnW(#G%BT#l7ddk-fg8BP!*#fHs#=-zFH3eRcq0ukB<TpD#PIV*y425n3h{2SBrnZS<$1?D%qGb2&SieKLo$ebiHB|2w&hKWUef08z&rX^ohx4GlcbUcnG<l*)wKMV4PpHur=xr=%Pi9E)lo<@f9c+PLs9sGmy!vI%zCaB26c&hf=T$-m3>Gxy1WJf5XDnd>iN$Btd5$St>cv%8q1OBk0Qb26JxQyfhiY_ZJE9$DCh>O2(S6?s6|MTUZ2-tw{*v53TTugAc^hk*=5DHz@9e^GM6WkbPbYARqds&Rf93*NI9e{LWlns*F+(6c_(a=$fcuZ(oD6|f-{xQsB)dYNZ-eV56X1cry~SBXqJkG+85jG<`%zqet>sq?Tx0~I)OgJT<Jo_V<kPm2t3ee+DA7!!`V9mnTXSM4)#7UnfVU<{CsG5%8COM&u_lE5#Fj5m(WFiWS>^Ik%Z{wV(g1w1Bvo4oHoXzw!`&J=gGC~CpW%sLE*1nMuV-HkPcZSs5-<l4*sqV0eH2>;$1j@t-)T9e_Pk*;*QJ|ZBJFT{vNjyl$d78vqP;me4-q7i#q86{nkg*MXf2sKcYrnd#}Y7uo}y?U$sTIJV64*pT*I9L)Eus#5_=S`8BcQ5R1P={_FzeT99w-rxj8()M(l3{P;R9+Eh3!vs{7TmFbb)kt5l6!Lc>u#Lf_VkZ5NrLiK4X=he-<(i))qz0aMr@aC))>U&fk^i~bR>P6e(ff?##dp9@3LOfDXCYlVAMKoDESGbw1xUQ2=&?F8h#e!!#(2;7LV-aT0>|3fGX@_CQNQWQ=DeHlc|-_q=DIvqiYrkc@YcFi*)#fb8hSqNc6QQEZugNUGKbC7VpKlF%@R{!{Yzrvg7)o7``;)=-}`KvObs(}bgX`DUWKLI!WP71AvMPUPN&=|7X?^NINk<^N{e<3sQTmWjU!IELAVx+y6xy9=L5L4RxH<#SwSkdva7?F=$x2M<InvMDx%SA8spNFj)^LqQxCZ#^{C6Gl@!2wPK&uMwuk8Fp4INh0`SkKZQ2w2Z?q-H`dJo8#v<D1Ao8ijAwz{KsotuHwCL&Ork2Ps5$sJo}Wh)QTeH9Cp8;$3br!}21eCy}<8l1X7C<~JPvN$)!pHZBN|AKbc5T)vuN6h8aF8Ek8fS)vZ2=e4PN<LD7#r||yOVke3VlgNw)S7#pt-D818``AExjMCLL4ck3|f|)5}8Y*>VFUu~@lLXN-C+H~-d@sW<T=<AEVAzpp0te$`86JLfa6FcyqONvAO~c@L)OiS4h|Tssu5n8~>xTET%@ev0Rjf#_oTCv;#-vjBKq>%9L9S~p9I0x8%#y>7n8eM1_^k;HQvLo{2rJ%*6d#7!f0BMIkWWtwMolEUGls>f+@1624WHl=*Re0ec|4!utsv$Nr;GBfWut58XWVuhAmKq=)GN3f&Zyrm?7%c=6^bxJ;?YY~H^74~U@mc-QT#l>zj!QbDbNDfM~QKyks#OhcFn3t-oGClo(R4Z3bD}kapc%*q#8jh5;I-@By__yhw;!d5bP3iLaGEU9XjIWbd<28aSlt26Lb&gD76|9zIQ%U8v-A*#nh=i3lWf`)q&1B_c>vm`sA(tJ42xz=2{{a3G%d-X@js+MgyX}F@oyasUYf)eUwV;!k|odl9!s8FRnlMQDZoHnF(5*4~8^;i>qjL(<}dDG;72(EYgiMt#5iZl0=ab0hcipBiI|t@cjYWp$Aqm={r}n#kA??T+Vt_#$f9IGhu`ggFPK{^V*ys_3&cd6e2PRF><N=+vGXXr(d0k+cCv(t?v;uGBuO2rSOWc`ApxmFsL2NXkvUfc2IR8C6>g?W34(`Z4Xr$z=TqVC|3n?3Y=^nxH!TR0kP1;ka4P}@CC~a+YqLby)FhI@-V+;xm6v*_STi=noxgb9=-&VLy8WO-s?!H>PvJVd)%~pj-^dEbc&*>+9tgR{Kyh|3aV&gb&Z?jUNF2glnJ(U$|C;<m-B5H7tpkD+=@KDVvTT_4Rb8Uo|*x+EYB;X^X+L(){4`u_zXSxdx!H|g!cpl*!y5y)rY_C0KuJ0V0OfTrA9ElNfLhZNG{>q=$)g{p*lUnacY5MgR(jDXr#ipLsQWOJ?c5cEW_UEsuid{Nzafm^Q^@UP2QyxmrLs|)e__zjaScV1fnJ$!L3R`0PonWNXn)u_4mU~1ug3EAq01W<dGaDF=L2!vcVX*C80iRg4^s&QTsd+XBYOPqJg4k$(uu%03KohjJ%y&tc<)<FbSt^n{$dPBfiqvN0G$?c3cy-IQ<w<7Z9PNqo?ABN}obPq%unRRM}cLkN2Rj+ot6HredxG5k7TtZhY6}KI9|Ov*f4P?6{Q%E>`h7A6oM|;I`jvaCjD4a%;~00gXyxA%Mjas}-owD0R2c#ZKQ{vY&?cK-*gyzmE*fP0jWeyZhLOqL?omE-kR{qL#MJEu_L2z}!3B?}#EH%#+!~LWT234iM7NdWReB{R+_mY0l2ys%emHHeq7TkA9c}5el*j<hz80scfl{05g(xo$J0Py})dMxT7CGrM*TrcnuIArXZ=qcTyfYKn>YRKM{tv0^J2bS7c+@Tqv=t{-Bu}2{&mf^J6iNM$DS?ntxNw>Tm3l!Z0^+C(w<1i37N~&)KL0cwM`SL;AE6fne)yu7ZSH&=5C>?}H4x*)0Z=JSn_F^&P9Hq0U>O6-$Y|H%*4#`<G&a6xVJAC#sP*cKEI7Z@W>tGe81Cjx-4}R?z-A_vtMIPoR5lta8w-mTcRMaMCe*@5*$Z8&>Qsb%)Ym<P#np<&TcmwVg{@8#HpGXR_;8W|}wr>f*EsYt%0OOJ993od{d}viW)7I!8xGVXZeC^m5Z3OO&K^g@WpMY6j~g5R)YQGK>kr=UqT?`fVx$945`C(4EeRL8i<7c<Rr0*yn;)G+J2@E_pxeMyFLKR2)}h?4qd);o7_^yd?nB4JORt^aSUjFu_4b_|m!I(}<+JDV$E9WzYEB>y+<DFgh7CIIv|pk00rMKeT0n@7JLvbSFZs4egDH^n^%l(E`Y`ki`PPe?0-Ho}rv^zKjvNWIhX%b)5gW7RWFLpl~(%8Gt!LYjP>&H>7%f6xKTDiwi7_5&E%8BCI@P8-{a2WCT7q;l?yEl#KB|u=fJ^uzr*%_7{Pg{3?KXSsaQ4AIKOUWwjouChgMtctwg=z@<i@Yy>eQ#aX6K__uKS8<Hjm(Pg^~A}7&s7Rxp}!tZ-x(~AXCn||tF03&x@-U8pO^8_6*!Cymd2y|Pi6LM)}HT*0`8{S73HI(O^@TM#T(IO9TQ?sZ^T?gaxMckGS{xH#rFbv|7$i3Heu%Jd=3K}Q(m-1rQwnYtiz%8audF2Q)4#|qpC}f@@W#@(HE)+5c2x?_u4Ojesm6hzRC5~(4F+FQDB)<F=Z?dH!`$5y}S2Pm}as-MyLMyi0`Vk7CC9Qi>14s&}5>Y$VUj)*1MvA?$X4mBuP^9HTQkV=5rcs&#A1q?17iaoD1cWJM7J}AQoq-Or5s^IAJR^iYFjqfqrfeZXG*0bEyz-j3e3aZs){!WYO7&T@cuP_a%kbfMgvz)<+5)pqe?xvWd>D{~^IidTKOMqd_*~LqUVxV&7b(7c$oXJioz$c!HUy8;34x}Wl@>ytg78-g9yqVnXyD(JN;$dJZ&9--Q@1GN$g1+{O5M6fx^)C<_c|n|5vS^4qydf|@Yhiyp*gw1aXMq{8>gSnJPQqg7_($a%I^O<8Qw0|_=N$|S>%xjDNtH5ngOGBDb(#1rbTFG1HP~JCP^;%uS)pI&vL-QVwMUng=DLvSz_llx$^$|MlZ473}u%9%^^xy`Te*ucA-!={GD@CeQh!BQaplNmQ3<0fv{2GT-HOU82wO;BkfXjNhrvv3WD<dJzP*C6qD=2Rw#Df;3Xn$P=c#Dq9o4Q=9NnzAyYH+a_g}AKM-Q+zn$&a|GZ(Ait7lc99!Cx;+{Becj>t24UxgAIh$w0xd*0i>A_`FIZ>D67Sqge51Mu}tZW91O|We;EE-QbqHx29SkezC#jV%CO2P?K@#FF&9FjuhmD*}3L<cKmU5YLqWSU^Ufe<{{ed&+{&?iToyRKX_P&Tg`fDyZ%JKTj0+!gt@bQH^H((L*+1NwsJGi~j_2?Z@{_j%(~gbf?aDFDu=vzc-4Hi7T0*U5YIjg^0TuF_~we{j%^bq~<1>OsZRQSr)2IJSibbxLcN;ygJVJ&IK{sSZx;O0kUJvH2#_2=X9_LAbAqkcd2gp&H<QyxrV5_yZZR7k%*x-%tTpH31-y<2dEFwOv($f&?UkgM~S_dobV~?s4`bO7pc}v%<vBEuTL#=v6;*at233ea00oGd!R!7ESFgg_j1a*_Q+9bfpS250523^trProw~o8f}qM6!mG%ojjN6PmCc+Rp{u6m&=^G^Y#_t0y(!yZ-wjLeSvM}M5Ot?zJfFp0NACge&0kEZt7D=0aGD)8{N}kvA`6xFs3T&iWJts^0b@s>>0`_%08`B;SHs=gzMauMx_2)bb&5iEPALD?2+&9WRoV)M7~j1LQ%PSA4v&aPlOUm?6QL8~;ou38)?hWoh0B?{v2jjAeLZaS1`&OPETovxkkOoxMyFxZPkV0Artncv!F?>tfdWg!&~R`eMo8og;|mu~7cMaD*R{%79}}zMP+Jh13}qS)`P_Y&r7N`%S6W4B+@_Nz`Hdl+(HX3=D(ymno4oO6ZPsP(uW(ykDKAZE@{|SI5~>9pnQ%1BR9guYGrq)J?Jx(Eohzr@6eqiQE2ttx9RWnpJRsmoMK{;NS0^I$^hJ5Kt-Pf^FZczAJ+nv%0=cEQ*cf9o6@qJxUo7DZXo;L9B}D07i7Tffgk_bbJig<fES#GYj2fA&)8O_2kpPRovARw$1k7L2K?aZOlFJ5xT$Ir&EWs$qKuC>sX#h`$!NN-p0Yl8T*;T}T{x&5u{US*kJKLs6XSwUjgF=v$_O~3V`nU@SqK6Us7MXyO<zX4^H3Z89(1FZMxx$zjTHSo_iXlCctw{BiLSUEg>Ky8j<;CjXx2KuQaw}v`0_`4Be7J9m-$zGLb(TW!(He+|bLG{z3k{cl=+B=q95o4sh^C5EDpp9qh7`33TFG1*I9W%1BrGV7+6(ChFd*YY>JV@2Pu6zZE3cT#1nk98uh<X25IJ}oFH_33nk|DzG4z@xenOx?RT~g4?zZ;^rZGLAR*+1!)koipz88%hxgjzhVtMd1;mx|-W2as<!_&5F01a$6-b=jxweZ=@<P`=NNZIzIMIR-F7+Yf}Z=<h0h^!+z?^hkZqua99%<QoAnVCrUNG*KY80N+ffk8N{YY(xS+kpETq9E>$B>r?v{EP4d$uL(@7&q(noNXvdkr<Bo!Zcf~Nbw=9=?KHsh?{v(wAF_)`eta{?v=UqbLhT&$o@xFdgLLd@0uec@UzoGzB~|xdz$k^jYC_)VLbHFX`xWDDyu}GW6(HmJd(>tf!sBm)IGWo(OW^Z=RV7dxCqpsj+cIFEI|dNhl(Bc0iDlz)A0E|PMVjK3jUm-y2FohP8IfAOxfeCedefbz4=WE%+<zix%LI1CVDZI8nTXK93tM<(wH?1E>e*eoV0JEo&qsDXkou;etSmLBGdyqMNq3wyvc<w$b4=`l#)PELA0A!lNI{wvsi34nfy{0pC2)H3dz*5{Q;TTopoL=mj@GsfwH^Y#xtwoJV#2{_PinnwVh6;7}H8>cuXM6G=!w>FS}ROI82icw^KbEMZwNxqf+hEjbz|Q0b~kc{&`Zn1}LQf$=!{`*L}n!wd`+`u0QHSklsvze8Oz9iZaGoE(Tj;dZEHoLML`LQ4DG+JH!;BiT`LF#HSPovkx7W<06lPaBMzW`@P0jUJcQn3twxU*hU5aD6ks3YJ7XX<SojiFie16oNUW4CT~xIQSA0JI94rkJnZYX6iu=5DFu!;eTfM+T-Y6;L3wGD$mD%20YOR}Pb9TM`lAtYM;tF1!z(eZ+m0+aQYj`YUKmlRnHyyH!G+nRnRM7nc&Usb!M54*=YpjmY$NkZ;nPvo9H3McyrlquRe|pD^$h%VL=nOe$CAxa>!hQyEQ1>@`ihy=qX9&?I7&9qCNO$RoK;0dlTGSuV)=N|;e8q;#W!NqW&yn402<r)7#?6t3JN)}ZXKBD`1rz&`VE3~?}~^>#8{PG!!UpWmjQ(VfdLl7X2OF>1t_p+C?bNbf(H?M5E+jzvZ7K9R6S7ie8Nod!>&|97HyCTp+q+hV+aKeSgls~-l1NjTV$%w6k-=XmL@L29F1gH@j(WH1O}i1zl$8;EVz@Y8N9yeKa@!=B6Twf;iGyDmKgK1lAObfUPk$eFeMNGf#M>Fz=Pc!z>Sd|kK#LoS4m}-W`-UvN*Ke#wl4BWC!!D!96^J+78>mR5z2%k4F6l2!C2^vH*=c(OcA2w*u96;DiDk(j0j^gzl7!Fyh`PX_Ob=)oJK4Q=G2iM$c9)x$l?|h7i|e4!8;w$00yWgUC$1E;6v6f-E+zkU1#Q8zdn~%=&1eheWufq2NN{LIbZ>ig&}hB#6f6p2eRxEVV^6Euinbs*@TO9!iYOOniZ(oIHLtCF!}=&3`L~3&fjc4!xM2fCc+hD4w=xfj7*6{YM}!PmqRnWZR8<%!lnz!jHrVO2(V#1u7SV+y-fX)9Vi1LP~l||!BH4~?`5W80Wjw8M0of(WMGm`a1a22mM|(ZQ1gUw4oG8>7KYL3LINLB$Mf?YPg-%%rX_5SIX$cqB4>cpT8z0IotYZ8MjE0*NO#a1GePBnk1(zy^eoM@Q@xPX5#v}yI6^l}HW9=z&`7AzPncT{a0;A}fAJ)Urq^%rCFMLw=V}u1kaN`9#cW(_;)L|H{yae(a>UdfcF~B+#{(HqDeU%(9`W%<W9cXjbumK#0sP48WUnfViXpMKy~quLBBp2IE@aC}8LQUb+e<bHi~;8kijWw^CSG6?L=8(Qap?RIPmxq#wo)o4<{_8XuZ?M%lpa}nYWNWc65N6s_62qzcvwM4#Hx94CPr@yw!7<g;=lD7iNo}XCqxLrAO;67K*0Wv500=mSS^(=l~0(9W+X<3GJ_+mS-$B=pfq^(INgjckBl^7XkLt3UgH_mfYf6Mt0ju?i0(PCfhKGijWyGCfs8pFrrJ70@Gb5_fdpukrF5_##+A?h#<~M1G{&kIJR^$sVPPbaku<c=04w6~8R^WaZG&?vgg-aq_B{zrI$?HSMnoo7Bjt=t$dPJ1!46tL1A;@|^N5joNFwfMdt@Y<P)dY2(<q;54-j{v_i{vB?ucw2D@?jkBq%9jR@p&e!pa+s!a#2rGgdc(1^w;xoe1Z3DC}|UbnLHMt)IEYb}bzAI>E+_kkPJ40$ph(C@ArdSkB5lkzjR~PekfY$5g=#B9ef6KcY7t<9eKgaIYl<VdHB<Uo84iHUAle^7%M;#EeilMgD0Wa2Y<Z1@XrG3TbQ-5w0z>7br6_tcXu7($J}xhIBZ(9<z5U4gNp~J;)$D2RH(eN<+t;n8WIO`&;&f#CEwU%KY!<NI&!3`>nx+ph$shMnoMr@`k^TxJIKpsupY)=*u=S$NP*g@rY2tkA+}&l?g-8T772T>{3g3M398%^(Q_K9k~b_$h4loX&i1~;wGpQDxc`KV1<e>#up-Hbt07C%@*>e-!1-3Jtz;8|FV5RO~sK3(juzJ-oQEH<2!*4kwODPZtU3Ag3MTqTMW*OZGz&Y@sN(L45QOl51}au(GXmRAYvT}>T5idQ&A<PR=BVu%1@jR+9PO7R)=^HiDEY14{Ag;aTI%D7R@W)HD{<@&*cTZm!>8nQ_&Heu_cu!Bq;U}RO=$ne=Z|2zSs`Vw9P~Eho-PgE<*iAlD)<xe7dHp$X|qc5IB4hf}F_bRjj@xOdU9CMpc+{7R)rFBb8k4PUhdX4AkgQ;~1!x2R4kukk&`dHNh-QRe5&VgLE{{dTu275xIPbYe*8b3noSnO{!_hQPg;aLt+y$4%QszJdOxK$=FvO91cHKQB1%P7#fpqnFTp}nw;oSzH%z)*~pm%E~+)u_hOFk8H;3@KUEAbs(UNJQdh1SkZ3AgP%jb|4r>s(7o*0dSL@I2t72a<R>ztU#>j-nFjx+#Bh^X^PC=pv;Q`hWw9lh{f;fya&T1iIv13W`-{gMA1Q%hZk#x=a${{d97qf7{mI8PTv(5pEfvA-1jO^<X0K?P)2o#0NVQd^IatQ#$9u$Fylph+%#*r~7ECtD7EQT=<(itKF000930aOin1flK6;z@9Pfv|Amd8!0VI)*?7BdiWcbLv|)(RMX=f;YS2$GmZ*z>030R6NsUfrQ7%0h7cYOBA{?<O8q{4}9D(NzU?FRm78%r?L17Za|~t{VXgodCq>xf(t6QzKSm>c)dY1zb3F|Ai3qqxm5mrxw){xM8cKb)<oLs#!!pK*i6M#l(!XnLgdpCeH0B>rfnI<?(0WxdTkKu5!=~#2~F~gJ23Dxq{7c6#|psrjg+ji6XlmSj7?8T-wSy$3dZj^32Jy@PK)e5Y9Z;nWiEn>FQ*B*Hw2_n%{B7}ss$ed>WOz&8+mN5Aw`D?!?_$P1nSka`2z=_o#w#<r3n&n7~rfRg1*Og1sqK_OYwWV%TZXwO)6+EBz~Yt9TTtu7h3*?i%M|JKf8ZmEk31N#?~?HF^3AH13j4*1cr80HVQcZ=3o?(hODKVYc;QMy34VjUeZH+G^z!@#jsk=J%_F5AOIWQktW0YYn0iOVi@3z;{0~nWV^|$gcucsqA&V+Yt(PAq(JmkiL<I2Vssw$QV<_N?S%8P`49E^a9>p5PLqSHd_4_7Q>mwd{#QF#de+eRst!by|1A9-t|aVqQ84Pv%enn~RTc69EeeLK`WMPo=(hzU=v?0Su$+BM3n$3FbYIo;KNTqr^LWn_v=vRkP+Lmu5)pYKfM~NK%-r7ak{yHfWz(N_Rb9|jFbb|cr3vRLeGOcB_o2EJ=pqgJ(Db86H;wbTYPz({0&wB~+%q9BPuOE2PP!g-4{s~^@#>YNM>g;NIhPE>vi6o1FuQpVw+&rAtZncHYh647>iPy#y`M!DSAqorvObxrT&Lb!uMPhbI2AyELhcc(_CJdP9vMv?r;39-h&?FXL&G(r>p&tbA1#wsF5bpkIU=L2Mt@}?h*KH|VB-s`dN9xr75t+#wDcQ5Zn?*Q+;cU+dU}j+D~Weo4@uWUy{*0xkBm}?AF(#NE<LNWdrmMNDj;D^>jaxWLF81cT-SfIH}j|SM6(m`KMFingT+Cru1cuAPLya#RkK^^P7UzTT*^Utn-`Sf3<nsAsU(urzfM*+UwJsXbx~o^f%{M?1@q?0$@3X)ZMgy$?#={1H639cQKXze%jp+=T=l8uKV0aVP3;MK%C(<-mO8T$cxEV0!NaQti3q;=nE~iP+W_s2L8cHuGVRy!bF4TcfK%UJ2ukr~0T(YH$${glcH<vHE^lB2jui=;luPk#vA&i-S;!CP0?*^uq1y`+XqdO-iI6bD<<hXroHtjAps}PBYG2Fn9o>R?>|SEx<6{!^TV6#AJ?e_xH0{^R=WWiTd@(+>2TukQVKt)Ys8_R69)K%DNJJ2u6Sco6#=0(0A&6mE3JAl?Gq;UeL2}J}FjT|@b43SJ&a_#K!*BavI?&1YHQ<^WEw{m0&j*Y7^ums#jr{4H)iNGH;O;BXb>~TR_z8AS)%ZWQh*D!_+}gX*L1yEaxpzKC0Cdjfez6&!y%X-io(xwc+x;XrnDNY>{N$hVIzOYDIu<#ihIdTsB03OtQI(sl^ZdzAmW+@~4VzcYAQMxb8VpB}C!Kog#WXE2a{Owe$2=^Ee6`~|qBi>asyw4_oIR(!T~0rQrG|5Cz{eFK0UldN7rw~A>c{!T$~L$x*NFN-J*oe3S2&(|I5e%Q{8AX1C2DEoN#HgH0ax4FE0$3x1nakyl0lbtlys237;>X))osI3)evk*6Ka<UoSBaka$r-svqa5E7fY=7#0}y`R~seh4&+C*6}fagKVVujCa#ss5??uZozIEmB0(k-`b}Xw)nYb&{|KR`W<IhHP1Y|o+fcyNz6z1>5j%1rm&VY%enHteRrO*FV%{qPbU0@SO^B5>dOD^~oa!CgfQo;yoIuDn_GJJJFCKjHdV($SJO5!K@KfHoRnbCYy9qU2StiQ|HR^IkO3<8;qy_Km3&->?R%i*g!5E2?sepJ86bei<6u@u}1{Qu+g8%tJEtZPO4x*C^3Q{D}4MT7|f>%;81))!eAShvavyr$la8jR@&vXP_7spbQZd%zFAlV?wR_X)EV(ByN+sC@_KcqI2OLFISCxM{;`q6cRX1qa1qY^Q57o*jZBxR5+cMp<Ti0&XTZl){>lngWd1tN1O*71kvr=BoS{rDq}j;8h*wja#_aZ*@FiNQ)So&;8t%2(<O(?HNwPv@89v2v>AI*}=FN*EFpA%+VooGICfV2F$lU~hs5xAA>JC`trJu`)-HM>w^w2>~K!5PvBZoPu(WfpCJ&HVck`FCoCdYhs8e41NK)q1aj^ml0^+f3VyJM2fMGd?;Nd;Al8~|Lm@^K=4=POPR1$e-Hsv;VY1B420V<_T!~o4H;nJrKU!Ub2b>9XiA(Cw8Jr>110tmbtI(60Ez@313lXz5>@HYv*9+W48}g=V+;~jdZI|6*;TeZU?|hE=DkD3f1T*Y;pnhTM>XOTjog$7mYpHk(}-ta0Ma)-fz-h?gSw=LLO@=ZFoIm*rWT(_PkE3{)0}fAtGnMGgeuWzH{%$66^R9s<h!JUsq^?^9R)|2KUO!EiGkR{w>WZ_{bIRV^ceJUHP#3M@d8WzLxl+VNHc8MBiO(K^%HlgbcEWid7Q3f74!i&4M~2N{^<KEXi7eW{W)XdI$>vjo!ASr7k--n71j0$FchXXTF8d-<$5!E5E_!-@2)ZxUEVP*pP@j&x!?wp76cFsn{-cu!42Y0<+>|)1DE4)$Kf9_@L8pBuh=PcxdPl8T^j_)AOM85PCdGQ+oTo$ZPqzB>=7=2Zh>@(<qrRiWZ*nH$OzR@6e)3*YM=qP_<kECwPf1pvOixrn}?Ns=SYJ8vl4NxLq}ig+MGdp?>gI`PfPR#&FA7H6a>~Bs16GTtH~k3Wf!~118B;)G=q;blq3$x8XgAHmzFrc_mw_Q!X5oh5#A&2$5}=pUiE(?=22)~M09b|pi8JB(YUA2cmsvp%5X8U+|clR$%=oAD=qDUQ6dNhDcea0<f`3G!ccjrP|*B8AW6V`!DhV=5V3Q5yJ8lzU6BUML=*#$&$jFy%fh|F&DlC@UN;C;_=cbX--?jHg1m%2GzSQG<z;Bcl`@!Q0Ybz7+Wy%pmjM5%E^h$Fn;<Sw@Fdgv1VC<ZGm5;V3H|W{Cic@XK7W??(M<wie1B#Eou)5Wt%WHq6O#Q@@=8h3bwYw$R3ZQ?`Bw~=IZlvSvY0lJ4fs-EqLtL_Yb?b!{Kg5T1IQugg7V9NqmFZz6m&HZ`Zyur^{9zUGl&ad$nIbNJ8qnd4e4};>z`&VKkboN77)3=J~qwH$$X2kHaLfC=-n#>)brWboD36o`${^?dI0~$=p61y12Ro2u>cO_<PEcXp5c@h5LVhmKoG+}yG$&1qu?lrT#NktNC83oAxgLc>x4@tHFS_?QG?1M4K>iO#(XJJn7E;uX45`PO#UmM?DYmq0*}!K@E#7=T%dLtk$;GSDeZYVKf}wzpJFV8hXXyOu&~>j!|_Z@Jap+D920)L#E57Jdm$^CPmg3(l%X=wO3iX5t=;MaPa(R^$0seT5sqo0`|EHjYq|J&`w#B@(biV=nR{@#C={c_(YIJ8f}Ef|E9ixN(w?&A88kLs|1kqvsVDUJ^3LXu<DJ=K3wyJT^BSnjepTg%nykUTk+RY7&P}QkfM}W5{I)7V6Hu8ML$~~TYTT?!Dqn|ipJD4|>JqwjM-Hs?OQ7T@#G81$7judSdP4j%8_lj`@+WztK{6Q)*Lv7XCr8akGp;jTo0uXbujM<*MnnueCb~^-Lyz(tYtMArg6&2jV>Zf`1P_1S-LZN(2Yh0E>gs7>^JGK0NCc{hs^LWOO1a>sLqXA)IKBGz#7t<csHiRlpCxu8OB>K5@aK);DOnmtC9{#wwuE+oUgiB(aVR{~RlrDTEF89>tKuD$!gjuNfY<(=Vm#J(D?#HGUicMU7C`(04OJ6>RRX{rPl4_%Tr$DB)@eP-bKS`xImE({LiWj4k#Il#cqq$oj+U5&R9ss}ne5&lDVSurz39QdTxfUynt?K{Jr5*5e;rAV5*P=zGCCf_2?ZTMjCSZ6+!DwhCR!^vB_8|ZItq$S;W<B|xgM`zTEEp`L(|Umf@vNiwZE8TRm@2dvKk~*dX+nceS8n!?HpxI7B%!`OD^lEMS0<=!&IlH;1eB&pmuU?86l*|%NXD;rOk~uPiDfg`wj20yU#tyX1F)RQ4lyHCMXEdZ%3f`Z`Ks<#QHqEkWeDG>YX=7h_z>-H)Fz=jt!-MAn>ZAwZIc$L*=J+Keu3{0iM{ckWWK_#Nz+`QwD;;?)9$y+hw2-(~Wz#%Kmgec4SG)R35R>U4G)VQk``IAMv`A4knzEq@gh)#P*D;^^HuUS$;;yVgPvb7^K7Ze83N}bv}Sf=8{$cxF-tqquSeO<U{(mT)nw(N{)PXLl<9BaJAA<Ty|mwYwp{1z_o=W<nce-?&$s>2u%Y1!B`7$7tQBXJoPGdK(14{O@><*>y<Y@m0EbM(&m_t{I6*ux>T}=bA<e$uO9GQ6%?KkRUJx)8fhK_?Ef0pFqYsm?ny(>hzKA@ATd-!r7sO|_oPl~g*}v65c}JqG=sbcO@mnL<{Ipc23Bz;goy*XOLJ~6RF&mNXoJg(_#+p$voafKu>$6J-uWS>Z<)c{cePZQO1=zUKFc<fkNDyW5Xs5BeeuqzyPFczIUv9Af=vRO*E0|d6*H4&7nY87q>{x0v_!bzWlY6O=<?SLYe>g2#pd7>3U@)J1e;?VW{e*_74g(A|2X>Mm0EfHntE}YvX8CPf;RZMd5Ljmqj}Ad_^#ILsuH;iBXpyH_0q_pkGyd;oyd#bu4Ku4?ynvUlSSq__vPXk^OsBx>^U8|M&2?A;^HBkaoJgbd!S~H_yVv*Y&U`jz?(B$iblZrf?qL7VG;cEfIU$wOCMuq8bNL5;%nUj0gZ2W>Cz6yh@j!Eec~cr?9~QhxmZu8-X|vaHGqfgHU^<f+mIRUAH{tJAZLVHCOvMf|HgE*eGe^zltwKTi|nwDa;!`J7ZX=!ddI=9zufDO?3~F_I*f$(e1h6h?^ZSQHl|(b>vEz%BKno3eZI<p$YKzFx$e^!zDl=he&CZpdoR?RGCHY-nbU-cyGB&gaW}tPgOUcC)UpTbH?-m++LhsQ00Ev%q>R2#4!j)$z}tsr3Ttj{qI{Z0ej|AQ2?4v9$vrlTj!OSqvR`$dN@c;5Mik+6l7X4sUKSeqo7wi!aegm<B9VIC&NKTMaG$rOF2uK!GgIQECb#t!YxJr@@>#IGWhncquFJtvN6jz|1eCwtY1G((8$2pCm0i5sY*u5`WE3ReEU$83EL{B}oAB$PD9O$q)6kMVYdsxz%?NLRms>K#mkAhgP-F^-doz+<$c6P+%WUM7mkNP?<c8q`vWkwvUbJ>T_(s==QZ7)s=;rcqPJ(h~CzwpgW|#qT2s5fOAP~tUsk;^lH9dVee*OV|fF=I`2ixT-E*80IGR6Ob`_f1EEuznjhxVoAdWuyI#kA&5M#<cKg+UQD%K<$JtoQF>n{Z!cl^~65QH54h6*F@H)G@Q%j|H#~Esu@H-w{2{9uUxz(rnlk`9V`pl7w)BxI+iql4fh0qZm?5dh&+p14)7ZXa;1eSdvP`R0=kL%QRLH3-uC}I=Mg|z*m}iuyNs#eiAkaN~4lPummP;lY3_SqSxx3{<X77iTn){HdzL3*lQmsz<$@$HW^KcvZ_?6Kkgj?h1gCkdfVwJ82Y1Gp^FbdhD#BuNy*iVC?$2?bi}|<v`hGG2ra?GA32^y)hT^0HAj$>Ydo}k^xJsw*&sXghsYW2azuTJNt7&TuO_c5U8zV&=CrXDZ4%pta7@xA!Tsspe|EKxo9F^=vDSI77yp2pc3FsUB8g>P3_GngUU%Fo<Sq7ZACEtMp%jjdq_t)MzWNpz^qcmUfDaaoRttb1wrs|A!G@ZDtSw}ZeW;`&xYh){6<Nq>Zpg1);07OTastaAysC-H6-KQiG)sXK2<D|QmzW4}d+bXRU5&o!LBL&FtZ|$EJK>W5&kYLw?8Ki=@GOv1A`1Dq_FPeJX06STEub+Q0)~`T^gaYO1$8Rj79p1bT9yI+D!`ay5l$x0#e5P53Dscw;({G3W|0nbKW6lj35o}`vikWoT49$y?D_vr_8;G6-Im?n_Wvx2*&qJ_h>+OugJ7h%qV``CYxqq7jtsw*+ge5v=${3Rstfp(rHiE{K-O%+szaAeE5pGLu@$f71Lo1%0mrnp#K<@F*nc&FNJ#bR6BNt~ML263Eswsff?SC#61>}(yNc)u@Zx_c?Kjn}++B1Ku;W8w*RFwA=L`t(Y)E3iZ22dX_K4W7D1GToKuA+HAiRC50$RKzSpZV#Vrsu!21rHi$3U$(%v}kuM@Js-S17eS0Sy3+Ep-OK{%gaR&QA7>sr{^+0Vot3?Ctjr_R*{hRYyoYE&&s`UDpXPVIuqcWV|n?*Sf>8X9}hq;LAFWQAC8W<W<%Xznig$bT3a)Sq<W~%~Dx-!$Qqp<Ox3z)`-2kNoPNtxl~(?b!O<{wKWMDnh{6Z|3f6s)NqTx&z{n2R)WCa-dpjX>+uB>pZ0ZAQKYa;%JQyaE>6w%!CV0p#Du_<L&kCCH@PKvV(`yN+c*<;fv8F|f<WgVDcGmgt}ovoUYcvgSwLN(g%66m7Tfid3KVOWjjr!MK$qT!X}s^0l%Fme?90^3<S2@Iunp9QRwJpW&r_x-YQ5j8pQi*$p=Ca-QYGM-{3l|~8t*DM0g425P5W?XG=W){dc(Z;!|_pPqbEmLX!GSa;skON-%LRlzPn8LBx(PZ^=Bbbrr*x&PpABi!DWComa{}}0K=Jw03#F<_S>!Sc5s5p6tv@$UIgHY!&~=h`NeYRIt!al6UtH_QqfioeuDmMW9JOFJ|W>U5A`?7WZpG>^m(nC-OZlH?XoRsku^{)M%bexT3zV)P66|##em&a8RTC~*wisSg<d9DJ{B6aJ)6^V?B@+v@v_xMSOr*6?*de4y}fzDT!1P!EKxt;Er2F_gg2YAhPZv*?2Vdg(X(%90Zg+9UIZl9reJ9;2ABxXoH+p3J8NqIYXD~e7vbNFM8dX&tWY8EsAZv=g5VNfTQm<T2Q1=8mXPp7!smogkllGhWciFlFf5^@7~^11W!_yJVKIiU^0cdY;DZN|y@)J_Dn^XT9qvQ~iq8>82vV@G%jh&7vCUL^UX>B4Y%+-k%Mu4+lbe;{GY2RT#auhFi!3UMbHO}w@uhW)LiiPhFc$AT8Z(M$gkfsvGncU%s(4I1hV^V546#e}3N{xe;Sevx{4%YC_%0EdcfyUZh+{(0Lgzp=f|%L1HPG!Nq@N|5V><nupI<n&7M0<?idvJ<N=ZkcMr#2V$~ZptgG5H8e>_tuX<oz&y2Wb?4GTR5E!2f>*ok0hrE$ENVEC^2Jn`32I+VO5b3ayz;8s;Vb83WKK^4Ncp2v{vuetC&XUYqCO^B(1VRA$rhta}|iER*i5-73`!)$_*@n<yIk~_k2d_q@Cs0_an^ipN|hb^C`3!jemk?pz2Rb`(!!lBA<d6wu!PEEp%5x&MY!7W3P3TNLSZ$u{=qz{si1x*P4!vS?57?zWVSoqpF7A6->xkn$&2@isxxB}ZS>M>$iKqRIx215`eiV$W9AxA_c5Q!v^Alf7k7VMx^%`Mh(ZzfGoSYHS7cmYQsB3c>_t_c1y>)K|1wZsTlhjJD*SDHaWH7Srh1X-IX^QeJJf*$1Sy6m4AcwICnoppqxh}#X=jmT9m9!F@MZDhv7Zv*A#ak<|Ib~W9zJ;~qUt%&}@h+CRP!ooe3$7p#^5ooAN$iI|53&})CvbKto6jN_K!bPr&(jxEJ><MBNx>(j1U9bq+U+!y<(1kgIu)r+1c>13Z2{+tOG380&QBDNq*HuwyUz4DxrEW9#!pUhv-OHH7#>k+Br^*?48-vE3^zkCJknl_?t8iNuBFmR!sYF<RGxYY-ZGs1+P%{d2y$&JH5Vp5K?+9G^mZ}DbV+U_0brB2gwG)a54fxZ;#lN-qWDsTy8N=I`<F4c?8gQ*n4u66J1b`o_Pk+1V<k@CM&?SCbc&2^4Fuy+!=Ocr_;W^yLXh44CbWHXXV)6HETf4JNw1{gET4F9}z^_g?LQA>aTZ4t#7^E^}r-H(WauaL)u>br(Nb$&B>e~uG0iguZFVzpEihoIC#%5Fi32>ocJwx;bgdZkOOE<I2p;^<mS+yJdyv89)p?uPFrRZy0-La6!GN5)90D=V)ojr$aQ}+u5=}3DnBM4%7LX?s@Pc?c*6kDFwZjfM%$kUc|<o#%gfMjRluX_>X+k|B$mpcGK0#-;l`D|oii$)|z2Wum9zgU>?WE9{KPSL~&(nw~<=|yQo*+jIXtMF$@00Y_3i3zeeX>?vrm83H0bzi<nMYk#PKwFdXi0I5kXd839Cq|~p+hrPI7;<<O*#rJ3$AU-3Ec&;IH#fj-2D~K_FgWia2uirD`~YVIX~q0Jvumn<f2}y!3ftu10ik3CuEHlN+=|c`PO_&jX)!(DyZ3<4!TbxFfS@Tp;CD(+niTL}Odziy9~5Ri8Yi+fLOYY-13t>12yf`YU0|g@%gHbo;amnKcIhqA=P~>_uztv|gk0%9^v%VY-nZ=<?J8(j1UL5$@#ef7z2S{*=nO%rmK6ko_sVg!UvlD!nLdB=pc(Sc1?nu(=ncR8O@wRSNLVEqc@T+i$*Pd96k1e=u8e%a`)4bFtGy-nXCUSbSwWMgu1C<1Wmr0pJbagcV1;kHuPJ|K#}-mC)Cj~oz?!a&``{PiK{r2ppASje*qndZ1~3LK89r|XlOJ0zGz7=#X_)}8DupKd-U1QFn%!0+DRh@rH4e)fJ7Sv1YwIa60szsYI<$h7+H0uyN8`{@5k+VOpg**_xRT)OvkoNNMC`%O1M-MY6NZ`(M~OJJ+DTCitLs{sQt))|2V^PbYP3~M3%bbaYuNX_MGBvv;EmpbE1X<Ni*@LveklUzgP^G%-F<ht!;o%~M-?>k2Vej@LD!av6>=x^=A7cQwmuEb#y*~gH1xwyCBLn>VL$*#=LyD>lrmN;h!Li)mrLIBgVqWj3((j^2AbSJFjrbY#aYVislEWje&C@`#GAg(Hyb7a&`{cbc0w8er(RN!iG*s6j21wd*R<d>k@@1**@Lp%x{vhb4`2XAiR=ZH2n80wKduCRK!`9LEg!(SuY#gJU<}a8-4#@WHKY@NVFgmwBsa%`doPxaDR>0~N%6h!r2ejj{9Pc)v1yN6?^VS_)<M~n$@U+UOr%kK;5E3r9{x17KpkeX*)vqNtjyycyaD8j@SPTYNxGJPMDoWgCt;D4l2}O^K>9b`B$f~7_lBmn6E9pMW<eOfbBn5&$XIkiZWH)675mpM&!iw~MN5*fey?Q3!~f|_FDyGD8hFrkdOmr51_C@k0G3!wARv_+p;kfa<JT$}3^p+eG%L&Q-n27$FKyg100RWp3PS)y06+lKl$F|8-@4;*fB;g3GLd8r!{17^lsl;snoSJDUC15siDftX$<i8O*HxxSg6q#KFRe6Q8K?WxTK#Wz`hK5Y*#UA!4E3gr{Eu=20Bi~ybj0WvI8KJD;+-~Yo{m9Ihq5+Gzmw_Yr%wA>!F)h85Qc@8&@@e}G&ff{_o`U%a3IpZAOX)EQnvkP#};nJvv6m@Ft~dfO4HWcR8RBvQJ*-uB7A=7!|I>&+~Fm@DMJrE&SvWO^>ip<TO3nnH|*+17IWR<04DSfukO#7Iidhzf?l^xuF|!=d%<nHwgZ8gEy72KFa1^9vu(%Pb;_3iH_F)k(w)l0B$%k2ZU;9;8G@mxBHfrxbFvtOB2g4%Ne&}~I4UI{(ttosQy3<VVZ;!FB$5%45mAt&pde`sVkfa+*hSLc3nV?VGS7U?0L%E22=akflc}&y)bs{>2Wm61Brq$+UvPp-cmf_i8TtP12V1q>kbxr&hLrs8p`niv4EC}C>qC&i1Ie;l?RH1Zi5lDm-BEWqp#YB`$m|TKG@5L{PpL_Qgf0m<i;#5~Pq2_9L>|@Q0mFtv{RvFB2>SFrq}{HGrZby)KOA?&7VZMqVNUQ~>g;!Yp)TgZ1t3K#t-0~(uOW>T1wg|iR{`YOd;~c$v3!lLQ$k*Wm6qC^uIJB2|7Y47l5Vb>-wr&8u|q#sEGjjw_Xg&p#()#eBZp-L@2H5Eev;;ndebWw2za#v$o{q~ESBSZPw0Di`+zv`i{r|$YSGsxw;5pADQr?yeV%U=W8{ZU{3rYr<_?`WKDVW=$b;+l!{l!-Z|>bN;<FcX0CeMtS!=Zi^_1RxRf_BY0;YWN`%RqW@w)~NHjM-UB=EbkSy+W1cp)LWoKji4M-M|4&H=CN*XFv#H0cWw7ahIN1PEQk9o05~;L}|Ja_E<ETDrW?2L@W1U-R4o(=sgiqX+vHTg)M`wg$LZV9M6$H-JVZaXCTy^IMTbgzi+?`)oi^G_aaJ7fN3jWSLVkTy;eOo~@b^PoM<GN`<;a0LUub3_Qs2Ft**9wF!hzpjPRfwmYvNc^GsWZsAVSm`%82`+W~*4;aMpI#ap~Q*a(?Kv5TQ`2WF_3Q>_|KY}(@5W438M+ujUx|=S{@S!h%QwWP#94Io;Dn5w<<i*M*_Ot6v27Ap^lh4W<r7&nBApl$#4I`j~qLd2Nbxc+)Z*b+%KRsYy5sW{mrH54^5Zp*zIlEsYnk;x({1xsf>XCWb_Yc(Sw8e(t5o>Z7ft$s}r23HL0%V4SB|)LZc@Bmg*>Pw31H5-I*zr*H04=qjLqR<3JRe)*%DA8-2CR4@Y}N;Yds$<D;UlMzb3OxLFA`p1)mA+iXunImnn5Uq<gCBp)&Nsh44&=&jrc$lrm@m#DD>Ko=7FeI{4}FAV&Vvj;KW*#{v)^7hVs(5PJFs#>d8Sg@#R`Q_(|)C5B0Cz0y{X<p>Bb?fJF#4UCWHcd9A90eS36&bC1=!{@MuzQRWML7EKVM*UWu1VL{^C^#2B+x8qqa{UOLl!V1_KLCmeQ+5&N7C#aU9DA4!KgX|fL2dP7-e1%CD_=*S^7<GZ)R*Im~fOd1z8<~|@1QD&e77jwCOVpaP*BXxWEu@M%id#%m0`{b?Bq7)glnlS8XILf8c&a_afjciz%-D)&zbD<Z$`;|fF+nm`>1&dgD;-9<ENs+1al~vw6qRVxvD-ZM^&De$Fd8|&>hfr+O3Jz?w<KFM!O7S{=J1mnz9ij2i4e{Y!3tz>a-d@iv5&qD)I-GOvY!ZcY=>3**;^eQ953pKEY!}0MYftjqNL!NCmFz7tNtjB{hqVD<Ipasi6|?w{>b2Y8JX@4h9xtdqaeo_AB`jG(e31S^MrnBK>}Z&`BC%~to$WXd!3P%9~v71e?VS!q``$kCj0bMKM6ej9g{VQg;|r0o7^&N2oUOYSVHU8W!U@(QN%R9<T@X1P{JF~ywVud)=`VHN?!#Uz@|waMV?RZC~GZxkH`mMRy4cR1&Ue4r@=9a1G=sM;*C2k56SV1#wBf|`zNLE<hQ;S&nf37#R-@lQ-)!KDNb4~<A63f&Bi?arCzJq$Cz_?K}A~MxvWO}V*kB75(8!Sdyv)s*hu@0)2^mrNzbF0tVyhNEl+6km_V=K=#4Vn9x{^XJC;R(IE}dsN*>g<c~mq!g(|#;Cc!<gl(c1_X0oZpJ(Deh&dEcGY<xVzB{xORh(ixXv^;SrcQzuBaQx+aGH^$vmKD%pTNMYML4d%#DF*E)9}q7jZ?T}47LyYj&#|GTiX8pDliE>0j~PkPA9mlfEm+zB7xYY|xQ)it`uFuJRL=Uh1IW&Qj|PPZ^4ag3!q9jR#LVn3{OZeH{A#}g0d4AG89peGhKK<mdHO0{wL8($={KdbHF?I#k=l0!q^PUJkL+ZvF|t^sJ+;`UTXzp`+W@fj&qqrfw<r$QL;CA=<bT5<q`#qCgPd;Zj~fklHso#=z`X}%pU1e8Ao@;Odyz<rNF*Is`Pk>BiMjWzJk-L!9D0CDNOHz`kk9j7n+RL-)l0e@q5XLTWO)FF^Nl3%mfBS4@bHY>h&>u=>Lp4iz73WrGc&UkRPvqXsZC@}JoN&H0DAy}0Lz`zI3NoL3W+F7S}r)f7Lr;>5d{SFL>2(kXqG0ObJnn1d;a!BM{SMq6=-uz8YS*XHUPEOk|7oHsdz5CbbeR1cxZ%t8sq!3DsD#0S3!fhim6%d%&HXpb5~o>eGIcv3=?31sVGLx)TkZ(I~zNGBwmYy1tlt3jTaG=rYq!g;d{?Hj$nc4*ZC+_7Nr)nGHz9yq0-If^h^kT*N@oF-F2}!cSC5+tieH|p%gN7Y444tG$Z(SZphly6;-jjKU?QCDu`P~nycf;oR7$_+LX89<0neX@7Kpnm!96s(XkgY>O$qKo2y&#E|kSf|6vR~9?xnwVLHqkVMiq0R9enky5JPy!}hQh<eJUsiUT!lP3=ZzUGKyQ+ePU{+p@3vsschnO9=U>dQYTL*YRhvt7Lq+Ud-Bv`1_9|(;U9Zde>#iC)ljbm!G-)mn~iBTy?D;S*~qwuI1H7KpHUJhv6V$;UFQRBJ(gIVc|DW@ZMgWnE*P1_UtL-4*pToq&}Yw7L^oC(8M~EN|qYdA!znc=XElim9s6YU(V>-!J1iV1X4w6P(~G$U2I*<%U^f7`-Q6h&bmrPn3HBAi4tHUVff2PTr-gg<O#4)iaong_BiECHj&y4u&VyY1!Lu_`YL-LA8WH&666u7lol?;`BdszLIbK<DFu~es-kMAYlT6mQ!3liqyzJD5F8YcO2l!YOpr1}!<KvF5b~nwC`~dE#xl$hMhqbejf{whCP~r(4zwiriXNoYC?zO#ZYsCh&6pZ3A$%35kGhuczczJN?i2+ns|+Bi1dtMC{XI(f=^3DjC8~fBctFjBNe&BiU@iFY?^+*S7L^!%D}a;xdRp7f{DL{C*MTcSkvPe28emc6gj6YD`;ftTLQK_j7m!t2WyX1FZ00{fK&VV$p@9vtm`<uRo#M0cFd<=-B)umyI9B_s3b^x#5RvoH@E{dzQK2rlOrJSNGvwy&tc{!N8*N7W&#eM8fW5EHy4I0aJy9I!<*+MC42aVt6?M=a#_BuB+OCx85-hsSgQ_GIJXc*ZUm`J!9xlU#f$3nl7ZHaVkuRS!%Ye?|e^n#zIg}He-K}1&2b4hDcJnMS0~mBt0T#iL3czgBnw97ei6@*t*j-L1JrDni$hbqW#Z<`ZPaGIW0?|N_e`Ej@zYKQVYORwrkj(j=F!?veq@)G9=Q5ZwXQDe+tf|T{W98rVQhGu)!HTHjm#R@&z5wPd-5e(5F<cYasC^_kjy!>)T_#50SB3%U#AYM|p=w6Nvrb@tCF4ws#%~VJ_Qv0Mpid=xeKw>2W)2Md9Ke0?&C5MBz!vGlFb~$Gk8gF~SOL18o0C?y(**{8`oLe-`bZGX7Hz7(ccT<&T6&@RiHyYq&;F22yp;1c{Ka`4YoP}kUhl1^#f`+hdE)JGJC11*;8`)2qoLziuw1hs^zGoM!cZ$mlrn2tFb?4zA^P#R83JvF^8>na+w(y<5<&W)-hCk-d(O+qd)9tftq%;ZsrtF=L}l99rJ!Ee7!{p4%Uk&KQ(^$NTV})EBd9o!=zs5D<Gha2HH=vYSRD54&?PP<t0gZXMhE1P+P^Pi!z)a1idxpL#89SnMz+-tw-{f^w$R-}Jf+O{)Iy_IcNBUsqwc<K8Bf|QhKcOqkTV^WJ6ma3gr2e`uRo@DI#sQc&j2Ah1UmN6M7m|@|KYqOugF6OLoobzTl{y>!jum-JYx+Uj5m>R>`wc$yd5LJkYBSdS!G1b2qM~NT@Vor7n7d58hNyEhyU}t)ifu{|LmWRBg*(`8jZy1>mN}|-zhr3Q9Q_Q^%!N))njckd~(W{#9$F16JhB^lsfl{H+FkYptD7F@j{0A>~b{n(6|Ox7zrG+U!;?`k(Db%%;SxhsCG|qAUAj^f%ChYk;184*$ZFeN*_j)9RDJ+-;jk0;DX2W(7Os^R46c)Xz1Hs7wN)yV7pJ`jXdqoxoZ;Oe)QNYv)ho3ho42krFG4CURhQD$8D5Gy>1Z)V(a^Z?v=%*xh)+1MOnwOg8rI_<dsd|CD@z@K^cCjHrGPch?HYPZyyTZH0HA81xNwRvbNtEQ@B-raO12<FHXZK%b>8--kNU_b+k6PWfhj2{DERmZF2nC85L4m$3F@rYQx0+h$Bml*sMQk9-oep-Ynhvgo4Wu&oQ_7vwkJ;uz>5}t4>_J`*j3gjHhvR5`${+R!*8VSuR`rx+61m%*4QjL~1BY|Bh5D&R|I#q9*I8^E;1aGtk9Pf*3XtRNPIGw)EZbEV3pkj%$_q#K63iZ&0iy0vhTb;x+U{q?D#i>fRf+HbyF51ur-&IcK2Rq>2M2ev^3doYNjwT=A@P`|m7_G!`X&CNf{dUgx8##5UAub9U(Y37eq(L(KU*G>b@rjK-AoBf5zvEiwmF1@PH(G+8BR5-HbFqX!2)7>D=otCiNuSkW%WaaAAwD><-~V8}t^1Bu528$jSG1lk&A)x4l2VhcF)K;bY(ZNx|3bj{mSPLGSD<O4IR$;}goe?r#NI!sA-lfK)a<3XY(nJE7cLu{<8u{|_~?gZ_-D`NTQ!zY2W$@!E3HP7<HvXj?-OU(Gi{|L5KfULlF{Y`OlT?5A1JX|F@CMNNvnCU9pw6~VZ9K@LlE{5V-hkUXcpPTXp#!i|&VhyU1>F@=orX2`geGs@sWPiX5wrzTX+7NG;OEaj8*|}}(T>u%>$hmj7PESI|q3%D4O8-3(o?^9Q)Y&hm9#+Nvdk6{2t_d*{Q3J|9lu#1#D#0C#nJTe_Rg{1?>4$|8eA4DOwGtYQn)vm+$&xA23Yij38?aQE3{r4FvXlvb8Xr7Xp=7*Y`jPeWaRxU$kwjLwe4ePpu+?VugnTFco+x=ZY`&8oetk*K0}CkxD1ALOV<+i&bm_504fSVO7M5Vr3os~HGs!6kJ(5#kSgk&;h+eG4>0Hxec@jFrCJ>1PQ-e<Q#a94@yvOG1?QlGk0S55c7QBKO;d}qdO#a$4%0^6YP1k@Cj!N_O#r$aEl9rtv;g=4clSr`%p3Fyi6|gB+eEP_=9R+vEM^J`70a_SVrYN|<CzJZc%5^0dK82b_*yx^%K8JPtGTavo5up4XOemy*^&7#i@%_(Z212kgx@YVx7i4<0{&AEMYemN~<Y4a=k^>tJZWy0Y6H*yuiPm%vj30DF4Gl6>jxDO9I=(xD@li@BH<Sr5>cEkJX$gA5uohoe2}d8up1|7%N+W8r1Ql#(PU?W1`)tr@Z!K^}+)$2Z{Z3GHZHuD~V!B<ib|p}#8vCxg(me)xGaQ@{R>l+90(Z3UDZVzyMq)PH&UB+0bV+AHxDQFHn}h=zC%wFL5&&se{ul6vx!PODYrTk>d2o!F_&**_#KdU>2jx^(N>z50*ARLPrwuvWsx@)s2vdhJA{Dd@(l*4-3_^{h3!9Oy{50tcVOq=;nY@Sw>8p_ihkRNG=>m@3AspgSScBlZ48NcB)3xIs>vaT*VX6Q3661_64mCSNrOQ@mp8)4lApH`q0~+dMv45E<Q1bY>vMPr5y1YLOSycKiQr@O~FKy^83yj++h`-$IS=k^COx(D9x{M@ttZ&?4jZd$+YdVCvgw>Km&_3?v5KQ4_0%8w9xOn)Sz;<N0!pbt(ii<$hg7PL+DMu=K&pxx5U=9T%BKTSs0hROslZzT<IDlv!%70pmKpI47v9nRO$C%6=ir3WL89K6m#8+zka16*zrofN>H48A<!=&PUL&9GV(&ky`)-_y)PY(a11O^Mo9~m}$QKyQeegSrVz^^jl@13HhyPgM_n%JR@en>apH~KWo{*hN85pa_F<5-a4XvKGs4w4Xk(p>L>_)LUD>MiXl12427vUFpquWZr8j(6rS{j@(-L&DS-j8(g}4ju+94u|)oL2wHuwolDHdK~O7DGT71`P;jZ39f0m1|a!OV-PIBH8ZhO1Wd$r!x16R@fF!b9B1L^uP|-GVT^g(SSXBBGl&d%o*;kBsXLjdd*R{>#1gcv4?X30AqEhDnPF{;7Gbxx&Hjrf9RB|&pA<xQ7|BJN(E35@xVb)<G~fJNNyo1z9nC7^3pE+V?K*fsR|Up)%RpCI+RkE4KIvAAV8IRc+wCDU0Ud8W$FWUKO&@ZA2zSWSa0@q5{TU*hi!?5Bp*v<OvTQ_wWmx;?6=jtWKkw2*e&RJh2iS&&V!t^en{y%>AUZi96@SX=bjkc>J|(fM4*<j<$6wu&SIya0K%CP~KiEI^-&C-$d@-Ve^t^91<!8qetVoae(vP}|iyH5ZMw#PhalRILUt{v)nPjtcLSr}^=b2=5ZYnW_Ew~YxnN@H*-x+nb3CKS<Ek(48D0q#ez3Ob^h6jJd!imzsd(t!)EX8iAT?uB_EH>4iisa6>28{$Y3o~Sf9iMr{sT>ik{!df`qUS0PF{#KP3pl-80T^PNF();x@CV%p=pEM*Addlga7%$Bo){}p&aenQekhQf0&rCSYquK-h0-saz_5b&)u*JEit4Me%D`7a$#lUuwEp5U?cGti^$K4}jYnU12s%0xkJU68fHiGf1z7}))}$)=8{!A|>Q_dfC`(t4HZeA!i}=Sjq_NKW@Oqw-Qq*$U2oA%7Pc^5BsEfAKobS_d?S0c90Xt)u-)3#samAP#xK$ozV*OjGz?$T1CgX5rXw2gAf<?@7w~ZX<ri88|d5tR^>b|>tybMWU-!b>H)Eb%L04lRg?@%hXaBSl05<roYKbe2c2h|bHIm(_-8rX_h?6x{}cIKIosgYQ<N5Je{v$O_c`@cmB#7f&;fe4Js=k^CUy30}IlfVY_@N$X82&78(nAGELg}#I58*Gm7l6b1J;>z)&Qq9P^Uk@-5an%>QkEhbv&yKicxZ%#%P24CK5y*(RQC1Sm2C$wj?k%(r9AR}2v;&$kt<&NjTF>Hi)ch?0)VmVjE%`2LH~`@#`5jpml%*6j+yVND#278mu*eMn#a@6tnQQC`-V{-7WA-^v_77T(5Lgjf**hg!N{Drr(hhPp9Ki1daRHS9hyfWHyt^AOi?cWhJIRDMP}O2Xfit$^=o|?G6%-E=7?5C!4?H~7OzaI23PeB&1C;89NZCsdP?d~xv7bGM$975(XhQ%B5*1G63ewJNhxNw~%iJ5xR8cE`{^u@2_b^}`8RLuE>3gT(9HU3@pF0!>qk{5LfAlyQq<URl4+^6zfX6ZpSk0cpI*evti|43X57e5#Jq|}zK-dan1bxn>4qvpF%=`O<5Xu;tPM$E*=J?N3cJ$<X4<ZU2aQLE(<Ucsw=ZsH3(&<n8(a7b`r!jg_KG{)!PdMY063X^gTS8;}X9?f;FO1+vaKio<Wd^#(=M(`1g#veO`7-{$`RF@*_~)@*eE%M2#L?yKMvNY|?C+?Z<D>o^MGyT!1sZ?;x4+p>Baf1Lzel@g6iJVAQb{A65ITf@-@N<3C?iLuj9&Z+spJiZ!|1(7-$$76@DSriv%6<UDklL57F!Qz<Zd&$i+Av06#2$HA;*baS2nGss-_65Wp~OXlE+#$VbjwxZrJn27Tm!lC^NAvwyITCk4Z8~7Io`2MJ^_jY|`34)E9rdCd+g}WhkdE4B*ra^PvZ#G!qMrhASFL!#qJGjzTA1>zqVRKd76+fhil_jI^4j;i^`e&OkNG)|!4@7M^L>MT3S$)wn7{4pC5GBnki>>@6b{6ciT7)fZ1(CCm=JOU{z9_yS#7##d!QR)*J-tQN^sQq?kW%X(RSRTV?5hOw#vsMR4!1d?Hr^py6(T#RulHV#4HlQ5fR-gF1F;Yr0~LvaOA!R=r*K<h-r#Ei9of`|w7Vyk;jn2Jyv78}w%S;OQ@7!Ava?z(nx@wtuz=75(S(F9<>Wi3quL`SHN3xYgcC>V!v1Z?ce4-eM?2=(ejoFQ-Q$F&#5e;}vI*q#_&%Xg52sb}j$V%J%<a<m3#!4EN9IW+d2g}K+GuHuSwQViC?g9DLJ;J|__qCrQs03bfz$z2C<gha9zEI6z&41!?~>PmKsQrA%x&Vxb;SFD#tQz?t3cF2&SUv)b<PGWJYi8e8@8|++bbLZv<c|TywB9~+&vsj>GFizw4G!5%ok4?W9MQT&8+_Ix`a9mUl4i5Ynx%}>zn~FVXyDpUoDVh2LLX?%Ga#8C;t=ssm)YMn%5Xn$7yxZJa)-wH2`!j|m6uuy=W){XCvUHdSvzU6Z&xMzfN>SmhR6Mq8Q(7??WHu%fNOsYi%G*(YlcLz5eLN@wA9PQG5btDLO6u2MM6z1OT_8#!91eGBmkGLmO@bD_W<3xU$b#s^D~UVg%bokeVZzj->!vTusuV?8+aDnhC8>~K?jeECwQe?7b@^Pi-?w#StC^OeoC}316@nm$)2@cG-i&cEl(9u+qE^^}c=;Rq1TTbTC&|R~q4zBF4AhvLuxa8^Eo&hx6Q0$q*2cJYMA!%sm=~HKp<P@JYF35BI;~~X1Z}Mnl?xXtRFHOp&$1wV4+#Jj5|~@pAi>-e1OdT?3e60G5o~zV@t$efB-5~oV_7{r)n=kVnnUrl$WjpNWR}MU1`bG}M6eel#`Jp?<G2gtZOAf?*7&NJ22}qgi^h{_JXnps1BAKfM`UEPCSe<O`SCn-s)Z3fle&BABO~LHQ9J5Rh=mY)x!7!?-3=#a8wU>g(@wQY)Gv-BISEI1yjbS#sO@975k3jh$U4m%ghmOXN$;;OTZ10q={UOQ`OB$fGRyoZQ->sUZrq@U&xuSqkZ#J`?=>nJn?X5uxl|chDn>5ps+9{<kyDbL(Y4CX=FhtfAHPqxA(8Z6%1FcJJkSG53n2v7jW|v_!bVjsO53KJ(YZ&KFTIE7yH_`pD~YNg{?O6(8l?U}8{d)kg4~Zgiq7-BH>n-+MolSOKlFB8NT?r$aH+SHnqCdU=eucpkGo^JF;(^U`{QaFs&-YE$kMqv`*i5xDY?CCCo}b~S`S$sIos|jA%1M4M*{@3LGw@5TpW3xYqG%#UEPr<?|Kk-Y{~(Z1gJDPnK}~y(?9?mA`prr0&zSZPC_7!^F7o-2-Ho@g-L>1G#9}T1VhRYXABg801Siy0swn5B<{Jgz0s`jg1Po5!lCFnI~~iscc0V4R1V0LUj_yxNDAuZ8@L`CjeXE4j9B!Bx6chRg~@uko)UBAB$p+jheSQZrE{)u5mai)z!@O-4LLqXsZV+4O!<+WBtli$@OP?*-w7Q+yEx?dT9eq#5vd=dPkP;1ihiZKE)<`~{t-%OaLgE0ujEIF>_2Xog;x|nDzAYMV;inCnIu@Kz2C>>i(vUhGiIyUIW8h0=mk-QKO)OByobgJbtGD6pG&c=azt?9#9K$Q>aG!;SaoPQqxQ*ikL_tkoQ12xSrWA>bF#;XY7^K>mS)Sy&xg+H3PQI<5<#!A_bwp9DxM9W@eCZJ5TFb(ssNyRj8pnYWE|sJ1lcXSv<O6rLQ8SCTuM+(I`@lJha89xku(@bA_flO5}+-L+0ZnY495HzkTai7vO;!K#!~4Ct*(Z7!VIh1`h$NM`)_2r2V4xtU?axie?1hKyGe)-y7tH2#%EG1W^2HA9+jG<=SvU|r9}p!<S%+2852rb6Wf3DAZN=X9YOMk*^p4-^Y;<SkY*F*2$LZxaV-)XE!)G#lzopIBuXaU2nYGY(2ATOZlVn8OHw1YbxLMj4>RfoaH*X82Bo2YjnX;cXQtDW?HF0nkuRDfU-31vTOWm3Sf`ptd)Rcg12Zc%#2==HT{%>dd4}13W<Mg<u3E4=ud@m<xr`Vl+(N^=?nR!`YjubiZ(1FGXz4YpLkMvMzjD1e<LqWAvcEtUX2d&2btqPVygE$8iLMTx#n8e-Qil{llPE*@UaP~qx;iX35Yhr>M<062b&=3a@&DB95R$~91GOGAWQPazsY5ES>#)nl4ynagbc<Ce?%U9xn|_0l5F^sK@3^79QraU1+WQu)M6+@Nv8s@|7sVZbg~_f+CH}diF>8|H0yKgN7oo}I8Dysf=-pD~xQy}b)FsH&7FL2TqSJ>7yn$Ge)*ciNl9MvfutX!sp)?}p8SKP)oLE@t_-k3}`gave*hoLpCm-K-9PiUe!N5z6x@zNswDf=w)Ebhsv+)UFmk#dhYZ`D+ZkrNTcHxVKLCaGK$Ha0O4bzYdlG5w`vz*~fmCxBbQhA{}vYH+w=yKnITZjl#1b*9kO#q-cJQxazt~n(eu-Fnq9QH*!*B9QtBhae>X3C~)t2RG@PA~u`z>x7xfF3BJ94v?TrD+2sT#a7?JIRaBNz@GwafiDT)wPVQNchUg8ngW1I%*73gKQy4T4F)}Nelm+ZQ-a^`-H#eDFD5`s%_o2)V&osQ$*1nF!xf}O4c?GDh436j-34OO7)kt_PtM`Sp+Jg<lEA!v^7Yz4C9Xpj1aWIv?g-~_~Q?lV_5tojUXHSGtL2b>`O|Sm=A{!efXT)woi!r`q(e4BeE?a{Q@$2eYWr9YGC5jKLtCvigSd}4gBA54ns4w14(uXJK3H#8G0#T%&5IjT3A9hCTAsCxf=vcScEFFuXt3p#lj54(9Qc@4eT>*&@pT3XlwED4dE%0nN078VN6hz)4EVO#4yRP5U!;q-@BJl=y;?oL;qh|0YrO9X?e5U!t@$xM~NsU0@<|14q%T|0rc8<QURdy8s&&A=l&02ug&33!#UX2!G1(vJCzINUVdk2mW<(27bnKV<=MJDgK;vXXau;(Hgt#F!n}sNQ{KvJdK&a2+3ZC2{Q^u~`FP-Y`*gk4BkL@$1>FAEsxcF8T_Se)?<RH)=CVa3Bq_1XKZNl0SRpbhRPgT+A^#qsR8#(<1k|&Ree}QJ`I;iKAGxT}0nJn#M9Dq<nvb+BQhM<X(6HprDZOz7<@54b`XFmB@lgEQmpq18Am~N{o&J$}%ch;yl;GkoCSYe&5eBe`0KtzGw=15Zg}lMZT3M&T5=KY-?HNW|#htZlmOW{_G2x(NE={%@vPN{$Stv-<l8m@B?5DAkOg+ZH7<mcZ@}?R>>s|KJ9hXU%lvi+z<k)=y7x|Uq;0c4qt|+()FKu5~D8}aFZ_2bbOQ@(w(8oZ4E?yEV0>Fv|#q!1t8x_3=bOMM)77Pn5JYoKO6bkhLlXd%#IL$YIW{{LsX3sl)H^F^|&&4lSm6U1i9=kdz1ca|0AE7!r0KDB%&hhJi%AO?q#2FKL>cB6N;ejF6sQVC<cUp3C#zDB1x)XA^Yk2^DXq(gH(H*VX*-#uUn2ddioliHwuo85{_>Y9i2rBfM5u+uO5ugegeX*slD^Uf!_zu;^q*D4TRT<6%iUW{L=JTuiL!Ce($(^gBeLBp3(DahAbbC5;9TE^%9m6^KCJHPlEeqYJFo+$gTCbChxR3vzjg#wOqNp)^O;MvYGMJv{K`FNnS4a$de7hlTLk#2$=C?I%HpA|pr@|>bs)1CmaH2?@z4-_cs9u|BM2g3np76$y>a!P}T;@YCLSi~LReDVhs|~UDdU9znDXEXT4M#ODjWsfmYsFJtD&5~2=jL+gFzi4efkJ+Yc^cYJKgt&PMf{<d4zP_BCX2dM46kUdzJCnEiDY)1kAM}8SkYh@!i>UQDHUJ4ZX%O5ZnOj&TSy;Yg?*Ik-H(B#e~RYrDVK-T1amLMxe_Hz&CEhL_Ixtzzw&yUn&Dahm`>?55W1zOpF)=J0J1}LFqGPI5eX(%L7Ee%<A6Ec!j{`gJPLEj6ZgW(6EZW2ApS!WjE<}cJ}L5gg6sC}YkNO{X$i@0#cWb`Wp8AOS))R!0*l%GmEURof5G;%SPI96LAD8R#YH%pD<XQ@+}w;sNGZZ#<mRR=G0);!Z+r=Y*sF>F>R%qEHK=)D`2E5}^V{Z^2#xUk!|S62_@6;h0lP|!_e)_yt;h;}&8A4b{vW_nqSilZJCDD24PFuLwT`PaLB*GJ?}T1PRG844-R@){5AAUHZpIZMo>mm7tPB_+e^9}Ro44Ey&?5#0bh{dnM|h%3r5vDOUX{-BUoX$)wH(A+=mnObBA|120JWsId162|`1qo)*F5uICqrGw=^{|5H>`2MoI>*&3e?1Y3_2U<Kb^_FGMozIqPnPC(007=VnLV&MkedB4|nFiEBbQQ*!qFZeCTE^SvB$l>ZUMCVjE=O9@dVTqWR+u-dJIttop8(DV(=3Fy|E#c8_RhsK{5uHY5^;MCfUS#OGg<?du$2_jGki0En7*X7W;QwJ^Jvv3{{+aww@IZ%3uB&AHU>ls?ikcC!+eHy6?7GT4YIfcsDtAkHf%1k3ImA;85lb89wd9Xs7X771HS(?FCKF&r}TwUU!$vU(TQ=N;t*WD1^zYJ9cE!I@1Q-m5=()Nl38{*r{jhHip|(k87?mu8JzIhxN+G6NRKV@ZNT_)9;AfuK`9%sr=JtJ8>GPl?Ww<{;Wi(CsBFj~9m_necNxr1f0h$}}J(>*8kZRr0GIvImLi`3z);D7H9jp<tiBcxtd#g2GD^bQ3K$0P9Y6rF~m==sCXaSxrvyA^UIbiQ~ilS>4y8QPws$HEM;pVgZlTSIVeHf)&?**A=&gDHx8(=#T$uN^3s`;5PWGdL!!0XYlYQx;i<8*oaqi&Ou-R_-HMK8?y4tPrsaY=bwoBI|Fb_610XHOoiOL9DR1I>*(8c1~ksV0JuCE^6-ht6fv?y2pw84(ujFlX9j4sdu1qrbPAx{9!K_6(f72VHrz0`X(8VGa~}TByl?)I@zJ@Wl2_!h0_BylU3`;zhx#NQQoxl;g))-zu=*#u>hDk9(A-t~4a*PXdKnYcMHUL4@gO&PU(qLoL3XI)#4jZ>hc!B=G$;F<Khpd2YBPm8C+0rFqd<^KhV`%{ki&e&@ELR=k18ny{Rdk7g7qRi$qMkG?GEFcQE+*E77tn_uZLavJ%gRN$ya#etzV7ga$Eqg#IIT%oDReqzUv}Jtt9Wn9SM|d*L1+G23Esd8b&7Z*nnP})R)H1AZ@@7-9tQ9fUh+gU%8SQNvx1im7ZCLF(>b)lsRws2Fd2sy3%S@<sp_&VL%qSZ?S71sS&}*vSo$E)1uqb^f#zenYvE9OV-DbT)`R5psy^=Y}Fm^5ve(YxybQ4ION;=B9c3lyBWfsn-qQP-r0^p7V^0;)+cBw%bJ%Z8nSZwB+10;qsU;XHUY4OctuedAM+Ok+eA(&^qnsMAR4`!D`QA!p|zkiKKCiqv($_0)<Y21mvyH26Y&HZ-xxmUa;3?uWG7!1<}V}RX5f&l(~@ZF&35e))Y!ChG<l^mlBtpO9woH!a0NR0WgqL^+GA3&#!Xj-E`mvwJNre?F{B5Z<zYdZQE~r3H=i*r)izCOok5-j=;Le(yG;Ghs4lFR06oyVxDvcwsvtqq;>z7SyFOl)Mr7&kN3UB#I~wjgoX4PRI6XpAZxqhdl-~&)Fz8qjc3hG-@(Ic5p9I-u4^(fQ3r{%>p0T73D<WMm5CYe>kJg+17xqTsXy`WZijbx%rzM%<P>UGi^M(mrjz<RK`}6VyI^nWP_9)VjLB-CQb}Poe^4STJE;SEBs>gyOwz#WB3FF7g5uvMdZ5&kN`2SrdX9s)t$ns|4jH5Oqxi3@B@NNOVYb40W(4rbh_L)t4;w%nCiyNRVd4XVf);{PIVjb}Yhl8kx00`;%f}yDQ2%0qSFs)p~Dt&hZ^WWpYlUfeszc|)Nli-TqLbK##XOq$=7ePF1=1r=<Y9Tm9v4x&+G^p`=c2&`U>-AIibW#j^%S2y+K6Qj&M_wZ3$Y_Wp3z$7?I4U0b*;rJjHb58}CfM*ucC@%yZkb(l42><7&`M}Q1LHm81<@J?gih<0pBgB;sV?7SFAA6OE^R@wgM(eWpxrVqxlZ>8DhY!dgTsTkMolH|YU2^gCPtQ%Y9C*lqfn?djWD~~{%^f!3ar677s@GJMJ5EV3h(^Y`m89vJE;{))OJ0nPbWa6!7TM7Y;MRXxA&E%<M(Uu>6B@}2T?C8$eDI@xz~wIg|v8!L{?W}EQgW9h4ED1`_@3OW>6;aEmNbAC51HCecgt}B#Dwnm9IJyggVG-t|0W&KkG3@vjd8lPWU5rPb$-FP0dxgp7~PV+a)`<{6AC)BZg;66(Mgn`sRye5(jSRR;1K10srki(h`;d=;+_R=9QwwLOya<s3fu_u6U@ERX^g=5HP(ZBhWBQu;T&$(5zIQK3nPpwFkvakz%?f3}r=FNOv{3uktdyJaHBF?YW65iQD?_CYp7EG!JtmI0pItj7jY`^@D7|!p?tfSenDKp<gi-_F;27d|#T^Er2o6A152>pq!oi1L@ODhu~8)Nfvdz^5g#)ryoVWBRp)g##-RU(u>q8LI5gJ7<sCnv?;_y%QZ^NgGOUuJ|!@-jbGu?ZbhRjo8nbanxOMz%k^LdQkAhgV}5JSZI`^>%(ub+95q9o1<XiiQQ;n>7<V6R^c$a*4%vBZ8jGU2EmbT+z`!$U$Mc91P&8rU*q%t<(aZ_=yBU{%WL%BW{hu*o(YvLBwtTS-yZ&cMb0nKD7HFvO>?Is>PWZzFCHvAj*l?2S)K+4wZD@&HCK4LU`z=YK1&db}7nUIK4h?@^oiSXr#)G30b;gZ6D8t-n*D5YiG+s{=Ea7^F=od<^H)r?Sc74bXrCcw%?XQJMMgh5ZIl(G69$3&YzNY=`9{U9?Y)D2P&uqdId$oW$fuF`(WqY~a0lTT8rw8XR97XhbyMgBhEXk=GEX5hs^&?`y*-jg{dD?`jJ8XjyHXJth5A)1kAm>tglLWOEHcV2V2@|Q*@p={x?0Y#5Rhu$hj}nm2Ow3~R4p!@Z2E>HN1!V#E(I^B7&(v+C?PG09Qirn?s_y{SlhXtJv{W~rbgj_4w-)OHcO+c&mc!UBL&%zIg5db)O3q~)puyl-p_sQOh@6JdS>AAEsIKhQ)lBEN-*?FvlyGyAGAdJcIH?Sm0FYKo{g>TG3s8c(6itZR^sE=@U&soJXf7Yj?O(2y^v4`qwm)4VPm;cxqm4fWkP3c+j}<@%mt#SNSfchkMQ6b&-A4?Xzm>{o{qbNf(D>YFJyZi0gQZcyA|jqAL8@rKPFO-)J!fA*`;{jPdm$x*T)Wo@dgu=?I)y@Y=-D7$I{c7=$7;8yGXi}rv87H{>AVhXz}vZ*b+F`YbrRZ>>pCb5iXniZDaP4Lp0?AHiF)X*;JmZjoxG+*9?KXcJ=arpEpCHQuL;T7qG_Bag@-#iC12*r;-mn{o+Yp@fY`q~P-RNmqtb;&C=&Xyj{zzAHg>>#mN%fgb=8O~o>4_|%}od89>mXyMM)Pa9ww}mV|2@->q1o6MXwC0*O<UQypq;0h_Vnv6e!9r*26XTK}2GqsgJ#VVYu<8To(|&@Dt2(Qdz+Gc>C&2uyMVKnx(WVAl>Q`O_Ei}sShUQJvIT7RHZR1<l1JeCLMFF%R(i-K&D5@_an+R1%)Wv5_#Ah$O3|Z_*;SsnHZPphBZgSGctP&1S?Wmq6!kRw_tK6ZA_0ExCd@WBAO|gzAO-TeI=KdXx^+xNZ_0umO!v9*wP>#m)r}dqf)>c*$&c~F?=3py0A|v9oU+h5E{*!*o}9GHfd0oPBCf%l4&%T-fGDf*~%Ui8hR=JPlDR1PaE{j1CVhB-rfgheIwrUe9xW4u{#I&kb%PpAV5)^o~=q)as|aFt-DLZvBavVkYW!*gaBuoiF>Llna?(3uBu`V5JHNS|0(okS3*#$VKzwVOUKm2vK1K{C5GwYvy?bj!?^la_R3W61s*4t-0%=s9)Wv^YdTY##4$Y7IEs+z3gL4e8)b?>;}%OkKPmK%27?`y$_NIGcaTosD4B*N!8V8y&eAM$A4NKALq{JjZP9QSf3&jUpHe{}XR}|3wl*QqA}J4fp}b^}`d`@Wap0;&W)~!tGS{8-o4t9N8e0W^nC{)};sDgYZHitMsmeCy#qNdAaXXC76NR}-j3X_rl;)xC^H41<ms)|T&fw@wQC`y1%1>#3OI`ZUMS>LJ)mz9xiYiW5;I%euCm%r7__T#YnZkV4PaFw6z2`)sjQEO(%aJ{nii=zNnpW5$%WuRGKDgdnG(;#7{_k>Bp|baN>@)S`@)YdBPE9mKP0`HE8BP^%nb{Ij;ZfpFRF-AoWWYASd$eY#wNwo-{?)QiC;wO7A6{Z~N7?bj_JnpSUyTIBQ@$^xI{Vb9w^Wq9$rdExKz)!0gh1=JMxRdhe!Ncvw4xIFZ{?<}pYElR*?kPhyR0Fnxqm-l{C3=d%}<B(xZt8=w#Qu6e(3^|?9X6MZ+qim_bPgwDx6E`%c<3xX7~G!fpF^^iYyC@P6&~Ba%KBt!gmQ#vgPJTT0#QZB2e?jS9k!JB&yW*3a8&U+_QBT5q_ME_e0SUWbLO?CHE#N4Hm)NU8nq05yL7>o>{__udr$H{HQoXHQ`UjBTeV#PWa&?I>&t(HC6Gd4~p0S3sgZIgM<v&<}vAC|A~VuIy$pGz1q81PBMXc{189rNm0q$0+_B))qUHk*CqT)g;xnH*!&$C*AUZ1^J`~G&o-y0sP@H2=7WG;f$v6vMfDMf2nIN{LasS(7LL03vhnD(g>5PhSO@CJ!0&nH&WqJVV!W1eyDNcJCN^YbXi%QS7M3A$D<*S(eTeaKOkD+RVd~gQ@1;s<s1Ab}FFf%IT_oN6n@s<Flh>eFWLuBqCOMTeru@SXrtY@;qxZriv#bxa)6Ve$q)$O1gS}naMq{To6jKnL_d(Nhp-uBIOo)aNQJ|ZmTI_hN3BkA7rBAsgt20gkroL(I1qY2B<4Be>u78#W&v*)K!jLcn^C+ckKf0jWTaCvdiC$^|eDiQ5(*Js{f#fKl9l^^KSxP9~b%!8~1y{SIY3h>M6`p{xo<O1o%&DOJUk$Gss-!u)^esK>H!;z=K|Q>++_G4CP<#2H!RbsqjqQ#QUI(+=-}?W34azO<l0N5f5whHU&wZi-Tl}<vPbP;pIti{93t{-bWH!N5%M<P+3Ev;8c+~35oq<H|)3V!FH(7c1WTiKrc1Sg7rMi*b+5rN)Xr4dovs=?dia|J&?kE@_1l=>h;L+60vVje6#sg2p@jY<4kd9v@>PG~wc;caf8}SrOWTIrkEiwTOY6v?4y|-;ii7)}UAjgv?5{TJ8;5r{X%JNg2#mJw<)|6#$(WB}*)HMmfVmE419zjY9lD?3c0?&#Q^r=XDcR<Ji_r6ZaoH~Iby~@H)>^v(n&+11IhW8m$25c}%=?Rm7OGwIqcKCK;9E6LgqiqWXD1e0_YMG*a&%+!v?EKjrNo*A@1_rXaN~EU~?k9#Wh3pJ^#`2EJ6txQ9oeN0DZdIt{P%xOLCq_gNx12-(#^MZDv<9}705d#asn+QGFsjGoAYUOjULFP*4zXDGJ$r|Fowk6G6C!GNNwWw2dmNe-x3zl*q6+Ov<v7l(p60do<*%d09GfGex$<`Ps~!ycoDLEUQh2Ne&|Vrq-9zLeYVEt#A-w&e3yeRuuFe3tD5Z_*M-jea2rQdMkDt|Rcv?Iqf0U@ARHGq(kvrUj++#~TOG&n3%ym&9G>Ei!rCWmpIP<y^Uq**w*G8l##-gK~TsM^63D!#(8#6RosKt*C>LR<lQS&k+QF5D^l}TusjINXw8KRi6NxFMdTq7zwd(O{_W23fKbpx>KV7kOdkCi!~(y(X&4d;NMJbK3)vRFOQtt}m_RGbQv0>qyUv5-qq@5~Rn4~UZEAsh;Y1_nEIz0P)~#lf476>##31^+(=uwuYhS-1sELkXDiX!~p*28yiM*<}l^;F*j{IZH;(<gtRD4E7!CB7VhgXH$%Qg2ZZ#@s;>cg!|;vx(G8J#T{=YUC-L@ZwC<$>qj6~6@*T7p@l|~GX60#gFA%%RQ&OBPVhB3o~fvV9VB|z_lPbGWs=TMLhFNrCGKzs1=(tNs%zz#Pn*OFI%E`Pe0xzCv(A{+a7_R_DY@^kFy}bcWK?3w6SF6N0095(urQW2A}@d|9+UYbNhy0~qUv;{Z3?vSuGF1*Vk1ipxrT-Eh8A?p_*u}t-8s%_k<HeR1)pYqv6N<R_k_IqMM}R-nY)>W@3wQLijPJ@Q%({k@a(Em3}(+~#W(KOY|G))o_;yCrCp#`%3WJ=CG>VROXcJDlQbaDjP?&_JTZB*N`5anySxg+ku~%{va`eUYI@%8gz=b9VacfEF#S5Ek2F|KmrQfa@#dubPbR;2iAG1l!^E+H;JJ@p_#xNbt#d|&8OmrSZ{SQqfwRxAnfDXr_#vNmSl9xP^t)5nI|CI%KS$)}B?<uAfz*Evrw>><jCZVT6!xEBlS&&4H>8Q}K|LM(2xAzsemMUV5=4fUiR&uhrm{pijj=Va3ZYlhsaQEhj7w@I#ApY~?Ga=AnVMf(p{H0yht^US(j$4wGKU%v8I@9_F9GKG$&jqkvBDzDIm6N(W(G1sHcd&!Dm{Dy^M1alOLg+Aj-wX&D52^Cb_e?8-T*n?w2lVxhZm0gx8|WP7Et5|JC5U!NK`bpp9fr&Av%GOsO|<{TQFVWUEz?@#9PjwuoIJqI?9{j(9i-PmKG=OGX0ERD~F>4@#4d}$8iZkfMR6nbfxXhpna$ck&_tY5-&bPfH(Y?B;Y_yIWf5g6yR;u7D8q{V&J9}uYPqU5Sq8}iqa_m7I%S0NoBW9(s6W(=<j@;5h9iNcg-hcBeY$n3|L;r!gOVuw9w-+b?w=WmZ<$8p3Iv4#N0?yI{I8`|6FpRgk^%q6Tk}^--={1yAxA-qSGge?B_P`aU2(eO<Npo2eS+DpaurZR^cmw=i@`*J#3x!$S3P~<2gIG)O~M{ObxVfL7IA{SpSFx4N=>}J-|MK{Ar52IErjGI5fmjZq8VD!d*5O*XYK;PcZGygQBQ0-e6_mu-_*dJ|@Rg`m1EzsQ6HUq3K(ps&xa#5k=QON8UN3F7YJE5NGTO=~59(N>Rb%lm16FuM9RIOkQnvY4Ah+E&!|7aS%`D73t~`c+=Hm0Z)EXJ?5^Sb=}Y+On`XxSfUsfAnQw4o(z}FH31X^hn|*n4XjcxrQ#+l#Ba}s#~=K*jHJs+9+sruEjoV%zp2<Ko5n!+t|H@OFa8>>Ket6mmx!3U{Q(Cz?RN=&7M43mZg^R>WsNB_61q8nb%k*EP^x5ihQ9cTae~%yk&jLMB{EY8;V9j33HAm$_eA`VIc1M5Y+aHo5Cye_vdKQ3JSX^6M4x661#5?co{DSsfdtJHF)g==i|w@PetB9E@?&0ZIU&d_NTbWG%cBc(HjUc6L@tlvlZe|Ms=4jaQQK_QH^~`vIWAx$KFW(if*UaUrAcSHhX&UGF-^ikKCZ{AGTh3QhBOj$BMUeC#z^wgT&&DtQ<QdhNq;KP9yvr6-<3~!zwjx*u$g-6>EAxTM=6u!Pc0*X;~ekNqkp;Q?1V}#A<(2ul5_Mm05cxd8Z~sfG3c}h{7}xLi%Qr*dOBw)ULvCK@o7cY7^dUL&`ObF2z!5piy@<)LI^aO;p7Ji?RO#`6A@h!HzyOA7k29&S3J!+cL0QN=2oUijIDdp<w6ILTd5vGhxCeN#L`EFqIxLCSruLG<!h|qX1<cU5L5-rk1Rz!ud%_Fe3dWe&}*Uu5&_AR;|g@30mnzULzTJ+kULiane3D&5G1D0qU|l6dcOsNamu2SW_a5GNvu+L#OD4+Mo4i(%5%5->T9>$j-Fh*#h!E-7;!NWCp)Bc`qDD)OmAl{R4<u493U-YWxkpjZlJsBBEo|jknBOR%mOz=I;Jv`9-92vKC^Zb=pUbB3miORmGxu^WD8B%P<sm{NeulQX2BWr;cpg}NW_LtV1y>yjnB#Ynj6zCsBwdLUoZo>c+RxaeMA|H;Hrq)`LCA82+=7#C>upiBu3i1B1;}H++0P!g4}sm|8IvP<!7ZIObbpMz~4LRmm$>S!PUqGJSpQrxrD10m!ER*j-xv|E#f4Ja>!p1l13k+tnx7Hqdo6Quz3*sKzIa5y)c#kN_m~?wB3+T^)WUtxvF(3wr-h`HI#2W&pZ%GHx~@5??%Fwe(ATlks#*uew_I73B-}C28fK5xZ!RVbOSb%q;adD5%Xp1p5Bx7n-nx$`rs0}Sca~~rcJGsCnV`Jbj&%PO2p@TB4$SM=AASS4yLeR3<98Y9<x$7+I?q8P{7kk@nP@OaRZH438|VofXXy%;UFG69Ss0xl^<_W1I??TEG-&!bnfX&F<1Zeoe4Y5rd<Q~e>PH^<_g4cgSim=k?2;*=deuF%H_unGTSwGCeg1IC8~HxWLl76FekRyGbb@QYPGVSJQ~kGFm8JE?d&Y5Rh9wrjkg+xev-l-HFkY%?D$$m9LrY+3FhNo%f=1CGU56tPa{IWdx9Y11bc4`#f0}c=;3;bG96ee^<fxNXjGi2&aYmd?9nQVfVI;nb7=bVq%C1k{SDmnKKxyFr#XpOA=7;}95TSJpND6b6Sm&FT#$!|#GnI*WJL`3a54eD+02D(o#`^S+9@~!%cj~vKmc?dXb*ite_}W;rWnk=x37XepZ8b-*bUmo!0p}0wbRx#VciHl@}yWay*_{n=^l#_ZX^o@K|sNft7{DA9@JR?dEB=$CO~nu+9q=zLwI0Pa}9bb^m;@99xt^z4*LvM{ak!w*-p~9y3dY`0=km*u<ntI-u#*HkId53%`Ld8i<W_0m%$$vUCtS14O(`EhtL1h;|#4)r*tntR3f$De%z49q}&<!x<&>FzVWn{nekVzOWW`^mlv+vNEVtd?)ZQW6e5PB5KNvwL~*UP^E)NP5|#~J!<t?YfB1>fmB~-?dAZ?&JW<4g5@>OjffS)QlSUQ~VB!BD5&Yb($dZYQqwhlm2p#Q2CMyV_89eBBCul7T1u{aEf}0u}n#rZgVLd6Uo-Z3xIkU)4*v|uHZZgF>(Ym%FX;zue8(5_{4_<u>R8ugf28#mZc6}{>X(f+18HM8!yz8Z1oWk31v<^Ft#<OUsT-S`VFv{lR9KB}#Z{Eh|^&v9ytG7Y)kIuNJ+=vm4KlGZSueDVpy!s7LT=X^eiFX-0-Fn33CadsJ@G)ZcPY>eqXbC-lSr@EWfv#AUr_nPZAUc*mb+??I3sD|h6}rKLl{9E+ID@#yE%Qj{ABu*l<yWS9=yc@NayNL?K~}x_B_<~0Bz977yW69Z%vV$-SA;X2y;p2BNTg`buQ{UjaC{Y?ZpN^Ju)l#!1LwnCGp>OWiXC3rn&uTiC&GeZDI_8Q>va4{rrS(G?E2^<f1~+HbH>vuyksvzD<%WL9$oI80w3r>x+FNDRVB6ZAfNv}RDi}652)5{VHQT`_?~z08q+;--gzzw&ntr^n&+A)uTw+gv5m^x0JyhYQ3PZVhMkRJ`g3}+5j}aYqhUmwvGPw(9vm+-dd0YNWmd|UP&;5(3V3Gwc|A2<QNA8W#XCg6G8lkP@9|CXcxj%8la8fiYsB%gV2X<~i>#DVFvVybEBWbpiiq;dn**#;333sn4scZ0TxL%PAkEcKXF7mEd7KPBM@I9MwRBv@WuF-h6c<3E2)U1paL<fGLylBA9KlZg;u|3E*T@%)&m9~K+l)5mahMuw&2wu3L^a3fs9k2@y$t}y;?O8zyhnkPzwW=p$g%ZSR9Xg*hA==6%m9S;&jhHq@0Or_4!>aM>&fX<yb&UJ4XldwB_sMarg2hUWDN$Fh6xz`yLu7WvT6|;?y9Vbi&snYod_eXc?rFrs-0(P+_D(c15$TUId|fAw?j|<*Xzz6s)BNaHc<6XJkfoKFy1fHW#ICOCK2LaKH=(vh-6NYCkMa}eCG}hYI|aj539{jlH`Vd0`EWzIb|Y&BkH1JnVC}Y!e@wxFFPp1RF@&}lh{d>LU8uc07<xANa!m?<w0=iXPT0~JOylpmFmWoN;W@;;z8Ynx(EydpHa?(-^K->T@Z@w&~8rlD=ag?Lp`H++-tn|<*}5}nlf?9xD`J4+MED_weV+SF!KrI%EQE9%Y;i@=-8Peh%E#O_Sts2B4IbgY9n&xx`qiU0&AL8Y<9d744_jQb2*-VsjzZoe@p}m9>y$G$$`{r^E4Vnm0&su`DLhq4xs;Vl#1X&vCF04(iDdqW0GYvTzU3UZDzoJ9dyUMxj+HqfH`)IC`zFU<$Enr!InbM|Dl^sLD|723=q1W(z+v7oepdTMpb-m*6n!!%aHZuG?Bmyf3C$1u3skb(PVK((INLQ4Yx`tsF$HQjmUyic0??i1AP6WKYtF8V*3Hel0>g~e}=VY#K7c>7({?_63%?8%;LIVMyzgZ9m+2uoCf1mda^zSk6<>AGDdA8HHSs{nX#1pFpt>=mifOPEnqt!f@X1Tws@DPfU0i94E_wH!Yc$Rq|aMU95k=-2%MlkVZ2EVQLg8*i*BV=MlRU)rCO#%U2Z$3`3b!VhHNW=A+rm4s64a7_}tnW3>xM}dYX&UCIv?NIz-(VNGqT%4FQZA;}xS@I#jJi^E9#hTv6FZkWy(m$3Ems9T?I+2`?OZ_pYVlA>X+Mla%bN4c!$g_-3~%L5~R$;{{elDY?}`!DyJ0y2%^I(_&u;K5~{4ud8ZAt*txm=<EIERXK39nHAWO4<;AXT!%3jpXqo3b4dP?Ei&jc6Aqsnzsagx_J&Q5Rokm;_1C1)vt>yuZrDTe=iywOA(5Y+(yhass@UuL6~OjWGnqO`-_wseU-~q)7L(qRQTJhDM0PyTRkmnT=vk*&(P+*KS!in@N+KcaPu%KCdzL=>Q>681@R{wOO1GtZ4RZ&~pVU|;oR@Bs@4t^}cHh^6B}u$h)_?!vk+h;j0d!b4qn1a3bS<Uatjk4qBV+xO3gaj?16K(ZeP#`!c~N+Wj;SD!?p@fH4ZPv9PDMxgVh}`|$|`9frPel{1uv7?u<TUe1!JS;A}?p<St{%xNb!|G>%3x9rP-9^0gLWy9U`qKmkG=Owb_4IYNz>i7^CQU<rQW-hc0gsa%twy02f0-BNL%|Y>+wzw9*W69J2Lebh8*TVK&w=I#C+@l%{g5P#wUgelP_F7CTs3waYuM{wmzm2F8yrfT6Fbbu}A_cI*~PH8Q6rke-)=$X$9XGMXjiA>8^^G)&R|6$t^K07b3^<Ln$!f;%$SM1VrYd!)_5E1yt_53JjsKw+;;g$oXqm=%Q!V)&%DLYMMm;2ib?%4j+}5#8te(6lQ?{A39<SAq$6qB?pV+p7T&_Hf|oTcBh|V2Gh1(*S*>uGZQ-7-&*`pDjNlckbne&hCg;(XAbx_A)j`)ZIv+jh9<L#7U4L-g4FzfV=4R*xo^!rW3&iej0gi`WDsfIvjLUu8vhCQ!~izzOVqk1co!!#KjgOZ<AyF=nir~p)<yh;O&vqXH|J1)?3Raf}%)1WzN&+mpF{u!S$;Vhy^Slu`YGcOn}0;bRDcnaNU37)i^>CL|&%tusFO(5?JYd54PBvxZ~imfo~cuVt7_})O<1}*=Gz2lDgPdAUnPHN?E%^4k(OWo_%XcH6sOJ=(Pqgh(L>Iqta5*B~OsF)|JgfnoG~{J34;#q8B%>1ha)ND?Gsz67~g-+eIn@EP+H-%F@dr<xK;~l?i&K$%EYuOpMcH4^S;@G;}drSivMYu@~ParVL&+QM75q$^TQOxE8tMJh_up0WI3=uIC@fF|WFCp^V&tL~Acfa)|!W9Sm8{yunx>?7bW_^tU%ig%-^)e8H$;(mCuxd@+gQswBengZ71q{3(JBMJD7n(^#hQ>Opugw_(wHYT8m^CHfsHIiqMs(&de!Syb^H8hWYF?6l(4!Ov4q6r_ui?<h#^a+T;+MQ?#_r9Tz~guzEC>MUQ9^5nW&eyCjSMrl3tXoDlfF%q}JD=zzKx~i0jKCW1kyqT;l=M0YT_~Q&Qp(ph%O3JNF`iSwXX)#j+?1D=SNIJtNb%Q=jbBx2DdmwzH4thnwNG<$g{}N&zxCxF)ZP-9J>?i&SP>#6s3&QqK5Eg<Sz{6%eObu~KzB$N-GG;YAfG3A$t)91nEM{F1CVJkm{lFX~y>>X3LoDL;vVqdM$$%3Z><zqg<`Cas&XD{+XBe*b!pi*{y&=xO%Qsxd@3LHT12A@Jj36DLOmO<e!RJAX_tn_FA<0Pc_tQzabnfIrl3=ngAf$Ow`%97~6+cvejBsmHrK6c9Dh5QrI&@<dHZfrzzto|wDV>wz0^Ot}09IwyqS$V8u{<YzESTQ%O_I}sXa&Ed=M5|LR?vE((f1u`f{SDOfpN)Yt1bmY`$^KEytRe{Oots{DC;<%GbhX9uk?2g>#=ooiQJCT473fBGkI*53Gi;{r>D-4bgQ-wIuM#+#yo(@KrL3O4h5b?E*@4)P`fQ6gFcKs&@X~~nW!GqUAI4ZM{G0ZpFF12i%SoXkegdW+prP5v8s`tb1Dte#^mM4#0NIJ<VD`U7+52{g-^_0Tk`WPIm-qv0X_Tr#{!sCBm(Zyah+ja=<AFYw<fS6iRBQXgXB+a$L2_M>QpIVP!^YuFVbBe2dBmlHR#(<`LT-g2AA$$`je@=B}>?VjYrYp+TKTAp0grD0+T}YKbgfrG@>ed*+#mHDXbCDblBT9k^HSXTvi)5<7W=T+pP$GSXNpL%w;#V5i7Nu+r?vVw>mi)oVfXwdJZQxkQUu?^2nOzxvOAoses5nlE|$jqIFZ(9B3;`VZwp<c}#J)z>R%-{*pE10Zv@{u3<9-a%I*cF{LycUht78V<V7Jh=nx}u5{=L>h>S*!mC{<x<3+TJM&@WeC5VM&Z2E0-Dnjqyx38FS33KJ4!FTG7Si;^Sc$TsB?XtEMqBV_kjY!Ax=alqO6A%@_M`E>cMB(`aKBfsUMiKweKc@BKbwg^qJmo(QYs-q93^IO89Dw40-c(o8`}vKjCc^sq6$vykTwf-GRzcc1@+e$#b~j*H9X?<I<2+_BD4Ei;I|(Q<a;~M&zcmArHi9aqDEH!slsVN5PGM|QJYxH1TRGvN30!#i+?@Tk)!1`2sLn){=CO&Rmd`X+%de%$xlq@JHY`z01_iWt;_WXoug|axFXuB=my!VJ8v8xACB}+n;6{tZC?Wmz{rCN`F#A@3K&<)mwN$2aQmTBBSdnJ1(tlrH)ZB;5Zvg<3Soeag=Ij%!Y)E)V^YJ&k(x*Vt2fq^q0{dHFB3-kj6VPyexWDK!1WLN!?ldM^#_A5*vw=Rc%rCD`uSO+k+ZD|(1Pat2!jW3kK+&hO&!$~fH@JWDiOJ(?AYz*4uOF_eh5<AwqLGpW3S$$6$jU-1=<zS1(HYEQg@bDkg=+jwgRi^LYT|KPDN={ecVAG$7pk6hHXt*)3qgI-W5ApfLZMT^4nS|Qbq2L(M4vLt&JaJj#10;BJk3GSGmn;`NOXa8A3=>8Ow3<Uh!(Ce9P!il+BY{qiEz>DxNOH3~>&yIkpWR<qpqo)6fSHTZ?pDpnii&$Zir_BNQbA>D&6DqAPy2DzVo{dLXE-@8?z0&8@p^jw2m@wXT%-c4}BnljkS?WdROOU?EtHHkd(Yr2M1#40#Qxj6V_!VPA_tYZC}Fxt>3&?+=f4UC-w^<`ng%HB;XH9is5J<<6+&2qNmb87VRLROzIie~{pAh!aI2jqwm-dwzoHijrBZJA9W10R&za>sV~eH;v`2<mL%thBs(BBB0DC2`4}a-opq}PFzqAX+iNcXsB7T0HLu5wm|>WO5~9;cAa1n4Jj51M8nm5VZ1_v<8d)iAXAHn`uLhW=xOAI>%fC-!>ze}k8k{D1m`L&8(lXIf+YWS$w_}Aq2i}Nff$CjU_}g4D}GhWn%r-#h92OT&Y105nkd<aF{MSa=cSRYXysc=CzDfxlBEk%%SbN6$Hn^-@%E-YsJousSX{>Iq-m)hze!t8n21%ZDV{>>WZ#s`@G&t-xAZPg?J5s@#rzSb(trcy{mNC8l<6i$utpj-!EYWfS5JMK5x`Iyy{=6#l$zb#GdLO{L)pNJiF>8M;}VFNp-EVMYTmRzNl;%g7-sC)r5m8YIlzA$A!VZ?w;#e6w55oUi6h1{L)_M~e%O^|WheGe*pEW!TT+;$zK}6mFro{idP}QEj4XLjCw0PPq}=x=9J(p3TXJ@xy#L1c*T5HqJrc^;(uqeIRv5pkwp?&;F7b&KjZ1A?h=^vMcjAIuGu^A~FNovc`5vDtBNvcKsjTPHv%CI()FjqRqcq#f-WtmBP#`pCu)VGcR?+_~yiIna3_Pla+3WFw8psnyb*_dZZgij5-+uR)h%J;ffqpqRW<6{7xqdl0)h+f=RqhsoYgBRXKn_q!1Pl0E>e>FC{lZ9yUV%U;62)&mRwpkp+5u^{7I(=$Z|`=%p|JCKqwZ~+@R8RE1abKKCcF>Eswa$u(=}6Ov|t6D67}jDB1L_p4EQFIDE@~XdCZ{hNg`#jfS@4A0j2n9iLcv=9|x)D`p7Sz`%lKy5+YdWX@r|}AGiJUOAK)N@oc=r2?@mPo!-aLvG)k8bR>(}saENv=$srQSJ5h8nnNf$dco$zH2QC$UfEy5jzfGgvL)(7tXWd2Oy#RAOKDm<vSq%MFpg*^j%gg2vp4m*N%tC<kSl>86Qj^~;wt4b1WW@1T;Tx5{=_=)blV1~G*uLCi5#h+!#P=jCNyH)pI>}XoW!?18LsXI_%y$LZxMDlTG`z@Wt!|Hlc6q$#o>ikDy;yq0JQ*>2gDm%)8$*wx~w0#QQ46)x_9aayDLwoTxIkbp@sf#*C@?)r<AKi4}fZZnc01TNlO`S#m#ZAdR>Xk>58;RJsBjw^Ue<dJr*hmGRk;u+=zQt4WmGzUY=`KYa3g)Cyb7Av6K@9H3q^kAPPYgdlNeC+R<YEGb@hcKo?f`MV8lviAf{|S>%GpC-ketwT=?axuX@YzPh855mY@4DiUwoCjVlt*Il<8EG_&QeYjWg%~0{HB#eIDYhrRaD&Jm7lQid$6lU&upg=fAN=18CNg(OO=C^$MQ@X^qnJ-h`gsfZ;DMeP<^1Dy7!^`T>{lHI^QBsO37JibR^jfxUDK9A1dQ9WrDr7@lX)z2cET|y8s~0O)xy0U1|Mx!wWEKYvu8fFB0S^NnlZ{{X`@AGQz0nFuC3()s^q<PF@CA=3L;y2T0X)F<J)WFM6IH!qCdSX92X5*4R`-;^CMj3<xfqiUx6C@yQ|i3Nm^JQL!fOekoIub70)-x5DouJ0E%7_7`{i}V_pY;^_^MA8gBJ8)EVbcvEjTTlm&cOu@_Sug#j|#o5Y(PS*7)HSf*lUQPH0MaWj_mkNDM^|-UGm$DAM_i@RAsG7<v@7V!@A(4s{~;qwDTJII*r+X{Fc<A>aDTf2I+Hv@$Y5B1H%hCEy)x+XgqdokZX`W>!JLa1T_A^=1MF5SZw!la)Tg9407x&S3t4BL)pPanFx2v5cESeZIccps+J$mf1{ZR%#~3u^qXB{(P#jShkU%+31;#hDQ0B>~N;0wout7gd%Xh%BkrN-8{`;8$KkQ7%QcglZh!xs9VlIg|Ts@XWxlf-B6ohoktOAMx<dFmf5Q5B#=l%^6`E<6PrU@YC3A@j(yu%w+L!8b0q~gGJ;~G!;P*+juTXmm?pbyQR54Wv8ViBOe|bfslr8&uslOh9Eqd6R9MPsX+Z;MM52<$Q-K%}(?E@UylfTeRZ&qr9eg9jkKx3d<7YDow&S}*(FIk$FK_75xIsb&^%A7cMpU`$!gAI(&U5gVc^CwPFA0Y71iX^X@|Kb!z48p3(SA>faMwH{bUd~yz^Kvd)e?UB#KtxVvn0n_oJLHbFwy9&A1GUbJ~8ggV=GA|85l-ju6i<p^yQMj4UbyqcjVW|apFjDlXA|TNON*6_MgU7*xGr;Ft>NLu!!-rOax+7I?r%a4)U_1CJOoqk+G2tGiIpp5nLex5e8%yPhYCZ3O$p`2rEJCsvAQsmQx9UM`LriH*M0V1n9k(G!nOFB~(Xp`J0!NSo2ni2n81<lF9;5)K$I~s0AQ`q2a2!lqj!0g&-uA<Z0+31IGS!f-?XxW~Vj+;+f1B!^zM&Kf*@jg!)DxIlTbA0f0VNr*B~d0|BS<j=odEV94PII@2EGmhj?ROFJVl>lCC6>5R{qpN#O`%q2kEcIpL7%UZy}sCYe6)gTDwGe!J5BA^5#XeyPJh0*ZLmtbmQ#7{{VHYXb#AyD=7*67sRKoDtcwWbz3su+Uo3ei?Eb-ucTTU=yGhgt-x0I^FI{~T<c5EF3JUT1EbP$yXJCDV*KU<bXA<YfsVW#mv?6T}L_P&9QG5z(5=fV%+EAY~$ZeWUd9z#sGldH63`ZRX&+ls&1lR4PoHst2HJICPgw)y%BB8$*FG?Gx<j2*i@`K`dWl?s!jUUTOx!=ecCgkV-e!DITY*!Kw7$A3t2lFqx7rs34%~oqt&6Ra-PEXL>N=kvmn$bg2S_1NwnQlga+$mJ9URF^H`d%h*B>#-G4LGVKs>y#%pC0T_>zW{g<MJI#47v0n7p`s8yVDN@eKDWt&MfT;#NaJrAWv*}QYraJ9b&#I=9HEDn;L{HBTD$c+)J4agH2V_W5mUos^i;*w3cZ7s}7vv$ciSd~ql;wlq69~!drqAC-tN?t%+6JAeDt-zez6n(a#U(8++VKZvf<$i>+@fM5G=5-gR#+&k%EW?`VGGE511<*m=gvj2hb*0CZ?|C#R&8Fm&Jj*h!MGv~<JI%#4FpCx^+W4JR*sCQ=r*0$p2u&#Y^m~_jTnP&r{0Gq;VA1h(7r#t2WrQhG8k#Qh2f7&B1Y6CCa)`{S!d3)(k#sbSG`jx!z&-CIVr0~xuw=2Yrq(MMgdNpz({;533tG9)0Rq1zTAx`!p}<@>*~?my;p*N6vqg?6SJzD-0A#LLs{`G0<y85!(vy2)H-P66o^{{>wyMflw54?+W*2T6Boc{&M-ttc`jT#fLZ;c@yC)nosTU;Ia*ix0smWub2SQruFHQ5qn5}c03S=a<8XQ2(hWe3)>tM>x;Yb81G8Jia@!!2j`j912iQ~hGVBUQ{cVj#^|gv`Q;fu6N?X*8CoNpn4Q@>PUIFB>hCB2dGwl?W=79F|HrUilYFHsroT1GTIjoBu$alR7e+GbASNEDCP0^=O=%8L<@Wes7>a1##lb^D>c}0S@MQ*Y?`{IQ%oC>O2TnCf3d)d_E4IsUhhA7$q=r{vr{hlnT9;2o%GarEWKPmwGUX(>HP8jw$a)Eqje%38k1i1^lF^7)97C_S<qO+&&Rhy@Q7-6w$vkQ`RhfbgRBti$gdriD1%Au6f3VrJyuX={q*G(Lduwbef)K{iJD4#w#r)``=yO*JK>SK$!qccWCByM+bjY9a?{AqG%gAC-HtLI#*ktW(R@7=eKOb04oQpIsap+h%4gXIpC#~{;}br_rg5fbcfH~q*0tCQ>Cy;vM9vJom{q%YnWCes#b$lxWk#!a0-jd&9Yfj2_{9yq<+$C3fE&Yn?l{y(E3B`{P_<nd2Tu9nY`HOTOYvu=T$$E^V>39w|n$1Nj}WrVNQ6(zgeaXutxY4F!lwo~_gkGEn67s@8d60nPNL8GIG4<x$BviN_EBF@bM0x6G!jLiJmq19kKd*h()EJRh}&<6DC60ay?>|ql`%|2sKA{6tY1_k($0D3t1l(R;%HR0Qrp2(yRrZ?b!f($76CmlAHWT`&=bhl4nB2|@Anw5+q%Cx+rJMU;SZ&DsjCa~b?@X@jO0Yww+5-Bep7(>$2^C<$sZrVDKudgb=_HKnFF@!%gmPjDXGS&IZjgG{HLn8xG5T=S8!`x7Co9FSrC@7$+b=*}ox?Rg>dRbA-x(;QBtx!?|ZapK@T{^Lw2iEvDG#YrY)cUr`IXJ>t*8r4tXT$!FHy;N+`Gy4Gkh~JTClxJPj01KiP7#0^qNsa63Jw|lll#B{%xn^QI$NY_VTHpZRvC!@6wK>}P0>G{8%Zd>iV~VV9vt&UFs&&Q9w=ha@_|4>1Gi3XE3bj8B5Sz$PR$Et(kTk;z&3|s9vEI#j|m^d#Y$i4y8NeH8Ux5GYy^a|@_xj&N&Z;ThRd!kLX;`k<s>x?Y#dHG<?osRgB!e`@%FCgCZWEO`6CXZS-bhQ>HY*@PJ;p{`i_2@Zht?ESyvn@+0#&W_3@UCbS1s?oX*`al6S#*j=-VTCoF|K%67N3CN$P3xL%<zX<{DADVy0t|M3ofi#ug>;pzWbE&N0Qe?^_4a}~<-D2MZik7YPVm_|Sbz{Q6^Yk<I*4dR9e_w?yJJNh#!p*dhH180=90!9hHnMX6=dYypV?s4Aw(2v4l`AdrRfK}+h&-iy<UFJ@#Fm%5i&orgMDBB@(A>xobT3Z2szVu!y8TD^%sXWK6cxlic3dxOlbiv3ah^v1Z3cwdL51#^;cOmSio`6ya=vM>(cQ!#l!U^a!_Cf;F2s5+B|J;{Jy866zCGa(2{ZVU5`<dJMgeEI1{Ww8)!OEs4b0<^n&ikMUorkG+XW3YakpkVyE0;K_e?m?h9(9Ghc0&v4n$Za><}Gw;OQKR2$0t{cFKHE%wpFm(Nj2K}+<LkdV?=$*H*_hBf@0yoYS+&uPpNn<dMp2rS&{5#nqj_D%!fkE2puClPqRkiABkhyiFreQ6HEMkUy7II4cm=4WQ@l&_TKGNMcF*zML_PyRYj?xSH_Uru>0|a@dArDn2|^_P?JM&7TdG`ebP`)9#5+1LEX&|G7Q$~&e;?!Gh!k+nZWd~U_Xu6(Pgi*)$hQ=vC4w^%kEA)z9&-IF^D4=+@8WY(I{2zFpr<-b>4(4fi*pZ<RP+R(<4CdmQ>WNO@tbDM@sT+TcK9n1WTahO<^xSWl%3;0t<ei>LC&3HfK!IM^|PRj@NXdARm^g)Oi3}PXpP<J$pFXOM~5EujqE><H{tS^6`d8BJdZm>O@Dt4S<i5;U!sHE2SnJkCGfcpWUsrR>=`{gNBxD(ill&D(TW!5h-B7KVT#zFDQEfqN6lh5?71(h=GWZUe)|>Z8(#OTINCE$4DbWhPjWoH9?fB>}pFS-I}ojVJsKH9M`raNluYS@8VXBd9TLUgW+i4@wG(Oz?U3?V{dg3eb!~oY>b5Hp%Dg!ZWwqfFNtWP%uBH*leDhN)!*@j98N;w%^JvYRW@UWDyH=8misg~ED<sW4fe0h;3SR8q<MZefM_*iKEtNv3P*Jmw6v_PB~-?t?pUsrEK;YI0Jp-(Zd2s2SL+PeOTA`zfedgbfC_-;^EIifSD30+JrRT>*-Ipl156Ac|GXJ6%oDiF#Uqdx_cW1)jx@s1t90@UY=@G9EfHYioV9O7Q+o@Z$>l5(A<Fw9G3Y(P;EJ_=aDceMC@<u%w(o!Smo(-;LDNwjtcj2K4hW%d-II<zv75*8FBfR2oUl<xBA%su(y|C^#-HZIJ(XxD$V4y=4oOy%m-c<g#F~ZpuqwamzAMx%lFSYPN4s)V+HO^o(do;}#tAvrM|G^<(~SwiG7G}H2?}I{Rz&t#eRA|fK)NqV*J22|?ZI^bg%~)E(3hOl-oY2F#E4k?@Nq3-ZIpY7D_9Rom9STv41*1U=1keuGB-rhrkA`CHxgk?qng&QN-zc2Ls_0|xM2lfQ$ORxzO(;yc~3Ncz@X3pRVfWDHthj*=4tfwB^DZ$#5thQXvT*<kd>-f^-4JkuavkARNX)GPZd8|bf?!}R^Ljpp3z_eK{YhvjiP!6rX)jCl0iSu?i$vTMp;*Y3eFe>ER5`bf#%s!#g(F|hjUO~ij<?b`0Ox6d2%5oFn)tq7o&`BRSy7PzPk<QI;nNZpne$=xS@2%4rMO9Vz5BA8-dN6r$kGoso1dYT>hC9q}HjPsU0eP7MU>_^E-AO`0F$D(e`!H4>znPrfN=|b6HRy8x!<3G0>*A(*a3Mlg8?Akz(|iQO0pkVhtipe#Fy53xyr(&X9QU-ZRsx2NqCG?#nXD!DH9482oBZ>j8?<Gigfl+K%&HB6sV{YHWuY$S2kOr3R(L4BR#tb+T8LE>mk;Y5APhy{aAe$X`FRnT+zg?Xk;Xs$>b$djCWkj3(eT+-RHlhZXW9;yqv9Amxq1!^T+J*}9*(nvk%OtYoRn4`)jBgC7baL(stpCi#P?E%jBwt=)a|2v#OsTp!aaW$=GD2ro`Kz_k_iAS{EA0r!aMuv>{Zm5_#8aQ<igV`r{^gk?(4L-ia5;3KaWUlZcxJJeqFBP44C{7R}X?$RaDBf(j9Y7r5P)SygfE0rzhmp7^N#>H4uGo%Kfk~H03i-*<2r_6{=A<uVj$|>>j?}l*AuZZz^HH%wtAztrvVF<0>CdrJVJ1pSobfS{p&#NjDiS`u@XR$4aqhYFyXey(1|E*;+eqcu9hA9#)ntL4<6qZ<_s5a9>!ONXm%_+tWYr{dd#YQYFoO%ksdCkxi{<$B73Q873S~W)&s(+cgzCXMKxn7)ru41026S!31?&oY(W876u7f$eo&M(8&zfN`aghnridVLDWNh|I*ffQ{YKGmvg=9hHL1Coa%XEe)Ye}GnQl7+NGi;39GdV;6vJt;g0WLod`Vp#L4riH$ib=3>Ne|~vnysXoYs&jRmvCp@vH1tmyq6<+NThSrfK;RD~z{x;8XAXw|#qN}4^sunU^zs#kTOo(oY^+1by&#9Ql@~4H2GOSND6Qtbf4Ei=<wL_s%Nv-&)cMEOZ)Oy&t(QV$SEw8Nj4!7^7jD9%40n5Yo*g3SP4!swtA=-4BQu?8E`EHrJ&Hl68kV3*^|F?aY?u+`TTodee&?@Xnuo2LlLbM-@D(30_KxDVWx`G)LKHUBcyKkY^uv+iR~OFq3*d$`Q!W(9<-IvG0~oP@lVP|s2Rcv3GHYdvpB9~wXcqonPSaLJm>BFa#g(^Se?`txpTHR6X0o25Zh(4ijyOxax_)ApN^wrh6VPZy$W0N*2h1_{eevwlt(1iFTg+^)Nb!WG3CezUCYRqPBp5enqOBS+P%+FsvsMia>kr4JdKIwXsfpqFquy>1zp_y582F|qV^p+g{1n*&RC-`E%WF(M@C=Ny{R<z`|3C1}F{M*=3c@Y}1(N>Ed149Y=Y#AsWK&rH%lk<@LeZuMq*ZNU)?;^MJ$V6NhIM!6BuosqmF~7OqbbGKbrUXJWa#t6ZM;s{!XRDi@-OZJxHbD%w?&Uxx7|Wp<vHiK#o3WUiLtWep)$=Rn8pNjey}>2veTOEA5HlR;9|j72JvM6iWt&VPv@ZNt4!(dA6cA+6D$SHD;&LaxzUP^JgrB^q-ywXgaoGnY;;z-cF((Uz7taqiBcQkBzKs*FXxIFrEUjxHujXh6zl=&7Z$m&9i0N*OaC>kF0uL7WLrcjkfkmhr<W`l%P~ljkC^E!drF2h^A~aF7kze?t08bfp*c)<A4b}}c(Z`MgRYyyRJZ>J%NmX@xF9`QKOE-pnHtfT$a4+Q+BQFvpPb;M9=_OP!jEyNC>8+CVj3j?MOLx_wv8{SxojKd_QR)XMX5p8L(bNZt=kg;=u#jc7)#$&`4jK=V0j6&*$SNBd0g|y{A-W>Kz(l(15WuaZ?G*v!x&`p89I44#?(?iAj)0BNwz8=4k_oPn!0&O*h2YQXHr>8OP{WmBk4<v=}F5dE_{J13*i;x?8O~?yI(1_dtR5S!FOU?p!QW}HCZ+P%;y?D@i@O+xXTd);FCOp^zvLuhiT;5QsVA*0}gA7IO*A^W+!bmob>%#=;a!}Z~t)H5;pN{F_TVZ&D!!P$=gTt-A}4eP5v$1k6{c7jborVq|c@ve4l@K_ISc!;TT2R;X3QJML2S<Bmw51f}bR(^!Q=8MYY_XNEf_eyaDY5(h}6q3pFSWi9{b<wf@V^^dG-&?3pkJ<S%jc44i?>N!#u90I5d~XVeCVz-JLQ%0s10=M!K`gpqQL1<4W;I+8O8WUDU$I%sFpFgZq0;HTgulNovhGy&^-f?oz)4cYVe>1<_)M?uJag5Y*?$)qRX2uA#EE(*QCdmA5}HYJdVsdoIKxMx#Lp=(38hRV(`d;(4bA3D9BjllPk`17#_#9~5_@CUs<XJ{bW?_>X?5Ci?+cl{QdPvoGFaT}F^iCXE9R1U%hg0-AHucK#U=Kx7+8qkMFHqNx-!Ta@pAtSd56u={KEr2o=sX*`Wzkq+r{3KRNvN)q2V58M}v4*n`ZivdtN~-2JEHG1<U`F9r*plIqnxv9TL>VUiWF2OKEl&t`Exww~Jx6kQf7DRRh7qx4SML*qI%35No~abF=@Z446O3;sJ-l3cU9>tK`Y+#8AyhKcpTM#vD>6A$6<99s`IPbCPc#583jOLh7?YpEwKDb&$=70##@DWX#n-qQS11_8G1is)AhETK$L-Elv-L6y3hKBEg<yyDMwz_rL%#^{?>dXXn#`*`5ei;Bulcz%oYE`-k5n$ph!_l!#tpyRkf{NORF_sN$m4|1J>xO-TAuBa&&`ir06EK4Q0$JtMg!p@{rf6j7>Zz5A<2-vPeOp1<CI~e;w<gdGY;F0&pR^KA0oEQJBNV<%N|ZM9&RKVj~_Aaq&C{oJB_jRV?Y@nkdr*;ic48#S9)7I0<wzE{<UMvhNWTSGL<&@W|tO=8$-rejy|GV58q}wFbtg;RlbHs4N+=}D4?}!;r)<Y>CX|oOU$BC#MLexT$<9}!d<-S2#x}y+C8dGAh-I|qVM0RvEVcdi|(!E0}XC1Gqsk#aF%b|662>sswKFIu94^yqpM+caCS7AJz$jH%u?|ZYp3TGx*VwPdyw3$j--;nXj@UFgLjC)HzJ5#O5poWO%uOdZjU&_sq%Vvd|_1hWAUAXMRPfvoD#Z{xEJCEbVT{s<+J_3rY}N$FooxDmSUB_JqH)@2yTmL?2(_7n*i$h4NG`eq(4UQ_}j7ZT_DScv>RWt+_-4!CO6p-RlG4A%yRvX1-=x31oBC6JE%Jcxqu@Z4$%W9fsi#24oxvaattK<zcKtl5+6^)^k)H$uN!!j<a6$m#R89>15Z=>x~-dbZgKNp_d%=6jFvH7HwTZG5xQxyq!GMP7^_ho3v@8MH=w~ly;cg<=vV*1=O8bd%xqM6K+$fI6V;<HrYpdKHaCnxfN8VETt#)YA~b?P8leG3!C=8rI-~+#l2;!w*HHpn3CC1~kx*=^X@?WJguiux1fl~vzKV%P@RC(}Dh|-EZLz$jGr;Q7|GO>?@5&mls}-(At$kmf^c(Wd3b63QPW)p={^9gd{^7popLAV8B0Uf^vJdoTLl1Q|M9Ab(c86nSl5*=#K`{TjagEtFmwL{oA;`QV@Yj_wjKMS2>iKdl)@@xe#gIPLB&I}66=6cCypWyJHz)K)T_!qAIJ4%sZcu<_fr_K&eBP)z<ySi2+FdK~0P~t9=!kxL6##qqI4(6%*LFc`)7YNaT2mgZ<jq^L4c(bff=uA*kJ}X6ndD4SIIou=-u3D{aAMth_c|Jz`B75r!mA+J#08@cR)k+;n(+WOtXcNbzB38KoP<nYfWTdB#6M_u@9oBs-@w*=o_+ADEjH|L&2((Bv0`j1rfahn8|S`>(Fcu99zOtRZ0d7ViEh)<0-$UQ@=^+U!<7%OTMk2}v9Z=k#@5>IO{rxedp(nDFBCd3vCd3Nk&&h<&<y)*272Bnt6<L0tM2XbhG>ZLn|N<Uc*YP-wUGSkmd$8;SA2~+fuuGLDo0lcNphGA)c!C=IDz2Xsw=M*GSJ!+GN+jsMs|?576oDT>QWcydx_NdAcMR_igQQu8@>xkejZScd|A|?)LK;}U+E^pRj?$lm;mV#aEHXChgH{VyQ(G+IzJUMxi+TlBb$i+-#l((0b?8eUm%y4YqkOe)RUFRK<EwwdRizHqO}4fD+tFsojK-d;rkAz%oKv>i(SEa-V7%gudwu{uBo+Z4X`}90jfjb4K&ambpT(8g?K3E_$FF9RRt2-^JLJE056<e__+}<v(0v3x4os5GLgDnu=hJFyx=MZ@e9}h%>c{*KQ#yC-&H&2fFIw}($B<sf)S#?01w^Fc*w_dA{Hl_;1u(YeE8;z3rQM*-2DgK)yKNm^JUmv5`r}W2|*8hUF%QHuF7G2BubDOUF%GkZV%5!sb>Ys&7z<V?~#6{ebUl0>+F~M>wRjJbmToZqiTF=y)!!Fl%}Gk9bN0E>`s$bjjp?iV#(%9(5gohfb<WC2A#6>ES(}O)NdSxW<o<+?z|Q+D(0$}t?NqHTc@!%x}=y?e)IM{#NiQn7~nx;6<wmy@v0)0D;{;TthSO;baXlf)?TQf>mVP!#P!|)kur9Pj0B@JNmhHKTrR7xS-uX^ASQLo7V=S2@w-grRC1SdWM+NI|J8)}%2bP8IoA@~8b?u?boRdd9S`to{bb@L3k#mtXfjTp#5_=DN)7RwUQ5py^GH6dp48CSWv!4?NxtieQrz;;JZEcdX<gXAELlP*&m`8ZR>s+LHR`mI+Vv~3yYA^jadlbGE`Oa^fB_>Jc(F|A>oI7rQ-<;SZHE3sL=$|xa2$c=2ploJZ+kd1jzblsEzdh?z6Y~dM!|l)07RT`NwN^^jF#X;XvjXPoid3G+O2^BqGaK83S4ooeXrg#JToA8ZGi!d*J<)9S*SL<j=t^XvV7TPyL3sChHr=7cGw~s8XhV-Y%XkD`v39xWod0oXT7|StAo7G({ZtmTtZqGt(qm)igjtgvKRqsS)qFFqyV7x(wZ-f!r|6?0&6988FL>Wjc?xqd&sip`gwf)Fin=$OY&DqU7DG^xL0pa4_ltLrF~0gopoyk|6}_tntWAUp4RM-p_s0&0XPZ+5D_YZOt%@t1DcK1=ss}Qzr}qr&S)%*F`R`jryw~|%$<m~z_vYS^KciO;yBhiK(@_KO1JL=j8l}!VhCb3kcqbKIVN+N+gnan5WD4WxscHAaO3QtVdx(pAGmR7^w`v9tBLH|7DX1z!+md&kbLUyyEdtqigt8Sl*MMJCC~jjsm?VRYA#31-Egh;x96X**k#uLwPvr_R-NC1vSwZa)Qgek$8Bo&$KLL@{q=zE6S}E*qeng+N)!T!IX4+$Fqy+#43yQVbi3wi1O;Ot2tbgaXiO%b%jHrjgcN8#<RFUFN))7(pcTwTC}pHU1{4_}01yZP00070xVc_B-hn_Rd%&^;!cva;K=zMBJ(&!|_$Ij*-7j%yyy25G0c6F<D9zdLN%hgX)u|`d!3xN`S>sDwJz#eL)Z4YfaJH_M4_9<O>n!$wiHnICJa_<S-kM<#)c^(2`2zT`DWT+NHC8VmEt$`;(9d#}&-IE4uaYVb$!d=O!s_`nP5@_{_RGXfB2A);OiYn;<Kj)t{cia4u)7|4O7jORc@T|=;}p?2ge6(53s`<hQkEdbuq~~~I}t#n@)PaR85(D9^&SSG(H+)miaw?T!R|dIdln-|j%aANb(j2km^y*t<-Z?fKmiF`chm%P`c30BNKB&!;iM&!!eFIaB-Xw0^UkL>|2jN3!Q<Fib(fEsgK~JNVUqi%2c?8<Y6>;zE@mq=pPJ?F#MUh>+%?@7{s0vL(P!J33J$*+%m^%cXb&(#@RtY@w1Lsx1v#Gbi3rVJLaC-({t1V-DGBDkqT*RUL2ZZKNY5sqF(O)(5cNQygG3BX_BsrATRo^jt2j9IhC)bp_X3W7+#B7t20o3MB+Mcpy<h2#3qK01ZBJ!tUoJm>NZS_0BE@;*!*<c)93Xa`4k^tblTZe}p@e}~F(xO89z!yjWaPzTk8N(CFlu^bU1%W~)3FFK$9s!}KG*kQ`Eky2c87nb{`30}Su*uO;K7$am0OR+7S3ycJM3Ii)vffwU?Qo$o87}S_eJbq$5vV%B4DovZyvJb&Is)tVUx~X25Si>X|6?A=hs;v9T)4a@3<*2_$jz)3-~vacwOY9Da+I1wj|;LzpTE}?hZ1465f;6uT#4m;Z`F?**EJ8>VvFI`#MEWY1fj(4jdrI!<Lz%<~>ToN==i`L3Y!O<yvQvSI)U<&!G$A2%|CA0Ab1g@t%{$RT}h79Tob8tB(^pWf91AjjgLbohrBq{CyWE`jL_3!Xe^IOsIN#^KBd4bSXN%{(JIgcxXKTp&L(G`M)qcfAHMfe)~C}eN!asDNaf`fe~>QoI+eqN>Co%+$$gtdI1iWXsGo=$)Mhx;;ff&qDQC8&MdE)FeJ|mNdiWVX2Xe6$TcfrUI~pMMoF=KB*-+zDB*d}P6#q5Fqc*jP9IOA1$htXRDMSmRxrgyR}Kj3yls?%aEb{duxqsrWX>66#q|o#!!eJ}UN*xl$O$k%Bp^dzrJq$^>fd5huh}K!sUQ23S9okaGP#-G=0oWmFb7`zV~lxaBL}D*0ObVLck}E{YuqZlp>Kp)XQOvFPCJ9gAGfFc42JS)E9i>AuFl-))){rwFpCutbLawYGa$U%feb<PWR_YS5kb`M7|=rzr18hMVFEhTGRr0-x1ivRL*K~{0RxgaB_x2#E!xd<f5Qh(hhj%NKq;JCa?e{4;g$$YdserT-TqI1-9-7+3VPByq}lDpYiR=&1|J8#s4)5TnLteP78bXuB$}26oONDxfc(}0AFp=bZduJ~N~3;haj&}KJ`5u#NrLki+wr`($|TykUtD6PRnHx|Ul>*qByz7UI}stePiJpIs<!_~!ia<S>M}RU&b~RXcsbNAw#r0$CbG%8ilzt0_0|_7U!!9uxI*jqqGAZ-Y$D)D8ZNE^caSrL8aQnOy0K|60!U6UO2%1(&jb=spA4DIW~PG3ifoW!KN{Q12_eHeK(WJ1o<M$?pgSkxOG)I%U+)K$uB>8cgb7OGQ9iP8-752w!5~&#9AY%hooIm0onSBX>#v;;BH(~U*Is4KbUJgsVPIc4=MjOuY$X+#*sjA>H07-b9TxBpI?uo@?=c?b)~%t9yE}pUYP6_qoKM1Wi{Jb30BNWp(%RaXVCdk~zOHU(l~h5_gp>_h%s|Eq?H+>EJS193pn1W&xC&AWhl~6~JEZ~p$vksLP@+92NBEGDy@A>uBPW<(q9lqH7ub{Cs-l4M1a=7+fA-7-7(<NvJRH!hzI3EWPqD1{T(C~*6Bl4aQKSXWl4DftH0TgQpT9c%W1NDFt$Qz<)y!*$$$)X|XhVq3eBB5P$c4I-_3TMYJkZ#IB%J}Cfcj$9T)_1EwPC+%w!mMjdbQX`PS<z>S1e2vlTp#ZA4MdizzLL$1}O`>wvg=<S;Ye^&{kJOtP(N^nN;)zY)UY)5BT;>M*-?jBfD><c#ZR9mlV1TktFm}`?&JdSV#?%JnO!b4CjAOFi3ynorGbc6~4=XrwdZmjF;l3SnFe1=<Uc8GxNv+0!RbZ)T~xmlKdsE-}MBm7`9GvKsokwf<88eTUs`^0~pvM9%mFuF%e?aqk9`Fsj5ib+iRk2Ap-XVFIfCHLlriMD9U$DkYz^*Yhf2#1t`pUN28^RshUG>j|_<ebym5`e&t7hJ{wz|cxVxpJBctvuxZP^NklUj=)MHSeq%A#9%rlYR)TI5Eg|48T_A{f&eEGZ-7yI44#NW<F^+d%{3ZflZQ|sg27Cr%y%XBX%7mA$S@h#_Z9RZc;Q>Lb-DfBw7fzTBbaC%01Pv$7PO(7q6W#JU5;xqv=M1eET|;01u#7cH)2XtLhjzpkPsGwqbGz^Yi9@BG%e&PuuxZO>u6Z#T<UK(6?f|%}xmB_b33yskToI}M`KimapL#$)&Dzx-EnfiM4=92C37o2K0ppY!N>S_5?3KC&uRyS0J7BTjQ50`ME?1-tGTy@A(;x`m!pWHIJNFSo$oETW^#shg1xoCbAT!5k8`ZpzP^kKzaAD2^w?F1tM-W93#=P&g&_Cbc@<g4~RTM0`Xq1Jq^Wi^INnwZ1piXZH)#+9uCGM7|HH*{n$dd)CqkgEbx6YovAq3q@t`@E20Bc}TO4N1T9*Ag;WsQk`@mlO`qD~wK$yF!eSg4Smx@uT7RDRVxZ>k`4+?Uy&tmS=ybwlnOO!$sFcH$@TFmitCb4h_hfWAFMQ!FRV;iT_D6ix9IE~$sR4rH%U*9$+|in4o0Z>f!Qlthip78%tLbefHtd!wNvx=C;!5y^ywJFxQ^D&^@Niu8gAd3S@YEt@*m59Ic^5eCH0+IC~m>KEXAXEkn#^(II%<(fQub@@m;qlo+*!lZda+~AZ!-2?sW!1DbHwA&$v6`Sfb0K$hG`W}@E6VQz0f{|o#;@tQE<M#`W{dc238)Q9uyui6-#K)W6<-;`rY(SmPR)leY^MAK;09*@}2=rdKG8yUD1Ob`;mxM{@lU3%Sluz`Nl?PIQDn6qbRW-Xwgb^CaH7~2Y@mrH@jA=()dfbvzHEKPpdy`GXc?2uGSi?N*1oAd6VVjH69ojG%IQr4aEj3%i<|?k5V7>H<XXAfHg!uM}m#}Xjx`vkv{D}Sz`<L!Jr0oiXdPz{_L9l;8H|uDgF;-7fdN-o|FZ;f8#jIsm9YHKP5r$uce{j&CK!wAaYX^@5PYSTl?w@o**o%$I<-^cICTjQoR0GngM&xwOWPQ|Q`Qi}@tGWfs&#G5fK%R4vN6d{Zg`&l)+hR4c#+sVWiAGl$gEfvU{8a!BhIB1b6!g=df%E)kKzXlRJ6K~GGO)3LntJjnVW^uOe^t8*H#?ECaeKJ3$$bzDo7}8{+*;PK$b^?p6%|eG3f@S<coC@X1DTa9zUv5ldYR7kx}hy4w|f~(6hZ&?0np}DAWfD)I3*qEIEMqEzX}(zWtu(x{YCR~_5GKtGF#fn4ckX<YMAn#u{@hxXp22;h=40lwpxQ~MO54T6zn0ShkHmx=h5GmjXN@X{@&t0Gx(!|yFzg46H90u@O){dtiHWl4zLMT-V`YK;KyO?D2e%VXWYesdT`}dQ|w)Ii10=|=9gIzIc&%|q?kl(`f9ejP=kmlKHo%%nSTK~g*|{rU>_ovaBzi6m1RJ>VK=0Gk5TpvM<0#Jq2R;2WHZ;s31K`@I@jbi7FJFDb)%3Y?mbt8)?@+bs4axwstpm*ASP?W1Yh4HZ3MQyj8^+v%r!oIJ-dyD9Mae$Y<P;tI2V%GGKgvu2xopfl>Ub4xr~mn>&NeHzJ+|2C~XuVL_&>WhMa{ll72mL<x6)*ut7w`<l3|R4}cT`nae6xSO%i<VU$L<Y+&A7-E>mUW^;?7tv*z9+5}8nA`?R674pPbb0|)!o0JU)l^BfuA|p^T;#*iG*0|?A$W!&GHz!7mhdhXjAW@h!7`PQ!vC$C}RiNU^ja$eZLZJbWgf>XYTL?`i=2C}QtdcS86fZ%726w2<2rx$7DI++THn021KM<C2&DX3jw5Q3WAgyrLQw*!h&)q_R&!8on%ox?k{(ALxL$UK^wqXESkfUMOO9i&Ahg#B6Tc6L29`fL=V~Ni6i;VaZ&^#p3dI=jO<1HgT<X(UQg6Y7}3@&%~Z{2eqnCCX2Y0`9D`SY|v(0-B9dCyM>aFTqhJZAQEF39_==K_&`^X(6-0kaV7{)14{Wi3Qa0z`3J=Kj*IOfMn`P5=8>F3cx;3X1$qcoi74SZMhxX=jgtyoXIYdH>R1+AEYlAn}g=uc^<M?Qn!`Qse_05rs3ci=+&0ODXPKN5PNn?q52#oK#_<9zf;Vz!6>K7pl&G1K~_AZT@;lNamPVS8kh{t$o`c6vPJOQt$%F%^4Kn7Q8LNwSO3n&BG5v5E^mQ4+(1X<{qx0iLV2A9wITE7^vLDK*`ikDr!kg?)QxfChkB$;!(H;E~|3fMxSOxU|T=K8bR0&vk7y$zwUT=mO}jzBH6V&4g0zpo|G2gO76eofy$*3R;3XQ4WBQrqaM-9__m8!OphpG#E|@Kfvd9fKsB_^_DUl=5AoDItT3LZInfrV<T0>Kp}9KG4Krq~wY_r#OZYc)&u;0+Ea5ndN;Rn!>C>p*TyM~Pbm|;Ax{laA{1Pka{>+9E75qnx?Qt>g>gBWo&8|Yf^Xft;860*!e_|W(vm|Y8zO8}|X*Y!mf^HvhhkulNur9oc*e<sVAMzs#N-b~)voy^+@WR!0xo)Rut_AuLzP#A&#)>6TzglU%>mLLgA+uq3l=5lxJoIvnkhR6Kzs3$2FjHO1D*hzz(P~a+3N_CR^Z<cWtZx1T3Q(7l<m4i`%e#a`d2`lYqiwC{x8x6p#MZ9*?ftJ{a!Ah$&E4ze*|Yb94Q`dvUc!`s&(HBwK<r!OoQdi@2pLGIfWYfLLpcNX%G7s~!p-o-gsvp@pd+}1Fcx-FvmR4&vh=zpwLBerSbJfepNTgZ;!PlTZzB|%g1mgDoa{e#>mBY%0dq$*d!5uM;nLJvQ)7m8QsA07kWWdoZY&Bs_>!VnQ5hX=jSuEbq4+$B-F&DbUh<dAkL~{P#_m4wy_?G;27*fpwx-R^%mSBIX9h5{z#a*vPX1Js-(g*?;xW4$ogNX{z&l0KM>gq@%UJMP*0`M~W05OOqgwW5lQS}o<BlE1gW&~nRyKviQ?B>m(<@rNhcytx)6lMG;#_KVufNO`5PqXbLA%g~Jp`zC0*(;sY+Tv2SkegHWYM#Jn?(BNwckj`!SBPWyPy0Y%L%Ex;hx+ovd|lBn4Y`tsHcNrn!&6j=i>mmeA%z4QJSKRGb)>9(r4daf%FM^9ZZgDFE}X6o^q!OMkGYjk_dJaAsOzwQvpjE=Q%C_<k`6(Bs!pO*J-J@4xf=>rVAR&A`hANtF8)5wT2uGi9jTS!UX!^&b(>f_M%tH@VGn5)Z9p!)X=1Clb2y)Q?+o$1HO!OJA72dVKXy)O(STGV<Wpa|HiBT7SoCHK0=BI^JXn<>W)CaJn~Vu&YHyUp4x0f6XHpS*qF~bIohH5s>!*Wh($eGWWb5ah$jNCvO}-3jR7!OB2wXRA59-16wkRr!A#zY4$Jh`ixP?8)X#Dq5$eo29L7Qz&5rRK7wmi_?Va5<sfzL1^LV%yduQ*T>${nz$o|!?c!rB$dZFKkonrLXMnONMr37f&IQY6DpI8>@+B`7y%IioO$DWE*C^GW6bO0g9T7Sev$YJQ$_B4p!Uch)cCeuPBNJicBiY#syzUvd&cFFsW$EU5b#HNV0k%B+*yCUMU1^fTl2fUwKGs%Zc6WCnUsPw*EYv&h_Qc`HzU@9lp!+0=T1~;~uX9E}y<yjZ6&|1@q2b+-P9X80r14fcy6oCm?5{P!BHx;*8EDsiu4wiGP;@*Ugreg7*w$sn!$rIinsX;5Wv%uY10rW<0siua|)pam-*ONKK^+T|{fc9$qlH3S>Hmd}QeFnDIDufYGSj7Brrk)b#hrmg8OqoppspBpzkUHagg@!lj@io#Fd%DanUc9PxT<gy~t#cFRQ?nQn<0%tJ^uaVM0;zY5LrS^lRMwJ2J?`F!3@uaM^l&VCe|ueN5Ikn*5X7D}Aj9=KP?4<A1k(FwSC~1PHoNMgQiL~r_f$b$mT@I_hRlNNNw|>M`%F-IJlB?#Mx`?Kt=)6~N166_)5h5cZ*lbEXsw}yOklqahQK7HaKcH?<I}up4;^{?0)xgM)5SDt%eP$7)xH-aG0gMcasZ?2XPRbzcgsS(IIP*51BC+%0miT>0!h+h26~tsEH%shNGR0e^KlBFrqrY1y7h4=Edo$}_=25wAt$LxOxT$mv+<eq#%!DXzuf(1OkRf);<<kx))1ST__=~Gx#lKXjbqpKlsWr&iLtN!)6bwjPK*o?OdYn^p0T^kbIpvIy2pbhh#nrU$2b0N;_0Zah4f*NsJzim?W1$IY5-U(ha5<~Sr$xLwLCE?Wb}R#)CtZ}RW2b%z&6Fkc6ZTImRG2Z3?|#uRy&p(Y8iH~rQ6M;a^L9~YiKHG&epiR^_sqSu2@Io5!Axw%*!b8vO*{dVxE2mPanzEuxaaxEY^FCKPs`;W&6Y_n&B>cgpVDcEwEEU$Rx_JTH#c~BSU%esKk<BN1K?FgfzOOx`&E-w$o}sfUz_8+`hOBIWBo#tp?;;7VSAr=v~5@4a|S6Z(eEeYdhop3kz$QfWm>c!dQ2G`gq2pJ}at;j)3-a&~dJ3i4I>6{&nEEf9dO@!El0`$i;!l4o|(x5gz13If%g2yi~;zWz*(THoCHEiN#pGBB|w<PCd~z=#dS*^?x*)!{_dTyhlq?PoO0Ixmwg$bsi))G)d6zRFV`o1ZHt}@LNUOY+JE<Kcz<E5vrPi3JfpXLr6B*Dh)u8*~Y!KxXFx!F<|cH?Wqv>sI@x;j0i_Be0>yEj6oev6!ha67E{VfaV>t~6LYqrU83lV+s27AijKZc%y<h0d5AQh@N~Y2{jge^Zg+-hwN8~<;4(<tc8w-jyGuH#R{uC@@hLzizxD77twS)OW)jB3r-3(=C`;jOo$pb6bH7><WhCnpnT)?)nvmxz$&2&S4=I04%F(^K#7NyvXhbEVLS4n(z$Z(4^_@@wg%Mb19B(8pFUTl9i8OZ~5m9~w(z{wq4b!YKOu1|~Bgl#~n&vG_?xqE`=2L$!f&nvl*G%22sJc(S>C`FVL)CUBt+bPS>L2HfA5dlJ3M`G9c50WtSj%fw36r9n6_7;-0VF}hKTZB$9{ye=rq@F25pe*UCa@Z_5!P#G=IWBrHnkS#5q;gr0(PEH#>-!c1HiQ3Zl8hlNzALlT?h)#Wyyr+OP8#1k4_1yy%sW)d{0S=K$=+?5GirbSwap-WwskcJj80}JgHYbBVikA_R=+K6u@ZyTQ2CZd&<b8*fpH#Hjk_^A$f7q5wQ99nAf@>UHI}=GB{VFd;YKAJ31&8@r}Op@`x8`X-r#Sgz!!&ISkv^q7Y`|Ivl9VSW8+D;7lfIqOPp2V&qlMvyR`*Wa16hArLHa&h9Mz%^Hjr<Vq4Cpc$vE+R|d$K_h;Ur<pCxJn^n)URrNtYjLUO!Jym6poj25TbhNX4<)fP^PML?hylTS*=5>t09ndfMUHHu*cJ$w>Zs^pYXE`(<3bfuQBn{o;H)D|;SOJm24ZpM19|x*F>^i@j=Tf1og#?f>fZ!gJ<K1S`1#Gv>$2K|$o(rfm5%wvV0sx7)2cwfAegS){MY#jeX@p2K@;kOg&yn)3}}i%Ve*Mwhs};zl!>uyxc|~p*kPBBv+oU(<c=%xL8PiKS?i0-Vw+R##Cfx({(!*yhGVT)&Fm5pr+0WXwVzt_*|O-Ini=$>z8`pj((#DTh%5j9mL-TIpv_Y4<jx6xUgMQYNlN1LXhK5ecKU6Pl#`jx**`^5qZOzT=Vc>E!7ASi=NlWKzuOzI2>Ns@dp;$I?ROEsjf`zI-pjifdv4F19tNC<98wV}BuA9m1Vs7U;{4gocEXF9l{+7#dic+CWkEpX7p;t0kwL~=b=4Z4T)qa>j>!s5D#F(*dbKa;28dw}iI<0{8(G%`&cC199*y$x7QK<MEnT02X!P8$we8gVUPMwz>wBPa8j<j20|pUjVK$zE7Md^~ypjZ6;m8Wcu%nMz6@?{4ph#+j0z050;L@PK$ULidsxyEcMH1DU=Ql(XMlV>%3Z|<Hi-&_Xq|v_ymL8ax`98S>>)L~^zO=>SCT^He8+FqrwoYY)a%y4l0S%VXnL?rp8^)<3I}t-l?8!%giOyLg%t*$EXfBx(?VG80LSO}{yurKb30L0!xi&t)zf*zFj7UP%(hrunP@gz}Qpc{6sgiDlD&+msvWiEwdY(m^Hhadn3tMR<>@Tx0vRC6ya~9<5nNFqqZsFn6A}=p~>gFzR914#hO5BWW3J=cNtrvKi->`A0M!wrWFf?z7)z+Bp^RP;#{!Px`<&BySs|l2WNMB6-mDpJwL6(5S!g$e~k34itC5=Z)sc042ua*mT-}38LYN2B%uCj08#*;3PJs3~5wC16qec}O;2%Ih8eQ)}kZ9D*&V)#{{amB9KiRX6{@eL5xNHv-WLF&RbCX}oSzX$;3Cvx_|ET0Q@onGg0z*gpJ6V3dnK7kg7BP0?U-@|@6ci8mXhCG(8PTFN)#u_=7ll?7ckRxG}{8(OlUDs72h+3l);)=*EWa8X%3@V#4IiU&kuEs9T4w;aGMcq6+N$DKQUN0XkG^K=+j~{d67>2(@cVsky=3Dp%EVOXE{;{;6%m}L2aJ|h@4=GjOezpM(<X1l_^UpqPX1aW#CQ-5Etuna+0|Tkfs16FtMiMAM${RdN+c5q>@$^;P)~sxOP1GwlC1;60Sf729GURYjR{*mV#*3SX0WKvviN(*B=j&rGrfLTe2CE<t@FW|>#@r(sdGJNEwgHjYkbPl0qsR6b*J=&-@}y;idG5Ep#FbLyh6&1Hu_5<NA6X0&x#cg1jF^w!g=D$6fJ!CD$Y%}QO5wvaFc6EfI;Xa<JVnd2v>PBu-i5kx{PE@lWDH^~5Xk|I`CTEZeIF%~W_Mjkb}AztO*JuPMhFM)cDrAaU$w1AzBJsm=&d_U2!33sQzGK>a#X!qk!a<Wj(<^fZY$Ow+?6f88<^X;6|*ZCLh}K>YHB?b%^>k+eS(`Vh*RxLPJKXi%rO@uFlZXa<WhtSqC6+}sHhjmswP7CM6_gM`=gGk;~#me_a3wCiWB?lc0)jox~8{k28ZAMo|rR)hswaQ_0$xOnC}Hp#<+b^A)No{xQmsauss!uhmZm5J!#d_MHcw}InNbR9)SHp!_1SFxUXJ)l*J%;WR)Vcgb|@_DFMaPU%C6g`m!2QFA~O~N(&>s{)r^)fqdj#z{0v(tHgSe=wz6ilOmNnwcJ#Pa;2-IZ&4a_A6)LI)h^n*_2PcW8jbVRt}K>V*6pseP}6*|NA^NZj$zgyUwHm@t4B6U7V($;L^CdB+8?#sNB%NT+e}Kbz40Ud5o<x|F=;xRN7Z~QY`|S6;&L6W!{{IeDJQgf8|A_$q*VgDF)zOTMO+JxNsywK2g}D=3%?x%-6pe-i)tL6EHYzIx)Na8E>w_6mL&pk++3`54BVS8?L<sH7Goce4k~byp~!z@1__|YvpIQNyri}7mIVeOo*eCLs?HJ3;W#P~WF@hOEIq$`p+5I;KCKCvvbqZa<+Bc^2EZOzE#ljP6UU|dr^D06GKpv8sZzoJRNs#7rSQs|QJbo0M^(sN>C`H7K+cL?mefv~&Mu2$H%oJ-q<rov+%osXETY@w2Wc2q7L{BAY$vQ{_f_rLtk7^n>Kj5h>WrW!4w+m*QYiP^O7k_3U{3YWx!8^PLQs`@k&&fmN0?G!BbXBGRhGTARUJb1FJzmQfum4XDO?rODlQC1yedXRa3d#o5-J4!BS43EP4;i-r0zx@e&E%+k04;Nsg(4wmKsutK9RS;^ET(jDI0RF)@?gTA&#{$wo<ngxc@RU=`S?0_h=7&dUtKk1#~sXD1Qh22#hRuTT!c#^X5axJtMsJFcyZk3r26?Wj~ExG5?#4(!((4>(~#9*Tj0P?z%lAJw$K{NE^g=3Wj~=IEW!{G7+p7e^vW5lLA6e1D|xLkEnTBa))VDuEAI!K&&zL&?Oa(K{*d~T2k5p>Z__O`#4_jiO+ppQeuVM8on6=O0rx2C-cqu(@WcCGiLR#SH3VRl_}8mpI`i{LawF(=GgTy))Ml{>HL5q1|PKF`<jvxBShVK-<tpoLu^v!+svq(*pU#Py|eFOuV_W6jxp&&nO<UW1CvcCK`TY{rh+$kBAepoQyP<A-1li}2<xQK_#0J%k8?p#(<nshOw8KsbrtmS-Zzu8S_z!DF)iKUg?nUQ62w$z?8J6yKLx3jFE)VbJ6Dy>$8+2M(`QIp4$v!jO~U6z*GLZYCT=XZ5?%${yu9$UNbU0fNvy;rJ_ik!QAY8SsLlkp>%B=eCQH|$*hdr)`PZcNW<gAa6v}H~q?55vG$nr1+PkZh>VR5866r2tyEvm7le-aJ>Avzp+bH4ZT+BP!bZ)Q${rlQ_W^GrPxA`YV#mz?oU|8Ws@!L2#qfh`S`M==|NveWHjeC$x+4nK1=VB`x-@9-UCx3!9Z~ciy4};I~B{5?!>tpnTDSIWNInT*Z*~QZEN<t9V&u!h`bt8Dku$D_MiCCoZVfD*Lh8WC0(HIu>t)4{GUhDlzJ0x=4K+-wD_K8m$MhL?*dYTD!fr}cop#YVGcYt_XCb&1ZSX$Vy<gy1)TQLbYo-G18uSAj#90i1*%3HDsf?7mxdG3Ed66;w*aMqzPz6m1m3tWURUV^`|4M7=zfh6XQgLW$-Sj13Y1brS2rJ_^r=4gaDwV)&0TFQJ*adk9m1=~U>GJPd%lu^`1Gr@ja;+l(riD+gozR!=Uts1B>r;e*st*A6)Y0sz4YN*w~@!k;Lr`p{_z9zZa<rfkeAp{#I2Vcrm2<6ux5GqH50V{b%(7V+~yk<TxHe9$iJ~;5=my3E^o*4zI%t$Bg=SzTW32HvGx`VC=W1j6>R4B+hA#opR%1_?9APc8FR0b{A5bn)hWvp*5On{UtpNen+em~~-kxCQpnTJ!faa1*5X+jM4v!D3QG*bA)@gY9N21yYa^yEM$jfTn%e&1S{>S{9M+5R4|PvoO>&j2NMle=@Dmf=nHn)LFpSHTk^rA7$8rlG-7t2W8rI8aP_Cc9^ejQj`l0`DM9PLcAA^ZpA@&k`?@?HEz$!)@xSWE%KerLEPEwm{%M%<gZqNR666F#QT$06kq(Uf4c>AokUyN?NiA(x$+~;`4M@TX#f&(oU!3q4eIJ2r5@m1<H^Bg>q18dsb`uSs7LWZC|NFP2Ne2YI!qL-Th_;Ie1adMdNHGIb3X^mq0Yn7b^tzVTbs<lK{LTNiUhG3}IX_+=W5mPw!jk#ucODU7yhd{dJ<6@#OL0@-81zr1gW*U4B)WSrv}+-t%Qp7BT5{ts=hisaf-*P+@vbf!3}IrdB1d;UnbF`XMj2oo^0tUCFEFQ?_FXNqAy@0<P$Zy<b@uT*$#YD7*z^rBl{s45C{}2zk4-vB{U?gGtVatUfsQYHtd|00L;W_$;uA^o{mpdxHZad|zq)#+REjr_En?*%p0(fwPd}$U}bb>`OgJ#YL0?Zh~U_L<$*%ogt<Q7AZ0nC3%CpG<X3=blX2wR~m_;U@}G*$~xSHH9Tdp)Y*8BRZb3=un3+8X&@GkQ)P^#;TpWAIP={cY^&qI&RuAsalF3^=2d5YLN}MU!FhL60J*XRi$kpa6S^!<>3y~?;+jVLiHvJ|Xx2CGAPD4Fb`+di99AS_>WDoN(Y?n&Ms6|X0%XFeBW#s8)@3I~ePBClR;nGxG<T;gXDnSiOj$0N>1+J`P;rcK?Nzc=Y!jey?Ew0VmML}hH!H89*B2z&jh19=0u`BEjqt5AGX|n3K#FDO_2y54pWV-pq~ECkyw7oHy3I+%zQOB4g<*b5BJY%9MI{w*+iuY=!}GqO*Wphox$YbA1G7RdtjQ16D)uO%p<5#JJZ<pOi5o!25_{{|5e%%7%=m~*>~f3*I<4h){yvEIgQ9a{_0YIgn!!#muy7~grRRGX9Q-+nhCFr_5d~L6#<Tex1O#aqOAmk?yi1H=qaAz7JHctmpvBBYMRi;pw?H*)4r~nw3epwqosiR>Q(HXcBT)tK=YxG&B6s|wo5)*b)kX}{r=akOACPqRQR1+cyM#c9a+3EH65$@8-;+ZXK&n^W@AWm@c$sS#YtH+UT?@R7iDdyqS^PqIbR?`NGjb&&iskVzS3<FK`l?sQlSpjD7*i_%VVz0v+tql9dtK*tT~Y|We~O`!i<D^?KUID+d>$H*u`y$n6!Mfyx%%#yF(Y0DW)Z8_yiu%m)bA%~4(~0~kmu!jC(cdQa>!sVOB~1no7Q>V$q@xs@dOlPdiSAmb8bFCklZ+lac%z^&eDRr<l*nHZ32VXhHBrQia1_BfL?~6AM^~KmTCB4&kmnquWKE^Ow%4uZ@OWV=<Z`3UsNaGLYKMo{WOE7J43w4i=B}j8d_5+W*38XBh8;2iNlN1ee6j|`FCr<CXhWj65^8nEvW?<C2zlWZ4M$RNP1B7Hb5-*V#r)SWKah;k9f2;@l*Mr2njMGZ)G|4cCoQ#Nl*4&h}dz2qTR-B?;~}Ty#dWS!W8;LI!cWI)MDoO`n}7U2OOdB6$!3Y*ZIGv^OR;-crZvcJ|Tn0_B;ThAR`x@xDW)T3t2(fYD*YPa`i5M%tO%^j?mkl7R0ifi_}t{X1>?^;ClixL7<_~8)$RJtLx#Ee!OyKR7%Z?r(X_WHl{eU-lEjljC3U&MR?hr2^J$hDF{%dv9tY^#E2lSxPSp8w)0!F1PG0hw=zJ2vJ|^xZ8?o^{48Knb4BUeUF4Y_7XUhQ2cT}XLYv~$#FnT8H{gAuh{%j&`7Ig&?*;G?M$npi+oQ2^LAWSe&_b??8T%d#i%Mo!3=7HsQ$>&za35v|4fg`RvPe@<epL7lkF67<;O-qF`xMvvGp!l~A0uU!8rI(kkVa(ky7lT@sX{3F<vegnb%7#Cca3YrmNKI1v%wlX#O(XcU<FF^p8y-_kz5NyKXGU_zv99uv=)2fa&Q!Li$kmFXHnKzfNIcXP^d@|*CQYIwYn|Noxv*`c@1E<T1=}b!^D9}MDL_#Ku`>!s#24-=bAs=S$2}O<-f1IZ_7Wi=hAqP%5zd9&;KXcS4f6Ij;V?8edw_RYA<%bO>?s(mnZaYS7RG~4Wz69q!hzCoPD1lPEtd(o+<wQ=fdODtnM#?=`-#w*wL%_iaBiMJ>9p{aEgurMyD3qf|Azp?!h!4K5Oy8IEP}*0zY2CrS52dQ!ghc4cop-on$w}DaeJx#Erd}6W8^@5QHP}=KS{T(*J8hn2l}EUjo4}+Ev=TvdDF>UgTl)W5Y&lFxJnS;83f49Y)*pbf`*+b3zAA&#ts`yOWU5qGcNa5S?0Voe@nR)E>UEin9GPY_It$zH4z?t7!NFlK>tky};Aaq=XeXP(qMrPuQ7a0I+8O_#R8rd{Jk9z{W$mg8nyci2d$~_NIoZvd#Og?k(+kcyc1|)DjcJvXi=Wy<Ev_ZLcE{xr+Ow_vvaEdvEV+DwL2tU(;@|uCIT*Q2P<X<%JUNT{EVn*@U*na3CVJH2A+Pez<Z61o+#G!@CjFzd4A-b{xGqGPKeoZWGjhC^cxaXkzc8yNnF`$Fw+{IQX7@#&=->qj4tImy*Sa`_ioHwTG3ZKivHe1H={kO(O>@`NN!q)Q)4t#&RVPQ0tm>JRa=Tlt(d%p+1xl3OG4-jT%meK>yNPJb>X3{4zn+LNVxsT{D=V^X&DpPAEV3a(+)D@){0<<bG(roI1h1cAT{h-IsZTN%VD8*)R)riPbcD^_<#><4r>SnVlJ#q(VDC_qu81B?qZ2x4U%VSug|5^$cP2z(59{yA$z~^eo9dVdTV|Qspfl8GfD7u?A%dwM>n?Z9uOeJ>ZRl@1Y+&+Im<d>~XZHAJ_%OY53Jpl%$~SAd%H^5MnDRb4Xk3wMf_(At1|-l>!xo#z*@N!)viwzV9qV$E@#y(~Q;eLL<be80tMwnm<!wOiTGIj@du6SSj(Iov%9!yR@6UNyowK`L!cYpdj;)D5WM<<jeW?0pt_e9u~@*-%&0|BUwGjv>0|Wl}Kk$twhJfe_Jp=^8eqnC3g#Da?x|9ik;K<FyTf<Na`T|7OgGkW+bhjO!ATS_C!f6jkP-F3KxwHlEB_Gr_E{A_(MNoR=h3akFD8t_Ms#MJ_*}3>JQG79HS=YpVB{W$<)CGKp~eA=88)5hLc@!Z_QRhWHs*#gPzmN)!!im#1$ja-+@~Cwz7CMX2v99lXIP>I(Xi(MTqG0JYu0|s!+Q^W$`jw2px^68N2eLReiJsO>CEZuwRvyiXeo&IPu@=h}6z|A6D6}@^nxt0q1&YDldM5`O5<aAgIjOG}iurOi|}aHzCLudfc@Txa2dRim}XJa8C*DAZdNeFcIWY5X4r&8W*NSUL*WZh$QS3pOAP3D(k~Bd|$D-cVWe0!KmonNd-RU?C@P`AQ=ve#RSg<km4G<8WpU3j*`AN-r~(A#7*`n5T}4X6JidrCcOdSJ4Pg}zk`voXdo}QvO8&q6boAh{MCgO?l~h%yL%ufj^LlPu^nuR*R0{eks*^vvxRi#U<V|dj^1f0WPuPL(r3cqJvufgf)yF6v9$&6c8-WdT)=EG=1hE*qJ5d<GKbN(BvUo)0L4}PpCy2cM#0pyN*q{RX{{y@@q^@gbB(HMYlaf*bM*Z1v|z4atkt?K9dIa#S1BT$SJjGle?X{eN#h|hczdkn9T3~FpqE&gcuo*n#s?zXZkrf%mp4SJ(27ZP=C{aC;!Y<L#dOipI^9)CmI#Q$Az@yY6>&4%KxezZPThyjxG@!eTuLC}0tJFWAyg~PIKwM?#2KY)j-XnaAJp9<{x3yzFJo1xZKiP^{Nmq;N(>_wma)$knD!N4kN0l>B8UP0-k_I@gp^;M*jqrX_sbLl>_-u}PM0&atgd?pdImsi?IvF9in@f&AQS|H*?0-q7*@iAIL)_EQX?G!mL_J%r@WvWf*5jpZVM34HDKHOfVyNXW3<naXoKMG6w)m^af%sbdE2%W=p6|&l<oA5h4ZN#nDfK}<As<&wvJhsl(5$$;uEwn*bi0^X$u5NVb*|p$_SjzXVs@?M>l;t#HO5ZSE&J{tda2#C)-%s+@E~11${spIH51eiCQ^1uxl^1YWa-RJ9dCIk18Hr0WKG6YMh+YWE85B2*?Wa!JM@&mkVi(Cuf(`RYdr2e<dwgdj||0-1I~>P#|<*#?X>ER$btu)!iY+pcSyv()_38^A!_Wm3XnrY^25f8-0WfMmtj#lfiVSoiyWw)iBRWzvz1fgToq3I(~tfp_Q6%n*>nytZMcjD~V*nfZQ*QCzeel<LUe_29R>8!`lWKs!DK+i_?EVZtp}^>1m!5!Lk3MEC>dwvt@=<k#y$RdT0|a1*)Fk)r2M=5<NAeA-5;n9LJYByd6pCrj&dlVP%m=!MO=Gs)szw@aijwHJ9^aYHuYh{h2>fi8s2KJ8EL4k_~Yu#siqdhEme<sv7{S$nV|O?^wbi{$*&%Sqt=6fT|#In?<mNoSjKa&zvOnDQ+iH!elK@Vu#e+Cw#;xXz0s&@<X<I&pG!`{XJxmy0<bb@`8Ec{9KaMh8iCBd5!R?IT^y0c*VW;()3=tSyi>+Q&gzVVmx+$bPO*kcqFFRC)j4CU9Ft#TMkPpTWN|Zrg*QPJAg6Xk;-2E+p*GyWp~$|wD`Bl`Gg~EC$nW5j%Bna&eg}-PC}J5<Rs`A=B+yhNL@cfkTib*CTdZm6N*DTk|~iJwz^+a8K&9<H_?i$<aK%?sXRbJlmV}CC#LbdVP(B(GY+>?Yw0Y7cD2N0*huH(Rr&e#AmGZ13XuJAWBu|LVg5bvJ}ZkOYkhR7s&Dk{1rt{sB5nPl!7}^&OFcE?)rvt%ic9tPl<M1<zaobClgUGRKFHfkO8vq2&|CX@nZBCw-qh=YG)w)RoYStjZH@%HqqM1$7C8_fCgiFUFCR?w&!1~j??D=cA64@bdMe_Dbh<;N<vu5P^~zZI{xZexsF*{n2Bjk9N<ngGl!{DSD+k%LqW2ZPEf=ra(ljmwYF!!@lMf}oO#f;pPVBlEAD~(nz&q&<xeTFFxY4$ff)l~1Ohyg{3X7W(f_ACI8DVv9DsNwl*^(I4qO*-*V1TGp>1$J&S&4y*znGR{WP0Rs3G!W{Ih8=7Vh2Vly!-zxE+xUMnXnRPrXPTa@NiEH9u0n+1FfDYaQw<6?(OOJ8IsJ)qmJWi>cGy=pu=pWDwf`|^_P9x$W{U78NSe0vD^77t8Dzbcr;LTPHHVeJ3Rgvkf$WJ*TpgYgZ__t+z#HVQ_sfG5O7ntLx(tLR_sgJ6+n*ltSaTWaQ&=_99kU9tVNOG)xB`2!5-W0zi*MzGzcga6L8yQT)P45S3wds!03jk^->+M_LxdtR-;<iPvZpWpHxWz28Px*YW2Qif4()tj9U}FLwX2GpIJ&KuK+^K&?%Fg<X2cO@qHl3Ko2sdme<uG#>Ct=sxR?&Pao96xE3-`!g6|KbV^cr`;3w1EYaGX06D$?;D&KStM>L2fyw!d@eGt!T4Y~t6zn`|9enV3-lN10hwwss)E1#M+-3i{W<v>*YA?L2ofn3S5CDY$YoqCft^UKr&ktrcG}HkaU~CaSAaR=m01N;e#0MqPnnnRf%&r5^wEURW5JAzRaiXxzj<Jiy`2htNkB8BGX-SeyGNtsUBwgIeR|tg45&;nb2m$^87p@AMwKQ+}I{x}wzEo$EMX{uJYy3!9WC)|i2YGYl=4!K~l1)M;lT{+RElS24=5@4LAXo59b4Av?m86rCwf1>D`ceI;ih&OU^~ckq`}{!9YN=6vpJjWZmML{6r^6Asvyh^p_Wg^|IS3}ltDY+)BNQY=E7fv3Q-wp-vHWUwW@koUbz~k6kG{tiPA6oqYf5ukbg>26Oi9rUTM)MpGRiV{SHULqHXZv~)y3#BG099&V_mG~sjHc6d_HbBkzL)#)O$~wCnj_Ha6Zr{r93qf_TGZw%nExLV?2`gv~*Tt-p!m-rRclYMK8^W(=_VXc}W|q1P`1wH5<uk1okw-ns(N?<*Au00sAuVx)Qd@PQW+|7Zl9?39^-6#K?UKy`RU82jy`Bb=Vj*XjC$0#*@Qr-BVvC&?;wOgfE-QtPenuC`;0D`R(qITSW9=Z`ZV49*jmx;{Dzvo74eu9~C+q&b&4Z9Aqbv6w2m0H{Dd(>%#8Ghl`&e(>4m?V53bWO;wZK6fIg!+Yr>YwPkIlRF&k1&|8}v9!+e|gZ`_J+j<hiXI3GU{8_LaqmxB6A>YjO>r=mz8ER{AdFwkxi&~qd1PPR!x@6kttw~y6OOu4Lni@=J$Q|d@K1nKpo>@NTqAxRXf*M?2{2YM)cENgcTk++-#TFvONU?8gTyF5ueVuBS(OZlDBr(3$_V{;yvMn=Pi(~hTFtWQk0$NT^rd^`?k0Em^jESg<l9HBekJCAKQHD=|qrWAb7~LiNhC-Oz4YvK=7$z}wOk~|g&$!jz@g<YA(%m~k{>!2FBzwv>=$5JVld$%Kd(WfPRsy^ypG#>uk@;VJxiZ12leE7#%u>rAd2YRLkWf)sZ{Fw@dv{dH@7o=*xV>4&%kykcLhDf7o2n93fv8XX7yu73Dwn4ys-$h|!G{finiKOjW}{^7Ddd%}H;q@8RzU)s>B##O2*hg9-TEWPz(e1(U^|Kh1R?ZdFD_EJ>e6Dvf?lG8tT1rbR<z|tJTr8U-P_VrlktWvB@C?tfr2D+DkL8F?j*D+lqXlcnR3#D@pXI|?KA`l2h9Eckc}DAe+k)O)~I@o`FB-nYP>@>;v^C>K|#e?tKGL^R%?d$J%x$DmDqZGuksg%>fE|ZO5kSnS|!VFuiCP3@W7(|VLufM<KzB<XqME2$REN;^83gkCcC$zjPSjT7unDwd2vJ-hGE#kw=5i@0`D4A?dz?=+#0_2Ey2A17`C&e-~YSq`2QE~ZWMh!xyR_0n|ZWP9xwm=qkOQZOx%`{LAtffDIolm>x#U&nLj>GswDo4A>LnPm(abF;{N{aDk^duMj|xSXsFQp&3Msa<O7t|s06yV-5>#jFaQ)3kq4v!aZDnTCs~fje)Isz4@!`O3S$S+*bvZBJmipph5!Q~0t14<CIG~8k_+F6vwo;|aV#D?Ona62IM^wLn5o&}KmP$&%%~X{RrT!t7?~O2!muV3@WqcxK)QH?c}2jzw-ZNLg*V(QPgW)U{E&6mFb6719y-h<1;~$5$FvL8<=Nq4XD#izujsyf;m%32E)QCl0_^P!(R)`{3E348)CMZTZlaGEh8v<O(1EgbK^Z5r+r#gol3(WaHtQ^n)o3D1RuJ;CUdYGv4f8NBlpB($aYH6zKP@J4^)rQ*^q6lwm8QC6=p|W%WE+AQx11*r1g{nQY(a0LE}JYG2t%ZgFm;1)whOXt;PM9-k4TGT4G5YOxo32^$-q#f_z+a{Nq3Jy0d{#mEil3hjScsG8AvrlF(eo@e`-*{J5525)cuLUl6yv<T5o?Q{TsmWP}zkLWNcRC<?}pquyQK#^rJ#$?7gOt2hJGBdmqGNBhv~#-qZ0<M^nAH?Aa00C{-aPOeTT7m4OGKdCgUGlv5wf|IV7HTSNCSBH*p`UtCICEeZX_{DYKC!&5Kvn!ba#Ckh<|lK_|_IDUiJy)aTb8x}vS7!p$p_;M!kk+%aq6`9PnF3N)k==THhPHvzpUM;d?CV^Wk5DDapq1-nMFsrA;puQj~nUsZNjp^T)NdeE^<r;AU)L=R>$vZ!68w`FF16M8N0IOEmTEqLwLiob!1w`UfHS)5n`Vdegk<~a0wOLbTXk{Vp7EPxn+e;ods~a57$q{NWsA|F}!GD9RKh&l407@Mm7bR^FV@JE|CWumti?k<JnpEidz}$X%<`Y_;8I9Z<)lK1^=Q7Ag0>%o>qe$!NqPUWUCZq|Ap=ZTI<JQkGjOh5>sfy>8c35OgQoD1D)MJq293T)&e$seZQ3T3rq2Ibqprj6Cidq;y#OH3-UGX^=n=!9U#Rw_IvgrgLtKhrwu`PnRT;qXp2jVUsu>5fq`kjhq)m-kR$C-=qB-k@RZOihyZki}$7HJFEGF3Csbe&D&=2>&8Ri#pO1+S6P6CI5SnJM_~j^`8Zx#w89s!DPp#n*MyfAUspBeibR6=s3`6HD33rbAm?f1z***G7E<rZL+@WlMDh2s$2>?o}D)Cf*{tjtKzY%=Rgq{ue;t<~vGYr{5p;lxb&Ak)~+s+-pWwq#07Hr5@DQ3TKkI2?Ibz5h178uSuN^Ffhk7IMw7imudG$HKXoPMAer00r}IAA0(lA*!pBsdUf9uS6XrlJv^zRojpt@w?Frb$p=3E@NYY-$ycTj7S`(IY8jEqCxoO<)FFRfb4%Ry<@#$(w_-D~7McsEr|DRJz@Uu7zdVO=Dmc<Poe6GNgg{heOQ5<===AgTg2S$KV=qnJR@fNiyMw;N1bqh5%hto=Go4~(GFm%PSnJ8|0VB!jsexJa0PO_LqDzH~yY<i{mv6J^jh0d80uONueNUomUq@{4x;21V*@L+s^{V<M(yn+44c+{Aa%_c$52S5~V+kAS3s@6I%PSk+L^5@)0Nd*NJW;gf45{-%$!#z6nfmxRbA&j!y$(n>rbJtC=%Q)aVrnYz^?VuPdl-E})V7BOU>VO-<a$O|_(CFzJul#)!#F8UWxH^Q1eymaI5m}~y$I11RH?vJ2|yq@<K0$+3;nGO@$ygzJ0@Ge&%qB6U_T!#BU*ER>n2Sd${$QZEmU=5a}r{RW#d`a``!bNV1DX!ov?KXQ~M`D1*`+$ldpeKP1`Gc4|`BUI0wNaF&V*j6K=^wjH`mT+k{uZ>qIV#+n+IA6Qv$Aaf!JJL`s*KEj?NCEm45b3k_}Y`n_CoRhbnAgEp6pnWzYo*s{5~S_!w4p0o{s-2G;eo?+GiY+G~LdYQ<NP4x*@23_ghl^Ckymwu=UZ8+OxCd1}2^cMj3@9R8hRtExy)67q4#EszFu$%4|2dDJhsL;q<rEbX=gh>5P8(&8meR+Wd2&$e-epzVWBrMU{$2~buL>h6nHM8)F^CvnL-lZj~amhh6Y6QiofBhK}&ZWcOL_7D^$pgjx);tqJaGfN9wgpBHZ~GDG8h%ql&6+X3OWU%t9L>P^@7z&KMR7j(N{5wH_#wtbO@64`Jg6~y#m}lgV^=JTW`AoRXc91@*)w}L`uNly=BBo@HdGZi1Tw%<1{aJ}yrF-x4%ZuEREOBpEY!e?+y!62JwX0g@M%s`r#PnK+kE?tx}#|Ms@5WaWF0R3s*9lxqXoGE<mjYDet0@PWCFGzy?KvcdyS*PM;@0IU-LWohEAh_i}_;aX29poTdBNws{}#7E1LMSnS6rzGJL=%vfJN0UW8Q)KG(yUq@IGVjVsV#-xu)HE5@j7<c6piR&_t^l5EuT!@dXMewbt5)yQqi`e0b0l(IYmMqMU&v2Xw^5TDp$WV^F3Gg6*@qz1<5VhVG6rb(Kh%1-gNY@~Vp4Cm3<q=gdP@N^90>IE03bn4A*Sz5FX;+-LGduOPT1mQS#<AK~Rjrv_&2k4Gh5)(CGhA&Ghje3G~7zYG1a&<-~&)&^u$nClOSCFF0pv2*5!Ke6RJ+r1Y!r~nlN(s*m()2IDcH)F=fa&V+%bM}trS(=*FDQ`z-srqCW?P0(lmUGs;07B_P9C}hAo+~h>=zutJ&u%au^01#xhl;C2XX1TC_VhyyXQ~X3SCqWO<iTjfSdXp={K7Xur0WtXrZ;PNcN>rQ>J6^KHJW*H)aDSFm+4AH+3J0SKIpf^x4N@lfhq<a$5muB(eKZ6_Rx2W{2>m^hS;7It0#Kfjyzd_tcQwT;yD%WA4!d<ZPfZnR3`2zxZ1MGfmXn+Wnjc1Fjx1_2zJAfs$dY{X`bl^Bn>b4UJ^57VPwF&OM#q+3=Ce&))kmJkV3aNmwLsHT(>-0TvmOdPkV)cS$ceWJ7eD6a%WL^bRApsEj8vDU9w*JmZysL5ixN;bbEQ3A}L^EgQM72H!Dr58PVTf^!wMdN3FxVC-a!*iM2h!6=DoFGM)ai86S|R(zaWPLw5*9p|jua9fufgZ3~e?$xc}mpeqfpvC4W7vee105&+d#!ykdmCMQ2v7)Mtl5|O7Eym>F#fliH=`qI_&7i0Bb8cQuhUT7kC`-OySBbjR1|YVHk4Ez=W+8CGx3^~y2oZ9^J%7U=GuPrORwSIwg$(oY{3MEjm$mL49$+CJNLb91l!8IR&t!^`TNoY>JgS0h;Brk;$vZRc05mm3XD*M0sXQg#$3!rX(2AG>Wou#edp9B6g(!$4e9%#Ucrt_$ipoO-bwC^L-A%+gC=#D|D$aD_Z`VbLm^i+3bdGgAef{gsQ5+p{-&4H|q=vnLt=SuzXDY9|aw<oRGF1tbEL}7K{)31*;t-Jl(cCG#lW!br{Ds&}=G8x0cFHjC9kgAq`6MJ|RH&W%*PNe3yMX8ySg09&Q4-Gr32=>m%lQS0W?a0a5ozQlM%J8Up!ZmHRCY`kG06ZVgm=4aH;eAFZv9y-?<pePfq}8YH=D7F5{P4p$4R%z-Ct)3s8mY%3@WhSs=-EILjc3GEsj}BE*UT`AHu0-9#?Qk+)wVej)H<2xrPd<1%LG{!WtFgA>ZM@(VI-1OK`;|4qn;Ylck;zZ*KCunjc-$#aGFSkM17?wf+kWql|W2WGYH}p4M6Me8?WX#lI);!K_zpHzvU!@#DPPX049K;!w)(RZ=X$89RT0mm22c+zo0cbYH&vGWvm*Lck6Gt$%`GN)&$FuonUc4|2&-o(r*GV1626&}vtqPKrg{b6Vjh`5B_R6mNDdu<ptf|NnaQY@mKArv59Hg=1lD5}WUT=>g6~TcmijDYE>D;bWP|LZ(^u-6zvTAP+APR5F09Qz9e~ok~Xl^YTBaX4`US{-qsyn{su%5}(0O4oO6<>-8?38C9w{NU-(cDWE`AmM<Of>^m6?O`2gfl^~S-86E8$9R(mc3Ar;F2nJ!NUp+g=jouf-6t^ySS=&Jzqki=i3-EqSh9asg&%68e5%f9jU$goSVK@#1;4VTfj7=xmK;XJaAvSKs&TrLvHHLKCa&j{=grrctG6o2A9CLoR7(ci!0ZST+CHhf5;I$&HT|q|x+%txJyke_#0ARcw_0NpWZLC2xknp`4;<Gu-&x;4yqha$Z`(W-{W?wk^Cy)gpTfU6myB>j{?h?u7zLThtWNMPHVx6``G1s1sRHmta8hSRaI9d%1G12i6=~oB5)G@$Uv&GHp)oUP;=t;1H-*rF`%O--jj{Gm9>+%{n{kQhb>w-wet7fads+6;)p2FE338dziMqs~B(pk@i7<6N_6?g++YwvAJP-6A+pQ0k}J}L_~-E<t26J3#4*Qqj44B(#uo9qnl!0-<6t)G(+taHqTGH3pRff2qzsDfc}E2KQ;%yVVziPt@-Tl6ECfPr~o<dR3M=J&E=DQ}61c$EUi7m?6+FZ9ok{(!jIj+0_Mml0=*r(c6&o&Yga_Cd7pCGLPiW}$7v#K07}rPx@McU+;g2=U#czE6}MDx_j>lo*-H>!aRaMK(?lVp3v^F<_6SWwFjZhx@5F3UtYLtx0B3F2Z(prAxyBDAa4xHao?xfb=feT(26qpm7c%DpLl556F@uZ3|0qf|sYl49$8;GI$9Ta(&<cD-xQ@Zv3V%?VcFccqXWaR{S%?&B6OpjUzI8JD^bHJpywy9zL-RM>ASDnzIx@Pq+tPW26De@}Q&BnnL}Od=(FzNiPtjqz+K;g;%P^7^4M4ih0G|;WM_Li4v(-)Lc;CxvQIfigr7?Jpq9bK@-iR^7BS1=y9xo%@dCV>0*Q@jG$0HVAO~|>~PmDKzodvBKJO!<^R(^e8ER^J2b8WBF_jw4ch07!jO@FiHZl3y*z8zUpuLV?5P=)(Kh_)+smGV1)K=erCTew;N>B2di+|?29Xu_C?}5$12>XXhBAMi1!YW$OOxK8#KvwgmK;gPj2rA6%!NT7Hn<zI*cF;MKxwScg0v1Ka=cbd{oM5Pi(=<Mli(Q)g{^~88{Atki3=p)$hEcxqYabQAqx^X>)#+3Ak*VomK*gE?S5#mPm(PB1bfnpB_%bD?Z$tq=Ov<to@>B14Z|ZQK_C!m3{+$YITidC4OlOG*+oEMw8s%wVNPs`t|QEQzNK!=u2O#3jTO2Tl%xJP3`A5!q>OA-=G${d!o=j%!=5DyW<x6Imrw}r4%@&y#U9ZYZd1F)pF8ANc0&)p)p19)NIX=(FW*tvY>!~KS?0<YV+!!m#tSAS>w)x(5AFQD1F@zdd0hmkb&zfMu<eo=N!`|cO_^XGWI_W8_vn&yI7$#+-0O4Z@f>Ljf(<Yv_C5V?L~-1pNJ~p-kYx9Wq)ia6={{umre%;9E%e%hgffg)+1Z*GRhk>8IlB(9Hy##bI;VK)s9`+GWB?We!yPgmEgAvj)I~vJDQCy%$X4+7oRe{~M7K(;cVEF&y-hGs^|c{g0~eX(xfPuJOBVs14)XlIW4fhw7J}aA0ILJDUFHIEf<s7>#jY*%DwMcOzSZD(m*ncvgBzPL8pAv*SVkX0HqhIG%j&*R0Bzv|A&s;uvA|il$(LQ2Mvv*ns)94)c?i^KD_I=*ZnGvtO*Q0-3ZkBy0iKWIV=yhG<}l;P;>X1Xha@3t%z#@1&#)dxCk6zrzTnzv{$DJrQ0Iu<fa)V1)jY(P{hOA~3(aI}P{Fbv`7?#A%`;!sy~p+p6Dr7MC%ij3W-lfv5ePm%9JERDByns?JAwpl6A3qW0`nyZoTh38!GtDD3OT&lQ~TKPr9T>oLd%~Pp{2x@7z{CehwC2~i2o}RSi)(7@bMNPw9nw_Y_6c8jq)HHLorz89`K~rJ<J2kNtiA6lI2!SlL8&F@Ilm%7YKo;RtzyZfC*1VNt53{9<GdB)zunRwW=)$hXA6^MYeDZPG=7>dnyzD;SIkcj*9WO1J(+Raffpdn(=sgJbl*0NaSW1j&oTsK(9W5EQxqKQwp#*bx2fbNxQPKnK|)^gw!cSR6-dYqRR_+?2b<!Hk9I~9)=RF`Zy)3tqfC60<TE=2BrD1L6;lCg3#E?a1OyAi#(JXgI($r@&+UtlPNbyWWgnsbYPYmXX6nUqP!>S9YJeCg%5K^D~x$a+DS(uD@t^W--wkN3K{}i{Oo!zd_#E9?usE)eCrd$L%Pt7uF!qG$2^l`ggQkO8MLf8uWAD_(ftxQc|SDzU{IduPFyE#2}545I9h%YTly~o#h1!DA63McOv!sUgBIU`-^PZ`5^#R72kiG$<E!1rp5<W3mxjUWj1$e~xO1A);;N68MYC%C%zQQhWon27gI&EZfZED+wdw>GUYOGj$14EIERUvcaW;jy)XPR)s@rEL2$efd*@PHxR+E;pe3w2@R4Z>O!&%6v^u_!a+9T;u8^(qB5OvHj-ueflnQoz{bn-+nvh?{>L7)3+xV8K+MDz!ZHzfczjkt)}qlXK9XvM-A6T?o{fjHQNl!4x6GD0t`wGAkR2vygxs1PIo@y3Y$F|XpwD?{S_bpm_|2bu5#-x2x)J|rh0)kEde-1p~APS!pS^9TH3#Q7&Y;<QX&L1?}1!_1-cxoF~nZEXe~?&KQf^trKcCWbswO638!ozHqPhv0)HsV9%X4X$(uQnIK%89fvThXg={-R{gx&=jfD(U~i(Blzz+!&)E%>&a#97_iAB5FiPu!bBB^_o9<06m>|arl=ugWNn$Zh8_+IU&%^TmWfG%3*85Dsq*~-p!>dvo70bF{-aQsCUl0V*gHL&%H~j0K+4?Fd?^7q+}OZJ@n!sHY}dTU=`%xLBNFK_@!%9A3Vqsw(0o5bC<<M+;AR0WuK~imxBVeHf7RKeF;~*pg3jkHf$=_-!<^qc<KS@hsJ|IfUam?9IxUJpU3!x5*C3bFphJ_K_Ph3s;1h@q4jiutqt3bXj%iLjp#XWa|CC_yqk#{a32$HNJ(>mb_KiU^Wj_AG=P}6z!K!hx=~CNu{gvHfAzrz=!I6Jxcj*EpO`Z=o(_7+R*Z5p@soxIFp)zjSbf|IsaoGCt_D2Hb*ukx^wf(yZ(Hy5dXF|xw8^YI|ShwvW0H$LVqC1TfKDN0Wp_48WuOoo7>@=$Njw0X_jvAXHa-Z(|DA?c?A2#C?$>}W$^J5s4%)n1Ow5(ZZd*wAPWm|DP30Z_mb&5X}h8RlcE{t&@l$C^wo>;xqiZ4J(O<DK^!cBWllQToHPgY#(U+7*>IfIc6G8UMBdVu(Yr5Tv~`(f}XXG@~&Adn%2lOP2dX_NlgOqCFo_`3Oo7u=rfTb_FrtT=@Z968yBy9Xk-xp<KJpwQHBkPZ=d%po4G(E>#)6%Htw^MbxRLE8^#17ZaF2S>R-1-SB-juVcMUDJqow)QUrmbR^vF-ELWp5=n#kocy6jUQrtDoevfJ%$+9>@X_6kCp&p9I0g_%<$^_F~eIz-+75I@R>UnDQ`(YBz0F)`K77m=ieW66<8CxhBc%CR;n76s=-Ui)k_0h8Pm}P@pDPGNpTN_(H<YLLx*#c@L82(Hc$Z%*|s9e#%k)y<8Fx<5H4O0Cl@Sw{lyU=)EF9vumWBYm>NAVF`ZX2+NKANM9qf@hQkouw7!ckQ$Uf*qDp_77$=q=rMG&ncU9CS5`ptM5T*8vkq3to6ajo|K!jdg4Kp-`d(c19yxkWkT)^JZwz1M-bNMKbN9yDU2i_hWz-UI=CHOhz)-%S(7`}LPZI$*MS0o6tdKWC+S=E>X>hHajdSYS92Ul>(_}S=Z9)#SDoT|u#G%+aW8nDw7H*u*{Ub5dXn?$8{VDoEGwH~zj3hvBZ`~4!theDRAAX#P<^z2Uqb(;lD=+bFPA{IJUzZ~@KwG#a_9U8z?0B_OKimfEmP!htK8SqHQx;^b6P>f{OV9xaH;~x{jae+~FO$*bHUxxitSruc<mq7U$>5Y9u`?JwWbFBv4q44eW5d18MqExLC5!`Dn1g;SQ&ApCs%)F}M`Ffl$>`c=_(Bj*;SlVNuC&V$k5WZ)=Ma7^|k#&Wi^cRfDYD<f<7ya_AQglV*nIcQYK!cRJkP&ATNlF6Re8;AC;4QF&5QFY@dsfm!+N!4#v|6==m=h=jsXQ>g9JnV$A1&OFzAO&LIb;@T713_?bxVSf;Tq#C2Y)k&rJFJ!kly!jnn&0qTEkLAf)pJH@cadus!6!sF^7O0-7(<WT2U^#m=##~Mt~huKzCIXz4!=wfga}mcZ-pV`{<!@=9X#PCWTP9%DkpL&<Tc=4OE&IJjn_n<{tzb=!7^*w8ae4Ev$!SKFVm>7>$lz;WnIGDdWY^Tu2;<2D%tdDF=ETiDApV<TSUaM&|}c@Fn3X3CN`W9)t{(JEyGHpci~`VSo|u!dQX1c*b4%IPi~MQ1O?zg|B)$p|@oRan5rsaj$;);?%~&SB(v)14lYXp>m0@$W+H!&dQRjTXDmrn6Avo#?JzshX+zwwqV8Nej`l-ff_ZBvyz2JTr(qyQ}AdtS=*AXlMu<oTk_^1oSm2h27MPm!5=qx)JIvL$_2jx3R<m1N7Sb}(C08`2KCKRSJ4SD63!T_op@)&x#QSi06`q@EWiB$jvuj$JM7!h7S7RLO`Z*Ppz=^MD8p(66L&TxMd+}<Yri&LYg9st<`2L3?Wpanp1DZ4f|1z51EgE_jFi{MK|v}qlf31n;GKdb4wONlIN?~NXRp9LqGqMwgE3gg2dg;9-fQb21H^&x+PPMU;A#LnpxmvzW%G__>&cLm`Ib<$Oml8*iZrk0*D(%j=1R@jggAl$vEs*M+z5u(2056i#u*J35Sae+RuZ(fJGr*|Nc&=y<kr$?={w)Vr#oqZ&;ndpsf!>zD~Ai}zFEMyKS->>YZx#bBnJB`5Gp3gNyOF0Dm}*bHS;2sP#tVFD_MTRPQ|F1FzjC+>g14{rzy>p4&z<>@M`JfNw*(w)wvuY&H;@a^OHH+a%j`g_sK)H`MvsSOYQI*0n^hiHh*Grn1KcYG<efl_H_%<){Vj5y*WF=hYXi*amY7z!v<Rw2oh`PPd0N<Jb{XFhld#!b6oCS<x-F&tF1R0fgI}4OW`~|shus6YtP|7xE3_Z-wr`79jDOL5oC^rd`Lttc(f(}=hJn#jYbMG`LeLV*^`nSzi@dQtu=Zocmz4n5tb$Xm=KG;st{rZaphlEm~{OyFs9XPXOe#&NNy*}a7hIjTzv~vyOF*?MB`U@9O@2ll?XfzRj*t?+#@9O6@cAoWYvZW^sgImM-gLH5I=J_TABn0dooaNGt~~NwsR8~DKqcTln#{u&}i~FD{f7vg`1}3$m}Qe0UnCd2rR11QB%8+)hey5LTF0lMYWc_YLH<#&-%4d6`=bzZwo45;me1q;KPeS3ug~QyH7yBJ#Uz;x|M|s&8gs##~1Y9e(g}Otq(apqXY&aKpumPym`iQ?}AEa0~iqozHfON3HHhmJ0RUy{YMD5$!27TWD~-vBnAOYTM=$A<O5RRyMf3K-vM$7@k{$$y;t<d6*9qk(=G>Dd@o?+J+`$^^0l6}Ylwut2$Zc+_28|<0woTw^^jfd@<MLH{{yz<!jFAU`iG9Hl7;m~cEW9dXC-XVfM<xqeq>h^d`-Z8D!l8t;_zkqs_z~30p&=GNl|jhy!;PJ!lZS4i4FgMu!0skdgbm!%73&leQ3@7fn<?gKQtsxbfHn_GcIaJ7uPu~@;FFSh{zjcg~Ztb$^PM0`9^QDpcxKXkQxt}J7CHv(E#@1E`k65Vqg-Hl|t@%Ukrbw#8Gy%J~q8>XwJH%*+qkdcF2-5&`R8Ts8!`>Oh~2Gj>Q@r`ZkS2CE*tQaGC9mvf{;xYt)TDmMI699%hf83PabHxU@+2n=CNu*UJXW@9wZQMf+u7PuaXl2%AQ53dNgE{Y_wOz*Z@@^z~?Jm&$Dqzl1SIGh4vljvt&IAItAMU}!oF|2L{^26LY(qC_$Kl7#mBmY5pAcp)vH+p+*Ah#-_KUs51|$t)nwj?8HWNdachg6~KQ9uoZ{ya1Nk`Xa#K8BofuSsx7ufw7gl3{6WRMgDl@Vtyp*eUK}AXk~pD+&FL>6{OBw3{Q+Sy+Q}FVH|i!FrhfG$oh6W>`E~XA{a0-4h*{XcNWWGynxmA;xIb&bl^GB&))~}hCqlg-(Xa*i<^O(jzN9xX2$ryD!AfvD<&>`nVid>i`DD8!RXm$Agqa*BFgVG82{c-7qmdIHNk_B#?t0~({<Oo_7%*f2bqD<AJHg0kon^=?RsVuk2?HFYT7k7j5;Qj8pX3vHf?1)JW@5lZ);lzya4}th3ISvaoKNm;N$<5Tbw~6(Pxs1eq?EDr9;wKd&5xgvw$jYZ)X47AAy)AG9n6R%ao;UA<9+7CEcbDn`$B5M5H*hl{~>9&)@_Y@b&tk^VU5yo-{#hVQ0PUx_yPp6!LE7$wKD!uzqc)4J!{&jtijH&-&jQV+$-5`r7H;*%KlzfW4@$pQFPkQ|gkCEKAKp(|NiRu10H99AOZ3wEJn|fg><<hOXqUBDiYN%%;hbu>=)#2D$u4ns@OSzi42IAPP{f_D%B4f-Y2384G1VU=rQYA|CBD($&o%zK#w}gNg1S>#J+i4#$>QTh3S+x~o)xq;VyZ`WT89Ut`YHAOWrL)tChiyO;rK1Q*a-Bavc8ng$-~x`K!H5GwZS<;$Mlm-VQ_(W%+i)2Y==j2Vam6B)&Z9IWYSVFI~hmPjh9GznyA*5xJ26=0f9$|mOxD@PZxyh?Fp^PBN=tzoMA9AFP1VCOqExYU21Oy96{OR+m7r=g%p;uUZBPl-wwYj9?ce-FNg=1py?_dv1fdmvxC2a>tUHFAcRn(-1%bIme+hZAfUyzKZ*xkUsG#?rCrIb~EdGP=&3Jna)Q9rg*UinCfOUEope=%pWJ7>k^<1o{7706)KGRTPEe?Z|QYNN;Wx<IY&GIcxMuubNF0#`7Fv18K3d&tF^-o!JLHt%Y~1iny9H2r9S&7`U2-G77jlhY0eqEXphxPiB5lbp*uDRS?SMj(ag%?U$$8NGK_LI`_w2b_dk>GUMF*ecvN%VDh#C!D*B!&*c@gf_luSNS1=Xm*8tm87>o)Zp?ne!v)`81SYm%pA>@yDZ4t(h(n6*ekFYt*y};DkNj31j;#s^9SVW;N}|<kPdYhD$S_GV*8724Yf*^ft$6qjmEOj3uUhd0mkLVo;ZFJk&JxJ30Rk;n+`>ZO7f1N7=^W^88xZ5r5T;<y1`oB~^7ZL8weJ<8@)&4wEGrEs7B1fE0MPopP8rDGFb=Che{<=d#aKegQ;^<AKW7D83EJ}OJ-hG$fB?WyU;n)R&K*%y9gtXM)N7fnk5a_#qU_f=hgKXzs-ah%TadTwFI{lqx__^&s)m*H-~S>2$FHqlPc=F`-|FA3ah~OQ$aI0zbt4Y#kl*&7^4q)9Z@>Mnx}?{h)_6k;fLItI8dhTuy&9OAAWgDzNMLA+(zL5t{-AmT*6=qT$TLIO6ohSxVlAYudc{eRGHTjIEWH5}vy-!h&XZX%Fn?smai^bA5m4F!$C;^?WDRS0HpsK`^B#cc;Wtij?XXP{bf@16l8wi1+3eAEn*R?*5l!rtp@ITeZr%`=7^_7+34pH~1h!znG_c8S>G(K_k{rfd_A}ltz<LA;cZ7?LEMjNVB5mt<Xq3O25{B+fc!T&qiO>qm-{TM~?=$1z{Q(qK$HO~ShcK79S|$LA+ZKAb*Fmznzw_(9&W|z>ExeSClBg18jKYSAMB_J>&>Yb$0GK)Uq<)3uo%+_z8J2iq2<3L5qUqF1(6-T3m5tbZv)D`$T~;HoXOgyyKuys4=dUzE`4A4A(1)sW5`G=!*N^p*Lw!vq;jWQT$+^!`jYjTOjlIrWSm!BW@^l7F2^j@}a0x-5c2x0;A18)8kiBlB!d8+C63xH~WQakxY!D5ocb&RW>p|Sy9<Ggje61QY{@bcVEZ~-G=#QBuu@?!F-D~7<TIl$&?|Vok_RqkU34%{|ZmiHKte7M5g}|veL0<v}O)Km^a<IZ;(yFyi9@UWmJ!^q@Fsq$)T#~gv0-{SZngVQH_r0s=8qfp<fix$MBL$VYEuk;1YR8>VDGa|0$XRPD*0G5_v%k;jqgVKL`^22d&_8V<ag6G+BD^Lz5rC`X$6IhikO!6^VnUW_yf~?rd{8r5@x)LvhP^EeM}xw423LHbX$o^#OHjz!-D!!i#>_2j$+yd(8h>jOC#wTj<s>@60txib`Cj>RKdm)BXV6OETD@FXh4T+<P{*!<=r|#K!Eg$*hH{0ktU2r#8qIk0V}o`5VXT}-6ir{Pg?Pl-vRBWMlc7g`0TPKul@V~nGRBDI?-(iWf8cR`&n}B>f*6}>75Aq}t?=1dcKv|!akB-ywVxS*10?y?6dxh^K0?y``-Wl&N54x6Ng<pYnEH+rbf<<HtS6SCcX0zUyumA&V)@+<fhqCPYP%1rp^k@sn&39mhw-T6OUZ6TA8sK^ZiN3ghezu>Pu$)GZ4D1lpo5K$aYhu&C8G28X}C;0k~Rf&7IP2id_lF2!i8yDX-y|HN6yHST`*NCk0~F!4<7I>hLUBGQhUMGnVktuoZL^F*T0g#Hvex$?t{j%UdDjQLH`{M4b|0xTH)B(U0f`V-@!W>&QcWzUqJJbVMfsluj}YF21X64ybNJn&qKhH4C5TP)l+%}?y#S8uT-9cIF0PrLJ5BXkgER+I%rALM;`LBEjS}i>~X|RSqJezK+EKb+C#>mCKIWp$~;<omTXVlN_jsr2yaPnctGSR3bLJQT84?@yV7CRB)sJT3k~8!HXc|1BmKWZ=>R^4O@_ZAyO2u)*%ec5v2=lY^=36EH&i3c1mL%kuo>J(_ZYGc_N~BZAiqtL#}PZH1a5iGF#Io&5M30kNNgx_K%tmFGMTY?&jUOk(I|{{3$z?#v2Iq$?!*1xi|nl1?$3sv^WK{wPAf37+38}(W`QaRWu-vaEIIZWvk0?&kP(eJVXcD8AH&+x9(-=KPJHg&ORA<05I6>i_9<W+>BRp1<GPi<o>PS|gyk6SG?}DyeQ`#&tIOe=t^{x)>z=vL1w8^f<}~Z`*YMKqub4QS5a7EyyoFG^l`Q7V;N;1{%JyvdeDx+F&MZ|7KFNTylo8Y1c3&6AG+VV}L@(+K6wIGR)P!lqDK<p&1SZ}(H+=EnCCCnS5^9GcKzwN@o4UHWBBaF=t8Sd?vN_F#zB*xN+iDp4qSuaMi~fYd*FM%!;QdS(mMObH`c+Qq?m_{nY~V^~tX{EFJ%3}<+4jq)v+034+xKk!e7&^>BNnZ?0Xw$pc0+@wGpbL>=g+}#-|3`)9llGy)U<?Gm-Si7dT007z<hSK6JS??E*9D?qOBVN%1I)%cHPMLnWFpQy)C95Vk#kLybyl>`M9fv`r9+ZPmO1y-{YvmzC|zDtO}t^)0$r2V$D8)J$Fxjd28#l!K@9Vv|yOJG?Tip)n?C<h+_C$(_3C8&8EE@J{2t~o8Apyh*0V#Wul12l2V<P;x#m*I5V9c9I*(w^Ypcyhp{i%jtf!Qn8KuLW_6bj&{J0(=%KPq&kYN*NGhg<l#lIc&OXQuWf};-<BMqV#XurV>@Upb%<R}4%Ck_~_l{duZmd$5!eeJavjA(GZSek58lWxn-gaMwnwOytxe0Qi;@SDnDLHZI=1D@8p*A*zTIplTq6uWv)Zl1g8aEdd4#ZW|1CDKd{hevhh4_VDwKG`G{L8o}?cL6i;Brd*15x1L5a0)N_ycrS<qJy`=1QaS+sdMF!jgH@adABlZ)a8>J`%gC1)_H1xx@!OjXFUFVnni_<Fgud%|^ec78n#QeZ42ZY7*>1R-d+B)XYGiN5TBrK!PfL)#jE8DRnF`cucEi?rYmH#Kh~Su&3W(i`74Sl0n{44snpbhf>9Q6ETeu_Z<25XXQ*4TQb$SKWIGPv^~$a)4DqD{hg$k*bnz;a&I=_9^1MhmhVP7x7!ajN=ml_q6X6;MaNzMq?>dAw#@~xQg{@7;DMUcL(mkO*$P=Yy6WyfhVm3L7Q2>=p!~CvwR{sp!+eOCltFNrvX@R7e`G)+Ax^`U+Kp)4!SFioLm7^xeheT><fjE>31pSlum6znsZ7*0{s{yQR!HoVi_=)v;DtP>E!~A9g?_iJ0YPJEoprAH6B=(aOgPEC0i%+c!DpZ?MyzGVV}hC~(EeOIJcao<YqNAzsi|CxC&RnU0weULJ1wvG{VoLhn~5_=y4VqRf|M7lqEXI-#P5t&Qa^W{95o5GdQMni5(dp*U*{xYY!~(%_0P4o{KCXEbdb@v>sGl%a&Uh^je*Q6@M1kqF@u=Csy#`$?q4*Bdhk7zC<)_E%ndkri6?5;1su~Sqb!2alwCN1i`7Hc!=r9rtjXmH3o%RhXF9l3lKW#7$i%N)jmK-e>tkPm>TQGMEA6}JK08I=&{iavx8s|lxs+k{^IIn=f7ue^uXm*ysZOAY82SN-Y3sB3d3giJYF`8{h6%z3=733XdFPfPT%;$D5<V#054RcOZ(`V8hE5@^8kkEru+C+?VS>oeK0<AI;*<TlI}6Iy>_0@9^<SLv<^UoH=@#<i4?&RH9@(>9Yh|%N0++GqiM^}cc35+LO%zHp#DNV&1g`o@E4~+-NGF1-_ukW(g716M{Tv6x5~b11Ae2YGRJG8`I);|F58hDjrWHxZrUu~iG@OS&4;9A<ZjS@5Fxc6hWQ<sF;4AIdewh4&AvxF;I+nO7OulvEyHOH_dTJBUquB;CxGXB7v%P3$l(2Ig31hpYcNjU8Iw@9rwzDD^{;zVZ{$s_?YS=CfUoo3KWR#*%vD=0GO4rY?6lQBM>+fF1nVLnCMOgqrqo>u|K<kwBpHaQ-m8Mypgkk2L5d>7RdJ<n9>%hvsun@5mk%3&wMg;dAolT<`C$9Ja6+iiAI1}PGzXnlJQbhUy2Dye?n2#9aVKA}c_hRqcSj@<2Xy;u(i2VLKOm647&1;PYft|N=lZ|xq%=aRkoe;BMDqZmwRy4T{iEayobSm1FX-|UYcP&74T1|k7BxRB`WVQ{{osti1V#+#pn!63A@`87{)}XW+hg^m0$vhq(d0ScnT&oY;4Li8lX|wDlKq+l2ByMA7=jYL#3y=hl>&7%e!DS^N{(%3!ejiM9m-Sss-_*USg(7`>Dca?5?f?}5>iU;8R>xqU1mKl@il17%Zs!>o7+Qik-*!Ds1OT%Z?S%usXU{0Wq}L7^XJK`ufO;BA927RsC|9d=tQKvS@rF>_Ro|LKaRPi?(^`JbbN{5YfFD7y%enAaav>*%aCm^q8_WFp%wF>mu|?-XkfMr*vZ7Xghnz#z+#^L7)XeX%FO;~wKL$KV;rBoP)>O7Quq~(j&Z+SqX9cznF+?gWA2E&zBnu<Q#o#KguxU0RNC8;i<AzMUYntu@$~rgU7ZfY8cRCLqxX$<ax1;_R9)L`a{up42Dnzj~@-^4r5OuYtii+g+3WNSs2AL>H*YJF07#}Ft!wKJjg26e~phWcy6KbWco?@g7;UrHIPH9c?+_Fnb=!JAirQD=wusilZgOdaQpBX%G;?Nv?v4o+>M3uhjWG1&QwlIgS&A-*QnikI#%xEa*MNRo06#Ava=d=Yne05M$^@kg6IevzHC<BwWXsC0noVm0Oc9k_sm1yFKpMNkNFp8ZMd@w9FTXDE>3YIVVN4d9xDAKuuU5O!i!VIH?R8i<#afW}xUU@-cgcDRXpN^L4{fz}yQ1gB5DexY6GSFfLFhK2yFm1VG?y&Vfzs67(^fG~t>|jukoQSZ*jV<4rCeQy5dJqWGO^%5~J8kkXa!OoHLbR;mUT9l=#A8qnc;X|L$j*M_2^JG6gwq@?(z|G8VG;qZKRbqFjm55zW&9`=TYO#J;<TKEYFY^dBX@35Mv2H`{x=Ox2xvg>no+$Llx%&ao%i2(RhnsjlbzZkLt&6B({e>9eLF>oq{*~D$cvyi%}Lq=^=}=FG?z&WQ~EiCp(b;)`AE_X&FEOa%M?Vecwa5LnGjbpi*a(}qwOpTs!~KaY#mSMxi-fyh-y9F4ZE|{pnE9TJ0#hD{bRE9(<{UKKUt&$Gh@B;EG9V5q%xh`_)V){Ii35($*3!*u@dQ68!W)7)4+CC#uq{Tjhq-%6IR6Jqp$54BJ-IRaY)nw+i~6%x6<E5+9Al05N7kw_&taT`w1_E-O5=KToSxD5!!Km?yRIK1^S#{`>RpN+^M_9;R6v@`5#fxGz|&@z?<?hrh7s_EAo1`mtAU_`B>*P$p44HW&UIcfRC{)$frwA5w1F+6wb21%xD=_XEn7BGFsGDhhiz9DzXqgwn#bdfks{`qd0@wRx*tL^%pX8za~X6#5C$NEG4F$dMHHckBvoNqhqcZ(=o{2rLGyddu0Yo-XNu72ks1BAlL`f6vvOKmdNcG5Qp6kBN<b__1n$y8kENn)5sF*TZa*$5+RC)@=BbwB4y_JyuJhf=mII&M%l}vhBECbLG#g4mMw^`X-a18@{-<TY@-rJ`I5gMg}S}RW`;}eh)yvxw#!yEFFGJ^nN~wkVMkp6rp#&ds$#OC2Es&wW;NM?&{j)YZ;%`^BS<qkb=){2vu^BJ5C%S&^ir31gm-lq!&&C1iIbOqmCLs?NEI|c5hz~unoRtMc52&exdSCrVdPeVOYU2mmA11kAbDVmo6M{SWC;u~t17K&U8u3qMD$(}{&LJZ3k8<i=QMLTY8b<&SQ$#OY>2%is4aJs;NZ_eqAS!KG}X8%?bq;pdjU0S)PKN8@V0pVJ`WVOFAm4NN?>%vHtD>ZO8NX#v0v8en8P_&<j<ovJ(nnSP7Q>wd(py);W5{#R8yXmympD<HIRq{JT5_&W!uBxYiH*<BE$f~lAyY%190fiI;4k6BE{V{QFqpnzftL98p+_7*2HAH%_D^uhLBgW;iS|QL`4xSQPGSz?sK$~9UXedEY;R8oH>~Rjq%)*^dnFSz`M|9+Q|NvTqwHj08H3?OI*PP!mwH>R>8?6Oo`Q-@Cg`>`?6bfdhS>&^*~D7SCBPUe>Y^2$v!v4eQ9*d1c~E}PCrZ@An@#eeDfZ0na$>MCI=*>H0HuvuEm|%g>qp1OZ`$>fXF_V*kI^+X%~(_h)zVn;SRW<j0=^<dR<L1N~&n~O#_C5aWr5S?D`C7nt(NuGhg%F1W4hdv2z=hNX)3mmFP^f)`nts(~SSp+*sIvpRRSF;qFvKAF^mJs(q>oiG=MS+>F9Bdy3MzmL`~jb!KZ`UqGU%qP2d5)&)0YLW2glX&3CRK6h1i+K+2!@``~)c_>DKmQ=<6Cjy=QXR-@*q0u7}?TH2j1v7g&a1k`=brYu&_}1GB7<#4|Cyb<xr2RBlkd%<`VlhC?Mw}o6R9hf03&|dmJhZU!9~D9qF<-EdQu-*|fC!bvxZG%4tr0w<bmn`QIB^O%rjg9fKLVbktEvp_u2@9+J69T@#SBe|zNm$vRRuw&lr5*>a;mQS9OXtize*^xMIX^_Ufz031ZOKx-ibjkZ`wzY+OjWL2{xFgpi-_A^EsYqDzKt?^3U2VO~Yk!-UUXkV;-+ZlM9Q?BZZ+|a;5)q{|+mm%}}VDhLa-?)Z@Ke^N2=$;|l9dd>%v42nbmC$ZQ_E8PP<l;<elb5k>tjT6+TiU-bQIo5PurNhY{Y6e8AGE7RwAKs^P?-vRoM%;OSp{EU=MP>jyJNt$eaXU07O@oKzNYEI0G{P$;C3g30s0A8p=_(?cQ{f)q;fDavs(T{&BAF8KIYhy@Gfq?~pZLlj^l7oFsr8HNwiv{p&j=lF+H&^1myaB0VDpHSz3oDOwQx&%Y3VTEsJkYYZ4QNI`fRw5#mG$`!yVVHz(H_y(ajyac56e|NXBG_GG=s3u$4Tg=mAx~<n?i3O*(A8aOS#|z0$u@T0b&8!)ZGnDIV6W-NVXakQkk+(!q}_J-WPUm`hQ1m!z^m!YLm<5q7R}8W^rVbc{M6pq>Ybli#XB?Tbwzj65~_2SIc+bdc_PDP<_gILKVWrW<d@XL~SJ7C*rmo02F68g_ep7N&pZFJQ>Jvo=7;3`zT034$AhrqTW?S!79(puLnl&ll~b^dCa>`%{`E1u*DjGkB-fS)d}gJ1QcmcYdWU?vKW-kGka@8l&LAI_sWbuRRU1u`K40n<OI8|Eqzt2CMmWmQbk3Q(9)?tZ<89B-^{Twt7WgxSutH%)~2Ya%mPPTnZ|Yv42&H(0!X+zRPzTU^mz$JDt?-YV{GXN9gu*gjn}c(QCm=*+OF1Xr+42)dvBFDo1VKazWrD!{#h~gN&D^h^!V7q9P8}iUoQXk;bGu;s(o0q&gy9fo~k4Bne@89`^6k}%`=mE=dJP9{|;p0zMl<=G#IJ1X{P`G?e3!~FT|~5T;IzU0aNQ#l(`>ITtFVk<0KJ4o(@xD@!J317>~!fL}<^RlC9Gp&(>aQ_Fgmk?JwE$(f)Wb<K7M<@Vpx=ps;mLn%S0=6Vz&O7$59scD4zVM#5f;vw1ZP4MGG7zgNCjfPGn9+_Zkcn6=hbw1yD%GwCTZe4Uuy|2eV4DzOz+y&Aswx|U%r`%7uXmQFk`X7H&db<NH@GmJBj4FZwQfv-92U!zI_f%!GJ5a<YarU@M$35UW)Y_V(Ea&`V}mQi~xFK<8PcU||j>$*-;G4^PGdPs5`C>&g8QeL4Dax>?xt<^7eI;*5^!Jqe{;O*5(2j+V&N^mY)d13cj8Ya_wS!Du;#DOqEP_W@_o~@K(dwXUwhdNU?bH65vnJ^FW?Jx>WyR7RlUG6kYt_Dk!zQ<_7RC;~I?xmSbdIUc#zknP@(a7UQC8m(I-i&_Vh|~9KA7|Z?x!<q2XPe$N`t_gF{AY$;Mn>s7b=&jy<^FnSF9H`UZQidTd82ZyG@m+Oao*~QS^@>4;zLU#bZq8XqQ0o|l?m*ign&|cUT%R{EOmq{a%IJ`PAoZ}`qO}nbTliYoT-zJ-)5pZ=bUrNHwMAi?Ct!j>9Fc!iD8j&d)gZ*tr5?sqmWO$Qv`JKsFMUCZ9f`W>gYg#03#wHL@#@rB}+;^A)2jy>4<DHb$acenw{CtdfT(!^|MJ}|I%A=*T$T$w{dno^QdAo+Jb4pWOHUOZI)5$trClvpYl?vfvH#;w`S67E4@cPk4}R4CK%V4DfD!50=?ua6xw`7IGqpAf{+7E=Bqxpry>X<PU9wp@LR>V;;vquPW$#n&(*A2Jffm2s%~Ah*^Sd~ouXU86Ao#6dC3YiA`mLd?iTfk2S|^6JRN$irIx;YA{|ag6DXY=`_z4zqhX8|6-gWgdJ!wh!Q#N8+Q5Npb!sWD6T8<->Cg9m>=RpSHJV|q(ugaz@o7)$Dcx`|DYi6D{BP$S5K}nx^WmukKn^1_=WY`#7;)_B+1q61M#G!#EaSV0R?03=b)R^hW7X6qw$~_LZ%7=6$}s2H(GylG92-eRxrrs2s#~;xxvQ>Js?5QIsVNL*lnES+{hUKofsoF|(v=7#rPLUt&>@`(U-nv4m2jZAd}1c4uEqg<qY{zwB{Nv=d^+`I>bffv$1fKa7ZMf_i^r(r0U|SUg+(M{Dv_B15!;ZN&m$wD#@R!`=F=b}vcO|b&z_9NdVsv-F2N#33ri|;TW6|C4M!vs6-T2SJAb9iWNNF^?-z-(VkM>A@W(ZF9c^I{<4Q`(N<$LS^6=hNyj5ATJug#Krq-vW?)NPNztmgHGIwg5;{JN#m-*GdN<R`?Dan8S^sBVK?VmcVl=?Pr00;;GgD?OT7$lKN#PMJ(7L3y<PyAOJYlqa_-Wr-+0FX7#KMtK!`pOuP<*UY&)^XHpWP*`2?>tasj?XTl-op4XI{&jvm=fYu+L319^F*Ev0YuEK`_?=;WFfbK!!hRjl35FoXp6xIpoWH~i^gan9jk@-uvnfp<c8s>zSWM>Lp4=T1Qf-J<NT8m!;1ra;X#Dc;KRQnxctybDZg$^L1{?MRW1c{;m&egaSJSrsjzw^M-f$HF^bNs=tj^^BwbeOB5YsVW)Ai?h-i*}P(T>s*4u#nRPjhole7iMUeO~e=xmN}N5C=%?|<w>vzh;e&+=x#MQa|JFG2l8w^0_f2jtPdbhVNIx_uzt!W=ZFWb9xVbVrNiLM77i*w^T+XJZ2XqHcPVeZOd5_UR7IP@yD;7pL<gFC;Uk91x&%J03cjkeL=FuU8#{f%S!RFhSI<x#e0tH51L55!y!}MYl0?x=(^^{G_yzFo8&?VV3Ht^6Q1;^p{jmnzuFakY?p#LzI4&#e>{VYZNp+!{~`PoMb!&5w|SpvX;eYkU{y!(cDW{ivs%;forv!q{bX^&=5vbMGYsKRx$?IiS9C9XwP#(#6~6K;3)-hH}{83>drmJXnDrc+RHq{*x5CltCU}ms9}kAwjO_(T>S|bXTo^Yd|Kc<;D>-h60WU$EAUDr47?m)%yP6PrI~?GApj>`D^@*h6?QVAykK92^uz?P^1#zx#Ry&tF9Fx5@4nV0YLT8^!<vHnf{^r-?%x4YaA}g>da)JsU{RI2J|k!=ffjU@!KJYqy>pB>vtB<$?%P4TX9^<cj!ZMYfrb9)T9LtSC&vRY1Ui$}6`+El_IXw;)z83N1O4d1DvN`uKy|y_zfQ*3qAGQE-&h9gpx|`i%9i-3Ox_2kYPcsh@k<QUjpTyco@xv~ikdS13CoaT0v%wk$Zq#afpLw$M&7-k)T@U7=~KfwMhp@;*@3^3+c^ukG7IkJ1a|8^;@z6^Tbs_I^NGhn8a0doC3*q!#WE9xh~gzc5sQyLV-)u(jv}OvR{*klI<nNIIcm097Gl<nKw2`LJnfdZ+6i(zh3P~fdG>#@>b*I4msKc;;-cER2*m;TV$LUGR6L)ldHKDvULwjfg_%dT6mT|`<sh3XRk!%0Lq&zHk}cEOFZ6*TQ4k!kh2%5uhRrGdjL2UxMUti&RY6?q-TvTJ=zkXvpvQ_>>)xIC(Weoc-AX^2^@BIUvx14>N!pu+7+Vzi9iqtun4hQDMih(6it7W~xVU|t-;IPZ$<;}V9>5^)9A^1i$zq{80IQ)-l2%N^4}0?ZMQ$mNV=Sno-*}^@A?bb@AQjAETzm0A));=_lQBo@VH?o8;^)wuDvreU>BKv)@N-PjmUw~p7z^U_2^JGW#^BHk+75P%z^?9a)c6Cic^fyXVAck^$}%ZINXNXpUIE$M$mp`WQg-B+zE7Spe>wPC#j+ShJTH{^oJ8Xm8W{tp7FE^@H?@^UdFnNWApD)rsb>Yv3PR$JhTIJ^)Hmy7!%)Ep7MZescE#ri8xWzJ4ys3=TpHFWKn*g+dT~|8rHwodiBGY3DX5=zgf@rio=rCvCU26?#HY=srFR#cFt68-A^lIa16u&Fwvej0;Q$BWgR;Ip)!R)ZaOI~Gbd|r|CCe6w+7?bPe)!dKpz~#NR|R>osR?uYa+0fU=wf&1e|7@D5u0835MNV}$K#dINyyzws0l(<6nFmQ0N?Kfu{Zc&R8V)Oq41GRqo_0hT;GDO2oFke8%OLFKhGdmsL`bZHor`MpNff__yQt7wulgLV5`-w{v4<yWjc&HD1+RABoPX0)FBuan0A?|7K(zWsNnxW`Okt(?4P1l_SA<a&f6~i19vkOq(~DpjLZ-}qz>x$fSfxpXx<NTI+N@|bQ(ly303r`Y0JNEtmsO5^<H;)#yaD=*52wlqEjJT`%5mS1gZ>E98w3R=AtQgN^X;?o`Nq6b8$7snSZ^23XCZQ{E&uIBhql#P0K8W%dL%O6rW6lX<}RxFd^EWE~PPV^Dci;@Qg7hWhanZ-bw{Ms$1b4=pa}sL{DvYWQf#cFfbhf;g6hY3i+5`R{8Fo{4i5G_JQbVJ0AW2`ai0mjf!pCt+-H>Q&l(8%Vz(B0^N#S?ge_e!*<YIPknSkIC|@b%Q1}}EKb<1RAKFpuIc^<g5!$JO74$+6U8xY$q%NhhA-yH-^TZiwh5KY1l&D$MCAw|QO}P<Wgj$tx*=OTe=mQ8TYE=wiFS5MWe9okFL0kSb@tLe%)2l*LmvH<Iz?gnR9kXnurSfg(SoT`P`KwF<Isnu3k!{?pM>zYE^Ckuup9Al5+N$J+0Xb;?R&nOnZ_89!U&<QTu%r2DG9E3P-GBg@5|=<<1#JCl!0ER@aU`r2Q@j#C{`pi@7-5Qi;*<MznY1<=I9sbO#|~f-N&0uwo3(d=DI~Sym1M<S{$+l*_kRVK*63S2#-WvL??;a$|iv&2yC#21*n}!%5xT2ZamuEHXYUyNPlti0+-c=Hw?pbS<U&%qJv)Q2x2QW>N7Q9L5bP=ZZp=Y+J~UDk`ef;6!P6Z0aM_1v4Ni`QvXmeOpdD)OXF>V?^A&hdMz*kk(g=itkSvSu2u~OPMezUSLG>mReK1S?d!2pz}!SFwG{*kffS+&qdd>wW%DMugxD+n>%QU?;QkI+z%%S+AZJ)89SIM}L&Q8D`Ge#XWVW;TORnXw0Zvb@6QPr*kMemgu#ggS;FPx|(9hBLpXEurgM!5yttP-cV8;#+z=R-BqDH?}QU7mMBj&=8k*wDEM(^A<*bpgBY4r&&2FIt;IHCKlu_ur^wUhtqc_XoG)tIRMD`|2HB4XKnV%B8sE5;}e=}T4kN&q^IW-8f4$uf@tQSbeB0E?Cr`8}Zvn-N_c__>U!5c4@Cuob=lGC{rI|2r;<W!<w(f^&xR+!A0AScG<OTocCt7ClI65Htlk?Wd=}Q5;8|ud(KUj*l61d;>*n9Mk|S@lJMWGT;AyIrQ%ZsEiS779<JR*9uzcg%hMqSw~Bg;{NEQefE>+4jyZ6n`CyFupPQ65gDa#-$5`{2-|2#AY)yioJIM2BYkz^*>Plu{Cq(vZ<sPoZ4Y?^R$E8H*X3&}cO(Pn2N|#qumyWFgowD8_&KHCdlc;#)75Tt`-BSwplI;OzA1CtB4=}MRQwJAc-f)t4+t=dtjE=3#p4p5`HJfs>$OWf#ch-KYO+d|LQirt&e7w{;#E(<YWksiEDxVH;3_CGW%>Fh#A0Rgg;4j9dJ2Cp;;#+#XCosrOjmhh>8#x(gr`SHl2NP6Dqx{q;i?gZ5GXdHKdXRy#vR_>&s6XyAKx&cV_>X>O-uui6VgkEv5|PJvc_O92x`u<(5@CI`Zr%r5iMbi+9O<YqLOD6lR+370^d|-XmancfLpbLOpEB~u?geuP#C;@le&MRUXV?+3(((SlE$PI5ESk1bE3gzD|7bqw2xz<CNSZ(a#|%~SBicy8mZ)c<T+m<wTJi!pOPRkPoPlsZllu4AOgSkSd<gy_nZ5|*%Uxp^lAJpFl3xiYOdepHlb9<TS-?c^yT#Pbk?(VS`%ttZ25Y9A7F%wF@f~8W0{<T(C({H@jT-jF(2<FHW-mM@-$@ypYSFw(J|wDYsw9jd8ChRgCxY81IW;|v2I>_HyX$pdN4K{vd8IY*UxvhMR)=RHF6xjWQnuRgC=NR?rV{mqx-Ykt#>yg0<nv1u%mdTMp1p&0+(t-LJusADn~|{+;BoC1xDAby2RWR3-R8`SgJEvgdQfYJv8XlhZU;?$!{7xnC%<SJlLYIRUB*9HOnb#T~SRTe*}V`ar}TLhM?w&(f>+WGzjT!*@gJ~@uP!U%Sox#u+tNQ0z{fRt<Zvx(Y@}RsM1uHP(&YAC-hx5>8qq!TZg$VK{Sp>Gr=fe+)Js+&&LRHlHyGuQDD8woF%D-4RJJO>Kn+f0`veds3~BSmWT2+fjKJQ*Neiy1jIwDua8n}RGby5g-FROR--<V@8{hpMcfbb!2)>WmmwBXyC223C^_tXx+?_tZc_7$W>0r)3E+Ee9GL1n3$~nk1_9uJVNe38nFx;sye~;6ts-kE!vBD?nt#m!c~8}LHjdpJS{0!@rhx#_{pfos*8s37TS1bfpqvVvQWT((G4^8wqL0gZGYyHd7HMhBACl|;mnJg0Xcp760yOiK6-i6hCDNc;HMP7U_UL}_iG7A_H40&nDN^7yKSxA2ZeOZWt@fFGTB6Jj9c>JooWOoMRt4dN4-eo_Stgv;qQZA^)FR6<ld5^0DyGotJTl5}wpT_Nmq0Q1@%>CxqYOZFaB>>~vlYWuy^Bf<k#Di_D**d4t;Fm_U1!>p^5K!~BzS8MlgXb$!@^$8159;tA_JL-d+H!<Ztlk<0tm3L3J@y8xJR2`{Z(jbdd#HV0SJZ^FC~7IyOIrQ0nzDUo7svSiSz}E(`mhhV4n80r1r{;2;q%s!HzFO&(4YZv_Y_yXky-bA6~UH?+vrKf_!AS2`ELshxr-l5R47)0fzRx0ro*de2+RNw~IRFhhc3hvrVU?oG@f++EK`QE2W5Su?JBZT2-Wai<JEHo8BqFGY%xu0M-S3FgtOlaC+OxGN~7+Ku@kWSJ1$Bl$~nKO<V=vMKyGi`!4)9?ghbKr&~9xg~2g8XcR!ruvO%k$Y<@(dSo$5t4JdH9b8yYbTm8z!-Z2276>ies|*~gr$GNzE?CeX9Bbx-4y*!i$Wa^2RybDHL<UzxvK0$mD`*zTmpmKOM+%}vbMGtDW+3@*Z1?$M76}Uf_IW5fyW9~oj9-r@Z<IF}|EZpf37a<)CX75>4GNWJ=Mu2(O}Pvi0>#<+@99sd2~n)52Gh;TXlfB+S?B=EKQI7cotcoMwVVgB7UC;ur;<6`XfUdylJ+ou$Dfil5cm(5T2LE&4D-&p#a125)7rR_U2fM{WfRPQiAysZqp-~5)EXo>ULR<Cb<6ahk2q{7cBWa^FCVM!x(Y%VFsGwn^bC7kGu0K8-HTeYaUz_&7Rui%sUP8Z*yWjsFAR|zUlL2Q*XdA*AcGruy!LE*q;$C5Ceu85`y-lTEM<+cJ?6g(lAsc+pY`$tdaY55G2j0pG(;e8H0IAT`YA^w#5H(O)Mt9H<X5bsJ>qdb#;FuW$V$OcGYeK7yPVdrN}I3OQ*QD}<yDE)(nrbvQZnx)ec;{=qLM$3iHK9ORGh%+unRSN_L5^f7+1K5`x{Cl6I7}!4y90&ws}fJzcBa6!z-97^2I=}IcratJ>5D0iLna8vNg1C!oCeUW>}YjhA?#dTWMG~p*wM-09Qz!2Tt@^zd59zu-8!-OrR(${z#bq3hQNx#Kv$?FU6!ywWNoDqf59hOA#<lru3XBI6WX^p9G~rXMcN`G8qaB)4?q<iO1B*gsQ*BnTNY#0Wpw?iFmU|{?#0_!=PYVF>cZj6Zl_KfI^F}Cti#hfc~*I3+?I<L0K}H1cI@{fvtM70)Z6V^ighV4z=Jk2>}q?%k_{#BkIGm30zwZMTv3;LN|qy^7kMf%HvGOq$s|CwY{Q}Ji=Vr71KS5ywL5$6JD4*K1lZgUujLc|I(e@Bvw`P;}16Hab8b}DWEe|`-8V4FD~?$9Z>N5i)Bd|_GQ{C#`?Xt^3$vzVP>jZ-Pljfs9`6RHFXBw<oZa6kzmI9%4vy15KqJSge<0ABy!TOL_gi|;u=cK7neL;X@s^?k}uhMHHWjUwkaQGIDFA}jSU+5GfH^9R;i{73UCB3H$IPf`bPC?(h13OC-?Zl+pe*oUwT2KAsIMe<0Yl&IEq?MOU!*Gi<9lHWve$a7s^Im0zb(;$1hK<Wb<&;k{Wk+gm;&-mxCVcl=;Y7Dm5eKZMd7di#e-vVUDGeMCv5&yp@^fS(3%UPq_jcUlpJ=To(bgT=pN3+gTr-fH9?gfZ+Jz9uHV(ht;w%>~Q`|m&)Fp2OCfRbBt%y#^RPE3lFvF$zeMaCC%H@wy7hj^9cn_QGQk$*?-Lilvz9@FP=YvW6%845rwabG<M&&el1WzX{@%TN%B)oc60K8FEtz{J%K`e<M(Fh#pUaVv7{N@I2YLqRt44sc*hOGIurh+(YLO%^0<vm|B@7vV1>Vp9JV|-_5x9f)ubH9vY{}hCNJijaa6Q-ezfp7EJB;UicOu}TN>;!eO;F4JN`JgPUhbRHf<pe_%j^L8e>xpOZQi$-<;ues*fEK`npcFp0j9aTaAFGwf$~FuJC}K2}3v|$t4meq*|xWr66);V*2J<GBQ~nX+6o0B*qw<isKJelL?{R9vKQOT0mJ8D#fZsAj?&C0f4ISgYH_Jw{m9*4!fs8>^b<LL-aNjhZ8V;BiGnkS;9MAK^DhSQ_rU__dsJi;3OF;M#_n%w!)gY;QD@ru>f6KRSA6vrZ#1KJwW?!PO!+6sK{Z3v1y}LI5C(0d5Iq|fDKxcK0A(st|xCmKs!0QaS2UvL}1;&t7Mrgo8(6{fBds)=IHF3i0m##hiK3>q_P;W8E(ko*@o290y_ZJ4w18RgyE%yM>*;kr2jf!$BCtw?T1v`ePrDsL0#g9`H4Cxrg_(*aAbN-Io%W6a{1@q^J@L*Scy`j={z^dWd;5d>y^+mgtLYf8tCf?D1eOn-&3cwer8bO!vZt|Agv@qzs{t^iCRkOwR(n{3@Q~EQU%@)Stam>s}_(Vg(UhH`Wwe|W042lgf?TR{!k>PDU@>5C@?fJx9Vf{Js?q3P%0m)CAzRM4-hs<rU6^~Di8b}(N*bNHc4mQ&f0Y(%oQ`7(>Re_zsS}RIm9I27=Ej0C28pI4Z0#)7T#4uP|gHC7>@Y~p6C)=`0DAbA*%%3%^}VTZa-1+TP|Zc<lu<#aQ9O`?xsN?iN#~GWaC3=g{HtH(#u#3PM)On<7^FR&!G8IuM}6rc`5L<8ZXTLijSgQ!RQ3xIS<LNMDCQ1)9I{Xlf~Br8K8MI!+U?qyj94|XaM=Hf`x>1OfI{pa@8?B1nUgG=qaI%WYsHbCG_=_kCHl-GjOH_OX1~e3_5}}AbBit-V%ryaA5tJY3a>zMn*-1<+gCs-xC7r@5yFe!H_kk42oX8u%pxz=@r$;3>j{|S_blZ&iFb-XHqHrRUIBdl3=CTWFUE2qljuE)dKtY{80{gKNd^C!jCgt;)85+WCfu`pwr%2X^zuiw2LHX8&E6Zs3JVgaXT9aFqWIpGt(t=x+cpisYg)4l6{!1eV>0-xna8@Yx?a`H5n?vN(?mz79PAr$`6&lam`eXd0$on%rQXuTMYzk@#J_%FSn9bF^IUozWCC!cdd4F1cMtj9;YR->fN+iM)OoE_f?}80+oFU;MiOoEGiKeGPe{w$`d75yb$wtkmrl!g!#13CS!t2;PMC~k9isOAAW8etPD6xb1AllfD7}1g%$u35@-XN^DWjC02k=^(SD@$3s?LRLj5|}tGb~S%`+w~^<Mi=nGBuLPKxLM3>kCl{ywo?3$^UvSzm96r6Zp(K#>90xt+b4&p0y(n{BYJG9+uUAm^tj#xKP7gQJMX6%7GAKFa=@0h7UW)gW6H)7QoUbxJS<JA0K~Azabvd~pJbC`P$b&KKN3D;Po{04OqM*S5Rl;Q@?5M%N}u_@*!xW!NUWCrJE}j=^&|$E|GSmX2}PJ9ltE^6*>?cpyH|N9pu&G!**;eDaqI2~b7KSUrkcqa|@yPCSxFB9T0VS<GAG?ggsk5c7$0TdOWOPMn-n$4i;?jakQ?4VgFseqWGyAj|p|PahB8=k<m<+aQuWf;yK#1_epSQzVZuz&fn|J~*4b)C3$$J3yiS8I=;dgn^Gam&BuFGq!397UozkO!WydZdM3pIH2Xk&7zs{d*rBbB!}k)Ntqnojz!a75%ZqzU|<o``7lj3$Fhq3hBKh^I`SMWuaXDVorfxn@kEL3QN#sh)7ClnYg)pelSRu`iiW?4s<Rh9C1K_bJ1uSWW7s+@zhtwGk11qVHJV!M5QGT4IUhWHp&=zy8;h8ut|aQO1JBY4(85)hHAWgthvLx)`>UyTYDF-DV1~&k95*>F93JT+PtIHUT&1UIwDvst3IW?Tec@+idrzTp!u1M$Luie;E0L>Tth=3f3<%$74vY_(?{U+sh7nnwrRP?n6bW!>`2kyoU^t5xzC=9uF#**|vBlFu%!#Sy^o9Zs!Z?!^iknew`K>>I3G)xRK39#0pfWWElTfmIM|%(sp^ff|*t5CQFchK^9wldUEkJCNe+youb%j%eP?08jlywL9!hAiE`z=@4nf}d4tW_=meH%ccW{M1gM?jULX1l;>D-8H8ZAC^PN<*K=uvhl^_or7DW*rS$Q|zOx0m3!_-_0hxk4A3!?1Tbvk0nT)ROpf=qFaCik%_SFFI*DH{_)eTNBpXCej=M&?NmqBSf<CizQpg3z4=h1JfqMSRopNnF#=tSFDjB*uL1$1(3!&2Uq%nJ?(EmWUq7#H&9Rdc+X;zs<lbNk6h;?P!iyVC{^tjdV>(=~MC7*Tb;NgYh5a8XyOS_1nRT}SA;}@cjZ=LfDbdfRO8%EY^}#dH*sB#<=l<Cd$gNQkfLIg2b2b^~CsyRBBLYF)S=9(Tf8)q`Bc$3dyYJ7S{c(nu_&;GTiVUQ4ADo5;7c=zlMsl>oqZzzR2zh8=vy#0!`<ak4kFiUf2`idl)aEcoi7n+axd|MNWuG>3p**j==ZO5Cm}c%j4+sS2fV{V1kXwZ2oI>vc$b7C<7~geT(zDtCJX^Jq$=F(nEwWWVzl(ibL+E#f9$SwSKHGvLD!0cMuQLgPO2X65A(qFcJnfo+RQT+9rbO(Z8CWml%kgeyc@dI*CB?irn|U6YD0AuJ1i9gBp;~|`d}Ri#Xn<LgLGUHXS0}m5OsJRa1qizVQP68{E@p@Le-p7>5+)kLjW?izQdfB*9P%H^&{aENC@c^2%iKMJ-qmP1_?SWF0@D!xjW%t#cItOYNF<U2fV*6?TLp%O;t0rUBVV}%<N<nB-=DkmN@Fp0U#+jT$4X~Zt)h*|Dq-hE$o{*rs9l6Bll{{zwm`<ROM$qQHc(>c7|reHq7+-#)NCCxE2NQ<T)!y%k@uQpaCgxp!J)@wpq;1Z#t!eV=u@@dNvXe!6CNc=rn|S_F!=m+SuAk(AtKl9O+kE(y6`gthDL*-)PTgL6Ba2=pnEOU(;#v?D(2QHabsn$ZiEW@HtSbV-`d5(xsFLgs|=z}Dq-X&zj`^{vkX`_y9Mg~-S7&6UuZHUHP`{C%V{WS0G)gAA@zj<K2p2&+y}2uCWG}3kL1u-p^*XeNW16hoZD$jqZ&YgVu~sMdKyUB<>$M3UC+^ULGChQBAWRI(z2tiGm1z)fBqAZXFcT?peZQIWh;c61`p3od{$O@u>xr-JDVzdB~qMHgxb7<OtwFtoBzuezTfREu9jQZ#}s7QY-a&(IF7|LK4itBZ(#3tk)oQ!#pt~Ya}0-fe`WH^5`?B7MZo|x?Z{nT8~eVwYe_PaJyd8R1}#t1TG^Ca#53m}TV59yc^~Ai*YX^mYz<{9EL%$}4U^egNM>2r&(x{A$*3YLCOjr78ND*)sKt>{i91sR%B!6!C2Wl$a7^<_-kr%Xq#rAg+dSF0$Vt1nyfojhpQrhKYU<4SnLO9(Jea$!&^n(8AkjLrdR0JIgLXMzhuiCW8u(ScG&1EU$ICqtT!Y>}=>&WEMg#visjx(bo9yX=_PE(R#f*(b7#B-2P(qrUr<K^RiRKFVXf3l$nxZl|TYDiY6F}N+G3<eEoNc-<CL8aDXo0GNFIKuO2d>RUK1@v;D42HsO}ElB2~X-_SWCb1p90eb9OLQ$@aoL>bP{8aZ+JnQiIO84Uh3CmRc$opPB5Iin%jAxOXqOnqyW!uwnUekPL7D}2Ju&#jY1&(`j~*=D7-Bj%#MIv+vlna+z*U{F?-07gXjGz&>pq$1piVC=yRTxK$jIWQD5EJPb-mh<7w1&{sG^(1iT$_3>#@Cm+yST@feFYRunS8$_@gNFR-R;p9!A)bMb{wWv<y>F0YcQ3poZi;45i_hGz2#WVJ^9!*I~`?cMj#DLZvutB~qG)Wfy7K@o*)A<o$}b*ky7Iu8;rXD1%qE8ZE8i};x!;_7p3<Wt(TV-$Kyc74kG5Y!B!3HitJz!5{~PacBbE8wX6VHNGR-Kn}syAS($ax(5yzlwrrF!FmB^&(S(I3OYLMm@*wnPk{d0*aMYaRCa&Qx|EM(13zX(Lx7GPZ#zvYI2nY{UE%o%$84r%nF6<&KuEU{Xx(%6f5t52nZ>KMjA|Y2(%~D-Mm9ySxupjOw%!9pwaPtJmC&#L$CcF2_tx-A&-veIOvwpzy69DGxflvC&!Un#ZCxU4FQl-E${m%g0rn=NPtYJBw1vwR4yK1tUQW<RB35K*_#O=et^a)sI;*W>J+UX{o>WVLU(r6_U=ODD)z=MYYoq^7pFSShh%)F|AY+pZev|+X$Ks&DrV^%uo3`uXE2~$!lH_pbcO@Z<KT=VItp$~q|BmRf>_YUILMPJ0$as@a&wbBT*j2eZf<()_e7U1guuM9>XdS_q-U6LC}VI!&KIUO;>XyR`|I$(AgiE(&?G2K+fDH8Iip(lsD?CNCrqb?<Rk0oCCT1OnoQV=K}uB&1J1e?HQt`^I7R&k$3KYZ>xmQ8@^)Bf!JtNGkc{x{F2}PBSYXGXy)xS{;QQX&Q?-abrT;i0><^t8AwhuTE3*dd5bLfhIN?q<YG{Y5$^!YLTqDR!VvyFM3{|Qt&|s?ol~(kGk6I!kb?!?H;!pXjpRjbFuy}HQ8_%j}%+HBM8G#`iocl>{{Ye90P2RL|s}U7Km-5|7WWoet^Jr%;jgrazk_?%wy~@xssfePSyupEU0mI+`TkP_>iF}k-!-sO|6ZH%m#OMkHNDtDNqQ?=K3Q0rRwV*=rj;t{kr!SzngASK<D`l#k7T^;p@*zyb_d$sRWbho+eN*F(HB+gjTd`N*!4z68E0{NOcDb#t4+ju`aoONwhsWEg&qf}SH$hi21m|#?36yxmIV_hh7ihv3gzqY~<*a>Y2L$ON>aD~3Jtt9C9-%jxd?`0diey?en9DguvU3=lPfP5YZ8;6qVU=Wg6-C_)_FN@D6oqe^6uh>e<A@C5^X=qK^wC-{S7cHmYG!1;x-bXEqp2jvN2>0WQ2$Nx&qPs3dQdCrBX{Iz2}9B5{T+cSsyIdV#2wpS^q6X6(DNd|BnKC|Tma7qhzaM%Ds*WHIcs^tMVF-zBBfAWT?i9}2hrSM-PsEcR{VPY1@ILQPbHk|%taBO^1|tX?d<d{lXX!VE+EctLV57lGRuLjp*ABSS2sMjCkuO&+SM{j?!=Oy5hmq%(>olP5!LmE@K}@68nNx2H)UliDmo=b7*Ie=92^1gZW)0~SP-jT2qFO~*bkZ#gMLj37E`IQPu-lxBqji1NmLk5B7h!qN9escJwsA_M(cV$6YI&+p~Ne#sbo+%RgHu#rjV7^Gsz63nZK-Flw>PD!;tDJ)9C^ZLuqN?kmY2i&<poB;gB+Xr(1zQo*zSffK<y8A(R!$G@mG=0Quw%k3{EhWh*^>QjFqvy?fJSk=laNb#o%Oh0_M0^IR{0b+ltW#opt|vpVZ&QHjF?4}idkekz0?jfT{j&-!*g=ul^II8k&DD0_CQt+jfLjC9v?%h7>@0x?(CGXzRK=T88Pn9j+8zm;vCQMWr(ic<M)LXkDLA7G7K^Vw~1DAq80V^0$u11$XZZ5OGh>@_<XV<nkGXgKU|-(m4V#L$bWd~iT^bq#DU^!PUzg?p`sG`u9HJ+B<)$GepY2hf-ec(nK?y8P2MQCZj9dKmVLR@Z|B&|Wf)0JilT0`^(qf7~y$*e~TSuYw|@Toj0e1h^I>QImvh-P;VI7aoRGv_pt00r(w~Q9z+=6=dT{6G72nt%%~?{cppw5`nt0qF4|A`SxoB*l>%`Pnm*JgR@oB+f!~?QY@dgLizE=x-T4)3KB~k+!5aawYB3wq%=N?PX((+cM)_~n_@`%Jr+yt3wLb*>+Cx;+Z9_q%gdez?U)*%=LIAks1I}!d_VorI%vP4AU^lOkh!OmxYZZPjo(SQp2l!D;zIrqYy~nR0~4oBaDO9mNb;v~>-o3;!2;EB??ZFdFrhTZ(kg~0ur|(yg|D9BLeeKsh`^r^{bF_I-JHZ(IUr10^%`P8mCzvXZ>0s(2uu<r$1m;7vLYr*m7Gg*`zk@{desQ+Zl7>snb!g{ceHE=Y$_?N<T@*1I06p>%>MS^r)7o0>7Ax$yJuB-xx<uLb!!%Dnfs22cos|IQ~*>mMFf*~fwKqy876iWZ7T$g`FZsmVR^B1FoinLYTnmaidF~~PAx~eFdG@v={`<FpJ(d<Iv<GfZ1v0QZR9UR<OfSjWj@*NwN;;SpPSMaW{3O-dw;dpzpCO!ekJ<eJ^4(rLN-x*3ch#v*44d3WS}dT@tAO>dcxw6e(Jhr5hDgZ#`79<6Nu-(=N~c5i?W5rVA`a1C!fz6wPCP=dzl2&!{cu%hc*%1J>_{dE#Ru2eUU7==gjMZ5XA-mdp;sTtJ$88%kZ<{0nR9lj3rwFB020f5;w+cD`Xjd8L^AF<g5@{ewJerT>@()liq24G<CS(IL&wrUXbNzgd(gOI@NWBNip^HPkS!ke#XxHRh1e-WXURYPu)=_%zSC%#R^q%a3LaQzoE$43JXQ*<oCIp5{pY-Dv8HnLH?N138REz4D*eqs{u`#?Fsugw_$D8bTwS+EjE5rQtYqJaeP+s>ilaz2DDB)Yzy))D_5#e?_!eDgqTa0Wq*E!4qB#xx&!TyDCK%0x=7Rn2=-*0U?oKAxOE%4qjSZ<OO4#AQLA1qnN+1g#6jxThE{tzKh?$j?{nlv-sCLotuozyNVY=*@Vo;w2ik9?hjR-}piLv3$G4fp!?`&<)<S?A15r^zRO=-M0B7aPZAiQ*5L7dD{N=#lDTc-yMILiXyCVxU9T@?E-97@>;wRAu+QFUWjB?%#nr)(mkqB93M{!bq*|sQ+t2sd+?6jP>nb$dAsaKfV$f97w{(fecPRA|i+h7pe=L-jAiLT!(P*q)ED=L?u1?bh0YS!wWyYObN^dzYOWZL2!SbeqH3cyxrqN6NOF&h4R{KWihhROVBeI{OoWmtEp>eS8j4cfSA8}-jBhK5#kKy%Y3pIIwlp@4Tq6I`!0fOpz!ty9h6WrXD~@&3IIOo7qNKtBAa=Ik2FZ$uGRXuwWNS5FQD%wXcwOudQpt2I5lCtfkk-wn>84=58*c7tn7ewJD3Ps;58upJiK1OW<#jf3s;l3ZdDeJ*iN^qznB@%by|%!BKQkgaf>O`Ra9{<9y{x_WL&^lM{AkD5FhvOVBX!*J+KJDgL~w6TPFYCeP@?(j&RK;w%CXU8F2Bs6QIDvZfU98w7m_F8JxZAiRyO=^^y`xG-;tv)~XIFcoC?pvmZBD&xvkc~Mt<w|&{c|lQJ@;PtMyl|Kt;0qGC)`<zG_Wj*tVVXALKo^=yAPZ2jSae7Ej>dxyh#$WDC$FJXaJiUQ^H_Nx=gn)h7{pR8oJ+NKI-=Uxz~AHv#x<12ns-=@OqEm2y=;16$ck0}=Aec0>5K(yW(Ga_sORkL8a&qGR4dZCoKuMbJ=_GQXl%_gtmQ0`H@F#8s@%vez$WabEBB54r@J7&`WsV8pMhpWy)hE-LDE3`Y|MAmsw)O70OmgwEuNGIp|xZb^TB~WAoiTVT2rXOMazX{3_vuKz-irga-Qk6iq<S36skOVv_x+Z&u~SBmG*5g+EWryu9R-Tx2EXvClyz_GJ4Sn4N+QW<(vq}O6f=!Vx>Blb3l?VkZ4tYz<l9q+R}v4ss!vteY>KaOl!tNgs#u<)+%Y}d4M&#S6vaCXp47(RTn~6oxjr4I}-WZ*`J(+<>&yQ1v5Mla7<p3aj&CxRp0Ij4D@j`lR835G99ZC6MgY|Zg6tK=kY!v;SqJv)OcGE9>fezn=}}jVAsJBkv?zeY&wr4Dnu%RfzVIZR<T9M?q68nWW?T;Dt!-_c*4&6iXdLloW<^Vh=xGWDwo!}c~%t-p^#3f81E(15Vp+`SWN_}jC9AD0Sf=C96}fQTvq_?2-6oq^f8_NtgHGI1@#7Y${|!#+q+YIn4FToPQ4=u(TEi95r0;zihD$mE5bNtT7JjVBmY&z7fprmbPw3rgxEE2aD^dMWkt&BJ#(UFRSM@`@f+fktXztfcT>GUX=f{6;uvjss%0xr(PpY5q(jt^Oa}1CO`MgJsZk*>@lfK=L4j42a^+@*D`7yxiEoCdHegaO2q;ZpSbi%dSq`fsVb*x?=1-^{C{h8-N?PS-IDu|bWPq{PR3kW6R=(Kwb^?wVV%m{3(kuIkF`bn?zzfmJbyquvR>jS9K`3>w<AJJtdWj?k+7y;m)K#{YPAjWIAgL9l?r*GX2(ofzu?=LV5LP#iSh3O)EK4tGO9+eNGxu=F=#0tY7!-wl_1_GHaFdzZ1s+pZGlH>S(9m#<o-_{%`zq~l;`1FO!Z9ozfZtrDK<@C7w3bJoDzs8Wju5FIC9zEcdO<zD)}vu-y_+&3zasMVBnz%DDF{-Tdf{)S9o?D8a%e){Sg)Kdtm{lYbhc%u2=WYZDUMNZp;{n|Da`2F@aW(@yTRu&SQgJb&<~ls8s3N(!n=Q%?lYs3G`YWkaAMD5SvR6vzuCG1Y7oik>sGX*aA@S%JNF(#buaRxXyJ8}TEf~YH}?xp>D!B5Z;@tf7w`2FQ^;|<is*Whz9wv*8O$4S);cHak#<2K_$UUjNkUp58oMGk|K2t3kb|l(b^oZ#kbos5FeEJW1~{I>(B?XfXnCoffJCN`d1^-f7nBbCP7Dv^<YxRK^W#H*pI5gQMQRh^pKG9%q78+nApCIb?_SwmgBa462}?Ak*N=ty4%sKO<7SfN{&=eWDj}c9BualQjY(EC<{(=D^R1R_ZD?doaiUxw37q<XbVs9+modKCV?FS)q7sBL#}T>HkkhGFNAA=Y$(@E#a;NlJ455y2I1iKSg>Z6{m|&AlZ_rV&>-Sa{h@)|&RWNdn8*Q@@s6Uo(rtheL6=4hgZO`UcKP^CC&nKM!S9E|LrHsH5j)!(AMD9-R+%d>8uq>iTrVr<NaNo68Wo(}Z$_e0{l~jGbM`#c083PNG20YHfCC8)##FvkuFNTh+wVLwSu82{;Rnp`;-E!er>?mVPZxDjceq~SLd=r?@K<b>qQxnMKW{;NR^Pp?ML=1y*HvD)}@<_`PJnl?tC-lYwM*$5exqX3{lqpq!eB5QcdW<Ju0_+1OQ9L=;IeLq(3w-%ct1qX=T?nI|0+C8uqN}Tm#Hf?}fgdmbHcsG*&oZa5CH#gVT5~(%qAC!xpUoFC)mif`W$8+u-9*Vpaw2t546ZT4ekU3faEdG0kehkhZ6zx+W@qwC`{)xC1&XsvigWUCHp;-y-!HU<bn!U8H*PWAqHh{_NLO(-w*@m#z5zz>tH(3D8>P`U7Ugn{(Grrnp91{_4F>Z9+zu{Drf%pRT>`=Fl@SQc`3HqJtKxyGBu2p*!4N+KM=2x*`EgmCIh5Z*J2ZnDPaI)KURXFpg#^PMjP|t|#&~v01pprt_J%rf;|2N-00Rar(H=Hyk^Fs~%?CKjLqZbTzwbzttz0<ef&I5x>dfG^%{a6(IE=u_O7ei!b;0rAy+08X-yh?yni7@JOggaH*oY$%5G$3tk?9c(19}#j{{`c5NEJ>`h#QmZ@mVN(RPCSia|bpk9IpWia}LX4*c<!Wl3qZK9v08x(#fbo;Eh+u)Jg!n%flbNNPn=z>Q!;2ZS<;(6-_o{l00NU?L3eTO-3#_!Pf!0*bNiWRM2<b*+{>7ITU18>9K|FLOwIZ-UI#w=R($a5Hk$ZO1v3S^PJW65uSK%%Dy=0Qj2&c?z?JJc$&G&t{PChT70K)VWXXD;zEMrSW?^T|G^mEVuupaUD9Bkoo@D?kRnjhV-A9F3^iqgm)3|L<1?YpVn%?N7ZgUb3&8NGrhEDibEhEvo^Dx(&nJO;cRP?6OFi?%QpNTHUNL#4Y|Y@>CJ><)Z=_GLCgx@sCI`<-;`4Vi`B1d>P?ycUg}>W=!-UVnnmHxtTrZ+u6TEpyVaFy2zgo+=k}vHfku9{2Xf|2+oMeuUI<j2Gl(cK+0qi3xcK>&E%pZ+mxH&?<;pIM`so%{()dVCjQ+f?VOh!T|qieVu%$`nRuYES*r!vjVDkJX$eLy_D{2lZ_L!Gv$k1M4whR7=dqaf@P>E0*!ciUa_r=G-j6ZV#MlCLkCe05<FWKqPx^9Vn=Sr}43F%HQ#gkt#dQ<#vaC*zIi>8os@!7b2#GL0nSz2rh+BP_j<np34r!e0HU9Y_*(Ezo$QIu}P<M@ogOKL}fLO1lmazQ9~y3Pk;~6azMA#Xq5&ckv_cVn{$iR)J1-%n`W#Q5d`J5^Xhw4zWx?l~9wtT@H!op9C@J@5=aRcYXm<^BOLUn2jhZ0e98xn>RYnh^bEB2BvZ7Mq@dK)s)ak5AYJI@C;i6TIw)Xx^x1dlEI>&=L)j|*untK_W`4D=u=WI@6;Px2>&Rs?##<*eJ#YpZ?x{v2NIvrga`#Xqnr~T*y0|tU2AqHYxPwBp)*4by__1g^Ml3lRGHX;JHhe`%gi_5k8`o%Zj3DlG3y?ELj&jdSCr=O9EL3QFgOfT;#>pxN`|2E2JMsj0;LB17m70xd@?#i-bunj^i9idqx*}|=0@T@l;G$^_s163%?o)yL*_^G4rZ-LMp(*92bILB%aYFgESI7Tkifcb1smp#xuo4de_rY$fUs(O8{UT=H6I>&=vM(7{D+s~j1sV=A&+Ewp?^Rcp*Le^`hwo~nDkje?^RclwA%}WyT>*K2-khQl2;0`LI-YuUPViV|E;k4yN%)Fmk^~b10)`?Y6v=Zkp!RIi>)Cv9rt7qu-zr(ViY`dCxT0o@-9|{srsXv%?Q*CON;-9zrlX@Yyu1U{bs-r@i{$M=($aCSdx6y@T1w~?xnIol2VG;3azqA?HB*ZT{AuglQF!mc$hL96z3RbcfDH>?!ve@Z$0SN^GPN}Av*7^dEYGjTP&T7ne|hH8wyDYWHke7$6r11u90P?3j$m*4hc=pK<jD3dc~(L!(L&^|CeeYC~+u+-WLz^kMZ9zTYfPCs42J07m2JRB|SsaYD>Z49Pzss2MZ_b6-D6<imeYdcN0D|b@F$YL;+xu;Pd)?^H)IZ&3afr`|T(-Od_H{k7DMyPeKR~I-1>pR)lOpxV$pP65zPw4Jzt3az{QONtH6=*shS9eo6%|3}G`sty~wvm^7i(sTyO0*0XXGj1^gT$DF2N54p|$XJ7zz@`@-~u*LOedy1FN!ij=~_P0(RY!NYUEc?TF2$#}Uz19&9m@^{iAI%by<cCS=bks|%X+|-*VJEqg9YlxNgxUCd&eO-GF0(!G0PT29V&RzcJ*NB<$v=%o`Rp3N7$W=+gC^UP{As@zY00!B@jiUuyVRmaENMU=jQ0xc6kJOzlHfOue$7WSj4)*X90B|gO3?jOQK+^gDy<uQ3s<8ssxCVrNI#()wP;~fn*YSSC;yayf?k|$=*CqQ)}6vb&%UZ?sV9JrciFCyQIzuMfdx3Meq<DJfKT)w*jN;-8n)jTWVs;~MS{2uu?w-XMwMvkOlqQ}QaHgLAzN_2-Hs+()-K!(7Qu=0?0K5wJ#Q0%HhQS;ZdfVtBr1wp-0`4__Eyj9BQpr(X#ig60kWBHpKybF(3cP$;E-k`=zvf1XlZ-JgfciLWkAOiis7oqk88s%0}|Fp3vrj0B1#$fjV<*{Qy1@ZqMXQ3nn{TbaT0H8b)VVjR!@^!mem!P0lG&(LQh?VfYdu)oQX~^?T;jxWKUq#<dvex6m!C`?{&YpPo}D8^1F`#_U{eFZd1+;hS#Y=O1^B`vFLH|F$kO?30lG8Hs|o@PzR7YHsLZahRuh3Q)+Em@sAQV+S;!hD&wV|o3{}W|A<&XTIlvboZ$hmO>re6D2Pu$SRG1(2ye|Ddhx#pMlRW@<kScib_bhaj+lLmK(e5=l5wIQt)j4S0SDC8(4k)kXLzDX_f1q0y6V6f-otlxkm~zSb1GK|GIO)yDC%YqsJp?k{zkSv+s~S9iQJmfl}*wZ#>g}!T6~70;{rmIv(lGP;Yn2K67RXV<?de6HIw6*4pZ0-D!_3}icdkOa=-dMnk%bAf+YN#N6f!jHb|?V>8+4v^{~hb0bkTv3s}5GX2;G)a-qa%wPoc_j6RFU0Df@gvFd}UO_(Nk;I3C@Xj`N><?ShC!j#cr2YbnXX-l_1f#HJT>>r|8@)PDgw=vQg>@}9G(l)3vmO~SOYp}<n*O1`*O~DqCNN=>iTwR0G`T)_wox(G0n#AI&rCb1zcA@rSNi72lj;Udw`(_7xJ>LOK9ACimz{p9GrFuF0VSDahPaM8s`3u$Cs#ffzxiK_`hYC?AV(lah<U}Eq@u>FT>xh@jIeFj?K1&J|Ya+5v?BwNe=29LkMZ3Rrf+IH94fxgpVECj76QC?FN>)8fQeex3T`(wnSL}n+Ty72%jk}Knq%~=xKEFj>bLT~Dc55jlcgs^TR~l~6Py;YG70%!be&7IxIkLRt@!|zpXYdmUuv53)>A;R_5kxuGznd#T!x**;mP<2@z+M(a$|>&9Ej0wKb3c`Svc4|*s}=<+%_qDHY<CkzW|(W7S~HucEf26H2wpPEoetV`R_z6blRbT0n{GwUzMC4Qqa4(Tf9iuSd?~090$;!*JVQy>M)>1Hog)CGG1RA$Z;>t=#u(<HmKVaHn;uhlKEFAN!JCq}d3&iKTgaDOC)Hxeb~pFMHi*-xb1m6Bi10l7%FspgV0A9RNZmrk*s#Y#K{5Wa<<o}wWm3ZoXYITMM;1O9mUVsjD?5Hm>3ZTbKKSnz_^hrOOtG0(0zu-lsbWoEwH8WbJF4Do61jaWiNfPoSP;!Svz0=q?8(Cp+3@*eV#d>Go>%r(vP<V_!gR2*iR=1nQATkyZ{j+qlPIpY^;ARLu?sJ@BH+z(0sujPaegN}Rh<KM9qe;p+<h=97+3!3(X1p}Pzc6xW~vP1Nbj-3II$l(;}Va6dk6y}%Z3B7LZ|b)ejfo*moW(X7FpXz1>yg3ti_nZ=NA~(D?E2I@t%d}_!(eUs)6SMs|t`2c+Ti+@LaiP>=-j5U+oYUQuOC!kO=%o7fB<YtIZ4L>!K`%BB+T`W1m-Dq=-I;{2cn+8-49WM+#a+v~?tHhd#GV8>$9oL7!uMfj&oO4tGv6ljhDv5I;mOq<RM9qm6$!qW1PFPL*0R2FrTqXbus1!u+03d2MVjnPSa+;u4CR2V+q9Z`j2@{p+AIL*O~nMuN~1`=>KPYk;okIR>@z9ZTmK-(p%^2}*|zRm^kIAJ@cS=D97lV-TNqFK!4OU3;Aiv$sH*&CT{AfLGSt6&}87XJchcwD(tzjRizDVS!Z7j6QcTxgp8^8bqCEUT47PM^$%)+YS>YXcwdS3TB8JHgS=3A`zNcXK@sLgpL$i&eZK`#=8g|Yg!lOv$Y*^DjvVtqx2TLdv~_T0(K#MRJCd8jptel=U@?mX>^r$4&yo2tZAHOVr-ywK>>+nW$yEb1cz8dFa>HpEAnRg;A;Avsw$OGhRh_WEewDaf!@=;Pz58S_PKKC<PjyTDb|*CpxFs~p3?JsV>%fPte&9ymdYkjT$i{$a^uB9uanH6`7C%<GcK;A2G%Osa$*TC2lcdzdDeBT8hMbO$MY%Fkdo993C~aCJ;9AwlyQ#lBkYvCWdu5Tkb%~qjyNe|r9~?Q(ZCyJJRkhmA6&00QfvvKNe#{15b`$x9^ylmkOr=M-qP_Ul8}LF`8>i5mXGZ;F|Gc#oYe;HRTMZjKb3_Cw&@Fu_j6wD^2+X(j>i~3e+|IhE2>2wEFT@AZ=60lfxi#B&}IR^4gSC>Z(=%;1<ttUe1JxANl8Sofg-FLflcq4EL)0#?IWp1M@W&KmGk*VTrenE31Wi5fZ0HPa1TyJjv4(dB^m3G6K1FLK-Zm;AQvKPq0R-j#R+JNfCQ<-GddrjDYdhG5cpt2SNj=JY}P6a9;an8)R52gTYE$K8B&JX(cO(IWM$D+g=DFZJE&=2-6QqpAPCw^)A&BX5GjF`=d`4jJQh?bjFaP>FGzgc!%pIBPydxJ?ty={?fN>fMw{mG{7&J{Ha2M4E<v|I7TT$V8Pg=Q4-&QQ8tVXmE#Itzi;!)OmYUd!w|%x&1}mA0q$-4}QS<@<#sGXjf`EfIPIVdA8xH&<5O1r6IMyLC_jTOewp~eHQWH^aznyTZAvsHBkgFuU^-R|!V&+^om>XA*e#=tbsCvy1qz!{2w98r(5-@>6N*Y~QiP(vft?Gq{*J~tau<uf<<%L|&DY4u)4KjUPe^|lG)joqr#8%yRYPtmU=X2pdU0}|tyY_?XBa+oWx;?$|T_J`UY}vq5zl7FE9<}eK8GW+I#%Gc}9JUn&4N)aVfN)#VZcCKx5EO`<Lx8t^L2szT=(l7cdGJatDdX@_AqQ8^#3?sXPY<^zG!eNPCZ1m($aXR<?rPe}QkcrUI!n&J;^2=fgd~}ZrE|<_uHVb?+y$h`2ROI@FInh3hr;$MSD@(^I^7^${K>kgKcORipc}8j@*&$R2J}tg$zRI$Q3nTnI4xBm)c_GIv~j3yvHMqA-j&K;n_Cs0XU`M3hJ}n3t6*l7%cBTC3?e?h-TT4VMy$^63jOkX^g}8Fh5v&3IUa%xrY+n=aFUUpWry9mf)1~Elsb9xmnU<yZhv^Xi8e8EBb@px%jT=e?1?BI53CyVDI5#L7xTR3BCZ5^X4~#ehB+W@zXqlsOkuN()&_2ECGZ2%4nWD@?or5()J_vwIm4dFcb`|-hw_lUfJqiN-gM#LvY2$^a;Pk-#P8bJ`zTfzK84h52TbNDClM6}(Ch+0Iz#9R;tcW_XNal+zrGhmD@8tulGBXvV5sTP2}xc_f#?1H^0YN56Qb3p8>#YGhpNXMAOTu)akr(kT=L;&IOn6R8tHU@(C&s!buoUlA|nGxU39OsF9m6SoGiy1b7uEBLWkn9Dt+gLjcUE(udNR9%sLHuDOd<+vXrUUVoFK<=Y#!@Q8Rc4aa7a8D~wH5FnZ*0(DK~nExr2~bTI>Q)*DW1usT*P5N)M$Q#*lU>qfLq+{fDljx0VF@&0`>&)40p_Jt_&ihRR<o9WiNiO0b}R=@Cc0<*RbDT4F}3aBx%_gucUph=_>3!j9fk%Kf7Ttabu4i@ABop=rUpb;e(RX{bi1h!wf!>1I}6D4y^@oQq=fz!TA{nxzRc&RjT-6m|>Aml#U8mVQE)<5TEb$&5B+VN19x7NsJj40DmX2ho&GMhd0dPbt4&^o2~#lr$D$WGrylQO-_q9rc(d%|{am>w!De5_rSw$psb92T5O4X24Y$>9ks$Sg@pq~?^XixH^uXjjVv)j>7439*pO)W>o-P$qvH#b45tW8N}$g{?^sZt&*o`)X+GquYYSi-nGF-LnBA*f2ZW&qdjo$WMBv$;0}0m&F>8We}md16O&zHdjuBuuoPGxz?;S!!(+}chAS1L`8_75l>`^!ZT#>LV>6O1Yt04ihgg^v%HiX?}F~e$H}OYH!?lBcF&50nJlYn?30D6XyoNh5TNwrlNH7Xuh_5fjl^1K=)TnsOUxschtAv?l{peA#>J4^Eo=Z^`x#z)UR{Z4kx_;oixU4c9S}Z`e~9U^j|wJ?zx<F4pnB2|1)aq%bep^Y=!fyo;)G85r5$T@Y@m~MSt$*G_n2HZv3r2L2dU0coMxS+7sN%qfcyU)t_n^y*o^@`qhb>EPOzw&8}^bZm-9hW8G{W+tf=Z)UiX6pR;l(9kRFc4fj2?^^SsL;)lC?vJy8-=4EB#O{xncOGXoXW4iuim)oCPafQbf2Ky9!Z$b-jtbD|yIZ0_J{eIU(slws0Xm*!E3H7As%FPM^HEFu4sX5iIWe4-<SzzU+jYu>V&{V4AYR(iv$>i+>*bsYUv+TChLBvgEiE07l${6@EQ`9Qi`D7$CBS@-nxmbUUXqHPf}Zt>iuV8Ii#sMKE%x5of+<8q5rdf`t$x-WNQ74j>Se33Q|%X!vE1|><t%7x{0aS34W0qA?4nk~y9g<UiWS&`8uMs~Q7K|ZGyTRR*XZ~mgJ(Z?Qr41r`%S43)C2s*cRjyN)uz6-=JHJymE=k-qLlvodJ^hZwlPMyxdAn4HSzm^gt!<KQ>RX``2+a@GJ`+CzNLDOKq?QKgdtD*d!j}4h_)@=G2*(r?vG|E-%8jBe}*3I98k+ru~U#N0EB{}a~n-gYrDI(Avkr2xqS_YbNXLI}rZ?rKF(UMc9JM*4WB>PyMjeSjVV=*tjGM%vqzP~L944SJ^3(6>x-i${jL9%?ffJhX9lsK3?bF)4u@Lk~}k9q&%uS%Pk3EIfqoV`()vqqUQ2<u1&)Y1DXlFVkPq5G*bjhNPxndgfpDh>0k5!0kFLF?vOx=8=$(L2tEj&d-*8IV**eBA=T>(l{QWL3eVv7j=pMl!UblL5cbK<A9&3cTnhZo`$t8EhOJ4G)`FaR?wK<TEy_%W{NWI+n<|b+6|unC>R#M9gt_pjwA1Be+2|4(HcdmWxeAtOU_dtc9CYF!m+~XIkx#VxOM<*Jj5T7>*W+I&aE!3*;_Y%)`O5$f^1JZ^Q`W)1bsQ+QR@!yUb)K^v6=GjzUeyZjsXAgjM=@cw(KA?bU-t)SfZLy1@TY7S~3umH_(cHl)w$LkmpT{~4)sHhwrxh9!gsA!&&DZQ|016E*3>o{efKY-vSt#TuD~AaIaZ4jP^aMt~FhahyqBPf{y`VhtfxX>Vblh5{|1S}$Ftjq4Ynx`uH=-{ocRVP;i~rZeEUKP$!6pUfTu8mK5+Lc9)-Ddg{iH;1`0oZ<rGd~IyPb;Naf98X%jySRb)FqyMU8ADD-STMdQupN62#q0#s0a%&rI^6drKdHvJLv*D*RQX_Clr6bQol&+{6_T02q4C@UW-RnY#J-7$KzJl85R%g=9c}+mS)WnPi=AZ9!DTo=iy27Gz&-JD7^4>sMx7rS(}d7{7;D-ZXL<jwH6zCJg%YLQFAD~wv}BLAdS&28+!d5A{>F4SscHAo-Sc4N&2BD0aF0JnVw0WE!*@F|H?*HjB#o6=mk0p!Y(+eF7;OfL>JI$_%}E#ypnB4S)mew>>(r|}oI!$cZ2&AWN2C|to2wM=L{nWlnWR~nl0+U@DFUgzND8Ril@%1j&|e?b+fyd7nRGi9#dm(ss5`GI2<gXp-Ean^i|xHl43AhLQDv2&o*GbK`YJnuVid<_SRtNKXkEO}7LY;lUtbqcm3={r#56WI*g0MT6bi~gm>3=}rE@6OEXkD+nK`<yP5VqwSxsa{-h~&I%mWN>4zv-Y1~cIFn;E#^cz=|QN?v%#h+sUa6*Ht@NpMY)zUFg*^KC#=+sF!GqJElGXf7E7x$=YB$(C@m%(DlbA&)T6UgODymUY%P#^{$xK1mDk;643VP9pe#BYNnFS?$j#j4+?thc|@0?Cy)C9XKtbQ8K287x_HihA*GB94c$HBT`{^+}P)O=K(F-0>IUTJ7er|sI5uD(msm(Dw>{W$d020X}y3RL5eWR!g0Wg$YziM7T~@$_Hk<{Hfn76^RNKbH(fVR<j88)e=%L-C1SWfLa`?Xzp<X0!~wLg&&b*d@QVr7u3N1<l@tJuzmdsOggD81DH^!hAxuhgR~*xa2<enaRIvMb1Jv$?$^=*Z96*TzIzaQQ+AOo}S`lYhg$ME~(RibCDH7;1^dkz!D(0=;WFB;i+QXNjyNdW=rALe#b;uQE^b>fL+8@1V2c+spDfu6D;Zr>Zuu;-ki+3qc%+UZ=6O|gX>BAE>VeQIl^L!!~J<@PIBvIznEtoYRmj{HMF+hvcMg!7PIa!FT!zK1zACPI1avm&>qucCI&9Q)tIE<QUv2dAVm=8>9F$Up>@+K7qkIy<$k21sTd$`iy&>|iO(M6^8C8dyIor-#c5v95?8G0K2h?U~#f=W!i)-61?gak^}ZoYRTEHXx%4+yf}-SpR+Cd20Vohc}sFES4%><NZOyuzMC;zDnLAh|dLX!QqN`iUv+XtH8w97XKbM-f*Mz|(=M*-B3v<VfUN@_&o9S@jq`3P3y<<`P*Rq`g@ebGJ3Pk_UvBZVS}$W5{MWn`^~t6Qjvv{wH7;nTq!gJWlX1&WyhSsf{woIGB`ms^xVInj+ak0o9R1dH;9Hk_AGb^OqEX!NACn_M{tF4g3fYPvA<Twzct?Z$B)WF5$+PEi4LwWTh%Efe*f%-sLtTIGF9&JDM}*5lP?JSqwRfC#%Qblq^=tWCu<Bh;F$&-dqT1l?h_;h2NONAHfb7@IBsTtK1`3^ypvvp_UR9fSC;1Qs5)E<EkQ%oO9WRbh&&V0tFh7-C}8V!q(Wd7iZ+tn(7n*3Z_i{nxM2XoB1DO`)e94B6m>7?B7`Crh`Q{sM?*RKE(FKnEEatXJ|&GeHtheu*?-`R4B5uDLWZ;u)X4vzFoP8?LI%%!CeQO`yvhZXz9tn9!$cx=AQk<tT1(z+P1oWyEDrOWc%l2ZXNQlSg5|Bw95YV^Wer?MR;&z$SnDM8YWYjm*eQlk*{cSKfr7Bv7q;f7QDrdoRK8GAprn?1UG0-I|16ZBthr@zu@Ttk+9puy<CVOkr8U#GzHRW2vQ%@DrQ|WC%1?ZpUdOLeIY5yu3tRtZ|)H_>PEcfO|)#fqFzd=^n-aU)KeF{(Yue_vOdzVx=Hd>(QxY4CfBuy<(cF8=X~dp{3S&XPU`hdz!-@&KS_YpEXesoPHvSw)q`fym2WA&`1rEU%gY<b-dT>Hixq4D)`gdzK{`~0g5S;50H(?dz3A<N4f{yrRAgw@p<ksqAB<f9KJ<y?Z0{=e{L^Qb*n+WVwJocWgsXmjUPkp41N&d7W%WO}Pk*tyDZ%X!&W>E-0~8^h*kAN;ktUtKH3X^6X_NHUFx{4oD6}tM#0&*K%~f>+2nSeQ2%qO-K;6*NH1-12+4(lx?9w3R-_c!fp?sinEEk+kYJ!L5!J9FeG=ki!{$E4Kb9=_e((XMIfS|&(vqHLB8|}!VdE#3yWTo>Di|rLaex#N7pV{0o;Wkm+%xm`|_96gdQH$&Vb&U(j7J}E?-8?mC&(Laoz)z6t5+u3=F1m(Th^;gj>EQOlE?=}|gAbF^gEYDb&nDb=@dy*zppvf)Gg$`&&0tq`NW!Bl7=IA*ktHt{YxlMvd{nD|8cXu_C$y;d2%p0s<%Lxgfpg=Hb0Mar$^}zq6Z6K%8xmZl|IH>(HJ)*UtPuoj_y@zO0;7fIHZX)d8{%fv3fAW(N6^VRHPr5{Oaz)cRhg|TDVZqoW8nFWhcXp6!U@g#GoLHHki#@U`*PSl$ZSGsU}~`>_yaf_gP>|2hU@z*38Z$s1tC^&7RI8oGU9tc{!jod1YDxu$%(&Fg_GfeI<^pTSucET6WoNeVdO8L$BOkQ3>MEP+dM>g$+3|QMqjv|96Fp2wN>p*^CVX)Y{<DzeiJc>cve&1PSj=rQLNGfW^mf5+zn754`735IRcc85n~IXE2}Q^3aDK|#_}EX(`m=@NlElE)p3oph?(PjO!yQN7YB_8$+L)G?CaVJcVYaNiG@PpS)11T0WX1Ei;`!c2}F*~qPRu!^Nur#RP<lDK~bf%LighzardhJ`PsM@QBLWS>ps@!0>s-%5>Ctc9Bw3`-m%1cL^J3HZ1vj`-`yDWdH5omFWlTcdf9`OSrz=k9953lKi~Jhtk}glNfGk$6nwp3FB)V}Jt1R2E&vV-=>rOk9`9A}05{;gIJAh2;|f|gB@hJ?gy`yFQ$&?2|M4ZrfJj=}3=XTif14V=%@}tZ-4<VBM(n5~>NUJKXasBK#V--}2^vAaRr84(=O!1KF}V3AyDhv;D(A@_p0&o*b1DQ9h@NrAG$|gFk0<Y$hW|7aeLK5%{@V?A;b&Y3IgHyNTx=-$W;Eo?YJ%ALVhxIU|1*#TfMt&VF<;$lKS!9(MTOw-o8J`>_&tPKyA4#hg4VaBI9?E=grgv#8DMTJ!zFsjinGj2-p8*Nu;|bQOH?A?F=$GySZL%w!V(j)3PVsh;(T(@KRZV)Y`juytY1|S>9<|D)m8PjP(_<Uk;WWmnK{h8)&z~D2?iL=8`cMrA=+G}*T0Bp{iGgbF98_CaFsY+sx>HBdkNm81xV7_RpKhbPL^B!{?GD7>|wHwvEK{-Lu0o5j5r-*$xr|QwGQT+o1I&a1OFsj<1W36BuF~4v#;>`QZA~`TGQ1MOj6}A)D)?P=-}*qZ0%SfSevsL3Z3a0Xk(`gEghl1IaL<gpT#;5IXn?Y*i2GDec_|46d8Qn5lq0KX9T@rRbK327?RHUDiGjS#r}*tPC9(Y#O84_IMzBmV{wk(59nUqAQ6g}`^f#uH{a}rc$IXlj6ZJtum(QpM-DaBk&BLj{#{{*cjs5DVpF+RmI1|1L0g^7{nAEw<%K}ah*FbDls=M&Gw1{Vw`7?z0N^3l#T21f@ckJKS|oST%s$GyidR*P3ky+qpx6M^=o0_{",497278),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19811},{"Region",55303},{"Dynamics",27011},{"Geometry",137885},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48111},{"Cabin",43813},{"Chase",48422},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"civic_v3",82862205562321},{"e46_v3",102816907554672},{"challenger_v3",93279418033653},{"porsche911_v3",116867508052993},
{"gclass_v3",87275602483415},{"wraith_v3",82511259282977},
{"taxi_t3",106885601951009,76538950066650},{"corolla_t3",109941600903093},{"gourami_t3",129117582132404},{"gclass_t3",134168848665089},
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
{"illinois_t3",101484760155374},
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
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_zhiga",125367391851866},
}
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
guard("cabin",function()
VIEW=Vector2.new(1180,820)
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local fake=0
do local t=os.clock()repeat task.wait(1)local n=0 for name in pairs((function() return{
["cab_regent"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d4d6da",-1.360,3.007,-1.392,1.361,0.720,0.362},{"W_leather_0_6a452f",-1.360,3.283,-1.507,1.461,1.344,0.649},{"W_glove_1_8b5e3c",-1.360,3.456,-1.452,1.910,0.437,0.614},{"W_gloss_0_303338",-1.360,3.286,-1.474,0.689,0.164,0.133},{"W_dark_0_565a60",-1.360,3.293,-1.481,0.663,0.122,0.068},{"R_glove_1_6a452b",-0.482,3.531,-1.178,0.236,0.194,0.170},{"R_fabric_1_39424f",-0.537,3.157,-0.535,0.366,0.877,1.300},{"L_glove_1_6a452b",-2.238,3.531,-1.178,0.236,0.194,0.170},{"L_fabric_1_39424f",-2.180,3.157,-0.533,0.375,0.877,1.303},{"C_wood_0_7b4422",0.000,3.113,-0.908,5.397,1.005,4.116},{"C_star_1_dce8ff",-0.002,4.963,1.246,3.782,0.291,3.162},{"C_soft_1_a99b8e",0.000,3.042,0.086,5.598,4.492,5.717},{"C_script_0_d4d6da",1.351,3.468,-1.955,0.518,0.096,0.042},{"C_screen_0_101418",0.000,3.865,-1.923,1.098,0.358,0.180},{"C_paint_1_808890",-0.002,3.728,-1.223,7.321,0.596,0.449},{"C_mirror_1_94a8ba",-0.004,4.178,0.804,7.194,1.385,4.200},{"C_metal_1_d4d6da",-0.276,2.730,-0.221,3.568,3.439,6.856},{"C_metal_0_d4d6da",0.000,2.777,-0.908,5.401,2.632,4.116},{"C_light_1_fff1d8",0.000,4.846,-0.518,0.570,0.049,0.146},{"C_light_0_ffd9a0",0.000,3.212,-0.908,5.400,0.259,4.116},{"C_leather_1_b6987d",0.000,3.518,1.246,4.164,2.635,4.364},{"C_leather_0_c6b5a1",0.000,2.313,-0.211,5.620,3.206,6.110},{"C_gloss_0_2f3237",0.000,2.875,-1.352,5.100,0.465,1.253},{"C_fabric_1_685545",0.000,2.616,-0.661,5.320,3.642,7.010},{"C_dark_1_2d2f33",-0.004,3.134,-0.324,7.253,3.477,7.504},{"C_dark_0_37393d",0.000,2.794,-1.688,5.178,2.563,2.524}},
["cab_sovereign"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8dade",-1.400,3.513,-1.550,1.405,0.247,0.176},{"W_leather_0_2f4364",-1.400,3.552,-1.567,1.492,1.362,0.680},{"W_glove_1_d9cdb8",-1.400,3.728,-1.515,1.949,0.431,0.609},{"W_gloss_0_3a3e45",-1.400,3.574,-1.492,0.117,0.106,0.049},{"R_glove_1_bbaa8e",-0.504,3.809,-1.245,0.235,0.194,0.171},{"R_fabric_1_2c3036",-0.569,3.434,-0.604,0.383,0.880,1.297},{"L_glove_1_bbaa8e",-2.296,3.809,-1.245,0.235,0.194,0.171},{"L_fabric_1_2c3036",-2.227,3.434,-0.602,0.389,0.880,1.301},{"C_wood_0_4a3a33",0.000,3.394,-0.921,5.754,1.028,4.210},{"C_star_1_dce8ff",-0.006,5.291,1.199,3.841,0.243,3.136},{"C_soft_1_9aa0a9",0.000,3.299,0.122,5.865,4.516,5.523},{"C_script_0_d8dade",1.450,3.730,-2.015,0.685,0.068,0.042},{"C_paint_1_808890",-0.009,4.146,-0.948,6.581,0.721,0.366},{"C_mirror_1_92a6b8",-0.016,4.478,0.742,6.417,1.277,4.203},{"C_metal_1_d8dade",-0.276,2.987,-0.281,3.648,3.462,6.856},{"C_metal_0_d8dade",0.000,2.868,-0.921,5.758,2.324,4.210},{"C_light_1_fff1d8",0.000,5.081,-0.578,0.570,0.049,0.146},{"C_light_0_e9f1ff",0.000,3.536,-0.921,5.756,0.095,4.210},{"C_leather_1_929caa",0.000,3.833,1.186,4.244,2.726,4.364},{"C_leather_0_bfc0c2",0.000,2.570,-0.271,5.998,3.229,6.110},{"C_gloss_0_2f3237",0.000,3.120,-1.413,5.474,0.441,1.253},{"C_fabric_1_495468",0.000,2.935,-0.721,5.697,3.788,7.010},{"C_dark_1_2c2e32",-0.016,3.364,-0.385,6.477,3.446,7.504},{"C_dark_0_36383c",0.000,2.947,-1.683,5.524,2.378,2.393}},
["cab_spectra"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8b878",-1.360,2.090,-2.805,1.346,0.660,0.332},{"W_leather_0_6e4a57",-1.360,2.365,-2.909,1.446,1.288,0.601},{"W_glove_1_4a3a42",-1.360,2.512,-2.840,1.891,0.439,0.616},{"W_gloss_0_303338",-1.360,2.342,-2.868,0.719,0.165,0.127},{"W_dark_0_565a60",-1.360,2.349,-2.872,0.693,0.122,0.066},{"R_glove_1_33272e",-0.492,2.580,-2.564,0.236,0.194,0.169},{"R_fabric_1_7a6a58",-0.540,2.208,-1.920,0.361,0.873,1.301},{"L_glove_1_33272e",-2.228,2.580,-2.564,0.236,0.194,0.169},{"L_fabric_1_7a6a58",-2.179,2.208,-1.918,0.372,0.873,1.304},{"C_wood_0_8a6a4a",0.000,2.227,-2.252,5.503,1.040,4.210},{"C_star_1_dce8ff",-0.002,4.013,-0.074,3.188,0.153,3.022},{"C_soft_1_afa09c",0.000,2.580,-1.226,5.604,3.528,5.558},{"C_script_0_d8b878",1.383,2.591,-3.346,0.615,0.096,0.046},{"C_screen_0_101418",0.100,2.998,-3.309,1.440,0.398,0.282},{"C_paint_1_808890",-0.010,3.105,-2.605,6.954,0.348,0.403},{"C_mirror_1_97abbd",-0.012,3.395,-0.519,6.820,0.816,4.064},{"C_metal_1_d8b878",-0.276,2.269,-1.612,3.568,2.475,6.856},{"C_metal_0_d8b878",0.000,2.143,-2.251,5.507,1.324,4.212},{"C_light_1_fff1d8",0.000,3.925,-1.759,0.570,0.049,0.146},{"C_light_0_ffc98a",0.000,2.416,-2.251,5.506,0.096,4.211},{"C_leather_1_aa918b",0.000,2.610,-0.145,4.164,2.705,4.364},{"C_leather_0_c3b1a3",0.000,2.059,-1.602,5.703,2.657,6.110},{"C_gloss_0_2f3237",0.000,2.116,-2.743,5.135,0.229,1.253},{"C_fabric_1_69545f",0.000,2.278,-2.052,5.403,2.924,7.010},{"C_dark_1_2c2e32",-0.012,2.484,-1.715,6.880,2.991,7.504},{"C_dark_0_313337",0.000,2.376,-3.021,5.225,1.686,2.308},{"C_crystal_0_dcebf5",-0.100,1.917,-2.775,0.210,0.186,0.214}},
["cab_vantor"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c9ccd1",-1.419,4.009,-1.593,0.138,0.131,0.081},{"W_leather_0_4a4e55",-1.420,3.991,-1.653,1.460,1.310,0.723},{"W_glove_1_3e3a38",-1.420,4.157,-1.614,1.891,0.449,0.626},{"W_gloss_0_3b3f44",-1.420,3.727,-1.533,1.344,0.698,0.406},{"W_dark_0_565a60",-1.420,4.002,-1.628,0.713,0.120,0.073},{"R_glove_1_2c2a29",-0.552,4.254,-1.337,0.236,0.194,0.170},{"R_fabric_1_8b8f78",-0.599,3.877,-0.696,0.360,0.882,1.298},{"L_glove_1_2c2a29",-2.288,4.254,-1.337,0.236,0.194,0.170},{"L_fabric_1_8b8f78",-2.240,3.877,-0.694,0.371,0.882,1.301},{"C_soft_1_888a8f",0.000,3.824,-0.208,6.104,4.687,6.010},{"C_script_0_c9ccd1",1.452,3.960,-2.100,0.542,0.096,0.042},{"C_screen_0_101418",0.000,4.347,-2.069,1.148,0.398,0.191},{"C_paint_1_808890",-0.014,4.641,-1.149,7.540,0.494,0.403},{"C_mirror_1_92a6b8",-0.016,5.171,0.677,7.404,1.443,4.161},{"C_metal_1_c9ccd1",-0.276,3.427,-0.367,3.688,3.462,6.856},{"C_metal_0_b5b9bf",0.000,3.370,-1.007,5.768,2.449,4.210},{"C_light_1_fff1d8",0.000,5.818,-0.614,0.570,0.049,0.146},{"C_light_0_cfe6ff",0.000,3.805,-1.007,5.757,0.056,4.210},{"C_leather_1_88735d",0.025,4.407,1.099,4.334,2.996,4.364},{"C_leather_0_a18260",0.000,3.010,-0.559,6.118,3.229,6.513},{"C_gloss_0_2f3237",0.000,3.485,-1.499,5.551,0.229,1.253},{"C_fabric_1_54575c",0.000,3.585,-0.807,5.785,4.210,7.010},{"C_dark_1_2d2f33",-0.016,3.951,-0.471,7.463,3.740,7.504},{"C_dark_0_313337",0.000,3.388,-2.113,5.553,2.380,2.981}},
["cab_gelande"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc3",-1.400,3.884,-1.569,1.314,0.652,0.373},{"W_leather_0_3e4147",-1.400,4.150,-1.682,1.434,1.254,0.671},{"W_glove_1_2f3135",-1.400,4.293,-1.628,1.861,0.450,0.629},{"W_gloss_0_303338",-1.400,4.131,-1.642,0.699,0.162,0.132},{"W_dark_0_565a60",-1.400,4.138,-1.646,0.673,0.120,0.072},{"R_glove_1_222427",-0.546,4.382,-1.349,0.236,0.194,0.169},{"R_fabric_1_a08a5e",-0.579,4.007,-0.706,0.360,0.879,1.300},{"L_glove_1_222427",-2.254,4.382,-1.349,0.236,0.194,0.169},{"L_fabric_1_a08a5e",-2.218,4.007,-0.705,0.367,0.879,1.302},{"C_soft_1_86898d",0.000,4.090,0.085,5.744,4.946,5.390},{"C_script_0_c9ccd1",1.387,4.379,-2.118,0.605,0.096,0.047},{"C_screen_0_101418",0.020,4.767,-2.082,1.292,0.398,0.258},{"C_paint_1_808890",-0.001,4.618,-1.747,7.399,0.518,0.441},{"C_mirror_1_92a6b8",-0.004,5.377,0.312,7.274,1.926,4.856},{"C_metal_1_c9ccd1",-0.276,3.563,-0.385,3.648,3.462,6.856},{"C_metal_0_c9ccd1",0.000,3.438,-1.305,5.532,2.312,3.650},{"C_light_1_fff1d8",0.000,6.008,-1.382,0.570,0.049,0.146},{"C_light_0_ff6a4a",0.000,4.149,-1.305,5.530,0.208,3.650},{"C_leather_1_704441",0.113,4.743,1.010,4.469,3.394,4.507},{"C_leather_0_8a453d",0.000,3.110,-0.375,5.753,3.158,6.110},{"C_gloss_0_2f3237",0.000,3.780,-1.516,5.232,0.479,1.253},{"C_fabric_1_4a4c50",0.000,3.668,-0.825,5.457,4.103,7.010},{"C_dark_1_2d2f33",-0.004,4.114,-0.488,7.333,3.794,7.504},{"C_dark_0_323439",0.000,3.661,-1.577,5.308,2.654,1.974},{"C_carbon_0_5e636a",0.000,4.011,-1.305,5.528,1.032,3.650}},
["cab_torvane"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc4",-1.399,3.736,-1.975,0.138,0.133,0.077},{"W_leather_0_43464d",-1.400,3.695,-2.057,0.360,0.324,0.269},{"W_glove_1_2e3034",-1.400,3.884,-1.991,1.832,0.453,0.634},{"W_gloss_0_34373c",-1.400,3.491,-1.946,1.285,0.637,0.353},{"W_fabric_0_4f5153",-1.400,3.750,-2.052,1.412,1.234,0.643},{"W_dark_0_565a60",-1.400,3.730,-2.011,0.633,0.121,0.070},{"R_glove_1_e0ac1e",-0.560,3.966,-1.709,0.236,0.194,0.169},{"R_fabric_1_4a4e56",-0.578,3.593,-1.064,0.360,0.875,1.302},{"L_glove_1_e0ac1e",-2.240,3.966,-1.709,0.236,0.194,0.169},{"L_fabric_1_4a4e56",-2.218,3.593,-1.063,0.365,0.875,1.303},{"C_suede_0_4a4d54",-1.400,4.141,-2.651,1.480,0.423,0.928},{"C_soft_1_4b4f56",0.000,3.467,0.594,5.846,4.516,3.641},{"C_script_0_b9bdc4",1.414,3.762,-2.484,0.618,0.096,0.048},{"C_screen_0_101418",0.000,4.129,-2.452,1.098,0.378,0.183},{"C_paint_1_808890",0.003,4.222,-1.909,7.483,0.422,0.431},{"C_mirror_1_93a7b9",0.000,4.635,0.250,7.354,1.137,4.248},{"C_metal_1_b9bdc4",-0.276,3.155,-0.750,3.648,3.462,6.856},{"C_metal_0_b9bdc4",0.000,3.120,-1.390,5.618,2.493,4.210},{"C_light_1_fff1d8",0.000,5.330,-0.997,0.570,0.049,0.146},{"C_light_0_ffc21e",0.000,3.583,-1.390,5.617,0.105,4.210},{"C_leather_1_4e5259",0.000,3.941,0.716,4.244,2.606,4.364},{"C_leather_0_656259",0.000,2.677,-1.021,5.891,3.107,6.671},{"C_gloss_0_2f3237",0.000,3.283,-1.882,5.368,0.238,1.253},{"C_fabric_1_53575d",0.000,3.332,-1.190,5.719,4.246,7.010},{"C_dark_1_2d2f33",0.001,3.595,-0.854,7.413,3.571,7.504},{"C_dark_0_333539",0.000,3.138,-2.575,5.414,2.424,3.139},{"C_carbon_0_666b73",0.000,3.535,-1.390,5.614,0.765,4.210}},
["cab_zuffen"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b5bac1",-1.240,2.397,-1.585,1.246,0.678,0.298},{"W_leather_0_46423f",-1.240,2.657,-1.658,1.364,1.294,0.518},{"W_glove_1_7a5a40",-1.240,2.824,-1.587,1.793,0.441,0.623},{"W_gloss_0_303338",-1.240,2.659,-1.624,0.639,0.168,0.124},{"W_dark_0_565a60",-1.240,2.664,-1.631,0.613,0.124,0.059},{"R_glove_1_5c4330",-0.419,2.864,-1.304,0.236,0.194,0.166},{"R_fabric_1_5c6470",-0.417,2.502,-0.653,0.360,0.857,1.310},{"L_glove_1_5c4330",-2.061,2.864,-1.304,0.236,0.194,0.166},{"L_fabric_1_5c6470",-2.057,2.502,-0.653,0.361,0.857,1.310},{"C_soft_1_928f8a",0.000,2.708,0.172,5.183,3.908,5.241},{"C_script_0_cfd2d7",1.260,2.900,-2.105,0.514,0.096,0.046},{"C_screen_0_101418",0.320,3.192,-2.074,0.919,0.338,0.156},{"C_paint_1_808890",0.000,3.194,-0.902,6.882,0.518,0.402},{"C_mirror_1_95a9bb",-0.002,3.502,0.681,6.745,1.024,4.144},{"C_metal_1_cfd2d7",-0.276,2.396,-0.372,3.328,2.854,6.856},{"C_metal_0_babec4",0.000,2.414,-1.012,5.071,1.991,4.211},{"C_light_1_fff1d8",0.000,4.145,-0.619,0.570,0.049,0.146},{"C_leather_1_878075",0.000,2.883,1.095,3.924,2.615,4.364},{"C_leather_0_a49d90",0.000,1.977,-0.362,5.332,2.617,6.110},{"C_gloss_0_2f3237",0.000,2.333,-1.503,4.812,0.443,1.253},{"C_fabric_1_55514c",0.000,2.367,-0.812,5.027,3.226,7.010},{"C_dark_1_2d2f33",-0.002,2.742,-0.475,6.805,2.873,7.504},{"C_dark_0_34363b",0.000,2.432,-1.854,4.837,1.922,2.455}},
["cab_kaveria"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_aab1bb",-1.280,2.468,-1.578,1.286,0.684,0.347},{"W_leather_0_3f4654",-1.280,2.729,-1.675,1.412,1.308,0.625},{"W_glove_1_3a3e46",-1.280,2.896,-1.622,1.832,0.450,0.632},{"W_gloss_0_303338",-1.280,2.732,-1.644,0.679,0.165,0.127},{"W_dark_0_565a60",-1.280,2.738,-1.648,0.653,0.122,0.066},{"R_glove_1_2a2d33",-0.440,2.964,-1.338,0.236,0.194,0.168},{"R_fabric_1_34507e",-0.458,2.594,-0.691,0.360,0.871,1.304},{"L_glove_1_2a2d33",-2.120,2.964,-1.338,0.236,0.194,0.168},{"L_fabric_1_34507e",-2.097,2.594,-0.691,0.365,0.871,1.305},{"C_soft_1_97989a",0.000,2.728,0.176,5.473,4.011,5.201},{"C_script_0_cdd1d7",1.340,2.981,-2.122,0.568,0.096,0.045},{"C_screen_0_101418",0.000,3.368,-2.090,1.098,0.358,0.180},{"C_paint_1_808890",-0.001,3.489,-1.395,6.883,0.398,0.422},{"C_mirror_1_94a8ba",-0.003,3.770,0.662,6.752,0.871,4.149},{"C_metal_1_cdd1d7",-0.276,2.417,-0.388,3.408,2.957,6.856},{"C_metal_0_acb2bb",0.000,2.492,-1.028,5.354,2.208,4.210},{"C_light_1_fff1d8",0.000,4.116,-0.635,0.570,0.049,0.146},{"C_light_0_5fa8ff",0.000,2.814,-1.028,5.352,0.080,4.210},{"C_leather_1_909db4",0.000,2.958,1.079,4.004,2.621,4.364},{"C_leather_0_bbbdbd",0.000,2.000,-0.378,5.550,2.725,6.110},{"C_gloss_0_2f3237",0.000,2.392,-1.520,4.890,0.457,1.253},{"C_fabric_1_4b5364",0.000,2.367,-0.828,5.250,3.289,7.010},{"C_dark_1_2c2f33",-0.003,2.721,-0.492,6.812,2.796,7.504},{"C_dark_0_35383c",0.000,2.510,-1.647,5.109,2.139,2.108}},
["cab_miravo"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c2c6cc",-1.349,2.784,-0.585,0.138,0.135,0.071},{"W_leather_0_3f4248",-1.350,2.803,-0.661,1.392,1.235,0.570},{"W_glove_1_34363b",-1.350,2.937,-0.591,1.812,0.448,0.632},{"W_gloss_0_303338",-1.350,2.774,-0.617,0.659,0.166,0.125},{"W_fabric_0_d8402c",-1.350,3.363,-0.886,0.139,0.122,0.126},{"W_dark_0_565a60",-1.350,2.780,-0.622,0.633,0.123,0.064},{"W_carbon_0_666b72",-1.350,2.524,-0.572,1.266,0.575,0.307},{"R_glove_1_b5463c",-0.519,2.998,-0.306,0.236,0.194,0.168},{"R_fabric_1_6e7278",-0.528,2.631,0.341,0.360,0.867,1.306},{"L_glove_1_b5463c",-2.181,2.998,-0.306,0.236,0.194,0.168},{"L_fabric_1_6e7278",-2.167,2.631,0.342,0.363,0.867,1.306},{"C_soft_1_717479",0.000,2.790,0.975,5.426,3.973,5.655},{"C_script_0_c2c6cc",1.309,3.023,-1.096,0.499,0.096,0.043},{"C_screen_0_101418",0.000,3.390,-1.064,1.018,0.358,0.171},{"C_paint_1_808890",-0.015,3.515,-0.262,7.597,0.446,0.435},{"C_mirror_1_98acbe",-0.017,3.769,1.709,7.466,0.844,4.108},{"C_metal_1_c2c6cc",-0.276,2.479,0.638,3.548,2.919,6.856},{"C_metal_0_c2c6cc",0.000,2.543,-0.002,5.237,2.149,4.211},{"C_light_1_fff1d8",0.000,4.305,0.441,0.570,0.049,0.146},{"C_light_0_ff5a3c",0.000,2.868,-0.002,5.236,0.056,4.211},{"C_leather_1_784442",0.001,2.946,2.105,4.147,2.512,4.364},{"C_leather_0_924540",0.000,2.218,0.648,5.433,2.999,6.110},{"C_gloss_0_2f3237",0.000,2.461,-0.493,4.774,0.404,1.253},{"C_fabric_1_493c3d",0.000,2.437,0.198,5.133,3.266,7.010},{"C_dark_1_2d2f33",-0.017,2.886,0.535,7.525,2.964,7.504},{"C_dark_0_34373b",0.000,2.561,-0.899,4.992,2.081,2.565},{"C_carbon_0_656a71",0.000,2.710,-0.002,5.233,0.938,4.210}},
["cab_rampart"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_9ba1a9",-1.380,2.977,-1.692,1.326,0.664,0.350},{"W_leather_0_4a4d53",-1.380,3.246,-1.797,1.460,1.308,0.655},{"W_glove_1_5a4030",-1.380,3.397,-1.744,1.871,0.456,0.637},{"W_gloss_0_303338",-1.380,3.231,-1.759,0.679,0.164,0.129},{"W_dark_0_565a60",-1.380,3.238,-1.763,0.653,0.122,0.068},{"R_glove_1_3e2c21",-0.521,3.472,-1.458,0.236,0.194,0.169},{"R_fabric_1_7a2f28",-0.559,3.100,-0.814,0.360,0.875,1.301},{"L_glove_1_3e2c21",-2.239,3.472,-1.458,0.236,0.194,0.169},{"L_fabric_1_7a2f28",-2.198,3.100,-0.813,0.368,0.875,1.304},{"C_soft_1_797b80",0.000,3.033,-0.092,5.799,4.400,5.508},{"C_script_0_c6cacf",1.394,3.390,-2.237,0.459,0.096,0.040},{"C_screen_0_101418",0.000,3.757,-2.205,0.919,0.338,0.156},{"C_paint_1_808890",0.014,3.705,-1.103,7.659,0.494,0.428},{"C_mirror_1_94a8ba",0.012,4.170,0.452,7.524,1.315,4.340},{"C_metal_1_c6cacf",-0.276,2.721,-0.503,3.608,3.347,6.856},{"C_metal_0_a8adb4",0.000,2.736,-1.143,5.659,2.477,4.211},{"C_light_1_fff1d8",0.000,4.702,-0.950,0.570,0.049,0.146},{"C_leather_1_6b5446",0.030,3.442,0.964,4.264,2.592,4.364},{"C_leather_0_725747",0.000,2.341,-0.582,5.926,3.188,6.287},{"C_gloss_0_2f3237",0.000,2.841,-1.634,5.398,0.377,1.253},{"C_fabric_1_4a4b4f",0.000,2.650,-0.943,5.623,3.635,7.010},{"C_dark_1_2d2f33",0.012,3.084,-0.606,7.583,3.303,7.504},{"C_dark_0_323539",0.000,2.754,-2.135,5.441,2.408,2.756}},
["cab_ironvale"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_wood_0_9a5b2c",-1.330,2.635,-1.245,1.445,1.327,0.626},{"W_metal_0_d3d5d8",-1.330,2.368,-1.153,1.360,0.729,0.385},{"W_leather_0_3a3a3b",-1.330,2.612,-1.270,0.260,0.275,0.236},{"W_glove_1_a4703f",-1.330,2.809,-1.186,1.910,0.426,0.605},{"W_gloss_0_3a3e45",-1.330,2.657,-1.170,0.141,0.129,0.057},{"W_dark_0_26282b",-1.329,2.390,-1.148,1.146,0.564,0.261},{"R_glove_1_7c522c",-0.452,2.883,-0.917,0.236,0.194,0.170},{"R_fabric_1_55606a",-0.507,2.510,-0.274,0.366,0.877,1.300},{"L_glove_1_7c522c",-2.208,2.883,-0.917,0.236,0.194,0.170},{"L_fabric_1_55606a",-2.150,2.510,-0.272,0.375,0.877,1.303},{"C_wood_0_8a5228",0.000,2.589,-0.600,5.367,1.129,4.210},{"C_soft_1_a0998c",0.000,2.682,0.550,5.712,3.917,5.311},{"C_script_0_d3d5d8",1.341,2.857,-1.694,0.548,0.096,0.040},{"C_paint_1_808890",-0.001,3.092,-1.165,7.522,0.590,0.417},{"C_mirror_1_95a9bb",-0.003,3.433,0.975,7.392,1.163,4.381},{"C_metal_1_d3d5d8",-1.395,1.196,-3.136,1.270,0.515,0.503},{"C_metal_0_d3d5d8",0.000,2.256,-0.600,5.364,1.735,4.210},{"C_light_1_fff1d8",0.000,4.192,-0.457,0.570,0.049,0.146},{"C_leather_1_884e2d",0.000,2.887,1.507,4.104,2.667,4.364},{"C_leather_0_7c5239",0.000,1.964,0.050,5.717,2.653,6.110},{"C_gloss_0_7a7976",0.000,2.468,-0.830,5.169,0.418,0.730},{"C_fabric_1_5a473a",0.000,2.366,-0.400,5.414,3.287,7.010},{"C_dark_1_2d2f33",-0.003,2.740,-0.063,7.451,2.911,7.504},{"C_dark_0_33353a",0.000,2.307,-1.312,5.166,1.734,2.196}},
["cab_valor"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_wood_0_8e4e26",-1.220,2.510,0.109,1.383,1.297,0.536},{"W_metal_0_d8dadd",-1.220,2.247,0.184,1.306,0.705,0.329},{"W_leather_0_35332f",-1.220,2.488,0.085,0.220,0.239,0.219},{"W_glove_1_b98852",-1.220,2.682,0.182,1.851,0.423,0.601},{"W_gloss_0_3a3e45",-1.220,2.528,0.185,0.132,0.123,0.047},{"W_dark_0_26282b",-1.219,2.259,0.189,1.102,0.534,0.224},{"R_glove_1_8a6238",-0.371,2.735,0.453,0.236,0.194,0.168},{"R_fabric_1_d8d2c4",-0.399,2.368,1.100,0.360,0.866,1.305},{"L_glove_1_8a6238",-2.069,2.735,0.453,0.236,0.194,0.168},{"L_fabric_1_d8d2c4",-2.037,2.368,1.101,0.366,0.866,1.307},{"C_soft_1_a1998c",0.000,2.666,2.153,5.025,3.699,4.813},{"C_script_0_d8dadd",1.213,2.721,-0.339,0.439,0.097,0.037},{"C_paint_1_808890",0.001,3.450,1.193,6.510,0.450,0.433},{"C_mirror_1_96aabc",-0.001,3.583,2.471,6.318,0.686,4.096},{"C_metal_1_d8dadd",-1.285,1.289,-1.782,1.270,0.515,0.503},{"C_metal_0_bdc0c5",0.000,2.259,0.755,4.892,1.555,4.210},{"C_light_1_fff1d8",0.000,4.084,1.198,0.570,0.049,0.146},{"C_leather_1_a7684c",0.000,2.737,1.923,3.884,2.535,2.488},{"C_leather_0_968064",0.000,1.996,1.404,5.091,2.529,6.110},{"C_gloss_0_2e3136",0.000,2.230,0.679,4.569,0.026,0.420},{"C_fabric_1_753e33",0.000,2.323,0.954,4.787,3.013,7.010},{"C_dark_1_2d2f33",-0.001,2.656,0.353,6.378,2.894,5.628},{"C_dark_0_33353a",0.000,2.334,-0.010,4.657,1.600,2.299}},
["cab_kanzo"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_9da3ab",-1.280,2.506,-1.589,1.266,0.634,0.336},{"W_leather_0_474a50",-1.280,2.761,-1.688,1.384,1.234,0.612},{"W_glove_1_34373c",-1.280,2.904,-1.627,1.812,0.448,0.628},{"W_gloss_0_303338",-1.280,2.745,-1.649,0.659,0.164,0.129},{"W_fabric_0_c8362e",-1.280,3.324,-1.938,0.138,0.113,0.118},{"W_dark_0_565a60",-1.280,2.751,-1.653,0.633,0.122,0.068},{"R_glove_1_b23a34",-0.449,2.980,-1.346,0.236,0.194,0.168},{"R_fabric_1_6b7078",-0.457,2.609,-0.700,0.360,0.872,1.304},{"L_glove_1_b23a34",-2.111,2.980,-1.346,0.236,0.194,0.168},{"L_fabric_1_6b7078",-2.097,2.609,-0.699,0.363,0.872,1.304},{"C_soft_1_84878a",0.000,2.715,-0.086,5.476,4.062,5.715},{"C_script_0_c3c7cc",1.313,2.881,-2.127,0.651,0.096,0.049},{"C_screen_0_101418",0.000,3.248,-2.095,0.859,0.358,0.152},{"C_paint_1_808890",0.040,3.292,-1.777,6.872,0.446,0.497},{"C_mirror_1_93a7b9",0.038,3.808,0.481,6.743,1.369,4.501},{"C_metal_1_c3c7cc",-0.276,2.404,-0.393,3.408,3.009,6.856},{"C_metal_0_a7acb3",0.000,2.412,-1.033,5.253,2.127,4.210},{"C_light_1_fff1d8",0.000,4.429,-0.590,0.570,0.049,0.146},{"C_leather_1_474a50",1.691,4.408,-0.038,0.155,0.298,0.679},{"C_leather_0_66686f",0.000,2.010,-0.391,5.488,2.822,6.126},{"C_gloss_0_2f3237",0.000,2.406,-1.525,4.939,0.229,1.253},{"C_fabric_1_685255",0.000,2.512,-0.541,5.167,3.656,7.594},{"C_dark_1_2d2f33",0.038,2.858,-0.496,6.802,3.148,7.504},{"C_dark_0_333539",0.000,2.430,-1.945,5.006,2.058,2.594}},
["cab_braunhof"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_50545a",-1.240,2.304,-1.338,1.186,0.620,0.204},{"W_leather_0_3a3d42",-1.240,2.510,-1.401,0.300,0.303,0.221},{"W_glove_1_c03a30",-1.240,2.691,-1.287,1.734,0.431,0.614},{"W_gloss_0_3a3e45",-1.240,2.534,-1.298,0.141,0.137,0.034},{"W_fabric_0_4f5152",-1.240,2.551,-1.384,1.304,1.222,0.392},{"W_dark_0_26282b",-1.239,2.311,-1.323,0.996,0.474,0.126},{"R_glove_1_e8e8e8",-0.447,2.696,-1.003,0.236,0.194,0.171},{"R_fabric_1_3a5a96",-0.417,2.311,-0.364,0.366,0.896,1.295},{"L_glove_1_e8e8e8",-2.033,2.696,-1.003,0.236,0.194,0.171},{"L_fabric_1_3a5a96",-2.059,2.311,-0.365,0.360,0.896,1.293},{"C_soft_1_83878e",0.000,2.559,0.227,5.028,3.783,5.696},{"C_script_0_c2c6cc",1.207,2.639,-1.824,0.582,0.096,0.048},{"C_paint_1_808890",0.001,2.995,-1.277,6.136,0.350,0.385},{"C_mirror_1_93a7b9",-0.003,3.419,0.917,6.003,1.089,4.235},{"C_metal_1_c2c6cc",-1.305,1.141,-3.266,1.270,0.515,0.503},{"C_metal_0_c4c7cd",0.000,2.127,-1.327,4.656,1.588,1.227},{"C_leather_0_888d94",0.000,1.869,-0.080,5.022,2.403,6.110},{"C_gloss_1_e4e7ea",0.000,2.403,0.258,4.710,3.559,4.729},{"C_gloss_0_a6a8af",0.000,1.730,0.024,4.598,2.153,3.703},{"C_fabric_1_7a7e8b",0.000,2.285,-0.530,4.820,3.234,7.010},{"C_fabric_0_5f636b",0.000,2.817,-0.888,5.119,0.287,4.525},{"C_dark_1_2f3236",-0.003,2.648,-1.250,6.062,2.761,5.390},{"C_dark_0_35383c",0.000,2.148,-1.967,4.648,1.526,1.943},{"C_carbon_1_4a4d54",0.000,2.214,0.439,3.924,2.139,2.488},{"C_carbon_0_6a6f77",0.000,2.559,-0.730,4.867,0.647,4.210}},
["cab_aervelto"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d5dadf",-1.299,2.805,-1.388,0.138,0.136,0.067},{"W_leather_0_66727f",-1.300,2.735,-1.429,1.428,0.845,0.375},{"W_glove_1_d8dbde",-1.300,2.961,-1.382,1.875,0.439,0.617},{"W_gloss_0_464f58",-1.300,2.797,-1.444,1.311,0.167,0.170},{"W_dark_0_565a60",-1.300,2.803,-1.424,0.733,0.124,0.061},{"R_glove_1_a9b0b6",-0.439,3.011,-1.102,0.236,0.194,0.168},{"R_fabric_1_4e5a66",-0.481,2.646,-0.454,0.360,0.862,1.306},{"L_glove_1_a9b0b6",-2.161,3.011,-1.102,0.236,0.194,0.168},{"L_fabric_1_4e5a66",-2.117,2.646,-0.452,0.369,0.862,1.309},{"C_soft_1_b1b8be",0.000,2.790,-0.042,5.536,4.019,6.084},{"C_script_0_d5dadf",1.332,2.953,-1.892,0.709,0.095,0.056},{"C_screen_0_101418",0.180,3.326,-1.862,1.490,0.457,0.298},{"C_paint_1_808890",0.003,3.056,-2.640,7.371,0.372,0.442},{"C_mirror_1_93a7b9",-0.004,3.628,0.170,7.221,1.402,5.581},{"C_metal_1_d5dadf",-0.276,2.479,-0.165,3.448,2.966,6.856},{"C_metal_0_d5dadf",0.000,2.459,-0.805,5.321,2.027,4.211},{"C_light_1_fff1d8",0.000,4.470,-0.362,0.570,0.049,0.146},{"C_light_0_58d8ff",0.000,2.724,-0.805,5.319,0.315,4.211},{"C_leather_1_a5afb9",0.000,3.035,1.302,4.044,2.643,4.364},{"C_leather_0_bec4ca",0.000,1.993,-0.458,5.625,2.596,6.715},{"C_gloss_0_2e3136",0.000,2.299,-0.880,4.983,0.026,0.420},{"C_fabric_1_77828d",0.000,2.410,-0.605,5.370,3.259,7.010},{"C_fabric_0_a9b6c0",0.000,2.579,-0.805,5.316,1.015,4.210},{"C_dark_1_2d2f33",-0.004,2.943,-0.268,7.281,3.125,7.504},{"C_dark_0_303236",0.000,2.537,-2.011,5.060,2.079,3.183},{"C_crystal_0_dcebf5",-0.100,2.294,-1.325,0.210,0.191,0.214}},
["cab_serafina"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d9c08a",-1.099,2.518,-2.091,0.138,0.138,0.061},{"W_leather_0_3f7a5c",-1.100,2.490,-2.177,0.320,0.282,0.232},{"W_glove_1_3a3d41",-1.100,2.673,-2.077,1.734,0.438,0.623},{"W_gloss_0_303338",-1.100,2.513,-2.123,0.619,0.169,0.115},{"W_fabric_0_515456",-1.100,2.545,-2.167,1.308,1.191,0.447},{"W_dark_0_565a60",-1.100,2.518,-2.128,0.593,0.125,0.055},{"W_carbon_0_6a6f76",-1.100,2.317,-2.108,1.188,0.650,0.256},{"R_glove_1_3f7a5c",-0.307,2.699,-1.792,0.236,0.194,0.166},{"R_fabric_1_d8d4ca",-0.276,2.343,-1.138,0.366,0.847,1.314},{"L_glove_1_3f7a5c",-1.893,2.699,-1.792,0.236,0.194,0.166},{"L_fabric_1_d8d4ca",-1.920,2.343,-1.139,0.360,0.847,1.313},{"C_soft_1_52565a",0.000,2.668,0.476,5.408,3.696,3.641},{"C_script_0_d9c08a",1.296,2.661,-2.603,0.535,0.079,0.041},{"C_screen_0_101418",0.000,2.448,-2.476,0.757,0.673,0.288},{"C_paint_1_808890",0.000,3.186,-1.184,7.599,0.391,0.459},{"C_mirror_1_96aabc",-0.001,3.471,0.191,7.418,0.850,4.130},{"C_metal_1_d9c08a",-1.165,1.292,-4.045,1.270,0.515,0.503},{"C_metal_0_d9c08b",0.000,2.269,-1.508,5.539,1.569,4.211},{"C_light_1_fff1d8",0.000,3.971,-1.116,0.570,0.049,0.146},{"C_light_0_5fe0a0",0.000,2.492,-1.509,5.433,0.084,4.211},{"C_leather_1_7d9c81",0.000,2.477,-0.340,3.644,2.014,2.488},{"C_leather_0_708373",0.000,2.101,-0.859,5.681,2.733,6.110},{"C_gloss_0_2e3136",0.000,2.180,-1.584,5.351,0.026,0.420},{"C_fabric_1_5c6064",0.000,2.601,-1.309,5.591,3.562,7.010},{"C_fabric_0_4c5054",0.000,2.914,-1.714,5.892,0.421,4.620},{"C_dark_1_2f3236",-0.001,2.729,-2.029,7.478,2.618,5.390},{"C_dark_0_303236",0.000,2.265,-2.468,4.956,1.456,2.688},{"C_carbon_1_2c2e32",0.000,2.279,-0.340,3.644,2.139,2.488},{"C_carbon_0_696e75",0.000,2.545,-1.509,5.542,1.003,4.210}},
["cab_maywald"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_dcdde0",-1.420,3.713,-2.111,1.344,0.697,0.406},{"W_leather_0_5a3a2a",-1.420,3.978,-2.231,1.460,1.310,0.723},{"W_glove_1_6a4a34",-1.420,4.144,-2.191,1.891,0.449,0.626},{"W_gloss_0_303338",-1.420,3.981,-2.202,0.739,0.161,0.134},{"W_dark_0_565a60",-1.420,3.989,-2.206,0.713,0.120,0.073},{"R_glove_1_4e3425",-0.552,4.240,-1.915,0.236,0.194,0.170},{"R_fabric_1_2e3036",-0.599,3.864,-1.273,0.360,0.882,1.298},{"L_glove_1_4e3425",-2.288,4.240,-1.915,0.236,0.194,0.170},{"L_fabric_1_2e3036",-2.240,3.864,-1.272,0.371,0.882,1.301},{"C_wood_0_6a4230",0.000,3.767,-1.585,5.427,0.837,4.210},{"C_star_1_dce8ff",-0.007,6.017,0.550,3.628,0.388,3.107},{"C_soft_1_a0958a",0.000,3.846,-0.806,5.607,4.759,6.052},{"C_script_0_dcdde0",1.362,4.030,-2.679,0.406,0.068,0.032},{"C_screen_0_101418",0.120,4.438,-2.642,1.440,0.418,0.285},{"C_paint_1_808890",-0.010,4.214,-2.326,7.299,0.949,0.443},{"C_mirror_1_93a7b9",-0.011,4.900,-0.061,7.172,2.211,4.482},{"C_metal_1_dcdde0",-0.276,3.413,-0.945,3.688,3.462,6.856},{"C_metal_0_dcdde0",0.000,3.287,-1.585,5.431,2.312,4.210},{"C_light_1_fff1d8",0.000,5.782,-1.242,0.570,0.049,0.146},{"C_light_0_ffcf90",0.000,3.848,-1.585,5.430,0.112,4.210},{"C_leather_1_a08a77",0.000,4.389,0.522,4.284,2.986,4.364},{"C_leather_0_c0b29e",0.000,2.955,-1.089,5.650,3.148,6.419},{"C_gloss_0_2f3237",0.000,3.517,-2.076,5.125,0.307,1.253},{"C_fabric_1_6a5749",0.000,3.542,-1.385,5.343,4.150,7.010},{"C_dark_1_2d2f33",-0.011,3.927,-1.048,7.231,3.721,7.504},{"C_dark_0_36393d",0.000,3.427,-2.618,5.220,2.485,2.937}},
["cab_hai"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc3",-1.340,3.027,-1.092,1.284,0.640,0.311},{"W_leather_0_3e4147",-1.340,3.244,-1.187,0.400,0.313,0.253},{"W_glove_1_2f3135",-1.340,3.436,-1.104,1.832,0.444,0.626},{"W_gloss_0_303338",-1.340,3.270,-1.135,0.699,0.166,0.123},{"W_fabric_0_434146",-1.340,3.299,-1.179,1.404,1.260,0.553},{"W_dark_0_565a60",-1.340,3.276,-1.140,0.673,0.123,0.062},{"R_glove_1_9e2f2a",-0.500,3.490,-0.821,0.236,0.194,0.168},{"R_fabric_1_3a3d43",-0.518,3.124,-0.173,0.360,0.865,1.306},{"L_glove_1_9e2f2a",-2.180,3.490,-0.821,0.236,0.194,0.168},{"L_fabric_1_3a3d43",-2.157,3.124,-0.172,0.365,0.865,1.307},{"C_soft_1_7f8186",0.000,3.015,0.308,5.663,4.516,5.954},{"C_script_0_c9ccd1",1.375,3.438,-1.614,0.485,0.068,0.035},{"C_screen_0_101418",0.020,3.825,-1.577,1.292,0.398,0.258},{"C_paint_1_808890",-0.001,3.825,-1.190,7.141,0.518,0.398},{"C_mirror_1_93a7b9",-0.004,4.231,1.060,7.010,1.220,4.371},{"C_metal_1_c9ccd1",-0.276,2.703,0.120,3.528,3.462,6.856},{"C_metal_0_c9ccd1",0.000,2.577,-0.542,5.479,2.312,4.165},{"C_light_1_fff1d8",0.000,4.833,-0.127,0.570,0.049,0.146},{"C_light_0_ff4a3c",0.000,3.267,-0.542,5.477,0.089,4.165},{"C_leather_1_6b3637",0.000,3.505,1.587,4.124,2.638,4.364},{"C_leather_0_743636",0.000,2.293,0.074,5.709,3.243,6.222},{"C_gloss_0_2f3237",0.000,2.867,-1.011,5.187,0.423,1.253},{"C_fabric_1_494b4f",0.000,2.703,-0.320,5.405,3.893,7.010},{"C_dark_1_2c2f33",-0.003,3.112,0.017,7.069,3.510,7.504},{"C_dark_0_323438",0.000,2.760,-1.455,5.274,2.573,2.741},{"C_carbon_0_5a5f66",0.000,3.115,-0.542,5.475,0.957,4.165}},
["cab_sonder"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8dade",-1.400,2.802,-2.107,1.346,0.674,0.366},{"W_leather_0_5e4434",-1.400,3.073,-2.219,1.447,1.293,0.657},{"W_glove_1_7a5a40",-1.400,3.227,-2.161,1.891,0.440,0.617},{"W_gloss_0_303338",-1.400,3.061,-2.182,0.679,0.163,0.131},{"W_dark_0_565a60",-1.400,3.068,-2.187,0.653,0.121,0.070},{"R_glove_1_5c4330",-0.532,3.309,-1.887,0.236,0.194,0.170},{"R_fabric_1_34363c",-0.579,2.935,-1.244,0.360,0.878,1.300},{"L_glove_1_5c4330",-2.268,3.309,-1.887,0.236,0.194,0.170},{"L_fabric_1_34363c",-2.219,2.935,-1.243,0.372,0.878,1.302},{"C_wood_0_5a3a2a",0.000,2.925,-1.566,5.762,1.079,4.210},{"C_star_1_dce8ff",-0.005,4.987,0.839,3.572,0.326,2.576},{"C_soft_1_a38f7d",0.000,2.976,-0.367,5.879,4.366,5.211},{"C_script_0_d8dade",1.454,3.279,-2.660,0.372,0.068,0.028},{"C_screen_0_101418",0.120,3.696,-2.623,1.390,0.378,0.272},{"C_paint_1_808890",0.004,3.783,-1.697,7.353,0.473,0.416},{"C_mirror_1_92a6b8",0.002,4.268,0.097,7.219,1.334,4.204},{"C_metal_1_d8dade",-0.276,2.616,-0.926,3.648,3.216,6.856},{"C_metal_0_d8dade",0.000,2.491,-1.566,5.766,2.065,4.210},{"C_light_1_fff1d8",0.000,4.525,-1.223,0.570,0.049,0.146},{"C_light_0_ffc078",0.000,3.085,-1.566,5.764,0.093,4.210},{"C_leather_1_a87853",0.000,3.428,0.541,4.244,2.904,4.364},{"C_leather_0_bf9167",0.000,2.237,-0.916,5.963,3.059,6.110},{"C_gloss_0_2f3237",0.000,2.659,-2.058,5.407,0.460,1.253},{"C_fabric_1_695142",0.000,2.736,-1.366,5.662,3.886,7.010},{"C_dark_1_2c2f33",0.003,3.066,-1.029,7.278,3.346,7.504},{"C_dark_0_35373b",0.000,2.709,-2.185,5.531,2.398,2.108}},
["cab_kaban"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c9cbce",-1.419,3.205,-1.584,0.167,0.160,0.086},{"W_leather_0_45474c",-1.420,3.188,-1.650,1.495,1.376,0.665},{"W_glove_1_2f3135",-1.420,3.364,-1.599,1.930,0.441,0.619},{"W_gloss_0_3e4147",-1.420,2.911,-1.542,1.390,0.727,0.362},{"R_glove_1_222427",-0.533,3.438,-1.322,0.236,0.194,0.170},{"R_fabric_1_1f2126",-0.593,3.064,-0.680,0.375,0.877,1.299},{"L_glove_1_222427",-2.307,3.438,-1.322,0.236,0.194,0.170},{"L_fabric_1_1f2126",-2.243,3.064,-0.678,0.380,0.877,1.302},{"C_wood_0_7a4628",0.000,3.142,-1.004,5.776,1.128,4.210},{"C_soft_1_77797d",0.000,2.983,-0.022,6.079,4.421,5.647},{"C_script_0_c9cbce",1.458,3.352,-2.097,0.444,0.097,0.036},{"C_paint_1_808890",-0.001,3.665,-1.627,7.309,0.422,0.416},{"C_mirror_1_92a6b8",-0.004,4.197,0.591,7.179,1.381,4.339},{"C_metal_1_c9cbce",-0.276,2.671,-0.364,3.688,3.367,6.856},{"C_metal_0_c9cbce",0.000,2.575,-1.004,5.779,2.274,4.210},{"C_light_1_fff1d8",0.000,4.847,-0.711,0.570,0.049,0.146},{"C_leather_1_4a4c52",0.000,3.540,1.103,4.284,2.867,4.364},{"C_leather_0_494b51",0.000,2.227,-0.354,6.092,3.080,6.110},{"C_gloss_0_2e3136",0.000,2.661,-1.335,5.539,0.152,0.931},{"C_fabric_1_4a4b4f",0.000,2.754,-0.804,5.800,3.962,7.010},{"C_dark_1_2c2f33",-0.003,3.111,-0.467,7.238,3.477,7.504},{"C_dark_0_36383c",0.000,2.571,-1.869,5.568,2.163,2.500}},
["cab_suprema"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c2c6cc",-1.239,2.616,-0.612,0.138,0.135,0.071},{"W_leather_0_3f4248",-1.240,2.635,-0.687,1.392,1.235,0.570},{"W_glove_1_34363b",-1.240,2.769,-0.618,1.812,0.448,0.632},{"W_gloss_0_303338",-1.240,2.606,-0.643,0.659,0.166,0.125},{"W_fabric_0_e8c21e",-1.240,3.194,-0.912,0.139,0.122,0.126},{"W_dark_0_565a60",-1.240,2.612,-0.648,0.633,0.123,0.064},{"W_carbon_0_666b72",-1.240,2.356,-0.598,1.266,0.575,0.307},{"R_glove_1_e8c21e",-0.409,2.830,-0.333,0.236,0.194,0.168},{"R_fabric_1_3a3d44",-0.418,2.462,0.315,0.360,0.867,1.306},{"L_glove_1_e8c21e",-2.071,2.830,-0.333,0.236,0.194,0.168},{"L_fabric_1_3a3d44",-2.057,2.462,0.316,0.363,0.867,1.306},{"C_soft_1_73767c",0.000,2.656,1.005,5.226,3.905,5.543},{"C_script_0_c2c6cc",1.275,2.855,-1.122,0.627,0.096,0.049},{"C_screen_0_101418",0.000,3.222,-1.090,1.018,0.358,0.171},{"C_paint_1_808890",-0.005,3.285,-0.222,6.737,0.424,0.407},{"C_mirror_1_98acbe",-0.008,3.547,1.688,6.604,0.837,4.098},{"C_metal_1_c2c6cc",-0.276,2.345,0.612,3.328,2.851,6.856},{"C_metal_0_c2c6cc",0.000,2.409,-0.028,5.116,2.081,4.211},{"C_light_1_fff1d8",0.000,4.106,0.415,0.570,0.049,0.146},{"C_light_0_ffd23c",0.000,2.674,-0.028,5.114,0.109,4.211},{"C_leather_1_4c5057",0.000,2.831,2.079,3.924,2.619,4.364},{"C_leather_0_55585d",0.000,2.025,0.622,5.311,2.814,6.110},{"C_gloss_0_2f3237",0.000,2.293,-0.520,4.742,0.404,1.253},{"C_fabric_1_45474c",0.000,2.208,0.172,5.011,3.008,7.010},{"C_dark_1_2c2f33",-0.007,2.697,0.509,6.663,2.889,7.504},{"C_dark_0_34373b",0.000,2.427,-0.826,4.875,2.012,2.367},{"C_carbon_0_656a71",0.000,2.537,-0.028,5.111,0.930,4.210}},
}
 end)())do if shelf:FindFirstChild(name)then n+=1 end end until n>=16 or os.clock()-t>45 end
for name,list in pairs((function() return{
["cab_regent"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d4d6da",-1.360,3.007,-1.392,1.361,0.720,0.362},{"W_leather_0_6a452f",-1.360,3.283,-1.507,1.461,1.344,0.649},{"W_glove_1_8b5e3c",-1.360,3.456,-1.452,1.910,0.437,0.614},{"W_gloss_0_303338",-1.360,3.286,-1.474,0.689,0.164,0.133},{"W_dark_0_565a60",-1.360,3.293,-1.481,0.663,0.122,0.068},{"R_glove_1_6a452b",-0.482,3.531,-1.178,0.236,0.194,0.170},{"R_fabric_1_39424f",-0.537,3.157,-0.535,0.366,0.877,1.300},{"L_glove_1_6a452b",-2.238,3.531,-1.178,0.236,0.194,0.170},{"L_fabric_1_39424f",-2.180,3.157,-0.533,0.375,0.877,1.303},{"C_wood_0_7b4422",0.000,3.113,-0.908,5.397,1.005,4.116},{"C_star_1_dce8ff",-0.002,4.963,1.246,3.782,0.291,3.162},{"C_soft_1_a99b8e",0.000,3.042,0.086,5.598,4.492,5.717},{"C_script_0_d4d6da",1.351,3.468,-1.955,0.518,0.096,0.042},{"C_screen_0_101418",0.000,3.865,-1.923,1.098,0.358,0.180},{"C_paint_1_808890",-0.002,3.728,-1.223,7.321,0.596,0.449},{"C_mirror_1_94a8ba",-0.004,4.178,0.804,7.194,1.385,4.200},{"C_metal_1_d4d6da",-0.276,2.730,-0.221,3.568,3.439,6.856},{"C_metal_0_d4d6da",0.000,2.777,-0.908,5.401,2.632,4.116},{"C_light_1_fff1d8",0.000,4.846,-0.518,0.570,0.049,0.146},{"C_light_0_ffd9a0",0.000,3.212,-0.908,5.400,0.259,4.116},{"C_leather_1_b6987d",0.000,3.518,1.246,4.164,2.635,4.364},{"C_leather_0_c6b5a1",0.000,2.313,-0.211,5.620,3.206,6.110},{"C_gloss_0_2f3237",0.000,2.875,-1.352,5.100,0.465,1.253},{"C_fabric_1_685545",0.000,2.616,-0.661,5.320,3.642,7.010},{"C_dark_1_2d2f33",-0.004,3.134,-0.324,7.253,3.477,7.504},{"C_dark_0_37393d",0.000,2.794,-1.688,5.178,2.563,2.524}},
["cab_sovereign"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8dade",-1.400,3.513,-1.550,1.405,0.247,0.176},{"W_leather_0_2f4364",-1.400,3.552,-1.567,1.492,1.362,0.680},{"W_glove_1_d9cdb8",-1.400,3.728,-1.515,1.949,0.431,0.609},{"W_gloss_0_3a3e45",-1.400,3.574,-1.492,0.117,0.106,0.049},{"R_glove_1_bbaa8e",-0.504,3.809,-1.245,0.235,0.194,0.171},{"R_fabric_1_2c3036",-0.569,3.434,-0.604,0.383,0.880,1.297},{"L_glove_1_bbaa8e",-2.296,3.809,-1.245,0.235,0.194,0.171},{"L_fabric_1_2c3036",-2.227,3.434,-0.602,0.389,0.880,1.301},{"C_wood_0_4a3a33",0.000,3.394,-0.921,5.754,1.028,4.210},{"C_star_1_dce8ff",-0.006,5.291,1.199,3.841,0.243,3.136},{"C_soft_1_9aa0a9",0.000,3.299,0.122,5.865,4.516,5.523},{"C_script_0_d8dade",1.450,3.730,-2.015,0.685,0.068,0.042},{"C_paint_1_808890",-0.009,4.146,-0.948,6.581,0.721,0.366},{"C_mirror_1_92a6b8",-0.016,4.478,0.742,6.417,1.277,4.203},{"C_metal_1_d8dade",-0.276,2.987,-0.281,3.648,3.462,6.856},{"C_metal_0_d8dade",0.000,2.868,-0.921,5.758,2.324,4.210},{"C_light_1_fff1d8",0.000,5.081,-0.578,0.570,0.049,0.146},{"C_light_0_e9f1ff",0.000,3.536,-0.921,5.756,0.095,4.210},{"C_leather_1_929caa",0.000,3.833,1.186,4.244,2.726,4.364},{"C_leather_0_bfc0c2",0.000,2.570,-0.271,5.998,3.229,6.110},{"C_gloss_0_2f3237",0.000,3.120,-1.413,5.474,0.441,1.253},{"C_fabric_1_495468",0.000,2.935,-0.721,5.697,3.788,7.010},{"C_dark_1_2c2e32",-0.016,3.364,-0.385,6.477,3.446,7.504},{"C_dark_0_36383c",0.000,2.947,-1.683,5.524,2.378,2.393}},
["cab_spectra"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8b878",-1.360,2.090,-2.805,1.346,0.660,0.332},{"W_leather_0_6e4a57",-1.360,2.365,-2.909,1.446,1.288,0.601},{"W_glove_1_4a3a42",-1.360,2.512,-2.840,1.891,0.439,0.616},{"W_gloss_0_303338",-1.360,2.342,-2.868,0.719,0.165,0.127},{"W_dark_0_565a60",-1.360,2.349,-2.872,0.693,0.122,0.066},{"R_glove_1_33272e",-0.492,2.580,-2.564,0.236,0.194,0.169},{"R_fabric_1_7a6a58",-0.540,2.208,-1.920,0.361,0.873,1.301},{"L_glove_1_33272e",-2.228,2.580,-2.564,0.236,0.194,0.169},{"L_fabric_1_7a6a58",-2.179,2.208,-1.918,0.372,0.873,1.304},{"C_wood_0_8a6a4a",0.000,2.227,-2.252,5.503,1.040,4.210},{"C_star_1_dce8ff",-0.002,4.013,-0.074,3.188,0.153,3.022},{"C_soft_1_afa09c",0.000,2.580,-1.226,5.604,3.528,5.558},{"C_script_0_d8b878",1.383,2.591,-3.346,0.615,0.096,0.046},{"C_screen_0_101418",0.100,2.998,-3.309,1.440,0.398,0.282},{"C_paint_1_808890",-0.010,3.105,-2.605,6.954,0.348,0.403},{"C_mirror_1_97abbd",-0.012,3.395,-0.519,6.820,0.816,4.064},{"C_metal_1_d8b878",-0.276,2.269,-1.612,3.568,2.475,6.856},{"C_metal_0_d8b878",0.000,2.143,-2.251,5.507,1.324,4.212},{"C_light_1_fff1d8",0.000,3.925,-1.759,0.570,0.049,0.146},{"C_light_0_ffc98a",0.000,2.416,-2.251,5.506,0.096,4.211},{"C_leather_1_aa918b",0.000,2.610,-0.145,4.164,2.705,4.364},{"C_leather_0_c3b1a3",0.000,2.059,-1.602,5.703,2.657,6.110},{"C_gloss_0_2f3237",0.000,2.116,-2.743,5.135,0.229,1.253},{"C_fabric_1_69545f",0.000,2.278,-2.052,5.403,2.924,7.010},{"C_dark_1_2c2e32",-0.012,2.484,-1.715,6.880,2.991,7.504},{"C_dark_0_313337",0.000,2.376,-3.021,5.225,1.686,2.308},{"C_crystal_0_dcebf5",-0.100,1.917,-2.775,0.210,0.186,0.214}},
["cab_vantor"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c9ccd1",-1.419,4.009,-1.593,0.138,0.131,0.081},{"W_leather_0_4a4e55",-1.420,3.991,-1.653,1.460,1.310,0.723},{"W_glove_1_3e3a38",-1.420,4.157,-1.614,1.891,0.449,0.626},{"W_gloss_0_3b3f44",-1.420,3.727,-1.533,1.344,0.698,0.406},{"W_dark_0_565a60",-1.420,4.002,-1.628,0.713,0.120,0.073},{"R_glove_1_2c2a29",-0.552,4.254,-1.337,0.236,0.194,0.170},{"R_fabric_1_8b8f78",-0.599,3.877,-0.696,0.360,0.882,1.298},{"L_glove_1_2c2a29",-2.288,4.254,-1.337,0.236,0.194,0.170},{"L_fabric_1_8b8f78",-2.240,3.877,-0.694,0.371,0.882,1.301},{"C_soft_1_888a8f",0.000,3.824,-0.208,6.104,4.687,6.010},{"C_script_0_c9ccd1",1.452,3.960,-2.100,0.542,0.096,0.042},{"C_screen_0_101418",0.000,4.347,-2.069,1.148,0.398,0.191},{"C_paint_1_808890",-0.014,4.641,-1.149,7.540,0.494,0.403},{"C_mirror_1_92a6b8",-0.016,5.171,0.677,7.404,1.443,4.161},{"C_metal_1_c9ccd1",-0.276,3.427,-0.367,3.688,3.462,6.856},{"C_metal_0_b5b9bf",0.000,3.370,-1.007,5.768,2.449,4.210},{"C_light_1_fff1d8",0.000,5.818,-0.614,0.570,0.049,0.146},{"C_light_0_cfe6ff",0.000,3.805,-1.007,5.757,0.056,4.210},{"C_leather_1_88735d",0.025,4.407,1.099,4.334,2.996,4.364},{"C_leather_0_a18260",0.000,3.010,-0.559,6.118,3.229,6.513},{"C_gloss_0_2f3237",0.000,3.485,-1.499,5.551,0.229,1.253},{"C_fabric_1_54575c",0.000,3.585,-0.807,5.785,4.210,7.010},{"C_dark_1_2d2f33",-0.016,3.951,-0.471,7.463,3.740,7.504},{"C_dark_0_313337",0.000,3.388,-2.113,5.553,2.380,2.981}},
["cab_gelande"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc3",-1.400,3.884,-1.569,1.314,0.652,0.373},{"W_leather_0_3e4147",-1.400,4.150,-1.682,1.434,1.254,0.671},{"W_glove_1_2f3135",-1.400,4.293,-1.628,1.861,0.450,0.629},{"W_gloss_0_303338",-1.400,4.131,-1.642,0.699,0.162,0.132},{"W_dark_0_565a60",-1.400,4.138,-1.646,0.673,0.120,0.072},{"R_glove_1_222427",-0.546,4.382,-1.349,0.236,0.194,0.169},{"R_fabric_1_a08a5e",-0.579,4.007,-0.706,0.360,0.879,1.300},{"L_glove_1_222427",-2.254,4.382,-1.349,0.236,0.194,0.169},{"L_fabric_1_a08a5e",-2.218,4.007,-0.705,0.367,0.879,1.302},{"C_soft_1_86898d",0.000,4.090,0.085,5.744,4.946,5.390},{"C_script_0_c9ccd1",1.387,4.379,-2.118,0.605,0.096,0.047},{"C_screen_0_101418",0.020,4.767,-2.082,1.292,0.398,0.258},{"C_paint_1_808890",-0.001,4.618,-1.747,7.399,0.518,0.441},{"C_mirror_1_92a6b8",-0.004,5.377,0.312,7.274,1.926,4.856},{"C_metal_1_c9ccd1",-0.276,3.563,-0.385,3.648,3.462,6.856},{"C_metal_0_c9ccd1",0.000,3.438,-1.305,5.532,2.312,3.650},{"C_light_1_fff1d8",0.000,6.008,-1.382,0.570,0.049,0.146},{"C_light_0_ff6a4a",0.000,4.149,-1.305,5.530,0.208,3.650},{"C_leather_1_704441",0.113,4.743,1.010,4.469,3.394,4.507},{"C_leather_0_8a453d",0.000,3.110,-0.375,5.753,3.158,6.110},{"C_gloss_0_2f3237",0.000,3.780,-1.516,5.232,0.479,1.253},{"C_fabric_1_4a4c50",0.000,3.668,-0.825,5.457,4.103,7.010},{"C_dark_1_2d2f33",-0.004,4.114,-0.488,7.333,3.794,7.504},{"C_dark_0_323439",0.000,3.661,-1.577,5.308,2.654,1.974},{"C_carbon_0_5e636a",0.000,4.011,-1.305,5.528,1.032,3.650}},
["cab_torvane"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc4",-1.399,3.736,-1.975,0.138,0.133,0.077},{"W_leather_0_43464d",-1.400,3.695,-2.057,0.360,0.324,0.269},{"W_glove_1_2e3034",-1.400,3.884,-1.991,1.832,0.453,0.634},{"W_gloss_0_34373c",-1.400,3.491,-1.946,1.285,0.637,0.353},{"W_fabric_0_4f5153",-1.400,3.750,-2.052,1.412,1.234,0.643},{"W_dark_0_565a60",-1.400,3.730,-2.011,0.633,0.121,0.070},{"R_glove_1_e0ac1e",-0.560,3.966,-1.709,0.236,0.194,0.169},{"R_fabric_1_4a4e56",-0.578,3.593,-1.064,0.360,0.875,1.302},{"L_glove_1_e0ac1e",-2.240,3.966,-1.709,0.236,0.194,0.169},{"L_fabric_1_4a4e56",-2.218,3.593,-1.063,0.365,0.875,1.303},{"C_suede_0_4a4d54",-1.400,4.141,-2.651,1.480,0.423,0.928},{"C_soft_1_4b4f56",0.000,3.467,0.594,5.846,4.516,3.641},{"C_script_0_b9bdc4",1.414,3.762,-2.484,0.618,0.096,0.048},{"C_screen_0_101418",0.000,4.129,-2.452,1.098,0.378,0.183},{"C_paint_1_808890",0.003,4.222,-1.909,7.483,0.422,0.431},{"C_mirror_1_93a7b9",0.000,4.635,0.250,7.354,1.137,4.248},{"C_metal_1_b9bdc4",-0.276,3.155,-0.750,3.648,3.462,6.856},{"C_metal_0_b9bdc4",0.000,3.120,-1.390,5.618,2.493,4.210},{"C_light_1_fff1d8",0.000,5.330,-0.997,0.570,0.049,0.146},{"C_light_0_ffc21e",0.000,3.583,-1.390,5.617,0.105,4.210},{"C_leather_1_4e5259",0.000,3.941,0.716,4.244,2.606,4.364},{"C_leather_0_656259",0.000,2.677,-1.021,5.891,3.107,6.671},{"C_gloss_0_2f3237",0.000,3.283,-1.882,5.368,0.238,1.253},{"C_fabric_1_53575d",0.000,3.332,-1.190,5.719,4.246,7.010},{"C_dark_1_2d2f33",0.001,3.595,-0.854,7.413,3.571,7.504},{"C_dark_0_333539",0.000,3.138,-2.575,5.414,2.424,3.139},{"C_carbon_0_666b73",0.000,3.535,-1.390,5.614,0.765,4.210}},
["cab_zuffen"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b5bac1",-1.240,2.397,-1.585,1.246,0.678,0.298},{"W_leather_0_46423f",-1.240,2.657,-1.658,1.364,1.294,0.518},{"W_glove_1_7a5a40",-1.240,2.824,-1.587,1.793,0.441,0.623},{"W_gloss_0_303338",-1.240,2.659,-1.624,0.639,0.168,0.124},{"W_dark_0_565a60",-1.240,2.664,-1.631,0.613,0.124,0.059},{"R_glove_1_5c4330",-0.419,2.864,-1.304,0.236,0.194,0.166},{"R_fabric_1_5c6470",-0.417,2.502,-0.653,0.360,0.857,1.310},{"L_glove_1_5c4330",-2.061,2.864,-1.304,0.236,0.194,0.166},{"L_fabric_1_5c6470",-2.057,2.502,-0.653,0.361,0.857,1.310},{"C_soft_1_928f8a",0.000,2.708,0.172,5.183,3.908,5.241},{"C_script_0_cfd2d7",1.260,2.900,-2.105,0.514,0.096,0.046},{"C_screen_0_101418",0.320,3.192,-2.074,0.919,0.338,0.156},{"C_paint_1_808890",0.000,3.194,-0.902,6.882,0.518,0.402},{"C_mirror_1_95a9bb",-0.002,3.502,0.681,6.745,1.024,4.144},{"C_metal_1_cfd2d7",-0.276,2.396,-0.372,3.328,2.854,6.856},{"C_metal_0_babec4",0.000,2.414,-1.012,5.071,1.991,4.211},{"C_light_1_fff1d8",0.000,4.145,-0.619,0.570,0.049,0.146},{"C_leather_1_878075",0.000,2.883,1.095,3.924,2.615,4.364},{"C_leather_0_a49d90",0.000,1.977,-0.362,5.332,2.617,6.110},{"C_gloss_0_2f3237",0.000,2.333,-1.503,4.812,0.443,1.253},{"C_fabric_1_55514c",0.000,2.367,-0.812,5.027,3.226,7.010},{"C_dark_1_2d2f33",-0.002,2.742,-0.475,6.805,2.873,7.504},{"C_dark_0_34363b",0.000,2.432,-1.854,4.837,1.922,2.455}},
["cab_kaveria"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_aab1bb",-1.280,2.468,-1.578,1.286,0.684,0.347},{"W_leather_0_3f4654",-1.280,2.729,-1.675,1.412,1.308,0.625},{"W_glove_1_3a3e46",-1.280,2.896,-1.622,1.832,0.450,0.632},{"W_gloss_0_303338",-1.280,2.732,-1.644,0.679,0.165,0.127},{"W_dark_0_565a60",-1.280,2.738,-1.648,0.653,0.122,0.066},{"R_glove_1_2a2d33",-0.440,2.964,-1.338,0.236,0.194,0.168},{"R_fabric_1_34507e",-0.458,2.594,-0.691,0.360,0.871,1.304},{"L_glove_1_2a2d33",-2.120,2.964,-1.338,0.236,0.194,0.168},{"L_fabric_1_34507e",-2.097,2.594,-0.691,0.365,0.871,1.305},{"C_soft_1_97989a",0.000,2.728,0.176,5.473,4.011,5.201},{"C_script_0_cdd1d7",1.340,2.981,-2.122,0.568,0.096,0.045},{"C_screen_0_101418",0.000,3.368,-2.090,1.098,0.358,0.180},{"C_paint_1_808890",-0.001,3.489,-1.395,6.883,0.398,0.422},{"C_mirror_1_94a8ba",-0.003,3.770,0.662,6.752,0.871,4.149},{"C_metal_1_cdd1d7",-0.276,2.417,-0.388,3.408,2.957,6.856},{"C_metal_0_acb2bb",0.000,2.492,-1.028,5.354,2.208,4.210},{"C_light_1_fff1d8",0.000,4.116,-0.635,0.570,0.049,0.146},{"C_light_0_5fa8ff",0.000,2.814,-1.028,5.352,0.080,4.210},{"C_leather_1_909db4",0.000,2.958,1.079,4.004,2.621,4.364},{"C_leather_0_bbbdbd",0.000,2.000,-0.378,5.550,2.725,6.110},{"C_gloss_0_2f3237",0.000,2.392,-1.520,4.890,0.457,1.253},{"C_fabric_1_4b5364",0.000,2.367,-0.828,5.250,3.289,7.010},{"C_dark_1_2c2f33",-0.003,2.721,-0.492,6.812,2.796,7.504},{"C_dark_0_35383c",0.000,2.510,-1.647,5.109,2.139,2.108}},
["cab_miravo"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c2c6cc",-1.349,2.784,-0.585,0.138,0.135,0.071},{"W_leather_0_3f4248",-1.350,2.803,-0.661,1.392,1.235,0.570},{"W_glove_1_34363b",-1.350,2.937,-0.591,1.812,0.448,0.632},{"W_gloss_0_303338",-1.350,2.774,-0.617,0.659,0.166,0.125},{"W_fabric_0_d8402c",-1.350,3.363,-0.886,0.139,0.122,0.126},{"W_dark_0_565a60",-1.350,2.780,-0.622,0.633,0.123,0.064},{"W_carbon_0_666b72",-1.350,2.524,-0.572,1.266,0.575,0.307},{"R_glove_1_b5463c",-0.519,2.998,-0.306,0.236,0.194,0.168},{"R_fabric_1_6e7278",-0.528,2.631,0.341,0.360,0.867,1.306},{"L_glove_1_b5463c",-2.181,2.998,-0.306,0.236,0.194,0.168},{"L_fabric_1_6e7278",-2.167,2.631,0.342,0.363,0.867,1.306},{"C_soft_1_717479",0.000,2.790,0.975,5.426,3.973,5.655},{"C_script_0_c2c6cc",1.309,3.023,-1.096,0.499,0.096,0.043},{"C_screen_0_101418",0.000,3.390,-1.064,1.018,0.358,0.171},{"C_paint_1_808890",-0.015,3.515,-0.262,7.597,0.446,0.435},{"C_mirror_1_98acbe",-0.017,3.769,1.709,7.466,0.844,4.108},{"C_metal_1_c2c6cc",-0.276,2.479,0.638,3.548,2.919,6.856},{"C_metal_0_c2c6cc",0.000,2.543,-0.002,5.237,2.149,4.211},{"C_light_1_fff1d8",0.000,4.305,0.441,0.570,0.049,0.146},{"C_light_0_ff5a3c",0.000,2.868,-0.002,5.236,0.056,4.211},{"C_leather_1_784442",0.001,2.946,2.105,4.147,2.512,4.364},{"C_leather_0_924540",0.000,2.218,0.648,5.433,2.999,6.110},{"C_gloss_0_2f3237",0.000,2.461,-0.493,4.774,0.404,1.253},{"C_fabric_1_493c3d",0.000,2.437,0.198,5.133,3.266,7.010},{"C_dark_1_2d2f33",-0.017,2.886,0.535,7.525,2.964,7.504},{"C_dark_0_34373b",0.000,2.561,-0.899,4.992,2.081,2.565},{"C_carbon_0_656a71",0.000,2.710,-0.002,5.233,0.938,4.210}},
["cab_rampart"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_9ba1a9",-1.380,2.977,-1.692,1.326,0.664,0.350},{"W_leather_0_4a4d53",-1.380,3.246,-1.797,1.460,1.308,0.655},{"W_glove_1_5a4030",-1.380,3.397,-1.744,1.871,0.456,0.637},{"W_gloss_0_303338",-1.380,3.231,-1.759,0.679,0.164,0.129},{"W_dark_0_565a60",-1.380,3.238,-1.763,0.653,0.122,0.068},{"R_glove_1_3e2c21",-0.521,3.472,-1.458,0.236,0.194,0.169},{"R_fabric_1_7a2f28",-0.559,3.100,-0.814,0.360,0.875,1.301},{"L_glove_1_3e2c21",-2.239,3.472,-1.458,0.236,0.194,0.169},{"L_fabric_1_7a2f28",-2.198,3.100,-0.813,0.368,0.875,1.304},{"C_soft_1_797b80",0.000,3.033,-0.092,5.799,4.400,5.508},{"C_script_0_c6cacf",1.394,3.390,-2.237,0.459,0.096,0.040},{"C_screen_0_101418",0.000,3.757,-2.205,0.919,0.338,0.156},{"C_paint_1_808890",0.014,3.705,-1.103,7.659,0.494,0.428},{"C_mirror_1_94a8ba",0.012,4.170,0.452,7.524,1.315,4.340},{"C_metal_1_c6cacf",-0.276,2.721,-0.503,3.608,3.347,6.856},{"C_metal_0_a8adb4",0.000,2.736,-1.143,5.659,2.477,4.211},{"C_light_1_fff1d8",0.000,4.702,-0.950,0.570,0.049,0.146},{"C_leather_1_6b5446",0.030,3.442,0.964,4.264,2.592,4.364},{"C_leather_0_725747",0.000,2.341,-0.582,5.926,3.188,6.287},{"C_gloss_0_2f3237",0.000,2.841,-1.634,5.398,0.377,1.253},{"C_fabric_1_4a4b4f",0.000,2.650,-0.943,5.623,3.635,7.010},{"C_dark_1_2d2f33",0.012,3.084,-0.606,7.583,3.303,7.504},{"C_dark_0_323539",0.000,2.754,-2.135,5.441,2.408,2.756}},
["cab_ironvale"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_wood_0_9a5b2c",-1.330,2.635,-1.245,1.445,1.327,0.626},{"W_metal_0_d3d5d8",-1.330,2.368,-1.153,1.360,0.729,0.385},{"W_leather_0_3a3a3b",-1.330,2.612,-1.270,0.260,0.275,0.236},{"W_glove_1_a4703f",-1.330,2.809,-1.186,1.910,0.426,0.605},{"W_gloss_0_3a3e45",-1.330,2.657,-1.170,0.141,0.129,0.057},{"W_dark_0_26282b",-1.329,2.390,-1.148,1.146,0.564,0.261},{"R_glove_1_7c522c",-0.452,2.883,-0.917,0.236,0.194,0.170},{"R_fabric_1_55606a",-0.507,2.510,-0.274,0.366,0.877,1.300},{"L_glove_1_7c522c",-2.208,2.883,-0.917,0.236,0.194,0.170},{"L_fabric_1_55606a",-2.150,2.510,-0.272,0.375,0.877,1.303},{"C_wood_0_8a5228",0.000,2.589,-0.600,5.367,1.129,4.210},{"C_soft_1_a0998c",0.000,2.682,0.550,5.712,3.917,5.311},{"C_script_0_d3d5d8",1.341,2.857,-1.694,0.548,0.096,0.040},{"C_paint_1_808890",-0.001,3.092,-1.165,7.522,0.590,0.417},{"C_mirror_1_95a9bb",-0.003,3.433,0.975,7.392,1.163,4.381},{"C_metal_1_d3d5d8",-1.395,1.196,-3.136,1.270,0.515,0.503},{"C_metal_0_d3d5d8",0.000,2.256,-0.600,5.364,1.735,4.210},{"C_light_1_fff1d8",0.000,4.192,-0.457,0.570,0.049,0.146},{"C_leather_1_884e2d",0.000,2.887,1.507,4.104,2.667,4.364},{"C_leather_0_7c5239",0.000,1.964,0.050,5.717,2.653,6.110},{"C_gloss_0_7a7976",0.000,2.468,-0.830,5.169,0.418,0.730},{"C_fabric_1_5a473a",0.000,2.366,-0.400,5.414,3.287,7.010},{"C_dark_1_2d2f33",-0.003,2.740,-0.063,7.451,2.911,7.504},{"C_dark_0_33353a",0.000,2.307,-1.312,5.166,1.734,2.196}},
["cab_valor"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_wood_0_8e4e26",-1.220,2.510,0.109,1.383,1.297,0.536},{"W_metal_0_d8dadd",-1.220,2.247,0.184,1.306,0.705,0.329},{"W_leather_0_35332f",-1.220,2.488,0.085,0.220,0.239,0.219},{"W_glove_1_b98852",-1.220,2.682,0.182,1.851,0.423,0.601},{"W_gloss_0_3a3e45",-1.220,2.528,0.185,0.132,0.123,0.047},{"W_dark_0_26282b",-1.219,2.259,0.189,1.102,0.534,0.224},{"R_glove_1_8a6238",-0.371,2.735,0.453,0.236,0.194,0.168},{"R_fabric_1_d8d2c4",-0.399,2.368,1.100,0.360,0.866,1.305},{"L_glove_1_8a6238",-2.069,2.735,0.453,0.236,0.194,0.168},{"L_fabric_1_d8d2c4",-2.037,2.368,1.101,0.366,0.866,1.307},{"C_soft_1_a1998c",0.000,2.666,2.153,5.025,3.699,4.813},{"C_script_0_d8dadd",1.213,2.721,-0.339,0.439,0.097,0.037},{"C_paint_1_808890",0.001,3.450,1.193,6.510,0.450,0.433},{"C_mirror_1_96aabc",-0.001,3.583,2.471,6.318,0.686,4.096},{"C_metal_1_d8dadd",-1.285,1.289,-1.782,1.270,0.515,0.503},{"C_metal_0_bdc0c5",0.000,2.259,0.755,4.892,1.555,4.210},{"C_light_1_fff1d8",0.000,4.084,1.198,0.570,0.049,0.146},{"C_leather_1_a7684c",0.000,2.737,1.923,3.884,2.535,2.488},{"C_leather_0_968064",0.000,1.996,1.404,5.091,2.529,6.110},{"C_gloss_0_2e3136",0.000,2.230,0.679,4.569,0.026,0.420},{"C_fabric_1_753e33",0.000,2.323,0.954,4.787,3.013,7.010},{"C_dark_1_2d2f33",-0.001,2.656,0.353,6.378,2.894,5.628},{"C_dark_0_33353a",0.000,2.334,-0.010,4.657,1.600,2.299}},
["cab_kanzo"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_9da3ab",-1.280,2.506,-1.589,1.266,0.634,0.336},{"W_leather_0_474a50",-1.280,2.761,-1.688,1.384,1.234,0.612},{"W_glove_1_34373c",-1.280,2.904,-1.627,1.812,0.448,0.628},{"W_gloss_0_303338",-1.280,2.745,-1.649,0.659,0.164,0.129},{"W_fabric_0_c8362e",-1.280,3.324,-1.938,0.138,0.113,0.118},{"W_dark_0_565a60",-1.280,2.751,-1.653,0.633,0.122,0.068},{"R_glove_1_b23a34",-0.449,2.980,-1.346,0.236,0.194,0.168},{"R_fabric_1_6b7078",-0.457,2.609,-0.700,0.360,0.872,1.304},{"L_glove_1_b23a34",-2.111,2.980,-1.346,0.236,0.194,0.168},{"L_fabric_1_6b7078",-2.097,2.609,-0.699,0.363,0.872,1.304},{"C_soft_1_84878a",0.000,2.715,-0.086,5.476,4.062,5.715},{"C_script_0_c3c7cc",1.313,2.881,-2.127,0.651,0.096,0.049},{"C_screen_0_101418",0.000,3.248,-2.095,0.859,0.358,0.152},{"C_paint_1_808890",0.040,3.292,-1.777,6.872,0.446,0.497},{"C_mirror_1_93a7b9",0.038,3.808,0.481,6.743,1.369,4.501},{"C_metal_1_c3c7cc",-0.276,2.404,-0.393,3.408,3.009,6.856},{"C_metal_0_a7acb3",0.000,2.412,-1.033,5.253,2.127,4.210},{"C_light_1_fff1d8",0.000,4.429,-0.590,0.570,0.049,0.146},{"C_leather_1_474a50",1.691,4.408,-0.038,0.155,0.298,0.679},{"C_leather_0_66686f",0.000,2.010,-0.391,5.488,2.822,6.126},{"C_gloss_0_2f3237",0.000,2.406,-1.525,4.939,0.229,1.253},{"C_fabric_1_685255",0.000,2.512,-0.541,5.167,3.656,7.594},{"C_dark_1_2d2f33",0.038,2.858,-0.496,6.802,3.148,7.504},{"C_dark_0_333539",0.000,2.430,-1.945,5.006,2.058,2.594}},
["cab_braunhof"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_50545a",-1.240,2.304,-1.338,1.186,0.620,0.204},{"W_leather_0_3a3d42",-1.240,2.510,-1.401,0.300,0.303,0.221},{"W_glove_1_c03a30",-1.240,2.691,-1.287,1.734,0.431,0.614},{"W_gloss_0_3a3e45",-1.240,2.534,-1.298,0.141,0.137,0.034},{"W_fabric_0_4f5152",-1.240,2.551,-1.384,1.304,1.222,0.392},{"W_dark_0_26282b",-1.239,2.311,-1.323,0.996,0.474,0.126},{"R_glove_1_e8e8e8",-0.447,2.696,-1.003,0.236,0.194,0.171},{"R_fabric_1_3a5a96",-0.417,2.311,-0.364,0.366,0.896,1.295},{"L_glove_1_e8e8e8",-2.033,2.696,-1.003,0.236,0.194,0.171},{"L_fabric_1_3a5a96",-2.059,2.311,-0.365,0.360,0.896,1.293},{"C_soft_1_83878e",0.000,2.559,0.227,5.028,3.783,5.696},{"C_script_0_c2c6cc",1.207,2.639,-1.824,0.582,0.096,0.048},{"C_paint_1_808890",0.001,2.995,-1.277,6.136,0.350,0.385},{"C_mirror_1_93a7b9",-0.003,3.419,0.917,6.003,1.089,4.235},{"C_metal_1_c2c6cc",-1.305,1.141,-3.266,1.270,0.515,0.503},{"C_metal_0_c4c7cd",0.000,2.127,-1.327,4.656,1.588,1.227},{"C_leather_0_888d94",0.000,1.869,-0.080,5.022,2.403,6.110},{"C_gloss_1_e4e7ea",0.000,2.403,0.258,4.710,3.559,4.729},{"C_gloss_0_a6a8af",0.000,1.730,0.024,4.598,2.153,3.703},{"C_fabric_1_7a7e8b",0.000,2.285,-0.530,4.820,3.234,7.010},{"C_fabric_0_5f636b",0.000,2.817,-0.888,5.119,0.287,4.525},{"C_dark_1_2f3236",-0.003,2.648,-1.250,6.062,2.761,5.390},{"C_dark_0_35383c",0.000,2.148,-1.967,4.648,1.526,1.943},{"C_carbon_1_4a4d54",0.000,2.214,0.439,3.924,2.139,2.488},{"C_carbon_0_6a6f77",0.000,2.559,-0.730,4.867,0.647,4.210}},
["cab_aervelto"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d5dadf",-1.299,2.805,-1.388,0.138,0.136,0.067},{"W_leather_0_66727f",-1.300,2.735,-1.429,1.428,0.845,0.375},{"W_glove_1_d8dbde",-1.300,2.961,-1.382,1.875,0.439,0.617},{"W_gloss_0_464f58",-1.300,2.797,-1.444,1.311,0.167,0.170},{"W_dark_0_565a60",-1.300,2.803,-1.424,0.733,0.124,0.061},{"R_glove_1_a9b0b6",-0.439,3.011,-1.102,0.236,0.194,0.168},{"R_fabric_1_4e5a66",-0.481,2.646,-0.454,0.360,0.862,1.306},{"L_glove_1_a9b0b6",-2.161,3.011,-1.102,0.236,0.194,0.168},{"L_fabric_1_4e5a66",-2.117,2.646,-0.452,0.369,0.862,1.309},{"C_soft_1_b1b8be",0.000,2.790,-0.042,5.536,4.019,6.084},{"C_script_0_d5dadf",1.332,2.953,-1.892,0.709,0.095,0.056},{"C_screen_0_101418",0.180,3.326,-1.862,1.490,0.457,0.298},{"C_paint_1_808890",0.003,3.056,-2.640,7.371,0.372,0.442},{"C_mirror_1_93a7b9",-0.004,3.628,0.170,7.221,1.402,5.581},{"C_metal_1_d5dadf",-0.276,2.479,-0.165,3.448,2.966,6.856},{"C_metal_0_d5dadf",0.000,2.459,-0.805,5.321,2.027,4.211},{"C_light_1_fff1d8",0.000,4.470,-0.362,0.570,0.049,0.146},{"C_light_0_58d8ff",0.000,2.724,-0.805,5.319,0.315,4.211},{"C_leather_1_a5afb9",0.000,3.035,1.302,4.044,2.643,4.364},{"C_leather_0_bec4ca",0.000,1.993,-0.458,5.625,2.596,6.715},{"C_gloss_0_2e3136",0.000,2.299,-0.880,4.983,0.026,0.420},{"C_fabric_1_77828d",0.000,2.410,-0.605,5.370,3.259,7.010},{"C_fabric_0_a9b6c0",0.000,2.579,-0.805,5.316,1.015,4.210},{"C_dark_1_2d2f33",-0.004,2.943,-0.268,7.281,3.125,7.504},{"C_dark_0_303236",0.000,2.537,-2.011,5.060,2.079,3.183},{"C_crystal_0_dcebf5",-0.100,2.294,-1.325,0.210,0.191,0.214}},
["cab_serafina"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d9c08a",-1.099,2.518,-2.091,0.138,0.138,0.061},{"W_leather_0_3f7a5c",-1.100,2.490,-2.177,0.320,0.282,0.232},{"W_glove_1_3a3d41",-1.100,2.673,-2.077,1.734,0.438,0.623},{"W_gloss_0_303338",-1.100,2.513,-2.123,0.619,0.169,0.115},{"W_fabric_0_515456",-1.100,2.545,-2.167,1.308,1.191,0.447},{"W_dark_0_565a60",-1.100,2.518,-2.128,0.593,0.125,0.055},{"W_carbon_0_6a6f76",-1.100,2.317,-2.108,1.188,0.650,0.256},{"R_glove_1_3f7a5c",-0.307,2.699,-1.792,0.236,0.194,0.166},{"R_fabric_1_d8d4ca",-0.276,2.343,-1.138,0.366,0.847,1.314},{"L_glove_1_3f7a5c",-1.893,2.699,-1.792,0.236,0.194,0.166},{"L_fabric_1_d8d4ca",-1.920,2.343,-1.139,0.360,0.847,1.313},{"C_soft_1_52565a",0.000,2.668,0.476,5.408,3.696,3.641},{"C_script_0_d9c08a",1.296,2.661,-2.603,0.535,0.079,0.041},{"C_screen_0_101418",0.000,2.448,-2.476,0.757,0.673,0.288},{"C_paint_1_808890",0.000,3.186,-1.184,7.599,0.391,0.459},{"C_mirror_1_96aabc",-0.001,3.471,0.191,7.418,0.850,4.130},{"C_metal_1_d9c08a",-1.165,1.292,-4.045,1.270,0.515,0.503},{"C_metal_0_d9c08b",0.000,2.269,-1.508,5.539,1.569,4.211},{"C_light_1_fff1d8",0.000,3.971,-1.116,0.570,0.049,0.146},{"C_light_0_5fe0a0",0.000,2.492,-1.509,5.433,0.084,4.211},{"C_leather_1_7d9c81",0.000,2.477,-0.340,3.644,2.014,2.488},{"C_leather_0_708373",0.000,2.101,-0.859,5.681,2.733,6.110},{"C_gloss_0_2e3136",0.000,2.180,-1.584,5.351,0.026,0.420},{"C_fabric_1_5c6064",0.000,2.601,-1.309,5.591,3.562,7.010},{"C_fabric_0_4c5054",0.000,2.914,-1.714,5.892,0.421,4.620},{"C_dark_1_2f3236",-0.001,2.729,-2.029,7.478,2.618,5.390},{"C_dark_0_303236",0.000,2.265,-2.468,4.956,1.456,2.688},{"C_carbon_1_2c2e32",0.000,2.279,-0.340,3.644,2.139,2.488},{"C_carbon_0_696e75",0.000,2.545,-1.509,5.542,1.003,4.210}},
["cab_maywald"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_dcdde0",-1.420,3.713,-2.111,1.344,0.697,0.406},{"W_leather_0_5a3a2a",-1.420,3.978,-2.231,1.460,1.310,0.723},{"W_glove_1_6a4a34",-1.420,4.144,-2.191,1.891,0.449,0.626},{"W_gloss_0_303338",-1.420,3.981,-2.202,0.739,0.161,0.134},{"W_dark_0_565a60",-1.420,3.989,-2.206,0.713,0.120,0.073},{"R_glove_1_4e3425",-0.552,4.240,-1.915,0.236,0.194,0.170},{"R_fabric_1_2e3036",-0.599,3.864,-1.273,0.360,0.882,1.298},{"L_glove_1_4e3425",-2.288,4.240,-1.915,0.236,0.194,0.170},{"L_fabric_1_2e3036",-2.240,3.864,-1.272,0.371,0.882,1.301},{"C_wood_0_6a4230",0.000,3.767,-1.585,5.427,0.837,4.210},{"C_star_1_dce8ff",-0.007,6.017,0.550,3.628,0.388,3.107},{"C_soft_1_a0958a",0.000,3.846,-0.806,5.607,4.759,6.052},{"C_script_0_dcdde0",1.362,4.030,-2.679,0.406,0.068,0.032},{"C_screen_0_101418",0.120,4.438,-2.642,1.440,0.418,0.285},{"C_paint_1_808890",-0.010,4.214,-2.326,7.299,0.949,0.443},{"C_mirror_1_93a7b9",-0.011,4.900,-0.061,7.172,2.211,4.482},{"C_metal_1_dcdde0",-0.276,3.413,-0.945,3.688,3.462,6.856},{"C_metal_0_dcdde0",0.000,3.287,-1.585,5.431,2.312,4.210},{"C_light_1_fff1d8",0.000,5.782,-1.242,0.570,0.049,0.146},{"C_light_0_ffcf90",0.000,3.848,-1.585,5.430,0.112,4.210},{"C_leather_1_a08a77",0.000,4.389,0.522,4.284,2.986,4.364},{"C_leather_0_c0b29e",0.000,2.955,-1.089,5.650,3.148,6.419},{"C_gloss_0_2f3237",0.000,3.517,-2.076,5.125,0.307,1.253},{"C_fabric_1_6a5749",0.000,3.542,-1.385,5.343,4.150,7.010},{"C_dark_1_2d2f33",-0.011,3.927,-1.048,7.231,3.721,7.504},{"C_dark_0_36393d",0.000,3.427,-2.618,5.220,2.485,2.937}},
["cab_hai"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc3",-1.340,3.027,-1.092,1.284,0.640,0.311},{"W_leather_0_3e4147",-1.340,3.244,-1.187,0.400,0.313,0.253},{"W_glove_1_2f3135",-1.340,3.436,-1.104,1.832,0.444,0.626},{"W_gloss_0_303338",-1.340,3.270,-1.135,0.699,0.166,0.123},{"W_fabric_0_434146",-1.340,3.299,-1.179,1.404,1.260,0.553},{"W_dark_0_565a60",-1.340,3.276,-1.140,0.673,0.123,0.062},{"R_glove_1_9e2f2a",-0.500,3.490,-0.821,0.236,0.194,0.168},{"R_fabric_1_3a3d43",-0.518,3.124,-0.173,0.360,0.865,1.306},{"L_glove_1_9e2f2a",-2.180,3.490,-0.821,0.236,0.194,0.168},{"L_fabric_1_3a3d43",-2.157,3.124,-0.172,0.365,0.865,1.307},{"C_soft_1_7f8186",0.000,3.015,0.308,5.663,4.516,5.954},{"C_script_0_c9ccd1",1.375,3.438,-1.614,0.485,0.068,0.035},{"C_screen_0_101418",0.020,3.825,-1.577,1.292,0.398,0.258},{"C_paint_1_808890",-0.001,3.825,-1.190,7.141,0.518,0.398},{"C_mirror_1_93a7b9",-0.004,4.231,1.060,7.010,1.220,4.371},{"C_metal_1_c9ccd1",-0.276,2.703,0.120,3.528,3.462,6.856},{"C_metal_0_c9ccd1",0.000,2.577,-0.542,5.479,2.312,4.165},{"C_light_1_fff1d8",0.000,4.833,-0.127,0.570,0.049,0.146},{"C_light_0_ff4a3c",0.000,3.267,-0.542,5.477,0.089,4.165},{"C_leather_1_6b3637",0.000,3.505,1.587,4.124,2.638,4.364},{"C_leather_0_743636",0.000,2.293,0.074,5.709,3.243,6.222},{"C_gloss_0_2f3237",0.000,2.867,-1.011,5.187,0.423,1.253},{"C_fabric_1_494b4f",0.000,2.703,-0.320,5.405,3.893,7.010},{"C_dark_1_2c2f33",-0.003,3.112,0.017,7.069,3.510,7.504},{"C_dark_0_323438",0.000,2.760,-1.455,5.274,2.573,2.741},{"C_carbon_0_5a5f66",0.000,3.115,-0.542,5.475,0.957,4.165}},
["cab_sonder"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8dade",-1.400,2.802,-2.107,1.346,0.674,0.366},{"W_leather_0_5e4434",-1.400,3.073,-2.219,1.447,1.293,0.657},{"W_glove_1_7a5a40",-1.400,3.227,-2.161,1.891,0.440,0.617},{"W_gloss_0_303338",-1.400,3.061,-2.182,0.679,0.163,0.131},{"W_dark_0_565a60",-1.400,3.068,-2.187,0.653,0.121,0.070},{"R_glove_1_5c4330",-0.532,3.309,-1.887,0.236,0.194,0.170},{"R_fabric_1_34363c",-0.579,2.935,-1.244,0.360,0.878,1.300},{"L_glove_1_5c4330",-2.268,3.309,-1.887,0.236,0.194,0.170},{"L_fabric_1_34363c",-2.219,2.935,-1.243,0.372,0.878,1.302},{"C_wood_0_5a3a2a",0.000,2.925,-1.566,5.762,1.079,4.210},{"C_star_1_dce8ff",-0.005,4.987,0.839,3.572,0.326,2.576},{"C_soft_1_a38f7d",0.000,2.976,-0.367,5.879,4.366,5.211},{"C_script_0_d8dade",1.454,3.279,-2.660,0.372,0.068,0.028},{"C_screen_0_101418",0.120,3.696,-2.623,1.390,0.378,0.272},{"C_paint_1_808890",0.004,3.783,-1.697,7.353,0.473,0.416},{"C_mirror_1_92a6b8",0.002,4.268,0.097,7.219,1.334,4.204},{"C_metal_1_d8dade",-0.276,2.616,-0.926,3.648,3.216,6.856},{"C_metal_0_d8dade",0.000,2.491,-1.566,5.766,2.065,4.210},{"C_light_1_fff1d8",0.000,4.525,-1.223,0.570,0.049,0.146},{"C_light_0_ffc078",0.000,3.085,-1.566,5.764,0.093,4.210},{"C_leather_1_a87853",0.000,3.428,0.541,4.244,2.904,4.364},{"C_leather_0_bf9167",0.000,2.237,-0.916,5.963,3.059,6.110},{"C_gloss_0_2f3237",0.000,2.659,-2.058,5.407,0.460,1.253},{"C_fabric_1_695142",0.000,2.736,-1.366,5.662,3.886,7.010},{"C_dark_1_2c2f33",0.003,3.066,-1.029,7.278,3.346,7.504},{"C_dark_0_35373b",0.000,2.709,-2.185,5.531,2.398,2.108}},
["cab_kaban"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c9cbce",-1.419,3.205,-1.584,0.167,0.160,0.086},{"W_leather_0_45474c",-1.420,3.188,-1.650,1.495,1.376,0.665},{"W_glove_1_2f3135",-1.420,3.364,-1.599,1.930,0.441,0.619},{"W_gloss_0_3e4147",-1.420,2.911,-1.542,1.390,0.727,0.362},{"R_glove_1_222427",-0.533,3.438,-1.322,0.236,0.194,0.170},{"R_fabric_1_1f2126",-0.593,3.064,-0.680,0.375,0.877,1.299},{"L_glove_1_222427",-2.307,3.438,-1.322,0.236,0.194,0.170},{"L_fabric_1_1f2126",-2.243,3.064,-0.678,0.380,0.877,1.302},{"C_wood_0_7a4628",0.000,3.142,-1.004,5.776,1.128,4.210},{"C_soft_1_77797d",0.000,2.983,-0.022,6.079,4.421,5.647},{"C_script_0_c9cbce",1.458,3.352,-2.097,0.444,0.097,0.036},{"C_paint_1_808890",-0.001,3.665,-1.627,7.309,0.422,0.416},{"C_mirror_1_92a6b8",-0.004,4.197,0.591,7.179,1.381,4.339},{"C_metal_1_c9cbce",-0.276,2.671,-0.364,3.688,3.367,6.856},{"C_metal_0_c9cbce",0.000,2.575,-1.004,5.779,2.274,4.210},{"C_light_1_fff1d8",0.000,4.847,-0.711,0.570,0.049,0.146},{"C_leather_1_4a4c52",0.000,3.540,1.103,4.284,2.867,4.364},{"C_leather_0_494b51",0.000,2.227,-0.354,6.092,3.080,6.110},{"C_gloss_0_2e3136",0.000,2.661,-1.335,5.539,0.152,0.931},{"C_fabric_1_4a4b4f",0.000,2.754,-0.804,5.800,3.962,7.010},{"C_dark_1_2c2f33",-0.003,3.111,-0.467,7.238,3.477,7.504},{"C_dark_0_36383c",0.000,2.571,-1.869,5.568,2.163,2.500}},
["cab_suprema"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c2c6cc",-1.239,2.616,-0.612,0.138,0.135,0.071},{"W_leather_0_3f4248",-1.240,2.635,-0.687,1.392,1.235,0.570},{"W_glove_1_34363b",-1.240,2.769,-0.618,1.812,0.448,0.632},{"W_gloss_0_303338",-1.240,2.606,-0.643,0.659,0.166,0.125},{"W_fabric_0_e8c21e",-1.240,3.194,-0.912,0.139,0.122,0.126},{"W_dark_0_565a60",-1.240,2.612,-0.648,0.633,0.123,0.064},{"W_carbon_0_666b72",-1.240,2.356,-0.598,1.266,0.575,0.307},{"R_glove_1_e8c21e",-0.409,2.830,-0.333,0.236,0.194,0.168},{"R_fabric_1_3a3d44",-0.418,2.462,0.315,0.360,0.867,1.306},{"L_glove_1_e8c21e",-2.071,2.830,-0.333,0.236,0.194,0.168},{"L_fabric_1_3a3d44",-2.057,2.462,0.316,0.363,0.867,1.306},{"C_soft_1_73767c",0.000,2.656,1.005,5.226,3.905,5.543},{"C_script_0_c2c6cc",1.275,2.855,-1.122,0.627,0.096,0.049},{"C_screen_0_101418",0.000,3.222,-1.090,1.018,0.358,0.171},{"C_paint_1_808890",-0.005,3.285,-0.222,6.737,0.424,0.407},{"C_mirror_1_98acbe",-0.008,3.547,1.688,6.604,0.837,4.098},{"C_metal_1_c2c6cc",-0.276,2.345,0.612,3.328,2.851,6.856},{"C_metal_0_c2c6cc",0.000,2.409,-0.028,5.116,2.081,4.211},{"C_light_1_fff1d8",0.000,4.106,0.415,0.570,0.049,0.146},{"C_light_0_ffd23c",0.000,2.674,-0.028,5.114,0.109,4.211},{"C_leather_1_4c5057",0.000,2.831,2.079,3.924,2.619,4.364},{"C_leather_0_55585d",0.000,2.025,0.622,5.311,2.814,6.110},{"C_gloss_0_2f3237",0.000,2.293,-0.520,4.742,0.404,1.253},{"C_fabric_1_45474c",0.000,2.208,0.172,5.011,3.008,7.010},{"C_dark_1_2c2f33",-0.007,2.697,0.509,6.663,2.889,7.504},{"C_dark_0_34373b",0.000,2.427,-0.826,4.875,2.012,2.367},{"C_carbon_0_656a71",0.000,2.537,-0.028,5.111,0.930,4.210}},
}
 end)())do local real=shelf:FindFirstChild(name)if real then
local ref=real:FindFirstChild("REF",true)local by={}local pics=0 for _,q in ipairs(real:GetDescendants())do if q:IsA("MeshPart")then by[q.Name]=q if q.TextureID~=""or q:FindFirstChildOfClass("SurfaceAppearance")then pics+=1 end end end
local miss,off,size,n=0,0,0,0 local k=ref and .2/ref.Size.X or 1
for _,e in ipairs(list)do local q=by[e[1]]n+=1 if not q then miss+=1 elseif ref and e[1]~="REF"then
local r=ref.CFrame:PointToObjectSpace(q.Position)*k off=math.max(off,(Vector3.new(-r.X,r.Y,-r.Z)-Vector3.new(e[2],e[3],e[4])).Magnitude)size=math.max(size,(q.Size*k-Vector3.new(e[5],e[6],e[7])).Magnitude)end end
report("import",name,"meshes",n,"missing",miss,"scale",string.format("%.3f",k),"off by",string.format("%.3f",off),"size by",string.format("%.3f",size),"with pictures",pics)
end end
for name,list in pairs((function() return{
["cab_regent"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d4d6da",-1.360,3.007,-1.392,1.361,0.720,0.362},{"W_leather_0_6a452f",-1.360,3.283,-1.507,1.461,1.344,0.649},{"W_glove_1_8b5e3c",-1.360,3.456,-1.452,1.910,0.437,0.614},{"W_gloss_0_303338",-1.360,3.286,-1.474,0.689,0.164,0.133},{"W_dark_0_565a60",-1.360,3.293,-1.481,0.663,0.122,0.068},{"R_glove_1_6a452b",-0.482,3.531,-1.178,0.236,0.194,0.170},{"R_fabric_1_39424f",-0.537,3.157,-0.535,0.366,0.877,1.300},{"L_glove_1_6a452b",-2.238,3.531,-1.178,0.236,0.194,0.170},{"L_fabric_1_39424f",-2.180,3.157,-0.533,0.375,0.877,1.303},{"C_wood_0_7b4422",0.000,3.113,-0.908,5.397,1.005,4.116},{"C_star_1_dce8ff",-0.002,4.963,1.246,3.782,0.291,3.162},{"C_soft_1_a99b8e",0.000,3.042,0.086,5.598,4.492,5.717},{"C_script_0_d4d6da",1.351,3.468,-1.955,0.518,0.096,0.042},{"C_screen_0_101418",0.000,3.865,-1.923,1.098,0.358,0.180},{"C_paint_1_808890",-0.002,3.728,-1.223,7.321,0.596,0.449},{"C_mirror_1_94a8ba",-0.004,4.178,0.804,7.194,1.385,4.200},{"C_metal_1_d4d6da",-0.276,2.730,-0.221,3.568,3.439,6.856},{"C_metal_0_d4d6da",0.000,2.777,-0.908,5.401,2.632,4.116},{"C_light_1_fff1d8",0.000,4.846,-0.518,0.570,0.049,0.146},{"C_light_0_ffd9a0",0.000,3.212,-0.908,5.400,0.259,4.116},{"C_leather_1_b6987d",0.000,3.518,1.246,4.164,2.635,4.364},{"C_leather_0_c6b5a1",0.000,2.313,-0.211,5.620,3.206,6.110},{"C_gloss_0_2f3237",0.000,2.875,-1.352,5.100,0.465,1.253},{"C_fabric_1_685545",0.000,2.616,-0.661,5.320,3.642,7.010},{"C_dark_1_2d2f33",-0.004,3.134,-0.324,7.253,3.477,7.504},{"C_dark_0_37393d",0.000,2.794,-1.688,5.178,2.563,2.524}},
["cab_sovereign"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8dade",-1.400,3.513,-1.550,1.405,0.247,0.176},{"W_leather_0_2f4364",-1.400,3.552,-1.567,1.492,1.362,0.680},{"W_glove_1_d9cdb8",-1.400,3.728,-1.515,1.949,0.431,0.609},{"W_gloss_0_3a3e45",-1.400,3.574,-1.492,0.117,0.106,0.049},{"R_glove_1_bbaa8e",-0.504,3.809,-1.245,0.235,0.194,0.171},{"R_fabric_1_2c3036",-0.569,3.434,-0.604,0.383,0.880,1.297},{"L_glove_1_bbaa8e",-2.296,3.809,-1.245,0.235,0.194,0.171},{"L_fabric_1_2c3036",-2.227,3.434,-0.602,0.389,0.880,1.301},{"C_wood_0_4a3a33",0.000,3.394,-0.921,5.754,1.028,4.210},{"C_star_1_dce8ff",-0.006,5.291,1.199,3.841,0.243,3.136},{"C_soft_1_9aa0a9",0.000,3.299,0.122,5.865,4.516,5.523},{"C_script_0_d8dade",1.450,3.730,-2.015,0.685,0.068,0.042},{"C_paint_1_808890",-0.009,4.146,-0.948,6.581,0.721,0.366},{"C_mirror_1_92a6b8",-0.016,4.478,0.742,6.417,1.277,4.203},{"C_metal_1_d8dade",-0.276,2.987,-0.281,3.648,3.462,6.856},{"C_metal_0_d8dade",0.000,2.868,-0.921,5.758,2.324,4.210},{"C_light_1_fff1d8",0.000,5.081,-0.578,0.570,0.049,0.146},{"C_light_0_e9f1ff",0.000,3.536,-0.921,5.756,0.095,4.210},{"C_leather_1_929caa",0.000,3.833,1.186,4.244,2.726,4.364},{"C_leather_0_bfc0c2",0.000,2.570,-0.271,5.998,3.229,6.110},{"C_gloss_0_2f3237",0.000,3.120,-1.413,5.474,0.441,1.253},{"C_fabric_1_495468",0.000,2.935,-0.721,5.697,3.788,7.010},{"C_dark_1_2c2e32",-0.016,3.364,-0.385,6.477,3.446,7.504},{"C_dark_0_36383c",0.000,2.947,-1.683,5.524,2.378,2.393}},
["cab_spectra"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8b878",-1.360,2.090,-2.805,1.346,0.660,0.332},{"W_leather_0_6e4a57",-1.360,2.365,-2.909,1.446,1.288,0.601},{"W_glove_1_4a3a42",-1.360,2.512,-2.840,1.891,0.439,0.616},{"W_gloss_0_303338",-1.360,2.342,-2.868,0.719,0.165,0.127},{"W_dark_0_565a60",-1.360,2.349,-2.872,0.693,0.122,0.066},{"R_glove_1_33272e",-0.492,2.580,-2.564,0.236,0.194,0.169},{"R_fabric_1_7a6a58",-0.540,2.208,-1.920,0.361,0.873,1.301},{"L_glove_1_33272e",-2.228,2.580,-2.564,0.236,0.194,0.169},{"L_fabric_1_7a6a58",-2.179,2.208,-1.918,0.372,0.873,1.304},{"C_wood_0_8a6a4a",0.000,2.227,-2.252,5.503,1.040,4.210},{"C_star_1_dce8ff",-0.002,4.013,-0.074,3.188,0.153,3.022},{"C_soft_1_afa09c",0.000,2.580,-1.226,5.604,3.528,5.558},{"C_script_0_d8b878",1.383,2.591,-3.346,0.615,0.096,0.046},{"C_screen_0_101418",0.100,2.998,-3.309,1.440,0.398,0.282},{"C_paint_1_808890",-0.010,3.105,-2.605,6.954,0.348,0.403},{"C_mirror_1_97abbd",-0.012,3.395,-0.519,6.820,0.816,4.064},{"C_metal_1_d8b878",-0.276,2.269,-1.612,3.568,2.475,6.856},{"C_metal_0_d8b878",0.000,2.143,-2.251,5.507,1.324,4.212},{"C_light_1_fff1d8",0.000,3.925,-1.759,0.570,0.049,0.146},{"C_light_0_ffc98a",0.000,2.416,-2.251,5.506,0.096,4.211},{"C_leather_1_aa918b",0.000,2.610,-0.145,4.164,2.705,4.364},{"C_leather_0_c3b1a3",0.000,2.059,-1.602,5.703,2.657,6.110},{"C_gloss_0_2f3237",0.000,2.116,-2.743,5.135,0.229,1.253},{"C_fabric_1_69545f",0.000,2.278,-2.052,5.403,2.924,7.010},{"C_dark_1_2c2e32",-0.012,2.484,-1.715,6.880,2.991,7.504},{"C_dark_0_313337",0.000,2.376,-3.021,5.225,1.686,2.308},{"C_crystal_0_dcebf5",-0.100,1.917,-2.775,0.210,0.186,0.214}},
["cab_vantor"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c9ccd1",-1.419,4.009,-1.593,0.138,0.131,0.081},{"W_leather_0_4a4e55",-1.420,3.991,-1.653,1.460,1.310,0.723},{"W_glove_1_3e3a38",-1.420,4.157,-1.614,1.891,0.449,0.626},{"W_gloss_0_3b3f44",-1.420,3.727,-1.533,1.344,0.698,0.406},{"W_dark_0_565a60",-1.420,4.002,-1.628,0.713,0.120,0.073},{"R_glove_1_2c2a29",-0.552,4.254,-1.337,0.236,0.194,0.170},{"R_fabric_1_8b8f78",-0.599,3.877,-0.696,0.360,0.882,1.298},{"L_glove_1_2c2a29",-2.288,4.254,-1.337,0.236,0.194,0.170},{"L_fabric_1_8b8f78",-2.240,3.877,-0.694,0.371,0.882,1.301},{"C_soft_1_888a8f",0.000,3.824,-0.208,6.104,4.687,6.010},{"C_script_0_c9ccd1",1.452,3.960,-2.100,0.542,0.096,0.042},{"C_screen_0_101418",0.000,4.347,-2.069,1.148,0.398,0.191},{"C_paint_1_808890",-0.014,4.641,-1.149,7.540,0.494,0.403},{"C_mirror_1_92a6b8",-0.016,5.171,0.677,7.404,1.443,4.161},{"C_metal_1_c9ccd1",-0.276,3.427,-0.367,3.688,3.462,6.856},{"C_metal_0_b5b9bf",0.000,3.370,-1.007,5.768,2.449,4.210},{"C_light_1_fff1d8",0.000,5.818,-0.614,0.570,0.049,0.146},{"C_light_0_cfe6ff",0.000,3.805,-1.007,5.757,0.056,4.210},{"C_leather_1_88735d",0.025,4.407,1.099,4.334,2.996,4.364},{"C_leather_0_a18260",0.000,3.010,-0.559,6.118,3.229,6.513},{"C_gloss_0_2f3237",0.000,3.485,-1.499,5.551,0.229,1.253},{"C_fabric_1_54575c",0.000,3.585,-0.807,5.785,4.210,7.010},{"C_dark_1_2d2f33",-0.016,3.951,-0.471,7.463,3.740,7.504},{"C_dark_0_313337",0.000,3.388,-2.113,5.553,2.380,2.981}},
["cab_gelande"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc3",-1.400,3.884,-1.569,1.314,0.652,0.373},{"W_leather_0_3e4147",-1.400,4.150,-1.682,1.434,1.254,0.671},{"W_glove_1_2f3135",-1.400,4.293,-1.628,1.861,0.450,0.629},{"W_gloss_0_303338",-1.400,4.131,-1.642,0.699,0.162,0.132},{"W_dark_0_565a60",-1.400,4.138,-1.646,0.673,0.120,0.072},{"R_glove_1_222427",-0.546,4.382,-1.349,0.236,0.194,0.169},{"R_fabric_1_a08a5e",-0.579,4.007,-0.706,0.360,0.879,1.300},{"L_glove_1_222427",-2.254,4.382,-1.349,0.236,0.194,0.169},{"L_fabric_1_a08a5e",-2.218,4.007,-0.705,0.367,0.879,1.302},{"C_soft_1_86898d",0.000,4.090,0.085,5.744,4.946,5.390},{"C_script_0_c9ccd1",1.387,4.379,-2.118,0.605,0.096,0.047},{"C_screen_0_101418",0.020,4.767,-2.082,1.292,0.398,0.258},{"C_paint_1_808890",-0.001,4.618,-1.747,7.399,0.518,0.441},{"C_mirror_1_92a6b8",-0.004,5.377,0.312,7.274,1.926,4.856},{"C_metal_1_c9ccd1",-0.276,3.563,-0.385,3.648,3.462,6.856},{"C_metal_0_c9ccd1",0.000,3.438,-1.305,5.532,2.312,3.650},{"C_light_1_fff1d8",0.000,6.008,-1.382,0.570,0.049,0.146},{"C_light_0_ff6a4a",0.000,4.149,-1.305,5.530,0.208,3.650},{"C_leather_1_704441",0.113,4.743,1.010,4.469,3.394,4.507},{"C_leather_0_8a453d",0.000,3.110,-0.375,5.753,3.158,6.110},{"C_gloss_0_2f3237",0.000,3.780,-1.516,5.232,0.479,1.253},{"C_fabric_1_4a4c50",0.000,3.668,-0.825,5.457,4.103,7.010},{"C_dark_1_2d2f33",-0.004,4.114,-0.488,7.333,3.794,7.504},{"C_dark_0_323439",0.000,3.661,-1.577,5.308,2.654,1.974},{"C_carbon_0_5e636a",0.000,4.011,-1.305,5.528,1.032,3.650}},
["cab_torvane"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc4",-1.399,3.736,-1.975,0.138,0.133,0.077},{"W_leather_0_43464d",-1.400,3.695,-2.057,0.360,0.324,0.269},{"W_glove_1_2e3034",-1.400,3.884,-1.991,1.832,0.453,0.634},{"W_gloss_0_34373c",-1.400,3.491,-1.946,1.285,0.637,0.353},{"W_fabric_0_4f5153",-1.400,3.750,-2.052,1.412,1.234,0.643},{"W_dark_0_565a60",-1.400,3.730,-2.011,0.633,0.121,0.070},{"R_glove_1_e0ac1e",-0.560,3.966,-1.709,0.236,0.194,0.169},{"R_fabric_1_4a4e56",-0.578,3.593,-1.064,0.360,0.875,1.302},{"L_glove_1_e0ac1e",-2.240,3.966,-1.709,0.236,0.194,0.169},{"L_fabric_1_4a4e56",-2.218,3.593,-1.063,0.365,0.875,1.303},{"C_suede_0_4a4d54",-1.400,4.141,-2.651,1.480,0.423,0.928},{"C_soft_1_4b4f56",0.000,3.467,0.594,5.846,4.516,3.641},{"C_script_0_b9bdc4",1.414,3.762,-2.484,0.618,0.096,0.048},{"C_screen_0_101418",0.000,4.129,-2.452,1.098,0.378,0.183},{"C_paint_1_808890",0.003,4.222,-1.909,7.483,0.422,0.431},{"C_mirror_1_93a7b9",0.000,4.635,0.250,7.354,1.137,4.248},{"C_metal_1_b9bdc4",-0.276,3.155,-0.750,3.648,3.462,6.856},{"C_metal_0_b9bdc4",0.000,3.120,-1.390,5.618,2.493,4.210},{"C_light_1_fff1d8",0.000,5.330,-0.997,0.570,0.049,0.146},{"C_light_0_ffc21e",0.000,3.583,-1.390,5.617,0.105,4.210},{"C_leather_1_4e5259",0.000,3.941,0.716,4.244,2.606,4.364},{"C_leather_0_656259",0.000,2.677,-1.021,5.891,3.107,6.671},{"C_gloss_0_2f3237",0.000,3.283,-1.882,5.368,0.238,1.253},{"C_fabric_1_53575d",0.000,3.332,-1.190,5.719,4.246,7.010},{"C_dark_1_2d2f33",0.001,3.595,-0.854,7.413,3.571,7.504},{"C_dark_0_333539",0.000,3.138,-2.575,5.414,2.424,3.139},{"C_carbon_0_666b73",0.000,3.535,-1.390,5.614,0.765,4.210}},
["cab_zuffen"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b5bac1",-1.240,2.397,-1.585,1.246,0.678,0.298},{"W_leather_0_46423f",-1.240,2.657,-1.658,1.364,1.294,0.518},{"W_glove_1_7a5a40",-1.240,2.824,-1.587,1.793,0.441,0.623},{"W_gloss_0_303338",-1.240,2.659,-1.624,0.639,0.168,0.124},{"W_dark_0_565a60",-1.240,2.664,-1.631,0.613,0.124,0.059},{"R_glove_1_5c4330",-0.419,2.864,-1.304,0.236,0.194,0.166},{"R_fabric_1_5c6470",-0.417,2.502,-0.653,0.360,0.857,1.310},{"L_glove_1_5c4330",-2.061,2.864,-1.304,0.236,0.194,0.166},{"L_fabric_1_5c6470",-2.057,2.502,-0.653,0.361,0.857,1.310},{"C_soft_1_928f8a",0.000,2.708,0.172,5.183,3.908,5.241},{"C_script_0_cfd2d7",1.260,2.900,-2.105,0.514,0.096,0.046},{"C_screen_0_101418",0.320,3.192,-2.074,0.919,0.338,0.156},{"C_paint_1_808890",0.000,3.194,-0.902,6.882,0.518,0.402},{"C_mirror_1_95a9bb",-0.002,3.502,0.681,6.745,1.024,4.144},{"C_metal_1_cfd2d7",-0.276,2.396,-0.372,3.328,2.854,6.856},{"C_metal_0_babec4",0.000,2.414,-1.012,5.071,1.991,4.211},{"C_light_1_fff1d8",0.000,4.145,-0.619,0.570,0.049,0.146},{"C_leather_1_878075",0.000,2.883,1.095,3.924,2.615,4.364},{"C_leather_0_a49d90",0.000,1.977,-0.362,5.332,2.617,6.110},{"C_gloss_0_2f3237",0.000,2.333,-1.503,4.812,0.443,1.253},{"C_fabric_1_55514c",0.000,2.367,-0.812,5.027,3.226,7.010},{"C_dark_1_2d2f33",-0.002,2.742,-0.475,6.805,2.873,7.504},{"C_dark_0_34363b",0.000,2.432,-1.854,4.837,1.922,2.455}},
["cab_kaveria"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_aab1bb",-1.280,2.468,-1.578,1.286,0.684,0.347},{"W_leather_0_3f4654",-1.280,2.729,-1.675,1.412,1.308,0.625},{"W_glove_1_3a3e46",-1.280,2.896,-1.622,1.832,0.450,0.632},{"W_gloss_0_303338",-1.280,2.732,-1.644,0.679,0.165,0.127},{"W_dark_0_565a60",-1.280,2.738,-1.648,0.653,0.122,0.066},{"R_glove_1_2a2d33",-0.440,2.964,-1.338,0.236,0.194,0.168},{"R_fabric_1_34507e",-0.458,2.594,-0.691,0.360,0.871,1.304},{"L_glove_1_2a2d33",-2.120,2.964,-1.338,0.236,0.194,0.168},{"L_fabric_1_34507e",-2.097,2.594,-0.691,0.365,0.871,1.305},{"C_soft_1_97989a",0.000,2.728,0.176,5.473,4.011,5.201},{"C_script_0_cdd1d7",1.340,2.981,-2.122,0.568,0.096,0.045},{"C_screen_0_101418",0.000,3.368,-2.090,1.098,0.358,0.180},{"C_paint_1_808890",-0.001,3.489,-1.395,6.883,0.398,0.422},{"C_mirror_1_94a8ba",-0.003,3.770,0.662,6.752,0.871,4.149},{"C_metal_1_cdd1d7",-0.276,2.417,-0.388,3.408,2.957,6.856},{"C_metal_0_acb2bb",0.000,2.492,-1.028,5.354,2.208,4.210},{"C_light_1_fff1d8",0.000,4.116,-0.635,0.570,0.049,0.146},{"C_light_0_5fa8ff",0.000,2.814,-1.028,5.352,0.080,4.210},{"C_leather_1_909db4",0.000,2.958,1.079,4.004,2.621,4.364},{"C_leather_0_bbbdbd",0.000,2.000,-0.378,5.550,2.725,6.110},{"C_gloss_0_2f3237",0.000,2.392,-1.520,4.890,0.457,1.253},{"C_fabric_1_4b5364",0.000,2.367,-0.828,5.250,3.289,7.010},{"C_dark_1_2c2f33",-0.003,2.721,-0.492,6.812,2.796,7.504},{"C_dark_0_35383c",0.000,2.510,-1.647,5.109,2.139,2.108}},
["cab_miravo"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c2c6cc",-1.349,2.784,-0.585,0.138,0.135,0.071},{"W_leather_0_3f4248",-1.350,2.803,-0.661,1.392,1.235,0.570},{"W_glove_1_34363b",-1.350,2.937,-0.591,1.812,0.448,0.632},{"W_gloss_0_303338",-1.350,2.774,-0.617,0.659,0.166,0.125},{"W_fabric_0_d8402c",-1.350,3.363,-0.886,0.139,0.122,0.126},{"W_dark_0_565a60",-1.350,2.780,-0.622,0.633,0.123,0.064},{"W_carbon_0_666b72",-1.350,2.524,-0.572,1.266,0.575,0.307},{"R_glove_1_b5463c",-0.519,2.998,-0.306,0.236,0.194,0.168},{"R_fabric_1_6e7278",-0.528,2.631,0.341,0.360,0.867,1.306},{"L_glove_1_b5463c",-2.181,2.998,-0.306,0.236,0.194,0.168},{"L_fabric_1_6e7278",-2.167,2.631,0.342,0.363,0.867,1.306},{"C_soft_1_717479",0.000,2.790,0.975,5.426,3.973,5.655},{"C_script_0_c2c6cc",1.309,3.023,-1.096,0.499,0.096,0.043},{"C_screen_0_101418",0.000,3.390,-1.064,1.018,0.358,0.171},{"C_paint_1_808890",-0.015,3.515,-0.262,7.597,0.446,0.435},{"C_mirror_1_98acbe",-0.017,3.769,1.709,7.466,0.844,4.108},{"C_metal_1_c2c6cc",-0.276,2.479,0.638,3.548,2.919,6.856},{"C_metal_0_c2c6cc",0.000,2.543,-0.002,5.237,2.149,4.211},{"C_light_1_fff1d8",0.000,4.305,0.441,0.570,0.049,0.146},{"C_light_0_ff5a3c",0.000,2.868,-0.002,5.236,0.056,4.211},{"C_leather_1_784442",0.001,2.946,2.105,4.147,2.512,4.364},{"C_leather_0_924540",0.000,2.218,0.648,5.433,2.999,6.110},{"C_gloss_0_2f3237",0.000,2.461,-0.493,4.774,0.404,1.253},{"C_fabric_1_493c3d",0.000,2.437,0.198,5.133,3.266,7.010},{"C_dark_1_2d2f33",-0.017,2.886,0.535,7.525,2.964,7.504},{"C_dark_0_34373b",0.000,2.561,-0.899,4.992,2.081,2.565},{"C_carbon_0_656a71",0.000,2.710,-0.002,5.233,0.938,4.210}},
["cab_rampart"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_9ba1a9",-1.380,2.977,-1.692,1.326,0.664,0.350},{"W_leather_0_4a4d53",-1.380,3.246,-1.797,1.460,1.308,0.655},{"W_glove_1_5a4030",-1.380,3.397,-1.744,1.871,0.456,0.637},{"W_gloss_0_303338",-1.380,3.231,-1.759,0.679,0.164,0.129},{"W_dark_0_565a60",-1.380,3.238,-1.763,0.653,0.122,0.068},{"R_glove_1_3e2c21",-0.521,3.472,-1.458,0.236,0.194,0.169},{"R_fabric_1_7a2f28",-0.559,3.100,-0.814,0.360,0.875,1.301},{"L_glove_1_3e2c21",-2.239,3.472,-1.458,0.236,0.194,0.169},{"L_fabric_1_7a2f28",-2.198,3.100,-0.813,0.368,0.875,1.304},{"C_soft_1_797b80",0.000,3.033,-0.092,5.799,4.400,5.508},{"C_script_0_c6cacf",1.394,3.390,-2.237,0.459,0.096,0.040},{"C_screen_0_101418",0.000,3.757,-2.205,0.919,0.338,0.156},{"C_paint_1_808890",0.014,3.705,-1.103,7.659,0.494,0.428},{"C_mirror_1_94a8ba",0.012,4.170,0.452,7.524,1.315,4.340},{"C_metal_1_c6cacf",-0.276,2.721,-0.503,3.608,3.347,6.856},{"C_metal_0_a8adb4",0.000,2.736,-1.143,5.659,2.477,4.211},{"C_light_1_fff1d8",0.000,4.702,-0.950,0.570,0.049,0.146},{"C_leather_1_6b5446",0.030,3.442,0.964,4.264,2.592,4.364},{"C_leather_0_725747",0.000,2.341,-0.582,5.926,3.188,6.287},{"C_gloss_0_2f3237",0.000,2.841,-1.634,5.398,0.377,1.253},{"C_fabric_1_4a4b4f",0.000,2.650,-0.943,5.623,3.635,7.010},{"C_dark_1_2d2f33",0.012,3.084,-0.606,7.583,3.303,7.504},{"C_dark_0_323539",0.000,2.754,-2.135,5.441,2.408,2.756}},
["cab_ironvale"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_wood_0_9a5b2c",-1.330,2.635,-1.245,1.445,1.327,0.626},{"W_metal_0_d3d5d8",-1.330,2.368,-1.153,1.360,0.729,0.385},{"W_leather_0_3a3a3b",-1.330,2.612,-1.270,0.260,0.275,0.236},{"W_glove_1_a4703f",-1.330,2.809,-1.186,1.910,0.426,0.605},{"W_gloss_0_3a3e45",-1.330,2.657,-1.170,0.141,0.129,0.057},{"W_dark_0_26282b",-1.329,2.390,-1.148,1.146,0.564,0.261},{"R_glove_1_7c522c",-0.452,2.883,-0.917,0.236,0.194,0.170},{"R_fabric_1_55606a",-0.507,2.510,-0.274,0.366,0.877,1.300},{"L_glove_1_7c522c",-2.208,2.883,-0.917,0.236,0.194,0.170},{"L_fabric_1_55606a",-2.150,2.510,-0.272,0.375,0.877,1.303},{"C_wood_0_8a5228",0.000,2.589,-0.600,5.367,1.129,4.210},{"C_soft_1_a0998c",0.000,2.682,0.550,5.712,3.917,5.311},{"C_script_0_d3d5d8",1.341,2.857,-1.694,0.548,0.096,0.040},{"C_paint_1_808890",-0.001,3.092,-1.165,7.522,0.590,0.417},{"C_mirror_1_95a9bb",-0.003,3.433,0.975,7.392,1.163,4.381},{"C_metal_1_d3d5d8",-1.395,1.196,-3.136,1.270,0.515,0.503},{"C_metal_0_d3d5d8",0.000,2.256,-0.600,5.364,1.735,4.210},{"C_light_1_fff1d8",0.000,4.192,-0.457,0.570,0.049,0.146},{"C_leather_1_884e2d",0.000,2.887,1.507,4.104,2.667,4.364},{"C_leather_0_7c5239",0.000,1.964,0.050,5.717,2.653,6.110},{"C_gloss_0_7a7976",0.000,2.468,-0.830,5.169,0.418,0.730},{"C_fabric_1_5a473a",0.000,2.366,-0.400,5.414,3.287,7.010},{"C_dark_1_2d2f33",-0.003,2.740,-0.063,7.451,2.911,7.504},{"C_dark_0_33353a",0.000,2.307,-1.312,5.166,1.734,2.196}},
["cab_valor"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_wood_0_8e4e26",-1.220,2.510,0.109,1.383,1.297,0.536},{"W_metal_0_d8dadd",-1.220,2.247,0.184,1.306,0.705,0.329},{"W_leather_0_35332f",-1.220,2.488,0.085,0.220,0.239,0.219},{"W_glove_1_b98852",-1.220,2.682,0.182,1.851,0.423,0.601},{"W_gloss_0_3a3e45",-1.220,2.528,0.185,0.132,0.123,0.047},{"W_dark_0_26282b",-1.219,2.259,0.189,1.102,0.534,0.224},{"R_glove_1_8a6238",-0.371,2.735,0.453,0.236,0.194,0.168},{"R_fabric_1_d8d2c4",-0.399,2.368,1.100,0.360,0.866,1.305},{"L_glove_1_8a6238",-2.069,2.735,0.453,0.236,0.194,0.168},{"L_fabric_1_d8d2c4",-2.037,2.368,1.101,0.366,0.866,1.307},{"C_soft_1_a1998c",0.000,2.666,2.153,5.025,3.699,4.813},{"C_script_0_d8dadd",1.213,2.721,-0.339,0.439,0.097,0.037},{"C_paint_1_808890",0.001,3.450,1.193,6.510,0.450,0.433},{"C_mirror_1_96aabc",-0.001,3.583,2.471,6.318,0.686,4.096},{"C_metal_1_d8dadd",-1.285,1.289,-1.782,1.270,0.515,0.503},{"C_metal_0_bdc0c5",0.000,2.259,0.755,4.892,1.555,4.210},{"C_light_1_fff1d8",0.000,4.084,1.198,0.570,0.049,0.146},{"C_leather_1_a7684c",0.000,2.737,1.923,3.884,2.535,2.488},{"C_leather_0_968064",0.000,1.996,1.404,5.091,2.529,6.110},{"C_gloss_0_2e3136",0.000,2.230,0.679,4.569,0.026,0.420},{"C_fabric_1_753e33",0.000,2.323,0.954,4.787,3.013,7.010},{"C_dark_1_2d2f33",-0.001,2.656,0.353,6.378,2.894,5.628},{"C_dark_0_33353a",0.000,2.334,-0.010,4.657,1.600,2.299}},
["cab_kanzo"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_9da3ab",-1.280,2.506,-1.589,1.266,0.634,0.336},{"W_leather_0_474a50",-1.280,2.761,-1.688,1.384,1.234,0.612},{"W_glove_1_34373c",-1.280,2.904,-1.627,1.812,0.448,0.628},{"W_gloss_0_303338",-1.280,2.745,-1.649,0.659,0.164,0.129},{"W_fabric_0_c8362e",-1.280,3.324,-1.938,0.138,0.113,0.118},{"W_dark_0_565a60",-1.280,2.751,-1.653,0.633,0.122,0.068},{"R_glove_1_b23a34",-0.449,2.980,-1.346,0.236,0.194,0.168},{"R_fabric_1_6b7078",-0.457,2.609,-0.700,0.360,0.872,1.304},{"L_glove_1_b23a34",-2.111,2.980,-1.346,0.236,0.194,0.168},{"L_fabric_1_6b7078",-2.097,2.609,-0.699,0.363,0.872,1.304},{"C_soft_1_84878a",0.000,2.715,-0.086,5.476,4.062,5.715},{"C_script_0_c3c7cc",1.313,2.881,-2.127,0.651,0.096,0.049},{"C_screen_0_101418",0.000,3.248,-2.095,0.859,0.358,0.152},{"C_paint_1_808890",0.040,3.292,-1.777,6.872,0.446,0.497},{"C_mirror_1_93a7b9",0.038,3.808,0.481,6.743,1.369,4.501},{"C_metal_1_c3c7cc",-0.276,2.404,-0.393,3.408,3.009,6.856},{"C_metal_0_a7acb3",0.000,2.412,-1.033,5.253,2.127,4.210},{"C_light_1_fff1d8",0.000,4.429,-0.590,0.570,0.049,0.146},{"C_leather_1_474a50",1.691,4.408,-0.038,0.155,0.298,0.679},{"C_leather_0_66686f",0.000,2.010,-0.391,5.488,2.822,6.126},{"C_gloss_0_2f3237",0.000,2.406,-1.525,4.939,0.229,1.253},{"C_fabric_1_685255",0.000,2.512,-0.541,5.167,3.656,7.594},{"C_dark_1_2d2f33",0.038,2.858,-0.496,6.802,3.148,7.504},{"C_dark_0_333539",0.000,2.430,-1.945,5.006,2.058,2.594}},
["cab_braunhof"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_50545a",-1.240,2.304,-1.338,1.186,0.620,0.204},{"W_leather_0_3a3d42",-1.240,2.510,-1.401,0.300,0.303,0.221},{"W_glove_1_c03a30",-1.240,2.691,-1.287,1.734,0.431,0.614},{"W_gloss_0_3a3e45",-1.240,2.534,-1.298,0.141,0.137,0.034},{"W_fabric_0_4f5152",-1.240,2.551,-1.384,1.304,1.222,0.392},{"W_dark_0_26282b",-1.239,2.311,-1.323,0.996,0.474,0.126},{"R_glove_1_e8e8e8",-0.447,2.696,-1.003,0.236,0.194,0.171},{"R_fabric_1_3a5a96",-0.417,2.311,-0.364,0.366,0.896,1.295},{"L_glove_1_e8e8e8",-2.033,2.696,-1.003,0.236,0.194,0.171},{"L_fabric_1_3a5a96",-2.059,2.311,-0.365,0.360,0.896,1.293},{"C_soft_1_83878e",0.000,2.559,0.227,5.028,3.783,5.696},{"C_script_0_c2c6cc",1.207,2.639,-1.824,0.582,0.096,0.048},{"C_paint_1_808890",0.001,2.995,-1.277,6.136,0.350,0.385},{"C_mirror_1_93a7b9",-0.003,3.419,0.917,6.003,1.089,4.235},{"C_metal_1_c2c6cc",-1.305,1.141,-3.266,1.270,0.515,0.503},{"C_metal_0_c4c7cd",0.000,2.127,-1.327,4.656,1.588,1.227},{"C_leather_0_888d94",0.000,1.869,-0.080,5.022,2.403,6.110},{"C_gloss_1_e4e7ea",0.000,2.403,0.258,4.710,3.559,4.729},{"C_gloss_0_a6a8af",0.000,1.730,0.024,4.598,2.153,3.703},{"C_fabric_1_7a7e8b",0.000,2.285,-0.530,4.820,3.234,7.010},{"C_fabric_0_5f636b",0.000,2.817,-0.888,5.119,0.287,4.525},{"C_dark_1_2f3236",-0.003,2.648,-1.250,6.062,2.761,5.390},{"C_dark_0_35383c",0.000,2.148,-1.967,4.648,1.526,1.943},{"C_carbon_1_4a4d54",0.000,2.214,0.439,3.924,2.139,2.488},{"C_carbon_0_6a6f77",0.000,2.559,-0.730,4.867,0.647,4.210}},
["cab_aervelto"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d5dadf",-1.299,2.805,-1.388,0.138,0.136,0.067},{"W_leather_0_66727f",-1.300,2.735,-1.429,1.428,0.845,0.375},{"W_glove_1_d8dbde",-1.300,2.961,-1.382,1.875,0.439,0.617},{"W_gloss_0_464f58",-1.300,2.797,-1.444,1.311,0.167,0.170},{"W_dark_0_565a60",-1.300,2.803,-1.424,0.733,0.124,0.061},{"R_glove_1_a9b0b6",-0.439,3.011,-1.102,0.236,0.194,0.168},{"R_fabric_1_4e5a66",-0.481,2.646,-0.454,0.360,0.862,1.306},{"L_glove_1_a9b0b6",-2.161,3.011,-1.102,0.236,0.194,0.168},{"L_fabric_1_4e5a66",-2.117,2.646,-0.452,0.369,0.862,1.309},{"C_soft_1_b1b8be",0.000,2.790,-0.042,5.536,4.019,6.084},{"C_script_0_d5dadf",1.332,2.953,-1.892,0.709,0.095,0.056},{"C_screen_0_101418",0.180,3.326,-1.862,1.490,0.457,0.298},{"C_paint_1_808890",0.003,3.056,-2.640,7.371,0.372,0.442},{"C_mirror_1_93a7b9",-0.004,3.628,0.170,7.221,1.402,5.581},{"C_metal_1_d5dadf",-0.276,2.479,-0.165,3.448,2.966,6.856},{"C_metal_0_d5dadf",0.000,2.459,-0.805,5.321,2.027,4.211},{"C_light_1_fff1d8",0.000,4.470,-0.362,0.570,0.049,0.146},{"C_light_0_58d8ff",0.000,2.724,-0.805,5.319,0.315,4.211},{"C_leather_1_a5afb9",0.000,3.035,1.302,4.044,2.643,4.364},{"C_leather_0_bec4ca",0.000,1.993,-0.458,5.625,2.596,6.715},{"C_gloss_0_2e3136",0.000,2.299,-0.880,4.983,0.026,0.420},{"C_fabric_1_77828d",0.000,2.410,-0.605,5.370,3.259,7.010},{"C_fabric_0_a9b6c0",0.000,2.579,-0.805,5.316,1.015,4.210},{"C_dark_1_2d2f33",-0.004,2.943,-0.268,7.281,3.125,7.504},{"C_dark_0_303236",0.000,2.537,-2.011,5.060,2.079,3.183},{"C_crystal_0_dcebf5",-0.100,2.294,-1.325,0.210,0.191,0.214}},
["cab_serafina"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d9c08a",-1.099,2.518,-2.091,0.138,0.138,0.061},{"W_leather_0_3f7a5c",-1.100,2.490,-2.177,0.320,0.282,0.232},{"W_glove_1_3a3d41",-1.100,2.673,-2.077,1.734,0.438,0.623},{"W_gloss_0_303338",-1.100,2.513,-2.123,0.619,0.169,0.115},{"W_fabric_0_515456",-1.100,2.545,-2.167,1.308,1.191,0.447},{"W_dark_0_565a60",-1.100,2.518,-2.128,0.593,0.125,0.055},{"W_carbon_0_6a6f76",-1.100,2.317,-2.108,1.188,0.650,0.256},{"R_glove_1_3f7a5c",-0.307,2.699,-1.792,0.236,0.194,0.166},{"R_fabric_1_d8d4ca",-0.276,2.343,-1.138,0.366,0.847,1.314},{"L_glove_1_3f7a5c",-1.893,2.699,-1.792,0.236,0.194,0.166},{"L_fabric_1_d8d4ca",-1.920,2.343,-1.139,0.360,0.847,1.313},{"C_soft_1_52565a",0.000,2.668,0.476,5.408,3.696,3.641},{"C_script_0_d9c08a",1.296,2.661,-2.603,0.535,0.079,0.041},{"C_screen_0_101418",0.000,2.448,-2.476,0.757,0.673,0.288},{"C_paint_1_808890",0.000,3.186,-1.184,7.599,0.391,0.459},{"C_mirror_1_96aabc",-0.001,3.471,0.191,7.418,0.850,4.130},{"C_metal_1_d9c08a",-1.165,1.292,-4.045,1.270,0.515,0.503},{"C_metal_0_d9c08b",0.000,2.269,-1.508,5.539,1.569,4.211},{"C_light_1_fff1d8",0.000,3.971,-1.116,0.570,0.049,0.146},{"C_light_0_5fe0a0",0.000,2.492,-1.509,5.433,0.084,4.211},{"C_leather_1_7d9c81",0.000,2.477,-0.340,3.644,2.014,2.488},{"C_leather_0_708373",0.000,2.101,-0.859,5.681,2.733,6.110},{"C_gloss_0_2e3136",0.000,2.180,-1.584,5.351,0.026,0.420},{"C_fabric_1_5c6064",0.000,2.601,-1.309,5.591,3.562,7.010},{"C_fabric_0_4c5054",0.000,2.914,-1.714,5.892,0.421,4.620},{"C_dark_1_2f3236",-0.001,2.729,-2.029,7.478,2.618,5.390},{"C_dark_0_303236",0.000,2.265,-2.468,4.956,1.456,2.688},{"C_carbon_1_2c2e32",0.000,2.279,-0.340,3.644,2.139,2.488},{"C_carbon_0_696e75",0.000,2.545,-1.509,5.542,1.003,4.210}},
["cab_maywald"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_dcdde0",-1.420,3.713,-2.111,1.344,0.697,0.406},{"W_leather_0_5a3a2a",-1.420,3.978,-2.231,1.460,1.310,0.723},{"W_glove_1_6a4a34",-1.420,4.144,-2.191,1.891,0.449,0.626},{"W_gloss_0_303338",-1.420,3.981,-2.202,0.739,0.161,0.134},{"W_dark_0_565a60",-1.420,3.989,-2.206,0.713,0.120,0.073},{"R_glove_1_4e3425",-0.552,4.240,-1.915,0.236,0.194,0.170},{"R_fabric_1_2e3036",-0.599,3.864,-1.273,0.360,0.882,1.298},{"L_glove_1_4e3425",-2.288,4.240,-1.915,0.236,0.194,0.170},{"L_fabric_1_2e3036",-2.240,3.864,-1.272,0.371,0.882,1.301},{"C_wood_0_6a4230",0.000,3.767,-1.585,5.427,0.837,4.210},{"C_star_1_dce8ff",-0.007,6.017,0.550,3.628,0.388,3.107},{"C_soft_1_a0958a",0.000,3.846,-0.806,5.607,4.759,6.052},{"C_script_0_dcdde0",1.362,4.030,-2.679,0.406,0.068,0.032},{"C_screen_0_101418",0.120,4.438,-2.642,1.440,0.418,0.285},{"C_paint_1_808890",-0.010,4.214,-2.326,7.299,0.949,0.443},{"C_mirror_1_93a7b9",-0.011,4.900,-0.061,7.172,2.211,4.482},{"C_metal_1_dcdde0",-0.276,3.413,-0.945,3.688,3.462,6.856},{"C_metal_0_dcdde0",0.000,3.287,-1.585,5.431,2.312,4.210},{"C_light_1_fff1d8",0.000,5.782,-1.242,0.570,0.049,0.146},{"C_light_0_ffcf90",0.000,3.848,-1.585,5.430,0.112,4.210},{"C_leather_1_a08a77",0.000,4.389,0.522,4.284,2.986,4.364},{"C_leather_0_c0b29e",0.000,2.955,-1.089,5.650,3.148,6.419},{"C_gloss_0_2f3237",0.000,3.517,-2.076,5.125,0.307,1.253},{"C_fabric_1_6a5749",0.000,3.542,-1.385,5.343,4.150,7.010},{"C_dark_1_2d2f33",-0.011,3.927,-1.048,7.231,3.721,7.504},{"C_dark_0_36393d",0.000,3.427,-2.618,5.220,2.485,2.937}},
["cab_hai"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_b9bdc3",-1.340,3.027,-1.092,1.284,0.640,0.311},{"W_leather_0_3e4147",-1.340,3.244,-1.187,0.400,0.313,0.253},{"W_glove_1_2f3135",-1.340,3.436,-1.104,1.832,0.444,0.626},{"W_gloss_0_303338",-1.340,3.270,-1.135,0.699,0.166,0.123},{"W_fabric_0_434146",-1.340,3.299,-1.179,1.404,1.260,0.553},{"W_dark_0_565a60",-1.340,3.276,-1.140,0.673,0.123,0.062},{"R_glove_1_9e2f2a",-0.500,3.490,-0.821,0.236,0.194,0.168},{"R_fabric_1_3a3d43",-0.518,3.124,-0.173,0.360,0.865,1.306},{"L_glove_1_9e2f2a",-2.180,3.490,-0.821,0.236,0.194,0.168},{"L_fabric_1_3a3d43",-2.157,3.124,-0.172,0.365,0.865,1.307},{"C_soft_1_7f8186",0.000,3.015,0.308,5.663,4.516,5.954},{"C_script_0_c9ccd1",1.375,3.438,-1.614,0.485,0.068,0.035},{"C_screen_0_101418",0.020,3.825,-1.577,1.292,0.398,0.258},{"C_paint_1_808890",-0.001,3.825,-1.190,7.141,0.518,0.398},{"C_mirror_1_93a7b9",-0.004,4.231,1.060,7.010,1.220,4.371},{"C_metal_1_c9ccd1",-0.276,2.703,0.120,3.528,3.462,6.856},{"C_metal_0_c9ccd1",0.000,2.577,-0.542,5.479,2.312,4.165},{"C_light_1_fff1d8",0.000,4.833,-0.127,0.570,0.049,0.146},{"C_light_0_ff4a3c",0.000,3.267,-0.542,5.477,0.089,4.165},{"C_leather_1_6b3637",0.000,3.505,1.587,4.124,2.638,4.364},{"C_leather_0_743636",0.000,2.293,0.074,5.709,3.243,6.222},{"C_gloss_0_2f3237",0.000,2.867,-1.011,5.187,0.423,1.253},{"C_fabric_1_494b4f",0.000,2.703,-0.320,5.405,3.893,7.010},{"C_dark_1_2c2f33",-0.003,3.112,0.017,7.069,3.510,7.504},{"C_dark_0_323438",0.000,2.760,-1.455,5.274,2.573,2.741},{"C_carbon_0_5a5f66",0.000,3.115,-0.542,5.475,0.957,4.165}},
["cab_sonder"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_d8dade",-1.400,2.802,-2.107,1.346,0.674,0.366},{"W_leather_0_5e4434",-1.400,3.073,-2.219,1.447,1.293,0.657},{"W_glove_1_7a5a40",-1.400,3.227,-2.161,1.891,0.440,0.617},{"W_gloss_0_303338",-1.400,3.061,-2.182,0.679,0.163,0.131},{"W_dark_0_565a60",-1.400,3.068,-2.187,0.653,0.121,0.070},{"R_glove_1_5c4330",-0.532,3.309,-1.887,0.236,0.194,0.170},{"R_fabric_1_34363c",-0.579,2.935,-1.244,0.360,0.878,1.300},{"L_glove_1_5c4330",-2.268,3.309,-1.887,0.236,0.194,0.170},{"L_fabric_1_34363c",-2.219,2.935,-1.243,0.372,0.878,1.302},{"C_wood_0_5a3a2a",0.000,2.925,-1.566,5.762,1.079,4.210},{"C_star_1_dce8ff",-0.005,4.987,0.839,3.572,0.326,2.576},{"C_soft_1_a38f7d",0.000,2.976,-0.367,5.879,4.366,5.211},{"C_script_0_d8dade",1.454,3.279,-2.660,0.372,0.068,0.028},{"C_screen_0_101418",0.120,3.696,-2.623,1.390,0.378,0.272},{"C_paint_1_808890",0.004,3.783,-1.697,7.353,0.473,0.416},{"C_mirror_1_92a6b8",0.002,4.268,0.097,7.219,1.334,4.204},{"C_metal_1_d8dade",-0.276,2.616,-0.926,3.648,3.216,6.856},{"C_metal_0_d8dade",0.000,2.491,-1.566,5.766,2.065,4.210},{"C_light_1_fff1d8",0.000,4.525,-1.223,0.570,0.049,0.146},{"C_light_0_ffc078",0.000,3.085,-1.566,5.764,0.093,4.210},{"C_leather_1_a87853",0.000,3.428,0.541,4.244,2.904,4.364},{"C_leather_0_bf9167",0.000,2.237,-0.916,5.963,3.059,6.110},{"C_gloss_0_2f3237",0.000,2.659,-2.058,5.407,0.460,1.253},{"C_fabric_1_695142",0.000,2.736,-1.366,5.662,3.886,7.010},{"C_dark_1_2c2f33",0.003,3.066,-1.029,7.278,3.346,7.504},{"C_dark_0_35373b",0.000,2.709,-2.185,5.531,2.398,2.108}},
["cab_kaban"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c9cbce",-1.419,3.205,-1.584,0.167,0.160,0.086},{"W_leather_0_45474c",-1.420,3.188,-1.650,1.495,1.376,0.665},{"W_glove_1_2f3135",-1.420,3.364,-1.599,1.930,0.441,0.619},{"W_gloss_0_3e4147",-1.420,2.911,-1.542,1.390,0.727,0.362},{"R_glove_1_222427",-0.533,3.438,-1.322,0.236,0.194,0.170},{"R_fabric_1_1f2126",-0.593,3.064,-0.680,0.375,0.877,1.299},{"L_glove_1_222427",-2.307,3.438,-1.322,0.236,0.194,0.170},{"L_fabric_1_1f2126",-2.243,3.064,-0.678,0.380,0.877,1.302},{"C_wood_0_7a4628",0.000,3.142,-1.004,5.776,1.128,4.210},{"C_soft_1_77797d",0.000,2.983,-0.022,6.079,4.421,5.647},{"C_script_0_c9cbce",1.458,3.352,-2.097,0.444,0.097,0.036},{"C_paint_1_808890",-0.001,3.665,-1.627,7.309,0.422,0.416},{"C_mirror_1_92a6b8",-0.004,4.197,0.591,7.179,1.381,4.339},{"C_metal_1_c9cbce",-0.276,2.671,-0.364,3.688,3.367,6.856},{"C_metal_0_c9cbce",0.000,2.575,-1.004,5.779,2.274,4.210},{"C_light_1_fff1d8",0.000,4.847,-0.711,0.570,0.049,0.146},{"C_leather_1_4a4c52",0.000,3.540,1.103,4.284,2.867,4.364},{"C_leather_0_494b51",0.000,2.227,-0.354,6.092,3.080,6.110},{"C_gloss_0_2e3136",0.000,2.661,-1.335,5.539,0.152,0.931},{"C_fabric_1_4a4b4f",0.000,2.754,-0.804,5.800,3.962,7.010},{"C_dark_1_2c2f33",-0.003,3.111,-0.467,7.238,3.477,7.504},{"C_dark_0_36383c",0.000,2.571,-1.869,5.568,2.163,2.500}},
["cab_suprema"]={{"REF",0.000,0.000,0.000,0.200,0.200,0.200},{"W_metal_0_c2c6cc",-1.239,2.616,-0.612,0.138,0.135,0.071},{"W_leather_0_3f4248",-1.240,2.635,-0.687,1.392,1.235,0.570},{"W_glove_1_34363b",-1.240,2.769,-0.618,1.812,0.448,0.632},{"W_gloss_0_303338",-1.240,2.606,-0.643,0.659,0.166,0.125},{"W_fabric_0_e8c21e",-1.240,3.194,-0.912,0.139,0.122,0.126},{"W_dark_0_565a60",-1.240,2.612,-0.648,0.633,0.123,0.064},{"W_carbon_0_666b72",-1.240,2.356,-0.598,1.266,0.575,0.307},{"R_glove_1_e8c21e",-0.409,2.830,-0.333,0.236,0.194,0.168},{"R_fabric_1_3a3d44",-0.418,2.462,0.315,0.360,0.867,1.306},{"L_glove_1_e8c21e",-2.071,2.830,-0.333,0.236,0.194,0.168},{"L_fabric_1_3a3d44",-2.057,2.462,0.316,0.363,0.867,1.306},{"C_soft_1_73767c",0.000,2.656,1.005,5.226,3.905,5.543},{"C_script_0_c2c6cc",1.275,2.855,-1.122,0.627,0.096,0.049},{"C_screen_0_101418",0.000,3.222,-1.090,1.018,0.358,0.171},{"C_paint_1_808890",-0.005,3.285,-0.222,6.737,0.424,0.407},{"C_mirror_1_98acbe",-0.008,3.547,1.688,6.604,0.837,4.098},{"C_metal_1_c2c6cc",-0.276,2.345,0.612,3.328,2.851,6.856},{"C_metal_0_c2c6cc",0.000,2.409,-0.028,5.116,2.081,4.211},{"C_light_1_fff1d8",0.000,4.106,0.415,0.570,0.049,0.146},{"C_light_0_ffd23c",0.000,2.674,-0.028,5.114,0.109,4.211},{"C_leather_1_4c5057",0.000,2.831,2.079,3.924,2.619,4.364},{"C_leather_0_55585d",0.000,2.025,0.622,5.311,2.814,6.110},{"C_gloss_0_2f3237",0.000,2.293,-0.520,4.742,0.404,1.253},{"C_fabric_1_45474c",0.000,2.208,0.172,5.011,3.008,7.010},{"C_dark_1_2c2f33",-0.007,2.697,0.509,6.663,2.889,7.504},{"C_dark_0_34373b",0.000,2.427,-0.826,4.875,2.012,2.367},{"C_carbon_0_656a71",0.000,2.537,-0.028,5.111,0.930,4.210}},
}
 end)())do if not shelf:FindFirstChild(name)then
local m=Instance.new("Model")m.Name=name fake+=1
local function add(n,c,s)local p=Instance.new("MeshPart")p.Name=n p.Size=s p.CFrame=CFrame.new(-c.X,c.Y,-c.Z)p.Anchored=true p.Parent=m end
for _,e in ipairs(list)do add(e[1],Vector3.new(e[2],e[3],e[4]),Vector3.new(e[5],e[6],e[7]))end
m.Parent=shelf
end end
report("cabins in the shelf",fake==0 and "all real"or fake.." stand-ins")
local function seen(p)return p:IsDescendantOf(workspace)and p.Transparency<1 and p.LocalTransparencyModifier<1 end
local function wheels() 
local n,what=0,""local c=rig.cabin
if c and c.model and c.model:IsDescendantOf(workspace)then local q=0 for _,k in ipairs(c.turning)do if seen(k.p)then q+=1 end end if q>0 then n+=1 what=what.."cabin "end end
if rig.helm then local q=0 for _,k in ipairs(rig.helm.parts)do if seen(k.part)then q+=1 end end if q>0 then n+=1 what=what.."body "end end
if rig.steer then for _,p in ipairs(rig.steer:GetDescendants())do if p:IsA("BasePart")and seen(p)then n+=1 what=what.."stand-in "break end end end
return n,what
end
local bad,slowest,rows={},0,0
for i,m in ipairs(Motors)do if not m.hidden and not m.street and not m.sourceCabin then
index=i cameraMode=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})flow.protect=flow.time+3 frames(4)
local out_,w1=wheels()local before,was=0,{}for _,k in ipairs(rig.skin.parts)do if seen(k.part)then before+=1 was[k]=true end end
local t0=os.clock()for q=1,60 do render(1/60)end local chase=(os.clock()-t0)/60*1000 task.wait()
cameraMode=3 local t=os.clock()setMode()local build=(os.clock()-t)*1000 frames(6)
local in_,w3=wheels()local c=rig.cabin
t0=os.clock()for q=1,60 do render(1/60)end local cock=(os.clock()-t0)/60*1000 task.wait()
v.speed=120 v.steer=.4 down[Enum.KeyCode.W]=true frames(30)down[Enum.KeyCode.W]=nil
local parts,inEye,texts=0,0,{}local eye=workspace.CurrentCamera.CFrame.Position local body_=rig.body.PrimaryPart.CFrame
if c and c.model then for _,p in ipairs(c.model:GetDescendants())do if p:IsA("BasePart")then parts+=1 end if p:IsA("TextLabel")and p.Text~=""then texts[#texts+1]=p.Text end end end
for _,k in ipairs(rig.skin.parts)do if seen(k.part)and(k.e.cat=="I"or k.e.cat=="N"or k.e.kind=="helm")then inEye+=1 end end
local at=body_:PointToObjectSpace(eye)local off=c and(at-c.eyeAt).Magnitude or -1
local hub=c and c.turning[1]and(body_:ToObjectSpace(c.turning[1].p.CFrame).Position-c.hub).Magnitude or -1 local rest=c and c.turning[1]and(c.turning[1].cf.Position-c.hub).Magnitude or -2
local kept=0 for _,k in ipairs(rig.skin.parts)do if seen(k.part)then kept+=1 end end
cameraMode=1 setMode()frames(3)local back,after=wheels(),0 for _,k in ipairs(rig.skin.parts)do if seen(k.part)then after+=1 end end
local home=c and c.model and c.model.Parent==nil local lost={}for _,k in ipairs(rig.skin.parts)do if was[k]and not seen(k.part)then lost[#lost+1]=k.e.part.Name..(k.gone and "(torn)"or "")..string.format(" T%.2f LTM%.2f",k.part.Transparency,k.part.LocalTransparencyModifier)end end
local mid,nw=Vector3.zero,0 if c then for _,k in ipairs(c.turning)do if k.p.Name:find("metal")or k.p.Name:find("leather")then mid+=k.cf.Position nw+=1 end end end local place_=c and nw>0 and(mid/nw-c.hub).Magnitude or 9
if in_~=1 or out_>1 or back>1 or inEye>0 or not home or after+(v.serial>0 and 9 or 0)<before or math.abs(hub-rest)>.01 or off>.4 or place_>.6 then bad[#bad+1]=m.id end
if cock-chase>slowest then slowest=cock-chase end rows+=1
report(m.id,"wheels out",out_,w1,"cockpit",in_,w3,"back",back,"| cabin parts",parts,"body kept",kept,"of",before,"after",after,"| build ms",string.format("%.1f",build),string.format("frame ms chase %.2f cockpit %.2f",chase,cock),"eye off",string.format("%.2f",off),"wheel from hub",string.format("%.2f",place_),"lost",table.concat(lost,","),"hit",v.serial,"| faces",table.concat(texts," ",1,math.min(#texts,14)))
end end
report("CABIN cars",rows,"with a problem",#bad,table.concat(bad," "),string.format("cockpit costs %.2f ms more at most",slowest))
local lone,none,nst={},{},0
for i,m in ipairs(Motors)do if m.street then nst+=1 index=i cameraMode=3 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})flow.protect=flow.time+3 frames(4)local n,w=wheels()if n~=1 then lone[#lone+1]=m.asset..":"..n end if not rig.cabin and not rig.sourcePanel then none[#none+1]=m.asset end cameraMode=1 setMode()frames(1)if wheels()>1 then lone[#lone+1]=m.asset..":outside"end end end
report("street cars",nst,"not exactly one wheel inside",#lone,table.concat(lone," "),"no cabin",table.concat(none," "))
cameraMode=3 setMode()frames(12)report("near plane",string.format("%.3f",workspace.CurrentCamera.NearPlaneZ),"fov",string.format("%.0f",workspace.CurrentCamera.FieldOfView),"viewport",tostring(workspace.CurrentCamera.ViewportSize))
for i,m in ipairs(Motors)do if m.id=="kanzo"or m.id=="regent"or m.id=="spectra"then index=i cameraMode=3 local C_=module("Cabin")local real=C_.kit C_.kit=function()return nil end spawn()frames(40)local n,w=wheels()report("without a kit",m.id,"wheels",n,w,"old stand-in",rig.steer~=nil)C_.kit=real frames(40)n,w=wheels()report("kit arrives later",m.id,"wheels",n,w)end end
VIEW=Vector2.new(390,844)frames(5)report("portrait fov",math.floor(workspace.CurrentCamera.FieldOfView))VIEW=Vector2.new(1180,820)
index=1 cameraMode=3 spawn()place({x=R.origin-640,y=0,z=1500,yaw=math.pi/2})v.speed=105 v.cool=0 flow.protect=0 down[Enum.KeyCode.W]=true frames(70)down[Enum.KeyCode.W]=nil
report("crash in the cockpit: serial",v.serial,"view now",cameraMode,"cabin away",rig.cabin.model==nil or rig.cabin.model.Parent==nil or cameraMode==3)command("reset")cameraMode=3 setMode()frames(20)report("after repair wheels",wheels())cameraMode=1 setMode()frames(2)
local left=0 for _,d in ipairs(workspace:GetDescendants())do if d.Name=="Cabin"and d:IsA("Model")then left+=1 end end report("cabins left in the world",left)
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
