local PART={start=true,jump=true,cabin=true,theft=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpk4tR0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3a}90Gdvj4edaOlZgrgcieC2tqJ2bAS#;G{#bXW{kof<j)929mWtwt-^FHXO0KOcsza;>+m)fCw7bM?k;V~m9I=-9^i`ysdo_n0<Z$60umjCXPfyP#pCbWZ(PEyl~#nCtRj2~3>0s=$tpO+#?D8jB*%4_$zdcK6hOGIeNa_)@uhUWwzN)l!n2X7V3q;}w9m?v!&30lr~WxVGe`;7Cf9}MB<aHCkw_quX3)T4f;c!#0HB!fY3FBU1nww1ECAx6K?K<hCa|}Ljs{y#k~AAUKpd>s3S0mMFn|Uc5Xtyr+&SIHqm8Au4;Vlmpl#r&e&&>{lSwK$ubf15B__9(k|Vhbo1Mv-+~wGXIF>|5Clf2RmNQG(Bgt~z);eX0PTD73_XC6k;>gxLT^-STGX%r~2Af)&E3PmQ>*?ZJ^R5jDhYAlU7`_+ZTeY1K?Wx{~1`;6T%YhMHuMP<iI8?BXMkC{|6(4u+{Qv*gy|LwVFy3*F<*(BKsd|!N1f=m00RaSt3=t$;j%=kUTbc1b*-TK;IIh&#0F7Ad3~mF4=!j_251D~xa3dgacz|H=5IH1*WC#Td5D18aDQhiJc!&Vf(2$^J=~@X(TH-(k$OPZIdV@P<hX@!zA|!0BH|!~jtO77VC|C*a$*1d(aRY>h3Jn?=++Jz&y`^k11|TXx=5>s#o~8sykakoh96|XyAY70T!S}6vL|?f9$3)}*-^vA1^BNF35#qh)#52ZEk*1Srs5b);wgLw{G#*IXaexgnsWjL(SD^6_O?O6s0T~DPB0xf+5n;0jCJ^qZppk(HP-tYJV@5gx<U#fS7)~wgWrz?Z1*TRy$c{4`HSfFijb!+^Y&i6G^0}j;9lbNQ_FBlErwkAXsakxsUmHO}M8t-`g2S_Vb*_=VaHMp2Bs#h^Fi^}t4!%Jx-HJ6;0yDOg-d9(A^_Kj?iXDqER-m3PR5^zxvv>aAS&g28H*zz@V_tcxRlwK-6?EVM4S0YAFz`U35fMRx1Q6=IHv=D_fCVHVL4pQ`hY65tHI4?Y6#xwZIN$;jU_b>(L)uhTy7oreVtn;fZ?1St`Ch5!o%3|7#Z|fiF=LNxJu!?-yf&lGG<w~v!vUi@^`6vZ%IvaUD)p}NN_b){W$GDAywS%f%1Y*b#&UD6xkDj&6FOd3TL@xHO`gePig`e3>L{aHDx9j(GB7S0%<Fq*lUVu}nT2`0dIe)W&{AnBj-D-y8&9=TX(Ng&eQ94pi(B;K445UnZ2+{YVtI91`Rl1er*j{f<7$4$Ezypq-0Pl|pb;%|)DOQLVuT+^fnfF^8znUx5qppYdU0c?MMC?cq!tAs%lnPbjAGuPM44F#<9K0&{~wfz8BR5!4yQ{Wl;R|Elco<isgi~4BbhjN#cxpSSqj;R#_7o{x`p<O5rc()_5;G4saIt#bSKOf^Wv8ZE1{+;UU7{!y;yID8OCGfg1>ADXNPvW^uDO63M+Y~omcXPxX#<7T(9k5c)x{Pd}7TPsc?E#c*UamW#J<QLWcvyh0oZ+i(`IvMsfsSuJ81V<J1{P_?~P)3^#q%^Nnbh=*$mF{LZyDZXIh{I_FdJ>D<|&;L&FO*J_9IrpNyXp-pX9pZ|H;K!-bw8B@78wJ}P#Qkf@Q7KU#5(x<11KBPmRJ}nuy&3#zaV=Zx<*>SY%JC2MTNB#pL7(tzN3vryoo8{zp`$gqaJv*sgQM!Pt*7iGF1v?I><1A!^@N)6(P`>rNll+5|%ueE*#(2f^+oT$v5Tb$RGArIi1*^8&ZKHJ4C@$G7n2w{mEp}Uk9jjwOPFbd=lm)Xa%W|Jy$<3P@?Yd|$N{ilkqOxOk9OpO=waY2mCZlixX4U0UZTu4;5h&0Lmepx0rG)AH3@-sMZrrT$IEA8YXc6IjEbC2*fvWCFjsiZ*dO)frc5-v$TPHWPqnOD#=4HSTiQEYd^DveKVla;35zNH%*QTN(J4|{;S?~Qm^68pxJ_(g+JgYTB78DD}E#28d#>in1TN|SY){sa3c$_f4NcjgPN?Y~K*y1cBOk>1!l982gV_2hW<%4#5F?u;aHQm27lQiu|i>Wx(sYNea4M%o9EM?`6P)umrf(OOV=gB)}7~W0alX{{!!h9_-qSZp5&Pk@#Fmp1YMERs7{YKZ5)?SP?LR<SV+lcy$QnfTb(Dx&wt#Nbl5O2p)!Y3#C{{9&6H~CJNCYq=v>sL=U()7g)N*8)^vRP*1197E~*kM26jnH=#DcU!nXWK#S@NFJo<_Q2+0=)VWwN!=;2wI{K4hK_8gMUku$~KW#=$)p{MTto>rqs6cxprh^lnM2OGh0f^3EhIjXE-3HcygR=DNIBoe|1Cly+-2F8DRzjJl&MtQ@}xJk-?e}cAbRK^3CEooIfsMy}z$m8WOz}7L+u1IC;L7`i_*pkTPGRZI?>M#X`b*?mNz(uNK5u4(GOY4`z!JdFj=7_uPi@CiQUm`81a(rI1xLu$#~1v96h3Iv<>ulqk{ZC!}neEvm0D-h$#xE;gFGZI}g95n1e-piGLSJS)o=+w7Kd&nOyE{t1m7y_M>Ojykc0s%_}cno5%D@Ra9EI8+RSNPf&Ea=E1m-y$-y#gkot!>zp&^(;9c(4f;D8hgF>S~_^8YGdb0kHch+n!@?qjh!w^7S1=pNmF?x`W+bKzEomK>Zs|g)o2|qV(D5kP3M-n7bDn$?TPBB>!agj&SFuA$ZmPBjp&^*dL){oyb)&na=lsVYb~Ch(vyz<FTbb^^``dyL+M`ol(d+>D5c4qOqNP6SpI7IktZiG2d@^_8ZzMH6QBIQwwF%YN~*P`T7pxA>69sjfu|ayOCd-yq5;qOoe~Ku*aO6fQ0j<qOkh@PU??WfgR3Ob%%5Vxghp2?Vd=&iG@zJxg<;p6*M-obbCryR{=}cSzK{AYXkGsL%VztHx-57>t9p)GmtU4^{DL>z*srEV@r&$nREKWq#b<v3-{g5b`vnvK7zPluOerfZeeIzj!w-L+$Kl}rg1Iv8QkxPI*;_vH)@Rleu@+2N->8s#sySA^Au|(9Q?`#shKGct4l2)6VO9Lu<>Ni&w$gu4uv$t@_wg_Yde^f3z#32crvPIOpMb&uEGkXQu!D#4EEw;=!ENoh%VuSCe}VYsh6hqBVWz$>m#oX8m@fq5jSyOizU-ndmuqSe)UNF<3qDBl4Hyr3o_~#BaSq2jI;pCvf;wXwZv-!1T)e8{R)cJ4Xm}tu;dGP9P3F6I6IlVhB5Kjnw7J=AHkwzPw>B9|6D^IbRGL_68Xzk#C<L-ELTTSuSk+tiLYK<@kBj6kljCI9RS;=K&PE%)YnT)=8yxa1*GRYqLJ%H67pPL(wmrAY<mIH~t_QrPCLfv1?PkU~37;U77=D6_dxQGN#x-`vicvLMY*q|{6`S!{Y+CH==Iyp^+qP8>J194WJrWbcyj)jBt-7|0Eo!&(%ehz8wz*fn`BNAMJB#Ej540@Hx~68SB-E<dZRAx&E^;b}!yJP;Y+BjES2bO`TJ;;}Hkf60ud8M?Im@an*DSv(*CduDsidTG&Oer<vR(!=iI?nr0_RUI*BaMC5W<5SFFbhfZv@uVa`HT)ScQ3o&Cj^&C%wuPKZFN<;Q^)^zlFy`Zn|#6iQ0r*MnPTnfVv3n%nqeQ@r#wVtNC!|#y1>J<(h((#&3K9fD&VhtmHrTW@)~!sEv1`5$^r&l%;%^);eKoCARif`dms`ZJaxb(4{HLO!94<k`&>D0hj@(^fZh`vnGH7!$1HiA`?$VBB4AElQ5GX<bz8U$`J*m&@@Ryk{M+f7yu9u00BTi001Kdz9>iRf*+cb%S5G;@aGv_fdKP%DB_7R6E&DC=;YX>;@pe8bovzMcwG{LQ|~go|LM*Gl;2AP^7F=REi3a<zysLN;e&YRjOvP6b$Xq(NH}l<uk{(H=3@3TOm75KJ;oUV*Y}jwse$r{s(A=$bELjn18kf_Z)y@#H6=qB?d<1;Mp8#P=D<?vh`Q%t>mIAMyPhYa@S@2mdkO=2b)0N68lyn8wgOqGeu-e)BYYO3y}pfg$y~kOCDX2V)641z9TWoZ>@8#>yC{dSdPvkceMjlAYK1K)q_SP}I%R5W11!!&DJ8Oo?QQi&b{%x9MkLc@8K7WP^VA{`ElS{$Q%u^tsrv8Vs8R=nKpJJp%}|~evkqKnt%|26Wj{80JI8gbd@Xn<r%QVAKjI9w{at24&1{A@SV$ihK|VainAw1gVAvYP3%Jv10FrmNJI>YkUy6k##vm<(V+d-)u_Z9nc8qC>HbmTzWdNLxm;MgSYM*6I5)itP@R?DuRtzxR`^B}O5{Lmnr##|-Nz>1S5^<3#eCKWd-R-J6Y8t7}+?>6Jw;yu+!bIbndzxg*v3@#m5-98;PY!yTP>&FvjKdsV1|bo;WJ5`#&>6g3VoB5CUxWtNF?u)p8&3GE;Rz_}*ck=K9f2w@=5_hBkdLG4yuL$eAe^%YuI;i4E9aMdD;{_!3yem)z|+UH_(dgfp)<yAgq=kP-k{S)W+=-RTVld3MJWg*rTqMROyR9@OF}2DF148r<$#9SjdOw$k<Y(gxUw>p!Z6GJJrWsf7S>r=@kRsWoRHuGPNmH$!$DeTvs*|(zM|_p`@5Cci-Su5vbHQKoXqYn;IYp?D8q%vwfJX+j<g70L+~=x)j(}RD?0PXxGQUmiJ(|Gd`g{mMbeCBnQ>b(au1XI`NRJTZRI0}kSS{7_4J|DhDo`@mgwJ*A8RbB=f02wJ`8}TfFi9aw5Zl7Y-$wbJA3nhMm`VaQRv!R!6OT3qRZEy<3CYFYe_qHDrEKa%HHY=y(yIVx>Sqf%Yn+t+K`*z)x^_O2;4%9ASbsT!zT6jf>`t3hu!yx)?4?$m}m6Pu-UP2PMG$@>bPI~wlF8E5%n|f38E6=HgY%eSuMi8oUr?n)S65q-^-us?>PaT_tjdOJA%0@M6;9CMp8ma2o+%#2006kws^wU<b|3fh$n#qxyXp^jd-syK2wlvmmJ?{+#HOarTBgtSsf$sZf?a5%z12rr~q*Yilc)hm&xqVj>qD3R~27T>cvK!UU8|9BpF76Fr~e=>LWp7YctbVX7JFgbl)@3OeK@Q_k%~^U-<=MwbfvDx07hAeb;thsl0LOQZB34ghucj%)rQ=NEf71n+Y4VRT8y$qNU&vIu1+!x19yx+P(qY>k^1(dl;A6o;3`ry&xN@9yW#NmZdA&yTBHR*WhU*jn6)%pijv9G1>45BHZ=L{vbLw&7~YroKMmKjbaszf451X@&!C{L^|H_4598>Q4Q6|rtFmN1ZjQPTo@C-=-$jYNMW)RRA4IMV9z_~ZE=#kg}R#iFii+OI1u*$tV^z=r?h53)Q&$A4DzdxT7x_^MpOA`(a~`OFxS^do$1q7G8(F}cmv;q6Jd7WWyyW0Jm@5U@X$6fJeu*Z40ZsGjM5DZZ7aS*ZML+juoNzkwwXz~vUOJ#U|HsOqHn!caRC2f?7$;(A0{R3@&w(Uf^Fi8U2r8yy#^4Y>p7?&=#{D2V_{ghW`qB<u$^yXu(&@!vtly<_5N$b@)rLIV7$|kL#3uC07(6&iLL~GCP)xAqcrO1<wsIe4+g26PDWaBxkmhcIN9>5=1LE(IFDG)`DeSp&#8}lAeF|N9J|gT<vKsTz*Xu|az<d(*AY*1OwPkK*cQX|@A++{7?Xu6g)dGJd8JeR9~ci4pb-n77esUTo`Dj{LSJ_(xhP4(WCcF3W4U)vd`ZY8GVX!q?3=>ltLTDefv(`hi({q-lS$nZK^-(EPKd`H>y+7@yjMCqO?uvIx<#?4!cN2I@F9{ew3fGzcq+&#)TlrJKZNRvVLGTcWP8uZHVtpvBtB(G4O4WPVkW6Ic`=CvNIyhD2WJ=Q&_ss}s0?lIgV;Lh-N0Gicr>x5euP^P@s!g(a8$(pFVU0>Dig>sj$`k`aM}v(cM|i2_*pblXdS`bYu{D|3=t3gbjl#mMjMAfTSM!w*{+1)Bc<(lQo3-Xty!h*mv4KdN*9ckU#pSKhz(mUMr@ARe!y5FIGOPlPRkC}yl9f|ZFwEv3zWxwqNJaJ!2QJ~g9a`Rl8;Zhy`9?#`5g`+zji`?!@$S5yEVGUxxd92+0C?WO^70mDk{!inq(>uR>0y;#-&6X@a8y^`)0FGqvo?>!Ei$hEQQ&Nve`eA8T@bs+&7=7&q>sRzN?X3nrxIQoSq+qb9EWBW__moNv_H{$`C*;T@S@zHF*}ypHm)<6c*!|Fh_EsEcJA5wq$fJ1ygU@$L*FH=|ZWx2?~8SN%SM?KHs@XNmU3r>Pa4GoRG@R$djHlIcV8$yQyQsr-E$K<*xYI*Eeo9l%(U)8$a?Ei7pt7BxxN(5Qg>btC$>@josVjMC%|DO~h;<6*7$BI3o-hxH{owdPPX8zV5^3A|is04-=*p6La<QDp8%tP`rrF&|eMvK*Z{}voO^xP}=*~7w7bi@$nHaO_xH9XD8|wT%#I-;Sfsz)ag2zQl9O8GM=xe|H108elOztjFyM0JK&D3>jf`a_CFsGT>_(|jr>92Jr&fQeiv_^16?r>2Ceo&CB3VMv0vo?h|vR%b_M_m-Js*Kj81$4f#{(9Qx?z}Ejb+&O2mCi{?Z5vc%m_EV@<zj>aH|ufqG+Jqc;ZhVrWAWPXP`b?CbHgP(^=#cheo4p8)9DK`mn?YE#L3E9t_vvmOtOw)AtA1sUSSzbB-xkaMT-;Hw3Me8$r&T)iM0h4??RL`~rfI6;ZA8Kl5N(V$XsTnbdlFi0#R{{X_@;5C6|Le7SOjg-_XV5`i_Q8!#js44N71Q|I}!StE>s?9GGqruAX4!)<PtbZ8q4V;x*um~c)I6u|2r@E5Krphz&-oMiH=TzJb8@4n$2uw(m9%Msd>y&RERMmlubYQ#nWC6xs1MmDzW4H(ng}{`FH4{$kj+~UCd(&LP`uP#>aiK7Jc`Je5eiLKlJIrhDAy@g{vd(}_Jg%n(H07hliYye7dHo}8bn(>l0<^`lLen>gb}sp0HM(JKumt_Y0U7(x>>|Or(qSc-Q4-tf?~BFG3%>5%eT1WL*W9|OtUwYforSNFXIc9QjmL0)L7#p(dXvdl?!<0*(N9&rHp){9V~~jpIT^0_UikhmR)_~YUz2~G-y=E~#C=WlCj<qpjtn^=JftLY(w)V+RiTkSIq=i-&iA|`wOp#N{OCya(j7U%jApO=iNB@>=}PN^UiPQwRd<8?w-R1rfFX!<a0hK@l3r=9q{O_9)7w?p2|JOm{Yow@U7}J#0i88Ee?LD0&Q5&bkOJKG1W|C5rCaZ3rI%#2-|D&mqlB)423*Fz-oe7SoTt#XPMPEh^uq^oL@K^2S?p-p{T0bO*U#%!RywtA_h*G%N&H~=bgkRvxi5Ym?nUr{UEneH(}*x072g&265EJZ;k5fkR%tpns*ug`D<H=F_x!FqCuBVd3%CRhe1w_dVI^9xViC>CHE&5&gm2U@peR8+m^PX+y!_rtTdIz7MJKIFN(E_0cAkBsP+E>21=-(=Z$`0zifTh1d&rmCCxzJ}D9^Y;k)AW6+;ENrQP^0%P0700nzuHky1NuZ-nCFr5l@(&gT+nckIo@A$IAScGi(MGwnfRG+sZzzWdj&wMcAL>0g-G|8APFPSLHoUtMh}b1f<8K!;3UQ#<wc`wVl}Qk5b5QxDMhVT*&Q}c9S;r_+Y*aK{VJv{}_u%d<_XFFl~_}AvN_~=1;cQ^I|PtZtIHyZ55)EuS^G82$h2S9HD-zGgmkEhI4z2au%N``<>bBg@Pt<?1|E&9!xGWk|OX+f6<<*osn+VJ|i>g|D?^XKJfdjSDgx2zNazkr1&u;Mr6(w(xD;sL$txz(x28u{!$E6GXE0geBk-LWM)2X;4qDvUY}G2KL3#C``4%Z0VUI>y!IUDb6bIu{E9W{$Uf|)428>prR6V75faw^J|$w>_q-Pz-cNP}zU)LDG?87j9&ANzsZm~B*@{@U8a<((mxWSCS6PCj$#~MFoo}H}DF39f6(}LgUzdBMd9d<I|FxWq_^^iL6&vCU5t}|R*6Ul~XS#AG&_aiP8Y4Uzs7Z3cMm8E_X+-hv(@<5XocGXt-e&|lGuqiXuYt`)D{*c53$?8AW~jzl5#iH-&Dr?McISJJn$}6qO#@^*CT#&C@>p7+avdIvP6B!QZpc~-V43VX;;Up~nkI#0dN(8UaBK}}=O72-Xye_Qj=Q_&HkigdwQ?rNUQoWjUf;2!LfpJ;mO~W`I<|5ir3IFA<FUb-u>#U~@St6P3{cGoYXk<FaXgX00On>@6oAC(Jq>e@LVg)C;>JGv<aZ{S0*R=Uv|L&1^AaqDp6Wtv(|)`N!od*aVz2n0wvpnmoOqxZ1Sw({)xY)%9D{l;2R2oKVrY!pu(lu%Phn|K^qw6$Xd*BJQ_h-5z^Ux>1F+|^1Eh<5T1WLNpkCjvIvt^>FIc|RHtc?qC7HKP`UojbZpzhA(yGwWisd}uI$2vF1GxFgU{^`knu#26oKqJ*C?pna2i7_lw3=Sol=RD}-$IHvsoEO%<crsYdN6qO=gZn48W13CQfpO~hF*0F8w$lF?sq8-3z5a(XLGz3s8h87fHaaOq6?`VZKQUwP;3K0NuLQksofM4E5lm6Q?adxNkklW#?Es<)LrdiKBHQS-&;-2&prX!4FHwP6K-jsqNg%j0*VLW90R2km<OYd$t3HNavfwkB(uXu+lE8wIdOp^%RX^phwD@<JKU-n{J1&K1$Dc5nOmD_(AAy<caxVS5jjppxyD*dNt!B;ObMDSHq^MI&~0*H1z{DwcMAY1J_LP}$G06wZ?bCP8+=yC9rj556y7f?nC-G@Nol&PU`1!MMXRok?Xig^UG7C?n(E3)zCb+H;iQsAZ`scA>?D(g3+W=9cooLjqUFH{HP6zxRe3r|hi9pXHdF)=T?;J?Oj2T$!%=s~pjh}v;S(F_L#-UEvf0Wo-z(FvVbO5`=J|M8$*y6OW-sx|WLiSA5ldu>q8I>}0k=wA*e{me!7lI{NqGf0h!0KGC*#IFuodj9Q)Hu9>2S*uY=Q}_IpLA&FwUuZyn##B!jGE4ERUn@v30SDKwk-O+b=^ai(>i(nDd=1Xtytkz~IJCBNw9Pb@mYH*=t5R-4sQV+DE1?aJF&N1v8S1yC}3)Ie}s3*!^goSXB?3m>yenr8HaHqzEE%@d{Q10)RhA+OaItmSOCj+8z^sJdb<T*g)iQvj{AR76Sy}db`9))mE2M2@ph{=&Y2c&)9Twc=DMXLg5F0DS{Zj0eHwn2G>(GIa=wn2|^1cgieFQcrfWnX#5eLGS8(ZxNl>i%9}SDa-@(S;@50lzG7Z}CJ$5I<qXouX~%Hx01qLe?anZc;}Ox-A;)$zSU?7nAW{Ye{w(ZWhUHs8$LYa<NQMGnV}+4vPQD6N)MFk>k9>or4R#uEQqzP$0x#Nc5F39UF;%8VU~vngY!~G|;Rl$no6tW=Jpz9*v%`ylEq$8BSoG!hLtfWx2!4fippz)M3*ctVF;&bjTEKBo<*B;7+Jw#?q>${S0An5lQT?fbAp@kq{s`s<OD_Hy%1BFsJP&Uv^s~Cx$HfS6{u4kx7wgbxBFJnN?bKG;JZ9Ye7g430lT<E7Z4k4AWfvbrnk<LeeKTh3G|)FHz3Uy+d+@M}zlrj^?@D>%0e0M*Hc=QfGvHQok~HRT4)52h7WN}vVO148uUTSMEf0+KD;5#&JZ(Cz<ByP!pB4*l_z?p~)cpDD3p<D)W2liQL1vH$b3mXupa<~=`tUX@MKpxnW$s$>s^FA11h(M;K5!qcQZpCwIKpTsloXQK<B`I>Y9%)CWoxcYhsu+PZuBE%(KCbTc$zT1M8@ytS9H)bpuY^*YU4$oKRAFo=!$shRM^CE<4<fx2&+#B6)tKV-2lb-KKmU7APyd>`=CvLOmbp^FTyA1cx8M9_IhA7C22UFP1ppf;o*0hGJ-(Nvr6X2!1k)-GX=_InQG;y9RQ9Kj(BUX<BI#fWpy2AC>sadu__`@pb9;{oIg>5D?FgkCXx9X<Gn|#tOu1YF}fXZ)gC}!#MMiwU?=ns?ntAK8_u)9cr4CDUe8Nb4FEi=7V=Lle#)W?fSBn9o?*GUyX0?-vij<1st0Jfu{+g@{!o;pY<4_aM_~wyT1G@jvv$#ZzM5$)0T}H{%I&-Jf}@X_GZ*0!>vxy`J5MAC3nU1TR+U<G8i>di35?>N$Mp@8C(53n<aCDz^(Ry}e%4u-q#?`Jk5nblW*I`wHR9xP5`Eb?b!6zlP>i=419@R-xrw{<l2`yx-U83CN=m@eSs#+Iq)syt`7)i+^jr;Fz@JBC*1J|+Jh|ul0U*;dZW2-cECywxgBjSCmC`FbBSG(Spaxhs87(_Oens68_#pN^7T@;<7I(SKDM*^>=c>EfVlH<E!Ym<VbHV-F^-JkplludewJvI!2{g=#y@H`xR)@$=DjU(TP|D}&=y-R*^lZ(?m(ShI3S2k%ANvdYp%rfy?dMW8<Dy7NUfI*_li=&AO55Y&F<_tlQnPz;uBEo0fflyG?q+c`InCB%qJ;+8FoOI5S}};Cu^|=Nw({86B{=#o#ie&b+2F;)DAc%~<YqoouzbGuQQ*pyDEF9KB<z!g;-;$*9s5DB9}IS3NfArTkzFXop2^rT13$NXHPrDv=eX>EVts1wl8Hrrv#_5^ro=JHm9`nHACTGrK3z+o$fc7&w#s<hS-4{B@<r<}X>;RnR}Drkm9U4h;5xq(<wf)uf;~7U@-9ei%f;j{Z{KAK^sAvBcHZEF@uYyzT+Q+FmD6r73Gp{ipd3OIlD=EbP{8qG=f8z-PPgk#3l2Q2YT4YuHya8}Xulemy!kZ2AdP?+a#{=?2iU3x<^Ax54?T?*<}|GgOxA(``;);S#4JMlUV_wh@df|^_Uj%Gy=7j%qDNB2d|hL5wJvNuG#a)#A{U3=eGz--ptVl)tzHxOa7>Na0^3d<NOARU1LkCkr#kLceBf?Hza!FWy#Xd}O1f3F#&b@Gn15JNbs`U_v4Fl%z9gyDBYRmF5KGYL{bJBu)VBJ+Hp7`z<SD}n`iz+AoSC5%EuOU~ks=nXI0173l@zZ`f&R!<ghL~!N$6OErs1$ss}_ddC~k}Nbq_pLmxLT#>zOIiGN%uLf?u4vR?P5aO{$H&>8~LHJZS`M3=)gLuS=6EIbLT`+K{-5muGQMwE${1gfb~!9=NuTc)P;KYBeQrV|Gipi!FIuYh|o)N7*66pBCr@A525cs2iMvZj{3<VWv#A%Jvc<w^HCZGAQ*6xEUCDaa7iZ(hMQ@eCRb54S#NPO#1179HE0U0|ai1g9M5Yiy_^C0Pr8k5OG4|T^EC^2Dx=(0-A46QBx&*?;f7qCQ>OmmI%Yk939DkLO*y$*Gi57r7MLpMb6-iJ>=z|r(SWGV#t`foO_DYp)}NLMWgKwzPBTua;;>z#r9QIEN~!aN9GR7tjOyl@Gx5bB#kT5`4xvY<1ivOI3hm0?ehM&9Ami{ND_%l2Pdxwplb)j4wj=XuI`{5v!0L`9u5qKF827-`kL?dv=Izd21Cd@fA~UBN|cw}e>I3@09Zp5@3mq!fRyX;xzx)6I4?0Eq9pwYk4dm$TI(H$g&SX2$X<AQ7V8D}+Z$sf;nxM#BhWrS*XgTS@iQ%uM{Z;)(|5@jbGMAo_l(Wtv(wfV3P)tu(TAX@=Rv))d?x;aK#5USg?4LYS*vc`R+rm>4pZrZSd?QmGI@);Wh1hzI5%A#?ir$HAsH$TDagUj)iRqa7iDw{Vy7F14(J|a_uO2hggKsg&>NfKt#oX>F<lyhyfqEATG3O(`U!q8Six!{lW@zF1NSkAjWL~GYKj)+oS3ohszD)}9?iP}2Uub=Mzh!hDzyuNON+s`#5jU0>^QL-MqFkp_sq~%`M-_g*vKdEJH(}{WrihO>CV;5{t2X|EcI?krKn=S%9X~*D*u$(=E@NOe<wui@6yfsALk%!V`fj6VOFVFNaKYTyVwo;zikUKCG~nAI479i;v2(o7kBP;kmeAarwIlUdo{<?xw-jhG<u@G5l5d6uV<^&1tgz)65we^Z&3`KOl|<viChpz$BsEdjOop^Y)M@MI63(ZH%Us7R2-H;u$km;=;e(?)~q<xOtXmY!GSf9TJ+G2@TCH2r43mD84(O3YYu4B6drfK84}-CSR<`820L;;WrA0lmmv%Oe57MYDqwK*o*JuGLE#Cam=+Imv<E|}Var!%^4>GuFnqP;^B*RZ|8KAO5WwNa!KctFAN)LU{-EW7DVD>D+}2lvtX)x(s_Q+Rejvb1=xMI}J~D}VdBkIq8$5gArR=E!<p_PKNlX|;4HQSfmTzlm=W?*3w6Me|zs(IEf}GWU{3)2d(x?b>i}=YwNPshdhr6Xb&&3C+W?z6HH59cJBJkEY4rcHUX!(=3OBT4dBfzRJW81emHtaQ$*UA(K>e1}Wgh&_&8xEopzLgMy<JAQ}Y>vjvGvQFG3FxpOq60jO@?hWi9xw)b4j%oAsV~^Ob-OIfl%yj8yGs0S*z=GfT}W$~ovTZYYSii_Dq^xki!2Oq{BWePZwT-->QY*%YnaWL7oE?YXt_EqUfWc5QhpFcOG_J2GSR8b;NZ0vgghK2vJkN4I&sk+7?R+ml@ldJkU&PkS~d+OLH)}>pFj=HUV8keG>j9!M05+9d2!#8-tnBV*yBGA*W};0cJux_DAp}^>lpr%kYR$u^>YecgPllg9#9*#t-e7CMZ)t#)KVZqnor>4OUA*|FbW*b3$EYh1YkdvS_C!JR3-BH;hv;(-gc-6R?uLsm`<yu1fn?Bv_TYN>C@gj0V=z1T`H7XZck+%E=(jr@iO5V<@3N#Zt5xwUr4O~<pRJ+bVc{^*L79a>{g^CZdLm3(-_2<R}!(>b@vEKjfRgljKT=~t_~O~;b@*eC+>q}k2oQ8QwbjJ8p6dv9n;p8K|Btxcin1)9%7qW&LzAg6}Xf{c)P#7jt6YRFV%2ajr7SFRx`30S&#mi8%YWYV(rC07zns&!vpfFb`jP}x|Y!{JyKr;yoiP^)kj5l<){+P%t!G{)Z+)3V*6h>3~t!X)YIYMN(+1VOx5q3SLieU_Ij6cpp<I4KaZl4w3TD!fRc1Fl-K`04F;{$JRjEkMIvO;(Act^J-4bE;NiDvVjWYO*l*g7JnLrsDe^o9mCHIsZZHPmoYQ^HY`^Uxk7C7y|Iq28sm)c~Q?updqG<L*cLe+xWe?AksIrmLGcRyOX4YG+5H=_rHE&&ADy;<n3g`vlpS`ouqGV%I1qCWlD|X<h$1bd8<=m0b;KW{>f8H!whCNhA?qDaJ9;pf9z_n<ApP0y&WF54P`iYUWlioEz!BtwJx#k<#>9VVjWECn=WJyqMR#y}4>(3Iyn(~U^pc@5!%|4e{RN??N;fXvJ|7a|Y{QgR(+An*fj~cy{8+{tFh>fdw5s1l|oy9KuGf7;-tv4`;LaD85g|BmIrVQ%srkbDQlr%m<v#>1zIpP6Z!}J{tb1>p7Nzkn`GJ;=Tr1L109;gheznI0V2q*ZX_iD~p7$Ahfqm{)-8zCZdQ*)WmaIyT`+@pn9BTr>8&R-?$tY71R@ScYk2AO{MvIJRx>*$V$Q!V6D;YPkfk>%YZdZ+dS*`x)38Ex@5c)9K2Ul26BG1f+kN1!;4d22z4c_#DGDF{v(O8K1Lj%|jnZesG7@QQlpgdO*?M%EI|^4)#rjwYrMG~Zz}&p7cwvh;%7F?7FW-hasT$y+?R>j{rVk{eN{TM@_3EjDMPQ}qFu?=;OHmGJACLhkP}4fNn#UR|R?+M)N$ksSyldTrjHZ0$fr;Lf2c7Kx#PO0J4x-7d_Em`|r7e7ghsQvUVbUtfOgtXmBF0fyA#^b+W)ApixH!Bc=?dCy>Si#3T>?^*Pr=o)<fZL@4MJij*T+&;d1+Q4?uX`C}cjo8TwU?<7xpYyMgFK<o^!EAKvBwHnsuZV%q<Sd0wIn9ayT(&qF2!Q5TQ{l6yJ_KQ{=WVQ`)6z{_Z%d|F?5w)@^OUTVM5%1YjHGpsE1z@XT}?~cb8kM8eFU1GQ9%EK*c$NpMukKHn<+#@-o!wQTAaGbTu?hazj-5PZO{``llKlE`Zus))ApSw*6SXdmD7;1)vlu&%r}Oa+<4XN^Q9N61Yc^zvv68p0lkbg`3FK%6lYhJ^3@H9^Ze(X+tt~O18yKVLxw+MgryO67F3%Y4U!bj$|36_!v-`$7>gj$lSVFfY%o&|0^uIVd!}qfGSg^tljs;ev5thfxMx%*N_5UV?cfKCNYE6|ip=>~5QN4B`Hd`n-Q9=2i3Zs;<pJ8!QbL@dD!_<eqLy_g3l1GRhQ<6{6P+b|84Xb(6U<VD4F3rdS0#Kz+W{h65-mSZmqWwztg874l*x>=oe8<53^O)dz|H5>g9&{?_uEBAuM5_#OlJckY;=a!bRdVW>gK4JYP&4RzEJ#S-L!wB`v6?nL@*Sy@s6-nfnv!7&V$~7uN`l`-ub|n_)LZP)i5G6QoyJ%h<6YT!wNWDIn$i!%Z<F{`oR10N_aq^{gENMJ)rnoAoLT9&|;Ef2XIM&dzdI#KoIB5qNcbxR_{uHJNMxz+1PvIieGCP)6%GPOEEMRDr{PtSH~8@$%SJT7g}yHde?IZlo0UqWQ_j<p8@x6WNvf>W;tNv%$yatT<4o(1a<x7GpJ{O`E_W>`e2E$%pqN{nO9aQ<GizSl2Cj&nK&7dSBV^&)&fzADn6UjPzzor^#0H@x+-^}^D`kI1Pkm+34UC=L8|hJ^y`P^1UWCgEquB>T(C|6-rl72*y(BfIOT9nUKbH>mZ1_vtR3J;bbG^-hTjUMFr0er5M|hI5{*%WbLU``oaAlO0r#;MMBV9!@Q>JSZ!^G_LA(k+dA+-45<TSLPVWumY^@`6Vlr-a7qy*5Av^+g8{1ejHXIS#QnDboYYK~Y(q(?PTM<X<x9B~@Vv6cM&0!aEs)d~KB#)Pf`d$i-(Y8l2p{<I6oya_+F4G@72u3?`=Ok1zVyA=Se?mF*9qh-(nSLYTzzWBTi&OeX+ZN9K`f&Z=OWZYO6}pOiK(H1S17A4hiMYqI<K~AGU*M(!Xb+X#t~>A;2)YBl%$mO#2aMkkrwhbz*7Tqj(5-5d&pDkeVcaD~s7yrCOL!4X(ldQFZRB7CIvF?a=1d;TP*wRkJLSlcf57gI67e86z;ReB#yMQ{j>Y3t1po>t6AYv&_h%sb5HmfhSey*5sNaw3s717n0dkk&>tzuEC>2j(Cg>-14gtre60`q3%ig4kZG;Wg3~xpzYXaxKGnsj*uSGT6T<Nl8dP9u^f;c+(Q~9BQx!3P(*48n`S`-a*RAp+KVnm%s+I6Gikkm;T{&EN)(pAH@aXx{e$!`znGp2k#PG1#IO+3fr@Pn4@TFCL6m=y;$AYeMaS?o0xGhR}L7Ivx3pz59iJpCQ_iEXJ6_#0O^KF~XwJ}X^dUQbXAD6)j3JR>`ij!p&{0F5dvH#fj&iHfFc8uR6uX(bu|GaFNR)3uq=cT^N6&k6nS8&U>o_ff&SZ!KJP=t0CANuWBz#t<_x(}>Z?1;%*`D1mWk)RSFTCAV{Ema)bWplorb)5XMqhzz3Ljfg;;C?dfXu;6e>nO$dA9kLj<uGcryd7Dya`AN>8CQ54CUZTAAK2A{Ds9O5%J{bjA2$JUA)FmObY$>4yR;_&~ranIu)CPCfQ2Wj>t-NDsefrYR)PrQQvGaxpyOQhSHb3qqI}0>DbfblSH9@E`z^bW<$%sI3hA*y73}%XJ(hZ<l5)QMopp$PNBKD#=8D1ofq>aHgCr>@pn{lDc;B*bS#v;@@4M~RWk!8S8HC^q>hDPLK&e2hp_wjlSBDTynYcAiROR>iWI_<h`;zV8(WoeFO>39ZYcZF-vj%m!5&FWE@CDiMA?+W|B5a9*}%iCz|#p`xY2~MQu$LduH0N8{{4tJLI3gq&DBb`v+cS=$NV2W}=bhrMBH?EU8<X|%;rMSOC@{QtZ=UKoVn&)3e<!9i2BxLbg$<X&0Rxw&qZ^CQBX7W55n-5i3d(*?FZLdt=2fl=F_%8M_5LF_TZ32IVN#BMKBk)$BC=FcliT3ghgi+ZTj%(v1WH}dDKFJyb8eS(twmf9TE<rK$;P3>e@LC1|N(#U4*5hu2NYG0rMR74=jC-!uM?byso`Z(q?wb9?qmY;&1wGLIk=;;LsMi#FJBPjr>E5{0n^hhrQha)(dj9&=>A-z1RB2vt`)vbKlj&b8D&=UYAh>PD*^Uyr8$7TCBaR5Rm+*yNv*cTZiLg#S(Hl&jS`?xVh43oJb*bhwdB*6{^0b7=6nItlp4ri{8Q3L%Tnj`)^Hhnc2xkUpW#0!6vF!qtyKC2(#Y@j0i(Jv|D%<;IW8N;~Fyxcs4Fd4BUTTraGNzfDorwLR)jZH2ln6%Mz7kuEu?e7`N;<vv(Nd3DK&Ox`t7Cao8i@QIogV*%%M{G!CtJ^GCBYZroN$I}#>uQu{nePl9#9o=z$i+0w*=NusZyUV&(tW{>?R32tc5mUPr9m6G)nzJvJY0*Nq~m$EQ$|Y^Rd#Uyr1NrOdVR)64eYkV1R)*c|h_!&n2N#^{{)@d-a?19Llf=LW-i3l?_IaWH2KFf%E;eQU|hfFN&g<hJU|%e2x)NdsB#*ZcvD-sTx(TW58KOjui{Ng-=y3t02+UO=$l1kK1{nLDMq-MGQkMm=Ce|JM(ZMt#~#>8joNneh`b?F7Nv|@d<|+3Xmj&b4Y}p2)eMd^CxD%N?a~46N|H<{#fhl`9)r$g*4St3Xc>x1XQFmKjD_-#_tOSTQO{;w_vNzm%uC_*AN}E)S0~jd9lM1Cb8xYFujRxSA4uF1?r8C;?Rh4=wyu<5`=LO4anbqBUodu3J|W!K%)>H9CPp%x)C4^p%f@eB|19gN7MA745}s5E#*KZ@((G+AXG7K-GgGPWzBj8&{MM!_FAum&pU_4OJ(ydYpOp@ta1A@{ilwxx0Kp(5b$W>SX#4{DiB!k=8q}=T2%&6xjfP130MMG?y0}rn3)Bcx($JCMJg_*jM_KaZWdge!Ut%Xon>RoOFg$e|6BA-7CXv_zv(f0t~REW>wVgdOP39~qg!Dj(8mDC{v98=3MnRoOrswu7+<-41elJM)ff5B%Uc5q#S8X=3k0UTA}xluCVRzwoW>on0LB!6MPOm5OF-h-;-%I+!$0hEyDwuc+uOc0>z#RqKe#(;#Mc$Us*deUN?|U_*r7sLM%ZVP)by1u&AS?Vx4y8JEuKxRpYdllJ(ttHLk)}Vq8tTk5{Yrfh}umpN=(`#4CE77J9LV)c`UxmRtD9fds;;n)~-t)Jx)S{7zRX?l}oF+)qyOFN!_p9tb#z8{@;_Q&=t;L_9uqm`fcC~j=8OqgmqA1uDao4$f{A#EFSB;Q0Ie5809|Rqoh+fm!VG>ufN0+%#~6{2GaRiC~%*GUB!O$9qD?o5dh)_#vLnz|7}K>3fTSqWcaTDsDmX+3uO#1-EKtiDY^<@I8ogmpTIuAbK-$!6jPQ?SU$6hk}VfQH8}09R)G(ZCsJW3UXqBiI^W?8vd-(>NA;kC99Slnzpu&d*9I(xUYRhILGr29eq<6LXV*>cVNYQu4|3-oT!$1JTWVp5oW~-JUu;DT6w;;@VW_ZzDFbEHaN7~Uc87<Hadupyt3i#D?x(`@tf)Sw@fD$M5`4nw!S95-53+d=1Zjqb9^zy*2U`RjSItcl#S+%lRA5r>WCFOvaD6s-cxSH~v*Q$?0iak+O=+YTFS`*Qc}-=&-EsEaWa%ZWvm}KElZJ}$Nb}9o^Yh{2j>W$tNE>yG0o9g~83Dk;U6^J0OVc$)G@r_96hk%Tk-^2SDA)CofObZqvV`<R!GZTz#|y36Zd;=kb7EM1%19tJ{39T@*dW)YTU!V{$R!zDjw+eQOa7dK?PnlH4yVXJi(@KFErBtL)7>QfVC|KPY7qMV%h${+n=lLXosDhRMCgIz4NmB`!}ub~O$z}N)|;lmiCW<oymqg*S75*lOzi_2w~R4D1t1%=lr!n$cIvHiS#V{6YlAx`2c$e25O`7JP(L+rr|#%3LI;o<@YlTvCsvzW{Pn+2C4cdk4fD%Q!e1eaTTouByMdD}eo_#F>HWzjNYbCsVySCn6Ep+S84p@J8bPy${w_Q{NLo@(=UV4L2d(Mtf(fXrZ;EkK;kc*ja-+y+XbMCcLpu?Hy3fX95gCamwrJd?NHq?J(Z0eG7fL6W;{h61LP7iH#=L=t0!tCsEgG%84QTJL8*P9N*iQjBevL7!-l*pWjXwAx^hRtFt<6~$uPo0*N)lD@sO(1!FSsy79x#GL+{8l#FmUtB=_@M&4YDF(*+6XkN*v%#Q-zZ2>9T<w$*dXvR?|DvsJ`=0W?ZPi74|;YGTg7i5(2)bq^R3F%7+Jf4u;NOtER!^O`@)@EMitaS2}=&tY#ucA^`Jpc%;(~kBF}d!FSdanoY9>Jo4q$XjACk=E!kZmblWp6ycuHCR^GqU__IEIfO$GH2Vocrh|?13rJ200P7-SSn~aqE#(*)j>_^Bsf?@m@IY;|rh4t<8FO6YfOGgq&+g2Cg&aaeHf!`5gTWop>I9lpCI9-!_gCTtwgs}<t;%Emg8h*Y*a|l?9pTJK@_GP~{C(TY3jGtx*@aDc+U(hXvQYZbUHglsyL<@Rf_r#payBW31r5B5{UEiv%QbW)5ipAE{tb(_C7&hAK<vQaw;^Ddo)GrUf*q1c@dRT|bkU!h(6vK_K1*kgPl4?W2?fq~@o&5r4JJJWJDjsSG%$T32WhBVHUwHhZc8blkBIoA=6=ta_pzs_|DBXjg&?y#BHEiBF&~4lpgcB1(=L%#gFJ1TyT2QAL41t}mxUsZ@JG0mj09TT3_ZS03yS#YX_k7~pOzJx=8<5DcjI+B=<57H;Qh?0Xly;p{S)xX3v?T@$+QXWZA@2Jjl^}(7!>1na{5N{D}5!F2*^+Lg-=XpzPxR1dKg5ZCp7<hZ>NS!+t^%%P7<T?)M4y$pb-7yOEENUp$(@nVA;eLyholZ<rgM~=HP1rNu~>|G%Z76z1p<r+BeFn9=TM05w74Qu`M8L0EIOLkErhnF4V#R#rY*buz>dyz$BF4=b-56%Zud#<eZmZND}-76MTb7s>MwHv`EG|==z45JvL6MHbRZtLU;|)5OIV;`$m)iOW1J9K%7#nLSyH5nSRntNVNlfQICL9HxMP)8D~wnnE>);8M^Ci*j@k5bPzh~*$MgQ@31bf`4+9!Fmlnb?eGMM$8E!RHaFXFP;_NG{Syh{Rd35EU}&co1rr@9bLp)D;Q42S+>3WGbE)Edzob(gZk{#92+@qb?-QEL2`hqzDC}H$av{%ze8zX3%b-wp)-2jQxF4W0a*bI{BM8o49Ychl_fI(YC;S6sEuK5-wU6|;1N<)$+{8q1E~w4Q4nDsBUlG0jTc?0l6}m!_i&qd>mB~zKL?QK3mOLJ_SJatwn4YDQY%E~+`BA)N3u=Xt$3!y3`gz>}!&9Pv^Irg6KeBd|#=$!I`Ntynu^!r;LO|CA*}W`4>uKiE^6VIWz|963l9Q}(k>4iEYF3Udt7v{e2eWeM0C?(EpTqW$ql<0?Yxz8u#Le2L=+@=b171kl08MNE$(L;xYP3`2RG|*kUnCdplUEQe=@U(LlYGYV15_g`xkAlSp{Xc9iT%>O3-2kr*}t}};7=6!F3Xu;R~bXK52OasBJO#Vz}^q|+b~9geT-xsawE3p!>{+JgfOBmZh6+I**+6{^fi~SgCLl;7|-~zAwUxYNXy@iWY9rCDT`H$L#)W<jrkHeIJti*u0e|*ymZL~-^cYyr8n)Jowx*Q<X78nXyftZ0g*o)rN*FQ*#*vzKMHly|J(v6Swux58{#rr(=nS#>kcY{Lnc{Rx?K-S5C@*%*mp+|Rm%U~ilT%|^{*QZG6m6}Mnv>SR}SICFyx#z$vS`?kZK(RJ9OtXLZgh@EQBO!avG`st&AOR9;faJd?3M#THb|Ck^zcrG{K!n^B6jM{znh6F^&8|NuO>6{)(5SgAo9CcAN_^w=Vp40UXVBjh!O6W0w1^xHzOH?rJ`&WrKpcr^+~%5?(S3fgzm=rIE29U7_tjo32dQBMKz@pM#|7-a~d^;|hrD0)HcfvYyzb9erbOKPM6a(SNKS7KY29d7&cqshMqdx})BG@`oNnX908O(G(+)RBEK7=Fl-EAy{^9r^v$Mkx@hNr(gne4wGO1)O=R8cFq`NM|2E${Z}>L)y-ET%LjnlX8a+L-OoJw5?oQ*cfu=TdLkziWitYCUd<|1*;F+TGmdu*R6i5`tUvNfwNbJhIUm_RJqh&&?FJVllsYNY0}Ak$be*O+Cp)O~5do-RYOnjhLZ4kRPE9d&E$fjRc6vec6bY1p1n)8rsa1wBP_wiJpm(mpRaig%{Kun|xPD0aZdVf;ma%^exLRYrI_=g`$1Rj#q|R*9eMNT0Ue}0uw1W2<5-j76V4Y~B4euHd5Zzyb8#y0_q#$SA46U+&%3_v~!KjSmA-E-J5e>kxE6r51hhnq@PL7d4a_Yi`@Pihi12xZWUW#!cfX?9+G8j6oW?zJX?`2Mpfk<>fS-U<6hG_^S*M_Y_NJr=KxV~msWJZ%2aww9|piNUwhvb+PXD+13VC<>hf8_l|*->}jqfx8>+*EfoO$?;ytE{$5_NO;Tyefpj?g$~-w;x9YhMF~G)p#w}&wj;};a}etPI<&YO8U0llzU}=>nN2FR<nuytb)xZU$j%%Ptuw}JE9uiPb#B$9F|RUmt$_8+8(jFueu|*7*LT@^%Q}JusJIq#{gqS8@gg+8po?NWV*YHVa*h#MN6A<I0Gz2N_JteD~)ZgO^HmjwOh*L)2yMs4B5*|-|q|JJAO(>*~=XNOezQk0Z(WF-K|uTbLKc`Hn>WXC^}w+`W<NrTsPq-eI#7kZj5HWC7|T)l10nlnsWA@e?($y5@9A8Yc$q{ddJh;PvDdzABMi?UoY=AQN9VT<{8?|8t2bcEZTA2i@dE7ej=)f;nw1O$xuPD{GQSDOb3_@wDhbSKT0VF4-1GE0i|X=ocan#`0@4%c^N^9A(B;8fcOW2x%>r19enp!)V79wW};rQh)X{3n3gzf4PN}-w9u8o3&3QGD;Hl;h{L{=6efg<=tYZIN35Zq)B%&%p~c>MzUjM`Xy(iuhFmI<M~0{9gJKOWbXe*P_|Ws^FU@9q?juJ$yPKSN`{(Bq@Da~z!~4lFA|o}AHLgyB@0Zp3=TgZ;i9P50=b&q-a)LcevbN-yk~@|=J^2IT_5;?*7ID~ye<@HjTG0Cx%*-yszv`)>9d#=KL1$l694A=UkOBTw!t8#~OV4z2>W+E|OCMtoRExaZs}jPfwBpqG<!v{mq_0YnfF<}ta8!$nvgNO2)rdxN=3@9f17HJfO=w-4>Qx(mEmLqG%`gAxK5a&B*?Xpq&Bg-?UW`N=bZltn#5lmIqc;PAoL(tdZQnvO0OIR3CqcY>m0rS*beYk8*ECl{u4zo*AoD*@A3c&Bu5AD3?PlK7yB%=|jScTr;^#M{13lQ0YQD-y0w4|@Ond`NsS^D|$7)XjE(659K9W{XMMmj4IDBF{p#(s%F9`=JVJFH56A)Fat>{)SzP-!I2hvZRoRS9nV$M2YQ5^qh)T33fmE&i5{MF45&O7qN`OS70EFs$Z{sU<2uKRN4%5b*v*%aa7FggUb@7`jh&;pvArdsa=euPY|Q?!&~G^wAwJ}oV`Q^e5Qxeo+irtpd63;RFNkQed9kRvV?H3g5biv%r}*g&Iqz;IJhlHPUU!6e487J-<IW9^puA}Y<?^#L#Y(|2d`$WzRGPfqr`$f|vmlpSoePvrvJDC7Dm`!xz7aR4%xgfL~qThJRTD{NVaEpd*Ml3Qop*Z+?r{<oSeG3znEM@c}b0N0jmy(@y4js|o+5tSM*fjAE}%>kQ(jH%4X%oOX=6D^`!f?C7ujZP6qn^9k8dt`4xU(?$S7I0yC-YF+QPu8SDqalA&{T2-BC`6#^oE54Tw(zW{&HrA%rt}|{xGhnMCXo}xgNH1{MvTv!x|=|3vOj~Ey0GNRZzw7cg=sJAj=lc@`FrqY^<!snj$e%iAScuq0!r|VDJ#G%sSWdImQ@k6Z!bDimM=A@wh^lXk!5IQMMOl2#XdUKe3R=c3K)t45PJf=0^tIV?zLf3u~FH(TjOuo=x{LU6kUJ2b-w7JfWo0MBt8)&ZUg2!bRZyFn!sgwoaBdRAYED^4oI&Jxe*r)Yk};-ya50(7@~!#z_0?N4TTb5S}kg{OkSp?)1iRqKs*eQ37^99P!s}88zRv}p~d|+<#u$+{q1;xMne3(we;llb#4Fdo7+ZC-fqgxIit&U?U@^<ze{e;w|(s@_iC%GGaaYqvhy!{dg4fg+-IA-+>h*>zV0$T(baQT`?jrJbKb_vFqOL-d#B0XF55R}zpQQdx7=4|xXmqX$g23bi<tlEEApwVt;ElUD|Z=gmTSzcH%rx-w-smhRPq_F-^O|*(TR|lh)7LlfIo)E;JF~GW@31wkzdb?RonDRR4!ZU6E&AwsG$ZcH7n!eq;nEV8IW;I!^oa0XXY~*{1_U4fDTZ5Aw>uopqgc*MifALyF@x|MxqgX3{gl(NG2(P>N-?bZ_U2@nFuU45-4~`5V4{D&*}Tl%j%k{Z*yzao7?Jlb)D|tz5#+zLQ*&uOQsuJ5;VFAO}?O70M!}iRyQKmC^uP%3Iw8AmW`>USk-8$Nk)054>ORU%21LezE-<8t@h)Y#V7jBcsyRrpT+NyNw(Hf%U!9pR6`~~c^VlWnFt;k4c1uIOo@9uRxPgGxwoyegD3_1$he$FnU>K25CHU{$&9xeN|uPXJNFRk8XdFs?pp&x^fMM%ZtCtkJJFkS%<tL!-s-shJFGfKTf63s9lC#;o!for=Ek@{dw09-_PcS`IXeqM8C_n8M!pR7;h`A`SxZvs01-{oXS!I;dTuEOD->27s8G<*)C8N%RxV`O_}X1AwbZW*QIez+wZ4@4%uP#;MlIKzc$BI1no9N3#AF{&@k)lZddg^cQkg~|)%^K<aH9(wUC8QzlP(#YHXoDb=W|hNGa9;<Qk_#~VKKv0d_JqOZ-gx@Qd+2mQJ4!94~`lw02vih(uH?<lE%^#6A?<w(gg>SS}B@0fdzlVpU<ZQvsfgN1e2O2Nk)Ny-~s`8>OpQcZ@_3Y(!2>DpvDu>TWcl4!G?h>>B2@!t<gk+Vxb;1n;bxJ7)XYJv@m+SQxs^KxF}$N<v}<!V8^7af&z)+A{ya{NGK&9i;oEjr4|NJ;&m(|pm<mVGdW?u5hfQC7bx=4LC|aB!TBg<;Lt?Sw1#l32uorDgS}5))I_4-c|mhSRy+nq!w_~RQ?!FX=%EhvuCMaHChmd?r<%>!8f#84H@jxj<h16?0rI%)41ME1Z-3m!n^)UDa8@&uTbqM{;Y@)OiLcuY4WQ4*eUdx!lN<>`NB+)c%yiBwo_w_8vy~UPO9%SJXU7zc9jAd?whmtoN4a@xray3OZ#K=vXuvpjbf{~^=FN#_{;+p8$8B;rt$4DbA9Cr@*1^2mj+x^eYIWS0qNzVLJaRakg#q<vHS-sLF)%P5Fdh&wbSW$@z02=GPslmCV#ROMh6btA=}dGkJc;a}?`YdTJ3U)wf)*7MHxNuvKs31cVpv>q7j#D}(xIb-#fAF;ITjNW7X=J-Dk>-@I298ToX&!Z2@ZvV3rbutI1s^7QLz&ej>>`J(UOTE2TJFHSECprJj(<^Lcp0YB$!t~f&`VlODL4_L@I=D!Qv;e@Lgc6iNy#Whvg-Bcrajr@o<q61vV@!8Ym(_4E!y45{Lve`dEuZfdiEl&tstAV7(Pj$LAtHzo|1f*K2@tVS(<LtubuX!qI9FDOf40p+lh-27{4NBoc3nOd^q*UWm)6&Ga<VLQ2NO0ehOVkfIyuk|LT$_<`>-Jq?lcL?Iy_5^j;CrvV^j)S*7sdm)}@LgGoWP!Vt?7`a#}A|#tk$$K4=NXH1J;&KUzETtrTn2><hdO`>qOU(oJz@mX-7a0c0LPE(Z8OE_v7zc(!0m!(BP(XAbItxS5fmoOh1q92)E;^W!5|)u6umNG@(!wr8MAj3z7(E7)>4Ui=W3P9NpFR3&GQ);R88Ln<%UM4ame-!8u5QUP7q7BinvOY^w=mv-4eI|74${Lj=fS}_pt=YpqH|N-K?KD?VtFl!*Jdq|1+`IYZ5}vy@E!&tLp*PlFb~P2gq38xlF{=RDTSz6SQb)ANl8X+ri{cuA@$&a0|yI(fh=8kl1RXZhe9BrM6J(9=#4_E5gvyKLL?H29*GEqrKGg5tkHt|1If>3<U~o$HrTPA=~A{Ce$dO;vi13Bl%mwur$UJVUx-G=v;2HMA7_g{-6jT&jMdMy44V%F0bvg^1>(pkGuhxsKmv(eYP9kj)iPSE!$O%*#fJw6$@7db20l(kD7zEX$>>92LQpQF7LgE(NNB->*kt)GYDq1N<FRn4+^ncj04WAIu(GmNR8*D<1xCT*1f&^Nr^$zg*}I@pWMmq}$ezZGO!`Xc!dGoAbe<(sW~0j(I@B~_Ex7P9sfA-T66Qg2Q165IaIF<mBo+>!krNTj%B71>d}N9U`8VJtSR^f%->Bm$2Vj=6%trb2NIc$2XXH}-0n=k>#~#BZJ@!V=l%)%8Y*T!~@YMRKC6O<sL76U(riY!br)#OY?Dk#0i84WP5G_$=lR5z8X-rm4PeWp|NS4Y6=rMUPkoQ=MMn;5*%E{~Eko*+}C5^6@l`QKs@<v83pB<QwSso>+2BQxO4JvCjSg}kV(7FH#q5opXQdtI$<z}^Z+np|P`MtAwAKR)rZ?2tsc2j(3jM&_=*)@7PhuAm0anp7!oww^IFEg&T#FqRk7qy{w!%kgB=4ZXK@jLBx>rL6yp(3)cOZMID?fh&{*Pm{a)f;P5c8%;@Q{Hr~S@E%Zv3>1I<;Kt7n)BE9HtbYq^>5uz=2TR5{o1<yzsqe7^|RaIZbMve>YU5j^wquoH-BuZuIg6X*7}>Zow~)Q-T1rsn9Lm6^}6rBL&RUzZ|>YGy7#{BI_=%%_Ll0(tLyu&cl~`aT^qWi+qP-W^?UMSCVO4h&*aA5+<#HGAK$TEOKoiUi<qt(FW2l$EXG7e3TVLzp)P-0hwIDV=*x?)@p3wLM%Q$@{GaZ8+jhEZ?d{)om($UkJLG=v?bf<IyUo-@=bUrt?_9%Vx9<229k#~WGV>GFCAwqlm!o@A$Gh+GI8R4McW4K@hr>NKi>9d^93c-iV}u1ZJMVX|V)wh(WM9s?`)l*+vTHZ9@+N0)YwTRNSKl{RTbZ|={jnSR>#Ebw$JNH%c%8l5Z*$C4Mn>1+NzCWygm8v1^c!iix^<zcp6t?fGD7iqPzZHHmyRNAxGe9((#^lQJ89ehs_OpTw=uH&j$`{$Wo70we5kS%@#V^L>bbJAH44Y=EnPC)&(_k{9kO<RZLPCgPS{umqlF-Yv6vXcjMh_Y;&|**W1h_gm;tCXbt}D$2mk;e08?@pAR3TIL_&!;4x>B_KSbk85y;PjqW~?Gsdy5?Aj}wpfB^(%fMh^|1O!_F4fw)>#+tzqdPoOx-q@KFq{Yz|r*wuAwzId!L(riMn<Q@Jtzdx4LZ{w~uXoqW=r4$r{huSy6eu_WY(lcUdW1sQ=tRxT9P<J?gr}8<F#3W~NQ!bMAl&eY9~)pxVinfgj3jaA*ofyn7VqQ)0OQh+v5VARN_HY3JTS-Q9cQD2P%O7JUlvpk|M{lxHCEHE8xL$oo12jl_cZ8bF8-4cPh5+}nVKlY$p*S<zDj-na$@od5<phH?)5Gmf_2_V7%Ky<)xiRYs|va7FYFx=6bTSRX7YM(WBRHAxgfW{3Cmr>9uXEd(bCCiCOrv*3vwHFQ(8scbn1Q1r29o5GQ@s#LEgI(I|9Do{}{?+P|!TuJ%jWagWT0V8w{DC-!M?|!Kf7SC`0VdIN)aFpR;430Y;1%D(Fg*mN%X8WcNJVitkIHU(ABW6-Y?Dy1OqaMGq}$Ya&O(AfrV5+L5%UCww9Hb&4CNAh@9fK$WW=lKtjR{ML#FpH_BykWtd6x-3!qe^~i++Dk+Yi9lO77^H}^t`oDB^2O}LRNDhU1qc>yNhdincn}+*0X`KtlaA2AJFE-bH!4J=^G*d6=p<n6+YMfP-Q*&6p+Fh(;MMpSebJMh%hABOwiA~%bN?pH_|`26{Dl?gRo7rY3X997cV+=(i8palrHb{+vwaS9kCnCwECKrq9|L`-z&DUkupDSrxf&+xQT}1!ejiqXJXYQ*(*foXFu({oPW3olh2>U24xE0sW}>XtEHZ!))PX)V5JiENSd_Le51OXBwK;bDYCusqR;H7~C<sa-j~-t$&q7*7rU;R8NWhE(?+0d&i}5Wb3C_~p;vX@jNP&~Zue$Yvck$JpPR^k*pw>(Kt4o?x8NsHylqFeGt6>Ok66F=oG?;}OoU{Q!;<cs28P6}t#eBquBTd*4mL&b|MB(jvWAmU|zuSv>J{ZBG`--4RHSgthN7FmWJ`;y`VZJyL%7_@X7#x;X57K?c1vIP=NaB~ki@p(k^CWkD%8oW@g<zLf?I7D)Pw_!%5fk24qm9dV!0M&5TB!?IeKtRlYL;11YCiI<u7;s`gNZGLXri!}Ljz*~!W;nz6H4YmZ3lBo!)kWUiL!x&YgUlme}!QwQLVUQXJ}%+3GwugZK638($E3nY$p1?k-=#M@)3TqMNQ(Vg@On%iFiwFx<h~Ndk~|@G)DlpF_|l%l^s>_he0B-NJga6jY=Q}XCFXq)WX2)L%vAN8@9u%P_3&D|2-W3$PMp9HU7j&G{IYWXc8)N(q~ie<sr?}y}R~gU)<|~Cdi2+Eq?0#tm=FD<fuEKFVCHNCNz;62Q9ZU;7&}_HNoj+_!3X^`M&LDg-1aDdaBzTn#Lqg{-zA7c-HW}C`Bbv)9Q>VL+uC1)?A{{gaqjQ6Sws(j(w4d0E43Yu}fc{3#cRbSmDtsx0Q_vGw+lDONRD;!to{~KuKCQk5oEoI0|X9RQ`V5Qfzbn!~O(s{@f)N<|wX)m$kcmHpv0ThUA)ZP;lWu@xAF;>D=gZWf4macMxv92U#hF=#TXa=)?v1yge;D%>4{|nab^#9WeF|9B2f4wP=yP?e1HN*<sseX4!)RuFMFlG#IW<(itnq^&7vKJ?U@rS}y@OPJAVl>GcY|p2XX1Q;K7?_DrlwP$H2MbpD6Kz8hRJ94Q<J1o{6YzZPIf#IfJ<j7ETxYj*P%3Gf6<!6V%waph2o4_&n*&g4CKSpE(O_l2>lsWCy)Ke^<aT4QP@X9#SGJYfNa#ptjcQp8QDM#<g(06m{t!(l*2D$z<SbcbABmUzkL-V$x<Nx%x#|8tD8?g+ok&H`Debg{D5yTS+9c-tT~A+cwfxXq7oKp9z~_(~?G?Wi0`5=yp{Q6sU3<b)iHhfSIWa0<qP+0YLQjLIZ;wjj=n;R+H#;_4tl?)Io2@73p5B*v^F^^t{t8+@tXlzldoX2urYVw&M1aunA)`e#Hrk<oETl?jR2RL-vY03=NtLgbIkO}Zh?;>2<WehA5;rf_{Epyk_0gh#RIrB9VZ!U|BJW2rw!W#=_X9z>Qp8O+rFD;r-iM>KW;)o?$Dgnwq&PVUOV^A^nsd)Trm!Hb*ftxmj3l0DGbCX*x$2W$A{8aTKT5Y;%BYFIcgtzC9RMj_lrFqBjWcy*&oX1_(!+Lb%6=z4pH>AJoTGp>|t+2Nso`!|YY@{cn~f;xmoqbTa|Zqu_dXS}v3-8Jm8gT287Jt^erL&(tLaGin1CUMmE^eW0pd}A+VT1oJ=z$6)FaK=a~VZsOmM?O>g3wRXdL?60+jUa2{3xEcUk_=Rd8@OUCyou1I$o6pLitZ$rCPKy5(ZCLPYqFJlHrUf<-(b!7&-knPwv5B3eZAIHv4T*svn!DRZ(xly9(-vMUsm;6G98IeghTm$lov=`T%%mDfSOo@hBW2At{Du(3S2im@_*{ZPqZ29=z@1_YSW{-y|B~x&*kEUfCKgT(yUcwAUYJ^NS=BMvG$_J2!NgKTEW<rvHBoB%z{rgSs<2KNTUF$!&zQdheM5PvtG7K=pz3~e*m%|Z#q3MwG9&Pox&6w8d7N9wyy+4EBeFPR3bnV`M#n&3mT_m3rC(P8-&%^U;0a#E32dPC*Zt+-QBQdK}(iN$OInD57dDHirkORBoSo177qQ3soe=7st*6H<55T4r*@mGv5$L&b(?(C&|2ais_KA|_e8tKH9I2|4+FudTm*Td*MYFv^5bKKbw5-CZ%|^3NI+p#ZZY<a<z5D)93D`3e@2u`*d|td*)O65SV6TUVmgQY6;WI8et+AQ_nS5VF!tU<O|EP}$mtF#<FCu)j+ORg2rC*p%{AAr-W2{asL-|$YUV@<u(6xQpWe`t`~ijm>;pm0Ej~bkV8850v;VWepIcPRq9}?JF5Q#3z*Z}!IX}v97)%Q6n_-P7CgS9zMYP%|F5!}G&*WN&XX-`Q?#lJemmaEB(QZ2@#DKW<i&l(^jfQL+y`-W3?UriC7UEAY^nKK&bj@K}z5E=cMxxHLg!273U(b+UwX!Q8#zDon)tyd?18ESX<Df!&cs24DlxeVE12u$QT+qa_nOM#zA?CI~;4Y{K=8af097v3NNCX#lrA4r3XRr-p2DCC{7j2E9UpmEqP6CkuJx5jGS|OJ~Xuut_+(*%pp&71HC0OSnZ?}C?q&e6e+$TM4i`Kb)qB*a42O_~((FqP47iYVvvo6dW?d6HcQ#dp3+lnmHqvMXOqPD4^3H`{{3nO?yvQ<P(`lfLZTSSZQq>4xLiE!!x_%YR4^UU&0Uyw0Sy3Hq0f;YlJKPAhdQb6k5LY8z$8%XHr1XClqn8&Ne`?yt2Wg0B9*7Qn`7^(rBQ^wsd5JhXBJnMrsb$~ad#1x6})-}N3K$-5KsRijpSzF_~o^*FvPOy8J-gRV0H|hH(gi8kK{5F5t_wW}Hln~GnLnXi%QFnx@GT9I>80gI;n+hZ!=q|}WEV6U=iqm{I+C*bXK|vM9yP~#7%|O>krci`K)o^QGd(g{aBCiv4%&=OTyCvyJMLG5tb?>N)syL#9)AED^Tv;|gcxn(4LD$LEX{9RI3)QTS2ctkt(TqR+l4E}FtVk!+vsKX4oFg<DJmUFRgt}7Cqa!LmRS}0V*SSSD@^qDU9Ru}df(A9PIE3l60Wp_7=t@*#zK<`CG3I%@dXea8f+;k#mgkB*)6O&(fBY$l#dF$_`<XGns{RDoodL@R0t;~j!0uO;$8*vZ-0R>VntU);3Xb7+z*KVpLA;~wU^{8<cs@zLMC5<!>CoU5&_3adGd_x(D^_F+WI&ROSmp%8v@2COn1l>{ixzO!rAOs|Z(t+X{Pp?;q*KLmLKhz{K0LJxxsy`A@@$6#1XJkTsXn&39*jZmo**m|cS?LRqEf_2XOYsS=UA|;ibS|oGyF`;gaRNLAG4{x(IG(9^}@S&a(<Yl4c}j|fx^>UBsD}-7hpEG?V7x(4kQOW!Nz32^+cP!*jQ4P6T>+fT~P>RVLC+jzL?F@jFQ^%8(}(f9|pPi=XO<yR~YA!K*5w9E~Je_CDs#o;$aK$v}ms%Nt+!kotM(p1*DAo)n*vngJ&}p_TcC4lP|VYmr4L-?2}+_8=5Jpe~BX!@+nCAq?Ns%4?7MRgybRZRK#i*_|59=;eiXt>@cBgLAt;a)SB1FW+&gzvUet*4uwR20lV(0bz_duvc&GVi3OE1?-;aTQqHWhhs=b%xy2DxE(#;(o8{Wu?%M9NrHSc3o<7}FN8R+cdElcfPn~K=BuE>*)1c2RpDvwT8rstxS!m>FiIs)bS&)$jl_^WW%@VUZL!+Arme{=kJ~^IrbT?;|#&y=Ti%#T(DPC0{ppsVMmsJF&3#k*(+1lriK(;l&4WYkRdu(EE&T|3nX)XteiN34fp7dR6t5V^f;!f55>kWCiF7V9AqQW6)avQ1Yed9a1Xn0a$o~i9-{2ooUf(>~*-D|cMkPq!J$?b7vAL^lvr=>@CLoHJ2PLFZWC0wvdIFWg9#dkI!N>)rHUiLpJ*U}v?r!_~$&_sYB(YMjQdJMYCPuX#PvnEPhv%QZm!>|%t1iUdL#u6CvP`z4=YV7IhW5@9MV$|dGzi!cRdXPZfQ!5|S{5aJz&(pRs1&!%k{?&TOuii=#_5H~ebrlqsQ#Bj2Rh>!bG23}_4|zLw$L-X7yRCb19&Sj`=oP<goD?i4*v7vToo~;y({knYA>|qKUrniR=;^&kPrF#8z9h{+3__>aBS;^9ne>0_dsAv88|Urrv*N70B&SFvb#g$wq`*y|Iy$MOu4&<!3p!nQK~9e6R;z$r#FQ`nb@>dMu*?=bwRx17e+2=}$s&meT1W&hBQLlusxQLW@jMs664*`-oPMhva;hmc&hxE<RD`8cwus~_EE?TB$TfA+UTBZ>N@62d60oEI0x36XtT_}2*AlOf^8dJp5K05aiPM~b6A;Cr!e|0PVXx=0pGs|L_}Ke%VF4)sI;byFz^6JVopqHVRfa^iYEG<6(PEGavO1gYqADo<^pv<kD1RrY--MHy95or;TMechwUU9la3ipQGzwbtP%lIP4_a5{h`0d5B8GaL*HpgUbsf(pgkyt$0*4A-bf6VJ+zh>`^t@x~no9fKC0;SiLz=M@f2NK*x+REee;hK*tzXnbT#CjXtV=nV%7>lDG`?qf@;R!1$Jf8JuAJyp->B1ysw0JoKP|(q^0S845{vK`&_Cn11loP+Wg%DGYv(X)pD~+oi;ouYxuq?nQISuP9AKjeWt`kY-sd<{vTa@_EP5U+C~ne6gK<r;<gC*jIAn5hw;AHw6z6_0gHePd%wxpNrlxfO{<bq&`k7dYr2jT-d3eaaCZ8}6n`^OPA8>bx&eNe=eW&!7oLK;NCIN#5d=Ig?@9a^|pym*kZGM9$<W)-e*vq|GV8Z%z72>(g20TW3%OQ3{)@-GvJ7N%giVfdaA5!SQH!HIG8UfzD1JW+bbBArZpp4EK=<g~nIH8KTkxQV8Trn|>i%;vX8-8q$xTZr2C+}K@+1<K}0S_l1ls-cx?gl|-=C`K&0(MN5*%iU^H1m4%{r<;uCKE>D%ZeCpixj0q{oGQKn>YXlgm<k8Q#CQ^YK1|R%C<ZHLy$Q<$x~(@&B=QGsC;W0I(3266;|ogsvyEE;>uzLk{=id=7fdJ>8KosBEJ$sZs~Y&CFx<#5>ab@>Zpfta(huo_)0hGGf+h7o?ul@{_G@G#eA%ZFFphcX}&W%VFys$v8XqZ4PK@cViz;jTbSGNL|_XLYzn>}r{2&?y0du(Am_`REKKEEPh5Y42vkDe#O@(;%970kb`Va`>oVys&Z0)3LJTx)ph^JsZp`FoKb=M>c&=8ZeLR_ATWFtI0KD>W9d1ty?6AL8AdMq|+_|$?OF-x`x=w02L|1Bf_?0~GUeb<XQ;pc2t}@*r`J=_U9A`#mKp~3330TOoX_T;D5&3+?Hqo9@8kCNmi@V~?L`*QYZn|6kKqd~}WV~eXW<}EALFFW8j0)0`R|v(+z4nvr2d7N2?;Cm)f|Z%7bMGZuX_y<F6bNV`b;Chw@)<^2HE1qo`*f&g%X0Ps{~|soI0~%5OaMv4?8J_io&rm9$nmp*aoN_A_pQFsJi=;%mqd_!J8cpc)wG3c2axVcqDaJ-@m+frUzn{9__Uxn7^E}@Zq@tSx$2Kb9eOwc|ET4vus=~MGUB)eygWSDV4`Hpl-yd5135)&2noMeVh-9*8{{U$JG21yQ>uP3P7Fc-k{(#`u;dVfN?2QlBw}-Cipv`H>Oo#|QIHAPZ3vZeBz>#WWjN4Ke#qvn=8Ht1^m}bgGwBp*HZ<9;vdING7OPJwrE@<P^5qmI_J-P7weWwUA1izvg%Y|*H^qp2jS&jc;@fxn81i6U#Nk?J%gX)$9n@csC`_&4E>A=(804%0IO`@Auu#H-ISmMHR}(sT0(X{6UtAS339QQDI@HsoKyc1a5{OV3?B#n(9X_viG3=j7-S}2_Jut^)=wY=4_>U-PF{eHAQr;a5@lU3p^iBoAK)O&CK<gK4yct$Jw|3zU3L(@%yD8y9a$ivbTVqxwlp6`Fosb|4RQt}*7ya18^lGRjNf^mm3y~+_eV$4d0c}=#V0ELPB&GD!(O5kJJ;a*_QnMswjNfjEBvl}ge~q_5S>Z(#LTE>KFl_~9%+Wdt97O1X_z#O490ca`1oAXj%dU<r_hDodl4+-IjF&}di&Iw51~FC@YUaUY@SuV+@TCA$F^b?Wy_^MXO~NIb2a99yN};a<ySSzD!RDahS~B^=g5*J5`NAf_>hoW^9-0yEK6HQ}VIEOrR89_$#k_uG@o+jue(vFf#l?13*E7<LB^Fhu?inwvFEbVgZ~$E45tnBLS0_jDr40bAEWGf9N4_K_8cz}auqoMqbZfvZcd`z^61MRIB(REk@>x`X=OPdbinW*fhC7xXmdw&H8b832YZ7w9_=LRBufJ<G@8>s?L9QzRexLq|PnB@F_h}(Bp&8G<SREL18mgQKAVJg+t3^F9u^|9&5oWIH-`((N_3{1iv*S!%o>Dy83smOlazy_BzsjSsn*X=<+YwlDUmd)FM*cqrIw`BDkstn#Pg2;CmQt(-&GC*=A^Q)O>-Z~;3;kwXIdgA91b77giZlg5ZTO#6ol7^rd{Z&-$i*vJbVXzc;GCb=*zT-GpixG=prhDQ<yji_m+A;?(x0y4MStJ+R!-yD#~Dlu+9b*ELArD^K?A_(&k>qIl$JeV^*&jH5Y+Q{NPd&$0nrt70R)P<tw55Ya=%|lJB88`Gd7=@;#cpa4_{LJC^T6$>?^^1o+LiI0hgH$&sU?EpFsK%N$fQllaqSZQD5n#c0@hz?Oh59d0s2<#m->FYx1(&^LQ=BB(s)4&M^CY43GnA8MD4>Y+CP<%R>(`)tJ#_ku$2+pMt@x=^RifK?kv<P1s0_cWpA#zv*A^-3>0SB-Dp!X#AL>d_&0_Nkp#-jGT`{7k$ky8{7)7Ht>yALMi^1-n~$Ys$BJp>j<1}+#awPa}V*NDP8p`DNK@MsN;uC7D0M}`6!Fr;K*E+5IXGw?ny>p<2zMM)M|`4!RAiKho6cML;N261{NXy9I0Nm+7jphKHb*DyXW|Tw8FyWN^Cn+=l`QmgcCreo^N5%*N@B$RE056Zb6pd-eZww{EO^D(eZNAgT&pS1QH+jZDdYt?+*}wHHi-+wCB#&-Y>Tl<Q@EKn?30P4fVRX4LU+gOZi+@8+6%vQOT$91S}kC2J(rYQ703tLC@JbBRi-^D1$MyeZm+X9Psxb7m_<92;2yC%dH+2Xi?{_Oy`?jU1yLDfZ3mXK33hz^4wG{ZOvHay!#7?plx{oY2i+nWYaT<w`eoj1v6%X&~jYV#-V6i;PeYtm~(A?Y-eC+TJXg%wi#>2r%)M$*4{sJMF#GEEC9u1j#~h)`i|HXt7icmj(Ps4s5yi(>zaO7j5MjebO3*>qmNJD_4z^vXU`?Jw9XI=f`AB>lWSn4Ike)12gRUl`9abr+B~YHn8Wq<NcJZKpt(OV@dPG4o)l2y5?@;}M#-reuHUz9-e##-{Sxy4(Ugh~N79+7L+SjVk;sP${}fwDwSnO`?S4X3YT-57pOZA@9y`Y-bDe`Mob5Klza3So?SmL4!lI6r&xQabUo=|yt#qNw7O<SC=7EU10Rv#E7k7T4RX|y#ssg`0*ogE&+>sAxu^0KuDf~A0VxvTUv_mB40OXJXvuS6`3_=xR{m}U(IZFJyb_bm+6WQTIh`JkGPPsuVa6~;2kfK@u?l!*}6`Yl4X<5Rug%N>r8AMD^t)6W7^W17TtrCk{&}`NjwNKK4Xf@kM$Z-<|Pj^EehmN*}LFE|kb6*Hsqpn}vk_wlH0n%@cjY!-7bPbeC$o^3Q*XI+Y1fcv|-n=73BT4{dnt{^dfqY=8r^84z@}wsbqgBh?9*WitC-u4B2lV1(d-Sl{bc;pSZP;6tfl$d>C@^`I;%F(|r&wr(DJ174zZt-ZJd>T-FfUw)KKzoZn5cRyWS@+_!5ODhmuk-;dpasG&q0y#I%$6NaV(d_%eCVdmCvQVm-Iy^l1&<z`jsk6(hKJu(~Kq>+IChg7dhJ9z85!j>7HxsKefQ;NnZDuYX=1t4@kGRiu#_+Q-=Gf8o6#5Z{t62&H(ac1J>5hf#G8gd%w_(Jy9}0n@{j_h&U?qkKyE+gE}@_l+_``OhIo~5w~&Vh=@WPuc$H%AeX42)f>H=^SzNaR@c;ax!RVyLBfK@4Sn(q)Nd}69;*LFIX{dJ#C1?1jkl0+h=&IA%wm=k`_I=ozzx-hBO*-6>i1A<WgeJjFnVFyVI6ZUOKJs$UAR8ofLj~D=K;a0-2aJt1?11&1C^B*<C#!9Y$sV_>vSh{j@kQHg3u@;5Bd!Yi4`Lp2W94{t~I3R$VhRXO0i2oS+};S6WnDxm0lfdkJ%r+ddL7N4e!Q9aw75g83!mdY<C$Nkbd3vx%B?D7LVpx<px`wQ5PALd@DL(gbz!~uvKnGpLUfIlvdlB5M+wYV3}1|0sO{do)ha?^VPBoKsz!@YXm^JCT1Q=w(YCtVKgp7$Zct$hvDj!#_Tm&?SxTf;`^hfPGPG0Cze;kTe4DO3|qiC8o}g#cpc%3ZN{*cU(5&5v^7Uq{1?LNx%M3xiA8D(*SHVI0)z!(lxhL9mN@t<fLARh@DTGR?p@A;@i?@TEHHd9pn0U|K1vJ&tYTp@pdl=3zO?ohD&iQ4j)WI`k)zID<0GX)1RTw*zm2s&P3d0U`1aS`jHRmGPMa;;9ve3uRpigfc+^w+pWj^7gJNMy_PexsC@`YL8~a@>2I&MkrbR6o>9)EcQ8@u|ycS6o7p)?ZPJ`_YPe;-edIKQKitM(Q-iIcTi`hR-Ac)O-5Z=u(YPLdB5GO=%Z85(NkDB9lEG^u(cQBntY|!%~04fJRQ7ueblP3daBLWwCQ&&bX?N6(t7V;m|zgyB*|D$~$iO~{Idz$o@LD##BT#Pm@NMouB-h;;i?hDMXZrq*xh(vzW&Ajfr4x&fMD&MR!XLsPBTUVk88E&({X;$jjG!TfQOX|seG`d4Yx<xzC;4P_%hjPhkf^AwuT2+@&2)jo-Kyz8El0_nqF3iSxLF%Oew;H14UYC?N9pncpP|R9`-d5+O+^v^&zW>+>XUY%-Sr*18l~=?ES(||juCn$M6^0%T|7ZH`YPg-%t6kovhMyu#qS)EEK;g$iRHkiLHka(4e<;IGLsW7GcG89*A<iU+2H`i2g(T^hb;>LHzNYm4q2xpe9U$oS5@_=?5MC3Q{)5^><RI#at1qqF^4$j!`ol|Sf#Q5%bIOTjTtK;4XutnsMojYItNSR@xVKp34a4{sW&ulB$f~f_gs8tT7LF1v3y0%o3kMF+OW9gD*nW%iHwu0F8?KK%LdV@Y+Nv;C5L<kZ9Dt+fy#P2`oJ0z`oXqUeV*X395ptpX4JZ<+XplKZ%)Xcn<R`4V@C@AZh3W>RISwG&c47rsp<w35GU_GI724XU=;Sr$!A~p+ssBl>mzYly@~<SC5r~$j;|tA89!ySflZ<7-<VmvT$*_jjEVId)&XLi%7+e;&E`v2MQ&?m^lj&Cf5sW9++u$7M)9Zh{2W-zlN`!XCSHzr@<X`i$dxFsDol!w~KMn6vJIoJ>*Q+9vmfEqjsGk@dQhA!XJO@n0&DP1&QEyb3Pe<)Df+Z#KBoMt%hkzdEN@V25cZO`OIb{~sd>vW@fPU->e1anE|AKn6>K3hCS}d>rwWoa7w#fMNweY0IV`wG_K`>r)PTUHwPA2|qhADYHc`g*o%qW?;^-?h}A;e?!+$KK#-i}WL4Rz2e;h;XwT_v~3Z8j1mcyiuXn>P;0<==v&O_*_~vFTH{ix^G(W^0vms1qD4bYK3i)B=qzUMi2njHH{A1C)5FG&iiw+lW{(vAn5-C^G6O4jQ7AONy(@Jkaz?B&_XBRwwNH!g@i@MsO9*WYbG(P=|`UMnOl2>L+oKU!o0ZX^6!P8?oi<=siH~EYe9#bdp?RL=0X09-O)9glV|iztu5~(<1p=Z_@25d0=!rLM_kGqvG@5ZS`G=!9jA1N2F(%!e&6;Wl?DJ)ug_l5;Njf+0WabTW*6_?X1UTW7yv$yo~~Lxl#5OdUJq1X(ZrRS2_KA`$b<h^;m<E&dC1ht%Dlr=FuI2nJ`s#8SA2i5(InbM+rgWXEU&6^Z`s>K$e6r46RI(d>hPvK&T~MKh4B67ZhF*1<Z~~LX=)&lCaD}g?7jCiWuCeI<oc*OgDieGE^Fr4*W8}ZrsD?ApJKe<37vmVr3Ho6^kA@zDV}z7Xn2~?Fab0P&xO4MF0MBzsJ7N(?#^&h%kE3BFipS-zrakFw8S2L2b6r*pL(?a<GBtOP|A4=NpDI{5U#sru>G<XxbSxqUynzbPxkyrV_tiR`-C4qa4|l%oD}o7*e|1n^(=ouGY@YNPmDKWlN``k&|XsE8tQ@C3&A%q&-o2%x8{jfk{)KTfT>h{%dij(oQ#|4J7CPK-XfxFFDspCmY^OnujdvEpgmV9&`y0pDz;Rqa5yI964?Y762du!^gOL-^zC?EGXdo4CE`e5y@>}t-Jr&kxqgAJ(B@o8AlbgFfB&tn(|%i8>t=3l(^2b7?=`EQc7r(;>vZa8m{K^k@p!9u`lL-8YoxfRlV*<GAhZZ3n>#ZemufzbXQgUWM@hrP17Gq>dQ~CT0xq%vs`o6?Rm(?0ZRl1+}f$um(ZNcbLfDuA_*6sBykH+oj)qb$In41hWZR_oJo}qd*YC$U8&(+RO7Bn6(hO(hoBo)h%zD#r$+ps!BC=wVTg`|VM4Z@WjSeSrNi*EX!H}`DT@}5pHu##jIGHF@UOses5TVj=2F5=juvM)(6g%ow!pCpvHF08gU~Rm&I%{U!_tcw;wWtXx~rg^5;(ZJGdRSGDMxTk?>!-x!=X&)L&S~g<7q)u*a!)S=H(C52_66z=ZI7|xiyIcZmyfGjtYd~lfIg(-g3tiKYW7E*rJwEii{7fSq<m}XUoA+OTUXkn8buItt}+sG#}Hay!8vequGvub(^(EzU-5gow0<)d;k3H2HJmIDFCy>`k{%<Tg5?-qc%7<j%}%fQsVbrc3@RLNFJ#o7g*UKJ)3Oa21YMvFy9HzVdmLKhZgH$ZEv4~5s@T5MMfwC=}Lw=8g|JigA6o9(%ERiX^y~Ct_%;CC-8_XBLnya;M&yp3cT-Az1Uk60?YIv?nz|7e}cqOpwJy-#tu9d5q)n9jT<+X;M%FleF(ME`>w0YZo*FyrVI5bOb`+qsEOi@KwEtWYXav!dB7T<-}8$^rH(lM{eO3n4)aBzY}+9hxP@;*R@b{LWWlq)Bl(?dB{6vUI%-nUH4GYp-4S1bgho0-{XyXbg9g2=413C522bd1n#Ge&OIQhUH-3QDu$N0f1SVM&^`&?KcBuYJQrAjud!0^803HJWyWuMEkwd~Qik=?Q-LE@>PX)ox-2)SsxkF~I6J1t=j3*4r{oj*w)8jjuNk|<^bPK(I70zxtC}<LRQX}mW892>g#nz%E4J$cXhn*QDLDN1%G0`5Y#Vj_YO7G}kAy+5f(C-WrGa}T3jUBfRF-O1!h3n`sEv<e6w@MmRKYQ#LsbAlEVDmy|{lYU}@8@he;ft6m;F@Skm|$;uW#mT`GvJwb!Uxb3dQUJo+w|4&0$(iPBbu`z-P-VJq$c|atY%KAJ~C<)Y)9bSTB-w40kbEfDJ>Sk`iiaARBD8}9+A}f$=SK4(%-&ytKnf*3O@MyUWZEbiq_mA4iI5AA-+`IanD;nDr%pL#im1m7c8+B?@SXYlI?F8(>*M^XvyxtYk>$k7$WoL@h!~<mSqgVDG(ZCt-fq?w}ssu{6$5bpyD}_+y=-;FbMBXdM7fJvR2=askQjk=gd}Yot}W;)&<`<Ic^g7p29ein-rQSAmgmacO?fAs6O{~Xx-uuQh%s!R9Tv0<~l=e-J!y@-llD$SV725CS{gU{;NS_9EfmVbq%M+)sSSpW{{c7v73g7*xD_SpeJhE*$_1w8MX<$L_&RmHU_P7LfZnHxCaGX_d=hpHCQ@{EGdvQ<2Ff#v@KbqP%@!3Lhzl;J=HzO+o!(7yaOe<&lkLRP2wi!5j5Ifx!J2B<r{jVmw>-J+}xMm9(Hu;iFbRpemD+Xt_d+|Ty7~U?}+9GwY1LAQ53f6bky7M0o1U`qt4Yai#!757+aAJ1;+_hasgiNmqk|^zdX&gVJ2?Kt{nqj*~DdH#X2c7of@G2lw0tXyi_9^_%l<zOA#dPI8PT)Nh<3w8&NO|@DG8Ks1H+$kSr#6_Wl;|CxahsN5LUhMKJScOx=No=U$x?#rEQK?nKO}<oKq{1!_Yv#{@olKXnLqW@%JL&J|vsbGA5vfjTY?uI>TKiW_GVP&SJ*AkmyXrw#5=5*^;j#8}GjjxjNx7uWQF#%Z@zm^>YkCX*N_HhXpmbBEAx&iNFQ?;(s+7?XM05te->>+cIAnXqxv5UxqNz$XNEyr}`59%IhSBaqEA3mFQ{A#27nO9&DFVh2eGZ~wt+H17{NVVMLRM_XBd=d)6Ku86>vCLC)XIDXq_*=LQ@?_Kd1WZ4`JXr4GpDZ!ThzJuwdTlw#-^ae5Ajb*7Idr3wmkzxWo_wLCxy~_1divJ6ggqKPQAKg?DYB)^Ocuu0OL0Com*ha#A;mhKVy(ZV0o}kJs0YB8#!#hX;wVMrN--JSB+4>bvpHj6M0)#74nZq}CmV<IZ4=$tfwR&awYyp#oMcs^5f#>AfMx-4Og%_nZ@ti@U@tAQ~f^W7@O?4TxO~4v9<eBXnJ6!~*3#n%<@tdq#<Prtb$jHAD5H!#LLES3#lJ2OGh{inAA+C<8`|gdtW$;o?(MKO>m2gI-x$7w~`=02zLNT>#zqQarsmhe~<3oxb67z+af(KDN#9XNld~T^HmfmDHtLPevu|x7$fu8l2+eR2+Vt_S<=m#bzu5Rmn3@$Mn;Y^?$>0pDz{q_MRj4NoQjmPu0baqT)U}3AWKF;(z%W!N%ctZ^c#1k~lHNqOx%&9DCSZm$U;{Hvl27P<bD9IE*dhedA67?j1NHi4BU!_V?uEs1G@I&^RvGDIduGm5cUvgI=m5d%Qu>th!DG%H8#tb254ld;48fr}C!(LUvr1_7nVcXr<ELus$Lq2f%WMu4_p$5YAsmg#it<=X=9ui7<Dm<RL4%B+`%ODgEg$&+up$7<hR~k{v9{EFm4^*ygD~K|{{N}1S`3FPo%B{7GvlFvZQjCxeTeQq%it&EvAI*<F+!vVM)_$l&M{y#>qU!v_Gab7yGq~vH^GGsZ@{MoRq27NaP2U>K@}Aprqk;ft>r1gqBS{c4Q{daZ`0VMQAGQpLI=vBKuF8GnV7WM&U{`dR2p=q(YBocKoHUt~jJfogFpPcxaeB+D&+Kt$&K>NvuK3p-dUNxn*aANwqztFjJSq>Tpp?<*4Hb{Ys0oF>dSr-mhYt?)V-{t@B8X?aX4b`?*;2qXKm0!S*tg0a2zAKXuT!l|)j5ULAU&|8_S`R2u0EcAFKiu4#VO{AV;L`~cO0>BYw@`&X0iolW>^wC1b9FbD8(-TyOEEVibqBmQVn3wgZ2@6kfFaJog?lZq)B{=guVf0<+o~gPA<o~lyxEhZzq>l6DUgs_#87k!weFn3Ex#92gKv5_&+2|qi5ufB!f!YeZEHy#+>iZaZJ~s+D!2{^7uo@ac~*dmsC%h#<RS{QQ4YILR-Z=-BK&Hk{r_VavOf86)Uyd(J*D%-JFB&>(n${T=lKxoj#~5<B<H*>W)N}N;pIahPNKDC;T2>>tPt)B<f6VX%%`y4|jv7cLo2eW-<11TnQpx1dDACxNbd(f||#5ZVSSCG=zcnF|z|J!6_@tjw0%lgqH3~&ulb3V3m{nNC3qxpalfVttKsCSt^jsS-l=V69rBJUqH9_;HE>W#}$w0Nlnt=kvooT&{g5>V#0+4-Q&HBYDcy&G|X-Rzel#76K-!<xs=f}-bnL)_$fjY##`o5`r4(Y6g8Jo|B#@EN9djeno_^V-YeFo{H3;hQU>WwsZs_L@nCijV&7rNihLblIW?t6ZcD@ESqV6OJPo~yquQoQK~6-#A~i_Fae{d8UpR(yk#vyQfCC2NSVC)juVVRfXe1{4vh5U-BRp??27uvSa>SW1jey?}ArRWlyF`cX6USeajD_JF3|9$FbSi@{E+A<f=UcS56uY@gDXR|VN?flUChrWrpxIAjrX~5Br9);9VpiwjUB#Tqq?s%4!49byI9bTAkF8}c4ahT4$ihBZy^f5+MoPf5WEfPoLc%X!>@XqxgdBk6#g*ZOgx0j_?RV+)fZ8rUMWg`5hNsU&2SSl8L7PYjgB&6Yjevlqxo8IEYn<-#>iQ?Hie<2&Qp&AX1N9hj2W7Mm;v!s_N|ffhAm8-3b^M>Grq9Xo-<AO4SO87Laj!duip0D+cH@(soX#U{2yYGX0|fwWojS@*hxvM?nq0ev4<s-~u_qdb+%{7%)CJ|5kc3bDnpm^szY)`E!<q<AQX{I*{?ivDG|3=MkYAhDDSe-cyP~Zw*^cf-8$`GY-8O9fJ<D%;=XLauH@Oivc9_|1reH=bU_)Y{(X3kQXT_WV1-?vbSh`iCy%fF_deTT6&(9ogkN1|g<B&qM#UqRiU$2l3ji`ER13@+A9!GXc0D9GKzXjcEIJl3UQF4D%cjRZ}uO<8^{*`(Bjmp}JUsXPZ?XNy}7b{MFpaHZzEkZ^(Fu9P(TLcnMwTjX-HHlj_p(qZ`by7yb)7>XvC?vGxaFki<Bi4+ylCfW_)tJ&JXb3B9x9}+uJ&58z=S|w!$YZ#Cs(=|jHs{l<i9b#q6L_a}oUeHO8^XALYN9YW^GV9pNHnQd?xy0xoxE(yPOQiTnkLwnL}b|EheHwIc$8?G^khRcRL@F#>i|W>VTDz<o->{yr-~4)(K7dNwY{18(nU=Mv^gP?ppXAcGebj!$T{0I2w~atwm{|jlV-t6*H`@?>Go9ZVl!xv5#kFDWp^|gA7)?OSKsyf)HKMFc8o8BG~X^>&fx*=BnPM!AaQ+P0iJ_0iMdV~Yqfp3pV-Hf#H;v|pBkhls3pJK=eF8h%;T4#qK=OG@6$n3lu6W_j02)6lFKl^V1KH$4eGME^AF-{-}ff#r;Vqh9jZ^w#!`pa-Ly1zjq@}3DeTjt%PH_)qoK0(9o){MEP&m3Iz0eKxT1IGh$MD4iKQQl*;X{Ap-mr)6cw<;du#^4zZii&`Nl-_QGP`q;L!TU_$GvOw1;|VPcsKwO&q>&kQLq*(@$X$$9Hgha*Y3QB2So1YD^?D{vrViSwTMMf{vcxX5L7)dg#98$eXS6X21cpnoo>ZUL?t$<sVBmq_r{FRA-ZJGt5NH8*NS>Gay{T@IbW%ryb;o#BJD|hcP=$nc$D++RgY=llVC3E&zcuYjt_epgNAiO3eNq*4FeBc8wGxXP8ZHaq-}gEq*q$elR3*i{=rVWt?$|OPz85DsrbP0e5zzY|3SQVQdou1KaeVn?~ivFX!dFI3v!}gGyg7rMs>{Br6#v9^NkWgQC4rDT@izDA^@8Zlq^tm7&a8$yDt#3!dWLI9S&9e#2I)`m@zJM9+ZX=6XB`)UD=K&pZf$pn%jft3j=;K(<iSAe5xQ@>uLe8GoeV?QJ6^H9%loVFD2#TDI<tH-zaluX~=CYDQrMrBP@HGpy1#SrSs-xj!RkQcSk|mBdSo$rqJD_{iwR!uoUO?S~z6M9%;O&*Y^fPn$+2Q<Z2<@9TY*>frj8?Sry2PfIK5fY{mb0Uk;9#rlk6xyt%<_hGA#!_IVv`6Cf>rewEUdNR?1IS>yV-T4>yeU_w{UFe3MOr*0U9kzJ?W2B7o{Wtr>k<7CgsGEcb;^N<wy9BZxC2*c$qFm-?Z1Nh1XA<xQuDbU?nj(WM9(5;Jk{Y72V>Qc`xB+g7uYiu(@+<D56+3bgO0v(E3KITwTs2iVvPQu}x;m4a0;|Kn(fx7uXD(N2$hTyS5B+^13OV^|If#B`BQG%KmTb~%i(OUZ2^1~UXbfwUz0BY|=7=WaT^%0(bhD+9O{JBP%Kuh+*9c^Um>VvWq)s8?s<Tvb21;g#X)f=mgd7#z>=&)OmV6x9R<yLBw&aIwgTS*3*Sm^&L4U)6FsJ0k(N5s=$~u1{#fQ(w$%M6NBMErifC#SugWk##^Fk60u1ZtZ8cRl$JQYhZb<al`U-VnKzM#I~htGO0H|+%hXfPC^{M0NPRgdunx>c<(>+ZUCrMIZQ@G`D_irZwhz`r^o-q0ld6lbv$1(SYW)^+8=pFxos@U_rs$i{&9q0@aYfw&*Uj=(C#Nd+z~Xym=ySoEZBPZIl_>Sow<LdZ|5)Dg086EVSYfjN&$o9)1aLd@%=ruhPxMiO4!onR}u2}CwtS3|}8n>SErP&<yn&pkfps8^xWmJeU~qTYA{n-V}>Cmxfih&7l6roTRErPJJM$PZW4u%&n^LvyI1a%-+-<Ystjvdpod>pZjd&=^{B2`|DX$z68A13-|Ur!LMdTwnQwn6ebl0(97%6IY948~gm>e>?*VVX7Mkc1avRMeQbSwFT-hsBPgw;me<+eXTAoM}q|8q+T9HJQ`b3t=cHRpsQwH&Ts~wTnZMJTjh7jC=yS;1HJUG20P2|5glh7aa*(}Tak4M0%K}r1j-MKz6MDVWRz*A2PJmGDyS4T`6#?fgkRBm5tdfdmt;g`fahKZC%Yurj@NC#ji$HCF&m1>a@<i}1idWW=_0-0@D2F_A$iR_;l2{Yhaq_jl^p!wlv;17aE)YT2nQ0u0(0bQRbZ+^fW;?$aLV306!i`){Tgxcczf}h{!o^j7>qE=8CCL$2MgJ~_0dX6X!qJ6j38Gg#>W!BarzGh^Ss$-G~&<yn>`iq<VMJJ7^k@Zqzu0(=VxQS;R;v&>`J<#hszS0ikU9bQT6Cc_@_|vvC+!Uj9Lxhm)6L=rhDbwC}e`EL%`0@)md5h7!;*3Zn%AqiF$(CXc;%*e!A7gUS0Tx1vtr{+xLXB#y{;Y6|35p6jrCmf>aF%1J*)ZNc=)5Fih<QW2^?4V;c#<kg^cNKle2+BKJX@ANMxKiNP3alqseQvQWS2rR;VZgf12$R#*kUb+U`EAY`)>f!$3|BoIQyV8@d@_CEL!j0wJfykcaVsV5)sGOr;o!E~Kkq!ta)2Ey^`t`F^b9I43NF+N)9Nk06(iF~=RHC3hPlq<&!iGS7u5MY;1&s&F4`bOywYr-Ln{63=dNa|^281o2YKbhwnB2Mk?I7eM2^#wZ38;ZnB8g9CzI0p8@DX6CnO$#SD0&^6dxGc3yRc006u?|tx6@E|&nG%M>?fF~dc@Fq*#(~KPfvFHtS8;nNdFoN|QUBIgIPg4_(BA&MT@5C@k-+dt^l9JO)#%-gj&-;g;VLg>RRyB9q**6n5F(%?pV-AV<Wj+q9xhi1kOL(&R|Oow-AlaxeHPHa3>8!25~B4tLO2D@Vs?$Bj#WUj&DvaC{l?BD6Bit~(_^Bt!3sXHNbI7ucv<lTFmR}W&|`<-piLDg^HF9Kg2+)Hzp<14zQdUj6r?C15)$+NFNk3$Rr4$aTA54PMABZPf~RL4%eLJG0|%dzT!23vZv?D;y1X5%x`Mu9-Pq;&`o`#xc<vG58dv8Ik%S7H)Qca!H`o>tkxx%?jeGmq!PY==(~LnrLTKK@Y^apty-~h7uExKDD?P^UEQ_8EWZK_2`Q)J(Fbdd^3L=dp+mSUPebF2Ql-}UB8VJQIqIS2D9W^)To!e|QeL8Jqngy6rE+VMYIyV{^eRu@RE;=5~^Uumlc3dUT&1-+W(R#%AZC@eDD|xR+Ex_q{&k_dCNlkF@%fBGj>=Xz8FD|9OpbMfTwnVlg$N^i^+$FTd<1Fn+Fn8S?Or9HPw>U~@bDr80Dre;lqEJ*t82B=iLsS64Rlafs0ujjz<jO4)Wj1eB@@5J)<`4`e1*>Fcr{u*tq>e0Y=<P!i&Eb${NK^@2xd6Jas1zVTRSLraKWR)ttu?(Lte@SGJjF;UlT0a<k>hNZVYoLw0W|?N0V54CnPE|X%8`<w!{Tl_y1wZo?OH<|;vTM_9%Lz81a#W)RG(^{MI|(&W7-jwzWUy4s%@##$T7zo>sb?~C_1~BlqxY~oDvFmcD!Ge;;VI)nqrZUMBn@&cOT);t%>G68BUZ;bD}BFUSuh&C@)<?>X~$9w4o#8hc^^8+OY+DQSL2lggG2Kb)!eEV&72Cc^ZQvveQtih%+LtZpzVB>(vN+6vir0gJ8D6RNx98Bo=%@2ok7^)nkhBh?~fS!qo4x_px&`mTxH$DUo`>%?RssAt62bKvGeSACHITT=;cU)>hnRRLNydoUa{;F8o1@$wUZ6tui`?pJIurXf%{poAvP}ksw(stdC=XrRifz%A;dQm}sJpwA;K1njv2$B%KDbIbnMiQdP?0UxTWj;D%(shG8aUcv|kdzdS_ZI3`n`si`f+jVBe0(CCpWQ>y60D9X_2h?V9P<c!E0@66e>{0f&tt_y{w$bYpddTKN!a&4;0(5zk`IIJ{~hPfNHvEt?_l~HRhnYCx!kIK7J4w{9jL?R|j5ygnVuIRQ59VNM_CabIDge1a^m)2R7xr9WKoN^?3gy${_*0ZwI#=4wQ!}XrA)TL3}T&sT`VYSTSMQZufjMVnjJ5e?>OCyuHZjs&)<f*7PEVWKnqjfU0dd`{F&2TN9S=n5y)nKqx!|x=gKehU5^-))jVk$JlbQE2q{>MhBRi}|ij6!UGE<?2DXpW96B1H7%A9O&8e&I<S@4|`pFG3#ibTaK;ty!HaXqg!%-4Uue3{i0B0#%6g_j8mnaaN?eax%3RQL^$9vM}`Fh_J7ojQI>(?T{_P0r@2&E7x+A8_f;VU*let;gB{DsmnA%5z>RY4?9_L65JwQnVHqY5ZXgy@}@TakBKT7A>r;ZmAxu#g?Jd(lFO5rZ*rMwt%!*9UzDC=a<McLigrWsheRP%D=!g`Sr>MUNT#S&G@OvUA!#L?i5lmYy{C<&nIeWGBM{q)pnEEPX3F@i#@)Cq<Wk#N&a6MhEVA-&db;wG4BMDE+@P0w)~u{^6q2%0Lz$X~_aLgYGx9f^5X)(y$!!jC#&IDHGOl+DS5{GOZAP3Dr&N8+Mx^wbET#FhEDo8RGj}bfA&*qbQ+kY*lND7QaZEf@T1_eH)G5{b_4hbZn=S)IeU&+hC!9IajQ`6kHJ=#=M`3qYgyjhr3lW);)0$B14<ZmyLBa$FMyP-$peY3_O~F6`aT!dYKw+rE3PLax5ch&vP{Du=GI*eX2?tb=V8DPu0vHS)8UO<w*Z>Cr1kgZ(0D3_O64a#n?erp_8vV~ni7q4&4K!Q{Uju0`OtHLuERQOp63OZ3nFX;jMWqNuM3?lYgrix~TE>A5k7r@>_~?ysD?&9vE2m<{k21%U)YPh$UPiWQ)XW%VWhOY$3!^>+sdC5WPR+1{y;lySQ>oIIM)Aw!V(NrKiQVOt2=usFQGd(h8Wvfz;>Oz4#6rqyM$Z$Cr(WyGN3@w27X5VNXp1lD>rp&$6jg<XVj3fzRhMDCnizZ9;_Lk1+fgJjDb<O_jEuzBUzS(!G_)e6*t~SQO_CxKj45$GQk<`pN(^HxlyaQ^k`IF_vZA0*5~jYQ6|cp7>hR@KpK6u2s!Ss$*(fFr<>ZTGTBlCQ|24V+iH4}ej1CS@K>#yG0Spw0qF|cHnw%LubVH34h|Gk;m>5PxToO{_hyV;g006-dg#`kF0F_h=EZF%esXvq|@j^7hFlY~BaAZJ(i<En}%;1U6k33zG=>^+%E||j$G;&Y)BYWF#Gdl{vLoJh!E86Vx#^zvxx)uGOBsl^G-1u_W0p#Eeg%4TA?vf@#KM?-|1AJHkA8rm`+74%0t?fG&r|{p|6^g3ZVR9aewlB8#?nU#lP*m8}s-RA|i{;w>f|l|#yX9=q3&ff!yd=!3q6$2>!kPV69@(WsjgHy{x2Z5%!A?y-#AIF`qdBYJHR#jww&XQ!QNNDDK}+dh;ccTWE9&KH>p0_Jd4+{g51SE&0%!;m44>dD`(PPG_{3R})_G3i=-g=G7BEOBjp%7iQ%ptiQBdC0u-CurHDW2gCuus8_X-94t~j^%=(7XT0F6u>K=T~D0HtG&k+Zk*C;XF35?SECW3z6nQEQcP>uCEucwXcc%bB(HGiYN!;E1PkK?DhmQa*yVSjE6ej{oHnp`9#dH%wq+zi>d@T<Ztf2b@CM#|I5rd+UKm%A#*4lDLv%`%qy=Y+dJ;=}GdXmLGA?nKso_$*_i*h^0rHl5sj~dXC-e?*jVbYpyq73%DDBQ-KM8<WzCShKdklI=SSp=1*vQiu9Fpp}4lk3Fi9ybu9yT%eSf#JT6y-eqBv%>i^VhEb1h@-KEm{nI1|H9su#DZzvf|XS+r}x+n5M2d5}akG4-GRJQZpF=Vn+4GmKyb`pM34U#K$aUIFKn@j3TgTAxwca_)NJbM6ji(!L_;+NP5IhmTJV55E*7`C+*^s2!uauBG@plFN+Qjvne#^)df)LiO(8nlfHj%#_W&`1NBL=0;&cKy9OQ>O9=Z4vOjV9jJ4s>ob%c_E6@RIGY^I6q65x?=7mfkF$7NM@mjaQRgnCD~O%oz0ZX08oD`nN2sv?sf7i3c2-VoBRA!DrWlsjuxR^lH}>8;9KgeP)gAnOX8W;Dx6ze^hNRG;oB3sTIo(kbRLT*o~{*wqq`b<AU_71rK?FaMy+Ti-0t}O;>wIQ3_+_?6|-rabEtJ+?!jBQ8hzT8F#4@R!fsr58?dWPc|@n5)(MZko+>XZEo(XO=qenaUSIO3-0m=}HC92(m4k*nPtkUG;EvR}cvqnqCQK5SJf0uT#hPkzbeMRSy*U5|QM(r)3^wl=WCHsSt(flc#>qj*iZG_J{1%_io%oL{YtxE}KwlYDs|Yhd{!%y*){K+2t+ASv)&)t^qb#yggY`J%3X;`eO%7sT1m96OI%(Wxh{DeR$gr_`k7Sa6l+$dG1=lXg3-w=y4M#|xK#h=`Pr{K*MqV?ZMeFF`C1HwrW)$GZ)v#i%x-q@bAAef0xR-R7j@XQzaWW3PEvlGvlm$jMB_B;jrfHh)M$?2nlu20-l>y-9R=ywPagH5!F<EIX1J)N?D3PBnm>M#BxtvDqVFdZ3N)Hyl__0*ObaX|_hSiYmWE8R>vpceBnvhG|)GJB7hy+17q1Y+OGXK%ln9Nz+l|IFyaAxIfI<^KpqdYUws_VFVkwF=~Y_P9>GO9e+dHlO7H<@e8%;!W|4G~H5AAc9}>MF5+l+jh1Rvx*3+N#1fkB@^JJ1GzTl;{g>)#hO6PwM)XjW9v(AeP+ztc{~s(BQOi$3ZuFt&8N)50Wb>4=#nm3KoDFDz=e}+LdPKZo^FCz$|o-^#klzjL$-99$sXfW-4i0b$Tinnv6jWs7bedt&4u)WraZJ_uLJUpi1||+vMFkQvAv04y@%0T^nf<+oQ6~Do_5W5E5mzB-vAIXcdERO>Vzi`$2XZC=UphtUP-309$FT#AFxr#$_#U!y%5wugj5-$FWvpoFiV*K|CONOle0=9jQ7Il2rijRk*)-j`ql36x<2TmiVz15X&RMb|*WEe3x8{e%bT(4Irn5g+fahj%`(%+BthnH<mmWLdVM_I2(7JHYz?wy{GXfxITKj(mZk-GYrQvdnaKn!r|bDbQZ+Wcb&BWPu_uT7IEb&zyrLP8gQdz9@PdEp_V8{-6oG6fUhCO@8}WhcdVY&8f@}>EmlZNW8~05NJ!C&fX>pP4gnc7?n}0`0PAw#8ix@fJ8YP2!06;iH%;6NtAT-0*XRl^+)$Ch7$I~P0JR)-6wTXEr(&Bh^RpKwEtMs@SH6Zd1}-OI<?Ph++>C+_jRaskX1z^-H;%%^B>zrn>?Pz{)@3ZYeJIA)l2*rEX6LOY<T{M<nt!uCES4rxGTwgHb^>LvneCt^E3ppsBFdczE9>K>CalTW=6t5!J~yzibns9Repca=?SxtyUrcSMPtDR&0JTOd=mA%$f(i7c{4fST+Wmw}a1b3>6>J;T>R*FV6G$Ch;0&15d(i)A++wtjaenhnbMf0*p#v&PfB}ltH1p%r@#WFQi7Cn@-hTbz0vmu3WFQr@5hbdm4*B|vJH*4jpR<NUN^A=+5v8qqLz_V;kuJnJLSw~tpW9AEBxLKjhmhFU5AzwWJc#5KQt@oby}8tsnfis+){F5(4hg_^HJ0@9sgYqPA$)O;^m;_hm>}<`DKVu=7&<?Qq4a%9@jH5`wQ6?9oZXrro#&KSU_T8LjYoK)Y*2`<TLQ>Q5;Qtg-<MOCpawo4EA%o7KL+r-CI?{6t`mJ0R0mI)`*WXB&TnrBav)4}Y#qNnb-#i;#ppcmfR=}haFJhwSU9Ut|A#GS7kcwP)?(ANL#{<KNICO%Opz)-6Xt6SPB*ZEs^4S|(n%>OAJ7gjOm71q4ze8(8Gc#|(%?r5d2Y#ESI?=QwB*m4ct8N=g7hxNtQVnrvjS1E*lu6B9!hR6AVDsrp^s0SvoitbXgic#*{)K+WQU7zida+@vpDrTIMrbnf-a%I-bNw6@?&B@)#W5U>FeG$dFfPktXNaQ0xrVb^Hp__Cd)a{b!6P>1Y`q#Mb(?+^5&2*kUMnT$hYD5?mCB?Y<L6$9Eh(}nkxM4uE!<@;3i`E3??057S~VoyA!%`qr9TvmT+H1NT}h%OSxd?y+_6_!$oA7Mlkt9?OjnbT_B&|OUBEYhRQ%ZJr3&IBgG_Oa?Gx3E$)}@;uIkimAV(Z;~6OtZ8;+GDo;fRo`4{r#Gmb$wm0i&UPBQ>+*W?Ly$X$IU1m<FeQrMlG+IA&htt6UHLK&15uiKo;zt0xKR&&jN1}v@<Sjdy^LYZL2boqZ^K86npHre(XfL?+*4p#imf!{X7mTUZx9Ax;2<0;&v%7A=4Ms^>(U!$hI{(iue=38M-Jf287G=L}61>z>C(i5;(AtsxhdHhge+XYOO9wtJrLSSBpfD`coHaavZC)3;NI@#*k_xhjFS!<qo+z2q7_!F5SHbqHYOl^NtzB`(BBaQaL=lD=SsJ>vEpEQmRrbV;i1sij{BJDBy=x7@bjhI|M%E>BY3<H}^+)&U*Oy=ciGl@XT28bZoxAeBkg15btGax!fAJT=ygNJ_TyjUFV#99NkC~XXwoOByQY;&sE-&<n&}dK@^egeub5+@o`~v(ovW{nh)ouVks=;$A>|IOIEOr{K>0f?rDJyNo=7_NqIa)nuDP78lDuC<eA~<m!Fh1e|eNyn;HiwRR0Zy8<fakIVBcwHqaNE<{`dqt{f2$D=j1Q2jkC_z}+>r)J#2i1kkx=H}gOiT;19ry!Ov}rPu_9J}v=2n8Z(Et0vBJQcZakwrz-g2<^Wu$}m99kH23!dn)i=`vCHz70>eb2{h3d8qwb=M??99dPf5^f)%)>bynqwnWg!3}^{d&LO1wu<()Re@VGqaKM288tJ8<Iw*D|!1Uw?U>vK_<Y0chiaM!|#Fd0eOC7?xzgeT&yyXm?JSsL_-2-q>4o?jLex2x@+(F>(T9;?S-k$I!rbW4Qa7$8s^ap?Z&ylC-|G(=p+rZ?$`;a;4clu>6sH!Vx6<Cc9|_b!~Rr7dJglSBX3W-LvplDGVwFZ^8u6jiYAlZHX@XC4dKbqnbv^zD%eSXjLe;UBS%VtNxspX_#yT7#zcetZF>&#7L*xXtuE8D&(QBfSFeP>ru<6+9}KCTEOLnG7x@3%_pPzh72+yMm)Xf16riUkMh`H7xbpAK=>r;x7$Cj76|$hf!COU8s4ohw(Clph&rCe$*MFr5`o`dMrez%vnRs&m*Ct=Dy;R*A(sV2ZKL401y2pwtUS{Nm*A9``$L1N42=DrZR;`abxgPU-DOkU~JDb?0VZ;;gQFFr&2g+A<IPog=-j!Q}xBdXy(LHMFljNy#D9vfzLz>~zf;S6<I6&zJ=%b{!dsO*52WyEJ6ba?ENDJf?)JTNUasCn1S(1<VeTWaByqXU24<oIgr%GqG0hmYg)##b9th$pHRyoQ!$+I7$b9%I(1w?ow6t@EF%Cm!2w~#!X?Ns-n4lNM**W@Tkl#=nA(pXv6;&Y8}7!Osp_|~~Fn76*zA60Pv2ijJ=s{lex?E1XzkMokY<-cWUYC@>p6GXP9Vl54VmIx1b;F@U1x_=`OP$wVufRV@#bT>TlR4Wq+{r!VoMuDh56tFp0e9kHBuQ_TlyLPQN`4YrB$;!6Yq?qHaAjd)#>Nt?lK5f<4t5f_jXsAUQ)nhssf|mL-{LjU%!9TQjVwJutCe?gXYE9_ZnG6XRg=Nf!lZWbK9+w}@l9d+cwIXn1TpK1G_7G>%6%q&@AJUpr8iI!q(5cI0W<J!Icp5M1^0G3EBj9!Ru+Q0esHFjEDfmVg_j#qss57N82)m)^EGo?F<BAJ0ldivEO6mIOPPo+0oS_3(>2-9lo!;r+LNq_H2beysNsvUTb3r5f+N{VwhCEoa*tYjf^9Q|h5H_paoq5Buo(?789RjXrDeqww4SRiZd-Uaxu}X!t|1q^+6(2K-n%%%dbGBDZuG!^j?UY_bHCa%^$W%%LjWioGkg4*cNJr-XyVfOLAV%7TAjOt+jV;UcRVY~d-9obL&|(FSen!-T`Y>9c#AuRK+J=62VvNJ><dz!2MhsVi9-)jKvtghXCUl3Jf7sWn?pUuRTszR0)St*xWuUcojP)TnU8}htILqix0|S<aAV&3(QG7~r3pMu=so`Wa4Xgz6iknlBVzjZ&s^L^zFZI{VV;oK!-JXhlwVVHmDAZ1%L1<tHi-(;5#TBcI`%R%1ZinR5FCUzb%{Y!-c9(@=zUyAa1m#xEEmDn_2qu8Ks;L$E$BFmjvkRrzr<V{oB~k)#T)5+9(E4Pox(YI*qK{KtG&3-WW)XsopzD^tH>7l=2Lhnv$R>LPTVWvpORM8~u<Ly+!-|qpKHB8#uD5*QDL=pvT#j*O@Y=;m>GA7$+tWkCQ8@i}W2!W}aygr>8=g9n{iVaq#)fCx0SrMp{+&Pi{d-m*)-Gy_8d1|!TzXxuPzx*n6wki72a5hL7W#;CEOsp~L{OxXR@#TZ>g+iTg922Ko@`NwyBdH{_F#oOG!|sGt+;WLM&8wTG8jyJ&C4%dD^Q&1A+a!Q7mY(ga4$@(jC-2?B2>zH+FmZz>Sr1ni+nlty;OtG)Byi(^;$?7nA}|w<`Ct-h_(ccB5Ng<7#<T6q1~Bl4Dq93LE?wANNl24EGs$cspE5`aZR{6K|YtII6z)*FS_PWA<#UT``XK_>D}-Q7a4F%uj9Qjfr*huI2K~nfP7~wmgH~jNfaD~;6!U6J*d>&@bw}7QCj&%<fC(ase-2f%Ax<v)?~mI9-e9%|5Qf(<R6qrx%4v+Cd`3y>j(O@_;%XIm>tq+=uSh{SzpW-=W9rRO7BDG-E|LwL9u%-o|W^2y)s;=mkvw7LnL;2H83EvSule<W*jPhThfs+4&xI<hoVbk@_D#KRURv(Q<sidQ3^Wob9zN5YyQkjR0IKiawbh$vVh`OJi5;8w22_BamQP1mTu>cz(;4X6`SDy69IA`I5d0%`ZonPHUMdi+C1H*|08|q-&j4g7B2?IvmwHIWiQ{#5A=Y%D{zU4&fVQRrHqVCNl0CT#{d6I|E~m_11keL0}-Z5=P(`jb`<f>c0MJ8k(Wa0lrp!<U0sk&M0LW5K)6$2%VH;FV()QX00F5WAQVXLBrpdU9!^yMRW37etZE%FoT*mJ#-?+%YP|v!IE?94QzU(K35-!OcGD~>Dl*z7qq@}1Scx}MBa39=SXUFQif|b&k~}0H2$Z^8EeQs22<k4VP?|*}3Bd5ry;`J?4ZRmlR7apZP%Op8A{H=!;<2@)1mc6_Q<R{AN5@*_U(5OZEjQ$nT}wws>QxmmHqo4k2n7=ni{Ym0cC9<i#jPsdE`st{E0XYhw7r>5_hy!)Ytk=8l88(M0(Z+=SKxHaA9a2^IkHUP>V>J4-R^c=58OudZ1Le>iVY&m4STRb_nA7?m^V_D6@dY*`-l)IQl->ksAX|(g?!ii9h~ez37N;oM;E4rtG18Yx!Pmt>x0;xPA9f6UwmDc^w`gBzoP5vN}?cwPIf{R!z0ylu`W!g@L)sSyPq)<5x3X}mQy`EuFGYbY9eqxcPX9c<@2T;pT2Zv33G%V>68qa9w5MECnDH;p1|&&{2(u23nx$0#7Cd*`e#e8_Wn!WxUePZo&1jc2$;=|1HO;-*o<=ezDumTm#2sU!NP>=7|^K_$?nEtlR(9?jzt9vnW_nsQMY25MMWfWzc)pqNlewkqN)|u!Z*-+nSwxt00L9nARvJNF9T&rR8xDPPb(mN7*wHTAgbpQ5@G=Xv8IW-T;<X>C>2Z7pj51uX;*ZySRl`CRD42Kqk>e+l|~`MA)AHR>JY3XX+RhQ%5yQ87_d$7c&4u~yx{Rz9*?V@t1<w6oP`1b!KOX{%6u{+84F_-P=*5fECmGmd_*!*<ycsNDk?r(IiTfymLrlups<ijHHo~8h!p~XER9*2y{>B_;Hn@Ci;9Y>aH&4n!bY{rbwzA9c0r%DECjaKfrRS-W<ugzT~?$p5iwN?4vxjZpi{<b!Bk2E#ng~_@Fy|}xHYLFRTfZyqCl;Zhq9iCv4~9_kQxCn5y2!22$-au>Q+!P7Z+Erx19A5=L`Hnrd0ZC$rZ}RevTAQ8EJooQh6}O_#ULwVU&~#bpGbaEoFZ*Wg>CFc0{4oOhk)7q0SfDtXOE#v4Tb0NEI~#aUeCYsJJ222V7eMhv|@T$O2F^JuF2ib1`LvAMc#D@B>8xDbgvS?8)>!=`g?o2ogLj5J55F>+7uyuDM;%XH9*4c>FkJjPmt2KWz93nW_0dD*9{Y=Y+U%e_Jw~Ul~N|UBS??02nEEQ!^GCALQ2#a!ZG<^4M;A1wg3g2SUk&j9fW6Ae}2hcK`hKy9WF0W}fq^C}*O`|LW!Z{Or7};lY_F%x?GW+Fg^9&E%t9OO_Lio1>J}{o!lGNT1!An?8OR7e04J?vpY0Hf*Qw4f(zHkIW-uN+qNm;dJ>7WqZfx@I`kCE2eRNQxOOsKE9khsifZQEICHrUUqo;Ub}Ub2G!zhZX*Nn_cQ6$dh|Exi(0a&T10gx3y1<t`$x#mLe-8;EbJ|d7&nb+XN{FfD5hi>JF<IZkvfCJ#5sv~KS!VaVr=M=zBgo$-O(AjIkNlw$v)}-i}5j=(kXne4camF`4J;acN-_qhCWxy51hY}1n)`qy+3rWQ97Q@e8M^BLi*mmr7qn@(xQH1N2+N%*6{U=5x(zl3E_eZOvw1W971O~-PYaMY2)2=<GEUP0S&6r`GH~o4iiY5|LODij3;z{O8v49&~_Lg;o;vgyLQA$omu<8g^p$QMEYR{X!(8D_sIagSAJH-pKW4I9ma*vpk?&Igbc+fbj!@m;&kTCrYPi5H?$iYArz0N09uc&l}T8KGx;=44uMiT%c%%#L*KQoMxk0+$FY#tsKeSSqWN&F<ywl!j~m`k`83=grNR7pV7K(mW`wgPmF@Ux<mQG61LJP`^GSbapR_NQQR%1&od<OxO&r`|(%=l=lVJh@-;5Ma8f3$3z%W=7G^l2;jx!m8mwmT08T+5Id^%k^#2J6ar5p60rAv?O?F~)mlp7lxHk57BvAac_FDy{P$3B^x(S3~S6{#1qUv!-ME*av%!GR+?Q%UDHxO?merq2$KT9)H;`K-j4<ikQx|2Y=fEr#zHp?`eTkBp4vSOn8X?Cn$|i^*mG=vD;N@;}n?t9WW4&}5M-sz@CjA%wb|{i^zUowng8^^Q9u%P#A|!G&gkohTI4jz<B70_oz?l09$9B)U`<t*I^>X_|sugqs#NM1#AJ3KWV_kDCXehJ8_{HC0s$)LMHY46*=4{HgdvR^!i#R9uI0ad9#A%jqDyb{FHM@THvZaRI_%l1T@j^Z5I&-8FmH>>bfENyoGsmkc5fGy_Bks&SyfG}!o%ao7p}My4<NdQWB+d6i2Nz0i)Zi0#C{Ab?(f*sb~H#;nayztaTqL?Zriv0_3dQ$Gvon>r&C$Kve7Q=83OL9S${A-jxI;sfo!xv3VLYLeM0^^wjj|G*y*sh8CU*r&1gXtWTIti$-Ob!xaU6O&|Osv4fqD6qLv90meLjY6C{fnb7xfyBph=umj`#W{*|J8>=(uD^=9sP?_0s$z}P3!v-b?1!TK*9F@#=8bWrPOmMxtIZ>=M|wPr#b~i_JyFG+#}jd5GcHiKu)uQ)HRXxtiTJuk?CY-k-U38eEzP$9!*MWWt(saj?9X;`8_n$?_3SvFs$fx0=%~i1IZYIXf?`XxcYVPs(Df!SFl(YJ-72elb1}7zRM{qESE`XzHzL;NvX5#5!XSIqpi%5!{d9EH>!qBU^c6!{u1;tSBXSrMMrJ{V1f`)Q7;~zkq@An_`tQxNA2+uBD!$EOR96!Pp-=B!;kE&6*oLd-0Imue2a?{`n8VVryCdtIc{O1$91JZxc7I1#X&R=ri$}FGR-@T~bZ}fU)kfD8Dx}Ib%Otk$7OM~3roW%Q!-|_@H$Ub~V^8?nKk72ZozwmO$>-hkc}h9y&y`a;e{Sh5S;vM;sZ-8~kUJU6X!JK7Gx3VQb|{;HoB1I|O5x<_?q+n=vU{XFCxlUcH;oMAYwB^f!<TV(?D#NJ38`cDfc9f9gV7u0+yDLvJ^oKQr|jrVq4d|YeLBww8GJn%XJNyZA0;X2Ke>!6o@>o`vA~CuqkJkme)j8>&mRq@lSZEuM#=C`(tphl<7*b*g#1sVIjLijb=<inb;^z1QI<xdqgZl7W|<mnP&#F^sc_rh-j*#PARHo;{~~RV?C|}0gfD{5qE|(zobOS|&$a7fu~<*ok@}P|MyJk`e$#)CEv1y~kt1#D>@ZHJP9<&crW%w(=E?A}kM!j;{Rz9<J9h8OjIAkhu&EFWCL0d5CMy7DQ9z(nNx^0jC><Lb*#~1p!GVCQb>XNI+ilQLIaSr7#&BPy9p5s>wu&#xo>iN(Vr?cPqXVQPgHbuQVlcG_r@=VXa;T;-){3Rf;-i~j+)c?zwd(P1Yj3Hlf?P6GYpQC?)mE)ws$H2))KuAu#5sya^{ms77^5ckc)kUzI<Q!EGpw?yJnBW&!zyp%G^$30F}pCctDIVKFd<$^6oqyZy(f99RN-ao@$f>&;%sbeE*;Zj1<Pfv`mAM(CF&@EGk}FH&#G+Mx0S7ZmK0*XT$XvW^-&(Bvh)&!q*oufj49Hf-o<G|8dE5eY-lB+28;#4WL1#RPNAAnE0uFmrvR+zL1nNZWXcmV>z^hSug|J(0@1i80l=<Uec-HGD-`Eovw;m?y6SQ4=Z(MDQOEvnCc%!Ubk1F9pQY4*e5^mov*UwZV^1kP8{LIiQUI)NG6J}aO!Qz=I}aIA^rROt8lenL=uy6Z-sb5ZCw17<tGgHr@r(T3ad$`DoD9AxIz+cS^nZ?UAYu{;N7_i6%_e$C72kjF(dbdK5I*7L!F|#UlBfOh=Sv>qHq0j>JTwvpc|tPhj4ol|&#?z5-q0ABh>njdPH2OrfsyvYEXoDus?15S%|{4_MIqucE)*CJC_GnnKr?ALnGjCKXOe-*SS|rLoY0I6G)~z788$G$27i8r2Pc&N4p1`ekUM-hqfaK2hJEmdbk6879VTVKh&UJt=N2&xCt8d};1*fcVi(JT1SA%+jO@gzTr69$GMUVR1VTVUrfOrcY#)<Il3k3wSb$j+6fDcEh!^PiaFAgV1|-I9H*yyU3sc2--l9lq2H9yHs<oDxYHc_bh70V!VU(2JU1K!<#cZd*ydBzqGADhYn$@6hHaGYp7R3pmui~S0sfJr+JuOrkkfMuer1CYwrsh_uQ@yA_?!wwjZ=_aPHBGcutg2!GL6FoHh+6i)i7Hp9uo!z_xqS9a6;oVfGzBo)u8G8pwKVk)zw%t|)JH-$50evzr}EuIDCuieGTlDaIz!gKAm-9V7vaiTgz|Ul^G}^ceWWZ7%Jr0VSD6}{7*}j=w1@IU$I}#}NcF)nRmufD7I4-L#$K>x`x;aYKsE#<q*|`2hFsO9Z7NH}JO0()^M1<HQD4Co2dCJm#8x`S8bJU6007f40303^2_yo6Kpuy2KKWz<%94o=WW+Ev7?lD_h=Z&_1_1&CGC&|0NDu&2k9hEX{P#37pW1hKPvbG`l6#6o?i0>a1V2Ykl4Thu)ks;$%WC7DQ?)Xz<Uu<hbeyO<efV6L{X9#hjrq>nZu4mK0B_^b_?G#p)Lp>zR(+jhG2?g}Ao|J#sj$ifk*WoS1cwDxX$jVY(35y^@oxh8v@z5q(k?hPk1E;xe{uF4mS7SjVJjysZ+g?cx5{`tQ)+%40%>O=aczWVA4<>dzQPe2TYH^$XR8KfQb;0!zE$kQgSnniZ$k%_O%e@(Mlal!`O#@?5RB^(;}u`m1n6#IrM7WCZwmi0J+!sYV6wRlY+D8&7fmP%1cjX_X|i3=C{U0`<}B5;A-JUp36l2Rql=M>RD_ZYe1ZFyT6fz)5pNPWeBHzMj`b5mlgh10$1$Y!J*L&7=~t2z90GM15t>~s)G-j?G^3H^%SC<J=4Ao>z=4!g5c)xB8;B-Z%dOB7%BQlTtn)sD0zSxxr^%cQ_#emXOHe1Ak_vrTdqi0ydT5>e79ZG3o+9CwBCM*B@GC9+ig#Pq^^7{2H4$H16C3EMIuFF&^fNO|=v*D<$YT*-scbVNf<CGwUh-&Yj{*UtlRmZ$Z-tjBn}g*caakv7U33zlUbEOBeR9hm+B;Yw@hz1WBC#jPPg9<oh-5L+R^vJz;^C0=Y5?k_v#5U*Hd!FP(kL0zd!_X-toBN+&;Sz@p}NyYy79tBs$)U%ACGUnQ<%k^(flZ#Q;N-4iE{bN)486iNJ-P`@3l7muXl_e<;-}cM~N8cImS(4n@hrq_L}*RV$O8jSm{}O@<_19YEV{hx$lDU0d!x&<Z5GuZ11#9_7zluHo2ylDGmVL-9;y|{S0tO4G;HA(W!)_)HzjAnG62F7?13s+-QH{+l!s`=jMi=Zt}Zy<lTnXMNif}y^UK!h8)!9t^pUK^b&%P$&hv1PDEt@p+Z3ghY=!We<$Pnb<6f<0P2iGb`d9|Cv&z|To9-Lng;l-{zUD?r*<@XkSI^j;pzQ2Hhcr!l(1v_=<f@wCn7DTQgrG!T%hTCSGgjSg(zz=pu*=-h{mRv%SRmHfUVNO`tH+3dLHAJ*qYy0WG`6D6fVTq4ttOJnlyP5utpJXz0?eLXK^4kh&DidG*)SYNjla*TpV<Gz#-DjD%Fx4Az{rtMC0Lbl+)1x3`$)s06yjjF<&}};(%|LDNXf|RC0V&F|wiH$GSrIMRvw32I5{*#R=uQSwz69#BW#unaPA3AxU8Aa<1%dF^&UnFVG`BRuKm&VcOv#uC05)@!gFk%8C_8oy1^%t8xyiWj9_6yzwBzmq?Uv<4kc?f@_%j0zTM(LyuCb@E=}i%8{GelXOE@uP)?DVE1U;5%wYGv_>qFSXU)r9(@ywiz{<ekEC(3m3lz-&LnN`=BD_{>nHcb2G{fs_VqvNVp5jU{PVcA28{_)L2nCjrqJYVSp;4Fhp==4EghEETT%+pmFwQ~X*h~!;gH;71cJ{T2usd6p*}nXU(c$-U>z0%VMM_{t~<$pPQr&+uftd@@X2B*A(XkXGS3DsYU0}9^NB2}SsS>9t>(mO#uaNCXEBxwnKc%59_1kUYr9Y?$gT0dNt{bxz!oT4V4K_gTdMk^ZEhQJ;oXO_zK#D6EgC(=`;05Om<H+{j&*r<OdRz-A3{JndJesKN5Tc+rfA>7f&?+8_#OGHc=~McN-kOE{_!Eof+`G=D$f%b|FzY`+4MMYT&Gh~fmFVSTz6`1yw*1Og%x<*hNc~aIwo_h?|6JK>O1Q1mc}@g!^EsP7(AI7(FyEUQD|ZbOaWPg(T?%#8x}CLP~u6@RhOG5wEoZZpm{sa{=81%=CP90&VZ`$tu3_3dE|Wo&mHL=Ot*G9%YgDE!H8&b4M~b2-+{%nDDqAo1e;O%&n(Y3zfiC|8}GGLx^yeJdV0Y#X1GNC(aB@p33Ciwp;AzWc&-sn6b#I02rgqmfW#mwM0BdCA|iWlQ@b#emNX+Um3IANi|y6G1h`nn+*EiNV3?cYvMN?_y%;scuzn5TX^8<%c-j~2#K!EzD(^Fh%;n@U05G(^>jZ_0M;rd`3or)d?qhxD&vMC3ko13OMqsHt?$h^;x+Q*pVyP>bPw^g%1!-Oiom5#f)v@!J>jg#Vh<VeBG4vR9KV(sgY#-V@(*r38qFFXeQCdn+nQIQ26HkY6Eu{rmjca3}cC0=pfYrZ%W;baXl<yRJZ-4EfWY_@D&-u>AZh#y1hLjME@C<Mezx@_Db?+lINA_rtZ;H;orxMFa?Xlx6UxNjRtaZpFUFFT8FRH{8KraK@QZ{5NrEF4X?z89=yc_mf$YAaUff&A3|D5P2Q3tlBd{5yRQ=zpIVG<3;GW&n+UTd-+S~OR*WLGjA8+UA&;i%Pmh=|7wpPufT0p&^Q-tcIo=$GXIca_u7Zv?AOQ+e9>(9qNF?7|dy{%Li>D7cpvhXvl%#swW1`go1*5Cn@}ldfe@ax9(BGU!P4oorGa2_GyVIMN<(;RefWgk-$Xh-O}2W|KS=OtA<G$*%MtM$e8Xutb14hxP37%)>|lM1yc_F5}zt&><_eWLGK@q?QF>Q*%zGJ7|OJHJqJUlf&umLt>PvMe$;3_8`}sl{Q)B;5zhkGtK+hqZP_Z)RQ&nt8W$~L9&d3JR$t*3R9>k>QRyi;L=T*V3eE$c8izX@Ob5*vLk28#gb0L*os)*&nvCTC!7zAV})zYXG*FK7ie)CS4(;dubkuddlt-@W$Imo>kjTGjoI>%C-O}Y`-l+qTxyj-Ok?S6(BLjbH~zg1_w+E)`!ZwdbVqBI3S_-_>INR1I}(tK{$nVpF%bq*SpQ2Y*2H5y_-$Nv+{XxoqQdE9{YHZVJp1`dQ8;tpps1^H)RD4y70g^(6d39yJtiYKHLf)p#fHSjQw3&P7s{qV>7qcP((#rp2f>v}NUDg?qJ7vS%_!|4WGx`i6I}ddcR@`P*?aKh9d#<a%k=I$y-Y`jt}t8!5RwPAau?uj^q147vt6hWL0SMOp)R_K4!-h-4ind3!w6@8%^R)@%<41NZ=BvE^Chl=t?q7VMQuy78B$Ef*-{PI<*qDTM}g8r-kwm8UAdQu6o--AYKy$S^JQ}PW+l*&<l+5K358u^zFy(=y<T@>M3efPH8)iY0&eUddjn2pR|E~(n+@qj)XIutBr*3awK}^tcq}5fHNiqgy~Y9g_3||2(tAcVPbKyGTrW?loz8)xC4y}u^<Q899y?71K!4eav0W_Aoz=Qk9Pc(5g|Av~K(kCXEoOIHRu%FNw#1&mC@Wy-9hUv*)s+roR0$pQK?N8e0w}<ab@~xy301C`sDrY+X3tiWvv5j}+~QVSE4PDBupBE10XYQ{D*y<Ldh9I&%R^t$>qMm@?_{EQ6b(MC&B&SWTsY~W=oI2Lvr+_QzwJJ0fOrwq)^4Pq(&&X_K&&P%$it+m<`*^~Ndni*d1ya1(SDi?imSVxx;S|G6&)gsTrf)tb<^}?9b)-NB4f|$m0k_tgQdP<<Gh34rED&1&SG#E{Q)LgOuPSTa8;RbR@c8sI4(>;^c^iy8TMwF_05m~)m?kEML0*g=S900wAkK0@9<vlX_8?Z#aC_#QT;RL<i73}|NV+~2Qm98)_;~1+x}E0TZgg=9kcryVQRUgS+47R#Y8c#T*}Ti+1N#k-tbnTb1=yo{FTfa$qF=A(2>D02$&;V^^iSept)NrEAhb6Jg7~&65*;;x5hG5z^^hxn?zy}7!e@CDrf~Q$GE_-@K%4_r*7FQfMm@{e?2P{LuIle8|Wq@Rd!N%VX+}qJYRb;!HpFTL-3B1;GQd)#bgeT*YogC8r||g?cki5Yx`#6KqMTxNwf4Hbcf5BbDR@gghd?Z^6kPxL7m=9#gSJOA<P&;^qy7oxx|yf)lx}opGr4eJ|D;431sMY1MaP#%#Djh_&TrXG=)3I!O?A8C05GS3_?Fn#(G<fILo_2r#%@4CasUbI2(-7yo}rl%FiQa&Wh$&6N~|I<5q-UC8(tjz%_bW*d=dT<ZNvjU`g_3kTRHK%5Vple~+C{wo^$xEo}IniDcqi%9g~`JD>XuL@_3~p*ow$UoQ-~B{L`Xwj)8;G0aC&(CZcuw3F1|Cu%4-?AF12Wu?@nId6Jsu-9HN07$P}33LG+-^s?=;>fyqG>)HIpK~e;f9uKB?S;4cMjv_mu8feSfm^2V-0wBxr2<K1n`~t{i!bFBmJY3aVrA45KN+dh#M=3ftL`q^N|F83BQVx;dXkGfpGGOJ=X+NEo9Dw-A5CDzo1)4S-U!uS$4O+6A)kJKAZV_QtT-+s3w(m9_#^jqFtzScs9XUnGFKwSTDr9C-s*^4IpJmf4WlcUvP}9o`4LUGW-&qn;>fnr>tR_YLX(L!!qYtfnI2hUQnwLp6-E@kLpM*R`eL)S;5w;K1jN>dK0lj4B`Sg@p}LZnTi=+H5xP04IvRohF{2e#Yyp(*R&=sHK+T?(Spg4e+I~U0KVjL)fP_b^bfki%xvtiC+Z4D_Hko8+-?f4OMxUD0{(YZ7nhd>w2UcW~9)Bn9RH2ecUL(Fm#gTxe(q6BX)u}`|&k%&#sH0tVgD})FC%Wgr&hAUBP8?%~YFrA-v`RcuB+RP*DVNAOZg|;IOca!RGzs$fYk(BtH#sPmWlrs~IOcht>TX<N3nc0yb>g{t59FOBf~-K(S8-SejE@+sU=?1>MKg>P{6Y7y!UKZAf@es~oifGzRKyA^&_Ar<C*}t4Gn1y|%lFc=*pO{|2rftGejBbWF|oHHw8&gB;kX7;*sQL(yy)p($gNFj8n`}a2SZtk*UQF9uaYUuVFz%f$qtf2@5j@QdoWwKUWs!%!k%??5~=o9l{B<`Xxx~9NGiCojuxTX&Z%H2gG7(RzSLC{L)G3VpbqKsbbz!jx8s9GDlWTj<a?}czWP*de!zAFC5&Spdxk`BDuTqwP;U8+3ptW^dGBoYV)Ff$$dy1D$GYFh$d=0YIGwU}xW~Rjp5{MFjv(S910Z1$CGdeI2VQ^WHm*!}N#;CrEJmNvwvo64B{g<w%M4RxkVc#92Q=U3ZvDtZ<H4*D(DsM-YJiWlO}kfQpQ7fEE0=&_GZ9xl-GW|Dq;b&1wsp*VG!IQ=C@)fJNTN%Y-StY1<-bl>bN^;><b!8Jt6176+bTB5@(rbE*+KzlDI|@2e9hSkT;OCYzh5Rn-4v0CTd*n6j3intx`lUaLT}&dzTf9_c<TTcf4v#g9_mpk`jC&>;YsF3TNpIaBr)IT*P)utR~bpOXfLlOA+riZ;wj^yj9*-#<Z|0~?-e#z?Lh0Ksvt}nx`QU7Ta?2p5Je7-h)#4@q&e=JYi25%B1>=>hLe(w-ifkPRP_k4u`=3)QJyC$dV0~qqZKhD8g@@$5VF|U!hOVDMqkbxWsHxPtfS_=jv!<o#O-KhF;p<r?;txBdxqMJT7tD5(4x^KFT`AI2q9zha(l{yvHA3}D|jL0P~{`Jmxvyr|MQO~$lW^zfeWoLpl##AAhlLc3Ne?Z2;zMB5>ow4>Lj>X+@TMBXV6*oi1Rgz5q$F^qKuseFy2k)AGkE{JqH*cci_0SrCh`azJJrMKLRdB+^6U0OAtC5QKd3hMvX`!Y-3`wfEF>f06I5k@?lNaKL&1%@1{~X%P&k2R)H@d#O(!mNWr@vE84&gNZQ$B61E}TWYj>F>yfCUF0>CN^ZVZ+dIKo|!+@y*73HYaVY*(eb{K>AV1(qPw7tfujN0*-{TOlYhhanHbg&{odPOONyLJ<nEwxt8PD4_FT`##xWv!B#vKC`F+-9NWf1uI(l0d;l?K}veAYOD*k7E+s5}=g8S@djBplURd!q(ShBy><E=@StsEU<WRxh0eX3J%9LQ8bEQ^VOj>V_JdhBt9hx-3Cw-tAb)=pa*4ctWByvrXGd8$n~|w4+)hZg{%Nf;miZ5Iz-W;IW?UVR^P1g%ay3m?3qbzfMo-C>uA~A4Ufm_1`a-$hg`WW8E18L5wd_8X-nlJ+Q&3alp)ttM~YGsplqB?5mbj#K{q{6aQDwYJ{)?jL`mSu{g+Q}_EUsc)8wf-&O0b-`F2!&@511+UiH{}uJpKFg&V0}1g0e6&Z`R5ylfgzG}XH>1)(M7=8AuR%pMp~cpZ%+kBlk#hOh&kTH8plVD%TQs}Ertdp)VBbe5XAbm2GrS~vB$h5c4RW$?9#x<9Tj<aov7kVr*^v=x_Mh7HNkYWVr6XS*!o^0LTK2re$3s<;-dz4WEvuK;l<H$B=ES2#?G5wS2b)yi^-TaTCOE<h!0EP*GH`^tRar!ohZBkN@<e2gOe$XtMYzO?b3@VHgRkP9%_)Hbx~<?4mPAlTCK3<Efpi8FXQk!5qotZEp$PG~OZO|S}7r8U1Q`=yAqvL`0Y{oXC;6)KiT1fynFk&RMMqOk=KT?xtctLp9a1XVHG&*r?209bh?myVA^O}u}h!8cq$IfW&X4C3szL;@IwoyQ*!WgT3CLbz`eJTa-Y_#0^4k1aL`H0LX;mQgOW_JFL2WqvA=Jd=P^C4i3_@2Gw1iZdEY)o=uhyY2aaQk6zIGi9f4FkVr!7;QlD!QLJUdiEr4W^BP=pnPb9>qBqp1XXciXx|P6rn|Clin;;3P>WH1BxC@em+j38GZi-V!@$RkkPIrt2_H2C{|NN6;qC6+#L1p;Xc?JyNd<O-UWC$ob+w0fI1EZRT%JHt(Xd8yi?K^LN2M(GJ}ycMK;*_oRV{6ugC(y^6C>IqPv#W?+$1_R7uQC0N?SAj@0W?WS1-RT5|J+>D9S17c|=5svi<l2IXI&204?#2t>K#tLt0+geBV!*?xUjahGl8u;!3B0A$I)ix)Wm$|NOQ_nT}9N3|*mpVtHNaeZgz&UoJ>&h@b9k#rJL#KmS`u;HRy_AJ6Yo9Y`s)g~1v8Bs`fDn1OGc|8%fR5)KME(V7KSMUR+Z5QZi^x(a;$38_;UIqRT3A7jMrV5Mr0Wsev;{@Kl^yr5@3bg?wSMr$`_ht>)q57fND65q&*mT%WXOM8UvVVIGYl8z#%!kLI#xLI`Vv!)i0lFlmPI1IU|<i5Iq<@}63EIYzerv<+`fe78s_KiR%;*%``rj-1}AE|n~-!6pxvK<Oy6PIWrMT<*uO*ouiVVv22lNf1r*w^TlQEM7EbR-|gJlBdJ6Y2qm(AKBaKai;RoIdSb%*IU-79_}w!51Ds#7Wn3S5&xpel?5nmZ;50ya^vbh_jn$7v2}^t#u~486%}VFv98h&%0-Dc76wDNFB|s0c1`@R97v)YQ@y1b~jKv{()z_k)*#-;csDDBa`j{^O)2U64=PQ+u)kW!)*dMk2Q^@k`B!^rL#1Yu0|X-|GvX5cSP=%|5|E{2yb9`IQv)w%aT5DxVuCxiLj2U;)}O!vY3w#5VGiZpCJhDe7A21-jH66h?dXDeZF@5mST#0@}zNr0Gs4d4-0U%l>?UZ^WBJv`$(WB<4<Oytbzl|d-4D8$Apq^!T1d&r!`<`Rc_J9Mq>I(P_GCX^H8=w>8mjAMCp~2%LhBIw!i<(w#}1hDBlbPH+2(N=aB$_JHavjQ$@`W<I3=?dRA<8gn&QFN^uJ;J(+X9IQ;(K{>#uN60vk{Hg)_2l)~4qy_l_x2@6h6f>86ye1@-^(on&LvZ-wI{G05Cgva?VV9)c<4IOnR*1Mf|CafsyB1;7>0MwxGH`{~FW8oId3L`^YbU-_;0({VaH!KK&Xs4AJR<_zXboaFXY2^E52KLS{^2j#b<TH8z%t$6%z6_KjwHyv(Xmf{BJSbQ73si>}K^jRRC5N@cu_~+__OPITD9S2@t;;p6R$E+><`2tGM1B3*B*NA@o}JTzDz6oKm)kc1DOk|C9#6TIvAdRvYL*Yf`@J7VUC$nOyxj^7;Kv%LFP&|tpynUy5c(k|`bP=IkdHtdcdoiAxk39&!bS{?c8iOgFAEMA%hoo2a<_;Q)3PsL_JJHC$qD(<&pP5eYh$kn{#bg~wH<Lnfwy7+)tcPoBTNMuyo9yz>67P3MyC{qsDSM${7e_>K-^7DzbTUskx2IPMzACxJG2eKh1FsP%b*jU68<qOflFm+<S50GvWWf8jpoYEUH8nv{0sk)m4VQ1BopIk!gtGRdqA`G7N+u)6o=uiU_Mg+_ghwgM_(9nBlc+RB9wCVKH5zGSfY5GBjLl9AZgM7SYLBs3XS`2q}gzkmqXVSOL<9fg4VYuiZx5Vc<}<_1m)!J{H33n59aZttb))b(o4rYgV3u|<YWV-TvU9WKqA}VkqvepxjAs#i@*6*oi&o`%7C-hWs-#iX;OYpafYik&3}Z^?dr<SO3o)i49zX>)$e&Moc=<>tv+I7oc1H7p28~*8Uw(Jt-&o2z}5$7Nda!#aai0t-C#%6pj^AMF%U{U10A)W|5o+)20)-D?+brzA!jQ@>32&gi%UWmC6yTU6WyFBq0=vQe6FFWY$3n7XMK>1#Y$^AH-2!?PtSO;TeH+y^$j!OP0NR5t_B9XlH<v?1s2o7U{yU5G{L!PR)hB~FCc=XPruqm_e}SPc^$@Nr?Nqg$n}F;@p5h!**Zqokpecmgrn*H39?p>5;U2W?n7tNhNIvbQUps=LfQs`_d?ki!AW`Gm|_%W7?tuVZp{ni7G^Ul?Z75tWoydcpVkB57Q#}OiBoa_XVey=p}&$gi_Sh>-t_jWx+^zZLDnHNhp*CEP4SF6_)GJasfczHQ)@m`SpBTdUf{T|4&wi%ka3+E(LFmm9&FN0`-6{>{?#-JypU68$<28KW5#QVHe#9QXXOwWmgiEi9s#R3+=GCI@tj9`9m&EV;Q{TYRs$&a!3h@Pix*l@0&!*eE97_$2ZYYHGzS?mRIvO8HsUZ%xGX3M)A)->s86nQ6k9{rXruBtq^O0(3u1h*!6imuwJKG>yClM0$YGg*z^p5}5Zm~`iW#V!FC2X-w0>k_bkiva8@;=3XS*jF(?Pg<9CPYq2F~9h+(i#>FNJbG_b7Q#XBfV(rgCPm0d`|hYqsi8R-0rJTU>uIg%r<MBic*Q$o#6|9YSGGfL~>2QvDA}L(gun^a_AU(p!gk$icQ5vJvK<#NyBm#kZw)8vQ}<$R40&U=x(peW|dZO`NV{DzB?&wd4S@eTaMM=~re7ffigLEG=(&hsBV)DQHBx8wfM9bg&P0;Fci>Aa)M4;_u#?K0&B6X!P~B2FCI;Q?cUmx%nMgfREA}x3J%v!y>boIg^vkUgdrFmB6t6cSvgE`sPXyrzvhu8vgMVpx_2)EBiqhMqxeKtFZg3Ue>J=!1%9QPOB_Apk5T(y&idSS8Gr`An`3KSNg+>tt~tv9TXP?O5htM0f)5naR>$G>ZJav%K|K`2dn0!o~7Z=Jb_n5bj+*<b?@lffEHnEDb@K`1GSPLWyz9WZrnj9ee#NjHnx30mklpgS}Xt1I->~hU1%B+5wo3;=p<Abx~jtNuZ(>&>&DoiKK|Npz;>@=S!BX#UhjY4o=Vcr^<~)R<95M)nhxYIMcJ5_^3`f?O(BQSd64gBVnE5XS|nUOc#@7iT)&~jz_#dziRQXFr3X8pIM#b|!wLUpykO{<cy!_LW);33Ab8a7o<s;MfV7HX32EitEPCi*LIy;`E{+Rm)jBpvawo>~Wb7JaAThbVeP`zZtFG^%F#g+NHS`yC@3c|MD|kT~*#|hwEEfMSuQDotoYNtz?;UM)9o?hU(ncRgvM7lHVuK~yH1H=c1xi%lW(>G`MkWx$Qp$hb0oOS|52-N>KC<RLF0@axYZ0HClh~RsUp#q~PGrRaXdj`U3+ebvGB-HaTHiV?A8RrvC)aVX=}bx#b3<AJ&A?GgIvWgbLui@ER&71{uHf2i$&$E|5$wcv)NlEFo-<!@)Op0`ac6zeh_~(xy)Dknd}gjW5Pj2>#MosNAQ>s*Dg=G@zG8AJ#Mr+b#bE%y#9)WoY+zN=Ipf;tO>H2r;pk$kAT~i`#Lgt@daIR4X!dZ{H!L8+kAz+IR_Z>HLt2-v3c6Jbc2)G&M2xvwfLqyc365WYDDvLr5au3jTK)nJgmoDVf=l$r5L5ZKvqJIia09A*64gdZO$)k-(W}GV*fr3o?j(DKpUM4N21N+yt?AaaclZFphrG13KRAXUe?29d2LP>TT&RHC#2c4mA`fw9_jd+yWy(gp@C6d>D~PKQv>aWVUGoB53cCld9=&lQS#~}{;jjM|sX5<4+1w%=H$ozJYT$u1Yw7tYLRN+oF0AS25<b8Ra#Yi^pkezo{m$Ue()7wV1uAbrjqw4OG1m7L&Oh!hVr=f3Vvk6<Yz}cHW~PW7xgis>qhZty4J(gz@VGe{`}DAar07I<W?Iz_YhsOgcSt)Ju}(&5uDbe~E4Wl4fw-|7Af9%u|8Bj$TR9@uJv&+|zQ<EBMdcL;euTlxk66s$<5mAugsISWl2IS)ScDv!4}{Y^=jV{SN+sH<6=HOVz3mpCB)^M9@|sm1vWp&}Lq}r}x#~g-eHK>oxyb<GLP5w7Pqx&$zA^>@N?Bo4)veRw4RlzB#sYHigY^f)D&#C_v#t)>dgTGIUTA9&8f>%1n*}lG`Knt2cP4&1Lw%#N7|}|&!}=j`ncSbHdx#;cg_kR7RIdlL$y<3e3O`%U*^@2%y_P#*akj2L+QT%8?rdvCVsUn_;I)~B3Os^W!Z>jxiMkTPiKo)TZV9@eo^lI@z*d9@TjGq}Tv*mEO=e~;>7$44%7@p|KL;wsgZ5@NW2^t$I1NDLy`acSY;-G7Dbkt>roYIkq3Jy_4g<elP%>ynic81ZGspgIOihPO+SSORJ9g0G_X&Xs6h^cU4Gc;$><;}t2QkL)h3}?izx3RRQlP@A(HoV*Vk*Wm|MBHb;)0kEQr2n*hIGCdOEEJMU)Y(-LB<?(6{H~1Z~pvaTaUo^akhT19MOFAC5|j8D+{H%zSC>Rhu={P5$w=4f=zE;IyS~-_s}rdy#H2+yd^mPYdbJ^&J-<`ArGM&P6Ek6+?iqvHlGk7odg++T@WPn1ExG5P{!J810uzaIwy>3+}{7cf)wUdUJ%1`pqV!D{}lGxvN>2v-ROPmUkssC91NL41+L7`XxV&&W^Q#?j0Oe`nSNS-DwUPxmT`S+9hd{?K>)>2nPXxUHaY}ZiP=W~0%os3OHaF`99#NK_1=o4Bx@wGK6^enRIv`HpxtujHLW&69#KS=3E+stIF?GGE>Y}@wv9#`un@MaZLAEaD8`bJ<v#05E1)@TItlCKP<uUda4S*(8teNqUyTd9lB`be_5FE+Q2mdSLqLV!DOTQ0*Ca$1l!9&0z6z7C?*;q&Zp{Y#(s*Qb&cfkjAFhy(vcQ+<@%r@IYIDA{A{mw)9J=!XLv6t~Q>W)Ojd;v8{oQQe%ho^&uaWb-5aqz**f6?%e7JuTHY{(iAr%IU4HBUsK&N%yn9^;@goTjA`cw+Z;V{mr&vFvYO66ucFKfU1r>yhQ&NRf}&$X4j&|Veh1v4!frLCh^SlSn%U-0t;88tFEGVZ2_xs=<Mn0XFEOrd=kD+9H0xrXT6U}<lieaw$HKIw_1`>1@j?>OA1yA)6!coF4VaY#}8hUZ<Dy692x;6HtyK)WHxHR!n49IymOq^@f#s^}Y^;mxlI3C9=_P~2iUD2_%^Ha^q<;#e)$BWc0XxXc%`PzD{`E3=|tLc)$m@eh<Sl!;#8nb9FUh0cVv4gpg3EP!P8>1jWQ;yI)L63!Pwt|9d}qe#pDIT#v0J6r_wqT5;SJ7T0f=mIT*5^;1hMERbWBCL1;itq8!`O7x2##$=j$M=ZvQd5pnuJiU=9*t^tS*3H0We;Qm<Z2dAm7|7OKaFIeUt!BiTr#CtLgwFy*A9bBQB^Lr#QT-H36{ySl6RGL_SP}GFfS6G!?K9MZ==24^4bsH^uj=XbllCi{j$u1%3EQ((}O{$1IA71hdb7c^0X@6yz?YEMT|Y6BHjUs4`~!pT5CRW@L+c*ouJKvu$$!%jM(d)tu&42rlnF5wM>UK=D6au^g>ZvFH>h6-`sfCN10(ex{1J)iKwdwliB=xHf2BIX7l|eB3~aL;JkLAiDIxk-w7z(TuSX_>{Ji`vGmp+Q$zU|NI9MDt2F>%0@dga#T`w@zOk73C{jpTeOb*j@2Af1S;Mz;>dC};3_~6ly24N#-<h$jb|l-No_e91ay;xrbx-Z@i1TH3^3eD}r>u)rUYkIwdaI-njW!0z$`wp~IQoPrd{|p#!TJ@IP$)#u7>9W|Krn>vjud?CCJyo}IC=!xyo&#Y(f<^n;Gcq6@01$w0m)bdc^tBMF|}~jK4IB`-+sHmV|wvH@Txzq6bjB>Nf)8t=2(DsLIBTa@ic>NYr2&gZ&@apzodkpd!Q4b2NdoF#5oAjmO5H37L#j3K*bw-WuyO0HP#DpzAugRO@lljzarn}H<Tv=;h6~^LS=N2$}%JKn2@mo8CiuJlu0!{R~w^#H9f_HQT8|e(&e5%sV<KG<HtLGGAcK^kQNofOP_5Y@Ez117=aV9Wz?*wXdxmTEqk+rLn#W_X{c$4Yw?3JEEC+p+MHK9mBlHrWH$!4Fz@k0%JZP;&O&JoxIGNrSn4;|LOf&8V4EFpA;PTF0##rwo@pdyyP^%=)`iSB5_@cy&jhXs3J<XNO06@3@2B&d3bRFv#Aoj075xws+k;8Wu&R>uJ#0ooCUs&G=8X*av@t#DVKNJGJiej5xFZZO`Od~4@FYXufuR$4x%@X~<}Kmq7cC+RTzRvFd(zz{8wK~B_u^7#bG49VXU)ws@;~=xvg#05JC5gd&~=CNn{vv9K0Edb&Vi{=jXy?VoOb?b;70^9n$j?ef1ort8iX>G-_vra{!M&0c4M_H4BtIlj8weVJj+~z&4~t*os#emyv7ToWg@`s%={awuk<FO>Ih=V@V0{}ey;)s205{iU;jtB0JlP~n5l$Tn02vgYKAW3OiirJ;urdjUUkX(m}UzyK|P;Z@+#Xq>|CV<>53ug5oo3Ey8P+9`7J^gW;)aBpYLp=RmRc8hb|0#UDXt-n|?ju75Tmn4Y61=(dkijj~*2&ye2i5v@#?JKtIwSI6<w|aY{NNe5h+%rWW+i-yENv$BqUZt5lMwcmjq+Igf@;*Mq!<fo(A9>Ya5^9Y_m9qQg1jUerRw8P|{4%Ea`4m+Pbx*7ulN#6l^6J<Q{uXhhL2P-W)>lN=2InKzepkYGW7?7v)F86#Ym=XYuYcHuXK?oJ`EVQ6ek%>Mvge&99ZQ&x5Chr!7ABsKWte=JFfq32z~n{jrY&Lsd&om@L#(xU?cw(A)St}pzm2W+=jxhfB2WXmqEkw8ed8_HYL_rPgX+{N><;P6OVE-_naQ{FLOlhm*r7GPCB_#Ac`V`z9s3<`C4S+ve#I}-h9?DKqGVUF@>?%ojK;Htle@DdF)2FRo=Cw%_<WximVQRR4et$c~rc<@>u_n}>dUBVT=+zISZhE-B9uf~|33Z6w|`5{#wf#**u{QEninY61$?2jxTiBntjQj}!{3X7P!=(2PjaW0sKXTWmy+s#kzt$bp2P%?179f5&`yE9VwEVIA9qjB#c_uyf}&8EcdZ#CYogt2j^M_l6OmyEv=MNj(uuJ*fmTg56#3T(WCRx+MppI+K=k5!zYnlXtp#~Rby$1WvDwXzIcxQulArm4OZ)p>FC{tkZO8{l9mTklg>EciB$+~OG($$0A*CkY(&LiId_PrD}CLMKq#iVj8d0l!x*uu$`=4$6D)`p`Xu*F&C%4wh@+VxnO`{qGYL!>}A;);1&xmU7FLiVZ&EPANxiZ*JgU!_U*w(t`mC=VS3NEUDmuYCV*xEUa-SY)s|o#In~|#vmK(!};&WTl*E?z@KpxPZIp1w$k8x9YwHB2W*HB5jZ82Ng)baL_shWZGnIjqM|Ixna!vS6i`BKc$~ciCWH@|I&*&i-dAiF2L%w5svV{D$!Ev}LMA_88;J_nY`JoDv)m=-1e%jg8+J;3;!A89qYMKvr5!L=>$JkPeWb=Vq(s`#NdxOax~x*Z6gQK-h)z`6Q@at1{h{V_{Y(FY1%W_4ZWv(%zbZ;GQP-kas`()C9O5@Xee4y`h1NU8DY>{SG5*!-7kx-M*;r2P%@Ifk1@)@Z$t%>cU;30nAUHp@Hy`B&F0NRmS@gs#TqJ~#9$%F7@S+|^^K4a-HQL$n+w^#^T5E+`kv2N?lN_r;V3&qMM8+tDVrh_#$xbWjKB8=`DD`Ez@&nNICR1G}#50~Rt`^K#MptZ&+DtHYE_ulxKK_0C`kXGw3yk@3AdWb6scH_xsIUGAW`?mD`l2a(iSbS1r@*WXRw%W;;b|h;Pq27!nt!#`?uK-TmDo|GGI0O&0Z>eB+;6LLpFn#?x|Qyjna<xgaIJ^^Uv^(OqNBwaDzC<hPuY)4-6$Px7r%^J#CZKX!DgXTr_mJ}R(1pwrGD#Uw2|?+UB#7$<(lRvU9>2XC7;_beU_pg&swkms08SLs|1Hd^I<!thwWUmFOp!b$Py9t0B&a<d750x;4e~llA9eUOrzgsGfj$q^kIv@?LENXg1Hs60**3Y@-qca0(W(}kMsKM`Ocq>)2>cv5}C3(7&6sJmiLDJ1dJaW60()LI^65s`2lsF(?duZVw?T4&`$%tsl1aVdSUQCsorMGc+V_BE;mVXD#}?y$^PaXC}w1@)&%R&qBuQvoz`U>pN6=B2=T|x1jYyIPW)!0);{NY_tHPHNQZ)>LH7%xX*r^)VALR49p0jgdJMDbd7~(d=$s{zhW3-wlql=GOC<=EVq%|;bu|=}aaFAX5gw$#+&m>9+f8o6#%EJY!I&txvlCghG7pkC7I}`wSS4bEvScZKu=ztgeXJr3I+AafM8*&>gurL3;hLFlZ}Wvg{#~iw!`ZUIFdo}v2Oh&djWEbF$4r?Us8)oYj)1wL`mLM@Exgj;pos_GVu9zLr+fJZ({yTFGcQqv?2rx;EX2j?7+U3+i$R){ta8<*iAuT3Nu}&!%DZXyQh|xc_~9T{f%BxuT3<C-7G16A#T8ZK*|SgrgEK>`^lVuT00AwGFeQ*>7ww9FKDK~B&W_};Z*{N_@fIYl%TGkX3KwR*U=VSlERho>x+rGi+)))}OI3y~j0C>JPT46`)T06{i#&}z!+w%yKwNJkkaZ%u#)})N7g{b9g4*+dkN&FI+bSe`n&j<ONnrY#WmCp$1~?=ZbhnIbiE+H+TT2y^JUDir;M~Z!y}w&In}F9g_U91G4PK8ntyoxXI}dU-@pzQ$NjGd!g-4j@nD>oxfD%&Mg5C1?@!O_<$m>i5jt|D93zWP5hXuBT_x$_!!3%D{&kJHdnhqgb9Eq#rKGS-#O>?9s)I#om()`qCS(|M47zx6|(|qd>D*RQ@!3;-KXLS_&l)_ZxHDo&5N3gpUo=Ufb;jA$pKi~a<ER<hJ5jh*=S;3N<ON>zikt+lePJR>eV)X{AT3W%8MKf=^#!U+?QpGjXdpJJ0gn2dR$qwt-NwHy*zOtJiP!7ZLP+}nfrjy=$;1`>Rph{x3%f0|}3<*6GJ-p&i!c;U(?cM)M)I>}8mXv#}{5}HV7drYEaOPVqJ=c8~09g$>Gvg?E+Ec6xeB@t<_o?8LOcV3bwi@TmOCzcmC2LZ&derH5GN;_+1w`mc+-mb1$l8l1@F(#y9-AsWz@Wqa6ZeK<@CC*HqMV;e6nZVq1pT_w_jcCJ4qlakhh{6rB{+x4c^&EhqOL-+HbI%moh+JeMAq!8*hA<32)o0Pux)W2{O^W(yiW8nkWXyn!^QcfL=L>7uN;6jH$FhyH=3%ObXkk4*3`%OAd$T=z6_E=GXo~<Es@wroE?4P>F*NxXD}9z$bs=-rwd;TBNrB5E&d+%xmdHcxXO2a%(WR7-Ycmt7sG7gOj0Hx$4c|H)vRvwWpgr7`%{eMu$DvTC&^k~j635urJYFGLzH<_d;FJg9e}{D4H3f5H;9k`ZxncVP-`K`itjlp1yXzsTN@J(_!7&r))6JKDj>325t?!=XPNL_-1iqqi`D)?o9ev3apvl`kvSWge#P5dis2UwSO~Ifk0)9o;Z%LU`JZFue3%$8ZS>{CP}jEoDaPfiuVpJ4+XXGTsB*ZHeI@+SWBGP$_l@mHmjsm>M68rlmc@{1tC;@<876Em{^O`8QHodlW?CJooNv|8NJgm+GMXlbo0|GiA+(r{wGhAZ*ngLz3V*>ZV>*@sU!~y|Am+?1@FVM=<^3s5&SW0cX*Wm~qW-mN;g};z;F+28cOfhpz#Nuk?^~!fI7MKoeh;Ld3-<(VtHYn<E~)d{QIw9frr?A8{e$pDg@S>ciHEL^ysSSJ+p1$Nlddu4U148?dciwwPo^3><=jCS2>=brYQEY!15OfRP*9lRfN*l?hgjI+G(MfmL8%UgOvuP^T0p?8Jb^cil9Imd<7-SKKnKvfPPr7${%$|t1U9sVMGW%!+kf`kICD|}UY~V1@RFWun+cKp!jiI?0k{0{6?R`Mx=QQTn9%`vc}y4!L|e~lv;Rp|ht+>HtOwcAN|nTHAv>daT=KN1qLwV{r~)X-i;>d0gQOpdG9_oFi)q_1R&8P{nQUJRU$Bw7c#g{NQaITG!5~XHZDyWcvFFblzsr)YGOAZg27F=|Q7p~DcKw62XOb;<1tUtUT#%jyS)6=$MQmrlSPTp=vkgpq&=ozQujKgKn%Pt=$ZBZKq!X(?GKs!nKpzyO5n6X?ASW+}&g6;ve1#~bNPd{iy~!93H23SJz?eHZe813jHLS8yGGddchZF*a2&~1#C8+%Jqv%}&$XIp{a+IauqVJBvyu#QHUj(_|Rz$-ze@_T~Bua51KTz6Lmo)dhH_CwFnM~L8;uXjrVwi<u`ybkDHlKm$Yk%mLv9GwT7BNfPnLo`Gchn~{Px=Ujq~d1}T<FlnR~{E}G*qdVsiIpv8d(_fvFE5!bPo-{+9Ltbt2J~cGOC*(t73VT4z2syi+`j1QKAO#oSYx|Gl&Jfj@Ne(&<b|3mu-4=hDB(d+QOA=YDLg=w@Z-h&__b2jNU0YXD5=%X+wl+YfzOEC^p#;G{eS=9gOlzL(Fo7EpT$<jB<EZh@jN@1>W&W0>*D>AB4I}07&3~`Is-@@K)Jm6&Lt#53FzpA;GU<k{H}hfCXG2mm)Fjl8q?x7zvp_%ppy25XYpQ?X)XW-!A>ogd(9#7U~?7A|_VK+O-Y3UIh755Q8VJzwvRp;b`Jb$f@VEuvs9b!y?8_RA<!iDT_#YXCVL5_rXt}ag9g$pyz%Tb)lTSJILB~^2UtjGTinT%&AFB{l$offGQll-BM#)-GG8d6SQLXL}5(-vL4e^tY6v7NKx2(h7*!B73E^j;?)${d+1((1nkH}&;T%BIaHBW#HO=)at6eUp%t#wCXHMtu!&2Nrgi!WX@kxHj>7JAX#q%Yd~Z4%fwVnfSIICQD%<|p+Kf_My>9TLG9`W+J<{F?mX8Ww_(!K%44Q|fmK?8Q1K=3P0?>mYA0$qhxj=HktPOXxqT-tZPSPOjxP|5#Q=ZXJTTP&asTk}j%R53}A|W*HAec!dLk6(WY^^Z!N!;7ilqRHj;q7x)yqt*76#o>o1_*xz*TqD)HxQy$TIwftX9_{~=SrwzvXsme>{wTxpREUcbChXEp6K6bZ|jBH>p0>8n#AB;<F_hpb@}~>$XQK-+xaBB7;LgBa}}pJFkZn%!w(ah<LhJ?P&O&r56mQ7c}Q3DJ7RyU6>f%Cl?=_e*;sGX!aa%T6>?3-uSoQDm|~zDjxunyOD21`WDvc9$Wb@u{df@4C(94_y5s#CZ@*9l3Kq<3(8fExK#))(#6qs4<)*>Cu(aMK{~m}&yke?(l!#pvb8s)R6m2Tbz*_0~FrxCXE{WXBdg!I|iX@Lw*fLbZS#?_IERAiA)L@CP4I+%69X{#ZAU5W`A8`(KIftC9zh8L-*#d_VQ_)-&U@v=L;h%4e@DgYw;o%j(iHigDT}!|utra$8E*Os0%VKZd5iBl65)ASyd4&Cyl>2vG{+<}E3A#e85r=AJv}i2)IUIT8Is|^&(DT1Iswt8%G1k13EBBX+o%qt9KUEVJ|EuqBfNVzYa(W%)b-W!r<#jJ{!$vPWSZ$~kLs3+9Nwi~03ox6jC8<+P1LzSM)FmU7;a-{ZOX7u)-vg^eUgBUO^y%)V1P<7@3?fWuB^9*yZc}cT^qkpym7qO;WDXLfZ@LD6U_SvJ5+V%~flMzUa3i7%_3##Du2D<VE#^FD=3-xo9x{{ZZVuwlNi<F*YlZ{0TEK#m9UC@f)~-Ij6k6R+9BJBB=3OR<J*HN=>5gq2Y9(hOEQHr&0!x#0xZJVz*-+&w@9e@a6}v1MaizCfEp^R6NF6|JT#u|F5l@l2`Qim7Ek-l7Rs>W;M8>Yn1l+doLhO$$yH<?A7lwUKt`l*bU0rT93KJ$xP@=Pn9mMBxkH+t)oVLKxZ+Jnx^|6%=z((f$1GWdrh^`NG(f#}e4&=mo3f}Ga<Z87Y##&hejogN_*OMr?%}9|LgkE{1^q+-FGpfla&AR!Zpa=mVNmkS)hNBdRQkCqoD%GpH$2!C`v*-kdx$e;tIi0-Wcc6<Vtka%TnPQ6Sbgod4ia(DhECLlnY0gOW``THMeQ(bufe@Mve6u~TF&~x?Y=#-?J5}OHc+L$m;*KR}#CzwsmtLr*201Qia*X>jL8}iiK1!;Ys*7+czO+*jXIq9Suf*AOdn+5W5-nVM%h;o99qrQyUWUz#29cV=Tk#$R20iXqo+);{2muBGsQD?{K~b1w!@Yu<Cgzi)&pi%SGSWLT8{V7IA3;SWns@+n@Uo^=bGh>tLjj{WX?JoH)AV8^ox3lcd3(+g&~qP*_2ncikHa|L?~+vh`eJu#vq4Gu(0HQi(Mhw{`h+8=!w)?5chI1dRf;#UpPg0Q4`j5H)C2%?PG{ULJe%P&^6Rs`iMiA5V7}s$(8CueI@5dX9JO3^=>>7iwym_4sX>nS`~$n1^x)GVpVz>q5m$yTs(th&s|@5#SaJIr)-1)M%2+SPwoC@-A!09qFoGIPvmVnMO#|(x6V+~;Q_wGE0W;#JIO{B^{}f9>VZe0Iy!%^HLv{>@H3gb38FG1;;&gWb&o~(mMbbSU7#<0`%hv>2hU1|@QCNK&3(r%6RPvpKX#I52s@iMLG3%-isAPyn1g#0fJp3|Lq@{4(BU(~b#>0B~XsiJqBU-wRLkp=5Jog6FmTHtcf=;$c&gyCdX^9g%E<u?1!Qnh>O)WM-HvEKj&=RcYI1$5LtUMpK(jOfn=yvg6#&8j+-|0FGzK7f$O=ahb@Evj2)AQ_mtbc{mH$}C>6?(n3REzN8-4LlrDAtLSMOaDYB*fOWcc_)7nHO)SCBo36mpXFxjVSl6xR}_ws?5h2$+yFO!m(;;oze*3m;Ff*LXA1u6WLwL<)d7B>&Yt9Hr1X8@+lYMzJ?>G7;)|Al^h9}qUO_s#}G>7p(Y2%0S|eWubv)xiBS5>D8<Q3kaF<mcF3ODgo8J`V2XvW&-7{|qZLsq>A^8aHujihJM3ZRsAMwNC<5-U--Bil_`aiTbrUlNeb^A8B=MfaJ;FAWT3^sqQicZWW(s7xj}8-<HAP9P;vlR>*%EY%zp)HF{TsLQpyFEl5-7CraAwkK;^}bDtd#I}LA)#@Rg!7*WO0rcmjr$W!(3{}>Yu2e17RjRO<<xkbBLncLXk7Sev&YL8YcG^;fcy4_{p2hw2Y}TUz`_)bhZKFRE&ccsL_8~CgViImUI{>H8StpqYv$d29aghkQjQ4r3S+SV6Oe)8)b^3Lk^`P4_HWs_`@9MZV{U3tmjd5WZ<McZq#hyI3@fB@g&HK%K9KKDq{+otso<Id8j-J70*g7yJh^@L%A1OI6jt#m5fbi5}>!fJZ>!1Y7I+xW4efhOGy4KQWce9|C1}2R(hF6EjPI;28Gt1QNKe_*;onWv_KdR#eg?aw8X~uTx>1quwuyED-Gy^1fc;9bBDHBZIL(O7xI_zy49YccPY*8S#)GfM&z`JQ6v|>VhCP35=5#GQxk}q5dZ$xpHP(y0UR>mZ`a*^);6J6Qe-exf&NIT$lAQz@G{5X%-u%BzSHOv`X9iEEki*A8$P<wn%4u-oFJy-#8@ChwCr}y4irWC(SoCUTS%3coK8Yn>#+dMd6;!TZ^lp8P2&Apoiq`z<j?9>)fT8x&^9HDZ8vMD!YXVd3(Vs|+2MV{F>XJo8z{1m*FXsBhOc0Pj749~B4t=}Tabua;o)z_#xe~JE1j3NPnVe(R?zp`c&wZu0s<wZ7d?wG2!T$X9v4u=Ll}GuyTK#V#KmXE#w@1AXhlnl>QM-RCPqp_yO<Z&iG|Ii+zH5jqM!F9McdoKD>Mv81+7gCy=Uq!sv0-4F#FkQ!s^f^7SFObP?8&m>fNG+l5>>xad39$I`W2}K=w!L*{hHT6Cd$U;-{m(gM*r!ptohUF6TWhIfh+@$^J)HOal$?0qqXt)jhYLR9HClsS@o=nrRCD``GDnGgSLUl*j2E94l&-?G*Yi@JI^d=~d4DB`=KHBEIiYASK8jE{P?hnrR}3oY3&j+W?tMs+cHU@!zK0sQiiV_8THVh`LQ73QvUb_#O2@0Z3~6kJ8vbZgWXL+v&&0K_V)BW9T>EB^jH4#3u<s*5G`M-8^LnYdBE^I`Hpz!$z#}HzWhQbH!p$M6H$B*A*XjFJJrt$o>WQl2Sl7G`3yO7C?G8aBpO~c(K=%@ND@Oz);hnC|(s>=e!;rxM8mrd48L>1KI?pVsSx06U#?p{T!cg`Zg_V9QhBwGgy!VB(t(Spl%@Jv=9$qyvxJ{#t<F97X_@_rHvDNl?z@KaVbebHPIHjUfs!zO2XXsd<v@J{Qg{h*VnYHlQHf)!9?L0t4yw5TJA;(ow2@@+Hk<;?jRNqCgq$-Moft^ipItRiD?T{9sx8?j(<5f%iNfvvoG(Afxg;Ao(axVzGhm{mS`V&_(8nW-H9Y={yi#A%V@-TB|;s=%ajWdl+d<r1|J}60wZw_W`o4<0L<Pb&rko_8>dD617`#`4!DQcSYR0E@|S&Co{*z^zjcfFlZJy70U*^(9M|4ei9;9;{Kt`kmWQ;X6BKjT<&^z1&w<h&(t_qv;l0MqnB4m@CtZ@?1H&v22I>r#aggF(e7)CH<K)tb4*5bcsfMX6MJKc@r$IyV%z*|l3K4i?wv(-%1+sE4`dcSeF!vGkY@NPZ-Z9Ka-H$LlFl7ch{`dIl+E$%s8VKl8ZJstQxWVi|ASd$lA?N1-Cb826^bV1NUx{R9y_9Ugg|h#C0GJZeYq`qE*JiGH{-*5TWMF+@{q>O1S=Wewu;>*@oOAYEGxkEYCg++S*qY9E9M?1@t&ePixx#*H8iv5SOgOJ3sGlDmYZgbv4!K#g42CY4yuvOKftb2@(*g6jMc^9CU|fl>dftt9;I((c>|Waw)&j0ZQU)3v8G`{YH-mwC6kG?SfaGIj8Y13$&{mxpl#NEdx+H?fp4`Ew0-<Aaya$9Dz!cx<g!^00k-xJaOMs_<NuqE)t*677&|Iosz=Hfhc(iDX$#U^q$wGP{%&9u;m@e4|fUOFjm`FpR;l;dkYzTN|S!FG*hCG#{0fZV`^u(D&A5V;`Ldm^IVceUbE^g&M;zm8Jg9^M~vF(JP>SOcdOatCbFl_*VSBl1rWj||BBs2Sg1#DV4Y_5IREx2<u7GyO?nQ5*>4I8W&!8!t%8IhMOZ$C?!0Zb_&qyp1B_D`~7sTcK2?3n*mdtZ}1NM>xeudwIg>w~%P_iB|9by@s*mh_NA$<~bfcYv_V5z0~dbHslIc&dU4UdS!F@MAy7+60cpnlmrrd+j=rm~Uxt5wcX*vKWDLmu#6QxNh#tM>jdQYA@pQ6Qqw{<9?#gBxB(yN@XJeF>FTZNdk}%0rv%knx!@>I41-ixTgBa85ns5#m8(YR&}?1V(XQ{%8eMObtwe7$?J;t!n@A6j6d2x6z<;rcApoog&ad+1F6b{26womTa@Qd6n6s$Q$IE6UpQ>Wq3Im0ahCHF{WZo-5SNjhIZnJHZFqO0@F1p$Lc5D48q5fIGTZ9{26KaZ?ma@M(FY3npnCJ^N=lMjV}}WJgV1M72YDL_LC@C)8@FwDABmZEAW8U8DwIk}*YHc^y=c@z%a{~&i$FO}bNO4295h$#*VED^Pz=L}c4spY$4CmBb?P#rRyI7;Ne)81y-rNxYnCM101ip?+N1Ub2i-rzVXk28pl^fm^BQr=!I)k=u!MbV9mCOGbGOozdNkD}ks%#kQ)Xc*VGz_DsZ?C7-?BM{CcQ`qp}VpuKrV&b$<dT4Ahuh^ljkP@@P^a-MPz9ugL@v0Hf$_^6lEy3A7=WBuXJUeQk~h$kgXPlNnAWq7}_Hd>>BbAZQC;xa7;C_y>z?^lMj_8l9MbEO&OsI>p>MJNHX?=1baZeiNgbn!s&UIV){FsT$O^*QYp;mMlkCHl7R8fLM(XCSS;N@R+?le=__U+vrISQ{V|XzA*14r&uih7BCS5Yv<p&J6^~X7ySC9my%`K{j$5y`f%^*B<K!QdJ^_{`{oIgg&%FpeXSZdVU!yA{2JDg>aY><aX{iv4Pcepr$vr_-#@wti?;wXujF}PSb}VSKdetT@KRjB_f_6W^On-pHiwgQ#kcW)pOrxT59iXc0{T^PGNRZ?JDo1Kf9mF{GDl9<1aGof;`_XBOPyMN<{X8I9p7!SMos~B<cxnl2Gi*1}NI2~7d`x+EZW*X+?!bs`BX<NF?O)WG5_g%~cb7If^krp@u6RQm8vOY?(mqQy(k`x;6ifXOnyE~HM__qQrfU>Ua5)=FNC{%j$p3hoL~+wuW`Dx}6*)GK)&_2^7qGc5u>u%#_oPwswfblvGtyLiEjX40;dGhR5EK?aoGiUJN+e33$(u!x6IOukhGrmPb>XP(M-+X*gdOU{K6v|f8ll&yY6C-C(f3{m<btxzt@ljY?y*ea8KcWfRM$h$h@s&>nnsbb0#bTNjxP-g5oStd422|Y@_Cr7IU6;0P+$n?AIGPGt=#DSLw?p1Z!KUGHR3BgWsKR^5m(UW)}AH4N}m9~7Ei*X4OOqg`or)Z{=L;`TQPDa@XRgdX;)96r(cO{DQC78qu3Euw!cy?vra56w0}I5R$fX>(6^3|)&O*mb2ud|9YOpx5^hkYdnaWP1tEYs(@=g|XfoMWo6<Jjs@mVtC|-6zdy8ZgrGXz->!_{|DiVXgt&VcGr=qdpOHFc44Zq3S1lYY19L_sq!8>8)h1b4MGP%-QYeNuml$98r@ZJ50*pC>49+dzE85RNw5ESQG3jp$+Q$<f{-h?54puXGZV%z1kjUE2i%w=ds4rE3yZ`Kalm4qDZ`d~*QOVo@ycmB3rUh?BEq=W7k$lQbmqo!xELB2b(R9wN8SwJrYEs7Ra0)jp?Fh#%W+Qidj(BkM(rrh@7Ff7tVgr5v~?J5P5OQ>$-w*fZ1pH_TCYE|8EHT@BN6}5fvvbXLv7~!x0ZD>*K#DzbrAbKy;fU0<6k-o>Vy*x-zdZyV@efC$bj*>ay@R{rmT=ur3<RK{FOWz4A$E2I$qDolU-$39P{k}?u93IJI5vX8P8iJE}zaalbG$w(ZM)p~iW0kaVx_k+d@n30{A2lGwVBCmkG=frt{!midU%PS^OX)ljrc^NC=RY-|(ceF!Rl_FkyfXcg<x`N@i?%swNlon#N3a0;9i^<kSLE<RKw-zf-HGqB<9MVweXcrTcglTg)%$8LVpzvaW86Mz=#p%c=~g{PN1??Lh)&K$q5SlY$3@Ll?MX{Fg<m-{Vx>%~CZUM=9|^$BSfDzd1NErDAJoMy->Of|D_yh&-FqhkOKM1-7?V|zu<Y^hk{B}&ace|F5rti-%ngf0SFs8(x|3uHF5u)tysF$}h=`nSC{6@iltkRqd&*c*xdmJA;6q<N#LU+|7JdT~w){RsT@i))@B$^vRD!@tz8<+g+pwa1BM3Xi((N|UVtH~{XhyBO$;d^b<WQifZJZg_EM~K75+#<Rxqt*m0`*5W`V)a6+C1a0vrU&y9diM}U&S-uuQNB8adt6-csL)p%Txi``sIQNDM@~04W~Fa%+ImqQzbf6?sC3k`oMO8w^j|TVmxVd|JcB_=MRnMuZ&hqPDLaz+v-K67%NHfQ<V5ukqaDH*9O;#Miz0wlt&?r=D;0^qIv;Si4*bwoNMJ-`Xy*R_&r3}m*iEln@}}Al)ji43$$6>t#@KPm4yZ@He#a~Oegr-QzYQ0m05jkVICJ$6B_)2_{I8;aaW&QBm3tijBg8##ubmA$D-_b{wyTQhz+NrcGehidHUXp4jJVO<%7l=ozn7!1V9k+fF$q2zR|?=?sKCQ{OWvD2Lum_K8VJwXH_gACrexk4Y0f|gr3sIDmy|hV0V?Mh1<ZxUXXtO$7iWC1`rdoAR+S)<?m}UU9`Lu&+8xQ<wcW(FK-f8mw1>~SV$>v^8UQy`pudD5R;-na>cdMVp#>J1aTlbG5=V@kL*6Xq8{yDd%jK15bK8sQW30lKf5^jbdV>>WNCCy^WIO5`VN7h$}<b?-s7Ql<1{}{0AmjOY={#baBi1hC%k5^;p=wOQmJQN-@(Dn`Vv9`fKsJr-fukqt5J2lb`B8&bFniiqday+<ykMeh;)*0GXtS`#gl}=RU6z_u-4(<k7YqO;nUDNv^oz#fHn?P#!`F9ZH1YlQa4o#-Yo&0ox*pPGvS&f39zs_&A`D*&vKGBlW54O<Z5XlAjBOndvf$3dIdAnesNGs(Ne~n10)u!W7LrN3#)sH1QYaaPq#<dTdZ3%T9L~0{mj?==xln=8v@7(-hz}%E6;w3Z~)?1-h?_(2Kmx}g#fheH3Qn>t8@2|J3(b`nk0}Lu=Hy{ls@b6XZ;8X28Hjz_p6+rMRqY36Ex(K<Q}hqj1S%VMNRttG;(EzQ%G15@XF_2C=DHATX=h}glTrX^guvz4orKY_H2?1fv-_DPRrP})(cWORgR1{LJf@sno;jX+7K8H)gehmDiI&+MMmK!aZ=Zck;kEB7Vzqe)*F)xuAQUlKn!?w8GpSOc?>1e=qOyK#ODl>H=u=;VZ;VudXrcirLjq{7B8-H6+PE>YDox5%&u5X!IzVn!HzxHT#}(KM+#pKoqkg!oDynK;3)FO$)y~he+=SPx*X~bH+P2#ho@tapl=z1sFQReM|o!z5@rF%F%h_JaOWxxN&jfpKzllwZ%^Dpq!N*wB8q&IDWW_uVF~BH9oPtxj1d5qkfG>XT~Gr+)Jim?)l6H1K^#6qiKNH2)@4?)-@&zp<J3E-UT-)V%4f`ojnJpqh(E#rkr12z{~Yn^gp9wh;DALPQS6ZR5!C{=el7+=Yk3;~6Wj)cKsPKfX+##$+{So8$?&QWZIZp#eE}`V5>=EuOv>3XAXLD*BCPzTSlHq~w`t=`X7(CWHm5)p5z1|*S7RxwiGCu6(-`(P7yN6_wcY7pe+B;D!CzvKyIz2)%|~Z4NsASCZ!U$z?9=?}!NIc$<xrrMMrJ4Sj|sE*YOjvYw~Cm!=%xxEee4aJtWl-IDi-Ezd_1z|q(|U=x0<D3&6Mwpa4274hgjYjVP2gqVrjaGN*f$1O--m3v)B-dP~gaF(?iEcw$oGaW;xoJZ5o((MF715oEA3}fIIf-?aoo-ghFCYtLmcNbo|<zet;|H1M?^R8+R|aem#lrP-@7*803+m2S81s8|33szKK|+Afz9fsYq>^$mJQ39I0?)j%U-}+{Q8yVA;Bww6o#(?=yrVd(it4+t4UqM_>XWdvmhIPeyZ{%mG0IC}+0#kr=$Tb+E2$N2EL;4xYvp?2W~Y5VGk2pD8-R`!OM~S#V-jd4$XPfx1ycs%6OPJu;Ave^!O`=_TJa8U9Osc5N_Zf)n$LZA!DS*jz=h0%PT|b6<5McAJNwP=+#42FJ+KgPTVW4Cn8W;8_7!J*lvNdp_s*Q*NNN6YQHwqv#ckL|7*6C#j<R>q+2~xl@Z0vG6QG4@&H069zT<<vy!j8*LwXUO-Z>UzFa3Ps)(;^WB8U9K?M9N@oNWu}bpYF^w=x8dj#cc;rIMo0L1n%Dz)^rab;-T!wT0fFKF`aHN}Xis4=kKHp>8V^JDDzo22upukZ((=0~kvQ~un+YTH0UHM&QrrZ_ldT|p<&TdKxRBXWAn;qYOmybn=45N8DwnOpr0W<2nh`;BfH$Mm}xWbiv8Ji!d1b*&lk~TQvibH3&(r(BO4?ajjzXF|Sw|{Nfit9y&YvxL=pZ3~tAb`dM?u(*i6Q&m%rZYMWCE(68rx63OU!NL0u>BO{=r%$61)EUl(D0w<x4WQm5d%(gf8Z*iMKjd5FhAbsXW9k>B@I-k9OwNI$Y82o81NkY9(;j7lq9gE@8CYxeOx%e^k}>6#;KSX8pmn02$U4rKpDP!qf5{j@&c<S4yocninmi;rKrGX`Ugy^3Ia)g<m@coGTVPgpKI2c;g2Cz`Rvc0n0IplXt@H~2jxmKt>T5GA`qC|rFIn=x?n~f_X}7c_W|!$6)^!FHSDP(uCVy1DT#(j-i!XsqVJpZBjmUl+xTM&``|KzlrAz0k-uF@y*Vu=>wE}K+-JCgDLP<@(g;_rf4rz<2?N$%K>Ti$I^kwf$}m*x0R)pZaYzstWCHhNEdaz((2xh7oP!~JTtmrCwWN(A;*b}RhKOFJh}OdjH28YF<YQa!6ROd+ao}?`4n*>C($+Fqpib9B^Jm$oHZycL741DflECJA=I|Z9@*CERWa9+lY)j4U?C_2jUGqV1moOBiF_Luzp(2N*OsCZElwlj93<u8sG^o7moXCEPnUC5oN7_`*fxaa<Or^4}QZecYrt_|mzP8d4d|gt)@dcaC@eG3oUic}9;y1mFZUmlje}S+|+m9sD!->ix`05@LcfJ_ACWFfXAw02*Zi?H8k&gLLLHiF0f<#{MJpjg*rDHk?g5sdGk1ea~t+OwCW$vuE=YmTQ<&3dpXb#3vod(v?MX<5LPaaxHRM)BcSp{6lI&NEepB49wB&C_1bO9l7Ju3qX$%n&n251}Cv}}$BP(v*ETw_EZM3N3#7X8A<6d%J1Gd+!6mxsAT4$W!>CwnnXh~p$vK2vx1pJkF&+Xpff9dHNnn1`7IaTZDspv(;zXNR36Y98KRZpGL#xl;7QJTS;@{|~qa)KSyd?P_A!=8{=0o7}#=*2L0$Y`@;4zycJq)-o|LSt8Kz+<_qL)`iC&R_F*DtVk>ZvIF%nrno@yk6MU!Z>KW4xj&tzBAcxRdH>MBMOed_p@|UnH8O(;OqpT&oEcO&jhrFw<K0@geq{hX;#LM;XlSi58Y;m6vrFPbgwsQpSZfmJZ<1qj;*CU&t~h=xClVsiydem#-C+(?q8mEXN(g;IawO+ST9pkZY|MCMVKN``T_vW&ZWNm<ZjzZJ2uYUN69^<e#zO2<?k}LYEL?13p>>sVIyOabYzTei$U5IY3A7?x%Zw(*gej61T^zw4)FF!Rg8<U>;;nA2#zH)1S)n4wVt14FAs{wDg2M?>Pr+<jzgjmWMyikYlpWoBU@3rK{?cGG$uu`r|MF#FYi&paq|~jcJrI33Vo;X-Kn^X~5PItXfi3X?Ex|-$s$?DGS??WDyAz-I(B6Upj=c!QA_xZrU5BFG$L~WB@`kXc)ka1Zv0on36qk)CV1JHPnkW`#0c|0iVRA&HFzDwZ{)nB752!Y)8JAX>w!ar}ec-BkAl`|R%mh^h<<)ZcI*2-*O-mD>CDK>~3_Tw85d%&WxBwH}NMA^^8?1PP)&v+k22Xmfw&E`}xPn8?Ov{AEjfs%1K;SO-z|pqT=xFxl8tP_%NdQBE_QjA9AZVcktYu+_(o^Bt(}A#58Xl+)w@l49ztniyp^7RFZHInTq1gM0(O2lllgBB|clW8Nsx`&!31OjxXH(koo@(}|^eH@M9ViB+HE2^89{O-hhotGaEz`ll8I7KR?SPX})0IdKH_SemvC#Tlwpm1^&1_@Y>@*Qq$q?*pX21OlOkHw%OZoyuq9W({xeAm-qaPhyC^LbjOB}5XN~xWQ+@4^ghJ2-wSP+pPC_7PY3Rv#{;CLjBuesT0<kN%J)$MY$qmx^>kv-)l!j;Q^r!Xh#byUJe!&1uly$dNjaoJ1=L0^u_jMv}V#NU65+Uz($;|%hNh)M6dE%f6GRF}DtgNBEFv2IKeDgy+em5_$D52!`lpfDQ%>?AtJ<Y8T)d041$0+|VV{ml4WN^CgxaMLxaetaz?vl(reORItfEUx1rgE;a1XMPBY8+x}1{YE9I1dDN=9gl1Eky!+X+y7_FX+<UHnFKA4Ef!`;J|Azw_5MCiyL7X?i~S;Um?*h`N|2z-cppWo;UNBy&20;*uXVP`@`_Ze5}5H^TKqaWq$#0<PJ0RSJ9M_|Xh@ihR5;;$dEhZ?7Y-qJ&~VVKb(*xaX8M^i4L;^Ml-OF7Cj3evR*^wkfK!c|+;?R?CdS*U%gvgaQ+mlxQgK?EXM&h*1nJ51%+fg(INYRw7V>nssK?WL`BHp$ro-Gn(v*twq_NafWySoGM-Z_-T!Gpl<E*ChFq5X$2-rhhAF?kjnl}T_$#4fJPjx8rZ@gPW=y;>P2ANknJ&#RPa8z?#8Gpxzj5B27tdT8ju|s(mqt>w3BNt1`j5HJT!SMn<ou+Z>9pe>D2thaxSAr|)fo{eW#!M_4;>xgpyzO_O<pq$x7k*Ycd*{Eytq6*t4K>HmB&L9}*NNE+uQiDhcr;&}pJ$91B1$hkgTHw4__Alp(|8(oHD*~Zr6QM9m|t+e5+Aa2m54pu1#|qmNB7Xi*<e$SAM(<iY*V|ucMBmX1q0z*D4qS)@y}~#I1sXm$_z$_aH2EacLkt;z9rW7=@>N7yzMppyQ*L(#$fnuxh2Ab3K7OnJp`GA8T1h36AFTfWdPOFAQ=_!59b*h6L(Ar-HtK;>b?sXw9I)-8FLHrqN5OvJ5uIt*<E7DLi$^8c%%B(mhc5i3u@a&<&2rbNM@KFbXJrk<^cmd-36BB`~6*}Jfb*T+xf60APh2!EN?w5!x5<HOSqu>JId0_8c+e<TEIBd)JE3>muNh|>^nr|tp5r#2hY2!31uQBAW_ixZt^iBUYmF4AByp=k8m%^qu3#z=ra!b_s<v?Fgzy#qAdMtc5kd{luZ$#Y|I2<?(83JaoCDv8b7LbtpKQlk}n*}aO$x0_nMg1`hTl<ivI(OWLNREV&>plfDC_W#qsaXDd+VINcZL<zSdTeZ(*TqtX^c4QQOYNlMwPTV^IayElOa(2-#?n@ubv5EjiD5aSr45JUGiD)96#D2+?-OF_79PN;D@S(Kw8{io4YjRkKdDdrmVgLD#{Lmwr5rS(*k?=oSlt(wnwJP5<<}Up>eyCi^n+!3u{enAobf$3q(RUnq*GTU2HvmQ3c@H%4|3YZK-7uY=+~X24P4<cM<9X)&`VvL3W1@NVOb2jgf5?3V30gL6|IMN?1BNjO)x_%jj6^&uQkjjm5^Js0YgEF-N4a@M(y&qUv3`{E1jz;q0CXy&O!XuY$FjMq`}wVDUVWZD(+jd0);hC^01ECPEgd$xhL#Uo4v#+W$dd?%kX&S(h0fujuIULVr2eB~>O;j`}9$0(X(4om8F!du>%x`lSkw}TpZL<@Og@Y6lB?+^bn1LRgVjUST0<3bT~E6;K7efZP$dY2_8N8l0MGIGp!_?|1%NlA4zq@UOyYNYAje<nuoq?>$!Q&H~6i@8j13rKi<F}?vKCAGp3Um+ffVi3d8<%EaUq-ZexJyfu)E9bG)+{Ydi5cbA(nr=s^;9$gtU8S+Z%qU?xrNYznJ&i$NkB>XY1-ZU`ScBPkgEFN{n(8o)MX^W8dsUspIaMw;|A$I(Ds*#tJ`F4Xu?~R;iOkkJO5qDQYiv}8^QT8_K*zn;i{m;{&~N}cG57uvfDk(7O>-%Ewb&i$Dec#bI~fEEJ2Vicu%B3mJW#)W5fG#8ODG=W8@kyv`uHaw<`3`Dp)SyLh)KH8SbWnZK!aart2kKsw$NLoYaQ0a#G{XVxML_z$M#>7e3}bb6{j2Oms{lCrL6{0RqHyoN;+(n#!fZonyicmOO((i&h8hhOm$W!Ay~*pnSF((4KFp`!5{P^Rf6N#DiwEV@pds;?|cV#f}0pTv)rn1u}hol_Tet$hD%Fbe=2ZjA9}ax4l=s#x^|-`2%Qp<liQQ5?ch-BB@4P(6x;cq2HzJjy*(U^FF25yMv2CS<^?RJbe+{2yf30^BaM)qGr4iyDLRNSkUJb(4emB*PdRkYYeKuFwP7zIYGthn@o}j&`;Kpwfw;9u4h?MEc$pL1y{s0zZDog9)Z_pNa3R$j!i*0`QND4sFYGqW(#e;A()YjAN%e4O25LyAw2R6w47PVv2E<hlnvQ*O@oE`nG}JuWGg6EYy{c{bWgcyztE$R6TKj9cMy^f|{XhNt!@cwLTGvKcl?dzQE!eun37T@bL7n?XYe1sYW+=H&tCa9cMi!0;LM?Vz6?{nbSWTjddCQ*_&AhLwOcovQlc-lYhag+wuNt<3WB~maE+S<R+!&;8#ZTlHqX9_k@_+Kf8?c6j(W&<doU$RFGV~#@0MOe>+C;zMIi{ydZoc4C6KIW5O+bj-c}gKP|4fUKk*jF$#V&gP|FokY9c%tVl0+0DB?`_x9xp~Mf<s^s#Ei&T_mzvwiRjNjhi=qdmTSPkM)PlR{&2LyV17r%A3PesCvDMjM0jBlJdRHDPZD4;CexKy^A<z4VQJbu$cDupk<S_&rQWtLG5f6zRU>*#Wp>(%d&|ix-%QSZf5iU2#>EY2`3Y$T`JO%&qCO_EEGOw*rJ>(G?xT8q50YmoatO!-GskHMR2pA$f4f8Gu{YqD8X>CN;p#@O95hEElV;-r+%1JOHWd+jTEIox`Cg`)5r*8#9f^)9E*2#<V*TE~G>lXI!F|ioFYa!Y^srAqaR0W5$73~k;6(I8w>fr>ahO1v1Kq0}<OdC_?-S+a0>wo-lW-P%eE=$<f|%7Jxe#s~K4<SnEhqrIRkMj_1aTbf17#WLye|$z0s&ytzTU{Y=pPUy$Oc^E2%U5Csl-lGC+__%Q~$9S1r(npQ@-)@x=KQ~N^-nb(veVsFoEjmVX#nHxAb??Qc{wP#P|uD!pNCv*r39tsecZjXb}M9J34vtsT1TM-eksWH=mq(Ng>=>;4s{t-;EK<q9IYu6=f+DWzqr;S*sLGcrnhV^cUvtGAs{t@aqu<h*nhllrDQn=LdQe<)ci@<eA^*P^@8?>rqHW>Z7PD9ce@-vTfYoebIwhF=RfE4Eq3fDhEiNKMCmp$b!CEQ4FnH$F6WKPFUG<QOG_IOcVKNnveH5IvqzCnHXF;w!SjQL70rTT7e_YD`Y5xg*tLqG1R}mB3j9!KQYcSm=Ce&>swWEE-^y;gnIc^J=umgML`49cTNfBpDO$=v=r^A0{um9?oXdYsrxJk?FWAn@_W)(gM*6E_}x-jLmdIocTqZJ#d1;cXOHrL<1CcBM%6eP>-xf1fO*U|it-BTv1PFY0#sgN-ob}v&_fGjQU*ay1_dV^2o1VTc6Qa~;aq^-CU{8`%whH_ovMRP;#c;<ybU;c9qnxG3Vz{`QNI5tyddBPy(g%SawW&FqOO47;)&qA9o>+uS4j|r=aJ<FniW9*daaB-v6PH_u~*7xza46-fi5C{CrrY05%5q|1EBG#Yy~~U_M@Pq@V&?te61Dum*7j+$Feqn?Am|Rh$*q5oSSFySiz<&b)}Gsbqez2vymG?C=h|E?y7)<U;j!DACG|(PlzZfhlHNee0q6Q$njMWA;H!^V(38od66~(-?IwG|Lq0UzHAEN*|m*&86)|eH-YsnOYz2zyg)7>+MhX`Cu2Kj$}6$}-2Jx9pJ~lW$cgz0^>YxprQp-F?^D`B`95FKAh5{^K!%lBtyMc4<uk*`DPPbi2v8GFgKY8Op7mF~FIfCa+$$m*TQq0yZ8Q=lnpuK!gIs2do6!4=RReUl0g8(t89X45(*^(x01QwFI0#x8EEv!!{6C@AtTEKLw}_4AM{>ZPnDEDVGoCU25!t<IXG+_YBt>K262Jffjt7PTj{#=^J~`;J%sGl7X#_UX2+id4pYu6&2I>1s($gF0sVU*M*OBgeG6LN{=$!tH^1a`CJAZ$*lB{|{LS;{(Zc4rfXLB>IwOS?-HS(aC$U;J*L4RjQOLZ~Aw%op3EbC3ZTQG_lNtMmZi0${nX+*i_4-a?QJbJ@S+q6v<9QI{`R8RbI^ejuc$L?9|Pap;gsn}y%6Ke@tSfC)v(7}|g3Tur&Ek1UcoHS_^a)AO!f}zd;k|9I7bczA}>Hvq@(umS&4kM{Kghmt&g+d|MCOq>B#;1ZrE2g?I>e$r*?Y2pY$;bwTHZmfC)Dmeyk_Ux#yuDRr4W6oiIrT5wB*C{B#a233MV-rYZwOm;v`^kdEhd4sVz$F|-Pyuu;BZk#3RSn>9De)Q58eg6x4~h=tD0c*<}X`^+MyY95IVS{x@>(JRjHzwz@N<<GUYj5@78r&Vz`!cRt1MtIc9IB9Qh}L43h>Y_2h)>w5w8aT=^L2%DPfp@k~xEcExP%&=IiBozG0)Lg}DVsC5<NdSf}5uBi~$n05K5{u`w}%b$1T+m;WEErP^#c{!*HE#zVlc3&vQt-f5iP7&%hwJO&Whsm&WM%l3JsvWG3I5r<OFJ6a{unWU&gQ7@PJ06KHaODb)irL+86lGazv4!jCLahiUqa%WdgFO`-(Eq_G+vE~LmN~pQ^`_3(Du(K6^2ZHJoOd@>y(^2&vLqyw<xr=u=^+}i8G)mI)XMC(MCgXfducwtka3c~A}g!YVe&!2fD<D~0AK);WWvON4HPJ)R$3T#DaP2YXK!e!o=)9x+%XvqW=g!cS81`&l58}GG1(X?*;Go#v#DH5ss+UBrD-XV$W;X&P(9J$@Td4egboykfGNu!5e|(yb>s=v8Uob{Vk0CYvx7m%!=Vm;C>0zv#8E*EY84!H*V$ST#Ij8-S3&W;ei*N1-TMVLjA%U`MG-Zdht&Vp?6MCkHL@;M_5RM><Do?S8(R^a_KffEdHZ*}_w}__J4oCYPs={mCbC_x2K{fw7MduF?;Di8Qf4+%(@o;gH2?dXK`ifuLW@C2HLqQ|r;R>m=Luzd-Q5k!j<R{T_HPbi@J*Mqr$z+yY*`lfD)MUO(c62YPBom(bcPNuBDZY6&l&UyGgN{W2S*D{fu?>I3tH<X?DiXucVm~+#df{SD(0NmTTg!>CNC4`gmIH;`BL)_G2FWtsb=FpCk1LSXlpW>H%m+?CvNEEXiBQxIHxo8_7iBuCSQW^cbhbmp&AaIkrSVM4<r3l7&<Ui44Rv!ElH48_#eyI&aut;On=186#DX1*y8(tvfU-!(AN^em(5KG`NjA88<jt!JA7|C)v&ocQ-2OhmoPr&=M3Alm5d9G1QzKr{m)EJf1}TmrT6O>o!!HY8J7>^vrli2&CxkE&Gl?fiS%1`J`?f4N5RKDRmV*!It0t)-!a4KjjQlcIl$~mq*i6$jp;U0lu~rpV!r>`eZan?l~U3aRZ(k&r)`LbEB5JKV4TxIpAXx;tSXfThUlZp0P@(dxd3ShP%72X&2#$co3&DSMK&^MXsWe&*Cy7M!|Hf=>smKvi(MgnIv^kf1r`{{Fn}@Pf|J=~FdBpmN=9~HU|c}xDD-5Y03l<av~M~WF%a4WX$jN-RV4t2*owQJE<SeCHG>i&;8#%mq$G^1mko!^l!wPw{9J_5pq8s^17%&UqR+dw!L5g~3aaA@9URz{H|u)#FTVRdk1ke}1&z4QZoc~y^Uh+kFU!D13jrTYtx$cFxSIQ+W^eSqd}LFiWl`-c6Ry0|T-8+uSoCo-LTJJjv|)ogp@h4UFLUv{X$yJH1qbr_YcD>P%MH2Tjnp22uszpJI{Bi@cK1H(1K5*(Fp%fZJ@z6<KiS;lk10;+&>N-h4j=7ppYP8w{)V&Jc#QkYZlRuPCY&7kaArKC$xIljY|wpOGbfDwel?oR#kcPF9FN{zaR=ccMRXZXf&&=?QpMl&_)$$M2a|TF)K@u5+n^%>b1(oH943=VWD<EeOT#pf57gmFR0_`o#7H$BRuLfsi3P?WP#_=xGJ*gA0BiABd}xev{33>0?hx?l4JMx7MHBrv@0A0=x@~vOT?}&hmbGb4JQWs31%BsKl1dd4lci-6_Xwqf6UK~hxnw#-;BkYIhlK=Qh=<)Fmx2ZbqGxyr2%psMj5@NM+D9W<uuzs&#1^oBne^jrVeb`L5T1Fz3G>SItc7DqYK?4d5WtBZ&xS34vP57EJg%Ix7an*7-p}fDMPcO}w-7KG)!Gj_teRizAuHvhqk;aFzlaIkpZ+MOd*qL!9E5}z7pcG0BcD((+#)<#hrh~tm;M!IljtwEA*bC=$hr*zK;r`#b9R8Njpp-8>-O4^YV@0jI66=agf4MbbHc0o6bq2Kbls=JI9a4kg%-?E&?d_~IX9q|V`MtsIJAR4%p$Ql^_pj)E07j5Ra*R4$X1mFH(c{kJOJycB83_CCPCbLT3W`8SJhm@PFVD0)i9Zf9%EGTW_tT5R>5lFZT7h^vCx>O-<K-w28+;)`mSvlu~&TG5i`-Mvan!D^QBFP>j6K}V8-NDSLe!u8eeO%U+E#rYl1}w1sw8i#fdUKna>p+brJ(9E!UUU?MX!G&_7G=n2>_T7qjurE}{xL0Qj<^1)W`Xx61?2NF$1Wabryv`9G_M(F-`TEZBly>H$y|jXn-OY|elu9`CbsfewC)^W*-jv9C&f+c(c8rS^4rRm;IIs=(0`+nuuM@7+i(Ol0YfnB!Mw5y#dewbGrWl?B05_Y*kmVMbpo^>}13Ct+O;cX9$pt7rivIt8DL$fy@aEVX#4mA(kmhm)1s8*&uOM8bI*T1JQ1gA+L+T9oB>QG!;^?kYf{=4>-4l3Z#u60gHOY<8!^Bil!_Q%Uh{3h?2&x^R-uVCy>Vb?J75;g0n@=}X6xh&gkpA<iAh<)OoRzRw)Ugix@FrEUVBYvdxfYeX9I0pH+6ffza09mT|VNSJ(NXO~Ul0dQl_f#@OoK;>&|rf@h8YkKKKj0CsIu6kH;5Z-$>4-~YkZO7w*`$>^Nh2#-ur=V?-jrQegk{Fy~f^_7yQeeO$0yZrK`cY#t_p0r_ZU^Q~Rs<_$*VGcX`+{hH!ET(IGE=m#d5b`Jl?Q%G2#Q;;rmnh3MzT=4)AM*)Djl;Z1tmh`G5%Ck_7DX@+g2gT0lDU+Xw?l5GOZrIC2&u_G)mC#2hXbWdm4$#mW6LQc@+6B%@`#xPEZ|g&IyJepr=s*{z(<K4>^SqX;IA8{5MdPWeqQgIR6T=<}RX`y(iSsaNF_lRQpbNkm!wmH9rQlS)7+=&GAwzNBekJa%2s>LDF^+Og2H?g*JpdJl1Uy@8(<m4$KAzS{-E#tM!$hXSkIJ78LNAZ_Yupm)fIerUj9{rOKBEJPoEEbAoP0%+O?d?5XuxOxvMv#8tOa>uP)a3Mz)I9ohuODl3i-qTeL`-fMo&gHp`f`$+?4_GPUi@!7;gaZQDMZ|ZBQ*cm%ucM%Q%6afyMf<&$Z2<E<i+IPd?pl5lz%1&A@jmDPs9+}QU3fHKVD*unRsb=j7o~sfCWW4)%Pa*AkwNwul&jE8tn&f6%miLN^(bx{avce&cRit%$-r@q$-ZO|7@Yxnl9-yFIoD(YSOIth|aDmXA)h2u7#lvBk?Cya#q>+CXk=ushItR+QWqNj{{jqgTw&VcFwDU$jK@sB@p=U7I)q;C@RVT%M-c`_l?(X?@aZuEs-P<3MRCf6z^ci#vKJ^U`s|7jqK$5U)ZxDIC>AI$EQ<N5p+j_Me?iM)Wyr=>yLtLUZR{&KnIg|fRuNsA1R?ox6)KN|QUubLrXH|-Ik->q(&sWPx2$lqbP{!^nVC&wlNR54ALWW}u-A}#%Y$|tja+h?tqD74jAiz)2#!)>~UWNMHHxm#JK?Z!ACdw%40*zI{_hDl4k8Gf6dL&1bp3C&iuV`qJC}Ww&0C+wRTg~mxf#CD)6t$$W(Nk1u6}1;Kf&jVW_g&CUp?#AGx7h9%dQ(NFzpnDZC03KUc?OtNGfM9HC=KNalaUM=A|B0<zvi}5JbeNsJ01`h-hbCGNt3wLU^7&(^j|>h*>{`2g<CHhx2l6&9f)n*>8*i!MLI5&x*^Je2l9vPU-{I(!mSh}W{)#=InYG}a*w;d{!;u%NAmi!4e<4scEn<vvOyjx^%8KPAj<Okds4-sc>VBy?`sug6n741<u1bD{0SE+q?YK^3y`VMcAbAwT<u?BjMys!>gWuI3;S1Si%;oW%S%gbT898OGpE!85?i=xd$o-A4uIA%#g`7Y&%%E}W3{vGq-GE!?$V|uXkK%uO~ui>1jONmjn+Ar0>F@Q{b*7DmoxmrDKzx+1kwk|(G$3->x7h1r$&j&7HBljB(3IjK(WS_m7$#BRr?IJ1w(18cCDVqph!l?Q+-u{>F>mfZY;{vD{^v|R+yyGyGxk4Sku#&mV5eAQK<0(LAj^w1867%L)3LsNoqe11trFW<16R~hvUBaNA6*r{Ny0aO<iFs*#N(cGzIr|@-{4&eY4XRjNQ%yU51!^c-dIMtGATDm(J8q1i2Oma-v^*r=`&ITFFhdIV!u@LO2Jh&hLXCxJtD+k~pSX%59G|R*4APA9yaW$4&LWvr_%|*6sj=U}t+mbl=+nbPdoq57=HUu(o}OSZ#BgBo~z$vq@{T$1S-aM{%XZ5yy^pbk*l4lV&+Mc(kc2tTb+Di^%K>^2k52f@4R)1k(;b++DJ21Y=%JvE#>yRJd@T4NqL?q34P}My@2MCoW8^lUQ?>>)!b20IC=v#{9+iBr3qUR3rMeeOxOxj1#iq_H=Hlw2}Oen38zlJRo}ny`8q~N5gm0%`L`@Z#AuFT`HKJ9cVPs<%+pKT4(gWCc+zJCE6B3mZz0VrMv0O+yU$sq>2hsFmO>tT{XN|kh&aqyg61asUq~#awlJ~s*#56tBPY`iCR3F;M`ZyPfRe$P9^utzHOJm0&?mrp=_Mp=Cl>75SzY@=7ACw;n?QLbNN$c6&F`BFO@r9+V+kL13B32mmepjgVA^%GBAqLh}Xj37=1lqH!P?0+dia^fzjo2ak`BV#)7^&NevOZt_S^2C8}ZR4GhBlon4>$V8Oleb=KM_!(nF^FBPqU!1a_twi_dO{Oj0Nktb|fcRWt<u(Xl@HMFV}j~q5@-4Ve1nhOa|07)njVdkMlSQ-fwm~*mKqPVHg+DR_LT_-5QcVF$cdt9ErKuoyKvHLXj?Ddb$go1EX3eN!11WfOfS*hjxKN{%2))3k25G2>%jEQ7riwWQZ_}G_~0Q1}4Bo;R~p|E8D0a9MXtP=?m;Y$fAX^#Vo>F3T#L4q{r8^8{-1)H<uvr*nKyNxXQ{<w)3mR8@Hbrq-IGFJo@&!VTrf_?)Ec^X8^33a5az3HAI-SZsuvB^GT)(YmUqEd328kWG2ZPAF(f8a#{q4C24a*W5NG%DA_ptsWq4=)!2l>ir__(yLF2?i2OvxA`B)Ru<+eiE1fwuJy96v#}Hg(>^rP2y1bzye0JZ94obVRtE@CncME;T{^}7BFXX!{#fskJ~Y251V12bwCuGK*dT2s!oBmlp|v1m||R@u}Zaeu=A=A+DaCcZy0<T4@SJTyQ7>M7kF+wS~j{)ZtT#(4v~^)IZA}lXNmNaS+V_lCvLW^$-^}&E)(a;0-0=~Tkk5=Pja<Ed^W{Q6F!};2qG}iM&gEmex!xPTs@|-przgyJcK}Mh6qi)PVk?$YQ_;}ngY0(d2I%~JO`Xu+cX-i1fSua{&n5JjU2;<W3Cs>Tkr%?a`TMLOB`&3rPYJcLJmD9z;@u(y0z86KSL*|F5zc9gA}D3s?k6LBBqCMe4wm`LQ*Yf2$>CUf7b_W{oyHzKuEF@%(>S_{3E5vAcN$$q7ss&;x%tmzlbgn!r$k_n<q-(xW&*9KAmgRc(7xTI*ia2???@bHG2#M#uHbfoDV}5O<(9oDCriaOr*wY!;$F}%A=h%S%Rvj$8r<YqeW^V1y8=O`EvbqnI#GcmUtGgq0z6?P){M671A-uV}cm`J5otR=NIxeOpMjM^8LY1p0TT)I*zgHM*U9D1wIJNno8(m&XT#TYQ^afnQ&Cn3HGUhzD);uykZ*JfFfYXbK*j@5*R8jJ@YPM0&=LFMd-HevQaFY4Aa}>R>~-9D-23nm~wD0A;jEth2OJLn*Q<VAzJ+W^!vb93HXpDVURUX{wY|D>^V+76v#tnzo}Ji1lQVVtpy9eAYWCj>8H%{KkU~+`iW@HH8pnvJN9CHq$kcvBh@f?4r#y1W-XzQU}!?De!Xn4>_4>{y!clYP^jRn4aZEUMF@ZW3NP?wYgj-5v60pBzh6<C+1xi`7Gk)Hj*2c~L;@8y%O7kf9D*8|G}Ho?8ZjJsf&#TuW>>lQ$WS;YbndYMv+$KC^Wv1$FA@+{LI+lSbV5*>MLfO_mZewV50n2Q`9)5iGi50v56vLF3!0ySh7oo+HkJHcp<FgKJsfEeiE<6HMyFrKrmx@cP`FlzLy|~}RHFrfwap}<n9j#wR0u4L*^_V>#2(x<aox+eQNysSabTaV&cp2$>Ex@U;xd#ZcySvsjPlLvb9{(m*bc{ab1{J)@I(?zgV}hIIgVio=B08>i!KE9YOfYZ)Au0Mdr1`Y2?`F^_k9!8dZ=JlYy~uVYs3zMuYRA@=ikV5Jhx&@_3%GM{b~#t#t|On?h3Ghd~Y>vSJ~5aaTM!Q=i0DVkk6O^VTkLaS^cL5D@}=hIa*i{DK>4G^)gSPlTksYzj_(PkJ@bsaL^Rx^V`%pnKqn(=cQN$lH)9*`512N;adWqt;kjmD?nqQCl}}$Y|Bgeey;(LB&l8`?fjC$B$^zd$qy$$EwuK+3*81Usze2FWJ#9Jnj^waFYJ~`X()oshX|(=7szhBwL>`@51a8W;5_u9RH+TU&}&_#%~6N1Li?=|duWu1l=);vYTXQ*qJ<ox*NlYL2spV`w2L<9=YQX~kHP(jZ0>)`xTwGsh<ws;zBTlwqK^j2C^zcxNRd9zG*Hy&>5qRJo9UWD78^erK0)#;gElwyjA#O)RLL)tVKYbs#Occ}@DVkkkvsT`5fddRDOl>FJx#WYB|hvgYrm#ztXGR<KPKs3DrYUVvvm1+L8dk}231&$7JX9TKmg<g?z>W|4mxbxZ6Ka|fdPSmW3VJ#wHv01Try3*joE^<Z8~s7ztdIlI~c4D3AKPY5iwccfPBgcsFE#f|J4MYzIsHUa&GWxl|3&6Z)h0L{L08j{h|XZ)&P)~tD{mStP0N)6AyCJryBrnIaJGLn4&~Gy?2`M<lT1-z~!Bz*1d*pY=m__7l1iMu=)|hNicuikWnp_7ikX8QHhHu=L!Q|_VC+$H<tGoa2hzhXNZ!o_5xY;pUqEmgj_7rK7*S^N2oYuS_Jbwxh&|mE=DX55E!Wkf?pzNcA_3Lq_A*BYeS7zP2%;&HQp%m&l%;3J-0z)w92gVAMlu@g2wCmgt&a80VTeTt#iKCqXNl6Ia8nf20Nq;>mcQ|Iy;PdWlf($1+mF04R!2?$yf}&jdLFlqb#Cnur@qZ`qA(0=!}j<gQr^{8^bFA;pe&MWaaT91FnexF*12P{yNW^lF?EgU<Sm;Xk}<f-k!2}m~)Abcj9XUXb`n%gnBRJJF2CH9I3Vne;5HI4OgPKAD1y36}YpRDit8>z*VB*Se3L0|7cWX+*KRLcK2dI3j=xsPmrY&zg7y*%L$K7d`u}(-Pppo<iKXIm}U1h-vcqA?U_BCKW`kgM)oL6vl$1$vFdnoWqV?C--4o{Ea=L8$6EH2q14hE$k|Fr8}yKlKelHC(W!`jtH_e*+$q<Zx4Mmh60e!@klRiz4T+z34>>+Fn5^UD_&72{V8Gv{k)Pk<ycPCw3)&Hl<q^0v8LEqT0ukred)%!Yl`KH)BvkA(sgQV#G1Sy^4=@!6)?U;VM-hz+>?N-deCUE+kig+tHD><dT4o8joFSwkABxjMU)HT@6cgr9!W}jo_WS)55X!5BdSESscveBurLkU<FJ0rtROowNc|MF>lg5YE+*giEwp4d^T(`F3s|at?yGv(Dc@faFpVg(lP{n`tPi_5*2BvAP3S~MBApgp^5=-GCcO`xRERplZR#KpICYwkx3Z_m!l_TRcYLSnFAF*e3HWyX;4=2!41fqN;kovT;1oKCAE)oBn;=QMr`@wuN;5t-?snssJk{Sv);M%3W983s!C>ZmwQ>mErAKa!JLHE1uhtg^Nbfq(43{p3W`1I0joeVifb}a1SU@C~i+VPtXwn-gjXI8JQ-Vj(pl7c_29Gs^RXWL+O6a1z~$ZS)FrS!%(fqI_7uZ5x^*N3JHQBuJWM~7PG26VZ~5Lb$X#M?qjPIh334I-edWK^vtyy;`Z^~f6HMyJ2L&w~MnFF{mE_gz?xse)Gqz<8Sch{!$98k3l!@X&FPDZ!^uT3m<HA@@7EsMbwRu4RiLMXTi0=YHIv^tJ$#%tl$XAoj%)7o!Kpk$LGIlZYU}6{Hvp>}PV<g--s5@s~z}46NK#G>}d~VRx@$JAPj&znhOuNaTc_2gB~qoO=t3@GtK*7#VBg{S~g3H=1B~+&t<-1epEqwBvX>X#^1O^+ON5dh4LR3XYqMn=4+MSFL?9#$l7%e+3x$s%U|M&rU!~5VA+^Akg;@(z7R35j6=Hm2*O(Z&CJye@fz(n}Gc?8Ll<N@{bKnq0{I{41FF_f*+nweaOE$0!f>16>Ge3mS8uRh+Dd}2=+6A(tlAtA@d($jgR{h;&`7Thfm^t58jq~RU202;<1HV8}iU|<UAb3G1usyO){s()|l23?J`R~A!gvaFUx;oNChwV08e;dnup{ME;*`;uk^4)ct)Mw7W<3WPR%kp)2#Lt<cdUYS{C?}5u>n_fHslzinv4a1hTtfP>pu#<7A|9NHIC!&T7d~DsUt)izZ)o&SYdS#2M>)W&8w1yEB>2!%%-s2R@($eE8!nd%gQ&n2tj_7Yl*VFrPxhRk)_)N@=b;pZ!IA%Ka)(Z!t}TcI5&fK}fzEgV*rTRHRF+*nC!RF5;Mcx-n`F`*P=b)Z!<Fgc%h@yX^NMB8SVMr=s4=#J^R1X=G552!RwUxKRv^dxj{)&WJ7Y&#I1iELGwQxg!aCXmNJSsH_}=5GDBj=_zI4LW1c)&2W2Un9o1{R0LGn@ieUnMB4fSM1#ZjD+qXyt`3%Ah=|1q`zVYHpyJAt`S#Ys#$RU$@|g$mX2v}f&Rr#%i3+fzb+Q*kAnF#jcvS3T1aS~_u*OnYwnISl%|KK4#NBe=S*Mg7|3?X{8Cf$D19WZ}jFsV$KJz3jMwl%nZx{vdH8AJyp<3Ukvkw1xYx}!ik`+)bm)*7c-50K4YkaCXQcEz}(({U`N+h44?FVx7!Ta2#t}s_?;3HiR)=2b?pkKE`YW~+R5uI=$Bi_RZ|2%&fgc*5`*qqBWN%1vqY9Hy7mh#6;VY-lTLQ8SQ0kry%mHj@^K`crh8jLqVRr~I_U%}z$IuS7bc5yF9Y@t$j-+ys&T%zjFeL7opdokjo7}aknB&^CF7wj+xwc*ul!Cg^%e(WILX~I00G5RlRaOT6YQi{?GeI{eXid?u)rZ<T5%V226PeiqaMPp<VSPEX*jCVX0V0#X*?Q5C*I#+7#YTgoku@of-Ah0T@h7mkB>u~h})^XQF?{!L4@kl!bV<)aZVx?AG%OG;XN0n@ewa-Hq{(21F6=u%R1W6OfEP+(3fVsOcCbe1ddm>YwNctSl9Ilj#-hx3)`TOWR(Ho~RxOOM(Ztu7pAYBnhK^%h0O~Of4g9t{kikO|5WE%M^4DygTjC_!8v|%`9K{5e7;i}C6x7ArBw>!++w`#Qb>3Uo!3SgI|dewkvanSk<+To&i5%@}2;evg`r`9Isn_AhWBAs#J2=TDXy5B%Q-bM6b*jQUY5q|%R{sTvS!6PFo&kI5@zDv1a0t{LeE~I;5EQwtgshE4b-0K81kl+w)+K%cWE_Y&%quAGK#oV;-eRT=fQwt)=Mu<r<w#4pi9V^bp$VW+KUT&r2q^DW0U`}idGD_F!i)v9*vQzFO2@w@?Au9WOQWRe6dbqR@=LeC=ybuiHs=;cDI2s;s(K-S<<bzUh-#{l)xt1ZOiy}r__wCqFU6nw&rrY_C!Nhq|(bR!}e!UGetFvQaxb#1@&OIxZ`|~6_9qOFLS+*>-;hEZ-Wx>cIM_iNf`b16meXab*rnB=Tm!j>d_AsI142|%(Uy_PJ#w1AoV7c28cuv-5!e5%35#baM<p7B%2Vu(oIS7np#s~*|+Q7Ht{%YK1$o63M^z{&Tk(E|*O|g<BoE0l4&=Se1@Dp6CX$Dc^bNMh8pP~)I-Yur8&M{*p!ws>j1>N?7=m7CE(Q8-BoDftqCVSoDHOEO`9*ZN{y{f_Te(V7~PU;+u1BM&L^zi0Q^Sa!9-R94qvM@`mI^Br`TO{6DkojS6k9WQXR`H9=U^{62@4FpB)eb0B|M`Rx&vKwSn4?#RXPBd|ARhyMTr99i)-$uJ?bqt+y_bRswILCG!*s(zK&Q@WFvb#-S{{|zccbDbsFKewR;aW0H`Jb&SyUsuLP;wEtOv2#Q8MK?0r9v+ge>X%X^F^cAKGGIp$iLaogM@g4dWM`w{12~T*u`y{=_w^^;+LZ$mduo8y)L|VjIoUw%)c#{sQ6WBKr&bBXhyFB*4WS+nr-4anqMV;d)YfO_gutNUea!uFrynFJ!Lz<mVGBD=%=3Wdn*Qsp4}h(hBQCQctO%Gi7|G0spq<<W5q2ItWyu2#v_|^0tCfO^9k58Q-8{=q}1JD%B@Vc$CYo(cw=*<6o$p7<Ob9j!W|%r4DF0nW<c&%ob5C)h5$Au~RJ^iD~rfpgplgf=PliIcSt!uwgSpuECSG&nJ6<k+}^jU4}s<3I!?at@qLll6&C}tpFFmoC&Pd1AmjFU-dy5$<L&+&`~L9x<mT}n(0yLLVpPk_<pI>K`(DL{=dA{>n%FrhLw~w?@VqmFap$R4*vgA)^Jn0HzEn%hBTsVh#Pn2vPZUx6Y3AlR0!HRphel3b;TGTIFbxPKe5g#s#R17FjOOr{YSqe_6Z7yiNuV`oFhr>fEvzN?<JlZ9Kl(i^Z@A*F?T*lPa|%Fkosu-$xWqe$EPmygE;(2j3e(clKGpS*opd>CyFWXh{$^2@V5cTxp1OBX_P_%;3iWq(7mYYrFWc&6;(+kvGO$j>IE&cs~&Ci0LoAIJg@Ru95#?mq90v&G3v(v;y<VUl?VJ^GYCk?6T3f`F9utTN_3!n$xeS2AR}|2D+5KgOj|zm?gljA-$i?S9;vDY>3?o2#!Edw7+9C)&1ds@lb<RJO*{Y_&Wlt(Ft<hH#3W&*VE|B-Uf})N9q!ZH%(`+*QL=Rz|L~DvtT;E2{SRe?kWpvQG>J$XF~MsdY)FSvq0#79+gGNUDfFZ#K_Np8&K=DMbw+LJ=Qmev@HWrhcUG_&%>&7nq@l<AEp9Qv3e}o32<F5ugiZ&Z6P7_V#b-JXW`>2M?`(xX`PhM;l=iRSuwar(?=Mew_Q7OF3Q9$HSHHpGvIQUqyOW05?u7qwe1Q3>`<>@J^Z+P^BV9DG)7jYlaIdG;x2~z%H)P~jLb|^l@DsNI#*WL(K$#ee0kn6{klOOUY%UagPCbKa&_ouAQ1Z@@h{DPU5IzlwqK+)0PgH^&zR33--oX%EHvJ}t2~UF(y0;V#_Ds;hBA)U&#b$2rW@TV1C;Sk0>YcAy_tX3(Sp9$Fc)-JaE|tio98tNceb+}&i64~+9UHY(!xB|usa9gNCZ8`J5I}DlhYQsSS2Gnbw_H8u+x;FcCi}-gD#F?DUyV#j`isQ)4!w>FQB`AqRlP)T+RWkPi2PwILbBo?TG1?-**LOoD$clD8lJ#Ox?U_6CXmR~5Wj)lnjJ7pM$YX!M$`$t>ndnC>AhxI32;p{)%{{=56?n5sp7c36!Al5%Ic}V-L;QMV&rg`t`6=t&Xwg6kx>92+$O_pTN_sLo)WWfkd<UorDfl4uwcuU-Gm-xn@=?a;US{Wsqou2p#~0gC~Y@3&^RylNJN&fvirJ&kD=gA&m92*ueJ$GL51JbRfN34sdha|4ws83@tQ{vXv%k(=eP9YWDt(s4S&D)9-0>`7h*-8vI>7H|Mh7;xC|ZwA>R8HT`K{ruVxtjJAMhSD=MEs&mbpbM$Gfq0cla&>$1R9x;gxa%xrM$#gMe8=K_kS)gRWRq+d6bsdKVyNTy+G4};y(SFb4;RE~WLUVt$P>db6D#?X9tKiqoqPSJ;O9y!@HKe-Uoa1)0jATMg6rRH?<CV@^hN6OU9cjFcS?;+X5G3=B^m`18*pw^WivcJ&AffWFJb0X#u-m@PIx@%sz+Ia8hUwf~^4plw~)r4bkd|x?Z!R*+MxX9YqayKHMh}>Ay^)~=vvdD5vGFz}ERLWe9CLwS3(2uuXN*1j27W*Lg;9(*YF%mkM)$`{MZE#6Flc`f60Z$D%65RBMCxV-%_~&L??%(G(LoK66%sAFYONv*2rad1|5@|!ZsI{Hu>hx)uki{&K3RwgH`;{MXw|lEH;XW!0a$Q{}Jg;cM=QP&{2bI%_5K~&jvgYg?i+0mmK=b)pNBfA{H<VVi;5~r{c)SQ7E6%+-G;eyudhIPo?}0QmWJiMzBLxtK^G=!C8z%@BunR&6NpGa*SZGjrQHdj`n7ovpJ4^Xb_XYu-TNpvieCoPwWMQNlwDTgF2eTxqO`}Ir07fQ^bz(VJ4PF1v8yXJKE7whw>L(T>KH+k9jDANb#|wff4^+`8{&)kX-4`rJ^+xP4g<R@Q2;tqd4w75%yy@i;=S*>dmFKzoQmwaw!gbdnJ#O_4X<Q^Y`#+%{DHi!lNQ{JUs>=W<FGk^ugVJ<+mvq|O<Z~Uwg+NolW|NAz>Z@Qq+t@ZMQwtY<efi+|aV%XFQy#|SWp-Ta%K^GEB61y_;t5TI=@=i2cTLz$AV|3JS0SwGDj~^4*}_IDCb>D+2tHSypYOJBc&r!-`jyM+8S?vB%&_O5NKGzck6b~-Cty;~0%7<zV|vw9m&{c@FYz6Al9p)@@;Uwc3vO<E)?-!V&Ou!GiP^4A?gBr*Y3oxRyI_M8^;QT9Zhlp$t|A_A4ud>Wj<pB$?ouoa#Akf9wP_-I5(p)hS!zIw0s*F6eySeIRs6{rKyuwcXPeZnMT3aJlzx(W<p)GU&1o!p>QYY6vSg8Q7z}EThSqgo`cM7dm1el++1ManS<=S}tx!<&<FAc?r&$Xm#EU;ha3L>t>Jy;tOf&}~gF%3cJ^W)a!uWp@(?TLrTBN;~feC98A1El2z3|~xZVaX!R*KpDc?Z;$<#ZjEnGF+iMr}x<HSsEXr*YL^piRGD5h4IW<aUQ3zHO&MePXczSU6}QiOLFMAY69`S9oglcu0XOBs$uFS=S0d?3{-%&r}GZUZ+9*P>GT4YZRWFL4T`Rb(mZG9WvWUb4~Q}Rry#UlJ<b4-_I-o(_xanX@=4KBn)X8s&Yb1PA`z7zlH|zgam`cj_^|$o<WYQNE@7|k8!^BAMTauqVJ2Kx>O{w(9~u9SfR_BaOh|=p|F2M^8XomuzsM(q<kTC2v=fzCUyJXQhz8)6r0KKh3uLz5pw7WmNQZhUP5_Cn!|iSY1O!79S@7l2SBgSjrwfoQ!Q9KkJ5cS2R5i&>n9-K!jVOS85<j}Obc%wjJn^TGIpD64*?now2FBFsK7(K@E5Mw|0O{h|5woO7GdD=Awcxb#S5}m(`k^p(D3j;$FTWuHKR(Fib&ec%?77!Q~C+TpB&XEJ|q3YF;lKW_3ieF5cosSIQ`3^O4;E?^Gko|f!v#FbyhJQuitsoT#(ns=6{3@DcONZUBg<k>gzE4eA>ou-GT0plSK(9V-*RT=DALFTK3%XYR4vKD18M3kA}xX&f;}mj;gW(=`jc~NWls&Ax<T-L9y_UG1P#x3uk#m>iFmx!Sh=fbScs}rd~C2Y5s{AT)J5xZ>pym6=Z3~pM_S}=FXSi3j)d}y5t^lhK~6&wbM!l#2PvE6ZuF?022qHP0x3AI8>{<4#gKNl>^I|_E24Kl4c}$=v=b0STw>AGK*OWV2Lgg2uzK_cq(*%Fa;Ncl5L0Ls4nQ=1rB>?c)jFTg-_9dPK)T%qlFsc)e-mGc@Us}K|A13mQNE9CdmMuavNxM_nvF%lQGR-nW$QH`Gbkf0AG4E`ld2HBNjf+LbZIdA)t%@k9=qECu^05H<B>o8e}^aNMR18@!_>P=F09;1L}^_?R6vQ_+U1L75H(7Ri6id;IUT{d$yGFl1E4^|KF8ljgV|8EUb{+Z52~~I_O;0X!3v>(6bsDIUGyLBOqz<QpOp1)e^1o+fQ5m&%64uVG>hV27L>AP0Gzw5=lXsYyC*3N@cu!KL-NR_PqFbSNlYuZhXGfo|hNtS<G~opq03iu9LC6bIk<@2iUsic4jX2hjr&eOb+6?fK|O7NRDT(%JpWNuS7L*OA3X7fUqVWv#cfkdMtP*eUlY!Zg+RK!cBDGgyDGio#b_jDKr2^_gRe5gPg7s2@QD^xL8ca1PNQH=3x`dVp!FG&l$vru>7{N-si0~X%B9Tf^6L~<UMt7&{o_w)R@rJfjMKJ-FY8MVOrL_9&e|0{>7<kUxQhEsvkpV^WOknlDGBuZp^=M5BW;8J4NdmUf^3O(4<_Xx7F*LB$cbrilp{cm}tjkg$JRY5p^(O@zkN#4+Fh|yW(RSgEImCz6jq8o%Ozp0Ueb}f<0HZfys*d5qYS<E2lliAPz&sxU=~}%}Eci1(P59B4M*!-4-oCn)s1ph*#5}0igK-0N-tv#34V8Z?s*q9k5lbqNz(76Hv)BE_cxawO_`?75}e^ghGwu<H^?YzA>&?bW0u2H5EsVdctIS=V?x>OefO^#$%X$*~Xn{5*yCxQt>$*^WZqql}wk306{Neaw9gn-us%HjI>6UAGyk}!XT2s0jsSi0~2&&1knBgZ=qwtWqe*hcT8G-4`h5Nms5D&l%c?ePcWsO%sX}*OrVkjr@86V>DgR|pOV{|4b@y|RLJHt)mWfnW*R*vng7GTIKp76jTDmMuW%dW%e}0n`oRfLS)9*qXRIG2KAe5G5919}z2UBP+a*>EE8gK=u=cx}l3ooE)ru=i%$T>1b&qjo59IMHhAAFySV8v6Hhs-`;tA!=W1Y>MjWPz2)E%I*LYH~&>zpVo@E!knTC1hD1dktP`B#DRzpM~@9V9M7$P@uM)UAksuTkx_WC)-B#edM>;VG0^xzDSz%FXB|qN;OnOQV~JO~Qn}DFk&`*6Coz6ymjzuF0syK||$s1yZPqy@`(n3_LA(JUFCsH*_6CJ_N+zpQi{J0VO6WK#G?O9gRgv3UoSGmcUR`2F7gb)u~7WfRt)~Y<Kp8*aE0<Is2d$QWC(lM^aYW4r&I5rDh0Q^(T81R*bKi3nj~**VgY39=DAg@@3z*+sA#lp*FmH+j_AKX&>HdQUiE23^A1y^0b!31TGvWfIQT5^W%tYwEM{EvOY@y4jY0kG#CSXxG-#-E;^cDQECX~(T#d;k%mg5wK>i(gzM<hHsyk&s?;q%vG(KjrW2<MF&Yd-am-L+x^QWq_z=n@QXeMx^0ZFt_C}ZyPO`&g0T9J?Q~ZIz5SHM@7+}>0n}vczj*}!`^Zg5#kX(Ckuo|Y(E7~>ru9=D}mccN$x|ze%C8l|eROy%Yol%^wpNKuj*rv@)LjWdx(8N=C(=em6ohQ{GVMDr~%c{IInB^)m+TYtwssACXkf84`*M(it?LBSCW)fWDrV6>xr-S`^xXL#@Qb~ebYRvL@Ji=<RYQ*Xm&A*bq>}U6iof}9?Lj^5tTEbV>_1`Q$ex!8a#~d~TWj41!?3X&Y@1buP(}adNd!h)ff_-@edz#Ob^@6^a6{MF-Wy{T#Ia~jDGO($Uxiefe_B`0aDDj`>tsWKf6aakwdkS6IO&)l@-R(XIVp7KXq{2et(?I+iljHja5rA5Cn0ZsB3viX5Cxo(^OJ2paSTRVIQ^<Q>Z$<#9dYp-0H=W1>iIy+R&%FR4GvL_10(>vrbxsFSfvQT%)0(AQ#AKGFT-4-2`;w&sfeWj9+%1HeOtV7>K@S$!CSfr!LObGJu7E9dSF_*U63cYw;aPR2%ohj55uKzOjVo^BkCyKE<eDYrY06X$nGPgxIPcCE=wDIq=ovC%0rKFi0y0=kIZ_kRLm`0rg$`DXX=+z32QY6ztf$34_X&uB>-YW_5`*>+#`*Y2FO0ev2V-pB@daO$#dU^?PHqZVbt?cs<S2*D>Ob=^DqfkziZvISYI>0BOE}v4WGhVZg;1QRYj`A%!NCW31PABXINxEG+0tWKyIVQ&<j5gm)GUjiLAVV9Y2iZSPj9AG`6dcN)VS0dq1~e+&>W2|C3-`m(2h9TbWvh61MfD39I>~Y={l=FHx^X`!wiuDZ@$^J++cCc;hck-EvaHnBV9Ul0MSf>okhFZA#E~~0(fs|#Q_N&%HF61v_}CB`C%%oHy}akXmlT)xblz|P~fqe>{L0P2fnk8*Xv>WBtV8h=IBi;4Jq%Se7<wY4GO3+gu!LegP0cr;;zw}I)YZhL^|o|<jZd+RyI5UUQQ5`_@k*Wxo8k3xsj-DJmMo{FelWX!h!aq!q$Yz$mPLtOPoQ5wJd}^kWEX;QaF2?jJ>!CpRBU5q}6sP;Jg(k`r+5*i4<#s!Qu^ZU{oxcp#Y4;0{$~$q8=9u#n4nNgDBFxU*!SsZrzTiYGgVjV5l4^2RPEoagZA})(ulLVToS$x&rb()+=gM*s5FdBN(4iPuhAJO=qB1I(4;H$?sQzIlRrSsSvo2Okbki*~@}QeK`j8cWdn^Y=F`3naj0|r23Zt0yvQ;46$ZC)I0+QVJm3G{FaaPlNlbFvP^>IVS*snb6#|@IA%ynzM5AXS$b66;C(6p2aa>w6uI>DOU48#;T)59Gi#Z{VNagTFEVtDidQxj@d*oUSP;PNakprSLie}4y(GQ@pQ^2Bp3i8gnLa<INkIfqU5S1*=KG%1q(&9*KA7M5Fex;rx2+4+olBQ#_^#KR^q;^dmP=UqA>l>1#)&_JdqYu5xLg9(IiWKIw_l;TXAdK`G9YllGm?cO?R5dR8c!02<`Ek2Hn=TYeeuI&e)Ga0*N8SgT@nLJ-*pbdEH=p=Qub$V)9v#P3voza?uff*il~pQ{C<EWG&W$FMVXF~ibRG-Y;&?!w(UI{;M-+q(#NwgTMd*%n@o@T0_+X8>L7%H;z<o_Mkq@G$b?VcAJFnQ>_qDw8BG*hHKd!aWB5}K-c7^O^>g7XHQSuiEc1f@!b{6zxG*C<V&_=rE|RiUYx8wX&8$yxM2%~@HZ`W=u|xINQUSSqMW%Lzf~nvPW@#~MktxEm9$FI^#TW_wt)+srMna>7jP?+|zgXqRN=*7h#j!AdblM{pW_=ZXl#=@|naL3aVfm1k01>EZknj%B=akKQ`;5)@=KK0A!H4{KfZ?YoN_s{rY!8V?x_|<nb$W4gU|_##ltyXOPm_%TJ7e%cLR}u$;ZNv{bJNbw^YKk=2mvrjykd{a@9HO!S5NCWu!ky+$~ykD7pSA)r-ssYKef2zr;O6<aTDC26c`-yciU;Cs6(MomPKKn*^tFd8TYCG07yf=z&f@_Sd#IJ0Z{UxaXsM_SRA=bIV7>SmclNWO5So!E5YU;%(u`J6v@ahOoUD@i<m)n86euder#T>p$Lgq$Isp^XsS4AJSZ^eg6rm@=r7IqF;PF2S34JJ#yv^sH~qFoX;!-#O{kY^S9mlk(v-;GPelTPaIF+E(cHC-OQ1HEWsmebAvD~aY`DPs1FFOmtDeH`ENINt!&tH=Gep)HBXcO&4*`(4z+^&~qtO7VU{nFel{MITl3v=NkFg>o_c_jUnQ#M490MAT2|zk9sU|s)Bn%7;48VZE&`t#38cciq_9a4t%ZCQqMNx4mJi`Ch8UReVl$4Z|x$P23$WA_*Fwn{Z0|NvQ1i}NI>Vk&a1&)gm+#u2i54F2I5%wzs1_m9m+x+YkiwR2Bb&?qaKpbcQQ(Af)&k=K8v!CXrK|Z@{aA^)L;k9#rN&0H4@vPB6$GYa6#I0!jmA76`9g;*U!RD3{=|m^D7B3$rTWTEXn*d?$(OTi*TCrVL&Z`I8!Y!O+I4(`6;z-A+FSm+#s<k|cbieN^`S!T?uPKoph9z1OmY{|Ps-@G=(5HMw9ZG6q>o>Nol|)#2_whe{+S#m6&NS&OKPlGAtH@w*VY65tkN3Q{)iG6{_+=t=Y|dmj&jyWF-A&_%!^HRf*Lp`^Xy25TMTyCmhrK)_$bgtx9b5dzWJs(+TvW&1JRfWzEFBNy07)2D!H41*A%b^#o$G=M&Vt3E6vqYx63@j&MY7A|R9raca%r9m1qHjhfEOO)z<?P>Kok*|r&ISVUBxj0vLq6!#!2Ar7HC)tvJ{J#7Z&?I-No$Nej*G2IWP(qDc9vyn6+4P+%uYQ5HIvaeuxxs32IKLQY#e*9vESd1_l=o$L{0xX_UA=FYU732A2rh+>*ZI6}M}NZ=pnD-lj-+m9z|v2m%CyK74p8BnTLN4EXTjsQ`gs!S!<O#BEns5{Ur^qks6Y%;jsMe^{!qL^SbH4`#-}z$-7jR~Ev8ZQ6{q+VGk;yj!f8U!w|>t}WGyV{ITZp;8r5Pc~%pMN7u6trV(Tm#0qEqw-)DQQ1V}*{tGac#*+aUE?7anM7@Lv90k_(e}>tGv~oVdO!~mO^O68U`h{$9_&0A1_lO3k~rOPa&?t&r!wiURcE5|W<DDKvygyY0~;Hj#{vTh1`{?M5D`hqG68~Fn-C_W>Il&>BGPN7(VO5Ham@u3QL&U9Ob4^ZSstiP1%%q*M9#xWmgYPn%L5(DLdQ~}4TZ<U;gL3;$AgCgo(Rk?jIdZDfWd{t2odRn1$p%<OmOg6k_Uzj2$;{pBEkb1>Hr524vvJqPhvpAg*jF<P-I{{BOVYSEG^|m%x2-;%6CFU?BgS&62j8F5Y-#NBZ3S|#x4$(A{+yZ;Jn^LU-Z*<S3kY{MZAUTzU=u{;_~&+b4Oh3u>X2-=^vk_->&~^U2{I%^k?^#ikWz+-n_IK{|>*?ePKQ>d*0gRzu2G8opJ3N=3=Mn^1C{A{?h){iJI8!Q2BW^X1e3`r~9vCHaA~;>SFz+u6>%Ahv>+8xcV3GGUEGUBL3xFUb;4?u2fGyWW+=Fenn=*wat0FYgh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mU~lIhK&d~Ku~c&0+LX4O<sK`VQE3Gw(6~J<O{gF+Nlk0tVG59J%YsNr#NgoYih`xx^z+9rv|2K#U2g5h+W!tJE=G{hsqtrL2*EaL32+Bh*RM-&;Wz$S6`QUxuJBuwG%z#<+Z2vRFC4R*wX=dFqjXF$m&@try}uTf%$b5IFXj!HG61#?7S*>oQZ*vd6r52GBs<%@(an;*O6gxu>b<(07wJ~1p+9L355lAp?RMRs&^qGlGIf3jc`;%MT^sfl7bePjD47!&IqAu2Z~#`Qj*ge8^_aIpy2~bx4Q?zF;9`|aL#;zUBqcDkq1}B)`R<)MdI$_E?hJy;9>AQ6qdZinSCKux8UX7i#@WCNEBL;L*Eof=>DR`X^|9$dY_jhBZZuzl-*}=u{tTX;$tBNM56uMpPv-rNRQD3O20n}<PzJ3rsm(|DkjgSjYH2F4hJttVYzA#RoY5Kv{l>HTVe4`2w7mk=S0H4iS$sm%xs(-|M6Ehs-&B5sX`K++tLwJsjjY1%Px#2tGvHxrDyU@I2j+{&+QAD8ttMgM!6a#N>NEhYCJD28AelzD3c5}8HprRzHkaPK@bCy(^tv*FpvsCNJ(g4)hg;W+#uyHoS<kjl<(9@w%LLevtemlu}Vm?4`{VHf><Me$xfWI(B_0kjDY;1jU-S+S<L?U7T=Oy&_@YLm;y0FpK8&|V&66T_lBTIBVDDFr`cGVi2cfC$8^1hH|-PE^8Kx==9(IP7aI%fxs%WM=QyUjGIFn5tYS-V&-p(@c6E&i>-bY<>3#B@9-@yBm5h{V>*zU_=N=A<O2s#moR?XWQX|s!C%Uhz{O#R~sO~@l;eiEZg5<#f4<<kqii8OgBv2?w9#D|*03yLb0S+V*R1g3J0#PbFa3GNY2@oMd1c4F&BmoLw!2<^q1P}ni0|^l5K?Mqs1S&kBAOT810y!u^!T}V?184#f0HIK@2`GT@0D^=F5h4O4kO3$vf&>D<0toV80tA9kC_r$aze>B6f4d{IT18E@SDDM=WW{g0Y{9M1xzA*r+hx0+Ip4Z&vreSNoO&I-YtVsgBR?VZL3dW)?OEb=w_AE^%*}^>g2>KQa+1938qd>S%v5d(7e9P>Y`Nt3?1S|^z=57zm3K#utG}0VhI5AuE|7jABjPAN9!gi6m6EA~&G0$4ASo#a#gEp=iQOEcbasB{npTi5MwF;8@-61_EU!Dg4Y#}z^;WNKK($~ug*u`{uNU#Trhmupr}=0+35n!bGVKk4j!R)+79*3Q!#bb?a}C67F)D?Z91Gd@PPHwiT-8KmPk+`p_Q}cm>x{;xgbqF%E*?mV#pEvORruw=waKZJZNF8kOx4OBQ!V>;T#L*{<V1)Pp<Y<QV$x{rrxS(nfB?v(QSy{u=dj^ksi-87w`HO+tK+MeZMT_>jCX|48y6i}JKBs>#lCO0+tK|w>P@Fs^*WN`Vw1dTRYb7DrP?`p>{uhOGsZj@AwuF=HEX_ioNQ{Uj_DyW{BC4%4nUOYL2}hSA&UrFb~G_C7!YTDO>cOy<}JFvp|i#29s>sJU=*7UCh^3day-Ila~(XP!CgT+U-xY_>-HYS`~`VidB@2XP)c0F`pb|T-lZ}7aVJVVT}>m#PTO73va~+_%st0;Z%9u$qmkCXM5B`&qXdWn5DEk#V1d2eb32Qj+r$j#llra<=C*Nk^*3Dfhfe8ww})Ux#q`z2s>i!(l_o~`tPrj<L$`3HWic<2OT#L$z?GP56F0xI0fBjikvBPeOMsAQJRT2^Zo*B)HsdXziZPa@2}vdsMx`fFNF~YnoDaPndu#)bCW4)>>+yQ-6G<ELQal~@!-yrAt`aAlRn0jYshy38r@nY$t7~WyHK~|%A7aC~bZ9h8B|6DROQ*ZZ3dgZzO4}jQp@Uu0FLZxNJyJoN^lm@aYs}AuiB7gdYoY1k91j;pi6r8DY|a<L&uBRA5MNY2%cg^ugQw{<8Ocb^u4`~2+0qK{a5^j%6p;>HOPX-j0AYEAFqu1`FF#LnrORA)k0WPk>YFfMdAK<BquG!F`xu!ckFtMPP2+K4`hD)uNL;g0aVhfWWv2f-=d5Z<&CbW(QH03b^S<Y$zVIB(TZo>_P3G;{t~Gvzsgg%1Su^d?4*6aqv1!uY9k!>XI7_w8I)!<E5?!u68l+3r_t0xDwj2-b(vAHk@1i;uyGWDtOqp)3aa5**t-pDm#%jo|jd>eg`KWGtm=--ysU|&6iZ~jO!m0SEn8ySNe;}ZcbXD#qg@s<Y`q6b=`7LfY8xBgwM0c!}TdA|_qc5i9PUaw(y<}WWjP#xm6~5$%SF0_iO}=k$NjmfJaCWcph_s_>F+0BM^@{m=8g|ckDqACBXU*DY|3!$27c!@vL_blA^2-W73@k&tx~JbOEifC^qpH_!OwH6yr&1H0sa$rFsf!8m)Qj`$Y|k}024foPJ-g4_61KP)y7jJerFXs7Nf)M%FCQDoy@j}h*k*24t=wNzYO8B7w|(l|scRRclip6(bv!L(-BsRpk0PCLe}-R1+H3vA{XVqx=h>yPu@}FaYezJ$Q4uj|B!jj(#0-9>>Gtu7;1ha3g?V=qZ|H|+8BDJ=m-Vza8Y~?U3x$NG!osQ?iHyc0;&EXe>f`)tNvG!?`!4i$RCK?+M!iGr#Xi2nbvQsb$k=6WHg&#4RlUvKTXyr5vDRuuy4<jfkcvfBq_}Og8w>mZHmER72oIT|ZAIV|ko*L>p+Od|M=gmY%FyXbg%gp;<(}rDcr;ksgoU}JyacVQMeAF&*wyN;-Caj*oRzOUD<l?`t6LW5b7I}@vyDl^qk+N1g-N~42s`=kvT^b79Fy$tZt7Bhgj6x)^)DNZQgdPhWAP1Gk#KPookgm0665;1b1<I=#N#Cl3ZprN%q~X+u!5oi(cy&nU_yLgP>N69Mji_Wh6od)`S55w7!PYA7z>0guZc@KxzkCvteUp-L#61U<0I?oB%N0aSiE#iy)(Rpo0I(pm*xU(L~-aBq+#v)dQL@xoXgb}y5t%^EiHTqHSX>LNdyB7k5~8h(GTraDdIZYv`B1L?AmC%AYF`k?@sD`B4|LYT@ZG$4%Hah*hm*)@EXtWOI6(GNEX^$zt4SLY>XRC8<7cS!#12pgG$Ic4KssWl7-}z$@pJP1i6K3SUQz>&0{)r_mCdz1V}IBfCY;oQPCLF;bIE9TcpYqS<lCXgd&6F?fr&mDcyV-z0-E33lURP26!PQ>dze~wT15L$k%#ny}AXVsJL71^wIjnHCKn%a})NrWX4HT{`pzqMIIl0-MP=*<~&o?Y2KOP-b(48P@6TGQC%@znw6ft-!htC<5K8ga%N|QYr`+wF>Ct`&AtvySABM9Xeo8DjR&7>uwiCNuN%w1@tTh&Lzx}O_hIk)CB63b&rXFyE-&SIXtGbUL9QLA#3+$m@9bU8o0B^~4<)ek^OZB{zT{FZK%fE~Kqy>WdW9taYphN;%{L%)F*ZmbiMRIh%6LFTto?jw=ve#2i06r|eR#MQPp#MdI54iw>Tz&5L{UyAcb4CMt*o!konK*&**>q5i@MpJfx+G#>TTE!eT0%qMySZgtF0NRP}Z@8Zzw=vLjlT$0u?qCc(9>>#>1hM?9*J-GiFyyJVzx40k`E$x@1;@kHN(yX)u7{G@s@K^9<L7Pr{Um|8w+9QC-f<*4AA*L1qRnOk(pmuGmRV(@x$kD1us<Ybs`U#Pj33NY<%#i)`4M@`J|dF=d<eK6NY1UnTK1mUNL-SvnprrXgQH4lJ?;lh>T$GqW^55-P8&Cjy>G8c`VxIFb`HxZuSJ!`lWE?t*6g#zs%xwVXZG(eDvS0u}^BhyZ~=h!8<S0uBnGSQx+og~)&bBoK%I6AYM8m;gzDKp@Gj4Az)1p*yIAl#0bQEC2`u0MkGK7#5RB<N<j!9#SMVtq;_pNmq-H<D)n!8f<_Raz+|s6c`u)000000w6m!r;viE^1_irfCPiTOME+JjCVP=0ryu~2%ni+SnPJl)Cq*x2zAht4GDs-_Bo#~V}kDBfzlGH$AnMY$APxB7)9dQ?1er{24o|+hw_8aIT@A&yvL;R4`phxz$IL;6^JO25BopX7EO)43>Q>S^!miyGk}O$t_mTKyYE@nS9DUh^2nd@gX$4uwa{ri99@mw-spIr7p_()0GZCf%U$kyO#XTX?zl1~i=#uWKtl?>l7BD9pJPofyiyN=#pJz*t2)_>>WY`XhP}sXS^e)FMvo|CISetP&Xy>R{F>Xz0^9GZL#0l8KXTQ~fhBp~KCIu^F@1XUr0ZD}mZn^-3=59j5r?NrlI|4q&l&j6<g?L~>je0?X^+V9{u;Rn?+3PbCSYG$X-9)r!-#;$cDyPrM1svjhSh+(cj!_ebSs;k`|jAxOw{Kwl6_evM>CtFr8+hhCT%mfG)p+q9wZr50_V9-`hAo~pgG5*J&aQU9_&u3zq#X?D?YG|H`^NnwR6PHgf-z|9EBkcJnp5%kUeLXGX>DQbB@&so{4$UL^|Wkb+_-@U}_3IXSUn{PdP_(-HXiH&4t>Vws*yHMc=ur3@H-M83kJ_yxptGV%Am?Z)^g&BdIMYPE=@-{5p&uZ?(eL5;29{5GXxc5vDAy=;?LLvgwS2%uj|z!pLcm|3fj02)3r)2=Lwy3PS>%usTPzf;QqzGBTkwq2-Y%F35?tunG?A*Dx<0Be~!|7=p(&)|Fi*^9j17i*P`S>cTlkGA^pC-8Abgpm#5C*B=b1>_r9KdSwe(y%E>ZW6=%i0S$h;#gzWpA_{7dng&dSna79mnO)pYWQwttfB7@>f@*A-&d(?hM!tdN@yF-h{yNX(h!xEzX|}71IG|g>#6o)|@^;3pSpnvhJ>yg#z%m;#KQ{Gm3_S3?9UZ7<@qLz-ma%EG+t5Oa@P*hxd@2lUQ&un&kZvZWB#1L+>+>pl2t0RmlBp(Ga6L4ppkU$=$%L$l7fB{)$%ERSIeaQOZ;%XNt`2M)Zv$ptPa$0zT7F(Cl?Dj?-k<al+kl51^}!)Ie+&u{-hgt#Q8KXIY*~*Px(HSa^<8pex;Ox*U;4U)Uc6ez4PQDnDcdQ@OsZDAqOh<NXo?_%|Hov3*Z<6But$pnPZ-aNaPYN!#75fMrw0<cGmy+hw0=EMV!xn02I#|YNQJr@-RQLIuT04iyx@toXWV2__3+w+cibWtz+$w-`=xsgd~vIw7UoB1`foqxc0CE<c9}gh+$NN^G&D;@ZiS$fL@Xtz%h5V_*)fUJWkU+W^*wGTB0-~nP)j8|BCsg=pVzY?P_;nfdMy2*V~8&n1O!3+&Ri9;jmBj}i7t+`q-jB(MWCji!&d&bNOmz5p1G5MT62$U4je>^q;1A!C(c*NW>hKfi_)3Qr`4!HX&z(YoJ-m9<G8zxG^RSdFK&LZlJ(njH6L9<c_tM(Y{4H#C>PSTc8t6VLlUVAV7^dJJ=pL)h}wg8Z9r!$1<v@aRocSZaqOKGQfo<pyUA&xgA~b2nN;KdBkP7I7F`s8t*E6V-Ml&*?5coUf{sb?zpcB;)F%*E!22ciOWVdX7m}HrQ_2q-!)XcY-g!R~i?H5$rt<i!OKP?2Huf>-J6&8_G}XEIcq7-^hoQDCktbRUL@G~dH4SYr!>o`jIos~$Q*Gu7#2RDcI7e7#;W{anuOp<hSknui8Ksu5<rfkMBkc1lBdNB@F6!7VH0EGCwVeV;H79}}C{v)VHi<!T(xYnoB*hhN2eCP@j2$O$7gv4DeQfYb=2+GoD09!UQ}ERx2o;uErX|NviiF<Kr`T4RnGHxS!!Md1P1_I}+Px-NQd~{O&<;Anow_DpCy1&jIf=JCldjm4fSNd+U<<$SNYmc%jWV~%pcIooNV5qSF`|$V?RqeS*k1uLuUJ|flj4;k5I>YDoj5wM*md88!vIv<g1NK)qOrZvNc<(LRhJ>;&^Pi-92tR_6_BoH!F>?(`~<Nv7hJ3<G+Y^330M#I{fKZ=QpO#KG$L3|U)vo>Vx3!vpjQSW@P@5p1n$IkvVsNeMWzOU4f`BG;GlmjFeVX~b%zEJ3(@5?%2F~z&YFm(U#YzvD?i7T2Cj1c-Vw$wWyftYi$@D!=;86OmFU%TL1>q2i#N*~!3L$^>65}xFI8O-(N5?~`jC?`WG<*LSX4NZ4D@}lWIgo+ui!lxzzt5eR$#_=RFNP6FlrIHYQCV?Y?!bIU06*W-{D!D>)*xT;9{hx$hd~E`bm828@p-{9x%Id)c*)7F!$G$38#k5fQWFjHnC3k(taD+C!mx@_N!IXCFpUDoPw-i`LQ1I@cD*%TwLh_uM;WCAtzo1wGFL|YL1cGG>I8kxk6`O;P|k2jgEi-0<td|sjKgE$Gmbt2320-jqdYYp?#aL+ryq(-MNz3HjA;yib8g@LTj^%sNO^(qbnkBaxu*xgcvM~vg6iCaYz2@25YijtTEUraCfQcFycaEO{nz?v7N!ljm60wXVJMuV^JPn2l)RXI<I3!WD9-Id(J+KH-Y5f{T*xTgV0^JTdA^VCBoYWa|&iwc>m%)m-t%l$a_Sr^}J(<(zo)|-mE(C+!kWFR!{#f?=^K0SmUh=jRmrd$@rgdEi)|D(7`PNOq9*!&jJd?oWLeeajGziA3B0zT@B_Y<8Fm#!WC1M7BZI&>M9cGhCcO2hf+CQunr(E@TF6ZErKntd<KP%X@IV>Dx^xQsMTS)M8)<A{*4y=D2F{qFioU)PbIGDNBS|+iY5N|qAI_yL&v^}=@JB&{E{R5|HS}>b9hA+3)S)j?)+lTThN1a7)o!ojzLkp2(9K#dhlH(+st=R)qyr7Ulz_O2bB8Yqn`Xf*OnEG^rmDxUO$`z2=a?+F~q{rRC@_P48ad>H-LJuT2>zAtb#~KJ%~JS1S28I<tCR&_7cWvo8PG;D_MZ^Yq8Aylz2H?1wC|3<t9)jA@nS3dMl)DcD&!Ih%r=MyOhJ=HKYMG2}^^P_ngQ(^eRSlh~hjF$MCz7_J*1m8hL=*;sZf$t->HttK9-Y2WX2H_Wntu`t=0JvY-sg*Fb^Ko|gBRvf-e)M>1`7+JBf{?y1IOo-SRk<4Fadm-3$w`!`Ipoe(wIDGiESZ^CZ>9ZKuIz7Xvi&~^7aQ#mNr2m?T+^19R5NaSN7O&QbUYD@=M4hNa)N$t-_q)sb7jX4@2XWeuaqjihsyOzX8nR?ZMI+V=xl9clF5a_id>c~xUfY$AzbZ3z{H|AC0rgDY>+(UYQ0-Z(JPbP}-Y%i<{4q#Vd3QhpNm7oyF7N#CavJm#58}wVjy#?n14<|eTHEy2zg`$tsZ63HUR@>-o?9JBZ7ch(;fL1<F;5aD1zAwvyy~wjz#DfDcOim4)A1A^c@G);<g_^ZButU36@wh~Ky6lQyj_QhvpdkAaS(MLP15(w`E{Y^Z(hESBM}C$n(n@X+aXo*2{+52QoaVn}g2sO=IQ0;m3SWzYuOiE{!ztXOeT-x_>V#}yym90yV>Vg*0DP1z87B#RbC(!Xi5ZnOjDEb=YvL*Y%YZUj`Vj~IpU?RXrinqOQ+JfcGSBw`6dPC^21(ly`){MFx;)<=&>iBoP9ObRziAox8+8Q;JbOuJV6BiHrt0nU3G4u?xa}fZL=%8*BFr}jt^{`2i&Zznb`6!6@RG!5+l8G1o;jI8#@wJZe{Pge)pTt11$N;+x)SB)_*mefV;~{v!5Gc}GzxWvWvr66BD|r_*aSNxXTX&Q0={vYMFIuPU#_Bag$d9I)!V2RZQz8HR%e^^RzVkfA{kbZfv1+vR7Cv@GByH<pQAPe{T7ZUgkJTiVCbtM_*>!r61(~>=XQH?@z1@hCMf+^F$F_S5$PYK6{Vz^vmTk4EZNA!1D%2DDU=9dWq^hL9P5XmWG+>;4FZb7%Z`FEI-VUp(DzSV@VfCL`&=mo`QXAZl98xkR1GsHgWJKBK=~?J>N@zZb2zqRXGPAMpMn~5VNt^4oOQV|cBmQmF%p6=%iOfPRsW>COmBa2AA6DdJBRU=MuT4}(1YR73C8gD^xeWlo3y-jxNHGYVhM|!48<hm&(0P@1M{rfayGV&57~`oBv)BI6XKe3>&R?J(k9NeD!C(Et7rq`&vNv-7PF++e_>+Ku{XNJVI9aP3OsI+{gjb;sG!wM%VLrXzbf<GrAavCA%{^*G$mDif-6SyE2tZ$g1d0AwG*xlJ&n04S{mmZ1L!xlN5j)1E_#rOrDNFe?}$UQaPt=+X(iyi6?PmZ`$C?wzgXoFD}|RM>#gL=DzNuF!)kzZd)BFZxvGk>6JMT14{HCjp2M(>*oq@-yK|}1Ci`b}9?7}b7B&WnjWA_%M^z}~9J<jr=fr+@q{oy!dyW>;;r%t%H|Wo59TCfaSVaJ;A%H-i>E`zUF?@k~Ez!&Z28*7f=(p$oC~3Z#G*4VfTT&?MTx#DjYi-C~z9s<Q=DCthQGoi2ZRBqh7Q5RY6kzdX%V1Z|@7KHrK_XCr5=F$H%B?E)ov9ww3QTW`k-5<>klVN9#QG?h;S^$ll6$=JZbuJk&TB)pjLaf1F}IdEJ6z^*oWc3^zTN;g`<uMYa`}cN8I|*DtgI_7RC-D7l5d)>d`q6^b5TI~YO`MiXi<#D6+yHL0CiI%ZOD6QqpJ69T!ZD|PxBcz`?(Zy-E&?X?qIx}`sUp`&rB~Slbc}eL8i3SM)iyt0fvu-3w@mogFtE`rP*CczR}?YoO*&byYXk!ldt`?&HaZ=Sh+{BCJ6=R6H2fazycKaje^?YxLiY(Skv>jRV_85(2{uK0ccg7bgWT7I9!?;ltP+Tog;sDMQJJlZsI*`BG^ELT-!}|&eiiJbCx1r)9NbBHXPu@GuEbS`vi>U&d5jEM-XdYN}m<@d?Cs@P=L!hS2gWJ`h^AlUqX?)G!Q;<^2ME<6%_8^P5)UE!1^aqo)nDO($%nNwcq<G_W<rUEw(F7_zuiQF<!yj3wG0<<UZ}uivi?@zH|tc(#-ru8NG(45or~2cTNuWDml&M1*<sdUJgk%AzrzevXj{*kSb;|$qLN7JD@g_eDH}qRCk(2Y^We7t8>bwfLQPp>zei4U7|1u<!JaFSqCmm_g^;M91U)(z>`^QPqW<dP*K7b;=CgCB3i7Pg(Tw<tOIknPA%a-yH2~<@t5?D1f}1u9aU(>u4&J4V_kup;D8UYcmG<6xEmoWcTo3hhGM~1gZIvsLhy({6(CxlSAwXCv8Cr6xH_rB%VsdbxrhrC2Z)qGe9B9kTkpHWt0KT$=Ia##)Th#^y)?RkhP@}WSSC0W=BF$k4MQbrylsbb2iN4&*!wnZ+!Or2G_7AF=X51x3t*m7eFOB$*)TG^AI<aSzorYlZg0<b5GH#`CuJZ;?yAyP3X&M>K@%UkKm*k$WAdz^iph!%M1kD*FzXtR=!$cyvyh<kO_J_4V7HcyZndj6=6BT!w`Q4lNJM4^1nENA6^x<UIsFV>HSkuh*FrHD!^v<|waXtcBWz?rrs?J-16)`N0oP3Q6Z-@IT`*KnefhEA%W~4W=7Iepi>Zr-M>VGZv4{s~fusnquMvR_+Co&+7@wdt0gjAcY)S6k0SGxqiD+XP7Eq5Lw=29sv``sL`x0ysq$N$W&CpyRE&9NsXn&0eZfhCPLXK~Da$=<;`F|?B3y9Hz)1j5d<+^!$+g`vIVB|(mDnE9F@YYvAfgQ;d4b-ru`=?}fbJ=>>jGR~aHOG}iu=qj=!LVWikx$^}quGe#0IJf3L2J_o;Gf;343|0!Nq=d#=vzkgZ&QD<CwZ+2z-RaN<qQ^0pM8Qm#7~P`*19amxcLxYYrwJhbYpZ#t3x-yQPhD%fIAzSAO!**UuPW_BICPYjrT;))+{eHS#SY?xyKY6El<b78FJ-+Py3BK2`pRv12}VWDh<tZt$K2;Nt!aWzH28z8kQe1zP583fRO3VEB=ce1`V;p)s`WjW**SjV7z5Ys4(?H44dDLo43k?y7S~6L+4yFd{0)T`6_sGscC};`cK1#6;Uo#Pw*6|QHRyKoL*Qu`}D)r4aA17&T)eBOmV8!OD0W;ZB>{#(@cH_!5~17{7@sn;swYd5j)7+l~Ry{fu{#($6yh3#t+O#0B<Ocd>D#OW*CimW^|ArYm)jd>rm?R@ZDQfFRgMbd(x`JJ8x;II1ln>A)}UeC{ZKgKeyOh=BdcEmy<u}>j<6@ZBkkBsy9AI&r~UGIJg<LtUWg#=q?zVdjEYGJxy6c2@NMI4rr%ykcx#3FADy+Vb%DvGw<fx3UL`WbisLNsxxrV+l~8DA_FKF^XHDOL2lR-fZ?`E=d@wJ!3|fBRIUEg^^~PT%Q;O8WPmc7e<$@PO1eh5Xkp$l=>+QWi%iiHiMdKpu#z+JRgBX&6{uj$5FH7&3NFRH%rJFfAU`iP%3K_p8T&QFOy$@aV4Jl{hym_*be|LOby=IjU2hhmR6{B@6+>H}*@|AkE3j0CA^_-Rh7@NU6jIo!RS@}uUEp|4ZrB%IDQi1R(#Ri6ZYaC^Q3%KoK9%zyWk;zuoIS2wd%VX=^KZ!{H;Z9|krV66lFI7Dd+%aYk#~?T32|dM33#HH3$>!69?oCL3U^dQ<L}#Eou?B<AGw{EyR0o9Cn}*3f1x4|R~to>(8XWM+lo((ZKpZZ)|47_9TFYaGLZfJM{Q21tz5LiZxvv&PVzZ#Ag!S+mYjv56=?W~W5n!f<=Mmw(}ZaG^7ME@c=fNOgxa4b=T+77$lK*P3AR>yT8_4|LlyA3P?N->+?vk5cULY?PsPC^Ros^F?e@SRoOkUDd4^K-->M!0R+^8NR@Q(TqlLnugRF)lk__vQ#m2EOos%UX_z$L(0h{R@Bq5RR_nQ%<gR^Ts_~i%M=wqMwOV+IQ@=knSOIsgk9Y>$WX5gq8!7y%?If10ZjcGMf^O4+Oyz`E}oIZmbt>NCF{pK5;I9V;F6PV&SHPsNJL81I6utD@DBLC&(OO4)vd7&>Llo`K7i2p*+KFr>)sTWUIwL({FR<=JMN&>MKJOMx)(|nW9xTae^FqhZKs0lO=*)rIL1gB=7mrAJR!@>23IPgCo-W2(<j!C0gI+>hc5t5kRNuN?GlAVuT4JS)2^FOr+34tmaD?9~HVfmQmarHROrzoNNB+Ci_!Tx~^`xzl>)hCPkQv}GQEcG7@(o|+1Z3*bYK9LyqoYmN$>$;R)OK%c2Snh+?=9YG%%D`?}JT7g?5LhtRVVZI=vmAK2a4Yu+6Jo@&$}hjMiH!#}P!AS>AqR^!q5{1{T2M348JWPK{YMRA`YH+Fbryt%I4G3MGd6F+!yC(WXI_5OWrgefM%Pws$X6rdaJo$aX8)!|rXFqG*0&A&Uo~2#STI57@z(%0c#IzROwVOsv%eb6!`U#MS5*#L{(#4w&qPpL*D0VIux?|-4d}I6{{NAWp*qqT*;cFWNWQ3mJ@rb|1<<vGT|9&)a+l2li@6;GBMOHAm9Q}A3rMoFt(7(dM~9_r^_7Px{}Xul9JmFAqin*wth%(`Rab=!W1fN44PSi12Z047BoR16fepE1Rz2kr0CKAABkM~qAc0VyWdrj9Ao@&#FL#*ELjzQ95Gc|qU#&T5-Qnwsd~h?IpL6UUj>U}op)$QLW#|sPaP%^l{Oyy=;Zs!`jy<J(44(FVgXtk7!sSv<!zHs+IRXfPiuq9fvJh{KDlad}5_zb8u-rHV)oIZUPa1*$ejNS!f#^3e(SU#jvTgz-=9t9|Q6c$k_wm!<Y5)`#SasY+oLw0fbpSX=lUbAU>spZ9wizX?o$>Ez)gbT00Z4?nH-`c?EScRL89?Hfge#+mSqjL)0`m^nFb2^z@g49fzEkZG7#$^yB452|pVUS3&;}z;hnMq_baKF0@MY`F{vJ5Dw}qSA3!2FXu#tnA%n%@XrfT>DRF~pLAfzC-|ILNW9fvRz%!|>zg?J1O(+#5$WM>JFAfJQm{5BfM`es|R@01d<?}Ro^4~`gj1FTP{hNtUMED|rh2$->7I(bCg7W8MV0YJB)*)?Xw@b8KvMv|yf%YhA)GQaGto_`Xf3?9rMdDpf=h-Zln;l}x95lBznJzoGeoK~<~K{6VlEy4>QnWd8PkHm1cg>nAEFiBBFwLH%bA-V6eqN=h31PIj`5Y^nXDmbIgNi(-_5IEmA$x%rhD;jPlA@&b}^RU3#0ycr^UhT1(dn6p5FACk=^7erU8c98NQ4J@IKTRrn`a&~OJg@1&v>SKd&iflS_<)~{Q2-Xomch35z`_d3wZMq4Dq-~y-Jq2nMmzAaeycpdhMH^aI;@e73}8tnn@0mw?@5q_21uCT@t@E+-kA=>Sed_I>4!7o&HLrdky^NsuFVdl=$AU6%ax{Cx1J_K4>|qy>&T+LlIp{%Bm*iMBMS+1Fx!!!ITXF^N!_11;O~4!R&v+g(ODnA3`auAuky)p-t;0#I)Vn9h^>v+TK~)XM<H}shzLjfeV!ibC&MT{-L7&pBev3>iI#x&8%Gh+bM!{pf5x}m7aDxm^h9uA)1+LW)8^6wQh6#8BFR4gc=iS`)G{!kD>Vh$4iR@o(a5&ruHaw}(zuwq>>@UXW-`m;g$vDyfI;(9HCJG@c*}@L!b4ijrI0-l*In?SM<q?M6`tGuH2{Mb=vcBkO|xM0=<OChacT`&y~7{Nj`a@uQ8c>=3e3cM#p^5C$BEU}*ao=!T@o4K$t?9w|Fru`xBt;t;E2^D;)}#fA&k8})f|hsTsC~HwQHaPmTea5sN@YvzV1r+Ju<%6NXw0vP{2V4hhye0kIrN!#@`ZUdY$(#1o~7%DhI+rLnT0~n@x<ABvI~~0qf@u2!BYZKr}#kGaFsFX-XHmiI*}s#h$B=Z!RD(K(g8#iN0E0RHr1`(oZxnZh}-nP(DBQKnF|>UD)~0-Qd#A9nO0rg9Qf#SXB@mC|f65Rj<ydgSCEQQOPuptr3{1gt0PBJlakh{WL=SMS`(Mt<s2H(stAsCYd^vep$<MX#NNW0p3YF7^t8UZ3QYtk+ofqt*$Y<2m?_00{f|YcrP~Q6kUr;GRs4=THEF9*C{{`s#TzuG(;72=Lw$#Clx(cr91h4QlpjC%RK`%u-zNMm6XT&Cv@UWF03Sz9=F-)h&f+M809wl2vvo&@H!$@b(In36iiJG#>`h08f3gs4xvnD{tw7_s2^wW(tpQeLz@wZ-(lY5=Z&FClY!oozkvzgFi3GumzNkN1#@;lOhe`(9HB51xijjT|D8<K0s*^PLxg>px;PD<o?dk@s}NE+Y%8>PMj676b-^JyEwaOwB$fIeyU>#?jO?-dx@FM}Cb{&I5=YI}D0o;8>L-_lD9sWkx9AExrFn8_>ooO*ul^pgnPR~v5EYVkkaN{_$o3rK>y?(f_kemVa9#<s>3mi2i9(W9P9tW)P95N?=L&+?3p;t*<i7jnh5eG*;H#3!J(_Dx0JP1fJT@)75MfZ?mqqq$rw?!vbY{Y5A7ntoI<-J-P1Cn=NV;ocv#J8-G+v<NjK)0uzJfakU-EAfsiKQ|v*jCLhyp01xFp?0YwCSDeu$v@zx0;!AwE19aO4%HuAyouRnpJE<dt7*2080UKw4lXJ2WtW!^y426WJwt!X$jscn^RH8X&gs^9+yrK+nuDdnFP$U>e4X<@{>guq=E8P!C9vs{K;x`;#Hk3&<z%3CZDR7_a0iJbI+=J`6kAQS-)DG{|L0G&MUP_hnClK8XfXh0onq#Kf8qOA-D{9vLW#ACzhPcc@m)W4jQx<UC5nNz$5VE$)y7md#e0fv~`8(25&JpM8V`!Z<D-=A9hO!ZJ5v{u`*%gT^1fBY`|09K0G!;{RvwUr$~vUtg1k%I-qA6?Q1zfz^k@nNJomy`e9~j}gy>x#XftuSRLle_HTQdhO2o6#u=r04LG3H+E1#P1Jo%eR}oQ9vXdD78eoR!-`ypHR!if&&Lj%{}Ww_9=Oi+<JWY}Bg^jxEjvbHcZlgs`{O^72P5R>#)cvWmGf=8No7B#*;llhsLKyH&=Z2ZS8amno&zA+lv&yGj{=KY>*`i%RO`-9fpWpO8ne<`OXf$l7P`eRu;aZkDsl;KMH^1PaU}+e(YoT`>Dim^lX6NBz{<-GiaJdkQ)w=c7pKF>YOKStyke_>^eeS}0TdzxjUYt?ztl^8v1|}3*My!}XS|8hM>6hGNMif?RVJ%B|ANa6sd?lbCot0rX$BBVU>>#?=a+D>;3=i2m<QwKtBAy$6Sz$qh5YbDQpGT>&ncAR5uL0#juZ%%Cvrjx?D~c1_~yH-c7fql_;Hyc3+nD->Ev{%AB@w3{HH{TpmN~o-6NV=zoH<p^*VAc^|krx-JNPKCD?tb$EYzEQrf@^(AN)OK0Luw?dkfG8_RZLAGvE}_R#-{OgLO=D{O0v^!%{%s3-o>D!_AQpLTGG1{{}8{nv&R>FWxP&Vfs-fI%a)(Sd97-xq^5A8?3>1uGusMGg#cHrGH23inZ<(Rc}C0{4OjJM%vnRqtcB-E7K#i1<9?!K}UDMZbj_PRce-d@I3DrdecoiOOB)7=jB{{INMzHl6sXl@!GYO6OqmG~9|!-cc@eNo8CQ4GHky=GYCjfz?--R?#AL^b6^&6p+U}LEXGs%+5%a5=(s1`IHoqPlr#0Hf>2g2V-cSHQWd@tNaMjLh{F$nvXI*+@d+!l)%6)aN1H7!BX_p6@HS2*yD~H`4o-2+UTL(i_i>^hXO_nYNWn-I{$dgqmTbJKF#TFNI1}VrKhS?J!koH!^1!=2V=z}-=wX@I=yF=s9G%P6fil|D{+1=yc{96D+pMmQTz7_2*b!wo*J2>I!F8+eYLk4fC&2}j}O*u1l%q|E+`b4-KSS-3q6@c1OH_8M5bTqQyZg=M0atI;&S;ANe37;JJL+?1Br{iLMU_|HB;8?*=Tq<@sv71G>$?52m&ElRY{AxXhf%fA~4GW?uSouOhdTMb%(VX?Lx3t>|P#J5YGGEvx4Rji@Tq&&WY<NoCI^Mj0XEznHSCZ{r1#*G8>>O-O{r*>FWIN*gnER7#Vo&kZ<Vsp5A2lqJK!F44(?oBv$27sq5wRnjD(8!Qi9U3~(oE7I_@H_($d6^0=^CYCy_`4naRIP)?d)M&e?6F|J7_ggZI<7b`QV`VjXxX|3yF-Bs;Q-50YZXO^)+1#racfk~1o6(}Zz6*EO=$4%X|a>B69ZX6(#(Uk;QgqqKJNiUPS#t-xxwnF8n!qQWZs1}~!%;1RjS`Fe_(1|AgIw@PI?UBQA&vDGGYIl#d5q3YCc!8xL17DoFqLCu^eM?YJ>B|#3rC-UI3UPGa%UCLhCHoL*m!-`P{s=y~BIFJlYp4Q<Z|-aAUU$Oh&w_ykNS1bT%dp;VkrMR;j6VQK-^2tr1h>1SCgfZy6r2x?C7ly;fH0Egby@0CZ2R4Jbg<Tv3+^15a&s}t>lfj<i&)ge2kNTIl8l%viYc7@+njYXK3eR=6u{-+kisQwwq`YGuKtU)&}E`mKKru*XTE<eTHw`%9?j@2chewf82~8w)_|t^m@Vw!>L(&t4MoaP8*L1mwk5`%=DJ$ZKoB6OrAPH{^*(Z+Yg*x;?iODYfE5}94hTj#S5oxqt}4-(fG_W9$lf~{pjHZF59WGx*!Twis&MPD`Jja9&6vR4^Q+}F`yAfDH^n5?5LK0;fUR+?VyR&*e3#eJ(3QMee!=~;ikv|8J>-dNOh#Yr&C0~|A~EhCDMg9w<)*@*3C2y|W(k6$Ec)Fmp-bIR$S(`M0$doSdtqsRU}_caIUj8{9~#_mYq){G-4+28X>|C&NEr`AgSE+(T-7~6Omqiw#LlcOYFL6A+2|jyC^Bdq&$MwkiR7iyCr^D^sA59xIMbCi8EL(8>`>!|4OKV}pSD!Xf`yh!X;E{1v1GJvR(VqYFCG~2Y>Jf`{pg8B>4;D2Wj%#fByWNO(hH=*6>}{Wfq^jH=}h{Q(3~R=lJYlb$QOu0K$aHw>f@C+t`NQ$eAA6#IjYhdT-5pZKhSsmcwpb-A)A(ZOv}TtMOUFma9Veviz-wkE?yxz4J8+sWE)Z87Js`OI9mZ8C%TnI8inJ80;$9K-)fDDe3!9&S3;)K?$Qz<?j_$o0^+?VFLt>BuzKLdK!MAlv(yUnF>>FoL5}!M>3QCBl3_Tt2jM=*4^fP=X~9K=5CrTsvI)dbXgoS~<B?ed#|hmajt#egt4}*8aHDDT=1HG~r+<A<tb3k&D^r05_p4Wpv2oiA_#{oloj82GWlCRP+so2|h5&9|<p#&%x^#o;J#nU!s&SKC(#5ZK4{R9-k3gApZq%q@9z6ZTB)xC{&FN4IRLg~>FtjHDuB#1hG4C4Nvx`)Z&T0-AnyFn+2H(8%K7>?Ir&YN^vfXFG0weqe1AjoDbGwmjx~M3}^;D*)Mj~s;HKb{1fyT}QdUbzw(5L#7Jp~dM_RzHkWhft3gi7s(tsuYM8X&Z>z!s~(@dGDjVB7$!)AGBmnvV((uF-#KhalwT2jD6IBv3gdHLAsnm<-z*am19tk9;1J=YUf$?Cs@IN1kpL#*3aVMHL<v=5PdaOi`Nlm>~dnGVTC$@UAnt1)DmZQ%Cpf9u7VG$C%YjW=9}I0*Yu^`u4LxytKVH$W&429c*@PDK$sHCLh)5@M3V_@b7Z%aOmk(QNvmIk$>ErH>7L>94sFMn*3cUP!2@T)c-N+WJ<CtVHADfSG-TXPU?hA)*|El*PNE|G2d~#p=OcT`}YOVg{qmisu+}F6as0rWL5MEJBRswRX3~!Mp1HE->+cP5pT;CD8=ggqb6`1@J8Xm-nem>A;U>m&#Np$)=RJM#cX+#ym%8SXK|aT(mizhe9er>O<sDnY{GVi2!w9Ft{{gE3&AWA6_E6^I&uN@N=$%wrE$49{2+*On?eSxi7OAM`7H3M6jk?99rZaF5o}sV5TSX+PvO*eZGUbfx-p(nhhano;{6_qw>{Spgi^d?K0cBcKd>S@^dOns?NBRDICF3EO)4}`UXBdZNj$0VI7!Sh2AEF&Njb9MA8?#OB&fhW934uhO}Z(#YQly-P{umkkx4*>$YB2l%|aoAs@$j8NdX82Qj-Cpsn&_^u~eX08Ea@lRAS*i-S?%?Qfd97azu%S5M`^kAiOqZ%GqJ+qF7G-k%KqA_9*Qbl70=UGvp}2KGPmpL)Vc{(5v}R3EG%uwfq$R3QGtvmv;1K{jDsf3H2Dc+afj<%kmt+0r&(TUG%|d&>nC;=$<nHEQQ)NUsd{*+AymXZ8o;lAcRAqB-MjH(epup<Uj}b*F(zcyqYG)BK<?cR)fYYLI0AwKj2o0y-N2|oBISgeKAY^8+h}wRlOI0geF;Hi4_Wn0f_CPz(XHxs*;=Ks$qd15G+-fUrYXP)t%D=a(tuu{8b;jy;Csc5qJbVR#0{J_l5)^xF)dx@2{i8!aJFsRuRgB`^uk*T=^9=OjW4W?R?ibO4rvIc20o>0TS`ez>7WClX?Hf(nvn>K)vWho7QR$7!%ykZl6vMvNxFjZ383AKAK!B+(%D1hgg3@9SExL3d-|37$QUwH<LD$S&%R^y#l)sYdH$NFU2wzkK7}L!73bH;rw?&%sQ_dsNR!zD@RH-rN82|nd9Vfi@}k7L00=U`X*C!IvdsXD6lyvSX_H|r}$zf;s7a{Z9Gb7mByaY@BpjwwG1RC&V_UdE&{ZdlO{UMG(-GzM+SgYAxhGYt~=F22{dO7WaBgBSFAhpa@?$1-$Rk1-;xAb@`Qm3hVNOZd#$AzF`TiVmJ>dZ$S?=#InIDAMN(dvu*)~DH@jbHY_CT-?J!mV`TL|xkh7tTp>+TM`jrQva}|`bU%p!dAn#*))vLT<?hjnqki-e7F0Ovb0<hnRerwBl7_Jktf3%FOHz6zUMp&K)8qQYihy*UJ1%*KZZK!-3%*aJ^udAauYcimQn?{!|GWe2`%GDo8!Q(a|`kur>KmA?J>duck;W<eRF&cJmFo|r3FsNhTiSGoex!@QmRSBF89`fX{K!Kzqr-EC64EQg=RLcLu*A&G?r#Az9wU2RVag6v{W0o=xJme7imiIp(A_nSn+A1``M(F8|YF($7;Sut3Jol{s2^74gMHO(gwqOQV&k)mFa(@Td#J8>u>c^2ysLXo9h(~&83x{&#l%Sc5{?2j}>AvMweG$eQOP@SBD{9;egRCgZhx1NlZA(%jnCTsA!&9`gqai<XMMa}ZkhIHdmUaBqWF;%m@{LElmaI_kj<H{&Oa~C)B0)|27xGxUV547g5ZUv!M8O=U-c3j-?BK0lVp>_Ep$@U}B@ozsA}WWXHA66R8A`lp2D<V`q(27aYx<ji`cNk(VeMi0{<>lP)gM(_x~+WZPYtXhC^8saN%U2)DOsTWEM7Fma2m|}Nd`Xuyax(NJx0m^g%cb6L~XX%GI|aQl=1ot)2vcqwd?v!1PqQUZ+QFy1-3TnR~K^wqMz<pra?Ju*=D@eZmwd?uhgi8`6VTiSdbGUY_>69_4`oT`Hn3B(>wS*G%8~fp}yGajRE}{_x}^gS>1Wi9Lku772XayciiMYc;_tuqYAJ<>3jmesQe8DYNfnbjGyp<TC;*5Bm8kV-{y{C_FT{{$=;B@i_u9gS5#Ku7?_X;HPm3ggsb_+_F_pgx7F6TI0zx4w3WN(X=%oXXikGL$XYqU{{NUct~S+%aDT&7199-9{sc#W#?$d*nTlMH-lruh`nEcqPy@f?SbPG`GjoCgZ4?Fuf!XZVnluYsGVvc!DCm}U8?b|r8Vf*r2V2#TNxjB&FkAJRYV|^E2nhQeDddE%-{N|yY`dBlpNih$<k;>uaKQ01;R)GPd+chH;Vl-mAoGKiMw#5AulOa+UGe+U>lFA-4UtJd8hnDqa%Zw62W|M6JE8pCYL3_s592L=pW$odIhmKEl>;RZGr;G)a|;_m*xPZ>T-Ix!P^kM@hFy+NY_fG@vCT4sF!LVhtLW(|`VcSIlVIqqHt6@|*;AyL=s*MzJzjs*5i^p)H<Ka<Ez<kdh}+XuoXqp9WhDY~yZuzrk@9tW;|F&$Xo;T$B%Md&@_Q9NC)v11I`bbPo5H%9(iM@=C-7Uq>4*ugX~g)VTm_l{Thl#0j*S&?phZ4uX-{>-**AOO0Z(!Wy;60g=0Xx^pdo>%Rt`1P2`(9oV--|Mu-qm^pPWVIjSff<>8LaNXycy76hNO&^tQaAt5yS%hp+hgYMP+P07E6^ZyUUfkZ=s+ztSQO$b>OWtTR#{txt)~J4#~%)%I{a-1w2!9ukg(%NEriE<#F>1aEyZ=LgMc_VKFTN`r$vtIHWmYag~&QG-|@R>N0V8b5iEOs*V&Ffh>MPckd}j%Wiov1#?GP0H27Mr;5jt?Y$3l&VfI6DlED$>eQS9jF>gV$5C<BVm`ic$WzHD_130!8!d4q8Om^*UTWlzBb<|gU>vKM3v%GSZ3bkdL*HN>twoE(4lTPn$5nRI7qOu*10699WYsUgPYon<gE{SD~QBNqi-RCIJwrkgaYK)SPYLGLayP52*W6hk)js{i{BMm-Ep+llIrIKUD#Zw(}{XYJ}z(LwLTzuaubpRcz8iwQ%vhtGi^rTnDjI8@glqhx9A_x1g6~wDQe?1`LTBUK$dA3peN(Ws)^4F)gf3Chj0?uFgs@B72hZ}sXG+PjCylY@jCW)Fcv0?r2=~(BtwE)II%j!54H}|XE)B+EHwkwGOI6jSN0LK!N6bRza@&xZp$GYZQ}JY7Ry%0)UiR=4Ht<5`;IQa(tbExby#*G10*h?G|Yfo9Xt%~ByWhR%4!~W*vZ@>at5lZTjduA0!sr7>s+YdElm4Cz?Lj?sb#k@02yw=`<Mj9V;$(eC;NCW#ha!ri`)rN;=dmTBDKmR7_Zv<;{D=h{ST48P~GXXijPxo_bQEA6uZRI@DVq!5ja>M1P+7$N2s4_^&~6kD41PU<<P~_A)YVFT~ai3N0W)l;&9sxM`S&*b*OiI4LHL$U~>$4PsF?_WD9=PGizwop)HzdIc6M!`B25102xE1qaRH-9+c45P7-aE$k)GA{!LZUd+ZG(AwRPXeLx9u<Nbxo>e1#-;R2;!s<lEdm3Q`qHAL4RPyJ3zg>pLB;Z_D&Xt2?sAP|BJ0A~xajuW2<-scKP5!Km4;ZEMRdWQt7mT&G8+L7cGfc@8%l}w`ve<vhxRxBqT21-y3fy5YnnmgK36iG9f$)dtf`R!^2Dtto`kLdXU&gWvW_Qi`6q6I{iAKN!u-|{f{qcffN;T{*wi`*Np%CTcojj;>^Tc?^Z4dI_k_%uBg;6QjD>YGXAu{t@r1fp20PmxFh%DmgQ=PckKtIVJ#xOq&NaJ&0gpFo;F)|BMd(>@fbaQu&m{xwjAAhBY><+3uuXHarcO4KyafOSODEpQ@r3Q`3=@iuW5y_>Fd(NWKkZc+H_plADk_ZQFB5m(YT4{d6O+#qZ|&bzHLf8VKD`sz2)a|nVvS&fU>f8m;K_}Y^`4YurBUcWOH?oKvHdt0N=bdog9bf;6I>}E^dAjsow|Bg_LQ(oogQU2n!+xRW9SxnmF^4Mv35_OP7Uz|uh%YmIf3q9p%yqgI2OK~ue4rr|x-obXU;>dRfdcO#4t6jC57$ZaPZJ6C`qTrtF40a*|6QVitmrtD+T17+V#)Ei@1x^CE>pEuE;oU^qxV*n0<XDqU^_*iZ8H|}ivbn!d&Ihcd=Hh`+?tu}WH}0X(#|BEk(NSdlAk)XR-;|@#&_E9tz@{j7RNAE&ExyJMs77wYMl-HnQ}-6TMSHvA)8j%SnY)Ql7gzY7zF!wa4Qc0bZl3SBLHoLuJj@%qU-gEtqno!?=@j`)u+q7mZ$H}F01Oh=DPkH#lOKyRaBjx((cwvZsD9X)2b1&{Lkxh>vd25v^>l`}v7Ld%H2d}wfSZF{3Y!leK><dRTqatWK%0g_(!=m8Q!YU4A=F)K>=u+ZPKcR7HSunH>fl$;t^*8!BY_|5(b`Uh@e)d$xEkriF+QJ|@c~Hy?Ga)s4MKU-G#5@_eVk;Z#RfTDLvuz?Nt5;nlZ}8HmAvz$y-pHfp#SXWI7Y1sme%j0xsZM=ft?(T+8EUYqjKu2rU&kou)XY=465)=Hzo{Q?N9)vlWsdA1`HbvxgepbHkxukX;zuq8_sNf^)#aEjMPs9GhDjlPCp<KX79G7-}IwATysl^8Gg5$)|vF_jDD5Bm50F6@Sp*7AG@qOlgFSg-(rNg%o-+KV%-7V9{brLrBMj?DA1&FW@X}6KgHXBZ8lF0N8=Sv`jOA-;$ak<4F|(qAO~GNqUvg~b~us_aA<?-I6F?d5utWO6i8u%;taQYEB8)bFf6s57D$P$e?4rzZ#d6G`ejFG?4iGO4?$1p7Z8V6u@1l%`TG|)nLMSN+=@7PV$3tVMnZUkn;vE))<z6GS3PvUWD5Z4K`|Qr9e`IF923lTahk3<fUOvE?I6%fq>Si-c~*I5Nt{oKsygj?(?bDb8B>ZP_AoITu%Qy~bsBZBDnt$D$}Zuvynjm4^AvzXB;eoh&)$f#@VHWfGgjaTC|*7V(a@VEGsLV1A+TF`zH?wMuziq3g*SDkJR0tVbJRz;<d3_fKhGHGQ4xrP6m%$-<L2m;xS)ZMN&-I?92j6rE#!U1O(acTj5gMMAvWzT!uSk-vZnxw@JX+er4uP{_pHL_R$2-!gxi%jzcW8$B7;>ad<%g#V4aAQ?=spR8PwQ4C!z!T)bcF#!%mWo_v&}p!b#`~JtUR+zOl|wWO3*E*3Bi5EzrrN@@pgRZr0dI#FmmRjs)G;5I<_qv+tlvL?hbfX2Z(@2v=OIWJeXJ8TN#7EeJk#r~OV?{TV|NE2|oJlMmUh0Mi2Q_x`?CrO||V&j9Rm9DrP_nv=nYhufBJT+GD7i=!{oOQy?4u9VQ88I?9fnOTed$M^0(6!$+>rpKPmeYgLps9>kdWF&Y(3_z(7Fs(Yc_f^mK#WNim=<*kTEL6Q^T^^dcduw*{Hx9jU(1{V!QR>6Q%u~i!;xTh$LpC8%0!@XoS$rKFpXph*atLf8CE0i66V~j0;dQ^_+K<i-*Q5gh=Ie-HV7tNIcH6HE(QK&$D@#vqx@GD_Hx<@zBhS5saOfT(Op@u00hQR}rVv8BcP2tt_j@t{V15wpFGxF|&PYJaZ&i8JiNaFxhF9BM%e`}1b~4D2pg~?>%t?pq216snwu=||7NHk#dop^vG!YBkmuJwU42_VSPey+>o0{E~Rr-gsxnr9@O08OJ12r9YAb2PODlj-bT;L(AV6nd&j7P~FXZ^V{k8=`KQ>y7OE7PWqN+o-EW^n$sUnkt6VXy>ZZr5*0Gk><FX5Bz;bujS~hn1?tlSC%VV-7YDTi-qJ1`Y)tK>(%`h4xrs7Y;p6?e{sdSL0+Mut5T}#$Vgp<EF!a=ecN#Oj`03DlR!rVS$EQlxiZ4X#p*7wAF*yRprJlyrz>nD`wmoc?PmOR`28<_hGAmSp|0&mT%h5$!(G{M)B5GSqZ^GaDqcXj&x^vO3naMY+&%GD8kvo?D9Vug(zZ4YzanQ0k&-_>U=B(9cB$D&beY}lEWP%9OOz7jUWOt{Cp*(AyG>GFAU+#lf{t&(M#ZlY0iv^mKo|G_3&l2WhrSRGM2_iXev3wpR6XP$J6m`wy<{jX_8vVj{5>D`$r$7ko01Nz!;z!b|695ZI+=+t3t!_UYMSX?*ZenFxAx>+<h93e7&V5UNvm$9JLr5yRqvxU7sY)U?p_=_llH{6evaLaD=yv-~?+Q)N$JGrkydtr`c%JXFvL3rqhJ=+HzIV9DwKC%Yv7RDh<6bcn>E8VS!ye89;9(V*P_^Hs%ym{xhO0cXZ+n>?U21g_E^R+J;?H+XU$m0qgs<enS#AytlB%&L{Ds8sUt`PevsP<*?c3w0Qu7K(K0IIu9U+2{cNUfCwb>U*Qdsz7kI~O6Qp?aD?ZrCv}~=i{~#p2v~@!n{66yubUsWODJh512VvHd3Io$<48su&49-EdKn2b+krQ;D2)(aK>>KF_D0l6{}nSiUkjJ)yMB=Tei^*hx48qQxih|b92vJcslxsOWX`>yB@ZWC4o36{P6@*eu0Oj`VdWfP+D6ph*G5O%WMv7wmtS{B77weeOOJ$I>$U+W5R>coJ#4aR(<fKdi~hXVMIECO!@LdgMH`ILR6`_HteFz_LAozYiJO$09HbP@#o8RDP?RvCw3#~lA^yTQ;ktDJrzzf8-dbE2w_$(|83wMTkwGS|P9DyoLxwhtlIwS5^K~_ndfUlQLZ-PlQ{K}+dOx{CvI?m);5K8=NRo^M*;4Wa*EhAb9Y5vT+foh=E}$MCteSg6ZO>oW_m`Li8I$LB2rpl;Sf=|BS|g=*c3v<_Ww)0F8W0MZZu*b9kh!-;<6^qv#W)cH5iX}Jwc@;yz%W50nN+w8&9_+<u$09d9iHn+uBFX3O{iSM#$crx3n@Wv9DR%|MG6g)N@}LHZkQwmrN&J<`e0>9hY8F~_LxdVx%hii9F<S*Lp`3=Lv0*`WGQf>RG@SckL0|AsDsn+@*|~IAq2}uYP4ifTo5e4pN*?_fC`&Jv^frv4p|*~2I)!eaB++YIZ5y3SYC?|`?RWYTdHx<DX-cXUP;yshV^iWw1u?)MxzpeWa$`e*FDFdPBZ$x;IGR88ahhv{}QyTZK@;2y$g6af%{_~j$Df5I$P|cr4%GYP8j$9o{30;wLQfJKNq=rfUf2kYl0@({@sd3rAJJ@d;erRAdxWLQxQ@D0qA%Em+HtTU*IVqyqeV*be<@wl7wjWR&Rll^-EvNNJAW%WzjXC%w@UkD*A6Gjq(yS+8ywn7*fzY)*$)D!ic$F@O0Fdw;y8zjxYbab`zb^@dIIa_c9a%u>BF74&~zd_IG<UE2h)v3AbLqr?8j+&}HU}kUAu?cG(jA)-9og$Yx)BOjZ)@D5ti|PEl0&13;Rx327!(Gk2-yV3kccz3}N#iM;JqkjCO>q0yDvwkgOr21AnqmmWAwm2>=D+y@rc1R_ALw-nyg|9J{Ucsb^?-VPO>=KPOB)9sH4$F8fREJB*i;~v|2BLNC%6tohU*If{+9lQCjTfd-(E#brl*<Zc@sQ^C~ORX-B46Q_l#WItDv1VvcF-|N{!kc1m3*tutA?Y#A1RFLtkpXEcXuv!}ch4uU$^%%}`U+k6_E8}}YE=Rd>RyjH?B@td>LIqcR{h8=LhaM>ET5(bWlK{_^VmR@09#yXUz5^hcc}|DW!^&XNTr-=ar?>P88PwFg~v8)xHPv`^scy8z<<gXXcc<k7lsJ&%$`)~ZW>FBBd)^IlZ$bzv9C$Tb`aF<%Y7%TGm~aKi{cu>zMVJ6Z~Y|_8;DY}w_g#Ah3UnNV0C5jm#8YyD{pRn{oUx1n>n-mJlRpsX4~@LZ1oy*I6fngy_BT%qK{!+);ex#ZuWo?yO%FhM;(lX@qM3p*&%v$@Gq}BNUWc7kb#gZYc(n-c9pyRp{fX2mcb4*#;bEi3oAoHSPRMoE!ZLDswu9GwC(Vj0|X`4N)>@x#sxeOOj>FhQ^`+jW(M)~!b9WHGEo5}`K`m={nS8?YY6%=u|)cv<`*wUqf4CD%1}{)NyWk(Be2+JwPsfFE3lAsO;Am(jcLr`mj#MB8Dmib_B=fwwf4$a|0Ra;t0Qytc`im-I`U||Znm9wEQNbQ+k$%Mg=?;GN7{A~$?_795G_)1n5yWE>!8s^L6IgeWvw8wee+KQpm`$8&I0K&V5kJ5wo@1YECG%^^VCq#$_v*rTW#`=#oo6Y*S1B)OuL^KgQyW%L<4eOexSOvPS+|IOrWViNC%A&!blw8wHRpqc|gNWwf|)R0Rl&&!hjM?Bl(6z&E*8miN))YCl$}2gZ2S7rhenfD?H$zsMVEF&Xd&V2d)S>(pWU0f_@r1MaQ<u9`qPb3LG>-2jR|AP{?q1z=M12M`;@|+IDy{<fJx(yvNL9Mg|fs$-pSA<$t^`-;y(c;jZK`4!H9VIGM-)7+hU1{D8G9@&qqauO`Pd|CXj|l+*K5LmP0cr3`;i5CGP!xd&!z5!)0(c<>!CbyqohlRwN59R|gn!Qh!WG;>_$drFhs(5xCpd<?z7(GYdUq@0oI5xp=hhKncWWGm*(#;ZYCR=}wg#Oz}WnGOnpUUlCVc=`Ja)uFMo0P>H2<uHONq41FYd;-0KYV@XdvGDe2YZRkhszk_BM`O4yB~MK5vdo)i=U3?rNj=Zt(Q8+0LJ+g9p4H+QuIqGwFsX5NcnBPW_-0$VpBm8SduX9GXAe@NyG-9hKbSIZ%qMSAeB)g(FI1m$@1^AJUKgZV5Un-YCsU$j07{LmK{|!0Ibue;k@>u6rW35TZQ5-gEoBjg*P&4^+nTjmcA^})Ag<TGPM_|{R=T27RgQ55M-Xl{RLEz(-O|a?Q=~6AUPaIl=rp4*&_4>Pw1FsGI?@VF>jrJi*-W#Haw!J&of&o_F4ITv7v%=E*3x@?puK*ij+k0czcS9#LAF9)0l4$j2}>C&QYahQq9DTPa?u$dNp}+)D1U521ek^otxcz3Ej%9pmnDJR@Bk=wfNm3Aw5eWDh2Ex+L4SH^m(ve332u14?K#P%@#oL*T2n@a*&4-a^JEJDgG5HFQgF1zq8ISCbu<y0a8%2mMN{TpUV*<U-LA6RHXs*mj9^&4A2NU!_h0dNu7Q7{=xW$*r85ou$Qr^GLwRyJp`qQjHV2UhoSO2`Kb^)5EDoLV524thUXc*n2~PX-(}=G%Pv%+sa}<@kqdnKkjM)}D0dRhfYB6!;oNcsd?PKG82=|kWT_?YM<X)B7za3~GWOXw@L{uR?hgcUtq;0eeQSfXBEA3%d%&iqw->Uq-+3D0Z3Ln`hy?P)oS+TOAIF?en8L7wm9IF^kpe?BPwBz1csN<q?37dJ|n=kea1G#9_P3we6_YQt=5^u0qMl6g+ic(41<|nh@*CeL7D~I@CtDY6m^JO;(_>X2a0YncRP+M&1Ywf;fy{6^YeSkC@6jl8E6Rbt>KyKq{z@x!HN9wGdmVoV>R&gu;if^bTE284nleWZPR1lpCtD&lpZDq)~WN&%~9Xl@Z&|=r_q^J-g4brGc?oM7<+V)4}5EMqvj^MM02(VG8l2fPGi3qw-$F=e6qm2vHtrMJKEw2Q!`lmgL+=~2w_?Joo1-6$)n2^vZfS%*>(WDG4vz11MC28AY3F-)s_A_(%{}6pR7NB!c3qBzFPk|B?-lU6HfW06sEtJ_<e8tjP-!Tb+9|lCwOO>TzXKU%x1pI^w{~J-AryF?j^J#C40LUks3u64?k(xR@0A1pe7L4qCbciqY)aDpT$5=_oFBsfsVon2PnimJ+$y-WiKg~butBeEAZzDFqMU~!@&EGQzA2F|}CH+K=d#B>Q>r;!EjFe89x-k1M`{yY#2RFr4jDO9Im{wg8v+3Bp#Ic(;FCuWs9Fbp;Ds@1>$iC6T3L)e+$+sZ9BD&7(^D>&zk!SY~9La%+EgM;TtPY&3zMIs4-y!Vdhmw?|YceD4QRQJOj2;H^*L+IK{{;uNm%bNt;IviX|3B_191|zQ5^XT?oc>>ge^-*Ht%3~7zc;(Y5CMUKmE_1y3|-N>^8n^f`XiT{|DMPfBkzaNQt}G<(1V}T4R8_5)P}i9Sa9+^TAyz#L0{RW5v$V$_uWIxVFvN}1?39N|8?s0JtJg7762km8K`0Vqo9Tl1xh@$E#%kl^ywD&2x|rk<@7z4&_^-L`;>V!g5eMr90O`02Z8f1EPi>z{pX1T0<aq}w!7d0K)k%rKuOGKO%cuc8XPw;r;6~UVaGwV!Wj&`z5o|rHr8_l_GYPoC67t(yQG%UB3bX&19zSHT*v^1_&xVM_xeHQ9EtOGPMbdTZUu+j(TR|Y<XT$_#-5?Mgr%J0mjJmQzm6j$1a($^l36k4Ek#uB;i^@c#=7r>^9X@809aoB-|UOo?P@<tiFBQ`=r_yhfjP%dS7T@!uNHtu7Q$HZf?tKwkQ610)@41WA!d+_#cCOfB)0N1lzz>ZhbhR8BSu?`)FrF&FD0D}p4n|m75s%GOZ&$p<0<4EGC@R}e3n}A+hz@QjRh6(_7cy5@W(a_QwUX1HC!S)@ra{(IXPv((j4CqvOa%J)AWU)JM##zcVw-r^a}|akWeqNH`C&gxNOqz?LKh)J$NU$nIN;9AYsi9;!^knt}F(I5y+^B9E9(DEt4H}wIiw6#U!mJ|EbN>l1^&CC2AJeh{)37(JPk$?v;DUKVW}nahy0mj<t<5ZHN@C?Oq#gw=$ck3&mVVSus%gEPC``q5Rg^o+`|ny-6L7f8tM;vC?43U@5m%2q6UG1PoT$u=xz-@PI{oH0(zjj3V!2!3S1(=QXGG4;GSq{Oe~x0KvX#pTCC`&WO5dL7Iwil5RvtV#!zUhxqal2=d<up5{6`8sa(MXvz3^E3yhaXuPj?3}@~Cq!n9c%4~VjYN>`zMb-$&9(U!^o`T&?1FYA1uV!^^-tVtyqt|otcT0ZOt_Ex;h>jF_jW6Ez<lX?>CPyf_w4YL{->(~`kyWF?WrngBDTy!qyR9lVKDn>TFFveyLNVDa=gDR^%s0J4%IZb7{$=*$P0EV6GuheEf3~QrZc=<25uXzi_}r(tv774=la=JQFGc2NN<8NZf5h{JXy?2Ij7jHb!UTXKNeY75l*?7FPskiaNkG~a*-rJ?YJ6ahExq$13tz?8uMh5l%jfjA3yQP&c+yy9$0T9c=KJoDvJ5=_G=JjR1gl4@A^Cr{v<m(85Tz~-vLlji=;P{SjGfjRzYvhvs)8}7<0yp}os*hcAfy6#G)78)kJA(ti|#mXrrCa0m4m`O3db|~LiNF@0xzu5h>_WoDw$@Yk;PVHSO#gg*O%2QhdA17;MpMF3xsw*w5yRwm~8)AZ8K_}4{w(`s(v_-G_+V>MjN7jET8m=+T>79m3@y1WB+yyDI}4cU!})Cje!AU^EnYwtyRJyvgtINU=`(8IYb9}_@WWZl9^|O21k8zlpRZW8h=^@CkNsv$FjdbZo9MyXZaesG`;aXTDH-70Y}faoh70GF`l3NVNX0?Wf~t-38H%T++EciaJx?VLbQ5TcCb?eP?l81+|wStO)e3%$tLfC=nKt7Ynl+)UrRSq=j?4Edn!4pox5^~2}I$&VUQ${PN&;by<xUcz!A_}&|_hF^~$<j#1Foud*?4>H~d+yjgH5B1pY4G^a3abe#}?Fx{YHkspboi-+ckM_6yieLk#%8%-DdxpU3?zLLTp3L)i_Ch8D8NDrJorB3{M@m&Loa7ZpFZP6#xVJaS*2DzvjR5b8h#>nkIY;7=;|V;p4DYw-(rWuXWW-GS|!3{Xgcq;}zrfru!N6=kS_gg4@CJ{1Z^aHZKK^yyA6@rx_>)aUMtBwmDG2>a3XvJU;YhEMY|u<b6rpd_U$c}XUmD>9Hg)Nz!OeJC`eGT@9+W0i{N@uQpWAq7i2VU)^b{s~uyI$Ir>t%{^9ON4l+kM;z46{`{veRJxb;I-s{CL{DVHu#%ZX{;ED-qvbg=9zM73V)%!8jhC=?V`I|wVtk**%zR&h&_VDkf9Y#(d|KGc)^Qf;k3lSFNYC%$UmIVAK?Ltwt~i>@eTp7%^>j=VE&}IbmrKsxf;7v`v~F~u}<ewN}uom@^pAh_xqpbH}(GS8k=Gopi1Qn$`o%jsRn6{&B#F1q&LQb`9j0Z2*;<l6glW(=0Oc76h|?5uwJ?8)uLp^Cc#^k1Sm%PW}D@aPMon?VO|XvQD8}h`+oVArlMVve{aQp`R7ov)btK?V(z<J?YuMD4$B~%2;G{_l-n;&Zd%J=%N~G%udaC%x-B_zo0BiD^?IQ8!@wDjAA)>2$|#fw)OY(qR^GC}=I%>{Xe3%{N-T%MuB<&NxbiuOf}QHp6ox1ws=2I1gUfdB+IA@^Nvi9z(^L?&f$P2%0sgb$?=2H*Ax+?{Uwn~t(TlM{q9(J!Rd8zXm*)jgwxUeY&Djt<heU5Q&iDGoEA`R{jaU{?rT4dw)U-?DxTyslu!ng@Cv0I00Q_#WBsSprBt&MG_qnBf_OC?gU^C;FYrx#lXb__(UZA%_#i-bgmzW*Qyr0klzuhDwREvd&oI0U$lCfs)4B<{XY<COy=4TFglg2wc%9l-orxm}^T*@4tc+o=G-%=OOKPf9q7^{$3K=sr>D#ZglpJ*CN8F6v5f5*Rp*&M*mkHTZt@XI+$yEuT2^(g4QL1<Iu-{=q&mK<KYm?;qDqu?ZNN<%lI9ge>&&vld|-EUa-2&ps@cImk6K53w(B#>U<Y(eS+=?Q4hy8ifC9@9%I;P!ZxgqrM(NB`L(Y52Effwb|Wl{?wE;<+MmL0t{H0k6|?Bjwa6%{|3#*o$>nnY}k6j9^;7V8?4Ya`lBlLh_7*0dC_#LQx{Q4Arp-G(OsL?$3A(G=ai%Sy!csm6o5G4yORyoGo?ZOvmJcTB~URaw4WoBEO+Q78>AEImiR;^x3*~Pj>W9PE>aOJd*!7!f(L80!r|&f=aGO;o7_aU6#!+EGa25rQ4p<K8l$%wqeC|Usdzohq4a(Kqc(^Tuz*eGE>0n^^$CDZJVfGN~tmhv5gNk5(}9!xWPc4aG<jeGSlSIK`FM*YTC>&dJqa=h%EJ9cCbf6M)K5kq>MaKtG2;<;Ch77OkfJqAI_^N!0&)1^cHGq3R58u^!@l|<Fl+ckPtT?Kv7*+d^pSl%O0R~{rCw7^&!1Iv^ZnKW2fQ3A>9JGrRu=AZG~_><!3ahqo5UcY7zfwBj}M#?RiB^W`Q_L54jStAwx>MVtcj`2NP$ASJb}{7ybQlx@!~TE-ssLcN$17u|Kg@x0uFhT-vLxB*n+fuXsWdS?B>^*<sQ44@!it=L6MXr|SNi`23A@zPALFK0M?2DQmuVs&~^9CMMZ@%mw##9b_{0xSyE!cY=Uktp>bS+>56;0c6`qiMMum&sbuzh!P2hoGnQbKeWyPZ@_@yr!Z9yW(Wr8Uuz(Vr5$6rK1Sc!3k7smY^-eBd-&{RfY01>@_+d(Os`s)$E{#c?T1MrvYn+w2$mE}XiNSu!bQ{hiYXY(LnbBxZZQ%SYYERXu~az);NP`slQas#7LRz34YV=WW(EXmMoWbQ@Uw$%wc?S8AvXOq7anT1^?TmUb$|5Y<>;C)0#X{sit#XUe2xJTNQyPeeZBa{9uygn381R0ZYi#;AaYsfgd30~AB|zp6;yTgR?U9NlUX95N2Nq>sTZL#0l(%ze}W*in1J=0XKZ;=&SCO_<(g!(z_3#d08F=tWtXaiHi)<(a~NV5YD1TEz!ZvOGa^nnMD16k8FIMm$N9@MYJ{gno}3b@9=aq={p~V(Y8-nihEf;?wjgcA&3NgzqdYWmJq0`!**@HuS7w0JEiDhst`IQWj(m~)6My}Hvs4=yJa2?wb>Z4!T=Xqt&IIYcx}!|mZMU55>0*EZb4N`bXG*c8z?DvF=Y-eH#~E1uFtyNr;Ajc`jS**a2Kx-_T;MWlV%OzJ($cE#oC-FJFct*;)0!a@Nz~fCkSi}PcGiSZ+^K0`vq}$R$1T(kz}Xo=cmjk%K>nw&3>8UJ`=aH2wg}PmVR?`_tjTTjxVF+5ryB^<bA;F>8HcAFAy#EH9%e3RN2FisW(eU=pBQD6HQM*fdU>}+X#i{e94j5*kZ8yu7+uE4$x-uU2j@Q7sMQZ72Ax3SJ8%p2I(7qhR{DOwm50u;p4q6*#vJr=`sKWXHW~NkZitj4fwK|j048CbNPEuP*gWby{|2Y<?c)lCEyDumk728kU>>I91V33jKpPv&>|$V`PB#t#cvebd<rmAGJX*L|GSLZc>EsZPV^a#SH3lU4)%j^N;b5Q<IksqzV*BFHbZ>6Z5LsBvGA^QCUIYgygf6us2z~-A2;)<>MuLQ+n92g$!wI$!HXC;r?l%(xLop{*C2TY)A#YY<Qooks1<Hgky{E7Uq1<Y{BfK0(I77$qqovpTV#`M3dZ*+Ao*=#;$G7g|-M);(L^;|m>E-=E)X+Dy+Na70B%%7WHJtMyEVQIp=o)bV2p>woODM5PR6JrpLKE!N`;8^c5|w%!W-nO|x*XDb72&g5QYo%zv~4B?S+fq}+cm19C#qf&P?J#QAbs?`^AH4`MPg4nd>I`AV|Y+3OkEr(sXy6!VLL?J!k_WNh!qeShbX=FGMM&@SeTw=WE4UkU;06NGJ`xJ7<q$=<{?tUW%Q-(RS^xk+c(RYTtLOVwwkG;n%nnb3g?DA%y1Z;o2&{(cppsJS^PsEuNv$164fl1j!%lG6_IQNGsL~I1gOEdh<?~aO8<7xRSozb=S>$_ton&j;1;LjTZ;kQI|6FaI3zRhYO31Iz^gKQeAv45*7d(5X}LVfNdYPd;u-Age^DUb%1t|^jPRDUWRM;n*hEShcnCxSF9H_=(XFDOV3;TaEzLt^BnFuoeIQGk3Q-9{rPNpkPztpRZB`3~(tPne71Oy2wi;HU8YR(+N>I#YP0GWhs)At?1Ej!w9)$+#Sdj2(5#Ui7b0&biDazfU5=}T*N?lxBOcs*`q?wHF1cT<p1TClz<bWrNE<`*<5FkiQ^)lK}F;&s1P`Nxcl}N;VYf+hO+C-sD<y<Kc#>PEEgevDE7FtW^^E{phL-U*r4~m817lKWX|2@d?QE+(JJfK0OTwI1ZAG5+m{{&RYHzT;@@!T*-N!h?2fi%B)nc!t;3zAMg?_)j`o=#;>Ry9qk8cNlCpg9*q+=qgoSqjS`fKH_k^iefssDi^(I?c?ZO!cx@7&?_or!rx!4y2TVA`ncILqowK%2XZ<oqaGg)-`YpC`Y%W%YmlJ>8M)h=wr!D5E1`)PM8zgW@3U8&@fnlz(%=z?D%oBW5=X%rHc><KQF(8zn@1sI$XugN;((WCCSG3?cF|>lKVAW_%IT;JNOL0-D~LF+|s+!r2C)pJCBg4tcy2;63CIITP5KnMy4hZNZcqJKEsY5m3PxDP4gyqJzWrSm|uQ#O!>WUgUjnpHAXqo?i<1wL&*PH3)DYVE;TZxQQJ94!Xv!^6un=-3v@y(p!0$8QHqi1FG)|5@VZOVi~b<$+k4by?8SD>ikS7BA+{In?|;dA;fpvR!gmlaF+?hFlXh_a@=JF9f3j&*9(Or5UI+w6R=#e$prExZKO&6q83c0>ZN2wacmTVaGa}^Sb8nC?J!VKGJ9+&PBDn@B(h%X3|JM2Cx8zVgItViyybK%$K%Q&ti|(awKV|u#MhSm+y?Grfe|Kya`^EUL)r(Lc?5Eu0BA;^W{zaE&z!Z#1VE<eA{__1UxUX@LJ+N}IP-c#WLh-6MyQni$OY{wyn2^oQp?Xlhe$T2dY&*7PX4a1?m~^bNS2xkNZZv|ww9?yzK>_{2GIT;rmGInbDi;n<_U3uu<L4rB;wF;iN9i3w(VSD(fL%2JDWKH*#@w@YapA9C12I@MkJU8up-@H45grwzg3-kYSE=g>e=ldugWh+|2dMcvR8_3YYGM*8e@Mv&qn+>3juJFd%b&KOX4~>*K3XmVMPSxKaC>a_p)e6#4Mp4LtJo_c9s~r0WWyV{dFA(3-)P*;Mxz{%b(RtWxnbdD%?L-w{1{5yiZ!bKNQ5QvwPo)i4wb05n=utoNh1tQ6b6HV9?UKm%argic~{@A`p5bYZqj`y6%UoU@lB@`Os17}DgI_gMM6d2`8jqE6qntn)<2p7Bku2G<y;grDRiTt3sD71!LkCTOCe9xpjkxR5XQo+C{W0(%zfJ?$LkGU?^L0@10-o8CaplARFv&8KFSC!jE(EubReUAsbtU24Nry+T&W)8dh+Fik9V~EFhUE{jLix!L1aUWY%iplvZ~yUJ>r;Xa9AAZ^E?Wgrsn5CA|nDqWk^WSDWNk7pm#^40BQ1#{o5uez<?-WKIp9Mtx(1W9wM`h@FnG~!{aYb%@~_q2Zv))oI^u{Lw3>=mJulRJ8bue<VhMN$FHTwh3))B_imqsfF3keA{)!ZjostEbggB($1%432VHYuiJo8`5(odTjPP0ZN4JitV4_X?Fi)Qyw|?a4-K*@{{ZfBw`rUimAi%MGf9w(r&>(3nFd!0v+=jmkCByg{9b<FcXV0I6&-X<dAnrA{{iY82LD6#5_^_#cEjr1><2uvl?|nCD$tR&wN?ufD!0&(gRC4LH!xvRu*!#I&RpsJ)&hLRKW6Q$ANvUt4T>CC;=2Q$`Kb8DSK9%ZGx!=SceDR;T`8h9*&s%%%<!e|+qoJ-*E1;#GbnWr(QK6C_LXirUuXSbm)}1W05*r#6><CcwZlQglC7kR#mXZjJ^y7K?-zPz$`me>WT=!0BHH<Y-gs~#G$%-{=HB)7>Mpxr@nZdoGG(1fT<3Gz*<;&pf$Oiurqswk4;WO0=O6h)I<t6)9Q4z7P=&T}KeY@T;k+S`9b3?y-73#Ir=yF-!5h5p(Rmt+HjLlqb#|Q)Uqn2WtDp7R1q+99QmvUz9Uv5$?RR2mo2$bEeFTM`$%Snum<DA#UMUO1(cH7ET-*v$4VBrFR(so>at1={(G6EqDSxLF*R<xJ{hq3)Vc4rt{8#?aw24xDOXb&g~-RX2X+MKAT#hi$zwVY_D$W0G-7<W2~ms$>EUL1(1)q#ts6+%zS6Wh28nCU=V2f^xIj?-c7IIJ6*4*KHaq9M@kXwT)CgMa~AN)@A6z(f){e_>7NqF~ws1(h*%(^(Rh3q@fSL6Pd{WxvS#K@W^j^MNoU=1xX|5Ru6^%`_gc0M=#$QCKM+TvW7D!8nnc9E=PM)y$J^7u<71ap1OXs&31SF~s(0D9(b|+{_6XHs^x~3o7k`F;(es0@!FnDd;}KnIkrGH9jmnP!4+#Jv2J1qn25lmSI!II#qC(vl0<O(cGMq<w~YdZHBrkLA$X_xzvqgP6Y>xazKDscvv*5(MUrz7N$y7CN)){#Y=Hk4(E9=uKo;XrXbaA^>I*`6Xv4Os77Op9uf>tr=yr=PMEnG?nQte3+GXt+-bnPoH=Kw)6rdEjxI+n%I(83%n6+su@4Kh4Oo`}H!TDxaK8~f0Af)9g>z3tn{v4?qy|lI!N!%@(Vz1@*ch0CgJu9|N`wms2OJ7bhfHRZU`8M`BW)s7VE{3DMTJIF(LhjMrShY5Z`SsQZK1NN+*Q6B&60JGyN)G^ue99Jwu{>zOAXDhpTlT&HY)M5BzNJ1J7I3=SgJE?I6C#*TT8f4Mbz8af?gwYru^Fb@0YRhO6g9s`@PE=lx7M`P}_}FFml^^_iyjGnO8Dp5|nQ@`-|@W9^j}n0{?3ex)v`i9>Ox6W5^D`fP;b5&?_?<dY>6c#yMfmnE$9G_bJNbfF83j03aTe%H+{-FcyjuQQkh(A<0%ukcGogB~3**$VelJ2m#3e5C#YUKmglvq|}?Mr+lEAsHCbTi$}$({qfkEZIOfi!{p20T+;rdCzL-<2mndiURr=8Q|S?_{p!Vie~Mks&7c6}_p1o;HEV-@)f0H=>-<z4)w7!JB3oqpbg>;jCiFarzlMfF=6c|YEp&0y+(9|E5vXbI&`Q|36v|5LuaHlz9#(vFA2K}G*pMBFiUNL^<qn|{tL7MiA_1Ag{XN5<>>wJ2&1tM2uol9YOL7GB)-7Sjs%6fJ5a~CzCml*M!YyF5#c-~d+3Wf<6+?v2c0xL>Q5ced#w4ahFZA9{Q3Y8M%C0BP0iUG6Rf!D@hJ3${r+EVI^&vrhuMef6A#)1oAmwNZ;~P?GDnNp8aw5A)?N8$!1+~q^zEU=9yNm??0c|!Q1Mmd@9`|@iL3Llm`~}@3_3w0cy@OA`mA_xCZ@mb%h8_jo`stwPnX-hmLi?)WA4U-7Q5l?t2I^HtXrVMP7*jPSryp)Dd6V5qD(mLLv&|i_Ftwr6=yVNBGB;k7N*0$rvmf*~@zep%yqu?i;O}G4TmyIb+(jxA%&+pu0IXf7WIAf_!+DgqPDRAuW-^3ItExoivB(_bq7G|y5&V^~jQDtTe0JZwPsJ$)qCE|i1OQVfQpJ8~q|&a4nuKIi^4TDNgo;Z$eH4?Wa|VBWEyA0A19`$W+>QP&K%J*R?N}jy|7gHb5+ZQG#=7~NpqVTG%OqMd{?Gfy0;8y5oC^vliWdnUh7CP~4}1S4eZGqia57a3%@HgCn1--qJ;tKn&w^=%0w)Snx8%!YJ+SMEVOHH}G9}>48pnT2twX`n@I${A)VikIZ*@URl)L|NW6`ll&fU6*Ugbhhw;Wo4!lC8Z)G6PRlw7C?Lq4twK$S4-stbFCh*q`I<jyIfd@uuEQuNC@BBbC~f36}dQ|)PiQgj#5BNkz<(r^&I<eOb-$L08?ZiG|(fNspQ;x>b~y&+JM!G?g)oE<uv*>GhVD2@<!H!7e<EIitlwY&Awmu8Kl#$k0y!qfUe!YvRBXEnptUn&jFe6(~AqDgj^3FsJ4?v03m4kyxhs(J-XEbaCI<qf{_0*HbzGZR&UY^;n`e7*XxPp#gEop$1wKnvU0Qf1($M-$W08H6gK1phx!bXI5qN8s`(bEvYz8`JyRfMC)b&c~1?2{I0}15d!&>!PnJ0`=rl&Gk#W!xOpNU7#^H5@TimXXW7Ucg7$zP|ab{k~C}(+&z6IC)ji{PB>PaOx7f?#To+9W_dZ|1bfd-J<){Ddgx)nkLux`v|J<&fLzl7_YZzTo3bnc`1+5@DCt-gzhXJ>{1`vYi*lL2ym4w&a!IEsb#_uWKGoZ@$ga>J@O)&jFAbQ6{^6qbLtPZ5%S_seS!yBbcba=<U7&+WoH=MiC}}kRfAayVm-wO%&Q+dq<^d}5d_kJpSy({qJ)P|_h6*l6qBDqis2@t@#PSqc8=N1H89a0j0EeS&FMaw2ETn-D3!0VQ^`>rW1+5@`U>}SU8$ljYHsG4*Q}HrAkv;7blw$CbfCG^*se)K;-~`aZMlz)v^)plNy-2U&K3%Hq4raGblX9FyAHlilRPqa1OBG;N8zGGNdX}T^aIo)Qsw4HNe|K)BfeD~j02WWYNndO*>?rx-S+M8~ZVtk+IL7ZsWY$Vi3W{50B;4|VqR%33&LSo>wF-3`Qo{vT^^xOHH?G9wmu1ZT+EU6d*u)qPuR_5xc8@CeWNx{oua*plG>i%}5*;0dl1QaRQ1e`>K>5D89>}tve3QB<HK+%6o_<nuw{!MR9%CXvoJ5QL_b1yduLdH(q8QUwjDunb8uAJ}nK6i@<X5$ijQn6UmR-im?9SDs{UWe>f@qhy+W1Q656HRj&k=?|<=C_+9A1O=?j;*_*v+<G!G{%`%O+cW83|J-EA<%LDh#nkBwxQ6W_!|LqG3wF*z>QwYg-kMr&9=#qt}F@`TT0$34;vX%vf>fQsX!WLS2TuzmRdkgTcn%s`j_5<g*QwfD36o7TF6Q%U$YOsQ~-HGG#d)p_0v9+>I}rN|3;pq>n6|#HL`Vc1<wK_Wt8?9aR$d*uw63;<mGUUNOO^zlt(IIe*M{)pk0lZPc{6mT}8$pGf0C2AAMWw>mqW#YO4rfRlmKx*zs}qyol(aTdJRc^Ev)sjk)|2lvX*dY+++uuo2pp^lr4-;1eF*yfg;MHYgThPJ;K+dC5aH%=aU`x-}SBCy#ij^aAKiOn_fM6T*-W~RyIpih7^6GjwM!TH{GI62hVjS0G4xBp6{RfQ_6Jv$C~`etWLVoJGQq*eXKT_jZvqDzucVk~!}kxhtu0z5YsU%t@e8O#SQk_NZ!4--S9nbsyA?I0GKbMk8<ZhIkvXR3>Bv`)EpLBi_=!KtVy!|&+Kuc3aQ=|GCm;P0@407`Qxz?3fJ);8PXa9WOqPsH}SipTH&mN3;r5jGJH3@{~rp3_Dx0G<d0T^i2x+7sXxHrg|quyBJ@LhJ_y%wOrcFsMg4^U@ud$-o<~V4s=q_RtXM!hlCX5z+WZDH_~O<SRR76rJDb9qKd$1w1&-hYdq+d+tf>y1OyIs>$2!gpQITE*NGw4}(4^-Bw>mfi<q7W*WLq3%MSD%;y}o=#3bkg`PRFF>mHE3AsZSfwWWgHY>3bMdqQK)88MLj#i=vtJS*YGQex<Ezka!W;j03h-(lCbX^S-MPf%~C1R7)p;nMElf#%R-=$hB!f+ho&|$ZZS(d_O1X&&<mEepYYViZ7RsMMI_8ru#QK^jD-b$J1DUTpFkTV;o2{4BR#5>_hrj5-lV{ns~GDu>TwNb6WYhQTWZ;d$l6W2>acK|KYWz|_>u6it}&D>Wxo|tF{C2C8HYgO9Y5pjc00KeiVDR6(DR71N)pL_$oGy~_Fp)c~y_BTTs6Vlen?lVLOgmF*e`HRCdC*&IBXw5v3Q|v<QPSErJ>(0qg1Z2H5tPD3`nFk+kygFWEOqHIe(FOoE&Z${I<fG5(GJBT}3nh_pYE}M&O1IUZou_1+l0GsQHEAa%0nuv2*}r=NWp(zUhr)<x0{w)(K<KwmMhkEQ&!f9g)F%E3i1J}a6G*4OW&z~r#FBxJn(zQn!H3v8gCu6p2YOyWj14MF8(J!%vhj(0^si@_Q!Y#0zA(iridI<mehAxxh>^jj56uRw_VMvufl1lant>V%3cu!fiz`aB!4g2#?gDZojBq`*j2=vEzHmVR6XpQY!RudN**X}DJHiF(OTr*k#oNZ{Yyg5obqt5N$T1uTb(n-+NwN?7+&K7|6QwAtpz(+35cL`(<ypa~3OcxwTq!8ms=pF-ruH5r??gA6gjSXW^Gz#80RY(>g82smV+LjUy=sm49J?#(pRyxmnf9GfU}uJ0f7+79Adj7~FR9hT&E8UAPqB7dcmwv3x^emL)Y3if)=->Rug3c3{l#N3Av??t|MH|r%2{Uk*i<EA?EgSHxl$<qZ8Y+xY-<LwYcki7F96=C@Yv0#IrxZm^H;;<qD8|zHe>%?L51#x*IOD}%L7ZKT@Q|X4d9`K--J5HJ*s{WTj52y1Akjco9l}%7ZJwy(9&=}nIqkm%>>nK2*kyu)AMf_JK{IYqBh(p&R7x9+#-&cfaXB+C8!~oYuM3sgK9M)bVZzz^NpC2zoFPdbh~D4s}QC+099>b#EK+vINTW^b&#yzDa=k5h_67@wj7CrC}W$t%walTvbA1cBi>zmsoc|Qi0>NS-<H2<8T<*fNEfqIJYOc1%+;`HllM6KVVbaGIx}C=j0REXfzk4~Ni~c`=Oom02->{lb2}tsT5CTa%#|A(J{MC$AQYpehqT{c9G8O+BTvp|lAxAGL6_s>>K~&Y6s8Pw^wL68WJz)5Qx|>3uYeOA2w6V9)i#n(xnT);6vUy~WO87ncd-po=+YkrRFC0j*S(U5*PI)^tL&#(3Vr_jpD%lGB*K+WguZm;D{5o0VhN19IS7|$2}}N<+&h}I{uVMW_UPB4qs0p;8Z3?Lvwd%%oY`2oAQ?Obcj^yQF{QS_NoP2A4uPMFMDlYb000+AzpAu+ng62+4)9#9L$0q*b{N|e3kurZG}Y~PmlLC^Gp_>r&p(wR;k_MN^3Q78oOZz#UH;wkHX)i1$xFX}mUNlnU|Qhujt9UsEBSlYM`|X61lzI1NtLocIrUvpC6vUWqvk^La-oFnX*y0{KN#1mrPOB$LRs7V<W}pmk>~aCc3+-g5{mjUS!C?tux5{vZVt^dhN-kKRm=P`31TfpT*3x+U^_RHXt{6(jtx<V1`}*3m$0ptt>2*jKB5~`q9iTu4y0O0rp3`1=(Nkp%~jZ@)=^h9zg5gU<M~&X&Tp7%0F0g<kSy9|EHu_(z#d$WDXPW!#cLCEbb66+Kk-%cAocqv8s|^OMo10do(5FSh|TEycE{=>SXd;ETIoC`Fa?5s9T*NjSU3^1wu+C?TQU~G;c9#QrcRJ2L7{QAkT~@6totDr8)LODug=}aRGkL1YC<k`0@Xr~k@7iRzaNr_3A}u&wMr}WUqz%auJu}`$-hd?vZmf%l!ugF?u{ieWdM%YxZ37S)D#F!iUD`-+4^#c;PLNN#acdw)K43~a1S>B(xn*e(hvv9G(zC!P5Z!`RX_NpD}*pUEP^6}s|!gFpd#lKoxS!xmv@Z6GjF8-IY)Podcp5e$O+VeYqe<hg~t$*n|wJ+x0j$2i%%a{itmT5D@ee$8sMxo#evF6-(s4KvXVaBs!SvDCsqJm2C@ID2f;ZK&7M$~k9w~>4T~Xrz8fa|!}&{z${yRih9*s^9_D04E|b?#dlFP|{W|d|kFHS>N^u~3s`>2qvCDBky$Z>mz0TESuNt(*8C?r7@Jn@qc7d*7`rYK`Z&f+;8OcR<@T|jNdyIC+gG8XsPWzk@P7iuLBiVkmZvF4g=A+YCzbF{0ozkq20+CLzW*F`<2aO*oZz*>`*1EDLDEGKI@V03jRNA>y0v%NsXjcswGFLZgWi>QE4-!6{e;e}U$XZzP<y1)&L(}VSqld?LrxgyO+8rqRx<=J}Sz`H7vrX5^_II5$=Pyd|Bff9h0+yEb&G}Q2J<_fp;iE{VJ0|>b#t(`z!NP-BL5Q-a@lae-qUZ+loG=`)`C`)KCFruqs^TWON6)#_>SLL?{{V-qZ9^>M_y26Gp&15B+MVw^TB#)!C)~xE;AM8O)sNIlN0Zhrdz7IK{b<!h$ybQ{3yHsxo~Ax%^KCo>5Q56^?1>l>*AxwltZ|6U0*w)ihtfrYuFjj+*R>(sT!~v^NQ9yn)|c#MxNyUap-09|RHCLSz{i!X>-0@Ho~(8FjP(!zv#D)9kWx*3unsoP+N%zh<cx_c8!isstoT8oNKA3XX1_;-YE+e92;y}>b0SbYP#l!LQx5-#xq5ix?Mvi@@pLFWM$B*Lq_K!`9!`v7rU0DPNO_x}t-kdZW&%2MQ>>WWFgzL~c@SNDaMTw>Ng&IiYZf1S;$)Hv!+pFkF{w%&R~r5e*vvgI(voRNTQO6BzKhawo#qs5?_+1g4kB~Pr_m270#OqKXb>Fgs=S?2>GGsT3lDtW<J=J<*0!-$pVY-8IsQZjB5*Cy(d;Lug@I*(-i0&n3UnWL3)6Ji1XNY~#i>}BtD0p=IlJ`{IK;2pA%~E95_E{~4Fe4;ndMnnB~&Q_+oXF4w{8O6RzsE|xZCuYY=5&T(b%fMm0(J`Ja92g6EoXJ#1zv4kXIwu5)O{?u-3k0CbP!2SLE&SHuhH)SCMo8ZG5q}FolokI$k9|!xDwXGNu^|*vLTp0-RsoNS-~aPaT7;h!G^nW3EO&3s8HS=9MYlMc3b>o~<hS!3r@&;}?^A4vQ^{#KAs`*{cSgD~G#jg_o28jMR#Cip4MnRPBN=7=waxqevkc76gj`V8-31JrVxS2se|#^+$tbV5F@`;819H{u-Xjj)6Si+5U!P#Mc<^Q*51J<Rgd4N`90n`lBRyY#DNT@IJ{KFxS2bozAkS-c|y1IT&M2FQ`P>{IgQJ%0DGr<n=&|I*=op6{a8Ymf;{^L9l!UKKu)mS#9t>CV^~Qhac!H?j#xLwQ4?*z(LW2=Ikc+IbHVvtF93&ZzDw%xddCG(aI5fQt-B718raa7Z%y^vSM9<L(dH$AV8jE4WBcafHJ2PyERf`VJFN+%S%E|{%jkkUDpIC1tnmBDrc;~GW0@4G(A{BAV@drwHi_ylJtKtoW(|M$%^~YrurEthVyXmnJ3wTUDUe2CxE9q2D{Q9fE5&oN<@;Xb7b=erVJqK68od5^bNVxz|GE0d%sgwxezm<LR&o9trC8k2_;9^2)){iqU9II!4&(qfCCIl3Hf|V_m2X6Ok?<<<z&>KwJGA<4~tv$-hmzbqHn5%P5ij6HY&w6$i%UnmIDs#wB7lzVfLe0S(J-$>CSNHq05WAD$_Ye*@UDdv}z5lXt|pkk|h?LU-&v%*c{JNb8ZL-S3yv4g4C7Q9yqrj6hMu<w28}LXp5&^2BURvSC!GjpC|t(`_J998jUV3hMaDn`{!FDJWB=zx|0K`x!cDbNxNL3W~e3A^XF(v?o$hWuH!cS@I%WYl(_BA1$K)?NujG&%aZD*!QD80ANfFSe|r|}cECLWN>h4!8fb3rxwtXZWXf-k{R{L!rNuK;h3?q2C~A=#wlo2)3*^ZjIimU}Ug@J^*~rGKoUtx(@2s5Px$Nsga7a7|D0?vOU}$q@uuQEC0TYadj0w~(i!yjs=Q>d#7J|rZ^%<VFb~{=;VYChJo|sXpm183##&aZYsvRp)G(eK!pDryKAoR^{*u1IIsX-77Y_7+{a|)fO3iam%>N+0zP$6D~kP1fp_ylsKgT&|yx#EsC&~*l&4>`3m+<{S1BHkI)FdB3h@^PQ~HiGqwe$wCeB0uJW<gpV$_DkttJ9h`gO<Ydo<K!0AQ$KJssuTm`+k=2`S|zGm`Gg2<5vb4ZRnLaah7#;H7-zOcID&}EE6{y|j`!oy*)SALp2&H(h%gT6^4UdaKuI-D+DcGM4)L}W9D4?~7!X#KB#P+*X|nTh9hgh_A4iT#PCS@>rcn(t$7IYa*&@+@9X-qutaL*kSHu~$1IARY=u{~P?(qtW-diY6!~sASGWb%y!;`AlPR#o8z0v;%u5NHgaOoQn{s2nw#-EOPo6+JbFIZD(B*noLFr3UP;%}CftW2PLP{Hkd<+3LHjEc*`tbtjwetuh|jLkZ7osfScw|`Bn#(8&Sl7WJBr_u=Qu;jRs1fFVc_+Pb5Ess(0rYwJcW3#Zr5L&=k2`!kj;lT}2N>kIZu|)We&H66ZG-dr0Z*mN_7&d+g@I_N-YP#Nl7x2_w<V5t$2-T@nda%1F1YH;@u4sRbHI5E*2>-JYIP(g#pvVhXBDb1qovjy&Egy_}XzR|^xY9(tk?`^qwiGF)0){d!_&+0q2|mA)`j0TOh!G9f8>ZTF!;8igi+_n_qkWiLy3jOTcE&0?D9?JyNTcSrAZNlbqW-EH9P}B4HUDC@4Pw3-YyB^OP%~1b(+UWpzaOR6viCu_JeZL9^M&^QnxYcg<;x@D{ue>F)}Cy25CC4$GO~D(6&&vL&aKmyScJRE!molT3@sb1{wSn0>hDQ2KQz!f6ANY|qVNBz0r!vDm+wCtVa_R(jJs0PA$|mY#+5j_NHmq4fSup4=QcV;-nZzhDy2O?iSKA)M4<_pV*hD32=)7Xzg~&EB<!qaOuA9Ta;9JrXm^RLlV|J2e(7{Eh7l<FI3n-N;uvlb7CYX|0@@*SC>?`%f#X#$*bH(B57X5U8>7nwI&jBInFTQJV>c9%bDkom6C7uxl>yN})*56I$^iWtD3oz>$!=^kwGx^3A#j(`(0D;kaSlqsE!pTI)n-q77uY9u9oTE{r{FPtSze`Dk@6a7fYD)D%p7~05lbW0yh49m6<pSwdMRjWANg9j1}&~ix9%g=J{XL(o8m-prY?lDXrmKuoch`5>)O-|>Y%26Vlv3sRks`fexoyS7PNduu{`5CBE3ZNC34%{K11WNI=f=Q58!H2sc2fL1qeD_*)O8L0pXFH>g&HLJ3);r%byVm@9H;QVflV6>g9?8@J~o>`Sk*6?8141l)0cowF*337}?|f{be$6#gLDUhvudbU|EkHICbcmhwy+%WjY(MnG9}ETHzLQj4L(wLvag{{rer^=7TeOH^gx7a6s}a&fDvzNxWN}6W`_R;DNtgnKHnhPy}SeIdX681U<)tqlW)KqrM0ePOr#4dBSK)9rQ^7<1%sHZ9J~R4{snC_xNoEla(HBrRK>^BC&o3<RD`96GGv0X3dTz)wvjPd^J;jU(kB89a*<)8#e#9br-^<6$9~_hg0G13X=k%>??N^VysH3;>9lHr^*X9M2d(0P5gbg5_XY709U_BVrcUY$`Jn3b?JoB$+_n8j}+;dHVmGG&NojbvS1Y>!58#O;r7ES2UKYPV+zvS*8V7(ZyZnz0t$|mV_In+Bdx8->ljf*Q;Co7uK*^ZKC^`$LY7w^zea}Twj<hLRv3$=5B0wC_6fTnLvQ#_7z}-1@LD<ak3Y@}xlm&)8@$fN4W~duL|#7QXDFbww*(!Z0ZSF#-neEt%hDyUcp|^OCxX~!=dRnGO^6CW##9*OWhWL4Y>fapx>Xlhw`S<)ziXyFG=8hO>98aIJGjjDRzXnk;}*O&pc~XQWkl^sLJ(xbL@-PA<z<rQaLYY;KL;P9<4J7IAAixNiohzW>au@T>djngf8WhvDofS(ahBS7`f~<5En=>MS8|SpYw}iN&NtiSzBhlim!8b>!qprAN=kL&DX5c)&2~0b>L<cf81lGYC2tm(1|=4}plBt%60JYxe@4+D7jtosgWef%=&n@`;M(+WxP@X>SsGj(;aDV(CHFW2oiVDhL96pTtG=B<$eyxgQee@zY5!AcINf^%H5KS*Vz<{O(c^AsZL)?la0t}r?Kv_S5k>%N4U|$&@%hoLjswv0w=T_tck|eGE&Z3`x`doni*Qo-QL|`yD{~1R8;0na6Z4Ex;njH2xii<+>>3VQD^n6Il!;N{d0TqzBHzWl={^>*sFM!lq~<%menOC`umSJebMAbeWyFE&1!b0G4*&K`?ulR3VX-zT@3>v!3zCmo=gPcvY>2}NeXGtt+zR$FfSjiv3?FohV>K9eKMS^AozwR|desc=9^i$T)#82_ER5AH>A_GXHOROkG*Oh4%M-%cAl_>DWC`vaj~Ypr0X#51YtbXYzxa{{TtVS@d?N8<Myi>D6%fT&2*p70WhOI{n;H<7`+0Hyx;!`td@?DWV-bj}dgFqR`Jg_8jW_t*0eGa#(6<sGhnlOlEK)MZsC+^AC4e9JY2)>Y(^HQ&J>97Y_^E7<+&~IysbxS%U#H{ah{o>*;mPQIt?9{gR30_zSd@`Bp>IJ;hZ&FYLZO|rQOflK+MnME)kuhmE$dNvm71Cj25aqCaWwBy|E51M*P1S~XC+~6g6@_dY1(EqxnZw@PpL>qC*PQ;y35@y$oD@`BgZ`Inzx<yTL-&{(VBlcG);_0eMJ)Y*R1aLWMmqS?G!Kp%7y}uGO*q->H(3T;~s}l9!c6rmM}S=X3F|VKX$7D1p|LD`m*^b3!)1%ssOGRf(dCJ4N$Kh6yGMt>c6TiRs`Qe<;bqUX|&)Fz0yp=dh6h_Ufac>wl>p-J=9fV;KMAm5F`U7!Odbx3vU4a0}JVAYttt@twn-I_#EZ#K2ev)d7XF9HiysqK?@cH;s!h8mQImax6HcphQJf+z#(2+7VFfXW`$$B6bxlR8L7R5ZM!xpel(?zlg2<=zcNczg~nUDnq$f0tdY>zvtuwV{0&>!Kmbw0xryJ*%u7DqUVS#KK~`dLUVg!gA(}VLgmv>pd|D@8!u3<x!i8VrEumXw0L6^vU0|oMs<%%ta}E*pc+(j^jUy$f4Ca66mD{C!EC4n|4}EvB0db)^N_Atk%?;Ouj(6`Yz4bFX$|9s407ZJ7vP`r;m@zwdr@LqJ(x-}9uI0T2oP~I=yxN7<*vgLPZa_!?%>|sCVKy8aB}c<n@L(Xzk7ox27rcak$p46fLn7`5l}9{Ua$?1ox{PEv%8DkAq-LzZHU^i3NW(+Q_Jtfy@{|2cdajLpz{#56c0DR1dFztj?5(61GC>}V{HW9~z7`YCH{&>L9yr^dlQ`oeFUCKp6K;)I1eih}xDS!vY{=|Xb^px>BmIOqw?MCgvxuTxL2v@byiSeP2^TmA6@VU*+fUhvZdA`9nm~i9Fw=FPDSQT_DbQ5_7tu;nU(c&z=w^t9s03hxhD{uu(6J!p>X|YlFSElC)_B0hDlV(7bYtoMWZ7tt0M8(O^+TWP0RM;F`ZlH~Lm`iEf<HaQlpoYzAG22vmC3(ijjn0C#GI(Fnh7V0OnbzX?WBT8MsnpR5QR*3-U2uhX=;ef1jU#rmF0n67?I~Cil=|nulPq%V=6qNKK+e8T3-*fQW*d@1pCb&kAK554Ba#^^|lO}fUx@yT#=v+N~-|*^Z1$M_ONIFdqpe<evz}#MvVi}2Ow1p)0Ak<KU>@sP921|Q7OxjVq*be<o3J`gq=8{EeKjZ2yNs;{N3NsoTJPRyFWus0UW1QmBOon&hmg>F83T#`hEb(RT~EnqBU{yEHR%ic0(S-Llo-EW{g04K=kd*Sjk(>=q1lOnpk-@fKjEI$h~Qx1BIaCLppLJ$B?U+T!m!4qimaPoej_#SZYdaj%snj{E1xmMl)zI8-bLM%6Y#p)j8-V>O3oxT0}%-@w0xU2<SZaQOIy~Qg@ug+n_+qOA>gA#`|nQY445^Eo@ILFY+S~V!;CIHOHc00j5v^AsQcLvhBC?aF*p(JMb5yHQ&Q$f+<Hijl=s0cZ0h|Pe+xP>bU|W(-_<l3NSk{dz`yltHI`mYELKwAt?Qkr|s-IhHBQlA*Fs!Ih*JPz)6$236W^`Q9Th&Mabu$js*OIpao4VKm{X1cu*<h64PPKt^O~hac9RU7?dSn={s_j9lFETE0OpQd99McT{jFz`cp0q>D_N2ZgoK>Ms-kelTihS$E>pgvI&6Az*aIiRDPvR@c}C4R0p*o<fBe}e$67=<0WnrJ~Nx3ADAiUe5*Ed(`e<>IVin%H%wqo(TJJR#9EWZ?=~amhLtY2KB6^F>@{L26^`Dn?n8%z#Rh2H)Fb1jh8?3%W({eSXJLKIQaw#+Rf{|#WeFq#12-14Yh%P|Oez=&SpnBtbA^V}B}bNhpux3^8}N*L=$Z{z0Ga{tOnRGbmun=*of-U)?Ry~Y&hXBCXhFQMC%DlPHPv~F%HT2&^?1nS^EM%YSy7pCnL6fDN91E1UIE{pu@1#GqX0>&fUmerI9Yb#z6r8hO<B&@V+N{>KQ*#?=3@0$T^A0Bx1;iw{0iJz+=Z=uS`sL%a-!l<!6k#)>!Uq>{5J8o?JwrP9Mkks4{O6ChAt_fnO|x{NF~yn9xDcBUbyh)Uhd&ho=0WstxU~Gdz21R=(89QR}9f@Tw!ROE4`dl*qUmBE8W4^HFDUN3Sqg7h1|W<trsf4uT(xve#elHQobSP$eS{`)qF&|FfvyG0*KNs_}yRSh|pi}F7_677Tv~Xv`@KA2ok7fm%cS5*a(=Gg_<q1L7*J<%2giA{>AWg<b-ARB9?(<V0&Kl?}UP<1*mW4;$Y2XqsS?^w%I6SwKg7d^<lA-Z}1y5Z0lv_0Xs8|h+;hW)#?`pr`~LxhY35SiXbdZv`SVJ%L8yPb(AY>w^0x^3$5wB_{q<gPuw<dg9{IFJbPhC=qjkC0-?gfpFvuisQ-js-fa6<k%;PfTX+~{QWUOolgTHIvUcud4o{?ti5TtZtQCE7dy8A%&}5A|)wsP1Vr|INT&38v2e{yC@D!wXBF*>nCM`AOhB1q9<l;bBtK-eN;)9fCmVX)LUfMg_i3vnvguzE4+?nvRe86OwJLD_t)|W(tX5eWBw+^AW)pU5vDb9I(+vwG?qtLLG1E?RZ-<d6LJzRWWWnSlo&j2RO@pCv>U?YhG&fJ{=ci2J)xYWS#M%0Ad;UkI9_7y*$-P><I+DQ(kuV~;^H|F<Uop(IQ_VqZHq-f$^YH{O3Haoy1sRM~W2%-rI@TvfIFax-Vh>xE08U&1~Z&}-}%-RAg2P^PTzgcSNBf=6#6Opw_u(LK0I9KJUaSQZBEFxbqN3Dn#@jk1<{V)|N1N8}#+#IAi*o-^0=TXu0K4{q_tddRHALLE~6$Q{Yk&wMmK(`+2AOo%@EwCWAC2Ryy0@xn{C&iqW2bdjqgDMPQzF=~>oBLna7ao+YWx*hYkXW@yRx+BPO%hpSsE^J;6T+Lq^FSMAA+>11N0}Fra}J`b7v9+6Vb=?%|3GNbwp_CeMau)Wkh9Q<%8HTG@ij^&IJk-hO~9>mE>~6+u9@ZnY{_#QK1%Z?px4;^`>ve6>i;=T0W?4=*QV!U7C`I@j}E_v3~sh59k!T@&8i+`JqXt4(>^{oB4q)YC?@bbzJXHZxQptS{JN4|DToa{?DF0RY*36~MNh;`W-YPiUbKa>hv@mx7~0<+Oxw!WWZZ5B95}GRimNV2<LDh1>+tmZdMm6QzkX?BfQ!8ZVq1{D)kdb+6MpkHI9FPGu}0r@6lubcCth%_USTZt7{=}i{gPu9*=<C*LAtJt@jZfGo4+H*IOo$Du#rES<}&6lCcW{sjB{s0TUHFDYxs7;O<T97p{k36jQCZP-<TEL0v~=eM3AYuDSHT<r~Af~8C>ZXrmH&>|6xfudYNkm^LP;Qz1qUUVJutUkrPxK!W+=5tBOW%h0yJa3#{p49z~feH#dqWesY01eDEb*LF9boJAv)Iywk3#62?GR(`Ldq9(&mIxcM%I91*x5U?D|Fi?{4NEeFQt57ZH?I<DS8FCgxq$+(v8$o-v?aQ##PZH0v`>|US0DRi+3U1XTq9f<<<BGRI>B1J8lt}T8AIXep<cqUIl%V_nrUd?yXw~c%b!f}kUX{yN`AXcQ7S<LaIcMTQXM$p4rPV9P1{W5jLsWc-wQz_oiGEE2U>Lm$z?#kbf23M3tg2uo+SQ!;J-p3$7Z~}tkcBh@u9H45-8K`3VF^VThj|cx{`G4+p3B~Z0fLpg5st+@K;Qel_TR=gU+7ra4DC~@=)pV6U6rsDogHhI2?sKr=T2yIM<reZU3la4pJss`HABdR}Yp!aFX)$OIW(TVP_B*XaaVNV;YL***p2sv$v;F8!{owM_ph))=rAgsXtlV4*DBr{GT19_II}e~z*I77j=GryBJqaPazZT2VWbZq|CJhXt*X--e3$}h3#4-NLP5RcKPta6FxCO4WseVy)ZVwN2aPX=qN6yZKbPV7pCxpP$E%d=46u=QAwTY3w`xFY-JuF@-2(J4FaWh02sM-#+#Px6%`wy2)UPS#Hffs_QdTq@8j!Ty{>}Sd36bYjpZZh-~x~fO=*~<jZgUdRcyEa&G2T!IZRRbwlk%n6wt*4tj(fO(KnIk{)1(6xFUHU=b^!y0)jVppzV~kcI%rd25-j1jX1&R=K9GyuKZZSM*Dvac?IH;aII(^(JnWy%pu>c0i+}v{g5q|^x1hX|)R};+460stlv)J6;qA;u|w%_Jwt0WK**r^$6_GC=Kuoa_LDi&24C#HEZ$ik}ZYhqM`WV`kd>9*J_x+KsjN4e4vT%)~dbzxX=cd8x6tx^lL#;f0^UL3pOEbUW%7PmF(`slvD(r3L4uYyrWvP9T}`X?~PCp()ki!c=cnKd7#<Xf9gnFiKQ(hDh~*O)mKT@pLTcxB{BQ@->%6=fi;AmfF-fp+NcqFZ=Nv9Rl`oJ4a?K^F5a;0WFzNHkJl{2aAQz!LnoIx+1<vqI)p0CP|13L19_sZpj=8PR26M&Z~w`Swp)plMJQWx5&cI;4ZUqgJ5q&sT9`<f%xAQ|RU+Bv-OVXM55#yipk==-Xa9)XAn`ze3LALBdZl6-WAZ!d`}%IAf?Nr*OcCT316V!6H+smF&K(%cwbj*nI{I1z;3P*h?1D%V(it`^9R~9D_13iIQ<|izoDl2|%F5M1g8X!(gH>D}R+x%Zb>iB3u0jXlsghVqlEqDVAMLG10Qeh8?I&WusWX!d?=lEQJX#(|Sh$fC5DjQf{M~4k8{U(6u|_Pep)^Tfbh8%Zhe&I7Lue!6O&-z#~UmI&nlFI--Z~UaIl;<dwg)jBzI3RR%kG3#*Nh9nMogjggyKkIXM6=3!l4h8J$NQeh~#&DmQt_Pyc-Llo>QrrPRgQj%2k!$AlNWd~-1wJC>5&q{CABF#!qu9(!FcTjJUMK64~^5*{i(~WgfBKZ%SPP!aDAC}gd&wzL%D&U03ERB#V>#)3&Laj;p+xk(>^27B6$)!Fbj7S6}O^4}1O8zrq#W+QL#6j#L&XS!kWOqK>i)g1)KhKe<X;jF*mZ-d0kg_--rzn_u5P}~afr3SWzL{>-qlmB#Yeh|eM@of2g*`x^#m_0L62%b;yQ3r|cxiD*kuROzYmwSvjIP+437mo~KL5V|Z<LQP5f)XxHshov6P2xC$j8;gIHi^z({9sZ2J{Uhh61BuM8;HN5H5y?*qztAKR8DQC@WK1mV(}JbAXMvBg|MQ7&0MKiP{9%v_lU0>B{g$ML9Blu3C-*sDy>kPq86zqj(lu(w;@dzy4%U530g%mW>?gT#GOrZ}<#e5z4m{8m7PSQ2@0slzpO!zQa)GFox=j3{_wmic-1qM+>(hBcT(Ze^^jD$j2Q+RT&s>9P{AN^lY~)g2EQM9BF9%grsgYH}-0;#Hi9edX}lt_P0HEavv-LMJbqld7e_5G3MbJ?mZ#E+w{3&VSJfubQ;sx$=B5-g@A28b6N?WG=}kl5Ur^nD|w8nSPO;`@r=@dJ!iw=fN`*RYpRAq9tf*+WS9$jG`p>YGuc4ov_wr-40lBhza)93U_Y-alG{W@DCSE<a|kTJ4yveV(-3wg9Pcxav7@J;h76jN+=WB)gysq?Tv6;CHR#m-7TuBqIBrN^b_ueunzzbIRRWz9sebv8a00_J1|@T*ofpYxrCDfhoFh_jglWpsYw^ivtcGNINFDF_5kgQyG&rDzG_MNO^s^xhuEJ-iJ^Uhn01uEYdE8xuPy)0~Mb5_Wp(u7sK4@@_oW3#6ZgCpQy6-`h(Xin6*HBM#HpmenFt#=5Lu%&|$sghvIG`ft1++qq2h=$@a>6XVHCI;4-_AwzA(I}Lgjtw&M8?UN=j~eSvN^ymQ%!@bQw4`xFC0!<^ljfbscBk0#WLFA%F=C!SN`Hq(8RU5Y<%4_VMB14^A*C;r$nXW3f`iBW>rPvvt6xG(qK{2o&JLE=3TMw1*4JF8P+YPh-b%sammLulky+B;(zD@uYmo6K1p61shMhHzoveUMxOR{LK<*09Hmt)vBVk4rxLCTFlMXT_$mP}^^uzeAsYbx35H@gpu`vb>;i*iqQ(wwG91`QdMJ4Iaf`Fl3)gD{;M-baqVC-Il!IRgFelcUoSHK~saN7Yxx-OzgwWk53V(&5(7=vqPnGQb_NR}R0c<Nq1I%j6|B43O!m$5e&lIx`aJ$Tha!ANdh2U!E0-J9O7tzkq@!KLKicUqu`Mp_xb3K_;b^mIhkucvIO=$2YB5phxSxR(ps#H_YnRYWJFojes=qz?lPvt;QOzbXYOR4{v28qy7QMd8r;WWift5o@C&_4+mr7iB}SZyvw9p>|~wA_b=ANPeHCY|rky!XZ(BBwq(ebLR{ayek%AwOZZ2GpNMpc($QOelOMUVK=bOe_AgWlFM~;=I3t#1OnvIE4cLJN2P(%A@j({&9N64%4*FCk5aF(wLaw&*!pzu6JcOV_Z{&Np20^>d<U$x$L&6HZ&J{Wu+3(fb+q`R43$Yqa+@#Wlcy2Xl`go{c_+847D`)I@e+2_5+5I+V~D*|A%mT<<A_g=tC>KK#PQx@4Z~czP8ZBH7$oZfWGPzPuF47Z`XL<<l_diKfc)ZM%UBPvGy?t34Rge$d$)1+Ob3i{e~|&ewoN9n~o(~{p5H@CWTX_o|SLwIazpZvze)I_#T5sul2%kGN&DyzC6o|+Z9D<k4PYObP5}1AL1vA%d4z|jkV%1DZ6_ViwH``T82c-wtAlG&aT`cOgnRt+)uR5AwSwAeU3pK!xP!h{Izgg6oXiL|H7hH)a^hP073Kqm!RhQl^ra40W@InqZ1#HMVo<BTICS2XMwD4y$`2J;vl2zKjNW>(WMCxNv*N8RrAczECIemr~zP@{+LXxLJ~aQ3>42)@dp)dQNr_hf;w3b=cRB(Y!jJbqr!1pP;w^1?XSksE}*1%7oyX<TiX_a)t~jPfm!7l6&;q`w)C-cn4`yI!XT~gpghP9t&&C;wFWffv^7w4!_|A2=l6tG*|&>IEQWRdmT$bu)2x18dB?-Exo0lDYu1+P&kTKBhJ3yj@4_RikJSVS5;1kubbq+shIT8aaJ06=G6dTX>L}IIqJ<M?)E7Z1ax6)bXkQ_5=R58cV7ur$B!=UzGt?-VE~5*P6nGuhbE0_;1F}oia(z3xwxar^u(rS+X-X116=&h-=t{x1!m9_yfWl&LpbpXmYp~rk2KNzKk^<#;c<$my1JDZ55DNZ&+CE~wd&y3jo`N3+`vTcwfoz(C6&t+kbW3NJXqkf-2^7%sw`>EvOANnBjTT~9Qnc~9&clG#x`m+gtYH4R0P4Y=#lZG>s^Jhc@I)_UVVdhS*m`wBDmv&MZW)o`jWe+93<dDkxmC{vspu(c3QrAYy@-hBumgoWSb%@!aVzLP<-)?6`9b4=l@t9>qTk@JWh9Yq!pE?L9#BF$C@XU4dBviLTiq2&zzV}c?I4art;ugK0w0qPNrQud{?_%<7ajnOK0mJ@sRm9%!9R3!&FV30tTefXtRGCRYx;m7(o?p;=i+l{v@qT9T+)`E5q~x07mcnO(bCI4M3?8Dg+_yeD}evL9=1;u3^p#r=Cu9|lp7R`*zES8ps8WJX4<>Q-|N)^q5avi78UuvV#Hw(@+ZsdqlLTaT;^~158s{)0YSbMvv<#l4!;pnki`;cTm8m=B97oPnn}imW*Bk}S^^54N)b=VAyx%lj9(gG$qTo!;(juma_{5Ginko+VfNvsgamE&IeIZtY<q#u1!Z>`-w*>12vGBU+3TQV&@XMKSM-Aq0+w0ao@8u8H!{|*en9CF6optDcVgzMTOkxva2FW}*}`#u5TFF`0w1PU;Ei0CWx$z%t9FYq=4#r4%9jd>MKwC5ewZL!dsNMB@p&JcAO2D)&@>+Ol}yiB<vi!1(^iD~95jRxZCaU~;SbMxC>%s;19udPnCr^EaEp$K>4hwz#ufVv`D?S<>{E)R#5Ebclnr6gu-=_G+{steGDn7z2z~FYO}Yl!htc#ZlFur8a1I@(lxm|}$5dy51PtU&q8d#b2qIDA7pPU*=Th$M(Wa~eKoD{dr)uY3Y8W1MRb#~FV7}Mj@PV}2AU-P?-aAU6bsf5e$Pdc=b+|~&c<kRoZxpEmlf+$R6&bYbP`m&*5_k@!qX2TNj)(p@81C=Vgb95O(cLoia>&H}0O<;`V(RO-{Hj94Da$<#yY43#7qXMypfS}^FgS9(L`qFDKY$A3TL32nE<ILye`8wNy8!n^-2|H)6s-pK%No0sZV8jPReGM7cRv+0837GlgAu?*i@<2!>Juwtyy3DWq~-P~IQ05s`>s7gPrO1v#R&Zrf#G6~FoG2(fGl}st<N&viQsFZT*zb%7$v75vUCgP1poe=_j4`<bFwyf^pq=;?#t~tE@y(#lMhV{Qb${mY*<&tuoy8VPQn+ZjeeXz_}@ToaEi??!X8c~6S|V{M4}bg{Bp|3<VHb^QnV#e8piaRVczY1p&ck+#i>aJ8Lq27Ls`V<vH8AgGo2O&)Ker>&?_J{RX5kS;AfGo_;$?btBE9J%E%x62=om;@YDlSpr1qrr2+J55(P;|9J^TK8)h^?OskY(EsDhf;sj|BZYj=P-RHFH`)qb<qEHc+70{&r?9fKB=1XI#M~?*;SlVReoy)#os(xsDW_K&Ki4?YZ=G37jAu+&$M0g)2Imi05N}LKN1wa$d9?2s18<^g5d$JOi%}&9A)uV4=j~8*^@=)OZO+i9dtzAO1oE09A=e5vm1vf4sr+j4RPy!DmE+D;mAkszG<zzIAhhXib-H5!T3H@!f)y)6e&a`iyNfp<ySVijvJfQ2d8+3U%e9%gU!GZeUBJ9F8sfteN7xg2CITk$J10wTGQah5i9&e^Xm}>AcDuBQemJ<@+(VYEeIdVUwtlQrT7d+uqOjs0|c-<i@RHr}+7s_;9uCJHYE)XHDMGE^nk%3T#a_W-4xeQ9*{E$b8VS5W||E=8v;y@pgEHi4*BQb1;b<4xzN6{>j@N+90O8dCX74DFBC31a<DnQ1BOe|Qqez=Ej=svcixO2^={uF4Tq-JsSMgd%i!Vv(iyFv|^m7d^qIPNi7a#%se%uZ|32KuF7f($N(SjFZd#x{H9RT$VuX*!6{j9R-c<3_gYC&;aqtICZ!r#KtXDd#^@NmNfJtw!@L&a({%N%9_(D%&lOgK4${vY#~Gme@eu<f6Zzi{AZKDkd@<!)D~WbtL&if#XJr&vA|BT-!ND#egT05HJ(E1qTaw7wt{|1h3u>-8>>-$3kJ$WMjP4tHnjmKU*>6oJ`?&f;Pc4K>V~4g5W|`Re?JbYRafxXre598N|dXs$yJp0=9gYG<jiyojp%|`NP)gZ9IhqFOp1xpeiS6dW@nwK6T6eTcUZ!((WvFc%reo9e#kUP`S`spUCHXh47#07*L8TfH21>M^YpBWXO|R>NaM8(O7_UKkJ=bFXBQ688Q5xv3ImE$fRDP8Hp$u^7|DLK)!s;rV{Jx*ddo6Fv7)8DO8xY!k%`B*7Xw7p%u%gead-+l6L_fP4hstWv&2gXK!%rd-ruDCoCy*0^S^r@<<cwKf$z5UL~#C%+CQ@FyBW_$j{azFz>$r9)QD`faJ20J)Q~*$U%;dQ35WG;o`PXktag*!OchqvfXO<i{&^p6OUYH)h>d2D8E6+H|^af^1SC~Jtf}iMV4SJ*&L+-EV&UtLF4L>SqmdW5}P<F?UpKNdC#$zKn=YFhbWn6&F#9B7?D+<B4Qg`ZPI$nnIo}>GW~jOvX?7Cn_VU{{2G>9gVbKVKK4@1f<wGF+NZ=aXdF0i>VT@$Xz@AI5GPbMms~Ua;e1y#NGVJ!A9|fSi$fj8BPJ?=J|V{9Es5JQITTl4pNGn?zv}#)HU>F0Ftq(5z}AZ|X@NfcmI=@EmICMuJ-FP6xY(JW+^d+iheB#8bY__SIFu_LKz8Tn$ViZBZCk<tKPj$mjk`cRbJHkyL}hvWD{bPk#;%Am37c}xBwuO$oM+|hJzSLY{Bx1r$JVYxQv0M;M<1fIOO(S~2A-Gmo?Tk;>+cl=Ol=QJe{vvm_@x6sS6|5aiOrx;v%z=*-Hr(~#ekPs>?&=De<rY0;qhvlapr@o#2!x;KyWO*ikD-mB4pDzyId5FkGo;t=Br)F9c5{c=-P<F$oh9fLt~H@Nymi6a7dA&i5MlEkEbGZ)Ncz?wUBx*l-5PD-9Fr+{l^P*ToJYHnBZ}-N0nAZnJZ=OZLxlI@I1!u#)~rloRaF=C42mFt@T$MKanV?Pd{wu&gfr4mxHM&TFT}vN}H%^WM03_0UX79qw2zUg5sAOl^ybKax1V%YVCbN*pk`>bB=fe0#hVDS^%TOiHRU?Ei7fFl!g*8;<y4Wfd?{rsy6tolf=^+0}*ZxUBt~3U}!)~K(F@^3X`?NZ<FH>qrt*u^wm}%M)SuI1B4(xR>L+ZJfSu|UQ6Ja@G`(CM=RMu*EMlYx(x5-7*ql#%012JU@?VeH=A+M4q7vLa#dm)W3f-`Hwm$`zYPbS^-wuE7*=llE&phi8%HN2lXIhD_YqNg*0oMusuGGg#FPa(mR~;Rz7%^Wi2}}|sgdWxWTAFRV%Qe)q8-i%DIW&d*!>uvuC)}P|2L8^fHkRJJ6E<`$>*0Iv?3JAr-t~d48YSE!&J$of*~!CkL&?HJhcPT2z)HBMXg>S?sNk`pIvD;WR=7J!WT2;K|AzdMK~i6H?_qSoB@x(l&aaxmXq0R^^#!hHmCYSq>chF5@XqL+r@l(0Eb**f@#OW5ur`Ydh(2Lymq*jI-;>#Z|Yo*6F!eOaf1W~E~&Hu7dchgJfrdx0;+8z-O;At9V49C<PZH{ptpywFL}{BQmW5`<`*UZ<OX_D;tfgj^<Se6u*K~I|E)w!%f&T8%)wYd96Q)sAbcx7jS8B<<dUOw5NAxWv(-T~i3JHiK-t<ZN84bXkQ!M?xy+Dl&<o8`bF3L|;isUN#hCD=GzO-oBpYJ{#h2u@-2jw8P`7$IFXkghw0~%#3ib{Q0OV#@hJ9A^bU#6WBZU{B1<wpmVVkmf$H|Gjy-6u3_RzXH8~iH*Dx82DG!SWq^8f$<002g4qyLEcF-Gn|wSa$iRZACE!D`<A11^_Z#mf~End}p$?3R(Hs;UD)fw%#s0jvSko0W>Tk^4O}8R$h3Xg%RETiL+anoUza%%F+a64PX)G`h1-Qq?P}lJQ|QGn@^(uaEkM3kV^c_t~eKOe9YOk<#_Y9K~9LUtLp~G(+shl7mQ-<gA-WjW;dk-J#E6w?2s5{a2sL0f_M=28kf~nh6gqhH02!n1zNC%BLCFUt<S)oBr&sjuHTH*JRWEu(g(y^*O9LeRck$Eg2Tp0qd@NJHnl)4#8vrERYMR0>=r!1#sIKphf{4hw<yYU4>rYfkAcH{a~W!%SuI2o?l3Qt27t_oUoV&i35YPn9r?zB*z(L5T)U`h805Rc?L$XaAnT~mz%kvJB)VnG8!Zr?1kK$ZQOjxiUqy_`3fQ`0Q<aQ3B{@|_pyq~UB{v*iDp1G$<#SjJenWv5EWI!_ok{8#CJM{(#-_BNK7IPPPhrImbAomYoL`)GP6MDgz+P^CAX5?S~cZ7xHP(y7NQ^;qG44v6l+u~n3+5gZ-IdE$)pz!_a>MmU_h|o(45!|t-HcnJvx4&&-pY=nT7)`&UTzyAQlMZUk(ow31gTYKIS0w+~T^n=*GfHE;I=@l8)Pl{^fJfayBk0Uw!x~eBNF6zkT1F=Y;5uK!BYUau^s{fqLyx(&z6UW?hE0VHn}luwzYiOP#_vp`X+r^ow3l9$nwDhQ3DaGrc-yo(=tRV@_H{<GNzd227e*iyhXDwEoc*&1nu@@=Ylr=e>15$dYa3i`2^gSRbDDVOOJL?Rg+Mwr@Ig<`}neuy}eWq6yk87I)F->>c9Bu4U|9$#K#ftxt3&V|yUXbT-I!bo_^zig_$%3T6@4Sc_*ePJhw$D;;7QOv44RKpL`pr=&ztdxs(hAq`H@M1!G32vz$7fiZZHo;FBU#0wrY&yG<j&Hc6zLvVWY#ylGc2(3R6EFZ*8A^D`olGIq!D#^NbQnipGB<98%jV+>^#lm&O{n-l$UMO!dMcvbM7i*fP$#un`81yxKk*JFCXb!aNG)caA5iH2}bMn85gB7IsGRKg2Zxv~d%Hn2rI0x3yhK2^-J7LWe=XXuhG_6Ya`@>+sHGn?)qzN&NJMr?7K;M8HM2u)%>}?T^A(6z_Q?m0qf+wvH!?Apdvf<Ztk+={YT?hyr7^AyQq3?mvK@`E-l*MAYB9i`47W;Fq5Yq>-wZ2XVYs_x92ycH8`|BvOF>2|pd@f19R4pA#-3pxJ4#%3%`<t~ex<blVAf4-X2M8Az`3(ezqk=F9Rn^d_ZfGvcC>!{V`7=!s3vOBiQTFj-!1Zzpt`{ftMM2RHqeUaEkj?oTQUHV%uEK@1`-6x*ycN6@N8I=}i?dJ~i9~D@iF}(H2W#WlZQa1pm-`{L^th6xFOQBG_#BjUeDBXC7xD;DL%|Uo8lVUdk93U*;x@eDbxA|XYh97(%R|LUNYZ8D7>J_EHRULi*!^cE`Vc!RAq9#_5fe}Rz#9L<7R$p!;&CS)mk0BBJl3<PA(yF}9ja+!b_yiep*x=3(YrPmw)I5_hNp%LbHKB8bxq;IMYw5t-jRuN8C*?Cyh6bmSsgci6DxFu=X2cZu1eoZFRm&FyA*^0GU@dTI=fhTZ!c%?h<2t!ZwMZj$Aei=CL}a#*!3qmOB~PmT(bhJA@w^oEdFMgqswJoLVq4w(5}i5dVCzp9{2a2vQGIfojUwa`Blz#=YLXZUs?&NTL|mdht;7RB5M72I_H}*Qs~S&sZ$8+d?}@4sibWk>&zIb!zg1%mlW2Q@VnYs<-fGF`a|h>h0e={V`sbLjz1fnXs18=AEC=yt8K3}LW!2M+8U!rI_ukriNt*?Bc&gGdIu5f;rl`z9B}#g)XM1b#p%3#-WMyc<3bn(3!M1#ooMApCpt`}by6AQ!)U!;$|1V9ud}dL+)6cJoxq*Io$w@FVGM^Qa;HgjsbDZsLD{n)G+{}zg&Xfg^B!MFg;H4-Agz#n&TyDC>`KAHKm+ge=164X$l|at3>@9PDiw>Rsv0{g!PIVLvT(b!PAj1^W}AM)zIWo;g{;Voc|Opy)<<Zu_iAcYRZWelx6Vsvm$C6S?%ef?s<%to*UaaQe9!;(8|MwIj(J}AG>&WT>hw(pInoi=Ovm?rcDZ?KEv2p-H*hhep|1XgKn|)PILboD`37T9QirCV=(M;C-U=STuyEVq@rmYRYjNcQ!MY4=(9wg-dI|vn5mER9nE<F{c-gU%0D^!3qc8v<AdraU@qj!ckpv|#KXjqT(#g-n2n5D}T#6_Wn9&R}3KSR^ff4``1ORL>dmyc<DML8cU}!#!rVd=Z;a}(^1%~xj{M#qwHJ-*3y4DOpi9EwXL+v5?7mzh!SMUnyrx|>WS8Sq<yrEE%{iuA4?5-7vn8GVHk_iwN$w+4uED0p#QZCr1a|(Kh3b&&cSMA~Y7kvsZ$iJ}?zj|T#;6;yD-SGeK@{#2r$U_z>fEmZ@FG0}~W*S>>Ms%w15slC99<l-gj)EeeTU$lgt^7w7`&+EFdGs98_Hr#(%Krx%lv-7ks2SwKhH3hG(BVW1N5pLw+pbq4skGkIzPW@1tVzv5KwR1VY_^LPZ`*s;lDuGZKMc&{jbK0b?HYLIZ$<B+Yqufc9l+Z{yjeKqtFA`n&+gF%Yd}dhpK~Y_uYDwGKf8xob2pn>`fwbu5HYg&RTjs(-k2#u>N(@UjYSS!>Dn!)1TFb@YDsKe)UO-!cqL}_YYgjLPyW-1E(11HAf)&dzdqK1gK=BvWB|Xc2YU24ideVuTq4_9olH<9Uuo(1kYBGdL#uC!N?vN-yB<-)JYZUMRRtPNU+Fy;JW7G*y;FLjBe!~m9P^xr{LIw~h9ae~w3LR>U}%bV<1qmH`<JTmASLj03g#a9v_X(ZFg5eipi68%5^l{f^r2_1P6#%#;vAJhs~dprP^JXZ5xc~dgavGxSarkHAp#cF-vUq|<Oq*#`q-J-q$Vl@oADtj=XMTKKJegG0;Uh>#-eSBOB0D#EmY35*Z?54Dg@s{4{WdbdAL*C*Uaa-F*y4M3Dg3m+Psd3z2VVWF!n-$1uDUX=IN9=gT!Q#rKhQNs9545qPmsio}iW4vFGmhOeI$H0y>S9jGzjt4ABV9|Co<hLQOA(%|W?Y0{Bg*SH83;VC*FDmrd`GF**AP<?~B922~sW+7-5hK~sa`ML~Hg78jd&euzAOt^{Nlckgdr`7Nl9B$=%fZzb;$N?!7<oU~!<Js|+GAXer5o-x7UGSh-{bQ+i_x>z<AuGfkMT+N0Rm6a)dcjE%}KRhnzBC&$XXB~#kT8;rw+$wP-X*z0h6}RaEWY3w{;~%kBa@WEL=dPp~rYH4Vq!1LZ!Q`9t_P#nG<TL2r?5d)lgR-0lRxJN__Ay^iD7)*BG+XEvd30?WvGW5E)$t1S;~2EV@tpp97o41gfZD5Zohzgj@wp`|6m>)(ZhER9(d4yoD>LO3O|lEIsCjc$Bz%Oj;3yZMJd--+XlvM-IHPnDR&l2dy8y$`sR-X>o-s|topG<!R0NTtJbmdPN@`*l3s|Mx8qdOg@9+G(UX-b5RNLF~Kp{E3wd;7Nb`pE?2uP@>!4c6XYe6#)9ZAv`{mE2rtyzc>T&|CbfI5l1`?M|fl?0VE8y5h@G7v&CP4ED)y|NBwxNJahoIVTW!I#JFIU2oX7p(<Yr;y#SCs)J>faBB1*OY^Yb>V09g;k+R30haO@QQXP0o*56O6L#*dj-Fe9_`OtpP9jW<AsY_1)=0rL<>G5rjI;cuaiO&kj5pw3WFKTSYnYx%#z&fjA1>W2!b|B`YqNC`M^L?fF;y!C5#m$=H+!9A6nA0^FzH<Iw1MRb0-C>qabut3Q&fwtG~#bBsZUqYrq5NoPrfkTFC;tPzQ3~d2t4Y7G7`!L$f^ej%<qK-#!2yuHNrrI%rOHJBLkNXNYiG4ea@)u6LWkP!VeXCkkhFuzsXcAG2>#t946=Nwoqy9a+|<0<8$nM)CEzBx1}&ZpX8M<=*=m-;COW8V?p_7wa%&C8&H3BvoRwF}k>seCHvT609@U^(nkjcV2zDk&g?ME0&N6a&lP^3GHJVrT8Eibyu1VD|&bx@BtE!SXHW8k@+e?+DhXV6A2ARLvrnjFvgU+<`ohhw3coijz1$lUE$h6t91$#6D(YZ=<iinG1FV`$2NsKWzOiyt!_tuD@MKM9Muu9ZL!~XFZHbbPLwpSb5B+}a*crnb-oj+m_0!qgd@t1f&4RkbgAu7n~v1I&c;p6?io9W+MOzuG>t3eeSfUdKZkQSCl6ev@b+N31V#7gXmRenT3lE}i71nj`7ZMDM0GlArR}z`C)h*(Ow(IYzSUj4E$u{DsX((pFg@mz5=hG3SvuoBVB<GZ^;9?qrGB<8HS5Xwx&Qcf9u@3C)G{7y{7_vUfv;WSE>M;rd1+2uN?E_mPMySOnQzge|M-5WFXkZw3Tn6;0E2!V5kzV0;{nB@UvAgGo(`iv92km(nxHysQryz}`(rRs3hymYVVEzT7p^B8FS43^_~W%vY+5YbkT3Eg7wMM6#HrI>e0YP#>_Z96G)NGw?EZ8a0Xa)zCR<W*)H3xEs{089mOgolV^TC`fP-#VKyNo~I5ZEiIAFH{oa*fExJxRZ7@@`mHd3(XwarDH^TzW;zi`>xS7EM2`D~x-rO%;(LZvLZGBAzAue2wPG#Io;V)?$_UM+rvC81KIUhfh?Pza{|OjLjedouj(j@no@hW(bY+3w5_c9nY6S44PsW8YHl5P#iNPncpV&v|ihnw|go{ivJ>d^Gcbxnz{(Je?Qzd$6FL%`kHB;rxk`WrVM<_$T)pS&;R?#Ul$C7O`!dS;W#42!VGHVGewv3P?LRizY7<<jE&^4b^s%HmDzKa=&`V7IUNh#uu)kl0(EoYhTSHj)t)D5OGuJ1K)T#ujyyxdkz|ytq`1eW7ijCAtrG;j}WkxQVp{^svV@EAWV+UIxv9H%OE-ewnk%(pH$DC0r0Oorsvc^0cRlG72oGR*!z5@1x)_46uGrf)WobiMK((jq4cHT%(_vt{f^K<U8zm7XcGT1Aw)(i9=Vp0>k2vb?QOwIQFX?zi{S5eU}bwButf=4ZtPCoF5skH%3oL|g#}-p29Jci2E`Fpw1W&?R2q|x{`(3JrRXsnd12v<ELUgY#$YtGUy}v`cywffo}s|(Cyp8dpMh}EGY|??KWeySpz2heF{2m?kXscc_@$e*m`pxFS@0A0x{p_b&UA%g!(wHv8SmJ#Iv0yuXOlw$L*X)I>}|$Jh$M!!Ilfe~g6Jy9a3`)NGlT(19nY<DveX;y&XiRqjav}#g1__-5lRF3vk54PT>A-m%}9}M=aSMmieS}lYkF!=orXsYXX;77O)ir~Rqmq2IL5-bD2H_i;|+v>2}e1saM7>TF&s0tTrKY&6CiH}=QSHI2*G@-D4tDd(B(fZw~{cab(I%&{n#F+ZUREA+12bN4g)dvuJkR(KPF74asS^G)bx-7Sf{fe0xe96D35U8l$k>k&gvJ!m8iUEnls%cAp|<~!WHZq2;?T?E9guRW(GE2KGaP!p*!%chkLn-60-mhG#S!F2~R!@X?K<GwKV2@7DtT*?%B8z2OEbTFvm>`!2O!8y(_9E1zI%%al16tt7s-iQNTS)TBT{`au-Uy*DE)M<!D$NWugirt@`3X@gq<H3KiOy9I4EPKn^Dn$0ewf69>H)Z%tCu1Bqu1c<soq^K$fY^DiK3#WpG8enPLmzTl>FukI)8hSx(q-4EvAhm4C%vDK5a+X^2jekm|-rNbC<i0YMhXIZw<@&>ZmU)q*P>WUU7tfrjOILPHmFDZ)N6Mz+2QON;$3_$2~L%TzHi1^0bzUNmYWmliG`Pc;EmVL!5VDiLhW59#<Zp#G!v{eXB-A7<D3p-0L`UJb}9vl-vdnTX=@0Nac@ru3kCJPn0mxJh?`!;ZLEp^G{Cs43i)u{4m^i3CCd<@A*8W1|c2?+H?y*CPC>p=xv#-A<4+SGz|2WmY>T@n-mlETu27hjQl2Rqd9Zu3EPNSYmB3oe{ka>8&r8gM#PXqwLHFNx9u{#y-_OmARJKf^5^bqPKz<S}EAZPgx*Lr)gWAmi}>t*)DucPxd4^a8J!v;NqGs%MyurR;#!Sd3QRQoK$o4=BODpLaiEq{j$etg3T%3T?zhWlrp-6XQrDkXY{nZIV&z{8-e`M(EHq*#$+V%IXOE`r#{JAmhc#OV^MnR%aiTMDx`;BiS{u`0|6~EQi(xFj|q(7(UKtQI3Jp7>P>3m2Oy)j>43uDXihz-cb6YQ>EvayCfQ~9Ktbmj;ml&gEdx#q;H%v3R1B!gr|g5)zX0$U(FeDU<h)#hCgUAmd**K3>c(^+M_rI)}QUtIbD(##prs(pfswIWA6;*-_trTTt4>}^LsX!QGHT25qkv@<RDZ9{rY#w5cNl9V`JbPXgC8<23$@IUv$teKM?4nO&~=^B!bDG-pi`<ukQzJq8r&ua|nLZUt<anTe$b726*PNMXh`<m*;h@sN0O3co}$K02$I}N7jWxLx)Zm)OGJc_ZvT*!|kW$lXlVx5EJL3X2=p&VGoiS%UVx1nU!_%WWz&kJ&j#hYXwJBg*^WM?qXOH^{IIOXPVTpYu2S-S<60ebyP5Kb~Y^}VPM-AvAt(7I(f=PPCAwKBapEQwes|O{nTK+Chl0@v2(B)dDS({?%G_@!kv?<)CXoS%}2!9^U!z<bgkX7^o)%V$FNm?D(etMS>(luGNmMFWF1UT^_13shQ?Xbi%|i!v@p?lm~-K~v|(%0Ay|=?h=FW051I6h1o}ua=@9~ippln?(~D5*;Dks=Y1(m|eWJNt*vUStNiLSC353DI9~A*#a2|=UB9HP~`kN_l-<&MoW#cRcgOw1Ch;mI8dTpoL^CKYdqFb=}rA=r4{AHP6bQr#g7b0>cX4@xu85a^WN|o1)n9iv3zv(_T0su}<mMM^~M!+ZfB&yV$6Bac-5febk)V+J+<xg6Hkv+(1Xpc=2()BsQ7CRC?rRAdRgPPUHs?t8BM|xG;^^2Ud_gMkWj0L3<F#h|BY;n!Fs2gthM(~WH5@!X@RGYi|ziD|3o|QyKa2mXG0x!g#SqU0l`^R)3`>9X|Z368Xrut4=t*Q>F+wk2yHT9emQ}qHb;AlhKl?I*(Yh;GwrRY~xQKPqIGwADax&2p9rY=U{|A|fgdNp8hJI3f|EC(k0+iUqLs0xz@zj^%`d9)&5VEkUEU<3h%2pm67aA$bg9d@f*fR3)(b1TUpC*Ek5C#5sL+;D-|pKtmj?ebi~OvLpR--2S+L?LueG;H|)DAhx+-w{!f^#%%7SpsNjDi0~jVVR2a={_oQobGbZu@ACjrzmS6qLYw@+IS#7y)<AML4Q-rNM@#bVTB*Ysp}B_#i~2JN+E~MfIQ;YC7<xwcCxu#2O(1hkxpW)p^7Lbu2BWLfhGu&B_pyJoKXIs)k9MhJ~dHbt{drz8G@l_1VXzgNw{34Hb6mY>Wt=We8VYSmT;Rw8~}3Yz}KL0Lewk!p9k6VgtvfcxUxd9P!!^VC&jv>&NA^mPyy1=nv4%jSt$qge{M99P}4$lR+D0=H>Cuf&GjnxIZH&X5qDlWypnIwTaiL9j>=<QqRwQXf8%+f&Esh@(j4!hWeE6%ie&Gofz_lB1rv)vULI{_*A3XUpFcvaE*1;A7LHgNKSNK3`nSYlp3aY68f%Kp30$>vlZ%A`5*n6_cW3CH?B?J`-!3)K7Oa9Y+snXATG!SwiGh&s7G(m1-UXiOk9a@S(AKg?CLb9`o7G#;>bO}@h8L;7X$nMV1PG&&y;<&1Nof_!LNqBskUrZ5mhFtjJxvb~F&YJNr9X?55h%{`0)Q66z$45!PVhYrs=VVbPy8x(ivV-T5ikFdX>7l6PD76sNSw5&CevhUG?1`HI50%QzE2+_P9x=}01vR{W!O39%GddqQ^zIz3xr1_P?F*Z$|oBM8O8Ab_{?59{N~`1OHWNOAoxO=R6x55pC-K9uJx`9m@IP#oP--i3a1#n@wW8}CpMs5UUfS925Y3DUCsIo@}WC!ExbPrH9<uRDX`O<{0vQGR>2{=o{(O9R;o|bv^zcT>Fp>=uzlXl=0Lu8vYx&cHH`Wlxl}2wM$A?2Wi9yR-pF7W$-O0BByel2d?CvYXU0=9xPfyb9g%yDjqa4JTjv!kEqCA(KX-Ylmp{7&vA!yc_`O?e6&1A4d^s(g2%|dq$ExI1yOS9(c$UrFmPdgWM0KE8`=#mbPIo&hR;=EM%R2AZZX+wOoXL_1xudi!lbiw-wHKotkDwXQ6^yG!tQkkxWG^fl^Q66QY<uU=Q$Xn-=MjlADlOiGB{emrG<W91>;qo-`Z!RfhA)YYZ2_KO7?jyJCbB^)eBF}g_SLp~V;OHe0Ez@(^09+*sYs8@NtMRS2St2zoz|_f9N(C*)e0JZ<4b%<Z)|U8itZ&;kBUgW(p71VzEod&O|4K=-*EfeD*iEgfbq+v)c<CWt3>~Gkqp3{^>LTd5Tz(IvH!y)fN&4_5TGCThx9^b@|7q-DEQZpI#V)K4L$~H89&R(pvdGI0@j>mTZn;%5}G06tQ1}}X{ge{4diD>1P%GD%RaP31)%i391$=D*wy_jWpxW0ov}^0EETG$=hwMlMnc9?Vb26SX~9}w;w^qOVb1EXz<-cb9Eh5vofm+&H4*dJRC;&{ok$T0HJN81YZlYe27zeyX%s^Wi4F^q0+j#{_9aZ*Hkh=A@jpR)8#TlAAT!l?8gNFeEHmXWM&lPeGVXx=Q{(qy`F%|!Z-_d|_Yq&LOgBO10_KCe618+dfy9JNwCZx?l9nfbxCV5;{I7$J2=p#3$Ez;;ma&?rRQqBF<Y-DgDkg{&nXS2FtjNOu*Cp(@SlYaZ2A`U=3b9Ov2vRYvh;MdqIdQlDcmUZ*CwPW^QriE&Fxr9A9`aQy-Vb@PlZ)1j>O0Lr_{0OiaS4-e0s<9{D!yhy$jv@8LTnDm>GdLBaHBV5$HcyLpkmX{I+`%aHv(jfyH4h4TT&veUMzH<m~an{Z>l8cpmJ{{CT7o5C_@T(IvLnm5rOS*wxd=oJsdkKz`TwKbT}`yIaGtPF9HA|Rv>OD_EX1LT6Y6~B|`WXlF{I#sMHf<5=>|8{Vd)zetJ|?1!z*_P2#G-+eE*+Pwk1Q31g`_CC0eCFze-m<*%w}`ncn|DK7|em`I}{QGJWb(2(S+Lj+d$4nVe|WI^#EIAw}s6*L~_GIraLg$kjq5N_N?w&iO|G4#MC!n$q(gN7~9$dd-Uh~P#Srqfdz^zmt+T+>&>Zo*V|7S|P7k}0<B$E5_Y2q_rAx<&v~YjF>Ekc(#j&sI9fDx-HdvXIdj$T~RtSp^baT7ld*(k75n1rp+Nt1A}?1+veUQ(8nd0K!jI&H+VD`*fNl(mUq4CMYtWZg)efi3QZL9^7^Rd2cbpz0yQ8Fdb=SVvclk!1~`F<K}{DBSCo*rt8U9vifPB-k#8vdkYes=&P;K#dWCLbHn)5E;TMug%Y_+ZU_#=*olk)hQwK#=2@0npI~Lg+y_C{tUP^QIFRHTyxpmF#lTi;o4pidFD?zJs(?=K%?vrMj@Ww8;fPJI%U50qcqm^B3o@FqN%KfE)Cd`r*n!W(QD69&II~fXdVo}!yy3%4r7|=Fs(Cmf(RjVlveGte8!{H<+ram(1t0)I+DJ5OC4xO|L%7j0d&!*u2Z!P-C8Gl1;3pFWKU~i6;io3R!R?ive3yq};l5O2Ahz=Y$V-?oM28u%HPF3SevnWH8p72OT^7`Sm_k|oRQ+c#lMd?ttz<>fFQF!L6X!dV!CT3H`-)J07Y2vp2X)GuB==~(Xk(8wXxN|Y9K^DFT?=F3eUpO<l3OqB7z4;KWJgkmrN69kZa}1USbP_5<@81%r817JdY?EQGY<hcoqYK*DDKFI1YUI6vK=k8bFqnEimtX3Gdg3Df+Er-Sr$ZbfDx}HI({LS#>S7=`l%xH;4`%8-0X~etc(&88ljk*sz4ZP2Zn(vNHdm18lIp$9)_#>z*Tvf8dB3{;edXJ3*Dmy#ypYMHS`6v^9JA(7|+y>Ofq%a$y~bvaZGE#Q-)T{*+eGpvyp~w;BKi(#W@NW-{{hbI?jk&CIzAtZleF1Y;<;D1b~;)J$(5P6+lPjTyMB=75T1LwJef5wa2L{+^dWE0Y+&KINp{nIzln31uN5t%NXrg0~?uOUp+V2vZ7+s?__f~*5M9LFJnX+77>ZrqDf3zDiDJE`XMR1#*9|n_ndG5@(Fc0CA3g^noS-rH{~qwAai*DvP@Cp&Dm5!mruf1gszP_SOk;SvPN=2mmT*HEd2ewUFXuWw~&K`<z>ylHR>8G?K_Iaht#&YBSf@0S?nhY;L;0{|2H|HM?3;q)ka1HjcJ<)N7ASJnX4Nmj!#9n5+-Z%j08IvV4Y?Sfe46#%nKa(Z>3-#97{lQb98gIrm*x?dvC05+*vOlN$Ce*H<BFgOL{B6Si>o}UX*($+qP@)>lRrMUp0Gr;5CkPrmqAiYJ0WYz-138)xgcat8>Se-5!+hVo|idB-*lo{>sfHWj<l_5$y$5BOG#+SWN++&Tf#ZC-g0>F_IJA+Xuf<6h;v|X$_iKG1)qV5Q&qkL1{_fUZuyGM&yDP3R3bpPLmCU->;UH8PyV0jR_m7qG9lngP9%K;xM<gn<|FBy8jto6r>UFnycmgqk@zwXGRZ0uMZlGDXqkD{4>^4U6}J92%+Z+##;)yH)A;&_%D$Z#4%VHTNVd$PsFtc^3U@bo*>f>9zeVyI?d5iTPR1UKsC6kK3<j7-G+O9wBmHb!A}O)+%hmB-f#>nCe00{bY)<la<B|WKVBd9V@=n3bA{jUQ&cN`^lH?8#WKKUR&I<n!X?l`e%HBS@I*2K|8IdwVTV>u==|i<yf8SNfm7q}Ai(&yWW3UHUQ}6p4c2gqm`rk}2nTas&ADwrFYDCqO2U(<bKE!O-ZP3x+XV6E1_E&C!<zkF&rZy5>?Pv3OqkQl)*xr(807{Nc*KcYFm9xGJ=Fj{yq+O8J!I;vYb#SxxlH?aqvKh`mi}jhqR8<Ki!uU8wJkZRa1GByJ$U{2?g4VY7QgG%>i1)XkZ6ODKt6dQXM-@05O{-I6%{sFZ`cQ$GXC`+>h?o|QHo(|F-fXUmoy5<<@B)pi%B`3Pf_r@1hvtwfGMjDY^*RjYf9k?@PvUp=Ol>asO1B(yo~bxGE#~c#lp)OFqixnIr%wE?4+xC(a2O5Ue2MR7o2}t5#iweGV&f#SJioT6($BW*&U^RC8a^T{(A3z16)DYbNwY&hgQgM=t<xCQxw%@i$?L@^@Pr-VpBw?isq*CDr!5l2#z{2(awlR*>*Au?9u0>Qq(jeCnVn32U3&c?>IDnwIVi%wDLEsq<Z)HC-&*x{E2hG-CsFf!Cabj$uB8pZqiSY<uQ}10EumBtn!8aedVipo)hC@NoC4R;#OxDsW8U9mPY~iA~W9Gf1Dz8-7fBzZ<jPYVVWBlF1}F71r<{hbK~tom2Yz~6&a26cSt1OqOV%rQjf*j&Y3hCZb`-N6c;ot7tIjGP<<cr?Sq@-Y|<HseJIS4+ObZ3G7w8fb63<E@(R^(e}tmSd}v(67W)s}NjLqpvwLXj&`pfk(LOX~R$z=V<d;iJ!?J03yMejSO3+6Ia0Jfr>-;{IpK!94l#~Bo$iAc*Z%DSnBcSm*jQm|EP+oC?-U(Z4d{lc1zQ}+JQ>g&Ws6#se`zXD}e_ueug5|;GI^qY*2Qj{iJHuO6rdASmCNtBq!DR%aD+ZeJ{BDV6{uWXR-JYvWWbfcO7ju4`wGfl@3NSNl>P2prqf@#rc5Gj4ZV=`vX@`k|sOAAD<>E*ki*eM3Bt+9G4R=ZMy6(zi=1&hcZ=b;6+@vBRLAb7nx!^@heSW|kA5GyBu=1QRjJCy^NzU%@#DW;N3flCpUKIJ3h7t}ljZJBHQ2kzMBc&46A;y`oh$J_032y>x9t--_xJ4^qO$8Io%~biqR4YTtk;7s*en{TV3rw^r7Y?c!*(y~T8uSsdzf^-Tu8%uNmK%^2^u`e@u=NHdPrjT$yI>tA64k+SP{`D!!77~QF+Wwk7WTM7)MEXm6zBoT3;yN+TEgKmH3vYr&e=Gz(l*;h>KK19PsG71)D<c+sTY-D_O0t^E|FW<nK&Zlo}Gbg`1I$WWZAr%6c^6*z?1Y9ApEKcxQK7Wm{b9kvoKt;zv%Q2z>jSf)q&y47-&%vM;IB^(er8_Tj#|J;lu!mlMn7LSTQ$e_ph|AOtbE9v0b1D8zK$5s^mOgTu43y3P)J18zOQtS%X++u;nn(UYMB;Wi3?WW~??8?lNQ`Npk0NnLYtV1nCvRh59ldTkHkgQ3jKfuVxF5kkQb(RBHi`Z*~=V`b=<M>(cu^-^=D>yVS^!lISVZkE-!4tOAT}Yt^MgW7~d9l}Mt2)*7y<`JUl&0rla9g~@mk$#>ihTXIVlq!BaJ?d>}H-1_yRO&h0_yD}V3=n%dgla)CUR^88XL>21kPhhgnuC{c?>VrY3j^W=R^YNs~d;rOn?C6+8y`AC9>r;SMW0g*XF%nl074#?QsFQv^BfZ42|AF87gA{>Oe<A?-u(8eTq|gr2(Hn0fR~m3uE7Pe3Dx((V5hgn%hM`TgU&XHw)IX9~uUKh6cSYP)pPC<F(jnUm25N4f$iR4{1H#aoWJ>_y5FjD9NOlCSO8Tcj<_z5I06asayv+#bBsY2Uj@yigAnpTHe=EgbTWdu&tfKDF6{mpXuu4LZeE??A&ZU5~98hfC9sZ6qQ{we+0^{LrRbk?fYV^h4Dh&_t+(b%Qjide3H;PKyd_53E${|R<Z2Iz*UjOHm1RUjelhAy6Uc}#PnPQnSCy}23_<a=DXx4+@3PdN@N?=S^c4|%qGKR7|eJQ=?tl&C<5TQyOXkWZILRnPUX}{bn=Nq$cfn<9QBQkN`t)EMaFR{`Xem~zWlR9FwETBtPHFB_04!)YF*rDtWyqN@GYvHTsnDc{QNUH_;f0x!NvBe1rLA2DGH;d(U<<7H?HFf&IAul)81_$PFWEq@uYm^9=%!lHJs&e`?hI<#ug$?m<;o<eb_XsBCsBS0NbVjjo2MtRG=x6kzi92p#VlJNT1^JVUn@C{_6F!9edUMeM+^}4=og4c?GO4pxa&wbN`uGi|f(lvhsNmdCl4$9;7O|-c6;zO^X7Y)^TogF@dfoad26VqP0%bbid>uUohvsA!Yf{GDMSU@w96k(}iflCrN~HKA1jA%u*y~;;nb8AEn{ISLixo~shm?4}DfO+$iX8@`q~O^B?)8!z{#IFgWeta;)lMD0Kt<UA@NRvO^%$&Yg;$DgY*<jnK~-gIZKbI@R#?YHS8)rId@~{odH-VFDg^cpV$HCEO!IZ%11vvb5iB=%7t#>|T;k>$CR;hZXssjr=2_nrK~Vr>!9nDvinoi%1pjH7Re@fmtu9=p?oX<*3}rEwnRywRy!CS!#1Y7`D-tU4*P}+?W~B)>dE?q_%>y&9*9k&3WsShtV%ImwPbPBbfKLt53=?)<K}~}=lU};c%)AuurpcRD&|nR_l#-HB%d^7BGWWna&~<-LpZDFn3Sd>sZEsk-Zl9g0K}36U&C9gE9=ePfH#;2mXSM<#v#+p!!|NYozwU7vSGt<%<}y0gbj1?K#b2UH<D4sS4@mzdb#-fikf2)Q`a`0!PV14^i9EIi7fVA#CQmlD<HRM7tL!EYQHq5yA~89rOwU5|tQ@^`(p*co6YOnos$hJ%GBGe9I$`^L_f#pA*B%D!8hjd3O!h%v@F9`Gd#YX{B7>`RX>0jc=@B(-Y;+EQloMvTbN#jt3u3x$d!?n8#eAQ5{@xjRD--TJG>R4t=8>!RXm=QFJf}4%KP!V!x|2t2PQY<X1-X3)rv3<bk>;hC5|s=o5CIpI|MT<59yyd7O<s1tIvPd5mEJ&j4RLfS>w!i(^kVu#Pvo)G&?R7ob)SrcyWqVOx?E2LDh9hjr~}EVeP$c<X9c$4{zK^A6A!XtDw8O7n&|3|ilYr@AN;5v#Swm^FYcA_`>Z0N)~wr~h<X1it&f#^fDVog4{%*Nv5$+@e_|bD_|>v{;>i5%ig^*%_>^q2%aF!&x~n5DN(7-$$CJ>B4NO$58XO?kk{&Ns?{8mvIKoU0sR_leLJR)_fk-RMH}ZtBbdi(o%*3H5dK0-!P{PSpwk@WMdsPcr88nmVI%F)IstS4sy~IOoV7lS%w1aNaGrcVDsV80W8c4&F7-WI98vu8-IB|x3Ezk8_wEt{g5+Yw3+??CnSt+j)!*8nIu4rM1mbSIxv;TXY_+RUHv|l>eMcvr%q;R&oAy5|t-8&%8PnOI?<_<Bm9oDQ$fy4yzhs2Xgc)05e`F9z}^$;*_<2lx8TcUKYA7xN}#9|;gdY&X*u@ulYDo~G$e?+g=)TL$p;M`O87ZvD~v<Qkb&@^HWSRC{Th0*Ny`_=ArB)~LYOZ2%I;6YKnu6K#<|1+Qbgc_57W_Xp6$XP(`4QNsL=wVM_o2Y6W;dV7V)H6x9o@d95;;K<WbBb*buIHal_g330W4w1ljjChJaXP||<N`0p$;q{)_x{yFxskp<bTn<C<#(`ho>{Qfi}E`6gNT6}{j5fmQHhN?h15CZsve3AqmUv&b5Y}sWXK2;A|aLweI7gwECZ@>jYcT~l}_cedxC=N>Fvux64VCe_@Nea0pusPnlxBtlJiEWrP7V72?=)8Y5z-~5qkhr0^=%zMGtQHU5o}`h6`hkV#%g1%akVACeY6swgnFKQyP^4*O(y^8A8cCed`qGM<~%1#H%kg;EVG^(BZvuk$c33NMS3`IbiqzP;ozd@Drbb@+G+nsOSHF4uL|X-g%i^8CcgSVi}$V#dQf%6U~5#x%9n=5UbDdp~?F)App~o?=klY(h(G_d=Ue5Y!U;D%m3%d_`F#BEeI<05;+4-tP?~zm|Yp-Czy6sTgah*3KW`X1#}?Wv0DVK<EMU<E=PIzIj+cYrQMMzy8UrC9`1B~hr%`%*YrW|u+$~)hGLhFE5P~QVt|4v@~dSQQ9AAMQ6chFPCRYov><s_VAB)5TD>CZn1BKv+kid-m=s0XT08Aly3v`Pm$5aTMFv$D-g-*D^Co8QSQsESlQEOCu9BTw#s%Z{M&U5t|Ehj9)2K2RgaKX=f9E(UOF2r^^UHnLpC90`5C)^-mDm*5Cs;4ePo47>rB_{2wb8$(_pAD<L%}7uU&J45Mt1ev*3pE2$xkI537FQe#y*DEsq*DjEWmd35ON_7{gj=(>d-@q8Y>WiRu*O<UN6JU8W9B!k&_2zl=<OPu}Q<cUutn0m7?yP8AFzQjWJBzrr4kBPJZyV^^COX=g>P+qye*|^OT0%Ikg>~j}sX74l0uCN@=6d%bH(t{<nE=J+2FWPU`4oYk4W>+xl~UpU4$6*yuBxA7hdP-yYpQg(lxP!JEyTPTcGtM#k9&H3DQhO;edylmG2pBip8L8ovX}POIsMS4m#VpeZDKse=<%-f4aEY!I`By^ycPc8P5rD0%GS_KhAu2<2#INnETBRcpBBXnrYfg_$Q&`7~Q8U3n=BI5V4J1!prGKXX-P1>()78AjHqPVH8#RL^PUdP0S!U+ECV@l!Mx_RihOYglq)X*N2)0!;0gS)=g8q0^7UaIj(2nYQ+S{XQ*ezZ*ktO8<?Rq2QQ+q%cEk3?VhPJMc|ahXqnlz>8(8&eVqI62=Vg6jC2zakOwE6ZU3fKkxB<8uz;D2Kjdi{>BOeLsVvxc)?r~9Z^)Ox{6A$yBU3P6oCf4cf-BV$PiK)854{(W%|^a;fk0600JKGWIiXGPk`lqdr;R55E$#pv-hSX!5hnnPtL7Tk|$DntVL#<E&~j>*l(5W!qG+K_}}pvjQzA67lfMSnr$Xm-3qjs$tC!31Q+$r6U~VSflMU;PAaevXM2dsS{0hFIUiyGOXP1j5z2#Kp6&=auDy&r&60bDi(XJM;cW6a<?qiXEpD!uxNstZ^|Eb9#+0w(yD@9x3e-4r0|3xYveN5p?Jih4&PVPCwDtZySWB(lo6v~eX6<kk>|>LCdClvlgzAVASJ6-d0h<o>ZU_^^KH7?k1}9F@IAjN>d^1I3TCrHBOKYigSTyO)B^<zncsEUp4kwvJ=Bf;gzZdFi(Xh>)vO%M9=-DP%mf{r{F`%FNZ%JMdPg}GY9JgIla^PL<7gZ#m7u`LYUC(1nNyTu!?;{NfN9?S1n&yl_{$T-QJ%`kO2W+#~3BkOhT-GFl34<q>AUv69H~H5h-~rH#*n4Hm1e~4dgwf=t%^aK3T@CpUTQ}}b!I-djf_@wLSZTg*4G!6~dR@v!gc#Y_7pVkavlIV1WIaBs@yv}sa2dJyyl03#%9#q1Q3fcK#lXm`9M^o%gd%TlJ^N=gxvm-gN=xzCQi+lXWwX7AD+|ZL^7neNMEc0l`b97nSdi14fNwUPM8gFUJ^dCQVR<qN$~B{Ose0(|z;tH)Enf^Uq4FUv;g0@9CE*!yIWA4bIbmaQiLi5goYJzNj8kxbkR>nvv}-IOnM+MS>fAI88#qodGWz9fQQ)rvliaVY9CR!RgxnM<y8YPd5&Gc&u~^U9;mC?&4SFwk<YW4?CLrmVR5G1ylY9vx4Ht*e&?93#YQ-Ct@fH(tTWFha1Imr!qp7pRG4SpGy_a%)Xnr92Xh^)^je8lP626pl^PTIOa<N=w<RsP@>ut;=hvYWuBQ(3smjb6)MrU)gUadl~XpCR22ceoh1hK-zc*L$WQD8aOP#Vrn%%jkxAZ4-Rsi4(Rw>lWkGaFgHC#cO#G+W0SxR2O?V{90bbAke)Zk}skCAYET=&&KCE#PbMBb-c(yCV^HZZR{Bde?Z=nfe<aO-ZA_(l^lO2YPwk@O=o%^(wfrWVRUrBI&&~S)*VG;4_(+fOor5=PwNgB}8cHe+0eRk~NryY>6%5Zj+Yie^75E(lpPmL`(@omd<Dd2`6{E4ORL2;&?-yI2qbxESnj@)bnl?>ebyJ9oe+Sf&{d1RFco_$I<A8Yc)E1uvztQU<ojmx?Kh5b>aRJKu6bP<BJs80wKd$T0&*m?VT&kU-J5AVp%RBb;}(ow3&;EChwAEE#$1J^i)O}Lkc?&8dN9%K%okHKIbs}n!DI!CrCWeb#Px&L<RVtxg%JE?L!_zUrvoo5B+ns$PU+!gAMFrBH0Jyw)Qriu)z+o-n%HBX_jxKLfN4#)0s(WNr~;BL4^7E=9A(+p?Y#a8P<|@-I0Pdw!0Jfhi&u8sn{q6e^*Kfirv2{t_wSadND;FkzI@lP0N?Wf(wMsV(FPtgg*!Dbfl5+g|c-QgZ<LXU<3Pjrvu)*hSgvl1FJ*&{(#Jvu&#J?u}~QdTxw9Hq7$fSPasdw7HbI#-zj+kV+U~vUa}^<CfL*~T76X{qLX)aasRubX!2vF67<#l7dTK%Kp|FY<9j;ZJFEqqe)YrpzkfUxe*pmY1AKU1k)XJrPnb&))b?3L%YLRZjKEBc=V0uv3s5qqCOBt%`y-E8+td@EI@-U7i5B1@P%xP|NMLE2Dm15ueNyF0LG{(R=t`~cKu#!)%@@gj)NM&T@TAWK-~|vB3R=GK*;ckc^zSP}>fgQA=*GVJoM1s9iF*F4cXo(SmO1|+32se17}d163)O!Q@5ib0R8kg26$$8VOiU5|O!m@qlG&EAcb;^ii~+DY=LN-)Zd|UY5`CW}^>={r$vaQRrQIUak3jV;5e|(~k^POm%}rb2i;B)w9asFHOsa*Q`up8hQc#i0+Troi_pTn+$sgb;cihH4ok0MvH7rd67b^5!Vg8LQiA0K2PEf59WHbXC`zzRc7gcf$U`?{tth|tNj;tY$tCp_<BTXVz@T8QFyZ_>2&*ExMoP&h5-)u!)Nlk$Uug=buJD$j*Drng<OI^x{wWe7w*%S*=?8ktuBnG4tY|TPuiQs8Cl@Yz3D-(3*>%h675?F;`$x7S1<jgqeuSCID-wVBWF@}R=w0QWSL`2dHG<$BlK@q2Ar@&~rSmXeJbW~eJw@Nb7PQS_d`sIxt_?Q)11LPNhJ6ibU53Z*;GP*?9(dl8;t{m0j6{d~hPzUD~N*tP2Ts;O3{iS>Qt;ZZoDlpFBV4zdvE5mL2!}|^Fnn#Ls&smKH6W$6NP|O$qzNyqRx1$iGCgNn4mVq%L_$+67#OH_>TNUf^^YbNJp<W4A>s|5y0x<U;|5tJ5*XnccsfPz*i0UVFT7omLu9eTTS0oOsfqAqMVj$aIRQsNus4+Pklx;z<=ypC{L&?lEe8WFxr-NI+rINYfues9xVYO#N!VoRSIMI`Q3SQ8EUOJ)9!5sbrBe&7086~1vDoK2ZkxUTLvQXu2I&NyIu%XmRe}cDk4I5y%z;_lc|7#!b8^ajSA}UyH;#u4pE^o<KkrmXFFKUd1+i+r)as!%rnA7WU$qlj+4-|eX#s~Xsghr=Xlkl&F_#;RI@=zqU+OmKs;nkhRH1+@AV+Gq*8oK(}66TCqq9<3@_vrF>t9}U=*omO#ki5?tT6JnLC`28R%8k>5gW`N0-WyA!#2EVM<=pF+)9rTcKs0{-V#OGyuRz<|wdKwFkYoI9Y;E15?rM|!*scg{`xjLOVxh9-Zh&jvy`2-m_7yFk7p_2lj-!<r;>6o4s|&E`IAVI#PeELiomueLgKtF1@5IT`jeDKU{4$oarhxZ)--|a5N~H80a(G(>bOF*`gY-jsp>Jx0tW<BO8tV9SCm6Bx!R!^k&dYy>*Dr2A8w@^}CV7DdIA^5v?2aFf5>UNqKn_tH*g!eY8653<wv!Y=`XF~{czaE`+GmY^ioPQ;%)WC+YG~j^ieOMA`tY4Ve|)L|hbi-=xpcjAYL@QOqNTJkD2M9~r{t&zO>I!9;u6}9Ct+rZ5tSu=myDp*R`@`f$yP}UijO2Q84)E_x)>;^b%Q5CO{H~N2tx+}cVQ01u1dBfi4<tf%YyN$@L8TeR3Mz_TVe7Y*_J{o8lp7&sl}kkq**fLpsS|tV;^c11nxK9(b35#KzJ(iHh>UV#o?JJ_KhHD!Wxj9L;xbv9;Ot@rsVmKCkF7oz&Z~4SJ+El!6ooNql&duTba2d1w&F*AIb5768H)FAnpA@ghKU`F%f%Ap$j2I3$8jZG>XS7tv!Q{I*mSredUhvjI*Ga*pbtW0ctRo`N6R0pK>0O6;TnGQ3)iaz5l&Fkr^0+szM=&NE4*6?AZeVmfr$Su8Q;|I%>~T;4--vQO62fw;OXW-2S+SE6<|F)mVUs3SU)Av)Uec>S=)^7*2(2Z6+urD3Yl7K9OnDS%`Oe;Yy<xL_6Uz_`(E&nyG(xiO`;`Vkl%rC}xL}XBc?;Zmq?h(eAHhsO)JMwi$k|L-imJ6YJmCmEkhHKX0(ig4t{)0aN^022P8w`se|{$@}W-TtpBn30sRJCBtA)1Z!v}ltsDt98yOU&!f1CxA@rHUUE`7&$A}UFo{tsNn3Es_1BTbcUQu>86l5nY(Pv7hC_=!@?M~`U`(yg)$&slQau1m(;~%kS*pj@sxUQ*1k7`)UU6mDa;Zo*NP-=t%;V<?hIx2!nH#RPr#;>#zpf}ecPI}_PSH8j?4p86%8wSgrVu7-Zul_qk1Q(aB_>5rsMEq62h9&E$AZ*Qr0J8NNDxr6$MB~l6dzw&s$xcUO37vNmT($Q&Mn{R!K88gDRG3Z?LB&LmV5Zt$2$7{m>jEVP%y&#_C~n%{v=>g$oY~>E(96H)52VSleZjn*y%eJ-7wIkCd@p%Ym%jq1PJk45)&S2KbSHPAsJB){ybsk!&YMk3*#4ZHt>lE#7oVE1jogYAB|rcA}5z?`?W(1mQS=fcQ<WXbc=^36m>(Ye*&Bbncw8R(-#yejghbG<Iz5_Mk+e~3`!3x?H|_Mderv=aDv6N?FL7zJE0XdQ+Ra7V6V?us=RrotH|vL_*Xk&Ff%w<zi;4fuc&86t;?HpIVk#vU*~gOGM3Ep4n$f#@s9=zS|!^t`cn)0DOq92%OzxDaKB1(-iv<pA{mPe%6YSde}2dsaZOL>5@9G29|5w)Zo+4pzpkOTerPTgsFD7;_yJOL|N0@i1AnN3D2tDjKD8cf)M<0pLbecLTt&D++)mtr6l*$TpMSbAy@d^G=+UkIo&tf($DDJ?j4QCXu|?P5Bd>mGXHCo5l)c&Gj-9J|752-j-ez22GTH|rx^@%M+Rj?|uwBLozSk=097$S3+sS=Nmc-y;l29+X>R{c<Kj97X(rtq_<VsWV_Jc!ykiRyd9`ERp2ltkMODT{V-;bPQId}_{J>L-D8g*z-V4L={9oyNJe)PLNogAjle9D)K412rJc`4Fn$?rZAL4F(<E7U|{RoUeHHCYCRT!%O`8d6eUP&3)dhf?XmQ_X{qe`)gC%}8&XDS$jutT_vTa0&Z(hQYxM^QX+4X`qr&A0UIUbAfq+T`vwifXf66gIuT89lqy`?u#v2jPYP?ady_SOS*H)EOcgbF%N?H8N*B=RT({>9K5l)?|nB3K^7h1t8%G<mq=Lw|GXR2%W3L%U<dx>5Q7<BHqsgr2stYgNP(anekj^D(35r`sNA3ih-pk4pBEn}1cTsojMAwyW4{_7WVwCKkDxEHGCa%}f!57R$8uB-iB*IRKL{_6=ZlYOD&vs7)@Tswb4vz38#W}g?_z`dG8^Fe_=3q`L%y)z6)RNc37S5m!jN%>hmUZ?yOlw2cS~2MXq5>^t7;j@t5;4(Hnge_9G~1kw}q??z_46b$oop#Y_fgpPm6|qVoJ;yg5Jo1GAwvqQ3(0qxa6?{jBSIe3Oh21fI6+NLYk#?;Jzi3_v}+2V?v37JI*1Lqz!d7JJC@{S^^so$QZGbFo>eY3gMB`H_X{n4E@75q)Dx{o<@2o3D``NELD|yX6P#6=V1p_9P}_RLLw^X5*qN=haz`vf^;S@0(^jdnI~v*3~Vrl!?f3>BO!3r*j9SM&+Nz+id~Y{i0q(ic}m&ymFvo{(U<Ek6@Hh&*GyA}DBcjlMzn?dvXVfEDw?H&LUUw=Y~Ei{4^`IHa9WXBMbzeqa?|lH7$vf1lfPhc;D8b1739IZ&*m}2dM}z*>bFyhJ<ufNo*I%^P7@=v){ZS4VQo_SGy`VD5xQ}^F>V`rGu4TRqQlxMA%J#rsWL{@2Rm2UqMX;V{oZ=;Li{!YZs6y=O{WI%E@%r3PKAA{Msl#2<DXJgC2#^xO#{6vbx{woD#Rp?&dZ>4L2a6TKU`pHu68kKvyWvYGwL{g!|+>0fE(>Zv3zl8f)F}>1QJ7}a+uFzl^zw9s&Z8Kpga7aNn3YK&O?IMubSL5eJR#nPOvBqGaO9=tL(={F#ngbPxs{sD5_ONhr%5-ex-JxW^Y%mK9xATAZWvgaS(gm@(A>*xF8fc1MdM#4`!_WFWwQ9<POvui9U)2s6_zc-#dWC>&9O6WylUAS&5oi0q>L^d34KtO<|e)F_xp@meC>?wXC(i`p8M02E75Cs>oi}YV?ekF~wXG82`n3LKvAsr%%Qs|9n7dH~*~aT21ih!8}NYjfeH=t?_g_^#^M*${>|;bCfa^#g_^iW3;G?R?{Kq(rIG^6~q4(b&xix$BTh05KP;JBH0bqxW>*g;8K+dah5C}2i6FB(0qm<aV@!$c42+Ib2RXnFRn2z?C02e%OHU}G43xbOS{$)c0c6v1m!Zrt?~F7nQzxcSc?H9`g8(p6EFN&A4-MR;wy0{NaQ$9fsI-#5roYSa%Q$iycz$cpIr*A8Xv$wXtjYX&)Rgs;J_5DzhY4&(Bl@KHY;bz9`UAYPywTuCC$>TF|2;k5lQHtFsNcM{-gk{V=Cugl3GqZznNNesX)=dA89(Ftw+G{B00#>J-4RgK|OR|EC<dpCokHv1B_^%-yDrZBx8#sGgn5%+B<n6d}9Brt*(HHC4Mq4BvPrl3m#oIa53}*6J_kCR!cp|5eHKK`+(rx3FnHrhM)oJ9YOxA5OvZj)<~xf42w!fB~?W;s4$(+;78F~jFF*v-m>;;g`4N!<gj^abvfqhg(Oy~FT-#B2*1PauThtgFiqDVg4yn%{i>FDcIMWlcl^CvL#G|&eNl}wvI*hW69tz@6d19oarD?H8w|i~Fo;p5^a(P_iJ2_h*c50DW&8te1)Z(F!|dk^A+@jE8JZ1Rh}2^iH@7J}0I#~%y>JewkcoqXFA%s#0(stEeP_9vOXk7GSIw^$>YPu=iX@#_uw$5qJci-a)UEnR#I%`W*C_ucMI!e}WVkTi)cHeVa(3MD!)eJ(x~kgF{kn2&u~N|POVDM!l6EMu;`_$hw4NW};Q?2(+ex%AXGmx{2bSnLIyJ6P+}bMy*XH0pqbyjYMvJDb`)^RGD*KdRVV(|U4k}%fs{!!PSU|1G%Jt=eOLV3Rg^|x#Nt5N;N&MD$PBn6dc+@EUKc^#u8LZ8T#ij`){!QA@5lhPR(v|{h@j*@0gnsf<6rz_HG_Pz{2m7kt=i%;?R8O_W0-)E#%#nk?fjXPBfAxq3>Q1Ru_ZU6=!C(ZjG`$#JBSCmn&fZHh62qS*o1(6L%4pkwn2I}FJH6Ea7mz7<l?g)xfw?%9kLK_uxoWhf%qyL~R`<gUgpE}E4fvfsVUxBvI~Wr;H2OY;if0x`V-sZ_JTq{>9Y*efCHEK9gyD5=D)^H6>bw<Xq5^#)B>==cOt|?C(wF4Kbq=X|#*v1#S?Th{pF;j7!1hEuas-M_wLDVrZpP`%z&G#=JSRnJ=~lr4I8c<LgdcF1eV%jq8B78hVNjzbB+U><GX!6^3=m^9RD~Cz(&LyK@Q+EE&{9g7l1wRy+-Ywk3favJJfCqs8j}O+1C#?#Y916^hg*BumsXy;MK>Gmhvt(Z#xGCahrHg5g`}TtB)^v*vU|&=RBmJY-f&;6A1tN;Oc|4gDa15QAgE=y9(%t@vW?djuO{O!-RaUDKMAsw+GZs;ekqxWr?Is0>~1z5)n>zyn)D<o!)9y+XTigS7bi3qLRk;nA%g}C3V-Q;VNqd0L4k4EkP0X#1Ys<AK>5d7B|X}ZC*GUQmdwHD$*yX*u{CQsBwNv{t^v%2?)}w?pJ>~p=~1?O+T9+VbwU2>t}D_xkLGyBV0BeM+FdcuNF|D@(lC%}x-=6Y4B|K>HmU{Ws|wOMx=K{5BSws<Sans2Ht80070c=Bh>8JJrB`vO!1by?Ssh_v0mLCUYTbX&>af~XQe|N<>!sxE>FsFlY8#21yAF)WMuasTM|PNetGYNMV;tYwx~kPYUfYn=+49Ol`f3)aX4dlo!c#pk@CfYSIu-w%>ufwaIzA%B(p&R6-GVIW?y4#XQ%x@1hpBc<TnM$HfkT7q;o%`^ES}zZXd+e8v7aYLcg-o>>DEaazE9o=pSJX!`KA_hmxoAciW5E;X<O1dU!OV)Lh5LTFa=U8o_cv@aZY061T;}Wb%Px(M^|lb+t=SF%hzH?qu5Z+h7?Zu?IhC}ABE0oH^azJ-IO0)gsvIB_>Rs8ojbntF8QX;iE4-Xrm1mAEQfY?^rn|h4f{1eIvqyIbl;o){=I3GE|=Zqq?38}(x>uy`^?b%^htNRQ${FbWTq7vJdEVG)BonVkxGv7{l6&N7s`*%pF?@csOV7e@NgO~9_N*ON<<v+J@(SoDdaLJjdK&nhKI3`kj(}@G0Hiln0B1p?UKevIXtHUMkmx^N1}{60owM_*^tqIBsNGiQ1I~B&A>Q%;=+Z@0*1nQe56sW_2i@0j0Qsm5hoX&kCY1$wbCk`Dr7?<t)^a@39b?wbvsr2*VpvwJ^6leI-6m%#{{^buHs8#f&@pKwMmz4_+)JUtj?$VUkG_lxL9)~gZKG+&<A~RN)Z3^7d>h?zW0tGlxW8v`9sX-|3gS!JBD@BG2%GgQWWJH$$|#>amMJc--Ge-<al|GWcE`!h5eQP9rW4U?wUvZzfjH@B|r7Zk{k9<xeS}~dx-KOnN;pKo%=Ap$nCLXd(+3hKVzf}VdQ2I(|+r4zPSvaKltL4G0La2-31i7{x|o*CtWn+*IbtacJAsw&R}C#&1c{4Pk=m_GMFlSm?jGj7Z4Pa22%&?Np1FfAnjTQGI4_uEZ(i9q<ALDvyn~Dm&ZEM9<|!fiVhx%0|h_E0Bs!<6>dT2#eyG2`=y~pPnXVu^1fnW*dVnGJP`sP$!4#yO@qVPWayL{-IgX#g>5SNs5s75a3vb%ZR!-{)Rs|Ab|WIOaWWERT(n<=SnR8X*!S)}wKwHdy-7KaCPIkIbTN^@0jYz^SC~MUN@(7=HV^{pgAqa)j-K!y|D52lqidR4H5<vq;>jS;w5a{BtO!b=0sviNYVA#{VJ%`+1zXBZnD8EFF3AH8goLtP3{(5y;SHuHIvt4BPvQv&A~g=}qhxo&w2Xykq2WRXg-HRj383tGMsu{$1rHcJV5n4<;;;duGG8@Qp=>;tY)3ZRw7No^iBRZ5;h=D;B}AyYKtw<)p{*{Jf46^z@JY(AeZq+!dcW7LEu?T|V~{;HN*ny;Z>;h_pHqkd<?h#_QyN>7lOyJ@vOql9vg4%uDE69si9tUot<+YEP)25v87mWYyG3dh5mBoM4MuVj$Bw<K4!C_aOT=tVVq<q9Pi`U&q~cyD-h?n08U+QtpcwD~5E^At0BT1|f(_A7Odtg(m;~V3tDsp-NeTv9VAA=(AOtP=K$|@SaRPj7D6J3zfk6fsBPAst5tI!ElVwac9YP%vFh#&IBq5uQEK`voBa(q6p9&5%C&|a>MM4=6MEICK4QS)h5hD4dU`99?Arax}bdX>=BOe(soDT=1@g6PNjC4RUpOA>=!iPu0L6jYk_b-Ae`54)ld^DcWh-afgVv(}(DA{yiq<9>+#OMbj@){00AcU>?5Yf-#W5ko8q@|n(lbbdLOTh%MqGD<xD5i>vYI@E~rWH&jV1OhF@zcaacCLef8S?9C0+YktS3SpKq&UzNT%{ml_lZd8p35-q+k`Yp;(*fgUdlagge-YN3WSxb0?FL|mrmXteesh<9U@Ms!$bPa<jzOKg}-x3*v-xovixnPk>N(?ZW!sr=!*>3JvyAwTy*0VGwyy=?4^3;>;OB}F~*%OwF~6wA8l4NbXzv99U&C@UoDztdO=OKruS7tJ~Ayzk|RSHr*j<IPZai2j!(`=m_9%O2&rx9J-Hb^{ONFC{&eYMjB?k4C3~`_-A=NBr!2fTrx7G<*zshvS+><X@*x6BW@oAba8jnv`86=VuW1SaHcO3)%r7D4fe<G12amaT<2&`h1F~5<NB@nmp__OpcG?L{JD*RL$%FQlG(=$#%q}|5wkBC>huW|fv1~n`tW$M5P@4AbmV`DWoCfz7Iw-MdwYLs6(2&dVTuhcT!cb?~wyj#KQSEV6`3%=KqY-&%vXICI3bQTC0)^T%7(DNgIy#t}rKfN`!iVe)%AHQTz3obmtH@MBp+lZKy|#@+QIGp|RyoyDHLfG-h~2ET+;xQ#*};h#au=Jcnj%@+sxC~W!5&Ptu7&a2ihNPq&`qQ?zGifmP-83wrE-UPbde{VWZm7WeOF7QZX7IK>TFuIQEN$y%e$2;8QCz|G{mlTOqyIhOU<fU`_$NLRcu34Rr+8}18c0g&nI@AXjn*M1Jg(eEsA^d^8o>^#je$sT|bxXJ*i6`o0QIbAGV!O;&9%@b|0O~`Ia5K*|vT8ce+Q)E&jr}QBozG?Wq2Q4@x=ty_a&OkI>ymYTG!U>8HPqv->A^Na^3}nUzRe{UoG{+$GayS?k}}QDMh6O4^t}m8S+;$skbs21#3YYpp64(v@;Qa$4K}tf2(a5z?WyWmFZ?RHckscQbY)Yo1U0?5B=aqUxu1ZI~+6{cf$Yc<S4X2h*3%MsRmp>a}mRs(EWw!!)G!^qL>8YiWD_^l_b*TZoUWVLkXFv|8m^Iy;(6#VV0~=%mV5#8Q?|t+rwl)>Sp2&+<`vG97E5cdeMJV|_|ygX!R4Or9C5SVgH8lzlSpN7&xdG*BMge5(3hS}Y$E70Pxvo4G2-Mz!o`>qL~5bz!z)F!yoUXQW!(_4#~U<G9MIFpJlT>MeW=(@S-h8N=7aY6eqf@q<mOh)x@=Xep=FC0QRTRb#*UU<o0r-d?QEiij-65iJMQLLC$a8?E&8F~*TZ=2SUcuN}SDrq`<S)Sa@LQC&$NmGtzDR3$LOp<`8-R7ZSub*gli<yEWV%5&t5^{v^JT9w(YO(V6B8(FFCro-{xbfy!s^yl>Bo0B$6kCgsX@9C52ZZM;a{Y;trVVslF$gd+aY>N2eyI=ar3$B1AIL2R|;l-g($WP(VD?WaN7=CdYqJBSCUbKA3uCrLCvsbm@nx{I?cIv3pFm+_ZIg`#tRo6sv8Kaafna*ZWl^!qx3LboI>X5!q$8ydN7Z4mK1$5vWC!8|+M>&FpPGif4^U3I1GQ)+mV{GYh<dz@ZgI%+&(#{Eesc9)N<(iUqB$C<)@@vWMv>mo1k@lAZ6j)GIBItoh1};u@AfnwcsQ?8_flyM$0o$W;YPOk->MbxV-ju-9fCJzGJ|I!hw=h5h{2~P(bU+a;<Od-<3ycmxKm_R=kbnmyL;!>bTwu@+Lb$*S;ssw+EMNo|SQYHTMz)PqCbVp&k*IdG`h=r0nIE(&t(}}q7^O50IH)v`%#}%KQl^h=lmfb13$Y$oNI(@4Cn88b6_ii=d`LJaBO<Qt%C#dBiH#;|@9bu@TU}Wu*mX_NY`m55I3a&KH_yqFc}FA3FZOo*t{pHed~8v*xVYHB;cJKxmy8V@E;9B#zu@q~F{HL=tjfCTi0YdBUp1U4P0Z%4ACE-4vhFOYuiNYC(Wz07?qWpKYfP#d&YKc;TAMhv{b}^*%^=S~QaaNpiZ%f9p{vo&2%~gR^ADrk3;YcoxBGu7UB^$k&)t56Z6{^=nRYjuYo<kKkFc3tY@DSo8{DY@Oc|!j!uh<kFH%aDl7p+4**(zXHS*fhoinEFFa3Cl)B?tJ(x-Dv%1b#mLrKEeXhkFS`TEV?=hl1Er9AyHZ+}Ovp5$)`0xh0i=tF9P33+&EE?Kpr-3_>MygcurpLlzo7JzN~V!$C%o9s(7(l|<RLx*$}G3cxh?u4VhOzX$md%vl~#&p!lHk~>0_QQ?RW3s_<2%%PL)$*<@l)84oHAHA0C$-lWRl+2K2d1>xM4hO|i&@TYtD{PqCak(NGT7{IzT7x<J3!pVmV8uG%Xe6l?V$`?qQKZEs_PuJ(K2cBT(S*VB<H?-(e(W}YSDX8lu^i3ORIbZ(^0jh;_+mv3#3-<(pPrGMD_Av#5)<IzjDernK}DNUb>O_JKwG=2M-xEP*~`2*-(Muq}PEnkx6i55)$j#$M)Z5jW_GJyu~PuY9dY2g0-o(O6BE=)J|$`)@HQkYe!)0qHp_9uh;I`aU^M)UW;5Xn(bnq-Q{fB*+FPg>td@-*z9mhCNm^Mw|U<Z<^Ow6wClKYTBNohSflK&`L42NCH-S4TP*J!d)@6YnbcZ+2-=SiGtw-?rjEamjDFPFVxbm|S~F=i$UIf8D(cHduVPqg7q|5hR2OuCG@8b%ER-w-C7W`mOLmaMao0P&3`R0XuRq$9IW{H|><TQ90t5g+WRbBa6`q__*mW`yr)x~a)Vk|cZJNfzG%{AxKyu4jSH(S5*@)wtN%7;8PvL`aN`DOJ!-o@gOZuL9GGyL{alJO`hl3k^2m@j>xQOaBwU&}nEi?wQL#Q;^=(QRE00eXZlRy9*9u$fM;&3z^&5|rm^#SC;2o#LZB-B_b8dSj`#WK(+g8%^n03Zm01OUeqEC_+unpgRFtI-}DgeZJ`1YJXgTq$bm=GGHVlPbxNk-T7NMM4y*c%x!033t;O*%?GdDx5o{&CWP%j)MX$_bof0C_o)IN;+;vL7{XO4M>Nbp%T#U<T!v17EGI-L=r$)#2cQa2awg(_zdR2OV4zn^5g)W3$+&en64}9h|XiEi(*c#0MpH2+QCKyFo=(O&rFw5GviWmo(H;~A|p(Ey!7WHgs-cOaE644PPM5OL8A&-5}oulUl#-D<jHh*5;?xT8J&$(p4DQS2@(gJJjluGY^w(%xk0lD)4M@R*2$;zq{K^$)5)qE_!m<+x?#+*L38bhfc#;jCro3e)-u0^Kb<+unGG$iEy1Rxw6h-AJu@wH5u((m{JJ%tF&**_c{hDHkZ;Xs4Nt0PN2G~q&;WpkFcjewhpQXT-4N*=-cs(QVMXa7i`eY1;@1FIwV#cI#`avzD8+gju1IdjxPMpPBe7;kPk|AK+my)72Y5Fk*XFFtr+^1CC;$CcajGd2yT=VHxKuh;^%meSUWpqZZa%N;sv)Jo#9>^L#ilb4STUppI(X2RXjo5k&=dfH?nO`1=b+3Ejj@Zi67rkIu)?-_=mNC3#0DmP0lc((uy}c1h5{>P9#PUtQc7}okt3OyD<#-O{}9k+WWoYUE_6yKYUC_cMu{~oX))d^#-kf(L^b|bb11<1HzEd}J(W34=nU}iB~M7dG6nKM*TxALIF%yY3JX*BZJ93e8jK+uaP}>8AJ3W$WuPHkncD^SK2kA~$+%2G)q>1M%5AL1aU&+f8qi4?Wf`ZaE6sy@C!YgsbiYehgzas~iN2?Yx(tl4e!Iu|<p33PbFIQfC*Svkd9&Mv1Vfzz146H0Uk^VMiqQijj`F;fWOo_Yhb+g&z?gutD8<ukU3|DV1nC!=MOX_84(28EpG;$aSD7@Bmo{&j_R7+_?*A4uOMi2M3_sZGZCJ=c$g@v0Pkx<>gKf1owxdRl4~z7xhU>@NzTw7ib9yR%tpnhfIIe!8qKqmI`P8o_KB9?S-;tGkM_$)Btg0q35pJ6kjPw4YaAm{_c{D_rm*kwC<!^A#-2#_+Y?Ui`!ezTOAQAzVZ;`$Ot*p?hRzp4awp4CN-PNq5;no=Fm-(o2p96Oj#n?+xN_q39@H-(CGNcW8$w1SJ+W+ehLYD(iA5>)Bq?T)>1&^j6@_DD2j6l`qEC458IYS)bn1}$NV{s&I8JbugW@IlI3xq>LfcD@r_$kZHJpxDuBS2bhD@xA&=Yr8($@Z2HO*Ji^(<ze<7rloio)MnwrkNh#S$;MOcw{2Wh#a($r*^h@A=Ab*yAgf9P-+6fK$_{D8Xe3|D!xKqv~4uJj*cKf`7vApCaBr&-(C<^OZ#E73YW%hcdDd(BL3Iys~|;Q)1n4Opw_wcO`i)VmLi7r7|{4r+M9wrG0+d$)t#C*MTRhmhebsMfqDxzmH=bxbU~(HVit~6z+2Ll0B#<4rll(E?_b=D-Y8ZD%}~smvqnfO%iWo<PTH>%!6_EBE{zmr(x1z)W>z`6dCsB}Tmu#w?i2kUC)W(bl}qnx427p+u+p^b+XoQN4~oo%56RPRK)FWT``%6BDb)Inh=Y-ea@6FI<-+#ziI#(c{q%+{m`K4yLf`fah!`ijJ+s^(Fe7`8HnW!l+Xv&doM;J5kREzM8BDRb8VV<9vEZ2-gxVmvjFj{Lt&ZK5TvICor@=s;1Y$gaF-0`y2cjZ;!ROPUABXLfqMy71%|(%SG+U#U03+<8$|2o5bSJxnR=|<<uYwa<M=MQ`^u{B-+rMLwACy3dolp+5)0e2*w~VO|mw6|EsihMw0GAbKQSG&IHX1xi^BSc}zMS|{kIbh@Vs4V#+p0(ER#@z!{H`nlm5I>pf%>I=`Jla*k9iWb8F8)6Qs!p(ubtGr_BTUA%zy4?IBWsKGR@Si+6aVc#6VFRZ)(fnNT@iD=d`Bd)<hn2vi3lVqs$X2j4;6$)TBb6*-czjlI_fxo8mzh1F``-0dU()(osvlq)@r*pqfCc&ekM>iMIy)$r~F|Qc`2T<D#!%sNS%bDdmjIwTkDOK#-}zK6ZgnELu-zS{(SD`Vpjmgi6*g22T8{^Vgt<<1I0FiH%6QNR(Bcdl1b-XV)n9T=6DZEb23#8+ELqg%B)GyQH&P=(Bu&-E~?oHD|I_Dbdl4P2#<P;x}Uqw!w&<9;W9!_7F7?4M>IL2y3Le4<~dQPl+6$p!Ea=1L(=)j8+CRx->H!irKdHpxiQG+LCqAy~VFQmPx!4hqhZ3%#{_T(JkgcyCO`bv9J_Y<K}+6RFbG4s1kCH0m2v=$U~bLZxe_Y4I#~M(?6VcV_k;_XF6oWFhS(O;E4w-_Wsd<{-k(}I?tuRe>`=!I_Kp%lL8=`ehR&E78nL*_xTqc+-H|h4be*J#NE15k8`p+qVR&2T^sI8qX9j_^_y&mf=EHHB>sXctUo8jrtj(uVWhF~_T<$~=nd=eH<4^YbUl26E$c~MQoQBI@X&MSAy@E{*2SlzGFd9{@^6u0euM8Ei!Y6qNf&QD|2=`!khSqIEcoUsB{e4<8BSQ+h9ruNUBfx<_Cg)a9Bk(`_X%3iqS-hpJU^t$u++b1`8M#0PvU;W*Q8_cK(MO|qF4<eqkF;&a?py9mkZ+TBx)zyQ2UW1xbGeeCyK~bN3JJ0s><O0uL+8@$!$|@%153VyX`N_E9wfG3=XMzw49Q(crimG#gI=fl@!J>sFe_o!P%dp*Da%QQo?*x_F7Ygl?!ff&AR^$5$Nv*>(N7pdn?<Lx8fuiK{cHO6>E8P^0WpG9p3jMW3C}2=!r8VboVI=Q!G#PE)oAqx_-@KYOibjZG5I5vPF38Ut39A3ohke%-_o%lQvy4y(vK(aS0a_vYN(*x@GrrwQv5h;mX0VMJXnCcvBMEr!IeCEG1s@A98XU>(t1cdGu`R=sbMLO#F1zuU~%O3YQ#MV`GKu&%yDy-v65i5FSw;JLS;IFL$+!yMCt-I#3rbr*27){YIhu*^r2N`pd>MAeVrbnuewk!;hy&;zHEi2^^^rbl+hKCGXX|GRHD~MlN}ywbRL~Kw2D`ulHB5-+;ALdb&pKt0!p{6;oDEQu>4uz<|SyXo3`*gU=9C*=+jAy_i+;vpSviov@jDqxO6iqK4cU+M`wlUSK-!*C-^8kUi4%HNw%pje*nFXVPu&s!P>NoeS5vRTh(;Jw}4Cd!S>))6qV@*tX)Dp6PC`#(GD@R7g>^lpTe>&=VO-O+*~4gvnz7eYg#4a)`Qcnm{j!A-*_0{|)cUX$ElgEQ`<>>T==d7$Zk{O6}`Vme6T3$7qYlWHnp>8(G<_Fz^U-@J1_*0$|zo43OcxRhiM76Rq9ShNa-H0j}&I8|uxgbluvRK1v|c??<ITk(GSoRx9HN=sIdKxY8WVidU!vqEx#U{}cTZa1D4^l$kL<jVS;R2Iagal~#1nSkZjZJ5Nt9^B9oGPvK75EuT>R40-mfd;$X6wR!^brWVUPNQ`?njK9nXE!(2AQI&3js_SIG?xQu1awQ^ghT90R{xKk6sKcWbkUV1NeHOeu>agOO>?2k~cW^GiC)h=?9a{v3HX#kL<wC6-4XUv}1HK7D?8SX1C@hjC#k96bOXvfM(W@6tXdXahf(jfsg-%j%K%~&!Ar_2)@Z*7bLrGWa7zI=kT0N<B6TVejOB@ZZy66m*MRIJMzI%EBR9Zmu(wE{-?~JGtTWbk&=FlZosZ78DaGN3aRgY8NWC*K^40S#=8Dao|1Nj!3<?;}6_6>6tGD?tAo3G*i8G|haF{kSyc}m|eYl|Q0YAHxw1D$9aDocYU3SFk#Bw2tc)}0hYNYyJ4WYoxZT~Md$>A)1({G>E7;st6ll_Eev7E_!lvsP3U?H?c|p9LXqnUc}ddyZucdIUQ<h}reI0vIWcH47ONvqUaeEOe;4P}arB{^*2<07Uf0FmArP0<?7Dkpm6Z3LkLJG3{pFk<oNjka@>!pGlXau?Iq@tlsDtH`(6Bl45N2Y1U2mX_B|p2-QUgitHX%`3h}8Hpy%$DUOk{A6UVoHbw=yck9@Xpk`r8m5_sJ0;yKL<l}_iMrR%1cSZcmFg;POJk2VRiIYAFme>|?R4`kK&=T?nivwdIJn8&78F22p1!50_y#m01j>p91FnfC-zjq(=P;lyibGq}i-Y?$r_KZ(<P32{?RUF&71*Gz*c84GLqVk5w{6LejIq|iO8oyH{n)LN8se2pG9yJPSE4&|PjCeqp;*^)dZiY*MhG4jG;{PQBsOlmiy~`+g688W6ygE>l;Mt;>x=2D^H|xi5dmH(RT+C>MHvN8(e*l>2C#Q_^w8XkAG?NwwkQ+!ue7caPM}W#`QRwR4{L@B3kK>;!g-aqu0p$1H52)smiY~Az?61tAoXO@16VLLAu%PtYnZ!w>^;9o7_SA2$e1hgs7pn~W^)cGYeP?K97c4>Lj$DbVvdjgmZHrF!Ec8nteAM!%R@zelO!=mnLbN=ahoJCTV^I?c-DO<R!cd?>`)L*lIMz=?ljul4jpSQ?5GUmxfZ%~s`e4#O%{I!2%3i|>^fr`kZ13OnMcGLOCp)qNX9RCWQ9?TdCtI-@iP#T99e9^|Y3myAjp6U!a*Og<9Ahx<bH&rE+B{=_!H=7i9dK=f;_t+B?;t`c#xPb;_-Pxl`I`hPz1c>HsIwDkgb7zf*tZKf(xm3N)myjn*wG)&9QeE{B_7SxZzsgpf-;=j6*`?<jv>;>TxtH^NN-YKU~|TVO+TmE4P95i{;msels@#A&fKdV6@;o=-O9NMYL)$?ZoxwddZTIlQCX1d)z!B8(9_Dt2%?jwwQ$&6JJnb1ni5r`P_zGRd~G?-k=<s6Y!~6GHpbCFRfAKBdhu<9BTVepR3AxocOVF~iL{BPl#}s5>f-AqGY&f~B|kCrQNl<m#6oLOI25!0=@YkytF;G}W+h#l1(G0UD9bV#R*Yte%0c}k>GQyZ1(BZYj>2>Elr>jDpOxl60$it!5LvAvaN;Ef{VsvmXjN8kACL4sIA_K_B4vYVC6z6+Q-0uk%us1HP@_Y3RuV=Qe##`8jc1Tn7)ZeJF`z67*kYIFg{E@$Eo;R|G^he&3f$b=(|hhUC>Z#s({h|!ReCpO_7Kfh@H`sj6oZhI=EONsA2<u0Y8&thEno$zt8al1<J=P9+{(wLzFL;@IWv{g5wT5jE&GfK^j0Zq8QX9SXCgQUHc|RcFD;lWm|^FcWw0pam4!4VTZFwhYXiV@EDw;X%bPq#Y`AhSSXJaciMTeZ*2AE@2?nEBRd#E1Tmh`;Nqi~U)P1UUg1%@0ZG?TWyE!pfRV*UJpZha8TWBrC9n}@|6N^BuC$sRZWCpbjXn+{?s4GEo`wjg`9A7IyiN{143@a~aGR^iRAkUI??I>M0r>LCF-cUJy8!|{{L|>h<Xxj~NuCzz2n>>=t2Gts{^nAi~GnGK+;sGct!e^^A%Xvc@)dYENh4aVHQ)D5l3<|BNkg)SrA)bU^G9w+G$HwXd+6fc)p(tT+@vKo$QmGx1dDU5VMpfcG6B|ag&Xn^}VhDe?xr`pkdHOqNXAPALk@LvtQBy^E;PpFWD}ek!3K2GD<Np}Gt7{tPjjGgVcDZSO9`Y0P0~KAhDPvLnwcqgWXr!l@Z2JXI4u!1drwB~)E#4Ajcj$|~RB_y$XHusdxYqzFK?HZWF*G^hIe<ay)y6+qxc<qY;!=P7NVy=?S6+(hV+tmW#>Jp;pUnVdsUJPAIVGmkm$opTg=;Z`so`l(rLQXg(fxLoFkyGWAwcmasSM`{^6;4vV`{(ExW=WESSIe%{w5b^Hfyn?tz&(Ypw43!_kU+4I2??8s5D`|Cxo=HfF9nq>bY);8^<$3greBZak7w?IhlpCht-#8$>5B2j3w*~gx3uBG>qXQ!a6J-;!U^g$fOSGm%`J5vU(nzU(NAU+bO+C&zqYHAuU@v;8*;iwLt%7gE4pJGAK*oBO|OtRdHCVkgeC?=_r)Ba*I(gU!R7y?nQmO$;q>7oeD`pt^n<3Zt5A?_e0=fSh>4lcW<mteQ@{rVO%Lcy5Aw%0pQ?)bVc>nLE=mYJcyxa$pH-mO_8KG(;lU%UD9Njwk|LbaSYBhNW9Zp0oj=U(8LKQGd{6LAAwwxEk5j^hcX*3;6XO)K<H)o6bY3GhGQ^}T%;&6kmbJb0k}fJAcIA0xj$qNe+LqC!sd~BjU@AWU!;9*r9C`F#g<TF@;IvL;I1g85vQ_kGeFiLR)D}i9pQB_uXM$e0{C?+xdBoQ>HB(CG=glg$dpBGF80mMVW(r(O7X=s##dV%V2YP8a5Q{+AWI#Hr&d`)5L=(0C@jMjn9FFlMN^@8>VT~o<D8Dk-VOiMf)-~d1;{q727q;SykU>IFq2O@lH%x$?|jaSaLo5eKO1FEg*9)`N)c8DIP8XkQg{GL8r)EwbUsA+-C;HQ9(#U3b+mG>_%4qc9Q{xg&Jm%>(M%8h8$;((Uo6n$$=>{vKN-q?b<$eDRdt*sLQX3i@M2nkD)gE?%(nd(Mn-C9a+WGb^j1(@Ys^{@C4It-OlF#OxIgko`V}}>zzr+mWUY}<NJQ)uk_gA$j(U1Ah0)FsEu3tpUA~n&LWlkpmKR`WI0=WK&E(*3VkaO1q8o|Gg_T4CwGtG)mUWbC%EsQk&T2=D3Z3bhLZFAz171rZ$ODmo?GmmW%A7{l$x?T_s2uBLQMJUwokJ!xmLxhJBW{!ZOooC!nPvFl6{9)^7;4KndMf0%X(bDQH$!anv?oM+`<};o@P}eW%^?0NZf$~{jgH>_H_eZ{xWv*IZrE(V_zW-rYa|-ts;t^X0KqJ3@Pj=uNe1)oN)9%Oai|Uj5_sxEuClm0N4j<Rs6}lW7UX9l1quOPOfI@WQu}>NvMfU)LH?^CW4wvZE}|l^@xdaHC=Nm*9<d3WG6J`87JT@Ihlt9OyX@CnD0!I0@*2oH@0tA|+ja|4?sTl-aEDI=MuOqQ(1(4jk-Ps&J9D_6ubaA^I5A}L?NzppS&T0wNi%2=&Q2cJ0ITsf23XB^UmK;%%K?;}d3VLvJn7{6s!)upE{g$RG{tCDzJ3EG{NOgC<9hJUS__yJ;%V0r<N_j_T<ZHF72tF8`=N+wL4p|?6+5y_Fpv1&{SY-d2rBJ<*z3^EhQPWX(jG_Wyk6A6e2nx?QsUZrrk-|z`L1S>!Dbul=e9!sUuSPgW^y6#R^V8QanMs9BTVmU?MQuLge?anvEJ<H;sYrN)Zp+hW*_Lw!^it@(|o#jI0;s)tPxXU=hK$LNB>57h13Q%FzGM8&k=~WXmSOjuMLeZsE)<&3Sb|6tiZwktW2n{R8O+<=k4sy2$F|=)d2G^mD0i)zk)m*o8UabLfDDi4uBS;L37k1UOU^wR|!%*w2e@ujW;>@5E-3m&g7s>O;G_q|J*GpQpu5tSS8F!vm{sll3htMt)mxP0&K<Z68L<Tu!M1XU@`+Mi+ez#qbIdCNl9bp6);Oq49c`=Rr?>}bmO?Z#F&iEXl?m2f5UR<M{DU?rS@}w5nFzW*l(t9EhyA!!hDL#Iy@a9oqn}8b;~6x@{^<VsuXcL)M)X6s;l>df|!TWW#C*~+#ek@vy}%p9V?8|5DzpP@q9cxw?6&uJM9bRWUj;0!6S221Dhj0nl4Ps;3LOYQPZ3FFdM5GA1;o^Zb;>ZU&4cc92eocWH2kCevTG%g96BOB|zSF8>F<(#w7pxt@}`qm`dq0yhmdrm{6@pFAapSN{I$fq<EAl=Syn=K>VGLxhs>AZXnSVu=LI~vnch(Yc7Labo|JOR`qxU&5qf~s|$YlA)aSL@{$muMua$2hd5S#^&V6-dtl@k!@F=|XQVDc?;34Xytw$LhtEO@IN)_2YHMR<j!u#zCHMJ`GsC55j4UXDELoOTbedM2@Aq<CQZRb5W1JNrSO(X81^8Z1n%1a!-=LXq-daw2u>NID24~3ZG|M^|W&-|^o;Lj40JE;bQ+X2_w{n*TDR8catZgr*(<`HySs`R6tyi*}+tCPikdc?>|0#h-T~~c)OE453{NtDiej`n7GX1_$acQ8Qql$IKcIW(pNk0VTr<A1WzDtE`#{;`DFP4adxSEEC?@CuAa&gD(ThXbjwHCeFWcEYB`~%gK!Cm;RDjJsWG+_V9xm^<yyg+t4xWz%sx?jHLrbeZ-s}H&u^XCFZDKZY&IXuTi19^6F<|ci#0c<(!{OY!ZL>&+ob7&AWEORk5GD6MVm2%P2@LRtg6|t$`6k2DdW5I5xQ<FO`ust#SKx}C_;!i!1FqJk!znCJ!)iuI!wpMrGLFJ#bn#f0YtT#VU<Xe_yJu3v4!ZRrTs~)n6tyN&^W)(!q1nsJ(5A#A?j}N4QWitM1V461*o7GwCAt{7&P8^F&N^LeN`2^Q7Xu+a6%K1G*MI#0j51CM>f6=Wc%nyw`EJ>P8!iBNxQP~AyuSsHq8vO;|g&b#Yh>uT1yz$cE;}A+s(cT$8wi2(!S)n>g8qiXjc=396iJ>$+Of|%p$5mNF^Z2-#v-5dG_^VhwQ`_6@ifzg#SqWg`3cISJwfsCUgbz`kH0;o-c80Feu_$qC5cMVq9ihh~`6!ZdzAtlbJieAMnb8z!mj(8cN@{Df={L90wWG6`I<KSgSOzC+1qPuip3tml3(e$VBoglw83TO>@JGuae)$vy^X>?Cu^z!?($WZHptrDssk;J;lr0-<ZA$1GT4=6`1UIWg2!B-v=2|GWJ<ygXs7?SSDOVEQ7$kX_isML<0097%E3M)F2`z*GF9e3#U}@9#)Pe80m`Wig@$XWbsHbl6?K+*l#lTc9?+|`E9wdNYo(8M;5sf!X#6-;-tB|c;H%LAvTbD^NG%VZK01aXuA#0-9o~QMVjZnf?(U=y?yyzokQ<FMa;a?PUq=k75p1mt-1QqXRpnbEH3tWDDkCz`Wj^M0L<UW)yLkA<m^ATq6CWW3k)r+ka+Qh`yhp0;;Gk;qvW_qTe`X5Ye5=l}(45O1svWZmq2GKqqj#@5nlo-`5<yx<Fzl%akBy6OO;{Fz?z7=PI-<V!6m;N6_Tx1_OC2*5Dt_uh$U_UY{v<|(2R5FpgB2_1l1L~7zO$Hrb6sce(@<&^v#c15&yscI+A<a||LL~jVZ85=jl_j0{usZUxC6TCRO>^QSA1SHXsLoDjXQg-QXngRdU0UjCh!nB6Zj5TI$`B9EYxKio{#y0#h~HAmzSLrqActXR8fdZJJwrWu#vd=x1k-vbSeguDz8zc&%5+TS$tb3tkp1?yfxDto=9cB~h>gcQQwXUUDfRt2C^!41Kw{fobtfOAfT`!&8Yc>E5<3nSr?HP3fpy5<tz=r->&O<KVA=@*wO755EicA3`#6~uRQWOu@(DvDS{r(F#o0duDSrgHMTXc98p0FD)1fR{-ulPob#y?L@n{hkD2|R*wSM9PXaIXBif5#^NE4_b9=+OH1%Q{|QY*^;pg;h%baGKFvrG696GB2|x4k(SXt@kK6gW3B&;%`xye6bUp2<>)M^S{nCABO;O7`?x4O<U*Sb0oORy6&brW;Zr(mvzK>@k@W#^;Q;Afr07sXz!h34AbAGzit;=!DN_R*9>j|K8KGp2ZP<=CU`T<d(t~L`o>%ddAA>W!>3$)Bc>k@w4OTK2Vh|CJPI9P&B0!d_vi}E6={Cw@t^2M>q%dIbAnW@>mjeIqAX@3j8y=Ef!pOPSdaW_NM59rpEAB{zV>UF11iBl<w&5P<8Y&^j(3v>g>Y2E(x}%0S277FBnL;=&@N9MpZ3r3xjAIv%~6d7`@D_*#te9uZQ7?=g3>1J(?MCl-#S*o-VNBZgve*P5!+L?lS6td1lbRmdfafyfv&T0P<{7eH?Sxk>Pt|Y({=;YZVep7wH(U3!#CWv9lelvN?j&HGqnKv8kHl-rmbo%IL$$C2KMJ&}*i!GDp7X>t1l4qlUd_t8f~s&DRhe-&jV>*EMzL*(Z$jl}#T+d5hl)ue<x2$D*+oejib9OjhI=2!0y{AFT}*#pDCfmssXD>F&ObuEO~dprKXd9XAgqs;Fxt=5at;<BNV52Y^Kq+i~_@)F_HgNK$<{)v0W`K$|ECKlKaU;dXKXco=VzN&O=WjY$vRG``8CIUWT32ca8!%MO};fD0huz=|99KUe&cEhFh|`7n1HPfAzdDS+{DPc8pW_|kBUOGz9#v*WIVrDtEUtu`H=S}$TWl*v8`sXeAYJs`;-8z~MF)1zQ_5qKF1VbA*&FR>`KGOef_r&V5chdDDB4W=~-wv__J<yi#S^9+}-hk3vg9*QR%Q?wq67XyX+DJyf0#5rErE>_pjHy-opce{|!OR#Pp-49(Dc=+Q9SPe8{evB|P@XdMx@)R!W3j-oly@a2pd!Y`+n}<18f>`Zc`LG~jNf;24y8Bs2Lr_{l)PgavvDld^NSYT-$eRqrc_9=xx&ByC8SFs%iq)SIgAubxsvqtsAe#r@Tmx!@(v2JQHaHG)?7}Y~#U&fBq{2a|_iKDvCB#Qhz5?&ybTb>oFAJ269|9kj2@hW8f<P_7`d)9`tQ3#=N;-_ZYn;ys$}n>^EyW{D5Qyc|3IleRs-lZvVmS(6hzi^!y~PrfW;l0dn;#mJ8o0U&a=(n5<Yg=YuuTX%3;+P)zI-wZSUu*p4ylSSPIyccy^RV_?DcAz8iLhKzG!OylFQ^L)3hb0dvV|W=rdH#=*e`=$`GkB1fLy~o8nGbJY6E~MD%Mj^z^djVS~MK+`VsoRxjZkJGa=z1|73q##&zpWypq?ze=R!$#dpY8>w11_1~#6jE+_VHz2oqKZ|yG<-W{3QP`GU=e}6yVFd=Kgi^mB676s|F9JRkiVc8sKzOiUJB%XNC>4Jk-wcM-8}DG3+myq1$~XDFTQPZA^4U+}M^BFifS}mYZ(`H|h)Dp*LO3o8?1`2im#YV|7Kc*W!Jq$e@89kbG@>@J0vn2djX>ug=RCOpRD+mzb@AL(o%0;B%8}iA(cDnk0ys}z0s)J^S&P|QRWt}Hwa2!Bv@umPY)FQRpQGYP7b{<^a61?QLQ?kPY0`U;tO5k75QlO#oSUgx${4_AkpZsOA!mnY-Zzhk&jSI2_;A-awz-iM&q?1+@UTf;bjs3R8cpYMjed-w8>-mC3Bj_NP77=UbzZgNP1q@!gw9K>$R0;w%rJ-tB|E`jcq*=QHtP+*(`DTpyFF>VYwub!S$7{KdbO_eyt*a`%co*AHxnoic8g-Kjv2<jbM(WQ&j23-muty^pkf|o_Ko!ix@cCI4LB3J=*r`W7NilN<(0Vbrm*PW-=AD~q<Eaz@l#8LKPe$mY<Q_t-3GH<*u<0Oc?0v1S})9jg<viXRtJ@mcE4~?!5e=P9Wc-cj=0P>e8WEgwcIVb(z@8r$qu7}BvZO&^R!w3A7FIpTNKbihjK@De*jP@+4Z$^E<#=fyg~b%#+I@{LkFD12x^>;uS5`k5zIY;7z;=*=@%yH6qW>%=EgaFF@tb%2a#+vYas&Wk>G5#E)Q7F#~5GAqWa%u0EUHj8=cVE_@PKbK~kfTKr$0BU_3)V8P5LUPF;`^Edl$74q$VLJjM0~5qdv5dd9LS>X*lf6xlAnG>xM<9)9@nP|qM3YKga|=N}p}E0Jb|F1`buAq8>;Ow}exZdo|^8l`E~le)Mc(*KUcp^4)u5hQuUaq?Asa=3_sD#A_OqFj)oy`iGS+4v2SDt+W2(&zI#_<I`z`X`t&<-<UCC)aDdoPF~pS4x=@FiOv_QD_85l_G4dLFAqB-vH29H1LODjzy}Q<+G)0h*4Z9@9v{1T9lYD>mpm5gU`D8G`jDRqQ&d}S%lDhmiPlQH+9M;Tw>8wUa`5;W#GL^?$xDj!Sw*fyZGx|mRRwe+YSQ<fg^(`=NGy}t@@Vxg>>#OB8)@;KW&lPp==61^$28^fWT4%^F*McCsI*vtJlKKgKloM__AN-9HS#SAhB7GWrGi9FhvHkoef^g6h7i5!%>`}B9$5LX1SZC0f;bv00XK#V()uUgI4(-ER;IkV%<G|+)<f71Sso`EDZy~+q;)V>%0BaS+pjgr<be7R3-F6(OF)zM3vTAKUBAU(S2vRc`Eq@q#CUV=AQt8C2Cn_%E@2?JH(h~Yl1@NN+efvIYFO3IN+Z~NKiGo;YXC=H%E{=!atA@Sm{`jd_6m3Sm15v!@PV8Kp!CaosRTLVEVB$sSDg-6rBR65`M{?Zncn}mZZo;_;>x2`Q4p9z)(m>%GgW_1h$eiDwFtYnT~wD-%9#f1RUrruo00>W=2`!{A+3GkOX!Z8FjLE-Wc~r7QBa^mn)GKSzy-_+UsK~i~~L|CXRN6tjUaz5NlNzo`f1kZ=ojTV#G4y)AS}8j;mLK<f*Yfnhw1ddnkW8awg`8YC1Q*R!%7TxJKU<(ZQ$yS1nl7_NP(Y%jzt8RmTBtc9?iJ0LAH4jQQ5ShfzQltcseB_ZTOj^>Zvi(mCqz&4%BRtRhf3^?LpWL<trw1I&9k7A@xK!jSj4Kc<lMWmEkR#*1t~o3<S*2_>*f#C2g>3c!uU1A5XSs+be1!nlk^Ef!7`L8OJ8x9-3Rpiuj}38~otoGU@wEhy4~^EE!j`W(^9$zb^B*fd9#RkhIy?%-7;>vj%(_*j&^uM%WfGIzKahj^7$N4IjyUva-87FCb>EXqxw&!SH0J^`^N8TtIUSh6vF3tVDqm?<y{qD9e2v?!A1JgEp_)mw}H?7&8Qb)`;xnQ9YS1jQgzWfSwYY%xzdp_Em!#^ZaCcXH;UMntQAkB7&%=Q~a2hQd-a7`y0NeApxVbRq1NaU1yu&2%vkah`R`f)0$u_J63=3bFTBg0Rdtgk|t;a6^BKshkOE4=?&M_VA!whKXcxl^BXNERE=JNy|RlGo-2Y-&c>;(bl)fdjb_p=vghAbDlMk%%%hnuDR|gdu#h=K)c*fHtZgxu4k9KozK_D(GBoW5j1MB4b9|O5-z$_&9k6Xn`XlHWv8N*n&WQ3@FDRm3h!EuN46tya8P+&6H{t89VA7-aFs7$V#wAj!%~N+z*L$r6Xon>#sehWL$H97GYJ7(N`n2J&mqEb(sy|1kpE(3;S@Y|0OM#1&t-K>y{J;FU_es@y@{Q*n#iRDzA})xdsBmQd{*(0>#B)Vqa<ZUsK(dG7-<KJXfgB$(hR%6gcyli5N2BF@wS)je?Q1~EWeQJO=rCg=*%0VFMnR5cIsohEtS@32j$<fhZkU72mWyLaCN@#*UhC=_RS@Ezo_Vr!Z!&RFDW9?-r;wYAvQK)Eh+OU@Iw`)F11V7mL0k@9PIy>=frD?Une=Ws#u1Yh3?QoE&vtX&ZB04iz)sp`Q|H>c$Z`PGI9&)^MqDgqx^RM*)*Q}fnk;zyDh1@_I5@#)!B;_@Q9w&QWrLIDHYz-!n^fu=KYfb#ePcCsg1LvS?g@K78UZkl!w=r3Y8{3v<@C8+jPVUGvfyt;y}+@jCG6o49Jz%0lQSfJjQTJ0Gn+Bh95dDVrDaGXz#&50?Li3Yc=$2@3FE>!$bq+-yG<=MDwTWOh7H#J1pq;seBNvcngM6KN-MINysYnssoCF@xS0ET@mP&djVN+nuBeNy#TCnvj|{e<K~JUV!r}IEYp)Hr;shI4S^KBUz)E~=(QglLf+=o9uD*~$_vaC+y;c7fI<;Sq}Hi@tRdhk_2iY+p`5fTC%%xsnUtcWuD0;7m}q>?CH?9;+iI6}Q5Gw~65cjxEtGUBmR6EW-9BqG%4%KS@@DnaW-ipra!N9qBJ?M}+o(kCNYGJ<Z63s@J*A{+iwUXJg3Bc$rsfh0c}*%6KE+f#um?+$m)JTarK1<VqLMP?mnd6P-Kc9Sx&5Y6XcU6QNOLZ%m!6T9>&zKZ9v}VuEc&oR^<R!?qDfR1tR158TxqTw4;0FQd!2Yd72oA*c<|>6C(=ssBoH--xDOs7s`OfBrvEV`l-nweeGYc#yeJDZ0>vh0OVi?KWoAV;0X({fmE;;dFkW-02R@`tX-a;6>o=o9&^uK`(73TUxTNvYj;~F}kU<4fLY~8=uz#dYKDe346t)K=--g5_fNi)qCSdh$4kT!(FSydPUZB2T5ZELk8GD04(&_U4Bahil18|F(JjTmz{oVDE^}-6lF~4P?0CW&r-Vkej#|!HpA`Mem7)K2IMl~123GpAz#=T@TqJ@YLIM}ox1!1>jLqpX2f+RWv!-A^R0MZrgI;LURA}ghyTDHAKs_Q<+P1{E9*{AGN8~=7Ve`j$X8(+IH&_(W5g8(HUO*}mD%y1JA5Q%ume@s{+e>#0VJN^%t8p018Ukdlks3tPpz1AvDCt)**y#b+<WiU5<L{GnP8UPg+1D@tPy6Gs~l2DL(?jZy_99rewfB?)^9wsvQW6Wws$+a$&Kcg`UhwU1LM!?042A`qPZHbFRPC^o=u+pXA3ZP6p4|LsYPyDGCn!p~l4@YOfLsT3j@MZi_K(02TOo`-lZ`cV?2a?>y=e(%K+4vx5Z^;tEKtfAnCy5J$x$e&LLc}6hUt4K+(?@YAns474Fr#%khKl6$3#`u56BsBEj>y#=!oXba`LiMqT8erFV!;fgA(wqN1pE1>>OK|bw%38Jvo9K8J5W|t`m!wDgSKEJ9i8YnxngTs`2?slS*f~yY$G@p-{h;FHb)M8H8-BUj(M>bT6S#1pp)gXFm7WMNk@J;ez2DS;F0XSLTpi?XKA@k9{e0cSfa|pnp8&kFkJ1A$e^0SS~6IsA`O&p*NcZtJat~1Fy<Pc>&0YFu=E|KkR7J3Gx2j?N88AVJCyZPwX(;zA+^=8lk#g05s=VdJi0eIrY5!EK*$@*rIHv|d?(M6C(|YPYK{`YH4+vLvVmz47!rhwKTAJujmtJb2~0<l5dPeTzGBDd;d)MFrVz>4=Si1Ef*PPGkc*AP8&gQS{h`PS_}cfx@tdZjk_ITO_rr^^kciI0XgX7f=m-uvWEAEBSHTZB{U}w@GcDt&iq_VHD<!G|8j!&%WA5bRz^^?FLJVWKk-Y(z#!+Nm>H~5zU1gNOyv^6}AJIa`f=KsUwaWzs(WGVbA8z=>>zwhSEAToob#b?e!iF=_NJ9bP;spAdYH<s;D@J4fk18Nqh1TrAt?(4-69GCV2i=p(Y^=`I+M}CFf!<QwjMQw?Z_dI`%@oF@LmtSs1I-DN4qMs9bQa1pzD$@C`V_GTB`*mU90m7b(CD?te2Sz~?4WKob%Y1cAa~PSoB+Z08x<tMIeOSHIv}e&caQ9ZWiwq$?SV<v>}Dv24;m$VTJQ1c5e*T00q0+(1eM^{$`cE>Mdt7Z36aR>UJz5jZ>hQ*58?w=Q7qJcTXMT3b0l;>>6#ZZg%f(ER`uTq%7#&W&l72QPzF7T74VG@4_(;{+`e;c-w2EpZy+EXH$pj{bwDkD_jh2r05mPT&r00xEn@qnk*Hx-d75$wGEU;i7f>;r0y?gnDJi&+Kfr+?L-?u22JZAU96+eWbCoPEN&BZ<*+=f1BpvMLi$8+^Y*?;@*aM5+FVsGdnj0)uz_Kz_JNTm=xocut>t-QMPn-M!@*n@jQZl>g$xQIioD54u6A=gfpnDGJ)b>~&0|rvUcI<r9ELu+bDYrXa38`m6WYjupfYK3xCZcw6kK_<zIFdv9Mb+K|Cx#$Qx6pk9t>)tT5~Ph;0S;bk*@zjDfKC^;<T5jVP~A^DpW;3_bGsx&f~KL{ilo`1m5?ELv1r0VD&*u3zmHd+)Jhtcz?39pSd=+{2s1!WswQ*Y3=Jf}HaCnTIz=6(8Gi;_3X-D8K=0NYj3cFwHh#?{tyZ)|Ttt(YafqOJJ!Y~vFX?|(Bv=jn`(aLngRZpUo-T;DU|~JSzD;0yRv$pvgYxkm1Fl3!K3?)VGr4ruJmf}Pz|omJCeXumifl+pYS4K^Wiu_k8j}t49Is{>21BVv+07=RCX*P;BkV}l{G2`YXaa>5(e3e)l<umS!32hg6}L;%=QWcR$)vJ|A$f3eUEGAllPfa9Y)N}$yl>#FlC7!~2x+}lrc(EfsYNYZIfm0Ipj|g~pVm<r_@Z7*Ll<{wRFfPAVokL3NL`Py+JBpBKw8>^k*o`Ob=-HG*T!GV%uSs9_Q<6E_w79(-~XZ+x4bz;cFDfA3~UB?5FK%X&>XzoEzn8bl0!N}U!e#MMv^zOYw%s1qj-yK(#Sfe<|LPHiJvqvr5cxVmX0)QSD$J$?X2T?7kf5L0?0bXKXZ4}MR>G@8>B7YNuz!9RX?#!v3pXHE(5cEgtUT<g}}rjU%uAJr^mdQ2*5T*B*w{r+X^6bDWV^*pe24G75S8NV;sYt>aTQkO#9jHy=rr8iUnnv4GIzV8ZHzJAqu80n`e+@23%LjN#wnMIt?M=*zyAWksaMo8drH@o?K1XT_8yd5XgWCQxjxGwl#-Uw0j;4Bg<gO*Ou|`OVE(V+TP!Y4SL3IFL{tsERm+eP)PYZYItiW#~DX;2OA+UL?OKGmd*i=eN!1H5JHbPQ<NcFDG6sN6!1+$Yk&d|q0JE?oRg5xmdt)voxI{;83oJjsyg=Ywg?-k1^t~z+w6X)6QZo4#DjbB(&*{dsKj&dfh?DX4wDHPkUC0gIVD99I}u_X(sZEVBjfHl7pyd1B(GZnYV}JVv6A15DOa>czrn`ae!crQv{$J^Y=S0~eoE<lnI3Ji3AQ`N-fEADVpEOf1QGO|;-eOT8DJm;>byYLe$uZVwkku*5ZM>#L`AD8BBAPMfc02)vaij;zMsbpCWiQsWsBIEVrDM+giVP!1_<r+tp|bcrrF>0$0RG4NjWz$V6@;8mwziwNZ%v^pI9X^vjBx}=YUQ{6Q`vvc4Gzz^hpn;--t&Th7R`Pwo*wuL@Mpu6I$_{KUr2H7qHCu`3HKS0vSuRx^#1}9*?#)%OU_(HIJ~3k5;vm_96pt;tC>|B*oMN|9bjE)<PphU|EGuP-<>@g*kj;Woz=QVjoZ8%?vy-(M6_>d||~N%nu&Ie0d5?BCa?MoRY+Rgyb#q=O9_U!`#VNRo2tDR#VG_I@QJkxL1Zt`w2~*@Y`lS-u3_}h$3<)vagoMu%*%KjUGutTdNpCNW#(;nC4r~ZJ}JiSwUKwy6V)~V8}1&b#Y7yAua@7TKtmZRO?K+w_CD_ww>LV+&TFrITl<11d=&Je-Xgo?ILrc-k>E_F5$z@oNGii?<CbLRVQzx>_ku;PQyL8iv?M=iOuo9glG?-1EYgaFmvjP3pLC|N;B7of{l;B5=Fp1_RPukg{a9Dd)GB@&QZKMsR~+<Xn}RZ+^}6YKpP|#L=0=%6`a`3#x2JIw*{wYUT`W1c!Ep2L|OsxyCC_Ft@pChLA>f?a|0kiUeFhh#7Fox|Cnu)s1mROc|}XLx!LdyPt|>KEqy+&O6Tz2E>5Rs!=jsy-kEgs%tk(cRQjuRG(`LGtWsWJzvACKzfU!7GexcLvNNca>g5*$@%v!opdtYu%dDo=ocC;{rLj31wiEGpQcZ0aB-HZviiz4cIQ9gT=3#_Vyd=^xx*tyk`x4JD=Dt~%J^#<pT-7p!re$I6@AE0COdUJYZu6Jh4FyGFPX&uP2%wn7iVpOIW<DOLeAq#FRF8DW1;<FU&tY!ulp@LI%13juPk&~C==>Wv1K#c&ld^MMH)0h6Q8{Sps%dT0ga!#T4!dhF-X1=!XOxe7lQViag<<C~{<J|nAA}5CRH5pMkvX744!(#20a~byXW4Rwvo{xjZlDS#&OP7)an&hOAsL2N?W5L#$J5{%zg+rNAJ5yATvD&Is(n<jDF>hNw5?*)MB1HJU6|+kkt0ik@@EM=60eSgR0n)PaL^uL38pwniS2<Ry4PhCw<%{JX0Jn7ijicYf%+9wyLM!BRurE8lQRn)<+;R3Go*sYWuCNsEMJ?&L{PLtwG39hv{#owVmYkQmq86F%JNWoFZG3Hz(1ApD@*2i-%KMN?|7z-dPY4d6cv~x{{3d$mx{JdYu3I3L9+C&;F;pn*u={Nxc7TkSKJCh%1~Vj$`qdt$&1W@OsWAg4cj6R-|{A-hnPcKQ=py_({NW(jX~p=Hf&vf%`E`KByE$k_c2m=QxP=X7gH#Hb&**F97-L<Nd9`VgaSP-@zYzIFg5TShNCU1O~%ik3HtlClS}WfKvJf1qlQ*?D-%@c!EZjY^_l*c6AhQ)5?T|SaHa}9P=MhhRaH>`%4lU0pw-<3WViw;>x;e|ztIt$y7<vfX_%)>Wm=Y8jzVe#Q%GH`_@qPY?LG|@w6J4O|Ne744cy_`4Mr+<2^OUMClIrr<_h5^w?9znEC86Hq5=@akXGfbQc3WiB2XsVvI-=NHqbQ36qILS@pN*?@kQaocIGN%D<Xnscv4j}(F36Ez(24t-!h!0RsHFcH4H&+OU7aY5#34^?xBq0dbVON>1wB*9Hz{TJD8$976Cx@z6X-Dl-@(c?g;EivmJLKc^HrgUYbHJ<HKC@j)q9jyRKo1@!1Mt_KQj#7?wB46j+Ie_(RKJ{D<Fnzmo=`=wU*85}e`&pb79<xe`-jf*&{$j&zy7fym!G(k(`OZ3Aarb2xw6d3GR*3ZentEvL%(T0rphbChMQ;p$?s#hckN^64hT1@~TF!~d_E1GbA!P?Z4h6k(PB2du#+z^b_>7@~g~?s(kt3}#RwaK=<9Z1L@SV2I4b2NAhC37*7ec8z(#56o_bRf`|<9&>kk+|k$cM80ibjWanyp~dq<JoQ>sDpE8t%Z5Lp2jRt&DnSEs=DZ}1Nl(9=GWqgSR~M5Ja`-ezr!49rm{pkA{x=|NO4<b0(5f1p$~T9}PF7n_qwAI?>s*Bj`skyMD2+~)Zw7)0u(Q#H$T8bu`j|72QQzZ<S(?<72V*E#Ed%*-Wbz6mjMNmuKSH?d!Iv&4;F1zFFo>r$N_tNa9ibg}Amj~SDcY91IuWw@U`!bsLGxcb)AbMq_o8n;+Eikjv5fbzQnM`>^}$m@DsB6jy6&n~@gO|9TFpJ|p2J-wyElYZdr{r$1oOc*Kb(w+(TupWaq!D<wm)1wpvu{lx=uFAZqd%G423>WqRgos4x<CjhYp3tgIlC*A|l>=M^%g<odXl(OZGm9bSh#~C;2TMYry@aIMYm#QV<m@PZDs}w*GO#lJjMNj27C>ht5U}yIzxM8%STFu#GS3wxgQrz$8(F7XivUbw>pZ%4Y?r<YofD`uo8M>w!Uxs|~Z|z(*`MBV0=P)I!6iu4O+j%jDR?`RF%*>teu3wRcv^Z`=HbpObl;&3}qT??LDqeEkR?3kJO`E`gqjO=-5o(f%Z-m3EgAq@>Ri9_0NwO5amSHmVSJ7le~kZRg@fWKcc-d!5aZ{91nY00ZaAoNXQ4Q<7UmwqY_ofGbz=QE)SA2UyyMBDgu&snnW{r4p0*%S)i3rFM#NSZgtioDM8mnPzOf`04*x;32u`NN{-Le$#4eHOH4eT1?e%#?qTNBLd%iO~A;!$2NJ+FVC<&AYF-3Lvm?0nUjPz$7m*cNW{a3e?0s3`j1^&xC4FAiK5x>>qrTBj1<>Ild=#S*k0_^6&Kf=i8!ICoBLeW+vdK`vawjsZugJf+L-OWEp*)7y<X)1T3;P^gQEZJGXqxA!3C5=Ls(diy{j+o$0Ic1^`uOKfW59EJpC|9EXK9UjV<{gt$4x`HTTsCP)#yK`~E+5MxZXdIBqh|s1HjPo)HW$<n9UqFRO_yO?m63yVGFw6&*1wrbUEw4IzuQ6(~OZ-8ZoWqI#}DO5hG?cums84eygxfQsApb@ge6mdCZ$d_9HGBwnvAqm_7V%oS3Gr4`v!sJY4{?Xrn7HBj-4ItKBT6=)zZH0QUMrV*%P32nI_IXDp~p{9K*C_wcfBMBq>TMsb&z2ZK}pwtt@=p;l!TWA9;T|J^av32<<X9k=C(OO2}-uX}fK1Weww<JlaFv&|RN+hKep&f2gnP!~^obdC}UWdrPwWdc|lU}gIj)7>R2*h^!uUB{YfTe6I39Jbg>z%*M%l0I3gKnX+4RYYHp*9wuWQk}Qy?X@Ncw-<}H7{yRq69rO*%a7qQ`^QwyD)^vRp|U3p-o}!PI8Hlsz5Q{e_rkpLDW|<1wBHW5b#qk)6QR$sV6vi<N>EDdPaXO(d-Q6>((^u%S_!#mP{r+GguN-=r|nFG8M!%5(Xc@Kp|&TsCx@25N}e{Ia6_s#+eq!$66xFW9PI(oS1m1J}OSQOXC7R$C(780@!>H+m*K*Uk*=AjJ#|O+rBhY7aN<s7W?$lAPOcRg;O+IpgPdR9`QatKyMX*KyGU=sWy;SsZA<)>%q+9n9m7iMQDYADXa05b%J*|__pQQnc}m+^*TZ5tLc$pebhY%^qsx|YeMFU?9eTR^Xt_{h08bUVGxMb9G8hR;)3eAd=|;aj{Kk_rAeyhReDKWQ`U7s>1Jvogis~Tqz4@jmd1uQq(!pS@K3CHr~t~ZrRZP^wR94cfexcK2t3W;Z6oY}%)~tGh!>~W#ZGF*e+bbs#;y)GXa;VQVcU1NuFVLUcJT0+1|f4()cBkx;cy7Jb@l^qP$7tmRA<h+OPv1X6WR&pzb62O@GFg_oj5szH|)AlCc~UDpgGVxt`kgg*!2K2*mYC)uqrtqwDJ@;(gObKAaz$W(Rw`+kB!0U6kP+qm`E)efLaOK=+}1y3|x5r&`hV0ta`w@$kXJEk%WY#O{rYT;%8pC0~0fdA8i>aEL@JKmGHbD#AR+Px)XWihRM6>`4B`)28NsmCIc;Ent(pS77xqKipaW*ACCB&c+GQEPr)1kGe&#nY*_NU*mM1)Z5KHJP8XGM=hnour?Z~#@=!|86m-1J44-~sj+{C=fQl<Y-n1rG<gY+%jIRQcx4~!)x-bcGXvYRBYr5~rh9cg}!=-`Z_Oi4v_$`Nsd^Qs#LzHO)K|~xJ#DRc8lUohC1n)c={_q&1u?%$13eE^t+Lt2^AR<a35&@zQz+sCnXkzBrdHi#~tR;#|eDQj&4;#XAEWpJw3+$NEcK-a$`}04PHdmwE)|~d?XZ&m#7M}#%kB$Y2^=&WfVP~uzMvHYdm!~R#?P?45V&1Y#RVFB5+-r}*d_nxOOCWC^L48LKPy_pwBE;-CC2RWOM8;j$+2Sxc!B>`cp4lp!8XSj7Mio0qhHdrJ>f#n<EAdR`OcGautaiE{eL&dcZBlxaUe~~N*rUVN*sjFX$#TR%B}DGDC1-XDTiwHLJ>UUQM@@FQPyFbvo<h_F#26wh7j*V_xe;1h(yPuCC<P$EdP*)sm-5NF;5?--GxCxOs$o5mlHn|X@q{54&yP^cDx=l?6-(<O<HjKPES1v4_B132H=KVpR{_NE8Wfjr*$NS0s0EjNKvYlEt=7(;DBG?^`>P^m%t=;9#u>Z2Wzp+Dy+N#N{Dwu~_n1DlQr>D6LBDC{oyguhjt!x#t}s+{^{h@=AU?V=y!Mle%`{p5|N17}*LoL<1Yoesjl=+~P_gu6t)?T^HoD#t#)pm9;OysP<ewExJI#)F91lGi^1ce$VPhyG!}}up6^u$-e~@ucac4mR(Rr$|fB<1yPu`56)i5<=2+Q~$lW_r@$i^}5G?vmc?++;mBIlhqUL8@gL0Oqnd1IO5{qgKn6+pC?Q$VZbgumfVNEb~;0>zQ8yR>Bd=sjHox~3jNX@5AsfkiAE=aHUaB1N{B$=oyaZ-GW_QSM@V2lXiodahG*s1u;<NqzJcicj4z*@~X<n6^GYN`?4F=_dO+0w|FLTdlPON=uA2m9~j2iQ94}edw=r=b@7@{9^}!Z(X|rRyLZI=>EZBS8{e<HmC!{SFw0q)20!k!0zC;>|3`b$1P8v!A6&EEMXatPQ+vLJBJR}a;WAofCzQK+j@`?#JbBJK=KbLYwRpaWPU)|_TaBx!0fW=#4r83i>&YIP+!TIA1kD&N1_5d2zX|Xf2eYOk1FrsGHHdhhXSFL=#C{<6>xVuvn(CTf;AJpQbj2@xVil@V49Tf+{~yV<9@?<*#%rFM6mD#wNNnpa?t*e?5ntizH8?F@#%jC>jGi5V}G&e2$hmcICSV(Niwe*d<bcIE>`Zzm0)^KdPfD@1?XaXya?WZBu62${Sh@3n@{QMQH;g#RPtJvgX2is#IIN5&rC?yf}I$>mmJDg#VORsKMl2NX=987O@)wnd`0T^IALx86o-M%e6^!}f!nX4o;WtciH_9tzhE45+xeutG#y{z5`Q6ZZh2!l8<uw(ifjRU30FusHoa@b$jT-^)O((z+1)<c_JG#Q10LSKBEYRHZLCrMG8PHaQ{K4TwqPb4WE!JE(zo#Xq6n6Li7&0ixCjZM%<-BbF324j8y=z@<PkSokn&JGkXKQXquLm}D9=$khtX3Rl7mHd*g?d&?T<4K3sfnul`11Hy&s#)-~<!KXU}UzPBhB<Y3~~79z&Eja&Ts8kn-EvIS5VQT5DdR_dx^86?)O5P;{&*Wx>dsvg94&SI$nvmx!(%+1N;!kIZzQlxqf(Y}I}ZdFaV&-Q+_-f`~yFdgF6A!n0lmp^K2>q}`N$V1#WSo-_f&5p0|<#uFSAtw3=^lx`9?mhe3a?Uhd0a&w0Hh&zdU@1?hk6^j%@cbd8w>$;?h{5Shh)8)Lqd8(7*_t)W}9I;FYW^Xk?uZ?Dt(BSfD@?0VCw@{-D;>lq(Q^-0ba_In1y1~7&A2;s{T;D^q8#SW*-TkHrc@5~P6{wdiQ32;ZqSP%+rMr82riq58jz4&NL`E27)2w2RRhMNNiX@9&@@k`neVq0WVuwv_?U2oYBGd}D0H9BM<YaJfpXM3FU|PTBN3&dntq>aw@NKkaE+>tdQq*V@um?x~$99R3%sVP*Sj}XIJweKzNkiuB5%9N-?l7bFPZ&&T((#cXf+Y0=6L4#{K|l>LT6;#m_xd<g(=KAhrWya=lB=*tScj=eK8G~|RbJ7I(5v~0MHaXUv>*1h&-*Te(~{@rO2PfF;YPv`yc>|Qa(|_7K|Z?8EGDc<iP3rDE3rysNM#eT3rbk#JGS+)6=VSS3>P=XL#%|y;>Qm$&T@r@m+*w$TvNuJVHY{BrvFI1eGU}-|G7dDh5qW-hfa0lTOK(E%=XpoJSfNwRkiTK{O%s=U~D5JP_B`=^?{c$V5+7zu87!5&;hFdVOb=ZU)ABX;?}`JPpOk=Nh|W<(FK)x&A3}I;-b9%tlG$+Vk-k{a}hl*sO#$eKT^|Dk$@uZOA#BFT)Uni#!mrKOL~d3y~M!7#5-1D@8dy#GteV(MLR{HSlHk&wBdy)J9f$kGBo^_Z+DX6NP8R-f|kVsTU(Q>^8tTM>1E|VTmPB-XL}}BH^Hda?&1a#D{h+zJnS*X`4KvNK*lA_uxlopB|qOa;*%<BAim)=1UxCvR=|5f*l{PlV=j|;B&gQfR4YQRa2qOkM7tan_+eb>mMmh6#9&i6Y>*=j9^Vma+y;6I17pkOSF7pKAg0NCnpE-*gspcIxh3wi_>MnoG(2HHy0m_FnpNdqiD58pF(Bx2Yc#p8=*@Z<_C$^?S=)~08aYXJyi*>>(RCFmO~oe|Jfbq&A~}Uc&@Ac1-<o1~3vXm1CnyduLoI_UvR9ekS{)Z!K&l2iE_>~Xa__lmWcBO?NryIolq35p!!TyN__24ih;BxikNj=^-$_0eZhXA(&!C*l0oU|Du55zz0k931+<+KnS4~jw<eq?RVDrYQNzvt@q3q7QZ;T^|muTfg>J1W9Jg?($v^2F2!$#cte!FB*w3q3^g*9(`XUIGzZ()VJ(9I4Gh==C?F5=~tSaVpi2-B+H#<SWZNW-mkObXmnu!Pa=*XP#skjO2yNU>nO-0LkJu-=9*xn-`8$hDFryc32q;4l9!U!tWmjglC^^gP^xbz_=lxm{QVqPDoRi9x1_^jbBmEu($`xv|S35f%t5)GH(A!yzO`xL^at#wC7;AZAn0AQ*hZwf6){&8mUd)f!Zynnk5ktw_tzrDhj6ZJp_=Qo!QuUWB**)#}_wtSRo$F3)LT21-OQbA$_GY@jz!d1HqZoj&wjnWbN%y{$;*r0ZkUlj%qGyvhTi<GKmuR)ABF;X(u4ElVV!14-&*(&3go1ttBVNzamN@v|af7!rcqHy1v>juv;mLJ14LGFFr>)M7xiE0iXvtT>$$?6P5EZ~_z0_~*<7Y>v>r)M0AZ6s308kXxXClbKL;-#~w3k<+a4)vihRyg%s8Zi`iG3HyVOCfj;HU$+e+U3Tt>MgWoNu0anm%90>Qt%lIPyJm=J%^`|XaX=3qs4{B)vQ{i29kuFp>xnR*x6O^T>VXS$pYseQVtDZ;kRqrT3GmvgO|7y&)EQBj7N~=?$WYPR(l&69V!=0zM+c0|q9pTgrRp10%f&7Ja`vxD3W5n`*-TzLtDIt&*cy0s@gZ<oIf=44!!JZ&j|$<7e=%t@G7m!A4@<RymPZ|KcLxrw2UYB7mdV!C8+~u=AG_r@I#nws)v;}!InHpKD^O58F{gmz=y$~VAGUwPwlal)_>c%;L4=v6mQW~&nic+bDi*?K9#(KsgbYQneWxL3GcarXKb;t0=(VNC0g?Mo1*WB2;Vo|}I1k(mm2C^P1Gn$a(yWCd)^otxHK3>mhpLA7_NqvVT*{h`>kRd*zaEEyVmc^+ZyciF<6SmviL#({#O%v32`MdxzynEAe3}b*ev@%$_Z8Du-@+3`SVD3kzmSXz*Kr_cr_qMnHjnt&UW!b=rJeu}%WuyzSvP=RWU6jezzOnLI1FU*3VR;#s-W<sX!wrvJZC}>a!JPmumu28GaEGCTsF;iSL;THm^_%qe*v7P>Cy)NK`G=@VAJPt6}g-k5YuaaR%2^Q?%iY4nvY0Vt*Z_<L`Ib2k5S~y$Hi7eDkRW<R9U~*4XGBm`>37h<T@p27_;RstH<Qd`L<XYJkYFZa8dvE?ao3)JOR=RFu9sjIOmZ)L`|L2LhSs_h_8_^p!Gb+1ABPGkQ{I>iC_3)O*FWVK8%e#U+%<i&-uNv4XRT;qX%}+_EcQN&TJ}&rkhKGkB>Go5Kmz`1>96t=}OJ#R|g=!?Fs*z?)tl@P551T`9qSv6=^=M??gL;k-donXPg4rJ+Woavi1nQ7Gbt>4{(ztBrw+;x=}**z?3D)ks4jokFvbXnf>yY>Cx&l;npH|#yP1HADvh7X%yOT7pn~<+ZViNCe&=_EVZ`dP*uq`>g0!16uM6mDQh<1c+w(X#o-};wh(Ilbp#-`(dEecC4kF?xRu-|hhW(fqxh(y_RPFIUPus@Gwul0gZR#VHHE{!^cMCT00vLjQZsJj-1jfT@P_8gZL0Be9`t{bRGIXqXCtvky5=)zVbA8JWR>#i(sV~1Dy6;cRp(YLe`?j*Ox@4pj7roEx*63>2QWxe*`itk%e*dKa4=GR#6G^^UIYBuse7IAu_t$LNcuxkob1D)fw124qCA0Jn{}vbULfN(Co&I2-z$?Jjux`nSYF_MMto$S7sHN%nX9G<&R_Z=N3Gm-odSfqC7IzrFbEC?rvtP!3;I%Ws$$}|;*r9-Hk!08nyWz*34a=O<AO>+deN@_3NAT<J*PqOlF?c<upvXy8sZR732cltF-xYORH4z!8IeD*p%EXBIMWWX#4zT2pmfJfKMv4o9AT9U4$!=Z7S79{0Uo*n@sdkaUt^)3Ew5r};3Fqqg_zac1PmUR?_JK@**fg;z!4=bdhP^JR<)D3=S?RT>Ya+gOxI~n86W6on<Oy_NF{S~sf&S~_<>GwZYx{HRB0ndkvl~v+aA9o=Vni?BW~L!!vi7qEKY7gCqKuzFm?@V7#Ou`SvZ6Vr277^vVtod+*}l3_04W9bsP!|B*W?c%g(*9mCe#GX60amE=LM!U30F6SFOO}<vCR+X<sA*_7k+{L^^BRA1e${aV22&wH+_s&t+o{mAX#smjPLa!8jL%bf@hf+7{lK-jNDGN<G+)VJ%@02D`T=mz2NClgR0YzrtF%)kv0o;wQPf6o(OmS#y%$4+d5#4sa-}20p`fR&cG$u%cpt`XHTW!#2sp2G;NAovupKZGDw!k{ljV1lZ1F*p;=tiH5tw7cY+Cr+Hop^s8d}LN);;)<eHj?|L17Qh@9m6?-}l_E1?dVEZ$eF5@}(j6j>AA^E|iDmSHUiunZo5aoFPbbxbGrsQ+$NYxNb7cRchJQR3|0!)j6Dd{~7e%4#^khqK6tUV!+57X}URPZf8obRmE6x`~qLIWQNf7mr@HMZ63WAY?LTQ#M{bR6Y5g<t_rP`^Of5Eq(5ba9+R+J`gbBOw_4r_$V4W_UX>*IfX4lx<h~lONTmwMZC%6|LnA+Si%NM#j4}WolCaCU8OQlP)+UGJ+8EQ&+M0SEb#l$jTFZM-obg76l<C_TXlwxU-#QMb6j%7x`R@$MsPqOSnV4-kQ8E{n$hf#o-81FDS|xl}v((a>maI38I`OY{1P&G+tMphIXO044;LQ2Q7G6mLP93GKq5^{1i($-}H&<V`Pwb0H_b(tj?hs8Mk{xoY00X`5zrMKy0o#G)Yx(I;Td-bmt<_pcfSG;lXbNIRs1)t*8cv^J=4@YS6S}Oqe$OxoGe#1xeowj))?_KWRvU#Q{YMy#pOYj<^DQdO@<1!60n*4In;)2(~fmg8agu9AGkk`ikO9c(9n(0L!a|2m5}=o5n}o@EjEK-B3MrAkpF01YyW&o4~$$8xDp5fm$gIN|zm%06B7JCJVs%t@xJ0V_C-yh2s1o9MoxwthnT!j<Z3J%`M6d=y34Z#5Fz{m=OvRW$b520c>d<$Vb0z@b&cou<h4Qo$iA-0bYzf$Q*b|1uC-&Cb$;Z_$(`*0Sp(T3hqWlV1TU1*b*vJ+^l@FXwidpunmKZ;>NoJOX^O-8du%<9V!#-j3b&&Jd%;$<yi-TpmyT^O_avda==vN_=6l-Vqz-z_(HbJQ0O$akpt)z_%3a%*w@itWGUgvurNuv5*jmz8jN-gK0`sM$88HQ+aC;F$|*ZBFSA~(dGM_Zoqb=IkQGl!hoUejC)AAtQfRq4he-I{(~zd(ZeY)%b+Jb!Fg>ePPXe|~bdsrjHJL--DyX_`R)c){O+4aA=OG!)rIhDchjKYU;7w-JXLee$<f}DM`sXN}W|E8Bc91~f-v5|@grWnO7meWTW_d%x-j@sh@?K;B&4M2VGnYCafesf5U{!sE^U%|?&X2_Zu0Z6Hg9}Uu))^(G9@Q%~MpP>tqyru){a?egH<ro(27<RSl<P}SCb=tVH#yx{%FN->n$mgkVFav3HJwxGH*(R9xY$@l@O>nUy;v3qL-CW6wqHm*#detii?=5tS}Re%+P`AAC9P~F2{r@QV)qs}%e=YAp*C|P>JCXuY*3m{?mEY=#Fj5`ge~E)qOM1BYD`I6OnR!uPYiiyRKJcYqmhAMJe0q)zw6;q4Q?{B`sl`G6<EM3K15M3?u>OHFevL+LCP8v-}`-X*qq*K&22P9U(o&xMtX#@G+()%J9E!NFp|GRXf)2u&apgwEl42~a}jjDBmQhOx{Mx;>EX@scawpNg0(phE7qb|b|iw@!S+xkB>$ydhf(zqERH$(N6P5F^UQn&oXUW+m}|OpH4VAHd?bt&z(X+oVih}{ATDt_#Y9S%m=-d|uV%9-d0*b)A*I?DgjE2J+V5fB`*hfH;r1ySX^iH=OBR#8fGmEO8uM;ZJ**t}a)pAtoAw0(aP2S^^(n4k?4*#`YGLyjxOyB7JAQj+6o19SKo>K2atGBfopWX=A;~{_to-gX17GYUR>RRQ9Z1jlwH2(Bxfk0dCLttEVycaaEpRidf$I%1mt_GeLBfgb)E&-_*N9HAw#<5_g_dsjL74FlG|j~}qy;4DRd>|JG@zi0;iuj2?~Ic%DFmrRwAiDO$>5T~lkb5rFeVUAN|AqT@TxG7)-KVTh_3}<Pp~#zb3%JF&q{!f_RMSRpCuYOT5Ky3Cxw`8Y3HH6F14mJck4q2yygLMKt6lmlbHB9JseA85!4<RLUf(9s_Jhcb#wAnMYuycn#T2a>nRB!6m>^fk>sO^vC<SsG+3U2TOqEE_r6LN>L_=pDr_L?0PiyhIW;3Ye>)7FIYQCe%%ceg0FY8txSl&|-Fi1ASw!iK%T`_R*nYBJfhDBIN&)CZ&e(%2$lOVNresP1zI<2%Mj=+TFS-ahZJ=M~>>ShR82g?~EjX}ficSkApVn;`TjU(mRrVjgd~408tG=$&0{F;LjW3toq4rEBJsbg6aKP>>rmg81iuPmCpih>1szd*(Au2$XxOtDN#X_TdK0z>!I>3S`Y&8jpdIw3FQese_J{zY_l5avpLjd}awz-2`)ZPHTL%HhhX6+|otLIRql|iiMH6~UtRY*2+2#Hk{<ckBymLXBzN5`Gp6$!%2RYfLiBB3ZkfU|aBJd7BITxZ)jlV(gF$&Xz=H=8S)Wy>-G9|o?LTqK?JL-Uc<D|Pqi@g*e#2&agbQ6@m~HQfvY>z+%Nnecyw>4k8%FoJq~A?YDut#NF2ShL?6rPH_g{&!|n@(uS`7?GsNmUENUtKQ6hV4BfL-t$DZ2-l6Yc#zHGK*}f4&BSCWJbFIOY6#KX{x3Tgb6o^J$ha><6+v$Sx<4mmh&{NB63o!n6%S|y4WUacQpZ4>g^VprcL;^hUiu#J<?NUI5mQu&fXTVG>8<0f2obbpQHc1Y`p@+leIjqW%qET)$P!y)WQ)v40~NsvD`+~YXgs8*qoxREeEQvlXP3BsEl4e9CPe6lkqvpP+Wi`DYmBnNXNXa4cf<Y8zx=;nttJAvrk%Jj>Wo^D=QKQ$%K*Z$rt*rlurQ}aYP`Ue|7k}A55g(!gKDeb{3vD?WWjo60(YwEibWXki#%1c5SO{RQvk=;g$DNGQB;UcxMC2jQw}@GBPQNX75VS^$|$#~mBqRt>@1Z%3>_weKJ}P9rkT=%k+G!R8HC+1w`BOzC0zA?>9$|ThgmqPbYx``zbEF86J4!HA`>Lba!7(AY{<HAFCk#y70<A^c_#-PNM*b?pj%KnX<rybPX9-UDqRq5xIV@(rCb&`d5X-wK5>m8*@D6Rvol|{Ib<u`3vF!15MmC~cUeJz5K&JX&!KZ5o<C>PxkG5kkl#yg0-A*!6{7E|=Pn3cVEtGCi?NCR2_;V|gbc;46w5n>3O!KUCY1lszRF-02t~@mWu-D;AtIWYYL%qw%IAGlLp1qEmQo;b`aOIW98{@L2<df=4Z7xozjrUsJ98$@fZA;J%iAN+uh5y_Rfz;6-{8mML;|_VtMvbX-WE+md%<na=QaRHe$l51?6p}*5TWb98DpB1E7ojjg$rP3C4+tu0y>KHx(92dpTt)qkAkV^tID>skbd_BK>!e&UZp^W`opJV<4;b1oh8LdoLZV21Wh0~p9!*9h~NN)q6KNn2i^RH2y6G-d0{V6FNdkH3t3Y<ZM8Gr;OHOjP7w=W8oQZEpgIuv^4?gyJgM}W?<bl1a6<H@G)NtJL9E?;5%}RX%EPCS(P8k&CHe4ADDqZ1%hh-HtmmTu`BgTb-@FUEhTpk?khkkSWo_%5Y~}OUDx0^fusp8(rnhVI6=*DjQi}Q|nRIv#&KS8F@q6zL=8{xfA_@ruZuR2b-)0YrG)rq~@mNrX`lLj}s<=IC+Q=!p-QY1rC^uLE3#SAGUrQ#jfQjoFgYfl@+0KjZ1-Au=dhw=(d9R_$7pNRuk8b3KH=SQOxVQncgVqgR!!3CX?-aPwZeWv(xPfjZ^>9FSWuc?B?C)7hUWp=&SJIPl{WU{34iduesqfjhXOgoN-$)WqDld@<m>n|~4RtN>Tts!G3l1xPw+vp5@PxnHQoNMe*x?RzYOprTCq?H9ZAzw$ApSb&yeU~Rw!&eJ`e`T@l$qB+>h4^G!MrWnT&2K_0V#g`E8wDIwGR=n<db!bZJLJYf2B0ZD|5;e`;6r1D^vOrpAu-aM}r_j@Tau!D*r@Ozd`(QXNa0ReK&sL)}I50GBUFx1V?x6*;zO6pBWR{7XZNLZSI>y`#G=PmNoUFqmUBF-q!UPe>A#FoAK-iHTDZ2Z|B*Cv+EyK|3yvzuhnbN4skF9oCh0tJ5#n(s&6yvq|(G1p;}xnP{hlf32PbQYg(oZ@(46u3~%T6k10dn!7S}BgWATiIef~1u+_!;0x5Hfl_jfL7xvo)lz>%-feAy>`~G=MvHUuXQ7QY}Fi@`aWG?prkPjy835zOYWw2nd8`tit@ubE!J^-j_IXaMvLzqQzcLb0GX43>GMsKcv0U0E9+OR=vVp*P95fc4aM0d(`xE^8Kfs!#9HnA37Gd&;zJ+I{$fE8QPgYA@Zs+wqn&>7eU+n~%@z)BxogeWRS33@+9(}wIm$%)D@JBU;x)e<i}y_OwCt0jsOKa#-7Nwy5{vZ*puQkW(hU2vx3#gu_s$pIWM7!Ij#pvf#cw6(0S0K1gB9B=Y@{9(22<5>52Jhk~M&5_(}i2Zr#HE`kpmSY%Bdoabw#GthKXzL$CC5Uu-U<_E0OQ$;}m<ogp`ga%#jN;W`nrrM5IYi4!r4U_@Cg&=<rpq_Tl!#GAL8Pdc3}h&%nsB&{nyy^%LZ&iDO1)JwjijJn#N-hONv=VcnBSTKtJmX&UprFk+nWZgCP&pb<opHwzifEI&GHV<7ZUf6+?xWt*?xl_>-*x_SE{R^o!R~uFXXzeWLO0SXR^FCdt|oJYue}Q<24yN98nihSjAlkMH|TLCp4*k<{daKwc{cV$B-mIrJthk29V1zN-3V`pe7v69@|E-H%-3D@`72!;Miw{!yNxOop$|{$e31qn`}O&oF5j4#zA<)@*b>hA!uN(uUbpI=m$^HQjLxAQ$7lVfAA`Cl2LY!#v0}mzkSl{TQ(CZhglPqV7sJ(#J-eVo7S|0BpDtFHo|KeAVvYHzLl-nw%&&sN`@y5T$8huXuXxi7H1lrINymJr=Hd-#&SnY4%p8ycT3N$LYP!Nlv!_rvL*6SylNLhXwLgbTTF^hHG>m$Fa5*VcDip9{1xZ+Ipz;Y0mxw;Jhp}-NNcE>H6U<zr+6g!Z5+nl0JOUO)hndQXik`hfvf$z?86eJHEAZS=3f#GU_;E+Z@0cYt93mCti&g!)*9Tb?;5*z6xK@-v6|ra8?VZbARRd-QipcbA4=zmovWEQnuHU_7J((RRm<~PM|KzOOR+;5`LFrc@q%c}GG>%Z6?CyamBrPU6cYgU49YWI<v|mgaOVCb(e6kvapQeV63BuWk4)P~<3T`5G5<CM#JvfGx<UM!|EgIiufKu}ynj3R@Tpv#o-@KLai7|mAAzR*S>p)3d_=k`?&8mWL~37o0rqEg-^)!jA^y&^B7DX`gj{gU6u)PN<WT`PteUJlE#*lI3%Oc`)o&O8Ez^emfD=~S##EYp`qJ)UuK$d#6f}tTbCGBqq!&H*(iwcJOAo32tghPEAoaK@;qcdPQH|ak={KL3QIiVfQ0EMr=jDOrfsKjYfR`)$-YAhZt$AauI?Iwi`AobTtKQLYk0r@}Z%utGL1^R-;l1$+J1CgMOg7%k<cEvSm<-5JIsg7^PM@0m+(omp<q{KcoHNHa?pz92aL(a$wy%%^N+LQ^%^P_Z#(`(Es2x3jpe~OxdO#48DNwu_Eiv5!oZ+Mxxiq8qTIFhsYFCJ-VRV4`ORT?G06=*H7iEI$_F&M!gk!rVDfE4P;gCtD@Sr_#-tXo8o$1j(vpmM|6>)Lsc}UuA(uxBHJIgdvaR(0nJ8~88D7OU3k)*usVQ}KFwqzaz&oSz?>B1pHr8eS|nrnJ>1)8~HW5_?>-J}!%NHCQuvHum-@|;yp2Z)I~Nu&R3VJcCv#zJ51?O1%c21ju`y1)&^OX(@C>AY9Qj9fQLEs(qUbd4+5!=`Fm{mLe*!jj3<awN7e-ie%%Rz!M5OeL%o6Ma!g8?rfK6!%B-1Sc21wK2uuzoVeR5{>Z?lw0!=YbE%!^-^`q(<Q0Un>%6g$}&?QT=luaB?z>Gd&C7Fp&^$(@*9QRkkoO5@$WJvUUN8B-CYQgEh7Z13Wmv2PB1QXFNsrE2~5K=se!Uc*0@i^!8VzUXJ-b=@ZDVfnaJ*5Tg}zkY#m$4lonjO_H_47)Im)Q)Texkl*>r%p%JD(e<}p8Gx7*k$BW~JwKNW1K@JR0j>T3QZ2;i9s44%2Oa`3_Oop;26u^L%ng98k#<jHoXEjUaM(-^165OFRN*dx9O!sT=Jg{QeyTJUiW`bO)0~Mdbw5x-*GqUQ~N{17baPS5wU;^YoDcFtpLKAw6u&CsLP|^xH<`>RNU{wqGijjE|sLD%E#B2%w_hy6XK-4l~<6j|U>~2OSp?2|j55c~DxD1z>@8C1;Zw2J1AP2F4vJINtvsIu*_g1OxVl1`!G(@Bwi?bVTD^*a&uY%oP7Ya_4RY~WuYWI#{c=4wbw@Dn3VdCME{H5oyz%2@4rFsk!FT-FGrj>E8__kb}AT?E_J3e_jDb2#Dl+{ADl#Y&mCS*-X<3Siq_F+}OEqBM18hg6K2C1<-j@LcWtv%P;l#ptc8t>eL?NgCdYn;bd3|Qlv9w%+On8b2Ywe6)zcaRE*S5Z|Do`)*P^+5#gN&~5xRcv26tXRmf%tBmqXL;m`Khsq-emf74-dyr8-%VXObE42u#opQ~*2#@0E>PbJQZd}mzC<VeVbVg{viu=8U!i?vt&{+2*%zhAuq9wBU$Zb}pNR)Z=a=h=)LSiRnk<Wc9W>eFmy9!JZvl?P<d71KGQ$C6w;|@>Fsu#+@}*Yg@-k~3NwZ2&p<I!C>_@Wo#h}lV3h)jXdXg}D_jxFXCzd-@54RO~p-18J(SyEw+NEiFC&bjgbBT~cA-<65czqqA1w9$B2mv;)bwHKI4d+_~(8UO(3TabP65uGU&(+4XoZct7If*Mci!TR~sU`X@<o9*R^Jg%Mcvj7feekwapH89Q?BgT&ghp~*A>)W0Ndt#+{nD#rmNvm>;W*oLjvZ(fZF#DV<|Kd(-gFD*IzWhEh%F6|ZIkOQPmA!(K=ekH$dC<kQlX*tDH((Xf>C^4646m|1YF}7ijoDo0Iz$FA2_d&!8ckHH5k>fbU9M1nk7<E>h&2|hG0kzJ8J8;-c~7)hqbZ*?MR6Pa-4uo#I+wMP^NRbS*9DHyk_kDV2@TZu(vS?y=#K5r(GUq7=}>KSg=;t?LB0&s-&?7KMoXKAoNVxhl`bHZ%FP^{A9cHY|r0O?^3vqzfp1a58>Lv;Ll<G7GDDZKS{NjLAwoA`A;@o+`yO!1ow6-f7ec697a|EjyE<31;+v71P@VG^zjgb9~gNGip#_T^)eT0MZUChWb2#gf=Q&m58BJ?1AA52&VG?3XCio_o7a&FB!{-$E~O7^8NUVh<CaJwERh$W$IBQL!TnjaZ~sy2_n<MrDFHWLLO4G>{PyOThSl0XSpKT$J3W9wRPJ+DMg;|(IlIg{z(?jI$xV;=9raCfNA!~RON)z^7#iXqI0=$|n8heIsVdJ<V~mkLN4-&2M_OL!jXpARvnktx)St~pbM(BtQ&C6RTwBGys(nk4iAgtlC=p(#NdsIQga;k)vo9)IdQ)zzenVlYd<K#)AGu!4M}QjGo*fDx$>zq!0;viEuCOkC#T(4MwO?x5=Y^x_<wXP&juVQMxLK9ah#HInSH(<QOGm!?t%478;fCm2P8ifE6O6+^(I|ncg-`x{AbMB;OwyD0yCPRlBMq(FHQVWnLq-~5{exZHvSLQ9eiv=@{0ai3mjeDQNFB<YfkKw)dt$`p*D#xh&*cwSNcA*p;&Qqs^!iWV?$GFFk^0+WYvMPYVgdiWl&{*6nm|`A)9GUf6krYqY-{bD&4CusL#vNA*t3UD*ISNdJFk#&Is4dMm{;&mq;$LQ*>^E|g+bT>)%lW{<sPF=x;)Dm6CwnAqei@u0Z7<G7WBY+Ut-lb)KpVKKVgj2OpO2CXi<r92{Q<ABe?AX<F}DhbS@z-j38XvWP97gVTdbG5JkIS>R8BXZjFLZj^#KnBex3fF?Q1Rf}3kTo26a5Pb7hIOlp)<NUqTlnq!6I{_KUj+As!%rKb6>H2e4k25BVU8#=0M&$zMY-Yeyxolv#y4_!cXluKZxoQukJm2&DiYi$>lIR=^NQU)+&QI<I6(39?aQzALDA7oT$JWg`@9}FX!fL2`Lik@g&GLE3R+qw4kQcP-MHHhjspS59<NKNLUSM7Su1kHwFZPydt%8&S7xrb^IX>95GLYUx9Jsd*GhauUv<#8bWn|A@D5|!SO78ZJ>F{~q9CqZsi2c7Q%1!KQ;Lq^)OcnWe@b5M1<lL6<>&DT?LN6Ax_y?OH{mw^cek^uUdP+lc^k>GQFs;oG4ZV090yy;@0F`L33X4Nc=dT!48D5lyrtMH*Q<zND~X3ekSuhmqlRx)%6e5q~ON+-O!B$8<2ML(4(@Z86=SzhCaA#rraTjJkv#x`EXsBXiQ7hFhU-azU3nU@{C&(u-x8bZ&nfGF9}<OppBrdV<x$HmpM^TGug^4_O<AZqMc+>&D-I#4WMc^1?3WcidIhf2y<RZRuwfEvi>WV(E|EVtr@6*NaqwJ6j)nN8UIWV)wjAw{B(SAa_R^sE2B091CibX%o$?iql6E#H_VuL+!=*i`gW8XO5)qQ^1#2Ia1lkYVSnzzJMx!E)h;4!xYeT_5#3156c+<kMrkF)ChU#+Q157fWWcsx-D2hZ*Im$`oye;H5_eo=??|%<dBq7%Iwx^AriufNj$r-YGNN>pP^F%I(G>-lFbFh{!6hym)s+8p>)SiLyxP$mY04mm||pif-ng>wrYpqk3uX5g5MU41U^8Dz~^$l_(z)hSOm}|0_4*;jL^as&@&Xd3*-y_v}1mB6DE7>E+#m0*`ALdzyllE(Si#Bb-G{PJ$7>a*|N*a))g;!3OqbryHWtd4Y3v6o-9hWWizuWRz!o8r{vg1LYcUs-h%5L6$907K2<304Y2nwY1x#ghY<|zgXjC{bJ{t*vpugpgkKM!KBA^%7_UVVgNQkgzf0gap~O^ctf4UBHLH_kN>*&3eynou<PqC*{?aD^oBS{9v_>B+iFNXnk>f}(QWTsQ((OUiYSnQ+$QuCpccqmvCY!oF$k%7@!!mEx)F5-iD|yeb*OP&uBM*rFxDe|XpmT|q#FnUVFzXLb0`XHox<QB?LEL%Np$$UkRb;fnh=J=bf9|+v|I3X)-?$Q;eY4R6xi!^&HxD~bmPVz&>nIFghS8;N*>gkNnaIRf?%_AE|t;`RXKrPZ3C)rosoRe_q%fHpIOLSFIxNn$?o#$?Sroiu}K9gG&8h$pqXxGXN=p_r2`qme|Nv$*GtrOhSf()PaEw%$j}IK(?+bE^?{l0C$-ijptPvyUL3?J6%d}LO>d7+T&T9})aWx{A1k`*eY4&p%we`=sIY6_38#b>=Nkh<4}D<%8proAbBk}+knIs$f2$M*4KHfM()~jx__RQTNybTg`@x^HgM-rrzMcw6ayZ0Z;RsmIKaMv0ZzOcZ6MI^8zRqvUhsNby#f8(}fS+?8$;XQvbUmtY$lx9R0A-=59t@%zieL-Y(M0K=#GQ6QneRXxrm%|e6wQ%BRj@$+)D?Z@S{O|IngDY279qs3fBuAFrCCGCDmZ39yyrZ`(n_KMHb(^w+~-;_@R+~;1hu(Ome_MYP*;V#v}@khU&kQXlA{9N5A|>_bz73V+=SGx(1GOPG|!U)cHtGzhsh=+w5vzw>xxn;{3}-s;H{^SjtCZP3d)yJN9`VEUFI)hg4KF}LV*eVs0$px^hzRG#xmVpN0M<aFA2<`BloM00Na@=cXG!m2AV8@GjBw7WcdqYd3KM+kEo%Ky6`;a-T^d_p=)(_bFLn2NGCdlWJS~JQ_M^c>R+6^{$;uNf>92}l@Q&%F8IggE^j1q$-VmXeRFA399JcWA{~e9upDv7S(&?9FkcEU56lcCbWD5-clNMVK%K;_B;X}{VY-mMRNdZm#ORK{%A<~q{&h>1ZbFhS5ga*LvzSl_AuJ)<jWFNVS@6mxB=j?!8?zC#Q#R@Z8R1v}nG=}X6?AN3t-y^69SBfoK%9<bu=93^h|@wtwHUJ3)@!bl7gO_Uwmb+mna;yN`R@>cF2x1nsZ@mwZ^F$VowwaHtlwG5_z4K@d3>v(r>tnQ54sYEtmE^J{uVCWP@V3MP3UJz?ZeE(bmek$Ega~X@PoNGX@4zM{^Qt04deTcnTAPk0^rSu$AD<oRu%70WSamd+;JKVa642cFrWO|Z2v?pnT23mSssyUJpQ4Yi_)ZqQxfs0`ZlTg?6_MzLpXp=rL5@288Ep>;mUgIfm8;l09;;Ga~)iW_h42(B%=Ie4LX`usEdc4>cW*}Tb#FEo4BZ9<Z4uw9@q1RU_?a0(LlzJoXs-UiS?G$Ejw|WmK<GGVlf_na~rQz#bXS|G{cT%rA)lyeaS}Xun}0z;fh5tcnKflmY!I+2TubWAjE@}eLxq5OK0f9O*L}MUBCIVz<JXBl?Qb_DNdch!<kfF6lvzMJgQndOq@I7j#OQM&Ic<60yias$vQikcC1LGNI_*q?vd1bCYv6pIm2c*LdPGw{Jd@z_m@7`f7q*7vc$$Q=QNh&yt7x-o=QF~N)kfC9rN0_X8dAE!XRoLw>eVkB*9;hqhkhrt0>&Y(=XM_fgUiX4#m+)#yw40TiWE{Op`b>X4!pnnWnEB{cE)htBt>;nM=lUwN-~Zv|90)F68XsFu`SxY&HF@zhoF^tX>-xYGsG)J{5(+fB~RdfL;~35$GaZle7wy{I*<*X#fjAAK7jX(r#hwGxY|c0K?YN*d~LTTS%Sq<~uPl@tpi-X|6|J4AgsZRTgaEfef<|2O{XM+RQl7R6$5BUCcIJd`1S~m<|CCv@|T}2IP?ewF#U}&}ok}ls*|RXdz#nOGo~y3-7%ZSWDqVMxDMRzbEgP@`1cP_t6%~lHc5ksV%e<2)j<~7$}PlATiqBVDXg})JZjIV-$W9Izihg*jPx-F2Mz2<K@nbPvqe?5@dA;dZJo3TQ7FclqI$qxkjH+_XnYDrlpfUW*+nLobnF336yUcdrl)F*T#byJuyt;X27;>EyE0!nK2S8#acRI(ebZz*~*IqQ|bZP+yC4@<;K=G`~3cMe5kb`vh%}Z#sQ{UQc5VA&Y$cQPORW7)9wlsRgPPKh4v{b=d}DgL*bva>val4#(WTX73dlVU_8<}dL@+tt(}04DoH|bF}>6V7a8LD!yz4ouwz-l92R=hL|UwSMB$_1;p`N|6)(Bq%hbX{y8j{R6=TWs3yw8kLnzPfvOC#8eK}xR%jGHu%cnzJhduzqTNIl_pz#kL6qZGJ9e+df{Kj<G+0Fo&45@~%LtDGg`&H&kCNuBoAMM5SsqsclgE~b+5ell}6rT9zff3!lr2J)x3wO>(x%x#a<s@AFo23D4OP7y-eN6uzjz6IFoxs7j16UlA)xMMpLT@e-ykV9dA^~y+yQ!-IYH(;;h@j-?fd%xFQXtGTitCPWj)i$QGrJ=gkFUUy1q+)P-;n!FLkDm>*dXz%x{yM=f31N8ur<Mu-~8pj9r6!0kYcjKR@(lLOo3>o#+qWl*bgEU7u^_l>{!aJZ&nCFC_xH4-WQ3PVxkHbD!jJjb+_>#f`RJr>M4_t<(>l6tCK}m0&V-^s}ddQzzrDNt&7(NJt8v%tDSR(5_HkOVQ`;0o3Kl;iqoz4&QhKEb6Sa3D{!%kAlT=^khxg2W$cv*VLU{ieL~W?1tBFV9XU~#ZI_*r0)sg%VZy#M27i5Z`p;I-wpyekX({u|2<J)iO(5&{Pu<t3^*C5=+=3F263iLJm;56iHstvTkn~GU5duj#T|7Dw0)Fy<sKgl!ptL+WQFLNvqoLU_vX)e;2eF0G;s6{<1|{yV5bW-(Rsq2C_-()7zwbjWZq!G@-mC^TK6cQUvP)>4nLW1ODEVD*Sy}_vZ2Bp5aSSCbneg9F_axra^Tv-)1u49(D7kO$oKNnUV3P%(9vkfvQ^-#V=0*j{x&`AQ<ZO+vPWP@O3J6CGA^!Ma>l{`ETt^W4tpUro7BwuR!x0G-9NY<njJq{RmP;B>J8|(-IM4Q=xy-AibK=Jda1?Qb%MxSloM_d9W09lUHlAJ^xM}C4F&l1n&08Q*4#WX-m6!m~NZQMU`D{(C887;<`1v;{xrP_J9}n@eVudkq`su#kkm2#%^v7$$1INu{4S}E{3)-uJwzMW$<MWAkZ+b!OXf~Q*<R8ft#l)NhcIvg9r+yz~)upKY*B7$!`OaZdC~P`=gB@NYj5d9Mf%2M#{RhbDz>TrMnQ~-m?e4{@lDdkHuBx|^<9WzLe3goe3LZ6J%&;K~FH&!a6rcrLKH=uqG)v=f>XK7{ogxEYQmVO7>SFJ9l@Ebs3)fkqT}8suG_YKkJ?F4777R={R=w;|J)Ryzm?kOpbWkk{bGbeWCF=$nIu{AY?)XKI1@tTvxD*#19Y|DfFRV|&%&-D}9vE1nO)Nez{Q*jgZ_e#=pl}7ncIgc3+I3AwSiAT3`l($6qRMGE;*r8{^DUFSu1i2*y@-OH-O7EqR1U%B!0pde*mxu$j2CyW55vY9>-LW8Ct8aWb#x2df3BYB**4;2!zVYlm%6Fg4AHi(e^jxNdV~*$haVdN*{Z{zuHQOt1qEmoT_j5&ct$sbO$2-%CVeSb`;f-#Pb@FWEhac|7WzNB?+v@m0}`lP5l`RX_7)53$Yi5n6#!Vrq+4KW**1+d!U{&lbs{Ts0f|^(kIT;Q(C!`p5+lT_GrO#dNe9M#E5_8OLEypJa^(qrW7Erhb2$PXUiwV*+Ben63cz)t1e`9jjb%X`TZ-jV{32cgLJ>o^0b{#Sgk@XgSYlp^kuxT;L<^t>xRJ}GykaN9vAFZH=*D?u;QsI*W352aqI4PFRjF+g$&tP&Ctu-u=*&w!aDfYgp^P4U7iYTeOS_;GkQb=BJ1jVCf1aJUeRP>>p5;)nnOCzy)13)0?uI!XPI<lF)zn;e!uP=|r}+IdfxKSCgGM~nDypsb3Q4t!FvxQOI?GxUeI*guLo@4SK5~!#hn=)dna6FpN%IKd`YXzRV&7W1>AQ71NE726GV|h_c>u{w_&fgrO8L638cL-J@dypDlZu-HVE`*W>s?`e`OAN6s-|u1kmvRU#J9{Hyn}nF_Ptp=#VDdMBmqYEeWXg`XX;@E*7wS7WLDQ7j)&_v!lLsEp(0L<7!pMlYJT>M^hHb-%HWH;@uPO+jR;8Xj?SNnDAhSHT5V#G%(i}3kit!`pwT*Z`;nU%N4ELT{ui44T3}6~WD47=QRQUcIl0uHh!Wx?4so0WH)|N*E&3gL?(T2@s^ARW$vu`B4ji?asT}6Vl<tjDC`F*dz=;b(p9z7<Z|_$JtQsiGSqh~2hfP<eMRW=<*i&*hnIJx@({U;|%?lM3pIV?@Zw#7u%)+QzL?ID*v%I~Rb6jbMOw1mT4B05W$UFhzFwKymMo|97ea^hJeRP=%4xjwVvfSCyEi=qFvR3`#?IP~KcPFUs+cb)X-sZwoj9BF~AhDAH!y=a2r2(&y#9Qh=*NM8OVyZlJoHeyE6gnj#a&ju!lk1F3xbb<P5ZASL5Ly^PNBeUS9bU&@99UPMN2kCdHUl89gPhs>tUqNi)ob2X`Y}VaJ)7xsVMLU)Fh`0fSUF}+YS)u7o4jz$ED#ccnlcOPFZEUrQ8mP!EQ};|ardtTiQ_`3r54y`URkvhI)?4+f@#CqFJK-v5#;ejxZ6`MT;7oi!9f;*@tu?LD^dZm(3tc`ca(~itY5pJj6P_rU($~`$y$L8v}rpSL@VI%JapRiwH6OGNdyE;V|i6ap15Q^Ld=U*q>$5iF(e^l383rS_?8YrTTTQ)3KTnd$W+p89v!*5;X(soy~Cr_fz;O^kc42)Bz^tDzLsPjm{64?_^xjcUEnOVGJ`QfSU&H-R$0fQt_^3&od60;vBa&*f7U66FIN^)%Sg>J^%I}z>C?!Xa~Rx+;IP^WXQXqIbCU;aO22NvuLYu!u+ZqAv*~iLg!wyA@;U7T-!<USY543e&4PL>f(nJyD7``u5jx2u7BswsY|VosHm<TV$-!F4F7TL?tQj>LHCI5^2%Otz#uuJN2Xa%*G+V$TzMKQ`MGzEJloSkgNad3XDF3toa%U6oX;2c_TJX2gjdY$Y>h8!ECGUKf!lm7C(0SA4gZ{+e7CR;eV_dKWqpe1|bBu{n4{5cu-J20{fzAL=FAGHmiWWfKmR&4>{DHW$@#v1HN?bdrC<z|lyAfeCOxSiYKi*Mh$sm)g&|rC2S3yTW6K%vIba{1ms@uYJWK?&*-fL_X(%1UA5Ra99p($S5bm57j2_5uPJ)YiFCT<X=b$35qZ==PmG}SA=4$<9*>S5?r7KD(0rh^taB28~i<9~{!oR^qgPe7=;z`G!ZfIS0VtwUp%V<1VJj_%O{mO7j+wcawjX{bE6ZVJhA=QGkhHY8C|IKEra0RhOTqa-1hb_(pi6cM=b>-m%;W{bsfbYJSY7Zmk&0s<ATxVb`x`g#je%R<DEg4ORl-Ui_Dtj6=wO(M}fLzrU?kc?6B%IsD-s}NEecapGo3ejTxs{8R24K!A{$mi;aGY|NQ?`v2;n%@VSP%MpT@ejAk#*q!EMu{l%Rg_{FU%WrfrGe%yNcl0c9h;kM7=hOTZbhAA^a(&QMOqdXDZngrgq$R*Zjv%Ga-C94f4UII?-r<2aV;G%6{MSiwZ`d_1<^2(un0$RYiX@7$^VqF4{EXmC;Os^thCdfW%|EvT@7UkHAt}@1!icnR5!Y15svk&@5nhHRALsz11LTC>#UOyPPaQss0qAVs){~js%e9swFMh#y}E->$G4-afgr`5|1}17*H}+_euvI<W8Ih?5-zzQZ&x$>S&{pg1GU?P1-O?T>)GhsbUcNE^H^$8PRgh%GW97`!j{NFc<vNSm1<&wMa3HXAXQ|+nOL2H-r-?~R|uCOskXwAFUj_m=g*<*Z7_;kF4IZ?;xalA5dEZ$<ApvaUN}k6G<YXmLwl-VCZr^sPKn+=o$k8TkV9bwz)qKMYco6nCYdo_8y-yvS^KV0t*8(mTe@fxW@R{^?%|fh$%VtX6=zuIjHfBm6fHaK!~>`jXX@{GKAh5f6R`eNucVUs+YkYJJ(ELx!o*DkfcW7#l|LUNhl$n8gP|JH>&L{lS_YR2CdV$;gh9ZzcIZFaI9?<ai%LlCbXdx>6=I7c%d4OIFKDIA#^DyiCmi5V<53ufW{cGR3venGY;lOeQ}n#aA@<fp%&Aau@Em7!O)%Y-UB!^lWGo*QThGiAyWsOB?LXgum*v`7VFZU#iGh9~5QyN7Brr-7g99Ica<N0j#o7WGu_;^gD7uS$2MND_5Th3M{mH~bYk;_v6+C=hwGV2s?aEyVL`~)tlQtu!N>L>tgFj9Ir6QmLv73B!+Xa0bMVHKi`7N`HF_<<|*Vq<MoNR9$%Tgkr6@;ks3%2g3uRaqp7Z3C-k4ZoUi}~l_0%d*i?;}Rp=4S#1MX^4A(<wP~0RsDbdh^Gbk9K!L>BESrQ+#cqP$!ikKdh5s61bIzmAf#g+zo*6qIUsA*c7$u4@?FI22a*A7JzhG3|TnfhXS<}>;T3QsV*fB4nG|YO)X1ADLhy@)=X*wI+mauLEx0A4KU0w!<-{b@UNuNNqn@_$FiquV?Zrvt6ywE``W-a&oF1}JKtSdesuL!WNBq@uJo3Ph^&_)gBfN*48Onur2)YK*uI8ZF2uS3-}H$9<}^VF!~{lni7ZoLc~A2UI2A~uInq^qe^&hd7()Xsx&bu9sGZ1@1%?i%i#ua?bod=3Ae=R`Z@pA1Wej1wK4C^RuZCP^$4T1Q2Tp$wA!a2R%26Zk+8#-fv=}RdLY=(hbqezBT<voK3(Bx!>hujr#g{gMx%+nCn7cFB72HSmUJ!#pj01%(FAo6YNs7b0S*MticFqtehGbf6XD*RRJdt~TO2V{Sub0bVM8U2pezsU+4AOn8$BZ+rFQN!u{yBo+{p(}5cGqdOm45X1GAR4UFY>a?^Pgq^xA!_7!8^jRQpp7?ZF(~WCL^)>oCUH1Zi?|37VFfqJsg0cg5gf21x`f04cGFo>#e2JJ<%Muv79otP;Y5T!9v^r_dM_G%N5vmtqrI8;RO#JmqaHyd<t2WhaO)*nYgwCzSXPTW3L@`Z8J#k!<@Ba9sjY1!Vjd@zYs-qATnEQv3<`)7Ed0(P65ze*OzAFt^QctvmUaAo>kmYn?q~-Lx^vn83@mOeE1Q%F=Sn@kpvS+6m+^~AP6KNNC5v=P>K#iOdvq`Y4r<;!x?)7p7l(lkETqqWN<INZ_4&&&oS$lFY#8aCDp!ie(z`d`hG5H-1pux``aoG47`HwWbMIv-r7y<HFll!xN)8*8+Cr_m9$>%igmm@w)5nf-{mQHz3P*PIZl<YYfpmv`sKPh&X&sePFiBOwp#CS%=$&%qbsiWUi|o@rQZ@&OCRR+MXh=8$J&n9c{<Pi=z;e;{|V~HE3JOvV&-Z)YVmLa{av?H?7jKZ5y9HNr>kdm#B^2#U9J9JqkHbHpXSZqus37s?R&<*JvxSG-uBGaP7Z5tB7~`3ztW9<erKIvET<|@gRT=#u8y`mIV^uBd&TG;w>QS<u5{Bny0(Kmy3&tYQ?0UZMFK0^fO2QtGM+wlWTuHum+db{>q^SDrOaNgTeOnJ!NQ3=adA-jT+_5UsNi^_yA914bN+HL>7JKdmnKYn6n_-)JGCRMVmhT~y|Uo=D*btp{CO{nn#oy6(L;<ZM#HM(EBB79xnbEI%{SjLE}ZtSSu$uD0Iau+oh&Z$75c$BzOLxBefn(0u)N$^u;?W0tE6;`F(v?%ww$HX#$NBGP0Tknv$x#E#GS9V`S8RLPcjO1tH0&IE%W*q?<&OCay}VTo0Hm{$g&ah{H2t8BX>;A65JX`-pz#=s@7^YTV}JAG|diI)QELssvn)wykDFk;eulNn-&X)b;F7tX><?4=&HzV&Zbtq!ULSqHp=PtuHwh9(RXei#rUnZSNc^lh6XGVL)**<P&e1wFE^-NXWkoXt7db1242oa&A?%x(rEH+_*(z(vfU!Teld&e=3r3$ye10eAdrZO36^rTRv55O4)UD3<E&lE+V1-lLowE54a2s@tciEPr)AO?;KIqZ4rIMr6h_EUQ0wmDdhYbCZXN54qq~{A2Sw<2*n0Z0(|eL(LyOfi;y$v!OoUO0a3_i=-w#nXX9$LfB)T$Sil0AQL@lh<nsy}mj}IXSe{qK}wNntXFo5C)iWVp+A|%OJ8I%#TlI+F(*H*sTD32m7)i&XRMuvm)OfLWcz=2^qgB$yI4H__)QF;&-d;z^(HxLCCJ)_n&o{8W*ZxiF>G?wFy#IKt60##ttvJ*2L6WGp8icN8s_xN7g{oAJ*TS~J?zKlfpF&4CwbM4%l?axb7Rw?mnQn(vaHn4C?<C2rhb9b}zvC;(NE|<#`U)^*QB~g>CB-18YFgZ23<}Ht!dsNAfS8x)LgSHn5+FVR?mdp~L4qB#zOtGiKUulBtQSkW_2qX?VB(A_e5J)~H4H#Te=b+I27Z@0rJO8D7j+GmegSN?a%`-=skmr^_LNX!(+MtQSyFsG>UgL8rRj6(bZk5WWqC%2ouS_9kYR{o|^ZQS}w*2homf5swnAvgGG?aE*_i0vIt^w8>y}KUWk>n%N=tLU*3i`Y<({0<f5XKNAr?<^s;B1igR*km(+b*O0K95+sIA8bc^Ht2<m}p(COc~qFWQx8P75!W}&Z_V?7L2oV#^`b6WNoih$Ff{QS63@q_i7Zg%;?3We2uZR*uHk!c_-hm&G~{#NFsnT&*qxFd+B5RUB^onVEMtx!XgXIs+KGhY5HNe*^^kzpV9A29?FY4@7C(C?T<>OcbCp~qx?ThC5uw(vh1t5zOA)pmvl!Z&)%8w&(Z&rYBu$U*%?<5`xOcn;pMKas8+smrfa((ts0!M3Qj1yxVT6R+gtzyn+~k>*or9!v;dPp02msN2*lxlFcuA`iJa&MStMGaU!V_QL4$~R*0MxFci|O}LH^u`1uf0!j}(TAt}$*%Ju&J5BT9G(XrHenjShlyQ!<O9<XAU|vamU`cf)U9b;rDx6DE6T)D%JoP|R}nt2?`&=3ZF*zZYw1IWghqtuiC%xq7fqBiQUXr2*`!k`4Iq!G)O`d^1>mTT;o@L_I=k<B2Mat_alATM!#!(y0BWGJ2zTvT_*Yl=RF_?_Q!P(Hi;ty7B8=sRpR#Yb;;>Lfi{p$V~$CjPl`l0m?Yf`fEN{N@2;BV41M<^?gAER18xRulF&M1>L;=yIw)@i`42w>$C;0D^nHoO@5wh5KA;YDoBOvG$fin-1$Q{Me1(kbgg`5u@YD+ypAQNll0GW50+wCtY9>Fs?bcSWkCa)dHHEsdFTiklp9YSn)k($<Cf*cMI6^2qVHLCMhH#^aWGr-Kp3Sf$yY211cF#PyYrg}miWv+N<E2pllm@@GnR*45D3Z7u#VYy&&MUuc8Q^*Z-h@%PW&Db@QMQ-2sekHp77OS+AguhYK{~wHJp+eHqWTSUhLxx;<pb*SXDvMfp83^H|_r^lh4jxXWMYy<>QNhj-W!oeW}GDE{%5C&64r7DVdv%-FZ++PscMbi6;yt=ag9ELCiZ<h7rX&qf9n*KqyYI1|a(IT_f_y16K*{a-{#R`e$;$Pevv(G|$-ecrfo|T#^g1SGT|KKSl##utd~+AUjU<<$V!$8_46m1%kXSr|}uVDvpJ412w1S#nmD6AGV4^Ly>A#6e039-2iQDa@`|x49Rb6QxS`@k^FKTIwg`-@xm?wmiAs_N4^(`{;J=gjBbKd?6$5nSDLXz{M*QCkTkSn)hY+fJMHOcdZGGwu(17ir3f$#%Ylv#$Z!93V*IfxJ3=09sV#6;*f;y<@L$64bdVRe{{C*T>nEcin{3N%Cf@3Ik_XbDp27RsZ)RwHyy97oL&mizrFM9blsWEX>zEtvsUXPzO5DnQTPG==l(SL-^=8;PiffaRq*%YDh|M-*G=z2Iqe#wjiJOJ<K0Dy5$~hc*1Oi0*`fnWq`;Y&ajq-rX{>UJqYFYs&)rmg+Cls-%9s%3I_`u49j(@*{eD7Xx?IavRj)Q4%2LLY4T@wQCB-j5}RF8H$rr|M6hGbLEWx3A+`{#rn+!7cyKZJ69Vx<=Mk2pvEV@yf2FbZB1P=gJVt`$?sWZcAc)rLg2_^XRxWH~FmBv;*n-0EUYCH7*LN?e}afHnwzTswef_rX33g-;>M(FJ#R`Y%uGju8uG-L6Df5nNJMQ{f{evHqF05hLfwMU9WQ3b;m$3&u`yj{k8|`5+`A-6ZRlJzWREo)Q4xH>6~KU+0P6f>=AO8?J2J$x@1Zx~sB!Dvd_}MmEQ|7~YDgyGB>@ic_TxMsV=l<~vR6Mty@8ATSrCHh~@??RMC)^aMiou&+jbm8fx8gPnSuyHBmXBfi^wg9V^{MFPtL%tht>++LF|v$ME|{vu&!a_vEfhVrR6GV>!^J~@oHu=GpOqznR1HIYRFdvSJEc4e*6>ikD%{=t&8LnYYhXiB05D5_A30=SzBTC&m|lrqsya%1+mRz30g7u1VpJC!q6*J{3MAt$786j3%s!*^q345-|eo#lJ-p3Wkgaj9N6<Kplm2I$AiPM-b#%_6>~oGN$Cz2r5q#m_f4cFZFw1fw~%&w(()@<dmeI1@*cC(Z-@D+Rf!V(?U97454qW;B(a-pt@><SsKE6eT3lg*LxMg@4FD`Z<|3v;`Xl<e^jbC@}|#_Cb3QqbJg%TNE&o5pxBhLsJ)z3V?B|d_?(qQf60{&BA99M%FY`hr#^P7*Z658ue8RLnF%Jj8~Zp+!E@{5-QbQ;Mr*U0r0&Yv%c!UF7M)~jkz;4f}LpTY#50wFhWtEWNv;gLv7canF1c@z8UE#7VNM-q|b&%ar4k_6H#I77e@q?YGRG#*PCi;V0G>$`Qha46njZ{0b&JAQK%L(3er3JS}+t&SZpfKP^t>=j&{c#1Mrf<AWf&at{{xiHJ)X=@-~R9O$h{0ZdhWCDHT$|1O}8n&{<VT#NzetnIq24%C`V{Iu-woJ_2Wa*|%!fB*rE6V09HSp|vcusw~I)TZJ~Q6Z_#9X9r%3dIf(#oVE<fbAF#pLFX54eng`I<7HVSBwo7NE1?(gVTZG|3C~^^sWL5M&`LNgN-GMmdItz>0Lq4#H_ugB!`!MO_;ee3?Czc)E&hRM1(`Q_)@|DyJW5B4SeF;_%B#;sRw6k(n9c{)teY8O9|lD&F<AT`ziN|pfZwv*w3y??iu{|X@YR1gYIx>ClD7n$4>*McIiv(KmIrq6j4#@PwIpa<nq$s-9_jawF*ts!R#|&?QVl8e#g9841@gHmmfgCAue)*`4pF<nfn47*2`-3lS%(u||6#yCfYSAKdL-r<<PDp~R7EcBQ%C@7U4Ni>%eLvpgl`*AbL7ov$n?YSg2V=Pme(e$=?IN`T!bPiP7@DCVCJ2rxd8a8k*rjUsuAeB+`-wd(=MSCu_<3bqATRNMNu#acpbC5XwoVRQTvj_vWDjRNEK{?s!3_q$)tE$>UARE2=YtjMV}7UixuT_*T_UQLI&w^tx`4o5fKt|^NW)<04!gF;JAWrH|cqyt;F11Q)W_S%`oL<XK|*YCl$sFU(VBAqVBaQNsZ?Hhr$JXk+X5GX=2-GFt!_GT-$|e2id0#6D#)34OBtZZX0$M_ZllAm)j0&vc&*RIlx|&sBH2k?LmS-0iAVsdrx7?4<(@Ih`AIKgjX&L<3F%V7HDT5iONEmRkiK<0F_*Ec3>jHUn%8BrY}AMcyg7@NdG5RLD#W}j1=_msc*8tCqV)PA1?~%o&jJ1K#>p{pDfXfaL^MC{NGP<0D-_1f48@!?E3IzB~r^uqHLMFzVZ)aNrYVAY0YNnuMhQ#E0ZHD(*T{l6ca(Wk{VE~YRB>Thk$VV1P8VXQ)5xbmAmU{J99?7h(bW<W8%g7sXYmTy|qqBpNVDsEP~VPfyiz{M0U?Q(qTA`<T^m(wi>r8)%_2;>->EGj8&cjF@yR$Gi>$G9)Q`wMMYV-PJD7q1DB5ax}HZXQapBD_*x*sX=O+}oaXf_XDkgU`8a#A=#fT%K?)N<cQPKHd<p!8J_}W1%HH0Sm|`QSHM0#1SY2jvOSmB3{pEfL&eMHgyvu3We)<caS18ZwG!UGnx5Q2?@9mUA^r~Y~iR!MXr+A%dMYHgHo>dg9ZyO4(l@+Lg3FeBm@C-8YT+P^&YA5NLNzx#HZmO&K2z|TRw6c%fTuMD+{-TD_uwj%-q6{f^jAp7T{m0Kr50Wg4!$BA{EV{VQ1@!ph+{Xze>boBo^<m>lBuBiNbx8kSj<%sor=s$rSSWfSj@f)@q#MrE{Q0o_DJAuS;5e_pK==g%$(Vc)$ViFdXUIMXiBIozA!WDvCq6Mau(djr<e++Ke^V|D3|z${bfZYe28}EhfKGy<ILca6{TG{AW%fs%lBfo-zllXBEp$!lAb!$nXt*tElj@$>m3o@Jc|%S?NN-0<SAOQbD-~<^RB$yZ)i98*x8>Gkmt~{!lK~*)Y>lQ5g3Y)XZELm#5Yk~M>;KfRfqUqh?b)NT2N)i$UeN!B;-v~rK>*}WrqROF-)KQvdm@)5$%<YJn%VVJy?w4Y#4d`&yF!V4Sdo4s$Bl>X)9lkKa$Fel6Xe2Yk2`(|T&%z=aAoQ^Ft{oxzm*hcR6ndx`h!;hdi@m|SNY=RIg^8<qaco+dxp<XylZ>DXF=)KJLR}PMC?5)fQNuXF6|lhisNm&X$*nZeF&T(C6pZ^i-lBInmVusH=+Gze@$EgyuxQhy#{qt4yqkR{-Pw;8uRZrdz17hXtYhqK$NF@SpTZ&C`9)TGicZpfrB<!RNs{Ie;R{4v5sKs95Mucs!K^<j?Q>iky`m^T@~nKn)Od-sZ5_+&y|asG%*D|*+r0UBVq$#&c^VnpMB2<g-7L?LvcmhGse3<0R2sX<pUhw9`I13_`vq(KX}rXstM!BB{FnXHTwwIX3U+VWxQMer-IuGxwlXPm#&CrT^LuM>-y<x@u3<aa0{zwmd~e-BcppB1oZSJ8oCaGCrXMx`?q2B70i(hj>dG?g&+}NbP3-k{izihu|oipi_(uHnMwpu(G{jBg~gRka<H;URYe&P+9>TH+W7&3e9ar2*0F6EZ)nU`Xf8TtVT`D($1PX^+D=L4@+6$j1brYEGs?)?t;5(Opa5`Bfx<cti(}!aTg>|kxW8%iCaFOCh#~CueU6$jAJ^v@FDT>iA5n9WwHNw*{9!!rsPY_|2K>3BB{q2(jJ@6a#$~&C*=R;6N7Ni8zUNjW*@rO$pIrX`1c6q}k05uUTv0Vi0|NZ?2I6aX@z^oT2!H^A!fy;tR>hc9nn)@`&rb3I!%PW+FO7OniEZ}P#GHSVD%mUl262!5pTy^0vTi4f57|-s;8K>Vvt%w<jYyPubUMFJt8{FQIOkr0_Eb<l;?s~S;63!D>duRAU(fDmRv89>&%T#_-2-^wQS$_}c>`wJrMUJ%F~-#(<;@fVM?k*`d+4k9oy68Bn5U)hHgxtvdv=Xcx!qU<YB-p&)DJ9?E6ThpI!*aS`uY6}H8;%kFFvDveEtV{E?mlghlfqKo;|*G@Ub0corn>k)AIIdI^`gVj&WuTk=o$LgQQtSRqVxn1s)x>GKDyGe;F|n@&i2<aaDqp(rLpy=4now0K%4Pe?ViC2jZ=O=4=271NFk0|2K%V0Hn42R0l2m+SqI+<0T;nddMA(B90dp$otBiaBtzQgDaIEZZ3M5z`M)3{Y2z)m3VtXpY8^n4#F|a<Z-|tVAz|+46G}&>M#+M!(MxhDhXFebfHx;6wf=DpsD!Ki^H;d$u-t_TaU3TyNc8xS1Y#DNd2R$*JbNu6vciX=`a^ECnlNHE7(<!h5!_7^$&*Ncm-{*Db8DfU!_r6&5{2$&PMO2!2Sv16t!9B*wSvowM5J_jx}SXHM^<DZIAsqj!MG8IU^Zv_y&O1fF()P15+|b7GEKHYB*&Q8y&0S9YSvE2PMyxUjlKE;R&UYnxWfp1$B`QkT1tF>+_hB<w6Ao?y>_SvJkCorU||y^*pE%_v0dydMWBD%UtPXrCiVO7`(G;B;VX10}{g~E|&C!X+06y8eJ!AyF;j4K3xWQ5~ZUo*OZ<kg=K3>^lpshWvH3+zjTofj<Y{w)+xN8WWXKi{78cjwzxVVnFrMvz}Jv-+fO0Vi5z+qd(jl+9{2~S9TPspeGf(gv$ju_*L8Eb^?txDCR&uCc%}sP#TqD8HBo#%t_FE*x)GP>KJ&kB6k#E!zzRssfo2SLQ{GK|8>jt*)9Ur^TYr9U4zzwt4NPe`9twY0zb5X#ZmPmK9N~0?;EzyYZ{s8U;oyhMmYNIR?Dyg}*vy`lRrVU5l##VT{Tw1lxTC8gndh*`G?%*i`FMSMfOV?N6K=(`Fbiru>pV`+Ym-I*5kW!3kWVh#00EX(ShCB6=lcbGXWBY>J=adMEsCT;!qX0>>%Uf~<N`<dpkRhfF|_>{6n3WE!Y!j186Hw27V_Xh{(9<*zv80n3cRnPZIL#RA;o}(Wl0c?JaOe08m=tj&?M}osI9?b=mq5&Sq$4~p85y4`imH5qd5r;S6t=9lPYffOHkt)xPlj<mnH?gFc~(>3rAKur1~arjEBu9Z8bsE57N}DDvpn<oq8hM3OCN13Lkp@i51yawL#G;ZD8#wJi;17mu!ZPZm1kyL-5IG5|iufWWK$8L>fPTBMJKV*e~J-120JDb<&yW8!#lAPE&!A3YmReJqTTLyseYp9Qo(nes%Ur-t}q*!3Cmx<$VtMmA4DQ3LC$9Qu=VM->?});LRF)&I1JVGNR#cwW6?|GQT@Oa8T1_bF0bg%sHI^ya{#oNsrzJLR-33wdt~kR+Gq~{ZoYy+to%MihcKj;GnVw)b6MF>_uSb-joql^m&ulH82R?X}s+^?G|a-=Nnz|EAG`crTlZ82@JD*kSzo$rS0rI_9V1{cvpjCuXRj*19Mp_)jbt2pgCwPRgX_H%wk;P$B+oj@M3O3?RSYzx&ye!q*H@gJVo6Cg-VDk$@d0>>sOFGS+>Q|!s7|V3%E^h0NQ{Op*jN>r!FHenws3qHA}G6+qakKhH83$h*G0a3FY=T#^hhYCs?<QSNzNnQ$Y^HnLZK2?$%;F-vq6q@V%m}kaRXo87R(svtvWW6@LAPS4RRDvg#D00qPemKsH#(S38$Qm<FP~6WX=gt2(WpG!)lj658w!u)e$T$Jz3tq;?Twa>^ro3SGl1mdS>>k`9c15kJjSJ-jI-@^Iu?#o&jGE4r%9s3xIiDKPuZ7mWfpib*gUmh^})6~BYvHa|OM{@q+_cW1F6uFAN=>W0|}=Wj<01oUaYtX(j-)8e)fsg`8@!GZD>EvBb@7Dx3ua5&Y?5zUIU;m?Kphu+APJ&CyChVCb`kwhtYh(3n@xWi^YQaDP8i+t%vh!7grqdcb`yW<&@Stwr|{^RI2kHM6i$i^`$pCkf?kut2u*<<LV;^NR7w+ZN155M>p3>!`cDaOnLERL#deEd5vaM{9Ak%@Fp1XiLY1)$455MUQD29O2L1{C?xV}sx%A;{8oMK#zL3fY8>PC`_o3C8B8`C8vY63!MtPUGy2O>v#vdb(zWIJ}F}y-JE;T;oCpY0k!zm*MM4s83a1!_@yXy`_C3`^Ql%VpuIl5mKa_-5%Gpz~|&4Xvg;YJ|nrHjRQCJW)9ip7g9OM*|QE0!s^Zt_Y-A+i-~DILJTp&gCAaZ1(E|XHX^@XF`eTHCi>OW)M!yZ_zS!@$`4s^7rpDJS{u;*nWygG32#IlJO7K;w1=fVHs8Qq>IV)%bqC(08ujpr^rpz^pRcj*i>PL)E|_Qp)6x&~NF?-p_L{bC*gO(eha=2oBpavmTe}%gC`1A|!iU@${(Ze2j(eZIqv*Z&zknlZ1!_uSNk*8%r9BBBz~_jx0Z-*`b&hrPR*A0&566v^Y*-hM=Ri7@Veu*riVZ8YUr95mZ2m3e9B?v!BK|>UFYbn|v$VtT+<U)ToVzF?Iad2Ic&kdFFDz7rZ{T^O#t?<@SQ9`=F*T|CHAbAsh19iSy(BF5_i3f*{Rjmg!!5kn2p`x>sxdW74X+e<u(rkQ4lqrxeJrSUB6b=?YH`1nbUNlxcm~8Re(n@~Ub)C|)%iNlILAMvV@aJuMTMW8wjO^gn;C401OW{1>~k_pRiMpIz=h}KXQG&K_;$s3(*^A$daPDUX|$8-ImyPX!v@+oa4I1~uPBV68=-Dd0__L3{#)*uk%58Gl1G!2y?FT)n2+x`;iIk0l2wiq<xY~6y-%06syaJ)UdywN{Ed`WeXf$hM?=rKdzFc9xiG(F=0#A!ygPAhF3hpMJGF8Zd|c+u!wX3CPH&J6Q?rLu{z0H2=>JrrCL+>ZU}-3v67?E4eL>0GrJoTIkaOeI#rb;}*8E|M=vrxmknBLsqz1f&?pu2gUnsvW_e*fDLWc$0fs3^O2`K^Sd9_!W0|F<d2|`HOZo?BmzBJZc#wo~wt<Vx&l0qwUURQ2DN6|v>lnfzR5f2dp4r*sv*$&3qEUzWns0F0H5iCrhvS~};n{+i^oY!eY_d`^pnSCcCF0#^#X`Vq}1i&$fp-2x=Ka#XVUqiG@3@|tkt!emOEHb(Pyl1jiT@TL(;ySYJOq@XfZGH9V?j2kz7DZm`5Me^Ne(nfPwC5()W45#e=LP_UoJp8be=G~r#UV{otR8}E#stjyT*Be+o-n>B<0M42nWy~tQMRW#X75Ld#9%*<Z8QI(sZ(Cz^eV;V4S_CX-YwX`?<+|M@nN08$btL1f}=7XG#gf6O*mk&Oec%Kvdrm6U3`vnh)6<MXUx8+*ElY;L@YwsL!lMtBg41xWrT62nhY)_3J=s|49fBQ+Z7LR{B2_p>p*dAS{VKKG);*>gGKx@>nyRe8#RoWWX;396gygzUQ8AJwjjWecBv$f;JHFTf|$-Yi|Kcu!bl<mekG+-8Fi{F6214NO84smPZ+$0El+gdY^uS{LTGhf+_`v<Tc{<5Dx}Mh!iFJx9Opel^4>lbVt#Se61bj?k?Y627cd~8BBRgfCTP?|;ITp{&1jI2DC~rVqgeZF;{Tl>%DZGzwxV#1lIrIrgf9^{<ebw%e}v2`#_V)hq_DDx=kQTyGfXR+ix1%SqZd?w-MAP5NepfGe}Mv7gqEYfWQ+@J6<)^sx<JZ7n)s8dJOYcZmLo)ZAaP|d%96k8G8~4;aR4-CD*WZH($(rb#%q*}Mu2oPq@Tm@yTqvF%=(Zd^43OBNi-`1Aub4Q+1G-=4j(NJp^wD`tZL3y(9Vai;8lO`Z)vf$8kt_j#M;F!cb*_nJc{wqNU?Hh1vOragviSE0?EoywH(br8=?pLJjD&xM-NFMxvm{&pSeTNs^hq#o~}5KWJvZs-0@UfUTmTP$Qp_r@r@0-YB1_cSb|2#fUu-(a8DOTC&z#0rJi-ll1IsrPinb3H#ZB}HNcP;9ZWl=7R!w>vTDRE5Cn3Ecb9F0*o6Q%IHUnpwqgM&e&8^pcx-&T{7Zl+Y$l@Fsqt<Sv=vZoP;$}<cCZen{yuR&-&3rXG0~E(K-Y>IZe4}iFxl(~yLb;hfYaky7^qy>9On*H?i*xuW<B!X!9CGy`2ihCRB#3K30g-Od@mdT<3KXDLo%Cm6YR^dhBwH}dt*^ENsJbh+M4l!o}>pQF3e+Qtge--7?F*@<?UO2WDzhTsgfF3UHG`-SaCej^k5jRf_(^IcdpNAm@O~YEntV>e(SiY%%@iQ#<U<A>y8c`ueSFfTSv|iv@7QJCj_y`d2x5Nd_tvg8U)2ElXwnyLVt4<o0dIqmTG76{fxI}J2Xj@OcwAV5l?Fli*-A2NZw*n8<l$+3EAkPr95;}7<V2e!xi*<Z&(BmB@)73mP9kaUCm6NioT^!jZ~}utAW;XP|KWwiW$tOa8uxhSYjoaMBDCTc#hdKF;V|a4t=oZ=T4+!rxwEJ0#Q}U-EcRPr%yM8^-`J6Ttth9LX*efQs&kmx7Grd!#lC-4e+2OF}tEe%&h^*K5O0{-7!;3(oq5b_1ORZjkm7OPFg{gNZg6Y`?|BGRg30foB%ieK}QA(!neD$=ff1BW^*BU$XdglvvKAx8F2Du^o(;^7=?@a{PrxLyg(G>`MGPua$SEB9As_1nu6IeCbGz+e2g*=NjQ?7kG;qUB`ePQf;$n(8l@4$CAl~<A*98!LzK)EcG)_tIwf{4=5}SS6MJ$;^BdtTUCrzZzr;k$&m~51%7H0<<1DvVF;h@kX5(d*3g&yF!99z!ioU5Vz#;|xbz(lMem`IqUalq^CYmI6O;eYsZ_A#u(82tq-WXcf>yJVK?`^-D$fC?uvBArKCiTB|neze%S=KKx8;P@X@;qvhv<$=Tf;Mi}0g?DOgZ}`858treFb>w3On#-LnEFl{_SdI2^&S9-WJRZcFcqDfU1;VqhMD??^xije7C1cl<A}iXLKfrmRdX3X&&>|Vu6w{3>gX*-HuF{n#@Fsg^oWI~=c?eh(9Di16JnOpDvqJ$8r*7|d8?hq#K)e<PH4v+VJu70I^tL-uVm$`GFxHo#l<XzLtdUOd?#3?k2A9cRvXQEY{F7QiVjxo7MW4U8D*3|)(k~;Y9?0ixvI`qV4Vsnrdc=a%pAFoOj*~u#<UehE8&cvY&Z+Z5SxJhV?|b@E@kiplZqd);E<b~!oUs*dO><@AK)+Gmrw&@tLLJ8c}S?H{qoCFsl%ssP+_Csqj6qMgPVa<YK2mD7KWsWXc4DK@ml*$6^&M;{)z8ZGZX&^dZ04eg$ZbRUMH;oGh+P!%_PX$kkZL1;9G`3g1(lE!DG)aESeJXL903%3nbWLy-&un7_>o_chL4bAE|x9Rz=jKB<s74pUOW*=d>UDw&qE^iyJ7<k|N*$Z>aW#$Jw8)>b8dx`HR)(Wc{q!poyoyr?>BcntzsABhSKosk~=>su)CVU&8l5uI)A;jB+@xQ_1fJ#W2x=F8$c(Jhv(}&v4UaBn{_sMVr;=J||mTc>mh1p<L7v3uPg~+=IM<k5()I(c1U}F`x>{1r21zfV5<&?$2E=t5q)?NGvS&rRVEml7%koXCkG_JYH?G$E5HE$a}^pB-TP{25fG{LuAj{!MDb%UnKWP4>N*3a^O5wSzKF|c#V@7=AhMEGtF*5Z@q}64Fh0~GU0PbSupzY+u=mnqW*v8af^e~F>bc7Bz##5cF}qPMpRiD8JQx^sEY<=iQ!g76U^rSxXmDMYiQB*6MnUeXnJ~hmx0qUJbELgHM?SWv^woFS{V^4P0+-kAq;nR`xD5Tm=TzXR9`6WPfRRf`Df0-S|0ogd;7tgDaSvUB0uEWz$c@*0x0v1<g6Tm=FnCu9{+2q*1bcZY3OMOSXb3P+&L>+$I=%4&i@SVBI+Te8O!(kB}VhtuhVoX_260+9-~Zr+1#pQ%V^tc(Q1wd$=;-vbQ`6>N%qD!h!B7e2_=OdjVdE+W-?X`j}W%-9}~2<ltzEAF~?-BqR5F$mW9bxz2hwvK0v<Z3=n{D!OC?$5$OcM!W}41({2!%ZU-r57S@FZ5uHBa5kMU-+XnOa!YM&iMm|YO%W*&nLtyTAdL|Sj4fe_^Fkp}{S~4~+@6IqsL|<Ge^yqO0U6hAOOzO}}Kj)v4ZI~X(nUMv_FC3I~eloU%guQ<HQzo5S5ofD$IzPMMRJ4z?Aek8~qHXQHHg2zQM7KR}s!X8%=0STCDY$>N_cmYYt(f$nj);p4st+qS+pUGjX2SJC-tB9h-O-AJ8ldx{5Xr%kISM(lgCqUr^}(tOhH7`%q$%9KS@XL4Vj_EW=8x)bT9d;`<gGID348ln-DM1fe7aDncpv_DlVDbq;#<6KU3>!U1%TyilgU9iUBHBH+vN@w4)_Be_)LV~Df+0>0PId;(yl~9G(pog)>6y@?iTcb%ibYXx!P!Hvfnw`3Z|S=m2D(|FMfwrY)#35wxJvpQlk`Fj|tX7SsogslzsU6<vLs7<^0jfqYVBm>yW8FfeXUO(5o%0N9tFEK2q%TUckT5!)d^k3RLrfQben6P^5vcF8k){a{-O&??qj+=S}f_xA(y|ksTyesX~b{d$F)9`1lzc3_p8lmEq5Pi%-+Spk0te7VhfWR(`x~J@d5Gfi4<9W>m>v<56A~*N&3fIcQ2=>cM{|f8Cfso0NkbjE|vrz={j^!r3e#SuRmz)4d}VV@I`;N+k7$7Wx)AQ~pH3Ao>6b_w?R*0!vSqmHW-wt8dYn_+jK~hLvj7F(-*XHC+0%ot(%+=YwWiow}t>HlNDwQqhBTJ#@8HI-k%LLHdLxxk-Xpd85^n&NWV`G$E*X>YwHNJ30<aJ&V0)9GG@=xxNW4MIFI(B>rlH`bRpB*%S0J+Qe3*ep6x!PUATIZ-D6`R%6FngEmy%o*AmzB`Xk8FI8i1UE^;+NHigAb|Nkk1n$7B9TC;a++vwfBFMH6ZKHZlbgah`7O}p7<#ZsT?N;qkg42!nQXn?ZvbO6Z7WL9rMIU;Luq?KTDZF^+Qb1ij?0pBM{tBdDLOx81LLVb+a>k#uZsvp6W6`ou`V_@1E3>P?i<TrboAX<kZyOiM-Q&lfp5`J6AZ46lmdw3TPEGK9ch0#Qux3=j90WwZa(Rp&KaP@t^5a13R9gmtO+CqMLSGEGy&D`7F1YwQ=1+(5083ZSN?w#nd;4&D{V;c=y=^9?3?6Bnn>=Xc$5V?NYGIg6#B1MR`~Jcv3sYL=s2F*2Ty>x-NGZ!108lZKQwl_PcAZ;_>5(cX9+dY7wN(rnWj{!YIXDy-O3GE+oiV)uH{d3SYz%2KN&01g6ox#bY<zD~9jUPl1^)OJ%>SF2g*Re$LClw)uy@_gCYZ^p`dyADop^<xytSR_HCYU~FP;;umAiyXLr{3f5cc6vb`+r&WunB&%UZb$?dYT$b<;P4L|eFKA*C-bGAzdP?9>APKv?+m%$zo&1ggeBDBQ!QJIH%X%3mMr;@J+GLyzLBU%Bf93FS;kkOONYE;S5&l@ef-edfEXh-tDQA23q;IxzP=SuTuy*azW)N@S;^2BuX7Eej1;^?N(v`Vwk(kwEy&xg-kUi?C)t`g8eqfd4QV#OF!KHK)mW`@CYqj@GQ@uB$Y?3cyfYVILZyMzTBlXCQE78|S1VbxQLNP9WdIT2hVg_>n^TkoV(zc`R9;3IUudSv1|IVc4SWvBe$RIekso2SG|kNo$aHMHGz3LAZbP{iJ(IO0CeMC}lQx*uq1@!F$dOgfW!9nhVR|1JT91H$q|X4f3TwlP;aiH08Wa)a)KOHve-C(7X=}0vyPb^cVHF-{;5axw`@71(o+lMBd^IilUM&nbpH8W>Nw@Z(l6ZeYut@6K-ey>n4}i&Pf3U5Sb#UYTc4uBw%`({0^*3bf+)qAp<~n=~YHy<8%}67vu?)fZlFY+&`j+Rfd5c52Mh6JTmEU*P7W+8WjiKROoex6#es17~j{RXs3U>a?E0RW<MQF*n`{y6<>_WC4$9VpLNn4oo}6`1|&mPeb=4hGJ;_>2!5o5I>x{UiOLYakC7~Lx;y9!YbZ2KiD1hRit0<n`E*igO8QFDCk*g5c8t$$B1}4j?I_~DOMOoBi#gfQXOHBLDG8BBOC__2#V(K>KrDn5Ujl!0IWZp{Z#JS?74qj|b5gtQZHL%D&)(<L*Yd#7VcC_(T^obu+@oNu+2xJb;n-}tU@h7likn}%lm%Ox-(AXwvA1GA=bD6HDu(pHjS~n|^ufZ0l@>&n({y9L0w!Z#+Ytz>6h7#|=_sYa(=OF?c@2k+@~k8&=X4PKV{_y!W{lLuuK0F`R82IH9tngl4c#b?6IJL|R;Lt(Y|V$s9jS<bByE>fE+4jjnf0iO+0Xo_*gm|mMy{LyeYBITI)x&2acXlms5k&4*DKhn{n-OF=rjhJF_udbyi#ZChLmsX8xt=@5ryQFLJ`wp%a)UfetzCGFArq<MB!Xo^j~@)tbGmqi1$p@++Sx<ui_}*N^={s)TX6_WM})v&h8*Z^^*v=eYgTi;m6X19+<&hTkJRdFH@kp|0B_%gApfUhs5twQBT4#el1ZQq94-2mFy>a<9|QQTLt?>tjN|AlU4Rn4NJ=1dZou?*p^Ia>#oOCPm}FSInRw*w`=MJ?$V4r4T7`JT3eSnhtq|mt99hh)(O^<9{7i=TYX-J&7lI1ehg>I2Y8xxPvw9W^*1^dK*#WM<Bw}QzZRV<;xgl$hr{M%F^8m>pRLA>cIh=V3Z?5!j;knnj&t)etCj%4VD-!_<;dG;Zs}CaiVHud)b=0E2k}l<U$v-E^p_)dpZTK?+{c<uEAET8N5xL1SYz6X8yxt!&cB0lBq-KvyJ^1p)6e;=#Zc4PdKc0RI7NIQ=`0t()4C@g6p9(-LX2g9i(B!70SqrSSHFD2yRw@=l7jn~=-v4s<#F~aHX15x<Q7V_Hcy74+Oi=S>)?_^WHx3Njohufn%aae$7<oot-+4r3G0)uGb9b^@sB)yXqHB_zf#z8ii)VtqaPTH({k~2ayl{TL)>Z5LAKF#+MMwygAF+)rXA3zuL2;#Xk%M%71DOlRYrni8KaP5RBVB-@Xaxl(X*j^#S(Ahh7D-^um@j9_K%BTxmJP>{SRZ#hv8l5un9{WXN0AK^Jw$j2Mm1zfb+)Tq_c&90*cfD`RPNTiVlGaKGpAr+U0}vlpqi0`Hrw^)rm6b@c?4RK}+l=2rg32!4iD_Ff5lh$E1%bkd*}|R2M_IY5xW*@8G!Rvhh{`hQ;Z$V%^AN3@6=%PxkkX-032RF&x7M?)gfcylic?(c<|wSKuyamAO%TtBBe56;9LY+cLVT%T!=^CK~y<qQMR8!2UorxiYM-|I?U!mOd9$32e*JB}_ygdT-=?-p2kM?Jhy4ea>>nL*|Fh-{=~vI}lx=Z40`L%s{EEfFyBr6$lVQ;NoiPINMH|%QVw;n%(;OL#{I)<t9Ajr%6pG8uly(TB-eZt$W2F899nNd>v;#k#%=+MDjQZ`D@iNzM(+vC$%ovMpoa>-4pMpJJFHM5xaOKI9Jzu@=o|4nvS}Oo>lcXV4mm(%Q~k0SF=CocT-%oL@eO->Qy`dMH06s1j{sx=#hms@sSG}NZORNMPi{%3pnLq!J(Lgz2815wMv}JZcT>?Fyx%|U&^v2lqd200T~<U88U(D0HqSj)lxBv63S@-t0(>`0tNT?TUzfIr34vo2`fv+Nn1sP$Y$cmx@mKENjFd+LkIenj4@RG>9<T(;{Z~qH6IkcBg1ls@$RU+n*pK@lHSl8FCgtnR8NR=Zw<Y-pj3{r!cUm01<of8nla_0YC_k!wk?qfXa)sDyq|5dvCOhL2S9gT)ksuZtLUNDHa>qF<J$h?Dhv^DUlKqQFJxfY8-fPAdv^D(gb@}@v^49>oZaa-PeI+b1;9mGNmu@=7tv<^I0|=-l3Y|#cVLOe;($bHI;A7p{*miu#z$I=K3G6^ILz<4BjQ^Y*88SjY@;t}!RU$ZA7736hYS0v%ceI!v6!Zo0<st@>`fH+I?0acI1CGJV-;RwJjE=25p{7M%Ik=~voT0ZNaX?pq3*=t9sHm6aiyRMBK&zV%Nq@H1rMU#m>WN7Ds;NB&R^H|%CMnVC2Jw6$U2}4o(+U8rZ317064oKaWLp7foRUeg37I)Kv}_HfzK~3T7Fg-82)qb+iLjdz<mBd%1p#zw?d$)E%>$2$QlIfIsj$3%ptckMcjs(9}ogjo^Zw54MJB~G*(Dj%=X*Be``zO12GUedH{k!iJfIo75%l0*N(XtZ`-MX4Cdt5z-oryI6#4;nrcx7_l-V?-aLAK#@bT%mVdK>eJ1v`)f5`=p35lsgFDSdO&w;yQjos~?kQFA02U?qEG!rMs_uFf`k-VA|C<etgrJEGYF!q2k8|GEg|Q5zVQ)89h`i@%ZX^X=;aT5p8K}f49QMApXqHM3ZJXtJ;fK6%6_0~zUhApAw44GIDXNqy3@=r3#jqDoVq1R<rwFI#5LyX#3eVqWAi~(}*8IOlI*_dHOcma)o(~xm)<9PopO_=sW*8y=J_L*NpplboC`pbiFOD@S>n>9^gs)GHFU{~Il}e8s{!p*zk*nU;zp1p_2+w46Odp?o9<9ZC+IzOlB_Lbg3rdJzWiDE$(|(z21}AzhW%cQ4G~I)1>uZ}th$*ts!HA^>b+Wi2SU2`L$pe%&S^R60*<Y4E4OS13g{{OyyxKwMM9L1#9vnK%r~Pd0O-+T@>E4ko#gM1lYD`KjlHhgs2#&4AioZKHYBHW(*r-6XVbUE3Wul+4<My#xd?8aV{)xBpx`!cq4;Xb)L8v!5OA=xsBJG%vC2W$7%}xm!Ch6j>x*3mLwFUNN4VQ-*$ag-HEZdR|=ASpGo$%QuFTy&~&Nl;SO{-}Jca@4RO24R?kZdi|f$a(S^k6#PBNI2+T0XVyJ1KqIOC+y?90MOrD#2vL(~Jx4M3s>H3Ori*c_@L`0nmLrJO;O2Oh#km;6^PoNp~=;Ygrh&NSdghqa8=ijH$mf3pMPL+-ERV=EWsSs$C7)rbQHvbS-2|CYAk4S|dNdxjVl<x$F(W9D@@N9e^{pV!$PfuY{9o$e4gR1k4~1#TYByF4K$Y@j<@+lvHezM*mKO&y)OL<_EdO=hs?(f#q7|)P}udyr7{6z2S5-tPs$WR*2Ww)5<HbIxo_@Y!RCYDS<B{D1j+KD|>-}PXHjRX|&^38ys>0)lqy8EtPhcD8v~&U{lhnQ&Klk$(LUx5(S0q4+bI5hS~v}fHsO>dM-Mns;g%D9`z(6pOajrf*t27WI&p9!Ort<(HBd8S+To>JjnWiK*+<VD|h`bvP3%jA6eGf!*!|33Y{wGsLElXM%A_^z+M8TSUX+<5))NL{Td~ux|IR>AS&g40f*y&(;cgeOn>}jf8mfJSooCvOvp+Bq14OrJ1-d%W4AQ!@J@nznW?y%mRv$m3~@OpiFa}Ra<24SOo_aktab`3-yPg@fzl|tB8m3q*Z4!?J}TepjqGhNzr*DO011Viib0tkXak7p=<Xp?^%BZ*ESNQ;XGee4r6avlSXrV&u`(h#Jl0SrNH_93wJ|5NfhRC&!8yJ|*ctie8<nE!;&EDgf-4GW(*$VK2LPzTV=rfu*Xg)mZD%$o|8<Z-Ml{uYqVUgWjQr_9NQhx2AZAB_t2MIedt5L4SH-b)sRDX>Z4{4vP$)|z+hSRTaX2O&u5$DcyC=$ypO1SyUVUSfO{}&f88-*A9tM;=BRNCxJs5~XfviL)M-S6eT+ivgf+C?9@G)DIwZSg<pXsad`E({+^dAMR9-hv{<+z}P2d}PtfhZWUWzv_#Ze8}~v9=wD0f>j{HHk``MWV*}@L8o9xU{i@ASD3lgH*M)6;Sq=I?0*rcR_!p(c8CA=W|#V-H4~Y?XH|D#WC>=Wy6L{vI0*qO(MpFi<7_nWS3-YaH!HWO!b!{ZZ4<;-5lX&3T^OH2=YacNh*OPrfgGU*Ep8qeo~PY3Z=WTDZmCK5EwVn7gnrlF-$m}A}z(7if#tkEmaNp_c12RkFV5$m-ikRtk|Tr#+u0!-wbH17JgU)Gjb$#%j#Djc~;SLWX>DfSB0AO5-_49?PoCn4;F2Ah%IYY^Ld2u3ntU6z)<l&VJX7LWnE$8x&@UZKz6ZDEinduQQSOZkC0<{zHsKDuGLhY9#jI3+LMl>%g_ez^k`}gfB8p>bv-d$P#131!D~ntUkh;?Z(-{Rn3cW-;35YV#WFQOwraPtn=Y_6E-nTqXQ$(T8!~)g;jIbCV0f<0=Fk&&z09-Ha`o@1A-nf2m<}>@9yWk12gF03H1f&+iHQ(Mx^GlsLG-O5MJT*)yEiKnr}fp`<c*%An{%*e-&qs5ZiM1)x^dJq14xppv)f@v6~(q9Es!#Na3!~oX?h)*F$c~*P_sxeE!|2;0;+cOBHG9S2wwv9%EJ}`VR$l2NiA2*iLg-%NZXw`M>>Eh4u5|0aH^1BA}*+RO>K5&QIqFPiOOIblPSc+!#XSj%HtpsJ~eFj5k9~<JOi&lW|8*0B%+edG9j|V<uZi99%-{g?fB5@&1a|m0UQZM(Hv@W{z=bLr+*@~X*#11PuQH`&^w*ss}3IJVPmy2nA9vXV=!y|%4kweZc$(1`~L)A9w$FKXVD^9rK_)xpKERX#8^5#)ly2pI+5;HA(WhL<hCWpTcxR>=sp0ZY4p0ZEeD!HZLSa+b$ljbd6kY5`q!s^gU9e8ZCycm>X~icCgxlHLmJhJL1>_I`pV)GO8zqVe&!veei8;WYnSuXqw-Z``2n;6`1`5r)}EW!<{yLAvIGR#03p6p{~ZL5VTWi8(#qW=&I3Ki@xF7FZQ={H1hV}S)$dcer=H%x+zvPQCTzk}-A;f$Ixr)KM)Dk>A8_@mjWNUCB5nnxXO&WaDxK*uoe5TQ)FSf=lVYnMbIU`ee5suYwuHi4p%HZ)XS=u~FPMeNf!pwk{3Fl>gMbYi<RWw7GjCdG<}qLdI`8*7-t<aTzaM!-2464lvFy8KITY+vV1E7-!&69Zj{HKA&R?1-a3ySG*_W|LfIKN>FN(0}UF!V1+-CV6l2pkTx$pfp*R7*|+Y`Rr3loe*dyj<5w|BGqwDHeOu-meVP;%Ux`=ueTXtK-33Y)y;_Eyk$Qy}&2?bDJv;_3-FqVBZ7BI?-f`(zz#WzL{E>tCUg^^Qdkw?ql0*b;v1x{+>rO-^3l2^!iit?T8y4thOL(CJmM&=$+}d@#_G;i0fc9|4(s8Vbd6#;n|#rE^RwRpZwBlL%|9r_6QeLUKqUaR@afgm4j)u-;NB)moGawFY}ton!*;wQ^^06#G4Xx8D9D$vA4&=SRricqzzoL+hfPY>1I&o6%Dnvv)9L`&X9g^SpkG$<zy8|GsG_<{%2t)Qh((&f|?5AY9;LXipznJ+nF$gw~~x@7MGGNY{s5E1+odX*ExznKNzQwow-?2{z;FHyQ*L8}f3?nox+A@DuudTY%BYX!SaMZ+a3>k`wPG*=%;B0;JMP1;M->cowpf`x^Dr`vqsi<+M1?LFl4z30FXF5yMG7{J1`%g#jYEwwWdqa(&E1*pX}ojEtBx=UbEjD$G96w+TM(v=&k2HMHQkG6-@qj#i~H`&cuR58}F4|2pa%Sy}fNGcs&ocA4Q1$Oxrie1$1OT?tRe*s=DsaLcOw)5dAC>_jvf1jZ7tBX9;<#x-#jqSy<GNz-YVE9zqh=l*zrz55y6<w<0Ex~XS2?cIR1Sze=Pa9wy&Amun*Jl>w^0?lGCx@+zm?cc|G>k`i}I8FtfF+{i0aR>=w$xG$sEfFpa$$lPbMc)5C@kO_Qdndd(7>9}>c~Uh9N{6q~2g#&ai@fQkUB9OaF7k{Em;svY?r~Rw+s;kKOl(W3rQ(lOqo9MEJ6PrIdBIcN+{09u2fo2&k9Auu`4U)SZ~pa*8}=r4>d#K{PTS3o5xSGZpMVQlJty9*1|HAGz7`wKuO%)qI@ksxd#-n|{B@nrKp=A+L+Kigvg(8H5FBO5W@r?SW_Ouvnq}^w5<gwJ=CyXP%Mrm+UjMTti`*@SOvIZcn$FN~rz%x{7YR8ua%hzMx6`6fe6JU7xw9$={)vAJ({q!`U#llSn6i6(aKt`fGKiC+XS83}x`E~#qtdJy4O%epMt~3eEPTG^ebKI2TDIup%nxM^5v10ggCry~X_=u<7TIe<2**glWj3xbV9T!1K=Osv+;pBN+flN=XE<c)g&+(hx<@&&PR9M>8wt>k>8|wYFo>^ppb8c9^fh(5owsDEN~APn&n(e9G=|5)Rz&2$N)FFsiOJ63SAfmSnDj|1lu`JjQd!8EB1Nki>}pcIs^2hZM0<+Q@P<4oqW(DACc1NbUcZA^%`oF%nN&VMd$c9rMb~(T$fQuZP(0$MY``RK%AvMuQyKy6hl|Pa8!{T=ccYPM-EAEC|0XaAw~;jVlc~COF{*(vD%6ln84qRsLnz&YFDah~ss))0VWxa}lhT*Zb8H+efMr}-c(iQ#)2CjtaUGDUCe<ssICEn23!kxz?Bn1ocr<vDvW!LYev+~?;7IkihT2MD+N3x%IymEoyJ43w%oZnWL2NEWP2!!B8aUG+?NuFPri5WOXfy{?>pG2^rwQGFNhr522GAGBiRwZ8rQ$&~?%X3=b5dDD*1=!$9?^+7{H0r=O5>A3`4$;$PCHf2OWPbdC{MSZHU=|xLx%78EcJX>lK>{y@RlLpp83F+$_FpM=omrjs*&|gmtbpW$vi%(%*&u=X3$5+b{99(HB7GPtN-+PWvxETGH3*&6jQ@+vKl-<W&KRri^%jrF*#-Bh7BrG`m;AEZsNS(u+ipX?tEiU1pv8o^fW13)1q1ST94DW`u6ZUYon^_F;h~k^Oy@*+H~HgwjXT1<cvdUo094NU*zriu)kb$xbvBJvEm2d%!4qlGpjJ_al7%?7k`hJIp>w8OW-KgXx6lp=zFFWhoV32zA2gH1bbgr>g$I~2(k=nK_|EhvG1ata65wf(KrA>K|n_Uo6dm!CcivA$$UL4^i;hZy*Y2&uER^fI^!KM7FiW*ENbj0s&Smg+nH-6fCQ)y2569t)-~Ss)HhFVfg0;j@rqOj$oFsX0FEjWz#`AheW_(;@%5e80?o*@-*c>Ria1J#>=Y3O8A|bx!B4*ynii%(P(T6gL5mSy1k;#bQ@<rv4!1mgqY4sa`SL5$%RwpRb9Oo2R0JVEjAo~Qs}dTlD9u#F89~?tFgpHIf#cV0Y!Sp_d|x3TDP05y`Xe>lVmZ<<F=^?QDw#-T%XT}UJWDhw*eG^9W7`G08GHfYF$7~5)L1#zp*X=GKbGu&)IMmu-Fk`bJOp@TZ^|7eE+R3P<`tp!YZu>hSkeuxR#4N%00t?SwI?x;7qru$kF+_WcGl=IOE<XdbEfs~)G#7ZEh7S$?XG@;>6W~1@sM}#WjaQCti(+5^50JZ-&jRFJ0Wcsub){txZS6gUOOTXy9Y6-1FP4&&kUaW({om}<B!U7<;|OuBFJ-6Fwe>ITRyl1lzyH=^q=s#JQUH*qpX3ru#d8KGT>v*XA{gM_g6sv6=I&-dResg5PO`oVo%Tlv2H;1C!!2moVg;j2PvMRvPaFc_A&qY9*YWnQ_xKjzSKR^qxinh%}B5@U*hm+t@4=p-Vqf!S&hBDb-@y^CxLAK!dmxnGAH56q9N!QII&j*mAl~XJ%t0<&e}iyaL-(HCzX)@^}fs}2=vknc{Lm;+=NJn>qe*+O71AhfjFX~A+`NSd;{2|G5ugfto(g;9<ERaE&mQaylEyt+lXH1fr&^Zm!DUb`g2p5qPm}+9X6|85OaBA8F6N96l0L^jBrq?*eE298~Ie?n^t4eM!;kG1<R{5)uvdMVRcf$DS`K2*GiRC2OB&-W{qHZtb#LsffCDZ01-UYt9!;U$nT}swF}o$cU!0qCI3q$j24PP2zy+?dh?Tk*JrsWF$_aoei%=rRQ4tr!KkA+@ZVHLrIUwrY=M86r)m3UpZta#Dh@M4s^MtUWHTiIY%I3>w{*JWKZipH#hR|LNqInE=`{DfIhv#>*dgc*q8T0P6H*B3?N=yKQux&QI5I{aozx*F-$F;=6A^KqF{N0hMqKvytMm@Jo4q0~^tmFgHCKi>6BTi?DKRn`$rew<Q3Ud5E<45|D9;>;Id(mdi8wQrj_Hau_aV0oVB+``po{NU{>MYy?7L7w@7t&#@F+Eh*Ax$Nk<W$7OZBEP7wC1$Yr-{9(+GR3OAXi<Lb7UF!YnM|Xqrok!UKWrhBfuIh2qS*7nyJGqrSV=mWN{y9+oN$l%}qk_hO)_3(+sB8&E<zz@byech;+udBBvM8WcLK<j`%{^jbiZeFx=;dJQ2C*~H#e`{8Om;8XQhzpxad>cG|8jmMT{Ow7}T3&=D(fVqQsUAZ)Wc#(O86&_v2!wXGfZmc1l?D7{|Q0?Xzhu3|rxyW5{YewXrUf#b45+-$!Wcf&(<Ew_>oa}ec{u9Y&^UH0M^&n^C&<Tj@({b1$Q@kWpyZ{JyJSb`8pN6qAEPe>o*n2?J7DyOee??X=dh!F*sh|X?`#*Cu;%Ff!(fVh?Cg$WL0-Z7Lc!gD?Qs&py@@k}rK_5+Uk%&B5(fXYvd2jL<hy_E|X0o96O-cS6){^C9VFDmXxQfTXR>;M$>!wWu4yO+;euV)8?~`Gsx+I>Dv5c+V^$_B}ibYCz|B8l)y`kp~KkCKe;76MG$MF2D8f6&42H@~+OfVc|<vjZRuZ5~GdV$$6@>d}KrE2FNdwak_9N>b=0o0=~`kGtSsmST0s$BMAQ$(8qygqZEeAf6HA3ZO7!A=F#qrk42d(G+c2SOl_p5{m@9kLFNPA4bAgd!`xs54H-tH>*C8RLk?0ed4N_aPj0`5K7hK7yW5GW0G*$l_-47Nohk(@=lGSBSRI+2pHS{YP@;Yy7GPf=25iIz%s%Yh;bHVYluVSvt<#AHs8ixp(A|CLRDBfcKP!mn~$U5=ju~(%I``T<Bqul3=*IbPck|I%Mq8H7tka3mlv=#TJQ;R^C&>$!}z>C}>-|JFAe1HGUcru11sL3e)&|x7fm{54Dpdd{R+3l~L_~P#6#Cw`cpI(ZI2M4ZJsvjA(sSz<c5N9>`%i{jU&BC<J42gx++F<lVs+c@rQ)QyX_9{f#0@7%V(b^opn-OP~#ZL#)gL5MQmd2<DzNQX0mywIonn5S@!d<LhNpe%0K1hwm(2z9OG_Im2tkYSkjYSW1jl&DFp?`RtBpNRu1|jiE}%2*$-SNrKHHogD&asjgY75c>ZJ)2UBQqzOyd!ZRZol!48LkZ?sLQH)Ns!M!aBOvd>I0sJQV@CmP?-yuJ0gZ0<~^0?(UXIzm}Vsp3*qA`Y=Y10nT`X|iDeKVEUJX5F`<Sp?25{g~7ZYma^yvzA-yXz!K!%~=pu2YrTK4CvJRdc-Lk$KG}1NW}28bkX45ZLi<#72uiYV8h%n8R@ygd_(WrhX-0X3IYo#e9*^IYm!qo}GCJ;wh%+Tys<zDZT2!WS@Cm6K{JKdm?{?Nou15fR7d4FXqK}*<wHk8mIsea}{cY_O#)Du36A%UK{2;ke%<$0v+ccVK`R;&@?aZd}x_{&`_x-@bdy;W{u49jVpA^BKgpQ3P6~2x=AVuC5fV>OX|O<a-AzLT3;*RG3m$OEnVn%K^hmS<3Ow3RElZ_BU^HM(i<!<0=DFBi6xoYP~yPqf{&>R&BbL`xq$nkB7<HuVa`c}sH)r4Q!B7)I5p&pKQhn+wS$z0Xw>H76(X2Wh<kb@Sc@X?rnv#RYtT||?6hEVJ0Xa3`b*K)_jQ=wrSco{cuTuoja}*K4&Z6&Nz7|@c+~t!#4+20L`c7}<0X$N#v^R1Ci0nnYg<_U1kvRrt72_YdgfdS3_=;W-~#_W##Z%N#?sDEDq_`~gnvRmNLJKqYQk(1B>OLi45NFkt=vVSVmrC!Rv@io;!g{BgNTVZ9A)2M*clM*EID+Gi*?HRU=sT-jR%6o?Ce!}3i74&R0IbCdIHti^o+o9$}n4gFsdSu(mNjyUkYeFwvF{iIL%~}dlf6_3UEb8RCc=r`AaIlR_{`Uaig3bBw#ySZ|#bBLT}GFp(jnfA<)NjhaVG~n1oO%44G5TaCP7V87kg$7MQgJKIyi;-Yd_KQbX0$=(#u4<5E5@vE2=gM@iuk@nB)0CX>J1tH87QD<`;i2IMt8T4YHy7+U-OIbG#M13U)rqR!eJ)yB*1e@7rhp{(Gg^uX@?*K^sGLO=w^aQ7g{%?p$nWma`&%5e12D3K$s36wTFCq0DIPqgVa9wDF3l7T`@1_${|z-lGM7>6wdAY=iR%ch-hlOHvgCRnh9+yp@6Ztbu;o-#b;2IN!6$(y421#Igr9qZbp0;tPy1Yu)>e%`bxm~dH93vBrTn#BwuI53Gg9RLzWFccIN;6)=@F`y^Hx3a+;>nDKous_O!WDXhGyZ4N<%Oq1uDMfy{BcI`2V4z$T91sEp0s;c;4Hqi2;G(5>*%}QO4af;3Ff0kkzyu7o$v1gvxeckF<5+NUbsi6FDf!Hb02pKJsi6H>Ki+4$NAZB9LuJT?&dOO`Dqj{0m8eEZEEbels0j-UI~dC&v7m*6vA_w7bTTj(#Q{|vBD<E?R5}(-%knaBEDTIIkHyg-NsD|b6#+9-H7<yG9*o7(iZ`O~BSbWb_$`@x2*CEw;f{XAFXu7nKKxydvs@eH|CnPWN>al7NGA6$wLVu0g4m(LSfE97fFrxJv23;!qGPZ!(Y#}x@}yEsvA~|@aA0^W7@S~M6JYREIA{*A9pGRs;)!@#gu?XC^>sXUD0+&!Y+`aD00mAp0IsuV*6!O@S+d3lcM0s+tBfzQbw*K@rGoUmn?>f~10O6xMWFhrO%e9Tr6##<)P&nO_vB7>e%R(JS+Iylwb3jim?>s_)xYfqb-{p6HeTn#7DR(Gr{SW>bXZk~X6mr1p8c8AFe`t|(SN@lmW8*F%WSz-Ewl7=?fHAj?rpcVx_nPJnOfl7#mOs~JJt^=Yqv}1Jh`KCLr-Upa)tyLz}e0_vb}u3+r9ZZGrRRY^o)BhpT2MD&8|Dw)n(K=3`x<+oZEbUiUKn(@gW6J8K2(0Ri-asr2ZEDLS|7c3=ZW<3dz$e198F`3@RgI0%k0V0*cc%E=%HgoQVe2WkDtWFrbW;Emcb^%Z1Jfe5eJAl7JNypj0MSgy(H;<7&)0nXhN-pV>=yW``LZYO~bGmfzVjWW=z`Ul(2v1Oyx)J8gndI(eq5Tcep1%Tr3SF>!Gu>N2sh(86U&E{_8fmq)UJk_%3Fw)#t^O)RCeUC6pj=cuE5jz&B;-9FoLfyWE806Gh(q;cy<G5F1C=JN>hpvXRMV~#)Mc9I5K1I%9`2z7JM4)1cqX8JNDQ2Wg#Q0t%O>b-ENGr>HV)u5E4)C8lBI}W~-ddzr<{;Q~Pt*GGFwvjuD`hFx1)o2>6{JV^mmt6yhZVjKaPJYepny4B;xR)xIb1BEjvqd{K#6gi(hvI@&9V(86AIq|d3U;IH?k!tvb`$qx0zTU1@jUtD1&p9f94~gz*CS72bKuAZK>~qQ+bw5B*uNLRUOr7OkUvu&YpW}y+M>w$UadaTk-F*KO&C_gG*B#fFnF66qZ7;tLV!TQI$?rJ^)N!(34YJ#c(oE#<Jajqvk3khA#)*qNMlUp#vZ|;Tv@Sn+%`DgAL7PLZJF%4G3FFGmGQ09(StO^MO+)*RZtTH1$Ir}e%wqWCJIQADB_xPnj}e_>S0tYWQWqe6H|eCq2Nof4H77;>1z6#T{d>?`%SgKpO>>Tq}mTbo|S$o(1ZF}tNWATJ1z84ER(vrlD-t_LQZ$mNO_&1XUuS$UOAea<RX`O@3A+(@H`2nb77j6WOZigm`2J}qahutLbobEqv+)j<QOh8bJjJhWKeMUZ001(%44q0^GFODG!48#L<8l}wPH{jM~Z5w8b-zAQ9%I%F({1kL_7~j6tw5jaH!9wY5F{%KIMGKhL!9zl?lXXi1A=7m^cpB#A&c$Q5?)t&c(t)DP<^t;n{I2JrWlj{z&MM$T)9CUd;;+n=%+nF5ZyvHuxYumc-t5YI|3kPcOBZxwYuo`!`iOXD;`1r;N+G`p?$k0F1Lim;R*x<?uI9knUPyxiV(mG|NPvo?#~s(CzvwP$pQIBsS+R-i6a83(CG)!<~GUvxXV98~$x98|C^RB5|WwuE+dE>dTuI3JMV5tx0(kn0=Iv`Bf*^S`=w#hQ7L4FUsrL*(A5JH?gS3*QmyxHMBK$@$tZWIVG%W5eldGOygUlNIZqJrz+D?$;eP$sZhtVQjr;HQ+rI!)-)wmChHB>)O-xK(@{yZ1}Zek(sr`vOf?1H+<xPl-tsl3Byb}Dpf}ptj*d0I=^9(tTX~JSQt?a-_3nuXxXtXbrpz27a5{^FfUq_kXJb8ii2(2~68%o_f!^)Ws~g;7oy&C9!q^*8{bgm6_N4g76xTV4I2V1IUNimJdZ5~>Y)zg`CeLzRZK8#pH}LIcDf;xPsSXu2GiOM@RtRVPKpkTW5h@strOY<9)hSB#iQV(r)fZy?o*)jnt8V0_$Rkno{mRM@^+HjLsN2TO1aamOY6}Ah5%JNj7Pr$$x<OnbgbLM;s&^h37M1k_p=BiUknIHg()E6KLn39YHKULC)RL`QWz|V!(zrmbFPp7RauA4SPST5BelxQAM%_hw*lY~%bH}*lHh#GL8WpG^N#bX@&6`+R3H78;T|1L;)D0`&rjXynXO;2i+D?$<(bH5D;)-TYO^dg{a?8=XvlsG?KE@2KH%Gb5v4yB_(`99^8CnPTvNrdskn*JJtgnL`D<AWQCRcog-o0b<f9*AYD?1X&E!QOky$t7pA<A^fx<aa8(;WuQWGQ>apR{ca8K2C!_0!pORvoi{6i|HF8{8-~@AY;!ml`(hjyQgmnzC-TQ^&Sp>f@o{i3~z{F`2UkD0dhbd1R(#1P~yGH{N_A(Tld5JL7@ey2%%6PY0cqW2qQA|G8<Y>FSVf%uf2&bi12UGWJUb3nT`K54v=%2bFoS4-^6=)Inn1^E@z!2MIt_M0NmZiW)d5qD?iDu3zLdm8XonPY|CV_T1z)r9;ugz@`0ZO4b~fQmj;!4Slvj0rOx07!VPUBm$90q{vCgzz>x3QsNV}F+bO!75iudasA3mWWdHJDn;Op;=97`e@3sF`=PiV%E0nwLWoM*qdC#sjn6PXUZz_ta$%YkE~`a~{DE~XG1JF7u_+vz(acBhN30s44|7$=R?4O(=MU>X)dm9JoA@3W!L7QIIDA821&V-W+hcRkF{*qtT)Gdvj46p(SBus6jMGBdNPY|pIUNco=n>&D;xJ`O-MvPB&@A&CgWcio9sj(DXzesghy5&59<?W;<epDAR2Nt71|Hhz{1#G)XX>%dD@)R+RgTqgN)WegYB5FTJ3|%yEI)6XD*YRM6QpX!UpUO&ADgL7s=_N27@z$c(p3dGV`<`<Aa*VcZyW=%oQ&VT%}#YU)t_G(F-^Xt^Ib~D)%IQH^$b`&_p9Lja_S%6cb86ho!_-ibD`G-&1?Qc<l^$SI1j^Lo><?>v>2iXo+<;o*|1y-`r8%*S}TJSWMr+Om?~=dBU{E3s~Mgfj$NKj?#AYDu-<?nJu&%3RP}g3;rxCWxH8q}Bs8&!bqE3F2*h@gF)=DQPKh;r_qzWW5p$}UR*nnho7YxZC}Kk_H}qr@MgPHEAW9Ylx|F<`QIJD7LCbHed!WCz;LYuhvpNn7BwSLB^*t)?6j5VE6S_!Ir*YjU2C<+JckV9rQQEG9Mz?iF<Wyov%yxH#ai2?EvS^EW86`{KfQ^L|kU1!^k;KGl@O5-rTKd+did=(C8B}U{zi`#^AM;R~ZSws!gUn4H0~_aT;ipiOyV{_2?uk!w<k9k{Isc7KXX*SHXP_nx7Xi;RMZ*KEA*R;G?&#S$J$0j=a)qtoV=YSdWnT)DwJAj(nT6MISqAh#{!zxWF<j4wX}k({^cyHIbW5C#z}S*iJw=fN1rwb$C`<Mmm)}UEt9}DA0AhB$o5<1f?8`{zUH1~w3QB-8j?NhOVpKe3&Ut!J=p2|1!OLL5@g6!QhlO%4mDab=sXl3E^-iC)O1^Gy7RXMPg|JPEa<CZ7c7}F<0giii0xiW~wu6+xlT&HU6#<^OEtnN%4-PduZ-Ri!S9}@8<SI`cuL@vzVg7^^Nas_>2E773i`Y&4-HKSUeSD;lLxWu65AFFVx$ieicBzKY7$xQ0U5N~OI*~pg;i^M;O)^)I_C*@&kid<AO4yx=rlnkV5?&E51EB9Ftrj*cndNlK9}6F+uF%QP$;n4Bi=qL)OmMOw#-a@Z1V(F?Yr|NrCUC19DX95jYY-=z$Qv_7C<x#VoOTYcM7t%j{&hn0EhY*`74nT7KGhRwbk&_xK6BL6XId3rjR{bIJYIpeAx<$W>g?Wia+Lr~@e-ahebL|YSCwyT)(8~qia>-daUtq|quk+B*^Tzdp02wkI5sHg%U0V{tDr3vT?6QeYLOTz7luQu0J~h=u_@&rW*9#mij*j&a@>#)`_|01xn^PzbQCl$9{+r-={LQuCRs*3HwFC+s}q-MHbk~>X)naeQd;NDtBw3;L=KdW<qvJ^M@X#6l>aiQ<E(_r*tShw2@Izo#^?$X(l`zeQ(1ssvQa_-x|j@TcHV0CQUWs6tvjxHCh#l_s=rd#jT;c4Er1MmIV-b#CKki2oz;EM4Jcl~n(unpF>=*Na#r9!Yahw}J8<aW^coRpJYHOX`k3Xj=Yesh*xL>F{$qP8a{fqC1>QIQO+;EpV$W$&c75>Z!#XmK=KwDr(z%1}1{Q!}Xz<jh7CH?0QAUTSm^lKbRM4~<((!7x_y&>OqyI%Jaowz<MsY~i@jdUoA>FW(02#2?`X%!NU^X#Tq>avhqkjSMWM4T?a-()n<ck&{_XgY_^NYWIFi{82FE~#>kysQq#?mIEtK+-|cSW&4Pl$HDWvIEYS#t=p*k)j|_JtOe9ol-lwKF8T(Be9Qz<8tNN<>58W=`dUBk@1*&VgYJV(b?3@=J%>=Gd!KDwAj8SVPSvE5oG4+R<$`7oqFZ9YZD*FU40NepHxz)9li~8Jy!#j(r9$s)YkElqLZAyRg=pv_RITn79v))H#KIIXX{qC!R`q2BWEVK8d$x*Jc+pNtV+~Bk$^95B)+>tUTosIzXK;-l_IhqbKZ=V_Cc#edk97kUMCJDpI{l)yV0uYmF}@WEOy-fU-sindz3EpIoh^X`b-I+XQ$$6nNo)8=2pgm96EaddG+I(#rF@6rjo~>}ug&T&mOuWm)F(Sm(XhoGk%lvWt}@q?x^U)4c)x8&(Z&NWh^$lf54TMH_tP1;bdY$rD|@#p)FVv->upVS`3>ID=b=>Im}7#*k{IBx+;<K7W;ddn|1f+Hb6178;Rp^!pBen27nLfn<{Q&<OG(!GS(rDF^LJyF3V|`u?TTz)nQsTJ$gz8^Yt^{0+$ZXpnj@rHabM(`K~&5Zt#4oURmb4-K*r@rm)Umob%9g})1lI3Pmktr0P_DYK!yksN_!i}r&T+Ps8Jcg8`ma_bbcGd3`Yz0cZ7utRNw6}=BR&tacf*q$SJ^l?5Pa;#f{4~m^j&4@3?ZT;7QPG%PPfY@<;#G1x029a$yi$}ly^l$^A=-^8S8L{I_z*vUKL^TkWZZ!fg^$@imq1Bi#7kpy*yN77mzgx8)IK=56m#CeGoGWvM`V!{`pH|{D4AIuT@d8qEdN|RT-N3LQear3OEyBT!fxaF-iv18!%@DxSKd1q@kgY*A0X<<kx(G&2o#zaEK=?7GZHpHM+Mmi*SHpHxmkP~34f;auO*nP8g0DdbK4Qmxz10fyx_nNUQN9=GB}^j=dUTo)d9(_SX1@qcT<>OU3$rNz<8fj*kWc4h3o{?bz!fOx2SPzePm&u3(hqS|lj@Q*7}6D_JyGLLwov*dctb47Oq8TLK(kt%=%dkFADZ3cz#)S4AM-4oWUk5`*#r695Nb;^v<6-X%tKyBLIW2x@rZ<Sw*&&f`$1GCjhh7CLW?Ko$e7~noic_)A<{OI4iBmh@z|b|OKLM>Vnp|i$^_t9`h+I_d<P^){-%M9@Oe)YO}6Uh@g)sLH0Uf;F3<)raAoOyul2SeYi~X~9PIf!Pn_Zd`w`|umI*jaY!8_*l37)2jU>;+!53l9Em;f^82rFgMX*lKX$ec`iIqU`cjG#eg~x&RjeYtCT(3<&xC}u(qyG^={;wWGgi*+|m$zX|MR^z0yJ8jkWl_`~1}8`u@0&uC1a)^ky*Iwn8<ZCNLa6s3RNAaW#6H2!4pWNmm{MUKu**d}JG;f*N9^~P+TwJHJt{O=<XEdqo(f9$=$+1!BNwW^fZ?I5fsDWP+3Len%7B7LN?MyG2DcG_G^r!tC3p>2bv_~vd~AQ?rs+Rz>_&=vp-#Hro9nOxHUdofh5UJe*9~DtzDfOsCpbh#mI55KfiAWZfCiS>C^2q(LT8jF_%9y$w<`&;g)2#$rjZM~w9R1twYb9Zq~9)2GfU6+N7$c2{9RmaH2^Wntbr%h(_Q86Yd@(5h<{;20>?h(>|rfA#%W9N<BJPRePGQU#BL@2pLYn)mZq2gLAu)YFRtBrm7`wZ<xDj7QoJlAQN2SNL1-6m^nyBF=p!1S^2+C)(L%f38=eaQrfh-elpLzZ2u4H;4U5)t8Mh3s!q$u-uaJ20_38LQ<Xpl#VXn4rB)bbD_+qN-aumqIaD!oc#NjO6XuMfl%qT_=Sywe>0&~TK_<!WY7E1=8_<9&YA7nSAI^J0nm)H=H`3w3)dT0|{PU|{dOM|3U647_gY<p0NmOQ?1C32Upic|$khq>aahFt|6McCGg1#h5zG1Zs1OAX!k9F{%Vzev%MyTvfk24Um?thDqnHinD<D)Af&(uV>YDPhcnX%;oCxd4NPVGXArKcSa=-L+WG)+bLye0~2-_7ugiBn??PQ*sLxFI?YkGcN%`)O_9+7i^uy{lq7@KTpK^XaWill@9cdwo32CT7x=j1{}L&+Q3-qs_=s!!V3^hWLmTmsw+eKO3xG5C;|xShU*XD5))|;Elpi-WA$B=gjpF5z+P|7aZ^a8+cHnf$JpS;4HX%ib=_~uuCc)Z_zujmamXn^=h$e-c$M)P7bhI&F;5VsYeTvcdBN#WBsMvODihl4)WMyap}>^9C=~O9g}|PHX{$-ikQ`4y81gN>qv*MoGC#bq>h6*2L=lC1M!bgb;G<aBar1_!IY%-q$cB`_9oqC<oxb`L2=JX)5ymTt`3Gyy;krfBu~?1PQpi`)CZRb&lch|{q^2-$zth+f(YYkmiWe!klRR&Mr^R~-xrQ%h<!SczVWJAtT@<6I^?8Jh0{U;BwQh)se8Fz-X;d{=oX_R)s?sEm>OaD@2{TDx!L><EreL3L2ss`g>Tp7P=F}?4rtW$l=5i_>i&*(_3&JDoWf7+U%9%E;B35V4Hk6?St7?{T<sIPl8yLBdQ=lLsl9~Cuf@FMAV7_#&3njt_dO#x`utgCJs!vN8#?e<_9op>jSDxYV)=tt{K4``D#=0!~sf}Fn2x;ot{jimRZ?`eBZKYI(9F1^L1X_m(AOBp5@EyM`mX-RF=KfErh4Bw`M?S1oB<+<^bRYSZhUCT`NNyx*OhB2M?ldiao#ll=$H29eMbOia!T?E7X_S$ow0i+#cx3DgE7!%clmhZ(Lst1uE<&>W7vTHMQuNduw2K|F2J+12C|=!IZf;a?`+Ub{I0Q8m0hO}6(2h9U5o^Hlt+$`kF}n$c+>C-<D=0=~K1n2iIBCdESz-*o<A3HZAKu_B5F4>S4o&842GD|td-&S;5&TG&=>3R<b{J3^gIjK#6mCP*!NR!EhC)F6rAfMAyg?>rAgIR7E_n=@ZyfStg+lvSqO&3J+{(Q?hIAfvDPtHh*=41b+f4-gN%WVgjB==C1D%UQmBv5ebV?}04cR&u(kl3$<ZG4U>?&A|;Txz~&ZkX(g~OH|z?hC*0ol75f|1cO4<-7u83h>$I}(tz`?4bKUS^;+v%(dr8UK!`2O7Lq;vD?||Hd-W6EX=#n-jXbJ9T8DxSf0|R+kUL;@x*p5<1pq^G9XkWpda*t&BEP2#%)kb>Xt*SgP5=c%g$)*5)Z6x^mRR^@c4K&n(bIHIJx@5OXPOEw?1^%nyIn?utWrb{0q7>xphgzKxn-xE2sMS&z|yuCF9kKFWqqHB4J&RC^fZE|lGvRS7a`B2-@*jOJ{S#jOGNWUlSWgfSORB*|(7(}@5)ndyut({oWTWM7>Q?0I@K>vru#a9gjXiT046KpScPp?O+0x}+an=4su?q$g~Kfzt}ViCmk1(;+P2O^?T+$%4S&6MMueM*B#pd*8b}C#2Qy1aLkSk4AB({|a*uu-N3o2L`-dBP<#;RZtw9MOe~_@qV_0AXUt87s@G?MI-elD?G)gveST+%jWgXy~dbTS$fMCcpTV)OF+C?F0J!qc#!menuer_Gv~eq!h1hfRm@QijulTgKW6IU6a`eVH^p3+61z$Ev9VD0xfXw@O^>c+o&`S1e7qXvcub5Sm~8T%;Q~ccB?;vFfj*vYUyLUfsTuZ-hHI!|4oZ2xw=oniSf*gFa!Iv20lvC+tV??1oJOyz_nB#GqKsnBe2PuF?!S)ZnquCEc>tJ@phNQMSMl$Ihizsv#mhN{Y%`Vh-0<9GuSCV~I1$dLWJE^gqoZkXZ%b5dLOFUJ<_xY~k|N9JnDHBhWX?eOI5G3d>f5Ny;<kI7gpc1+mT!Q5opPYVD36_vzz?}Au6i8RXf@PYEOpslHH?${swZ&YBzVyB&TYLIE`KU0Cm7rI)NuNNdl?zdh3*@W4(PwRYT5nfZn-rp`Q<`)zCxR#7G(>VK`#&W<vnH$t0gF^QLA^BEnUuKO*L;GG3?e#kLe_DYg}2m2Slyk?qtLt^7;|4;iNvlOe*$Xy(%y{hx47fKuO6omY56-EXa#rr||eti4^X2&(Z0lh-mC{WQTN$OGUFX@;ks{s`^s`m8=4jNP%z<iaa8Sg-9edB+St*kY|GFKALt<Wk??ce>8lEDShrpQA3bR!`v+X!Tb|*^NvJ!9*0zxaz9$F1R75@3w4~i{93sxkr7z+h*x$R=sKrMxO4g9HrH;Ou;37TvJR;)^kpx0C)L1pCMCIPe81IM=uW`b4iOJNa5Ea}SmGUsZ>|PALLSFPsPM$vq*h=laFM@H0CAc}@sIKeuE^sA9du(pR!N5o1#(z&u3v=#LH`4IS%*qz^NW@deL3Xxh%%v`fM_vO<;)d_Yv`7stB;^{^?4}+@9I|S^6KaKdi85ZzWUkktDkp&^(*ui-olol54jWm)mbZNdzG%<mdrYl_B&2Y2Yox%rL?0JRTzPNc>0!at<0t!Zk=6wYy2IRplsv+qe=vux5T7k{HA7bCFSUwsHJ#$GX;*K2zW&bavx29Fme>J`yR6x?w1*=c(-^OS5dcJnMv@By8-MhI_9{cU<uQ5C!ZJ%10*({W+#PaT=Jssw(Y;p$3C$6bFEVY9>iT}{#*okH$ld(LKmV|pYe25mQM;YD+V`#cs(?*Dy$LW+XjEgRTIHeC~Q#UA(Y%@&8(bKU&SAjI@9$^1&f!5`q>pG25U~BCaevDtE=5lVjZ_|x}L4x5Y0|WUZ~#|0D+#1yEgAA=qrG894g&z11#=-R4O|)MfFyaqZU_Hn@zQ}iNwnX04-j<Fw}^z7YJF$O$nZYZQ>aPpc`=Xl{-8jITC}&(wgHjL$2fJ%>+nR`!l;j)@I9_*Ydq$F|go7->uQtCX+by%<|*|aCUdq-KnrB*(rQ;sFb;zMV$=VUH1BnPI83GIuxu5LVd(JV!11-JPXQgsISyadA4Nboa_|Cz|Y*h&2CW&E@x>HEG(_%u}y_(mdvt_8cyrl0?cR?bB-i!G(Ul+8Tr~O=WZD%9eVJwqgE3f@`Q<yR{!ETTu+o_j#iC1jT%MAEtbWWUc7tkn^j?d`pZ?vo7$f$o5xJX4+mrASr6DPi`0!W$)I4aKiC&Dzr}}mEv$mCI$8AvNAm^2r1t9$QKy;s+|r3u+(Az9cl$TVf=h!Wprx7<bGLhjOM8#gZ=kfh;sCD>-{mR4mH%%CV{~EUR!on*J|{D(xXx}P0AVL0_{ac2(fpve{8NsScNpMsInd-hjJr6NydnhzPQ!sg5+wiwN3!kd>}2Gq8aDXA)IW;&r)RzX3GPo8OTS|4!f(m+{Mdl==HgUMbzMKB`NT0JR=kT$^i=ic-QMie-xGCHnt^SNNBajiK-=jvHVPeM;t;J4f><ZX1rZLI!?}0;1V$Hv8uI#%3l+=$DrD;=(Ia=zn3GiA4n+~u$McoFeN|GYTF0hRO7TufF?57o8TV4gmuy%_fQ6Xy&CVcnUSWt11gpBp2bqJXbfZ++sCSAa-H3iCsf$f4yFjn;Q&A@GL1&9Hs0;f46cY{#WGB#z4H@V8RAHjbM7Mkp>ipgAh+tr8shlzK-UNS%UmOi2$65{S_@+ByR4El>AfG(tTBVO#U?D|EwBF&FL=JHg5MePW6G5JORj0YS0VM1rCVntI2&x9C@3c_|Oy4)j;4`Qk&@oqMoe8&~lRKr#xoMElw3Qm^?d=P+!S}EdUaS+Rz|WXXVVACXn6fS@wD+zv_=s|NuA#k-lQ;}W{=sP$5kj{rD{UgrJ<q70r2}7LZLC8iyp`E9zo<eq^g8H!K9e8nT1U^L6h{Lvm6Ie6hu97dZAOASQcx6cR)y#cz9kEy646Cy^Td+HQK9q%F5sYQp0E!kXlO_C<_O15qiT7=b>T9T!^dclx*i0*#N)ScQt~#Ur^Kjd!~qlJuE(f;8FxxLGU}PrASDI9W6mgRge{G_7b?P8K!)iGkj88H2H1PCHr<ANll4L7r2ywM^#9@kt|<)`+#~nl>6L8IhR7KaZGs+<m#e-+gtVWWspXzg;)lY|j@Ok94tJ&T_Sw&+U=|-o%Qj{k2}ckMRtTaSUAJGU;NODW$)aQL7q2wskfp9;^;e@3s^2L6BZdUL`EiXdeAf6CZrRWi*-=Ra{ghIP^sKQN&&V2;00ht`1<K0Z${lDDCD>9)L1xnPSYfJ!y5a<38s|?sAYG?3Ou5&b)M@^wUxYD#r~@22GWsOTT&%;xKC*e4wPtZWqM}8PA{dcms16vEB?BHX0@+BguXAdePdqOB#SsZq_t5-1Eo#YlY7(Y+bLBEM>jpGvp`#5Q*?SNlJv~#Xo3%ZNRaV3-AALDu#71}%!Pa(;7&9izNip*_Mh4v5*q)|dWIkZC5-<?ME2Hdl+ETni{IDW$0PEUek(4giL90&M2;~jR85urKoUb@{)-Diln8~x1XTbKasi%F2g)jY1u}S@cj0P0wit^_|WJ{bxgdiOv6v3YVP|Hx9If0R>Y0x4$<M{S39b-x#<R40|1rC(@@bmG3H!F*Ub&rs`)ikx(TgX=gg_d!42tGw>%-j&*Sv{`9Gr%SFS$tK!T<U<azORq~9OT%FJ8`OTDcmwQMy161U&JYF|J=sdpC~qi)vHrbIT$E>SU7nY!G!63B*r{V`GY8S*itpWkZTlDw_7`)tj4}mLSgdVC!k^5*dtJR?PQjI7p%NG2?lpDTiQFKGRL)xfAxD&Dz6U(RSl;62hf)DQmv8`?uX3;E6J)@Sbert4T1I(iW^ZF^IW0~l2wV<ymz9N3&AFm5Pnq16@c*m^1_95G1w%k7AEZc!(NyaZqALy6(bjcUjD*gY%S_})HnLG_>TbeuqbF;i)b0j5xXsNNDS!E2I}?{B1id_(AcO|<UEyLHZVHH=s4QcbOh<Qs#NW1A6)l%r{Zx-2f7!Dc<}g|I5_jTVyQB#z=y*Kb8eMq2g=}gZHzt?zG2I1)v-msz$g&e0J=<98JcXpj!|Q=KKykZ>S+>o8i|q6w+H!`Fhw4k2MMr~%<O!iDqVm`6P#eRm70A6yi{CRkNXD2z`Tx}1DDSkVE{xOZ&!<}+=CXECJ2NIl3+*yGgEi&QA?uH|JcHOvu3tG+cpiNY1PcOfGz5q;>GxF-)J_YS^W5mu@i1dWl`ypfa*-p98ULHJ4)+A4B+Bq(0s(*D)izH<5CCzTf<5lFpq3WT=$=WN&PehkCZz&_9wPhouWyi@(af{0QQb`RV+-dbpJ#o9|4H~|6w7z7aP<0QKcNFfIzoRLSBSkQ=asxfTyVro{)Itd<rJ$)aZ@5E~8DB;X{BlY+dJ25<1+7fTBtcn4jy<iY8jh9<YP~mLkYQxokLV2!36AG8SsKR>8U**balU>sJ>vT?x`kdvNF*n<yfKVkSyJYyvNY-Uj)9-a?D0*LOgJ7`Xo}z~pf@qz1?feh>amWjWFE!Wz<)Ftbd~cXh?=F|QdsJ#-S}T2UVC7`sK&iUDLPS2xSDWi8E!0q_KvZ*{EjW%`gYkQX+I-8STG%tn?$jANy-n99=rgP$Iln*QS`$`KS=93T>?9B6)h*lQx0S{J+8)<VNNN`c)RxMW4+-^!+Y!6M+1s80>k;V_AxCB>8=S%8t`z{LaVdV?HhSO2UJF2Aj69;HM=p_X$<dgf~tD#eGL(KF`Ez=KnTb_55%C;#qGG$3$X1rP0c+y3Ji>2kGr%-@PgixdJj#63>RDasWjJ2#<7$$#~|m<2>v$SE}|iKf1dtEs}6K}ADWp$2id&g^qcs=5jV6(=_(>W|Rx<z{#wW_eb>hhyT=JGqM1T175M-hnQL_Fv?OXr`~=`yd-g=`j8ev5u^v<0x$jC=dP~k2m_ELIj$0b$MnJ>@o>}=2*Ufq*a?Q03j5SGU1c5mNrf;-q~MsKv<<A40k6;{Z+X!2ab_u5Tg9nNAnl8#j$wFYY@+{$0|`R084g^!lqc0fSZ$`9Ufepw>fpfnj*&kD`O~PEbn;(3oO)OFy%+niPCEB)AKgD?J#^pM}xwO<e>m7GL8h;iqCh<K{>*0nf*D1#Ck;rE&353V;s$Ac|i#D5`|a(TY8j=tfyl8=&IA8^{*shng4{O&qDM=4a{Mp&5$Y>4dT3fAU6{%A*NcZ9nlAsbb=hBVEq+?7m<~LLsaRhpvMAnn?7e<sZPzqMPls&4q#`d0PD0v?pzx9BG{eM?f$4KHo8($rkX(q0uwmj(Z|y0c)s#e#ARfG7Pi~!lmv)W_|g#u9M`P`siGk?IDcFZEiB7jg}PG>d?xJrrH3DH2{6Z7n1(fMQ&8H}lcXCdL8GW$@Vc0r$#1eg{9#`@zL?2s0b~OR)BIhu%$h3B%nw^DbM9UD+Kt{iiBvL;*TQan2G>b`O5$9*u_<xmziQ-MN*F7`?uV_yQc@QXxl(C85j+=&PrwK~HknCCU5kuqv*|5}u&AqM@mL+o$<*sYQpFPZ6mMHh+BH^qX1+`{FtwlLDzLwI$$>H@afA#Qwk|?~=NlP86eQjX%tJ}v;`eNfLX--$WIs24q0m0zOGlx$t_n142WN9S;2#(XiBdGr*LC=U4zXC!G})ct0u!m!u`}rSQV(|-Tfs$$emn7xJ~Z0M1WJ;k9yQZ^vX3+S!$}3;yYQ&9O-wP|fHW8ib*xWjp-_aLV?S3Irk4UCgNqd#@0Zl{MUIdiEni^50JeXGv`E2qx=8$y9N5Jt0O0xNsP=vjYswuplh{~4K8;>ba>K9(1Lq>b$>QhyY`bvR_ywE6v<7PB7p&FbrHMp$6R*))E{XPsMxB}l4cxB8ZX#v339TFfo#jCe^d1{mX*5#0iUxo?`~1)|Cl*`CX6TsXsRLT-!0IEj#{%|Otec?%l=X8r^1~zIW+(R8T4{3_!p-fENx|71KniyofzC=3$7Mv`dkc2E9LLC8FV~6c4o`$xwQRill>0QO%M1d!ib)~Cc-WXc_!*6o1V0=A*EiS>xvmZWih;#eR*`Uax(_W;0XRNX&Om!4?O^sm+F?HvFHU7pp4}?7B$Z|2&U0-!l0;(M54LRA#{n#6pazP2pj$_1XCz&8i=@(RlNS5ld#Ht;w?rWl%-SZ8CDF8Gs928H5NNKNv<~$TNoPPAU5ihDiKS007E!{D;u8tN>&)JXr~~r9GHEAvGLGKTbTX_Lr6MiV0*w){pC$(v&PCaCKGfL`gV{PdwG{HVaCX*{97ZQtn3L>|ICr)G9R!#EyPcK#zA#1dy{AV7?PCNKV^m4lgX~`3hU0#^+uZAuO>Jx!`|UHm{u?!mdQKD_QbeY7!Ue=2L*E#NP-kg<>?~U0(TC(ap@i{ZP`~#&y<s`wenxD3T!Wx}UzgDyK{@~pGobxtEq81%2HdBIjWLj`tVw<zB8AaU;)2{hUG29HM}E(HD046mqvAvfZs-(pCNyCjFq~Ty*4E1%uhTKjrk|fBYOe8Z2mw-Oc{l78cW|g}?t<CP@6emD9CCj0TQh1(QD!{NT3hZUKVyQIDx5M+C>c?x!eSwd*Y6XKAsCaohp1+0gZoC>DaHuC(e(%dLoazN@1?C9JzSp^`-9=)99`rgBWktczaD1}NM@zxdFfCK<@iMEnl}_rT+iCrb*I6`&;&k&uj1Q<H~o7}&|V<EyA8Vuvv=X&C?yN&1ou~UrH9`ADF`H<t{#N1RIsGduml)u>ehAF2o5GmNro`T*mF72Kw3_~*+=Ok8+uEzyE4dr3Ke%(I4@mvR6}Y7avNn0tF09^@Do^w0lO@SRvEnXXE_)m<;Z6HOYD8@%0G-9>$CzSUwf<nB#@S+?yfD3?m&mU*+T7VWNI=})U!Sjui;zF&~8H|!~C%<930?q=*`CKunHl8Cm432{3;|{CE3u>G6+L6CE44NIVuWZB>hi++BA7Q<`K)74S;QR5LEmoS?q;F$4cz!l&m29$0dLc7m&?rL6!zGCMao9l;vYu<eNH_K}E%~?=~YK40-q`4|r>F=+FTE?h3HtEf<o604^IRp9{`Tf>Z`Y)8Muxg(YdD$ZntrA@ql?f;6-c^Bcx;Fd!9iDhNINWl#iLD1E4}tPa9IYFG$%gCH29cZN6?^<w?Nkg1z3Ve<|vys!(@0x;SV_h#6^Un%h%8dL~5)@ibfeEsx@MC3U{Q-?Xwx1s8%r4GlDzY6;cua-@Tu{4}ggF-R2mH++7i{!x=#Q-j4gKzp<$+-zQy9{Y@^j`v!NrqEIH3DH0jO^yHxL)D|ul@7p40JXxjQUl)@%7VZS$m1LVZ+)OyfZ$@S&3gX22#2bWt2xiQx<<?S390PWVPl$RQD*zuu%ya{Cs`~N-22_VMGWXrt4#!62fbQzrFjpxr*ROU=3C2Ad2phz6=k<+FbSl@G}y(pIr>Ekz=uWtE(&Dh-DNc=^!TCQUHw+20b!!Ay~MS_~q=9Cyx3>|H|nq(=oR3MI$$KCBeC93;2&WCxi&Xr8<O_)Ax8l_X8?IT%=F(zC8mqHyN-@dWdBaP}a<hV89ZCKfx-ETGc4F;Di}aFZQjv=v#R>J^!2!c9l<6fh#x72=S9eGU?MP57xX*v&LK;xz!-Q|0MQYe|WfGw0K19O)qbKd5T>%ScFaM8ZVT13%QXp{HbV~g;6BLy&cmYE_+cE9ve1taDS3Oj28&OskApfG!*<YA)DhsUE1Jg3P1zPv20b%Er<syyAs|aw?@2P6&@;|E1%m~cOC<$3#1WcI&8d0QQO5O|CcHflKv5UG^0UBCiija*OAfJP{7+=oITVFfQ#u3;QeZqORYRo`zdr=p8Fp=fI<%U3yo0mXbhOq;P<M?(z(^EV1(_dmE;~e6L{!GCJ>m-@H-w3zEpn^`ar@=QA%=09y#Mku(G2u;ID}UEmlx)+pnO_(Rr<hmdba&_9WS}sT>tQRX@~5qnQAsnQ{!Kruz7p)9twN9>fQ#<7XqZa4!WX)4U`&I(%*F;k^f(zKjvE=}uJ`cia=TY?z1P?+?P0wxA6F^8H@5(tp!#3{=QYwQ<kr7eO`6U7Zb(7c1g`xJ6{nOU5dvT#Q*zLzYh2i}(nl^P!m;u~`DP|HzfMrM-oi7w7ottmUr35x$4$0GE6MwLP5Rki||XOEv|X2|nQ?J00!Ra?H|d?gBOL@);cZ>`iCR@z)NV^Q@__V|OSX&yZ_5&u0?18Nw#C17{YIweOv!L<(@L!sbllnMPezSqFaBBGmnlKzx1`;Fn#u^BnZ?1`*PEgCb!80j59zZ{c?oiP1AGr4=2;1<s`{j%Lwb?tC`5f&hw?=Q_y9h%=|SYA}YKtW}^sP<IexNHL{P@({jQQR>|`VvKHHf>kT<&}7g$8_(@bC_H?|@2GZXJU^>}qRqa<%5ZUXEfZ;_l>cWyFXQ!BK6fnOJI*tW;5^E&U6LEsS5p<xw*yJ><ymZ+<h^5eXIhFtxZ*w@7NQ6ze~Z5_Uo)AdrzAihK5Ejp`eAzuukZL>N&64<)y5Z_Bo3P$qj=&!GF}NuY41(uDh>5rXy$a@U<Q-2kV3uy6c0E{5d1hjM(7}%tQLb<SULkoSLiqnFJ^HGK#eA=MZmf}r5P`9?-hAoY{FfeKOaGd%=vP5*QS9j>bpOb?4eTQ={OH{G+t?2D@H)XLjCW$AkUg*#qO&!lyFU}e1&H{wq-Lv<<k?|@RK&XmA<HpjZ}(Op+k2vAiyLEcG={jHqHZg+6RL&dm{!fonE|D^e%L(FxWic>G~<m*>iTP^~@hg0^tT}V7)G${E%UM=+GRPPBs85!y2V5?iwkvI`Y4XE}@eU1Aw$GRE0eKY8_0Uu2fqCAo0*!VnM-LZ~Qw9#zvWTy^x+@bByQ?88)J>2AqT453)^seJH)}x+ytJZ-0E2J}+%_i)y=Cjqfr=)J|&0M=6W0V7{^n0Vlb&wX9V3uC`Ii4B49QS{B?b;srS(b|yfbb>K!zMHl8z>LqR(WYR`Sb10$*!Sog>ypzTMA2Ad!24tveU|i5G_p03t6E4+7Zd<wHn|4uw2;yzzbb#d8cu}L!zD%M-cCU|5C4J+`U)M4bX4E-_7H85uZR#WXAC`^}>!94AK+#pTm7<G%$kI{he~b3Gh<XRE4KA5vSs&wh?l<_7)7%6Re1~Q0eEz(#n7G>qNGkyl{^t_}UvVzNqVEl3t7{aF6v*<68Kw?9lCE5{`nlwJ1E5W4Eo1g+Usrdanf326A}ddmS8Uk&?7fgK1*boC2(9Bt(n~(*bS)P1Q;R;q{nV|31BW3Br`wG{RY+)2t3hLNi_c8<u6K%$(fb*{evF4jl4C}YS2d7$#w>ES%VLfUIqwOQ-Ach%OEm}6QAQF})0x9`)pR`D`xt^zEO!omt>cYDML(ezm0`@xOZbI98>$?L3&3e16CdxU6_lI;?FMTlEHN>4{a8(sCjgIp^*KJ<NFehSB3YKNybGV78*9AGx`#wi#>)^&S|iPg1vY4Ri6Z_-&}f0PjTq_OOW2v0???6oYtP<q9Qv7E=wZy19~!3LTeh;~4+#=~qbKCv*4{B^4+mV}M@Z4w3GBE*3wT9<6i_?Dg`Bco%FXMuay3H&TpBw&K#RZyB~Fs|I_eP;6(u0i&*)q$ZHim6O;lw&(qNou%7)$6a^gEpvNJj&-_D40!G-)xCqkkt!`eHji}-4RgqSai|8e_gNl{8MS3D=TDY`^7|8KS0hJf|k5ux+mu8_PD`Mqb!UzAbl?rYlBy_I10F>=o-Non$-Sjh@&rj}sE&=+S*k_9~6P~TJPds;CW%hRaP$^J@Aj<_GafpH7%+D@9(Lmu1L#uF6FXVTF9BH)?KyKzEEcJTN{BQ3z&VN+QfQ$HqCXni*(b<<XgVX;BPSH!T4!_Kq>8YoU}KBkc8s$wc!BVmt5k%&C_P0hS|z|N-N3B9Jw>tI%-A9JEmntv(Gl}Tgt?nki)4k?FE?Lqkd$!eT%R<@GDQ_ws-*o$WeJRzcuE<Sn%BD*3wV)zr(auR}wp#Oj&Bro0k2oxx$(s^U(c@R{NqEhqf96w}$40v1TKv3@oE_QJnMvRXA!Ii4edn7lOEgixkIy_a)WmWThB!_mZjCAmypv~O+K&&i>C>5{JeUvTPnxZ2q9I;33g<|{m3VbD7iu+6yL2fAjQ(t2%1?8+{cTmP)uf>)jDg=ujOX2+DxA%3c3C7eWUV9yz)F3U!Z<qbh1PCj||Ch4cf}b^6f!w(qP4p#ZyVVLV#ggGs+#n=)maBeuI12_I?57C_&iI49UhG_Qny)K^ml@?&r%75O(4ABHd1NW#OB9P2+R!6`4qO>@E_bIkr2JhzwROf|kW08CE+0^uKTJGz)p*{*gHnXtTqh&+7^?x5uAvz~4LE-pQ!1M=XUrE|GL+sXP`Lj6N+XV$!HckNlPgb{7V(Wbj~b@Xy>|G6&?DdQ#<rQ2<^KUTFEexvTb7DN<G~S)L_kmt7B;h+81tTv@AmWF;<iH8tq-GyNZkt*RM>wtrq+Q3IKdmvMqyD$w80@I_gel~jv*yd+Ay!+qG0o7AjbuR97a7xim*yz7Du5Y7cTG~;$ctdGnlni?cgum>-`A^t%pA^1>#!uTwrV$K)NIeK3JB_rO2ftY#c4ao#i?O@Q!z;@+&%$=}EeMLckcnREby_@Hego>>8m3`k277(-hc*<eA>kN4C^U&v02Z?{CVXIGo2(^Jz9fTA#s={o>!YoJ&H3-3zM!IDK79xpYT(i4{XJa?(-!Bb#IjOBaF-D3{#Y43mf@RJ;voFLym+5LyY7eV6HHBpaZ+tg~V78Jsfq#6Z|xCG&s|wJ#V%dRPS_bmQ<=hHGhgwPrM^9fvpXpER%5f>-d6k#t9ldh^KIvH(QSgMy{l$XkJ;vZn0GgNr959vr&&?F-2MZEJ{t9Ewbyf1Ok|zN(Nz8~0tqfm!}*Dw{B;A#P&P%dDwaC%#?}ze?NR%Kf$UJ(XM2#T^}W=siK2u$Ny~u21TakpJiDPV92a77)&y39nm+UAL%$xL4v0-+}bsmGisSTMBG0;|-m@v-ZWU&0`)VDy1vq*2G0Im-wp<&IH;9*L%u(+^p~xx$Qa+)HP!V<;Pf4`VC(u75M6jt!Ox(G(LG7RZII!>BhazmOi{`^&qqbiq*wdQ6hy5Wd(9{gaqY_Cn7QX<H%){$|GIL?_J9bmY_jOhJMH58lVUl(wvztDO&fXVCdZ-g5k0IvZM({5N5K9%xWY+epRq|MR~EnL2UsL0u)Jn5j8I*{I!&>;A89yb>~ja)0EdX<(<nr81j-L)oRoMherW|G5EZcf0;kUfKDIhZk|?S+|nYow|H)OSTWui@HZ+cIbO}kZ-WeKQlv(=qEQ!hh4(;tch+5G(W6J#!X)5cNRB#@Kxz%5A|=-gQTYt1${X?(!C^jxL~%wtT<yPSI8Fkjm6SRw_f4)q#~UuDy?}Y5kRP(Z-m|Hg<wF2YV)Ib$D|OXK9-Evo;yxW{HZqBRH9LB?Gt2_B2muzMDCvd>U<*0&T4GV8FX_XAB&`)r$dF(d#sO8_{dm-augL&v=Hm-hA8n<kaWVeh;R#^vJ3jrwY-sg}H=`mUqXM>12P0-AbUF@!25d)ARYiabE0+H>=x#j*x0&M&*XuHUC#-ajsYK%TMuD;G9Yb9G=sayJIO@|8-j)$~Ldu4O`16sYu6(Jx@ABF}=JtZ2i1%plDy$4$N8gtuBx)L$LBxnkjL^X3G)0P<*|ut?#88y7!dNStp>uhZhGeRbH)D2zD#HdTGSB)Ei&umOU38zp0NYsyLw6U&BO1Aw4h@&$?@R0O)2C)eZ3;AtH4_kLOqilC?MV~_{bE2xkfnfCIbrP&0h)z!brumo2Ztm@akDf42vvcp-;Q9~nl1r;BMiREdx+OO7Fu+~GYR@9Ml38tQl5Z8MR6L1;KxFukj4L{K<;M^U{YTg7IPiAGPegj9Vysy|3RmN1TjQ%+y<PNBenW7jV)j0tfAexRcumxrekj}QqXN0LoiY5<Qwx93^4eANUm%@`dU-hxd{%r>@~$;7nUWT(xRP>0le>5|A1z*-NxGizI7va!1C2OkDlh+C4OKk_*~@C{Eij9U&jEnIYJ}eE$?jQB635=CrDUoOzy=-uD8EH6ne}gz721{0CgSOsOX<fdJ4*0WNNZ-3NWS-n}rm466DNyFdjME;?Lo3XWI)cnq3t3(rf%>0TgEPTU`SgJBOabS2f8xq^q56RH5ex(J0CIYo#5D?4p)dgHQz>_KihYC`kkBWAB(0B%4X)#?l?|HussV$DNu#s`!ivVVaTZn8;s??%6on;s_GD!-;!hwY0g(dFlF+@~Y#~0uj81LzqfBamKfguEA%+_A70UHt?76ahmXO2apwv)DE@e)4Iy@&cVq|cRPRsfGJO1Gl)5qs~@_zvvFgBitQwu5k)ZoGi<k9*`=kHgv|q@&k~rt?6R;Th1a!-VbybKhAiUzUmu&q>?*J_Q^G!?zloBr7J`3}PdA9EGwTo<)o{tN&ra&|^bxZMt>Sj17Yv5myaYb3Aa}{7EO`CU&{O&R2I8-sxMbCLGnJAjc)Wy>kx(iZr%gpaBfI^li!-;mu6#|>hUw!<u2t7%j7_pxH_g=THN`0lz-*~#37~X+vrWJF@cKCGpo52qOBURGz{IdS#*k=`6HCS3(y62Zj?Z{@jLfFI0qHKPst*eF{u~2Pq;R+?2pOV9CzK5$7f=i67E$XrBxx66N`1tl8XE_n9dRGPq$T2Av*r_PO<Gbmk6^g4z+72Os)Voun_INxkU{{F2=xScugf)=mEH@f7Mq2uud7-Xc!fq70mf(szI*lR3dCeb2+an>^$TI<Gjt~pPT`G202HtkEaHg7%AvOf2q*$<mSMKnH#v{nJact4Q1OPO$9b4CP9)|N#0?JDQfRxQY=9dQrCFNP=aO(0AG5-@vLYjYl1gRt0i^~3fR&l&9Nlmfb^11@yNH4fz$s$l3*2U(nl!D!cc@$v)B4u=A~HlkOQXJOC*ddP8F8=3`v+PQVWeM?ZIci=b8k}><KWa~iYiN~UHwicjPEk!vl)^<DVx-jS}pn#U<&Ve5aHsXN0=_<Og&~ArlzS<lCr!+v^q`xsED+W5we8@{P5wiz-OD<|FrG3V6zB^p5un+LY_I0Us0|yz9+C7JGYKu2ka$<{>j{dNC)0~b^fX`z;T?jkd0%K=*%LxDK?CirK-Kr6+-Fvk<H@iI!*m@X=r=(@rk9Oz<%53oYR4k=K%l2*bQb0%`S5a-Sb=9Wc9h*pp!cNZtMmD>Rf~mE-;Uh1HeQ<wAIZ=F0+R(n1=d&ESr4p&K^PtNl>6yL_|bthuqtgd2K9(^k5GD0OA1X0IaH!CMGX0bA!(A;=X1!k%;58^BO&4^+-m}!%zdYM^TIPb=C2vvzuu|p=C~OzB#O&|HwP9-Ja}n5#m(Zp5fp`oEvxAhNcAql97>-v1GX5P%I)7iDV*KNPwB?5KXpSP!ftqN@>EHOe7KrHIZl}h@d(GMxZ#0LSYt)01nEMGz5sKh$s~u7y{T*7|H^nU{IK4BLW0L1qZUgd1U8oN0!@)3<WeX(NuUwl-C}Q$AO5qY3$aRw@qs!a}j~rto?)7RO?O?7N!9kmZu5Kh6m(%NH`mWx-{g<sQEC@IT>GjHC%5Qjm%TUZ9HF_d{CiwOTXSPnl}+F7k5{u(p<fZ$=-hYfEX(GC7HkTnVIdr7sgy(HJk4nK4^d|BW#uGqfyx*^QlL#mk`m_!r9KNO7Fi%Jy)-tTDI-!Gqy#g52k_w3S1NoY+>J<sHD=*wYii=&qB3D2Z#31cy5%>c6@g!v@<Vm|1FyIBse1c8-wb+F0j1HgGib-K;Y78>Gl0Uk<_&hQXBP_bn>%3T|1N8xAJ`X_&~pQh^N@A@<(5qTw&qM0ZC%%K&1&e5;+(ZTeZzdD2+$4lfab0Ox^yy_Uy<|*tx^|DiAd7IQ=;LC}ND>0*JipOg-)8JDndn+myNstEFkpJoZz}<(#cifxxVMC@dB|#qb@*ECjLKM>qSkfg0pI`gHUtL}O)x7n`hHjKNBr*d%4HwNfH7NQ^<m!x0s##Nb4+i9!acQdtI<Wf_Nt$GyYZ=Al>?eVB`R8m2bae|x*Hxh*a>Hm>RKzunH5lP@k@FcwEZs*;p;G{l&8yP^0t6H|d$NgNO=SVgj-d7MYL`Qjp>&2w*-9icMu|C+mVqGNZn=Ox?KysuMLgJSx8y$rLtmj~lT;(hn=wRVXFE-?5dM8aeY7YBs=NJpY~4A0|4xSnFgZ0{A5IL*xL#PwFyy0M13aVI^uL6+>DpUT>Oc-rjt?ZS?5v+9#g`XVwTZf<5<oE&d6`EPd@dRSxLz{HriY$9&-F!oU9UZxBeKCF~Nf3t;AKn_Yl?(x9_vz~UZ3JSsiG*HZZ2xb@z;~;BZddtjMzguvyuL*fTlxmS}?Ht0WmzJ8Cs>SKf#Y>mLz@z!LmqedxfBc;3e_{MW`}D2d1p_dp>a<HCpW?_sLE=#h4j+XJ7NrnKu<l3%`NOPHqscJyl!W&5sG(#|$3|?TW7$+5u(RnR2a9X0#P&));|MwuBVhm#4vtC0(QrH%6bxL4ITN=C`AhC+X02E<A#im!WmnSvfvt~#4<F&}Jd4Grce*b*6nIdH5Gz{t1h1zAEStAcnGv`C<$mK!v8gsJ@a#@l_7;GPOWyCW5W*;f#;qs3#?TVTLa_zV|H_%3(^V{K0N+^vjuv^y5@@B*i8Y8A5(IU7k3^b*jN`V^%21$-aT4YtgZ_xX5f!~1iC56hC%*R!qcV$WDFdBvS!{|j2fn(GX?P3#9sJ+%{2{eoXS$(%DuM{ihh-I2O57~t>i_oqkTq3b7p#84c7dloB-P6u#m>SDPs|yiW65HR_)HonB$I@Ym!0#Os?<;hUJSsug%z=lw2jDv!*|3uV-^e*f@AetYXiChmFQ0$Zz5q=)gigAQ#=Kc6{hTsXO(*$S#-{?zzfYzej^jX8GJi80oql)cBSPm68DEtD6tYRFy3$j>q(tZ8q4u3!D|Ma7>oSZ>hmt^$6a6Bt^$m!;)YwJi_F7CnfX55V%p6t*%9<kL^2ZlC2Uk$(feM)l=F>Z93KkN2dS$7bjMF873_8lS0+^^vkvWKwY64LAoK!rifq;}{qa^mvo^-NCA7<!zSf^wRvVq=SOs^*7LxB^1JZ(G2~m-Z)b~-htcUqyDyfK^C9^4C&XEgROHTLW+$-|q=<VyS!}$EccP;NH-Hq}d@AeBY1dFy8hi*8&ICrY`2eu}cwoPdrA`t9OVPt^W<U+jq5ZuT66)nd{YqL8G)wJ?~XmFLSkXYw-pyy?JRJqS<p4;zmh#9a++*~qB1xM_dzmJxJdMUhkYtZkf{M?AW@?nc7$Kpj{cSJE!tj7X=nX(%K6lR(7i0~=8ky$8wD^VU>X2Q|uD$bJOK}tdzcoXA!$D>lTnYHJ>FQ&#EgOM@CO3(AvT4QkHmob;wJ+p3z1_PKJ)|OSIzGwKUjI8b{4NsSG)cW}xXwB*kPE^XmZxitdj$+;NWaYJ^Y{hLKnnj0)x>6zm5H)jGxkJ%F<JJUuMR*q0aQ-jVC)dSQYhQ}>L<@^G7$7AuurvfdnFWO$Iw;8?JU8Rl`QTDE^xbiXv0sTDfZrS%`6qdWMvd)*rae*@@{OmpxL$%?azBzpy!{=D)#b#Q=a7q%p?ATA0JF)+i?>t&{xJ3bLzg>LWn@s>0OV5ZAx4RyRB{*glBd=(#54wwQANyAVQ!=~>U)HpmtF0YHmV#u6h57y3^UPx!s@;LwI=X1K?FGAv55aHJhD$Q?z@t754EdqStV29i-3j=aV0I^hEh$wIL!=(0s$J^$)JN;=As<=dOXu)1g!-ki`+Ine@>-mYa3;4rj?gT!|S}FOLVtYQ8n$!_fN3&NG}uv&Lgm%?#dp+ZfhuW0xsmA6ZfUi#%@^_9HjinN`IbP8dX&g>7uZMX08e)%PDK>u_%FfIE<lLBB+oB#%W#CPgJVBu$|BVq{m@<@8Zi<As8xK;kth1TL0pT&-DzaD9^%v{x^`Dj%oD2SG2+i741miYz9#fJ)M3mO?N@v8(D^w(%5GbvAh3lTqm|L6Bt~0SlNiYf{%D$YWev!2rUU9<UbJLBcI}KObSHr7|iNQ&8rD|Ziu3lnMbEOEJD={E)Z>hUV)kM?hj+4MSzxs8~S@k0Q|SiUytY47PvEJ`g~M@3ER+G)IOo&sQk#Q$yy9WdegMmB-%Ws?TL)sS1Aa!uK>=H|C&>H3S{}NojfMbOS!E*;8~lM6D<SMBcXrm=gF_DJH;B<hnakeandeGxn5Wa3>>NhLMEqqwzHdg8a}qfj0LgM?K;-=Q>DUNQYB3V1gs$94KFZPqyQj!A47<U|IUt&`%FcRld!UdTxX93yfpQRPB?`0nF72O(tw(V$5UQH?u0=r5(9pG;>f=!xL`n93sitMH+TDeVZ@qYhqj#<M9cjKpEW&`5Ob$ViBj1V2IzLlHy%E(k=;-CcL@+S$^{UL?`z3G{Bo=YyNrL<Uv5$X7ClVsPED+6<dnq#=m(5R(r&O7(X(wxf!2>ATW>T`UZ6$LO^{yb9-$+MZ4lTkvOQ<h>nXDzq^M1N21rJP<OKwv8QPX6H|lV6t9{M0SC;(?RS2q&(aS)gWd%l&;Sulbh8=YlF>B)#GsoV(7pfK>BKQ(N=Ak|17xC_xsK=KPCWK2<T>2AH2HfJSrsN9jO0E$g54|7e8_g^*{((5iAC*E5F*_g7S^qUfVgIJY`R9b$jh>`X$V=b(A-C1>d#O~ImH(b|qqczri{1G*hvLWkD<cwFqkD9kf9M%td;6&Dv81KQ`oE&@sNX|*-G7=Bz9&Bxxzszehe?PtYR@H_;kC=qf9rQ5-kM&n`SKmcyegMwIsC<-=q?_tLQMR)rUB?1qY-I{ZUn|Qs7O6{aa>^2@_0hE7<meSK!)%(dLELm5X-f?${bkT%5BzMZ;^ky6Rc-hO?1*BJavc6>oLAsd9Q*+b7mu`gNxa!Kt(v~z>37@SkaOxLU|l$5GbHrt<<GRZ1NUgu6*ujp}2>mJ6w+RGqX-1*_ahiaZF26^13c^=>mya7t~&~4``WA+zAcqT80g^TPC_NYf>-k4BFi<(@xBWJbxJPyJ&q@lNkZ1t3GXd3O)PGytXTt1u>ISd0QPq&_fhqvGI_J`g>riEb^~$9E0%9?DnRIXPF-Wk)zv*mHMZEB-Wa{Bi~_ZE8;-V+BJD6X*@o0=PpTF<9Od4;mr~js(^-|iv`PjBF~k0e%=SSmezh<HKUkgj2CAj&bQA)>YU##Lh?FOH9yKiTG7i~_8NfX8fR(nOT)Ou8^+DiFAmCI?|}0oJH|!L1h^5S253c>u(c3Fh|5JBhG36~lDJuA*7ANjpq>uc(;{>x$o1`0gW4*8`;sU<y`L;UbOrR>EJCBukf?}J<MhAV^w0kD`k!f@#eA<n{gn=QBzs!3Y|9nOQ7IihbKA04iZ|X73v_aOsqL2$+H#{=qPPb9R*$?$_x*>O3it6(+05mX-PY(SYa|=t+HzKP<6DtPE>Uds5%ML3$%0Jk`i7CDBTn4tW5uX*ABXOxSVcnIdA8o)up~|Bnj2U|&_c%upnFXTQ31_iHL0$%5g$Z~%tIiYfr^|zIh>?OM>}`Kltx<-?mNi!2>Mi%dev><qmDpE#$FvQ93L4FH%qk08WVKuK+|wU#=|q&mDXAR%6@2M(8DXH4|FtqHX>0hjRgj+6K#4gF~)W>^1$4zwF~N0G3qiozhbDQO-1g3o!)YNGfIvhyF;q(G&4RQGR4UQ)xa8W_DCwW;t2UfA6v5{>M#MP={h?r7Mlb~GceUKc7(%uQpdA{IWTmXjz<=NmA-(8Y?zDI%=}RAC76di)5ehTyCs<Y0u2F6wIqD`=Ku1$Aae~z%@yjEZVko*c?r4`qg-+p`(}Y6&Df(_waB_}|C{!0B02qS9{n5D3xn>_DJB{Z6OeIJE{}_&%3e#k_Q9=ehpQv?qZ|ZlK_oB}8*z*SZ*p_eDt2PRes+bt31Y0~u1W{NpmP`qsjgB=PoH43$20%=p7Qe3^8xJ&4Q-8(2s+nqO7(1NP7$7$CX@Z+-CB&n9wy#z*}fr1_mx?^dwGedLYJn9F~cQI(lbrH))4TUy5CPfhg!_)(SS9=*Tr_`BnMQJqPO+ov|eCb^ayQP;bq1P@mOHAUQHz@^Tv8r;qb^4HYCZ!-Elx}&)rw$OW$F&I?J{{3De{+gF}zy+b~OyDH2na61~(Fi%Xao7lO97B!yDFf(~~zcVoRvF79^(f>YW#n0!FaarDNMcTE!4QA_xmoglrAG(*%{gf?t9@@{d=Ma$;^3W8od7H}gKY-`j`?a%8T(&7h{OI29UEV*|z2;H~}%v`u_r|(WN!it~~Mn_wRjHc?_7rY*#2L#jzc@*nF@ib5gki5eVbIDvDKSuaTXL9<3wJ^Mg50!%T)4l0mK|3W6b{(Mfs2dFj+D^S0sN_`Vtb^m;tlgDjdO-4tQvb|!{p94-l}!TOWdWzzB<BA0Lwy=h)sBur3<!?C(TYaX%ag!y2o&Kzb``$>5aqxyg2&CuaZVCFuVy|RIm|A*P&(5pl|buTy7>f96r)3m%xSos6Iqe?No*Ch?_D>1V1eL;*nauOgO+!$l^=@&FMBsYn?mSTWz9tftsJwq{=zKFif_Hgj%nJJ53{_c@<+1B-yA01=P01KA|4k)){5S;A+@H;$q?;2hda5%dCP7umHfXOA=%-)SM@SE&s`wv$hwLbx5O5wfq<k)1yT?|J^nD~185%ErW(^n_IS;zM*w=BtB+MeqhtWF6&y0ZROP~tuO4~6XXjruIsKz%?;hlSYiM9>T57$4=k-t>c1+=}Q;X=>i-70Nh3HOVqOJ#=C66SGVSsrfo{{EUTsW)WL3`0ZOmcS2UpYwb&v(mQP@y@wF6HodO>m<PWwTU6a%WSAV2W1Uk{C*ky>sJ_wNi7C)mgOt7J<!;@d=Rf;D&>W!Avz%x<$cyu8vufwC!CDnAex&*=DB*2pd?da}{EtmbV3f?GgaeS@!2Jskmd;byj@KbDCcr<Jli>D@PZ~4Lx;^i+BD;0dcZ~)<g8rmU|L>&1(!q7(kia_>R*8w^$7o_A1AcARN&XNf1xnZ4!A|8ZchLfVVJN2~djIU|K&Am7&RRr$#-K@=IQs2}2S$+`=+of8bM^edaQ-w3#z-9y7Z&r9n=;ip6%q3?i)p79Wj%TPIHNxM>dnBFcL9H2Dx5tc}Y{8(DdkP!5glL{>xqOWe84Y9OwP9*pwh>p3YRXkYWu1$9?@wvJf1UrexlQ!H|p4$V?Y5+b(4fmBrV?E%k>5Q*?xJDcV|P3lT6Yi{rohb)!bdC>E13c;z*804ysWWlB%GWkAG`E*|yHj3*FSZ<`5o=LPc_@?fjW#aO_^lC3yPJZ<W&DeR_hX#UYqQusgNNP~tvT5BV2<F=YAD7ecu16a}GWw6#Eu@xfYANoT1c*Ie;#pc6(Uw7s$mW1NvUiv-t;(r4Ai24Ju><A-Qkdv}gccwH<Tx21r5J*a8Ir6W&`x)PLoNg9Bo=qE6nYMKUg9Hdy*+i4iV{if8FVFmYBgSbut)hX{NzDphmdV4E6&*~Nu)fAgwRmdX(iZuoaD_)E#7-Q+K(XYLL;;QE)PJF=oglvsk#QJk-j&pF-D7mBwk31;a$n3ZOugZ_@wdFSDGe-Tj8XWnG`LN-pR{JWVC5GVq~C%=gT-klp&45@`3zMU;H)4n0-Z?Wb_^E7R^UPj1#SfL^oF};Og<`s+^0fWdOMP3tcB=d~H0BIUqKX6yy<PB6QXe)(a)7%19jG8Ch4n#rx#<uWnvJnfypeg`bm_nAXE)){yc;r}uzOJT$<n`v5#qjZmZoM~THufoW<=ao9jX^rf1$&^T!P+ktgcpn1tF)4s6eCE454XSxznd1W?`*%;9bnXhI<^zE2Za4azSW)~Rvw*8%AElAzs-fzWEX>7+gHc8viRz<{$8`C(~`z4vV)+H4l<w1+>I1h#}c&dgPrURC-F2L7lE2W!aCv-u=f7SoItTC9U+JYpw9Atumih_-o495*$34@y1{czdf%5#BoFIv2CAI~m3JSq$}fMJ~aJS<k61$v2dp;?NxXe(FH;@XpNChp{ErT|rT9#!TftP7aLuUuON3jinu%pTH-7u6$KO8|swRZ$_z;eGdUAyo&Cj%g^zl$Cg{-`xmKZb~0;@&8NW9kT9nLxnlPYIjROml#N2gKR~#rD2AbjMovuhSx*O6)#|2c|E@sJA7w3CLyLDlG7cPs8UCa%u*%J7Qb}{Xu@A)NNv=se=MlBz*N=1X;#ARcPm!Pki#9Y_COTjr6mnmqYCQa#jK>|d5c<T@b&1W5$qqLkDchQPy+&ny}(6I*yY4vPrA~vRKv*Sq#g@p4=ANh+;XTDC+Fqc3$6j;nP$ThH!5?^>pU)*A@{eHsWaCyF?hbZuzPm+d2R|&h9#llFyZsf7Wq()2c3gXi|F>H=Qr#xhExavL`1*mw0B9q-cMH@Aw;Fl^4B_qNC{<semo0!1Sx14HbQBu;~A{#8bbUW1*}?D;T&@|A38p1<fOQ;7$oF(k9Y?LL9OJfykjS8mJl<Y$2s)heSz~|*v-*&qEjitS!x<JD8pK)XGeDIVC%+xA2qo2U4J52X{lOpadPB1Z~wCbZugB!<Ue<Y;8Raf)kkuQRMM7_GC?~ib?zlb${FJ|8`=_xGn&G>)s~J@0d=A?ZFHSd4a3(}hZJlAAno%5<MJ|^1~*au&O+}2Y8V~`%q(wAUcV%%Rathsz+mn@^civA{{mX~Uj!8^__&Q=<A#djB1uK%2?u6df6z`bptBeBXomQ=feTxDCfcOlS}Bqu+M;FrUr>vQh5NDM_9qCb1gAU#=Ptw50$ZVr0g3)!JG&8#)0Fb>piTUQT&T?@TbBky@P3gtAHAiFcCsW2P!YZr;l<|E9O$bS@7AZ2i8?eCPUaEHq9Jrf+n>hHAeC$ofa?J8Y7tstipfR->)m{mye#Rb`$!tute&3&pl;b*0z3Nwin=(XML}sM$~iHbDc%v+k6I4H7PWf(74`#YJ>%EtJ(5EihsHYvtVK`^(1bgfNIvC(b^1hrP~=FV;~|gXR4$a$mH!qLBs+Ckzi=NSRMap|H2MkFZush#jvF%$@B2$`K3WHeRM<z<uk?(a{0SQ(sEB4^Ux_Bg4!GbnFwnMwNH(xQb+3xlDGV5YYThFqp+LqqS91ym<>4S(kJtR)(LI%?rQRo|%yj~t^z+!|EWdmYGq?{y<3tZxC>mk37m<)qAa})%+Ri2VD75-#I$GJD)g;)Ghu&qi61Ihc(>{;@UdyTp9@dN&XHEzXsuJZGwv03+{;O$V#s*QtxbxT9>j~B-ODb<vj_AE-c<mC_=ylon^Y)l5K%L}d$!2n?+Xc4IU7`+k**cA@^q(l))5|vR?KvI9RF$1*w-E@#RaLOm;9qluU9z%ktY{tyM_5-af7w{BxXOdz0KQc}n-4miZU@T~4KZ^DUi)--mKVF)4K2c->h!&m0E9S9b@rKWP|V(^nW<a`uPd;sD$|g}v@B*M7Tt4U$w89UGBOkOO9)y@23v9O7ML$LUw{CjC7VwIo(73&K;UUWQDlkS2G?I>y~NPq_c^6?281zWB15;~l`eUtdxa5XU>PxjBYmNKIQxg>Gq9zI)8tmTF2u++3+CTnDgsnxU_9c2{b!Idtzs9Fm4v*;aTq*eGtTH|G*a27sESf1><d}qBzLGP(G}x9e`>W1@h(Ul6jF5_zxxbei8vBRHt`yqn$39_2B^_*l|ciM`p;WXVFB*ZbSZ%dl_QXxIpBb4TlpSxl4fo&gViNxdv5p5EhJ-`?pA#p^Q7~k6}!z<Nv(O<8d)PH>-k$sRhPsK7k&hm5$Q82vq_5$hpD+@)?JMg=j((h!}xhyIibjZ2P`zIfssKuYw=GADoilaN&m77p+DDwD?VZ5Bz11dWGRTGB)3~@M816l#l@wW9c3CYF;D>eLE~ZOdG?Q#>mhW*jt638j>|gJ{9K07pi2c*zvW<5sQqx4G@<0C$L6P3Rvpqnj*lN!jfst4#zemkZmCA;JVbYNo@G(0^u>>4K`Q)yoGMYv%`XkZZA6p%v2N{pG*8jP_Ys$tw@ED4Wi^aI6eMO+nY0SRyi0@;Z8?Y(I|BVfkE<8gMTi~VvF7Cwc*T~nf~#(4$88EL_{`j*Wl$zfnr?lD)&hK1qH*e*aLws)CG*c?RO;RWJVIM8+|5Q)y$F^6mcpKfp1vlaYS4Z+3*3dc08(PmXwkUB?>dAabkT{Cz2Rt401hz31j+N<B#ouG&e(^<<!PlaYQ;pNb7Mt$Hyw-`FD}w7qM7#^`b5<mTK$E0r}zup9|AO`MA8Ak&lc1VWmtJk^2RS9&!Qv(NH?X^jGQV9n&C<^pC5TTSqv#Eb6#|1hm_lyl6s(%ux0;a*C?+7*M@g{9V4XR3Cm-g>=3UJO_kghjkMb1wpa+G5lg12&qNwJ<rw$P+OE7$o~e?2C)xjnXi?2>@ly){V=o(kT_8z}CR0N&zP_wb$`JXI<~xiqOkv(EvI?XHdOGn6i!EJ1na(+k*xX=0V4%67G^GZRx#7lOZeU;D5mEIK70dCEJH@{Ix;!utEBIyVqUb!t5!>}q!)*Adlz0zGd-7t4?SXJ}q`x_(O^k@+Ht$Ld8hkI)b|8K^@>E3e{U2;Oi2-&nPqzpCDMIt%26<-?<pg{B`1Qn;=ZdDCw(TtfyCe?L!iw}1{-K(Y-QrH79PUnR|Dvb&F9el{CplJVx@t*9II1PC<3r*Tsc%AP1QXDJ3a>PuR^!)j8{{v6%pKwg>zwU&Iefzv6KorE1lN%`i<DB1jv3p0jMd$ZK+o+7mcv4CGHXKJ&IFNNWALKKTcRv3$lmr6ShYeG4olGpsAHA-%@EnZg$`l+2`k#ClWd}D`f0Z-)znN~dv_B3(D4xU{56Xvs%ZEUSdgdb+I&am7Y8;r5S||l+l8uxhq88Sw{*lNA`^6$ASLhP@I8?*F6nmGK@HtR&Yfv-5<3EK-dFpe?Is%>lK5JsqW4}~v>EC-?CLi+gR(sIRakE6I=TQnO)gWpVQ3yAP?=VA4-r`*(olPq8o$e$&T(}0*yA<FRBOG5HGUImSpsbEfby-OU^XkBGTgtTvj_T>Qc=P%^5Ga$?_fQIX1fll^r!O2yYdQLAhEwyio3PPFRW(6f5YEJqnI<+_>|#r7eAz#4S>jA3Kx@mkH4j0P2`B#Y^D^P1NYHPL!DbgKt!IaSE<|syBeK5D;-!SA)D0i$}2EIW`#F*qSSXBMyk}jS9l0-Qt-MnDLp4i_Ljl$^Ef0lSe7DqGj0cKqI<EGz)lVPo2{EVSYpVnPkh|+`T`P!YPH|DlAz_N-=h{6G2p652CTh=OB-jS)@keAn#BUmDr&6zz9njmU6aLkhnKP;Y7TB>&lz!`##gz?B|xob&w<e%mh70ifbLa0)IOLnyR@)PEyXx@-7tVG3SuLW?(ffOWaTd;0v0i3)t<Xr4P95c2D$^-nNA%Gd#TaTN(jLaM8FJUDDJe8e6eCuZ|E{^2J6%TnmL|R|K2qGAT<ZL%lQsmvEa%}<R=<JaWE@zHp_sekJ2VB4^lKu%WL)!^b!WD=73dscKzYkcSGn{b&+j03lVt8j|AkG4O5l^f>YYe4kSw+)X4bfWm7U_w&r9k))ne!oS^^XHiW8=XEZMHDt;|c{N0L}ASZI%06D6DIvX&1;07PI!(xxVW$azR*CP&{AhI^$m@<noM(W;3uc1Nx5TyNa(=a<G6lq>Bt@Y)(h&rN@B(BpK{{JEMd9a{Z^lOw7qD%$|cdC<5wHYm#`H6UzJqXN@JyL%I?Q^7OI4Pbp?{sE6qVfh(?fW#EF?opMlHtOP77F2OzkaREuv)kG$-;JC<JYZgDE_79C^|BT9cCX;Va5T{QtxhP&h8mqQEdc%i}i#tMeJ?xlZxS}A1snq4(MN}Q8ZPO#VSv_sQJt5rjg&sQtVAm#fs!hYBc&5>rSyk?g<hB0R$NXTF~?+N3awTwE?`bv$eaiZY5h3V3PdkMLzV9f0h(j1L#@%)}mH_wR2u-HR3emi*`b__<N|RlHI*&XQX!XdUOwIN`FdU7W8Kch5|bRK?2Vd2OTQdfduDjG?h4xP(Iv8BXgz8l`gAvd1KpF%oaQMJS!_I-nMLGdmt<3n`I{_?j%!vh>%1g5b5JgJa|-@DFj4yf^YLY7dFC5L|!T<a^(QQ6v>=+T~E8Tdr=HRgvecyg*_VBh7Dfas|HNF8d~JHV&)N!u@dJThPmv?>oN{XUq<UKKfo})*Qfr=r*?sl$O3XB-9}?a+$fGj_^)Z%^V{9~y6#<JtK*_Pd9rMU3Ii{OF=QUWCk(sN9a_+uKzqH72X5ysU6PfG$7T}(z35yaE(2YbTVcV?94=6@8@e3Ga@UD?#VU8jqI<#}z9h@i`dXil=D~v#bilwQ{aw>FF-E0;k`t@ggf=v61#`S@Q)*C9h*2vpDU{Mij#;!|tz2}qt?Ni6Q3)aplMVuLHoBJwDqtaZ6T%mIt7ORdw(Dd!>O{({iq`0ilnPY{&(J61vgzFruXts79G9L659%Z$<e4y?UMh8sxGgKWlI(KA!Unwd3+a~luE-V3`gpVwl?qld!EfU(U%nP^gecL`!75jxE-ph^SNqMlv+s2=cD<MOlzU~4O>U1k&t>j{j#?Xs65VH!@l8xcy7=;CzADaPmNVfp5r$n7N6F(nEVuFCdtKQBsd&=?;f@bzg*OkLiz)$iLWl)pu!}7fKr9#u3cGj3InF{zFTq}H_p-}C+(HH*fN)(6&2j+-o69l+SSh(cVBrJM?NDte5x2S?%x2mg=w7#F1aREydW2ZoecPt7X$0mTNVOXAYXIh>?+6ndjt0VbNq`hEB18%jA)68%{-QsIqiU+`IPJz}li7HTt&ef&G4p<DcAt;g&}!WS*Oro*zx~+B<<U9P)$n3R@>PhWa@ob)`mjhcOy#a1?2D@~Ht7(pT<D`^lt^5ft)eqD%|sJv09aH3Xjii?3Xf}&4Z|uV??L{@`;=HIjC&3GESH-CL<(~l3QzzZRq2-AheNc*TL6Z`))`y+v>)HX{wSfekg4tO+6Nqf86YJ^Q^2-YStq2iT1kDr&yMn)+6ZBtc1Ahj+t<|148d{Xh#2XXH9|<8PHO90?tXvUu=>~Dz(K>24LjE9vOb-bpThVq-TwS4VYHOON$c$Q2&sI`e2t7DA(+f1!1Yn0v+*&7Vtju%V{LBQl+IZ#eOPVJXl<?1&KPZ5mX<;(-^N*`^eF4Qb+4F=zwlymgcg3BlIhne9mdMl8&U})l^<hM&N#+iC;;JjTtGs2phzSCx8IgdDjmZ9_MdRd7%7GDZA%F$*Z8$Itgw2!`&(P(OE~MpZ@9_)YZ{PYQvk*Ur$b`XsW0EXyC2$Ezgj!HtA(}3_WqCmv3W{w3+c46`lKA+#yG8wbGnVqE~nR*k;;mB7~zIvkN{J$9%*y4cjEaLpG@6Pb<$`OwX2az*Zw5#s?#E+Wl{&itjpc3qq$4Rm=|X??#gX;nhxt?xv6ni7&=2K>YvsXIXP3-&ET|rvX#vh@yV^qt`#Bw=-FGTUdmO@Qm?}Kg!F*X>gUVe$;s+H5vjVA6zsuceKMRz%D3VY>^bZ!%Yc@zmC7}dE?z2YWjWt?vpygAksb>6OXz<XG^ikz<-VL$FShg%Qpw{rCv>0x0)-Bd(~MvQQbB^VdEf+7cv1f&b2=X~gu%{7=h{k}tkYe%TxhU@Bs3|Mb|k7b@(ULs6i(SF9FQ3QD+J#{^+8SQwn=Cp(=6?)^}!d6v3LP9vWfx2YQRWn;G%SSaB8nV<5vr-gs?l>X=g|2bJA}(+j?y}Wxs8gAKhJgtdL6oIpzEn8ny1yR$Kp{Mz=Ih2qT2kCGEET?$jrQ(xYS3%2{Jm+R$fztZv)iC+*6ZowiE(($0U_DXbJ(IkeNI)0fe!ob}zx@3)oZd#tolp4Rqv)GUOxPN!|-j4`&ii;&pDDcdRaS?5n*p>g#&UAk>*+fr$1Yzb*gf9tU&)oR=KmhQHn()X8C!uS%kiqpQGFQvnFZ~5<2r1Va^<y&`HE49|UZTG*|zfjpL4#$WP@8iA>N3!z3d~X}T5s~3^E*BRH&b{qR#$PNRjYjyy#fRZME^gv-lDWIZxzUN&!PG_ZYqTtuf9Eo;Fkzf8<?Ra#7Qo2f?rw3=UdQq9dtOkiN?*#a*MsZB#g=;sMNTB|1{)YY2S9j`;BZK6N{Gmq5HKO|I$$XI?MqcpnK&178zHhQl}a(h7AVnb!{~lFaZx(x*}Z>#wh*8P%-y@CczYkNd8GmXMk;kf*LB(Sv%>k|!$+p=-t2J`pWph$p!ygd7+#>=-Ul`V2QEU;I5>QR<3E}+pah05EZT56@EiARcaCeu{rP?ZnY)RQh3-X>;swE8h_V!y2*oNxa*bI7v}t$KG>;4}T$PGd(w9qTpZxu?m8%Hn^-_OUMp+ni)J6v_9i5nHj7(0PV2Qdal)EJ%E|c+qF%huq^fDMoM0H;#lmdjURs4W~eCQb_X;uP+4gJHVKfp<2e`p84;ltibz(Lv{u+})q<m-D<dVEKjm$8gcPFzlmpg4A%GD6`I6fCoHIV=S;kdZDCR&iaTYd)8C?)5;LG1N8lRY$8kIIZ(F;#{ThYTjM+XD4S`x_ji<-?YCqE+fP;B@EG|DI*g;F<}ynilxL%4vKlGfth=KgERM`Of5*X4~Dh4U?8Ou3eUwEzl}j#NeKi>(K>Gd5gr~`M@0YzH5FVzPF?b9C@vXiCDXx9gwesURQg1m@jMSh)(&{t#o}o1UhQ5AOYzF2v5G4#Rz3`i2_v1>csqVSNN6zbMWHnAd!LD~n^|6+Q{`?>Y&;i-^WO~tsV_qx$5*d=aviJh)jT9li76<Ka!I7m%0?<%(vMJ9`8Fda?01Qf9m3boAMJ<9m~QE=xL@A~jEixCt(fwiT<^r<6U(|L48%#qxgysY1`6bUeBH0R>)V(}l|mqNUdef@Wffj=i4Hay!!Vp0i7=TJhG7_nkqE(oVJf#ohc}RG+dM1Hdwjo;;Qp?uD9uJjwg7FUPi>5EW(+=KrkXHyW@^O9+0Ieo{V^tX;PLqh)kO*R<IVJ^-d)2d`qWfQLyBpWzaghQ#raiZCmi`mDW9<iG>}dJ@+cEHevqmUf<@?rB7Gpl0R$0|r4X{o3*UMF=`BhnTcY`>^cZ?28UX+x5fCJkKmZ&Xj|hbVaWovwk}MtU0~EqY(uvOm31fv=TneTrlED#37(s*q0WcU4pa}pXvids^c!T=K!cw(7P{rGJYa=B0aK{1np(4tXfx3*xKe2E8p@{C1PQ`Ja_04ep2mdjFuP<Od)Xu(9!^NWwiU@`-770cP0f0j&)KN44ZxS3Se1a7d-c!o)K{Q2HiBA4GP<m3X?wPa0W<)#|q3T+7p(<#eIGIqBwB*z~9@|kpo|H0nHK@|S2x`+XUUk^7GYlwg6*?fopaD_imzDAY1_E3(YUcuz*B}x8k!z?c^kBL<H^F~+jwQOgXrb^uXe67n@pwLBW+ipzbk}j%=uK{hCa_a(XAM;dHn_jsdmtH8ETbAQj2cXZb)KyrSY6xTi(q?Kx=vq1)}DqAW1>`a1hQ3EU&G}n0$OJQG1X^Bcpr!rD%jeh*b1B9--&F}49=IPg1`8w4vgMl(}d0Q?p1lcJ3LP<UToe;sjA10dIbZGHw2$451fG(SSupmvu>be^pe?!Bhf+0n{@mVTN&b#fmi}pnV7_ipS#o@drr-O&m#zRP=GeLHk)g4%lgb3JJSf@hix_EDs}mR08snMNV*-QO?<GE`v1|yOYjq{Cw2Ti1Bq~Rc5_Po(I{)yxoA|vw>dak3`^Xgi)jX^@;PXM&V2O-sr&MV{bfJ5q^0K9YaeP{4_mJ4cRK`&*lAxxiL_MUI!a(lLxCD{SPkudoll*?Pn~9Xp!*;$L(K5U|70%DscZJFrzR9^P!m;knbgnBc;$=!*KHy2=zFgSHrupvyIc@<+_px}qlKp+tSW;ZOEgh|;dj<cc_w*V5xzz`Y+ugqi-l!P5<hCv4{5Dm7Rnk%7qk~f7ywVqmQ<dqGN~-se%SvS2B=Y4Mu?wGpXvR-w^R}asQM;Wy^FT)Q*(zOMZ;|YCybFb<8?TYUHo}0;0{6L*+0$mK>pMEe8w|qG!E!TWYcwn7LCpD-i`~H4`ZUw&oDm;2{oZzlg)-HIJXY$g>YxLvl<KpI7ki#$SM1S;RJzn?ii%o7UVV!j_zMYo@JK*CrK{16dYXR*d$TPiRvbvDd#&mBGs}&n3`ai2jsW2ui!n5)u|An8SsjlGGC8vo8*?}I+#Y(<O7_GPj%`NysI;n#U$CJswqX?@5FeF?1}og4Jq;q#aMUbT1}tf+pBJ#X+oy~ZF3bwR}8y6K>GJaOdSRG$7OFBR7q@bQ*dUfzBy37Dm@^e=u{*iyFl)e5FG7um7*Xhv7bD^F1cK7dCrTPk;?U3%uT=r-k9uk^0amYN~hLa0WLe$G^)GkDIY3PGC~-zsHBa@K+!}?)lR9$mz4~ALs){r@j!Qv1a6Lxmog89B4ep*w0Hv0v~ak5F6uf_l75OdZ+=80WuNR7*28mY!Z(fnq?-P@g_3{ge37RGZc4(!j1=$Vzw@Sb+~*LcZV5K@xi^S?K?}OkrOr{z)yj5iD<z*`;oCHPcC?k<T&DUnc!MNZHgCB*P-Jf&&~dtiG*(rBp?UZ-U8ISQF%aO*n_#re0;2OZ9xCy~qizD>u*S^N=;;_jqP|K}HO)B%d9|u<_>ZXDmk3AV#9jKsGf;2=N*|Bl5s6iF)JTX0jbtQJ=CgML<&*8KV-R-;473qSlXRzKfdi5=u;kCzz(Mi9j!}Uhb~s!`8UO~hXP`jU{!hr13*kkjzF_j#zUaVZv794B#dMimg&DZR#orPUH7y1xtG~N=R7x#}1udpL#PWy%E#HXZbqip0fRXG^6tS0qKw?^~;eLVh!;qVf8<i0(E9<GlfDW1P@R9YyS5Ddevo9dNA^K7z@Mk3L(DcrNn0|hBUl4+gaTHT}R=t9kI!`YZT2{WOHUwWtWR2<lS;WdAK~b7%zsI(U;AknE=l!`??P0@d>IH>Q!PewqsnmbPzn{wTcX7Rb+uO<QkdD8Lb8$a(JD(vsPoLeT5dx&lPPdX|CsYq9DES7DT5ULQFmq4A<#HvT?Hlm9@<w>a(|f6j!T%xY9<JsEFwB?8<0xZW&bKohjZwB_X&*{<Zp3)uw6seKfMsf+Twm!WE!OOf=SYdK5mxka8MH#!XQ<QD0`mfHlbT*h5hLiN<K#RAKq`ih;FCT?TN@8C8#GEE{h^PV6f0KHZsz8EHrUQtVN_!dNQIy^3{fL(C_d3C;w(f7+HHL+N?>mv{La?IqQL${-bM&Dqu~i(m1D@!nyeR^#WnX6cDc?`fyMQII|=876;*Y*dggM^7Z3N$rAI1lOiPdPX?3yS8(-n|LTC|1qNlh5sI~a=$h3Ev?Nm6IY-g|3h&<xXDxn*SORl6ZN@Aj^QD~G2kOx8(t|HLp_0W3x|AU2gGcDY-0^la(voYKce>tRw#Yl23%yKDc#1HN{4e@!#^fu50*$c4pYIS0=O2i^D&lS-N_goQNO+_yJg6cnOtIRfH&n?7d%NiO*rfZ`ECGW6rZK(~OGw<fMP-xd`9H}>~Kf?d|8r3Q1`QWm;dQ``SpIAqkGiP;u7{k8PWz|9!8{sLv@LE50$o;oGYGy*vE(BwQ!qZ@pG}ipuG~>~TB6;y0z!iTkL=AK}#|nrP&hFL#Utm8V$q*ezE03m$kIffDYd+6b?|!4(`4x~L#rD;cmLaQ5+h3|mRPWIXoMSHw9{j+1%bRBF?gYVs9H}?Zr4E`JI>dAe^Lm;vpSlfN^N!N5+n{ISdI?<pC<IFi|C;5(aMp}UwiJKJt_?_}e(uxbMfP}-Y%|Q``E(k=fzBf2*jDop91mra*N%+ZK5}P2=6`oD9ys1T3&PN9I~w`zUD`nd;G?IRD5UGz4ie;nMOaQOJ|$m38*f7HDUs<0Bx_<m=n|G_W=bGH=yDCi-R?RD8l_0s-qdNZLaR+udosECnyJJ1Zb%7Xcf+sHs(VI>9L{a_5jG^e3$XZ?wMk%XBfrFsn1)-qqTN|`$GwqF)bW%S(nSa9YMO*7I`V;So90jSH;Sdy{{amf0(Y)ihJ1X1UkA2AP<e%P#5sB>8i*c(VYTnIv}c!imD(*f`4X_=2^3OEzB&UC9<bE*eV2FdpHq$_aL&pV=cWrFQHzD<4g*&ld)~#&IUpj?S23HdQa?zkQi(YSQwoEOg9H9h`nCJM7~N_$SBNl)+muJkaJp=}VO>GWcJv4pW*@)E7INC{;^NUsBO#g?Cdool4lRBtKmjzqfTmsftxQ3j*e99|ka+FuV!lhj{vV3DCK@woG|k#{s{kE*Or{T^K_Tl-fq`-3J}1~;a9n%?0B6mulN8W^1Qo#m|6!zP+)#tGPpBkHuKa7_8;}|8M<qV^V9A6+P+~nlFVYQ=S~rG4B2W$-ENmt~mOp<a0Z-r^7R=htZPHdH?|^+2tZc@Re{}^oxv{$F(nA|j{Gi*~Tv5V`RsEY5w8D=RUK;sn>%7IzK}x1S&Rr9dLX~?rDy?+mfq4v@KghGPuo+8}E<?0B*v|-C<odaFwzV9Aat({5!T4*7wMoB@iDF0=CU!)k^crdxf^;(*HF9!8yIdY8>aGvis+gxRzrxX)HuaO|B+aPT!uprW(`A{$iu}GT?WRsg8-h}EYf}-FB}!$+vy4iTBab0HphS=k8sNY-<5}yEcwBI+Doww93^Zk^$?)bb$OPU6N@<0_U~f|ElJYz51t9=7#^^D_E(OoX#d0CVn?vAKpf@V>PbgvYPfGDs1Q@zEZ20Rc!lu|Pgo_h4psg`^Gh&9mhfJ1M?kVJueL5op!9mGVYchiCj%a-88OboCN%gd?#Y?4l`?)e}p73poL!B@_C`1YznN%CKZ$h_<BJh6aUPC^Wu2<mL|7y#j+aRo0IW$gkV#1F0^|uRKLB6V9cyC>9v`l=a+F|Ascy#|J4(kc*wK$Wp2rN-#FEv8K2G}29j-RdENn<)O7yu7bZ|XG1t*t?O<R5jde#z3$CPVOAsM&OrfQ=tn%jnrV4)TC`j$bT^;IvG~Fh1M(OchE@00m(thpd%Q(l5qMXu$^QfqR#RBZtOMhFHW|1*Y(7rnK*4&b~++W60$Cur^~reh%cnFSmy68Gm1X2DP6z&8cuBNlaN7CZ7oGwaQScu;)fvFY3?GM14RbvW(S(wOKEo{v$uAGSpmfUEqu=bB_TnXL|-(E(fgTZ^I|Jg6=5MLlVK{>u2+#Fpj`Be>x}L)O=2E(|`y~r{0ROvQGZ|*kp*@j$ij&nr2B;c^A{0IR{0}#sRycQ0I-oRT;x|pDJ;(i=I<A5opqr2jA{2aE5182v?v{0ja|Ue35A?sjtFJqZ&c@4#0kj9;y|fYn0hMSk{1t`tTkX4Ht$yXW@`(Z01D?yvb}jnU*>kGZe^Q!<*a+AUQ7;%J3ZTKCqD)2WbF*;F5Kg=%eaQ*%X8ab`nEFc0VM+M~QhYJgY<@Y!^iH_4FET39DF?va<NEi7GdX$*%mliOR>@8Inec3Xp%Xc5W0O@!36#5*o{n5Ichc&tBoc)@|4*7ZV0%>Z!+l$KW-*P7Bs;OS(i0z49y1pB91Eg)}5DSvMi%qI?<w66?XF_kp<ro@kJB6k<8!g^Mz$Y_%ou3f|tKm&IDu|5<uadCeqL8$RIKh46&)vA|=1fQ<;|JEA;wUN@kTp`@Wxl6XaT>E*IK8gwno<<Gc^^*ou$P;otkRg{3|?4wKUZbrTV4Krn|3Id+vQjg&6;V()}`iUC7c+a8U+**gxe$KFXbns8a-zVY)7^>W%`O!FR4lsbChj)bes{F;BY1$<xA-6oW*h}B@t*|7h0xbLnL&(PjIeb!#zO;98CTKcez0B2ziAuu)?wlo-Xp05@Bn}W<W`{g9OyyLD9kWWS63k7CWwJ4eDlNjXQ@5J(u)eLJkYCIKLGXBMy?wU<$tgIMt(-LC9gIV0PW2?nN>{JUI<urkD!{DB^Rog0RI?buxF(YX0D~NU+pqvXVhZ?;Z+6{`fAsbJtcrW4(8r}5K=?0NlOGo;cN0!Fj7S!-&TtXJIn1X3AcE!Tt-a07qS%Q`;MGoL7{;7q7Pv6KDdMR-bTcG+&QEs>9~vEfp4i@g(i3F^QHqt*D3LiWEVh--eUj{jErL2r60_^}#gJmO%Ct?OLBAZyUt1&ydWc2-<JcG=MgD;p&`7@f^HOOcuysq6UgU!h0Mx#54rNE7d%=O5V4!v4In^(#31_!w_*6SmhfVU6)P3l{Rk#$xHV!{i36!4OFsEbk_T&TuV2?HT35)cwO`_g428*NW>!Sf>Iaku^IvFLF6N6oEf(4Z$p$klQpZ)EMUSihTg9P{og-~2l(3L>@q-hI%e)nFy&%MrCG)hg7?lcYI(oPaMjs_8D&94Q<+z^}opD6$`QU2f|bBAD|SmCaD-c^GMjF{(cxN#f+aNw1MkjdON%i}H;5<@#?&!C0Qyp9hPAE`Ves`e;^@P!_#gnnbt9im+6!=e`A4Cb7@k!!04kh^c`>ygEUGT!d5MSya}%|V;jUPC4@DKnA7qJqeI;H^@fGJ1g^*{`MgiXGBm9qydQmr9uZ#QOnNY0vPN)cso=@QUv_@QnUm#6zL$<&uMpug^M<52I~v={7yk%Bj6aK-pPHZ9Z5eEb9ov2xSTrrZQ)O1VYKl?vM_!oVOpIfWtccG0r>QqSSZfu_M9eJ1<%><3Hn&ZjY^MSblCLMnb7crIZo&3ilF?D@wS@+lOij)<S{o`9xH#g%XE%n-X{61u$e6HQ@4PIr>%{ULoDry2E7EkJ*O6mux*{2KRVPikQJ-DRQ;%h(oH~qD{5C_ZX%`Js@K;iXxLJ-9nIHq+JY(cE{5Vy~)s<q^p)pp@1`@nayyJ5W*h7nll`|8klF=wS&)QHlF`rf2Yp;1dFYK9-d~CAkKN_pid{<YXx53aSaB+qJi0&g!nZ8d*c|Kn0}DaMi1u8!+2N(J8=i{mFcXB?)8RVV5#oFmw#nxh)Osx@m<1<!1$d7xdLR{y=Ls{p7}<~LyMGrn@x#dEenT>dIsPp)}NB!EI=SgXxI$wQGcc%wN!?f<YYXD3(p!35#TGI-rHr0A@grs>3-kVFUcO}woa@yn!k0}<VZ@OI%gp@P|;5&S0I}awUa`pj%XyC_6nejYyAdV_N|1pqk`1ZDF{_D#g0uPfCUe3C4y}Y&3Fo;FDpH&-V>}`$=PU#q@?iagcMr5ME9M7a)@vj@!CC&6`YqhY^E`lf2FACqb&?-Z%et{C50482}f_$vU#=d-V2JgazTh;Qm+oP1$~OmQRKP;t|n07zP_Tx^C<JDI)jH{CcV2XJRrCfkzaMX^bY(&8N$g6x^*TS`BgIzPrunG9I$udk-x}O2dsnD@N^O|14nVzfo0nOb{PJ{A+qoqUd7a%n&RI8&uqikflPGK;1~f88cHd_ubL|cU0NEUBK)LXWB-Y=3({ujAIqhQ#fXLhC2}#{AGWYjfE|^9pp0Jn9&Hm2y<KW3{CQM#ga(-&ybY%CA+{n5^?DpdyTOwh-%~ByAX{5x|8)EP?ybRmVr!m>y|=rUgZg3{4$!ilzT5hCpGrU%VU$P5$>HNzraHBY6-+-YiX#bnOg=JE_hPHdp~pXYhK6U`29kh4y`h3RJg~n1e*4H7%InKYIMpU8nu2Mp9-PGPH|u{q06VF*HG-K2vQh!aTs)S5G+ISsadJw^#z;NB=cdQlG`CQ8t8oCl7MT6PGa=<<42p$G>{!Q&cP*Ys9-5&bz7I^*VNT|&pnOeKsIU)`xMFJQ1m`AK|DB*R{MMEzA;zbCbUAZ-wD%g9j+f!T{x`TT7L>d!y;FUMZU7bJssZ%rgH<}gp%`4wPNKms7yP|x>@vy6+Da;e^H&-<LrhmnlKEbt$pnOb=99n3MpL9oH-@O`JiGTG)QG|L%dljEId{$Y;Fq#30GQIoBTw#Eq%30KG-ReL$omlho4l$%^qd3PGa8^q2w&22dO+r3p2OI6|Iu73ELfDxzIhBdk#lcFt4j46fAWm$N^5?WS}97MUhr5zb+D7&2UeP$KMX8G5%+8#lxWcYun>@2rXolPwAJKQAO(Z)1oaT@nh8GocQGV4{{YWAl4cnTn!apD4l=OIyUI}=g{J$|xd{C5OXS2H@K?Gwz?Ir*l-Y_CTC0h45D%gR?Teitmac-h)ii2MX`AYelw8VdD7LPWF;+}F?DocIw3GDo-VNlb=You7)FFgd+Y5CdDBX%)h8YGdGFMh=o9KCi<Gqh}QL{ghm)av}Q2av1ws|`jo0oDQ6?SOmh9OAyl<!N^NCdix@`k)bXEmfF;`|xtEW|2HXdHvL3we2QRJZK5S=Sn^NJ(l673{~ZedOGV*5YEZ1736r#mrWuetB1d@WjBf1pM~;!@@z2Z?d%Uv*;2da#_IsDg9V*_S$2ke^%L9L(U0=4J<^Weyj1wd{ui$eJ(ECw<cOoY3|q9!anZ4;lq!PS26&+bji4vPi=tP!!TW5nV^FpOZw{^HE$cQovxzJe7e_aEtm@9=3Pb_lfY{hC1w^YtQ~#mbL_CP1kH+~#GwPkTM<KvzK43O_CwJ0NjEbqoi~*a@Ft8SAX%Q9h{wGKRV`=+i1h|<d*y<^wjVlifMz&K#*UX}PSY}Kp=DqMU`jIZ;xLM}UTmx}G+eSXUhMn_kktwaI;6L#92E>@6IWMDAj%QPjVm@HIFWO6bm7bi3BZge_-txkRwbM!Qz(}~z*^g!|0@>8`1$S5(}hjg7>kf4lU5t@s61)c5#u0Yg7%!<MJ02B-&+ZZlS~g>>CNn#MWad!L0U6LV+zBOM}Lj91ln}eQUTsY4l}v|>`61(DG7TFNOxKa<+kP%@9zc#fO>W6)GWA&KvwAXTDk-5x$wSJVxZKmXz%N%>gY+A_B>+hPltAp3?eFPn8gx$0$8l)Y{wAQQ~RbelfWc5?QF>*9#;52-X}f($iw~-{YU!>4`~m)KfgeZo}_`3+6!VKx}a&pgi^xmGe=~+$?5=$B<N4jo>D2wO#50+XxU^J%}8@c;tcYlXf;BXQ6V|CLyM&qRFJvLRO+FZ5iW0Tc3oQv5p?ack$i;gL7c8lUk;d+*8*U9iSs?)Gnq@O0%rch+)}Z`!MZ<a5aB4SFy&@$(5#O!H9lJ;;=>Y&17+}^a_vbuJ<I?G(~X0oo=3alnE1O)Dg8EhR)FFDNVFS$`_33`FsdzRCvI*#?`+R2?+ii60f<8qxoAz4VhV{1i@XNc*`wR2eFzy#ISL^ItS;C}fj;xA*u5KYl|)P`hE2khQAhYte-ev6<^vl9_-R8yv4TYdJIeQ0ED|(0Y{D^^=f;VW{^e$mlA2a0wam(3Y&j}J4?oafY0Se^oBs(>#7{duK>8hEpjBQ2y?(B9$V0XB3j{s)Zd5`pus+^JP)VUW0suYAGGc$N0iwut?zZlzJ`Z}x9dj8Y1g?QARoQ$szePePak|6t&!S4k-Bc}*R}<29o5;!BQdV7x;gZXGSlk4Rd*#-sxp$S7l-(-qYbYMC{rKsqe?LYrgO$i?px(!46XtP+essOHW?y5s5#X<pnUeZ>b7ir&pTs(3!I1dbMEFXOFo*@{fXoMuD)P{U7*aT=yH-uDs@%!vCLidH0cpq5VLg{1OVP0m>G~MUGss#LH0FV&#zH7Els9k1<28BX8Gfe{u_HmjoIi7#0$;0opvYzBHZeA(GzJ=o+^O>c`B6&I=2PbvWH~q=7>@6UhLtK=Mhd?CH`-j?qj0D%!+l~YPAabJ)3m;Sq1WP~s4c`tWjm{^nS;cyGp{QIP45q8!=Mv$%2DnjEFsL?<T9I|)8RTeCY`tMw8js_K|#Fe!DqbuN;6;Oyb{^`tDK=cz6<y%C)Gy1%OqzXNBTLf*n3mKt7?+xJ15Z-Iw)nvAASXZe;q?T2Af}SK|nEh4*;Hf*f9i!a>u=K{wrA#SBDUijLXhB;YArDm`YkHWosbNMC=zu$kX{yC4^wsN)zuV40FyZh!Tm0mDo~nHL0gZr~{cZ^$u@ijJ%tMYl&Jo@^{dr7?0FZHYSoJ;pkn;r5U5?(`BmN$l0}`#WE;sD5<<z)38VZDBPT$%mjyw)`SDZP?c64V&6z63a+uvNiOulX;f~qE{abGAYJ=#Wne#FL!Ks@FMZakl}BJ#c-)|v6B}SLh`rk`1<YG%*R)&4!{El7s80R1pvp27AXvTv%=-bTH7|D^y91l*!7^OFd&r;r#^)~l<lArCWUz#GGwfwgKUBgNaQ~e*3BFs`N6F_qhXlR8i=?l;{7mDg83JUbe^mkYVf9`}uo@zc2cClssBaEqQd)0+r5Z=JF3{)|Y4HXF>LZk@AEhH-)r(A~Ld`FyT?zs5O8xRSbij_4Mnz+$Qw&uZVIPg5_=B#(aj95|ysMTqp@vyntK8+hCo8js<>!}fY3xANB@GS`C4gOP4NRLfq~@ZsmI@3iu`=WeZif=XH5`2<QH^Jau==mF*{ViCdBODAwNlb4v_U`&O3#)F)|&~T;c@M&Y8j()@VERt`V#>#e)KI1DC_e<U>SwSYt5&iHwITf^lx|RJG|V(lqVnpxI|lK>u#s@adTzWU?~|mt!v-O`DLugryr=*$`oaqYjU<KDu$q2w&G5#stdiiZfTRk9<m~!7uev&T8MI`NQ~}k;m+3zR0YP<2LHg1Wt|EvtaxU5&0WyyQzaCxFW%uaDP&;%mjf_iU?aysSh6Fgm({HoW=D)W_h$&%31m~@!=z#J)1<G%M@y%-t@ApQ6g^_p6P>us=CMbMO;$r}y}QYfSQvU@_Odu;EPUhV$eb#tmn+eGfi<Lkuz_Y4hVJy`M2X)H;j0#b25am?-K%b3XbUQ=rMBxxXSbyel-!3~enyT(u>j;Ls*=7pd82&9hgB`W%C$fpw4Y1ET6zP?s|uFPRNm+Yd*M<#2;c6UOkJ|3vZd#39%WAC8Tmw|0%FcU@Z+tsM5oYP1{9lrW{LF_vUi(+uz|%Gu`&ro{Z!32rLk5qGvZx0#1>n0tV1Ec#%EkGW4+6o9u<h3GC;LUKY91mRZnq_M<Me@=Hj1_0wLGVQ`6I9eLmXfgVxO9@<PC!SKs%jCMJZgk@dSy|K;u6I)2pr)lSlk8hF^~QihPYO*8w}h5&O<J{&tzpRP_BF##IxXQ-R@4hLr~VTY%;p-#eDP9u@qc@Picw4myMy)itYCS0a*Hk95zbVjJ3c%{c+K=L-ld;I4`0&xX8VO9YVjsHoYY#eT*{y_UaqMX8Rji+tF(fRznZ7JNs-4x?*D5<#)WO5?mB@Q<V7#?{!XX6e=2cq{5kPjLvo(D@Su|Md<52=^k=;(aj$Cf#n28(yPNM>fnk>wJqS@eR6Gy+2_<!q+{fIMx)UFAMM6{zlyIF>`oyAN-)82oa%oag-dl#=WOs-l~5@t_MRLe;ecF6nn=d$d8{01vf*K&{n-N=^P;taUkrTUX3oa3%w8q6Q%KGc?B=uSa?#m05<ukE(PG4TwV`(`eM_7T2%aPYp)Tu3?U9^eXWH(6P%E+aTG_85uVkZzM%f3GlY-4K%jwJH!U3_v|Yh`9%N+MkJcfvii~4JVV%tJ_~1YnhQ!t5fJ5BTUE^afI(#04*it9#smmP92^N+rXlLR<g>ppli;RW9ew1=pa_@em*bXG5`j4D(e*clEo{tk!j#J_W7p|<>El6dR_nFT5i;ah&?;E_=_|KQPNgkYH)0gjP6k=Um7I?%mJPjjj1Lq^h7Pk<Cz6PfvZ?PG*mA(AK(A$$yyCN}MW>O_%zr;29~O|uDvT1&!2y1W&9ICW!}f9QtIqlkI&h(wNEn*Q&c0$og#-s<;#@2>Azn5LD)bHF(i)mZse+jH;|pIq!#iaoWuU%vx&k#CDy+M}b6-LyL?e>1yZDJ<m87o|(z;S3{#StK<dodonT)lZ?oODF`#<0nD^0q*XKtKefQz%b<fULV-&O1Qv!d?v9crV<0dY-vV?o~j6SbXgjI$(_OfMKsCSo~zgGD!jWOuAgq6Y#iQTLSGZcg78*{iY5y@ssU5<4Lj^)!nwADxQ&WLP;am(gQlcZ<!pN#N7{6CGp-=oHw^S)114UeC^P*1cItG<lA^2y#YUzjtLY<xhE3w9PDv4RO0x0DSbM^-2@C@um-R8s7~X&zEXumyJzk90*;A9C`6BcxV<NeAIL7P@|NWgeo?JV!fS$um9p9KhWc1<1OoZ2{+>~NnjRB868PcpT&_^?Ox&#-#Ls0ZRSyi0^sODpT0S8<a_M6^Tb9s2)1k$P!px0?cc)K^oRZXxJ&l9I?CccTfYL5pE(HZkr2bIWqvOJIHh{MoCtpOBK8Q<oeOJFNt?`vSGbh_6RFn{y7{=oNRL4v;Wr7nFP<bNCEgv$0$-3>xo7G#KoMjZdcqAS!y;~jPpMG*vbo{aY0sE#VUe^(saUs9?Aq%Ixg=L;Zk#k{@O9CkgKiIqLJ`yfM-edpnf;=7&)mV5U;&^pS95&=%@!RVWKHY`F6kLbSi2aXpS$cF^c><x5S8f~laikbr}7zeHfO8*qr`l8aPmVDoU;4Y=&rJPU6*JaqF+Ph>gwVm%ezW`z{V=8=9Kh6%D;5&(Crey5J&+V-uql>`x=A7pcVxTStwY8r>hbT--H>)!eRTa>Xa&it5hhxf;3unv4vJZ9<?C>ljzRY+xISsOhyqUufK>p2_<+}vD2rNdD?!nmWxBWMayEmRXA#Bv~Py7;eBTZ@Q)|b;qR&MnC@HoFbMyO*maQOl0Tk#DiGY@_X>AF#fnfG=e-Oxwwc*^N0HGC+lo7W3qY*@Gnw_0bsBSdHZ&g#)cO=%*h@vOGeWY1$oBi6@G8MJHrMXML1B9_(bmE26ZuJ&9F~im0%6B>kjnPhY@Wn5+WRQj5Dkd9hyI{Pu1qhDZ31*$^uA>TXqNd7cbs%4?;ZXj3-NsA?>i%K==0$<@DaCw!;~U&re!)3g#q)THO9-xqi@I7p!DdcVqmowIk-Q`&De+^PULH2J|d+e@{0-iQ6n+4<v-CP;I)s#a$JrvV$#pQ6ra4>Ik(ZmQ8+3zcy3g4ehv0Mv1Pw^GXJZEOyZjwrt7izCUN&s)?`PHq0|H%P%v*K55W^3^X<2|mkH!;647}!hB^@JcH@KZr=F$i_jwey%~9^xbGA14LuW#*QabBZaEk=zrC%1vVvqSZ<(6!dvDX;G(?p?SK;ryFLtvp!$?gYAON^BNF1O6DtSmcUzytmezv(_EXfNo8isVD`9GdD_Tx6?;2{Qmx1(2Vr?FE^Z+I3PjK$d%;@p+*FVIcME&%@8R5qWv7ZZ~xK&y@%*(dev11!qY!Q4b6Ku@3V;>0FTj<Tga?d{1jPb$AN()Is%HY3NtQu@VEqqmivt*IN&zAT<i89utosXC|?<#*(KGwQFV#>o>_{i(j%8@{X1vxIpY22op#1Fuc?}wJ4O+Q>OB-8t8wF46eB(R9|pA$v!d6WZy*lO3t6aVN9Qm0L=o599Rkk8<Hj9F^Sgr1>nwdhUtD_fKy85j!4PSlX=pw@^=zb)No|tOeb=Hx;Nd-TuHCXKPo88^K77}tEG8JDyKIOMWq`pDaps6RHo5(h7|KOG?B!$5<;@QGD}Tjx57yLMVQ?zmPimMN`J_ywVXVLUmi9#*D}<^Wy`{+lCu!Ob*NuN8h8cV7zkeNm7-vFFBtO8xy*Wf*oE(0Ij%z%PWzft?HsN1gWvOn55TD{CUif{=1(A{ifdD1@0x+WrI*bX>=%*o8oZzfVpctZDP;&SwRx7d>4Mb|i41Cs<`hDGQMx7vD(_|RCbA!+IEE%yE5Y3LCpzWx2ndwURI_;cUHlyiomWFK`ZFQ(r@;~Z8=kZ<>P&<G$X1A;oZ^lQV1JS-%;Tzcpri(8?~LoVW50w#D10E(bc-6jZMUBZ(r(+Uz5Qd;P)_(*PCQc{k#fDe7Bsq+O9uZ+g<Is*K}#hcEFtfn%eLK}r&MK*N=?^K0GZB9Drpf2J46Hwns+w6l*;En0`n<VdZ(3Y{c)x8ihHFBL_Lrt{F@(2>dv+eK^-Q<n~wjj*;|TY>Ywj7c4rf?fvtioRrJCTC%=3xN!$%rQ63|kmbv-4uRuyQT3~53CRmYyoTqVXDQkY@TR$#QTEhJ}xh1DlK^ZL?1$U581Sx(W=au58=lUbL8W8x<03mIY;pbX7TzlHco^)aZ6b`91r)s9kc%DVN4MB>o6d^n6%sE%pYpO3|d%c+|*R-@xMf9v1nGUua5-UGUwj@acejVw1{kkL?JY~BQ0u<3kGXdBaq~-Ek$Sb*3qo5kgrniv0x1-vN!F7}i<W-QsGU)cnAUA%lf*;-r4Nz5G4LG{Q&wvi`0Y=Nqu4!VJYBcJr96faU?rWpk`eeG|TNEx(<4^PJy{<<Oo|++j*vb|@MQH;8vlNto!{B1B=cKP56_u;l%@M==_tr^OfO+I^S(<rIuigr2slWJxn?6NRtbEw>Iztu%%#E_gc6m7tnb-zce{;Wz=Y&MK3;lfdsabjE)Q#s7H$gOm9$0}p#0R<Q7mHnVX{j{sCsoNK0eC;sQ!!&E708r0Dsy%4<0%`4<qJD7`obob5=P(_>Nd3Oh_xlM?S%6ONznLfi#jyuWq|FDs`Hp1ya?njz`3Z0sfAP>MSR^q{oXMzm`Ns-ArN==^|lMB7_|viezJ!}@%M#AN51n_`*`C2BPpul6l;FcX;d!)d+tXwjX!0kkbqZTxTxE3hwU~{ZoSsEn8(`<C~sZu{yYVTvSbUQz1(A-9kB;a{-3tXl*I{WJ0dciH!RKKgcyS~VPMQEIhAs<-w&?NZ@AO#L`qgGGY6=`PnCKZ_D%Go;6_Q}p$=;##=-~g&?k7kc7`UoY^6OHm#C;2biyLo#xzRQd_XTJi86m{Q9HmyzNBQki96Oo4J$_L4C~TH)^Nl9UDPlLhdJ2|17%#p2KNd9v{=HfG8FN--CqGL(1@Y53L;w&X;ygfa(HjG_p++@0u`Hu%1!52>Ij$%@%WDmd$Mv&d4jAC%j#i}=CI-_3PT)R?D?#;$BTb00zq1&z5J1ZtTfJkY}pQ-YNmX6ht3hGrw<-R!>eW%6Ue|IU8mqx<F;2J9g)O4x9q-*PV1cH2P{z3LJr0~QjBQZ!t3jfu$P*0jEzW}64)d(e<gEr)hq)lZ;U)11q{Dz%vXd*8dyOE+<cKVdBo4Xy@!MnPSov#+V8aS=UP8ku+uL-mQ5X64CX}7iu*x}QJQ$ICdU945v1cUMEq>~1mtpb;L&uR$gRYL8aVHN+Q~(iVI$*yIe;nRmx@!npizX0PU!n17sQYq0yG|Zhxgl~Qi!)Y{3sLQPe3K5>dwP#UIB+JdDt4gPZEyUaG*SOf|QtD3L**ZH;3BYep$XuLJAM$LRQ-+i~xCF<1vE6@P6ImTGxNdEd9L>pMow{cVtGD1Ar!o_vt-G6~>qnmmhB1P{B>c_dG6_O$HuaCZ26m$T+5B_$l?AE0*jyb^QGwl77;a!nf(1^tPkr{k<6|R)05?zKcHrjucJSiSz-_<yV9QLh0+SrhkF7J^Pkn^u!g#FDFv{7A1;3UONGWx!fCtT9lBmAO>V@*cZYs4K>tdy5MO<MpYh>*3B}?_sT_D=v}msQ;-cas>EuIbz@!areyR{Q#jTzZW2lZIKpW6I!pMpt)+UCs+$f@gKyJ_Nj$9t!^yD}7cLI`e+ykKnykH(0^)d2C-d+5Pb2ymjlah2=G+2o<9x{2h|3Ulun$|G(m|C85^Jw9TS+(=T<pkkIFItH-{XJ`=f_2F5`8{<R!gg24Wxm{vaNKc>;xp+ZHvJn;p)|E?fIMP>`3(ywO)dUUO9I$Q$>SX=xE-T58jpH=f@7Of!6%7+)jvBKR<SS(Jz$lr+8>9^^=L-kbSYGKw0f@JsCP_{$Ip(9Kv5ImsXwReN`Mh-dp$8JTQ&-02JDk&g*n=V!%Io+Bi4>E7=)v8gCY<QoQai?=Zn7_q7*rRxz;p7XyliwVY~Alrip#0&u5oeNonUI#4zE%Q)O_Jln?}MBr7uU!GJauZf^E*o7+-n1%ucI{NO2fNR>AV#8mqaY6=MkG~crf0bj~o3MZt{M&eWPz`F7n6D*l+~;b=5)%azaW#P`i|icuj#u=|CX1sJi>?hI_<X-kLy>hmc_L6Ir)?@gAN0<|$b85IU1Brk;BVy3#8GDx+<PIhnU(p)fcHaevYmzcz4I@#wkTU?XJ)=5p4o6d+f;HYeF|6j^ZV(;<KnlC5T<-wHrim3HeICJ6cr4~!Lnh;4mW-?HNuPO?|Hri*wM;oe1{i7+)0coXof+=UHQxKhkuYZlti$!WwLRX0z}rs*Tt1~INrm|QaRI0X6O3EuD@oI1V4wD@l<m#6IrWSWUAUfZFs60w!;fkaLtfUk+eYa^ikceWRz2ONfZ@!Kz`6m)T51AwEH*{q7Fut&R>zOMU`Y65u?4K4i|@au49eM^7~s;Gcg`97^gF)Y??&OH286rQC8bw@*A|R4T#BEsLCCUUZQGN_SQ@P=|eT;T08zYi#+&6C}J_`<tor=qO3rtuen6S%Xu;U^9EF4vN7oxP|jJ~xS63q?^M~0_6XY6!VS8E$_JW66=N5KXVJWvQ$B(#rG;;FR;V-ru{-$WHq+X9b!eZ)W?4mO*nmv4_Vaqc;a){W<qDDh(9n<qTX_lb6)yH67}>v3Q)ZLp;U<@L921|z35GIIBJFATcEwck+lj0%jLcvTJd&S>mA;`8p!>Xy3~H*m_UPgS4@d7G38_FAIPMCeV=k{fpbjRpT{|fhp~XA3)YY3+&!1rO7Xw)(@%`y2-cXdtDrn#<)iHrt=@8%ys~yhVM=ch0^&snX_HA&G%^8<dOqAlcyinn@OJ!Ed4MzRH&9-r3)fP(ub`TMW6e*ydQ-E9FL`TJczDgo>DEJdAUZI`W(1=8EeIq|1_k*Ej#_dBVzSMZE;ZSQ%%UFhEq;ZDC)VJ#Jkj>8SrGO<^b^W7#(8&q5R6fk{nyeT7fUGVBsT2tR8t$4ryGaNInfEY-WiVMZapomxKibL<4M=1<jtZNo)i5|>4g|b+rnZ`qmR9{HHsL5ZL85?cm~=HZw$P@WOqeCuM;@*vDMd1J2AP8k{Wv2lW1QbFk8>Cpe;@3QFns!`+IiN;aO*lX=K$8{xq`MqIz)6}r(v85K^SeECi$^Z9o_*x7kD1%r8)0&gSdc_{|-jalMy^A^`9{ohH@+oj!qFMmZL{Opx$;@_#Nrxbc&H`fxv@d1)OcHb7SD}hWj<nKJwJ?fu-SHsT3iSAr?g8y$DQ82QO17zv&2Wol%J54pXT)_E`91)3M{COGyfM)>VBwjm_HJ1j=9_l?~#tP3ZlIEn0*vuTnr;`m3QjgNy=)+a(3-H7yCcA8mz|VQy^zhn0>~(Ex^!QHB_(0Ee0Y{w8=mD@`28g{LtINMbMh;d7#>?UB<S;%IK6wnoUlGXW&tZo=(C{k_9EZ&+Qf?YsK6KQx_z6>WKI-4lz*JD6?ufkQ}m>;t(ztN6cL<}EfqQ2}=k9WKccijs;%d}9C^!=olg&NdcUucI&xR)Gn>+bgKyXV9rUTugm!-$(j%F!Y`YenBc&Zi}G<Rd;KcTKgXwbi0+Rl!Sd2Uknxeh#s2S&W7m%<6JHZ`cGpu{0YSA*ht+U%nDtMqL88hVnM*949NWj^dOOJR*ho*C+ZZSmH_O^Y18N2JYrMS!<-X;qZLwV^_2TfnSnZI=LYX_L7YXu9@ItnNC_!^`BSJ38i%mUkpCN@H;z-&|L%$Qb%W12tZR9zZRhZ_z0XyjhaR=h52B4emVm!j>i=9A*(*{Q!;d!mAj%vD>tZcff`GZ$?FlzsEE1|isF}AemHCo_Cpl*1s~-Sg&Lt<|J^cgvUKE>mL9F4uX+K#5_1_8eY4FFJt>NgAu@deb{H6LvtAsHIoER3#=g&<*vCyO#C09V~gd(2OKziFdRN_Hk+*(-b+VCto6^~UXg2H3yMa?dHP=vk{%o2E%Q{nerLd#8z1hB~#$^X?6l7*w=!)0Pr1V`USy>@;^t1f+&@qR!mfk8srJ}1IUV_zt_i0lhlTH0z0lR15_&0wA;@PU4=xH}#=n@J-M&|H!}ooh_Jn%<BGGs#V=pXq%<?Wv!HYebNnd}U|y=fcDlT+aG)Bpx>R1fQhS^Czl;6AFzUr>S*QO|*E~7^>cjSNY@h?Dy>r^Odek?FQMB_`+FoA_1!O;hA4t4zf7n3~R71GmT(>QbB?*@|CqJY7TkLiGcp>R{gUf{2W9tAXg|Yk4<&O)Sny<qLZ`!dlh^v*515`;B>t6<#ymr`b=_2C@n{ZwpCJ7aLCl6{F2NGuk0ST!mY5<>F!#YC3YnMAe*9kBNM9?`m`XCELM2zVhZDi%Cmpa-Jo-HT}u`u!bKjFLt_!G>}7M)?s|yn=ti;}?41G)2hoJv4E)#W)TFnx<9x;+&FJ8%S|Dcb2c{l(jF|CV2F-5fXab)%a=d%22`3gUzb25p<MY>B7jrZ8*f}Gv2zq7(<>a-UWW3-F#%g!zL^G+9-IS7MScAc=>`9%PM9O0+Lz2MDvWw*CY)4YEv(jhAEnkD&imH~O91E8DzAIMjLL2AnL-BZb_koF6OZ9hQ?_cIS?Q6!qcdyWb3e(Gse5OYRf&W#vN<jFdH?c-r+)KuHr8IUQxju1avTBy4Nig8^6W~4xLM_mD+s-6xaX_iB(yURCIFLvibgOAhuVpF#ds^@`XVit0p!2;&XwiU<7w57EYALI?q&Pr%LK>5$vkdEZ^UD|&-9x-j6aivCEqeUoL|2Csyxxya2E_uT;I)D`sF2yEY<dpqLNLT6di~z)FZ+)6MnrOj{f5}aiDk8knKWhyBDU;!*PPUslgI+K@mwr;E4zKy(>w5pqF+A5w-gcy7VEKN)|aI8g8gG}{@C7X0QkyQNVr>&Nz_SGFydC6=1<VJuVB7Y19Lf+;R1j{Y{!9?K*xn!XUoPJ0LWmkO=<RnH;u8e)kIXX9>XshvBz+ttwVHiF_K^Ec#6+b&|U_)g^AkSuI2CYaKk^}!Ke)}cR{8kwLp1ko#H`312Of3yY4rFKiV*h3ntg-@^gh`?ytI=NUUxgsL{yC?=8MT{?remQ8NAH&vgT^&_)mQ>&2|_<kX%pC4YCg5Eh#b7Bn6L!nYFuy%dMt2^x#x*uC7?9DFV557-Kd$G=|ZMDm^!9m|wm0J;L=sQd)|fqnsWQxI?^+B}*WNd3rtgzurQE~C~FcSa7k=xXvBq$2&Zuw_7KzVwX^ovu7%Ya;g%_290QA<&FJa~495cq0IG8;7*>Kb;K#Vy-j>0C`G!V&6AKb9w5%n0c@Yh@YBfD${V?=AsD@9Z@zF6#=dd9G;`2Kw1SPa*T<j=`5)*zLVH<h!Xd2$e~Su$z;>h%Gfc1b-$n(J1M~m*rgN1-R&5_-Ylv>*tEd-7C_R_rpc<)V?^~S>8HunZNLvv|5W)RE?<AXd?>JKfo3RA?LqO4?&Q6rn_}Yx-I-4u3(en`H-@2ihHr-mxvr@7P*iSOw4~~3S*klKGY~x$MQ=KAsEF!WZ0~R;lh)4A5C$M?eO)cNr%U*<tg3Y}A%o+Do#(<HTKi#^!YTr_tY;zODlwg_F)J`$F0#E&eI^9_uG5BmYGS+}_7Kxrsh9|&?P&N&$Ra8$&l{X7l<CBHXS0PYA2x-m;advrm8c{Fs{EQADMuo{R!oxs91}5Et6Fy~P)dt%_AUyo(1q~vRZv017#94{9FK8*M~@m{z+HTrP!8wH#2ph`<l=ogpgjA-<;>Lo!b-eZ<oJ&g1SZwE-~^0FV_sZ(l?G-a*2TwRubu^$uCRRlyg+}fHrsAB*@mRj1DYppf27Yxym@vEz1SCqjv<2pq7oP%SZ%xyw9H!9e2QNTOE7^<l6B~)1B4$I34Ykp5KUovOg}pAYJrUT0lb$GSgZK><LQ_N?S<5k?U*8YBXvE~8<fy7x(2p{w)_URWwBf2%2j|yXAm<xWJM#ThXh?go}_4#21A`gv?4((1R-()YH*1Mz&#5?CLgg3Uzp!5wnGlAuQQpMiH*(7)HOxeMt6iQ84)wuh$Z#hDG8(9Cw!X234ryg!&HBkt8q?B50B$>pi#vzil{Qj{sqT9(2WgB-jH0_^c6vj@l#dK$HX4DlL`oX=n#)&kDe4~2p6I?%%3v@XSFgyQQ$$~5u;Mc0@G`Tf7BnC-qzJ!EQU4@1!#o#eR%NmXAR|19;lUUvc-cILt2BP5h?r_;aTw=M3+Oh!-9WE3F{C>Mvgzl$k->|o|?bpd?!J#&qVcAA#<!&@s@>=Z(_^E?3l43=SutluXm!~Ej45Ug{uY#xUN`2U(X&3_rltvJDhjz_pTpOmT6cwBBsm9COle9GR!50rfnVb#-quMi(7d1jN>8?1ni3=bSa!T`XNLXv+*8BI_{xtDSPBXA(Ro%MBL#{t^gznRQfQaF&CVYHaB3@&^FQr{N$q6<h>H2C=WYO3qB+JHA#WY0mCTBIbl2}k!=chB3BXYrz4yCwbB=1<h&!Acl(0$2)QNGjUOZQOi~k_l@6xVmo)PS;E6&0!~b(F8nltPf?%<Pl<4g<i8#pP#IG|XgWIQ(L+<u@YRNI*#81^#Ki^7GWzA=eL=LWH(S5H!Nfj8)0IagUVgU~cFf;7$aa>?vJ+Sy-=#Cm7k8FEEcmpsuj(*d_;?xO^_qH+6$LMU<P|^0(n)^nA`v%auUXc@jq2@|n#X7G_Xyi!n&nG@X!HunULJUdZ(0EZyDWIl}l(R-UGK0?VeiPUINC6fBd3{oq2!SFt(NS}(hI%j!&i`dck{TJ8rV?^1fr{}TND*V`G0uivqF8_m=Nr3fE(B~~FHMs--@ELtg@%zu@{S>NLv!%<*p=6Jln8Y*6_ACgyHQ>^R+xjTk2XBp*RGq1@YljLAL`IsY3eL9O>6}g3ndt6woir3YfF1X1XFhbll_=x@a7z&o9<jt$<rt=_!2R|x_1+^d@g`96v%rpB8iH2IoHQI%Lm*fq8C4>@p}BML?clKeis%v=Y({7D}<+~CIAu$__d9_7seS35d-Q3x-uprTo9Vb^z8z=icwV`SV(2W_z{-i(kwYEIvJQjhY74mbD2SsLD~RjKz)`0A#P@~M$$>U7|G}qdTKO=?*N{zwH+OdKHZS<u2V_MBQ1H2AUay33u$Ey!tZE?k=2w6u_x~u3x5cN7CNWUhwrxO)U)I4Hbe6Ku7;l!Nnr2>V5RVNeamE>weMor8-y?5IDuS29Jojx(@?@^6=N_S2<ST{Ra&?~OBpK+u!|2*&NQx-7YYHaPEUZr0qv)eSPKXui<I>dgi8(=7lIHJt5QF7n}8J2R&iJW&1>9^HCN~`j$obj0m6PNEY~IY5G}rDAoq^!AF`=zAr7N8Zg)`9@f@IDI~1}WNaAVeJ(p?Qezqb98Vgv3n7`v%E!aoxTkoK4^u!!6oKqpdgaJ7ldWd1yBIB48Kl?m!wzj1-R1J2_r-{?BR+tAV8>^m#ZL{RR!{i2)#5_o`IocVL8p_k0%FT2!ukRNfz-)Gye}&(ew|-=OLmpYG3bLlm=dt_Ua;an5=wx^W&RMSM3oykZEkguOkS{?mDNl-QeV_@m2`)5fFuGbvc8%72LeoX3?x#z0HcB9FW8O_nMfI&|Z<pXP`>MCwv`lGj(Q9r#BCIHykIF{fB?V$~#a^vB=WA;70x)h&puiE`4gBA0Qs;_w@yqj>+;u^7NtEa>CmT-6FIN%?(jYeKc^0i^VveA7;Z4pQL2o;?i2$eq+lH2Gy)Qo&Bbf0M6Ey{F8R(Hm7@iy$1}Uj`HNL=okzbXC(j$&%UVB!bu<<QRt@#X0AvK9kw^4+^=H5{a&^#buFnedz8yXPjB!8x+iNaI^7F6as24ZCc^5yPuNOX}OTp3^Ivt*hP?pL98&wNSwP}6%1ZniKJu46;zkcg0)>p{jo9v%KnqK%IT75IwQe_i$Uu653P*kI;Ai=ohDqL-z2BPilgr}hCf;K-aZ0xJ}C;4%-c7gp;E*BxBnH|;8)8Zr1YI1q<m6LU9}vv?>DW)a1=M_4*t&g9R_qoKjsA#6!`KUn8JtxaM+LVI`x1ZQv5g#G=&oF^jXYHmHzsjvPm+_gQaYhBK-0oe}IjgbK|$LOtQ!comO<e2XIL5Ek76l8bg6)_wJg~Q4?=<bmvFRwm8VisdQ(GaVahoOO)Fi=^fMXZx@snXV)>ML#W4t!wj3%Vcz2DRE2k1VyGP4VjqHwV!gN#MascAX6uxd??N5)5+;;t7X6b;m?KIawA`KBb0rwI^U7Uj!e_fk;@)S0A}S>_E|E9p73j>s;5Xuwt@@Kvz_jSSJ$be+8KtLa1zEHrbszLrRt~R>Up3`d3+8M%*m1O}D`;WGsCiakjK*A*t<=#5WjOkO3MyRL)>Wy1WJ7{(6u!xRkoC;1(hAMD&De#O_<!$4Vv1X5%RKp_7++PCa3Xcwy8iVGW$<UlUy1{`q7i%^`Zn^lKLyT=ygyBBhiojf(oM$r8@(T#!_sT%}1~>mvyY?VQ3r!DHuzO;P6xBv53<JIq7%IdYZ+Rd7V|B9WPO;te5fH1Jc)FbKXY(4T^YZFv$_AYq<^z1FH@)w7I6Rf=alkw&C*Ohif9EwG=_>PAFZi}N`Y3kRTKdbK_?Q8W}~Qu!bmt+<*g%6;Mf23{KEG+BEc8I`|@-kiS$dNb}(+_xEPH(#UxqbT}0o*VCwQt9weg(?k~=eLtjYJKiemK@q;CDN@JOn}#acuN_YIMl%bwJ7J}@)L0nIn?}6EKWpLe108c$`Rpk7PtULyrbbJ=-rh_*92HTnkpt99tGwYIt0%BR+aTnw{S&i&@=NL&rn$Pz(%g)jetymMQx?@W8Z;x>D}`}{8^QXcF0eF^bjhUKW{SK9=A#M?}7tDz&$#R68r=&Kv4`X5)$rw_Cf2YY^&Zp;nu<L4Hj|;Pjt(P<A=V0HQI)G=4P1QyYuW5*`NiJo(*4>D$!a+@7uGdbO?DXoF5;`(x=gK*#T!))XeZ0TiX>}uvC0;6%cV)_I9!M49Kr_7@-wDyw5cetxkbM*?-w89DFlnTtdV0A0B8~R*3m0mH&#emP-mMAZGb11t_YUZ99+Nt=k1ZS+RInAI&Qtgg@+ms*LBX!(Ez(s+<70WzZXQJ#-p8>BEWv8d<VA?*Mh*c)Ag&8SV5J#H#umXVM;>3QP<%**Ka*mw`P?ePhos{5Ej=xT0DW?!Pz}oq%+*pMd42X$fG%ffYIqyy5W_7TF2WxJ|a&0&#yrHs;&^$7oSF=;)8^DG+Cpdp~#HFFpQvGne-1bzBAXsgF$AEf88?R6lQgO>$8`>+~k!0|F`OSxv(><QI=U@os#|Hw}{}(p_msgov>1&$e>yV9s*#1&3vpXHR@sSC@McLf+jGtkPd?oJR8buxi`1+<nV;$vg$9sYF@?je)p@ax0wLC4ny@wpcFGP|8G1-OKj{02o?V4k}CaSCJ;i-XJ^C)xl~s)s(HP=xX459}d~krMzVCw!C=)MRaF;mX%|m1U4iy7Y(k7OoRXHXN?vLTk@?(71{Jidd2;Bv$^(iDc4*RPzMnQMsS7MG~&lIBZ@M@!YD(c6V6RbBaAZT-!!$8OM1gb?{I>RE!}fPJgkBR*~4$x`*KY>AORy_*i39ugg+8dOXY=*MZG%N>)Qxql*wB#IQN6q@pbjMs;lZ(Ms=p-{Nkl&`re<Y1)eJ;1oO$W<Ox9m1^l#z036!=Or)d%vWNvG*lXru7>P$yxX~{Ax)k6Qd1NJP9@j7c#&WST5cz@2fv`baI3vel+PJnhNetIt(&DR`%q&PFvoy7*0i)azI@2MD!jfCsjWeT(1de<-;bKRm>QXMfu6w*mFgZC;rfj<@;c@4nwgY5n2bb59C?dONpfHt(D%gn@tH(!a^!a5ds#QUBV<73#Kw%+*GF9e+H@1ATH*k==^cj3~=%blfvzk1Z_P<KaV!!Lok$O0t0~0p+$!lIH`g9dJP$f*>lCtDKEuj<P&f#3b>ZU%TTuO4lX#>I&-itD)j9jbE`S`%TE5sb|lzT27%tn9%Z3jreRUo-9N;uL5d?l;^oD5eAo*g8W-?^cIq<h3e@AQ)LM>$#k8RX#}sfo4EEC@x<5-y})j2Q#WlK0fgXUM5Z=v$Up8rOuu?35<dCoHYyGX}%$4-_^{_pQxrl0giY_v>o$+o50~iYzW=)UorkLoHua;Y5t6?^3zlOO?I6Jy{9u7ZZSit=}Oya%^kBTTh-bE{x9O!Ec*mVYEFI#{L+m4~3zzBv9cByqrc*3$C*isseuH4!kx50u{@4L4hQUdnGHw>Y6|Dq*)~4)j{<&0PI)8zafp28uaMQ)pE^V5;H`=`si8i4N{IoJ_HTXwPDPH3yY27<{H($w|+&}E#rT@ciwzen{N5^|9!j&sE)Rr=?$rVBRdy9EGYnMSrR!m;Z>uMiE@)AfONvQZ2J6HQ}GJVvucvb-H1wzXe=Nf<cRfwI)_(snn!%(qxRhDNIMH25S1~j<9`qB9i7)iCb7-uYlIu=GOzW9hS3|7#*iBe>0A*sfl!QO7d32dZ#8cXuhF%<$uy!cu|E<xQG5W~>;wB|%3c96b^j-+-StO&DiiLfn_xFcZt`Go&xaI1e{WZtp?gD-@%No!!JlZmq<|!2m5uD>^6+RfxQ4p&1VcAc?QhYTgW8ve2CC|rAhP8VwU59fAb54m(3VH=D%~ey+|XZzxok$0S98d9GoPRebZqDtu|<iF)X2TYdSInQ*Iie44u&J}Wdk@Ka_Rr%KzLyTPQy1gf&3Ht0reMtC7TOq48qdk9F5n5zqSV8^m$BOk_~Lj3|{(VKc)MBe8sBab<ncr<ip|-U_G}O6!BMIVr2WQV$z`A$BH0hWs6US5Sn2K5y$O2Zv_CvEn|&g6yVkVNszme*SA<({ShhY0I(6pVJ#J+OdTD=hDQmsl=8MdSEb}HVuFJ)w$OtelNkBmKCp!}H%&QWA!ui6+7(U{_@iWv>o3P}75%FLw6Owk+a3YZF%E>AAgle564>-{O&!3}aVG38*u+-qfm|ZN%6mp|{<ScPmb(iv-2%|23Mv0@e5j_;%LvgV{=-P+D(LCFYPFnWGJ2G@0p0Bin@<pak@+!f<~ioO{O9pNOqrZ#HWFC+#oTwb|3jn?kev7*5en!`Yt*PWK9(>AKMQz-u7RDYuIT-Oy)zW-98AECy#((Aj3Rhib`bt<%NU=T$LE}(D;g6^n)A2Yf_7)w{LKg*xElypj`M_pREIj&h#;+t^20txsAKmh)%1I&J~OiidBc4|sb;qIP|YllxA*vU3i~b6Unu+TO|SR4K{qeG5Ef?@VvG>5k|?~;w1MR3B9Wohe5Z@Fybus;F+ahh?*+#{lgW$EYAECf!85&w_uPoEFhx$z2fi06B~qbs1^5JN5eGvztyMry!)oYXpp_(+?xlNQ8Yvj1iLbgekrSa2W|2M8#Z0c4{VD|?4h=tF*7v6LkV|<cDl_tWR5m<+mtac%pk_kTcUdU8&dS7Omz>73ORl7G07yMomRpPpUWkYisckHi|Kvr^kgoC7zdq$Y<-hja>%pGD{o8twLRx6q9c)TDpq_5njPRi<&!b&h-E~qNP0{M<F&$GVx-;L`C(j)aXQp1y<_3*@U}E8zca@pacz7N1)q~DynJWaw54gWB=H>;{I}X2h%@+y*Q&RvH7lGt~NwL^3*;g9_0?W7suen%cqlf+MWunlf-M1+5{)Zjjc`BSr1<328VSrDQll*(zcS|0)daO^KVYs+^jMXNz!Midk1*9D9x>&A_f{I?Ocq98XnL8;PKy1wzu;#lxI&HFf4f$CDZh{Znlmema$_$iEWoBusgh8tuqFrD-K52&sWn`S8&DsgL!52cc?|WgJ&;qT~PAD18gP>82&ZNvV;UPGMwPSp{2qz8Yk1i%t@y{guET+<$=NXXWon@4hm5&EQbiObJ8jc_27>0->9n5ZD0$xTlMVM>hd|J1vTSRRi1-Ora{|ux-u}6Z3ra@2yHbCdn+1|UTU1f*NVHxqE_MYbuO`q8&TL>q7G}aWf2}6QMk^2B{Yy3ASNo`lZi<idP!VM4})-stE`46$CfKpS1bV-k!+yqrbo&^~td#HbF5s#174}fm<GK3CRe!j8HpRM3sXjkdV-|vG=-L$9z9rxM%r`vn+O<j4?)h@0Yf(`wl3lFl|g7a1Uz_@7Dh!z}iVWk3KUlE5APs-TCLGPEqI917uHmHGRA$Ht{e@LfDSUU}zR8$dGwf^1*4Av{{B)kp@SF2i7;ho?zFKV%%G~_GklHfm;E{{!=Mz1^*qHQ3zs4uaJTxEEt?>_ARwzRi%sjJAr<2q_dOMGeQROC+7uZZVD384lc9aaY177d`e7zjQ2pq^0NOJ}#YiLc>7&*Znt)xBLIt&3h0VwV@vuP-IuATz?4qTHfQyFbiyF!}0AY5GFlL2)b6xSX*CuK_AKBd~$j;o%cFw93chJt}9)X=NLR6>}3&?^f~5F=gF!Z2cq-Q6-OlOBfpF%XCg2y_wL?3ApQnP5e!;9Zx^E&8CMR?G=NcntQw*=2N|4q9SXqOXN5Mje}(I+(W~r(>ospi9#JsX*`M-Q$b54>R5RA4KH9+(jZ=E67_8*Px(C@KVMm*w}O|0lD|(9D@_u(qf5RnC0n8n8`RMT=CtmZm9ZzuKWcnpo}}@_{K)oORFn#N>!ZL+0w+|I$;V52J|s46S>$2uJ1%&frHYucInj01^@lPKd;HOoTJHXT9X^e&dbJ^ao*6PLQ~Zs+UBC1za;o491f=NUT7eotxpu_JF_u-UDW+~u7+_Tg7()eSSqlq7E!xXmd@tZHB4v<G_r_jEhd#rE(URclWiec-s%v*)<0c(h{LHyC*;EqLuz1=Z1|m_uj-lDbcKzI8<+KdS*gUEZd^eOR6bzYl>;}aeuJf#YQ_6ylt2AeoxZlIfjquc-mJMeQB^4a{a(FQuq|b}Wm}|{m&MjU<8>}56-gD_W?t;(;nxlN7yln>sz$cRYTI&sr%8_RY2L3ys_DMJ*lJZAA>p_O-6SZHsu$Zb&^$mA>6o-u9bF4xuFCOIkV0O1V8aZa_WE|fUR308g6^~&#(<2ZsH;-bR2z`dk(+8bdX;hA>IX{Z8jUvdpB9jpLhLkLTV<|hj^n2z${=YAu?j6=*c3kndO%7;GB6Z@m2cihlJ0dxyee*tWR@f7Uo2X|`Vpr?S)pofUXh^;v&>#axSo)Z13xc@ZA6!qv9}ao2Z`2!Dc*<*fkP(W36CNjveeyeO=Y}P6_dC^ZS)Rqg)u@38vkwj=@OZafJF&5E;+T~s{}?cakPz1SOy4KwoMx-H#K@e`Y|Y5P$L;!P#souZLm2%-g^ScHz*%2m;K7>3WjBZn4Cu2tENALch?F8ANNFAJ!wv+ut!u(yAM?#+8<0t}I9sGsK6!i_W{je55^$;%(0`)gF72zo9TFt<FTlp%x#ywC*Vh)91eP#%9|cbgTGTxZANg{BUY;M^4nu@K_3Bd~+u<jN<E!UYG;Bxs6`P0mVK4xl3cD${@tR2eG1?bs5%g)|N&pERL6Fy1nYs<%J7GWkl3jwAI9bbSM&eY!v7$Rug`~poNuW<Wg5;t{5%O4P%Q1n9vfmQ8CN<*9GwSO$4zL~%z@xct+4rEOIUA*iWuDa0R{QS%XQy|Qamg<ovb(O<=PPO$OlZHblT~}|V-e3$Z-hWARO=^oWc{U(fm}u3uHyBefxP&zsFGPAV;OhXve#b*0LpXgE?w{RezrY=ilKpcPkJ1IY0k?PYUrpg$740fCvt5>@=8g@Qm%U1PY-B(u0j7-qXmE&H@QuNqbPL=e{93LiqUC3Y`tWb@>?kxsi%{JuTt{xkj|d+V=^j#?v3~ICUJjWWk?;%oj%K{M<8^_gFieG^v@8hp60o*(ePTpY4cxKPo$HtOlmg$6^&JtZKK>ig#&;6xB&s}*mCi;)x+X_F`>S>hqRgs$l_NvHDU7k4(i*FQ<&HTFNjs5x<t|wk~u^?iPrmh&@S)KEl(yB1z>f<qVc%v!K~xRG1J;|qjY-la<g-7ZTw3eGa$&ipVx^4+OO2JDgqc=dq$B}za?KP{-8BJc1q}mt6ao6p?zk;2|@<Y6|V0FBBFXG53eWAE#;j;{>u1Onh4BXBm_=UxkoF|8Zkd1=nx3f(oE-y6B$^)@O&V5N`l`DMi575>CG%IA;G-*Ahj+-jnbB4h@0P?#KvJx<t|siRCAet>(!?c?{2N;@?d`S5P!1<Y8#b=l(e-KvtS_0_~8r=ld)3**p}-j5r!AuIhHmj+)77Qt-<2AZkxpYwLXJH$j|Pj-G<#_Mj)=zJ)wUZt&*Zcvpt{lBE<o!=IQzNWLC!>57aY2`Di~E90xR!#R*wct<{JmDv-sUC*mzs0ZTBY*ou7TeOJHN0ji-q5d?$qv(?FH=;ITWpubpX=<%UlR0w%Oe$+d6(8-Xi+hgA%L<E^IB-4KBDBgrE4Lh!(fGs!)o>_7;2M@j6`N^>BQBTeYw1(yA`_dC|B7I++#AbHMQ3>uqVVj$K**ji?Zb4$(%aR2&Qg5)2@AK<RMc<hE%)J$l(gkZW*;MbuSk)DsNa?FR{mUpFu`(xpoQ$Rwpc-GY+cdE0pWAc+Sg4``cEP@YntnVoYu}sf0cfdKBd=tKfq>{Hw=To$_#xg21xfL0O*cc-^p@Y0)$__z^p>EG^$6nvh}%Jen%h5kn|!%?TO{u%_<VWr<WFh21OG-U(UcoVNzUHX#-b*2UT*nOXatc(q}1Ydl~rTHvO-BYa7QKR?>iVewW=^Qp4H?y29jsNcWg$E+X22`?d^J&uzb4VR2Vf4I$}<E*3)pK^II==JWy$tCjPgCAw+H}DiEqP*L(u73MK+zOvG_lzb4S&Q+r4XQLum#<9yOBY<)*^+31?5oHpHueQ?{%`MITrUNnC97cg2i;j)rntlXxY{`%cat4qYrm?-kY7vC{eWlOeT`d>GlXNU(ldg{(I65hkA=TdPX4y>Qv4FOp{SaBZa^IQ7_dS!BAzg7I+{zxv3UqE+sWJn_JEcA{C;wL+qhHKgvOhiHYS^Sf&XVWIeg-6c{XREnCc--eIv?(Hc>XzHmQC_C6$Eo^fD2ynw==iI_-SvJ;+L<-@uZdy41~8!tfjNiAML+;Gs2KU)^g<58!PRw^SGg4yB|Dezh2m|PfWtBY8_y>}Ct%z23tzJt@Nyb-mc59C(+g@fXa&1PeDN01l^e`9Tl8|x>u2=2CbaKB{yKzk-Smm6iQ9sa0@)C(?01gV<=2!X$<7uDd;Y;i&}TZp%ui%Lgz_%DA`<~>ZrL3y#xFyY+_l43ZA<PN)T~YOLBrBlU7-&cpFax5+X9zqeJl%(6b{+&asTZJs0BS-)W;?n5vo+V2Bs_>n<DeJs{$IV6?oCWgOYgItOfIEFL3?N^smE6JHtc632SWe1WUj)zC`+U5XpomeHAtSCJf&}+45LU3FOSSNyf=Vyf7Sg#GHaFc%klv47Wc075LRd%I}!iP}kq~ChQJ?tJIAi;Z-Y`>}Wp-o@V(em9LtmdhVpKm(C`aEZ-FDh`N>W=PvI0Sn^9~8#}GJ-toC)E**{%TlY=CW^s5Y<VDnvgXN`rc#Ped{_T@{Ox_L0^@kP_vT|Mp!vb*iloB={N}nragw;aLhI6SiAou9N3NO5LcVmZy)@|uysB$LWIsW`tw}*I6w#$t{ngWIOH08nc+S~;nGh{iY`pm9_Ieq><3Lwd-O5jLa(=2w6vSu7CUMa9GGgz~gT>k+dhb~jNZCOaPg#>MZzFSfk{QPbOBQ^o=7kd?A@m271OTj<XR_tduu(({U={U~F=nhn<lX+U5s0*}VZV?R^1PkwVrcss_E(t=!QA`=>BSY!ocbmjSHm<m4fvA*vv<DB~V92`IV*VNs072oGV1&NChxNl;Ua{Tb3V6jT;L<QOM)&_M2qD{g&<%7g_*a14=4V|=l48&_%W3xAi_J363=sEX(1JyK5PHyS>e6Ob;Rk7}G#vVs89Z>AQQjbQTlwCkbV>`Ok*mhQh!gg>F;;NNQJzur^)FD@+4B^)+uxbEH0vn$I7p(87K;T@QQ=4ElsweV6$7+bP-wIqrowR~#&W!Lln)!-3;4cY|K3geYdwC_95m3lfpb@@fKCv`LZ_^Ez2RvBNb@VQyJ}vd5UAqy8Z29k2U9BAcdx~E`c(%_mo%ir1TmQTjssVrQ>kA^;%BtoE6VH+%K%l8t@C6x7&uo2IidGabCmmKF_CRe8}9FjLk1h;1a}-`TYy+Q<JZn7GW~(n9sd*QX@VlQs$L95JPvyTmB2v!fJ^`8wZO{&s*G0UJT#M|f?0@_-&H&1n~Geh-35Xm+ud93u2$A#gP;1~kV0XaTD#ChWvHeE>{0|;GKDun;7X>r4aAMZ5RqaN1OiDA!3A(D9w0M0Mwmf=;0c~u(KN>M&r&bDx;<6}zBOxE+1<S}^1G8z(_aK&j4^uT!vRPGl>=`B73Rs#-0nv&E_bpz0&p;xMleyi*gNT3eyts+6zP=jzG0X95xJ^d8ZK|m%0{})g2Ql5>uB@o?~QcqmS@?pSR{WI3VF%+6W-0|>Wde;@PIAdyVGIIEAW+(E{0svy*PKf;j#&NQ&c(;J+fe(?WcV4?R0M$q5Fo@d;CaalvcjSAh|GN2;*BGX>`kHWkm?PJGYjFMa4a-Do}ES?uh7Gkv><EsDo@*h{o8jX;o5PQZ>#j;!}}F+tR(A9VZb<{+kM{b5mYd#nf9{-^dwYSt-V_OA^v91}AV*sn*h6Hspy@oM}V8Wc=!j{B9kk^@Hye41fv8&eB;ALVwettL_d?7az3h(~i)}Cm-4eT}Rr8-@QA{+6(sgkg6yq_&MfGm*AU@vTjS?Q6Hpwy2S7jPLCFhI5LdP3XQ!nG#BS8p-N@qJp<Lo+H9n0u}Ch%WrQM%YrZD5MLOQihQX3QLYdUYEG(HwB%Sb|lNdtiNuC~&ufqAYzdF_!x|}U1LrSTA2|q~ZO(n_jHNWMa8m10eXf8Q7^NXHn*<ebFQpT3?3VDrE^;C<d(%>kK17VSQH28?w=ul@}eev5+m-0boXTYJmUi7SssJWn?TBx8?cp9Jk<qTN2wEFFWoAr=R)#+5%_M7D!WW!urm3c>3{dS>m_azJ@+o=A!oo}J6r9OX3pD%h>`lgN3Cynm4<@6V2eHB_rZP)m2>3si6rTiLYm6O6}AB3_(4^7bJgm1rkofT6?IQ>EUk<RB**2%``wK|MbJ{l28BrI7=$}UR;HP(dgy%NbUWF+2|y?0Fm(X~*o+gq|oBogk&f<#}JMNL}DXkmB0c_ktwbRRwD`5^T=I4Gz|8B<s0vMdU+bhmooXq<!%3vFyjcO&|Ymr=i;eQ01JLBO<;x<*;4r}afRVRziigYlErW=hxN4w#@@76a7%XaE2t5J1y>6?$Ufip?F{@{X2`ZgI3KbwT)_TU5_V)2n8fTE(lQqD6}WodBLB$|dZMtS_AM@?;%W2ZrTgkH;fLk4H{8JzUZKUwigjjf#JHE-8Jyo=$xKe$_8nVbF;GAWJKwK}~th8fUzjZbGABQTcG1dljV1Q|PNv-cv`N-jBzF5+N8Mkm5_#3()=~29|@-kWc~%$k0qKFaZf;A|;p-P{0R51sKpkf=tsSi7&04Gs<YEbXuo<aYifSdv2e6>*%!hdPE-g!3N``53BWm`zHMA@h!SapVZPC<=20x*<3W7^}%WFgbwTbm4MMu9z2Lhc);m<D`kbU+9<7mtkT*VpUd}8RvTx1Zf#EzW}UQNB$1Y6u0|$vHwk0A7@V6$67y!mVu}fBO85~v5Fp%10(~U?Ww}5Bat=ighIb*9prQFD=!U)+(a)Z+G=ho)m3DQdU6(Cp3lu*$bK%Z9x0BJ?Zitg{RJl|iP0`Upj1YD7)_iX#lubP?SPEC8F(e|`qB|jw<8&rE9SjXLNZ@fp6&1|?aZfYD4=6M<AW-Mx^XX(0`ZM9Pi=xxXCMeglY08BK`fS=`xgZbab6s}|A5g`WG9Y)sna=yaRr2A+UR@u4Z`vnclze?UDri*}i)FT?y&<Gu5CngMl;IP;!e9<8EA3hyON6mH)B_L?RbA_YsVeJ}sW26Gfh>^&_0Apc<*N7sIb8VNYKGP3!U_Eo+9%BW>G&7_b2)}?0H5lA;)A)L&je3&&o)vJ3?+denk$ux2UB^v0fedR0SHw+hiqIP3PkA-r9G4zfj$@j06@|Wpif_rrLtf*4s_qVHS~Naa6Fz%aj<7yY)bZK+gHWbg+*J18-!C<jfJ9{dg>6o+Vw!CfvyJ>GZ&I+pfJ0OnhSe89`-yMMVBuuEdIKv>pIJ=+ksv8+_5+sN7JON^UV||>P&b$?rVqxmm&*w<#H<4Eod4QvG}k~HMuNfrz0`v{Ws0ng>61m$Lh$hI+S&>hK2O5mYSc&lhA1ph<hoJCR7a?SQ`x*Y)F>`6>&B22&eOR3KC|nyW!^=4g`>?Ae7{|k~_T`YY^ITwfBYYSbZHYP#+QqRB?3$sA3~oDvYtluEsX5>T1ji6kLnLqToZiDyFOrYolV#ik65fFy;phWK{KSNOV{n*XP1?v@+LWP=p8)5*0^KRm9!4jjMZgU>8Fy(8pCE9^po0s<xzTqrz2cq|nOf)JplP#^Xza<%_oJyz605S6mJHG)Kj$u$a0WPUuM(VZjASET|$DJja)dqs5^vw$x1vmGSTQH^PFJSkMs*q_-Stt18XZ%v9b?1sN0*F1s3+x#(TZrkj$0K|?e!I7BqMP}bVJz;Qp`!-B}Gd>%GG86ZQHG19L0-R$C?OGbp!vAK$0;8|^|!lvT&R&j7#%6k1M=)h%>4u4Lj{sJf7ed2QI5QYBq$qJ{F)89t-2+hhsi8N4_tWeaV6vgsFD5k1=kx}XHI$@9?0@0uwGytI&I7A+px94qnJKl!(0_$%NZ5Sq_r^(~G=qK$!!w{8qU%ng`AJ<*_kl6bBXyO{9rI_H50q#c>vVEg_BXHY-Bdrs@bk<Hu->jQ+8~}-0z!sU$QOm1!>W?cjjI>{@7MPUAZhvoL0U^+RAyX69aOs!CORgYs!ChYod1}8XlIi3{-1MxB^5KJ@E}{iA6qqzzqvS1=@pZ&1nzR0dFv1z71w7!ViIn#C)1Kaw5**fFmSqvnvW#LQmZ{D#3<qMGxcW%6XM=QfW!J+GVQRv$&%JvoP!-|h0a5o->~R@5fPip7G2w9^IDiN>1~Y-VAB=geIg)PZquFD_7=xh@TnO$XvarUO=pG3q2_6zS;3S{+^yK>E*{Fu@J^bb=(uB4+7cQnS@#cO!j4qs*Fz)mPO@};M!+F@y8sJrk@En(-y0gyMvq|~@6Hgf&3yd^1JB)UnA4b!*j{FLbhVbjVj5>tQZO`fCd=oq0x@aq;^ktQ^LWo&3z#99dKld(r#Ns!k7t85oK30py!HU!w-by*W^;B}N(o#FQeUU?sAi}>$t%&%3!fZgO)Gas=Q_}x;FvBMFxo5Vgk4Y>zpk>1luUDskFv+&Dk?(4a?;qOe|2oc2Ydxo>8jHz;{Xe60ze4rB>aWu0@en&t+AMm|x~xy%KeP%y!v6Pk$2kY~_~-ijpME>5i`$G1&RR>uIVnEs?X@99Z*OV;(I_|St54--lVDbN(KC%h{3;#BH*|_er(PYbaHFxn&^*ZL;6HHCU0A2LttYB7akYjMiDaOZK1zi043dY?V}vxy3EzIh&ndB%K{BZlc{4N^CUOF!gpv{`@zIA*DGrjsfkTsy+Idj7vgrpRMDYFak4}fW6cdzt83A9^mF{&CGrPASd0fhaa?r2=2mtHsW8!8Qg<%+WDHa_HIGrrwmkjb)v>Un}*JT=+bX816Of^XGxEhlS7MV@TWStTEY%G??yHQtTC}~(mtEscBPqtw-LvOAx+j!<Y#HQe<__dAlLcWXX0Z-XRN6i`RSNFn$1kN;ff0WKrmyM@QVz^mdA;r?VmY%Y{>eh8f-VdCO718c>5AUXKwp1pJGAuS45*Qp97~Hlx&G~d1I#=pQ5sR-(1HyI}qD5hgd_EFa!EKQce}r0ty#?r&t&Q^7539uaescU~!_wKla3?wZ+LuX6@B78>3UaT_uT@<&U11@!y=3lh?vPKq0GN;vU6(~1(z9L#UzEkNLhM)1B_v*j6-AKf2q1}%MCPMqGfkbXxuJz`69=pu91|P$iEy0jA(zKZc-Q4pxwo>xc`ey@U2yb|c4e-PjD<U1QnVuLO;|Hgl(&PvwESs)zpO`h&4*vDck6F@^{Z8Ap=fz-b*wHSj8w8P^(dih={N5uMo;vg{Fu8$YZolh7Z)EI=;CUy#bx}lw2HbityNctC8Irsb<TxMvuAQ{ib#<=apYmJV=l%+ja7$bV=$Cf3=IQ`i02a0MMMw`&d<TmC@DN){pXMW;t8#)Qt>Yr;oE&ZTqJswA+&NzpZ*c1?>U$TpReIX=zl-hA8C}%GS)~&DB)Fcv7?O~POMbq^LOf1&f95?%7ZZBpHNQz$$D?)EtaRTI+XTdSIKU>ewEQuZ;t)q_4cbF8usVM)7!SQy-1g|FBj{V*b**|>MuESMB3x0U2r&Gv6PsEZn1<HI={7=3V%O_DI#<RfAlAHwtB1&!<kGbBSk3aTI~p}rfKi;D(fz|b09nyZjI%=U=+LP_2pcSMT#b-Sc4;FGSlLmi&>;a`j^Zv!myfgjhCY*@kO5UjuCp9bcV?w;YfYbf+Ypx-z;kIG`#bDngbIYk%1fH;Mn;3qf3vL(_ROM1P~pWG=zf#NjFFU(SQR45e9R@M`g5gLMmS<!bc-~GRCjdErpp^txGs(jTG7{sdTrM_D}oseL(^S4q%+|%}M>CTYpg2w{%weyuNig>wH^h^sf+B3+GSy9?lA-g->6U9wq#0|6`@nK1r*MUY)`j|5ZyPwe&X(YmEEB6x&5h?&04(@J3}K_exu4%b0Tmuyw2yxT!G`0002c0;50x92^n}1oCh^7Kws9&a@v{4FEj+{}OF~Erw{_DOp}=OXh^FO0BN6kWuUwfkW4XI4b?Tn+u5S;ph?iA?y=10;%{UDz)EQN5p$D$lB&+rBu9G0}-eGo7-8(cOPo}%vt4Aq<5N?2AQnlz&f-!nvS90XmOYfS|ZdO$^03)jzYk|-&U*T(8<)@ahDCdyTCgXeFv(#r8`VD=(}iEv?bp|GZaMzSQE8ke;3wG+m0KFpc1lv$Doe11!3~BCMHhKj|u=?qnc}Kj<30h9gwEq8MbQ5$-W+_SO4LMt%7_(Vga6ALRl($)JWX@$QtLmo3p%NARvCfA36P3!L)iyNDou^s6z{Sn{-$jib6k;hG&-C4F#QOV`yxWSYrM`06`#h#Z>m!VjQ1^8u!e>Y)@hJM|bV;a>aBfd@MGJ12c2KlUD=qbX{eF^ka@`1?YC`EgGhRrr1=u4-$H3CpKK<q!@_mn@i8?I?s@HUkc~Fw=uB7mm=XPg572dst<4MC2rGWu^Il(AP$OM(IlW%pnbR8?rIq*A?tbZa#&g@vON-xSdN*RD=&f@CJin9hG#HIX-Cg%L`O1j>o?YROKwb<q`u0`CJjILI4!UmHTdzR-vdm~fqAscYzZ8a{peT)_GaC^rn=)3LP~)&P$x>wR(1q3EW#59mp%B<2gGl_4J$ynNHeqO=maCkKkjj-I@}H^6vT~2(+Y&6x}W*7w2Df_9jSF)ugonZ?GbOEXduh1N6wJEr?=R@09>01fB*SgXaK4%t9cvsC0;Ie(!4l<mBbxS0@~rGJW;qmYyrOhPFC{Av>b%y#(h!|oNUBQL)yKF{vx^ch!hlKRsd=BKLh;4y1bBss+%y0wI0kDtPdR6CVHWnsKTgaAbEwirJ-whoe;=78ovuc;QJ<t&V0IMF!h*(!x&H%C%eC>rkvHBsA@t}U{jzEDe!~VPY7-E%^D2RT@AT*@-WI>oY2V1SL>Y#AIZZ=dpG{Xq8h?g7LrNStbHWkl-U>#!EbqwJlhi@f~9gCb%?={l}B8Y>+s?v6=fJ0Exl?~#+pj551JQY=Um~)-OcxJ_HMtf;&|;SbJH8>fv8zpZywu|zXQ-EEJ-lZ+T|PBdha-CmZE&yE)AL)LgoQTudh(MRhcs_0ZzR0qR?EfE}dhHgzMvO7dtBj=)(la15D~{m%|j}Y97`sK%w?HG2SQSCUz3MLBe>1dyrfkj(7Py>GC^|gX$-M>dX6E8VwB0ItLq!aRQb&#4_5<3i;XMas(}@P=o9}S7J;GNT!cdpa3zDdv!6e5OnsB<c7=u;W#R<-~c3?X8%PC6^|YZk=X#HRC;lz;L<>1j5!C{{XMitrxvH=BC_E|ja3Y&wIbcyZ#y4dfo?Q!yImeD^mIw(BOuAw8|HrS#_z5wG~ybI@^SGWjauJVtU7jzrzkpM8m`3_%(O!b3)zqWDp~2~hf}FWC?}&+J&BZ)o<%1gA%LFrF2id=+rmZN1po+x!_fnW4@5X0YaU085Gh%9^xD}DtukM$&aXm;^ehmN1<Xx`;#61&*slf(W<35xOIE2mft8_3Li8uaX&S$hIy-FgMie1f>5B15u9)yTnl*LKJ|=MXARGV&vfss$l#s~sYr4lY$xK0g0c=!Q)nT>3RW2!2;t(4Fmu4Z4CeQ?etcN?j1=lw%*79q4mhs67dIVQsWtRE16H1~uecNF;Y8XN76rw;|9uN?TU*US<wJetEOw#U`=d7d|=Hl9iuPy$$1Nn(Gwf+iRo)q(8S|QmM5m7`94MB<^5glOZf#<P^CAHc8$Mv4-{^Q_uVdr2*8Md1C9ZC%149;E(|0tv``q9`a$X*|@1A$c6@@hllAo}u4*XrpX&XP<fgKVHLgah%sxPU>|MFa3tL*7|)R{_Rnc8jAx$b~o&Oes+<F#8k@YZ{0a7F#sA<WwYCEe!^%Hal@Wd{s~(Mbx-rGT~^{JsY{^^lPHq1MT!ddu%C^9<R~NA<?Z}6X7N&_@<H^KAZ<aBlHmM4jvHYcx-UZV~+{N&m+fz(*PjXGTEOEqS-+u;S*PuuZYi|4WC|u;vFR>Hyj*+EMlFL)bk{n4;oZiGX2pNE!AL@YJKuYH2$pGj%_l-LHSLJ9w7?iYR5*qVz&x$KMTswO8|1P(n%fbLLHrkag6Vd@kEHs*?9In=)85P)2b(D(NzvnnX{lKQFI0Pj`7+nkB=D9nK}?Qa5vH_Za-V5eCcP_n?a3PE<A^=Vx5uH)wEsbia8^;f6%V+eyQ%Q<{rCppQbZk>t~1g24(Lkl4sP6{c0r~-%jL*m3Bxq3@DD0zLPs(mLyU12hII%nJ2xyU{-xq>tEL?4v4u?1V?mLi35@dCh30VMXBZc=TVCX(feg50O|LM$>X|pqWQhE7ITZ#E3F^S-kdE^*THs<b^?dz_;DxKdNKQdaY|i}I?PG;R~c8VA%TJ?BP5&!Cye{yF&_%_a!{FLE*YAZZ(R~1jQ7H2pojBT7v147iL?iPv%)%QnwWvELY{ImW+~~Ao>LNX+Y=dKF?iYY{kO>^atw+p>9Uk_=@_&jI4tK1_KVE~d|cRl0U(u@6WkH0M|8JnLzFZ=a?J|ixU`X0-OJk`4%t;WrRz)Vn#7nz9+}I+Vwn~#y2vJ>{o#(|=T)hm&IENgy*zcZVFK6xD8V=rX&k%)!TUPUVVc4|^(`^);1_1r9}k1wOEl{rC5Jg*a|MdJ4vo?+y;E1+^x7?=sVLaM2x%DAPi02Pg`E^}1>E$m)FeesW3eB@igGLTXL4;nQ&v6p^^qH62qxNws)zoSA=y;tkKp?h>$OGKPYFeG0D~%wV+Jzdm&2z_exLW^rW2t70h9rFIv@SvwP(Xf8Viv>fudPF8yeE&fwFt*GY*MEauA3@Zo;JQ>D(rs{*z`+5u%$`;5pfR6kt<7t^C<q48^a+iwxm*uwK6Fo0bTHSIyA&u@2t%s;34a=BQ#8h!8Y_NpZHuN&g+|x2nUZi?wsFTQf@%g=8`hElSgyMDZmstbV!i+5y%`GR#DxPOi)*5Uw<8ZW{u3f&mZiD6W?p2H`&bzMhI|eopIBip*Jxu7nIYp|t<yPq181eP#FFrlQ7Qja=z%+*-ba$O9tpsWSCn2Ic_e4H@>MOu#J4NeRcdz0l&Lyt)vm=fPv0f3K*AAHC`L$#6JD>kA)Brblm=O}|IOE?|VJ2=~q3B85&lT$gvD9qo=_cN(n2!8~kealnMsXDJUm0J1u7At1wIFfPdksNTXDSOm<S3k}Km&>YPr%Xg6CURYeis3+yZ0(Da>R2~cz{yR5wFd&{Y7{POrdi4Ry2p5DQw=gUT)Gl$n+`CSz58Q<m@<bNvoZE3sqpI9JOla&YRgkb%63W1aoV9dD#={RIY$F|29>K4Bp7E^7Q6Alcy)In%1nb<>;goXGBMxmI0I;$yhU*`y^@fxO9sJ;XVYsv(rR4eINJW|A8wdx>egqqR1bN|bEHz$w1b5WRF^(tK7Z+p%E9B&+aS6gLc>n>QN^k-_MgoJO;BbPB!Z-GSx1Iuqa!gu9xd7s<=OEh=JO07}(fU9;?j^{iIlOG*C`zJV7p?t-6~<BwISY9cna4;Trl22dvVXhX;NwqRdQRkJJ<{g9xIFT$?r)S+<X{e#wRvv=zf80(X>&S4;`fnirW}C}e|kTC9~oPQaf(YQ(<OOi=JuUty0kY(G&KMNAn!C$e8)M@qU_M7)DO`#cZxPz_oTMmJ(e^@p->BJ=D{yZVE#=f-_DJ4kgHB5?_(|qA(doOuBenNxnrda5nvZ2N|5;A)3erGYFwa)MG=LDbh*Cj6o5kVst^!Znt2=(ycsTOWOvvQ7;H#pBO4=+TSi0Pn#}|$zF<{JyTqvY{I^xI!<bIz!ex*M0rqU1y!|aTGW|k7i<|=iM62|0LsuItniwMt<c-4uYX?Ea1(D648_BtN>9T7+ll-sx0jggYWk59DptbgE4(?vZBB}!0=ya!&exD(LZ}s-Tufa)PTUi+8V^R0<y0sn3f|4#bLi2&2ZUWRp?*cS4EkLJldL%Yf*59w6%nh(iw}$6>#z6yy^(W)?Do;7p4s>EWTnpR3-yn%Wm^KWa#Msr@Ug>t6Mq4085FcnV=rk6>LxuEobXFC^b$1qg`mzQXj-tm288{nq?PO-;0IpZOmvicf>CBzMQHl1ZT0GzP!s5!K)uq1Oh5mT!KJ2IerZ3dUyc+1Gm`)rB75;|^AiAoWgWrS;-QqT{EhLj+;sZs5W0-3<1jZa=K!3b$RvJ+-_&pOvJS0O(?hwBHARj_L>er*ZwN&U#1qPGxTTt2IL%psAvB;pi=`z3_w)fJT7S$=c#CO%$@?I<b$ihAwv`fwZ0CkO{XP1IrPM$1uD(RQs8B(ySHSNGjG9E(sq6snpW^5wDmjEqa-H>*w%_>@t@-cuI@dSB5?<b>9_j#Ta`jmL@yn4S(70dz42G=qWP9p*+tssxq^wbyP3T~Ewq=Wcu4of=?e>LiC_-=@~E%kCk7{mp!ufAEay7pAk>Ct=ekto?QwS^>SDbAM9Y1Z_?nnw&oinzAYc~v+|YSz%qtjD^Gy6^&RX6Vl?{%B|7(uUL~!dVQ+YELgjb6es1e+9#LdF(Xh`|$B&J$~Wt;VZ&^(^=?9F-q1QYiUEYF5uT`c%tVh)-V4%Sp8MVfzYGMTuKC{8s-`rES^@_KMLjq#slded5k@2KHM?1KVMuILsMG#f%y<3HKeSMqTu#>otgB0Js7JyXb9BjF;(at<Uu`_1}xCeOXQQ^d8e+P$z$5GnG5H|UqFX$pc!LY5x&rT>}%ZN0qBt|UPfVNyY!!P@d@Z-3VAqYbBpeU!5Vw^qw3k9#mN>`Wx_T6BP6d9RItK~C|x^YDM5&?V(@h=kz0$wY^mrTAQ*m~Gs)CzdMGR)`eiNkPJIv^@jY#W<$zR<YloPpZVfi<Cj;fh59<NX1P{r5J6lrhzJU*?Slfe`2iAc-+l}SzYPUnwLCl)EKxXe5ApN;ZBBCS_vN^*}qRSwVpR_dPOO2CYrKas<x8WEyAl-q|QI`-MSFWLKk4$vea%|vOmy8h_ox^>7e3|xJGR6G^J}IzpwxQCc{w1i~#Zt5h{kcfCVEqH03sOMh;DQEZ!lN9Ao?DD5$kAvRaSSfV5(ynm$l45J($|AzdW`yOU@_z6PeY+H;1jI~ir7WRTmt1;0ZRgBDb0I@vdN_<HBo@9;W7z}Br^-dGF~qyZ?|VXvjAR3I~FvnMk0@+es;kHDLd#)Zx#(Fj$X|13}eLzr9S*7xmuqQ9C#X}A{}_^QljhVEz-H%ltx{%K@k+r8Hq_VDPiZezwMO&qta~3;o$Muws0%;qKDynl;y^H5*i*=AEi`%?Rb=7ZL6tj`5?ma+;DCosO#r+QQ#=!vgNwXHh}YZsU+tEXn<=d6eN-OYTF%KZC#$yfsU*=p<dWW&q`#ZW9pYR`qIBY#G3;SEOK(Xyw!o-)2`ZZ<dzFtL3K?3P{1SB7$OLC=sN9x&*`g<u+7CJP1lDV==4_d7@=)GNaI<!B9;O$k4ZfVlIOLi-o<Y%)boFDk^Y;h{pWm$q=K+|@alYrp|~u5fo|vh?sl5N2WiPsZ1`1iJ9DQ*QplD2Z%eZ;5NOb~`4!Ezl|!<Ro*&ky1vlu&^rEh1Au^0mMg}M77j?0hB2-KynyI-RNLJAQtC^cqG^JJ&7#eFT@);U|Ye~XM<1UwMAaf4GU-nEPvIMg-u_lx(+2Iy`=^4Y#Uo1t(VOMP0^Df4hKG>2j9hD583#=VDSt>yoHJH<kW^p7)VXmzP;6PlrYsS>(Q9hW#vVDvErqPvZ);;lnc#m2Asv{l2v~2U$DuyPHZY`75S*d>Df<)s0_0-fpgIqSfAqnf>b4sLuGQq_SDTX%F7<&&+HMySJLxiY|G^LJB<F^8>0O_J6=Jdq%>c)22C8p5}*9%C!-ZnUKy=N#m>X1V!`9ZorWq?-v>s*t8SJ9PdJ`NI1$m6<XQFduieE4LRWBYjx4|?<n&eL-_CdjtAA1k?iB{XiB!_N%wp74^KeHBcErxUrHgaP2}MKP}=RURGia>YPYmCY35AaNDm035P{fdq;sxqf?dVK>2nFM#eJZwePqeu34Qgyd;?h8k(Og)+pV$FxY7l>xz<)aU_klnW%F@L$H;E(`wEH3V`Gn^Qj<6t$}<ykXHi-%5O}Q>8FQvH3<b+rer<QK;UOgfo8p_{86~F;QVBMNvk!7aUcLx9`^<I6=)@&^sT`eFec4T&GNr_Qf5vP_hx4r7EH=b{RNt-$qAz!t@5Fc?IovSNqFh(H^;>qT6YcPx`a2*(Zaj%;cNN5o;CwT3iN|7UOU_B=(zfMnA0r>0oAqoz~;>pXP5W<mV`Ta4OPh&wtxZ1_+v8hy!`|ZET6y!?ON8RY)ioRmFgeoW{H|H!p9#3hO<>O=7;kvX|qkf2im`1M^`gPT<xC_x)yUHAVKi-OkN&K5Qh5h#H`H+G{Hdhq99qWw?J9-l3QFeZC+awO6@C><Qf2<N1S)JNbJbY*-~&E{PL}yDd(ZhCr|$hszN|Fd~p%4NwGyPrODj6S$m9SDnSV^Y=DaNpnCsAFFYrv<t|Dz^e>)H>*mYwsf?TxO$37!06MdU3kUf@fK>y=pBU9e+M7w9PHa;S;#&^sHkfoZsCdv;;(~Kf^GoP{fgYBp<YIG02gqf3kbTB@N`BE-11SkKq3j}3fypr>~0A3F;+(TTO5a)q9yt8m$XEr3OqA#hGC)3?+3p!gbp;wNZ{lt%o7JvQ6WIdDQRiEd4{)wJ$$#6tl9ku8DR}<jt)+3pjlXB&@fW=Gwau^7g)kY57BjP?!IU0b)UDeA|Xm`mKG7<8@xz75SIVwSh3qJ*g+pDtuw~*OEHOdK=Ai}0#gE_pws$8W$B;e+6eFAqJ{k+%w>xyRLy(|(-kT!#59-aO>8e0gm%EqzXGu$O?$;*i7HnSZHuZ%rbKm?@mH!ZN71J_he=2Y6jZqWI<$$_gfw{wdBXm=OqKq0LHhKTpqRBp=_4~Wbnv#IXLO_c6u}M$_&|d=42BNr@`R72E^QM|vhiVLc7X-2l2UfOrLSyMrMQPEKbfFp?(x8*O%1;Bt$U0y0O6lETA+V;HF*xsphn%`PKggauA)EW3w^cg$jW9t%lbzmWe<zbv}67PXWr!Yd=DCg&{M~kLOgv~Uwi}S$stjG_awZk#X1XHX_#5*9gw0smVf-Vbd-0-jKSX;Bz$md6a24t${4)LW%Hz*4Tat1KBzC->VVIH-ALk4q5>aV3?mXMph?_kCZ;gbl3p;a{Ba^W?x1<Sif<Hl$U)z*(roz0<mEAW8ED5<mo0`IE&_6g!ATAah!{acS7nY-eUuVtWDHtDKr16(c3sS%kxc*E&|v7^*W!yuX=v3!7UpOg=^9Nk5_DA6V7it}E+d6fLW9EMuvF<+IF{#F#uNow^F-MSdhg{%g<}Vgqe~@-#z9G;6CFJ&USsW#*9WwLVMK1LlKg|w%w-#~M;Abl`%>%by-y{fmH*R-=)$_L`9)M9e{loI!vYNmp3ydl?C*QlgT}TTiw(fEre6&pLJ&iU&gqPyn*zMN0V(>dI;f_+RB`+m$Z=eNZ}8r{OcxW6clP+P9@{n7bz{Lh$qRlL>H&dVyz+ZG$EfacMb13OS8@z;CXt%d4@E#?01*R!y@7iNGyc^t#Zu!iwdu+qy+35m+&%wv{WhMSNx$XaU*lt*{YB+58W989P7=-xv0c(y*e@bIIJdS@tM5Ilz8Z#23amh`_#}%&Ea62y;LwLZOKegO;5z0ng@QoeE#1uNLRBW{CCq)UQ+V{&mmVLHwVJw2Ftrl!bMl^7vNp?xX0>wck0ySu3!I92Vlpm(*Pb(zBp`&*3SUE*;TU3jw<p@j{n3av47nwr`c%tKhK644?p>zks%6*OcnqEVRA7dC%CX3LEp~~Al2q$Jys!-L?8!V7J-lRyzGTlIX-Z@M+UmL7FFz_=B-4WRcCl#u1X+&*cx#~rrMQZqYd$)zxVuJ_9zIM-r`B&^XHzPc>-SC&l?<~X_9lE25l_9bcSOeVO-MluclX;RNUgVex$Haoy-_ezC8>l{uusVe`S#nRmoSZ=z0si!UPK>S>C?woQ*(uKsL%y{Oy4N?f53gr8=AG09IE!lq`3|lN_=Jmuv;mg_;;x$cUj~BxOsb}9u{c+QegPgRD-l(|CkUFpH_1%^D43#jnlfRduAv`P5WakdNZ#4sfqN<^8B-r(;wL0Ai>^<f(Qgwa^4WL4;Ws_09vDI8HstILqxHm&W4_9J+OS1IuK@w)rcpYfY$;T`nQ0|aZZKV0H43-Wht%;*!icEyJxo~qa6NULiUu5{H2&!$X2PT96N5eUfv$$%Za&|)xkKl5Zv%%bun6rJz9x7Z&{Smk1P|XwUC3>{x2EmNiKfin}+ZtXWTP%Xi5#q751*n%=8(JCtAz!6q8P0i6&9M2xYVP4J0t~-$Y-<Q6R;68D5lllT`oNBNCJ|6N%pZQsRQS`q$(KTtnbd&WX<dbDaqXT~g*^AZ@wa<jdT?&%&-7k|-}WDcL>|LU&J*nWzZ6LaZ@m;5(O0Hsi+UNm<xvfr;>lSkEe$Eul|fa)Rg3i;lL;(MssJq$dDgw;%_MR+)l4tkLrBHEF0!%BFB;l|KSAEuv;M^XjLpsV}oLE8+|+J3|3`4k#8Rw+d3}y``T%5-6m@nB-^n9k`pAn7<!+<>oWMR^T>vGQi(6-4aoSMD{GJ+{_tFG*jj;(W?KMXi6{4eTY$tVy6<JFKKBh+%T5JR)WyPRP;*=y^D+nR=kKq1}KztCkN?UF!0T-4>;q~y|w0$0B-q0@K1FTDld%hB(z()b$IF`OhQ>aTh}!i)O%?{kKsRrjOfl8H(bh>9JdJpAq5Pr>I}TNeRZbujA_2n$f5l*o`9)ZeuuG6vcE58KSrOl(GYWuh%Zk`+#zBP*?YMYVCzi^=QDnZ8COyyPN-U1omo4VD%+t=J=Zmb(^Ko3Ok%cM!BR#K{k0YeyesnWfzc%U1&>aCaS7j4bQIY0_45P9i+fJ7mN9v``4#6z`vX<FX?5$*MdoCWn-T6BqWIRyf#n*vrJBT$jj%)LqmF;g032_WAqgY&JI7y02}OD%u5ZKH*AwkcZU6Q54D@SoxXV1WH@2mv8(tEy>6z^ZU>Sp6_QRKBXQS86Uc-oSyIqHI7ciaZ>OU@+A$4sm=Ll*|C`$$H?&}_WqPott3eQpd*Ta|i*?ay(z5?EqLtO!qiJ99D`?H$)eSDjuV`mc%y~MoxRO=30=~tk>|M5~3?g_St&qf~=0IBjx8?X`u$blIY7-c4F(cS%NmZ$<q;rMhx+xe1s9mew)fY7N|4yS-KW}xh~n>|8_?9j5Bu&YBVD$qp8`VT${__ne&ki0corg_L4D4II`HX(>Z%NL_yiKvO|o_JIm2VML1{|>s@oZBajYyRSr(ecNODKmcoGg1*8!`aRaw)+gqT%^<FjtpxvI=&KfQ^z-jNw@xUFi_`^#<>7Wqz=bl`RUO62WL+5Rrd>xi98ORSS`*)%4LwNNQ@^sGd?Z4Bmaz31_hK<Um>xV+6zrkX^h5&6TFLE#w#93Tw~AX((Hx(P99<`(iz8}q7zQaFm{&C0hib_0YFS786;1eYuVawHzL0&f_0-qG@UazB6?hTsjgM;Ghb44q=~FPW(<PU7Wv~=Ps|vPEcSAQ3$v}f8m-qd)A)X-vr3c1al^>=;H`<SzMro$*-Ge3Gz1PMG$J@-tsk?d{pxfz9Ot`@EvG37l-+KxP5{%FCKXy4uCyL%3OeA62?ODdx@M33Lw4X{Cw8seK=D(=SPV@1N!Q6_k3aOzZwO3dS;$Zjp4Tfg)+J~m^hvlSjR)F!kR%SD4C2A8-;`qc<n}9^v2YpjV3kkPub35Vu>hRtF>G_*U7OPqOW2zU0rZ2mi76~ZM_EUY0`alX9U}YwPL3}uP36-kEBL<}un*4k?{x_{z=p>=THP+ZzoBu2f`eo+_4T_ZtEL+a&Ib(nMOa)hS^b)srBzIH?_EMW>J^a@>eMZE7@lK=hJ<IvJ0PhFOK_GR^4G-Q&?W4F0X{VgB-g<iJU8T+A}Z1QfVw!J)#btUI0!*v;(8&ft!|PJ8fX$%fTpS}%t8w_ZAtT-N(}G4Xyv@`Lb>B9n&AXRPiYNo{>w&|O@)nIixf?%8`*p~@)@i0^FoT&q>Y>{ZdgFZcOLXQ2n|J4mSzHnwna0MYh?d0q_dSc$XW`{ml=F+U}|%lApYSBRQ^Vkdk|qdUnuf`BTVIQS<WS5sNN-CME#PH@qRJbkU=$r6tl0?B!|=qI_I5XB^i0LW!?LZwY^1o3ZL<^HNuL37H0_ztiG`xzdaz_7aiI~-JKl9vS+bLJsKS@Clq>iLYJqB)9C;=rGB}0r5_fb<VOS-Q*XGbJ0qRVi3Wf7W{Y2JJZ~%2VrVQ(gr?XfALLfDZ~ah;svVS-K^<YVf|n=FuZRO$I@QQdc+neu-v&knySr2--V-i`Mx71A^0V@++MdU>S)4zEe~z5gRYYs;oL?O2EP*UbK?k(OuiK_3W?^AjQ_ebzFwO_4!Z(F<@dWo$Ov6tR*yI?~M(^c^$KlIi8Jfi4`W0IXGG9VWqF3!GNc8@m8-Wl>aCFUwm>f?GfbiMa3b9SCNe9AQ5ag#f87P%xl1u-NQCPH)JT%e+-fmdo?<1c<<C`y5iye+OngWLx=Sok*5tF<M=3&;-K6e|Oj)MBUqYWB|P{6d;T)MdwEAh4mQ2BY07YLqQ8Iy(dffJfC<HX*3iOgj2T@4>tAK#Y8*1#F@VSPZ@7Gd7n3!?>ru-iUxKP`3D){}7y3871T6z&77wulYd;`nNUFM{U4ZgdCsqGBAlT!R;K47Cp!9N35>E^hBWBUB~mSLA}kC*?s=rPYT~##@AkXl!l41&9-qoerlZS=nI|@%$5oZdn(5xdx8dTIQ6+%2PDON!&mIatVk-#8ka5mJx+==-_g;roI#|&c(WEwpe(y7dK+@(M{=i#-r3akeRyyV{1cbE`Z3izUTw-67ZLr(wG=%zR6&=3B~u7b^To43tmNi7yd#@l%g@qdrwYNHYx_b74UE*Hx0NDM8%ee#@F-fLhpG|W?MI5WKrdt;cm7~$yQ;5kFkj#R=Fdih)*)T0(-?|fJ`AzFiYEH7M~i;V}1&i5&U)Z&GVxH127DFszIQ7*EbloGQVj?3Mv(&zfGzhltvc*>O_cU)xkbXa!>(nd3fvZBErFnS6v@z^2V$i@VXr_se+9r`3Y0gt*?s}R3$Y7-q+9FW>>J;34|R>S@RW%THv{-h!~wB&ZG&>8fqJ4cuu>(*sZ`Cj<!Mb)qJ;%izdLC235Ni(Q&D{rA~4$nUSrD<-gmvj~VQ(=hgrQe2ld#;MGAKFB!@Ico{jH674w=UPg?VwbnT+WYY-X;?nbzXu{=^DU)e-^W31lXK0Y6aK)_km~6y1wJJYaev;L(QTm24qheTRVGDM=%Im@^WkB=atPc%n(7?!T4B|$JkbSL29R<cpYGfN0Q0p&SkCPOPm$o-CMbNHi?b!&rdSZO^tD5qkvE*OLFke0^aterf5fMe}E}Bqv#=tuX)r~03Kcr2cM5aeLnHBnT=rnPzXY<>^Mg4v=i1|R3KT%2Xd^=)?MSyF5(qSc|Uu~s&wgb237DR+Xh;v996!6e;mbMzD040sEf+9!F2xjdt=r-cRN<t%Y>evkeSU#5%Yy>FaP;|2TAr+aBR;sldaR5B_W(y4!i@LRHFU!9jJh%H6G(N8v5G3v#>ZVdOxV)Jgfhvl>3cdvmkI>ER0E=g)@5D<A!-Zww8C#kfgj&7>9V3F6!4p1eF-<6bYGOQV;v>cUCeet~Q$P(&40^5lq+IAS$BD7-Lh;z|2hv7`#dcI6xj=G)|BDnd6ww9b0RIq^pGAg?m+T5}>={VU9ViAEbUCp)1MTB~VoZeLMhv?PbG&aV@(y_m;=8dzu4fTTcZoBW$6T@6-J^mu4!sOv=$Rt0d3g{vaWUTct?dN$GFp}4kbz|-(wTZHv9Dd_z!vB#%K{h4vTAXnpDawMXiQ9_VfDhab%PE$Z->@Rt3o2RR;`%d-A;3c05nRj<y^oIQqo0J{Jf4LgIf0>3i?2d5An18zqF?AQ^0>I3j@UTbI}oldYB~4A4t#h#*x*KqUq@?QnD>_K)@!no!E1s0Ar+9RYa8Pn#Xfm*p{uA_&brmH!Y0|9wq3krL=AP&1l7z<T^R{wd!$zl0*=SP=XLmLlc1>@Tx(hxqtK!{765>)!1zJp0HM0x8mAF85)F<M;}meI)?j5Cea3|1cj+Zo4mVluUV;v4seTT4l3)Ji-;enB>kb{VGP(8&lOpV9hqd6Gq<<Y1}lqQoRufzapc)}F)?KddI<t&OEJ$>acTG+{FYUX_)=yR_ALPF1wC$WS7%Yz^^B&*@AD)Ie4>pNv1ue$NgtR`Ds9Ef%l`!S2kBuL%Z+kiB2-w)#+|6(_Zo;V=UH+h_>1DVb@bi<mRu=0-L4f6P&H1s*5<`%_1m_Ijy4&F24mAFqYypF0l0CqxO}6CE%Fqbd>BL9fcr%jOf+{$NvKLo;vH5%Ui4n6C=iMKvmn?QP&%+qG`v5&N&tQbuKv*9Hm7;Zl;}k#JI^wKeT6l_KQvQO!Av-4Xvpw&J3J6iD^>Yz+r{j=8Gv2+;)76Hf>Pw4p9PsJ3XxLx(iSXvlxf&#amZV$QTs(NG4%J9QBqmqnNTJyA=<{XYAQeCSVBU_3a{v)^%wvlRTPcZT~-rz?miF8(J^~BYkS+1a&&(ESL9^6W^QgKWv~J48wSu%1PZzE5cW^76+<l6wy))MyA8jYEpmd)Obt!ir=SNZ1WSA5OFr4x>q1E^z&#f1pK|MI<_7kM2`A~P8&_^1(#MXTZgT=ebXuw+HlzDf>&{2w+&Bp%%gh2U3L5%}%(IBZEcutO4g{+d99MfK?`+v6ZA9hUBDrvxlIlU9^=(bpO&7D}G0YoCf<-wXJ;R>=BZRT5KD=8=XNnJSZ#CT;1rB2XaYcbU<O1H}X*>juA9X{fd>52Vkxf4)*@{UNGI%IjBN~2;Uj@)%zs2-ZvDb+adH^iKW1Urv1W!z;7n-~s49dEK0_7*B(fvba(0wk|{`s2Gj;arw5R<27fJ<bGeOh=ge3q2^>b0|Z{9E0Pg$I*Rzg5gf=hiWZJvcNVr*HaNsgZe}<Vc;EOZ1-L$GN2-cM$FtVem#HlW>}%8=KBR@w3>O<WCtYvVW@5vHymjNa}g#%gr@1%)z)hM9D86nFTLRInaQi%kz-JMvuJCi6%J-DeoXB$h-Wrh6n@%cSl|}NPZ^uKc`awotz|@n>Sf(VHQLEM-Uoae33iq2bzp%NFW$GS}G!Nd;?b%wsHaQzyigb2}2ly5GNmYFXE`rwlkFL*p>Y&3S7022QV81y7O3>x`;N;r*HWJBAd8(wR<H&XAb@%5yHMag<ZAGwV4d~fw9+h>I<>Odv!-Zq!gt_mzc@hnZm32s9(V8;FaxvRG}JssV+<Ket`@MLksnn&Z269VKHgTb1TBoN&xIN^}+;;T%l-DGc{0p+e72P8b8d5Y@(Vh|2PM$rWS@@2*}OL4N#51$Oc)cEz<A|Ji*~F+~{UYqD~OX`5mGQp_N~QlYx$Pp|5QJN0}k<HOmNQEJY(Dm`IML4GrADvLI=d<*yw{G73%rtn29`Duc|I1|4fz6Jj5b<kHR6nTdrm<OIc3dgZK1CK_PLnm|&i9RU$-M2P4NNh|cZ#4vmPCL+BTbchhn&uK5SrZ-Y30z*RgAH8wpydc-&pasqkAn}yNQsr|Q9vD^rN&1H;@A6M7Q{8F^B)Ql*uJRQPA>XtFHo#5yfvGLBA@@Ym$ZE#9a)?O9Hrw1+F?FU+{CT+7*Q;uyJuBe{sUokkoD`vb*1Lp9^ffz!y`TN~@CU*6clyz;`@8kft`>p$JGUN%Kn@c(i*eEsQIS2~2}HY5`=MsS2*z-B>G9WEvlO&3P<l2v8rHI;SeV;_90FZDAg+>Unv@_FN5MqEgJq%-3c%@k&-04%{0oCV(rE9)?yhy84ens!2rZ*9rd(H(Vag1xyKQB=*rE7TB_^7zIaQWPC@?+=(a%o%mITp4peX`ffkNQa27{hL;0orb7EKD(o#ltpCPc=t;P62{d>uu?!?OK21M1+=Et=eZIk)6laZVV*E2;cna5{$y0Y~wj=nKPmg@HmLpNg3gq<ocqE>)z<o|?6tfB&OXYu1asdO91$r0{bYKMqiDM%(EJ1lpIcd2%*#<}7=9$H50OD1<Ndplx|?us0UgI+(Uts)z_61D*Z%vR&1H;zm*Vb&9k6@yKf5z(ikZIKgF1H)p;ql(v<Ve6JKj#V$46FZhbkg%8qwseb^fZVb#27<YbL(mO`kKEK6gD0h;&<Dj{zyrH169SVy%y+c%fI5OXV4IK_5W<+we`w+2wx9}_H$Hhz&2SX9#6CKv#NnGkQve%(GRbog`T|cqDKrZGDN@x{FH7Lq8){1e+G>uZ5m<mTijE}MnzzY^n%qIok)MYmk(NiRUPAZ&q*pAB|uoh1UCNqxmr8lF0&w3{6d~EfRYr~$Lwd4dIb~jb_Z_tJct^nI3U*qqiV{VyROX_L1j;l|vUqNO3QrioRsDk(~N&qpvQ}GF9{F7<+Lkz8`lBX2^oN@2ZT_xyRpl~1abYV()xI~+t33Lv6J?o?`Y~Jf9#Z#^cd0aqpgjwaIbQigj|B-KVW&ng@Ev?339OuDrOB!^qu09xZSf%LMbEeRaS8{qMo*N%7!`!PkG*bXRy3GpLE_Kag_T%q`@IgZfz`wV1s1a~NE!V>?8f_x_;VS~h>uFhdX7a)Zfl1<61OuWR^TLRdW+5gc!6*)m+78mn3C!*=hS6bQkX+TEP1zpU{(}n#t}6*3uMxEMSvX>8#H0%aXp=NrP7^TDu*Me+Q1aS2f>wh_HhGDm4Yp;U;eN;#7H#;&t3sQQBl4EjZSlY89BnX#;fS_h+LU0}f82FOpeH}iyZLZnu)mOGx1c5_C+(ge;8Q40u)A>`*tPw(Za>ecz?0F?t|we4apV!8QR{e4Ma_L%j$azg_#6JaG_w!dW8Le{<+A$COnCh5J&DA8;AyW8gZ5&iQIFx>dR7y-+nJS-9!p6OSP*l^dXyxA!!}$Rb+b8*k!q9PdSr1{@_LAHZZ)vxD}+kGfS#4?G$Mv5q}InmP{GW`uZ4R)ojMqDTTGcPo|!>CyPWU^uKp^wWB3-z97lXB!Ad_iJDW$_a{iEa%xShU`!hTKyGwg8Vo>kYiZQ|CV;(wTfYZ|m7yA(Yba96_-x-^GQ<cj1-%@4!t=|x_xTE&ydT*|2=JzHYu@Ut3a%FbyO&;@z8w6M(BgvPgc)C+Z1t<7pkPSQy<c{v%1O$gvl2^9Cf$MyXwM_is)#DhU`vviSEI{A{c70Zs0c)&lumS*iu9gC-<QQ-hhJ=-Mz8p$6W&)IZh6@?*|JDlv%SwBmmv_*ICdI4SPeb)#q^Ank>^XPXuMxih4oW>Ry7%2jl$dx|yqwVMy@aE*w2W+)ll=5_88wSPX?HmURm8n7)4|~+c>!XqimgkzV)TvqcV}8D{X`2xAxCyAC|EY{$$rs_tg$!>%FP^3f|5Mm!(91Uu$0SL;=v*mH=W!0_1G6XZ`IPIlXH}2(`(S^33blF{Nn9PiaqVY>+Y5cCHdg<;nc(t_bl7VBIs0wLa19#B^F{B#!An{4izko$*^N?EwaWlfFq9*90*lxhTH-%q4?3pj4c*e_~7{4h`Y9&l&ZS0em)90HMk84I00_zU3#q)o%n1YJ^@hu=0b*+^Ap|JdFGdFkVw*i!k6(ciWpIszky7;DsO<Up0^r#GxLpPP$i#48pyJt@q6K{Kn5p`K~q4_Lrug!GM0j$<7IK<aPb`U2f?CWX0Acz4#{6oJ^ALkxnO!j3i>uWsUMl3G(M7<C$TAF(H`bB#6|zf`gOE_zCaPwGb1otKLO=Vu|+o}1D#j@{RdKNFI1dA9aCH<jooBR5r~tybk+EJ+D&C6o%=ch)9JyYSfyb#e&E6lIk)&0F_37|IQG~l2#uu-sV}xrfR~>)!m8SK$^IRmhipw$dG=Q$zX$GWnr*Urx+FiI6=(t+-$Gxgq_yrSI%2QXmN)SV6K*tg457_KM_RcAYsX4^+dY)-JTeDPOYmgp)K5031>)A18&8OELVy{hl3L%iQl*|-jx%t77OP(K2N<?0^Ey*VS(q7Ml9D9qAMt}5*|&&gnNK04)VqUq13<0}2e2H1*@ff#c$y4)2|77~*FAtw9NppKTKny9pW6C@`E_Ebgv99oq`d+ji+A7)pU6-%x!iJ0451q&`WF*aFj$QR<X5ScUH!X-MG9@c*#7P5abFKMVanyZ(fNT`9#|J)H!OLvG{O*9l_jt!azDXttU_|zs=Nj()YGz%+2M7C)M8R&5^92G?H%FoFY8dJDX(xRkp%`b&==F&`PAAd2e?esDf=3CH2GT4u4=9~g^nf;r;4um4YuGr1j(*P0F{Vcnky6^CkzW1^rCusk&Ws?NyD<qOlq<xWGKV6%j<4}0Av5iBB&Se?1TVnKb&}olZ*eTtz5T$jrANwwlWf5^0Wr|=|v8X-plpVKL}tEmK{4i9U%~y#PFD~vkbn1H(S`;)Sqdm$Hc)!A#(AGra%jX0Lz9uf4E7DRsp0NYFX>nH|<wV=iU1dvR!qX9CFm|@an}Vmo5PY3wIL>a3wfm32EM;lG7~)XuK#Z@XxrB=uPEyxIdRW?(Qe#tbYQF?v$L#x@D(?MX3%xhgPy9a^+pQdE@#u%h-d-ZRSLD=JZcZKNx5bTIX3J#+!^F1UyEu#Cfcos)4XKo+30{<3q)XWSgT(6dwm%$`@~6Y5GpQB^3#1i5t1^F#$$kX8pLo2#fS%1PSiLpzCkviAQx^JY}8zD4DNZIcpjus6U$^e1FFgc(!XC(m9p2Dv3uWTwa%ryM{AJ3-@Cedi_9OVb^MLeEDwG!9)eQAvzd7w&JtU4W~0Obh?GkP3-J^Kprv<hkJN^VC67MJqbI8eiFz~#$R!gTW|xPFNr0qpJkX9aSsPe7~4nLUsF5>4A^#VPQOSjDBS_K>u^oq=_tMToolFoP#8<$hVC2KnG6b6a@Ze3LxzuR3yHh=`kjC>B9?9_qC#j+&=&%Od2ra(qB+yk&~Uh$l04LRP;IAfx+D20PeK@QS+y=kD`(9^NP!;vByY%6&zEW;Nx@+4p(`Eqb56>YZ-dFb2t?h@*Bt^`F0QNb8QZTCq%Zc9?)otf{mh^wf34W1bfIVPf$tjK{<P6MnEwt(Ci`T#0Zr6eIST8Ch&CB;0qaye;rT*Py|96_3&#@S_yLmGH}gs7Ny7lkv}0VGiLMYhKi3;D{V@MJ>(3Mz=i*%~4JSp$*kfv%1%XT6Z+heg`!eS7C2&AY%Q3nDj|_QT2e%&;$b2a0L-tXDhz7uul9Fqsy3x+QOI5Xyr)%iv@*iMBRdrD~{hDe4R;#<?#peIh=6BcU&(-6EYz|Zzg=WLs$FAER>g$<5VCa?K<{*gwEZ0gt;V@~}Iz5uNBu1u9UhFVWF<9xiZ~<N~$0Qwb@7r2UoLC-Q^z+f2BxTVyoj+6&F`-S2+TRApMySsq!$uW=Hw`$<@A^Pi?E+U^EqNk-iYr~`PLn?NrJO4Qia7K>Ib25&Vo|);Z$OP~ST2gp>sXdypm0=t8rJl0ZGQ@^Aq8vm0I_XU)MEuG6>;Ctc5zef=$gZ53e^f2xuWYBgb`&5o}sMH08XTAG$}2Vw%i0Y$G!CAZi?jEdWDFvV=nrr-~5&n3W7eyPbZIBN7r;*DGjht7gqE!1zu>?)k5DdN#DKZ8hjH6QMQiFcNiCc|DqYyiHIy>Zz$s9TDwf&(`P!p|KdB~kzt7|ffGGRhiQ-Q&SSB#k<Pt``91GS=o!e2?ob=`xA-SWqpl0@di!;VT~DPFBN`zV7s-OjuTavWt-`W@9Xe_wW-xM=O7~%xv1)jb+={Y{;>|J1L?YiH3mr&_rIrWN!(vX!8x_0fzaIwDsZUq7=bw1JZ5A-&i(fg$3mi@^7Q2&|y(e)dsSlW(@=(>o?_UbQG;{SuFD(EvM-LLLmfFef-IOK<ps^Hie)xnD2pK|rlu_*{6+_Ij7HK7O>RZGfqM5kW%ed$(W?zs%ZF|WmlhTu9nav5?&YC_M_Bf(=4<l{wbz@YDEhx*b%H4s6fz}SwQ_IJ9e&|fE?TXN~mR7yyIku^q_>USGcGI?RE%3KJ6XhANL}3({1?lp8q=L%D1DRPALpbQtTkz_l#pV_22xN%m#|6?^NRcg&%_%tU94~foOrfPnGRnVjpl&a{*G4w8?1csN=C@_<kz$6^%(XKQ{~_42p0$sqAmseETPH`JPjCAtd{qZ+QSrPLen|p#bjigWDMt<9UK>J3W_xiI4r7hZ6d2u0uFXLbLR1NZ4mhn7Czjly_fgUSlZPRv<zl<GZJ6FX_t=epP2)`1z|9pOxLt#NT0ozyEH})^HFi?UV$OtbFMdxgn>RJNBXUa)*@FXAad2kfkheyf61@l<N}er;>Ase=IHu?hvYgd+hXEQ85i%^6?ykcb^la?CInRh(%N8%p9B!t+OHW3`Ada}ZjtWw2N#tM!WmM<@mD@5b^mRkoCpRjgg=%<NGQbS~T@)h4i<>4iaO!rt(SwBNP7sSc?&#*96mtk7^l23dYTolm-}5YWvHKH5mfgVMAq)LwdUdi;KHD+#ZyKlg86y(1%YJyf&1O#?w2s-OC=_Hfwn@#BfBqq&moPs$X3jZ+?f?9*PJ8}?(>|qm9Z~`Csu4xhj4FfVr<z>Cj!C=#>2rW(BeuV;QXInNXF(@%6%deAV6ieUh?PScdza2GWX;Av*w$MV(b$ZU;x8$PD7xQKr;7DG6r$8956t{yp&)Q98Y&lPupjc!VwN?%v|5p4p-yDW4$R{C_tKxkSSDnD$0W6(ePAPu6-?`-8|jQdq=U0%GBa4Z^Id@?T<aSctXI=<;(rBu?f&ND-iqlJuMyG2#Z8qha#hj`iq|4c0I7V)l6~!dC3DiHhylbMEUXr<vAUFt>0*%`U$Ukkp@w!d^AA7NycpXL5I|a}w6BdQA{{iT_(>j4ofTlFJvizNR<WqP36=F887hXgUADC0&x#^iSjX_21!aZNKF#9FDLQtfF1QDBPsxS57IvZ`RK|rLNgWjB={U;tz|f=tiLwaJ0>sE$0SEA~?!g1CIi?j0QUdp3DT2|SxUW6AuGu*sc0j7xq^hUlrH;f~=)1^N4N{2xf)VMLA5}Y2Fmr>UaWVVl#Rp(NG{)fq<4gQw{l0dp2*niK<7gs~N_YmuD;XI>TZUKKA}sC8{fn|E-t^FPjhj#>fL(>3W>G4chP^Ap!>q}3AWDmP>Tid36Md0sHCoxBWO4gMqMm9nJk=oV$bh4xu&KuUQk$c!K_P|;gd)5obpKheyawfn6!N7@w*s+{r)=y1QlzVSvlw~F;1lVmc`8th+nZ&60=*y=(!ZGA+f*i&e>G+FgIY@5dL>VI%&D1BurOIxD)7AP+^p>NT;Ta(fzcK#!2Q44AwI;pOUJJd&d$!P*g52d=8d=c8k<o*UUoTN+_ZSo^Xic>hu)5MJ;U~j)vYE|hr;8AZOkN&<~QFgXqVL|Gu1nb;6qU|x5I6~5DRdwo0ffZIl5|o0=NS=M3*>T@Wa{#-E_RLzNNXD>SZ{?sLXC(=_%+t1&q7IdSA=N18(PQK$yji{0)OFMMp*w#(|`cpD`oRGPpSVO^w>Z&69NohEEw(NY?RFF=QM(5^;q@perGpbJ>_c($gP%q@m*U>aFgcKSMcm36qws(Qxt~7Y%Zu8~zOrp?TjH@Oz$E-l<$A@3B<>h_?vikqoXWQ&1EC^%XOBvB<4@-mKY{z-k5dSR%$I`0WE_5n1)zraeHr8DEZsu_7c8zi!UZ$`AOmRO$4zS?wN!zA9%5S-?pJ*aqRr=#y<30TwT$o00IhUTq>S%=*ikg`{{huVHFob@?G9KKWR`7Eeib$;IDap(?&-0HnG)QF!~Tgr1n~RMeZjlmy8CLK<Tyu|_<Xs8(q@?%3Qf;^s?MY4rY_;<#;i%~^QiW+Od&dt6==r0yVon#prGxq6zS(g^{C<q~N2(*bDv3$eTdY}K_N9r9yJAX$H`@hbuDum-YQLfp_znr`Y~MrkDp^Yi{>hYKIIr5YUaBd$HC$cmR{|K+qf_KvzgWYa0Q$eh|<gEv^$E)Q`sPOf=rYU4#V)!Letm22cX<J*<vL?yoZpB8h7NOum9U36C9N38Jx<kSYZVFGmUV5Eg7>Y*Uo<H`V75sbP~g|?oaYUH7zh;#11Q}?19-qTAWQ>|`#2wbH(KR)#yv5DMcB8FBS!yP<Tyw|Szf06Q6^f5oiQ^}*$p?0v5YirP21aY5Kqpj}Bk%l~U{-^&x{(rsy-)xQxt-}8iUEP$&wbm1wu6z{{+<_)kd~EOYs9g?kZjQm|ulX;;oYvM)YXPwZI6_d;c0>-fI&!h-NwQ<_n{|N;plMm?WQxcFs*~+pkN3}qeSsq!p^I{bcc7I~nHs;&ALFJzp+v|8d84r$=jjnTOrgZ|F^K_B;z5S<z&y-z6HYiovn_BR|1sCevNCuhxXtH=auao-u+{)Fbh1!w1!>wZHsQ~po~B;<_|jM~Kp<9=6=^UH97PYdwoe9KaBe$F{?9n#x3<1IfikQe^r+Zg=-xOF&}GkR*PV;8<3vuNzkMIg$(E#h3Qn_e{1@bjClHEhcw#YYDV%f-?lmc#&e~eQuON>uI^w>dVhWs3YYzuZ_%HlIm|98ecE_06OKr$@MOD-ls4!FN@ZdqA@DqRITXKdr<ca%G=gVe$PKajIx`|c{Dhpc0)nd&(r0cS4W@k{`EeqW=|H>jPjzNehVEO0hYMw=H!ek?NP^|R#tvRmu#<Hkb^XfmGPK|rMzH08eZ0a+@d{#Wjh^@Fg5GJ5eEiH#b#zy$xuu2oA29{Ne{?b6zhScjmOgrppxMxY~HED^Pjp;qk?%U{=8g6G;7b6Ed+&vGSNUSll#y%^>zsi}`g4&QqQ->ozQu~I#7Yet3>x@{Zc;!_Kl7SuAZM%?y>ZQ=Vs#MGJ+8IhS{SYSsSA-jJ*M8C}<Q#w!RG6VM)E69aQ^A9|*243Pn369sUFXwE@JQpw?w~oeSg7%9bXp3<vh4Xe1km_V1I`Kw2>oa0$GM-dpvJ{SI++P4%Am=A248!A2Il6H43M!{9RbKxU@n7o@2l(Zob9LZY2c_gsq(14K|YH~K-c}-YT5pQomZ;Noiyzd4ao#)?B38Q8s7XhgFHy!Bk!THs}+DG0$5MigXX=t6?a0V+EN}%%U$@UMp1~4Old+w)X*=(O!p!A9lu2MW<l)t>R_?0@W}cH*^wbAJBJ~?L8EFyh+_SAC={?jCa0*kwi%39*$|c=R`)yt$U0YMEXdj1t2e(ewsD2$;Be?E{!Sc`&hf}#GEzWk02sKt^EM+_u$%$QrpBY-60ef;a~q{yCDY4MCf=41PJfwHp88yOYbTFwn@J`XCmzla+34A!L9&@VK*38;uWb2U+tr0VcPiWCrN_2#&%HY!<50S0q-e?b%fEBJHGtu)ME9oh9Oz<<hL-CM8V9%JB51V7ILcmw#l@3_Ez;^j;^88i?6k!kgA1%3|DAdpotv<Q_k#7qpDrTXwL^=#r=Et@c`(JPepy_0Z|YmS3>>0#ky84x4^N8bEkgUj&w0C`JQjsU0wm#f4Mn5v!5}A{K!~)x`dWHDkl0&{);emJ3?DQ`OwbQ6QvD*+y{r$x$Mrmd7(9R?yz9aP-79Y^biLy&XR9W2a{!HxYKBvZNC7swPC&3(7GeE(@eMddJSeO!n=F;cjC9%~fNF1sxZ6nOS6hVv*mN!n5wqlGzT=N+kr0@pVpq%6)^S&oYx~9l`Q4#^3v+c!>E%m8fL=p|9O8P`;fTJVe--WW%U=b5Z_ZHngma+-sa9T!rJJ!OPRQNj8F~WCejZ~jDk30G;4cF+^Y&84(R~^W7S%JBjyy2chOvlG6oy4(i7tG&RM`!-mvRpzj;#cAk_3)NJ@UW(K>AC~?l_yIxYmjL>NsFeAgSfaF5O=f)-M!L(H@LK*$}=|fGT}tvO)(dm9`F|m<=slKi2aXgHl-{Un0(Jm=HTb6=dQGc9^4iOV$xOZTSPKHbT>d-R?+fsW=R^HWL3ajOx&2j$+?*Hww37K6-Yrn@)nf5&!sfl|m=?|Na%?0}Vy+0&J#*EL?Rb1>d~F+u9s`Y1|F}pG0b~wQO!S>Vet!jT+J)z{xt2)kUtA`~pSpG+KbC0_4aTZa>e<PX|W@XSRsrDd5i)M=jc($h$*Pw$Uw%5jN<X9(=U<6!iys0ssW?ui0X)fVY9d=~gzFtyQ9)V?5#f6`=8yyb#7;SIASz=O+)HmvGoYYbS|yzpID^vjj*BPdt=XLN<Xzw(OIv${@U^j-}i`qi4A0O_&&}sx>Cxn-~N$*=S!H%<8|Zi_{Ty52`~56ui9n{ijONRuR13Q}>QO72I^Y?V&>ad9f0?Q4`_8mPT+NWTbP&7Mp}DHX!Hu>!6)yO558yIUjqOZ|ddV&{6GfE5Nw6Z)+QhPjMG?B#pj+5y0Y9H<cU#I;#c&0bFNgEx{_yms{b+CZ1ieV+GE~*MLS3J>8(|a&}w{E4z9oGP30oTIRx-<@r#&<kucZ!Dmzz8tn`0!J`^%d2MK(`{sD9Y7&CGjXTS04v#(Vbn*V%`?z;bY>mQ&fB0#6LaBXXORKPFjTPa%6al@!amCd$`(h8n?GbA1H|k*df)*gOSLB5c(MZzOGs?@id4CYy%9~EH(=c(B<2(}Wl+OndRnDBnIYWJLd5`zbt|hFjEx>T%{w-;J)tk+z!OMJbqC#%(D(y@%UKgwU1vQ+|ZkM&fE=V1XX)1L>21y3J)PDTs24MR;BEZ_*eUM_zJ(sx4^U%rX*AQ?AU#f4alUz`h#1b`AI<)vDq#kBWj#4_8)4d`2e_Q(YTT{d#HTag!XDDxXRV{x^fCNZydugc7@(3mpKU>w}1mZt-iZJP#q!RP}x`WDi(S&t398)073I!}`@>NEe9sTcat4XSHeCFwT3oK?e(}HnjB{MtHca@Np3s~t~^TIvq4`#eC2Q`*vUOdVZD+_=@dXAS!MDThzt67-wAs4nW>)NNDMXr3Pv%}68@Ws1nCOgAFc!_~BQXQ)5qtxW~6nJifd{9H&Iq}73_A$cJ(2QDjnu^h2s_QBse2h|O)l_GCxfn3K)g?dm%Zmf1PGOI<$-PvL_gYca`4nyP{(@f?=kzf}dx?aE>;eWFt?rCo-njdfe4cr0$Cwof81Z#_>`!O3;2jqy{cQl|uB4H_DhYRJFS}GRTmH$jZ5u8%g%`?z(=!USi1hyD!rA3~E9WT7;JuCHz8?FYP-!fa?^j<$F|kmETy(ks7sboGsk%KGT~ANKA-1U_%nMpb)+(JzJ?l#tE)LNY&RV<#QYY}iI!saxhQ~ai!u4-V(~tCg1_?bp%F%wrB4$!xm}f%Ai5?1$21)ba&hr&+rcirUwO3rl<xB}Z=XvloL?ZNY(Sz5q*57CS*%#KR-y>S^0D#cg2)215#wGBupir4o^}p$LPm%KyDNA;4$M6fS$cVDdCg=sBaAUpr2K3J`IgUc=QN|!*M27;Gawks@Olb(;U{Bh5O^_Kq7d&pRianePCyL7PRHylMN-$4uyFuA2u{k65_8x1jUkGAQgnPk~bCnOl-9w7O=P>j2PM3x!VyJrULO%oq)?qyG!#$}1#xK-O-+%QiqhB9K@R;Vjz7FNsvVtdSd=ib7H<xyqEx}!$H6<%^J|x4Zz~yErAul;u-#;^SBgB~a2QVw}vFeY7^v0=#&vpDh;+Ro0A-RAm-BV8v89(p%3<3cXF$X^A+6)pR9BIN$2$lGOXF(qly-AWv15F_iI@lht@@^gy8C&;8ZqX0Ln)2wnAnv}2T2QHH(^J=}@&`znbXRx->c1aubcKN#GM2ZeDnMW-KkWar-F?7Gn={}n{h1g1rBWE_KfrwwHCBkDJBJzZkMF{BaRhvo(?>l|TT)&#8ZU*Jh08`<rm1;RqkGD>Y=S4>+IWZx0G(R0@hJf&Fn3t2F!W7#rzlU?wNPCznox5}=k>yiO`Z70K){Uc@|_@l(IfhZ4JAWLRf%z3XF5P}m0IgniWSj3vhUxHxdu7I(-h;X`}S}CE#Sv<Err7Ai$uf}L2({mZ30zWi~MqA#)n1kz3nElZK4TGVw+a?r*vvn*=9X^l2h#YgwPdUKCdX>)c`j)HjPf@G^Z3U0Y(XY*to|NgQAgcc&B7r`10kGYY?c^?8uv)KY9E-IuUsu*))s-l6>ePg9WfLpRe>!5JBDqk`G?tO@Cne2O%I%uBJ}0=eM-uV8TPS`XHTkh%oH%H!n^FLb7MHYuX{-=_m^hl7-?NfRHM3HqJK>&0+ySt`JL4JT!IyOSfG*v3HUaC4jfF1o|a~kjb`n&BBh}(F<8=Aizy#>J=y@jTNH9nGm062JhC&9H>pABZX^o=m+9w*-BD+3Ut<8syi+!tOcjmaYB)fPAE1Fso)YS`&vKH9~-R`YVP0(eW9MvkgGO{_Jpol8l@=h9bN*T;{D^v&_4h>CV30VakKHYbpE{_q{oCy-5u~jBWlXcFOyMKi*~h9pp~U(oy3(W<(P5vcrVyj;1-ZB5e*{H5GDcxQ}<yxmPBBtQJ7rdOMRpaM??jal)*FbjpLygYcIn~>nVTZ{*gw3a_o~#{Io2R`ELm28Dhk2EdaX)q=KX?lp>LZJvSk!(!UuC2z}uce^J=7p+roV4iNZ5qNY0#D8_aBq$@w{@`n}}+w2>4;@4}*@nnJPH+os<4p;oBS?KwtsQfsx6l*I-so`5=gNZsUm}xo1)N?Y+;&%i&Xt$k1>jsN)hT}ontGxATAABn+78m1&k(mgGdkmLG<9fcqFC0mV-o(gY?DN-RRatPR%o3xTU{<@b^s~QwDYFYvt`dWg{tXDX$<=v67h*>5wl)x86V)v*9bmxcriq}ILtAZ2)+K`K<$PnX>T(uJ%|Oj=e*3Pla5yvmP;+h`ai5x*&6e|=!z3tP&3%njxug<b<^tlw+VM>C=U4!WM&=k!1@b4S6;~D!nJiVuo9#b)h^WLk8VVEL`q~q&EuN0`*67S1Lw%=Rf`sU0D?P|w6>__Apv_sQ@;O~X2{Dln(&NeHI6Nor;+}7#R`eDEf2AsNNOV(9h|04Gg}A#z)fqjG(idMrAl3O_#6kIQKmXi%c_viHnmTC%Q@b6>m|5TWc+g*m6{(KYN)qfJZOoGEsL}?*(s-sP>Oayc?=A26xK$!%p_Zy2(gSscLM*ThP_&_SQ}G_TyL}^!Jnb4)lqj4wp}px}W86?ks9|rL<e<uzFrTgBM$J;YyO42g$p2U4>xRwKNu}nF#1<CxR6%g|B-(%x@qv0D%ijFw5Aq-e-`seUfMkv;p&OBSvN(vbu<u_;vlFRm)WVA<?aR{idHL7PfdeUSvN4=^$gzQ8&dYqVo&eXN*yVA^R(<2gI|HqE+z9p2A1GKjz5;ci{$sA6DWh`B%29)~v{`U~ssM-cpEN@yT7-NyI!7S;1mrKCH;a7UWRo20#JK9<*rxx-ihFef$(S=_)wvpFy(4?0fRc9x7zu1G_c18Mv*&mK|LO}hyUOppsR&BJpIL;{kQ26czM9BbE9hrYIWG<*t&l?k3p-1yc3Xxq2{vM98Nz`<_uylM1F~W4Q2kqsWyx@VcjelJuh-wXa)dL2b&E<mK)+TL)$QZ3N3W%yE#fDm^}iN7Cu{xOJuek@9ghinoLWY{DB(noh&j+U&`f{eYtke%GXZYv<Ua>#;w@8B?Y?O(wRGGI7B?sQOnTd4cO_L>=9d89d%(w8EfEkIburX+#{2|CS|`+&j@YW(uuTpsgRMrRJ&2;&-7w1qwfR@`EKa-l*^b}>=*b4K<+;1dRcy*rs!toSWKL;bK906NhX*GI-|nU&e29+p-)8WwzOAfq@#>DmS%JEb)8;P)I(P9+{z;%o2!jf*Q7mPOC^PO5EG;<-$zGyte>c-IrXlTKtRN6bfN31#s^>c@loi2a!lRy@k=-*^E-)Lzw4DjMet(2~L|$=U<VYKSK(5wGTQibR$_oXqg~IqAF!`XF1_KSs&n2^`LFjrF!s1%B+Knfd!0t+!_t2JUoVa;+-4J>^)9lFeA>&1x?x1+c&YAEb?HndTIa|(yZUiW<OakoSLguwR^>jV)J5V)9EoI`xQFEt$gmy4TVM48UP)CCfia8`6sqO){mr#hHt%jSnU&_l8HRxDxM=<?6)9+rWR2U3%@o5-S+%S_MtU{%QfO=wD0J}8}f0Ajws-_?*IzC6t0Cv*M{OO6huI5{?a{;Vf$c2|AFDnXG7FpZh%;)#ZR=}l@Xv9J=4{ivCR%z~x$(k`Rq_vQUSsv`;$AbWMWXq?79DPIzK!4PK#*=b*Ka^6-XPNEp-%a&uyNU8(z35f_7(0o`?nGe?tr8glaoHo$5LJJ_&^0EfBSr)PjoE&fUofJ~Rg8an3(Zc@zQbl2*{mm2<_{2o{fWyzSmGE~8X_Zu!@3&lUvQc6${zAt<zi^Yj~Nf*fHh6$EHRPrO<)0?d<;MsHj!!31Qk+^a<$|1+IRgoG^|!`994VVmq`mS9X*tbhwbM>Y(%<uT*$VE`7d;p$|;cF{1y_{3rB1CsuZF=qsDNelQ2lOzXbjZ@FzxwhIuv!*M#X<J-ch&{7T?#XFyPX=QuQl5%ZRTCKfpBmAKx&Ivk0EF0%0WfWB)lNx>qm_2XD%9Gydi(2s3_8OdYs%cO(0Nva*t0URSxyO${#6!5iZlT5sMFrUVSojr8);8B~_NUHSyNK&hbIdbrGe|VJA4&B^(+Rg0K&?}Nvh)sFEn5TxueCkU3W1<h|WR(~K?_9|NiB6*K(|-g;SAndV!Lzzbx_fPe+i+x6loz&0VmZp>?ODD^?zWBiomIko;AA6%dr38U1=H&!iG&yBT-)7hV=GZT1~6LJ|Np32^#+9;Jac8f>QP@1LYbM?dQkjP>iYm}typ46lPd{X#H>MfjRKeH#p6&n^S%O9KBZ4g+KWVUq``-qHRla5?u1x<%*aXE8yY(R#TD_GKr7%-NkEn9H<xnio6#@n_M*<@ban@F`G#EsL2Zg(DpJyt?3v4Y=x=f}2Kl=!f@3`qq;hqnFbcW;>2C+kSl`Un*#hw@lwD~3W(<Sx!PwBbgGli=ILhK;69#a=mG~A?Ue=2N%|DLh2lR&^;V4Rem=~REE_wg>v))qrzW=lXfMY5XcWtW{Xqsy+-W?#waWi5(uLT*$ogw=fiUVV4+)<6J(ew097)6wXuWwxV?^p)RO)~8xCgNH7OIOa5Z0+s?hrR27Xf1}7;C~7??1Ex%D8GZze2Hy*pn&ohL#%c?>XML!g_7;8U7<4uRNo&w1Y>TmgPM*RIP)F}r+{PpRboMadIce`zbu*VA1^xH+WhIo2N^pEsW@$ds4VsezVP_b3;uS<Jm#j--TtG^xS9x)PW$uiRFNK5EPf<*A;QdYKLM9PiJd0)scI(E6p?pW+IhpG7Ky`gJP0^#wPN7S?4k;pAQq>B$6P3Y$IhJc$u-?)i347h-^V;Ia?4lf#ey&-`k3&K&XgGMN-f{USLYJAPEnqJ{a%V>RAvFuJrm(1yrQDZ)r@}KUt`B6|A2vTDDVirG0!~tpOK`pfYfO-$+`-SZ-XuS2Q%D%m8R!a7yCgvAcYLD$g7*fejuPM!`TLrydAyjVzxPcwba6kcwkj1p<6|(_FsToRZ=BhH^^T!WCD5kYwr6XiT-gzvE}441W|=Utb&LMQy7zEkh7tUgS*Z?^gNaE12{~|ZQBXrj|bAkH-xWI5S?dsEq_5BYKELh7+*X2<;QnPHN%(~M3SqU(K<r^DJ?{s<;rgyP<!@zp`f^br&-;<@DxTF=k2$9yr?(4BOL`AAnlmLHE^ctKg(qS@0T4>?$qG!<JWbKzhs8T&gEdF4Z(!Iijwd%T0n@*awpH0C0St0KZS{wF9xufKfb0fM5(9KoIpYwsafkMn38w$ZIR%2L;ExCO1`VVi>#sZZl)tU)2=B|-p<S#PLAub9d{QuLLx&G_pe)HEou|HmkBZc#ja_4bW0GB?iq(Z(<TZuX+Csf7YoCGt<)p_`&}sVjMOZ}8A0n86nj9<k`MCGNYQ1Bc5JR#QLnJint(<w!xfKx7RD!~cUpxds}Us&py0x^8-LJ%Vq+@6cdCAn9!biH17t5oMF)qEi7=EC#G@B$FodmO9+Qr~UKz;!*l!(tZjweQ#r3N8OuGc|W5vY|V4CSgSz^<5^f6CrQS`4N9t#QxC*}1lzt^&i^^qRkmiegv7BsbF#@m$IRG!+w^C4L=+uO8U9hKk7!E}k)IS(NctjwTn4Gyz#4QG&Xc7Inpdna5YthW_raDN0^v+K)gL><aI+7H0HV5%>o7>sKu`5iywAbLdU+vk~FVy_D$HmEa6OQ<<Ml`~$tH&~80Z9<=hpD3-_MV$j!fuM+EKk_jFul43W-Zx5&F<jcnz+Q5Q=87pRt~ci4PMNwF{rz<Zjh3S5gRjy(Y53%SLAqi47CTrVtFe0q&0u(v5&T|Sw0COG#=7)Sn0i^wf9lI)QuVvG^U)F4)vs0F><h1As8n-Iac@oRF46~lG}#(NLGZ+6w?FPjgeqI_cCS9&&!52^0{r(BggiBi@4(id3<sOyXtV#GfPw{t5Ol59SH`E>As*3kap*!d2fB6gXR%%&Vw4b$5gk%#F@#0$z(w8S8?&PFpb0K!^YTL$Dw-1y$_ppM3|%4WW$I(F&#6q~R5rqz0#v|)ShbMCQ@Z}zQe{Y?y@lbdRRWo!B(M!jCZ<!YcNx)4qlhAv{`3G^f~lSodUQ~AQjO%nmcUbsQ?TUrH`oUTuW#LRtouziWcAxS^3(a|U*HdCq-J2H$EnK(tP$TENv1QI)nFll0ZYKuU%2&?Y>1d(%AhLf6C@p6nx!x;?hYchcMT1jD<+)#Xjo_LSR!Gur<dhdjRzf}dx={Q>;UcKPQ%v-Upq-=${p8*u@kLaQ=wy3X`l5sjR`_(E_W{_z~ol3s~WGE))a&U=P8%0t>~Tx@TIu!5aLFYf5CLFI$O$!a6JW6cI%JGOlcw=4!|(2TPvfki8|bKj0v@s;q$tO42WKUY0%_98>6-NBday1eY5c#nhH7_9fx*E>z`2Y6|$$089s=h+TTla$v(a^O}JF9p+f}t!ImlLgx6XVn8Gt72wC>qps(I0!6<8%9JD4l&n6^pSyZUsqSBf$slw1BXulD@7V(L1K1FP26Lq`w-WV=Px@$EgSlFP%yDeS~ua`TxmZxJrMa}f!Yw@jKO|j4UIDOcEzhM7@3&#f@ZIMo6=uw@L9$u<lfjYp5m}gQOy{<b)&6V=QaU)ajosAf15{Uzw-V3Igc55-1DlH-nH#+_o|F>}0H*T4)+u4KtuBBJKCXRX#)CEk^k>-#LQWyIpi3*6+tQhDSx~E06SIkkW2^1(^WQxADYO8#%Y#wJ7T&}V|u5qmP+VyQzd?O6J#f-*FY^(<@^MFYV&zy~3nm-+0Tw@#DnA`s;803Zw?`zAscTP&1Aai}E0G3}2h--|gq3XVf({PU!7%L?i6Ny8&Kf|#}ty@3B#Ri;?$5&E%XG!u7>&hEug4dtOe&^}nz^Fu`L>Hm=5TPq{*7u-o3rbwBg1FOS+H#_Znq@)UvoT=Vk#=j>_78bqz0o0sP#XSrYh;XnXhl14<cHPD=_ACE35N|`+ds%+&hA|u0wHwdmZ*kurL2$Gp1j=%->4YnAqB{F^ksN;erwS^ohiVf=*g&ImfNyvTQqn{Maj1L1x8I*<id1tCP^<cP<b2c?C~BKCBKBk&0ESqD}E?wvL38Pla=3++eR3>Gwg9+Yd04Dyl7PoGu0MjA)@JPb%UP(f#i=gYPg$cI#|PG7v?wkWOu*4Yh(E^H+9>rppA0;M3nZO>VVPZSFDON7~|m}T}g8e>8%-@BiPlvpZlC!4zBk)*g5(BhP8J;>hh`5CUyk)tid&84z4l}c^q*~1xBdeo^G6bQeJoeAFE2s@&KOQh4jLr)hLP($(W&Q&k`|<M_A&%7e^-fNY5@L8^AEy`t9=mY1jI>fcRKZTF)uLFTiR1=@oBuNofaH><@+49S-E1F^hKuh#MT^piI<hFi#Tkwb3x$dJ~zbx^eXLiVIUN#!$F?hM}Ue1PxI8F=d#qDU<)hzZ{3i{X354{SY|6^{L!#Fp|KCC$Lx9XQV^Jd$c={&_IDZ&KZ=Euz2_S{uM<gF8DRLq{<##WoJnxEci;l1KqEHj)B-{kbM9Xp|0P6D<f(j_((eZR)%`oI8V;QqP9G3-w|{ByDk!f>52HU%Rb!{g|VU-;WADi=j!6KJ_Jf)gwROA*tup8G)G=w@Diwol=8;!?=fYpeV=L;E?)cZf7=&4xqT}(M6-lq`fqn7Mk@!#odUSeWhS~{Nhas%Ow9mffKCCx)aDTWlS4x%{q}dPVk27ODv6Hy&;^B>u+FgoDDr=BvleC|9F|I33FWC0-p}9<jl)_Ua@DvfhFav^)lu^-BcEM>@>0y+KaDit0leg*@%S47_mg80;oUKQn%^Is&taa{U>UMpE-WCQL?3-rMYOZS<kmHadYtxE2uLiu3e^+QIC4-HL%~)q!PtmuXX3m1(<q%J`k6#YlgPn2@y1mFny<Zq;+Ao1*^z-A51Wdh$?=5T+Yau^8;Fax$=$<|T5bd1n1s#&7%X8G`>pnch%zoBjw%=FLoP+CJsHD9;h1RRpAkS<`U7+$VMOWu83eJGXH!gnOR;i772i{kRKp=AGV0>yE+L`0pc)~N1;xz4Kg{?zT_zGd7hMJ?n}LWGhyfrwp$H%8bp0t6)wZt<(Qoiw5+8^arkdtJV|<^C9dkH+T^bkJ$n#Y%2F>^RIB<})aGN(}sK)F|>O9CdUj{0E*U%*fgrCP<D`7i7aN(wJ4@Hck4d};HA3nt32qIPtv0F|EQt3L8xT*&n<SdZ>0dqDxeA(E!)?=={aBJH#TLGtG0HJ_&m#;^E={b$YMaa)svYJMD-R=juB*+RO`1b%rL!agK#FViJ&VQh=@-WT`?KhuH>M3~s@W~AY!cPmr-4h5&DU6GuBr8U~Ecq%WkA`?%5ig?gA<Y0R60l-ohKxLKS~Y-%FtxI#S~dPWNZ@=8rteCrQ))u8d?fekGN4PbU3O!dE7l+@YafR{3kZEIO#C@K8L_fFK?vf#xTPImV8Mp-sDQK<?KzRlDyz%a8Wt+HZHTKw5}x8k*~T?3_5lA+O&>R#!}$c_53I7L=YNjfVBjoyF|C};6h|Nj6cr6}fgB+mU<it<U1&7E5`|WLyZOY$Q3R1o*dCpTS97W)@%!UYktbJH6B6<FBroG*&Gp$<%A*J2Nq~#Vd0cX?YoGe$U;8&teX&8AFtZgUOCaOQ|8^A`l?86n@Ar=giQB4>JNWAPzXX!#@kKxsK$1o5y0xq-AR0wTH!-`rpm>wE0TUM8{Wqxs=Uh0Oo$a*+-*pbix52eitm@`8w~;Vow!2iNmaE<HsrQ!1ST<>FC>w8gA7dzlZC=2OwDn}bv2~V=I;zvAukrz<h8p;DhJri-_}a%a(o!h1{1t06{La98{NF_7%64;3;+$i^X~7*xwT4t4jv*8MwL86Ab|IVINoWSllBl1|>EDMGsvVTFac7tVM#~TuvdC1rSg9iy6!23mhoQ@fq}+U(h~TBxBh}X`oQYMWsWCvvbRPm;WAZHl-S|r68|k#(jy)TJSX~Tet?Q?4jnZ<nHL>&9H0rl5xf<!Wf~+T{aE^nr<P5{YV&H@=(E)7jb=}<SBUzFbKoH;rcLbH15Pv8EYgt;b!#ab27n&0$2jM4-oAZy|20F5iQ=O)Ov^_STmQn;DN#zQKxCRrul|xGyyDBWXyl8%u&9nNL#M_$>8VO!Z6Gv-GkKvYAJOI6%L2?Zv#}BR+<1qo1h70PbO{s#>7s&=7O*jUHmV~EPhShUrEyxuQ()L$(Fm2P-vy5Q9U%P%$J<Gbr=}=O#&Q};eqYTLtM8%l)p&`@E!lQdhA_OIp-3oJRV~p|?=Ccr`4tFmfDf_3flX>9Kw?CT5OEFYGM+tM`<LGs+Ioo6V0A5)$1vwp(pTx7BN5(S-#|6RI!KIx!Kf2Q8%ypY@r?yKgWlD<)L_ZulyYeuDm;}J;*?Zfsi)td3{U5A?B9jNhhHSdD@nWToO;oYp`hGijSgefA?)le({}EgA*rw-S))`9-{EcHvf4GV|5XVe7Z2DjoVaRl1>`3iPmlg2H8wp_XAee=aHo-CvvwHph-+@!#+5n>xy=Sh~%OLBQF&5{F{6eKswmC7PgKpiX;}}ZUoq+kx&RxxP;v;--lK1q1tEf?tb~D3;uP%s^_5zYEPfS)P<kAouUo&ueVyu?X%2!YPs#8_x-XD`kx!6NI%TrI3qsDRYdOZ+iE)bsgYdUz(a^i3N)#W>!xx?hT-tad6P_4nMs$~zPpu4Y#EKx1GAYq9gQftn}QZFMoox{kmM`>dRhfvI(Q3n{DEmWwYu)u|6a{z_(^G@>kmb?^TL5I{53~Zz?nD6w!M14!47NwX8P0>M3LwwmR58?^1e`V&}WAvcJjPJDN3CCedrT;TM2le&tO=d|}+OfLb4bN;@e1dfuLMDamF`M|f70~zq=vwkRAK(b~1a79uagx`mpplZ0&hF1Nkw&`h?G_1`aO(BOkBoR;9H?I1u5Ug~b9wx$Grmm%W)hD_Rpr%eav%<+pf_+COURPC#@78|Wr!Y4;0M)D?HbaeCu*%Hh<ha3n;feQVs)ps@uP5LL1OqdU9NnA6U5P>>LVI(e4yBG%b3b3j|WZFORKTQg~MwErDbn6>^LzG7U$AZ^6VIZRo=)hQwK-uLn42}21LMzgOP;m06{m@5pA+mRW=9`7XQ5s6CM}@<+)sY=K~c?SRyy9|L>PAu^ELVtb4)nKa;Icm5@v?O5^ZR1e7jTNIMZZ1)|rXxFP0-Ef?QGJ-KVT_~uKY@O;TfiO&<wa71_HMFy7aG0h>0`E}fZ)#65_qc?PbGGI3}J316Sq3%Kx_T{!xpKzK(fZQ$`fH8M<)KEsQp2}YL_m4|%fkT6>i*Yq~z0FbGi6Ltd(B+R=f`PstkO!wZCi`?H-Vvuu@pK)yaDH@6CS3#TAY?_ln*EM|G}UJH9Sl)!bv3_ksR2s^g|WeltHpYsz5tT<0)_XaU%4i=Cg9Vtx<JeoVedAjQm*OP@~k1YU+X!RL-7}6Q@Z3QV}2Ae=zHib;vX?H6*Qm&l`9k^-Tn*KGHbG|W%b62Sy%N&lT_A~A@8zc75pI4@Nrq$();nzU7*ZY)|_a)tga!ftBl((_>|~{;q8kReFUOIzG7LaWHOu)W`1N@@`iZ=vr9e;U4CWDhBW8R27Sa&GBHcMz!!%Q9Yi^z&$2GSo^JP^AYEwV^9Di~$4JN)?^$yqCVg1n>dqjEt1u-9p_#Ogn+74Pi5M{cW1^IB17fvZ_VgxJ<}0#BtNC3^NR^&}shLB6sK(yDP83@sT#m&MTPdp=zEh-s=lqzu)!uxJ#xy_DaYrA{C4l(Np)%#r+<YTLN&N+vs<5L)Tf0mppz7QFWnYk7|Ky<$U6KL>R;y;HvO)*Oh(f>;+$%hn1`;=Z9xNv~Irzn-FUOk5vYqCaX4%gsvkJ*;spNXg-z1>L+!r>Bs9D9F{`jB{Lmp{bPQapdw6TXf%cqOR(9?GTQ`tcwQ2wU==rllFv|W0F4Nsr5Un6HVKMkCSf^Px2863Pt(-qwNCQ5yGy2`06u;V<Cbq#*X|CKMBgUnwo1GgIPb+!7pOVz9lx+?p*f}!@I*;}3oGld?0rV!uO?h6oJl=2e_7IL6TxmdYZjw+?*iADqguI|$PV$9npV<j+HzJeUuX?ZdLXaoig6?A9lOYLThLYswQxyDZHW{=CM0S)3Dt={{RJpK5aegImsS4Wkkrns*3Q{k~>VU`3Ny}_1JuTsv!cZ?;1&fUjDu1j%-ez9?r(tRS8D?|~?V5wg&i@UkqfN>P{*BWrk1J?@wbMYz}7t6}B=5Et8C7@4v3+zhj6D$eQ^O>ROY7FLTdUbq4I!oo-J1dD_x-l_1hwJ_mn!n)q4O6Om{%aD6^?wyN_H}}g1lgGL#mBfQt<|Z_qz#Y&z<&Eo=w~y;fCGvmpK<oY1W>+e3y5y(bCs?*{=6l=|5R_}1IU`tlJ&Jbo~K-@(;rbl@Da3~qmIvPQnY4q{)Q5o3dS(wfVFNL%|RKM*ZyE&S+rL|B@VWncS%z8_bYs7b4auHWR-t;unu=D!p`i3N3SQ#=V9}vN?$`RrRm`*Dh2B?RGuquZV@OjEW@O@Has-*#5_kFv<T{;<Umk1Q|=KEsT<P=2)GpoOl_<&ly%MvIIk$E;%g^&K6Qj5w=wTq>9jmT&p(h~K4;(UBVb%zQxS7AUQCr&!uSd=<HXz2hdisZlrAon!|)<TVulSY3BJS!<^DVM(|8nL=u@N)U?D;uK5c!2*h))No2qxoPB|}D;edc(mLf|~nL~^5S<1KmVTVT>W#__4f^kb@Ei|G+EBiW0MPy0+3=pvruX+*04F_=VP&5f??r3Z{m0OFIys;e>`m!w?q065X`kZ*sULKSC|B2Y;ZsgNc#XC$lw}Gu<n!O%UN~Ch;SuIjN$}gE6c_6^0DHS$F#58xO@(T;s9>Q-gEWSkvX8{H9trfM!?Cf`LovWB-yIgd-O%grRzAG!!T*%z?yJ4alJuXX5{m-!oE3|xJah0wtr!->LmD@rJXTgq^BjT9=FyA^6*v2HAS~Ll8gZ^T#UejFVMB!$Wt|0`Uf;UV$C=h^1Z=q316ti0r*?5!(_pZ<Z=a>SB9VhAYNq>v6WXzD?M9K+X>}h;+qhjv@{|(2a#H7ZMd7z%DLNBa0bjNB|L(Z+I>U>DF5!nq<44Q;iB79yOzvtU@GQr$%-OLwZX5h^(PCj-Om=OR*P4N|vkbkO!#Z-#c0V+&0!y<<=gmY}hN)%v(=&ucf6bhv;`zL6G6*d+kn5i6)Ka;Kf2s-vf0XNHu2s|fcQ%Rym&_qVMzgJgpN)M4oab0QG>TGhsGhsVLB;Lk7E{99ajD*<p&5DUOq3MBsJKC6EhlG;vNa)a(LULxE+dIZOw3OV)@X2RSKT4^0VCRbKp~CA8&8l5$i+vdhx@?C!(YS3w9*S7$H=RTOffkG&(H{GzLwMmpK(7k&#cc<X#=L6)bD4g(h^fQSWTbN%I+1j9KL4#yth!Z9X2mt&{7E=VSe{HUM+`PO;lIEDm_%L=mS<$8UZ{;YkXW#ayXe#++q0+FX_PNwFdNc{#Az?U#&m-GTpEU<3J4|yb}FJyeDQaTJJyB2s%V`@HtgqPZ)1GzNh3L^GV{f~keQVv#`!-}^}wd?SF>mcGt3SP|4#G30i1*S5gI-YsRG>gHypuTp8o%ij6$;SZgj)-#b<ZSsj8Kk*AORW|BjrSm72J6@$`le-pmKu@-uy|NIbf4$o}b)5Lp&-nkXwp%^u=@+R@3zb5tM)6`Q4espnHMI;!X|pG~L^9ZjZBL2x~Uc9$XVrkm3Ef#2p8yTvj1wI}7ip!3TQfFuUn`7+DlGu9?(zbV&WG~H6b`1WFzbCxs#)=qHdoF+V5mXo_ws4fw+Mwi=8I_k+vdc1!A8utLO1*M^w*#wKnsAaHXOaLNWcKkI^KQ_koJ+yVN@jc~59z3=F4|jY{_Xw{Cy*ULIJ`0h`a~{0ixQ75oVF`mMU?Sm6Rkn^0icY`T!ZJWYN8}coVar$>dHh(sayW%WlK)pn>?9g0)ysTvD~W(68Zz!?6<bJ~Bg{H;JxPjQcdNR&gY4<F0H}~)_^2J?w@)HYSR*g9`%`M!xs;cpc#4zi+l^SoI*SR`Ja-q<wpGvxpk??2mg59AX|jfS{m8O7{3vPJsw*_SeE$-7QjPsDkc`-qrfXSizx)vt8G`6^wR_&tg-dBW9Oamy*PM<1ReU7NHuCGj|HB#q6Sd%jdmWD=*{{aZ3P4|yI0md+Uo<31gTfDniZd@Mr&C;?S;<O3XMY(>vjpHXx3=C@BU74o$mk<?9O+mLD{}Z_Wii04$qkOc-L{Lk*$YY&?lJoO&p47EkT$*e233hYMy@)WdH|D=>QAq^R6K{4bn$iOV8j)4cmMY$vynbyL|UBg5RQbiaEYF4Z4NwPnMBlAP#EzeK$+L}yS~Sqt|_lv%M8I_R&s^8jqZ>!G+v+UVmgqT6yC5ZpMAN&fozTR&6HB4$GoJLh10UWoiC*Gnh0BT5ewmK@SSU>9*zk<Q1%TuYYQ7KqLBh$gv#}DUxe%Xuc3XL!eRRgWP0So0<J-ufT<*y_`F=7h5W|C%dmED@+jNmw$BI`GiR9{ithT{eF225PB<(vSmlq*qrWkO6_|Q*LmXBrZje^%qH^e1Z;(067*+|3hH7*bg=V+d7#A=R?`Y^uwDS`)<LSSVrSNJP;_dHu|77dhC&*;+cJ0x!RIThQY?VUu472+TOjH8VTu)wX0tiGGNV;K1vyOX)2OaTj-<=Q#-wwvO=TEU9UW<T^<`p$BJ>dp~Qr_3H4_b-g&-kk5G#$M8HQc@&dJy#?-2v&WSZWVQh6zSXo89AcEEwuRX7kL8kK=L~H0{pH3K#DDxrXp$f;{n(*u1X%t0`!}PQn5N3nhpAV`&Kn0T>s8V+6F3c9}UlH>hq31`gP}Te5w4MLjmTY!4{^CWT<-5LPwSLQ2v_GGe|696bhvA+;`i=EE5CBD4r&>?#tIR(p9kH?p%9s)EGE971-u9&i{d2G=6Qh%CF}3h~+-qkg0%FTUW6k13H<8CYLM+My=%#{lpfoo*J&+W6>C!FFs3azo?^`Z7s6u=^w9Nh;`L*hg|i7L?49CRvRv|43xLJV<NTPw_}GlqPhyVS$1g1X~4&4J?zrx1~D+Pp`)Y-DWx{^_2ECaYENNZgB83#sch%1n9us7f#bi>QIF#sZ@#65bR07-Eh5}v^NLShQun(ui~%gmlM86@!lv#7N^)1M9L#WV1d{KXags#ERjv;ld9-cOGjJU=C#E7kkd<3;n)rBOKAa1j(g=cP6VGu7QBjqwu1k?ys_hMH;wLP(`q<6#GU;ywkgsdp6w8chTsqTB(#+PZ+M}C+kdEj_;{$S_*~#*6NxOsfMTsuO9{8G5Jf)vYN5Kyhz?@g+AgL^kmwv+N7@$^$k}JN)$CG6G)bP$jp*iexP>vn#Q0sVmvQXcUohi1JAc;!bl8$JlB+=tnDtJndpQo{9k`I`$w+X6{yRlb%s43Aq@wTWuA!rPZr~F%=Yu|pAD*GzM6QB!4N7iVjL~8sVB?k^#-#-3bI_uCn*6mj{kCA#mrhfBW;QNON`sYTNiLFoU@N6CK%4=GP~<o!Vd@TyxM>`b7u62@$782pba(gTQH+~&AB+Rc=uw0KwE!WsJ<_3>WRa6#`!Pr;M8jzby01-cf-VA1h0wAe7aP|y2>c<;-<&ha=T6oFz|+7DIBE1*1M6lDX3%*a@qB)gVprH5xmcgu|7BWNsdz~mKIlD||FP|yhvQ**#026L&@#NyY0_%>ZQq!7DNpd%C_k*6q~hA@F#3=>I3fdhy0wtvJynRDURA66F7{fq0A8y+NDS*=60vs5#no0y?NznU-S$$>3Tlod@JY4lluDK<(vA@BV%AV3)-eaY<3J{CRib3!;Zbe(VEeb3DYO<rYQ0fF-SuEs&QCtF3f6Bc?=EG7e_#EG(iPvtEh+f|b#-`1>v=vCy=r1=KLY>es*5_&!1(YTkc+7CtXoJ_g6jB6h2?U^Oh2CfCz`ksG~5Gp6xYKT9+P~@{lci2D?Ivua?848X-)DT+{gWu1J8!u#AU#h<W=hdj;&!Z)Q3|$N9c(oN%rnP70YTnsPm}OCvR<1$}K(nK!k7ta%L`jff_OUKu}mjuArdk-)lp6|I|eNWw}DXq1nS5x?GNUx#F~ZaqY|sIt3%Cl-6fYVh;Lw<hmcPqVWbu;$v$uDMSEs(CI<<*6}C`n1lsOhxrK?@zqXlZ{%%)k)<!3ZU`ZLTxtLyO-SXFGmjt|nooqSj_ooj(=6JV++>iZ;-)E)EQ<1^PFj#}wERLgO?0Lh#RK;({<^ls;4Zhg#C5UEZi-mYxUPHmI*yM#{eVT((u++h1Z_?yA|_P!&tKv-{bVx~B%aXE+~_j!#JHt=hmlgC@xT}Expx$t5fb@hiEGgPaF6W)mXdiH+vbX`;FoOt(*8X%(j7(vAMSi=lP>Pn<?HV(iNtaf1KAGqw3w%4q;+M=K|gH`8qumwS0L$eBP5^LSq0EnSm1A_uBlXkd6p{NN+Do)i~gBl%U(p|NX_PX0f7J=au%S6G36ffmQ*`e|5Pa;)*HKn;)ROTq#|K#k++?kiRMmGX=p9Cb7L6;SQe->eQBK~EMGj83TmhYhmQ!?6M&7@-FnR3<gUgwn{RwZcH<#59_%iv4LPBtW#zwT_<Fo-od3xb2&vOad#Z6?DjJL!LZgDywm+utbP`?J94AAjk-SAuUCRoE0H{Rurk@@_1iM3G&6Bow*E*eXx&9K0^D-v?`YDfAPw^INFVS|v4Dj9`F2DOD0Hpq5IjIj~c34(~!nv7KlI}1LrGt~``-V74hSi;C2+<MhvbwiJR`-~~z3x~(^qQ6KI?a&-tg)eyf}r&bZs1T+tGiR>Scf2~CBLRfok^Ptu<j?4Yq8j}Nd)IXa{5|I^L!EHnJ%AXtz|jYd3Gcr4<UQc?`Jg<W&NRP*9j|&4HBZk157cDh?`6K-H7;)73x4uwsJI-R00tp4Df)eE~tm8V0@=aC+h7yj7RBI?1b_a8<|U4w4L;2hJK}_69qzOwJR1{Svh2)7*!(<U#>ppw3U0ir@@h6^5u~$25*A6u3e^G&~VLGE*=`(mJDh$%ZGG@cW!xom23s%>V*T8TwkPk0bR-sF`;gbmX(T*2VUj_T40!B`Zo?$ZWX0e@@&QFA_r|Ed6cPgsD%S?$8a5B?+^SExN{0}v}08DN8k;3*+oxy(!Jf7R)~xf@2JgQ>`{p1YoG0)CI<@aKqP?FdU`&Zg9;ds<D>g!-tW*X8O71F3*<)1CmaL;Aa`-DKkD(8*6YoXb$7H<a?@YLn_h9x42;G}DnSpP=|r!{V!8P-x}xm05fkEH+YbYkO&tK8cDwer71)A*zVHiLDqT~Uni;(kK-3)UyUNP)_1PVJq)j#86(0&d>{1U=@B6|lMYd$)w19;)a#LpdRL$21{KH=@@My(~FHI30ta5gJbZej}j>NI|7+%8@Q6?yI2N|)EIlfDk`k7!VH@Dhm{%_D9P+)m8;!Rn*<gSJe7cQU|F~xak@T9nJvzz|FW5Ce<wZrb}zK-PsbF_Wtg|p+DEw{nmcdGnB(2_{a)FrG~vNv#>AA;+3sfNOk4S{gEo`XoonoKXuytJdkAdPzt+BQFF5P~INr(Q&ID!^zXz@>W=iwp<hvrs=5GAMM##*{s#C`;E~tC;SdAha)Y;O{Z<(=6#%N1EbA-9Ij0Ms^Wzvor`~4%t&dTqn*?@8F;Yo}9DT;;cR98*_?nY>}rdA8Yy=+ruV|8@2KglH=!4n_g=s;5cP`E!x}hoQJF_>6-=|{TijBiq+##Ap>qF^U@M;W6ar3qtd|B0g9;*xHHxBr;4npZPah~in5vk-jv$N{*I1(k;H2r+ye=z4NDfO$T8KClX%t@a>QxBg+!`Ps*~=@=1zrQ5x1~v2z6Rwv`MC%CF{W1n)(UxMR1LUJRZ1DzVwHp(dtzC7QH}@?$eXTcPCbGu-SfNzS5x|=9MY9JX0VZ2}uL_Ti@>pd<+XDpcz+WlzwZuYx;p6fQ#%fZ>`dKy81n$R?!m!7UaH6^B9@0i)dRGA1;nkbI11CMBJlY0eAQlrjM5+sQ1X_G+z=Z+^LH{V$^$57gFacx{n7{T&)S`hQ7Tv-|(J{owzOBWeT(cMlx)hO;1igQy8S|Hm4Ci5fXc`)ab)0%Gre3NEF>*(VsS@;$fn;R5@0X(Y>H76oR937y<yBia&znC7Zemf36KDz<MGJmKTg@a}$#7;}lPRS&RC=I)$DAdoemlY?#7cre`r5eec=eFA)|42lwwvKv}8ghARTZt5#}<mlAZ!<GyPO8?D-HJb1o5n+N`VlO)@!9_Q)FaKkan7n8X0o7!lXl6I+Wa@=uuNz+rrTi0058?GPm=-0MZB{a1bm6f@0{+sCl^IsdJeUU2PHhGB~wmRgG$n(%}kW%`55sRHnHKHVpm+}J53EJgxMYf|6^&+UqIU-(thb+tjhPA&`$3SZU%s_LCx15rP!Ix{_P4V15+%9ZMh6Ro*W54(QZy%i|Z$PcHvk^~bdl4wWvFEsWDfL5O8ldcb(W25qQzuR1%)##KHu&8ecZ~f$uY_?Tm9#q<kC=~PWTIJvYdlfgar`&{qQK>98sPkUd|2&RV9bj^3KLBC!YV&WSgCM}`$dG|GQPx`92=M}hXPb6)-{Zp(W!cvIEj7K#(_V;y<`%;n=AE0jym-qF(8#H#^J?pzBvjx>;6Jpt1t`TkMlww07YI<PN-mL@3-ExzgRcPD>fyNST~OVvgLrsYAU7PzR4@&Vn24}_qV^eI0Uj}p|BB7ku$)Gz}6S~1l)DQEw`0?U*$@vhVdyPKX_z=Q&X6O597p+gE_}vybpp=3}baBfOI6hTYk`l7JxCXq>>B5h2ihw-dQ}q{44}I2*oc%@JeXa1}qm@i%=vHbzdT5nrbFp0aMxaJKpz4oAvrSdFzeU0o^-iY>c1o`KX1)Be?AD?wyg|k~ZaVkkG(0@G|fa^a9)h?E=)KE!`N+7?uh}@uHjp9?Ti4`?*h^xE70rvjkmh&;#TE0yR6B`&}k5WRP;RaZXX~aU17YW!P(($HhbEK%E1ZWxtjd;129<0FQVluF$-w20Xr$r?kg8P2GU``q}y7<y;OoRYCj!10*m-z~L%ip@6$Y;`WW+I2FoebEPS&I<Jf>cO!w`P%6wm4)SJyDjs++Xb3f~bx~k*Qz#82we%*~wkxgGwzQZQ_qvHOGGt_QQ-7g08K|aQ{pr5KRZJC3_qI#vTLDLNN2`L-SLY1aRwu2*u_YMOIw?|B&8vFS!bl|z%zDol->9DJO7c5wTq|QKS5qu)(fm^5j0;C}X-&-<22YZRxDiKTE@p!h?cC>G%*EU=yo}PO&Z@jgMZ=e)5>c%44Rsrh>sNz0jY964*i3+N?!eb42DwDR1UNlJS_6Loz%(I3gP#DygOh;Q`)E!i=ptT?1iprZb_h-a3mWbO4<w)%PY*HS|6@LfDKK?ZH99bs)p0aevp8+qP%@tpuZer5jI}Tr>T(@K6gn6RSEG^eScuZ`9m2rP4h(Z!YteMsQRoT$aS#a(;wTi&m6@A)&?w|JVy|?(l?@Fhq+3m^YDol$2wIvLNoV*`#t2SS8SyiXMO)AvOv*1E?Zr7?qhcD_F=EWAyfuJ8;>oL@q*ePQ*;~n39FDZIIX_tEqdZ+yY3lIYQOD`{`0M2DD=8~{6*EPeR4zz2#+1Ia20eF8&MTpF>s_H#FKSWsVe5uE<H7=}(H&n+Cf)^gzOpJAm5d9jG`E&SK$0QorW&yKd)MS+HodDdO7HAzY19qsJ0WopcOVd;L<AWWzxjLt`s1Qo!=tWY-*eJ`yI1<KN=YBD$aFhA;s1G)O3pr}kza|fHS>q#Q^@4l8ynLC3mc$j&pM=hJv;Y3GAfJA^VfPdb*;5W(pk&s@Gm-6HH@UwfPq2JB=K|l(f<u*LetF6X$SM`3afr_Kbe{MRfT>OT;WIe7mu8CPBBwm=x2GgY1W6bzPqK~V^x>I^t<7wn+~~3E8R^Kw@)lh(lmWO(&bL~fk8_ok}6;N4_9Bcdy=7hx0R&rxz!4isFWmQ5<YI1F~iSvs|N$=PTZv1Cz3nGci^t;nOv-QKRrlUGJs%u(({R%(4v`mbqMg$`_WWP3xip1QgNj>=j1A+2+^as$<xsH`rbPM%0w`5P@{2Rk%43&HWRoAmIjyyiR4N!)Qo_}SMgwy@jntLNfrnZG8rZh5s_w1#_d>4%#6Q!c<Izt4BW!Br7Md?ausf8m&c{SZLmHR$({7aWl@?{Dt@bD&@%W>UA*iUOcmk~MFxxuilS^ncLZ&eZ@!-o(g<O#n+*LAK5OBGQ%ZN2#GmhLjL)U?C?l}K7wf}E-r0za_C?hA{$z!3e@bMHM9H)BXN<BwJLA{--p(qCkPi~6kQfoAgVfQ72>fShjF4Jiv=Vm+uk=Ogvk)4ooKL^H`68fvD6Iq%nUwz9I-k$yq?AM=oYK~xZvRCdWX6a(pF_z*wDZkJ-)DSM){p=EA0AR|L?k{5<jMG!etj#E5Hi9-S0|kA55D)@OX(^kG9fkcB+||Z`Sej3Z3L|pB40`=eZHF!kox|)7ynUc=ZwgQh_w)R`eb|$kQ!0n+gRnt2>6^wC~J%^_6Tx8H9C9{(h%q(4;_&ZQr&&20RwT62w&hLphwfCn4fyhr*|OJ&5lfWOBo5vG`*?sw1KO9bb8FZZsu}?^+~Vxvu!bMj3ZrZ`m1=oo}3;n3d?`$V2h5fUbY<~mVdc@Et5@!=|w%OP=>=gcW}#akBmD(bQ8@FQKYMoxo~hRM3`&&uFJfwb}ue%V#=n94#TRdoGMHj=`mX$M{@?P3D9*9B9ORW>~t!|@Arx(75>T}@69hxShR|Zcfx`vn@I2I_%0>`qh5@xP6ZSo1qFp$Hb%@J-RJX3<BYH}^)fJNU;`M~z=QyfOM<wmDSBdwH4;1$NV*-H6F^Z9OiZK+idqnn#FPadz-(o>Ozs9x%V?+SCl#{|lZxtEZpDpJO)(rz*md|&nBZJ<xEm(CrpPp>t^fqOB_uo)5vC;}X@8PiPate?ZdH=pWUY@z<D<FK<R_Ch;qJ%{Mg6{Q`Zji*hcXJ~Rw{7A^0wGaKAwpFumy&ZhI=)cc6mpO-<STXasOlO!u{>`f(7>GuYR;T)9`$oHA0_|%4vU2*eX5ajE_cswn!>HzIu5UMh%OD#=SU+mMFk=De5^8dVq!M4TP$bSYV;jI22l;38(oh9QiG*{9bVsyc$fCYQcmj9lz+%vGn&!obb*68Krm2SfTTK>Q1jMwo9xWFBPmhhvj(pY)>qS<>C08!~{5F(P%Up4F+RT(P$#|mTvLhTX=kz4gpv%WOV-2&41KK{BUYmK#v;m=8N?$AxnfXQkw1t3|D2{0t*c*TuRi00#R;S-Cf7ljq(3Zf6=io*o0tUV9*AgtnOuA&>3$I_u&_min#F`%;7OTK&k}7)<XCBxDn@a7Fh64{V+rR`Fm*ohw$_HOqB?SVRbif73#|Uzvr0ytL~>ek72aRI)|}wBk4TdzAz*RFGlQ#nXam&&N*0ZzI$nL@kY<9YNvBJZ;m2TUnh;fnqPFdu(od9Q!zhhEWK4!b5+bsu5PY6OsYDJmqx3&G11g`{HmH)p?8rnhFKW9cN!h9MVZ7^^=-Pf?=(~xCV*-&Nj3)MPsg)efhvdL#+Nm(8ExIZlc$_*a;Pk}@lyuEWI)y;$<>?=+w;~KtB)2hGi+~G8PlV2Y&<hE9?Tnz*=4L2x|okf0*IyNX3zzfZl~gTDV69-ELt7vw_&;)F8>C`mPn&<4kRcPE;2w|WPqR`58V5^oS#7@b?(!-TljZ(8$?i`nY>xK1MIPYllKzL5Rhjfi%GzLJrY#U^JR?CCG%aFtmFL0wLpfcpu*kgR{?W`*5p#kZ%Fm}D6DnP7a=T+5&E%8D$m%4;hYc|fe%i&VVW39#v+7(59>#XVt*U_Dm1Uqe8QU5>FCu9+x5<T_+>M)zoJ;ao1a5oTUzsXr(qvkKAVtHRGJngPxerJ-G+7SLa2E{j@Ck)4->U3;%TEN=$EJtjunh^{x=Mt>sc+OCrKJjPc$0Mt6-UqW)b0J!PPw~SW97n1&QgJf0{osQU-$|A)|BY44j0dkGiTg4aH3x48}6`bIXgKe~+hAbvhG=9dnk3b(2Nvy#QlDqV9DSeL3rHVCW<qDx-Tjvo*(pM5i~KyBSduI6zYtAV5<EFhGO@K-_+SP!~dhx)fTX!?~9^Jiv)`E@$LEU($;7u<cswtQD>mj&k~Z?UV#s>z&>{IU%~~g@^!&baV|4i0xfID%6TpVS9`;^!K;=0&qNQZW#Xb`$CKrJ3ms$l;g|THY$ZpkibGNX?;@y*BB*y+QXIgq@b7>56u{0rD-6Ywf`<o9>H3xi-~=sebaZ)G$JCyC4aem;&Yc`2}5fP3~T)rhK7clIMs2QxyLykYDOWVXc#D3)UlZv^VShA4Fwb%9V-f(P4f_KP*5mD7MzJF6cqi@!LfNfHnPT|<HpKcbbw+2959rQdbCq~SZ^-6eb^|d7oWpv6LqF1K^;(Mw)*d>>9uCh{nhE>02J`1PwSe)^f(XK>d`^#*a6F~#Kj(ydqTS^kgN3TWqFtVTX&d`(4#M2I>RE-g6LeTDpG~9(|0tAeQ%}q^mshe!3Q6n`SWtr&{$4JK<2cP*bxv2_ev5vi8-)aD2_6M(0tKcB{e~d!C*f8q80J%=al}_7{AJw?k~E?v8(+l-EEZ=N+{`!5JFk$%Z}77SFSqCL9yCG-DAIFmu8)3qE;H0h4?$RY@r$oRj&Qfp>+xYuVSo}IJ&6;03b-SPyier6G_D3XfP5<<2cX6Jt7dLj`xeVR}=faM$PEn8cL2>`nVpRP*@-Q9_Pj+TZ~s5kD!AcCbybESf+3T*0ZTTABqb+VTqz13bs}S^`5^-=XVoIO?{XY$_8(+FXk^O?I%aXQ#l(op~sOs<-3&yRx|im0V{)8X`f>r*u6H)tT`P4uGL#~Qu+nQC3=pV*brl!jI&}htiqV_v>typmEA#(dzg~rvYU2$tt1SPD_}cS_!*vbOyNeaw1gi{`lBy{mFV$QtYtizMpAwxsm-^6=-eV-mxSdi-}xmz2SIDPFTE@P4WiXKhzm`IYL`?45wTCzVL7vr_r|yLqxde9My+o%bQac;X|q#DC=5e(9~l`3Y^cL*0J-2=0qi&2-p99I=Hk)yiTr7C6;cEHgM*)#^C0Akc@$Bm3$vJi_E>rv!U^^(#p+~1)Do-6jT@X0mO2u@a|%c$5Oh<&e{e~Q(20Ct0aD)mE`HfK%7G5E!Csr3ZJYobB#;Lrct`nJE1YqW9SFyq#yaM9fqZFPjoEJ+1#7?5pNOBa4E`+gs=j9C0Gx*UT)kT+wLaZ7+Vout5Dk`bJOJsAg@c(L?Buf$w?g|Y<~R387IaX`P~6_qKe#jnIKxNh;@oImb#qjXaRqq>F8l;Mf^65_aOoqxaVo{ootpLewDCIneQ|G;!jv2x3%|{2f?Fd1c`PLFp<4JmA_FytL<AR5?h-E3a9=7?nd5;%N~?4Qhx^qh12X7j1!XhsJmQe9_UA_Z0zlcvgw*MSI`y9xq^^_+sq4`|CL~vrO-PQ&O-L@%|6_Y4ZwKku%=}Ax6MU8^$AJ10nHY&;Nf{E=D&P7@MtOOI_;SQ&J`BOk3ac@9J{Lc+3nO%WKyRlM(z)TXE5Wb%A#F|s3L_=!2q`#mebkb+Sj;>~Q>{zf8a;Q;5RhCxx<&r1YNNV_+wYePmzr)bW!I9odD^F+G3M)D)3HehQDa?!A{Jg=Of?ngTZ8p=6<+Y*997)<D6d0i;cp%z#WKt+IL%xr!xx%Ybz~m?#!IzYNl*pUNxD<zCb%y~zfP9OdyEsV82Gdo)m=ohUWdP4!|p$MIEaq}zF%X)A0fRgh}!L^j`k2z3JjUAl6JGb!crRUbdrb_#zI1}<;ak?iV9ekfTsE`I2c~({6>u)U1-2N-w&8{&?g{5fuxCFkZ(s=>dB;tSoKIk(iRc+zMVn6ag{_-o(D>YsmEw%o1Eo*Qnm1?P&zI8@5FGIyq5G4K9pjgi8S0q^^aAZRdB@rqp#ZEa)$Iqx75IggYQvmjv5^0^?YQ}pYSg<(&7b35Dr78+PmTWQM9NVZXVASpt;Z%`KzcaGG$l0Y}B(2Z9pf7+Oz*rXXuay;zbgX<OK^LD9D5d2lYva;Am+O-)jh6C2oX!TO<yxJc^5;dpd@*3_P&a0fr**GXSz6Q>!%URz5JlFQ+8xkzka}Laqq4iyd@ly*EOosT<&q>Iy|&pfguP5^?gS3Lu!^bP84Owj~5c?lOu*bj<6Eha`?SV0qTzLaHEBaBWAUO=1bKZ&o+g1~1Z+RE-6FPvXj!s}1r(k&F6ZJIlpLnM0z0>L3tPg%Fne1oX-{6R*24$Goy4wRK}(!v@x$bQD-G(ANdYd{tCR&X`sHkIqnxS`HHH1N3*Tn$!$Xr8!VwBWVp+q5Q>g0%0qOz0m+~S<8+vV+%sIxOfL?xPU}{Ol;l>WX47Pg2Y$IOn;(<hAlrc^h<Yil9Oe?(yck{MPW%}9eaV}L{ctc6lC})wgdXrp;hpgK<aZpW(c?@RC>^wO6i+Tr+bNHa6K3GHu5d^0zk2R5xr4omt!_J`J#g!IaNKE0<6(Gxwv{3p>AoXch>clT@Ax`AN|n9krTgcwfO5wHq4D~6;KBf3qN~+-VWhTgpj}jEzrHPZisB#AVrD}%M6CCHA;i*gVQE?-<xA)M^%El4^Sz!@aw1NH|~r*-`x%EW;*@z=5=!JofI+^VY9!>=7t!wV{fdyt~q;VnKBCjSYJ{j6LcpHcFO4*W4{H;7EvA&6^+qRez4*NhCx7=hE{lK6`VCpt6hP56}BrDl_(#VmY@q7h>zHMb#Dpz+dAF}T0=CJk4&5pwpl^#oQq@AyU{?qAqY`Qx0yUP1?hp4DgHCVhb;Jp4ZS#rtMVU=z0TSt^H6R7!8r|lhI!G*Wl@K~w+=7tN^|zeH|vEpSjwU`89H?LWh$e%8t;-bnOL3QDx6%2?sR%(sx%AMV~AgwHFU-3P%!L+S#aUka;_n9!U?5g;&lVg=6|#xnuDTBsJVeQs1QSG2@v;kf}p~p+J)*!x88KEl>XonPU>Nu*9gYosy=A?)V~4RhNEMG=^#6(rJ;N^x*-7ufk{B*W*<?$LPfPUY;mW;c(K39TvZ0cGdK;dS3cQ;a!0(t*~tiQ2Rp%8r5QKd;2d|P@M{5fPYr;F-xW?QYDm5lGl2;S@~1wyv~(lkB3CawcPQbm7Z|d-01Ixe#Riskn_3vS!a_&m3bj#S*as~S9zZ{Jy=U2XOyK22V)8(sT({v_iqr+=$HeUWK_<*EY#aGV@P}Ez__t)J4BB$BvlPo*^lD{pMBV~uT=Wf*Q9{Yc8?#ftbp#bK8Z|C7jAe}ng7XlY%laJz<_1o@fVj~@dtQdq;adaw(_=_v^9|;yuZM;Mw26LoMUKDdzma#MK7sHsezGN5gZkHaXut`=4_jakA>=QhJ0nXqZl)JKsngAog38<Axd9z*2jK*9=~*X@;|_^+I3s{9@wep&!|2v$PK|)}SFBOZ8pAf1SU=(cKN=!SKJ1C-=)*(t`Ak#P<QY_XYa(G<{GJRROYXZli+(daO-z_j!B`5T#N5X;#%J7a<(1jVh%yxO<}6C!Vs2GV+V{=v0XcuIC>TR8YR`&u6xc6^L#wm-dbVPLu9a>}T7~_@nkLsjorQehBp6Cx$uU-i_nGJL-EHa`1#_$E$087LUlzRfX7M!$vb)T;)Bs07u#ebk^?9J$>9X_&<J*}g8y^ZIS&*`bI?5!Pqgm<kvVTWrVLiZ0&(m^&^F&Y}>C8TO)vYVKz%9k-m777j^#SHe$VXo|1Ny8Dr!agYNxX)Zw?>8FJbi*?h8>A3rpRC_UPF910YJ5oCqyAC%mak2|8x`A0_0_8P_@yJ@|R`~saV97+xj<Jf{e9g=~^=2cxL<(Rl2j-9UVvS1dSj2NPqfpKqRdHOwZ#)sr-O92+?gH?OJ3mIC>hU({2{`m;#4e329a)#gHv2^Gdj>rrH0JfG3=5I6DbdV|}xW9(eZhP_x8c>h+XGIB1N0h1^q@K?Z>VIkv;EW}JA(=&t4HKfDCIHqjF4yoI=JLNdh~55s7~ME0z^(;qm^?gWcW>1-@wXGcX-ic#uhc9m^sYY6mFOq7y=t_O)(ZWD}q+wvRh!EKO6l3s&k7GdYLEU`|Nn3JqY2a922LAD_0?=Fhufx|7oZT>XO;6;&6PfR(jeoe`6fwbkMZ(NZ`MOm0;<khQqAyS*70g91_K^Kp{AvIBCXVQGqU||wZ(yoQj7a&E|ax*x+5%ib_+zKOoj2bA;nTpl$(&~j?=K!dmP6}Z0RD%}b>hd1Y%b%A;|HqS6Z5LH$-7$F=si`zh0`53=w0#>u-O)fuP5itdHyET%xnra2rvS(8E=Fz%`emcBhV+~F2AfRVEL&fNG!!-g)C_Z4dZdztGzR&YhmP~Pk+?u`u1EtZdYr^lq1ZfPtIwIg$eU%I5k5KzG(gg%N0p4~3%+nxLf=r-NB*PA;wnn1m2zRspQx}Q`a;~W0J}22M|6}|F*I090-v<^2)SzdX4w56ft4d<>T%%=*b9eWalY9gvgMY4ye*vi9Pel^8o8KXX!bJBt&63grv71J*>}|kig)JzMQej-y|!}Q6sa&KJsiD|<0CK*kc&Qp&0?ChGr?7AV`tZ^bc8Jv0#`fP0xr9=Q3bLm#j2<~kX29_QXe7bTu%6@hceT+E~*>G5uKS!R8;GbyIby;{Tk^X-Seacl;{o^94bke+M1v8f`ht%u~1F8ay9BxNfURDk*Yux-0qI<I9wKxBjD3vJJ!FGKh6}eK@ja<Ma4_C`@D~FW|1?DclOO-r(1xIn~&izHE)5h<>jJ0)x+2A*MupdRG39qpxUYhU;mr{57lX6l>~t>=Z<tor>^B|E_i30q99%b#@f{f88^iIY^@*F9<^W1XQ%<3ill7Izt;DrtAe`3P|~zD!y}NLXbttTHKM44hRB5A?Y$lcocT@r5kKta8Y`GEjJnwRQe5RRkgz?j=Ak^OleO8=BAh*Vp9K2!P=`fao)4Gh_Kyhr@hr@TI<?zA9Sn}Pxy&F1CKV&oQ$}_Q8~b6EgJhdET@J1e1PP}osI<k(8@<A9_~R0P*Z9&(O<<IR=B+cYqKV~)zvJvkovsZ->7CXxN6~V2D>81u!gY%u0S}p)-f8pHRu!aVgFMH<#hr{w6#aV}(IJH|1xOnqHucY}*w}+^=Qs66SGCoD7k<T?s8>@jVm*pk(8JfkJ+rhom>N|lppHV~6A@rd2r8ADDDmY>wO%-EB~ceF;CPnfIt#pM;YgA5YR58m1}RizBe!_ys;NdUBc|o*Z=iE>AnCIk=f;{-*|d&TRC>qMJzCfbVWB4tDvc;<qAaj`q!YhWL4X>zN&~fLjP>bDV&Tt=Vc8Y_51xvjINQZx;G8)v><z=Ick(BOgAXG4wkWIKtZE!PcjBXTu0KtBX?5aMWe!ZW(+tzz7#vM#m<f{BPf%9%t=^l4X`~NZP-JEDHo&nDVnp|OrKHu`Vi%M}S|s8!Dc~@g1}C#Nl%EpI@sh@>VQr`}1C2Q0_y7JQFqSxpn>VHX0G{>x!UwAM*a&K&hNoE_hYR#qUPoRe;Mq91eiOZGTsU_&;b%Wj+ad+no-7?zNRuyiThdy(l|5xaDrV(J9K-1Ft0J+-yL-)@g`i|ecV|}l47AB=Fa<kB$x1Z>uBvj@lD!TWTm%E7%~~TtcO>U*yNFYZ9?4<|O$z?b3ZEC9%lj<RJ1<=+cA6qNd-tbfOF8T4DA%TA5XZr<>F{nhj1|rh`(wVlzkpTg0ROqy-0xSfO<iS7J%l*aF*(d9&nT7G7v%v!AA1@1T*j=AcCZL9<z#IFr%VW)k5XbSM^?fMo$|{)lqmh-LIdhkU!(Cj;Wm31x9K?!`Dm-)!p{|4)Pw(xSPhS-Q)2iV8Xkc59#(3I4K*3(u?k^qX)z232b^%r-I(ItExm9}Ml-)|u~GA^msyvML9%*}(7{pVw*q`Lf7(F~?l%_u2Wwm^L<!QmT0o6@H;1!40+N^p2e)qnrOG|X&6de+t-r5%p>#hQfY9pl0g@`n?N3Z>{fWs6hV#aWrokVZ5I|eXD}9HwWt$+J{R1L62{JC#DQDEIw_fH*2eS@S;uiGL@YeC_(T_CXI};UxK{4RJpwySs0H$%;Y1e{KVOsLav2_sZ9xeJt>?8f7-dN<y)2hg71aW>jx4eL5#dw>!Rj!(HmB}6-1a+#TlOl=m94Ubm9_V%%KdIXqyI4BqyE`x}VL3}{{7&^_#;=bn*YUFk3*3*HJvBD*aXN|tX6Wg-dOE-M^~&1mSiqY;Mn#w~X%y*FjUQN;5N4eB0MZoV_Qi+qqZl&yfNIRX8RcWpwrH5&hLCv8vaKx{N}|`HaNr#gusfyH)letJ@ug7*Nu#`NIA(I-vag9k8`K(bMXy^OLa7Gn*TLP^5532f#nz%^6ep7OY0Q`|!7(<gHu&*#%RHlYwA_j(<p9zSi(h3YvEV!MtZ2dNs<>~8*VF$d4eO;g5_r%Mn1%&I+2fXOtZ5<Mp`kR|9uk9Kn<_mx-P~1P8Ac!lLl!w7<i3(2A{;!8DvIl?3|$tCaO4soAJ4~%^PYU3lv=L$%%(&KQHP8--Wn$5jRc?1+vx8WVuy*HwMdp){Z$mC^sRV6&;QxuTtyfM^4`=~%T=#YiOBRm3zo(u#;a&wCHqN@qZSQsAb0}*UL23`)-I+QZmM@}e%hb#-Jf4QjUy4^xEdQjrCF#{Kp_3Qk_)PXfe*HVE~|}756R$y%{lrgZzWO0_rpuJ=+Y2z>?e<ZD|$X+0R&KJty$tB9QN<|;m9nJkv&$^R8QQ94#{WkJxh3dliC&*H>G@4BM_x3L5V$s+0_4R;S#HvG;Pmjuf!pBn|FMLUk&bi)H}qhcpMeO$q&A;DtR751m(3PkwI}?t!Ah9R$lEF(_<?Qv|9>)bc7i|IU(*dmuN_^2?<Mas16R0eMP(UN0@CLrjrOVyko19MmJ6S3G^XxP6@mZ7e-stj1qUFxwQVAea2y4qy!r30hcdxLk6YkpM*#{;LNf!%b+&-yUMbU^tq>oCQMNc&@LkLm?B15d4=OvO(6(FP&l?)OymP?$eYP0DBcHeQ6@O}abF?X5V}XjhaQX6neome%e{pQ(=NSkzqHhGX4M|Qg1ww&GAE|P>t3rV5<4POpPISIwuMaES5`}!UX>133Q6+>MCJ%b!OjuQ?1Vtbc93rjH3y8#F%3vcG3cs++Zd06_i0Bo*Jh?#j{GANB02pqe;0@yq=yc$1nt?wTa2xRy10O$R!Zw!fz3Vc)b!rPK_V!{DMpF4FD6n7f&h<%QfapJrfSGACT+-+TtS<X6~b+b-thBEM5F^Q!4-M*&??2{i)lK@dm@FrxS+{TdUuHy4&X&3#iq=k-n~<d6(*%@rR`l1VfpYyBAs4n8V*K=+Mr3>MNs0ujH}#i{2d3MB&+f#KSICInw$Wtv9z2ftO|Pu5&Ut79xr8;JA2bXfhAV8Ygmq6VkRH6zoS!=lv=eQOOS*KfubJIl8eaiH|o`NBS+4yFa^NKf_RefV(k;C;vqnhR^k*pvKhP_em$!Y;o279+9aRLF(4gf5)Sx=7fpSJ(5q<#4z;<&V)hgCsknue-jMAwg-Jk8*iaF2J+ie{m9KX47m-JrP-_H*((iTx2d<JZDvg3jh8`^kum_tL2gn4yWYTPgSFhwYK|D&$PD%y;x1}Li1d_u0q{NFgo<n@QA73f@EgS1kK`l##CZJOaxKZ;=#VW{mql4H6ulp3o+lX_Gix9>H8N0#EWuw-tt=ldNXU1ojM2o=EVj_im$~1X+O!Vq1(<8a>3Ku@iUcDNW5Nc#E^%gTRz3!vf3b%wu@6fIc+wlS*3<|@sBhop+_e{BD4X+UMzzpFLS1F_*#yd3R^jb3?t!@A6ppIVy0Mif-_DTJ4)Z$x+gkdA$dlEu&aqDkyzQ&3aUJsX8O#2j0tcn04MMs|sO)IijA>MQ&m^d|iDM}&>Dj9DRpLhKtzl$<|kiF`wAum>Eae_YV3HNg(#P_B3$J3`Gv0J<Y#Di;e@Shs)odSUouT+X93)JUUWVkaj!8-Z%KUUe=u@U&7t2hCC{Ltq_%K>GfXC+V6uM*Y5QvpJ)Ii3rfI8^?<=9pzdyrbNe<E>EL0S65_lQ~@SXxBk64OBnFFfTlY;4j07A~^3cH|P;`QdXGIaGsT_ROp^<f-*JxG&+2I=z3spHYnKDIKE&kHxR}u%$Rx4@NJfy3d*@>{Lw{gl%w-r?$mTGw5D}DD>1g&%^4B>Zak@0#w`G`Lu-5&n6%LrNNXgw7d;YVC&{AdOlQ#irZebzs6u=?Yow#hW2Bn2s)p{5WJvqwpD=B-5RMovf@~|OC42<|XVrPyC@INXqRV@kRfVJan?mO4ahrNSnd0gI<}E$gR3_Y+4gOh?;rTC;cbyzk@q-%N1`I+?RrxAUwQ++GZnQHHh%-=#xML4%Q&+(;w<*f)a(Cz9kEUA=lU|H89mz_Bb~FE&z8?WxP%N!ne;i0dUbaeT+z3(4F4?4KjJ@%K%|sLVj@#duin0OWtke(QIWcAMN<~A>MH6OVG#4K=@~%viH%b3OZ>-%vu?_#ck)uC=uSPr6OgjQyi8b{tMSTpG(kUkSL4K{;y`|4JEfUuh{?FhgN#U#5x$0im*89Ul?aN?`D<<%m=|U}^;l&3ZEf+j6y(3uY?`RfVYqEQv4ub&SVH9$jDcCXJb(5)21@M1o<CvP~exv-Ln0IIh&VhU=rpPILDkjw{m00xKDeJ)2Wa*G_;PT*Ic%s714v&DzXB`Od1&?H!I>2aD#d76iRPQ81q>IgxUCS>a*k&&f_ze{%{7N}d7_RV~eBX*i&H^FH{KF!~?+>-qJh;sdT#;wqdq2(q@6LpE5R+hwQ426Z4L`Yge@ewkvRl^XYe?*L!Q<Mbw{vY_)#TdbXkx<T$`@Wk@@j89qlP-e-C?9n?spS5Q0{xt2_7HhY?Hm0oB%{pzEGC`ifIiWG|h)}!USe&cCfCjfcd6AyW~Gw=VPexwyQkQvu5F_&C=7eO#^S@Y-(E&9K^Sr$4xiJPEr;k99VyqW12xkP}IB~3f4}@*LLr~CMc5KEg;`_@dyr%AfSeIP*tS1D0mI(O9n?*yb{QVXWk;Cbwz5dl+&m8hMC8pfWCB*Rey@~2&6OvyW|uiVhnDnh;;N;u`GRcgcvyT(HxCPbOWChaL6*D(AeHzE*F|upzK~Vnj6SB<Z8^m%@jW$9TG)JX5++qun&xRMMnvM?+D*-FAZuau1cJ=j|~65YpDY*z5q>zxcN?=^RZp7Zlap6J&~K>a%54Kp{#s}oq$%grcAKar?WeEaA9+j)QKuNHEg9T#b^kW=sv{kY<7c{0t<n=Cj>&PqIoeCP$lgX+sY*tFKv;783XEpmMmy#!43RTvBgG&!^8vhCr+aHrU?<ufte@NS@L+Hu=M=`Cm}?A#VsSf?5);&Az2?$;GX#2_$5Z3N^<rLV)8R0WkO=mMO0Yk-+cWErEcMuV<3_*wEpzC^~fieLH$FD=m($)n@J}Ty{1kG(V<45{lYPXU$05g1=Nk~Ve#d#xZ&{hLA5eXn6@<}n^k2k`8egfvFk~#8h-Wc>NvSnbWt}1^oNNY^gt>!uht<TawJa~e-#$<>S}52@zF3?YrqinKfPx5;C$h!jY=p4<>3=7#sP*}A$VH4LwDq#HH1_`rB_qxHd9!*2~fMji`9)HJiO}~&&G@Z-i?7OAhwIKx@?_0>mf_4(_~ux49^5wg_r*+IKyP{-HsO=Ab4IlUzgE`Lw-it<-0bZI7*@%E<K95m^(FwiNDYL@&3q`hW`dh0u7QfJ%`b-zu9A2@4sxFyaK2Zl||^qO}|N0?BJ_(jR;T53qIiGQwKMknQ;JE4U!86s#%MWoATlpzYcF2b#9{YMT5Xe3`@A{4P9P#RI=7<bo`BQN&g{jTGLK+5wjj+NqWRK(}+>_mgG_<dUsd_oHX5v%%XiHYbLjh??)HfE?7wjZI|ISE=ixmJ!C5V@cV2sWz{I`?u<_XZbFm_t__Oe5OP_<6e0$ag7qv(Dxkwb%k!2~v>|z&bZa_b3g*(94;R^1**XaUja=w$z*Q^hS?Q51`Beaio|$LO2jgI(IN>cF&Sp|r(Cx!4Wx73$)aFU=1)iMo*jhLJ(PtO?->sksZ-ZhC9@7*9kK}M(o5i<a&Yo`%G(|@N`0yjwjUo?-<_RP3ls*I4h!Sspyc#T|44lp&fXR0bttD#_YEoay`R-O0Iu-{Unv%$>5(P9Z{7#81$dddF<5B0X97iq>u8r;k6Rbzq(agm82Ff%CX)(F?!!|MWP?=FZ1z1#p<_Cndj;TcaE87*p>1@~vD&`Lfvt-wNWnGgT^l+a=R)p3KpsdjD2AAcw1P9b~YQTQ}7@UO9g%o6`BDxsQ=2`->Q&^MqZ+FbVKJyctg_7MnNqe(cHy&q`M7}S19CBSI!hMv9aHB#4)>j1)O6+1MKTf8eM0;KDAY4|A?6{gALtYS0BIhW2z-p%+-;yn4AA#xiDCjeh4L=xN^YYE~`ofXm)}G}`hb<QjDsG6Py9Nc=9o<ZtBlT+_Y?zk@Ds%C&WMN+HBBmFjiIse`B6yN^sOQ#Q`N9X7fz-iwYiV3{B9WMxK#uoLAo>QiC9x)`b8Pmh^@W~KcwE;4$0?#z=9%|g1dzepDXs#D?Nz0YrqlKJ1h_$qxRhqlI?(Cp#{4mD83+59sbwTNF(xt@sw0DU!_{USbCz1$TZ63$QzeNKS6m*6O=g-b8o>OA53*u)m-2lyC1*Pvy7R-Vx@Us(!_fa|Orl3?qW%OiL5=RLz#+R0WHE@?*p4j@t^q8RVM<62#62otYfh%WfCU)Y{9;&(IRh*x8-2!Izj|k>9K*GXAX~u#_N@Ty5l_>xQW4*HLr2^Vejv@dSoUdEs!QDrRV{5np(#7FBUTf4#XOfRIPqLi9LNqo4<gUd;-9s|0&jDX!J6U_ZT>kX=PM`?(5x3r5*TlUmk8o2M>z@U4I_kUW{(d5f}aLd`xz<IfLkzqIKy}!8-{*skIqgDQe%dl;EaHO|0f$F#ji1ii%pw!%#C;YO~!Iqk6%_dls)nNbWH?+$;$dxm_k6P`=T_KLq?o5jf#+Ko398gW{BjSV_bL!-vs<4(mt0pWM(y@IQ{s|YUAZQ0`DaH(<p;CFPZ&7i*j}LkopX{%MEXcI<5B_@zS0PMz4t+s9w{CNiwYlTq(9<vpnIviW*GjT1zyY3IE%Y*@swRnMJR7;#Wc*E^p2_9E>qvk7|&0G-D0$&bVN$Noztwi*{F}1~!Q*!sv>Y5<{kf)pdl*6iCIJM<F^My-%V>Fx4oS*Us@_87Cb>PNPFwC71NO0Cf9rfpk*oz|Jt5oz12v-y(Ew_1-N6#V<R5rBwSHf%I9=q}l@8M8Q#@!j!XEv?7s&PHsl_#=h-9EHg_4Iw3e5Rq}+d79qMLNeTv^g6qWb4%CloZ*`2$@T63rIxuTk1lySoiQsBQfY1e#?Eq-cH*{bEvRULF;TN_}11B0A+SMWZUljxY#tUcxT8jaTE;-Zz1|fHsajFIs`K^9DI(2^mx@mm{5ma<cTR5mEt>RR5nxDz8RDEa63JeI>jm<VnZl{<ugk6&KJTxb&K8#iwtF;16NOBO%60LJOyQ^;8$q8-1qIdi8IIte82052TIWC>hS(`^9$-sh(@kFCO|APu%-PnnvJ@(`_JMt69!@g~o7`$uESG)trf`kqRX5k9#Cfe<-eRC)ViJJB@DIRoEt=<R{f_UuNgnSgxnEZ2{SY&CVV&t+9Rq6v0_jraC=LSx%QZOLry2t~sl8$AVPAZ12!s7JwfU03Xg?Dt7fmx4gyYoyml9Oq767eAL5!{6bL{C{XSDXGHzZsfb=ZBmlv5L?*%R~6fP#4xIu;$Tq@jh&jpgVt6ASM}+)pF)8?mU2-kA>AsT}J#R3-@Kt?UI;}h$CxE=evbPOb6qU*h1WFMD}LPMQ-r5hjs*fZef6+j2@Dd?g(uF?kq^=^;FV)6;^c6LauQjlmk5u?lPKnUCLIg4+~YhgO1oNU+joTz3PyXKwkB6uD_H>*Ck3}=b=0I7c-8rKjE#E;^LPKn@Tv`tfiN-nxaZjstUR5Q4(=#s6>VEB$fC}6kx6CSU2@trTUy&#e3OtYgQ77G?!61U)sD&`w6;3Zy3`H?OTTWPbqL=gJzNozjA~UAndGV?&WIJQ5<v5ii?kwsFgB1(otv9^>b3iMaK&Z|JH-89?6%xKsA`I6czI%;`EFq+T=V;*U13Ag}mUj9^bb>V%+6h{F3%eCdDpJ|Gh_vv0C5*WFZ*f;Ej}=^Oeb7{<O-Hk}zzmIgBK>6>O5KEv~7QM(I4@=^JdQM&O2-u;_GdA!?Z&IRaTep>8NRQX(Vhc~(WBN*4T?nd=!=vUCnM7&3s#1?&R!`xsVzxTJ_QxNlgJ03@7!KJBIc;z8<-G04GCvb21Ym*Nrcx-lRWBnwp1?ZSVDp9h4q0lSf4;q44eQ`bZYzU!EjExnS!jYuZ3UG{MlRXwzZi!p)_kS?f?YpM1ax1qmj>=;DvDl@{6HRaBrkj@A>bGaSI{z9a?3{Gf5|FI8d=7X0T6M}!6AcvjRQqk?{)<F+}?nxAFL>t7O!GI|bj9gg8OE<wSI&Nx`f$c%ZXx9`HZ2TKgJR%<cC|I`z90$!+`5XXHacbc&6alpN;9G;GF`}~|6K-EF-nSa>&9Wt*v{X$NYhBy_YrQOsJ7b-H0+*{fU5qhNt7dL2lC`lQYC5BW2_tf-TXcHM|8b+Q6B6V@>vc=0lhd=druu8cUX+~cYPQ%?{tuzH;uuc=Ypl|&;<*HNZ8P>?0wd#%6*bA~EVm(%-+&SCrxWb$HQNk1sI8*1H;xnFDZngX(4Cx!2g6qgSN5SgS<}JGDBM*Mh1-rNKG)^)A`#$O#}neW@)P^p0t7&Z;z=(+cS;bbbvZ_1hK$|2w|`)79C9J1UpK^nob~R8(7D1JF}Z}Obj5sGHGan&M3(2+R9AM1Ldd$kWc*O+Bvv;=d*|;g5P5j?OvbcN;`i}7)MWIdV;PYq%@58&c((M`>T~?@<|Kr+w-Wb@BGM3B{>7!PU2Z$1sng}mW8ns@#7j<^Gc2BLM8@)FAbqI8qzxa;6$2}ai=8F(UEoo?5<m0fJLa-1>HAFi8f;r3EWNS}A(jIv@blTd`g8vOuto^U8F-L;U3T__J}t8?zb$nVonpAu0R!+fFNO1Q5xEC+T(T5nmQb(M&*ZYcA0S!`@^DoLc-yU^yq;5Lh$m$yFNl{hZrsS~Y+-B?E)ehC4XCoVZT!&sZS3QtRKnaF2ob$Es?(unxb_HoE@s%C3F=uf<<_+lU};4tzwt$H%$EuRx@t$XUF+J?=!Oy%Aq-@-9UtyjMQq+Ww|O=P9=PfY)G608hz1*Swl)lhGk3+T@=eu-R2A3F+gYcT(I>5Ol25TC&VmOt;FKFyB(F%3&ZtqADS)?R4>QeN^nmma7<nn8#}&#|i{!R+mXHgsFAWO*RW7H_!7?Zy3UdLGz1i{iDG0(=a9W<%Ow>dygo}-?O7M*tysK(%)dF8ssk~Qy1A(}x)R9u*RLt;$2iM;dgi@_Pm9$@NDS7R|V86qSICP-}-hAYj=RK9M{b6EYaY5(c^;KGbWc-y)2<sM+2Q}R-ew-%J&#QoDoG5nThlg4gok22ICyd6cZ=MD<$ra8)X6Z4(6$b2K-6rID*j@>5x_uKe+WV`qaU`RO5H<SZU85Ri#A4DQu(!T7K49EWe`#p20{Pr7x;&FAji!kQW1qu$Okajs9sb9euyT2$N_Lp+G;<|ez0c~-??TRggdAnvB(NIrjjhAgm8(w&Hy0R$HVeZC;(#?LXa+@{5w1!UG`=%B`X3XJG<AG=%is{ZjerRo#qH`!x2+q}!l}uyvzrGu|K$)K%!2Ewq0MnMDOOqGd0Dm)^Cw*43Ynhu;VZ@sfs7Wlz`AEI*&7?`3|lo`0E>=ZL!w~pk`D>cj*izxx)Ufws)~YH`_!uW3D~4ME93Xcs6fKr8-Nt^Bw>3Ry_1fNj;swvZ6+4FI7r0rH+Jl)v3Lap?a)*C5*&yKTOInh7>%S4nsR{yUlIX1oQ*AWN}8+dcOt8dZ2XIZg(ID%>{t*d5o(8y^heoHyU9p%dNO5&_Fd`<#^UWVR(dFujLlzzlw5R2R-P~Tz2nsx09??$tKWZzpmEKdXU0_v3b<}Tkl=Oy8)W*1An+6vEEpjqIPV^7rU!y}l64MTh*RffsvC6I0-|-Nh<M4_wF7y4i&<Vte%bGF;Q!Y|gRsP;c8kSD1^!VYva&$B22kt8{9fAjvu2g>488q+RGJ?Ce%yRG2X#HoM{&3kpZXnRzyl1jQ*d_9l`G-}J-4(pF+X^^)^2pm4!OFpvwdJ<3R-P$CJ0u-77jm0N^o=v@WG+G2&Y+Pe^Gd!)RPAu>#B<Wo65?srKAoy{52gLGliZ7mS|%4q1#S4y-LALCo&B#kSFiCVwi>ROa}>j9LLaN$|ogvi>1$Tw~%A?s*l!%iPxbi$pjT8*UB=uR}9^<rP1KgIi&`E(Z$8zFq<?hNox8?rhxay>_b&x85}byF)fpwW6WtWM6tb!zpYDl+2!bDKILDlkKG7T>$cHidLYPN+~v<<^G8DT1ten-S}3LN3fe^@KA<L*>0X5hN&)EV^i&;K`ssuXG!c1c#+%qoK6v{W79Jr)<YO_&7up=Va=vCrcVK$Cbm&cK!hH^OUd4Z?xHC@|JsSBMG!6esB^&2ZxWIl<N7JTNqn<%cjxVv3lZ{}1GvEHBU#Yoz9`>7Yl&m37^Q1iMuo1TuLu1*<#k1?DCN_KrM>?y@R9Var>C<fkVuLFzAqdWTcndUACN%-*kWR56qDH9n&E`%O2GI&`E&r~4ygjk*?dFWL;os8P!XmNvkD#n^{K$0UN#2+OAJR#?%@|XfN;C-|a$G1x4vK>uQiJp#b_S(5)KHfX<NcnMf3)sH1DskTAPM9CrQCF+AbO!=qTN)$5KNdzic>IoJ%N$FA$yXZO7x9Mm!RwJX#E{_B}`V)hG`nQsl@x^1;FwX2tng+%EDia5K@Fm!aGH7@EWNpOkR%P$|v~qtz<Ps$}AyTy0pY7kCoGw&+GSM<DKybd>|x(0iGBT8w&dysY&Bn3jXVK7j;Pio+dKmKUJmq@<mZ_^$_t40u-tV1LRGWs}Vc;ewYL2a)xmkFf@gZxDX{^U=?P4=wYyKH6~O5hQm_9mC8k^OL43C;Vq5GJ)?qyV3@@yJKtw0am1ddeA<j|=>Pu{0Rt6;#=M$KSMFmKgX;gpiM+lx((1ipNUsb5MY+5l=GoMt!(<e}!^%hKt4D*6{t@i+6+9hpSHEuqqiF6`#)~}P=_XWC>8$@Uk!CpkJ5rKKqOH)KqJ&`iSpoppr>WJZ-L^?^5Hzda>A%)n5H3&2KC;F;)|sE`cq~cT5GjaASjI;)%GDbGQvs8Nw_yj!)vN}Mjjt2v!ekVK7<3DGl+`djQ%}B($@Ks*vX`tsQJ4uxEXZY<5WV$L5Tzbk{Z5hUqKBCOqBevpSo6(EL=A~U93+CSV-722R`JYx+SZQMnXOTO1e5tkv!<VVqEHTX_{s}uEz}fjYqzK>p+Lx~9Tb~@ekE)%qolpl7eZk}nxxhbnrH8w6Q6l5&|=Os$0kdzt3iLBMnF`C$T8nLgxWtfm9zZs`to6DU7DPVN<+XPZTN=`%yr#Yb{`9QycwvyC~L#Kt@}}YukF>12I&TPI9z9X%;^Ol7tV<tNGH>Q@pggD=~&2I@4e_ENBM^A){Uuq+#m6;>juV(k1qHKaGRYDRuZ{McdWW`4hN-zHksBGI}4G(+_D=|X?hktjm8w$6sO=l>6+kr38MLv|K(p^lP<?0OUdx_O1IuvMciIBsO1x}9__S+r8M0EfX&U8>wYSzm-(4IUoyyffiLE>xn&Snt8!hw-!OTb_*J#4yz}!_IEZNbYX7=F23%yC`P)fl^?}1c@R*Yk+X{Wh$qhboN!f&@g3}@nuesuB8cB#S9A_QC3ip{WC5ohdz7uK+BR6R4?={=lq6yM=3*0}DzrWr9r;TSK5Y-awHIV7zvrZ|5pA0-9KbD5OZ}n@S2Sn``j==w+xw(p!YbOz52pHr`VAVd@4oPq}Ncodxu_wB!rWZ#yT9cGp)QNC#d9qE%YR_?@iH`2~tSBVJ(uL@X{3i@fT0c22JmV!Z>8=3-k1BB0U5_6OAi|{Bltqeu%6`O*z!JHlq^e-4;~XIae9BU3-I;f|<7S^?5~XV0KSp3-=Mmz#=vIdSU5$wy-Q$ixj<1^GPmU)fW*zXQ<X-OsF33tPPHd^^+>j@Es7iDhi2h0naE|%OGF8T8)5C+@toC0huvH}Ii!$)K05}BT?YOAh{|5`@xt}QW@l`uS$WWNDNa-E=Fa{U!ukMKgBVv2hVACk|lC*VT(6c{bm^^rN(Fv3)y_{$Q<;O$W;RkPAnVA~+=(zj24;MpcS&eF9^_K2CPSBaE)rKFgm>#%3e~V2HC3g-Jl?V*P>$gb^gsRno+iD+!(}**$t=JuLcRU%VxO%;=l;oQO@hA*p#&9GG{6CWrM{%i+KRkxBfd+7ZN)VMh4h2Lq&O`jJ-Q-F}R4nNf>4PBUPfJ_5TbB5B!xyxvApMvajV}f1=drdzWP!KN<mBizf^YntqfFif&>+<Vjnh)LQ4$3fTgMw#{Pmd*Oorr5Q=&azPq|{W74Hy1#MGvLdL{?UmP3Yw7LsUDnGAJhxNvamL~iO@jpA!?t!y@c5;?PZ)yZ4ulA$eQ=vONU&u&2MTjO_@DVp26+@w#rYQ^T?8vY^a6u(C!g*7W^XRj}$R$-JM{SWb4XRupx0oDo<n!7(AY91y~6bdJ`V9G@x=!sWuIB2UqBx+w(gAH~gh0iWlwg(;&h9V9ou8TA0O9Nq?{YGern_mw|kmkTH%UCxTO5z_tSi|B_$O<}AJka;@gf@d0(hPq3S^%}SazMh4s(V)qeRVGTP5<hh2y%wwg=`lMq@d;zzSP`|-X9S(1cT6XTA#a=<_toEHVZ*59{nqhNd?orS)#sU94hpt3GUt4sCSR54p<5QuXRlD4SjCQuSk`IPmG;Kn7YOk9}@eMOBZJTisF|EK|(8xHQ!=PwbTbXmt2Dng2GJU<5dnuG0&-<Fiza-9HPT+P-MBlq>hYS*(qm16HS)izpSON0m^SL0)TySQS{N=a}voYA^RkNM0+dDvw0>yWu*o)gXIq(FX$A!R?G|2eZgq>U(B;m1{M^GFzJ$%^@LD-L+R|EI6kYPlJqiM>`1V=wNFNZl9hUz(gw$BgrK)VcLf)eGOBN0pD^;UPq_QUKjLZbZ9L8(;KE?2Lz6;_b0b9zj9QtX*$7<hwLU|I7F`GO1<VW-0k&T`;Th1$eRQlc{eeG{`*EfE{yL*NC+=NU@yB!5O4fCnomb3>G6r$%6L4wRDn^fND`ps5CEGa;G}lx!VDOVDi-`Chj+dI0OACn`Z0L7r*xdWO^r3v0_m9jxh94hh=p%Pcl0y^F%X**#AvW?N37e7Z^@-3PC4(x8jUwU@Y1urR)72#R;<Phty#Ncsa!>z$WU#}D;07o6SlGiX(5Ceg!R{e619-V?Ixwf?w%-(_NN@)H`Sw5ZI3QuAzTeXv?aS(|H<hldLRgV!w#Rmfsr+aZvX?+4uE&YO7bxpNv*`*EiX#GS@pjD14^xeZ>1pw^Y}G@eU7f;=&>^_QY{yD_LgBPO&(r8eO5mGV33o;8M`GIfyxfg${4YcxFyuM0kVaR#AJxo?n}n`Wn{_ZfQMf<TcH%10JaG{735X5f>e842bf&03><I}yer5_a&oWwego2j8w{k9ju-?!(&TFg^#E!mMdv?-qPdE=Q+9ZVL^7|dEmudWVW{W8LiXLVU&BBC=eJn@4tA?(^$etZN@uU)uF)Je>+I*k;L<l1A@l6po8A$r$*sFyZbPP=qd3;5TF_AJPVXT=1$Ul)KB79oBR>U3`w^5>&ufS2ZfI{YZf=_3(Sh`p@ea3jW@EFDl@XDn@u1A<vK#X6(v-mEo-ygMV1wdYI*IfrPA2*dc2~V+x;)b{jHXBV0YAxJ)P!CBCr4k7BGX;)L?*CZ<>4M%MXOZxw8w`{8qz^V|yK7r^x}q$|d?bQnfmpsiubp_@d`$=<Q4YA~E7A84at*f17eWUI{$FkS&zkQyfQv~3NG_<u^;!X`_5tkj!p<wnoQx$63k0za#vAJaqjFL1$wucO&Y*Lh2i)=uaE9Z;8j<5cb{a%mQwo=mxK0cHx2)sCNNjw1i-0sVOlT`R>ugk7_kaa*O~l1ezgvojSzwIu-=!|+Fa4=bqNwAZ3G#8;h>4VjXV)^#0iy-@CKXAxYy-++M>n0<TwjI+OR&~L*^)>K9yHZxW`^nm{p^;m{I^yt8Y##{D*(uwls|@b(g9fn16^Vy;3dZQfa!7ZI4|YQmamT1yJo0ET3Q7k9!-sO>r<HXZt(Q8Y;(o>=!~;q(-BPYThW3oQEV4cUjR8f<uogXi`B%;&YY7*lA$~Afs>sLwGn239A||aA@hCe$A8do7#Wl>ti!D_Be~zonEzukVwl9)HFC^G6Os^uY*gq1K?B05#aSiTko@Shg3<UKM{hK3bf+_hd4j+rkuFn{G^-~ZUS(NgoT|uEL#wZT|4gB~Kaxu(iWO3P(9>E=a2W0SRP}1%=2cmZ2!|avj9PiLcWf*Giu^{$rOHilAg3Sj=j86fU$PVs6nI|&5V^c$?19G@Busuu$UB}%O%W*3f~8Oa1$~m#s;qOf>N3(GWTjN^9ncjpquHqm%&Ygl)slo1KL0j1+ZQa!B>_zlxf-=qC6%b=`_Yv+RD!JdBF+%>vp;xHj2D(XdQ;Od=wvYLiSBhEM@#TmwQ7C1qDjIwZo*IzkosRobK(!esKZ%F9Lw>5%oJ6w^T36xOC}_ep7{Gp{79HmwEcqTv~j?!T^g&X7l!5>^Ym&Ai`XFU35mbmKnBm%W^a}Lj`zzAVdc(UDeQlI>V*eGu-1zny;*RXCJh=|(-8Q1m;x&X67ko9IeQ3=k-}nLr*rZ3<_zrGTgqxZzNH-W7$$mTZEoyPg3PGufaS@O4l_e)zX}M)F^6Twz-1;yrOYP^>F`w|S8^2M$D8#1xK-f`ZF<MAPVar>-AVmv7Nr7Aiax<xw4=Noa7rWu)$I1`An?v(HVpgF_3ZG~M0%DxLQJK$vL7u21h<9}EE%;e$ER_ojWp@9-9dYOYRvW@QE+t)2%M14&=V07UM<TPRiVljyTzW7=sanb2YZY3%rWxD=|hpnEN0E+6P$e81GMVC?;*%W4V9Va!jAnifuxu4=xj7jL7X@A3j~q@f<>^0SLHou$=y{Jw!DOE;4GrDW#ZQb*;|=~syQlr87ng_>R8O@YI4YUrsSSJ&H{$frkmR-Tfs0j`D{2Y7r~QiC(WzS;TdTwnij2y6e3vE7*vYCu<HaVU<ulAKDUjSRYdYGX%gWQIS0%qCDaT^=?eEbHldOlx=g&_0c84oQ|*BsqO!NzlrX@_xMbVx79I-1q%c-=PrQ3u0A)7K{Jc=@3FUcO03iAo6|56##X~#`0+S>rYA;yD04<aO-#`H7$Kr7sZ-@n9v+tIZUHbGx@!m3e<C4+!VD>aoT(f&HsadxnV-!f;W9w^KczU9^aD78J#M*(rG<)fSfHhr+17V37e}p}&8}O!UDNRyXTwOLMr~Am2V<!XV^)xd3bjWCYIdG)11+3{Zqzp+ZQjJbM`5cqRWAOCQrG*?|cnmD(nyPFE)5t!`8{x4!YY_*uwbYH)YII#Y+~$+iz^OkGOlls)gkvabteg>uPO2=?T#i0NCoGMHsi4&5ZACG?p{$?it~3LodFsU5d1Y=-Ok8VK3wt*IeQq8PvhTEkv)g!`Xw(qX=Jxlv*AF4-+@P403sSR3QYKp=Up508JjN<0;N>RFH3Ld2RdA;dY^g{((DpV^MgaDih6oYpbVZ9<NY{e7z`t-o9adaD#4k^JQ|R^6kget$rh_2x3ZTlv!w6pbUX`Xp_iLq8L5(XT568aU3sJaJiBh&4<fELLTtSAO&rj#hLY+o#kPjBH-hCzJgMlaLMqqR6k~8=d+|jy;c_o7!wHP|lK>-@5_v!NsIzXgVKIwnmos_LP$FFlmDIcE%Is1$`B0dQWMLaH{-y%dcQZ35!{m7Z%WhuD3=+#_dT%5*C_69A29QrDgs%d5lVOnTUN{c>(y{=_Z!yskHHMW@*Vg>3NnzGf9KxA_U@4aiaWfWB4Er60PkSIfTErTSWQy8i`dLDDu1NMMu75z18mL)h!t&zuG-<WGAVQzVf|L;B&Xr5?)jILIu;qt(RG)BRCe=)`&<Sm(e$u-^d-jP>_u}YJ|J*d<IsJe3yyzdoB1_QDZdYpz+=pla`&W9y;=T<K{%<N4L(O7fX{DT2$1OF7e+lHg6kR-1vP;#vb6)p76t0`L>&t$dXyUfmjfjO}OiY#1BY_>H<Zi>ujTN~2+%xV~FvVsorwShk`;0w@SH!CT@f>V}9%c6I6o{~iJ=^FyN%0dlUSk&s|s}>?&A`bq<6G128bCogm{*g>a7LGV-d%$^v>8KEXHXte{sYVWypu<22M_yY&Jy<ny6!k?tK+>q>mft`@UlfSCGmI1HM}S2a>PL8pXgp36kdVYwF-Z!JELYQu+OQaI45G<Zm#A=2L!cZv@9w`JVmc3GpsNJf=_$WZt&{c^c>C@IUp4~ufOP!P15$37I{BRPCM?)3N^qW{W0gLZ`ZJTY@||S|El?J{g)BoCLI`c+$DdGu0IN8gvK(<%R33*tTOTMW)#P^O25Fia#K~Q8`x<p<F+vkU>MzfDHE`b`s38QjETTjgEu9tLwREzUFrVG5thmdBi&IAYpQ{LELejYtWCnKl50d&VzZFjY)d@Hr2X39tBvhlPO4q6Dd)Ey5*P00wTQ}&g4(TTYuIy3v8pBfT9mQr*fHG<=i~gsJYgGJ_+|OzR^9D*0cDb(<ZqEiP4Xar2d2G!=4{m9e#LD}}Woz1^teAoL0U2EhOFY?h9Ovj5OArf1M`VI+*Zsnj69`!2aB?ajT+%XdoyycWkp`c6hlKk_5hx}>1Q}Z$l#jG&KHx&~Qql!I`yD|UlUOTJGK6qC_Enp+NuVgpZC0X&3;3WmVlJuSF@``A^RfzKA<+OI2d>i&p1o(8`O<u_8pHSEPj?^qdSxkR#S-^M^0MeyHxw>yPsKv=sOK)aKCf*X$?CvEwDH1f$y-1weK9Zgfe(uate$9>e9E^>g2D|}9Tru1);lvFn3yqy3nP|f`*%zYO_ll1R9U_;C!nGoS<^B_P1MXYS>YDO?NtmRD=#WwQ`tgvYa+uF3i2?+PY|~kvq&<KU`(+pjg1&GAqx}3d(=jUF1Na=XtB)6_8zKViYm)#S1C-|N0urEcNPynqY@R|VxjNhG&6~@!%Ic`LTw5wdaE4zYhm=QEN{Os%;Dk#W5OEwd10R~sLr5xm_Yf;_z`iVTViz%8>814>65TaL~9D;+qpG1gMdaF;z!}+A@EQ#a~gRS{GdU!Bz?wp9R=v!lom$@hwT?zRomS@xJvry)tW6smb0bO(|-*FRx)um--4g*JK7sC#u)Cb0U_hZubN?Pw=6$k5b>Pp=8&9$$w1Ewp3Li>uB74`Fi4d)g3)kecMpryCSUSv_piaRP;}P8+sv`b-zEJ81lF(TjHTQo#N7nmg4wv%dGvgmazrcKrk7V}dzV97q7+$BHx04{H!D%Qi*|HH)9YaxE$HbY<WK{eC5(@j*q|-(Z;kwU=QqnR?1V{#UZU#GLO~)}GtFs%L28VHQIwEc_2>!GHev}a!HmR?@C8g+KACZS){hkr9&5|RS(a*wS_wJGmInHl%SI){kQ&wI=wQgisW@k;9twlvmgGH1fY$S)F1zlQWGJ?b+)cUx){XPD426nDRLZGEI%P?BVrR*%iGK#pQCOl;9~Om|uk?8HNrJ4x*^{{AGNBQLq>zR+z|Q{?8t{X<?;=vY5Pl9*u3R(K^wq-V(Y5?$KYJ>4O}MMF;?<$YKVJu<aTiR!AeCegkCt-`Y<)r&%U}6ChD&rMa)lbLM4&Oubaw_R{CXK%+|UQ&wH8ekt}_@D>X)7(7L!I*%yHykiQyBm^%-<V&T&!R$EXltJe0pv+58C5Ur|Z{&H-!&5B~`vh;AHt^=9PGe@T6E-%lDG;2ju-!Nd}c<r=XBgF7gZ_S}@Hry3{{($KZ-o6{aXqZ+=MvaR3WYfao3(2K3$PL`3S@TFBYz;lzd7SXpXrA6nt_~NvL@K11f!why3XAPxY(@PN5L@PTeV^J}?sk-lc<>_!Bca7B(;t&K)+)=45(5bwO<9><e>fJu%@e!jUKSk~T1t-gmES~P1a`5l8d^PLK1AI0!5^Nq9x3eL2XRJw0O2OgUsd5m^VV;_yYq%W?1S#~qF1v9&?M>qDfHgr*WPOXIJLcx}+rux0=ze|(I>vJ+I+McRKMzF1ott`twIOU9_~9$q`=h)Fi)p>*N5yA>Oiv^n2b#w}JL?R|l7L&|P1C<*_%&XpxZ6Op;10Q^xA<znt@yRNdKb3=AXEMT;2D(d+10VWWdKGkG|bEAx&2_TK=92CQ^}|9aAib)hS1Tl{_pJwg??{P<|)8aJ)$^;9`FF*x-_<G{)+KbL;@tfey+Dxo^gl8b%WV@`s4#(t3Vs4PolK?EJSeX-fxfRN?R_OLM&16w!p7)+mLd$VwWx&x@gXm@~|#iibyljvXhPWJnU!2*hMDZ22l+s$(18>q^&r*%L<Cbn6xRrsx&7(CHY{T)E#9)Lo!?oVOID9HctAe@Irs?zhqT#H8w=(&DeFgCVZuWORZAY(0C6mrcU9#ScbUH@O2o(^=fa5PI((}0>3=@!;dCnxUp>`gEK}aTO(Pm{_v@tnqV?w&D)bD6oA>&rM+1xvP+xapQFD7E98rz<kl8u%$rn^&Bnb4`BE23WtfM6D8ZC<Ysztb6Yw2!M@22m5EQh|Be*n`ji<UOA)X>B*F6a~t->@F&y08^=ND-{NTPnh;s)&M#r~xu94N{ot&(n)u#EH!w=<%a1!p%Pp4$gWy*`V%2!;>g#OUH^@{B4VUNHWmDqU2G25FG4U5Z_W?U2fNZ#ae;;`TA%_sP{Fnec5(vu=#Vf2BdE0E!9}`3v1zO?bdU%L@iO_&0b&@XLCZ(_HsB0})hFaaeFTntg@5o&?ei3mB!rdKI_I4}oS7&CvO6FY#?rlh{e*`Cc|8Oj4H8cb!kz?ToJ(`7Q4CZ={D1Xx2qqR%txPh+HKY7-yST89qu8`leWGpN~0DoHI7CBnqAl!ev}dEI2*gJukB-n*E8&U^O!JThz=^06pzoBLUj>rPWUFBjjiB(s2{P$UHVnCn1$`ez#OmXZK62zS2%=N>YmVLR%;8eqZ@=zOM^QJ3~`CeG0$ISU5oU;90+O^i}kna)o&}Qh2&Hjo|`${C_`N)S;5c+-@uFFWTbZf=XC?fEzr4M$|AsN!Ck`$vs`)v-Zmlu8A6>8z5(|nBlBqqh0V@JFo_o1HY1@E=)?CWbU9I#=(N5<UoDt5B`3V>4!Xi20r5e&r%!nCLdT+YfkOQTpMFg+Wd){+trEYr@ZuFyklBH@SR!5zRZ85#ZK`2f&kPDD5?L3)w<1lT>)X8GkvaP0CCx)`XGl1=7m2<c3s$WVewvDY50`u5rL5nNnQv6_sHD=rLX>|RF&E`>@Ej-ixBzOSh{QGD`E}rreI)tDl5MZd$M06P}#VK1SC1w0K%s)YIwN#t;amEBaI}_Pf=iFMiG0s$f>A8TxAJ>cX{57cJr$^P%Q_nAZSG9z#-2k9_RiIP&by}v0)XD`8ZUgdJLNyB9V_i&9(QYh*tO=IaPVlvEhvZh$DWJ>}j>xXctiBUE|Rz$%}k3N|xO7KI%|-(Csn6KbddN2`EeXCQEN+;CDBfA^eWCW0^8C>Ue+7R1<?YG2q?sHm|4tuEk@{h6%aFC4H$)Ql|BQ1TkU!9S4b<VtqRGNc`41J;nZ)&I}E9YacPf4ZsW6d_R!j0h>RsWPn!DQVc7SrXh$WegDRP)Xjy=7Z2_cOArrvLxatgIiPeuW=Hc|!x{g04z0|XG6*AaK7U_lz2m+}3<UNLJ|_Nwd7+w^yc&q7CS2j00!uEg{$R&4n1DYT8|N3$|DkWNz$a+f96d~`fj1CKG833jm?xKR%m>8$uBTBwT(fz%H(Yw3?)6r+65bM`mQs+RS+m`ho2CI8WRgYugkNkOFAziVDNMwuc={g3m1@l7FFU=J$&KI>N=n5UNKuJ{5INllPsG`XJP9Og<#+2UJM#?}3T`D_$=0y1)*g6G0kadTImw|3IKgGbhak6KjNw;I_TX{ifT%W+!R)_o;6b^38^--v{dox^>7&A9=b$d1MHy90Yz?<ua0MvUgb>`yu!Tol#`>H*%caDBK2IRm3<*K4>sUzD_^Q$0Fbd!f7N;bx#UUdw2kR=f4~)ENB)W~eOqS$_y|`YNgs7%|o(Q?PT*oyX6-ratK;hkbWJ|}Z9}GLW&J6p4G02B*hNmKY-jqAuYWSd}l7i^?VeUI2GBvZT2!sF>OO~*o8DrK0l5&xB*Wl4h077{KMU>$9r?hwv6IwnqxiqRI7f8Ja*qE=6-h*(=R~-M|*#}q<-qoHpI~NsE^yBm0%Hg&hR$lh!0iy~)mUf8O*<(#BXEdl<B1Ty{3QdEsajq1ECcslRoYllTs~@pY+APkS3*U)-7@AN6lP)H<*s>VG8)HG@*A7~#e4(O(aT=u56)rf;l)(w{TA1dRQ?^%wjq}+Mw>jaBFe4hj(Ie8eY%OeXYqPLd5QjZ}o}W@LXCFJ@F#F>q4H3=VKz0}uE(`^3!GPx%UR?7J4$;h##A)#<RfrsMd8m^8Ol&VKkwgx7A^IxDtx&r>Q%T;Al7k<Fj{6Vp7zW)qbuFdIOZ~<N5D1?KRSGOPpOovxL03wK6#bZ`LE;q>(t`o!M#8|}zuKy4M1gu2bj<wr9PHUdK?`*xw$*H~=2f$y!tQ|Q>G{y1#qVQ{>f#K1SOpC0)h>|rqf_vB>{bGoI-pp_Y1TXX(1Np4Lw$mcBZhKjfu*^}K>Ru@3BFPtPEvqH!!Fc48SZM(fsR{<e#<!Ow~QZWr~d&nFF{ZR9$t)7Cd(`+s56$c*4V*B9^uQFbmK6Qq<`Q!Z%L${J<GzPpP_?^fSR)M5TWwfg1q48Dzpym7dA|ZJJOcIR69UWnK`oY*VY509FSz>_9U3)=@w|)JbCiY|Cd%uw+(LnC3e3gbM0fxa>jGj)Tc7Tzsp8J_G)SUw0RnuT2o^#Mwk&=q6A$g>*XS(CL@^g#F*B3wUIu_^uYzV>M*Gz=_41nMhCP3?4<+uu9QxRg(`7T*EONhtGZll4?vVIp{^MW7DVb2J39F5XpJ;3BN0=?KDOE+!M_AB9`Z|;rNfGEJcacfNkEnnhwWqe^jA&&al03=<1JysVP#{+X!eMcOei7c;GrHjF1_|pzM67J$a0b%lcd~lxwp{Ee<_C#sv8>?l}@tRqFu?L;FyUnkcY#bOKa3KGacP~n9r!09kUsiIb4DsrlaY^=4F~U0=@*VGrB)ApzwSPm*I>PxPHgx3^@o!MTyKdf{nnCF**Vhh|Gp7DKQBxC|m%$oTHol<hV&Um;Gc<okds0g+Rv(D^ugNW(f(j#ncWT6{$UwFy>_@3WKN7QDyWC&%vSum9Yi{T6aOaJwHSm_b#Ye6xGmr$4xOvnCq|?Lek!R0)C0=BC)-pOv*gp2w?cycL3zmF#``7i-DvcU?l;Q<IrxJ`=pviX)JIM(!B%~^+)^iY^EdYn5tRlVRnPDW7zi%4P%EuaE0O^@0|D&1Y$l8*nh$<i%bLpnGTL?A>{)rBzjJShao_Z3yY?=UvFau7Ax)?rKzzt?x{~Ns97T`SN;6n3!xTy3E=Q!*8umSv*#k)AV)_Lw^lrFhv-H#ZNKXUZFVbHJ2cv6L<tX7d*`Z&F3GdNr24FrE`k)Wb=zvpb9?HAaVG~G9YMU@)aY8y4=m(UQJlFDAIrQMWHDYq<tLEcJ(`S&lBo(3ZxMZV5Vv%?INr>hzpl^D^x@<P>n3VYVFr~ITGtM~i4Jhk{u`+&NXwUZ2!P0sCN^*B4K(7H%mXSqSg`{A^@yyj;u@Bk0{tmQqrPldPy@ZmzfKT-btEYAA?a0RZR%2h5HYZmvf`BD)ae(bfLRQqep8|J==*%XAGCj|NnMH#O*Vi->5rCPyOg}82XV>Y(z|sv#OYmbuPsiF{=s9P)+fAlgE`qCnrKK|M~|eP5IQo3ysQ+D!|{`(G7`gz{Fol>z~}m*xEksa7qMizoPO0|xDPc1VyflHZS%~<jJZ^T6!GH!Tg5z6E`3>f8IqU<ajj@I@$Vc(EYr*q2za?yk1RS^8b^uJ7Z{v0@Pkxzu<8_MU;)U3s>Ykl*);?YTmlengmBwZ66OHq?o>b>9SwBSAZ3z3P-}aU)1iM@>xp%La>eIo{y;(cid;t2_W}HYF2>{3o__w46ZUXK`SD?=x^v?_d-q%9N!oUJPEf1o9J=+DRV+J$f(_*n4#^U8qi(b(9gVhft~4!qwJJi<KOx^U<!>QvLnnB)U*hw_`&dN|Rqn;NYe`BOSe~dzEsA6*6rO&8*R4S52n-5xy&4|8;GHr@q61J5+W-pdmq)^^bS8p0+z<S?7THe+mEJtvxT>^Wj`f646iaxSpkS5Dwkvi+UZiEHy_+eCqoaurMGd@|=qKu|e-F!;suBf}xGQmJBK}!4?OkBX&m{iy5mK4-nRyKchC(~W$3mOQ*m|%jC0ECG=qL*J)Jtdb<Oe#%+|$`GCE|9BZ9i7F7I+-+F4I01(Zd-Te!I_WWz$wa{-z~ES)3M4oF2E3-1|;M7`lWB(tKWs4{8WGstAbs434POD3)&0b4G?Tn=ETibNcd|{A@h$mnJsgYIO;8OpC3K<e+Ae)PNNo3k=U<NjplKs9)AdNAL^<u#<iG-te24+jN^-ekVerZ0y6|n*^kNBEYoI?<ViBU;{ajYhv6ly($(SH=&_(fqx-orA2;m(5}0#pUjD;0NCsiJzP~yBg(%?0(01+phUypDh=2{SSJwOX>i&A;X{n1OuPVp6xHfop2eeD?wi)1lVkDQPb`JJIYI&ad>v{T(_Bqa`^JetAO_+Tas`|t;)^+Vaw#Fk<E<@moH1oz#R0{5b*ez`TScHt5J|d8b8zDT%Osf80;OpcB7n?E!_hGbXFHy|!}+GQD&XnKTR$8Y_N&4)$m4TW=}e*#6hXl(dPISz;g37iHD)ZOy3M1(fs6pe83CKQsr-vT9%h@%%`n9-aMM<O@7>6?`X$qhRAj|$U4Ld^$F&2U)ag?67<28Q9;Zrqes~D=7Yxrfz#{l__%zs)dTtITypcPpRuL&5U>TT_67c=C!w#UuUECuBnbt?Tn-|;#(2cYjD6uk|-s9NXa8akjXbR|hU2|pCHxUeMC%2ObO^#rA=uqJe6+Bd>T@#Zs=VKwNG_gaABfb3C(>5D}IR~WzX-mRkN%3jR!`Syj!$lKak*TG8b<YRHWW}6PaRH%Vk^ZPqg{HKt34GyN8R7^o1BFuZ7{ce1fLX_)t~ILS{kqi|Kv%$G+0>v}<x>JK8l3dr23H2-;8TEQR*)^2hoeO__jm;a1NYR&>5Z>2mw;6-Eeqgy$N-I4;Kstj)Sv+t0Q~oDOT!#*TT*%S_`D*i?l6R|k<ty~7pd-I=Jyq9vF{jC$zLW&yA{g^3Qb83wobw4#_TdPswJe1r=pWhdM5WjsO6;Xv3B0h;~YUO$LRt@aByx>^}Q+~v&z%QZi2Nhh`4f}Spnu@jpXj=Y|QeEWG{AB^ju|aJ6kKV8xNc2@p_ezsw?!~te;WS0iDxV3Fe{yY;vdmJ(cB(E5ZKW{<FS|T?SlF;(9Vr=oh-dVlRdP+?i)8a%dn7whuIyz(DZN0c%m+lgXFdhkCC1^&KyIkKlf+(*41xrP>3s#~ji$q3o9{xEP`=wu=cK&sRm%aATF^MsZf5`pN#|OCXbD@PdA_FfslRIW71wS&G=6ie$!uXjO|q)LZG-3C?ED(nkiMoIvWb^FoOm5JU83@eU2IPW4uZ74xKxKYc(*@_uIrEIkhKh)vq^BK_fWP0{9oC#Kt7r8(OEAZj>}K4%&4B~%HYzzv&Svy_m7l2KkHLtONah3NssO54MxtX3fsg~-n}BslzslpYAznd!oA-kGfVp4Dw>eV+j$0i0T7hKi&fR<purS8<JpxNI*-UHVyAAD}H-G!-<LjAoc2!bfGQPtgB=g&nU+`l1@37UqnBS7XcM+n2MB)SLX6)$5fewXp<Y*6Jc!^xp55UxdQ{#&E)LLliml*394PKx6{cyEC&+^%p7->96e`>=Z})eD5Y4n2WIMa5CmHLN|sL>OIlT{R=3nstJ{R%2Zjt(Qy7Asrw*d<4CPD(>m|+YV0QC^Fe6L>{V#0>OS=v;{X7207y@@_RhTkv^CnTVyvP}%5hnL7oqLru=UzD%W)?$;JMca^33i_``<OPJgcrdU#wKAf(IPAk-*Mt_<{{3ryQ2C<sD^+CQ~DT`&j$D+&n&8UG5;?Ur3iH#gXy6Qy>R1#&hA0w)4>td=JOH>PfB!>Bnwy*+|*6IhW4t8x~nRohxwW6}Odsa&0Ne<qZpcTZCq9roBVOFiv8v3}>CsqjhNjwFlBzH&>K6A<E&r!t2eHuSunhTo?kI3Tw9!ivL$8S>ot*^hZ?1gB(&zqwV7xYXLxIYwIMLkGzaF!wXLTL?L%)utM#}DE?gA$M-1h7kxYzo<jmloC=VnOx3#IW<-w^G6tBb+bP7&@!_qA(hiRb%s`$4WC*rdt;3|F9mjI!k}d#^uO>C;=1ouIDC(23Zxp<55FE$mKtZszqtqdGXK1vh+kX}$S>M-F%Ze*wE3LsW@}DY+1a8GgZ{+Y3-J_)JDF?nZ>rc_G-IK&?KOmwM0H;Jk(@R8m#JeI#JQsWRrY1p;-+2%Wn4nRbK`Zf;ZJqq5_&kVkR8q8A9;L78T60)pXxG?Ek#T}Ced(ZqO>Dm-=Y3bM3J@k7Lz6j5@7X!&`Pv|tVXwwNzahv3PK=IClbvTA)vT2~g=bNqhREB24U2WxA~Q^VF%t^TRu0@5^b5wW-)hx_-cjwDCzaq5d#1N-W5ZUc7LyW#d+>P;+$7?($9<3->3T3l%}t0#5Za4cr`p{|<`_inPv20|8Wm5uO($A0_1zX7&eOZT+1ITsA=2-yVgSBS+8<4unc$&LR-Yk?U?oKtcZCA0jxrWm9Xbz>AG1EMp?fgn#3I-~gi+4X&8K-8mFz6}mP}yKJZAz=r(SJJ2yPvfO4pF1{c`Y!-aIv_tBA4Y0ppI{2$qKr(V+ItG%Gd^7_Z(9pYLurI2Vd==__2;E@$&~)-Hn{&<x<&wolb0-y0>i<IG*nOZ|>BH|3A1(U%sQL@WElLpMSr>j<P-6l1d{oqQz!`hI&M#me(FfM}{Ad!r(%6y-?lz4kF_j)0s(Wu2b5q=m7mJx!t9dyki&md$^G;yX7J_T6v-38KsXw~?;aHqv1s@Et~>Zz#8bX(*O;d%#{lY=J-2Nk`gs7_ekHGHiu@H-DoLfQrP81TyJ;ss<l?ngW=bo1e8V4i@gpOSw#sB@S{4j0Dh$%pW0ZH7pXDdWv!c^Kx^E1nZWz_XXo{(_h_ygKYessmM7e{(bd*jPB}?V(XUdT-)``Py&qMOO9g5D*Kt?x=a0aVFXJ!^_mPyW3?zD1$?f+t7E8(FKFd0+`!3|xG7(TfZY3J3<Uz_bwQp9)>b)F9+@LTmOPDU(;DhPl7~*kp|k0L219#CS6FK!+qA>5i?*@@zS&si>ZLzh95C>H?GO+h%(&hTi&M-I>jD4I37~#crJ)#t*__tqGL-aq(iJuz#L>e@UI!{e9CLZ)-y-Mru2hEP)|j)MpTg%C;jx#oW9CjUJ2L2QZH?MrxIGm(pri-OYGG^Jwa3{jI9c{ifdbp*JkN}@w(z5iCUtu6u{<s!r&<$}#z=4dQ~8&Wrz(<S>3qi*(mH1oLRa&pSTv`bMbj$bAv#8vHDNLE#bBUOF7LedI5q4Ao)Cka7So)pGr*~L=tW%h^;}RFf9OIbZ7_K`%;>(2whN6!@;v~5BFZ~g1r?gz7$s?Hr5{Xh@1$3BzRWL3@DmCNxi(BK&P10La{w?UY#b5U9*VuPg}~yRZ(FLZVR3OdLq1r->D^am3)-1dCCa!+WDz7<d_)qJFHiX)F&G~(Pgp}nR7+2{NG<$bzc4>&FgdvRxcy%64hR=a-;>av-UP#RO@y47Xv&0ozyGr-xprzK*OuQy-{ST80zSB>S0#~Bn-ppnF#A|Xz-ye#`$jq}b|U5zu45&?e{&(!ZGSmENPfQE<u%;r662{?$wEV7P(8+NPhomTi^SHGyGo56@2_5Ti3rRFytLQHZs-q2v8Qua5?hoPi~;XDMrZ?OT)(Z0jya(M@I5rP=5UmwgK=YBDMCMOywKSOVq&+Q%d;DV>fn;FKEMM-^e^rkt|EP#YJscBLJdub1{hODG8ijof-SPNL^CQhoukPyW@ENu$n=VMqS@za5VG|makUy`F?i1>bfas#I5;!G&rLjPibnwlGE?qnJKDugI9bmiG4e>?zTx*ud?ymlD_RSOi^RAG`}&YP#GYgjGYA!=pJdZvjh(l^0d!NZ<rHP)*KVeIW1SL#l|`bk?n0|%g|h}wlQdmvdTPGPJ$J+)q74(MrSxdSN^DgPIKM^o6l62<l{eBi@<y5J&F6rK?JSh|c@o;Xk_9z60er=f;hA3HM+G{DW<hJ>HiD*L*P5M|TLQ_(2$>dEquogOf&4Zgnf-I}_r@Mts*Mlf$EMSbdXo<f$lIwZKcb+jeQ02KGp(0qD)ps8f_Q|o-`6>x^@!MO1lq1KU*>LWufW{TM9WYVf2v#U$mnu8KxfAFnEBO<0w=e4FV=SI)%)tP^?j)Y^@8n~1Ttq==__9q8+Z0#d`P)7=97l$mo#(E9Tr;M0$Dv?HP`q7nT<N;6uf*aBg4V6n^v>1=n$n|GK?L94+oTUZ}wibZi+|waOJKTgth>1ZKQ=lRFq+qH>5Q-8+erNW0W9oI+7VqkXbm8DNE%^ZZRbtT2&b?n~?nUyh^sJOgSFUKuIw}&lI|y!bHzFHat8dRR-D5xD(9$Tz2>ME;3H<p@ZT5MHi{8Q?}d`SClZQk*X>SgcTexe@pU9S0S7~NVcR?H$;E*Y1m5mH)_+u{DJzbo%{X+VVVeABA=QC!gSe>HYd&nWtme&X^Zp4gP8ED5`91stpB&bdUH~QzA(i9SW6A|U>uzlB~Div6cGboACdtACpyk?QE%v)7WT5QdY(H!g2s151(Gq1xX(zsa#o=vMyL`w>&>i{XJ!xemZQi-;YlkOvy3F)h_DFpEG4H0xH?uU`N|+M-Mm7-P@HACJQ;-Z%`H?5%<3bpXj$UBWkRBe%2NZt>OT@s`u+PDZnYSY6H8U0Xy1@%mp5CB_d*Uik5FZ_+u4}R%>m_m_~Xcb0c;eITSr8ieET+lU0C%Ona4W3qX!x;vc=SjKyknGJFUyh%07a@&r|6f&eS-Qejh1L(L)5GblJn@Ey6I2kpb5;lXYNzCcE7qO&vumJg|lg56m}6I^Vq2)@z@y0!wxQdWU$wFjSm^-ElXjYlTNZov;P%$BM?scf(j2BR4Ck#mFW>o&ZhRD4H*{va3Z6!W|dP;Kupg7Lh(VQf_CiZ}COZ=>$3124GGL*DjJCIvN{$;SBy9*d03{ucI;w_pA{v^s2=rfi;h;YfEyRcD(dNBRf>9V^mUkS3}`O7MSLY6!L<UrMk1h8f|i{uDMSW9X&D;*scvXJ0ZIyWOjrukR3)Q6FJt})eL7N<b%gt@(TM5Nj=MJsxb)u5Hf*f$&T2JA`q`;FsGwCBDtYtgre<RxlNiD(5w7^co8B$9ti^NdM+pU=%EvJ0N45{k#QDd%wk54x=!L(x0V$oKHiW~H$<;x=IbOs$Er`-oSZaD2m8n{Nmd{YVm-A%ZMiXT+$_HQ<v<2K5z$`QH;V}`sh_-zCp?&~_}!8q%ej`@p^wru1J*R{zb$$F;HtR^d;aIiA8Lh12NUQbA6M@D)2e8zjTLB!hTt9{aAk3tKkLqKa&=*H{u!wa5j2)@36bYfD6wuPwXG*Nn{Rd-T||y^-oBaYHnak59B20%RVWIa9y$?7ff-kJlA6|6+SeI-uOrY(h3PfCj@v+2kjvuogNyB0$rlN~uh&*9xB<M`Nb3c?s7A_7Y_&okRH2jWb(UL5KPZen2eMIa+I7QHnX|&UAyQ`|=_Os;9o><CU<tRTP5X<|u8Z#<RgR9csr&?dcck}hgNgMI0vH0j{bF%HGrC8ymgj}`q#g-vO11RX)X>K1LVUwe!Gz?Yvwg*g-2K<EfjCI}BppXM?fGqPVwRTUe+Z+SWNvBZN1UjZ6`s_(iKW}T49A2l(i8RnKxjHFUqk0yukA4prVa`vq|>1`Wp^1-(W%d?j=Q-<b#<~q_UJQDP`*b}S7|iSQ&;M~vJ7S(6JqnrAW7?Y<^^q928}{8TguOVlTqFWC>!oPa^@|OATb^Ax_uW6N6oavW<F2P(VTNP!E%luD6-2u^{(Y}|7D;4AX7Y1t|5`9%#KVZEI(`i46}oU2KCX{U<&AQ5Hy_?rtB;~nePcoc3_><@(&@q#LtVuZA4*CSzj9LXi`D3EvxRp#~vo3Jx)~(xp+EN2m`jehev$Owa~S^#3KcGPO*S|Xw4<Vp@2*S^X4LLglbro{%y5^ME7SfL-z||(C%nuIj!6-wSRl6(8J>%P&L{Ta7~^Rklv&@jl<$>OSVuC&@(==EU8DMTXUo1R8KFO0{R0m1^}bUa5uAC6}tjJMg&ionjDL=ol~!ZP9Opklq2t3H$TM4XJUXGN9h<=L%{B~eXWC4YMBglHxmw=De{V%PS!(e!jWNCKN*M(%(6@+6D~MyAqe$yhaPzt#@D`eqQhOj5$kqrn!H5@&<KF}CMIKM18Q4u=GNy8=N~1Jh^{5&L`b5hmGnL?gDwJCTc9Ale(V0sCg5>7JuZ3GjfJ`h`pe;p*{v(Z>YFv4+4(c5*;}N)6m|r%#Rj;$qvJc_Wt1V*BMAiD2Y~R)^ne0zU*{FHW+uFp5E3+XmeXhAdnOEx9%U1eSbCuJbfNJQGJ)xQ5Qdp^aoC&LH0oE%`YzA(0TI#B8ZfwwjTXmDW2|YxIY`!q%s1nEH}e1-wo3`fw=$EwQmQh|H5}Q4@}W2FJ2R8Yz4=)!5V88J2b&iw=sMs`M8Fd?=6AZcxDJ9{f`O&~czhUchk%cE))aAceY`%U^Nh@dMtLT9s-mE&z+x~QZNu)~u6>oz#E(Cr8Ypg)Bzh)VKaTANA%Wud$XLRVr+1Ljalw3SjfzTP_HFGP$6yds>{b?H3WZ$zrS$JBwtbe;^z0s^qozH(pM~Hut1N~KQ4+&HV5=V2z;H~|us3oOGrF_zSp`)cczV`Lm1SeQ)61VZ=AW~#b<L_UP%+DxWgkhHM=}=*G{PPw3jYWQYx$kpZ+*9^?+`S^1-VFumrzSXTbfig%D5wrHTFdKs5WkMyF|F|KEUPTn=5-$cY~j=Fpe+Yo;T0rW!^)m<$+|5re<RpAHAW-LPz$&8()YdaBYr|8acUHA?F+gLyK${tFgG%M4LY7Mw;Grb=kQ8KmmH4ijV^`;-YLuH2;dT$Wg=~AE6Vzf=A4KzSk#|^rj;bdE~IFs-tvX>(<BNO{woxM|?V&d0D98ay_Hm$5o#NvwLqQe}K=aN4{;VK^w`YPQk~~x~wz+3^~Il48^jM4XZBaDNAd>i*T<U+S-1{|5Js)V>zDD|K;_GSez)6oH&0sQlFx-+MphKwq`qK+N&X$Bj@odcvuC}50`5KQq-P%)kSFoW_%~9hOd;!r1Bpuj&UiFMO4Fg%0A^4$MvXJwqD&Jci6SbP?*E@RRnO^B7{fX&4M2OiI=e)Mj_e4E6FAEwJ0h07s=E%+5!Y9#in*DA-ZhXyVzj&O{vE*?*oc7_X1=vzJb+vhqW_Y6V1G@V6c9v!=ZUWF|!#n&dv3?ln@vnXq)PQ;u^|lX`>2=7DZAZ->N}Bc9!zj7~|k6OnBv(9ad2o9i0}GEQUcJI0#+y<3k$&mBw?Y8J1%r&WaAX|HyohKLuSn;TnydZ88V?DMUR8q$-7C>7zSCJR}sNdK@Y@^E<>%bF@wP=1Zd@x6Ro0Vq!qP$w?QKwpj%224Zp-Lt~bOG$QE6uh0Da59ij}jYkWU(tC#$HaC%YSr$vMPRWkZjf~$Q@29<xwb@iOvJQj{U-Saa)LKKlF;hQ^@)8=e@OY|{U9wm~VWF_JRH3o~<H5eCW?r-+f#C5b@#l!eU?@hc8_6@9{=D;_3jTGAdU0~Y*4oaKoo%3toEe!GAUMChN?Qd(z$`eqt7DwRWv%arO@m3mK_g;2$q<(0dBraI)}+fu)D&pbubmB1D~90KGp@JTlmBW{X2X2$@+IrqT4*o*CVKW5(Yd&3+;Ox4Q`6knHp73X(ia~w`>V#b#ukIg2y=g@fid&FAlfP_Q-Hnousj^XIzo}Fvjd<EH57&=Nv_PkrhQojw#UVx@yK1SM&`Ld>=zEvw}UyK&?7!261XxzN$P5BJmw@6)+k)>w6I}Zgc9g`-EnP<qz;5Sid&R`d63aRzcD*Gli_{G;!N@%{V;BB5n(vfzT(rKEW5e?yz~4&$_fbxanmN~%6Vp}Lb$sy<zK91luAfyM-jFzAlx%4vNa>YfwM=nVn>Eau<lSvNi<4&<p=TAi2*eugJ~vxN#%(+?|th*2_pKoU_4clux)*k4^1UEL|~A_HEGd%_T$tNFb0P%AT4=R2T~x)w^=qQVoAa}5jTTCWpyVbl~+#Vr<TAMuv9C+bGb#|z~;+{_Gnw!R44>!z9Ctt4*kFOZ?V%lSJf3g<oMUnFrXvIFtR+N4tdtlfRS<bCJ|P^ZXUo*n#8Sa&>e|%WbGyet`j(UsKWI=A|;_QZnZRU+_Sxt;Ze|(i7nqUUu>AZ5kp!iB8It>&JwGRv0PUGG57{^)t96)C~!)FA&3ACBz$ke;~35A(6?f%OVq?XZ-M9IPuG=F-*m<Ln3PqmY|_2m^}Wa-WT|RFsog{886cayw9nbkF+mp4vYvV^z%y~wnpRH{xj>Ky`$YJl%LyqFZ5?k>?JV54bz!z(g0fRBxKXpwCSER>q<_BBqvvK31{k-_o51~XUNNsz0CH%+@`dq-4_okvpJ*A4SMF`*UgA*|I_6APSQTwwKR{HWF}$Kpgw1#TlE-0W&KNM>MGPUXlg8`v;!iOYYDKW^Ybh_S8edcV&prETyRw72K+vLeg^wlkC!wgcp+^ylCFD?ZhP>E~2J2jNE(usKryB-bq|PT)1$XfL+Dkl3nZj=&zNtEW5;NQ2@ZKfD&>vzOD%P0HD*)S{jFfk`C$R+Yprm1=w8P8roH8&zN)w=uEtN(~{^ZDnqlS3`t05z9C!yp)TXKjpo93SA1+Czk1Qhl=6F%}Vg@2=NkJyst>#gFlJ;LIog-7IJ)clMh-lL5p&{W|+=nhDQY8oz`0*7gw!cdz;Ua5S)wx2OFlI)>~7l(YvIKBTJdDoC85KB+|qhBDxxIWSecmUj$d+v5O-IUfO%4c<agD8{w$4$kJ2MId||8Hg)q`h@MV88pY`&-9t{bgwm65v=W5>J<H03ELQ7DE9gUQ)TL7c(XcHr|^AJ?QNQ#TJdv!@Ykc|CbD~1yuJ=(FsnRcU`*v#`UO^hwEK$RXUoTT9w+;k3rluf6u`ZRk41N6s9MWDAX@&h8!7;siksqUGWW{AKAFQr2D-p^nQXE0grq=dU1hD^sBF}0I|C|e<s$pS}|1MG)Du?HV$l)(XEI49p*ucuu$_{hvd(O7OadI{J3)FW%z((k79yd5orzry=T8(+ll#vF*6Qt0pK}*_j?ff_0c4c`+$^0C32GZtRHmY$5Ph}+R|ys747jI7Nm+n+Jn6KJ&nZs^D^m~*%UsDON=3ZUc2D1zWcfav?pkUf{ZF9a5TB*kxb;GfjJM@%OtkSv2YY0D08EmXo4Y#7)p7S8=qtBot4!gbQawEdKhq@OR*#mp1_xYGVM?0x~dia`E{`RP>u3$jzrz>PJRGEecj>#N9pUfXybm8Sbh!#XzbF8nynpUZTG~HbOso!XQ47~sj>}SJXbz5dzW;%;Tmwdv-x1zIXoo`5d)feF-6{wbR3|~XcFs1E0OoD9=s-nY+bbRiWNuO;YV>*HY!o#aVOMxf;v2+dYZUO!2q2NR3gF`6r_~Z#0sIyU!s~8Diux6r28e-%IrB!c72mf=zssrtO(bX<wp4S!nqAgcZ2;9P^bZTo%%x06weCHh%cGUJPb}T^;#|?v>bclW+*t0;Hj{@V;TX&Yo2P+m%6+9z5r!PZb#Lf`Y-KNqlvIj&S6h6)S|7<SLn-#z+yIs2L<$O$@C~F+5$FouA~<t2y3qrZkO|&RqZX|-AVzVj#{?}i)bb65cb^_3bR}2(NQk}nh3{jP>#>b#1Kk3cw}8~&k6QESgfo}=uOeueFRvC_kXzgAbetto%|2r@SVJA^Gk*uc~EaDg7oZX5B1t>(fFV}!|`}voG6n5P!li^2q8G6l%4uMYWpB}&NoG@`cTKJMVJjTz}r+4O^SwpXp=E`(wpq=0|oBuz9QlAcIdd}5z*6OL|B$u?tH7LVrGiyoPepxZ>LbE07dh3$^cZApT9Fi+NF;ZtEYldrROePa+<E-Rgv6vCesQ9mZEpALCY>EKkA{LyQ2u>5VHd$vNUryX|CA97&Gvc#Y=)<_QOc*hlC(vjQetxqhLM<tw_yvrsX3Ip|A0`>qknOxxDMms9?He>^N3#7dz*$e{PRlok#)AfyecZ*yMq>eTU?g*G#z9N-q=;bGVZjm?EsGa*di}a{dZE!f_UMQb5+_KmrbJp3H!al^zYU+A<W|lZ>n>6cmf0l#mXzT@Ykjo2Xvg9nX&Fq(DXc0;9sw8E6b9+WAt1dk*H3c~`Ye-AU(XTj4SK5zphOCbp0J6UmQv;yeP}Nd!S@Ao*D(i!euuDatYYC>g|71EAhI$*~Ef-9n5;`pGL4UB)sJrO6Eraf45Q33pa|<89v{`g1&-i}m48LEZph`X}(dT;qY{_0*EAW<sOjE;=iQJmx!w6mgw&NBehY#W|d@`1+C&^PtO(CPIh0o@Q_r9^llB(Gb9wCH;OWjf&$x>cykFLSTupp80436cKp?MG(kaY7sjUW38JmGJ_5>L+Z8_WEogDe8B=iQ^ySTQkus#&<YoV1>Nu=dyi6M&hM^M6lXs^&S0x)YJXZOkuj#^XDXeG%H|Vbe2BJ!&YpQ~`9@S{7AFBsAYVgsCRJ-pE#!U&tnn}_Pszy!eTjyj03-()$<Dj?jEXop)yOeJf#ekAZ^tGPcidnM0~q6$QEG~(OxOYS=U4Kx(MG@h59{QVgTc3mfj~aa6uZtY4l$4G#ZV;Q$<)ml>uBl208SNfV7-3TCo|1Q1a*0SmL7iE91O^HPV4@9pl=;PnVR)(q=ClMl8Zlg1P3}ExRoUIigh6+aSPJDmh`*xmO*8rP=Xz(nfst(G_aeSw=1Jzoa6>Ex~{k+$A}deI?;55tc^h<6@TvdxqLV6N1ljm|0O*$_ZWiNSY7#&!O0GbmJ{a`m8Z~?T<F=zG;ix~BSRT;M5rThooOP%m2|*qmjISubNmr;VYv-&TWqqB6KdcYB|6;7!&!)W<c0pBZ5pQsr6)XrVaO3HJw13y5ULe1J@64|u5yeJJ`L~us0o4q(4WZY8SsJbP+f@ZmWWyy;vLj2(v=X-=xP-deuUmCI;S6{vDvukb!uwuAdn{rXu3a?=<V;Ov~P^=2%AoGPGWl6uJ5)4VspN?Em|1w3%znLRXESG@X;ES<4=Q{^SH~oR}!X(K$lp(W-KxmImGp61~qx7L$iVjUD2h2#+tQZ3HLm9>qj<!BjzGa9BBTSd<hJeJ4o#5wI}2nhCJ;HUVNcXg#*K?#<rl<+*ApTN?<;zAQ(bop4aTPv_Hg+;756bGWj&<wQ8h;BoaA0g{dDoBT6&4>xXtHDX#-{MwReh<G>SMpzQ~OVa(A;m2yByAuih+BmCM)w9ujX<#ncj(JSPxb%VSd#kWfeUo@@@q+_o4;F($|eAOesHu_<sCAl?f%QJW@<#B?9H#^gEB+3+i?3>*{inQyNxgF58pg(r|znj#TvpyJYB148oiv?Z3C&Y*?St@$SSB>7wc=VQPxVQ`D%@KfY9WMCE465+^db0mkmuO*Nm^8(_#%O$$UZRejy^6Y{K0|Z&F^I-9n5k{z=79wM*-`Dz<?7pj+s&`>8VRG_0!1h(n$TBX5(uHWayYiiYmR+P6q_9?R2v~beH@+J%zDd7I-B<;rDUQrxOcPw4ys5~tQmhYCttpTTTBH))sg)xs{$LbCjx1u%b71&Fjn$8@(e^ukmuq)M;L2<#M60PQl3mQ=;6xT`4DAC8AaF?aztPEK{cvAJsY5^mY+86b5+#v8{z(n=50;2$U8ex716ciUi!Fw*$qp_jsM@p#vD55)M}CVmMVr|F8BhWeBj}acol|#_P3i@hR`qZyRg9(+XTq#Z{vajMO5;RS3<<xczqU^1#6+)z~!}lD2%U}0-k;BTnISw7{?rAkSJyX_#3dwtGO|vW+D3wP`@T9Bhr%IjFF{M#X5(*z?Ore+srkYkqX3*KX7D%i2>l$k|a+d=)xPx7w%N#NG+-W_ZdSj=3=lHd1CZxw>{%YT!0}4QonW)_OY}SAEn4Ye@Dov!t*xFY#`lii4?2$MA}fz$Pf1RLVH-~Jd{d6VD^1z&D_Qlt>!SDjZu@wv;Z0OU<&Q?455ZaT8*$|?co$yINYka<)Lt-$^lSQN6audjxXS2e%uFi%`J`^@$%Au@>8m5D&WLa-C&#r>W=yVN_hq>p)NKDHlQ^jR-QGv+sy>ow}MpR0<MBc3>%b-hwOmd&0eFs-$bxe0dqkR3?1lJVQ9?cks~#&s2oKX9HDsTL2KE?l8_)M2GOsBQ>a1+ZchMTsGK8nKa^v-d5Z-!l%{c!7{u~lmgQ~KuRsZ1%?OWmEqzpu5s{Kv9AQeC(6wy_kyB4AD1E-?_0YRk|NIT<D}KrHM2qPam*B9Gk&04O)u{yM^ts?B&(h)Bc`k(q3PNX7cY@W(ziwJb(pH=QLuRCLNvpxj7Yr_o5%anei<K%v%%hq9Tk?;?iZRPbJ|l92pYE}1Hnj%=40_R@9kzANODjTKTI|G)fozflJ~s_a9H_%0vgJp;X{<nDca}yV<DNNDDiZpGzH4<gFmVOYY@M?fBM|?#{_N@xQRVa=z!BMRO|5;AKB37}G)i;Kxm=AIq(yj7qGDf4io$p?zYE+aoqprk%pRaWv~(S)%xYB8Lg|AuC|m1n$yyKv-KNXOQBY*(5Palf_l$GdV_qgu=hR8=u_?+vCaR550A1E`cn~OTnfflM1`m5_#l^W}5AAYRjN%xp7k(gw4+xRMhDGyj)E*jf_<6$du#KSNDj-w>UV<e~Gs1%LOISvMqydy0fR$~oa36?RpIT{0V-*<qD&2#ukVwI*>#}lGjW##dLV|Qt`3r~%wI)8QJNU|_agB)I#IX9G%70wl^z_Pr=L>6RSQ!ObsSus(6Gz6q>xIt8B`aQQ#3W`qLx#2d7(?&;+Ry_?%;X}EyQ=}E@f)T$aAN>Y5mQ<atxokqgw+L$C9genXK9>`M-a^PTx&i`-Ej>9awN2CbBKh&_TYCxu+vZ|irEJ%16|KS?U_)_H}rF%8#0fk19~$nqR497$toV>;ALPG$@1cKvltS<1E^1?YedxW`NXWF+|rxBH0D{f(~X7+9opX~N##jzDxl6}+PUjWOd_8=El}DZ<FYbf&s!)65j_>y{MbWMQePM}8E%!Qhuz`|W*@~5m+wo^?R>@a?^|^V+vb==o*AnV%43vrjHRyQc}ViF6v-fCpaiHl)NKC=8fY=FO4sh>P*A3>Yx85)<F^Jwd}j<JX~bLYG3WQ?L^Gh5$VMS1gM67wm)It{iC*{BYd9!?3a)t_f-a$k9lIMZAvCMWT$U@!KZz#z>kQ8;E|<l=cnxXoBdXEEI|I2j>Y#He1*Z^5^N^Hrj|gbwAO<=I1_en<Zs>%tv!vI_0%EuGTXviIF(hskYb*(6ALc<+F!n@rNOW7r9j^wWOZMU>A?HY~@lh%IHfnqG9-fVi*Aq@fmepyF{d>=9X;2kx5xF9t(I?Am!?<Xs`D!Z_@l~mW%YH4#%HsZvUdj?dp;EDV+Ssn*#onHw(6M(Yzx9SEK!EOpP^vztX9sAOErINj@RqSv^p>{!CYM}72}4JXhD3FO3CF1i8XG@f0{_6lxL1n7B@*fn;t<2pS*jIl{Y_sCmwApm7frAmERGqi)2^}cjj~swTm(kb6TMfJ`inPGOOcbNXfo{Kdc^~V=J%xCjku>MO9s;r)y&uyEW*6{+=bapj)H8=kVrd=)wL`XRaLIOQU#;~0V=Ja7b(z`Ns0}*0LCjFE3_~Y5f5-92}ql`SlK(1%;ae%$d)Rm9pq}PQf~&h0Ym{g0X6x~tfW+&Gn#L*Dc#vvA=$$cefK1H)(KaqAzWZAGqRV%lIxC_PSY(%92v4{-^F7>cP(pstgVW8`^w%`%3V8k$6twbSZ6bhmM3nEGp~E<*-cYdG~+reA&U7ZJGmX_cjw%&H6jm_KF%y9bxW#bSNGg}s#iuLm-bxRolrYOavObkqJrKO74ewpKwHfDK6^Pt3Et2gg@#I|vmIuz`-rYeA+mCqMsiiaBxkZOoSsk)*Vt2buuAqw4Y7d1h@*rN2@$T-`xVPTVJ%*?0R*YopyJ}BAb@}i5n!-*-~j<ZWB`%jLI4a67%UW^I4<a5fzg455<F-$K3q6c01|aUgbXHlga9Ls4@!&xLI4krQqVf6ggPV;0l)+e5f>B-0B~UrMp&SOJ%AY<RA5*b3LQEy=8(heWEVJ4R4_!aplIMj2UTH&<HCjr24jMS2^JzSHds_xV8O7U#smtl1!I6?#4)1628s<99T*>caA;_RkU+x%ho>jwm==al@TehH89&HE8eLjq+_*^~fN?<$TEqnDVZd=gVM+@G91k2IGMF8679zlKXux0xi6eAprt$617VpF!y4=PChqBt!O>Of2At^Dt&u#MFoH4sOSI=1|SDsuIUow_Xr}z5Z+ElKREn+LHmW^1sa`Cj*s{3Yab1I2PB9@%*#G__ps50ZDtdM>k6Ml~EQRK`)Ymuu=QpZFC4seV|CCX=P%&KSehwRKJ_iJR<S?V>{iP1J@(-M2=8V%i#jONBY=2%x!dTOmUz`#V6*+dDdap~f&cIbxW%JkxErVo`!>L2M&zvqsKb0scOotRC^ZhB9hvkBLbq-s}Z_SB8Zcjk|G`c$W8u61$eESnllPc@}>T7Q+;mSM3x_n*#T)%jzriHY0&#>QG?C!Z>x&SS(elQaHKmY1DGq$`Pz<7*WwwIfc=N0Xte$RtMO*5@NPznM)@(Ui%A078h8JTEJ}TUjrAWYQ4LWvjfcnpZZzO+FOU?=%#;x#NY%UK8UH(XHe}^URT$?RvA;DysR7$vW!Y=hWtBdgtu+t9ZU|#w{Y*s2vibovZX%OGHFfbicXmRu7^+8RF12J07Xc7j=k^Jkf0Ep{ad4;vLZxf2%!LvfNn{BbKh{?%8KQUmZz2b9#->Pv>>By{6nUmnRyMp4^zGBc<Ptt~hkP)zBnYVqHB~6I84zBaP;ax0=qWZOy4P_nc3<qfKduGM(0iG%~9FTw<J&a^1g%CNQ9qy<Vl?r`gZmW3hbmF&1CdtNECriDzOWr+BVS<GFSr5}L7gvC^hLX|zrI=W1xPGh#|_*3XD{50fvZd6aUnHkPA5<r;PBXzZ~R&G_WK+uh=j!I=My{5QL$=H&mXrS}$l$w}oLJxvW&rOr%>r3oJ>TwHu$P=FvEEJ%aVBR4AS4~$kApAl|U&VzakzKv<H0*K>+lMPmwM1|v+O9m8-j~r%HfUua*ps>J#VgdQW2Ms7H<Zc^yyk;`JAN0diq7MX)qW}Xk7=R%G4+nVg;NgM?K~xk3qe4U+6ohO+!^Ee^gp@h}K>>{kB`!K}*pLB(@1pF2>rfnM!!5`F#E4ED6M}?Gltv|u5FsuiIN&&$!n-On7p*qYWr-1@oQ;XhkKmBJqtj$F+1!G3UCW9kj)Ynk6ESg!;BYc0SJV7DJ?ofB{7p!9_QBko*o)2dw(K`FRUM`JaMXkl`F%AT5nJi5X5Pw1MXUSBr|Z#O+^O1${kwR|=?Q&ebk)|_h9#Y%N)-u5Pr7D2xz}RtOm-sG7+J1FWbM$g=eym^jpvhPUPYagJxB3Gf6}=Ic{j3hQ$F`<s7jLWM?_}V-DcZs{<+mZ_m)&MowLuWBfflBx_+LEQY6WBoiLK2`z7{=W?K3!nqSqkO^cYUBykHWX8{BwLjf2V4#`3>iKJ&C#~kzyhYfmPw-jI~pjI(MMtFgXxDZ0DYj7tYk^+#X92>=Y;ZHUU*Pe|0Bf(p1^8eunNNzYC_f`#E#)Ptj)3iwsI7%1Ggd#e8F=M$YwxBBVaB=)>rlIZDb7qa#5oldx9=ob{`QN#{DDFUc2dl+p)IkMcq-u_ifaFt)alcY{bz0I0;LRW@{HQnU7_VX&@c+w;q&fjK7C(o`oj(x_j%&s)GL7VWBPhDvm6Xm>E~5pQZ-rZT6_%lTdLo)kv4j@*lUG6mqh7NGHgQT+sRvsC=Mvnn=M5<{xGFvt!h?$rV=~5SN*daT;za?TqBRPK!R#`(QvnkHsDEIA;dW8(#9u&Yx#I$^BuL+X22di<<=_9OE{c<^dOOGfWJLRCy9=Ep;ea#(pr~PMVP>PDu$5-Ae^4|~@$&6Hf9l%BRaS?!&cwEfdP6B8hCOV|gu-h7d4rfqns-AQE`Y4jhNkB|ue|yUIGo%3021bZynD!dZoiddiKyF*kZBWCu+=)T5{dHO=zPvOXKFaptsq_pDSS=uFxDDZVYn{v#U(B$oX2OB$QDTBER7(&_?jBH=wgI*!+pRY*i$YBj%4iq(Q;D*u+tqMv(r_f!2s*{_iA;|Tnp!&nKN2<IxkC1N!=5ojZ+6OXvYaC5Nz`EoGBM}*XrVNFz2>A?A)<cn5-o~$uj{KRi{i)OXm$*wyi<#NxVmEHm8y4-dgduggAXY_(YP3GD1atvsJdS41WGN<3ir73!IO03=KQ+C`^0zx|iOZGNg(p%l3&0r8!%=HjFJ_;<SP*!h)x(2En~g1PEt|89(W&=5a4kU3?bU)K*G{ID$IJy~NN<6i4W~m&h*R$k@GZ2c-P60f%h;6L7q5`NfYHQFd@B8~OU2RZlo5JMJ7!&p$W?*=M8c?wPEO=Q;OswNzrMFo)zx`7@#VK6F?@D~h5Zd718kz3>?M<xS&@fgJgp4izG{a~1fG@W4P*VE{3}<0xE0zW;-$zv18aG=E&)i<6++PKQ|G6Hj?&n7mkgb2L>QsRb&EK70J3bfQ+gHmyzDN5U=R{lG1=7(eEA<!CA&SbYhN2?UJRcSxSBBmiZgeFVpUl?5f`RVEb3?s}ae_xCcR=fi`4SnZ{S;V+!-noyT#3TQz%0;kRu-zQeyoVo)o)u>*OmSOG-Ide(cD@y`o;OZ`k#DTzf{wp1wHCNc2%A2Dyj#Wv4P5)dIjj2hYvf6E0XNj5_)}Mh7>2#$KNF%gKFm7D-pqtT^bMt=k3qZMSp+-4tGc40fu{A)40!-+2E5JdAm$j$~azI1m$ozRFeLQ+_`rDOp5_}roe*1}wo)6^t1sdx#bI_TRAiQjX+V8Dliw$1>W`QSrNh(?hT5<^iUTXhNFe8$cBKHM1q`(2#U+Rh)mRcb^)RZwHqNPDkmE6~?KPb#$-{?C$O+08J0XtZJESLDHP_-m5+22K`I)rwlt6wI4r{@sO%UU)7LA(jJwxbC&gz({ncfH53VD3bMy!)`^UM?VL7ey^q1<9@BY3m)lRriXC*_<3NLd9v$xM)IhZ<LRwxm$P&!q|ACH%{90uANm<_`dIj>ia7%^={J4MC|Odi~L_l6BOhlXi+t5w@`mvmFwGxF}@4bb>yKTCKRnUXQF1%yD`wLLQM3BFO1FPH*6dc3#g0Ut7(E#2u<*y{ymB6zzWMm6T-escqczn>_y~0d?D=?Q`OU2`w|zXrR>GKiKCD-$rdQ!0h>ZAO13aG=Fc<*yV(w}BbOsBsMyH5n>gOaQ9_SJ!YLnpS_C2{T-RdxJIRBKY{8a^ZZO{J)`QPC+6<5-v1THQ=?1Lms&y<<-pp|RlIL#u)cZ(Oo2k1KM>=|N=}rsrL=Ba96U3opAPZ8Mi@RJ<;1om`pISa>@LI)TMR<+zXMDu`VSFf;VZ_=#fY=1+P*bv!n7(ThA4srT!K~nO{>MU70G9g~Te@TtIsiJ5d%>c(vNv3nSTa+nz{gloFxb>>)dIvhMT~T*U?gm*`0DYFSdrE)9QehA%u@)rKJ{oL1R+*kPDn%y8;Q29j)``6NYm_;K7}}7m~cto0#m^TUr7YM<Lo6<H)Bg2UH!uBGxnbm$_eR{_yOzu0*1dI^|fTUX!=Df_T+6pzk#)wh_^U8D13LSO~lm$nfvpPk}xI_C!RfXd+jk7Y(xBOtIuC@i|+x3$TwI*!$~fEdm*2@!#DBg(F@AGAegFnu7Ozi7cvuKJy0?yTo+%Y;9O});ZLK%iQ4%RhIMk#dRVF;olwCi7@^<aaijs^4Fo7<g+ABc&#?=>IYL2o+JKkl9${3<$sfs(ggTmVQa;HLgj+m)YhO84(vJ)r!0zfaKJ#=!_q~{v<NY{|{#S)Nqlf5M2)D<Nq8P$NOfO8u<y?fbvBIgIyn?N8a1Pd%ob+CR-MjX!7uMZ$&m|}&*^Dp|Td`2aSo620Dpq3Kt<-Y55DAD?0?UIJZU)cP>l}XCvr@PS-}}OcM{6(;(<-;cmy_n0k25JmPIH;s-~FJ^W{Z;E02|`GidGT7ph+A7Uhk>7eCTzs|HX1Uip4T;Gb5O=@EtoMc?H@Qk0b!8=MvYPmCG|<eMa#In3HyBX;~IDj4nnkqpI>5Lp*6#SjGw-v+4z`8@{CLJyJ*;BNs*B7+~=4URQ@;GI^H^!S_&8)v2+mzs9Yb=Z!Dbo1b(Xq2V$TGo_-Dt@mu{E+iJ?x7O#AJS7m`3!TbmoB#6*+LqV|EE!g~r3GB#ehED+y}j_hj%nfB>T+x!RcyD>l$D`@F{4%U!BV0E9!Qh%w1S<vrJA#S7tSBIqBt)bmT?^jf<eT<K`gDrxv^A7N8o{Nu@rVav^lEsSo*s%#*F2Oy(h(UFYx~Y=ch~@*OU^`!P^qVfuk3z?JWYzf|c_=?dk~w76%F1YaP-<3le&iQ(-<myyXg*;Y(S_my<8B9d_%-?TuGoy76DOiqTrXq;*KiRy3`CcYx>ZY=2Z4cUuh!u7b;(b>?yj6Lvp~g<(cBw40hXS*4eLdbxG~@K0X4EU}Pan2^t7+*#_NN$FjtY^QPs8+9D+n{Lu^Zh37-kK;_>z=5)z+X+sFSPp=6jQ|_%Lg4iqAboimT<8ZLO~lRkMlsDUJ2<cI?LSG2Ee{e`b-gz_(b~P{k#&u%>b{Z4;Gam`DE&XMMsnzIu%i*iS)h+^v12GOegvfY)8ch)k^!c*g6(}-87dDG&;0S9ZgjK7k+YxXjz`6@WHiU2IhdAcG2AfuxvGAx%DD4GMU851r%X1yDX@XgC09ld6mNlpea`7pu7Vu)SK`RP>5YoLjbZT-&5PA%R9ei+ZBwEc{DfV{{25#tQE-!pA)~dzZ3Tgbw>_U}(?M1p!(MoiDpFlgvfJzR*p<bo&s1ZWtD7?aBvvF_wz#dDgYEA>N>AFv0RhUlg|rtLYh6hFX`a|CraC|gqxp(T{0aLR7^z`1q|;t5Oa}S$u6?!<G0-q=q1w>9p6~`MQFn8h<K8-w?%n`&hA-iE@r4fr-|S9w6=PsXtz>GJ#vw^%8&48d;oV-1zE*4>#&;~WHByK4HrTwZ`iGMUZulhoC(o8A8n<XqlH2lfD?HBr*6=_33f0@J(}Ry6?r$rr$p7tkd+Pm#whu=`(k-(4C-VMz<Fg3UR*-yb$sW#xjvw)=exas{2!DHRMjG^>X#5q+FTftw6<(0%y$i$^i2onv<mmNuHzM3`An;(1uOPoGPm>zc*pF!TD0B6OCMnlF*nUG|f@ix<3&*#E{g56}?z{79SdS&<0*@6ib?8SLg!P|`_mK8@Nr6V>M>nN6ptnWt=lmy^_es2`V`rNJ0YEQvFmP6j?2~?&8(iRam=gs|?6?xFgO0)&e9UnTqoI+FLm*VHm9KxTMow9$p<RT=O3YsmF7+XDKk)^$SqC~H5J;>*b69ua6hDFb8!F&xj;MKKzT$I`NuRzH(vjk#2=5eMEB6d5A*U+cvySmwAxeQ|qOV(2(SL;%EU;FA@CC-cV91y$%jC)`R~D@KOTY%E@7Y#B+^_(Tq>mg`#P1;${B>q;0yKfWk_(z3`W2R^R&iQ8X2!b?;w+-znGrtlx{yEX&_wMVvR~b1DxF6+FybYspaqjZ=Xrjic2;+uR%L^x>xKHLO<y89$WDORImm3Ye}mi*j$#f0l`#~#F0@9CFCmc)i^IF5hA4rAP?(Smy}I@8$5M^l7kK)QGuBA^&Tg4t)PX@1JX|;YdaaP+%{+n?mO5e)f#3pyc3<I?(px8&$B(WDxGsumWh#xtzp+^7U?==dcox|ImdH)~V!Kc;|E8<(7q9<|Ea~Po`y)KWFMKQNH2XO6({oDTWy3#0^&y2UZ$~cd>37O=+B|~X0g!jIsZF&$4<>n4>h5uGK;y#n3F7fz-KH~2Z*i9oq>5wnp0wils!Qi3v~nXBBB{>!_-?XWHf3<NWv1-r#a{^PK#JAtp#gzP#-mvVM6CU6o>NpCWt!wJuzQ~0|NQQ%y-)D;YIoR;-sAXa=!*Mu(9E5~Y3C~^H!m^=&m2qtqi$T?3ePZ1(dWth8tikO-zX&8M=m*Epw5-yuj;ps?r)EDwtc`KvpcanA|q0NGPAO$5(-ByJtAMwWgkB8*|h>6ZeSP2^&7RR9JZ!=!Q)LHZ5EWU58sE4JD8p9`1IH}pWz2OSn+=c=&b{ekqfr?oP@G3E!IDbBj7P|9-#OP_KR~TjMU4LVJRQ5iEHkz83;Lsc*i+u;?<4MNM(f6pcMB^?z`Zf(<sj7fTX5SSI61;XYFVj<ILaGI{AJ=l7}1D#yGedz@QHKA{r{Ep*FsUDqu~?KWS)?N^X@CBl8({Fr%sT>HSUasr;A=fI)YXa{um~ZU6%ryuhH5UBA*o1~@Xp!@J=3!?YDpkvd@XJfzwD+?}3kdOj3v!}Zn3p+UaIo;Mv|0q@TWSIunJLtTc^xj_))wiIA=O)$Zhs&!~sz@>NU1AhVW9!;eBD$DG9G?R&`Sx1(=KF`Knuaob=@Yh&mCE;b#;xI#{`qR+=pcP?3GloIV@89PMjXi9pf<c5N6EPO&6AKN-3J^c{s(GfVb{==oX};uNw)RfE^8x}FRe(;2D6_JKs7ET5<C~!3*|dWG_SMqnhq9iaG834|PEoP^-j*+KRyqIVbH301jxhtTm+)ds*jde7&|hcCTq3OAJqV(D+C=^mXVm|?U&d8s{k_NZalE_REOa_v%_Y8$<zEXR`2nT#!Z`cldLex#B$M!XpiEKhJ}E-mvn$eCj!K(r#~<u^`wu*V{S@G~59olHTl^1+$1S7t^9X`;*^Rf#?lov&cx)RZGCU<IiINfO22Ju`tq$`()U!w0)TYX1AE`$7JuG$xtIpfJTXk35FT?<5T$n9gZg*+`XZQA4gbHBq!)uU}jfK~o2V1@F^lT$=?rRQS)7HTbLG8?_b1!%$D(c?j1`GEoJO0yg`7P-e_?_$px*K~x1fKVgVr~b@BK+ZhnWUx&i~BEh(mD7MGrHHB`a_&fH)K0Zp6^0=XYB5@&-u^PNX6GPZfAIVTp<cMTh|b*vuSe*RSkZ5Bg<TBhWeY;iNy=yy$UHCvVdT4tDNgZ-~sYh@S$uMeoA^Jn}3hSA_9e%?w-p}=nn=^E-OqF8j%Bj^*54)Sok*gsy+iDqilnh_}|0tT(t6}QJ*AgWOY%ug;hMi;)l>2dCm|Ayw)Kr(0Wx$MJPoY5>WzkOb{e>A6ZA<ppfYSb|?O*KSF;Cq{=($9}qNf0$lzVfj?05>3IgHHbR-JX(~sGrkMxcTK_k3FHZkaZ12?UVpY%{pn~KL5j5j)VQWY%IHA8p3>Ux;>G_hS1mPCIPHjS@EN*7DC2&66!`z?omX1R9Wbmt$Kl-K|XFr6w`z;lC^*h)AMhaB{Deh6|P|#h5X4im?c7COR#lG57A9eI6a&_w%Aa?`a_(QQD)EHBXNG*V#b5sj+-jtMWfxWyXJ|Cr$=nOS-x&<@9mAAL2`I~_L;Fu_g7Nl+zNU0VqsKm}Y*<^pEZ1iraegLO={-0ZV1??gp&>8z+rybz^R~1aqK<()twiKwD!t^)wUWERb+Wd^+BR!uZU=q^RxR)Xa);xQgj=gWdU&e%5@tBkF`3r~>H9w-qM}7ny52ay4cCx)O0zJC#Gd6(^oE-HT*KplH+5zU2KKc>{P_9VP16*f<Y!8nK+4a<+8a*rj<rB7t1bif1{%XP|C|TJB<MP-)fQTysMXmB1XK24%%z6lPyK{&sgm`3v2y68Dc@z~4;h?Jp+G?)9+^0Y(6iXVkn~o;5CIn#}_q_;_;GzJ)ZHUstNFj!7pipZL>VT%8^c{T{W3sklKPNV+n?PDr+)k*7xG0k5dmZxSNMH#1a0-%A!XAEZ*RM7kNR7Rr&<d^~>u=*nU>`&@Nrg}3!tipQ{=F$L(f#1ioCe%S09Z@n7dd^E?vL}e<A%>Nlta2tDu`<@?D%=zAL`k^`1NKv$))jq_-Ci~Ur)Nvrm+sXYEu*39~-D|vx5n<40r-oD_Q`7p{p9W61j#A5eogv6T!oypN(Y7LO-EUCRww4F&+k10noTvM00;_f^I2K+%8R@`Yi$X$v`$N+V*d&O88m+@;B7`{Tnb-Xqb^KPI_sblxW|8yx4@*e|3rj@|d={U3&e|>C9XWjp{T-hbq|xUwvT@NNEY_Cl73rP%_Rv`?d=lf2H6ob%iFj5?kphu*S$Aw)K@>x(8fTIF~3e>Y&IvwEOjelAfmkec%M~S#>?)Y99ecg81U1S!u)htMo5RgfZAJ^i2Je)7{?=M9YOF5VFm>^w20?aN!q+h}*JFAQgd9ew%G(k|W7VY+{?lm?h*&ph8-uG)2o}WXBySM5ot6W8NThwK9TH5Z54p-efvXpgXYDjgg$L?)$a%t+y<Ucz)nrp$_(LWAXBBPt$tkwvl-QY>`81Feca*4<G%d>eLjv96$Duu9c3(T?E7BCmQqTB8N?aZL~6q)b|+60h<rjA_0;3#K6H*;zPOw4kE#iQ~{PaC@u%R8&i>{-Ga!=VENx(Utj4iaSlKH?BrDpWGXJkaLXVGJg+V6MSu%&wLy0g>Fs@zX=uvRn!HRk=SP<j{l^-6VMFNp3CpX_2rtWdNlw%-!)tH18Y*ZLa=iq9zLpr9ExZC1=uxK9(F$Nmk;nGYZDjQ20HWJ8oOfLozS-Hb$j&ULcr!EaP1&Ru&5aG=RiD)^0%FA_z+EU5gxOIK)9)v)0_Q-UGgmpo&HVLny-<`R!2}yTOfzd2D88pPNrYjm=LRACGpo;Oikcx-?OxVe13K*{KE!UKDowVA*n>&VjMB+f3B|=}RlQI-PxMC9?S^rpZB;@}L@FyUKpE0Fjt<EMVnD_)M4)?gc$r&)yPo^>WLhFnvC4qGQ^Nw3c5|rE@g9(JVG=WZ0Usk>%gN&Sb7A`&zO1NIWv^IFna8ZH)*IXUWE7LYD$KYuYk%}!n<S^9bRz2x#zD)Q|1@Sl!Lw4NWl(xGji3?pL3{luaJ+wun$1E$Cl6|^_HIJe1$rX4(*`90(9xkCZai1%H}j8TQ|0+3C_X<Du2Y*a9h<xanW?`nk`?p8;D&)>_N$HcVq-j-EMbLnJMp>gFrVVsOICu%oOaGaU1|FxZD*qlMuQH#i+YwBHu+qJx%E2^jAXKJ1<)vj8IP};`)lFA?S3uoYxf~aO17JmbnB=ODfQ-T#Ib};_Pvd9mes%3s@gO3le!k0%o+w|BfIhqp{@N%N8q0n-L(&8<VZ!jKL{ty2Lrg*x#gD<Ef(5qZ6;R6fj<uBo?NwpZN5CS6jZrnfTqt<^IIV=hhX(~t2fB3=n+H+`?eZHO+i~G1q&#B*%X{~VK+|!@TGKzO!s2JAV@ieSx#zYsS!r{8F3Vqy?7-i>Y5`bK2mAKJn<S0BAU4w-FN)L?1W6ZD?k{a$kTx><c~kwma1XfNFGe?@>SIg<*ACuCGf~qC0CBG((v~s3M+<~O4g?uGW|Gj89&h?7dEqOGlmdXqa+Be2_&DwK&PU3<rtlP>^)vs*#V8)#W&JWPag7$u7luh8zWpKJ#rVMT{O}#NU8>$&LdE24^Bv0lqnbfx*WlcucQ+;my<G+auO-n!*aULx#)Wk=*16W!}OEo3xL8fxo)9~waz0S1_XaeYXhp=8i0_4jq?nwjH8Xlb9HDaB(v+ACIgQYX=6NN77?Gi+7p*A&~0hK_A=3sLC|<n9CH7yUOW*arwSI&n^K^%gKKf5*tDQ16}m<cuS`}nOodu0GVf%A?*7u{fX$~ea0@H=3&NFmYaGYI$^YqDNf+<EU#TJ8zs7#wXJmKLE~$_M7VIGH5pOGl6hO2jM>&88^aNB1qAXm0wJq1lFJ8$)-aySmkh~TpVUplk8h0zeh#`jQbS8#_p`F4uA@EPCbD#$yJn1ymWIiB@K;(~|EB>%RMpL6wB$J7Ahw@Ye1xb|jxB3vY$R05pzc!XXgxV~at&p;An_7Hm7-2v}&W8#l{&a`kg=HiNz6+QkL_5VVA34R6e<3x(!~lZm^o&3Q1fB+Yin^atI^g6*jh6qvSZR}64lHWSlo3~raa1sLb!CWkl1^}hJBbbn4Wvt@!=M3BeSE-JAVu49!!WiPQ>1aq81pO=2tZ8JVM${7N1ZIA7c15+0Fr0q@m5fv6N}M&VZS7W%1xnU4{ddQ?@V4)B%0uoDjO+3OA-eb=d6O8FzxA6hLX&t3$$hf`uwOZN8nC|I0rDy#m0O4>cl&=Ac}QyH!ku23$KgnFZK)7^0oK`_grPfU75#fiQ%UTu@C3^UAL4{N|}<rl-$%*NPS?2`3NJtn*!egx&rT!&Yf7a7;!#q+26B$KFYu6e18za1S&rLZ<kL^_kNG+e@*9<9-&9*_mAb@CCce2Dd&q%Atm|KaX8<5k9sfR01!xwKWTSI>Lq;;;o|Gzr*aeT;KMn6qr`r*Y%z?&wT($8Wey`-cWyb12u8)2kno|?2Y0fB4Kvgs8sR`3DtUuG(0d&r%gK`B{+E*_{I}cMGb`&fe`KBQ*^ys04(W0ru?w$P@$jOyIV###MDYLT#Z+OR|MI=77Z+Sn!5qn=ak!s^nI7%#N*nI~{U2R^q|aeWM$Xh(>)Nz-TuHu1*m5xv?f5Y^g#TppZcV5Cil-0C_wxP20|)A`!G3Gai2aX((;ZS!C7Fs0;m4kD)=NdHo*X<S?C1!e$_FQeQO@W1xheU-%u$0W8Xsi7)X+q<Q`i6~4j51%hyw%!R2fK!0D(1{)cPg~T?I`=wqcYHAR5Gqfz|zm?6Sla_5P#l{pS(7y9RJladt;aO8Hd6NFUG$q2<!C>^77pIwf@%qKnKZA#M2d<@Ya?Qcm|ICiY5@dV6Qt5c=$f^PfI^v}ex`^%>{CJLS@4WZ9A>6}e%reE$m{e;D%53ej*~7e^|Cz<{tdhLjkJ(O^J%DPtiHsep-3g7XrbHbDcaKAdGaMM+0H(g|mj-m)o$T_+zg91><EN~uF>Hy9-SLCPhZ@*!k{QP@*X_`m%gtoHZq7E1}??}MEFm_F&RI*5vO5Dp|DpoRVZEy|WNI)$<^4t$@s!5{j}U2Cnr;Rj~J9cr>iBz6|Nta_ndOVxTkh%j>m_B;4~C-vymd-{C-Af)=WJAD80JwN~ekuN@NRQKC|7g2v0F}|=v?1ixl27<B8L>ZqJL)r|a0Td=okZc9tb#1T)gb$)Pkf3C4-NK?$n5`)S1{5$PCNy&d#^A%Bj(1M;SU4@SMAy}{nNCqO!7xv?na!q(ux55EPo?r%^Hf<SH4nG!Sv0P|7hE!NEZ4=C<=SkZs*+ghR;-##SS%h(YyVSY{0*}#Qx=P3MRj2XQQe?FNt2~vsi46a4T%O{xO!CFg|c|9)H0)fQ}=~~FCSixWHp)wZ|X*)Ia6&O&tB9qjMFfU#l=Ovz$#A>5gC#Q2OaD!ClL`5nFrPwS6nO1KD|p^hI6rI!aN?vHrK@Ay(Cwga5j=nv%oDYb}_cuaAY+&+cXEY`oluC;Yw4<VvKP{B=Pa-k@0EfPj^fown#vqig_%q4kWl8tPfO$V1S^pIt+jT0)_F_O*6|`CKiTtlBZ?zB@`{I=z77$=Q=jfhL_FI4`63D(<~xAu`sX+0s%yG$<SP?%ZM!4*cAf7F0fEuqlq)*jV-k|<4aRiWo#|q!46x}Qh3*0wRYOVRp5siTss&04gqv4CV@ptGbjKgGJwMc1i%<Ha1bBY24<*KmI4A?)>-z*vV~ArvRjvWiPl*X5p=m!RPgR@q`)#RQ=wM)Y_J=y*bPT_(Zj<=BEr%wZEL2kmX2EETEh)N0Q^8<i!Z30*c%cY7$D_=vic!q?`NqCFb!8(7G{I7YgNv&mUn_HDtJGd4vaa`#J=Y_K3ghzOdAz!K#_<lZyxQuURZw&S?2ywR1$R~bdZLPWQ=dNQ}2BP=NNs$_lRSoULp#K%g>)ulsz^NgDi@!4nFg6WYzN=>nNIiE4*4Ss8s-tU&mPz5w^lOp;Nk)!#7v+{!Sr;GDfB-Qy8h{_|LTGlkY)baJazXi*m|;?v%!-K2p@5>PJnN^r<*slu!2Thcr?tp=@upD^!gCEaCfp_!Cmt|DxnTkIyL#A`t_a?%eWa{HKq4hme0B+r{?*3h2PgWs=3o8U0?(h@9rL;aO;-NXNO2v6@{>6?#eLLh@WlS%rV$!QAvGa<b4p-e5G=%QGcfp^6HqqIT4!k%f`fOsuD(x*Jx}Hja+`s@ken3FVq7lDJBz<HRy=Ppj=?w-G)Gq$V3RZx1R;B29XKec2lH2~)??J{Dm(oMnC#Q$9&(p>dl&ifl!XZi=_xR~MKHhPJ|TPNS)EvR0HnVG~S(Rg8wM=~iWFbPcn#`SUKr3PZn7P04#HCk<O9O$|ZGLim7nCy`SfVY4<ZO14o)Bg=mh(|50aC~qXzrfxP5|JNYp(zNj-$zqWE)#yy0q<!*cQ7K#h#Gp59LQefC2$%AflBTc*q4ZEU)!shtj^)PIrYE9)hp=X`Y1l@yk)?C<Dp8+4Vk)^kY$>z#u3jHamq+$&H<c4Z9}jm=$s#gsXuMQ4FrG-5Y_LvPcVx@M-ozbYELKcIqgt6vy<ovYznWRxR*|b@q76iYfLIK6uC=*y^P9Xe&VXR^Oqa-sCzFAmkr6d+PorVo3;OhXliHM5Zdp5>iQ3_a;K%9myI+2422l;uU>Ibj>WK(Z)(&Q(R!FVe_+{2gn(~!gm~bu}_IO(V)c%~ol?!82Ry`TcK10gb49jBGl_<QN)CdeOMgr>E6jdoQ;9yuR56?t@DsRvJCYiBK3%!X0AB?<{Z7oT^_9l|Xahl0;nn=fKnx=y8Uz1D=U%R9TX1b<L#T_!{+^pfSumyGfG<IFpvaD<S<3qA4b%HAJxiUume6Z?L!fH#l-?xoqtDMHMqKng9_)@27dSGCUV!fFH<H^GnFc1~P(ZtK&*dcf$nXM`n)1Tfw9_LJ*xhkt5pzGSmCIjJ~>Z!Fet{oCqf&}KB=u2o5Sex1<LD{U*+Ip&L+FB_X3IPn@W`PnwAO#zU&L2v>R~~@_fOCKa46uMD@cs;$fCV_f5CCun+zB2Lr~sef!4}Z=o)6}SlW{&MbPG4&;b6xSFi+qFBXAGy_zxyQ%^=p#rwz0OkwPhuLSaLs9Owh=fc!{N9$YH)Im3en`QTIFLu{BI;HWCFiiN`ACyWjKARoMBpe&5Tds9m4!0<L;A)Pw>OA%mbR1VN7|L~~!KvD|z@J}*uDilRg=xoqH7l(s^c(2Xy+CesK=(m7=pii69T>(iMVn@be*?54)1Srq|q%H7>?C=Bgg@Ag9e+V8P0KtTQ0m>1=E_M8=J6?E`HH}p#8;MJCS~@}x+Z1z!H4I&qHahNlTo<++i7L>#lio|Hdt|%cyVKB#x6>b!a+8~wNOf|Ny4WTr=-Nb!Y{YSDBI}MT{H|dSjA0SF3ft>W4gzAwsj%ySAD)E9<8uvC&K<T8NXO(LAR5z1R0z##>L;KxwViTGD#EA!@So+Q0MzlR00vzBR8{3F%vBwV3^Q|Vcxr@cBSVR;kCoYo>xGCT=$<#L*3G77Bz#(-3e>#foH1us0+0xP55iG-<~RV9k&53DI>fY@D@%R=p`%7X8Jw`;YpiB>ZECDq&Wb1y2t5vre?Y5&nl^-yjX5pL_cek5=>!266E2{4v~N<8L+WYt-~U(vMXErdF-Qa;g8&pD01x^;>i1YN{n$?jCW0K}V+nsc{zxamF}Mw!zfK2=ctE1}Nu+q)c{CB>?WXAPr=<?3<thm!*{9Y=uj9y)BltW%xAjF(Y<HQ7-hr%mWoD-^Vbjos8gXYb8*N7t@liRIl@k{rud&9jz)fI83V^RwnNOS*%7TTDtQA?WOkJsXs{MSUF@z6!HFZ&wOS((S?b(k`-ilEslewyk>OO`o<G~mSxA2O@qT<|ddaYYa;Jc#ra6nvD75qAB+dZq=$zV30>hfq&gw!T$MK<zeAdIGysO0y#vJ%h$(?9?q9uUeS5`jD#CMgoenIH6_2oy|@1@%BBja4KCk&pz6C^J9+00Uuw05exkHr&0K97~>ue^~(Ao5P}=`Zc61p?(x>VT2<&pYj>%LBh2?DmweZO&yA#3;)=G%vofUEPl&zV*f@o`$|G_Wofq_Zm|sWURU$lpb3W^;l6S5@szMHpkoz8Jk<W+8+SXMC-Tt)KHPwojr(#P4NWG7&JKST&dcN2uo5wIl<ZT-J95SNWXKntZ25Ac{z(`m=;BFlSVqW7tvRRMg-my=Benrcs@m1pcx925ozamu3IT}Io$G)&V<Jx6+xmybo4VfK@)1k8T!-egr5Cku3|FbkU(sK|ii4@-U+$@I8=&20Z*&Y*s83BR_W%gN?lR#$fT+<mO*<VYc`a<lt>AJB+Lz314lxUhI@?qjbbI2|aqXQK`>1)MtW!%~nOcJU8LAdyiAoeiH8BfLjP77;;gfXMW|?z^Sp@=-kB4&Gf7tpFpRn|J0q3vR;B3i?pH06SU$?8L;DOb6W*=r<;!`{X<kuFmIj?INdwhUOmB8}W*V@>mYsXRYagT2y+ac%QQ}Q8+w-&gRdC2{bR&Lkd0#HvCo|{mY?(laj|5dp!qAN!MyG^CINKmiR-%9Z&^syMW8VRYhA|UcgHo1RiXmQM_52t&;m%dOYYF4t`Ab5zP<D_;cr|A_S>GS;4n+}AQ&5zn6SnL*{Ab-jkb&j-3IDG$y`QAhVqPqdhQs?>0yM`ZQ<!T@oqJx%jPeYlwKyjdLd=jrI>s>8(k@yxrLUoC^&*=rVJp5onkJ-`_1RUYC>NBvc%rdO6^vfXq*8nWzYt`m{h?)HGTn$3XB#vV>4xAb_c*g`^_ZW7<jWSn3>PYlR#1`(*{%xAqls2gYg^H)!D&ZtJnFK^^8Cay!?-}^S$B<`$^y>(>GBDRy(E^nH#yy>-bkSJ|QflTKsyS9>5?WDQK?GZ1{P5XT*WgVwWb`kQ{uei`!UR9!z9r5<Ja8vPGW^<aGtj)Hdz$ZI8@g8idZQF|K3qU;BcD+hNdiV1A4C02l2htzr`3{AYb>-pfrW{2XK{$vkKyi%CC|bZeOzHjl(NLgM4<05Nm)n&IyWOfX^s$+72D(G%oB+vBZq#7O85;TQP?`4)|vVhNnx_KLLUeJ-c*4YD~j}zhX5H9vf+_z(|?M!*;zq)%jAr8$yJ+K8@UioEN5M5Q0cxX9_21J1w?aBIw(HP%d0<D-;=cI*b+~ZlM;Jvk|d!OM_-;4{c5OUO*%yngk!Lr-6KlkFm1lFQF2q}cylbD24$g_(;!U8%<#j@SS+$O!&4PW8(OoW7%?{;Bn?AP%5B^3T4<Kw8}LZRkE8-}_~0s3XI7VxXNLNeQ)OVpDG1U<A>=Q-0O3lR!zHo{>g9Nhoh!lU$|F*O3DDAKO3gZ2o`{5N>f0pOLg^$Mk+Q_-_9ne7Cn-4MoAa>(aLzVBGa}KvS#1myuJ-J3YfYB)Nx(#j`fpn_JxJ}!%oM9uD*jv31G|Ah+X^+77J2~vp8Dn?1b*uEPERSDEk+~71tG8|NQqM&q=l>n41k?a92%0&q1RVUFOLK})BS&lA|*ZnObeIyJSmElYX9^!xkgAM=2HD@b2qCX5E=Re2Xr^H{4*ev0kHU1Rg4i}HuUtICeN06A5pZ5{=7JS!l2&x^6)TYY>^|nV1lF>vi-O7PWr~kx7?$=-8C152bbDID8{YsHJOeMpX<p7IDFMW`D?#3kOm<Ly;TBo-?cJ?8p^Q+@|iK>3hyW9K%+)@u$|qVKYI@;r;q@JVNvhtj-x~LrFtV@X{OO8v)k-BBU3jyVB+Uf6@n__SDr;w<Lw0rDX8#g=V~>1C+T*S*lPoNFpfH(IUGM`Hv51^RNC6LZz3f0InOq5ksFVxPQvt`bIs3T;({Fk)`IW>m{P8ri@^XHQjH?~Lw%T*ymJI^5tc*0dFM(8sC$+Oeb*s`@FiolSfQWuU0p(XG%-?exr4_-ADtdV!<1wfj-X>AT~ESnIZ~b6{baaU7ah5CHu;FZQ%Jt=*!^ns%t<}y>4Q0szdts|kuh9Xte`vYTaBSCNA<5JO1CSo6egIIr4>iv5H?_s`^FZhzM#Icl#up7DW{E8N}|%1$MRI#i*oU3pI(LYKPD_BYKUFkzLuGN2R03E>)KwF%D}>kH$T@vVG0u$j1A!6H9G&Pbce98cJIv(FK$?+gglo79Ei>QLi_Q2FAhhPF&<5l{SY}ItFN)dJ+I_Hh2a<4%m9?77&1_`TT%lsJ2H?6g;t#;Gr!-^i}}f;$?=sv-+?c;kwK|`Wy#FjaTay7JXC{=z+oq?X3fUqv?T0fG%ZJ-D2h3PxHmf~2Q9`3P;=GVn}4Z1@o2h)vjXQo%Tq+H6v&rR>(#SvX*CX_EUQLc57C{%wppeN4TE^J$LC1RaG~;Cq{43P-g>DsOg0Yn0@st0wwG;+8HID$7V||j=B@jH$-+$&>ba05u$&uUy&M(*a04~ku9AcX8MEnbPekh$7C|1oV$=*L9|3@C4`}8+=QaH&#27S^3alH!ra@CleTJbnj%_B!5f8X}$VPv%b0;H#Y}Zx?JcA-V^!4&7Efmv1ww?{oo?c_(?6X1CaM*U1XdsV5I5OQd-~vQwFJu!c@r>2kMCg_U)hR9xRXgwkH!LYlT;tKHoBnUI-W4)jU&-_a3$T|3u-f+O5{;~B-RdxTfR^IHT3Es3k>tmPt~5^}2#tnCJBt`OxB``{CI1q4LggMfP`D7`0k+Os?k(rOQOxdVzE>popB&yD5p=V3v2|xLJ7z#T0u}Ce;^&#)czjA!$FnLX`_`Hoq+yx~eMyxoIFE&+z!%G>Sz%dL!B>Qp=GY{?rNIz<L~~HNnfrlabYN06A9W};7!zx;iv<g3mG&qU{k3fEe*ivgs%I?I8ZK0JUbIC3!Xo|hV}<hFDZS<qW@s~c7aO_`zB|B699Jaoz!E%t=>vDg1mdM?P>xv97a_EdYn}7hHo#4EtjV}al@1w<#qlXFZ1rOr3_$>7)=SA%1e)uu=_6mE>hPycD8Mn=|9k^6-j+@&d4ucn@r~LgV|F@>LpgV4D;Jv=<bT;TZ|+yRPS=|{_1bixKreFFct=cXL~POy7}AZt%Wn_1k}i(34x%*jbP_lfnPJI*q;(&V^mjZDM1-f{;Z)Fb70o;0jF=#mHw``$0A`bu@Vww{Gx~HJ;h@m86f4cSK+Ua)#91qz-Z^*JT}@8idK$vykiS+)(B0pd&P5>ASQ1JJF~BVXK70$lPOs8CWjYa4vLQ}I0A=qq7Gz+f!eX!*0;@;=21OC-afF+>K4Bi&)g5e@Utk%8C}kralgi<CDfAWfJ2i|TV`sdzXG2ONoBRv4;d_ws<)<5+`}?So_k8q?2F&I2y?01}))^GbnZ1mu$w2y+qF?18kT*>o#80I{WU_A0&qc%OmDN#Dw>#7G2r1aBQO`ZZa2I<*tIF(sRVmJmFqfXPTo3XvKKxtVMJ~&I>^~2f9{}4UKm)S+G+|&xTZ&6};+>24Invs8ahemE8)){M<uGG5punTI|NI!|(&w?!!Uhf;B!?Mx1Gd~tT$?GU+mz>y_iLm)&I12AniGnKFnI2--daZ%c~H`kg{E?jVk`0mBjVjYl`0F^b(^3%Is0c0N*UXW!U)=i*tbR@5&#%M_Uw<HjWSq1;d820G*H~=Y^XsI`Z3tl+Y6KrY#osB4w4NWI8!@a&JxU0+rdM>!bh=Xh&n^cM**A+Ym6V8en{XJu|g0@eeX@LPd!m_&On6DW>(r_s?cr?np<npB}I&cJQ#^??b71&GZtP{NkwK-iH0Hz;?sr{_W~8P;p!&rVRPD9eP4>byu-Vd%UJoE1cmQW+pg3kKJ@YO{ML-zz!ZYG?3PTtIpz*Q=iFr-@t;rw|9c|_?!5;7Q)&>K88J-hx6<&5-Q)H6O%lue-;21qANO2Ppi_VaEB);*GYX0mfXseUMWKP%93qNxo@B)Lmac@^(g#N@%Go#@fj27MV4gC)^YM{WNWTpGfr;B54YMX~M#|?%=8!OwR@MgSK9bg?OK^q8PC)c2<Vl&sA(*J6*c{po+=Muz+e~(7B8(I!>M-9Jd7)ix^9@LO1H;}9><3bL6Z~`M&K#o1L}@z@y9@j{rXVhQZh;u`|5XD7OFDbSU}OBD5IivLj#BI+h4me6PC&w8tGk_<?#is&<k{kDp)P@7bYhQ|{V$@S9N(&{ZK;V9L_@o0WcLTC3DhX9T!!`bIAzO>?2Vx>1$gui857bBROJA<-0MP<RJ-}u!9{rSYN&uVOJkxV^Emx6`en$-`pC#1eC7OMW_{w@5_TTM@*<c6kjl^@IP`5?9MeaxvlJ1$g;)bwl=a!hGUPrScdL(pvw*9xD;-h|jviD(mH-j(On^}d&zP5xl<UsEla7PYI|=lqSc^Hv-R;Mi7YW|H!%yS2`bu+}U<YQ%(NUjXc~Da+3K~`n11MzEYDH<D$kHsUbp>B>ny!+PVofMb`Om5X?M;-*HEKPuHPWpIBUn-2$<QV_dpo<6G{vUJ%A|njJIjFdvr^FbkGM-e58jbnUKmN9vzsk6xTFysSEZAGM>~=F9s2V6o_crynx#`e6B|DCxl&$sw>T#qlf+TqLjdUis+1vr9icf7%K>lhxeh!qP3w<X+c>uZ)4M?LOzfDl{JZZMBsT2$Y!B>^ou^J3A+xR7uL+HQK46E|50xh>1^F=jQ3``{&?B>bdSLNVfO8lJ2euMoU!TaR2=(85rN>#<zg3V=w)y0%X2o+;Ql9HT`1*V7m*LL!LpsEij>8gk?t|6d!7>UU5=lA1`7|?)WTgBue4|khM_Pa%XeypQ(p3aTf$YJrjAWiDAM>=iGd}~jj}}lsP5M`xX-e1oAx}m*FoDtoVPXTq2@7uR%@|H#rEmk-GXi@y2~qVz;kkV1E8n>U;5K&W(#Kxif21DTbD0~9%S^isOpcxTC$)a~-q_3kl#QG1pV7d58Vj23NAWuYc_b4kA;um?wa(I#T6ZWW$<Ck)ER4-xz;=IBcSuqDafK!<@~)xH0OllD-T*->FkXVY35%fmK;L!seYpB%g-&(OpgS3Hfk7N&yTw*Lv0Jsu2IXe{QwP;(irXY~1|!VKY-^Cgyo{@i6UQ4JjyQ01{OvMZ6w<3tgC8QRfI555xfaL)5yCyR^*<SI4&7HSt9ZV}?H*oI$_K~4Rtv(cqW-JT51J>M+kVpuHz!Cv90IDX4AwYLyKk2Sj9;_boxT%#9(+PlL9HAX;@!#@OExq)-iO8fnf2l{|0+PVcpy$De}rTLY7v=tUKfbQ0gQGyjJ2LbA3m`FnG&LA0(I3)z$%tf(r{w_A%6#EPsIFrc_Z;6Vpof?l-+JK@oGliaPYC$3!fO*;_uf8pF$94M1XuRYJa~+SoeiL(0-PUKrFMg+Qc_^7Nh|uN?qv(1;;=5{J=d<JB2=kJ4+)#GnMnY|7K!~&%q4SD;eExe;n8g1?xbGdx(<7`U1&DX}yK|!MX$oXt#Gt=2(HKiVjlKp-LCZb-ep2fcCIf0;bLM{gTS1AK@OGK$F&9hhw1cBj;oZdTb|KK_$y^RWJhm4g~8RByL*Nn3T){bcY4_-jq_$LU_`FWC^2kjV(-tPKu1mYVSN$POF95c^g1<#^~XL%9UxuQe%wpB&v?F^Fp_DYFwglAd1^qX1LwLdsA3O<}QD4Z{5c|J9*bdGgYDNsw7-Yr|%E{h^(|bFsyj_tOhE^qsw-xYV6AA?ld}p{YF{g%B{=Z`Cz`4Mb3;=H}whnk3e?Fm*)Y?9RU>D`2(p=%FCn@^#`b@<p|P9P@#!kE2lU+9h(&0u%zgEJA^l{oHj4d)u|UL{Q>2}BKP~n^Zmq$Y%k7KJbFm<_(4M`Lj+@UI`upt`6Eoji_$T;u_pn_HlmBJtM&*zVO8;V!4+%KbA`B7aD`Tpn8k*+3Q3?Y2;L7+3$01Y$3w8-B`f1DB!&uGjWG?y7c>Du+6vF`z5l_K8XiiR+iUml*nmHhw<b=77*lya;}{G0V~EpHvUHFE%a-0=y!qaYnM(rweDAe&V3!iS*40qT&8VV5iKe9YRj$8MHLVJ<q3qHJx`;v_h1FiF;l$B<7G*giP=F-w#F;06T?9>ruUYmx{RT3R<mn;(%Ys@2b12i8Rwos#jSX>L?C#bgH*FTMg*aO5=dT3$JlD7`WgQMe!>cK^A6>2-nf=>Mk-F?>3=m4u>B3)RX~J>y>s<@Esqj<CyR-^tOWs7PF#Mh;&|7SB8Qbwl^-@zn=CA^cM3EN-0=MVEjRbhLy^(Ir1xRDF!4wxizT+tV?n&(ok<Bo{1*(Vzn*a4POF$ZLPn{<^x_3~A=2TT7--~is?|}_+WI&7G58uiL41k0?%gRtZBd?6mPD_?&Y9s6ErQ8CTn=Y{3By{H1kl_ut8=gR^Ki3K~Pl(Q_U*IVdaVMZ(%p$p=(@WJEVzcUuQy1$$rCZlIiRqw~CI$4xFcM@Zse@uF5>Xb=JO4o4rUDn+cqQSVc0#_!=D}@Sy_Jp~w)2aMi?Lkjes&Jf$O?q2lKy8~XiUfqohIy}^dX6^*2Ug#H-zr|+vB0$q6N(j>()lDphM}ZLQnWl{z<t!0Q~hQ7u$m@P=!BNpGx1#7ql)#v;_9(g~$cC<n}wwA<6TZ-O73rNIL!lKYt%Vq6Cit&{#LO3GU;dAB$H8Xgp}*=f~}@|9~dG1uQN^lW`uB@@_F{b42RG0cP87smbCKl=ptOzc1@!U{nkQnx-?xWMHAJIACiVcWMT<Eqc5B32(mYQtYAdtie`Li~yihP^Ee~-cy~I_qG6&CQ#4vkKW^WArjlqf&GN~LlzX0_bYc;BdPcGFvSdBaz}aUGH5BYdiin}I?>QkS*OhDGMfm2vR5~CvUIX}w9<}s6#Xp{t%sPh0;TliFmw%Rm`kF~Q^SOZCBHN4vb6=;RLg|2Y4}$j>iLOH;X;KTSK!2_FamyjsFpw_@I&mo)`?Bi&U>OCvJ7c1_>Vx*`%z;H^?yu535M3j(9OI|Ftv_(6H^k-N5{J41fW`B60Db*Czo=L?IW8$=4{x}!R^_kgeFT(C|bqql(n`_qhdOsD$1o^Pco=Uw*XYs$MzWM$~7z&(BHVUJ-3Gt4y8LwAoeo5;ajVZ+DiU=QG7t0O6t9I8@S)ll#KvuP9x|Ehk62TLGzL|iitHzVXm&T3hhJ}PXfM7$lIWvJC<G9V1;dc!|7P6fN^V*^cj;8*dJDjT7LO<nhd4DR=0r^LUa_~oYs7eU}(yH0-IrkV?yQD3xc=6bNe6(<eV1chZS#HM6<kYvIK605fwMh=%I2lMbL8v|N6l+h2(=Vq7d2xN9Sk2hx@yU(~on&(Ojy#d29%g%TAd!mj`SrP>zlTWGmqcI7E!z%fL~D1T}s5b}ou7s4if!peyRlbto89uJ0fE0*)BH?+&?Hvgdsy>mlF6*6$kvI+X!5*cvHKk>;L^Iz9UY{|O2I|DbmjX;^ezD{G>pH|g;8r=6<^GT6THcSgXswrBTuYbrX%dKJfum=tnDMpwt|u1HxWf$KWu_?GmT?}FQnZgjtaiFYPq5HrsYEJLy}6NM^!xdc3g+^k4+18NGrqahcl4-NH92*i$+xsWE=?#FW%C_mQ59CHC`4z~x^bR>^^=O}mU8XXkLu8vY;hj$F5yg5u?-}BdH{-0TTt{MqzaQ~?YXKiSd79E(T=UBKFtzbv@v*d%G0ZVIL%vC~wGgb~6i-lhJvkvmPzE*)UKszb_WrV2iXX0J|Z^FP(L{$~jlkvem5L)}e!c4`sG~sg=dl~OsvD7=v)6BnyF$9VSciUlL4C5brFwCSM8KFB3Z|hTl8gJ+1gL6cs*t2n0!#jH0Dq%nOs#!gxLE_Fpn|O1R7CV_{#_WuGh5UtafF%Gemn`nTJTl!7n??m{nOeI(HP_&D1axx9?Ih^hKV?%7noJGErRWhHl#E$hVt9kTX{iglUr+6{Q?^+10!_X+hr$%hT*qSF-#AYUI|851731a?E<GqljARE|7|Emq=H^a{uI?>1y<AF#yYJK&a?@JfCIjNOGZP&!hr+4h5EIe>y*rh`D-W+F?uL`>0#;Y#h=T{h=a-dISp<uJVh5z>;qwFqKBAjqr&Z2dpbZ}#=MSV<pKZwvI3%9hGVke5^$*3Gy6&-s74sEQ46i#ld2Cb{*zl0>BAnRHRKy3!3V$~JgnPl#TtDoo)+iZumpE@9$mzh&<de?1oSjUvA;-F@!m;Xt1XnGeLxlV4@KMLGdcHtcfA#Iza~8U9L7!5&z6eU%*j7g9_M4n58@VZ{II}*1ndJcX{F#W1c`TV}9>h=`GjB4vW)KwoF);utB-Uy8)75Xpe1n0D``=7KtRziBi`)UGa!ZyowHT12qR!e1+`Ixml2CGLDl)Aln@Do>FS{LOu$4HjgdUl}wu4nEu@fA^_j|NJ=3pX20dIZ%Do6<;yS%}dpe`2ie?G?FRaH2OPK+w`Vu^Lsu+z=`4KWc)qS(tgbJv$%8Hr9G*4Q}Kc9GkL20%wdWaetFgY?+z18Q~kMNls<Wdmwqu=!tYc&l_u^+aT>LE&5NM2BrAB;w9iJqJ+1-#%-_DX+&fN#hpEqaOw*Djud5d6y&x=|*<_*%LV<^C%Hpum}=rLJ!eoJOb(~m`BrG%kF^n41Xf1B)R}1W<;Y@c8oN&{qS%YMD<wLslEXo+St%CAP!dtmp(1cd&eR$zoB`(VCm|`%|_UNiv^}6@#4X!qx1f?Wc4#Y5&R;|gV07WfRM(fBQrC*IP)Y3_5wqZeGx$D!JgXH)=7I?b8`0(rVjg3W7KFE_N4@4#V%K>!oE;CMIUC}zVtYI==Q}`j~X-`UpIr4BrvZwe_z((PME{#O$Y++OBV_A6?3_hpHVK9ToZzjj@5^Vf}p5~wh1Y4Mh~luZMNU+HF(^nfTf=T&JDuB=ze8uwX3sC3=o1UrM!M8foC|DvVS!-nxV^O@rOh~T59rhVI06~p=CI2Rl$o9Sz41*ToNSs5l}Skn-nA`{lVevQz|7~f&i8%Q(TAJ=Tp*x#p`HW*Cc|A;L9*VwPz+>0n1hi&FALioKOlqmqq&aue#dMc;yI$wVAew!Xt5H!x+>L?QNv}Mb&DYatr9BJl158Fy96^3`0WxQm6yGWw+drpxP$XPdS<P3I{7u^^@qqF}x{UN(5nyIBta=30WJjtrjdQ%#%)>3={{?;&7)&*(Lz2_9IF?(q$e$e79a=M{YtfhxpQ!>7XWxrKoHj72-~A5hT>5_aIh<!Xh$Xtl!Co_aBT3<bw&1)S)DOCNLsU7>#){S>bQssPmORrWE0&z%re5Zl*}wIR}gS0&a*$)?L`&DOnvm<M^&z^>|_*%)@?=g1-By0Y(=CtV<(kf1|yBA9w6L&Mp5QDNUB32D(94w$WjW$qr`nf>qz}mt(lUf;AeWN<`XV!B-OvkP(FDyV1u`-5K@a)mr#Vwch_T))4if>hWMS?BUOL74{`0O5EI_k6mEVON<yY$2Bemv@yFIA>rM0HNbo&9W$MpP>C|#J}A=O-3${<CQDM0Y0*H)h7^6sBVgb1M?NMnAqSUXir{ynZ$ej#Xp$jLN{c5z!A2gc_-&pdyI6Bo6Z}@D&gzriH@V;e)&b$p%dDtdm|Y|PROoMRcYYDO_9!qio(J;wno&Oj`vo6O?mCZ9MHezY@7h&!)>x~C(3Zfj5|wza&rcb$U<<KN%z>N&q_ojC29X<wkRHcihXcZoY#km72E7X|2R$RISa!1L&lk?`>%qoKhjoqSqvsVb5q;xR$q`|8kcjR_fw0!l1izUDkIylgOe-jM)1&Jt!km_>TyWD}#2Ndyu5c9JdzEh5NaT)~8pwo1Z?l_5Oj$wMmU`bqeT2N4>z+mS*rKD%Ez{?xNmJJzS-w4x{tmg%kqS23^v90<Qws{a_SP-M+R3q`cIet8z;~JeZPK_^-CkiREgJ*;zT-AS33lWHwNG_-h&u=iBfBC_jMs2hgeKa1pbTc2pMS+ah?WvaKNsHEm)o?;+eRmzEB$)NQzSpVaZ(jDE1KHF&Ovf0OaFeih;AsiNcK(V>9!0+uC9@m<yi*I5D5+0pcpWk?~w@4rehC0YvNBQ7kWwvf{50TOuLd=9Ir`&Uk{VQQquJRVdaV-Mk<S*$_6Ih)dUnnG(Zwjf0dOMSCaENyCM}2dSx;d+d^<A*&k^-R2IS6-Dny>RMMcbkPKdFID>7UnA6oSg)?CeD+Tc`nFTjy{B0GfCr}UeZ~{OyzAT^zgyV|Irc*BK;G`MO3}Oel#OJg3Mnbdp?TRYdCLkm{-2|;9es*NfO1VJ-CrG<u!Ocnaex85fFsd~RzwH#BUL$JX@h=6kDP$a@xCqQnYsQ~7jRV3JdQ2~zgYQbOm5TCx;-xn{iySJgQcoNV<S_m?feaOkoVMa+z(0O0*a|^WTu>Z2vV{%5pbSZQ2z}4{?0aT&1>ngvt`AdW_0vP-{a<izZTa0h@eF)G?4Nv2sN*R6B!&hV<6*!ojvy%4c<Nm`TZISHy<FQ%rN4!ZR(w{H!eJ2H!J=QEcSF;UqEXAht8}xmBY};l6^<F?a(Q!~n1LGPvb6WE3u=EbPI16!kHeE+MYvQ;w1tsH;+S1^dM=T}yo??7P@&BNfT@u==1&IGop0xa9+aV9spUYEqM_EbMx=t=S0GTlISSJt!8ZI$ZWb)LvZHK*4FS!P6)CAh1eNH2?p6mezJe700BhI{H!8lE%W(6S_m`$89E~KKZ^$YxAh6X0Y&<lcP;d2^IScN9lRt@SfWb$%iY#-z5k`YKX;BTfmBn%lLH+!I?Ftg2#5YQ&Z;3_<bicrXTNcSjWfpwbCSCSh7Lh2BOvQxMkfJ|+;>xP=Z=M4dlpMAa5eFsTT%1VHYPS+Q#b@5~Rw9a=PDmh&6oq36yI5yhxc>;`@C;>ywk-A{%pk=x#Z#Z3Q3qM$4U3~9h7mu+*_k#}c87)?;i_oya=5UCCa-*8z?`%SWoZF?#nBliclW*G9%`LrUPhN)`G*j6mwYO;QWM_S)yyKzzb|@9KC*Q18bXz>5LQBad(1;pfM#?1)0(cfwJth+N69hJRvr$PB2=Im@B@`tA33^5rUGa%pbU!@J>eUA6x;aVO!ezW9NTZ+a;%6g02u}~k9E`jAIs-oRmij|#_mp<xkZ+!lX{g7AlvQmPwV=(xipNwf?t_DufA|wdnK$L7FtlJw1m&$Xn#e5zL>Mue!B5S6P)ZJ&pDyCY-qErekIZ?e5re98wef6`=h!!*|lk$1Zepy1XPNQs#oa~lqiR4W{7TMR44s|OUyC>O#+aC`AC)e)0jYcDtFA%KC-I)pzfuylzMRH%1A(8QHGoOrmI+xB?~3JbK*0OOIQ-K<euh#HeT35;$Cz7>!L;v{4#xw^CI?06VEDpH1r>C5RAkO7T9ukWtKLar}U-xA_h{m!IfeItD4M26nbs#Y9sk~DsW1#3kh>(H6K!oQ%TMv7QNP|d5w4#PC8#rF2Skp#Mmu|%Pt0rSaB|wV(NBE_6a2E;|534mi(NvcEj#|ge@!9GPf}#ov2I>Q*|uG9E7_538DuGws1ajS87tC!7gMO)^{aWeC$k%3Ju(tWSob29$(QvQt#c?11so}qfuv`O{oC-B9HJ&?3{PokaGy`60!Ra1fB5zx$+Zs$Tv2CXJonRo>$MTg^w|Jx>K|iq+;R{9q`@xmNBssmon{<)V=5~a&09<(ER@dqt@$!->>wB!gZDQ=eU=L$y`uU)$~|3szAUX=5GB_Y!<V9vTR5tQjfuBvBpR%w}2+RMt5>_G|7@$alhR;(?lJ)k+g;CSx81BWCfugz!<Hm79iUom6nbiWZ3g)G;=gBwrC2^C%so{!~fkCWpI+kI3D*VYIRx(IavCn!{4Hl2vzl|&a?8~C2%8>*GOnU1l71CkXgOtrNZiOK;6ASY_zLG%Z$?nn%36<v~OU{y@Tu{E}rKQ{S<%z#^x@n5z5@9h8=i?SN~O-<rnf2F86({QGv<~5h@-XT`<Y;JYaBxr(%)3nr+F}P9@i@T#!PYXzed25;UoyT4$`qpbKFB|1zNl10X^DGZcKttp4Z86N|>3WIpM~D4{yw6#&K>9l)l+PHXRTvlggQGO)_%0R2W{3Npwz`(jpZ828Kur2v%1K}Vb}&ZbVXWycPSOWg;{JPt_B8znbTc_<<AE$5W<sNhi&wiz_~C)Auz^5`<>B}YOmnIvlCh}?tJP~oO-mXzK!B!Oqt!Ai2bp1<ZYpHZRk@}eU^@MtHTtB>?n08-0jYNkjX0pD;Hux;fADMXIw8PffPDfcs(?=HIHoy-^D6g-QRVG6kM6}vOstp9&#yVaR~A&K;c91TolW;HZ@V`@#iW=(#RI~&9^7*C3b`S7@Mfyk2&czyD)Wf#I5#mNh*mE-~JDI^CU^l{KSY}0_Bh9a$>^Ip;J2^d-K(QKc`?Lm7|i5{zYYEDYEu^k8Y0zf1YeIb8s0V$H`0t3Fu*QV|ld(X_dxFVh8PZvn+3&NBBS)aNdq#Qo7l<K4<6${m`M-zkW7*|XOuiso!=~Dcrln+Ps=EQ1D{B7}#-6+*PYw+OBh|#TZIT6p+a~PM-i)1<-(B>mF9b&pZ*C{UV4u)G2AdA}lHTNN>?N|x`)$T}rz-QwC1elzw4M<>$Bw6C71H+4HVh-yxp*oH(A2Co&-JjdZ6<t4EB2r58Q}Rcpup}SKkFdehXUHE7RumQzdF4m>WO@<X#@<&?A_6J!Lg6^d(yyrnhg<p&ke}fcKJn7>8gf0>fVwJs28%p48jY^#nPE`<itxxwJ?1+#njx)bKix+Fe_VoU72w38W_c8dwMJ|tQ$EG}jO%mZLJU+=AO0`Y{gv!R28SqQs@3dcXLTK*zLy6=0n}x!0~{bvyzHBd_2yS%a~X1`EOFIjxIe*hcaONBE7kN|RxAn1)|-z1X&^TU9C5UWsSN0ONqzBL1!)7c?(zS}itySK@RcW-jq(}A6Xcna88iH5O33quGD?<K`;b=aULKihtMX(~fb;w%2O`EmoeJ(PVvD9r&nLDXIo#sKU7UUl&($E(Oh#pKpLCJQ9<lU$V|YmvJ@vg`iv&ZtXf~2_*068WkAGsYz#3d=;S(H|g!8hxg;!N^z%o&OgE<NwRmI)r(@+2gQr#N-gXEpNx(BBWxDvXqS{n3J8lMRd;<BXPh4-*k48ICe&N6j^Xt7=AT;E_qnCw)_QugHp3gWcXauv@^uGy|u!oDkTRX|={{xK~)y;q_8JzO5Xk0!^uBd0%_#94I}go<EsWyF0kF$RpX84)C&XVl9NQ0cReLu~_ecj?}<EPA6#49lqhOlcvWd$<hV#UcsY6#{mojzy0yvWvzmX~Zwxi4YF12vWmm4o4OS45va!Q7jzjURE1m2F?)ZAQbE{nYUC-$hT{y#)m%u88|IGdl@{RDZVL0sxuIJ*OvY3?SH`S(s1$|tZ{;n)>*kF>2c_jWa6{MPnUn995LrPi*yP(S|tG?(paEs(oBDC4V|)539{d6FosmB3tmBSOG{Msk9#F{hu!b+RwHot>BI!+lPw0X^fa7`)@B>`#gjAeEr4W<q~u2xo&$-z5uLxt;_kFKVTAxylNr9c4=RgTmqd9w=;aE4r#-*WP(%$uP;C}gGuOUm)AYFg`{{RHnsNT~U`?_WZYo+}<tGcKDY1}??1!Pek^0G5#H1LF&^unA4yez7DH@$^`F<lMh;_Dx^%e3{JNPvX)3B?YMv9RTGaeX@Uml^FM-|W}a)ySnu#-T>MRBp$LUq{gl&wj*dndt!(T?Lies>)bI^ULZqYhzjQQMNZ)CZc1+#t=t)4eW;+4e5EGkY{EUE!9{v7#|BTC}I`p<2jNA}g<YMZ?*JNyn(^&)J0LJ+rR{N4js=P`AizaB6sU-)*U`bYMfNOay*c9re4!$y1cGc+t&Ghl)$Ui{0e=TY|dic<vn*s|)gPPE-#KnRLe%H@j;J`_!xxIs84I(0dA*yuIwCi;pYykT6k*XWawaC{GeKVW@nmBeAJot>y~zJv|L1D+>$pC3NBrd4C3<2GrE->g$~V^tZb*Z<oJLmFi+RgHoMSgSW(>u^h_?gFL8gCC8-ow<n!kxCbCgpY}CUi`E+W$jqaX|CZQ{5g&f}JP!@kuALbL4NwBaKJX7xERthuGM=DLkbx;GPd5QmR#VJ2W*M+crzoRjuY`T|i`#^g&FfH8rfrT%@G?jinf>*fi3D?k^nIWjl{1Iz{9ixnElaV7c|tSk796la948g&pqZW92V|#Vf<Q%65i|*B`AL7|(vO3v5h=Ez!MNbI)H@0WsQ{Z4*IdI}%$69odQHUtpu#bTqy!ku4pzu;w?f>Nz2qv2Js{<5=89T@#LZZ}A%9DWM@6ke^;JibQ?n%M9${80#kcz)rERsQzeqqvtpv!9M4M3*#kL6AC8?9+n|4Hv_<$lOSk2WDAqJN){c_OY^5u;C9lCcmW^;6_lwqyn>SNd25aAwX)GUqmYYV*uKu!gJ+I^;)okNly&`zm}jl&19pnjOXx;(<l6uKaMbyi`W0`x-kSO4c#uZrRz9f?I#7b?sg_8WypsR-8VRrjp_E<pQeFgGvuVRePRli@G$%DV4YQ9u{f@jjr4{*=T<Wc8pLo@;M?(G)fX$CYPn!)fb<v^l_^;d~2tp>BoU)ZE={b>+3zt)QHDR6Bk~==MwTqH=sKec6;YA?r^+vB6KRXhNL>B93mm$E;2-m76Qcsn3S-S4lY)kS9o|lLPgIU>pF3Mei+zxKRg$9Nxh_?Vi<1#9Kr%uz%<a_0KbfGYI?DV0%ekt`xS&;>GshCu!P<=6|omeE!qmOM(A{V@XK%(J~^*L!l6Z9#9ywVguj|Sd=s?zZ_OP<a^5`T^XTO0XeXae%$X_>iAzfK)Ak%COZvThf9o=T}Xu0$7KY_Se0@dz)f;i#uXi8iWxo-u+G*b1%waWsh)Kgp14uvtc~r25Y~B(yw?~DMvPVVNsi&L9K9W<^i))19xCeL`lBh+Lh<dY>uYydT$F|=3#WKi6{&b_eJ=oGYN>q@+E$)h_8d{NtKA74)y{?>63|FBLLrJC6u4(T3%|F4?5e*g%UMh8)9e+<SHFhQ)s2%q)|`3O5i>p2qDiz|000ar;vf8e+EzTLM~~j~=Z$<z$x9?^RiJ|IbJqr^|1bjYPPz|RIhT!<KBV-yBV7_<9=BAT+|2sXzUv$4dPS5_%Wjk?2ngZOKRiz7OVHTCe7IjgchF-U!XUqXJ74qt8~QW!>cUS3Yh@q$HowSQunY%z38e#(7$aQEnACa+K`F$KQjh9}n9S3zSZsGn7;V!h4wQLgCBlsPSg1|*P!oa{?f<nr;Jf94?xpm4kgb9{u~60n5)dYZ-rWBr)m@hracz%3q6k5yWyuozsQ=r{y$()~{Ltm@ETo$Q5<!Hu(O9H8?3znULxST@ZyL&l*(R!XBAUcNN=z;05VheCY~xphhNy9lUKz-T_Ijn2YMayKByftEm%!FsPovB*Ko1uMLKfBadkz0Js53Z2DaXWts0qX%0f@4H9ecsMzngHC=fc&stnN}X>b*YQ%R&)s(1LO_gGkJD>WKzjWj5x#*7oBe828PI*hWuL`FLJYH|z5{^#^jS_)~7Ii4`MSUHKebC6rzADk=6lL`Iq#*ugHB^iDOf%giO6++qtrxsqI-)k?^GRZfbh<mpn)pG_KLPhvP;xR%&aY7bZ96zWWRz4MWAlMbE<)+wm>Dkf|8I~;G_t`W?e8XzCY5D{BZ9sx+&4S&O)8@Du}0XNW`-xc|ar~8k`;20)qme}y@2Z7dhOJ`-+j~-E`5gwx-?iQV!FClT<IsJ^q`ZJNB<`m{vXn&>b3k|twRVA}jX-t)fe>3T3eO#{=s}MQEe)ru{(d}%T?k)~<w2iT0cja+b|6@2w1XSq8FZ|mUqg8jSP|Yru=Q%A+#5GS*+;go}p3?5@wiv-Bf0APIIwXf;h6LK>(JG=OH9m77X}R{aV~(I{v{jZg4zCGPFJS))qXT-mrKWlO?;Yl>QM3f<23!c3Wpy_^3cs`*q)^aa8vFA(IeujguIB8~5DXb9*y7aXmXC&z_!}jBfXZ1cPMfgpxkteax7O6a*1ul%H{}D>{ljz2NdP^bm`|`stZOVLp3?gwDmU&q>X{YwnmfTs4x`4!fXG^}D)RKCZ^vtZfFfn3TUXvqt+QTag55<e-eVi8&i(Ku_Vz~@ZEiTD1ap_zNN|N$?WS=k3O{Qb^eoMHyMt=^=zC6xrl$<5X^6^wC53ywNz_>xbTS1uy+U`&+GH~JQfVX&Juc~2Hpz*1#x8^Rp|e-%AN9h2bV?N+p|jtx(@j|G)Ie)`tiinlO3glu73<vkROXPY+A!f5eP>idzXd&9^6B_i4LaR&pJ_x2?~8$^^1aqU?fM4_RZbZc$A`6iD*cC>ILb*!IJ<Q38}~Mnj3#}+p8=hOWo&yezDTHIzg`nXTH%%F3q2eK@>KtH;rtqwq-UDbyX<3;AoHhEr(-{Gaw~MyLxih|6%&9QEL%byeffM$TSnDX2a&@oaua*hxmIEIONhzAE}EantUQ-9k)wjb5+_+EpTNp1_%*A>cSnHFuqCJyC3@c?6*u(_I$U@l7ph3Fwt48JV;)k2Vq|m2;Q`|*E#&+Uj{n_POQ9dI+GSEYfzv{c&;MIJ3W<M%LI;*~CX1)sK;C7VUNjOnewgOXBgASDMI*0cFHb?fiJj^K&xj7@q?poDwFo%qI07271Sx?cjgMjFd#sS?5f2??HW0dS+hPihBNZxj5fFKjk=f*WqJirrXVgTBDiKP`-F1y1+yzlmivps8nLIr%BjE$V1GK0xhGRpH(k98BS{k>$^j}XjT_8c;A}^a8U!pBd0^r0tzSMTu<T(}%?xX$xzACFI%19rxy;xa0ef55if@nV6z}zOgN7A@f4+Nq9Yc#nzYbB!lx4{R1GshuVGud1gjAcJIaeGb7{hA1=Cn>C(H<2|kwl=pg=G26WgyV~_BDBsdL#I*VLWrAoilt~0UQVMVg+)FwL_F!|mz(UsM~hL!pgN?Xc#si4#{#q@5>A21LHm%q1N4{Hj;}*bp~Q=xY~E4@^+3z{xUSEVzW~4At*<kee{$%pkYSQgo}W)r%0McGD{_sQW{v<S$*E3zXsO%)H=c&EUOGyYWny7R%i{c{VIQ0Xw)9C=1~oiN5ka$8+9WP$``&`bd*{^o+on*Z!g)~lUZ&);e0YG3TBQq4a;WlmU=vw%iY#3;w@ANGmGdb<ocAw{s^f!?c*rVM&|dK{Wqjh1jCG<HM_dNVy|6DrlkvsjP)YTk|AH9rLW(r=lV%!p=d7dyW%r03esw(4JJR4tHj8o=#%Wcg`*CiE6B#Plijw2_RS_w`?Q3=`FOE%=1r}BLsy*BG0;lL8_)KxlTKayp;$mPyIZ><pn@?fuA6cN#vHj{U%*;~I>=?z35A0AyvOog^(>et$N?uULk`6tXae{}=#E^~I-o}rW`%!4<B<a*h&yOD$m$xkmgQR#X^+V}z55Lhs37zz|nBP*N7=2j0qZJXH_M@CJLTZPyUAGAUWJtiSWEK4=`fTE5&bqkn$K`cDX<9lRU4*KmMwbP%(>2;&$tCo)Bs(smU*6f3#(kdXW>C*lx>8{h1o&hx?Il9YJK+bx<0EM234lV7f!{^v4QFSjp8!gC2l%mKVE>#Q$3@fMIX)Aoq}a2p+cxgshC)a^OSB+}*)i=Zr`4&M$gLoOVSlCHv9F-vWaY8X3^ebMziJ<%yiYC7OJSz#xsy=`^h3)-M~z&ymH|N%K@23gv1)ly78_%*@#M}PvuSTEeATzSv_b>yc!OEIB9cbIq$}`{=6~M3YT?mkj~A#hPMeTr(NHevs8g6=_U>T}Jby~PYid^DOuQk{47AQ<A&G@iT;2E)S^wZ*Xlc7hS#8_h3N3-fB;?I|bb3N~5O19S!bf7sfSEox27nYXlDH;jTY2MV&(WqOFKta-QK{pRG^w-fo+!bXckELbHoai3Qa2^SL>bu8HXaQgNmU9*_MD)O`-4na89j1jF28PT3HOSg1%JX8n2;qX6<I2ux*cs??U$MXGYQV(^NSZlDIV-wPJAVX&koNiG4pirj4`+|!muc(^_7918nAX<vZE1bYvJ-sk^FH)43L61jfo)zfqaja3mM|AZz^ZrVaQ(d_&8x=3%CyWnyMcw$MNww!o7x2u)jW%uTG=v?XSp6V3$hh(WJh#7#?VnlXk`&CugjRB!{Nv9h8W+8y>lPaFSt;{Y3vkQ|-!C*mo-1O<#I+^0l?5s$_MBWVA|(Nhh}tT2XU2<ON}2MX80-4t|P&Na%Cb@dD+LC~#mZ_0PfeJF;qyvKV^S%1>G3?elHyn8j7eZ|{gb?$>4qU`)>jV@ghb-EsUNCgN0Ux}?#^<<rUSt5RtwOmu;#UrG<QW5EHD<e~#lMIzhd-0+ZC8My*boR<G%+urJYcA+;s0w7Wbw@%FXsUxY0-WWC%5oU4cX1h1KgcM#Xh<h3JT?RHi{3>R*hzHz#_K$d%mI=wkI4Bwa3qQb>+j0P{*cG9PGAIDu_?HRArKRB#zWSpbil})06WMcx8+sQwWt%-pk|c<&yzTDDM~{))FFf`v6QtW9270Q#6w^JoWWx_nv*R8qD9c&rSkv0$HDIws@a4ZaoOwA`T9JwDVPQ64GfgAY_MH;-goy61L4iW2p3#+}eA>8o4>5Z+YBgc73OqBTO^;syqc*A}7*+v|rnYu=sAoUHusF8S|BYxyj{HX}02_N4PXCWo`}B&QUa&paN)9#3ZSRcS;GAoLZpW}ISi~tPsjo2(uo4;jfrN%ikRt^;6B)a=5~jcyyO@V;@oq*4$%yC=1CE~Z=&ZQqM1m70U9uvJ=xgL3<bRxv#=r-HSGD&^gW{{XP^Qw0iWT=x?06gB^mv;cI3Lyb@Z@dsUXBB_>Md`>95E~th;iKVA$TU?1|SHwJbjgTARE<A#g1GNOS&H_FZwK72$4{1N`-oyQ2sPuq{7ZKjql;#wDHY%G#>VUJj+Y>5jA!7lMkA<Y7!?F8K}%;yo~AX<N_#M??@eBFn%D9#jz=O#-%WFlSI~$oT*LzB{SQHFiu1GRRjr%*^a=W+@`%R^ILUR0ElWm*t~EM_gS#Aur*y`OqADkM8d7-fj^qvg!a=EH@ga*f)y)NG(QjJX1Sv_B8^SPCmYu)N!`N+oSST9UuC>>Q}LynEVWi+LICstW=Gu{r&X0j2bd33xd7KJn2g0Z5X&ws>0|wuG~|ew;ff)s2d8lpK8!$QtTGiCY&xX7E=8IO!qF-^Iml=%`<Fb2K3nTfoEGeP_kQ(~7QPicNQtHCtc~O)FLzi3F*Qo_5-rZT(*U{XBpdjr&5f~lRpV#Ys!vmHiRAAHLxpK6V!$Vn$R(7gFwvJVKe_CEASw<SOohpKHUp9-VQjOCt0sb4(tT<gaNs)alqDihERUXr0Re%kdMHvPq8L#KxAoqAtu=pfD}Y<36|;6Y+yaci%0<i{eIj<>LL!-}cD~xm{;RADy`i3l%BBl38H@<<*@UY=xW}bd5+He2_Xsu2P^>cK%nvvz2yiAFDWvyct4;|?CK39%HILT+A}ed})2&aLd<hTe#8X(KXT1p9i1KJAr9UJEMj&8lH0`I<&tOUZ;h!;5=mbpKAAp@{Ctv{!qeS1X$tMy60{4=TP74me2y=tPLpwi4&FU&d@Mw4`cnG|(>!EWk@@DPP9}R12Yfk`fiG<N+upknqL@wfWm<PLu7`M6vPrd>O^y4(@1AaHB>mZcA>;X#{NiVoe9QzIcEQt@ogm4&aF9gw-O}TEW)MK!BwM_0p;of;V``xI4E7D!QntO#1W`BMrTmmA~7XlabGm%w1pDH1)BeZ>l=%@qzh4EDLagPfG(;5+4Px^i42npyY!1RTpt=SznyH1jxd_*tCoT7<ovEf#G7@0rQybL4{e8^A=#@1a#qT#Fbe+$jX8hXz<@skY8Zm-743zxV*H}$`V(;}h3|Iuypb-cyif{+9ekBurYEm`DZX&KKRxvMA=tLM<kcZ``-pk<HcG{SD9Y|afj0zVkUAoex^?jhl^M|-I1(0C46;<S_ZSRs*$A_0WDy$Fr*W0r?$r0AR~i@jq=DOaaRAt#psv91%w;lUv!nfl45pxW$jaM@-hAJ?X*#8K*W97m$-bq4GePwqiPS9`G#mF*VRXV#Hn;{|j235LX_mK4VcFNA5x6T(ab{1zAwW9OdQqA4t|YpcVZ<?Q^pq`nq)!s_ugk8sM@Fv$YwUdxTM{2BpEUd_gufGQELPXxvsO%?fk5osQ7yQuL%!$82UGKF8`gzEhNO3KPUxM+i{*er*fGt{PP237PG$_fX)=i;2xgq2RZAV!6SY0E2qhGxPaW-jv0>kbz!<B%8)K@8zd_dn2q$?IUzn9FJLUAVKb^N)#uQMhoRPx^aWjlrb!Q_bzGV~L-^@Pxm4!#J|9o4I}0nrqoT*)RS998H*paNrG87!q3wx;ATNVQ^MbL&ce^rELkFG#%~k;(FMcOFpu}7w_4%_O<L^Lt^^z$JJ?Kcv0ud1uPcC5-#sOZDqveUe;YDd}d-;W{M#(Z1Q>yq3#&m1a4gh{-cCAl@0H_W%-{e<A#ajSV)B<p?O-J%73hs&LOus^%X+~B(m`~8kq2xU#?r^?I;i_dV9=zvhXw^k{q@&iQy<LSKdjk$aiQmgUNRgR}w0zk_fFz@>x7DH}45kiDpX4><{ux7{^z#X?g(`3~;cFpSUqig;A|)MhS*c%4%5cLI;emBrJCVS;%$9T*NB4S!4aeL-rEn4VWuJwhJebE1UvmmfjIy1JmwB0RFnGGwStI0olmj+Uc~O@CzL`Sl&#SozeU-wsIWb^q-r&Q~$X(Y^MFqO|tKHgvsGb`3swc8l&E;fof{a<XxN0v>y&y7mrW95j!J`&v$JvSAFP5NVaY8x4l87>$}uAU@Eg`F7HKxeN`S3S<a{b^c#B8P6YNHI;E7%`juM#eb1Bz@kn|q{a_a!r7ha4b;B7e(e^Qx<l-^JBCyVXLO0p{zp~YNvq=|c$9gA~as{xp3`H2-*kvug7Dl!Fg|&}dk;rr!g9C1t#j^YW#wi-$_<l-YX`{UIx@-9cNySQl7_FiOw}XI_=)8ityC~5(s}KdiaY*>t(ydnz68{}M(xX{*%526Ocs<(IB&0z-NKgdLs?RtRvL^_hE3r9k5P1$+DFDVL4T%M*!0xeafC0e8MBsDk-WeJ&60q@3<V&p<nI%7+A=lRS5BxfcLAyZ_5q$vWTCJ|m32v!uf%0uP%Vho>5*(@3@u6s-<n7uCoqv4c*UY1bM7!RFteTE1w}fc=3I~XcTA)+)`9_qPLczmv|EvKMaS&fHe2bG_%7{Hc-h`03+|Kl5LfQ57`heoZFh%(K+nT%&`n|q$8kgj~{-eQci90Tg(>0wKb>{p(6N@Ph2Dgh^eZ;+=iDvBZT>4r+`I>=>c73M-9$8KuAV?jr(?!k5IfOczjUCqen~)7<w*}?cJ9Gdwjs2YVFyi#m8H`KCbN5A!%?A$=lw^;ofoT4uK()8t8=yw{3y|y)*|;imkxLC3SSfiHu)MuEx=0F{lrgRT2Ci-R(us+zriLc^@B4uZ!O}{elITLifzqdY=D8QerXYHZX#H0(#=<Dz$;1CgbuS&N!g3@%px(dWR3DU(u?Y*a#Wc}LVs^Mgjbxc-!VDJjaRLOuw|0O6Tkr++-kTo-<eV@3OvgaxMWd0)P_V*HsS2hCi$E)p79qM-ERfQIV&}Ue!QlX&WuX4K5~CCn`$Yutb$IxdFc42|mL4du_IgZ!1_d3$LwfYy^c_CmdGfuPD`{7U**QygVX^W&qDs8zt-Dodf(u(rJIto>;|#mrqn7q|;Ce1oq@Vt-OXVYvNtnuliv_#_f)Fu)l=bq83{bW96v$UTXqcWV*5+NHu%~!+*eK?-{mZ;Upjh2>JkyhPd_6s)^17w(FNhS&*F{Of_Iiu0Tp^7vDe-C=w`B-j)^vm$I|4Ra&47#1@RY;eF}f|8G(un!a6V2!jZMZOlMpBLGM-yi9zxV9tX=K>XoenJwZmEu0SK1uEl|#IIS96?0E{pzQvn&cmmqgY_C%m>@%5&$q7p$uW)YS@onFeP@gYV`F;JXhQw;+3hoq5X3b-j!;D}vu$)*HUyca10qKz^@KTeDcI->vC^+5U<SiR8EAIGt!4d1D}l*DUOqDmM5^<=V^=@z0^Dv7d0{yK1Cs*@KCls}u4A;mzG6a>ziM>~Ru?4T7h3;de|$cMC+;7@u#>Uop|{SH8J$wO+mq4TurVr-#(BLhbNo-S%BF7Gd|KGt^uClfQckpY?RCD*$cXXkQaF2m4P$pXtBlZ*330iq5DmRCLLh#j@yA^2OGQ4^wfHSPH9Q2`w=KOi2j)G-xr=+v~DihCV`XDKl-%Q+b{m95)`-({HirdCzu+LE{dj&&>PpIsDK4n`0@S{n8UNV(p?gyi&BI`u`@n|NbnpBa|=6-#6^$jJFXZIUghwPB`^KZUTWBQ^5IWkzdLN|rlrWZj)R(71E`u(ulv4!Whs<TCi)dqjUWv;GP1bBcWDayVuR;H(v%pTBUHv!s0u(Q3*bpPRf-gu))4;DaPO+}-7!6i7L;7J2hug*tBi4(q8ESI`?e*e%|+V)VaJvtEAhGu%~9ArET)>aZX{gZHx=f6@2_Mb>?&@4@d4Q-tCC)1{X$efQi0f>c(YwGv=dU(DNa)>ar+l53M|<b~wnoM(Mf*RYmS0ePFG07ORQTR=v-WR?@DpRq4QfP#q~Ab+4kw(yJAZ+2LTtCbFh(;rD?K|?S!{2Zyx(r>kd+0s`Ae7KW8C(j>L(gX?7)CCq@fL2?;91&Tl#$nNLEr(cuc3YT?oi&qyUX!GMpAtv_7lRCN4wxV$)lD4}37BFuMqx;t7L_pX!y4O~yrqS#cfJ;i4#<AWJf9{5<_e`d42=n#u4iYpf>C?|KP|f{jm&fmct*X~nMk61gAKwB?C{gwv&;fU48-uNXM&?r0PWPyUUt-mb3tbzj4Y+*2)|8r{sC$X{1A*bqsIcF5vq^Jf{n4_X3p&yz{7a}PO5?!LL<6o2V|y=dcl`T;0rxpL!!w5Dt}3w)}kJUG8w`V4w?*(GjuMZng%ov6NJbJE1F69&WIh*<Gk$nc^{ULdoMwUMj?@Ad2zHIe$;klxShUeYxZV<`{O90GPNb2$(PR79sR!nFe4;?tH7{ERh@I;Z0o#j!;h5|_b0+P`j>u=GG_Y&_2Etgqk3k_oaYw(_!;TdH1tSCqG`<g)E|s9I=Hh*($Rd!4UW%-#}PMVzFAezX#k>u->U8hRckEb;)Fg2$Vmp?G-TiwtAq{a)yzGqtRy_vT)&h8<3BMZFrb4VEVYaQ$4`&W0>P9xYxQtif~r``PPK)(h)(eu=u<{DVQaQJ%J|R18}v;tUp&q3JolasF>qZOyXvM#OPvq%yjV=a5vy}h6!L2FGG<*t$)3-aV!2nA$M?6|T#Q%ok4gK~#3o2gIix&*S*z6G%m-u|rtcA{0Uaf{b|aqcxK$ERKx*%U^Y}#E)R}`=bGTXAyJWYJh8YXc@_o_Cjv^);coaZLkUo=`%u_*jGU!2^0)JvgPL33+#&d?-2amJi+^2)?RV#szlzFEM54)Tv6}QbvxOj1gPGX=#w*E57wk!XBm=Lm%<vTrt5Sp%@Z@+WLNhH6JNYN(Gs}H-_H_{?@M50E-Fn`?5WdSn^4Wfx+)Q36Te-j=JZE{+d^<-kfZ@SaEmcgacD$cdJF=u%N!l;vrwn;F6R9tx`o{PgpAIVA(C=HDg>f#;^r(5MP5AM##%6$9`r#&hU${>>L7MLqtgOp+>l3jxfL9J&gU$<hb9rLd<CQG>n6jp$5kPCMQwG|ePiajlKL{F{Y2RIzXI)f%{%(!Zjx9OTPuscA>8vQ+3-eC2ieV(fTDaToku`bebqLP}e&y(bIfK`HuBJ4WENQdgwy9(ubix`kxv{FsuaZ-(?nd1n(-#Et&OHGKwzSVaoEaxuRb)OwQ8+Y`3IoJIKJ^|K?si~2vgYC_zJr;lEK1q9<$5^&6&vXlP$YpsaazWpk%Ull79AlWV<DuHd5Jmu4*I4*zZ>f?+wJc<?tJ>tRsRnvJ@tGRbLZYKj6R`Ak`xyrH?8Qh2ML-zJ6WG=emj^ybB7hBh8`L-&S6+R^5eT6l?INdb22X2GJ?&TWp#5B*);mZ=#X}l-hm^o#FoFijbvW>oyr>|1t1&Y)0Uk%d6jf&WQpP4q5Qyr5-nk)|=(X>g%oC19f^7p^lwnUaT@P%ZT~FRw-sWPOx9v!60VDsldZ6XM)gE}`SK8MI0Wh5H<8VoZA$ZQ?;Bd)eI_Xybt^+T@FJcLpYUgwTlIg$SDe1i6woCe%YG2kSBZN|IITX$2s46Ey+$l9y{6zRR@Zk;h?&+M)765${9!eEKdO)cKps+&H#}esVu1LYIS8oMw>f+5JT7y>lUZWq6^pVThA<og8<)l-A>HmW?AkSo0Po3!2Q{DV-Eoade6e@?`f1v@B^PkqMh(3yMvl+BCbT>W^obRbhNn>gW!CWZh^_+aaj#JIXmF(Ef!J6*nO#FoyyL2J&MhWcc8GqYr8f|*4q%ORKN9=Go;Z;UJUW;Jc0^Dxh3H+BVyUYuGW?32xeoQjnISEbyJTLZq@`z_7G>qFc7@Y}aNhaCAFMPYNJDlC5f+rvkQucM2M_8R<yH55M$vKC7WGpzbBkKb}r?Cuyfw8z(d@TrFkWh+OMqjf1{vN9%fDXqPWq(rhTb?@7@O>0&t__U@e+f&*pl-4wRuY+|yR9Oe-AH?w;sXR|E;AbPza6XL)kb!hJcl~w5CLFZnN6$7O8_vAUHlvt_t@^+1h)%fb942u22e{X+U4ZI|6QP|1->B-Ew$PB-T9E{oH7Np6{=BW82lX9$`CiBzm6+e_;Ck_1)#d>Bmab^_;%<RMX-nP+IxnKU_n87VTZhQD2~IFAH)ZuNd#{Z3x<aY_Zx;Rjh3E}S*$JOo1Fsn5Lr}TM?q$X0W7?KHj2B}HeOkXZ@jY9+g)k_u;h8Gk*F3B0lDWwIY{}1j{d0W^S)fv6fH`lcNjR+@BBhDRY7J(vP&>LzGp{Cx1fFw%TQU+YOaiJy)ssiVq1U{apLFhJ*Ka;5>b(ixy>j=`6|Qj^|1{<(6U2>-uUu=%f$O?vS*7$b{FTgas<oNx5F8Cwo~}Hj<&O7DI0Vm_u_MH%9WD!K!Q1lQG@jNngcm&%R>Fi7%^i*HJhIp#kavFeXaNLE3L2jSZC6jxU0CgMnWG@%#LFoAFd+HqJo5o2u%~9MN7R<*lIgKrXOWV3+3#BdeaXTW{5O#*cPikmebq=Vd`ArDI5-pd<GygV%JlO2{2G9woo1cD>p3Ec-Mx}G82YR2s{lNR?$P1De-@TztjsT@gER(W#3c;JW({49{lt+lDCypDriDK!o&dY#j)-E%^A5AlAJ25iirdyyX6*FhQRe6KQz;}{e^oH_S~b<|IK?>G_L$rO&)=wdMsYKjbA6Q71SoRY}_O4EI<SA;||XpBfw!{7&g79wILZRUT~iP`{M^7>59-B5>d-~`8}EWrHyO%21YQ)qQEQNU8M-oatD6px}RJaye!`>?{)0Jl!vPR6lk8TZqbDu<#}}>7h)K|0%GcyZwyavG-6yb*_zhpLT)$+FFPH^ETM`KNY>UZ5nc1E<;N-@>25$_@P0wb#xpf#V|RjV`Oz^}IVcH)X_uaF_brQDaM%@sr4vSvKBKl?4rWN~WCm>?SfFuIp77Q`oXHLFQFwnOmFxPHLw$6S;fc4rvUEt$^4~U6s$2(=xr`7QvouJv_m+eNctf1v3YDn`EA6o+CQCVRBIKDxzo{7sWC$ksZ2Z+1Ftfhi2^bj)pal_8M=Xr#FO+yjjBq5yg^iIG_M|~WG)rM5biKkB@S%}R6sC+o94^GSSZIae9!PdnbP&(>xkgL~1vbq%DLy~hLBU5NT1R@2N64Dn_xS2>jNsEk-qUq|5EKr>#tv=P5h}pk1U&Jh<qcwTSNv!=hELibOVd5@3pN|LufDQ#+*evPdjK`oie6}I^JI3Vs<8B;WtsA2-(JL@nX<PuAXdisX@64nIz3fN#W$Lk(=cMSXELT6HQB$#HUK7WEXKTxtzAN{Ua{#2rEP>7<=N+|1ZB1n8y81fb!#6Rt*?0W7#E0BE^)1G!*P@qbFcbetRLB=i;1U-kMR;1jDIwK<kT27w@*-fW7@H&O_YE)%^RF29ii{&Jh$8F3py$yZp4v(*mF)ozR<i<*G~XZf~`;pjwK+>tOa``9z$23lUkZLl!zSNI^G8CYRYJ~niPXtcL&Z&Gb^v$EG_QC<Pmx1xK3HhGZQ!@T8srfGdWENoK~Erki;1bssB@>(>x@Dgxt>aF<b@Z_sS+!V#GN6=|5_=ex2ii-@>zDWSbghH>jl6S@Vx1i)K+h$5#mS3!@;MfK(3$ZGm*m>+HWnSh^Rinkin`;Mu)3H1LRL#0S7V1i`Xuf@?WOT~u3wkB|n`1qA$D=m0Mr1Elx9IH0Sb0f1~Rmo_}n%yth))XC$9Gs-iQBV!i`;_&?qU)kyiUQfx@(wtlxqy#cK>g7oYH{mSlQ;DRK%H64?ZHBrhWy(0~uR+ow$E&amUhG9v*fjWTfG2mWiyR*1J*4_ke2dC(;4iYyKNd&ef?-mMS;KvO;H1Bg0loKFud?;>EVGL3$ehk}MY*DZmW>5RU9v#`R3S-*Td&g>vtusE^&!Xgm*j)$NjjOS)_9N3nQtueW78o>!YKayd%!zOqKarzJnKs!RUKz`3NrBNax=4;j%vv)1qGzwIVJGQ#ths(31h(8>KCEJ|E_UeCoDZHtfC-?FVC#~1qjH*bOz1%X&odjC*nQ=7gs07TW_Kc4i0zRxNhoY(N0{g#|_SxhAk8Ck7}4-Kc>i%mFducgo0x15m~GS;wdntP{7LD@Pyn6ZzrWCmmO+E=7>Nb^(iH~i2`DdR!BVkQ8J>iyL4n?d>a!5fN0m1YWhJcjM@1!JZJ{Cu7Rns5@$$^bDkNy2<ep~ghVma*jWyN*^3I-4pt?h)hM#^;d1Ditb?NbH$t1Kk0YITfU;)VNecxZsz|yR%vRy5CBq&y?=Nr|SUWL*8s@aYz%C=oa#7%t5v((+RRJC8y<p^!7-2oYO!)Q!-Z!g|!K2omK}!Xk;iUVkpgKgpJ?%|iP8ID1Ar$fK2C#F*%>qmqLmd4F`A+nx&xWRcbSn4z9oqouWAlFxD`+J(KEvEp@lqz}EKBcCRh^8LnXY$@@FT8Ov^$r7NmX72@M7uyFj2EJZ-FXsgGut`Cl#&2JEB7QGN3iFGvo;^YtjSSLH^gOAfqMtm4~xABg6H>hxFAQC1XDrzNDW6S1!7AxjKfyA{{o&dGQ*YQdeRHZ2<<NXiYl}gMoKM@P!Rq&{P#rHsN?TTvJot3-eDr659akaC$Q{`d0tK1*Fsf=lzAa#V~r~o8^U$zAx@v`DyQj9{Z(k=gL57?uH^xGYvd7ngk*}hvk@saAz4Jij@-rHF<-E`?&`nWaYjlB6LsR{nb^9ei0@!wEnPtA2=@#@prmjnZvNEqZ+j(tdx_t6V5A%DYo4{!vEWZ@~r4L`d2<@q;#>H&j99&ohfv+r{om!2*v9@66r6ajEUDzI0c!tUShCoNlCW-^DQaS(HFpnb<ie*&BY6Snq+V$4HxuipzaK{h_9sp^>m!DD}z%BpLWV^m%21^C(ka9F9TIw3D1BG{SVT5FpxIzvz<xa2Rrbf#oA2%aa*h}=x9buRy;ojzF~f(hITjZIn<(ZfPo>VCIuA`%2X&WDC>@#g2C~m%C1xoRqk@wnjSOFbJcDBb;qMHUVik(FeyVnzDD0sbe@ia54+>UJh-kNY+_Q%eMJHgP=UM&%ec2;ODuc<J?r3w7KLi)SEbiqFEgseSPUyt2MHN1D$xEHAr2!J`g>=1IJ*(>kmGo_QgY&s6eHY<?5dRy^5K{)pl?MD^iLjSalvyC#M4OPQI^2b-O!<Xt)mO%vE6;hH}VjFKesgjDWd0V+29y52KdR9Ua3oB8YycP|F@{x$jKd=4P>~(9rs*w8Ed*w)cv*nq_0SjB;vBl0`3A{PyDXsSjd}eO4XgS_<nW)3ZKJIlg68a07$@V8{cDKMO5uq%!;7nR6>b%6z;Y+W!h;R9S3e(WBL+J{hKC@S>1xC0;`^NFdz|hoE0N(EiGG$|I}oKI>z8;5EcuSFG`=YyhY3+OL)x!HUYjmUA~*vv3XTtwZeS#5%AUtnvX0BTY&m``C_5(Oq*K`)$^xH1;)QV*ARJkLFOv^L}1WN;WSm7W)|Wml;-Kiv#9fN;vi1FKt9Y%DFPt18Iaq13|>Q-qc3Ty!|M$|-Hq|@SG0IeUF8fMoCFC#k!It)c!xtJSBy=JY-R5}3=3Re^NqVilj<|SgO=Hl*3BJr9ce!e9<-LHxiAAAb$n)~*(~iwbdzYJ2~*ME8!7m#Q<;*iCvn|?E<xEBIBr9oMi@yr^gHcp!ACWC5IW+(ps=k$t1<Qed<7{H*bixO9F;VuQ(loDow;qC<hgbv=tNz!vD{M4#fQ7}(Tm3Bl$>2t^!zDCU%Lef7p3hOSK%aLO3nxo7L)Q0$v!FvHxb$@5CC{2K|=`VR`UrsUo^#xar7pG5$G}C3zTiUNz_@{-!uhS*W_^i8SeYDPMT`*Y>vt=+@+eRL6+WD%3CfO=#eus&6HRo*>l(u6I5Af+M)U&Y?z+WH}8+(S7+O&WT;Kk4XaZ%5oYZQyfVKQPlL7BcwMSL0+R^~DY3XQ&xcce6;&VVQ%S5&88^HrdVmmQGMcCSd_w+1lN|2FGxgbSt!BQuo)*@hacD*@0VnjCO7&}t8(ZnYf0Z7JG;5bU4#-Tc!?D?eX5W_Ufki5mEOTIWtYHHot>M&VCiW;0vcgcwh`y!7?0KqSH2+?h-Z~ajp-crVMCm;wouf$h3_tetT%}O!k0+bD)8h%)Zm4=J3mO~31_w#0Psl=lPS85XR<ZIBEYr_1+DVQ4$*$sjx|C{h$Pp~#Fd2{@bk5NcW6%5Z!j4%Jd<r1zeYghTadhrbU(gTl4i?#=5nO2QH6a0NO=K5QUd4Oh3QqT9w*O<;keRX!Yz$Bu22Qc7hCX@YsJ~+)2iP=S85ywsNz8PVo7kT~80;oFy#ogd$<AvX&~<+=TFiKC5Ti%4jA!AcH>0i3O59>2z~)&waC-$|1RGRajVnuDNX#IC86MVetO*?sYm|m3R&FJ#S~_Nxr}4o*p&y{^t|XJfk@08=>V(n7-gTJ*(%WzfyikF*N9B~jSdoE)I+n<Bl<%}?U9hWDKjm3ke^BJMbYvSO_j1LY`L{=d^?4#q@))r5BnL9Au{PtUchuCtOl>f8ca~T?+iM1c{T~2xb)@6nTnK<P>7PEg4NRK7zh3MOG4;%GtrxlEc}WD=cuhRD#e`BN|CCet)XrWQC)oC(_w}>!DoBL?mQP_I5rU@z5N+U0%b9BlNxE?iL?u5R>xYCiR{+C{)09jeG4zoCD3o-UXZO4Z@s8cW1Vx75tX2VwV`Ho5Qz!Eo{F(m??{TKmJJhst3`NZM(YAn7gKxFSWc=c<u0`>tm^BHMia*B~lp*DM?I>bMLFg+WAF5;dhHc1!jDOrH$?$5@R!NEp6DGJ^T!t!k2wy2=hEJDYXu{Rb2_uq_h(O#SAhhW@&8G(m^!q`8Fl<!+U1`c{^e;02mKsWtI+gi4rDL1eLI|oP#~OizQ=z((y0K|-#BH@jIlnqt6=~oQfv;EriM>Xtm!(%4e9l0;o_AMO@eB<%CRsou|LO(!F!rE7)4vZz%~3#doJk6tzLe=Ed;d8NW5uaJ<{nh!G9jstLv{$jr`f3AC({D{^V~D_hkl3BGzJmH;wH|TPF_hkiiN~Mwj>CrM!**c`|L*L4XYlAFK3!Wz`HU7xa)fMbmMIzTL`0%CcH&A@#t_PR97|D@D>5^P%LrKyg>;B-@?Q@sOhbP4A+$uCwJA8A2)1tsWAa#$<YBRzH$&+7pL`Rrz~S4plgGOxRb3ICa$b3bbeP{ZOB&FyANSeAyJZHvyj6gNFsBfP9{>k!1P5dL}+Lq0u{oA_>EXhWMOZvh+ScO=+rXE+W$R&61TZS^!zPDwllHo<38=g^4!DebV7tf1R<mMk}q8pjMh#|N2JOhsgbA!t#Pz5=XhW$Ed6l9lp$emN?C}_;-!1eB}Xe7PJ%RNjCNnT#UH8u3>!`X16;aS=@@EJ3?ttzGZR{@3x=GsC#Rc-WQ=dUK&6t@5Xd`74ctz@ExY9ihWDpf4T=h%K}G)9IUWG3$l>VZ5Kc4GiumNDz1Px@%5MUDpP3r@2o!lTYRjN$JUEFtWA;-0x+;sR&?_l2hn~d)hE>%xCJ$aDHm6QL6N8>`s*D6ofusN%H_-7%f}xa<QM4!c(s^;KT-6SOC_FWRH-VI_V8&ixI}Slrs@>D6T=?5kg-X%B)^X?o76}urp>RfmV<EX8OjBguK5AS>q57x91BPDuJeFTYB;OlQJ2Pmgo63yT`wk%VLU|QTPcu(od4QDyJ^?YDKsnh(CM$>TU^wuQNPP`^A+xX(`i~XZs=}{FZ`7+(FAJ@1(bbxiXzM&Zz%bIetyA4X;YYe_bT5c102&TMeyeIGbD*c0R1ARtKFzD@|3N|q+))uaqm=c|Ky4b|04l*X+rnejB3U%@YPb}|Vw7x#jjhI$j)=QfdfH;;yP@l)nGPhp%m=6De{D0SW6u)c77k|W!Eez|HZP630C70VaKe>|ZJ}9mZX=02M5;@h2*Zb?45^}REa+8)52{zh0Mjp;6b~CF%MA=rvAW4_myAW0{mH#+yGC_vgrXe73@w8L(eBl>-bGAkoJVf8n4r-v!LgQNTWt$Dn~^-oPvnsir>T|#90onIXcpKI%=15riw=ZV63a-PDUt82t^D@u{cyzVv+yeiIU?nG?E1Y-^kpriyDF#}Tj*)|g@srxT)nf#CV_Gh;v&p6qO<6L<k0fs>gXMlJd_5U$(4fNeKGpq8`5#Lf257YV9nbQl-6Fxoh*xCer1Nr1$C*-=WC}psiqVEYTxV{FJk7o*X(E+eiIez0p4Un)}<H?`1cH&GX<yc!Cr*%w6O9)Dl|yW8-_ipmxZk=gB#7cl=OSjctP%7sylc5QTChFO`A!4$Jwnejkt|eTrd>%1>i2gIS&wnBA_Zu2c=1xDx@frq~AqZRgP&LM)oaeltW8>Pk2At0e0dsw<Petox}%S12AXH49MYHM;j^&3nYv`>JEANF3Sr`!f|^`MbD#owOp6Aa^o2MpPg<2r0;wXo#0p?IVaS8CVN`cL<sbt$Qq#PNk^V;g4)E_JGf(|bE$S}*%z~wMiX#$j4@IVk#Ja0-cga4e%#F+GaY{>2y|yZQNK+TsF%O|JPgF3^HHTY5<<>Pl_2MY4w~oj2?2!kG2;`BM25lGdDy3FsH@#8@J1$3uZbM$*e7z0!&L!}Z1q@)<MLIGV<l@fKtC|jqUvf;E`cqM@by8$rd>khSD4kjJl|sswkBDx-h&A-tCX;7z3_pR6sm#K{>4();VE=>s*}5SAT^_F-+=__?y^~SLFn}<ArFkR`I%^52{-%3+$vgzChy*GH<Zd;5i9;=(+nBXQg|m#)GVPUC?01MNux-ngzs;nwBjfq!T_N}U2p-(BMW*V5GM*)uZBR$ay29Q5;`LHfH!kO27-a0PL+Znc0!%4W@9MCk0xP|X-LIozseql3;CIl|EBXOkfMqBj7b;;7kV1ReqR4OO^IF<+1w)%=CDH-D}#l@EmOD4fttf+pUce+Mvu5TWYULW;q-}~)EjeS7fbe2txvv2sg3d@$ZuU9SS}fjSLdXZ29<k^x)@aiaRK!400v)aBmkcS{I(?z3oUk%2?>HsO0W^o|NrmHKD#0!0u@AVR8>_~tYH9R09*k3=d5$hs408^Dpm*lL!czb-CiGz5l4FBHYlY<cax}W^<MR5eMoQi@67iV7KiwUTc|6SGiQC@N6R3x_H*8|OnVPF1cR1*i;`A<SF!ubE5)~jdoDAZ5)6h#5YWX0jNO1RGLHshC)xnk0k7hCI~<~I^w2Ng`WIv2nDm<VEdx2~vgi3d%lhDTM<-I*#+<3%@<stTfLq^v$6FEuOU$dlx8H`x&OO&)iiaJ>SQ&lg-T&`*j8skvsSBXs?P#0b*B0gfJKK(2EN<Ac!gsIT_H0Kv(07Y7i+%66&ZW9n$>#{I0~IE_Zo~#+ZG&L%wbqD^H_Mg+PrvqWF!=7VhjQ`F>qjVgCU<*AXzUSqhX{p+qa$DpKsUdxZ(DD@`fnihy}RCqmglE^f5y8%ll*6``4fL0K47+I4vP{I8;%tE*A-{YF&n7<yk+-SNtajJ*KhdbzE4wGUS-49f4**|E718W>yGd~vt3grLAIFr1&ipYG#pNfpa5e42rw`>Bq$UOr(@C*5Tv;W<Uq^T30S0ss1*rC3=snb5{Li*6i6rlde`uWnz_{%PaFamZnI~J)vMn+oZ=vZP4Rk3Pc4Xyk7E)<+#Ux)TX9c)qbpQ%P}H-LR14gg=gMx$i}xp9*^}AoSgzG*Uz(_N3DY*9&yT%r$3scKmLI;qFn5h}(BQ>B(Yl_e7q+o^>*7i79<(ccS`(ht51(Irrh#MqGIk9zkjHa_bMYWM%+#Ty$BqUIAVgF1bQM2kA!bcha%E<TW$dsbz4B+NN1nkbCm$hl@Bc_Q)C(tyeWE2k?x6tsXKGPab@n7zB_#db>5$YnWL{jE!A&YRt5Ph~&qzBw0_SF?0{a5nQGHl1M;hSF%qDli;tMl{i~**Xk5gyB-qv0S_!4duzIb$~RfXCnEcCC2SCvgf(HDPb1`B5RF2+at&Dj-qDbjZxobgHpbt}?@;mNzr{)+mVZd=1NQYXqS>a3t=T+;+}?-FlOza8ExKDCgExgNrXRuksqnS>v56QB>JeMx~-+a~&IZu>=)ScKi037CwRmvzWNB`L^x#GzUyhIkKN`;bzn!!2$yso-2yH}KiYUON-=LLmw3kmDhUYljT&NhGxHj^?(fN8ZKw(!`W&476n1%>>zU2JyVr%-vK_YQE(6Bj{U)cOB|>qRMsheW~Pna}~?+u#$0YXfC*5zd$BK_p-Dq?YLZeP@QI1C3=+m><!r#L?G#$J`Mlh4SbSlW8Wm0p!NU}O(@2E)HT}C`05&HA5>Q>MZb-VVh8?Y{rpuQWYRu4`wXj3CaemBg_dd-`J8ZgiOKqV<dPtw*T|VvdP*Y#C{q~_GUBFKLO>5mu^S@~L1}02#*@yB!VU%ZayRA`0D<>U7j&R~k+4V6HQcz(bCZoMw0RNj2#~!u225R0DSWY&NX`}O9{X>49pR-)$VU8oHR6Ry8fz`EDr%+_km2s@-w5+u2LzHdwN&+h_sOIsYMEUXTU+IH>UaQ?2i`gvfxr?eU}ssl*<kb_SHb{+cbs}^3&WI)Ms$#!d0d!aB3#c>T1lj6u~ai|(2Zl@BYb}$&6K6h+t&8<T_ipbgYf?Gve=S<d}hs=BfR2u(1HrEfuefYez|}Rxls10sBDl6_`#tm+~X^^!Cl92G?(8HYv-@Qc^zo%lq7<lf8Vw$%y&BL{07SFblOwoew`Z<V{fc3nv!#pRicUWRJwVulk@c{4R;or7&q+NOwBBq50k%m9X4=grI(k*&HgJ(XBRIWvoE8P<QVtmJEcmMZ1r`>Vzk<tjB|P!Oa1Y{{|3F0Cs~+uNSb1JbV@%W^oehwpII|7Vsk(21EqwBFNxd!-<HM85jeACIXQbW&+A#CYe`84KJt)Gznwm$!@QsFWNQz%Fjb8+o-_gxR(-E|Z_G_eJz4E^b^E=;)gZR-BFIMIZZ+KHT}FG)&m5~5I8OpZn!KF?-PtCr8F;)0JHvMpEbL@<0xO3-*kLHI>B@|N<`;~N>5&-;S~6<Qn_RR2osPMVCJEs`MW5W)yTLFFnRwI?b0a~TO6Y!2^XT${pEivQyDbg|oOJtnvltr{`f@*wLMGp%8^<EyiVa{R(AaEdXXe3Fow}2RkHVuA?AbBGtP_O+5#W&;qrg6tT)6b~7dc+1myLq+hCq*!^T37%!UzRxR-Cz#u#7m^D~!G$u<~F6=L_YM$hCW}Txsj#RzFPKMk7#6*n<6|OG)#6{pAzanamOu8p)DcR7C(15t9#lY;w+OG9&vRB3v?t)USPhX<)Ud(!tB<2_@dhxjsIOx<kglMg(}&q5#VzSCa0AQsQdDNEmMbDt<eBS=~l;o9B9(+n(`o;aP@wkjqdb+r00za-lxYbhLE&7DZV3p;J^p%5p2}66LcoMK@V&y1@BxD+JE-LwXDn!Z-Xckj@&yx-fKW#)lNCel$5dmu+hLVH4m$d|yC+A9f~%AR^#YFn-KCBM-n-lKD(2f2+!VNpeB>EeYLR3;OJ;RoFT0TBEQA!3#QPXCAii6KzCdYc-*^ynQ}=<0oKZ@T-Pq#iC%p=T9f%1}JExF-CX^>H-m|m8|0zG=TDno_&DxnQ7PLIuF`vC97*R?^NG0dnzZ8jY5s%!<(EL{&SjwWJ`CWb{Ak)jqP%}zugR4B<0CZ&s(jlsZ#Ko9pVsCM0Su>b4%(FZL;LDCdPL8XmJ)2rwe{m_JotHb5r)B)Y-x&B``j+7<9+*`z4~IVS>qT=^H-idc3vn>`rQH&->vj9!CdA?fUlI1`x;?omFO15JO<TGPtIT`Dj`yYZRO@uyq!_PW6o>DapuUcx-FKzyql1uecjo$@dzHdF@EHB>q6bUeoU<HzRYBpW>x(dE8qJP?ZQIHkd8_>+4)iX$K1i&L9c+LC<4T_MFr@m2OrQ5N|e+7hYzZZ9_UuCcm;sai&^o<FJ>~lHA!aIXUdck=+`RF~dH$O_xLe^U-6GFB2B<&3J#F)=*hBAB2ICXgtsINIv*qpEGTDgM}n5)Dy?2f;nseR?r3Ba>$rD37ipI0lVmNkg_mS*%#<&51Sez<jmb#_oMlh*z4)5glUUHyOTpu>yjXOv~8}Biea<w|FRPOU*zWobNm5L+0hF^bDO%DL6(Bo0KlgDH8R8y3l6N3ptZA|nBQW1AKV;ss_w#}o2HwD7vY{!T0mdfhrT1d5l8@&VzRmYb4R`RAL;4^g>SpO#2LwUdqdY<^Q_v>;VZwt=N#f88@Pj&8sOMaNn+A^qW9wq*^fr;LgpvdryTSWG9cbtomH-Efs^@ht`YM9pFbdNX7Nw>Dx{C7@KK{!gWZ{HcZyUTwUOMgjAK(q=9YSu!Kf;f89DEtEW%dE_i%xZb<|o#>xrr?v)mY7r<tpHq&n1<hDV>-L#8WmZ@H;mqtphggdU}<j*l#4v7t+!mrAXs;bJfLg3~&|l#uWJ_d-KOK$U7FV_$ZQrYa?dKdM4Nc*;uKnv(wCd@%V5ZlFq0;uJEE)qDhOa<{7D@>cDG(HMp|CzW~Q&xJXp8v&wmr@j3zxE8@An9-$!C1lON+M%>-80Kf6oN9$|@x#O*j}o97N62!KjI#pM%5w=0n8r2TF(;sU#9>1o7F3zzLSfEUxwFh3l{qt86n$h<CJWu>!#mj7h0ei0heK5GWOK1Ml~xtoAYF|xJ7I!c`H&>+-N$YQyT1%*by=vk%hi>Onr2fod^J45%~2%#r`mR8mx@<jFle4c+f@N^CDSToASWhvARgcW@=rB>4mV}C^_FD76rh=n-uUTl)*$_sF@BCqaJLiE?8d70nH3Fgfxe-H12cMQ#*wZSG()LYZ82r@Knc`M&xK*cjtuI77m~4D83ISUh5bfhmc=F>TQ?Zc)P>BlsvO<2HIKC)PX)qo#5Jun)HNclQK4@1rvN921ya4C;kt`?m=shgQO%&HQAvi<v(etNBng$@7jAQgIQ5YGvTkQV3Sz8z^lAhtkbsnb`CsVH-qv2VguC|21+q71%737KSR+fbZS7-Nhu3k3ze8m!3M@zsEX5t{iRF@d1^73nQo!)wE3g*DMyslec0J6f9uZ67(++$;VA5xfW--K(iQM%sSM{cu3LqptSwB+Q+Bp#Nn$_+wP4VhRHiLma);qCCMTaxo*2F0zae&UM3XT!4u6wS!H7<3mkgegHK`jZR<vFL^Rw%v9HoKUie?^7OAEJl?f&ckMtqO_u0FW(eIFh0uk4+~B+!}nN96g?tXx!NpyZZu!J`AzRI$SPSaj;%AFi^V%H(-(<BpMqN2b4*H3?V2zn-k%E(eSE-lpsoiQ#(5XL#4#J!crNJbW-?@jO&}v(1O5!OFW=>i2G)@xsMUoU^BTL=|N^h3a2x?%8Z1}?J-u2^^gc-M+w#EF9%RxIkDVTJ%U7=i@>0#kEGo{#08mJ-7L!s3x%Zt8X*v-wQ}$dH{LGpz(X0ihfLl$Fa$d$NpKnQZ1KH`|L^MViLZ=6659Q_?A8J<rKnJP{TQ9F{bqXpzO^suW@I30aV5T8uyzrRsx^1bxzdz!cC}H5Nx0Z^vVz`V02^=W^2~T#A>Jkv!~5n%1b|q3E5XY+(O)R&l$gJ{og|r(QOiBOO!___^>*y?#y=5GXz~!O$JReAc4H70)0isPzCK3dFl8(ehw~(bOS=^fu_PqoW^OMK7Zv>-uV}f}!o)tg9~CMeKVp*qp%E@>wEBxkyte&{sS`C-s3*c4?mnw(NFs#njDBO{N~U$}=1?%?06;RN$`i!q29^?=SuVK%+!e2OQ*NO^_?3U@xKYOV@!k@bSg94FN^Q#fYawqcIEM*E$K)PAserk7YZ@G;X8a8S22?v~nC&)dFUN9p?O>iqP^wJiW*LDn{{($(>#EG_)TxtJd)gMH$ca^&xvWsz!UU6VNtz1*(>2pJz6XxVQw=1{skJI2Db9xU_IwptjehleEF0qWRMSlaHi@8JaG}-O;isI`g48Tw3h=@|SB|T}o#c<8ysM91GZB9ZaFN<babV!bSZQaC_){0m5KVgWg+i9WV+!ltp(u(pf7DxK6a<=xx{)-J?`~bp@?KtEgH|;}|E5P()^|cC5Y8!EMZ5ucKbC!{XhM7DJVgLUvGCYrQRjZTCk{-5@l4hY#0U8xah_`o*QID-s0{jj8HX`&MrPdh2P8kAmaZuSyxJXi*Pa&PO$9e;`B18$9wK@p8J`=<cCmO2*W+az6{ZA}U0UKHPh?)<JFs#}D9=3aP<Q|feTjc#R8SwL)RoFq&fl`Ffj=79pF8>8PctGl$|smr3IYcDt0^XIzzMLjYIY@PStR@yShYYf-PeYm2siE0l%yfO@riI;zbeFr&I(0GiT13K>1`Rtn$wD6uxdb0VrzR_lDI=NO605+Zz%J*kYs(a54~PA$rpME{ICwCfwB$27h%1!iJnOJBJn+pRKINBUN?O>t#N(o1O1P=fQ*OT2Nz&IwvvJn`03-TZsuG#l6TgZF|)-0*DY`;N~C7mk5YjIkLr$J7htVHzJ_3m3tLhgmph+0YSC*@P4(QqUlPGt`UzW671AxLE;!%8C{P#($feV3GYHY?B)q*bZ7lLN_}C;YBIO6CuQupo$UuO>xAvz6GLg<@-?Yha;LCTv-{byrT(-vknvtE*XB3Qu)Js0~d+#oVLTWnDi2O!duR}x#6?VUvAXt27DwcNEc0usMzx3>VtFBXt!ogII9?Jf?sWngKRO;(^mQ|cXQJKQg1_cn)(@J}psNpp@ZfaVh*|!Zj@Mv5vp@H9D1EU(u?4QZWVeq_rT6s{@1PiZG?-IKBQ(7=v@3>abzLRnIH{d$NJ)3OIW5>*?gTpXoOpg>2vDf<_lw>qhHXt=luds#WXq0Uj9fwrblTv2?W0OuVICg37fc2WdOrY`Q!`3n5U6-~}+a|nmi2%`y&>V^mVMe{?sn1SA(<{chsVMSQP2|?;)5jh!Kyuj~KJtnD^PXo&($A?VuN{Xbw%Hriv8kRd3}R7?v4VoDE2(R@Wy`q??7kIVM+)V4T^n!~vvwCI$qQ=Tj{@7UmbjnC3WS_E8R%%lbX9hgB2PWkC^x<p8H0pIgK|4j_fGA>Ih{WIIVhNgCzwIFRd@mORX>}`Cb1(AYE&o+HH>){zI=3%hJ}Ve*CD#M1U7cCN4gVWN`_2K67|g7R^I|6VH2_iCn#*A=;VY7doH$=DZinrte>fUSu=+8hjcPp<;O-a=`&Hd)DM-qkvnnt%3VYtUC!{Hd=Z9l{S9xT)-EMV@msB72`~9}5rVvD><Zy^qEQNNl;sy{^GJv%W8TS#=*i>Vl2o2^i(<Ae&578Ee@yL5c3ozHpcUffxRbjy>(Yu4{C9&vE{$mjekyD;uLA1l*ce)6hD0Mph4OOD^goC?vp!Z~ykXb&>OT+7^SfXg)V#>Mdv0>eVSqV-IN$;%)=9goMTF5|XefyDZliG>Zr(spHco`N_E^wj;e@;F;jh)EfI)P_v@f0NOs^kEFKyLtIsb*KH5{>&9das9Q#0QLBzc^E(>o0*wjcNSdOF=$;F-kl_Y9h13=z3sv`2Qx(3<I(jj@pHg!AMRhaaW#vBySA)U5}jrE7?R5PR^TE-3_IKJB16{3;0Sp`>jPmOF9Cq#xp{vjh6QL^PpPa>a)y+Z6{@!TIUe*gAR6%M>D)4vA^EE!t~DM>zlhFpugD?y_K%kAQJ8zkHqA<?NtmD5@l>OR(5^(Q#%-8P>=Yo;p6U@W6b`WcaJ#q6w~uU``?XFWP$ti2JPGw%@0o|Me%Z?Xihia&u8pWC)iJxqW<yfY6(BBfr0+JW<?w7^P4=o`_1D>M&Hi18Trjko7D|aWlwX!aAU3r%KTJ>WtTi28<o>2b=&1nNSND?_wW6K8t`zSsWAzB&Mb4j-}zWq4Cjx2^JL{SG@Q&J<R~S%tcKa)V(H%4WzUfC0M{)Dde6pl0!)vvE>ECM@pl0xozH9x*(#<oUk8MU?#YS?xGIt;?Y7Xe*_2;W$d;pnGid8?&(OgKsgo0#f^%eY=A;L?EMr+`?ICm7{rPZv5eMZo6o)V?ca)3q*Dbg(FJGFN~&uVfOOnAMI@EQt8WYzc?cHwo12x8mNWrcrAJE&|9&EFHvNh{3R4z)P}Cq$ycM@;)46#}MS!|(D_@xiw@!DI!UxK=xa`L(D&#xBe#tMO=)+`wCUM{rNe^l<#9DPRY0h=l>6UGIR{nTX?|sidsps!_7|2u92>Ab=ePg`H=b0MI_ktcFP(!irWd1daa#^9bU5Wm0ic47rND#vW&X!Hkl5`ubv5JrW%z3Pv^@buUV~+0DF&q`o@!)xor+J4HLc}rL;M7rDI%z%Lt*4d3pH@w<<5T=tFyd8RiX1JadU*|!t$mfih50=FpgtTE#|<WhH7%^r!m)Ufe1rRP<fqv5aNCX=gurv!nMS$f=Gs@^d)WRsuu%?Uc-A5(0)ac^=SilGsT7_k;B9)9o?$DJ1aB6R^9W(oq~JPwG+mPR0Dm~OSB7XcAMbZ9x9^I_7iI|ndO`)lj*cZ%;Yvb8&rY&s#c*Mf0FVy?(|oKm7O-|mvob%mG^C}SCE2u1m2TeRs^0p~CzW%+&Ko7fExV&jSLM2{O}+jhsuY)_mvpt9y?JlY3Qd;ZuLc?H3D;ln=e!n!=Y=%=uIZ^W*g=~*9P^Nh4L*Ms%7uL40Pmaepo%d)mXj1~q<1yz3ZVSTt!em2N`-A!O-2`uWrWzDB};K)NB4{~{!R+=4eoD!wI#x=m!{F%W>hozQ1wd)3a;*No*XRsvyb#?hreQ{T#yvC-bvp={o<K&pS6<bh!T8(A&xy!0~RUl&%8wdxJT%YSf*+ene<;&8pcMv**`7`g<QYK@A2d93>iRfA9^0AFd))?S$nVBn@3}&VTZrk=!80E^{2dsPHipYJx7J$cqTvLLyJC_Go{X1-c(u1UB18LX2idKAdYU}Cj)ZVop|J4o#YX|%Pk>S-XQE^FE+YvQ1!5IpE{)tZUycEGY*mu4dMCgL6Q)$<68Z$3q;dU)No9a{OxSkmA0YI^bwCMLk%B9wL%C%e|J{%P;`7gnrNt>?TUCEY{5EazT-5%;e`+yL3^1}d7cW;c>rTd`F|l9@3ZiixMt^k{lm_GBWdk8(_yZxLMl+$`$vSOCS2=UB+Xd)M3(k2g8|ux0P<6J(<0fKO%M%Utt#CZ@wPY~)6cwTN-hcIUo`epb<Pu17!o4KkJRhD6RkCOG1AwMO1?(D9ZJe*e5v;e=QXC1pxZMkvN?h9Lya&{-ZJ<DHO+26l!?H!z*(#Najy|wd}7j<zUh`!9Vaxv^NcVn>KEVs-j#Suy%M^vdSziQYDJ~HngFeskNzgLa7fjpNs%nq77LrJaIG~Sl(g0;#6k9mhdWhfR}hQGHuFRWBPwF|RcN4R*?aeFVu;au;z}VP{!e(YV|6TQn|+Mc*)^HYOI71#r5dAOz)$fsAQ<qVp5At>c0kgo11#OhiI1o9Kp_;A&$JaoPqoN}(#o}@pRO&WW*ux!r~+#gKq7Q2$gdDZ?4+KcZ2x-E3Mt%PvE^Mba~KIKx_MGRvus5YC@Iy3!-#$Gyb2Pmu~l#4Q`ab!y!<WS-1LEIashX3qw^=+A(A$C@7vJ_Dg8T4WxIhS*)jU3-4F}?2Hc_L6Azr>N2@q+h+`@lI#);8q}Q+Wkd#47&}>1Rsj~beYoo_36%`N%Y{U%$xSowABB&T7!%A(<yFH7DDmt&Z#+>S_Xtz%zms~M=jSlLuH6TlI|HqcxoIXWCvWR2D71ZjI2nq7lyBL+OEfHn!^OyF=-C(L=Y^hy-=Nzi$twDs|1Cxr~9}r4d-gtuyjyUFd?TGDIoVTisEHv(P!V{uz!Uj!q7Xl(7y7DBt_FeK_+}Wc<aW7VVCh9Ut69LK)d6jEAB6{qt%@gETa(Cp6TS5sRf+bTphk&a=F|_D(xGx?k^^oXEP~)6$$5BV<my$J1#zvv<lFkXJid-kEFbsUHa&=o;?XSLWh_0T!g!^7^WG-D*Y{FEXbPF!N9?^1uy(oe{T?4<my7ma*cA9Lmw$&>C)TM3CUl0ssBd)%=PzfDk=DsN>mDUJQ;&A#-x&9HU<B>0x+CGyPCtAG<>Pkf{5-X4N24S}oR_Arn?qYhC?Ma&`^AXO_u~UqNbKUV-V!qDmgiL^}FiulSs_Vt^!8Q^QhdGAC2*{)ibweEoNidq`+vC%6bk%8xOf^KHP0CS3z8e3NlNqql3O-51l*^&W;1s?@AnJLfz4cd=C*vM*H+BSSB2`VZ_PO8*>YPlcVH7$^$@e}C!yJAVY6Tioa~8I=^b-7EUWtZP@PMNg+vTV%MVz-+E`MgjlPLVO9v#D;Zv`SP!~b6{UxCw7pO#b8GkM~;MR&-cbHVInGVJZL6TXg^y~5wpef6;bfvn+&vff#2XnFJHAfOn};sCp;jyRdZ^PtSeOUr$deCs>|1BlyF^JPs5RrR^>#pD}$&|7NNr=y7OL^JGvqR4{LtCKtibvioJ2lbfm`&sWf`LCu^4v4cI6Aa{(sS?NMr;f7)N#1nCrw*>Hc_ccwAET_1@cx!|h1lG?n1=Q$A@wH_EczUn+j}n%9eJSc<MAd@Q;Lqf3Ky_?`jTu`W=Yj$r96yr<LDq0U}HSq{u@jtcDASWg*ZveDdJ8VVeb}SG0bM}J~Uz=Xc^0*`6XJ@b8zvmXOBHd5L_)l5LF9;0~hlbP-kfv1t{}r^mIW)enqP`Y~L<*ph7s^$Dz_?7AK_Z^WpueU*oNzk8YdrpDMxD?#JSz37JG*;Pt>O!ZGXBjvmpaD~>e`h25z;Y*+uJ@ur%xh4K}sA=Wi((hI(nJE^fO{!fAekhjZbVD#=c8j}_m@TI1$_d8m|6DbcfijT`__X-d!6&$)1AsRUJxKlClSJadMKmi7%Mg!`e1RX{IaoZgH|Np<6YCE*ubS#u`q0Z;AwSmkBW2n2o_GYrNP*wX@`xLJut^SxaG0KDYFrUNZPBO`q(wmZWhB^rWssdF}0@4A!0jB{o+Dw6Mem<&Y+hIGjDw@0N;Sze6i+!ys#mLcUCKRMxk*jq#O@)Vtw4TbY?&IpcH_eS^QXUu&=(AFulqq{3NifsOUd9s66!D%>W~a$v-pia*r|7#_L@^47w5hw;iA@`=4H42cDeEM~0h{9BO*1P=%acMyo3lhpc@!)(G1LOXZd&a3)EV-DnK&$|L#nLHvX5%WCq$Xj%>8Iqnv|xNmDyxdvzl{rrv-<m7<Qp(lwg{PEw<eGVAQ44`3UeK@svtv8xN1o0>R=;r_p3k%*<4sCeH4hC_bVVf(`QADO;<GT{<+rw5e$o&4pGYf$=^c%%|f$H}-~zDdTtVbABINgqv1IZviXzHXTooId?m=pM{$t4wISA1MRpGPRPK8AVvCF5X)l0*0O5RaT!6)N+nW{P+k*-I~-_3;XY<aM#B;qf$3ym901awtp|TwWkUF~!#gCA%B%>WqJdOE8Xm_Dx#kp6N(myv>vB>v2+bRfMn(pQ5F5?Jx%%#Qt7V8+!uGdWMbmb>Y$E95$@@v)^OusT!ervb+mGfUat~TOY|vbI?|L}_Y#+gDZg!!AOTPFzTK#SLOY+Jqg?GIaAYRZ@1p4L$tM-ow)Ddc7BP^64S&<bYSkTK4jgSxS+X;P18$2_V9&2>p<Xu<7)@%uh)Is54_Lq>Y{GvqeOX&UL1*7svfhgD)WRSsvVQNfC5>GeP5el@FN)}IGgfF|AtQYVhKi1;%+ub3z2JXSlgHaxgBT=Uo&HKGAo+;Bo%D_zQ@*#w_aZ^Z}D@jwDAd8{c&B&1AYuiOv@`PA-ann@Q?CxiCyKUPRg*F7Y?QMCRAIT4)_ckp!l-QgH{Z}9N^`rwoS%q-&cfodvPOeZwz7y)#seVaLDi4UrU*Dh2wWiIxl0+q`HbJSUEv>I7O2TMSAf_|qj+1JqCY?afEMF4Qmy<X_AR;e%AOQcZ0_)9v#h1&S5iwTm+ZvZad~{#0nq}PH+;31|CoX$!-tuMq^|ySf&YJzWq<3rdn6k(aMvV`$$CaC}$%Kc*WTIJ>>Cx1)9~yfkubn4?e8REFl(*Bg+3dBC!|_n{P!J9tAJiYuNcR`?uID8rMfts^?M9<HWhN$L;auu`DAm3g9h1PsxYaYn!qET;7h>%Mu~3y*zBMy5Gp!4aW5J0q8I8rTInDc;sWd94Mt?-3f?1vQTJrCz)uec9R79$xQNn|T*{h{*&92r7@B1pNz?Ip0d=K&whbl=cVbg{*-D{OByZyuJE0UlB71|&6Gr@(A`+I@ZEGrStA3`Vjy@Q$T?I<IBFJnYDbSE*3EX%TN;a`yi&VZL%V(n|siRo$h+V_LUu$`lR|1WLF|BrBYf9P|{{e_jQVYE{oBmX|i2b-G2Z5SSqel2qe5PmSsd2=&oe4Leu_%CAc{vx}C?wQZ~w`5fj<IrgU!3+(d_luzg3OGK-*V-8W?oW0!wb=b4j4Wj|w44}C+l1;rhK#W!DV!B$B`?_?-IOFLq6~inMt@CUVs!Qmg)(U`S$}ty$xJ<~thCW5ezjk`32IvD?j0dN=FppxO=+I_R~5~zpMz^Hklynsw-5r}lh37$M40@qz6>cLsWfSSUzn$s&++_vui#+4d81$K-BBg?W^sG9j*;iuhSs4<Z>mm})j^$K62L==%4NzqYuc_JeAoe0lVaYMY?Qn`g}m~$hvL??S#SeSdcOjJSR-9ezmq;-1Wr2;$k4cK(IJ%a_g&Vs?2P_m-q&EIMcT>FD$v3#q8D{#StOg8MDr6@sqW^%W>qcXkZP}<nrNCO;X>5}sW67bhLISdb(q@juG40RY0(ZdO58<J>`Ww5+2o}pV~@L6u}d{Y7Sw8}4+R-eO*K)b<|i}KDPzIma(P{;R7lAvFRnVO4SLEG`i|@}1c+!u=0qW(aG6{Nu@YT4E+GtdnH3d%yU<OY566WJFx?B`z%VQnxyWJ8+O5M%kXMo-C(U>9Z#dmT7WV}`y5jZs8?FoKvH)%j4H@q;=|rZRqoQ!%w3*vfjBs|ot0xOg^f3PZtqXRv0YI9sH=7gDJ^P(Fv7n3{tJASK;3i~4+r^SpKPeW^r}+GyuQbJ2f)q`cf|^iS5^+kYFhQ-w=Z6C<q2-N>G!#`mtCL%Rqw=CY%gO2lgfn#i_&DoK<G)*fJ)T*n9a|mBel8(DxE)zrP8C;s^<u6cn@w@p2(i&{!eM&;d}BjwNE$9aJowDb0bgQ}Cw#qs@A}@IRWvL#DHCtlQo_(m7m#4lKr9^T-DfDIU41;c>dlojJ@`7liDtS(!UATcU8qD_mv2A;b1(oD79x;{1LA-<AP=)B)At17hY|?U1B=3zcx;F!F_fVh1)wpYfD8}}1{eSbt9C59+mK|Ri2~My(hCdLy55rpYe(PVSQBD_th}{@Ef4R2&YjMmaG$(9X9oyRqGGBM1mQLvrp|eIZvyi49@KXI&-^~9?Nq=}7l7KLRlVf*r%m^2ptgRiPljl0Sm+RHW2y}vlL(ldOItbA_HKixoy}!givX{R4Ub;+{k>;xWkk=~4zUYoVWdE)s8r9wP0!j8wV{72uCq2_r?a+Bf!?&;L~5KiHSu$Lp?mRFKFZ#{g?TtXVl5~UGh~vdP1_;DQkWks;#w8uz8DeZ6{0B+H&5_Cruce%`H`Wv%io_i<wo+LC3;S0yETI&R2wpF1&yUpct7)<aU}#k27pU#!j3DS|5BT*w#5$HI^G<#O}90jKBq04%$LooAowaAyK5QVvSYd`Qd;%Ow`T#l9W1&!Xr5&e)DR>cy8?$1#^2+8Vyb4UP;J6t4q{s9I$aNnXPdY)T>*whLl%EqjJCN#mor0Uo}qVHV63#YUkNC-eao_%64T^;sa85!9e{6ripT?}M<0P&AsZJyEErGp$&{jKvubG-5r71VUgE_MiQQOBV|vBC*#a=P|C%0>k4Mhrg2pMREsjaG5Z;r`N%=Q-Y;E4XQzJ@!SV9uJXyxQRgw!47cT$M@QnBD;DEhv?k3_+5LJ=3*qJA-&u{UAW$08z0wC<LcEA}Gt3+iQwW$37o>cne1OyN^yL%QdYP#%?zeLgoL9O4FXhi84a*==<4M^<0M!{Q`Aw5W!YE{J;X4Sha%YyRNdRDsr{LQyU#vqH$I0Ula}c;5?I*`DkkMV#3JBo5m7f|idh12HZ3I=lmd_9_cZnTOka2WHs?iu*ZfyDY4A2<|b;?p_06b#^*~Prl!FZWxWfP22xL7dnRx{EI)3s=pVlLGCt|dAzqPF1Z*8?surxf#3ATmSwk@U>j@GB@YqMW!TX6MqI*3R{EX5VL*})9^AB3I@OPoujJJ_l*a5(V^36863K;#o1W!gP;o+(B7*=|K#!0IKuhd03kduU(bX45q&Dk0!DH-9DmTHHKDjr<gCRkQ9g%K)BdeUQ>IgGE?($3_bC1{CU*nM0%~|?@5u^m=#8H`+0Dz9<rBC4TUG4X!U_|`UAODqb-0+{G?HC<UrG1?}zq58HFz}+VrDaUuk9Kl|8BexY2Q)SI8|xukDASr~yRTt)SPaBj^?$ZVgEg3*+LXtyQS<^1mI3%0S*%DKr|XO>Sse2*VQ=e&IMzwxvvpu@n_vACUMo+vUpxJ@AyJ|-l&jHl>-pTAH4!I+g)!2X)g_H;oT@<&L1}-ApyFxjy?K2pDfN3{J<Lwfm8%!VcCWWe(QBSOC1rNV9hdIg51F>3Kc=8*Dsy!(NOX=Xwzz>M<#SsW{TW0m4)dU_CXzKB$C<A2-DP+Ip!is(ej%@mK57ZqPAl>o=F_qs4%}4>LqLcTgxoi2`w|T~9=cpkL@fM!UKPrG^pB8a!3={X6~m_y5~(<|OSuv2d`pKA=^%9z1*zM+a3WcCGWH~`OqURx0(yN#;LphxF}<wKE$969_ih`_J=9M?%>A$59`Tku*(Fp$WmiO-0#os44kE4A+3?pFg#kYm4}h@#jKWr2#OLW-4%io3s2*T|RV$P})OO1K>mu&}E>8`T1w+Vrf;-BCiPNV>>dK{3Ex-K&IGs&5<3Wm2e(efu>_<cm6>)|4gL=a=zy$S{E+Po8c#f`d-55dNzv6B1w&CNPRDN}RxJeUj6}dQ_I^(alz0Cx=wsZq~4U6eXHN30QdGullCdk)=><7HaR>^F3rurIY&A_yHZm3rR|0r#TSLnS0Mjo18e24Y#>Lx?+yut>Q4(*ee<iE+M3xhCf8Cw}1^re$ZU9YXP9-IPqOPT6Clljc)Brt#;x&XEuas8TpvvZ`Z)c_m!qBy0<UZCXB2qy+)2@yfb9SXe4@(USTzL^lSPs^lAYeLobAE4;$vaqT^cw))T&6v;ZSjBWYR$*(Qljn^e^^uW5sxCUZ_PLbiwv^>msmy6|N9axQ7zMT&g{@j2AvKh$HK(K??~H{=aiBoodZ-jPk4ehc+^B9x+~bvYSYbRPMcttx&uyeV*CY(Ouuq)b>&Df-x(Ny)f0;+pi2B$%2W^v{<L&Vy%YtY-9+KpN#_p@N>M88;d7UA(y0vBUBA7|+7h-o{*47W|-UUXEmWAMDfn3ZriQeV#X~UeS*8E^)^ysZrVK7jM*D!Y%OPNafb6D1o5|1wvFGoXcU}ioj8@)#7^xFJi=k>;WaZ}HY*_eZR^U(&WojuxfJ5nV1z3ym(31!=0FjMY&xgvsx3`vO5vN1ClhJ|9MlRq4Ue|ME;UW1e}{ix3mA?{}$F;g(Z4*bj3uG_X#cPNDumi(H13}^TuNlHP-Bq>P+NA3nAKy}!mC<LlwirYil9@F*%o7F|x<l89jl19{Ud(9Qr92Y<WC2PJe*BaV)beoEJVbS|ZHM=Q-&8V~eESial0H$ZQ1y<fkt2HdkAbd3~T;&eUL}d}eqPq~!KYVU(XtX=;zM(mZ5)FACPlOYNr#JX-0#P6c!VBCK4z$E(d4Y1)1ii+`ZB%XD$vHEFXEmu93#}TVkcIqcl+T+`ve)F(M90rxv5)X&#ZhJGX{#L=VdsJPGjk_MJl;rg6l*TY!Ums!{~vPXyY0k_)KzGzDE}X9t{?;Y$D8IqN-`aa3tz$j*ONO69`&m~*Yd)-A8vmZ*p#vx?HCT8rb(=WNRiUy8AE0w^k}_D>E%G2CXMAg<W6Y8gZvj7IGoDWjgdE_YS^eZ$fCMwL`tR;wg8$62^-GRqH0BS(Rc~00^W-*Jy?#jJxiQplFt38m?yA%*GN$7=pW(u)64a_CMZ@ru<)!2orYS277gqHwV~4;i8yAq6YcYj@D4f43naADQ%sC?Nkw-+qopiJ!StyIwoi(2oCRq{MU6!qI%o)$Kto(`SF6d3a#gVc4zDr(6J(V;LRD#(sMK~t$zD*HWq|=Qx-I0hWVmbgd-l;f4&x#C$lK_(#nZS&*DeLoPEevsbUhp$1Ed+3dyN2uzqROI!vWi`Ae2~5T4OBdS${3jB#9a>4B%FV32<ad$MUkM6b;hG;;T^IjB<Zu=jYkzoB(cX=S}tII8<ZZh-D8_uw&^S?d?j0#;qM*9T`5~1+=$sCwTWfTNs_JR-mGP1S{W%)3xdW(KP!nDI(apZw_A-T6}(X56SF(JphpmV!#}?H;Ak(^7-XD>j#9n2=z0%(;)w8nyT<>EC%~nmA{ygHN~p-P~`$jCQiLJ*LXD;BH$G9ZOhz-EShn5INmHb+F%UPc45$+eeV*+P^+^bNKzO!=Edo`GZwS=x6Q(!x%sGNZxlA)%X3SVtQ%Yn62<G^yC%<+SRZwqrtlHd@P3h{E|{3D*vLwrz2R_$fR=j@);k$cYUrC~Bs)XB)em+WF{wwkJYQT<Y1A^qC7!|zt=lQONUr2iI@E`3b4R+tFRCLjH=(CO>J}~XSD+fp`r9+@i|dM#bXsUoaE@>Vo(-mK!&Ai>O$UNm5AUwR3!s_E3p4=tYT>gemw>qGTlRC0TzvLK?0$C;r^5mOH=xGB!#b;Qu@1y=L-ea_N=oX?638Jpt@k(mCI;iRIq|iDqcJhdmC(099!nPIIoKXKHFv-p@qN}g?6Qr9d6!pSW~vkV;M59%Ld|Tq80&DlsT~4ivd%i&x(N|wXO3cBA>UHMn^la~6Mhvjxd@_!L)Y&-C~^l;DQjaan`V2I5%bUcn<#^7l&8g(XqY2tqH%?V(4A;-koPcPFmgMNP5H%jDCG5}m6r;cb5z~k!ZL{hZ>%ilzpjnzki=XJdPF<g%UWQj&PF53+_J$Bm5nutr3N${BD7qsL(CLh_c1kJCBp_v0BE>&eQS|b-n)!b2)(-$79W;yb_HX|H-u&43uxOhay*<Y3B8}hM8n|@ANfg(i90N{_Mm%!??_Z;#b|fgdwq_O1x`Fp{M86*jv(`m^I3K;aLbNaF?6)yLlHWod@ptd(DDD_z!5W;ngN=<90p=b7I>ZK81s!lzi<WN@+?PzngYk3uT?GO_FAyV(lR~T=eK$juU2r^qK%2pQq$H+L*%=j5xcp~<a%FkE}Ze~n=Tq7<~B8miF7?#>4;#Sw^2CYH4(<`J$Aq^#WIr6fj^U0&$EV0U-$4NApqG4YI=}jj|IH%M)nv5pQAIrBja!6(H9T+42kTzeVJ6<F@ekK@~0y<d0rfwZL_6c%hJboo0Ey|tOE3idY}KlO;}L18u5P+hI~%<^AofQOs6jAZ)xzVgm$=K2xPaQ);!?d{u`M>!9;I2+lwO2f!f8(rBzT)pIdBMRksZ3fnDw{Hi!55o(qsS;uc$2mw|G{$zsbw_WpQa2F$XV0SoS}MmAn{#WorD<t&vcLsu*bz>~vjzEpL&pWeJ9vZ5N5Fh>6y3KQ_Wen*_IP&-OI`(+z)dB027HMzjp$IcZoGh&4E!20RisQ1nZgilV_3ztrUo$Uo%@Tphug>cYDdWf_$PC+!>#uV)&{?P+qNj>L_7ocy+wkRao9ld={ce>CbGO%5Na7U{e4)L0d*rtyrFL9&I3E5Gxpt;}xGA*Y=Ih$J1YDh8<)Q|p^K_x>}c-ZKJt@=K>ZlCkfqPCwO(b(z+6Hxv>caH{Nvd9*K=&#>u`0oVw#R03N+gN#u3&i7ZbZ99;dOGhYIk>~H2_(5kSBX1-Cd2S4$@Fb}*UnmHf*yVj#sfi}d42)5dA0>6eGIE)Aiqd73OaW+fet}GlB((_arFjxPCukhkqVhB;!hnVV9m)D@Cpju1S1Ue865k*u?I?h{22?NjyItb7TD;XwJ2@);DXkK)gBa&lA!k>0)INuwYhsaKU>r`4@ptxTP>6|up$LE-vDWh8x8WN@+uTshvBO@bRa8}a(MhUi+b~@I+W`$dQt*r!m?!x<ck30a={KO7Ftqa-Ixjz=u|Sy*AG{_&?3?OhDSHv>8nJDc-iUi`W0ok0LMH4k`_^ZmwVWjH@8mVG1(=QrM8^!x>=kCsvbC`?qXG5Z%zyw>q~{gNu2IvoDlp8iAEQLKMlo&rvSm3Fa~I^_kJx*X`+dFLU}=l7KX0+ll$gJ9@&_!SD+CHMXo>pE|bm5VEE8I@!*&xl4g+ha9pn2*qBS76Lxi|;G~)ajZMy`H(qTj*LlosmMfA}@xF-1xj@ylAoDx5k>)IdSXrOjiyVVKk_|NDJwm!JA5U2VLkM*H-J=rd8;FEFX#-Y+5Czf+Y)E9}Hy$(FPrK<dtL3tg&xb&YDep_5eb}URxg7)tXAs+(^%<*uX!^oLFJq;~&~>+vMgB9UpdcT1%T0FD<Nx$G&v4$R7t`uP8i4^fdiZO)a*t2p$NmeS`k9N*(i1Qz_D68n6{Wx%=f@4{n!fWu^#rm*EW~#bVATIbLjj3KY1#lc@-k~FXb5KWO01~fnC`{u4)K}v6Lu^SSDzIc+O$V^VpE8b>=cTRCJ@qIH)Lx{&InP&6bWJG+b|S_`a?T|bkOgGJ|3#Mk(mI4QHUbaJA1~tGEA_!RBN@1lvC0uZnHEBTQ|-z!S?mIvZ|C<$wFm=QhfW@rw6x;D$=(jL(a%S7%x^)UV=sk4v#*EeFKV&1dDKbhQJ%zAg7WnHT(^*L~w6s2T6c7G=f4L|8?nTiU?%Dl%HIPaFO?7Egdh%OWXF_gyywLqcriVNVFbI#*6y~iS(v_YS<^SR%(=w2%9(2R?`(cAB`gDE24^?xbVgnzH7Tz$dP=LQjT)PolSLuR^hla=bPu;?MOZ|1v=X0MF{q}`9PD;hNPxWmJ6)8)w|&<$keU}meq@ged|0vlM&dO<v1>ic>o}}aMuh1=EQN-Guy<uW0HTNf4802Vc2x}st(QaSWi|{!I)=2)q#)s!yRX@GWvH3Iq}93r(KP@k=^8Zd7MTuv@L;Je!Rl>(GR0@hzx~{Ua*Tavh|^9@rMkUO`^3@Lm1winrv(h^FHB231#p<M-SgnK&x(6G!xJPHw~;l+BVZPQs<-br*@KksSWZ`@6?q)G3Z#?@X&*TTrosX!i>pbA_%Jb;{`et+cPw*MeLbqV;`2L@=>3)Ic*lr4sp7$H@XjEoo($()A}i=AFlY<v!!*%?$SEoqg}xJ24J*inL9wQ;$pW1@H&v2_~v}Fdo?~(6J&cCc`l9%P>O}%QyO#~VK2<VFWUYF7ywE*(nv*Gn+Sj+@g~Ls>0AOEAJ}a+M5pSAhVN_P9_XA$mZBsKTpx@9$6f^-SfXl2K`XXLSRD9OUH}HSoEuI97kWy{98C2$fyzj|p~b4SZnHd1xbz0;9uM9iyv-w|7`2slCn8Vk2*{`rb#IG?KnLe=s@-O(1kI(a>Z6bdJ}B{Ccs_E#RmJJx<ZJuP2L~5oMvCmlxNxEdr8Hn^vCaPAfsG-+V-f^w`Ya(<d-6R3UvL&$qcSD&y^}xgrIo-d(f=#M+?u^Txq`?Wg1Dr@)B*UT_89{*k+4ys&V<2YYqHIR*p?hE5(oOi_~h`;|JYWqGlfYmBs668Ox7fFOFU3h3OG?ipcQLg0Vp_!<}C&&Km|U6hd-pshT>5|=w{VG?qae_=qPVMKerl7=F1}T$TJna#+8bhhdCx(l`a=>O@QQ{#BcDo4!-D$F5Kp?pAC}Kre!}6sh?F`^Hemk<-!(Kvq-ewTxD?4U)-%#l}_*sFXj+;t)Aarzhnh;lr9Cwr(7<;{VrsX;+*dxj&${ot>h6Fpc^I0=}Ua48$0pvJDV><-2L!!20y$iXoxw2K{CD<@BMSJ)Nv0D$jff<wRodwIH3AC83QiRT&sc(D6nO`m%2lg0VippMRX@8X!XlLf6iusE{8Qg2{qUC7Z66PMX{5%RyWl|3Iw{pgnKoq;Mk_vK_NN98@zs<Mu;=7KoePw)V4VVnv1x7nOtM;z|Ggz4Q*U5wbXOoQyQjL2_X=ibR_<wSUe`!Og=G<`*bOGFQDz5w*TnDOIipy;BJtfC!Zb>9y=c7hly41x%WTEG|;II|1)&W<l;HveWnHc>nX)fAaXarWN~J|xizoPQrNW!HwgzUf@^@etHc<+6wtBBIo{X}ZJUMAbxu4cKhQFQq&hUxkFeB4tPJY}J71#!;?I|(1|wLx>K1LUBE87Otvpw~3l&XG(Q3>D%gkW4M@{e`O)NkgZ&(M2Y~6f(UOy_L5x^*zA^{l3z*SPZls_mCy(CT3?Fmx*)#55UC+m%!|Bc|+{-Kv0(|)fLu!zaU=$D1Fs{8|<59WjGnp>xLXAoJVFNF##NeE&6Zm@6C%0;l5VH)CKN_!6aO%X-tf4Hj`GItcFXS<^c9umD~ZP>vA$a?65PM4znSRG7_zPFGt(%N7E>NS6-N;=?h9>Jdsy1nFwJ$W{t@DNd#_rMXlQE)KsF+Jlu{hP-f;J)f`p;aDVe(7G`pgf9KirsRr2DqjmUToZ%#9aCxrlOSgBkfv!<ldc`b5+=_UF_A$v#HD`3q%S>KwGWl{%#BQ#6XlSjHgCUlrvHRXWGZQ4=1w22e^jZa-@a2;!zmr<v3Txf_xww*{`b6EzGOEM?-5I2A6L{-8i7T{4AC}>U&kcIYcLa#9G+VI3u&FUp+eB^vJjQt}!DDIb9<Oe8EQ@NEg}gO%cGox3h1mKP2u|L_ryMpMBni#(|m>LkC=YB0ZwfQLO#7IJ=zKNlUx@PB}hSxa%NU51H1*5ca+g(eIKI2EP#q_y8)!ZlYlfL#@$NGCyqHIYv|3?XgW!Nfd^9TO3=)s-hxGn8+zvuU8|C1|iI=<oZa|YzIT|YKzID{7eheW226=uE126WG6CZx9fqjaZ}^TzvH!{p)DkO>T)d$KDDUm6=u2!=f)z-n+gA5-y_x{y#f;BL{5y}w~;MtvxxwZy9cEJN8T$|m*E9R!@Vj7$ng$L{}POxKeblaCCh+GYI78Wtk{39CfdJf|HgVe6u1zCrkRRgK5gF|+)5=hxLZ`l@w`N_gw7aN+y?w@F5*^tIgVbXqd~Q}*zBEDWVj)v=aM|$DvUSK<gaR;;#9=&2XF1`JZc-TOYoY1I4-qTYncAx;2}!J?y0jxtsU~)Q)vgmb)e;lzt|L5UhK?GfF#c1L!y-hteHv7&5Ll)29s6LuX2BYz8}ru$&E~stj^ER1x8)GI&bTWp{sA!#l)EsjcLJSGCdKFsHT7SkOCCh<&xmo)?lhKS!C)#GWheT4qRQxrB%kVHGBE-Lg+&EK1E`NGkGU?{Kn9ez}C<gwGBqiDO-zx_W+a4BZ(Uz0QO$w80r?$Bw?7qj~i>erBQo^MIHYCyAw!?3xn&%v`~BCQi)5N1Xf-!v7gg1Wd4~+DPyBL0)}T=zylJ7tkB-1wEkP`_Ni#GG%-8$EI4c2S~?8lYM(p!@3~P9Rgbx``@1+2vGd~`hzL5rYrO0-@n>z*Z>>!LpLRq_FL-sho@>1M@Hx6RW4yAs5z-6G;2Q9;Am5c?TL|ECtp~O~5U6-&=N|{q@7^`r!DWUXXSBmx-<}cOX6JQa(?n6(qzkSxb=E)!olV~6`Q%a=FLgo+4kM*3baVttE6je!OC+qn=WKITJIaL^SJ!d*M1Lqem%6P}nCCnE`55B3cQ$|YD#-=6JPmVEVm7kMHn?I-IUYXns?d2AwliIa6#yUk_l|x3vmoa2LkS?%JE8IpRxt12Qhn;wcWBi@IHVS!9<Ex8g(Gep1He)$A$PoA5xN3)Ft4;ORqi&I(co7_pzhs@DrM&Pgiix$kj=la*JML~)x+bqS~5!y7gE<Zby7^OIM>m-Klr%wZ!@<h^GYFhyw(NS-zk%sgrteg!fczlrQPex_-o9?*i82=G*P9eDOwN!V1t8@d}+1{4#=IA1h+D$^GReYsJ0P0Hv2mIQ2p4mm!obs&I_g80njo*H-Iq8)=}|Jryv^U)@`bBJ=uETPI3YPvlOTRohnR0sDgCeI`u9~mL}zvEz`;MB^o94S1AJd5*K&amOQg^8Nx8tE4i2G%6vFD)b78Qqa7U3=?pvPSh~HwAdMI{ixS|Gl4<jbQLBUXlhKysN6rf*Ion^aiQ(y)Q`dppUnJf5$x3CEE>_PLmsHGXGi7Gct4I){GW%#8o&-F#ES}LcUvNZu<Oz5%8n?o!_$3@DLVXS?B8=RtP(eX83QQ^iI3$)J+2rJ!Y-Qk(hq|&O*}}m&zyT`lr*tLRYVNhV$*h2?1e0V4RTZ{5`4}SED3-m)?S9pbhkLqk*g9C$g-Miv?*hzQ>tEi}_CmfO&*$(?fX307^uT5bZvI3JOa*?ozbM9OM=rDN5ALstT#xyY#JrXpq)QW(8{m9P6F?X=jAq6CUZH$dskjJ$wJwRAh^Zhez~|04f!pspdmFpl!_6WU!v$w-d*rf>nMmrE<C6sqI;Gup8Y;!F$E}p8I-zhI!*;{;R|5NY4I8d>27%vY3_mC04)K+?8}7v+L)vasUosbvZmA(eY~d<7-3oGJ*Ty`6z~wo>%L3_5k}#P@d{g&CTO*FWW+<;X2t<d;yOf^<mmDWY?WLIFuLp&MlvVg#w1d)`^Xci>T1bL=s|}8}h0{>+UCjWS@H;dvYlh4_r!AV6dk+ldT{O+IiW2}|xwYShA7{kCk)H=k9Z<t3@k9D&5R2u=48q#ylJp=NPt4xLeusl5ZiIIRzp6M~Ak$gOn55oW@dlQeyWT1$`o^AlD-7TWMNsSA1I7o|Py0|jS1|>rO>Lg(t3{JGXQyQ->+trgbcVG?qt{=I8<W=e;epiyi`jyW+k15FX<KHUd=yyxB<ZZvhKqw6nr~)VShrbUISF2TRDnYWD;oN;nREht8LjsdN%syOkN>W}RTT*5lyUep*f?l2s(}o@0XZzvcJ3l#*!KPOYg&tBhkZ4|)G#~Xu5@mr>w}2_N-3c!V2oh7y%-!&0g6(#IBq*Elo>ToKQ03!v6%91_eqj=&`EcgV>YU@ek<kCSrV)daC<uRcJ+P>`W2ZO=q#6n=>O}wVccIg=n|I+M`2@rI7raQ^~zQoR1D_E&*Op;Nu%RNoJ65uMO^J5Q?{er3=z2v|0~d%8kpud+BsKzF3-GeMU~)cl{7e3tD!AsaULh65~iiYM^_fr(XH{HdT|KQoQAGfUDlR?6)ze(0)Azq>Ek2IF_Pgii}D2r@#BcZ?Rqdhn5)uUaLDnlivqx(y?g$$Ly*FCXsUHNgBMfZL;6qC1l)nm6x|tNMKTKtuT-2NV%Z6f&@mfBdY!p;J(vxP?1*jAQJ<{@o8*<ETHA`-BZ=9M>5ycVn}=@)vD~P|twS2bmfyG&$XG){;Ue-i?tdFM80QPOBxyF=@wwj;&!GwMt??4whH&-3p<c>eAWHh-auN}XPI2ufNR6W*Mh7wt1-v?cd3^o}XX){f{18OVNl3rlq>yq}V;&kf_YNFWf;$&L$%eIUr5Kr@v>F0#krbZKC5A^RxP?rBp>w4ai;@)%0(|4>Cl71Brt^-wedX5V3q~oF*)U)|fZ=Fi0Wk5a2SfkD^Q~~o7v=Mi9rQT1ocJwKZ=Bmrp);|gK-a@v+-q9tC3Yx!iHZ$eEW~yT6xfUgnqfhOagKAKv0@ex4cQW}D?{Y@9aW&H=~}=Get@3R$GUk7GTiNXt62W~Euh4=(xBK#Hx8Iz!PJ2hEImW-swFmZIVZI3w`UJ3wp42)A(5@Zj1T4~J0o6}*4_z{Rj~=F2s;KM6R0x!kS)9Y((ng`9|?yn&T<nr(w=DTpqrX|XY|L;P@YomL#@F)&x)8V!WQo1>)C|xg;t0od7z_;^JF{`iZVY3$BsDMX*TgAV}v;2P@Locx0S+OPF!}|>RbjnH?ionZI3|c+|8Z%IkUad#q7A7XKSxpoysX=&sDYQaJnx6)<8rB<1{T$5bYw~i878q42Bp==J~>0c7kVKwl*7`_=Gl0B0>M$kHz`v!v$}@5I0Twi=ufd$vzs&>o1=_nDHl*XC%<ym~C^)fZnIaISpYNYe@#Y>RU@>%P+dEyY;OYebEsKOgCXGY}t%eD}l~JhR~#+$uC`Z1jal*4jT$<VAVs?a0tM5(OlJLE!(6}x$r?;%_wk!nZzyfoOPkQ*H9=@NLBddS@}GuP#5x9@B=4gRu&T}j^kiOnMPQeN%^K%$e(fJx>dYKw&}S1!A$GdU}2TffQv9R<c5wMRGoy<l~_FT1QnQ-szHiLU?VP^H<s*QqOmMpk_QKfC0N4pE~Zn%zRum`ZVA1WbVbS;Jf#p=L)Q9d1vH7#k0bXoi-R{@vbttr#V?7UhAgz&6sdECMa|(fe3LxzuDX;!cHOkH$`rhRC3`lC<0fE!uT)}+g-9ee0+73xn1$s?+GEE7@+Uvz7e(S+KE>fg^F0*9Ts9eLz*eWo(?Db@{RxK4uTT1}$(^W6o_np?&TGl}3=278kr=3>^Ex7P^nfY>^TU&sK=3TL^Z><1lT?Q^C(kG&QgU58Pjhk<07UYpoN3k&WmYiw8FjTwGd!N<j8&Djq6ju-@2#-_D9@20i7U%ba<g9pze;;E>%4}VI1c<jcb{-#6W=n59Vt@D7`Gzl2Y<aA0|RV!$`TF5QWOU<gJwF~IX|e!kAExyCR!sM`UOAWMH;Olg8mM<?}vQfTc6kf!1ZS8&Wu6*uLCeB#`jvmXCarL_X63=g^j-KFJCp9eU;HaC0Rf+<SV<n(X9zOE>X00p6-p{PVZ`BtIeeh^LR5Ll_TP9LD9^L@2b5ZE^$0|{OV^f2>_5by#mPVcW;o4*hvE9Q`#FpBcnD$oF)I2)pdW6o<92e=3YUF;#CuYPm*&l)K8W5g(lK#qf3`=OLW#15QCzOwzjVku=ReL61Z5sAf%{>av#qEh;F*b8H*n3)hkj-asw{#|Env86|hb+Zw!J$NYFXvSDQPQ0C4$MSAR~q0aHB%YtFnHuqV^mgPfQLgsE4`$PFfW3}TjEwnLFIERkMiB9lfW^4;V8Gtl{fcx=aUF%B5TncmQ^ktLqci6*_L7fup4#WYR{%bJ)8iWIF_aN`i8qqG5$!%@K}D#|LbVk<xlewEi8p0gsAPG!Uhuo)u=9mtMYg#m@i)Vl;CvtTR}H8U3#+eYb9!pSMroK0&5VprIEQ8t&T2B+{a2Q-DnRKW*j$+6h>rs;yWP?AFPq9lQ63CIb0FK|U7TxGYt*%o&n3~NLa)M;ywj9`S~rVis<MoAAl6nT??|A+gnY>d%H3oD8g;N*(A!!Wzxljb9fsg6Etirkm@l`r6VdQm`1ivtNPHs|pItS%f=hgWPfeD$_mqNJ)=2d#SS$z3eMiCFpQD&hd)Ka*T9HRU-^L8CDzFGF1t%#0BNjGmq0J*q~;UV^W50b*d>C%yN<eJ^iu^#wo8?QFY>7I^>wIA}6r6do_+m)pF>=%qN0|5^fkM=jN$l#@a(?N{opTfj~&LkfF;@ih*4*dz7ZoUhoscjlxX4E)SUy)FwjRuoxE^kS*$B#ej;#D|eI%J6)(z&sk{A&9d&7CY$}_DRNyElBH&L{4i(sGoyhev!2~5R7*DieXDjHtU5Gm_(rT2ez}e+M^9bbjSpRt2nT}4G{Zr9iB#48ZBmMZcmsK?k%>_F9PSlW4mFT>WLSGV1rfL`V9|Of)EhFFyO*aa2Nb84y@Z6GHOC$49-zES2iPyCM3)Q=j3+9U9I!HUA4OfK7s#<4x(Q~DI*ms+uQG>pu_}gVc(<JY(u)}cee)OkY@wRQ{5r7u0vawKX=7f=Z4Oqs}Dx0$mW^*J8ehB*p9?*0-4)gjCs#50Tswka0BHzPb4vWx5t{X<Rxto`VP7L?orZW?L?-wE;0&&dB^_gN!QRq&tca~klJ3K%*S&iAP6RabFpXYK`M&-4~kmIKYc)Ut4OnCBA+IP3^ZECebG{_J%B1hvC3|yd6tTP<22WI7{Bo-i%g@6??&j1FU&Sj5YXE3>1eSEPrGgkVy+4qqjOxr({skl$tr&<)z@)bMcs&k0X9WT(HnS<NltRXaa=m7>U<#2|CVO4)G|cSQXOCrx?o<r06f7#+G4ICOR@?U)WWV*9o-UtJ;G{i=CbnyQj}Fd1cV%ovN@ntw@86#rHQ>X(m$~vZ{cb$yD|-jWz9r7&WvX<P~)o|9~tS*5*ymNN>>yS^(_qWEaR(dT4)HpSgRag#sm_RgmPSZ(at=1JsNzj*RERLU5|l$v3Ns$BUT_PThhS;|2^ROwA4@N&|8z~KmMGb=|v^a`>N`DVDfw*ZI&JC+%;ic_+$w0&D=O>T**^eu_;v#5-cp@-`wBI8(;zLtT_D!<bmW`hhxdghK*(KxiAV17PRE8rcha#2Ge@Di@5mzZ==AHw+TY#w}2Yk>9c2Z92zQ@2huTym{l$to>Z<!JiIKM+160lXG`@XpZS~*iuB`c6WI2}ko*890bYp3NA;7_C?lr2c0n>MsfDi)jQcnTVt}b{l0)!nGDT&)QOTnvRQ~EiQGxf{;l+J2l!1>2uQkmivJQrWMHU=m>-HkcMZ8H;YK>&t+vxC?MSK67IkAWYtP@1ULm99d<bo=8hdqZQl+wvO%*k|c=p(1CC{oUEvm!Yg{K$ha-3f$pLjzB%@@8*T&oFMxK1;o(ovmnqDQ|s*3)ZQmy3?k&9FoSoIn`b>Q^JLhaYjqk3?!|+gLM)MuBzXNzZn{10GLeJ^^l9kKVvQ$HmKm;C$N)raUWe1_l3tiWydP&)HG7D>^`q(5!q_Lj1S(=2@R9w(Gx^(B#9U__1djv1F<ds;h|Wgtdq$p;;Ve*ed`9b--XS_!_4wAA7mi*ORYAw@UiQ-eVZs@u;s@TLpZK|iD{&|T%~_j%_1+}66fiL$RMzi;q&lYRp3@{#LQF6AqsN&S7zdVijA0Y7=0)YW>u}6o#d_72%W&dC}j$`H7Dqj0!1PDVv^eBRqAF^{+~aR`~rhD)G$P96Ou#qK}}BgzDXie5J&bsz7(QQ42`{(w*n&m<QE4VCW`N0L?(T>s908PGGm%-CrbloHq9<Te@I3g1ygooT_J+*oGdD=iB!B1Dg2mG$D1V~A;r1^yrAo7z?i-(`bX4IokX&Sa^bQT=9`>I+d)v9Az*a&59f$Ce|N&#MpMr(+0KV(;;DCSuskf@X_2l0le*gq+S@6WGPrGM)(b8L9~6>edc^*Lr+=@N(fh@MP=T<8U(dgFXD}zC;GK@YT$#4PKZzMelrE}lxh!)7Mm-|EN5vqjcy_WdelN&)LWn~aYl?jdLDmYcHR@o}_{w6UvX|Hpv{$Ew(~9pXAO-G-)*QQ$`B4hRG?7M#pum&#snndC!a=d^m@Xw0hYN!EC{U!oHKsT3VeXkZjuFk96suwBGz4vj5bqsjXP$9tXWkQDDf2O2L-^jV+!N)tA7^)oxxDwvHo@K!u;`#>k}z#J2ZuF9{mV^xgep@3M`(4sA|Y2_17=pkTN7*XFI^eQkVaD}##i`H+K35`X&Lz_#zMgj!GodIMFYpt>Aigw+R?1d+x-ffQFzvcujL&Jf>tfhrVnkOw6CnQe{kmR);IYp_t`Fr(uA=&(+nd6Z-G-)`}{V&-caY?Qgx^|`~lc{W7Ho!ki#Co>Z!Rb60a90GavCo-=qI)@0OD7f(g?RLs3VAAS^ozjG`e~3}k&&pJk;{mD>1upODblWlH{O4Ue({ugGIF?n~~uD5j6$N}7ZY^C)<gV%saJahSAH^ONNB*ApoGLS~yGYVQ0U7Xq%N!RQIRrB>u&xz(hIPrzN7)mE<YonqvVUj0SaYsqFvS@Vn?S0@I<A40}Uhu;t6M|8I&XJyF@>6IWIe9$Ar;|Nd)s`MYtr$C6)Tz~TJRl9UXx+kRm`yie)XM^wI@}WZ0UxRd1+_^_Qv_^*&9rA8nI-IvV+{S!A790?jZ~rvsrRV2L$#guFec-aj@EKomOxP_uE@LRMws@90ia*6~hV=L8*QZ_*SXCGd7v?o!_p1d2kf9@xBAmlJ<|B+9X8ctN8^B!>wtQ>_?Q5W`N%1sC61;xCLI($cVySChAPtVDN@kv3M9P4dhLunppBg0FlB`H^e>!75J~T++^1$MmRgQO{Rvx}zRRovSB9({UV*39yM~?6>2=%q@<}b{!Qqu8>aXw&<|4Ui%s*0fqC3<8ylP6fjFLhJmE(1vcb(iJGB<<v6g)4E?v!JS|ph0+>bMh{|trC7(bV>NHYe))qiyC-nc<Djswv3r9&NjWoiCJ^i__z63ki*Ou`tBLecaJoq;1U%%<>$<p*AaYyXtye$TqY8f+wm?ay0hLU9r$~JmU?2%$oeR`WZ-O=!=17b#*9~Fc{CxEKb$YXL{tzgRZd2zrk1GGFqkwAU9Bc>E^TSf>Ty@710j4h8r#))1l{h_u*1f70$sXCl0Jrx;g_4Wy{3?#mSQ)-zd_<?QO9eNkt-?XOb{LkPix7d`}Z1|rOBD<eQ0?PnHLz<Yg)nr`^&)SRPJVsF$t98A;og{FhLZNPOsG^*CfZnoq%zcxOjRc*F$!Pih3Oc5AGGvKnAZ`cp5-vs%)m>0-T0EmWf<FxG{4KCWP;mZ$SsB=0&UOd++UzVzqUM*T`xqRY}I1WjU0kqMrg2G-M7PMP(&N+IYuC$oy}xi<wjXIvFd{MDRnV68bS!eJ5y8*zWLscsWv@fXP;}Ty0rgnRBS)mL<8}7}PB}Amg5Xn;!VvWGty5{`$<hyZ$`1J<+0`A{j_=3<1nu;9U(V*L!FPXb3gZ+ghv1g($3cH{ArVQTPj2ouW5B!Y@!P?|%&$`3(|y5Rm!v7O`F-)<1H_n`gexAcX{#_y~T`7F66qlMkzM7*EW}LjP3PwT{WR7^l0WQAa$8nR2IPB421~z5}&^FvA(i0h)tk*ytXd<~!BMml1dgMzY@iD{7Xfs0Zcp8@rY4#oV|6VU%5>E^MyIgrk4{^3VMdL=ywxtH%iqk;^HF=2;R%m|u#(G}_!B@vgbxdd-26Io+Sb)^R>&W!nWNZUB|}DD$cjy+H5a;Z~MoSuwlcb_7v{nu+5u@(+*fvqsWb@aQvHTY1-s^91WHi76l%Puzlmz6*lj_ZU2U6uZ-M>2H9NRvS@c`Kx!lOT~>`I&;)@YC@_6V@ScBSQ`P+ar$b2L<jA5ZGp7Q4|Smm|Lq_!oa0*4ZlG&idDPIvRsg|d;W8ziK{%ec{{PfeJjYT^f)ZU8&1N<5W-c<W5fX2B`0bV;BmL^*jv*D~C2vO#h>IkN!+8)EA)JkOz*L}}s8uN#&M#FJj~N`drweNj1ABlmMLbO)^y&=Yf%-*~u@J5Coi70pGPnqG4=HhDQ;_G?{9rvxOMa*uo4j{P3MC05iIrk_ZJUd7wEW_(g0AtO$4=0;baKJ=ksHM-C&{|@(-$v+PphN_mIdWX)y+qGo)Hw(3&85CKZy9?bsI1o_S|p%>k!hj_qDXQ<@wl(Gi_5+`P?k^%!(7NRcs)WYJ~qmgd9flG}p{?g*!@PTp%x=7;xyVtjn_Lxb9#q9)hEV-!)%-6D{OezE=;t)D)qj{y5FM`Gdk?o@pRp!<!=hTe0%yZVdYFeKH4p3S534dwko5jVM)6Oyo0vD0Q9kk%mWPgkfb_C6<HBzLMk>=ipk|&`XFs{?^X+K-V4t?BN#bI!-`Jj^lJ5b%cGMm1Ns6V=#sZfMEIoE~Zf%rco9$J-bHa{0k_zsYAP^zK4MW9ZLyy&lp|wg@Mq_ge8DMG2Zo;f-&gUgCFgs+cCI-Fc$MD#^!Fh`ik`4B3s63m-XFHJ`elIzy)fdg`Pf{t<5*wg||_7@POQaNfg1DKY7CWVTpni^f4c^2Idx2WNX;lZhmKUyD1eiF+ru+RL|LzE(R;%mJ{1gEbj|GZn2BVmYqJc3y}*_St*3(N?ueTYH&Fj23FQ@lB&S&+r;loyM-^`Q^8k_L0gSIOsr(#eo9Z1trsf`$C}H-Bm6EX<@AB8PgWBpJ(~i9ik3VEk2HA3S?+@22>-vr@K)QN8~k=OR52gdA$RtX<1=a*j`2RS>R_2zU`HEm0TkG6AZ&(D1-XVDB^=cBuGha(cslF<f3ny0^#FtOn7w_s7w}B3-3eV0P&X{9bGK4tuVL>S7=9~;S{ExtyJRHV@_L%G$IgI_IY%S=2yFea64lT^(uI9EuALWrpUV!3PAf^0`x$*j{(*L`B*?tc65ya->ePfu=lGuFox`6hZ}95Vx^t7_Op;WyHTP$biQg!!0S|GF1>KKMQR}q02C&GO%`$@W_h6<`h5%-Vz@_JF+>}P2xCC{)@W>Bgl}r&0Ko{32@pCBVmI(7T<We^s+!vaTbcG#VpYt7+)+K*j8R#yfTkHk^%Atq8y8V<PUnfmh7fz$y(F|z-zJ(u(-gcH1o$NG?dibPF6u8}3{vZcSy>^QWM{0Sp2ERVLI58va`c4aB_in};z$kkeO9ge`()`++Eq}i(FlwtDjCpjGwM%7L-y{uVY-SdFf$84hplK{AsG-{F-{HPt*$B#g6cMfG*;gO5H&lsf76fEu#nXd*T+>4!Wcfy76ihtJfkbCcyXh3rO_;E+NC8WtKhG>Ee?wn{QamM|U|s|xfTXI4XPIflpXu_0#1*`eqW1xAy$G1o`2r(gG1G_)f93twUCI<4x=#@p289a|=qRi0$Qqid2xxG)Rs`Cuju&(+ATt5l5k&yX0ph9Iz_qvoimgF#ta$?CVJ_{49nR?0W80A02W#Mp3Bb#^dL{5&_grkItL%2@cv5OE85-B&%m0k(Ux?@ubAq<1Ljhe>oBO7&<#@CgW7`>^u|e|}B)R{LoYrSF?AH+V!Xf0v*W6INbDO-#Hb7H*E4WX{Gk~<4X_*rL@p=o<fC(SDf^_$z{IJn0jJQ%66X(w$6M^Ig%>%By&ulb%du#viF-Y*?t)2af>9STdSwzWOaYwMJAsKyBCJe_5XYUyR82jiVJ)$H1F7M<!iPuq(IIJ$0jZW7n)^5A*dNNUE4KlkkXv5u+;j%RvAD`#)F^+l((n&gv&Yt?l(yvsCN+vo*KAM#QpA~F=Xvy<1Nx`(v#V+~irrgaYp6u^ch;a4e%CL)wW^VSYCy*!#2Z*_kbh}%^$fvj^BEkPP&zoe=f)uo;GI>g!z~r08X=b$02rL4Ft;ijk01%Zy6gMWB1@vonrhGQuX+P-zp}-9+)el3QT5X3>Ko3actIP+M0Nz5u&RPwnW>TVtp&I9j+9{4pQK*=B`SOH@&ni~~*@R~MY93XtegRUjQaG?7v8)qT(f_hTWj+-(e+S`K$WlDfW|ijH>uWL?TC;pF){b0R(2SI8DZ16<7j_{*$Kkwiy!wYR^bPB^6i!}*VBGA5@i4}EN<9Ks0FpVDIXFI(EB@lSftHfp0C~R+5Q~mqoD35+!y%g1_2l>lkeFRC{A1>Tb`e-VOUI?>7^5u_>soa3l_exF?7IUM$Jxmn3Fi5gf3lS!6gl&e!sYkketu0;9G$T?0=ne`+~#(SvtqqgKF%TijkSyC#&sxyk)HkRdvRr(GZRW&W%Uo@I%aqg!S#^@uJ#ykB@PjspJf4^*?LM54rkkk_gG63j#++nraXZjr6k&Ozt41;9Vm&HsRT18e(RR-$IfU4r!br(XB1=F1}7O>6eX^4GIDYnzId~`CE;ejyRg{vZ~NUW)|H4Ji4=~e%ZUF#x8o7b3+(+sn~wl0g`>lrM@&3GdOKq(9dA13N#Nun7EIuQ3id@cj^yH(f>L*k<uCo>2`v)TpT42o0(8A_<pW%-Bz&;}&t*aW_H6=O-M92xsR~ogU?YicWa)b6H8n&FF|iI%!r>`O7t4vq9e@BoKQ#tqXlHr7(y^f^g<(mzXkny>(9d}VcNVjDlQEq~06-=%-rYY0mJ_Kt>UI@t66y2!=ur{@`)2mbodd%^zbD){Gd;+wo=0PmP%op<R&T>%`R~yYus$Jt@TJ$8D_?xZc8pJ6ddP@Ma}^TDDio&;CYib2wOHG_Ky7kwk11;_zbAf=oHeVxhlridjGV4qImCdPN@<GK)P0TOfXRrP+Z2~k{td35+Sx5dvR(&JxPx+a0j5PZ(Mxf@(0NYOrA+{UahB=BS9FZ2gM-ktEl}N5hYYfR)>-rmN~#)pxQ3$5FuKPUg~^S_zBQIux+LVOS~QVXCL95=d{d3Mv{c)C672NPgV~-;B5mgz$?;JV<vEO$SZ)BWK1cN7J>gv84}Gip&^2>Bra~{}41;Vxys7dCkN$*gru@4}Oo<PWmKTqXZZPP1b_n(}H$DMuc(cDb_4So3D))D>k^3pcXpUrItVSsg*eDvAY%~^GaoR6~onU5CA;Dvjn`v56$)x1rpc2#pSJPpYfNNvbuviDrZ?=lLqr39}u-2pxBisT`bpPPml6+yvf3jeumN3^*b@Hvz3U5xJ#9@uZ(8_n9gaA5FWxMKiR?738$<x;d#nU>+nZ+qMo%sr<IK(P&6l&d!kXlLZTa+%;&!~=WT|8&aqNJohWq>k>ZJ@e=?ynWzkM}e;D?2RA+>q=FjuO4zZW_63dK#Ja`*yTooyTv>f=lmS4n1*=t5J)@@{V1(J6~+9RjUIyW=$b8vaR)A4@YFY%v7_-gQdheXx-|GgwaKvAOvhJ@ER+0jo}215|1Xjk#V-H7cjY~l#))VWW&PDB8LKChJ9j@?vw2_)gK(ZeSf@aK%KTUaYl+ILck?#AV#aB!rT8J4irEc5u?Na>w3j&u!KNSE(-R9k`nBW!cZSZ!2B==gR4u(Tx(HL{G0Hm1MJJrLcbf`?Cm>FgSgpbc$z1{!E2|ae-lK7^ZjmGlgh$1Oso>&CDVp;6M!Ht)M50-VT*!PZ~|ybz6@j`Jg?ETMn_Fub%=ygU_?PW%39bV1<PeUiHr;el5dqF7dt^TnHGi-+p$aVOphlH5{IB%u{FKS2<UCOcGdPa{(&k<0hhupYCy}OVG^(yulM-KFvLfrYt+}d%7GN@mYm|x+crlH!M5zY0PfbGp-EjPh8*6IAFRCG_%jt=KB}<tuB~)N!XeG-R_Sw-#@Rb$XAuvNAl^3~|AEfqT`LgBV^MtL0}begQ^%GO1>aKA5rwo!CaFag2wK;-gm)27%9-G<nRg~8_M<VC%uNU&Le2x>kA{Q8UW;Lps4&?*%_>vxqbF82I0p9L(O(OVv>bOv1JXC_Uhh-#CRTjKY9Xs|r0r@K$Bf@CVHo~Wih*8`g2<Qu858OndX0r^Pcj7qu4x>dRE&7}XKA%cuaKOZ(R{h{ZlO;twpb{E!vKK#_m+M@q2pc;_-qRd69e`ZKTEUIyAac(AAib=r46nWa{82uJyV&iq-)A)5T-EefD97|(JDv%;%FLrD!z>_Sd+j8e_8ah5`uxZ^!<(hE5szgO)yq_d_;rRLsmbcHLs-$<}1Xfv(QxJTN-THnir%1T6DD_g>l~smImV|B`dxtf#RPyYp}irkc?Um4lO*mM;NS2o+r;xu6HiTJGKxmUyo>XnN_TJV~-#)#C1E=&Z@Ng^2uj{dsFaK9xt*UvmG;OsgjITVIw_WL_i}aTB<g(`IuvBwJ-d(Y1VZ%3)cAz=39V7jphVFHb4w~wcDs$?teC|h2r+&?}JSp-a&4CdCZDXi&}g-9xg!>pl};9l!#xPK;7H<@aowAgH6>gaKoXl(4mPWpK_UtJf+$L4R(8j>}dv1u_~qn3i5C$N-;?tS2iTINNtpWChmFl`DG;HBDKIpbmaR5kgD1vT;aiq#sNjVM0^J6Uk>`!x>cD^9)#!1G?30QYrX{WB&{uuCl$n__lH&-dkcZbKUPlwb|!?%B>ghtPcFT?8iF)~0ivz={Yq@f|7x_w{VmcKbtP?4k)%Cb>skX?`>6|gHdI&i(gbOX=Tqe2QOy3UH2GN0M6+E}&qBMbS6QD-Snu4SjB14jcLMu~XYoSYIofJIi1bIHX)6br%7{x3$!oE)20MN$%OR{+9^pN|v8X<QeKXv0{f|VKU$k@a#HxV3G`yf_D=_Kn&0Av0n__LheU=i&Qbk^qX06bLt%5sEoUdRqHncXhxOV3oOv*V`d%GBm>UebFVCmp3U9y|5;<Xz_iC(m|=!m7uo!GDKFO2oS?V$O`fS@8zM%%f5QqQwsqQ^0dmz$F%n1GbRx(*CsT=);)of-(1*8tF=i-CO=jDO(ER^otHxaR-;_bWgqT4i)qD?;->T8H_|Q`P<{x|5ay0edWL+)afc=aE)a?126DITsJQev=R`^s6D{bx9WIR1>yMBRir(iZoGAIG{q5T}B;!sXNnnYRJt`waiq=SQe-!zs1Ip^yC!UAuRCR5cmdk{08)f^2N?5%uXZo+vZa^ZgS#HFIMjeEIf$wP?v86mX^GeA<2Sy+UXd~z)P}>>1Ut1w!ELN1z|ZR1%=5h4H7I*){ka_q8Z!gQKB^?Fn1)LEq9wLVdDe&PM|s#l~!3IYKPnuCo#L?63vlp{d{wV<qQY;$qt2!U;-8J!1v=tn?I3JxEwJvd<%}uQL89(WE1DZx3B#Y2Fq0(hvI`(bvWxOsc(EgMwL!|3sEWV1s(Vn1D&0Kj`27bkZ2+tq>VGW#)o*N1pONv-HKw|2-IEwjAH=^h;nU2QB%%E)}((00rCMcB?p1PlnVMx{s;sCfVdi0s$?N=2!mIBA4qQn=+4RbnRb9OepFUL`6>?yFJ+Q(3VZ^+09F+5<ict73Ye0oY)g5CqmGleRd28nva_6oJQ>TIbSRu`Z}3)Pv84=j<`6?U9p0wK1-hQAM^Bl2JfT^@Ro-4MH7CPuR_F3XX~VPyeZQ80>?V%p$fDR0RY;dWCluY|)4jH`g6Uj|aw6pM>LpQv?J&&#dYaQRV>7azsEb}}!ppvRpHV{Jw=R=gqJqnJXU0QTDROGy>5Bly6|g5o>n%ou<-tcoNg*IMv0%W>OFSvN4vJ%DnP>?!64(U>T>T&Ie|6M7i(+yOWWm0Krzf3vN?ZSYdO(_*#CQneULWu8|KMR_zslalRy%@#qoN}5(B2M|&QhQKJp4{Y9%BlWmjV@ufpwCb5a<W`(`mG}A;TL)2mNnc45=XOEC;0ZzSDLMfuNrcADm@{#jwU9uO<pUJHrvKs=>2#gYzNd4S<MLNJcme28TB5ZZfD)^J0jgvHx-z?}922lHHK&zCQ%X@W_(bX(@}jBRCk7A*{OP&cn&|jipe=s19I2#DP`2YsJgh#6BTay(><i6#1+*V`mJ?{*=ZT<HOvjd`dwh^SCL;J*1%Aa;wLX-8&HTsPi{6W-$Y%3ecE?Cv9;39HR|HKz#I!hxIo8X9&K-<wV?@0|R!DSW{%^LcN6-+H7igDlSWt=xkhc943%B>u$hLdP~v9u_T)l&m#X1Av<RlpFz*T?MnsFEyO0g@g6HJTx!@2X}!-eVeiAO6~Nv1T3vSOBCVqAYM^;zy57^$k`|BBmGsi-RVT}%Tp5A@53Zi@R1Z2Z@1I1d=qxiJmeSbZzsE92<&6m-AHK><>j!5H7Ub6r6=k&v5MZ!LZiURn7#xF8Vrfq-0;0yDod&$#EQsR|aTsqqnaJ*BPJ?d?=k7I>%rnP}KuY2#;Z!=~Z($O;HkjL%>}C>{YFd5-4Y>MmH3=x-N+L9ggdMBgbz8}2hOo3o<#qRuJzpqXqG^z(8tX!_gJ&M;5AiHdFxTsEH<tdH1Q(k&tX};N)y$3HGi65jgjOJcX7{))rU8nkR)WL_^xgIAV`|%3Uq%A7?p0oZ=-d0zUWaol_#&t)Th=ah48EWM+}<Q|I_{uFoPo*EX6C$L(<Uet@rWC|puX)?yO-A!cf2JGzAhw5L)jD6!bTY7jucI+VP>|`5RwGxm?X(akdK43mS1>2P^I;<AntV>zK<n27BM=9`7XV&&Ckz=8gU}F^f>R28o}!N%aW5ms+_}K@H|_aW?;hC*C%e2kK+&97~r3~bpSgXSQr3b0nq56W4}5FlYh#Zj|`3#%&7QK7_)vqY?=^|4uG3IFp#2fL7f=bG;@>bIxBW@zU62yz(Ah!b+7G+iUb2)F<x?>EI(RNjH$imQoW+Cq^UCbl(;szF$%ydpLFpqDu7Vq?M7`q5Dt!UfIta`r@u_eO1ck5irfL8Yf2I-;jzgsk5Y1^i*>S+qUm{R1I-tQ)_;Z>x_y~?@Zd^VgA!FFO{dnliL-@&vt)K$+aw5l$});Tq!(4@r=VDo5?iD#%HbCSimC@Leh2?Erdu7D#zjM53gmF5wPAM-Mu{6u=Hka4Oj1T^NqvKF!{#bDTtk9o*Zf0lwoHh8=3qr*P@VYH5RW6t^5Jq?&tRvjFwx?)S9Muu%@qGp4J$129n@36Js>yw992(%*obhr<=#sJ_VVv)j+dilVg=c!LU>|D;DQcWK2Ep}pA6cw3?5X%Ayf#b-_)894w~GsY(o}j2)&I1;0dVDM-Yg`dE;SpoPgq&_9*FH)Gz5LfMs}UCAWZ8AtBu;qcjihTUE>HP>8^)>TitPSchDOd%))ZIr#8^fEG2Q@FVaE9m)yWf3{?4=Hy#gs30=p1nHWVFO+M&5zeNelcn#VXoH7oTVey;-}>;$xJ;r*=@%0QeDE!sVRMCLDUbP;PeH%p`PCw31<IzZ>F=5~5>0`xricoVIeW@ekPHa`NO<;zS~p2u-GI+G2-*Jm2dDI_N|pN`RG2c%WWBR-%)xo?WVQC=gG|4&7Pq$wtt+dsO4TtMK>Z-Wfm~Uch~&FFipUM2MHLVZG{sFJ%bn?Thq!q!Y^YuQ_FP=if))vbMmGO!zvn_&{I@8~t(ZK)*~$0TryXg|9bzq#kK&YpAK7tpSGq3G2ZOrGheSorG|~tF0d*F8Tol38<P|P2>!@iis+*7`|5$;`O0x149AlHnqu+=NpqfE&W*t%OY2jBV5w$F2q?oN+L7k!syb!D#wvFRKx5?E_9PQe6JgI-LAOxDNgYh^7`P64OCFf4(QM236M+skp_*^H|F+THB8yR(uFfmJBT1o{r+$Av(w-Ysp=4Y%9Zr{1()6LyOBdMwHP`9<>$!EoK_`?#Zw~q2fB?@=5vLtbK|HGK8^7?A)-{w!jBx+a|!K)lkDW6G8S*9Rz*_80KyCrQk#^xLoEKB+h1JG?eHXaVwj-J(JV;k&e^R_`b%b*&5gkAJ9#YrAft16fcdm&7mV(b+>%Cr}#^-RfN83#$(Q^z$xSc8pu`$%sd@KNf5h;|flV(`}dE^zYW-wAT80=XO6p6H90nWjhntxeiKS@y$(kqQ}b5Ulu?+)De>rBd$PIi{sJ4j<W~;Q(fxt^!@E8HC;|!e2_W3Z%f^^qI~4c@5Ls6a&IQsT(COY4IxB2vzIb;Oh!C$#g~62;g-eIfNV9F&!OlBpafgOy3H(?l*_CT!sAXL=6b9gY-P%sm@H+%FGrVR}9XbD+2}-H}DMbD55xViXl0t6;dr|8(}GlanBF32C&x8XBj?p`!i`yMZ{Nmq<C=x^}ehhGws|+C0cT~sdme>(3+{er6V!KOQ~+k@JJbECm>f`a5|$Qo0b&Vrse#ywl?o&GX#C)S@7$RXM)baiG8OLc=s!TXcuWQ>ueAUtAjV&?+`YvEVVrOV!bxtsC-u;M(D?b`X!(OcVD+AdOWcveZezjUpHU8{%8m&3&Ly#mm2P<8f1u_F@AtX`98C!_mIl`Fc&L1Dznm<6<1t~D`4i81BSjdq|%aP;#(69lAmG<Sq_4JMC=_%!S$PVQEf)o)fA(o)q>MBU=I(X0SB0fXF$1>*GSC1mE9E}-Ix~4y}6X*i_WZc<&|3Nh+mople^)zgDLp*n;J&AQV{)E=VkHq;3@<n`Gcy{2eRv-m(D*)pn>a*{ocx)qrqUO{npZo%)^8m8Z=A$v%L6R-t1;S6Q#+YF{{YPf|jrzv*Hi2sCJ$&AEjfeMA!l%1QK+;O+hmjS1>6bAVTQe(A&aP=*|C5D3&&o`@+|s2j#<+x<SqNpEv`<gqhC5GZA|5Xt_s+V(y8kFj$nKLh*Zm4z(6;GbR4?4SUYy(Muk`;86%koik_h{j_z=3$r_$ph^3*p*TRg8Nv{M(G>=?@<yh*X}JlO6Ssy6$^miyW=b;aJPJCvyz-V8zE(zkC+fOzPVXSrTfV(=kQ5(9vRtRn*Epf5z$)|VJ8M&#hRX%E3oHSK!Cy}rhYM1VFJo5pmHyHF`2s<)|IcMHE6z@!e(<Ek`nl+h<B$ivs~@%zN2l;T*~mT9F{w7?Qg#<Il<K>LZ5j1{!S!)%iGxBO7(ji{h}z>hnS{sV@f5)SN}x+EzFxtQb0gW*Hj=C*W{f#IwekqqtMN~%_{C`D-*3a-!W(7_m{T2dX4FyPF=>`Q_#he#iS9f9P`v@P&JF8HfSxen27{rsgVxFjO1c^|eunAh;(J~9)db(&%~uuEDtE4}R4jAsrq*Vp<A>(%>19V&qp<S@iO<u*l?LHB1akj3BzYhJ;P5(u6p0SDG>M){s!!)uyAP-ioHE9Dj4!=<EURunGi%KWTcMS3t|;ZxQ}O{5V^G9EAu$)b@)h=K8lWM%g)r0yNlt#Xu~0;Ajq*7n`enGvzqw+|t9;}RIbe>N2`lI{j-H-v<px6?BXQA13Yba)X~_<C%o%?!Y}fltIuCZDo;mma8~EXcYM<Aj!X!zBZ<>@H*U-d@yc1z9f_Qv-B*R9+*S>)Py>(}DwG$6YLxO!c#PpmVfdg7;Qf)Xb!mHc~6h7-tqXEUsXv4`)_{EyoWj%t=)c90su?rW;;THb*E-o&I9Et95H^GB!rn;4nshtAqP$Mb#SLW#q?L3DXEFNIhk^h>JVh7)QEAwo+_xlMH=FmnPt-1=vW?(nh(x*L+ebj42NU{3Lh6@D2acGt5l~6WylbXj-B9r&3zg$6fYeIc0T>*9N@5C|XXIh{@K*bS9^Qs>P<F;Zfi&kBGeutuuqu&d2|FjMB?6&C3TruBr+y}cBi<D8FfE|5|a@WG?{Z|f`8{+*Rwv`U&ytUdyd!O-|D8sg4xSEwm%Sj3xLm*x<()G}Rxv!vlvvTSG7CjJ!kO0!LmLoB5XVvvAB)@coV<^>}V;(|)^blbw_#!FLdO*;EMh)<?T}4jOT^~FU(D~Yr<aeJ}KK-{BA0nLV!P5@*THiv>L(yc;DYro$kWAKNd*fGSSlP-U?o)7k8paUZmjUkHBn~VRX=2Kg<+d|~4oj@H(#jrWx|6&or{PY8$`OHBa-@A<d!aIb-K7ys(ZMumNwghbfQ_dqF^rn!OK0_gCdLL?kulTvzzXx6^i8Kj*U}03F?UnI$c9cQgkhzR!=!7dF}QmsX%<ADbq$xRKH;m&3H)t!OK>Bj+QRViKSb#G)Ly^_ID3-ALHnOM|Ct{${^I4p2v%MR3}+lsdxQCw3pO_;vIvToU9)p04niDUg;494+saabU{Hqc`#`^#?<`AwJ9A;4fmHczE-z)4V?s7hVkXHY>go>nsZRV#8+IR2QSrIC62?DP#fQLq0UW$f!D2CF(CYYCn$A;(%<?O|Qwt8e=q7?#oh}=-FP!Sp+H|d=fpA{}%TupNp#~&8_o4wGumtc;$QZYI<#ARTBDqB&^<ujWJP%_C^E&0$gE?+Ccz#%xcT3=P0g0<gcIs%oAFgM*`ay{<r>)Pc#Rga-w*)h^c(ba7h!4XGxo()$uG?^TjtMNR6LxxiM$h&AtsJKur}LhC!n+=O0!}iawBu30*@pd#Ramred>gfZJ1ieYGRVp-IJ?XX-w+H>5(bCtBLtf|M3v+kc83&Vjwe7BIeW@kfWooJ;F~4=+s1C+r@zQ{o!3-9IN`t_f|hdx4!%eAqCm-~!UWhP^}<5-kVL8NfXCYJK4_q7uQpbDxKLI-&4{8|MlVUti!2xbC6WZ%m)g8e2yx7R8y2J|g%=D>1{Y{+5lVAngkEErp@4{(LRj6?yIIH(jpKM!eI1UWw}=ZDE}Nn{al{*=7IwXzcR0oly$j1PWm@c2tA02YyA82}@Azf_x{90c4e&ew(C*P#k16*08~}IYk2;vW{`+LEWWMkKWwSKM8ji*w03q8ecX*8>Pk7yE>CU7OvylFX*GGfoTE#*}AY(AT(PL6em4^QVhL{rGyj7qV2UO)AB=>JCK8-}ntqXMRz|+RVOP&QJ<$tw{A-4o;8BA=;;ZE9(R`CGy|G)<Z(5^fyov0#fNa^}MArm!9SN42Ns5#2=a_S=%>dVWfx|yJDz@R`2?lnxdkhugJ8_CT4*^0Mw0{rS@(dIJSqT@lrQ_MR<{uMjLj(f-w9`i%AX8=c_!-#17_XFZY3YhpU%G<E^B#}xepgU2r?^0?5&2w2Hvxj?^S^dUNo{8dtcrHnl=#vDHc9X})1KI5miy(B3B$E(^7YQ4<y_jdS6F76G8{@{-do79;jpge|z_hr)bz&r-5KD@nc?;BU1{wk+xKc-d3h`h4Q5~toe-T<O298AEc&k_Z&Y2N0(S3+APcngHThj0n7x>!_wDUn>2QaU#21o`B_k@%I=Ky<>OZHj+7FS`-5!NW`1xhjB5j3T1T!t6P1J*vT90D)Y!;G1Aog@QgPcX*Y-waYM6w{Iu^6t>Js;^>DRzTwV2rT?H@&x!@$UG+KnZmGIg--h~iNpPVntK^V72fS*FL(En|Bh6=-|oX0jKDZt1e*vItCf2gl>`EL%>BHrDk7-4w=f2>0f<)P3U}LTnk*rTKE>=+JLcmoMTQpaO)2SQg3O5n<Bu%;#r0j`W!Ql01d|qFN-~4NvJ;l&a^l(!a^``eW?TqPEDDbFiJH`hfP?vdK@F`pcSZxTMjMCee!)!dZv6s6XVo??1>=wDqrUD-m4OApODschVUl^>i8pyLb<WL+TveG%XG^$O0ir7j))UCHMt4i#QCA>@OUt^LQ}g`K^RP(L{B>rX=cSmh>DG4BjZQK5TM<9bh7C-fPuR&>cp4a?PM>uO2Y0W!ovZ^5Jf#H)c~*bg>$1(&^S8x~eH}viR-L{sx5TsS&+RXVqXV<>lys!z_D3A3@U>5hb?VY_|L;zDvU}V=>C?ni+&{f0JDeCLnV>zoSWw|?#3VGtn@obvhGQFgnLa|bzNY~+8o=YXj3Pt;6`7m&e+vzh&o-yJ1*#~7ApN5}6q*T<lN|>?y!R}ng%0#d&1^FZr1$Z1HCjgrTcAZ6N>h8BNYmS9J}GO9c2ea!ph@TI8qd(dF=uIgxVzrZJLBU73=D}}3$P88;&tQl5THS;DD$SSpm+C(LB8z9hgQU)Ml_h!cT{I5t!-Cr_)|gdq{;H|({-8x)5$KJln0_o#r1NL8<x8s_z&HHaF?x+0_@IR(mXdMYLaJWHr=R}wPQs9-EgIwF$cm4ndQiVH_x!u&(x5_3*u$mO#&&6l<2C7r)!rkK=l#u9VRR22balGmN1jR@KO%!*{i_^6K5ozHSo*i4N>N>47y_-SAfX3G;nGQvr@4jmWn4uxuM<Ttud*WL;p@m2FC8r5g>`URDZvd-)FUqq>L9UtwAB~;#|rlv(JOtN}C860Rf+T(*bN{-v%uEw=r<huTuhd{&$0Cmhehk;t5A*$AtP(fL?vZ5VfdTAklDW%-4)w^%id&ij89Jn3gWKqp4bUpNgh6vCac;MYJ8ygL*bb)(7lf6a(}(G6+7lnXNS2l;%ROnuDLGi^uOjj))=OkZnQ{Kn{lV4{k*E4(3b1chrC@fMZDfoPkTbZ;*K8WDNh)y1T7t|J~Ymdc`o7VG)8r%!%&Y6`($`|M)^2GPxq2cr%eAO4-tBMl=2AXeClegr=Ln#YTAjMC#N$7RxsDfV+U(svZGIQ}9(BkO8=35E6ZL&{$k}8&VBHqc9sdj%rmE?s$=fx;nv09l8z{b@Wt#z%jV&kGB+Qco|m%A1XAsM&48PLmjB+KSO|@KO(*2BzHxweV`+(=^YkO^t~+#F9lTCOL8SOm|(>IPHT!xLyYkOQERSnt`o$p&xA~|d?KG)ZMx9bsvvw<-)TxXxp1Y*Z|A=Y#j-0Do%K+;@cRA(Rha@C5re464U{RDECTG^Hl2A|2Qp1ZNw5a_$2e`-qUam<s=i^F3N)9Tr6Usq)cp}=hA*ng6(BDWhlDnQt0quz40~AKcg9pA7fs-Kj^MbVRVlcYGvQtDTwU~rx0odqG|onwFw6bLx^WJvNHgfJ6m^sd26@fX$x%RF|0hJD0;nRu3@Nn@Ts=>p7LYauRj%%V=Z!tJ1;|DL<#!}2g~DMVMjziqYLS&ppCI`RfzTcBE%W%UdbxsDon#d=;-$gn)4zeQuLCzJn|}GDHr5DAZ1_6F#$7pZW>46VN)MrVw8fSWRS_VZcQ2p*52&wn&0)~TR;rOkqZLQhh%Vd_62p#N<}Hwv(-Tc^J<E!wu=tIi;ljV?Qm8J&E>>s=#4;JB-RyN=a@1<$?pUk-3c{N#qMXL}u(}CL@M4jQviS;WZ#pxVLU9X4L<7}iBxWH$vA}M*N5EMZyk$zDM8h|4q-jO<t$-7uBsK`zO+OK?&~b!mbO_BPLR_f)4lSBE^CS&btkQSv6TlC4gW|Y0bUh-y?}x0$>6Os719Bz^trPpT&Vt*W*|+ipIql?Im*~eRwWm2WM$9m-)CvHt$d+-2v!5dT4Xsql<}87ArKdK<&!RVP02(OeCf&0iI3mV3+&<TrT2YRu_aSEqtLK!?aW<GX?Hm)ef{zHcuFEL5sEObx@JIOZNjX6X{tk#&=|`p5<2>BhA?MMq!}S2zfnI`t6@5gZp$X1izSpga=OSH`*?GjS?8i-VF^_7K7qd!UX_!_5Bc5s<wb5I37@DRxFi*|OnEV|Ji1OenKLJI#d3e%PfsM!Dy?y1O55G$F^+kh1B5ZGDxvT_|M2kCJyGH*aT_8uv`gajr;mnYKsf5mB9)$T^E>Aw2PuYE=dH@(x$e9?VoYf-x!R4~ej^)C1yXksfu&{rW#M`5qRXF>H=k(!tDwbMyFVa*P%E^gLm#0uXVmvq}bq<%|WO?STf}~AsS0&Dx5e?gGY|5VQTdqzn*UxxfBBi?1R8eNQ>EHwWTbrw8rdbLEPcew;2<C_`qJ!8MZ1p}CbZJP{0wbKK<Ek)qAmUF?&cv`F=QlNHRE>VqoU4vaNF3NrHy3!e+t^v$+VR}L$@qbJW~r{&q;edtQek8L_G#~X3nb5(bv8Ki9yC_N_)Qoo{4*8BC2-S-=aVX8smqe$HI0RCVC&k7n1nz)KZtELk218i+qcS7me`1*3JQg}5q={|24!P0lA1W&aM(?ccP8Y3Grc!Af&vu}jY(zE2u(k#$RxXA)Ys9f^U1fat=s`@bSS`XW;~BMwz3ou-7S{##tzt!wd!<NF`;+Pq!xY>@t<KIAc&jp<Ugap>r&F!DvVXU%S)7@oE2@f(EI&c;tvPJ);!$C`^|#sFFoyP#9m*UJtIFD!cV0PlrYhN56VANAk?=Y^oi<m5Ui0<cLOg823hIYt5kna3U~CY4qf@{VYA>u!zkWKf&5s@6V**-gob%|@s|6{j3w9r#+!(_EQC-n2y)po1<C4Teck~-DTwxw%1I?P&T(nd+0+ofMhvb|j2tzB=^Igyi7(9-D;T1KQR7{6-Y!00-!UIH<dfn;fvy8+J2r^D@#AR(IV8An!8E}P429t;jGA<%xJrvTlA3<P&F`34FcI5~*|w3Q5mMpa+uRrklg=e(>O!f^?c$7OQfd9wGG{iSU(s4<Y-~JyhQyWFR31;Ual@XzqR@Nt2V%7w>YOps<G-x>>sdh9Op(&$q8M`sP@f7o{`oqIs4SL81Dh<?tc^<$z3cBT7(Upru4Y4AWGjJGVl5fBimS;+#<b;9Rr9dJH0&)P!q~?nEOiqXpED_vMrE6(_I5ifkg=eOA|Z74!i2K)l+aOu5(#Nq6)`{2+25OEs+t?iQ*n_)p8A83*MNOH{7-Y;wfN5u$<kt{z`37YBh2X)ma-aH80`~?<<8iQA^zY0-3oS+ETG*Y%K>s^9lL&H(OZfqi#i=3gX9_ghf`F)!{ufIlsXhK27Wpw$Yr^ngg5s+h>%|Iccx-Cql}(hG5Q#+Q<J!jpEckbEqLC<KFc9x>kX-*MB9aEM2U1Toul#(68_-Tn_%%5J>HT6WpLR?MIIQQ+;-Iws$O#FG4{<UQ3a<;uG+~BAGe+Fs%$hw8X<T~_P4X`X&*<=j*;nLhMv7s{3rNs>;k|85()-!ztL#@eV}(a+O_CeQYdZ*8gwLVLhwRGQTJoF-Ev+eZBNTOtIVksFER)P#xa?NrEw6^)zYcDdk2I^hOw)qi9Phqepk;F`O07HSIJE)V4bO2#Q_BKB>_ihvK#u+WbSu0pi|ar5_a`8fy05=<QB*^JubKb5|mscg{YYe&cL?9##WjQOqaJ>jZaJL{v8t&2^b+&cUXdlkwucEP()O~f<VL*z3C}i_jM|}bV%LUY+k~}7&=Oe?(l2G$3v4m%?vV8f<pUt+<gz-0jW~Wn}j9M!B(Uf8Hh?hV&{d>9$XulpbxVdf3UjGYumpHAp{hjVNQOhpe0b5q!Oz$H8(*G9hS-rLhJ1ng);~`Uq!nDT*uzUJ6^PoOZCsj*2xjl<1DrlgWoKJ+=H$sWsvd~;y#jdI=G+gKAJV6#mmw+T{zOb4`p4|AbibET<~+&I1QbwgT_KAS_XB0c7QAsE6A=3sL0&Yb2aU#h8fpF&eAL(o_!Y*d`TuM9$yOzb!}g!Ue-peV30`rL(|5;9^4j&#nJbl!P;Coc5YxY)sa|vzL7;X?d-+8`hvX1f9Tn6WGcggLL+%^d}45)_ml%fmccXy_B*Cb^Ws*_{yR{lun>6+`$ixQT9^C?Tm<JDWItXCzs1Mr6t+#__&DqS$CJ`xOBsjn--K}?15%4m?1}M;j?baDp43>Ra(93+fqN(nJU4-1U4ZRT{P+hot+~KZ<7L<5lvUb?A`S?B8p6PK`<P0AJ-U&~{~60J1Fsor)x8VMmC%E-dwi>miDOCiU_>8MiQ+f<r9E$Hlgt64%CR5PXO^v|dbKQ03Q2gc7YGxaI#uLCPCe}R*pTiaP)ho$DUQ2%e6tdN;5tmew(AY;rb4-YIwlTi;$`M!^4wufJ9jQy9g&ZK5LTRd9=vRhnnLJ`Xpt&RN2{1rJ+JMVgnXXVJP*C`0oqeU5If+KOb6%_hs(0N8@B!bLkQC5s0@w_rBYlpJOq%$|KSc^I6{!Kv@>tHrIa!yC&?!+^KE9BVdF7g2>1Z@0O$ZKN~)wOy9mYOl}tdm-;=6TwqMB|2<5yfH=X<So^P^&6)&uHp#j8|HbRL?CvepzLSj}6&4NR9u1X%!>OxdoFDGrS+~Grrwl;ca6(D3h!KSd6C*^Q0wbnkt7CcbrVw<4gRNiUbrM#WdXhES-+g*EYciinbw{y~4r@Yc$1tCq&?y9tsyO+~!G(MdIA783hP8Y3#0O|By0#*XN7D<NJ!NDvbNN~l`RpI|;wVU@Om(f=%r>oU!m7(`GtS)<$Dq*Nps!K`5k9yVv4*MLhmD0Aer=)TAmbtW*2U<u5<?}9mjTMWv+kjTfy&oarpg36;&Pm~wK2IDW`2P{LPCP8+00-ApOl4$fXiz@U1A6a~w)pW88qKfu)%k2NR5oRoU6q_mYPmMk(B?pOJ1xCT`Es0EYMW~~Qn~4(xG0>IoX5(&ib9IZXe}e#086>(agEKNrgH$g14<8&^FvNVuh&MSO$fy481N(*G00#(+LGkc<Y6jxB{@BuM6acnY15vvdUcbRC`aq*o~Fr~XxBE8Dyh_2DoxfoEeqkGNUzr;Fl}HkGP8+6nhgepJe_H4oprvxPlwaVe0B6$0HT!VPj`3j?vsoXAc<R4z84AP%2|7wFxFv+iO3Uqx&uVy2~zfZFqx{^cs+|q0pWHd21}%mA7jo=s1^oKr+>)*r7Eo!Zyolops)>UF=E(uxLQq@0ti_mA}kJ(g@Bu;nRLRp4YKDwhW)H9>+H5(+s@{W<GN?%dHH)ur~T1MXNQ07^P`he%gyft_4KCIFUKyf+d946^6sWn_fpp`x!W$dIaRYO+mhS&KuWNa*6EY5hjji4e+5cQJrg&;L>Tm}PMEdjWeWS?h-(hARTe!|p7*ZI0#lqtQ-m;MMHXw@PD=hy_{(g7I+@cy#_%JxF#iAl4`+&oQ_ib&n#tIx-v*Xt4XVyVUVVSz48jeAs1k<Z60Lw*#IRvVp<TFKN_*CMsl46P&gtIlx8<$1c9Xjuo$%6Ip-+~W&xyf6&RZvx*S$&`K&65roEb9U(Exzt|7ruZtaKsE-eBaWyBlWiuf@O`BNNb=Lp*+{F}8v1vC88Os>H!Q`-d4UGi~IuiJsaRj2rlY$uw4>BKr)iu|^^r(H_Hw7Gsv|RU{n$A7KPII;0ZQhDeGn*#qY2kbLiPM*Fy^OhWKkBORLUE}9ATm58xC|H%ngJgpV8*5Y)<q{O77M5H-sHX<gnOrO?={D=tvEf^8w4+4$&z6QZ2v;gx-pb3`6tmOJO3jh=WlP~}j8YmKqqycFxltghDCw^P9YMxZFd23y}R4m(5KmkWnq{|pY=1abAc0sq7RxxC3H#`tnq0khb?!#!s;^e+*Oy&D3T`g@urtpIeSBQdaHPSHfkYU{+hdP${Vp|o!H;2(rP|aD@gyz>`iWQi6sfeBK<OU&P{a?H!78t)LxE93%Cj8%cLdpbuAw!`o2jeFtqW%C$1?nx1QW|m@TCUJcb!Pz;IHYr~sgV3gd=cGZF~ZVU(d`py^hQ=9D}0tVTCVSHK+~LPp=%i6Hq!h3w8g`dCi54rz4Ab8(P$1{yP#^8_Gs*cPD_9N979}0+FREoT-<=VMR(5=+6Q>ls`OAPekGn%Z}AU)DH%yI;Mg4qNG>=Z9WXORp$i)hkU<oUH<|g*_`CV$c3+h;5?;Vg8sUYs8QuZGLaztm50H>)0giguA)3OFn)CDGRB=Yf>Yvh3D+kXw5>n<HGopOY?V#^@vWDqFzF5RmNR{tnlG8!8`aiqXQelOa!@!VfU>Faj@%bVjd$y}5T2cwk6m+>+&}A))fgsKL=VSMJv_<uO8uQ=X^lFhKZX3ckg&A>T;$~og(a@dsb=G-?uj>*r4pk)*+>88y2H&ZS$y?rXt$hq=3wxz;s8W0Z>Xstf5%<(fR7KFZE2RcN^NHk5!;d`*k#aDOTd`Flao}ZZzt|3M3)?BZ-}=49>eJ)mmWh)8i_eiTFacT}AlkDTWoikJU%3F_mw%*I_gxQ6QB+@x6}WV(ACOMCCTaMKIkN~WbnJ>3<m3s2Tw2z19LvOcUb8jpe?%;?Kd9+V1;{ziG?N?l(;t9MGH~r&^b`%L^xC?7>@w8cZ_!ZF2T()<m-MPq7Aq|`U6r3iU6HX(S87Gyd^kg>o!+)(D`_M~a|GKluoA2OWw`2{<jUM0J^2o9O_|pTOG42DtzoWQZd=OraSiPnsj(2*tD=GG1MnOy2K6VaCa~neISZ^ZmE5iZyFz)qXidMaiF0J<i^n}j?P{Q%y?{PraYTfwxF4XPvKQZ9#d&vg08#_2KvXd+ED@49N*OE<LTlzh$}=CIt}dl(hp*)s{<Ls?c5@`!dvN!xmAQ|@sOm`(5+$(0jOPhdHpJAtURE|uL;;^3<;dm)T)}18WZk6FmDUtNQOwHWGBD^>Dk&ldEeu;jpQ|)%r}}f$e-%R1G2yQI`mG0J7+#(bycq!cMZB??-HCaj24nSBSK_Sm6Gs5mpZ`Koyh$Bn8_4s;j76G>d-|!-T}7#he)ka?w4?QVuVIupx3u&GMw#7Wk+EUSD-;8mH|q4(3UmISPiA)6#g(rd>r(a$d(<#Q=w2pG1^+Oxy;dMLFoePkBcaO!Sl}83=$I}|96|Z%8W4ZvlgPl~!~=+qSm;2b;6Y3}4pUji^wJS<yDUN~;|PIGU#qA8s783zf(^$)9j$JZqI`67gNtLf>^3tQJyPudC2DSqdopSRUzquHO=DYG8Kibr9HI&|W702Mm*SmCH|FDL{C!%rgoyE%_J%q7oCQ8&Fq#1b<!&Xt`aH*m3NNd}zqdcR)r$)>t1Md*TB!&wkljb(fC}EzZq**6T4haVg{eeJCw6jVO}>Y#&Gt0w$EnWeA%smivi6rM+BbkAeBkTXawT$e46E=u6<v_qy|PDJNL8ED(+9tN91I^BTVd$TF-w}j_cux07BhB7jqF5PX&O9XjI@q4;~t4uI#;<o$)C_rxWerJ6u?I%q4BN{R13;*#=J-fQ??PL_CrxXDneyWF)V?-VzJ5nKZAgrI+vT^0!{w3e8X||h1J%0ia}JuhE`|yZHPZo{8Q>U^bs$W{(e;_cx4O@Y8N))Qs6U1s(p@XZ&qhw#T4s4s0L}`=<V7639e&7XPKC1WCr?B(@+-6VA5H^-iElcHc7UUhJGCF5S#wgo}5Q;M#ll4_2$7dUa+~7J#ltkP|Ii{{uoP$4^@He{N#Z?)7t#OC5K3RPd2CpCb7rHnL+XWzv2$%@u*cl5+4IW$rDx%u8C!&pURbKSxXZlpx{AW3q5`YmdsJy%z#kT+!A)|OBKI}TYnfj3>39(?d+rkk)jM804W!*?`Z$-kqN!2W{D7>PIgrL0UR!PbbYkc-`Sx3N5}0}Z79=bRkx(aWAhn<Zl*T(ro6eUF`;+Kg)~Rl8QqgYvg%x;1|tKzO;@1J3EgpXHNkPcN%b~|zp3ggRf?mYGly^LN=J@IUu|#qG5*qc+galJchtAW9x@&qzi!O&o%g<B!t;A4bvN(qQ7UU?#5vsmwEFBN;b`f?bV4-)TGX1tv|No#(r3e-=RGhHRL}>v9iZcfPMsDS@9pHvC%UXnI_r|gM`?r+wc&rZVZ!%VIA)1&AT1-5Zz+4#JoKS#Pv6`#WmlF>;l~mAAm0YP%qY!G=?;E9$w}4`8mS9R$r<Bh=((Ebbxk!~Adv=oGy<PeGSEvy<-pyG>br3Y-&*9qMmT5E7jCfk6Fi<EjOfvrRkZJ6sh=M9WdaQreKuyn<VdCM*{lJaAngZFt?NpuTElM*mJ&X#rhvkiU_rYqqhm}BZkL!HZ);<vsy^0H3@OcBVDiB@$x)(o@i{-?Q@^zvCXwgqBknehk|wp!$7}frU&m~2XC4hIxl|Gu?jr@cs%odu)w)BNB42ev2aK7>URz5jWW_Vp?(#Zhm*q{&O0ZNBuKQ|JV6At6g=aRGfy7~PBC=KcL&kg{vQ^0iskU=HOKW?-ejO`U=AV$qKGH>Udt}M|w#t7w&~MxK!{^Dkvzc*FswO0Dz<M0!V8TM69;jGLs(#jzrf|ZNUGytbiQ?P}u8%F|$UhHKs*e0xIT4Osg&Nm)dg;7+cabYwZ7!<cZAe0Sh`6Iq44#p`K8eXh{zJi61fZo+O}6$4E%Y&9_ttIWVI}9pRG!{LGNQ@{e=au_@-Ttyp73j)7IIkpn{Z*4^WNS`u&8iOQ-S}{iA~SV7qVE#a(ax!K_cQNT;<F<%H`T|$6dRi*vB$D>OkojN2Y)qJC{|POz^K$4#n~6_#QH8;gV>6oznU*#6bGQI=)S!D$PBlY}C<hEbNFj$(vv@&Cun<ij+RfgpgNBwk=MA%XR$-e;sjM0_Dspz?49=Pm2igVX~U+{8;r*YQ8AkA$4X%NAA#nWC`koTML^(O2o7YnKSB=r2v(f4>L!xlDMD<PlKI)%{hmc(mCzM!{31McPUL4Yp9ShJ)Vr!in|z|FF-A*UK_*HHCuYG6IW?DdL)c-eia8+2}}u7yAh$|R3NQ`r`C~qjE`*~i*-z4$jw7m=>}l5du^vb6QYx0wiS>iVePzY-{n^UDYlZVVnOXDSAkQcf>ts5F$CPhYUi%4Ofc)TFBB#;07ldBK8FCq8tG+KIube})z#|-k+uURH2&f;L(Z!&A|>2WE0U{9g!eenHh`gf`b`H8h~2w6{aO3e+alm0HnrP5^d*OpO$;sui7b>uyV3(`kvl}8BToneP=-WX&%U{6C5pk4qm#SRb1a`f+ZQ8{aJHJfq>&vQ)J_reFU)VDvTg&~BX`(U$5CLfS$hnBu&i+m;W>1h1{j$EG}8A^C<dU>;#*Y4r<TwO*m-QM5E)ZtpVK$){y-}jTJ~23#VmD)__3F$;-lkhgktY@TCk`sY@4zRp9oSq=|C{OvSzW9q0<{Wg5mbfM$V{hD(=O>n_=eIJoDx=79@J<{rq4{4km?BS&t*>lQMjHU}J6D-4v=hn3-0q_3jfP6uX?5JN7Fel>bvMi0?Lhdmlo1Iv5J;V6%ahUvbL(A9H6EWP9&s_|%Oa1aA*}Dd{oG7ZHBjy{BN?;qiy-kKn~I;JSvgKn)c2*7c7%{56h0*uWSd@5#n>eGs{n78G6?r|5WVNq%hg{dzhCz?Y~hmCE8TbiD5PI^*7&9qUd-g5G5_rg{YD*YR)dXXAbsO@0#@_f!h}87U$3fb1GXwDMOiQIovnhaR#swQ)79oO%FX)Pz}%enN!}mXb>H*C!b0hj{W0>^!9Q3DWOp8?yEaqo-ch_b2}-XWVZJVllPxK`BO&uOB<es4&4c?G%D!H*x8TuMa*pO7wkq2|)Q?SV$iIMIeu2cw|5465;s?4{@4FE7fj>Mn7Pzu&N&*#iW{?!J&$yDF<Z)nmfd1$hZ_oAjgy=u*#9A<p4Tc6duJGkQfT#NM*&|U*fV$+Bo=gAo^UW2}OftH@&ieuAsAWWkns8#&0!Z8CTjF*>Lf|I-XQZg&|{T883bmL;@Ys5?+1u&3$f-8V+s!)>uzaiab`x;(Q%GQcy{Xo<G8-T+o+Ht&|f6!rH7&IZADvFh>6kxrz(J5p-sj)wlF$ya})eHE#?*TNKvSuH!XCv5FmE8KDcrNvXbexw+?=Lkk<Y;G;oKCO@wgHrih9chq@GM&Lq?>!25ItuXln4OE$`E-MQ?v^InOU9^OFb)*FXnL;^|F0z(n$&6&~=ydT@h5|+^g9CkcKA$JZqY;)wUiA?%zB3nWeqHG~I{7B%icfhF2mbbH?{-?QaPsEj;Nd1*-31UUU?Ur8>=r;^#J9WSIbp~L!2!{=sS|6+rDT6q7P@#*15KotH4!GFi{8`%ax$OvlEz%uN$UHYq4y~8tAm3#8MXXAWN_SJzTOfhYlA98BDNMcRARw9l+X2Hr`O--1u^=_51#%j9t)qI(<z!)!=OlX&<cR&b~XLj*6i^ei7Za3Ta(DMgL#Tg#KH@^E0!Lx5VX*=?BGky1#VGA!4mGmmr{S}z>@IZSh?Z7!<RZlWYCG!tzdRrakaa1Bzcx%De$VB+g=eK13aQH>tTwM9}t{xt~aTb(g2YI-Uv?(eO!6_biD-|ZXVE?dTod<Pc4?0OUO4i9|3vR!&YHNsK+D{-;7ZvrpaE$>P1|q#Q!WGOaFaQW=dXXao){Db$^tfs#bWt!6;n)9|sUydOq+$=o$Q>PW^5o&x%8{t#W4P9C(!<F0Yng-j#SKjnUc0yd?V;sqswl9a{M_pQW691hH|kGc;U$ZmcYHoorzVI~O_O8JTgIrXpCr7Lq2=Mm#-JDbuBl{t3{bm1pW(JVZqJjaUrMPGW^}*-PZ9wb!O6w88zknSQq2hp$~pv1&D&rM^uFgF37p<Ig7$x<*CE+{Kq+5Z%quyPqcQrxrCJ*z?G%PkDJC@8g9=i19S*r4NE39x+G33>CW6O!`7lI&mG{+-60pl}hY_f$PYYkGv0*=)e1!M{*!12nu~c#t=_o7P9t?s>c{AUfnII^eu<o7peh{?@+JkbUuimnRe&-4=3I+MY&&DBAz?;(FzBb(h5etjcRp5@CaRJe9WkZ++{0TX{z1Q9j*9|D;g~br}X39obUXE%CHIu9SmnUa-QOZV+1D8@CPqVB(G}v`OTh6=$zOW+D+C<P0?;WenW7C8llrlb$}Z2rO8sD|BGP`(7h_v^ONR3u0WU=aAG1<Q^!24jTT){>I!pjSH%SMP7Z)Vjs%dmUj~r=aLtN#>-a!f*I44C*%4U3cP5X37&zrr`LU&H!4?Sn3KeHN=^F)(=-<tw8?<A5<j@LAo1$6~Jr9rdHlo8-Y$gB{NfciX9Lj!7F6O(3cGK;_$!)+o)=3V7Ux}FX`mIj%M^@|3XYXU4?MS~Erb}R|qKLN#Urg|57r@`n3!CPp*jqs##Oh+K^3xdqm@3K;<ffB<ql|hxmE}`Mc<`_PjCf3CDX$aF&;{ZR#z#+JdIHg;c8&W5PK;An(4O4GDIjBnln=Ey>Q!MZJ+w;sF#m%KJ$Bge*~)VX4=8`Xi~tNabNBFg6%goordHoDw^PN5uy2jo)RixAU#Eiu>@6mZ!bLNCT2s}WH1$8;<$!sRg=r~}8^Mcg?EK|&DKm!@ET&JeFhbn5*qebyrog<zmR*EVK0Dk^y<to0U6_$lsrf0CkF+Kq6)oIIU?y|PMsWog3=WBagp=_T$?dEgo=^v<qZsD+c*hG1Re{w)SS%s`<&oOGO9!jh_vfB$R7vZWw!(|r(!)uU;$%eF)9|Dh^`=SGT~XOl4eVd?_e{Q>wPl{;D={X_=!Ke}Nj0|J8-CW)(ONUxGD6BWCtEvN;Ug_aMiojqWBG{&O3@JdLqJG#-zDdW3vBYGP`!&|!aAGts3YKZl1<Jb?Rq_`qhN|{owWWNmXN|(V#5{8VK(S$fTW>4633+7+oS!2!@AQ?UpXTrrPUtO@k^e*Q(PmtWQuM;p%q`&AK74ZOWAxt_X-Z7VPYF6RacA{=`f1=;jT!FKX0UhUH3Z?vMts#R5!#eC)dKb8^Q`z%d6#TmZ^5vYHqSHq%~zf>ckiTl|bH<Di@;H_E;5oyV$g%Vk!PZ1TywC3}_GWCIGDsyie!ZpQC#k$Q**n4DfiE@{g1Mok&IvEj#s{KtQZz>F@OYvu|)iC~@)*6~0^1{y05;h@jM@Yh9>(ra%{nP-=6ev<CS769e!^PE`1ixnr}GqMTS@2iie8RPqL4jh{^n4w3>M07g}02jfdf1jj+@`&6ktS0-hEB!8GO-CRJcn}``MWgKGd^><nPSjZcIcz+#=p(#uNd>t}dF~{)b!b0`Agv1}r2S4~R<~mT$cBxNaa8M>a0r)sIt!a3)hmP1@Q=5AvF<ZDdxXR8(TcBuXnoiNwl&p9MTQ&ceNS|F&=<e5X1E9f$;B2L|V45feX8|$zcS>)BN7$Pd1hup#)}%f+xtFv=d;&NJ-Ty}yx);zzVMpZu|3(DdRqn%m0xU3=KY+NUVWu1;3aFcAV)hC1dmT0v{+kc&3JqMagNY@{WthFc)&n1QmMl}i?ANs(wAvL7=3JoUE~X?G|FAM31Of_Ph+ki;B$onwKv#U(!lO03&e`pQ^D(EwlX_y~5`DaHXjP4oT#@78(kIZ2D<soL&Quki?S2Bvz40O-+v6cFfzd&-ys|*7^ihl1$`cj+NU$cQFigG#R7yhRi0p9P;Cr244Wl9}_)PrbP2vn%0#T>)oX-IIu^f$kXiVZHyzq~Qq}uFE55Q?EAScq-IR}hU#U>OI5$Ft>=vTCkWc3wQCXDpm*QQPdFz2R)sN{1M*f>9>D1jq-mq5k9^{PMXWkzd{Zp-%W>pWD(r~nT91VgR`HHg6ARnb!k+fR-6yI+207yxtRZkUG%W7Y(lNvrs6cAx@Nla&iMgFR+BB~k-67yNGYsB_?T$hsU^c%<UcajLr~Ele$-8*iKy<kSHEt|oCf0Y$<w8R1~Q>`V+UHV6{^S=Sk-gRM*Y|43!8VHw1=rt`6CHEe@oa(*D{k%0%4qCqjp;X!pjPVhgtr$=)PE^2j+`IRw$)j)#C@a-MJa(A&i6pzEhepw`Dy#5Cv;myGqkjG-;%BOa!cQsWBqwB>+Ah-t#5VB|`Ez*&mGY3|B)F<j#yeZSYV3@bG6U;WvO=NZ_aQAw7<$A2(CkSnvex4eVU{S0fB`(B*sx$$@3~*kUYg`=Qhzk@y(OYu#2qXTtLOnC?70M`^`;5c=EYwmWu&B<oAvq^CL&<LSze}3E9$oYUfCdi6_$n)UDvNq?Mrn@rn?Y)_gL+j<;ftxDA7?R;AukX|9V=H72zc=c@HILno7qlx%vBBs8&}t4uoa{hSWX(^f@0~5Gg3s;#}9M92pHOfWGKU@$Vsmjtz`~I7#XEqLsi4~DaUqzSD#B31d#NXo)t=N*&`Q`Ot^d?!T~Rx6EW^Z@$>hM?y>uF`-zK_YmwPviK$wZD*VxwMz3Cbny;*(_XcBNSzRpONlf$P5N5Hh36q>$zEs*pm9_81*xfn&w*-j4V}wT$Zi_lN2C~W1Z>7FLf$_l!EP>`MQk_>yo*rQTK=9#shHR;|aEsE#LSWN_Ur)5edu)#4sz+*O4a-gjXGEcxNhIRUOf1dtFpc|?&_=`Wo}-3M5}q6U+r-_;6m7WW<9J%{l0`|*H_4|tZdGgzCjxETDaUP@N)f1TUsxfO5@KJEQeaUIv7Iaz>E|g<)^S^@U;Z9boqZKh%*-iJ`hn{+y8WnaNp=`3QvgwrXdWRJ5TWsd9vx`RuolWfe6WRsT2#w^TfqKLtyK-rXoh6_OWor;I5{l?f){%P-x@}!@Wje_cC|?hymBDr5i8+<LTfk+40Xu1>_&ao{C!F?9IiK*NQ8m9yPouK)qg(ksPQ19{00`}e4o#)t??SFG0~Ylw;-j@fsvNW;1VsZwaAG{KJz+8t=u+SLhZzPF=eG*=#fJc&TwTtBdS<^;}19?0<PDH>y1?5%@t#=<Vk5EKCCT=%xISG9dz1K+jJD*lE!-NZY>eAS--BtnCc0?V(DR==w$O|?FftnBNADuvtzH5(C<|wtsW!jER7__N8BO!1XM3<f{T*klECh1Z&n83oa*Zn<#t~x{-mgfS+s{{A$txHM%X2pEAzPZ91_1Go?IvobV<_5DPvu7#|C1rG6DDjE=U4@h#dMlki8^fLs9ClPI5{1PUa7`vTgV0O_881zI@S!7dM-9h(OoET1KKw?7&#G>xoQ#gy`1Hg`Y0{m0SGQDq})E5TK8x+=xPHw$OzK5WkHfKl)REO$QG!VgBs)Bld_q+w)<_btOniGTrY8#MC0=CJ*<+kXXI!c#DBuZ37uQ>k^Wd>tEa^K3lFb5bFzW&V+}j@C`yI6anR=4$!+1ICk^JIUbVXuaQqgS^v=RCa!s9!F`paPXTr&zUwohNhBZgW}4QxkP;Tk>lSiVg<WWmupy{39D^0PV)W1Wi@dR&6=~X-uCBN--t9TYCWu+<6!dspy8Y-)@wKSo?m?QHg?CQwdjSd@DdR&PDoxL)Hqm?9r9~reW6$krp@++J_T@)_hXR;UcXz?Iq!wv+&3G$J=^v5#X4{8Z%p}sjB}sMOIK%3X&8rObtoI;axGk@qWz(eZmR%c(h-Mc*-2kjNMB=D!af+~^;Vv4BHew3iqh#s&+vJrDCJz9Q(-gaA%2T7!Sp=592xl*e1?>&UKY)cPrR0bnJcA~vlS4p8RT53Lb;-NE=G;-<V~QvcZvdcE(*dXC0x)TaJaPcvxOaQ#yTk)3|E1%9mbIh&i*pC0vf^Uf#`gQ&2g{n8q@e0l`C6hK_rDiD736ircoBY^ET!cl2xLxq%0NF556aFGO66Zh#wyujmHMS1@ID9mprcn%!}9n|h8`D@62O&EhT9c&fneg!799qYOHxv^IJk}gwP?pSe}_-rFqhwrjwT|z0V?FhQx{+|003yPM~4DzwBeRg9r~@R{S3)&m*(6%C2<f3%8m#@Y*#%3!7ZFE*47Ia(dwlr(#pG(<{y1f?=SOP&FEj0e!Y2xg2yzOt`^hJ)HC-Ic1^k0p2{&)*Gb-?w=Ph9E*Wf^a4*L&g?i>Uw|AWB1RQFY(FdTJ_zhzEZVpIJ^kgerSJ-`6glTLjAR~N+6z}M9?yr&uAA3f4)*_+m)5IcaxDtBt@QmC9Xmy|%i<J&!)v0)|mxV{}-`-i|?0@J5tp9t%^e<^{DZCAPnnKEE2n*N%ajB6}hE=IW5BAbGf>S@IIURsw?gs(ymA3sC_)}AwVlW3f3(C(feE4pQuo3AvEGj@KkKEHj1v^p`G3C4G#S6)ze1k--LQa2sO$p7QUsHW`!@#B*3JmPv^&R~OS-gUxA&*HRQ!0&<f<-fGgHE$wdSkw}YN6E)EbX`rN2eh>>5j)hX-eZWg@keas#3}|BRBug!{7W}hL~z0!zukkn_a}Mf5%y(Rm&tI4XC7`d|a6?Z{5qLTO@N_J>KJ~K<Vhd8TZx*UX+!el{QO6wuPkJuES3aGn^r?0JX6VgK<`1!&ETp+2pwj2Tgf%lUS+#rNDOzGDcQ+vj$V4%Z5yJph+_Cfy*hYYsn-!*@*bLmc^iCguzT{-~@Jj=6xknzD_jByi))-U@^fwP(Pl$_Sa%e(<F>g_Za;b!brrmNLT0VcLkfvH&n><Ae_rp)TD{eHg5X0H?>U_%WiNsG!yR@<?xtva^jO+E=)xk`?KGBZa*Ly7sKpZNnZawBYNE_!;>CP9sWM0hNPKLgiBv@XE~KHX;TRfHR|_D{RwCv@f{qQtrxQT#^ouSbP*+SV8r{;*ic}|FX?Qr|DD5x%xZqKXXjoqEw=$2Zo${$35IrjV!XY^4q&voF#PVjo8T)4bzVG~Y6H|noZOr$4z@th`DM=RrhO<v78x`PkL3iO|DgeI>X4W;7!O|xMS2$H+L8Lf?J^Ko)?i+o!||_kQ!Y)|!CB<j@qFkGtvcLeKSP)KnZYw}8AAzFW1zMi6{Wt5PCDfi1h=s0_?Uykg^71skzWc;dAw<B7AXnz;FN&)PfgOY$8ZznFj(x2$Ih}FrA`ZI1Bzdfp4P&~4qiMb2H9$Uv>|CYp&$+ZEJyOo|H=&270VPdBd~*ZcjNGJKOKv`aa2ZxA0J{aiEf}<ng3<i$<~yE_9<zKIa{1fJ;~rPGQhplBLz$uH!Y8mXeR_BD4;0v5H^`7DoD8{v+2y8BrF{oKpj+&>fn7CI|mq%2S0o;-n#cp#ABa+z~-x)FnxXWCODZ3=#PwGF+D%_XNLCLDJLo0(WOa%j_(KqsE1r{GRwO_U|$YInzV~-$Mo8nQA-l$9eI#F+a}Y~{ECrY{NnI4thu-6<(QEq7bR?EjCdy$+T>S^3*wrb**OeeQ(lplax$F#>rhpf2LyeD5^xqMOutQadmhqT`lv+6?s}n9Qsmz?wxwmn6FNjGOrw-B#B);ermiC$a1*(rEMF+mS3z7`EYGQK3fwh9gQSuVa#>y=FyV(aCuKHv0Ym%OI;FJUv8xB6X@8?fQ5iLhqs++fdO+QEB^7SP)kd9IxWLH2_4;DGR0WA~Vq)A*tOm0RP>nhvh&U>U%Ac2+gbn!%biw2j9by={O=BvYp2~?uB_%^PxP>2q|4Ac3BUQ%bR+S3zjhNjaS}sdaft+9OWu&qeLG-H~5L-}s^#LbOcetJ?VCOl&iZuSZmyaXWaHbr|L@B@qng;>C^gw!JdREA%%}OX!cBW0TB6zaVX%$c!LH#Rk&GqTk1z07WJ`jHY)1Z2o7d%J02WlX(x>bMZV68mCtxcf=CSWT0<H~PY`XGlIi;{*ZMw<Spz6AtI(gEGaAq)&0CIE9mFHpG#UEo$(jU`tNUQUn0uTMh<A=#Q<6*&WOc{<%BeKl^B65VG`ZqCOkxI2eml$J1>;Bp?`pz4jHQ-iL(?Zw8pQAM(8vTepvf*>+@DK`RVqInYFjQdU;Md%@#>Le7#JE=&{BYAlWmEk6Z%A`F&(sb1D5_cf9=%8q!^_`B2%Q*#d;+TCD-8eNq5-noeau{;s3=ku7oOpTcG^Qnbt)*`lE0%&m*P*Jq7fqBLL<hlov=;)evRC`dvai@aQ$Lwm7L@o-qou)`gR}CRtl8UeIpX{hO6jkjET^*u+U$gkH#`TQk{WqX6KNfk)XbK|{+ML(X3DTNBl`D3;A<wQa3aQ!0m^16Go_>>tS%s!*GU1aCL{b3=3~_#Ai`t?6GMv-(JvOAm;fL9JuQMvVi6FAs>0X|0%$3BEO8Bw3QBTW7M*SbF<e<SI&@8#a{a$!^9_x0s9Rx`33VW7@3Xs`#su|>myk2%d%Cb-Sd#`fW35ZOSF8XE$As~Ek}yyVKA`M_>?y^(&B{Y<UjAZ4=NfPL6K^1t-JXV4Fv7VGx@pNon?VT?5{f!FC}GUK)nr&MJI2~rI6ZNuQ{pTtJMf?cI2*8}GPy(1kaPx9cgt%HwcJ4tNgL8;&%%WkRd2Dujw`2#xo}Vxb2Yy1BI)^kB4EU~lihwXZIg|<6{uE8Wf(FgL)cb;DCA0GH+MqC!EEq7O*#Ws_3BG25^-g(cQW=$GC$LR_|v}Kxd0#Mi?2M`S?x;x_EYJAoO}HBio})ig)zk%S$Wl>bj@Nt?D{7>*e-sQN6mkVpd-7gO?<{0H5Ju1{njkgD_}jgr@(<;J;&_=k8S=A&}uwEiv{Jw6A7W{#!sTv^iACJjE))JZblGw)>u~}^u<7wS71*HP7uB^sgkYkWzqd7CJ{`E-uU^?v2O(`pm?e<&%b5Oo|Pp%mHCo2C&?95=6_*Q_!pv?iCCTtceCxhmPWvkg<2rcsleZ;N<`{v<C#=x50;Hm__BLjXX+3(Y=qmCqv#}<!DP9xw1C!u;FFNa$H#*M&_?|DTp4pwo`$hj4Hr`Hr5J7*hNr*-EQ)`pzZl^&QT_xqHv(BQ<`8aydb?Ovr{EpkGf@phO7mN*2n3Q9b~X-XRTy47eSJbK_~+hn9@6jT)Dg-4T+*!9FbueYmVAHvT9{T~tVXiGsAtyLFb!3m5s*VyghW@Q#@nf7A5w9z1=`cMoB`J<2}a2@Yd2J!_W_1|vHfYXg2!~c35fT9a=t<h7*gi6ktz!)X*}RY>N2M~5|kG2RbKwP8StQCi_5gF1Z+H!x4f%lMA)$iivA~|yT%k76mXp^js(MWF$mD*Orr|QN-1qJqw&1xm*IEEYTS``bs~10sg&<($eb(5U2F@RLq0LQU#ZteRn>*W6bhf8KAb>g4OJ-v;mzXWnox6(tqQ5RiLJm#t~N6uu8~Cq8Za8qM$j%G9@0EVgePv)n3Sd5k-X%P`7DvW`Vv;x95HLpKYTefp5Q+;&+lkgclGT=+Uf>5*90L76Z`@BL<H{Hu3xxdX2C;3QL4H~wuDDH3_KFoq1W2RGJ&$|i)bY4U_*SC18;P7m!ph!(gNt;a8@|Y>+f5P<GwC=@Ps(3q6-i){nwx4obLTp%>1p{K;V;J72!`cxLJM)q-U|(s>{J;h?oojEl5A`#{hPF90Dkdo#drrt_=gyG7<9MR7}QvKe+ErXq;@M%9tTO3c)0@)J`v_*~lfurgM<tsN%c$*q{lxh|EbV#_w|Sljrq{=bonRb@`H#(vNVZZ40b~&Wjc)ze1FAbk-7Z&+!M(QBlb82C<`2iGvFnm{TMEzuc9QNy9FGY!C0P%mDRUnW9zibNtvHv@ST30yQW!OU&WG_8xbjO&RuB?jtQUb1>)etS3QyKF*b>B)YLEUKi-7XhiJ68H13mgc^iqI>N=@Y?uH=)p$#ElPl?!p}Q_1Bj8w$M&bP|mj9p<u!X=7;ZCQ_%-Uv2&H}b;No4l%k;UvXC#ZKTFtsy3TgZS*Z%oSz)F;`1zaP$}<0=My6pWU}@m4-lCYU#RICVD&MZFLxU1}8yxK+o$8+YV-OOh6o!H@zPW%P@!o!Al(9cDIBlxCzjQHp5*eh<6iu)b=`2ux7bshe1vBS>><j?5&?#j2WsN^?p*pZ(|mzfL;A^J-);ZvsUKt4B~S(0&x}JCIraMVx_U?p;Ll>&Oxgyh@2z<$7b?90nAol;QOHYAG_-HM&ctlf1YOVxe*<CsHQy3!GJ#mFQ8*>wquh3mF7rBLaUZ79W&hUMjH?%PewV`9j^UUPz}|DyzsP_eTmvO+a>_j|c!{&A8_0WTuj+<HoF&Xyv-}>;W2&g}V6};gXu?^i|7s9*}@fz#R+)PEyp@RSqQ}1`}q47cdqK36Q?<(VjYr-s@`5xAmUP)Tdt2DoFIxU`n#=a=*o9JcbgO0@;WYO>TjQTGAAPOU~!*+AqHP0KXkU%R4dR&9YHVuB|+v)7^z;9<pE}7E9bwUZUIJ%8;8(zab)>$SuUYK3EDPe)EgK*W#W_sg_(KYp1={+H3zNm9v;Nn+?k;UtCmD#U%O@&xWjQ>t9u9UPan6uqH#$iylRVow19@YKQukXU29a{~+R<;1hjS7ltv;;qYdzJw5l<vW%IaGab|4>pzZy|LWG*B{v3|&+-OBXbj>9BC|1bq9&qvu`kTKDXTnD54YOLX!W21E`i+gf{SS*;fcyc83uS1P}5vpe>pGGwV2#2ur;GFVri+g4$QVjg%AB_PZU(Rqg*8`0(*Z$40Q^=c7;+yozFnydj}w)S4U$v6_*7zr#7uZZo~k^i?3fzGd|G`*qsUpqQB!6oYzsS!>4$k_1BuL(4&L(ShArsn}oI_fHhskP^*9C(mMqC9NDkRLKo?vLjg1HM8It*l3%Z)c9;H%3H9+IK9PFQOOB3(h>5Sf{;E!vNO=4^xWA!-OpVZjXi$sq*sDQ>3e{osX7qVUXX(62QNO~03<PPavg&$>bUX%XBpuN%snz&fN>I9US1bF)cD67T&jLsud2-ZZ(2%E^K^4-nduU#)4gJ*j@JXzo6jC3DPD(8JbO=9;b5H~1$<tY+iuldW1LoMuBJeqSh)^w_b3=et7)z31r#=KCq2m<j#w@?vDc2ZlRe?ojIp8(kMEO6C@31LksHwmrA~Znw3;$QKQ!a8=FVr`8JaKh)n4c-9`RSsleKs{CS4cr6cn)1d$8>_4Dj_=eOhr*0By=4?ebekD)Q%FMrd3l7AwG$$S%Y(2Sp>wLL<T;$rLOk~NuU{w#J83A|9oNxbt9s^cwuNPLh<Ea0cAfcRg{LDU*=xZx9vXVI%?AIlzZavH7K;qIMY`GML2W`lM7G|Iun-wb=6c&=#a}xICNqs1(AZVI<<cb*jKx=pV&aZyhEkDvC@e6iEE=8kle*l%sApnY4I%5E8`~-@B(gjYI^XD31|f5ZohQil9}L~nRfpOxvKyN+COM0{55AhWb~(WkleA!lYcfVrG=E9(hm0@$XL$cO%<BUXW!HPN3o6UbI13m)N2m?ti(OtkUk0Lr{o0J7nKOBT)AXvXZft@3T04~Z!}fTf5=^UerVMaQnc^@;v9*=x1Y2?<x&sZ!hGULPfwSXWw2zAHIN@dHtyVtLBrF36W`-e6&j|$2-tm3ol76KT`AS{qcw<c<uj;gr*aUOcy;d8)U@8okJt8oFSVL&YUV~F!4y3I8A(eqA)u&kJ#0dbZEa)-9&vSfz<m2P(+KMfu1D4mA>#vJzM~8fxn~H9*!&ZhwMz~pS}M?^^5GkM`fVm*0Ww@ZYtaUMXtn$>JB|3O8|I0SbP$vb@Vl=(K$5_C`{qZ7Zl7Sc=0s{^m>3MurjoS@v>*Uu)IqOND}Idn%7hH`s8<-do?&T5t_jQ`?f#gdrB)JYB0JL`|EdWvz^*&Y(ncDw7E_NTnbop`p676FcPU5fQ%o`LuE%YOYg&eZ>&K$_5^1GS4p)4EQ;RP!>f+1MSX4M2S8&eV>B0bSjY)z(YcP;J)}W6Co*=8qQMX{dc>}cV5JLZ@e5QZ!fO*0elH23#YZ(?4UJuz$8cJMxk9<aW7b9Ux1`5Ag-D&|z1=f<tn&}IE9$a{()G}LB24^-Po|QGbSR`o=8X5y<xBoBh<I?lC(Utp;;oK1}bZf`*80Eg=eO^|ZIvRUnGTBikd#+q5Izg3I3Wvs4jN+(}Pqg(sDzP_AM6tzW&^1R8#2SblXn2wg((-1PNtha&bYlVKJbjj(UysYOHU$&3{rIH2qT~&96#x?bph;b$x3s!+Wt}%_*)%+YFtP%uRZ_6Pt?c{dpzC$~c-D3_aa??qccmuPb(d&;s&bV>`I!CeKP`D@&10!=C|_0*>PH&bvp}FbOBMUEyJQgHxRN>bhMi_}qtlkz5kaGmE~TMBS-YfYkcXi{8vOhtLYtzEjd)jci_ydJhjJQPK4<fFfH4RI-WYxLpuqMa8-oT)X{<N8Bi8OJQIVg*Ku^T&_(D2mi{8;~ARN09kRf48jcA>g1*+Q?0%1&Od_(C&h_T#{p)ci)Xba<@^v-NJhycwP;B5}nGVfINORKTQEFii(giC9TKPup8={tbN4b#l!`?wwZ7A=FN@B|Q&5JnQ;u_Ie~DavEtw;A-3wHKRN*|JtH;INY9hw8fBcyJ{=5x4G-Q}-nil}JiDz>(|X1quF_%6H0i<_rTr3uNTg$~k%zP9H=J$rW!b7(J!-PhxKH2?$4RfRq#Yaw_m<Z&vXOkx{k~kM1XQS>#pUm|76PyGHLiFZB;ntR6V7!ol`LO;L+5PL78$Sj{_a*fMgrlI=Ro#qMWxb|B-|g&Fw@T>%BlDg{DztI7-BB4&>q|Gg!XHQFO)NTroL7#Z?B`g8D^Se%i*$mo6hz;^F@ZBs4{uH<_1FAkKn0rM_(Y$$%TYR(kR#;c#h7{0Q@G13lduwI^S-bhH1T+(|6L9iG~hywPx5ZlI|7-um9fSB70L*F@#P-oG5y32Dw-~68TT!&vEfv$IRATfqK!^D%f-aKB-c~fr90NS<@qZ_ZHPi#$$IsBI6W<>$!UvqmX)ArC^^4^Po|Nc;r&qIft5*gHsplRM_UgZ~o9wb!*h;!vYzt^mR)?p~MEcyp#k<PB13Ce_C4|$TU(ukUIx|;GwV?}O`xHKfa&%f(8KPU_VDU|7@ft58Gh~apLz+jN<l<V3>ZhtCEPB3M_Jm|~gEt9`R4_xWAKwY;|8Zty~FEH|GADDRGfi1wkRu-5u4w^V?S(ki$XUkW^6`_hA#$7DPg_v)3io|sAv|)<jFL01we$SvcqMxtww+3LKf7d4}xb(scg}p6JM6|`hOIpk7h|v%V)|D0TIpbd(U@D|<XOqX%AG4)>d!Sf?U9}Hq+wn;)7Fh8`v4%DGh#Q%gpr9wQBz0&67Jt2nS9%Fnb0ESwA(UaLXVsTOA|~)aAT~{5f92;F00bVu5m9+irxK8?+Q;UNcoY4sQ~JR4lWreZOZiNZLA8NL#TBYy%WFu{TVwz->#hycbB9?AwGe^kdxcT>;1sTx_w5@SQ~M|ocIIUhUklpQ&w1>C)qBXoZb|vm5?iYll_uL&XJ4>Z!}<^IS!!NaIzUw(X$sGciC1rF1=uaK*SuP4T&-P4uMlk(BKn3K=U7cqbiO8rR`oEL226?U2Jl-$(8>m_CiR7QgB}~2_y%N3>PC_zVX0dQONmkEiy7fYvU@e=Xt`(ud+X*my`MYfqq&-?Q6wuWEpLXi#uV0)F7c$5+PDCR+?7}c?Y328H%z6MbrIlRwP?eeSC1OYL*J~KzJvOKsi@QtExp0AFE=DU)K+jqR7x2EbQ;e3UW~_%C`rM;5iZ+v|9g1lPFu;VBdF4e7@)U9OBH`B==|MAf-$?UQB`}12eBFg{kcejn|BXu$Tq^UAA&n}c!qKXWvfQagJh-Wi!eCjxYC3IHGi3X^zaGnw}I6$<=^jP7~*@U2WCCDH4aNGjT%Z|c5(M|7zj=&1>PE&!g~GU4?&NMuYk#D*5xwN#1+N45rwG^64+vDe3_WPq_t-OUcpgr`vaad-HyHsT*h4S)Ii5VQc@yq07k^Y)3uAw#b{H>_LJ3tqW@yLsjyz{Py26yD_J@|9r{WT3IWg;&;Mh*Xv|jJm;g~-dwm&+fQ*)Up=s4_fH3#?tup}sN%C-(I<v#5Jjl`L4~>-krp4eNJCgc<9xh4+^yl2RtTG>5$tEPyggXiwLHhI*fsn8`0os_l{u3(*2}{HAb#E9hY}X7wU`UnF>evR7Mvq4YWZdFrps2tu7!$KJk+&KNfYx(<lZbDutA3k9eVeyU)-w|T#p@OE^0dXoz3~(qWT97rAI)i9aI?aHyOz20&_>c$KUzn#PnltF{Aj2&&5t%E<u;%=#uC+(LJd`wTo4@#O@#dGVoyJmN@82G9&KA=WTG>NS1!=U4SgD*&skCiW4!#Xg66nz@~0;k38vDH<h_7?=`x%WEUW?1A>J34gO9^xkvOm^@YRosHNw33=Lqc&1x-$7)_PLP!pFKrY<LX|qrNCtNFCmC;3!(y+%lh4_JP_2IGPk+4&At`!m275yt7}`K<aj&i!Qy?7otV}q<NrDj0;K;$M9qy1n-KH!i<(zKn^$L(o%>iv$f#TX;wRydQnpul}-!n1!7T${XjeVS!o+#4;1*#c`fPC_<GaZMA!_5-OlwC)=p=Jq~gw7C&$K<hbry}0tF2$8zL~-khdq?;ty&RngMhY?g*8zm`5$z>{2Iw7`ZbrV+!ynsl>xJRGR_}3B#&|+x?-8QVs&_BzPMQVpb<CJRdRskPW?wH;}r_M0!)n{gnHO!j~9yPZ!TkoQXcCKR#tC&gAGX@KSOokoy0Xs~8a;F>p^VHynR?PH>zOoOJx%Cah1D^8;|YRmu`6s=8F60~t_U77Q;@UrlZT;tq9SQL7<P0+Uw`RBy`mEo1zXYKW?dWu6)@^{SEXcKRcNCTO4457Zl8D&6lL`K0OHkacUgD_5O>VyG*`B-!U)Zv_v<y>%cJV)mUOS%96Xg+01EpO6Iy{%R$o#$j*If}~3j{eZ5rFow6=J%IxHq7$Q9gy>^#E*&_o3TAizvAn$5wP(A&`SWp@vsqImjhPOCXGCi$v^Xw6T={ytYG$h;sj6|q%v<jFT{oD3OK9fTZpZ~HKB*&(loT2=@tvH$I;3LlRg(C<N>Qst%|zb{__g9{dLf{lI!VpqHGVS2BraaljFzZYuD7F^3mL%os64uTkiUUXx*p!yN)c@a3M$-|K*mZLEp^zV{|{PvgdXd8jI$jCtmMy)_jqHJV615@U8T*2%veeufHSbCB&7+zjE#_MM6kI_!sRL>CKi`Ws4b-EDK^TCs}%gOI&cMa%G>C~ur}KTdvgHWH*MJM2bBAtp?mKh0FRE1f8ZGRMN?*aRsLe#W$GNrq#}&yU=TpWI^sYj3|-e?ldGrGCx3!t({<sy4E%c!90@l}$^1xa@XVztXsSH^ZnGnNTsJDxg8tOL)j~Rpt|(B>iZM*sYE8&eXkr5a%3CgDyJGda`>>wWwMO~#`O`H6RY=O~O`=$l_(*xBK@)}=T%Or)8NQ%=07!`LaSf`&7u0&rKa{7LRz;uTo0vrq$cXx4b^;DeSinR62DQLGX%NvQ?sPu3MT`IKxDV&?Pu6jtdGOJpf{VnCGFt~3Y8JdI5@cbysri9ScCkjfqm$bQXl_po?d<O3GOVg=8eF6!k&+Nk{FdLp@CQJJF1VJD=!BB+f7m;~`uqI}QRtE(UJ<){F*2-89WI3b0-a=}KEFBCV~tdexBXBMJWTv{9X$_Zs|H3<-Ssr8Io^4sI(%gRn=X)#RkH+x+CmlEurUY)h55_crcK?;d5r_kdZY+8Q2Q=x*3~JlY4%m7)SA!9v=_JdS*<p-s?F5j3=;P;L)MmA^&2DGdg@($5!hpnC_Gy4+5viJkx~d__vEz>2YP;N#CX=5=N0!>zS4D?JQoaW)#ChXDJV)}TQ%w881Q4Za-!kt?CKU<ImgB+0wC^R&3k`XRHlKtCi(|h%i`jm?<MjD",493136),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",55303},{"Dynamics",27011},{"Geometry",135944},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13913},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("jump",function()
index=1 for i,m in ipairs(Motors)do if m.name=="COUPE"then index=i end end spawn()flow.enabled=false
local all={}
local function run_(x,z,yaw,speed)
place({x=R.origin+x,y=0,z=z,yaw=yaw})v.cool=0 v.dy=0 v.airborne=false show(v.x,v.z,false)
do local y=R.space.sample(v.x,v.z)if not y then return end v.y=y end
local t0,y0,peak,far,dy0,n=nil,0,0,0,0,0
local ph,pd=v.y,0
v.speed=speed
for i=1,300 do
if i%60==0 then show(v.x,v.z,false)task.wait()end
local was=v.airborne
local dyb=v.dy or 0
if not D.step(R,spec,v,1,0,false,1/120)then break end
if v.speed>speed then v.speed=speed end
if v.airborne and not was then t0=i y0=v.y peak=0 far=0 dy0=v.dy n+=1 pd=dyb ph=v.x end
if v.airborne then peak=math.max(peak,v.y-y0)far+=math.abs(v.speed)/120 end
if was and not v.airborne and t0 then all[#all+1]={(i-t0)/120,peak,far,dy0,y0-v.y,x,math.floor(v.x-R.origin),math.floor(v.z),speed,v.serial}t0=nil end
if v.failed or v.crashComplete then break end
if math.abs(v.speed)<8 and i>200 then break end
end
end
local g={1e9,1e9,-1e9,-1e9}
for _,e in ipairs(R.edges)do if e.name=="CENTRAL PARK"or e.name=="CENTRAL PARK W"or e.name=="CENTRAL PARK S"then
for _,p in ipairs({e.a,e.b})do g[1]=math.min(g[1],p.x-R.origin)g[2]=math.min(g[2],p.z)g[3]=math.max(g[3],p.x-R.origin)g[4]=math.max(g[4],p.z)end end end
if g[1]>1e8 then g={-1400,-2300,300,-60}end
report("park",g[1],g[2],g[3],g[4])
local n=0
for x=g[1],g[3],140 do for z=g[2],g[4],150 do
show(R.origin+x,z,false)if n%8==0 then task.wait()end
if R.space.sample(R.origin+x,z)then for k=0,3 do n+=1 run_(x,z,k*math.pi/2+.4,k%2==0 and 210 or 130)end end
end end
table.sort(all,function(a,b)return a[1]>b[1]end)
report("jumps",#all,"in runs",n)
for i=1,math.min(14,#all)do local a=all[i]report(string.format("air %.2f s, up %.1f, flew %.0f, start dy %.0f, drop %.1f at %d,%d speed %d hits %d",a[1],a[2],a[3],a[4],a[5],a[7],a[8],a[9],a[10]))end
flow.enabled=true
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
