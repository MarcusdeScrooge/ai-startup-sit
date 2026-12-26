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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpaI7k0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3bM9s-I0aW6!`Y=$@w#OrBGsl^7*IGqexpF+VEhBo?-=r8OERX`v1S{PBDD)*V`yg*PW--3VjHwY<0iqIq@%M9iNuq=XrKv01h1IYr)0uhUz|76f3Gno;w&u9`BCX-5WRd|h`WKcw%;<3QM%!0o$kyZT06FXKBeg9AQ{KQiVtLHwDdah4ckTy%tX2L^wXoSoOVpx_Dv5W~v1<vJ4ArrN!wn`a0rgHMhZFF!j7L`!pXshn@pp&bzPrZYBlz<a|Stu1cws!?hRH;NbZg`OJh(y8xAg#|l-$voYWql<GfN*%wk=*croUwa6WX$)D4-OFt{dvJZAb<f_Kmn6$t458yMz6Dlm^x^PI5_ICdiKp<HlYoa5c`Qu=n5^EDTE-1QLGq>pomf4suHN0$fU(WA;vJ?ZC~$9eL5$<TXOsy&+GtEaaPlrdBs}RdLbYjG-OHXotDaQ7V~Q7ym>kxBoiE5EL*Fsbz(Y!&V1I0hX@ZY<)NYL&qo9ZBopYv;n?W4deQ%fdhfmWnX{#!P{xNIRDBCEL?-6jMMNA95fDIFkbn?@^0;*COW{U;i{}ES^QhZ#0Xd=c8!Cg1;0VpJ!)?F~H39;O14M&^{)mp;hy)4|h)4r|G2Rj!B8V_JB$#(sy6wgr0}_!5KI8chm0w8&4Uvd#DSd{_wWbHK5RpK)&HQ<lT+8slVZwt$;%VLdbKaL)3P4PV#QN4w%((#~?5yXuTDtY|ph5%)pDU(MaD^9mP&j(;ok9k$(;N>%&)J-#<*!EPx)b6s%vu2mdcgu591eDV5a1KBU><V45pXzYUZVpNz-drx0V)z45%g-n0`ZRv92IbY1P8}GqQ(#+4yfL{#>=W|5)dA&u#!Rv%s|mGZ>|~F$#oEo2PA6-+dn87!ueWCD~0=)OGF^{q_*O(6hefEhztRR$8ToEcWSHwK`4nPGWl^>kQqIa{Kw&4r|ry&yOwgCE1tIEyuZ3>-+Jz09OhM;*rUVA`SzYSQ}@Z$Nxc=_dQ6ws1Zy>LK?WG000vk<0S5_=2nZ1*cra_N71#g-Bw#@V2^<z2CWutpc{t>p0B}68fC*TTfC&-D_E2+IS~aHDR?KI;)8>6^-Sg&qd7aeGT?1Icx@8Z!_i~lcZirteqqK8{uxEG8Y_N=ZXYEaF#>!mchbJThU5sTaDbX~;TI18vmiNK>+_mk_dLgcq+CE|KxDIDYTkmeyO8W$<mF>Z8i55;}r9!4xEGG?8SQ4x;Y`EwxZ|U9A=p0i>CEku}EBTd^hUN3=Dj#g9<-7JL89OEv{o3dmagLKE!uxPm32~mVZX2!LS3W26s_sueh~d=E$<%x24OLVc1%8x@sWe$4OSduuvN1Cl(Cl0r8XfCrf6k{uWyjc58PU(jWK@x(5>jd3U+P}Ad`=0emUhYxX@@TJm8^Ed-EA{<;G!_q&zG1^=~5C3RmjD#c_A=w8Nw24S)&tjg5iA_@)XI_HgXrqZJPAp6dliMQbuaeLt_Ry+8&hE<fKgNo{t-8z2oxWhDz4H>a^{>Nu0+4Q5N}*SJ~WtmWOd{nVU*9s#qSQyzY=yqf(+;KHlKwJ(Y5M&jN)WWr%b4PL1MJ$<^p+boU}^USmO_!xQGGojS{EaelYah$v*xHF?|nj`AvNdw8;-`=`tvb93bJ&9CpQG-TP_FFx~@Dz=HmONzx~G8ctHmy&mJ?jeDw(66Pg+IJg`lRL4L$2ESnFXC&TYYjS_b-B&IRm;0&ypYT5Axz&VWL1&M82bdHP>rDqqAT9suNk_u_^(I(IVsCX<>!-4h(+B!euIIL68El^FlR~M+jdHLC+JYB4EecLHq5z%Pzk>K__2!ceLOL95o;AvQ5J6u6f=<Kx+tKRfnMy-Wgz%45bTjg^Z6a@6_r&w1gpfX@)*u|iwH}r<@?BM(n+QKT$itWG8x%-C`|e(6Y-UD%2-uZRsZoR=xMQYQ8ZV3FoW~u5{5nlJqCJrT`te2sxmAg+*Zae(I;HBj=I78CA*8~VpLTv$_$Ch8pJAGt15_-k1I5BT9TVqe2rR>T77yt{d_*35B1bj|8X$GHd)^%%W_!;VwuQQRaH^qm7$=!sF!&lg?iWnQ4(goC1qBuZe=M{{HtD6_dMpYGBI;lre##5B34yY^;h*2>aR*wRVaun6&yUMN7YxTs&O(bj{>u|xY#X}zcN^<<Q_PvuY!ZtdW}F!{lLLja9}02odN^`Jz3@fy(>B?+d!o3IU4V~Ep2<$m8lqkqUSvz5cPO+ROjn!4mfD-1yZm_wB8+CrzCxq%ja@#m0t*5t8z|mC54vKI%RtZ;iNBS{oHS^IUIKS;@;0icX7_G>yO{bVyjG>&Tr<t(#7RMdMfk1fbU_Jvy?tPu~>Tj(ZA?kdzTKmJV+teQhTAc@;xg#)D*gG-PD!B<|uDZw|o1<Yo~Phj<i2&r^jc!bi4GjnnnnnD9n=zitAzkspv6^Zk7@9HrCZFTZ7o$>a?8HeSEAk@s*KY(PFtg*x-g=ALjUK@68BIX{TC#doOaIX#^jg&x6sO&2J%e4N{8B{{6c~>mH0-<8Mpn;Z46{PBoV8ZQQO>gPd+Q^hGY}cfqJ!-QoVy%-MI%<KQ^$0XG{3ZFVi`<Qxz1mJkrg%Bf>}-g4S_^v}m<SU&coi72m?Q>L+PF45uW;-wRW(LDu8-*`AHZNxyCP8nM2Z!=4@_0B|<@i_?!E>RX?)+@lA)1M`(=yH}p_mPr|4#F;eqUzs1a%@>EDhaW#f5-n;DnGw2tGmSOgW1qrbkI*!9qSqPQJ<B|s6L-8x-c*qwo)v*`YyJPl}{VnT`9SGW9PGueKas?g>91bNGI1M1PPbFHkeMQdq($|(Nbwr2ksZk4X4cV8~cQ0W;9H0*AMfi_)o;frIu3!Jf70Z<=_2ifJ4TAVEePyn#o+<lfF>h4YS~VSi0D;`a;>;)Wyaf4-te~EuZz)tntm(Zb~JPKmmjZ4iFkpQ1jlGW_#_eT-Tbd=5K4pS3lmla!hmHdRLg1Cj+WpLxZ(^3s_^NWyxs=9DbbJ8Z{NV%=tN;bpfrUTDo_aid)_FmGd0cD3^jot<wd1A-}B{N9-&mKRdf-+jr^r@1^|Rmq+FQyU*FVf2Zf&c>09m@+vNGawoRdcOhT;bsHS#e6iIw-+bYmg?XH|>*+UP;DCjJl%jv+!eeBdIo}VJ<H@i5&9{!+2fXi;*sE*i8&gbY)|}tFGsSmjT=~^|GuWCNs>WPreHk#`7GKV-b-?&)c_n&hZY}0^W8GkRzFB5Gm!oGUv{N|D1!iRaqmbo7(;DTXMOgTqzoU?0nMCNZNu{u3Ut>iAjOE}iCQ?2k9uyY692J%*vU6{_`Cie%Q%+Est%rvS%Tty`iIGyBd-oWIL)}M~Zh2fGvr$~7>6EVVeEMgiRF2{*s)N3wJf-^1Q(WD6Xs2Rzd5lf;nD3rSjK1j@S56dC*{`UAjfH#^MUMu(YceRDe|W`-iJs|w(yM4<sTfdH-C+SUpZ8(919C2KeklYZ0eNl$$_AJyvZ$u*_u+-KK0TeXLnb$=oOp#aOOpCun+&lW?drV(YdQXcgaBMn*R`<?qD#wY^ahfrGi$DGWL=ZJv-L87E}*0&cXe!V>ZvD}RlKa?VHFrEtK$97Sif5(=h~~!Il5)rXeN#30VQ6NyC|PtRjx^u&Y;mFQTsk$$2>?{CdQP**UDETXb%IUQJAk7AOizK<S+}>A}F&&%o6*5W`P#&E#CF2>xv$a$8$a9>6M35bzaqh7^?HA4ueD?hKxwGJqKy)78TX2&QrBYRl?jM8i;8khQTbOBCvX(k7Vc>LzI!o@R3%1r{g3^BhBga`Fx^xQIA4V5MmUFqr?kBIGpbp=dtU;yFPI9DE-1~{vA_?c)mm9o7OZRwE~yysAQCkRVAYVPyo|F04O37Ph}#RJPm^|lpo~7%hkyd1*BjaWg)4IG7Jm|2nYZG03-l5!P|NvJo?-wGobI&^tC}7UPXM04+zxp{SP(;tHnF>)T!;qyaNuJ8)TyS#HP2C4}OaycC@i5^03D>9Rg^8aic&h++7@GXM<><Oy{Fk2g+yO88YWz3>Ka;O(%WkLnaC?sZRtbfo0nV1^E~-+>|g_FEdd4_5#;Wyry*4^=+_*`?}qO(<|4S%X&xnVfC@AP9y~>11QM;dRsr?fZ)P>{zdlJz~*8NFer2`#Icuq>P2FYX<(wX*G|;J>vATJ7d$}O&KBYD({$bv1gu~atXYFvechwA6ZF`1gB#_L%EfZ-1^77CvEES=QnoeJo6mo_t|3RkgPm?=#tC$j=TS6V@9#+x(#hTVIVC}r-1+{Gds*6Qpfd85ieq0SfB8{?StNJqx|Swv${YUULc&1*5v|82%@C8BtBT09kdGG$rupMcG81l?O_&zs4ta@&oAVGSFINKXOcM&U6osQ?g>&*|*_|t6VnQ|g9#vR~ugg5C6rgj@;#~EGuP!AzD-#4c1cs+7@tTU$y-nBFdDv2x5s<mI^C#EIGkMX0aUsQo(?mW4-D^H_sb+NbO986z*lxR0>lz|@CEb&YIJ#V){(u1S3YeocHO%h<y5Qaj$6QU3^esV^5;#FDFCeYZwK%LcbULSU#5R2U<I#a^is@W1;2{<w6w6wjcnG_}8e3LNfQ{x8oF3w)>rRc~FF)rAJ&F|m484q$`W8<bm~kWTm4FFL{vIn%x_LGqv}_cZ(VMJtgw9PVW?ylwI}*+-R(3twERmJ>#)W4vX=k*ue#b_T1v&FdyX&HJqZN&#!>i{6oA`tVM+4-(-D=r^OemK5B_Cd}T*eUZ5Gb+{JORuHwz<sUgYKnK$8}eYN<!QQV)^$yZh2e<+yI-Ubf<OLu6fGC#VZIq&lk$+9jgfDSBvEX5(-+C?dwoJk+l~I19t0nir(pY?SDgW2sE@_%bkk<vpp9sXLue;H|m_WP?WRH$DD+HPuaGzn3&I5o;j`?Fo_?NGL@dInvcg*AAa2p+Bm7&m32BNldF}$#ydxp82j&{7id10l)5nG)m(+qHN;wNENm$6aQ~@i@KL`9Zu^B+PIy!$ds7gf5Dmo4OTt~C4Vos;6oGvBc9m&p9Ud-Z?ISWz4%tdQ)r`uGTuoC$3*UwOOVqWyzYin={~?>k`A>KZ)pg~;#ikorjj-EG>k}hBRQynzz!~q#VUqPBLSYOi|Ml%bYDdml{LS8Kej^sE*AT#Rk5QEs-e43%!ASHt!o?_YHTs{<CV@>ade1Bk0CL1RkweHi6|~68AJ$y6nHQD{BSnFNtMEVQsZY-^H-RvXqnACo1$#V0jq)Pn=!fyrNf`1EuxfF<bZlCW`zqv=h#P!3ui|M2+;A+?@N)IqhL`rVDqChf6o5L+mQHV|`J)R|<m#_*8Qb%B@W~TCuaLM@7cW;;=GUDIPT&(5Uda}vvmek3DfBK!ON)Z4*W%T4bkWF=XY$grmll7^o^vpd=TKD9vmmUbrjo886(pmw4)@%~M;X0r+sA_RF|D|Q|LRqlvR|ylHa=nQTLbpA9A?2Swvc_UxMJ?7Lj=$WZ4O6vkK+`|A7o31VjPc!EQSIG#4gXk-Hxf2O(YzQnZJ2_A&EQ>XZD!*jk9F!-IbXQW@AF8Yq+E>Dl&Na3FdbdVEe2|E)g*a!CY0E9%imO91)$o%+gtWD2tg21m1iVe+fb+r;eaIQZs5E_T>g?s(?O#YiCNgRSztJXxnBquA3pa<Os0{%JPG3=yLevSAYD9TZOFQ)E5Q_-y<#Q*R`Sp^LJ>_&YZ5{gL>2N{OmEL0CDO8Cci_SSmGeO1KzpiEf*>f+xubi5kxxS-?pJp_yaahn8<V3Z$|jjA&c;%822y)m^4nyjO^+ONcu%3bQKVVgko*F$girr6eB6i_PBrimPP|((foNC%))?s2<@~S|AbY|EN$3!;Dvc-{>c?p#%(77-Q>nnqUlEFyX%fJNPIW0h3k_<b4`S3cu$_Bc2V@56BSDa`d=23)rgJRNoktT9b;^g+!3$F@T==wp8pCAl+)<5TLS)iV*~1aP<MC2Df$|unixM7NR|u_6<DPs)&4|sNr=#Kn)g_psJ{+~@nmY!v}1%gbZ@LZqwfqG9VeM=X_uys>-5vw(#;Ga!mT|3BQb9irWu^jqVHQrx>UrgM`&bnaf0$#*oQS=MjrutTFxO{wuNIskyR6g5k_u@wv_RUc7;aHuSuWy4;-LVD+GGL8#0<^GK1~FIE_ZrT9hrtxI;XnAbHe^d@U_{2N3VsE90d)+87=jp2sg`CQB$i=R7+5Ea@jjAYx9-aDa&h<J8JDj}S-)L-+$dic1N{U4Bc`d-XeYEt5RT&C@*#oJaVRfp(=99rsFv8&j5cNlG59ARb@#kF0y4I<qBpFxIz2{O!9Cy0&i6;E-akGN--TX>+gM84$n5Ra`=Q`c5MiRnJRmp%<>SZ4fx0ex#90l+rU9wa+2!tyIp1+)k4XV!uhS%6B}T1tswHL#VSK04+hth33;@py3xhKsiz_P3J58KBy#IWW~hr?@S<5n`3Y4``h^YtfA$fw|rX_5d7?<Li%Np`Z1p!-=f2fK~$vyWs}%|-%Q^eb|R?qed*JyC|?i`n!%oto2TU-8NV9VpXivLo$t(^6M%cS6%oArCE1Eo8XM228}EN!OnG@AVIOv6l#i$^ZSkFIFH4GtMPMyd1Dc4H7k3>v5oCPl9{=?O2OD1*ib4=7?@X@=x4~<VVB3Sr?t01nuKx(-)H#B$zLpA;m}3}CV6z`sZca?ErnNo{-A8wD`s7ubiH=7OSYxNitkSZF00{q2imn8%Ca5fIx3G5GzB{Q>qsd2Hit;pn>4i-Pn*_U4vyf^HanF({_;X$LXM?>-3SEJ}Dg=<dXtv~eE0xb9QAS1d381LboP?uTuzhTEq_bc&F=n0qN`g)Z(%6~fqZ8Nv8KzXg8-k{Aazm1Sf1Xk#3Zj;{Ar?bAP#cVW@F9^&CV&Ta*#iYuPNHu~fYW%8CeG4|@s{Lf>4K?@KmCZ>!Xq1ZmeB8%3Z|t0biWeb05}SlfJ1?>jVz?y(W87#zS4b{M5laJIxe)gzVp!h&Xob6FsMp}W{Bb*iQbV`=AtroAg}naVp<~T7M;++qjS(dg;V2>!ue|8!YCf4u|1TIg>^=59fk~h-6@l=P6O#N{8K17DvwshtwnR%uaffK1{3zdYQ&6_rnM<2&cDhzWdF)4ymQ}+T6ocdTa!Ko4n=npnvXiOOW;x|^PwC#ohnAApYJ81;tJteN-!@SWpWz<o`1ixp2E7vg=3~~BFw?8dRo4FoD8%oIboI0UPy`Q051T3z#`^oR5T)@|F%@_+>T;lHB7eYRDXMDhGJ#@3V1_Nz4@SNgy_1aAkH?WO+=DMxisjttFo=Q)V2#+zz<*cG|p58f*|QHZnkb5&g<atU^Ok(5eC&$wBD5#S1z8E&_<+aycE-9=64Wc>oFDV>WY^Kk0$=HCA=|dh^5axH>iy0`+_N&mbGCemAuHlZUlv~O%(efz{2$;rHqXJQaOnSbWWsnt8k&`TOg<5u+3MA_;l+v-Bv+d_VKZs8cNfV@~)G7*F-=l0{mIQQG_vsYEB_XVp0bW<)9G}37v=>5Q&_M`MM1k7?_FRX&oXU_pT$tb8%gPf@l0vs3dE8cFrtmVrWK)$V8M6Xq|iglxmGkmw_bXfX;#)UQ;ON1Jf@)C}a5(srO6kDK}qa-_Ujyt{ALg)Uk|nz~RS2fg@+ARe|w%KfK3iEmfK^Le^T2e-M8EfV<=x_y(2yEeQ8gYqw|qp;2g)JCMv8iuY#YMaDu5fP6*z%9i0MXocI%q?S#dc>oHDTUpR;7+3W`cuUcYPqFb&!UDy<{Wx*X0<=;#i^8coMsF6}q^ONcJhhLFu@B?Bl8kz=yUDq{@tFu{geTLEa(^@Bl5$x*5^qg_bLg0TL^7~ApnvqeQ>|tO6M@(O;RB`cj?INehbFO6{>pq13xVgODzPwgE_r||z%yZOs4{`(MV)_LOllL=qQ@)E4ydApmx|;B!df997IB&-5<B-}XS&IbNXy3v!Djja!?*4j<7g#O0cvTYxc5qv0B}des9Aua6-~;1FUy*&zW2C)lRLXo2o7k(rk3A4RTULzA6<;8{w&uJ4K%|IO*IT)&aD)s3XNis)edMn-E)aY>#@k}@IXw{*LR~xC+TmViTBPKe>G-6-ud>ddJs=mS5kwIVo4iJ&=4`X!qU$W@bL3iD1q2ODffjIo1)s+yU8ek?0Iqlmh#D^qP?ibt%?94gMzeRjoF<_2i%X%fZ4ZPU0QGoK&ZJD$MK#npu<tde0Q1xt9`5Q0>W4HiDC$kM+JP(h9im&4b@kWU^UA<S{%G5S_nEk3+#-*R5V|(^46pWYz3i)h#EeVL&1)CX&M|loSeniPWC*rS8~Ow=}u5128o9%`fEb6!LS(Nu|abXwhzl5R_GPbl9PYUtaFP9jZGR{+mTFsD?Z?p<58PiIzSGwcgFJs7A^kgpKwAcJs?aT$h2!=I6-m86tQ_`8GsLZ?I4yp2z+IUo>&KTEO_(HEhLG6yqSUByKBe`c9gICSI3vAykJ`KXZ@)1T-ny>>V(H#U1nrh*ue(w<RNd$n7O%2z_J)Rq@&i{;Lb6zJZ&$J^IAx%mqKrKFptCpz6*Z>f{X%o!WDY#iq(Kj<W?jEMMRX-Mp@s%(-hpstlY%uQZ}-mn4M!{036z00QQD+L}?D#7)JtHd!jo9`b&V6^w267+vonp-poG@Z31W`a@gs&bE0;G<upSov?EWx)G`a!8y1x+b@1kCY^#5n;gGx6_-^4Fh4)Ki2GC*HWndlCp)y)tEDAwya3okl5@@!h9yz=9^5NT^{N!whiIxN7?MnYctw5uxgHkhNr-KT$WCLO;VvYD9*s6<gVWO#j=V!FaY-kY(Qh#yHfDc<Lifw{HlXaSxB^vWS>kH;LaP#%EQ=$dWS1e9jKVHI^%!!3-KpEV04})8Ja_Rm-!Z0*{%u@dCXtG|GN6MTFzy+E<aerP57L5_GwMH)W<0ym?LfZ0>&mn_`G}A)AOAQ*onW${DN{g=WCy1qxb0lrFtWFmT18*I?ELpH$9Ssq@Fa{O~rz@n8Ov6{HVI?b%Xs=*TH^ExpJMDpZlC~~FyBKaqV{=qOOfHV`#*Ugt*cir|Bg|76(gX#}7pG0PrmQ<`;m~v+tU-qtZi2e5v8va3A$gV>dt!X^ZmD4P$DH?2F4zSGKDx-+C#?a}MI7;bS_`yDIU#fkNQiv=W;gZ}vagmPALP0TXQCIoRxmq`qmgBpow%+TTgBiZxfYmO9l)7fR+zU2DL*$3<6yJ>qwyA^R^rj*HQw88!P?yfx1ng%(?RS|fyC+kg&->@RAr!DsOZ#;d}olehq%p4o2ve-dsPF?jK}XaoiVjRz(nA=@&kt^A*4-KkU&{}45w#jsQITTqo3NRhZfiy_F(dA$tEprKTiWr=%o^p-ozMaT;+1Ai&J9o%nm8=`A!AS=#e5_)c#Me)flem5yx?9&CsrHO`QNDyt30QvrnEk*Qk&s0DKU)fDuJ=+PITr4O)npY!B6O@!m$iYr^~aeX-!B@C$S94F}pH$+TijLepODjrD`Bl<A5CE`i&V9?<En!Qhk5V^;F`oL&9$tdLq%jzE<0>GPW*DWV?~y^rj9@en(7k8fW8_@IT;UnlEbO?wRROvs`+7#Qs^+jj_x^>2JiPLUC0ZpV1a_2uBkoor&tebH~cK)_-6;6DNYqOru%$wn5tYc6Zd42o~X-b9|*fwGVQEja3*<`_-R$Gt61TJRAmdozfOSa1tHnfc3XEkAb&Ka8l>#ZagVUB$PtNh&<?HUSCZ(cHpuJg0C{IFhrEJ@{!R)Rt7`pubm6)ItSzHnnFiCSdQ~0+-&Yw?vahRJbivi{?u5$upP8tFs!KS*lj=Ih2EFL>ra*0+J6^-(>GK28NqVEsq9Y3VDpZFh7OgfC?tNZ1+jJHwA9deQohx-DG}@VTmIbREvg=a+FIH&+0TOrMZpU=cH!jWK~5R0U;hlBnoL&>az_&2}`E9&WM1K)MiT*zX%ow0)rl;fIT#F|EUiIe?)k{MrjBWV;(?X6PVb!^T@FKc-vJPV34fT{Djjxf7;NM(mtKRaYZ@IzJ$2vfn|N|T<<Uy;LM>Nfebc4BjRZH<{p}={330;d91(j8nQ8A0Mk#aB=yfsSXfUON_P!TZDkY=b9N{?)#Dx+IGgj!PGvzcWf;7tRE>=r?zR8fTCwMiGzoGgBJ}j2h$`Jh5u}-gQ2OkvqnvVU4C$<tkLThnl!9Ontd`?@kxW(Sr&;<`_llda0XL5BfdSC~`h)**EGW&*J6h`6Av;-5ulwro(DbOW-dQRZXaY?+*!Wbny^ug~0P>(H^o*PR+2QgFWZ*pAGUp!S1&{;L&%RHJsDT23`oC`B&~Lg27|Q2P&XZ7G{)u6ue>n+T3M*8yVZ=OG=HzdBEsXy}Ozu7fEnaeVa!6@MGIto=jMvCnB%65h-dM)0D$H^1ybNmPqPUclTxwOND>f-Z8T15U0A$t8QkN4)<reMCgUG-Qe?NxdEynlPJ*uGLL36x7wz=o+3s<S%Ge#o!bq;F#8ec#WS-<tkOxl=)96Ke(bDTLJCU%Po{H+p35B@U8pluL(0zd*tENi$FCErw$P>RXbYElWhx|;A*1{3c_^pY&TO2AoNEZ)-qH=Y9#Yep$gnx&~HrdMwe_pm4+Ds9~_JCEU@Y2m~y&DP9%h7AHli2(whqYv>Lp585AgCh+1=lTLdnGbFXT#?{eQa@mZhpMiaA7PBJ0K;)H`JG5)Iq#)+l@@!GaRO*9t$hIa4?(;|WRjR7=Mm?6rwAhcpQh}m#p#Djp9&R){piynv$o*Nb0+K)K}964xH=WEUd^+HZY`Kc|K+rj?D^S0x-NDw8(Wo;2MX*9^mDnLmZFqPjCvf;<AZon+gK+=or79&Oz+dw2rg28KbX;X(PuH5n^%Ocjy%*zJ?K6djP7l|5fZq57r|2`s94eldh4tS7~cl#XbJ>@S5F@^9|Pg2QcwvPvrI`RzY|GkS-6fau3=1@YfDkw(9{|ZyW=a)RIOV7xEuZt^Lt9gx>z84x<q<UR>^i$w87Ki6#eE{oMg;2uAOu6rrg;LgGcd_@sCwF;nxpoMdv?d!@>!8g}t(<0d1%?z+n)~iQO>J*k#4m=2ST_bJcI^B?F-iNQL2*yqv9=F6+lMD6_preD;_DG67gK06GWiKc$G)$&N1~YD(U85kL1tf^bfe>((kt+lSxq_K{RqmwhDHfP16B6gdBt9H==$e*6osgi+xWDqkcQ0(Z+2hJ@iD4=@2}s)t`o|ChMIqCZOZ2|b}BQrd8vC6FjDuKk*{ap;bq;~A0y=o(DRJi}54@{*sN6OkEs#gr-ePXH;1WhWw^Pyn;4mxR|8dQU1Wy2XQj{AWP8y?Eb2Mv)D4O(gVebLah8;A5adtp1tV^=VU3nM_BIU5Oh=ZW?c!0~5`0@d?$zqDe8IPAsp!s7}>^(I_r#oP*eO)sm?s2LKCYT?e8O(r=R%g9E$(=8ix>TZ3XzzeS&NIa297Q*wBmA_nXz6W@v-EL>`lfYbrbI@&Ki{IzL~N+`^Mn}MeKh2LbE&X9?Fm?r}${M8XI=cF21oX+N!d)MI*TWUm5Y;tVGV;FWPQgKwKa6eo)?-nZ{xxa6EgcjENl#$w=YDGV8$3xSy3)|@q$p|{5Maiu&S9k3#lvG<CM)KKCm@sUp#|>u|UR1?}6HOyJ5^ajicv9mO1<)y5N|7sl1n^X^PA9^NHP4)U0AG|D8)_x_o_IMzi8%A(CpQws4Cmb#k>N4}HNwjZ2ed8WTboShGu;Yz6`p1#Gjwa%Ati3On@P}fU}?|{PHaxMGpJ5Jr_5Sx^xOi&F*<D8f~iIa9M-g-(FOq_6d~wg6CB0Y+rWFA42Ct|4vNR=oLjZ_c6@NHxiG&gU(y<6tui_CE=&a+7&+?`KoH_NkLrfRB(3mL=C0+UjIC@<#<2L^<I^bKE<yJ~6~wbPDdqC;-p!4<7{&%Et$5d%HjD#P@}<3r0@`Xp_6SuwfNOWAIBB)!$YP+@?Nt5@XB$+q)Y!KBDK(R<o4F`5TcJCBq%XWbJd$<j82g!)G_Q&d0_M#RT%pW}Y_qmDgVSLDe5Ek^))qr=c$mQJbW=okjOH8Z!W+_R^MA%|+dr{RLj?qL`**eaLI4`=(6e?zvvoB>;2~l`uh&=ocu70q)nWeWDI#-$;Db~KL7#JNV}`sl=2HU}PgMlk929`&R24mFvqvZ7^t6_mi>Q08EF~Cm8T?95KgNY%N++Gob>MYW$vvQzl|o7B-tK^`Wqj3%3N#0t&}$^ilnT!fdpca5(qEx1mS*mHt3_AN2+KnoK(Qq}ND!9dl>OtChW}@vb2y61n@9*Oa$p>qu-PgD)gelY_QNM_lt`cH2xi#|ng!Rb-d5Sz1PT;%?#V&POVv{-TDE0wBv)QjY-kh4CI($W&$DJALOOCqB#OHTg$vvFl2sms6WDAX11^LHz<};SV^QrzwC3-(Jwxg|^;)Z<__^b7FG$w2cNW7k!R?;qA|#IfDeD-{)Qq;=uEsNtxnv_HF$*xkFP(%jh@&8Rh@x;y8fK~Uzo3@^Juv9x;WCCHv0DyW#C{iax#0smha;*%e6f5{Q&+M3DuWzVthr;{>0-#9;}K?2IKXeJCCoh^Sp$3Uuipni!YzJmg0y*fY2z7BPrzJo8&Yw&#diV+hu;7miUaj34}5W9>LA00U0GH7ZVmQOzaC#wj%fN}mX~hvE1JjA&JxC-tQNoR)J-|fFDZehvUgz}I;K>BZbV^-)^Y4cnzDP7ckoV@1&)1wz9<|MljuAaW~NJc==<=dyDkY2J`?O%bFsXPACkk>T-lKJ-oB&2hA=b+Lj8@;0kq3&fW_BCvt<L<psK)8ap$uP=ReDnohO}71>sEq+MKMJwd!!?bY>{kMN%VkVklu=C`#m7lHb;!L^HhNkp$(KIp0=-D%>+*%|@y$GAHe?u_Rz}j8)dOmS|A5JK=3gv+8*}tYOMt$W<)b%A|H9I*_!!l5sSc98umQ8XuyV6-e|e33UKl!(IAwDnTXCf}0SP^3hO0C}%2n;02AUsdj(sj#O~%Keoi7v`$W-ar^}&_BNf?L@Oq|2K1Fj6O02|KIEN}w>WGGAnxnuh7OK)dyOQ95*7kI{=?@)3ADrBpl?NMwFu&(O4Sd}1ItJyrX_&jPZqiv%X^z$;Gx?F;<7N<bo=05%C`I_^BxjL(@PPGCIf)wo70)7zJYGL5UvU2`bylg!Z9rpFfb-+hAR6xQ7x;j<r@(Xx)J2N4o=n`*VnfRA<)@uFMA@-)-xSJAblY;l_(<X^xmdcl}ew+@OsuHi!_aGeu#E2HV!biczj9buW`6OG1a+ncg1M&W6Wp6Fn*Wd?yCwv228)lACmT%aS(OjmnACf<J51HGQ^#BlRM^h9D_Md<e@5`n5I-+1pjI6Nd4b{M6v`7mdzllmHWhJ7&U;7l8ta8^Z&Sb&6L$j9@**O?<5z8S;93ygg2Iw{;`3wUZw5oh<)MCGeVH4H@=}rVZ*!R%9L)j=PhO6^SCC+ljZ%28n*)tcTD|KybD?&NAyzuJ;rx3aWV@ERG5hxQnZ84^m^<z+2Bmv9e(S89EF}mHrdW1b~+VsR)|15HEP_H^BCYfDJgt~ISNgfm>56jF3Xo-5d@17djBu!S|u(VU_MGvMbt6PN}Cvn$eSC0pQ^<4Ma4BF{Gw6vKbz}pn1ljVoxWQifRnPBFzK7Hh@bsBWE%BA5W>aD3=i<dZOSB`PC@eMwJo=nO|3)=fw+i4%UQ*Wp01@e)*0||L9z|Qe-k$5vl;C3w}piqx;7&&QRMt=1NVg_RNk{<^^l~=G$E|S8Jb#1Ma0QpulnpH)q`Q8!jT`}c%bL8yNF%hTf4*yrzB1@c#^PW#YoJh_(7r9rVb(W*4x3WVAmp{Dv5nF#~~QTCPdHT-Vf|fuUt=0oGnS&bmv8I;HnqVM+tEL^d7rFm_XDcAw(y2#hX+UQ#C-r)%r@nXaCVLNCt*L=n)WjdT?M#UC8#N5@5VCHKLG*(Y;jWKz%CKD|7<w#HArv_#qhDgxkY}PuRJ~a2Sj>+Z2;M!`*xIfn}OJrf^4cx67DpX4n7Bbcgmo+`7;i=v7*VfAw`1CCL${XHQtmfQYY`QQg5ddG{`euDxE0-rsf=B^)5g*Yr++&w8;x<rm=ubABAN3%sF<VK}sSlVvBH=dch^=L9Lk1tlm>Icn(Dvwhax`RW^IbCge!P;5lzP%=`qw(V=}aD%@g-s?iWzR}-SM_^etj@o;8YWhcmj?h9bm%MXVGK`1NaT7boTclo)J^9&pS6|XC73eg+%+mJZG+d^G1Wstn$?}duQg$`UT9xHu%>jVb5h@!A8mKOBIIg1Y{#XCZQ=8+ZbMN;~gEZ%Rm8fQSxasTK-ah9Xn?)#_Lt5P?)1uEaFZPL;+91_PGO7w8CZ7$I%2P&ex7WTC3$T@Zrg8kMKpMNE8w`_RDJ3g7D~!1e=BdA$({L1^B4iP6sMts2It^h;qcR@E9A#3dZ1S+P_Fz;XrE=VPnA5ZY%uSMC`B&N-Z#sI0|G~^FK;89=GPwJOghVA<V~7B1yWbWCAgRt=ZBuvwOS1XLglX4O$z45Y!=}Wie{ZG?=#H`~U(H%wSIo>#+n^j0oX^pDI0j6D9yJnzP&Qkk4zFqd0kh19LQrLhb@R%3%(Di&>O|9Nw~lR~k{_AFsuDG7Ugd(uAtGalSKiq7;JXWfMJ~V>I0R$xP0AAlwu(fPll0ferx7~YBNKjKSUjTFC{&J96swbXa`1~E=#Fzm*gRS=!|)FCp7nBk&M!Ek`97U;fqL|)P({!Mrax9h8P8<Pc#Mvm$Uo-9P=qH66fdXpHlvZj9>`%yR`>@Vpb#Wm@z?xvXn4(vH6Jkqm{pr7Vj}nejqgfnVw{7jA*`Iv70t5`FS=y9HkiI+G4#WdrNX9e4;6YUR5r8cAHVDu_NO-=$Dx&o5tk5{xS21|aIk{^=m?Fr^Ube~D+t7dPUktEOMM2x3>D#Gjzq1e4b4w(YhLi0MP9h#L4DaRun;JA1dZ<8xI0l07{qF5KRGbMx)TDEVdR2`$TJ<4mLj$BpDWq#+ziKb6FJaU`nvH#<D;T2<wR#_vq`PIw6+eHE;Lj=(z}h*OPp^O1Hq3|J=7(92?~-nbE_5L;Lye~<ZQu}AGV=C)IyM9@R+Y_!>~IR3P8fzhiHP!zOu2j=iL;O#{J>-C}7TBf5i~|-BME2^X#vTdek{c`mN4j;ED<lDga+Y@D_}e%E#MmYWqI{1$v`SG<PWtgwaEl1Y!c@olUeyo#esoDGt{z0EGT$(UKs9+TcfU%p^1=>Ag9HMeoueDB~ZI_=zHrJ_kkVu0R@l3!)Syink*}ZwBd1+Kq=Rmd!Pp4>$ul&M&w67%teGS~<vpvo4nM7^5*>bTo@}c*+`S_*SIqa0<@<i09OVX9YNWasBfv_?RYtU)&uSL0OM6M=6stR|vZxakoTlzq{|Mw$n+@ZG{h{O#T_L^Z!|dOWIF4d!~A-G&&4(8LA<6gQaMc>z5D?x_iX9Y#2N4He=owKe6w#L|3y>ArDX&r)Z-XkODhX@fw5gt$)z}VrKH68+CD;kHHrt^adtpQGekB^n#AKpu}{?)&(sDSw-m{Qi{xqSeJfP!n}SPa1SLLSjJe@iX$`>DQ#S&_f>=AA7V*3?Y_1BYx`}~5Pm!ab4t4|H>ja9W7*u73rc~h+03B|dY&)P0~bp+lN13#&2T|~q<Pdf%Ko7&qtRpRso%t}EaxKP*hFH#C?|CvnXs)n1r1eAM)D-(yH8LJr}27GbUugXnZ%55oFb_Av12Qb{|^&gNws3FS3M0OCt(an@EInp3|U&Bed3U`Xui+602y`Dj~AdSw`kMF22l47tXH%@iIqrd4}B6W9L46o%b%$q#sbI_9p#soMuQoI-9rBXP!6benLCL^Q`8D^@^p7@DB)<YAp^avI;LA&H4kim9Fa2GiY74|)%{eP)8RD02@9e%YxiV1YFetAVb7HTieM-A(m9r_iF6O&Evgeltf&&}zPIp2bB1~B2uRS0H>Qw0Hs_b=;g~H`$Ofb^tDIp0OqyDlKS-Vp2_HMaok&)o4b6}45yF+>qoO4aHC2O1idDL|Dfnji997*-<J&U#if!U`?x<aA-!t$~_A%3rfmDx)<uQuB5Qo%o5(`~GlBG@yNLu9(fCzQ=5C+v)Ve9kFbU=rK?Rk{nOa+N$<0{ZC?0f*vK9b)JPd=dJrSpkP^yma!<DXM*wvf4kP#1o>PZ-b3R<1Yhdx1zm14HNDaJEz_rjl^B9IMa5O~WCfQY*l@GPa3LUL_bpu#+%$MC@An4AbnU+`3xn5Ih|X>`LCGmoDT=R=Xc^YwaFiXHFew1)Pr$J`$U+W0QsFd#!DLXgwq{ONV`oaP7H13+tQ?ULdehms3L;!ftGoCmtd`{(I|1_jkf}gvJLIQH$PO@qSGUTl-c`N*XzFBNY3k2mFONx`Sb^O%g?Huf$|fgv|9-ojbH^YH%#)V;-4XHFGlnS99feB{H<`m{9yYZUZ@;42x{+xw7mPBly6r-7(9>JjU4*`uPda5LkIXcR~Vj9;ulepW3QBJ~C|N!S@Il-?;Cog3(5W9}q+g5RWpN<<RlenoshW3tu3t8#pLVw|<9So(w|*9yC;-6bx&VIgcN4o%lh4{ornm{q;?jh?2hGxrJZ`8}4~&>s8UAXyE4d+Ct=FIEeU$BA?*dkat1rlae@jNT5F|d>aTK(bQYkz_tqfViKNqV7}`<s?NL%S>tJZ2A0yhH-HeIU%;%k`8>S?1~#@}kQ;E=jp+?;st-Yg8w1F+w;(xbosT%R+JAuJQuEnr?Kh+<k6&1F_h49flX0oW^zcGtUlW!A!(n;xNS}xMT~wezI|c>_H;0xzz^00S^?Tq;Z_E<9nA5?oM3NVCxkCizDDcqcC>iQ-!qj2OCd<oqaS|V);k?T$Xd6#W$N-?kEpShXp1y;9sjOCbF=}bAQnRU~(4)GA12gG#jnV@Z2dKLfA1glMt7GwDfds|+922R}{wWfXwKCD8r}D;lNMjq}>x2>K-131&WK<%P3g-0OIc2y-Bz48N5_T0$7bH|S9TF9eTL6Te3R<glCL0F2x5JZG(6i+*%{Ehlw$_`rhkR=s)>USP9ZKASP89sR0WN_?f>1=_145`wX$tG;JV&$e2y^Kyim?Kfo}(xkwLL=07@!%7TImLELp$B9^>=E-Zvh!lI!tDs5DNq;P~%JYn@4Sz#R>4|X;OB)(8Qjlixvckx<i**=ZkROl<&L2KFo4XP<|I8?j|Y~I#Q0hJ)Lzs0k%g;T?N<dEPq3ER~DO*dBrjR;#KLyyO%~AjXly$woGn4O7h0`awPL8BDETXeygBJv&P{NFY7*h^smTSCseTcbR0$DBF$<J)tw_I*Y@}<e4*%=yf6UQ1gaZWQ;8Oup=R0<82dE9`Q%(UP3Z8E-;@BDhB31~aglT%XZ(4@P-0tQQRoZ3aHgk2LxGGZ1cVHMxu7@33urZggsYHY#-&h0-e>$MGC9j+lHmQ3c|!H3Rd|DEsp$!6?n%ybA%vhkggs6FeJ6p0P_u28?dn5J@|VhF_o;iD9%V)kWJ%rEL`f+`+=osHTi#>5?pGNbQMuWTLOM5VW&sMzw0fy3zAz*lE;x@kcB0UHQ4fRvae0obujrrv%a3*VRoGUx&?0Y?aXBhmoklEI?hZaQ+VsofRD{u^9SBNK$R$a`=tHQ#`U#=5pANWTgVah?Km+7H390%};mSSE(eC@P45y`JLQyr+lOHl`W+cD-$^&s0f$k(Y&8ygV0?O9AG4hR$P2Idb6RZSC1D?UDydXStmOueH__sg8j6cRk;R`R6yaFR|nw5W?rC)9tc^zYelB9<U`flUFxjoG@_J&p9`~pyQCz5QuTEq(;I2gII#A&P?tu#O~-LQ%=g1h_x^G9b`BRF@%ct!c`Q1)kGu`<fXgng@ac4I%Zyn}`qnVVv2702j+vI+VzrMsQ!2eel+szD_DFEM6n)r1+bsn+nFOC-%4ZzG(d&Bj+)E?THdu-?E^K6Zt+&f2TqUY!8bFtv{8-lB++A%IlYQf5XUGE2Sbf?X@4UG?0t%aGyg0N}IR|NIQVi@IaI9N$2Kg1<%up;+zY;xF|T68Y<Jr!c>275;kTT=?=@^cpw^uvW4NW_&j=0XhAN-%DLqPw+4hZF%^|(YS*(#M!l@Ow#()bS@1iI%vfG3KT$HIPIh?vx%N6P;UG)Lu*C{V`yQ)$$j=vkR*fl#FqQwdaAKy7%ep{acepg*#^?MLK66AZ?qA3sDO%4-kXuz(}2GHz0nKGft?g^lh?1a!wqlfy>WU!1X7Dz1=s#%63RM@h?SxW&XJ{=@q#yHWS66^=uJd&pa3BM^}aHQvf;}lzzutYKFJ+h6v`{jeVZMzmz`|*yEMI<k$PsTGvgEm&B9*%S`_<L7$M->b(-H^dOjQ|jAQ78U40IdM}gbAZP63@xg`M>#>|NrcL0=^12Y|dBZQ7324-1Pd2CVx;Bi)OQ%#{?Jx2~(S>j0VGUt2#H`&s?fH4YG<`51&(7q%L867OsgZXsn0I);GF!JxOAd!0*aa0zWlFI1C0{|*jHSKOEk0{4=6P?|EG(XBlE#wv?QL{$n7z~;Qt*QzVLec|AyniKJU<wc<ZqYjit&;BuidN!Az8Gg-sMpO1)9)8uR$!ZC&K^n1S(^=@lkLh+?%KR{x`9}r-MNEzhE@|0EKA^B<_~78yAYvy5&=nMH>zP#8Sq(^DZ=;0u?<wgKq2f0P<BWeiYImEL=}B%dMG*+d6v`@G6kS>TN?6z7bo$8Y%r+>EOZV`t%2%=9Hm2JY*=&!C0Po_KGNY6HTOB^qK`c;{q3Z50t6ZA5s|>`sBjD-w(_7Dx_*hYH|*5p+<j*JMOJG>C@&P1#UBwbG7{UkCE57mV!cHSX}SGn0b15un#Tl7tBqgBzN^z69^20oMdJZxd6a@repT<oW`u6EUqibdYqYpd)u8dWE8#b8YNfAYp@95eU--gwPS{(^rk?^7dM5L)uXbuUZkzU1rX(OLFB>*42a3ZpvlMUBBialX2CGeM;yoI>Ui{L*@)x{2kaVRWfTrmt6tGQSUHjIZD)me5mEj6FrS<_?Bv3k45QO?J<wCSDK%HM01l#dW0gPYq``o5xyF{TNK#+O)ms?6Mm;yOO(n(x_Pm5x#L)YW0*~{RRsxDN~Dvf6i4H2~{bl(U9z=#c3D#R&rDMWmJckd@<glJU~67^)a{WuPJoo?48p2>_iBdoiQj@>nyOm2ZzPv)6F9uBMjT6j524Py`*CVxM`=G``J-gb)(2d!K-$?s3-AAUm-1)|npj;!eZnoGqi6rO)0%57r@1DSw4`_1Lo{c;#$jN;67{<0ysIa(3a=3(86buL7JvuBd)oau$K%WrsNlKTNvA|1?XfKV{Tg*O0Ju79d|f7%DY&9-yX(d>~9cYymPf}EHHBZa8Z?a-a~-UFo*OzTw9s@koPgyI#PT4nwTP1B`ba%YB9_Gmbf3==o0$Ht=WZe<roAZl_fax;^LSX8dl$?&A>8UGic?aG!1z49@qXMe2keJrKjX>#d`kU=a9aEsC0w>+CuAMnB8=j0?sj^5`)VVYI<WtC6|v@t6e4uJQ(>igIp+IA6%5GvEt60KM(Gu`^0s^hKX4bZywpH|vdp+-Z@s;b*T&!P6tKAD2%)jrY4#PrBSeYj~Lk}EJR74{d!H6dBLVn3a-`Q^85eLO@F+-1RoSF|vpws<Nws^*@zUMz}$zqVi$*vB*$bZo?CBK&$;N=OHFaUqQwH{qGF6<2c^MF@g1f$<!RjRdp{Kw7}vCI{6AN@eM(c+LD=&zP^e16}<~L>koSgSSd1UOJB3)}d*y;q4_bAiroknUm5Jltj;TC@h0`WmhIY%qzqQ{e2iXIR`6}S^zI&$hz>E-flw>7BNYVC5`)_ra15fD)!w8P(}9%)=)HsRMWe0L{^IaT#J~k=n5R17(vc0N%HkzhkIIwphI^^M~;+H&xMevCT}G5u_CFD{z&bfXoLjYtE(!^lnl#(%>;KB8hYvIu`zmp(==k|Bz++R_~*Q+3=RR@f%3ec8N0N#|6auE8aqO;MO*GwanVFZ?5TmMmIn$rSCw_Kl#Fv0@`U6GN}IiPF+<y>H$|C@NAQvCQx3A$dpF*(#w{Q&v;9U~3ZR8cJHf`qz5(Qo?)6wD<_VWgV@5^Wd$4VGq$AiJ^oKrmvY>wEVQnLj7&6ki<`6LT3M{*$^Jihn%5Wx_D8a=Xkja&QYB{UA-x!1J{Eil{|3mX$b-$JGeE{g%40#C5|CvR;1S#4XN_eGFPUMVHHUc0hvzfTcc3jOvhvUvbZF0h%bpo%yF!mIb^J(o<Cm}$f-QbA?XWNB(GXNr!RMR}>1VQS2fdLhi+E4#02pJQ`sV-BObw6?=CMoE%1wye(04|Lo31jdHU`l}us&pDx1^rQ+zdXE&>rV^c?UkV682cBrs|Gg5lW(2&Z>bAL>P$4<SIW*<*&0VjE2FO=$}-^)MN`eRsV)Hl#X3LOkbJ`w3UZ^HQ&bkTELajU*tR&Hms^rc(|`nUrMWnJ^o*8lb@m7((=O(O9}EquRPzkVOKA`S=poPClF-U(c0gF-UIxh+&_oBzwbVf|OoKvlJ;WM-bTk={e<H)l%$UyPhO~SJJDT#@keseK^KOa^22bJs6V6|hO5OdSno<4lLA8T<VIaj>W!9ahKc^gVw~!xp0&$IfJ2@jT00$w^#;Y_x`wL7N*>$i`mPd>&<csa5)K~Uddnt$TYEA69miTOPnw|WAcGe7Fh-v~l6-Ef)ATc#h88bAsEzE-Zs#$I+MnyiyQ-lw~=DvJf1{kAg&{-SPh^*4|)}=+o>M2Z!Eo}hd3`QwZ3JNo&G^x2Z%Chd(ZVVouQVsQ$%gek9eBTP+@gW_>eRKRGsSqXzE};c-msUy4nd9Ku;Mqvx>zowox1|MeUErLQBjItoF(Q6T(9FG47EOa|=-7L{8i}n)gc)S4<+3hj$J4Jr+fxoIY<bUrQ=Wnegb0ewJ8By@Mx03{(H3|w25F7Fil}OsTWtA~R)Jzk_l)b=DZq5q(z8&06h}CCz#t+6N^R*;>8nG+qqiUAWesu+fvl<k;$Lv)^i7OPdH09@<_BSY;#{%_U8C^ZEx5CRc~QD)0V`t^UPK62RKCa%7k#NPa0z9x$`Gj*SVI(vDolK5ynPF{?)xuM#))$n;#6XmINrqv%-W#PF{L^4p-<mmTFiEaM#^{uZ_@JiKOUbzL7`q75|m*)k05+ST?Yp}FRMd8u2LvUY|ZyKVOM0!4tw0l+BY#JXISn{<_GIr1J)s4gtrYJQ=oaYpztXeoLweo)df(y>Q+GwoxP@Sobcx%1Mbv?*?ppy4C~~pl+sHGA;x}QEq-pVH-raiQM^XIKQpDoSe3jMmLQPeNEa6sz+bJe5iKs1i#d1(=vqOl@VqvKRaLKRnf3urU;YVWQrq0JLzy<!&5sLG<BgVUr_j#JxW$7?(<2Chfs)SJ{_$o2^wR0NL00#QH_jYsC?kItxC{kB))@H%9dMpLdq6~7*~*@Wo_Q~DI{+b~7J08?h~MxL=piFJ*qeb9fH<@w@eQn{O7ssMYbgbo3lR4D$U!}o(~{1?;mqlTA^?JwCmaF|J3%s-0I7j&MLE6rUb~zCk$wbnO7*a>N6-l?*I87DJX*)N2cNyi|4_1=cZo@yOVqk0$)T-}XywN4q!(hYj8%=#qKAjG@`(ET?rbBH7EpJTYK<cBGbE)>QC1YAr+yme)1t9>sb?>#eIQshg>RNG>~)|aA&4i@9B~EIltSn(7Y0~j??&%X!%d?ly~~Beli0#qf}s+`+6~!@XsEf<2VVA&4ISqpAI&&VPNKTVYCS|vGHkR<%B0&Uiux(*8l^FDfJhpIFwMkU<Tq9dTb6(=al2ELgJ<3~u#Y2>TTMe~)+4BgNkAP#*OtWI?Sf24FLcz10*aRa#X~LF0lSJQDl>@-#k#PGmg$zrvthOfq=;+GsP|xd1j&NF;M<Kj+@d^RDJMWCYZ48kAt|PMMF#ahB2cx>3Y806y4KUj_&&3yWDcvtEx}-OGZS6Q@hq|=g3r@9t1WiXpG{0lSb*Xe7r}$p+M9H#-UEZg$8IP57$G~y@*aBa2)qvhisw)#Ex>59a`SH%QLH)$?)yzj&o8#GKH4tJ`-{Wurlh2#DciI67`p)g0D!|JlnZ|Xp#q))mOc!OWSqyV2*JCbZARWO#m$EEL>T0U7<SSzb~TypZZ^FkPPV=go}GX};cv6qC<}-`nuxFWT2WEKP{D9lks2{kVb%T4bwaGK^CVt96%-yM4u=E5q3GakgC4`x9~m1R5kY!+cnlCgL^LE&X|0&3peA5WN+7$whl$EE!)+!YASezHz>$!MfY?YtJZv}#Bp@~s2UPBX0)YY?P$VQ2;-N1+BN>jX<2)lAiq*`N;LuSa4HAOQ#qwck2Od5ySF40V7fm#Ut|d_09@I683I(ASLEE4-0~i<xn5bZ&z=s12CMFaj96$(kOVA|Hhh;R<Q0n6V1tuq*mQbQVwUZ9UhXNnpvv-}b60o6|xb8#e>tmm8!92d)W_I6KV8Gc}kmWIcX3AP`;edz*u6TGvfTs$Fzrbl|U<u+BrEPE-9s#Ms*-(J=setN0p`g^Xp~}(_0I*bultsd_4vZK~BLQ4g$~00T4U@v*L^N<3T1Cg@zC>kAB>`L*h(wo?6!z-5+{beHnXLkOaP+r3HZHby`agST%D1@6p6jgl7%KDM^}~LK>#UVqsphhB&BcgpF;TbobsHPcqXFtK#nt7%?Zwt+h>h3TsLJ2fnR&1J<~qz}_Vp}rn;H6huh-?u{Eqs$>(rS_zs<Zq)jRyh){e(quJ9iH6soS%DCWD1H7c`L`$_L=Civ^rt1lisa2y^W9591H=$6nDI+eT3ToT&I<JGU)Ousac33aLI@e<XfE_308DwKf2jJnVe;fRDt5HM_I_EyVW#60F=TLRxBB*LT=QUeZziPr^YL;*-ml_=q&8HqfutsD9H__zci8kt=!<fgp6m6`Uo!xoQAzPeXDxl+d(K`t0g>Po=4FrX4tR+p6G(TrqakQOFYX`j1xq3L5{0pualVNs}3tw?)Z95@<+0qXLRQc><plWZ@DU{Sd+nyD}CBcqA%1*%85v;=0WC0wMo+UQp<WFZFX(~5KwCiR)r1GZeLI=T`&%TgPeW2P?CXZRsg$jE|7i7*;Wgbkf8E%OngKGcL3mvPBh8?7yp4TlgDkx%83`lpjpr6@#EACKlydBjMI>P%7sBaIRT6Q#}J;vmyfP(Gduk0(?iU~2Buo`t0OmT++)nouqskfI1(zgo617b@;js18NbN>#PQ62H2WBuQk_R@3x|8plj#Qk^TMPn;%JiHA$0O{*|LDZXH)PE2MmCYKRt;{AL+r^y3Ns@uteNfpdpG#Z!Br!q~7S&&Li6XOMQpw=Ss`RD>|qZ4VQph!3|Da&M`7|Ga7BL%=k11RM|t2AkW$|e#b8c9)kpg@`wNv1J?a<AFX=YwHUD3a)5Nxbj_Gi_{~+Sq851!^=6VKf?L8Uq?2J`qq;>cl~TW^E{`vPNoBqszz0#ALziqM%{3HZW@=WiR79;y?-n#Q_3PTEl|EVO(-GaDWt15qWGnq!EzLga*XJG%3rSw8|DX80jp96(X`;9YQD|D6T_;gMc+8WAm9Z!INo_;pFhB2I>K#Vzm!erpw0xzX^C1P~s~p{6fcw8^H|%U57Zts;#;IiKhu9SSIqG`zAu{@^+#pZrocvpbkUE(DUi9@`rtzSJRbYqlt*i$(xFb-iU+1`&3p?;DA0K_QA!#4|<w!pON<vd!u<GpOkpy+yu>#fnM*IZG<n|D6FGnv~D)J-kgZd;89leM6FN=$yW6{9oE6XV2s4r?s(XrPk3TtctRcGJ%@?o?bT=2JmzPgxUCrL?oVD#-A?A+T*XCH_hp^Rn%|0=oV&`s{l|X&smb#3Pt$jOwYS+{y$><>_83M758uP#SPWh08DNNF&I8XBQCF!%MkAe!k`Vhb>=T`zqO=bRd%rgmapnKaWdGgjd&{1KdDrknv1~k1=pMnA+mYcqeRRjxX1BQe)18qW8DO9YAi!8AI0=`v8Z0B#CUx<&ZOK=oPm{WlQVl4QNr4kFDT}27Gkr*_+;I_MKtvxMZGm7k91JsQE-fP+kYGX-td=APBq>!$M3>QNT&rB#f+pf<BaQ_e9Vt_TQwDfYD3Xp!Xj(uc<O8I%6GGq%GZxEYB7td9U=YB?5yCaWERP~t9*buJ;G!d<fz!ZImIzLRvT!0AP%evtV*vqK7nlJUDBw{^Sri?rbx@32LdZp9b>AMVXKR1`wI=R5w~&lhFK#9%&3|Dkc3g;RHJ7SHwirrNmR2~0?0<#@sqv8Ecf+v27A{*f;=rhwz0fhTAfdFBX_ZE)j)Q4ZN@Jm*fmpO=X+VxnQy?ot$^cm)7Y$_8GDg#MmpM=q5(o$gX3|_R(gKAh3kwAbRK?m*dC(-002&z+0s%lK_0b5mQ7E%P6E%oLB2oJgZ7dR!6cjZ&=x+GYc!*3AFU?`7U#W7bgjow#t#ql+Co`q1$LSIp$AVw@`FuXT)PC462@5VXKNn5VeAdRsc5Y1|4<=WL=0*Y-@PKL>X--}<rHqu~tPmz7AuWvz&qwPh3jrD;qY<Ubz#3^x7LJk1D5WEW(h*9~8Wa~Elr)f%Qk18mcu;d<QUb~gpn#JTbz)+oOiEVCL}-KeCdLb!$*m2UFudZSuJ4~Oej+j>|LtpIJGS;=CpsqEUS`b9m{p_`-8or5`{w7&#c!4Q>=|bJ`uck(-Ztw^Mpbsbo5vV8dw+VPs`KgUzQ;rMJN{#+jNj?m&XVyydwj(fbvIdKwm$PcqbetB-&?8g+UJ_dt(eDrxw-t`&Z>yG==biK%@}8Xzxv(u+g-<F#xxnP8}*)P`z3n*ZZm~UnUUe?elzmwpKB&-XUwvZJ@0$%9j_xV<7?~<Z7a5~Co@OZ+^M*_dzy~txUWzz{gV9{Q}=d%u|nTx$;z}nw~<}mZ7aiVRb*v+<VMDiOmVY)({mZ$GUmC8%z5+vnDw}oD$Mo$edonj&+5mRz1h#HkGq(c$@tUR|DT~cyL@D3r|Ngwp1r7xo}cXV-}}!qJCi9_cYfYvmQ2r+`Cj$@a97_l)^7c0clVn4-i&EpH|wV=OIFq8cFfMz)YfOL+TVKE>DPTsUE_@LH?AJy`qa%wT;KNY*GuKU?_=hee15NY$k<nPA_qe4;q8^&#3pp9`>yP?b)T<w^_Z_NvhBT2WU2d)&01X<n>jc4yQ(hswKu!vZ&r3^|7D7pc#JW|u%9tMT&CUke(c;g9T6Wd8D6ucUiEc*m+Yu?RV&SG27mwnLvk1(8jnXrGMP9KqdW{hBxB2w$Iqj)=r9x#BT9&aFk_Gc3J@3o8W9pCAOOU4@uya9h<}epvjRyKX-h~-3C0B+C%fY>&^p<HyH94;^ijN5mlYVuc|jKKtXIv1-%m=1*W^HXu#DXFN2gO*8dgw2j#YN8^%PUdOq%z|%9rExvex7~9e}|>7I$XR+U-l}@T>c(4LKZj)3Z2+HHUgRyU!J#8IXOD<uu1I9nw3Q=AJS61MlB#0b6JxrJ$3LpcVZo{Dzr~{1bS#;~qCXv<;ZU$tk(8sA#{6B=$k7QThslfWU8F=pcn4(?}@Fj;}Da#lpJV4aMmS#U-$bHV|fa;tMVx@3m%?{^%*SpmThK1T}F1Dhy!~O<M{-td|IqOP@oJKQ#4oNfQ2IG9V3rdpGYkWt{<mb=O=qUgb|<AOSf=E>EnT%$VRRtvb707Js?NsKiIKcr(!h`bsX?$EW{Dzc8Vf9M8S7IL*62_z~3eU^oauPv-6_4Nq@zS7N*XY{GTs&pyG^ezJr`cp60S@M3p=2eU>2@(|S3nzjdL%q~+yEUM|ADyH~Mg9@;XF`DN{8A1<<aWkk(3FE0LIHxI0%3x;Q-AhmUOIDLi9OaM?Y%M-@8gR_)Bb{CzLu}78l$j)BW*U$if<1N($Z&TP&khEqiZVA#o!68|h5+J3I?jQENOnCV4C-vwXAnq@t1{gtI*VtV%&|w&DSb6o&({l4J!!bW*GRxtq;?Q_;)xU;7w~7t(F$DxP?R&vrtJ#oxH6RZ=oCOOVB7!=HhP*+KnYVdl|~0_D?<D^B7@Y$naZ^lxn*-QofTDZcZWny&I?=Sv}!R@#r4k6@u>H1dk6`-W+pL@d<M}qrI`f$t<_uNGWfe8_Wl(M)B$SX09ab-t9l*(K6*#Y?1HX<szVv)(OK~VD9IH46X1RHiIf;Nt6?v!fecY)cgZEq8zJ6|3)p1z_p{U1uKem25YJ^q%Nu7gQH##)HID`W*e3F=sMoZt$ObkFq8OtCp*an?$(#aXA?9q+#sOpE!ik{e+Z2VdvSYaCEkuPJM|~nrH2~JxBH_6V5LQq05RnyRo{vR5Qc&bTJgidgy=MAAnO=x&n_YB_q@E$(H^QY9GYdLQ))qvEos3eJ$ta=sNXghNzNsU&palvaLI48c2LE%YzoIcrpzE_u%^2jJ_GkOh1d4=#Q4fTrkX@O9?)V5dZ{M9A3&qcdVqZ>;DX<*4D0D{fJsPdY1hOwMEL^3Q#JM}XgHrU+k`faUl?+BC3T!Y*{armXzi^ZyGg=Ipy`Ly~u}WtAw-C?U;_FP!H-`t93L-Yy6Og`z`7A9dNfZP`^|o%G!LT;L4}xV^9zyO{iC&;`osL{?OKT5O-WwpR;LS@28vMj~0Su#7ggn!U@Pjh}yd#uJ_M8mvlfV@aCG@S0E0Gr60<g^u&^w+j`kB}2r?Ob{N8knnoO7}U(%mii6}=orJ1gJ3;}zU~Dj)h=!M)A}oMIPNIrtjrbOoS*r04g5?td3VvaEfVCHd@PW&Or{?tTuu4m?=|3BjrFd$N0O#r?o`K*JF2FHBJeK`9>SJp(8d$fw;8)M^XjUn!a<6I&)wT7;Eeg*{0E0b)DzzC4bnn||sLYYsafB~a%8NpZEgHb4`{x~wXr5_bqwl73zGI{aF^?diceNe1*MIDm;nGn0+7l}$-XR$+DSU}sUn@!qmoKm(x-jJ;l;IxX=Co17eQVwUGg%yLPh>OMR?vllV%^m=T(`nZ6zEabJKKB>N5ekf-eX|jIeu$7*#v4r9g2NuWMlK6@=_jr7W`9MjdC1=qnsBc!u_0RaxSgbJYX;ZuKwsQj5UftY;6!oze`Ra$>i(F7j0rt(tN_3q)kSOd=u2^b@)v-ZmOCK}=KGI;pNCP1P?8v^7172BNSxSTHguw+`RlTz^?83bK=4GTlQ^Bs)Lem6m`X3jt2NaN{0YW>|8A%T)dIYeDL4;XN2v?tjpR7c#BeRw6`jl&spU94@0OaniCR#B&jKzOjBJ-Lu=;l(1Y7EH!r@)|P4%o-OB5^;<4w9inbUJM7;V=|$;4Z6SjJPx8!wqK$R^%TakKO_rm(Kp~PRX~p90MV1No=+Fip;ay@0Z?GeiVvsaPk=CKSLZ8y;ZlWX5tNvq*Z>dI|}D1Z0|<_!7o`#XHZljOumMmLR#_9;o(~zN0ymna6}pYKLBiV@yw7tp{tx23~!kZTTc`f3c!`AeK)#7IkJK(g00#=*>c=cyRt9SLvfxkO{>(ABnVVOl@>mP1U3`S=a(@LWL!;QAB0~@?w$@N3_<qb8i<p9@3e6E^If|4w|S;Odn@(uZln;E1xxgOP`%!}zLd}y_xgc$;t0eqDU?}rA1(C6c6$ZrR7oiIXXq~E^NxN2z*13^%idWq*|W}N`yCPME5A-atV_pw5`Kd{q2CM~;_iY(16vQt^`sh!=UTE37YA9}vsDB6?k{mocApSoL{dC)_i?lcd_S2y!S;A7?L*4WA)yCXOZzAb-3u)t-W;X4G!kTN!;<aFnkO3SMB;U2<WUU<{p166f)wc#SN29cvl3-$;%H{7#6clFdpc<wrB1X37<IL|T7WfTVk<2)6{^IPWMF&`|AuQYanImWl_u*sL%8IuX5O1LR<@>FPaF?#Ra5hk!7`KCC($}tP#6?vipt0j98qMBmQ8guhuQ-RH#|{>n!jkb>Q3|;uwWVZ&qN;2AoX%_1`LN>*2@5-U4x17ZwC1;s_X_%Az5^=C6S|(h1xy@#=m5D(I`bXFlL$gze#diOEM8fRZ#U8^@!v%>VrQentm$%*YMqw(irz8buiKtIYBZghXLaWKhh34N7s&NMNCmdWaPR?oZlp>6jddnRAuMfDu{8;6EllN@BZ8x0XK&=b~0>GdrlathR9k~kMIC^jG`<Zhg~!bSmVb<tWNFlkZ}G$%A}=+=D8DY4y0I-iK^e$HBa29*1jE;Q=!y0Yba?2uiS{Rerj_qJ6t{VtoudjJH%6n6SM}Din-4e#hBE`?KRilMZ+vJdm81mHDDRUT&!T!vfKr{gP@PK!hJX(w1Xk-(WVMVF-B~uuPPAkajZ_!T+2j9<J)_O;ggIoGG3%zwWwfB0SJ*s=S>n|F5^|Vs$td=dMeJL9By@Q5JD*eH8JIWoWQ2BRqTG-=5r5(9(Ke*jB(x(*0}Z=zM5ajr>C0hYrQ4@ggLv|zHYb%hC2NlUJRYrPNMPAK?wbn6j@7dIsw5sPX_Dyqz@VwmkfDW7=H66;^?CnXB6V6i-oW;2J%(H!Nv&ZD~<w~kOrtJodVL}fm9>t>wu{ZWyCPr>sYBnB-Fb620?#0)h|c~y9_NMf`D;?fQPgSFI`q&Oxx;J;(A0Q&`6@4zM?6Xy$fVk?>9Y~jqz^0kyAy1Qw(*gxw7YBFaUElg0wuH<XyJ4U1gxFi->8oxx@L7<##2Q&cG7@R$dtd)m;an<XR*4XmlJ4hyxArTF0dp8bZ$aZ$QYZeNF=JGoHD9!E~E-)6m*&e+w}9My?~>mQJz&4HV|}r;Cn@9G;ogF|~Q{)m(*<R~ouig$=(*azyC1k6d@lZyi&KZJn(ukr&3K^HdBcedhVVMc%}o?Y!pzCRy=ocw-u%u|&cn3=I7I0k*hMxMSnO&!!HBUz&%<B9DgfIePuw>aL=vp7Tt621_8$;WUpb*uO$3uF-45bSZh?gX8!rH@qc(94!!mN)U9(?ypLyUmziXZ4~+Ui0<>13Ny2csDIypc*za&mm;3<KFaI`^ThM>G*MpS8WKLAP)N-44AsICP&2RA^}DkWvS0a4^;B!7QzXZrDS*J158@MqI%;M+@+WM;eGqDP>z#W^JCztH5Uk2d8m+QYd(s&-7-ES2mH9}BD`Q&_qbdp=iq4MCqya#>=Jt@)z@oGS?Y?ji#0PZ(elAchP+ka{1uTI16RL}6_+d^gK#!ZX3-=S|pGNA-v%NltbkYPLomxtD;9q|0=vuYeNmO(tewnMhj59ZcKjc6b-ppPGqRvSsK}}wiR2wGL<gohmTToNPWvs5&8YG3O6ZY-SO30D~{#z5>o^9GgK`wx7a{8A!^Gao!&BrXj%z)FE30v(d%*mjtP=CB)`~74e-XF4s>UWoKS!14Wc(@#wwnBr`=G7)z9{&eY<E0Muubj^?i_Si$JfzpPs;S@<_9K?X8)A-LRw42@;%Jze34dCA+jg##B#vx2pKVnML`g6qdToNZx~N)yO@8-5C7XyVI9E@?fCgv_v?M-&>21v@shmv&p8MQRTU1?<O#KiK-eh8VP8+Xpz=uvSX+K%lxm5AF^p5~8lNC(yS-OJwI>kVf{1ohY#YHTrGxS}1N7zmm-^n~o^SCpaJX<}=jJ!3n*Vv>}oldW6h^#;c`En!V3<gvAu=N1?$sn-k0#3b)2pY!rKLU(Gl<SWR3a=0Y`GXDbK^X(owCRUUlTi$oLOc#?iUe+g$Y<yvP+NzCnmztd(+9~PTK_%u0qRw$M0u*>D>GGZ0AlqKj_Qk^II!EBUy;)eFWJH!J_H*OJ&iD_ZBcEbI`7q3PN5Tc!W9y>8treJ8rgFw7C(IpK9Mn*o}Nqwa_DXm=~`M+B8cB}i49?q%F@cEI|}rQP3avt9cjln$!oA+%XCJ(w*cP~<;ZQYOfOi}#djH#ESX`42R}6xB;kLv#?sQ!Zz^G&QEpg@)r?kqSLqT7c6JcJ>9oD7z##=|mXHUNRhdO7YW>}PhleI0jKd?3kY|Aq)Vf?Tn_ip&bMF{&y9*LMO?Grs>&F_N$r-z}t~m(FsA$kqno2fWC7p`|q+TPMz|`%Zs*TWOduZtnVomJX4md48>4NYJc%Y~rHt7|_NB~?~nprW)H+h`g5Td6$zF?bUAS)S~bpADZGQ4BkN5@We%uu4qi66J)ZlW~7>P{LMw9y&yE}DP_!My@J02i(BJgEpxr>BlgwtkhU8iDa@fc8U`T<ye(F*_80H**=Nd}%pNz1(#Fl2S%xZt`n-wHIvEgK|YCEJiV$Ba^34tEro+$#a>M9rLNS8{sABL8~uGugO)j5dk>Tj&>p+|9xDMx@%H5%7)@8m7e%lV-4Yosdn-4!*jE<EqG<?SFzacIn0GDaqL=t?gH8){u3dMO4BVvz4vLQ+HOJ-_gcX_{5s7L@kL0?ki!JcFM4z|F!u%wIf?6YB#>5!bNJ_obe#4a@HyOLDxu1PCUi53QQntsE)$y0ME+I2NL(rR()KBHoTv~eolcb+^Gji5!eO-YnldCKkj5>5`Q>b3(LhH*(vY3>pw7UpJ=g@jlfGo)rAePX`CtU_(_T%Nf$(IxIKFlOs6claaHa(jsFC!1{y*_`6cNM?@-@82`<k#kgn$AxMac0?<m|PoGj*(Mse|~vnRIELOrcVqL5lFqg-`bknZ*%v8UlE_IC@wC1<7lyG9fN21_CcwUWHrKHUSS)a}q%NIMdLb(y4_pkZBO!u&ReznrTwAh`jGcw!ANNV|8-fKp6QiaqpEhEs>_cJl9W+srM5GJ#+a64jhD_?n;Cq95Hu3?P)2%tXRoz`Tw^zWWD_7VC~=>V}Vq&kN~wdCnLEAx+s4FPUV~!jE+0t3d)lWl%iTcRrAq(T$p}m-){q%cSnCV01RWbkxdJ8ZkrK30VR^6r&NhI9D+@)a#~$CtCs{=GHVJgbZJOr;ggX<wZJtDUa=^Sly27YU{$;6h$EJL=qg|Fgj<-gLqF4B+{8cw>))abgyR=C@QG@%2aYC(B+9;XgW`J*h^zx@aZLX=%UU><79=$=5l5sD45~xwDuio^BajGR0{Q@akU+{{UY=pcZ48WNEFW`~>{QeG#q5-e`--$6QWI?Wq0A@eHC5frYod~hWg@A9XcA3cZLqV*du&?zGG;##_Mr>8&BE>p9u!5Qhxx8}t`vh7q#Y(z%Dj^sV7k9ZNM1eBSBKvy_|0`%kb|d<hR!3&Ej&{?1!pc2<P`Qc^1&WiV(#`FaJw5Vp(kh7g(}y^a_h2D6^OAu{3X~SvjOd+0Te_BkOFIIADwS_H|=KP8;mman3`Tmd~5`Op4E)jS-uu*<pgsC#6XjCU6e5>ayT)^Z$yd-%oy#oS-IgKaKv^T(k+?8ij0@m#SDGF$N0pVH_2&ejHlnKO9~)Emdv6MwuhclneX7gKw^cMFXvXo_NJ&P#$s$_ig4mUTR<YNhA0|?^P;Rp)R6e#_~n8$NXf*~J!?)|_G6a4XUN^6V~mVTqh6e_UqQS34qmnr5P4I0^>kS|er0w<2(eFhH*>;cJ_<2vKHjcJbDDmEC%h!<LCiCD#0q13NKTe^rn+JZ>BIvrj6!PfAWNhO6j3eWq~XjwrTVy-tKLd%$1DO`fUi^V^*U9D%IPBRu&=-u7FZaMm=*H(E2Ep{y(wZ3X+7Ub8!#j|r&nJxaM4+To`slz*dkg2o?&Nml0kF2sGwUBiKOI#K7)~LvZV0)a6eIQ0^0${Fkucy<^K*{8sG@29wW)gmP5Xg07pZK?e+39a#Jug=+Kma&VoPUaMN@U1cpLTl1>;xV5VV=jH=u3$g>I8f>dne_$~}~^f6(ce#v3T$S+ZGq)dnvp$4-j>>n5NN+((&055g)SX+z+f_G%Xa^vf;_uH*_M)%AIf^($&4(8Bv=PlD}Wjuul#piA5A+s*u$a-NiEfvF8w*RdnEqrp<Ljk(v61tXjw@O&@NaAnliL7_kWye@%X?s7rA-a_$mPk6IIKt}U%Ph6|67)2rO>hSZ)!yx&sOv<deyBv&IN)lG*ATcO!f@-XybIR`MN!MJV32%+1VzVS42M_3sPC6z<;KtZwm|f!o`NnR93m7*4~}?PYj9CBtkEJ-rhNWsxpv9sC=)e)9TUDFROCqhd5YO^G=_ZNpSQo+h|G-tZJNe_|4Yt9vZjtW3k??2$Af1Iud=uLXlKodqGikE^cB_-1-V4Xh);+qq7ZRu0q)`=ws8PB5U|)2zlwbqV(o7im7zr+_UV5eA6pu_@32!ZN?tvq_61D4ARV_VTq9O+#l;b{pq=DUZH`K@gBzPigk-fG+Rdj_<ZIqsu;BHQ+4tw`&od`Lf3lD;K2V~iDeaj{5Zy5de`g0#o{E`)xI&qOc+aTq<^y5!4Mpcqanj+1903eTVmCsm#=J`C9GIJxc?5D8@O;oN{q|!bt=O6Vi8wW<L9z5s?XjqcUo=9skLySsBU^_HV-V(j-F!%$l3GlD{4w&OP$Dgw$dBS$n1;>}-I~JF3ItOfs828&2_@-2bZk=!eo77ok8*u?9lQ#s3e~l&UHRzo3_#OQnOn9{37oQ-t+AIxAC#3?+ko0r3qGO4!=EA%hlc&$%uitWff;Uz+&D_M0Lj;d2q5LyXent(XnQZrUBG(;HlqKZm~W&S-PU_(czSJxm*SaqOz@d{YZVv6*<FW4JOinIOU1xQu$+?VIyhhUSVowQ!I&_)6_;*^mBHn`IxNzS9MRTma|Pj`k^=Xwc`Z+3OJ8ZWNe0h>LUut}uE4bAAr`lb@a+xnSZ@2OiY*j;n1RQTD4JX<Ng+;urPytz8DfE4CIM(4@Si4N4LOTRs^q88X0p39lfXj7Fh9Q>StwyccZIXKZ{YfA+RFZJM#yDpf9gete6Ps#jea<BJC%HtL;xifMQHU0AlaWvtOUDl@Hh(&fTFa}4+&o+ybZv7(!+>!mA*Sr8aO5l{C{k&L%{aP^drg@m8sG%)9@z3!xm@OESl|dq~=>`fFELiV^InrCL}mlS@T&XJ-cV8tfP@)^g4`a-d_w6*+UkZtk3y{c3DNAXCgP9cJ;_uv1j>$NJj%SM^dCkOt5hJwQ>1-z)pjEZVQN2QjRIUB<#S&2-W-~<y1<xzI65oSNdVY!1Zl>zxklb2uDK=RVlj=%$&T@Cl-0Kq?<mi2-|g4TOuFRB%i6GO&tlWDjEq!_<KvyV>s>7z@D0oEd~c7i}la-xa83<#8>75%7P0VM8k{C;^^)p^b`2)LsKLNp{0~}zWwTI-M^7wli?tTeK<%$xw@4cq0?z~kHTRVs8CV=EZ5;NmH@hbA(CMrFzqxCye^g;D~6Q&g~(nM2ZN@-F$%p%=fK>%rjzb-VV4{b($$>9l&=iGFRCJm7Zl-x<kd~u0@xdCZh_Bq9Y#NQfp(H0ugSXEMNU>6(Xjug>0ymX^>X_Od;=Ddf1fD_oa%u-fsvdOaJ{8%oz|7YNw2eRio44^LEua*UdM93%b94<V0@wsaI)f2Y3iHd6xjqd!An0h>n%$A$JC#AdP^GDN7Jz(GXhFzxRqKK!*&al=W}Py!vpG1SE*$JsMX9Wd=m<rT}Z@Gx;OPD0OEcQd($t`4H7(qCa2{;#-$z=1D=rFVIn*pk+yVh0(Z`Kwl_%9jVToXQ}-vD4p5Yq%k9GeV`+g(G#eI9-|wj&EAvM!(U48tZ%iBkmwp@5RX%)~YG=6LFQ@yz2=OIWUiG&nA8lvy-F93iY0NnbU|Yq<XL2b9BHv=~VPW+IN<MJ}Kq<aYb9lxK%!K|BlUQE>t|qKk7p8&4!UK4LEGTh)Jrbc0XMIN&_E0WLX-oW>mliXit|QHcL2;0y{#swAv=kNPZQ;?&<RmY$&1C$3QN|)mJI?zs54NQ^L_5gNu$^HV*g>4VT;w)6f1T^&ozz%}Wi1xv?0l};$p<3iHI?fyWTA9-YWeqD)gB*^P{L%QWi5VyPkD*&=v5()#TrLGa;yjdOa%mhbuXV(oF<Q=++qj(VOpFu21212*x*1$s!8}p>RU<=?Lt3Amcw;3f|u5;E!zWOV#lJLOUv|7@ZH{U<TVfteb6%T;w{Q3G$$O<7Kpz%41}ev8-pKX{u#~<R8b-PoH$=|8(o{QL5^8#p6d3k@b=GQ(zqXRlcycF4qW3Vo^jm`)f(y?V%iL%{L#mO+zdC~trz->&SPV(k4UnQr<bgikp5_H_JcdKA@J?X)GyZjuFinwKZAhcLAg1i%0?~h?pJ=nim}PAIzP&{L^bCtV0Wu)_kcp{KZ-4UV6cuC>~XzirjQyH;wXq5T@OrxeM)etuL!gVOnNGAR}_9EE${GDqyV24vP3rD4vf>u2AlnpCB+S-r-rb2Ek8^xDXJxua<L)H<#T5L-2CAgmPs$BIICzK8E>^?jZ_dLQc^rxlKkl^^e6>kmY9^N`(v}8nPhcjD-#R81@MqB`?Pg`A{kkrFd4Vu)piRV{Ros8L#zdwp@W2(mw&pMU}&4~ZAripxy_Db>1jnMwata3E7~ARdif32$8++DFkc89xymEuK7|p8W?|cazt)F^i#$mUhGTW`cBzSO#fqu)E7Dd*8rIQO$rIJ;#4{|F_y9$wPd@7UiY04C6_BSP_@S2Zfd-0Y79|SkN{AM9yd*+FCQ@3f7~SZm#$dbYWOaNF>GYO4-;pLWox_tfqBuw^6C+eScYA9@3W(zVJfzouNauY?LpeAlab^MuQ68Jzotj^Pq!D*E?iUPP?MJU=9*qOeWFC<yO(_WkUa@+;6PCwWNpxy5a5QvBMow+E4@4|pvJXm8Ktta3WC(3f=X^T5ReMVwy)uC@K`X@3J)ohsEK^pqvr5Y-3Px%`d7Fj1wc68)8Ura_`LcU_bq3y1j2}=5Q<ULL@)s42mWr$Xajb51+{(JdEIe9OAl4595~3GIm)JhI{E(c8nbj1WVJ<N_&Vsy9O--ilM+F73UkHwqpL@N~EkqXkKTdwo--LzwCP#RIA6%@@xjxuo;7hct0i6Nfx$uC{5)~Fhd+u2f1m?JILXFiN3GLYGV^7^upnLQOjU?%&lPT-C{dq7EzVNZZr&{3jcu{ZZtuHgsmo8c%9~=zflaM92EsVfuGu75^X;wG3-l#Kv0mz|bF?QtB+=EOV5317=6v%nk=z_uqS7rkW)#U<cd)9<Nxm7(%znVUw*{Q=MWwHB60Q7?RK#qzgrG!<HLNZ6mBc%9x!LtK4E5Qs7NOwc7&TlkS2nQ3=oAM`tC88iIBL!AUSxc-Kf3|;V!t0m^`HxcFELq(Am=Bq;RdGk_Dq|AU(j*?5i1YmV1W0kfl?MQjBYuJiUxL8u$Ig>5she%!eu$Kj{X8SZEKf%6M>YmWh&ZUaLS}~~7L?g&(KbIgm!VX9#|)c2SPuqJ-NxOV5F8^evhb0eLx;!6^)q@T?y{K2`Us1i$3~Ybinq#0m&2i<!S;*5w_tD>rcX)o*7g4w;RAzQ69O;j4ufAwmL4jQiJN;2zVn|imr#mP(X6V#GL1~7_LOeA&v_oYLeD;NT^J8H&e_q(iPlk=(suc+7fk)22&2V83+o*pO9EwCo$9bqOc#ATdZpaq=}*iXp@#z4X~Oh1yoY}QyV#%=z%0#5r8Njxk8>b=4PfH&^17;Cl_<S}&2L4HSm>Wc?P7>^7frV$_Oh(=_cGG4hJV3#eS-_#Y}=cvMq0?V?I1h`p(E>f@fy43*syJhEK9sp<X&gXM0){<HDKfOa#~JTR(2ZZbaSy$szwTrV~a|+slPG1zqBWZF<I#hM)%vwgaoOS@$uOQC~k;9#?9(}Z#s@+Xd;)f0geJvIawdD!4DiQETrK-S2@&T<wN=P{kWc?Nf0qJ1|$;4I+nD@nI{rgP&~$vO?slWRX0<c;=F$cZ?|+$qpVH$M^6wKtv*+(Yk|ca*_bIXJFmS>89irGDEJFt)VaY)Aj5(Apn1--j2Mdh&2`^6c)c5hHyV99+i=Bf{0JJZ$%$yh=Ui^QBb+Yg@?0wexl_eCa}Gc`D`1~#wAta->D8mX?G`_+I85>E*f~^(wWxg4uFntkFhnLIsu>XCRscO|tDX&w7q8;!r?+nL@=N%{c==XR#{Puhbfg@h?R64p@-uK;4*>r$y_;e_s!dxgi_3_u6%D(ERDW>Adt&oO63cQxR<vS#&k<;H4DdDjC^Fnf9un{xH=1SvKoE-d(8#cd;(xKC0s>=2;i|Esji04-#tQ3QOjgBBgjp4*?q7JcM67dbc(H<5#XDVK6&9QRsxaNU;p;+gW<i9+H*)2UCAF%sJkSA*%<)`KgvY>7pI$LL@NO?uDUEz+kVuxsN^_w=hjuS*OITAg%SMpAvFfHj5fW10CUq*&J|~v1UEQS_KAzGSny(TvY(X2fC7w-Qt>T3Va}jJ9`pT>tqjRbw7nzI24MMP{#%Y8-Pv35fWduVez0GbTqN6?Wot8}}q=c`|B1N^N-1;^SxAGhD94$9gJfvY@sw+5%aAhnq5k@;XxbfAxx74VpOX(j@w%LkcbZSS0DZa>-5sVTWo@DPeDFh61E?5Q%EaWEEnsnqw8C5v6>lR1{<(mHs_GT4Nw03PVCH-rG=&qtoZCXfyP0_=|Oc1ZZI7&Ml6<(<1_sRxSbv=J4<;u*+wz*G;0uL?FBKuG^sF_<CYTg*NlHqr+S)2?cSDa%w5=HdMqpr3S4q@SCgrr4bI-CooPo$SulQL45)b>zA9Q^P8BktUS7eo7H9>OVU&zxS8c*``mT?~a0rDFT@Ir31(>0pfivBFByt84hbxQ6qnx1nL?QKHt5y7CRp-4C~TACS~U9iH!6ABTpk&x15P7u~;7IMCwg{>onKWt8k+id+&++!e1AL9a-1559BhY%yG8<#Q00v8dvPZsbxYd7K;%JeH^CV*`ngcalsz9vC~6AR>f`I_x1yI){cFhbAJ+X0)z4{Cs%kEt;pAy@c?6>3Y!PZN%mRq)e6Q4e)z{R9-!|DE(~vcUQH8dBX1Bf?Qd4QH>Mx=!U>djf$vj-x5!Ww7sUIU~uTiJZfag112;;B8}TaqfC-i7>1ro$WPbrb7GJMg+qt}O2=dprMH*_>*apo8eIVq!!u)!zMcVwOwd6F(+07@&m`H6{C!5bf6W*btISOlH_4RBqL7${yN`en!s@nuP{>P}hpr(ia!2P!?3+K`CP$1QqxZ5h_)_Jl@&?Wa6Xv6-Hmf&JNs5{|<iATKtvM-52SXZv3i)GrJdMogkh~U!>Xk|bVEVS?wg<M$AJDp7j$9`gf_RV{Dc^d#QZu}35T;qQ8ekQ&rBG;;Msu$fJWD-^J97l1hO~Q8OO>^tHFS4t^f0b+8jGo<)Qzx#*CBi`<clsXWX921Yj}S(Z}Q6Vfxb!q%ZG3u)7SFV>837m0=6?tYhWuuU6vcqUgl4PPq(az?Zrlk1WdT=asR{EXMM;$0m8D<LEy9a>^Nw?vR&OZQW7LRILBl9M-Ms?Jwz*=oOO$Qd*sS!>>1tU7lS@cge#+}URWs^mB&E=hb0&KCAKNu)d_1jwCRITup<SUNIJZ)jLoVO13cU<7-WN(?NUR<-`xx;xXuOfSc18toiBtWSs0+Azi&vPpD`3i{Y*K|u}WP!)n)@cH0}Apeb-JEL#$Otpxe3UE1dRCiT;<;C*JxkJ4ets;o|O_tyA3Z!0=fdU-@2<h0+Nkptn+>A@9utD!4do43>gCDexx(3pWm7c~POYAbgcf9p54~9Eb(VjuXAY5;G>KD2{$TprC{hxI&%O=fL)q&A8m(;~ruQtPK7kBIfM4b$}yS!~_mEiI6@MD8b(Fj*bwiHPHvmyn8Oq5k!%YtZS|j*NZ2x@O*#OzimGhniwVfq5lj{mfEB4JqjU@aSV>;Qdx|n**X)6(uH~#YMW9U*6bMHB1)oikwPt!ea5dn;N!DBS(YyLB|MvUD}Q<%$5F9y5MLSykZSLeA*<p!N=NJvUlcR(Td?D_dcE~vzJEO%!viupc_4(fSN)HT^yCwYY<r2;l?-*&?}ASX8LE4MVda90b{G=842Nb<9Eb`9dHdq|CR$;lw`V#oh6|B(k~XsFx}mtIB;p9SbVog7jht`9@3y*K#^xfp$ZPV?MEJ9@1Jvb_@C}FLSUvdM1r?1du(`3oO?}f*4$p8z`)e@VW&Lnl9WhbrukMN*mJoryJwq3D1K%cQ*|S#23BCS~yYGexM8NDo)L7B=EHlWqxjnwo45!KMgT4#-O=*zWTz@<gh*0{BESN;&!a9j(k^sMlqlf`8fRIpBEX9knL-kjF5><ZNRn*h!-|U0kv4G%+&JF}&`xqNec+?T}r|Va4=1c^xZ{<{)vx>8=Ou(Q5J|k%^W4UgrLh9L}8~4vq;grycgF?o0AF^Cg*;!*&tS*C@T+Sm}YqDqnG-Zha6S1%oe8gG}@lFbMm-W3Hd1p8=BNqMCcA(S{I}VqKxK590>FXz$Rnn;X`PGg{LGrBtMp1h<)SvlwA7}RwxyZzV=cAQ}mG$=O6+N|d3=YiBoq*WTbAhqA9aPO=`C=YEq9+Q;!A9XDf!Rc1nEA<Q3CFTvfdY<h%6ycn4tk;_WPIq?cb8aWDI+vG;-zz|v*0o{QHZZwU2}!lFXfYK8!9i6w>hGF86Bt8*tEK%4Y&R?5<m9|$8Cz;U&a_Vm_sHg1vd=B9+pIjV0U0+flxM0qWtCw<m(qTHAZ`qgv#dLD^tJQKX-c`R*}c2c+Mo12Q)>H`MYBh5Sav7vtIO*lX(8Qmn#Q9YN&MU!fuo#Hwk*3lXoOZdyz+K|CHDeB)bEMKFN9r#$qO^pLaJl7EOWE&M*&mU~-khx#m*n9j_*e_+C`<WlP}!&}PqMed&U3MA}*Y>E?3pP6OLFvmKeCS^ovs@nu(rt-F@Uh2Q7K7^S<%RPz+~zToD*+26YcJLd2n3nd&P%6D14tspaimyk5qdh!y#GCId?O^ZRf1|`{!3Yr{ELdkgm8P%@S8O^Zg8;VXbAhbI?@2a=YI}kO*dj?w%6x&fmNxqHCSPGFsbh-Exs58I~v8*_S_BLq%<uB#wVs*TMJiBuI0@Ts9IFSJt26JR}txDs|<F1Vl;%K`zX1sC($HZc6QVlz`a_fKH%GX=(##c&mNC<X{n3i|TPzfojr31%An%aiXyIkTJFm-I#&y?(2Hm|os{Irf*ODsLbEMH7fb{Y~}9Zw2a$+&xo<>nuLrI@~}on^juhxMX&2%h1kXBZ)_kZaEa#Ww?W9yYkX7bqTk;0&Q`92szKn*G)dZd?M;yc3QM#kwk-Wj^oMxP-xJho}%k43TIj5fz(yHo&<8$S%PE8Hwu!BWaF_^VliPKCPMPg&Uaga%r2dO}XrmXA`N^zzq^(DDwEumSyqBmF7s)^6ZQtihF#648R-wV0{VB4>ZJ+0GenB3qbL#FqkVNSS#dQt_Skmhxq!0X7G!6ePA#)jg;n(?{K!+GS|Z*e9<dEsFe{ZX7&ra)S)UQqfS9FVduVyp;>Qd{!|8kje_v?h+3x9k^M2oWLnN2r3$v`5MmNE7^9M2J7ROJ>%ieiW%9uHqqOo4jsWszbJ{m_h>VpUT*<0bjV45L1%Yw^nw$}DF8tww8H@UAEXo6*ue3<&aVp?TZa9c=k)q6=pI!xK&~IErlqLAe_K0+vxwbcx(T0O&s{yA48mu9?rMpc;RjUpbFs(iNcO-%e8*J>>!<Rll1zH-(W;zLQjMD4gLZZRd=TsRILM!8E#W;7(gG-NzHY??wA8%nWQP3GyZ9HX^BE;xy&qXjXmFSdS9^`(ho^-50iF@;vtrEx!0v>WD3SsUoh8o!bCJP}MO@E?eA}b4QUR)9Zgognb5#qOh&a97{5Vm4HZGZd-rSoHg0*f#0GY6pGg#gDY1t02q1@U_IF(RVyzc<RpWmrr9D{gzr*U)$Fj#2>PXQl3W`no4M3u$TbuBcS$)t38A3wg;dRSEo!Uvk?c@tyu^iZ{_K5t|Uc9(AK0XFN(GdBVk4TqD4gIzZI|Oqc&;9{X&tOHnIhyy1b@CcDCZt7^!cUZo6p*UI`qr6(crr^py8>_D?8qlsRjJcvQp7czigb0sEf7z_T??&A_sFAHm&&yTsxaO=uoL%B5`<EaAhl!p=G|A<x-Q=HI4=eCWK!eapgZ`nX~cC-{pp)iMU9$%b+`N%~ykA4#9)b_`Z36)eMwI17mg7(Z}jP?uR=@$-ODop}8oPw`z#ITHh4&j!9$ayY6VbytI0%)4>1h=%dgivBJd1MJ5IHYK@Rm|t7QW5b0EbXWEHm80iGrIr&cSTj*Y@ae8pDhM~CNF2o^IUT*AW6YIUZLo+_>PAJr;6TM?g#+~gLKUTtWx*vIx_{>!YuuswiAB{9%E=_zJxUh(z&haPEL3lto4>o5&hyw;KQq+Q>>K_At4UM=LFBg-NyhHlUw|1w0>avI5F*k^GwWVNdqX+!ztH2n1tcT00ADT9AQcZ){XEV@eL3>IR_Ey0j!B~E7S)sa+yn67w7-xZ8YI^mBmfxWU*5X2uScltx8&Yye=h`hqGy95w1x_Rr$QnhKMm3OMfiPWC&0NNsePlEYzfc+p2xrX)hIcU&=Vrc@qwaB{}IW5^JpdgZvib>60mAy}o@qe3bJxJ9GV<CU64{oq<>9tzQrrGK4zQJ7!MiT0w2c$K-#}LFU+#99)TdSD|}W`cm(s7vjd%{#T^sIGdwb|9H?I6nUJy^^%2nN-xD(TDhnc;$QyHDD%Ua@66@WNjj=evIyG-0i?#BX%Gb&m`*)j!2R5G_3`9nMR=Ly-iE@O;^earXco_qUPzF*{1IiP6sFYe{Ly#%>R((yTo`8rQ@V)l2!n)1>XwZwVLCfOv-f0Ejn(WCj^?3)2oo_OO{lbJFJaTdT%P+5cFbM`Lim!_|Gho0_=EB(ndJi+NjG0r@w9(YVZ!Jn970#@R<|V6Ej_Xk4fwJW?YV2vM{UI+mi0)|47<BNx(v#EK|Vj?#KVQ7@m|Kg6b)k0YN2|;C7c73nCQzjFOKKnv2}I;CM9_e2VW$@)G=s4pqCB#3@U9LXVE5hbiu_7A~ew{^*+boIPTkSee2?l=k`n7yNigLUCVm@mDxH#-(tok(wA^U&K|feE<L!4Bfm&ySImCs4KR*aS6%s7D=q{G&ZkLbSyo3!o?(L$&{#4aG+P<u7ZakFyxlwgm+-pE@N&bK*1xvpXlZl?4weLwzCxBsp9xK9BU=O;2qp#_Mi$=z0-1R08LFlS=6U7eQ;j1&K#4^u9jwN2GU68sy?(u%ng7a{W=W9QdOSr`ez+;*Kw4@41>r3g%}@MRm7+enHJa~|36M_b-+H@;g!F+WV0(Q(x=V*&6%nnfC>ssV{HQW>%kaRYS<L8pGCawZ=GTN_leZjkC!b0M`epxF%wxCM(y)<10y}di?I5Z<o<Rc6E`^lt^&dnU3Trmz$vaT-9D8Zb`C4@mY82G2dHhyKEtsNP7^5i~#dAg11I2zHk2LMZ6=G4me|#eDDlq<KP@N>^tDu12K`|bSZ1^%b(9?BknpzWir~6F|TW3jDCH9sKu!W)Sa!kqnvEdJeHNW-}+8@x(Q!?fQfcR8P$B^ELCmeGI5Gjxl`Ak+j$ikfdX}1qRI?imB97$Q>n;xn}XS^U7sL}M}@<WLel<b@*mIcbUu%$2zDyX3IlmM_%dlN6lO9N+0yvKQbv>WmrPd>+Rz0WCA<0|oMbfF%P#tUr}Q__uNSY((0VSERH)po$p#<4M?1w5j!s-}t!6JQ_|MTU|=k-vkm!1REpJhN9eXfXtXOX#Q-ePb1M8+tk(7M!vlBWq_~f3>t1;BJDqf7c5laJrVsYYkX7g%-46qlq(D?_x2rA@|sWQ}L}-AHVCQ`eHw5z7^VG2xU8aozcElu(y8w&5;QMA0R^v0QHYPZsY)sRwPfnO%7vC+~#pjEl8{;O%il)1D__WrzqBdL!92E6uUy)^UtkXfGb@iE1jE@x#GZvlYkK~o(zhj`7AfhR(Af!)VW*DAeS6huV7C{de{@?hC0+;Fy?;0-%<l-6b=)Y`cwQGm5@`vJmNku<2<<TWk3YCm~?vpp12##4jQra8;PwS+iW|4(NO&xqf`pm!i#O#!H34+w|OJbZ<gz%fA$1UZg}3YBuY0jN@o*6T_YWD67&lH-Mf)wWb$KdDYmOakY3YI#{F`F^uOu^1-sLRN1R=A)krr+f_8XV(%V-h8_)yzlmO+#9#b@lk^G=gZ?tFxqum*)8;-wS#-sn$hXxi-7#>Qn=<1H2klY~b;(_aFl-XgRS+JQH)v%8z=Tar`IIU5(H}?+oQPR@Z!xkaigoAp<vW>!Kq3Aq0BYueuNnd^1xuW?2?J_W2a`M!hvP3FL$4=vJBAN1(QZj}oJ{&jtNa?h>Q3*rkkd1qH^o*u8Ehmm{TJ$ZcynWY%XYCk$!<8q%U^LiiGdU>2j_5eZF&kx)@?W;kxwt1T)zl`MYVAU+k4~6>sD$@uAs?rFh1rak06C|iM>HX=-OD6Zj0hbhnz1+Sf!J%dB2~77*GNYxJdrYaKyct;$YxNIX6|-qET}-KgP0=UrdaMoB2Ogvb+X<K&JdlqMk+Z=PJ?2qE7&9V3mx;)K~x_$!5PpVo0y6B$a-%qO|}8A8sl<T(<0T;`?A_ewd`qy#BR0^Va_-PEfxWp9Q_&>V_a*j68x5b(w6rg<e5NQRJmU`y}BMsH+`cl($%!8NP9}^;FaEnwz*MFz6-eNl=zzV*&E_Z)`q}AlJmt&QZ5f<5=s_%hDY_Rd~MDHm<ST=3JQ7LZ=NCt4~sGv5sDllVeDRti4Xt<gGC^kx!~vS@&P;YNE~lh(sUhYavc8{v{_Xwn}#LJ@`6o$Kd4nO@qfx~8ge)p3qpU{rox=QuFfdG6_B@EmN7QwiN#py<OPYg=#zizh*7<6>2h7O{wgYu|FvBytkX?O$Vlb3d-nx0W5lG9^4&<Z*Unii34%Z0;XJzaImR3XrK;zpQRaJ`rhOIWE<C=FZE|>~>3VFgFE}yiY}(#Y8nq5S^|($JDZ=puqDN{ONWl9<z_`5$IrwS?8bp+4Mf8Ze^EDew$=&vC*gK35$i+n6mXkfREYh?U0-g{|u#vSbGz$1a1*dcc(bWoz)Kt-v`fitz@KQ^TYx@1P3?0VxO?4!}3Jl`O-m;jN1KSUKCZE0Gkj5vwn1%lFv4*L^PD};AQb|bQaygMliOm6o<#w9iu}e3w?OS;~sU=2G*e33Rn-6p_t{D-+1)wz#gIX(hIrfgbYJOB(DNBH~(7Pv8z<$_3=b-8>#=iGBgQJc_r-_fp=?epKD;#8o`awK|qGDW#$x;4_12SWxCo(_WxnRp5Bo5PD1Gg2g7FR=1&M!G|K|#Bi0SrI@^ZhTfOe|M+odF!eWkc32Cumg~LSC5_$;Dq7L?U@^^?>^0&^*vW*IsqQ0P+w=-lDZc@oa%AvMEk<PQ$QH2t7RK;s!K_b!duRAXdg2$M!Ocx6z;m{2_D?pZ?15dTQgggaX%AxedN^0h2b1;J8BafJANRPCt^h27zV%ot~LX2+=990bHKUctpWYgzA~|CNsTuWPa<P2Aj0>d%R7nDVmuS(tboB=G{R<7%WF$jrkpuc^bNXx<qVQ`0FrQknLyGe|~<vCx}e6tw;}|jp?diJhjpqD%uEH9Y9BNQ6S?ORNQE(5g^Y>AAnL<2u6GdXbcHiJU~}crn!^wUIQaE+)M^6xd8g3NE9Ftd8Pv}q&GmrP@=$M!iZ@VR7xpRN~vgi$rAv83UCl70U!Y&0e-FfYP9Y{t4BD~60`L?v$DBZtHEGpLKj-5R<c^js4GV?J<Y>(6kVf49-C9EghqcXZd*qF5Un|yqvQT3qUF-U3Vc)+-s=#eE%KA+j_E$_F4Y>Y?otK)nPJi$^I?dB6K0^ENXtYxeoUMdN!$yWT8pT!l#f)vK8sqWoY#X6yPJ-##U%9hYYh=6;SwPUvOJdo32i7;GSw0m)oDh@v?Ez9p43#^uhPgdhcs4UO_-uc*h$G(86T%k;m!`JtV$uPb$!kImyt*|aZe&Fb8DL7eI`n#5uzzekzZEvQj*8(nRGweL+4`&ZzyWCV;Ss4x#F`C=5R=;8%fkECVMDHD760*8or7+^Sin!M^~*^Ga##AtOGR+W)BPq=HQ1{zR;&#Yz}e8Atyb2Tu&(6ucAC7PKi^hO3dc3$uEse%XfSi&WL*xdES?&Br*0vR#b8B*gaEPO({yK9i~)LSw%cfUz=q9KvD7$x_8b9(TqhdeT~eFgX7tW`?I`rvG_kFr?pc|qzq5XT_;i=B5@r1lxJ#czqs+<`=`<KD)Ur|qCYhED~(W)Gna;R=4@J)3YSAJIfY+jSDT`TG;K@d+Enj{W;Lk?KCJXWdKht|T&xgN_`c?nS$oEnQ7P`rL9;NG=r{RA6m!eEBC$Vol;on?S69iM^mC)UB`kjA@hFm0jzkjS5f=sPS^2fG<ie=oDxUF6-Y9OamB>72walXY^<`@2wLSHO_|44He4pzU={*E_DoPpw6p@M@MY_pXCmJ&!iBclvO9h1<+P@SVDG7;9lK+D-CAx4Sj;wqi!x*10$62H<!=U~v3R>u4DuvWyWa_Y7UJKQFX;qo#rf<AS!wV@zpO#Rkq=?k$KEsgE{H#=kjFB0(+9CT_fh_fZ<yww%qq$)csc};MaQN9sye`w6KS_c*8FpWB4{j0C&&=v!oc7R|ys3>M5))N2;^9tW`bqU{#r-g@C71WuE}v<wh={aE@fF_WVrg`WcEekSL~*K>@(77p7j}&3Q`0IM?j&zWTAedd<A^`0&_>cs5yN>0Vp|b(g-S9rKNeO)+>kFWuT5CatRfWizw&S@bT6e3+t?j$kd!K{Sy{sI^s-UIPmP2pLDaW1vTQc-jjw7NoOQs#gV2*YjTGHMTtp&X)XQ+t!8>y_&d?kO2uvWsg9!k1csQW~03HV5pfdCT45YyU7$n0C*Z@Nc0cfCs1r!3vV1oh%(D1@EV2B`t2qp-ypFqHd2MaosFanKS1$PC0uniVO5P%fThqQ_q1sveOKm;2&Kwtqq7(%$9fx`v}Ea(6Nc|g+-R{Dd74~Q!Pf(j}a>ch%#;O;|&2n&Hj0x6Vm0Rj*#z+poI4<s}|!h;`5fCPOY1$+<y!wDx4P!U$pp!TY4LQ-U*Mn!~siR2^^J<xD<N<ENvhAEae8DFA`s6=uq^UQ+SPf_VY5z!^RsdF?R^~VQ#D5LN)l8W}HnxK_aF{6y1W9l`vs{MYxO`~SUDEpb<MCFV+sTarQPR+2+idR02gi3v-GzyXLa#MGnkBQ4E7f3?Pikgd5tA<6^thli@wfp2(Gb$9K@s!j$ml18|42#Ni<7kUguhiqcJBq5pLotn!gjMoky_y(%+M<*Mi7}`|?GBAj0s=um00UM53>1o@V3vo9-nnx$1I<#%Oyt9uAQBKlla3k)1i%0Q1OQ@#1q28Ih)R|hN7zA(&vT=TaU3BT&9u2>2_Z6uTv%wj#F(TQf%#WNQDmXK7BOPx12J0Z9Iggo7?}x5IVDp1&gh7AuSE7-HG2srA%#2#^fBT#4GtEI-12@3Dm`%S)D(%1e=g)32<K@`%OT4*QYkciglUnyooUtQUEq(RkP@`Ts*=u7!~J(tQ%Hc0>eo=oMgYpF#Ty8siK&vj;INDcilAyhTm6Zw=_i_GqQMJAv%oB-SLj&M;9=&r30{W=Q3lVV2`QJ#omzS@$YX(b(7aBQo&an*Uk%#;0A)&?h{x8tNegMH-8XIVNX3M{`x4HoUKZ`@MtCI3Rh5DG{RJRbko7mV8cp~l)um3;&N|||_I4oShbUKKt){tUk%C=K%c{#%Zt{L*<{)dKoOBee7v2o5s0w^nhE`<XF1hA_cr}AIoy2tFv5S~-yWwZ7PQS2pEpUg)dm&hQgD1XF;7pg^a#BDd6#endA>c76IbIW?ln<4DmU%X7{fg1*@x%{=HKYFmBplL0R#ZDqqNgDoFQ4AFNm54^^*2Jz7-dXSNQ|@m6*G69)Dg=#r^Z?sV~H7?IHyQ}yae3cR_)jQm((EGGb%aaM@Cx$(xJLIIrsj$iprHpJQFe<A6NDLG7DM75|r|$*eHL))?{d4uHi<V>t{YS@GqkFipb0>no~}j-ZMGPT#F`RK5WgV%}|vz7OZwd>JQl=UY?AFh9gA*ehmnWBU>sG3$-(sp;$^jx<t}*ctUT$Dk}+p#Pjz5%?_wZFlJ(%%fs|`Y_9if|HJ>o;olhWBXF$2(Mk|i)A7E=T8Lo#%-G*vF(5tM{M<GT`B|-aa4c$xQVivbs@TjH_qqpBEE;H>#4l7@Csj&>l0s2R^OWF}S&yxjNfxDzM}QY$Tb<R&aL{Z7xEchjh5|O_QCzjc3xSsq2yje>h3I74Ov({~me)DuIQsnRlvgcFA(R1>fmFpdR#@z?*4kfyg!-dLRq7Q(-e&@eLBSf{XcV%kkgRjDzf`wnP&yde0ggDp;Mk0l7|XOvUoGPTVuYOdzNpdlAS$uQLvc<Jmu8n!#EraaKoggH0kva}ksYe;PQW*dB+r2i=CjWIc(7G&*E#unBwqaV5~Q_tMQO7e?7(9>%Z9a7xqQs*S*7AhYWU0Zpq*RhVVDRb)Zrk`Tz~=Tpc2OT#{)ywQgjB7X`^o_GW-4|`w-J3a#Z&%&5~?VCD&=Uut{#Jo)qW=)v}^Z1^m|E^a9^=?eYieD*&@#3ykX&vcOFI;8g6!W(|_IJ-nRa3QX2oMGEL#SlRX{2yK54B^lsEqo``+^W}2lcRW{{#5)=qi-&}VkBI1fj;4g;0ZV@RijvVl*IBT_4Uy+QxMtG)*7j0DvChZ&ZuwTKQQs8)63wOx1HQ0Q-J>3xSLk!Z!P3i;xe8Zcwvm?uqBA{WD8AzPAkwO-+X(wZu2)(MTTc&W+x&z|91dx3`5I}r*r;`+fDp=Tdt@8Si?!mTO>YM>52laB?Dp3%!=K9kZ*ft*U~HU`ts-MD7=`#mQxWa;T^aJ5#ooGOrr}a(Siu7p;d+yCjNz^#Vxf*JzzU!qsvtJ~#@$QCtFYurn(eZSQ(?;j{x@5MxECdFTMUjbUnM%h)<~95thWBS%S3POKNh}i1cpi734*@J$>8ZILa@D_h6v>A1p(>G4_7-DT7io@B6Lh;nc5c6vR1`{lH(*oa7YVLysZbWc$A$oY~PKhRh)9jmPeYHtdc6V?qi5$Z^}=Ljx-b|k}F95(<?e1R|%^`YuUw+kB-<5fZfsPtt~Pose~={PX3jTvG@&qIWBHbRpBD`YSM0w2!=tk3X+<2U@OXQcn_AovLeMOF0a4{aVN{7N#k0v2F`+FuSx{+-UYjsMBR+!ht}A6DW?w72^Upp8Um|A<O=1Sj8B$g4=%r>+E~(98mWMpsb&FO>pkuzAsA<JLO$zN$-ARo_K_SBF$FaeF5HBJF8}iCkJOlBW@nTs2$`|<Kdu{is$Szi)`=;wDs7q4ZPM>v^stL@6l?pJO@3gkFL{Bx_>4!iMemkbJO`A8TJ{RSx3Y+*X-n)lk4d-s8bo!m6^ev%!Cf5SuH`hWq&-Mk%F(dQ-|b2pTiF#^(s?_(GhJj^-!roBERYNHaVpDnN(x@@$WoOHwYXE`kEZKn-V3E#5(|+tduGzH@M~%3893ePj4Kxm${?6Fwl%m_<k=2{Kft)j<dMBSCyf|F;*cq{%aG=-QVFT3;$2I~<JX}_J#KF3qmxFfa2|i6bd^U@J2?GmYZsmvLk5&V)VM!CbVgRF#{+-bv@jV#7j3WjFL^s&ody)9i%e!{=tu5iS5?%w4Pg^XX1#pYkD_16p2=7vF(vCJtTfcBTwRaAfmPRQnEvF!Zx=Z)`ww(d&K)WV=DQ>6d)`e?ia!*M!1Ateve8d&k1w`DwQHW@1QWC*4bvLf=%w0$du|EPe33Z(0pgff3MrlLj4`W0-vu9fQr<TF_TjgEIsfD1=ph*=mshOO4g?>=GG<P?s?vmnG=%r+@NK>qHRLY}URtyL+fA)uC#DL?+qj54-`#V0*<<V*cBh#Jg_f`d8Wk*6le<?Z-tFaf$5$vgQ-?iFR~<(g+aRa7tDs#GIdWhcG>zqalQ5Z}j_@PS7GUUkJ6qx)?`Hcf+OiyWJWAmFjSq`Dhlm*vqgvV+btP+7Fwq{(-_<~@sj>R0q1a5CEp{QX(O-vN4af-xZGD!;l19YNxXPNm0)UlMx^b$81QE<+i_ETpjcF<#R+|mzc8!AZ-wk;VMjlJE?R|iVKsr~bPJMp0iN7yQT&NiD3;Eh<j2kk9bz6!*zcUINn>L2=@bvBo{3Z&QwN1m-#a<;&s3ET;*a<Mk{Jm)P8CLmZMXuvPftfMzLp4r|?0~mjW3oUQOtw9?$u_Q|5#d~C64i?{?nkU)47aZv7({bm1R>q)S~#l?eh&rjK!aC(Nr;+7rUA^4mKp|ty&MuCNtrw`1<_7@E4e5-A|9|k<m$hekIWs%(adwBah*x~@86v2UL5E*e>V5p&f`0vmI~nd;x0WNtfgFjM2VP^hs5i~AF>vkT;p%tF8bj{l}eSf@X`qJhwa10e%tG;tei0UQE#fnkYCc(wmHxov;9oE6S1?ubv8l>z4LF68Jv3%k$A*DH<NjD<&^0-Q1W)dfr3Z~aHkq$1GTB)VJA)DcaEX;!=NFYK&Lq+B_|j<b0kBr=#)YUdN6X;?1;H4n@T#ZWv+g<T&6hj;4l4VA;()IM{Y<^mZADx4zmQm*+>=%u>y@{nib9uJ2~9e5M(*ez!Wo6d1Q3Kh7{q<r2)tTVxsLOe|r`E>g1Gh{rt_5#}LBrOnzcvkbR=)LP5K*e9g;Ww;e)GGsfBk`d*@)I098x1Li-2P~Di%x~|IH(<kXl`CM`6VtPRUdQwCgWIz|PbQ5Am7?@kBtK9R+l0#~`@;NZqWGg|bh%?n=8$=P#ynQnAP)oW^2|_5vcYHL?PH>%F*P)1Hr=_sIcT$;=(OdqWg^iNInY&i|E)GjTUT?2L5c1RiexjBwJ{|@PCCLkl<D9{6<aYtUV(x8KU9HI#Ew;w$+~LcUrI#{!Q)d+?L>Pnv9S7~(kl`?$dpf>{K>l)~IHl=>&y;v<1P|OMD2phh6U$<25?%0w8mZ^vNO1f2kBYFXA!zLbV&>xW*{)b3vdjHgqJ{QBs@cfCo*xp%Z)*vaK`p%tC%13yn4nX?BGmo3cgw}u@F=R?Aa;3gK1H;CMCz+NhD<tzVk9v?>jfM@y3lltlo;M3h~x9R8k;Y)64t@07VrOfKj)LebL|>TK!X=CiqOT+?qSZe4V*!PP0ISp?J6%!b~I<mG`Boh0x#2k1awUx_;ae3XWR=}d3JrGPSxG=ul4pX!7F+g2bKI8!|X^5(UB$3EpD~{FJgugH<QA06QYd-LS=t8CAd-xvqtBIe%jGY4|9=1C?ZVBEJ*>q=_aq6a4`H?O3$PK+qV}Qlmh)3!j!KXUqUXF_pUK{7?NEgA04eTv3S!5e!IFE>j8i9l&-8i!Dg=3(DQB4?^`GDBsM47^9pQ!V>QBmM+1^1HSHK#Q=$4rc*pC{<B9=Ef+ZyK8kFvFBB$sSl=nj_aI)Ql!yEgKzX%2#=PTiM5V90>uzme(#r#kN0Q4yhiTa!J@){6Wcr}3jn!R+cDy5>1f!_!g!4rV&HQ?C~Sy^GbWC_}07Y}Pzp3sw>yKR7-%6DR?SI^{1S1eKm!*N_qPHYZLw(d4C!9CYfp?f@~j@3|LfHAbzP%?7dc5G58%M(Q`&GdTXqi3nkB#H`S<Kk{Ir#ieyh&$VXPmX8tFUCF5<z)n81x7C4D?(~SmKd38!$6^KEUG+;YRrOpAI8La?`)2CT!|C}-$eSjtAq0T^-eTO*X^AQmT$kYH@n#LsRNwja)awpFB^fRFssrJy7xKh#~V^#yX1e`oek(T0I-uMB!o<N<_)jAkDEP$92ge5T-;k9;2jt>kXI5iype{z7%DS!lMRzCf=NKH@Cmf2BfI(VrA5B4dURmn0^)RDhu^C1kO|$UHoUtcTXY4c-!ATH^oDbSF)q<eLbb|$Zw+&U4+*-&k!E#B5ReuDVMp2x&pt<-k>GfcGYK*>m9a~0y>QMaC1)F_OV%uFr0qzHKsmkG2TX0<og*U$p5WvZ*qnGF;q%7qx&4v*5oE%kd^i*6r3fg@^&3sul^|WpBNXM(1MVbhSU=Cc|HYWrUpt=Ur%G}wPo{wa^0H!w8&Hoc^}rDPZqk}4<Rc8x7c>C8Cj{$#S1KD?$o9b(B%XM)^U)p7oHa23Jk#QJE+wzIo7w>7t!Iq4h9Kq$_YC(`zUsZ(OTc4V5e$f(+&mQ%!Fq&`_xjLppizG>5!WwJl~eH?bAykL=ms?uG{ComC>OMcN`=J%buaq>zzy9QnwqOT!E4#;gTbY+OIn(+z;g%aCT?%pCuV?E{t~fPIHby;+HT$gg<imqFrJ+ciBGpYsk{$b0W?I@4e-MlSH+xAW>Y1~=kani64R<sjv!5_vz^l~i!nN@$CeFCgx`bWb(^T46+7xcmMbq6Pj#bjp@mQW)gC2vrSwWus*~lNevUWToyB7){nQ;9Uzj^ueUUIK$?p$59#c3WR86d2|IC+R9E9U%%dj-UZr%H%ww1v2K@fZ*JkNom#9!9E0)fSxq`C*pB@gD>pmitp29wa=zsNFb$bO!H4Tsk7Y_$zTYibfy4A1>unfx?jS+-IwY90pcid|&kdH#yYog}iVT)q@bE5Y>-AHciWr0B=`>*P7WE^I?}w{a<j46lHEquEaAw?xP`+aMI^@rM5m>q87KlR+d~T8v;*ifT9An&c>j@JUHXFL(UN?@EH9eF%@WbpesHTQ#nykugrQDw}--`GRIyrH))I)A7Kv#|d{;X7@Cb5kbm?VUg3;xw$Zl?f_lbLT5TM?s~iSaT|`uG+8bWt_JJ`AwIp%zisZppHr&HY1}u@h(z<fg05p?Gj0%}=fMe3OiG*93DCO;0g+0U%$b($<4|7hkP^?a63kNZ)9b0PKwmJUs6eX&f(c@(_+ru4JpZILANf|fex8?Wr_6fXoQ4`Bk;24fq^xK@OgcX5O=O<GV@A?n(+EERDfZJ<=dx8_t%LR5Ef~tiAqyhiXYC&phOusVTOjr5-O&B7lyM4>+_EB=)IKGUn~AYaFbuWK<Y~AZY_neFNu93iBEp@Ee!%}kn9j4h8ZNC81c9~M%L9Pl+8|~C8n(o!7bz51CAo^4s|eF@wk8{EWL{d~BtT(eEV9Y~DhQWa9aK%(sWDrj#e;ntKSJyJtQw@qKw&X(vsvhvB5iB9wy?Ak-M`EqegWc`_pM|khX1Y`EZ9<4HDD1B`R)R|Z38MX-8DDxXsWgWOoL5i^ZXT$Q@P)6wsc9~-;4WGaF-`g2_^uGE*Q55AiH~~lo8&PM4%kskvOc-gocU(ECUz=5Imgv&vKWEb6M*!)k@K@G99d{*DGLwdy_Rq(nqJj7xiK@RRsk_Xfdh^hE=JHu@SGMMil9)uC-M+5)Hy(xEe{6x(p_gih_|E{<&AmhTe-LoI`;pNa{{t4Wa=9CfZ(-0x^N)Q*?kw*Q&|Cmh<~tZpbBdn8UE8SVsp|7qlkP90`a85)gagrt5Z9cUoL);_V<P&0f)i>2z;qNx~rgQuKhhKnU>ewpBfW(=~t8IkKE?H*#}h)taykl->3|z!<Z%=ZX!4DJ~FMW?BRdy3f?9ig_btT@-{RTepc4B$ZNUq2gQ$`L6PJvuT><<D(1{16C_nH}$>kVAW&kYlPUHPA9f6V~k;#^xDsD$07`C>#-n$PIf}n!X5Q;u`*1!5MepoyPqu)5m&JhET?KT80IcbRUbH?yOhrJc=^0($EPoy`N15aM>-`#rU)p2tOP`R&k)$%lOJRTZJH!L`gGSnTYB|l>HU|yabZi+JNX^?5ipw_e4y*K8RhhSms)o(Pf>#a3=*zmK&S3zDl!UCY^$KKrVB=0ift7XYqj|%1?GN_h?r_cg;gnPg=e7mvLpd3fdr;1lR!iQye-=ZsaaF?GEgsoIFno+TJv}+92}I5jcb}H%uOm4rMjw1g+&$0l~I5=wr*I<7G~kX9GQK9Y;^*xgxP2fC=b?PYS31}<Cz#dmj`pzgVhEZB?CP?P^{0w2Gl3ClVf3)vY;~1d&90<JHzgi3T@vNTEuvd(J(p}1=~E;18Pvl{sA=yS*^4Bi7*tR^)xoq*o*~bWc1`&6Xu;fi9@Y?*>|b6aW3mH)$HQ{ve+$ToCgXF-{b=5T~Dwnt4&uRpJxo;wWHj1#GxuO3J}JjDvu{qQP<v5lLBRB8j$9rX{#dBR1_eM(^O<jQ8UegH2dj*vP>gG0=oEA83;3duncsOkO0aY7UZxWhiwIyfwHMhjUc;#E}sjfwMll7WT2H~83^>bNR?Ajkx@{9wsNxNfR^*QBuE-Z#hO0v^0`7;Myc9$Sq#G_0<fA@R8UaVg^IP=w1rhy6%32oYV2m9y{?3|7y<<hfkoosY++ZlAOSJe2?q}L;(|^YE5%YJk%=jCdGIAJ2XIwM6KT=_0}=*ml{}L5M6E?_>TJ{q011fpU_ihm?Npb-BDq*pT*cmU);XLrzz7~2Qz{|l2&c<uDBC+ehcCKIXfciRn|>fn@bTs3NhS4WXUQ@0_Oip%*KVDaK~-^9Zez>%`<rx&-`}J!YT2e*QTHurC(6bGOZ!L2-a^)PKq95RZPB!|#@ZeeQ!<Pl**&&My}<$E-Othe#n{j#eQ($xyF1G%ospX(yU(BOlm5RLAGax;!uPsBJElH2F|u^Gaq?{FbEO2q`TIEFy~n=yht4%h$FrMHIOkkQ-`ls;rQ1kWR8Z_lHEq`#zMe6{_x&v)WKe+$7oV6z=q#t(x*9uWyqjt~SIRb!K~;2aEbZR`(sn}H{7;|9Z#<#%Q)=6TY#)G_G9W_Z|6q1~&^S)&+}i&wbS$m+>4zBE^82n2gps{h{syIkR{U8_ttE_mfzR1C`k=yvY81L<=5BF%qk6sDgwC3xkfv^EH8?bHAzRJ1THB*_IFnD)<PszaEkhr+u129+YwNfcs?k2n)(-~cfP!sgCn7(Nyr1%AxIZeR`SZZ;%LI|W+l+9wq_Q19joci8G&Js}KcDn>_DS1f8<lcGr=ct)h=V&oBHr*l8z2wx%}61`h>X051p*Z^sAjK@Gx>qHeYZCm`=7FWI$b)%8Gpv58uXu~OONdBk*0G>jg1W($_mo4yFbnr6e!_ipUmCpzDD(as>SRVJ&se~B|ju^aNx+!RMPnocaNQb>9fP5lyv~AfVMq0mjE@g<EpQQ?--%)W>Y&IDN{2WjJm;Ks208jXoRs21ei9GFdMZ-*Tv56=oqexP=x!AJ&ApQ=x7g*BSYjtlgs|mZOaEq$Is%a%H{`)LYb`_daL?+om!i3LHIhhTL@o+lwnTC5WPoIMx*hzR2jZHJQ5%tlZX1S6jv__e!6!YU3WURVOIhOJ54O89nXS^1s0W-?Rh^SQN^lgt6{9lMwq6VgK*PB#N9^;)u_jnN0us`!*txbx1)%6w)6Q;!pKXZbV`{k%Uxx7NJMqAd>)okz%ea`t7&B%risA17bc0#cjPD{B5IQ1o4Tjyp`nWEGy$Piz=EwC?LDpx8yj_FgW9Mag%-{fsABmDK#$<l2pXtrpHYP}+_CQByVfa!StO>1#8fj}p_0JnO5!dOE@~9wR0#nj8X81^E{D#9H&>jKIJXn0(k5Jg7KKsmi$#{zDo!(G7{*!9hNAo!2HQ1e%XQT0wTkX)<&oCo@pxKuukb`xa~@B`RhyB4ItB)wQ>ZCRJWD|A>#qCW3L>nO$~Q8>Oj#?YRt)>Mot#E<J4ih{2TxJ7D62-zX`<?eW`b%<RqxuOSsC^wGqh`}`0CEI49BiiBdKact(x1~%4{^qZY@wz?Oz2wcu=vIa;l`S7K(zkLe(y!<}Rj-3j+)l(V9~hCGB)s(EsMykE^!*Cce#SR9h1Tp-=BU;c5fOR15-K7aqN@Vs=1@>~6<8Z*EN%i-U%i9lO7yvoMvVsw$d#VJrrd*{HaRwb4}z6jE)OZBkozs<j%yW%~Q+JG8htcJph_H1>qA`bS;HxO2L{Kl!|SK2Iqp{kd{V=g%#@W$V~*DRs&i5poA(8;$;^TOdC1*A8Vja5E=}k<tbyM|U@)vzFZ><vHPZ)5tKsrXFWId>LoQjt?W1kUHo**>2`G7(F82gdYE=oKtpmrcnCp**=|Tgblu)jkB;}%a4+j^q<_u7SFwAtWe;?$x%L)9YOnb%4bjp(@CRG3ZrcJC+WZDhw*ibZ$kd3(VWzMy2aLU=a$qdSL}|WR5Ut@B{yu8se%=hF3Du}x3^`>hX;oU<-bVVBRhP59^v~yZ_%qCD(8Dt@^ckdp<Jye>_~me7^73?Nx$j8$Cgq`_Q;Vob#@r1Q>T))chd~YA@gMT+DH2Gnf~PN_Kw~A(zT|tpx>I>Y&?FPGDi9On;$lOh09d=KPvib=4XYtaerGfoL?J6>P^AWu>y;fo2eHHjSuo`2f3v~XL)QlJp&t5^V^`L!bPr}oQ)0^A-jM6`aOevb~8`RqI`)W|Erku^Rx4|NCI!JFuUEeYj>5*KsN1KvXp4t9Hpf04?iPD`s~i!^zp;E@VPH?pNz4$VLN?q$nUj(Yylx==v*8PjZEdi^mu_%*{i;5nL>#k6u=pP!jyMartI6w*S<>%F;^<foZ0#$Pf}TW2ZW?oBRGsH%Aj7wWkeZMD0*yYAEAhaBEWRjjnGb^icu$(V^OC7t|&rnupwm16LRaHAQP|es&3lIz#sv%)oKKH)jE+l2$>9Q_|jRgpELemM;-gSTLe3v(m8jbeU=ilu~~nTXU7M-#-37oHoD`uqyVbSMS;V(M48%2fDuJcdQqbh$|!ld$4MRb^y;wILi{3scii0$H)n%yivG~;4*j1eAc)%I!I3hVOw>pd-+%AX=<%@+J|U!`o4Uu-{zrnik@@6<MuT}Y$P$k^XY@w{f37_U@kn1-ARcV62%(WH!y;{^T@nimR-21xnGJ`7YvSWDDiaqFJeY+5GhsLv4h{wgqF_T9mJ0<_z~O{uY@l(<2xJ&(fDwQGh6g8<{ti$w?2tQrIHN-#kjN(Rhjh;9FdZgsxQIBG2<Iwl7EZJmo4{3c)vHw~3>1)Bh|;kWXHuc;<hoog3>4tl;FzpT#kPIzAw704)}nz%Sy=dNyCRkv*g&|nhXYdMYBzEg2@F%ccu^#EgX~lts;XLEVumwe$k6^9MoHP-RgK19Xx<L(51ErDpqR~|Z#Gx(KNrOc*<0~Zx)j4z?TKOX9uG*7MHFgNN9Bv{Xj5}FsZ+JEGG}pZr881hBWs#yy{ri(gPGJ;Ms54gM3yg5T&+d8Tt0gyizh5Dm;xGYSAC+zO4rmse9MEiQyYb@JWWmxJd^M0LrLFja_I_Wtut)>n>Cj%`iCv&59RL^=)YamN9uAQ!Jd-tCR5d>##Wo{p*&NJA8X@asuB!(D&VZ1%*9%?ZTl9m7T8#h4US5|rpkd?l`3OVCf@O}>OJqLJRS8EY;hLZ7hS5Rta@ctRdH64MGT?<Mf|xc2JL6!IuZ*Di>Y5u2idi|7$=1<<$R6B2B*m;9emE??>j2pwrOpzhI-fR529_42h(O;Hhdsp28a(70|8@MU}J)d!$SBsGJVn4douIqO|VDwLfg@zwo^lc0DAplH|CeCcI}1wo#uuo`uL`DMTN_y?n3$|O2@>xE}Wfss%G<AkS*D1$S&iQ7(w;l+*B2tswA^h3PgP>8K*3$)K*Hy8UX+V0OLRa92^q~Bm#jzpoek3_jKY(6A8|P#27&slwwMVgRDWu00sm`Kn5_7FaU&<YFVv(kM&_%p|=$uL6huSEkDWhA|zzCvdh6wW+)zDc2eq0lVxFy?l<Q?rPk?N#gb~-6>MssOr2pivL3M8l`T16?!ILSwwBb3ZRG=HvsxPYl*8}P7&50`Wlyb8lBkitR<FJ|HX?6T2I>U%t790zp7ev{>THcVO@l$g8~!OyGDZU{9~B$92?tj?7^W)XS_{quCQouc9TXIZG_NZl87?T|wyjp|Y2{<*=krMN6|!7^g`+&A3up`r;n4ovWZg%spf^~f<Y2n-v#AZfRdn&+^>QD8O5Zo~xKG`~`l-n6g<?0<+Wt&K_Kkcpqh630NYwgkSP?rsqCn8?z|Q>0S!irC&8?qxu*fGq|Ha{(>&LPLR2+5SS!@GCr5|OJc^w;r9Jb4aR-afztMReGOa?+9G-%osCQ^oW@byIasS=DT%D-sh_egY077D=tD8&SEAJ;C9{~Z5*Jy~$MJL*!IYUvZhnxQ?0YXdiIm6Fhf%G>|tKnFD($Rj8(%s2M8^J&(VBIxk!PD*Pro|L;&P_eH(ubDgPJ`KOX=?|V9Ie(*DS2g#K%BxdV9-G{$iR(~OnsC|^)nFqHaw0`K_FHY(^6q9L+fc2XctVi85Y*fjl-T1d?7NpFtsZ}Aky+7wrKGag_Ynj*MyI*(Yg2G|<Ksv}zsxnIXvYt$U=T5|o`MAiwI*-QFU|+ZCGklvwBhU|E^Fm}KstS`YAHEy-O<?ZjO{d_l+#b{Oe((;QB%iOG`zBOFn*Qw+?{T+WigdowyMv&W9#2K2eXt^54t>$QdMbSMnvd<G&sOYAb2F)ttt*s`>Zl~(e@YY3-oNSISr?In?{bi_1&(o{ly$l1i>XOkxW!z{731Szk2&hS_CRh=ptql4=Mi6Vn&Ma#cQbrhP=v^8D5zn_KWT_3=jiBwd@8vBu+@?7(NKX)xezrkoiUSNRn@!d==X62EL!F!};p&(70gX(is&Ze0)4h4hZAUy>!4rNMOTB#2G#a;DKFz1GK(_WqMTI^2~YdF8Y~J?VH4Z-{A6`@TV?-lW;~%(0mo%IGMFmy7g8ug1(1bc%5hlrzwg#G0d<{iSIAHCasuvyNfTq8P59$<IIlQ@&BpYYG1k3txDgYoS*Af2-Fomi4$t>$ziD#q**4unHBh4_7V@XZ$c{suUP%vz30dzaq?F()`%vwxs={Rk3hZ=Mp;MfS)$FAqO!RLmMV$bENcN_Qrv4SL4_cdEwu4k0f7~m2&;`&6nnk}#tCn9^g!vDRzaG7lbCf)C$&_TAc}!78VP<PG#>)a2H}5livrxy@OK1VoOo2p;_Uloq_200ztW5#r?xhGeq7sOUI-##=~m6cbkGbg(=KRFjmY8%+C%3CY#1ummlxGa0z_Cc#P3Si&T@z+bE?&n$j&Ae<3(h&d?!CcLjbFvKTX?s-FYePUuPFMJg$arUn#F#vsgkmB<bYsJYWm&DV*x=p_jCQcH?9iBlk|>ypa1{oF(`(giUA~$evi)_~IX_(E#z$?ZPct!;-T;Yx*Twdxrfit$VsVSnZ1z>dF-`9U5wh+kT&eY|V&`L+N}9NuKpL0YlYZ>A6lg{7KaO-olOyT9vQ@Nq3KQ@<>S%cgKRs1J<+-lgk9(H?*|H9krZuFWD#@%q`2ZBEUCzQ{}UQuvFdZ&o8&*r$Xr+Y!ovEVSOXnUjSDc2&ZYzp^3};T^M$yqQfAGI6~u>qKig4UfHb-_!A4P`C6TIW=^W>h;E(q`1um#)camR&E07osT1A38TixlA=gLN71?AS1GgGxOr0mr3eA0>>G==H2EO5nhh<WF0B1ml<lfZNrxQ|Q_8>^touF8n1}&GY;35H>7x270O!^YbZa7ZRRbz-*dizH-W)t?!S#;c`sy1!V?Ea4eu03Pq3gT0{m+;cjmLk#>@8Q(B6Wt{M#_B>bh7nDiDy=qoKgr3sqWl>FB@^9=Rsb1J6p9~NfwH0%U9JyOujd`1_=KbgUyyPpGjuveA_A+D(d<G>*YuP(&FAEsMHI7-t)K$twOrc16z_bffL?$ND@uod?~d0=L0As1k>(NPofzYy=~24sdW)R@m66b;qcysbzUl~fy0zcV+$uIEj&(sbl)?l&BqDyQuZ~t|tz{X!$_7n{3KT0&9$kVvS~Y;_9)5|cHT0!+<?tMLb$yd-_aVv<EG2cMb+05uPV_>S&=g;E3lEH^0#|c;ZQRk!WE2dndsN#<%OZ`<R|@CW%FKX_>zR=(?!w2Vk)t!CPWTz;oeyIO^9B>@>qmZDXuqNmw*|DyTPNXG16R<kYP391)47pvL21A62WSk&M~cjs(+*yxRhXj+U!@5dz}9l#dr5F`UTvMa{jZX60H5n*a{o`%C6Nw)eGzBNg~tsJP>g~It!N=s+qVk7AQTfZ>dU7!@l@><25L_nkPfQWLOXl6NDXBVL%ubq%tw^Uat@eZVJG05_K^@{n2L2VF<>w5b|8le<L;f8y<pq*rlTeN;<%nqof1d!{Y<wm9k6ID{EPno>k(jDmy%5wh6I)S<anA)d(jodF3Fllvc-V&*}x@UK`F&9sr{=Z>KnRDL;Lc5Hg3l#o{o3u^LMnBf_f#DQKRej7MW{uFYQH;9X30rzyP%%nm`CWXo%iAz{+-nhKpZ_cWDOWq^$S>lp5@716&QsI!k$>>}>Oj)h@Cva>HTiV~CNh6P=}&6VIX|P3Q5+ZpF!#+cpcIr#fS6R0|?)L2_R+HIcs2ELsy2Hn~H2Q*RoiE9i4yx9sfnQ0Pg4DWzHED+$q?h7(pyQswu1$tY&&yH##1)3r>K*di3!ctCibuQumzAMCvEr`yg|5zyuol_tJQWe&Mxr{}rWVv)0+g5nI3$&UM`o<}S+sl<P^qkfCCrN|b1E>%&S;u@uFT2YP~Ysn^erh-DCX)rWNanx}h<pY(Fd@)JOo9Qo^QcXuAf`mONTlLE7QbEJdl5DGaKDGC9sc?U!B&P-;lvwO82$9X0tVX!GJ-w6yp8F!MK#&~cjyRkirbikg)QbdTZFUh*W>sO1dQx<wB$etxp}e*Uf|7n^)z>VjpeFjJ7$~a%`5K>hi}`RzM+@LHw@vT7Nv+&_Cm0=fAPK4a6dEs#f6MXLKNcg_NjlXcazFRdtuSn>0YPP(?SINW;AvX|<OZH`4mpDNq29^ZG_~O@4{hkb?tKA{+eO}*ld6Z<s0_G463iZ7)#g!o5{Q7A6A9vWpCg!<{eN51vQQLQ4CE$&u83OA=gQ~~&q^6;Jc)El>oZDeu^rom1zFHm8MZ-g0ZR@@A)GZhZ8y0kOzTLwffx$#YuRf^ZXg&_6JpHF?IkrY@->W+rxdA9AxI1q{6()xXl<vhCCb*$!W&ExqEI6p*pek5r+ru*e-Ocg1wIG&&dG~_3o_ND$;-3<m7{K<dAAB2L82=EmRf=Xv2T~%P<eLG%@zO<asB({DJ6vr;k7~qejzIWO8~RV(im3cc9gVpGQDq-ohB^is68?cnNk5RL`wV?as!YN2wzSv$V@45+aW3to}7?<l^^c(2kayalYC}+O|>LT2}~7mViUI>Wvn3a{Q2rZDWj^!oF5r7<|e1G9I_3=B~`b)@1oZGk1A!tQlYw6J+eoQo{+EYhOHNolxz+4rJ<O@LGy-sdnD3=X^GrC=wFKoe}kAeOAh3bf+P=&R;a0jjldKNKecsZA_C0X9%+>>`#|(R{Kl`}r_Mnk*6O<q_(BAEB6?xX>l)gpcszdrwwIsSK>161`1z=JyAkH|a=~Z_F}_y=RNmL{`to~QMJ1G@G1@&V9-_qESU{R88eDp>dQ&b+P+K#G&_o1(x!d+>Bcff9^^yt?29dNuSwSven)pr`Zq+-I6(u)C0BYZ_TSQ?#CwUeo_b%6j`#c4~vPWXp1?<1(l?|0-v?@>~i(jetQXuzYY$l9*&$skW70DBlLX%Q_qC`%#R`_FWLh}Aqc{@{rifT5<aegQOdc4KbMdlFt`74nafm-30!tW-7G<RFw0CUpM;|hOt9c`kJ!mkCMV9v)D!Z+@aDm|N4+9@mcPzGChbg()-KdqZ!g}|Jl2^6N!cz(PxXB?zXTxXkg86*WTo1zcs&!{>^-i%|(r~wssuitEYM=kr%&FanvA8SS(N~WChDGcLwYDKrqi%rq}P}oc`%8P_L!T+*-tAeURn)VL(yc3&2H-6H!rqUh3eQSl@zbg@0hzzDkobIS@C&5Ly4Z*8_sE44L&GwbT3)Z~U`L!6?<1){(XuqW@iKA=>wm#L<)(w`d)r=XTrSjwY|4#?dsgJHX>}jHA6ulM`aphk=9!em-Oe%^C)bm}5l9cHO4rIy^MQ5soeQc36Y7AL;f!fQ<w7QRuAqXsIiTiVrj&s=2;^fH|JM_!TC}80WO)=26ZrLKk1^dFeX&`c8*AVOKZ!W%ZHmv*)1ss>jUHp+3msu7IjNXpJKrVa6oc`?f6#z5C_0OP_M26GkQ?(jlqBSwJ@d%R~4Jts23nRfk=!ql4yQopBCOFvxyMg72{sga*{~kqw8I81R^e46`Vpt5#8&1SGNKo;Ue*4z;Xz~y5MMty)@}PFf!&@vMEF3v59-{`zJTUX*#??JWw9-B0n`kEwWu6j@d_wmP%-}U*E)gkV5vo$MJ+V+{EOU0@>zCG0Xg0xz_OwdAG%gNJ{0fF;{LhY2d!5)zud0u|xLu&5rd21-+QUH$V5S{6r97IP)z1ZZe>PhLvwE87Wq-Z!88+HNEk}Zi#pm`~T=XO=9myUR0wfCf*c%4>`+8+k-(cyAS9T%b&GO2S+~^s%Bzvl0kLQ2}LMK8j=v{01RlLXWXYStmq^k_iMM6OM!Ku5jVfg?SEWE=CKFOP9a7us<h=CMk^$e9pu+1CWz~Vfgp6yyqV-L98ksY_Zc+X=QMtdHZu#bCNq40z5?tj__1aVvD?m?SoL49t3@S+P45=&_3xBXZ$sPbm!U;e2-{F~QjX#)#9{*I+OL+Z9E;$Z~Nrc)y!Kgs7$-4BGzZ6pXWO67Ds?HB&MCL?vy&5i3`3UTvIjc=)mY)Twq@wVV4TfP(YDilAm^!t<$JxsZjGjOHN@*i_^dZC2w!B=cKHxzUo+5om)3iw(odZqB~jWg;>rB$Ex|Ir?bqjl!woI`Bx01eeo`Pr9v7jjx~9dDgd)Z5EPt5h*zXURzyB3{yu5Je~n=Uk@;747nVk#_UuS+NB)cK*4cqt4{-ZuifG;$!&OSw4qw%CPv$_kgt7&&IMuWC-RC@TIRO0G<A4g$2m;dOU_HTH@=(_Ja%lP-?<ouTaA<X{<F-M==4j%jAPEa~*w>J063K?|$WzE8bPeu^aQVP$*cgelnSiCub;|EY{Wi_$br(F)`m7+Qm47gjgM5uW~FdRx?}IGOJ{s_&{zI1F|~ak=QYK@22cjTBNz)7+!Zj_HY-8myZdg%I$<K0YLV+8PF;c$|EB09|xu|g+MTOtQ`~UfGtSE0~i;O#c0mg@>?Owj5gkKulV#Y4VI5&LC#;2bBjYp#k=n;ZX^0sEM8%P`a=K=Mb6P2z~oy>1xdW5Zitq6%4yXf>n=o4vi6f!O#6*sW7-jsR<W`u<bwI_ZW2LpvM5@I%f#@Pp+-NjeUOicmrBWKEt@5c#6!;QX%(=6_r8buRh~8LjSzSxlRoa@J9phVpz(l4Ok6p^bC|~&)e-%Dj}_db4;!WTr!6H;Ay?&H5$Mxc6p7PyeEuN_rL+{5xH)8=X1|dH5|hZAE0o0&rzER^{DEzXG!RC;aEXEhWghNK(#vuarVgZBxga4rQCCAlfAx>Z(!uhB^sKjbKs$Pqg6ECd3|gcRVEondHS*)~F{JF0p@jl9DZq?1Fl{s!)PG{Mm1$6jm&cRV01Zm+FYNIw90>t1fcosr8M7Z2^87A54FCbTwFZ{%5{jNoOL+gjr6I9>lYL!XgYv=j^bAKI4D8Z+Ot|XRn{Qp3NC3vR#Xc`qfemJ!1qy;0p7Mvv8NX;p-^8!UKULtVi%5!)wrqB>h{BWj9HN=-MiMKrYZla@N9(LAX?KC>iUoVFBW0tsz#1zIp=w*pg?^e6kT#%Ti-#-ee`YqRz0&WfP2PI=L|2esxvo%+I2rsR^N!y-@JJ&;Qr%?fsZz^_l5NbIW}|Is%~90N;owV?K#umQD3786!AESsbTJKNZgTMrYwa6Qmv$4%-sy;}l6*>DS0SAFZq=5Gl1+7hk0n^BLjOq`F5<ShfY5){2*xOBNtQelSK*5#gVMovjF%pkL69+pQbD##*#_0BUMF$azQn%^if`j;Z@k{1SUIFy_NRbRA+KdjdT~xoLzTk=!{SZ%HptnbC$gad7THo{k79u`%;TAcIyeuxKde*(5=0vsnjfg#hafoWU*KRlt;Ge&3CQEM9}qg5ogA#7(2;Yf*wEkr*utW$N~0p8=RU*lSYE?Sq72-lnPPuN8QQ3shNKvY)~dCj=^~2FF&AnEf=3k`v>CCF@cnzrZQ)3BbM8|O;y^AXO5*^^I)>LL7y^JUFq}hdQbph1+{6h#JfsjOj2%TIYWSi1Tk2+qH_#{s{{zkxSsg9Zf?@~hXB6J~_{4ezP0KGfjD~RS2@+Q7OyCD9>C;($eZv;uCq*bW&0*poij@|VWA#{d;X2TcQ#TtN+}>|C7+$-C(7lyl5vPx2>1)TcxY(x$SGMR&O@9<p_^#Fo;+iPrCg-EBU~spm6**JCSVq<b`}(L{dIkMP9N`?%<kvibPiP&zg0<p#Rj<sDdYHUVeiHr_Z;WJ`mgS}xK;a<13tFBCrf9KsFU#S4*->6xv10H65m!QnrOd8KjRGQpUNPOje9ieU!1`RR<X0s?HnDg5OzJh3&!YVC-M#ou9$35@o;xS5?1vTBmI59e!X;$YV_=hia@w-EFoJ_SZT+ULGyatbo30U^li@SJ$Eb&<pc_f?J9ryLjF$K+(|=F{1X2K%iZ^>IXaS1vyLSmwm2q_GAdb<q7Wp}|Uj9<51~gIvb8aZKCPcB-SjG2|lIkWO8^)4*fosJ9onED7kO8Nez5l?yDaSw8+hYBXtb-rTFp;qg352xFS5t2bF*%6F!?K$Tw$XOE(N0q$HFW5*`WGeIw8c9_bTPy#AbTntu^yJ2F0~Ko(P1aV;|70QtE_c8p__KMBtQ`XJt%01kZ1>s!A1vjGN3mwVmQp!{24&6e&PcsqtsXno~Vqi8w3yN3C<8e-eDRm^t!;GfKMl%m<o2X^IzD%3fN*4s4hquL3y2n-J)D`tG@k<BnpF~5aN`aqnM!?L*ABP5)`8uZ)xH~2>4+M+uzE7aTus`<y5U(%Y86h<KV5|_C?K9jLE`Zp3zFjzdjOe^9tu;s{&7E3r=<6o7+pJnDIu~I({jQ1?(`!PMoI|I7Z1~gDJMdj)|0NtxazhsLh6w#CS4-I<}5}N0;h+X{?jZLw<x-)kTdDiYzFHV$DYNYt8=q%~)KoYxg;%MAoVyd-l$1a-!4Ne;u_jfIq~X%e2`5)e*ko*g{Hulh*E?k~PDk5$NI3l2`6Vdo3i}^2aWW9oaF>j@r$gX`VARm5z!hm16o7yd>~`vKwA0eygfz)?JS@mcKB|if!!z3-0$f;;z)TtEQOhcz`H$8wm6Uqs{guLxegotTEK7q3QKTjLW?iKqv(Ab}8#R(FkedqbeO_!Z=ERH-G{W1Aqz|m%%{WFpIJ@f&a@*`?~^K0j?1*`5`h}ov<qO;0*<4$=UyZnb3iyo;V_L3}h)ZfLX<en^uPJq*l4|0=sJeI`*(<T53kwc0IrebUXx9i5{;Ca_takMnhr_fv~};#UVh#XXR|v_@EqY8^68^2|SAJ62x~`eR#s-3pqq8i8AHKA(0sniZVrA?TC0^9Wl(&?UMydBUWv6S;Q*j?FRxkYg@Vp3=SKWcg()$RIE#dBI0YOLo|P(56)WeO!GsWdwBFO9Ir-;M=Y+u>P42{Z+@{Su^<0a2bf>`Nd^k_VI6-2xFaXY1^|Tu#wp;ODk?E-5^W=c94TbSv|Veg?ha~Sf1%o#fzsTY9Pk-yX>3#`1@>_T4tZr_AA9l>LZsiTeH==)4V)Wbf)C_2{joL`@i#e%(udqq7c<j0Lp&bTwizMfp_3VP>qxS^cSQb}KSl)_(R763Mtls}^{e3pP6Px_!c7A+DGgyO)f=5*?y1*gD*swn7gp5Q)3^2`4Miu*ejsr>3rbOc_=1xU$xHbh2@=g;!Eg*SmvCD)@AXUtr!N6qq&+b``eb7$T5p%c>{in54qeNJmBo6F0E&P7)Cf-8fh~mn*9a$s-6krOFwWkBg|*Iw)dHCw&|7(grjKj<_EAAAxWgXQQESGl;7zu;z4?e(G89;}0~lDrq{kifzT{%d4<jFE!#?Z?F-NgDQcfG!!saT6Wx|^qa-aLn)JNaf3g5@rzpIAM6rd?v&X4*<fuM8{-eu>FIxJq~;rR5LJ4_t3YB(AURI;MP6y=lQQhv3z5V%76G@CAU^g+zdVxr-&AuTv##}?;|t?RSsm@QToh%*a~9VE&Aa2Jp~5<VEZIjJzzt6<#+z<~C6ADL>=hG&cX7j6dCV0wRg1-l~tixP4U5K<nDpJH526t8mm8E|+1EUqZG11n2G1~=8!N!`z<NoFKcgSGTZ)SdMAN?~cae1zQ#43r1-<if&kxwEyh=?G`W995%7y0CMg38w|Podn~xvYdCOYip@k9&;Xvu8fD$mM**Qrd8W5e~^e>?}I1hk78w0hpRcE6PkeskPE?=KZXKKd}7Oxq?hX5GuRy8ZPm&O%$l7!AF>rdm*q*C7zm%ABY`^!vd0pWLFLcgDM87;ioU%=)+6&R#$`p;m<y5d-;DV0H#2p_#GzW*y|B^Y{=22(qfZf$gY~1diJM^p1|_iEc(5D+x+$_?(jx*~pBPIood8x$T{LrnAiqmW4YB8(nBd3$q(c^(!BjH(B}!q4xZI-lKQOVoWNSRu8O(*|Aq#oW;Y|!*-9Shi9b5<ZkIAX=$Zb*1+7W^Fv|-!mUMsBoHYpdE=`VXveLA)!HzKrQYt_l<G8(E<u_OfL?a)9U(oHQhRk@3A$ib~cYd7%GVO-!8Mbh8)$xjg-Z1K)Xpy`>_E#HPlU+@oZYQvhtw@xNei#t#Zex1`h_@hv0tD$12|4$p^cOpu5dE8u@pDWI4Gb_mTV^gEbP%lU7P7ebejxlaTH`TW+yXnO{f-uE>2z?jOm-6MzFCp_lbPAOdx*n*n6dY(f%<@t6CKFqx<@X{I5FMaw5Gx{8e}~x_9oyZyMtx>hW@?~w82&>K^5IyWM@3jF{0sJ(K>9UGbbK-hOzRv8ev|c*FvJIXWLT#3aTpApCX%IbX$UxEhzBi!&P*eeRa;H0NeHQxa-7^;RAl!!rIZSgi0lnbRhfu>CN8e5>P}qPJl0g<3=0y(wzr2*ech%8*vpL27nRh72C{Cc43~(=dQjaR-jroZV;r<W#M^OlLXsoIauX`-&5+zHl4#dDOb0MP%}6I~Ga$^?z~^q|6|49QZLoWg9lR`^T@5pC4I<&k%C@D{6P0dd`~;#b)dl`F3h5K|^Mm1#6C^v@@AG9^e--DatWw^$&t<8`(KpH)g<s{aFD6znExRf{lb*KcVg?=+<>b2zG6n!ZfF_0zx*BO1Xe>6rNP3kvXr0^V6wWF!Yjdy=dyDwC(WBGfS@@`9Z+>e09myC}rrrkQLD)fHa0_xLL;p*&Z%IRN4@+PA#1UKWwQ^jfErf@0#N&zy*wta?Wr?u)8D&6yN{U0graflG0bnQKEi!Pvh&XJr6Y0Y+_D_tbLW)u#mcUWs8Yk1xCWzdEAHY$^Bgj;R`b7Th8f*2k03G+M0ErpheyV_-90MchKucUGp;C(zKosYU`{ns(s*+w|eMA{}$#cV7U^3W>hRcyzx&2`8<g2PX%^HJhLPxhOs(yZD(alS3b<&B~MjxID5*uXXy5Ws{NM&@P@Gb@qn#{*n`>71P=ZMNG%HRA6=nF+MSSrshQ&cz~5FLWkwK0&oyVFbfw&BStU1b+0@z80=eFW2ZRx&{9c7*xm!o&QZeh8)Px11!pJ)&?nj*pdty{M>S>Dkl1g15}Y12r6o<@gGC7@3zSlD^A;_ZrwD9yZfsbsW%TI-oH-O6lQc4k1j!xgszT9o=FXq!sZPAE{Gx^&|I1GW;hto8y0JFX|=jF$0;F)I)m4k`R<6wbBdwIsg&p2>#(nFv}emoobS+eF4pyXV+~3PQ=n>AX*@&%VObE&%E)hRZB<C1Y$w0nM!n*<&HT!5p|1;{V7~B-ht$1ez7LhqVH-SID-IHaZyeUE5&Kgr^W9SiDKpNzecbR2q={g{_?3vkf=|#?bi}NV)y=1tT;@C=;{x`#50!Xk(2LdG&mUN8bP(p;JBIj8j`$BXAlQuhZ6qQ9T*@PVG^r;?VrJAE*DlyJ;Ql`hX+*Swqr^ys=2xf)RWSf96mr~=VVx?W@?hip~P*VG=U*eY8B%+7V_M%hMVHI8Umol9T;!Mt)XqSzG}o8kw38j>_ksUJ(s)$o!qz3-IZ$b9C@0WU0kX-Nuu;3be~=V(}l}Hi5uOI%y`T|7|r%y!|f(y#@`0k!FwZRTIZJotrBw_yd7Pi=6C`3baN`q8kH~FnH%C(nxGG!S2!>HgCpArTB50=fO#UFYJIn9XVyCd1V$X6kdT2=_h@3aI0e1~RBG1cqamvG2Y%_5mVdPtf@ZOJFa!8FA{u5(JqAu|X<v=<N+bUTPkB{OA4W&!Cw+s1{4tpjhEy>~MJaBeoGmrH(D|m1KK#vANUnM*z($PID0|xW>RX7IDBUkV+%DLNf|hdCq#D2zo$g|LFECOhgagYql^HL_C^^e4RSO_jn=pd|)rmD2jssp8tQJ?NtsS)<HQ>>1!!Y4_v9;>kfi%d!uniUjkaav*FviD0EaDxMP-+Qp86zcTQMdSx-_(FXAIlISAMP{-CqvWu&kRSw{VW-J=7p^4eqjBlDG*K<Qj87dX$iqwU+5*3e8I#@iGl~+{GZncU1|JJgpuEJ_*<#ZUrU<CJfRYQT3bb!t3*eC|7FbG(0;3$Bka*H9Ft9E*bsjhjkI(9B+#A67Nt0Ul8TPAdWAJm-tqN;M2=T6Hj=5GP@ZNnY+Hk!kC-7zH-8e-;kFKUab@3GA6#)QS3|r5B19WFimx+>x}A}20*v;TRFafgKNjf?M-4~}4>;*%v!UPyAh*JU(&I{AHJi4dg5ks_&<F2buvUX(^nh8mL-BUGG;KKKj{q%|2`noz>lmH~YpsVR4;2(~nv^5kD<<%m<nz<g^WXu^^MUq(@J_L0mGG_t1>WxGy9c43S7ErvcIiH7SR0U9p<kgWr1N8Kl=BzuNkd%gydopQQ~=sK$Dd3-B&uK)g>%iM()B?kijq+qnBrofF$tkj3HKMs5k3Q}ncMj@Um?4=6Lcl2wUSa?A90%nncRSNBr0CBab>X03a<et+}Cb07*k@2f6~%<LNgFxS_zrjDkigr#87O21+%S2CPQzEu{CnpZc{+I>xG6fDvU8UDLbHpxcc#)3vKI>)vQhY;GXqF9W=!<gi{65sb3>0*@Mgnw&sLRoDZjfDYPEkQ!y#$BXwFM9a+1)RS)7iWtAJHRgYKbMyY%AvV!X%#JE34xQS4c8j*0j=TiZPZ-~UDV^$R)jdseEbuIfMrL_W}C}3|el6~zI$OR^tMTVcE;G|#AvXko?FC}r_=QO_@Br$a0_UeFg9Ew5DW-<<(wh*EJA~`Mj(T(9wib@dp@5`-2T#2@8v;JsuRuv=@M(eZ;rui#dr*E*ruNyxmcnT-4DF3?73{O6z{gPUU(=_;hGK0f?u4Drh!6ysKte2konFTksvw$c;ytu2h8Q#I#UGpi2ea}?qLqvfXUP2xf%<HqyP1{5|dhGR+6h7mn!$~aG@zNZWg$DO9L=ANWK8?Ob*2SDhMt6@O{U8)ATe9R-gQhEg*HfzXa{whfYbTNbk<HF;$Ak}IaJqm?m{!Ve!M68pXF!Of>neYK>i%@Ij}BBW<=Wt-XbAwDHL{&`NN%~jWgn&iNT{90<NHp~c7n6puhxOA=}0WsK>dW^&aDHz`A|bH1`B5!ntwVW+;bSaIzx}OG27VGc4k3lqyYD+Jg-59HuwS58^-Sqk8QHzlnXEwzk^wt_2y6)a+qF90wTd>F(F3JKWrSYCAtg>aVgGhLs(uau-!&Q!W`QWnSFvpn7ooP_lursxk7Vb)FfH$Z_!Xa60>~s&J+$&&MH7dw<mpek##bs68M_pdY{X69fy0|GN8Z(4?b{2ni72LCRJfuRH~(dNR-#v8Ns6(gQStSJd3~@5~{(NEIJ=daY(-&SUg>j<Cx`K8KRmHXks<}W~TgYUT%=KD}C@Vw-Fe8z&1U=<HV;M43fRg6s>>?o1o|sOdD#lU5(ISD>WV->46Its5HzZ5#KRqS;Ok{lIp=pKyZQ~{;ZDOPL4U@q{+o9ceo2wj;x$LWvM;hO{^E^-`X4*oYXVIZI>qcqR+CnYDHhLsLD>;g*F(@Os&#)WiSBJ5)Gpq{JQV7bpHL=E0Q8R6vJxU0X`%LP;XrZB?<y9%;tc>4@Ft!-G_cr{P#8#DvF?rrd#;Sa7pd54}7Yl5?B@)+-T=~Wd_uG^?`(pXrN!5se0{{$K+}-4O;XcYH#f$9n(Y!(sRVNukj0I5M}HkW}!Rl7$^qc%e{4B0m(!0`_$xyrP|Bjl`9K0w{Z!?HrhsR&Lf#lKPI*vGaV*|I0DK2h8<N1*YFH{-`E3YB()saR2~MuZPX8mQ=`B`@|pC9?)(2>ZTo&tKD<4>fM-8P2@BISP}zcKFC~qeuF1AcBk@+p;(puBD}ZH5qcaByW*#omH{Q|VkE(+?1b)fa(YOhvo}1UxI~)CAV<u=yqO0LlAu&L$7@{_){1ytz!E9Ip8nb$xirzqOzm;$&;n-60I`wc3$~skWXHl89XL-}|A~m>XIY{n<t!$>PHrbnwg%ulU(r4R@2+FZ5j~*;w!0*u;M!XX9;Nc_!UtSo{Hjv7aUFfTBC9JM#PQ7bYik|3HTSB&C9TX6NMj=~&DL!9z`Q~CD%2muDPi9=t(<*^32qAA5-d_fnADo!=&T1Hju@W(+D7)oFw^1i=N530cc$p~Tsa7Yq;iJ6_5nqWHgRxN)Dv1*IX}FgigM|Hp#mU2+utcx;PEbi#2v(i*Fev%~gcd9f=leV<=f0=Vi~0k}GXmF(`!zH@7g=jjv7gRw5k8g!!baQH-`@@Pc#mkkG{nhB^qF(O(E<4QUqzs6g3bZGK9i{c)May3<xo$r4;bu~)x`=F-jgS(Y(2$>6Wb9N{%4m+a0UZph$k3DcUtWl7`dn`2KsASpZlI21FeX^Sa1hhxJaR9a{(Z8_d7NT8<)e^@X%^yUY3)_wcg%HD5foK&{rBw6!3+v9U<A1lIl?ltS&|tAYf~r2uxn3)R8bW3eX>fCK05z_k@-LJHD8JK0IW6X~@uYvXZA1(56->S{&<MX3*3ij|;?U^=;5-olh~&i1lqJ0!JqKVl5X4ii?&D5q`~c(N|7H1?-oQuRJ^-q;Hbf;g(nntx&=m_$ku!6{)+GvF|d1)A7@glHIZW^Raw#Y#)v7pi3f^8Y5OJE2|N(A>+5C3F0PfV=?BaRZ)po>D{%O0x@S*z>#dJhBAspj+QpHl^{r)jT?x+XB=@?qDq;;CS$rwfNzW8Ux4D88!RI$%bMsWqPJuQR}wd5EL0{AsO4pyYMjd!6sOTE8H&ue-S;)@jvUMiR=;2bv<pv4+tl#Kr%T>!70}j!Q4}OWe)GS+pF+W%{y`+V6E3ThVqa8E%jVX&y`!)XqFzBx+ZGB;N8G>H{tf6t@=AAD=O|BGE($U@!Xy}uNJKvY%23YX(j*nQA$J&kD!U9aOH$wskv-$j@}gll1g?W(rs7ltk^Jr~0f-_J$07y!-2R_QA7@!gvvxF&1ibd^+6BAGF9s?58}O6gs=^*-y;!r~ni@I+N~ZzPw$r9&wG}_9-O&Lagl~YCXzp=PqZLOqkCi-kshI1_8dV%6cQI00H=y)E5w7GumW<XoW8FdQosIrAg~G+9>yD$!yv&~L?ii9%8-<zFEAGwP#*b&x5uiHt$%QbD7exvmEGK_u^~|)T62wL*6>4GpCCnE%V#NV7GH`@4<CVmVQ}h=74g3$SJEj7GjzDWvI(hbyyV!C3eUPnYz#U5iWb;Zg>-61cE0QRY{6Kg~Hgb5bxjiQZqTXrm+d&uqS!I-AL_Y341_Xvq$jGwui0JZTXU`Nb#v(pAB5TnpBXA1!3iCF6{L+4(h{lrqu^^7ofg%tIpafOlS)#lXD6_*065ZJADG)Yd7@NZ0A5z(xya>=2Q0RJ&K!YjGHcPz|<D0UE_1KJ0D+Gna7bBToD3QhaI|d(VxPvc~sC)Hy+oa9sVpqooA5F>HZUStnm4!?}^vs}HtAn|O+Iqit{%Sjtb`5qvxjd4?GzgTvRG1ZW9nMARaPQV@7NLJ?H0Qz8fFQ`{e+;k?pYos-y^~zd@RCxe?>wp%ogVVMHk`JGbeb15%qiZ*SK12KpyXSmL*!ZZf&9!Vg)3UZt{b{N2!5IX$=!=BWiJX<Et#-1$B%E<AH%6O;?WpuGmu4qL|l;hhVtsk&+rs|AxmQx%sgQDpwP|=(v^MRjuZ!}dOqKzdK0C(5ld+8=?6Vef<&s^nm=o2t(a~&ivRg*@cCxgoJ-GpkzFXW_P3qMBFVioZol+d^V8?!ShgX0?tyB%_}rbbLrA-R9>U7YB<OL8PR-BmxYT)wd*R#SmOj~jK`5Arp!<QS$iws)h1Xnpqn8nhC{f4m)JSEnc{PSoTmh3|Pv%-uz#Q3&CXvrCKONGFY&v95cYp{m=EM1DlBnw>nyL$Ev`(FnI?`LhmEN6D6o7=@ce}9q>UOwYE%T5@dJDL9_I+kHck^K1%8d(Z5_ThOI%@L*mF{FQ5H+lga-I}BgZnoYrVo}$IKG<ZLhbT2?ZN*FQy>cPr9q}+1I?vOJcFOL907x-u#lnL35EWJgj|74!)TQ<5#X}sRQb^dar0^8>WJd4YwuYxfW$Ua%nxXPIr2Kj)HO=tDV%y~YbPZJKg9IUCtQV9C=npoS6$JEg?;$GB2(u))Bl~_(rs_omBu4$5*K#8?Qv=kVJwlcGeiad>XR0#fb6M3E1YoD(g`;6dketvFw#^gtf<>hk|Ym$h*=k%x_UQjF(g%`3>CWt!!N6BpSXn|^CsR`Aap350<<eE8>qch%zrt-Aisskv3hGmS5e~3e5qsIVZZjrEmQ>sfO!WyYoQm&O1KGOk?TEJ)A(LtS}%)I7poCnFylOms&`Zu?%AQ#3dLz;tvEA|GWf6@@MR?`tQ1cb)nj99EvX&uDJ`f=1EEG*wgi6$u?Z}hLv@ikWd4E~3tGa>A<NO<7}HU<(`<`r#gnq)Uw(M$!Wd@Z1+5YC=NH%2i)qnsmIIS`TpsCuFmzR~V0mYwfcJ|u50a$zsI@DVsVD%2AI75H*vjbBqNo*%qN?d<KO&M=I{1l2zxm=Y_&E>6ROn8%*lt`Fy!1gv-w+6kLY0%aiXtO-bovCheWW}#Nrk|Lv5m+%wYAZn3`jaZ7*=A59Wc+MCFoXO9v6|WX2t3tn(1)G6C@B}w&t(9?6moU>XZpw3xz^NSfo{GN2sqYGo$TAWgYB-c51t^h>`x4D#!A71Vot-mT>90os{^EcrMghchew^T1U6Ac|Ms;1u10D=w>f)5Sf!&oJji_j@4@8|0SX}Gs%d!9kf(fcRx*%q8px9JcsEK9Jp1H?@wJ?Lkt$-iRDM>SsbQuEbQlWxe|7k;V;Q9JZ?Z`J*HaCs@O4NNF79N%aW{-5LmXpA4CK<Ey}`FmceU8@?aU5th)Ng=j`h<n@)@c3;BqusI;1+U2qgd^!VNno?&%$yXwN|o95?>|5iEiJL*_B)D;z<YT3waq?~^!dyw?#0zlW|XK3JAxnN}w(Y@#OR&!=VCj8eu`ZWYPNB$J%0LY_e{wOIeQY#SY0$}1QMR@?iR9{5mIVx%>CCN6cB1%=j*}={nj|0Gv6`ociL&F>PM^m&Fofb9~`KIU>TZOJv1m8A75AqMCpOKiew<8=PK+_h1@K1D9xf-vb8kTD9f!Sv}dr~@uP(`d($6CCGNad)Ydgz)?nQe(gtnD(>;)B#i?boc<B|h~K?XW1=9Yd=zZ8pQ#aMnJF_bt8p*wbR24%3vtI5e;kQ!&8L@L~hTIWAUzD6GDmKrI2n`;`8mK-jKf3qg+(Bg&!V9t$h7bW@qD_|5vq(W;UV9<Ce=Sj&i<>p8zO^DWMkL3y61325VkVLwszrdD*lPdbj+k-w2H2IO?Tah(Xng$T@cG9}A_{JY+B7r<W0iA_EkKa$iNV1wva+20R;bnmZMAY%@s@&JT?%Hr;;ZBC#0sY&epbCjV1oaj)WepUSU5U7e5+_Q@7FWfA}0`ekE&2oJ3Yxg&#M^uBUsf9X@h#6y43!*n1kGyQ&ij!~HzB-7Ko%Ijfz%u|;5n~Am8F^LpaSkjxS<_$MK#ui(&Yc&k@==JyDQUs*f3OsX7zhR>_^~vP0vX`$Dah(_>6eEpXTM8n#=(4~kPfs;qzLA6B}brDMK-$-^QKRsaC|6Q3&BZJT{&B@&E_<&2kz__P^xr9*0qU1|JRHnEvr?N4>-_aC5pn<t9e6<apQ;~wS(s#fZAD&bw|vTP06*oZXnI#RK`U|6UT6PWUVp_G6<cY&m5!#8#yj#xLN_v$yoZML3_Fj|A5T80$3dCQho?vQ~P@B@lTYB#5^<C-$5nmk6E?A3gxs_I+$8OH+o=Gs?_X+Nr<BQB#LxRFqDf6n=x0nC04^us=B-SBHe|`xwxsi3gp`#iQnO2mAMFMvDt*pmjb0Yp^*%<lX3v(adfuQ>9J;F1Mlbg@)XAfvo@Ba9P#?o&5J{q_zd-8i6Td2?%F!e(@Qy)k3=p>So16w?23cIH4Z0a)>yMsj6;6Ksq8YZ4{%Bxf8)Z;>7m%%A#Gxqc5q?bYBGa6+K2qd?|~UG_#RNU?*56lP&2aNLL)fi#=uzbqxfQm;!*^l&_XK^2#0}W9ZOLh^wp@g1fF>vA8W^c6Frt=>5(@#<A;R}t&SzFyL6@MZtvke?Wp~{U#fC(GeeERaj=_94GI1)FHRBV&rS=+%ZK|;G!n#j=D{bKtk0A0FTw}|KT~kz-CuF9rgThDt@lX&UbbNL7N01^FI(EBVgQr~kB4tm(J)J$pY%?Gx8)^OBJqL|o;&3>7(_EM&rQw5ASQ_efV-2jh;a&Ohli=12|K6X$TeH^+WGBKAvfkU1s@SL)rJOV+dBvkK~q6OdPNh9UV_h`kwZ6?QG+RHl4Uvy0!-C}<0GM)*0{wKE20k=_naF&t;(7IetuQg>RCbx#7$fDB*g4NCsA5#ro3aPZVV12hVXSitdqpUv4NmtivBoxZ6Jkmu?(R3cf2&)(S@?wtK`Lbiej1;qIt5S#8oFKP5?j+AuBtJKTJ)<(i1qJRl-jh@<}O9AO8b-IB|W~5jgD>te@MP0FtzE0H|pHR4P*3o^OZ%kOR)0pi(}Er<aRN8QX9HM>bnHVTrO`5Jh93cl1XZ#2BQyr1dWnt`a!SN3Pq@st$Y>fF3;iVek)72)xbm^t?$V_vvFS^SnO=4eF}I%Ta@Oa=6+RaA+_R6Y<HP&8Mmmsz=Z8<C@7ME4;y2?6~pnnRBDechN|AuT=?d0rMZqGRqx$y5h@-m#Ui9IIqUUHX*InfPf8^nA(*F7HkNHp^Oq3tKsoVMWEbuSZY&ZGZa3Xh8(gKdtG!EZTgI9{6}bfVxHLu#j=YN`acsXuAe15aO@1I8BVfu+N_RYxbn0nIBHhL1UD^P0N%#EO|&A-I$;mJkOBi!Sqsh$o(80l-AZiitq_hhw;DULHTw%bNY{y|EiZA&??lM4wFvymIa+4qpt&KMMRcCXNA5cb6%grrC1VQ@D&Bb?9b7OPj(j0nG<(O}ie*%$^G6ER9|YL;`SObHE!4gb046}<a(lc9+@<TuL812QQ3i9lU{UkB2>w~*lI52@ZdLRFjGV3<i`d8V)jya%CjhzR6PLQOL5wT?n!X7?1rk8%i@{=!C#pV{(NJbfE;kjf5W|pDO0Xrah4~f4jWgC5A(0K8VAobc$myacC8U0Zh~0vH-D7UfvshLR41$B=dbCRtm7lq9N{xrmEDw)FeO_f);jl(z6ac0b9pAuh*~ok1zw=zQ3Z^8><!W<vCj;ZNfOs=*FxmL@pB_#LtO1DrYWMu6w*RRO51jFkg9(0=Zk{%Q;kQ#6FL`YZMk|u?<i{RWf0u|gi4akGa((NEbsA!#H2c76WxF%MJzzWq6cb}|=C7pB9h{akVvo{a@k{!Szk_1xUCuTfM^2C_9gUL!Xx>t<3;|O27ugj}?-Wowvezvf_Cs}7Abb+Ve5<pZ3W<1vC`u<!*W2c~qg0tZP0`nQS|}M9t4~bHW2b?fXpn1yyPYUL9WG2TSO~zHMGo{*A~7qR$b(icgjySn<%|tBh#akTg2Ihu#1MO36+zYOp!%(dyD_yDA=hz5i%cHF6Lr#v3IKr-!TAkMENX9Kg1FSSUijuaosL$6SM%&Rga+abS&cg?qGCt@MuIVIRgc#rcKi*;_Lh!R{CF?l9NPZN*VzP!)Znrgdv|<4m5Mf?ANeO(8>rb776;#Qix-kXg$ZrNR8MS)gumW1AF_ukHzmZ>B-OMscVgu!p)v$$?I1t4Xpuug*fEMMoz1yrRMvh5oxmPh5WgTvi1%f<41|@LMSbq$j3Nh}?eW3pyqxgk6l}E-$q9kE`+8AsMRlhJOs1_U?^h*s8JQKW@apAnSd9)|MG0Fg-pF#?I-FCLD3ii)3eC4eoudAAJmD{z?oM}%M?|oG(7;|PTm&XsTId4wt9PEWvk?ka87oX3&px}I!e~STIY{FFlcTxy2}tOVx>SV!w-<H>gYX4zTOsZ?dy$8`ie|A0pIsi;m3bTj6TI4)NkR<X8-_xhM2bn`&k&KoKD^^cNWD!(Efb}N#p)9rxx~(6MUz}I^5NzssSR!i9rS#$<Gw`nZjdb-3$2KpwUX{on91xWd|VxkG5l?SD>msc@Zj9v<!2tR%5d+b9U|pw5R)5EgO#aA3g@svJ;p6)M0#=FVbmZ!N&$Y2&Nz}O-BrS}I=s}UgDT#+!b}j+j4FhQMFfW@1D-6ZuaFX|Kua4<;=9c@DU!b@rj$s}PG!Cf;PL>1OGN|tj9p}@h!k{I^?_&XBZ#ZvHNNw7I%(XWT`>xDr{iqP8=@od^}ta|l|I_=4Mhmrx#hte>8<Psb5WNZ)&>b4DCdKs{VxFMMfiwzFP3SjJjZ2q{J;`Qv7S?9B>ra7ovXvUSvBB8=Qe#kYx9mOfL*m_y{0fVA2bb|)7|RJ@Qwvn8!q^ej-{(v{3P$4RtTn7ql~S}yfwVDEH-H=p{aydr&w$I+%`IP8mQm<y4uQ51$Yifaw9n;H$qv`Y|S4y*Mr|%W6Z8{G~LBRFk7u2zPA|%_eW3hn3?3(b&qA)rYFcyEZIe;gf#|UA%=q2eriH65ss4`yzN66KyrFZVvMoQA+v~T4%8W*7#33D3A}C4d+;DtlsN=e=Y!&d>yC|^@5jD@Mia$48X!PF4xq#}?KxQ5sUNIk3A<oNELoAz2zVfcF7MfMYdc(I>9&|vZ%_KXL>f8g+oq0E2TtxwEm$Csrh)R%NP<6f@gj-Yi@KaE+NsOQxAn_TV!?o^mPqI20PoJQ*4+E=ny)!>(OjlZr{Ypb6*`;12VG;4T*r5B67a{yv$I<aCp?2X<?iLwP~rt#_>RbsG{(hp`wIEbRP{z@I)PY!20pC?iJGfpk>D>CvsDvqCtZu8q!>p^Nsz@jy6PoCyM@6M{4rHdm7<C<`3?SCS(Q;JP!e(U{3wetXBOn)r2QaRh&b@Io{-(nqiU70Gf%(fRc1Zm0E+k@^~SybT1`bb`uw+5MwV>3SEZrF+#tGIaxBT>*UQnPat`&Vq-Q3^=oop_I{Wcu9B(@2N$i0rd2Tyn$SYK^J|n(KYPNnZ{i}~sG?~DRk&n0z;XryWqQWQ`dz@Hhr99IHJ3p3sf%i(@)azYGA2dl!vR-znDqNn1yzD~vQUno(7<U{}ypA0VB4f*`TW$-q-b%z$4OT7sYgJ0K8nbPXrF)M#h>z{Pp-r*Gm_r{-ptQZ=SQiL}$fg9)cmg>Xx-PdrvJ0V;uvySFv=V0hoLH|tY!V0dCUYpg;ng>pBoQqgj;CvS)T9P;v8YwA*Y6acRz`SCjcK|_eNdd1dfH6a>5r}FzT7~)!F59sBIv}?s}6I2=uQg4W$uezutzgjIbXuzQ|@+p+4;0@U!v}1Je!<&6PoP*to_<!?;te?N-wQ)#UFcgg9H+ZS^S~5vN~^t5?MPw;Q^%)(K3u1U{m3Ueb-{rwYjWtc*_a{AC*j@cp`c05p@#1clD%Ei%MbPWs%NdJMS>lji1hKb!rQFx5f~)J?-*}lYuIz|KP5x+Mj(#8n-)QQKPrADAl`<AgG<^bvXWk2l#jRFao#jm&y!6QOgupWO&d5wMNohLjFU{7~zE?ahd)#@uMY<d45;3e!qh1oN-4BU*JJLfV~nmGDEZvVv2`u2az64z0<c9EXFEl3&hPbk2y-PqwFzZ3BjHEBEnu#8}JeKyh`EfZgA&Vw#Dgz@wlU-K0})YU^n1k1j@t7)oMn?j&b$sU*qzK0JmN6l-NI@Cf?)e*iRXGLR4vh`2n5bQ=K5Nw2(A^4mNd%k0~71%0%7+D~xrC^%Zc!Qj%B&)EXQ-1=P}r>DcyL@EOSI7hABXnW)s@x1L@-lU5g+uA#6LO;GYR`9`KJ;7uwjwGO*qVFqf4=S>Tuxa#D<N-9hMWX^ly(}9*NUhSdC1n+zS?v`@+9MkRyw=dG^&_&~uIYwDsRA#G}5rVAMo7!>_n*GhgxGR{d{pV6JSW;(N;`0Dpz$;3EiL>#zz$AMZIQOz_*!J4{zais_^AhXJeu?pGxU8e1vYlCir^nBUrfI;eS6Fv%W7d)%dbH^J7Qd$Jv?~@dY?!3%2BuZBaVS(6-YjOA93U<Ai+gO)$m+@OkMmDc^1b&xi0L3qW8o{1_6I5f0ApTNzz`ZDR|r&s#Si)4n7I#aFN0>(Rt=*COkSHw5@drF#S+>y;ZF5napIv`Z<y($_Ysqi8Zm>|+*U2Enj=QwK^EcTq;C1b<Z{_2rx9gI(o2>B?K|PrT_JX*Sik2pRk0z?^d$;5v=vgWZkU&p3BDJA_A+V|G^b<`Yr1yCX97zxf&msBaxUw0Fj?3^CKNj@yaB3Dqk_zeY$NH!zagc-a^cjY`&7@ifKKa<WFrhF*G1I#7RY*{bzkS~aZ-KgG@mHDa9WiSxTuj6m?Q0s+brxNpW%Hp2Mmb!J?^cC_chx3AypLn7=Py73K+Hav$BHDKPAJ$eIV)EkNL7Q|9ky>rFF=XW|p|l2E5@eTYoGHK*8P8<J(d8?pVU!efVmqIIXxy+u)@Qfo{9$N-8};nBgd#u!u2`ci<%ijrMh!`6?={DWbI28<`H7fQGe{3T2q$fJcoT_0demX=N|~bl4Ge=@z<w@XD()wAMVa^2W3^mg9CQ$e0=Wb0+r2#NmHn!Qx_~FS9_pfc|!&(kr04dV@gJBhTPy)xH7<Mpw{9g%M&-QtT6qVT^Q>Vxh7DSyJj0i^Qhgq(Z?b!9>(VvqO1?jQ+RY4Db<Tr$j{vd$OXvn7{VAffA3sCS`{eUV{Tbj`g$q8@_t0JHs}x`2_mp&g}#r+)9AZUEI;`4x%GCUyx;+w)`6uyJNAUJCFWd*35uA*(gkP&U|k>#Y0NS<3QEGJ!i>nG%+zl5CE6V<NIdwD9Sef=&}%t7F4i)(1u$<v(HRjGbafYGzN1jr<hn21EMAt5~EWfy6my1@+UeK#Y)vUFieTLHedoQhLKgPvn7<yR4Ew{m{tJ_LCfRNBa%rLbAao=IZs@qT;3sKnK3q2pEYbc&h;r<TfnH`#hI0@V*r=99|L-EMFv{biyB#vw2b-JDe<Wj-?<a3f&`L3gFKsJ%TAzq=}NVNmQLpa%R)<{v#}}ia`ShnDW7QNb1b_CWt6I>UZWKJGC;ov$(gK#ZUF2<>up{IhczgSdZ+M?M%_ZZC@ONz=%5PC(x=e*pnIVccTqiUpr+)UOpOm0m5~|BpXOzV_Dj568iA-l-HpF4k$@&_UQ2uVAWWAh;|}A*f!%a^;z=mg31lk_*^{&JQBXkh`Bf8xK5r7r^&=MoPg<@%GAZDPwxVn`&?A${-*^&kX+kMPq=H<g;iJntQ`a`#Mna@pudw-}s1j*nctpzTNTlk#I7lLmu~UU3l+Zs|B-6~~A#Yi3t%EtM`~x4dSPS;5$C{G#k=TI-F{{V3F9x#slN3#G6{DokyQ324ihE_{yVWQ@LzBpc#W<B}3EuMFL-W1+n#m9}22tUBy9$c*7ks3@9#&@5YXKU|3T61226V<FsL!$Zz$fE*;Vo?4z@pnOqOi;2m&sTrkIHWsESu6uWU9w_bw=0&6a~-n2Q>aZ`XoP^^}KRMQ=#@bW-{FjuEo~-$zNLfVby!H`W`Hy4S+?NT!qJewg-ii;|vhp(L_Jy`U{GgZkMsTjHZexZmg;P)h<ehLUN}!I0M~_ZdMv7OR$Ye%$4W^7lFu@!Aq|!=kLD@!i5X|1o<pQ0}@RW-SB^cTy28r8kM$VbW^k_MtfC^Q+Z}-{qe9Nosa~Wq6o>^+KHy-l#3BdZiCMyert+;-sSbEWj+}5eAhE>wj!%U91_4f%?kJzu~J_WkcIl1j7SB@eI%K%JKc3+z8&otk{%L@RpF_KnP^6=Qo0-EJA~k<KF^Wlxjb43so~!$7J&*v&O!MRntX!vg1I52e7E+&Or`~bB}~S51Bm|5WX4!~1fL0;po__rdXq1)a4%@*WJMQBegF&vFf*mIaIap6l~M`Hqjp=}hu2$zS$9$Os>t2PYCZRL*mSeigpt?NJ2gpkNjB9&Ru`MW-2xiO-Wg1&WQio}vh+mZj{`6H!(|2)S&)ZdD-o04Oeh%HKuz!iE=9Eu8oU_bSf9l!LM#|W*`W=<0tztUlLD4i_>3!?J7@6vaYM00<ahhY*bs|($v^<UGmkW|!v#Qlav7H!X;b=AtPDWfE19O4NMJ?r)z{vvq$5xg&-W<)1E?fgccF^T?xOl&fdrW`hrr+}=KF}*s|tkeK=5-ev9XDOq_t$7X99~%Z5N@-W9Jg<*5&taz`)^Wf|wK=%s4HR09Dax{C9z!lTzYFEvr_Kt$Dpb9JNw742Bvm!PKC$98M6bDK9#6b6&z#%nbwoQjn8jUYD@UQ-UFLXX-n$0$g{3uaH8g+*_8NE|U6`O4m8_6QM?ye%-=`Sbfni-Wx$LIfsV-VK5}_&<?tT&te!<3lkDWcx+Hq)!OILkdTeQe!Cg8U_$#zD1`ag(imQ}8!_y{6P@J9QwqJfW4+vaen3kMHiKbotZyA<j#7U}+>#CAFxxeu!BTNw%9x_;8<(-Bf0V$xTOnvzXpMP{DtEif!=kLtFUpbWlq1#4>sOJQ@n>2tCyaJb%}5on@b2ZbLm**;SNl6a<l2<iiF-#sKn;%|$S%+Gq;VfQOjwAcLf!kLCa_qvxr;1XM6Rq4aTSBN-M_11%DS0|7*9pV-v?D=AaU*P@&2A#__RCIu@vn`mLexHWl+YX_utD}AY^&iC79S$I0#aP+PY0xXg=38-@1{MN;fQX5kJ##GlM_}&u&z7keLUXb!t=AA1P7Xs_8C*Pn6)f1AO@A>3MHiA%B$dGFhAXefiQM5mEgE1#NH>m4YJFVJV^%LLaree}F4XGtdiyV=XCJBI794hC+Mu(h+9NziUJJezMbpw@MU^>P1&S@%`mcIu^?0JAsAE$MemF`q7{)^x_RfxGLO%ND-|iHqUWx$H{z%2O%wPy3`4uQOc7}%Z2qg{9bE!1hZ=538Ok;Xn=$dxx&Po8sk+?^vkxH4~vw#S)zDt?^oq$o4wjI*r0@L_Bl5}@l;^9DgkJwrQ@c@2$@uHS-s#xNNb@aHgjP5e`{eV)xQFVBZrU^*!0o4XF@;Wg`EQ&1<64>ocJekS5rol>>k+}CM+Sb;OAX#^;3q7<>5yILHeezjk*AKkKkOK<Q6~OV3KhVItRk4>Axugrk^ln-XSS@iBbZ1jfzVt4&h?ld1sRFp@f|lLYpEfStqKhJ61Xf+lsWQtiTc-$vE!Fy(A2<6!0$qf^z^3E+P@QAA!$ioM@U_sY#y=C5A`~Pf<nTioy`UsD?B5giVGn(EwL@o}Lrf8ruX=taS<NCBN6>RTAJRCnsUyzES*IU~A!N7fnd?x}PJ_0J*<6LT>y<M&OSubfgUbX)<n_F3AZoa$xvqaD1|jy1duE1>`cDOll)NVecRfx+()W!_$ajL%Xp%C#N`RI~Viw5>=oTl`2AEFVn+>0`N%is^JYEW_AtiHsRkgeQIU3%zBj7B+KoVle@3x0HHYZro<jrDaV#(mH;bQmT_x1uwI<z*Gr<60hm6=6JPOqZLyXh^rbb4^|T{9M~AY8)giz?tahx{GM1%dDLLEN6=8EelbgLI6$L)VunorQlVK45DiZW|hAwr{84$V`#SuLlikK<w((@jh^x@$y8(!ra9*K-<JPhw5AKj3ACGK`}_ujZfqq7hI|6d9sZ{V=3L;kTyVx;@%5yl+&_RxedX7}i$Is^)D#g#dL68>7+1F{zpfldooL;qu^1Fg#_TJF;z>AeLP2n&?h#jE@=eK1>4C#b><_0(j0A6V#rsb4ZQ&p`0!Jc39)P#B0D&=g-x=cCPTIx)+U+?}K8z|SDh^xg%6`o89G!W*H3Q`p`;c*uEenxfax@%wREu%i+7Ma{5Aa44%w%G{azZr7sO-$ph;>pvBQMC#4pr1*bcxJ*N5gg1)*PLEbnYn7vb^(zQL8hgiBK=z#jpw&LrYvPgDQsPZ+kKkGVxO!WOV4_s~-#Wij;g7S7zX{}<4K?<}8O+;Kz!S$xt8GUb2oK})L1yOfvBgJAWFv~>p=j%)x~6@{!C^Xvo-F_7Y|G2g5-TsoiYIt$B(4d?VH>m!0*(DPRY5;bLd+!x=rLb;Sh8G-8^BVZmO1_-w$3e;v(JM#nQ#-2Rqq1pt2ak?nwI*?XvquXBn(?5{aqTe&dum-0g1cgQ$JJa$^!2*y|?lv@NSn!2`?C8?>Cvyzd19#7b6b$_qId$_J$^>h+hcJU$BoDPam}N-5Dn{3a~_V*WuS>&-QX@g3mfr9?<rO!JhydNRrV3VCv18>0^ZTwP>4CdZbxV3}RBi{94SdU3me7DXxrmExDvN=x5XfLj-JTl<Es}8ry0eioPpA>6Y>!+6dM?QN}fZ2kIXZu@MM}&eY+;QzMU(6)6~@D8V`tA$YvH3jlxJgVHzI4TnFAJ1M9c`Lz<^;p|zbF=LbjD@=<pKPHls3XyA2Mo3?6U>N)~;vxL-$-qFvQ?YE|+b$60zfhW0l5=mvVv;^?isaJF2Ds=wf%me2R;oeBPORZlF<R!p9_lX)%<9vS56=Z6YiCmia0@ufs0*FBHL_HQFraB7^9^6nB2*ZFhsV-G#lGECx&tSl#8c6DRg4nv=R_d-4=h8cvJSc>c)yAkL<pomOexI6&G8bVc3cPyGB)-V@+A27%QJ&|UD~OXS-YCN5d1HTd&o&#SGX!El50ts7-Awjg)S_k=2(<4FPj1kc`Z5w!0Pk>G(roGf%F75wE~D63`T)B%4;NzgTYg-qmtd8mQzrONEwcDsW(ee@8oIhYjR0AVBcNHN3)!$h`fw2U2H0#WgBmFg~}M1orzuh_fdY+pAZR!;CFPOKGZSw!Qx4|8k2=3`NXuyh6SQ3NH_hFV9H!c<b%a7^h@#8KL9}HHW>UP+ta^zf|_Vb>0IP@(^5puw7u2X`xIgM?>8Cz_2W*Mu=nQ%6tuPnXc`lT23s`8xOK=T5~^*-E9}ffi4o>4nw_dfvRDwi9bL>kd)Kjxz@_7x>af5?)@YU8p5JqPNeP3~%9L^2&N`t#A{cUD1Sc?1zT`9hXs$75ZCvxmpg?l`7--@M7|ZPM&=;!92t5J>E68+|DpZAncJyarN6th?BzwxU7kfsUYlf@laRIK{pJ567&=<1=lczNuCRUV0ND01qJE8@VaE<{^rq_VV#qfohPp{VM196`SYMR5T&H4*s(6t%Q)ZO)Sx%{g6fuCU)oS-j_m{|BX*O6=?xOP{iBxIf6G*_8QGSOLUB0Ouz-TL1)1hZG@E{n1_pVgYamYNIZe5teOj0yPLV-YV$bmGLq1hP=j(AvvjD|ZtbJ|@t)8iiN6B(=ktHKv;Ic#qbHcI(E3!W_09T#^5h2}A$eK!{NfBt=X-9WF@`>Oe_R{g@Oa`0Gm1yk97pkj<kQpGS8T6*M;1Lxy(FjMozljflas%|xe>LI|fqXpOsxiq$^yYu1sTgJUDy`?lA9cL}Xz#=L1uHr!u0F4zK#Ao~~o4v{pVj$XfnuhGb)bA?v%3|v3wzQu2gW#ST|$HU)L@wR|cxx|~U>b#)Kf*r--S)g~$5+bw)3<cPiSUzBv!Xp3!5d;+AnE?XMLrpg`F~z`H_|oTP-K#V;DP0$ELt{kciTA#^Qbh^p!Vx)yfMxtkuoUnY;nLiCa$;_g!>v5V83#W-T-j2?df<b2dxJ`tg4SDrNP>lcg|NN~XQ?*BJ!KXN5X~sHRGs{%D8G<eaB4DQ>UCPUvCh7BE#RdeUL(2GSM}`SEN6;L#hjN?*i+{YB|2xRfLx^k${JC;8GU!ef1^n2!pq@9x2EW|>DvPGy0$bJ)$+F?EWuK#yoyfeO5uvLz43QD+1Gba<?bVDV&F8dU^@1Ta?~{G-#o9sHE|+@R~4))2z*)Y2Xsl##CHzBF{I(&re82zKUa3twWx+&Io%vTf#49@ezjU5Xyg`gMgLTmv`oB9BNZk?=WI@5sBWNpiabaKJ4oe`6)fcW^)w~LH=Yc*!a`;9X+d49_fy<wK+N+_KqarP<ju+$B!{TaLQ(8}q~aF#&{2z7kbsjjj#;p4!9w?bcE&vU*Ps4^*)P6Rv<FC4N0Fww1sT<8sf9FK!5=(o+yDx%OXkLswm>~ofq-k$PKh_}5y6Ef_PNwmj_1HqY86pf4*qKh<C^{}5g|bVt!q=A`u{eSiN=%4?6ezL!AzO7es)HW9ctXtjV$22?7F~GU<$RO5k}3ta?DbiJe>Gj7L_ek8sv>t`Lw#He*FE%xMhq9DQ4xLpm0srDTx0dz{ln`9eO3Oi_-*jVJ9G`Tml-Sn&6jM19EIAG!uDYe*xAG?r$v6dy0)uc;K-5hQkjx-E@h|$5Ya#ZecELl@l~AAdd{<LHD2eAtdPN9VT=d73V&^%$Y8Jrs&i8E2Hyn6@6q56eeZ@x=<}Pe9$`%Q;fO3+;_SQzE3U9FKq&thO3JedC$!Jp<d0cZGiJs6%hIw2b%-0U~5$dUXq9w8pa9|rMtkwPDjYa2B1z3iUziGP?S0k!btxEOr3)_z=ZTjXA4SAgrA9N$YYM7psl2|gkKM_1S&5wjM%vEzL@RUI)%*KGu!D+B}*<zb<>i8KizCauUH#lUgcE$-iV+vc==fy-{m{vYwF#(cMt%{B$edNsH4Z)V2VAjL)boafjVPcHFVT26`zPSi;us3(dLUN|C6<x0iR8(bh6du9o0M#vDNJk=@{3uP&y(<xgVbHSW-R^vc?6`t=Y#58Y1r$4@1TvZ?NpvL_GLeHkrwWPUrsP0579*mA&MeU+D%s#<g5?dJ&7&hNa`$e(4Mm(7Bnh=YJt{Z_cCCIC3YV{vXW1O$?@@HuzDS<MXGJpZLYbml)huMjqOxgR?8<QS-ey3bH|+&fPr#u@9zBY(9mY4jxWZivq)0zojpRfv~(+Y#_5s*O3VETH{5i5|N0{)IY;U52S$X7%*A)FRLb@fS57cdlh9%qJ3##?yL9~`-0So>6Z7!FN(lYav~Grhn#>%rD;JAg#<L)hi5<E)CXmr;M5>qn6Z6fQ*~bFJ*rZW)JcM@%%n8z14*C9RJIFwbljrgJNeh4R}YUj<Ls(quLcrX(U=B|BOM-}-s>)PrwQ!hDEjWCY>hD};B;^nYhrN}p~k$86(YS*M&P2Sk1M!19=OLp1vi2*w^z23SYW8|S(9k@ef}9tR9{cnZwM!;i6bwsZI2Z}^+5+!K3U|#bVe=bP|=7}n;SlqEHDrsRLDOI^fME9Rsti5JRqL(dNefe$%5a*Sg07jz7A*D3(s2Zb}FegU8yeb^ees$7xXX4I<_MT`WNnr_fN!<+%_jw0$l}wsK@lbUl7|NY^LNKYE?tG3@0i{M*B6}MzHX`LUuo!<a@w%&6(5%D0vCgC*}#iYZP9tFUQvqyVs{P+i(2|O)q3QOf(^n(*-n?iP4w;QDE@m&qK>VR65=1oH6R|4l}0q;UC;dK(uMpTo{^QxzP1UT(-<Tq3#)UrjDfCEoAxNKHv7-<hS}%eVBTib&O#D0FiIm#Yzv52UT*QU`6#}y<P*RKT`UQo(c{&)*g`zv5$w5c9W15wa^pv*3S5khtfloU%CgvA;}*QQDG|?M&kKzMk1dU;ueb_1(=_iO3cHeN`w(NkVs6q10%bc`+5f<?b${}LbqMux_Hqwt6p@d=bj}{y!E@%d@sRTBdg4xIfTEi<D}e!tZj9E&b(>tQre_7?bipSVnGftmky^N_btCJR!$u?c09g1=Cs!@8<64`46tquLXw1TZ!W3EMcGU9M_x>Dn9gumTI*p$4tH)jF|fqBL$a)s@)+Cf>9SLMMn62@`T&t{@5bd}$L`J;YaUOf!>SMYcozr1FP}RufS!HVq)`UAa4EB_sv8~04jrZT{3%+1VB$e3{fdEQDZw9U`=N=q2h8A#r~K?cV-q1@X<g3vvfj9?HONBhNPS)G6slp=Iv^-3b}Ilo>kDlZQGgc!z=~UfDa183TGV6MbL5d%u=W6uJI-?}CRFNE7EnMv_T^b_@*8UuN|Gh)-063j-pSxQUAS)@kffHB;Ancviy8enL_Z@A3<jj31Q!-bXiRMwh_<>GSsfIShQ;TBT){yjqZy}=xi}W|&m?nVcBq<U2DU03U-Ohc&m8}WT4M@q@H#Xsg)L&UBq|j)V-Qxs+vlDoPflDkU}&Dx$EQ1&_rtO6QnUbJEe}`!U7Z~?+!ftUB0-?21X$7SGCr)V-_H&AEzy?8DjM;r`Hn5GO|OY`t;hGhwAY^iVX#dsA{>u%ILs7ygExqneFR_0W550`8a{q<CJ{(E$0*U~0b{43>%(@&`|x<Zq|`$j`%qjKVpg*sQfq!)0b_(N7JdWB3}-OI^Np0Yo>D8$v@pe{A@Y!BmkgqBR7`q7>zP&LzY->TdiSRM8)<2zE1Xu8tJ_Y0?y+~RzY7g7P(Tcpd>e4iY4~)qXJ{2~Y<Ux4DOs=5il&i`PqI^rVwoMel~)6Hh4G+z%G%mx4`7vYO;qS2vAg^IP3#B%B9jHh|Hb0C1yxYSh(cQT;*STZHAR)57b&Pi@(-ckwmSvIMCTKf2btxdaG2o){YwLufa^E9WiXfesb&4cz?olT#HXT%jQ#o8ok-r**f;RXbC)d10M*x4urT9ufW?Zq3GlM>q?tU0?rk(_qjd7Xz)3aweTtHRHurdei6y4V;>6+%dXtHVFO35q;px!kpcy*$&R8-axx!usIRJ)fSEn~l-MkIwuAEUc{gxzAuy9sn@Nf(~<v{seD8UZPM1h014BERshvR6<*BAqMJsC0}e&3z9;IPAab(ww(-O0DD8W<!or$me=x0BaL{00PMTx=%aw{?gSL||8r#O=jEp~Jgg9s(fakFXYcA>83(xtBIda*Y%b%z_F?Q`Y&Z96<yn=iQtdp`XnhLt0z3!fVn0TplwCKH3W%LOskK<PEm+JEkVp!&bV!OEBY{$np$G@2O3e`;x}!9wFf2EH;)}#Xg6j3G-Klsi*#kYk?)sP+XVg`k4b|d_>2{fIDe+Rhv~r7_~9{CXJR86qouRqSH6h_8&SYi<No2&@E(;!s*qd@O)J=rj=ps(^od2<CyEk0li;H6aYoccmGT#`&{#uLjzmQ?C!KivR1)P<{k?PP34}6AK2j$0?@cW!fsQfA*TBHPG&jS{Rrf@@5}EHUpU)nUbV{Stwjk$LMP^;;bqajs4uS5or`Fl(_uacbsA3R;@^|2?K^Ra!;9vZ`zhWvS0hnXx_To^H;pV^IW@_*S+0d8lKyoj5s8(aI_u_J?>BUrtF39HO8t9i4mvM$X7pQI;yzwc&zumusu`X7rWcO^v9VmKNLK6Zi7rMdBx~KiU2U~5^jpotv+s5tPWu%E^ofX-b5Dls^cLX_SD#qO8sa^T))yAhp65lZ$dH+{$Bt0V1ud<s&MW~hIB`Lo#-QEjG+5V#&P3M8?T>*9Cyp;puH6%y)ox^Mq??M?3FgncHezj=UKeH{PTK#-n!TUO^D}oZz;ALY?{H2{4#grY=?q0k?y!>Vn*eQ&^-D{gFAz|Y{nw>=)X5h>!_lh1qBuw3s}OuZ$on=rJS`wzRZp+j%#HT=Ht51=+*A@vTq;W?Qb<Qhaa7&N#pgp?rth^vb@iS50a+++VcxidJx{)6sGcXy&fg-O8;R7-C~Mz0DG&}CSwhV|#oL+d|47vhL87^HR-Sczb3qE2EOC>m4E540p$t<iWthsxdc-YUhO{rZyxrtd9>>vz*HP>K{4h5(zatiy@RKQ#bwe2K08XxKHnk^-kP3xv%t<NcW&`K2%_k#k0AX&GOHte+y4#^xhCvSmyV(7I1OPn!c-1u^*ic1il=>|{9@ocY8(4!&u<9fCm8{F@0y#v<w><CDHN${mNYhZ~09t`%=0yb<3>pB#qX8fykO6HT7^N9BNdhs-v$WTKi!igX$4nl-2F<uFay)dU)|)R;2hfdFBa)C7R_cng<rJ-Ny>kHHDh}6dy$3{oJqe2ZT#?1QB9txbO8QjE(VD(3(pyYq+gysA$QQv9zs!O2_3iC%cgZB|tvaSD;O_S8odT8L<tRjHp8L?dh2adMA|C{e_({9KzVtEz${p8n38tK3*+fT*-}~2w0jfW^ZzX!-%CBud=;{Aj`zw5s*2^<Xq90a2vvb}CMkqB0yv&09FtFm@(AWqO5M5$eXZ$w`xCs>`F)CmM=Z5g>N)Mr+!1lB-xgb>Fh;uW{mq9pYU@+td049jn8si%40f9R?k4xfFbzYMS0l)GBb)P>qO7?2NzAvHWOO{nI6FXogt|eyLc5hG;co;qTXOs3VS59iFNhWz9pn9``oS8uz2QsG6Z&A;pVUXK9(ebmI7=KtLwXcKuM6*jxaWM14Og+0cHc*4$k5pd?3Wd5&z@R13pcu3El-wEpl`FN3r3CrWf%di|7W*1U%O0Zs!R$e^Bn)1joe3sXe;A0dl#=MPbafYG`Upj~i+hhYiink=Ou|y9E5S}ofS~73phl}^z)w~b)a<|CaS@G)lRYAu<L4wIADPFv_=mdY0W|ypx}9(wK_F{5Z2$}a3}7M-2w;R5699}5dHAC?qaNm`VWtZF^Qr;x<MEh`XG-@#YaM1?CA+(OXG(8Ln}UDQAV3HZC=A2_yaAm7O|syzCsJfBF_fPtS>_(Q_pngnEY8NnE}N28NAbZzg(t%W*QGxGOGqCwR)K`H=(BO5f)m9~XV92Fok^&0GGN1Z^no<J;S=?S&IjU7r_*t*0k}L8VNoHfPnj-!E>>wcyAARI(lH^?Iyxea|A>|oVN|T+?VX+-aA5NhmNN)vlcM<4Vr!>!@6k-2d&k(mcF2>MS`lZTvKoFxae%@-nyB+`y?KN!V>5V{^WMY;r+7XbO;T*$9M1N@KhUm&t>q*x_~L!Go_s!<Adm=Y^NtKX$Lrntw<m@FL!%rhqRBCPb7je}4|o8gK*)!L@Jp*A5yue=2mPy`EnHJtvY)cQtx-^hjgOd6*_f(EX$08K#DU@?2^;J{fq_9j*hL8?aDjk+3r)p^kCvIj<r!Ph>d5Y^OUJv+q?6MrTa;!r%&}nMgMm}wFECp`Er{0HN#aTJ+L%O?FTr&upllJi-K9yT#auJ5<yd0>so+S<CAPR3b1WQl3F`fOm83G9iL^%1c@A!!XeG6-siSBzY&6fD&1__x<e=x+&A5%W`A%lLqPzX{Y`OqxjzAFv!W)ot5ywZF=H<`?6mAm?il%0cKb{Nx>_G99-3iB-WSL?K|7XIMgYw`a<DuY<14VTBqNKA)&cMd<h9{-IJbmpcOp354$sc$8aNgbQy?@CjSq~3rH#~JkF+86|GZg=j@tFwi))Yt85P2}7k1tf*WEhzdrMUo+Ai@9{Sa1OV3_uh?gaHNvXsD=_ZKN>lvbEMK$lg)%8_i!Z?vx4yW=Kxlf2w7%9uv(`KqfjqF8@$vbNR;q@e&Rz7)i@K9`_MAnDZeJC>%1Tka+-d2Qaj};o#0k^Pf%Uzr*?GtPYP3dLf~+;f{taAP0)?P&|h@&4J=~eJLe1B->26=Sb*pv3Moxpig3>c+}&M^f20d<Dq-BUX!KptV2zv2|Dz(*)R@=ZK;e?f6v=xyL1o!Ywa&Q+!af^GSo$`Rg?EFIcKuVxk~Y91gxx?Uh_Gm^m+9a>x1vn)H#sR89lcBJGwulBRcpVM;Dz}NagH!(Azom_wS)T#G`gkJmhSt)6M34kv8|@|CdM}_Q7DwBk}NnP~p;+lAnB}jBTMyB<szfKdegmM8D|d!#-<aZ<IdFLC(N%pUtH=inOl=)$-b>gSFM?>`dcque-a&*>X1T)()F<R(#Yg9L&LiEKw5o=XgK4^aj0EuNKUOI!BKXl6&rJaG$T}G*;^5C<>MqnsKCl56e*s&e#oJFy4)QQYYK>@|u>nrkl3`@+y+jC@+<sa9SXY5e_;jtL5U5QYcy?YFjFnM?XL+MqVn#SU#p*NvU)61|^P?ZNjO+up6zFO0{4rl^FTvgHcwC2}6WoVh+7@?I?;h!tn8w?JOImkSlCvuF=)zW0McUH`{&IOMN|KgtIvsBR~0G!&WEkc+^?P=I&hmxj21B`Iw(`Y|=&^KtMo15<RXERw$-ntB@zZe$v^&xU%9CMhV%ex69@#rIzNJHfJ0SB}?Jr*u=-;TboJaXe3=iA~|eX!Suyd$e1Q<h-B*7cY?Z=tX5W6spShTb}39WS5a(qDP*p1<DBpiTlbU+HG#Tj8?Gs80wII2Rc4_aN*~7i@okAklr0nSFRKZ^@nNbJWA~&|oa)JhU&{P8Q_mmbC>3_TpowPcFV=rpHvcp$UPobIRS<LvpLDYu;*GorCxq?hblDGmG-D3`o3<Mpp4g=~iIP$mox<1-&M7iMi11`g88{dkE)X0G0nk@Vy+BOE`shEz%Q2Awf@M+{=$f?JZcrKwZ~Z?(o9vg+;2cmu0uCNHh-d%;Q@K<kn#2RBGP@xnAYybiZZcFzJlGfQqs~c+MEeG!B|v=uQzQVUU?c9DI{Da9*Agm-FropZETXudOn78w7#KV8a}NaqQ|^@phSvRiETC%|+-{(a@Qy27U}8g${%$s#g%A+hY`^Ey$q8D{ho5%yT_`Qrs6~6S5}bSxz=HA>CfFjL=vpw^E4?QcvzdoI55mtYQT1+ez#a=nWsD%~P&>A`G|sq}`6>|4yS5Ezfxtvwf9*+F=W<7G=sLbTVr<WKn{Gbov)w_bPa!s~8B62&b8kJV(Qh{QI75<jdh}MSyT@01+bML&QNj!6a&alwmtDeOwa`d06GmF`ilsuMtg}V;bql3Y_JeD&R3Q36j7#s1xK9AV2GUh92pCXt5Jmh+k00w=x#6R-b)>rFgDuY9IV+cG=@xNEq7XK0){wl{>8KTBmbRz_Soyu0pd$!#FaR7pOem9xMDlPJhH)N$<e>>w%FaZ@FhLwu0UZO41;!X)06+v_06_o%P+aHE4LAX;MYHcz6-?lMhB736yf2Cxsd`bYS)}1(=t=t`**G(BzHtL+EiNKpY@!JNwj)jr!avR`BB-nO#3+vMuE((Vvys6s${M*tzfW&45Wf~p<j0wdmfEdRx@(VMpqq!Rt@6bC@HHyXdxk5&(hAY5-Qu&SgVOPbL#z9cL{}wPoSft#uV5hJAzTjkNTI-}vwQ)m&xU#h9U-Pp(a2=9O=qf|1?<}-{a8z(?B<Lz6g{}#RKSau=_tW)fo0xj5ZI!2f5QG=SpqHwzE{S%JrBG?+7oHGqU>@CKQk#qd8p7_E~~BelGPp(qk&SDza<IWA%CRU1qU5b4pfAxjMV?@5lkrH(sG;E;X7r$qkn~J$c)Hs7-KIdb+tiY)A0eooE?t-viIM#;l1uvjp=|(k4Ab736c2HoM56pePcwFY%h!<tqh7;p)oMjon>TRN<!3fy`#gM?7=}F2*ZF+z2;f4&X7lBd_mR%qE(kX-fto^4a7PyEy9TO{vhtjiX&v#tJipO2P{6a!nn+u#_B`1OPV7U1AKWLYxWytcWBMipGuX40(l!wuFeZMJ#1hWi2TtqOYU%^dD3LSl{3HIU<T@bnsd8BTCY~Hx6xxS=)_vb_Z>mD`bo0k&Cn_XK@x{xweJ>X$Q8JB=o9nrm{89OWV7ge41o-U&`e=X25mu;F8BNgPcT<7wr8c7B2ewG(cRV;5Qr?eV6~OTEZY)YTv=SH@Lpwpf~8vm*lq3O<|crkMs-`il1qTv$DWYvd%q46MbGR|&Ya)7kw{=7-W`dxUl};|p{LkF_B~P-vZn5O=j4a6zSaVdN5q_jw@a3%1bQnp0LU!`G8?3FFFay3!JgB%h2bNq-1G*{<G%Pi&vHgNfwy%ce;rx^xZ-|qxl$l%_RT<&<kv>scwMWo7<Zz3z&(1#N{Uib-_e@wm;n6&(rlSjY;C@)Y`0!j_<3TIvx|!x``iJ=8-DQb^qB)1<g#aX-WK@G#z`*PzSf-Y_ziv#s3)h07?k`3Igd2B(K0n&MdtS82o`%^Sw4S&9PHC!Qr}G!BZ&8ZSFe<VnY{1kqpWtHoi^V5pOnWH3OQWq1qoI*VlS|e<Z_Y_q|a+jjDgn>0Jad6wi=&vNbRU~<C#$VHdH9P7M8d<0z|VL8>zS)GjQX<_r)SH5G!B5oKWV_N92wT&&-T%VJWs{TTbn5A_9%9l`%#YrGAhLf_{da$pu1x;;5(%4Cbx;@4kVTeq79;zXk%5=Pw)KDjr|+C|Ee2l-xFpKZJS)VATosJ3zSkbBiGrvg3aWOKRY#Ncm-A9kmg>x>8A?!k#D{q8LZ*ZQ_t%%D7ScfS3Tnk&BH;pk~mG=;cKV`b=MtKg5-lvj%{ir6v<ayJX^qct<{U%fp;^lUIKN%y<Mnr1HfMeed#UV<q<m1=q$2=Wxu6s&9SFf~eEd6PE>P2L2DnT91n}X&ya-*2=g-oasGrRi-q0wcY)q6!X>&MgqSwsH_g}yossze=C2Ji11cAPw|DgSy%)|Gu8-9Q}LFYWM~x&T0h@iSkE4@gu@vlDSiMcfS1p#-Fh4(p>T1HC5b%`@w48W(^-CCS}M$$qN82aoH*TZRlY&~yPe)EBvz>w-0R}0Vamgy$v1oQ-t)4JeFyju4r#Now7%mlcwCA8k5kRPUC7Dv3LcGvLKS&wVGbD%5t>Wd<O+Fze4G1@9&A!mUS}Z@+o{~kfQ-+Y7Fl3_a?zBV9EMCU)$^GKeTEF_8OoSi>t5dLq^3V-3;MT>$6P?fb?azV?Pyi%rF29%gE-tz*^jX7ND2HxD(#whfu&fQVR6)?)_!4-;;X~Cnby^p#n?(0d#NQC;OgniG)n8Mv+=>J7dn_a8l?X{UJXPwB(>Zb;ZNVLs>|`j<`RUu&Wa&wC+!MFvFQ^gE6DxU@&!DN$iqzT3Ly-x>eLAkTZ$45>Y>?vI0Cvm6J#2L4F06z{G+I2GGjyYcFZuD?nSA^kV`A2_i6>NXopB5>}O2_o;(Zqa5s|!A=0N4z>>~LwP1nUBd)a(Tys15cfm9r^i3Q%DX5{zJ*~SC(6Pn;QdE;gc?Nz|A4(2?lvCxgo{`8LB61HL*l`;vZh5ltS<)8w-yhRgW(kxc`}ry#`X`dssJD%BjnaTGmQ{6pCsJmQ@u`D0+;=8qYz2Xb2g(PG$KmQc1AnNpPesKnAqVnEu#p*y?LBpsVH^VMndpT;g(L>bd4v@3aG<~_%WYLw7O{y`K=<!*MjB+?{J9!+2u7(`M$qG|bUIaQ_|M3CnrAdJ(6g=|a6<y>%?Uxu=UK0KuMLVuY^Js8_E^YR4dmg(%GTtvt7gbQgVvoDUl44Q96g(U?ChCHP5mbcrR^(d1hcEn=uwK}AYO~5CjB{GFd=vDgJo3GEqop=A0<^c2p{xc-QcROPf$keH%c%f5Yx0KX_$x%aW%Fejw^=0VN+Z?7)rL|TRKg>k&Jgu^+tedf1?BaKa|auWW}ATVA*{8lQ5gHh^OEFZ!c_*(vk&~xSqQQRD^cBYsIEAULi#a2UsY}|IiB@?wz-vY{B}LlYcQcyTWs_UDhIn9NOQtp3{En=8G0g&OQRV?($AEK`aoMZ~OFK%&7w6bxo%@SihhhPJzs8nV)LVR8&L0=-A?&A0O^=l_GE=W;@lB+w^NJ-4S*>_Ke$=vETn@tF8GE-G;2$Ud9W|`S)glnk@R(1>UbdP>`uas`YGmF>Cs%=WEhf+v7k}5Q!m6LdBg%w_h>fCm%CB4wjYF)m4f#v;?BLg81;yw@gXlP_pDl25;vb+MGOMPwdcf%vCrGw`?31>e+J@AQKwb=}8MFwuv_G#APq5I)GV>5Hi{Eec;RKE|nD-XBNs_6AuO1zri~<HDV;KC8oe1_~=>z{n$=T`_XI_?PUYv#X*r)sV@4+7|!brRf7!-yw(^Y#UlF$*^<^{_2sGOa_MfOVmyHJ4X4wg3i52z>H9|M0wynC6+5kwiqk26JD~YKv^K*L`0C<dQo<HwOmLCV!4o?rnO;HAvXb%hFbNrEC3qXZN^?TrD&tvqs(A;AzHw~-^jzswSqclnvAy7aZfzT)!T=v^&&Y2R&Ov2FJ+dK+W26Y->z)25VV9aicNwIe5nENkbD-MBFXOzvc1aDPT?GdnOwIqWv;son%(^Pid?8@B0&=}<>*4Tq7jOpG!UspqL^kI}*s(kI<MHKqs_rZ^@u*w*4JAoeic${nSKq8INy&K-ZrCJLi{R(b3M^Fuh5C<*Rjk}jXYnN$$_J}a(cBldBNJVwe-;C7zp|U6I`|sX2D#iEHTAPZv=ke_<XCF?@Q<kfHx?59IzGvmH_uSi$u`3}FFvMyHR}99H>=+bJ{7h#fWDNQIbcNIUZ_z%if#>HpZ*yxiAdy7eht{Et6=_meErKlGS+D)FTU7B<IC`O27JX0wOokgFBG(}3_@c_g}_Fy<zyW(2($`eIQD=JD%(Wyq_k4YRc@l>+zlhbWm{n)cKpCk4?>i})^ae%q-@Ic$k)pWKm+nFWJpj54YFgm<PifMOmm5#+$c*_GDopY07ryyAoOjfc!25Se_SH^c7g=>)3jmnjf9t?0KP|bxC-|m;ck#grxUR%wKdL>Eqjo<fwqCDH&#Bg9!Q=7(=E}62_y>uHD^SHDZ%`!7&J=7or-{HXgsv*t;LHPYTV9wWGLRqTtE|tenyQ{3`=zpwgpShPf5jgZ)w*lv!(}^z_>7wCw*kH32uFY#6HQ+1`)6+izY6J|0B3NWeAA^0vSaLEGEzt;$4k;e;Ntltr;hT^m@)e{kuog#<U^e67z};c$pk<wz|N*TM|5;d-}u;%yD~L_rST*q7|5W=!4XD>qTZ0Wh-Hi@W6K=A&*^Zo2~P*ttH=|okLWYC@N7&Tb?Y5$(CZJe+%lUp{%kYNt4q%IStj0{SA0q*lIX|gIuX^xYhz3mWs+4%YEBWx=BeftG6k*h&##VffK-+mqR)Z&N(M{=bxG_2HmIIg0PizB$#4nDiML-3g^h<x`;*JRW%}9x`m4-a`*)MW^xMm(ai!ZMyu)F+`j113c3)<Ae(EkTxrx-=_P>%&zgMboZ_@VS6VWp5SS968W3GGDkwVm)x51fqcpFd{s6XTOmD{$VpQu!9oGR{=fbkz60R(ou{~ck*ZJR`aJ$kD`{GC6a0hz0ltVT!MKDO6xAGJ_hvi?-oQYRsC6%85bPT&?j|^{u37B#jWf+wZBS|XV61=x@STDUoGk!kY*+dhGg8w2KxxrTk5Xq9%P!DST3|P?0B&4<#q3vexZxtYhRc%PFg^^!|+$G2A2W0$n_G!V%V|0w#HFpAAXPmWJG>@LIlZNa7(G*gQCfl*b`O2!L7cNVf4;{XSfBa+xL|AYxam&iqZhQcpjTg#N7Bs~!k<t4|$w#PNPWwlV5wQ(L=R_Bc;|7&EBng8F#ukk{5^BMd8VW~<pg>)ov$OBLaVSj^G8b;ZF5JsYV{!QC7nK4lsY5+}nGmFGG9KT$(&{RZh{-XL;2<Ywnbs89L*F923p3xkXM|OIk3`U#(x#WjLvx74u0c=Kyk%$jHU1rgXr(hGS*b|bYsq761r-#hWqFMc!JTnP^0BLi1s4&Kdnv9OhI|?o`D|lev{xvZufK}A(M93K5D>YeI}PPF(?vcf;+%{ZO+EKpNLm@piC62T4zmDPA{UIP3%qOtmseW7zpHv#qDM~2;HbRbH(k~w82IA=kI76DO9zaDTatcu9i*2-G2$bv(#P~`qRyOVz5ED+ayl*a=7#GI?20EP|0iR}jk$0E@ZNO-?3-VY=JB8R#uQ?}>aD}f9mVK|S!*JYsvi-o2fY^-cBtuLv7VU1d{&foPS&NQ(0Qq@zz{zxaXv<Ty<tm`ZtKp<U`09~!pWebE8%!4z~2V|A~M!AA{}28m`sxsnr(yvF_6}d(s44P2UP_J7%NHb*{P(p!@v$OQWlEA`FsUIVh%D{Z#gJuSFyD~W^IL@lIYr~1GUCxw5d+xn{U6h#RX0iTe6beQ623xQ#3jU(Un(1YYNY;R)j{IyYsvEtys7&1f2ln1pZK1M+2?4ts)g#Oi|JlEG=s~JbK7>PY2>8qL@d>)OQ0jfcA~YdNiW{tq{?a>+P-sVzb8=$=)-_OT>lC?puGGp|Latw;!uwk0n?z#d?Cai((%3brwFe=FG0nvv4BGER}^{FjQX0c?+4gJpSa^z!d#m;X?pK1h%@Gq3+VDlWYJxH=6;efrGbXT(xPT&6H%myYXznmQLIASsm75+KI;RL&sY{0GcinnqJ}OoB*6GNGK4Vaqz*y8Ip7EPjT!KBbcQ@_c!Ugaf#1P7Ge#=UQUyDomyW!8|Iy<W|FSbIO4Df%Wp~trS*<wg34#jYk-_?4yOBTh}hTe++6^8LIiaah7-nIao>#wZL+X95T#-k_np@Z)UyW=gdUS#Uz9XhfO`uXeU%poW&cfnn%D7;pZk#9^mYU%Aas&-;Z(RpNb3NI<p&%f^ThVr1?59Tab^mZ|9L&cvnDylFUsxA#_TmvY6TJYJFS6Xyd=8~l}?;hq3OYU;<@ss0fDrR^*LRu1^EfB@Jx8D0y88BD<h{Go;`apf?Z0eQhO4T29)-1WE2@*k28t~&kJ&zCfgkiWB9w%cY_mO@%{~vfXfxo`#D5SHdT1Jhsp9!d{6cqc}`KY*r-w>&6wusUYR8P`JW9Q*j(b5ofulcY7kjBXhu%tA1-B5P9(>GKdc!NJJ;$F;K~G<iom!>4wVUe#_glwIeOKU8A3XR#__}|w7fM{mav`?O^_4BQi*75inH2Up-Uc5B7@_0bsRaag;{BL=p6rG8OWAm5A*shZ!tq~90Sm8Zjj%#KE|>l=e-@FX#XDy9}F#L^r;ZA_FCj@fSRta$X{K%1VZL=2=Bb*KKgV@Z<VYhLZInuW)<<aV*x`&slR7T8tN<SW(m3^p3&O*RpR#MwkUr=YF@hAkqcjGolS<SWuAZo1QN~Dk9-9KBGCwo>P$*VECve7`P>tj+X3F@Kdr)x3qPE$VEuhgL9Y($$_zab{qUh@J2<uVvOx&JNn{*tZOzPPbEw7+eTV&5GPsM&5tRDJBg7i3V5`3xU6L=nBy0VPqy(@2c%BW$2OHf=xjk*taCSv(ZRvF~-tOJaXUT1uS2;erLtk3pznG`mzs4m@Q?1g=)CQ2v%9uIQ;i8sG1g+8Flm8J;j~@5Z)GVX$RTQ?YazZ2QIR$(hOUFR>B7(nR0;KX_^N44kP%ukKzrAx)_y`mi{oks)Zj%Aqqq>GxU(l6!^1uZ*j53z#VCv07tEGp!Qh~jHa69(s(%;SPDGe%wMn4nIA!VY-qWgJk2INy@BeG{0Q-R>xe!U5(rwx={qV7!{lCdsn1^YDw#WsaFTVY{ljvI-~HpsBJx77$!?iv3rpa26;Y<dtSI}BfF=T&YXu2oqG<G6clUC7AF7I2>+5|dTNu5P3{p+1#<c|&M4`%B3@*ka15U8;WHC9ULKc`XWzFH<yV!uOe95@QHAJMNk5eG2!*-cT#yF%;Qt;d~;ywFp|Z6Q%y`=N&lRNGVab>vveRFXDNT5Ew54XG8OwQaO?bS1d6b?2qPdC3ZeYuTH@LS<5o3ZWtN|!p?qW%Kzl5_ko^mrko+CHq*rJuR3W<jP|bVn{xf>aew!u;K5Cpe_WmVPyo!~BHNjksAvSt`_-TaRBbwXNi?{ShUSXI&a3|TV%;stPhZWsd9W9Ov2Ld*%fQ;>I}Xys2C4E%MMO8kMWH$K<XcoRc}}@;*G=zV78)82k*1IBDRfda61$OyB84B0&OThMPHf5HTcsL5B1`6-$DJ|rQ2rf0f)ZG`O~wF47>u+(@h04^n8AT~AA+}|UL_5x<bQ0_?K2Ax507J7@+ODFv?W*tS=;1BJ?ROt2lTltKa3$2ow>(30oEnqkubRAMqNCmhZW%+ZUI}YD?WN^NOWk#YG1IM5Ms)*0H=JU!onfiIO_%Fdejp>mF2TFV(RJ12=9<mdw{w_V`o)?NZ?IS$*-M_%X$c>RdjFlSAbe)GWBJ{K|CGUK&SE7n>X}5<`ytn4(U3EEH{oIa2&zIHD{F)rn<xNi)blwP>ov`lO@zV3P=<L(cK<|0}maM(!)~W6Xxa=#F*0!TXP7^J10vmTPcJqpDEa7k!>LLxYXel_g_ZPx6U_#pz?+=s@R7{L29&O$bxK#i6XUD9nRlS3s7|357|TidUvdRjb!qfAlFZo^nrUDJk@H3bZccH_woNCASK81+eN52tuNLM&iM~T(4nw9XlCA3EC%bNFa$ulR35mq?=kQ}po<}tXYS+W7`I&*^-3g`wP0uK$X>8O)D_sqP?ZV~p#<o7&r(Q5=_slANHfXA-Fn|{m6U-0qr|5D3^kHC1Y=l~`+4LbQxz5@>@+1ZSmAy&#{{cGWqu#54l47>?(fdD6_BW8U5m$^Zr#1paj>SDmLSuntyX7AsXhVo2iEn$-m^&YL)j<e+1&SypJ*}qj}3=#d>>y54$k#W^TUAQd73id7};Y)(Ij-Q=hky-bHgVqWs{Z@o{;cxm2$z!Y=w~#b#2=+9{P&||0bBxzS;W%I4D@+0z<cn<K-ePB<UI)tXi~7NquCWLRR<AM+}Nj6_luiA-c!!4wj%Ud2JRn6)lz@Z{lI{>c^UE|FR9HC>*<uQJSrp6lhlD#Jy6zL7HF2LnnT6s$DJ`Q<L}~My*=jA^enmK9yb4%aj^JrMv4&WR8m^wcG+hs+`&<^H_A=v<<Kt<C?uUD^a_V=559<+<(NDXKjsffD;rcj3uI;b@4UuDR>t$a{>|zO=`3R@~#3V-G%+sIKuBq#{W$CIjF{)Hc5J$5>fp2@lJ~#*NrN(yLP)BaZwiOGB{c^1O+=8<U?#&3dQQ!#A9NgwV^XXKsDH}*^TZ9ryvSSK>t*=siT<I;N|vk@^+C7sz(?VSh4{&@={$IkSq>ypW!Mzdzb57xtU(D!@$$+@PE@OyJOOcO*lFZ53-IMs5l#fJ`g%<%hZ_Uf6#w+)Cf4Taf$Py59uMK&1JygsOXJ!Q-U*O^N_5t5BfMShXxWH(xuHCJv6_I{p@5vnwX*6<Gt|?q`l=qB-Jc1I7WEdsSpRk$wfZGsyXE(R_=0I=lWyftRRDdp1wkpH3>(3L~~R)^a`i!Q{}J_r0a2BcBmqRCgnpgFjtk;7Uqa0;QO^e>}Z2$!TAG8mz`4}rUoj8wp-gpqY^1Wc}-u+A5X*?tW~k%K;mUr(2TGv^XmzD>P{E0w;_PscHY!^FK4QA_kpNbaySJ8e_8?L18fvE;qJ5W|C_GPle!eIrb=M~uQRmArG8QE1{q4}$l!9`Mi7Y1hzY+mKO>tdo+1Deh#XA!^K=9f$qc^<_y_?w$Bk&*ZZY?R1u*LQzeSc)PC3Pvsr@Uq?l4Qls_Txh9S`<V;w$+u6YoYFjJq{=hR(73YQhbIsRiA7LGuB^BhqWP?j&4YGwLQb#tM#ewmc?AVtQ38eW{%rEi6<y+XoEa^7Xid;`^rAFy-;iACu!!6QAzE<hmL^c~JMm9+YDl{dRa|PaiImwbFNCak3rwslJ>E#hdj)doxFP5uQ3nf1xr)F<gwXFxfL#t?lb-%e|+Emtey<eJT2eTYygRDG$W5rdpDgSkuU^A?T4&>M?~La`C};#Ho9{g3VUoSr1~@xl2PIN<wJNGP0!Vr|FYb61*P^5tDOjYoOt+Md`l2ys){4=^dwmA?@uL*lS(pNvT##5CiAmfNg7-wq>|I@)t%r7n$YzJI@8?L;^tOXm?yO38_}Cg4Yuc)>J5^$fmb$@tuk?k}Pw%B?r&biRm&<GCEd#J(W4P{0rTRd2Y&&cCBeD4dO2(+I|<si8H++A%yBOkbCP)g$Z{_qwI_>hSZ~EqiWK;35n1LuIxadF%DE~ze1Dk!6m;_+J1VeWHvcai#V(5bJH3ZO0HL)Y2?e-xEIMig4`gqV!hLb4-DCYB@Ld4{Y2$wW+P=829YR~psY6^5;KT!U%zxE+SzuVdi|pP^{M_q;b^Ep=l7ODQcdo9QzKAiLQ;wPy>-xivVL(b@36T4VXHTz>4g1Mnu@K<lHe|Cx1~I3*&8PiB4sTM6YdOYcKHp%)g^3cY$YtZj>W_qBwh28moa~dF}gYO3UND6pMxlc201|)dN#?A9zg6jT1yke3{RX#1=+$F&Nv*MP%1dYzpjkT2gXw<0Zh*#?!rj>XybfUsvgf8{Rp->s)>yt;xF=9L{N>0#LpAmE1Hmdg0~2qey~uk@;iMr(0f1)lOWyAbP0~TSJ4!T1caya&6E=q!f7sjY^Mm8U!-QB=CeOYhN|e8NWtQBp#=P8tTL;%HmuAc8)_?Ee(G0N<bSMnfY_2fu|fg@riFXCk=x~T+JnQpZR2v2*r0*_kw<`x#SnsuPy+U`0w<AaAa8-r{_hr4c7eW77vP^vd11sjn3JFlL2zW{g~`JRb|-St)1|V$?tH_@FXErWY44#F_0KG#{mK$K9PlGv<pavHRA?IgH5;@qo0Oh=Nl<gBfpcrWqt5Uz{ikJX90xJYSUK-xqWNpt0`&Fx&cd9SAVf7jsf9U}3rL@!7tQh&{pFb?f|+-5Ah2!VNDg+)-=xDoI3Eb7y7?=TT}>OaCW9iQz2-L({0#u)*Uq?MhCkK*xEY#!>aEUG7M1`i`AByK?7B8i9zdhC4O^!w=nZG`2vqIq0bGtK0psv+G;kV&)j_-N93oo&lFi9t@2MY@<9=jWgfe}GcCP-;0pS~tG5Wj+`#>eg@nycp;e8DVv#HK@4C<7YV1i5Owufep5Al>`9X8T_H;Xi}YVgxzt@ovxb)U^&=<5F)zmoyxx2&dK4n(zQ?HqT4DtnY;h-g$$Eih3crMeW+ifo!30R9|s`>{$6*KjxUzG!t*;TQk3*!vZP6liA?zxslW@=_A>9k>}4u2s$C09O&mZ<+te5s1OYBw4jMH2*B?-Z*>MR2<Te1AzRKOi`>65{P8#JAT_s%~Y0JmH_PQAgY1hjZ<qw=pJv`fw)+j?!GX)I%LsE#&N7!5dGGh0{8>Jwc3|wVmjPU#|7sI$A#rd%c$?40Vf;2wGXRZPZiiwkX1plP<z!5)mbcut>F~LkeM`O0wBx@h1@)eO7R0aiZFwh=C)v+h=qi}W^mUNBS3GxN(9VaAwm&@KCmaW2;PPJBv7>v^F+!L(XJqXRMEqnFXzRcU>RjD=`!zWTvPW#o`9$97}^KLJ`V<$;D(%t9AMs=By#%dvf&5GFTvtUoM%ib<nU%h<bG>VT&8`;6qps8BQmDVW+Ocqru%t(ccIPyLxhw+U5((NHaQx+i?=|!)^`5E0VEHLHU*NY4clPIO#R6lABW?I{&e1{<`SAGC(Ym|r~6l4Vn7SXfQr7<0x>T&telij0Uhum<X+$al1<ToPOZq3k+5g-y858Ri)LtDK?X4=q=FMD__2_8w-v4+&HKq}v*@twDnG)8$Q#`4%X%yf2*Lv!nKqi+#qw#>6^yxlHz0+I5Nk;X3pPTfhAYChgD@#jqLeNR&V7sdY5!L+aYXD1HI(c5j3>()>nT!Mirhh=hENGu{Xr_hISl{k3%LJU`Ay}P@ib=06-SBfrRQr8+B4@a#4b9Fdz6&^TPEb3QmY`=fIEJr^{5PwU736zAR7KpjiGF{{1ATf7+DhBsauHI+?_5`)(u$8Q-jlV{i1^nMD3N7RxWsta|?Q3M30J76ArBpJ>qojSDBB0e<I3OzuG}<MK<g|ij^3rz7ik|gx@m3NRMF9VDsXMQ=};Inm+fOGM^3%B6r7hgdFBaQ~jUC3pIHBVvq++PL@q8o9qCLa2PYex~<N-kXSw%W^|Cd6G`@{J4QU<vQK9DKq;Nrz}@DnqJVdT38=b3*cSDM_@xE8+$15ox~W{j`LXlo;MrtMTB6<aLNKw|Z3Vubwmfaz%n;I$Z)(2#jR7ZJcTP}`<RhVqJ4qs>gD1yyb)!|j`e4;u!H;WDGmw1a%X`&XA<Z`So4E_JmcHnGaeYioHykN5RJ_I(u3x!e9)l~_w3E1S8VHGyaqh0ob_xVZKBx+dsxI{;pOx`!=wnm+g&y(Y<VB#a3Jr0M=V$=Us1L{kVXf4{|6(x-jlZuz)h3aoXBMn7h)j4I#5+<`<(;b>sz_Uy)+r4_|4VR?why=fBXJI*&5y=*O1`ouxa<c{HF3c<CF=Qs=HV$8s;-iJ0zS+>&KDkDmqWEkTd}2aR@NrMdj1o+EVIb)iU37bLC6P1e5q>FZGdF!BfeO-c2)<YgGs2b`FyucfhwmBMleV@tJe~@=rANGDa}%rd0{+-v5)@xZ(yUKveVJeEm~ov>c?Ls0z7prfRE37Ox#7beAOm&?{=<Vj0=_n7j5`ga)I*iQMiRV3sw_DFDDQdxeweZG^^a<>2C}GIIR8IjM&85qU}K{%RDFvI%93PBf}$xnyL287=sH=Bu|7Tgll&I<=a~-Ug9i(1`8%Eq*}Qd<R)KyJ1jPep|R~eq_m<9TiOjN(+kZM-D8lli}xR5JyfvSD9+Dwbr*9$XF7~&d!SAvW%!9+V|DUEO1(W~C*TdjXFCKYVKY>eoNx=`wj3qN#L)<pvZUPJCN*t|#BSTOeU##Q=%CP=@{u@Q^*;=u>5liP&{!&vZqE5_pV-rDM&NhoGno(<A_8S*Kz~2L{)&JPx(?bWR5t%ySyW^cF@(+f_lk6Zn7|x52Wv?rSS_KV!Q^1SplWpzpAbbwuLGP45RZ5^!Bh<lL`WON?6(l}Fr-KDDBO;TgraIf&J7%s2R|=H9e7XzV<!&~m{;hpB3~&k06zWy1P;#t@MHe2LHegxPqdIuFyHM9DJ9UDG-xd}H9TM}_;xtd=z=|9s!Cf~*@-UG;KJ}+YbVzH!!OG*a#DfyrujsOyP<VXzqC<J+2NrH(jPjhT&Y?(Lz|Ao?~5rsh+ku4*Fyf31b|~bgUsx6cM$eHS^nqX;P%I6v4o5H9odzBuBD&WFC^f#W0MKkk_Kmtr<V<m*QqDy>IKsC6A~!}4KCphS1lr_aMLPEU4lTM{$I@aI2)_;1%iC>aFBFfROG4&h@xCGS*+7Uj~*<D(}ZtQ9lC`=LSTZgm_c-zT^o~@UH_-gE}0LMxs*rLLv6sn2-3R*|5Mx<nEhR66P;E(i*kFY4E2OSGqSy2TsFTudc#09%TTFqT`mwL<jS%Ivu}lY*ky5fJ^im`@_XxW+lDU*=`MU}5Acx)v(%SxvyhX!g=AYBfD8_GZw>|Sg%80pxzDQWpgrZ42i6xv#zfW2<>NQy3OebvA(sE#PAqIamwxTZLOAGn2io$k<3E4@b|V#xN)h8aJEUN)vRFLwS_9GsQWNCPIKA}G=y(+h>m)RDhl$VUnZL)JWMD0glj~2Uy%Enn2ZTzikla?au(n(?^b)DdGa}y2L=5aBFv}Z|);dwv$--**eEhbc)pM!89T5)crVIfEaf%)CY3hg|P)4+VMAJ1H+g9D*z-HJ~-6c~P(1J#oxG%>it>RjWhuIQ5QNbzYM9tIO4ttq5s;17FN(>s-!40u9cl$l7^gS3pBC;yXGHLFJ!lx~10|{Ih1dqO~LGs#yc%t|wiZ)Y2mO{!+X>feuYo2%Pb}|wU0HghHfYE@QPAP;lA!>Xv?hF?>7Fy3ICzf%rQh7f=C_(_SM-VyI5ZOY3LBSlKS9!g988kTGq;gh=I#ZLv9-eBJ`03WR1M}LOJ1u)S65U^WN9jf{J8HAs0ZDR)`sea}ap<1-B68cRwi%G{zjO=sX4&iQ!B1pL)lNmeP2NqebD4^8QUpX9Eai4jnE=oaxGQ=Lk$n^2mlxr`q4(W)!4NZHB&h@9h#Xp6#*wGLwLR^e$sE>Ed5%q6YUz6V7U=mM6smJG-{y8e^2VkWhM&4183A4TKYbTkk{H&wXwm!<Q^3-)N~4NtO2mARxZnl{>Wht>s_Vb54_a9Q<PX8x|1W#3X&nb&?kbGhM~2|Z%+uHisp*;#rjWwly=^<eN*j)ETmaD>-q4^O4CT~uOpO`zGOu*89>YzeE41dqD|p(U!V^d8fK%O@kL^1-0^q;-H_PGW%%A${QYMQ*WLo4M4mdC=J#F7cLwbt=B~6naOk57r14*>$)IC?(Pi;%XXW<99f~4==X{=}NR{9>3T|aBr9$|K>eU0JCX}qoXIWKGc$^THY2+rqQ$IyW#KG+$Ug_MS=T;MLy-6aIWinifi2Nbq_kX|=NwP^H%E5Dn%gO!lk<MBuV!&E)8JVrWVtbWUVu}#18aY0*<T^T1x>Y$LN(5iS;<50@gd8dW48{z7h>f&x$ew#2MdW?-r$tvC;OpgE%-w+W{Xu$AB{l}-TEt*`_@Z@3C@3W_@@+`XNO4Zpc;;A|YhY`PBVQX2}Sb-VPH35>Y$q1r@M#t^<Q<y3A6JHC<e_HT(a){z^+AOF15P*UGP7u;D#cb2SdOi<3+K<u}c}`ZAl2}s)hH3GYQA-6tOSLa*Gx)K*fQkzbh#q^_R!9hdAGSj=?j6vS3=3@luL=OB1f>{VGu2BLD2@@JE0b><Xf@M25*?obaMx{k%eHl1HM4ZkhxiP5WFAT`0f}j`i&QQg#sf*y=+oaDlDq#j$9v7PfGunQ*oZM90C-`Laa?rndIhr(ia?WkeIqrMQnxv+z!1XI`_&W)j$Elr{B%(A^CtjKRk#to3#iMe#F$Sw{Zw#JkVwbk<i}Sv6pl^vjL=9qm(@Y%T{Ursh9LwDXKW!*AE+P3N;^(XzQXe_%R$o7gLBiMBE<-*-*?RwE?joQyE7n39#=>62BM-bobP1ev{n`S$YFciEPDZ%tW8?ucm*k(7(P$3O8CL+{*0^g9l@;jP(B>4KCdniPit;PZ#oJ~h;HGuvCMShvSwOSKr3Iy>)~yD7d9mc^pZ8pD|GAG%5rs~{Ko!DS|y*kD>m3bl#NcUiXFmB+rrr~+;O%gX1C<9$Sr4ClS988<GzP+!%pWk#2FJs7Cv#qM6gZyym;@Ty=)A6DI?o7SB_Bf4<-Yn&zOtdqA|^b6*d$9iJx#8izfi6FLsb|q;mJev#|wtK)`vFd+jPL?~fr+ziFS%xitHzAcL7_G<CtMVAVsY2ot?k>=Fw?WHyDYGrT(qSgXeqJh<yb1~IfOv-!IJ0g-{hR@Tu+0255~i)Nhkt*f9ZU9f{xDS}N(#z-0^ri2joxE+zj-tFaej~-<{Y@Z3vf_mZ|@%&x+29!F?CKgssLsY7>Imp(pBdSyyZC2cV8ZFtenKVnkpR?7jnGSxwrq@oi?O%*{^w=<BZSyQ70T~g71gQzpOCc!wg}e*MG*v+rWSFKvj1|QH#S`FxOX&U#7bC|WjQY?;FS@!I<uHvrp8{W$!c|5^1>f{oY}f(-=ZJ*Ou0O+P6RphN$}tq0D)i3wWlY0%$tX<lWj|a|Yj~u!!TATz3l9FVSiVCoW9g9zyAzaP;m8g`fx+#kqq2_}9O><^ZW|}dmyPS;3OG{qB+Ah{2$%qitNIC5m`5D9kyumzAyaR_iHbX%$q1?+Rji-}B1oo~H#fpH-XN|0iOb>F)}yqhT`i3^K)peLFBPmP$=!WI@n!EXKBf*2W%W`E^bn}1j3-l*>zD#kd5zAl!@_1d8VYEF$&Qpk@fhk{@lXwtF4f2oJUIGJB`mR4@R~zK*&Wg@sv7hzoG{QrL05mR!3y`;=B9I%58OPnuzm6YfI9%O)gNDS$v%ZJ?Ttit;~^i>%~C`5$^}~96xM-Y%hETPY+^Ao&Pq-;3r1dx)^O^lgLuY`83?rm$ko9^N9HD&EX>!AD{3hb4BRxt1f$}K7X{WK3&fQPW(~QJQ<JzzeP;@v=Yo3<4@k3*I89X}fkUdjdDQPPsGvtjxIuI;q}r2Q?L4bLolU7^_>>l{I$fMkV`KI7*G6=C2IkeN^ADna_dn+K|BE{}`1>(nBJYDe4ScXVE*bEUTGPT0810|=&~}ZezlR`zR(`?|V%DG0GGMHkgBAN3`KZ^{smhez6j&an404LkMR^o$!XEl+ciQOFR`SvHX=USYpybHmSx=uctBQ;;r4n^=81DSEb~4eiZ!FtXoNE2XcnGI>Sc6$4jC4-<{*u@RpD?ZTp3WE0!a+*-O3fHn{em$)llR@MxVCBXNxNV859#wF2+MWNjjNSu@F&+>96HfX4An7xG0CI0m<(<&B-$@>2=;K0&P?2XA8s}NhOuSP&i!6`kt(6rwYt@g$PLL!XpGwcd098?4|9l~7iCH#ouf7Z2TpPkFbu^$G^3=H#^sVW&a(>t)PxIhDb3WT&yN)P0C{LEaETlRjS=0Fi1)OUFw8jL`(A)oi_|36v%zVNN8?yMU1#H&OXt-M2o-IchS*ZjngTFonamQfuUr}rt=S+?E<+-uu#RN-LrD+GBf`?8x4n4+(d0Ski~j{r3-(9Sj=v9!q83#oBvogNFgXv@AL6?jp##%-s9m9(4Kn!haao4U+7+ysq>;)(W<=F>H*GCin=^_i3B9f*{<K6Kgr^ww5UykK<A$CXB?UWaG4#=1{h8bM=_^r6`w}{ZAPV_fVJ{gG;c1$9>(B!i@49#<&%&zb1?LZJ;eUfvyiB@zD$GQcRhNYT{W{%wQ!ucBX>y<>&z}ayq&Yw1L+(n93;e(Bj3ePdYZ8n&=G-9U0C2?;t384E{R_`gQdjsbLvAig;^gvP4?<H&asB*92@l1$6DdkIhZ1aX$?xp~oN_tE4f6j&h-Wjq6r-|JUz3preSrhEOtDGh_W{)8!*Q|2>C`xgOtDX5pZTNVnkw^hqzu8n59U=tD=2ozFCapnIEz@Ig%yyuTKy2jVo?f-R0qhSF5rl9UOWUFx&<Ds1>cv(`2(vTUPK+8GlB9*Ja_uJHYip*A)1Gm>mzY6x-DTQd`v}EgbG>t10uhB+d}}BjOLxHI4%)0CT_T0EdXta^DL+*$<9hTyo!ItN(}@e`wl2599ScNB<?mrufQiFm@Al*#)rwDcq39p8zhD?07>mQV}5t1&G%uURw!JxZ|d~gW9BILw}@;f^F&$jIo^^7F|-<T%L8%Q>`p-S81`bQ9n?L}Q#JY*uFHDzRFV++E}d@qD5(IR#bfhU*QwM$g6Z!2I+(FTcpD%3surXgjtK(07N~jdK$^6KBf#a8_|2wD8Kiv3Hz`63{>`ImaDHDXo~x9Z1j&A-q90ek+dJHB#TTKyuk-wlB?xT^SnuX@JJLE7dFS`+&)}8Zr`zt+iU=MgmzwGV&d@OpTN-3Ag4-XTI*qO1M%An+^>slY?H1Ci?E&pgQGJ3yMaZR>&1EFCDCZEr6BvUaD-VTi4HZrb<ZEzuw)2$|DJIQhg~ow(F{aRZ%F6Gx#}n9{r!Dqt%ZcG@a)9ovF?wiH(R_3shV(x@NK`b%Ok$0NA{~YzT~-@%+|6v?j>LYsFoJDlEcyq0DINt;8CS!&*DMRixJ6TF1}L@6qoW}Jl5P$`jL!hkRvc*`P9KN9k;bHU2<-*qft{5BGI_&V)4wpAa+zP1@khvQitD3rz18I2+K)7pkyEuPh`*@{jy@Gj9eHSABvwD$Iz+C$DG5d%f0|f;6Viq879VY*mu1Z{!ys{)xz|PAB+PDV9!Q@*1&8u(D8!T`C(KAl8`4uX&!;JB#<kVBfrk}@xe#atg`gAI4~0#0@ejr%eZU`#>$HP@Fg`@W1l5ekcNF$#sS?NciMQ+iniZXKh{2e95&N<_b?mh0X_+FdlvPIA&|2(ob*w{_8}%w_5y|)GdpEUcRt>AsH4jaH&ZoK2((|6>p-+#$L%D{@dmYISAT|~;^h{bw*T!g@t}3WW3Sc`1Qv?&;|BtS8`!R3@3x8Hy?NC{yxODPBFn9ex=bSsQT=+BN+vA_rmk*KoD&%imG#D+qT++y>C3J6s+Nm*MH<VsM5Db|yCdbH44zSt_bU2F<qC7xU_@Gc3(d2F|AEy>`3_-FBKK#ew3#e+@VE&J4$7}g1MX!iXk08DW>|**Y09ti8{NETas|ZXAj81g<Z^xif^)8b}W-bwyGN2pI^AnAxxXH(<a0pQeLVY~{BDI8Dl-7{*U2#cPm0CGLxx4mQ=esKe0+wmu)@hr-UlvDoy6tdRpVcb0W0KmMND=?k4mdcqJf)J7!z8Sshgvo}u5!LQfI(816~KWwE^=tcIF8VF<<pK2fk+;r3c?1DYraq0O{>|jn7cjVj~n0hTToh7S1Z(zeU30-$ShdI=L%33#@TTsGmjy@w#F1l3m*Dt<?pb-V>-HBR<VHd6=VD<6=JC%T~aM2nMS71q8L9M_eoe(=*Rglpk3G>ZvJh;f0)&@N}j4if(1y!m=6qd@)4wnT4uZ>db(WbfK_4lup_~cxU$kinkHUdxfkS6)?j-AZt75Y^T{c?mQ(E^7M6EO+U;}Hwk|3YwCFyVou<l=^K1ydd<_|=LYN(P)d1-jXlry&xK_INGG)$@t$~1Z4$G3soKuicJ73MMLSdvA0~AIXJgz(`&-Ie0HP`hTHt}R&Y#`X&NDR#ax0<+H;B-GYP}UG{QLEi?ndrokhLDnxF<6761D0T7)Yd_PkgH9d1Bx6UU_(THzxF(ftvT$KwprV#EbpX+q;2p2zy_IW*~hJ9WzCH%Jj>hcEIFb+7xHT9ggeyZ9o?m!%h6cSe{`6wN)?X=R}18EJY!48<fkWZv4{<`YW+<Tr?h9HO8w1RUSf*ZD5%=$yvTDlUN?XMCJ~xO4`L2wcm1>ciCgMLHMrmS{jwu9CditD&B$zsFtjfVEuHPS3dp$(B}wTASpbK{@dQFs{YM-dC;JwJX6ra~_&OOjB8#|dU_HvQy<F{1@KuAi2tf}H5(a@~a`{cLZdmkEBvt<bW0M9&y7TG-BpCf=iu12mxW(c_Tx$VK^M}(9wGoO4mw-QfftnXG$L6(ssVAqNPlrbfCK3ddVnL&HASw>iK~P0(8#4^6g)X%u7|}v$2Y+qRvKm+ct^{K)9R34*(oN4w#VUa>MzTQruK_(wAiy22bW38CKV-br%=_4=Rqj5f4%60mRZ!r0q~bTe2nw6Z_nE!V6(F5)s-V9_vxJvQzt2cEYCG}Cv6OluTlI+)h~e+B(9c-)m^!ZYWuhIJH)4Km!F={uv*N=~iflcvMAOCFs#;q1(JmRBz;f^Y!4f}ie1gK_pf<MAL_;clXlF}PMmb9Ygcm*_5x#wUTuQN_{BywO<Mk4(S8zkofK$i6uZ3@j+JWW>9nCYRD2eYWWC6J+>2vuhD?ngAAyvCd^;5s%#S8!<U$|vAGOLbk&pkEwoECcG2wK@PMsG}tfm##l=lhuMoEFIR6vFr`#{G+wXb{WQ`up+qOZ|{ibJ0a*#ld;pu%d(`?$+fZ3Nk=E-BAYQPG5WT(9EJFi#M)o+?3OwvQQ5YCHJ4}q9oMeQ?w)1cQUeF6-k2djN00-vGD0^HTpt-dtSMg<|a8lOp!Ox!Tg<Upt>ddSio1(_HVIsmWz{zQCBq80;+BqJ31hXHaS5g1Rw+;gaGLv_VIDN=Kq`Sg3Knp&k+{Ku>10dOtrO5143|SW@e_`Xo)1WXBrIvxG0ncvIENlc>`y64lvH4CA@y_F-c!dGtZd_Hr6@!ByL6HuRQfg5>W{{x0HxZbaHF)@?o;2#*n@V4(pEAiVjzc?Xr4aLD&_qJlSYqoKB^Yu2ElZ1@TmCd5I&^{l2T@+vDE9rbP5EFd|FB63k>!EnOy~PkD<zl+?u5Z){sDfw1)M<A?gR(^;Rqane_QQmmC%acOX&vsfRGZPCtqTOU*PiQgwi$L5)4HJ1l^Ak(V5X$)zY_`d&I@8}!to3gS<V)Er-FV6}t5i{#!i~pKS#45x^b=(g0fsMoR=`anCbYT{RD4-A^c$e3?N?3R#mWEOq8z_i?EG#OLVW6i1!#x;`17RpA*cArIG%{cVAs&i|%hg4?rK>b3JXS<P<va@9orD8xJ(gne(gMRw;`?+Lvu_)cKtS}sDpXRg%d<3#Vd-(dIPV~0Xp8IsG2l|voKU4&EEG%-!XO74SU?)PkJqP>#PxY;m+d;hRM6&@^dGOdT}ylmBNFpAMcO43i4eh}4jmv1iGoI<13GkoEIcTXxL&TExb5mHA~n!p^bQ@ixqMCZ4of*05KV-XgPCbS@X8DCm3g>eoA#2{D$X`M=MC=`RbkS#rD}PsjUy8(RS@-LLpI-YORlXHs<U-@>Qp_dj%E>+O*o#;Dqe;b4H&C)IOJlJsJhtJ7^-M{Z~B|#a3MJ$2Z$zx0v9kP2SW~a9PHxa;v(rsoMt?^y2`gxoAlSJv&lG_sJxpGj{jXyz$Ul|G9G}S3k@O~P{@z~1SBPl365rMMwpCh!^1|1h+a32-h@Vob1)zXi>1_PHkdij>Og%g9O{7wave{?aIOQgI`F|*_+V71L(!qpkuo5N0|x`33d}Hsz(@r&u!sl&B6Yw(-m^gA0fdn{GGtJ|e3goX2`&nO2M-O6guPILV1k7?S{$Ibs0%0r#KB={DK}y|3-4C`;{jqHK3pswFq)TujtVXqmt87BGzbX6d98csi+<Yf>Zg~#h__JPmp$J~T)zH!?uct0_Fpe9{o~X0+x1_qYtDz8{_KjGc&XmJv>E?9-52KLvgfT`{)_$j+!@!dVJ>#6F2Ac|=P&JFov4Y*t1;6ZuRq;?9kaRl+EW)V_0z;W%)`~cc$X317ZdR>@AA^MojG--dio(F9=i7{GApia&f{IXlHYS>I~p$ZMBlyC?|)Xu>|{*t(@WNWWlwBmPrSQBKXpXLWc0P%o4Ojvs6Yb+76~Gv$ypC9$B<lo9h(Lg5)mE<JS03S6hL`QDo7ZH=7lh*o&^X<Qd7kj!ch?wE2kMH1uK}0eVCih7@_J0idS4I$!U#_<LOB_@F7aKyT|dEr-<5k&RoI{@;Dd}2$#hcgbNu)#GS=quy9}i)Bu7gEP07D`$no>;pN?nJyMZKG+GglzA28;{Y4gMB`F;BJ}*f|G;)ekcE5qe>ZI6;4+|+C5$)gp3?+z0dW=k>^!uYkF0ox`YW_~HV)As_H1xdDco2gWmaFzqWg?=j+OFOT49|oQ1|&Ww68=qOhq7fhPLBWhs~c6)&9_t^iOy~5h^bUp*QaHeMw3<EUu30c@=Z7yC*aR*44E3)MOBRC;zo)}F3It<uxuJl38GCl=p+P^P#ME1)D%S!NKRiRD+EDm6d@&}eO0Td=dgp6yKsWSxhUVMlWcQ^Rg+<9Td~SVvJcT}b0lJo_)B);l#Mng93n*IA8kYuMJS8eAHVV~=@oq>BMDO?=IB!^y(;^zk$>+fie%DNK6#oBh6Ax*x$Ky(=kTU|qGEi1>#Dh?M&CsTgZ2E$XZ(8{(_I<4*D=guOK<P_KSXwQ4hY-$Q)cOX@|_$aA3RKOX%cN8y$1t2NQ1&s@!cfnWf)1R5b638-PcwA_U=Vge;|nfp+cb`fj|HR3K4}efx?6dlnN3E6(&G<On6|x1BnG02=I7B6bld@NG3!BNRSYTKoKCC5D6dw;Q@sMC_DxjAOeI5j|hT=3J(P=K&UVwQa}<tFkk`#6bXcA5*6^ERIm#$hyWqN1PKx%1xOwQP?QA80|1HW0fE9JdQd7vc%Z*ZyOn>tBeR-CO|@4W%;J38<qEex=YDfJx65`tbG~)mUd*ZY(K`p9$2KzLK_T>K_1&H&UU$2tx5nK3=qHH$oFym8yUy`E?Zr&xmT<8{2gsI7e$P5s-vk=y$yIrG#BufaGQK=_*!;u=@+d+bN>`helF5SI@P@|LBPG?K_|Y0!LnNJ@|2d~sq>B+H>Wh4<!9dIFPVbgCqTcGY2T&{Qrcp;Ik=Kjxxu&;w{DzzljTaG-9!sXZ>cRtNX!atLV#7jULvzl<Y%wZ@ml_M%_D;1erCilSWKWL?ls|JG`{ZQ(^(M0^;e*fv76D9<l*;5T=~?*Iz_rP#v{kE2)e2KB`*z$)<|A@qM2VnYr^1j?!=Paif}10C=&-xX17W`!xX7R(cAK9aZ&I0{WL+nDo+Jo(ND#rfrHHijG@c{OdCh*B7za6>DDiYPjWBlF?uwSB_3>x!IktO8ddizjTK^J_oa7iMJPvqJqDKJ|_IA(xEPieiFV83SU6<z8adh=JT=b7l>3X+&*uad6>20ifysK7eVg#Qx!gc287OuotObi6$uu3Yp5_4_h=36o-Ft;%BCTH&mjtHj%>hQ=-*s<7Nz7koi!C0D+WHMn?dJ>IPlAO=^(c5vyI_Pj9*!j90ujf9Iv>`9W^I<=Xumsap;>5GcxhEsFvk~#s7cXpe9Ze!mswUlg$apZz$(TxXl8=^8xAQz0nbK~6Y}jC!^c&q@QioVjC%xN`^&0bYVd9hR(N;7$+`|FGD3L@sAD#1k@Hd&q{o#wsXX$M4dhj$KCn1;Q>^cW0lKIB7fl)yL+0eyE6V4e9jK>I*c?0_L^E6kw4QBT^@+?h#6Xq)q7pH!39%umj7?~p;$^KpSV425->Gyeq6LHQ;#ihufmzn<m+_S1FH9sHrj>1FUp7%X3^@aCf-a_<bb~10zc6H`j<5!p}d5n@Z(;n@R?=y*xllJbgJuSsqs(sce%=?oF=DNc{x>WrRJqKgU@z5~s*kAH4>Vshiagv^C)6O}L+HA1(H_ywgj@;Uq*U^=a>b8ezu>+NI67(d<;{Z}T6%!l|QBWc2s@zSA3%zjlqwBizTikXwO2$Ngtd(1-v+JWTrsPiM9L-)bE+$6wAP*M4<Or`;TTGkW-ja0I(edn_(*fy6)nayh)$0}W^)hzPcq%&su`}oLv;QK9i5D`bokV`36y=u|gdkXsc6Cp`S5`0^)uXD{ZA{J7O{Y>5y|G|+lBtXN@Knt6>r|6pFs7j%wEMg*VNB!JyUvx~_1Y(4nszeH@#UlQxHk_N58KSms+Id|N^SK_bK9rRow{~KI_d3n-N(~HRzBoy_eex1+<)=Aq`lT(-0wq-{yf7pHumCob8SfG8Wj<fLK@IkhuDChX}W!cD)@}vPhsBO#2fmdddwOyz1CdT(_Y+N?NkRdHo{{5p7{KF`&m;%=G3K&>OM1=suqJXd=R^|?S4{ea1Q-Z8k7cX8aM}ScsvzP1Q9g2e)V;!mpe+=+lij>@*327sz(7?4BB`=7tMzY$m&_D#}e`3Li6h=a3U?cbN0~o*m+s*IP>Dd*L5?`GO1q%c7CW7J#>6zJ)NZUssW3auBms1w{UZ^?*QXqqK!~I`W0oYU0?69NRV^6x<Z#+<EJGCA4ZM4D<P3^fZ_4#-ah)Fy(&dqXPcG8X2q_Jwky)bnCbmVolpf1$J*sEjBTh!NJd6FNQ38ieqXBMzDKgr=K6i^>!M@qXv%<0G#QrhKn|#Utjn0$1CuI}*XHuSnn>go%~(2>c+O*bboY@SD}_hz0|AN6kf`Z!F$LW#nF+F>4;B%M4U)I_8=|Fj^JVl-+m$dtOi>#khLos7cTTz_wT15L$k%#ny}I?FsJL71^pW+6YpxG3=qBuM$&8bx{PVNIgFHU^`g5PV&NY|EGgY1Dof+<}l>P~|S(6#n6%(de>Dl`&qxm&1g%2iYc1Cbz_+>w4ZJ(jpw}I)Z&khYOr45z=A(Rd>%rMex#`14G=Yw-m=I8N!*t>p7uYLXVQ{j)xOL-ie?9+6RYsV=uMkLoedsp-3<j&8-2<-fP<xILSxzr1f$bbir3fGoiBgy|7>(h?&4u|f=1CmJMt-ZW15J!Zyp$}`H81X!@wGR*1CZ1Za`8BDbadlQt!=oV*$;sr-^1H8<_0_raEzL2XB^PzG`*OkF8|rP?9eo5PmW-exAFsBCz(QHa5uUL?g^UF#84Fm*SO7xC0vSj{DcPsFsAtTsmUvHU5^!7Iq|0U__!?MXQU-#Hr};D|m}j^qd=jQi{GTJg6xHRtY;E186J&+}(<D03<BFg3IQ`_^iXu@fb4|tUj(C227Rfr*ZjlXJQ+CLl9#ghi?^D;({8<v8V@VfTm8Ik1VjA)_B*7wQnmp$epPQxmA))fRf-2yNq!4v!ppl%ofdwy47~VRVa3z}Y8yh`&*LpVk9U@VnQh)>rk4FRv5+*3{zyQhx0v=R|96*5N@fd)@0h0<8q6v>jB)QdqH6}z0l}V$qpH4IagaRIuM#)otpF@XxrJ|BV-j<2RtdFl=w%u+nmv@ZN8y6i}JF=Hk#lCm8+tK|w(wk1L>TM*&MJIXHs(_${OSOCQ__0P_XN-9c0z|~Ka@KtBIN8)x9g{<5_}xh5@R9r;x$2%#B@!(^ni-mlhqJz>H^i9pmFO&CnnmY6Lk8Pu6rGJG@x-5c9MY(B8$6NWwxFG_`?j2Qdyr!Odc3W?<K#+|5|^<4a%6ay#_SxPQ>bLrs>LxZ00;!o0n<PL7#5R>!~uCUAX6kYtPj+|$(M_d1EeT1nu?GRVnz~!3=j+e0000$07xn4rrUT1<W7mRNx21aieNO<t&LB0r9WzYYIP{9%IDI?Fk(_c)ZvyHQLxTQMU-ip9n<=VqAoGM&7#6cIkH|_n6nWhc2T=k{{Gl(sqWYnr-d(b#=Z)TnT}3Bm4I@$&15HFzvGW^Q@nX0@8foWShd{10{=(<a77n(`SU?IP(gfvZ+0-_iaWs}wh}y_4mtSA<#vggm26+&!(kxlCyIJQx4xD~TdpmbpCTLUd&tcDDTt;A1Muo*d?3C_h)pCth)YpBjWR?gGh#{3NEEu=5d1Y~Sz6A#qfelJo^)!d=Nt+~Cc)}^7^?Z4y>|B{(yQ|z25;@P^^<r5RBdyIUWmf&3-DXLzHw|NS2&mqHr_H96OP@h)u>UNatAQ`_hQ7TTGB3P$?ra%eU7)N2{JPUUioS8$s8`kULjs=<y%i4l5=`G9apk8oaJ4)sn6gu8|figgtdQXq%y2mC(++e#d?Z2ld)Ct`!#`hGRIjq0@d*pCIzN1z^<#P>Ig);lro_n|ENs8h)n$vaT^=Sqz~K~mzigHjQsVrXJN+DlDV^;+&U3CWL@wGhwG&5b<^+0r?+pm*o!*4Zkz`nLK*62uewxo7@WVNx(_HI7UC=+>IW&2CkWBf!03$Ks1z{!DaaKwm3I!1LfVuE`8;HmM_q3im03D`3q#?`qJx`rxuBXyKCQgeUx7~6lICMx@Y}_4b*Y|>^2CR_xBk=bkeJx>Mr|zb9;ELzjx`2b1f>VM+W28joLC(xL8p?t*C*}xGOXzQW$6ITQn+tSrlmhS%fkbS!n`+FLgPeEt8`{cfO^CBkF&O=iUm&(OD^3LQ@=6v4bPvZ{3e@uuRZQndRyX#XeOMN$RJ93nwoEW`@H7~5_+BJ?N>4STOc7<ZND^h2t?aVA0GjTOgarfb#=(1Fnj-nn%*O4j^=fYix@wF!3$Y!51f7eW4TcQbZDQE&tzMbWLH#JF|J9<r3SO$x5)KZfiA@fawlcwo7d^MY@Z+-@lwD(m`e9i0T!bcG$Eucp>O#bJ@$|xO|gH`5VS1g&*akQ7JoqOlD<~D)n{?xN6%+$TeC>Ng(8B-^sVl_GiQw}O~oalTJ-JpuyFz;HGbR3^Dm`GV%6+MerhBJzEA}*&$i^j*z;`phiCaOL&#*0ba;YfeuF_vL$EQ=&~Z0bV%|6?)~WcsBR(S48^s>gT|Gkpb;v*?9rY=1?0m4Vt(DFri|j;ot2=3VYj3>lFAq2+%r(&kI>)cc;`8=!No2+pk(mW-$yH~NC6W(@bH-9Y&3xGsj3r7}&x>EEl8e1S)SOYrVv8J5@QM=+WiXNka$|Nqma(jvOiZ{~m0hS~Ds2bx+4B0@O)C>{NqoutI@isp74%;XS7?E!!FSOPe4xsep8Jwf1y$3nw30t0neSl4SlmRgIgnh?G;!orl?pq0?N#0i`b*-ngEPP91ORl7^O+WhOxaXFXQHmB=O?0*(9L%<vG%<N{dROT)eRO*aL6Z1!q2R{g5O>$$v+S$Wr-cheHlFEm_VPO`gwBaZT2x%?1jK1U<@OtIf5EpH^y8CH-Y{&EKbH?Uu>mphlCZ11s(gK#<jX+$0>htG2nnQ&P0sjt;&kfEJ6DL8ymfhbw14_P?R-i{+H(MQ~3shAvMr^zdX&$EZrS~Es#m%&f-Wtu{wEmXLo2Ae>Pc8ifz6XcDt5Bw)18_P(}|GqRS|<iIUd3G{Kv!s6pmufxTMMA$!mm3}Mp>7K)Wjrz}6g+%0@UGSx$+w3?W*;&4Ma$s~1O2`6nBF50F+q+;%exd^W(azkvO1_4{e9m5dP<$NNl2+dWpd#n0rHmq;84OFqc4I7f9ezd=NXhE!d;+fyj#$oU&gkW7SRj#!1967t+Y7;F1dnqW)dqU@Por>YASS-oV@ytOGf<F#;8rzUlxTfrZmK#4ZgwW-g-WC?ZX1T9<bDEE@e*z>Pjjne2b<f&)95SwFYJcwNAIZCM`lOABKz<xk|A*#(h0#(2wCZ6wg$y(TGm8rr0!PLF&FkpU)P88nElJM6eki$=Ru8O1TKjQKFb<oCq*coOysImYZ-^^!-#RkCW#1?By;i#)9$lkB2m?ci$Uh@mRZuQdFDMn5!*mssa#BFVZpw)?Oc2FkXab`sbLB5E4|AQf#kCqKfLdbGA9L<NCKz+S`SHHqUsWIa+LgNah9uea?fRY7AbL`YRKOA-T@-x_ujGFz%@@%bF$KgBm4=Lfmidq5d`QJhA5`e?m*%Qxxz0NIB0POlTA=nxs)oTdS`50|a&M>6i)CY=h)awomI+Zc)H+~ElkhCQ4iX!H!;hSF6^S=edqGV$sHB(pmX71~f6dtYP!2qB!`2khe_5asBbuy04}FK3I;JLSB&cb0^=*Zej1&h+{IP)VoSY)Gs~_qY%?<@BrLmbaj&ao!mC(1!>bX2^U_AZ>qyu#s=6JhLH?9w(YA2g8HQfu^;Qr9-#mO*&pX^+-+FGTj1pfI^vQ;Qa+T2v~^g%_!oU)xzX+P(LuhD07C+Y%)O2N{-mH-fYlE}M_Gwjaa=+)B)lZpKl+8WLmkSpyVoEFHXm>t18t<9w#&y&XOMFa!~i0mkSlAn0vXLNPjh&%~7cg{-iax!De`6@G9I$}unrR+dVW1eh?NgailZ3+0z#i_Hi9R%eW&T22JCw%}G5_8}Q#5S2ClUc5I8mc#lZNtwIIxcV9WI6{L<bivKr)onIo+FFffgx9JwPh5r9u@x}!$(*@i}2MgVVs?HyWI4bc*2N}uU~tr(6w8aVQy>plbg1I2=Q2GO%^dy8v{&G=-0=EtF89I9Z>T?9HDGf@;cR0u;MsCO*uWxgDd5_GlOy?{P&=rf=5xr7AXz!T=Lk?O1prSnOSQEOx!z8B?c%8$oURop$US98Q;}{kQL%m3(Fb;Jy=FgO4A4Q;U!N0vO0d)JLjSm8-L|g2N^hsFvC2SJhoMq&+rzDx;;H<Ks+N$Tz%o5tmmV{<w(+(2T@kYr9oy4n501Oa!F$Bpdyfy5BXYSv@Ry6#DAn|7B_T612PMRC@GJwkux<`otM9ya~mQhpqJca!PSK>b@MEgM^kr!TMO3QWJmA#|H^{Pj0E)xoHd&93`Ak~rK|>|AJUido5g@0XoR5AkOkRUqW;{xC>C$w28U9iUj~Tp;2MSqYOZersR2TSofw;<H9?7lU-ij)gZYD!qljqZA9kz9ZC7{o9U_0Et@R4#2=0=n$%~<FT^4-vPZVQD6>dufXiKgv@vo^;ki00B5CFsmf>WXO((>HXx)mhY3xFsNoK%hpBf|8R)l{eAiZ*K4(7nzW1mtC%RR+y+__3EG9a~J-2RZ$4Ttp(E<TD_Mhg75@#|^5f21w7uQvi+*MvY(ZRpcfkFtjJ^>N&k~2AFxWeaL~MWDIA+T?^J>FVZeW$1wWa*HUvxy-3743*}G@P$F{R$3Gqo4Um9f*Vk{3%*T;vQgf=D>oF4|O*Vr+lE%ceM!e$+SEk(W#rb_l_`rqM_n_az(5F5BuG(<?Tt@GTPA;KRzOVI(d6jP>_QyZH{0f(=pS?h=;v+ILtVeqcTpX{k0Hx+FOhNbsbQ}A4h8}O;A-qlK@Zm{2fA7UNrJF#(pS&(o+L`N&8w5FpnrJ@n0%!k4Z^V5J-Vg=KH5Mll$i&B24GGh{9#_RTHi;?L;){Frc*7LIW4xFhAV7kQyIv1DaKv~_kXVtR*X@D1hG>M!BOf2zBzK)@2C)ZKvgSgEx@<5Z9=5%U>Sg3?Z6orWbWV}>y6_N|4<Zrr3Z*nWh;mojUw$nzl{WECd=8Qm$0Zd#2kJ$5<>mb(tftLfTD=LF16;xAGWLmLm3Pb%&7v^oZ+tl<tEgm?cf#4n$vVv?oL4p<Q4lz#!RkV{I!qv0Ds9LuMG!OE<T;l=<Xqvz*rUF7nZ*@oR~J}^P3^%?>BsjsS5|0(@&YVk`>jDd(eD~*bsD!DNV!qyzR6rC5$n$7f~AXnU+d?+yeWkdLnO%;z*|cDg1e$K8vC}?9Ok&uAld{9Gn!%h0ln50AzP5sB_7`P|NUsMW{q#+_6${Pln<RVN3Z6>PJv;026sOxQ=t&AXj=58o(vJrCk)hUJXRNLMXgP0L(7{fjVsgcO{Y*pxNOdxk$ELzXz6)n({n^BQeiQuxj`@#EZHb+?kaZ>emoa_Wo`$P3)wB&B#v&rPoU|js&i`JQiz4p-D4jFGypIyW)khK-1WDiuF_0u6bYf8bLA%h4LYE8Lz#+o?0lemS9g^rt~~+vWDMB0I|Tfa`NCmbmF4|bi6BUZE^{%<s?HqD4gO>?Hy9BHRcMxSl|XcCqb$$XIU-qImg~?t+ecIExqNx-Mq(wM_s`Zhn7weQdJnENBK;^UyNjZjR%6?kSb)*z_O!CC7EU;Dqs<$_5wwi9!UOune3%7=t{}rg9_l#Prtv>Uc20P)lETZ+vQqDd2WSz5Yyt&IZ|?fe^8%e@*@uDr?-p#L!6)pJY1Wc9WcDJ_rYl#AVWwr)2V6YJlj1f`eCZJEvm4U9E;qC_JSc$Ux(}zCco@0fzDy@Wt0k2U>^e?BYxGCK4y4=5nvNHdw+Q$QN3@Jv$jAr{@Gm<-03dh_gJobMGUNiIxmC+%=O<2?cuVZkJs{IH`$@X0IXDk5-$6DV1jd6Sn{&C^=CYI)+f*&kzkt;mgxd)h1a?_l)>Dz3TqFva$Mf%mkhIOM4mUu<#ZqIo+!BQZI0$Z_oML!aZ*}ZQ#Y|;4D4ISSgo4OPU-Eh_TR8gDpSk>%0+JnnI;4*@B`$(@b#D1ipt1Vga`4YJMU&m7Q;ikUb_uGfiHV_BsP++H3%8IU6S}&XVqH>&++S5e<-k|TzF1A<cVyh->YxwG?f=)8HJ5&fOy|fA-U~mfLMQ0ZktPgOv11&@QmBFA)o7O`1s3J;3G$o4db@F~sf4?kJAuuxka2{k(g~*Qq-lT&bS?Hbt6{*)PES(eOr>J{K2UG5q8Ve%J0aJO@2X2f#!maJT1hA#z`5pa4zlg~1@v#_&fVB(rmEYMc(g-Nd+TZ1F#V07jS0kcTOkknGlKc-x|cCo&dgO9@L=btb>uV&1A?}It@)U0VK5Gja2kegSz2;GI|}VV_E0njCX&aUjIJ697b9Te%tylI$2UMA!V`p$7c!#s8?VixQZkeuZ+;DEopAcI3@6-aLR0xM86yA;vf|7gWr|b*(#FAH<AG9ogxh@cS%kwDI|qcF`xRotDSFy6EZRMO>7E4SKPO4v($uVQ*RPZp&t39v#u!N>T3yLE&;ctcB!pm}%O#wjbr!|+2IJc->l2U1;0>)vXP|4iIpeoOym6`ssAVHq4E(pCtJ7{G&0t;WY<QN?u<v>}UcmA01aVR5ps^lO+0CHtN~M~wFVt~w`4ZO|#vq~+gEB!2Y;XX>!%2xuV(c@7{m@>!GUdRT*y##nTsod6T`<?ha8N((chx`wMqo55{Fys?ny<^n1Y!z>vxU!Y!?E!{d7?I3q}qHk{u}G4h-=;eZ4HjILOS2gqk#sTyTjFNqk+`?nG079j(Db5RHKUsF^zYa8?s@fR5=@1*{;=0qci52O#zGhEBS}}D{d`q(AQ<^1u1_jR~2KuW%{dI2ENn8{I`B>hHEK4-~uh|_X;AqVx^w0;c~Pt*tjS&%HAIHFS5YksmmkG+TM9D!bAx=TnM6nAY|Oz4_3oH;`CJ>UJ=(3?&Sr&)HVJUVa>2H9y}P<B1F6&@_-gH&e!IuY-#~Ps=5F~oqRwOIMgN+X7mT4(Km)gRPSSGhWj5>|BZOw8aNxkpy$x+J;L@LjBVTt&~q1lInXd7D8|&NeSF#{PsMIuSVjgiEB*6A`R-tOx58LH0HHBqfwktk*J`ae6yjFf3~?YO=8qd2Y$;oWSwGeyzoQ$*k>RdG1!?{P)|T;vq5#l)K4Lr31#8CpDLf}O3zUIX-)kz3l0^UkKjt_x2sf~`vX|*R{Yd>mrD^5XTTgJF6X1SrQDZ+)J>ZpOx@V}I0SxB!3K~<<!#=46B?suam1wB6g2H0wKHixe?Oa^BUvQ2gki0u$hXujz$7^YZ%9=(YgDfos6Tmi19n?N!7oTpb6f~K)vid{=U3+{)LFze)m#kOgOJ9ZB-(}y!GN8064`{S8x9}>5zl0{T2OUq4O@>-aCe;5yLDnHh&ImBFsYWWW!$B4<Vr*Sn#?aBs622Fqf+AqFcB)9ZSJ1ggq)E6Ai`kx7|A-$KFq2RpCF}-sJ8-qW47U)hSRG-O@H~pZ!>1=Oy>_}&7O>;6oql}BZiWIsu~wV<+VyedwHcxTI8ZHV1K2Y26^DL^N~ha6RV&8CI*kR36rr1qg*w%J3$AlE9r@i6A_1>*Q61rj2q}rXZ&QzZv@4#v#&!yLcfrvu#3!FjUdxzU8kt^V9{_=HH8jE%%b+pcK)kIvos#~`A2Wc#`FSiqgtMSep<IkjHEvvU7n;<i%AEo_^HVohrQ2RGnM6h38y)vJ67=cQ58!8lObIAfKi=1AS`Aec?|*Gm>BfgM%p99z2Q{j~nLyOEI^^kEXJpK@Pza3JbjP+h7&E4>>dPH%pg(h3LL4m;V4`->h$(5U)p)cFZ3cT*OLl1O=nJCWfp!+yG;SBQ=jxEc^TxzL;{;m($YDj?_q=&8Hgjh8kxNAP7+cDBF#9D}JulQMRzk|}s=e9&Gs3;2=Qd2EQyEkpj;<c{416GVcY(c9UdLa>iZir^lEK8YxsdzY`Bq!h{SY7`^C&pWmLPiSqjK2n7SaSz%&gEqb0G8P3SvZ%|26^-6P^rd{XqsBhmT<SyUClu+Zg6J8Jc@K9a!DOrD$~M@`+KJGiO4?9%MF!qlgeg(Lv4Qe|3sTLe4;|(6DP$J*07==@lS3mBNHW6*mhWlp#z*_k4NP_6hJnP$_FMkJ`{NZ649Ho-XfTflDK#1cOtHvjVIV&7&ONr9Vz`09`>1_zsDdPE*ex>d!;AOcV4q-#`AAoX!-pkRcrY#%nn{8IU4PM@n@~N1LOOXeIfx3u^_H&;hGy6eSujTt!jUcd)-1r!%7sper%S3~WULhR3NY(vF3$pp=rh2(tSiJy5Hl=aQLxFxnfzuBBIc%D&s;>RU0*YQC8wh=I8;7~%B!047f5l6xgGgYJ#Zitmx356Fz-uy!x4v-fTM-h!zA#`nA@itJ#=k(Wc=kxild>8&u7GQR^17*M0PXMt1dP{IU!PReKqm|fk|(wa#jjjE*<&6fX*XUxxVRQ_%TQ|s@PkQb8{E3*0Va08R@F~<(6MV!rL?Dyw|NM0eI#3uv?n<;$y7A>PAmHVF9Nh!@KXweuRj|7EDL%3hf5Bx+LEGp#OjY6|)LQ;w#b5fR}C?l3kVTqwC<&Eu5Si^bPX(n&Fm-WLT!&|~N9|LN&Nh<4fj+CIxB+O>OFbpD7Sqod^g+bfEWe;$F91{t4KiHKNtXluZy}vfuoP6GT3u$*TGf)AdoF-UJIvl@bcg_1o6*tm%WzEGjy69{aX7HyG{zT61n2{>K9J^oItMm2-64eBTo)hi1GAlhp;mU;~%+6K$-7qV{<=LS2$9?J$lpuqXTyiK)kLIv!eJI#yB=QD>X4<OjBU~_I;VSoda<V#pE8l4nWLlvf|A=@-fHR98kWJNBG3m*rk=Pk4qwizCG*VJ-yGChoeh0KHGN)KUx@w+$sB1#BkU@lML6j>6DfIp0O;+_m7vWPJmY$u{h8C@h0O!jlITT?k85b>5>oS)S_J^f}Df@X9z>t!VFF?CPP#e?!@CCgu8deBt-H+%*H~VqCT9QZk@>l}bN84Au`O9DKL@m{pW@1!rLBlzJ!suABP=KV%xb2ga4V%}mjp}s!_w;R+zwlGGNb<KN6-Zwfj|OG!HztUoo$~yVa-IlLet0tw%+){M;vW@guZv<0(;?ujn@S0}C%ToBzelNvC>4vxoYXDg2=nB7{7Z4Sk+~dN`rf2YS0H48!3Ur~5UBZ(rAbBZ`toBe^N)RS*Z$c9`q=?cTqz2el`Z7yhejcXI7h3goO4)-(g0y^5PkMvBvQ2Lr9(JJc7Omf<Zq0J`(zDYqzg%JE)d8VDKCnAd%g)~0KEwJZa{+-5`A(WP2=pq`5DsQ?cZ48@AVLGJfl6cQpQWd1rg#Xk(eOkfcZ=lU}RAw*Mt~aF4(hU>#rC(D^aT#A@(dC!sHoqdwE_5Ea>K+I3XJP^WV&{`%wdXu8mf?C$+tWimwT9Q+WE{imuB(NwEV<?j!fmQ9w>rKJj#CK>+v4&@^j>9cGr~PNFsEmoYIP4R=Vc`LwBzfuX>{#Af<S<Dtp;Bn?%M3q8>;8ng7qbNh&}0rk#J&JA=6ebeXfw!zbx|BpSs?w6HtQsQbWRg-ISPPyO#p(ig!;d^hw-R+UiJ2sKUM*ozd9O98?zm!t`0^3stWU$jddj5n#GS)-Q&k@2Ho}RuU+gK8zmGa=5J~l#WyCIi8C=#EhYim+8SndYiWKBo%UI`W(rZ3Q4wjPz_v*l$FsZ(}srdp<mC|~g@{B&%#pvAU=_7wAY5ul9@+W>L`Q?eGX5V4_&f<NssOak*mbvZcU)y9!MD~7^CL{lu1i+cqZ`1<UGXh?{y&u-={KE6+7?ny_-e%54m=7^J9^@Ce;Z3~TQ*iFM;4*Y!725Z#RX%d9ue5IzD?2=#lNO8*ZxQ>KRJn9?0Lb9IWIByHg^!k%|Uch081C{78O&Cx0?M>0-)k^(6-hu)@BVeQw_AZw-DQ#tkQwqb>4N`~JF0#`)8&t2-_A&Z+aB|uiD^CCiUO2rW=|X{qRpL=7G#uR2qZX=qCGJ&Q6lzmR4opkVj3O_4l8`M|K(&$;HhomNn;PF|c?AbZ7^<DsFxN5^(IKgk%0dH(ydi@*V`ksV_B|0{OqdA{UTQ||y`&Xo3wl>%38pzdFEBJ@N*yY|jI)bIf-Rizd(B#|+!Xa6_OmpQ!^GI7_zu2BU(+Mn!A5*;t`sn>*;lKBZ6}DU+!HgU|A&3Iq>Qp{4(8>hT+%35vJBf@PH+L1NZ;vh>T*u|3GMJ<ZB+zeUZLXY&SKqJ^xXxiD02=pRwY83LsoPn9A>xa7_*2qUOiH1oWVP4_*FLN3zp@L+l*<U*ZlN*J!WAEz9$5<c_>$*&2pqqks;nP0I>Ep4K2JaEgA;{M8qKtQ5_Rtf7S+}<sx|Yc;(k93-dutSulQs{D=;&Et46!t)@&65{wY2#20G=qv%*Se2FFj-*8Vz_V&mccOA&?So9KN^LpSQ!nq2YF|e&?uY}m1`?Y-Of&BfaX(lNdr^u=Q6?mW}+zV?CyG(*oMds6JDn6vO4y&p03J*`?C8ugxR*I@OI9!jQlTGAMG?|Dd=xHK7OKw=W&~~q6U(hP!L@Uq_5UynvSEcCzx>IkxeF)iiHIzS{wnpc6CS?6W8{*>4WXu%OmvB*fK=&*$(HzJTJK?ZsWx$oJ=IEHl$X$bTcH^*N##io6YWiG3r4OxjhD9<G0Q9P+L%fY{RF%Ay*F4dR04=JHMY;MS-^+SXa(MekJuuS36ssNDoV*oFML<1Q;~xc)`}7RzO6eso9-2Y_PGLXL$@-_z%qt!;<=bb%FM&evM=lOW#KSic5afRCMhe3hRR5$}W6F0MiSK<F4By`&Q<jRD$PYOM&!2=KnbGAmRR}h?rb3tjrClhYh(R^<_DzEIRi%C;acjDySgZ*QrE-sc9T<5Lxfq=hrHOapY+OPC5`9+-jtt`U%|#T4j1zKl5qI6v8P?C}CkA!e@jD{OQ+<cUP52C#+dnQY`Va+Dwq9_KaD$fJK$}SUeRj~X13_f+1;(FZUyedUcxxgKen`%BM$6CU#gfE6{+g2`a4(%-ru_HRFfdnpb@H$pa#tr8#`N76RQ9}Zcpd;+*MycaDHq+I&Q08d7}=5}A#TKbn>t&P#-dgR&o#&on4XA#F-hkAvw0v?PN$McsSp=Qt}E3(QOwQ52<*mrp3{^gLv#54Q$=?rUO*vrl(fo$N5=A*ufS)Yc4r?KE8K2Keiy{&V3`KdsBu208O15xDllhxwA>>wo$sr7yrl-}0>Zn#pcrZ?n(C;zXe;-(4+#i5jJ;7Q9QJ}OnW7jp=ma)~Swd&!P=N7w>_Bw8O6*Ey7705s$Ad9PWbo4?U`!D;<L6F^p(K)+XTELoJtMP(#r~?Nok4|%<>MQ19rTkHVM~bf9W-<xal1pA6xC+5&S7``zDGmP-1f>wlGOtUfJP=7*t4}S&{|q%0um$XSqDo4o;w`|Ce5RrH#|A0M*XWEAMrW5Pn39;L8p9p_C_8eNd`-aY6hQFS`G&Tlmc{2e6p+Q1~Q5g_$TaB@9{cQ63TBlVfaj)o)`dHT<Io&;GSCrLIF;myK@XjQ5sQL+VocZgdHGJpNrp`FFX`owtE&hA${kn>IpLW(w`Cp$MB?fxM={}#bDq>tn(8qO%J2WN@A~I$xjf7Ag$n2)bFkid*+zHteMxf+6|lCMWjPFiWi-LaR%I=;k3$VX*%QUQ&;Az;wv%5`U#34-`M_3YQ?wMW$mY+@VeKKr}1WplE(^vSj0*$zff=DoLQ0Y<x9qv^%54qH&;GlP0q5hqgk#~ZfDl{fn3=6gUO^ohg96Yp*`l|sL_gc5p;AuQ~|y_Ffl6~Fm^!C;F!hpsK+!pMFLy!b*M@RMNH&MKid*h?rI9Hq_L0;13&B|92@F0B{U_UWW_z{pBx5zTIIv=epMwgP5;GQ#F4-)pv2xopOFSs^iR~51*L@b3aTrnIEQU<v@~VLI{L*DM2~K}w(+l`r?Df-^qba|XvpsvQF&-Tyylv<ffk2ytzHFO^;n%VPA8jH-=DNaE~CEEZ?R~qIF^jF^R_z!wbolG!^8U4p-)g~+n=7i`e|buk&taU8gjT*BQk${6L4{s=n+Kb|7^@1nOC!8wYwwiSBAUqX8*|=|Fo4QS&f(`Y5U*cc%315%v#Sat0W6HUglm_u}9Sw02K6CDA67NX~|6uLkJn<SV}7A%T86p)9qpF3J!$6m-}%9i<qjBxoYFYy>Ke$k?l2z&GqZ-dAg6uUupbq*uYD?yDZ+ngO$Ia)Rct^V;8z+qdZ*B=C_$To)B#|e_V_?qB?zl)r&IIF7l=*YCirrVn6WJq`g=sh{3xiXv_jjUq{SQ8(L?nd>67h;JzovJ-z{MVQRN&AR!f$S2`;zt9$4vF1)GuFAvGsIEAT->A!PgO2KOg^*!ZT#q@hE4HQn>90&Y(qM~zsF<R};-3@$f8XDu!qtA0rZ&>4arX1dhgaK(}kq2yKm15=KjMzXIpS(}1G<r3oJcO@Dhb?rwE|_TKEen9~geYDdP2?1XrP9nb<HnB+U2*zk=Lqy_-6$=FTMQDR&FMi@j-IoCDAoHQjs?X?t#o`2Btj0bGk{2B4oSZ_Om*(+YO4#x1&asg*_GJ6_WQ~#L1zRRNqn#W{x>m7&ebF3e#K!8utmJL!AkuYz29#o(i#lH)itqLSRrr8-I|>D!*v(mQ2>(#J_vK}mJZ}V#2ExT$_CeHK?RTqA}Em&HgUz=3y3T)osg;dLZd062#Qux4)w3s9-&GIt6Nwar*FK8ee<uUL^l*djKiIqA(5E~gR4(Yd{dvE+c<K(O332eaRG>s6OeT6RFDRdfN>d=N>Tr;n(DYH)utYh7Q*gq$cVve$SwtHha!+ryH|i}@7z+c!^T+K8!N7pY{HS_1w{4W%?W6EqD6i6XzA6Ozo&vxTE74X|H4~hBkCu~CVGuJqlm0|=;#iE=G4i|A^$#m6Bibc+8z^(HJ0AJVpcx5r$*T?QVt&E*<3dhqcAFoCF2*wtAltMF9-{Ck)O2ZH4}gOl|u|cY83(rt{H-0FEY7|evw84cm!NY+l0K~0dS3BZh+r2S)%XmnC?bSD6I8Wu``Jm(GZ7L_%b{0{*Nl}(WWkNxY)`+XfR!sz@sBJ?Ae#NqtK4ThMtNL`mKn$%G1#;ZE7pB_|rm0zXdV){}N3VY)BS@9v0UbBXR}d{eaNV8{Yqgq=S)yN@0i%KJhlAw9F190=}F+r8I;#&l<ZnvsOf;FEm?ELa7L8I||J<1fh=@yJ1qq-DG3pVs|<*AS(sY!qiC#9kzEx1i$xXC|@62cCTZr*7P=hqYROO#9Om$xzW*AGc)ic1ba;jj!jYHVbxth+ip0?3;Ml`U_eMKC^#kNSuK9b0KOEP_Ue;4z=ztvFKlS<p0_z?Mt@dvC)u~_yG}AWk6cccj$ySt7>_iWSa4b1*t*y%18!-ZD-a<@IB6y4prBry6U~hPCR=MIyn!FQrxh{LuoAY1tRSL(){UVt#CXboY#c={+`P1TMR&i?X?Nh;h-=T6{W7GQ&m@HT5xAP|aFYarOHA$q0_C;LZiIGVl*R>!<i8H;pE#DG56ou3Qk!~Njecy<g(9NYtyfwvAlugTqD9#|0w+1$?y_#55S}khHJ8!51>Rz<1p&WOoa6_)g<NA^F7M}y|2~0KsyvYt1zRM2hD&JJkkE*anF(c|Eq25XaA4j75(V#zV3XRvwA)buF-zaTA?pDn0Dhh3%z>|GRIJgcZqenY`O;YjB_1kS$@1}8r|Kh+ijR1|z6he&BvihS4*iIXhZ^K@!GrZLTyhhs{fQqk=sdY+hPa)sK&m{yx+~Ew_x4kZH_DMXH`bV&#fI1(AQe2WCxI;gIcbf1yfc61nyY!DDT$JHJ$KwejgI|oxgL)%0BwlLQX}1GaSXD2^S4MQO?oB*&Nit>7I3hTpchrg?cYaa;c}9Qs>LB3LBDwfaYh9dYr8Gs7dM&H*hpCv#L)B9*3I3MO`%uF>H^(HblYg??l3jPmgysD8KkYFUD^gEBWxc7S6W#Nt0r-ng<<2==c`kagN;&JK((sW54TOEX@xkD5G?1lBI6)kkl<|Z%=zvqt@*m}w!q-<)M}og*xHA6D6;;K4YlyKm&RoelE|I|00u^|($j*qm(<d|oas{$Hf&DzFc%+4CN0Y-2JcnP?|h1{thT&$Uj<gHJ?*4cL}zc6Kwzb7`|Ya0D<Gl#nH5u}{B2nXVq1gsCOHy^Z3uJtttnK@M9bGpLWNbh>6gx>if}Z$|9XFr&_{AmC0sk)Tipz9=42n%p8QryiBt2bSA67TSt}8K0EbgC4f3#DkrM(1qZuQGS)ebDJ+R7>gJVM?M<4ji=CV!)YYF(ckVdUlLFB0$kPX1$0%{d+A5BdNZA>5cWqOnmvAbYPbU+}OwvcclZqiuC3i1NQ)9@k<AWbIEL0-tIV0AUw)EZR**GVfZ#@`9w995v|@(G%kAlg~ZuIObiwg&-{X`z<apBc0itb_HzjpNlEQL?2B$d}LK$nsGz$*pk>9K(Uf;eewyv3?H2G9odosnHIG%Tz&lcT}+J2j~9^l~AZU5>|}1?_iumB?j&!8DhX>T|Bz!W_~Xr165V2@|gnh#sG#LE?ML(#QZ)eR+KT+EV(Pd^eRO;ewHO;-Hg+d{rO(Dnua=y*aR5ycXKOU+h-7@SKfX37xD9fhnY*L`t+f-<6PRsnAWvuGru&h#g%D9<aJ=4hJn`+vQn`DNzw=Nr{}*+RiW$<(2Lk$qe`VG6I@w;Zpp$CT$dE!)H@2L?%=yV+#|1YBVMy?wcp%~-Rzm6$UO%+#(aoIJ(8}w*3?T{^wGX?sr^lU<<PW5s{Bjn-*i{&L9rMK!u@veWB3?=Hx5*X!{OhC6QAy>)-1O)-aQNU3SE4B(>r<E$bWu=GcmG|MKDG_a1O5O%|tmoz$PMlrz=oGoCyyq1v%I1));6_o_(LPBa6C_wIJ7CMVe_up3wAJ(V2+!flr>~aWOH|b<r3p8ZVPj`@LdUmJ0x=FbxGqh0KpAyjw24F;$!}7Lc_8YzPxY_pHIQ(sMo+^_Xa0yGM{so+Ob<N-xUQik`Zp$zL@B%XU+ojxaIT(?p(+?*>X4Hl|QDi6kFjkwD+&2LTOHG7{>`v;<wQHX9k89Hfu3ri!fxxlr^R<bJ^e(hyUEBpyr2-{*tE=E%jm-Q%Et#!;tREYS#^OqGP*8Sznc5n0PcdA%duf&gk0Q+NIW)1}TyT1n<?LC7JZ!L<3rj5x|XzGGr3;@?7_)5MxKx#^exb#}CMfe-n#u4TdE@sC?<A8ekkZG&Q{3)X^ToWzRSn=LbjAUki$TlD@>-l}YmlGe*;(}2Tf8F`P^z^2`h0->a*=q&N;?0x&VK3$k8G5zRuc?zHlIIOhGK@f<;G29tQmk4$(hpI4*O$O=OOsTOWZy)}I?4ki6sNDLKzcMNvb9wPvAbxHi1U54c9eL|~Zu)EKy{4d;q-kRH^J19Ig`Yy$dAA_q<4UELdmsSlflSXvb|?|3W&@B8D*``i>!aFl=DM~sF$WicGt_k&?PQFWU+X7dD?B1{Q=!v!Qwx(K&z#^%s*qr4ZoZWTd!Q#~AC{ng;&)7^<!g7up8FUYDTbD<awCf9J}+l_HsA=>bT{hGH^;WFh}|1dK%>~?S(X<go3;LP5NQ$$FgwR@kP3?-D`u#`$}=pe`$DeemRQjeAL;~8=5VOGMjeA-rjcHZ#B>&rqM@ui7+=H`og)v@?X_|F$lNWi^8+O!>7hKbFSyM*JN`ir`w#2Y{*-!loH%4U=CxZSS9!63Bq33spja7LR-<$(P;Yz6H*%Iqx?PV}nK`diT;xkS0!~_Sdu4h83cv&Xhux=<!zM6iy_>JRKLkYprC=mTC=1z?0~34RO|Rs7Ib1Rb!Y}`3T*#QD0y3Ud`3W&mWU!wE1S{K&`~gcWldyhVvGMogK7hBKKSNG%X(p9F_(jle5hPX8cHyjNSCJw&%N^Qyg7ic7E&moogjmw|TX|!dGLh>`HG)v0or&zFt52MpcJEb4^KCN^YEMaORnlwqYIFtG^f~0LH0-+yKR`cOjbZLde{J0&AqP-&j3*1A#gLjb0e86(h#u`e@}0q?UDdR1-L}3jj4bT{qeTsV2;l?VcY};u0_Z}6URC|A+efv|?v$tk1di6HkWkJ8it}Q84c;3jaU=*J%yfn-Bf&<#&2eDrx*p@qRTbHd)B-0xo^?iX12B@tmkIU&qz7pZd@E+nauBF$LY9mRo>jWMWSEXSGfmdk%8iy*f8uUP1^jb6TLPcE;?bue0n(JDiFw&IC(8q)q<&APa5zi++cH#4O%{zUBuoYbr-dSAPobkrH=+!g>YzEhQM6sd#sZQzBszI>L`vgu2R28OgtPAaarxYBo>L2POK7;lBJBCt0n^RRdTEhDYJnfEL?|F7UAx)HOeXO|7;RtQD`N326?|#G3Q<7ga!CnQrLZYG5b9d#RmLn-u=S0%%h^f~k*6b7luRLO#Cjfx!%Ny;gpNa2WYSvX>CP-wM`dVyanzOh|45ID!jfvLZ#><gVI?K|E_?~6y6#!Hy4tn9M(uEi#&A+HKN6PLC@4<Fvoz(L^bsu(zUGTXfh+u1;Yk$#eBkz-3Mx5J(+(*7YR~{Cmz7?)L7Z%Pjbq{Pd%sw#emNoD=>K@g|KC{EI+<fE9HktK1J64vqfVV3on4!3!wCDQP01tgneoiOy?g%O?EHhZQNpMhl=Hu@3OVF5WI;{A1t?n@NH;)1Z`rX)b4<Yo3VmAQ3{?rV&PMp|2$gXB=~^%RIoydGWo951Tp8q*5Y*b-SxT{%P!+}4R9L5^$K<kC!2;Wsk&saDJFC^ddF)qx@k5u<F*!!SrU*`$Y*E?UH}Tuh@2P`k6IM#(<m4$RXH6KY@SVPZk6YM^?d4>WfkzCTv)&Yi0LgpaP`|f>$=U&_1uX_J|8PpiK~RDXLTckoO4&%IP<nd9TzsPow5$b8fF3k5#u{LY3!Nfew&s5^ue=^LurkqzuJ<Jgx*F*8C;O~hP|coZe38|~3Vz=>n`6K3jhGi}%Yrg?UF>)Xz<q4WcG$tNTyYX&o1s(Wx7x>zh_<y`k<;YYs)$dWuOE}Y`8iMO;U?!s4_^XWzGFd7*#LV=rj{B{bJ%v{!fLC57es=VUlWxB{eRoU4eSvT!8rrdjqK*eEzG5FdhyQ4>t4JnLZEgDBA>g~a@@v?L9gTHDl*IGxkp_jQC$(_wrV;eA4;dJ_pY!5f!3r|d!hD9bk;VllobVZrkw6!X)jo1W|h60u-w&lMnJO#Gm<Z@JE)#fOh6+t%~++sl#Z#Fu>^y=YgY41G?(K^NgTOFDormMg{c}XI;m>y^Y}G({P7YS1;=I#XQ|lJ$g-mnaMB7*H=uaFul|S7C(-c%j9u;mnME-&H?7bxwFB^2eO$f6!*(eYQ>xyaJqmD%Qo3QkXJn(w!;f8N(Uo{_aQTiKk&?y-vw)!iwHgHo>Rqg_xk5iwa<A@l`8t3P#*Z^<gi#^KdSAUdf^^2$dZ4UlnDTiqyL6KIG*`_Jf2)D=#r#A9o#G=%L!n;nQDvNxZ{uX_b3q^%{)|I^XVUi6Ru`tqPWw+%dzav`P+{B)+%@sY-YWtjZW8FMz}E(mX0J}s2spE;c1C#KtZ(u{0Y1cxr1|WU=}lJ845;e=o{bLQ5UQ4Q)&p`OSCh>`egbEb;3|`anrjDm5Qw@KukGM-m_Y+d1^7oQ`jfT+-WTZ!x&1tM3nJkW;hDS+rtriI93&OOk2oKzEz0C)auFMvegg}z@3vdz43>%GYGH*J6&aO4qgjrx{O^eY@>Ux<f{iG=rPUw{iPppOp<4aCoCdkiiAklH_H!eiZjoVI-i2JwA?GyVCtE9E_XvCqQ!-i5yP0<3pf@`o;nx>))cI`H5Ih-Q$)gMpnc_Q7q>S3EY0C^72lWkXvNM;Dcu`r6&rYgs7^9530$Q`NL?}rGqBsPNn#)YmH42o5N{$>`hoKs4;*kze@(wD@6w43xFR9zcj0Kv2Yxnf_$+g&qRt&_Bz)E>c*IgB)7{{vvI7|sS<s%`|y)C1k`3n`~%3U(KL#A^IDw;XP$NQe_40$)*0rpJCfn-zh;*}?|QO8&7+HR@C;jb70Qy*BC<vrUbg<Jn3F^(AqK4+*rUu5e?)Is;xi#PDQ6id#xm<EV)T6mM4m-)oyiW>jD1kB5NAWSW^OyQAQxNf37Ke%71$Qx?GfLQQRBTzUz)sqBFnpVwFx!KmidNX<^1cxDe#M^g|G!mlJuQo5{6a{#N658jT%OD5PF*w@6tI4zQU3*A9774^WdTa+dDTbUoV!@?u3$iS7a)%=Y(`LrU_elBh-eh*nI|k)}(vBPne68b7509eB(_l-XkD@|6-|rp*Xmkinc?<_DRtO55nI5(UC;!|$i!H66dDC{gSx4BXq*I+L`XkK7?hFu6?n&k9zUfVO<||9!3vz(E<fk~+cG7SZ*HHO*E>c0qaVo$?JRi1jB2E4EOa$hrWmk7!N0x(9HPfvwKsOsllp{@Q@FU!(K$j~LobX(P_`L&qUcf6l`pZ{p3Mjne_67MTs_-)nX1j4MtZe%hd=>E$hq5%Z`?tNASV0N<%{E|0f`YdOx**~Wm&X}$zFC-R=bM?<eeoJ%2$bJcz`ouDjvBr{2*+Cn<^P!_xffdRt*_^+NLMtz_%AqW>Z=FEY>j)K_6S8FiItCi_S%jT=!p8{I`3Sa4vw1pY+kX@8QqQWv;>7GAq(b74_d6;gMo@9ZFnE0{7ZO<3g{heYOMhv+qy6Ua8J{Lv-=HCWgIsr;K7PvYKWQZjNlgYk=v!Tludf8VMc9h{sJh#zO|e(KoNrzrqharZQ#ty-tV9>(6hZh&mx@Nm@)KpBfp+iaV67`rRDf2MR8Pt)#$gIp!5S37^Oi5mg(0%Did~^gHb@XvY2!_sXJx~uz&N4rAs45=gVm5Qs5f#`~PaQuEmmz7yZ2m!V17v<D=Hmc#hO8SeS%;rx&;JP9INa!XjmrJ&;PBqYqUZY`34znrxR2l57;6_cXu3X}0d8cKl{L+{85()SZxo^2B=bTLJO%-AyX6Pw<XixDq62bWSVhv5U+Mu5~4K2NPpqyHdk)*A7EtXF%7}PVgt@rTC~pU%><UyAcBkGdv+%`$I&*B6>O@uBCd3=E<Bm@5>?QxHkg{%}*zB_;o0H><=9jh<+WwmBEJ51lMr3_F=xpTHiY|+bN)3z}4k&X#=fH9C0)MOKf}<>~eH}`|6Xt6fp>dx5%`jRy7J$lfP)HrpJYLcIsBYq<rgA!I>5CXsSHHodDrBJOB8OyDY(>!3vxo=N~nq`89E>hJ?Wo0+;9kU3O$@=7j2Sc%Bk$kckIA^{b<%GCbqO_&mb-=3sUrFwEFA5&;%$`Zc*iyEMA6F5Y7lwkLkB3K@j46D@bL&qELINtxez9ZoI)ZCxjb-d{2KdzmsV@L`*N3jtgO(02IPDA?PJ((&REeQb|&@YA}9TP;!FVHVV`2V~><JfQ(3aZ0~k02>ajc4Cw%8LFv)UnH#n><HE1$YX_i6kRBHY}KK=D*Acc(r+IN04Dzf5}Ox5!3^iU#w7{+kX^TXB|?9(CJA&p!qpeBTqjV{XP)xSWBQwYqyoV}f3PHfAqkb^A>G}h2tKbuw$?RoPW;(xOwtVuS7*ST0V`*?<euU`%xYyDiyDIGY0_}zJ#ds^k2)00Un6t|4wOy83|upyd&WL0{`=$+$0374;V!c~?ja{7faK4^Ji>qmyQlomKLBp{S0M5$F(H5JIO|xq-eO)#uHmk7t}tIdcb1jU-^es;?Uc_P`*4|7WQMo{e=!3L%&K;5p}*|b!w9-m*kW`JbT(CPa8<(cF)PF3=LIf&8su6rjSESiA#n>4Bgc75CP(PnfNBuJV(<**@BJPPl{p<0SqCEEDxbaZV-49-pb6jy$N)HB@*PHxxY8mZgWkLoyIK+5)#Fs4Y+ss$=yvM9TF1E$D-P6*@`Mhge4)rgx-+%*gkAooS(Xz+FpiDq(jZU*cvfFDtl7$vY04L>2_@RZgwH&53sOz!6Dw%0QPmfTUw8|5jn;(ju~NL@zvHR{qP%8&201iXfiAJ3rwcD#Mu=DU5ue?tv;@`u4yyfQ%dyPxDm2TXt%){kO_U%P#udre`4fAxKUY*$J=?Oz2;=UCdRpeqt~xpOEX)>Eu0*Rrvg~CGz{A%FZTpF6YIMTsxSZ|bv~LVTqZ7U^YzC;Pva#r3GBl!y$oOL)d6OPKN0PPExuirmDD)twF!E4Rf?3kI2{HBzP3SS~b_jzaLETC9*$j~XfaJQ@s_68qF^3MUA?XNip7#?HfU#j0&tGEAp-BMefRKEnX?yTI662q~HU|CjkkxY%A}L=Tw&qx=Ihor1St93DsvK+a&1k2!AHyeRGebSJiV2wK<!SKVy2)$PS9aQf;|W90eBQc1UCsQgJp*igq5;S5F1-lQAuBl*B55LnK}NecaXEGll++ryJpC8H-EbR+{C@|7$|7=c6HP2p*dbf1BpAFG&8Ty(iE}Q<Uek6$f^Pmzl>uH)wa6AJ5=sI3VcY{3%f<^esZtkL{szy|LS{=#XfmikG76%EMXgXLL&2jAra}eWTP{u%uT1toRi_(cR5r*c8Fm+WhL-e}+SBK7CLso*Vdptue8{AZpOi~-jOOIrLwJD5Mbk7bHQo2W{NPxr{_O{GMIllcmE;TZpr&6FR%`A`@ReKlv$Eb|YXs%0X7(l|B;*6in+;i(-dEmh+N17cMYB0T#o;%>1B^#ZD@a2!{||Jjk_?1~pkEs5ZILGvgwUW6RYE;mX!M~BX{8X1s-k%GyB``n)03e!AexO9!A2-WRgO#^p@XDubJa`J{yb^P#;ddXnPV}UQ^{fJRTJSz)KSe*p~i;;F3?S<xWn3pN!w7bW|X!Se`Hi9mI0}6Pn$4txgx+HdhPba(nM$tjDbaT+Z$ul5i9chN^}nNyM>_xz&Pr%#?tCs2#ew{8So0M7pbKP`H6+7FrDQAt4jD_u-E)Sz7RKv(4}U9meAh6kqmk|#YVc1CmR7^e6l&%!ymS7tKajWx;${fQx24+$<k&mwF{{dD|!78vvw`dY1a(a#DV7dZmG_lBl?jlf-X9h7#lD}m0tMry#4e5G4E(W->b&gQxV4c^pt}8jM2XS%U*53MjoW(FFUwNb535i7q%-jFRScE^NTF5GAF%<Wuy)uF!ImVeZ2^|y-I6LuK=wxTlw;Jl*6q-tRs0AVozOm(e_~73%QvPczOscgc>tI*|n*W0jZXl3Z<I?fhb=~`A>w$?WJ6c8*rKzc-GGh3J2hstL&O4o`Vk?Y?3Gh#Z|A`^|#FXpJ7-{%2EK?SDTV+b{-?sIX?t*^H1%3YUTNoDjhF>9(vYux}64Mnc6fr2@@yJM`P}7C0kXxw3fAPfTDW{$V?^1FDR?Pth_FXzTbwVEfZkmrv+q8e-6l~piYTrG@n#&nx@?%ShU0dL`mLby839vB442(I~YDyhQXLF$`H82%2Dk%@BNg75Rh*J`u8qyfC!qHF{p{*JP{MKo(zKKf+8^@$j&mk(TH@KV@x2xr%mFXpM6~_8j!Ogd1Gkl^I@|o&qO{@$O|&?Ar767o_kHGoS)8dJ8RRIdcA^Y?I0tpM{+%uBH$I1j$@oDcsfq5M>gXu38K#0p@ht2-s=c~9!9S!L#+F{`ENjy1|pW%<D-9*-4=U9lqk6qfqsXcGm(Xz?8Xdjn$@lG$R~M{Oq0~Q2Bzt?sdg?1j1&wam_^i~AhESPL+RIiQvR?~$$2xWphj}}*!VA%H5n^2Y)XQ25I!e^6eN=ix>lB0M7wl~$jaYqwdfi*Ir9q_&(-mVm#8U%TD=<X@RRu@U%fm_$sBb>ClEe2g60iLK+qKd1o#-i)=lJv1Oz0g7r`U6h{;^`^}P)X*ZzJ|iOft8*3GW4K0@srC)`vP7sFzOE#?Y>?A*h23$>mi3FYN0R|y}<=5ahn+{EHe;}3|qY<%1zr=3!r!ioz(scQT>IX~Rm1~F~;ms9LsI!&>vPJSLe^@Kt6Tlt88TdaWMPGLt6H)olpUh1DPCCg?#THLmj@-MIn;o6}Dmu%QS17|;L?H>(0f<=h!U3Kx%Gw*DUC;iKXWP^XlBM6|_*YI)pu&gtVt|GN2c1}`(SE(KN%DoVuQvyNsnhbE{1&9#OD>h{wsCy5sz(dZq-bp!Y{XZ?(K2!Fni|Cg^*c9-Lz~*sLE<Y+*-H**$TRMMM`L-Pmi$?$YW`F0(Pv`2t8G`A*An@bjMV(bDs$28sFQ|wfK{T~Sc8&(I7-G+)e1CXevR)<m?7phII7{zt`(`uXNquYxrS!Yd0QRuHDnVw{Pm_-~RYaP}4kkRjHGNK#?S_y(<(Qjf3OqMNTpTd!{A#-?<hOc7yDr=jcfI^~t}d!eN;y+XvoAeU(6Y@J1QitW%h8bJ04k|VDy<e{vPZY_ihg7tC4TVjAtcx5^4e&CwD8!bu}a4zv9pbR){rs|Jo><Ic_h-F3DStjq6sn$DusUAuK?UjqL5c3baP=w?FqFFaUoNz9WqfS{is<OL;KcJ4Fz@)BnWO;O>$N=($Q>|naNpf%{Dz-%AQuVn%{IqWwJz*M7bdEk_i(nCa!vb8Dx1+%dAxcL`-=M_z3Nr5Xj2M<ID_{DbokLnK3KS@J38Gb){o_gW6klXeyeBB^P8FN)A;{g5oiK3J6e)Ao<F9P}=`#Hw+lQpNVK{s1gd1ZJ)a@97sOFA)3L1EzP(O478Vgd+U#LSzW?X`O{I{L=sna$0|#pFvOIJ6tWOqGNLR1i?+~1z|c)^M}yv9j5TW;8X)_D@M{({MhD=dLP9kQ*Dh|pQe0go?%yo7Hb1Jc_JBrj=1P%mvJQJ7q=ZJ?GDQg3J>oG~JdNF)@SOW_{e2x`gnE&#@E8&Zqm%8h-b_;{?{~&rxME-xdqukr;+IjZL1QlOEA&*)hE+IQY!HDrg_tARpyuaeXuw#@IO%Cv2cL$U`e~S)BQ+FGW=ysG6Xf2>D3N<-p}ssCU>cVJ*7O_6sdB<)&2Ex-Oyw_{Ku@;6?~6c(c6Nq_9Ej|?a#;fSlcjqt>cCw^!GFwaD;~*<Ok0tdo~oaeh>~uf8LEp`Mo7;mH$E8nX*QpJ^pndhao9%j&@h>cNJ70wY8%R|U7s~&tWg)(PC_p(N!LO63|n2WI`1$vHOr?)Gxh;EZW}V}=z_C-)*veEZ1GYkoA^h&4$Z>rz{D$({U{Og$v&qEKBlBetn~fX?IB{yM`cWCXVt{&g-Fi%`}?6*do7+#uc<JJ0UJ3e5d#zsS&Mk*u#DUHid0Pm5|bU}MLl+&f+aH`qlJ@=+(K|B{2Bgm7Ay^*cui9*HV9ZGKu?1p*cn+j3#9{&H~ZY(NX?IM2cwsA?p>OPm+=$XTLw_sxS~UE<n6I3r$MS%zNg&#Mz?Ayt<`4FB6}@suB{*<Y(_YiZXVh>G-i(3AVOvogU{>5n<`A^VvG(PSP6k*oo_~69_iK@^Emj4;o=>Zl=KPkSJRNRIQa9<4&d)0s)YX3LdWdXz4@Nc$s@5tM^w<X29VNbSw>CI4c6rWSo+jya4RP{=Y{e9;?i78&`!L3z!VWON^&_21XO(piz48iC~VGE$;-;d<Q+!PbmNC~3Jo;ZMDfz8B6Oj86@A5TTQnVH-+g13K9OkcvaIAnkv<4(T5}3HbM?I?qDIBZ=KB2?$r*a-R!-$))5Hy*jB@5T1eHW)i@7;BLonr1Gei&@%8MoSN*siQdO($YgRUg&r0|!gMmmTOa~ddI1`90t#kC?v`0GImp;_c}N)PT|bwxO!2efU#D$!_usRey;Z->~ZUmGtlJ3I&rz#;y2lbon>3>WNt+2tfx&E%=zPC{tg24?3r4S19Ed3Gd~O#-uvUzuBpC!zqkggCX~j`)997NLOLy(W}Oi~;5p56Xlh9W8LGk8=w^{zOZ2<ysMdqT@))&q8IiFu>;LMfSag&aC}ws1i)ehF;Smj+gkK;=IO@5)al`$X_76C74tEFL~5|(i91+cBr=)XmH6Jq)VrQ&9GM$YM;*5burWZM!f_FUk<gBfWTcn`9Iqj4RDr^6&pVcP|?L#^R3(I{txjW-mD5}Z?^)h;4-JiY1my80KE|s1k)TYvE0IeJnmnlZADob;7X4LDuiVB10_$u^=M;re<ma*7$u(Dq$&Znv`8^0DG{($JJO|l^j0qD#F}O!*H0#Ah#DFMAQtSfPg~H5zF501WXEb?$2z712g`4x#eQxl(0@OWuKHmLS0b06lZ*K!J|zWOy30B3ZZT6@HLL_^z7+*(!6>Oc=tSx=-N(2mK?ST@ugG0$`$rk4#FyiFZN#auoz$q%4bFIyfX@2DWknkSIq`T_Uo^u|zh*>5H+WTbusb0mcsdGHMrgFE%8i+bJHl0_k%qz(|M3GN;<Ua~)1jxg+3`>5O1nWrx~xM;x_n3os;)cq2xx)c9gv2dAc14@AvGRa7z<b|bR0vX2Y1&G2~Db|gqW%fpOs%*eiEForq~Mr=U6cq$?l$4N@XNgy;Q=L*bk*p4l>LXfq+`kfJ}dfZr{gNUK*fco0xi`-4yd2C|!wc#5SB`nvTY$AzN7_J~qG+xVE80GXN`xrP=>b`gXlWP?w!*;1^=38@muWM{y)i=J~hHw@SsI_2R2Z@=sI2X+_fz8I#KcX4CF}aB8dPp$GON=T5+OHihC%Ib1Rpmuz37>X0(GUr{Tqc%T)|==hn}Wx^XlJN@Mvh{d#bf3Cskv;Lw1otHRPiuaDp0S1AVsGK5S*b=5OEd=70A&~nuScrON4-x_m$__eH{&ZNQ6?ot%%;r%-KOideuZT^%ry|ErISGL5wR972O5MhWyazs-M%OlhaFsqwV8ZBU`flaN!;>He^wA6d+`Q~Uwp$YX^e5uwG7$nZ8CQzgJzaRt|9^5Z*_3HH<`X~iApI|777%LHp^B>|n7l+H;XH_6pAz1)9|T|B{Gz`UnavXmfEp^v^d@nUbtag#1X3jU2{IHezs-x~kJK2lP0Vjd1{)}M`f|X26)9;cj+hToH6X_!G6pi}3I}wdEH*$?l0&q9O`2(k8~m1^Q%6a85{Q#Spll(Tq>0=v08h2cLsc%<VPqCGtxAj!`j3!@7dxZ??;`Dkjd_6#P@Sdw(%BV&;oFg@RDb^0M{)9`p*Qo!`Arv&9l=HWvR<DsimMy8<ZZVXY-l!y9@HQGwV}R*P$?V*Dku}Lx)#uDB2NjHLH=n-yl~Ws{?~}^pO@jxBRbr$ZF=bfS<>OEtC@lQB5DW8ezs<*iHVwaTM)wQuAN2EXoi&Ar>rar<CP0FF!1lpNb3N55TUX$=5S5Y2NP}u{~bck&RGv;IBSLx!`nTGg)_E55b%L)v2~YxT(BHFs%pf3wOss-B$rNkh;JW(xFet8>EvW;dEv)8!=fXTWM*sCfi0RKRbcM;8|PiUC%YGRC6`u40BUrJAT2Sz@N4fIpjtEgKCnDrXK)@x4d;;v#pxI{ORP+4Y>GS#;{q^0g3KHX_dwkTd5fDBoz$NaQScR-QP);E;AB%6LQ(yOjR?85HSn^v%r0Imaq7l11zBZztk^NP$sok#NOGMc5VH!(JM40iz#Ol{O6{9A-~d)glG8CJlnTFk#u{@w89o$CA#n-kfzUCL1KVF95dtj0vLXH@Yk(p(T2ErYH1%~YsB8o5!r~02SC!9(YQjb%A9i~epZO~S#-xz&?roHu757`JXYfX%DX!2Av{brSmwsbpvhT<I)e14WaCGnX+?+93+Mb_;MX5+1a0rw`W4o#{G%N~F6C4sTSf+zUY~9R=0B!?ivgO%D7Nh43NKhB?RUJWZsfDtIL|#-zqG4Rpw<D03eN>8V2W>n9f)TBQyYDJgag5$CIi!iH65w1_>QM@Pz#;(@=;G84L@}N!7RDeB4A<AH_kvak%lu7xVeq!HPvWU{?PXZ^i@Xq?Wo%miTvqx4W-`O(As9M<PGx~~<i^aC8MSH#pWCU+U@Vjx!_0$eV$--57Oep+W(2xw$v!zSOPn^qzzPe66bjg>g#IJ?H@DD-zhK`Yrv0+{uIu{hS_S;}8NnTq-Mv$$^p><qLJ@`;DG*!&-vhY=^#c<7)C*@6xFamU3eYY9<HZpNa?mUw|3~9dCjmH8r`oU^<-FfZ_f1Wc=<q-=6^f^gjT&*%`7Di|?Oc_BV&7uQoUR$KQ6-!5n{z=LDU{B8s6ER0Jg7R~6(S@;8K$JaBkz-D_ILgy2@e<&ED`KD&OQ|N?oc2$m51FxK;R0&b-Lcmg-t*d&%#Jc0b!9!!A@jBDn}Udz?3=|%K*zyyWn@WOeXIaj#E*ct6+^`6^z*ho)`j8NUS=cP`nePqNjoCI1V`B0r8pz0B1L~2JpO}?0XK=gNU_zadAOeP!<nUP;ftBPklf=kFA~vrzZS>oPsbgAnHO2ez|Nb92HF4D`t{ZDr}3XA=9YIq^^5Bc{DOEMipM?D*dd*)o~<8ir#CDq=_Yp{lF;b5kl$GQE+frMZf{HZgy0wRGkVpUsPZztQl_sdd;wBDP`~{iM+!q@xVK3>!FTDZ>dTOPBqo)ycEUjSl;S9wXSHkv>2GBur>hzuA8Ya1?=!r8&+_r%ao&1IL!8!#S&H1R80}qs-E3_BpVdv;81XYC?+YYT8bR)9JmKq!(DM}9;#|8-bclbg@SshMCdg_jnFa=s7C?J0u2(#?4!_~Lw|RkK=EwqW+dX#+v9@AhyG9U^U2-_N%;Fx=cYf%LQfc5bPb(SfB3Q`oPhX0C!@>w4$ha)+p~N(q~Sk8_UK*(Vp<aKnOu-Qow{Bs8|Gx&5Q)s5^ksDUGtPbAFbm_a(O!@nKpOWLn`7)SzHYL;o!9m!*d_1cM;LP%iE*t48zJwbJlXQ(cMF?)AfDtMcpw-Xcmu8v4sew;;)G1ed=UbHkOlAeAP_hojBIT2O>V~E{5P@Y#DWj~OMd)s2`dOp8QnvKc!ch24ew-)?UDNP7$I#u_swpf%{vm2lBV#RKlW)$yENsLkv*`8$cd05;%m&Ytc_=50w+XveA-eXe?IIuq4O!HKcBN<OMl(|By`!a+g*DD$-n|(jFI1r{r=u-_z*UXljmBVwEYkex<i8go<|MWlgmNGID-dhX)K;1*+rO<<LN>sJ3E}i8Ih8R<V8q7_st*ABhht9)TmZi@*@J0*l!4&4LZw)&BfW^gAPInr@!T%w)v6+z0KAxg3*7thOk2ETd5U=hXnMm|06Cxw)abi-rkHQkU|Lmxi_gpUW*R;X#aYV?|(o*5fj3tbr&O%Zur;OMu*dNGyhsOsP|5dTHPFiZu$c*MN8v?X(~ulP3?L8hEI*4rU%ljYGZ9Q3}2uPUJvCo7)G}+CGw+uwhd!jGV(e5dzN%UK$-4z%19@$9h?Uz^{$cWc1TF56X(Fd@FLyt4NfHz^6|-kPqF|P7$DB!(>GhbdvLnw+UbV}KGY=1SSWA)-t0(Sd-@LgoUJ32u0>ep3!oDg5<GU(DWlVm({(}>-~rXBh7*vZJAaPT=lgH=$N!OXteB4u!gdtkSjPw51uy`^f}_C!k_u?QjNOvDoY3)ezR!*fK1d~e4J8Z_2j5%A#!otYp!PYVY}>F+x6trrKgRGu7{5J>LMnHcO7L!E{1_>G$b-Ot5>8$Te-GU^^STM)b4X$QOnSB~EF7gAE!O?(N2b<=51D#g3Yqeo><=5BlW@l9{tllnp71poDP-sb#{~|4Jh|do3#n^TbW#OVkMfaJFoo?WDn2)5!P8`5Sos+b6y4+B<Ed=u=$tM{q~xJji5MF~B9mWS%j3HLu1{l_V;)FjO>foLF{?4uR2{>Oaorxh=U9wW6w4W-)8~E7B&=wYQJVA7e@5kmw0U8>X8S8Cb+O?TDT}b80`j-!^PRF8c0Yy&O8-HBXZYw~#lojtK@t+{{fy9thGyy%GM&#J?Vr%Z^PKGqMNQCjy{K#I{;hrP{BgN@X}K{jg%L^r+e^H5vLkJn(`nrECE@0SEbh8n)8^M5;UDpkh)78PY=^xYh*K(&k&iTF-E<3DEaJ)e4?=&><$QkW{QEUY+lueI;xXv;zL}9I;d>19(Kj~>3*7)e&IrUYKqL%PLK<N|k2F5yNq*Bwxk>O|AmM-rbdHA8Mf&<7JB5-bm9e|udq2q@|L3#$aLx#S;gk&J!*!Abh3ncy2ub_`KAGSJ`4P5^FH#tL$&MH&nIk6&3wGC7F6+(jnFK#)Y=PoO9z3A$?a76b!iUj$C0M_^bA&1w{pJkR&l%2m5z_QEO5-A*#5P<XDlf1m<293+E*v2JjN?e?&`D^6YoJc!r0*-2<{UEz{uY9#fn69IbCIo!ix)Ryp2&icR>M?@<wEWm&d#}Vx;bSpyKnIL>-hwH;_Fo@?e&w)>)gH%8lZjgS=uDj6*~MA0z<o=)7JB>pF)ZVEl06XnOObcP0F;i6Odg0K;3HG`Ar`l9u_j5k(tOI-}B4x>`W#h($6W4NM~s2s>G*rhb|%hJ@=zT;tQ}fgK=R~8(;`a9%$H!iHS#YCLv*|5Gd8V8Fp`k&XM9MZf8<KnQBj19Zx1Go}GL0VBJg*CXUacb0^UacSY$VjoGoGvnKPGn>(OGYLkVVozQmYgWNBEFz`kDND&%Sj`cpqZ#LW0$gVWi`{;pp9fX#-Y#L`ran3nd+l(p<jEe}mJgRnk9%PzlE$5O!8W=ozUQ4kHg`wDF7*wTU9EUfJjXqU2X;<|KyveANkRBTKTqvO0fe98k5fK~?2X@cBh$q`^Ep@$M`%@jB5&&qn9>g3yj^n)cWTVgO*d+88`Ar-gr#iJpkW2wS43QU!5K0-kp{M)?N*!HUuj+swcp#DOm?wzf&Cs7lrO9YrC5?&#>!xQNjt3W(38lc+^F<WxCq7a}g)(;1IU4z76&&izfDG#LF1w}=%wBznfDkdO)V(Iepuc@Q;1N8JCe|>_))2H7n+FJwYEz^6s91$?_#YY#J8uX=vu3@Gtm6Y#iw5GIU`vIak--}Xn@|^U_<}DOFUZZe-aZ=_2;I9y<cnHe)LM}hYv=?ue!n**O$Ar5t13wIEDb-_fe~dIMZwV+7)-I$$^e7GM8Uzb=<{STODAPN?dlrB2-@hVNUVoUJO10axOK<!0OR6u?6zwUb5diJ$`*wy6n0T1jD0SRf{DUcRaNn8pr@8=Ag5Mqpr#;4IbJcZs`a(4VeU)w06j}^0X<_p#ZIxF{g|i{%yt{=-z)Y`!~UNd@fQ~tzrkPe*X5Yoh@Q2)?DCj^Ah^cIdcbSaC{Wl<<xI68EEhZRg&t@hiu57$9zKq&Y;`bdrFLZ#j0y#XV+scajKRueo{95?f{Tf#3Z{X!YBV+)%oLEeez@q+#KBv)y5HIvi)ND?t62}L846ZwtrZF~8cgkiv7IUngA6-%rHh;AUdhnrNqJDf8b$#`aX^}fY9DG8i&0%!!J*cvQn@r&YjxVx*)hLMZic|`=(Ue>CZSdZ2g@d4JUk=|V_4!~jD<NiygN}#P0#XP&mD~e<y;>(&)K(jmK_I$x-J;T@NAF-5p{%N6LmQp%y=A&#$m2rIdE@Ht+lEu?uTo*HI{WPxu`~{W~C*|(+-^b0aq;r2;gE%7=ehzg#j1moJyN21C_S_g0u%N*?g)M*9sw&En*4|%oLDJg;_F~^Ho$}FcSuYy_ad6?!9;Z7iDY7&P==aEyw#pzc;&`Ll#~`+AD6o{2z1(!#jNVq@+--G7Rx{2<?_oc7yv<=aip2#;05Az4lbLQvrQ9ww}n7J;n|jjPWC#&70EaFx~OHnPc)kaR}Sr-`F%kyRG<MY|;6<H)YHq?CXDjaK8881U{ED9Kr@8Y*M;5<AcRHkMsZ!BrE`7_@<kGsQ4<yLuZXpYXA=f5(6L&vH6Rw12Eu#38BIp78Qf>?d(qC136n5w(9@_-ZW4p9^T_0aWD9B_!<FfZR<rNquOwAQA+(_!C=RggAE8ES7EaSW~U8^4aXzdfMDj;(Ae0hs<lkR0IsTm*;otPZH*Gn=lXdjM`y>iM)0RzoZp8njHJkM{H0bQ`0=hZ6=qdcg;}e4(I<7v>!&*ASEyMtey7$|HM2pmHT0UV`*esk<RsgLTwMfF#>=u}gO6JawqWew_hx_ULLTRgk?~r{L6J$X7l}y~1=CDNsaKxIxyD{>sd7AVs0`5`O|U%<r9R3kIMv}Cjs>13*f`E(MMcGw;aoZ!2(?x?N8LZ;jMyUQrpZappip2xrq@x1v)y{7w9?}^E+NFT_Nlxw&E2N$#?w0HPfYoIt*O_WiX#!~v89+Hj5Y*>16{LbPWSzI&moU7-gsM_qimi-6c7;ArA-e-1f)?pB9?|Dpt|16A9B8)jxd-E1!AEEMaiLYAYd5|bHLcy1l~A!a90Q?zJrY~1XKt0!rc=%oHyoNtz6aYT8p)qx;EHGj20Fa6SA=Ig@Krp5T-6(fZ)13F~J%H!nSL+aQT}hwAm@!Llut2L~I@j7A}^Iqoc44>u${!n2h?k`I?3X!utuO=WK1mtOM3qj<7-0syZ56HQ3pzf_SRtGMO$I>`=$`vzf0}c6!normmNQ<6c4nca<LKsU3aq1zY%y@j}pm!!CA&v(Ap)@8`^Zt|ONmHyydo^+z;5QFm)mogVG!lKX2+a@c(5y(Xje=pt{%>^_^XUI?XF1(;Au)Zu;|Xc~VziyTf}C!uxkB52tI$)2&Jdnh@K-6W?lC1Zl6vj>W8#TmhtY<D5MZo3}#<^x*B)k9o(s0fa;^kD|Q+5Y`lbkXR%2H%sY_hN2tsR_OIaX$8!(ZU%mlh2+NO+c}o4YuotJyb{nipLsZiVz_Rr8=?o<1Ot!bv{q46lJehl+pL|enpqv2-l@T@O!k5$}!>W^Vr9NRUC>x?_sy8c6}{5DvnAwY+U%M6~2sVTHez1xXW@FDMH1O@e~zzMDa)-P#z;LoM|HyK)$e91XbrLt>j>@Ub_&gaBg;#+1I4yD7{9trKt5ltD+`jMpYClL+!3-#a|hQC=|w->X0dt+hjBfW@5%vii5#mFpR4zHfT4L#!)>?EQwX=qF#Fihu0j!^@hP*<uqF#wwG3G6#;217KDbgybHlB4-_LJAXh8K!;8VXIv5NF<7hB@N0SD%L2R*6P;yji1b@+m<O{nnJxtDK)|FWg7Z=|czNL*b3!{u4*uM6Nz2<vxvD>J`cR4=WfS?1TFaRJPl8NNua5x-|6Fm|?ltIYU%Fjfo!D=`x#dM5is4>U@BLX5Y002M$+F~QVStnpgRdzyqa9;76+q?2pbvy=!=m(36vs=Of3P{mY!?dLdABY<oQR^BJ;i^ZNWI%-FL%+sgJ|MzrdPX5|V9Mc)yV$K^QT~gFn~cxxh5{9<Cb)1Ca#vi>lrw8wdObvYTs~RKQa=to@5Q9yCQ!96@_k4vIL8&EVDg~8GFR!vi?`6mn4DMV4JTDLfog$3vt^jUTy3T2XWo9y;OJ6Re_C*JlQ|RUDv3NxR^e5;NFn~68AhCvj1lA7sjQtTYe{>%Cy*1omz>^2NYFS``e69hPBh!J1@kwE#M7t64|xzOsxSQaZF^@P0=DaJfoDuB@v|Y}=_=r`n4U{OVF3=W&kYLi8N&qWi0FsB#kvFVLV0jx4~%T74!%5FjDpBgQL4}G9(<a_z+?hQD7Zq4*5ovlk?5-{%zk@d5v!tXe5S;Hcx~-RYxYt{KAVf0R7|KM$~#a<m-ilM<Oob!AdlU!x(zrbeZ*NnYNHb;oogbY%AfOoPJua6U}7XE;@bW^N;AH7l4#=upq|V(Pfrfnir9q)fx&|s3OLma?=YSLYjFFI-wU(#vbCflb$AQ+CORTZEmRy~LNNzR^XR&+8V#mk`c^04yVPm`P6lhy{Ef<<BtES>&BFAVc4`#NrjLn&@Ao9Dskr;3xl!~l3THxhjZT^ig%}e_Jm^QV#)_y=n=S8UBeHkTp=hcp9Ibbt#m%(%7r;Kz6?H_ul!vY*gM5ewW6BvILCuIvVCdQv;=;B1cagE9(6x=$#0%m7(#+0UlT<(VJgNl*<wMWf_%AQbBq0YL7Don%BN!ulQbE1nSeiIZ?M_bXZwK=x8QKtTjrpn2gWtjeP&5xXX^OU?#-5B)J`xOw(Eyj;Q`+i%2MmZB^TBK(5yW~P6^-VM+ol>%OXx0+Q4AX7bg))7Q-_eVL&D@&!lYTLJa#b(o@KzYjD^Tn!0>8PuC8)v#FgzTKcPRpWSRvx2FEkS<nm?G-jim!JsxA0rdGp}q0V_dhl`akVoa(=G4fxgI_E||_)%i6yiu#|7bne(9;^wM-$wo@U@#E@W{Ikz2#rKj)psW-MK96C2@hAP?yTRkakkOkP^#{BWt^{lqF5(;S}eHD?!g_Bj{~Z$qZw}GKnZpjyr$wvCVt|M8ML+wMQ@hn&pUDUFeqqO#Z~ELR58;N?34D6uu-}EwXnwX!0OFTP+5=Q(;OA0Xi=YZWNv3|{?@$dcen=14;$wqtL?a9IrrvB!>r~;k^51xjh)7V)2Vb^Sj6*Q*s^UN=`**{NXUN93_wZgQcdt?ieUmyTNurt?Ta`lj0W=6(_GE@Z|VtIX%1#x+ew>9m7yw%^gqgn8aBvHpg;*1o=n>YE-05u9|u!`DG+2GYcBWc;dU$s8;Rn)IIaw`L5)5_(!&-6!jM2btGb^38~>}I7u&m16b3C3nPc#p7j~9o+SIi2e`Gd9(w!20cF;JjoT<}t!se{1k_g%3`2_dNBlL;5AW?)XQDF;L1`s`+>|tc?9{~P~=9ZG_pppp@!60T8IA|TQJ#<`=*AQ3Yw0rQ~2cP|PJ+^^x@JaWAwi2^fv`QSe3$0dYYi5hB)N^S`TXfw$_Js1+OII5)3Qy|UJEdXgdP%f6?@F_Q2idOQw=mX=Z(~9X8i1)j_5~N}V+kLmg1(&VgtwdYO0&tVn(Qk)d3QOV2X~mh-iO}A?6lXhu=>EXbAXd+=qP>1N4O5HOKi5}1Fp7Tf(519OkeJo^HB$AQj&NzcWuA9Wzq!Su(fXY>vn_%1W2$=`mu=O6ZXIX2#F6wp!{7sMhohW1ljgClLm&5un1DdVVc`S$2d2LhC=z{sJuf&&ME~x9B&8b1cX}eH^9C@6f;pB8689roCrc&^i2R3d>}5UgNP7-k<#6EKybVAL$8@=Hj~o;mS;?02yp0h%hK_0>RffhY2=-QISWvRH0e09qABgM&Y%J2X$D&()@!Zwy$u`IBBD>ao5@<?F$Z)<OhbJr;UJpk{z*k7Hz3}<mStM{5B23~fx4)Gw*TUEyQr2cI_Rz_V1(Gno*)3VGk<xjA+y5?ABRjH1$a#n{*eAV#E$l@()V|-A*F3KvdNWJqu8B6po_k~Q(7WU>VHteGKt3CH1LvvU-j?|VT)mRL@Mp+6G`83h_-cg@dg@4;7e|z4JNaiEpI}0QY8jy*>)|GBA;QB;)#V9IQ+bFql{NOY3_=r42c>RT!B3>!yLLXsvCvB#o+y$c-kr3el2Fai4DjkPkH*RNX_%QOtcaeyQ(O<N~%>9w>IPTbZKElz!5)KlEX~B3NWkrFba7#UZv%F<v4d+^Fr+f02zp!nINgLTTjMc<-{w*q84-^9ME^fZny%Z&(x1%iw>z{TykksBX05$1q2K@4YP4U_TnmtdXh?-uEP6rcl}KPDP6sf9gFFA8KkL$bo<4fJu&zz`7O{qMi}RD;oqdxba@HVXYej)KNgRsC+_yj-9ozd4K918Ao=>SS!Ym-xswrbyLR;gm~3eiNFRhaLMv_}<)s<osJy@-Se0LjAn-AM(q}wtlMjJ5zpfzD4N0?NhE~8TVk{o9ic<)4yt(aZ)8N|0cj0|w{rWl3(tPjHr;vK&4ajNp9*{X+B<3s7-!UNBKkO}ugY>qNoj-z~m7kWcV>(rhGL-=7zqUD~3GKUa*B7Uo1gGt%m3;#xIlpNM|7(FS5bcL>u04yRraw#08+XhOb$I{RMd6u4(v2&HiI!nwCxg`qS7SVO@4RQnWvEt9FWhAX5#}B5w`jz+<1?~+a&$R|_;r7e9n)+znp+m7|1zy(sq@p=Lt~h1jnHNpZBCKT`|5itvRag~ESVJAXnM)$@d?aH(DVu(w^X_$$*jJqg=~tr%3Vn9Z1%lr$}0cvN=Af*pU9(WW&0TF@~s?6t4|%Bl-I=n#ZaBK0+w3k7t#mhx3F7J$GL95#T*&pw-Of^D9FIsEUDlQ+XfmEHuSrpGnTAP@_Zaf&^ERUsb~kH7!fGiH#lyw1AC#ZfLNlFOd@?vFj-4mpbP-FdEt=iN)RkGBO-ZOiKe|+%tS|)@H|F+;ZOyL<z)|7+1RZq!Y7LY$@(bi_mX6sMuTtm_Ktz?O-3p^)lh51zN*r=kUgwuM+m=Nr~ySZv0TZcs1ot&NKuI_=}ep#DD_jPUM`ytpNr#AeMQrF@9sy|B({mRLNpdv<@sksR0m4TNRt3iRofm#pPuszE}C?>1CFN95dx&__cf}GPtaNimA*cX1+q$y*dT0Pl@lF>yQo0vkd>!+6$?-{rrA87fpmSj3gwa57R9(7JDH^l?P-BLuf+GuXtgh_&#h!&f%a-+&d8<$UeMfu2#*2|1T%-|kV7h9>jhY5NQV%6c_J7xbRogMwG4Y(sMiA0Y>E_hD;2AZNE3@p@7w1K=gUVT)5|S<ra)7IKA1^VR=qBnLUoSZ5+bVG)Oexgp+$5*f)2iU#<YRPyp2yE#2RvH`GM~i)4BT;FC;)1UM9GXN39mjmer&vm{GF?u687sAJxkN`heYjA8;HSK`qqL+K_%PPg_5@dJ@sGoSLl1CF)rex^xu%8Lb1n%7L9TY5;}9;i(8$444BP*~>e~R^+&Up6!92M7*Huk)Y00#BuK#0#Q@+=ke@lsKUgu;jbc6?Wn14(<64ob^T$$iy>r`iyr_`MW$<CID4&YEr#%Pd-(E5?Q-213B&7G8bsnB<IUU(rQReAS*7dA;U<WAdZMX>x_UWQ0(8d?>}aQzl*%DU9Ju6CAqofXc|<2|1HytNRo0XARas*o6P>BIUt56I#!252i^+GveMjx}K8?{!)?Y|JK(NfLh!}Wi)NAtkh;BQ-#I32`ciK|^RrW61N0BhCr_1!H*Lv#W(@P@uKzZd5P%Rwb&nrcT2yfCrS9~f*90X+-$$jNF)Q?>V;hJ&;jD%DQKXcu~0?sPpHVHgmGe`9lhr`<ug{9*~9<}FIB`3|4>h=@b6+#h$@gvQX%nbox@0CvFJBM|6&$FTgEw93>f~}~VQ(mS&-ER<il~xg!zz6FnEbe%GkaM8K^j|j=_v^PiTnXth6amAh0O-JL0uWpxPxC()+&t!HPif_8c=q^6lWLF3{5gU`Y8V-@SdE^!LnFk51p94(OvhrCvpX-p?A-J_U>=e2@ir_r<z+iWsZAKjSJArm`N4y3@{;zDhh<$WM>G%>a~Qa&DLev@QRHI97l*l%L_YzCohyZ-G+#n5(1<Q%Lj#RaJ_1OWR$;{^TK_^CshyLrT{oZd&gU$aOim~uhe=hT(ZCSv{wD>-xu4FsbcRtaREH45kK+@hThFKNEF}*2J&p6k)wR`26OiF)=}po;84ho~&z{X*o_Nsc1(6)BwGnQ1<p%tc->1f1A;Cl>RD33=b`C)gPW>&)32ioMT3iS&K|9Bsol7MTKLV8y&zk$kob`2l^(3>+!ODIUq@+$*T)ihi7WG!y^{^^QWSLo0Y5}QUTB?(v^c1<R8;zb6R2GZndJasEO^DKRP4<bB?k!a4<6<Gks)i@`{g+m$=$oc;)L+A!Z22dA?zzWqTCn?e`g8S}&od6VT&jbD*+LtKII`mC78YruTd!-?gTx$J_M=EB`d<CtD}bWd41|Cu|4*F>V1vt_x9W!izZ0yqNEDyv75QDd7;e~}L!f1VS+=*`LLKbaUbcXmrHB1a6rcC}0ll&b)VmIDTp#?z)%@)^jPCoxBHr6$CxJ18Vt@D9eiuf_baLN+JGr(g@Q_R%YA&Ss*zXOG=H9SI*(Vt`H&@2rmXxdNH#ZBg8;5Zs2Eg@JICet?A+ZHYST?I|Z;38I1zCTq60NFxdS9TsLskG%;Ni)?Lm)$qsR;CKqxL~3b>vd~=mdRGDgbYDfd|xUJN??xlU?2gNz7XioHOHa3x@2bop2Al>SS+EkKYnp$CXIwIYsR^((omjB>_a(T+in~wgH<BO#VS}%z@_8i6&UkUA=yka7>6lVYDs|Lzp{S(h}j0Vg}Q7BcAq%uw`G5ZEm-Jgw>RZINkTHYM!p#sx~1`UWO|cmdo%oZOB2*0*m_StZm|oi0pN;WI}=E$M35UKIUABJmC2Id^9qd`OU}3df*GB%>eO%loJwqMb|LIAs5Yz3Rx1LAE5W}IJ;*K+BqUb%=#m1E^;A2<`+#7DOmYj%E|C^8q(D(wy#12r@U7BZx<Y^$I3nF9MV9;Fnu(`$`jE`+29|MRs9-M6y4pE-t=fJ0lT_s{I48t_`WfR3F2+rW6QEUUk-DH*C~pTqPK<p3W$7hIOj`}1vigLJH`VF8$FEwd+CdgyYLQgV6ityRCjp#v1(PQ3BLoPozG`qOKrCd)^&yWxz@s4h4`sM3d_B&Kno}4-e>S_(pM?;(%$m2AMfynYM>OUPe*Bil>oV29000WStl*)nXkMpf9ZqU@^ipU87GF8Y={6PlPIg+Hr29bh`Bt;RFeq59i-C)OrS?2T<lP1=`0D)h#7j60YQ6vL#<TN@B=x;aa5GLM%<_Pj$lfK<xB;#*#hbtJ%~f*m_I!Ln>)SA;7cY=Ub#}O4d`Zzit>mg@rDf{Xx@Yx0LdK`9+#jy5kpY{AYwa41fggw#XeL;rw{$FUK<x(lasJLIyGDj;o`LfRDMvlC&4#H;D52M+*TBOir_GuaDh{ks_(cmS6)9jWbwKIK}Vk})|3$IgrQmO-q<uy1z`Le%}rJCG&i>XH#vhTN+$$5f4%EjhVq_HE}Xs#Fu`wA?h$N<Mmthay#8;msOw~+9IDBKH<x4ux81kXarpwBh*Wjz@>^kORApwMoK809;C&FGb+n911NJBDC&25^f0P(2?x-PQPgF0^%GTbA(<Jkn9t}hjrQo6hSs~_F7_#5(lD?Hjix8u%#(~G-$q?51;W>6ZfpA<a>x8;yP^T3n_JxikX#*4)j3#h1XtNVXMA#`&>k8C1!EwqB`pd}Ef7cq-w1P7B_w{^-<r&Z`PmmXNYk^)?F|apa+k(_ku98{lS9x0GnkPF+Rakbucx$w(rqsKwTAV9tz6*!beNsC%7Vuxb2L-Pj@<bpo4D-Zx9McfrZb~wTO~d}ioX)v5c+uZ^b%OELVTZwjglgLEamdb_NkdsGTJHX3oQTVm_<V~vC8=eW_1RJ)3UZ(?5*Fcb(pA8I9D0kKSj%aqBt3801CM2h0_xTHdYL6*I+QGgj05+VgEqpAT2nwJM`7vDnJ!^Npz<j7iy#e<-tX~}VRAhbKE_VCYuzt-!IowwF}NU(lN_Qn|3k?}3I;y__lzw<pvCJ3vsLmghnop|%LmIa>z$)QjqJ)k1I9!y-yUcgwK&M=<)2!dPK61l?6+V_<>wi%A&YOETv8yc*f}yWoEf#ZqKmuD1_y^oGhmyLBMnrkfWR*5;ht%KwbM<T6?jQGpPV6(;=Un{zz|xiugIpp1QgSG^YDOuyYbv(N)hE*O!tg{=m9*Yo@v5Kj#lndCjdB#>590f!i{;Wy%Ne)WmH4j(}ML_+ye!#RyRrrm)#Wsk;5En^xtRw9@Ew->Po>Vz{l^+6G{T#&nzHvU^l`wN5W{Tq^>m-0xxyu@N{0Z27p?%qE3`~pJFKh6>X+rX)#%gcJ&fB*1NCD*Rm>}oSY)lh1U3Hg6)jp^a4>Td7tc5L9nTEplq3RRmw3L6bp%+AN;bO<|Ri9Kn@30Xpa+0J-pnnVR=~}!d$OcdxWc?&*Az?LBvew7N<@6YYV2lJ+*dvOfj{N^HltQFLoakbQ`)IU$NL2Vxxukkf_EoZukP$behJUfd=SsA{M7@j6gJvyD!b4)<w4-$+x;p_*g4D6^RqlkKlxT9c#KD16fd?W`)6+gw9mZY_mx}t)rS0cuk5X3f%<**{i2Am3Ky|m`l{29gz%VVtN=Nlb*(1p+GOoSFV2cJ*j=Rq+!<C`b4Birgg@6quSG4AV7XyqO6vX7;RAE=+|8srS3{~zQx995AOBOcYfK#%?*>aCQan_VINX~IjnD}3$DULi4rDu(oT3yNuw+r-d$EA=16af!@@6ZUPDV2rYIX2Fe_J1!rC^uHWEw3kSGajR_0!XHZUoX6Sl1gdHP~7ZtbAA1SF1X7*6QikNwJuC=9JvB8Nw4r9@7?M?@>(h3y=Zhnnn}EOuHYNdgWx@3sM4LDc~q4pzslj`wiu<~h+24OJGCVp|!O?nDhp@G-<=;EHY$<gmP{-69V-8PU$OIkk4e8xAp%lo_-3jf6SBrK>xD4RO3SY!!tBip$zLF{vKF^Uv|=jWWAC;J2up<YcZ#bXhH}<lLl73AvZ;Uy39y(ds`hMA27j%^RJV7M2u6X8gr$n?;JlII4LRzP+S1@h*x}z+AD;`&Hb<yO}UKehh~{RKiWg=#_c&w#B(yqDmb=Bjk7gBz{<51rky*!kU6JQ3q}%6;l=m#1!vnCW^c2*MWrQHhf&9GcWou@5RTkcKnnQ3#!)*u^AQ(l^Ok+09A&seLB^8KR`>mYe+jPwx*%(-Nugn&>*t@WBgWr*<Ykv?h4Ne%vM+lJZjPQz&TRQFHfZ!PU^jsllrfoUvgh>n6S)8;CD?J#fwh(ToR$Y2}G@J-wURH5il<7q=Ja4L+C^n=9;Db2?(w%EEg}=a~~&V;(M)XQ(d;4S|V&E%*=ZFlwm$y0UQ=Dy9GY;JdpIG3#r-<_2c<m805#|5@KZ@L(B}78Wl_;x}$>Kj*aKLFT#XaJ8VVG37Csij5?Kejl(u1`I}CNxr>hFrG+d8^wI;rcDS>xiQtG(0$fLyxj-^Vre`c&zQ2S!zVgFFsAf}aCdK6rwhPi}C3o{{j-SI@hL>H;#A))d<Mv&ug}gj0A8u~s6KSB`%Z&-8cPyA#4HYDJ?v*paj?9NoPIa@(0U|F3!2v`}d1Xag_=;QABx^?L<GVf*?;Rf@&W+4o%+?kAL>+Pb18l<wODA7+<y^E5^F^~@VW{g9&EN_r^PEqywifE#B~^v~QY+|ciC{e4ppt|OFfXe?xb*_Fx6*EcpaD34p_P^0M$`qcm}X_IDs$Km0L%_YdMC{GDpDMN25F<*pY)`3tJtKlu)PPU2|)t_Up3K5k0K^Y6cDEi1D*Xp@M93-V@yZ2UidP0E>fithNpFR-sH!udC_v=#0}zvYP^fDSO{kauXM~$3ncIMyOqcfL?VEXlp5tSJ3d50qFN)}kblzD1|gYYm_zRNLK!NAt*}aUmIC9|jTM<ZNj!(^Prwx`pb(@3F%{b?<jiX?c#q0VYrd)J;e_#`bw{lQNG}sE&YvcOGhg@qm$_dyLuQw{-6;_rJ>7zU?;?pgHZFZHt&27C=Y|hl#)Z~cO$8^03k+f>{$`Kj-H!vfHMTA-h0SI!6522_+SdBUu7wk)RJ*cloZTV#ha`D&;-wPAkE)6{p`TW<&ID}fi`9U`TAh%88_ma`CZhzzh+c{g%+_0Dzvy%dNf}k;6Al+`U4emw4dXNEXW-4Xk{$o&tuO8d=mIA~+Ww}VkuZhapN<~tP53{kWGtnW9a32kQBE)kH(3sXqg5*2fB^Xsd{})^_uELsN%kpZ0GVRY7SoxM26;{#k1z!oeT%7Cb~uEDAjh2@;iB3-FvyI8+dII|5PNS^hx47G-ZaN;c0>>y8>+c0<FBPQaW>zhy02xY(!gP?0w8<bk9{vNV3xnJVM`gI+?gq_hX{<>-r^7@N>pPG70Xx|?gq0!%2Ge=59LG9nag{Spm+z9#v9Ymtfah3PATO$G@C@`(=AE-=U2*b1i~bi1i*eDAvXH%;NOYd>CK*ED_2a_^rQhtY%aenu!o122ltFn?wiaULG+2TShaJ$%(k2&W+(>j{v8T4QF#adTwwjkLJXxZcgw<uI7=3EvsKN}Rze*Uho{w11_8YBmMLq<fJqwj%e{~b1)cvU{TIfSb1a%-qBUGER&2_>gSE(H;SL(PxJeHjfJ~39kAM200B}kAP@1WTx*2m5?gU-A6#pNNRS%O#Hraz}=2VhyfQ9F2XkmpOsY;l*>$Y41u?eC`mb@%7)~<n2K+)Gyi;kiVH`l1YVqqk2bq6swEAOP_(RZAja&|EpoZ2n>TE4DD@>mg&-gCRz22?3;0;#{Ab#J}mn!hGMv7T>#jvxk~<%F_rrZl@tf3f)Oo`*<Hjy>(xOYtcPCSrLAT7671%?G({N<<5sUT`}1=c_5HQjbAdQO97C1l58Dd3U4X8I!-`J6xJjeysWhqGVISyPJdWF%mf|z^B+<d;;YSRFSTzts;7B!kR7SLU<hUt#d3G=!@MTVPhz0t&fBT%>lvZV7Um(hun;{5OxS&6U_j&Y}NeHT1~p<IMJ`j>H%y=4w^z$+`fp6@E=OEDxLRTaKP2t`$_$fp<u<!Os=di!GkevZ8Q@770F6$?oqc-H>4>xmBlsD8X#sKuT!(t0E@k_(=KGt#4%Bx1MgKbiI>uOzsm@Fk@P11%&C{(xB0pO%HpmeNT#J!X;D-#Ijm+-1{gW}Av_xWSnXI9IseXmN4fOQ)JA+fdl-PrxM@}zvqpcot4~-%hEZP;x(?er*N(dTvPsn(rc1;~uf<cO2@HKP+pYmrOdc=+mh^(RrXoyhO-!!x)3=Pn;W>Dz6==8$aicX_-^Ypf$!)<+D58`J#^yDoA<7h<LF~5JOQ*&OWc>%#?JGakFIQ^O1xMFxze1YU1ZLX5K!<gA-HOQ+*a9CqFSYFI0;||9O4myZ-Q$a%Vabm2;f*(a@mvVnT)${{D4VNUs$NX7C!`+1BM*t!pr=MrO-Bw6oiBE022{+92Le8E8cMm|h;a!xg+=McfJ)IDla`IY6aWtQPW(WD3(Nof{0>$|Q5)S@hV?qq7Vu;2ApED`Xp;AXMlk55=e5G)xBP&Apj#d4Ov3G%dNVjX&jm^gcCk^X^U!cuHfYYO+afj&iT0p`utTny1ktIlJ$H1ES~%0?kLoUtU~Y6hT#48+9R}{Q>Gp3c@6SZ*0OlTm#(s(iYLNCosveaHD=lF-+^X|ytbD!><?gLfAIhV{BhBs9NJrd}D5$oFtX_%T*U;@rHLF(vV=bm|s6H1bh&MT7Bp1ItRs6YStSd9$(DeM+OHRCJM$PN=)^klFV<$7&z?s_dq-ng1tJA*6H!mTn>aPv*(jP(*MC7%em^cr6(}SNqF?^~V1hbk83WjZLK!T$s4`)pL3wh)qCgP?}n^x&D-gA2umH1T?rlQhg-}=E}(pal5wb2#%#hOv`$~1Mds>WBvPl{=SQ21KVW(R!azh5e8^bQ%vb~wE%?5!O?k2Pm7M{!pXpx*M3Dg#1nJ<YMz{V~^7NR$pYq9F#L(Gsl0*-J?Vq7F5=6xfzx+9rBFE@ptU-@n{U$*+@Tgr>iTfcyc8p>XqF@$jsijuF5?`x13721-x_+$CP3Bmb<v;o!j#4;^naQV4d1c^h(SBC`1j=jX55mT;=nLws%{+Pf_zLE;*!fHlS5hSf8y$r^QxF@py-=Em|ELO)$<MpDnq4T;IsuJ`jop<E}9JakK?;E@ketH>PX>P7j#S}0Q$q5ceBV+7hO9FRT$xuA#2!zH9B&>CuLY(j6_;yrY7k($J(F)Td_#3)s7pbcnZ_t^2|`o@2=BtcYAS1)<7Qzbvg{vKU5+0-`rEtRq6>r8ZWohB&inVARXAHDM-z;xmuei!Tj%=i)&N?5eiX36T?E33SdnkoSYB<+aXp{GobnWLcd>O5;oWH^zm4sz-U8s^1A%{}%=<f7t;uaMw0ypj5WEFweY;6nJ|j(Z~tbA%@OcNLU!n8^Dz<0DH|5+zXPC8+e5otl_nqSUdP4q|ysgh8X%KLPSB1mMd=LN5Nd*hCmaGLbNF(fG$lik}CI{{m5q*I{R{fGyFvM%%cdxg^(H8EE4CN#M-X#?IKW&4ChNF30+pS-8G$zQmHlc&2Nhc)=eXNTVYK4Q{>fB_mN*ug}5oFq%1|Qv<TfS9?!9X}@4^$Y9QhQ-(878x!9hIa@@lRZuSBo~JD?-xmWi^E0PY5ouc#R%@Txdbd}zBPQA!U%f%aDs4|88K4r9_ho~9t_kvTIITpi@i)Z`YRnGr{|}*4$~1A-WH5X#g4fAmx0K65Pm=}mYWuLeDa7GaVq^26evI|XoiasTAfh6GLQvhq*gER>D{BSil$$*=X4eUI8XAonkdH2WKd7kx#=cE&q4FPoCYKUK$cP{Ug_fOR)e%qXj^!N%t+J*@DZC7dUL3v1n9U4i4YGzuw$-bCOsS<F3cHRW8JE7~lLliVJH<7uO$~zY6<M-KZ&&WvV;U$&6VqJJ-C9f4ICFkjE~t>_Q%^*<rx<=&`H+nYHYxMv$_ZfEFqXKC;%f_M=qy|%M3tN&1ve%YRN#?7<_WOilTEVG;r5=KSLsz+Y)#K{W@UWzYE&#uMoVh$ea4$qnzEMOWGd-TRWzVP@8#K?K>1Gkyy4Eyrh1Lx6?o6sKEaacU0e;&lML&AScN1@)fv-T<#KclZc{m#m%4mpTLD(AlmaZe%rK6bFo?{zO0++5Thlzm%XCETTePepv~rfCg=S065QmCTiX?34|M;SlQt6SmSf&op)j<g>(VslwKR?4$5zge)kH{Xw5I*&_XNU5QMx-rfL6QSXoP%?{uhfC%zz?sw1mHq}C%aJpkT(2r3ePaV!s0_&1uYD1LY~-|(|bpi##X=T9sM^6K4sG?M-?k$GAtnJ1fDo4;&7ibMG&#m=;CugyVys^t-2^7t1!G8HZYZbL>W=VP+=+jX?C*7Ns$t~yWAdRHY(G7JwNXz<w9VR1NI1$#04pYr=`aAE*1td_H!M6>d}RAeB7}d5cF>G6f>9r23OQYy~wqq%#+gS{c%Q*=VHTy@TOGcg>qJiTRg;2tql~c2{y5!B_?jzLfS#om-TeBj<!sbW^kV8*;`N#)F@r~f?sA{ilm|`@X>T%XtiNzVMDH0{*gy?HmsFjk1@A(F64B3#}u{0B&F%h;jTbV??sfWtNiz-PO-Z@yPca3Xaeo8`Pr06cA#l@nD~ZPrC4wyw_)kW+_b}JDLV{tLM79A>@ZYtR9h{(u)`M*gWfIY224!zMy7$tq!e|oje+AA1$tXZwhmO5U|z2{s{$4$w_<|?08THKi|&TB^u4-4-bKb7#1?T;XytfO&wn?*d1;rBcRYBX_Yl&Gsbe~#WGLk870^sD4&{8f_zB;_E8EwA1qM=zbRZdRi~K`Izzx=Y=z9}0Au8ZQLq2n+W{z1GwsO8A*8?T{k13|<pz~4=6!x2Eso2nEUC~3~U2Z6dqJ;qvKgwPfGHRbBjC?gkA%lvyRBzf1V~=RZlCVd64d8hd18_$`@Wk!yp?=k5uOHp>%MIt&f*wOcUhO4Cd%!ywc^iUHb6F<u=Z!@`b&dEWzP;?^ArQ(?C;{P!$I_+F3bWBcnGIBsqDqCw`36PN3qyerY7lS^xxfP{P@>RJAXjk`u_#d<Cs65E(+RHph6u_3LoY<n%!R*y0dQ0RGr|_2bR860QIKARw%nks1bWhrK)_Ndn)i<D!TCYy10;Zqx(I`UDFpm?Bx+J!+vb54S|t0Hg<d5HmKJr^(9}5$bfUm0cA8eN<@dq<C}>;6*YJdhnBY^#dhf#cYP@#n8zJ3`HzQR+R#h|U{kOdd<%))nse?^zYq!yqOR7t2S8AvwtbaMNq--oR0(~Ud(WL%KRDdk@XeS>gXcJYLYS(g{*ub>Z3}u3*mXzMoIAU83IuqLtH`eJ;J2>2IX=j6*1B-}cII>6w?mtlY)qQfUq*PmIUZyhVw2!P!9HDUoCyhyNcRXjPQ6mR_*_i4uwGr$3m#+d+7u4=3XuNlzSFiXcB2DxSOeX#N@7Y3x4~O@Ag>82{Tm5o2I8=mL*n2O}=3cXCxCv|wUBXsqn1GKb7+m@7N>o!*2qhkeWWwM!k%G5e<2wRKn-a1nG&)fxJ^o^oeMeuRT}6pB6iQu@tk|BrDQrpP^OJ#cfF$RxWpx`XweSqq9z~s(2oAFe%2y>v{vku_e3+)P_Cn{hPLkW39iYXNQN8sUs12jI9=2*`8?quzb*3VwF<y0dOF^YSfL%Gb)^i@i5pG3I_I<?lU8DAOcbgH9GIs`#u)fQHV9c%Qw`=qSR;<_S|BHmHBz?Ulhl}=WR<L~@1IWCPn_Qx|iThcWp$S&79kr+F5rXu__!5X^pds+5FT6s@U}iuKl%?*h#*Q2|9~xmnOo?=(ghTN4n})jZBh5KQZkSMhnCQETf<yT1Wab8mr^eosfMt$vB&?7vi;w<sS$V*KHpDJp2cW<-c%1OO_umbe@s5>QkSmDvAYq^!K?3oU3j0KRLYOG2-2j!EXFF=H?JP<zY@y9IC#p$*2*%i4h`C&!NMTBHk-b4#$Np$fBS!g$o0@Jq2nAd`B`iJqJtO)$kBJXRzYY5#98fU?vg08!NObFO$ss?!b1$r?Xa$Ssw@wpOs<ji&QQjD&mpP*{5kEZp_tly99KnzN6c7oZqi&3;4Wj3APAg@fHW#gtbzw+%3fYW>O=#1ul!u7)#Q?ksi-gW6_o1j;we(E=)pbJa$#tjUCO+dTfiBe1y^<Rga%OqrpP41K?x3HP{+f~~{#7Elpq?7E*zh882IMxM=+0GMfON>Hy~3T-yb#J%Zw4wZf}{&tMxhdPAJ02WB755%4B`^vvpA1z{#Nx}mi8lyGp6zl*0P*!!KGeiB%W}>TOXVEE$C4U`6uWT>kyqU|Erv3fK86vR_>g_Of9V|amv4a=tu!0fE-selTp4*-Es~3mA>Oa1EN-wgitdYuo2}k`pC!_Qp?HuhM~fZ9;ni+LzA$wvfd7ykAqKiGMs-R%TJy(?KyIVfyNhR8Qq-VRys#)GV-j!t$fmQC@obTtyLO>`$~OMj9_>a@+Cz>q=;T`RtB*clU>RTxg0JjWcEEQ<~`UlgOo}G?FHbyo<A5HV>{X-Y+Kq&4g+KL-s`~JT<`K<x?-3F$s#Z6u(8c^iFA8uVIR&xdU|kRrefo->CK&aona4RSo7d}a=d5IXi4R4W`RV^jB_drlXqpn8wmMcnXTZ9GX%PRySt=GO@t;Bt7TTz{(5g7mY;fq2{m5)JfB1$B8>9N<Mx&xA+npa`hB%oc%8re!2<AUuVX-)J6(Ci8$S8)EyLq3Ar9zDX3Ok0WL`#uy8s2Jt`e(h#u|>|`GS<AOtE6~H}x#5ja@be;lJ%rQ7f-Qkz*V6WTrD)E&sLfwY{x3>}3DVALn?VsnWUOx1^c<Z2=8++6bJ@fKj~miab(09$CU3KS^fy8`nIB>Wk*DRSM{NEgN~_x&qeG90T?e*)r%!{quKD(WJqKBY2lV3KI>E?}dkW8CoHGg_jXoVDg-dqj$+2VH}r+bNcop0TYaO@yCSx0e)+AsIqMU0mCqM-lu8of1N8sPqDr{d?%Q%fE8-Q(U*0mkVnoJHiHd%QO*<Cu!g@s90p9LxtQL0J(Rjc4_L$Hq&Z0wJ32<gIt!}b#@V(eV^NqIL%Srzj}=|;;)3K5f1g_Ww$_Z4t3S3<4AyFF+JXocIb8lvSexWOq8!RJAi2Fc^c+UZO7J-Q?HJVp_%RrtIo-Rtry5A{MRBX0GjH&5+zAD{mzW@n)D+U~Zrvxz27GjKp2t5BNp-*=cGpdJ5(u70=Q`Mi?6R76>aYEOkTaTWIb26iVuB=!XJKwj`6^A!LBHgeV}v~J?x+)^{d&Mg7;I9P2uPaAk#or<Q#)qN0q(QrGw1_BG}%|8AaL(PreaVtKKlVtIif-*+aKa;f%d$7UFpepP>VbjRAQz#bVV(58wb!(e5Q7;O_vb$<A;crR=IECEs!=S<G~umhdc;2#l+-$XbSl(y|zL203#&Z$Vj}EJW2yjw|yCKu`P_Ej-0JYLOvS#5!AF^6B$*mOW_~mcn<@t`vcE@rO(N!qOCCQ1EZEcsNzZ05JltKV_nh=Kq1tW)b*i`-{96*Z=xoSX&dyQ!TtbKpCD5HM5IVnuu=!nLj}+fs_hSIw{M-}UX>!K5a;dOT3Ez*q_q!97WM7G=X(>fzCCk4S0i4j84Xe}>HIs(aHitU#gr~4TOJ$9vOQz?3|=~ivoUD-z=V;KkNqSC=d{M)BgntCL?zYm>Gqo!1ZX-5@@fT<BQ=nIzaXYLRw`cY;}`8K?$g?G-#0kch=O8xxw`FGgT@ycIQ=ZpEs6|yN{G|xo@e*SB#;JNqXcH!?@GdMS_)g4-Dyv^?LQk)6g}yQ7}=Mm85BFjL64hGDT^{!$>^#M{TfD%nQ+PUEPK7{wm~|Jh=yTPGvUmZBNBaTaA}p?-&-lP;xQO^IyEFRGYH99?546Z>`Ry)`!|p8i&R1)HF5ZxMQq1#rO_6+RHY1IKP6>^grl*<Ceuk|S{{ui652fC!uu8%&vH+5MI=buGggP8NbSR4v%SO=U>cXiT88^_`ED<NpwFh3(zmDAlW7SZB_4?rPHg#(P2pf9=vzb*xKtn=zKdmA_Q}^=)gzJ%L~cSW8!hgLG7f5|hZxr~&+P3txh8fk^l_7iFQ0k2Q4IyE7ZF$y1aDMxQ!1VScR?MKA!p>DRCj#Ak}!DCYlHO_15`l5!|W(=0WK^)PSsPqWb?z|6S<jBYKv+bEna`?0DY<QTAN}AoAIA?FI4%)vyhNnk~H>$6AH&1%Ah^dG%jv}HDzg-+5I-NAaY>xdaekEP^Xp^mO5z0;zw_H&O|;)u;u}Sxt9#wo$&XwJ|k%9(G=s@=URR<YSK*pE<cC>TOTxVZ_yO0eth)$6xp<>{&gSUj<zT}rX6@nZ(u&U$mYGjj~r^|L2H^<&an@#x}t2H6{x)}oep8)n1~)ed5OEALA&ZhRrS<eI0oIF9`py|{`g;r#=Q+Rap+ysDgt?djof=#6jaB)fnRYo^{PxiLs59}5_fps;{>Cw=?lHX;O$+NE+!{e4x<P&S4$j(h#O#uvpu?Hw!sP-z9Jey)>|8zv+#<9@%3EZ*G%-@>EHV6D1B*Qi3O-CkZfYG;)M@`H5liflHVPI(;W2|x$o176k36ql){>#qqf6P(>@AF8f(PE@Ya{(-+mpHGD@ysLJKSpR^(K7g@?Y9OMQV*tkKgvWNNj&HCA$2AjO7x!V}oz@f7E=WV3eiR{`2NbrA?>F)G=^Iz`RgC`Vd+sDu2{b=?@j;AxfG_C|Qq8-c<kV8(v?%E6RHw@vP@HPo_$S}=AN87n%R?lG_}uIQYaC0^t!k!IsU^vvmzdALwRuGT9RivFy~o6NW9<|+Ii2A7qG>WKNI^+iUve|6@Hy*?xPml(9hL|bCTo`xw96-s$SwSN!e{Ptn9YoMfPQY|CKZY`9s@DX(`w)8>+^?L`V=U(<$ob@NmZqOeGOQ{(&JqirWBEqik1iKqgL?@WTA_=d0QpT<Ty|xSq<K9z2bq2C#BC2k8tT6-f%X#a4WERv543;i<&{k_ErY#j>NMP<bs}niLpQtDLaC;S=))cvXA@%zUeU55|Kn|lMRs~!4Q#>T-p!*fYz8$0O&?zb?wIgL!*Psth;nwnUxl!|5Ro8un_LqXl@dAetMQz?6R{%i%*i-v0`VvB0y*ACO5UoBGx5!yB!(fTJ6YlZ=sSnLZ$@5V-rT1vm`DkmjFHRe?&gw)i$5y;8@0#{VD_-~3-XEWy-``h?s-8~y+0^7I={Vv}6!!^&$l;w1B3lwqM;6(lR%PDG^nn=8NN;y$NP6(10k#%F*?mFxlhCy_3SH?#V9XTd-9hML+x5y*b-L)rU33`$-J+oXgF%M9^!XLZY!a47A(DnLPZQRYHBR(ntHfS%fF&BO6B!ApTs0|4NH9fuy{O-Uh!PSdMm2%6Ezx?3Dr)}JaXlyaWtZM%$&SF@3Lh^#<Y)6bOO1)lNuaTh;2{8A`~6OC(^ZY`;Tp!Sb)vc<!W9sql;XcZS|f<?$y!t~O8rcxtU;=w?y*6x5q<4R0MI~**ZM4WAjL<PM_N^y4(0g>PU8}I1f^PZI#jZS9<JqtZCLw9vkyzhOn*{jtc3cNc3oY-sKdGesS&`w`r%HN*DT$yX;G>t^9TKnILT)M9)-_a51M10)$CyfOneFOzpLSCMnIH&NV(<um(YCZl1hkVAIi3&rvusiBz|UGV~nGc!Nxgi@L33<0~P5FM+BY+K&$Iq+3gDYPgB-5szBejMp{eij3!AaLZwezxvK}h0A;WO1Rr5d-sv~|Bbu`}$|gx@y%0u&qM`u@1d3-xG??lk46(<0M8QWcG{jL3C~?ey@?R0H1OkX!1Yr>$K!0Dc*b+bj4>KO+%sa!vkbemb5WbWnLS58Q7fWK7dhx&K8XthYQ=1sAGl($g%vsl;3XLZLhG<3!Wn$0IfDl|qpXi{|OZ<|30O@SwIed~LnetB7zyqTnggrTqf(u2~Qr4({?eFr*Eh6d@Ty$b0=T5a;s<nA|LFJ-?L5*&b?RJyPw3FfsOiKSUkyQL?U{FBQGv)-=2^h3{Wv>sT6=zZT5W1JKBl&H%1R%P>{RtjUWaozqUAd;*aMK=?M^Wu+ZdPOf1bsk&Wo<KX*5_P~k#{BCQz0v?st^WOy$!Jwu+-1~0t};R5k)TXX3@R!&u-Qq6E>^nKE}XSuy~6leqj6CZJ1STsSEM;tO39omJDSdI)OLWp%S9PT@fq=c>eGoApj4Lt|Zr(Kk3^2x*<?Hi{l%&!W1^pxqt}2-kMsI;=!9)2aJjs(VF+RvE-hL6=DQZ5Rqna!0MG*vCy69f^pH3T#1c)Lld%4d=cbV>EI8K&g`(Mm|`gMpw?x*8?k)y|NTaAjtLjU{1HK~^+Fh}j8N%lg<boTTEpT=M<J=5yRjDsk^iJLsp5$~OJ~2Gr|@=Zu^j$B^^i=#d!%GiDvjaqIYP>z>Y>lUNYUoD&sA&}thUq$%9wR_Zhd_pKB}jEJ62GQi+=@gor#)DR2CSSo9hYf<0=D`6|4+Z$~wVGIH5W3Hqr&XFcjsWS)kv$doD}7ltjNwo*}P$18Kd}NU4Osf6d%jk!jlC$_k9r@*uQz0_(heafz=yO*{`$7*8XoU!Fz~7fG4`f(1b`Ul5`tsl)b)hu2J1JX4YYBf#Q5is;r#JNX{JkU<0b7E)_PA{5oM?UKAX2V{dbQNj{M38cPI)s8p#xV5bV3_0Mw>2~8rj9`QpV>^F>qO`vk9V7E%k<s&6oXMDSQ;h0^)HCA%C*s|M2+--lbD+>o%ZaN)OZZjPs~3ViB7)4%m?^QyQ!KvtK8nw};Rd2Ay&rAK;-AyT;H}|s*|7<3Qoc?#REHa1@XgYJ2hf9b^1A_qo`M*i_&`2p4|jlM^#G20hostSTz}uDOhOBlnFvkTtc9r8E#P@W%)duU_>4h6h?de(CC>;gd$LjAj9HK%`y!v|9TSLcfOVvJsi7ySy1#Hk!5=4<M{t!3`J8$VQxd)=E^EAU>J_pdYcSDBR^Pzy><=Sk(b+ftK7^}pgpc1Qh&-Vv{ou=i1MYuvi`+mT98-(A{Z*)=^46qOm-+zqMAC$md9maNB6<dqNy4cn37G$nWQ@pdibt!}mPB=5-`<wxDfy_0Wk1l|^r*1PKR&U>i!D&!P{J~iN?Hn4awd<<GDJvYZv{MAL^{KYg_^tvPl(mu&5i@Q^Bn|X`#6NV7Xjw%*ZxeXxf(m>vP7%;Q94Uk5~#;P90S%S;upIRhVh#t@3JLWAv>ML)?RTE7sQL0GkO204jSK=^co^yjIZG=8rwEiy?JOGz>;6#yACL{*UxDEt5gl)Ha@K|hP0)X;v4InjBeg=chfDQjI?N08i$){#WqGrJs7oTSPypo1?rgsQLMhqAl<!DhDn&29#1!}{cgU28qVir#ftiY6;U{;6dj#<fBP;CQKISfCP7)M4_C8p;ShY#Ft7|t$$f(gc%AZdgc3j<Ph*V&f!)Tyr+OrFiA3=Cchpc1F>(F<+fm0kC1Lx2Au5rkIt(0@tw<N#SBJcB8ubFuGqD#J^G}B!z-0JHp0KaF|3FtEFe;+zQ_x(AKb1BL%pg^u0Qf`JlG&u31m=2&U$^<f0%kw{TEx7bklI}sw)~2x&#k(=1@R=z96j*7r;GN~A}wh<Y|O>U6I5Z|&;<x<?LTr*;n(?^w_1yO{E1>dXQS?kES>n1aopaUbiuExvqk1RI`F!e+&2Q-W4Jw|B@G8F*oKOEHOr(35s`$f#pW+${EAfMcJe+)+`aKs`WoytF&Iufz1f^}OW?w!psaBl--g1VHYX4`hK^PFLqPK+uFBjfXK&AY!>rM$Veb$6C5pvJDsD#jfhOJfnS7(toyLYm5K1(w=GF{|1;<zw{c<O|t&mrtV%qIorrFcGDEJq}g%;x?Z~?Nq)80Dwqm*0rb4yZ?dE90oDB#}wBgO?&`Re6tL(^4z@q{3cVmKTbUsgF$+>(;Bwo4Ly>U?Db#5xx8t3~@Ny-kyZWE?X0`z6pTR-r<Q6t$}`e<y8Kid8b+Eu;jao_U@2f-YwwE3k%wza{Cf@L|Zm@o6{PAfId=e4P&iDA0Evam*N{rVS-$o@8tXuu$Js>{dc-;ez$a+M<+svIXIT`W1mTU<;o)M*VuzHPq)YrH6p?xHdmw63I)hd5~<P*qYRfrNSsiNP90;;=WXzO~Q;OO7Si(x-}5^afzH_5Jnlu>Cr%)AWxHwZQC6;%#btnUjDH}8Kx_p%w-oHVd=2U;&6A{RC*W;vel&Ti;yFQF)7R==79XWQ4d!Hr$kc9P#sIN8JO2apC?T$nrIrI=$P+khS)Sz<v?lqZwwObJ&clv$Nif-FggQmD^RqXNrZTlyqswQPf&xa_@aY3*%LnaNlU}7j&1z=S%_P?51w3!t{0B`8R_>5ayAuV@hdN8RNs-8Ql;zdK(E>9;}Hny@}$;arb)n#)`EqovC!a+Q9sW9IjX3S@K;l}G5rMQsQLudIes%4M5zS`kTF%>#N4eg=v@#|f!Hd++1g2M0XSZo>uDPPyJqMW*J^0f%hX3+$BYKhDuL*k%_(G)e0}+nm~6;NGNo`q!9LzQGE`PZhT=2l5)-gwd&>OD?iW>z_bj+yWonGT-GiN}<O-J-PW^Bk8-SY7!bf%$pyaHNSCwFu8U^geUP;F8nd?3%WvS|smCd56(M>rCT}HM!!0~q@8i=SbOPFJj<ML=di0xulKPzpSv!0uOar0_)u;CLZF{Wd-<Q%kd&_~!TWE{A^*}%1g(K!S+yW2b}YZ4nn6)l{7!4?PF;8)*g;4K;gcLP7QQXyu*bN@*Q;s|!qFz1BEEiGidn&55f7qj_+LxpekUcI-fA_J0>L<F?XRGR|ioD`eD8t}SO!0FQn)$;AA+$40&TFa%A;>PyKyVo<ZNRdd-tofb5W`z6L&P=LRBuZYsj5tH&2a3jAJIa9OO(fgn2iu3JfW4~lkc1+nO^DY7Dq!vzo9OeozIKWo2X8Sl?parBy^i$A62DFfxKaxB42FN~D-aXT-xSg%-URXy;W+Q0Sp%5lRX}F^wD`)Aa&DHiJ74+2KB-5toMcgQI`6j{0SUo7*nnf#f#^s1D7ir?Tl6(<eNuk&(n@$~V>z4^ZVirE)H;VKHt-LHWQ!<NkvL@QD3unSLfqevq=X}9LI@J72DUtxoXmGbxPJ{ZH4<rH_d8$lTw(5BR>~IS7tvf{HSiq8(vhFSFsqvgIWy3_*!EYO?OWgv-bPC^KYpx{3`=><V}3JtC1>urmy1fj<#9q7L&+v#QLISS!}2*(Y~(wkrc87*2Tkln*b@=YN$jsDZC6o-tAVF73r8JbfL@W^Mf3esxZf;L*8bTg6l-4`<g<)AC5zx1I|1jL+fSKd%*dxKm84aw=p6*^ONjWZ73}?bhZmujIax3sG!V0r=G70Qd@sZ6r@9RyS{QKfj5k9Mpp+$^?N}Pv<G0wVG2xI%K<OKlsvmXVVvec>=r_uvbhSzUdL*nm%$Po}x-+zPJLQDiIzxtTyaidjXc&?CHo(-YwV-$+>`1O1_5`%_uv2fUgJ~GHsaqQm%@gf3<9$W!rScfhO4fBz#T%%19jAfHLyWL<EhHpkHT<)ZxyI7AAUkeDvx2`K4taGwJ_U-92)faTiw!d;mv2_>|3g&}j?2ZK&>cNLo$o&{7wRUd5i67cc)*;5$j~H`8;oEY^ReT^TA)Mzz;kK_Pp7rr)D3egEzmEryc-0?qab>$b4o9-_A`<|NxmuISE~{vqa%0XobXuiBT=Y)9z1~R#5ap7`ejD&Y}7w!YFg8*Cj&=IIlDP{btgAG5hS?*auW<|H{s4gyM=WTZ`L9954*F{6#?o&gEGTYtc&TxL)G~^MyG-Y6HZPJjqv#<0N_!wdY|p>VUbOQP6a(+KXR&yFW{1!DkK`+q?-H_7zNEU43oJijZ5*_vVQm>azT3+#DewIooS1}3q?jFpEq0n(F+AuWfj2Jy>0QS=@Ce&&|)RuIw5?!h>S*yq8)lP%FTfF#Z2WCj>%^6u;a0A^=De^$l>0_@QhYe*7vwh)BrBeM=Qxb+)t5wZSBJ`v(}2aWF%XW##Q}Y!o`c2R@Xfs;`9gJlPH1#bySF!T;^nRRUcG^$V;15$>t~pCm+J-Ozlb{M%#uE>cYhGqzh`wDSP(%V@La|Z+=?j*Ew6>DjT|B>0qZfiF!&0jKd9wz8;A<vmyvU>uA{s`Uta58>4L}tvZ`URptO9ZW+tF5SajByeIcAD=~P5d=0_1mR!$HiI%eR6hluS3xq^IY*;=-Dg}KbqSufPA%Ny+0Tu%yQOoC>R<N_3j9fMTeUV2N3A8xtsY{9C6@@Y5i}Op3!M6R;3O;o#u`ixe4j#8ty-fh6{)Nvlr%x>XnrDinEwr3&I)+G;^(<3uNx{3773sGKkp>>-@zyyYHyxnf>3$Sd^W}JbpX&VUft#!yi~6SL6Sp;*GM;E5?k3QP{+dPOj%iqJOqUB<k<ug@y+j4hiC7XY-Z%zgz<8tZAJKu3M;Vw|-2in6nd)PT`(BOC^Pb=VlY$$IglMHPVwm$1;O)_@J1zyAU=Gn%2f2X~VlDYTJ7BVXxw;${!nEQqlf(hrCo(yPTK{+;onXLxu9p^pOf2?@V(I8Bk8=(I#~%IeH*$GmEdY1yp8y6*?A*ag@p~CkL@Ng<oDVKEcF<Guqj0H)@cCV@w9@kb17feUaU`yKF=<6*MSisrTd@t++#HnIvyj;CK$O@}dV32$h&`@|o_?+Ung)5t@mbfFPj%b4Sdb)qE1gU1Q%r{K_tW{#P7VmK@&Wisd%)U-N;egpz1TmJaFP7JcATg$Q}$!qS1uF)J!PtfjjB(SRry=h`p<SNn~<3jq4G#91hT8p$FuzR^M@g1RLDn%{A}samt?d+k3ZoB5dyft_x^(77(wkTZzM^I`@2=%3n76evM(~@l$ULFzCDBK<>RZ-dsfPsmdGfTa6VbSV3yo%o&Q~i7q*1LKc;!|HXIRDp~!3ndb$?9iCq4cJxUVK6^f$u8P=M^*-xS^SZDCGhcGl4>sRt4-AdV2`1t2&vH|-jw2JlM5r&KY9!r5NHc4)Z2D_@0t`+1iC^tL_l_kH9o?F7Ab`wap@iNx>wR$2CY@Za{8un{%6PEFMA>?NMHR`G9_j57cv&8sSXyEhgwwH`OBYgCBf7d*PN<yKP4w3-%(5u>DpZ)u8vCK#-2by?+o<l%IZ6!Xt$@nBGjl9@(G%e4;gTsL`80UXC?`|_u5FiNph*LcU))bCeq=hc<?;gZJTe7P}RYiWjOlVbKQ;(BQu1W>5W^8?04lBK`^U9aU4)9`gwa7E|DH?iICY<1xA&JKXtbZ;QjnU()KDVF_Lh${UCT$llZy3%@6z%PLYp>8|7o$sNYV_g*78HJb^*QMwhz^@#7Gd>yF~z(o$IJb1k#W~I2kwSye8mn_UZJ0Gb{rx3ix-@{deA77nELra!SkQGr39>MjGFD!I8Z+cRVbjK9ITg{E5rWBS6Kiw^6kI6N9#;PBT(v6UKK06aeGjnF@Oo(an`p&Wr_R28d|H_wzA>^Q(&mwB~qApIBhT`+8JaeT~66!*=O%@YUkvui-LXZ2v_r5HAcr7W5S2@l6HcZjk|&$QV!1tt31#l<Qodr-Yu-6W<d8Hh#FDT$VO#rdT`*s$U6$WP5(WGq)b@r^%p~Zxyu4le#wn68I3N@z4jvymJ&W;b;cPz_B?b4shTFrr*w*)KNqUKkr|Bz(f@>6fzM1#fHn{J{~^k<?xIS{a+#7I(X@EC5$N&xVA%t&E?2ytXQz_re)u<oY?E0{L^~-BJ1Hv)4-W~Mr8oWjbzzVA>Q8hka;EbLe+<v3i~Dsr!Un*WfI)nMoVZ;n0o{lW*bPNYQU51R@PeKf9T;TtG;ty~H~LryB!8{R$~I2R8O?!iZJ(oHR_TWGM`-07@h}lkiG*rV4)6LAQ#!&k7-ysmc_3b^e3N|b<%>v~jWp9fQck*Y4E!~KYwR)c5*-vphfO)c$zGO$-I<k}1NliXBVLz6xSho-#MPFd-~8z9OSeE)88f1Z+gQS;Dd=wCphcfeWFN-5*TxoNF`V@mKd@92%)-DJckxaEO9o@u$wr6Ysa0`wOB{1S&tNbJcNEGru}KZ!1&K0!0CI498Or*Lvb3y!dnjbeHN6x*7IC&<NJc~;H*upgQvh!&Bl;R>J8yj35aG_;%c3}<82)!u5NNbfL`%WC0)<>h!!{<*NwctU+nyJu7gZqaw(-9<eA#@Fk&c7pbI8bef+#Q6L)S320b+)wRc8S5N&9(=Jc14aZGr<4P23-qE|Fs7_5sl;&6sB-wCSqC23#IIo>Q@(2vVUqY6Z6RogY}3?P8o_1i*KE6Eg=t0K;0G6D!}F3#|z_dS>SNl762iXF|-zcN6Oy)j*Qbh+0pU7*(nO25OYWHk{Wgod`{oZwLy^_=XWhB$UR(GSZsP$xOkx%t><Q;hmczMi)>}iOprb{R~QL2I}9L|J3GWnR#SM(u$lV5dGQT#j7XP?`IIAd2=(zV?}%nlrP8xt=sj36y7P{%2g7IG~_l{!z=U;E=}{3Iq$Np{c{&I7d>HvnBMR+i1GmlYdA$tG>}!R1s)-X18w1!ihBsz$~dQ+L}IFm>c}cmhq{vx!^rkra%XKMsVR@hE03@x%;Z%e*&rmvtw`i)$X7avy!(Tpy4D#F!$S+naV?GLKl`3r8V4q%9z%F`bg8<%b>bw)92}r&c@38kkf|2H0yJQ0bK_wEW%Nmk7Crf=)D|CT@QW_Uan8TtuN@D=%1Tg>eiuAIQ7CiyLGYM8HXFjIJfD6fN#tJQ{U-zmg?io9R)QndBkW}9H&|9$MHK!-7g)|M7jH`u3qXZPhWIi=bi)ggJ&OcAPXqYhI}SBuPn`j31}T>1DM`{!b&M9A^o{(j`ZYnjY@kj^!03}R^9alE1dE^a&<w(!0<0(ZX{wNLIw&{`LE0hnxKNtRM@_PP(jLQ}B<64t9gkKKJQDfo${YY1sXxlF$d|iHO5sLZ<^4*rYy=buA=K)7YjkbnJIADtF<?p5%L~~g;G(T4dBg(PeTH#TBi|77pMdVc0gqQgT$4|LM^Y!IIec(D83|9%v<1G8qmK-_gW%?dQc8|eKyeYRu2dBo$+6pzE8EUV@$g~e_oMBCR*P&&mj&mcDHi81(=7~P9Fa;ZzE2)<H#am*tc@=`R#`|rwX$`$4$N3V$mImph3kJf&qfBI{i(Bn%QLV+q}7FizTX2Hso>9SKcCO1eL4#<F6)NX#{%Cs8m&AFuLTv!<k&FYM?6V$IY_q9dqVf;+$-9b_TxPMwzRp&+ah!~l)ahuMt>${Q!T`jirrT31)e_XAkhvGv#z%@LgJ}*Nw@B`NIAmG=J14>g7`J+{|%75PeBP2)<sg)4RTc?5sX#A+u37a%>D$GVyRf%Ys|1k<+5O%)kmt!q+1A;mJWH!R)}dN48&#lOxhrT&(WMQfu*~MJeR8T5uFf9JB(3vLvP)7r{*jnR}2qq1jeg%+{kF;IhHny2CM!WXv&a<OS>H&6Q8co+`O*V;JmV$Ch#fei_Q~;iq|R7J06RmLN`L_6pWtuggJ7ET=hloD@%6SbSOUbk7~YS-w#d_sRspzq8Hso<?a&}<EkDmne^K}<cJjt@+8zf;wVnSoG%82<18oMaTZVYL>f3XRVr=p??IqRR^_^teH+>i^QnIK#TQIvn^NX}7WZjKxG5Kvhw097$Ll31ExX!So`Jf}UPPL6c?}#fxJflL+KO1qew8+hj&T6PN8+m_8&tSBDVI;G564o{{&@B(dH67cOp+RbGQQ0;RclG@TlEl>pxzBjNky0Ou+V`Dj88Rlfj=g<o*EPHM6^JKLjEq;;=E9mBZ+O*b6;2fFw<=tMLyP>I0D7Fh#V53{$2$@pedx1;_L_*5K$_$o29S?ae!5*cy{7=a3zKk6^V!0mawM(hs=Z-lP~Zbz)WPMoY#Q!dABN)&ne;X1R8l9mPO7<Jl)Mz8jY6r=v64*Z20peD;1;+F=(t4r~O*?jp`7SW7A#*eupnSv$%;hMOj$lG0DMJ*5;4{kSv2HU#&OA>m3r8@{yf@t+Eq--Xj$Cml5U<74_ILFLeV){~#MYS+eq|@VQ&P`b|I6IQHrVHQLjtcGbFBKCSQwuPY=xn<Yi5RZtJz&ayHX75bk%4!DdiuA+&1&D0}o@4#t_MJC6xa{gb7j*L7_JYz3<l>c?aFi?|kK^Xw4LkLwhPU-VJYe);IH0WvbKK(D=pa>~rWfag-f4zkICGLY@#wc;e4+;tU=Mbr(y^#mBd&lA2z1F3bBlG2PdBh$EJ<EUhH@!||VBKG27XHzUKM-xO3uchJQC~r^`^~oMN30@tL@r_n4Z0({zkTzA6}hQUu0z6&LXZcD3hqdwivhOu2K>CtNLmAuw((tHnNvJ%krdV-Mk+cXqwl|nzIj{smpChNlr-2%!K5E$=jOTx1Sz|G(2fbOI6j>cFkwf@ABHF~m^el_Tt%Y^GcG$wfC6`!@7{#0U~6&yK?7oVD2maPfvVsGO?e@S>-q{g<D9l5@^%v!BLhPQJBA8G!OB1+^@@g>+!hBkI;$k&?r|KThPWXYjbiy`QFD`#aE}!z=l&5Q);};8;G4p56l1Z0$!d9q;2aof(!!uw&`g*#a{LNv6jiOPIp?Ls(v(DF$+6h9e!Y4gY2~X5=#>;5R5RJNnkAZV;kLq41Gr|U)L{qZm?M59-DwmhS=A5kgsH9cb_K_bW`#6e!DrMv&7LGQ9%tF5bwGerA=UBDI@K;w=oNZs^bLHAq+ws;n&Rovxb_ZvX*j!nY$7a-V~HqNA3$^uzOzdP&`Y=N6YPhJTGVYuA7u1iXi`_;fyvqPY&kRngpE&n>wrT+&lQ;g{1iPW)@JulJYfuX>TTStxlbpx+`zwLtoJ0GVUm3etqw27h6--`2a2DYT;(bfie;S*;8ICNynFmNQUg6d*%L6Qex9NuKHRO6{>`bPDLm6hqkw6^uN7|GU=+Gxmexz03f9D)vc1cbUx|eE2i#8VI7-OC^H*njAjpH8mGM;*0KMo|<u4I_c6Q{Vf3UmE10fIm-9Aeh#9HB!45pKit0k6J`6wK&2FbN@2QQAYH`L8=y<17!NMUxNzX35ljt!bM{yA~!ldF7qaJdjK=wShB!rmLC0x7hFk<g1yZoNAsmBu;G1Wbyk#8yC*9~Q@Y3?dK5KEAfIut<6O`@jF9VpZ{t_bb2!uFo<IgOuUgz)xa$-uC1VEQ(`Me5f}xZ-4UzLPKw_9fK(3tNErCEyYUnKbQabYgHGfn86fwYu?N0Km|oFsh41l8)_+Tf8K+FTq)y{drBff_e0d%98#o_hMiYEOaB0Xkf0Ooj4+KrC1Z;uC~slw|FrH*CGXF(b#u9+=S{Z2E|GyiAu`+h^nV-BY<!x^N-C&8!13;KM&DoLG<@JaC-wKuF(oUhZ|0YYb}3%8?L%JeP7_t;E$YVa8qJ#_d-^a$)*b%b6Fbc@mskn;GU6Iw<}j60;ER32fww?Ccr}5mtq(*>>O}dJl7;&0vPtE46oU=GIWZ$HH_Qmj7^Y7k@vN>`HvoSK!GLsN@j-mVL!t29dk#3U=zkP_SSojFE>GhVq+VR?(+Om+2%J#Mg}GT;5U@c2>Xu0(t4N-Oc;(UQk$JDFLEsWQvN6FOZ#pBFRXSVBSmzvW(u4Ws0|lyUD@}IJ4y_>$`z-J3`KeVm=NsN~_5LKw3TEgDXGVSs&sk2*oX#_bp@`|>OQZCk0bcx^U#Myh3_V&EvlgtEAy@%vTVU>@ddhS2W2dhMMmhvz8alq_!*kqU<KNfE911;43`YTw$&mync-JZ+CU92Wc#TJq#_ene2s^6P6y-3o@f~7-_hUADnb-vbAo}~T_=H;Rt4XJs0DD7vPAj|ps>ia6-xg*p3i~NoZb<Wn^Fm(h!A%1KP+>_+f9jbAujS-ElI%HZzVj$UILAQc#RHW8=Zglo6$U|xI2nKx@!^Gt60<9u$spiPW+Ei`Heh_zHOrobc3>r#RZ@ESAHXMXGbUf{$$b2)ZH&2X0F`bvCrXbTI+i?(tjKwz%8T!vV0)e?o0mtHoVu{7u_G(2&%ZtN2Ge>a+yR|toVw~GI_eFS)AswJhMeaJJ_NKKC?PMOZwVU?{G#HtG&Z`Ogxtf6A4T&JG@dTDj7J?#)aA4<7;Bq~V^Z#1KJ?-gt`-#QSr?90s&32m<dYkJKp2{`Q~zbdWbaQ6WC!MGVK0R(rJx9eBaAqaTs>fSl6d*#io^^^={f*yS6cn*p}Ub@k3oGdBbzW~M!<qF(*nXh2ZRmz*vw5yTLF%I+CSuSGHmh#T9y2O=`ZpDN9aa6Ed{h*JhbikZLqw0AIc650VU0xTX6C{$Q~0Fkm(AV>Q?Sfcs>v=>&#}u52v2jV1Bu2izzWH$-d0}COG)H52PNz17OKoL5n(zU$G=?7Kl;acZBNPhUUk6wmz(<|60Ie&!KA*Zk38;_Aahsi5K`VC^+?NA7b6XA2l<#OF%}8s-l^uBT=<8NIyF~AfM@C^gPVY8(DW9uZFmCH~aZo{gxRF^?(hea6pU^o*O%lJ!>!buKnt(u?8NCt2pO7H|n9tFq5E`7h!{X3FK{1LFe`0xwiz^D?<maGeEMsnN|Hi0!-zQXB#Mf_b|YyL6cbyu&*45-qUzrf!Fiwt^trAc9)E<vf8rf)$2IfB+FmlZLBLEowvRgPzSJCi14z^qx<m}$VZQ+zxhm+EkH-5yCWGV90x18Dh%0G2!<>X=2o=^Pz-jxVC58pE_r}2KrnaJ124Wj)L$IHaB%Y|v!y7Oqf&EEjZkvos4<6ytZg@~LFAGx+aQ{}`EG~P^KL&K&(%5~M9~}>nvQk-kwMG3`XKvV$^{i5k5V57&v0M~tDf=fy=JZP%5f8fyCH3j`BZ0Y&1VS8x%`LW&>y$3t7#k`Y`%@55oWm95Ii>R7u_XevmU#XI<GE9u?e3L4J%x2vkt~%Z8C24nNmF7tp(@0Pc)k20Rs>hZI2rJslzI`fj308fk7~ki8~e*^Tj=VQ6*|F7MqINX5ZMWgOJAjOLy*NBN?jM@$b3<g=O+RJ4E^0j79SY32GC(0#A`uze~s<ll`Y+&DXTtV@_Qe#*Guj&>lQxI~_qazO_%`)jAd#2b3Zq1$sPo@nY=A#?r<uj6HY~Jg>oMss*EX#@#$Bg@HHu1Dv3~(zEdvmb{y#y70zk7)WU#``g~^0SL@|;2e(7K(qAhn+J0w*1<i4s*6-{%0?V@ZS)6-vfEEzm?mvZo_$NwVChA0B!2Re6tlDtoNN#5A((*^YKb~SwyKO>tmF5Ono}3rVHY#hzJthGl?z^nc3-eB^S9rUj`#-9tr|V?zup*!9U3N@Rey&45EWI|+wHrfPXIxgXe)K9n0T}YVny^ptBt{>!J2w+FdBu>@HadXYmFf~Eve|B|GAsC!1^1&wnXVwk{P;%KgSP5yf-u<6SjF-Zl*74d%NZsN#xW0AYHhKaN?(Q#|w16wJeXw#HbjjYl$GP<wVfHCuRj3p7h;8V(Wz<?01B-2vMM)^_p30`*m78AOu+^L}R|XPnr{R+#O(v(T>+@jJ2JV)7#9J;S~7Mw78CO^rSP;0gd3cn)?c-9_(qiA)_ZC(T-IOPJH60ES@DKYqXoK{;9@stDmaP;5;c*H(ez<z{{wrEeO&M(&g*a7c|hsg(?6Bf)qsyClYOXt-bs*7k5V^HQ=B;0pIggnByI&TIq2<c(RH?7i$>a`Y9t?@4G`lNL~kG49!vPr=BDD6nkh6vKGOK#}@YjwnsnPVgcGVJ4BNnB!xAblf>R3l|@#EIA+tO1gq6Im-wf+)xvsq9zFo^77CmonmbWwrz6P{vbJy#4wfMoN@O)xw;FMMj9#!$x5|6NS_N3FLxWd7tv9A!TQxLM{wJ&%&+6$vMr|D)f@~mb+P7SPvnEI!7otEvkrk4@)xy|tE_+T{f<IWha*}uNLvS)>5TGv!&eVaik(P%Xb3cWD(>@n6$r%EpkK|wX1#|ndpfI0EajWR|J{X2*c%H6+G0$>RNvQ)}>h3+p!0U(AgzM6|CI{%FN~q(^CLCmEWj5D9^ij_-diV+{VNcDwp7s23i0jDxaaN<)r3v<J39pQ4eM&|s*flZhsCcu%Tm#A(^S=j!+FFtDaV65Ix`(O8vcaDe(+npSL)p*;W%8kce?f2?bG=+BMik7ntSwv3f<`Olsg(3m9kz#@Hl^7&cEut?E#+$}-c@F9(UcEcS(WSMuZG&4DeL7T&uI%ka6XrD(iA>sThNM)JTT*<U1GA^uz`Tm$g6yS+Z)nr6%j7)5vo3Gq|jyzR1}3i!b4pbTpAqn4*<*z{W);wCI*6&(k$vL%5WU52cc|#grY{d(dS5Du^{o<T--KxKbgG*!OcqPRf*z}Ss#Kv^$p~Mwp+7j9#p&Bhurc5ZY=;|Kp)Kbzz?B$)?TX8L}|KTFg}2#)ZtLsN6SF4S=D8#oHc(w1lJc1{vP+R6thc=f>8k`Sh!h%i+7=78;?M^KsD(et1_Z0K`r)-vcD>;)>+ogWzi1b%prZC+f36oy*tuBw{K_Ejvr<Y3HHvlPSgJRt}P7<*KolFa~9J@4m9LXAhd3rAz4QS{l#Y0Qj>HY#5V?(E%ys`@4|1;UMLi_HVAPDjpmuvlMl*WMmx=my1B{J%0rnA`1Mw{F?_G-k4GJTIpf9Uix-8>dxZtp$Nf9=(Bi=Bi&NnXiP_BR#BL;ahQ!0jUje=9|JCnI?88d%{9cB~pT9FcyPt=Ji$8~+icrjC{Kc${8nkVphs0Xog}#8agNu9a=nH-b^^I?8dyI1F_9-Gjg}%rEKpm137#^zmFsD$!BJ5#KL3N-Q)%AnoWDnj8G`tU8A7EO11t|#pvc2E}l~u9f(!goG79>fx=&*QE?S9WgoZ40NGia2L3d`|0=S8?<c!VA*dV(%wLME~)ErXJ-mvV=>3dkN~ZQ(aaKb=f_mA}FyL;I@JW(<bzL0jFIen0kD$+hWM|3PtqAOv1%Usnwe65%$GULkZnE|O2`Qe}Rinb=1&5z<%Bgb?=4KF}tps9E0NKh2AR&H<U{38n3bpeKY#u32R%vm{z6U%Z`60=7`F`$AcXk-qvgbO&)@j&)*nT~&2Yr{dI10|@q}`3_%p6B0bv2==~@4A1@F9ZJ9{kP7;_GjJ;m!}C!guOUXwJj<lkLYTB_s5XIM^xf`bRwD`n@@HUzUicOc<oq|#>*DLK&B{0S_yo#<J8(oXp;Z!jGT93vy70K0PD^@y2!>8>4-CZ0#bVs{1I`(2wqm}EtuYYL#5nl*9=M4jGe3l=;gg9Cg=o7%-=T3e;fCLY0^Z!1Ju#@ej&qZ?@oho4yGJqa6;jNc<S-0<q|olj6XkQE$D2lkYFoxqY^P5v#VGwz&Aqpvm|>HwWwbOKTs`VM62i9`p59tG6|WjT^ot+F=}pG~GX<o#7y=sOco{=ru0C%Ps=w{n!Zf~f?++yl2by^|_{G~Ti$pEZ4lUVgAvt4heY0U)t*z*A6vY3jSn@Dkh!e?Lk-4q?sV1i;2jG9yMM_TIrjw_gwOPlgDhe3rmAeM`?tnccP0|btijIKvOR>IqZ{p=RPbzO?4+g&DhxWfNus^_=LP54vIf;i5k1WBZa?_5fX_5Nc`b`0e9do2e$(|7?s9z%O9gEDjpr_fO6nxn6>p%*0%Ku$dH}u+N2XkAYzaa<)l!;Rj?!ZQoq*layKzc1$7?nPS)e51pUE7yj$HLMoikLd%jeG)iAg;WFkc|dI@>t##DQL5pch4)MDgF3x5=>7@m+fZKlZue20x(J$1d(?4u<}Vr4@uV&Rm1A>aA8?1+5I>Wub;m7bIP}oOW%c+I+qWa`^Gv@l;BDf6uP^7fCcQ_t!LpTADaposkb-;S>)1(_H@MHeYJc_?r<elcwkWI`XWq$-0w4)#sPLSSy%42I5kdlt`<YT^@FE(*_xn-gC?Cq9NnB7xcBV;Iz^}Fz8ybOchFIsxlGruh9ky;xkW{m&h~BxOQj*xb@gB8T+sECFz?}GLP+!anFj1sRJVLJtpC1b&D(<;BRJ$${J7$;^mYt2*$X1VlPz?85R@Fj;|SgeUuDWu%mA=9^AjBWc>p2=*eu%NX=%iMP11**OfG!72EszetGFri%Dd&=8gi(lrGQjN`#l*hD2>vB{7$Ed?19cYrvo;>_ztd2ec23Xvx0tj@pV1bPe5nBe-RP6^G$%jsN01Oc%&^MxZPv1xV{E!&BNBIr{rN$ei6IkK~Iln9ttfmPs|8nJ36Y=buUCuIz`&)XL)ddf#6jyq~9-90Jqwf6B%eSA>%ziB!)Kk=5EyTs~Wap&Cb?L6cF7hKIr~rse)l0V-{4dtL$7%Nyk}JQ85v}h!n{%Nr>rKv8PocxBldq+*X>5EOeew3(^H5NGIEIZ85cEBbb$2iHkSOj3prO<APgby&S6Vp+O1n{i_jpk<iO|T@MwY`HYxN(gzq)uw+&ga(=%|Zl)oII2(Ff=;3=DbxWqsF$;b%Qk#N2ol{|wD9EU1%hAgGtKuu%xR&f_R!z{jC!B@03k;%A>Cp{=hxWXFB>|J`o0-h$6}yt>`rs;_n?*Hlcv6Eg(>_Aaz-YptbIjN$(eu`XqFr@?-*v;a+|QW>x@;14E%JOT1<vKD%wI>bCa!uoJ>Hy&gU+7XH1(iT?7SZF-wE&|78P%4I)66bA~(fR@PBT?i;+l(1O!ySk|>#p(tc&w>%%rZx)#2_kc{aSH+psv(u}-p%nvDBg&{Q=v9g(o_K*lBXfanjUADo(m$veP#*AT-9aU`W`FQSYV)nH!lI=}guBM??GUm??#LQWPi(x{kR;BxdiJ9@@)FC6~=O~OCLG=kDDjh#BcElT3eO_igK@A5aq^tFG{uI3Sb=iUIF*>Q0O`Oo*y(TlI8;P{U1eL-^`Q*D|KPFGZc!zn1AGOT&Y$-!7wxlq!v$7L#_Z_Xgm>%~xO<#qro$hk#N_=xvr(2i6wN700Pzi;~j@id|DXdb?qLI;pEbUJCScDbqpuI#EJ*he6&CV-t7*>^patb!(cZqs>mh82s;CX|3kP~vs)Fs)};l3dSN-ZVI^*cOE@#=|@OF6`$lZbMfxOA*x9roc40(+S1fFV8vky8NOj?Op6hvRk1PlF1jiwe;`7Ap51G7%^GiwM~W?0}@J)ykpN4Y=WYE<{aazM)nOTwtLBMHLXkg8Up%>G{!OVo~@SeDMkvbzM3$pjV5>*r-TA+9g>;Fc^2Kc6*KSGPFqEwIZdnNGWB%VtHCU;L5u3OYJ0D%$&YSB&d8E+T=MC!)!3Th<&kMOo8)$075gpXbJA(R5RLpi_P39wIh=qHJnXmrd8mOkFJF*Dm+Ju*=WmMd>Yb_6N+67SUSssH;>DL=9An9)LzwsYic7_tmx{!00mP23_>}Z&>eayKB@p2g7TYoK^hX&jg_GOX@WZJ6I6^s<=YI0Goy%98=n4G4M&&&&3v4Fur;r-EPNo%^eWnQO5v=6zB=^%Ml$cqHH@>z!Kk_(-%(G4^htwnvJXPn!W8a=O5STq#@$0cat*^?pe6#?iv7LRdsvOHJjbn=>J?P_tj)@JN+Mhrgi}pZI!M*2O4T-)l+SE8OsPazI1dK#8Hwd6RRh7M<KAx0J!h-ct_7PapPZ>NYVd7c>qJJc)E&vyRePGgYDGDT!VD91_OZAciV^kb5{pOjWbQ~@uu38ekGrV(S%YczqZPys4MVr0y+MeL1I7~%?`8=KFWy;^Z&4b^I#5kcj~#&Fq)cacrQBzcZ>1;DXyhVeWsy9}{9EnUhFe7f=7kih&TmyA<edFR=Ly7W^oH`B7jP1lTYHraHYPt2e3{3*SXZ~>&29c{7S_9UytkwUS>VTT1!i`D%q<|Tn3s{h1xNuyDU&ljFa(8~eM{#jD@(n<((b^aE6QKN75|QFwdJSL=(3>gr3&+YH03h)XGQi%WfuO9OG8^pnqNV$IsyG*f=7ZXjOY>S3(bqRBij3$m<w$?DY{!jP6F8Y&#6P1$h1YOjP3wMgm;U|R97I?HkBuT+y6gv&Ea~~M1CO4NcRGL{hXh=c&Z9;gEuUsaADq<LSUl$;Z;HaGcCGQ<aDWB=8VP>7kf;l6D4!A#W~F{`DSQ2SKQ13)ZtS(svizc5?Ey(-V=%JRZ}5ly$i9X=4gmq6`zdezYszpg}&SbPRaRkO5HmgAdy$9-HO{O)vq()rDH8`Re}sN<IkA;_5qqg7_5w5<%cX>Gv7<|Ndvjf`Iv=QH=F<sgE?V#Ea>mEq!a|(YPhThWB7k~aLXV$gfF2blcjb&fsDg~7%wHjb4r~{JN=q-M#*WHn=r(yvc4aQJwyFEr~1>YQLesV5@$Ms@(5ysky)fngpsF6^c-rhsXeI_O;As=KlJgtf8w~yht<{lqnr}KgKoCliG*!BY#!45e?l`!@SUdI36EOX+VtSg&%JtC6}+LFe<J8ycXr+zb*O0l*!0PoUHx(#{hGc8UYhg+8dS61`WU)k^mcq7ak5qHGam!YS{fwD6`%&_&EXUh$mi6#HJ=uB6gnxU(Ir?PTX)F+ZniIngk#`A*(JQ^wH5|A>5Hk>;A3b8&}Q$Rc;sg$uD-#W8fNeUU>#7W`iiL1ps_z)5F-d}Xn1@rTm|{HKfWg4rfK;D7lWFX07H=u=myFkFH8lg*4`+r2aDeWFN02_&?K;{eq5if%kxdfZQ`%337Ke0l4BDwbo1jS=pcvb2j~wBE64ru4>QWq9ZEkG#_yOB)j#YhB(aq>XIJa1%6|5&SY9=KzRg>`v^rQ*lF}5--cfFUI<lDshGlTijSx>R1nC)P?@|$61(~n_!&)+m8V^qy+*7)T?sde<lo+c5@=s;^lCdq*p_<6J>nwguMT0=yr&AQ$f&6B6jXPWfj91u+cGajjZw9OaS`r()BwEuWB)aMbkX6GMK@ot=h}8E!mIGWp7EANh!h=k;CoSv_MnF3$x@3T+7pR_Xz%Xp)eAzAJZ&dKZII%(!HoR%ZVKVrG(alrAV4ApltKoUt`k~?$BdbnWdT6R4$v0D4IDR2hS<*|Qtk{_Ml^XJMoHdyIJmueE$!bdzmP2kld;*4%UNrnc#ybF3e(7akh)%Kq^8`T+>g7!x`pSFzM@eaL$sY!Yi$7rJ%@uU_cq+i<dr(zqr9boh>&or_wHV<Otf$quBIEUGsOkQ3b3+3Y(;r(C!V;S8srSU{nZrV-nes)~i|RD87UNc!xC7U_9N36_$Fc^s=cNXpbeUYJRlw^dtxx^44hX9h0RHTV%Bt~+)Y`^y^j71RVVo(Wb8N?&6R*>`AfgX@%w{xI_5g>Q4&X3Dl_5~(g2&*1Xc~$}G;l+~Pno96RxcgO^f4P~+Skb#vau<~092r>DK};sarXyy73iU*(X1eN8L@PegC<OhD$(tgECriJsxLS}XCph$ZjxJZc7e8;GiXU*ApXm!&;%9ITAn67B>J8+<hn;DVRV7HD2oDZckV2;4xSoK{OMBHtFdSVL{G$p#pqXj{CXDl7nbRmW{`$B2lv0qzj40rA`|Hte9vVB0Z>Gvp4<MMz&RAj9l2`rFM#2(Aku%R-t-F}fb16!76eC|{u1!;KqG+2Psn>2Nre+!WglT&vvbZ5D>Z@OObc<TH~fH7vy*#=9;v}UM;*}Zqk-n+hjdFmc8=((mDUupPH%b^vlLZgRI&Bn>#2CphHY^b{7r8FJ=I6SI)!_^%5e9~6K3no7Eph18*zR<1m6PStGMy5RPoc)OQ)UO&Mvc<*$*e$n`T<T%8K^P6y2gxY;ol&5Shl?p^1gcN}sA2KeU{1{IkwEs4A5vIZyMtcae047}&IsI}EN%q-pGpJz4V>Pa3>tW*W7fsbNDmM=CAn=d@IQ9|KT`x%-sYdoNdMQI4BZ&GQwMfTUA4TF52Y?9OF6@vG@sml278t4)K59KBhc7Doju`VgjA)sTVqUd|JI>==MRDa4iY_5@HYi!4kkHDvoH`H3O$*$v&7X92qw%Jy~neSMEsDL0(^&eZ~;XSzqcPsw;oOMC<k(OhMEWs?N)&iQyqnyQXF3I)J5J7aKr%NAxnuecW+20lcMu&M_ZitC9jVR$(|bI;zMgf5)sRQ%321{)~8<(hf=3^WI(7I}rzDtO8`E>0oPW@eYDauf%Q&T--sF)}c@TH>!4#gz}no*Ao6hxr!}H4mq1c6&JjkL0HDv~n)*Rc>w|Rcth{6JYluTLE{NY+?I?=5rm-NJ?z|S8^;1!taYr?soZX&ts?a0_Vu$c_<I^kXtvN!p0%E0GB2V<n8Qp%iPzEiPVFn8Hfv0gJX#E0^ukZ2085F9o;U(LLx(>L|0+3<q99EVNoprCB%spCm<!gmwZ(*@!z|V^ha?uzif%t1}L&-kn5a)-FCwujk#bq3nD)PgrEmQ|K-zyY*7_kISgUvvP9CtZR#&XKVFYV%TYC{FVts~`z1mcMT@viP)Hf#y~;{F%LW+2AasGNuv=iJG>W0+eZfu;2kE;r3vlrAxA8f1wTd%7f4SJ>#2CpeJQLW|cZ0(W)Kdqyg(+qv7$lt!;>3zC3G5Arsg3EdcCMBxX%!7el6r;V$l{X<EEN$)sWc<3^ziV>UwJby-<zxH9{u*>ZRQc890#-CEHk_oaFj5dsTLPudY<`KVHe1dhbA(CPl{lYxF@68^dE4RvVl@xK=~p8x-IsP8qO13aOfPYHMTG)9K-KYT#E$?awM11YWLv$M;%VL@}|vOtrp&O`939StcK1`(kR+B>SZy3y-wl<p5f^h(&;0$C#&1l_z>_GWd7Irl*Hz>IK*-TDg&$|RjD_C%2P`s<&l60eu4E@7DuWouGEEzHC^6y>ys-D<R02dg*4~LX0pF37Aa!8mAo%1*;USK%GJX(E8EZkNC#9jk8pu-p+Zuw>99pOF(1KpOoG@psXqBvwma~NJE@#n4svN5$gfYn5kU#B%Lms9nEQA8r!Kc3TUAdNE=c+VVd90|=K{`oh+HcwJ9)P*EprJTmEbch2?vAP>*R30$zHCPDDwiDqNZ1~d|wV#HeNwUSGrA++O03U&Eb!wRa%)uR|Dk=WeoTdN$&WJJNHlHPX81I_1b&R|K7<woH)0Tdzs&ViiqJABNrGb<e8eoWDWVs%{P2O#tOGcvqu)a#02=^Hm2SLepXI~@Csnld34v0;!A7whg@bZ^PARGK=1OuudzZJ*qN3A=~->yI^EaeDinK@O*$+rUtok$5jeEh=H_e0nmdEQT&PNS0x@^h=uooU?f9YEOar81bdIuStW4udL-bVj+sG)#edT0mZ{ld@*(;~jznMZ+oB};64e)u*fZ-Z`3!+`!FQqIXy75tgEE?w&lre82sq?vL9USX+P1Z08Z;FVS3DxFiBw07z=@<#%qNZv1yoiMjlpcmyR&vP0gQk3l495CZDa-_F4CYKqzY*dH04Q!1<|lrqY$t_Q%D}G9DcncpNg&l*pLq#(fJ%cE)Ub~?J{|L)r8dAT*i#)SAW4Gf52jP1zTN-sQ+;^pj$lVzG)dr)9&}$R3=ACp-6UB5ERBR|@+<^*{P+ewfhiRp*VY>=LxiUUm~m&jaLHv5)XtC{Zz!cc!%#9Y5_dS|_p27L`1FJ75q=2P*&05K8ZF6a)5zyTJif~;*^_|mX0}h5|N01}_^<D_!U!uyxuzv+&}H@bVoE|EUh><5uz3Mx0eX5q<5!=sN+Q;l@d0ST`(Saho0fO1zBAn3FhnSS#y(1RIaCOMqZaB_@}~u9EEkm+(+_P8C+fN+bpK%tQ!SYt3J=X}e$5HmcYH}!ooq)tRs424a@V)8;mtGyqAl^q-`T0`5_ZI`fYgZCSR0834JMFwLtugcBuq6n4`-q_wY2abeJ<#JIxpY6Ai8=Jk+%fh3=#4nfUkl3Z)A@d97h7oh)Tc1k&u2M^++}_s2GY5oP4VH2ltzkIZJU<WwlGY^Zujp6JM?EiIs_@ZuSa~v*J)7f_5~aL*arXwDCA6=3SCWiC2~deYA~${2<6owuM&Tii}kN`wB2@tZ#J0)zN`%0VHB>htW+|H9>|$->!Lmn=6Bp;OMOL>JzbbxW<)!Ln!_euhAL{TYi?U_3e69#z&V}V4DWH`1rd@LggEqw=e4spyz?$o}o@0a`m=8(&3NvHX(50b4Vr-Yn4`CZzHjjR1tIKRM`S*+mCJ_o0TNHbFluR`?!4&V-SZ-2|b9&DK>$DD%p}6&!RH?#{*{A#>=c7J|bD!I~C&uSfz`B0@WV=?vO`YY%OzQdt}TQu6ho5Mn;rjHF3mFW9ondx&=%@WHSo<wq|T{Ur?4J(ka+)K0@C(M*&n^l(}EeB)|#KJuAF#f|dTW<Q-too>^kD>J+ru{~R8>@_3U|^CGQ_n(W1KclTElzNUhVJ^5h&8PA0k7cE{<AJmjLmk3c6BZK&bwe2#(dw-aooEM+;fKA2RBrCv_RQkoKp7q}adQSQVqz&{#5dowHSEVAR0E}|$!YQnn#9I^W3Gd<UN;N;IU&bq*foa^LB=OP`U<!;S%LFI2GxUYfcgXQWNFL?qQnS{S!X(UpsqlvnQB$)BUMP$9({MfCvJ4Y<^`x{mtZDMV&LCL;`W8s^-?2Ie^%SmIwX$2?qV_~aQ=c>zDgSDbBCu!ZwM99-e=SXZ2wbZHsq!<~YV?@ojl3Ejff;dTrS5bnDNzmqbFp^lxTeHJK#3SIX^fq#sT)F5#+U@NgW5oeOBR+!o8cgK|3JkCj)zTjpO^N`H9%glo#8TVle4xs2+wpm+<-{dYB8op1{UveQ?GAEUN<~Ecn@rbX|$Dz^FxD1X}L;py!_*dZj|~<HA&%bBE?VyF3|HA(_DxPsUN1&9Dep?cyyVW<>WF;FHf><W}rWLVH204+Z?@iUg5LK7SQ?%Li^6+C~U2XL;$*B&{<?T4>&`<er`02K>2t!`2!A;q7?(4!TWMjrDPrGnXDy6Crz;%WN;?FFZtm>BPJ&w9z~6iQ#D?NFLwN+8bD08V|;M{sJ6w%^3U-7nIT%XiZg`36h}dKj<H$f(^PV|CS*oV3obM8WF@g9;`|f$DVaV3N_`%rW>8cC)f|oWjTZyJ!Ir)BRef^Mq!f)sc(al<hoOOE64t<|U#r$e_GH1&Um%B5I_SUzoeWmm6JRm+(>Tkihl`%<orf=c@X@01H!I&~=}Be`XdUMw6~#&NQFFe6<XDNqu79ck9N6L|YSmjTk8JVC$f0bnzeG>CXU1}tEQY_`KsEBCsn0U7?||A8(MgO6MK29;i@4cRC2jN&)>l%d56fXt2uMnOBmf$ckM)jYSQ03U)BER%bg{A}?5LTjCnW7_?Knm8FYJ21+(1eUo0K~BC&IGl1_8bM%*ql#+iDF+c<8+$xQn%yPJrjLHt~YB<GUnWtI*F7AIBF*X@UFx9DaVAGJ;~?vsbw5W8mhWpy&3?lW&I*9A@EV4T_f+F)&}v5@l0^4=jP#`73*97NoZXqnT_Z)6ij<A1gp@Y`zWk#iyIcz&L^eF7>yU?fd%ZnZfsFkwg`GMH##G^cxK?Ujv^Plktax46=DD^wt5?kp<UvygiKw!jQHF*#lOm5PrYRnlTYl6%DXj3r{P7FJT2{20d@Lx!2hIAK$OcTmiU1R?>N)^Y*)MGUm&tBKEO*HM6h(3eL%9b0^Sm^7q1kyC$W=f{V^s6#G6@4N3#-w_1V~V5RORVD`v2)*=6m9u4mD&$msJQ*iq>ihF@8bY>>{w`uN{fNy&lNvppnWDzdyQF5V2hThWbEPq`5LP~p(T(F9E+MGRN9RKiNFOHcw*ZjEF0xD($V8-<U*HyBFHB5yG#QQ?musvx#pNv$UzI=D|`gJI-y7Lo_t-m+(9p41YJ|Kdy{yn}5ZP?021K|H&G^Gw80nE6dqQK*kB~l5R6xJm)!qak+Vk)go<uPoefHChUo+16tusn?!gXHmL7kTag;8**No`yUzY<ly;EHkaPNJxIkd9WY$tG(Xg$@5&V;oQ-54}05#OC7C&T20*X6fTjH2BJJM*ax2ON;m{V7~U-(m|UzoYGE_+7ahNW`GYO7n=M$vm)1UfqGO`PVBxB}U|hfXCp3pb`suw`B^JrG!mS1X6INl{C%Vkw_g~!{-hpH&`IFRIuJ!0I<U2z91?d@<Z<$Kkq6i-gcFbBb!`R&WNr0r{)(_Dc1zP22!fQ%Qk}+bG2_C@^M!vaj1&CDGiz1@s(H45&LI~!?4<;M@z?6b&(2vr2&u+e6?kG?u=Bkku-s_yrW=Z9WZ4uyPwa?Y9nlN;<s|P9?E4x*rK`fhNt~7AlLpa1bB?<em1?||s)FTe4=d3|kAu!=yu{gy1kIDafrnC1`;eZRcd2;~AJ%DI{p11MCK+it>xi-OtQ0TDiPUNs68*0enH_L^kO>?cs1zVRPK!xf8YLg2F6jpZB5a9Nz$`kwxIAGgpV?xty*8Rc>30o@79RDWS#1>&BB<VKp@Evh0*QS)ioaZ7^dSzM*f}EHsKD69UhgvN89-%sttxtBCEkcMq5z{gD|C^cKDWtXaAV@*nY&HlAV&k|!6pkUtgI5rs={G-$cMsqkkOCWkNnjZI4!H94A=<{q7|qVT$7JPTrB9L43hmxvqapz}uQH4+B1Tl)CN!N{BI{cC`yzo=YJ#FTmW1X9swt*I8%OHBBC5X&SrrDC6bdI_Xe&B=XC2J=xr<-{T_S~(+OZl5774IXRZ^IjaSJN%uL~#~$smbTys<8lPAqbyaDeqhMUT{N-}DQqtlA~GBOUdh5>>{Lz$KKrpU=LLvSIRaHc?6_uR)Wo3taF7-SVUY>HnRC^6<6VuJZk&kyYTAF7wpnOXu0GG`u|u17=yZCo29O{uho_a$qp3S=BAG#1{7HlUW<Y#$mgk-`16TBp}U~mZeot89?_$I7?1gE`Vf<!`ch4G+CTqs;A<-1Hd*^ukBwmlbQUWg?#&y6UJGMN2&!(jaXfFfXp_suSW6P;_08<x9k5Ky>56TO!s0`1ScKsK#g}M-g1UVO^ltB21`!zbOUfH2C$&e&JUp>%AbJO#n}*T)(hAT-}Wv#ps4B=5b^(W#3%L`kdqY>VAvPJZU!2PW0hPowHK2cgcg5+H*7eGrgFBL*iaS5eX6Lzr8n6YmPkVR>FcNq^}EKDW&!AM?e5$WmcbeSh@t+;$?lq|ajH=77!G;1%k_rQ!%7_x9_@&2P7Uru$||nO#sECvoQw}d@QaCqFyey;a*{Z3^vj<2fM5dmfTSGhLBJt)D6uOAHX-!@Mq23`z_)a<nomID#$Ce6nIL9&m^ZN8CM!w^{5pH0>UR$+DXf}7+vBiwj%BwWCihc7Pkr!mt&n3@)|4KwXMtz9WuQ(6b9}^&l6R6nmhM7*X>D~$Xedeg1O;{e5_x+_LaKQK{0oDg*5+N1fbuFH0AVm-TRROh*;=rVC8)2&vK;eD%JI)H*ic;dG=;9Vm;gfx9Yi04&dwrF;bs2$*DsrBvQL#XM6uvzWe3p2*6S}~^Q7CL-4|-vyCM)1sMv%>_lU4c)xg>a`g!K*dZ<t-atPIBL2YlOL^e{8W{eN&uC`24<einFcBdRmAT+T5^aykzug_W)B(DxUa|DW5DLqHfPN=8@5Q-3<!al@<BU~=SgTHVMs2O=Yo@~PuewfFHn$SS?oGTt%@j73=5fQv9#E??Tlv0Yca;Lo=5khP=gWU5K$_$SK^#i&CaI05Q)&Qb*dv`P9BbYKN`h(nFGPA!{S-n5KaRs)P!5F_+Q&wezoAq9NQj(x5?Ao9vYZI}t8w~^EVp=wyni~v*r$k}%!-siM)|4cJUUj1u#x_4p3X+?+MA&IjBcJ(!Lc$0JyqHtpxhhj}qa>=rT-8H~L97|(ZL*Q5dCOozI3!hU`?g*1TI%|WvM}CW7|*z}X2mib<9y7>(E2bBTdW$H8U<-^0L=^v>(LpSXX0IJ9!^Fkqwy$|h0d7A*mR_7Zx&{TJZKxH8PX^h7BH~ZjEoFvQ|<IEWAi8;5Ptj{_jzM3TVqrI;C_#*uV1qCta+AIH_JJoG`-l)JD7qn&(D{w>XvOv=2*(ctbnHFl%+L@3z3nCIWj%yNHLgVQJFe^o(R#k6f+t<ZWy^`NBG>}%J-b?=8}2)?aLNnH{N#dn~bh~`8{+7d6un-W`^meiD5wKnyBi?P3|*sv*UF#dOzq~bocKpA9See4x@~_kyXBg&e>xH-j@!#OO5a~d~a7yRM0Sj&o2LYqdp1uJ@@Y(WY>oOoI7uLshH4YWHhz#;Nw6-AR>%*e?4r|q*YKhtxXsgpuIRaI37G+l;%xY$uBOmL;0M<;F<*xJSG`*B+`l*F``Vvb3wBifw-{XK(*q+;D`wmJ`ykzppZ10bBbupso7A7KqB(MqjB<pWL8+kLve6EB;8DF6R{KGVycH?@7Rj&9CRP`1A)0EzysH)wICWmV6ZqDY@Z8{d&Q4%HjnLJyEn$xiz`;0yC2bzt|J`TckX<%@11qjElGYq^6$&z|98vAZF_PuqkXX{g+lR-B*8-ei|@H(=lZ#w+Umv;{CtEin}6<qYmdC_jd!&F+Azik_ocsu%grC5ZnIqXT@w0;66&*z`u*Hn_Q#K%rN58w$?bmYUWB|OE4iI|M;CS5xoZdCgD)eyzjt2Ww_$!~=&vi8|9NDO?%qb{AVYSrACx7V4}{G7{=a2=@8{&hfBT$+&+abc^QTcp`Q2|_duy*h2iYAfj1QgJ<Acl2<w7UfUF_A6@pa|OZLwv?-}ac>t*@>_2%|29?L_JiBkbOO4>^89qRG+wJ?`zWhmRy;9la3`7e?ItqW5;|mmJ&9ogvdjLN-6kj?OJxPVm8h-p#J#!dbGx%&GG-p|mndP8g*WrWB@>24W<XW+N1$3X9$A>#@Z;sC##xn2T_tT%<G%7J&|z>A}PS3`hp3e1xe1QwF>j)&)F3S%3sgFc{pxx&7F{AHT*nb8a|NNVRcCMq)+L|B8Mf14;neAtuILtk}igMO7}Pv<3~FTa6`QAX#9Vd{ik+Yy)U7mNLoMHY#?~MzjryVPF~{suPB3BsdBS6DlM^3h-$#@^N0l7;H2_0|gBfDix(*xBy}9T2n)na4sKZNm(YH2on>lq*KzFmXZ!8l(o^ZQ87{KLisa0_P^Z@%606qr~P(zjv3RIt&k}|o|u%ZU-$W<G)U*NDUi$T*mEf#V=(T!+))(=2O08<a-F;!gAXZS*OE$1CH5M=-H!Mw5mP(n>>!zwWP_2Kv@fF;m1$**RV0xyhznKijmtXNM#cTX5XS^Ffk{Zn2b2UTpaF~$QUHpMGz7}Ak#GPBCIK)PVWSw3lM0+5#G^rh2Trg-^7?1P382A|GJ**Q3Mzo$0Rj^0DB)l*A591+gGmMiObl?$2L~tf(M(j(bZGh`6rqj8_@NQ{4iilWUb~fUGs4Npn0$mzFdi3pe2{=VnGcM|L!$zw6Y5|roRc6N56^}sWKx3Z*i6s>Z7z7wv*G?bFd!NpoRH84Wa0thSbR{Na56wR83-q!whS*B!gT!Rf=qYwMuUVMg@y-6L&0EblafFkjKEDyOss>%G%-O<t~tnLf=L7kkVGARidTn5=cnF*-CoC&114`(M>)UV!vH&I(*cR96ZtYn-G1sg9F9p6MoZ3FDeg~SFWlIa1}M}Lz+LvQa&peFwN4skL>-e%hV+`a9u02o*9aqQ=JkcW@Re7-ZGFDX{banPd)w;%qIyScEUC|W%k1J~rLe-7fprSM_cXG^F1^t;SgdTMGGsY3CMEKJS~j}U>dma8vo$$1H0()m-*&&)8V2^0Y*yL9c-#*MrVTuxo1t@D-v0jRtq(uC^zS{WO0jT3AC}Diae=2ua4t@;xjmqd<b~}O<BHWogQVfEFJ%H9<x1!K@!6Ut2sE$6C~x;+UmA$J3vj!v`rai58i2ge_xbB<ZVv%T=%fyqG&-Lu69(*RLZQG(EQ8YOt&??K-B(OjoO>npGtv#r<2HoXjoaO;&U=|iAK3^#>wd30LzNOLU;56i?#&Gp(*UN5$->lOnkEhu-By3B&mSLsmh~(K->cN<(Azqx7fOtyaM`+(PY8&u!~v;tI8+A3;dCS>IZ3LZ6&j&Q(9poW2CSKss0PhY!2$#cf9U^!VuC_K0>VW(CK|>b!AQ_h@_#W(a*}%^oQu4cPwU^fjpC+{u}U!llW`;p#VtGj%+9n>J3q`1%28N(W2)qB>xgOM?eS9cM6z&|p)3q#u^>!kX}{;{t)<*8;)JagU$dC7y-rG~cD?qtfyjrM8KvJQh{OzIp-YUqm=lCOT~(@qcwBH_mii^drG6z=QH+J=W3A?;9jGaVE@pA@#abxzBG_dDadBCkm}p6pTnvRqltQ&)+t@i==O|tB#~^IZ`pq;tsq-GUf6ZZZx@}uz%C7qw-Je|cUOVc86p;PsXnt(h5XN=xAynyKdkaZSStm4obf=G5ip(E31EqJ4;|E02`Ed~ria{p*d>FqzmYJPVM(JoG(#13~cVZ(7cVvV;k4QRI=cFdIr9!CxI*jT6ha1A?km2x9lvPj@(ln)tIaRenFFp(uVj&I9kxG;qnmie1N>iU1qb#85R0G2Bg+HTKjh1QYSBzrL7{x9NiM_Pq2Fp^(oWFECCtcPdME$E=yVn(?Kq{kWbD0;_q2EoSTuGE-2~j$)h{~E4NN4#6K^jk`&UsD@<*EKe!@*=an2_JS<~2*Er9>Tk`mfnrm_><ePKcWBp~a#RL6xYdqZ(^sTuh6GbVfW#RTf4W=4zpk$Fwvn6bd!gX;ejB7M~H6)BXy>O7ZA!hqdB0H5lsiG&W?Cc-TlqN^wb9QYCGuObdN#gQbIra(bz>LpwV3>WH*6!b~z0%r#O;y1hD5N1SG7r==t3SoBFzpsCYmeke>y8kF?XQ63aXYcO~!%97@Xr!3Ee&9b;zQ5XAttErwfL}HXib$V<h7HS?UG39tLoQu9P_Cj|q|G5|?FZ3tnzjTfsSE`5j;NxBXelbe<*74h=V93o9&%JlQu!9eFqBC#^fBEf;x5wU>aOV^M{xt-@xHO@>YAAfb@Ozs_FO5en>Y_2wY#{Z_k%wWX$3<%)o(pPfh~)4+2pO)7yrL;700a&&_{q{+zQ?vO#tat@7$(;jJHqGxptj4$kUKi~8pGYzmi!(|Zr?Ke*Ie`bOi5#GSIVRgmeQCa=}088QLkgT?2^5?eMtJcvKzmP>e@jUjn?r_y<nTS`ED!F$8!@>r}_~i7*sGt*f32L7%m(nCJUwvm6KRx=Qg;p3}~JQ30RyNJ2?SO66oSH{aXHJ1aq=tA15+^C>SKxZ3QeWBQfC=GF~XwNw8nIDL6W8mJ;`sioyknRoDoQb|3nA3uP9aj*JqM%F+ay%_a~Hs?%D82D15GW$E3StYU^Jrvu_bWE7Wmc_{O!G+-Z<Mxx2DViAl=+;v@57!wg`FgjtBbwPz~Xsi#!=48_Nj7~-@#yBdsm5-4Mi3rI@s8SMQq0mQ1#Dm0Au2?$yz<{`5B6g2z1$)I*6>?ctgUy9g2!FBn*_SuQjk`J;!F7+7=kv?}LBc;4O^OE(E@1fCp~I!(0)___>YPvTe&7%!wrnb@vgQZMiu*q|ohL;^=8WBrM5=IV1euPR<H^a1IjM>fO^z>VZaOZ)_Ati&^7(V#4d)vto@w+%8UXm+=4<iwgRM9J{h(4z*q6)y4`IuA(|^r0%9XESZ&SmbufOKq_E<+LmkTkn!dG{v3}C7-U9{t`O1?k{7s3lHc2M`TJRDOQ--*7;f0rjI`e}n6eHqGCxsSIc*pEp{KIzf1i>%J8ca|zQy4zL$%%mLL=iX?Fmlyf+LeVk=W0H}vxqK)Use0JC&jPt`7jgC*DbOssQh?Dh8DwkY!S+Ecx3?U<t6R09iC|2pVf+_6>$8Noh)p)gqVK*{{?-RUAr~434vI=_TE1~b%El(RMFbeANz8FY$zY0r2BM@_#N>(MRx#R9WphMH({xdmh31O<%yn63YG$KdD2N6%G5mHh$RN4Rk^}_N)Yd2$>?2K}%g4itVAO{%imo4Jv&gv?eH>_}rScU_hGI(v1kzB}#-!MxE97^H=4HcZHSQ%}VT3R4?k5CSrM}(wJU5;gG*qx4AtA%%!UTjSxeT3%4+O>s0^%=yrysWZ;kP)wC>AqBnkKYdY?`c6c_<<=kvUnV6}*;yxLUV8SGHkVj@xhRNYXSp?zmj?qk4f<wZmcG)?LZU+N)x*dA*|)5;-(ddG#$1{=ahsH+~wUMPj;fF}cl(->525(mzJ7#q!NB$IPr@=J$yHbC}Ua`<guNI4amlUyDUrET*IuNFZub6VrW0ZeljVTCV<$OdWyNhy}B7R8{ghDfvXG(c!l4biA=nPJ@Aq!Rk)3T#Sn;1WExC8~^|!iV78J5fSRLL?T{ne349yd0G^+aF>OqVqUe%qLwG>GwQg0r1#Ikm+jg`=x#fHf5&Eq(*17S-qqD#cI~t-W(Y$IJ%)o;a1qUEV(jE(TIAbpuPL)I%giv@#oqN%Q0U{KJf4;&b*dn(uiYA6uVPNUEwF&v0bN40Gs4JbQKpPi3ZpQ$ROKrgQ_V({vH6&ETyPM%sw6m=%=v#t%4BwVrI+3O_4hh!D4CtLt4eNX#{?qVd!t4VvRbGl*yyzy0RR91lRy9*ASe_G#PMi2nk8AB>H`GANYo3EB-B7Lny7e;f*ELxGQhw90E`F%1OSR$=|I6m)@58@aE|e?Yzic{6tCHA`#3a%)CaUmm@!=4n4eEFnOk+z3TaAS;NIHol}F$@|K2T^bQ^|@5@4#+VQ<IVvt8`6wp5Ox+JXk6NC<8|JHitf(T~5qGQ@A^Y!QCR4Iun>Txp`Hi~<~dOkT}>#FSi!ksW=9$J{tVRnCoLe9=9RIsT(q4H4+Z0mPUpyP>tu-*!&l0uz2LZO?sl@^&eV8^MJqlfL^*njzJ!Mk`3(tlZZ+T4R#e(L->NKoaR|j^rSMJ~fY~;s=z%TaXhpOC#hef~H#)MYumWqp+y@0MSv?D<n)#sG|TCdZ>ZyE0Xv0^xQ{fMo9e~Z~xItNFkIF>$Zc8{DMIsTu-;h7%sM$cv)Ee0KxI?f0d{Z<lHUV2YrgdOD924v-|T68#0&djv?_3#xpd{P;1imvQd@?lP@Ec){dTaj>Y@89mCe&`!@JmlL$VORcY!uK08hPWWn$DM|gi)MbF5rVLkX4-0lnR;Z!XxZ!t?^&1}b0X%j@ODpD|a>wS?BvIx^C1k(*lFx>5m2-YJYV4E@*HgeuTf?)G^%EmY%8L-3(K7kRc7s^<KlFd^Z`>?i69SeY=%qwFU8i!18RoJFqIJaj5RbZM)2vAOpfK!(1#BrTWRi}WiuWwyB1mBQimmz)=|9z%8D{X-mBr(XQBYT`3{PU-%bJB5sPHDh;HZE>|C~+7R`H0J7&=zF5R%N21myS2r`V-UKg5-r1xmy^?S-**vnMKs-4FlUj6<*VP349hpKInGnY<s9W<~(g?o5p4!#LIHp5}4q0j#4$uz4>ma1$YpG9c)O%mb43Lum3MT7b$~AC>c>Evrs<ipe({nNWIgE1c5jH(7AkV4=IAv={=i^9G=o_-GlE8$IC6#lc9MhPZL|2@7>4BW@YO7IAOgg$dcUtJ#c<d%Z_d`7sAP>M&150PWiwYoz>>82&VWM!&es`ua!u{1IcT0sX?)AvP%_@O4HEXB%rcYkK9X$9FCkdLloo>L}owqZ`zuI1y??%?*(W9Ojv503#fYSB<QujnHyqWMK|MQ3*iq*Q*hNlAPf?-MJW!6T;(G{;ZfBQL2@_R#K)=Szf8lKE2U7(1Rqe7(msAS;iM!d^Ts})r+jEdH|(T<1DT|$mqz@LWpMM#3Ik3{l>8<>csk8JTp39TWd!DGzJjFn3(uQWvJKZIKAb{6h8X+61%%2pUkzXhMVqwnpwmHZvi=_E`Kzv}hO#-HjTvT)(ALGE-1y!DQyzp)qcG?SDrFIYgQG6*vD6qIVXW<vqt-$zk-nSHX)v?r(WYw`4fJU4`J&~DnK4kiNjBz?pF{2OQgn2W6_UETooRSDA!7f<egO)olPmZQ&w(=<z{qI2&hQ~(+q8ocXTWS#Y<l+=G6l6G;F1v7u2f2{)Kyx*0|q4uf0eTT#lVy{ckxT*A@vYdE_4m3Duy9-Xc^+RlgKbZ(>$I2_%s5-tYajvV@V82Add&HY)~->yxmSe)DaUxT?(wvp9|H9-)0|8UnDNu!oh3v;cFzIS|H$FFu~w+)+oOQcO}G~6M~4s0dnnllwKI);1Ox1vr80&141Cz7CeUje17Lt6K9Cd#>OlDv&x}2%8-8(ZWDrfrE=@V(`1qIDfg~L9?Y4pXpFQPni0yXu2_}Qidg;9zvLKQH1-}{9PTW6YA8UKi~pza9Tnmfc(|tsv#B>Eof-?+nS@t`9W5?wLu)z@8quOgS21inQN_hK;5oi9d_quhzxiuY6IAlhEA&SsR_knZM|eR5t<=p8Li?3tjV2qKD{^FLYva+Q5jlCB^+ZHf1s?yGzyi9v&8wY1@(AO$znH$_xgb)vm10N4DHj%RZ8RVZsW2(Ycnm`x31}JQ`YFL1BLyK9=f}?1Qe9Z*k;9-__5X|n7jG~WmWPNXcffoqm{<NvaR@BQFOO1K>(tO8r(R?y@;W9x(Kj>+stA5UVDjb(LK|L#fs|iQClBkD{$p0=hU_mqcGXtWHFbMsG9Jm7ebiUCk$Y2a?EDfLbH0nlp1WnkWwrnE*dvy~aCU{G(32ue?bFpE?kW&3><l^Kcy(%1oX<9!vYUrr#3p{~_4-A;TY*V1*4S6z`cODdp!cup0sK6$V5gHB>BUYRQrAx%LYk<{$r&R3VXw<hK5h~}5B;iX29&9`s-jUiVz7!Ila_HH_fJQ@K<6PZ5s$r^Le8-av_pa{r(J5=5=e6stMJ{`4ROqp1(evxfKckXLPzSLgsXRgYmET-HE9&*#pjV!0GlLW^O<a=W93<IF<_PEI#5}@zKHUm10Gzf6x=yo9BMSK9ngSexyk-A?5hJf%{L~yxrAC+e`oJ;KMio8QU~K4M2Mog2RxD1XToIX<{66R_lVDC-h)LtRS~3Qr9?|raF!KA97QZx#d<vhR(&kGlgRDSP{am(W%eHE6^!28PCwwkf-cQ401oA<@qdgVpjgEobtpmDXqnGkdu3=Frj(6r?NvB?gc!UkfKZU@O*T$VvYh(;O$|%sQv;#0oi<VUgj&L6b3ICEtV0cu0xqU@wec%tFVW4dC8bJ*%OH|)x;0!aTK+Y4qbfMy@$>%@Dj72g4;`V~luAbHAk3N)g~cR%_;*q~Fl5;j<_UA{YH1(9pO)xNFeBX#N+WOgun-T)=>9=o36MVC3Wky=#b%+BLH4U?8ulnxTs(WQwg4N3w<snwsbh+BK6~8l&zyIp4oSQZF@tk-B}W>54F*Rv3<3fpB{XFMR>+W}Zkd)TDvpTgy7<ln96_Lvj#V>Zh<w0j5bH%y#)AWxP`_WKi%IAYz!|7?2(-8bPCtw_RDXrVJeVef+v;g$g7?*JL8#?A@=1YYZ!W;_;zuZ~LWboHJ%~*!hl4*c1!F=O2K)4+goL$+M9Mfk&RNboh`X@EYd@W4Ahr<L0F=Qz{0Tinj1V98gv^pTj<yaw@9I+UMpZ8uM1hYRG^Jt9;KS#~ogCSWe=TPs6<~BX<QOIeu%9fY3snRF4Z5&j7u2aZ9-AUqo2CVg=$IV%Bp*-+Bf)UO8TPEM`JYC>vmlU})*>ano@2IB56l!{M4R4T0!}M}!61r68(Ag<*2YhRh;?Duud49eL(1M5@|&0~g%%?`imLmq@B_{rrpD$S8T*(Hns*HEGw|eS`atMR>WwUrFiUfXXd3hm>b(DEH<K(i;8W4>cc*>KoI-cVNP8mhXa&_Y9Uh8QtoF1TmlC}di5F-{N+wuC)r%mOZW*N80lU-me<`9QB&pY5CGA1RC($0;C^iwyoVhSZYGo6^SpHu+_jeTxdL6p#;X+qPFtgZ}xa?+E4&*oS8Mi-A)!?imMdq4{x9^<s(SAg|WNsCiTW!-rJ$ml2;m4t#oE#p=gf(Ym%P8=>1+7V6;gbE{#OzI@P-4XU35n4jgg80HSlBIj34M=cuK(63FF-v%l7PF6ktkvL&(G5(CB&aCjH&1><jqFS;M6tTSL|Y9BlOqzD4_jfnXa8zm8V+<T?I2aNPt-(k>KfKnqD^Qy+wfmRe-gO!XXads}$@)>JH_%YNa=EOn$EB6qcIuRGH`I^&OsN6LqOFZD(4gp#JGzl>d{}Hs>okOI>_2Ech`JD0j#}&aS33kqZYUS7q5!rP}rO|EX7Ag7)d<EDHe?0Whvj8!n!D887<-8ihq9l7O?ipjDxkjKi!E)3^?1txeYb%UV_KEBHn(d@!MJqoczTnl&8N@dKE=5%-hRW`TgU5j8>^#ErI~K9nGfR?rcicN<wONzhpRLGcmdE<?6k<G6}C?brgb$;{plBYI*>XpNsIVu*f_m7)Td6ex|BcwT=>DE$q)7&G2;5hwQcR}O_6zkzB<BMsH|@Dsmn;K;i*UsP{(C=a*v<M4^kD@IajM&Sw~J{gqxxm`umId!Z>Bcn-+Z6ghq`u1O$rY-9^?Rs@xjrA9kd0hI?sKA!3mO&6sbnvKyBrHDMGHHprME*trX_<OJZlf#g`VhaBUmZk0n%43+6gw5CTFXjFM4@8#l-$8aHzfTNkBslmby$3$8M1g#Ikvd75|PHSfpciAYfT_XEFjW)NnzXc+F5a@K=M26z}XH76<mMxcZdZX;4NCuDpFS5YxiD_YikM5QifK+m}{M_qPoS_61~H$aI(;#IXjXK*d2JzlOtohZORtWehWFs%t!Lu=Dny(Ox2w4jnSHTdA~OV|K{vrsFGx_7K?~)!2|hO&nlsUAlV}wmRrddS-dGjX*PiciPJ#lkIx`k5>XcW26G~n^V&R->c_20lPO4YZ-<8>7f=)PpSzd+>sZmWG2)qPV!(6agd_@q&5)$PNw9k&*p=BsF0|}(p%;<_B7k!}Ya8x5F2>Zdq|eOUo_9(^lCOLzCZcEmyG7joGiVb*1&~DPKX_@uUZIBl$TS0~RErTqqlrGa$61>P6(#ULt2SED&mseps*KekCeGJuW68{D%9|t@#abo9@FPB8#g0U;m5^qhM<+<{KxxTgrlu^%!3laWLM*vI+|Jg_rMTEg03fkc$Lk^7aV%0o#zF)*m_D=p8~6|DMP25@ggyWF!!zOX(sDj;WuW>jska?Dcat3FDbt4CW6+SJD06vuR7K<Q0B@y*B;D44tneYRf&zihlWv|r(8xSMP(@&FRTyCJ?MK}%&aW~*Yn~#JtSds1(YyuQ$`QIG^yN~cqx0C1@qoSXs{a%(wEQ@>D3nm!omvYxt{wQ7zMeb77(`$h8j~2!AK5T{SARX$&F@>=V<f@EU+<V6QdFD)fA=A#s>=_2+c#(?-p7z_QH5X6zlwKe&g%1TPkw>`P?5E<VwI#{`wdUHM!@9U7U7=KyAW*n+QB)y#caVX_gv{pU5;CMrc1g}DGiz<h?c$|<Fyk?hcUBWo%;t1-B0F1E@hLS6a`@dk+q?IR4|jgUJz<uZAK<bT@kkC#m*SL)C=RRo@ScpFQ3fGI#qdYbZ^ZPFzhU72o>!nY{U6^<obj>SXGn-QsaUF%ftX=GP>)Wn_X<Q%c;JcrY>)Oj`<Ff2V5;5=Ncxzdm&3PoIR`U$+@lvH;V&;2zb~v!^!q9?qs%|-ZMS9Ca*G97K`b>onN!+40ydl1Y-q8w3trgNW?WHv(!unih=AkzW|MgicXpBu@}lzRB8cK2TS}>Jm9!lVf>s~3CfE2$e=>9njV%~U<_?iItsuLDkC{3>!;J!B2j~E2L7yAr*@FgD+JRsckf3g_^9>`d-ZM{-<zyc-^4zjxGP1CZh1&=0Ep%GVeN37P_K%DN_<NY^6qACQ!vS!$sA?aj@=~suMf707>@5B<cDcnKsLlYBrt<X5uYRwBZAz?G}n31LYWOnz(c6fo#x9di)3~S20EBRU8ERrr)=N%I#7Wg7K_C*FiTt$*5>bXLavdrj+CdhTZ%cR(%e1;>y|JynT|?R@KBWAh^1MM8FJRRq+sxzuJt+!S-OU_p!$`SY=EH#dS5;3I6)>|M9iL>88>ossZ({wQUcKf<I~oYn1WPy9wDC|*j(MghZ0?=wyk&n*9-6~>@pg4M=IVA5r`p8KLBH}Mks&O2$*!rGFx?P7<^fSH-^Mq%*kg&dp$}GOpeqGn#n@89zHXt(>0^tY8_Vj0==t12?>DU267!v3Jmcv6=0Qq&whWIh_3`I^2>RGBXTUnkqM#9+_YEyde*rC%L`ysvN!K#=7%!BI;;W1s`!nDE{=6+yciz94ZY;$w@Lp=0*Cm4e5vJ#{wkCz8Ivylp=+EGeI~H(RUQK^@r+*zL~iA5gF2#xs|ekZKZv2*5v>=47~PL(C(D-b&s**h0u2nV`2c%DCmcnEB?rFUML>%hJYr3S3-6;;!CiZ?Gbj-$%k@@ucBZdXLI!6J0y303?X`pnJkVasE&<d~=4fh3#dVjT%dskly#`6#a6n{^+C)cXM4b*D#84S0Tp4nII4tc0Pz9gcUJGNl!F<8UTjsUB$%H^(6a)?&{Z3*TU=WCkBb;Cu{I-Yx(VhdUxG;2;gK05xWd<0jH4@54T9RO6U^Z4Y_=DYTtKE!uD-Sk}F}4o9TzB60)bg@BS-Ew}twr5wxRpN&+zkSbOdh&YrS@=3(h?v@LbHNEN;VRyS))F8oagRzbC4pO_#$BhVm+d2BM`*%9kQA{Yq|Vb?<I|~<AP+9m+t-fVU}$N`E*)l19FF=X3+$L*64(N1S8|&`<*$g;9u83ofxz__9fLx#~h=SOLb?^tYs%<fNri13vzQs3RUc`j&74tayCa}AKXbXh<;@~E>qIxHAHjuqva2%MPkWhjG}@QA?3E%+9UoILe@77bknCw5?M~3<w_C-`4o!C(6WZm1%*+jaS+n77D0!RB#P&d-pDMHMCSo=1+5Thn<2}MNlLHF#OkGJ1M;3KGS<v<tJ@a_q6`JmCMLdj8pRV!=?@ZR&(UcMYbT7#8V}20B-KlHMD&4FPfaWQk@5q*<oaA5Ud>aNx-Nf$6PgtZi9M_@wE$h1pvn6h_JiENSUyK^V+N;u1z|VdS^{-!lNB$j`nG9f5m=DG;8f-^4u7+8BE1vQ`_=+6-aLg4SN&9^!EF5W1!LSBd2|3|h^G2wi#QG0rn~SZqA)N@b#=VSWkY0irj<I$I<g@fb5gmlK*&^*!<!s2f@WDBT<hUV!d+i0ww$e+Cg$UY^|WRAJO=ln3Vh|Q<b58_wVgE@JBWghJU0~}J5Z^36gb;s+wRAI+yiT0WnmcOWZQbiX_dm}{??cLRD85Fx3#2I?;_^2a7V;k5tAyd?a`^nMbf|RfqPfP3A6FNtlzI!j5x|`N}1v2;-damfrM=wz#|ExpmJ^)&2w|1IJp|4azL=NL!<e5Q3XNsQG02QG-$efT!W8iTcu?+@xfNCT0C49kJlwh4V)1ktRH5S@si>73B?`SdUE*>=n9^^Th`rDa2=Cw*FXPI@8oZBDt({f!uW|NB5XaqG^iqtBpQg3<&lM%t2m1>-Yh*hzjNdKoF75P)jN+%gUT<zxeRyFbKfYM+2hj+KnAO9UM0{D5k4FCmjwAXBJI~Y#JBRJ*Pw#gzmbEtcL65sjD3aH(r8if0_4MKi+fvRf&0wiA~)8?cwdh7*<g1Z87^M<W4`mu^Lnr<*|aLTf3J#5%E2cR!dV?In{m<|1AIk`TZK&tf*w!}wj2UMMlbg=v~9v9vFc!kCgUGrY*Ocjzjf6I)Zk#y8syS&gEQ`sb@akly*$m#ckk{j?+5sE!;D}yGM)`;Of1%cbroy2ShMi3xgQhm_iY*=EA}Fac?G(6s+iPlG|n%6`XLAZlvVF@4|}+#$Z0&v$P#%8*VgcG@1E5t7o9!(YdV)|<DwT}CMZ-JbD$Dr;JE$5h{p6=`|M+Bsbd-#C5wF0!9I@M>we#v8xfWIsC%ej%-0FjLgWh|`yjeKEwato!c8imA+ROI_j{`)yfPprpD#cfEb~4!$gMK7P|CHHCVhQ9SV*{jYod;qjvcneBbwayV*4A=6H0@Y-~8~1gz2_l`bCPauJ*xzb6s5n5BW#TvXu{uu}ppdkZ-vlD^cGrg|k5oFIJaLDq4ltE1OK2OguJqdW<*jdJK5SVBXVM+$GV^tRhjj4}fblSt;@*ajMm=54y%m7j0}=UHJ<Y4JuGKGDsaFqFY6n3p5qDB$*8f*TJp<Jk~MHCJC3+;0i8ca#%&+3t21UP2hPUqbN)Yo#2K1m$G8biFH1uD(%t4i_~YA4oV}gbRWLVT@{jUVo0Z)y^=?yQbn7Y+7FwhwM_v?5CJ4@;ccsE&z}cmrAP`kg&liU|2W?|7LHrzpkggTk3AA15k(5;J7i8GBE<4Znlwe4WMO(0h-jQbYV9_f?&vE3G{-ldo^I1hylaQR6L>3{o|$+U9paiI(m>@Do^_e{FM}6%IRL@W3pmauIg>Cp)(ndxbpraF;&OwtrY^4W4Q-x4cXD-B;V+l=UAto21#S6{>J9Ktokb%uBME_B@sxYWG=yBXQW_4a(2E)KWM?SCnH<{Y9C*viz!72x{-e>t>jNzay^fni85~>=BMe$Ihz7sh4}b2XKW|3KteH2oL0ebdAO&ETT*hQ*0BqlR8bnz_%0x38kM}nkVgOq-=FMF5+{`k=P6i-n{qoS#9vF7;RIWrNR9NRzT9tKpkbubc77)qrs8e~$d?>RRx*3E=LRf(}W>uYoU(8n0Dkh<pD%+Ag{0WRw=^;Voj+=~25@o>v<Xn=^CPL5~$9+`v)3){~F|H$*>sjbVTC0|(UXW&r|1WXyb&v&~V47rHia#uIk&kjpeUqHHt^`u>O6WPXGQNRWNhW#kSLdBWPf0To8I&lB1iunl1`2!a!nkY2TUDQ+?^I1gnkCb`5x;jkl}_lfO7+6|ra0LOdBR6pb-&!G!%k|?N>S96_)w;GEfERJ6mepWGwM<`<8e9u^gU#LKV7LKxKWj^6x=4xaJp+1Xp08_8A4*=Pg4L5rh*l0EEvZA9Igs5t8VH&jZ&15$kevsU!r1mYdXogw?>Ra1IG+lePugXFZ%_SSZ-f6Bp)LzQ?Il&+#t!1jwS@B=^ZujI!IhT$ms3o#b1q9Mh*eJS3QO-uX^O{;U+7n@?}co^G_pMGxTvqX?}=(N(8wrLr5taq8nw{p%N_#`f(-ys2J}ADbhGl+^tnX=fpM8gL(S1#^`pD3FeF-!>R1Ng_m!o4#<tGfoe*F(3qz-S;m_Z+E!)sy%|VoX&!cHIKN|{V8tH2o6z*QXlWmgCYivxZwa>nBd>aTa19|3xVAi2B=6fPr#~A~gtaf$CW%Hk2E92mETDIt@l=3HP5>XQXf)_IcBSC<kpUh*B;I>BtY>A%&pNgxY`LZUl1O;#TgMtd{UkUW>lV-WH?US3y%;Lqv07O^0;Zr8#wP@<skuY-;t>7FYYgYSKBwEpMII}ne5N?qO+j|Hvc<s#C#(I^TJUo~nAN+^03Pj!gX0Q9;U$iE<*J647w#jF?#YLPOqUJ+tN8>6#1}*ouF*O*_(B~9sWLR$b@H(K8}43aKAUJ33=*6kgFf=l>=Tc2%xdrQ<c5-_yudei<8BybE#{cq4ORirENS}MbhGE!*0!(!_@GI}<`~A#?n6ufJ=bxoSRvsL$B!#6$~|)C%62^xeayd(fyeTTn?N5$%T-irMvsqNWI5Qa*E1b9A6KJG?1EEKW$D#o;WS#e3!hy0#@C77G1n2+KEdA?M);tVzWCaD-6d8emb+N^G3mqX6MK*B(Z-njz{6OoXSKBH|LxZ1ZI2M=DA3WiRs~OePF6l{BhGmMow<-2bm(ds5*xWt3#l+lV@LwjsfgFxNm(a~2~O-I?g*MZ&Zh{!WD@^T9b=OHZ~FekILG^Ge<Az^%g_n$kCiw{k3et-`JW43vcZ!cEU)2CElKHGc#7v_?qrL<lbM)lV|K*xb9Pki*YWg~uGOYR%L*HO!G+Y3q&L+X)C3X;N|FdiO1#SKu7o#{G3`O0<fWM6RW6GPQSsWZ_%P4oLN}IXWLt3z6?ql`7n!3vF7gg4!b5S!LD61Cfi?_tU$A?-PLFtz5_0q^ec+te-hkue%<kqLP;%_Tz=L03;A^14!Wm)8F%wP$fdO(NW9D27n<rH=mISVChqBKK6|oYddZ+RM?D>;a_>{W2EX`+&h=TYMV>ov4j;|nju2;`>c8R=zQFmPZ(NAssV14OTxxy6u5+Rij%aEp2zhkazZ9Im?2YC`4F}ZAkRG{mUIV*WA5NGylS5~OFpeNS>uQ-t14dT}Y62qXtnB?*YuZyq;a<DC2jyNSHNJUFJ-2Z0JUwB@cx&0y~$eajJ`P8@yctBP0f?#Mg2!~?;4kqhY5|hSQmpPkXk4Xm^YD&Cd4l>E_JObc<e@3_gzzi<`GrUZh%`S%&@qA7QMiS-f-eS?%3L57DS2HO`Q{x4f35%$w?M3cIFXNeo(4b1DW!vmSq-HHs09j)fcLHb4Inqu*|Inh;>CoRZ_8hZ&Q|+_v3uiajBG-hm;o(}*YKX8#*_h{5@sjPGGdH=Bp0%k{3(`ZTXnJsv^;SnIm5~?p#s9>TW?~ZXla&V}U<gV)`jF7A4#atxIcZRArkrEJfjhKgk6iOG49%MQhk;-}gyoIOQJeA|{GP3R-(fku-+1fk(Hr`UWz<g)xU3L`GT9-{T-kpT^Y0|JvW|>r3Ox8DZrqz!nE+7Y@=NOmyk4W!1B|`A<v`bXcwF6GZYqRV5i@&a*L4b4`)#q1CrW|9?{D_|Ik!)k%mnpJ+dyDU{n#QT>&efdH;l!~Uc?ezhX9XzhemgyIOdc%f)2uAyh>4dG$8;6AOVrV$#ukAX)-IuN22OL(m;F)HI9332oIA)r6YJ*5^$XYjWS2reDF<{1<;8Kw%`ykw3$%|L$2yq*+Lg~#Dq@$LKDdzy%@k4ga+j{c|076>ztbv0N@F<UXSI0px4!Ntr^52UDA3@XRlx7rs={~G3c8ul?SSVopEH5Noq6rYYv}b9s~Ei+B@@Pf@1ra`-ccL8fG(<8WD(Ip&JB&kxlYCSy*0Jbj|NIrX49BC+zsCwZxx@KN@^`>J&`FR4xqo1PPOd6-i~RKP*L*(ge2Mc@vk0dh($HJY<$wZA#;K8-=~W8ukIG^b)9$)}>;muLjy2%_ZtM*5(KdfL3Nju|Wr|yOUskNSd_tC=a0_knk#SFxuyajF~BehoEpq&@@YdArfqrK&6Lq+ZOGiU$76vvPqDX81?jp=!N6o8S11NGZDyf0*z&(03Jx6KY>zP3{Z6;13M<q?(PH-jKli$s**}i0t_+%(a}b9h@pi%bee^p#S*kX=zugr<U<@{+-Q8BsLmaxK`A?Ww|MEq(qy-m<lTeC_+W|jP&>5UIRCtm4~euAx|j&uMlwU!uT%g*VY`fTq9aWUI9)Tth;jMw_&KC!9+K_WtBaFK$0wH;EVM}7)CCX$RC+hmSv-4|$lrn=YLq@QzXJ;sF`%2lYO?J^)3i}0t2iXxH*i!eh^I=H_G{@mTrnLr8e7ZV^2q!*)=@Zqb95y)pXz3a+0w_FEy~EdLV^qJr<kzl;-oEu&#HJQGuMcw#iLfo$ecdM`@_QIekxXUmY}Rwxw+{p)_cWVUPIfdRF}on)LUDY$>2ff9fr)xk<paGFNA`>0+@XhdG<dRvrckAZQk}gn=+k-0~tU;U~$4ckw$qea#9|{*Wz}A7qMF4ZNIEJsw0OnUl_%-<pVX`hf`K`Ug3<8WP=3!(7ob`Bjs_UG-M*o31Cn*3f991HTWuTfr{KqE1om#?aB<_eVLVZ%%!1=d3($f8TDQ3Nfrwd5V(sb<Gq%MIPbnCm!V3kBDomazMyz#wVb;A3aMGEi1AHaU}ahsGUYPZfSnem*P5~+{1V+OSkBOAN`1~3X&MwRHx!97%ucg%$H9*oWk3eY5-CU1RuGyY$2^QsRqQywS%=v86EOYPHQ(yOiI|Bb9-`%!2-mI6>uKo*`~mW=4Vf3*J+D9Nang`;qdY(=l16E>8<c6Giz2Q@zvqC(IR#rNvN1E7G!9HlY0{=R8Y)=R=t2Fq@3mn6FuIf;br-Q^eV{>}t`HE=zmO_w3nI84ck08fMtBl;HG1Y05lQf{1#wNEq2YMPX`^TjfHyz>n!NyqY|)Wp8!Ra(GMLfIJ)#fi=<6JnmI|h-0YzGWUf{%DOx>tTYTy%k6<aK{&{m=$->T;{6Ffa1ufsk5380_53+cNUvE^LZ*a>c`b5);S2RW1o!o_8PJcL84n0$5!{k$UKA~HX5viQO1vG}P!Z(eT@uZxOwYPU<7<yxHOLCx2Sxk9Uj+smkVE!W}_2_}=s9h3l~&!jgjat7Z#zO&lCCyfoh##1a59j!PICa}Ebb5!N2jZ(Q|*>e|za|D-)G2{CtBEw<3!>l31f{ZJ-l@mSc<8Q>MdWeoOVh^EX^fapu4dJ`Kk(t+%jTv2+DxRb_wSk+**gJZRRCj#R%n*hyk}<%Jd}7uKDhUj!HZl2j3^J{3B3+w|xjhWMteEHMdIEU^Fo!oHn)Q2p-(DpQpd|aZo2KOJ@+M`cu|hrc6Q>cf!l^cH-G3K$gvD<rTc=plwdN6kFtuV9H=ppLOYvuP8QKOkjHNQonSfG(N-e=K4~mroOHwUqh${{IMu+jWP<NbB!9H&Pz_A{L_yObeb6tFLR{xn9#T5^-QK#S<Zx^|@R@oVZh?6`?yQk-RYPs8C`55|-nHrU#sSdW@iPSY=Kv!rUCMAc#V_2(|I&Qvi{06Wd5|2Pps+{o1X8|k@y2{1Azbe<suL!6xo;6sy*O<O`cStR;a|g{t<0_JfVZvVxrd0wUAt{uy+F>kn$Z~{sK9@V>n;as_0>2K*I2&=g5Z|MV8|gJzY>ZZ3vEsoMc~Sx|2CnXE!n+HnOSh|BNjlY7Ni7N0XekN@2CNh5zcPd3!``(tkuLe@g4?hk5lw{Nf8sNiUts>I>m1#9!nFTmJg3;5y4c(ngq`Z3i0as@Ft{!fa55h1pYK`}%>+-%XeKY{BpvkX>#F-qgpug`&}99B9!ls-+I$Llp{if_*rm8lk}jDB4*&5vkumXRK&I;KYw0L=3vA;RmxQ^)Rx=?nWgv6^`JxVNqlNx2kHSDbA!BO}sGTQrac)4s@DaxDk5t`vwxC71*NqHpRZg|C;`{vn3~x)!wVpHc>hcG6KMm<U<9weMv(TLO47r_^hvSyYh$lS^X)y;ebOeEB<^>M})@VK+>jmWbFF(}*;)-w4%4(a<8S$-U9SsLz+<cFPU$<rg<)h`Q^@BR}cwDDpLILt;2b3<+;8T%;9V_ge7WCUmKDgNPp~yIDVyyrY+Y7vE@u~;0TDn<RByR;w;Bc>2VD}#2tHnM%uokd!^S(9L=?a<)K!&7?CtHX~7V2a$dsZaqvRLx=v6<VJ0a`#|8LI^sdc#jlp=cUX8=}?L8Nn6FN#m84(k=CJoRHZ}Dx;KKoUjOE+I@y7R0?hr@|~GyolB?;PHPBbmCc%q`rM}o9=mWMMKwF#m6hzmE4UvkMIwBSFpiYHsK{x;*{BG$r^uNiy=l&mROAjk8)EgI4RRV>Dw+@A;JkxF+Ei^=T!12@2hLDYW_a2LdI1SonJStMRgo<vFvPpY5!Um)-j-j1K=BMdI=u@0P7X=O4aFTLtw?9>h+#^q6*m4Y7!B<@5vza)$eoDSY_GUX#8pV-qQ_0d4|p_sH{^t2WmFfG-YPjg2VSXPA)mUSa)+U%3FMs;Rz>%|KKixAOBx+LUb85l9s)?|jDB_3b&oivciJ35dtxmeQzN(?VoPQfMc;#~K8N=qf|2%F@QaL&Q-H3QVAcSFUcDgkW06?BsAC)r1q5;FnFoBZ>;qhb!@?*5!5gr4{^>D`F<@#@7mwAYvi=E#r&d{JN6`!vTL&p3)Lfz0ET+V%@!=Mz7>Z)kC}u%GO={E**h~0m5RQp3x2!hSyY)32EJT$*OT;;cD_a)oLKn`y(fe>sd>|60Wov%4noYeNvTbf1rYb+RbMb}p0T$<R&v)U1D{?O)2sC2kuZM@hG*jYX5r_xkg9$$6Ppk)H68{0;5gys8A09c^)xY6RQ|pU`$}ladROG_jB(PqMC^Q$|4M2%8Thx4Kw~i)iOB4)I^SM}cYumA#pu>)p--&3x!%WjbX0tmPh&=Y^uwy0BPP{17h(0vJBf;yCB_#0(x4yc%Vu;;Rgmg6Wrysn9GO$On9OX&*C`Jb{F?Jjl`1PWZFOjrv6BdHgg(SQC?H7mX!$o)6E?JvUOQ>%PNlHUu*EcioE%j0GYi@<#O)jR4ARhlT@i$%X7(J2$5m>i@xer_*;wD!c0Rwa1gJ4CvvlI~(<c1GUL(20>tnH(isxnm2Kpq8)nr85Ii_oT8_f%TC|Jm|E7UFo@L$y-N@CiU{f>V7loiB3i-;*z&7Ow{kGdFNNFf&Ij^bZNbrD*Q5jrFDtKM<%wRb>{r;=I{01VSmQ2Wh`fii8rRLQj>owN&Qw!@xUs7&=9OWRReI9}LGck7SUz6*6cVfPs?hY_zoS>3qCG=9R8e;pH=qw#|WpvM{NSf!HIPkG5Jvq@K+W1snIz=X+D2Y0=RgjUAkaFM(p_`n7s~7HN{m+O6bGoFshVXi$veMzA3&P~2nSaSOU^0*di)bR3V)raBlq<CgDtrkTQ-_Q{gQi=pEs{UG*n%4tI`b-aBsf&&ZaJ-Go;8^SrE)ZJdZ$I!+OG7u@7l?lZO4lHFj!9*@0C-M>dxF9h+*W;qvIsyB@<KlJ^CxTcv`3Qm-86zl$9X7JqK%DUo!R)nxoQ5qP$uMtMHM@>TNQfma{H>ZPcO^PjnOk?gKdzoJKKyB`=RFSEYf2bdMjGWPfVen;Iv3qP0Y}BunAoH4_|fpsc6LuauY5v*V|xEaIx!m^nd&<_o+$B+4mUS93-l(uu&k+NOyU>0ZOcSg;lan&P%+1)VkVUd34}i3_rc?G!-6*<9tP=nhQm-vi7;+Z45wbyQx3;yG?~*Dyz)ln2p>lk?8^e!mS^3Nw_1Y#FcBUI_8OjC#Sxw$yXSy=_MQ|W;5nfD^^~B&-FkUS9c45hA4tMYU`gCe^nxM3g$Qv=o9{#PQ=xXY<boh;$Ghtjd5#fZ_~cQvdi};LHZ%=Ero)-T7=$yHmC`<}=;|ks`JE|#ydcAKLfvpYgqnKHK(WZXzn*CVXj1b50U_I4EA~roP{ULKB;|rIPU4`O5LkE$&>bU_De#iN%Ljto@C9@(xaC<nfbekQb(FZIpr0};sykdJjobIECHK>ppe`uv0T-?KZa-QV{KVy_49qvZsdmCg+r_TwsZopb=g&O(8}Xm9bA^y7`txSM*WmO@Vjv=<c6<$Sg695{)EE@V%iB{YBeQtHvpNCa=@g`53-qkk0S}>OOq$5-*Ey0G7()+-q=WXoFK~wg{@ubx8we~H1_L97VtZu-XCh`R%?^0+BPd5XFNGrg<o{CjNuFCHIf}KKc&qN3ja;G~Z;D3k7DYqW!Np7X-AOaEqimWW@oCZYL%&+r+0sI7aJbMm4O@F7b+r~WW?>Gu>js=*GSOXZYA^<sij*_gC|TvkWn#~xB#0*rN6$0L_PJk`tAgd8;gl~r6&eSUZF{<c-r5xOv-YisTv`1eLI!>x--|{n`t)&-P#R_4nSu>1fw@7;GDJY@p~=pDB0PgDpdTi-P=cbY#++;fO92=P$`pS#Qp82MTP|hi95m?TsrMJ$k4V2fp@bj~EV$+#(zM^T6r&GVR`enj88$|7IdVY)7OYoc355dhD3v}@oBveQdI=caR}D)Y52O}}6UT8+cUTWj*==1-!@!by<%XQ^(3OmVvxqgP-2!txj8grBzxl11EhMq7ZL1^v^~_>7C>(EM+wVrc_Jg<g5@`uso3Y{>f)Sx?uNoc0`TBS$@)4L5vIBN!I8bu>Ghh;0)L=){w{RYq1|mJ)NJi-?os{A9l1`sA^+RMr#X^qX=q2Z!dQFGA^*G+!-USnb?#KA8ur!_8aG_x0LK&da=(GIQPpqbBp1cye!1fFMQ_yGOv;y}{62pB`d6m%u*pLw!Bsp+quYw*$^u<TH#kFWipUy9DK0>IxA#ZtU6k9#V@GOx+P!U(Ql=6_hMjr*kD_TTM$#h8QXk#jsh96-qhMag{gO~$#WS2FLvP<HGHLgHNEcc{gM<2`o)WkhxOSOzl$^gA|M5wb$wTSI~7c>pA7PA|3L45h`$wX7i64x}!NmKQh2FKdvea10~V?v}q{*6_~HurmE^-@Nkgm6t86=xPoI^gK@1LabV(EEUfFmn_M=LC=slmvH`%`0=|{(vR8zgZ7>i7<98DB5CIXKOp%9CgYe9?(mgkAh|%iJp@NvQ8CWfbyfE-BFs%DNTmhn~uSi1^^mA8CRBE49i?4H{KF|@xPpdl@wo0#hOyA8tCx(w-di)d7^JYXS<b^WMh!LPX1eod}x1qUM8~=Sx%e)nMxr2X;d3DsppgrT93(p0)Y@^xcCug0-YQk8|fbkI|KNsRVU@x{LS`d->ET#r&|1ooxNlZl5Yk}#2H|rP1JhJ_|AnrSY+lTDG-+?C1y(tlz;hbrK!tXM94pU(lt?_Dh)T#C&zuUDcstdfkL0QCX!xU3w7zaPRLiP-G@k>X8AHLp8qE=&+Ov0xIFB`JI+B~PXg;!6;`#QX=j;-?rQ7thzaC;>A_;;#33#q%+y3o3J{y8zsR)+48BsUn82NyE?8kOM`79fnMiE)n{cxPV_x(Zm4{5g*mvevgr;70zC0+Y58IMF%siUZ#1s%sI_p&HsL{ph<Xx>?o6twKm29L<@1;E{re5Bxl)tx00PtReiIeQJePD+1gtn{tCM%95r=b>MSq>uejWOg8p5WLq$-2FXp(-+z_~FL_RY--vp*@E3X9XV8?rjU~pzViZD2*vHl<WnEKT-cqq##z{QLFqr$v)^umFut9)5#hUOyhokrOfGfCSVg3C#H!W?q)&OXJXUnUyci&EYUd)@YGm6*w7X!W#zpJk4@qOQ}cj8fhX6I!X}sI4HhUobtQdLn_mF21s;WEV!LL8wn;3jF`~dNbuwtiZaM?|m^w+PsdG?nlDyWZp&0-_2>Lu3#U@*N4hW>ov0E3&3mV9g*a)9QKh`#hx~hSYDcPPzx85{TpSZ7SDZtNO=_qs!9;eYaeck_qS{H6y>U<6mm;R;~eb9=Xg-7xc50N$x^Qx?L$_`4}CK@Y|aE`^`TzO=e&@urZ0&Jy1X_;*0u={P3(TR!YaE;bvq>BIDz=-;gOGX`3&oEA+s1!*u3gD;ur4mf91jqFT^`ESvQ*TfeEe=blEyh1<s7#xy$F}p2><0Wtg3rP!_#`M+M9IqWA=$vkHa=8YCKFQCu?>f@Y#(m%Hm6OJ$JK%6Z7=la0x7Isu$#sIY)|#v+0AqMES<JR23~p_zy(gAam9EFZhJTakZ0Z*p?ag2Qy5wwh5`tY^+8yJn8lsMFf0xdhldZVU__tU(v{W9K&b1|^Ia*&#GnV9YnV7iZnDC$uil)HJa`6D95nM^^*Ozz<T6vMpqwk!rkvPRwi}euB?j>eDoIO)4heY=3L@?G>ImUzy*g+LvIm=}cJS-Lsj3PdxP4hs9Fmiu5Wwn+6P1|LkM%(KQDdBhlZHS&n?C1U#S;)x0S6GA`ukW{4UieB=Z6;~yuRQiGQt(Ps_`Jhh@=bUq4Fs8g=@IOsB(b~ya9fCqRB5e6M<TGnWo=`jZ)<M?LXTTyroJFz=r9%F5zq=W}0c9&x8Ndsh_XZ3qmLj2o<>sDVdWIECYf_?&Z3*@SN9@FeBfY?*RMW^&!{G-m9iW<2|Vx_6}DJpk`{fRM=Y_N!4T(y5P@v*I%p1q68Gw^5BwnJvuGvhHd?+R@<H$*kdl#gw+PA=g$QUEwkzV3dqo0N7OnA`McE!TIj(CcX0K9?#lrHMQ{nlGn|O0D#wL^VIvhP1Yl5f%U>Wb-9&$80i!Zjca5Lch+a#(U?D!ATfXwC1%I+5E$en96}2lmrbI^)g%u126XfZT{ZbCx&ABI{r_Hdvv+NN>9_{AQEGNwYS`*A3Sg}w64?eL5qYNTN@P~8P!fjc_w3!CfwU8;uYP&#44axdZkHU5aEygXzgJ#Myi$c{Cm~niW!=bR{x~`SzkD<FE<=TmnXz-&_WB1TmT{99f7o=@Yy>Kn#%a{p^gVOs%-Mdb-T<*T_T(kskwB>}hbUX~hf-g!vRVfnWdZI&gzv%X1F#AG<Z2fk0cPnPSdA(3g=I$=b0N^&!4aPx5Zs-9vfW+R28{@?Gl|PAz41y0Q5snfKQbFF|n^=O(2l7z9TL%soOgpq1h~8sUTy{%mGd_yxYUvy#8EbfT8Eo`s*6uoi43Um{FR$SrmxcW5&LxQ4tTqyX#QZ;LumiBJtPIBXpN=07w4}p~--x7<6jEE|I~y1|Ghsnwt`>qVL7H70UYPGRe1FyV#@{2^G|l7avwN80uC5!HcF}8hemKHPK9!15O{{%mC3ips@+5GeK?PeWiFMM`EC-!@TkGm$wGO#G4Wd&P%@O!i<!s+KBQYh#UO9EkMn&aoBV;ECIVP^a={y@kO<Nyn*U>SfD|n}e5P>!uh2|o9ZJ=j#hL-ewip)!deK@#-a_t|`F9*73a3VTQvCOPO#>P6K(TMT>7|EcQR?d<X0;vd%!U6ej%}O0`5DWi3om0kdY;T%`wc}k+&_*;$^Se#;$&AH6`sa?C**!mQC8X80pILWTX$n=LDg?E8#_lQvS29h*n6tE$pc<IL-R4ahKEl<AZ#GWbt$ty{uLoq#=0qW8#o4Xj!p=}CR*4!B!vG8&+B*bA8xO7`^`(eO^KsR71b+uQNXaaF5EWD5r7q?CJN^O$Bsr(~AtlsSteXU?T-(OuNJ`GvAfztw_CD-yRM~}|WZFOi1Sf5La~nlstB)oL2E5p(ytg~NnspyL{0}n*c=^xCj%W*vNnC802?H##xQvKXOjyho0+mC3_5voCqL_!iLAVZDCS|@cP@ZCQF#N#AZHE5S2)$YTHJSY=If@K=b9n_i9GbFd2FGqL{sPHbKCzZx3y+@#=!l@F{umW{M-Ca2w7PSBE9z4{d-tj){r+BbaHk076TliCrcg|5aqZb;bpYqQN_0Ut)F!5C2p^p6^QYg{I5sED{C^`s*A~<i^fiLgm`V*u0@A0&S?Q;_vCkoyP)B0q2i|9)D79}InP{-$j5M!`Zk%{p(>~$In)KN8njifT^GP+(enNU_$TC~fYvA-ddORt|HTjseyxvCcUAO~$u!+Li@9HQ~+KE)x%+#vXlCHRf$JiBQc@fEN;IFZM8u)u+C`PJnf`9m}D?|JphECw__#(@F>uCqK1GH`*0kFFSDeOy2ghknyWPL$8zOv!m42jWis7o4xo5NtsVic<MZK)|P){-u-aGxFlo{%AgyVQFcftGrTBhYce+(|~q17wVZ98(SOQkd8#$m?7(b(*&i*TKb#yx_}@3YnFy=8KQHe5*A>3}0hW!n;7zGbIg8yc=Hy)Va=B-%fLW4c8iquagJ|@H)b!S(UEszXCHZtjKwV%2AIW+a~@|gN(<`XBfXKIf3y0{CL|pO=Ss9k}UU}GYJc+X|!Cy2mS#nM^{qWN(^JJSM=_c;-CCR57;E)>qbDpQh3M{85uir(NP5`Tj5wcAN~+kK4c<QVv%&eFkT9DN?l5`wOwfvE4B6{oKv^T9f!-hHrpe_Cb_c|#ITv52+G>`=c{@6a#9Q_8Eeqt^d7E^{7p$$Ks<)&2GYQ*@f<%(<|93iNPz}H-0dKjbT2NG&;jC6jf91X6HsH0T&_VRT6D-1;npuSYMInWw4oU6O_y6oAj*!I5|4sRNCLS5)9I}VxdrZ_@KA6S>7oxT(L#m-eakZI%>KJFOOz%(VG9YEwHz*3v<c@L8b3~Hz?;rps7(caijgS*X^*(3?2N+32Ivp*Sd=y&E+!DF@5>WMX~59mm2)Cyfl&ULk!CX9$_Xn|BdP#IR$o8{ho?Q(0-51=D1*;3ib6s5p^j;>7f&G@m=uK_$USQb4-B^ToH+<8d(WI0(?Sxiq~DV<CK`cdCb$jS@-5(wDIO|!|Izc<4V4UsKCCA|gCK4m7DPM~c_bO`mRAfa2T!E`@Nl?rdMMHlBn3I+$v8P;bs4%dO(`{R)TadCLa7Tly0NK1cvzK8D9|26dl|l=E0X!1yC^N20Gt0Zb_!EkLtlaz=&IMiz>7WnO@xKYOrbnG^x_oez@)zYA3`E~*-h-2&yXQmVdHML1jZ^e89eH`02sb04IhS(Shs+ck#WG;CIn%S>U_An%IUZBgiInrdwO9AzvOt^3CxRg!-NZMFieU84iusdE|NM9J3la?yM`b8%+e49U-bba?aH46lGNndOt1O!Tn5vf!ZlJm3D@E~)b=7ePI%{U)q>C;YCtSm(_^WJOt2dn>-&;qm)cB-j{d^kGcG?3E)@8}oF!lkFmL-Q;E$$MUqc39SeTI+cR^8+KaeXJ`Ij?A8PsuQz|o7Ip)7#?@cLeHEmpGk2=)d{g%nqTTxQ>GoP(xqyBz~8bic$b&rM9no?*`hmY}*&LHBY{z^O<2?0(T<D(VW#hBhdXzy8soI!aKE8z!|uAH^>&b$-Bz=0-nRR;IlO94=&U&q+%JzjEYA<~)hPpd(|Om=HoMo%l8?a(m=D(|4mWK$@xCmX?;D%M@+J`f_IEa`ak=I6x!^EM-Lxnt&Y0#DH~BjXj!7!wH`OYGZMEfw=WpvZH_U`O#w$D#DFY0_x(0+>JJ;UicR)Q5z*87yq$&A+S_br`~WlCBD(VT`A514M)4rf?qRl8>Bh~ld!;bq@=if2Cqvpi$;Rdi40H*^Fl)ip>g`wI^o10{iieHpdrz$ZvFhTEjKk$3TLA(|0u|z(nG5co1nhL&kA8lf(u!&m~2Nt2<qEG=}{}XhO9?^azjZXHLy-fqYo)r?xaOd{M58QXkB~!!7Yv&=yLn#QM;&zo(dE(q+bqf_D$xdzjo@ZDsF&@7KP!qSfwr{A?q4=N^xX_O3h9XGaWjwPo6;Sz!yslHkNUsC=)71*B5(_b^9Wf$piy5lpk*R^=W4Xi1ZrGZn4&y3?xv2Df!G)FM4L|2|iofepfrK!p3{yVzsOWb|>K5>s!4(6Dd1NitqFwp<1b*VallAG<S8uE;)`3q2x(n*y1uy-RdSjN8=#vM_QW~vhMhIuv7}NsX%h$gD7or9RL-V<6h)y@ttE###=J~un95v=BbbQ6UE)e*x|3^p^^;uB1^7q%=pA`wkQ4&Q7P*W5@fizTPPqYUo~b7Hh8N?G$ZV5961@vO3PUUUtm^b%M!PLh<oRI!47<vcy}-P<M%;I$5UcX4RfG>s!l`Wmf&awfQzAMFkBJJr{U3wAVo#`gc?63PS>4mKSTKI&*E%A5?SJ0q<2#v#+qd`Rq)Px??`l!_pTH}ZItg#hga+_6kzJfz`ioW^`}9!Cko&}TZTmsF+MOfBt8AtyTVt-bTzT3z2cRT<o8f$lP293FSBtVQ9|Q`o#a=t-IK;E(oIB9e3`AeXXh0`u#ttw;wRGn79tJq@NHS-T0x)NmT0Y<Q9?nZ9fVF)#paue4!j)XI1J(~bs)TD^hOX5cF}|LBjC5uLJ!8lNTcmx<yC<c2f=vjK)zZ6aa<o@4lR035bF7tAPlnDtj!HgT+buRJq{r~fA&zalp?ibTUFwMWl<LGJPey<f>23xX@gsv3kFPC?_!!GnmPt-xXN<@3IzxYs-XSgq8$&KClbF3md`C`xPQU@udwa|tKE0sPa$9FFNaA;Aqmm^BHV{hOX#I@2e%v+00=$ipjrIj+^1kqzkMY;@*A$OyRdcn7rt9D%)A@<WZlkm66a(17W$dVVy!V!Pyu5N#h;ZNY~e$MJr+KT!UHMU$F+}^dOu}W5&&2o4?3yF0d{uT!KlYyGB(_BMpF_Xwa?0yg<ET?eYGd4g#(c4si#7iL4Po03&)lAh%VXP2`O{vX(UptoZL|Hey!~RpO;7Mct5b9M6P-<mGBZHB<N_qaX}&IjE)dKMuupS>1(~p);^KI=5&%`BosWyIflUX6sc^G5b2Ot@x!}M&s>fkWt04E^Ah*;N<%QFmdc#(AhNrUq1&N8V!v+{pq{{rN6y-iYA&11U^0H+tXC+7PtUP7|3JUwJU#b=v(Jl3|BLTH(<o?h;nLn21O;2#drA}u<B?iVw%e1K9&CQC>O{ac@*)Tujm^BQ8G=e7W{nnC<5G@Sb9JKVz5qnLcf>F^&eOlV?oX~8II)2Mry`3Z%r@Xj<I_OGOt*nm!C^%>Gp0@SA(3xe^ij4~>cT}n55$SF{)oPzbA(J-elk%qfRNc4_Jey-;K*x$(%gTOA}ao9eHO}Dil;CRNYnqPQC^zBRL{=UD+CHV^mc;$aVjjHh!d5LsTE6+yial5{`_{=9TAFpKh6FC7(F6VwU}dN=4DT`-`r<O;0@*RS&@`^yP@g#4|tCy3&R@i(k`Rjak{38<f#I`DsfRsr}j^?!^Zb^$Yva3YK77OfLZg0WL!#Bp$jT7PrnnY03Ebeg^j%}IFjI?^YrEtyIy0~gD?N_yEK-Q`vx?0&BVx_&#*(%7>j!Z84@y;hXigW3>0ZnFe&>q6WG}b^0D9Dqjre4Rc~^w^09Zs<etHR&Mzw%GF&B2XlfGJ){fo{gK4N!*lNToZA76X1va+4(1X1Pu-Yh61{xZk!HuC@<z+)yeUQu8g8XumOAUY_-6Hc0lU9_>ki-mP7yR(je{Jle76&JX!)UB*oEDER#)YV^7ACb+Po%QQ&zu^rmmGN~Z6uB;2P*t8PN67;@F&AO5VAVmqZpp~k$~yV1iAT~?~zcv^xqG$&e08q<5=LnB4e`tuObArsI}Fdpbd2T<3A<YrOM2SU?L-4NGm$8q+kAs0<J@u-i!c(0f2=aesxz3rhiz&Hs|)3G_PZBaEIpY)nb9YzK}82*AAA~Rz{GK0E!foX3fyzgL+Ky4o=n3Tl<D2DP09aWgQx4YVXoQ7!0<3TArg`iZA=FNMs$D3)~U{gSBQ&=NDpYyisSbDtp!JRi!0KrHAp<PAT$CNQpoZB<wNuKqQ(FnBXdlFrR`LQR<V=nk*5>fjmKQ$T_LjvHVjl$eo0H=T0SY71M;-0W}IOd^d0K?7N^XG-O<{L|Kib!`qN}&KtZlnBZv1*QJTL0a8{%TwtT1K@^ww#0nV?T3g3Wa7)o=@hz}MUY5euhhOU3v0)v)>a_n-q;+N%8PqOcfkEhDz9qif1IjzifjNU5Y{!2dMoUVy6qS!|U_@nD3yWq51zDC8_-UNa7Lu}mR>e4MgYtqzj;oB|8W%29bm+=^1mlaTj*o_EoUBfmMra}Qv!lweEarz8p67TC897Cmj~H$qmUAH%zR7t0FSy)Pa@j%g)Qpp80J4Vj-mnMr2bwhe{3k}1Q9}#KysRs%q5Q}^O2*-7iN#9je)|v<&e#3rV>-Q#oolKJFf33gc7y36#@w3@PA{)b#bV_k9?ts*1VMn8E<)p_9Rky)h|`(}%`>!?k;bxQU5ejRP=wL#&-d6=lQu5(kgzhmfa?~HX9b7VwpH|qc==zFqBKJ~*<J?xiNEEOwR9GH5Exvl3_Iv+EK^wy0n0RNYdagKWQ<50Rido2ju()_>2ecc3S-Tv8DnsAb>=$ofOxxZ8el~d)1q#w_Uc=cc2CgM*Xq)mU%gdSXEoJFi&VC&W_1k!f~Qsm0xUu{kxGy$tk9mw0f{@RA>$OwKob#69-%-C8R+dVZ%Clv+z^{9l2n>rm#Sz!8Tc3q7RpgXFZ`PO=s`k%w|qh%9H9m-YRQMjJmNo1^4_Ul0j){JYn#B`;=PeJ0uqWhOSh&Ak2rB)Isls$43nX5-61}^sfZSetknGc3%}OH*iX~g_+J*lxuGl4#O*-b=o3xcXj`D3X`Up{@(}Hf3r6#*G0#Q!Y=L%KUTqVZ8)#?c=e8>JC!!+gZ(cJT4DR96tu;j=7)$b<wIT6m@{0VEaASvJbV2_-&^*EYd{!u;9QEqeNjWf&VhT{G+JUF;?cNYvGLxwxf-`5&3plZAs@9h5-Lc#8DJb~|Zg92+N8F7k&*0mfb_<STImsOevx+4G3g!yCIi8j+1>u9T{OGsNTl>0``Kr-!bAiFrG^pI2vkQ@&A8|AwZgAXvAqgY%hvnQr+Z@NeOB07^f;<$BgY5qFM&duVl--zZPHRM}4QFo6oN#UjCRWRJEIQz%or4(Qhg-jHt?sQt%KAnqF~az%0SiUCri~XrDuJ*shjl;{spb*v@5FL8%NS+=HiQlAd(F_JN#v5MRF-Z<d=9Ic0%<(VD7S5OU*NXmS$)8%Xmtpl90Z_eU`l}|W>&>-$W^N82woFk!q-C!I;La&@pU0emA#8KV^T7djvE{eCW%w15F;)m%}=WW(`_>S?1Wgs>D&8t;G(z820)c@E=>r`<g~oFI2$paua~07uLn(l;nFwAvOqV0k7SBLRlpM5u@DS|;@zFT)2X1%B^Q3|^DI0emU0PH=2gnATjK?~yqTT$cFX7{u6tfV(`<oBbMeRl#i<o?M=+!hyP~zwnKMIbW@|MDOAQb5sG4bHqQ*-^IOj%~&|ex2MT`v-bU!NycnB3=Z(`S$jr$WIlr%{BL^OA*m!$Ym(EHAJxQ9@PG#9Af`F6GQ9QXtzKTOKx@SJm%xuUI8<T*OyFvizN2<SbJ0>GXC*HiMBm&q4~TbKshMIY9D;s-UcE9U$#u7GN8&#0^&zkQmEOg9^t26m_)^_`~;En*V+{Yd}G9No1UCS?9(rF`7KfxrIt+5|usM*fh|M<c}}^PMb@zY`F>z$t^!6g$@1!`dFPtwkIw7c-gbv;k)86B^md9^__8e<XN<^0rukb=F_mPJX6_jEpwP-}*57;*0dVzeb(8Od_#CuK~3qpvaN!Y*(!rITX474aCSuTArLz?|f+@lstJXyqe?D*bX~VKLX)Na&&2P{o?QCg2zhX1twVV#V89(8Fw%*y~;QwKr@ttDqVcPm74DVFLx5+2Ea{EsM3$yP|@QkCwO-=zpY;K2Ga;&tgsftH(~pT&wtHhI1pbZzO*9e)5+-4I9R0}dDTf&2M!NPk)`hAx$y*hYTCw=fE<R_nn24BV?R@1#hmdc;@HOv-HU6ta}{NQB;c7Tg5!QjM3SXX10njPdfX;pm=W@voEIp)&8yo3@jUS4^PshCHWXa}pdB9^_}>XcyQ9jy8w4PIXizKHrbN+1-C51>whawlf<pl9ss-67Ijfl1t$5@XU5HI+Zpb0hM8y<SzOo4X5>a&u-vUZbaj$zo9RF#Xcy2Vjwj9cv#{^qYn#e7aPbypVYDSngET09XEGX&NGsOk2c6GYp2ax<k8T9CL?D*fzm$q7{MF*n$wt3~Hf(&i3PgPuOv9i7=svwT%+|G5|-&$ZYIKA$+-N2>fu|3>0K-Le9NA_MPMo5V=`$z)jx{{8?(|0XRzf2eQ(tM-O{R08~3^sSVP*%nKe)F`LnF=AZ$1h?r8($4XF65J;CJ}hX<9&3Op9?uYu?89pjF^IY9fAu|P5ZB&<9D8H0R_`4U@eiL3<XRH+tdkB2Nt+@a48kDwAmmyN0rCUQm&>|tMf5UP8Biae1u__;MwN%jJ53$2mHdP6b$pVHCgQJvMCSba!ERF22GGIAr+#F(<WJx5%3Phkb2G36i|$Tnsg0=sTxjt%U@pzku&gP!B@E@<i@RVG?HG{^B5r#nj{nrM(th?TPQ4Hsl|$Gj$$L(>DXEN6v=}{m@MK9OI0SZdshfVf?4%_1d0Q)!M0-n$h?(xknhTs+bzIyJYOk@tH4xNmH^h2l)uy6^g7rmg}|1m7?sjGoP)=_KX0<lp6t#D&9(4VAI!g!1Hw+5Pm?=DiSH~NV6)^R`LqQNvHKS^;o^&?LqRi9;C&3Nn^wf&qoYMfw7aO!7$gLD2-#zwklq4Vec}RZqDCd@*p18>FnT{%<P!MNPM)Oea4ZO9k&yNj#m0Xw;I<VTo=3buI*wC-MsRNXNF!NHWq`&_53dYV@gu;d=dKSH{vq}hc?m<c*pXRbXdW5gjcisV)uELH$j3?Ar)7L1lma>8r=%|7-=B2nx8-vBvoxyNseguw?161FMel48W8}3zLjMvpk4vdaEF*?^H8s;Q|D71QEzTRd@Fmoa(DQfaJjEOn5_ls^P>>Fo2wtl{4S<B24L&7E9-d*bh@Ce_X!86%bWjWvzUjKSA>0t^cv2s~tWHB?GLHVJ)gWCmRT~}SfQDa_Fv&e|`cBQz(B*Yt$0r~khaTVG>oGtgN?HSn3Kx)&)L_?+@o?Ix`Jy?w6oR{}+eV^|-%FDOeJ6+(dbb=znt=iq=moC(hh?wXzd;OkZ<sc32I+-?a)4$2eH8_YfMyU{1K?M$9L4?MHw|9z;dW4{yBuUM!^CG=6PrP^?b?vlVsxCX^J#@4NVn{`2jJ(<-KdqVT47lVm3DJ(P>XKv<&>uRv!a7!x>*meETm{)K<5C{Zm%)D>WtuPl+*j3(O~6uWITvllP~K@!+LChD!&g75ghUD5Msz*qP$2~5XZGV`lPI!9nM|QP_#6zfq?|Yqyh~<Qn<65fWoy2I{%C&6xTy*m`FX_L18uLciNr9svJ)?aqwj5-Dmj-1k}^wZ$28mWVhxJ#~<3UNeNXDqcb8X(*p(}DF>)jP3Jgcd;b4^+NXq7Gx#JsDp{IA^kURVScaydo{QePVtzo5|EsvmwCwTnXPaA>0P!Js!ZUOw5sD&%BoI3esPp71A?n-z9?PE>SAlhl*1*neD0z>qk`Sme@wQAYwM`t#6)J0P_PXB(bnuAq5r}dtstOD|tGx&LZ-44eeMar2PQI=R74eMHY5vFFWYh!-?tP5}B*-&>{b>ZbFvnm>a6q|$CGYX++B3;xBXghgyXe@IJO<<|^n~6`OoJ5uV*-aw4i-8>*k32Y*P|a<x&x~MjdbWDBOrm)Gl`KX>I&d(ez`_(b+U40!A)-LXUu%LgD&MDK8!AN6w$d@{+`MMsW-0a;9f|>knpi^2Fm_Psqh!{Q`AsqD7}4xqJ^i>t?K%G8&B&cNhr@?6WKixW0_U%V?SwXgt|(?j%_2&`&@&?IIzLQL2CQG7?bOOI5iZ1AcJ_o@ll72H?mttl<-mg7w^vV%HQ>Z0zzLMX?>D$YO9nj0Tt>nA=d^0cwjhYSTr)8(d6it7;KK&IrERE5P{uS!^lL?PnW>g|51pORz?C_6N<)}g~<a?A$A`2#e4($Whf%UN4}$rFpVo$?oMX#qF^K1!+suk%xQ@rP&Aw;Va!iLySl2DkH=g;ykCjW8Z%c!r!wq3=JqaKT|;h>Y>B7a^l(kTxIaWM6)y3ufmxJXF)dn*Pj6E?k%!^n5yNsE7SVnMvfKW&0L9wE;jJt*k~1+cp)Dp~0U7*rYUcT(y08%3OA-pQZAl>nz_r8hz^BLsV~|3atHt+I!5v{V9y(}Q8LKNc3`{=CCZ~Rb3B6O~!4U$Vj>!*5W>COR5=J;Nu7UHOU)bC4aC>ns{gO1=N|B2;`2=8=zm*m>=KSP3fHXb9l!&)-yziqE*qX5ZU`f-}Jeak;gFbT+t7(C6+7tiJ@&xb^R`|L3U3zBDnM#G!QU&4~!Q^o}^+@$VXmTc)JtfsYRz4JlK5~iR6Y+gO78C4WYH%9jOhAbkpz8eE`ez9vIf`v)aboyHnYJ9XFs_#LM_GZ$;Kv&~j!zR0;}m~pr-f5LZD6s7FNiMcST(0*$TH{DsmKl%!YbqHas3g0fPR}2lkATqnWLKT@WNvE@Io(Pa_`fSg{M=DvE>X&$mS+tiElF^V{h}&kwk$>+&uVZ0C<CtmTNiM^u`ogzCf#V?rjZ>UFv{JeWk*i2$GimyX1LHUDkPQ-4vkE@TLd#K!85dJ*Y%**rv{5W@p~QkLb0S9WM<d0_Zd>UAG+?V~dVsNjvm$_h{MrG}reV7&w%%i`)~r2D<W-c@0NA%9mIw^)$7PEtx*3^65CggM2?Pll;&mQSa$&Ew1+2=fgpxq5~`pVgE<~$6G46$z={&4!K5p0$}7yMCJNDG4FA09P-f#ej#TG!XVau;6nN!XSSBVjTSEs8n6}E3*n6%>_%t>C@dR^Xvl$@v*WsSC6_R{%n@$TNnVOD;4C3*C=)dyNAYTI02ns#lQIgil|=-Se*k&DEau{PnIu!7=%|(I(${e|d{92ZDS#Qt1XCQQ+hMxyN6A_co<!VtccoMeN=7M@v|?BkLF8HOzjw~+Bq{2+RcYPOzfCV}Cz`OgxJmPLg(g24H=~}k_(&&hE~k}aOj;&^Zj&&{2xO6dgpHUvjUci-e^|@|4$zP*zFa<na|Ied--&LlhEHUBhGsxK(1-Jf-t$O}*DWGMQdyy}eERkHJzmSXB>7UjRuu(;F&f=F*^3b(4$GPV&64UfLmJ{k)?hOmH)4UM%wrKMf;_0~m<s8}J6(t}B%z~b3#ojX-F#)2IHXrc3Fjq5^oFsm^j7V@5wt~o*l049s9fXW*5{x2pEy;gfN#^z2Mj!;MBq^kf#NQ%ys3G6DeWRm-jV9Rx^h47i(B6zrCJlY`rKY-Mp+i<T$#R3D_sht2EF|0MixU5r_ao_fMS<CB93B<Z90oVwr7E`Q68c8Bves<mn$RW4TCHW8=`Fq?1BBEoHbO*v}T%tnp7E`?44?O2FX(DPf$p{a7#NFj4=yYIbwy$xcp4P4w3Wbp-F;dg&Y3vx>gqYmIVPesxXFi<v&{&NlwdT9d)p7SZ>Hk+LKu187jMqwp>s(K0b!JQf{}IT#8IzPjOC;A!D>vy)y^MoVGdc#XK_e4)Mc$zU&DQK2%l>>Tn#`%Pnl8+9A?p_j>QQK|>)&itsy?s0(5f9C+-YeYReFONmSs;)EiNVrfsop&b>px#AaVGQ}fCgaWs=QVwQ8q42udLy@HV-;+3G7fsnws}v%h{sf;z92F)M+;zUO!N2+7?_K2b&m79RSZrMN@;)oyyq@zfi6q6NZ;+8Vvp|pmu))co3BVnYA>K&+i2<Mn(CHk3%5H*71W9$^&e-7H$Jz*F;Q&~(k_ykRh(wX#--9mD2Q{qaqPZD$6Xc>SI@dj6CYX#Z*D8=<WG_?-_+!zZ_>eB1TTwF&f|KRZe?yN{$8g{iX#v^!AYnhj3fc6b7sU70fG(9XAx(-`!CRC!Q22+*nTrL(L*4%V<h}6`j3sMQ*0E$5a;TR*JE?JYuDjYDDdaalV*PM+_|a3A{xI+z@44a6iM-g#5p{1ptK$)Z{0f-QYu;tNSgYb($jjfJux-oCCg`C@MknvpTuoJ8@Y}=b-Od&PX``M7**Sj>&S2l(_-S>hs7gEp772wSH=B4}Fo_FCnx3`jy3SohXa6grR~}a|rgGArM1Y#)Y9K6t1yXW?3#8Ln0DbT*MELVYmGfQoGHnN<NP4Ei^fZcVAUL7&eLZ&q5kyOasbFyfb|0-_;}6~BMHXj}Sp-2R7ZeAQ*Q}yN)Or?r4K3rmrI45CCCQ>R{oo!mtdf>UdJ~)9egc=yp<Iwoct?4&MZmW)PehbqgmUlDku8smv)vLmHsmD)_m&2w=(9%&@VUWyl}}+z9dtLDDuMXaOLH4$1-pD5F6GxyvSW7Mfhv6O37pBhh~}z{8Aeh7%JRURiO)Vfa_nN(ceWuBBJ>?<buWrj2J9!E>)#PBBxGZwIY)wsgfUHtB~_-1Dz}4>P0uKuJD}enk>~E-_ZKwa6%tn`__NnGI6Cxg<Oc$v#%<^}8KxW?JeFs5v~!RW!rlY*>{xtc|G|-kl)BmiaO`d5<Oux-<$o>Q|HpX^_$xeK0e827!aKtWtcO2UX@W_uC~A%X;$;luJ&ES9Z!D#F1ilwT{24ya%#J!ytp3d4zOnvbmL?V$-RhP=>W!kmIbdd`r0fD8umV3YtqY%jf14-}w@z=CcrQ0RW|cJGG9ds-DoM&}Q`yP@kqNVLA;~wkpF7M4Q$=g~k;*%S$5f`CeGxD-F#;J~bP<LDkyI;k_?#mLuV*d!kMWU+BR=eeIKySNc|{Hc4`Z;Amom{3F+W9C4t!xURlsniCnc}KmQXaf+<?&Z1xNNaU+gKvU>Ee?U!O!*`1eG}FDf^wMUhE0>YJX8Jd8|Ff00z$!6!1A(hmfTC@L@g9%*LyR+ZO5BN7#07j#$#24R{ZRUX$;q^t(ABR0rnO|paEv$J6Dab#-yr>{g#PNMnLy?Kx%geIsP^hVXxoZz6Nfuzdn4k-e9Ut%0gQ{4NnAT{OQ9k`)409}e#R|GFdmn;#rS9*mLJ=fEx#vI!ABDF=j-xKO%y>U05P*^SG@j1nDX$1<g96{Qpnv^d0npOhA&>AF3W&#-SKvBWeR7dK*P4k@9<fw`U48Oo?mwo==VA;a6SZ4qJ$P)rKlU|@V9hE(?OVvF*Gv%=Ci~V1njK5OdF*n8>jm*)nPDeRHSEqL#iR!Ko^+^NR*0o9Y(FmPNvjdW*c5D%cn@1}s^;0?0#X^!!0g4+LTQGyT1={$ze9<-;Q1I{x5__EBF~@$VLo3@VGp22CW26tEp#svCcMy6x$xCmi<plOYT-Ez8jutwaeIM&C`~t~R{7+ju^51Co<!e~r5PJ0v;I^?yIG7z$L_O3+Zrc-3aG=v(k!0*7Sj&iFrx-M%`Z`-1+gc72)M_3ixF!LM<9#a>3v~P4V=!Cq+(d3s>|@>r5y+!4xLeS-ipM3D$n1vGF)N!(c<M}A@91J(wAoRv1RWf&*uArZ?Vv7kg0scB?qil4=$3TXk-m&u3IjuZLIcYCik2cMSA?U3-IhSK-@2HUS|%MskkvGsl|7V1`P%cuk0fe<0d9EyW$^H0N^NCkK&($lyR`-%6`w}49hVIOgR17={&ThJeOt$b7pta~_J?PABA~C6j^?;uGJIfZk!oeQ>oBH8?o%wHpQKOzHL@Tt@;jD7-|a9UW5I6jOFm>ZJ3<-7ylU7<O$f6;`_p;qzLUA>Ermis6ps}9tC+LJQ-$9ETE=_h>TfC>AeP`-hw@*sDZE=6Ft%_NxcukSSK{lwb058>nXN9#5>lL0fD`IAtT-vPLU}T?_4@@p)fAT=Iz%|zz%YW~m^;64H@u_oZ&>xZyzNB!jubLehJ|nV8xjJJV1E&!Sb?!>cY3H@z$CD<uAw#vzzz}w98?#KcKR8}*+NdB{g^UNLy>kkXmF6zF1z-ULg^k4h$)l{v{rwJO~3*QI0N={xdCJ@{Ee0{H&S_y)<>BMW&IJ4{{iBidc)D=xor&z`MVdm<K(?DKt>b{A7CaW6-hy8)-#$)A?tVM`5fhhhfQRa{nUnl;0Qa8-oQd3Vd99>LG{`cYzx2ya^BaOG+vz<&0XRPv%HKLeUnX_nX=AhY~czFJPrI}6jTiSUK7q)2<ZwY7^88{6J*W30QGwc`6Lq?cOHXsikZ7I33Fey7YckR0AKF`f4yE_-=rtHdHj%@uTQZ<EhA0L5FXE=VAqk7#FBI7z9Ut<_I*o@U#e$*UVaIH`S&XL)qhISPWd!d&WNYfdW@&5H_p`%!`0d9(xsq4{5@8Qb+1!3&ny))!Y86igIUQC01+$f!j$`-nky}h)td9Wgar(LxTh?H<`Fn%O0k!ADenn>aD1-1n%cG16r04_N+uub`e??LPoyxdHtO~2t3suI^@UEl{6YpHx~nyZKJxetsfnup6$QmbTKJFu5t`Qu)l++@e3b(|4NrxJe{$`M_n8_`Dy}O^K{!9QlWmsJXyo!PzpKdhrH+i_nJ*}^aObh^=R%6FH|8;PCdbovf`OoTOfH~|F;0^A3w#T));Sdp4{2BoC0Ix*PL?k5I<Z?hPLQWrD68(K)F$E#=cf0nCb#4((elA+xvbp6%R3|eqY(73v!jJ*p6M<|Lt{`qg=Zw~*jcgPT_5yP4oX;0a(609E@W?A5FWHm&d+y@>q@4tF{ZhJu3FS-j4_-<8siUKe_=;Hm<A1VX^xafhnJ|&iYx_!D~CS8ch!$^XQD|+;Kdc_1muh*;1f78=vr7Td0-Uh7>Q|sbDpJDh(2y)Dg~n5rQ$Jj2EFQp!T2DGLb4HGgEq{YwUd;)8hbu0Z}fhx&uKHQ;=QPHTgYiaLcA0uThZJB*D;M`U=n=j*hF&(h?pGM*>yB{Rnu%&VbI=L<x4DFxo*8`!pGQh@zKD>9;h-X$H}Y0O9BBjtu)J$nlUX;$$>SER#b)fVsnvzh%fZkwOx0(pIGBmTnyE$c9i<d@CJ$`g5W)~k5c`c>`q?F+X;u^q-H^{$2Sq>D~5sHeySfes@+4Er(&qSan@b6GuOL#oYCZZ601hlu$Pm5_ZjSpY7K;7g%o#OFqC*#7Lkml>UvS*#>xy+EaWkFT!&XI0Qki+H{bwMr+a?d@dH}3t8!}X^@FQ$Enk814lM(m+^{M8>aVGH5Ovb_P5o}(jjAhx5C<weWN0wkA;rY|+G?5|RErm&aDEk~h)r!l0tK{S-qF)_&NDZ%dJD`a4u_6lR(K69I}0(;g2Vcy!shxktD5w+o(D9j$a(fJ7I3BD-pPZQN0E(47|C{YqeR#v>c-dH@(#dPv+`Gheztb0O?4-ZH=GPWs8gt_komnk7j5B^3^t<M8`3(fO8bNdtfL)dp?VJ)T=ELIm8_O(a4b7k;T&#>l|IM(a}Cz8e7$H3F6HopP(}6@w1yq<skt7Y0Nm^y!lNV?1Es<ZeM3?zz%P|h7r`*H79H%~f}6i{xJlDfro95$I<m6k8;8OC0;J`pF*oPAv_YS9fp(qpMAuFUow5OW%@k$QB!hhbFX~@Qe@A`Xu^DLnm_-HJQ~~xq7sRDsw;&EyOB+h;kl%*VhBy^PlFR>inG6ULes=8XtJ<wv;yn(4;Mxy0Az}Ay=(p0&F#Ot_fkQqJXkYIWD^#Kl12)_kkZN_}*B!Sp*5EX>%z2o2ivjlDa8*7+!#?AfFbE94L*ip$+No&3?4rEgX(a@D-is5Ks!Uh*{XMx-XmB<;sza=;hK~o7Ca3O=RT>eir|pTA068h3y56-{_r*rSiIc^oDl`dOk$7P|j%y$IP>Jz-n+L4f(sUsVTaGNOf7DT7He^(U<G3^DY!e5pMnitm3m6^v7De1Fi1d(tv~f0)s$I+YEiuH$+Q2}4UJ&88W&i=Z&bncr4cOyBIlx9DEPg5M^w^m{)+}q@B-`*t@<0Jm4(e@;J$U?9;wbAFF*1vuS1oaOv}s~-bO%CTHJ&gt%n|?3q$s^U^CBg3ULI1-EXMYn*2d2cE4~ED^4&1jG@+5H51EZM#5`E1MMUT%x%NIQlZ%mQeP7A!DRupSG&SP|4F&`4zIb`DNSr-fnHQw^17lPEI36*7Xw<-b%pp?&G1=zr11n5QdhPcGb(>?{esPX|p^kQwrwGDPD2px)n2_)h1_Tanh?$fbOzZOZ1ncKk8-lZ(NK#XeWrxr46W`>NkA74oQd;~;qLU}F0{cr)l3J!E&w=*thP9D>#Tjn%IHF%`cPEf1@{048+?Xvk{<M&LL%?(%C%@&rdAM)q&5u5W4qjRLt{e0#dksGR00-$w&l<KhP7ee|F<-v}aL1Q3Su2+p>4QO5uo43H9K_C3KssNoaULK@nXB{Yjlbyof5>hGb0+Ob)cn+2nrbbtk@&r?9>$BxKS`2rAA+YEid*u86f>1OB8-R@$ah6{pU|?knZUGFupm)9VUmBIxO8intRqo`aRao=Lvw;@ZNeysmWT}lj);IFAH?PeONu{Du)Q)80?0NON_9@B?*J}iRSGGSR?zK?f$E5Skb~V#5IddsiBG2*39Tb5qMDx<?L}Ci^#*rqvp`@+kQ{#NWA$!tEl}ONq3#euKppa-p;>kIUss2`hym(+D2fuGj<Gd@#z1LgAjfZ7C!Z5qdQgW-Mf{0NB%3`z#)Ysbmk#~F0Ls3%uXGd<jJkil=-dgfpx6E|?Gtu;YA6H*?K(aCBq<;i1YDyKr#J(xd)ly?<&)<SF(a>gy)N7krrRS2g5dLFmPfV_G@z?*9i5U)Vywqe^VZ{QR*#7-$eSI1F|<HE?00k%X!|6#j*j-szWg;f8s52WVk+*OeHJ^%W1bxI&Z^C!`Tf$v3G{}PC&mc$3_s^a$u#coSFAIRaczZx8m>LXUEPEtP;5g7KA-*#09Iz+s&!YH{=K&X5SQTJY`080;nht^J`a*`ZV3ujU-9kmHO?54Q+E81|CW99vx!}7*zf7(hI69!SI>{3n9=)m2R-58ym|$G-3E{&z&LP_k&8I?9mV?$Fw4C4ZtAgoW0G^Bi^Z6MmQp^EQB$LtPnzSLr@WP_@o+9!lYDNX<6(>a)^b}>`6zJ<AetL%;^ng-Qfp_V$Y?P;&@rD-&;JZ(b)uG@skAPhVfe0en{DzM#(W1v#e}4NksvZXigC_ecs})-7PJ*rc%;KD7w78`JM+i7?_W{?G<JtK)khdc4Uf#6QW?3iC=+^=M%RK5qhD1<na#*ZdNIiL@9j9(PGE~6T;7II5Q7F5Hf`~og0o)skm3$*Q5?xyB28dKU&-i=szY5vw8l`hha^Wjfj^yn8NgH82mkO#99?Yn%yVPFP=*YC6<1s7%7xU3I*{`6!Dbzdd?R~>a%lmQOJE)EC9EsaP7xESrf^+Z5)`1})1B0xIBR$D+{3|f1~8GG&G0r!!n_+ofc9qh>NgwMkS{$i#j7LgZh-m_!oeLmf^LE=$0@jI{hhs6>`2H^_Z_)`w*#OQHpuJSMUzle&-T9%eb5hpQ4-SKwUR0?>LVV>7MYT?Q2Pc>l8LavA!&*MrwPKR+*pY9BLDmUxMwTw!=1i%*Cor^>60PErbMOv_Hz3s{f3##Y3mhyHUSDmqfjLZ4<L_)|GzM2t{of*Ksk-TKF|Ek$W7NA(am3vP1&OR!QbP4vkq^1gh|}!p^Cu<)-86hFPeu!_l`bn|Hj?}Q!NSMJZn=(b3-b^FiZysZ$Wnp@@F+Bp`ac&E1!b-lhX;LiX?xu*aPJ*w_SM%y+GlEwUl&MF=7xzI}fH31Nk5q=u#U1bxW-U!2Gi-Lx0Qy-a4kmB#;D?4_rBNU4^R+TtiJldkxfeboSGj30-Q>2>o;Vb(Y?ct`n?2e0XYka{p2zrkWOEIo2O#A~}OQYCs{aiaT-;WmP~1NpX@rR^CP5vU7uNf_<&1NavIFjxc8s9chaydw3Y|tT^8%G0@8U(zh|bgLztfdx!iLP~PQo#tuqKjHT;nIq)L^8k5vhdmBp~>YIbpS$xHdEpm7?jOI`cmt(s&17IZo#*=JX986{Mxeq-SN{vvby(w>ezoQov>AY^Pu#!Pp-?eglfLB@38bq-3ZxjMzQi2^@UfKTug-%daCW*y3MH1hpFZ6M`fUOctNv8w`dPHc=0V7pb&B_s=tS@|UKqTWl852gLo6X$=X?ez5RO$Fn#p(%&yHCWBZp%%$0^ap&-nVa$3Cekfgx(MJxStBQ_Gi!uDP92uBILA=0|Iu#vx2VahDpdQ$SU~t5-#(SUtv=i%6JWo1H~+cFMEetDP<eyZ)AH0a6Xs<O!%1!oV4y08FCy;r3AqwGmUoL%y4&3nH~uCc?x*)5GP8NS1@AUB-hdM%fNEq9?>4LcTq<MU6Y5UsDPjty7BH(IJbih#6&#EV6=Yulp;8pT{?=_FE$sz5K1kBCgdJ0#QBt29Cs&|OgDV~IhVM}T~)e1#MF?T%Q4WLm2;j5N0;umc|1mAx52|X(Mqp1w(<x*0uF+U0+IBM?DoEXk@)?G5Iafkr-QS^=|6IXpcY8=*ksxe!r9O+@RQ{_0^UTUpr4&{V+c_@$x|l?5{|ngow#{L!E36u9K68Lxi)fgaEPR?Iv0<aot8~Jut?TlPi7tdq?=>1f%neIe!dS4xkK#e5>b>>2_7<#4sIyX8M7OPeWI0yN+9A!$DfAYL-LX?<4?n(LPP#HcIg+1$GMDqVnTb<g#S;lX^iI>N#TEIER$KWq<6OP`KN0OYH~pLH0Vm+1nM`R@~EPH^)FYzN!rLNX^u00fZm`=U<5+4mH*?UWg&)}VkIJ7@rXw?P$k?NGD*x=^)$HF)Ny0+u(9HgXYb83m2FyaB2?Dw2lNW^09Y594LERW;e(mV&^XDMRnpOL;RyOwd;u<z+Xmh`Yyz`}F`k<Yw>#$<f`^C%RRb9?iMNYgN9#?Z`>Ti_ElF_Y!oq)uzMI8Fr8O01W9cI!tpqB40tK{y)ee_355qD=p=hfa3oXslh5?Gw!%`NIM!3{WUFc8^zT71=6%#l&+=t4H*-}w75}=;RKNels>NJ{KPs-VTe~GbMm)>~}nF3oEI(mLfT%X;qPFH~|NU}X}-*{A@tjTYfGP3H{M1oz*<$9J4cOQ<k_=r6?=KxD`9p?y_bcRbYJ_!svK67I*;4KhQYY?J3&J2=8F4?9a=ZOxL;wao}D|23zgI8jl3&m--l&ex&hq;IGtVuL8X0fmO*{#cWx_Y{v)f$Lu{PiN~%!G9vTE{(3g^W}=3<xvvt%hoA7~w#wihzFx#jz8+r&3fGlm}F+(7Qsnol;EoF5Cq|-!+3+Lcj#*Gq$iFUH$~r1=_&a8j)Z?&D^POB%n9BS%(Kpag#5vl8R;r^4o_Dl|>C$F~fSO%?UcDm{BLv6$H?00@XHwKV$$5H=p9bkcP2tV8{ts*&$*Eoi?E%zw__yy<yw4A!0S^Qmwc4Sc;FxtZRDUS7rTT4_wT1ByCt(qMW+~xkV17Jx-J`DGPTev2Sm@_+p)m#C!KX+kR@{HhTZukW%>!UcR=?KMuoBl5o4q8Jx$lM=hbEdiN;GdfaC8qAyjq1A%vjuM5&tHLq_S^Kos+f-mjt2Qwnpp}wH@F$CGg2si`XtngqnvdjdV*qxuHvn;wp=^9+3QbtJzuxvt>@B$m#8=3x{o|m9DJ%W>G_991xY6)mU3C|I=Bb!JBUj?XJ$^`Hk^jB_WhMW@*m=x=O!ak{`955z*+8XH807N3x%|$rR6|#0BFDgI@@oEIS1{eQ55TSmNq)~z0Tonw@LY5{D#;O4dJqjMureMH$$vI!j)4p2!k4>+rBF`g$rxy-v{~4FrVF#Y|2$ovjVIS<%I@FJ@aY5OI+1;d`1{lOw*h&O%{4ts5vD2MtJ2%L^S3X(~y4po<<gDG7&Ac=CaW>wk_#0Iz=#=$TD#$fXO_#zawdmNAQhraI*}3H8?H9?($?xsoLI?1=n`bN?Eu#%5raV7SJ8w_FjUApKCSmssy{n5=uaM!2L`>Iuqo@X0!J!|RvA)p@ECin>1r(UEQ}=NY8@jQX1N6mYdj<7tP}@{aRK;)G<cJUEPuAEMkOn({$Uu0qGWy9^9O{hM`UB}{lOPI8n;?;)=Fw~xAXY*sg~;JzPm^YSyoRqe3dINvh-t?!k!9wgl#PaKx7Di$IX)wNt3*@RHyJMU6wtGPE^;r%wlew9&;b>0TL##=>v}BSMd)CVIX5j~D1tl;<uk~Wo&=xMY2EJ@)d_!)l&D_}$Dje>y|}W84_j=F?G8t%3bDOUpgJk=qJ-A5CUuPMm=xX}<VOfu5T}4{cTQ#Ld6q!0S#_{q%P8kCi;y-6WJXC;4*{BFOeR`VjB85SV1|$-N<_dN!hr}@`Fh8m6-`)O5S<8Qz$Eas1pls0!fr`%Ke?Jw{cIq#IH?>48H6G1SDV|ziC`cG9vqf;p0f#p(_y;j>}yyYD85Sj^JYopKIufM&g_l>uDGF#s6}((P+Y4v<wTpp1rM#SK(jDS^;44O1>!i{`LQL|=BnAANDz#wV99f%!C#W$7r}m5D%8{!Jjlzqy7XjR5=4n{WDp|jer5{@5P1>XNUsfuX#J>DFhVb4ZKI<!p@Ho5@Jc$_;+d*2LT&1qX$8)3WKNQRoa?2?0)K27Yv06HfgB4U#jNx!%s?q^R~nzNtjo;;U)3EPj5dM<V1|--S?*P9?7`e3hc(C>n8_u)c93!`EvqT~f|HJC_ZwKqp5woEwh&QVMve;zRXD~?3m9lymy>+{eTVKVh#_FFnd<x%rcoxYDDYXY&ZjDT+*B7tZUFL2HmY|&Oo2kvdGheMbW9Fr958g=*Tec9j_z#*yZVe9Wl>hvIl|XfDS5TMl@$*m6NIZ=I%;A5QU`{ETlmqkA-;e&Y)d}}Zh{8ll_^<rMl(IadCN1nnWt`d*@I{cksAHZ3YwJ-BBqsI+f1BmmbG*+k?gwe6mnx3mW=5`X#zvC2%bypG83h9{xw`I9NQ7A9#00YC21*uI^#%OB6+r_5;8+Ch;KpMwV5mye*G<`2tf9x)b85LI;ZG-YEB2ISeR4FoyN+k5AQHJMe$JhxA~I4uX?{Oj2Bw4^S25g&hCQ305}X()zlC<8FQ6u*bT5L73<|Y_XBDVanMeP@efeJHCw|uaB5cx^g?bb(cw6T`nML{P+noz{`lbopfYtnQS68Q+w=fQpvyKGI#1$8w2A=cccho%wFI+$o{5<4PEvWk(^UUt@jdN|prP#WtA%(W>Z4*IH=){Nas_}+Y&OG0i5;)$QLGS7TyS!pc%uM8{0Qhm5i*~zk}9AK#7Xp|gYfR&p(@}<R~ixs9Ff=_KSaiyomFtM<IDP_fQhd3riZWs{#~{R&ikM&3YvdGPIke_fKUG{;?Fi<u^V@W2aG`RtJkv)$3(8t0w@7C@|k?E_#+(dcix!0i4B;2H2*Ok`YJ6>+#tUeD=6WO$z?g|3jT%CVDtkIC=eQ-C`05pH^{xD3&a8v1?8)5ZvnW}a}Le2YW*oZC&va>H}Fq44Y1dSsXH9n=*$IEV|1YRgEvbtMh1b*Uif0jHP4C1(3e<XE|}eMnbVmsms1FdP%dc=m|f+}0N><E^*S>0HE5b^9p`k_Z>`^kv~R5kZO?`3$hmQDl-Wu;8E!cN7030u%+}b|xJD@}Y*gFoBx>^3wDyA)cORyzFVV-CYH8~f-qQH26uKUl=E;#OfHvL)Ph=D^4DEn%m6Z5a@tDdPPG+;Gt=f`!0ij5Bj6rmINg;lr@n%dBj4o7Km>(V5)Y?>x=$L)y_Q*xL>3(%%A{5slb&$|h_gCx>5zsoiXA@B68RFt(XX*;|XM(AEPm*&Q*LgBmuZJt?GkiIymkY}ES7z{aQera<_+tAPNNKCPEQXG@t|r>&Xl+oxrLk{iW3}xKVGMdMp9vv@`Dea?NxS#b<UqZc<(vW$(R0m}0U|mD8MLi*AX*Tg9O>{b7@Xnyn^!4Na1BQ9oyQQyF=b|e1%+H>xT){7O(w)h5sz&kFS4P4@Kh~m1WE{|XPUcSUawNN1cwj)YSatx=oQ+#8(XXU(+1Wr(M&h03z<d%(c4B;9JpbT1*vzk)Dz10cR6SZxq8c!<5JkiC!3l<M|4e%hE7g#dP*!MFU9&`!qPLet>uqVA_CkdDGvMdb2KLPIjfqD5~h$oqEtXBtT;29MRky1cDTf|CbOhz8<_FnLQ95ekq^zCkRj1DlMRQ;tYl#s(=Aj5RchAs+g4~Fy=tCzDC#YNVd!7}Ji=X2S}iTje>Jc}>oBjva+6MXx5F4VDF66ybT^~h8!Fp14)adj;Jdhtvxo)6SC}LpX0#Eec3ZoYEp%x%d24|YwJWtBOlIdL%B^7YBce;+VlN)|*a!A8)p?g`M!BRGLOeruLZRy>Ff6XZTBqpo=vED>BO(-e2^ctd$Moo0j?%X9U@WhSP~nx+2LR8qLfW=!&~bYDwY~(%IG?cNEZB~%p`<)4j50$uB3}G&41sHav(E=!+tm<?MBFAOaeEoEZG!RPO0w4KsyR<SlM8Qt?B%ZxoHsfY0$n{LT_E4=P#{Xev3s0ELBi9u#G}Fge6pKo>EAWsoSQ>y(j1z#94jl$;Q80s4aL|Q6}x29aQi6Du?JLBs*I)uYk(O5Q_cK9lXPQAno2An)jlJLhoOSp7>jV?E}F~lP$68U8g`blAOg{oGs7aCL<*reBN52az}&e(5j|_cj|Lmbc(V9BWl$#n^xY=USO+4pMZ;&LhhIEmLSTX^4hS04N&^Ky)0`B|UX;6l@>^r~K0z-FMI|asLDZJ7mxB6X@es4*{-*`5P7^2YI@@kUgk^A?4TE>Yl8IU&Lj$JFqK32(%U=tgiyn~HJd}*;s&12N=~jn~heDLPZ7#vnq-7%HbN4QDQGU>#4l~MS?(n4C7{c!V>3Xx4&{Ez;>>=cE%qu+aUUWeY0yP`;XciUjtQPeSolcZ=!kLIxRUn|-7&4JkjER(k$8&;~FK5Xf5wIWf<lKDVo~-IVvd&Q|8<SZet=fJ|B|X%fy&=9{(5}LiG^<b6e9?@kgr)Z{{JaJ;hk)De{**Y0KJaaGxmEkf$uDgSi!dry9%lCz1qgs*j9bQ&4StiLej*=uV<<P=0;hNoyt$Fl+b(EMy0>zNMy1^$w8sZs3ZwEbOsI&4JV+m$b%1&d9z7)7Ox>n_pZ2o!9Xr^-K@0AV@+Cj~;oYaA;+M-5NB=h<5PciKh}_|<4pEAX@6(F)X60|O2+aSillet0CCOmo4l%`YKlN9RW)~H@Mj22o95*$zPphzA<WQ0DBO_SWU(puXKT^_%J^3{m=A=S)qbu2V0(!<$S?UjpV=+?$4bZbR-DqS9QzKie19Q2>%SHK2`9(4N>E_@Rpr03ECN+KJAu*^Yqj+&38^^^)f>-z9|Ji%AYd}pE=W(qC@p;hmp5Ll7)>uZg_l;{l$lDdnLR5Pnb3wH_f&30r2Q{W~ZypDspg#In6qA|~L}z`VOI9T^2*Vvj5Tr*$tEjZbR*ea1r`f0lRq^ELH|GjtxuKE;j;1BaE(g;-+}_y8*&;Es9Jt_bbP=GW<Tv9rexJB-Y)~12PMm=DsR%=`8kb^;6L+3|>IQ*_k_s>zE1%CteN!h5W0E#-GzI!DpR-z7p?fqQOcF?8ctzbM^1*)(M}QUZu;L?0BOpJNc34CoFdUW1>iFR6C+xkx-mT_JCHogc5V}CY2TuTlEF2*FVRlL+gZCb^tCv2*D<Z^v!=PFM*C!%JS}delDC~2vPL*~J5RQ%M1P$t@54aW6R)a3cZmrrywSes*lEf!|KvBn|=$LNHO4A6?Ct)-8u*I`{OBX1tty!5a{d({N&Jr3AI3QCWnqd-NxrY?II9qpnPCoHD02ii~mNR`m54BPk+iW}uQW{ED58)Lxgc3@ygQv*UNFG?u*m|wF>5~uAW?j%ln(q6&$%^9uJt^z|_zJX%9oP+1jtBz4$Lw8q<3?2(<~QlPk4*J*pa8WJyYe&)+RPj^0r@keWG_Q7ia^idyiKgvUI)#RC`&z<<nBInJKQZu!B87dzS)>b`j5>y?jeoxq%j&GWQOqP7K297LVxolU1<T5{=I&p$4F<EdP3>I_~a>WEZ9(|m0=&AOGOEQiXxi0VJP-7Wov~YIeGAaO|H;f$0F+sLe}7R2N0p+l?xq6n&P8Vurte#SVNH8dsedw)Lw?1W{o0r3ZsrO4KQJld&mE7dg~%J+I8X@U;ZQWL*w~9g0yjo1=_?6`49*T&4G!|ztRl7<dGv!vt-N$KfU{kv9hhgI4Q-ABO(NG<dnaJQd#2*{pmb+<*UMZ{=?EeVE%=c0-;AEY6HS&MG;tfJkzuOzoXH@o1=&JQJ|jCIxWv_rZ?5vih1Y02h*#g0FKd7CcqS_)dI|7^8FhxtKCbZ7u>FE_5-wmtF9!Co);vbLxZm=c>Ihwrq1YGm5)-QkaE#Bq#d$EgE%STbuiCT87s38S(>?KKnHonLDmf$=<u88x}`2ZI<`ZGMwii1<SH-PIFF$gEys!vKeJUeDa2+ldI6Hbu_P%6@MVNz(|RYQf0(w0%)q`&V(|3|k$2?C4H;xY^9>sjHhce)^h7?Zr}84U0`aRQB$2@yo_p6$g*m$^VrOwEZLLB>@H;sV%6T~^6)Sf{jjf&@p~k<}w<Swv$cU&!%BK!sVjK2q&7rEzbd*=R0z5O*V07SJl-7gwCVVOQ)GV?nVZS|9f^+Zqu-Q~*!srhSAOAwcU?uVdO$_1KXPUnOQ*A3{;ViM`gSUU2kk+8UKX}RIn%N=_uYGKiJ<CND&M=|sLMIV*4uHIe2Ub=5iPshp>V%q?Es@5*9dHqrOHXK-)Q?rwF0O>(jD-zVN-8X}c*XA(X1uLr1p9Xr;ritkV5c@m5|*u`2ak3_+8~@h`moHYbbw+Z+A>taw`cNxHuf(yLE=gKW}g)d)SSg9Lj*mcJ5h)2|2o7daB_@G1zIP2S^x^zUGbm#7Z4M%I#n<naq2Y9sHn}|!Xzv2@(WK`<q9VjNIn@m2NY=nT9ND<OyH0>Z7|Fsh8bp<1336_8?(=mg#V)yQ1Y|$<Y85HK1B?+zxKA_ZfgU5cde^LV)6fsDFSFwy^6}EmAx~iw@gGN3tu0@3>$)ZFT??!0j2>S-Bs>D4xChJ6AFP^gRu=uHS~5opwv`K4<rI*0*KzJ@}RmqcW0`*LF5LyJ#s!Eg=!vD3fWLj-CjtEZaJ4gPXuR-6|msoDpPhR9FP|Rb9@n0VKSXgC*9r%ML*PgJ8Pwy%+&kYYNbcO5pf;cj~)hmzduD+9HT9Ly8PFV?T6F+*XLm8H2$6K|4C`fPNN-)s_yZiP@XKQ+W>jqF%sYi=ub+glu96z%%T7iNFx<j2z21$NQ}8m{;yN_fN03Qu3TY+&qTI~NeC>=|HsrZet!s~PRw)y<P)^a00V7-!K;EcbJUx!BtkCeTv4fGzrMC(vhQ?F(r?z@uJ`>{9I8LV{b^%)J>vxJth3I?G28?7dyfIM?(3(Dg`YPoX*^lj+1h!<<b2`YO2Z9(LOKd$w39)@hQ7@_IeC0oAjAfC-F+kw;-d{v|NWzb6*zz-kif@zPcyp3C&PmcRh2Sjv=EJOjdJv)w1_rCM#tbhRB1C`B#&~bGX<);(Xk;f2e$=-DM1R<2V6H+TtGQ!(BOmJz%=kcZgf}^R$ySX1P)rLu)zxvGT`XIEIbGy2g~6c8WwzjgLMh;G3dhDbNXzoK6}68HLh2ul-95RrhF5}r*!x#K-s&MM&+1OgE0+EgZ|TK^fmt<{2zt$w!~PWcXmv0{cs<{a*0W)<<N9&)H@$v$Me1_qi<mD{q3(cDD|wuR>kp&etz5fxnEN?S}R98XDnsRYfY5>U0U+(cPUe)mL{&p8ZQTROqPvTg}>q&UpZGwW|vud$4*M=)KtxN`R`UElFLXGD7h0OG`_5YFG!;jKQf|NPcP{tC9Djg#n!DiVG0LAV8}^|mz~5<PJyDnkc(lYtu^yBL&3&9qM-|r?!51G-mBkob||khLOk2+`_bk24$JY_eY!;Ct(f3aD$2W3nDZ+|Oi9*MZFN?Ga#jDg1cJ(Ss5h(3Skj!99M!%P<$!X>j;557Q+EmVT7-IsQd;lT`4>5_O^HPN569~e<EOP5E-0Bda1KSu<I97{G$6u>9++SH(d+lu+B|@O2_S8I)e9RxsI6O!L06^>D_#Z+T8r-H&-Qpc_RfB_wMRR;OIFx7t&(39$rMM6jev;fMz~Oi0x~z|_3K|QjaDXW{aIzw{Si!2p>1G7g+T!T&zC7b#Dua(n=x|wC0}`^(M%4Z@M6USb@@OttJ2y3n9C;cJ$sfjbEbYc$0>$F{qfNO0z!#SOe7#mpneax?5?(=vXr|sC`HzKvDE{X_3Y(Q0kX=9WB`x=b){*glSwuajz!LH7PKvPsrT%9tq2(Hcip&k$j9o$_iIZU0>KGW$;6}EBWI3N+qJN8D#m#u87IaK2^<j)Z680Ha7>iR6laI?|Gss%Cd#7LKJdWO0t*NuEU$%dCD%@PZiH*0{}ri8In=MiG|DbwsNh_<@Ta9i2Nx(RyOyc%Zxbe{h7WcPrPk7Lc1#-yy>@c;rJV&A#+diwb(tCL@!qQ{f`+2K%Dq_0xTrH?O3V^{g1=HKvH$tf)+wdsaOzhIPyFfp`&d~a2udmKSV=#2Qrq^~`w%|r^+H*_Urp)T`Io-+T)K14Dmlxe6d<~RtFc$3-bfvbwf$ij>}OqA!*w(tFA2`}Niw@;&BQcpw2$)gqU{%i>vfGR?W^&D{yp{eu6D|qXoR9V@2}Bl<N3-X6c!2;A)Gr|22x`6896bZKjhscVlk^^=_aD>YO9Nsn1y8*5>uOK?yoV5qb2hb>5fPTB+_|O>qw!MmStI+`oMeFwX8`Za{^B4mnwIb8$Ot2{VF`kyysKaq!fyA66s^>v_K*!Ga1RZp6Qaew@RpM#`qr2z*w?QBF!wd3Cu|(>6z4d7CK2O2>;d!XPtjrVvWIXI<2K2BSMJyaClm`m{R$*KBj4p11ii~EK#qd*^!BJoGY{1(_%>3Y2V50J$U3f7^d$1cYep?`9{Ge*0KN5<C!BK%(=|1|8#dpMQF!^Cylm#?EJroyLdBd#z$(@lSU{Jr|ybmMDm`AC;6mFzf@a2$ZRYM3JRns3#EgL4xS97$CIhkw+Hhq6`8P-EsLeRY$?WMH9qh{Y$!y%e`Z=%IekiF-YT7$3_elLh;rtY=A&>wgfL@Zexm4UxynF_A@Mdo=LM5hJXhLoFjjbu`8@yEQrg_|qJ^yTF{T!}Ii~db$=AJUuSf678I1dd!D3~l%ApRMCae_siX{iM0HZJf7#fcV#L<8-77eF~9Ows7$QmRp(28AF<mIBiAio3V8%dp%7@JXz6h~VpaIApv+mp=}5B{SWp0nVk#yzoFs{geYWLBExUWqgLd)vz~kg4GP#+xEQK2p(t#UUpXWwD8f07=-$opmREcaQM|NvURr((&tLjwc9E%DQ>OZAZy+9AHv}U@6X)EsuZTh~gv6xfyANLEF!KFj0vZrXSs^EPwGMfpn+i1J@V}P}z;JNT@U@0E}#v@4o`oJkrXw+A!RcOn34xK9G^!OBbF@C+K`#;xU-uxH&gK?7JQ{Plqbq_Ffk*Dz{Bo(b?<wuU(-l!J#Jskn7Qa{2AQrxfqLWa}o{w4MD*OX_?Rj9j1=^O7k}5<~ykk8kzBbE*iE@Hp=QzLl)fA#fG@1gto*6dA5DBao&&BH|686Yg;P15B){c1?HAIv8KesXtU68i)^ad02CA)e1t|-2P>#x44ZJdSmeQTx>#erxGQc4o|FF(&Pv2Zj@-rQg`v_DF3?ItdYAu0GJQ!wOcCpbE0Z5tY8D@@LalsD;;?^X$T0#8KnLoC$mrb9v23-X<IL=%4a`+Qz6AnEXab#YpioF@H7rIwD_cF61BbbRs2-R~rV6OTPQ7yKdaVMJ3#NUI2Q-_Oy>i|1*hq9I6gdy?5INUpbe0iJli~(7u-7?ZwV|h11|<y;Rz67(8n%0&(UQ!5MzTtY)D<5-B;3J4$4BJSa|cYnH&nxP_P0rq+fl<;>wbR;#f2)-JzYXiXaYFSDb@eNwG3jk#D&sw@g^+XR3Ys4YU#39ovZr2%{)*|+gyu7ZvdbW?sp2zLoi!!%Qc1CYL-f_8Fm!^xMJK1se$d3)=)fs?Um_K%T9r~KK!+l>aRq{WORjRh*?PM!I;)m^rR);XC=BUNJhe)#2V9F6&0o-=l%rs)X-kW7ucDc`;=foU10h6G8oRxY&R#Ww*U)22#-v8Jc4<|4PGvV-l&`RWcUPVi+h)yT&N*Gq+vWvLu6uMO~a8icCG5z?Xjhqwhf1jE=#a+ismo3!B`<}bGPtql#NXtFId@Uq4kf?6B($fJ!Z-xFMHZVW|QJma*33kv@G_0ZpX7!V;OPQZc{{;Em$0cF{O$22Mgblrh(ShO)yrImsgA>xeL&QNrYl)2`G?_$`=owfUYjmO(rSalRh^97a%52-q~K7H88~Ph`RWl*QM_tGLMoxB&jgR6B{Zw%~I4S=|GpakQcY>d2AMr!IcDoc*-ZQF>qaey!iI1z!<|VRAZxBE$Ce(aa6Pdb*yq&jVrni4s_V~7jLC^Qo50;%KTDtu)V@P)hvrKN#bF){JI+(?80|dVd7qf9!zlkEH$S=sRO{4rt1PmNTJjs7`qK?5Uom$&tgMAz}yq2C1y}mgS^QGUN=l-LQSI;uu4GqFx7ib?L|{>kduXa8ZAD#hhI@U7_2(KFY07#E#8o31sr%iceSQ9@Y4T|9`UkY-amom1C}F!3@M4WW!?_$@kQ~lmZW8iq|H;oBWZm)2gae)OdgH%QxV0#_;AM&05mt@X*Y_=Lr(pI1Dj`<k<hc5=*soIRpErr_VBlNJygg&r`*dYvR+GrAwxb2ffQ4<q7Qbo<#P?>SD6^~$Jv4`<-dR~NHwtgXKk^XM!z^?LnumOnE0|#<_TDe3y+wyOHsARTtO}27S0_}-4Hs<jEwOY8ABQtHOB!yERFo423=iBkzG;;Oq(u7s^bx1Dka>FNg<YiDp|+I0AZR=>>cVMtSGa)W*pV1GFZq5PO2f<xsjO4G5Qppp1e&Y=c<shiA`cF;m_q#GLx!CW?Y$})reKxxe%G|HQjVeM4%OQuIZugDq|B*0U0O#qLc###`=8^v>mnPY9qc7(Pm#;SP1=cOt3?{cUn<b?r~USuCEd0#_mP@WRnCMCDH>5PE5C(*Bz>0#ewl7x~IfnkGi_?3bh1Q5Iy_ID$B{N{7lzp2SXJlJxJ?+_kkJ&w1UFl8K`E4RF9~_E-v@rk@4S?I@1E5ue1n0?G!*gMkrZ5BrP;PS%!D4kef89zn|KGufT-P1Nelf;Mt5zQXdzInrIa~`wwT^b_pKdx+7r*FYo^<w<}fl0{!rXNxg0m8jv8h?AziWGI1lo8zd8kZS04Wz2p7SW(T}TLPu?fz25quKMz$DmJwC?d<*dl$Mf3=rLxTld3Q&M!?d?Z`*AMHb=ERdS9u^@n@8xMBk-gN1XZOhWRIUZ7Sn@K>|!B2aV%jMXL!`Zb`yQl0`}VP@8tpol_Bk;JhnWYdS#%xx9y(Qh!k^$AuQHt1K^=|=UROQS;L2@k|yjBRd58&ZBf(!yQUqt>Wae)!ffcJ@&dcG-Evn>=UN5kTI2Z<4TPEcaOebPhR!Lc7h(Km;w2=i9Rp`7`SC#Wvqp>cY=Yu!4F$U2!Mw5-p4&7Yelf;SwNnsiy=kKdn(BH!2jmJht>EmNqmLdL%g4eXYhkc1QR<#V-bQFeCm2*D&}7V#aBv3g&?`FeJH5O(BXQ!S`ogradfq4!l2hCbH>6Vw>HE<0P@d)@m?*lKj-eQ21YRfAUywlavrOH2b~1;ydL1bW>#adPkrF%b7i<tdk9mT_I@~Hxybj=C+;psSKy@o9OxZF(TF;HDu&|o!8pve9*rfHvQKCKt$i-&Sh|2_`4XOfIWqYOnEc9S?EOUmpg&l@ulI#uFs&y(o|DjATN0+Ux^H$|;y|7i#RM0&sjSG%WW6NC?ZNdibr}CcJ@J8<s0@GfxZPgLf4H9R^QY8D2K=w#~$+v6+h1b;DCqaM3;cb#ADFGVqlR-Q4eWC@U+X*L25-ECJzGl~T2?{#wzz5qcb~g~+Z>77YyL!J;(6(<kx~T`kpzUxAeeBpmNMZ$!!Bw4#*x;%F`KoC>gZjb>rXRe*xbv^Dix!Q@V<Kh@(L!)UDKyD><lTGX3cc-5-?9tQJBSrJUwDY3vYODT=YDZ1He(1@>LaTZDZ%ZRvHWg7HA(;aaKvFZThS;NL<%-W*pqfwVbB3c<Zntc)R+(d3Z1=vrhsj%!P>3cho&b)=RmXxm@mSn7!IDsqB^yl|Gi<=-&FaibMPS|*}FbE2XMxgH&Mz8;i^y{)2FW_N@e<HgdSSd$jlTpY!`)o8}%NDCmWM_{fwOtt_n)Yoc<N9sWBd<S!JsP9yq}145HkP#|L}({+%5luUY{zPCV4sWap`1n?ySYV4NHMKYVTfTVW0YeBnqsZ5U)3_}9?Yf{l`-!Yxd@@sxR8jva1j5O|6)F_Ikzg60$E?BBE1->D;;kjc#^5(23J#}eM?K<G;4>`uL|E{q>Xvr5F)(3N`>4{X$~a<EoOb*c=A-ci~@bbMGa;T<;!u|jRU8+vA|&n|kiFxaVJ<K9;yCa37cjD)OHL49DU{%bIp>tK!va07*>s!kYMaqQ%%bLai^?gw%fX=%{30wPTLKGQFo8SC>IFM=!l<GMi(w)fDYe>gSou;Lt^D84Mws+ueVVQ*7nTiEh{{J6jr%<&Ae3lqtHlNre4g7HrZw2ps-p<6W9s`4rXu%<VP?IU*wS+#f|5n%H5cumMxj6xN4qk`+0q%B~qDcSiF#v2l`sb8%@Qd<duQQ1(9`+IH@{r8f+I9UW_KOzTH>Zs1nTqq?(j$zm7sy;0iMls@vd&RS-g2?(WLMp-c(1>q9ces5XyY(~eFhDQ+s`RT3z@rAu&7jRu%rw5@We2DjXBa67rw}Uu!4T|8PWHQnEodeW2Kuh;X79Y$O<}ohpCU(NwEuk{V218#t10`q_(SEN`k!0*m8dV175(M6KS;H6dEy=Rf4bcT@OHxoaB$<qAAn8+e%-WDGiEw4zlDs{!`}zVWfiO37pD|>dZ;x8;sc<N;UfBn88Pds-YL?Zb`wndI2XaBpj7DqOgtXVHyE1R?ht04%Vnx@HF_GL%getJochIL<A{4P1^H)O?zm-fToEAj17|sYGjCojR1VH}LBe3cT59hniNi!)TyOt$H}mue2YM#X1K@zEebfE4?#rsHx}@y&w6&)EyWohhRtdJ-+RVWsOPdBtZt~-I8l~+t#*X;JqmXH*$T@j*ldC<^7Ohc;d_rV=E(CBG1G2OJk~CUxP%!X+|2*UDhOcsS-e`XHquOd`x!c^E7f<r^6O}8H#!QYAWOL6FQOEdJvrlVE-I&|Zo60{D2!!WsGTe?198<$b?yHB<WR&jwZL`r3$|Op3Y{Cx+x#tw9J3qgQM0vy08zB`!55qmxMHdiN7`ufFJCwkJ+D*6%8tstzv{FK^wjD|Jq>acwZurX!R4-l|E)tf8cIL)7oYgS7(*`l1MrU$VOAp#^JP*)8>742GehAqvpEwEpiBenMG}Y9RVvRLr;GV}K52@Vlzd58M;n`VY76o1)=-^%#58fc_&5aI?=Aky0k(2IO?WeGAXbXDon&=he9u@=Cj0w%+zWzs^Y_>lIpm*wW!#qkYCE6+@M8XA?5{o8lezjOq_~ET=I?UhHcKW}LCc>Upfz?RK$>lfg&ij@6BgOq{DI(UxzW%+AIoQ2Aj`q|ak97`#ey#4L1C_vcAK_pS!M{-T)^W%Gg!P(xs;!#{<adeB*g*l9$?_UX1|#mE3OIC)&`%RZ26Oo1jxOC2=g)k7Fn=kxxRp`26;<_X6Y|HnZA5?xf+EgRphk<Z5hJaDw^9fx_UrJ5cgy+9Ks)NTEb<14V>>vm|Ao$z9F90tArCU;*LGwO-I;O=w{~G<dB}`dzlG<)*V}-!i#4q))L(^%MG}BsD28h3nK)}ozsh~2fk=Ww)25e-wFdAEOWpIdeJo)<!~uJNF?j^wa>||Pa4p|gys6>|Ne&e;V<A0Cyfj<DJLRpjp>PX6#G*HGAB^j)`+T#xAF8IlKXDW{?Wl<CxZF(MJo16eA6iN9N<WL<$_C<@!hN$bv}7|~UbD)9Jp>P2(l1;mPx7tuBZBesI^?u}mHk$Ka8eswUH6-bwgFqCSvM6(zL18GTZGU`k2hm-&<NbM+jnQL_ML?$pM9X0r@S11sXS*PKf)55C$$gfmmf~~1#dO6r>=sUEg@PIQ7aniDW$tZFb8!TMrtL|;aon*Ke)KdMmp&>(AK!E3Pu-u<(o1b^gkU^Y$tEz5kxsFgcy|(OC|LbIhqI%mN)mKN*4^-tO^YBh+d!n#c?YH?D<{4yaw)4TdAyjoG-)t+qRZqlu}uCCif)HAUlXbtbIy&enWIwYA`*u2e3M*jS3o10?dM2NRJ_Xk@aePrE2L?j`Rq;DAyf;S-3=p1*ZDOZ1OdLooXvcoYc0()xy&P;?votYXI6uiBL8%hT0<|9Ww*VOn6J6!FA8y(Pe73c({2)0f%ZN{_Wte&>R3~8xx$_5NpAcVG=!4U+2?ek-l-QiumfIIGeOBOfM8M>gL^4v>Dq911y)D7i$&lqv7_eevl(Pgws2zL?|JmRC3(4C2NSPaWodUM;0pBKVZMR<%<Ij7v<H(8p$bv;M4F6ulxrZ_A5GK=oh)knd<S2LQ*~0vkJ2w(q7TKHkURDs|7~P9w&u|8^t3S{UyCWOdi|?b>?qynIkv%=<ZE?#HD6Dp}Ju<g7a??!xVkWA8!}v?X0*=RZ=U`PT??v6~#U%A&aAY9f3I2Z4%A%w_)hQrNc#J@t!1BvpDW2ZX-D^Sc*RI-?78mJrV;-r$rw3(@+Q!?h(3E=iSkV$SlqmhPXJq%_BPH2HA3sS|^FAVPxW&ad-^9D7`q8#w`PW#6zpv0=40?0oWh&sKwQm-H07e37oZI5oLmp6PaV_$s*_~43ozAMt}r@vuR@n$<|;^NeERk?FiHQh^1iY*hnZy)MHrJM!$1bKDOK<o$H-F3mC4&4rteqpVN+mAnsg|;2=ndA<de3?qzsAQT6F8YnX>gTQ=$&wqcH<#|$UrNJ0vkv!nPLDst&_Hm)#S(r1L_vEk-c->faR>q5c?)AuaWK?snO=SxKY;-Yz)!w{=<?;zA89z^6co*EIYG|b^RRf&4#>1bNK5B_&uo&H4x++yr{U|Zv9|I2g5?G)Of-WM^XSM6c_9@{+Oj{m?HaR`Aok=BAxs&r5@`js`kT^hAfRtk<$^0kM-7K!dSpW8yz4arWK)rl~f*>>YF=qyf*@Co+tMrbuRgS{^!hd}QWH4S<d@L&AMSpnIVxJ*WNk<Cgrzl0}Pw*h;R-3r#4O5$Ryh|$D7C)tQ66`hlFHpApCJ*qtx+VjzXQu+TaI2|HoejSHHW;kJn?SQnS;Bi;6TZOnNUODDLGw}TKe-Y}Yf^YaRqfSL3Hd+(et1}U=gT*3@<qqrG?2!u%`)j#9>OPG2j(rwhY{UodRmB31!1O5_JQu)VW&zE?YjrI+cZyA;jl4KztvrD&C`1JiDt<Dv5%;-(dNuHMz&J<zkcuVkP;mqtJM9&}3!C}b%Od1<Z(Ctv&f1w3y2vy*wV4f9dTM-2vD!297||`+C`zgj0@Si5k7py{-1-aII2UUTfC_|hUFTXopL{t>wG(JcSFg9+^g{YAhg{!8G8r|~tQ<Yd4G98!hdqD^;CSZwGq180ah0?sxJ5kwIz1)oRU`{)f%z<z7b^tgGxoBT)-Q{O78kwQaG6HRoJ`Mgc$+ejnjWOj4dPaU_5SF)2rzbmq#=Du<TL!Tl#(qMM~z5(N2~V|2d867^8hTg100LSvjaVFn(ZcX-<JUNf_P;4SK4|--z>HU<17}iUj(e?4OM0IWP;jThX7|7!&7PLr9^WHX?y0Q4mH@{gyqaRmVWCwrWJajWB_DEyby$Es?V`G2b%hCKJwLuDT!!}9ASV;LtE0#BuuK}Ja!|ZzdqoZRlQ}ei)Q>{<S}TTAmEZ1a?V3Jk34pWn-E1418Iqef;5~m0vWBFu@}c`r$@BcZoMc}Qu2xZUQf5(;Nz2LMarvJL6{J$KX;5tr*o4$0OP9!bAEsX2TK4`1IuFdf|I7NEIV{eMjCOxuIlh~FW6wqCllgZt1ed%JWE&|uk~X+v5KDuFb#i6)QOF0zJ1x`v^p+;>lO&B`&2`R_)x)++Q-1ZLM=SjFdOtRRybI!NRVwH(wa4+=-Y~O5G4y(Gt7)e)A&JJZY)vRyU9`6ZQsjlJ_sM(R>oC{63SK%Qo6?H124}){AXhm>Ol8e8sL8HnWmJ0ZtavIJ4@=xjgmyngBh`oa$WBc6Qu%jTM%GKx>N~G%h@0<oEXXe$L`+F&<7$z^4_>+8FQ-phP)f4N?Fx~P*_L{`)p`Bo~t#QwIg*>-jTdtt)ZTRD!ATIpNAa#<*R#>B;!6oW_DfF66&0-Gv`<44lu>3*uG{Y@fbZRl2{x}W(WdE%C__2(9jfH#=Vop$h$l~n_oEAiTVBRah5hWWZ`LqZ3F--M0TQK)Kc5+nYe(i9VqP=7$}BySNm{+-4~3BXGAA&zs!MzERq9{Vw~mGT5?8=bpgS_00B*VxyIh1y}VR<kjJs`7~g)Fja-l9S;q03D>&+?Qd99jXw)d*MqYHS<dVZf9>)-3rXPqzB;SsW2`zQ+A2w)WE0#g#hc6Ni;=sm*xHrjZQU}7H@dSUKw_FUj+Nbo%vE5>yJK+*2i((Y-QJ!2Xc#T(=IDa|4BK>80E$=w!wk{(qyyALF)-|Oz_1DAf-__5*Y&!4GJ@Ur;8Hf8`KswFVNSu?%cxGjHedA}W8ichH6yUq$5rFu%U8jrTnc=JEMQqb$)}y${cY33z-X)K017E;J$A^9LBj!bHhh}5d0<9Qbb?1JcF++gv$Y|&fwyFRrTS1ntG_3vl{!64%_!L5;OYu(pviS>b%jD5<Y6)(o3OjMK`UyuZo#D_{!5VlK;7bM4FstkcyLiYvfUskBT6USYnYox<MtVutjC<tIhL58c+XD7ZP}sBYNosxY#14)T<A7)CMXXI4d~0QrhG|=-xM?eUMi}RKP|P^{PHVu-7P!`B{%Muf7^6nO4eV15e9syls1l@LMR#1OSn)yA#ejaUczejN+m+`$Oc77NEFgj4_H`7rK36M$yIHuQi1&uNXskCRTf3YG+M(^HR}7t!B?9W`9r8%5lo*OBrp_GVVgC1aonrk<X64T|FOFi&Hf2&O`2+Ag5k+OwkL^2TeIr2JfVk(9{IpcsH15-kah_2!BA_Go#wRW3Rt{%L?gGHo$df|ps^}C?wL(8!Xfg+<(-s1sxH~=`1o{MtJOK{^|Ne(3m;;k1_GhEk13UzLmQpg+=j|09#zA=xb@+YqbOW&Fs9mFrJfPrWLSA~Md=0k3TFeG`$FO=s)g!5;zjug~>yqp<;{_vXvv?_GR5W8Lx9{hIsjKW<8>Qlemq%nxJIij!hz!PgaH~I{1_kBx?dtBiItB09T#p{I_HgHE{P~N9hP+`nWQ@4;E87!^kJnQ0<tMl{5y<*IaQZB$h$&2uQ9X+cytPr8jFg`2XxK}>Re)yJm+KSB%P7qef62w6IrA77U7hkJ*kz-`@|V1BF`p_Uoh)EJn(q)2>#87M;E9QC2#{q{2##J;O>JKE@@Qr8#nEMKFAH5<-Ugaawm3`a4d`PSrRa}gjGpSZ9A-<F6tekG;$pUF>Us5-_?bMK(od?sA^MMiOM&q|`qiMe)0_r2to+?y{;zboVWE-JeVv&_)+&8&eiZ3OF<h+$T_=xSKv?h%?f-VdRhn*}j01#n(-Q72(%;Fn{ee@fw+DGhe-TXk-COb*=Y|&+y^Og`TlF{a(VPVZPqHv1$akUH<1=F}%gO_@TeUwGFityq7s=*0iuf#RcS1d)c+=Bj_+hSQ2Lfy}hqU637%&ptPlMjyP8Q+=oC1c#j%&J~?Ua(=;aFVe^LR4bV$I_sSB0ZY&KACgiPDQQvjPSZw;{?Q2%4t}{fnMF-^m$e*!a~Jp*l-?O>dM{r~P7`;GW#{7k2WIxMzSoxYcIbf=0vm?7hs_qey)*2QD%8O#E&Ty$R4UeuT(Yo3e#5JtTO5$k=i^yU>Y4)7@4l(I6S6pJpf<$x<qZkI_wwnqZT0YGfHtI54LwQJxNiG3kL|L?+R(=$F^fCA%6EMU)ReJXyy6u{(bnjRhq#JcU@TnHNE;+lDzv^GWGeQ^4sB8v9-;5~COEU)`I+^g;U}n#(8HvUgA4xEQtV6=~3x&qr>3!d0o<!=f~)&B+*lVV={X>|4*1JS_xJFeMdaZ+TV`iRa)hv3hC`5#$dAAD{Z!Zi9w4{ng%>25ReBx{WjzPGjBj_HD%=qy1+-Zsabpfmc)zJ4_|a8{~rtm56#Rqc@kT{>IGpA0uPaFe@#Y0QX<At>7KAa)nw_M=vG=Jaa!D1^hLU2LyGh2cAJKt_d375#zK$Te>~2YGg5YaC}<O{w944d?dwnSqwx<Uh4P{lD()<6Cg4$Y><9ix0w#h3Y(D~W_R)vuhI?k4G~7Xc+?E%7s>*10qARt(lFIB2ATmmQ?!La)H95d@stULA?(4hY~4N(85Nbsr{yh?u*u*n4-*&3wtX~fJQyJm{K*rF2pulk(pHCJ@=U9mC(dpA<<)=q!|35xd`%P4#k&xmr!5pWoXxU7xg!vpm@@DuUTO9wF*w4iW;a=hEX0i35vfWMZ%@Jm6PC)%Dp((mUq?3$LCMB^x9q7&o}<&3m)U}nq(=T9L;j_<+NR|7TjsKxkjsjmQvnvM+ABO~f|dcaBFy<Ia%XHG@-}1n{=U-DyqTCZp`_jb62vwx<1HH@VcC+~_J%2%uY`0-Qfs@7E#Rax<LgC`PNqb;LXTIKk<~I8!hvVyWYELpuy?YNsoR+GbS<h#-AiULax(`Qmk(o<uWObK#Js{!9l%CROt4@FLQ=3Bl&>3Ky1;z(K-$D!pDg5Er-ZgxJp6Df6P004Hi_g|m82%{hC4kIiiZb#2qCag1l<aoidtl@J4X~+oVfZZmIhrGhY?KbQK_G^kCJ7W9%VTr%gLV|lu-B>A?JpDVfo80oe~r`DpjgKyP#AA)mxBtZy1-gnVk)eS2#ShJ-Mndq5cR#tQ9FNcC}kF#{@MN?oUsO3rq%yVc>~N;$MT)DIh!cH6-sSB|uGArM<mUxj<;PGJCGkmQx?(UfA$cM6RYV_DdM9GoU4^QD=PL(88M>uo<sHhDW&H&&+OQ;3}v4m!?tr*8&ONWhvd_-gNOLU=|WAV^78f;YI{5y6yAU)yVP(5IUJEzmpE5E(5eXK`e3=J1oWLHm!4%5Ft!S4a8Ux9p2T(xF&1kWSL^BI8|{00#JKJ?8XG)Xs93M1W78UptYDlUFeNELV>c+e_aj$QeJKwUA<t?nXvv>*%LM(jBSG7E@5QmO8EQ7cI|@mLkXs8rBvUMj~XXhy~diP;ib$mM9^{cMH?@0&Hijk1DL(Uwuzmf!IUay3^0QQh=Si%!p}=NVxJ6W@ht?6#s=Ynm$GnKkhb{Y4cs%(In&Tt;~Dfn?CUDZ@1jjn)MAMC#7l+z4{5JkZJ<qVkYMo*dfioN;9g9eC5_8%`8RDmqyiMrw)>FMiO^!-qBP}`E}&~aKmnk)nWtgtN!F(SSi6TQI=~M}E@xOlQvJz*_y>KZ|JtdPKXheiMl8&2qUp=0EJhV`s9C34*(c{#JQt4M+Eklljg_N9c9MqU1h)eO&pkaue7}v3Pkd!bjK;T-ZMVyt;3%p~m}JDCu&DoFA0c}}H*g)HZPqUiOUpAhBiF!cPmpLVS|OE-9%whq<Zw$4Lc&lrTGusG0}e)@u;%~ZA}OmJ;JG7evG)7agdPJ!d&@S`+KIX%l?WZ{4pbt{k?*6U0rj3%e~(-crzl!mK6jxt_^N_~VX`G{o6yGnpC<&=^>gocK&D;sz$3)Gl*n!qf0HBaNn?$;HYjRa%+hBo^J8U8bvkKD_Odyw!W_Z4=#G!)jM~$zNC43YJ9F6F+t-w*&$s5Bd$(qWH2gzAacXkZ_*p`d?0{?>g^OwxDX`Vd3{=o<;I>Z#hl&$iNS%4!F(lx!D(5vGXFa|m9F6^|0M~+5C6%#&Yq6UdsMCw5Xd6>uxJAT^nqZsug~bU|h)Gi1e%`($qm@%e$69Jf@$o1{fNpj{6pHJ<6c=KP_bY@`42QA?0*V*biT6voGKU;1-L?H>j<#&f@?<%*WdH$q1ygCf9HH98uneE`cT43M9rM@>@n5&g2VtSM)Q$_7e>LH9smT0RL<hgnY^{604uB#fdzKvON+lMQW^VC!MA(<1#87mm$-(_8Z=G@bZ%6mCnW3Hn2SKoQsZwb$2jHiq?-jzu|A}2Cvl5(Q1Ho`l8(mrtHc7P}#J#(nP=QL9Q_oTtKnYryxlPtWJJ)EmF^O(FSW#CLS}lvI0Bv7W+I|U|`yH2cy?)LK!AU3N>JzvoRRvAN4A3KUyNdj|k(@DV`Us;51cp6VXsYg&vwT<eQs&0i&+|Cu^nX^Kw}Z9Oy>8sSd!_dP41sIwHyIixzhdrbgCMfz)XAgNBHlZw?cJ+CtM*<Sy-gqdvAu(x%s~txK3t)rs4W5pRaE!2wsC>O-EMtQRl=04cKMgcf?*tlz(ST;bSA2->K4VO{B#`(JYytxN65fFL#e1qdzJbkBHQ`IVNzeb7<%%gi^fcod1E*M-2;8|R<6&5_5m8;cNj`}ee~A#vyi%XH=qY6G1@{0SvdP!RDh5f1FBj-1-j$y;w_yP>Ygme?YY0oB*AJfu!~F}6Wdf6962!p&|X9D@C1c+`3s(A02C%I$m_hz+?4zRdIYb&dv}SEZW?ipVffC&6tswryanwr@#XDFQJ@=S#+~+}iDoCfu{B^T(~Dktk6HesO*c!$9{)jwq>YI<!8Spj>1z%&O#FfvNn$;GYo_P|;kxu57F0smVt{BvRr5Z*Ad1BD06@YT|1{o&+8~lnRYV1%YpORrpo&ojDJbeN`e&Q{0VePhMJHcoH(9ZEaVQ;V0`HS)hLIslHE|JCF7OMIA%u1c7=Cd%8$VKQww+m7sno%7BH$Bl36bC|&h8&DWW&&5+2j+RzkUWEqhPF&%a<3aMQl2gTPhSvu)ofzHLT=6GWQV+oOK10IuWj_D{|zR6rjTNqetxdT=p!Ssd?xMaqaz@B@kRGl%)rfjuMBb|EZ?obsaW7ylfZK1qJx+=G)t?jM*>33kUV5n*HcLJ%lz5eP52B>zr2RYHP+g%jXE3o&X{7mdn0{4{C(b!c}eLKY4y^pTv$v$Q>IxX{R2YhpuQcB{>^u-aBtwtFi|ypn<LjMvN<%l0?kwOt>zF<L@nA{WkS*PMUHWCYebiN&L)sW!e>-)DjuvlI=e;K!|P{!q)T6@#?_s0Im_zTQ28;4hPM)2Z^7}-s#<1iby8F!S=V2^$`q~TEM>Sf3@9|-0NllrThomogMTEYiy4=3Fy?hL<zX7(4mFDEhw5!x%{+utNH!3iue>E>3R4>c)^CQocD?9Ofk1b5vs%VRKygOb;y6Z6=qC@j==fP$d5so_d(hUv21r&Ao;Y;495kFhgnMhEOc8pM_dM!!K0i(kCfh>7|c_QE|}hpTEzh=oaU-wxOy(_NsaQO=iU*MbXn%C7IR>$5tA5NiM>VQKeTlZao*<h68#n&P=&?|Uos-Sf|sX~ht!>JeJ%!7Z2S8cY$*=@A3Myv_ech@9oPvqsM6-q&`CjCQlbn&k1KMWC_{NB)wWIL8($hTU;3mq^i}T)nE}L!ph@pQk0&-c-9_x(lDRP160mkFARB+_7bVlve0o<%@Ar^YZ_c|5FU(?&7#=1N*@_r+ibv+zP*a;Xlw%#=Oo)EKyeykL&syb#Fvf9HTx9jRyFt=gNAAR+L^}T?PY#;75$TU(0v$yn8uj?6#p2CeKAqHmO>ht%8e)KM^g`cNT(<n-ED3f;0IEmtXTjCjrCYr|CxkDJ&{?JhWNsB$M2>z%5Xy+fPeulXHwd5xW^u5~VVlhpk}!R%p>_U+pXEy=)+q*u1IMK>dC#04&LcKMCjpdi!1gd|F`&RmnJ)fMT__DbcFG#Ay1ZFlOV59B%sjp${zbc0tsnXAGAw8<QIm^%22+8|UojE7Qxo{{JFJA`WKC$q+s*HoW&-R_Tni`dmx02rZ2ei<eO#s8cCr|x&CRL4CgNLPabLRZbZDc9jqWIUL$6DMva(@{7vL+CFUI-T<n45w+Lo!L&%{8L5HyD3B#LLJc=y27S)z{@W!C4&TY{@(rAUk@8DonK8E==$OFbhXX}ekOxRCiEMx5u_^1J&h>fBWK?-1xsiWT*a=mkQXh+YD#{J)WkT}X53oX-*)6r+ih?1dbnd8o7nhRDQTLyT4`zj<9=X}2>uZr;30S>o>Ib&k}sr$YbsJk-6XdhD7>ZEN_<mxk~P&h4!*D>Y*A8zr7V6F>h}XbsI%xUt0b`W-!2R0E4{p;)Q2Q~D>9!N9ySrTVJA6QD;{m!4`P69Y?>OH|?e5sYTC*^MQ}zuSr*jJ_avTDg@3_oRVOIH(;slM<k)ThV`;F8fovAW3ixCoucp1Qn~TB$Qm1hf#0^r>Ni>F(m?O=sCZ7B}|m?V7N#aS!zz&D&ivB7f0WX?W$|dfCCvm&|NZait0oEPf`seq@mXBp!|+3%WLa<rm~a`FnJX92GVc?h|__psVpSbKt2%zrE*xC3v8&CU?6FL(*;BZGIZ5Vb275NXHdvx_o@S%hFP2E6WP@jhXp{35LMLz^Uby~^0Gui(dXbLN&>9JD}f8I`!ZvPtnSwcVciAmD9tW0XEB?T_oD;uy0fr~10jd?Vt|wSj}kPaEZ=tOI!MPYK%g_tw24CGMHHMX?gHvv*9+*nijnKw&G;6l)_jBPgx6hZ7%}A#)TH6&;1aJ&(e%(c^=i~&QuUg$#-;&1iWQ*vu`RNV*8rojtgH7lq>E~)*HP7y(d<hoYXOE=FB9KXFnLVbK>HF%s^?2w9*=2k`RlTMN@n+vQnzDDX8YCcP5T<rDq|M%5LtwDv*^RR+4fNx0Km9=DTPEQae1P#EnwpUZlc%arBUY>Rh#A)@D68`R0l5S1mtcK4V$4bp{>Ea1&Wa%nCgIJ^kyBfCC{8T_9mw=g7OmN)eh}>Xge~U17zpFjmcTtVv5j6h@$|Iz1`R)gL?V!mz8!HUtWWoGFUL@x<)@|XyectxWrWMIygp{eq4b@NtW3Bm$#8iE(nGF@46=50H03q>DB52G|8s1RC@rHFkMj?8dNgl#46aa2;ly=Wf590lNPVaA86oT1me(8>we^MxAPD#)WNC%_QGQ73ay_`AyCGJ(P4RKf69jfWACG1#-8-H80OF8dUHRkWz3D{_1O;Y#cBK*1)wC-@XApvOD$exc1=alGx*2zVaD>2fZdX8vlR5lF4O=Wk~1n?tJ+6cNXK{(>YUV$o^dZg=5i9->+Lo=*&YozLMqGl_d+cBt|^~(vu~xTlX{U}!KTi)HyENXxK%YVO2i(h?~&`Qd|uYVul86bvos*{1>z*YE*%%6qSJ;<Idh=wkw5flFPcuSYh#H^0>Ap`AOOI^k~-g(E*9ST-snMb!HhM<XDAFyvj(g0$igZyd|st+aUy32eGdVh<kN-<cG{&vCw0%sR_LE;0ZU8-iNq&2QEaW%_QbEdhayWsK`=-_v~e&D2SO+7VRY+rqkCITtoFoIWuv@}{ov5C(yEV}vM@nPAY2$GfDm%{`ix0p4E!WeGfQ&fwzgdU0D;h14jel)gmz;xdHh?oXj?lMc|NS^c9~{)tKArFX5DTUi9lBlB4po?ve;DBoVJYO4W)3G>he>syfeYuT{h1u(;W~`QJF-;z?W#+XUR<E<er2>SJLqK7j{tEVbIZR)x~<w1pB5-uuHs)bAk9`U_!z@rD9$l!kJBat}{5QX;9sKo`+0<>nv5fq`L*jm^%WbkQJHG_9ZWk6q1GqY}JvoH-hm6)f+mHXOi_slUJOKsOhpX^>f8A$pD!#j@>RN!gRw$zW?H=4rE$CuzHWm^S>Ql(x&xuqrMPuMVhBAG#9U^(WAOy*XBe2Pr=0ARqjQ~2kQB1@LduSQ`Dl}7ZunBJ6S7Ko_H(*IJ;dmdrEC*yzWvj$nPptDs?GxoUyW&63j8>84neu=T)>Qbld*jjkiR1r`R*$6Itf6^Ilczk!c9fW2-givr6lo+lA*%Ddz%f&p%%tR+BbyrV~=j>u1C>n|F-Y?Ychn|1bd*dn(>f@-+P^msm}BL-`4M7Gos{6irkmfF=5;Fu#V}vokhm91L@QlHzC`q_!W>Hs!})=@u%;Cazr)A=)acIIgxg_j&gx)Zy^fkGz19V7^@{`vn_!=B9gQl0Ovk=yUS{QY#n=s~eJb3Q^h#aZ2`+N;eFOya^jzpZN`yqje$dw>NlVjxB4*uEUCADHx2shs(91NNP#+oyyTME6fb)Q_}<&Jkd^PO^6QvDJvnsV@(1c0kB+{jk(MVo=B4h=kSdt#>nNoXm-BtYU-#{vM5k0lRYXQbfKE<*w}{>Pn4TaKdovKuP1^rONM5oYymUIR26ZC3K&*=F%uZUcF~q@bH8gC*6tQ<834VPS8=xoEzco=tn5(5;V0`H6h<4J(jz#&{S`*-IJARo#<X@ML-|1K|G39R3@OC*LE-o^vMTs6N|;s&q3(&Y6^hZYg7r{z4MsKc3`S)Rs!6>VeSlaHq?ahHoCRY$Nb$G*pSu59zI|yh>%j4j438g%QWctWN5mc&3jOL~<0=|LxOEy-N(Q7X9BK<KK8dh4<#Zy^vu-OJA$~QTPkpaxk<|N2L**<bMt`&KHb^&+F*&p;oCq5a57`k%#(KH}GRBzTRoN?MmdruE_@gSAf;Cb$=8hW*1{m>%?d~`XwP%t7I~AF2jFhFM8r#4Tm%WKACSvy&OAU!B@=MIt=ypia@-={;MZKgO_-ZJ9d8ojkE}IhHtIK-SKTD2v;irkfkE~3cQT;CxPeb%}+Zn2MC_nR}1nv|_Z8mKF;yU35VU;q~WFD#f25s=VUqSZ_HHzU`Sby12!J0$^Kq%JN(s{Tq&Q)jjgFl81Q_e_9HAVf*)rH_}*`pV@^!ed9J$?c7OMLf-^&8xAS;@<EGG3#B<6<4st>xh=1oTXo7K~`ijnrB}Fn!qTzh{*g<LZ*$>|aN0gH{%F4IYd0xo^g`jhWs=GCAB4`y0J<9ArS0?g>cm&VvPr<-iiecSd^FKM*1elI3j;Eu?rOC=tadZ|)}J{5jptxxDe`=v*9}^*g%gthWo?tS$}>Gdx$R7P&HvYYNHkhA^bdu__?#!{VxwLX3aa=WcTQl%=;4O29-Jy+m6%vd=4rUm&I+9E=v70?`DOzByb<p)`4S=jI2Onvl<KMi>gp*#NO*so6r#h|6$%DMKz0KQP&KB-e~BgEDG{2u_LQHw2Gx`tj+#e<*SYp^VRMFN4sPPA~Hx&j&XD6fJU7pd>m_96;Vbl)Axkv_AP+{I5@~6U`TNs!0R;8ak&PeBDc}JZX@C4knsKCJkb3eHo=x(+;&^_{x90ACPm%IUw4Tt3;Xc;a!crPPC9t+*<k-uwldspMwgjjo_B=k&!dScI^>*G)ujrZR@Daa0@FgfX?C+L8fx6eE)jd)}Vv_NLyD}o_A(twfTMH{9|LV){iZSQ?o63PC4;_&uVvHmYx!CChBrR|73|>ihm~Yzi>ax+=FwYiud<QwEVzv5@1p9Ab2CC9SR|uRN4zXVymUBJ+kWgY!-RWjX-lN0m6IoCz~@Hq_^WHs)E%5wBr&GXuKI+-jX!`lT`X%Y7|q|u9yeO8m-gIPax)=S>0JnuqHDPk4Y^0Az6u%lee<7iG5GPb%WOa5+?87$TLhqb&Mgr*5rlWHxB67;7(+@80nUsYNn&?Vj@bH!6l#uqo@IlTd0ZK9a37C<!}d?-s3}_VQq%&rpi_*Ky|J)S0aSJgq<3LaPYZO`|ZXW0%n)Ka9fry?o&>DVNLqCt8Qi1wuR5iJ<q(5TR)NjZ}uX0cHjd&e)Vm`!Y&S5a$OtaJtw29R{L|Ch+VvR*H<pcHJ|<|>x+J~-RaJtVf3usgip}Hc*6`on=WN`SrJgwP!ebbML9sdq#GQQa3X<@9_pAa5wdQw>LWV#OkIhO6qUYwj}1dQ`7ZQx1Q76&r6E(COv~G1UK&U7Np(<fAgST^duKVvLK;>bNgbwZLtZY(eL6mJvSa!5mk6wLbS{f?e-+GeqfpxiFZE_E!mzR8n$HP(mk>q@@v9@WV*4wZvypdAc-=mTm5i{CfaZ%0obujc&CN@DQ3nlZdG8^exTQ?gzORr>`8xl~_qwIjrB!#sS!>-Uhs5i1-9)*e-!wnrGki@xs+ulR?^_NDaVQBXf-ol8UB~bdYcbTzv<XRd6sS$7S6f-(B_zp*ZVGUZ0ZMA{%lg_Q-LK;S)*D|~Zs-pYbPjnJMUkcg;tOP?a7~$`BFYvJW*E>eGQSodtkFC_8JscV&JejM4pfr8sn*7{)4?O63d^8_-7l?o$t;G9h7DUyBOk5D%l@cVzeujcub88DdZv;9aUL|6lJU7H5jsnlU1I>IX(269?Mxf1iMj)L$PhE?Yn6h>$QUPh0nqne$V^i4AgnhYJ3jv-(AwPvqn@5LO{Glb+7iov`hW$C=2a&m3hbK@OQahbUHC4plXDGx<JEhVZxz4_<9em|WxS)VH%#C=klB|!;z}e>_F1uBtrX|(QLE7|Anhj44daMntWP@;LF?iB`QVy}YjF-hu_AhSh4UjrhcUOZ$~_=*V83H|Ftbl8wAB1N!6>;1TLz>?6D+6}-Bd7X;kDFIu_u$=NKys%ls5?nyN|C4JFQP9aivwxABc<K;JMDi@1Yg`t2s$BEUGaeLs^rSC3l#Byc-Jrm3fY>3lkU$@b}{n6CZx$@y~IFT8tSbYSwaD3hy<CQa04O&8JkuJ%}dv;$@D1*iP7Fr9{^zB8G;P`9HOWZP5)f!xOA$HJx^EQ5P(o4S8<a`z@%N^k}Z=`C2VpK1mCRH;1N8a7?c31Y(W*w;jcmC|Mfg0Zq~q1R^<`?ciOSWxA_#FPWqH{4&^CV=isG3m_>KCe<)FNYlM%gn(Fhkcp4X!D|f3ADlix-N5woQFmOmn}+lFxWK~Uk0?@4{0ZC%R*k?d$hSyo$buYttPE2rr-OP-@a;;L=Y+H~nwPEiDx+Y+R{n<q7z9HUUO`o=wYaOPjNcHXHt!vtRElH1rtN@b2}PuY;r`R{y{w!Pi;auqC2||L20J{htn2Nt)V+@W%aAG<93RWzT?PdMBsm1h6%oq@%T;i4!7?xM1xs_?ddFh^hL9{O4z@jXBJLASMH2CmZmoaNjl+FvSof*X{BfXhXW_Hh<~e8WegLH=0yTt-0tk(QfNyioJsl)cxmrM3rq9tAB(QPI$PBv>mMxI1un~lo<D#lI_3dg|URxf^S{&HP7-_sD`HG<ijxP<Vl1p0xaO0xz8Vo~@*sP!i+@@M+WUPkl=+cB$f5~&$F!>1m4+gwk5;I|5LO2&Vbiu%W&%vV`63JvxyQcr;h*8wRX257jrhmsZ-y)J(FjS;O7NJB?5$YN}yJk5q2Q|{zT%*UKY29SO=RbRAy?ej^ejC2UFhBmA%klx9mxvpVnJRR>Mi-wEvm6~16**+72r^c{F~|#HaG|;tphL(T=&mvt$XS5EVH7URFgA<q2dJ#ioVY@o0m>!sR1&aiLwS!HVO0F)dZUdtx4H57dO1PV9b4TzDy9kB*hN>oTO1m6&Iya+G||MD#*=6=a?tAB80vt**u27#91QHT>*quxHuTgQXNW1jJdwEmb}vv!g|KN@?_LTD-xlpJ8d;}kLO>u=C?{etGK<VkXj`R~-9p=&y5TyW1gi(wsI?Eypc5UZVRe=je=Cip)-Z(d$2ji(?AXWhuhG)nI<oxCMe_43q8FELELgmG+u=qwK>c-0pxmkj<F~6y_{br55xgQZ!uESw8b9j}u+DYPvC3v~L2HRYDrrfbFK0WK<0C0aXz%-a^_}@J8_J)A3wIiGO6y~9DH|Xi)JF0XbRdYwe?$MJXz;9JZ+$twoj7UdCuZZ~*MH85pq~|!M~V_~XXQIym&DYzXKr#tBKLvn8=W8hnij+<Wvy9vGBQ~OMp3-z!fs!`#32-u_TFk{l9~H_xlA&yV8tSN()5L3v?ueCn^Dj>J(Vay3(}k@MWxFw5cq$<!~Y_CpW#NTD$#_@NSQ77nEi3sb%PKLGi?8cGcp00EdPN*#yf-P2Qj>}vDC+}Dxg64G9eP@v?ePnUbmBVjUaPiOim*<uCph9fKBtosEQ#nGP?u#-;dgapLn~L)OQX6{dJA^`N{R{`Z+y()3PQq`u=R=|9Tc<S;XVKu4OA9*qRYbII;~rBwwq=Q^GBMRAO^yx;ZR3JcqjDIixyQp{G|xdCo$!TUMyNWRnla8q02_;VqfnDwKh|ng=IXBX@5B!(oVduKV)IH6->p4<%-zrDgr<&`d~zxHtep*bAM&?&Kmzan&(D|2@VlJxHPDB8ycapUUujk*|SZD=Cv>DIiAYIX{{w{`|1BlNz_>B#_cy`1qYW<cYAdUZ`NKA#NN2vB@~!lAl=v&N?9dyEh@-i6(@19p21s3Dn07O~)5BKdO;AhiYLVaZ4G9qg|w?($I+S6Be@n)3RtRHZM*v73$EzisA60&**I%ReQ&vHmL^ocS|Fmn?_SuHIU~U^C&Zk!#uK#C1#CsGf09XAX1IkxFn97Zyn@*fG})=BK!7*v{P?P6)jai7UA^9iw3J(72m-&8Hr}Pz%@=!+8;H<@$LxGIn=d#MmcEZmFR+tYiY`@xwZ{Il<K9m<bkPrwnwx^uv1<^x$z>?5X)eG9xEH5baE{AqlC7^g_lZ>X#D6Rf67h6_GO=chXAskZ;2J;<fidvrh(@nvomU0cP9Uw>w;k`qOd9Djo_HmTuM|QeMe<#P<knxb=Rk&G^qNoP*q8x6o==?%33z1x0w719f3iO<g&yx=sQqyuqUl0i9>}Lm*h-ew<I@WJ$hA=n=SZ~%aLtel3Y2kiEp$qcEPW6#JT$Ie39fjDazuEt*?*VYJf>&2d7TH&-`B^Iol_$2ZJBkgTz6pY1Gpa$tfS_#4o*XzboEX;#bmYK#L;m<)k2(L4s@V=p$jaGjKFhGYrH0iQ%p_MYm8gXx+PbgHEV~0uxq9#>UfY+6*8yJ0kCnHqB0D+_E#OMCzA)v&-$QU6T3j&U0#3bbg;h=eFtPh9+@f_&C#oggC@D$IEJR$Kt0399O-1tD`bXIIiDg+u!8OyryR}H^~4Et-dO__^Q61m(`k@);;wVC^5$uZ{2kHE4Wha3WwC!WEn^sqBkFH?5R%t-9W;m4w;sZOiF=i`8~*5?@64<t)ao#HP<`{1F0PZ5w#Q|pG>jOLAgAYm*%-mBQ<qz%49JaJ4ZPWIBEgH;8%vt*3e_u0BOomfVBK4O(RJ!8YJ4*i7WAIBIz6lU^7!i87c1yShbMEc8&>f(UY1y!FDUu??lLBfQvg@9>SoVN13g++2%09z_<56ny47zR+O08uIQUh=Z#1l;yMB(yxNRROC)YER|#Fq49S4jPSH!-+b9|WZ9~6_>6ar0<wtsrA91XN)~cuAg(1QVo0DW5g9@Sc-wIVB^Cf%3SX>jQiMlxdeD;7^J9Od8L99pNK+JpdsTgRelu))}Q(T>a#y+!*WJ3O`Hw7wIL;M*dM!|TqvwOaw4TRF4QD*@pwz8lg^i3|pgpw?Qsf=NFQ<2lIH&zfygrPPSiA0>h_pK1OO`pA$NDyX<kjc&9mfLefLqo_Nuq$n$g2|&?oromXQg&TEMIJ2^bc7zNhPv1S<)(!nsl5e?|7-j{SnmXR2HJ!3kN1FV?jz)GkdzFQdkZp<-Qyu{k|6cx-oUcB9I~&`wXmUOdvzc>ANnH4**)$`i2TO)q5xQh(V+(as;8mhh>y~ZNQIwwi}^-X(taeNG#3SFT-6OQh2ZOvYv&u%3>>R=@o?|Rh=t+Q5-=K243a-r`W38%@{=<ik0x>>dFTN<njlK(;J6X#dsB1=Api129YmFf2^!)z{AD@<@kOL1)oMgiY2eD1MgmZx(+FP7xVf{Umg=51Bx}+657^90GzgcYYY-P=sX$+~ISRdbKaWShkZ=@K@htfxP#23z2`h`Yqfri7x&l-YSs5t|0{E?nGy=AT92qM2otpxI(i<s3bFios_foQq!1)E;JWRCI6S<<F;ScFQ(*q0gLd$o_xJpyv0nLn?79(Mcn-Ua;po4w!t*>!Y%-)-raN*#WQ180wOb^fLEe-F6d>w!^L<vsl@1j!Y6Arvq^}>rAnWl4D9r=P%V;Cv`<P%d-vNs}N!o;W0=3r3f-0Wc0)aOZJ{&VW092ddUrg+HQ*qQk&-e^1x26hVNRaHM8X6FBzXyI9G82KZ`qy`v(*jOQWmBq=I(mQoq0}L#h3tgj5&!seV=z`99v6=S--}yRhra}D}g>&ryO_y|o4}A7tJk(9YH6Tonk(rZmH5hu*6)nUt1e1P)RHsk~{X02KRTh=6llVmoG(|9zGGHsyzHeXTxhK&UsF#c(QH>dzOzciVg9Xc#Oqg3@iQpufI<Qj$2}*@t?AWzEtJ!FFY1T+E#v#6=Wi-{)W?92c4Y4D28R$^eJ-raMKQ!Y85ey3~JUw`*#T(u<#@g?tng2W9SunmGb1z-5XFeN#9d?5Ow}#A;`7XA`5gKxb^0beS2?09*yA{cB%yvy8bbIWmoyTMYgKQcNq>X;-9xRQ9=;EFgH3-rRb7lkvzYdz<EX~ggsrt3Ilwv6LT7a3<7mYtCE1zpNJev-!`j;=m#9l!I_*$#jFOqbX&9);aX#vGW#HXccW&JPg4v2;%IfTT;!p^xQlKU=+4M8tDZSC<C^QFI391i64RI9Tw<tT@dVPx4ux~gp@j(SLSR!pn^HmXbEG>#?;RE|L{fqNjyhWBz@pq|7I<ckV=v{Hlnf&*~58F``%Jv_!QLcj^u8^3*1f68bQmhH6UiVplUwOfgHhgTMDj0r-wQ9rs%L0cK2UTHM+{O;ec%4T^;n$}EG|MLl#5<}O1hAx4KvZ*DfqSlU5c^H+ns857vXvh1xkk4_W+#0;ADE)>CLeGN#oy^9oGQEpb0(R%9$IdI24^21*y~mjfHONfW0<kfy#nA`6gswp7AU3c*H5{CNWKFX1FwJ*Jixw&^A_q|Yu0kHusSFfE`T~EKT`qx^RN1uRmxra{CIOMYwMpHf%kXv$kZ+AE#%U|)S`)RX7jBUXSTDN~lTX`JjiaYv>e6*^7Na~;UWNTu<2#&ky!vQfaB~Z}8#P6sP^W{GAu<^RWCenwgtp}5^NPU)xc{QhY0eQT!uz&Jr=hYrZ&Db}EtQ{;nlMNFVD3)QtPU3OU^J(ZB811usaeV(d__X#5%R@JTZ*_W)A5<d^N3JGA^?>%h}=>*w%7z-*+a|zw=}O`N*$OgjR)K=(ZMX0iJ*WTv}R^<eV)fd*u}X6`$+n8_n6!z(50cL;HUcTic>+A?5`<bX#*p-nsU>mwMx2;SQ`C~R8AB`%|u!Q03M`Zb+zlj&%!yo2_xLtN1XC)3P^UVFE=IK4fhutHM+Z)zTgK-2O)nB<J&C2Q?2RybnK>)V4)AhTwC;~MYH4Ja=yp`yaXkM)G(bb1)6)jLqa4Z&VSyf<&``;a;IM-v?fo_i0z=9b~jwPA@UIzeBl*@V2YAO<n~vB$LX4>+OdI2+l({{Aq%Y|l4VF=@wsN#ail?dR2MM0f(UFr+_(`NZB||8T|NL6y0*I#(ak62Yo@N6)9F}cu>jv)i37C={=CvvW23;FaVZ)Jw!2)KYYgeqVgg~l5mStwGBfN-G@c{fBO>f-##+!8r#KT8HrjSOGJYNdB8RdTfK5B!fh*R`Rv-hpV;l9!z$Z->otiX{Gi`m03}K=vR#<>tyi2j-gw#ltS#ku*Sc%=Dw^n2WSwcvgtI<%d^Q|T@*vTuWgwDXig;LK>KXXMQx>A=92_Gr9TLB`+GlGVI<XJFGb6ix=5J&FF&(sFIeTLwc-$!7eMH$FfYBaqSZmc$xjwq3M>MV>;!c=s=r>(PZ?)huVl~Cqbun5YIzNd$58SYi>g2(y`Y!`#BRRo|D$~`)>DdLbQ)Y)#V>&Nr;@UvGj68C{fniMSk0qV&(A~`^5oDQ?A8qyMbw*M+2i6ekdh|;MQU)Zlz7knO+=VJ(kgEs9AH3+4YDW#Mmf0DV0K5<#*G=U2w0v7@k0vj6KKp9uflzr|J;V7bGnhhcV*?at2SK*%ZAj=OOKWja|j(Yd<F%&CW>4qv(b8h1MUa2VRwoq*>(84+3q3+63Js*Ym8`PL^-2cX5AXTa{77}8Q1_+edpk>3GKm(}a0egV#fJd?jC<0;;3iX}x^W*hL(pzNC3CqO*6k3%7<WJY>|IBz()6wC7fqrz}?2D(&I~I3S74x*wx_4&L@sI%-GD1P{Km;l`v5C?T{e(@LJ8D99+P}8zemgMh{+(E4ghR#QsS%y~tlVRdxXq_7Ah?t@FHJrWkzJ7sN40@>8$7pxRk?nb%js7Ca;<yrad<2^3(B3`zR47K>T6@~-_!nQ%*?mxd&`<@p_QN3el)+OyJ&meo3`)iAGeu)E=7O=t-jnt*;5G3?$1@#ec!|HXqrvmK4<#g&0YDobtqmCrEtyGSY1CwfgMfJK?hJBKe>Nb9ex3&{m1whIvz|0vM^hL{K-JHbOuCaWK2Mn@n9g(1YCewj6?HO9?+U_P-z%kSoE(^_w!~miwujEfuQOJi>EUd6E>VeLuTdki7lgv*JXp5Oy;6GTH=LS*k!5Z0$C2YAiE$0E1-fPV%CHb_yB<pAR-(KBBHruMq~u002We!XD&5gWs;UA(>`$UAVBnh6Pz48Oc4P%^h84l2)!Je&8BlX+A`p^;DQj)1)Y9A0S0_R1w1@7pg=$n={y>O2yZRrm9;U%OeMU2HWF}2*a~ar&~DJNwyN(X$%`oLkXf#O*xo7)um<woN-%QPT(4&C2&-P8dWI-a>{wHv9`{xs=ZnWK%Ldv!5v7(=md&nT4gV<RFvC^Wy^4z8ii&p2So&5`&Y{X<H`s=^W6s{@ZVwR77{14~-R61w?*l}8s+3zF^(ehEi6@t|h~m2_E_$~?V`Uo3a878TJKNtLC!=?p+AR~1foT{ZNFlv|5g1GBrx!jy1yW=W9?BwABJ{4eXFZgD=MvDLpDY*HPIX_e?{BorB<b@l=Z`B#acSG+zF8m-+e9cBKp4&5yjcsX1tUbD=$$Y@sd^ak6P{@I`W{a40*bZU>3!$r9bZ&AYA0chy3P785B06vDs?rEJlwme9aWd9c5{~57F)OR@p9=&T+%4Nj^8S%2|}TN_1Ry0ZiGdF2}Pnb))t#gCavmWR6N)V!<_4;0#$>-r+_01U>>#)+vnYsb?axxcHOz_=X*Qabr(gi;hhd?L@#oezW-3h^Td&p`Xd*rgTaMQTvOkOTtu)HEPxD5*dVhwM>R}2qA#6#>%l<tyBHXdX~n5l2#}cxRak%N7YxtoYkL$DZMYD9@Lj9#ZL0psSZqZ(s*=fI#X?P3Y<g`nP$h#FYh!^E7P>M}A4~)8QkXN3DP0-QaC5$sNu5|w=E0&0lm1caf~tB6Py`e~WdVbrjfZmTIBX#Y+_$X`8hNyrqcMRP3^5=K2A1{Uu`CB84`yv1wKNtMN-d-Si0jpM0!dtWJT$?FL`QpXY+k(p<<zms=+hjPW(OfeD5L1iO|dgC`|0U=cQYores`=&zg4;YecMLv<#jH(p@VF7u<5^vbI)q`ut2}L#Pge-?s%%=PcG559k@4l6)+PlSQJ@n7f;jbT23r%|HBya^sGLeZd`ZTF-vt+bLS+Jc2w%~@}IQN&8k5`0RotW^1h0B6FQxwt=sKRjWLPh---XY_dd-wzq&fwzWFQ}<@lVX>)u%3U`7TA@7%foD;A+}dM-B{V;BiX@%dJ%J~T2ilxtLMOVy}QrLc)P)K%s<MwMzhN3XsH?E0uASOXOt?FqZ)Q*41_?d4<V{OU7(ER_T@1ps_!UH!48<5(L@Zq5&-@tCDsL*rF3_T48cT#&t!ZD+%!wPhMagok4-jt5c=(^x0~xJQv3TaW?Y8G}C_X)j$lmp9YsOxbnMdb8rM6z(;qxmu)F#-Ap)`Va$~z4`2BTxBjW=mavX1xy76Fd7rj1$wNG59@Tze_TG!bw2&?UJYrup1Lo&-6tnDZn~*^H2pvk5O{#Sm}R5Z;&PQUXH_kkr&NVwLbEDLGr{qo1<g~@Kn_f3pb7_8G&u3<%4s^-)D!(=mT*&D``7}l;!M&MBUC6~tK4#cFm5^&fhmRJB<u?MX>)e&E|E6VS0zXJiD|Op?OjXMqUIV_Up8qH$*NA1Cp~rE*vdKEE|>$WZ<=4rX3DG|a=Q(U$fL=mT`GICqQ;|<Py6=QRkI~`npr)wl{i*(tvdcS##1zT31Yh%b%l59s>PG=wCC~N)mh@!zU+?py(MkVmMqz4w%nWVc}M)fZ|7dt+-|fz?Jj;^$nogQ_h|Y>w~=e^k-dBDc{|@;6533;X%xMT<p7aXU&6o9E@1uDz_C1=t{JmPhSSdWb-Gv=Z|iiB0*eowqbWG<J!g0J6NYTvDXra3*!Hq|+m_5wmjR;iiV3mJsJXZR^$i0l4BEkT0tpb~S$95Gh$20S-P<#usBxQ~BY$1^ty=0*6r`zh?J!;aeTlQ~HgUe%m{}*<=uaCkm^4syP@enj^Ejvu2n=B%P+}V-xIvIZLO@6WqJqK>qDgva5oOsfMVr62Jt@WgB>5@oSJq~eek4r|e!^~=G`({v-J#3NlXVkmIcm$(O56M$xz%j!Xg0ZRX=;-uwTt&&Kl{lcjdW>pHKV=XsV!I9+>MAnR0a3lc1hvSM^Q`cO~%f}%~K<TLW5J!rKuV(e;o*#G<a|x{^23wK{af?7#QafqZlfNQNh4aK>-6XFo_A4I;<qM4VAY+0pm~r7!r}rBm$90q^D7ki62JRv^GD+**=rzh5*Hx0@nj9I8$ptyert@4Ru3L8P^v7_Y)hqT@MTxZIq&R%tCK?YzCIt{!uh)YFe)rnY}4@%;%h}v@K!1s%Vz|a7ERE0*lN7U8VUwwnyKnSiu1yK-W9I7MK)a`ZCgFNxSEAhc0`(q#eS&m=sS?be?JumI_Rh@N!-7eh(esVQbh+d+S?r+eOk|ZKuy!C7obz3Soz3gs@vhIXBGQb_T4#V5B|g3XQ^Bwk5*gSu?506;vP6Ew~9C4^A~Zvj!6+G`^I?ZL~-)tx8^qGJZ=G*x*yC1-&MxEMiFf*owH%_Nl^&4vpwS(#jSIxLBN_W}3){1v7-?C`WN;N;0V59qGgr9g(srw7IHH#3<5XHJ2ZggqB&vFX^+h6pFxDQp20HSlF4?htm*$JbhZaLWevjei*^z9Su0k1g8Zt6m3i(Fu`*AQU*3P0q96Zikj@U)^u(lshR;n0VD1RVCT*U2DQY~zi)KZVk`maBj1dBGWEs^UG{I3Pjz1L8B2vnKUgSuZC)$x(ScLUd7Ytl9c2T6DelU9)GzwA{_<F7rQP3cB`pw=CANt=PvE=1RA$j09M|<K05OateYkLDhAK$1qEqda@Fx<o%7sje6`jN`By4K>0}|srhf10Fp$2jgZoaX~wuP7&WSI`lahx6+Yf4YAeUn^CS*1Xw4y$MD;|)>sx3rOB1#-}I&C4|;)HMfcdss%tuKG)Q4<dE<Ksc+!Fw)v4Z9)j9Akemg%ILAe!vQQnPuN{L6v|Wv#5`{~dnp$(aEeTDVh4Pe2AS1A`kAW>&<`OK1=Py8&f&$tFJ_h6b4|n!knvr&5oBN8k}NA!JldnOw+b94!yv>48SfWM_uXJ%y(tYBsh;7Sznjm6&!4nZLb~q1X{Dtn*qa|Bq<OIk42q0{pr?x)ckVE|fsa`$YMg4-;$G|NjA--~6Xf?wuMIOpcIjpFV-Tg?^IrrN*TYo=HV(FqkE^z~#cVyVlL0v2T`~{artU_?AW)=_?{6EPoa^98_MqJpv}mD!m%w`(M`pE3CTPHu!8y4S$zs_E>^w3SJ8oI<CKPMyq0pqZj68ReRd*Xz>M|xJSZF!sp*6>=i<$T(%~cA3k#IpOGz}y~=f;0R5WfuXFdt^gWA~7k!C1Q`j+#1en=DQhnN2Ra8P;Mmj%M?_DCw2%yjG%76I6xpqgvC3Zj=^3gWe3~&1WM~xo*JNx+v`L0|=<=0-u@=-oApW!xs9P>txOc&e^p*qL~FIhu7Z}+zl^D$#e%>T|KPmU(5|Pk7z<iSC<4c=zgEtU*ci~-i@~NTL8orw9xSMo}%jN^gXo(lj6B79)^*!Mj==3Dt_x+v!q!C@MGIP_j=L^FUXovC8!bdTA|}kL8_{Uy1=2zF70aOgNsztgVNf}>8ukW2cF6R+9~5SRAjwGyQ%(wo;9n+Zd_SU5SzW1fdd5id<KJ*2uUD2$S^4d0mS=Kz_CFgJbaB?pngR8_iXcXFG5tyA|^G~>Gs%gbKJYEr)(Gz{MYsl3`}I~VVq>L@1Y8$If59E7%K?^CZS9a5BdI8f>-s3#2unU3LSeG4;{NSyI2E>Tq*fgE;`Iejfe2DQT%kJkY8xh!p-;9GkcS%H0l2t$_7DBfnFluih2h0xZBI&ktouBoIx8~A(JZ{2qd>|TRCXdh}5@Pdk7Y%{mugSLk7xp6AS4xMUQ5V&!xTOt%`$I+NBOg+T#}g>w`0&)h0lJTsNgnBP@d~bT?Xc+dlSiUtk90C3qRu`#>x#!vVN6uvxdJz*kfV=Z^sGjglRo@M`=a4(wkfTDKAL@W-gA9dMd~aD9D=__<GW9SDW^{Z;LMtxuS;J8X)u{0s}ywVV%OMW)RdVCpYfk&mp@i2^k}MH+Yyvz4jF&=a*sw>bG3uG^vy$Rtb&Yys0i4W$xJZ`h9Bq$06TlSZh{rA=KcFlo>SkLYw?ueieWmSZQ3MBmFOC5+GlIi!RzING<vypJ+GTfelmzc=8)cn)z9$cZ3gYiL0t&lQ;c11|`PC}Bcih)Z#SldAP37!t$FvDknnyOmCuc_ZUsO%F+pwX9MpdUW73E0XL`yc{A<f6SGq8*=5-<UJVThVYCo!!js@z<=`4+Uxs(Ci@W!JOXh#Fob*6bGDP*E#$Uojxkd0{dU%7w4-HX*y2IZN&Kqk=#pB8-W5ZSrt*QjrB7Xtzi<ExBQIs(d<VkQn8^0ssCdo6h%TL*N}IJSDR?>qYE(U^ke+X*B+Kfix6F1C0*VQhL>dG}*R=agxRb7M(WsthasfjFxRxwt5*XZ|=Nl>u%;|=8;feN0aMk-dqQT>Yc8vW$47fO(rNJ5UddBr5Vc!dT0&qyxsLPcDB_%*zIxpL5=a)TFb66T7;VIuVUJ5$0tMk1^l^$$vaYuc+2I3EICQ$U^>r<3ceoRIHl5$%9d$N;^!~K#Re+4g2#_UN&gS39NI^$`qbo0G4c5?WV>IE4dM;wSDL!ZHYq@?^&K%%5ykU1V2`B1*~P7ZAkGwtVgI<`kOj2lXieS=z|7=b&!omysZpl2j}%P$KlY<nHTG+N*K0t43yc_szeSpoFON`M6%eKY<QEvl0#3h;ljA#u5w!e(E>tp${`)U&-ZJ6Jr^(YD{J@aDzc`5%BkLX31<^&^0&XNt#@qUEk~YUQA90&l<Y0|6FHnOIm$Lvz~VeE4lXT$fmLN%10mKeM}`XUpzoZ;*^A`j6sk_feR1_NDaFS<??;1fuQ$+FG@d4N7(chHYTr?GiOc3yOBXvIn4?oDbsJB2S_b7Cjz4H?7tsN*U+|1DUS8b6(Fcec~d>Ic?r4!Q&z_;x5Q+Clg6TqKODw8*IJDHD^Hx6|n(|;fbEs-XSFy%t6M#dbr3IJ2`-&cwl9H@M23fi=5T=vu6I_o@Q40=9j7q|6n=)J{{B}pPg+)>KTzoz)(V)nyYfCK+$u4S=FFXtf2_0t=KM!y`RDPV(HkTDxE{EPu&;Y#S3~d{JudlIrx<pILzJ^B>km(4lU>hf{qhmjLb9>6_1;@L8E=G5dDHe14{0iFK5euXTxxOV@~!RVOXQ4+AC8d$iL3V4sSM<0C&`AMA21g9dKd7*##1!)&^-}4OWps6tISq>dgXx@<^tEF_sY55#r|tsPaHG-$~+rC_siQmDWxqBbh<!%b2Ht>svZBTBvu%jlFD5Vq|4#O7!a1$Ia3+Zl|5R#~A&Mj~yBFf8E6Lt}(a)$Of2W*pRQGb8H`Egw3@XpAyaUI5M1&t`nCG@_f^w!Wb5!bDpwCBf1-AExlA$6k+f|o*12BXshL#NQ?vi8(Mt3qtM&ds}HGqbSsm)c2R^&;q}9d_<%0VP2IqXsgZ22XppiM+Ei=_;#44sNtFYvqb>k?C7=FSCJ+?74cPqc(M<|pGY}_~4H(Uo%$c$qHC0C?E3x`gpP85r0q&6J4I``|1fl!zMUSX{-aaVuX1dEk%0xjAuTcQv%~Q}Qm|Ev=?uL!-vv)jk8Zt!-`RTa%fA9q?(6d+X1op(np5s9wd&_Z;ry4kc)!j}<SWb;I5wkzGQ$S=T@1h?=n_2?Vv!ORX41&eEgkHP-?D`LkK;TqPZxai$?y1@;(dhZ!BS$yLMhgq{q~o*r0UGt`b^_zS1eF18HsO`9N4$2EU^Y**;;*sp%YJq%m-Kv@maP2{$uc!Qm{(iul_^I<y?sH)kBg6;EBU`B;91ELeaX}=K<dDl3A!L%tF>8<%QJKz=al~N#x*xLQc))U$5FFFRYovGgh7viY4t@w#~xKGNxhy%f#vVMnZpS(l#46tB2l1z0QoMf+*V1R<Y%4jFhD56^&5m^+pGaCvyu(3^{_zPRNi)G!N7zFqyvGYmwbnv^=y$=$MJ2se~{dYg`*x0!L_RLr#h|@DKJACsxTule%SHbb2EnlM!j=gzrQpHYr+F`Nd7#$^8E-uljXYo2!cus=#U1N#h6rf@6L<EU?pEfCI0#yq+6C$5d6Qg)be;veB<E`mK540A<x3VYc}=rfv)pN|1yStY!{psRcRs{%d20!-jze9tkk)ju7vr7o2HX9B*>O0Ax*mf$(mdgLa0(|40n!;YeCvnJ{-QCn3|+)6?g^V8I}<J@=%y>^YFcqh+AF=i<>M>Pdf(cV}@KIsOQKcYOPkyoX&xk!oLtHtIeJS;m-;6+>JYqC^HqCilJ@>Z1MVab|filgXAxM;;oxcHHU>ZO+rmu`$oH;a($^LV?4UR-mLwSOI`Wto8vb8m8qC|W||^G%u$w;zvWWj!YGq=q&2}?Ta<IJ-@EzzL}*@eTFBIRxleDp8ZlTUsR$oL$SwM*4bRCrDZ6p&u=lC64k?)(0VzbDFbm+xUA~hIV?IoHkYfZHus}Kq=~O4tb5SO=vbq@f@?;cIcWp3Sz*Yz!{pmPt*MRwB@+7p}63RKrlhBJhPu~$4KIeB6kv6}j(_6r#a!<Yv^?hF`cBd+&>PeEkqCE1<GXwk>02HA(9LX;JQ-ZUC6)6vZRN-M8;pQ=@wpDO)!5-g+_WPDVZZr#b;X7i5xTsB9@fP$I;|6eCCS`o=l^D4kOJn)Mmjlur42rfQONh?E^LjssdWb!8hTL0McuT;3V{USVPr}O1zcLjjiaH2JZzi}xB@RlnGi*$2RV|^0+NfGPPY--5w~6aE^i^~&T~hJ3aBfPklK0p3K}?WtRuK9sZsXQty2uA(&J;Jp)7xz*7?vKix+e*h6OXFhnboK3qgPr4`)p^rxBbM%V2Ud`=D(`6nnK@)`9PSy;NktSSMguF2ky)ramJfsxU-k_VWCk>b2F3QYGOb?#)uwKr4!TJZA&~MZ1O^Nn8vY*xjeW)8{BXB!kkg@@!Usgowt#}64CCedvPK$EJtvpz0W{sCtjUN;Ro(@7&M_eE46aXnJ?J2;EtY~=1$1ny!!ytnv5O%fc%3)bg)s|lR7m5jV@#enA`^=L?pi<;Jp2-oE_`m?Bx`kzg^a;DzgWe8efk2$|mM8ToQp=Jo}(ic4WZ?>N3;@F<NG-uSh4I`iHVf2Ak@^`pJwxB=jR{!-;#23BvZ$ic;WmZRw9bOTxTqI5K%aSoUcdu5R^^ApZ7O2+>)Lf~f1~2wysa3qkqW%{8z(P!%cJH7hd{LjfC);k*&V%!Bb30Hkor-8+kDpMCqt8KS1F9T(F1O2WOFl^Y0M!)liNSP|L@ib<?G#-Yfi+(4^Yff(S-lKir6x0dZg_=5VYM~j=)xyVLFc7Csu%~h%wDD0D-2@g8Vq|A`5pgX;|8_OcC>$eyRrRjTq5D^>(j$XqKd;Jt0&68zQ*EnoMwT?c0Yl@Z{gz^UmC>(ZF?kMcx3JQnO)D$u#g|w}Bl*0n|{2CY#f<Jw02<ivh69yTPk|FmGl+9=Zg#Ce*R#zNLM;m*=4v00_#lt`JV0ZS3u$y5e?6)8ad+xTvu6Zu(olROu^Hc_+;@JIP?^l9Kh16b`mGwrxdo+kN+O3nz+#EyYlEK}7o*r+lG>sn|J6rKU@lIM<+wyx+J=&X$%%q}wAK+X`A=-s(Gitn<a;7K(Z?R+fJ*HHgKZ<I7kGVWK)(lHNO4^K5s2fRUygh?ld7TgKZ`{-oTD4BeFh(;DpG&Mc%@i3IV36`+=&YAc&tFnm<p>0wz%FC_@qn~9L9|zy7GmO_8R;maPuex>BsT-`x<jz4^bzXawr|MR5?OqxEzsPd$=s{W_>fZZ;o)W<6U0>ni$6AdM5-MI6P-1fFi;8ZMY|&(>-2}?en#4cXevv2s5e?Bl6vm$%si<;U&vV5aJpR`AanO*sXS>~mRbpo$6EDjHXCW5i<dzHH0xFYrW(F3j7rN^MgS~2CcY&=(GWx5Z{eZMArfRN!1Rilz&hY<97TlMm*@(!ZDw&i@b~_Up#Ue#R}OvEWcAUbDo;ED9(LvKEQBT3&bXT&28{cp6hR=&wf~R6<SbN>p;uG@>F<tXmU~ylBuCytf~1z_+$E>t>4zVNHJPK?J4<44ah8K1VQD1Krb3z4XHF@Uoc7cf<j``=IhC{n@Dqf~NNcP7ev3fqZ-egxYCXmwuRjQJ&`%iQdMimBw3?gKUlfHiFVtVQVmM=enJNsJy!=YM5&Nmc^VkFVF|<jZg#+eTFP$zX`Pt@rLlk)CTgnk1g;moUkW~*3G`n;6`9^opw?C83aGXe49pvozZf7PLxEzo;XsHFl-22a{w-+fij1s#Cp4)5nIk@)Q^8aBlw65oC$?P$ZcLGKv*SP@*0Ki0K7&riOncEhZ4CUDOj>;Z72RqM0B^OA^JQ9!qavw-YqBAg1N!GQ&&e|R2esKtJ_D9ut3ZQX6as5d<>4$CY^EORSjj?h5SUji6)z)VWmJVhV$NOZlkDnUvxXteTKA;<n%+S}kYX3#nTD&@AJaJ%P2{AH2pmdT9@W=tv(tV?nKMux`*Sju6TvV$tJ(ggD+(E|Vukt1=N>U#aRJK}FIXBhvn?|S<1181QAy~t>ERa1DdqmPYiK!$V^33vTb4eC(+eQ9DIC$_HB`d#rr<Qa?WHm|mvbtO+8I7w&8QdQ9tSE!Wp|3}Qc&H%qKyTlga@-F+6XhGV<uXwtQg%~_0R+pD=qO$uR>=~AKadwz#b6t4&Ikjg6lDW>5gBhSeNkZxJ$*zog$Fw1kURlX7SEh$=+wS?n)@{%$38r>1Up0eHSl65%lKrj-n0x>g39EMYvHT|+O6F~QLi|cYvgoDTX_^rLA9eTT&ycgf#nz%g$cL@<Yk>kP~ll8@FR-hTz~f#rp7m{^#><e#0%A`3f)A*_V`f_mcDo;l(3Gxu3PSGe(4<1FzVp@{APYswGQJ)aqhMriO9-79AG9mz5rycNI^SzFCCJTk0onG^DLk^LwpSgwWKE{RC%I!)^o@aL(>UUj*9Kn*_KD&g-9=QOh?1V_3-Z{xqi!?>bJpq0E~J;7%->Yu#8VFBbTJpNPVdKQ=;iR^;=oN*wANt9}(=u=W?zX<0a9jL0IIaMs#`N(^M8R2{k;k{~s41Jkr|X9@h_EuQXk6h_Vq;EA-HGxnoLXO#2m|%8eP7iqGD>@VcNNx8`X)J}0>p;v!dQS%6t<?Fb`)6@saZuH&zC`QM`M9NM8zfoYP3*jiVH2C7jH)o+6SkG}vO?c@4McnISsPB7N6*!iWJ_{3MquCpvN-p?BG3Pe!E1ddClGds`_CB~4CVtu8@Tp^=^xKagzG)@~j;H-s%OXSL&q~H8k|AGPj;0CyKWRFQ!zQli;J!UwXRm9>Fiz*CxPA~+?usb*?s|*0S2>KEHK7Xl681V{B6vi)5-+k{#O0RYMl&F~g$aRWo#$eEoLz6Z;vbKcySo@Sjixc)(H(6nBllJ9aBWmbPI+Fr)K}t;i4~lJ`Wn`%Q2lO<~o!e!bMVJLK<qYpWXDY=r=7)y>2QUT?YefMk9dzN|j1cdj@I(~p#E-<e-)ymUV|!AYklWWo4VJ5!uo$GJFE*_)>+}SGa$QFG%>n<?+mSocalaync`>zQ#qkkX7PSB^H)mtNWvFA|YbE)N$!)@cj|{)8ZSfAhI9E3pQeTZ#%j<;%M&M|n%MRrzs$dQbfgIMvhJ0&Z(Eg3@RkvjhpdiE-@_|DiTY@Jt9EViI%x!q-h8y-oHFfoKo7`&+cDAH}Ddu@AJw7a+Jp56=)O)g2cvC(v3P)@W#a{R|6m2oOa6qAB-=!kN?10GZ*z;1!)5*|z6s&r65(Xb)L9`b}rN&=&0S#KEWMm2wtI(!(k9xKTqo$KF+%GqilEmdnhzRDR8kV7Je?wou^C(<~iC7u0^M009m=FSL2s19Rl?7RS!o|R}{4f($qYzy9hkv*)(#Wkx;PEWNDV4(4Y%Qr_)OYnQ;zs}?GAA^;R=EsK6Sa*pe5>cUg!L;TL|*xpY-}DXazrb=j#(o`z2j)SrlSkSTFhjo`(Uo!*P6iWM)#IP(vAYo8a%G-RkjSw;V=R{h~L(M0yLi+qY4GjwB?*wB2sOzCrmb8m!YPba<oY={a73w{;5NGO~PX%(Mbq>9;o{y`kk-924?2t1L?ZJAWg8Hf{WBH4p0<vK?U4mDCW0{nn+0gO*tPDfMDh9s&bTD&>r>!IjN9gSjoi9{GBmJC11gpk1*d%Q*Ov@e-l1mXdEwKwe>A`b?n=>&nalNA5ZRg_gfNxR96!Go;(_{6Ew4$X?+j?TqzlpkN96jN#I;8HT8c<u<QmbM%NoZ?QQE)Kdsppy21cI&jm{nGIx||;fM@?Zz)}UOi^d||G!Ak`M$d7rX}W=K}v0D0qt#@<-Z6ZO%Uvh0v@Is;0c&RCv}#f(_<IR(Hm{9!oLR6aATe7La2@~7!*}vz_cO%S2T%C>~Rw`Sh`9crrB_Z-~3JN$rIGPS%vL()bFqp-4vRL$;xR<gy9fCHXDd46|?RDu{^IShw%&iyf9iEJ`h6##6<qffpCvok{ZA+s5{Abs@=)27h4Rl9G=DGd|x8wr`XSk{?O4MXr<?{<Ms14r#C>8T#GF362BxvgJuz6w9%1-FB6Xpd|qfHc3Vj5v{!k2<Lj32Og3fz&rgt8n_s0UY77e90MrGG4K$%X?3G9;*Co8zQK9J{XJC;BwqDUukK1%Nu}JJl>QkTTEMQ{ek}&0$EVvNQ%maGuGe}}S_Rr*C$KUGX(MKdKwJeLo3ZIEkk{|Dh9<pZ_j!IRT)^A9gd{F<vdBBPoywh$@_LCDHrlyNW;_ZPJFD&@k?(tQp=%N7I++ramX4Qc)t59l-plUu0np!lj00m>(DOxqP6U4Dr+Z^D5)YSzpsN9WEH$q=gZcfR_%d5Tyk_n-fcUR1^fCAq>s6Lv_`G2y`t7bZw#QQyyv2ywG5c~-TT@R-%(DC5z@vbmB14N*1S2x3Lf)geI%RbQmOByn`1&)kxQI=l<)zTcPg^+bA2mV#M4rOF-Bdkt8$DH>gjSWOmwA`C!q#MValUG(e6Dn2_cB{)xF-kAR8VMvXdF?p1JG$a2L9DS3h-(cE?#A+NY7Es9fWbI_%u5v7=AJq4iQA6(19oXNG!Z<M;^T><@tydXbv=kE+!Y%nQ%FRM!vG+D#Bj!O^;ri{tOi9%l>Y`ES!v;^6du{u>wo?uNet%yx#-V`ZaY{eK&Szv95aGkFLAIbGfF~GEgl(fay1%){81p}Tfu9X&FUcr^;0QEo#Hk>$6HDFde9}JvLYKWe5T&&v?}*p6ksTBlBFA<NJ8woT1BR=LPza*v#<PXG<BY@xCkDAh@qSr^5GDvY`jtRX262)RsyT&dwe(|SBDNu<F3B%RAK!KwvOASCzyc^a}u&4l-m?lo3<p0G{wg`Y0G|>n?3UDtPj({OBYyhAvld}5NGnZmzJ|y6(>iB#W#U_YJTnd+qdO}0Kc^`ji1wXQ=F2q7u$X%{{7eD+fWGug0MS`{Y)*XE0UE|)Q)G*mB%NX20oG0FKpJ{Vj6227JxCPtkNnJjB+^BG``ew3690TEgE)&)fO{{oN61{Ppm2?tbVzt(t&X_4GcJoFy{HL8inZ~zDQsm4S!nzpAAD%LB$fdpV3z+SoI#`{3)Ik9BRA`nnepr4$?yS6wUK-gZbiGEJ^ZFZY1aelP(?J4DmmjhhxfC7~DDF0sSKdd?9XLXxytu%V_-UEzJn94FNdu@F2OH7@%{bvN9C&SijmrQAL{OA?{RJy8@w#3oXU_rKR~IUC1uQ7pTG@cs@d;NMC*$LH@u5?NaB{e4Yp@fZzBvWkfPcm#p7WlL|^aF`QuF*%1A2X=Zx*BA7IGqs^eN0S5V{%NpB?BEfdzQ?Z6oqUEGDpW3*a(O|@Wh=tpBxg4d>>n8Hu1a*ZOO_}zh8Q@OuKip_IB@SdMJ?8x00m*eR+L6t$Zu{Hc&9D%arMnFC(-V=kZ<}SUxIE0r<|0Q@UM4MYPIrhIXEomOGAf4DM1DKEV|bcl_G>lRrz=%W4qnm1edMUiG8>G>){yuRHc1asVO9bgUNcH_-9^8lTkc>nfmMi{^Y?+CE9md$%!z3Is2%2?qm%v5d`16QK+ocpnnPvL-g#?YKsxBE{d*7F4ekJ1Hh2hSKE$#kMC3vja^a|L8#bN36iKu|^<XYud|cZgVu?>JWrdleHE-$VE|rsWAL<#<Vt2XI*QfMJQbm+Y5I$ibOm~B6j&p$ZEAVs;Cg{<tLWad=QR=LPt`ai>^lcK*im!mj<%eF$VP&=^rPfF;539}6b`NQs`EtVG5l5utYXt;UzH~RlX^fkxzIVO))1V;WBeE%>6=dUi+aTcI-RAh4OujFCsM{dw^>5Uf^gL0d$s?MRx?JGz40@6>JU`2h1yd0a9v#}2BWa8&ppJFxL{h|ryMKi6ac!XScToZA2yW5uFjL#VE4pJX_QL)9ux0tRnw@+zA@Vu;X)GA;d+T)Suw)$DmZdX?4rWxGC<z<7K%9vujDrfFgu=A?_v1CoBCYqksW8bkDTeTZjI%rjd$v31ug#$_JNkPT6ZAvw-p*jgEpnR~p-5!pJjo9cj-(KweMu$o7Rs<#WtsYo!@*6XdiRjicw2DeBv7dzF8G74M*tJOeeH5D^)?!CeFE6SL58L1#K1t*<b!|TSSzn>o)&+xptQG}rg>BH_Il<+TraipdBncK@dQ7hCo<lU^qPha#5!;rX~R$h!zZbfgai5FFI2(=)Bn@?7e7{evL9(-sj^vj7~`#O_Ie18CrKZM7K{;iIkbV6otL?k!ryF761X;Dkmm;~1hK*;?>16>s-2pUcWbDSR%F6Y=of=hv0yUFMAIJ*z!)cI0NVlC`>`r#8S|{uB1od{P3M;&Y(lj$v{bwUIYYC9+T_c)ff%m?dg#OqzxZ~I2+fxjkyJP+gM*7VU#>%ibOOA}sf(u9Uu@N#h9<Zk${6D+Y`g4J=bPv8PkQO5LG_qId|);lb_hVUYssXwaT+>cVnv`=;r$O05BgqgdaDIu4ak@vNDEE|ZPOBW)uHc<3W+|)8SyscEuWmrTU)nj25_jWSR-$-29!^KXRQ2OY;=+$+rA8b5dU*nrm~Z?`#uQ9Kd2a_6&GT7YA**8>623w^gyt?66B52cltPW(3?aCvtU=Gf+51r@av*ptprHskqH$R?y#R<bzu!_WySHf(`^8W{Bz(!MY`jkCdWt{dw$47o=P;aki%~q^*eD|Xc<{Zp@8tB+sINO^E^^06ry(Kzt+6KCXS2^;390WqjQA)AOX9d%xf`yDv*51@MP2kkVW#(?)R)gdwr0-f6kn_W-kI1?+o1c85CYZCvdSHgCEJ{h~_0v{R7F+NY?X6o+*pCvDc1v58>7vIMt1xa0m55R-BtBiK=>Dx5uqP_8LnLC;_cT;Mp3YS5OgT0^m?FwT=7$>A+SXu8j~MfXI=U0DrrFMgG!qxBI#hf>;+}NC$baElf=qf!aIY1_)@&99}+1^0ca7EM2*3rT?!n%4xnpKND=6w%~i$I02f#AD>GZ)sc=?E4raZGlm9F=9uDg`+zCaqde;|C2VFKHZ1XcVM^kspb`^V18P7431y*2pX9^E^>bQ~a{0&#o_I;}!vZZblYUZpu=sBpI?ScSDGjmRU1G2Khbaxmz#}Rn_R{W4s#vsyMHI3gHbaTelj||WoeZXzjv@xDq3;FnvXNl!*ftgi?wtfudEp#SrGn>qhT<@WrI9K5rG03ouuhURuA+TTfOu%6D{(6_3dgH(;W1?XoYZcoe>lAc8UbjBz4It=yXdU{0!Da}Ag+gIH);B!L!SNuGNK&{db?YqhqnRPl(TV|{|J?9%a4>LLvv$rzs1gQctatekpteyt}jYCRw$`CcVH6y=_YZ6yZdH>n%w{q2$W`(w~x=4CXQT=c^Djmld*`+nKXj(J6cqJi1@mWD+G_VqS}_7XY^cBsXWj|IC?ad{^A$uhrjk`R^(?^n!!v;w+3?v48Psc`vRIHceDY9Qn1}x$BXOYYoi@lU%>8iG!ScQRE2=+8gQu6d0Y5%BS>lS*Z?M{`>O8#_v6NuJM5ZR)iYxvjG#HIvw`)LiZAdv1zDBLSOJHzF&ot6p`+~;5Q1R;T9^^o9DuD6nPJnjcP3`ylE>3!;y-$p@WY`%CH_KDAekV_Cys|#7Yy|R9=4`99vf6NYzMZ0gfrl7BRu-1#*@0^@=Z7e2uUwniU??*FW1tY7bJ2rEhf|rnyg(h`6WC4kpxGDX{4NcCJXAhHvH2?==)eXj~)@=6hXJ14H|NWB2YLNMT#G<vPJ-1<o7EQV-76b*=3R``%Sq=v1p&<dAnH3x?yssfC6M-om0a#4#(Kl1_~Hx6IjS3OzDx#5LqlB^j<+RbvLg}s)Y?d1$JgfQHw2<$3Fxh==6Og0PsJj-JZ$ikinT36YZ*w|69B`bM{xJ;58>;r$eM+8${Z8#tkl4qc5O@2Vz9evoM<EN=oFwM--E-#AO{mqliC$&yik^Gue&J$ynV&4y2DAxQwTv_IU2Q1DvIREYMn<#5!Q{=>Lg$twyAc58Ed`?7<<J>0FsJ{=-$u<U1~2sR2fc?SpKeeK1(T2B}@$fhkPTE!;6?>2&%_q^tx1_18&gyh%<NyZDU9d+~pt6b|d<5B6hBgLlyPQved7guM4~4(x<D+`dzkL&W#|A9>4;Q2j-vl`e3lx++A4&lm#c5<fNaB~;bl_IX#F!}f%$VQ4N#Kp>w^@!A6>Z6Cp0?~JqZN%nc{%1+$BtGo+K%6ON}5k~t5rnpLlnS7p_YJBt2f<UZ68s2t`A$-U&K7_TqrrS3_=2;8mg}dh8t2S2xqr;B@Fqy4ph1}0=9L%a;X-Tr4;Ly+W$B<gd|Mx<_SsB0HU_GUC9CLv$fQPO(I9KlnSDPVy=-}?UK{_28{=B!WU-M{eH2cau-!ZEfMwM_yQyYy5A~2!?+=F4T+~{*^YbIr1A35un_5~Ip*p8T=qf-r?-2BqkFgT@pwInn0_9_8~yyZq%PO;cK;rOp6hG^}}`{o#!HPg+BwClu-7j@@t3#eGD-N67&@xqw#-wHNHYZTtUOcbZx#rR-`Zw&hJmwz`>Pj22ukxxMQW)+(X*t0z7OepNRa&3j__8zJ`%9kK8X`VZx{gJT2?In4$&)0lsS856U9ziJIIoS05civYvhV>1Uk2M01`N<hy0T!WdX9FK6bzDOV<UnKLQ4bSsSp-*IUP3@4q0N%?U81}Xt%LW>=Rz{&I}Ka0y6b}tAw?EZf7<+0$7+OL+C<98c;lzvJ3#i+w)X~>hPX>=_ZfBS+@fs&ZL%%KI@x2!DTbpL0gUZ2rr!jK%Rydw;PvjYh(Kn=Lj}mO2O%pUg>o$u6)b1jn0K9j_fna-c--FJC?c(?L-9MWHwe?6=x$a9E%W2(2@Y4(AbLwD`-U9(y<1g=TzBOeOCW5lV0NP@O$<)Jd3nX>-s+FQ&Wax#G_N@A6CH2Wcwr)H904+3lxb%z6DK=14q1XJ%vwNO0=a}M*|_Df_^r_6hqvrNq(98i3|kt&jOhD+zbRFR0wb9rWA`^2bpl-LH0FVwdnk_vM2?cc${HSC+JSx8Y6k_#rOV6wAT37<g-C~`xzoAm-8)czPSP0#LW-lJ#2gKp#i!D9^^t}DD2s#!IVe-=!a(~rULN--Z(#nCaY+id@Jky5HK{mg?+GoG*DEA+U6dm?G0uXgQXiz~gp{x7(nk1ytBsGY#cx@Jj{9^)zD9;)nTf749Q=*T+O)G0JugF^4CPx*mR5N!3N)@8OD2l}gd*p}F?jM&Br>LtyjFygM*)SCDk|lVGAeS1^cDzfV>qcca;$nAGpLZyWYAX!f#(QL$%7<=gNGZ9Lx8PgQ>-?Q2PXaW`^V=R6w#J%11mwq>t}e&;Ss154osoTA1-8pkT6YcBxOIUXiJ`bSR1E4!81(oKrTk+Wx)#i!xhwux}OVX9HqzCu2nLJ#@FyexI5pUzv?Sot1Y>(Ols14?ZvVKN+RN}fgzIu5&a_K#E>Fmxz9_86n+3WV;SA~gkedv(iAte9OPRL%G7EyjgJuM2fS`XFDSQI#=6#qLenuU?4hdHeam|@o<j;n&r2aWQqx=o3DtYqQU`7&c3?|~jrk2q0Pp%fkBzq`^d^}_?B~3NB7HCae)l%w_!ftN64v^;-FQtUdR8T_t!4ceth<Lw7{ujL-G2V<l57uyy|+=04zd>N2Ml>{=YGWYeADG`(ykq>v!)v$Da0-l=!%iI6@uy*sP>3hh(00c;gO3JxN?{P9SZzo1bZQ~9C5lUt_%jWD9Ab{EsQ|6BH!m1O3@-w1z2ce8~-eNWsDw~zT8Ws`gUqtLW03AgOXs|PBeCaA*hp9+ZIs^RWNw9q|h6!bi})cawcgoUa})$L`KPtlg-G~4Vy0N`};_YfW7T5?00pxJbYUA8x0X^O`&btZ3m5xa>5(nFKd7P7dH4-4tr37FE{oX;lqchqgn%OtY8>hosRVOlgL7zLL%nn`U{cd4OB_nA2sIpnfdPq7fzHoAwopOjVL;H39%Tl-k=nVe&7g^Gv=6vfm|OZYbuIhWfO0sA%ja1aLkcYkJIx%YZqtYF>}xT$Od0lKjMMwY6H29$z5hA@MHX71q*wUrbt*g?b&x00xD=Hbh3vnM3UsSyUoUaNe8qNdO7n~J_9JzK`j-Sq=VEHSc1hfLW_njC?M=x#WcTYEW|hTP1Nz4O;y)_ud8{acPpo&j%6=F)K@}_vYxI)A-v1QT*y6vFJ{RQnLedUF2jnda7n{t*3d4h`LZv)uCc?ZY9fux&_5C&O<cCsFy@QajSU#67Ot8AghUkNLH?`?5#r*Gtfa4J*|o+TG}ogy^-s!LyMli75b9DL1bY{&Ci4VD^MiudvYF?BV$`OJk_YUuBQ6|@=j|nm{qiSk{PNUrGHSfaLdtEN^BU-6*`t}>giTGjDKVk!T~ggdLp_LpYae^ma@$skxlGaZyB7A2%q`)1Ulwl$Z|IZ%;c+KqZ>xjGap;P~_V$2iRnDu8VferGZ^e#U3Ult*eK|d|ehcc%%RkCNnpuXt=|Pb|{CEwN4u*}7Z;EN$c4v9H1y~MjFb`qKi=~P74T~ie$?1t>Y1pCA0ERXyK<qou8TY8t@1Uj;j?mzsREJ09nbb9u6OhoL5)_~BkbWlL_03Z6*Ay#{HN~@Af@COX&4$GQ;Epe<xk6n+v(8KD)$2iIh;YrC>l1R}-eggAqSt-Ks+_@sgv2p10Pq2Q5np;VMgo2<ohV2l^MxFkPFz%Dm`(f6rM_qFE!wp|-6lMUK$9WPOT~20!vf{^vF;+a(~d0>Qrj<OOC_h`X$AjOk|N`kiTwOz_LH(VVg<8$*A>O$%H6ovfoqS8XE-;8a*5hPM?py-r_Du?lBT<8J=?5xhM<a5*ak79NUnWJJK1xFqZj05m^u$TV^?H_AQtV>9XwH)AF{aap{d*=PjH4}<EVuz)!x!s5O3+kv=K*i%-OAHgJEVc0}fmWEKI9Iz_Jj@AFwhG8AvS`3cJ=nBls?0*vD7W>z+ke@?P%%Zu=N;q|Z)QlVgov^-ur<x^GWHun?_EJ<NET#t5bCLzNtCje?Os(6HLcP(cvb!$yX`#&u~L3-8=(z<)LVU6%;6!xwFMWuq8dC6E>?Su~fP3(oOr!+K_fF{MbXGe~{RQ*B=(Pw$Z0=;n!F6o_j!SQTsdAi3|$a}p}Xnp~uyRuiGzWXXAo#y8s>Q&fvWWFYq4YIJM7+mJWn)0j405Pm~vOlMw^h>#UM1WY==Wzgr@2XJ=h<0ZIJtBpp7h}Z}A`QMyXdy9JRnj%0lElf#@*0MQ+C1l*^lhVSf9Irn^jmD(ha;_1W(jn~?p==xhf~-pFr871*{E{-?N;8@s56PULl8Me9PKN%Z5Ox;GlxJj6L{5WU$FZ%vx!&IW-;03*3hE0vVEzcRxgkK}IK~#iPbr=In}oPPzkgiLg)Nl@(FMkOjcDhyVUv=NG4_%oJ=`XZrX|V;TNA#8fP(LTu1b~Tu(eoqT+1QMy(FB#qWm*|lHN`lK;xF`UD3!nM|dbuw@%YuQW!uEuTU$xBn?bju#3it$}LD|urVA%2?)!3l{-qfXu-tJ0|}(YJhkh1OK(s_sgEIXL=ga(qI*gk8umH70m1J>rcL-x5$ZJKS>GZ_Y8kU77(<_>J9D^ddqz)*mdGyF_Hu&s1xIpj+Fut@0V9(AqNm}C=hzkyWK)h3f1DBW;w%f1#-^GDs<2xOFVG*~5So&5Yq157DN6NQqx9Qc-FGb<U%7g0uB2k6&v=vqj&X$or&=Vv>~RtwP%Jq%+tRBY%q@O#L-Ss>!agpgkm0pQgyF`C^M3o}9Q6IIt_088u&`_hKZpnSsIg+L+KDCqTGjpI{DYKNX?HUOGs&xSfFXHu|5wm<bZ(+hsX3_~L5ZQmyX>>4#JprlraR!LS<Z&ED|&_sTh^9hxBnl8pz8<g%5^YyZdsYTfcl8qCJLB22-Sm_LP2^R{e?ikh9{0R&PSi3O>IIllJc-jfB;^iP#$r0xOHwQK}zRDPxy0>c!eU}87Ii=ob-zj6u9Df&?pxNnb$rp=|&tEU~XeynV^sc;iHAqr5==VtwfS;I77E<h^D-XSyJIvz-qi<3OfjL_R;+yA5RZ=6l8rE(P(|FD@o!f7qQ-Isy+f_&&=67nLT@J(<h>E_YxZJ$bVTB;KtBfbZSMlkj?WJP!(`a$?7Yl#1~_3dTCLb4H0>m=#(#AfQ#28)-gxui5+o{47(6<QdV6uQ&?=9Mq1L7G794k=(I3pwJ=&a+HFmU{T){;BrT?AEFP$VPgxo8EcpZc!z0sfLIY8dg+KF&vJVlTu`nG8$XvECU*ch95)K076oJZ*Fwd1(k6Q7KQJ7-0gCSlD>5cbuiRmOm;GwH?+|05;s9#G~p4lF$<J+FA#Z85ZWm`tQWSPpU1Dp$j0V@{oLlWXeGylS-hJ=}o$JuuZHk?79p)?!xYeTLA)8M7~miR+dO5?toEe)snSnLC4CjtaP=%7E}mO<E=X>Jq!Fi`690xP>}NQur7N^}`os0?YPf3fGu5hiL*l?&JL2p8Q9BWx3*r)S6SWu!T;cv?mxY)_^BDlXHD$m&9uxd)mq(EO!p{-XA#X1kD0Pkv)@3B<JTmo8U1>S_Ge+Ovw95=avbP!~Rr@nNb`f5j1)RV;lyq5ucytu64Oc2(y_7YnSUBOA`=3Sa%p8sP6MMUYi#foZvVc&r0gv%&s}r%dG%w<qQxyW5L4t$83yAq!a$v7&|^J_f1N-uapBGL*UASo|N1&t<Hg6^#H$`KhQ%TRyVHMG-N;z{{ga_#vrrpdOggXB6_<@6J}%D>IXJMDgUiIjghK%R`rCBG7R_vA$2tQN-V{HbN|1?Jh0wGImC&UhJo4P92D=#%D4a&P5b{&j6RXI28aVy%06+k50$xpSt8$1bj|giZQ~AAp4>#ZErJR^(`YALuZ&JSyj~Atj`}{8mO+WCIF4|RdN(x2+0UO_XhB1iutV8=~Z#~(75ITDQT=R0D1iL-hA9lPoX_;{EWn?D%a5!pZ<5bftr{mH}xgnR%T=5OD}IBND0h67J}NH3KFKY+OdG8-8pwFi)%_XQ;ViU2evJ-5gGa9^mL`4MFrk^m<FeXfL5PS7?2yFr8zl51L%ZUPrn|G{9mAThwwX=3`CEzioEojP{{$Xff?9%MTGmT9nLw>u|?MWI`}E>Nd=wby73^^?!aC{@dDMg%dC|)whcuOh@eCzHuI>sF-c5|2z-<g0yGVdrwUMLyPTMuVwF7wEKO=C4}0dwV#Syb3B9kDT3_YY8@dR<5E|1DJZa&?as0Vl8<*f&DoVl`dd?b@d5kJFh}w)AO>xfLDs+VhX`02mV1i*tkYf;HYfb|9$#S8&cBccfMJ@+Ln!SOOW@JckJfz0589uQ)s@K|>!)hj9JR|q@uMGL(CgYZ5A?@3~Gmiw-6+mc^;|q4X!<QhHtS|Uyx`oW;_8JPs@pOP#L^Pm4Dx})yaD@|g&Jm_a0o0S&WRZs~)=0kHX`ME*`ef6U4G7d7?!JRn*$Y$=iZ0@oxO1R=<3Pmy<(Hy(4+G7W%eTUf)5uTbZ*or)f$i0mw6;bVlSw|`A6_&|0cv$T6f`h%(g8pLoE$`>4uim9tRpnl{j1jiqc2r=xm{2D_ugCPXO~i@lu}BvB$buHi5C&9EHFR;AOS4_5poYfXn_#q|F<r;Rq|yVp;H2~JbxY(Ntkhlr8FoUIB?*gMu31Y7t4o-$A?E-EuaM4r;m;xm`6vm*3!^EK0G`$*oTM60}SjjD27*tff@$mD2xCTj9MiDDj*XEB(p()YlU$zih|jIaTEy#iUSW2B?1K1pYK0)+t2EBNE{pw$m1|=#-?c+v`*g7>&Ms4ex6sIkc#fR2qV?V;{VdnbPXWU-qPTZXed$R;Tt98R<doU_teej>k9c><Z-qmvYX7>&s)gPM#@r5^^g-P-sJF@tHQ4D=DNVVTwp4{Vr3=$O@c)>S<7C6yPK`sD9Ag%EgpS2KE1-e><=17KxAG=s!npOZzV|grT$mgzt2xI=#u51hklnQ7(qWl5Olb`4Ik$Ra??I`mXV&$K=yb^f`>8Yu9&fF@TuF@?)J-g+jr~w`<L8EPT6~E-GdO^-Hi!fxvqlD`<^grg$df$;+iox-wBmns(bRAAm>um$CU3wklDV68S&fZjLB5TPKK_rA1mX=@c^Mi8>Yl5f1MmB%NTC!ZOp@YVSmY#h>ZyJh=KbK272Ay;h%fMZ0(1scyVr+R37{g>^HxFf^2i~BB7z`m-+@jk}O+*TUS_q<x~qT+<*J{cl}?VK+lCNGS)_4##Bw_AhQScHD33iJa@p_P#I;s)MVAfmAPj9&IS{Sn9B@~9o^-A*cqWebuj)s^FBcwJP$!1JqM@BxxVPkJn`y!d%Hghb+<O;-N#~qpobt&&^bTLPEh31BmJAEI5FgA=smyxjx8*;`|<+=*}5YP(6#JWH>RE}F(xBAY(y+VIvY$QrV$il4mRAsWs+XxE=dwk53keRWEuYLn_gN6WqNWP8P&^B=x^j!SM_fF9KY4M(4k*AJ=bfwl{57`@20<G-S&K6<m7_WHtM)2PUaLs&S^<<+Y$FZ+((KM6mj%Z#2W1Ngv6WsXxp5GwtTsdwcA=-t14kR36<ulGG)ur59U6YN?0c+?Wj`iOiH5nGEhHJN4tFLHYa)<>+J{o`#;}fYwPRtcprSQ|DSVTueGV#(7YnClf^jml5=7<3G?h-4v6Z>GPwZaPM8OYCxRmGcMl0!sW;zyw_jnq3Sq|gp07Ure}9|ny2bbT%Ur@7L(gxg`~IqN4Ovb2pPn(MGJ%i~FIQvfI;YL#!a~birY14~CO9H4L|$M{u!qtx4Hyj;MT7{&aZD%+idB3^P-cuc4pWs2lc9n|;}o#4P^1`96#@ZFjA&TISaER-kc@x`Q5k2#GxA|XZCo5jjZ_dYP#I@K!-A6|7TAXc6qOf}Oow$OJPOoV5P<;$$T@a88bDZZ0HlLMdSGCa+4eI*2)gpeNRlj3KN0q`ZrRe?l<j^$(t~j;kF&&CiR*;SZ6xpRzV>@&@uPd`p9k&Re$=hMU%2f2pPKx1Gh6-arf>0g=4hXNt?I7Y+q<#(dYZlKFuS{@$VGP&U9PLDe^q;moNL(q+c|9-IpYow-znEYOE5;s6itf{?wtJJJTQs_FoAU!YPj3rIFP#c#yH#Exrgrqg@(M8hQgwyW6US%^eQed$4o*0+nOs!FlgShzioW72-BhOg0O9XEp_w(j#R9~)=EC30UZewVE_~k4T|L9a6A^1%44WK5gIZAZXR+l`AzMkz%wHmZpwHN5CNG_ZH%{o<N1|;hvs{-x`|o@t}+S}1{J7Q0d^|E8h6Z4r_s!0ynBbdn@^s-Z#b!;-Hd!S>Zfj8*`S*)Vu}oFs2xpF_-D}=T?eDHXBz_bmo$qxmOv}w38DhhUxtoP+*Ndepn{2pY4u0~GWeW;q@nOvn2+(#bh|8lxn$XhT4Oo>z=uiNb!*OYvsBs(s_#1qMmd1X`m3-4<K#4*-0c>qn{H+-1E%W5AhD-p?_V&!G&P-P!XKdQ=^Kqm;Jl>jS;_~}i^c!D<c(|?m`mRIFtWh}>d53AxK-@>{fMAr!~%@Qk*y>mu%fRGlq<q=pRKEufHV~Qo=Xn0rGV*n(}lXh3i(u;&*1UmNriDmTq!BDE?JaC=<6w~e^diTPEzztp5StSe@;>cZv2U2Fd+lL!6O8=1^`DOVKm5{d`W!iQU7HHoD;5aiz-mgk;z554R^r9Qh*KJ#<fmLwTA#d$;*IZVdF_tg%b+yWbGnTut4=*07Hbu4F_9m)NnE{?kx+G8P-8vTcy;8D86kWT@ml5R-rl1)TQFdg0k})31a^w5wv1N&W7a&VLz+#vg7ci`9oF|$GzU{6&kx;n^3hm89~rE^V?rw$7r?xJV1E9CZKosu!~xTg=?fRBHIu5e=<Qv;bG_cSQz_44KMdMlqI$)Q|}GyN&#zXL?a5~#JFY^n6!A<E;!T283xreykMMkgheZCtD-S6VtNPIOkE1zi^Li4=6LU+XqnP1!7WqABni_ZUf9+heagxe#XDU|h`^rvtN#lgD8J{%27Uc-FyUA{SP*;MN1W7(({2->*(PRXm6}osg!I&qSwc+-jI-j`^@iWgEdQB=2#=IJK3X-RGN~+Hsw=47AXg{)W<X<cY-hX>QK~$NP?rV977;G**JyISYTDZmv6y1zj0(r5*7g>I=~ttJ*=?ABDuA>?MC$#2?U@u6E|};Z=M7167N|?GlQZ%hm+#f?9#K)q8M6%h5Lm940o+jA%r>qz`y`)oK2JO6na`20u#duC#f`KR+CuX!TcZjVlRL2Y893KUMgD4zgIrTWw(*b%S4+~uehMTK<nzu~TmcgZevznd7CIH6`xUxBX2q@=&Oh!wr>PbvPw2i>jHZg4nC=#c#6q(frU5>9udXU&HNYi3h*&iJ)GL|k4}ZB8lZQAIHx$uOf%T0?5KP7*yI8yZnma&q_y=kmesr$(cUF1xHm}P<DOFg@_|;lVyq~osWBDc6Hfxcf^e8sh>FOzz{*S$s)_0z^$&_}0WRG1J;<N|>0u7QbHQQ!4oI#sk!%A=8KLgG)P77{Mis7vs!L%SZ^h^7=_E_@XkhKgaqx|3e*qZu>jT(=AYjH7BOVg*0*PkSM53+_|oG2aKK?D13J47+Wiz_XdjO}=EC{eF2xueV{JNy;c_kGAWZFstIIB^h(*{&uZSYj(xoTiw4dDj)5CcT(n5j|CN$lis{;Lr+Xi<JiFE24MSw4D;F^X5ygDe-Im8P>`ihfXCqI!b(s#l4Hnah3sc0%LeWPVET76`YXosL^(m6B9Xa+N|$G@ghRgrCf6?gaOiVg>vhd$S4CjeLNXy^dJ;5dR)v=JZkStt#(myIpwVe*+?u7YU!Y=CKzpJJT(ij<fGd0vnC>?cCSZ>itf$suKJ#V4eaYfObSKF)RJkUuFsB|CT>CLKe^98t26p{wwKRc3HuLQ7vRHh)NyFBNEQ6eA>J?^BoJaq7rx*<1OZ3#=AkU{R`b4W_`+nW0Sj#D34gq$e{n<iyTID%U1Q2Bub%-W<RB1#NGa0(t5@{qR{D|#|7QU+F7knpSu@%Xtf6)l!HZk;Nd9@vJhlxU%oe)%C;t{1O2`5@f~*(1;{;<eGkfhm;zNDy7;AFR$)@Nzn5#p$KV{$_gP+NhSgEx-n3n5PwIo0QtX0&0y4l631c&mF0cU-Ey!us*1uN}Ckw8Ech!0*UH){wTOBY+Tr_4AynOubY_M8v3N-ZAT#2|g!$VhC1w$Vh;@J2b#FaysE!NT=caB^3m81$z>@y3!tx+^H2?uHLH^#)w!+H@8@=`rv}x`)5fN-hhxn^_TUs2=>%a*xElB@~Kb#0x?>-1N3lA1saE_*YPHAx?~~$*(%#%DVSuscm-zV^?uo3D8Amz|x4lA8nhqK1)J|8I!k+yF3p2g;qi^$6?xhn>LQ8A^O(4tJvJ}ha(j{yIxoNmZ@n;J8^BT)d`T30(19lMn3epV4tbjjlCS2QM_0?Q@pDoba~u@o3(}B6|fCy!K#D^Y6j!`_*m9e?g(uvBFBc=i7%ha9mx_v{W!>!{5Y%s^}jJb22HLl^GWxiyxWTW;z_Wy_TtbD(-#Mij*D;ta#7Tj7DHo%g+N3`zs4*yE<eJPc)y|q3bZyMvrwkhprOH?CRbveSK!6V@P!t>-WH^~BNESuEt$E-l?wH=<I(+zf~ZV*F<YUO-;L9dFI%;EJQiLQb^|CT7WxbG%k*1A6q057h=@!Vjk`h!rB`{@WhNe7t>P>Q58@Tl$eWnnJIa!xi|u-*ymU179E`*bR?5v+pO`ap?aR1)wb3HE#g8fq*})l|`u^jm5>~FKD|wpEQKZiYJY}pGTAY#+zj2I5zzRwT)Y^kptAeYhzkbnwEmw+hR*9O~D|c9Jp#GWwxFU;%TbzH1`ee7_!tTpqJyDs(dP1axmsr|@Pv(q5TI`iF2nx-3zaGq&4f=N6B6nBBPRciDM*fqsLK_eAvsn)a4yW3DE!AGaq1+F<sBixnC206*x^ftvWSw_Z@c<yyjYH%AEFilVY4MJ>y#8kUrd)dMu5cXgF79^P`{Z_QCc%V^D`F@WW{~W1?`7`P>?%HWvpU)J<I_217yz^9*xT!`#rT}nOSuX5i{Q^<C>x0JvqOf*=qO2B&(3Hs!Us0Qi)Hy9jcVxMR0|k@El?#Vqljx6WLM;4@XT6k{)x#fg5UHwoXRt;<p8o-axIgCEq4MF(k{PZFwKn5f?!DzaTC+#>N7R3fp{@XEP9y}1Cu{q+}6uBrU+RlB4u?}nEKogRM>z>7KOE&K`0YQbUCiak_4*hFotHRl0P;L1H75_0+iFbbAl#Nv4d@q)-5-L7&V-Ri~5ypMU6Xp*1JxTBFndt;2mzdzK;a!rxng>G%bO<8LL6mhwH~!IL#`JWrz=2@q3VL?>{Wpwif;rgFA=8tJ;_PED206pWgtXodZJt9RUVf+APteg6LJj5DwIQsH5j9D4OkgRCI?$_PVueVtYTS%S_^a8D>$$JT7x*y*C1YWW;==3gTw8JFBrDgDPyY4eg3f6VQ*!kzQpFR46(&{ZVXJ(O5F6GfZSeaFr!c8_*!v{;%2UQeddiRlkSvyk^?gA8g&jbc$7vh7!8dY4rKlbr+?9Df2zgF;2P#fVK-Opp0X|fB;jbOh)!$o_4mpxVIp(_K*&we#%u?7E~F-0s^-PdBcm#buRcT?{Wz7_^aA+kUo=5=_D50!t%2B0i&j-q7zCXiA-U}3K2m~m_vz|5Y&ZH9Em}GyqC#^23$x$T5F*I%{FiR17SobLy5MRphDa94L+|sqe13QrH!RRDGW%-C3ievrjdO?_m~M_Y!nb6%+1f6fsBurM(4)<+(lwg!NQ9p3!FNuXyBd&FwozQRlUQr6>*_$s2!6>ksrxuV&$Mk%uSG9{yl1Dz+^z*Eh1vGi|a_XAJ|Tta|SSUgzgLI$E>kM*G*&G^vPjY_X<J(yoF@0I)6cCm`i~X%@g9uV=!5#9UE=jWVQ{rZ%k`d1F1FmsgSfMzKEX}zwdlGx<$D0CZ#|17l7Ms)m&V$TFDE6t`qHNek)9rjK6$Nou^gEvBS>aSk}KsF|hv=0_NGaYrLZrM0M$R-pFiq@LnnyX60XT?%f8QV5vI)Riii<Z>pngck|8svopXD`>3?$X4ueA^nZOAU-x^*(67hGB0GBX-7u;mzwNn9V|Z;FI?(!^#9K)co4@RaF=pkmPB|n%^SOTp^;ISWu8E_@SvU$Bu4n{IFW9OFI2UtZJ5e3x6fl7d!A0FXOa{W-Yq=T>551dnz)RjD-)|&Xk64T7gmAdZ445{cM5{yc-yQ(7p=lq)47sEt<j|Q&$xpSSjTNEb3eW&v{=L?y%a7P3gc@AA&CvpX4+nR+py_8N?i37T7G}y+{a?wmPUM0G60-u7UbMSI%jSCtN#C`s2%fi$u`olkURDU-pkG#dn2oUfkVB`^Cybjgc|cU0wh~?q=`(t5Cz%C<C&eAr0nw8<^9W1mA(NNyF;2;5CgT_lgs<7{<=Mk!!V4m#ZzqWA0|H6#Eq4NZr;V(*00f1t$vuh2JDuCm_0brQ*IimnMb?59&_rCEs+@NzEuQB`l^-y+Uy019su&~39Tw*~u|PZL@hw90Ix~(R4NQ{gWp9)k7;uf3TJXz?+XC=o$LJUb<!@l{{*hTmwdNZrh!G?xv)0zGlprq4aTuaEB87Uhw5(<B>7cYsvD%7|o`CkZJqYlu{CVtIHaB{*{P}d!`-laNLW`jyK91A>Zqq;e&+9|eX%^eP%=(KBAd@yF?Y1qulr<+g=!|U3T`9h4N1Z@6+KaZoh+iR2osHrW;I}09%`AwYomHyOf67!Y&$Qbjn6e&Of?m(g<=yx%CRknP3~z+g31OQc4qa6+Ksw^}HyTk4uj%88y@*sK+;}8x<QqbVS@F4nZ!ur!{thHrvvn$vIV>gBl@-ee!^NQpY^S;+OHYo3lz!nCfZ=-1skk6y$MvlGikNyEh=I`^p^cEdI&eJ{?-n;i+{l_2bStx%;d#cRD6%V+$^MGE&}bFH%O{p}G*WC%qF5&v7^AZq^&Dc1H*N9&bhFl^)NiZka&f*gD5p(P?z!0X?Ojnrehi0T-MeCZjARPH9jHEQypl%}?}~Hu6CDH4o?>1CxTm4*yvA%SUuXQAVOS~;f=%7$J(2<DViF!}Fj|HIPBH^1?q>|7-Z7eck+|lN-cKW#O$H_drh7>^`TOt!c0mfs<uqrtSK1aC&+>CghdQ=oUF`D#MGa%m*<>P{-Fi1IXOdP5Tgd*Ys$eGZ=!j=MPc%<KyIk9g11^aQUDAQqY=`HO6QFbi-$Ph16E8TQBYHwtCmKg<1Y(*3zMVs)B(BO(!JzFJ2&b-6Vo#rKX1`$myLrlSPfu{PYZ%%ZK&k3n4h7W{tU1f`Jf4i9GT!$#riBTjb_>KM0=f^_;^l{zEDA=OBFY#pg0r5nxYrsAza{K9>F4NVS=|j-Wqzfy*5`pK`lRPgJ-qiU7~hS2w=A{G_-P)S8?E1}*0j84k}GC{GZ!AUj2LyiCkJTv^WD~WM|ICKwQt4*U!%IAcja9$GZ>1p_M3=4T*crjD8`ixAG|(aoE9M&Jvc9Sz5Da@cLWfmv<shn;N>{9x2L=E7dNaWC@?!Ayq+{et67b9)NW{O>6mMlCnFRD-&{4|A{9_+woWLr>mJ-V)s#z1sF+#)a5XHvae*S*i?1W?v}1Zj4-qKlHp3s2>)ZF(tmuISHQJgQny5StiU&xf;fA?%CeJNK*hFXY{lPeJ(_f={VDZ_|WM9El%7f_($bA8k2B66vfDV{Zy0@-_pS5h;Nihov^6g!J(DX2&65o~0K+<dhzp^Bz^6NJzs)6wB(VPL{;f>6t(Zc-C<PZ=I{s&V0X-1T*jgb*<6I!7;uV`(#Bh8P?E@WrUr5&(PE<?T?ijwh=f>j!>shmsje=1wWDN5J19_1={!Fj*-<H4GoYs!s9jhek1&}PEDt=Q=@8Y}m_4Tgl4_wF-Kq=UQ}+rlgd75Ssp;(yD1_L;6HU#!OkcJ;9>8!>WHRXmE8FT<T&;*8I4FJb-rppRT|-mH26o97*n6;Zv4{ad24(}*@wq<|EJz@BHG^K%@J+*{4)v3NLeT@nCCC(EnKgD9D>w&JMFZ=xK3CoS(D=DF}M8bbfD+dB-omjN08TbbJH;Cc1e2|Lx@br6DaOhDlJ=61WYG*KS|XH6!VnKHnV5sz)>T!wOP>_N-aKNP!n`U>TSTxsdnO&CLSuDFy#^u^gjTb<2PhtQo(S-=!tamg^0S=cM#9~YFGM^-1-_CW#z&KM<vlt4E?D+ZBNGy5&#V9&{#B{YJ{>4ZrEb>3$?p95is^;xdMN@|z39&A4^5GiYT4j+q;a$T#4j}lH5)G?I@n(cga!J45fGPjt*-bf!#t}PwnDx~EGK}qf!V*?EE@@yRJ<V`HLPPmHm03xEJs^t<ys3trOQ>7LLe;5D)Ovd96MNFmV#ipj4;_b}WGyZ;sl^MHxM#GKV1#y4sl<a5L(vvpyP4%(bu_jUEI14OxyfYA`Jk<5U-fzosf;cy=a7(1GXQD}J=wPEb>(Z_y(}Z%+vYj$YwEX4HEv$yNyLn*RE56v1A_VQZA9-A}anCSl7Osp50&WT?X9`0zSxFR)YB)uTiZwaIDJ?|;zBM+}5KcR&<YJjSxWu8qxn0tze49o%b#5jJRZ9YI`l}@0-z%SJuhc!obpzJ1Xr{}=e-htBdCwBJyxm@H37l?SJ@utK&G|ip@XRx@)Do2{hK^*e&yU7@dBF>En!Rh?pzw@-<GLx-a&RrI%`X8G$9R91E+bkuh*@THrV2t`#HID4!3{`Y?&s*>93bs+|3}*bq(ROK21r>+So{nrj*il4s`wCPAbAkGmjcDfhFiMgqkO&jb}~h&gxa!nB{*y4Uk0#8rrsQ6q^r7+DJiRg+beHG2*r%h5V~_r5c{|%hW{=g_qwK!>Fh$GXu&RzN|B%x<b?IQ9#G4_7d~UmizZ1-HZ8VY$#|$WQ)Tf<(^I_%nvB{Cl};w0s6;{nPmo7rXTuS?KNs>k<EUI_0R~HCCbzygS&T8xie_iI9h4RXV+JvP0S)0`t_IKb_b2@vjjMeDa4i?|i;_|+CNN^_Qh<=4-q3loNH27hsEqIcj{@AM*i|M!uDZjj)f6Qq*Yr6X#MBp}miO=-I-3um;^qO`=~MAUHUg3s!z2(3g$@2q9$*92(e3KqLJzv}kCxz@CC#g&aL0uOle~MKVD3sl$g64tS!cvz$VhxfBpz-`G4A&Mo1$P4$F}H;LBj2J;>{3G(L-PO&0x}YYX1z+Gq{9XProE=uBoK@ySxzC4&)9M2KuTY@aUW!*aYhul4)g6DngeU@UQXn*fXZ^1YiN4%TXriuV8AJe&IeM)MGUhW`ndaJL3W!p6lYpb)<9Id8x3@K;4dV@UVzE3p9>6N3e#_qLHp3rq@E@PH_K6j{?+h9-YtGu<m~e4E#O|03;BIk$zcszn1DO0CIX&@lVQOSoQHb)#i>4!|}5ym3St;(LcvK6-&9;R7+xKWL<wlJ(Y3kz9nmyc!Bx`?<h1T0EU-=dXVgf7l9lqUedMlQhpUXP2)m#Af|AV*c6qhVTlYORwXVh{)Po;axSta+bDVdW#qLmtg4mLteoYW0GTL52X`O|^i_lxf;1S7a!|2=;*$#p2ivgG*R$v%2xds8p3b#U10D>ohRdNa4IYfF$V!LUhLM|@5)k4Jplp)3DMqcRoM&q<G7oTOTJ1}mpPO^)^0?LvIqO!Jow<I`;5qGS-IdVixnF?N{h=6Q37;n`Vnay|x>+h3(cvjQPndlsslWs|%KJSJ62Kw%hOW8@iAv(*yB+MwOXPljx{Ku?tVXZ{J;as8s_p~vVJYmltUlrx`T1~_BpWA12?&GGnR&z_CkSbit8h4Wx7kT&6^?Gsz<uHQC)+8e)1;tMpipWOhsNbR9oglctd-#VjNxL3^*3Rq7nSB!kV6jceK8O~)#qFyKe;mypSnU-XZKU24_mf%g7vG^5tkT+Wc+J3zPB7M77J^}mJXx>jS^ah;}O#Bc(1gEq~io&mv{Ka^E!=LXu_MFWy}M(8Xl$@c5h#pmBiL0SoS91J;Hl9Ee}pmiWqoPVm)Go)!cGzpm#xWBxzNx!a=vsA5d16jRCMgg$Cm{&N#f|XX4~lRE;7jy+)AH{6e!lTA;<AW<^3ydBySwf7xYgZE{Or#P#S2?Cgs`O9$1419<a8^x|_aZHY7@;b3#Lit#pbyOVA6r6Rx=lo#t!OV?ewgDHVYU1S4~dEac&K-y><rm@43lFcgM@RvLX;Z|5Uk{lbnd5+Q;OXhITvPO~B7Eghj-G%GJ&iwqVZfCOdNt%)IWsGL_JK|YX-C?+;R$;!Pe*oIg_!E7<ENJD>dZ!??2ah359tWApr#@g#-yeJ;93Z4P<hnTKh4N|T2a1BCo)znlPM-*^Njz$jzwqd7y!wmdUdTiD9LcFg>qA%twczjBM%S6N!iF!titwArcfiYOV6*lUBL9U2*1RgzTVd$<Q}g~f6bh_vb8<kzKptm;RFe(+4#8AXEv*G2$XvhCCzYq+ob~;11c~+`(dKuBg(?yDZ4-%O3hq@J#n+thj|Qtj6TTJntS-ZtJgzRymCe4IPLe=^@bzs?khDg$p5=rjC7p=Spl@8mwzP@?HydP*#+`hW5>LpQECqcd=7<IJdpDPmM=#CBkGDqz7V6ZKB?6L5doHk3?vfl(moU=OQ2+R0`7W?Pw`b^tqpB{V7ZE0~t}0uj-u@*c?2nbr7KL(2IKsM$--~)N<0@igW#+Bo+x*1gG&@MW0^ie(j)`{~mwNBl>`xK?RHL&#0^{v46|v8JgEf2aYf*6%qAu{Os?dgHgJm(OK&Nd9D+1zLEwdw0yo3}{&@nX=Td3piSr`OTE!iv>&@{+Z<3v#WjS!T`yl~S4@O49c663Mf8T^GI*A#RNzr(vD2xp5>KjG6KkdTFPL+l;Wkce#}zN3<dbA6HP2LRi@R0dED0va0^Y*7&}=7=3FqaE_PWj?X6ttX`4(MDo>x2h-z`o1a?Q8|>V!dJ2O`Lo7qh+jccs!UerMZM1qhzJaEq-(ChDcOiav==qXE6rF&(qixj6)NFaO;;HZ>41gHp$DMu7+dT_u31b&HfjZOw#Q$bk5vj_kXpsm2OT*dGGa$elJusBtr43Nu^!i@RB=h1`oe$LGSYn}HCy$QEwND*VM15qoP8Y+W$-$09}^1c@5qlvHBV%SWvw(9f~tl@3f%8^p$y4&Y{>mbc9MGFWwJ6wQsGy(JtN--!gnujRz%r1(g0LoKTV;-0`IiX^#To;iV&+j9tIfY2W&+GU9mCttrA<7+UH$MTfWvE>vFoVx*^T=(YvMUJ2nl-SpRj}OLa>9A>ogHa*1MU$9^3SJ0r!HuiRUPXX7EZ;qa`V(bit0`3w(3rr2ajC1n*$@6Cw5L6SZd|0-mNqxzW9$^kUB!&W}@nDyf03sLzFJYOBqOc)R`t>^Y2J$!&XJ^1e<;|<!RNl*A{jCLxEP(3TWrmZ|iW&W!f@vqpwcqngZ3owWJMVyPbjPn<0teVJQ<KPNUv|rxH?wd5;6@H!Tg9V6=#N3NRiy(0F5QmDKClN6gkJX!|5SN0Lj9y_A;b}Ytxtl%bGwVl`MbJzuGm!LrTdB8##255X1*m!-n%+i9Xaaz(n^6-U5cuw4NG?DI4oQ@Znp=0Z5LgwG^txd_Z|~`pHKd@-xyH&KR)S_$>H{aM%|2%*&s^2ra_;WEmq$4dERZ;9MZ5+#DMGGCTDM0T-Hi4~gZX<t5&2-1d+Qqlv~p`L`#=9qrs50f0&iCFN64uHkp%#|DsvrsrzRR-m8JBjG5Y%9yH6NhA!NR)!qP$l9hBFY7$5-Q!Vz8^S=gTeFtU(O)#4OcC|rmvj3F$IjQUW;a&R;h_!IaCh9004;CCqsW#%DfxK}Y&4Z^>QN!%(x;ut`fGxFRFIFU&7H8Xe#7L&Sqfd(c0@%GbmCI3CRjqIlmz)GYVZROlP%r9&n$QeaE&A(=$4Ci7i;FAt^oj64Om*p(lk2N8&*bXyH@5dHYQK^F}=1Rm{<SK1A6swBxKP5)gr-g|u5iZ(X5oqAozCNyBFSKgg<u5^m4jF<0Yt?p>?%``*389e<?MhKCNYU@GCaNv57Vkzv%9w~Fz@kO6_%zy1k9b`mV5tquR2Qt*2?514Zv{2IHdl3QcE2zpBMh_A7j=+w`6PlPBc-3}bnWNO*tKuK;F_))itacN+fe<6#eM&Hj~<xsB7V`|oB~PsGoZV$A*?FfTANBIRogp>Y!ax>J{W1=Lj*~TyON#v4K^2+9X~`096k4KuJ&|MaQ0Cql#-C`N<n=)Z>FdpsBwuI4pzb53f9qP@KkM?+6_Y;fIwBJ$~#<<^`)Vrs#Ml4YvUa2smD#cW|La0^sqKIktRz301t5G8fuBMVuRskz%Bdhp_H<)Mx$J4ko6AYLs+|O;Hdsc{&*MRfez6B52dV@dhCtWZ2Xq~%eBhjPOX7506xKjEoK8qvX|kDN$JC_6#Qit@rY}bg2m_^-Q%evH%+DR1GI80*p+hfUfHqmo7E(#D?jVe%|pC-ifZ2#FH*JUUW13|Nuj&>mo7Oewzut!zK36k&$1B5W7wu&EH!!m$#_cIOtxNhu%LZzJ^XP))fZa4p(W@m_WmMMef%kASQBHRD6k%5TpIivHPvkuqgFMHv7+|630tCuESb!1g}hV@QQHuogg*NNHPy<kaRSsb_B<DjyTrTB#c8kJp|*^P_oRhuYKgfN%!V<1Q_u>56s`UoN;drhJ+EjWtKQ3_(9m&}d!ReOpg4_K982v%D@P3z{s2X&rnq4vRdmHL9ndvjGYF>+Nb+l_yuBIlL&O{^m-D^z#A*@#kh^sVk%LWuGocF;xsx8rc;L}Au&>#mfXpz^3x`>y*Y$;835L)u)rFtg9Em^<J_EqmH%^huvfWxUd&s<aNF&V6%j>`p_Rx_Lr7H;ENh18mT??uno-tm4rq8%os&y-d1^q(K1LR*-;cUQWuMM7UXVDA#7UXxqOOJ>uLF<Zdm&z=iOn<H9_HGAt-lp~oNf_B1LJ{M7$XO4bMHHr%B#i)~(i{)D{o_z6MXQ69V9AsrkVoB;${|XWtJ8ND`H)Y2_JsWu+xLi`!BsqWz8leYV(w{5)g!<+<2NwOORx(WEpoE2QTlaf1`9p34<y^^9Vby?P>L-zmFQ>_JC%LFeKU^AN_}^xIk{)}M#Ur$F4jCT&Dq<~CzZodTc1eo9MI`Vqd+&>m09qfjHr2$Ubh&38%q<NoT^V`WvR9GEhacc4#*X}G(1sTbd4gVvIWI=`meV~R@7KVt0J3#v#;+SXk<6Dmz1byG*Gx9AwXs4(W=qz*`JyFU&dVwb&(b;JXec!@(+-+#9iO-3`t>V7VUo0PTZmirSID6<xA;N<@}d;CN9<ABLHhd?%%rli05Ib_TU~hue~=8&QF#3jsJJi%UDXxx}<)+-yk_DZ{){=k!l<*9`qjg!!NUDO7DA+{NPuScERolp}lI32+{Tzr4Ros8t2bnqU0JzH!BraYSfTK{uW7}snIsC=p3I`h1HP%k6S3bm=^OjyNUdb`Wh?y`saNU2y2E|!60Yno2Rx^71sF|gF4f#tK#_6(y*C@FzXl<v46-$0>AOkBGqZBUUp?<CSQj6P6IZo`|f!?GhWZ~vf#0uy2bB1Ko=a(@77K8UavmQn-xREad~Js4;bp@)hYVYW;;CH=5w=NL227%rL_-EXjFhUl$JW<{HoRJL^4F|mcx2yqvdjGIQR>}Lh18qwNJ5$4LZLh1~LhoIZ1Q8RXl_R@ZDB1=JqPIkYE*}dfhyYBc^D<-3Avn+S{602zNS?3dqUSF*}2KaFh_F?I$@@sLA0yfR^y~JCgMcgj&rM*`VXP+sKj$SzoKTgST`QXJjlzY2q453=W`>Y3^9g@APU4k<#dl9H_*V_wPn3+$%JeETx#|W+ChwrA9Rc<TI5UiKKBF7opS8`xfVeD$<Bm2RxuXSuN|5j2NezZHj-*U{I51=)X)`{t7kDtKCscQW}yYiu0%Of9NHo(*nA}7$ioZ6cx1r!0Yf@0PqgY3*ZaDH{1k<g%ju7LI6R0`{+a8w8Y<?2j)cbI7pxKb#Nc{;g!8J$&C1J5Q*Gv33we|$1pk05KjUU0ulo4<D;pn*NYjR>t$0*IxeFwiv>wL?8~8?sm;AizM^$}5`j?4qr2S7O3FEqXtov=`(dQ=h-m*#Bef~a^<(Q2@#tD9m#Xp&TBs^jwLa~s@_3%-+gE1L!wIcTNE(F}hFCtDN8@TEt69~kF2{*0Cbe5_Yi{HPwWrg?adIK4-FjUsD{bXMeUykmppQu8>5Q7nhY{385(z<_JhyQp7BeAL@)oL<SUgY=ORm<jEZ4D08=?fLRZzv;4V!}pFRFzD>r{;nT$kG20@|{a)*55&a$nokA*Da0%`XCDTP@FYf0wiYkEf)8-~2|nZL>j5S_qoJ=f1(u(Yd?XvTA+Viqqhqj9eEBROVI2_U#t1Cydqae$}HYk6Lc?VY!z_6(!~3vDuJ(UT`dtc73Wy)m|W2-VPTmR||~9YM-jr2HMoR)YO9Na<+=9s>8MNcsd_K*nkB3c9m2~n{hE9<z!cEI6CZwwLP8UYse4DmRM8~iK!E63jqvOs=;QBHo2-MA`u7$5s0zx&u8D`y+YLrp#>&VHzHeKvx|s_?o`_|mrg_%UBMbG!n6Xlk;EgS)g`$~vZ;+-QzLCh4#i06q=bk=K{|0JlV#HCHEJmrCPl^`;J7iOI@<d3FB?@=c}6-Zs1@siV%Ke2-MY0}4iYCuj98cYB}}_YB$dToMbyZ(HVAoE2r(7I-BPWqtxDw(h-+7~UX#_Pl|VJ)p^FS9vbJvBtuC#xs-b8Xh_Nc_7&VWoZ9KMG*7ZT{h7+<QJOTTej`3mN2Zed`<UW`UAGjc))6vl!9q#G015RYtVlW3w0zWNB?$&l{x_zt1I+<SMm7T3v4O<gg{H$%FPLYUE?W(M+j|$~tE;aQYV;aR)WdtbINIV@8Bhii`uV4|Kj!FmA0U!evK&N)9s=!ENlv8G1Q2fLDhx4RVrc84U=`t`?MF<mXOo2}TBdAdwIZp@Z1gim=4mu;`??@dweeCexbAI|(Qg)t<00Nl-T3R{`Q11CNJ_#p%+0i>Pd~ZqNdo$7qKR&1495?1BlIXyIlrUlb3Ez_~qomX6GJ8AaH`^z3?C|^;&e%U)M!GH^^!}zEeg1<~$`|E~><yoM&qUvNC?b;4SOQodCpa7)5($Lf{vw>bELqAJCzbvt<p?RA^J#>TGTo>0{X2zm{x|&TO}l4C(=xn>3m<(B<FE7?zaN}Co1gp#<vWBdSJN4a!5{?00~12Rqa+HoJ9VZq%J28sxjnx45K8%;Q~rN)C-gb_%{QC7+bNyz|KjxL{5Bf*jR<Pk7?42$!ZESoOn>iYW`7h;pOi-CN#C51o86&1<c;4<pNtgFj&h+>2qUF1#-@<BKlb#8@@K{$e4C}g0_IXV(WYL_oow`sjw`!QW|WWw;x?gtkEd}vO0#Cn_|J&4eOSFXo$haph-p*<Re9UShze7+s8L_`^}YwO#|kP1D7uU}K{?3ZCZbV8E5_Fy{ly9+N={-0q0b5vAe#w7kA)Z09WDsx<4M@#d~mGO==3vo43>)ySfG$Z`JRSAbHaV$LPWm!%mNYuq5Gu3TcA9pD4X&L8s4XFPWN6cgFuFiNs0!>a9}1na51t%U?<$uBlJn%{P&n4jWja+j!`<l$h0TR`0SMX9d`FOoKJpxj31pvN7C-6lTLS+u&IRcJ@{Vim&}yCTXuZ!8#asd<Af|FzmDv1Hs$t?lIJoSzn#v1e;VB%tDs+!>PKULOMlq&<MgKQ>~!vX!zriSNGUtR4t;OV*pexX5JGP564BBZpIgd~GkR<mot+(He^Zu}seCFS|C9Xfv?0IjOs3xa-IQHQZ-4m@`j=8LQm4`X`*AnFd&iQIw`6{&-EU4wX){x1_nwZC&nb|O0!X-z>P9q_)Q8<#`2dg-8W4`<!djs<r;HKdm})~IlU-@hVKfg+qrj|O-JQ`|D1{rbvO&-%tTHm(+vMPZe&|AcF#3OG%nKSkxXs<2(H^a>!=H1+uvAm}zt0+i1;W~@`M=j5B_}9OhaC1f2|{?700A+vIZ;AGN`RDr17Y8<Q)ilOB7s!aI7nQU$=PJu#~MiKOn$H%v(n(V*H^7>c}^Ay?*nVKo=kgkAB{KV0sw}|R7otWF3ID35d;W_E4iDu;RgCTZ7UUfO;Xq%m7x_CjgU%;6#J!$Dz%y-(lnY7mX*M)6Q^OH5>#~>5)~m^r67n6-d|tr<%Pm~{2By?LA)p-gW&d@pJUD~(4J%vj5SuScU)ISZfi*6G#Me56qpnyEN$Digjm*ug=zN1YD~pCa9Jh0!m>bCbnW6)%Z2b}WN$<_o1EQVq`j6&Yg4|u;oV?68dt;L-Ebj0OLpGqhx9ScXoLZZvL&RlD=LeULG6DgcF2ssji;#_n?qAwiPQq6<6*1?hJ}nq3XE8Ltvl`Klrs8!S~?upKnV{I#xbQ(1hCgZz0_Ni^|hk_<^p-qjMxUk;9z7-=|HO)aU=V-gMhm*6-dWbi<>hs)22wBT~R-SzQf2MWxnNvmDBaZ#0EyKrBY|PR!3T^UKwu2=u$T+HY1pR(One@nNB0!LN~2?(l`~@+8GgT3v6L&mMRi?QWVPPmk!_0cbfv@V~2rn`#s05on)8Mkm{(is6HJCjEb?sShP}nw_>@KYFDbNl30in5J&|zzA#E5)uCf{%skx&g=r-6UT^ASopfC`wI?_%E@PQBg+LiiiZR9*GeM$*F_(IRv!@X2bQ(!*ctdZ@3Ekcsv$VmX`4*p($TK<9n@B@PsF|e9jG75EAGtd`oD<$|GZ2J^u2q;WMvvWYV!Lc+96Ye&#-um2kWTL$AO8eKpBpqj6VLzqvI#bxydcC&DJ&GhG(7|aBqt@2=e-?9C;?IV-m1vp9B+@^Vw7^Cjsm;S(82r!pUJ4?7<wfd0RSKo5G0d802~?*$Yk<xG#t*7C?M<u6r#uy3eW_ou|g~;1w<5!(3CNXI51#93<d;f0EI%I=z^Ja6?G=Z9gsA*n>*Gv7*5=PgMrlS{$N-@pt^1vKG{L!wt1a96ycg>+|H9!$Xf~+*SK^fsytD61xu8(BjFOyG6|;kAz=W$jmMMr-eRp4BGCS*s0h5CX4`FZOXD2I6g5F|b2F!ka0zY!o62$}oBFkm2mZqud4f<<dVIA+t~@RlD_pCy_#OBqPnLY5-NavWL5tZ|H5efByDO$HFuC_I*r%!>V9WE8FJ7k`C=Dw;?od>9=aiixcQZ0-G~!87$dA~E4WMec%xrlEwVRPL<G0jJnp1bP-&a00XuzqDtNDP-HTILNX`6s+EK%}A&_H1t&7+umqCrJR(Spk>xw&U8!91}=cgq78fR6?U9}UVdY9cLG4`?bmjE=GTv7}NL*Ea7aqmd{k+Y83`Gq&TKlKx}^`?rM>VCRG)Mgnd!Eeg{=d;XiVu&Qy&5DIsp;n2lc@b7~5<VF?CQIDjRbzCc{POz(Y0eNEE%3dCM{QxQgYF73o;trte^%GFrE%63d6%1HJe$9&XUB_qvr|Ik$?Ip13TmyzGoY=UV;IpkU&$lBTLyZ7msq#!qL=wDO@;mS&YVzIiPn;;RKfDk$GHYl#(Y8bqO2-}xF`|)-e|-4>ZlIrJlY%ga|G+>Dgj&wREm_5Y1S%|f=xX3v{!eVw>DG=fSG5O#^6DAjRkbf0u#}5(P^I2y7HVV6r6sVO3#8niOqMLRw46oQ5=c8W<|*O6yIfUDQHBF8WhBIcPyzMd^ul-u*pUFatSE{|Dq~S%!cdccA&L*<Z@m_p5j-KQhGP+PFHQB4(p^eI*_EdkOWQ>>CwSrR2#ky56oPnLd{tQx-r~7Y4CaH%s*lRM^x(o0-Ah9u_(V?ON?$RQHhBbXZa)2uB$b5eqzRJu&%G)&3t<s7P%s7CrkP8Hgq^s2Ae!H$w32Sm!?TRE{Emf#4x*cN7Ewd`{3?w$&{{Oz&n*9_9;zZ%ZlLS5;jwYDI)x)QDtXD@fJb;Y9xBA%R!vO$4{I(UI}-yVe2E1;9S^Z^JM?JW?!rowSHj^$(1)<CUuy!KMFaIZNiX>+Wv?hi%1VU8qMOS^6+#C?9Z3uJFY-3I;g6LX!H7CemLdSeF?_wAzH_HFeo#1fMw;&rV<nTqAA)u{4h3c-^c-BH1#>2;5Z=s?`_mf5vt>st19?F^zit%-LX?CbZE&pWZlK}s2)ag{{r;*P92~8ed(m24`<W;gn;hF(T+f*LVFO`f+RV{&BlqVc=`k6Rj8|85nI@eUE(TQbm(_kaB=|+m6oWx6-(S*r_Aa<i9psV^8^w>6+}WYfZR08{DH=#j#5W4JG6BdsM6vV)+ScH-UfzGONVjQmw-pdDc6u5^*x?gFexMJLQwwsJdO|#HiBrQzGRBFaC%nBtAg^dAwp0=>I>%gzzr<$QkkyC>!tb#DV{H|9Blg_Owrs7+s4s0PI#KdY`qoA@@SO9m>K2MMElNr~WBu`XSsJs_By;z{CF_cjIxga|Zf#P->IyK1eW%NImg{Z8<9=bXergAItL0G&lZ+vtm=TJp2DPOz`qvhe20U!ai^l-3*p8iZpqDx3QltQIw^np2i<%_U`lvy9>L)&MUu<O~KU>f@LvQCK9t1I8g`HwethU<xQo>w$sh;E1cv)oFfrNi~daeOaj~vKWgBw--psyj{ysR+qva#M!cc7g|+;Hj+)F$Nil%=vlBuuzYrCAuc&1el$*@o<HgQN?u$@=NYUP_X4##9<vj|r&AEb(1!X~DGdvrS&|oDmpCV)c9d_u*G*<BcyL%s4JPBb?slYDW9C2dYFNiO$|3LE0EE#pvSGEDPXx6QF_ON;jYq0U1K)vWaFL10snm;LVDCtrMV8rl<Bs*0L6wZIYgV52Zhv97Z&Uln8Z)f6G(H8721NTu>^pqsU!I;!oEmVd`-(a2l!@Zsqz%MtjrlQhZJ*re=gLONfbS5<=0j)N8Yof2hBsSV{pRXdDX|WGJ)b;|u&cu+@PIQ%FZEM{IpNq9?0a-N~2s#E4e~+F}!u_{vY91m>X%Hh?6BrRLptq4Cs8InD+o?_E)6y1>;cS>*39K*J5<U9`sx;L3c}<pdSlhcHztF>!E%u->>i;Lj%Qx?bVkt;S(sP=k1q@+cCXAp-?m|1H@%9-*k_<rR4x42fNXxu3JcZDP%mg&-dQc`txoBcG6WKWe5mCRWu?*I=xDfrjrAyT89N1$0Al4dpCol{+{e+bZfEG$_1{6p#nqxaR%*3o#d8gOXe={HP4HlDUvem^_S{88@2Y?Gs&z>h-Q5nS+AS9$twbd9V;t2n$%x#uU0cQ|lxcNZ@g8JH<>|2j^#xB*$pJQ@6O?M<{9kf-hhqR*Mq|`FrdCK9i{{!G`v{<JTm%xhgQZ(dG3qXyei`q;KR8Z6k{vRRGR&ICmW(#VqbEskGJx01q&1{>k&Ou$h+UEQX9a*xw>--RUQLwnbA(_BvSTw6TX5>jU??CI~}BGqEj-I=}$95YWroP{uzuJZ1S2Cc19PRy{ohy(<a2Z__zH(bMd{@>o_Pf-d6}mhJnJV>iP%0T5Kot;K8X>{cpY;`Ei|v`7p^0OeOYs0EkbjA&R#<FSL!Txt6KL(!D@O^P=uAT$0h_@xyEBYTssB}M7DBM5;PexS#<J&~Vr(z1mjCe@cyfvTt!m{4M~pP12>m<A9vrRmoZPN7f{B6pR0z)l09fgl>ar)g41xw|4K{GBHU3+@+7;m8O~IimF?aRUzx$>?drmNE3?sdD|Zc_L3JVd`Y~1Q1DKsQEUTy$RtHCG2~%=>xiqysu+5aBpKh_Z^k40^Ewo$-=bS<v(P$Ec>c-;r*=K+%Vv)x1%r*PI(B%{hud}*SSolOVHM|ET>2$Yhg!3=Fp+abszGuf@uoOq&KITFSX|RI2oAWzyJ$6%OqcGspcq+I9nN9K%-^P7wZD_EZMOL!Raxbv)qa6nP(`;fVOqNe1%qmc)wVKlz@%a2QG9P5*+HDD4Y=25qSHxZm4fqIQ>j$j3L(6XSEpv@;P~(eUUP3H)!@nASmX&=>j7giKwVoU-GFf&po3>#VpH+t7ARGfA9<9rxdgdSiseB<xe}kp3(HeWP!tTXnPP$Ij7s6g)OkadT~2`2Xy1;^MMEkP(SnX(D8q4P|yuRqh?DE``c48+4UlgmD{AaNBW#q<=3r~2Quh4-I3<4+`U(GXu$3l>R%$X=~KAeQ#4L?OX1W?1RBzlKbt#)-a5_z9-y57|KS3;fS02rf-t5nO+tJhKs<<ssI7vImu)-%%P$7AdYy}g8-`rHaGGeP=0(Y#4>q0no;o?^Lq-k)sGmjfSoYo|doFMTY!ZxvmaQL%%8*E8Auft|tBwb^600D)(vd_@i-}%1R0)MF?nUE4NI`ZH&as$e&*c@9i!)1nS9xd*mC@UoAfu!Ykbebd?kGRT+p#BibXeINS_giYy+VO;Z=fkR76$VxqK9?oj2C#_3A`?y!15&R%AdS?v<R3kuVxl9Q3QUQ@;yk77$K8><mmwL-hu`-hzTq&+@berhpV(#CtH?27i;<VPxgcIYc-Kln32RTgj$eX3@-`<2@Jh`jPmYT-e`whUxp@24iLA?QH{;VCD(rE)sHus?7MPC4}(5js9HI~KDsQceI!PZSk$5tS~-X<x%%BS_(s*_lBlt!*$bXv%7SU^XAb+LFQ1<LURGYHpqehnkE>zC9q!9!$Qj9(_F2`L^*z}Va`UM)+5_iovPMQrF)FWt=^iV_LE~awrHxW7)l-1pWl|qjSq%$=b(X}VAT02+GAbEpJnA8*sxxw&&sADFFcB0BhmARgjF3oCGve~Z`L;4ges&5%X$!4c^IflbQ*Ko@7wOnJ7>v+6>Isz<bG<pPycQj)Bw0e+XPsS$&Y9}Crf>;8tQ3B;AoYE_W#2bDW8D$|*d$qbG;W_ik4p+b_{Fovp(;{s2rDr;k&Lm<hmsv9m`4B@F!iaGy{^fk7(s<vZAWAXJez|JI5ofN_o*%P_#}D@Pbn5Yg~2R5v8}z5hVTJ4rTl^}uL)KbTS+jsq<>+vhdTSm?24n~cQRC?+4kO`_a4XG@`rOi?kERxY^6tuejo-jg0J3`6iuRCG7{eZfAHb%8p@!?z)^HuaC}WLATseh;Fs0$vs+x;y&Y+(TD*PFowC49z7)YV0&c0OOW%5!lV9RD9%3KLW8bZ;x*2AZZA*h$;z-Q&(QdMwgRRXDg%aV(WS3CE67~FO>X=<)|C%M25Vf8!0<2FV<d;+hNjSPknxQZ2jT`rKPnC)$s|lYw$sinht$(o5;BwaJS{j*~FYEs$1(*_<9q2LVIM`AE>6+fVWCG@md1{A~$3c_)u9^u6w)Do*%c4T6yp9J5<v$t!@nOJ%mlZNY9)%LVB5#%8Z4A^QDh7S<bMafbjjtQI&^6Gyrj?S8x41ZFKmR(BP_8USwA<~)E&{V;CJI?-5g`t^+!i#YIuPFbwIXk_Ck?m4J-e8)gxRxr#-KP#Go&K=e=7lu@jdyTue=w9s%jEhj<e#6zRsi2IGRrsneNGUn%*P7T$V>0AS^2IHm+=ka+m3;#Fu8nqvZTMFgQX20M1j0Vy*TVZyj(_x^(23Jt6a(gQ}R3IwM542dYr8{6jzaLmu;#AIW=(dqCrgir8d2pc;v_SwQw&A}VKa#HZ=4#5Usv@Uv?+KuEG2Su2gNkeIvmfywQkjtv1I*=RDzOY&NFg1ll<<e?SB>DJv6akc-t1Xor)8hiON#T@>fyGAezKUj)($F2>V$<RWgrk1cwuNfJeO$A8$um}1z;!F7p=9V_pgTo3MZ_Hq;NM|5|+bm2ThU^R>Ha~N?J12ZZ0sh{}49;Lt@9WH^xCp?;H-=>l0br;whH;SxLsEolF^>t&P>^8ldm}AyMt7LkKdv++9}dj;CE+I^^Xh`!RJ!fVX25sPz(M5DCW}X#Rmcuz-=ak^miYltpCT*fz<oq$>H}Q1V%#%2t4sq~*KFGv%$oKR8$Yw$Ta3k-@o!_<zwhifW^{9YSJ0-lUu`(z*h|E^ULiGbQA9@9sm6#UNxd`1Dl&=t3fLqX{nbr&#)L#97q$3^f~p(EE+!G#7Tv*4@jfQdH2PZLheA(wYo)nHV3I=VPshB`Y$Q5y3jQHYs7q6e4aN$k@_x;Frt&^%j~;3XrZ&Hvle>!hBF$jsRjr;6`wc(~(pzOxATX(@%Sr|viuouqb9JsJkf68GqLpV!`9D0P!d01=?jXN_*hB<&)zN<)NIEjaa2M;=fv%me!gM@+;XbXv-l5V9CQKdJGFDgABp?QR$2kC&M+1g1e2X(H;q|qqtFv5+GXP{z4I6-m5YB;N1xxA1r36dAh7B}pX|NUgC+$sJILbDWrbdrkE+!UZ_qIopiw}db=B)&XP6kM{^s)jdtM2A4+&lE&PDKZ1@D<=qG&vq(hZ?3=-_*AQKdC`^>Z!-M^&=ZkpkEZdIm{n++!4+@mitm<V1L8Sv`o=w8`j&$3y3X@?|5wDdtH{fZ#cCA<Ht7Q2uF{h$M4-<59%`O@lV6h@CMtUACPL@P?ZA_KH<N6A34^uI$2*Pd`Npc(V{<zRqQ01La2Y-0sLiQCE)Ej%E~3EcyWy+p;0UJ#r0Dm8>8t4yqBJf>WTu@ZR7#yS|8R2FPDUru@fxlutNwdnk#7{=g@?L{5}U&hduePj`HnTk-{EG;-jgj8XVf)|5t%3jjb)Lgz(I#QS;1=^4+ZX>v-G$YkULiLR`qF)N85ll>{Jy=$n#GINUa!I240>*(E+m<zl+G_1!%(yY`d{_Ebh%XNYeYOj^DtGa(pKocTmsWXF_Tq}LWIb)L+(6OqPP@{&|q!*IKP`piptjtXY^amN#ODpJESfQro32Pu9OO(G{$*PJst?3V_%5uz^Sd^^B!_{Ra}l7Dn*Rlr$9*515naN4D_g0u?tO7cYB^s^hlXpO2$T`Z&?(8gfzNFTa2duGPiTG{k$;~-Md05C<6Beo)-3$)+lbsz;(E(9fucB)A^{c}gj4SnFY4qda<f_8m|kAo5H%w2^<M?_I~YBuUW%n~7*2Yd?G8=^psH43%|p&vO&yFZ*$(7U)DVu@Lhd0Sz|lya{;NXfZ;2mtFM{bGgO!`@{yi&oih?md`I%_n8645~d~wL3rugpec0SulUVnlKQBEr^bNIX)-zJ@w!dhN^I!4Psw3*<x!SWAohZAK?heJTt`4Ui-cv8WCwXQR9#p<*ZaXtr%_t9Yp!ER?TAM+cU2{#0IsVZQic^L6P*YG4rp>sNTpM6?NvsqDh?SRMM9%oBW2n62-W0*ZAts9tWM*Jn8Tc-AdGB%K|Q0sq2BW89k!@oRE_XIaeACVE7{Hhk?`0U$t@I^S`lcYdSsza6cxadsOzx0DiQ*uL0mbm27&bY6pxRf<fWRL^@QXWWvr7#J2I^&jRZ<p!-_u%TxqzJ~Pq)QhT!~?6aF8-4{aNs<l%p&{Y<Os&PuZ0x`7mJ=h_-GlIaMx|xa7d5zqzJ~<o#$nuy*JOwp8Z9%#`ECScvR|~e#L}=XlXY^Gv61((Zng&t}dw%MHC&_$>gDy6Eu`$@SkJ(pV?EeQMBk5Fnte3JJ6h=0=tn(#(<*mj!s=?BR@LX+lKxU)_Pkv3fd76)a5=oO0bmkyVtz^zu6f?aRf0OQ~(>SmhMQF+?tQur*Fllv*IU-`%znt}mRyc9!tslahn?C>2s@XM<@e@LOw3yKh3fm*k^fu7~Z+oUi9QXt|Ak*1n&o^Y3CQLXWiPAGD7id0wUpkNtOx4+JW-&knS%t)hrBZ&Qr|((A1<G$TdrAM)m>xW7^&=Yobd$%M8KTXGNn3)BU5Z&;K86r64c}BA5+Yb!17uR?VKo0Y`GnUTdEh@z_#bkiQ|<3}gBPg7Ng9_$+d(L9@0_A-DEYmPbG&hmJqMIzn7#(;EtQmtxgT<pFWc$TA8A%~^C=hi+X#9_OVV6B^dGIrKsF~+*}`3}QFAi^^*G={Ot<n&>EE-*QYuyxall$!7J%uMz<X}5J(m;(`aEBAhhn6|^8Vl_4_CpKDR+wT)jqa*Ove|*I-g(<eE5ILbtk<^m~ppD-w(67n7$Hf;+SPZ>FZ_D0h0eHqRr;lciqIp7K7PN>|AQw*&=PhZv;&T2#yT1qV-V9b0Y5X)(RF}KNZU6AwYm~HADn9yHF^@eUYJJvu@}m5Gkn?H2E4v3*kdANGv?&)>M#xi2()O3SA92sO?_`5Z>S;@y3Xr`Bqfp%TGO`3=*132VM|_aoih9!hzsIF+0sm`6qCZd+aJc`FntoTi6fu`f<;x71a(d5FGB~sEl81^*1M#+Vjy7AM}8`uAQz8z*z2{Cp)qlp6H5ntgV<M;0+8f`sb>aErNQ9(mULAHYrc%xjJ<o6iCAqM0Vlsu}Gzeml&dlh>){flD3-N?NElN>|tT|MRD$O?a!ie{h03=2_T|_-aZ?<W9DS@v*;}h^%`)EeSeJ13aNjbl?T23I@aSCL#)q`zSnEQAuNFdb3Oo6&ktQNAh~kXe*6Zov6EaiRR|go=xf9j)-92fDwNC2zQ?HE3<nro<M>Yr7ATP}bMvP-t;rA?>)%sC4Hzhc<>t`*5s(Brfv_3bL}*Hw3}~%#fzF3go2NpJPwp;|A8|+|()JHo0Js2HU}x|@y1ODq(MB(WW4I=br3|eof=(nD8hh;)1<eIM#`ffBn$bx(Ium@?FPZ)zF$`LDrQC5|!`@WpTuXL%IK7#J1LC|BPHSI49G9z$sAI-~G3GgHbKuCLU#$z}6IIiH3{x%NT^=A&Ha$;M#R@h_T&a~j=P9qg(&1$?R{1Lk|LXgAtam=pH66u}IbimrpT<xaG97oo8LEVkWHoq%F@8BGP77sb!L%}{Ny?w1_w8O3CeH(c8Vi4Ug@xc{7;YA;z)Y+eE5Um~ZaaV;p#Wv3$UFNs1+poLO(mLo_~0OnVtlEfY@9(7z)p85R8EY*p00cCfQ?Ql+P$n+&92Q7$0Eh0aKZIt^eg0^Cb~hSR%sz2P{=Ylb&X=4birCqLw6&(EE9z!(v?eACSUZ$<N2V8f@rN;=>%kj+bgs-u>nkjY`ND`RIrr_HBG~KFuw6F)alrkh;X=qAj|(i|9<K<q)W2N?ogr9V)>D0P4WhQ#krD2dG^~j73@5_g>XR!pR`~LC4aXv3f!&hFYx!yxtWc<3*)b8{MY!U7csxmZ&V;_cz7?gHPldCYYo7B9z@i&=>GOE_JuA)q*pZR1_rBqXn0?%`>xQJny!HoF7pc%1%yQSy=@4UtrLn$W#;i4x;DbL8dLE{c6G)tZ6&F$7wbF+vqr5bm(ZRN%>I=3Ub=_dn1hS{06+`}!&-G=B8H(P2qH_MK$Z-v3N9Dzq+lG-l@|luPKK0d&~>9*Hz@cbj6oK3O34d>C2-n<ny0~{(5!0gUBjwG$tV(8zU1EWBtXK!L1ZCP`g{=dp<vJq@L4lA%MB;}GhJ>DPwy-HJ&9=j5mwyVY%`w`OInvko!>I8fZl1M!d4X94-?f}ikenXzmkeYp~izGClL$e3gxl3=bd5-X_|%Dx$R&PN5Re_ruE01(6v^jLL-b1A3)3^qXf>xcGgGZ=D(_2an{|>?%;V2GJk(t2aq$cnE@#55+jlostXn#T<n~q2R^f>%1W@q%w%`kbfyblxlXsJ!zYt&JZ^0Bmq0w*W#)Tq6Gtrh$kNT2Be#jsWiDqdti{h+9kniR3DIZ--bs6{P_4$M9W<94HQ(OJ*R3851Z^XnPy0u7uL~@<Y+jDfp3Cx(oDUmQ#&r<I3rX&%#PM$D#j=VIky|P$XNAUSGnb}WY430E)KxRHdt(u7#=U8veS3z<eG-X+0~cRpsDk@xiys9GxIHnlwYNtRjZ3o{P<;NKW!5|F>o!%#lM6kr1|&q6M4RZ8244wo#KYX`CQQpQcQ$^~JwU<mdd~Lci3mws_2-mt9pTUK-ng0awAdR-h<^*QJVNV!b`pOZnybu5goKyn<uo_;ea@(6hj0wT=@$#hd&b#peD3^*ozxk<cfrv`3Zsfm_w8HN1ne99AiJRkUoAgkls8;RP&e*f7MxYg4t48Hz1`YdBf)j%xCOD}$V86b5}te}N~W<9O4EXBAVM4P3Y8&*RAx(;1rAmM`QCIwtO_C;_>;ieIGh>hE&9noxePlQp1MLibkckK$Zu<~DY<Vbgyy<Za*DGhBySXMJXC^9T{%PmqA?E;6B>%P$LbY|A7hhc$c}bHtMf@3TP)5NtW4&j9Ly^si`92#kub#6SPYAlvz`ikf!d7j==b+j1i7DaD27zd9=EY~_N8z<##s0lG}#F=k@x=My(l0K)zS_arQfOT(FA=#KGZ$}yjCGqQTfki$>b6)CdJ&NM<n1DE%H$rLvu{x^&V5C?#*!i0V30OgFegBL^JBJB=~*13sWZa>!+idsz;n2wCZw2bzio1M#e=U>PRtD0(kBe!TJVe4za0k54f^Zt7)Ie$Tw4^BQtE~(O@U~m!HA&TTl%`0B=Wc$qbJH+Za@b1`51J0iYi^C>X3-k@GU=^O7(}b5lPZ&6H#iipy9U#4Sf6@7C(k;hVzms^g)<{-~1y*7JPg@u0A(^@Go$4dVT?IxVvFIc_Fr)K<QuY?Npx!=U1dp+^;EjY)5bkK81zz+U?kNk4hA{`3qC9%MkEJ0X?j&RNf+i<r=g|9+Nl5+JWB48aOEiq-6hu|2Zg5;j(VmR-`Oe1<-%ok@x93Xx`0Xqwn+La<O2cIYd_Qo2oAQ~4J49Sgth!^_D=5?*0CMt~Yc4fuO7b0@Yl(;dkmxcCVY=l|CUz+I_@{$s$Cq=sDM)r<Yi?k<>L@*_4AN=~{g2WOmZ03v5~%cHh<&E;6LGF4@^wQ4+<0lk}YU_p?U47CN^7|JA>OfLgXCiVz>35y=!!tSX|1{(xpqSJ`GS5KdbdsmB?8-Wx_5u40c>z4gqwm)kfepvZ*E(;;oJ8;?fR@!@U5@|p~AlbZP+J^hd??^H$%_vd%99Try8I{7`t#ePm=uzQk<`*`I-&zC2$5HEzPT=O9o`wN^_Q{KGshKky3HizoS_yIqt-H|@v#j`W=ZHfkvNJ+(v2hhEQwYBDO9(ur(-8B*w?!jXS;XuBEYZ*?3rg}oj;$;gMce%FFe4^7*E4>AvmW%x#1WAvJ&hYC_L5_;yp>H&3fyc*7O<ud&Abo8yT_rMKW-KJ4OsldF<noD7-moAU;)7CJnN-`?=z0CN1yHlo<TWQZstbe-ulm>3PuR*j*+H427#d81mM0|oRpGy;U^pXK?ZV{$IOsRPG)Ecx7ZA#n_0f5!kCw7hL?!V#w?tQ1UGuey5$qMf|7WgTy(8*;B-2ni}VWVV5SrifhuJYLGY8=DLVIz9c<xPz8)(}tWSVoaqNRBiDn=UO{@s38SyEz%P^m(A^upRQdtAN_-QGU53KX{Y)w5%ApQl1Gjqd*L}Xf+k=OCWI3d5LD~D8foU)E8Nw1Nq?0N3wf#Ci!mqQ1BE+D`SKAY~d$Mcnr{DO!cP_j^H-9pze8g>+BR05i9t?Fb{ghr_kdUeXSs_62pSTJhD`bDBpm$Hd062XoZ6xF|hJBr5nzA=fS^wo-eh8DzzbX}Jv$g6OAq0uH5j7{}@0>Ft+q))$qzUTfbM=7X&v19!~PGbJ3=5>M4$N`6-UanSRyU^gdZ?Vz&XBV<KVR}});R67oeFT$PAF?h$F0Y;DK>{J3QmJ}TTI)QRa?mw<{-1;pN;c9>#(lu_n1r0E*$bsaL>n$Z<|4vw_#kz4EGnKv<HzwYu#w!S@w5I|Pl``3HEzPhxX5}-sL<a!jIV%nzRY3#chR^Q<?lNqh_R7z+H4zdaSl`TbfzlPFP;GJq*cSq=G8aHra{y(i#0GDiX27H<-0r$KL~P1HQ$A$g8b`&{CFoZgUvq?8e~X+hrl=;(_+$w|2#f<wDWJHeWNfIz~wlprZNodHL~2k7uC|CubHHU8iqG5KLKb|Ql)3Vh@ndYhDU*dK?}hW7Y1&z7#r{MrXJC;2Y@<ICZ<7db6qFfB>lZq%H}3NY|c0vT%I#Y%PhU(73h|md66dDu@J|cWfDtIjj_~(*K|qwSJZ>+i2}g2PDzFzO)bdx{Bzzattz%$djU%Pfpq2iNTL0`yeT?32`iJ=duXH$ZxdelOcf~oS)-Ad#&>3;nt^omP~3ANU!e%i!cT<1+c6S2MepbaF8~^)C>@O|O*A>%nR(g|(;aJvUQEdp86dYvf&B65I(}B5;KF2fy-gUiQqf-GZ{%peU5}b7J81&D-lv7bnW<n}W9id}=z3rc(l>$9s0a26$u7$iF0f!Oh{S=UV0i6%YB9=bo2If^4WS<-3$98LszY=;wV$wG#UD<aG4n&jFnV(%RBr)GFENk8z>=lvm~SS2LH=X8w^F|f;Nm2cC=_L+<PP*=-Xe)0`oRed;zZ7YPN$m%R#L`3nhNJ7X){pD)fhbT%H_?8qQYHE!QEpHk!f_Fg5Y=gp*rG{hmas0z*6Vht!^S{q}hdLgZ*$I^oNsLi`!$}Yj9(64VP72^)}Kc(1RFUKl{6Lfdz&e@6h``cnD_E{wiN&%X|}uH5%vkaUJMk+Sigf=SYu5ynziq0485Co8Dp4e?pTg;!Vi}+Dti?zDU+!zrn3*VuGd-6X`KPp(DUDrSV#p{;PN-8mg_nQV6Jv@?TEA#mjn~D0lC4e;Q7$94xnn<y7<twkhQaTJ99MXmHp$uih(+XuhT=R6+g~>ERr1c`-O~TfsqR;C>@8>LFEFUsmKFQcGrmDwT5cz63*1I9$ea@5G+mzI@>gs&a0PL4RndzwklZceZ0hCrj2Zbgbo<j~%62TjUx(rB11qkjI`Xx$Uw|YBJ@d2JpEA<IT$^(n5y25WU>XZ-#6p_2qy6;wH6vACyY{q13%1MycVE2@rw(#t-3LzT1ZWdt~wSLkTDL@-i+p#V4n@*#!1*R5_Gddu525U-^oXxUa3ETns8LCvpb8r06$VIFlOmA@F4`8*uBo{@UcXetc1|{(j8yl0#D&8qLVr?P#GWC4HaXH%Cv#-9jQ|K=?u1L5j)B&u%+iyD<QGXkuBk3)9l3N(n7;*R{LNiLizdQD@XiKlkJ{$QL4eS2K35$@5NSZY)x{4z?JAt3Nt3Bx3^3jv@6b<^waAGDH#<9Rao(8`um~#r}=d3R*{_rg&l#$6vdHquT%THy)3XKN2Vgx=k_2S=CjT;75D{Bwbh2$j12}nL|17ZE?YrCdE39B7K!Dn<&<hT^mfB>Mk3Av<&+FlV7?o>U9NS&5}-JRm+;9bjQA13RJRTtoCknA9_cz%=PH@FwD7rX;Q|3koTL}X45H7t3q|`FOuMJpWq}`zVxu}U&W;7M%ZH;ubM-azX4WxZa&3}z$v{#ori!T!n#uR#vf9bpxhwA!tn9=u<!I+rHXE}C5_J99C=;?^+#GMM$4pfoQZuDKL?+hlCTJ=IFv14c3~;d$cBRAf0k!4?<j8XI9GK9U9YY1Lr_0DQgoCnPBf{DhTT^O7iC%N49QX7ru_+bu;K+-XM~ahS7)l;c4z-dP!XXX_9U+Se6`TWcUHCUk@#vz!Z}i7Zk!Q)QM<v6fW=JF$CoK3@RbTz>K4RdJDil;mbw<hcsq#YZG+t(&Kyvd>_oiIJ?056_P|O1e7oE%ss&PL#4YA!(kya@!-H}STz7_3_DqTp;K~$LJAF?3WR)LtfY|R;(w89KL=nni2^c(-oQ$*#_`oST+@|X8iIFQ(`n(9V>6}#~JW@6`Fm%o|ZDs1D@3+vL12p+EHiuECnf_~7r~J&YayDd5H@y8tO$X7K6P++n!ZmD9y+VL4mXoV`MtrWrR{%gXV)LxJWT+^bAseZ-_zMn)tWtOZce5b0Dd{fT1sfn9$>TGetSwV!koBBp?J!7lr??8j5Iea>z7^-O-nMp?{1j;~eq^AQ85Rb%tcavCdk!c?>(|q>A3V9BmGQ<#qF*qqH_*!X_*Hn93P~rf|GwO5b9?;!4s5kRU*l)jL40lb`H$0+Qoq_~uhpgzmJHdx0z+Au!-LAMyyLUHJ~xi}XZn#YsH>hfdk`1;-*aDBA&m$P;Lgwaoi+1!Et2wb`Z>~)&W9FqDR)u8wK((Kw1Z{fF@P0<R1k%z8MkkA+zJdlC!rHL=uD`2@&1pTTqtd81Y~~$EGP9+BsUH1g(%GFK0b25SFuAv>yh`+A03sxc(3k9;hWzs{wGCu9%}On60){%)l*KAuxU%a@q`s5<yg`fNr+iAiYNOF<vIx|R3w)$#XbQZ<Qc{_a3_-X>)8KVpUDPw)FJeQ<}{3SL0}2tHWBJ9s-VZLTfV9?7oBEB-uJkG*fId=qVX)30s%4C!zm+y_<6}lLdNg^(Dj4V6uocCZ3=V$PRymN8}+1l@h5-ei5~tU6h3|Vg%^c@_KmLT=a9B)z~xyz<)RQnDXN~}5`><*oq$9u?y);S>d?SLHd%=fJ*$}&r6G!6hBXphG*V?9QqNb$^IjoJOWQ>&j#L0I<0zokT{%{W-6VuQN*Twt$4x$I{*W*rdz}bAZ7YV}#B<Y0)5O~JV-jl}!4UXB0)>NqR^L_!7EM&!nS+R}XKDPS{HKIIcIdB3a&uOnwUI4yO$0DRuiM})WC@=Ny@<8vn62bD*gkg7?Loif)!(f@HUvhjH=i7zKC9(gzj;a<Io=>(;yL0g8w~{DgrM{)=;?`^$_hzK52s!N_g<-YP>e)lD4)?#%SRHFB5}u#c{yvNvHDiU;i8*F9_tsf_Y)?s>GhMoUOI=lGC-N(=bv(4%>OE0M8?#tl$TbWw_e@tX|K+D)!C5QO9s;o)sud8k#y(3O^Xgt!;*OhoK&0DDUYw{%1S0m&V6M{wp4x;1mno$oiD$dIDMD54L}sW^+j#6>14Os@9luJ@pKz|9Q9ZAs+^QCTXQ67)d^5$WO{9x7wX-SFxY5kN`}8&gGaWDFC@DN{9TR>$b=I6=x@{eK{d!ob*=)$HZ02iC^`{W(?nTGGe<Hup+`cFMJMA{8~CyG&N|bc^d{rEgO{ADkXfA9cShhWih>r)W}Fo)*i9vg<4I2V^EG=deqrP@(8RJcfiZ`DsH|N@Z4_p5Wrv48mS!7UI=4@027=8N6;f9G(e#8-fy>Yg7Q03h6Rb34%pEK_oXp`Sd8TG^WBkTk+CVdcvElo+cr!H@uL4>y$UkWX|1^|8)rNYDbyz0JzZ6ig9v&#@(|adc%M1sY-l1yPUiQcv5sBArc#)?Xh?xi^lp@<tpgY7PZdC(%c!46;EJ-Gkz?Gnnz|l%RIYmgZsE`X}CsA4$ZF<4PKa~)LV4U@4iaRanC8MkudmA=saa89z<Xkeo?V8dX@pyu98B^8cavvwSOy<YYdRg7K$?s?zGoWr~=_q%so01)~j<8;=L?5bEt~L6{S^3~aH;C1-IQjye+580>UvqU0Bj?5R&kM8y^GCU3V3o689%fD-+o`1U<OqVS#Se57op*UumEWQuc<g`0@4JI5S_`YuS*g+#LmuMGs!UJLt0Zqg+qwE?!v--K*Ro4!kMK9RDfh7WFg-$2S<9>HM$Pp}Cla7vhe-bXoR&iFVcgE=2*E#9C-H0-o{Z42n0I;WXTdTUfd~HcD4REo3UqO3Bj!Ohmzyrt;3r7>hjJBY0mp?XbOx7Kf+@jdy30Zel_A~{NL|mdD%k|9E(MUi8G;^;g5pIfwSoq*6s+3J>Ih(N82oT1KWbs2tGihzwQp+!>YPDbF~uy8=obUbz7)ku_F$CFhub!Es}@5AX$KKNq#``DB4ud$CbCrgmsbf{hsJEY<}CPP4P8V8BW&a==Da^%ueg0L;+u+d6^OOjX&K>gj0fl22<5CAAF|Ndy#g@AlCF6)4J!tFEoBZfUXvMO2N+hDQalR6f1$dD=iOv9B4h_n!SdjXCO~<~^pDf=Bd<h`-%+s_=?&RM3@bkFovUQ40o2%UViJym0wfB;hDlvxV@R7a$S_pWJ~DsoND$9LNIW!(>UT16GCA;jML<4cGk1fL85q7-RXY@YF2oqKehx-`o_)7^q$P-sCJmjbV#1k>)0j}LX4M_ob1~+DMw&|?Zt(3A^zUHwE*Zho^8R&ckt9c^l;#3~A%4^&$S=O#w09)yAOS~25(-!kgw@+@Q!_Wd_2S(xlYOLE&<8q(?Wv?5=LtNR#CsW>CO?{`Kz^Im@fn5P?l4c8GmC|{1|-+8?oyKW&Qn#NPqmZCSt_ESG7~&P4(>;!a2nl^n*uhY@(#Z<XcWHQE<acwQ>fAnBYWyZi`@pjt#k+u4VFSi0%A~kICOmTH%)rhEOQ{$LTJ-z5<4r8HYaMc$5s0nM}vhpu}h{M`xEi@6Kxln@0w0`ktGuj;c-zBvOs2&v+cFDE*cRaP#M7h9zdeU55SZAH}^>PEzN#{d36un7sPrEQN;$oF*3SvlB+{UpG8>LtnJoRV4}5q7*xBn%^{jM_5y~~_je-L%69OwA#HGOW3wBz!!>#R<#iVxZv`;Z3;`GKj5X}8eoGBx!}R6)n=l0(xUth-+K~cm)J*w_RZ@(iXj}lzK;SYNu(1|!i$wO;zHI*UB^1zG0$a#wkPq2B;=iclxom%<(gfgYD=M6l6gAV14X(t0Igf-M92B9GGD3VRr<fPtjDW<DpX8c12`6%YuP53E2A?CWE4%L7t8Bg1A*!z)o&UB6rK>*Hi|bh({vk1Pm`Y*I?l?~%3MULxcgOJ_9<v_p^5_yR(k*jPRc|Hoy=47H$RQi#4krXJ{v~VSr1%2@UX(uXLPUdGZXZ|%{=XBPWl&FaV8@k_v1i-^yyJDlRl=kSa3U-+*`M3b;L#^D%BFyXNQyY+Fe%Ohw6_6Og0w`IXu}Hl86zHNNR9hw$-gej`w00aFeKQloH4&|WG(lJ8o)kABp*%v=3b1xz{>owhz9A5=ys@iV^F#(qYluhoMh1S9wvu2KrfWOxZ#DMTbg8pgE>91&12po&}n|IzaI~b%}H|{nx>#$m8(;}+Ub&i*2#M7JGG$<>^n@tUMF-&k{%`Z@501Cmw5fr7Ns`#1a#8n`9s$hNgj>ZYHEpH6K$!&hPvU4SBdcTtOVOzyW-bdX9c<4$cXAw8o{V^{+Y*~9Q3l_Jj`G%avFjCoq}MW_mvHxXio4s6Cpd<O<jor;~YfgSS#GlV`on>*)pvLq29mudr15mTMXMAG!O6k+z#9<pAire8qc60L?X3fGi2?#yu@(ApVSYW4p$85OzN7wI6Ijy$!oEaVaMu@s2Tt*i(jhf0uA#+ci6wCxX`(9kR6Q>^&+2WRakVg@4;|WHhOsCNR_-UoIE8OBH}TdPN?44GUh5bS3V=3=AtsGtKcyALu9)hG&WG=W?*-u9WIokhyzI)Y%Oq1gom6qe?7#Q8=yzg8L=gP602YZdDTgVxHLI3_RcfW%p|ThrIsvyFpMsHLZ=dR@+ing5_mRtH7j6yvc2In`pgL0*U+!1@XS^YfqtvKhs9sqm~{jpEsMLm(F9k8@rUjAFY`|JHMQTnV~IsY+hwYMrpJjuv|6^}Yxtv2#qpM>hM(_hci}#EePYXHRi33uYM%Hz;m$0frq#P05qa4wp!6vWtl=c+dSEocQqyP=V!wb~S|ZXcQ9b8%=h+s7qX9*gl1Lw@TT9-~;Q&E~v_WB6W)APh`xpn;L%>fI(XfAVQ~N_+SD7c6@IC4Q6%X+3wX{&5g3e1h{T!0!v=Bz<RS*lc9CnQx9?2KB7<w}&UTTxTgz@qxHtM0)oN3<?Ics$4mKIzdc4MGVvcRLMmhJ@NC&V#WOzy6%1jFZrfnL3%0DA`@-wS_`aJN5CYNVn7(%J`)N?^|>UVNhmo&p#rJM0@=COKZ91H$cP*&rPNIF||HE>M+W+W??!jU<=VW0aH_w#N`kTWEA4el%L@*sITyUjBl}q;I{6W%(~|_&_C3x1~-n+7M$GWay{``pXMGJt%-6ri#DoPMF|ZSd|6U<c1_a;|2WwGjJ2%>go^Fkkacr&YZaa>t|@>UH$z--Cr)K;B>xHF&mYf8e^aL&l=eRbin6={&yWqd1B*<;)I)^@khrF=YDJ+#{B`~Td)0dSx&sZoamHKRS%$15J%BZn`+oSKm%j`m}omRnK9ar+*%|<G}<Y)sZD3(uBWZ$5<@D`Hy%r>2+d2MqR@H%D(NP27E#YPk}^b^{84A289|PHC%)x41jYYscM~72EZfAFRT_Gue+_5KGv;*!cNHM`VLdaahMI$9El2c)vhhGfM8`7HwTgX@77&qRNtCa%q!Rfcv4<f7-rgZ+?+8p(2Tv;^>iRhSzF_NQ2UfNhogj{T@$qS}*nn``LiyqGNkf|&md;8?gqafOPhi^*{u^~M<%o9jrP~+a0-F=jF67i?7~g;=k32$b*(+$w?8Irunmb2ma%W%MDng3v<A+*Kbc@b|5F=%}*=vT{6PRe<sQ@IQx~Xj@jA<6XGko}fD0SqnB`~_AHp@2k{wEyxL)fQk>k(3ax21YTw3lNRid|(LbJOS1$Lk<3*D+&4?CwL_M8r!x_5%rD`l5;r!4gv&1W9YG6euWV?8AZ*J+e0sTd4YkIHDTSQsszz)oMVc7ThS+B;j>MngsPRd|O6sawn}wF@{5;VabeMfKtl<R1gh=4_)p0F{1Bet^udHue}K^_XAAWv85&1-e(;qvOmn52;nctshb5J=csgGE}eQZil_|ckxQ@Az)Zxt_&;2wS8$;U)~uhCkjGBmm26i=lFH3fn}GH^|0I()w==`g@0g)w$V5O+3W;!68{A+eL#1m@@{6U360lQP9b4&e^~2-{hmA3!i4~h9&*54T1ar2)d-`IeC(pg_%|^f)5nFfeXYUq76K}k+5ITl4u%f<H50EX(PR~H8SG3?6qCYiZrAcX>?GxfjBrJOeL;yr<mzdIQLl}S?T!IIUANwR9A75pHvfUGlCTC?P%dS{vJWc7hd4FL`hJT7dfu5eH5C{b93Ez4!g@>?>nW{Runq{R_NpO4<I;^Nhf=cPw-*E7V^H4MI8?}PX10obYy)h?GOmy=BslfC7MI*#-&XX7txTsi(u7?R)7g=*br|4bVi#a9BeSMBxjQ(J2yQAul(3^SY;1O)!yQDsMY0gdN3t56~K|HK8Bw!*;__K)-lNX=H2s%70l>3J+VI3JVZO2nMsNCdvsm5K-=Mgl)Oejkg$Kz-fyjh4kc|fi;M-Gb~S5g|#CGGXQUxsW~IHLheDm9+b_qvTmhA<E44rY8MR@V=>Wob~=A*SKL#+o*s2Gc6`ZnDS-<MBnI=Uz6Dak<E&rd*tIFSaKRDTHXsY+S+-P&$+XN*g)qYcf8WmE+3Ev)Uv}8V<uWW>r%y=LYCLX(DI9>)nSY?<vHQF6>}g@K>^b=L&3o3ZrA4cgFRIMY?b&vr2tG6l6+MD<ue%$~z+7rIq={N|sD@{MgDf7dFuhJD6sD`NTf}2L`zh|L<#&phmzI1d9n$I`_}CGC2pCz7FTFYM;>a-P)&)isG9lre{O{2$G`a$b9B4<N)W3?r;BGs(f@UVHIjCrqm#&xu+h=0|C?OF{J`RJ!;%LdA5g<G?=+b%}q@j-y@;XxLsI^(J_pnBHB~^_IJA0N&xA4M^5AhYRcPtQZKBtBB3Zm;y<5gdXyR!-D8+E0*Bv4p_8J-6r~)jr1oZf`R)zio)J<2D1Whqs1j!=3J@J<jb*MLeZlhH+ZPBU<2orJ3nTy%|M{{o!Vu%o+2mOTjKSH2Rt?vHv)Bjs<Lz6Q{c?%8$XKvrShJyVyqb1I>+45^k=aj3q0|G)JRK{xMD+v{vCY%2>!QjOGm9STd}hq`dm9sX0ULs>2sGoSkX|cpuMZ&C{XA|LISk&tiqR!H3wB`|h5uM$7qG5xViL~91%?6v$`aD0@-E(a98f;+xgvTV&ol&QpDi;|xbC|EKXcCD+w&0N6>I{yfdFmWh;-qZg=bGVu%I8q5WhvjMEuS!s8<Y)s0d$GMxc%WT3T8-SuuivmN@jkLt1$;O#GusGJ~yT8SvC*SaqzKH1Uz0PT{B~T6<^Z)2{{Spta&Li)cwjDi?f-dT`&-C#hJg9Lj4^X29{aWQ~dP)hOA=C00ms(i*-4S8LxSZnhaZz%LeZvseX#ih*g=fAj{0b$Y&=rZ-Ms+vK#OdpMesJo87r&&r|n^eNDLl+=GMnU+c^_7EN)0iJ37tG+1AtWHp5!O_`4MXZ?;sEm}}BS^j+_7)Nsl=r88yfz^a(I-7DSe+lv6=zQIpzO3d<bkn%c-Y(J`OqM~Ng#2I8a?b(wiFJdMYkLHr1zXW)lQ|WM+>1CI#T3+v!5#Q2aLs1p`Z_~tVZdh);Zoi*yblzYq-C{<7wFO<9W!&E{<{CF5K5WaqtaDHO(1Jv1N`6V=dRGn2iyiw9sZbafi7E^}RWWHaOa!MUBxZ(Bu|(F(b(l-K<6{Mm4eB=n0=!bC6e8eFfR^<|n&JFLo&&p?mWyIKNeY5^$bHG{Y=ZfK`EBEl=Xo`k*CritNjvDOCv>V3I02BZK%}nfrSWh;Hra@oK2Pc2?yzA49;X@}4PE+OZgHX08y{X7kbfgm#Zj{FtCoso-2N9Z7K6;|BUIpWFZVHyKJYu`7Ogl?wBo*Qm%!%;gjzG30WYL}IF+T|8IOn66eRXfAvpuTao!r}hazRWchiuOd8A$Ko9tNSLV2&z1!{Rt`h9!O)lHdsl@*YL^X{%37&euGH3+tKL}fj>ZpSJ5)#{r_yaSGvj3MNC58+$j*OqhEd=han2bn)R1Vm8aXv(%k#tSn#f1k6hPAAVX!Pba?(!7w7>s~*7fiuTZyUN)ZO&L6rGM`mSc!2ZdVX8z&0-X?5egA5svX1=)dUobz5raxv+r)KWkQKrb08*JIyFosJnIW7!Y<I=yVn4I-Sn5;i1(!k-DSTH);3!r!Wur8C{42{KZt6%DtF`Ln}Tpt_Z2_m!G`(0a|=GOPnStw+ESAtreOGLO2Vr+QFHx8nPF5?Da$><K~v-`u8zB54(2nI-+~{iXkTRxuHRTb1Z4ANmzo@24TjuBIs06NbzbKc`Jigg>c9Vhlib_^y={)aFvC4Ni@W|ERIt<ix^aQX%WL|ZK^c-H_0Umf^!c9HX;^8`{2@a%I`|t+5GvP(A^+9Ji`s4WDD)!@_<lKDS{as(yP8;b9OAnCMRSe<&V@r6?+o#M~)!wH~<g(;;YYl(0PytvdSF;W*FUY6^iTic%|XV@>^REwg&ZW=4w#(R*q>WlYv#<7!>ciul_At6qtE&Hug4BAe5gU7@dz*#Dr;6CSwig)=-`q>s1)sZr86U=C3Cw4V2l^2d*Tr6VbD8*i`hb^y#6JfZgK=IaK*&p83uuXuU8H0iXjeH%|i>-8L8VDQDb`$Mm)P6WpVy4}k@dtFiO~$+N_-+gVEWL9SfHQ|=?Z6vBeSec@&93xhgyMK<`YIWnpaleu}8#5r(ec@c3JbOM}^dL0;I>i3Jo75GlkX4^;$Rxzl=x2`qdTY*@{RaJ_Fp0^QEJ0^02z%3|WvUGDN?2=Px5{tUzp_b0Cn@Vk+!k{M)Dl5)p7v<nqzwIhqM2nEPij<k(eq){A%%vIE3-=|7rQ~~D=nYtp!o$mzB?9RXs=}5-;^W<s@@gS28rul8>L=3eHJCur|J-wa^nJy17Z<Ao<+g*k4=_|XL5&cRA#wg>#+05f<wfACjd=Fq-cIkukRB7TY*d{X4tkWwW9SBON~Aq|V!Cy1N=0YpJ3qx~)qzd+jWYU}JXf_<*pDg@R5=xYW5l0rCTDl=1nB>r^7ct2R(m`R;3yY%hBJ8HaU;PW%LR;L8ATMKT-c-9dS!unV-zh89Br_?53NM8wjDpt!mE)vOd+3pdY2<lpUgoh<^i?wWj=vSyXR5zSUSYR3SaC)diAN6TnvG;H#9TmV|#T!6f7U#lnMe4oBMVpCt~!^It;EWXy1pzovcoWq48ffkOg1Aj!Ve5thEP<{vCP!S;}KY*~%qa6p$DDD^VyKHrqeX0_oa?Ub3cmoI09DKCqtdJ)uP|UMFRb9;@Ut*{Pw4!xl|F$kN+{0n0uuJ9mVn;5!;HP}QaRe}Yw~-@wow_Z7<<XoYbO4n_vX0qR?u0K?;fU2w(a>a0J3bI}JBw)_O?DoxDi8X{IXANcw4R9B=ENTs<lAq%knX***C{~y2=1r<l%uqVZyso}M?ye}li$D5+G)2`#tgiqy#%6=cA^?P;8%4;O<`q_UsDI&;CNsmYxmMwkp?1?XJGar}8>1Nia(E$;qZK|9JYlkE@SuYTWe_qY-QNNhry+FsrRsB`tq!%(DU0b^43bph}=I4O2OGGSa4~bjbTZ!E+y(>h-e8?pyN_7@X!-bbo$WmZ>gVg)fZ~jltyARn77iL!FJ59m6Q;Smm0q2n24d127ZGOfRin7iC#u07M=7FRs!v{o)Ok4d=e2p%HaAO=qm6Pd_<+uGsXLG3~e6G19+zkQ;s^I9nNyLk1L@UZzhS7kq6P_6C1qJ1IziAkUr|S)Y-rRys%5={O@UZI(^44$IpsqD3cbZ4Q6kCJB<^N`&R-_9Zd4lTXC2wOrl&@^Tc<RTM9OdpHKCZ=IN!@XF^KDBn_-!hgfI9af%JT_R$+KAj)%IzPyC1Y(6{!yGm8FHfW0G;^P#6gd%{!@G5*q4{5_z;RYd0ATe86(oYS8@Gg-R%fw!9;U<ZN6>`~Dd2I%!2fGx^Ytc3G&(o=%NYoN@*q;pi8)l-`-iL;|-5kZ_GAwR%e~saM0%Bt6PF5LU~^!NTK3?+MEVa&UPP2E~hOw=J;pm4ad3B=mqQ8l63WB8%^aGY`lE4d^BWp&87@^=u)8Zon)#vtcmG!LgXE&jfkU+dtjS>cQ7NhWZqp1AMDFyfa?FA*+f+*GDG;G`fMuLL3d@9%CdQdWW8Nj%{&3RKu5vpb2H7$E=kJ=j(zExe(RhDVrA$@HTw|*+9xqzxRy`qy&i4TwMTANmE!TL;9$*c1Up)Zpb6qa(JY-ddc`Lj6V}Uc+WK)_Ze;y=$Y6J<!Nn3d07G;zuJZ@HmyX<`k&#tG8!F!LY2?bEPRejZTpYHmim2L)h2l$g8tlBU{{BFK;~Lpq*2Gn)1eMu@WN4xD5x`UJEM#CUV>iN?B21!XcvzmE^V|az?x5zmlfus#)Hz$5zVq5o}#ibW(V9*q6n+-ub}KANX1@fYdr<O&IDe|>KWA4bV0SJ*>?;pL&Pfgh#JkJ3M1CkaSMRkoizU7Y@C?Or*3lOjP?=@55ZY#q;7dq&PzT44SCxz+`vUoC1Y-lKD@#wMLi7bzlCq{Ojf>bmD&HrdJ*<sw`{d73E>|*A3o|^0CuyCTs6V3=FdlW;|~yW!sJ<d{?{VxJ)T^UWRf+avPLuokQa3XKhP_~!*dEBj%;50ZI!uqGY?p33^_5@O4u8_UO&XJ$;j92`!w@~Zo}M1kl{-(j>S~q>k|Q@OD9t_4DPr3V~tSQwG?TZtuTrC0-OUr6bb8t)@C}wsyaC^C#hZ7N0@;a+(kE88f0Yh+T)&eVn+XEXI|(&YRJ$WI$<F@+TNMpCXbhmX~`wQXy~~HRORW?jmYg67@vb>SGGW<s!S%gg~dA^kOL4w>QD%ZM^yFwlLi{}8D=i;M$GjN$O-#QkO_1c2E-VKWFaH%GS+UZ;qd02PmJ_+@`V9)gMhYUa(sFrolc_|8|bhTYSa1$zp_p4XNbTIF-Lp}!M})2I9DLTDRK#3G?C`?$%p4&$T-hagUB#t^$3uI@a1e)G3F<(etjYvvBgB99t{~Fqu;(y)Iudg1fr1J;1UyLh@Quq^iY6D`gcLLDp9{>ZM7Ftx<P_J7;5ucDrd6>vZCZNg(~r}gh(DW?uL%Bb{{N<jmYEs)E2BcPFgMtqa#xtOE?R|UqpkNXtz<h3rTG-F9<l^Vg#v+@dIvZ`1Au^U~3@Pz=TCnCM*ZoHk9y&T$NxYJrUgfT0}%!>P*pWfxYIBKqP>kfND;>Oc#yzAG%b{f@a&R7S7RSMn@xUKyJIjA`_dxgm4U+*~b)4o=7}E9Fr@tj0EJq7%yF=qj;l<lhe#Wgwg7J!eg}5$M8&n+X9@qYmnl!B>GIjV1|OHaxXZim*5`28WFq#k`Io3%V6!yyJ{SFH2zyO%3q!gG?it>+b%lHHDp#i?Fr~qcRAMf0+4W%Z}l;89=q0nGrwoRk*qDq8=UFCX6?<sn;CRb@?(Dr!=2AxDD&oxtM@y6?sTsZQnOGn;-^<J8eYh0x5|v-A4BcxbhoO!C>zrfKj~)ETRC5^XH|*FZ--|B=G_+*5#b$yoagerUX=(bZv{sasKq(9-83oyxtPqz(m*Sc=(Uh;aY;vkWD=jU#>8NzjMyf7BF7zZGyhA$6TG;Nj_uW?u!PHB8kIGFJr(SpKVEP^{GrI4q&Ko~ot-_!<OiQ7tV>?nIAD<yRW>c&558VRa#!1!&HUj7U`WN{YdcK2D9?ZL8GC|BAOPFiscu}>+ucs3W}u#JfI#6%smvT5ZgrI5@pb7?rz>%k;n0cE*SRit!p!Wvo=reBI0J(OlivhpoW>aikf%@3i7;0nrsi)~xs01CO>g$TcZM(h$>^p)DprK}gjEWBzZ}<V?Cg&*<5Y8T%I1&$Y=ShMmv(iq<TL*c_bL>Zr2@q3vvR8FxHaS7yzV|%PTCoSBk>pJZ7*ZBoo$c@fB==IHLSBJQ*Q#7UTlt@>&XE2=Q1!a^AK2sXW~v@wpBwckzjuCKrvlF(A9mrWLudd7!*8EZi?D&?Bk#C`$2KSK^%BHe7CBiqel6v*xF5?)i4evFOAQq0HE`t*_EUSgEUmSN8NbJiCm2Ag5`Sr%&3AqFI^u8GV3WqYsJ-vIDW_ldO02xGP3wcUI_=)0-nSqX<BO`XqvN3N%(0WUA9loDh2dGNv8UPmO%>aw}AFbUeLQ%U1eUGGkIw#_avbZnVl(<Jtrq{G!_kj5*k!oUpMPFsI4`woRqcF<Sr(SQ<J-v=<5_FEe0N9Aq~I=MCbw^hN}sxM4k&WOTtkvwqzWivuqFLZo9`S4DUr_i3MBnuTZ@LLbG28AG&ERoH}}NUDjKc@Qq$B0aQqW8`bdqrG5u{!;wvA0P3ETYQzE@;m=BSy{`ym$)c1&g2Ub??1te2ucBZNER(UAlcRJeJw@N@l)_0=6}3<8maR1=<M3E6>+J7pHEec#VuE(DHI~#1nN|`SWPG~iU5Qy-f^TYR8@wviJ=KsKe;?>qochlc?Lo5^eM9310JS(m)UaNvVn@-$#k&v<p&pQoCxdia2BaVc4n2J!KFE3k+f#grTVfs`6GN4=;}#XPHvLhHrPq&Mv>~wtIfjjrD67L%C5stNC9nP!Kws(|lnq4!i8EYB4V<U~5pHNX{Cgt>xnl7sB9ohvO&XTjn|QHX)n|?>^QYseN#d6+(j_X5Fp8u02#nD*dO_H}`(XEe6KuS<&u^3C;i0`U&Zka24p(!BY?xeqP1YO_XXtV}X8exPg(-Dc*l?qGMpK&woPr@Wbff4CwVs<|LC^~ejc*iUYcfS-WiV_;9L<lqT$cPzmEi{_za2&Xx*)1Jx<KnDd7Vv5w%PpCrA1Nmi}9qBC*~5wQPQK4F<RaVyo#{Uqi6T^Qpym-HZ<TKZ|_)u$GtMd)Xj-lYzV46($1A}v<#Ctli_EQuX^4f?PVFVS9bgxJG=h$8IM;%b08qV!(&hyjiuzceq-!(t%8ZV%Ot>t9$@ndJYjukhFSu@xo~`d8{~!&5`Adw1s6~XPDZ~A-j0glE>uMr7iX>lk&VopJkyU`YL<#0{xF1zlIs|bE_UnZ?ov)mP)6HP#DOQHB(88J>%}fkj9{I^+c#f1^SGlq`-ZzcW^RPX$kRgM>{Y^&<6RDsF}SHI`grFWvt7Bh7107JV~8)gDvqlY5{%|8ZyVm;uloLU`ICG7h9H>i+2aRi2lBiL2TW28OD{dhc=VuVJ6!m!ss!BSy)#XR%<DOkqM5{vehkb8cSk$goHf}~KcS$1klC{n9%nY8GVTb7K%CwCOq!=vJyXS~uBl>vq+xS9Ty@1zh(<VMUf?3}=whYEXTA&nE%MVP!$tnhmDvUmfNCOge9>Oa;5vFL(m$y;_2HxFUVO5}cs5JBYF?Uo_HcnFt^IJALtchHN^1GQah8ee6Yw{kXlCv8jwt-|nm%VlZRQBS4t8a1Fp)VMvPhi1Gutu@7Gtgx22$HTQb3}ZSM4r}Py2kesSLYUz+W~zSPwDzKC#N|$*$*_>`Kn{2bkh$#y||I1sU)U&2Z_9l5)~TP8|HHphbyb66$`u!^)v9Dd|VhL|UfnKHLye*Gfs4YBy|RZa0~<t;;(z|2d7%^NbdnHvu;@0%oabOc(pHVyFm3`}h#YcmH_^;%jI_B>}dWyWfMpf@(Ipq77f5ulw`LnJXeuG^jpS^6+<Z|6WPXqIv$>7lS!d8YsBZ0hpU2jjKue*V4Yg6tPbee+1BI3BsC2WqKRFJg53?FF7#~#X;6=nlV2WMy4px^e=WinuKS>7m!@2tsoeyNI53{GJ7vUM^eqW8MB6N(Fg0TfuA&UCVL8WY$#8juuBegqSbo&Zvky;DVp(n@Y0>RtiJ>p2E@%TuVfj#eIUf=)!8M`gwZ;OI@*5W%s`==Z%pwZX+Q)xtX^g;U`gy<c=q~w0I1a8^-a4wy$9Gnr-HRKylFic0G>1Pio9N_D~@<Hzysg*AbAx+#tK$FZKMk{e6K;}tKkQb+D$)c%!*PS2@T_Wyv4lYr(x?wrcwT@l975k<(Mm_9Nw0fqT`rv<mY*Yw!FinpBoNw$Aa?DMD+{&9Txm&O$7K8Vja(Tj&E|Wb-&o0-PPQ5rW6>>c0FX56s2Msx1xuXzksWN1a_<tZD}S#g1(sW-rPg2rh@gT>WG&xa=x|tX2${b^}r#B)kjGJdY2>*5yC`^tR61S`$N>Hr=tXLQetjAS|8*!w-UdY+M1G%2a|2Jb6SgriH<=|V-23k5P}|8YFkG^?3miqG|BIymvY^WYx5LJV1*}mBRu^9!iW<@1u%l$@T5f82_`SKq8+ygoPzSoA`}$Dw`D`1B}rnBz@Y^o{Uy*p#L*H|NJD3@SI@KX0o6{-zW-cL9Ixk%AjnCAj^aU}btX&K#$kx7eV2Cv!6M4g46LehX+PFeQ9XA^&8F+%iGmR4l{G^JDhHk9vt`M;m0bRL6S(2KQ`)tS;FI7+0(j4sme3lu9SwtK#m!MQ>FBj814gKl-3tLt-Bv2VzA->a=rr0((eb1WG>;#@$Bi;7)$k;yi;M?20ic950)$HlS|fTw35v-lV#MSs!oqtYB6KE-ZIzn&LI+qnwRh{>*)$;?6k8tI+HV=^_VI<!7nBo?EUOw7*E~@M(GDAQbI8@$*ntRXYd{$Dd32eKTiTW;7M~Yegj0fH7TiGdp-*<s@7X)lO3)bBc0K1C(Gx0lzU^nk{^Ejp2rj2kBR6-y?YIVV+vrOzdGWYUR@kc)Zl8QFRS(3}CilKfPI@^oCcE5D-BVY!SSNj3PbT1`7hOfCJ(kfT=2I)H?~NgvE<81TDVI+;r0UY~YNne!__ysKdjN7qgt#v!W5D|Aa;+;*9Y4W#%32n^noBl=!12~o#Mbx16SI%19)%-df;P8wg00(6@hmR&0w=+e6FCG=1d1%lHA3)8rm6$9xKEcbEv)788&iyX4|-sSm1WuEPLktLlM4dp9vPU)h|OY2|Aaw&q?A%7nUav)+3gNi#F@zEaWka>I0I$_Q3DuU!tiM8y7%+Zizm=aLtUzHQ4_=1I$$`h)GHxEitp)C`H1{EewVL%-8bgjAl~l}|DANq4U^d>ZSCFahu>Dei1iBE&01O)7ZFOt(ws)vm6)dWkeP*oOhI&&;Qx9k6eqDKF{GZ0_iE~w>zK>8Pmwt12Z3blx$BB(<(6pY)DEbNl~yX(q!gN!Mro7?L+iTTHl;K}V-#*vjK`yqU%e%(Ld(s&nM+UrP%v$E%;MIXUpE%JS$picS<&Hsla8G?$&G!SoYa{&3rUHg&EBer1PW!Qo!3<3$0}<s<s6Y)wXdlLckT6CZPM2!c@`n<ov^_$W+_=L6zmQ}I2MOPy~~AS87!l8J>Qf>lKsgMO;D#UVW7mVJdKM^C=&-?b7qu6DDl6RIF@)rY|rC*WE#@e?yY;;AcWE<3gK8Uq?|Thb*T$+fNbd^)Ku%L@{j(ap%wMc{kp$8J{3ptvavX@D%6R%@OU)v&uDxgv#!0AIk27MrrHj4V;48Z7RGNdDqn~+mcZe2_tg%_mN4?)F1nh?a)nRi^NF<R61m7~k%B05i6S127WF=hxM;Q(O{X#n9*v04md`Jhl(3&a*N?w9LVogJKlt5o-D`dqIX2m#-1y!SK5viEIgjt6d$6(O)?92|g0yz8x%AlaSv>dcH8<%GAGdQ6BL6$aZvPxZiD@!XN?MfXx=byko6?+fGVuk?1YaKZ-b66XOU1jr)MYZMm>&z*UYAu-*15MT^YNP#60R|ycvT;_>RX8NXf<7$%d)Dbj?D-}XTvH)m6C=AH8m#B;Ed?Y5+VZ1gaHr^weel797g{3+H%ZmR8e*o=gm<|0MgpB9H{0;1OQNBfX(VmupSH7ukNqa`<DE+^sQK33hLZewa>Efir2{E$;8NC9G1{qEDUS|6hc+)+H!byw&$*qhr{BSV2yM%8c{zQxqTzG*maNl)@7)Azebna5#>KepZE6V*jKYOfZn;OvoxUUx$DJ$KQ$Bdfa)@*XVc~bhz2lK1%;7NnrytXyI=vTKqjbCp}+tIX2@gGXv&?hzx{qL<HiT|c*TElJpt>knK}FZ%KJ8Wse`b_KVCKu*28Xa=^Vr@hg5fT5=ux*el7I_5u6`d63-6FXh4XtFFFy=L2sT41#-7W<j^aVi;ead$JZE)kt!3B2FE#z@!7q}Z|D8@+0ecx;pT$E&HcUWzDkifHb=;h*?T}d^<gJH6F1o|I^>Omdy^3OxAoC}7<<rBldd_Pv@Ty{FM96)nlLG=2*?64Mm@vrxDdX#*GXsi?L{UvB0uID4r2GRL&xbnc(K{HXY=qL9h>0WnxVg8v&dR(oXy3A4TO8F`2*J2Rr#z)w2;a&DQ0LJW#Sqjgv=me@P>)E*8dH@d(EXg_<Iv68zz)EaWezdKyj4zt~rLMJj2NF;2Itz4=6h=^Qfj}3lKp<=SP2hKGl>!!H}U3=v7T>PDZJ!GG3rOX5~>mgen6NfCa?|#q?CFN@X%!a6r)ccqVnH9V3NHXqKkOWFC-*x+0EgHEHEg;W0rF#wa$R3(E)F%$We>p)d(J!Ojo^J7looB#k^6K7zpm)H@X$0ozP5kev+3H48K#W5c0r-~!YH3Z>v#zyTx(8Aw0_N&y0aOx~T8@4b8ZT*LSz|9k14xg|T7Oiqsn?H}|OWxGp$&11h`Y-ISF>jx!_?>xG<4F_Y}i`<@+uXT&wv*IGNVR-OBQc-}0?9#c|T$Jx*`$s2bd~V0iF3NwATgru0y!c?mOeD)$ty~q3c95!%^>H5gRMw@S3yQC$RvE-0g@}1UKph~`pn;{)pn(Q;O;i$BgZ}ndJ4@i&)N67mkOKi|A_|q;m@}jy1r`^)7xrWAWK$Qa52~ZX;#!Li3l4RORJ5{{YbzR8WQJ5BfM8l17YL{;qLrm#X)udru@jR;MfE`hJvkW>p5U-HF4C3Rw><14ajAl(9T6f-OjHpGQ3r`x6gq+g15Js@T9ik_f?49jCfzrb&T#~>ULbY+GV<X$(vG#buI(W0Mx<k5X*Hk5wFnDl$Han&!~$lD(YHF)r4q7tsWk1&J|isHi3KaMfQqgYv8+~46Y13|l3}-+xyumaYUUy{Kqr&g2PiDF;>@vi9^?L_9zN&Yq6%hyyjn007`L8<;}~awO<*jv6Nj|E9LKaTe9^dEsOF0Vce(f1CWmxwt{q$qMmFZR;@XJqRO`kRV&xEq>vTM#&Q)A%OI@3-)ur56)YmgA;afK}Lw}IT*dIBg8jVInNvhVNxZh+b6k-fVthvzLi5OvYL+WOwQa15U(1n^HS}CYQX*BQBomsg!%H65*RH;Od#-AHYd6qbX_k<FATsORiiAo~7i;{c{u4?boGdYYLymd0eiDKg&n5B)5d|v-{9_yZ*4-X0=Rzlf`2M3dFpdcaw2M<UXyw@1Im+v*`xb%(TH+KIXUrX3D9A&%qUVPYObkKFn2-lzV=M5oj=Qu7<z`#NK_xv7gZ!Mdfi!R}dkUP3;_u_LI-?zusAoP#2J%5h9z1W;=4*6w!*E~x1kI+eWFv{=Pu)TMV5<ZmBMHQ;D6Xu6X5MeCEAlw;*iYkp{PD&&Zd9*V#Bv3HV+%ONDcy2hm3<?-*ghRu_1Sd=-rJM^J^MfH4NEm|Suc0-(dv{4c+&Fo9Fg-_@3<(2=Xh|Gq;S2gAoS1-P!7GYvY|P5y<*E_jx;XFV?`h?jM&aEQ7|fPnYlrM&d(6Fd`R!49v4KJ2P+87WK?_!ux~WiU6`2?rmfejM1_~q*4Yol95O%?XqyTU3o9pKO+%_>P>)Rz!C6lobh{t4;Q<ebRN|k4K>fE^anBCL|1yb4U6GY>`lwbh`%#W!gcTRIwVD5!JjIX(4Qa%UyMG<2f0IGt3Nb;D$3&#lAk4xLb<&PS85dLm6Q!W|>c4yOyqM&wtIgKcMvz@L%wl4;!kirrMVd>s^d*BYicnxeY0NH5#i9^}kGsj1!_oBbnVt;#2L0|$7p*ZKiE+=%j5N0>AA)7rOk3>Bl1}TwRt*4UdL_i=KAx-Q^q_ETFnIo+z9m$O6tU5@ej;d0R$-qHGgaZi_9`k{Nh|*@1A~QcU;~|}>`LXIDs%R!tJuo3ml(LV><D#LEW|-Z#hk}U$2n7US6VgK1l18FxT5rAznKmWS$G?TjtR#RaXMT8_W}~3y>xIphJa*H8&<K5-31B<-+?Z9h>sb#Zq$AN}7XVR6M&}|!K~`BNG?g=<kjS}($2Ncc(U}K!YpmtI$J}Fzd@k9`7NNT+S$wgz%7sIV9~K-9%v3SW2vtSa0Rn@9ohnMMwfVb;z})I&uBtVI2i2WA|9j36QTVD*vh)+_>tO(sK6PI$I~dufoaNGes?WzsceQehkD<PXAXyeB;AW6Lt4FFYk2n__M^r1-^q{LG6yD3y%4%G@c7vN;?oHQN%U(+*;-n=-L{>FNoAI$R8tJHt-wGaqsNlH)a!X~&uw={)%j&fblntjFcOehj%kEe$%2{+jIg`9oX?J61g+p&BNaBEZA1KIBey$Q)FKl)_7&eDwW|RANN9Zj&2U#nMLQRlXw2PV_oS0;*<J|J>+EvweD0%wZ(Ln)#qGMw%mI}`CKG5WajA*^;^Qv--+8E=OTwCkfCvbjdMURqW9v3S_P3oUz=<dO&=&b5~Rza0FHqSPgB8_J=N+gbRtA9dNGo+2$sC#Q0WR^wpXjrSQS0j5gTp@lXs8`A>-(fh$fILu$M`Nee4DD-o0ir^6*Wa-UBT|Tn(k8MtwpOXL=4GFY99y#8sTZQdu_U268H6*)u3jwcwJGC*1FC3vXkakc`fTUp@R`(yl303qKoCUpFE1gHCT0RAD(OdQE4<KJswJxWmo5L;--dHI>X=-NW>hzii-9<beff7I3iA^6v?7bVPOzX6xl>(V<#0?*08ms+lR-=yl(NMZdR3OXs31MUJ;4^%6k%c`bWD&ei3tt+UpNqmM>5gswu=@)Hd@@+pb%9g3D&t>;To|6@P)xx=Co*Zcqz#jhJKSmm*(QoTy+1U-kLNPzZNyqyU79FNhPg%U$UQF&zncfTQ<LrJwq0u(qFi({n)Oxhtx$YW+?HSr2o;kKb2nTp3sTK!1xGtbYM)7UYJKoRwz<knhixRj*BMbu*LTlG}Gz`!Wcv%nGneYb*wXU0z_1|nG6Pmal(dy1ownv5>rG2$$`Ij4EkDhZdSkaH7gRU_lrq%?oJOTnHXwo(mmI&U80b^lW|br){h-n0^OJ4!gsCi<K(`%YZqJC@5}FW-ePgw-ms&4^RpleL!hX?<|xkY<D3@1TpWJv=A^fcPFrsD=w8BJ{pFv%eXYVq+m)5M<+jSOrL0uAnJp3k007VelRy9*9Fj={@^CyD$)Z4wv>%F2phW-#xiKUzp;Wi}3J4H)meXqDNY#q11q?$pSZ=FN0wKhD>)+u!YB>(IV|6J0oCk*?wBX0uT^d?GNsMNU-4$`njj*T8b@A3azh?MHyDfm1Pukv(eqZmunaMtrl0||54Sh}HN%+x4_-<V~eO*xm$&19HZY1I$--f4=5oYU#-aDJtXRw?P(45^1M(y3b?M2-e8UV-$J^4FVTuZnTITyI<!64@N79X1h<m+y3q=`Xf2$HH&fpRZ$@OwvPYXq0YJzoz4_cAJ;^D!o*1ZdKtqC|#O=R&^=Y!zNS?edUBDKtY01Wj*dZ1IfQc|Y@Qn%#+s)@%Qs2sDqhddwokc-$Fw<m-jT%DAYHo6)vmho`k?RNo9;AiH*W7_JmqcY1lsf2`4l?uw7G9Q%1M0@B2m?TC!2_ONI2ux;Olub6d@4t!b^7|cKkgL~Sz`AD;Ss2Ac=5CR5U_oD${;FDsxroo|mUZNrhRi#dDR?hP4%M2gVtxl2z(VzdErU=e7b5r``0o6A$bV+AF`h@y-<edKtHAQqr49kS%<2vt@%A%SXmM<n+56C#ir`>XrNm^L&^URO>1AAvl1TUxGd8+Qvf8|a!ScL6y&OgOo3%BY)aUmn77fFgN7^k~SS||WQlP~(gR8{Dg8MqL*v0P$3;#=jA=Qu_kHQs_3cbHJ|FfUXLw5C8%M~DJ6vx;wnbZo-tK}t$0db4(W_P*yHn>f8uWOB{!p^&$Erwp5b<}+^WasR`=-_hjj^=;@F|Mq(68P}%l;l15<86UJWY+lDI>PSAu84L`m3(geAQ^uo~8^p``qNr9MO|D{vGgaidO*Obljrl)svVgB<n$f{wg17Fg!#Of@3n4Tv;M0~cu{bcbynkR&1?m@3WF%F1zumpf3{=V+(>MTB&d|;;a+*Hc-xlJsO8;G~!TxB#YrK7Jy<!<2^hrEi4YYq@`b>qC+?}hiTf`%}m4bSuIZFs*h{IFyz9a~WFy`V7NQfi%xR6&N8s;Zqy}{zewwu)4D8Cy{N^rZ>=urn?0y2Pu8)h#oHY!DjtLlp^*BmrM&xg$(Fkk*3Q(j}HwpML%!HdJ4M8TAe|BoK@+vxmr#t{yBVdp%xE)3w_LuGy*qoi_akcbtlsfcpPQlmFm3}*6lpso5!CBnq>;{I{=Kw{_}V8468kEH{8aVY2CnF1YKmZWcvPf_l)lV(*wxGLuT0~G%ZCVTY&$GdAB0h<+gpa1~Hta3#<HW@C;`I~7O#DW8)UdhQpHl$c#Cj$V6ZQ||T3yJ!2gF)^#e6HRz(`{;+?+jv|<3WO^mw^>(V83BT0{_HyB1lWL2ObqLhNXUf1MfM?%40+Mm?>YqeWa1c(Ecnt<dfae=G7dR6;4<jM?S{x&C~*mG8Uwsa=GdT=FWOyD9x9pe&qqg;_;n&QS@+s<hPU?+lsd%8Zr<Q0sl#@1H&!;JFsx8-M7^aP-VDS4QsGP`Ap*4YBDI5<=P;C=@gajaLCV!sJ!#L1r&(dB8N99Zk!R$kV-8#rUZ&g2c)v?1z0R#Nbo`$m6*4tpmUzXOYk6H)?`X0ezu3)^-%YmU00_hyP<W%Iw$~HMMkpE*RjhYo}9viiRhD@n)ut<0nr>5<ic3ybAN!05)D2#Lj6@kvRG?Zd+*jF$nnAXJF)>@KBg7BM;9lUM`>j!*be~PeUCM=YpVdJ2@aWWys9W^nO7PZFVGIL^u5-4wBKXcDe~+1@)#IY(yVv%dG`5~divQB#B@*=&m{X-`a|+WjHLV7A)55cV4vt`)eTe3Z4)Mq+D+H0B7-}=cSnrIFCOF=EBqlQnG&zAq+2B6XJ|%@d8Ta42mnUEd}ikEN-*@k3EeV?=%fJX#u*^-4`fNM<$6i}xjj&nAY|qiWF>WWrueHILcdg70WyA~;tTBA@de<pXOe|-p$2y=(NjS)kc_qb>hurHyT9`1PIy`vLk@q)@|`5hA!5Xpz{jX#2gngV!*qUH2wXwuPlN@k=mR;e3K5l-#6t|B==nmAmw9%s5}@LeLmmPD6bO(gDsB31n%YW;zXU;&NW>kq{avgrZ(oh9b(+E?rgB)IwIVFooQH0q#ejXGd|Sis&9f3Av<AiZG^lxxo3bgjtn^94>@7nn<c7YUz6&iu{dDLYJ(L4ZDmGdBG%VGe$Gm)GpR1C70cqk)qp``9VsOAASx+zDfoll!a4wjtg@XzoIz{JanHayRLi(8iU#WI6=El6LsaiUs83PEZp5Lp=7a*f$g5e-)L_395@2M;bV&LqDa>pj`cIs?W+GXQp<Bc!h9Ug{JLvu<wL1{aa@AqEzHo{7aDBv8lAz(L|P$9?GF-L~wlJjhzRyZ2o^t^SI?u9S61=y;?#x;=J0d0BrZwE8ZQE%R$k({HMRw~Vs9tbCjyNH7{xfX4Q7zyVo`!1Qji8g^HJIrE{0Q2!^(y7(z-HX!I=*8S%4Q;q^2qjHNVC_28A}(oD=l40Yoh$p%!ayW6MRtvOk(x~nF?Mp<GNXP5H=HjByJYZJ+eA%b4c6rlvvUY;d%xU{Z^o-AP<IQ_;a{O;wZ;R0O`2RB4k36$WLborxZX24V19Z}q_*?-R+Z$PXCw~D1p4A!wlD&eOH;r>*)HT?7=ZJFz~J6dYa&Yl*uMmU-ba@!W1+v9^Lgi+TFKeno=y>3nBSO4{Hf*$0tueq(cF1pH`|C*d)uLpZ`PnfU470PAP~zp7WWw!HAIR>A`8<wTBdk*_WvlakB>WMDSS2R<K*$*E)&_5<4x^D;@b<X`)%;S_SpXK4{h7(-p+4VFz}MQ9^Z^vI-mvPVC#P;mLBTU2b*2$Bj$qlQe3QB3xx<=1XNzFdd=<g>^jlxuCZRXX>7hk2$J$Q5U_=bkUW=^3*%nwngEzcLE+w0R0}?|BJ2iRei8ZRlVmtl3_e8Q$aA*N+n6P_P$87`Mp7%xI&x&!veNimMj5#Xv3o1RgCqvC;%Pp>TnTAU_**30E~3LGQu*(eIn{gKshOG5%|Q^sx?bGaiX*>0TNdrP?mU#7fXdm2lxsFv2QA(IDz=g|d6PvE2R)&qeZ<+107h03Poeugg{ck~a{@#tTq7QCXQdoK3<hVa`Iz_nfT8)rc;7JJ98d{*n#LARjjCJsS;K9R6GbWc_LZ%ial?iEk8QlXBpod&=s^|i$H2M#`Vk#AI87tjfs^4#=3@VfAWa3NSo)V1B@13}m`QLBp*wdP?HACtc*ZgC(1j(TM$(09uQp>fH;S8Ag;!MW%25pED3zKVH=J^7A7T49`J<5hC9%4YGgi&O_BRPPYKswhm)Qd$MhWZMDuXCM4-&xSe0}yvlve*lF9>ursZ7meMJ_$&KOwLhjj9HYhrxF?aw846iO-}+MFa}YvJpn9k-%Ra3n%cP7W#(FU~_?2^YG&kIxI%KYxi5Mybm#zro-BBM+D~$U4}8>)LC(Qi(Rwv|G9efLLU}k=$p41#}XnY0(*l@$s(M}H1IO0BOO$_KJ@VyP<+hNZRCRI1Y*#He$MqthX&Lcw_v(nTgwnyep?sz!Vl4~qzb|yvNx;-`XXOKlSs4;YHC(Fg&A2z=$=H{vK$V=m@~iO<WD+v(Aazq3O|T<ol0djf=DX!vJLT)23aB<M8&^pw{Voo**Oi~Xt8s|vxp*6&9UOBX(Ghy8VQ4D49V`?h%!_2CXko{VyODAdH7~=?(Ar^ITJ^5G>!6djp3uV@+kkI`8b9Tc<$v)^>}<oxO8<B)q(BdqccM+&_D@Goyc&2aDxijo;X`U!fm*oP}5ijM!X95Fc_1{C+8aI7c-TcJM}nQcN>zqAYIeAlj)kTbQ8>8m^}<rJU@QbGntKEjR2}S)eP&aZgGmrqI_aC&dV+Y^!P~eqCpHBPY+g*;X3t@QT8JMNqV_F4FETxz64H2L0^-($`P)xP&q>Nq6p}Mqa`8IZpbw}6)#mXjoj)#O3A6M70|%F8fuY9LE+cT(&um#>YdjQ%p(WP;E^?m`BX0-bi=$xuRzApXD1RitAytVLhy2bq+~;JW=)I_%mU~n8EHgRjQQ~7g!=KOj$T|CWQRA}9Xj*fM~-#+!&|X-##cM+W=0{j{0f=MNdhx7Z!fzyVo<tuDv<oxQ_^6tFj#%_oH%ECp)8k!+`?Fn)4pWqlZHw|wdZ7J?#Rp0`*kor#?%X3<fw*6lI2p~<1B@rD1HPR=gNPChHC{@3G+^frC<_tSgvM0V%lKxZ|yL$jtRRq<^T*8jKSswLhHXh2&r<pgq`3u(OX_Uh>HR`qE_k>v^lk{u_N(9*8CivNNJ~HPCmkju1mjA<%(Ejk6G5YkvSiRGT^Rof^Tjp^#L>K1h_KMU%r$CG1$69rEp&8KuidJ_fF;t#LmcX2{+hdNI}c5IWo!uk?(`S#?Y7`8Y#1FT8$fhma9UH&Ox`7bEk-dCuQ$Fw2B<vlW4^cwh7Mn`$;z#KrYw<G(~<)cRf{uS&-6+{1TG!6##^bauwT5GHpg&Wnr^W<PSfpBn-S7LJM$WRf0NO({1s?X!D;m>+Ga!_-QnrA0C}*`CP0fdvhU`%O#``oo2LYROeW3oJwEV@SGSFpLv-<W;9b#qUIooV<4TVYgNg=^q6-=+_Nh|({w4~0!QlvXmj|+6Dyd5z<{YmomZvQ#k*CmiPSVRyt|-TQ4C7()#Q9*--ALW{L>I+WrGmtOiF#|0@O^KUT;Jsz8p4nbuturg?kP_2zY_{B$<6tJT-Hc$Qe)jnqQ)-8{FU`qp02k<GKmEL%DE_3y4BZyvgE+js2LZxp|T?^|aQh@E(hbrkFE-L@Vh)#6hd)M%%q}A1>s69QrAu9Ym#pSXQwsoY4g}X2fqoad-zUAvI^aXFFeIW)U!s)#?`7S=~+Tk~FVWg@{G9aC*0Na>It|vb|Y$O>K07qG%*bq2-#Wn5_z2B`}4g;Q1Ydbw-h|B>keRZ0GzD1fVn`zJTWWzJ;g(X+am%s@X|)XJ=86&0RJKP79J6kaP({r6N!x`7$@M8rS`L@AS6;aZ^7ym1B*h^mdRgrtqZ>AA~;Xu(t^9>6i+ynR`bSI_<_#yF@^d{{sTGAf$CFnG-8)bP;Q=m$^4<tp1;_&(Au9?u5HpNgOIO_x~%!2bYHxXGp*MXsZhW(ruAMn5(sJB`D#maCY2<BvA^is6HI{d|v0x((<LXyq5+>W0g~&8s)rOGE1c0#ynIu{gZ7H?+m*j5n1#BXdJYsr8{Gmfh(LI{jVG;izM48A|>O8!?`jACapHp(tA50=~*+{;<4dmlghSVK4N3Yjlapzvdjd<@N2?pZ?92DJ`ekRANFNf-XP;h;DzZ%2da5*#>>mZ9YyLvNftZ=V``R$Uk9<LGdQf9563Vdd;_LS0XmXq?0WLrs6^Q2-rYo0IaItL-ZUD6Ae`ZTh9*R%GgRDEh31;$z`w&0RUT^~hOAScdWKDJf4_i`n+aO}Xe_i5RQ~GnHgiiiE|xyqujmyi+VBB-hnqZ6J{ZZBzW%!Synnb40_jEvTmbMgLRUi=U&KyK;&?<#7UL>_UHadJi_j(j$bl+OnB^V{)`eyd+_U*F6n0c$Ss9PWqiH|snnCjqh%?%VOus$Sr<OC{<mse#Ny5DuvZ&{gSPm5I42vK-p=l<KCz2usYYhb9Y2T-U;o@p77a(70y$i~Xpu8HxGeI+{H~NG|mn@1(xXK|NL7J<G<eQnC;!rj$?~d92#uPzJ8ecbJaChbL%(xCGoTO5wuC{|ufXb+2$z2%z(NY5gpx<5H4QB6m{8}Kg>YgIzmNc3JH?UUEIku;A0l@02K;D?fGHyepvTJ=w8EbiYJ!rBBSpZ<7^`pMk?qpg49C&6Bp@~>sGK(=y3s3iU?(7Tbod!TDCJdXUTw|hsnT56R#l&q+;q^Iv6LAjSr?9thb)*ptM<cgRHa`BhmN5h{d!XJ_OszN!?O@}}iS@J8*@pO5JlGbcj$lm@G_dULMceU+p`=*R1wc*C*NcJT=)8uDIWwe(LD#%$0|=a*{(D1&8ng?M@c~LydhM1!urU-i<{)KQd%8yl8BTGJC^1lGNioy4qPw<aE%;_W>1cjNUGh}gLTLH+AMmdCz$Nx(@WjOsGpQ$^i|t2h<GS|9QPkosnoXFAOSc6nZ)#!G`p>79rLY=+Q+~~xtT<TTLJFza(+OlKrzcpGi>pcExG1_BfF?N{>2~;@hVu#<^|K_ui|(Z-o>gS!d96lY75cDP8NhAzf->Z;I?S<sHYk#HzK@rjz3RNkNCvM`u@om!)D~=Z*vcCjhF~H`3r!UKvSN3R(f9k$gPs5h09gNi*P|1GM9HtoR-yuceV_#<@jR;6x%p)N$=4;$SOl0c3#iNlc)|+xuA@UHhUQ9ZVXwSBK97RBn*|4j=g`_qB@?IbRWw`xM!<K9N}y#QJP-*+xc>8$jHPluQ5r8~wP*G_Qp>~fMDvpK_qQsh#1lYC@)wX(fj3|*-O(cqH46Q~4k$hSi3(<|Rjb#7_D>ka(SN$DQ!an{BSt%P5@VzcR<v;Ub6XdaA$Dr3*NVZLAcb2t%+PB@>z9@i6zd{m343J``dUS7T0Dmf+}nlFQGP?{F=*}-L6%R)*pxQ8#0Gr_kE<5ypCXW<fyTkYL6Z|!A(sTTfk8DFBuYaWmb#{oKAlOzF-KQz6#MCS5V|F3gaz#bACf+}f843Ww)e^BQV&WXx0OivxNLyl@r1Nf^U}u(ZWTAUacLAMcyD{GfsaAQa6USgaGr|GJT7$M;XJ1DGu#Hn>)t<D8s}k3Ly4@v=gCnM8iX(+Y{>@^U}8iS6`<>%f2v^T_dKUS%ON8nh%|VY<Js=H8?GZ;;t=N()LNd?VYoHrf4*oG#Q236P6yt`Q?R@|er+aoT1A;9x~sHR%@Wik3bTMC2&tpo<55O*2A<u2zm1`o>62m#9erHA;cG;F;ThX1e21j2l<m4l%y}Un8#UVrco^dep_V94*rMr1udD80yMa<H3N;zkm0ztu9KDC*#+C+71t9Utx*j2hjV%5F_#az-U&7<HYLIBYD(N38zlVsykjmvK87XnJSp+9t%E<^VeP2;-c(8xJVgq1IpP00-TN6HRu(ep4k+{<1ZM|mSLb19v=NL;FS{`8@QAr5$^_MoqZ%>JnS|zKnWSOlo4vO1GsDuTVSVTPkJQTOeS^DzaL68tX<;V!qP(u9E=e#*$F5DDMTl-B$;%Ir;;{Sxmqj4=n^YrmYK?$aPVsctcf4gn}n36<^gK{EWXUcIDgQjMOt;Ez^x=g^{0TY1$n52boeKR~?RUre`LJp5MXGQUrHlSAr@NN)r7RLJE@e)ls53fZY`*N==Sp<UaEM3M~7<T=6lB&dP&@$&<cA1O+uw)ulG|mDVrTB5joG`{-)7nRxCDtDFSEJ-*46&<zl=Pz1XXop$K&R`wnJ{PiF|dGM`yrarfeo}w!*2dmL$HrFOp&o1>1|2PBWikr{o+?tD@osq=6Nf({$8d&s#pwcD>LeQ=t?65Np;P*SwPrl4Ic-DM@ZhwAdUCV6yTCMiWQ;(sWFak>N)nnm!Q*$<j1eK8T2_=p#8J4YC%XbXc8>SSXDuH%n33^XiDw5u4+nrnFzcK(FS|RFs)Z}LS^gw#{p^iQZ3R${5(O7bJt-W_16>jT(D|mKKa-P-k;})Y$Rq3M<|HMQeZ>jp>Blkj`eue1&hU^Nv^X0lGK-^y@D3if0OQh2?nTNoyTQV7)jJKxtqyV-vrr|#?u9ZLadK?P+4OwK@A&{3{I*+qWPIbmvUqFjLsolPzfc#VSmcFF6odl*`^}SU-oi|+sd^(4<QyrdQ)ZUUxxFbGQ*`wi7i+gbAH+_$Sb$NI?vL9`miZF1u<aDZ=^?OI{i&WwZ5>W!K6#Dw~I2dh7nbBkV7PQ^S4N?PD!qd5@?5hSC!*AxYd*DrD!?W1m=`N^-6$}gyhqiLNY0}R86evv(XHCpn>R3@N+_1tt^lr=bcs9aZ@HMtDx!LX(BinC<6cdB_|+<a;9l>lufNZz@Koz#ZT&WLUz5xD$+BVmKkMXu)$K~xKTVQR1sad!|Cj?FH}m0?XGvi#t>U58;W-ELHHiK&@h4@^*pbj$$pgXA+LV>69klMdPz1t?DP_c&Orl+OGmBgzY2^YMead<_>Kl{orBIik7}fxri5~IqKF^CnLdJhAQDR*vPYm185-mHcSA*rjKI5LOqJjfri1|qt|&no^!R5C0`i6R8H|Y7BW=x+7|J*20)mkbdGA4WF&_K#gHjG3JF^Cc)5@!L0*Y$ukAO^lA_J(jMPr$oHO^zC$16a8?qoknyHU=c3YVP-ss%L}8FYC>2fDv$PO)}OHRRuWSNWZ-ZJC!1ERe&MLonrd&ooDPN%6=q^R>t<^u$9^$jq-Cmc!v7LGx?j@Os{9hxiWY&*Ch+K26}P#HbT(ZLL!r^mr_jFH@Be*3tk!A0zV*FiCQ5-wsO8Y2l&*=WZQU$kU3FTFFN10c48JAtCID|C2ppG?#}fOx+8m(U5=~auy>fq$diITrbCZZ$aJA36tFuW6eN#>?_KQoKJZYvLgTtJ)(lu<)leqsHZ=J1SVlRQ9@Lqk?p6mF?0LA)W{w~uWjTU(bO0uJ7v3CDy)euFaugm%u_oyR$Ps2!=wpZi0QWu^I_)?tRI3L&^oXq(IZt!ZRSuz;UGM<p+=|8mALv0X?<X)P=D2$<ZZi#aXIexkBe17K^!4zXd{!)*qKh)yzW0vpJ^p7pjS@vcD!wi_E~9m%zE{lmr)L|e_$^S-)q_wLp$QczUTb6e>+1$M8Y@>0T7eanZ3t#T%>OPP@_voWI!@9!h=Hg^myi>u$%N*_Vix^ERJ4K9U%iVWRk2^sj^R7_x{VNeXjE!fnx|)7Jc#X-*}2!0aq9LcK7=AR{PLO|E;%>GxM6z%MluH<!9D+5cs{?o&#IMlj!1}jux7Ph1LT;!g~xYH&kPCVZfifGM1dET=-2B)iB55&us=TaH+*C^Fw5rZ!K;*6Ee|3fG;@w@Ug7z?-w9qs~nkWhi$$x43R}2O)pboX4DvMFXw&45`Sy|r+$4c^}F&&r^uCKOCr7J=;RZP!OFj7pjXV13>Q0JcvDTAh@FLk;E99M&R?@c>yeuVgk=+eQJV!>U^2zkSi0buL{O4vYrlF%#}d1MW&gRaiaWQsNJzYYRrVw;L_kl32T7LUBUat<7pB+*+=e0kl$f}t9dwIWs<}5;X_*>w$s;=WPBhse?mUt+cFA-}HHGwH))QMpp~>6y!qgzMOdoTQxw6$b=fT^^nF*Su{w5Vrg_ddwoL$Vj)t(qcZO7(&|IWCpTWm7a4)F0AKYrDg*cCy&sV#JiQU+OvwGbfY3;2~Ao`G3n=5-V7F!reT9vD$&mr|7}@b`pmtEv4)SXt=BkaKP7RriU}kJOzJoi7TpGkQ)tLt_Z(CU?C=Rpax08C^|+J?T*ClN@<L9+eR`$ip^X=Sdb#<>wS5vWTo57@yT!?;@^#5g$g*ohM_=nuPPuUB2}VQen)Z#m4~eDrpGgQ`cd%%8K8@%{|_BgGg-JkLt70Cr*F&c}#?T8Ah0Qc(p+lMhm6T)DyNV++=vPthWE2)&?XP6@8<=&M`?qNMwRj+%=(1Z_vxc5p~RNnmPNE7Y!c8)St;;{Tv{gn9cg^nV_s3SKE>WdMLYl7-`g&9(DafcG)g(0PYgt4v|<V`|a{%*bs~sQaeZl_aO0*CssamnX-EO#HRdE<J(v{A9wO)I2IaYb>M)g{)6b=z2KoDI%;`5xI#q^gi6>@mOeho@|L`vzQ5)P>{(lCTiCgM(2bd(HU0z&yr8x)Y6rO}C{C9{bGpZL-Th3R+pLR_qdTZ~jEDR9ksXJTH3BKpce>PdCnGUvpmAx>6hasy3k_Y}ZH(2e3Mlgy1hSkbgWWenM<YCGjY5(&?o)eGA+jK7#?zvycRQ1VF92h(#pXf|=)#JledqX_vZwX1b8WzZ%LRvnGuG}Q19m@4_J<@b3!8(~bq(IyW}zEeMcORH)Tln3dIYc|ZJ2bEjCo%7bw5~PC99-2ob#BRGe?jYH3nCsvN}5Y_<*eS5uoZFhleFr^%|rozvFN`Hk^_;!|LeWm2sd5zg*qs4%~0Nz$ENo2#Q)31u^DqY$X*IFY!vLf#DY%s=B+;-%4~)|Lgq4h8W-vNi)O(uuK;$InrJ9V8@m$@)E3RabaS}C;%60P9#np`U{)X2O5>rFYQr7(H+2!8bXZ~)@-#3u$l;5!KCWS`>G#7%DqNKXn?J4_xy@2o_;eveFqQ3C`b(t>dqrF=%mFYkk}Rf(#~MOCyg8R4KLu?y(vn58o1(^UVwCWS@wGYKNYx8d2~^o^0WE_x%P_>FXmlVM~;eMWUK~+XpMR){S=@>i<;MAQjByoohfN%L2AKp1<zD-X~7rsE8t{tEl8F+=1k3}Qlt<V0jW%b6ZA|L2s&7_7<KUzeWSDNuDw0_jdAj9<V;(lvV(_y7A77O67ge&!k=Q5tOY4dYos7wh<i9}thln}PmJi*xBjAgMfYd~;#8KzsybH(2+s~rJU=uorsLq>`;_Wu;y^SHP(w|>OUS1J%J4V1owY<8<QmMh`BPk)M#3-V)LC*P9O6}>P$GsTb$=SQW8gq|vw=w{r`elWWVV=m6K)tFI{>u(Vdi0=0J4L8XXY1aE1UsZ@1t`~4m?9w+EC~6gXJN)j1YErwOD!Q>8{SLXA7MN=i}))Et7cLjdp3=&oslqe0H+(_Z*+rELAWU<k^E@5(mJvNeX-=-gaYk%cp`L8YxrIn8ZyyUTP{r013o=a>EkmLT+L<UofqI-xMt+_W~`ZVpwm%RqRX9xbnb9gb|XB1OcisozR1-QE?)#_&*MG?S*OS6M}N~Xo$RT3Fy4#-m?(~z$o}w#!4M6&U%bGm%xTlAxONU)n4}TBaNSTW1{*m2%`*;7Z_9<Z|UY<BY{M;U~oQ`V$}2cxem2pG!*?nL?w>U2vrd&Fhikq)a?JDrIM>o)HnvUk6M!VA?1HV@vV;<pU2NC#taJqZ^0Hpl&w{klRd;j3daYld4Q%&Q-5@cbj)nTK6qS8O+`()`AJ?V3aK#~LW3D^IOTF8#O>Za7`p)oW3kzo2|+F=n=vP20F5h|+d4C>!e`$>NK`i0-<8XSboS{#lYHnChkgs^LVSB#O|*%@wM<;~{u#+%$wrA0w}>(vRYqg{2=vb-8~TnU<8{-a0+pugT0Y`@hYeOF;_nSX5|v?@1-dNm0qi)Ki26ObISZ4UqapihbfGWY`Zbf}!{yMuRE>Nn*ZgQ6nW-OZjc{JTC!C+z3C}ku{`b3=mc-aoOar1iElObl7Y~2t2#ntUZQ<8_VB5n@d&@%aOrfI5QMd(ST!>s<uVimvTAK0EPvZS5?l>-hi#a8r$|lp~Yh<cz)lmWDIeTz}2^p%P>U*ddwk+NbH8Bdy;o>A$k)Tk7;k9<4;mv5gDw>CWPe#&4p7NcSmc25aI>pq|xYLnc%XDb<rBvA;(us#VvkaWYEy0(or0&iLFEa~0m`Px1tG7Z_%n;q1>UEm82q2-Yu$Wa5RQYS(wFm^|9|NUirj}l*dkj|1wrRag&*%WOlW_eb!90*$<pZ(CUw5?;r{6>i(jbh&79zxIehREBge^oq_od9^U=On?XNx`+=_!p;lL^s~MPkKD=DdtO`pu@VJ}QdSCy!hUpy0YIYW)J*oNS0-&qDdgtjsit`bk3Y=yieuZsFD+I+e(vwxGunkMxN+9j$$s=eTkXBWdHwK4)KSN`1(DQnQO*h?<nYBNKT-k4r|QFfs83(Yf&lbnVbU!nfE9f<dLf?FfKI_cKmvoK20=0zY6Bm%qgNxn0WD>2-k6=vf>eiMKW<9Jw8%3-je6c2I4c5v`Mo=Ij5hYJII8FkdDklYzdRt2d_fe}l&J21Q4Tq*|`zw{cLw2?B$SrIoPGr7Y+`@9;V3ise%b#U6{h?>?y2HmXCA;k=Q&Q9hqzIy{3BqM_aBMM9>B0VKU(0wl~HYAd?d3Im0d#}~Tx@3Rt0Qc0TrK{DUAl^^?sD4ZN}CnR*SArM~7<7PEN31{>dXt*My1KD;5l-VCMdTL(ZcxZIAqH0#*QE(ZtP&u7WKe}v`>;oNsk?dYMak|{)?x5c=7+5Nr)q;ftYdCPkRpwJkiG+OWk0DgL^za_@b5x+VW3S^)g~<l9XF|u=(2KbB(la=NQQJA1DBc&~oBep|GhhWT5Ss5w*KoqRG@7pb%zg2uKKn%9_}A#`5cwSUJaA8GTuaThyk>oEgfO>A^o@zw!7f+0(15=6EGt^P7dtLkdA{I*u+Z-PyqqNBJ@5SZF&nlZk1azzeM5)23(kPu|A8WT%izTRw?b8!!N55t_7mR{sH!!uCdnm+QOh{>1#>Iv|IVs7d=-rn4)TXHGbQJrO06kGaY2Pq^Y6<>YJQ2M_zIU1wCK0ArBXL-%@L4Dk<Ja;mbQ2=OJ9tUqXVl`6{}|x%p$y~2ORa`V~JhLd0a<J9*jbOghag6x-=T$EzFCRb&7-DUh_Q168kljcc2zvKPT1mN;mULmRXk4{m{f}X1M%}`c*x_?CB#a2Z9D6*ZBGxEVq6D-LX;=P{=S%EF?7f-!UKP%^KYv3(zF`<{go&6!XE$YDR+PvyY5X*DJd>v|FYg9mruzrQ3WuK@s6au;>$(0~0yYy-ig|;$F}nTs8qGP;V`Z7R8qBan2B-{m_!D`2e|bas`)Y-$FPe0qMYD$-z0LBIXfadt{cJEqjB+F$Ss`o&{NS!1D3^V|!Y=s073tMTuRZlMa-*QOHompoA06r(iH#*}|jG-%*cYJ#}SW#By4tPM@Z!bpYiqFAn~t2URX}Tyw|E!x2jkH@$|_+;A9eer9jo`IpH{G$P0tdg{O2oYs(&9r24rmyoSUWJ<~(HxqH<%8e7O#NknC&4K`W>I*eZIeC9jWZpxXh<lbN&1J_4bt9v34y<VHvtTpZ8`ta?BBxP7YgYVxF95;UzxR*c*r~>!+{>H!9R9y5=Omwti`k)i3q2l3&q?iV`Jx(H;5s|OKRf^XWbFzZ*BFsC7$<<9hoCPzVoE7(Iri4b>Om?dR$#UPlix_)y2#I7Vx?}yG>Rd6!9D$dG$|u8_4WRvLnU7wqwLE=_nnsRU1i)xbGGQ)d>nb*voEXu)K62(gyh?4%oFviDZ8FM$mp{>N~=Y?fMc_Zy+*@$0jefXxPX}=|L8p}N4)N{{-1nhp>}ZE{-N`~X4Y|QvjAw9zcH)kIG(QGqs2x{2Hh4XNlYAXIZNHCYC^GL8rtn#VBB6#&~bL|#9cV*#xteylCS`geMXfknz?e!MYqsVJPliWa1_8BA=Zwi>uY=PwZQY|96jutG=jofH9Qb7?WcM^fcE@kaHzj=<hZ&TsG{hY;v%quaB}Ztz)NHr>G;PBB(V+(s-14*F;0(u1kNa5(*Q@E`ABTACs|_l2s-n9@-NBH8($K$VqlV{In3=ds%EhxCp5iaN#>-7&bO72erfzb1w<p0v5ggsaflWQN%v}toOw}KV7!7w8PgZXiPU=-5<Cb<dwnGf%Yw@{FCIgFVHL{4ZeypOTIua@bMnR!aIh#PTOOx;;ohcim?NW*n@+l!&HoJcB_1JMmT+87A>9%nrE*xE0_F3q&}pC1AJL$0E^Xqc)pAsrn4_v!u48ZU=#C-^h91w48L=&v4pw4%!~u%3=qMBDRnTduHHDU#>_aezX;1%F>kq(n_{Tga{eB(q_@St*)=^dphWdK2f)V5ns?vf?UaVQl-vs<A+&Ymu=g)P9QFC38Wdfr3vO`f-+n!Q{{!_jt=g>2i7QE2XrI8lub>!E#lKK&}ZzBTJpk`c^POL-ZjU(~Bq>Rme8nDj%ZXOZ%by#Msm(la(I8Eu*r`Irg@5;%Pl?CK8&iFr4ZFT1uzZ!9i?ArQk9X_3=hgO9obz*b0V)->Se+tgS$^ZsA+ef@V+abO8Ep^dywPOEQ-qkxi3HHfpAi(I4fuya`@SD3Ql0E;4eUvif&Zot#!drm@@xo<<fNN9Sjck_qDMJdmR^+crybPmk0|3#fm&2k!5>0e;w52>kwd@?S8bj2M6%|VxD$9ZMjGfk`b}C!aWzfw>L6fON?1BUxXj=>~Q*fGk#6QPgL(v3Yz1%qfa{+t7Z?*=5Zk;!~gTG$5m{C|lF`V0WFfd!U%gL|=CX``>wh=!}dw5aU@5$<K0MnVHHbJ>tyk#%`D%T+`-^m;U3mF$mRq21RR(q$B@;=(;ZNx`M;LG0}FwOW<pny*Gv4+@#y#wL?TiU#M^n|&ioQ48r-mZmRR0MdQSerKH3>exmb#hM`+TYR%{=zzgb9>(GB>8|Znb&T5Bk)PlT)-#1TAl%1Fp1HxrX@n9%$J%PSUT!IoI$Yq82L!$sa7!x$uRztAX=sZCog&WYt8gTz6sq%D@L|zBSv)letXMg1w&tzfu|?wVu4L4RK(iEJC3~o2MS`dMI7wp{oC!W6ZA++=${XJZP$aVf)c*?0E|0+V>$|Dq<8%2?Cl95bvjRu)PWhqLi*JG9{{}d<>R|MMuYA?+<JY%R+q=pwtkwUTR6NQaa6MvF%*b2r&Ci~sCI=*^UH8vjoPYSh)CzjUdwz#K_H9m1!Rpgcphrp=x?;(O*+*RA!T~P&KjlBMd&BdviHKiC?7mXy#J+IJ$jWbN9>DH!{2wqE*IXRRWNX*K043oQWg5>^9y?OX@$)X=S>JguV&h`ic)u7mjp%jgMTy>?8HjlTd(ktI9fp~IZ@jK)_B=U5k5B-)_W-U!RKm$kh$y7e03mtENyWJXcXta9GWMD%o;<`JYe&}1zWuV951dmt^nyx8AS5&eYlw<75W-WqKyy*_Qb`m*bD1Yy*_9ShkUlaRpop2tpeBUt+j8LcLLIWZ@sL)z7-KS_yn|Rnd-G!B90G6qp$JZ<1Bli-TKFCMIMKZjRfm#z#o~W?wNak-qj>U)!=iLv{zx8ig5Z(A%ENYGT1O2p=-%<AdrjqOVzd)&iKjm$1o{kyxZWhR)*zdq?TQGEq4TWi$W{pOme#kP=ZisqyyM|gB*!WBWS~<%4k4yD*19nJT8kFf*8GtAd;&){nCrV4lQ>25Ju9I_DtI+h|c8$hEZwPdlh%E<;B<oPG9@IBN4k|gAR7}*3le!(z-DZ!W3kzffJ#w3m%!7uOS3lub1Rf_|}`~CQtSCo4X$+Y1l8R)0HEm4_5yaQCys@Sv&FXrrg9hR>=42i)kF&d-;!np@Tzqqqu=A%qnRo)|7_JBV{OD+brbK8{mpN`9+(Rh9C9EW3t1|{YikoThT@2q~~3hjBFQ{C3acK5~DX5)4vs^qPe!k+6%83@X??_X^}cu6Xpomy5W`>Sq#iFp`|O0qid3xX|9xiYd3tC)H?<Q-w<Z3Fiwr|RiU^}E9)|$BN)7Y^M(-8K8_=>w6fIq&1R)*x}+u;tDFoPVcFXWpkYJ8G^Ovm$EMAO^c8M^d5cQ#_25kQgPo5)%Xvydb4N!&mRg6fNBqul5k`UnVMCEV!&+n2?f^8G4MpW}EEMVMHzwjo>BnjkmJJPkG$_{<30a{Jr@^2hT7*H!LEpkfvZoH5sg)XNk#ZEq$!H+fYToC^?;4;C!2XQ&g^2=^`yWn&u)-pYYU@lhI#WO8LcjYi^9ECabz2dJV|y`BvcM35BD1QN%ON`DOzw^gJ{TyN_7HRevp^>T7sJHX>!8Q8wBGTRxAAEqw(2IvnSif(1%eS#)xfi8cVJjx;jPAG6Vl+ftY6{U{_-lwweV$xRyWMfpa(UiAzEVa4dE<^cx4EC+=bpd^!?1-ZS-~pAGLK`bUN}ag>K$9DK`p5tVMX}O&FF4x_pN>dhHd1prQFB7+Jz@FaULEz#Oov7_mQ2Z|QCX+!e#lq-ikt?-1TrJEIE-)SFc?nO>ct3=Oab_=`LzqYZs+FeU)W1TH3_(|yTy&NtcAS)sSP)5$JfF!Q^t`UzrY^-s1~aELrw@B+qnm`PFo&>5xuKD{Q!Gq_Nme4SNz>5Lm&AQ4|Q_*Cen*Vb|#6T=rhPl{Jo2fSU#5dw2kkB%|jmO5>lxmB{6m=7ZjLus(L9y~q__#|FefTj*Yzm!|x3CW{uQeqY5ePuBs6RBTZlHCylc1jPXG5sw?rtGJE+G&SYqdiKNW)!ot$Akn!-O91h>6~)6anSo>N{eCO0+X60VqBdM)Q`#sU`aw2w4eXB;-lc0kh51CM#m$hEWE~g3-gB1;v{32g-hRzEHL1+R^)SAJqSK30j9j*EqUowPY=!56yC8uPI8830Db6o@?I=h^+s}>85oC8BI*&KMc|O-qCQ;J-MwDppxQ+Qv^>U3PplIiB8=F*5g>z~V6liKK3g$}wY-hFCFsz6LUtxVfr(f`>0w*Blhp`I6k(@~pt~JuY$Iw}>4`N3qOZ!k_@IK22=MC?tC01V^vKk_Qb)E8oATHTS%QNt>f$T#9R7CfT+Xdiy=+AP<>0xfI{nok=E%B|DmMNqA`&#HwwsMQ5S~(h4X;529hTJ@r!_V1afUWTBjQTS0{lIgCgUzOY0sM6N>M;eGy-l|AmND!da+(6&ed_kzTym&9s(FjFHL7b1=7Hg%ya*shpa_J1-G*)wr1dNb*ieknv8v@=BVTpBN<&}tTsUV)t@9I8r-PDd5B5{nTq*C$?G#ge#qE!dkT*YgNOI!a<3jWh(ZW7E?kBH_n8A>Qy}kyt#IiM0YQG*DC%$Sz*?{{k-nK2N7o~>1+rvg;2>z0ejT=15~k9<*m6<b6rDc6xMk;qkYnOdfpb;5meqGJwVXFV1E-txU-)^H7105f*B8l5=mvmNXa%yyy;4<5!w$Ppx{{D2LyRX_^f_=mrfWL;G5wxc?m-STd;;+)l!$VW)pL9jTP;p+iBujHg;MeIn35L4v-KE@A@aSYCG&!>gbpe|UOLV>734G~gB-u^_4bxa1i^zcNI2s(5y5TGR2$7OMsFog@Q%XCOLou7T9tMyrR|d1k8<9#fJ)nm-$yPI3)sgUHFateO_$R(%VL}Y1p#tH<qUHH_5<0Z1H^g80hjl&yL6Ytj=aeJ_O~^-&RF2H)-u0mp9c~mUZ$Xl7^k-M^9-Amb>4D;K}6$C$|{_|P}x6ThW7F`a-12LSkS&oN8-RI+E@t+gMe<-8gpW$9z3}t4C22rYz*ajqo|sQ2CQA-{uX?`K;kQZR1STn4Mc|7d<HneVg}_Lf1|>x@5z$28I0C>sz1@OM$XWw(!4-#M2~Pv%6E$jGSDOoa%_StV@?||^;Cdq;tu=lX)q7o;TJNj4h|J%Q3L<J1TO+g2PhLw?T?cQK*WM8g!DjjE7)5urRdyVUuNE=Y^H^h!dX;TlO#t<jO|I$13J=*JpR&lWVCKJfOfFdDR&k?Q172S1(PC$B~l|pgr=4wu}B_UV6K#}_T_{0&>u1}usX}LC(R{<Xqhl8X}O(aD-t40OS#7Djy=>ygyj;0E9<Cd_n{}mnPFoaC20JEg3A2#R5a&MVRt(wxBq#OhBw@)niulRRM}FnYyV=CSznJ}GgaPHDEbierU_TkZ+{Pl1a*5P7at$%jZg$skUd%-OgZZ`Wdj6+nU27jx+6E?AwUk8ZleGqS>K@}Hl*nx#pWAuZVbanGuMFKf`+d|AzMV1Al-DT6@t|op43E8ab<F;J)&Zm=vBBp2>a3JS+-Eu-BH#;j1UG=wJa2n7BIE{h&^__?z?q#_1q`-)|No`lgF;3+|P}3_%s0LxJ5-Vw8w9dCCz}6iMGPeBww*t3YpSv%ZMg;Ba{GovB3u{wY6bwr4FPcM2uM#BzXFO(1s?d7K7rZ;Ai=1AN0nd9CWXjseevmw3)#N_Wt6d@aX~0vd@tBvWg{rr(Pp8k4=Dh8;rWTRY4+ApprPaqhIm9V1u0Q?7f~t&ePyxUSb%ma5cXFE&&a*v!>$wMr9zb1+=rxgPj)>NP6d+hL(7h{gcwsp5l5u68RTOH)q;}fThjJU-=~=1AxlPoQ5-8lUE`zM=_nRr%9}b1X?WxR6hMxL+A>m6F6ltNDwDATD5ad6<Cs#K(<h9VIxC@fFR6YeA+~@B?S#^C?O1eycz*+p1@!PK)V3k!Gb(<P?NxkxZW6cXktCaDfyl2e#((6uw3OP58Mv&Fga+PV>2-a$a~h0C~Qi0K>!%yO!xhW;Oa66UfwdtGNJeff!$6kStwk%?W6#IitZNlIg^Ls(kAyK76IQ}99n7=VLaGNb6GxMbG}QVY{7h~1C&B=Zbo-?<&ZF#65sn0S|PBKcPX;gNCgVe_D~M2`0xlnOG6{_`>6SgA3?%GAXaJqUyC}+hEV4Y*nT4$F;A)(IFzHGuzsQW-N%Ir3R1xd{SFrBOcoazd}-&kYo;>Cq9H06pnvDfDAbU=YiZ`M97M9KJMpqb5(Q2M#?X3xEN36sGgoosu5xDV^65NxgDQe@Oz@2+^J0QAEag#Q@J?6i(V3|4YZ%6f-;en>NQbv`?+W!Y`+6e@FAh?>Z)_|LoqC~%3Z20D7ZR^wcNh-`@<8t54<&tP9t7`$ef~7o!Gwy(<3<6c+(>YX3so>-$k6763n7YViQF}w3<QIA|Jq9UDvyWmn$NazIqg&%fLT?vae#kSG?TWp40@OU$VcM{t_8{44?pZj1dmdsg)kGiV%FPXa(epE9?tuHxPeYV6Yr;sHc+=AOuz{2ae{f!V%nS(>liMw)nSlYt4Iy5vrt1B@zxE!V1;pdAdxJgNAP3n*;)@?$?)TH=}afB0VSjLyARM^^Ii;^)!L@;9YtEoyEO3EU1fcZHuMUEkX?jRG%vv-Xy`w1-zntH?nSqC7S6ANusv@6xwc92=I4P~sz7lB<tF%{z$O4fYy*5q2TK&-*QPEVQn<_?W_t|kvc&1AjJ<x9piLV1R@SeRe4$f$@H*XvDOFL}&J)H~lb5f2%<DyZ(OE=<FtOrLZz&-Eh1jo_EqESn>kJXUp4u+i_5X%yVaREOpVr7s5ZZ<IH^l7619f4m_6Jj939187c88^~v=Mau|AKy1Pvd(PwO0UVk@d)M(XI!gXeMIy7!qUpDpmOwmK?9*g+g3vG+5E{gphVfk%!$U5F$CSr4-ejTFz$IZfbc!6inv0j*f%+&8|v#L|I`Cgr!GL(Qx#$|0+K6BQ&stcB@<0wNdkP=ksAsfy0=J@%9eO;Uo_01a1nS=tIa4w%J@KB)iS;d^g<)ay6*;gHGac9GXT>m~0e|{)LYaF8~kpEEq0h+*6d@IMWb~Fgc0aDSHyG7XTx@Hkw$ZwO?UI|61ZtNvpVMAU~{xm{AoEWY=j?83k4Ox?K>U7_|7)$fF4K#g%&fY~NOy3RglTV_(opw1zeaF+R-vNxPPr(?pCj@^?s@8^oH4tmlhexqPupcxwHoMxg-l$B}0~X`#35p;2d^nl}s2<(7ZCQc1K2OOsMzLLg-cff#*r0(Xtdh2W`Sb!?2`gz6q!?3p<^SklX=5p2m-$$iPq@yc4@(<@V;h8ha<f;aO#=~Y0ey4~v&(<r}-KK=3}!0&y4q0+$#ols0l1$BKn^cPMZu(ym>1JAMTr!Q3?!*Vh>$nh&YQ)yO{UKteej9%APeF}VbCm2RSfx)k|b+)oS(5z4mRk*m~K``|l7H=D&Cmf?(26kAS3Uk<O`E9n`ID$gM&e27EO)|(#&cn#<cXqymMjt+mtXn}J#x~_(0Bwt{PkbNNRv4k8*}o<EWc|lWW*Fck<$0GE4xS<Fb>bF+CYLcO&Y6CAPJu~+*Y(816}*p_{6CDUH!%+FaN`y@GK!bfIt-^GzPSrgmo#Rw44;3RIVP%^>Trigx5q}udi-5Hbv)$8(-DX1cnrlgG(LixqG2$^xWC8SLIWPQwvwBIa={xh=o=nt7NRi%GI`s1vE^&wh850VZL9e@FLDWdZONLo-OS9??pa7Z7~?B0NX&OA4R0?mlG*-@b*UpU8U*Nf8j`ugRSL>r`L^n}^wwq^YiKFYjEtanTSl_Kx#Oo{869CvvHmkBVVWJj8l7;(R1L#zAA~ts9P-b1IH_t??Wg@)rHoMP7ep)u)c&@*n`_$q!tELIoqe50nVmcDc?WU9KnY0gqh?OJA4iRoN_@pbxB^;4ceo3hW7g!6mfneL7h?w|^f*>I#_D}^d>D2R^nuAf_bs{)rfHynfxH2hLa~MF!Gt2QGJR6UPsG**<to(+5SmbaZOQ>z_sWaL2Y`^`h5Yoz_=JF{5=o0z1Urc0I}f@n4FJxrYLChr?|>&K*nhw2D3O<0nI%6zlU#<gXNSN*2L1H)24#D20F}H(K328sde-#&Ui>@Ztu(cE!l=HE095dx!-Ug(XDf16<B&R@h=8z5l52Yy=4+OvL9^5omUo=zKL1>pZZ&DUPEe!srmJS)Ex~<`;S2MpTl*n`*8mVBG<l`r!_kYw_!I&L0aV_2EKV*V>-H}irbun@j&bax<O-5e$*ji%cZgd05hU1rVhe7<e6%?ny%AV*@bMdY^r@V0RqX%vaX1S3w;2_1Lc_qjpr)PtlxrW`_Y1APkNeB~UTy1qwp$oTw$Ou{rBUxi_=sBJGl_L^`fow+g~ITfS=>;FGf7KOJIqm^#93tBl_p^>LixVUR8^i0V?QTK&qT`3kG?DWYE6RYCxJ~j<8*7dL&EgsyuC53`y?kGLI}_@MB*e#8ebSg(<1mc=<sO2TvaM31BrgyqErf<?)fb`!Sr)|XZ#(o?#eLQgJC$r6<)Jjg&qLbG245g*5;zS;)F^u>pm8J9&AtwyQRF3$BQ*TlelsN>2bP@`+RQE$jYmIVF9x7evnb2u(rSHlgWB0)*KWCzgqgI;2P0vhnF8C>W5O{1DN+MsI!u%a9mKwuS>*8X25S3qe0KmSTu3+4NoCC*lu|n-)f_&9Vnk*E1eUC9HI7WHdM)YAcd0$(Rs+PzR6R#Jx>g!i5mwLU&{qHY(Vq6vfv4KcXSfCNEE+fMi@w{#NwP87gDaTo^@KF3K>qK9LuwdFMnJ^2Yop@@q&pnfMbp}bfvbonxFN^({$8o4j!>^TsDz~0-hA_Ko&l=UQUwSa$Zs+4T9B0lWP2~#;))ewZ)9M0Sjw<$?&h!+wUqL403eoXrugscr$I!#|X`T+}p4WHg%!Rii-0AC*qCWMe-u;%4$L}F{+9C*VR((IqH>h{7I6l(CvIk;<|bHa-Pnfe-J4IB<@+xB(e-~LVAAa<Wi+4ujN@mMeR_A*=mukmNY*-dvHn{UJV1FQm~6H%WXr~!?IW}GH;wFoh}+tadx54+OP>3!{wSZjDG0OXg&=OLjXK}10do<{KL+;n2qj(tI*ci`YBMx3E)JY0oge>^C|ufeyQyP084)|%IUB=`3od&OGm~tGPnlC(2lS1r<=(H7bAl23Il7}zYmaQyC2^`xZX&4)aoshw+dHz&ujW9wH<NR7RuP3;hJLTC|zO_2=}I0a+OczfQ2quiNP(V+kQkWK1djl;7mnyxc@H`zwuMJtgb0X9^DO^UHGx&p91y5KAW;5vMo^VyRoY1G+BgzVP-5k8tC8n=l2b;uJeV&^d=)nfk*5dXfc&*TVnR%>wzZ67Y8_z9Mz~o?&HZ7+F<`wqz~ykNX`I1yMFj83`IcNS&@+l(1d0Jusq&=4+{NuvkH$UjRV`6htkkbtw8O}fzn%206HT2SpqKVBL_;e&`T23OtUHS`S<xAwmhI_aH3T76<m&Np^-z#-zSPn(ee9!$xdDb9d|ZD_IN(%JMzwoI9%cXQE(=&&sL5{eUs2-9Xbaxgz;lIN&bO8Q5KZRg}^c#g-0lSfsX@+r8H}0Vcn+T=CGt5FzHUR!Gvr2j-^tw?`T69X&oN9gd^V8+GKdMY?b|?J*)7jw-BuXb&al(<~Jd!ekf1oghUQ%&ji;CvMUWdjc&MGiC%{NL64uhjE)wl#X$6b)fpsU`V{ekZX9_Gj{AQv7*wXf(RNe>wOXHy2}Xi{s6|-42?oAx5Gq`&>D`#(Gi-Ph1z2_+;^F{dnS1Q#@+(B9yBSKDD`>?=XCLb~aO4%qlCl>_Fz|r|Y;@^1AALd;UEDNd$35Q&srR4%_Ak+1gY}o!^`7b~t{DbUj2x%OBIm4pxJ>e|a)X*HaLg2p=n^f%7d_v@a))m8J{aZB1}v((eHBBwejUW*%$TeAvWHy1zjRO^$9WM?H|V>CuUmI9Y7K6e&vJ)|Q^zu*&f&EIN%1zKL0?r5$>2uL8DI~@chf-gbR`+<P1LVuGa4|#(tHXOtsSUl%?B2Z6rtrO#T#Vd<agY7cKL1;5FjamfY7?b{2|_F$KVBW+&aP8E4*|Vm^j@^Q#l=A+=j_RVuCx4;&;UV#uWZ`%zvVMJ{>lq;3vkq)Ua(d3u2h9fM*p>1kf@gtYUziiG5AwG9t0`V<j+*{U2g<iRS93M$(pZDWe_B=sr*)Xm;+H*l)py9>?4S3+@0#YYSMyGEk~d-;iD6raEy4YB>p27WwXkL|us=Eo5p+PDO$}2)HepEK#t>oS>-Q3$S!T{|Y+|ONjntnv|wNu90bdWsif+zed&27otf3_5bdLWnY2aioh78SpJ321Ss^vx7s5^m<{p3d&LD~krUknVq)y_FJh`%oFXW0?Hn*Uav?)QE0GgF$;8;>)Q&i@GLh@OGx@!6RTey)imX?g@weQkjG*ofqk2nqO{|uqi8hUdiwkrCtyk<GyI$Sc#fa=QD`uKGJC(Yz%a>@lxU7PWpzYgMF?lLO8O{lUCVT6SX<_-Rywep;@s~EgW~Pdt+mG^r&OQrJk1nA!<8zV^7Y9pwm!W5yA<+jI*VCRMdG((Wn9g0z?WJHq!)Q%{k$=TexX;i;1R5R$+zX$eb%IQgh_Wk=;OB@TQalfoQPfA8S{;d7mzYRj(dz}VY)2{#d29E_e^H-PT_-A>4Cy%{Z4aNe@3F=xgApmqD^(n)kubkB0kC|mGr-O?+CGWSCuwe*2f9s0V%*e7#!a+*tB)DXdMOWg6Qv{J4NRBjktSKL;mAaz2H~Jnauzw)^}M_uj=)7OJr2frSroSbST5p&<2Y@>p%N@5fvf&43-v6Yr^>SDV%s7h2cq)fL<(n4M=RL8R3o2IW1bb)N63-Zn(2Ovgh=g`FpiUvR>h&q_>$-C=<zP(+@!e|^a4h`W=C=Q9L6-g5g2|-&dh--qyPxxlr#;{l`9VQ^h(nXUCICSEZS)Y7SrMLzz*{Bxn+)0y7}gVd}<O*JD=K`wS-wp%V=E|Z=SF^Lh~{2=B*@;$<a0(QGmRQS+0?j=gnnJ*_7oAsyK}UUC6Qz$5^Hq3k0+MHQYr+fUok^^${uJmxaBz*$l(rA%MZW?`D|s)gnJZ(cC@$r~~&_!8xKunM@tNbNkJrEZm~Z<QgXN*aoU4J2oQ|ixRF#vq_%@AKe0Oq@erRiD?nn9V|9UsfTboAGIOjo);fU0Jy~~T744R^5$T2$jZFT2Ts@&1w~b%S5lEnK}JG0u%8OHz3zF0df>WLpx~G(l&n)LPwPaWiBlr_%%@h=F3W%5Df~ZB?Q6_K=TvC-OY#^s%@q^;#3%P{^F&AhQ*;`VxqA;(DS&)=KHM3m3W5>LgY<)|vN>y9?=skhTqhK?zjdDCYI6+|zDPlE>%^MV`3f#Z<tWlpr<FQ$rb1D9=m=J>b6{ED!)~+5^r}fkCV^^@?Gu<gRH6rJj|K}7IysZ6jnxDA;tb9(4;|?$8c8Q0<`_<=g+S=AXQpV{1C|xkSZ3)j=Qp^XRD5$SMzurH<1cmr+}3)P%mIxb$PSv+K{8!)skSTW1P2l5ipxldSgZn?l%woI5j$$UR+8|OMwHo!A9h>>?Z+7)Wm#TpV-b-KO)BIZyEIh_u!0`Q?u;?-h`uoZCwsJr+AqUPu;KZNj{vM=Sm(Ctqb5F$dFAP<A6a@_;+cqUlt4q(!Q58_LLQ-i7(8t*H+p6_Z-LxsE2Bv9mjl4jeOP+%fMt%&1*Mdv(V#Qx5Ru#T0^2_xo_w%^QXMB6o~lT354q6$g{kaFA+HMo8%8&&DoJVl8d%e~*(_ZE0Q+MI{_fBQn?JM`D8+1KFZISmlZUobPZHvBm*Ev#5w;hgee>+83N!Gic6LR+farAZ6#Dy(uvzR(u<p(QCn^H6C2=xzZE#{Wh}laK=k~iaWK@cdQL%I+MyFm`!Kf5umKy{{MT9~DPYBoHGJY158Wrtk3gHUreo!rh<gGe;iU2htV^v{~{si=yIQ1ol<xNQ*IG)a6><g+fg$%HcDRx9fP@??VDnJq%4CpD;hLj1Uu{L3bVqLkzcwt>=KBK4*Ne$1ZB}CI1IsDcrJ|=Aa^3vhP)SR1V;B#uF?l@iccscV%I&&c@L&T~Hl*|g55#o&AX)ZDR`^w^cv*m6LR>CVBXaVjnMa1U8>@?i_UKjBouBAG}mS)UL<zPs<LZ5h4uK>o=+rl8_XH(4UJ9bbdl5^5)MLH%mb~Wq4ENu^t$+c23Z9=tIC6mWSiX}|)QmmFS*8qY|kp0buTJI4=p#}kCGmDUt2VpTDyZr`6g-UX1yqniyHG#6HL6J)#%2>F%8Aa=H2{f&*ap7dPhEwR@^&!yRH}AS|)EIP(xiAlw<Uik7wB;`=$}>sRnhZB8;Vug9Md@2BfGGg2{dkfc_Pb?Y@Pm$~0An?$6oB%+R<t8Y0xTfdr?G0P9NVe3TMCgEAe<El{<MpP^vN1fq8A~x$jFsQP7t!0k^JkM(o2?!Y8kBv7;nKfj1X4UKEO*S_jRH0Ib^oN&Xu{y*uX?*oju|bNoVod=_T~7fkPp;j8M76!6H#DR#H2Hx5K(~h+d1<wnos(DT-StPa>G-IolKfj9#Ow21PRteIDkO?D2fq?f#rn4Mvyu>7#c>hLxAi?8w0chl1r;OIOmJ6-`-g&9)_7G{V{uT-$b1bN(D-C!H8YK)y@D-Bfb1l+}=JxWCfk!(vj^<l%x74x5`$)b~l;&4C=pUF^M`)@Tu=DxR+OspT!RaJxW0eB`af(1^PdDd&)l5T<64muLu{Vx$3XY_}c!*fAf{J=A%;CCmV0zHcmf7jQ#d4d*Rroj<*YU^N>{h_DV)qE>KbFVrwi$0xkUA&glFiBF*;io}QdgBj~_2Vi5^PzpOf&G|GWp@0PA6jD`^VT5vuWFkWYo;80=|7ZQ5vHy(xXRu)ww-E?Njo79KcUP!iA@3Sca7G^{>Z`2=g=B)DAXX-0?*w624oeysDu8?Y`+fr@<Cq}!v~OlQW0|04NY(ZN6dLkjW2gS~K^6#z?7;N7Q7JjQ$9LREfF+BwbLPNSVv1EkWuLHXT=bzm03fKnFR_qvHhQv`@LsS;ugBJy7Y&+VtY|8h8*V)RTbbT`Ld@pzMO}7-8tUN(j?*FAL8Q6Hx?vY(IkbFPuXKD)Q`9TS)u`TVCz3qxMj1sy*c9U1#)SVL0Q`2e+#WES;(>O?rncTt02=ALv{Y_IbC0cPO#$4u#zzy_bkwH<C%U~Q0?FEwJ#jr0T5YscPkICE*7dt%XIemQ5bul5xG#Jd1}TSb5cLPPd!vHEXY2eV(pdIOS;+kUi%|%M@D26d<UyW5l1aW$JBEg1hY``y^u{qKG#MsjHh|;hK+|)z4Rc4MPfW1=dZfEHAd~4|ScE+;2o*)Fe@@RHz}8lOK;#w0p8iK&k9`}qjp}}6-5SE;VYWf%+*Ow&;O%|ZC1OOvM>lRx98>9S76VK$q^rrO@hZO3RokDDlbS>dI4=Dhq$B?FLBZQiC5{?tI?kxu7%cGI9+e3@f*WQ-=!UPe^~U@)*0~?L0W*C9%0jBVo{z;u`b`ur5cYbXv!6;ZwRh9P^X1Tas1gYJln+i^sm@lasYRT$1-%3y{N+1zEs?U&&@fHVZg!l}KbeRdhBBsT8{}UviM$MU#bbpyp}~n?272{Ma+J5sqf#NuTL1%+@r}v-PRP-t33dpbn+XdvE;@#(s-K7e&HQHsweK!8Y+1AcLe_mmure#ilfnIM)Mk+B&4RKG(Du$%tf|k*4+;sOx%XY&U@_|>mX-OErce@wnjqs&4Geg4Cf@ss@Qn}ChS9G5aFEkmak>UJ7)lnHD=OEPf~d6oVPa|)h2_Y2t20p=e(zctJjsaqWvrVi5e&C6i~hkQ%NOl15+}GUG9<KX)D5nZTNEKZEa5hcf~-_DHOdxEM;LH)!UzOUCoP(n0bMkfLqX<g&vdGPj9c@a86ru>^K0hrkS!B;n%^d5h$5yg+j>Mib<A=D<4oM#jM#`W@bx^0mluR<FP*A(FIz}Rclh?13T(p5Niz;POwU1WOtXdxbU(bXf=OMAsh!V#Z*{sI{7X;eUad1h7`lMU4@&nC(>aI+*xWquwW*wsE=HcedaXfas4RFsjb_YIe1gz4JdGxsz^+@GgI~?svotKPFrxd89dEfd1SQ_Pho8ka8xk*Z0<e3H@3dl_1>K-778k1r_N}IjckilSQ`w5!GsP!c%$lN)3)VSLTro<BNXlCS0>k$y$wcBRbZPi5zE;%&4!(;3*{WwZo$uE`u#$Z*28bHJ^@D3+ZT*FyOi{St-$w_4Hr^Q%t>j+WL2Wgq?_I%Bv2w-;D!{O(0)m^#34@RGW1#X#w>fs(FH(=pAg2-mru+Snyp4v}UxY)4rHW9QnM1s4+0$574d5o#yda~f7O76}KEgN@zdO{gA-h49y=1QPE)4y16cW>&p~gDJJG6F6JSyl@V}+`NFS9C3wVkr(NMP{+8{Vaz;UmBs<3Wt#X-b}u&1VqdQizu~7Fq-r09mdW0pLR8tD~ohRly;Mu`c(;07_!>D~vgV1QVJsu|h^T<68=EP<{Q@*~NOFUfjn_cf<cT@+4*$6p(C&z=6t|gMA%&`hj=M0J8!*SO7GOIxh0k+V5j5e`(f>o##txeTpe1?RT+HNHA-KT)kCqEn~oB*Dx`{1BIQ~(bQ70n1OB6{+*x5s$^PYt8tHpi=8r?bl7DIf!c^)ypf-sVPyYC(LU&tL_=UNEvsPASra&>eSU9d-Id<zEPi;YnWPa6r0xt_Kbuh_{rq{D85I$WX*ei^W!MG<kSUJ22|{kcBx|SOh@v-cXzk3?V8z|Aol}jjj+GT8)2rD7UekjtAcy1o=+JoU2f^1KrV2yYy5XY$0LFG?;+hjFH<5lZR2~|}!xa(}&?6?r@glhDaci%_`Wy2Bk}M&?U6mgymN1!x!(0<k&ob=rko8gy&M<1WZ=$!~xU97yuZ;%5PH=5JhM2krg2a32d7=Bzo(D~#WWkvf|BOKsH1yqfkUg==xocJccLz#~`$Yl-*~M8HUkkt9(?IctfgUxw^t0D!7f@DEitX4UMA&AM@m+XHK@~L8#DdZ=;uGkCK@Gz}Fx^=Ezp&@R{Z0w>@T*ItF^GheCKlH0uZp)Xob_=!c7Dyd29X;|5-N%=CfTkc6O6YkS<4N^HevNzy;=K#7fjfT4y%8$=V^Kl!&F5!RW;N&2D;4J-=%WD!Jz8G9B$n*72iQv<y;g2m#?w1ArZo=8{Tso6!b0iq|_g#znrA<+99>{i#eQL=|K5ZX@77GLbgaf6>UajKElpK4v+eT1=_BDD(z)2``#@dT!FV-mQr3zcHYtPnJjZP3buey{Op#cv~m-(0Ut=2V0+~w-ZKho61P@K@Lw>?R@lm{Q3x4JHN2=`BK;z}<x+R&d;Q!&V+p_s{I0&c!2gQFm7Fm7U%Cds@Dbt7bkYgT3LDDdu{HzyGD%p*Zz!E|*`+rXCd}GdAWs_<sm}||ezvgFrA_*<di^2w;LWWnuBhi3zb;>z074x0!vx%9Hx5Dj+B<evY{CUIoKm2eW)Mmit7@X*9W4{g)ub*vO8bnx0U{z{zxuedj^P^6d{tJTTBnRP<6$8xfa>Q)&PcR!o_DLkmc<*I%{fvNYj__V_S$T(m8&=Ae=7v!`6@ot-UTY>n7q(tRuasD#)!*uxT5ktL`|k%_H!#poLUsIv08j-qi;xpK5HMhqM`4pt*WqPnWg(w+WYn&u=o(bS@7$%yH%f}*IOb%1X5ler@|LJB5mE7x0<7`m(Rv4R1QtBa6JAyJh|-q@{b+cK5%Vjvs+eYl&|Bx(k73r;9a&gxV@*>1D_;>qQTC{`K?r8X#^V0LY$?e;8lyE=|&T%yiyvf*LQjJtnAGSD5DAd*r4U(DC$uLUXVo<MGN(rD1$&z@5ti~m_$TRj}V3d^(7e!uTqGal`r1Lk4vsF>?D^J197(U#)T>GE6{U=_vx4qn+%TM11i~b4{}jHc?bB)P!N@?ySLhtTj@pza#H27E$)o%gY0Czl$yBmFu|~phd_w0;rc=7*b%V)ZsJe$P>uR}V#J*W2-L2%{gY@9V}S+A%REKp#urKb`%>V2c>uaK2x6FqYMUdnHa<s!vj3XB1nWRTj22Pg`C}k#!)_~ClRqGEmia(>drE}324ljnWM!<8m*C-X)!E?{-W-Z*hqKTli(?zSDg<4~)%p9P?d8lO8eVXFF}OO$O|Y%kuGn4>QG0vjGe=|z5N-fq=~{WnvA?~~-r&mJ#24zaZs9je<+o%$Pn>gdNpbFxt}=;IGe%9ZR0L%Qw8e*!&ezf(?7Ys(DFzSC&9kZ-9e-&b-9Hie@4qk`<@7Ui2G-6prmd=_u!G?Fe)D~v_+WZ#%!74oF7GtgQJ^87e-MDdCBe8P_e2ilmxS~w)p5(5tZg%NUU#!?1h<V?KYSLT>r^J|DPTgJ!BM-#wg&Cie$QSu_;wHTRRMreePX__g*a6Xc{Jnfe;)QYsD^ad2aG)~Y+OTgM-@aHnBABljgz+Ax>D1#a^z(W@?C#B6^D9L?~`~)z5t6bNCxkvA!ggyivgxFdIi!HAXTMwYmCN!Mpwk%RGb7`cvTi2*2?d8y~C@K3NX3~doX7|9SX`H;%fbAsn>Sv?xlz;QybSmhMx7Cn&?ydLH8j!r{gM3FHz!AVuv5aD_$WZT0i;>+Cn&9JviR@((2jk(ksYe9rIE2-I|w_E%A=;(i^dFG}71ttgd!~H~t>QHz4JDd*|UHEZu8gJ(!9@cD^Xl6PjKR{S_>>PKR@W&;9M%*@L~Mc3UJiLRE30ba$KN>a}?<xn`sKPA-WJ(p8-v>18#C%2kgWJ9Y$Y>_CyANgg&TsKKbhU-<s@tX;2!5|o=|hX;4^vp&aqVhlR=6y&bX>#&!@+EwhI%sDtpD@<fr*A0be$}7eWCJJzl{$R<hOP|9AVHN*hgQo>&t>8D&qF%6sNu~&Labf#F4h0X?3E0de!CBt`U-^O+U_drYz)wmpn^v$N2sd@jTCe3ZEo-&)Zc>o0fTFW^5xU9cB^Hr|+AOsSeg4v&Q`xm31D}8I-=mWqmEON<-iw{<9l1jRrGE!6&>IJEVuatm8QUy=OrFp{yscMAd9m#x_%#&R;GTID7EtbKvaTv4zMzVLH0u1wiIsOSlTovOkJA?ax8okdB-|_AC?gp0H^3r!%kbyfhs!G+r{-lpqi%m;a%j@)+ROdBhc#RRYor_Xp>|}OQ#xI#oc=DlT>*vzG1n=Kft$!<JvM)0koW*01%wZ3@HT4mWC<75aN~Ru_U=9qNnj=zHvp0M0;DXj3inj(fn+>NPW(I}Ks7)d-h3rJPM#~^#L^=LJNeFSY~DEkA;y6{^d##DtB}XgbhP4U*l}5)dE0QpPB)TVv<Si^-?y#kWRfIEvags(4+ivbdq4`@LKtHIuS0mm*R;h3!!QbM5Ipg*zkyblr3hh|mw~2QF^oDeE8Ja(S9*B}+1ob^-XP&Z&h`L>HZ)ZUUH2ciiMcc7=mZ9-wVzt>tr#Gv8VN1~Z(su?fZNd~J&@SFERJ`Y0>@(rKX*#d2`M?&95wSXQwqSv)SN^=M;Oz8Om9UjAowz|LM*i**0p*y#F~0KFKW7vZsJ6-Xysu;fa}d2G_9iF>snR56&UM?<>cSs;y495<*o*7K=^joNDw|bNF2IRn#+sBWCRar0}jhTajHQRJL8H~6s9$Z+W>_~B&k)mo6DIdw!2LjN75q}(%Z`viSezM*}*iRZwXq~Lj|q;BdBhV^(8O;m7SJ2upUI0`AY^E)|4l~B{=bxl<~lgX>n(kLDn36`*%SZS8M`sdI2gBBQEOZOMD@m+dbO`el_hPPkq>HCN)+;?6=4t>N|->K<ikn5*Wh2=kzTD01&KMsdOzPhucPP{1o97F_~Bq^Y-8|l>~v5xXG=nysJ6enf@<2i-P^LfW#DLdOs7aT;hu@-Y`ia`M!nFXT<TH8Y)X*%u3vv#Qe?$EN2Ht_x}eVHvPh5AbN~>INt#Kl`5qLyE}Z;<E-EZekVSK608AMo-QJkOgS$=0;!nFt&DGi{@-_A-S<UmBBZ^5V1k<c_~5STP6A&l^TEScLt&f0t%=Tq@hV;Ii5ExkO2KKYBI1afX%+biZ`U>5hsM9B|G$K<8781O&w{b6RP=#JLC3<<xHFwK6}JzA0TzsL9>te#-=1@~tbX8nEtKNWHU@$+B&(Bk(UR|Y@wOxYJ^mBJ=ItKR`43$+^nA{-ZwjYIFP@c858E50kD{3(dXUQ?JiBIno$etj&wm(nPz1SY0nzr5*B`3$e*-XH&99PF?2mKEuUw1zNl@-dh#93-J~DfhM|Z79SXnMr<C3_N(ESq=EjZ@>C8T6J6RhanQ<#!WbysMU8#sx@T+NRNp>I{_I`}I39|4kMx5aYYn+0PdjA1RGK<tPB(lHn9sCm0nVI%vi_qW3Y&XM74Jll)NRcyY8bc<`nzTC~xZbJ^$TC#K!nOH*MQ_Uxl>DzjEa2wB0A45PcTi$?IGKYAe=;<sOXjET(bw@dzx~3uh>j^tlt^>Y);u-k~L|GnUZC|-l{hl1RMH`mhNG5Sk3P%-B2Qo&;B*9_`=Fi@(|I^)!rniGMre?|MCoS}^B85-}r6e5z{@dslf=5V9<);t3K7xwhf7Kqk7$JywXJiq)bT#~QxM{848nI*tG)z~B02V@g<^367DSRWB*8kyAtDhjR*{A8*w5{d`xj9UPeQeG3Tfh5^%pgG?FHyM1@k27zVPO$fr<Qa$ZOFyO?lHt+$`~Nn;n+EX;Z4>biXbocQ0=h7kj_DKVv-;{$GASzglH%O>w>Dg5eOEXmdsKrPL+}-;t)F0xC?)XE+B5bbUk18h_Y~07bR)nO%+qxh!cuKIb~rO>lOc^Gc*WP(<XkHdvl)RpwcLeZ&Wj?A$?J30?-M^pzuTZ(h5_(Jkt+t^OEdamIKnrP|c2ruhI5P5Y+=(Gf&%Fk~KW?I6BHULO!U;v=UTf8Vr)X3I-u<^W5FErP?8ss4=eu(ZNA<dA-@slRW_f4r2T52`?Ls>IXm=fP7q+*3XYUkE>NH3oSstp&Ii{Mn#k+<0iWx91ZTtGg0uP6d1#{#nq{8*}zP2F@fzs(?eIDI7m#ZDw8dnLBFU5jyC^;9w<1;9A-|7P8$o>D;OdbE0(*rvW7LvSZv$rlIS08B=2TgXi26%$3ol)VCj{sNXOY2z+p&_oDPNHC}tC>39f=N0N~Q(!7~qur3#NGB;i3uAK95<ko9}2Zbg09oGWbEU?pJ;9J!3&F({2Oj)>@>HF$Jnh7u%KUQ)AjpfkbS4qcnX5T@uF%PDlq%=^OEbfOq`0U<t5n9+%1(P6_^Q*cTjD+IJmn@#>Ypen_Ek8JlZd5Cj-)^V=WcpR=?B~i@HuxR{I2l!u?7NiV$84hgjV11n)SmvMkGz>0~?16gF=_|WJRJ6OA7x}N(va+!(5Co?MJFw)b+Awek)wyRBlLncElM>Y|0I}GdVIaMcNhH{kM?Y9ltO{*uB-qY*P2Znrw3G``ijvS24U~3^Govyo#_)!>Hv>J94z|pao<M)e@iU|(In(p3{QG+Ib&*v(yO^^}zWo_K!I}qWd6=BdR*rFjcRnz`0{Oznaop&F#vRQD*LEE&jXG?1c2b%}cD{vfB0*~@Z+uHQJ%PuP1H9_)HRe;c<?%Yu)7KU;6Z-zB3$Kz80sv47#6xnhM2V?q`rKbAuj<i6I8eA$J&@KR5nMfiTzL?L*;m_QmUM5K9|g$XBgU_BqrMjqD;vF}J|dT6b&5T)433?0X1r0&TKTHb$ZeINoa|kNU57`PVnAuBc`CzpO$2GynFpwzkjP~40V3ubw@@}Pf0!HUO-8GwD&K-!@wt>YLONrB#a6CK`yJXyapcAq{{1&4HXD`CRir}p8%b1Dh011xUO#+vA0>PXX?;Xa1<`GAQef^@%Ed*H#9Waslg*dH@iY&P5=?2#I-;rLMb<&~^vzG-Cp%xw>ftZx@C+S18EO~q4ooE~$>Yo7z(}^$Y{IF8)5p!Gfr4+>QVsIUXz87U|8ZR9F0jGZ`UYzApJ9%EbTH&mTCV`B3@frX0r@@Fh#)ADv<s(J<I)xQ;QSvn7+wFaQy--0D*GJ)c+^6*I~Zbxv=yu!69C2sg%MaBcg6Y_eL;8V1u*wUg>nVGCh)UZt=pDsV(&0YWv+<@*IDKBuGPqiL#Hr+d%E0^sdmyfpgv@d_$Q7=eHa9SO2-!@efHHv%(|6#WkscYSqJEi5>ZxdFw?RkD(EG_m>$cTmix&_cm2bttUqD4tXef#@f)|i_>}fyfX&5<c9hWJTHA^$k`zK7W~4s(dBcJ-yTE6mVX17ckaE4*D~tGn0xN){d^8EQLxThJB<TX&&~_`Ss+DW3ZXhsbTZC9IJZqka$xiEMzB6C(&{0GvG&ARJYA9qi5%jU&o6{o~^r9f;L9&SrGBq@*nxFB6RNcv9&A&BJ)Zg(Q!eFbY%Mn{(E5=aBcgpqNIg3!Y05%seZC24bP3zs<0+<*bD$ol~K&oTd@V|iTib)!q>owjZlD_8x%O%@koV?A_@mG=<U=eL8X6wK@Q9oMk9K}&<a8du~<$Zz#gI~ZIj5=pK4l5~%i~DRl3+B8Kd0cmL<^^p-_mrj!mC2rpgLtH4=8+J~Ndv7fsa&va`E=z98^R=PngmA7mcOR&&hW@(Y%)(~=~MA#Xk;66%D_1Te1B^<NdU4aD(~@{Ns>LO5_2k1Xq;Pk%kYUxYaC^hm+jFk-GvUZuEzZ?sj4@DOERYSO@Tr!P5y5=6Ly4NB!NP{tlb$Iyl~_P5Uh;=XKs;Zulg%b4L=$Y!v6HK`BIy6E4zRLkGw^f2O9Hav(Oeyjalh&=o!`5UJY$g!*Y!grmyv%Q!>no!&x!z4)WCHSL^}AaIbum3<h%))^o$4lGPczt4tdq$gGYyivS-wD&2b@Az#-b3w>SUrj`42lq-a+c>qo)To&QxcH85q@vTBolLtBm|MM3rSsN@Xh?m{A6XgG$@+Q9%sS&K)qMtO4-l_rN)O7b(hv=j71*}U1hIHe0Ij559llH&xVKls2b-)+N`{gKA+>o!4LlTEESG>Qv=~b)mpOqURZDW6yEF$|epbKjXKA-8Z|NT)~ZOi4h^&vJhVg3dy-#@mu{{yT{MvrwCcRZ%<sMAFuK<Ihw&T<{`Y*HoLhx8lM(A1;}$3eJ0-_3zoMxp)1kFpFQgKC`LaqfkrFy&XOe9n;6?#a^sC2)Q37z0h&X)6uSug~Mt(uboKrIeh9hk+FA^H9BBr+M?Dz_1K`;%e)mA?^G8%R*}*2PGy1MKk4$&^iNIBS6lqSY@jFw4obZKX+b%RTc6w>vz`?8o7;$F4EZ?llSC(N&kEh)_%7WT-_cK-vM3#)GKRzg$p$C)bzQX)k$tHBE($Mi%N;74GarkLUBp_yNTC$)-AM(QU~-7p_P8xMuULaQl<^vy98O0C{`U2j{cQeU$p0@#Mr)~U(0UD&ykeq3r~WjrT3qfTG7%zS49!OsV+l@2vn=S)RzShS>1tj60ldJ(Q=BxM^ZEQYAgB#wjhPB!Lz*s^B`_{oN@k%JNw=qreVcpSiIYoXR6s%@1m4Q;asd1af6<dEIyhMpb*@O97P;ByQ8`=#m^oBvceQIpoBy84Yt;bHY(+60_}zg8D?&~=*&(Me1Lt*hNXGwvFDs7fO6(tn4CPQ^C*O76%G4t#=_JGQIjY#7JtsVp*@$yW5ri}@DBJJ9HHFK!LJ;;O9joH(kX{VD4S?qfbOYgVWNTpnUC}pi%MXb%_<S42kY}bUJhlBsa@Jp82$+QTbd-}Fz2U+ayiBRg>Nr&>>c%QBnU-Hd4>#zdPad?*dWxLRezC52To=AK(oQoZb<b{9%!OxZTHT%^=N`Q|2Gi_8056re9-9F-NTHC;VG00c!Ziu<BMRW-~;fa*)lBho_cWwL^)o%Kcsc@|9C=bY5q|~7(8`_9y6T<1k4DpA7Tc!JK(50%3K2oNSP{CX@oqH)CEFy-GcFec~JT(Eymngp(1pz5;RJyT0|zLMy`53bkU18AuOQxiuT;mA+E`Hgm7rXBsr3<$m_F`Q(d0Hc;(`0QV6cQXb^ku;lg{6W(Qnqi+!1cxJ+A}fI34W8210vM>((m=o8Ef(VmQ^Uw8o+5FH9~=eC2kCBN|ibA-IRGE)H2{9EVaHq9vF_&p?<2Der4%tFF|`jdA#uSYP!gc}TU!f1hUVCJANex9#9lwc@wCHYq>Hc-cpY=6Q1d@o<;O4_i9Bp-W48S|$<<7co!Aczb#Or-cc(fF?&chW`Osv>mWZI~_(iVgl6lFyQWG~(p!9t<lBSG7D-$#8SMpyn75)~p=vicjz0HqMd#D3U(}DYp~$ClUe3{Z8@@EY+~OZgjBh;+e!T3kwaGU{f5K{pUD0_fq7J<;@#{tT&%r$`74ffzdQSX8NZKv<TCk)8~5>mGjUvYexnf&tHL%vUiH`oSjeQ=&1d@JU*eaXEYh*!~mDDtHMCL%ebkx58N-WU@gikzwT4c{IB2Y07z+;(?_sU4(2vNi<H4PC&U(NjBn=!xmlwL=se*?Zqx?>vT)xe{<>7^4a)56BsfpBrN{PjP*DMx7nJB>jBT6o;3#HY%>>eLvCv;w{Rk}X=`cro4f}~?L&P=Re?#Ms-Ai~8*#j!@Ygh;_DqQg5l|8QbN+uzQ0tumd*4S{wX>{)Q8U8CGb3_idG;5C)L^}r!l?*I4srz4MG3e14Mz6>HSt$V2ZV1OW3~V80lY?2r^~5mcb$Oi*6331s4?qnq!AD;qZ~YK)GBCoK-R8TNf53JK8&MORzPAJ{7E;8p=80}Ph0BCah+Bp_V0xV3kk(!#7l15J%rBe-S~beUPjt-w&brwDQpu1y`o_7n>60#|-lh%PSG)XO{BtSHU_n_F`q#m$Uj+<lM?2;fho>4NU_$MGa1;HbIOS^iZ3OiFj)6av^<M-WS}835n&QBca{m>l?^}Ngc-|!In*i?5&wXzjK*Ubd;5;chjsvj8@P3XTtcM_afjR03Fii)EGxo~E;4X`uzi|!Z2kCAFZV=MgJxyi@SdYfUQ2)3SO6BEzjYMRKZVWb^-94SXx!=gqj0jVQPJA}u9B#?;rp-+foAnUEB@{(W0BHGqzpnQ?(Us$PPm`fAHb%_^-F6RTERwCyW-&FWNx{?_#s0oyh9Yq}t@(X3ffxCsB-OG+TbMiig(PMT<U?PtO%G)@>MD-$(m;{h)s$E!fP^lElz3jJml-0D_di|x=7vE`m9}M@7Z2iw#{o0cB6{>VaTaEm6b}})o64i0hZjEMzDWVgG&ATfIrm`@7M8}z1;EN-1RUM109Hl|&IN$5GH2d2nOU6^ZM{K+Woa*$STt5WR8iJ;3-@v7GT^jE$3(krVHwx<n^_9wjlsrDRtMj;zIlS!67N<WW!l$T{C5~6VA3!vivfL;AQvTTUr&I6Xk?^U>{u(}o}r<0iRj%W6But67QSPlsrCe2&MPo4LB$P-N#2$f8T5;x)9@AQArf!o43;hj9u$4Z$Uqt|m|9s8KZEhoM*IIA8G?C`(RrTnhqD|AO}ixG!}2>zYL3AGBV3b@qfqg!a<gNrK=dVM(B49nf-xsvspGlG-qgF0X`Sp+p932QJnoifzy6~hq5SKCM!1sVoeGO2HaX#FZjn)$$^4-HSwemF-k<q&$5crw!f3gKOHxo?^U2NGvlfc}4Z{yfI~*CP3|j+#!D&RGpxA<-tu6N-X)F<`7qU;QVU7prQ;}wafq8BK)*s#N00lEXeN!9(Tk`&}ouFuDqyv-OJ$8u#Go*XXN0bF6lfskNh{r!{u|S@<wcH$bh|HQ~y4zr(A_)Sh$ip5Y$&Ru$?1AUTV*?n?07PY4ej-@P+*ht(@-wd-<cs8+z{Mx+X(`PR-Bg-w+-bnS-+-&(nq+4$<e!cBF6~c+P0z0<e2Xi_C}x=(+$i{YFf#K6+BAW-3t?rr*mN$c;sr=L8mF^c2CQxpIBkk{-zp%PRyKkz#;lfV*=cL4_S!%iXaN6kgLc7bu+hD2axxrkJ)%FxWQ9Ba5PcrYkfAW2Okk(*hTcPP_=oC(ubP^Ht3yo&2$4N>peW9lSs&{PNZhvXB4@(%zXP3p?PAIR5)A|#OEauu^yKGD5-nxFCdq)_h+bTW`M{W<$~2~@WSrr<fU5zybF?~8xLR^7t_H$E>2?kXFK768*Ag<d+XOfGcBdf<8&9<QR&>7D;ukB!4RJtozV=Bx@C?Qz+FVIDRdOd2i|88x8+)neSW3G-XI7bMGM24Pw<VGKVj#tbZ~4sAN_a&%1Q}>+&3aS<AkO<IikxQ>CX8T2MdMNs2<pMzJaq|1dlDv(ncS$bz_?<ljw1B(`!z!6Bb}ir7&&=`9|PRlG&D7!8@>7G+ai@J{tLXAu|zG!6Z|m-#YTR*$T&cR2cQ77!|6L+1+2lOlV>SE;Fag=YMnYu`SAU0A}MwUu%#7+_rXRV+d|L5kxl^V-h&j-qUfcYNW=Bpo|w+%cI&U1qhCZS&*W<4>*5UY5Q9*OwGdx@x9lJL8gycBMhmstBlg{B5)pOJ4%J4Q$g65UxtX9!e%s!sB%0FLh(h*1AYGgg#KSt~uXi}fguOaSRu(oYryh*(b5kZ7Rn}LYV<%S<(iLf+pL78W#h7=ORmneAKgQI>H_0R=323@Ha-{X!l8G9U=;=pb(_Jp3cQi0zYol@zIG^<q2_{e-$EgZm7R;2z(J;}(C}PKXjvNcB0?Qo3msiY-LcPM{7bvx?BeOLLiHL;kQP#uSXiD6TT}jln9y7Keypd!)pmNmk97z&ve=#+O)}hXTmp-3olQLd<HU&-O1oZ!0A~I@h{t&LPWBHso<Ugo}uEVK`^}Cn_eJitvc6aHXam<2r`5szK>wE=cu9SF>&yf$V_2srWUch+QmH1>@hT;_;ALv`?zH>Yo!Qf%R+A6<<MPBW@?YBsqq_C6jrq=|dXOa2^#1c|=a^fS1l~aFUsiV9c`!twx#z``&sp!#^B}Gw=sDmS@jh2F{$|sZ)OX23-oc<b>-g$4cxJtTMIq_OI(wO?Ycm3LgyrkB<+@k0vZ9zNh6Vbzd_$^;%H~kDP3i=q(Pl-bre8spCJY2HU&+@r1=K_2xoLTz(u^JD$ebL){z(dJ|Z`(XJ%ly)cUs{D158a7tkZ_Sw)%!x<x(5EvRU)yQVj!Kud>`|hjL5I7LD27K;z-=}<14`UxbJySV5-1^Ml7&SQ|~KAFwfr=US0^$g}QtsvL(rA9JXdEFF+w+VaWoh852)5Z@IA(<xlNMV7-2s9rsa@6p9H`74q)CXQJ6RR8FS-5RAXpz!nRYA}@`%gyh8^sniTpP5L7UdPr^`e}9aHVDlGfWV6pZi;*@d2k7G8h2fSID`XP4HVoH}O~!dFnF8^3IvX=J>Z%&!GX_vZbIRDSdVmh5>&C|k<7o!6=o`g%p+E-ecW-*pup|8Ya;%ZZw(&9au*>N#SnX$?k6s_uv~>xcYmO5nFXkaM{GmPrEdi40uac8o3ZWC*eLI|wS$FU|&7tyk%1aE0LzQm7FAZTFCO_Qo0)zWqQls{Fh1bN2m*Z(WIt`7DBza)fJBIa*HTOFpMtIP4V9J@f9FW8*JqUA)@cTW)xGue^{YeNrNO&)8G*6L%xOIJ$l{=eZ`9Mby^0=`lBYR>d)LMUq15I^5Dep)~Pc8QMeK%gFbx)!mE6fp=jP6lAIS)jX+?N2VQZP=rfb~vcP6RQ^Fc>nXiwNcaY?L--F(}ek1p0MPC;F4_1XrvtnsWGxqMl~Fx?H`?>0iHg2TbG6#I8*Z8(bSE>l)c(LEAT5RQfo$=w#q$mc!o_^q(=dBH9WfMlZ;u!d4981@U<sib7craw+Z|%`ce`w0u5Q+~2qqxek1(lv72RM$SBmZj>nwX%Qfuh($ci&WevqbQSo=jW^TbAmT?RW)z<0^zwFNwGd%PyyLLC*fZ=8C;b{jPEG-^qqmT)^=y8s1{FNJ<72o_+4|Egtm^0yjK)p;Q{nW;xA$pXzX9>~jo0fVOLw#gz+kVo!G4&Yy^KaHsT>(RtDK~8>FD|e?l!iw5fjK?%Y`xLg<1eDyVdkIRkMW#e8CM`6?YngJ2Sl`*k&B8`686%du7({_nVvmat;N>?79`Ap759Yw=LT$Tbz+bYNbq<M)^vJUHoeS^ii>@0#ZbeQJq|`YZW1iJ2ZPwk{aHkQYPIy;1T<o<GNJW&pcD%xoV^Q-)I|fzUF3RvRq7+2Mq;@^xgekl}{DGV@$ryp8N-o1V>wve0aO|b^Hj-%T=6DA)>?R4o$WVNd*n?l|*w#JYn@sHm9lYfI8gkA_;|(O~8HjJs+oIU!9)Yyy2(o0NFbY%|2`S2B8uKQw%9P6~Au`&C+2i8N+iv9i`N5>x3HLIHtsuCHa4^mg%mXuh{zs{saqtA|$>2k<NYb?Tky1k--FLme@e<F8iX2Yt8!N9RSuO${|_@T$+n~^JbL|Pk0L2V~ftP{qclhq!t-T@cFQp<|W9I9CsP7;%D*1>t^4Ru!->qsnIT~+iVY&XTU~CUbf@i<-qLN30b`2!J7i1&r?0<kdURajrvos=pk5uo3u=fkG;tANxa5`dr645e`NJ0P9UAF!~?FjM4b2o5~*ZJovOC@?bOZQy@gdJ)HxZXP2$G|$x0pe+=C}C%55w-@bEnorJogzxq7c0%N24IrYDuETrq|BXCN8L%G%Cf8Zp5B3jpk>1R7lL>Yj<fXRZ(dO<NsPkXy?o>;3frG-ScKVU^HG?fVf$@t&x3xc7o?)d=5N#GkT!vv`+IIlj>z^`4aqufSiXKISw6n~z*h<0V-spSq!ukA6ON;fSmXTREtJC6mu^ob9!^!+W~s#KeUUWm*&<i*yS#J%jzq+#qF-S)}MYouG1(ioRDT@=RzJp}P(4(?3LX?R`3kMD|{g7j3~MIX?wpThAOp;iVk9;__VkOt}3G1eOzLxSbsqO}UhvfKbcKD{%Vg86Y2`C!w0%sAsWLQ@|JDuU#&N5AL61KwhNohAZO4tF(fK7Zp8}_~vQ~(n#EG3}C)IcMZ&aQ!U%=9&6~y_}+_F9B-`RXPG4_rDUm7a@<vRNr`~ex766ehD-KPk(OI~8<MrA-IW4Z{*^<3{jUwk_#&HpHd(n1k+1xZB7S>M=8sg`BI+_<x<eA@mxcoE9;l^`4eYMtl!di|JA$G2juXstvTLuR(V)MU26p3CzGNr6c`psVn?~J!CjDz64hsSNB;S)gx9@(*>qf0X*f1)xdv++sZJD_kML!@wKQU!LRV~^bz|_>VR37XzZU?{1503H4=T%lGvXb`ENWOdzBGX|6DFzd`ec<H)J%t%YzA)gM@!@q<fuX_t80airwp5l$c%`1}^4}29$D<KgG)M3@v``^x*D$<A=jtKkB%Z5BReytfK_@e8uAC12e0F;{z$hz|!<D|_<%s1hg-dZQ_!hv<=Y<9aikqN1Q^EA!4~3wkb=^cns62s+Zax8I6Tt6kjH2EamRANd{n#hnmA`ml3aopfa0X6sWw^Y+)(JAK(sfcT{FQwBs#sLR2q{7gTd;#0Kn({UM$nrJCxgFGWeA28#Hv;RGJWvk`T>Vb07k5mN)d$nv7dV=B9eax0dFmTkD^p<9>&MZSG7sfQMhG5<RA%G$%t|pcz^9eeke*E9I4$o&k|=iTWkOQz*j%C`uZaKi47OeZBQ&tuvkQeq6Cx=Db`V(?!WbM0CO8GPUuaEg->uPl9cFlkpt1E<XzDooRAT7Vo^KSD#xl|DdKdwnk10r@7Q}C&GDo>(cY*c10%4gVT9GcUC!_+GZp&!LbX>;*foF>2L@<ZH0p7I$v3VG|Cp`R6;&{xoK=DUaF2z)yI8aEebMNh)AsS+?R0%~=5)79Q0PU{>@Ki#-X3;UxEb6Jj`t`SQ^bHYutx2s!aUD$4~(_jpwVEvSh}FShLoNL_gtbyIR>(sE?mR)&X3m0!fWlbb5jq*4;8|1QS{^Hui6VYMFHmnG5BIRqx&%oIwm$;e2f3<)$m%iIIDT5r79X0(25$I5)m9%9wMxZ7sN%}UumwV2t8*1M56O4aU{tS>luEMfp7rQn4V<E&0PYO`BgLEc0}W=I03q$jk35Us>~X9(umlH(TQ%AI`X69^L-PN4gmT}eAwWO0MsU)u_yOVD(2o3>4Nx~BPsQsLRn+Oq8aY?CHaG%SF*rtl2f1xEW`ru^H&ej>dPC8Z|B_HW9ysLzUE~|aJlr3+jR>J)U|*hf}#RXDD0-B6)5O|Z=m&CJBFJ0)I^4dPhKz=v4pz^px>8Q+4cR_s1uYoxF@O#J!v>I|ATMu5to+u$W~7To7-vCt?E74s%>q}3k{y#VpX-$@>n9ClOSF%vY6!I@q4+`5pQ3+77HhuBo58D->a<``;%41A9xG<H~`*c%Bh=bnw0&Q{jdKe3=E7|Mv9*dmg(8wqOT;~Lv@|8=w{oBKJaSzr>$fQ&`gFb)7R&)bivAF8{8qPF6n=t*W*viS|P+ii*Z;Vktw4aOm6JudpjLq8rX?5Kg-G#7cBDwN((tKL;y>Ms12N}>i^GwR%o1eY`8yISi24JkJwwQU+6DDAJ7X;Yk)zKKOd`@DuGpPxn85%OIy;;$nTv9Nl!^oRaHS%l>7qb0__6tuYKa#qzsgQmF&fLiurU}i3^c|LN_Ip-4DL^oX6;9Mv>X1yh@~!Av*Rj_>=*gSQb6T7+boN4B34C+<Si*q*7AighFZ7jlKA9l1+yBoIaMx8T}dHbNw*RfA>7fD#!eW8D|eV$^>pGFeSoly6UllCUY63^<JPVfJalMcAa{yCugvE65cSgv~kExZ{j+A?2Hea-tJa)Q}^L~(wqEftFCR=K2}w-pS9Iv+2K)j+31cr*xq3kSCk>5jeb$NW-J>JlZ#kdAq@z14cVsQBpP*E;3kqDx<m)D!EjKWMWm^8YgMmqRjU{mZ7&<vJBrGhae|mQ(%Y+owC1QJII5HQy~kr+>s_nJf?2m(;?4VB!lGf^R|$)imqYkp)o5hQs)@5H%EBM6m@{}YY6dTcqPC(O10=f}ikV-xT#1^=SoBJ;F^7aB!ok72{4OLYD8#toy7#Tk_1Z>);m}1e$DnTH$5I12vfT<G`8q8GZ$(k?w)%zp<uow`^6{hceeKlFGBr8Y0S8ntNdV$7j-fzLmg{%xU^?<*n4+d@%%}q1xM21Ix$H>>RY35es1Ry9XLW(Re7Q6ZiKRC|raZAZDMyR>Jf%ggZdwfuX38(94GI)fZn|{t5TU|VOfYq7ZS}%+f=&fa)rhDj82NPFVCi&`K36g%brQw0cq4_6NgbN%`D)t3dXBBQ-mvYQ*Tz`!CBqiHE=9Jj1_tC?s;0`koCZ&FV5k(Q!H^9~uydeSH5hVZVZAPG@>I`)k*+I<CAv`88<^vc+N0XBorZm~T1jj~(729l?P)n$l0X8SCY09D69G&T9yE9aiivw*EANrCL=KFv6DrU<AaK_S4@68HM1bG{>e|T{By^WZ@9e{35Nm#<eq0-;>u@Tka-2?^HZB{`Xe)_YrK(X?8Vz;f1gH_wgGcl5P&pijPsB%vbBJPjBbTPO#-gdNdteC*av21dxyywUH+9o6xYcO=VOaK8%tu2I1OiPMN@t-}Kh_Gdwd?+#ySkrMLF{=~Mzg4M85?dC-G{lW3<<)T@$7KJ){M?U)ucO*78q~z+L{zXTsJq7k>XQ6CH7wNzK>j7Oq=${+I@X(>{emP%G#}B#k`j1k}S`)RY$Y7T_V{b@ycp#h1~tMnk#edPZymx_HL^RyQH-&Z|)$JO{u#ImgXXWRb5hS7mO}<I)^-rEe^|Rwr#yyPmNYpu5x9RZHibK+Saj)LlfJ<i$!rQDI2!etzFlYw6D9cJ!vg#Op><WR%&QSc0I0Lr%|;~)qpq<I9B52<(SY?^;qkv7fV#76;&MK_c7Ivy8dxpm59S}4je8I7!(#TC@fGJ1kT$#zH{jsSj3z^*DYOlgnPT%z#sv~@}$)a_G1AT>&52Xg5Wo?6Z$*9_(ZuAV=1S%Ch((MwMkBgae6nUo}{vB1KIV%rIQVJMjG2q({fKMP0}=hK+;8>>ZAczDwP>sa?o0Cv3qf$^QKnBns1wvL&BmI-*kLk5x#Bp+J&I0T9O7*wKxlNTPk&WXHcJnY*jxP?tFR>^9BHz-fN4KFvGF*><Hk)Du`1tRT@p@EEQFHQckWyVi3KHvpf#=9@knWI5rFo9OQ5uSZuP*!bSx5Ak(0kR4TQip=1ECe-#i+@f}ogl9Y+y!G?lm!a(8WXjG5Iw0o`l#A9R5YTzmjXV}VQB!^k<>q2tTP#Y@HMQRsYa#3CQ!eF}9=`Khwcg%g=zR*~q4NXwUz_@IL>Il-0Pd=9qVh`b*8x+_de3U{7WsKcjd6&=U|LYk0BLz<Qeoma?j#B8;$1vaf#R;9dti(zA%A?Zdf1HoX_xYSg3Y{~nFvu5QMwt&|$e!V&gP6l66zGp)|Jj`HX{CFiC-x}w(F}VmO2>RU`50hy7$+I6WE6>E?sUr6^0^o*l!r3X>9VOm%FE<4O!*pCCQq{kDxZ9qxBNIA1`~~9f<^qidtKf5C8#(OOnC5HmrFK|MC37XnGi+vC0!;a*dMarJ|Fs5yB<>C>h=(hAAo~h7#-GhdI|03zNy1DLA`&F#+t}8y~yF=@W?j(IW@h;*Xw>$x-S3&o@_~7i(n3uANSc=&3*@|TL&8%^VKDh%M#Mc;&2##T)ld^(~d~V!`@%;W<{a}?^?1j(uD8fIvRb&OqQR|M>_bR<RfL>@93ypWXPnXm1l-5f?A~ropeREGZ#0CfER;zMrwjoqtSr&Jr%9w*BIuG{rij_yF0#jzt5ApjNNob3`Q6+`4GZ5F^~MSo38&{%TqxnD$Zct&+e{^M%_nZS{?NYt@CqiaykypP-yOC|Aw?59^k~pL}xrkyZ+tswZvXhmhs_S>SbWkzy>g|fk^@Tm6W-OCwN+EIS@V)hxEJ)peP3<ED{t|Wg=-Q3qWA6io%7ZetbASoh-Lldwp0cteUCTwu@qF;mC5;2<SnAb1hOoEL%}_k`q@T0?ZB$pNR)kUzJ0J`^9a1MexzvW|N$ysz96$5T{BOw^*8Ge;JBc^t{Em!L?o0eVhY!T`m=afge?~#fAm+VPMc&P>d?n%GtCFhqQOTV7J<`zpGs=J2#yWaXsl3KWz5Z@$n|-!<G<>lDd?zv3&X75Bv4aL@f5ddGRRxj!dMZUN{Gq9$-}|>M;mGAVcv6Len`ch`_WBg{qLH!|Ry+bqeQtW8B164U>gu^KNT_gcseuZ|FAmPk!E*m+(n<`LUVfPuTmMs<LPMcJXunqT;He=^_=x-J>i~RiFLm944@v42Q$va5NeV42SbSnYP7yZqe@@I|6WG#CPqOlm4(CtwUL%0X(AM$@kMUq0B@06o<KCVP(;3K?K8!juK^|ma*Bcx~r=H?sakue#W?DmXVQxHRz&M>+S;Hbc<9;WALTo-Q$W#rb#v{*-{D}2;@ec+F20M6SSN8>o?(bhXG$Zc+?>M_;g0>Kcl8lLfTJ4>GEZ4ci0bRd@3cyyr1m$$KO*v>J2X+efb|>L#MAFKL-CHHn}nHcG}XtdeOn7DMcab(4)Wk;6(?$MNDES{6}YLtk~6LB6*-R2oNHk2c8EK$V#BJhKd^^6%=(h^<%?1j)Z<kM3^LmA$>=rgF7P+Ph^7~WBGwG1ZY8o138eX94yGZhKB=+|Lk{jZG{sB#X^2OrDR4qB@>mkp;kF?HrVCC@wEd*cBLw{&|;c(Y1^cers!=m?%<9KQ(+oKsMBEy4nl$he(156p<|RtHDgdV<{Mf5>z*<`AHjF=D@-;cT|Y>A&J3KHpm&`x1ok|blOe4S6qZ1lELzAO&8q8x_4;|h@`X{p^!N|EBHsjg@k^J~47@ZGKvWNY6I_r`HFfM6qjNTUJ`Bz&<@*H+pMv?%3dXN%W1*B;q`(Iy{FtVN@w(O-d$<4{PJfBoejfWET0^v!P|4ZY=*<dSZIAR!ypo&9Ze23Yysxvznbz9daV~$3eo1&uSe*9JlKY{yIuGiu38D50L0SuS7+j)OMLT(L1a^lB*|*?J>E0+n_2W27Pm(wsws1I{2a%DGX7O;c*y$t?ls-WBSrFkMU29Nl$wt~}G92Q&j@`gHMC@VCYVG2t4UHx<@#~NK=i{+Fo~g5LJ5>jD@_MX!fhIztYIPM{J5~Ky=o})LQLP=>xD(;v;f;+ERY3xnvVZ}YIsgJ5Bw(TPB%^BfK-C9!@N{auA`WyswKM9L9x+V(Eaf?;oS2=M{U}>LZVCc6XPunBC>NNqy6_;Q@OOm=?E7!tQ35eB(u7Sis=&_P=7k307jMgG$DAkpW2p4U;9~n8={Jwb?{Z0iaD_Tz^GOIh{~>_*v-4s(F(ET1ycE#lR8B*5bUJtUaz}7Z3uD^$XwH~BV2pu5qbna?>FzE-|6HZ^!<0nPI74$ab}OT!!%dy(I(+q~J00R{LKLiYtc1APEfN4ANV8A?93B%1#Nl8t5=rwk&*VKXC6r6~Q=?Q%ez)naNiNej4($X5c={JU;RF!kB$ZMm!d~*CGZcNdu;eWBUnF8{b|9Bk7%&uqRMkzC3@eUr(?f=3gcHU4vJa>9XLjQ}>)Bi7YpGL2qRijn0gjAj<qJr9%nTfR_KP;b6;^|{Dp2c?4;=l`gQ%^3^jKWgU{@lLu#QkEi!ziLXc5P3y-ck-2cgVjv&y|ZF%#*pVkhY7Pr0w(A>X%4qlldP8{HmuT6FU(j$E!eX<Je+am!CNMK#Pz6`bf7DoYUl2sD^TGk=E@dWcu}x3b=uHftJA$dJNl>R*OkP_6}V=3s90kQIgdaBEp7Q9FZ5(*y7&^{Pc#s1Gq$7F@Yl3!U{rA9MeU!nq8Zt47E=I$X8AQ`^Yz@1+l(s_T$cHluAm?5eC9ZLng{oG2cdwcvhLQAR^=!m^~n94uIuP$3ly7S3mg10lsOs0hIJT+Eo67D<B0Ynvc9OQkDK3SXe~#j-5AU=y4~CoFVTm0r{dcK28mgbx9<GDCo|&G4yKcT~)sWP15+)zljaHYfSrUG6$;Mu>GLkBTH&aAa}<={=-sfoY2)kDj6G5Qg5~HKdMW>NIf|2QL2_!Ng|pnuIRCtRj^t1`1$Pdo7|oa<$I)#h*114X6$45cL8)FFA<RqrA%}-2G2NUaHCrdtJUpPl>Z1{`P5KoxMzX-7s1P{4p{ZBz#6uL#Q?-F2Zi_2~MLD=z3i;)v=GBY4k#D?1T-mFpJchnPqjFgpMj*Muu;<`wZ#Wh@?|c>TBh)+uj7Eds7R`(So6p0*!6Dd%V$?T!^HHyXHj^&bzfNTQggZMh!L&1~eQI_ubrB=X7ba+HC5jECJl%sDd;*+_}7dGFtEsbjw@?1a59x&$yu|ui^n?glP`v9K~l@dliP`B5s7CE;pTr4b4}0h1<V1)q(n3h6qZVDRoJrkdU$&xm@(sr(JVZ8hklVynEVge~9Q^zWVU{gQ0;yQI>IB?j#rcq%>^UsC$-*xFs;kb3emnOayu;=vNL2SrB1vh6thlO^5`?cFyGkOjtd5@aGhV-gzpVDx_yICDG;cXj8kK+i$<X&F1L>Qv1?DGEJ1u=ssHq#v$f?B#l}0;20Na@uUS#0|klogLd^#^MWT8HNU=L?6^=H5uImN7myDx(?v<(R&)hIl#m!>PPu<1ob$^pK8f^Op@z_<5jTrW(V_m1N94gYV4x&KtMs1i#p#a{mY?LrytWf|isM&lNFI|~QGU9#{Vg{n`ej+tQO?y|#E9Zt*4*4(WhBE=1@Jov#~yk$E;zFZ9+UI9wvzj7Cso=fi(*sMhseFTGi~VEWG~AY=hG@Kmm8F*jA)We4u%3vb}8YyM*N8KU>U^$?L+TkH0b;wTsPkemupjz8!Y;4R-q&lQzdBkE(aK-OiHQ8qEqaMTM1BjCk^?%$de{mnBC}x+j_y0H?m1F5KV~)7<!*aP7H!K6Lw=i@Rs+wnkB{J6QmrAGfAxjdQHf=h-0N3F_f65S)6K*R8k^Phn*N@=04>6&V|{JOuCm+VM7T<Ty<k#;;d5pwT(P8xi3)F<jO?E!O}TeM5sBw4#FR<D25E3QL+Km;&e|AmeC<C@+LEjv!iWr6H0CapF4AkhS<n5x54S`bn$IGc$Y<kif{OSD89sERaMT;jj{Zg_ecoRF8YT>BBTUd^$3*G4Jy%zWm<+mHYACr9*H!b^W5-r66Xx(r}h5ODiWXQWduN*et^FKY&Oe3eY9EU{Z1pnUtn!+bX%SX8EKF)IGD6H42~q{AIy{RO;7cGK}~q=N6#*GMS;tIye-N3z(ilcZ@iaKxnC}O<rAV>K}9i^6oTx}E!zKmltreg<WJmhm#m1P3V~8I?0^Tl8vu*_kh6Pup^(4NceFsQ<)b~>ot_1MLCkJMO#;j%yB)Ij?b;EgUIB+X;VYKgqKH*ROaAUy4hT!2+KEl1{<c{q*)B|K-L1$Nd_>1fi7?^QhOf*8(D-J^NY3<b2Pi3oCIll84s#Cna+T7mVb2_e)1Cb`Q_yrm^rrOod;$;H9?Ij0KqN|7srvl2_$gWr)%5^vy8KbkZOfA^v*9+XBDXG?^Am#Ef4c5n_%t!3J)SfKEXC6<ayp;KA~nY;5#_|`3qZqe44sgtK>H{~2M%;KTJ}e3rKH^AS=5e{@d4r!@Go6mA+)BKCNe^%N{57tqlhBT6CUlcHEnQ2WXlc5qLE^|akeAoS)>4j95YKY!GB&_ezRC@3IrrmktdXu%CTa!2$pl9PytuS1Vlr3(EE26DB6UpRGBRKS<>awRabCGNLqcGr6q3biPdj!S`+&X(EJi0jSGtP)e$Kd@AGDdxNBoOv%*RY@d(PZA#xxIgkmT}W4&zZ=?}%SV1=MH2nAhLLF(r(feT}VTD?Ae2Ic4tzBmU?LG+sY7V#Yx9WVWZO8K56xImO%SwxB4psW-dfoi-O(EzHt-Zhh8;%+N}!mX)>802(2yO!aU$HdR~Ftn)*bKh1!`P=Gc)2`i$&LCm{s`P|&@}z$iZcK!hWW`CT;iA0~5SohpjVHh-DVr`NR;k77t3V}CaN)p`!g86w-JY<=lkFxB;p!Z0<yfKHwbh_S?2747i)`HEP*%~SxWuH1sM`!B3+b<jF}9Y09fd;B<*0jj%4V!P>=dpPzSe5v?X^*le$M+BcCH9_FdrObL=cboR?qVoL$S-W_A!bTrx80@1Nvho?L?*P-(dMeMzLh<(RoFglnX&1F{{yfbcAxsZx-0lRsZ|9KH)g<S#R@~R`3N998}v66b35NTzGr}95xPz3l(<m-0tb|JLejnOBbDa4qHj$=f}{uI$E2qrkQ|F_xfBm%CXB~>Ns8PE=5WW-Yh)>Y$INlnWN3`=qy^yml|ES;8o>7;W*1SYF;{IC7+e7jXk>R(-9-)6!r}m^jm(YF^s!G)%)>{e<}Lzr2OZjQrFQE5;n1bDFNwN&`D0SsfI^XW{IeUsx<6~l(Y>b;)cLQ$E!>?c<FD&#)H=~oZl;m?$@ad2%=M76jbseS|-xopJAcTu%f6bk&Zu-*S{SS^>0(6j>k^kefKt>5_RZ5CF;8Uf7DO%caUDq%m(f4%ccT^4Agh)J&G2heu)-n(yb3L$~z77@gFVo0eAJLQ`^7d=-H69sL(YOdhkgh??W!T*83(lQRfzcVtlnC3a)wqZm?bp6A!j3cd3POi>etylkSdgL1~+{Q3K`nyBU^9+}msVqRDNhDmLKTPnO&Aq+`uKb=TR-;G2Y}8U^|ru@+8+J#=vHJNGHdyMU=pf<ua$j-d(m)qPH&MXm`encZKaQsWi}JnOiVo~Yai-}$7mr5_SL=87zrFX}QX$9|}~RLJ`1aDUB~G#Wnq8WAAe7*JHgsKj;1jgXRQ$PCrbUFvtwr6tDpoHmgx<drRF{A#O80I+D#)ZYvK!~NoF=<cH}g>2{D0GA{-{yYT|qLCjS9Whd$CgsG!N71E}rn~o>=bn2@;gPE`=s6K1qs=XH#`?^)F~?J+Ou3<L)HB2;=|lUWp-Jur%}J_%km{_ok%u4Q#kaFl;%i7bp*lzEQ459|?BMnE$)bVpfohc9<GCSshYUzB(K*;K(#5VAo~t?WyPNQEQCCuxT>*trZ%+5ZEl$A9?eex=FByoEBzBg=$Z!{P3=a<IlQ5hnxgQYT5W3B|5t3e!IOgVwJtEuCF-b7+5Uc|*eW2!dF9C}wjW<?4EDWgLC5pl$3L+t{BfN_p@~~74fQq`WaOchn#c|v5uVIKd+fs!F%xRj2Dnx8K0n2qcp7T0pQ;G)@$D5}-7r9`B2gD&dLmX`H+#&x1X-|%htHp{&IXHAkQT<I`aWo+Sg@dx{#ca-@B|zQ~7>dIctnY;OZgR2>)|K_<lSu#0d>c0h)KBBq6T+;Gm%RDfQHp^vtLyI~<4WxfB$hh#*X@|mR;vU#q%<3;bmgj*-UB=kR(1di4R~iQ)9+hK6Di8YXtiMiNF;1h5}iPkcEwE)Hd2&ni!BsuyJbeKGAo{@(|Ro3s)*}lmo&)OizFu!>}E<qD6;QbjV}dS5WWPG>F(zuf%~L|y)aSCOCa$;M1%p|5Tgb}R<swOES3PmIAZH^tRS{fEVPk>Cr%`1u8KPKP+<|;A;Ed%aVXEOKCy{H9Z)-RmhSzH`D&F7OQ1jzP;g1Q5TCA_&wD3MB`Bds=pK$6qRB>|BJIO6`LVT@p>fCo-b(&pR8z_$mmq@-#<Wr4)4#Ki<IN_Y)y8{Sg&At+-6)d@yz-xS8(N_dBa-uNzn#|wLD)?DcmoCQSy`nB(n*z_A}dIU&w;lYND5BkaxcmcEqFmI=wfMTck!rpS%Z*YjT|5TSL3ZRL<*0#bUllqr*g4cv!wS{$+V`>JQ-Dij4`H7aMm`*CUnHYvE86NOAgHywkcqI?2)LR8G&U1U)bR8ywgJHgVC;S+~GXk+ka`!XAha~6)9QR5I9%LdKOJ1TQ6PekOGr9=$iA7?sDH%sDs9f?Q+ME=QmNE8aSCwCz~3`GW8fvsw@$@!ZUOs`+!6bs;xGvkw^wv78kcp$Ju;KOOsKisCtl_A`OBwG$R3GO->LoP*i))5YyV8u9dX{1&AEp`a6VzF_2TA)q!nS)wVJ2c*S%ehl@0nakMIgAo{w<!#6{MDBnDzTDx!|Md97AhAh4+JHhmjdGyLiF+8u~nnQ+4ImH;=A(J%iM)r`|PZ)Y-*p{UU&lqVCiBpE;!;h}kRzZd$fVP&7r&HK?gjX-9)9nLWRu*`}#Wk{l?c*An4_A8W_=Ed01ZHkQFB|Pv%t+t4tQ^B%IZ<Bn0Cteu&=AGyqW75G_^A8bb_)g~@AY+19Z`QH&=V`Mlmqrlam+>c`5J3CI`oIG(A?XK*<5*JGu_J*P$4OPyGFyfwfz_MF+k_7-y*cenu`}yG+OB9$z*lC6_!7-A(7vZ!Tf(cJY|6Pt@<3~_)BLEIlib*oQ?4##wI7~UkPg1oJ%YXbt0Hk7*-d48GJ+tiFdKB2%#S<l7eh~j~gpS;kOy)j@*z4D<%$!!7C#$Ebw>kz!#1=pD!C)_E!v0%^J_HDWo6qR9}XPEXmpv^VH7|Ex%h=R0}zP<qe61t>vBoJ{Hk+b5eeDiYz^tn5<Z`AbE>&aUu?l-RG6v%L6hb<qgg*U#7G|mb9188G$T(R}}nX^NMFvIUq<cli{S;d@;UaA)u8G^sOp<VtG>AKQTZaa*9$)|IN)cvGc3XcklM=8p<H~*ko}DE?|Srdt=gTu(YQ{AF=_55gU)#qWU~V(W#~MhG^V_(fV8=_D(uogd3?55<^|<q0qmtuxd8oC7IJ&1m^)!0MeO1H~?8jXoTxc+Zq_do}<g7lt2Z2q4jjK4NYqJfRlLHEvg$80*I+nsueriTrow4Q}JSTaS4E{<vOt(QHmb0WFZ($xE3IfF@tJ|h6I8%@AKM#v)#6SwC`X{m#gm>fO|_n#6#?EUWhJ6^iE3n5k5j7-+oF!n4YQD?Vs5Okkm;D%h9eUECDyunz`f1k}#usxUI@ZLs|@3ovbxHO$EFDkpzgsx!#`(z&1uUH>&f!H*c3Ej$ap<PR>Ci>KC^f`8zW37l35DstUXl@28-aT79CT&;}q*m_S8n-;-vF$~@#BZ7>hAXc-cp^>Y>sktyBQf`;tCf)pd-f+MH{@kEX2-EYrS1O)N*NTJh@d*>A*+V$a$HN3tzU68l)_98=DbF))o9D~JhVnMDVL*0ZEBR~@;zr8_%s=*7uot`8{OFoqh73i+}@(UN7>WW7dWnt2qS5NgIOa+YwJVyb8t`dHu)Raiug1JDu11(hrbA!-ldWz~YM>X8A@J67c!;bV}YM`}EF;;`d`HxX-T1M7^6oBqY0m^|H%A<g;e)<>3pFjqbQxJhjCGIy8-D-#yK*F)T?RS8tyI?;3<46*hRU^tXEKQRjV+!*ws<ss3%Z6?ZNl@PBZZdbxvLPE7QJ59m1g}BWV`3II8T<^A*2X{~m_{}S&P5-PBFC-!5RRQkknwXSAQEPUxVc|W0<nQKfvA!hf9Z-hl)9h=osj?AEv{sWOT)TN21j(p);3T&EI`Fpz#%;4oh1z(Az>ozJpxLLg`ehu!(QbGU4vYBK3>Apuc7Z73~agN|8I2f+m5hd7mYj`-)LG1=b9D2QBz@fF|)z(1I1B0_97eu*Xmk1aJt|wk|KNnX>cv9J|aT6ah?+E^fJMwYuA%qck@T~>I)^|c#F8K*XAcU{}c-ubuU#Fp-Fj%DCW(8pHfQ94BGE>Q<msVQ&6|2q}+YjFVASCKhjMqEx<(|W^mA4lGGObwsE)e4BWsXAPkntwv)sboKI%|gTn0sHV4<B0&@NH>2M(R?<len;ui?0y%d_zO6`8DOt1pL{@8?l>-Nbvpu@qxCz?gOtxs~UZX%=j+QQGqlyEG}N&sQN*?Koi4)HHh3}KZj5Ei5(-Nx#AWS;K^(J3nPH(*@3`moetjr?J`NbOOxxVADmK*&qV#$46uKwA~`CJe2Gwx&1stn$ZPA5hnH4)T==J&#-aZEM6KK?gYC(F!ZQlM`BG>nEdt$3Uv~Qi<o;m=bTZ<7xG6$Bh#7Nf!1OaS=S+bo%#L*k6c?gW_s;@+6)^Dg8QwluET3dU|K*zZvR>)p?6jV!B-79SE{bQE6%0uvr|)4arQMrmlgd*0Jp-$C|g9KSLeM3%uiOhzM~BBW{(}WsV;FQB__q!%<EVw8%{KyqTxQs$efI0>7D2v}EvC$o+Z2?*@D+h_tr;NOmNNjr}Yz)||?tTyOI;2?66Ay;o4mmo^3}=oR1?J+l-u^FEmw2SYo0h_J{E1c)JJ5!&S;V0jqQ=M1V(aT1^7S_7b^1)RTb9tS&i1`<>(sy7YgYO3xK6v;pSO?H9rVGopM)JEr29(g<!pT$A+>kz0NnCnT$LL)+LF$?^TT%SK9{GU5spDSdL-*3M_r{e`(vK=W1qx)yX;XcZ{XWC8|vLi5{s7`qohJ#0u;}%=RcxKfeHq=Rp(qKP;>`sdodzWRhs#60qvUxe)cwnwKi|`<E)jJ&bh*nK?shK#%!8Q<MUt);iLP|+g0eUBTM4Cv9%I(hHBLMfoZDL$!|FS9p-cw1CNH7Z*5*1rvqoCmC+`I|L&*K`<3wu<pOa7b`H9RAQOweC+6MrZ@F1*31+CO&}p}EiW|Nf-W7WqdptZ9U&S@@1^_g>Q!*dq~A-aZ{J1vCH776~!q-q6MsppqxzxXAl6usEsE>yp$VD@_SltN7oR?1w0$TJ6e`S&c-YY>{oc$Pl+|2w0#iME>5ZGhS%Q`?&49*%?OGnqiCd#?-#eQg2_=7^QuFT!3FY&kNr$Kb(KelS%EaDyzJAzT=BVL|3#<XuZ{}-KeX5i{RH_Ak{5_WNHBYwZI_dJf?Nf!Rz7e?q?IAW?INT`VyNr;z;<H`(9$2C9y<s`(y3}kR?4ubhM`!{EYCeCPs;aVpPV#MI%;@2kWHTEM(o1it=?$W5f4^iAMnmDVAjbjV4zP6`cthzl#l*3HEQG%&QUP`D9X!gh2(p5rom#`u7EV)TAcf85Q&){%e*bRgw?E<v@O{@LSd_umRb#k;w9$BTf^0gzJ{b)vj_M=M{868iCLX@}VcCl-tWWlnT~CG78V66G6hCVF<IgpfCh}!yFF>Wb*(H7Ni&-b;{W=W4F%+MLcNDgTD(=G`umw&3LLt_)b}&YEW$OTZ0J1s4ll#ue81!GH8}8QML?4rK0rEBiX3$X>Ju&<3l8R4F@n(rb?+`nQFYuI7e2B@i-Z%tBy_rNyu|d2~;?tiwhqz^|VH^EX#|<*fYCwzRLJ&>sjH~=PdWsSwmY~k9#S&D_}5E4-fKbh=NlNy|Q#2L;j|#QW?xId@|jhA3j0B4xDiRLE=a%U3|uWkWiOrsV>}^0gsV32>?&kZVF3t+zPACqR4fE5074XB3gcf1GT&JAkFHsN#=t07;uNrUTYiFxYh(ymcyzgRIed(-M7SMpetq*(u#C-aXYdlImdZ`pmve2L7f-^hJVzKzqe<ajwTV4-AM9m7esJJQYl!?jJv#elt@@qJU!)HVr45^Qb1)WICx%+HL=$ja2nm)Z#)WNy$BAr)-DE)AdP^)&ssfu=0+Jr1l7(B!5Z8Mkqgx;4iQ1J<GDt$UT4p$dYFr!iB7;w)FDY-QV$B)l;gAH5;}*37Ux*w+nbbAzKS(k*C!Ox{9k6A3lGLAQ9&f*$TQeXBfKuMjFcmbvFFE)M1E4tQANXxWS)TEg5yozBJtz;rs8fhPP>{+-zNDzjs(JxxJw)<O{b*-%#`g?!9XklKG2}7<q-iqBnuv_<>-{WRgHo!DO3=27emUT?EBiSxJ?iGZ(z(w-ZJ{t=)TU6$S@NiN?^Oq4&ufPq*|H{*1UbsXLDt3-gKyNA_Ke3Q@@C4H%xy|#GQGcYSJ{}W-sU?@ghsqgt?j~UGf*N+Gvn!Zi*iqq_+8tLLk5=F&BXzl;6Z%0Y<w3_SR%|gyltt%x&4NoAYq`nF~!MSWC$~aad=Lsb#=?^hai?YYmrt*qG>|hDA3@@e}kR0Zj>CzxIQfX+{TaUpZ*~IeLu4ss95#)Bwt7n*T-6EWRWK-Dz8mT8Ff-yxPhV@b_`g<`brq4bV*(uYls_a^b@vm!?GvLwHa;>tE!6VJP(Evzy;%l|@fj_Q$=HI71A7W+eQvXmXxrZffBPHz;h9X8VQ38dgTtcoFQyk4b1T9SpZXO$q)H$=El{MM^DXaJ!OSl6u*G44{xQO!x(kP!|NsD|_?;2+jlONl|oO;&Pw{a;T{L3E&2kNA7yqVdtiql+58&WFkQhBpmn!X9kg=Bi@2o_wec>yte&hd=}Bw(eyjFzEe}!F5a1)6r1YloZaQcPv{C7({o6tmZ_JSQna9%GP#023PcREDe8i&H2_(UCjv%-4_@aXZy%*@An#>La&ke(80qaY72M+%92PsSr?&<u5sLSvL~VP2AmN3jI|MCUsEh^17DRV^fs5eLe_8u(Hop`LPY719POgO7&=Mq}d|_!-P1vsq>(PYz%^hA!;qHt@4`w^d>BUrNa*rfjxvsWOahO_lIXNcUC$6A)p8t!EZ_3tFTaklvE8;Z-#;jhTITC1ns}<yu_#*%RjhDkG&nhgg{Q#uZ(+7?aW606lkeI-tDv1>L$fgmmz+M8?!J=oSSrkQ{kkM@lqZ{&;SUfNE@*Bn|Znu+D1U>#(tu&Ooezy&dH9p~N4ip%&sXH<}SZw|f#hsQU(|I%Cer1NZ)7D{4*P*JG)U?84^+!l%iA${69^$n(+6eM*33>C%O5Wk~0TL2p8|lpSsvxe6c)}ET`=(GrH|uPSoiL^y?1t?sgDuTu-L}{uGj7qG^eWE!gB1Cce)5Ph0ot$1xP<K$uBZU`H)`01SnpUfi+wwuGf1(;R?6#*-eX-E+GC162X@0T;@f#r$uB|3K9HFuhtZcMNK-(qA2V#^G+JRkf@S~ap|o666(FZo)gKd#Xz_%IbhyFR91gF&xZSnUPuT|s?vF^xO`8ZOW=Gj0HK9+HRV&iWG`!XkO`e)P79}wWDw=Q7Yu@#a{1WBRe5j2h(Q(|9JrnfuSq*9P?)|<mAOF|CVG_IZJJF!j!u)K{c-<*QV;==$NqnIxPQ#v^oC#<jzW<wcs};9;thyQ{kc?k&ZnqrV9%jx_p#H*8Eg&(>8O`x{u>nJ6#!_OHxG1Tl$xOWBbO+3#`zrEGX-7K^D#u^8a)(5FgJ65)M#Sw3cZ17DNW)zrbLo|8sfefUtbmG0%_8rB$;Xem9vCML1-l)`iH)5C2x9;<AqgnFn^A5-q1%!Ey_kv)hph&WYSjc{Rh5PX!)m^9Mx>QBzR@VsHY1*)$M1qQYTw_GVTzEpct&gd;RFIipU@MdPiWy(UFCFkkdAtrpw#ZR4c#X$5^@uqPs>mj+b7hBteCPCr7KA|EB$GduXNo9I+a?jI2=pA0VE{-kJP(ALTai_R-zq3G2PB=GyhVX+&+Vhd$x009Mn}|s_LrdM@{Qp*z8z(l6jRL5;P)0Sp1)Ox@yW;N_s%?((Ds|v~AM*TFOY@z#Gu6$i#AqIvl<}(JLXeU~+>PM=AVzhMH@3F-v+JvNsFZ>>Vu5?EWT?Gwkx$IlTj|@}`W&Dw<O+n)(f+AwCqBm&KaAIsFU0DJ0-$Vg2(ajY5S6T$W*!GaDGSLa9Fk+Ja?Er(9V98iR^EzfL?l%~O-)KPQ*;`*GgS+Ckq?Z&DC<!M2_WEGjs{h+B%5r3Hjn9T*T=#fSi!qY7!M$$oXZ1p!zL$+R@wHPvOypO1Yi0QsHG4kk2&W#S@Xyn{=%&8NkYBGcBo1D!P5cU>E`HDUuX@(W=FXLWtu&MVy9_BO&DW^RA32O$%)p4&yeSXMrU&rU)+MwIDyEtDrD&`<_}$52(7R@@VXt}7IiJz5dv3|&Zq@~|kJ>JM#e9>n7xSEQx)oE&FBd1rznh#|klhz%e^O?JH2tU#kZi2riM*HEW37EsIx(#<d&`6^~a2hW6wUSBxU>crAleYpZNoB&t1jIdK74Y{enHr^nEKQpp+rty_X%2CQPSxgh^gXSAZC#3!@YaZfdEi>N~J73%|<g})Cwvi$Nn5$*z*dWP2^9IDgy`{qisgaRO%3K^6<0QWd5mbOrhX!qxV)S->van(9R?{6zKkmj}z(GgaW^-^nDDnTIN~A)&Fn4HZ7~WCMJ$TOXXg7qeid+ND5L*!if_=){v@p0V^ry&;IVJ!+dnbj{n7NjUlp_{u^;EBoz>xG#H5w66BC+aMMXe;XS|4t^1iYC_3a=UP4GKaoK?$XL+9rUT+Ez#7G}I=D3XOTcq68T4o9dNKTOrIjX%8Cy57OEgsPqDWOp-0zW=^T?@?eV!VZ5{{p`QUlb%Kig6>BQq;>=I5Wwj$egxNZB@EX>T&^7d8OUZ}^%H}@H*;!~{*<9i46xcom`?<AV&V*{_CoRsUD6MR?CO)u=1uZZ58386L@w*I#@Q+~LPv~#j9YK?TZs(W<1q%i3@0T|TVIv!NMMSRYllmCv96$`Zk>0OMjQp20_Y7k4V?@ee$DmtTsNLVb{)n3@8O=og$rsw6&^;~7i_2i&i8=a#gq5+#g^N1r0@-({5$&%~D~U*T(m&n9yy;=-m|F02cz2{)HL#vj+YC3W7AfcWvTRgWNxk(34?LHuV1vhBTna_d1*xE{p2zP$L#K>)horu`Iawk!78tDAr`^4u<bm^lPk8!?Nb4Rwd;(`2gf6hVzMnBLxBO3c4@v58HAQYSMZ)n0=O&uqZPZ)ByRPzVcnfqkXGZ~SyO65$?aWz`%W(QE4kys?yrNY&vY&!8Oa?7gU`1b!uO#Y82oV24!8l+3;RDksvS#AaCz`X@Q_rpYoxdON9d2oGZ`dPL>XgJg46FX8HXC~XW$V-x(8h^M6YuQt2_m->J=ZcSI5|B)!jnjy+-^oH03<ZXDHx}c7vVI@Yr3#AdTUd=S%m**0$ZsfLHcahEkqQB-+;7PG^a~)AAZD|jG!xVRvZ?;XNfi4Zc1kf|6<)(<(vhJysVfmibj{F;)eVE;6>-cl!X6gQ~iW1>2ngVdHU(D-k_$e;H}-A*D16nzENS?AoCqUS=J_{!T?dnE$T~+LvRq2yhjmjh_na0#UBs~6J||`1(Y6E3qui5Lvwp-dVD39teN!S!TjC<2PxWs)x<axERh6wS!aV4c6#<O?K0i4L26^A0|bT{<-&%x236m6(uUQk2p^AQOgpA2agSK!JVC^__#EegJ<99DY^UL;rE6mz1b|NnZ0FGoIwQVE^CxB3AQfjigK10za%hsUE?iUWuID?mvg3*^3~71`Hxp7o*B{bG2Q(>mHjM2$0S~6cR76R1-@JmQt-Om<Ol<HW97M4MqE1d2AnBnR7<vk5qq1%wE_EFfNc=1B6{Dv!_7znA4~aEt(7eDAjC62xBSKbOsjnvugZTB&b-jWk@%u2gbsj6~^SKxSvh*Oj=wfrT3&`%2L)EV+hQmIK9;}{8=PE0Eb2*ocGs6*zp(`g`^s<<zyR7rLLJH4nmPmhkZl~BjZ6(n_UvCl4D|U9AnI9`JKw5H9F?xV!4>`U)ixb{8q6CgXlweU1gd3U{zo%^#$OvvKV4b>Rb%;yLh7elQpa3u!Ud66bWdfnryfnQ_(}E;L=Eoi|{WqG3=R+ZpAi;qWymh*2Z+TTny+0~Ti&y8Q5~HlRAnOFqZxLIP9RefA=86JcX?(55g*<RbAxcd?B4R%P8KgL?DuB#c)dr*KTll>-+)z3$kpwIrdehMYzV~gJM7G4JW$tv$M`RjgN9LS{+tN6OlPcY(9G=KsGl_a=5j_&2W=dNR@cd5}vcfPeW%E=^&P6+{=SNjFW`dh$&>Wo?MV8h?{KO|g&EceqL(T)a7>Mu*=_xU)0T<K@m5}Vj-BiKWnCyRo1#x7Pi(wH{8CX6x`i!@J70yx>qi7c``{wm(A>tJyR*^oMDyH#9jo6Lm;z)TN?9+Nwmsds^@pa*&vg9nc`{nLdd#+?~nzEoqkRA4o8CSZEoX3Q?Sd}A#PT~;#{&NWDE6XF0tQWx~7~Y7T2n_j!e-a`ah6tJ&4Icu6CjfqXW*5CCZ$*7Llj417=hUJGIy<G18c-gC#e$Uk+1n6lc#REQe%i=0H=xt5Td@N@ejB(2xuw<16&wIWDfei_0s>$h56avhvx}3`QGwb;_=@nThfuIk_uLuZN5GYWcD<}oKU+RQ3X6QCB`L@1;26a{{j4eT=<NGgh*S^t>JQ0XI~Xe}etmd}7jYUVdezcCdT%z^rPmsgr96#X!8}po%G-FowI*3(f}z_o`ol5giKBLkhq<`@oi69Rs>=t0=}}Wy$2is~d+7xbA|Rga@ocAUH?T}p5g@K;WwClxxUMT4urDX=JPMt2<%O*!0bY%QBsmIZi^|U+R0frSXPN@X4TEP11}VrZCBlT{&ey4A0fPX!)#IfCCV$!ai>2CO21wua8Nb@uCTAR#5vEj&#S)3+>BP-QYb@BVshgx|<3wosWR}bD)e@q+t+7aGTX02k970{HHay4Z5&rQ_YYR^8?4)Ha9_w7>_E8TH+acQ!-_U^?vKdZObUvUuje=;*VSw>Cwe)KCixki@xkd#nRPio>SPmKSj8oZ={TvR^gQ*P<Qi-S@dm;7>LRUi;E>kL)p8>H{y`nKIKZJ|9Z9T}8O@tI7PLWX9GB>I|RjUl<wF1^H)i=1}>)b!xRaV!h6&tX8c6-+or4?0coJ)QlmsCiz&C?Hp?ZRcDajnlEQo#bMASbZOw4eHiKO_ofArTdO9M!J)iQQq}wF?ICisvgnCl!>Yqo@@SgWXvF`9p?H^n%3WmPv}Aa#G1R&V?Z5_Ea_>rCHH+r(zaa_fU~tiv+Ro0hwSt0}0!b*~QTwpm=wY6tCQlWmHdr77Z0-dY=ar-2GGq+f~L&d%WA73u){;nV6Drh`>iaSe$`Es@PoN0xJg}36nej<_r?6zkab4g}>%ne4Q#s9)K5*>Ia6s8Lu^BMG-|?-d?53iEx5gggm!pP+!vK%U8baqw_?Z$_8iFMX^vywXJ!wyT*9r&lJV<qXZPRnFVCn+YxNsL-G^;-3`El2jb%RM#QT`i|AL#FP?#7T#tiYrm>1k*<dwbfogYC91-Hh4qoa7a+Qw-iQ06aYlKu?+!S60x_f_-V2mmHB-V(GUy|8Ba!|0Au4A=f;3{EO$ibo{7Q|596~iH^U){6;*7d;qMjqdq&*{5(uL*8Vv31lLsR#4r%HuUX(j5*`dfBJIaPR*VOBW_-CYjJzuFj3vO;^sn$!&V#vzMW`SdNLNlU5@gueE;WCS_c7;Bjx~Ik@VPoKhD!gXtnyG3+N!L@W_l&SRKPChBeD3(kkB2_q!#UI`Ne!PCjabr+`r`M{Rw1o!}4uzt-FYSh_R?Dz6vWn-q!{u#A9jA#)T`a(4#SprSVm(Cwf-}FT3a#d`lS`X5Wk(Jp$zQy7HYyY@T6B(h!v#LugK`jr}KIPqzrk_~Wkb!|M)SIC1#qdD0L?v8dbsUzUF8#bpgVceRL``4}u82?p_Adk(<N>lqP8y<r9<)+!cfWb2N+z$yqbXu%QssU;4scknqKx;23GQU|QsJ^6M^T2H6M&5our_uuoVb<@8Z-(0@3G_j^pG+m4y`G~Q<W&9kTap}#0D#*D%?zI%-GUlqv@j5hah_A?a~F9PSfq_MFcCQ?x_SV!3$!a&qS67hCv|+Qb2PP4<(fq{k+gEbPN=D8h-<-kI2U#73*vV$FcYD_6x`|tBJb@kZzgx8KDkk1t+U)6Wm|iKu!_v&BZ`DrGxRlHh27i*U@DLd<F3QbIDvy^<s>SQV|YRaI7xr)zKND0~kS|t^v|pp&U2OIt*y~sft@dKrl1gn&i)<Y?LyM?sDO<iMtTBHFVj<=eSgwwOd71K5gRLqADJ5Y+*Wvn>ZTM!#CjLTXfF99p}b!zHHRW1#mb3@AS;yO!ZVt{2aalDBBP<&!)VkqVTRANlzIkQC;_Li$wfUogpQD|4-5179ao}u1dlM-MK=r+~uQ%i;P_u{m}z^X~?DGiosMGa`sy{<jS?!;O7!%(1GF0B;$85BeDR+&k5yg7ee^fOWvDGcUird?;UEEpIFN?vlfT@B;*;d19G4{{mb-g(gYc0+m6%k!D)%{2Wcn4Ba=gRmdgkt$~{Qs2%CCiQ`#3`-_>fMr%{A22pV=y=HjSJFb5?yP>uY)Ts_>CML6aFIzBW6KWE>g`wTK!AtC#Gehr?Ec7doYLqKIPr0nbJz4|c!&!G__p_o#K^DaA9GBPD-``ng_MCTZ;>p(gk%aej!cm#0=^sy`@Vm+Bl^)oN|^P`LNfrztE0B@OOzOUNV8K^@cNj2eROf80zfO=5!iOe8kZX<Ug{oD9U4oo12j?<>aJ`h+tX-So#wsJuTdRoo44OH_SLJCo5HV9LzL7m4J(YTR{YIIe7(I>5owb5TrRLlotSrYkhO^S$6ZL6Bf^ZhWqz5tS*hhWyS#by7B^LX(m7&^HruaNTfb%T5C@H4Wiv7aOYW}{<Y`T5eYWg)m3cS->Sg?tETL9)oC83la6{Q-kk-OZ?>u4;KJ4~GAA(0)0#I9ko$sh})R1(dhTYO^<S<emy3p5S_ki!+5y#1m6teT)P&>A}mamZ%m=;y6`)4c{O{ifVR0Dnz3VUw8=pdg2bXt`TQ>+!nO(@V0I9gzVrF3k<AfPN^43!iJiO@r%?=<shs?p%7_rHcpU0Vi?qMwO+aVpg&rH1GsL~ggb{?U^Dk)Y$X`YB4jl1v_d?JA8e5@Y!o(06<trvZ<shNSH_kKqX0@xuCdNYDb^rvP!If$YPdzvY?xuCrILmqMev0$4N*cMpTR|Io?T_pG~&U?o5NE$m<osOIujNx_ox!B;T39DhO2v7-TW?7TEYpC;>{Yb0qGc>A90vsUd2~FVA~jk+bB&gh(^i)bw;H|1U&AYv0;Bq&<PCG%6YXj>nMSnmzVpX6J}*@$cTN6Va(l}()`C<_=o}Hrh_o|NVHL9&Cz9fX^6dX*DL*Z#h9)kH>CS@BpmAox@2tFklWP8+-DrQaSb)W=*UDaJ$7`bEypc^LY!11X6=?%tx{%!;a9D1$D;y=$mbVOQEd3;1S(dF*Ig)ppSbi^(hxW!pKt6ay^j}{Pi3L+%1?738CPN<k*H`$AN0z@aBMga<lt&-(I~~PE_<DdQruLb54lt1P1)hZ%tmMp$@C!<5s&k6MUBeH3VjCQlVIs^3Kn{$$4g0LzGO(rmOE74^M%%TU!BR4-1xqV{C9{Gdst$H(8rD5G;))~ye`Fq@NWo#o&pan-~GdR_b=Ks_MV8oIj|<2Iy<Ji1wGS;tUHUxOA_Y}yzzmvqDjKZevS`6j3)9Bi}uVm>6>uC&0b`^096fQ)KhsTXj`6aN$06V`+Z~vJ#79k`ymkON&_h`8<aS^Uu=d1z@lN~vU93jjV{QLP0RLodzNIXyDhur>cZFlGM37yyQn)L*gD%1^4O3clyb(`@}e7J%_={Od_K`ns4!ihRVLqBY7Um$>a5|9%UA{M4<OK|E9edSyuv$Hiau~4)Vpvo=;DS!Ou<YK65eoRpatWfl+t?+ru@EO2kTgUbT3%&4ox>El9z2yPJ??3W3H@J$@ukraq(lrQi7NYrYf?c!25kRvkLGGiJ6pm%RXihTutqGD5Dt<O2>|Qd8+K5a$JN|b{HvjY_||S5UCe``MciyRS|vEcTE2l9yFK&7viYk)ufu+t3kotFI}C!Qual9dVX75Z0<CDbFdn{Z@h<5ar`@ftOZ|u&4DNdY&TPkOL+2fhxbW`c%m$?#|5{W2Ixyqd~0@+R4yO6!SD43D@`f(f3yfs<v@u>IcY)!cvqJO=iD+^-wE-FI3<#V)!q|SvQ~*N!_e3U@}2B@b(Q!xY)1O#CMFb12w~DqWg<Kdma?E%5e2`DDO)vx=39j~2vHZPLXG%NKZ8Yrqb>hhOD%Ld?`_l>vB2GG@3IalKa8QQ@jW%fU?z`fV@;%AyA2mphe}kY4Jer7fFf~k->9kf9|nO^Cu%5|$JzbUl~1(xLPLV;Q$Tdy+;!aS+8{C5pulA2AF(Vkk=v&jf33$B5OB6H$(L{*d6&?u+|m9!G)bDQ;>Z(ey6N8f_Y1I6BSO&sw`SpkA|ok6LouTww}~#t6zO;Gzm*V(@~s?c&s0uARK#wH+$ss>CB~D#?1DSxZ}>n94C-Ss=y3(v|L31(Qwqx$@h+a00!1X>%L#4Ha^AgQe$^B44g@HJ`C;Tur>bL0>K)C2hvrOwtxL3to|ZdSL2;=RJ1wW=N6smubeKA83Lc6@M1-PLu~_1TqIw<*2bX{xqnxSFu)+as-cdUiqK&@lPgn;s+}iAuq`K*sRjkqfgAdMumXlRBvzG)kwmJ;olhxZSG4%rA;ov*<G^Tk+e{8eV69Q`I($u%1g9lGzDO8v5MkP3D=&bKE0cWhSuAz)c60B#5y|^LASprP1NA6&Td_xN?79i`i>xUM6hq1h@{Wlx0inun5eQ!~;Az^M|pto`bT8tCrPa!eIT08cY<4p@A<7gIWVUFTVyvH4Q6d%7+(o$Z=QgrZs$;zSwUPSRh7YYHzJGMSM($5M`1lhn$(Nxb%zl@&?m;9Yc#IuA6ijpHoK4tIzMVkn|`3Cro!R#v)O{_XhU~igrJrU_07)L`Pa}pv=-P#qmDxt;a)|<vn3cM0RHlsM&>6@cPh9Ekv9~zp_%ZM*XE}(d(KXe6Enj_Ir{D^_5JmbjM!wI#2zY6TI_jOU5e@vFlCc$#}K;B>;N&<d0!R)+-qb+jpZkntMag|>8q*s(G6C;Cce&KNQLlMgyc-(UC-VrU?1LGmtltzpd@dsXX#iP9Fn=BJnGer>{U(3X7^3hd+2X6b&!EQ!wVu&ddV6UnsdKWEfFLq4eiLVwFw{(Ep@DoxkE|HJ-q#p%$AH@GBpDF)ZX6G7IET=-v*Ydt-U2wToOf5>p>a9~I;BL;O{l+jGvXN~<@r{~QeM$x-U+`U?O%qXI>Qb(21vDmayI)nL$}14QYJ~_=UnRfx#$0X6890M5XFoL?SWEL4#2rE(IZcA4yj0d0lPUGWlQ+9OX`{UnruDI-pz+sNVIfJK=X<6gQ;C48{N53Z9Oh83TfM9dasA5z9A!KcaJP2Br=iXS$SkFeellvDf1qe)%Gs|iG7wb<bSR<;v-K*LKs(8V^`wIy{+4|(A2QIvlnJKZKvd`|(59hG8d+{aXo=&`7)w$>1v+k7O~T!0yQ1b1!xP>W@(ycgYl)C^>v=nwMi&PRW~hQ)iuA%@;OMHnfj#AI(d)-r1kjMHK&pxq9A`(;P!@8C*42538{6zrO!id2_~U5oWt|z0lPs8Bgo5RkDJ$F&sE<0D#>ufg$HY>6iFj7?i3@`ORlyz`ag~N<o~RPd20>d%FwzhYwvvG{nUr}~GKtCSo>(+qL{UCpg#f<-o_rQn;x9rdD|Ll3ke?^|h{2lV_^|E6Sub!gLEeZ)Fe3Tv&ScO_y^LaW2#)tBQ4bHtGrIO{mSKn{7=Q4?9nM(6)P3sh%kbTA1PmJ1&!nik{*(|}0DuIvyB?Upgfzezqcpx?CUR#{sDznHtC&yXE>s~DBNCGas6}HpSKr-*30z&_u#<29QbTqQXtXeBK8KSl;QvJ`PV7>ha(L)}Ljr(5)j(9tQ|oo=oQL>dhQStqlJ;j(a1SL<7j1rgCcRRcNuDu90rvxaD!mhMN97tuzx!ftCikk>*nA_jnh-%PtU*;48poxEMpR+amB!X8_Q$1Ll@RLJNr~K}X1K5ArHCQiQT3TT#dBjJk9Bb#6gHAX>&qOp3;z22{_Np2X(SY0gLKzKvnjDK+cn)-VMd(MPeUJFfkgENWNEEcy}Mz#VM6A(98}|+f7{T8lb!sE8pAAb1??~V7+v9{{HXpA?gX@aRd<6%pybs4lc$Cwfl821Qd@-o<nUd*QtyNOnlkbAs;O*H6H<c+Z^g&Jx54nhfN0$=vrQn7WU~*3vEBT4U=lRA&gHjaqfyiT{f(q!hr*5HZ@dGnSHQ7NxCA4t2VUsMk{}KuxT~0VMcMb?vL9^~S%)pSW(x^D@ze^MORx#hC*>0%0*GKj#gFdtt<nTQ=-j3@9D|#Zj$;DKMWlB|<=BP_@l#lQmk;uoX$_$%-2au%#M{u9r~KMx#jW*Q(T&%IuVp*=l28x8%x0;0ncF~U@>ttmjJB5Upxfly?Ix0DtI)5?wJ9b`b&lztt-W1E`*}r}7e1UIkYfjR2bxuQ*J)*q@>;EOd*KDx*cG`>%S}%r)WcN1=ch6|<O*^0eCX6*LO(xVfQ|&UDq<D$!RxLH6<!webs(5TpMu2bJ}i3M`Jge>$CJvkvm!W~4|D;9OrI9+*DItuJ<WY-x9K<c7XezqNzO+3P9&gPloQZR;-niy5`JrIY5W9U1JxJ|syMgnyCIEg!aW6|glm0~C^$MDNMl(OsQqjYcfu?C6zM5cDHU6z6q%R7M4f+uRNY*~R)QtU6&P3ua+<AP%=sk-(S{Cu>Ew#oD5MoP9Q75_SLi2ca#XHp|Brho@OzBlbcTsY8Qtf?cZi$=xbNvhW94sqR`=xQG|YhQ$QbEb{@r3drvo7pTx@w$B<p;5Xw3;y6~*v(VK<T&4e}x4gZ_&%iD7FAU~#!q?_CE2J01)~aXuf5=`{4*ua}hVl+aA#C3hFnT&lNwFR-FDk;G>^em1}XQ!9;mfQ_zenU<g;VQr!*r_VCjZcr+x8hiGV2`sUpqc8`pdN49wbPvVb0ReNxqA>v}Oj!BgRXt5$NQ~D8w3ej+idcE94o@hjHd6cup1GPHzN+JT<%kR(;5U`j5Y;c}(y6MgWO`G+THmPV+u6j^pDcVI=!qi#B+U}8Y-qB^&yNQ-c&mKI3?i7K=4Snsm+zTr)*M{nu(KPqMP{GkfWqoSxo>WbHAU6poaq^$Ft~j<xM<Y^i``M0c*dEEZ-=yq;=p>K{!J7n)Yymq2<}<pB&_jETo{)r@gNV*um+9u`m*LGLNVV&9c_-NH%`CW5kIy=dtW^0p8*YpQ*S?Qzeoe<zD|;eF!JK%AzU0aT4%n#hAI#Wa+x;<pTx|@5|A!>FE&w0ENTD6D}fo6a86rgJN}0V;yjqK-)-0tfDL)7G7f4XZqPcB*rZ|-1e>X|=Ufw0YJ}-5)kEX(g+Oin<biYC>+YlvyP)t;iku^@XJ(!z#?cSj>36&~KT)<gEf>LvLF}xT*G}0uUo8+oDA!myD^qwdw^dDZQ-%r-obYOrVGABQ6*?|fBj3;**XtK_6CYq3O?l}!CrL8TWgf$-Al8g}V+g=NCSzvI=;RY~b(Zpg2j65HF&3;5sX3yjLD26|+9o8TX<^5gdd5Z~pv_Pwq!5-Q@9eBwy`s`aL)JCMTU6<;!~$b@f0sI*zx4Myh@!6Xn+SL1jhIkrcx5doxJzhtA4x)T+H$}y?C7Q|tz^W<<Q%lRC|kKujCQ%YKtY{sdXGHWm0P^J+t%cEx&lywiS}b+C!O#FY~xBi0-VIS8^|5?oa#xgxbo_#-W`WC+tTVso~I1pTmOcs_~u{MB6&?{FK24yg^sRd+QJLAWMX90PjkcRZzqm1+-T549CMC@OvdQE(#f=H)yDh+1nd01SO)0DM*h$J4<lo1cQYCqdJ-P3Oci8IYqtCMHY&#^MM9WD6j>}~)<^z4wZN8OgQ){cvo;zEIQsqHBtc!-Oh2ejS?Q+e9F4qRIGKe5#-boB8sPdWfoI2xW`j^OQF0L+0cx$aNr%RzPuhcJGc9$%h`@5(Y;(I}Z(}15?Ed-qkqRC2^iZ$i9Fwny=*6VBpfK`yf=K@)KpTE_M}y_7WYgmnYK}o>C4L25Sm^Jp*6=z{;H?nu@S|DIzJ!hwvw=HlV;)rR1z{2`;`4fLHhxG7*BGKj6lesdQg$U%jkhncP^o6^6tRP#|2siP4ZJW*#f3^EwUh3e)9GVqx*eb<ZPD`CY)@F*vPp0lHqe7M%6U^YA-XdX;5d}0kdduK&jZU}or#JQuezJ-GT?}lqRKCLx5ndUqYXN9N4TJ=6vkJ}Ed=v|xX&e)&wU1diR28K2}ObPovkVCqY?rNABH3kD7t#In9NQs*7`jZ>{5sUQwPfOx9a$|7cE#M*_uetAM{QPK)m5;yd1Rva%5we^59aJ#11_&y($yS+lQptue!r=qz1|d-0RC^Z2v?-KE8bNsu9A;y^&a4w`$56@&7=H6TQ#IJH*Vz^38=r%7^bw@|Wzara8rV%`Of_9aJ*x1yi$=SWVTlUlpRl3BD5}esI&x+SpK|woCZRD5a^9bQ!2B3q*A+{HF_0T_XY|Ad<O9hX8jx>A{8!p4Om}1$G`m%;hm&cM9xI*mvAeBtDCBC;6x=BkhM)p?H!<)KU^$=An>_jWD3{C65#qk&}tV{qF@ru7I(~mij1Vp<C{9l|_{Y7Iif1sq8E9y8t`4o9S9hKCg{kjVT8apU->pMz)tJo}sv~dZ?$HKPFqbI-~$-)MXHu6~5_$P-WONg4ETtC>IIE9n?6e<V|~b4}w4nu*LZVHi9Tutg(?L>eC>H>`p2@F1vdbVV}MPCUMh6fiMGHG%r-7hS)UJ8zxJ~;48xq+h&RINbt~Fy`q8R5Zg^4u-xa{zqDKs55)p()gSX<C(%+Y#A6k(GQmadT|jJ^2?1!sFP^I;9*9ta@P{pN#}BU#rXf`RZsS8phpq}{tm)p>de~W!l`2Z2K+YeKz83y#cYp-vN2-oUBk1d{*Otl?fZNufLY={nbV%XAyCX2jgY*qgmwn|#J|e(vmw@qIYcOCDIq*&$2vV6cm%5lKVN!`iqf*}_$29R65IU^1F9(PoG0V7aBKu?$^?8|w0$rJHlK`4~_|~}^@NI_|eUdh>%gv8TWq}wvCa4%I-|y9<Q+YfE(bLs~Ycx?CgL-N!6w?!2*3s@tEBz7QXJkHqk?lRiGggI&XUyNHUE>uHg|HTOW!JTmveFK2mDb4J`FnSkr9X8Dnmw1uj-fbWHfU`lOF-0dmIK!e`@EDuS08w3o>zcS5gm~xuNT3_*0?^agAvTP1!w~Eg$u_9w9ScsdAjfcYhgnWa=uqn#Fh90s3E7`X&xxXXGNMkK9WYb=gLhzO?hb|Q0J*-X$A*EQO+fI!KDZDqq}2a4+)CKhXXv?eQ|4L;0`jvw;J(t2I&QTK?|v@WH4Q=a89%X^rPCW=J_pf065Dhxlh*)WNRb*w9CcdBQ^(A-oZ_TNg|bk!KLW?6j9C6qGWeh3;2N+fewl~rg!B+x@5RFXvvP(*L0_vW?x863;d+^<00?~F5Daj4!Ed#DxHEW#9xb)ZH5F^Hs|u*yxc4UZzbFUho~t3plKIZ55(sBH+1oN%&>5<2c}BGYpGc_!G$G_3_SIZfo2nUJE!;`0YX6IiPtx1Vr7~Tlv5Vs3ljwP_6<KC4dhFTt37TLx#}=QX%60~YA1jy?(cKkJd<Pq#OWK)kn}_mD*nRig$A^CcuEdIXL49dY7Rj+LJn$Bqegste-wdkR1xr_!y+)#(vx3cLfpzEu?@G&4G-*N2^{dGFgc?3Fk?Zj$R_ziK0}N{byns>{4>Gr82AXF>rPntru3&A+<8SbF_UTm0cu%g0XQlfVlDhc8X{iE*4nrS0+HWX;;GdANlix`F7UKH;8oR9Mk+e_vx`ZHkwYfvkO3eZ;oWZ{IGZ?@6*>{DG<Y#pISZ)=`l8wy<{~H%!lGNF!6Xq4eW&MwzmF;s!Ju|KnEgoYAF}fx8nJ44U{-7kl*@;F|9>cl@PG@oDD+3N^0U=C$z*}$cc&Jq5dsKE9SA)z${EUqb8Heo#Mp`q&U@XOV2>;}{aHvp4sSXFF?WvvRB!*^X&VEXbrC^W#o4r35ohWu7>J9K4Qk8*L!iG<MW+BbpJ&FbfE_tTE`xB2p;mi|VuXMZ3Q6)QFSIEXN|;X86->ix4a@EfbC`zyKPf0enLa_$L1xg0Eo{{`f%uzJXO6x_o`cFPUkO8#E^cNS^=D}YT~Jp!+16KA5Mm)BGB7ZE=nO+P4ttKQD+-X68XTdwn%;_XhE5AxjiBCuDa5YLg@N!)L#0{tn6jmGIw0VdH=U?*+BeFki(wD*R2L9}mO$5^_FrET*&?Q6K}*!M1#5PrZ^{V*w$(~Af{QO4nx#`!HAd22GVhQW|0x2%0_a#oS%dNwCD8}`N?saX*il4VFk`a5lCAOM^~b(duq(EOcwF5EwF85jJ0pgZf*sonq;%@k|B9OiSQmJm_BPnljM;0t7=GenyY`!RmXAU4<X8aWhA!tM#m=B^-_)>_ILCdiq>FlOK@rK6X23+e@Ch3m8c1Ih=x@-WK}vZv%{PDKmPuxCgBFPk&!{o3M+YX~AHP(JrOiYd$*<`Y*E2oKHpV4XA|ji6Oi3@S7-UwIg*|zd4df3;rGF|ghz@0BB14%AX3_`_?Ijk;#3Pu*t<riUU`-Ii#Oa=#(Xq=VaVk+P!=r;^440CUWpGtWtTvq;RfaorjGw7RRcOQ#Y3np;h+$Yr#dseuC|0OdFx6`@!?(gYzZfwW@(+y(RA63cfG?56TmVRN^p)M~c%x-vhXgiWt#OV|0xE5>DXVVh&KS%A9>-9hnNtmcPs!@^pR4fWJ_M{Dy8C$o^_(hpMgjNY7n0KicM-TZ{qd^}lfgijkEqv%4G>nxI-7R|eim}HSCp69e8tu!#}A_75?z8fATuFC+@`BQ@&qLU>@K)6FUMR7jcb=eV%jW|k{c_0J5mq%($<cR78ScVTL*{q#8Ccj|1W}vCA~hDf(z~Uf$>mI|8m{VLT|Gmn#oPES<|+kkJXYBWRbVI&Nj{4qL%c!?<Y;qk7*i_#tqFweq=3Sf}5FOWeL35{^!5lFoU3{_cHPFw+ogY5{cIE(OL$n3mk+Zfpn_Dop9TXZD@%kI8uiKNGIufTi@s&sMZ#$IW9`KdeVNda}5k%P7siI8WCg-+R+uOrxKP)cPs_Kk>u@_Ks1L!y;E8!@_^cMxtoBJ0L^Hec;I2y;L54_cgi}~ZU-;73I4gpN8$J3uBl$G{1Ta_M-EsK+D~&oGKu`;25Ah-ft~xc7*v960|B<WnEhR*EW~DO`WDXS(Y5(TdIXg=DeKF7!;=W(k6H7F;DpA7m`bvVN5FE7k-aY`zZ@exmJ+QM%27$FG5o=m8|q1Qg@Z&N?dj>Y#-k=&dyEL{mzW}UdVkp-7n22S=d;+|lCuzTJS4qi<cL~--d}XtZ3GCKsH{&$Wn6<d--3ixHcpKHs`AU<Nl@5G=ZGN^+`RJL5>bXWC^fkR$NTIftGX4Uo=e~m93gz&tC-R#ll_{QGiAeHj<Szy42Z;5NKN3cECrfFhRt*9H`U2~TZ*90&hf47QV@_};REj%=?(RNcf}JycN2a4LHs9(6@;4lE@|Fvo#^#mJy94p(54)ftZ6;vyGSbYqF}R^uM@sQDvGHPcM`y{xDl*=R!tB7s+Qki-!hF)A&!Jkr^7UxT=yGKQ<L5oT4SmNV(836Gjs&ELwF!XKG$F^N;{<)Za%UP;Y~KRNK|#n6xM!}j)>NLNgPf*mtZ#({^sK1wf{LtZ}5ABc>zDD1AEHh1!<V;dtf-S_vQCl@lZQ;{L8k^`9zAJ1aH@hV#Rihf`qjVI@G$5#d^1@1~9;l5i2Ee2BCb*BLuv^ZzsKa@VA`7sA2v)^%}Py%PWxg+=r{QC=Og11%3!Rs_6PzrKS46x86M8JYoa!rK$rSnq1cxPTCS^JXO1sqV=Dst(B9%lW;efxlSLxeh5XS()7t$jDVvX4yM1`@V^E6s#8d?lx>&#WoWBOb}M%3Mx&GFpeT>m;U^bq#zMgAIGq>!wwQqErQ0CGBZRx>Gz;}XjbpNcGr*V%DCMB=((Om#RyrYKhLrP7sN}+|Dgj}1%%cLJ#>ao{MbYtUm|Jcj?8Kj{n?CbJR7i=sv+X)d=hbisR-EAlm?r<Tc8X41Hi7{dJb93|^W1S27UONFoKF4^{S*f;d#alHQdF*B3j!#BS*3>dW^KqSaA_aK>(Yzli&@BB4a`_xS4C#Uy<h4}{esGHGl_{INP0z*<F_UhIwW_Bjw~z`h>}Nm!u&ofI$JRTReG<FDQRwiDy7d1QAFkEYXCyMegWN&a_9ORW3!r9x&EOAVt?j9dZwmR059;~hP;lV7jJJS!a8LGr{cuU#MI=UDiALkW+i#JzyrdohdHr{NChY;m9Y-tnD>kOg#XqZ7xJ5<_1~;m2A1$@Fr9+1YnWJNRS7hK1b!?k80_HR;1O6GtPePK5XCBBWXQ8%L4-D|Kl6SP=m-m<PlLr%kewd_K|u7O)3;ZmMIuIECwJ2%+QReC*-Ht!TG2yI?INSZ{r=5L3mJMlc4n1ItcENwmGDJ-)O)u<l#=-*thHHR^jHf9Ht;ucl(Rt%-&XKBJz4gQnPr*ZiE6Osnfie!?NK12ub2e_v}fc}QP?~&&0z!F^qMjco=xPJlz$$sbY?!Dt2Kud&<`oE>cB!96v%Uv42UhRYsrs7isd+xR+SOaJH8RBO>Y4!dVz3-A%Vj>>)cR=SZ3jZ@s-LSHhPqRTMwt8g&?s+@%3letPXl(4>wt}1AAM3?y9)#TW@;8>MC#VC6lX@W$rIk3ohVjSV%2huv0=B&W_P_?xLiJ;b$+G9H?3d&@$n`I$-B#yk?xLTWa&%<Xk?r=3M=lYoqm~EimG8Lp$-?DX$w0Ku#;yzB>^(f_a;$ZwjBEu5fV-CG}>yTII9%vH%4O)Tl}+gG7t@W)<3I-ulD)i}oHOBmJ~w5dVu~bV!<+@+uV=9eZ~Q>7RfqzDlj-`VOdLQ`G!}CEZo|AMvMmDWue7D@!FZd;Ci2NHY(BjWizW@o}rt`NoWe$nxF;76mvxN^E-MpxE0^A$gCFc092-5N2nW;A3Fspd-#_II{X4OnnsHYhg`T@NYT}=^vU}Y@v^C&c*j;PP6FUPN|MD+$sjx#c{4--<_|GQfN^;S`9;9W##8snA3v>*c*dAdia;XZzDi`{2L8|W0aUMV8@e@fQ{hX@}v$Rdw~l5Se51)3nt#EM~vpC;h-u%yKl8gnz9~IbhmfEC!sh~tTx6f!f>;TL63~VFa`y?xl5WX1MtObzT1fwapRjbuqaUOt9H1zY4xB#bZ_MMaC4>kNS9gKL{*WqS4IR`huUH&H&%Z3iZMiip^J^QGy8Qe%-?TtM7rO^Koc+~3i^M<=kM^H_dZJ45yhNznPe38!K4bXW>d{}5QB};%dlZ)sPRb2PG|yi`0KcVn_GteAOFo4=<d6*Qj|Hh+fOmwPZ#%A1)o^^A{#yk!AQ!zv(k!15Quu{2tvJBwzw!HJ|!G^6}xm0WslHYuH!BAT*3B?5ub-EBPM{J0e9m+83+&P*&v+rbE&HO*3ES0gUWFcTmYsF`!a7-*4lsNBpKa_Vkm6Z)K9AWuna-Wl)hS6P_fCf{9m_rP)<b`(r{V*MVJ}Hn3S*AK(=h4R}&NUhhwn-9ia3Rg1O3E2`_&cYYXyxONrpnETF=C#(GY#qcv4Ws^&VH2hTq&mPuR-r;Gp?>ss7CtmUQwb{jXE+LD)|7|6H`f6e204#-9Dx`XHlDV5U@O1nkwEgi2FFk$f+T?NQNhYyKEo}JzUT?*GU0d)IwP>-~unUDmvzo_1?0d`21<dxNq&IPJsT@uWJ%!@3-VF!wkANmO$adk|W{HR7bDM>B_>)MZO?u*{jQ}dd89F1Mudkft<lbniU$w^#%<h++Jxm~FI?dMsoy51s<hhE#0npQsFm~-AySjQ;v0Y3}qKL--PvtT$|jd!+Z#Hwbqv^E!vnriSQp)NGtf#55xh=fzdLdLHhta3@mWERCo5Y`PT7N7+0FEqAayS=ELvW<gaSDkr#t7Kji%4qA2J~v%!kHraY@tD2h%&=da`ImZGX6(p<nLo~KoM?3eGh?8<FxUmcgq>d?>6(wUJ!NnbWlKt7g6enpLquF@+HB9tn5Fi4v<GF7Wc`#rvq{Ddfd{|N$NjtLSUcS~tQIaDLw$jAAOzpTNs3W${>$pcr%NTzBl>C4AQ4jta)SXyZ^B?&My)o=h~j!z)ePh&I55^6K?_#IwAIwGTU9elh4ltaM(D{yi^yY!)=eewQx#C=E2bbPTBmTx*zE+qb-)_qd{okPn&PbJp-)J1B&?s=sx;UC4!?Hw0+UL^NvgSM)e?1&{j4^9HY*Fo&$34ITaL$Bh5rB<UV@+sJYF17=Drma_+mM9jTM>510ET3ABXuT{jHz#o<uUoMFIwY5d@f2RMUkLB1~Xg5a799h0dY-$A*%0N7_=h)eZ<MLmXZFrFvkb17b#wN`g5&-MY40RbJ|>eQEsDZNJvv#^#yi^*%-@XO#8R^qvB{?&-1mxGA^4e4Y<hYwk#&?~;X<W1-8uUbqNlG6LBz0zcua?dV1<eIih>4?A)x2kqe2?nlKZ)TP7Uk(AC;LJ5YbJE_7-%~r0S1|W|vp_duHDu`;yS2}oWYHgU`z0y)3e_UpV<WzER9?;5#WfzU-J<U8dB$SnT&*ouSv9Bh&xS5VoTrA$=4a;r}e+E7o-fqHK!u31W_9f^ztiEE#<g&@2sUhjNBD&BEqN%BjOrp)u#J3oE(N1k9J*JS$li{#*Nf4QNch8r>^CN`JA8zl%HB)kj@id(TeVG~!pV!1YfbJ&-6v%I(6FB2DS81_XQVw#ZD2cI+IHMf`107+L1>)2kF$*bM9RBsnB;Aas!A)+tjNj*nTXoe7Aw+qpGI4ONnXTj|mdQl%RO&$g0UHPtB_odLs2BahvM_f{Ripu)k~~%Ba2B~YdwmTSMfJ1Zu~7{6avcCQOD;Db1HSsY$RTfClk&?qq8bv&>2!;815YZin~;PnTS-cC9N8^&pT0msNdg$dy_XQ``oQ)Z!*m=xrn%R7fW2Xi8T<adVf?8A+*KTw-HB9!^qzhb`{wPk?-c<k(?K;&BomVDi035dVTcD{VUhC`lsU<O*jb&;(^S=*{oK=k=-04{ihe$Foud?Ag5&<!oYPwl@3~(&h|$pyh>+gUAu=|ZuHQ8^Z6+(%JA55P1_{BJZk8zdE=iEUB=%VcD3&f@qoePGfyNU1GXn@4jYGVu)Tp@WA6Tak!QDQHh-DsBvY6V=@Hu2+kM1R+6p^R6w}zP=b}XI0ypb<4SXYo`!^mwAvYU7yM*(xWT30phC|W*3d!BZET(BIVjrcQuG!S{qDOiaA(u+#^!3sstA0sk&6<4s-eAS-<D76hO3noxk)HDm&uZ|Il6q2T=&_-R-5=H~N*I99D7DEmb6o=Ue)7L3D5n=D<_e=hh+|(_8hr=2cT7Rg@Yq2FDGb)z+N0nP&H7syt|61lYbr4?PlqjiS6kH{U8x2X;v5^!PLjDp%-j(9%aQr2y-rn7y`%Div@C$Yz(bg%8iz>4zOvC9gwfXjV7+K|r#(9n{#$2@^#q!Yq+kdJ-F1=g4%va39zE)&5@ik91m!&~t3nbv(ND7&(1(6i(3jk-_@itj_fN}|ICIG}JRbx)(9!%$fvjYeKlhCdt3De_5%MVya`+vp8)|_)nEz^rU2mSNA?xg#pD-be&5Mr71?Y@k=e+2lm0rPc!efmL<6LubI;7-GK_2M@F?A>pXue8ldkcx_&bMfk@P_a-B(rieWa99>|7P?V?{xxFCxl&y6x-URSBZ!=+6z4)3Jvu7dj@EZ=-f!4Xi1Vj=*D`*$XX##%ir<u_dY^b5UVDL(`Ui#3y)quWN1d|rHvoqXm!Sgd7gL^DX@~|<10DFWg3S;VREqKZSr;K@xnA`vq7f4wV3n53cB{CB*9hd7vbLxsGDj0F74_I+qF6Ywo;obas$vgBV#PLO<@lenVs?c#h?P#Ck2gK(!1Kyrz!35p-vLA-W4j5PQqy%b1Z5K9o-}kO1n>i2ntN0sQ%Yb*T2oiP)B+Cy-qo~yLG;*+Sl>E(O|ofyj6VX%a5vtICLYJVO6k5+^&dM{fffG`$-)AL92o+lw~=_Hg%lfu^gJ0u<0s2z(wrIiO_n!?QHV9LIBRtrI_Aq(_d6)Sk(5J4K?e+*u}eFOO;n9FGQ#6oI@rlRd~ax+F&EnAFw^2_H)xz4<HA%ANZU}rw4C3~<X;Id<N&}TkY8F^j4*CNL+1%EF8sfA<`*lhU02SLo=WZSsfujERq{k1-%B60o+}Cp(tWE7V2Ayjp>Uzm)rOECHc3r+0e-ir_H*f#0&ki6v|hDPL8bp-iSg!W@N{bvs0aq`!bM>l=j%>h3Xk$D;F;*v#N;?+&oL6xGv0_Kz9T}!RU8(^Yn}=;a;u2v@ll0aG6xK9vn>4mCEPcy1;WdmtQ#F~ITPTySIZ}@RSln>%=_UmVY?+vgEBr>lJ0JrH4$=Vr-E?#F84Nj`%30e3d`D~oso>d;~9ZjY)agVKnr1WtuahRrYm$wFU1?VO(aj{M%kBFZ17u+Ch9<6CpE4V?ZxUHlsi-@_7BfK^TEQ{1hW|aJU(Ujq~6kGmuO^1t5u-L2XF{rr36wwj90_^ypQ=};3lafUEpH70CtI18yqW-(L3hfk{wNDmw5qIuL7v7mTiJ&ceu&wB2fgOfo^E{Pf-O`QE58ZF|XZ1&**iIwyK6$gUd_@z??~|z^Ei?TS<9t%auFk9)F(-KM>WVknvW%dCJa_Ivt{`NCce57GxUdX2>QmzayetLGZ6Alp)8XvMpJ&)jry8jhe;zSY5+iF^^@hf>6q*aJgVOY2_PSpp0`#0oDl-wqW{hM@ZbG8xYK6Qy)fueD%6?t$LYo0a<SiAiz>)(hJjZ8UXFnT`U?5<`~qHvZg`Vigb1igIA4o*5F;Fat7o4E|eBi=in-Tte*CPvV8nBrCzWS$(dbdyfQ<mj-fQ-A>@JN8UKTbC+!+*tj;s$EU`GJ21NKs`a|`Fn%>dSE>TccmLZj>Q=i#q%yWPw*63_7;&a5fqIO+n%I%D*B5QG2(<a7~N~$7z+B@vIX71_SjY@=#``adK^j8heJjZ(M3GI2-x8|3DH!MacM&2IY>M$5f|4wqp<{3@BCb=<|9MzG3S{!To?g_*f{hK~lz4<O39U!>BYx8zhYH7(aY6k<PsRODLALh)L9=GBkJXT#5KcL1@C09{Jq53L&j_*O1n$h6+WIe@@CURQwVX_pV{gQ~)BE|MtJ9&JE>*U#HD$&PD$5^g(*?|JxVn9sM-@_Nutnr1OZx@rO+IoWlp{s4d4t{!!>=B}`<wgAP`L?3%2pCN}yVKfpIZ*8{g#8VLl0>KyK7q+?*1&Qkhm)bafQ%=3Z;L7q$a{Vv70PNw;&zC-t|7g{$0H@KaE>z-m|i%AHHWgA5va{2Kt03BSmK}}b6D-f;iw|6hxpkBN$--R*C9Y;w5SRsi;Si)W5N@<OMh?--fSJ&NYcBtT!p!S&(F$;dE1wh9f2F`Fsq*{`D|l-f-}`c$GGoz_f>+7_s4L!T__5h2ieTu(Sd*f^<0}VzPA%DQ0Y0ZTJjvyKBenF3q*>Ps4WsOju9Kf0_rr;4V?lCp{j`w0qUWvuuGsd7E?Df?Q!JInb`=Q<EnAfm>T{cNurEpjk+Ja1AS70>?I&4)shPI0NiXehZkckKL_>6x-LTNk0Y#C+dv%0h(YFFHjwYSFNJ?+kgcq;-u7apK?~q{R0Vu{Rh;{W_E4Z3HosX2nvGzDBZ1*q`{XisJWLgOL4HT=t`<5Gb>5*N%TVG|b4TCr_Rm?QlwI}YnL#>hT3o`XY%Vq!_LhR4iu%tLcJqot*B6Xp6Wp!FLYEYwiISwjS!UP(p((>1n2-Cq1OW9BY1Ivpl5zvis={>ztC|;k$y%bG&c!hm)>0!><*y8hiX-OeA4wGxIHtCTwzoHq0D#d}@R?%HxQv#<bCmw+5#61~9cr(lm}aSGtWRn8=<r-PI3yoomV+dPRO?bRA{s_+2a|{Wrihs1ldOoBN5%zavcx+*2)`9yFGhXhjAdzSm=Y%<nl*mBnzEfUHa$qU#D>7W0h_+zxz(EwhhXbQ;jp+o1CupP|1C)JJ#0^HI<E9nY5jw?zmlnmm(3o1j~jQ`eH5k_iT0&|!Km!eo)mSwy+t49e3yVoml)-cjbkYITtF6Y_Q;T^tLv!OLZc^x_QA<E;Q3F%DF85xGxDlDVmPZ-YFOye!dpsdc0wBZ?$Dx4%=dq<8C2F6aG55Dh6XFmr892vq%M~jxtdCTv&fQTjBd=RlNXF?wwpW!x+t2xsoBKlie;}wGAXublWxG91E*7k1qId@w<>7w2JDEBP;fUpI@`f-q2N?YVUxk|;`92~gl&?MjJJuTbuc-eo1G(kQCkBh(i4nCF(~k#rpRE=A5S!0Swx-72@+k!W4lVv4A>q*IPR_H02!(@_?k8+se!t5e;g@-l@vW=4f3tJz)Z+x_q-lQ%)%){d&ZfgW3bqe^{Q|Db*|YXH!Fh&V1g0zy!Uzf^#T)!xd&CbePxj54Fen!@hqj<k+GT*Pz1CHJQNZhq6W>J=?A;T8>8O+o~E}`bNJ`2%1LV06`aiu7W#1)(97VZ+NTzk>>G?g`isk&jgj;hALYl?So9t%X_VbabN<kh6#>%Uh*AE@ksO$RH{N)C+C*=SvQ1%R2UR4Lq9D4O+dNU7<A``Oal(mBY2}%vR#rIb{WXq@Lb#$(<JW~`oVK)pC@ANm{Bdy}f1FwBy?2!OT3uc{3K=7M`I4`1wwfQrqzCQVY-N_Z{%-|e7Y|VgLPgqa0-Iv$EnWS9s{r)FmGRpn8w-&!m<4)cHj+~U2omLF7&}5#>t^tCZ+kfc=7JM60oE-c_C;j4iDlMz`qz;_r6RH$a8c9dD_wEph_`F7vvHJXHWKg{J^_kBm?|H)o`UMH4@S_!@k+YO2P3r*DNw<Rt2$;`J)jjla7#`H;>N9!x!*b`V<ZZgw+bx=Rx`?VW!ycfuhaQNo7P#xR{l;kTju5r4TjtvBUle6+oT2=5=#XJ5Vo<(Ri^)192}o}v=I=Q1mCyP7N;Y9zRmpS%+Y?6D>SfI+=-UUDTuQH6V}hLHt`lmUY9{b9BX;wLKD{3-FSw$S1iY!d7Mu)2#=?NeV;p-=u2;(mbDE<q4(s8PMzc!8x=~SxGa!bp_;9?C_J=%it~`YaY-N1YI4(C56g2AO{+EOJyJqXKOvR~0aZO#l)gKr5Z3c?8Yz}aD@r^$(WhAQ8>r*CtnDJ<9tS}h?#_!RRcH;T;Bn2k7-KrZI=~#&nA3-%&kWaB2}8rH1WBxKmMonBI-a1GNcjHEOGLqww2vNeVY%up%aeY`;XCrg<_nD#0b!%xAS9FvsTM=$GoICHIK>ioA3hXu2ec_<-z1P(?*O)?pf!gcm!$|f6<|Q^+^!PcxHj2KG6}2BD8~u?k9)%lZ@DousEIXij6g_-<2(TlLPQaWGNYs6$~s^~nEdK8T5s76qnpKQ+@dxtrfIu8yD{ni(3li%9O(%3^TqsGy?ODPL1kj-0brg#!fs4W#QWwig*k#juZCkqr+@n*sC%+}>AV2jX3A^K&L#L)IHods*;<s9ac$1*c%nsM>szwgjgGrtP5QowcoUkII8oW&AF827xC7)z3?IaRopR)BqhmaVGJ_|-P#1j7Ow&RDR$qj;P5|$56Z~wo>-xUExtvzr1yofW<fp6Q;RuBn_Y%TKpG}N|@F7^e<B<Wzl95Oft5nH+=(@_6NF~HD=^Uqy+uKpTQ%e&Hi{_!>k3c4f#6p5V*7rS!&{8QyNwb;>MXU8u)1o`aQPnTLQiv{gm&v-ViBW^}%_DyQgYUc!Pf$dD=L28=likRvE}80rT&kHM7=siv6?7}iA%1ne77UcpiZ%fLYo|a2qOXt&`;n3*r<o~%%A~;|dLxcT{kV%O6K&A{ZFzGWf1#@ykiSLnDkyIl&Y&d03ra4+n@<?g-dV)?d6L^InyxS60Sw%V%->X<OTs3yhoDt^yQou$x@N!SY*5<(Ar2i?u9VTaiJyN;W&oP^3s77nQ>GUW|6!!`Y~lOKj2RO4BX&x03lauCX3l_)Z$3I9fOjkV8FhwPj~tu)KpP<T*6XEM3d}vRc8DY611RE}3N4uf-2QW!r+)RUfc6&e#(1aReDl4CzAuoVp2I$p;C3=9CE%+#aA(ZMCop%GIlwSQf8K4r!{T!ukJaPhrxY}ndAvb(P2vWs)a+33gi6!|It1rShFRvd;ec|kNS#&DO;IVI3%D!Jgf;`Pwx@*)D$3pQ*N~6N<~}^S#3hKIj`SZVc#c#cQ@-(zDq>1&OjTJ0_>8#ael@VFJSRL}9XZSs=J^>uHPH*rKP%ac2)7>KYh0K)D!U{0G8m@|*TH~YpMRTdU)YR^*(vt6k($9A&kIlG8;bR%lUa^XIDDk~qY^^SkbXk~FB6W&-|Wx=`9M0w*%F~u5)`P}Jjv%UmvE*{<-??Smy5oIr9ZiwOI&J`>4wNBbNWJ3`ayFEhU{XTR@hWOLf5+J#vidhR09Y|bUb5GSN@u+Z4YkhsfYO-8lPOXHObI$S_+6NLls>!LeY`7CdjP_Fng4?OqAKQ4QdxOj_deF1V+Hj(sC4>uBjN!H)C^g^9q>m)2su>S5Y`$M4>uX5+CTdloj7SpD08Oo*@8MjF)(V-@o^k^Qp94%527`x&m-IdGk-a*Gs=~YAwOjikeA#fs+US;pl6De_24WvKRJ#+erkF?&|(ZkJJT*oY*4OBd#@dJC)Wvxhnf$u;js=!z>ynYrpS|Q&3L?Aw-gwyU<R-7<YsH^@MdG`Ai<B0PFUX#Y#AAp~*25*wDdpXSVnI{1sTT3-M<J#`z%4r03x1##Sr90KUxL9gY>Y9^ZaO-x!Hb;ypgQK<x);;!e>tHOp!gHFj!Tu!0+(_$d|MySSaB-(N0hqkc3_86}O?Zp(fuc%xt^G5m30J;NttDxF8BnL0FD3n1eO1oIpho5P$wYAvMmZ4=J+If@}quJ5S$hNRIZm=%{9%NRfTd{=Xm8QZ664j#=2|DT7}g}A$|@brW(md<>hxg4qil9+~8Xy#)sCd+g_$e<-zr4L9JEBt!tp@(foEgY|=3KGvHNN!kV#L@CC=pxM=p_Pn9Q1=Q0JR}9mxH1expS&ErPWJYxpAz}Ekj^Y?<h*dQin__Jl;Puw7`0Lyj6}6VCv&WAk~UjMqZYx=s4Q6RqoJXv-m8qu?|g=eM{GKvv6zU$7r4*z{UueFm%+$`EgZvJU%PTB<+k~wAZEHXL;jnVO+L6YH%jNDJwXq(Lg-)?`joGgd;Ud<$kSC6=(C15Is(~h$7$}RW8ZSE!15*5EKmbxo~el%h;4BfUt&F<)XuZqoY?Hn#>Fw3zqd5i>ZuqS*g3l-kwT$<T+3r}f<ts=vlODfI$&t2rXz6s6_$=?ciefqLIPUcG4b40D<glaFS6P?kGsd48nQ}4_lq2<!~MdcHx)W_O-s4W`a!d!=cF1*O#^Dol>t!@8zQw)WdcTrz|kA|hf0U02I(VF+LPF&(c%bVlDEgFuRFA7p@D2*lmMw@w`yBl?Qm7`r3HDRNhv=akW0PUn$BXrX)wns+%qF<{Pf{0kvmF0ddxXyaIK)|rahs}U2W5F3=d&OkUR;^w5Ai)x56`N9cbyYAcI>G-g)W?9$J_#%Dzzb)+_OFp@M@@lhJfV|G4?<CW^Oncd>}-eiDN07_=6cnPIq$@X%7bj0E|LJIx%749Pk4lUDt78)KRajc#XF96w7}M!6`Upt<wFQa%NuDev}2Bg2E4*2Bybq%AgQf+lFokrYLjn3LVL{OP}RrXO(3l@V+3@f5(3oe;~{>YuIb!_c75VS}I89tZci`B4U7xgfI%!PsuG(<i?ln(_PCm9UHyg{WfP2FK<fbdAfRwD6gRnQEWsPz`+}jT49Zk3QK1dC~&kwUtR*BAz2GU>3yQaKk|Xo5s&oN9cs=M~vGQYXOLOpJA8o4c?%XN9(Z3{<oBG^d`+E&RIa|D8FDLIll0yxq1cqxoZi$G;ELWe#po2mSl%5+Mv)LMhFw)ep?A$YS`-#jdNavy}Jeu5T**oqOg4jVL=cyfzis5>#ft#nBfgPKI>v|8V?(=%R~4RXk6F2U)SX#!>x)unoN`Rmzpq!(vqPK`~h#4!DYf7r;7xkJb)xk84%-vZapIC>(yQ3QBM<=xfdE?E#Ktd*gWVqRKFbcd3{VHvuXl$NO`Ef3e~2lkH4;u00}K#Nxi>yZ)Sz^xQrf`Saq{$8ASfY;D+qh-udDjn<e<%*T7_5oYaSHfox|3ynA$<EKDgfY|YO>(0xL%U)-IE1-*gJtq3)vLcN44rKtlgec0?$0dym(bZXZ`1XLdv8i9-F(K&*?DtgD3YP)GP#eZm1o)I2Il=PVVavAj$#|%3IOjHk3`qHim8uh)I|4?g}a>!7lytIZbeH0a89|dGLS&qhYtciPDE3_CYs;dt?LaYewfX5Q(&K*Trj7r-LB|FPO?(;wX4~CmRF!P-bVT-T}9f?#rBX2^Zbcltj7~xbr7>qKu;cB;=`GRVq{GT`iRLrIV_a-WX=Z#B9AQe{b`TY3lU60anS$O;<(p;MHa6=ngkHG+^EWD{u_|vmXcU+R~GhzcLGe*sa`CP+UsOcw>3S9^}F%)9*&WZ*Y_Jo0(i<@EnH|RbqyTIDnnRQ0w<SV0Iw&NesV*8rjV1~L5bE!$4;|jj$c}ev~SU3Y$Eer_Pcud-FOxt9yL*T~+X-<Z{P&OM&$*pSXU`GFG*TPm*l8wgnH*j5l=y8B;u8e5p!VdSN2JnD4=-=h_)c?=&KrYv&W><^PPCFG8f`9P3Cq&4hW|5@^S<W!XInn)2E;78@kX!A$=`q%()4S?jw!uHTLa!t7Y(O+zux14QuNaFQSqxz7zL+6@h;hqzYJif~Xe0tc{9IM7ONMLRGIO{x>f>BXD_15UdmHB6^~)_%)x22PZzcJ`z?=>8fm6feBAMw~QZ=rVbxFX6XE=xvp$*T_aB<E}(tdcEpKI@0JI3g)Sl9*20bG7Xo|UvvLo>V|OYTNYhk9-@C~nWI*`i&48=_a^Jbs-YLIdjI^1MKc)yrN*v3dq~Je`2;tFD*0oOg<My3{I&3Y<>CTnRN>4;7FNog0KIur_&MLsef0fGsW0Q`EhUwyd$V8Oyj7unUutTpGTFN;!ohEo<`}AbL{-w7V~n%)(xWjc0ker)q5Pqds$Wd6E4O;1+tPb`oik!sj^%NWR_Sz)L}m#nYt5V)aL~2OJOWwu)t59wrIjs6s@@jTBi~ZBh1c@H^Jmk8g3ZK@QEaddC3K86k&>)YkE%)Lb8vZdxX{&;1IXu;Vl?It(NVs`6TyIMX@SIJ((8U_)hs-UC;vTNEu#X=k7e*(XZ0MY)822iP>Vwh3#{G%Dq`Y1>|K3`p73RTtN0glX49FRV8mv-Hy#3-hk+^B3AQJ8Mmg(*LS=A*)E-#8O#iEWv(C_HdCdo`bcYVg*>uL5T}a?#wLQ3mQ^h4RPVP>8oXWaLmF@s49*s#7YSZS*+!S3Ks`Y*q$1Bv6sY~$2q_sNNn>9m5sRZyxOJ8RJ-}?U$Im+zBO^JEqaKxlc(Dgu~z}2<Rhrm#x3*Sg_FTL-c8(l?S4hFZa^5o2o?A8=grS6r|MfkcXSd_pwD-8erM}?gIh7Vkk}Jg(nm_|@Jz_x9%ySl!i<Y&AUX?en)^2RfCV(s)~D9p7HNymF#D_0w#SRXt(Z!Gx1q7~ecQG~dCMQ)`jlryvCc2z+u2=GhH8Z<mRnb5uPHC9f$h;aH1Kej%_DO@pzMVM<XtqUEEQ407744EO-UAL3OqiPSV<Ly_m6D2%u9*M4e+>@+KK`D56TwZXC7qlUuY~(jx?;+kvx-0M<qGVwS_Qnwy&H4he!eNT?tF!`+l+l#P5<ax^knLXCXXZ2vje-W|WscCb!6Ue-`es6%A)bvR>S@X2m*0C0N2sCxbM~D9A^KLlUzFBO=qme7WX{tgmf7h?hyWBr@*p{=t+qg=a`5Hbi2Ot(wH_Ju8#Y;Ya{$E~F*k)d2&DLfWo62w#&hQ6%CuAW04$`*luP&QD$b^djU(@23_I8EG15W#i_8pQ1CMd5sSO5+G>Yzr~li&VS$v(Ej@~s)3GFferHfc|!Xcy@ianj6_I3JK2E#G|9yLA{9tf4^?J8a9ymE=Z5P9UP?k>yw%c>aH;L&S1P$JV>YS-ex5_~bcS?Td<>%r231!G%r*A(ak$jQrryy;3q6|Y&wZl;6`AmRc-|E0TL)B5a8Ve$$B0=4Oer_rMG9jHy;d|cZ<j8(NJmF*D$E_A4>4h66N~j3`#HY5r|kBrmIF9tpDYdkgUfdhvanBL6Lgi3(h};=5vn}*@09@p*X~4_cyqLoG_;8&4G6}666yLxiPQ%eTbJ)fa0FcDCSEW;a2nfy=6Qy#THy3r25&gHvALJ`Y4y#F%Ia37&C}w1>Szp`hG2AV%Q?ke8JVC43{LS9tc0Y&puFHx48id5tNf(_SC$$-ru)`b$ERHl2UT=HdWZG<wZV1VTxEwI9#kx8pyq&r#jXLYQ^$=YVBG@U;JHX0`KH&T`^Ic9kx-9*hcX#bYQI3$tivEFff4BEv5hMWl+2$!y#1e)#~LM|;`a{8&SLPw%UDV3Fg_*`AUesDP7fvafvpne_FcK@Pf8kH6<0u4IWL(_v`zFvDR6m!0`{XhQQr{}umP1v)S*EgCh}|yaB&({a+Mx{3Y^(#b(K8@b-^}GaP9rTkOr+&pmQ3>7_=sl9F@PU1u}O=@DIf*#`-8BXzuBwpc--xVmS~0uP=~iobwRDX@I-XK6h$Ow;-CtRJD$MA>p8T+??Kc45Q4}AEj6ZYTh&&ut}DbLD5mW{_^w(1n@2;iKodnJ`7hZz&m&kFG0L|i5WcvYv!ATG4!?+R&{*f`K^C;5$QM`n3eTToj7md7x<smqwEgHyW6E5zfY@SqhEd6?XIzU4uoKG@yB<}Bh*A;d0F#+WMGdjBqz5TzEKQO8G@^>dqrg`P1HL8#yD>kuxU8}%)XEcp-%uQQ<5nqL5fH+3~2yo0A>I)kJQsB3xjT@t%;JtRXc4fS?RY-TZenH=_gUO@l`VQh*4fd2J8hWl901*yrQZ3y2-xiVF~KtR6!-2su31tBa0j=(nC?>vF`Di>QfenpOGUbw(5kc!W-?FlJro3f)(#u4gd!d6~n(%b(LfxQ54D4xG|>@TU-;fwO<yavT)QA3QB+1L3a1yFp4uo#QWwc$grR=aXFL8fgv?C`Ak->m=@|wi`jmzZWYmEzOYEBQxoT^HpDGumQFX0DjGmPjsbz>M5dWg*4H5?0%-8rIbr&ZuF_GjIhPsL9Fdit9qW|1#xsYSvdR|LqqAQ@r8rGJ8;?Z*J;m`+y{P4jb*m~<Qsd#rleJHD!jTh4=Emo|ai964ZBQ<6xL7meA@Z+Bha?987^<l#A`)pg1qO!(I(;Vwy^D!*BgX8X){rHRCzcXh9@QGl;Xj-VdO`LuS%{}b3K^Dchl`L0q22xK_yJ&mfDuEI@+>hVk?5;Zho+)dOlRcEtMM826?CXcBJR;rIx<~TCbQU*C9lV%yhr;61OOg_#;hXivU<`1@_7WoC>EoDo-!#&@*M_5`~g~PJRD_!GNV!buIDKq4hi=R@_B#X^ZQ=yM+XnXRtH&@c)UlY*O>zx0-`BuXg;Mac)D8qGx2lx5T1KzM@+(elJMuIqj8#S+j-gW0{HR-Kh$7;qhGM?PeWdH5a5VGSMRi63`->}AeWx^3vcoRpSLkBK*WqTi*X}HF_%LiyT2R_eKfn(*%W@yH)3q2#PJWYx3FrJEj9z_4Q|_>KVI=n``E|IQa?N*-~xFuK+C7T71cbd$XqD{_x^b&?kN*8aEWxhV=hK0Tj%SE9XY;Q#YO0Wu6PI1cn}U~`&?>h#$wa8JyV{@d$)7bwfOZD4q;&pW6V(vjEskT^Mpz)U>je)3dlO?LmFnR2pcwmLuc5+jESZGuha~we2A*2g6?!-Je@=gT)DyE$Z50xfBT0cgscmmI%s$yCXE*tTovgrPjuU*VjzDh@Xy6p<UohMg@HdEA3~b95i}Pn*4Onws|v&$WCV!SK*46T)JL&IQyS|w$N)oY^>0v0pb}@yx|znrB0!>#3poNHfF*KYYH?D{RzE0uj9LLZv|C3xA5A?N*4Q&_I%`fK`9ysEc{M|01_R=!SKa?<yz`=6owAyo$+l972VbB<f&N_xO<XP;A>K$i1!|2~e6PmnRxeJQ*U&mTl>y7*xjf$Tex8?qTBwsetM|#jXP|nnk|1me57<F}{Cp>*rHA|OJ*}u$7x}hgp8o4^VKf7J|CEHZ<PKl*@gV|fCP?_lf}~KF?!Iwx#O;{$Iobq-KL%xBtkNF0${vWJ6&zLAV8{Ea%^A7e%J1?-9wRk&9a@R@n@SW?qc%PkK2@Ot;mJ0tY53@x;Q7a>2LtmM??36;A8ufqDy@A^^lUKDqBB%iM7&4wAg-BjSyqi;ccj4I-HjYz0FUtSIC6Bq@QCICs7UZ;MUC9G9v@;tRl~dQxY~`Zdn~v~WI0Yd!75bk-RX4lWX|+|tCrnewu%2>Drxyf!tDSG!oSd2J+WTog?myR>0<SWRNX74&J9l&m_!E%`ySPMTz2;w#(WYQk%Aw@A`u=>symL2byu5p{%NjhBzWFNH@VOo06%mc5VD5%HzXx-0Acv8DA!3|2H+Mn4nJ@b%_glX*0yT+PzP>)PM;<eS=KT7M%=*%ovsU_;b*>E^LYx8vcpL6#D=d~w8cqAFC6u(x(eIsmI^LD^XANUMy}wY4p@PPRh1MGEy+4Y3A|p=m{@ScXykv01PG}~8m>K4Jdc5FuDoWfRUCjaeR(?s5`Oc8J)>6pOof`1ha*M&%t!Fzd_8xV=@CV-eMK^}Tf!c&;Pxs<ElQ>I|41+(-(D-f)~E18p8sP(L23eor71*?e}erOYW+@U`Co|T-W$X(f60E)C(4=i2ZQ<EUjg90v<(1yg{mmJd3<vO^v0oQ8lWuaF9m$}UC}yxAHK=e2r}Rq2Oi`h8$VDUMHc|9bBu<GlTzsx$mp%b6ZLd}Zl^|GwjfcPy*=WD2$DrZ%RnVtfM1yfWtp%*>u}<%8LE}CCT8&I`v+n?U$MRd7N!SPVSle!4XgW6fiMj|^~pbT3W}14_$=N>qmQCC?^3tvg-!G%$1yJMlt|sp=Z>cHcy#~hQGi;CIUI*05c6&hg~WG60v!<~*yMT3URA9`$9Nhs^j0jPLIP(9OiPj2Kkn#65Yicr*gODZnF`vfV-w(dTHi*m=L$U?Sufx|mb~L*OAlGuD&baxKOhw61%b=yRTh4>Jmq|d(dS?k?186$+$ADi4x6t?zz`1Znq*l=#W!4+mtwI*v7m~wm>Yv=6IY&u2zL4TN<-)lLFjO_q1l<a(DWW5S8(R8m6E|#?5B!N+W*XgJzJl1=yCB`>T%%^Be8@9QM!b40GeL#3m{NcvK+%;TIqTWL()DIZ|Q?3lv1XYWGW%XpwLw#Y7M9WrU0h^EwRvMo?(%C5Lv&X=x0u5Rkov5Nsd28G?Ifj651QB?Z}oISv!hE7j#!LF8bU<Uq{y+xHya?jan^JmUPP0rBz(1mBw786=s=S4#Ne~*<z8fP2|RiUvljtbI6-+kSDxza-c6GAI20>%y^M_6?HU|_BgAGR_-uK0|PgtU&3}PTOJccWpOD?cOpdYq*(E$qPU8hnJ1({p|oD}*d<HT;oFD?Zi$rh&6G~c<D=?u6(awCAwKi6snc?32$f(f<dc;hr4nrCIpwd-ACZie4{gKNRA1FEGn?2-@s09GK_6d3bC=Z?xmr_uRK)j4JqyKSsz;`*N9de?d9b3Sm!br3Q@v)D7fmDUqxem+Qls$M$k0ZYqM1f0md8ns_`JAM^<Fg+UcL|t$Fb4rBv&VBA~9uYk6gh5`FZkqc)K2vi_Dr$ahv2wNj5>5GiEwC&|66~zbwv3)ss)lK0<F4f9g-9yvAyoO2o9P-w@B7;<r*B+M)_{1*I0YGHr~KX_Yk;^5OQD>p!(qF10k4XT%oM*it6<5usG;$<*g*71yy>)R`=1+dD-CddMeSPqdbckQA#qqk4u_k{S}b6qZHr@@4UosyTi#DQNZIG~tgbQV%K>-H|x+5tnqEI?MHhB(C0+BDbDdHQd3JU;%>+1Rx4w`EVb4emyL3I3SQf0|^|!KtqE94Gj$q4|W&?0tjIM0z$$efOrjnK*2Jn*n$o`fWQI(6CPAR0mB3h9MF0&R6$WN44=RfTmYdK4%>hV2Z_KzCvfzMg$NNIM4-UI?{KlI86s13Mr^-w6C}PUlK!1Hm~5-M*O%UtxPYxw9HRPcLOm$wG)RKNK>|aCR1|x0Q5Z!O>OPxdry>oc#9!$s^(Kd06UyfLnFBu<97ZBU*ew!CiLWAcrYU_!<JRjJ>*XkANENNiQQ?FYYX!Zg423_eW9Nd&tOFCI5eyOyNFot=Bnld(nDyVrY9n$jDtKlN)=Ez2WuGCuJt0&f1q`xd!-DvI&OCX2=d2Q3@P3Ig|GG`q64H~NgcVgYCMqfM2FZ%npk1^#!izMg*`<4{!oTIfHe@kfBwvuy`6Fg4lif1-RRzyQH|gMonsbh+@KLyO?{)83vs@rmY<sp(;V_5lhABrWhu#M<C83L$_@~chBA^cnPBMlG;vV-x+{H)OO#({EHtJu2+*6)<IHLb_-6LtILSpP5(P`!1VE~+2k2^YkxZHaZ9Mg4hFavXaHtSC~aF@b4fI6MRA&`9*Zrwd)!tp#mSQ<epu@KPEL>tAp80dYxa0xB^i?4RebWg#9$2?s|UVO1oK>k4X%uH+XD!`iXfL|uI0mQ;Z<Cn#>>4Li++wZIBT(RZ}l8|a~p&We}g(H)@*x2*#RUL6kf)P4@hSlUx6l6D`ell2r0x?)Il#nqnJ@QS}M=+)oT1}#nICR)YcBFtVpnb*zG%@;6%SN40n7QjUgxp1u<(^OOFJZNUEjDUdRFfpQ@_d0{ge&KO7JeFi<jsYt5GcAKh@}13hf~g6=%y}9;?sXBED{M~$9Mi(bl*v;VVz5uoz)fpqJYkZd#;(zGST9V(In(GczY}yB-V*cVl`}l?7v+A^ckEwj1L*%22?;TEPyhb0ySb!n;~mffkL-96kvFxTLCJ!pA|Q6<rLuVdsD4SNgs)=X&{Sp<|LRvCS&nm40=9b%o0Xi7ixA%!Llfd1Yv4m7=ABF0@3F5QZ-s4$$}&EsAsbfl6mRHU)Xk;uVA00?i|z9`lm3F^a<5u7?q8DTJzC`I>!^HdhZxsHWUFfTFRDtys47EL^FVAt4)E%4u5M%!_0P7`d;>^0bSOcnYEo3z7>&!wq3cmyYaIV<MOb@f-UUvo!-J~Y2j(M0nmawz=HZ%Y!c0?`LJ#T2%X2>H@}nU{uW<B9BrEJjy4I(R)!@VzGM7Cg#EF|C|dzDXQmDK{~DS<639ar$$3ws(&o5^?%O^wKoN+*&7;pKrAnraiMrHea{{$1<oG`&LM@nF4vn;8>2)y~geI$SNaPD@5l<r8?IxNECJFu6C<R5WF6`4yan0>=dWva}rUhCRS;)3Z)Ju~#as|B8Df#|m3;xao%qCzSueITEeR-;urPw|k@8&4<4>#xuh(1%1hzWaIa{PVO3?t7q4H0)6s*peyxFHgsis(*EY@|eKtrfANX9hUFY}m@qJ|2l>iK3i1`65{ru@NBtKto=&0eLF<xX7PHce`A0cMssQo0`%rfIl!$X5qE1nZ>DoiV?O@w21X`0AZLu`&+kHNpSCai9OS&R+x2sl-E|<0m%IaSMCz_bpXN__u4-gP!+BSjhc2U@MmZgi!pUSw*cW!D3I=JBC#bm3y*hS#G~Cf@O*^Cq7g1WXNsByL}`T#yGm3g{bmf>9X+NDMmf{4(<kBTjpEQ#hu?F7Z<Yu5)Ff=llb~OGGh*&<2C<dh;tE(QE}$3px#jE!558Z7b&<E4ePq^l{CN8_JFle8R}UTBfs#`yobOJ!_Gly)EI|Bk;m^4wNYMkWI2$a{d`l5%FC^RD^O=hC*aLDe@>5l{YmhGfVcLltiwanV>v)P3nk#ET{ACY=sLd6^u=+iyqN#uimLeGRTV`A0faV5*ti9*T_47G)*z1m4G)p0P9luA{H08Y1XKE-!x0EgKfjtE#USBw>L}X?T+&6)!&WJ+jUl$Xqdm~K{7UT@kj}TI7PofwzPU|>RrLk|l*(u>f9$sN?I78Y}__I(Ot9uW;HST&3olV46kbyH*E$5%-CaOzAYpv~^YO&%Z5|%Rq%j~yh1FfkOseU@rCR}{)UEB8$o5}h4y!$e=IewB_j}r_`-#)4Fo>1g5;0K>qZmVZa?Zf~e+SbV+xtGp<(91jM7t79>nYjcw?zpw&^J`lHlK4n5^g8C4EH4fDbLJ0FlY}Q|S>}hEZjNd$_FOYmUZOOVq4IQ2y)bpdF}jXg4QbO;6w70%=ihNuyT`nbcXJec7vWU@y{i5nXE%?nDAn{nUBuaN0SCM%bVxu?Cf#u}6#t&+C%-Pi(%(^@za#%s{@srthlPI?u6M>soJ)Xk=(&dXyH4ZNRz;_M7r}fIq%yF~GUADYWikc4Cd_zRxtvj@s;Yf}dA(6n9J~+9Z8~%W0anDa1Zj*VGIXZ@w#Cx!dY;W8;bVFK%8WLa_QWlS+H--?7bKZ7fn3;?R1dy^11c1~NNw*YDvP|&8@j7s8n6gR{;zeEKJ^Htm*xY(<Pp&2XU5>>%nOVj`>aHJN6=6&|K?)OXd5MI3CX*-!0OAxJ@0`Q0~7*h?U<N#GZGf5YhUw)f!;#1Ri%wY>HZ?U$g$7*CxTM+PD!x4NZ~R5ECn*5=yH$S4*mrLa*g@nH(j5bGPf5qa3%=hFd66e5T{M1*6%$C^%Qu0>;J+pSA$9>^Xdr;-z?j@1IBrS?$#G*q2&zX_{4j|o7O5P2C|OOs{Xu1_VoY)ONIRjkp71b4?Fr|e1-d8i``g33r7GPpO!3d90T;`1kpZls>(;>(^m3NDOfrgnZ#T7BY=6=IMoIRlMF4YIFswDN?fbj;e1C?E@*ZtYDAWNhcYWy4pBd~z#%kfh&;2BBAO%vhh8D}evie?5f!+z0dFzWwJj$_1SjlC&Lh6GH#d%mSx74ZwxTl4?maKrCTLbos_;5M@1%N1CA%rFj;$>Aj!=zqu1=`<AOewWO<P#adHnbPq$eb?0NE?&VcMU^+GU?pMyzTH$iwu#F<^pvYG(e(W~@`R4(JU+#?CIIk=vt8lc+X;`w_pAOq6?b;&9hO{UI1o-0<zb6<-sFoUHCTslpHfv_Uc*N_~Ac(8jx9RG73^@$41s?&I6dSp`%peUjR|FZKD72u8ij<XQE=0ygc@Z(A04*zfiidVjtA!F7(i_hr6z^!~*6`#<)NR#QrrNB6_R{l@}M&a^oqA8E7a65(V<?5p3-RDtg=FSE#s7=OjmVX;SD;V(HuWzkuFNlyPH>enM;kz~~TU$AGRkY9+W$u5i7zm+|muA=77kljP>PP1m<g{~*`czvNQ>G_g@?!4#LW0AZ79tE6w_ayan|DpOG#2hFoux4LZ&3XgmS>$r(|LpQpDnT&!Oep|dWnLrAiLMI$?zB%OaC~Tz3cMjahZ4Jv{^>^(2a6cVbcP%PUz?M!AW-(TvSyxbVW<I_BLs0nMHc?NFE9sA2(NQ1KnK<_bIOnaDaJ*hRfphIpf$F((Y7f>QhYf@Aj4{g|D=M7Ugx3CSBSY6Ia1ec!01oCIa)AEfs9|Y>rtpJP|OFGFvk{z`%B;-(+4Z)ztNhpBP2w=2g3LnnE~j2*9DPGFV}#Uw7nqU-5YbxPk2-gpT|bzPu{@P&docI+X$q`(FS<@sdAOw64rS^j$G{|GjYs$X$lCT6!U@eh>pFf`Z~w`=f!6uH$hQcn5_(lBFZ<-u>BJL8`cDGm}=Z5yw_G<Nr^e%oBOrb(72zc&oE;*v`;0L3HTZqbHX`a@H1fr5pUWN2+e4pN)g5`NR;~~hUQw{*nfODdO*^(GeMf_dGYV!R52(hd=oJh(|;*|7k@uhXZeUk3I8qqqDf9(W$#ZU+U9ucA?N*|=Jd2!rD*vFq&^DVg%1TlrEe|IZj+2&13c||tLFaCgAY7esQO<tpqT-9aQruh(z7DV2l#%p`TSP=dh%?~%cvYy-|tOccD#g}peeC4Xx`GJ%)Ic0tRw#fWE=|wx*lybOu(=<>L`k$Curo-cE`l~ad(-k{{LC(KZmsr77ZV9ca1)j+P6;|YggX3MIyy6BJT63C^}XPdP^y#lqtzdnf5;Ti8w5aAec1CLG}Vd0~Q0X^6xp{AMD^k6`%gMKicxE>E7>E{jceq(j#;a{T{mf!$dh<CFOkaDXb)iJRHvV-mBh!D1bx~<4@Y%A)m2&NjG@F7<(A9T*f>2a8BPSv)|8WvrNOakIHBIIF8S{^UHBeqMH*(<;almp;PV$cd~>nUqd}YC!UChPTnG+$a@{1A!IpOR^0z`vV{M3Tl?qwcr=eb9&UR+=ON!}AQN^0V;5p?;~`dUgKV_jkU-%7&k>Y`eg4b$u8tVN8yoDIM6`7e_nR`)rQO}>!~MViqsx!<JzUA?q59LhHmx0ZlJ60=+{{EfzJII@;XfI@TT^O(<LQI)y?k%6p@LR$vfo-Wo!I{>INf0tu_RZKA^h0g^UaE}Xw?&hr*s(75k8d<P6(r%&+&6t@}D_&a7E*j%$FS-4((MI0E!9?C?b-I4j)(>eDENFRjSnbC<z?~T}|k8bsI*xLBc_-99i98$u3W9RqsE#-hUpUyK?|%6=!#>q?Au3jC2Ey5MD4Im)(XFMW>{WM0ArGC8Q0XzWn}$Qp)L`%*5UaQg83fAsa%U-EjWXhmZE`8KOSp{Mqi6OP7&l%Z}WzpL^x|U-&r0kbl+-4H$-TtUebU5Vq#%u#_2^*=RuVQ)eYEk<|DwJdfdN9&j+#4)b%7yDqOP>1anfsh&}K%cc}|t$fUYNT_iqO_WlH({i$i^am@KaLR`g5f@HIVNW^X|Mp|~EUxzV?H5Z4>HM{j(;w3({Z)6dvF_pm#zkadzx%f+Th8bd%FaCSh1v&Goe+KIuC-R@aI~2ZcewdPljyM-c2yD;+p0PYtJsDKGf!Z@gYS1zk51i5KA%4btA6bc-@kkok_#mA#iy<6e*5nv>JMYa81{?BaE8fTaJCvr<J59YtATW-j=pNU{YpYNLAcp}x6vEl2Xx=jS$?%1-#zD4hcD6H`2;~I<`+97ZG6per%sDF+Ad0#=53L%(%FQNrmiBj0uBPXhw6{BKGsD9!*;^aTsWwLYV8l#kPrLe1M^b!KeUXjQ4PbO*pH>P1z8rgwNhk20Ko$fC~LuoVISN9;fqjQz@YfJbrB*e1#@4N2Ms{r!0@1%J+KBG;!w!Dr-3e>_PIzH*0h;Yl2pkukhK~P$BM9Ob}f*_@}CB>CXh8X5Vy}0(HI1ia0=zQU>IW;jKhgo7Ufd6W*L03DjAmx=+fFh)fs=wF3Z*B@?26~h=Ei;=u;DQbzDGnba1AF(!m(EB8$UR7q69Grqqw>#(*#;#OtAKN9$lt<#e=%stp8MjCz)NTDB1}VniL0Ri-#_=ukLZ2w`to;lP1|CdxWvi>rm%sdtLgcre~j83@D~2ctZ^7zJw;4~N2OA-HADFwQs}o@@tyI2UU5D1>EcO4+QFaYw=kITdw6%^d0wD#RCzNa*5v0fXDYYEjjTiHnK=OmwI+#=7Z+FL$Y29MVngBcGztJ{!?p<h3ga7oU^QwT>F7hL=6j8(?cz(?m?Va&cr72_zd#XM?G(BVpK;Vpo<(vJ6(lrSd9OoFQ-Qsl6G0ic*!awR{IX_|lk`V%K4{db9`!f**FcdW_h2AJDBCMiwdEU;q+HLV$`41dvTI2NyDp_;@LI)xZ-L%YyKM`}F4%eLmZvu4KP36(g;?Fr)|uv$4UuyHO)^8VtmRKPre&2fVQy?nHNzg#`zL!=-!L-cVgHE%nCrhPwj**n&cXFV0}AC-%pOiU~+zQC%HL*&Es_gRH|@*OlRL>|U0;uI0_(jSXIn(1y}XAsKt5jD669{AVd8qCPO_fC59R%!%50C9(ckvdkUQurTWS^FMbHI*EprWQ=dNSMR+8=NNs$cL@X|X<%S}_RmTBM4Z>0EOKddz3?9p$ftrHWSvH{FNjxb1{DB~pNG3JJZyz=LZ@^qhi~rY{hdMxWsF==rZ85`@%=OH`Q&>YCMq&;_@bQhAEfS-#;-nB)W7OiO_%hmIA4@c_Uwl=QYoQqZ?!E|jQ=d*`~Lk2e?kiTUz8r`9-mhlOgIE!x^v5y@t?lx9ZLRrY!~0ZM>=<A(sIQ4uw{SG_89}*aayVnA?9S=Lbb(Ws&;hG8*e`dBZ+l|RTWG+Oh)IjXFpo`%OYts8mv00?qk^LbRy1RxCpmUL|B~rQLlAt3VfKfAdm=KmIc37+ICN?dT277kcEkw#9?Zcy(TMxG!c#ict8xM@`;l>{a)=zZWH<dZDgfM$GMHO`WZph$Wt^UCeVoK!(mQ^Pa<M&`W0DO=pJ)28Y>3!^qi=>sYW(7A{#ZNE}bl#>?UJDR@L3mlD2_($hWL$tqP*qN~wG!Nfc-C=$Nt0+w*Gs*lmQ5B1sikRaR==qAF4*O?rQQ*&6f;Q^(VOCS^RHWquV`PDvP|aid;}d`VGv#oO<>Ew)BvHh4EK=Qf)vD|<!hR949-S<P(tn!Yr;#+jwfpLZErIP&||b~GvPrK~h;(nNIxQWnAp)~!fhb%f1*yErXUwoykT%YPHocdv#hb0`<5ayXIyYq0W(+V~P>Gw#PdqceS!cFNmDrEL8(gWj?XN%gBB+{#;0y2=`a(?`0i_V#gyEH}P5ogwvmBx@o#E#rvTY-H)&yiU}qmzYX!FI&ody{p(u6y}jZ+f60Kkr0Tx=Oki6eRTX(J2I|J&$XJ#1}l|yN4~u5QQQ;GV$C`_>ZQ?C5+OqLt8OjHSu_&oqERj`mV=#ZZSLIsDDR9r5!gV}DY636XrOmGQseeI8rH=kp?<GYyYk8{tA|HM^#GCJ$LaFBUxw-@QnhT8nUEH%Gdx7;sz)ZHR!Obf_<gRWbmdDSQSo3ryxZI$Q0u4KpF3>9a7KM9NW-6pEL~^nZ0EXMbte#BR;tC(k>Sl?bnU9D8XI^xE|&<D(V@!Qv%gVhY}7^`wG$6~?or_6oosti`n6Y~VC~uCHq_-d6UoDE+Qx$JU!zb9U&E$JhQg@o;v9=R<jlD@AQ!$OT|=E=SiP<b+x{3$m!(pkxrhZmSLUdpP*z<|S#8Sp`?gZ`G|wfu4Tdout`tQ@Qp=jgdb38x6o@|{G8Z+&62;5k*!hBYqFKvgF?}io?~kY)0U$1n%*rsnVvw*iA<BS435jznU~nrq7`^v8LIik(6|fL3;7eo|3K{6Qf%p|@cQFGfqyWPRDR2M>Qiv|7%o4^BVFyqs!6t-of+zz=umlKDfG<8z=LDw#W?rEm$`VRI;i6$c1{Nl8L52<d3NK&w1S-&i1K6360RoO?D5M1M0wq8?Be;M9RKOTKzyb*?ya-Hy!GC&0W5}P%@AuIMP5=Ryz!+4R00z2W1Z0E>NWlXZklkN_3`68NB!UVdL<|jJfdwT*8Dzu)M<HAwg{&ilh(%xoTp>}XF}D&bJfH<7MCTB#-YcKLUEmmiApsaxz#_aqOGYSR0!uF74Y(E}36Q`oM2vy9_l!7l961?hM4?}J0g;0pRbU>Wg%hmcBJTJRqo95y*UzUKIzUy36cm&KQc$QNRu$9&dO&`xC^ld$^!daF4f4UKfEH21JORYo$SfC)ik~oQXbZXF<wSL5D&Ct?(u#>!f(Yrf;$Nn~(P33Ur+AB3%?*-LR2Ki_gvU}<Tv5=eVH3eTp3KF2?TObFvZ0242xtrXv?;ntkaQx3XfBtJ2CQJi0t+}G=@L<7hbPR3f`qG&?~g(h0uoH<7@!;_>{G|5x+8`;pSHPbg+uWv&P&IL#dgJP;SEDqrw<Q@MHrS{oGnizOJv<m?<v%Mvfc09ZD_{Z>Cvnl<uWQ$rCg-$TLuMP%V?98IL^&v-DOCPE&Q%!&Vn;%kwxe#Y_ChXiwHXph}{cp@h~<XpKGvk?y{9gLMV69*#@ItY<5%M03KA^DW|L=eCiMRpXH-KBqT&a23!qUmbGq!l{w2p!^|Kbpz2{x)JBFAUm+NxS&1tNiC2Q|dHY&9oT`!VX^mJS7UvF{53^=PkZ|DlBp{Y&kODv%tN0zEN0>HqWyu>lgj5cZ51g>!Z?0x{jq0pk?vf}ZF!De+K8oxn(zGF*d`xOtzOPaT3DU|39*ltA(!N<q4y&ipfBz!}6cY##+5|?14KfTMLqy+8{T^$kqYZ^*B*-y7mj4p|bR3fIgPU+2IDZ}<kw_xFS7OEM&ZP_v-j0e6pIYj0Ue1!AP_0p~>z*80vIL*U=eG8IQY5y!)JUGcAT3^*+1&$9M@UqOTccTNTf&G@^;lMBknkF7bnh}aqyxa$EKMk`L8xTd>9G>f0K-5492^hHBQlXhAPrI=ibFrd!H8ANPo?x|B}`Q)gd}pnAVdfN1YiIN5CDK$c##$a+)nAKy130|yVul)ag&)Gj*V`UPg5eotH3cseqTgLM;2e~DD?KeywF`a(Wt72nrO4-6={SM$n)PirW|T^&9;=r7C<A)V_N&U7I*q~N%5k=9il0o#=sCk94Xvhe5~l+gm8hRLj|c^2S@TEB{Q2YrC@|o?laSAvmcw5{KmAOYVVOmE!nrkW><B)c#dkx?sED{GnGqeD~D@yu>>dU9~(?M?N?6THO3XP+N2UA;O75Lys)xbQvS?|LqdUCN$ndTmLxq~RG}wA=J<Ut>Y>J(Ha>5{nV&oY7W~!+FZQT;O=S+|;w_XIbzsUYiNrfkNNBdpq~SLb4e^h;rFuQGGVj<%%X@o8EGkzyUCPHCV#0q~<D)37RhfvA*CfB1FB7HRK<?)-@iATNi4g8%^h=2#u>&xELqQWc5WzD^nsB-~mZc6hm0a2ZOkJ^EHzivD!MrjhU2+sBe!kukhd@y4W|O8J-rroTr~;fS6eOHgJWqk8?3{OS7Y4=43k;BgYn0o~nLiBEeGv@u2$xE3a>GV+nCJ>R-&Te)ET?jH1k`G_RbOOVD2XT$Q5y{tbhRadx!7jLnrSe;yB*bZHvnW#Ag_|I!n7d^_xy&fhN2oBi#CKQr`l;EGA03N_r8!+EaC@FYF4Tu+~EoF%E}SE!A~|qP*<yGxMuwRMQ(a+#OA=Yza1PNdzLSol^Nrt)cGnQ+qIf@vADxVAz=RSURkIp2%IRmeQDzFq;;1pmGVH>pnVNdy*X5o^?i>Mc;@g{ML2f7ANu<+oF@3re3~LTM*xVv>Bw$BXHVS5G}_N(oke{936jbgIH*lP%MR7Dzb}I@M=>&kqWyIrwvL0&N(MM&=es+i(*k%?m6~+tyj8(ph!Bmm@iq+|NEa=g77NEWCcw$QumlwOAM?Wf4(f6Wm?wAM7vY&&!<Wc>j1uU>5bFBMRLI}_+1mV30MDF5+1+o}oJQp$m~RSb1v;yy>aY!hVH2pvqQoJKAl-tv7YC=yu(?ZwmKN=lWF);qC&G;juL9{%yh3?VqUl*H(}T${kd?Nnk=4YX#F&<m=Hp(^s3iv;j3G(Lm?UY7bD$R+nz1fC2)vG=dFBUzEmH1v62&0O3(Z+!Tz^gb7JU-|A<kHRx&tkJN;2cI=R>r@2e8u3K}r9-s@@z0C*!@wm%UYq`CJFx&L$x><NSy!ILMd{kL$u*E6cBe`Ifsbw~V#sd{Mk3$w)Olu^n+F$CUqx(V}sT+$3tjSve>O3Ri)_>D1L`1Vp!#5cJJyLrK0mKAhBzNX`dOy;`8coCX0-+rV=yuoG!AJ6oFs2ZHd;g=AYrV<JuVe~p+mr4I`_3#l^szTZRhQWc~t0{Fb%yx_7!43&hvoS0--?8u}odF-o8953vp5P9h8YFr|DOu5j0WtZHrHPn(?sTbn~SS2__XA0*whzzltoMo$8L*|YbLq_k>Tl1JLnFG;XZ5Vjmaot}T>7}d6KMl#j;Jgbh{>QKhHkd5rV05`Sr4_RQ8`oR3C(5|ck8It;T|OH#gPmQcE`}wPF>^#I5pO#FpiM5!lp}~UPWNDImScddfl)e4$_gn>|E)%NTE%Tk`$%Cc6wF*SzT)BJSZ>SEOHz|fR2WwqFnxh_$jH;ormg|kpCmcZE5@?PMUfNLfVXwtIz5L7kj}CbzSAcbpENl`M?VTVyc^??&Nio`Y$esd3ggeB7;SRH5?E4=ZcAFMmSKKh!Pfzn0dU<pU<hUf<-#_3Ew!FL3b)~z#Nl~_fS(il3p)5Porj&cBu%qRX%7}U4kSR@PHxBU{+3_PiG_!g(_juM!G^;vg%@N#xV@OQN$w(#vl4lV)R51!%l6myYS_x*+EjFdb<4&U_SonIEF}XG10c$|Vb0MO=n9(*TljziNx`8X>V#1}pWl+8{EAeG^>f$0l!Z0^kexWIJZ&3MrA+I}%|z1?tHkjwcMJr|%b9ymf+DO5Ma{)SHyv!+`TeTlY+k^$i(kq6qTK|%NNF8VjB?`_V(3UDPY%Q~iRefkKa{Olz*S<72{BREi1|#dm3&MTKx?Y;att&R1?%#QaQ@#76>^zi8sI)vc{2pJ-nZBoSk*HGwH9ci$T2jDSkpCIu}U9r=vocxzXVO&cLAp1%RA;BWo~+wGXmy7i9?|Q6A;PWuMq=k)DbO+=H5kPa&CT)puFQGFxSu54i?DnQX~8ov|EEgh+(YnKGl4}ACSFhsb8)9bUrsMw*4KpAPd9F=ix;>mfti|LkjbcCVZuLLRipcx_`gHLGuekWQ8xr7dr%LjZb5?zs_VPKM5`lmnctT59KK>-SA-Bw{^q_F*Z*uDH~wOygIGD=D?hSWC2y&2HEA-J!C$A2umHV^?NyBGD+p5;2D{4nd#(G$Apc&_|00!goqyo-c7eJ?NwGsMLAkro*7-d=|-(1V78d|eO;i-mBIT^Knm$EL0{)@lB~|tFu$xbc=3r99`lD6p7o5mXqBssAW|WdPFB`=$7QJA3OzMP<ckwjwudcZk(diqp*o3t-nWa-7Z8MbT_#)2iw`c;8;(*l5+ArqPixcx6ytIZ({0vQQL5jJ>`Hiwc-a9HY@+mgBZsaUJH9`h0EpWaQNWlG8}id<xsdj`%+v`IxuxtoRxnQU8BYh8)Tgp>WiGN!PdtD%=DxFGrn)wb$~Z0hCF}vOLJ=Lgk&JFfBXYQa{YXi)4!td~vCD!$w=B8?$VklW?@3-%D(o7ykoG^+B}gBGz9Ix>wtc(vlV(NZsSp)zRB9%9gxjH_PZ5UwS*cD&r}l6r)cSDxQENN_YgW_lRACpL#&MOT8u_@S?~QImL1m-r8xNM<Au6xm6j()R3?o2_^nk3wZ9mb{Y%UZZMxkV}QBgx>#ddK)YPuwksT!aV{2;F|nw-jvoG_WfmTZ0K6^0xgz?K?vOhOqZwkF~F2G9Y1!Vsn^%OsV#E<W9;&B`k4er4dkcmFh-?~ezBJS}Q;=l_n`SNw835mRHsH-R2CP}{<Oj=42c%S9GCVONtTSXQL$2S~RVuHbA}6I7R!6s>g>FZ!p9M_IE*p1cHQOLt+1yy9!eXawRZFeRBY90P4m4YUQ2G>Z5BX=>$#ZM9Os5||>J1#i48T`G=#7WGm_epe{3;?kYUp%12qYsU@D#k;VkVXUwKM~TUQYxPn1LRK7WTi+lAq)xj<CWdCY;I6*!Ve*eDHk!c*cGe4yECg_Y*tnjKu2L<WP>QDK1V=PwBwU|G2aiCBnpE^UIy8Nb_JIDusJ+_|-OYFKyFRy16~=slnE(Pz4g;~HL?x`l#UzCDY?^&VF?ehzfY(P2(tKWL+kll0X$*KvvWEE6&Z2B8FjZ~yQm<Ond2Tg1<2yyR#9DTKOXrsBaLuFFi4c3mO+zox)%4ll>>Wg*LYeyOc!QnK^{@{ZtBP^-LJj<`(o@sHj<)_BSdl_C_!?P=7xI+?Ja;pWG6~cDAqSrgLXze!=oiz5bNdKioKlHxCL~w38kLdg{&yF>6Lor)3OkriQ}F1y`ua|)=JG1d&EEQ~iRO<j{hEQCE97q-In<NCangM4kgS+mF0d+UuO}T{zZfzl5dDrLHcBuB3^{fLH2|i_{;IbK09K`E!(P>jBAfpr!?6)>RDK*wC_Ws(?=`WVQE-s9hZc`h5hMV!vNo#YlBbyHL$$+h@IuwVY7=?6soK`@(1x-y&P;H^1X}%b<rgy5avjRzx=R&2C(RHOH;7Ij2$C_)U6Oc7dJK|)uu<AMQsw0tPWYzL<pd248H&hkut8oy=m0q!Y#y2oPrDwLgtj_tsh`mWMQNC-;glo-+En2NTfbi=z~f3^Lv8r23JSF$4l7O(fzL-_hwm&cpWvjW)=}Aa%rpqN3!#y?GNmE&#7njXV<5`^KAX8Y3+^R;V`qQgVYlz)Bud9wnC7sfyFf9|A1_J`Mu=s65}|!4d_w;BxL`mQwGm<J)3o;3872U1SS>Y=iRf)HKHH!3p1<UNp^R0u(^G}#s6R|ok)J2^4%drzQEtXayngnQPf~BSDJh`wMV)wsgN+@M5O>d*ExriPAIcL3g|}Gz;cModW+>AH#=w&Gp%1iP%c3V{lG1~32VDo)b>X-eA-SkyXceCDy!G}<u%zj-Fw;3;xpwc01P~NMpuZ-y=$B1|u8tw=iQSm%2}*@W(v3YL8o7t!tWK3LS12rAJEnk6ju?zx-ATJWXYeR(La0$M-AgSX*mS~wkkxUi&D&2{#df((htkCRM(KHO!9i&m4hD8mmG8n>I|EXVTHffUf7Uo^JPY9?`HWLBWLAr`QZl|Jof2gpU-nzgTm{V8TB7qlrWX)3vD4v%PJqT1Gt}Vd6??f0yX7zk6usU_VrJQt%qoa!hGQ%QJZA?fRb%D#@uk9}MD(b)<j&PVEfFK&>44%-1RWwSC-%&a*N_t20aaP>Kq_=1xuad3SU77y-oh_Ym@~Ar)dvQ~0bMDSg;v}1dUiZf&$vrG*<yCa$o@zcA3e=WfdJxgCR&Ou@b}n@2nr^W=-M{zmY0asP=6vUb83Ax?|VVy5<Et0K$LjHz;s3Ee@x<uX+DhOn>c*9;<cI+K@S<!yVIynZM9Ld`ux~eZpFdeVN6cCOrLisWUpaFB)?88zTN{uyrPQ-Cxh|E9IuF2zU6=I$`m%|H++nO=+R4#c6Zr<NRnOw6K(Wr@<+Qv7ZT-tfp1(S0vo$}DK>1yik}jvBEM$R=BfKD#;)lz@}cXGuO*Lgsepq)U2oAT{yx2dGHr@H5tQb*zVXOR!=)f@88Z|*h;%Mg6<L?4u3=nYK~}fLLHnz|4mbS0i+r6zZ??JQs-`9w)j78X>slLA5U?{9!N+u!xQ*%(^j8+tX2MF+5&B47vCVx20a@8F!JI6ngfNJ+d>tTFQX}9UhZEA2FHh?>ANhc<>!!I6*6%_PlUn=f6>?;45X|gU?M|JP#^tqG8>3B>M#RogcBj-*I4)qaqWc)Dw~(y>gmJo%63zAS;)B`<TJMk+X&0C#g{=tc5J$xUZoW!<T5fcqZwEbv2=tOF#i`ZCXLqtM97d3nAeOxxiW5#4FF}bK$>`m6wBXWuA3+y(m}(9#EspCu>*DmCjHe-@5F}}Qf1<TRMdKhLKx2s<GC>P>2mgy#s=<o;fL&r!MNVDC3nUY=&cJ6&i<i?n?KrI33NY3R{vYO%E99wS)92I#lSXq-ZzeMEKqgDN8N9nRC;c!F+wyVg(>|u)4%Q&Ij$<VrT7>xwgMgwuv!K1}2$+@I{|Iip;;Y0uZiznMas-eSN==hB1+*%hE5D%X{f`T%9H`hdC{lEy-PpgOhzeYxlZ4k-;&>)xde-H)Q7L}9Uem@PfXOrSLH<u;>R3$bREv{bZJOjW0V{Ppk~klJj530BL@>-LI5v0lBhj2nX#3N4f{l5!G55YaI4=u6>Wjy05<5y6lUG0)SZ`jqWAsjy*)sLx#RQW!*aYYeKzB0euyxMrvowH{#5x84363yY>k2Upo;&j#F%O!IW!3WQZ#h3VhW{~p_&_o@!qu`Jyj8Q~)~+_uFmD}0BtFU51u^$4;@U2hO-Xn03*ARf1@&37v#K}OxiNDPtSx<hZQ?VF(3<<UAs<aylRyG=50F6URhM>L<;lC?*rp-2Tjib|=^b_BWkRyO$OT6^)=xFr2)=ZB(swBkNiaOgn`4Z}kbCh!T5thYY9TrbhY4}G(b=_DOf9794OSEUEi1~92cu`6k|bn6DSO>KG3=Un-r!~RV}A}WB(^Oi4fJdyWXFh2$r9xw)C0-acvQ^om>ZH$I%@ng0##?FE!h=wQc3>?JbTYmamZ;09>%jwQ?H_#ZY&epO)N+%u{|Z%H!64Yp&z+Fyrk%xc86;yi4P|ypR#wk4ydAtp_9A60_V`xCQG!Sbd+N1bc|e#j{q6gNs+&tFh3o$Y;X%{LsuWziP)^PyYSQ9PsG5k!319MWw=!@vzt%xV(jQCb-98OqRFSETU#e%nnBjvQa%b3hMUqHy0oZ~z(AF1|3dz9QCufolybwq&HzDa^TKK<LwJHEbObsC@ns@Bm{!i&)CZ+hdYG|4*($O3g=7{aMrJYHrpCaI2Pze>6`({mL;0+Vv}7-11RidP8_sJ{iRh?|Seeq%eK!_4lhVE!dtWe17Z6qO$ZT7W3O`cd@t#@$_N%m<ErHatN3QV|3b&9hu%Kr;!&tUr%Q9B|%E*o1Du$WESF2RXn(^2s8#i5AIYt`Q&=r9liGSCU*GeE*;1bTq=0D<aduuD1dcS^M9<Abzb~zIleP8si0P$lsmICcNov%N%hL_S}?c3>)Nkof6$SXm5f4QT@$;Lb-(SW~)Sy;sitKx&;X+{T2t<ewLoxFuDCqzoPKf0(rsqt*s8^8+!VK%i-S|vxmL57)c`nI}399B5+{Aar6V;A0TAWx+8M^MeKWV>`%fOdQmlPM2z3mcCIi)o{}(i`a1hMM4)>?p^&=}m-RQ)>GxAjMhCY5{p&iT<AbxkRl(wV(VZD>23Zq=eg^s=jtzVv+^e<pn$rM3~N*t5|3Z5r??N{lhhfC}pJL3js=%Rl{vDc<|Meb5ug=?~?esKLL%H^n-d|1(;b@(KgDy2_I;T>gu32Qj!>K)j9l{Y*wduacEy4$92&lUBDY7GRQ9xqkt%hauaPk-<!`t5Zp=WFjx%eqS9YjWrTMVC8;6bL*wB28VsA1-B-}8;sPy=I6m9(l2d}WWx<kJYY5sn0sO?(S**@&!?GUDi^p#iY$PyBT!pq|kMyv>D+@_6oyEwvoMVa=z|?3qWg|7oYRKD7CV5jVva9&cF>1de0Wu+lz$QhMl-v=171fs04lm<Rw#6|hspx22oN?2R^-!w7>f*vgs1Dxb4p@gQ6yAIS$6UD$|JsWxTmpxC@sYUMaQ07P%cNyNQsAu<91~HP(iOF&lOTesEM3xzJ{E<sh(vj~;qv@cB+CT;EPiTB13X9%9`Ra#qvC}s^e#ibRV0aXZ)r0^aC)j;NH3hLf}|_el<*38B-D>2KXQO@tL5=**1gBBF?O*pFg7VL(M6#$&GH!GugtwBvg+%_IL1z=gVC!HDTTIWb!AG^I@nJ{LN*0H`&^-B*hZw2#OMi0)0~r@k6_=Hw;zOSCy$HlOLD2<ksy{kds;F<e4SwK$Odz0EWpz~GZRUz^e$!~KkvX*cXWto@$vKR#chsj;OVSpn5}LxU=&f@0J7CKjc#?@7P9FyFp+rfGlZ=EeFCxb3jbBw`VvnLVx>^oldLAQ6X5K2p$FVGD*8H?@=%-GE$ClOe1cU88L;da@N>eW^Es**W8%yoL^fM|CNtn5VB@-+ak}79bo<oU<lhCM&g>EpB(I?Qm(W<yB9?0deOW8e$Q0OIDjk7xZgpbv3OYPPd@^HW_{bE|XkfjMK=_Yc5MVFYu^}QT@4Md`v5|Lq*PoA@T0@L2MyPz>dpdH8Ii0|R+LaUNeM(NEUIv?PP);yld!Q-csc8aC*nb)$DE8sMph_XWy;-}33kI`Z-5!e2yo?ol3lEyykT^5&(0(In`8~N9Vh+t6NL^Px`^1u_yO=pRDicPvL<1rA*s)(F2!aJ=u8N(V1LT=+6sCMYhuaUwrteK*QTk0$&a7cL(^8o4+D;-MSogBgjX4o9o=IC1qxqLRC{~uAkZxl>Ecnahn23MRqb)~PCwDb6TwO&+-aDHV&)G!yzCXVcbz*KUY-~({DaS>R9mSDhsVg3b-lb)H8G660(SSzP8)gcVNBY`|qtehYU;+1y5S-Sa3uP%R?EwtK@&TO)eAE`~J8CbA_0itEiIacqQ{Zh9F8~RRa%~3f7p|=uq79<Mio|#?)pF?+_aWT1u)uG$HeTtDMqwisitDXZ(4&-|Q_>EUk@-dc@#76clgi|dHcUUH({joo=J;I!@|}f!70L7fz2#%rBl%nK0VwhOVxOD^GMU3UYznbw@@RtDYtMR6EnY)pwyl;1bSxV^1+7EVVG%g^r&6lOBy|V2eT+tV<Owt}M-`W0_oOOcu?1?bjVyH=_2wCGUlxPo9OKZm&rt&TGHO`aTRRw60}vC7Q6C|JsAB>HD%hn+4Lmm!^=Y9&%YJs)-S}d85ElvceXci18^1O(AP3pheCZoFuPfsNCjVU`pu>NCH{gcz)HTci0u0pXObiaguw5?dd>Gg5EP}^6S~4?xydw~4B?i~*`%3B){TMp3E0+rjIs2uY`hcMm-t8vtkxl*uXhY9ThXp%9_!R-e8EX_4N9s>0I0}kOr2q@Q;$LF|fccAET}CGZprQ4?#kORgk-Ua@HaZ}D0Rlebvh_eb9}V=h%pZtrN$rSh1rc_Wf0K1Uv4@{Zrp6Kh!T@=_-jZLlk!54Y93`E>B6_f*H&&cE5fN!unp7QxMijA(HAW7uKnH5czoPe869*0)Tu5Mmt!IVema~SVr>zFwB4YU`GB45?Bn!mH#<N}&phR>UI_Y<E-m}}7`&}|;wav>3+cQ*?oHTT{=<{iC9vnx3Iu^F+*s^^Xz9PE8AMbAJqJ#h6jDT@7$AE^W*s*Rt$WS#H&ug(aw1of_V5vr3vNYp=010exF-c|X04qjZR8>&_2X_3&xbpGoy5=QjXft^T8#)I3HdId>VaV3qk~t;PyYBu8-lf`6f~-^)VU85z)%kr}wn>RrGWtbJhs$G8bjk%=y(roPk9T~;glHPU9<xjs<Eywz^J&{J{k`fx=0FUFE~gZR!8IZuX(qZuhWEflPC#diRn2RA`CpD~U#Dj1?74jUzK|u&WY}S&+WfL;?~-)Q-^zmlt8GKG(WYCFyuqZ5ImOf}0K>W=SNa=)2jb#Wuyra(9*E{=Z=+XL0G$U>2{4BtiJQLQWf^gD8xcR(oD?e+y+BQ05zCp?_?<QC<)hwCub&bIatN?C63Cdc3*#bIXg>)}h8R%U_$IA!uoI~b3wfM~LHV-|s)O?A)C33E;=33F!;+=azd^J}{5T@^6_j}2>b4thD##NG4aNM3mSyFzYMFD3w?I$=F-Na$W<xen>F$JF1RO;AzA-Xf*?qKCc63AWdFtMI(d$zHoD6r)nPL7Kr026Ki+QaqkXKOMmVg~%YO<b}p9|Y*$15SAZVyh}=m@FoWSx+{<ozuw{xK{<U>JL2QCYYLc_Y95rW4JKBX|0rU%@xP_Nc{)tj-RUcdb4nMX?mm5v#Y09I2+L_|6O~m&x4dV!2!W57WgNWh;K=H*l{s256yL4S^l_IvY6M>AV=cUrYnVO2@`ufzY_$DaUkmcpceNEsl-^3$EJ~0C0dF8KmV<snR->G+b13+B+hn++urC+(G;CeQUfU0RSSz1vf7~Qw9?UJ{^nKA?yZQyGaDoBY;r7y%O_*?Fk7}AsMy<CqO*cM2A_5z~RzF$SIaoQBz6zN9I$w_;AtmV*-E?D+EdE!h1w|_7HV(W~Tl-Yo9H41in_Lx%`68MaT5#aZB97ZW^E8D=al>IP9<#e4!3|0pjyE#r9Yw!*GQi!=f$iJP|FlRNmoz5`NgO&4R+q(b%pWNqk7;Z1YxLyFiZ+<e<G%2F@{e68h7cmBxQcH)aw|T&P;e-)N<VKq7Hjc>Pwdp4dUXk=g>u&0D>Q&inDr1@$SF9<UFJTuZ(J7Kj&#9FIn&Ld_20TosSN>uT09P?FM!Lw|?CxRjop&<*A(;{AsZHI?)Wu`fg<?|N=b&@)m#vC2WY$Sa!AaJs5Uu&To;&g%F>JO#WpQ9S?fT!4u=x4}&i2&ya-k7ht=!$cL75sc}_t+9{2k?rZE?d^mUII_MIK+w6PPFGXH>CVHx0e*v}Adb0Zsr{V)s*wdtHQUDk$A2g`yoQeh$rnH^b`kA)2Hau9dOLI5$~<7=$l5@W%~Hm9PG{l$FH&Fo6q!T>uw5n5Ecu@FovuJlz*-l1&z!c`5C8>*97C@ZV8=gzO9(so-~n>6!Hbrvw)vQablBw8Foibd%|xB^Wb-kkA|b>2V*qN-6_GT$(|xxHv11LM?)9`XKgWb7o4OgXq@!JQTeE?yPe9~RSA%zHr%NAY$VABeO#otN>AS)%>Fy+LbWm^cL1)0T9xh0D#!`y(SQqpnIz~dIrby>&q2SmWG|xvsC3qk0dD<~f2g2zFJBb+-vY?Eo0kF#zj0^+JwrM((2%v(iEbEFCG~#%O%0td~f=O#RtLo+TUku8(o>NHd=<Pw6hq^!?B)M?L&(4l3#mD0O4W$uHBx{PqH=T^8>1QQV<3Gh+S~z%jcPVqEz?|LSr9qiSh@tws{5D(Q)bE`bP&Y7{lV~Eo%re1xNjFk?v(oZ67cj!IP;UlO{;T56{FP93RNazlngSFIhFUTG5z_%7?poKNyAqoLmj8BZUB89J8x%e@J_-~cLC9>1oT@r?hbK9}O~AEr4e8zh@F~EcykQ6GO!tAj6rvm^j&rtBZ7xUEpa_LAU%SOM?o;3(AKEt0S8>H}OHy>|K-kmv*jq}#k%V*!rHl3(biKhk-@zI_5D88@ssBpZxrNcSGd0iFv^EHy)4@=p=ddBJ8Z<h~5Xk$7$BOa+rp<);z_{CE-@s|=zqCx9To0u@P0WD_je_O?4^Es)E>A`y3IUn|Cd4r#__fUs%FKtI9v>AsqX>rz$Qk8%bqA0N%#$+`Q=GA58!Y$|%-?aU;$34O|2Z9A%seBtek?OIqmJTA28xsUA{~^6a=RGclB$@<i%`vg0v46#FY0n~)TO1U>|xvkl>y<uHAosq3Z92xJurGfg9ANFd!X-`gjE}YZ**b$V9=3l$R_U-VpDihPSmaX=WUD3;ZsR<+!XpKJMsIwr@1wU-&LI}kr9bEn)doDv|-KNrfBtb41*tvNC9<z&bc9wHHQ$cbL)RJ+?+e)Rzza)mS#d($BP~ucUUS2lZdoapI_QwBuV=X=F#;q>9Gk^IT@^B@haE~(+t1f)H!zi>6v+gleXi`RH)rrfRQTwn81(O{G!Zq65BQxPz+;r@(zZsv`Y&VSLZu`Xr*(K6<tXRPxawk!I1p{Eia(1&k0xyC<_g@yY<bL1gQ~mr!S9LYKYjuWh{d{UPXE3qaDasa{t0VFKzKHG{R>k7#cy6AJy7ZVn^sR!yhz(70UI$Pq&N-SmO-hhL0v^*vEnMG5GXzFUO8})@cRFCw_Kef1dw9;?Y2`ymVOjLBl-`_q0d1zv=f7;fwW!tPQi{{9LfSv;o|vj?;DMd|g%zkfu<Tju!vR^i$AF0=$z}lwy0ZR8B{Rxl8hL)NvJ#fw`kJC(Cw9HQAb1M1ZUMTF}oX)$dq#eo>>Q$?VV_oWV;m&$Q8BLB7d-ctTZg0TZqRZc(-n^H9;WTF6k_gL^R8|30XsHEsM_+VMJ3MKE?^q!mUMmMD%SHEJxA^k8ApQ&?&<TXmro@bMSGa2H~!t9}Dmq@YTk?+?Gkjk0mrE1v$m0WI{S%lxQn?8b9fIBLE92B^c;s=M*jKOmJw?zfq3KAGaQKwgk97Z%GM5q2!|011MW_KPVQLjgjr<Y_wzDh6T)<`j#j;iRaOAS+yll<>wcr^TJ;YO)s*{!DUJ;r084EDKJ|a+^a7;qtc?p^Tb>4d4fX0AoJeCJ7YNfgAgf^$W;#QKljs_5eRzGf}UM8tNca4J|!J4K4P=Hkf&E3H?$9y8}FCX(~y`fMC7kB>XlOwA5=%{?oFgknM<Il|P&(_Xl%>5XXVsb_p|v2K=YIdg4^OF%?j!-B%DlG8+cvpmPzys;GF`EniR1@B{QC($Ll^@(9~&t5!)dOeU;JXp`!`0e4lIq_Gg_5>+fEl*`6}%CDgTr$4<%+p3Q?1y6Y|4s`$vs%-KPJ%C@=Z=gP-MrQCY3pq(tmzrjM6*xXs^Aq2(b7l<kezO2$2qj`aR3*62bARkF%fsT4CZE}tp*QDb_BU>Vz_K4-5uAxjmv6<$2ij)j<`L$mQY-x9zOd8T@DP|xXnBo%X?appb7Yc5j_<!NJrz}hC0kes+>(MDNr^1tuexiMZO_ORx}vT^Ui=+M?Tn<&6oLzchy}s$&vC1*GL+=SuK97^Vym#yr9|ieMLF`}Jj#)i7Qc-?KYum=GTT^IQSpQiOjw#)`8-n#)|0V;2Y+tHs9F6u$Gq7pMXqEty7a_cD~x=U=h&)&M(4qd!u@d6%UXhdy^dAEuVYcSSRXsL?)B{0h>gF3Vu7uNOU8AQq7SAby|Qfr^pELns=HXoD`h`-el=)tDjTj`^+r^*IlmBw`G|>t(F6@^#M!7S!F|4!jS1WEY?KtG$wKs6UF=wN1A4ctdvxzD2y1Q#@ou0i3Q8S+<ulFG(<yHUe_t0lNj*UVrDNx6T`jQbUVB|cpWuhO-~|8|cE3|!lYE_7q%6jcwBxU7^IJV6$`odJoIZ1favuV8Sn&{mu7eOgKVfJ5!xQl>I=B!w*&T4)&eVJ!8?7yz-Lx&lOnx^(z4r_L`<6ZipmHFfG%rk(f!(q)0t4Gfs!4BK#qIG=*3)){s)zDf8e1_V0;HaTl<E!nP)hB1uMQ}HKwFkydRf>Y9}^cH_FAe{vRE6iNeh7+N$F7!L(H(xcR;45ikLDhmM;LSdF24*oOYis6^TVq;_C`0OJu?WmvsF2Ogo;?Mw(Mr)yho{16xR=8YMJOW+3%a4xo<{I$OXFm5G&2yZ_>l6i+<E4U){bLNz|WBhWfjVZ6L5N}pSc`|dNb=>g)NXmX^oqQmkd5bOQ%(;z9lV<=&$wJ~NZnn6#Q^RSVXMCPMO$3MxamTceO)3UQ7&#_bJr9Z5Q@De9ITbUfOUO9?-{W@#aR(51T2b9oq2`Z4hH0ccBjOyARhptM)8UZcX0s=7O8Cor6p@cdwGo`zvU{YIo`ChCCv{$^m7rg`5E(No<2a4Adi1h?Ug5X7A6eS?=Zs%QRE#Pfgjs(2<p&){Kpe_5p)&Q5%2B)!Efy>q;VrMiUU=yss@cE_RG=9y;w!88oPTVMpoO|;%xS%O-39`b70)&dy3$ky60rEkT$(h#2XBI62=p(hT`B<~MA$SYwWy_QKke+!~>}}JyFjcylL)=mL_@>6WuK5)Xehvp5cB$?HU;~O=&*Q8)NqA7WAS56c>nB`B2j40e9-ymNkPMg}d!fUm)D$90o6r^8o9hPCIl?{kPl@)_<_>u<*)!bD%?^yCRA%kuDVav9Q0iZr9@jYcRDAZyaTAi2|HR+`E&4;~wJ<?+9I5{oFrFJ=O2LlCgPQ^0T9Mtudjh<QkOO?&ZZI79t=K+hXGQ{FV_58o@lErG)C>Ls+QI!EF5Z8H-<a7AET3d!CW7j|<<@|!D473=mSb7y7aejD^r1TqgnsbeunN-F+f7vN0#9LF6oNWHdE>f(HPz+V-nqHdx+Zy*KBqJa+@TmVByZ)RpS}Ebod0AN8)`l=7plBWxD}I)(y|8hWLy@dNh^4v!7TasGjT*!HwzWI;G`s{i>09#{#+AzZhjL%WkNgI{xbTh`$NvIFDPLEDx$qg7m!oKKA;evlfs^gZ^_+fI+QogE}`bT5Pz9}85!gLk?uw{lkW{Y1~F{vKQhBVjlK2LKvJI1N%tJqwevFY+9MVj$STAB$EHO6rNP#bUpC>*D=jt}zKo$95rhJTaUM$mUVPEBZ@FZ;I5bT!$TPR9`^{Xp%Ml9Yu&+75l}^N_3@<XZAWJb49N#i#z{D^CO{b+3Z{Je=ekZt~@d5@fPUsDn-i)EUM~k;uC59j2)0qWnT%Ailq!Huc=maBqaUIj%!(qI^qIecV@pMLY2|#?cwu!PYZkzb%Kyb*L8g6K7`<fjfsLe#0*AfGU8;bJ;P~;G_e=*flORg;DFaJb#q~}eX@FG51jAAGG+BxL@AMp7hp%{{FN#URgY1?x5uuu1AXH9DLXu{O!72ij}9d!|#zYBbR$lNt7wo4NoWK^W8?z&S;!2-2@?Wxx5FWDH`XrJulpw{Fg;JlHYR6W_<o;;Yj6?k8&t#`(Kjr#Fq_;du&D!ckl+H<TsmO&pmT;F7+&2H;!y8Wh{tADxK8XHk8z>FcV_y0^3T@9Jc5EsM@k5|`6*Np8jB5wc@E!xr;pzfj1gp1dF)9%InpiM!%ak`N@vE_Jj1MgzKSQtk|nY0zByuvPqQIbCY9L*a~r8Z~+wi#lfCO9hN8p*;82CF&IR=DCJC1~$N$OS_I-zk+{qVhDmEMjs{FT4%*lv@@zUfzkZO1*GZM<wTUzq}!X>w+a5X$)a_>1X=Y>6JY;4s_gtZ)h0O5w7zX;c<|5Ec`cfQ#nBaCP?mpIuI-wSKF~F?V=t+3<iC3yPaquLA^Nc;Oi+V6(m4qoO0#$N|P8}C?Wr0ID(2tObhZJbOYG^+54Qq@EFb(oN|mx(UXkHcp&O4mEX}_OYH$mnN@*PEg}F2yATnV3Y3v%!w=7XOGDnNF=bsWWd#lCO~k<taKWXeb?$`dtOEeAHkEz7_|wh#Z{fz2ov4?$U#z&WNQRXQ#0c{d9w4;g1O`#Sn>?7AXB#95>Up8&&10b&*jdlu)uvn<S);e{khH^NDc$^mvI~!eB?A3X29M?XDH@X8kHuv^+<q*@=}{xOjp_@qy>IPu=Wn=L+yys_{Ep!7v8a$(UNPr6c`qrblB>)@hOz#w_xuk=v~x*~WaLz(ZeXsO>ikNhhcN!7MR9|y7cEhi<rVb7i2;33k;#L!HQ*WQPtaXWz3%DDWrL_hLEUQdhh!3VHbXyHx7y0fj!a+Ulqkzkxg%dlG$0kII&$O3St))>Sc2e@NDJLKek1<EAdA;pqbIV1i$m!!Lc;1Dd4c7u2BeNAc~j5bdt!@+ZB4ZV9s6P-W@~9}tAxj!eT7nsAF6H0{*KdXoHh#pt_;?HkT9PMV1Pjh`8%c#`-7$Ste_N1RgWMud4z-2WQOOThhQ6hU}#z^1e?2+83_~CcpW%sm~2lja2zQPY8UYW;oxZspTr;c^@#m>T=B)ZPDg6X6DeY_HM&Lt>M#yQC$6K8-zk^~Vp=X7M8x_62IuhjJK4VobCy9qFyXmV!J?a4Q7{Ulgr7{H_&+{sj|vWi9HJKZhLh3_H&T7h!LXjW=;fEX3;H`nRL925zLVh(^UqFu*bmAF67(V9D`kLPI|R*VZtUL|$9_a(<lnD97#(FM-Qb-w(DubFfSF#9RX6u?0N7v8V&qoobU;Vy)M^7{e<kSh>SJg{Mt!~#J=Q`DCjZPkL`hVbJeUo80DilQcEu2tA2(>FTwt9SBQ6BpV5<fKJiD8Y;oUqCFmWY~W;!eqg@Q~p&&b~0=o8F3NK(o1KSPY36fwvne&6yYKDL}72X~A2oic)WLU)L0l1r7<swF@oT)sj)p*%&_S^Lxp@$IJ0^Cyioxxxdu1H!jZBy_ic9dS8Nw99<ygb~lQDNGp82zk4+QCR?+2hEzzjz?Iddm&$St%y16Dpa#*!_QYqO86~HPluI64&X|vxt!6DAh*71?8wF;Xhh>>azNO?eimkk#X;{2$wAMPQIwS|`16JHgJZC<$zgpvCq5fx3j{!8o)Gx+wjiQ3Qede?Bf-T?SbY3<rq)WP-7a9Y1XL%kRIYT>IpXQ~H)^q{L=q?6ijiWBhh8QVuHL2~?fqp1y6bWFh>8=_nV#jvqS(TNE-cfh3zH^<ebJlczWp829xp05+UbwE{Z}KY#L9^;9onY~NzoNnjtyth@#stAKEHW2QEC_iQTu*R|9}t<7boWQ1n%GrfbA+NG2)X#(V1jG^aCU%(1R3`L2ybS++4iIZkFaY<VHnltZE?|ms7?^XsWUzq&<8bB!jXz0l11JLz|0y+tdSX`!Nt`k7!u~d7i*Zc%>Q?Cq(m|DH`TdT!tFRVu|R&df`D(Xbs7<`?6s{N<;E>j#x)z4kUyXb*-^?XyU0{F)=7zJUoOMN$PsjSyZAv_;WH8sSxP-%Tx@BM6X9!=Lb4jhE(xuG5})BDJQ}*cuN8sSfRxFZok^i7Ur-P!Ol>~6Dd~AR_UGqFc_K>D5UWP5j}v2D@Lo?Sm_10#c*Z-b~GS9Wgw&u6sOecy~<>yAhC9)EtEPhs9vEQ8{`Z@LKh1rn)Lc}Yzl{0?Q#Crr$F_dsVzN2DVu^B3MvX5U>07EvDwl%sJT_Z1b@OyS9-SODc?7%E`hZ`L!4H*ufP<>nG=QJwAgF$_Kd_w4qHQE8+a9TO-QO#7#1(|q|^gtvVJk#C3MpFlcB#pp33UvB!<U+0od9y!#gb)*wpq<vrZ!7)Y`OQ%q`}^%tcCgSQt16#9`E@jl|XnZtqC*lnXyu2a*is2f+&#TxO70(ThLX{tN`9o9~^!v@(ft%wdwtoA-$i#ISA(>F+59<q>!Km<8o{l6*75%Uj~?jVYCm@n{^!0y)fALtTK7-7E!+9hn2s=8z(0(?~ds7JAG7?!X}$+8%gBvgRHF;ppa8m<AfQwaE64zAg$L<uDrpH6`D4so|1yqV~gq;$wV<lz;%Ap$(nE_#%hl{?qcVK%mKHGGw0#QgnsafY*hm#;wlF4w@xE?~kZj@y65LLY9eeKxr^^Tl_*uY^9Jxx&18*j1nD<^^IxW7iU-t^S@|;ZdS)fN*H`jQ)Bk?D|R3#P1VNY<4529{K`5&uW|!yk(`QB9tR+wX=|jzvcwXX;(H(nQ3$1rj!Ph-iej;hYAQ-9LU1GC^b98gV-`LUl9A#o#bchIQ3hEXcR!q5{Ug5Nyh;0Bb|-;l9R+1;Jb<u?CYL=h0GPxH{iLgo64MOxDN#p}=%vkbUiz>Z=|aT4OLq~7)(+Rl&#_1}+!sxzZ7dI-;Sh^gEG4KC05K#fHijxbf{EImTN#0?ad8ZsoQDIf2ud^q9ZqFTqk!ijf&g;9mf>3?p71(7imUrzusZh<)9B6nM3~<YgbcIM7r4)t)wD@ptz%lvV?#|e-6G4I!%B$`fZ4r(+jRXwFY)<%yk9AqR||CHI*TpF_XnsrT1v~YwZ9@KX}ig5!QKeagk^f*<c#G^8zSHUNI}UfJnq(EH$q2m{^)RSTffIia>+hQ4=Rum_DuS$66I7i6D_qdtC5AlC4!ki>H)~beB@vKF(pvDa!2OZK9*-cX!puk`W~M-P7*l#%y4wy1QHgk%|aXNIq~4*q9uvxy^rwc#=W-|QP#M=fT)p&{7g^FIKP=X#ffE)-n_$YgpnnKKwIwq%o0KJv;zu!&p^sGyeJxDRkKFKN3X><Z6g_u*GLuWsI#c^;Za1@tb!W721@ff*s`B_RGF3ni@GTzUpQQ<8R)v=XD;Q`ULhSCH+&2Z?8iF!<pbWeM*XN?{)$$u+zYm!YxCW8FcQ3~TYdb{oBS=9+<auM6ktT79Dp{~yRKIpcXN-HJid|DIFCs@z6bpH-n+*IHmFC=b1B$)R@Du2oc@&vBHe9EERBmBX5N3pcm7RaN>4bw&(|(dl4W1_yt3qS2W*x3-^8mR-4myF!21+K%$p$gg~R+N*)Sg76=?T06Ty&&B^cS=5I#?luY=d@yASq0icX@aoKcx@za)^$#2nsUDs9QLk7q;LCG}X~EUt@c<+@zL8+<uO&vaSR%<i{}Q%Ru6txub!o;9>+gdq_AP>j)v;Bxcb{b?=uRO<kmXPXyKXW=cCcR+pfKa?VK%$PBL>)b-E-z_1RZNuQ$;%n5Rl0DD%%(-_9{1CO#0y#QCyGznG94}KUO#H^v9SWqZT^`nE)Ms31{RXbRfhnZGzY+1@dg}I5o)|RK-eG|-Z7x-FKm@#It2B?h0GHQtCu`*k%-u%t&hKE&l9=;gg6k-0i<zsLZ)QzA=~|6Tfl!xQ&y=`hn$J)#82j|lFP#5FrcuQ}l)37V*<8j&(a7`S6e|r7eT-6j54|E~tZ@|JHQ0gf&YD%PKrTyCdk)a35;G_RhOr?t!RDm*cX<jANsiRgbM0jAcC>qZU=(!qV7c&s)K{PCGMi@+65qJnV8(=IlteBDjYf@{xgUA-@woIS!IJw}6mIJt%$xG^VTUB$TP$IofdwlWtLr&7m)%Vg1&Eim0i<_35vttbd;)-$*;!MJItYCuM&fM`>}jB|NLVQHhoKA{3lzINB=4jyAQE|&D_g1X4CSfOha2jz4}+}^-hYv3-Ox6%G1}e=brG#GNLbU`ESvem;}McogqtBzb|4qvLvyca*n-EQnSJCkol6q-HcE&9H(Stf9V+a`pHq?68}o|o?kuzDb{UpU67}#t;zo~XqoeT;H9UXfq;6ewgPtNp-|D#F(V79pi@go+OMTDj*?Q$T;#ayZ?B9$(=Ci819_<kn&Vgb?pDGsn+=L5`?kiT}1b-%Eb#jdRFX<kqhI<js5Fp$1Ei!A=ZJ)t&n;r67Vca9$lIKpx@MD`9YyYlo=6A^>%Pq4wy}Jmv2!gEL{eIj_j?ZH$z(`ju<O7;Z0h4y}qc$M96m(^YS%*t6s$x*q(cvR%OdDT-FvXnP2^<Umusc%hcYcd6$ZzXY&%QU|c3WXSDpphu7rDenIplX5yT{&bpF|`nIFsim>ZFzI%n4%qZ^$#Mf|d!$^3C7%Y=VQOhGQPm=4e)Qr!Y#3Bf#h-EAyj9CrKsQNBIcq&qq<M0-PA}6pI2?C>0Dmx@Kdav2|B21gA<0LH>lEzEHdfn-GNr^_qS6O#gCw!~4qNws$$UJUje}yVp{!^7<7oE>pp<h(J|{`#l|ZkHrh1QJD52HIbn#zUe4!1Bczv2c=4E$$%bI)R)suk+wwZ9=9@9{I5lwub7kB8)g(AY|r%5m`5b0G-}>}t7OY*uF+~G%44mz3RV_rOP;@!K*YDt4^^TSWKnGN{Lxl654WPY3*X1ktU^DUNmG`{k}fjeBY%Dv8#<g@PVe5Bk;qpz%!Yps_wud!XDtS~-oS<bPVks4&n|0jh=m(%Efc*rm|uxeRp<7Q0>$81(OZKf=dF@`_ubhD`D2$|EmMt>?%=cHV^+|2c^-%r_!d`+PkPQlTI}_8E}OFuM0V<B3Hs&PkcXKt83FI6=h<Fc+Vn!UQzCCK?@T2~Z%OFxhI@kVV{5F(>wu0z;;gv}<08ndtZZN8jzJo1ZrymMlX~|9<$pFAP}^#?ndI^;-^(CkdYM~4Q(c(2hdY*cIf8Gy2mp%|vFNct_F$Yojrh``i*<0tq#NFIIQJ3Oa0Wt((pEUj>A(>L9R<Tq@OguMLfRbkYkZuCJ`G}pr_2UV14^%Rq`wA2^4elhy=gbNE*6dg$iR&bX*d;L5($U;ryHN(%;WMpP>6v%PxyvT1*_yzk+uXy)Mh$b&WM)7NRXbSb}*#kE%@`reQcPin;aWa6zqPPxEjOVrzNFU&K%9OHs|GpnKs9{FC)(6YQeNLlI|Z>2Lh7KJ2pH$i|20f)N5@{q8a|DKd8T0&xGXWAV(np2lspjLqUNE8f(n3C%FQyD-lNN-|yeO(+u)o9cv7HIe%;!D3#fKNKvj_G(T+e&8lBvad^cWgd?bl7+gKJs|ccO%S?MZ?b+9&q_5bX8p1DJOv7@5fF}@A%-C-@Fg=QDuBl8mNHa97VucSm{KaJhEN4fsv~2&%-D3s(7{QI(^SgT`bl_WZjw~T@N1{`+#WLnJ$Tfr=Y~7~>@22*WYd;T(5;@#Zj-Z{bJxWjN9tla-3}l_DVLBV5e*dr2E!vdBf6#jdn>09heZx%vA~Tqy!%KSLGtto%A%hYxu-!z|$6|v97((WyH8<dwCn<fQ=li}Ktg=tpb6C6*ta`XeY0S9eSuMumu8HcWW@hBj*?8dhK5lw4@uqNmTBy%N145|k4&DYb3DgO_$_S1GxhS)`pb7tU`UfvJT8Q_h6G2GUNAxstQ1ce6-!h=T-#B}-{3@zok6}Hf#+L%v5`ThamalZCnQp?zWSHOnj;$a9K!G3iHT6ZuKz`)LP)YcfIQ-T6%AdznL)~j<V?pB`!PJrdL61b~&=|TPsL4p{6!Fq+I?4*@gmCGRh6=M)bBY{eAM@e1*<@Q9Y6`yH7YWwe^)q9V`_1@)N;vWym)x<<0W-5#9jirKu4hz}AiD*#jN^~vR5}M`$M~Rn8Y~f9G*W^l5g<R%&olja2@=u9HWZ8wZZn;#eMl~_%L1J1y_&@&Mr~+*kRDVSgVdCe%pQ7$L3}H^T-h(Ig6f%`Rx#I}708(xqng|;hz$)AS5#jO5II#OQTv9OMOeV^gT&reYs*CfLTsfcJE&S)QLwgUN?<Cx-uJXKJ)#Ui+s4^_f1X@bFtt+S#pSCwF0klA%viMOc~aLbO=o=9rxa2=N~l?m-mi`JQX4r;{&4$D9dl?&dWd$aA=oG!=%UbJ`qI+&GLy}M)|BIg1se#0wBJ}~ET|MrgI}I_4VktpCKaC~?Z`Y4uZPPIbo%;nn`W-?drifByKJs}ffvp#d@}zeX^!{t#fnc!45F+DRqsLckr$q@!EFS2W*82?A0w5^ef9ILtQXBz+f7Z@&(@+DYTZZ5jUF7Q&7zL66ic*)uegSl{S&h0>jdoN3Hv9kbFjnvIr}jyYL@JCrJ*&tVYJFGr@{=%4Yx$JLU37jHA>ebqPJ0pp**$&2#uZo$;DUWD3Cue5(dmO9Wj#nq?sC|qgfm(Qj518ykF6@gUwUF-cY=wGA;!MCA<VeGGvyqA`XcyXmuWmr>hO15<#hyMR7#~;UPzDInkAIN)_;rbyV7Z_oUzW+6ncal)Ac8k)60i_wq4zxl<Y?KvFLmW*%;cvks!brqC7mAm4R10?y6L-uCI&mG@No3IlG?(Pt38M%lN7)L?YXvqmEpcKzs8I3>zOee|X$p{hTanRV-hR+1DrfyJBB$g`*e&*_nx+}8J6K&F1%@1X$Y8Nhx8B|BleGao&$)=1@`fP@~j&m9B&{ott7HLxg)SW8&X(^QOC$3_EFgVG-F$0*W@M~9Y%3@w*z07er$yLu_wigJ^sNAIiW?caFhT^EfY>>%p7SjIUr54QDo($jc?J1Z$u?x;#a%p)<I5?I(a6d3>cty%AcDF{!ON)UuF5RZyCT4G<(3VA@cWZFz|MlzR!=jcL8jbb$P3P$jY^LXP*)11_*PFsMeu*D1Ibl{AUx3!Gg)>k6*A!aITv~UrVVOLEBYSjv(h4po4#F0|{In2i<%fi04?zCw4$BlpW-uRDFN{1a?L^3{pIzAvtVp0{I@}p6aiL7<&+71Eh8p%pa%s{I~+FoCBdPKw*?Zd>_94G{05_Sm)!fznDBpQMoi+a=8AdnYXMG!4Y42-Z$(hgA@#Bi58vDl~+=cuiLJOWUw6yP(oo+5!fjB^Pzm7YeWr^_C>Es0r;Qw!T`Xd46>>G?hrDKwz8Hpr<#Rto*ocHaH72^;?s#-&KiyVS4uDTjOc@34h8G)HrlC`+e4XwYxWWbW~7zna@<V~2@q$rP2H;T5HmKJQZgK#__+^|}K}wK_IctVYciWtVi3V*f*gMM=zc{pAuJOw84vxg=?~*fS`{Q^t#|gfdo1qGytl&Z@0v12A?Yh6zJnkzuX2aD9B*$dK1t5MP@F;F++hiWtW?ol~~Q;jP;Rk`q&dz=uy2@ulKGt(OUu6kQm(*M$7WrzKj?U_E^h9HX0b4%R)}MWB`IM#mWN(IfUr2#@r~sgtX57uuYODvJVclKN5O#zYbPv7JCh^}$x#%&sbF%fNOzZnnw~HEOX-%kR5uGJCzvZBsbXl<M0UD|RpU3+OCHUGmL58?VS|%~z?q(?c~trjW;J=>YC}ipnt|t(ZzX06XC7F3sg$Ca+LBxfxO%UWF0~Xi@-9A$22NX#nv8w7Jk8(wIPxvpb=9?mU*hRGr6vx5GS-pdvv!uoMFLy${0&;U6m(3Dw#gW6$N2tDxCHdCsSXuxf}jGvgHbmTMUyIT|I-n93t8GEmsY*@M>XTpDVCv>!41#PSW*^I-|OCvb`<x+feV4QN0i9{+ve;*d5+y;4Oyr%Eu9!!dR=z#&?U)ju8H=W#tHpo&V@ft4r8r&EERX?HV)cMFDUb4UNw;_X`JY@Px_VK5gCfr4_Oc0+3rh`)YodayT?cBg^TPx;&%EleS<X^xfq5``;%Cy!ZPbdreFl`EGC6Ix3sPHS<2q}#z45;C=`+s}hkUZrx>O9!GAs?!Jo`b^B)1hq~@zQdv;IA&6{z#AyK&aF?;dwV97nZ+t}M(y0_#G_=NEXznx!oBe2N0h;RQ#6(Ilm~U`zX7W5!k{=tZ1vCKtCR^uIDI<mh{KE??iEh5<@Es<2LN~-B7-xq397nJeZB4t>EV_7ggo@_L7ozq5(JU-yytXNRaI)poYe2)eZ2!+0UTQpX*RJk-j(BHQK<2k=a0{(d<y+RbC^cf-yY^1)>vgFI$znm-5*_fOT&=`pfnTnSjIgDR*U)ND#q&*;NRVHtaH=7r~N*ZGzM2(cw;EEiD;{;Pl=`aB0+&;&*SjKj+rUV`GXH0-5J}4e!=C`haB#w5XYxTqyQA+KN~8%!*ossPx+(1J2yQ_k+^wbBAYr8t1~8Y5FYYz>iEJMR4?#=)FCIs6cVgG;M`ltPLu_tpRx^tX57~ZNDTf-3YhJKE~HTi0dwSqnkpHvJk!f;9z7@dlrbqakrb5(C7|y5LlD@&g{ehTy2uQ?hsA`bgirw<6)Tj{z^L9fXa`H{w(tIG6Fm<EQ{JkjYeHZqBZL#2>&N5Tj)8W^qCq~Q|0Qd_dc>IY8FdSb{p;)R?G$w3whhG9PO990@hbl%o0<b`+xh(-;Im8wH4Us;{qKgATqB2*W%(PT<*%p5IxL{`M`b*>wB5qU_1PAsLA9sQr{fKO@F*=I?2~p{UNq?~env^kSiYb{Jj_GNz0+|)s-%d38vi|4R}nvMptm?7oQetd`;gxN^u6|kuY+jZc@~)vW1f@y!Nd7DskSo9Ld}3%r?;2tmbQ-RrApKD{LYx-C{i1)$mhu{cmkZDPrdfkb`uG>Z3sc}>9~j!fAXCc_S#LI^jQcD*ZCoghX|H>VQ5_fCAHHAyiFc&^dYss<-$0HQsF^hB)MOLAs62;`EZ<slFEQVEaA&bs4#)5MLI&Yx3>YMyjQh5NM1_CLRPKU!-<0l^Tge5j6{_fPo(&=%&paQg3k#ri0Tad;yWtrlG4n@Gt;0e16=;)U<vKusM86Q`*KEAWIz@GP_t_%om0E|SfEH(l(3ITfCN#XeT7z6t<Re~Kr|Ys@C(J`XzmAD_!KH@wz3Q?9#01wi5lZ>U=TL`d;<TEjinn_pp-J>*rVj_T7({y<1~?Sxl`bxWDBJ_8iWkFQ$A28_SKlFR~4Tyh$ut<l7>urD%cskd1*<wBE?%-H&TB)_Ka-G-U&&|(rp&@mOd<)4)(tGBeCK~Jpdu2ZWBfb9n-tgA4H?5vI)UleFT*5W1w`QZ|T(C&?SunT@DF^s9=gQadWRFy=?ES^1`mP^*zyE1M;&HFBRrQHIim|c!o#s$RE0|;>EIT0t&_k&K50iICq#r1!y`%!1ao$|4}knJ*L0A+_PCz>62M$yL{gc#jG5bk_Gu@$AqVx3Pdv@TS1k<-ebIeU!kf~1H?W^pm_)26>!M#ee$$VzL^eqr)3>bS(<vIE>@vE6bM^_z-iD$tuIHJb&UAMlaqVQn!d9>H=WHRE%sqY3Y--wA{V@xBrYD(BURh@79Qp2cmas!v<VM?{)C2(6NMGaJ}!*4-ygKHCfNqg_#Qt8B8i;rlvv8g+>T#2g>P(T(ix9Jd;fHx92ZzjvpuqaQK@~3B&40&IWVJYoiOE>$Ri5Do2LhpU8W;)e~w(N;@W!uMy1Z8iAf#*_v!^>0bkRFVN+ZP>V0#A3lQNQZAn+)$*EEpxd&st(;si1d&p1WbNN+Uu+USQvq&YqzzS*DrSdY>(;|^<x&2c!LX%ppCy${yV*bIrk;|{d;M?K!g3Ua{-1u%Aqjs5c=ze9<s|mK*B_qK$GM6lW)yQ9nDCXAZsIpOqAP?WOUeJ2|Vtv4w;2DzWWPTVXvVn{DU$gN!>-Y(udw4VHf>^7csA(+dSx8BVe1+Dj`dRm*{VAOEgy(T`L#1p|A+I+YNmzUO>|ygHBn;D^>%X<tpg4wo){MEysjyBtTVJdatj=fxD`MfXi?=X0ns)-;BtEPSHA30}MDf*!ejNQ-f{T8kWBhjE=?Hu_$j)(V!xK=#q#*Ady1V!+t|~dp=EtBJGlB)vd{%5sY4xj&<E1P7BwAF%7Ja_gm0W97LWB711&aHXdML$0yxQ}LlIRE$X`3^IhakvET=syeyJ_1NQ}_M@@<I=QsB|!LV(neW9|?JRb@hlp#6@zHmZ6hUc&Q`)WmtE-1PJl43^=+XvRe$=xr!5WiJ>j=dz|)-D|dB3sEEX;J+oA>*#2E6v~5ccCh6+0F;J1c`A;CHiguw3ZWlH?eUc0zwi3|YQR3Ym-z^~YnoLQzff&%I`Vya(&XP?ta*uO8r;9c6@^^YvSUS}@4T3K*i^Ev}QPK053>y|EKLoNLnaVqrq^C;n)CC1Pa(Q;H9HrByxqE<Flu;}GV8!^EnT_T6aX2f0oZ%it-DyA5j*Yrr4)>%98~uR{&B*V6Zv|jp5C63L2(+i~ljX5Mt*X!PqTJkAiiyfx3v@e%YQgB0%&3cv0ZNhB*pK@(gr6L8=uDEqy_I_h#w?(>If{3jKuE@je;9}n2hW$sd=N@>!;mF-FMfDH)~)<Ux5gN>LFiL0#@8TlcMNPQns{wCwL8Ex6V<^q!vgMPQV*|8Gjs-snl>&p%}}EWO93&?g50@%2e|+q1%FR3x^E*N98wXIGlU`Shei=F!0bslL7C&Fek;u%9ds&U0iiJ|{0xN9NUPJp)t_ugDK(;;_Nq*q)4iv}hgBm-a)OuQ1#|X>)x_Xj2Q~>mFc#q0pq!DOP8dMCI$UL^i4#d=pAg=X{ajE<NF)iO07yUWVf<E8JryECEg>f^jqqIvCIqpji$K7yogI<rhH4)PO-0&m$6_>5mj8NEmXP^5Ja<(cHOXphhfS3!WgOdf+<AX0v%ov}(wQn@IulZ3GA0CT83=j2yhhG}q6Z3s;zI+UfgWGyB7=#!5%%?Q^aql2!j$0(45$aW;AVV`jApF-6ew>(q{}Z!nF{rhvmog2Ffa9&+zS1njyW;CzZdQy@e&Qpt}G=Li|&RQ)yq3~K#pgJ{AT2zoWr64wy5w8q)Dn9S*s$<&(c>Pm_!<6UZ)H7{VES#pH@2R=ybBfpDXC>WpATc4`eiJry-<1ALWIf&t{c4PNYHQ6x$=FdRJIemxu_iNMgN}2Ii{jp<H$i_C%QydTUy})rpqx&SgfqRv%ow8g!!ExNTZOgU5aV)NC+&sP47ZRCL4g;`j<Z1=3oTiWCX9KAQ*@sQK(vD+#clX>GlkG@UU8O#7o<%5}@O2G^!(&g%A2PCv`wE;?G7(KqbMkWEy&V*_S+bhu6one~G5iknCKcw8S3FtVsd;AZ4f41>xw9R7hNAvHHCen7)a_yNmp*eiYWGJGOe0L?Clhf@rL5L0O&;#jq(95ZhfB6xKmFhb(BLp8%w!f~jyC)(p1Qb+tD?qHja&~0<@icmFTC~TXL7vc0#e^ec$d<CI$K5OX%p0=E>v&GCvU{$P6pLK3KW(sbwBx`@?02o={DOScZp)RTc+dhY6{oIA(M<r*&Di#9`UXj*fzn3G>$STR@<|ip-Nl}+27Y|l(!c_@(9Cg{714SX}13m-FhkINin8(N$_9V_ThcV!;0BA2vwq}94*gB<h@)>@NEye<Xd;QNCG_vdplSeWSkf%5W`{=MG(eR)2i;ZT4EWLl8__si;EXE3<`AE>8!nW@RVv<lm{?S?UCDcVPb^&+rhmAH}SCoxoY1=5eH)|BBvh~mnIMzwy(6UEmpmdeb+MHJ%fpZLc6?@yOQUZkcXM?0e%gAkbP-or|LLgP71kfki3sB=Xw7g)EqTg3JKYRqkurfQw;2yIe?d`bHB3p&SJDp}zw<7n~>CBjxy=T+2a+Jz9#}Fc{I)io9f`&K<iIwyamEeQLoQ2Y#i2^PC1krp$nu0~b3oEIj4xnrR7{PUAv4cZxL{`f&-|D+zn~DGNlj$obj<2H;qI?~ZI2G@e(s24^&6hQ{1k56#y}X1LQ#9WdFj{bi%Mt$?xGoUz0#oq9I2k`5x`MN^&o1U7D+bOXYHDes5CT<ag_7YIrSP@7gj%&p_oGZd0k!C@vnB&Qk5?U1W3KR8fyQ!3D@H{XCs6l4x)b$9U7E~=i|}0-*3MzoMBur)a3DNk=xLRUQ`1k)>}ww%oWVGP6YwkR1n*Vtra-&9xQCA-pjB!JH~fKGiqMLKF6*x>FwSpkFrK;WrY)h9Oh=ccxHOwTMx-zbpaZ+sRAk(BkZ3cWD0Lc&2~t^d0gsiCgbNa1E*bUsY1WYe3S1P{&A@X^yYYHpWL5G<16^4LyLc5&I^mtdu?rv1l&E3i8x~UTmPX@OjPyU#)0HoYdHf&~d(;$KXoai%-z3)o=6x;lr07|##cbh`Aex`I(6bu&MR{k8j6OKImaxh-#FZF=U5gmJ>hc&4Svnp;rDfy92pz;UkH{yWLes#a3<ul#kqnjy6qTiB6sm;WOn*uj3Gnwy!fGeMh1_SvLJ)zQ919dWWZ`I<<WSL}j8oEH;gl1$3RKzLYxfF(2iet2y^cs5`5bEP%2xXL1*00QPYJV=vrqe~FhXPcUyymJ|7a<~0-Ar7=LQiRilnRNEDT3|Obt{iWb&MwjL?sJQx}h#1Qk2Os8y~d|8>fRZh|&K@Rz$m_$vUfvxF~W94_x-gMI%WE|&B9{9FKf(s0x2N1d$j%X%VPeo@cCf)w#~Dhgm10JT%J)9ePxE7A3_I&uMCu@D&de<GU<x>ve*-tVuV&VAlVS$hQ@>K>mgGH&*8q<o{QTNBJqN1<anoWXG#ykT}e2)yMHar}JBv}vPs=DO>r1|?!8CK;npr1K2{CealIfOk<!qRtQ}fb6w$)Y1)B5CrMTOWvfJM_7-t!k)gs@Q@>;<jEw&OuLV=T}5peRCPP^-Y|O(Stj)2(g%dCNcico&CCGI$V9+C<?eg~80i4UQba_pR+J^5rhqEnb`5^LoIwMjxFvmnj#jG&<%F?RTDS6TcRHB|Al4~rbG#G{l<ba8q4Um6_%-m7n($ih@~hLu2-&72D)(!UnHr!oW%y>bnL^#+=zZ3(fjHhPnA+lW_p3e=3}f&(lEY1pp_I3gtNv7+m{jyv-KNRe>V4HGr*VpW)i((e{eYAcApLl-MjeRE8;GtICyCpot&dW~4a5QJ@GNa3uej#2m8zZs0iJiK4g;iis%BBA^1?#x9UQIH)qArkm0e;uw$33K)JXU9=Xsiwbxs7PR6O?(rF`d%`H;3f)(B+#Q&H;CvHx<J#|GSIOK9#D-N~gM5mwM|LdRg^NOTbrvRpK+J`VBQ@JWQItSXCk&hMM&;%R9_o{}&*{y+NZf1W*#P}D?E0VZ@N%vh=mPr&2PsJmIHD$7wp044l4rlzcf)Nd9BHl{g~#Mty#FeF=P!a}%^4*>89UvUT7ZowCbeM$f1CpEtC^*M+zZ=M)ThVI79Q@yYTun2?^dvX(2K@6nSb>8_dBw#cOQ2f6?SE4n=alc4mzHSzbKMa(*>tH|wE1#A4TT#$KcnT@KH*u}cx5IpIV<qk220QCw7M2sh3=WwnqDyTRnigw%0Xoc<;&I9!kUlKi+sS%z$F-k97jW()Pxt2S0Mo9NUp{}UUtE3l`zz*Z*pR-geOzF+rigS`(RXS4<K`7E0d;qN<^pSUJw5ZxwHV$XZjnX!6(tGkdTXIpCyfp&ecv?x{}2+>ycsvP+Y;`T0T<lDC%e5bbcAHmXhGp?j>mB|lkv<j+mWst&-p4ZWSj!qJ-Z*x#AEY!D%s%cTUNS2NHM5f#SR1zh%A)p`#-WEcPz6kSeIh;#$Qn~lSF3Km4CQxB9lp`=AxLHM!l~c6$B57g0tbzm=w6MGcYnK!C$=>Q{YMoQ($qk{&z%&KgWUyV_;TXHJ%<LEa`G%LUo5dl=MwvfJ_E&vRIzUY(Y>VIpztod0gjMw%ZL6v|A3>7{_Q|@u*6&L#9j-8$d%_j$=}i-cg33I-!39V7WvpHPJ3yrn*S4t+QEzO@2iKv<{b*nO7gEa>4K%BH+mWfjlG!EHYmG<%GZtW2c9~&K{(>!<1@7xt2eFE$KJ~b>{htE#0odqGhz}_)OZf9stkpjEg#K#hWWNWu4#`a79zrDRUfiuwe22*syR_8g5Ff4qaOkWE5d}l+tY%0kX+Ng^zoqBX#9LX<&?5=LJiBS*L_~UeITzc>M|x8Lc>SzOObd(9+tSX?!jf@aITe-n7jq@st*gj=QV754aom_KLklg$zrxR4%!M+gFe1&1Z%`;d@SzZ&41|K>^%qg**5cWo?$S*HBd}RpGOT_pGC^2Nrzh;&%#I-n5&P2i9`TKVHwD26kBUtQd#GI=!S9Z7YPh4N!^CA3noy&G|q09DRR*z*RieE+N41Vymx;^$q+5M~dLA#MIYGOxNZfKu%>fN-YCMbtL{7%58;#B)M`K*BAwr9A8&al2Sp1%{zpjw0*zj74CLch?L{FTB2c2dkRz&XeQa+74&<**wliRFL@RNv7@z%ZZo>L<7kofMuY8FN<RZ+&OQ5O3TgOCJ`%2`E)dlPpS$!(gmK~TfNky`n!x|l<}w*))Wp%`Nvi&S5urUrL53&SOn8M>F}JJ+CY;rWi_Jv#PuOR|)Q{Cl3r~pGx`z($e;A(MCo?2v&`^d3J5Hn60ndXZNrCwlyLlp;jOTFC>*XQ>ns3e-t$(qfsyQoRU<yDC<L`np#0Wyfmf>Z`%2*fi2vy2b5qo@gUokbLt^Ma?*{G`n&PIr%)dA{b<)W$b4uJ<~zz*s`j0;25g&n{}W0+IUmCi4e-Jc2d1Bi=DbP>WgBa}6Svtv#QAY~j}BsZ;s97+il^G_~D{rkg#D<^K*+0Xmf1?{~@A8c2(E=K;cwBa?{)pFCv%2Lha04|QBz{=F{eu6r`Qp*tj1^|vT)>^fNi>lI_w~xSIRP#L+1nw{Lx!n-;a|Abg)_=C{X(qv0UgrEY8=xO?2Ggh_RbkUmo^Dh2nr`jRwx**Y8bCTelx)8v&Ag||UsQXFjSp2jLAf=W*!4w>cjcG`-n7WTxk$}EER5$WrLcO_8(LaG`A_T#6gfzWOO<e-`AL4WAO$2QsvbW4FVo!Cm`GzT%3r+1J!MpqAjSkk#=nh_fxZb`PNT1@-FdyH|6OHFrJLjQ+B=<6_Dddgn^tT<OikGy$*fE$*#+3zF84YD&*#;@F1*f2V9_ZPn-a?~VtS&dBeZU2?Tgk;dlZoeI!Za@<{CS%tE6Xv6rI2U<I23LlL%t<aMv<?$&TPnE*2n95P0B~q)#k(6tW^(`edbBqlN5b7P&Yji(q{lkL!=8=L~HeJc@yH&mX!6Zw@gj%Jq&Pl3x}i7B{oF9N|t*dQ*p9{pH>ucmICi0He0GbaIM)O%Bh0e}^)N;a*6j!y?{d!>ibLWDz^MqNdsC9J+HsTL~nOXntu`hM3>q1iGQkgVx2FOy>A^@s>+wOew9>x%POp9$o>6I&suCxes*3AkQS=rJ4F8DNjHtZj?S;+yUSoE{Ca@A-YG-$BJ;V19fHw7b*Rcx)SYxA@(8JeY7;ysy=OZ>s)o1-)Cb3C*|~E1yP2pFgv2HphQLM99AWQDx>{6d5{N3MrJZ#TPJIqvJQwc43sPyw{s*At5?7kxe{=6l&2VLdXy6_RgHC%dY|~bJy4>E)FI-fCr4?Ej?+W_kr5^<z_|{b7+CL;3#RvsVhwh{&{bxg2?+oRC(VNgvoaPp|61s268I`ch(<QFAZ7XYSTtMCbw`;j#xf6hrYD8SrFjh^7s$9WmFD38QGXr$J=*s%zpAD9e(Qc(swyQ^%Y4fTBek(n=s?-$49@|cfK22l$u(@meZp9Sa`EGXir{Im4y7m7k-#BI1i)dR73?W<Ca=EYfEWe~DA=<>)v=nOn(9&{pnhMU2A!Gy3Etcbydg&<x1gD;3<%Ik-dT`+HD<eg0D83b<b;{NY{h3%2sxAhac&3#dhG^Jc2&mB85E+FjPK|jQv%cj7>@gT=Zcl!xqKu*z(xNTB@po+S_!K0yChdq19;$9GvotW39f@Vz-zJiqQ<lDlcXg73Uf$CLPu9AF){5Ut)CY-e@Papbd$Q75E7}D!(jVHjho0|XY^R%lUW#)r)sFbt<HH^u#2VN_r=t*LD||TURuZ%%jVp2PyJM5(+can;*ARRJB{}PqhUSLUsqs1lcN_)Y`qUI`ATVQJt2x}Nm;9w0@U#*XAGAbM_X<R*u8?xf7+Ps?xt_ETF}-o$XXKc!BaqzLaX-$wV}sr0=Z^uZqcfVyL6L9B3>#_e)AX-a}M_O!ROt<gs~nQwyr_?Bla^qgQbCIkEZ|P&+JwK++ErI+p7+r=aL3*#^l;_`kxRN^P;D}3@b)@!<fye(HU-*+=~r7!JU0w%jKO^76M6-vSY$L@X{Hxn}J@D_~H;hsUnl)e82f=IF=zF@DZmNU&2-3&5G>Gr~z!he`A#~$ip$B^`Bhvme_<4TpVSNYr{+zt$E26bXh(GxJI+AXhpCk2-10`&>*10pFlZ7GTJodRc-8nhdI=5JQ2V|@wo2^v76!4k<!il#ksY+rz)~N+1#O?_x5T@Ep<5wv%d=@R9fyo8iLx)d<Qar@hhbUT2_PB+Z%o|A4P@|(M7*?vIZOg5sd3pss1fQ8oS0Bq@3J_MZISp1ho`J&40IshZfdh$}U(YRWoIO{|s~ZH>^Y&?MvaaIBa36p_RdHxTwA%ma0esfb9HR`gUFH-0GQ+!MjjsPQB$L=Pj$nQXdFUax6P_K>5i|+0mcAHjoFH9)rqSK~5b^_mdl}0$iZ-vziHWwySM3=@t(^qFP;k=n+@qZoL|^UV)>46NOh*X%z-`v|^PBgm7n+-2N)F_&R_MKWN!`-Cx_#L|q+V6k_MZ;`WPk<|O)5$%ab{8hrDun2hx^V<nnUP|;#@P2@@m;Q@GZM5&?o_nKZ=bqh+-lwq;EgdxU1q~-epGyH3illMVK`T8A$HSuzZMkHMAa#<fMK2kx3+hzyuGVh+xtJf6$1@S(ZiKnt8Pg!u`Oyfg^9NNbmwqemr`EAyLFb(f`3P^zRhvX|z9YqILZ{(#S97QHrjbnL@S*;rZm@p#P$+g&^f*#zXFIOV|5{;KH&v}Xts}@DmM9~O|@FVq+LoH+Fg68TG`Uc30;}P~3GvX9_KM|^m5G`Bw_m(sZfkS=#0H<v`P%i1PM=ctCSlCq&!xd<1#-o7LN#2!T9D);DB{iun<hQUB0UC7_cMNrmla7kvw>f|MjAWFAg?$RJ$~u5pR~BALxmwoe0m(eOYU6q(kc&8m3B2IlRX}K3-uYMNyu*6a#xi1guUIDKuT_6aG*3oX(N`Vi0=lpYVi;gG#;KF#Hhk!5?5qpd+V9PU>T!@PThn$aLZBj$Qr0yQUB;@#qK`;A{GsBzzu%<I+Uc^r9Z9kz=~+$|uwe-}J>Tpv>uhim6v0CI9g_efVsHF2r1H)B-x(|&I4O0Jr;}y!V(h4pKgRHNoy2t<k>o!HZ~4ADgwRp0V^b;vhN$QsA)>)4m0~^qj0B@soZ1U9+e4$<^DZXnW;79=nFULN8Up)=2}3p(@X)DQN$&(_1|6uDMM%)~1I7X+Oba92esN)XN(&0op!dyERudXBV+#rd6{6KC<KEx-aqMEj-Hdokt}ue{DKae#6bSIfPw@Fo9@H4wZXHTMVwg2I>EY|w8NsoI5rVE;g%GA3;ib{PA)(qgLV&8)wD3|4<0yXFV1hj{0Zoa)Z=M;QzVpkrM@eaM?BS|470pRoUnc+7bI;OCj%Mx4-FSh2o};~qhq6tS-8Idwt`po+9e%50IT=H&3?_Lx$jLtV9g}0?ijdU1RBP9w$SV$Vgx(u&MR~SdB}bWeVl@9qdk2syL-Q_0`HcV~+tuH-4d6H`#@rjg7b`_JP-4Q6XIn@DCG?G$XHN~Xc8Lkfam<O(FELNi#2bU49Y+XuEZ{b~`hpG>5kunGJv#xc7~cgKPfniz&V-Fp2*gSz!$<}EjI2!840~&7V88$%E$xIGFcK+S*p^7h(a?7covq6t2cgD68T8066H6yX%IXq0&>HuGhq=-w7B&AZ3|eY&DmeP7+tiE^f*gUJRRUere$SI0m1D|v_RRl}noEE9&7uv1&uLVKRwbjIUjN8KMHbgX_yZNYum~~<SZ_c;7lg%nZSA)io7ci!Gu%spn8jHWRvr<G_~4y~zY(B9zt-bFipU_=lr`xmLKo$Qa4DwNMT&C|1U(e=4VA5ns}VjKQJv_q&+-Jo+G<4NNTCRvblCk$SGM9y9@mqCYYZEOu>j&T>QN%Jz6j|wbUTThl)Fr%ABK9OFsTv!b_&-HB_qHgL}D+RZiyEg9gb>V%js@lRzD<BQ8^d<g`j0s^#PYX&MTHAZo;Y#B5ei=dk?uvIk-jbtF$8%*<~k470u4E{A8n|Koli~B*TGvHIG6k?$N-Jj*rk$ot`YYX{J)FM=2J4V_`Zig@PAGLD$~{tFzXWd6U-^T|#+-rp&QuoM&26WS!elT~epQ3n}fS1ceNkm9qoG7{1=&A|0{cHBQ$FQOim*6yzf1B&5RvVeNT3gB5<_0m{gD$^(H{sT8*bCus+ohEHy;e|u%ov<Bzvf-RHU6ynYAMjO(S#pqCCq2DZs8E&{~=@ckHh_VGgFuC6GrqjVRlKoFPv(q3@6{NTQ0rHNje<*q}Wy>JRbYw1h8{^tWY1d5cb71`>&mY6X6l`?{rjjFGWnwf}A?za{Pbs1*%Dl$Tk_Ki4TwcrfCiUS$k(Ih5hj7R`=q3L~($jqa(|MPd>^+>cjRYH^O47FqZz!3y_-6+KVX(~;!|kv^Hy8*sLU%6;NRz?3?@5)qBjp%g2Z=G;134q#79EbF5QY~K?OA@Q07!qN{}$v!X4})=%*!#Q%=vW@b*~rpjlkL2v@FH7sUY9!A8{A5(%VCXi#n+<2h<F17KVnHlCr=jxK9}^;L{9Ls<L#f+;AOSfBmSfCc1O^E2_#AfNYmqVIu4vKn24CH`-~|R<~%u*%77givb~tJtqmZtVwjB9a4Yo@FE;oNj98q?#+e9y)tRcqZ!4)P<C(*sA*wZm&;&qD^d%EdF4oJYByGJs(K)bU%gXW4Sc78pUbf2QdPlw6V|(7teOIPVIxG-;t-$?7(Y4^-TYqWx5X2*yuSu-F}!W0V0q!q#1v9iskC>d#%4`G%Ay9EAHwNLCn+nnoY*Fp!!pT22wSNDjFoc$wJ-+zx8IWZLAS_l(`|Y8%c~R*)6}i5`oo%e;3BfiC#zqXdZ*yVPs@w_1eLczXETW%q}@7&otuu_Y|#tQzW|()rHg0&1K1n;FLb4plD*1PkJmjHDMzDBKCfMI3V7B|VxVb-oNZ?fb(H9c6u^JhSaN7{LCaz$H3Z#@0Q5*f-QKrcM(YBVGH}BAt5XTX9XRUX#eZmk_au%lGga-6XBZK^1fuuAA)P_(td8I8ZT8^cz5su(S&Scaq()0jp5X)kv?5ZYyIaN;u`OAFK|#|gvGWjA>riAw)}6~>P$E)vR}oJLx1iXXfi=xduWpNa$GtwD{S%F?Q)7JOE`2x6ITVUPvWpvDG<2WqY9~X^AqjwI0(C%GLZS^D3&{t=vyRz$5hm333>R6&HS;(aL12Z;K|@wW&GWDqA*S^I@SaV~I;ryubE!8eC0B-#;#0OlGnLWqVUZ{AUyUa8PX?H{pc;_J8H=50wZIm<A#wB?s|(1H?>@vg62?AVw=)49qo?*V%Nnv__*sREf5+mFloi(hqzi52N7wU#7M<2II4x)qHC+gv{-U!dbApa0B2i_6+>M13snkDJz2;iIq#<OZ`ywI=OB;!&{Mg6=w1Ks~|Ga}@uJ+rqBEvY@qewJ`jqPnDcI!va2KX)7`V!xWWRe<?netG<tj;>LBoS7e6(trfVOV7UcE;@;LvAyJwS(%2_veIf@wN8YSXm%02vH|e-rhQnuK=u8F>Uorc?*svBn#;l(w>5TvA7|I%an$~@V}(OMjxA6h@%sFE6-ja4P*uwi`XW;y1NP0SlwKx^^9Dc8KP){#h!9$IqeAO{~m;FXu8olO{Kwli`vS@Smu@Z5YD1F179XDEl`Nsm@jT}-1mx`4<j4$mk0w3C%ySb0#+RO%<rHfHnjH5saeVoLj`Rn>l_h4(;MOMOhqV-B7#X_QJP70nko~Yt!^1;;3QJ8t%45u>4Q`)OW#Hkz8X=x6CGRKJrGqpP(@g2&^z1V%DG7)1fGESR6+w0^_1Ug>(6+E#%U7X*TZYqEG2}r^<qvp&^%PQ^8h)!Z}rSS));r&4A`MfBd!dI$Y0L*WlEd_4#_CxJ#+%vun7Qm{9het=ZEvjbOC)5!k}`K5ec8i$*bD7-W}D<*WU^ysIE;olZRW2fa65;Eb5>#{QDsC)F6S;R!UvEZh#>ttR+d>9HPcSAs#EXkhF#V!O1W^>2AAG48Iu+o)!x2rfz_fX5pRbYjLpnPohSVyuNkP{s^pa;K6P7r0PBKYBKty$0Q}O(ov-9orO6^3ns5Q!apK(6q;1)J~31O>|#|u^fZlF(V=j$CJBeoy42pU=_%gj2BNv#XxH#)<~`gRbsC)eW{<oF`BW$|@+_utzV0Etv1Cd_$=cfC0z*<G`X}h3W=s)W&R)5Lbxw8PE;X=p(|bt!$wSn{@yO6?pBmL41DTjE%^ondOVjWR5-o)N3<_Q!-3b0gPMx#a2HR+#q_V-Rs+YUT(ZTsdlxn$h&GTS341fn@kGzOcu=m5sLbu5H6eQ|Re+`)9sB9vAO+Km}m$KhQ(9UzOy$DbPG`(+mX<nAABs~&s545J`-u%l@Zh+e`c?zl;F5MEF^X_EiaI=(R<iYa?&03sl5_fdUK<7~Y4t!9^WL_(mu8;eDVg~(%a7yT8T>4%N=H6P`oH;@S*p8C}iC5@I*ryHHDulTbau8%^3=i{-tI%<Z#=(HG%6(CV*KyDTAif9*r31<XEaN<mkW))mP#EEcuPf6ay>pnrI}~UTRY!snMFzUtJyge0tJB)j0-;X5l4oZ7SP^WU`!<O8a>YvZZ$DngTtb@X7=VA014gXnT!$U(sLz1%+JLKA)K)uT*bGb}9wf(yNJn+kPk`;Dmp+#>MOw-aBAeGv_IJmx7r*E7KTf*ibv#;#iTx3voKxlQz(13;ff7cK4`HJdArT64at$L#IHHQ$%dRo^&fK7zbTf>X|9>h8-;K>&0W2>%0$FT?0fv0G;nHoD-Afw8_bdm~3ugEMPGdrit#DSIByQgb_^%w8Gm@XEk;F0N*fp%m6gUb7NNNR$Dp>>QUEP5RUx8xu=NzkM5dEb1CWiEfzJ&7ANz0dELnUSWFGjAObkks7Fz}fR&L#RX$=D$-rI0T^JsqU!={inWOF}Y<xXVHag@go>J&ZNPg9i+I(tTFmu^P}z$=33&xj>{my`_p5M-v#ki~{Im6=@0;D5=m*yQ6niCW^HvBC==!A_Aht3Nh_%MVm;x<ls3&4SUABI>#qwkTPL{kob!h!20$f?xXK3#6C7gDeS4Cz)|5cJNfq?a2Ru(12WPN;*!!y?W)=FfUjV`-v>|2r_YnX)a*S2^=S;W`G?6ITe*2<_$c<dE&7lk;x_`8rm*i7oizLO05v%iPXhjs3}gVEL#-RUnQZy#*%*91nT%GWi_Ln$*tA;;;DIx7*oY@g2qcGz(V*s7oF3ql6!z<zm;H3KkrtEI<qANWv7zq#m80NxdWI(=wr3C#$AByFX+aK)&;N=d-@DTE`^J7$mX~K>6@qXCd1gL2lWEio<-T;T3XS7~Njc>Z!}`Xw%C_cm-0!x^Fua5k_5UqTBK>0Xh7J>SyIGtl>R}Gvr}iuhy(LZu_7}n|p7Ajbw~{tT@|*F>dD}h#nLd74%S%&XgM=GphCp)@&_XP49Oi72`Y_B#B;;my?5J&vFKO}&15UaJT%gzJn5QD<QEn|`t&IH&A&qh6*YP3K;sb92B>)<t`+ce@A5OA^RU!lm`xDS$L8#A~{o@=AAT@H7m>m9V-nWv%oRag3{P>-lBHm}_Mr_DoZzi=pSRH@oEx$N$Da)?yMZfpRD49dIxP%sM`^F^U1IDHalfsCnCk&L)&XfuYI^)K}ivsjai8HFq1admXt?G+*42c40m6ENx3ylTyfbe!4dU!&S3j<UU)U@zcC5#5U06kXHGCmT>TC9?Eh!y6savl0>sy>l;c%sLhM}nwGPVWtbP5?AvhnNfW!$;0~*}MwlXOPz<c$ixOT9FvVL3y(x9O9uCMuka?R9~|FR;?f``ZyVw7k^Jc!JSJ;eTJ-l&$Tw`&!U`lMo!4XPAnipVV^X`=)HtwPKQuH)lVi#n%Zdv8UgH=iK=%B#0zj1AY-yCD=ZLgl4b)O;cvG!#(LKE5-(JCQb<pPB0dbk#w2?u;+VEOLVF#Cxk{)U4V#`*Gq|>#`mtv+yS0MJ$>=wWMv}!~vO*oM8M1n1YAh_4?bwJ0NQ6<Q1HGNDM!!YVcMC!aghBN_;SK=TjT3Kl)Z&sEpo-tL!%OT%TK;7CYnD}AGSw(^b<iNm(Aa$yt#`CX4r7tD%DWJ>OEA8EVmsS1yy!>{Fe4=M*^Okyz~M3D2BwCMzRw9Vcqx!MlE`$3Oxb+7vBe*{-lrj6JZo+_Few4gXV`CfLWU}x*HvAIS2}MeFCxU^aECiRo6MDq3NXgklMhIym!nok{g{A3w!md!82s+=z=*vusuOXRuaET9d~N|R?PI^Y<U-7^KIEA$J+=9-?G!(1I^9_9n^@x|kNIVd(v~@9k;NV`OvYm!BPMyIXAm4(a2noNA!o<J=^kn+ex{H>c*`WJNCqgHfRy3)7~_IGrl{`F{$bZ|){9Od@y)bb?G%d=%;Q8t)cY!<fK>-Ph|V}K&hU~+X>L(bkxbU*3N?%nF%0fm_>en~qE`5`qeFy=fYlOT{_G?=TMhqd$<3$^w{k3L74U#ygg#QeuilMbSOyaJl2Jq`Fk6zDA-FA=Jk?hQM}P#&N7#vprK{v~WbwXB*Olg&%b=`5{EK0T)XjR|O@#wZT!wR<sZzX;rYO2nj9@_%+UybUP6$drD{_ZP$Bzqw%h^xD_pwz(OHCdoD0#5|50S4yOU?^y5T=3h8>#H)$dPjJ{(KKXquoIOu}|%Kf}IfYM$)7{#MSa0PwC&mRe2xTdSWGV!4pvpde*9lBGSJ>s|BSRg}H8t<!>XKHad~t1*^HEe2<{jiI|TdrzHdpDTA*y$7?K8Rz7ea#_Gou`%5NaG0Kyge(8F4@J&5>UYok`Zq<?0o>4dKBfWVDWtpO?OYSnc{KSXVIwj^acG;FqV`84x`}=02JtCW6_OwAHjp|JezE}AQMY=hJ5ku((0m>!m?Q>cAr{@%18$V)e(|fK<_zdX?7SXISaE!k=Rcand2}#CkHe(tt#0Z18`CLTwtI#NXm4=A?--y4!j+%)7=Y&!6&`*VxkMfv%lM)Ci0?Q-7iHkyq`~VB#f>rm+ff|UuuXEFaQ9Dk6OaPzj7rD-Yp0THPVF`Jv_2be8u~AF~#iz@|;zAjk*ZGuWp!1Jmh^Ysd9t_hX%&-L`Beh6D`Yy?>urhajjUZ7pDIkacu`!nwZs9Q8_G9O|f_K++@ZqNmHxeS;?Rqv4`YgGMR_LLR?0^f3s3lu1iCJtBa}?K%pRH(U2cDOr@e5*XhvzYmIkwH^_KJW5B^pk(_|u$L01HXY5#gv72$RU`d#XhK<fLSy|9FGOU=?HJ{ofj@!IJt|^m9n0=8v(%o-yItwUONE5yaBXAVYfd!Lg2KZ>kGi6&83sEs0i@SPXtYgI25udIbx_;f#@*0#gReO)y6_G#kuzRcxBv;|vBVYr{75gp#755-=X^WZ3m)--3f{i=VE4ApyG`PEP-S3oVabz)ynK3;1y-kh>CEP*G(NR{a&3<vf-jc^5i|goEf305b}Eg_cG``714Wzr<<hdMOHon3m(>0INe8&o--Bz2QU1?T3v&DXf;AH*ixDwFN9dAVH*n-r|LU3aikj^)Io^|33HXJp*P-O&L|U+0UxQ*(6u%jHtLaI-lA<(u<SR#<6neOwT(Yx_zwlE_!#0QkS#o_^b%o5|k_8!Q_QMT|;;Z36F;R;2`moJIL9^e&{h;51^Co_+;Ox?YLl7(&sFcp#Zj>VK5MvIsnvWe&`p1PDQAf@W)=}bD$v^6~t=|-BqF{EQpj+%9K(W_L#1A0RVu2a{*KURsc=_608-~I{qv6LmJu8H%V9O`-l0!2<m77ea0|{Ry{KI?3xkfS4!VwX36ulr8Eh}UVON1@1KIGG}Si3$s=E<cQV@VWPMZHHBb<N`VinmAsW{K?6H}`UZ2sC%3pVp;k=(69y1^qqb~bK2hf}hog^Eo%(U4@xUDuYTKj$S^Rn>ehV-Dv=4si6q4$;LpYN@FR$bW0oDSBqwU^8x^dY?t1O$w#QUUu=8i=-(>K&|tbSD69UEAlVlY*~zvfT(}iud1)nww=&?%RH&hK+(zvdYM_5y}_+VH*Q`hG}k&4{jyj{oEVNbCQ$Z*7j+CY{%hpB@tCO;ZTvvFeNaw5HeIxzZ_i29hNAb!hnD)1qg5{Q5V9s5SHJ2r!K7-_M}94>@jN1G|jA4gUPh;z*^1c4R-gBTDn-J_pfSjU8fupuN8SN6b)>Lb*Qs_v1V8UgCGbnI3N-i3Pp0cl&C>Wn-6nPqJmi|S&@yhL>Va=5fPCTB&np$;6LUrthCfcqPutM8Pv2YKTEOY=ATJS5ZDMDPS89xIzUh=qwhEhVQgc<U83A55FX~(YaXNjL>K->W&T$ofvR)!|Jf2eI_AL#w?V5>=ry0Rx$%Ag7@x_x8H`1#>PNw~yp<fQ!Eo%Rn|WWY{i7Tad$9NmXD{&xdpJHe9zeG4i!?G~3?nK`^-iIJ#MTxZX{<4_cIK^G(rVeRiUn&%2HQ()YNoqtZO+aFl{y2FTyv*2Tpi%1a}Uf5UJb%|co$2AL^CgOoni3kqIs>NOU%V0BLihR55cXGy((rLX!6rjGT~3yT3*dZR2|VY|1^5ig#$Zn%_`T7H9jk{_A@nbXxLoBxq>&L=y4ogsRm_zeHzu<R`Q%rPUy(<mTl_G4<wRmp1EvXLh`gUy6rW~UQX9db6DuCW=QSI$7U4IJhp-I5rC~-|E#K!AvS_<f}ndo3DuFx0qij^n$e^zlObek-)MD9&rD@=d^bJvC%g+~(afFnBe+!IZWzA_5mX6~8Y!)Vjeyj!o5Fb>ZQs^X08LGcrOAvPnnAhhj#XR-=a8T)R)ps)7~}u}wgfx>p#%h_BowtD#^v3VD1e+LHCiIa=7%G)wM|cZe=L}+^hD6Yz3!Ynsvm50rIa@k#s+**_ohI<Z$-X|Djft35+XYATCWK8#a^5A`B1nMe^Jnts2=bHcZTt2C*}8%K~F6A&wJdNhhuKn$E`|nHpua&19vkJ3W6Y)XNov;irwT6JSmv^NKdMgnuJ{1C{2w<t?P$td?Isbk9s5u*6^jjSh<dlVvW(}OniLKdZ&KK3xC@UQpj}xNQhnizcy03o@c=&3(olfbEyp17<HVh{TMq6qo`FPsQH~5w<bcpF*_TRQH0_B{sO^~$24?9L_4VbxZTcJsFlW{mdR`)N<YtdBi49GVZ``=M^*$+`M*21xZ>4&*g(vchC-6TT>iYI{)!eLoGH@vT+qYH6rc_WI6(b6=`bx8`*Tf}J8P#o0LQ-h9fCZV_^Y~`$(mZ{kV;UlcB=%K#*i^*{^eYQ^9a*yuvVG*_cGY|?o@0I35D{g9MN>CU3dkOMbL395ITFgpsYtqB2@fHxJU~{nmnnB;2a-StrA@@a)}{NV1kgK0}6IUcAA^^2VWfPTUIm$&c@mG#L|lj3vdnQ9wz?(DTpcB&g|kv>9#vN3I!os3FS>~LKU}pLbbFMrx{{28!||3R6(dsH9CxX{c<5gn=w)_hO)b))g|kjd%iV7+9t7lDzb_7@zebF^N7y6i7)lD_M^tpguLMNEH`gqUYdW|($*6PXuM!Tawe!q(EJA7<>j@THqKI&pBmWqQF8!(Pi~Q^fT&vKDgoG@P+}jPDjr*=1s}IO-&Ot5?)k((kYsN~TkFJ*qh|%mbTB`fz0;sy@!jejj-S)%6TjMx#_#tvJcTA&2C_sc6gvkRgd%JL)mMHniHFQ@-kd4HK6|aR3SvO5!h;OK_nXXu+c@gtYKe!!ZytspcZI4J7c>PqYrKGL^*(1OdV(0}z_+7BIXjL=V!tG0i#M=#Zbi-9-#19@3@h2>&NN{JC!2Ixlxw|lVM0KH0<9y3tjz^8uvt=L^EDfQYB*Jr*!>TxF_91m>AS;1J-jWFG*E;TutFfxMsG^X_N^KdCLP>+bHlBM4kH1XU!#JHfKy`)QmBwZ+bZrHDi_V8nrd1IcUA{WP46)w&i-)9>(?GZ8<~F*VzWVz-{<@G3x!C4!U)X$=+s?;dk7lPrRmrNo;tp9zK8I)S8Q>IB%j!IMW##dV$aJ^$K`)!wa&P3j+(_}4Dp2TsSPT^?md-gAyQOjPK$$N`pBaZeO@x(H1Ifk|GIV7AUv}(6r7wj<nVVLEG=plzK8y^Tlv>Z%&tvT!k3{*j5{q+r8llFPH`4IPn!#E9w-yZ<6rxZsmm=>ceT|ycaPitjy4W`5L^(8BVh^r!<rrCU0F;XM`9)Rjf}2oA9N)7f>`4xgbRR?s0MicntJbQV&KnHasd5HF-_}!FUxc<j&Am=K;dQ~TnsA+q^x$vd3{1*R#War#zH2(pHpy6Jz5-f)6rX6SSfp{|2_^YBsMj4!ciigQ+#%Bqh&!i<?cdbl6)w_o*OB`LIB%K{8mBjXzt(EICc$88L^L6dbiLgM6WUTjy(eG1#~D4&Q!XLUNbCF_b#wi(L=8E`0z(2qNeJ}OCO#@=|)qu=V&uQF90&i5ps6gCd(2jel1^3AtCR8AUnYstMY>!0ru9|Xum%%1-o*JO}C<3N*F(IU9VvEwYc5<l-o_m{Go~O1PbfUkv09)xeOh}N1%i`Gj9j*0@MV3@EnT%=LQ~>R9&j=4Xvy9C4ZRJh~4Um<AC9Y^o;)Uw6tKS?;%SNJ649LrbGq=B^%Hs`1Fv7R1=R;3RGVxz_T&c0urX4H&gm@Vu$DAd9s?9YfQ8!P3XCV7&idZk9cp#1K+Quwc0NnU*iMRzu0GOUC-0+SSB^SPz>q@+VGuvW;_c%e0=AF2M*<nv`f9g2}|2`^^hG?>VtzPL;pxa*woyvilxe8W)EzBWy6WJv8N(2%fF@`zrjyF{D3U<A8p&aXyck{v=qWAC`8|`7G+h(kK{f_lG>e|q^AbT7x(fuK^L37Q7lde`Wha=ej*Nm>&y1c59|C%1A5B5=k6^|!OYGW#Co|qH34;P?Fj*|gf+rfbTx6FQ0K`G{gL6-@hOl-i_cpsbV+s>n&^-myNFX1MPDb(c$k8sM4BW#J?~{dpIS(Fr(w!br=cy>RW-!#qzQC)=8jJ<9v)VFI*<ug4{buL12a04Tn-6)cqkPt?aP)PqI+{2J|fDU^(`g?;+KEOA0_F>d4hv^sJ0&~;(|!sqWnWi1chYPy@A1&(`$S}NGKFo2WkAgxb~27KZzmt#W;55g5zCvDVwR+81UM5n+I9?jOTeP=FVLZ(R|}yl%U9L?-EfrE~@;=$ET7N#;ahHaiy)hj;tiQ{sSRHcd;~k+E}>sxEe!L2`UBL7C?p$ijw3%{j}x(S@5?a8LIpgdp-xiX#$xs%V9Nl_^Ydg9$lg{q3CZ%PT1-5WJ~_a4uG_;VV?o^$=<EPyKn<q!Cw;YE-YE!de|q3#%o|E0eA{X1Zrk6AUkonup}}5&tf+!4+*uiNW_9F@&54aUILAa1$d6{*a96j{T1{mriSxw^E4b2Ew9u#0x>=qv#txC7CzC6z_}v5r|_Hd9YuYk)%PaE3s)Kg68JuvQ_2~`$m<cp++7C*u`IT<<^k(uk|GM2?<!_jIpR8=l1UkF3q(M`61YR>!#AT~bjcO?fZ%bQVn)DV%0(l5AV2d@nAk+L9&%|xpsz)wnr}h3BZH3cJ%co}N{3nCQo_4~czO)4x4{nFmKR6{tGRL{M3XH<j7-m!&sN|I*v}WLqoQ=dr+{0B;ajkAl%c@}jL<$VUrx;F{0L6ip({Jp6M^X899wCapL7=UJLYvL?NQ`DIyX3DOyv)FRKVA&zKPl?yScGW-tj3K?u91mE<P?GW)_)&sZTsR>{{}>Ru@a}{;w^}?z(g%``(bGi@0t+Bh^<)pT6iUrdHIt;x&x=Yl1m9<T4gyopdOjwhkd?|4+Jo%hGg0Gh8EmKlFf-b;K8oi~Kj1h2sdIv!pn=`h=SoVMRGfDXfk)NQG{vOi~=lvyx1;N8}7r4HQphMCMq-dojQ98tACKp%DR^D&vM$Ky33alGzAftHB}fB4W>Y=4d-OwebJrzYOSMwh3D01Fqx4ChUX;*~(du?CGp~b7d`n>X%r?SdfLG9Y|@-PcHKU+8py7O|pbvMQ;Wlakmn~6ccY5;@(J5bDjNuSoD~tJHEG(m}Ey&f|LHAtckJFPifxy7t-!Mzj541Ft7nP1Y()ZgBWoyd}Goi@h<#=f@$nXHET~H1ra)=hDzW)R2f`4{35qG+N7pup#NvlVgB6EAYlLnJyx8$IP856mWxKeG_aarO3WAK64|xKT#adqgWEGq<TZ*RCbCL~r$|Y2sm{pL*O~l8We;0PEv!WdM3ChplyS~kwr1q<A<!lBKw0ebs{~d_Dt+*FPl)0@aL$g8?{3QR!$$NPwZu^l#lo4Dk}?SbQgx%NFzDs7!VuL8c>ZXr_G|$cmQesVaG7Idz5Gs(7L@QzbxZf$l9<Asj#t{x(0-C*C|N_Iyh&q|7@VNnU7%rp&xQSoe<lBpPOl;0jJaDtxCoGDZ*mSV$C{q933LMazPS1u*%>iGSpsg!_`y7mJRGJf$`z&5TgCPxHW!NBBGQFx`I?=*%4U0Fel9-nKO7M1n}_p#!b2pYHV?^@H_6M=cmYgM_)Vd`W6!ZO&tD@V08m3C<`ch3)x~Oblq?y)N&u8kwCsZ@pYiOvXy<*OR!C|BO%&BbW={<Q*<_{B_i!R-s6#|XkwelYrmYB=OO4TT3V!<;+>kgd|2eO`uJJ0#NXmd1Vk0sRvc|b(6L>Z~a_A-ocJ0vOKBO~%?f81mm8f&?>{bb=g{PFf`Dogd9mDZ2)jK{W`1~^8{1D9_?<4Sy(Z>K-XShD#XaK2L-)7su3E96cD|7Cslj~Fl>~w*3ti;L)1ttcXbQbuR=|_@1ctR<7MA$Is1O9Z}xUjHt^_oVby3gYfe}`e%YdGi2p}Z6p$6bs8Pl?{dlCy>XdKxz`?I6bBC)fjCv)i#z_qYa*IciovAci(-FPzCp*bMRX^^`LdF%_1kMeL<U3C@N|dJb!Rm?=%<j$x=9N;yP6A9-|#<%9(sNeiC8HSAVAA2l$`H<ncVz(CR1snWIG7(fyf>WAY?ra5>4j0BLJW6V(rpkqgGzvv02>|d#6?AOPR)i6RJ+%4gL0)B<Q9e$TEd{OW23=qiC{fPM4-5!r>V>3A4xf1;sljkNH{@|fp=w+bXW?IbDpuUk8;7c7qb6x_d%;lXRa2F&W^FU!A5RN%)?!pB!?KIg$xI&cWwv_B(=_qZC5hkdVY*ydzs2u;Xx_Z^I#V&J+kJxSrXx25IRr_&x#cxkJAMrpNIH8pq+OY^~yr|Pfy%P}1AN||K<tHLfUGX}Qf%aZAR=IWygfUaO(9Z)Pe!yhrc>jrnKDs$9*;t=<7i)J~9c9V~+OUGhhK*d5dJ4fXSNLM|^-n6oBgkjCKn&|_t)TVfI^i>SQ6%EMsV%7v=*p6#4^9nt(d|-;(2nvANp=0;U<9L|fGqZsBe6=kP}8^AnR~%o|6umW*Hd!I#BGkilgF0<qp6iLyFbdYZnV^(Z7WLBd-Ks@`w@ZGDskpD4^Z<(*hJmD$K|2g^3i+@_BlW1ZOnx`NIe2><H*_mbFRfRiSp>uV41MiENRC_w}$LHs0K4}JAoJ+Py)o3!uv$BFK(CN=5oC(8+~(IPN3>B!iIV3qC)i<3OAYR_7r(c%^_`z1*I!fvJhE<kprIf>KuO#qfz0JO^JQEG^b;OR7$&YDig{|K1tXWAE+a{zo5%%gPw8|*OjY19Sodpp?MCM2vFju7VL;z8mzo%&^+txXqA&IgRMdV<Xo}k)sy81v*~v9GfC2XbWWk9aLTNM-A=z*gLK}@?J!+J*-n+&)u}SntO(qX`zAFU8l#}57I|4gWGJ4d`QkPY3Lj=;xfqQYprH2Q1+dFR7|<uq#OL!OSZpG;eLO?rRLEYdFh_@3GX}HgUWFJAxxNz`qKstdvru{TM*%y;3*~r2&bn)O2m>uj2J~E}QAvgxPCm`>U(u4*-(vGooTwpJV%^X~3N+Sez{LlpK(6}X5`LkVy_EK3<lD7&E^yiWSpM|&;}lu6Z49G7Z&-i2uwb*T-dIdkF4yva4yg(B3i~%G<qbpHXJK~~6UNu9s_X2GLPSg`U~Qf6G$wuKev2UrnNVB*x~lcf1OZ{6@JZzGP46KKahL$()h)E{K0T103#Fp`2bE<?x(67bw5n>`hNtPCr?0`Kb*xaW0XBnGl5WdqT)8bMWr~SQiW!KMR<`l&S1ABq^2<dkB+^D3jrfE*eUPUx9R-*ee1YATK9$UZ0MVKYPr4pOY|;_sa`A)pGDdRWQ{TO^R)B{P7=A&S>S?9}YS^4iP)y=gWr`rmntJyx%E(e;6;M>h3zNcB%Q1#E9ESrswpbxX;BvS*Fw8K+94#AFq2C7)kp-Da?V|~%2K=?cCGf)xn?1OGCj3HG)p1dfM?Dp_n(N?A?j(~;nN283qyCc2V1`+U;TI4B^8xVzvEq)(CqBBXSIshNZ|*xJ7)VC1&0Fq9dVkB8&zYkmm-N;bL#8Y;gz?3N{PD-l*5{fi)5k}nfGifx!px8M(GiV5m2LNlAZI`vyI_$os~uBEFI|u4g}fK?Ohkm3c)mQNr(d$yx`(_x-q$qkyl76Fso7LGmqb99N@HBtjF=j?dY)`(G|=HrEY)nLNyU2-%eUrcZl-(7gXXF5ge35GInrz}6vO5;XQWwHqQo{qpr>Vep&VKjaZFVukqK?agKobk#pvO1EEK$4l&g6@-8daWLL}9|s6Jh;c6XW`&ZI&#A<$>_cwVM#KdNY^m2Jiq&qVQ_(MG4~Vb;u?^G(rJG0MX(8q)UMvv|;_6Pq+z87ZV|UerlS12(0>+uNulDbLG1p`y)gMDMZ}%+f;B;#Fwa&5Fy1e$O{gEDp`2VM!bkMqQSH-a7%EJf=8PK^&DPr9I2qbh61&&AF+wLPL8PmbtuG!8lW622)H~1cXr;5fRV;BN9)^L+gZuY?cU?XF3jNLo(-OGp&m^O&--bNk*a;g3SP%jEJo3s(Wnddsv18gfDGs8b)(iNINVR1k!*+e3yG_?2Hss#_!&Zy3YHtQ@DvkWwZ)dvA5}XhRmrdGJ7lBJaL-MbQwGmcR~vrI1;4jfz-s>*uZo{Uj;{o0cv6}(enu9HC>p)m24y~9J@Ed$kOIR%c;>`e`u(E@0THKtjY+^in5ZIY>!itB+6s>258>vhbBg6*H9>vG?VprXPL~NXBd?<y2Y<{5C1_;D&4&!<i{L(Q?e=TGykfhx%GQ+=>^iRN4cF8uq)T4j7n(BzrL3z9@3Mh*WVfDspV^|U+*0}FfmbY*60^|cYKmtv#70FN6NaUosjaAcD^@N*2Qy*zY@U1%9F~JbJnC?EqvGkRFh)Xu4t6J?Srgx`*U&Y+AL@QTRO6SRZ_w)db+KjekYl*cqP@&3s&tTQ3=N!kwGaiq##+87bMV<mm?S_Cfv6cE~$fOhSD<U=~~{OO4uCr(5*-!BqV0PhwR52D^g!V@Aa7ZSX3UV5(<<C9B{B|m>N@3<<m_yg(^|%$xE9pFv6EzS=2#{$PwMxxcqi^$jyOU=;;qeeK1euxwoNtzxT#x+FVE>G!x61K%sTqn?l-DNt)6$QH(@2L<lMVq*+g;3l!=yZkq3LRCRN@ZJUPRroAa|6D0W|^xkHL=Mvkq&|lwjUn?JYi#`Y^-wU=^-ek-r<Z7Yb)v11clC)Hx6O_NcL7VH>EIT?XN%aTyKE2Uzd!i(a7Ik7eL+&`K_UTO}&n&+}c`q$-mYkq$3`qd~Y6<n`zT!(|5e8!JZ6S;Mf+1b8`n~~|2k8<7x5bAL?=lHw)2)GdP<QG~Z7NbcI``_SLKFG^TNmu81AsKQJDr8v0TTVAFA^;llu^VI5wSF2=R`wW#;R05FBR)keBO1HrWjL@qUnGeftv6sS19gXIyN0XD2*FFO(3ulQtr6ug+Q!)@1t*W3TR+{<9n7CeU=l>FlO!_m$S}Z{CDfG<(Xx#V?T$o*CphI+Oc){wVW!h^lHUiKQ@~Zk%1zkp+&^BzMi2dGA!wX2NMgQxi#QR46=o<{e6G$-5Ey1Li3{8SiE6N2}3GjfWn3*nQVBZcb_v9dR>jI)aT8Wv~WAF<!zcnLJ(8`Z7Pfo6QiGk(Si9nYrFFA?^W~SjnN@e7z_^*mPW6Z)FSm|S3e8uewAUM%1k}(n>@wglO&a}DMOlW`$?AFK4SG1O;CXg?GJlZnBk+oMpg`@Zf%xT3g-`@lf3U>CcCwxjBsB@ifrgkVij4IWtqaiq6ypqFLlMz?GMQOG~9LtfmweUwsX|`|B`n6e+qZ^$Xm*t29>H=v{N1_zaQnorYupr1_-2I%A5j(5(vYbH#c*LkF)xSzfpttjqIEd3Eej!_xEqfs-niB;~;_@8b0W~HpoDM#>Wqh$L-e^|L!Y0nwnk#n(s?;AQ+pBiOEbrgFy5wRn=$-3k0-;iHs5OV}uc!gj70-5f~#tgyIH?6eZjhPT1Y8%-pe-1uvsAP$83yhg=vLYCL>D5D;d=WUz(@CL^PC9AMWD;ZQO*4CJ9aGdj_iTduBO&3?g#t86keLQqA#aKpa`BglP+LiAn8!4*FtC%~8i#}NC9t0rg`65>aB?OS405JVt>|E*>SoIVSmfmG-p$STIjDzs)0g7;-{3K+Dngx|d@*|}A%Ao*M5%V*0aEmuE;E+bsIFHx9~7P2Mo?<M7B5#j(6BMh)Kq?g!K$3^-OVB6<MfJ}f*Bl)mtU_{jjnU|^cp>&2|{Art+UaPaLJ<GBTgiFaU_VPvttMGU{7tEt`Ge=4;eqwZt?);G9x&?W1y-$@$ARj29#@+{GlxR`a|Kn<^Xj*Smgal)Q;oRd$AOuEciw>cTuX|Z@Lud3C^J}ouDDC8DRf)pv$}&nevkK=ei+i1g&D86@r%@bI?bTBjjiVhdR812MYdSWpg8}VgYO1PEn-0vm@h)a`7e%o*lt^Whm6D7tck9D4)f81w%Ar6MT;Or4=`uNQnbDgz6(Ta3?dr(~DH%oH>yoEFq3_5pQJjeMWKI$(Gr0{SCdz1JLK-YHJ7C_b!subxbeTy6<Z&kiOt&W*7>0!+7dgyXx?QLQStTiQ(%g$bBd6@B<e8`400;_$FaQ)7BoBz=;dnG04bv<X{Um{h5|f~a6a^09*bopxFk=~H9AQ9!00;&H3;@JRUml9{`0f|Hs0gh3)HzK;yZgOq^4cghCQt-$s$HT>03zo@)0n;p*tb$3G}Qxf(E{muV?Coh6TOOUz%1yU&f|zFPit+PS@%AWAS@UOZMOK%m;fUnH_SJRJFF7)neiS>fVv8BaFc<C#(&J@BLe&>rKPvn<Nz6)m4d^Zo>KQW^tV?=(5niq(zEZL??)?v)}fB?&%vu6wOe2Rbe;Th@-Y$w;$Gqi?(*4v%Mg_?ru@78kYyuKIgOBJLdBtNmg=IIw+RQ@7$@7(0(mp_OdiXh{;E$b7*z%f=*bNBF`j#cTk#?I^zV+_b`)Bg_g5B<-E&=)11ML9T)C(^1h(=~DB7)3#G^|&_l{Hscl`t3-Y>IS*{685GpbDC+lwx2O=iY?#zhMNf#J3vnKPkiHS|B_F7;(KGlkb9Sw`Ua$b@GIs{*XUp^_KI*L_Wu=B4gG$`D4eke5ml7AOOW=Ur%04tXu}!cOY^?RuVgO_Bs91;0y!2Xo{m-n{wdk=!Th)|Qdl0EvMKS_@=tKo$hB>o>*=lf{qmxJ&>|srB5*^;|h`WUjmVt-3$fHls>%Co(_!V-aOijLZ~AGgntulONKF!X{_zjz=T8J~f%67c0ydzv;0K?1=(n;CehfoB-6&f!_}&Xb;56UxYX*D2sT}(FrFVVi~|)Ou|G^pK%&=JYdVE@+b)9a_n7@!90St{1NOwUINbl6ahD33l!Tk$%|AMEU%}2&ec;(SdUyrbjvm&^8@*ykE-+yavoR$(Lko}@jUqKijgvkD}!?h5StZ}dQ=Ow2jLk514nHVYr`dChF>$Uk3p<u$)B~{cua+_c!icVQ%4(II5s=l-jNY<K^I&}pm0j7Vw7b~K2hQ31B6--XcevGgRY5zAYP8ALG;}TT^ePsF16Ie^cxFD&b`wdS9bx)-9pL&ZO<K<&F9XKTLEC^XZa)=z2($pzT~%C%ede!gi*<WDw6H6J{9hlb4Y*U$IEkD69DAfqAS`~E?1&8RMk>QMPc?DpEnXZYg(lyiG<Rb=zXN+)8^m&W#Ze{+U<cS!<9VN8y+#6+p|n{BxnvdkO&2;sY?n<d3YsK;pgcUBDiSd%iRNRG07Z%^wQAMP&VY9f&=!KF@vj@0o#YtNH#p>Ro$Z5GI76k`uHgv;74&gnjoEG(mNV8gt~47)H~nbIT<?00&NNWpEu5<UBN76Jf`5sTS|Fj-a=g%Gti=PCO`=Tyum}aLC1s#wPtMn=?B_7pfN6^?+H1LWBLvqIY|%b+Gb4CzVFm(aPWOj3g`PBFUD4WN_kv<n+qDz3g3)iR<xQB&MlIUsq3nV2mj-VnBxBUyJ3o`gl5u#YT*vYNa8`MEECgVXBbej@bx__&#9$w3W6w{To2RYvd3!wM4wyWN5Y*A7|L;7&fwtKYXj>A$cR4im@XAent^7#(U{sBz+2MMnfLP3Ayy9<*HvjUkx)^xGsc1k6e!L+Y$#;pzTx*eki~9Abao8MYn&Syv<Q9TW|dx`qMAxELTR&yYgl-vG@sQ@Ye~lo>xff1PXaymvJ#8W?F*bfV(;nbzAc+FreD#DOs$CrGzl0SZ0xDS8Q)u?Wxvu;Vrb|N3z5cmgLPxN`7a>_T}jU)2!cjv3zMf)LgX5`5^)wY7l=7%Vdgs>#+i9`PhV&bE<v!TLDu0*Ys@wJI3&iUPgLUT-e#3vnY}u<W<YHd5P*-D-zQZQvpcMo1GA#M<4$dPsN5c!?!CK$Z%ubl;q$OWP6;Qh7lGDPW2Q2YupFeJj^$i|lXgV339SP;i?ZC$`uQ@?vay^7m|#;)%VmRS8kXy>zWLGk+nXbFG<@9Wll$EtG=hL=WKwHjQ3)*wTa1L*!G!J<!`g`mdnyymv~nYv>09Gp3x8N1=%o`4GG?Xp*${cDz{r4o?(D4+4BF)s+Nr<z#KgU2o#^ZPkgsN3gsiABW8#?RU$zXXn1BPUjp`VFuHV%2^mMoph50JmX_yZ52V435wqEc+VSg=6I4MyPCgHdmkl8)+cRd=ZOzkd?ib3k~h+QASDJ{zb1_?^kK49C9*J|fy#ZPl8REkI3M9K#R)&G*zc_kqFNFYrkO9*s`2$zIV+)%TITn?e(X%&FjaDDp|oL|tOvE*yRtAPZS0HkWCH*W-!e{)HX2B!1rjlxN4%@mVS9`FjPP||HZK_Rb<bioRs%H@TE9&}Xp6btb*-xH0(zo&S(ygzSj!}w7E>X?^jd@bDWDidjk(tF6{6OJgh5tFEFc?)OBb_ucLSgXJOL(Kd)ZZ!;ED34^vBgjOoS8fIPkQsjtio{qfyDc;b(`>xx8*s!q9!uYAhT`a97#d88UJl>`hM<WVG%NK5+6KKhbf*o-rgVfflZ4f*hAq!V<1c0rH}WNakfUTp8}wT@xAA^fX&=qsnfoGH7->gjC+nKFE$NGAZYli=|HVwT74Y6}iFQK|cz26{z^V^zc**prp*-|N75XzUdnhRO5MJFiOgk)rR35}PmIW`R>@7MCOnn;0V+u+f@u{oG?%C5CjQ1y%yf%`b&Y}VOC0a`MZ-vwEw!EckF$|)8OFZbQAqb!%2@AWsSVN={j^z*tRwm~*QqbzT2>(br`g{?l<85h#VW8%tS3?eE3;PYU177C$+X6$x@ARNM&TZFWY1F8}2s1+LUS0(nD5dKywNqGczxeuh!*Dk+8L+x)v+xK<ae9!U>#xC9K#kuM^Y3fnC4f{(O=XY9vW%;IeO;C@|DPIAM@Y)ki~=N_7QA)szC98cRa|y@L_f6HNhWjk%1deZm~kbWe8fOVJwhSGfAKbcj026?5`+mbHg(hPNJPhIDF`&}Qpp1sY(Fz7wA-*HW~oB<?3jWajZJJK($C8V%3d>0%2%x@piC+9mFun9M3YD&Vs1xaBdJdy0)(=J5}?@;w;wHXld!xNXT0$v1c7$-L&H=F1IM--$@ViUNY4T{gG~i>eVOMI0u0xv2eclKn`De;UEA9n?<?pw1)uo=6v`E`a&U|5&G-}(Wno_jG_`J>>ShJA^E8|DP+rm&Xsv_T_A7|29}R&N^24O$v-LjyG@@W%hMiw+3!;N??U4IA|I>e^#IU840PRGb1)(s95ERhISw214=d2&V7>0gTK^tEo`O^p&iJ`RPxSwb&GWWLn32H#a#e22f4)0zpl1-b6euYP)j4*QlIXwBHXKb>vww~0Om|HhM7Op^H6alh9ypUTCG@=EXC+OYEJ}{`m2}0xX&<(vRY)=IP$-gRTq}~KNz(qTKAtdDw>fz*HdtMZAR?omeXj>F5R!+SKe%#Q5_J%myApn$0vx<bJ2Q>p(rNIIA9x(ZiexDs}S!wH_9w^jv-d*a@fZq5vF{W=i)*Q@+lp0_{<j0-1C60|n5~_F^1a&n=W5`IdN9UAqLp|^<rUh`$mJtNzV;<#Ad;%Xo3@>NY#?-686org!IIt2u5{|Bg*GNDabrj?v{^)`^@pC3>E1Ltx4s6IQ-mL4Y20%*`XWtc?&bLg`J!=|1nfQ2=z-XD47XjrxU_=3(*i*q)tVLvi2_OKP+9Uq*Siy0Mi5T~LLs*|Rds2P6)lQ`pR(0t?#7%sMu@76MbcWmn#0_;ANOwb^F8?bBi8tkc&m8~Y3{hoVB}2wbP3ok(LH>wXKw6sqK#$>Z@ZN+3-5Wv^Wh{8=1!hN71mmP=E_<m(eXMZJTZgJn%r1sx`sl2B=+W7H!Vw%_uYF`}9{BW>k#rfN7U(Lj!|*n~)i6yTa^h2`LUuDZABWFX!PUC`EDvwW?b$@pTw4^ZkBlb-4WdJ!A<^<E>KzxjwFE9CT&mTOgx&eN$t`y~K$j^+9pendZU6$7{lt3Ol@#i`!hm!fb%=~u9a&MVBV(Z!H9LJPxN61S)Ixwcb#{}*Yy4zP>$-H=04=swZo8wIV+`PzR31M*h&FW~MXCPDOSZN)P};clM#g|Lf-cyb{E2SqK}f>ejI$FEN|Ha8_dLdk-=JtL$4MJM%vcUB0J*S-O=*Hk+Xb*T%8tAvQ@N@{mZN>jzI5Eo5QiA!s+jHlzAc~=tc}hfW?up9&U<n>^R6%Nbk_9FK!EvMr_N}iUr!&ee=gnY@)vrSsne!Ow{oY00SuxAVtphG<s{icQcveZ_ftmO^3fXs;CBz4O`4r+&734Yb5Sa2YAW>M+Yo-P8|VunT~&~{LO`M``T>rCxRM~QDr6~4+CYMG_J7g5n0noP#PEW=q5b*$@0wd%9a4ArGpv^MqjjYrOhXOp<z$Z?U-&z=F)%@iF<BQZ0CqjUFJ&%^f?vVc>K8#~T=^RppbPN82oL!a>IF8iAmWa=Q!}Fokz_v*>yur2SRF)Mp$U7I#CT(EtccxEVp=0CH@-f=COg+iXLMfo0dlCPFd{qnafLJinsCn5kq9ne5+C&kBK#ttLLUaSdSuCK?^Tt0`u-#&6jdQ!3H!MIGVD$bAcTaEvtv7bexqEFN`EtAd(eVHZ1USR{X&r~iSjfQt<xxc-Fc*Cc<jC@U4nY7SR@$!EmZCeYb6xa>@TZ4Z75zPHJCZ;%a%a5U2l<D*XwRP&F_>(4xd9_bsOSmHNh~vHq$o(B;GK|tW{#w4@S0;>)nQ8xW@)ic-8y3MSAD6Qb^%@avX=MKYz3^p3LUCvAva~bd)B{3$_nuI)AN66fZx-+2%6{u*_EeG!TbfCB#-<+d{!{3z~ISdVg3Ec%ZH~ec3wmkMLV(vPE})Nfz|p)>%(X`*nu&9tJyW`kLJta2&TBsvT^R;2jX;>HLHH$mKb^kLaorLW>B(Q^FuLr0}bPW2k~N&HdY6;Y^DOVBCK+)5xl!<er(vy}@Q0y74E2CGoFY2wVhNf!#<1e%}R*JJZybYsBA?EYu>%_%SGwSKZ|voTklna9X!{Yb8bslovVmSZ^Jirb!#Bw`UAa6ZQ*EtNI<87WXBXOk)#2KNh}BFyN!S+qa<p+Rsu&iI~BMEz=qf5h}ub_mDz<(Dx-hA*+Zig1Gq*L$y1(+Wf}+IskOfOxxc`K3Zb$bdFhztE-yUtX5dCbO7(?9v@eN;eo1cX<E$VszYL$rp0#j<J0e|*iS>Urqi3#7C2L~*)j;w6kc~7!H3e(t%9Z{yz+rkApQi4N0rPF;sl=w$wyb<cxkA*^FGT}>=l$vIJ|`*T}968L6L70$8Jwa&}6~lVnF?A%+PTr5j_vd(l4`;Q_GsI?V(7~_>CKtDY0|;nhANbDp}w9O_2wZj839f2nx!#stU#{j1h9_fm!_k@q#xbU~gZ?e@Ogefr5!5?oBxXX6|dL8}0=uf`o+NP+OeA#UZ$-mO8`VK#kK*sGC5PHb$4stPsyOrf2(33TIy`R-*EM$<_OI|5Fo1Tr^8hh<tP`1cg#;hHoWpl#M*97m)=}PhKoToFhd>ka8#qPk0;BhK$zmvXt!wxDg*1cPjdCO}ouDpp#A6f*Pt2Cw)qbt{HeiRC;@s&j-8i4^E;oJXaYS&+Nx4gw#mDLvW~&dm)q4TSa&MW-9*F9!K{M<zr?jrfFX%xv$V(_ksO6+2%W!CR?D;&#6e4DYr6CJw_7bH2_-2PN%68R%-5MFs;;teLv{JF>FA+_ygZ4g1{(nw=o;jysdFbla{c!Lv<oTo8IHHZ0iKu(wH6HB9ufU8tpgYEJ?DGb@4q0%npLV-Fz~$gQ$y2;<paVGdp4DXF8S?aUoJ)+PGsCCn!=BCJOEJxc7iw2{dmJ0v`x;HJcIEW^L2pF)NdH-_RN1Z^(v*Ty1s~yAh78lDaDE_RhFVH6_kHHg2ZIA#^vb?*my#3A~A;Dq0%3Yzjw7hS_&Dy-UGJ$2SB1E0?%^f39p}bRd;B?fm&2x1DV)jKYS3QGwvJ0}M09nG&DX$9oHn^}-U$H2u}+3D_O>1LCY&&z54a+M(N+;e={Jyg(7h0pF-RE!W10JL3w1tNAd|+nO4VwQy8&9qYIKR*YrVkf@g6ozT*d=&1}4tEI5@JOIscgJ%wQWTX$TYw1)WRsS18x%DI>il?c1`qSa05d4L;hMoAUuU=?-d+iuTHKu-%BTj0nkmbHn$+WHgUkVyfbFZTT*{C#ymiLpG=e8{R8;|R2)PwRtBr77M>)6J3j|jpu>s(U5q3G>BYQ3n#D)Q^<D}N71`;{_7>xdDqTr_EC5_NL|G<42_=QUmYABs5o?RS#j8LTC#hhI7*W^qQEauclc4KCrZL+bVjujjjqQyX4?*G@KLx|QG*Pw6Xue)hJAvEnwj04GRu?`)vChq4TSbN}nNig-(XXmSLii?xW8k2TjBw2_N&0LYszI0pQ*TslJgFABtN00YNq0m<y2Tnoh{89=>4nSk0Rx__(Xy_002=UFiH=sW>9)HOs4fg_u8P3rUsq&`ixPbfl7a+>9?u)9}<T3p4n@Gq!0ujAIh-O@$`Y5joXY_G#s5dRe~qm5Nd|4A#YRX?0%qMb*s<4(=QH)UoSr$rR{K@}D%TTChPwLgDY1Sb>Z|4lpZ%h6USR|TrR_O>%KzQxG|H-R_2qF{mED|F04)9WBwoUU%jcGoMcf%2+d&q?-Ztmwk!Wier6gkOH?^r-8lXIAyIo*`4Ff@d<naV!iNz#3ivV2=LfYx?5YbPqKEK;)vxr^s+Ad3c0R25t$FsN`%5{Au}xy)E%Gp-!I;pDNsgs#!C@&^s#-tw2s?DUzGH-0Wx?IxYXm#gHa%7C-8dk%3lSlqc=mD9!CE%VBo0o`{Z6gT!N6Z8OSWwO;i}X5VN%yM;U<3-RB90*`98Qm%Fpp^a&rZbvdl1ucDr0kPDh=dL{WmONz4V$j_*#93Q6uJe^{PzaaF6Ou;a$JRh-oAf!}+K(*aglcnV1kWvZ1&s(^KJMrB!P%{)8)=VHo(Bur{DsB1n6*hJfX9j`z%5|yK_FMhCXuxsJ{MP`VJXj1?T_AO9aMqVcnynpu~_aIjyiRE%75ZS2G7xOB+krV(Ntqit;Rb4>!okJNt#^Qb~cTmE+1_mJ-SDWk9XxGzr8!!dMKMKNoItODLcsFA+v|B>`0m|e-Kcj=;T8{qkRSBpT?F_roNa#!-e}Vg2WWeEfMY6YnN`@$!ti%2}`b~z(=nQmdq5?DoGly?vZ<v5d`b@O`d`3wd3|cw#O6)L|&pOS9==;U(!$*Zc$ue-tNK6a#@pYzJ^E*Epc?4MZ8d@_cJ@255ef3vpp-SfQj6qXEGtI_AcyeaxH^~)it@wCzWS9B!qqFLV^GAP#Hs`ZQnf%<|J2qrsa5|y%Zi}g9i&l;UEaxxhWLca*^fb<&+e3Gd^BgmGb7b@0xkmB1%vpRAZAYG(tmV-h^*iO+JM&K1Pc95}r=%Fhi$ywL=zhG^?gFcLT=bO^RE!<`5G$I5b#%nrUjSVqL_JA%>!~{P?|s%;!&TTKmz6iI{BpC<9hc)}eqlWcPHQ7t;N}|5+4%3P#$o?>tQtwSF5VZj)!|^F-H?dygQ_q;Z;#mODsr*aECiljs3B6|Qa!`-}>+s5c9X>c3%-OpMGOG}U1?9DY?rRXckHR&vrq*>GrB4r^t05y?^tjJ;wB>YVzAKmN2rKIZ|2*$%dz+o;p{&;X4F3QleKbw|P&<Kje1bAxk7h>-#@w4)3YlDfojx|iKh78SvSFu2*pz&P$kn(?&8qKl5;0x2BFjf=6>Y@$F%tU$tR(*K#V1{^u6v>QrlhrrxkP_JEJn2m1Ie4-(w%Vy91u@3rY8CH24>ur%FZn3CKLC^^*rVd^Y=iC6H<8uF`GvN<;bl?5R?CB3B7Lay@MRV5gYMmr8<r31wbCCfYk!YWJ57U8l+E~Oc<QQY`M|MU^)^<*!wssWeal?ZWo)+l1#|UHybVh4SiI8Y(r<)^#n7aVuP2UN$o(GpsCo32@^^d&D_sO(pJ)i@#{~<+$qc_iKl^Xhk$jBj)+}D>EiLC+5l)Z0iWg(y6AhPON%_v_#>m38nPeZJNt+ANzV@3Ynh^#rKdP9|uQ$l^#wYhg!jfg;K#7J$KW6HD`cdy50N~0~MAzF<P-5KtLejv5g**20CXvMss8|;jw?fKhMVbH20YWZU1il6crAV#(s-jPI+B}JIzSzXo#7F<#Icx!lkkyp7*%t+bD%*@`T*9&?o7KAk;8PJ`x$rh=ap$^xt7aB3ESB5-aJW**wnc)yhVZK=xT3w{F_@VCXLmW7Y-WYY&k+C4@XrB6x77>(@#&Y9r<o3mtM9FFu8pu03T!G)5<)U%nI1__m-sb`Gt55<c9J!RukaI*-T?8fSUODUgWgMhZa3U7i-9d;B%K>g!8;8wxR?<aG5X}hDPh9gXsWx{)4v{p{pR##TvadbI7d#vdE7}+#cMG&#vKZ3A&dI42Mc#-{re8q9Haf+-e67qRJE3o-RyKtice`br!)YKOt<TRolZ^(tO*5uZ6YFAqu~})1_OzZ~#<fS<Q3bE-4_sixvUprA5k%0y_Gm@S-}lp!E4l$507JYvhoFhq6i|W);>1Dj^$^=he#o6d7uUbZ>m#o$jCC|rh1|lb3<dI9S!}z08`t=Wxw?~aIp50yV5X0aMp~XOIvjJUJvkc#8qg717D$K66yW!Pn)6bIl{a{oyY^>m5vPGzmrFt9-8H`W(4yI;D2Dt;m=s@-ZO1s{;Z%po8_Xt=9PU=hPqdYA2gj*BjKPH(*>x8vg<iH-pCfp|oUUDu?N}X#Xugq%0O-MV^6lD0N7Ww+ZqI1%#XbW%d>anBVusjepdc>?fpWMmPv>XGcnErmaGW48%iCuOvEt`D;ZiPMDcHKS1dqm;%YTKaD+DIk#+3I`Q|JZK(HrZN-CSwl9tY*RlPG>ST`nQ!;`Ph4rBFA`h#)p<6wXJn=RQ)89pFYZwig~k8%afvv!c`2!cQl-fW&Zfy0uvM;6UeDeDAujj~?5RF?4j&i2!0lB5_q18%drBz_B{~z^D$MZ;8$GSYby>>0@)UIiL&dNq)TdI?+<&Bvh?XybQu%$uEC?0-nJ1uxfPl44$&Ew=(Ka-iye@15EqpWC|r<&P}Eeh**kY`4^mSLHUn*kI^PYz!3!&`N7Ak0@9lckoQ{eF|;lNn3=^rruD9QLSP1lE;9q|994~M;!t}`f83W4wF8F7SQ0cQOKZMB^%$2nBQ~;vB&x6?>@KMJKdQZ5nZTJ<5uSbE3;B>(#4S9z@ERX+D^}4&pobJQ^H%5&bsh;{8bZzz8^O*RVmt7uC3rFfV{siy8XYH0G&W<3ZHXV?vta4-UCZx!tu$8hY3z=#eGu>bpjAllzq;lQq8bj3HSw{VZ$!Qa48KLPL&E}KP8W-h*!aYoS~X+Hu(ioqs(GT$_&vmLoM9?;pRV14f9N4S?2O@Y-~7$cR(f3S3Z7@ZdVGL?|H@q03Dk=R)~Xwr^3*r5!QUv*r3gKM-cf*|hhZC#<R;;Y_6;cju`}{_WuUJ;$;t%u{2XopL0!cB8gA@tizK%&tVjcSgJ>Sox%C9PB>hag6uXYqo5Vx>kP=5Kv`i5|oKP^$K5gGCepCRG2%G;X0V{BS+Wh(O@z*E$JtPp04cLew)*_>j{tBcDtBEWgb@ibC3RI~;a`T3gA$%BZ9zvzewP;~v1E{4Z@ePxh)iu~Xl{JHxb?J|7BZ1s9Dd(JRLx?q>D@I+1vAEEf1hSP46~l2FCy#FEvpkautzfY;23N;0BR^c^gcc=o7%sZuW4?2QWUb@>uE(gA3jx49u*it=FDIL-X^;BLW8Fvq1cPOU{K>66$hpddQ+3tOdDsB|0w|o{WFWJG;Lm$B>K**)CN6vg2+qWDXaT(UGchHeCT0lfa~K?QYlFk-!%Hkn!EB|?q%an_O8qhC*sRTlk2r`24qhT-25HaVwYZHfM5&jsYq<qjp;ymBoXybaYLngLF_*|kqr2kGggnkG-5zDj=ha5#vk20%?zS#>3_42oeTA8EUHN&1va|&uP=ilHaxlcWkoBZ%uo_AcyeDuuk+0i$oNvED(`E6NO8_^3Kmu#Kmq5^M+jO}u3l47JR+;k|Ci~D-G-;gtvKQfEZ6u3eaHyc*J>-@zue9L*WM{(TyiFGK;>Sh<fuTM88J=<vn3_`FRfSGg5N<yiR3zm`%<Ywyz(wa88q#LJ7Y0QDWX`b!baJvWn-^;&fF^_S17z;MD@D-nn9ZD>8u~P)6PP=`C+%z4g3Ty1K+tOALj8}uF9zHx6b_9mly->_phERptte6aUbhx&6hPL6AA__7zZZdc){Nhp2F&%Z4p-ZJ7uM=AG2rS$)h_U}f@$OFU}~%?l+Rf0uSiw2BHzwJH6Kcc_OE3RZg5p(j3YzkksIL;6enInjaDCydi@Lr6pU*Yfq$m3_jMwtFiC1y0YDtV4bOp<0NsBYDLTI#*}#}ctu^b5aUuGEyce<4c#v2ig<zar>=1rFP?1<Ym|ctec<<4!{fM*gx02L|0dYGw(Rb681|N+obV8w^C*JUeLKtY`R><)}-xONtVL;*;p&VkxnWM$e$>))LCj|{9`8Hi}iF#^&dPQnR`OJOQw`xvbL2m3)Y<XL}AX(=HKN$h!Ea!Esm=^$@g=5ShK+_ZMJ(G$!FHDdx^tRivRM_DLs94pkjt!EtIE>W-_FR#>{_9d>W|xu>NgZ)UsSyBPvOVwMG>U=!Ce*U>AKV9ZGWpL7Ae7~CT}DX&u-E)VMT{0;b=D9zHfJI!t-Wwc_)w4x{;y@>8yeuM8<1v#Rp4f4_kqQorjc+yFn(&MR+k1<p2#_MrH8r|g$55jJc8xGnx{Tv8bky+SN$D8$Mg0K2ODvGCd;6NfvSAuaBWtTMRV7$4D?3#0k7`3>zRpnx2~ylMyde-)PpN$0PhokF`r9xfOi`gYiq&l7u-ZO=gokq@gGc(3m4Ej3@%!4EX03KOzrS^Ax*w$^Nl$`mI%@)N30vLI%@)$Vu3s^fepm<Z8lO@b;!cUF9_Qo{v!(rtjM<Mn`Z!00V^$eY#Pwg(Ia6Fe#(mw;w|R}9>j&1k_rr_{+hrTR^O0pwXNIqoHz{P2Kf-i+bC}`5dk9rrQJ@Ehidd^)SctX&OwyKIcd~xn4}4s316jDNCbJ5_!@Y=#KTd=p>R?l_smxZ7s7sO+3kjKVgrlPV7|rb^uYi&hGNkZ0v7PI<W21l1MtUl7PgDZJj9n#{)iDWd_2+r*`nH&y*)RAz`F)<kqWzy^)BHv28r0N8&rvjgGK(y1`pj8C5HwOQzvk8Sh6O$rRvNlO|Ahp<OL_;iM%GB^eOcxY9jNCRc^ov4rGRDp%mZ(i{Q~8F=Z3~=p_`>swEs7<`N1~{)>J}FqT3UiD9PhYg|AvGmXatq^fd()%YX174Zx3Zc#v|wv!t^2VAnfwyXC8?e?<@A+JG`q}<w~42nd_3y>pF^sl(uSE<PjrsG0!_h&ow!I{qYCh3wLe8|NG2)&Q{UL)sufsqEiV?#DVAka-!Al?#RZieT2_=V0F6?YG|Xa)PP3ie};+-{NH+V`GPWJOfQS>y%w@I_sQXds~a*o*-$aQw~i1Qe(^-ut;j{D4zIYq4O!C}>fBAcw`NIL0BIpF|c%`-PK{JKMQOIIFt_kpf#q<k`y9^qGtkJ5ETgG`t#(V3>JBNE{{7+vXJ50OC^k<Wgi-H(yIPuN?+WqIY*blbG7Kgg|vD+D8Pk?6FTV`NnBdP9xYiX|O}yPHh*S(?ZB$x<ULl`SgzP*nuESQmlHY-v4Z+frbhApZKNEf#*o+c?j{Zqhwcr1pN8|t9Ju8B4&O0!Eps25{}Kprvaw3vKsUfAWR;G`)@F`9YLW>nFJ$$s%3<EaG?=vgrz598Q~M`cs?ma8()r^QIz>sF0U(SBK_VgD&R)&h6=qYh8we;W!{*>uqLRGCMrPWH|#P*M%kPVub&Xn^n4Ud=>izN##K7HRAf+S^pYfxm~K+()%aE9PZXON{p;rk>;b|%s(!CzvWW3GL%GZ8RQd<R9LzNrIk#T#&VE@dTv91LlJaK#j!EB6%SAipFTMK)lQ<j{n<DukS8!DyyzVIIu&wG0IaGRk+Th<WMi%HZOrL=E_jDl7Q@voqNSYl0P#^ttRS*VlcLcK-^t7A~9La-oSVD^GJBuOGfnu0(NvUSvQFI=U2Nzj~*KG9h!<+8S2jN5UA||Fzy^*l-h?gt5F4b)OVdOUlKSHSKLJscDV{HSAyX&@E32Z8ZWqT^Pd9>BZ+&?ZMC<cOMQH)5qL~)QhYNq*M{veT^D*zhEXDuA60-wHOTnf133i46xO1`T8Sgcy@9Yn2h)^Fd4S`-F{#IbmE*!L=mVLv+g5wV6d3Y~zfX5~sjqgNjr%m^2|NOZuLUX%jq;t?uQ1cQ4!b-LIMaIfGMl(F#*$z3@(P%Lfekc_~0H~7e#l~n`T`NqyuX_u*<(mRDaDwA~%+q&Gs-rOM?F!kRJwhKZppd#N*{6)iXWi$l_jIBG@c;wxloE4Q=$6jx<V;Za`II@I?{K<N~JECvw!@Mz$ibU;ea(<e(n4HkhRPxee#r34Q>Jnv#J6jYtpxd}jJ^3KK);wejOE>Cr%YtGoH*^XUc!cv8LKf}+e^CDjdlAS1*>)mVjnul?>!=F?u<jlj1uXI|xAcb>b{Ouh86eF~GJPt+xcI5T!mhm^LQ>bY7}R_FDeBC=KKE}l;i1wBp@qjMvdiZ&=HO~7@%3+-%2*qKhT=M7ib(w)xV<&fvhf~(e;iG##pRB@N=3#NQmP_}-&>K50h&;(n%g;5!u*uhN*z4%deZ~%=0D?7h}8<}FIrDV$&^2Jb@VWIeS0FzL0}Eg9dTh7gU*YM|CEo@v(q8bS^<k^5|!pfds<+w7dHAV4+ZEy(SS0!Q76grea51|(#6YmpYLMG_s#e$x+yV^Uoe$S$-)s5>EF+!0A1MS9CR3JFl(C320wThY<nOB%Uj6NRms`fvHs&i*x-8oBJmvsd9f(k3w4qxXi_$6>!dO&i@oF<43iy2UK<|!$?eJU=@v0QVNk-SG?+TqsJ+pq4!0=Z2_(t|;dQeM)DFKx6Q-KHP+l;2KSr<&|IE;uM58(<9Bf*EA`<RaXrPd^#yjiw3F$$a2r={wU^Q+L9EO3B&mHpOx%mzah*{cAxac6U`Ef23L=(S2yeyd~v_8;p#7)qmZgT1%*nfD7x;3}>oO(9@d*z-HQXk7K1o#+)?`C3KFmXAX1Cu?_U-2ZsAJ^!2aV%@nRg50DIvY<Bdq!bPme<8flljZkEZ~%>rv{qnY*K38W-irInUYj+Wm0NMM|Yv1!kX-OSA-vXZfvf~KQ6>Mx{e)A2+FbY)NO*o?59s9A49`>v)x3m68YdV!!S21W+SL<|E~x^$3u-@6(erhY=75LVZf(m(^cS2iigl%!hL$@QLE^DwTfk`MV;WWz&Lz{)O@IiC2I$8#2L^4V3eAW1Mb7NPU3i&hZ~BD6P?Sr@T&q+_o$;<AoJ_<(~vSq?Gx5I*+kzvCD_cC?1Kl)w3har;mP&S0Z;Y^A8-EKqN~ZhQix@3bt-ha$mAs<DWBTxrZ=}#b$$7IjmarC6Wl_Rr1dmWq2}}pPT}%B#(cqHcNi1gESQvDku8IIO6UOB*F)ds!ic>Ty6sjS+;j)-YJ#2-@-ADKqb!}`V**=yDUs{R_rXeXqUd=Cd;#6YJOEb3xpeE<U6uq*ij-RB%%v^rEcEA+GJX4tJ7&9rS&4*)*r`{ZmuTPdk_EW)@8q(R1#f|5b$2Y$qc3^O1G$QnudHN>ewn$|2YS(?%`#)o%eHa6r_^*|=$Ipyz^ziG8(@<~8PG+WW{W^nz?-W?+G|a^2vLe3X^9=0r&z=@;_)SbDDV7=2foLlcd8tP1B~z`9VsrU?VB)1L2t@@m4Gu6cPZKAXieD4(2$3Eu|s0P^EvPVDE8C(%174R*}TcaK?MpXc?nhV+nhiTwQW7io_}Yq?Z(44T{yOm77DIOlz~nI_(1Dlgww`BzTO>RP(u1`YbIh~(*-wSBBoZ6qZ@9Kw^1OM<=r1)uZh1NLxIFxg4;&-4bx>j`IZ$x=w;?&-21&0z^c+ymUmf~%$2AZans1T>6?k$iMFy0x!hs1h`?}sBy1bAY|l(&5i9g5IfHJE-8Bs*=NBTblqey=#Is>LQt(#-`!`MQ6gmTeyV6_U7;%^QO0yg8#epNuYgGO+SFBr;6Cy<6Dj{t2y3>>O5`eJexwy)rlbfV5(L6YN@q|tzPOE12uQ(t?XU4mvRG~{w?nh0gn77vng@pZr@I7efyczO<xwbV9$@*3sg0wAOp(2<=!E%S6)W}=26WsZ?TD2S!V5)Z-K1*j@cYFnd6-M}3#g<Hdu(5bRja!PJl|LgEvD}<lnf94PniI_?v&XP+h1$zO4P2p$v%*C)rlk*fTr1vb9GOpsx)FN_D-6bnQi0HL4;Ee)o`y;7q&NrnJGJ@Hu|-47C?l*^*75CERgG*Itqsx;*d$Hzho`HDe7F|OfcH$=E1UCiJOi2d73x0D^JNR<Y(8Z9JMJifZcBLajuICFzoJ=TGih0TnU9B0q}8K!yy$~`9J<3<P*+bW8>e92ni25BD~Cm0hf)^9Vct(h(pqFc?0XWfgxR3G<Z|0aAB^3UD!>qdQHJTgm^Ppaq#|sQ*M6HhGj1L~iUvkyF@?B2K}b3WbX9?a*y!~74W36e37mFh+|#jutJg+Uzh-7|d<$UVG74A0KISSA5?K<CLGwy_)ZG^I^p!;mL>UXJ<AUr;qqWeRK@`DKt`?W+>=V@t`JJ2piX&+P+C7do&=p^rGrzW?8gDwI29A}|kh)o1n-c;P(`$!6&Yy9})-|VI_(7gegV3u&+A;(%zS3<0mu)oZyh&*v$$HGnzTlMLaRhQ}4`v6sDo6_sZ*^Vp0sI+6&mW1^3-p|({#7FgGxhD$!!}957+9C0?FOhw#;1e@JR`_`_Ljq8%!Wih<<qVQGyH*^WTW)JvtGg`H?HV=TM?R(#N$VKNTSV6>9>Q1H)<g35b?yr0qNpNxgojE#mzMo)7r8=rw+TT@G{-;+ust*(WJ~;i(ysX>FQyn-p4%zDJf$%MJ!=a+en{?DU=}8VyB)tXLmkL0rrZXy~hvxgQ40k!svFB=D|5Xpd=9R9SEjmD>4v7HUqOu5h*C8WQe#$H}Z@@4<Km4)J=y2bt|QKV)iX~%^M{@d9eE$&O3tdnOmz_@LbVpcfi+%0|XWNUC9SW2e4R22Y}N`QILo1+=m0od0~kO<6Jazj-l%gqaF(4Uj0fo-yye)LTu8p5G_J3z(#~B0s<w}IS#^)6<S0zWC|K*2v!H7*8D+D<0%?=4!t739h)~J!)>1@4NIq=-x5o;NgrDbZ$Z&lBzWM2IFn~v2vNuheEiL~gVws%qe!faXGr7|`I8NXm*t0dGI%qDA+3mm$d;ytgXkwlt`n1y?W4nxIbCjFsN@%~9e}2W=*;i2?Ukn-`}i8nGr1z>wAeZtZLCS?wvZihBp*7;5Ko2zLeZn=;E1ckZM+GZ%24--XvLB3`PNk&o{7_LD?AGDL{?vvX%$C;Id>z8JxYn*Fn2b3^JL!Z-kQpJlX<EL8cA1AfG|KrFSsV=2%>fm?`#`KW;8<dC-VnDWEN*92J=1?j^WBq)Jc8+%G}@C`RT_6N561wP1P6W^Q@6zwxG`XE}k!gkdqq7c!@E-<}?GnV~SB8VmeAm26o^V3uarh=x*)S4>bCoMkE4V->fk1W-PD-QWzPEBnOa(Z>1IZT=_UOD_VtBOG~Om02@+Kk(;%-SjvR^`*33wivlJR_aI-cV<$j?Hd7(x!T%jY_n@N4kk4<I*C+Fg6JGJb!4cy9v)rbJn-?5iGGEu;#aYR&4CfDeXnj2kKaIw_NIJ;nm5gChYaecd#h6c^!d$Fc`<TQmqQCP-mrWxY>mYP`PncLj8&>loG&Stk+zqcJbW7K5W8)#8LXZ{y)<0TcMx1`!cQ1Ml&gzo1x&kr3H2i5ep;fI#om4DpF{eFjlFfgpOI5OKx9wA=IR5w4vmt9Y0sV2M0$eOolGyO~Uo_YX7)4VaI|}3v^fP|A7KX|hEo5>QUO;wv0hPdnbqZ|)u^*)|z#Osj8aCG4iC6+ZD@j7Bp1IEuk#i6|oM*VcldZG~=Mru|JQ)q7!cuJq?~zWOTBJEi%Mh26=d)8C$3y`vBo)b-su>GfYVXW!x??>a&+d$|lyzE!0D+%YvH*M!gQ0sWOMv8N_yPD%I|5FPm9vclsK|{TFR`hl`oj4nQgV&kWanq2TN-0=s&loM1fo;O9El((I)^#`Hjf`bE&&wU+$s7kdcez5T2KTX%(!oa{06lx^8tW@t?Q;4b2pK}aZttgTE%A>D?bkivPXrDW7(g+#XS2XqhD`Xpm4|+btA*65w2XK9_>7OV^l*NaG|YPk1ouOM{-t%=Y>Jh&Wf|Cb|GGK92dA>-P_-ICnU=2cz=+1d=gsFb9Gs@VEsZYL;h0Ib@q`WeLVT*-hvRttIY&HDdh&E2Hs+S5ZSZQ#guo`I%{T#K>|iwmWKpv@xquA0Ign#QdB_Px3R!-Hyz9$MHBSul&V}51Kw5eYFY*fuqc&Z>*RsZzjMr}=A&2wkS4x!^atQVAf)ti=D`trVrLJ2ih1xxa$Gg4o#X*3N#JF`mTL79G*!A8AR@uPd%b^7_X9$BJ1!UFz(jE-sQnrg@dOutUCmDg++({X)6>xJn<8(o7-^tDOle2t;iFD;q86%wilq=@Fsi&l_k<N0ccKu3XJ`x?`4=(7D*Q5pPd#41Tzf|u4Xe5E+ZIZf!VYx66Lu_wpw+M|?!7EFH?D>+keY)Gr4VM}gPY{wu+h@`!P`^Jgl4%Ud36cRPu2X%6^S=xm$|v?cHfRQItdcaro0J&|LB#($E=K^PBw}>l+gNzyWcjQQA`VEc_IbiBAoL|4TIUTr|6iFrr>``xJm=xp%))WDGwN1k2y15fb!xp_4bN4hacZgBue-yo<2ry4RUw-3G@<kbbG=9VJ-_Q6q?ItrQn;f2edj>5`@GEk1)Rlq`9L;7%ah8?E)ObI7GVlKMCtP&fp7<mD|@+)jINw0D3|D!6+cG^_TPXcBq&6JLcE2Y~ZlS24%F&bWn4Lxwb6eFc%ln@D91BM+6`!kC?k(%}G8Cd~8VFUFJAe)QXfyern-Kj8AiL%t#@7r99Ta{0s7sg)520K0%RkOk?d9r1eiC<F&%m&yk#8RPY?|x{5r0*vjjq<T(bDP(J+u>(-Wsw1JKeS($(m2lnIvaypJ<2C47SZVD~riLT))<OKR2p_JooH|A13ok%!1q*=BFF+7?HB0_Y>z)Xf;RPc-2z`E-bNd^kz76&}JvZ<@+i!g70TfEb2HNqwDlrb&vf&N!dAjRUojB-*`Z(o4wNK8c+_CG{>8$yPDud%Dmg$+Qc5C)R&F0}*xJZAs8Zs?1)`j}Bzl4fv|^LO+x+Y7K8HFIx@F?aB7ZENaLF%V(S6HP!5byzbac_0E{*daIFeYiJJwq|SVp2mS-?(d&Y_Zs@<IaE!?B((ME>+vKx3gQfaBlb1D3yI?N!AzavpB|Xq@RBQOaZH;b11&AXv}hOC9#+Z_qO!x({G?*L@#Xa$3T`|cBGZuKy(2KjYbP796O8QGIa*|cp)2qbZ&ZSh(WR_l!Z}~x$#}n&OslkVA!g!(0ra9ZWDoqoB+p*Km0dcn>Rb@de=E?p)b2;n(DMQE>A^Cn0Na9N2B6p2i%nI~Z8$k9;9Qnys)tIA&5AltK)_iA@K4A~l+DRojT{QBEzQKFkwg*;tcBZu+4a>JyDXwroH5QIfr?#K_(;Att1^&EYF*K=sDClQ%Ll%fX(2W{?#xfPE*T)5B;pkw$F%af(4&!and>TS5bQmXizOJU1F=0(=_j39`0vdxMoW1@`_-CO_{V?y87L}wg|14aM|}b5&t%!T)V&fh0|Owxr!5u-Jt%oRUpD0!AVFhA)SCO1cmCr&Dsh6KA8#Oe0(Ft%X29mkdQ=02c6hWzt+1|}Sb<4B+y}Vi|6f92Nx2CE_*(!?_v7fZIVKI4mj~9Ey2L6c3QzLi@m#vRvDsFPGGx6-3QxeC4{-c=bckc!#jw`_Oq;p?5L08jdCKTYT{V$;%gust2$9MZ)7Ep7Wk82Oz%x-R-mt9v5gC8m&{bgP=`e3k6=ZCWC);Z(LS$_ij-D(4W5*1Dtj2h=Qc760EZ3?{lr%9ci8(D1cdYY742LqNs5Jm=cIPwRxlpR8Jd8^A(_ADITYXVZ%)TNyHTcO#K-~?5WRwQ}MdQV6+*w%Am<3Cnrv*RJl$|lTQ44NRiDJ{H*l|cYjyY91Jwgfyp9Dsm-y}=g(FTe={^HDU#CJ0kRl=(uu<O3qKBu2dvv{Zw%qRGgbWu9G)b~Xjd18!h>(o)CtFrFA!V4Mn{gR@1zZ{*<l}9J?T%(peAg|ZDJ3om1_z#6*J!KtUQW0P9Gw&fA_k2fo8^bWmbAKRl+3!}hsd>lF?e;BAhrt|&txMv#cuW|O>LM5YSvBI3H1*7re~4^=09zNA<k;$16*e%QNzQh+hf6avB#Bm^X~X=~YA}te)Y%EJx<~J(QNV_TaIMbjY5~Pb<=s&;*bzzlD*tbMByAk9vko&vos!dy<%9orDNPcwB*AT5_Ja|90c*_L@?0SzV}5SHVR;P0MPwBZm(+hNrp%a(>15SFmAy?Bzy8Sx+sV}3v?)aFIt+_?F5wVw+(aMqubuZlBxteji|^>)h~cR3aQ_$&+mmqYA*IWTrFE0D?f$_%BrX_9{s$d#`z#hfp@EIRMcDZcns|y^n;sA7C8vYhbe%4jBDsl5r6+ES&U${Sf{%iv?mU7YFxTI!WVEhQ^eYg$r0e;b-5J(I6ey;nmMau^@J~9!O$&VKST4(Mz<nNx?@`(58&#IR7qL8{{~>=h1ua74YRl0Y57_?riZ)S+l~@X7wmyZgz&9R{oM&Uu9Jwy@Qwzl<`ACSS!l~jZVIZ4=#)+39FeLyEmx=I!AZq_S4ma-+#hF=%5k)buq&vdV^veUG<&JXCpV47wUQi%2;&WcZ=H9N5#Z!6I&Yq9Cj~wu6<!uSf?T43}{N7Rr2gOAF3q<*cDnvp1TW)fpTZCT&M_vsYP4nVk-7|s!qKg-g+qnp)Z3P|EJn|6{%QtkzvK=f+=~0Q|_LVoHS(vxZA2jQ;-7kEXMFs4w+8mqCx4jI$GAjSUOYSZ=^3UA?cO@rHGbIFIgX)3X@uXE*;BE5yq3YjKHq<xxgSmAP`{Oo{!%1dktl2CQzXYcmAMv#C+UGSit=M(}g6U|75miI@se6+Rirgi29iE+~&}gbQKDbYa%-9I{eH!dX=>V^I*^E<5PO~T}kKqFvR!8Vqz9_WY)6`h7N@(Uu%=zmX7TwS~{g6BNGscBTS28|&qBv43&@dEglHwB-&a-JAzT-r4?D4q2)_Q6E3?XEbG2iOMSn&smrs|#dgZHS|Ey*Kq&5%kZNWBF%B!A2<<!~i!j``FJam>|D;=I~yPO!6!1acecW0kaVJlZ}IG!@Sv-4l0W5D%Ww>qQd_)V7%O8eA`NgdfEOMAjh7Ot19(gEBcCzv!+S+<1BR4vq<1oK2H4_N<YerMjZ~@qYm=KGFIFmTr7{48?_ciP`<Gg#bQvA0tsTypVi^u^t(JX<!3*K*AQcEf|8K@oI8EEv!&{ECfLTowBYGf;3=}Hz-4_<mtJ&H26bt6hWZgnq-HHdz{?RV*=*|E)Qn^P~~s}B{z*5LK?go<w4tAqGfiMGsO!=5$|q(f+=V$aYEkK01Q(nx|7PQ7&K28jTk;p9t656bC;o|fWFHTQ;>ENyV90p(epu7*iGZN;hfc!&CX8BtR?4nk~J<xcA`cR8dCP4%&}?(7w7p)Y~x*Xm6*(1)P{d7`vGqk2fUNZ43=~=Khav$LU{P_Xp$;a{((r)&3YG<-dU|C9rXA9hkBwhee<rlWRPu$;7+mi+V#K4I5aDiC7mxQL{tDtHDAU=n@?0K3N|VYs@8&S9<f=kt`r?8unfK${&5qYfbQVaXx=5a3|)GWqynMi+U2afy;hu`rqhkA-yjpTeBz5_cqmD6rW}u?Q<b9Y{d-?#(ao8%d{8d$Rv3)jYud_W{AGZ3sw6VTa1NB)k$OauSB^<Ulh<mt{@^N?<MW#3Od(dj@NVrcxt#<7H14I0<Hc3+p5)Xjt!8>BVUfnDA%Y9XGVB~PK=?}RTNDGzWeQ4pVRmk5t~T2k*SIeltE3jB%Ti>i(x<?P88QHiBIc5bHke~m8hd!y#m(w`-I`@@BA`4|34Bad%n3RuB#89ZU(Rh$pduD7s~#*)#yKPuk9yy3s_T|akWn+CqNDt66H9p|u&w3XeSivNS6en8ihv-+TnLo@0=ldD<9cWcK{;<wJGQl6yI3K{{m_j%Hf}T8d?`A|2l@;2;r=&>kuENc#}3SY%9=F<A<U@W9P@*=Nm4*TB{hPFrUjKiXSj=0E}jE2xE!APv2LvBEBF6a)_Bm3S<@U#8SV+qn)*;Mn2h1@auDStGu*fVo~D*+ln8t@9D*A&;FG%LDcMB1s*c@4dT}={NE8Mc^uG|zvz31Sa@2zWTNAYN)uR)-ylM=s^Lzo4hhL7ERL9((ao5~sdd(lmobC@$b)5OKGTOq68zKv(lv%-uU!Y^)iB^`$R@~KZx<EogEf3?{pMeLL!$%@6c$6Gj+p+6}Kl%KYH21$nBjy1~-$jbxs|JrKD0VLr%{RbYt)i&0FqCnGA4G*yEkEj^J@1?ZGqlrAd>c{MaqnTk>H6%{ZGoc5k7PoN@$Cp4&cR=k*g#iGd1QKRSH6NtJD3tE%uZdEe(I^IBO&#{A0g_aViKc2bEk1-I1)1zaVRoUJAHg9q~cTZHuzg@?kjO<1))R;N8=r@3h*PUwiM_j#MJ1ajN?$}u|{RUo6ta+pudQ#Nrn&jpGLKqL&xdLffvXoBFM@3=QlQG$*X~U4C8xo!8JCi2|ydIxRFbdS>d&R&K*kEF0O(u=|7J>LCey~eeWX&7OQ|gr`o6Q*&3g6lNLM{lq12~jr6>;Oi<Cu*?av#%)x6MFdV~g=CR8mq{sEOw0p~su}$9GQc|I~S<0CO+u3DtK4zE+@B=(KoaSkJGf&W05?4cH6nm2G7PlcT=Lu7L2TW;)l(xZd_Vv9w$hE$g4gpf*K9jxo^yB6aDTmo;AW#l(>QQa98eP;F^tyMwp=T9bUK;k;u?-szRbZCrJ?^i}G1_}N<}Dw?zNeif`<E(7CfcGE?mqJky_Cu0o9=Aob?v!k4@*v6H}$_rb)1Hzj<C$Lk|dg40!BFjfSEqP1!zRZq>@D*&n^Wyw;}s&s%fvZ;h=w@^C%JQ2xp7FArNB9D8x>l2X*}>Fa|2m_F(U2^P^xOWgIMi1JxU*#~|WE=&S3X!%rG*!-iv^7B}_jmKoY|+W09bvjPOjjf10zpX#&E9o;P<UqK%to;47XptgKMoE3*gw}*QnlckVdhB2H?g)vz1wVd33w)MW?qOxr~w(Js_T}VlgN^}SfGkK9!%l>OJjFwry7ga$U-{w^hH(OtRxq^>#1}$rQ7%>?f`k3AzTVGZdoHZAK#}2ii_>9R$16fT1^~@I-{0(`eG?L&M?Q$28BmA!tMpSKk#^Se>;lw_!lh_GxnR9(I;K>49K9FMDSVrKYg?w4LF8_POH-=m)ZpCUjy-)Ph3Sq}Oj#=db{wXjxJmzm7??FC**K!G=Mo=Keucx<CeAloaJRNLkmly8owwB6B)S~v(y~hp(Hs;rjEQgwQ!b)^Z15Fop^7uSa@bxY`<aS1}8183!vbFe_R}wINqowkpaq0IFrt#zJENFfEl}{nRJKmjKW|!8|b(h^=)%RfQbgMkX<pXp-kfJv8;-bSMnuTfq<?nYSldBfkE(Al|r>LomdN{MaRgaOK!(7Ic27VXE0K4@ubDN0fE99x0Htq{#JNiXS7r{9m)s0K_TtCrMQ!Fb65anBsw-WzJha_ajtSaqXE}rRCDsBUQAahGrR)pE6G>YH@GL6THVflj|?8cg2T!fPDNrC;kCF8_2gp$yr!rTfppMyz7t4$TMLAlqXH&Q)b-q+YxiS$mx@oblQS>MtM<M(E66&lU_;7r$8r?XxvRN&#hXW3lOeWr+}tgtVwXm2_Ho1pBBtk6E##~8wUk1d}shQXu^?qLS!w8EwU-RTgHA_blx`XqOOvzpIE$m7Fd1RL~W1SD8W;1;>2{7dB@>bVYSiM>a~3T>WT-$iYnVCa-CJkL>BJZXM(^ssCG5hThqZy^8K;jt@v&5yW&z~(VfREG+-keL8!t~C#EL=}L5;Ln~thyC0aH^0y5N0+97G2Hk@Y#Y7c;7D+V>UJDl7s-_?CN8$nRbCOG+iqSmRIkHVdPanQCDFxs1lJP72&pEi=+Ch3_hdeWiRB;RR`4G3(mg@|9=4!KL*bRVT%Y2qrOgf7A{)Bu+XrX@TPc(Yc`~k}F+{94tFBjw=9&PO6;t>6txU8|g%K&0F-`gLSfWcd+gjd|_t{B{x3|LotpFf34vp!BbH=rzK@jC!#m&s7T2*P@Vv-8a#VQ?npXJfTqSz7i&v<P=LesE<fMGqhEcd!b;oNqs@5y|WH8@}A(uURPL0uo{k5R25W8AuxO&@atZT4)@hAp=lX|L$+9H+MXcb1>#GvYkP6Pv4L6yeV4YNtLp@fp5XQHI)wE6*+_nu+XJ&ouGI3=er933b;OBcJ+~rfRd${BKfm7IdSm${;CQ2~6y_Md#63_s<d;K<k1-6AF<V)On|0l-|k`Th1A^oc5Cq&>wE7sa8r_#J1X%@n0aE586?Vkp31*OV(<K8pRSduG9fAk}&$I)I`OclrOh`E(&`!5bQMDU+}0t3=v+yN}&}SYO-EfiT;-niXy3~teks4LY9z}LRI=(FhUE#KFHAd*aue@2ea~AD^8#$0NaCv9DT3K+SPyG(l_i>DYm=_IdZdyb)%MKQ<l-e@lWO$%!B{H7$LIwdPYC{`r=EkhdMP}Wip6RGo{hAt|!MVPyy(IdD!WLm#!fFEuE`+4lz23D6SEmoN+>?>rd*Z7X@V}UkS|be!2;)3|quA3I_k*3-S5=xT4cPodg~&AKFdQF|N2-FkohM&B>Q41!O#e$m=xdmhg+~^_<yq;u>wkBCaupdkU_50$0eOT)?%th+r&OR^QClS-73V6$Kwgj8lCH$8NS-K%VGFDI@k^?pL_X1eD~<hEuENo~f%8-?8h0lN?SGT#7Nn1}6yyMVk=ZdKsKXzn`cjDgEsCB3!WjM*ubp>vI|xCC#t)j2H!@te*hegS{n4>m#Ge(}679=S~ffUQEL%4Vun&5ESbGRjhKL%ApAV@wNETJ5xz-zpQF_S`P&!(KnQVfD$yQal{uZLo18^T$cG?Bi%c@Z^5TAHKv?`jSR|B%<G3WHSQ`zQU@r0<tfS*%RWzJfUkWX#RYIEAcL$2xRCyaVJTIRFQ(_a%}Hi^+s{|-9TgV_fHJ_4fd8CZPDFCl9X0zgQbpQr8ELHVt+QY39R2xKQnE}n5rRCv^JpN%=-P<3dUIH$|Bj1b_Y)!qX<^l_^1WzmhwiBqLdGQ6!z5%LM3!Tc8Qa~(+IAAP$)P=-qG?Q;ct7HftacyT!C;v+{dDD!g=xwUHP!h&qd4?zZ-P>MhQS_WVA^3v#cg^eLg5HH?V><~v?=SuS%=QE%9|>&;L7o)AGIP3n+^_#X#}9U867eJ%30@uFDQXGqHxVtn>h4RauhH&9{ahZKyVVQf9rLcU@C_VSBz{JPF$i@=RXOUUJm&g6^UougpA_&P7*pf#7t6eTS}b@efTorlt=j2cypvmc05GTOR<I_^fTUoJ*cAdLt)(AIYF%LPsG>u2fm~dXLE80$()0j0H*S~y$t(?N`|i}I^D?qlyh{<GB?UmijzweXG}O+m8|&fm%$(~Q%L#Ix!7rhETCl4YB;F0{QySO;!3!)kq9i--OrodV!-UK+VDC&X?uhe^(e028nz_6%JQE~St%t*?<i)=48*PTw(DGh)5<mNb53fX9;qsjUw2QXyzNY$6gVjEtfI{<PRi-Xh9dW<VyIt`!)-j>N^(aj-&H^30lEe1IqUv{lKueyxCGBVlF)};qqqUTkvXmw2u|#Ii)zzSqIX+QBlp3cM)rQ+zyPdsmu;DyacLKT^VDiZk?T|%v7cM-TZM&wrP#Jh3A{KZT7U46ks!-Vg|I(Z3fVE#R!>qCU9z<(ur;giMX775CrB!oIzf+svt@OJNsCGib7LhRUI&jHN`vf^iMhG=(Fv(rc;oG_IFq6NwDQEcKo<cagmH)9S4aG`?F|<cKp3J?*LhVs#dN-;gK}>9149Y8cGO`w!U#A7T-|a?G6Z%lR=33FT<HLZv!!svMmP2Pj!KRs3p_67B;bPA9(zsMqUx~SI>yt+Zgol(jgab;>kIAo=n=YC33}rfOFk+%F<K_RQl68JUNo1Zqu#DMM5r7VQIXue7JkwFWr02?J!^~8&>?|JoFH0&Maam^T^%sjQ~v$1R`YYX3^OF|E|{8+tF2-74JoABcI@ptr&4={1ki?D@A-(5`yZ2v)GwdP;YIA0+~MbKQA16LQs1#VhSuA(u`V)2{@;)@%(86w*<{8M-O9-azhg{y4VvB3`)GgU@YAz<-iP-PD;o*^PvbFOKN4?q5w)ZPCs3O<4wFX|+oftJ4(W_cDG(wjlq6&dwqHCc2g1#48wr}i8I6f%eJ5|2Esy6Pxd(5>VyOT8y_cZglFE+rCq{Oy=lGASUfb{)7llE?8K>`F&q9^#Rcu(bFs5+)+eI#hjo+&D3=_KI{1<3zWbl8+k##@4hDeW$44d|srCbIVh!K`^yBeTZc$giPC%(o?22+kLD3rk801*4v(rsN{d69=J+X9=!j6H45(sblq2!8aVuzIlsEmb~IpYlvGmDx@3Q-Z${0~7^F0|SKGhGK7trr~$-h59Qs36S}~V&K@2MtIdDlICB*T7bMlz^|=64cg-Ya}m^zl`dRgicxzfA;7mZw6QhMn*dnn9zzy@zZJR-EiaF(c(WL6N8+pj{aFBkT8_1t52&^vU6-t#EIJRoWK6<XAr4#sibkhIFIk95hHJgFbhZ)x?DQ3xlQdBn$ds3(<HMs$5~|wj?=lX4B!lK0;**odoJx!S!jFCH)GT{Z#uPfv97<N06SSlOVlkzxjij*taI_W-sEa?97)f{sl=aQRjPxwXZMw4z2#BTlZmMvbFT$K(oUo|H#qe_Nfq_j`+u;A*O`upCN-pBEG4e!fg{`8M4LKx(CtIsn2NWcsP?TUVE1i@@NNH@8hz@h{rt_Z2oFSxUi=0S+;)q7wBfQsv-1YRi)BrvZ*hJ1;AJ)2>Pbh(B$Yc#D#RAMk^o?w(Z@4I;(;Ev;;$|{E$30e00DdN%hiSb$(IF=w@<{4{hPSZPs+afx&R<q6rTy+$N;)7*38mZ~I;xhbM*q}B*c+<Ly)-wLy7>urXecKBejVU!8p}r=1c5c7WPQL}???xI>02e(32GD1wL<GRXlsum^GCtXR*nNIBQoNlLuVln;mSK1Mm;qFMsz{~QE#^oDVTcwN21HF+qpntRZzY(^f1~A9QyU<EpH$XJWWv(!Vz3;s>p8AtQAIKYj39s+#ys{s-2t|*KXTF#r{(z%V~oS#iNUS|NlBiN7fMfc#XoSQ;DV2AF&>}!~3;wg|St)9cunDpn|wkgkr9r^kS;3w=+Z)<^}~BCV?kSCjHfHWWBy~lW8E#9RomL7Xwo8APp#2socXOqPlkI-}80|ge#-#gn(Q-suUerqp$s^=msjqdZ4QAxSLvs9BGPBG2`{7(zyn7Q%yqQ5ULNM_EQU6G=#fp_(xQnM4AYO1Ne-Imr=vs!Dd>n%(REP{)K}0?z;9=p#<Sb$~lE>NEeuN2oM1stpQ!W@})@>hNeyXZ4jpLffT>#2r}^c<Q@M!EVA=~rGag5NU{hz?E_4{F9umL`Yc3U_oN?^1^+;N3_k5uO9_@O3x-AnMWfy4VdZH?5E2#LEkK(phD^BeOrSdWl~z?vw1(UiVmxE9kotABKHr=}Ih{d1Vim+<oERzC;G8(y)ya85EK#C`^P|Wdk+CwzF>z%$`+DivpKEa(ymo;!+8E)VoTXXu5)<VtN4e|^I^ZS-I@iH9VmlYGzuAC6+WygMC%)khw8~hh+AXS~Q8fKCTm>LNmutZS_iT_rQIt}|r`U)|8AL5p4(W>eqX7^N#AUdW-nqBdBzW!p@GUsrKwO+QHxC@A&B!W9TvZ~WnKEfi(Vmbmz)IjVxp)(f<8S5J+%m}FNafPD>QpqI>9kA86H&a0FoYA=8xWP`EY=3VS_IWJm2OiD1(WB>?<s#D=iDs1DqEDRfg!`ow?6c}bSaI=eSf+@eFNs^2te5pN=Q56Qaaqc>0Sq7Rg$^g<-$m+Ra0Vxi5SZJ^`}mL#s<YsQ9-!Y1YfA|K8t`}SV1PYL<{c7of*|(mBFdOTFCd6*PERbTPGV01|59vN>;+Ii5UZ~PU4Z=m5m%T%QP3caltO8z@?`n#C=CSweTfZ?JWG3@Z_lAP9gV?vHwP~<{l5YuIu}K1#N5c$FKI@g|0hG;HXq2Xx%;&^|5S~{hVnh75B#-av^60NPcxvmnhH=wkMFslr!TEz6AaETnvB^Rx$_tYGIki0AWf$891<Y!rhSZA-pCwHfCl3K2^iMbVKX_z#HO-ocTvM5@N7pS$A`wJI%|6NQeE`ZoHOJ1|dg;#NzWONHCAA)s8}0j32?>m~I5wtqv+=U0)Om)j7mK6A=xm20<&{j7_YQWz~D|sgeTB7G~^xpwL-q=wvj?m&&J<2bl+WS>~Z)%6($x9<rx{LcS6k$(Usr)FUXKIuPX`5&J#LK?G!~K=ajCz;}n>A1*gup%@fXN#t)PgcwRb2<?m;4Fp&QM|AcJ)6Z)p&dN5FOM1;{<CxQ-hUaxDWZD03J?J?T?`wSDWqKkoKqp88OAxz-jc4;dc{Vq;0tkE$rOVDOl2Vj)F=%K^*Kt~Pqzj^SMN-<4>V$ukD^w7G=<3O@YN!L#`)Y>X&Q=C8Q<fc^K+4F8z6PShhq)lqO2_$)C;XaMMFB$j01V#AtvGWrhSOm9!taaqp7pwuX<*v30fByI4})Q+nZ6k*u6xbPxi1FQJiBfC2v34@bSho-EvzTohIHG4EnEPinqrv1(PQXqr-22Ok*H6S*|ADIy;brpCb8D2+NfJ-mW$w}Lk&=>5nCuWB+T3Rq07<+b9Mi`-G~Pljy9mZ+$u1ZeUI2)rq6^{Ux5^O)IX-_2R~Lq?E`Ao^$W;UrdZ$L^km)ZS+MTg<Ix0$b5)2Gpf2LF*5(*QTLW-BlgJ})C0U=G=9p|T=Phn7jt%jM_IZJ$?NrjpPvg!ZJ{Wu)iI{a<Cn$t{F(PLKY{ogysn`%jYLPACWJ+!y9~R-O&OP}rt#OIpi8-Qttif2s$^&~{@r^D1e|FReiMTwYIMAThM786oK9HOPb8|EuFa27&uRl&4V;`p;jF|Orxb*-#Bd~D*Un6L|8Ya6W2cCc0%V!*p71(_c(v<lsG5{nT!10~~Wa)XF4GawHxvBJ`3l%d<XQ5t>^Bt(|=(|LH3JZ@S{B@lmQS8dS=AvFjU0+j0MUc2Q#eRZs6I;^NHe2u#V9eaU^?=Da#sNVIge8<JBJ|n87%3n+<m4<#xJRCm>{5opkuHUkH5842%Nb~dI^g|hT8vXieh0!YVK$Yh;(t1s!z~Y6NZ69Oh}!0!z^B_N0$6tuTlNUW7AY|~ZJiEp8aS-_;)Z*bKV!Ec-qa}?(=blnDt!;TFE>gZMiVCL?!k1xC~B*3Am7*w%i+8$SQMTAV6}yYNMsH+6$a&r?-|eZBJP?Mhx|;~7ZoPloCsB2(9tsie(KK(W_;Ij3V9C<jbp9ZL!cH!fVJG9o4rcwcQx4MbeX1s>^st#>735rah7jJgF`0;eF8aW28jb~5`6A80B3UA(%LP~P<v^AuL<yukMNPOe`A{HSPsSAyjPy@qQ8YT1Bl#*ahwuXFG7~iN2&d-nraEBza-A7sy{k%vkB^W!NkNrHu!Mf0nKej6nR)f?CRpA|A2GQOy_%%P9ids8d5ebpIuIl0c6g*CnNbm`bMtTIp_L@zx65-woGD8>6;}CmpGBlTuJ3(M%4QKPvN%W#j8cd0=dkrX4y3xNs{3$P(&ZeoOR|QEh88JAv_DhSw&)egyF>*NNqp=v03_YrI7s(D$E%(op|R?%zU01vavAga<;!RZ|^y?rz_K`FXvclUyj2A6tgnR5$P3{u*M2m^E(hLxx5fJ&h)rLK6x+1<c=`l+@`nG$7TNkoB!4CSs?lSw;23ZDU#q~?7jJ{9jWJz8a;(4aoGkN><V)?E#k(91YYGBQ5$X=$_jvxoy8z-1_3<sdQ&fBX__~6e9o(Xn7}1xG76Q%*c0x+2DCM*9uvrBm7x5zK&w;lwWzXuYD-D+ilAz<5CON6H12|;OlpES#M;I){QqVxgvkbHcp9Wk>hmBa!kti1tkMq-4|+|iTu|9Dm&Z%=808&d{z~3+DHRvoUEV-BpQ!nUUr`0=w{xZoyQPhU%Y6%Pjl*we#pXT@O9*eB&lHsqK8;2a;%xXT_tx<GnH)>ak%9m!vslzBK%VkNf+6KtLCm(Mq>Rp55_T9{G$h4Rqz}5Gq<Cy$@Yg%?E1!(*weIG1=|w1Q)KDSpKuS^kA+vO^DuQfy4Pk;}$=XyDSXSHCTM_%z93<#Zozs1v&TrJWk0g6==u#J2T}gMr5U2SG#>q3B#={m0<Z|hBf+b$Hnl<(x?XZ2<(l%%UN~EhGa__fPD(ym-f%A30O^7cEe9aae0yD<cIH+NOMD$)6{N>upkp*U|&j9A$YZ$~xu_EO3ylHqzs8{X=p<3S}nXBvM)^A-Su&?{*{ACVcs1ndf(uj6M{~J`bFFuZSWh5-aomRDSF!|e4v1nOqIYT*I!JZ973>i!umlVEPT`ejohTYu8*HdB%nIa|zqdv$I|2rL!WtHCTud~ThQ4QTbwnNyn+=}c)n8TM!RON0Dp%r1jm8m^wBiX}C(>D(ANKxS<994{Qs+#Q?jv9-Gqg2b|w3B3Q0KM>8V(a~963n24UDIoHkt%`4E~Gul^c0+wJiRV|2^$cjZ45>MT#3~hzAbog0cSbl1T@Ay(#<)&ELP!b&XC&|h!(FQ8j_p^zEQ!o8n~;2BvNu48=w`VTj|Gp&@w-sOQQfKuQbNhd&R{y8T6e4@4qy!X;DagYgdCM&xQ47=srmzUJo2_>yW+hHbd%a$x+hEahwLAhl*%G2^8}gz%eB?g31yrcMFhirloT0FZ~Fq1FBGYBdt|J^QNi(9=gpin0z|h&76%4h+bG;78M?%!a#yMs3M61h@K_syqW}>N_A%Kt!$%cHOOhdO{(7NK0!l6<g|NM%Fj)jt@!6iH96aI^H3D(BB$B*-cEwv`6X$0y7=g^6K#=L1jTa|YM`=2l3p3jVVSFXoA^S&<ZWmO6E@Ocl>=!uv1Bs~)cC#=H(=ntuvz%;B2B243v{S9JrR@#iv)#-ECNwb-D`QVXlg6BX8|3(L^lk67O9XC;pAy%S}ezjG1~<Hg3L7D0cy*91@h}vVF)WE_)2m*EvK?F$0#S~{6BA0>`F9oyu2?ci~PBadM5~_i*Eo|Q9d(D7liavQn{W!aWSAB0t*cLc@}D#26swo7Z3o3fnE=A&J(2mJY%*HE4|-6G6F&E|Ibw+EAAFhuVHg7^>d-d1fAtfs9%Z^lCJOxWm9YQ80B$o0^eN#Qo8R-*a7tZW$0hqHyje#V3zi5Ai9iKGA<ksqfbHOM}ZzCFLNYFF|%b8fDvXbF;|ZGWY!}Pup0c7%2G^0`2CPfBj`SBf|u&}eyNTEvBBD$#0RxwYz$SYYxTUU1!U+yfrf+$qrsk*`sPW|s+PYbaNk^AFHd*W!5L#SsAAsHMrC~sJlEWmrsa5IsMtMZHhnefPM)=UG?OzB5FLMp+;4c22MwDr#uLh&#weuOf=W{TvDIqr7j?+r{~G`JTvv}`bwjzcR!6gyOQFUUnS6SZHedoro{Jbpi4*2w@1_A|M5h!YevpWrUubMp=oWQ8M?t^4S1FyYSnX8;sY5cEV>ZAlG>vzLv(=9>F<O*;x`=_PVjwMld>4OqU*TOpd18LBruEDU?zMqGG<1Akg9vN_7qq5Cw=E6zt;h=zk|OWViXL|uMtJHcFhG~?ysVb;#uO;n0YkT*t`Q`R>}gHYcHK*$P(pZ5H#VBK+6WP`CSunk;FcPDEG_BbBI(}(*s<Y@#?FT54rLR3oo%jz{63cfePuN&<UVbl4udr!p@t3`R-KjBRCrUdC?Q3f?#_PJ#W7Hujjpndo*7*7!psN&!o&x@g9v%7zW8!MzeMZ+Y0o7TFWsExapb`aY42Aan#?z-*RlIRfN8H|GA@+B5(sQ20%G!c!?0{CdJoa6Y-hqySa2qLVJ=VIOr71*X&EZU%C}4**J9xsg)3yQ?gi&aVbHc>gi8(ch8eahh;vqUOTv1e@s%h;l;Kg$swv1xLL9?ZUow*Q%U{t1OXO=*<=!xQ@IwNB=UB@MYMR4ZJrd8k)j)?+xAXHHl7h6HC>vk1lx#hNZh@!)j<!RAWSqkXBZN(Q?ZV#Nbg3=H+u()>!}VaxO$JRyA?QIgF?Y(Xn@^IFh40G!ddX0>5{i8}HxdGRz%4Vt)l8z&BJJk4JWbseh@>#61zFlc2dUs>@qyV{r>5qJ5Gl!J|A4*V8L(Dq{#Mj1#aceRBM(U8x#V)8Ci+rv38LxWL1MB*RFQ8!VGeJT<j{541h+9)MDWOd06)j5l*$(f94G=V`0{3oqR_g=>vo?us@(*BHT5TEkr8r*hvl0uWPIA=iuRIKVZb^5>E}o1dB-2T9FTyO4+g{218Hx~zvWKzrXbFNVgrP4$Hl45-;i=D-Q~8fRUi!1Q6t`nA?CaPP}Q9wFwdlMN)7Q+X1z=(F3(kyln}ME!;vP!6%@VMIHJ~?zF4c@qg!k6C!<DZSjalIZ3b@~AJ-IlLLhy9C0k0t8HlbBDA#GVQOk!D6J|r#dNGh`BcDw3N-AiM2+>}!ALUaACJ$N0GOt*pDoqk@A*|kI7ah;s*g#&<)OzyD4HKBJ$;SIQ@Uq;}$s`*+xcLw36sdmxqRW9b_KLCr*2v{t{j1oJ+~0&s$!+#sti5v~mjQx$_?-rwQFR^T8)h^oP=BM5@Xn<}<4Yry)=rHtUts^h6iq$ezKsjulFu-QjNv*=a0q#9RVRR(#Pjj&BW6<vf{-qaD?<vs#|WS-oI$cR(=X<6_stT>eWY%`uD^7Vz6z~J#E%Z2^yLwC9ek5}QO(K6lL_)9!oq@-B8d{kV91(8Jp6mM9BfugxL2%Joe_n58}E=_Rm<|bA0>hHtNlMll{jW{!va9AmHvXsTc*EEvJ7Gbzh3k9JRf!+-tqVJU@T-9$2rsMmPW_W|LVfU?xv_pJXoRg?nuk#3CH~`jv$L6_1nKXsy9r<0z&M77?>GER{_qw0dN`z+I=55pKE)Y1EA5^j4p4JxKGArW~w|upnQXD^JvV95Hg8=hxeL1LBlnZ?(~M3CD8xA-V->QRm?uZ37zp1oZKBom3_L!aOHy+CI!0W1Bcw-D9R~zGM`mGZLO}I@wAcSi*Kx<cIU^rVLyWE7cj9W&7L(v1#!XP=6~X8o^ZECoisGL1Sgb1joMHaMQvu<vAlfQaN$r{yqv!qly#!uUT2vpbdhMVVS<^laVl>I1JdeaxlbNt><M!^<F$WJezrTMk*(zPMB_uX=b}ekU_^Pi^y7__G?=(1%D@og$zLTUpf3cr@4{$5&3-aUvxnWytbVH?G^XN)kXe!#;gcLt+JnY>C(xxsY_I5OgdwFaJS0j2rxH9cdy^R{QtAg<_J1w<^mV*oHZFXeYz!#JC1}vdNgx*lM25srUGBFlyeEdp->#ltEmlXiQyZ^w`pjK}ZVwdDya=3`5^s)?!Q2*vo#9n@fH!S*JVN1+Oh_SEIcSl*$-d>c<zm`4_Z!Q;K#Ju~y(wMaGPESAQtji(_oIbO@2F>8Gch35pXV|8J6zI*AzG+aymxfHwQ~*1!bVr$Gz*I(&stu6ksW%4sW7Wm;<WcAuAXcCkzVFd;Z1YwRqtL}!I6rh+f6gNaRs-+HYP#~ExEy<lIoz!+>co+L<Hmj1_=Hx{7~2Gb=zt_78=owJ$$Za=i_DsK&$FaDOJ`%-o)XtQH94ShR$<!HoEHsMT?+PW>AbRoeRBOytV~raG;1X;sd8sg{Jh00qS1BdHpTHzuv<4x|4+#_dRFInMf|_=w!y#mXvw?OWDhE)l<kIVf_*-ySU(GUh5-VPeL5$+$4|-(DH5^h3+bh=<HlbhCHiTw?2=$Svke0^e*N!0O7hlMoXIHWssI%kupPt!nJ9s<D~so;K4eJ1d}&zV)cThfsq|9Kdyg)yT5%g>);7b8P5TY;ped~3!&@4GThkLnajs;=d~4M{q1he+YOg6_z*~zo@1G}I}VihYjwpsX|4A55>;s2w7uQ<X`GC`{a{aa+B!MBp*?D~2qSE;h|+Kpj0NVfzzXXl^x=D&!2<!@zegA$0xFTgywkMMWGwG?e4nq1f}c8$ay58B&_^l^erT&2k6)jUBgf`!GdBTrcJ-q`7U)77SqW0w4>CNABMjc6qZ-Nq;!>cx@;bdQO{^}Y<(apCXX$rZ5{ATdHRQ5Hi#1`O#6Qj|D&CZ7=`=k_ep(gwUDCqTG1%@qve}8GXf;vzQ}G93`P;1Gyn+Yjq?tJB4Mg0FJ-hlk-17f*xNe(p`K{n!D&XigK6fT+7BGFGUFzTmurb3fAkod1AbzpJ((l0NXQ0B*Zm9hWVo=<Tban+y>dLbxK!<HoG|X_)FDodOA$?aY0V9DSp-kf0`^d-JGwMET04>%VqRmMm-T6Fuuk$SkSg^9oU+m8?*W?s8_V@T7m=wdKm4YN}2jT(^&<(2cxV|gpvxV&l$15wXk-3YUi<If@>`=390}aC!WouI1p{~*8n`Qq;Od|cZQs5H*m3aor+<@70pk?fsz|;jOt7l|Kd77CL`hteQHGx%v@Y*A_5uzO+(o_5Mst@c_kuFVSdDgA?y0i1p&c;Xw2Z$Ht0R^NCf=ldOEzTCOxvy38{8z(;2l|^vT)fspo46-{5(Xv(LxO#W#AWjxCYlQ5wF18P@E1?Dau32XCi3LzZp*cQdHeo{oDph7MUdQ_pn;S=O?MK)`Q`A)b$#NkR|*u~jwXma(?6uC<b^cfeD&Md2(d=QZOs*xKV$B;`Z83l0h}7et4SaWxMQ$)eRaJomT+5CZK1LCaSTRll|Xmsl;vI0!0|{IXcR^MWL04A;O*IWk887aBS3?;6u5@rsp+B4?D>yQz|VI`oj9?$BIA6p4>NUGKo93;*@YJ+6*Ne4!5cFe-+iYwR_5i#d^E|^m)O?|PEMCcrdd7Fi>x+<(Qc{0usA(1r9>_q*!Y#(;=)<hD@A7;Di_VZpP(uu2cyAI6}cJNlrx0^LYPa@o*q*#TT+m$L4Gh$YpRUurTt;OEQG~sz6a{aEcLwItIQdRigX3BCF0u9crdsK6!gR%o%bDpN}fv;5S}9-mbsqUR=Xy=ql>E=TGE`oghB}Scot{z4%IKNLYha0=?hFHdBq^#du9?vpY`s?6!3<71Wb^)Lm6Q4ZJ7fwkP(YWS{~0Ed_RYdMg{%vPSzO}fN>aBzKP^WR&rs6SE&D40DS8yHI6#jpj9DQWkyu!;2rumr1Xu+e#7uD+11gMAcYTa8)?Hy4*BfyH4Yw+dv1VWO9-h2eSur8m6&>#%&jDv^fA2Y%80<gh}~!ffP{)L?Jn~;B&~XmthfFotO@kr_}%*Sz0=kj%Rlwx`3>S;qjZXnyA5;H3bZkj5@WV9AR__8pv7Gk4vF^q1d`ucWy+g}tP7j1e!P-^HW`7pa6d7A=iI|^sYCqsXYg0U_aubw1p$kJjbS}DM3W%)9InoGgh}-d?R4O&+58R>n1V6|TPv7S6k9pq$7O>bW(wxE1c&3hrN;F-zwH2@ZG_gz5ZdeEQ_t)Ndz#CX#iND#Qr0@Gy^hi4d83qK|0eY2mm%^~go`hu^f|;~pI>Q`rubLUwhx>JN++c=;(InL=|#Em>FH9$S$H2v?9n$ii8ao~130sWhrqs(scC0<RZWztq|A3V!Zk`gFMa2Lc*XHp4apSOjjg75+l{=k!Q#ZK@6Q3?dBUc?+zQxrtEB$YW@fr0pl5GuDi_3_yKn|I`xJ)>vyq`C)pIwFy9kziD+_IO0jB%7G7z!00iZMl;7E}J06>r!Y%7xGtqdsH{Q%Vgi$U%~Vb(V$p_Sd;ZX+>vut5L-fS^FG0Hgr00H1~N--7!s#gc)+!9m3#QuOy<D2pPI2UP!F4~~O|vvOLea=TKa(qbolK9YZTy7g!lF0Px+Zar_P#hx`hwb`eu)s4zVMUzsa@oI0f*v3m&sEoKqfy*fqI8{g(M*^$G&u^R#W;hE?FDg?&)(|87csvFIX*`_`2ch8sB!S^TJ7tJgkHYJ=PF4yUvKia#cG_7fu)OqAk9JnGca%rf!=9aYdZ8QYHf&{+R?t>UuUm_?3WA+k>9m(-%{R0;F}2yHZ{E3z&aF~QX}3)(wLDX_T1|Cc#~sDf|EuVFlbG5MS>LvP=x=F>?dQ3L^|6{>xArwJFH08KCyHHMs4G&K!tZ;JwDG3v(j|{x?7mVlmCCYk^&dKjN$7Ae;ppG;22~-I<^TULqFy<m8oiQQj6r5;j+K>nb_?wC;;z+pmb8u(JdLHpM->JguE5a%|8oo`Dll<)`ZH3e2@G!qm`8d`<Sy?YhM`+jD0fV?nHG)}$HeNh8f6k97gL^tN))+(z7Rx?ey0QS{22y~CxUZ$$VfTAfy3NPg2y|FNq3f`)m;emx18kHh@`T5H2U@jOBR*NGmg_~Az4{tF%ndllQs%fHz2xG85t?RMmoz(50%gi%i6#1E$i!@^42*qow!clG;Pj$y=DhpW)Dg21Z}l-f`S1i&bNms@C*Fv&a5VN7Qw~`rLhQ-ftX+)1=-qJZ_QTbIW4Z0(&;o$neV+@)$(R*XPa-+>e8aM5=h9JZ*7?=y%GnQOr5c*9)t!Apd<fLn#Qg!x6ApThLf5tYuvTZnCly(4`A*XpMPU+wSR8<Ttn(M)?fc^;PS#w1)6xWI%-<PU6`MoTp!|?V<+rEL{x5Ft~Y6H=s(CBPzbFY^Aa*jez^jXGOScPo;H92b1(oD8YmTt!~t<ImLzEw=X?HlYM#_gyfw?a9L;*R^!d0`7~U8V_iam+G7+~&+%aUtHy)@~R*r!}=fjA*I61s%Oyzo&u+42i7I2IWTto=j8CNJvWG9!!;VqYbN$(3dbe8!`Qj^f1(6C#YVznRdC_YogxxrJce}Vdt;6(O`g-5YIjXxT7H$s6gEOBUq!T3oDia*3sLF-K)rH1TA%Uw3D?ksB-WrW=|6<Uu3ETU^H2K;;#JwXbHp~*@&;dr$(XV>0lkmeKx`GhLBenb1m6pyAf`Ciob${mqRqxrNf0)jceXR;GKJ^o8J>zVZaS;Jxu2Nez7mrrOj!Xxg|k4jD~eyn(lKCq)?B*LI`N4QTeoCqB%J4N9=gg2lss^3kP^3S-Y`MK`fcfk#>qBA012ycdRKoC=BZ2iF!9W4k`pE`u?(`n|;<@-@lYispP8fr1&8Lx*F=f(_oS5x@$YDm^F6(d<jOhsAwd?h)}s?{&dq*fO$S~*`HA$h}i-0QqA@@3Bycp|~VhNqzMnFS42S!@K2+dmTP{zO|W<<o)Z)J>>X9C6VQxXFzXCm<IR19XD!_P!j?GnC+tK5>{WA#iv0N49kbU!%2L#I^RlaS)_}7~(40d)hQG(T;sDytHbMX(MSkD3MQ7=RSULpfH*vD!1aaiDZYDN6=!nzb(P1ul?31ibb9nMQbLu{ujp~oiV{JyJNKXF_LP{WltC~z^~ttTKT;;2)U=eXb$4iVLl*@;+ka0Uku11EZMOu6bLa-p!3qQ<Z<l5&hz71v-cw+U-%$bo65<#IH$?jfJ1+nnPf1uljBJmlFzkuZdJiheM@%fqz@1~4Q$gxQWm!_X_%6}LVbX-Wm4*%z7fxcP+Xeami4X^aM=-T*AP$a@rx;`3X;pSJ?R&;H#2436BeF=KD60f`Q3&~mvIe#jVQR_u2*@0>T|}~A%?V_Y)@c8#W@3Yc~EYy0=wj%1-GU}*IYU6^P%DZqXsdevlrse*ihn8Ronrn$kuv;uHt*eC|p#bE1hf<<(3!@N3jIU4xu%d5GfPEle=ZLcEVepbez;ypFK?ty+?9QTTullfKb<qkjK*vEaxPmGO;G<%ic0J5!IbK>&VmuTzOfBu&Pp-mrPQiC}!Sp8SV5lb}G6CxreQfkMJ7yrlvUNzp^B1H{Dr9{ni5#hL>6hUeo}(FIudV?$lYRp<lg~8FAL2#F3&3KSCWjZ)(8Uj`GntZQ?RlPruczIM3*$#nIye?Pz*bHH_bGEG@dgJHI0QX^@EhLL6XKQ%&!!aJ@hOWP?i!SKbS-phmxX#Ti5Ne@&f=aD;d4>wy3#?82tTV9$d?K|%`9&D~`jX8mc-aUQ~}B}1|iT0qxhA@@c>F=9pxhqP?*0!0{eIfj+SCC5&I{RaKU#`>y-q69-7^OPc#)6q?^E(F`Mql~rtFtOsxvZtZ$$!H$<g7Nul8spB&INn*&S*geMNDth)R8bfW&<$7j7LYPah&UW?Z=iF}S=b{6rU5FT?N$<UK1bL<FlBWR_rQ~jD7G)FbsqWPm0Gc>hs#3`sNgm2Z|!cYOOgaum@HB{Y9~FCtoyy%Y+1K{tn+-HV%Rt%YagiM;Q?mChhBW~OKmsNunLE%=*n=rN)|4PpjtS+Lh<{`A?=Z|c!mlbv-cbQxJkvf(%4;1)QN52w*NvMso_x!kDZ*1QMz*}I04X}g89oHz$XiV?B+UsF3NKzTg(flXlM$0ncGkU!JSh~VPmhz-sIfR;A$Z<g(kQqCQmBg5W4yzK|hUZA&}rxtCQ8+5GN^kDRqAOh;5Uu8Aj$)WV8phy+#C*;h8AaKF?}zRy1*T3OF59eKqmz_VE9z>R1Rq6Z?$JWE&1?LIO}s%1Y2w^N=hcSz9D;fMOG3+~3xda|F)l7M*9kFZc{cx@L4<uMD+n8KqM;qA(>?_0MvjJghUZ%`PrEjm-Cyfm-;AMHy!p9Y6d?A0qxUx7R>ZIHL&#4#D7hl_vM8t}-pqYeF8T59)}W(Q#S1gQ8&K@G!A-A`4&Y`Sx$ehoSSLsO@TJC!$&Rw1@GAAQf&VxUX=^>rFN98@M1w1&#hqY1=)h@3y}g!P+G{ZWm}9ij}MCR=qqnuMTvRYI8@|n>#NPnjBt8lZ7p;u4i|yk%o2a)9N(P=H%wMdEnr<ig&%u>o3HAr3&G9hUV~#IOxdnQ&-zH<>qeX^D;aj!I=tM{)S_XjbAtH_|EFSVZ#5t3**f@6O_tEFyfr>e;O=%i9ZH<VT!}er1GgnVah{{OFpm*HPbz?a8yuMfBxO#hoZO^8u@mz>F-_klNPQU@sTppgBtq3X;}C@zlE9Lm=wzhB3hK5;TUYBewnvQGi8Izmh*AMKFIrdFYyynMIpyPJ;{95JN@zAD3xRQIIOMafn0O+3$&zx8XeEaNJf460U0jgqGoO!<y(un(3r%T=*1)0Qvy9pTq6=IW&mwEEQ7U&eQ=<ELbZ)qW}KY2&8;xF6{LOOi7wnhiyQt)bO(j>O>`T+gbVJMJIemla9W9Z^#*RN;q2oa&5<3wKOmo{O){xDcLBps+|)1p8z${IfRR$0D%7NQ`+Y4GLdlp(?abDkBOWvihR)46j;c}-x=L>dEB95nI$%cR;I$QmLJ)bTCNEF1?h>X6%mhnq!FBVU0x|Ip5b?|^87vwWMntw+c?k2zBSVRFrrK`P&I;Nv>}%Jla$h6Rq5V-llH2c-Fr`(Vq5=J^zJENA-W{olzfw(5y}-IV^n?kepzq@U4n+Nc2WsI=$bjfaq|%UctG#|fuc8_#lYTfZaOK1myP|6NJ#8Yv)z>58woWKiFFG~nC?sO~pBOmreHk8;CGAF#FC#!tqj80)8(t=2K=a$sQeb)Qgqr69;R;dR2Y*OVDzZ`n*{$>mc2+R7_|M11#?N~fCjnUDToD9J7}gf~o04a-ZUhkSsfJYJCfxi91C`?9=SeI%N$lf69os;e7{|9jFvcN^Gg<O&D#!46b%bOfdJK|qzjo6qF91OrVI7f78VaOp%53b>p)WFAm}K*sk{!Ba@dBkUFd?v1TH8t_sAb(Hj{TzCErFtNNMdLqHub#&ahPM8ZeA=72I)W)E(vQhs3RNRZ?fDv!Pb(^Kp<-PSS2HM-zg9@CaTQQpd>EVRi!DVDJRTHOBy!YNbxbCD0_o;${s}okRCV3D#bnG`Od6aP_Mo5RQyWatH>&C1-)c;oQ<=^;(n+OWp8|NF%N0Gd(<77VD+OdVzFQqhJZYTFl7LYXx2#j?4cwXhSdOBTCV-Brmp-dGGgn?D)P52=lUCkIglIsAA-SsvmEdAXIA$v4xTVU0$`+u4#_$R2c(y|(~-=HWjm2A2(%rU&`cIL2|3Sy5s`3_+Re^yqQnD<xFDWRh;I@wkhgbd_Gj(i-xkqXVUrrIige}A?sgmxB8R;YMMhW}uOJ7!Q*`T9Wd;pm{_23-QgL#@Nk=D_(ui0-A(FH`2<>dsX$a$Nuy>r|FA)lMLS@~C03>(VsW==!P`<TTxQ}H`V|J09(rJKQg94vmf4lPud<5UpWYc};tbv_I+UU$XMbJ6@uJ;C==y_t^l#@B}oG<Pg>RS9VzOpCw&fTOCwQZm&8}kX0FoF(Y(<|XQRhde9XfXDT-i$z|Yva3{58l|k-DO-hYw(GXN9^bAdi3xu3{^djeihJymd6m<$-R%N=15RmEz~<kA&7LX!*-Nc0+js^TyXC;(DkT=UPcon-w)q{l3$U4y(Y}1QjiT`;A~SHdZ1r>aOb4Q1d+UlZiqdGZGh*mZ#ywB4sq+6%Xu|h6p+_H8u&Lpwm}j@(|e+%v^LK)wluNXf4rvox1-ncZ)~N)*VDJbxpkc@pP-eXmAZr28TW2>9M~GM_%18`HO&UUj<+>)HqNPN()Y+Xxzfomm=dbQ;w02jkiW{UCMg=>A9T^wV9>A<^Z;n6Ip-YxDit={N-DzFePiGp#N#lqLzBbOhhM2&+_YC}PrX9EKl-CwbH5pg#p1>Xy+y-DKiVOq!Y8(A(-0)N2{<dleDv6kqVG>R-YoLE+~Q{wfkVmgDLzV|2#+H?$0U|k5Q`2=AHJ*(Rfd3srHVdtmS5<iYm~3F4k0pwdPxxnkxm&5jH3mU7~tEY_|X_+5Elr1D-%qYCB_@JZ6<$vqR(+n7qnH@(<2AuUOKB58?G~H%vTM|IL{K5EfWu<168d)3^j|)_~yq#1kjsH##LV*;Ac20br76ezIuZE<gs?e$uWG<3RP)$5~%udLBEIE+0|LY;jkr%DR*`1jPGs0)q({Oe<sovL&<C;6wn&9v-do!L9Fmy5^IR;ify{0-3NzV%uvilbB|YtwQL?iqsC08d=?~Zje5DCsPl%5*u;+OfX}y`nCwLZRaae+l_?ygO}PKAS_1t7X_Elv@Ta8ViBfMOQkn#v9-tGM1tYECK%Jc4s}__{tR*{Fk_2Y2<OPGj9rR3{xE6EuQ#y+SZ}O14ozz!2&0L4Q?k4J#JPlf~5u-G=I3O@gx4RRbFckPK)!6-YHcaU6DLu|bEp)NlhVhzB0D*IZ?8bA>PNm~WiMcKy^?Y8;yAU{|17)>xs=^;CaNI<`-jvC5-0O~?_*BCzh{2o7#(KWoSK#xa1##qfnf~*Rg>UXD^)&OsU;!Oa1(T*_WpWI3=KYj1i+yci5<_&*;UW{UaCnP*gbWL03+oK1lBl!5r8+^drnr)5=XnV%4&JDh8-kA|QHK~ASZ8%B#@tqzSiw?G+;3P4hC$8Uu7Hif^_;|VG{tFp2+kAUo75Ev5Pyu%iziM}jI=!^JC98_55LU1Hbe;4`x43}s2H2C8kq~F6ow<z!|n1Mp(sP9c`x(BBE-qtlb4^R|NeS2Z`QClXJL56E)-8iw0UeWVNQX;dpDT>8md?g5N>{;-e^*CVaTac{zl@ta)HbCGBEo~+!5Nw9BSUkeE{h36gv`HdDP8PUb%wUi0qWE<a{w!Z(S=sY|*J6AbE}-k7z2I;J^~s<UOMFdZBE6-Gd=w2e)TJd9fa;@a?g1I6JR}t}=7T*tKJ$C#1oBxtZo&*=I#+Jn8G0J4F7B5CZkA9`AWOP__md!5q|=;~~J!(cE7n?Z+24A^P$3saL~yHrYg!szmK+CWp=at1UXm$XVD^XEK_yF9p9*?rqZ{HKP(o=Ke|mUL(wiY0aI(BYE?W`Q3S{JixDELlo(;)?;iLuDVGwaIYW}U#TKFK%gG7^J|hm)0`R2UtSvjNO8zY?jC}Dy|o3D(+cvkU9~l$;SsuRywAXg;JC@H^sHy)4#eQX6+9LRCn;9koWf6lMQ|+_IOYl~FjGrr`4Rx7XBhNLDalvW^2~I=6V%4H2nCb1pvyC?r(&oWp=#(LR0n8A?qjkvAKNylwNoup^}eL}zbjx91E82l9d*q6wb6zc6p_>J+qp3zz8-X-5HA7b^*sZSKaE-0-8wf=79f`RFgqgo@13b40tQZdSq?0(T0k#`zyr5xWwGRlZ0Z{N0U`H43X0gEwJGpa(7*Vw_kTL60{h?PiQ@ly_*VAgw^;joXph|vN_^qX(Li#0{3<62`L#b0G_q21K3lc<mlo~bcuf|n_6XiIxX9okN=G)XxUeZX#eQ-2LF^aCUw*pzi&@(VZ*K~smtoYgGcBKb1&{A~3B=A+mQ1LV2nP_K#Q2W+rN@cyX;+fIU5RmpCB%TMIl&p!t!sp;P`yes&s8F353>?n=-pw<hUK~FdbdW&-lY@ZyP2Deha4xM3o+g7hPfR+EU1+<cFrr8P+*G=4%loUxgGUH*wad8z)D2sc$e&fZSZ4~PuB}CvIxa`<737*4KI*y5`3|?Q`eh;PNv|!hb>Eqkvuz`9rZ%V=(e!VQcWY#8H%(fzZESs&!I{fl8uN85C;4n0jr<g!g71oAD<WkxGBdre7)nDg-m0$?Eu!ve-R1T-tfV`CeEB<8<moEi}k>Z8v5ZR&~Y-h*mKV*5A*cF6IIlFK~3*puK_$}&0sv9_s1cH0+a_LpUO1W?jOH#DO%b@ZFxzOo0G{;M)RUUbi@RuoUr^AxsGHU{ow^^wz!;Pm<7)QLS(#)AF@t9ppcpBc5-cUFy?<6(@}8vFB!IO-jS9fTw+<u=O8vXvqEyrkBVc~?(fke;_yu8r@xxTsM3BPQ{$!0-ieMwnPgHM$eTSE#$RGEGNo)hBi&GqzY&X5NIxWO=zX=5a9642G;gF?T=%yl<ObI>#52SzB^QIZzt!kWi>c*Gx5?GDayD5iX~B*kv105%-3V_=wF)h^J?IR~T8yqDHx$RI0-0kN26%k^3R-LTUdeJ+=*&M2vI)VYLe<xb-Ny;=P9&p4%PRIxKoD$Ma&-EY>l<9?Nt~KOMH#iCF-|bGNxI(LKj&B%v4doRNTGIjTKfTgzgmNKRYXmO?u|{P+Ta8qInaq782)YWcl<2FI7nA5ZMbASl_7iyA#p2G-)&Ty%N4}~B>N{;v`YsF^@-T%2ILT9T~jKH-4eK=hBqTJ3Y=yFcz5uD6&i-qES!Q=9kczde7k#(F)xB-wvEejB7l~{FXw|<)0%dyt?X#zH8b1;``N;Y0qA($L&p`p{iRbn^=0L6u&(B6+55(;LVdrEB>+?q5Ii!M7MCw5X;|QVz!?A&A<^xM1wk#v#F`|Tn{1H^x<CXf9YE@rJY+ARoWf%q?Cm%7>7CdQj|rf#WB%YqX(UsQivr@!?#S!||9y&^3X_lz2?$*--vRZLWN*yCT>F5ZkR|UNFdOVz4_och2j<QWsT3oUo3D_tDgpt?B*f3KRMO1?e4tlEwQ!vpuFV<tgWs4-|B1TTgn)lm_0uuY-_$^?;Mz~{8$x5@BZsmIm*}1cl$&-DP|@Sj7dm6nb2v@lDfF<5Z_bnaexzF?U>H0vO_wtF+BG^{!{wpY-@sADC}5LBKcAq3mRP0JQIv4xJ6X`p5eRyMN%-lf7+hS0nGC=zR3Il_^f`w$qskgG6S(ROy{L<^jzsk<A|-A6kWWpWGMK~Df<~!wMbjO>zbN4ayh}`l0fy>Nz*4A#qRX+;06130zCaHAq(iPnU}%pifao0;rb&%l&Tb<!eu#WwY?zmc@k3J1B(dPc?0`Y^$x2ji1}9`Wg;ld*F1X+5fpUa*$V@-7aH8TMpQcqK^_W_CJvq*z<3NIpE|R#XfY8D*iEuVUc6JPwt&~K+-euD1YSpY^+=B|_haBSC!1*aP1hz$C3qOb&$;bfq&Cm?(@nDitEbN&CsgOBl549S@y!FV#X<(0tEjpF}a(l5i6feTVJ{D?VypB*p0<0Qq93G3AsQudPt!}DVP&p+NfjkEk;B}|Fw3tH}X0ChbF_q{<@%FqTK{PLFCk)(9n?*B_z*ym-4e~~*Tacu2I(h4&xJX!nBra$INSXkf8Q_d$F0hyx5f_e}=-t$6qkR0AqdqY1MS>`b_ZgG8db?60L8;F0LD1(UgD<y=-%hgEb>kvEOD_(&wo`E=I7#6e;Ox4lxo^g<!46KVm<V571^F?HVGX%}IMTgx#f;zr|M_0Zm`PTg@upa%zI~&tx)7CuumH;`Lfk}`zI-D^gh+8g&zF=!eNcvaF%>zqYuj4pd=W<EXxEBr_>pq#;25NtqWl6#Qqr?s$&Gj9h-;p$%ZP9!v9d1keM|nIAavT{FX#H?mt-5`tvX`)Rw{)o+H&eEBRtJ#VWg$QzF~~)O#A}Uim?-!*;a;0PEx;A^QaQ&n?dYu1Y%nPXsd?w8`!tS9gd-e$<vTZaf4*Lb5cnH5m+P;e~>(Cz?8wk{o|QqsRiLosuv6W({V_l5{<Aq$ybjem{DI-tKM<}#e7a8#wG=6hRjW><5L=_zpjq@BPn@qbhpXnH&e8+mLJE{vXm?WoG-iGb8JtsHAe*g{obu)xK%2lx)Z_*_L~28c@&C8xryzx!DgG8oczgc^}qa`E$Yl(0fd<iyt7T`Pnb=4x+aKj9D{<>RiQ~3d5>J1AM}sJIfl|v-C8pd>p#0M21D&>|EETE*E8ZF9sUyXaT^4z9>6J!I*^tPLn#omax-!mr7d1Llk$U=o(M~|LWSfgL7VTQGz<PdWhf4Z4{0PK(Ym{2D*Scc;lm?9`OPxq{IPI8bKo@$anIS9w;QE)0hcZA;DTITYmqM&bo@JJq&nMdZJOf4U_VNoCXquK&bT%p%cygClF2as4qvb7*M(F;n=AI#bpL)Q+OT$1dvh_5hsJ4>d8VU~4>TCGf|XFn_WHgOBe8FMMb!B?kusb2yYprijJRuE$xcbUP9jm^N6_1hBv>=AL-0KyJbTJ!Jf%wlTf{QT45FLr8#Bc0zE}Pv)WZynhgO+Aiit_st%etC$n_i&!y=w#XiB<d)X58dT{6H1npc_7$^q6)0y2o)x{H*(WKcuV<F7Vcl4UQGFpVmR`{TP9K8THV(pE2SBz%bA(n3lZi4|1>m8j84L;YsaddhT9g7lXa;J5a?K-{;nj)b{uF<}9r3*N|cQ(gZ1(~nJuDqzC=*)5j1gh$=;VfJ+;1eIgm3kbyQE8`B&+z%6OFj-u72BU7<`E<<CmzM883HTr*tHKZ+O5m!UU~@8rGN07T??$YLn+4AsAQ9Z}`K~?dA5T6Js;~mXB1!i&*~GiFGngHX5L(FK=e;Zw7AjyCU@5wAj5oI%c^$Zc^;t1mPz>eW!j`G2p_s0Yww1=W=b%OqbE1;j$-fr+h&cEXQGDMZE;p;*Il=dW%JzlDoN3aVo=@4M_ta4(Vb!KFxAlA4W#R1K)r+nVSf0$9!nU|xk#={Mjc$5^fbTcksxHGOYVA%*syw{at<)>pHlSyr26>rn`B9c_BE3YhrBEcA-~H(-<9fqyj(QiT2pAeLq6x*6#Nazhj&aF6XrjSnaRGW708^fVSDdXn@#lPdNm|foTmFGvI~eMYxXA;-Lo_)AKB|)JR9lyX<1v|2<YZ#F0`X?FGBZ8k)D!@dg-GKZFox>g{#J)q;pD$W{?9TlJoLqwtYHOiZ`+uyes5FO6vA=Zmh{ndyr1dsg-Qf@mx%GAX`9^kaw!2BfR*>Yc+i9LA42c?*ADA5D*>l=6o3m<IcC_^i`cOI{w9OOMcERkD3pP@qF(Dvyj(^9)&5&b$QGxDBLFYju^`yt^Bd+<o8%*igdc#4yY<v%{244Ex)+6kZoNPdr?iOPJzzh(+3h-?W2IyjoP*X8-w>av*D|pshDGbT?IPNt6lGTV6+7_{2lc&W23L{Hn$oX<S6IJO69m+p`<befR+6PD7uM5q48=GYH1t*ztG|(<at<%#lzE|UvD^^-iq7ewZZuW^v=f`aR6M4Dq=JTi9O?S<a(fRiG=9+bH<Ff){+DG{@{^O#Iz09CKz*8OyfR#A@6>ogH^;4VD8~Ay0GTaS@k^b;4|=wN7P)+I07j9*hBy7I^4wCB>6{A?0JAj?sDrq4nqk7K<dFxP$b1bmrqZ1L!ZB~A0q;^7+bs=K(?>BF!$#?;XBQ^?ZY!ofUaWx%Ur;vgX$kJ|XiIqU-BaSVXwlao`;yVyfxV{EjfY=T3q^^6P3fdLm2?4|6oV|b1Vy94BtR>bhK|yp8Tmk`u_?X8PvKq(+6}BRY#5`{Gy~U<=_oO!8AoFbBHie_a?SSBKgUpL6P+<kwJgw4E2lQQLc)fz0?}%WfR~2KA_N~d&X>OK<!%<q*jkTQd0c?)y2FewxJEA;;zvry5((ePgytp*&O&)+bXY9gSi|tq?72`VXz3L4T)_uTh2kbTs8$l!I2lD5l<y`37eO~7y2!NY+LHXvmsNPr6`A{-__+m_gA@*fK{Rk0_xLRAm8)b9q4{~ISv4I*w|T%nJ$Zeu#TdtM)M&dC-J3>@(e<pND6{MeMwR!TW_pmH%T<shiO(LkqqR59ql!h3z-pCYg$`<<OldmMv&(iyT!TH~BMJ0eEg8WuTc#uj@cwaVX2f{145y~q=V2>YFeuWXal7MBKTA%o1hZSTMi~7BARVC$jyKk8r+x#7l)ZKly>GBz53pz!$P$2bHXMI1{xW41zuBB}uPCay1OjfkdwAkO?{~uXUgJ<0w>0~t`)Bt<e>%Mjg-kUD^*tvyViv?E1f5e%h~0FUija{(r{eJwf#+O4;<OSHBS)t}5v562q5$tmji{W;Q;inu4r^Q=l&KVji9EQ_0%gh{G0_$b_qYIRQ)za-N@FU`T`@~JCBGD<KA27to(P|O(J`M?k{TwqwBlW^E7EvPlF~>Halz>)@t>WsWpBYI$S?pz#?zLfHOjPLflF!pChAy+9Xl$q<uGWsl)`1Cfw}{h`!eB8Cm<_B<-4&=AttaaDSjOHv$vRIN4-RN{vq#@C}}#H`QLP5txAD0c&Wl11|a(u)0weW7{I;DqYzGmnud>&W+ycf6{f&>fHm{$D@a^SZwcW}2=lwLt%FKrb?_$bioqbV7geh3c-^~Lf~2tyRKB{^o4!cB30BPoGy(ohM8=O%G(#(PR7uJ{^SR??bKrylR6;JaOv|$eLN5pTyzK(pF&;Y`?bhOwBX_eWx(Q0p{|9Lcy*LS%#qhSh40I&>G9UG?B<_Tr{q+k}qqb`ZXXle}o&0GU`v5)rS54#(O;rYoNC_e+K^tOD+EYsL`l$aTyGxBu;mH%%jTXs8EcWXwKTYY5!N)l|YRE1UJ06i5efeP*eYN83SweJZ{|;(Q1IYq^<5IhE@Ua<M?v+{E0eSYrI;AY{8CDOHC4Z-*sGQ~ro53W%Yl!Z8$q{Y>yapForvS;{>MCbmKS9Etn7E`HNkdu%s6!<QZ6Xf@yr;`8LIe4WS0-KWA%;X}za$}M49bc1MKe4b{O1Ee{?SMbMk5WlHNAvzM$GOlu6;R%2+gloJW`pN0Q=Qyf-R_!f*9ti?r<Pcz%qA$!D;+Wl@G$yuw4%4M4e&7WVxSx_Aq`kdK3hS%LtUY*TZG@Yw*#u^#znMs6Sp>RegFz0qi7&9xF;e3hFXm1y7pphZ-4JE(0G#HBOR%n5K{bMbOvALuI!#eVD^F%S+fPM(!R}KMbjmE(l%r5F|rM6A1Xq4J%jY7Z?{}(^YfJ3FC79W06Lft&(?ejw{+c_M5ys{Ef0GMH0iG?>NOu=WrvGmYw=%Iqf&7YOjC+0aLk<i>5<p0I+GYZN^eC6B#^|8#$Zk?h@d9u?S39^pVZ#G7AQ{R21%!t~_N1@+PTf@&ib!#<P5hdrJ#46s^;L_nC@zoT7Uo(C&*)rs^Kw7VS_D1JKox$q08Q;*Lp;(h^&1#oL9Ir5KR!P_gd8i9&_wIaulTqU6eA9)IchDm1U@6l<&iix0k7TGysEdOpdzr!m~5ILZm2=`XP59M;g9sdvj8o?Fiqjb<Qal6I67E0%o!nB;j=WT=`Em3xPHJ(AO%towg~vVMz$;?fAC3&hT46#xgz$h(9`vFdCP)m*`Qpn*vAgA1mZaOjj3WSPWVA%LO6xTgXLGIv<LhQ|XXZ50=tRx+`htQH))o=q|LzvBc=#yD75m99x6Fwpz#{zTPla`(eWm@>XD&>0>}!!%><bJSUnY8DO`L(-{1pkn-V^#MldK-btj&c*zX^~+}Yy<x}w*Cx6>-BidA=L%}ms7Q)Ig-9K$>u}QG!M*kBu$LXXGB(dX(OM@`7L8zdt^zu=5u+vWe;ih4I8SRjXY~q5oxve#05W?%P9a8JvfJ;ZbGVxee^fD7=9gY19o<i2M*Kgy<|k&GHq_08YNu2dn=&$uZ3ys_YyP_l2;~~Hi}y5r&SWg<<>*CvFMFj*#=Io+IrR<R?aMdvb%?&W@xjz}S2X(eYs|27sjjstdYO|Ep{szhs;1o>tk^E*$BveNil8AY`kTUy{RSIpT{+Y&6RCji6QIC+cw&Rbb~$zm8=%$hi78!kLL8$BMVCGa;FL4<&od(V8r7SMs0ufKiKr0LD1!w-`J_EiB=ToRk-Mjwr!+ZX$EPl=fPdcoJ}&tS)vIw5z=!5+L3+;MOZJ*&g-s&=K0f&^LK9K3^Z@Q=?%ZwF03r)*ME6sn(CAo1<7y-6>1+>~Azip_C#{3+=xp~FCsZT(2?0YgKu4{B=D@R(0HyIqvqRMl=kU1}<JUip3ayq8GU_uIE;S5q)B`Mve`h6)U@<`hoZwa^xrTJl+}m97Hq|a!XL&VHP#PdHXi<n&>)8x;^#nIcuQ(xG`}=o{SNKP`FSl4eO8U@i=m|!kVcy?H3nmi>a~jeVyvRO@d`$AH5?Gn5*Wsm8Qcz~+8Etyvnig2!p``@~QE~z$KiRS&F3%nq+BN>C>B6<?!_EEE(xiCNPDW38o9xLZpd_|6l|5axnHUBrEj3GC%DfqH<l&3U#I^#|7?~G&0s;o#0k>5vP2Rr-Fe(t}oLY}G!t^i*-6^Jl0A=MC@+oEGN$r=u?2he$BJT<$e!|2g-xZKKS0_(t3l4`A&U+tFucucfLEMGHn>aF@KxkvuD+A$ka&aAHb2m`XNdLsvT<UYyK_ISDMNAkt881F))F7T#&+WttE6RQ`I{<6A*v<Lu#ro<ctchcl693;Uhb{+hB;|R3?T)X$eUTL1kLUA2h`_)fm5+D;wYD3yRaAlTKxLHhKFM~rHHY;?;u!K;J6N_^26qu*h?6aapXCTacfWBzVvT4&x;dOSoaV^;7FqD^L)S1dKGnv;8w{1TD|im|e#&P4F5|kdbI~dkr=n%TZ<*7uVzmXq!PSX?`2-FsMzoUv+)Ry^l>Z*d3v>e01yN*}<i8b$H^>e|t~4}2eG|MZ(8rUl56zl!FHW;7ONya$kOyoPm+`SR36M9+IHB1esoAu`dVBLAt^8_nS?1kefY2HVcsvD(Dl4}Xr7mbPO*jNo2=1(+kkbuzZtg-i5h!?0jqrN80N|2IjoJ0y3N}-;**=Fov7BX5SPIUzLbJmL!LRIK1MRJ}*SYWdTddTaN7q@><he`oq70#aZ6YqB{wLo=-Qr9h$X4njwN3{!$KO2+k803(UBu!_%8a4=!;lfgtahXDRBjM`FaiV?-+%kitz!LVREpLC+ZhN|Es~Kh=gkQk^PZD<Y_Iu&L1}$gb@L?K?C&Q~y7Y;Hei2{~H66C!i7Mueh)&%#R8a}SvMIIt7Tl^y?%s}E8JVOL$nDvjo%royt1!0rL`U^IQB*ReI7#zY_)09bPUF6!$|#(m`mEbW+ssIFp8K4Sn2S{(6{R^Hl9K1k|NjcXgz41|Veuv9KV)@oU=aN-*FHH-%}d~nlDT)bHNW0v(8z*>SBzS3EXrXhJNhi~r57vhZN1kWpBZ`*N<bXifYN4VpSN_mwd|o+p~wcvn&N$z_r9f4J0kwPG!fFq7#Me3&(-LoQCV$#F(=9qZ}er}n|k4xE`J+WKH?p64sRMQ_JFL%!plH3AeNdOv35n?x`5xdEg1I#`1;JN6$g#bf3rELIVIb7TqeGB?}!X??{y$kHF{67?9-WOwGKbEkxUllt#7G^he&`rARBOE$aVFh#*SjTWG-(v>;fhW@H-XEsuP>aq#CZtTo2b%qFrcILKdLKV#XcifAr%TXBySKi5BTZ1|;T{G8L5SoAV^fTO3?U>T(IHohDbye*Bw6L6`vta6*k=`qT-<Bs4>hB&<mFF9@2EhCs=;mMG}OM-g{t)!?yWrKV~HM)MU#ko-;1iQemzVNPekysOuqUUwJW_a^R47v#tJuT?0%Dlznui-D%+ym=*tgIvJ$Y|JT9BPhn`3-eG42_DM>R-1Rcd!c|i5PTk<i)q7n>T==50FjM=S<vfF&Ue062sI1l0|h0BmgxSTY;IK8(eU;}p{3Nym9!$TcT1u)r=V+hT@7_F0`LumVj>sT;M=sgrr>i@oAjrMI!!C>>lc8*2dzkhDPl(S_ZyY9GW#iZ?D{Nqt@VVS0<4DHfz!3g;~4?gj5*(w@mDUrOUS>P{gf;~NCzJQm{|}3X8<GVdPTLx`X-t%A0P0E)Oju$;@FvV`Qnw{&*a0@$3xNf8!D8k@h*siDfWH48(bhN97az<pCUTp&qGCRk|Z(^GE=ElM9P=VcUdFp%CV+l+*3*vw$r0l_9TwEF+QHCp&-TN%|h=_Os+u`5{<);Ud|i(O8#0VCqaiud>lyQA(qJzbTH1p0dSM2GjMz2Gj`Rkz9+=f=jh;o$av1XEM}NirQA-PdlI7)DbTwB4+B$KQQnijIJ1Uze9=sQ;_(T^hjKI&Y-@#M5O1-`Ilts1==IVKc~*3ef&c%v&(vAeKAUztd;vBUE9ZovR`WGI3LQH4k3CU4sTLJJ7rrbLLPrVMzD8^y+A<Ymt9Y`g(g-L?tVzDKr3&<b<Y}5i?l&mUI5R~DXQN5{G~!i7;BB}eYAVPHIS8omQBnV7SkswoH45u}%1i7t79;=w",488462),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",54093},{"Dynamics",25110},{"Geometry",147067},{"Coachwork",28333},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",98947},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",81349},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49324},{"Hustle",20331},{"Shine",7083},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",5808},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
