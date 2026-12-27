local PART={start=true,cash=true,truck80=true,route=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpd1Dp0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3b!90Hp4lr2Euj>c_t;Ze*G7nue*fC9YUH%bZgL<50nff|T-^oxTLv5_m*t+bJx3Y`XEk2I0U?(X82T>0919K#p`VT2d^0<{9C0v#3|hG(Do97g2t+kf1`t(8}Vo3tW)3lJ1<`pG&t#m7!btt7{FoXK%49tl9Wua#6*cJZZjzP7YdmBRDU$zYZP2DI<W6~tEX(y#tOKSM|h*DjS0&rQ>ZO=Pi5C{3Y)1T~S6pa7tlZ))dfB?WFNOF%#|Q9+t)3K;CIA*90A)HKZs6B7yRbp#hcfdxL0fRgd$xRbh(OB+jVFHo3FK>NT_{me00D3erjUO5ZtN=$AmB}j4=Y=$OiauvsJ1aw(+^m4IMYdQ0TU79r4ZLL(ED5ag!bx%-OAeL<1)YTHbH&aktps=a6xnhe0v8FDrHShYMkmzs$gW-Gey;a){(x&RIsGtEuu0S}X>lLD50ErG3@_2Ooy<+6<q5uE?x;M6<5XVCfy8MMACRI}tte89|Dh8kc5h8<z3MAV}%2sx~Up@$AJdis*K%f+Box+X46I~%udLmQM6mG=;5)%{@CM2IolRV+zVL~ynKxM5b4if}SA|3_QJY75CNlzh!m~8N^t5>*GmLPz_q+-I>dc>wA$vyyL!of~>Q%+rpj3Y2ibg1wM;r33H?>%LUJD}(=nb$F{nxY)gFm0($Sc>Ee!SF#t2H!XH6n!NKkc-Fvzm*fB=RGilBE);oi)W6fBu}UlQLhISc7zEg9v7w!VPKnFG8OjC8ayT>>P`zH=vcV70Skvmh0P>fC>%1v!vhOAJUS3EC7oe%!TNs=r`PpDWQY<2Q!6E82bzzX_ucwZGL&pSAbLCb9AeRs-WgkaJ!H>RhzZ41Exy{X&7h&8Vh`W};#s{qS4nR`Qc6S?9o-%vDCZ*y-=Lmu#hz+`8Cy#4t1G^GPkv#=jzt(VP*XQjIf$pTcmCg5mA-<Pax=zbo_VTuz?g&)M4&(d3NGkig2SUCgN6by)O)W7C1kL{1sV!?fSA}Yxz+=D&{_d_2rvN$7evru@|ZqWovyu-wisVc)tf8cQ@(eqdFM>sYH^)z5{(%<W$TF{<>Iv&b*9nlW+4zL)v5QaE>mWg^-`&Km3P7u<0(_`XyTPVN>OGy_dA-KbIl<P%e&CAa<z>>Y^zIjc}zJHI87~eR80m{Jz59H#)El%?`#%Je<Qm%kyp=ft_WHxEydBZg>hr5Rw}JTaiuTqOQ`XSUfcomgtrYqvoe=gr<t!jl?a8dBy(KN61gWD(v*AMvlf)1WsX|n6^SU}2x1~Idl4IDH6Ias5l!U9kDVF`?TeCL6^v-!e|%;X^9Lr%%tkPd7fSg5MLMwqvM$sib?JjsyhM)DR01z`vJo3uF3wfrKj`%=jaZ3B>d7p+jqDdA2oE1^34}RU&+6RBoiJ<6jc+ongu2Rj#Z}t$V!a(^9Fdh1ezPZ>9a`$r`=YKg?Btbpp2>USI&YV9y*7m5{Ti<E%QYV*!)YbMGaAh+9zJ3qgh)_)_>3*QIOb<3B~x(4^__lkoI2wO-;)oB;ij*8z7ow7omqm3AG+4YEp$yw=ln`Wp*uqfMB2>%S`A^|^!OiPWK-MK=znfL5aJGF##HW2ZHyDHROStpi$k}3>C+TNCDNf!pO=i==SnW?v7R{4>_A%OJCKYVNPYw(P>OWcZG__--YhA<+cz?o>e)%H5~qzw)!Ke&vtS1Tb)1Hb5N<ZU9m>C+cb1oMmf2aH(;Ux;ew$Ro6H-+0Y-YyW$Y9l0yKR(i8pbV~hSPCXx5aLYFm#2kh*z4aX{Eug>$=>hTk`X!N2_eK7o|q;Oi>xSI*@Z9hg!uk+9%`i0cO@lVr~2zCK));57*UcD&>Uf{19&eFMixC6FH{BY^V|8jIQfV%86LrlN<(o*Cl~eTkPcK$G1*?Xh%7dbIuC^f<n0$8s~8?3*>N|!zrAL=qsO$jO;M!0dT^s_kJ(=bWb;*rOG^>)tVz37>$Tqy0eCik;5RiHcAw%BQAO5al-f_<|UXYZPhnpi?ft4jS*8yN>;*+VU@0x4_fL)>E-+tb-&`FrfEM~Tt%u*O?ugCSh7=MD=Rkz<3iIWNHBgzQQk4b@NW8^)D*=L=Bt4ctrq%p&N8jWnU@PD$|oo3H@c>@_F}9R+S-TNO4MJRs--c4z9SiJjh~H&csrI7K1tE{_vd*3$#?p6@kBjYznZd=rY~l2x{)U-n`Jge5LYUR9rhF62z^Ttqx}PVwjIO{-)91Lo&c~O@ajv{RvA7p=!r@|AWSO{{yotu`$%4)cbYmEEhf#FR@=_!8q$$rCe#zoY%3`zbPp2W0fCs}$$_@5I1-io)g7_#Jr<YF2tynYbyIeq00*H)h-*UFbrQnMH;o5z9=XN!{yw95O!Q)0aMIi%<@s9bJ7WGq%zTfwZ89Aj4U6l!?>LXXUXXJ+oZHq#oGn`9rPt%#a~sE-l|<s_(|n?oLzeNtZbp~Kx@LOmlz?7h;zX&R5VL94u-@W$jS6(x_;~KNVH!?`WU<NxW@04fU0J@^X1A4lhVhW{Z+K+s?Nld()QN4R+K2wE=_IQTQ+d9HMCDMR<mYT8mwUSKt)e4aOj!sZZtbP0=Lu55gHDHN?DgKO>ENBJjiEa|4wE@*3g>e-hPpUeI3EQmP34{FhhU8RQi&(2qo=dhqlLJLr>n^{oqOtDq+kuUDXOEck`9zP%|#_7yXC!BqIX6qnrM#lMws!-^=7HBwV3)!Q(F43c%{lvZ))E^obI(>NsH-=a=Oe5WvS(Z=C7ttdGZ32@Tzewq60>L@yq{fdnu)@q*`05CrC+{Qkhm9n5t2_6vHF~RzBx<S_;Tu6Oe;KDWn2&fm!Xr!MH>buG2&_e~bwi9$l%0r5meI0psEphE?XQTnHUHm+4sOQT&VRE2*ynugzC}^Vxo@Di^H4%X*Ms6|Y?G@d~`z$G$Z$jBjKSq&jp<H$M9f_%2c8*-yCm=TN|)Wm;Kj>1$B}8J2hyMGy=B8&0L;F12Z4k-g?Ae|>gElxxDp^^Xj>shVTvAF_i0MP)0IgpgQBY9SLv8CS)hT}s|pZYzCB1*@eMbtMmrMBcS*OR&e&{u991!x7+MfQF@M8MY8%o`&NsNVu&Xx7n_a?l%zM91%fkCCt?KW|MW96!VS1cq4>%qA#mdn@weE5vWzRzb^P9mXF~0N%Z_{{EUM@-qDL?Sr*h8(|8GZabx3I8NVWAL_|acxeKVfOztw@y}QT^=owLqm!{3n=kw9r`uz3jT%LG&WXAGD%M%f?a)VAH_C+Y|`;5!_>)yzva=&CFxy|G_*>%=LUJ<m>i0>jMoy-WIyvscn?tu{u7b2TTt+s88ZkNf+Ny$|turf6%>2z*4JI+}+0+|Hy2yEOR)k{9^u`^bzs?lPzVi8!e8K1?b#lC*tZriqPo8_>Ba#vVnF+t4Bbyn1@%C@mZ?RI`Scgxx~cgr{b3d3Nhk(?%i*L7W$sc9?;H7j->S+OD)K~{vr9E)_=yz+%B)^zP^)_<J)V4B&z&YITbuFJYyyS!q#X1OklB`ubNKDsQ{^*WqOtjNwUaQ>y@+T+>?#Bkxp4;SA1OTaa?ygZjEW?^n&^E>YPNw+e^kKuxUxPYm~??EDwpRW6WqBbFyRgo@}M7jv=%ns#5@r#zWtr>yl$3GyD<+_5F$8UTAK#4I%TJj@%^EBUE)W%EE2={)M%2K{dYo#!?5?gyKeJ-V}HqI?Y=o2M%DET(dX^H`u1gP{hj7761fC9rn04O38Pemf3JPwmElON=ROBKoy1*Fh4NkftuWf&L$5D)+XKtKQhlr)b+qCKL(7yXo7P@U!!n5YgR{<)(o5Z}BVig03NqAKPJIwLlzoO_Wjot|PjUKc{})SC?NKiydX<@eHo{Jd~mx5~T}cmVrw_#oCfqq}0ZPOob%5(eJDYkkJ4Ihnl-(;I-Q$9RUo^*m)cHBdI9Y7QaI9Ida`fQ@s|o0?>*CdmLJJNtRzNZL`38CWVgqV9QYy~k>H*K>&|xM(s;Phmh_ohO@&#wif3S6~*ZUjl4<w9bNPuWzF+nX8v~$+YR+bXgrj2L<8%dW)IJ&gCGi4~cY6-zyzfTVcxyRkmxoj!fO!0E;tGr9`%2`>o!HU4w2_5y>=LMih+JJX-{!g%VhDiitK)RsVfAs?-4?kVXx;8I-4$tOFOWRq>=r+0RA~&bSUMUkl#K>5_i_hd6_Mf0vkGGlSs)3)j~okPlNaW;UQB7&fAK0q=AgfaKrpj&n8tm11GV7$ghf3_;p(Yz2n89b;OejffjE8GzH`rN6^j+h?sw0);LTzGhUcg#k?WZgDMC0%HKsnMXWe()2T-BCe%^?|<9ByWOfrO+)H2x3ibw?S~v+m}vawo{~&CuAdG}0)=_VlY>qZ$|HogaWqGlIV6QHZ79<yD1(=kSkh$p7op)gM(>UP#tDCIH~~c+c1FRuBcRHQwJts_^l?-<ukTO}1n2C5V!Lc%#rc)jiU;cC0;AzB;Pf#seo+Z5bjGoXu;bBzH)z_38D?3<mY7jXQ3`;hl;8i1DR67tO6Vl3OD(gZ9H3!#<D5_;<nyl!SFB8>80NBHk3?h5g>_a|ywCtSFC<*RQ)zR~aL^XoY!)iWx9IwAe`h83;@}cM))q^Oli9rsc;xdB%5dRvE&f@d%NF755WF09HBe8`iq8Bo?#kO@A}Cf4pH!z^ku;+zGj5ZNT*D-Pe*51;TlwM;GIg4Gy?toeFe&G-75$I$V~i#0xi5Uc4Fm8Lp-3x*7PU1Bn}~vZ&fXNzk<UXp3SIS9cw`Bh$nqWZ_)nbBTGo!83VA(U*<1RiHw`7eo@&wfQlK(fJLE=qHSwAff?E(Hz{$;HxQYH=A=bS1VfP-<_0~Nw_KdzWY&sU66Q(_}824+pEzC(ZME%4)L9|4;jod~)tBJ6W6L#MuwI<WZ_j0BBdrm;-d{s;Hj$rPDXzt{-k(3}QLPgNRAZLN2EkxLwY(bL*;z{B_9vQK9Bi?I_&lF_aE5|h&H3y@&6u+NFt7AmGn_IboIUk!KDnJZDap)lFGMO#3<FPp3RmESFda;PpOI+$RNy5k=Ot;t8`bdy$ZPxUaSv)i=?)wZhQ)Ke@{ooP!SN=k*wlbLAb`ou6-?iOUDmPBKlx5X5(GWZbGZ5KR(gjiKW?`dkl|(F_Xcrtpm&4NkZRY@7+h+jxdIIs>9>!(cvxb9eFU&@&hh5>hWyy;6uG<3fdU)DM@!4l7=mWAoOg4Oi2)ACfKM2RBxikk9=aV!*qpYIwhiww5e1S(Ek&Zi_A*g#+RD%q%DLbV*L0TU+7skXdx;HZpQkX0S6_`pm*z*p0Tbv|sp|0jWOcO#64#YhG>yqo}DXke0wd0QjgZwI_)*ug!(Nz9fbadPR%=PtAXZp02jD~6~-oW?ZM3~)oS#lpL4?4*oJhV*=k7oQUgB?I4qjUp9+luc{n=NfBEQJfCZDx|LY~57_SeE&n=v%K<9KgRAJMf6yhe=7hJVCdoV4JvN7hFkFuK~p9dJgIbdSz<%SQr+r+2B7dZ0Fk;Ebb4`tk?`dz5g1qyv2V481J;?P^sw&08+ncqAP))2@-_OD2+OL`H|GrgFz~%laW?jt`WZ<PPV+Nxza-`&Lfs{{@E_@bL!(BNTsnR$F6foxz0~7aFu$LoDmrHb;Q#glk;#5w#6|0dwv@!#$=&N;foVQUg=c-2gbt$XvD(j1<@S7XP`u~(AS+xE=rOxS%DAiSnk~uUlKBjjC-It`=;>tD!QOqpes1>;+W~dWK#D;PzQ~P6XJ2lI%Rez@0HF@lb-jQZc*&1u+#84e2AnAt>x__o(ggbH7XFm523nZm=5X<+1@j<O~czZiBB0)!xUYnm`Q3)UQA*E(hpJ4!P!MRG|?dgDnr}*Ahu3=H*l6W9!;#NAK?~6Jms_x92K$uOEl$z$^<fu<JkK!oVG&yoy0sLeiqFXT1RmA+P9SfL&QTroiYft(Z(Ur*3kNEwku)yNNGEslrG$8YgTFd<=Y;q(gkDX*J>m)V#8L85u0PSA25~(PG-D?)3QS~FPh|gTVBWa0_Aa^DCuV)aDQ>hpn;2n<l|FrZ|62beuqQIubq(JFz_+%ZjJ77?r$+hb~CM86QW3?ii)$BCYj2E6|lIIaVgOTygAO~zS->4sQIi|Fx=1rOJVk+Z1&G&20vT@_su8ja}u?n?`kBMCL3i6r{@RZTwTVjS)VC?lB;r#G6Yad*F!N_O`Zkw=afeyg~fO#%#mCuOFf;NEg79l!PJ}fal55Px=^Zaf<m8768(s}&v$N8QWZjudXfhkC!}&S@}wtC4qEoxZt9rusUVwlxhsD5^^KbiCFywd#*e&3q6-EiNm|DcgkgRADkjHeWA}DB(K?7k6EPb|g$!dj&Im&Wu1<KFUJ;V2ulumMh=`!$!-Q$Y#9Y0+N>nE@6fdGP^jE_^5V1P$EKD^El=lAh#W{Ure0;=9)1?sO*@?OZ*QkbIIK&bFb-GTblxMr2jOXj=f3P~N-;4M@qvfIM4!C3MdcjMU{m%zPm%u1#BYzNhPX%?S-^H8fKv&FzL94w`N$=`m>{mGeV)THcodG~XH|TgQqZ6M%AUbIOlm&D~OHK!c5^<lBzchjZo@fl)Skv#Bx+{%Zpx&6*=#2rr7}}7;Q-A{p`+7VrRMFqx-E_z1CjfeOP|H|}+Enu1O1iM^tj7bRE&W_&L56to?+NKE<lHGd_-X+mpYikxS1-s$A^wjnQB(K=PEcZO1}X4RG^kV@mjYEX3=&JoKY;KzcuioLkh39RBPF#8*edgK)D0IBYDzpNK}L>LFny-JYV*s)Xs|N8gYPLR>mSB@183zHEP{wH&QCS%sjg(Qsq&1x_pdblITbg<hAoW_0u$1t2iZ{AI^~-ORdpaE9oTL?S%C4^z&n4_7%oCXAuwfP&4d%XBPV6(-ZYo6etyJzTqulQ-b$di-^3XC4)dCO$W^|#tTSK}kL#%cP5G#?A`3-iUjIlNT|D)?0By0X(DcorolAaLjc!;QEI~hUK*s(vyGU@ZbXW;yl*D%W`(m;4g0FjbAK~cRHMcG*E0BarXW?t)S=K&6<1w6H(5GLH-emHXJFy#H^i!3ujq;Sj7-Zr?PKGPK7ry_C72*NU*W_R4_lV8~abFYt2|+=tBSTII4=IV9bZ4<{RcNG74*c}I^F6OfEtl#mKRQyqbVrUbquDEe;;*Sey3+cfm;LE^)!pF!t%R2tU<e`|+(8?fq*t0NDKT&3^mY|?!cOFCzmf|}m#CCbKxd84-_MVLvlAaUqyTq4K@=Qi>DK#M=_Oh1x4JICD50yM0hh6_cd#%n=P9(UQzm%={qTVtk&3TM7CTyYe?{`n_49g_l}@eO{aGPb5<eI|UF&vv?u(y?dl7tK7kG^QG$M>g#dpQM#5UqpIPJcXRhrI?Dr9r~3WzcPJ-_SD30Y6V0xp3AA7N&ASc%rFSVXgO&07)`;T!b}C`u3yrj4cyFTZ!vma3y%(MhY4QbF30ooC-Dl$N7MLH76Jn^7#FqS}zh9`dF3Nny4K$}_G|r00w%H=H9u6gHM`Q?f3$=B-Vs?k>fUcP$iD#1p3HU~v=qqjN~ju`<8q44XlPZBg>)wz5xa*#HJv5%#BeKqT8#22tqSRe6uo>ii%p0qODR@FGo+@vRDfZ6|j7qZINRu7fxT7jk>0-J}gYKA0~<5DhlaKgJ>wUqiwPOj{&LNKJj0`IGJSyjY8u+xlWaTZQQ4E7O4%LZ#q7N2uTG%+-y(;oKghoW&=~erGm&p`ZyId!qEH2a}78qzL@dU$m!cXQZ38&&Z7WKWVe85BxssRi^@$?`h0BDSixz5t*}vbZAKZ5N$BF^rtnEzZAoi%)dlAA9#K*nVC-;I839a*C$nh&p+h({`Dz;K*_WzuRX{4+*Y6@zhX@~vJZPHL*X)DY55CNgoL%fPl=fJJ?{mF_mdrgFFR2OO=K6X2U}5FYLpjOwj!3TMo;MHWues3RhA%WGM+SP=UeC#%0Fpr1xm>B*X7=59<035e=R2?KCB^m#fJDo#HJ67_4*e0nXa4(w9uiS#t2UaYLZ;Ak&VV!8d1FaG*s0o=RGu^_ZflCjCOX;YhZKHN?e=%LM>~&8LDwsMEEpdb2h%R-T9uQrgf5Y(*W6yNn3!3JeC%yT!+V^lR%!n8?x2{SSGuU_$pbLrb!{0-p$B799u)$Imm%H+IY97<L<7x4W=<qt(*z67nJX>*LUow5H~NI<xmBKj;)+WX@TY3cx<p{tbjBgJZRS+15`7@8i7G(98V-LfVo)}1t4*HPs7}!kY9$3xUtVZ`JG9oKq4w7Emzk1yaY?3r@Bzvv>z{ma4-b9*em|0ZKU`sCmtvUL5kQ#^{>4G$Dp3eflXDQ7#ia?tS!jHQ&`#)y=R9Gnh4Cml(Qxha4P%!0PMN!0O=y1)=|9*sMq(aPDkkJ3zjdn4ZELYN#<>nK0=C<n{qXjv?_G8VmS}EPSzI40B(LV*j3WCW+De1=hTG{3W){Vfwj&Bt)^EtCH*q$w~*pZs<y^G`QkO99t<A+`LZ^M1_TJ3)LNCLp;w*4hC(rk`&~-ILS!-c*&MG0>QpTNAdRGn=t62o8>w9^6x#q$(q{rsYB$Bi%CHviRBS6^5)p@;vGW`dbys_s&#0E-_g0hhvrj;F13=~Sgj*V@=&8(>fZ{<o$3Q6s=E10AGReB6TnCvB$?Wjaw&75EPF$eKvQM1Y;W`z|4!3FsKW@%*LEUa%=GJB!bhRhJ-Q*=nM2=HYuCW$VlBUWdQ-UUo4K?m4bekMlL0E<F-2y<04?*AL@ofjvo2**+2A>sjhdok1h4+gJX1i=!Qkw26Skc*R(W<Lsdu(D!mwQo}rn+*HFAz_4IH{!3TefpNJIQ3>Lb?biUWGBXXnF8K&9gLaRh~}L;aMu84HZE|*Fp;elav_caMax~C>H)v_{2u~P%Fo(Y_>AY_saBZSae)~c|KlNvTN9+*-N}KnU>IO#1fgJC<Xv#z^xJ&_KT%=unYV~QeFWL;zLvQ$+&S3Yz6!36xk?NI^41Zn_vQKPI#m`jB~0UZ{U)(@S|oh%j0N!Y+Y<3&{x9S_RG-9qL_XG=6oj$+U-jsFu1YP$c3nRojpW)_L`ASH${=8_K~RzoNe56!HneME()zxPGFchc0XDtR@K8MrpFdtDb3b4DT0Vxyn+>h0N@Xjb}Y-ZWf*&>w#URD&*NS-HV}E-ECLIn#Q*`g-Y#)cwbi9m0tAsKIxD5=Gd7(Zo_r>UQ24=LiXet>03I@t!SxhPj#m0?g3v+<q0`_n9!z=?8h?bR%yX#;?%Nos^5%_(94X|7_%&OXub7vg$-|U)IfFEE+A*9vz(a^=yEBaActmt{$g$lF7Lb7?h?GHrKMQ-8Vfhx&ae6QylA!?DSYc$EldnP*^_Yj!Bi~?YgPjJP)HETGz>D@9#KxaTOqJ;oSlogr+eNug_yOkYCiG8IkHBBd?C@e>OP^*j7Jd2skk>UEf?r`B=p;(+0=OA-OcnEs7H}L?d8#h2HleczDI_~7z?jECRDWt<$N(v@KZ3czl8b+aGSZSD&%;{^{jBcwaWMj%{{)cF#X9tv2r^qmJGE6dj~RFWMN}#0B$bO%8^r8j*~JHuCd*-V-;CKh4fKsl?|KLI9z5*gZ=yW!yHcKbfF1XyO%w*r47in?B#rr-!~3<Wh5d+ESXBkjYnE75%L8NmibcdbPn(YG_#@=wr^SLBe#F2LHGls4!VV(H7;5B6kQpSx91v&@=s~=JKD^CJ5e;E?nY&iJDmbMLfo*tz58Owq)XarEjxZVuC50sRc%*QzT8RyO*_vz9q4Ff68~sRG^vqy7o+eB$k@36v6&>^p=r04d+IW%Y4-TLXx*}dW6*h6)_!FBE!s-)3g^L<TH$XAI&wfV%h=WJ!K4=pllbo2~i}1-gUKt;Oy&hOiNg7UP6E;C=c=(;Bj35y6tdjXLu)QkzOo1|4rds)F2Y};*Bi@?pxZ=KVSzX5&%EkeAtcu7Js6vk~=TDU23J)l>No2mpc<<3F>p`VUjBdwUwFl4_arIIv*a`iEJJP7*hVv{i9*Z-P*YlE90|3veh5QqXpR(uzAZEIOXIO6TF8LdytiC#$>H%7A>`t|!KNKY?n;nnVQ5eFamJt!stX(vpuVxxc07ko#a{KPQ;OJxK%tg4w`rYOK&Jzj30to`7Rizf41|qUW0;9O+aeag2iLxgsIo;tw{R!2LpLG@{X~?qmBUK5sS%y$^jW~InL|-;e9T|Es6yvSNKwel{ZsIPzBo+Xax4<*3k`l0V)`w&)snbkEzD#E{Jy*jP@aGYk^{!PHPwx4C0LZkAn?#g9i$U4wU<S5jrSuBVNYJ|+r~%eZM$1l+Ur~1iK8U@K#rM5|#a%9Q3X*2}x$3UAn9H4kFiQy8TyXz({Ze|@<o-Zqt&5sw0u8fbuV84F)giKz%0@ISl=68xI^JC{JzMkf<#RW)0@n@x$Ns{8XvLdF`?*xjxF`~mSN3%KB=~x&()PG`4A^JC)a+iIYpLyLpoML)yICAfPP6rxXrVzij37UNRt%zOY)D16tvoh%36B0tap|2<HhA$c3N@}LxtY%tET6A^6u2@a%01>53HxNBxalfH$9@p(2ZLQ$Qp6H-WEV=YXEJuoz|SpT4Rw6aIW9Y(SfARvWMYxuEbOO}DRE44rESLQ2c$NDPuCJCa_J<Htuo$r7OvR3e9`(#+T1wYRfCaBCG4RrxX$lHc@aH^U=NOoybDs>axpo~+jp4){c5O(oj3SkJSiYFS9834<+R&NLj27WD2LF5r0-TU6mY!Q`ETKy)9rfGf&&k$S~hp^&4vOK+OGyCZ$3>hNFyMIoEC$}0k*0^c|UyNLr<fHIZZ1AleHkg{$wx+F^kZ?mmqarya7Of{kq3PZ<*Jx=#f-0U)PvitqWTZjfSm`$i<;|U&P)yXsr`{tJefR98+Vqz_wEdQe3^;fH|4ssg8RUAGll5?})ToZ-9xLl5Q2P@to5k<{ws6oyY@fETAuxFG*_k$X?b3#1b@mzZf(ZwXOcI&2T0adCIVYJ|kv2XJ#lxi)SrLq=*G8PQYA1CB-XKpg(dI;m`<b5<1qPX*jIZs)eC9irXT6-2)HRB_RjbdS;5W%;`g*;1{Q^6*GKUlWHSx`fEr4PZ|LmgTx~6>(Zo3j@Ma~HYD!i<yjn5Er6O0p-hUG2d?cS-mdVmT1^SunB5ZYVoToES{ZBHQFh4irv*B}2h$KU>IUba8|83Im?=}Ovb_YztrR$p3`+e1ZUzQk9F?`9G(*TeA9_ti!=Kw6lYTlNN9dr;0D;@$Ab}#pVn}x&0Q?6sM4Zrg*TvwfL2licfacp%)KtmdyN4&YiBw9CCBpDBM@KTC&<~!`wUT2%=}MtYkux}B4|)0LsaG7P7&4|V=bj>UC=In*(P+Da@9l`ETq_xFv3*q)3mnMVk-391EAsjXJdBn<N#lxie#N29IE=^*j))I$yS)D`$5<`~l0@Rt!O80Z=-L6XgXO4;t2-#itS2OfhXaG5i#`6dzUI3<Z3IJ=!4UG!AHEQj66GcLUkzdz0M-!2d##uaAmw^|F7<K%&Pxo4C`muUV-jqb)_TWb;l|e$vKOA7#d?AL_Qn`V_;o?`2(-`7b^2;n{7ehvksF!H^j$K>+%4ntJ!3QZ?6kFo!V%eZ^dTtfc~Gw`pNYR9P-2u-q1{?p)~Xw~)#Y}e!&JH;7UfutOy1&d*@!GF&P`W`dxof4NQR0-3UaV>wan(qMH$_K*y)C$1G)#<JvSFAVU8yr^u}g*D;*neOqYfrZ%sq3R`k@ceu5tiR<N4LB-}FPz<ms2V@#))nxaKHCuXd>YEa0gNAqsL0hZW|(Jc0WO6@}6(qix}F^=F0J5KC|5to_DJu|db{%@l=HuA~)4sq#fnPCZ6x^wlie*$SKOT8OXDXJK-a-}h{%0FecxpD-+-wDzByL7Yu$2kbwnAy{1m{lqk(s-f8E_TEIZ`(plNxj|&&IzWs_{K2Y#hrT{q&WoVX@Y^oUd{1zZf-srjh?7)#L=h2>)9%G0m<i{1bEufTNDE)lN-QvA{WHbv15)9V|p_!TT<5mPELNqO_EY16^CUIY$mxIdU<1!H7gD^(=4KUa9|Cj7Ckg0e5pWMX+u^(Mg)V%ngiN2g~#1*hQzlO)<`Rj!H(Qdnc$V?Wypd*AL$s93K$%{r^c#PP<VnUrp1FC?ZHrL*z(nxy!T8u3}0>e{D%qU|Jy4*1aP=<@F}#)2R{#-KWKSiisf)3xAoN^Ygd${>Us~S9|$lLdYUW0k4&Oo9`Tsu2G3r2DSN6wIYJ+55)(#I1H}=r<=a}?xg4x0Ei5t0Z*zl(AZN87e+p)=G%AAJB7SlZ65tHr;ch9<bMZl{*%u&44Mi=52)s3pgBiR7TK?qik_GPV2(aqQ*!FFX4SS8`wK4^QdNlhoArc0{hJ&btZzY7_cy+-Ko1-!FOgNNk0y->+=m5{6JlHqB2aLg<gGaw&>I?R6-7d>ACFw}Ot`ff+_B>=r7t$JL=ju|U8nt?fikK|XA`1f?KOAZ78v;Cyx|CMx8fG)*Mdx!TTCPru*EW@%lpjRV($WT$Omr$UIC$*^ArD81ECg)1PF%DHh9o#?<wQvlB#=?CmQ6!RQ2#Q}Cs2d4mmdEq4dcWw5#54jUfj2&cRXh-_V|y(HTgHL-Ms$}ignA~I)?uwWSHP^{hUJAU?<X=2h>Jwt8Y+3k?{NwwG@bu<`ek%l5y}fi~@)Ag6p?A0oYHa7C{X)Rf&9lxF_kHw;d{i6*QPDrqgOEfhdkOZ4iZ6`n2~>fXeP$mkOnp+f$i`3lm9Dyi9mT`8@EGo4N|a7ZU4#xd1Q{UD18~bzPM;yA>&kTa~{1GzKx|l|-y|-9185qv4|sqc8%$s{@8gIGX3riTfbgBTfk2RDwslhH!CE$Fy~25Rb#_UAG#chuCJ8a|tg=1ui8K-tKR&;{n_7OEp|pBYiT4)r@RL)}w#sMv_8;SbOmg1_Ex{@PNFkU4*rgu4S}KkJJ|dFQQ>f^-<AXIjTf6^HKZ~_4om%*!~v|gBx};^>jG6(!w4-Q}z4i75dD-z22o9D5YBN&!ea$ZRJ=wpd_6P<@LW$gF!1b&xiGXkqB8dG`1{f&#h_(c=&CaSjUtm_M5gN&$=0Ziad`&<+4tZ8;k)s=X75)+i!cwqgXNFKXkfiYI7C$)NDDqD4PAy9RWW^*~2p>s%)h6%nMwRne|pHgbfNu&0ANON-M#?0(wFCXYXvZDA|})L4gX?iXAxWu?uTiId>#9II$P!pErw^VGq@jJJ<=QM{0sNa4j0(CnmBbSqE*Seqto;q<0NaaFteQuK5Oby6oyBS%pdzSrSy6)zw7%`m@Baro19J=te<bv(F_Kl{i36cp{I*KN?FTzrWI{_RHSrqed^~MxRD3V&f`a1Y&Y#XR*uvOcK{{>kSN|P-^R1;p<$QDT8{uspjW6C5?~JENn|aj(EV<FntHZ9E|u%5_Ic~jNq3S={yRh2P%W=FJ|#7!U_K9y_)kC1_)vBXk{_dMu^DV)LiB>TrB@K_h=#3$Ws}N^H&Kw>(@9SyyxMCL8jlmEI}6FI=bWGR13LOxRI|=WO?_9-l_dSHfh0MMqB(1UT%B%7X%G&jJ1*C5h#vh-dYf1p2>W43W8IHQa-1*W1FF?o0vQ%yrSMYVaL6!k+np#e0QI@qlqa5&3D+$Gfq5^EWIFi4Bc;;_aAb7@)l3-dctFo<VMu#R>ZM$i_O{SRDA&EJ5BRPCH#7(ko&t#13fsGSJ$YJcIf?bWCy~CUYqwPTRTt@xO1qAMPjI+lB=Rvw+pi(=F_PN-|m3Elz)Bq*OwnV>lTB4fFZRwy##t{2tYw)@DyNJ-ZPloVojpedlr2tx(1(r+br7*&##R-w~sHMHn1IZ8t05qBX+U^*hzBw=lpBr%bOEJFdN-E$yQ0^D`Ma?IZL5aPO~Bamn}{P0-!n8RQN2a4?$S#c^m8Kv~<(f+mb03JF71KJS8h7Q7YRpBWc~^%IBPTSJRUA+?!8iAAzQ46wtpQwg!B@Q6W*lW(pCJH!;wn7N;&U7t{{VZ{EmR8}tO#<h{d({tax{w0-A^^}5Gq<uqh$wd<$`^NnF9H(vGneCdTM!Iv8GES%O?KrbUr{(;aG#o1M*e02ljJpXy;c6B!6fEx(Tkl~LQVQEC21=S`;gCvEsa>%;KumOz_#v(}cq>+mq8_ZOLK)A>8o+(?A%rx5EBszvqtRrDA?irPd5}h+oJNUsO5;VoLB6B_#1fg+3ej`g?clV)hqCqxId4P7bln^JV3NYfAsAZkWf<uRnVKIN#L}v+KMnhD{1hZ5j!+(OrRS6%_c7O<%M9a_9<<Rgvt7<+1WilgeXF@J1!;B3VaPv9!U_zhJ{dSSj>w<MF)7gLs8=avw9mt`px;ZMQ+Aa&SFBE@SH|^i(J^&Xs5e&s_yd!K?pja}2^Po52YsZ_fcRuhXK2srnHH^rN6fi0b;vGc8umTQO&NOHGawBiKKJdQ05*`p}e`JVm4=DZ?2>rw&w3y`B0bEkx9wrJF5X3pNs3~ra)w>el&V4vaHum1Q;@4Wnv@|N+QVdOn3Y*sE)v<+ea^YCTg_c{4-t`;;B?SCD8RP%JXTW_MnHwE}Sq|7ZGiL=Z*ZJlcL0v!j4C>imejOUJK3F0wb4V9#=9Lx7IPa{SBorS`CQe4=RU(I`wLp}jiqGaW)Pk1@y+8DfuF75L{7lFP!2-Kdf*;pzkg9wl{rX`!LC#BW3!g3z7pxP2w>K$0c6u5=PB~nY*G0seWvB!ZYX>+I-QMt|;kQC545wZ@L>ac5L}L`;+&LH}Cwbd+z<sO*QFr<w{3CYT+YGQ}5U+wyUhl4%L=QQ*(|ZFsTkFW2n2ej<MQvwM2#-MB#x~ZB4M)Vblq|^Yn!=);beZ4nR>YC|EqV{Jn4-E*bJ&HPY9VJl$>SxWzL$bywC#~hXscpiCo<2d%k;+%g3(UgISG}F*y-T-pHL2c2m7&crr$_7u)?w8;*|c;wuN)QK3qTe5_e5mg{~qW5UfSTz!y$=BJQ#5xcTA47r3ba+CwF`>kd2yg6@DXv*s_x0pmBs=>jpFH9e>WbgSCrb518q7<Y*gDie|P5?%z8^h}>k8#x$(PR5P9Ig`gSR8@Y?PC0VqAFz9)L_Ek1a2(c(aSj)~WAQju0e}L^1OsWx{TYZp#7vJW7AJ!%>i45MY7wntfZS#HdRasOO2t!{3HnK$L%^}A#O#01vNvgB8(~8=!<&)Gn!vg5OlDr{Yf;TMSGp{j-caL!AdU|HRDLL6?)5vHwRMcK7DWRcRhgQm7*XeucHO8rBz01TzZ?RHbk(qJoKIkA^4kOYj47Xw(^th)6VLHD{GcVf7IOS1X2pRG2$+s<7JE&_jF*(5g<UE$sJf>BPk+aKVp}Q%{>BxK5A=?v&q^1V*Ao;2iY(zM&&W=sqmw}fK%)xF%?&VGqN3@V#(a5ZT1m$L%*IsSbZutz9TkPib3*_7hLl0teN^!7TMJhmdJyqO5~$9wF~m&FG-5PzfpOjfN?;rs^<>vo$?Y7PWvp=oC|jKAbTKg?B7<mmBO(wdib!w;EI3?JX4jcjhb)Gz>-Eia-lo)9ev&h&iIUp3mng5jj}w$Os+NAcPeuV2f~0vjbx8;<TS{nwRcjxLsm~7uwZWY=)V?!JEAJRupT6`n^&pvS?7ZQ@uH<^S&5wJ@&H_yj-Dsg-O%Q4fuxe^zG9nP1;fre%gPG!*bOUIXgv0DC=;WJ+h`ne|h8IaAX=AX>$x{#YW?U#UI9)@ou?V$JLy}>8WEn72O;@|Jp%J;5b99vDeY{?Sh%K|tn#*_SQtYvTPP=ZKIFZ*xS(;;6I-UX9UEvzEV;Xa1vw9R}3H5s3yTbl2M7V*$@-`ZK@w(kpf)lCvv3gYk05)Ng!<}Wl0=YckNGH_yos!f5n4+8z-L1dkjq79%IoM1|Demu(e51J9c@}Vo=J}UV`5Cw$30b^WGW0!$Rg9L@oA8>jnLLli=0g?M-t@3(+ba|JfiK}3zKeYfM3qQoo4{XT(zoHm2)q?2N&}aCqP=_rVN^DT<J$NLS<VHPPqM~<hS!OZEe~0-OHd3wI6T2Ayp}<LlEUx1^|;$067-TuQCy4|<DRSa(NAx@=b$0DyJkP}C?qCGK@YTlWH(e5>NSPl&Y^EYx;O6hW|fDD6rUccp1*!|I&hy0Rhk#ve%pZ5Wct^NN;z682yUBkwxfjZ1`jO3h$DjSC48aREcq5;BCL~7^ahis7KNxoA-u|QU8*@vo-w+#JS`zI1zy#?XLfXK26o9G*8<VdJXK;U!kGbD+4sRiY`Z|^?%H)`@zV3hB3E>~%JzQQn77L~4EdyZg8+Q3ms(`9jA^E3Ct`nSH4pR$C4y16uf!H(Yy#+~l1{IEwA5o3&?#ig>R29?1|ok)r^kQcG6l2w$<{MkN$^EDC!C?0aWX4Ze>JAC2UJBIFpARMErB&us??{;Gc`&!yGg<hYoQI;ldftMjZ%M*?1R;H5}@Hbi{b;<e5`aS?<ct@Q-@ZyL^XpB7+@ey9*{iGb4ln_J?vifUj61ghcYaJkfP{hWrGnU8O(@4;Cw%=)Pbzri=ybI;ot8bpJN2n-V`FH8x*2ysz#OT7;sjRW5q&m;Zv2%DoAv76PmyM<91$X(6r2d5yKD*=0hz0&OBU5E1nIJ#v|B?AH*WJ%lke~e8ORd0wl@c91>wCf-dar{E6AG5|_)%#NuqIKi2wsevy}GAx*WE!XpI^0Tt=YPq-zy@%uu-Rty{IE!e8_B`^!fHAKfOb!KlsUhJ@hNvyd8OmCvw6(4U(fqJ8(I5eUhI$2|e1YsOR1M;`u2-cXZ0)(qF&?rO)#~i$cZUjg}C<TgAiH=VB(KLN1gKEiiOF2-9{6k7H2vv+*_n??+S+iaN^weyGz1Az?^Uk61QrUdVn(9vzYux@!|EXi_Ev0rG1Uy<emey>g3IrCs`D4nzR+Rx%E>HA$0+zs)d+IMYW@bUAZbM*Ok&4SHqxOxqn*|rA@Bvz8XW7{DQqOJA{}w%y#f~!KZ+eWLtBon;dY^XV(q%*L=vJ5r^f3Ukf5%6zLW;>C)96PE##e410j6VR^+mq(^45St@q)eJ0)Z*7NQ>dE$zE|Er*Q`?fH4JN5m*@N5|B8yc&Rnd@DKak?#o!q_O>t0dS{;D5AKc{@pVP8s$)BoQkaV}cBl}R5%!rRHGQQ^^RC9;tuL%)i)Rz-XZ)E>&*gOQP{U%oC`W;sL}HvVqIOe@5|j1_1Nj8j4xJ)x9*gg?l|gmro>q~Cwd;~ckCV_Kh5->}<<e?ybs)=PQuix2s~`}j|M%o6bcHjR{fQyCejE6LV{YptVI5SMt8VxhvTD>bi^n=I)cIf%M!ApoDCrc=W#|*e>o2hcbEVXgfpmTr3f!k)SFzuGN4g$t1c11KamUKwf1A;z0(O5t8U8B(>R^e|LK(wLw;K_Bimt*JPE@zYC$JCjoOqxa#gwHJme1^>WXr`+4NiNjRp3M9iBuShmn5RB&UZM2tn+&JQ9bA&2bPKD?`v}VwE>HvS0)T)kbG*jADINm*>#h9*i)FvgWS0X*CEBmmRcAh=dlRm7h4eng|ul!7%Hq_%0L-4+;#-8-QnS4oE?|wYEYx3`>F6eE2@uad_`!R1fMW^@H^q|gKXXdL7JhVhd5cy!4?6>RdbU>v4nLs6_}JenE);^T%Qdd-r1|h>^KEz04NqyQyS^T%Wi~6UQ-!xcbt7US$YZUEJ>lkq@f}_(tNY@{Cv2$WAX0@(ncL)K(%FLMgXvI7iL-h(sWG`&8M;&#ZXOoWN>jS%5{Atpq){uEFnEnaNzyb@j|P%+t#SXoETQ0G7?A){|Lw}HpsQ<))qn!a!JOPqe|xSl0T<l`x%Il!zuF5;+V=(OJI!RbT>&qSbL?S8ic<8@-_3yCd>kTXJgwn5qjWwgA=;#FusU#(?Y<6^`>cXqE`3?uifkI6&NrBQ~Q9%En|#O0mud|<xKjxoqDTW7F=22+Tf1K0V$6L1YXoQ)K3lEsXMxh&;g_d{B<wFiPa_-fBo-M$zS|s!~AlS@K?y<7L?cOZs25#pA^JkdVjJBlJqCESn3+t1kFHn#)H<5M$oLGzY9+fl9rUyxz;(*L2G)uU;^sun_}ElIPR&s+$i!HngWr=&`w04?z6F2L`LF?EgE+zQjNo5w6Czlh0@98c!0*0P|&`)F>m0Zz*59@i$-g21KRuRMjN05_EW%(Ut`RwH|n`TqYr)vy%C#4Yjc*xE6X#Hl0+3eD*F+`3oZ<i2aF&QH}Oyb4BY&3`pSwxgRDqcHV_-X5(jwGRH5X0x@;gvGHZsv)%4CZs_*=h85b&Wg}u+U4EL+Bgn;iUDeCr)^5KD=gQ4@+s%bEJlc=jJi<s5Vl@4GbtC@(A2*A7?9_h5hBjT$<@SQb<X47l|k9>JG+7!CCIda^UC9d=?MYw0Q$(D8t7||qP4&l%P&3=NA>0smh0+Le#z`Dp7mVAF@OF2e{qq00jD&s0XJW$)Lsa`vI#vIo;;2i$ZvpX|jA%_r=%^H2iU~mVtI)Nrt$-h4G{grruZGo(ItMZt?V1Fb8w!)1}M>sQ*ydFR#f8X}9LjQzvc41SVHhcD;ER=q9*Z!jEE+2xn;2z$YoK1>hK?Cn%KS-_aat$3x1dJlPf5YN!$!Cc&5IZpVZ3q~qCxm^oV25N<Ji(X~UG%3WbnQ@~&(fLWQ(!woLV@#L{2T8@gGo=p4(IF+4NPCiK^p3o4S`mW+fqvCBO?B&x!-f<ee5afe<vkWA;|2Gi1ubj%*P-sD38t1v`eJbAWxg-?(fE25MLw0Wub^8{1GlCBY_q-LyvFMf+9Y8nx$U$r)7nvc_dik-FTf2x;j4)ct3M08e7kD{{(#U0^NpeGHpV88`ITQBXJ!x2F19YoW7C#N?(a30`e1m;S<xDFK=6$9tKh93C+LW+o|EwHa1tGlf<Yzbr`!GC`7;bQVdO7Xu~NCST?Z*?~&(9`Gtw0Iry4DlIa2~P0LVNuQu(u_Kk9?M=q6Lgey2nYzxR5Kw(Y6BkFsC3$-vnaefI9Ea3eFFbU=NIVgJi@?yCFIp^gUk_3Oj1m9qiYB7^PEs}8#y1t=ikBw8RjZovZ5MDzxL>!^ez7ZwB5;j~i5T_KY(AfE1rk^wuQtd!r)FYtO4MfRx##s|?CV;$IhVD8WcGtf%9fXd0c0&I7JFLrVzC~*_j9fHqJ3Im6aog~n&CNC(6kXX)|3pG~)!Q-(7~1JY!9+*OTzabjc>Wn7_u?JQT&g(VFX>c=n`ezNLNufA`-CQQ!iu0F3OiSxT*xyapYdJiGANXtHH$V6?gyxhTw_+#2!iuh#}MJ?{S(gp3I70Di|3Ad?IS(z0RKw_H!%^M3u?2ngOBh3S46M>)+wM>g|3j~;uQo|Wik^QQAoX%C6CAK6?G;Zre~=n8w=QdeiSd+f?8qZF_8?heqMLL@RaD^{1-sikE|V~aj;H){;|k?tcP}|5YTl&b}tLidYXB(JUd1oaI-;%<RmLx<hRMPnw4YADw-eA!K@rQ0G@i)=deBG=%O3JT0V~@akKU*x^+4AfESWBK-1cP@@3nF8toK0Rj32?7s*BY<P}6q`b1ORB%iVT0M*D!u28d7XetU&V!w3n!h6bY_OER#_!C9G%W~$|RmM>51F1o@h<hF-u=fN0HjI&AA0t_Z+=#9D@az34A&jVtTb?y)w$H>Kea+?TAPA-{#xs6w2++g;((-pB8FUa(%3{^x5G!(dW4=TVPVQfdYtZ5cFI_Uh_i=qv=}miQCoX{+`PH@?+IT#9K;%zHsWGTnc7gNbk3yaFKexb17EzJNhPaH@bj)Vbx`T?~kVzJnZr6hn#DOO`_T3RgmGZy0qA1}~{p&`9OhNRg5fS~-l|wi&3^}JwvJPMeq*}+o4&6D8&?uue3n59GoJQ(@D`SV7$EkY)A4u?`mUm&3WPl<YO>igDJcf>*|Iq_%Oe23#(x)4Nzv5--U<AOO9p?hftqZ?h07r9OW2Xr2nB{&eE)J=QyPA(`*`T2AsWOhGgqO@hU`VGzX=E%&S7<xXrYjTnhyuy}=OAgi_mCafxB}w3z~2a=tS5G9N8i}n&xu4p^dGB-h2b)2UZ{wDYG#|A?x=U4{GrFtS-_lmG{p!cl^W@&Idn`(2$r4ODYCG5WYiG+DVV^V!{paLHJ??joihg65gh|w|5eR*b@P?T@&Vws8Gi_5_cM>a1Xq;yo$!j7p2*2W*^EG(SF=i0HdW2TjN=^x)z5@K>yNxrZImoW&PTRSPeQ#xyTJtsrA`X<fCBs_U8gC|$qwp#L;xz7+Ux$W&}UbSQ&UV`%X;L7onFv9MFM3Y!Mn^uYLy`j)GTcQ=$&hD71obG|M4g#t{+mq+tq}IW$fPquGW~ZPP=u~aSJ6FsWaPjUy+@$*EM1ut>C?e1k1Q1SSK23!@C9qME95AM$U&JDactjL#r&HvX~`gFe>AC2yRJQL<4Z_N;B2$p%^WJlVc>1oVsu!{GdhXK+SWTmttH9pmTVI42Djt*%x8pdzsT?AQBx=)~*kNVHyI-wPEWJ($RT5uCEyunbBm19E#*KXw#I_Avq?+nF}d07<;PsA9;UKcGTVXXw>RIH`N_Y69XywDy!|1{prmSuL@zXJ3>hI?Z**;p=J$PHD1g0vtKb~_}90EQywvplD=&><zCs}I!Yyk)ofxvt6;Oq7wuH`leA{gj;MzBlgcO_hh@{;<(QkNwnuF4tM14x22|u!Jw@OlY|hHZF~FG7hOXF{#_=i*neOglSTlub(bA?I&Hzi1l3f_=N@JUAQz8>>?UwTRG;63YL-z90_xpnQj-S#|_A<vmlL|sXz!O?PcPo|ToH-7f4X%<TijG&Ien(mY*G>3I9|@PX8>5+T2`IU{WYIFXrkuU!ACcIaM3_m&8jW?K-tjc|6FB9_hoSHJ*UP(2ly8Eod4@K##`!Z9i*}s%B5!MipNJ}AxV1Q6GE`73zh^W((*Y&}Ej{bTk5bCP!vdm3K&e>|r@jIbe!RUxUPh2&h-4KNApSvME`LE$2jBe_wXI>FnW&d6;*t+MrX>zrgBQOyEp%n@0x+54%Eea{;;=6zg$bb|deI`*5o@R?b-?6xXtB4RZ~Cq!nmIFvA(u+zk>M%&pjbl-9hN!+KJ<L~OS9RY`^XW`?j|SR{`vU?e8ltG@P0Ck$Vkm&jjPk(`(?HMxl}SyV$b>hIp`XyoM6wAtSvdF<c{S|PyT?o{eX3{MI5%_UkVhB7W6&^GqcO^uX<`|N8L(5(An1%#|hRoWPm@FFuNc0(lec$x}#pg(#O~X)gtfqs)R5qtvEG)dD~4X>8p|?U<v*Z9M$5YZ22o$HKLK6xfnjr0N6lV6I$1%dez2X%M{#4^UFWFPn(fj_MT~Dv+;m}7bDRI9UIy?F%EF*=*>VNr&kJA+qcjRfcQGiNf7T|rI)ZHU1oIOHO<wKYZ?<c$o$XKM~@_jE8G8hyP5a&ZbuwKW5auu`1uX#Ko54Lny)gF0Ej~e6W_p6szm?LvD#CB%K&k&kEGR8kx_aM4xgA#C;<@cOTs})*opGN1Vq(pE4tN-Z|`#Qf%Fq6r=-EYn6pk;6vsar^=K7r<@i}1e|7VN^Nu`mezV;LONh3<{{R}h>%N@1GMsIEHbr<ij1GbAySErAw16h3sn$DzA0bog6fLC~P3kAFPfN?~6fyL6?gPP>DSRUN!u}65<V8F&<cLc}O~E7VB0-BKHqhuDFx*s>q<39-Fo`j&MIa{QSi7aZh)OeeeZb59^xc^}@)R@Qlau`}vT7eCWd|GWQ@Ox4%D8^YevLv%9DvLvAxs(Z7WBr-3R@OpOPu4R<kngD_5b6D|E(rV%zDi4Q4&xpz_le??}{L%qXAt{M5V?{AkITgbHL^xV=6N;GsU{}M2qN_pw=*Zqf^AuX4IG29@$&a*YtLS1zcF3cghLSlQpT(Xvp7GzXgLj3K8f!XN9VTEj;UK^S{@xDgB2fZc9|6N#sQF;2{gK5##fw?j{hM?9U*kE-bn78;Z(9VcN^OWAA@J{vNzp{n#0t<5!~r$O+^a0*dZrDJ#G%sSWdImQ@k6Z!db3>b6v5<r1|9B71UWMMOl2#XdUKe3R=c3K)t45O)H*0@wl#lZuVX-rX9%1B4C-lTOj~w_E3n4+$zBI%DGVK;k-J{zE4sq9qDkmd8nk_yy9XHNt@O>X0je;jk9SF3e*9fXNUoj0J`f7(q}d0jAZWM$6=7S~{JIh)%@I5Sj2PEDuE?zyv`gnkclm-=^G-PPxAwFVIMczqgj2oW8E@-+go2$jRGHxjAQaxvo8P!}NE_&H1*kUFBYFm35}$)LeG{Wlv8WiIDqjlb8FEozvG{rYE|3?rPt*wQJ7XSQ(~rcVq7~+1q9N=IocX?f#bg$_%%;r43mXA9oS+KYc|$m9>@l*>L49!_9Jyne}F=I`g*T%$`a<!}Z%(k0v@26BH7u$uRh9cnzKlqH3mwHyZi%yjZnOuSDgtr9M$}sf8M1uu`)$K2AC(p%jLUV;V;GR5>%B(cst6_zcRR7DI{<!l0UIq(&4#db>nAZAPLId<;=YNJu6Lf$BO`R&UL|`<VwWARtHpfj|O+`ah@dJ1?tis=m#wRc~&q-_>=xe|rW9LJ3LXSS*=tY)R1QCN%kiY5`PdoLk+9RHNKvAu14vW?43-mSR<-r6w8WnLfNgf@(uamiSuj-n80}XBMC6H{<bmF@F}nM<&@?OD%V$)=~|b1m$gLcw{1YWHxwXRWl{-@mRIEcIV!<&JLm!=p*BD8f98$13&=KhbA@Nawu6M-tOE-sB3i0*1K;G9MR86V7aNg@9acx&N07d^Lwk~_W!Wz9Bu8IH-6~;ZFX)KqMI9I0`1-Hw%hN<S?BC51Z8x2AshKL)Q5*=BxEf~r2|AXO`i#4HS4*h7OYTMX`n)3Lj(P~5G6@ESzk(h=BA}aqn2w<JjzshO{IEiVzQ5?R@1O)z%Y3-*|1hm84XV=(+H%RKc5e7bYY_lSvhdhC4<xEW77P5E=p}?L)TKObIL3%W*CdlXE*kZu!Tj+3$-u`gMs3~QKJPwqe4o$@Gei<SgKA;L?|sw7aB-vrD)y+7W@r=KA#TEVv$4>Od@$CE2BU_aDjk4<sdhk$1oa=G;hKOsPP2!)>@Hhuwfuey0FnwYc!FdTqp<4rUnrl29jYQEsP%T6$Dx+FbEW2c@Yl|*fA-qkU*-qh(<Uf5=x2Z;)7yBsf9t5cpb|KC?4j(OitLZgb4-(28w)i4)mIMa6U>KI5ZJ7tsxvM!kVDSVDFO`HIXEER?zH_7N3#PFod1S740ApdZ<Ia>#O{)iL1cEsb({_#+nq&&92!rIj#9}fIKccL*Ka1+aLGw=GC?koYl<a*5+hnI9DJ=;_J491L*T{pX84GBu9eKk-xJUGo7=FCm*%=Y-I)R(t&>Q*>Oc<$8q46t;3hYQEuLv=@1;-n@w{w959X@9qL-Kd6S}<KkS{&ahn`YE1p2m54rSc>tJ4O$INjKwK{HG(bORv9yuJ&!hrg-n)!>r85tQ684!pWx)m3f-sSh8C*&Mm(c-tMgM-xRbSOF)o<w%gceHJvot`Z-L5qrs5DrjOL@>DcW?Woy6?8`}(xKzT#f2LJITsWZ7z7G*EG#N0I2IHWoQ?tu3Qk3W3r=7xFd)HVVX+hwj>>`J(UOTE2TBKnSECvvJj*0PI>4DQB$!8Ff&`VlODLrAL@I<&!QwZu@L^;uip2*WhvgxFfGBX00fCVd1Rz{oI8;c07Wh-}BoGN`^syF6f(9xpp4UL3!Fns6jt@qDep6>|uD1XO;{x3=Tce|U4I~n8i%cSsnqG*@sLk{=(n3ncqyc-HvXG)1>5?LvM)-m6GQACv^h6;c9ujVmq_+VeWYnQP)_WnIXF}phxlj>sAsE3}DIz4BOv!s4l1Rr0#o}@ai7cfge3+1c)_Ot*8cU4>=HP;XVi=hP$wETODjCMHQWyt@LjlmZh*U&$B039G(TP}?PDKRE#4tLTk`kto835tI$fbp0h={Bwf-!mxCesIVN5)?77(aXT)ntYZlQLrbR+h7VDlD%(OI_WPWiDQ2yEGkhEN@}l0Ugx;As!@%XAZ=Jdq8y&ibUt8`hy6{gT(S$6tB%%A`42bwQ<nE!F!m94Dq~G!aO985>}$|N=DCPq!glNVO>ZiB_$cPnKBXsg_Hva4H~Qr2C{VFNg@Fs9_oOA616@bp*IStMtB^e2$4u6dL$wcmXgxKvPKK;4<tXEkrO2~+hE6frc2po*g-E}%hu<kQHoMqp9-Z0d?6be&+_y6e4H)*bekGBG*&;;Hf%l&1cW`v6o@0E%w&Tj0SG2?snN=BRLf|s4hv;M79SoQB+oO#6!<t9q3ljjC!-IA2|>AxT0}xDA|VAYVw2^&s3o;5j>p20n-vubAjJR%R#w)Eipo-<z$jdtfHb4(H2KgldlyuSj7*~#+0&SjNna^l_^Pdi&a-67Y;;*ehnglV1s7f>wQ#IP!azt5>U|I&uC+pn<l+G|aw39RxpeV~k4zFF{}>*EMbdKljXIu^0kf24Hp-_*;_*&eBbVwkOs}CGdkvHH*c&}lmM#Qgo8ps(r`AWUiF_#z%5-@&J?wNnT}#zvx9{>zlnKg%Xo)hLR0fczF<CV|4T;GjSt=c%$K=64-eV~n8WJWdC$Eb`@>dv?G`d<=vaHX@8yUHLc3?hcd6c9Wj6NthsI1*!#WHz73j-vC{)-(;Wx2_0<w6!;yUV4P0w*33KAbn#PCdIRA~v^dc8#9SA@)sg+_YUw=k2=5%Z#fnu_gb?MQy0vuv3?j`B|@Q{7!q_dQ<jvsEF+Al6^OOJ3rgg^{3lp^~TziT_Zc!ls8>#R($MUY+t)lx$*P2=KS@&4Lj9Y{ag2wITcl1zqW4w?{b?%{p@zQ+Yr~AI_GjWeRZ$@%^#bptGd;;wf<&pr*5%nH~ua@CNoENz3%((5b;;_n>)9P?!B+OPJ4H`y`{SH>iWLxU4LIp*M{!swr!eo{hqv-$zGTBGr6%h_g~cQ$9HVkQX3ooBBtxc%QZU`i!qUr0$y-JsLS8h;rjA7`tqV{yqu1m(KVee|ED|Oww>-;d;7QD<#hDs4!PfZyR~l5ZZkE}Ip<vZJJ&GTtvh~0hpn-;%=|=kiSF3?<>=nj@$P#(&ePG+9ooU};c$=bqG@UeN616XC~<+!&imb~*!}J`*_U(f{@T2{?Apz&yvdo{8avnR)%VTSR_1MIf9!_-y6W`vakViwUT5$2+Z;2Mk<oQ{67xAaA)Fx$J%lt_-MY|JPj=}#8KHPQD1^G9OGgnlT$cA?>E_?uowV(LRdxUF+Zfq>$FY5>vNH1-K2%wX_;O`A^;}umT7~2GmM$6YXKU%}4q3auw$|A#CqUQ*qjeyIxtJKkjMh_Y;&|**W1h{iRSQSUL6l&nD2GmkS{O`5Mg^D!s5Esey^II|03ZM(au^^QkcUJ<i8v0UJPkiY0}K(!&x4}?EflGE6v80P7=wTT1ZIF_K!OAWs0=Ig?p!JSV-cKxmjca#3Kf8;Acv}_hIxv9*UWhqDF9v&U+|cHUerNOk%0t^#%m&IBV`N;oLIAurWGLJ@%eAyMToaJ1OVXjZ?j8kuaAlexbvdV%Nb|MQbD0Yo4WvBYzz7F(CZcT4m!{Dbj8d436EKf#~ePGCPubwjXfyw!7+>+(&S3<>d&amae$1>xpVKkbrjb1BXOn-gjSE+;n-WqVn5(FMKDc(u!-gCeTwP1YzPxMyk(eo4XZ{h-1tiqvtR2~pjj|2@Qp_WdxJsmKa-jSeM=#BnhVsu;Fc2Df`4bI7>t6Z(Ej<SZy4mS_Whh;g8GJmo)4I%u%ygkcd>vQ2;!VQ3pD^@$T347rnG!3{7x?9msPA-0=&T%X<T)GiG#xvmQvWzvRV^KAqEd6dei_(eR?wXW5%Alk%h6FM&K!W##OT2($Oznap2R+O$Q=MwzV!TieXPyel&9(XY(Qu*8pb8;tMS2%(_WvbSky`!$AcGl5a_$8P$1k+oJ(E6^No9?ZJEj7SI?`q^Red#1<4JFiYo~V))+t6NI4vJD*5w*_U~td8s?5fzf3rl{NGIZus%7GYNcz73Wab2>wHM7EEu$vd`>qr>07Z)XJ;<(04C_(jg}q+iNri)=mLtAe5jUFky-{O;)Dr(>8i)Sn=nvu*0td(!oP8BYT`$I?{^GtzaC$y@m~IQLyP`n1P@Jc4{D;0>Q8!<}U*TtyN#9Z<P}RmEc%eP8S29pu{_2tj2SWbeK#PMb6;}k`DV15Fb~?mytR!PQ}H)aR!ovC!1gH77hl*J9@r3U&MgMUJXQ@R9v+@s3lSY#D1+7BN!8<R6HPHHZ=HYLz%?ugpM<wg_2WiL7P&NvpFrH_uXT{hw6FEkFuWDx8{Oi4~xVr@+XzCmmGs;?Ihz&ylv)uX(WUb@on)lEF~PI^^5~xTmO;7FG&>rJNjlxAo^S!&2KBgPFC$*w#_c_ps6J$grrGZmM_)n<z#`<3wVDvWny`@x1tvyU|lZ_i}MDlTN2XLqn+ad;{d{!am`jrHfp;XMwG@<b}h=YKZRLVkh**8!_rJax)Oc>WqcFd>fg#ruP8vI143;kdF~O!X$0{RdjUmFh*MvHA25kH3xv8te=cm0w#Y+A0LL--D~OeyZSfaCB8$XFFp{N8JEmrzu5Hlr!0W@mbj<I!gH@>1Rfqc?4tL~+^Pw7d;-H)0tu!|o6?y49s5g5C^ylx6J>4$8^?)Gc#F7@D{C<}7J$*3M;LsP~&NB0*h>nBSt#ok-r)8Y$bQ^rd{(L@ayR<$ftUI9SCXKc+$s@ig0V-ZJyex{OlG3y~&6FYZ16DLABR9bVI>-r0@s`ZKu0)JMk$rYcAA+l>BYRj?a4S5Poe2`{%m9lF<^P1fLCAhd7W5B9s^l}|ph2iGp1q|g<F0`H0^Y-OUnkU5#0D}`>f~&J<LeTYr3#?36$nM*1?a1~(GZnMEOgvK`1L+$r6i;4*Yl>6Nf_{Qwum?PYfC0Lx8HQ%q%>f!N$lOCL;9pU)(Q>(;EtAMUkbW-hFYcBFLiPqxKge+^l$d&{?4!F(vP#mwnCy@ztEWUedU%{93{8^q_#xzl=NV4_(trT%|*hX!f8g3@lEn;V1`5-S}w?D#YeexFLH^{NT}{SF)k%8n6&uNRD0q{{>LVZ*Z~1F47D{?<VY+hi`&!Vn7PRl;4PIW1P)p74xfUAd&g>&w0RL^rBr1chBUmwSlLA1RH9WWk<{$%(?*-b!;s+nk7nz=Y|Y56vqQ^LR<^gtb%W`*ge4M^W|oQ9{Fuk9kq`=jf@0AQ{dp(tWV0Kk33~`^M6-O}Vrmelzbumt_ps=gQhsa;g1i7%5DpV=4H5)zm+FcBeU?T-*h*3#vG`ZxOQ)u^X5%z7tmqm41R9B>h_9(9;^E1W?L(ppNxY^aXWPFZDfkE_+sHfR1YsFP9Bp7tKp7>4<DUY_&rBM)i(Kz|1{`r#NA*8W?LP`T%SiB?v+&7awDv#S_^COov6`r6{mBHpnnm`ZR|lTAut~wg-o^>E)Kq45*;SHgfvz{1RB5Q#@(<R)#g&7o#+YD3!WnDjvLiAIVK*&9Ni#UF8(T7KCKA$~;(0~a!}(00=7ZpIr9{gP2<_oxQ38`*oOzDbCp0l7Q1@?}4u(0ywMFo*uat!E4JGJ>g%m!t46ViMY&14Wq@-n7P)-Ur_AJv%vajW)`0x;8##IR~j8a16IQ6%XpfFSP@rG-pvL3+<Xw)eEKt<HU0b6F9NL-4kM`W&uPE2X2D0Yek?}n!=i^8)pK5fYj*01@Qd^KvzGi+McYnLiw5byGLk_k`;mN@B=mnII&s$lcb;k!iml&wg7fh5GsMh6Gwj&W(oS#JHB0g<<X@TNzZWnbV41H&R+P;OZjzCczD4^2vpF2M@CA@eWIP_zc}hMtYYP;DpHjI%I-vm;eMj8_?}9#pJZ@R8&TT$zwy7m#&00?X=m7<?tu%K{l_<X@aOFbVSZsOQDBB%;Z)l49#uEE>U9M?h59{_u`UBx@@lHCRun#z}DD=n!R=1-tGEfM+`5+D3oETTjq1OSWQ3)xyfK&~_|gH2SNM{pd__LB?s}jK7##osg00@XtD)Y=VB8x4Amm#MeBxSvL)(9r3fOZW$>cIks1`V?u#25Y5d+l4p7y3Y)DsK1QlrqOkCjq_zkJ6qe;?wr^7G#X`#bfI{|X^tt{vso~3c(IsFMRErVQIry)LRKo^1?X4T2w84Q9>NVF=B@IF~*G3r)-67Vjqjyi#(#9gjIqK>y{;yDlyaj+WCrWZl-YtIj28CpVV3=>+2qw;bJ#hs6#RZx@Pck2GQAG|&HBLDCN97N??T@5=QpRH7FR<JNZqRsZpYI<LX~VgEPM$rJXt9^65KY0K_l-0?{8m-n_J9y3+u1VO7CJ8-;$`&8fV!}~CLeQ;KZ)r3zA5#Z!Z3XN8B`66I=>RuhjE6UA-`$`cYFXxixI0kmlPXf!jTTW3iaVp%3BbnA)XS-7rUs6iGMS3oX>}t&jP_*APGz<;_mP#G2F-qFzjjzWEaj{5ys5XC*bbXnz?={p8rt<!T?Qm)%J5jHiI;PJ7~F&qMb#vU!|s$+WU`Y{-j8M@VVzt(Uca6YyPz6T5$}-f-R&Ij5hAhc1mY$*kju73zV;LZ|>V#DD$D?aI6w#Q$dseiLfstcuX?YbF9=&`zLmwmhPlFk7kH)stDj|>agbN=^1b$lbClaCg_DX&cQt8(_5vA&AcU*;YiO($Y3;6{xeBWSB>=uRdvhMQJ9_YEsq#&8QfGb)H2LQW3s4L`&saCXt)9tN&YEq;K70M^kG2z*Ncj_>iZ7qa7kEr_k8Ll%5FX3{<MTkR_N?)`*Q!`uNWvHCL{JsfI(4k1h1}IDPGW*vx#I1D(^sOzJCa^bMqAk_-<N($)bX)DvSzsw1C=~Zjnr<h`$QE)?9jmj>gok6Y2Xfp)_}Z(m8r~j4kRuEEjD!BK0@$gjcy{ZhXX)ACbQel%W%)DvB2BR4IzP0`#MqsQQK5{2tLEo#fB9t*L!SSTiWv?z9MgO9@9y+I%VzhhfmUCA8tmm0mh@?P-Drv9UOW>9nOcmrv;0O=8B6ppP+Tdb@Y<=wf0uw6qfGA|9E?Ce?rDl*E#9+Sqx{K)+4)2dR|=EB^%hAp(BduSmx$=n9PM*c(j@XfVUW=91j2>8fy?*>;E+Hm~??$zCGzJ@r&*ObRGn2>u8qMc)-GG7U1I$^9HN0KB(1A|Jd$2DU|cIBEhU?jAU?5iq`zje-FxV;QZJ4;dGs@;dQ6-EBR^0m7L%6NBn*c}~iDkmx}$7I{HMK9y2gVwAbaDYx$}aIOjoJF6@Er*%pJf{btFl;7wZ9PFZSUS6MHX5RwwI@sXisTN615!FT*{jGc+GLi#HF|S}Vt6O~X&Aw_Z-Nn$*Pv%#U14$U=q5EI_wzR4gc6^Q3o!sU@+?RGzmF*QiHzgo2Wk(<R6%UHJq?dTw0z`S*yG7Cl4VLCLL3M#BBWpb~Ozpv=Oocwz0sF*@&D*6CFd3(ynMrDLLfU2ahy=tHpnf`KugWf71_?^?;BRXA<crcycQ^2m8pL!s?KYM!{0M5)wa4Zl(v7op#!g2<qDld)^yzfNH*Sex*E+dHl`?P)8sSmRt&o4uthT(~5#<gRX9wOeF2e4}^kdM(Ivm$ex{0s;y?P!97h6xa%0winusv#<`{E~hCvS%3be}A+a%{rNaWj|pz=oET)WdR7r_lh&P+Fx#-(R0@PFvkxhFm3eR=11hi2^CF0}nt>E3k<xI@9T?vsJdn@JFCa8X$sD_N#4~7<k5Z<+L@w#-ORTs6L<iUCO9ZK%e?fz1{cCt73P`E6I+*Q8c-?RIR>Ho?5UyC^0>$?LzvHp0!NTO;0YGjS7H+c68VLxYq}eveJ{fp?M-6spNttIo2m!P!+#!f4QAI^_@#o3MF0OKQF3ghG(Yfvtp>GASZFP(X$2`l#rjSxALYLCa$BsF|IFgNhV^cF{6SiNRVE3sYhjV_DoyKD0wOELHWM7ZI?YFKs;2LZL43XDw%KS3Ylmvb3Xpn`}_AKy~xuEsvYqbbd*z-jY+f|ChXwuyg?6X9sA>UX1<+Lzc>zb2+){=V)6kZh7fGBz2nEHs=(7RBD;B}F{7_0x;ONMUR0;OJ5q2#oejZRCz2zM{=_``f2P$b5|Rz#S>#`tl>7mvHBdV(8DUz_9h&$$`KOL`$--ovDBW;Q>+h^>JTOSghwQ*KTt!=S3!bRBOH8|hlG19KA>kGWg4aFo?iMwh5NxO(4q*1WC_zrzY9m@}P>n-;YhTmhw^Se^bdeVWmJbI_og}W~M|UMr$(1xL2>^kadq8R~sGnx2{{kp?%sqrI1LZ!lTjbmxI)o&kAky5dbMNg`8{l^D&sZ{0e_!27!3$tC&Pn9lE~gdWCszt4#-UIRUPHxZqr0fo7o~h~6%oeo^zqx?WRs&N!}wOg#8IspTo)MvCSXxQbN1_#==<R4Ryjwf$u<V}Pq3Qex4YQ!EQQzJFfVXHgO}gS^25#YKN6nTmP%Q*zPra(B>5;arUE|G@s3UvqKcoB3_i!NhK-o=ZVyN=2XOp_b61LQu+o9{aPbuW&;C_M3PTm@$C0v4;lJy$+f`gv^!Hd1Y6o;qkRlO&tGtB7fE&p9%@Ah{`sW3s6{GZm8haH@TO_2|utOmx|4<LwR1VV4W7`P%<`#+)3A4eT56EOm>HG>f2^|Y<{%yA52-vPD(i>*<-)F7FKp6ipl`I39q+_sOi@?Zx+~1_X6P!4gUy$y@8&k(c_pPfb&05a<2i1u<@uIw|EW2~|I7eJth{Y|>rlC+;rJr(i>n{+oKEvhinWX`1BT>i6+CplV(tbN<W1q-@_@xXGdY_w&tlC2W8lDewiRE{KEnaMma11cJY8OncB5g>=zuKmlKSL1H6ySy{!6O#4L%s<m%wV2q-S<GunT-d}AQQo7kfZk7T&@Eua>{HcqWdWmZ1X++M`c?H<79kAdT;8AQh|!@X;G6n01imSt4RV)aUC(l@I7m%9)BT70-Gr>TL{i!seZJ*l#K^*fxMh}DPSfdmMbcqWC1541_I_VOXMk34xSQoD1?wZ9`Ts~m`j>CXufOfF(L_H+$MaYJLee=#LLSuNhg;&o<K4A@x&*efkJw3k)Wsp6m>14ebh#;DTSDeDe@NRcKQ+50z^6mU(cyGXqoPmTmstlrN;vGF4y<p4-=<qRGV)05W*2<#(>S{tb1K1_zD&5h;@k3x2@YHAR?CI5L!`_nF_{8XM_{a_k(NqnE?qe2)AM9)7y?a83qb+L_za6r*j1f9s}=WsY6QhJP$A_ztoG18_#P5---0qJ176B3H$MDPa0H2QE-BX3Y^A>1+1mde$*!0JuNn+C%AZ}I03<60u^6)OG6~2)>G!@2yd)(4IWKgG6o2tEYb>@yiB)>a%^@wI%ch>e@(X;$-44BDJu)}!9WASEE4q{gdU>N3#tvq`)oLkT5fscpd8wyDB&Z(6((UQP%BTUXZ?L?U5<Esa$qjUXsLLs#6FK;njnG5%D){NA!AB5Ps#@zw~_!7Ycq;#uMTLlr73^2L&tzq$S|$y!1fKlqS1)^EYP1nx*Gi_0)CQkHUuy4@A{f3S(y?U%=5fYS?(-p@0D-Z_H&`!eDi)4aQ#&9cBATl1i;b*6i?}kG9HHYah!??Yfg16Qf(hs6Gn<@(#ecC+9RXTs^Er0#r__`yghA~h)R}kyJ>ziNS33NMf{&G{lTJgO3a<xT;WtcTM;C{9Sxo?C~<Rz)=^-Yj+jf2=wOe$A}yO8RC2(_8_$RJGNq485VrsRr$!OAY>)Y*%<v$d8o0!pij1ZE9<-Mc`ds*=_+g)MU6kSi(7+y6sK%#mn>0d-Zb^p#VvcwDQ)YY|-)LB)WXkV5_I2b`!J;38G58(<p~X&nIHXQ@lFuJQg0)X2mw|ks?((u<vXirBn|F}{C+38$LmgA%3kfPwqLaq7N~qi*+tdJqq0H`6p&|6MiFKQ&9)LEYp&UxI%0Wm4wW!;yjDz}y5t7&uK!<<oDem&M8<J>^j5MJCCh}h><rbR&hvKM$E5D%+9^q~UA~d*mCjcMufz3bsHnu`N+0n=ixx}6P9sSWqSd_+Y(J5h8&{m|(6I&1qOZu5zsq9$|N-mxQzQPp1CwfvA+)ZLbWbc-Lpkl$S2X48ga)XaR17ITm)AG)v=_mtrqR0P-c99knb_qam0zW=FBrs16k4U}0Lh;}>rlBVB5XA-WtivS<3RTvyVXPWvC^1Uv13+I~{RqS*1`;Q?=+gbZEGXV9gH_&D6FoSL|FDm5KyvG}mYYZo;9<7)f(rEX{8<)j{pj+<GOOl)xnWI~8Xsd!3`HMi!KQ>ATYpd}^wZz9S`YM#2q4!70Nt*CMI%f|%mKBK_|VML@7qp}m5Dk#3ZS5wsFk{&n#>lk=d&553V$~?ng+=}{OLHpem^fx<p`a5bRi-y0KCeRx_S%H+mn${g04WgDh(_Eapa7+l8k&;0J`KQmoOKSy=y`}Mg=$k=N!Ye)xYkirYn*rC-`Jjm=}1n2r9$9TGbKK!Ogc30~1D0zeQLgpUCF?ea&J1YJp@vvPT2QD0C2{HGgR%;F~P!-gf=JHbU*5r%&#g=CLxFV^2BX3mykhCJcD}(y%pUoRx+Li#P<LT*<?75&=PS(H(%`TXEwgNr5}?lhRgSwdjORWJ+=9JK*CmCq2pqR5j9#U^1m>KDCa0rpD*%AnrOQ&4^5fCpp}wM(&7N_^COVp>ORm{WGN3J<x$O82=xI+3ky8i!sTp{iibqT@XHU?5fA?P)knzyI{2IpynI#8d7BF>h%U;lu?}l3{BKL7OKfI>7?EAFlkA;2q%x(T!j<$A8#5w#w*tzBO?*MSHXz$(d#0uSZ4cK;rRvz)g~NU<Kns(I<VD`et{H$gst`mZ2k^mMmy!yqN0aMFb!S&EX#68H?U4+lpDC4s1l;nF62E)+v|9zh)E&E5hxhl>G&`hP-2?@gWtd+#os4|%2ve!J<2CejmlS6ABR#{xKxQ@1MK8}tb%ajs6_D<ECD*5QGtes2g)la)933y(u_xuTc|01i&~}JTZ<;zW<R~`#Z^B+0kAI-Fhav!YUKd-27)|?yKA#AJ)l4>m*zn}Xkdt+%xUv3Tb&~ORGy^53D5pM^{?wJvD)mJojHP>dNyV7M$S*^!}Icl8RQ3X*Mq>_K+@INQGph9-O6;mm)3O#NdOr6C}{htTPKaq%nH|vRjxa$C+WDNb&)=I?09y&lYm4_(=FH>He#Ze18%fy!evcoLy?)(@W(e(b%v8KHe;JHFn;^WVYL?gJ4b5lpBDj8OeU`d(yHf(O|e=c!0lLPuNsp>D7>cZc*RK*?WIF8rJedn<lWgXTz1}E!As=~K_k#ldI`B4MwY`6hwoYtx|{_hb7GwMg~IMx&d<Qo(g#zQ20+STqOx-dG@tQR_<xH|&0PKdZS-xHjMXnejz3MRNN`}C1s*HJ4Vs920O9_khE($zezM(9K&4h+WBs`g^O<FTZ$;M)&Vt%*dR=Z(z1Tj)qr@*sX%J%wPV!};<-a9{>Fn9!Nqrvh(+wE_<-H)sBN_!1RVFO(>w~dKAJiB5a28XMuam-Si_dM8_+~Rl((X(C)<>ImwiF;#BeoH>Uy?!zvnhDA>ok$jKD-2vgZUISbl@Xe22d!<0SIjKpHaf8Jxdf-EbG)L=#~X4SFs|p=f`$aoj-c~p+Qyh<D5OJPDcxD|13vOWI?(cQ8{k3)yAwNbY1)z>`ml$adjye{t?K!6*MAbzoBd1UPApx1zR5vsA7Q>0P_afB4$+rD$@*@77xgSmnI!-nUp(v5*{gBdhJ%U?kGi1VK<`=m)fg_?`B`D@IvGLni9lIR$nRO)yrcpZKB?!6|9J#YkW>{Ao5c3XT!V{pn>ocRbjB|uaHi%`NU`3PUfr4fb6Qk;QAhg$7@+EX{FIGnVO4&Uwxmfp>NV>om(;KG7&enkdz(%cOW=eX}IlNv8<{z4t=j|dffm(6ZwuDZzrjgdu}`wd{n?Q%P?wj$&53yN1f$ZgJ;{Z)cFrk1SeR|eYPiyIf*+<GyDbNbZngg`M<?EJiQqaw<tU^2}79_p>fLEg0*C~b0X*pIe2wuV1QL%hlH~9&6;m<Ftch|he;{d=GHtN1lupDAV7V*MqH^>C(s#V6cQJ|3c)yso*=fE`!f+2Pow=`J^*eUH;z~^C0{?CtyOPe8ldO_=(csov?ORPbR<Yo5)M2~zug?ftMdJ~?>3Xa4--sTvsfNd>24lNp0B4*e3`W4tr$R~7#_6wL&Q{Ue3XLZ5ekFIK*5oMc>;qkEvZ=C^sVR1=B(c5tG#|b^-7@)rSz~88d)Q8Cs}P!8*ueyA0V-j?X%ST(_aWxcH*rvYNIjIC}~H6A_#t#lJ!<K8*SROMlGeeQ$lbl_L`-sSJU}Tp85xlbIqh>4u^J8l*R}sb4|=Vl*`*w6@-A?g`utOK+VJ1?TyV6Q(F&{&{XG5ZJ$b2&si+2M$ZJL#1$TKd9blb;;>TE7u$?sjK7!%r7>%kFeosMQFS#tss+c$^|_%Bg+qtKVl52_V9h!5EQUujK42U9<Zh)Li0M0A6Mz_a0Fd>i(Ddg31KeWaJK!QWP=0gM7EGZ%QXL6n;wXony{^Mc(fl6ysy|-M#Tps4J^Ss!+VF9;zO9)p{5^PXq5^@Eps{7Ym>$al_~?nEirME{`3T;`r1cGSItGctI=DuShgW^nLE3VXaXfUDFhE#E^Rx!t8}I<sDg6e3mXX?MExjL2fb_n<rJqoW{YbitY1}M@v>;E2^x9_n9v?Nwmr=R6;_Uc2U)bQikC-n9;3Fu^lcx6?X5s=3h=W(gVmWZFX14GD6`pBB0u_+xyI?$)xb102SBdlPC!zz2&~O_Q00>`$I-o27CPe@>bGbp8Kc4<{9Cffg6sjXkEIXAChucC5NRX<azWPa%E&A2Hbt>5w{UOi+DiVkZ0?n?cz8@k3w|Pa@HL;ZiLWSqO!UJX>j~HJ#@)p72_f?@FN5f*nRZZ4Qp-sJi(E7(X(5ka#WUAjmxL4pM4`ZwdNt4gQ^_=xKb(6DE&EhIzFIQ3E<oLF0`>vwPYQ5N1_-VE(!laG6j1B~Z2;fKCeP!>;1i7E0{4_-4XR76`962$T#3v3fbm}C9zpOLWq3=yf>>pB23g`e)ua`idpCREjfayQf+#>x^OW1yAT#j!hirhC|x(F1{!^ChsGXDaC#a{cp9g<>_4`01gvBr6&nPj-NaZS5I%!f$vFuRZ_a-u~JA=X8X!c9gFA8<<97&+2uYq2;4`m#7myFJ84RK+58W3^D?H-7gQN4Z&jaadYK4v@i&-=rY_ky9x&LRK6l2&}k!Mf!+?p_yhXHZf+C#aRfS?5sLXVn^<A8xw7Wjup?6URFc;#H<a)M^r9sH)oaqN4q#Ze~IKavHx#Ghl03#-#>@F&&$*det=#I7#|teo_ZV3U>x^7?qN=qpWZ$0%A&J#bJ-%&16kkq|JSHuI_JkYU%M<(qS&_4t-`luDaGRQ&bFJ)r3$cX44NUz{?=KG!r@;Wd>8RK)!3LmMgS<illqqz&B~3c`B7`g55;qcrMP_<YuxAMzUHuYtAgk9u#OCdOthvL#{*yy>6@Z>LmB7AWBlXg7#t&;7}a6}xCSzbR?u2X_DQLG*W&<_<t3F-g5Wu@U3*0t78#VZxi9_6CU5{{ZUxXlomEwI?ag8eS!{v8U89^azTKje;={7^AU@bQYI1m3ybxCTa|@=5dK96dDk7tj=PnRH9<?YV<0)zTH1Y91?HF|@oBIiMovBG)l#{S8D%z7FxNV|lq{Gjeoz7znI^tZ=fL+HLT3fSK6s_iS5LWw$yWtCN>3Dp3P+SsDO-`41YfRqmF_bfs!q@Y|L89iXqw#3yRVyhGFypJ~{*+dmykwod?-xr8XZz2!W|LjSu3a5y9Qy$sw`)DOgVc|9)6x`c95#H*>(O68J}mN)INHs*#fT6HxkI>gs$;%$rCw@jnnR1rxL&rqHudmZdf;t6vxh*{k2UKN5{HKoo*&VwVUqL#+m(@_@gM{IqDuOxTg~4fe}2AgU-c8+oSj~Olwde@{USvf8$?bvB;^e`U|nSZ=qE(!W;=M=!A$4cX*SA4jdAlRnv6Lxm2{bOMY0Nnz4D`h;PGEE9<u0MCe<L(!wrY(-ASAc)ORE7o~<C{nMF5Kczg<xG}8o{Fk<#FG%qYP9y5b74!PtggE<D!1AyP~X%V~oD*)+$hmVF(z(5)B$!8Twn=q+d?nw5<E0JRsJi2&RnEw^Zv)2$6{x|yq4W6FH75Rol*P9lZR;-f7di|rP(6kVkvp=Ju61^0mm{R)^q2y|D{1M|G->5kDKS{yVRS8W!`<AK>V0xGtT-nQxO;8c=BU_RI&^Y9Dmq)3er5B_dr@xsFzqnX<N$MYdEZx=yZ=|?_)yLxAj>sQBgOnD`(uVZz@hoLw$AP=~J>CO`$3*$yA{#)Qj17t(T<;+1=N67jI4`xPU82(`*9ZG8C;TxKm^*w6;ESm1W7_?^@-xjW=x{*e(1mKS<i1#2^?=(rtm*!u=>@Qk$_k=@K}M`b%Us8y)c$!&oaQ-`PKou+l+c5q%D?gXC)Z{aZVnH6P-6=|V8%#XH5!X|v6pzErs|9p_~}CHiCAKfFjCzWD}HjP=vSu}CpGmY5#UscX3Z?uoa>f6WFvq%0>frUO6yC>&&@p=z#7qq3n!8?2B^Yc3OV>wuZpcc^BZT=(%_yruW45*yo-L=EmFliZo!G^Rs*7p<>6GLpB)U9A7PjRQJYQ0shcb(Evk0_eikB~5J%GD;#nZiUsSH$@d6AeJdUdeM3J2owbP+REC>2*U5G7sr1HFOux1zvX1KHegz>Np5sNsAn7`;MD4_%hpe_c7=s4v8uFv-=k;{=P8~G5d9|j?A5EY|E!U??mOHqO|kmL<SDm!dVGJuQiE~%rU*6@j#&9$Ss`ZNn4>oa!W4uJyRLu<_hI-$cd{V2=tBJ@gP!bfZCpg07MX<yzNbMGj(A!%u6<Z(XxM83{g4uszua4P^}zj+jZ(O`Gb#KrP5vBx1B88?nt>TsIK{w~q6Dl(Es&X5aKY>?i1Hf*DzmmAEtfpeRA&Y}awx3KoN|G-Ey`A3lr(2%+krH-8)_?(d)L6I~xwBUjx@JuSh@!<(PLdwYCesQ@r^}PZw{#0*zi}Ld_y~I6<{P$asIPw&_BhJ`?BO{{Urm}IdO9`$mHMtj2Z+hPqb<t1wsKRuy9_|Dob_2C(yb=7>H?{I~PLl_~@H2mYk*?K|%-MX_PT6742-IRBWIU(xZDAI?kAebx@OLcS$>tKbJ6}gvDtebegV`PND@kY+L3|&yArjK?NXf9XnM+5K!=^bnn6yNx(7N%%fo68O<SJm2MUgMXn_!2E?=E%i>=xa0+DqUenAmqifsYmvZn5<6knVof5%^RPSZ+F)n3WweYMtn^8f1=RQ10KJoSPos(J&#k4$-~n&8%>E(+NR^z#|&zp9sNu11q=|B5ByqQ910)umr94xr)hn{1&s|AzgZB1_QZT@CJKlyqJ-_9&GGDb%-4TE-74Dk7-Ty6S`FrrTQ6S$VkEZRydp2G20=Y`FlTS$BACVR6*55Q^KNpqE|*1qPPK1-jOk&oX|VLpxG|7rWg2P2_Ml24r$GXTq70PCtwkCX7!OFs^C8YcWbE@M5QY|(M@TwXx0a8wT4n7?0SS`=PG9(oBDVgy<44uS@|#FV|yJc;Gs2he;lB`)r8<>bqAie{;0@4XBL|-0A{dEQoJ+1qevFM;Y9ba=#nM7Bdi4?=~RfKn<rYD53I|`g;OPzdUctyhTRNyvG|D<iB`p<B>5Yl96=S{o%NW=T*{h!L#Eo|sn4lhK{RXv1h+2Y#>sG#p!a;^NV;Tb9)n!7V*V<*WnlG**WnzCB}o0Jx-n&G%9`s8$GV-DOLCi*iy{Xh_a@3L6ZV(ej&UHWebqUfnoC2U^_pQgmq(8rB(awEjDnsrY-dB!Y+=|Cc!`kuF4`DSMG9@pHgS&@c-@1(Tx&3Q5?MkhDR*s>%xVi(jY7$s(p2F)8Gnj;j;~LB3H1d^aGx)H@0!F-&Ld`6y^_9H3x;ouM=v3KcK|sQy*=nKX%p{lY`xm}zg#mv)3|_ARNfKg2DN>i!Ida%#3|I<>I3LflZV{ZaU6M2%26jZ9T$ufspR6l-Y?Itw0e2^wV{~!qg{gzyt0YQ#ENxNW;#W1{VD(8D}Clh4~XPM1tCRIxYG<tMpLU=2f~ON8je4e!Gt<61%<LW`Lp*o>^~LiU_0s#u{whpJ!9$}XfXHcm?)ALr*9{EUcd7XV_Kkg6mw1BqnA^Mc=47PWaM4pt2y_IzYSE_)8P6Zpm5wc-#ujmngI>y*?Vb_g_1bo9arpGe%GCd`M$UY2AZ9=Tjff>5vd{Rzhb9nPni2C{pQRfA>ks!=!G${k|~X{k2CYWP|*n|Cr$7gmCJrYaDYt>;Yl!dt~?CcF0<gF&>Xd9JQHb1;}^S9PI#LK>-J24Xo?jQ&>Rh70p^|+kaML07M5`QcVP6LS?fN*S^b9IPaw<YOndXo7{R!<<o6md%H7H@!%7;6N!4a7^~vWqs)7`Qy}2*{A?WpDe(L^T(jfezlrSskqy@(<xgQ@b*vgfiX!%Z0Fbk%$>c<X?>jq3+WgdX<bj|Qiv;cITO`LCpATq0d#U`~>%??4s6}HSt`<+!jx$p;<t9<Q2SvFh1r(x0NV^v@{x#$rI2SfpjQcHNwpw-w-94zsh?WJm+4chMaf(=1uYvs-rq3c45vzC}mR&BZd!8Bmx-wp^eXuzOun|i4%Do&sgg6W{4W7U24R(}~>Bd3a=0a{5oE1TT46qp51{9LIxn$_M|YQ_3xlW?Mvl9d<Vgw!O@S`?mMWsZGrs!1)qkzQ3<^b}f$9Akw=>Mgg8Fv8?OY5LH|TTT?+*83P-Vm88yKtHO%HqOcR86`Yd+(=uG6SZ`5OqO7QS7l|D^gGUQOhHpaK^2I1G%Yov7}Gpj+0|@ox2DCN&2I*Mqo`57DSidteODmrN&k>|D87M8m0qsKcQRl@jxQ78-$c;Zas}W2s|H_<9(1uJ>g!M*wp5H0Bw-Hj=i*XoOy$E}-N5|$zs)o22H7cEam5QhuzWHy_LrcB{`4%$FduE}<Jt%buRL`gNwE$9da|hC*9Dju@NywX2y!<VqLKjeyZ-*DTx(VkRS<g9rFAL{2HT!nhZ!d)bf@GPsl=vexx$p={m?(O80nZVFu862P>GHZL^=iAiHV0De_?2F5yGdFgu7G?tJOnw{YW1#F_6Q12;oL80Mynu&o130!DOZYwkzpVt$%R)21As=g+No40s{`tVc!IcoZpCW)Z+4He<};4&17)QrSFSjbOsF7pLKus4UySyYrl2{oNmxNnzz-K{D5*9POtIUJd~AE&LF>3U@S^q>+d6@2AsPMb$B+i3LDlzJj*q+G?w0$KBm^guSAb=tBis0hOF^A&&u?i6I%`Hfu%J0e);Ca<K2a7Ywk#|`c9k`D+JL?T*ShQ$z3teEvzz+B{40)ubF6F!v)YrYS{L8V1)tF0FpeQ8G(=t#Er}xal_(CLIO)j71SDSD`TZF9&C;>-3arK<kHrpv4$|7gJ+ks2aKG<y6S4|c#{hAhmz7rmM0?_qvCO&oDteEg!4lj6D{~`W;_mm;ZXA&oQ3s0)swpMC_V93U`>F~SCLM)u7z3&3>o^_89!CUPVKg6xUn#8R$=kAG|d^V`dI2l8dosiXP6tcx(Us-{>u?Bdp%kZkV|xJr^qlPc^A4&o6$9T!c9HB6ZoH;%@NI^Lxy+}EV4b?b@G%4(iE;V+KBH_5OSEU{hi<hrzUw9R3V%)V)aCI%f{vbYtrOL0w`{i7EmlVD`){zQmJIldiD6(1~@q{1A@I5cQukBuDV3mYLYjP9DW3PtXg3g6fV5z9^+kBJHl|GVRp;<Ju>v1oV{UXQ%0EaM$Y@8rU*lr(27SXX_sK~*Ia`9L%N<h0&5azMSU83sW{m3l-lxV8MAlJDjQ5hN7+62U56Me@^pZu*Nh$+6b<5MC8zZ9v~Cs0SDPvoIuTNv&ma+j2_kW?<A}_K+Cic|4w!~xSJ(JH(9+<bPrURUTV+U&Xy5t*0P&~fh$CSd!FfYu5K5bOi3?p;96(Vk3&W@uu9Al8loX#2@Ms*$w>;fa995T6oCD@cFRy(mpBH+;K_6j$C73izS7lGvSLdN!rJu<Zv8(FA4yl-oOv<nM)}-AHNH9>y8c$YfM?qnW64A319%Z)T;>Rp@NEv>@6o4dkWhhfZe%kadcj+`iZBLCNQZTX1(`V8NpvV@~CMkr$c9F$xfNYlBKEwPqPE=kA{=|uA89Y-dMWNMDeT?`*A?}0NEL}|PrO7DBS$g~%|3A@ybBYvbQ-FY$X><C)>(5XTFsY7x@C2*VS#TRd0z&zK1Xy1mAKla8xL&D<YuC|P1;!}piKZa84FHD1pj`Ws{4_@srYm_pVtPzk6Jb?4q52#>w_}7>8{`y{bJN7q_rY^l%;{43>0Vlc_@zK<d(Gbu|E3P9j-LIt8fjvORorG0ThszHBwjNb0c+h;%nnfC$7Bslw>H{~!l43L8fiiJnS=1zkEM+<q!9mjBqYNJ64IfURZrnb(16_k$b1P%qpIz<w0muV`&c_l?vHs#es=n`|DVOVGS9!MB3toMm8P)$)#nap9?uVKfWS^CWV8sT6cRa;K%$sdQHZ8gai}H~#n4<QZ`6MJ!2}G&g_bO?HOoHY%~&WI;<Z{KQ(A(C<kBunlOoZBDDme!r;Uw%Oq0(Ru){~=d^(i)>D2L#=d_OD6{o+Mi|eN(3d7RQq+EqWlT74pDlOc}%dYIi^Gu*=!hgv`h8cc1Gy#kUiKa<U#zX`4tTb3BU*sHCsoLu4_JDKBg<#DuTZgMPo2hRuP-H;R6D$e(+`lwEG(;2~y3MH&5PdAm3|xP-6WI7+75vddPPtvI1x+!5d?lgpPKNPe_eFg5d%wL+gGz+Pcr!@z>EdM^9MDekLK*=PSM4jnawwCS3yHB&+ZX%oe?0B@i9h+VA=R^5@|%5@)l$SfDj6#3bku);ojFCB^yFk{Aet??*ZkW1Q%!47*Qh)HIKHNRZ{l#;cskvo^3-gE`h%^FZ-dD=zr;_8KP^vADdQatl`Y@Fg)D}mI*q5y0}8?)dKV6AV`q~t{cOzUMN<ZC`cmXm0k1B=1^|4*2=u)-CZcchEBYLV);IPyA*7=g>Y=@vIoN7)_`YGU@c)*6l8!8Y;7x*KyuuTC#AG%xkqH0mCs3FQ!aElf`vkY~M(@=_$1O)_w$AGT2h_qoG2VB1Bz2bWFSSTZ&R`myNp_Q0d$9{NXnoGWZwaRduq{&Uh)*Q5VQ(JHtSx0e`)EivGfvI><F~uq1!`F<&oFE1DB3FO#`pA9oSzUArYO3@Y;x<W$A@guv*GpikVpzNh}bOSj0;rEjQf|7I8r5;u$yaBsM!i*#vw4%O%{r`V{Sk)Mvj3q;xs*|^zntT>;6Tyl0xF)1%iH%?@dLy$f`!=j(+0?Jv*&5z#NmVj6GLk2s6gDWo@T!uv*nWskTlu3>aRnXNCN4HE(?8c@W5kP(8UK)LLPZgra;QK*B6tV&BTS{S9w>lhfi6GQo)^I{^yBrsp(cnv`?A_j>s@Dk6v(IX0PL6|ysv2IZYQGjdS%vf!^!T_UW$sB+E6ik>6+pVP&DKr-jt2!#GAqbC#Ej5FD4No%xU@3R9AuBUGw1fO|Yen~IH&Vmo{RH`q}XFSbS)(5l?+k31&)3xM}M8=sa-EOtXMEm4GJaBsF-|6>RnqqdL8^Sb^4wZD+DtV-lGRpVp?DI!5&jO%s5}2q92vYJF2pg2dJhTaUxofe}Ya9znkQbol-Un|A4eoYSPO!u^q-6lpEL(B~*d)G!K8D3NyNgcjP(~=pzDg=cnA~yIRN=@TjSXq)Ol%6g7XL=~$HJevT)QF7lQBZ|mli0D$ydsu_a7U1%$S>DlfGIsSCLOpv_PXV6r1eD6z4Hr`i2*>czmyoltLwqQ6f?Px8J)&kO9TqXiSnRg@{|vQpg$Tm_MeuyrU9*6s)sfu<ly#aY$QsX~DjhN3x9r&ls*B74ri5h69^{QW!^fz^BOT;zY_GK8eYMpVP)9;8g=EuRx}~!As0*HyYMTliwOkU6edMOR>7=GZtUCQMpE;KFwpFKO-_N3js|SDMA@<pc`e4@ddxCS}H4{jcBDeb$ttE(0jVC$Z8S4bRypHDg9L97~=~jtyb0~<wA$y%H-^|INb1LKxWWUeo_K)!emvTEP%-w#Fla7bK3|cPTkH=`&`qFv;9xdP6~`8xNg%Q!8ryS#`(;4U_v<NB~qV!0rW8mFI7&r7085w7_U!41@C<u=r5?1W1Q(8q;k~d(5dG`zkJblOpr}Upl%m`K~%&V%!2!0kxA(^QAOm3Gi%s#*2>UCYIxo9)=F|SqBL0yThIp2Y-4B)r?k}<xe|hxUB!UD^7E9)xdj0$jj&n@LRx7amUiN52*|-ce>5Ndus}@pzQCG^!%#6#Nn1@sj16jA5L5Up=kZ^wL&c@|fJ~{Ekr2toEUL{iiY<s*6Oc2gh0k}TiRCu$T@sJPORBDy-rL~M@^L)J8Alu!{mD>dRYqW(+8KdzU{Q3CqzgMTRrQ9%PWcL|hbD`LS2^)6wq6L**7mp=(Gc+H)WLU`w7ffq4Y<X0wQ|hdFj*AGRF|Tc1v{Om7aVp(zQ9F3xhGg$g7`O*HwD?nFJdigMhdQxkc_QBvRHsYt`-b97YI-S(+8sLy@R0M0no3p7r$*UUh@xS$q$2(k2j-AUh!ZdzPCVGDGBvn8)gyYa>V!`;5W7YL&1|b`;10B;(xOX0-nVQnH}R4_n(yE7sdQ+TpO+!<<AyPS3q$EIj-c>MKh`%843UFBp-vVJk+SwM1I|k+-uZT&TT{{Vmk2I`MHRd^`1e=G=>bf!WgdSr;U!jnC_Rhx`NehZa9JS`MH&yIBWb3?NaHgeMy_TMHa;AfI(nQ;#7h!1W90UFC?+@U~b#E2_6><Vg9)vdC|I0;QWxcF-{J~SfflgU66xvN-w3h(<EIizF46-IDnHSeT|XhPAKhifud^&)rlPsTkP%d4Sme~9^lnGYg4D)<K>!$00g&mdIhy;@H`NXiFZA7Pkp3xcQ1UjqDpf7`#blgU+bdE?^0f!DM<Buo-eR2oqlSaLGv4B`^-2FVZ8P^o##wXE4R$sjQtFsFP}J7mB!h#Ac8K-sgpKRCegdeCB;$Li>9ESJ~S<v;P}rubjq^4FqJT?_>OakBB}8BBx(vZuy0RqjmJLVdmIO*9|TQ>NW4nx{p6`f*GD_8*>K=~NJc~b^I|oK^8y1?O!Voq)2h+S6&>r!V&zq{)U660?FyzsW)NRM$UGUu49U%dAu5<t2#^*^Xk7}Z1y`A9@cXQbe;Eo>;wQl9Z-j6Pn#$}NZ9SnDvn|swx%#)A$uKT}a3{<}E`wEZ;!5mvYx=U31h{ahQKH8V!NyG$+xcZ?lZ!~{&xEmK_de&Dk>^ts{t1b}{}(8=Q?YrP0xk2UY_@8zQQ6jG#Ih-O&A`Iv$}h|%A2Kqe6}S!^a>xF-GHEQaaq=#7`(W-75ixFXhhLNmtJjeaXE$Jph?%FSIMChnOTpFxxoJj!A4!_`kU3P!_THFnj_bp(+)a-$0G35F22%4!Ob&Sb46p}mx}ubJ#&)HqIbW0of!G`9R0Ack3NE|bNOjGP@a#4ols*j`nH&N3$VF7@G~SH{93LJ8*hS-@dCH{n;BG_7Yh=Zb_qWtAUc!@4;!ob|sRcMD-n-0#ds7oF{HiaAot@$){>9bqx2PaW)t1QgB6GTGnr?(PRD7%*iE~#?g5q<-@BX4ao3*Arp{A`cBMNn+2!m;67DNS9IM(+Gki;cTi1@iPQR?RPORh}8{~4<-l5dra*eMyVL%Nya7y{EVDEzqqDzKasAwY8q!vRM}$9JT8a3AvasL^`aNGX#{DU}h16w)ya0|Gt)Hvu&P94QGpEbgYG>zhu}t~JCV?&13BL6*WfK&K5)^{LibR6;X4rX5k~tM9$0+LkJf9CN&}o;6{LqO*HRsS-oRDWPy@$NN<&zFJqQDHi!i^vxe~_YwZwnrPmW;Y7(aCz|r?MV7LP^3o-wo=I0m8#*$6ctcU69b2#$<=(<Zn8Tq{H+s}6_6_Bnr!goZI}N3ZI3wcfrW{?hUR}T^VeA3524)CM1fJkQV!;(Qh(KMe9#f1*+(af6rhcEjkDZ&bd`pSQlt?q+W`uRRkdPjIAgQRvkH<rEF8sPFYb$Ous^l^!&ex7a7yh8dWFmy3RvDecPqD;QG#bjQ&HDI~NRX@**2l5H()2MU<qQcEP4tm=n>Rr-<g0|F(?B*SY|lcfN?H7CQ1uhsknGp6s>o_l(`DjPOap&;h{SPBraV(qTZ$V`Di)#9BUPqU(T7o#q0td5%_+zkkvHC%vuXJiE{9wf3QLh)ZHk^6O^IBasxmaI*9Q(O4Wwc2Ms2LPc}iu}noDNw8TX^|u9SmjVJeY`$x=iy;;$>ZEkj31E~?4uDmfvEaO0(Q7G*9WQ6#4vi5}s(i-Ps6EVZ#NXVh@LXDoGT6gSuEpGR0Nvv`qOJ~bn?J@rnM&CJrsWUgDJHw1Yq>J3Y+lhtUQ46UAXrgbx1OJ`O#7i%>bEY<Kk$>~q6zFK|Mm7|yn%`hEB*Qo!o5o*<GBod<#+n>u2tvQ;b<BA9oeYpl0P@-RWQpdY+qWz1IM?9TOyH{&grwUqThDmpXY7Rpb+_^v%BK`dwWlWqE>8_kitwofqyo@BkWQIlkY3!>fV?M)HJ7kMoKz@nH%C#KjMsvgT*SJ?@IHb)(>N1T`g!G{9!%kM51h<G+W@hy;g!a&wys3@<W1>n%NVt1UWv>cbAs)uH<nkoun_OmED<UHO7p13|Tr7=*qTNvZAyEj`%1gv!)`cA-k|}Bx4JRaTNLmSJqQ<#p?`b1xrikH42gJ4_=$=ZSnKC}BaW^gtxzu)+GwV+=i>y4Hp02zk!!{-kH|V9FH7n~Jg`{lMP^RYLJ%}ppjQq_e#By3_a+^b(aa>4)jO(4kl~t5mn-QnPDODe{5h=YUOKCnWi$f;o%w3CV$Rm~VlpbT{WJMK6923u!R#S>PbxQSq{XLG<rprK4Uu90>31?0;<NxwX&1c5JQP|xTVR^#ELPVzIv?dh$%kZ?^bpa6&1T>|v(i8>?#8Hrd1PMbOR>lG1R+t16AXq>F0|O*Lz=Q}8h6xOqVDQif3UuHC8~_NQf(jnA0tOG%r26gjBA*)l&q;|cBoPfXTnS$TX)jE%ynQT>Dxwm}>F1dRu`)#^2Sr4e^rnQPS<+g@fenvmVe<Isjd3eNH9;$<V#bd$$CT96s+L|xwrSMN7-eN9IMEBEJ_M<9$L3DWu!Ox=4x>}4(w9c@%j9C}ghGkk<rD|>xLHwu%i|grS+nBC+SJ5C%4$Z>6OE@{>&Qp6nHLuQbmM4?FX`)1JaH6Ng@<AqBb`;3VZE9dd)ngb{NLMABrz$~iN=hK#MfVzSMW5nBBj{8bh=HFA`*-#aXwO<uars*V=R<%od1#!gDSG3pidH}zM>Vc#eC}U<x-z&mA9%)BPQ7>CJp7}i)31-PRai@y0S3z;fMr@m8jH=4h~O205e7b3>1l?V4BFHoY@|9V~rGu%w)ru7)C@~5>n%c01Q9?0KpK21p<Nqm3bSJq-!B9mz1ixFzE-_tv%t7GHt)j>?q#{w41Con6rg9HWL#nEBwEkV44`PY85Y!&Gc-jrN*nmR)sJ;=2reE2IRNG8r<Aa+D>k@T8Zmev_S8(F65+Qx2c7!?;UOFvlq4YqAkEzuCk7B7tu8g1S%y*f@`rsFPtG+NS7<F7OQOD3RC=BR%Dk5H5zJ{+$O_l2RpI;`J7=nMw6@Tv?(4|pcS>j*Ym}w9W9aal**f!v$PsjUfCHp`@c1WI<blZD`12$&F~41vYT6D@p?py(nh&YOu?lKD*zzgszE;qYtWN6+Z2@dOzh<!Rhyz1-?y-}$$J$ceo>qoX!_Z~X~0G%E}(hNUVzdu$0&7M`4axgDTzGr+pk$C#Ta6hxOKDro<1%v8fDJfj*zrzpk>5Uhb)GqBoH6lp{zpbBoF>_H)xjva|tF-AzwIH++6X49MrP{^~b**S$pq+hpeKHHnPkwocqwRV{BRfmT5`yxmMx%p5r!dsx&H+Iguq$o5oa+WqO+3OX*7O?aPfMU~7oO+pWO&o#E8N#wIz?5uaRsZ~hN!!-~|mbNRfs#{uU0`<o4c8_B7v0X;7li@&Z`ZSLpPZ>(t&ZpvNZ_6ZQm3J)IOr-M{7Et@*eA(9vQVh5KgO}n<XBoxh;#eaBQQVnoZxbdU|Pz^|@b~RIymzm3FS_yp=#&gC0tUo(Ex~oy+gyOug4?;4Vq8Fon7yu|sIO_X@v6N7#1ayI1<Dnv%(Z<+O3ed`6pYyqm8;t9DJ)t88GQq^(;_UjHHnvCwfNoKyy<pH}G)iP{afuL1$y9Xl`i4=WP9|B&O0R_$8W_dlT;alH9Cf;@D3a}=mH{B~S~8n%s@>DzRTOsW$TsPjsZ`7~|D7d5UrEWE%|W2tSD}@%HIBqqt6e(xis&)^huOEcZwJzyQ;dWIB%baif=fRdghKv$8Kf)Uw2h)^#Wde>bN?&7Vcme%i7H+==Vz{m4()?{;0kvbRMUufYJ}YwFox}<3G?XgZml<1A0KU5MoRWVY!jdme`odNKYO#;J?mKosVfH+d5)s(@Yo%NQ;}vFc|?QGJ$XET)POV9>FAIkEkDOY1jKeXpcvS_1IPsLKU-1U;T;pZmX&2~dwCX<sXOuMSN^6INdP`G2&*8X+gj6CG^81^F<E1_DB%s#h^ATng#v3@+!YWeubV7m-=@@2P>Is`Yny4vNYcW=^&U(lC&8yIkSY`t$=5MoM$3-C1b`YuC4z*bj*WTs+YIX{$REZOqRgPs$J|@U(xp+EkOOe2y2_VymydEEJsUGlzD!H+=Q;<58j@coqan~VPNSLp3Cq&5(6M~d!B%>7vyF)zU@<BFm7wK|ji`}L7F>p$BwkKr#N>jks)`d9h49&GW*WPqk<?+h<7D@;z}r08bUDbSt?P-TrbLB#o+e8b_#*t#z@Fp+^i^ZWVsvKYI~}7M_`5u(uoSwuLcpLLbWdX0`ZcdS2hsHBe4EW`vgFSR=Y|lS;6LIYQuHcw4^NO<(`X;dUFNF7bjOc_G*&4;{*>td<*Myq>(3Or7KgNB(m`(b{;Z9oIH;I}5Z^&J`K^mhrB5W+=no`ag(a*2Gu*t9i`$i^-fqK8;)YomoAm_!S4<>=YSwPgI+ZJVTJ?4+FQQcm4QP|P;T#Zn`(=ed=keT)B0+igcDBH~MOyrUmlasT6~-jKlG|f2{3^=+r!f-yZb=YNYamwQZ&WP5SnEe-VyO;HZ>~Ih>cEC+tmI}F^v1|qY{Mas#_!7!k5@xhXB=R>!lOD6dQ3ruow}|%8<Hh}>{V#Bd9c>VUlQCM%?5b!aX|beYWd~^ihQH^fqL2C*|!3x`3r!SfY+nzrnxf?*=-Dk%!M59X>e}lx{f<ajgqbFr@8t{yV59fo3a{?rNAd)Ey3a8N4kd9&^J0O0*k!UNfxn~qQVJ0C5&++A|IFrU|TKajk^8}L7->vh~M!e)~~U`sWsT7`L(o=R>z@3hY(O#?LnR8n=EnAH|{@dwE!dKpfnDXOGX=*eE4(8JJ>X_4=WA>bX@~8{IQ`JgRyRmY?tRc3MfBsrA~pZ-ptomn85wX?M3-GZ;YH%!Xlbq&o>zbq10*0c+7g+0&k3k3sQoc(ArDKwRGcHV#}e7uLZ4+cgYSr9m%ygDl?zP0theVNU6L%6kGwy31-_-n#{2}J&Sldv!`6cUxBd3oP@jnwmfvef`O06!RV}FAr}jp<<*$lPOCLb%K_AlmJ$O}pxhHMPuW8ZerR{TEWs%{xoWVD71dr3#TXsL+=!A)mxt^Bwnc;yo7elz_2$OfDenc;`~WWvt`!?diOA(sxr-^VpLkjQVVUxL0Twnerb>sXQhZzd%e;xVYTvF_j8fTdVqBE%dgElnDv++lj}Gn5_WV{&#4~a0&;g<7+RytkqZ5coT8LzZ;e2z&l&M`i6zg8b5xgS+i`7`~)TV~=PP8|7j?VS09HXnyPLpy<PdIdXnxPT$Dcu8l!1Ai8G;=4hjdaSzT>0M`W;BcNgOY=g#vz0tuMu=!RIx0lRDvr(L#)ulM7)f`?~oj@HA`RYTr?D=Nhuk>bTPsO;E*>nQAo{rdr$pBIe9GjeBqMEIbk<jN@8L8Z}t+42)kf71yu??Lxo&K2W{nX+4xFSxk8xl7=zphf@Z15T=gZFr+g0`TrqtIfMVH%3c1T}dA<Jo=lI;-HFeFa-cHH%n$puZ%vFz+^(?<y^-cg$CrICZxq7H!PJ;v?N|iZ2AZKSqozr)yRA<+va7dR{QXH{>>0}|B73PlcUEEosdp)f}w&f@HegZd9d`#R?b>w9{969Hd#tQg@xtCql@tbUip!?u(r$12U2aA?B<rSMKVVG6uD0kmx>MM4xXzY*(q-z|jpfru?vm%cT>w#O_VBD&7w=6E0=$|L_=5|HB!3~aD5dl`i#UDYz%s|f{yM~BJY?i`e#@e@_W_x}-Ka-4GJboerU3$D!w`VJufTc=x)!N)Iy~QbpR8%w|cAd{$L=;j)vR9tb8FUJ=_f33$Wwsv7(u9dg3>-rLh5V{LrRunHPXE5W5zuHI_?`XC4mGH1Q<k&l98e9&nD%k7@@#?;CJMko07|eE#z|vZY<Om2D0zPQ%1(N5_i@*p3ru%{{|jWlCT&I^;h>Pu>}MCX1w0tFLPe`uu5>89d+-qFCc7E?0>GL5%Oq&17N9J->jSjoe;(!`3P~rdi&?<B%oLpynOeZ`?@Jwe0QT!#$aDpdwhrjXPQK(zXwRQwN^8g<L_Q%BUcCVhV03mZGPX2DrkDT6&Dhb<*=@=4tr@=%lM`(rBBi}Cf5WbC2fW0Z7K^NBdB&R8MAskSrbCtl??^NWN^hO$V04Si<12WB+wS~=#6I&c0!b4R5A)**EtWAnxqi=N(sm^v`V{{WP`bQG8V@BUm7u?Q?C4eXPPjhsGr-08N?=n1|2P@WtMHSSYPZ<NVa*Un)As-|crq8PPPFmWJ9g<-L8yTDq_@L~Ex<%4xq~K@&rKq92V?lk^$SG%R7#Ovpc%K-d*e>`H|;;MbZdNUe^j#FqT=rByqnBPn~Su!aDBMGcu8k`+=VSqrx|MqOdeRGrIKmc;tD4Wr07Pb%8OY?qRi_p%)9{6DxU628sL5d#6=PriYM-C-PlRDO8}#Q{>E+A3D>wPI_G6As`q6ZLG#&5XMwl(et?wP)i+j2Mx>jK9%}&JPC>}PWE#txP>y11J_6Dc7Nxv#qCU_G41OT5MB%uu<QWf@d0AVClU9s7pm9zwqQS_keE4Bv!`Y8cm))vO>8`_jJ9@~@-lk!XUM4s$1U`?yiAHZ}H0|bF2=zQ_Az3m%A;*&)gr^Z2!W{S?VWdT{=^Q`5yvq@i?U4Z<vP37CQ&u#Yv~5G7q_qfd!%l7mlvR$sxNYRz$slqB(oJ$c=FkkOF*ZhF?Y{>hkbt4Y+SPh_noEX$zk<U`z$4{jUZzlWW%ARaM3wyCzklzFU3bJ&Bt<4C+@QeTe=$8{D#VrCY6p)o%?1qlu__S-H3siA!H9O4G(s=h7C8;#ciz35fZ!JcN;5s{j^sl%H&C0H_IjmwYkIe^WcqW7R9gN)PUAA$9|nI1#5OjMXd?K<HKccayww;;?}dH+SKsE-ToWS-ph3+MOjtI`s?P*j!7;X<3E#Q~P(b%oQ$Ls|-@F9WPW8ZMm7d)!Q2qe%X6B~?ss4b=UkTO%c8f6|6^Ir%slAjDhW7joN@^7V&-<VkK-_D(**{FWTTjW%tT~&9;8vqCRbNFXC$Czxb1FkM#+~%Yc&mx<O;9`o%XMe2CUrb{URkIH&kI^F^1tFJWhteuH>L5iO#bIZeUjf#o&`+1Fu8Djc{nP_?GKDSs8>dDo0$52+FxdrcJsGoxNEBG-9rerRWT?P1eFN)av+#dj&)ZfaJ4fG{D7FrCypEX=2Wu~3H|+pT}FlYKNPUiD_-6yxvj}lF<p3pXA&jEBGF2-*R1^UsN=)J6GtkN*&=P#$1$h)5_DAx<=kUi%}~txbNgaqR~T*O@H9)MaQO$mS@uupH&lkZjS(ql!xTaE!GeqbC&}CvI}<N*fGAr{p0*J?DGh0#65o(94BDPU*n+Q%pK1=(use+dCvQfX$Rp^i9@yyJIKHl8z|wG|5DRfd$*4n0V*tLh>Z~SAgw7obF<Up+;#z%uTy<>O&dAn@tMGYoL{G2A-~Nyyu-QzWmLyD~!l$4EWNz-n6$2iOUE17KZmEkNybu{y*2vs#*-M9-!w!*m<J9AdiXy!JCmKC+hqT(59ZgJ_OT}Z!NzEPPpqbZ){%qP+wC&Va5}MSIV<e6gH%2;{G`gwwQGFtV_d5%cu9V^JOpu~;x_Xus`2t6*726uQY->^rntXQJp>P;eCe3d456y)>z$F<c(BxtlfuFX81fcfB?#nP{NGA2eEpc7it1R+N7Ous|d*t6S5RruxcbQcX{MM>~2XIe-=g7dha1d)f3KVZ8xtE%od(?0VVM<%WTvJYINnzSq?UgwzT1(wnQrR5S2DhVPRq*C-BI3XkU=SMG!6LlYg;~MsAU^}p!ub#>@yiqIZxhGUrTP+S$bVfdR-qy&8;juMrTWOQ3m$5v`tfG>`*dSzci<%)r-bVdjwkFm16urKVTVy>-ukF_OPB}@{boiy5_AoQjFOb@V?d3g9GR&eT`8>QVwZh8igrx^=3o&Ll#i8sF)|gctN{!daFpYnIZ?Y&Ql5UT^;I>`aOgd;{F~8Wd9SV;o=TJbH9yW)hDX^!20`-;&7a!-v08xoC2gVyD4Q<e6}`W?b;{op&wB28M_-QxeUt<Qi-8xu716Zt+4on~xD7+{fk!7>9uk5ujhd9Lw!+*U%h$>lwVcP$*I6Y4Wf0%x@@dpsoh<q~EhK59Hk%Mi7ak~soTiTxs<2*T1()(DI}HtVzD^UsY+W_6%)Hx9g?)zRch|z3yY<nEIbo&9`-u^1V&YV5b#l!h{^)e0_=Og;O!UohB~v{W*+!bM3GpTV=gJr7tsBrrzMee<GAAqEs(CWKLaXAg1CG&kuumi~`*h61LNyKg?-0ax{Y?`|!RZj(Y7MOiRhv7$C&Zm=0kx#&wc|t8c*?>G`v2Mr1CB%F=|^c!L6@H(gPJ&yejdArxlvB@fsPhGp7tNJg=3o-QJCb(rB~)}$Ho}aH+7^Szq^k)G5EDh$BA`bofiyvk4q;WI0uq)-n<O-HiK>Os*UqgZBx9r2*-OJ(K*3tDWC5#qFTk)GXj%MD*}R`dy2l%Y2ZK0)r2J=P|hApvlLLn%E0vuorV*nGwz4!`AXMON8QmeX~nF(6cLU1fLZdg73Dr1@hm2RLw!gWcU~fMmTu9+;-1dXD2TnGAHpBqhe=vRp66Rv$({IUZC3#ldjm=}kv28}X^h%D-KGB{edxd34r~u@2k6-l)_P^HyNVC=fV?YkiHXkL-8-d>j7>>MU4zE||4aX`1eOCM12F@PdfYt1ROuY1<KB)U-r3HlWH9nlD4kN~R=KMSl8LBJ7!QOy1-2{-ATqJ{xGsc*)Q}J=q=F<c2N)erRR2{jGjXhH9Wb1!R?Ef)<Z9J=1t@SB)2pUP`sflEqhjo)SyWVHv`a>HshhD9Z=^;R$-=R&CRi2WGF&8iNIVcIb+=j)4B!ydRiHv?7L6ppKlf^pJ~s4TG*KOa@<6c^7mH|M00mo1N+3Q+K1B%_cyz2){<WOn-*Q7P*|l_Jq+V44V-wAph)^&Qu^4W;Zr2)wxwuuu+eJ_wYef>CkG40{>E6tebWQrDND`5WK;Uj!>k6EX`J>K}Wdc_(Or`90x8r)?Hlk;X4+m3Z5Ls^6gAKY*oodV*sVV{kTK5qlP^3z!!%)lO+zR=w`8zn-gAy{2kB=@)3s-F)^=gl$uMc8_fPlpI<%_TDk{<iH?N@YNT}c!~&`FRG#qdbAT&xQdDm+*b_wHwmM8qxjf#p;WkLz-orkV%N=Psq|ynNoY<I|VUEMbn&Bb|~V(*p#U>_h~6&lA|)lOJRS*fdRi^y#jDw)AT6zvPVzTaw<%@5qmU+3Yyr`&e&AIep(H*4@if#DHL7!hsk7Qg=5Nn*=JBfml>9k*S(68Fed`SyV(4_q&9|R4pv3T2U>01HG3i2vi6lFtrT=5(w}zP=-V`wFmmN0>Xzu6-q`1qINDKB9@R4YnrIbRW5CVQn54*O2vYx?TRiI3)I<-ijT-@)R1bq(kNtDWU~-k9fFlKA#4HFxfV<dI-O3ZE~uN(q1aa#o;t1r`Zx;(0zv_s`T!{N$#^mr#wwr;1@u`82=w`QGE(JOSb!=jK3h4U<$RXo$skae$fcS*FXOR7AdsaoE3?;iO$1yOWMNTJQ57!L2V2;vcDb&I?Zz(XvzCRx_BxPo9l%UToU6-<6ec33O2NUg7#MWQSS^@JX`q-IG7tVlCIPo5RisLT1t<&DDs?E^i5QF6R3iW;BA7%00w!svx)qen#l_X@EoWWCxdQ$mQ!4$n<O*eDKSv6ujI_T(sXQ2Cd=Jv;FiJ`VI)C%zma@N@GLbl7JEG8PCZa{4Q0EJ6RxGsWSiz!gq>37aIFJ}vRNN5i1FkKB!*obkqyf}S4@(isTud3^$2+Gj{6LXFigZdSdoq1bIt<VNL4t<{5fl@?zTQY}@DM=}3iMf1A0Hk+P8p+o{ml;>enMty{*Q|On)x{)ZrtCN4CmJck$P7!bSwZy%H7nAg~kW@wS(N!p{qQ$n|^^1s`-UbG9e>ZPEH8O6(PHS{`y^meRea?c~z7%QRIL1a(;exUe@s7%oAp}dv@)v$<5@WT}ze|jGLpB)cxUW#7LjrnVUX-7#BWwM(&d__BL#%?+y9A_K(aXV@f5Y9N~2N3}t)A=kP^$2`i>?ep3&G4<BDno>WqAc9t9?Z!bGMeXrfRN`q=~Hn)+1`1_gkir?R)FKWrAY7y0)EFlUo?H?gK3spNZv9Px+V%#*Qoi$b_p_r0k?8xqsMd}O=6Xzt}{TzMvi?N|g`reR1c1LIA=E&~zC;O!TFUH4gN~iF>GHA!t=SPez-EEva8~R)+KXCpgcu%tL{h@P>((!EO6V5po()ac)b?G*e7WET5Qcc^jhOcLg@O^(v2o<=%gpAM2A#|40ZQYHXHr`D)o~vaWXi$yL4-ETvm_XY6PoKwUJfZVb>X&tZw!;7k5C4wYwIfdI%-a7gbS$gq>4zDh<@a6RCj<0e`B@czwuv=$7#BW+meB_jG8CiGEi*TZ)0sD$qL4@3&~9vqP&}RjXg#)8CSf3)$){;@2$Tx4oQl9U^sTE=s8$BzSg6*h!`kZ6d^px}Ek)$V4ezIX8t#wMVE#I=Tl!`*!r79_cKkGQbHjvzaX0<>q`$LI+84{Hbku~-gSwC=4(>2%aE9;6FoA$?MhYhlvf(vg7_12zRI^vdnGC_pzT26M{ZCmwoh}{Xj6dVj4f@a0rAPMmhNg4Mjg1W($~NiP-5%!)3zYD&Pv&NHAESCb^<wsmj#J+yLp(S*aAapH>HG$FkNv>(+2K*ka(phIl^BzJSP1Gr$09p!?H0p#jL<(m>PJS#ax8*rBldQxk;UY)e{}1?wET~B{3@Or2sGJqMHQ)|BZN?wvtLzTuhTaCq~0;e$g<0NaB!g+U?&O%6{MqpLV<K~X~~|qWD;E}i`G<^jWkU`F2YR<8=}G8M+FKMt*NS7pw`;+FvtQF@u%VwS&cvIsW=eI#l^+cFQ<d-+Fgv3!k2Qs$3+N-NhTe9&g1X9cGv7(vv)+xBpuUkTrzkZXa<N7RO3K{VX*Nb<FFI{jZ9zk^`6Y^d6i2Nz0i)Zi0#C%Ab?(f*sb~H#;nayztarqL>~XRSTP}!sh@@PO_q^~V{vxksm<oCAXgHkA-jxI;sfo!xv3VLYLeM0^^wjj|G*#c)XVAv?9<qHG+Ky9)?s|tIyGFFiAgdsRSi#Q6xiG-4g&$BMj=j}Krq3uK;mOLfKYhz#W{*|J8>=(uD^=9sP?_0s$z}P3!v-b?1!TK*9F@#=8bWrPOmMxtF0q#M|L`l#b~i_J5j}4rxS5wGcHiKu)uQ)HRXxtiTJuk?CY-k-U38eEzK9haWG}Anp!pN&vtSf&Fvud>^PpPU{N+k&1s@A6ck&kz3U5Bfvz`sfmst(=~h|Yn~SNkjmWN4BdKmgtj%Q~)h2{N_KHEH*uVPe=&09AIW_4khO%6p&=^MKFeZ$Q0vQsNMuIV?DoWbPx}g8wJo|BD+ppr=97c6DQ4sp{-W6^ez=mzA<^Zk=8V8cz*O<f7u)8DcoOv~2FdPgmJ9d9ZS7{oiwTnl!GFGG6gmiFRGSx=c6e^_3Hp?Wo?iQ;L+@`;uzQc-}V>dtMOk+>@+CS<t#+}ps{mJLu^La`+>Ccr@I)85IEm_BgOQ}=Nh>$@tmeJ^MI%eV(f9+5<12^+SjFiI3(cR7Hs%7^`c}@tU{B9Z<#@E#2Y=<x7?AY;Pq!Loc+yU*!Tn3{z$hZIf6MFoga!%RNnL_EWXZv)X5i<CCGS0$=Ek8<9(tmOpS3K96@nV4wCr9~IcKqzuDW5+YOec*#DU6cgpQQhqAI8@#z6trCMsrffA_H;fmeeUXc1KwnjgDf;4Vh(XutDjR&8EU_e|uZDgn)2}Q2vXwJ+j01=MlaLI*VTQP&wbDlAmkW#bU9Zup{*;V~kFnC;g`X9$QK&*&|2V)Y)O2PMu2H-c2<qhs=}VV;||uXZjO%w|DH`m#(>81RR?V2Nz~hK%i7f!DbOC9UB_i2V+FRfq<)Z;iwYZWzbMLRn?-#a9^bz-!jIwiZ9BZRhzS7Z6+h5BcvmPQ8~6+FtrD#!8p`%sHQO1ilxlrqnlvdP02~M>hW%CZ>g$=TryN^s%p#CR;^&FU71bPRN0EeIf_Q@tkaMfHL=I@Em+lo#j2ZOl}+VQFRC3@c^juuH7bnRg_&LD)QW=%@k*j7w43NXsZ*s2FYAPO0mR~LY-}za(_;n8Wv%+GWs4>1D1bA7g)PsjY}vP!t$mghV!m9Kd9(FV9;LGM5`?5zAGnN3gL)UI5ot`JNV1`ogc>jw1d~-mLOX?OMy*uNMV$h$q6d}1hL9;w$gF>wRJ=Z`x+z5Cngjs5V)cQuYOPS5gUtpueCevkv7a~oUPm4KyO{(#p3*sYp?#K86Y{bCB+rfyc8xuy>}+%=Vo3q8w#f+KGBVMFO$B+#h@vOGh|vgTXhM(j{qr_Y_c*D;o?hL>ScqTb?~c1W;^t)VP0=B`-J$<;gaZ+iNI23)+H5w_L#p`xdyhtsl7;XIClBtEW{^DXmp@<f5Vv7I3E`oUFvt^<IcIdq0)LJ@IPr$Yz(jO>Tya7hEDemb7iLi|Fjr+xf^9xTI4lZ}%eYWrIH2fU)d9_<;bcTO8J|f8CS$n-;BZ1SGSE0>17z6102}=I86KQa`a3|$utV<f;fy|+Od9sVAJRFa!*rOG0VCpIB%E8sFq~*H7J*x2Rf}CL3M3%0kY!{iPUT|Rij~P^6i7fML}aQq7R&ZAi6q&@*oy|tqM%?|W<}hf<HJFQNf?kAx82BHAS_H3<9UlBsTm|l1EE@LnW@%>Q(?Hk{u@R~+1)ip<6q2n3e4M~{U>wM2dY^O`et*3@3AOO0DTo7rAsy3D(h*X(ts3QOe2-A5jHiqN}cLO1#%bGUV0<7%BpFiwPIBj3kZUwu0YhX|4mf6LWRZH1Iy)eXR4UuBBLpQ(RR%fFV@o3Km4k5wNoDn-8xK89G%K{^H9>)s${x-s&$5}e?iQpi|*md*+cm|_4%jHqCQd<2jzN7x~oi$O^hoxH@ZW0qT^|b(NleJOqFuMjs=``gRvKE***ppgOC*o5vi7Isv=i)X`9MY@s5AB_q?C-bktXH#h`|LQ6{I>sN_~E#u_02007f40303^2}A;UKpuy2KKW!K%2J6=MAR@f7?uJ`h-0il#sC5XGC&{@CI|qT;`5-~*L9Y5#E5HW(5Xd(Uh`3ozULa-`8*3@5J^V~4Sl(yf(Nl{qH+#rV3@KW2?0#F9r;7o*dO?*Q3fQxt^u&!!bWZ58*d6Hf_vy|pTV-ZHEdfN-xN^j6$FJiQL?aL5GYW9NB&vJGb4E73+W8|-Li{uisVLaFnr;9naT$vLJ@BgD11GJ_l~F&|05NPLnkn#`JF_IqUivV92|ml81Xbk?V%IK2WkQ%36%>PvyJ=0wLmTXQINE8Z23)3F2oI#E=&VUSIPXH2L<Yt4?mMw)Wl=1zi&`GoH7i3I5Vp(B<km${1G46B`+8G2M|PGD(Y7u{P}bn$@PMr!fWzd+i#oxQxyyZx+uY{o@$QTlcQknwz}9hA{f1)B-rxMXzULXq(eQn0oFz@Bh8^0I&lf7W4n&m7e>XHl0E^|9NG(Yp>s=hut*>{<fraD*HwsdZQw(C9xA{jLC{0`MaR?s5;h6J1yh++!h*?vEU5~nSD2CsAWY+th;$BNi`G>`@j=6vaPN#oj?ux4&2fu$wfc3N<I{7Is(_@1f$yQV|Gzm#E6TZgg+Phy&NHK%vTuxr)qpi`&TG!8+)&fA4teOH$Eu*Lklc3({{d``sEHZFinMRGP5lc>L36vNfGG}+?*2qK+kWP7*vCWeuc)b{Qam|<J(?T-zy_SPu3UwG(zn1pE4oGp^y}nP=F4ZXuY#DfY-#{lLghwKdsG7^MCl|1C6FQ0RZY>06GM~&QVyf3%KjmN@6XQdn-|rGBbuT>gXRQoJKGV)08#|_xBW@&M{e$xwvxm${XXdZ0B!gs+?1{#+e2IzR)Qj>0@LVl-yWbL>0J{?260iA-av)VV-bywF~i6Ah2u)4YwL5&i}YvyTw)`Gk2(cm6H^rujdo>^EnM5o5U_$E+}hO)Ud7^=T^XGT>*HA^8=1tjX7I*AodOO^ot;!Jaykxctl<I=$Ge<+2f*a&iUTkMN0|BAK^(`ST{LKUA2pKNql&>sT+Y@}NibR_elZ^Hbq7v5*W@BK8~vd}8U%e4o*z;Rmf>?Xy2XqRpgRkX4|hgF!wu^XOTV)3#L9Ct3SL%L0B#by_^TCLs5sq-T28Ew48<})zA5L$RSAw^=nMEYBMz}6Q`P_Q)RaZ;v?u8St=qeh5n<k=trM}on0aEcfS+HLfp`RhSTC-u#zE4=iC5eX`8eaF{k5Casav1iZ7i?*wcHnf)J39}O!JT9`kE*vNY~&k*iA8$Q)dxm{Ta)~2~BsHP@74eK;w|B5jWy?$P5(1<p+XkIBH6KbME|kufP0Nkij@x4B!b>eB2Bnd+txK$XwU_`1xd|Q9|&!g=aVo+?K@MLGFYy5wPZF=~+#I(=>E4X{cnNE|P0Fb%6&&9@WaAKp__ZD<SM$0Km3NBH`I)#YUHM-)xKBM*MsSQ}}J$`e#9l4||`$N~T<?PH%NRik%&f#`7T$ozCe&dA#$ynsKXIPp}|oW<?E1(TVgxsyv$7<pqCy#x2mYA*p)(j>17qHsNnQ&LOTt<0O47pUv&gnvK_h4So><{?(!>2T8{Qtm~_eix>6mMBZ{x59OHjXbu)2vp{rFyI9mdM1gTYc4o9NVEcLiMpz85EOb@g{yDggXglbl9jCIbleS5BNVN%q6po9Kkv&)Z;=%KTqz8N~Uw(43JeXhunq2CWrnrw_g%(A+lO}o+od7co`7Z~Pig0temim`s1xue^@QOK?h(B?1oM*=zy9-wes_F6-%|RLfGY*1#CipX>M1>x@^;A($AFd%44r_^X1h3K#YHjgQHMjuY;xV@lF9h_MCWu<as;w78xyaJjT^=A`VG2XzLOqM>PuS%h%4mL(Jw^z&tM7PF!0^b;4|$=7L7WS$Px%`oIVTJKX`5xcRKojA+fhG>5BF2*dn`ZBrw@r*c%efRgGO-x__E)ih@N8Rv|`{ro+qE#K~}c$%pRx-5(k4V#8N6PB|Z3>bEXo%(0G8-;)WDxBS-ryz=C9bTtG8Tnq|s&a=o`pd#DvWz~tvVc(5CA!`>J%qY<6~j^eprPY(CMy5?jZ&99tdMenI{c^k*@6y;;20OTnIa<Z!|Iqrq~7&hd}6}Akw%<Pg4)rDdf+JwhBN_BPEvTZB|Dk*^?^`Y6}t|H-SHx{gTqD{z(hLn`x-<MZ(>qpV%Xd&X|04~oR3n3iIwO$ZWlDXs4HDy5XJh?Y<4O5gkdCa^16ae1zyOSVWYkKLkHG=SE;v9~MULo7D;w{i?f3Llfco1wFYP20RY*7JR%WITlbNWI+hvz%dr8?wUumJu@E4fATSv)0lFVt}>-!`Q()ygy_f$%4LRGt~doi<4u3uHVvU8jfQ;ssMy{@4aaN!qP5tJKQQtaw>1Te404EsC9h4FTWSq*;@3;ewhqUaLXfi`n5JrP(hHFXccrw6zL1o3M*lKuA<Z)&N&e5+hkzsRVfj%~H;;H530RVg1qNM(fEa0fm+yFG=Li$_^Dk?%q3*j>61}XhFVM{K;vYk1EFs_?lA`fe|j$;&!f<^%7)B$L-(#-AQ#EyafsnqEQ&L)l*O9Hi`EUbMyhORU$GS*x7J{7c2Va_sQHx;jH&POz-5%TBlSH_hLymbZ+qgLX`Z+*rDd)7)WdS2cj4fkMS^*>9#{2T`ELAOFQca4Tf@i=Xdw<%z=8kuEtSE$^uld0;yAgvDenI)?tykTy_*cv>IO&m@ys5v4h%0!NNs1>$WEZq$<IwqWne6V2?adGLq0+fN)KKt|{LI14s>T(<hShs>xki8hRQuMH%eGa9=i2-qp)ph_$nasLFHV0V#q$@IK*j_b?@LB?uh`me&?Vk6v4}8yL#!b9DYW#gFAnoaMS5tOBda);@C>W3cn3sw~T$Q@M^K(uB~S$oWyimx&aIk=$yFaDC@za`$ZIRTAaA@Bv!}D%7Re?G+}v7p5dxAW|2zbgtS2AP(6>0^r<tMf796*_d8Lt*j~@5_8W|tB;R^CqZ*t6D(xbYdFBK@1I64UC+yTDp{}3Vv9;e>6{#6BKLDt|9~y<iPO|mgP5%u+t=dUS*=@D@$R8g_^LIQG%IFPV}7@1RXXosiw*pgvIf82v#gCoo$EM8zR^JhNPsaQ_&?mO6CNo0uyTR%WR(4D{A{&3i4%JiR=2ekxSeo|<x)?G!s#H<4n$zWV-r!aocfAVrz%<SrW1>YW$<BPMs9q^LYt7HNMZ4MD{T;aPWK51h(l1Db|d*Ijhy!eBpT|14wEKNeqp7OBwRCRh4#OR>!%4(p1Nyk<nRz=(JsQ`qO+u=o2J6jBFkqI8SBYdT6O?1<mwyO=p9_=5$95K7K3%szjx8<wEPzaSN#OHb?v2u|6&3}IjFTsKvu+?pA-P7ovKjF%jw~L-sWo1j_t*J|9VX%!iteAzDq=?+CMiZ)a!2f4^(OQ6BbhS^yj2_6{*76I+Q96G<&a=rk2;ua?Q?GO!VoMTXwOj<?OU(&4(@>0~0^tZ)B`dOn`9}0xR4QsgclDE3#*-%}sP=wE~vvmD(hiY&}cmH5NeyM3p$S$q|dd5OEP!j#ltGRt1J_xBAn)bt_f@GB%ye>zG0@?D7@)K>jdNmqmtNi;aom`A~~7+!*1H5=y+?47)bi>1JkMFOEl|X(3DD5_I`odpVm&A~Dj}G>glDL%7h>4!T|h$Ekyke|GE~RJ&hNio9YFLX9DM)N93(Lp&K+EtRzPnRLS?;&JYs(1&slAm96`-?(#c!Sk+8Ih-Vpf^OqeVr8spkSLR6)LUbP6TD43CHY}?(l*|r+hdHJE4Z~_8GA6cS<!H(gnO_hZteHU{a$ViEThk1mqjL@vvDmRNHQ`*sXHN`iFeTHe`bLaJ=KA7QB==`T87(Kn>I$9^ZA}+lwpFEshi-sdSNRj%?Rs`JF=#pVB#d&z3>2n;*y5_w21{`raGW6hLZXvBvAEQ?qEyjF9~z+dO9HLE8p1FAlVnQM)6bYb53R9Z%Dbiy>J%a=mT%x6)ng$=ZZ2c;63WRRBN1d3r$%b`ciyFro|QQRu+4LezJ8At(~J|)xD9lRTTfA1hMsp=Rk5l8b`*9=pN+%>ipd5cN~|B^HH|Mk12Igah5X35l+WHFf`bPR$iBl&k5&N-j#d1NMGqO<Sq&pqDxZoIb&J=H#|lDoI<AuXQwNd;eR_$1i0p=Iq_ZtS#GQC4_WSg*+iR0$mAXXn|F4U)D@<!_7009$>vFI_O<cabDiuH0lxL2&Ce#gKb2q-QYz);nL$<1TsJ3NeJ`*-R?K1*`GBI`3Q5-cQ?r3$S+qmSmM@6XlMK60Ai*H}Iw^V)qGNiI8*Vnr43M1cH&*a~g`1PYzXkYNlSwaNgcTW**(}FhD^wBr)`&;&IC?)-8mqQ4bxJ?y*+ZyJ=xC>IkgGbTIQQJy*>w`Dh+{lZMNeUxuM%%dqgwTUN(DK+8Rzloi7H-?^nyJ08X$=0pbPDFmsGn{S@nvex*1Z`^^vNRI>%J+fwCvbkezDEdG`FE@WsO}JM$%0G-Hi|v+Euo_d!w!V3;IBa;Iz{(pb(6I>rk8KH=~#SKgG2x?cLMh7fN9!R2_#Z`!ptrslSXc3FHTc-Mdmu@xMZ7h^gA^3qV67FPkyX+))H_EJi*S4j$U%t1wIZikoX%lu42+?+?YE@Zj=w_j;RN7}y@1q3bs7^4H=h>B1sM{}dv6st@-DYS>UFa6iV{%CI@P&aViI-snFir@(%ag-en`CJV=A9gBd9#F+`Nz$3eV<K<?6(+>UV6^<YhMZb(ymvHvNuEWR)0Ci$0|BmR5Le0fM4d5om`98=kMe(NMxf^+gCt?YB>?7<gQtTz8ds#dBm<s>7XQy^?3Q>1<#@OhAI>Rph@$8E0L9qnhMsBBpunsUK>Kv{3PcXmPGc{Tt&9P$S9%D;X2cu%0Si)rK@6Z#+t$$s**UaP0lgBX1;HCx_Ukz{+P48-tvia{&SRVnT(J-**|ymbr}}fEU<+lXOYLY3BVXo*If0Y4dw>Mq4W~yUZr<ZUM-ghJ(Ji@G6QX6kTbweeV=F5-9~5Y0d&p*{xECl@!;%pFqL_rvBwc>amqaz6qdP)vNB(_Hif0wj@w(x4foQCyzV2po1z2;g(n0&Cs#t(V^rY>JH=fTqGU~iz5k{pwQbgSMF~44=jJVc0q{vD(bQi6Qx=IPLQ7mZ}L@`@h=q5;a9U2i3(L7}kLd1sCg(fBg4ZCUBgN>Ch*-ec?6@s{ZP|b*y38<j#A71t(_8hraU@4}WfTKp!w~%kK=Y;3Y@0=k|WA^D~9`KA1LFq$syfb1p2)IA;5He31F!t<KKp+7^YgDbCkkE`UBZTe>l9=iQ&682H;6Y*ZNpaVzXw28Y!1S&9#mq*WV8Kn-pl{Qf_jDme+{f16Ru>Q>V*h4c<{B6iAwVDr!)(YMP5`8L^~#adN9Q(^AmbIY03aE2CP~(Gii67Ns3JAnSx!blW1V~fMz_tzQN_V;T{Qv<AUw{#k+50Nf1?JTS&zi*cA*J0Ny2~Al|bMRZ3d(WY!zj#Ht%ZdC(0P4`72~3rMogt8E(hHGiJEE+X)*Z=ZIAY1O<H!!`uC5BigzoJFPzj4OIQLH2n&*sgxL_a2v}g|I>)xX9^SyYv(P2;<M=1^&s<Wn+_#hXQj)a00C$u@@y^0$P(VSBmxn^+5&rqd#I3#p6no{iTQN(l~!k?+1m=dBQcbG)kt86c)QahGatlrWAh0AQ0Osi6yVo1{47)=DI@`43Na5m;o(D$#;IXWIQ7lS&v$5ro@XX=!Injne@A!EZtxnhyEz$GCvxGobeh-^f{=w+tu4@xXb00Y`wU%ET~$s=AZ0i!jKCZU1-a3a^4>ph!a31vB{JbcZm6T&oUtNC`X)zpKJTQcW!+I#$Nh`T_NvF*bI{j+72L@8B7l-4TCj?!<~e3O(MXR96*MiGo9q6av6*4Sw)AL(JhGo0I>XM$)Y?Xng{Z$_UA+_9U^5C^rH@b1MKr%bYs9I;FQi)4l!47AWCQWOkbRBM(js05Z_ix*<>h*_72)Tj-tDu9#><tVBMjn$Rd%h2#_5ZQzk$#x2Y<B3u8;~P7VERpRHflkI$JR%Dx?Zhu>=s&`~~tlR2>oHnyjr<v>8Q!cj<sYz692Ha%QWdjt<P-RAlI!Eo&qSQ(|)2xk@-GlfHNwlx5M2*>|vLn>11=zg!!b%3Qx%;HA`C*=tLfnx0kZMPDpqq`c;>l8@3L(J~1jcL-_EuLRpB6Er>Ar^9*L04U>Kl@0@ko_qg?h2W|{BZX3&4D!@%iw9VSIS(DLVjWOIA$Pu4c%moO<$*MAuyJfKIW|=m#-ymW_QbI&HKJ-eFOML|Q~`L|dq8&H6lWEr%8*c2zm=NEl2<1it_o8qt72KO$z?$DL9Rk7dMQj^mSw>p!+dae^i#Za5)}|(tZv8p0=_qIinxi|QG`)GB;*U9m+egoTorcp6F|hC5D0P!3E^xy><In6a+tQglaT$@P(|wPlI(VpXN1JW8#07`7GRW6>mFsmz(Qwfi?JJgN1-e>GdD`{SLDTJRu0-i!_u=RCl764o@|Z)@<cl2m(*JI6jn3n-yOu97+$^&v2|bODGCkhNpM81Wc#86OXO&~dNC<6wpJKLhVZ<w*8Na<-A6<f5tgOI#f4@8C+zq$1t<<3CJY9OG<Bhz7`iPD#k%@b`+~FDzg&>e5I@}|iSNl~xcsv)zM-~+ervm-N(;Bt=>`orlr%CYhz!0FM%2OAmT(mIM8xb<6)j-;K`<2Y=;BZMC!|F)Vy}Y=JD&K+<4M&#lD!Gh{YM}@?^O>MA}#R+HCmVeU-S)x{9^KkTzum!<Xmx&yzD=>rvr{!N*#rw3Tq-;|Ig-+&pc8*EO)K+VV2}Z;rk>Zm#eJ)SQIBvVH50d!fJFojc){(i1vOF-BMD!#w3Ysj9s+zizXCwO#Gn<iWV2VP2mK6g<%%{KVvlSuv4d3@62A@LQpiCd5KkeQYa1>f?J2ul6|Dk8PMI(m`#T|3{7=eFkkr15NFVqqfxP~xziQbEz#LX)`$Th$nc#oA-q4<J1Y!zA$EYB6wFiR&xg$3@*ti}(mj;FDM+1&Q&(-{QpVJF>|~(!{M%=|n;yg=;mKiIJ!AF&2r{V+ipr9=7r`x!jSGSOA8VJTk{ph7s$;<nT@Cmvf4$EQcdFbi^0(BS5<b8<clM>wxrJWyya$M8j@k~a;<0Yq^vb;p(6$(Jr5O_34YpYb-VD7OOD#W7eLju&%~84>&~$Zypoy9y9){;^GT4yw8^oFk?U9h=i*PwafdB{e*5beH%7`T2tvKIGB2-~esox}#B}WzxrFJJW=EUZMLU7yQd8Ma+E;}f$wx$0=TUAgBC|{roZu`cq&ZBbx_qH)Upo%aX#vS0SI!UnAKN&wNO>u}>x+TtS@cCIh{VqeBLSwnzOzQZtr4$~y9+6uCCafkoiD1nu^BKNrrJ-6E%D%GAk8iSZPar3`fLqQd8!qiktam%FOjs`ZMV<;=<kvxm-@FGa91FLW-F=2w?ErSO4e+6p++L6Z*+>g9JdkvBbPa2<(90X34E4R><)LlR1a$Ngn2}7@d|A?woZQS~3%e_NG&Fzxh2Mu4Lsv_QvU6>fpp_`je>l`J3iSfD-$eyzOJiIzR{!F@s<!?%iT0I*XT!GS%6o<0<rXX;GYdRd$5lS^_SdB*&2G)`qxVC&i`DOT)w!StVCi$vN+dQ5FB?S{AxXsL{_%=26c9*&oojDmKWK}#@Hztn-s0c$1;h<wS;59B?iTxQFAvD4Wgw?Wa%4p2vsU=dtNg2mKb8Y+c~4F#kgW_rwI(+C8mM3cFC`g1P2)L!<0*w8D&Ttxf766A95+&ruDFRK67ilq6G@VBB29=4;Ri9AW%$~1$xlL)&r(S@sw-DXiDC=pCbZgZ<$G$vJd1CQ6(JPKA(JvP#`mr=6+kPCsfl1EMN6orzaPc_y%;Mnt1t9p&_=qF1clu7BPG&rqER;HtMCgXNLgtEmeV;dDD|EST|W#F;HPQ+609T<Fl*#_#hQsPVDSR^2IWk5{;r?d2-7iAjxR70h1RL~A;OywDQt-8PHR%}k;p9Z$Z(oR9vOhuk^A_n{~ED&*=L|hF=wILHK|B2gGRtQ>c9FWdAZte)!mcwhITeL^n2zB2Q3`!z5%c?QSAp)p3a2?jaNZ3tT6@<fYUSB63P~?U`W<?-C$nTpsvy^vrlELf!(zqV^{U_W-Cy`>kB)!z)U@q@8$}bMHlgiwIfFPABnP6a$=m)dPq`K1R=j0LqF1D*~VJp+CA~fn@moq)hwoTewPf)O|t^Ot6&Yg%;C%g18YEGBrDO#ntyIWIOF$#77$m`;a+V4dZy07DbC}^6T={1<MPAkc=;8JU>rMi{Qt`RT4^eI@?Ps+$zf)d#1JEC;wZCMRGdn~mdxvuS5Y=Rz)1&inwaRQMjib1t(gU?MW`8tb`?Xc3JT>HXLj6j>vt(Lal$zOGNOf0=<lTkA+;};A-#jD3<uB_mgU3Dq0~EjQas}h@}=2jddYlZYB$al&OfWK_jeq!b^L#Ebetx~7{3h5347@#{$FCG#WjtJFXYx)a&xl4nDCms4O|xO*)Rm1CApL^M@iO&dm^DhdgqZ=N3t9wdO*9awE@a~e?kfV1*{fSR(!IYiaTDz0g<zL$<bR384SmbjR9m6E__O#G|nPA=zA|5VQWYdZR9*26<siU;f)M6kk$yTR(T5GuEVoda>X+c&}~r%XCWW8hwdr;g`=Lxt<QN#9c601QvdU6+Q^AUQy?~v1H3wMstcUhno%JfNimgJJ<1sM62mu`s2naeV9{8Hip$59T?5v}c)}m-g5pVkh;}2iJ0EP!4I$qXEUws@gc?%PrL*2Eg%(&ydX^%}F|qxIY``2RF*kGr;BBIvUcTw(u?Ofn@auMUrBrz65vS{F=B4jh?KyzV4k?rLWMeZ$d&O7klbj3turPDC8jaxB7{W=G3icryyX64^#Mw?-1xvWbC+O}9jd2F9$5{USRIIuDZ%QKz@S}9ZEkrwXIHV6h=S;FFc6vX%k`>lJI)uqE4_yi5l0MRHV~5@V6x`HxWgiH`Abd~05_aFJmvvQw=UwbZh?Z3itM{>XuZLa=R(&Ww3<J)dE1R>vXhVxHj{Of~6Zj^RfHT_ZxLbqKohJFJ8%Xs^ja3(kXK8pdk3X%F=~k;<Z99r4O^w*rN_BqKK(S;Wxv~hC8+XT2pRntpn{6M?xx&-f*6e&k&uIK(6`n=}!Q2=UJq=Z~p{lIgD`VHpVuNksS8%Nw(A(=+7MbKU(R&*>rIK{yx)^r(@rN*JiV2dIA_z!>er+|EMUpyn9{jsVCaGk!FcJ_wJt>YooPSV8N!uC>6Oa3yxan%ZfmJ`bv59}nL8$0nJka6rtBPF{5WH&laUvuVCahvhLh^B<7d;?3l0ltK6UQsI)(4d+B@*jBnZCv}!cb!0zW;b2bL)FLs{*uaRk2I+J8c)_6}O6yEVkoiWQ#?r7a3N7PUw)Kj~hL`uHPfnYa^0JvXF$<^}#w@4*?XG!XzqCGc==&wi9+?Iko@qfa4sXYUUUeGrQ&%BU-N(xClYbNo<RkFF6THr-c#$lCGiGh3tJLnG2k2HNGvEPYEV4AL<z8bQUmr?J5nBW>7}K1sg!IA@Z1LR&C{ZE>Uf^zGMi=L!+?u_B$Ae=gi7n@;u<N`?D_9$SggoZwqh2pUi8<cib3D7~9VlNQwfj(#C1mBTTNw9`m<@80Pnv5OAQIeL|J=mAIBTsT*Ny_+5NzVu@cyB%#EeZZ#eW%^uGFh80HmA-${KI`t=V$mh~kL7Qs9=ZeOfh#*%Ba4Q?W!SU}uMI5>u;?<)~%U_^@ur3Q=aS8r-!YRLYRw!N_E<lxEqS|+-Y(XX|dUenpy9ABYRkGJ=IJsNPpa}uJHPE_t4If~BC`#SBghv<T0Z<~|04P}F8ys+-fdUf~d9gAh`OffC9x~!3IjGaV_MHkrm@%E~nuoT%pnve}^hFWLndCOc`vB-6HRq{NHn#%DjWqU7ntC8*U3&fpIV<8kMEd&lgdc7Nx%2g`XxJuSzcV;Ye0^{Yf<{?TQNw^cp7lMvE}#nqjs3f3!Xr{G%OP%wt*Lzu7|Dbhl#10Uh9_J@0A_CbJ{?#AJ%*yoj8>oXnh?gkTj^svwOgbHqPl+Nin>)$MC5kO#1pvm#o1i1*C&YT9)R9lAJvq&zg`To5n*`BxaAEq|N5UUFcrd2La~QEU64b8`^sq{j2)tYQVBTi6|nA4x0RDisYa2=)v(I)?V>MY)vb(Ot}6FZeTwGTml)V3oc|Dck`I^J*~TE?Br9CY`#Yz%ftY3JB`il_!XCJYLS7-P6W9T5SpFXDWsXupk8L*cx1g(AV6`Mfm*SyhtFKh}5v{PkSXTlkll(*T5RqoJ5RoP=>-C5>bSs~u&@JkmI+?t`*Ez@%$946j{kB9A%C?3|?9R>!UK?KM;UjkCofAb`h$}1{*PJ-))}tHYHGd!oU4=04%M7*~G|Nh($?W2iuk;Y8e3&ez=RmvoGt>wZ=K8V>)t3`_e-zmsgSpZfU0QF!^lY3WH@zVSG(gJ~N(HUKNA-8O=p2Kwsax8l0gW7b1Q8m)PZP+YFrT*bzz#`5?)cfa5<mR<dGHi$j(!qR+OlveXJaZ1zOqrq`i`!3T+p>><-T^13+9VK6($oe6`mR#Kv;yHg46{DXU}KRgb797y4LTlV@)n`;>5ybWr38sU%iBN_+7Psp&Gg+%=FevXUE)@JPl);d@lwqwpR1JwneRjRncNT9u{hL{Yz%WJ+aTF_!y|uB*yr&f*jB=;K%d%Ggc*S>{;wgy=SWa`TqZvLt##+g4h`ckaSeKLzr*wjWf3_6%(9m3p1*rK*~};!ma6yevXG}Pjz_V2r=|f_Jj9}r?S7CzaDsN0%irhnNb)YeB_P7TtwwbGF9|2AZ<o8PO=;B(fj5pPt=ucYR#MV0p*kJs@QO<*3D!dJZjU)BW^NA0VF5i5vyqHUw$}rV>G}38X;g=VljY<YsL(+^uONs5eU8M?6Lm9o9lswTg3&Gu)a!jcfD*uq<DG<!?Bl>ithp)19jm}5$!g$CVgZz3|6PsB~1AJnBecPW$J5C(@9pp3P(VFSUxr@8#tl|t4DVeH$sjli9*={s5=xfl&U7p7^zr5u~oMT<Z=hP?0!f=uz=4D@gF?n-o|_0L7a}cL5bl8r0~S4k~j%Wkl#te^q?UjGTaimha?1WhiyhayE(AdTr%17RtH{sO7e(yvP}&3+?Dnv_gZ1zw`r-ch&$RvOLq%;qaRH8rJaeCd1^h3Ngc6-i02<dFSHYc(x`=(Lx|)pkM{cPWAL~Y{!E;>XvszHm%}N+rGV;z7buq!ht$V!VDM$Ri)FtFkEM^B;ZMM?4Qi{6(z$>N>RLi$70~#A-b@=I494hq?uIO}3{p+X5(XUNAFKR&WEd<>wqY}C56#VmI$Z@_h1!`JAAxp3Sz{QT*@E!4XfdpMe1&pkfyB&K&!{&-Y>b&NByvY^$wd!Jhz|X*gegPVaYSH^&VZHcBNobo8BjNrG*j0_6wwncB7zsxzDIgHzfA)cKBcn4_-ZZMo2XNB=Wf^KVcGSUvUJXZ90L6@7rl5_`7^|3Yh-?HAGWi`O&*H4m`oop3_S8gt4Ng6bd>BqSSy!})T?Z+6^BrRT&Oty;*$Ex_4j7dCpmaQ6>@2#<GbAU$}ANE^u$U?6&9`@kkynUxI<W=)2n#j+>>M>l1B*bbYMuZ&`A-<wkn8&9lM`&R<|bvs{MQ>iM_)tO4}8-+LDS%NR3kih)Y*j!xr^>nXr-LhO^7Y%Z;|9v<;@^M1gxacl~c;hxV77?dx9)^r4Y}?#l<BC<f{gos8nmrFaiZXZ7$OQ$G<hSy{l~=<2M#S_AMELD^m)?ov9kjfKr8Na4~dWi^NSK6Td23bCeBPA1N7nDe+`6u#oP?u<oCM`{M+C<nGXy{x!-sC&1+qobF_$wS?J9SU*j^dtg#6ip=!vxEb1_WSSk`sn>b;oH589m|WTL?R)w#(QQW0qQWTJ2G&#n|DXG-|6~f10$jrM*k{^%RiM;y>o0JUL<6ptZ^*j@mk@s^u+BYe?)SJPwUV@kmi1zWfbyzC4dBBj!ES8iMR0vP<{@ZX6$Xv%(3xSfs?sTTJkd`I>A-I;ND{#doOON;MY(uzw!n0`Lj10nVPRgWTE7H(+Iw4!1nrU;T!lgf+D8nnZ!d_W(CPDGn&1bk42Kv$J`)%s3z>Wv1wT&Pz0Z)af>ab>+X{<upO^INNSk**-tNOfm1J9tquS`QBAKn%pVh{DvC4<XRhN?3Tt?}LkEv&tS0`YKgDO63<az$<x0;cPB9}xe8>TM4;<2%XTd8km{5h|!_d*8g!8P$yCe=;!2>sG^_?1=3xn&KOghM`fAG#4G#rTyo$TI^?}w%yg-rr<w=~xoA@|c2NQG;WjN>C{a#KGPi5bCUTx8Wr`W`khA)^Xa3ENl(P8z#jmoO8BKpx*%FY*BfoP3AlA9y10@4(RMj9m7con?{k^$RLQY%l-P0y*7&ZJPu4(G$6;u9;EDVzkEJN!bW@{TMdvs~uhPI`nl1_RW~GW?v)n5JrH74RQc7N<yprzXpDwkkMzhG5vulK~)g?rTmSPd%`X8%&{AZWnsAB*<z$(@#Z<^8_Z5L=jU*a2Vu#L7%7PGZfAtuPWw6@BSoMPDTb#N6!2RTOf}dNd;IDE%Jl{m%Dh+&faXk!RC8wN3er?@bqv3d&=@38F3ll-z!+7$YYAw9Un0R?qC#VwmL8WChZp5fz5SvH83nF04g7pFj3#3pr=#v=@VU-rw{FU?1HKpc-H8y(&50&D%8Yl8qn2x8vDlm;1_|_o>OscKzK(IzDda<C+L$%^e~Qn0b_V0l$ZExEzKkbeFwuED19XLBY8c24gRb7;o^^B!Lp-;0y45K7aA(wy(3Lw{zz-Lsx2u0Q9*D&}!20GfB_c;rUZ4uXN0ZbV;F32J(=y>gfAoJ`Ym+D3E6;bF1$1I>2;NO3!N9_7O`QJ$UVh-0@hPcV=!fNz@uY1qe10AdJ&5_a6p7<JPiLni(cP|&ebcl9f{t~41Zi9T9RfCll)DZ@G<r6CU!;I&Fd(8-Rs8@Il&Y)kK!LePj!YqYRGYj)Sd-MZybD@f|I=J(BP-B=<{LP4xHq(pB|8m{X>Hm9%VMtP{chNr#O2f<FF4Z?z}D*o16Le?KTKc1+DkpW@>+S=Ry|PL05HM<g<Sw$|Gp#n*vDbGm`1^vKHkAaS`kIskHF|BD}2abqTxfV=GZ_cKH^hb{H2iA0%@f&nHaN19ob$?%cR2c`rEdj?X8T$?Z7fNd^<~k!wqLDd=^B1ebLz7U+ei{Gr<DI?ItxGMjJzEA|L=o-Ijc?(JoCIimvv(d5gzaatdrf2Prd_VBgu^F~BemQO%^pnQ4t_!^d?)0TnYbTv$e?`=+D5)YW%#^~4=K!aKmhT(+K?w^%Gl4-Mor8p+)CEs;y%s0ZrCQzdORkrKK<<yQ0?G#{jW)q;$jXR=aW^{yigBMdwwJalLu1s8J-`}ZG{shEM~h_iM>RIrp<npA9{5s;)DxV_nde=WYAmbM;Ts68K(f7xdSZ>oiJaAk+;oyY=|Lr~3LdKrUhlt1SSKi-P3_yGRwJWfgWMJ-B$)pf>#bsex6N<_@bO!S3StSt%<D%wZ|C-jQ4jD<I2W1z5v0Nr<*3d|5fFzw9w@%OKZ-HK9LU#jj%X%HXM+JuY_aAhPiu6g73#U|Y4#7QG3JF{qtsYIKI5k{E>`Aee#qo!rLYx*dFO<$VZG)S=VAsVe7AK&dHC4OCKz$n<*%#y76T=mv3h)TGi9xcYxfnT5UNz{^4thcOCEs^*=BoBKva5w86Y{n|?l$d<=T25S~oOhO!LUUy5yH34=Iu&3z&bbz?&=BW$<~fS)fQ>n-G-kb-ksmpU8RQa64_mDV342y`*Nw(iyPa13BHUU5SJVs;IFhYa4n)yVxSKrXQeeheTeH)%NszUEIYo+Eu5bvt@<~<K3-K)S#We>r*3gO#Xq(A>oy()xnNPCsy6*c6eIaB?OlDIqRH`Z_jQY`wfXxtWN*^i;KQS&vTou?dgB3)re0bW6_G1+XPV=S08qt}Ku#z@Z?t$_@9Rs&}to&uq^7pl8#Jl1Np6Q%<3Hu=IW618?B5b2F|Nd1*WKWJtk#zj69x`gqc=~g)Wum1~c{jAK#3QiEeoMdrE8~IF71!J<Hmo0X(V}&he70xw>3({OwayNpK+^y16I71oU+Wk$*}UvrC&{%^@{80`vkh&;Da9o2FHhZxH#_X#MhBbCM2h~zhb=+adqAuUsTH&+9A$|JXc{;P-x_mu=k*EjonJAhU8x{TJjxZ{$y6d)UK{q)F_LVT(5BS&aIgH%57l{Y3?!w7dG^RczXsG#<q3QA3WNVsU2*N>y;*`>JSBmtC<a$d_M3B{m=U~MJ0?hr#_8GZv@UUc3iJ&m#2<Sm^4_Rh@*5kq_NZ&apZ$pi9StZA+%Kr4<pxce(VmgD^VX#5Im}|ux25pgauxs^QaBj_0a-V8DiNY9F8BFOS0(X`8&4H5@xTZE22!E{-GmF9<dRxm@kHUCoo#9s5Xies$+Hu7kf2>;CQJW=(Hv6i6BKV}N=0V@$A<6_0*zZu*vz}O%}ESeb`^-8q3r>Ke%U53@SylKK7;&>X3F-1Y9(~`2u~Xt+DJp_u$9~lUv?l33v}#!g!_n^0ZpSE^3rGUomkKiAzlw1qh5~XB&6BZD!uQURMx00Z_3uzy&JU`7?+D+F|uJ8I3-9X^wp7N(W(_uyrSx#eG4U$J2Nz;=a=~a^sDfM`rvH2Xkhp^*nLECc6bdtmP2AlY><JvNKF)yC(L3D1~x3pTBww{i?ZYj4_i?_>I>PzQhy$emOU$(I4UMtG-e!P_WSM(=;?I=NfOZ%U!3TAU9Y1~?aYt*=qJ_QQYr1xbVDvof3~l|1Z7lWSVCT*yVXci4EtH$Vu<kM!O{C5<%YWL{oTsh1iZGfmw{MrFnjES>V;F=F|Ct{XM>DSctb-K@M)8VtZ%vjP)Ti8ESB%qZ*Tqs`GqWS`W2Ig8ZPiZ7_?2iC;Pn(UeMV;ql~)HbSc<k*Yys9PQ}SKjv-B}vva>U=7Vu%g~&$p<WwI1;M-g%(u1H5&IDt9SVxN{1AYy!r|)c%!M>r8Duopdr}2P!detZF(EJ1xtH?Ny3H8!tVu+fLT%nb4GHj41R<A#+l?sk5nqb>C-qdZ816{L>f%U<~wpi0m=0?Yj8XG?8W4ZZ;a@d!L3X2(FC+Lj;=h8f^N)m=B=K#oBNKGfyi`7~ujG<{Py^~k+nP@9p@?2s~uMm)Gp_G0>etyML<brbnkk`N&GZx`#ff`*XAfF4~#RD!`0WsgV)%b&XIHE#PGE<74M^)d3ZqSLbiGcoOtr~EHg?sra9v-h*W8=IDbiCOQ=-zA$=WhLI%9xM@POsLQppUML-`<>oL2&9a9Dj}6lyjz>L5x;Vl!8bu31Yf@&Z9ZW$VRS;b9AnnuyUpqHb1V;|1QJhqeS(^axg|J%Q#1;&cM)omHLKs5CN}!psAv<%L=MGPW{3MjoLfxiybL|lW9`kdW#JX+Hn)!9GA$927``?%P_iky5Tira`6~j=I_7H1u|PSu6z|Ax+ZGjJ(OzVLIXw5o6{tcEhS%D{MDqryifXSwcU|4T|(4&m?+8DSRNl|+VMd4taLK9l*J;R4+xuWhydV-I|~ViL;>T2HWWdUbFU0ipu%UbqDgUuFM~ICm7^r80wSpuA>@wbl?mF*9p(b*vPwMYrOtC7=k0!bEfXWNt!T)F29U9qg~)Yn=)e}qpC<PcS(cp72Z?;DwMH@(#c9ueijI6$ySFm!T|-GrD{il386y9CEHfP2dt)2YHBM!G5StSfj=*Hv74t8GCJ5UXuQ}>TDCN~gJFSjF&RaEhBweaA8O_L1nNMwz5G2f|dW_qkHMnU|WnW+}m~JcJ`)GI&xJS%ghLL5?>d3g}Dw(P^iQ69w2?;D}nUkaFrv{$x(;zDuID}}M`sr<Q4vhU*e;}UEg-3$6{oqe$m*gz{qkN~<QHVf38a8~1Lh+M?o99fYT2|4DooP$UDA%~)(6HY_-Gffsu3xD_I_E4D7N7*lyS)OPF(nL<C@6Svgz!5cgI?H|Bt2cr;i{?)nOc!$azN6oj=*aSeWbqe5mkI6Tn-Lj%2Oa}_+46V1#+0iV#VcisedMBoYN^rlRhFJ@UnB)>S|a0f=$_!hgbYg6jmv#(Yo)}deXg-^WIB~SDV3V`}0X2heJHdsRxVD(}>NC&e6~eEcpqfqVF#YtBjO3i{WUE8YvG-!X>v%c>2B>3k9(k*{84Rq;QdXZ;s;b>PNEUFjQOV0A|jvIMGizej-VS3e^rLv(XfRDC+oNKlp2aXNH$}3Wm?gU93E1R5bYYLJS=+<p4G;Gi8wYi!1v7|CsrcHP%$@kqu~jN+-5HGG=|la32)%YP4o)AR)Y}n<-=WvGCc7t^DvX`bIV!Z|?I>L9gyqey>88!&GIQWrUn>5CsLgB1nR1OE8Yhf9Smmkg@C-<d+4$rQhudV}UUrzIb6j9!0}-eZLUmNs!`y{#a>McYe2deag7O+eC-+t}hT@V_1>0+aC(sh&-s#mv889ZC_aoouZ4l)5{c<G^LLho)XolgzU?=S}2yq1Uz1sGz9jSd0j6_WRmI?GEc`+LxRTKS`q>KP#eWeIr_37QNkIY2LkuWvw9^dgk%jioLmI4FvSSfg5bx}i-qtCDdv79Ws4{{HRszgwEz(HZoloB)-P1oi{5FNvoT36>AV)z{HaQ*Ae-9#qDkfj4yN$2d0Ik}kFXFcO)+>DCs0-V=<ir1VM}kwA4J1Pz#yuCi9#1YV=La!i;*JVW~kvJSHfa@9~t5j;BQ>;JepuNa&!CgJVF*IhQ>8H1p%O)Ox+bB-!7eoLlM%U4|NfgA|Y1d+BFAVsR{B|5QDp|GZGuzaCB;H$@Awk*ff$-bCC|VD&JwCmPG`5XP|!R`_`w=N4-Zi^jtuZ@4e?IMF*93R(vvpxD2m~3}$N5JCQNKL%<40JGa!=T$fA1J_KzDpMp<fzzsk-6^XCxwWJ#1M#G|poQiU>Yw<*i><M%)paFSg5H#Snu$+lV<0I2qda47W)yNLFJkwvUbG>;agVj1BLc&GQkBfeH9;5)|H@*jtHQ>umwhJMoUy?azw1B}aK2tY(QAv6C9wC8jgrlS8E;6QjEC$lUT1yU4u?fgFV}1I;VhB>Dc`i_0Fwuq#eo^900ZwUNbTU9=h+xlHw5lc`AP`vLDTgbeCy|g8@f4uF5&;8LZthk@`J4`%h)W4lJoI)oD<DN+$rMl%S{j7Be$jM-Y3mE|UfTVWu_=Ys`g71L#*#^Z3YKj5e$NdxzNg4EHBa%cvIlg+;kxm7qfH{?uATjx@{imgo^-ai;JN>#I&9V_ijN9m93>aAhSZR$x^X1Z<4}yq+FvA+cz-BVy$(v=u;!75QLP%1*}U@?brDa}XBUDd@K=^U<4;v5jn_AD=$L6ARWgWZF}Y@9_;eeJbj<R`X&q>P_9HF0hQa`Iv->e)FPKU*39OMD*LYK{mlUmgcn65m5#KOnAE`x0#Wmb(Tt&Nz6SG!`#2ArmtRsn(vK>0t)FQ`YgkaffTCWf-@Ri1jMyj{O2ZIQc&kCiq+avb%UXCt{U9Lk;>F+lfJ+^>+#8iBj_2$dISFlGMBfJzENq>06!Rg`vea8|oNxP#CnF>b1(rc5~S2TM|5l4WuHaxO+CI9osVi$*g?rf<jYQ*1KuP%xUeaNPsWW|LaH1v2cu60~Vl~}^wNmQH51<jXUWD5j>uuxk``wYAo`G@m?o3k^?F@nAC9=C1u&7-aj{b6uITRVX`mfZl;<67z_*Tgs)k;HnW=nU-?yEvqZK$1F?ipZ<fE@5IGk1a4X_s_Uvl~%jJe4%UvTvGZTjqe!RBy--ONBXI&4}vWYV35!Ze6(B>6h|9TzfkvE6sa49fNr+)wlc%IC-R<6Os;g$Fekt{5$Q8XsST=KlndHmk%^G%qocrfzYruu7d-Dk%GM(+4QD4V?^F3N6yXvc;no0{zeD1VttAbSt4L=~{v_<OTG181)#~l~23mEltjP?rP>EhdYB)A9^=au7Qza5c5ve5hV-8&H{t~d4>Fl9mT)5zbmjRwEO6|I3w4rxk(jLapmUobhyDw|}BITq9$Fm0MDTL=ymKz)M<S$-5SkCA-pmF7QYd|}GY%n<GzUQA-voOZ6HA3W>I1}tP0!Bwp;Srt7V+(%1EfuBmlvIPuk5Y=s0U~C%DnS`37?gs@u&eg6sw<*H_<D=BV3_xhA`#c&8`?WU^j16FDk|Zor0?wudsMV#P67Rq9?Eh?=&x7KdK`RhHv)vYe&9*%IgQ=0q`O(nP|+C^*FZWMh!uA{?1J7s$Mvj21vSWXlqO@`mkDNkfN>$DnwMRMr-q{)2O!&VMS0E^HjHwYeq2hdwDgu^kG6J{R3ljor*Is^Y7pMc3l2E^xY7Kmu;S$dY6zJ5Poaal`PUl45HuK(L0Wq5E3m>zhm{$)-|2rLd@2#f1I(eAwdBH?o#U4a$Hl?y$;CR202>3*hAE!6UvZMohauT$UdKR~$vJt!(Ru}o8=^dMl<9`cl2)Y-j=jE2sC-9$JEXox88oaCdH4PSN7qeC#wVmK09fQq)13*hF*{SSR@<}XRFeQd5~Vc0AaS?(UX(7f#VXBSXjuQ7r`DDlbv*dEv`<P;s0J>?jxZQ;W2~swMI$ZGylv(dx36J+r8ugb^)hVBWPrLO_8}0xsKNBBFs+d&*?u_zD!KW70TV6|BNmR+$O6-!XDJ{IXbw`kzl=9zwQ-rJu+U}umxnb@PnY`{M|mhEZQ9bH?4cN7N@Qa@ZVOB**0-(j>_bU~>PaYRmlt(Xel6UyUh)oyh)9Tz6g6bkuVPAC8rOZIT~)b0EKG>l8eSNVrO`OMkUGb6Z$NESN4g{XWRm1qT{DoLI5Fdb>xoY|n6@U#Vi07(PxuEZ;c1S-G5q1mX)}xdV~{;}#Q%0i+&}_OH=q!V<Sy0pcL9V?aRxqD&vdv0Koa_IsP?i#LAPqQ2r1#VMu>!eX*(f=k*TMIn_Z&>mAXd5^)|Ldmo4Y0P@`Uje)EEhF05<C`2LaOc4#w7wnADXo|}9b)fDYhJ{xv|ihG%IS*D$y!^_*ktcoYE@PWA0NaeUAK7J>$B#KgQz>5wVvV%-T5dsF_A<TlP_hS`7+5zZS+-4inI_g|E*)tz-@Q;p|s!-}PE|Fvejg+1qEYF#_Dm&3mJ&X(_ndFYfBmeMwFjE2lfy!og0#w<L18P*B-pKkS(hNxJWR&*LP)li-2(R|;h{jNJOo>Sx<!Yo`0;>TW&%nF?;db^^Tx)BajTRmbrnH(~I`4s%lH2aYixHrzVBq{0=lGgQfom`^mm1#r8}EM+7R^pGtmn^6p(tA@_RKFQ2`itd_TC_jpz;tusUfono2vhdd!d((OolkaX3|T!ZltcQQp}_!HwVfuo*#Gnp=E|~6dJaELr(>$L9hofbH-?+?4W3bJg*GyCz2U|nBZKt$O0ADY$`elpCXJKYFn&M2@65IhgNk(#8&HyN@r#p!HC_?6-yyrO|o@o*>eBT0)I6ehw))e#?y5XV5^>wa|_>FD=yS{IErDFjZ6DXrDdY}%vGrsT&9s{H%W;^uCV7)iA+#=&<Ap0Nf;|*sEu#6o^QV?P8Bq5A!M#d0|rfk_<$zUW7+Jq1)g%(xC`4FZB->;f@JqEYAS6}mUzVsiQ`<YhL@Orl|m?F1^y<)d3rvkRk3dpE?iK&>(rmgO>mMlJnWQkXa`t|5Sxt~f?*xN<QR*bc&dQ?{{%6T5vHKohL0|3&FjBtjt<!|+%V7wHoIov3kp$wXzl2{EyBtpPB)<}^;nG-K1?g1I3v@3lN?~bE=ABQ^r!Bxst4LAY@4!}+MC&_Wfj(w1ulW1v<IMw7&jQ&O$y@2<Zps<LpGQn1%)qjk-FBNtVvSp^6*K<W|;;JD}^teOIDU17SOk2Jf>_C0ft7MTu$kV6#>{!kC`6pfkC}R|60j(0JY3CCxB@Yaz<%E=0J3-xg(|1E@lGv#Nit|_Y1QB(a$`P68GugWsqA?%bz6S-pfrpmGq5lll`ncd9-+i#_QhOS;&oF>vut><Y;9bcW_QP5Gcbhk=@IZW~>lqKna^Md7!?(n}fQYSg~b#m-+p(IAWTZVOvL343kRn53G#j_5EbGIJg+~F|9OA+Gz^B`jF?cGPL={f6?ikUn+i;?@|0Gq{xEfDfHDIE3e?&BHGteFbPNi?w*oS<`kq5RVa#`-*BHxO{lLf+`qqEOn#Vl>+l4iX{}a)?o7UD{9f(D1*DYxCuzJMfw)aa>|F6BAUB#u=A@jM^2}>7>jN;FZ!mb0&!29EeOh3Fj`)9AAtTm+P0_#*oMN%!bc;w3>xzTD))jwe^S^+7RvEh=eeSLmiXkf8yN}$YJjOMVcn(Q3GjwryAn*!qa}`JJrWvA2z4Oi6i8h}p)VPq{%mhNR9;V+`e*423NAQQjsQ{#b3|{S?$Q$S|*~TLxKG8nGtEI@ZISsq%X2uI%>A@UD06e)oU-Z*}zjt!?4AtERI?rj?wu5DA2Wzu#ldW;0=tQL(J1%D|O=wRk%XoT9wHC(K@Su<XCfV;)MkI(LOC#e|5F-jL4+CC6&K`j`i#s$$y$|i|DP7t>EGc+Q{Mur5Eww!L_<$JFk0z4X98h!(LZ_+ljuSf<FFE8zh^cMO^iKfRG>^pWwhk)!3&^3BE`0wnF~F8}OrATtabt6z;L>7+l|PT7dsg1v{RRzj(QJnm1mHt2cVzpk<PIksntz88S_JM0Qz*h_hir;ydLJUX*9%ppM)$@yCRYI38{TB#mIhyW8n`n|(?Oi3e4ak4_<rrvJKzg#`c%_cepk@?m4h%}o;e@DY7s(Ww%RA7Nn;Xz8SAG$o$%=`Qa_2b;RxW*dVhglSVR#t{O&H+u{~+e6%f#^+8pg^aDmy%LJPV0L+<2>R&u8c>JK8x%M$6ds!0_bG!uXeAhVP!uY6(FvWIdS?@hPr158Ifr144{9uVSKAyfGxx7+NwP@a?BW(Hf|!$-?)cC7W~m}3URZkt>o9Cub+hY1+ZzlWH$sIbFyZI-|gT`G^UGs7Wv7p1h4c<#=$#&eBn@WIco;T>$fqwt>>bePk?(kSgfKSwk$59QPtVlO+cdnBN&c$sv>o88}8R|eJ4$PF%4@YsKO@MECp!kn9cA_F4b2QtO}%z1%$=@AtOD%3Xdcgt1kIVJ#0;R)W7A2f^>NLdvvo-bLn9U0s#t6eM-h}DCu?<r4GgD}EGNyn?bH#<+3Ol8DeIY*FbV+%-JT^{#iVXH)LM{26=X<Eh&{Uhe3jp22J_fhPf@OyD}W|nD8n~C2CkaB6#;-u`m4i8CYzpx;o*~X08UtB$Rt`2-w+Y^x5n2^FuD+b#lKxiQK_R8&7sb*l95<t^o2W0<OY#8<Ayc2ozS5F@d#DnmX-?bE`9l_EtH}m9%V&YZSwH+t6X(*vJWBx7@aHWZfND;j0{{TD}1d{}kCAxTJwMbnm01F%tUm~$KgwC1+f_I5tDr-}i=yR7c><}FChUCXrIkZY&Lh}c$CtIXA*9ua$;3#imCImD5V|hjekx*gxg@&1^02LhK1rN95{KFj>eFeorZ72{qx1D0`l>*(57}eT!2zmPRiUz{F&a{lr+7k+=Dgu|0An$7~Lu3Pa<wAoSxTIs0=TDS#0|!$`HRxX$ea5i~9<712^wWGdPRtQ^kxVvGjB25xyPEDJbc#x^izN!y>^+(7ov@+ba8J2MSWr=E{~=0m=JJx_*y4~W!L2U)*>%v~Msjq2+PDZ-Tht>Vws}ax8LDEb1P?0w62IrhT4jw%E?gvA;T*0rwDCh17m0NCZ&Ht8u(OJ=85=jsytBRBM?YngE_Gr;WOvs|32|+ONi^WtCTt+MqWCa-V?Hbuj5*+MFn(U6tQ?H#l?Rrv$Cd(s+As%#ai<<rLsApzIW@&`rb2+wJdw)Z<@jPdr<hET(7geyJq2<pp*ktrGNod3%Sd|WJSb`0^#0oT&}4I-uV{nD<q}SbZudi&?y;z^3^UbLco}@uA{U4YC4~v&NcgWIBBG&lh8!$Ulc-m=!yxrs30l&}82wWNgaQ47p%s~fCQI`TR8B;G5F==v#!`IwR1s4z2=Memi0uWAUWyPiYGiPW>hN{TI%xccBsKaC3}lSy28+KP3QVY}Sp0eH7FXcW%@6fL0jBPW0%fO7v8~~Z??}g_+ifh}1GZrD4;@eN$dZ0HWZG*-LWl}(VMf@fl^-egziQlis6}-uy6aO0=3quokSL>4XiT)o+%odV6mlUhL>N456Si-US#zPq5osnqfbpU)#uhXo<4?*_VYvjT6pg<HZzK|j`~Z-{YE1=ToT>^7I9!A$O1i6(+p?xQWNtq)VE%G@jZU876OBJ5!MEAwJCO}8cDvk6Ejwonw2eC`>b7xXzEa1LIl{+X#&E~CJq~>Vvq=V|v&|KLewJ-B#mcscA1}2Ne1^hSrY8`Xg2U$^y^~uDi6T<K7)SC~pA6A&dfNnC?r#(rt#}+dPdE^A4f!ljhg5l>Kl^n9IA^A*7<qB*3qs*CE8!?)emGhBY?R0epy4!&5+rN^x|`2H^6EmA1u*BigYDJG8GU#g?#+r`qpA%IU3Oo0;qME|Hy6`9>AJ^K{%ee_Ffp$dLDJ2}d50S{WhF@e&{+F6=tP(lr!f?gD3DLhWL@Zg*#V>>^*?nI2x8k$&mQsto(O7I*s2Lo?U{sTFVt9}h}Cx^jh%Y=@G<fv!p%vy7b;Kd@&E6=iPw;U4avnVvd`Ij{DPL%+)HL)6`4N>XtVt*1ybq9#QyrrMQP=u#{`|~y0iv<_&9%Gf|aocyoCdWX0lhnic$~)SW*tPpoKn=aMe@V#@bekgBtf`$1u;4NKx(^Vy(`q8A3ZTDBIA{!~fJVHVmLi{wX$-tlt11HNu&^Q&YSn(JQ<@b)L~AZK}43$cS85V~L|yl-NCD;_|EH*$;7#On_75=j8y<@0=of67wR=_6fDRX)f+UexdvULd}YXhA|;Cby;ZbY|SP60mmP^CbE=_I$fwoz-`hGTsYUeZ;^Rh8dHkV&vyB=C{s}dT4u3>G_(+{Re1#li8BcXYhn|SByWo&E~`?XU)gYQ7s>8W<!mZ0WP=*N5p4r-4*>XKB^*h9<4@CAxM@+&m(!VSTLTF791ump!)_~#t{S8lJ}o~Lp(xl%97&f)3Ci)b6sxcQg4a^&Ba%PA-Du0+ag?kCUik8yumS+-j<`q(3)eRkI9|VXwjqm0QY^(4j4DHL5w8{JpNQt9!_!bA!*bV>xKEdZFvk2VV@X!6QaKonERilqBOr&gK;X3j%v1EvL%>*s3TXUKIvSnxBm4<$=FKb3RI)&#*1f1VCp@X+4)FvEpu5qY6?(-T5(_AG<?TJYeYT57n$y8vCrsDeKrM4$!*v}KmTwFaBL^v!Wt-EQd~~E*c7lR-UI;Zo`{=z~nJUG2yOjTSnc<R@>6(O;O0A3rIEEHfw?D`dA#h;E+Vu?eS$Ji5=0J#dS`8>8#|cRa7%BpajqGfiv3_K`9wzayD`RfuSX^9rK<Q3PTxj=JfA;puE=}^R^z^8gU@>77nv&=Zi`*@Ebq7pJ?8D}K^Gx%XA<4=wB>w~z-}iASxlK?6kfi3F;b-HOepo}SD;6LB2_%+tg#{~u>7U6gG9_m+#oESsX3aWhy%Q)=x*Ksw8z?A$WUQYfSi)vAo{*8)btaxK3LjCSS{yuIlhq~|=K;n&zhD*$w$^WLC^BL4NY=9EBoF?ak0xiLzNAm|w;%&T*%SAwf!2i-tB!y<Iji=@zj^2=)e}$=0et>?5h?W9AWRR9Fpa`g#@J1R;j$r%2$+_cNNYM}cSWsk$;DiWv;t#VuZ;Z~?U5QF3wtm3lk9{;4d6^4Fzm%KOK-}ZuwBbq19pRMbO}=xe0`Q}_iQ@VAP3C5(KT0v*rs4|xoHool)Qof6{GUrLsDGD#QYe|s0^atqPER&z|qcEA{L)M-p-`lJyJu^l$c*|b1m5b5o3@<BTN|0tsnI0z=HQU((RDeS#kW_xbnmoOANBaBq0Wt{lc5GIz`nc<Q~z$!nSZ4JS-OJZ~onuVr?-*N|hxl{Jrc652XtzFZI0son9_@lCa)Q&MN#M(}#uh$es+JS6ILK`3*6N6H6{|AuYD6XJQbWM^E6#`CG}ZWm@!X*8wEnXac?d5t+(d%k+B>$Xf+6OD6qdyxxa>T9m$UNbel7Q0rwp3<2){TqsC1^4ar(;tH*30;cqp_S#n??pQ#5_97k*l`M%Ivg|qCWv0r__m8nk;7fA|6iW&_Oc}LwSNNWFX6pz(!g6_t-7D85TvNWOdxv#blg8|WI{%plz-W@$2p4p9Au@NZFe*$wDC^MFg+TBU0Pdi_#BAF(WmedP^+rYxD{%%>b*4qejF3blT!11kd0FnwiQE;;2ilz*zAOx7EFCPmOci-b@-KkyISN>~w>|n5!k&(7o6t&D*zezaM#ynVe%=p5B>EQGTtYqz3&rlG<2aP+KqAK)>x%?1)z~!3B1fIo(cK9>xnGG)m|&SCV`BYmmJ9YhqZxNS$*~VJMMn86`8Z?9xsv?7!vj82bd5P3I&2=3oKw4Ek+UDowa)+qo!SL)hg6YbCTs!Hp`?5`+Xa)}Bs~F-wQ4jD-P@qoby=$%A8kbMyezaM)m=&{z#P<jFyB<rKa3Zt#SLa;FBc<aK+aIY8r+#NhBUYgZPr8efO8+B?BL`s;GOAlU*UjWbo^Hhzm*XdL4=kaU0XdeUCrvhIL32#w2ah(BU~@RP#U8RprUMM=gsmM{5c*FdOQMkQqg+~o)QC>M;#ZCcpUsRC~W0;s3Y!N9yT4W4nlgpRS2R^(up1A!&gYm1{`^e;5Ol~D*>ebn{fm7VrjlQ0SS~EB9%5ov8)m$hrxt5oU-*{3P|z~_<41bb&kjaFlEvWVnJWmD{#j%k$@erXS+;m*{@eNp?!pp^Q#O`K>3jnl7nJRa)=mbEJz3+{s?Ql7NW+=lyXp?nkW}YduOqRts^M|(OMqHp9IfAVd%yS%otfhG_^6_ZZrHURoG^)wKdQM*rLvnhiP*v%y|GD&Fh~$r&!pcK)3nxH(vrDjh3fA7!Kt&q?BbNt07B9Cd&Z!Dsqc#Of>&=@O}LWC+eJJlfT{|%9HGcv(bnZcrPop1nn}y^By>DPoX3<^B|g8{(Ijl!6<sEepZn%(=JrEU&kF%lMU+Wn1XFcvCo2lZFF&YPxq)4DU0w&iV}@)*kNXyCe3?z^11e#j%&a)uC>|N;tV$QCVULm8pgX^_4ef`-^-!5veE?WDhZ!&a1FV`sN;@HU2y1XT-K5FvF9*4OU?bnk`UyD1@2vp`or$eud_f5KOQ;ra+NvB&~q?T*lLJ5TJJe3);0G7^$@S=6H$By$Brs<!u>|t__VYL>QYV@KTR`q{%M53n+^m!Xw{m#uOpLk&xSckBgr@2cmhGj!2HavbuhqQ!vNn!(($SFyTLYc;vHVhlxnK{HP%5*RQi}Mb_&kS%D(WezL7!HAho*Kutly?ub+&N`Fi!brow-Ik*0wNG$_S;ANE$Rf0o+_)@iJQl<!y%)NWIc6q>Q%vY}O56mwJQQNlSuB6wELWR$J)H_rduf64-&27-Q*R3`mYwFtzdAH<xLe?19YGV_R1;?<tz=t1c$ZNi{Pzx-FttD$EokJM}G_*AFYElk;tEPX6t#7=Qn&*?m%B9N+_XJjKelS3xiTp)6R$zRH2hGhfDIr9?>^C8T+Iwr`xL`>98m_6K=$zJ%R?XoC6++mQ`H8^n8fP0qMxlFle{;XqLd|G~6*$AiQXftbq$JxapF(Mnd3G@B?@A9z-kzq71$9}j*K49m3g92XZ_f+)COoTd;pk+nIYFAVmId?Qk8(DM3psQzTH)MwgA0(k4;m)($zm}ZE^&-PHbEFnZfql0T(18QTHfgd6(}|7K8LveX0AQX|tplyoPxl^Je)4yQo1pwEY$^0=+{yW^FN#IhkdNqL>zNdyYL9Rjtljfx!@)q32GZh=JA4a-F;y4FhmHSNxJJNAQVzLaNN%Mc0}~hn3U5KVDh5Njp&Ar{AVoHyU{Bxf5(I`E!>Ws8u3@O+bt+T|F7QnK0ZD;^0BM;$JGZ|~`10sO@j86iD5X-p{DUX<-rfi;mw)-uEhh6+ylR95m=gK!EhG~wh|$XZ-U!t5fd!|Ks6n>{CR5P>*M09^Bb>vBsb4Z=`^<X`FnYQdg<#QsyUcL2E2=V@*e+_XPXcH04e^a@9#=$)D=39&p-lroZo#rZuWK-peVHhLQNP9A@aRqtFe<F!U=ADl{Nzum3FsWPqJfyH2G3|=(ei`NI_hX1LSS6cSJFKr^rVFvy>6H6sJSDA=4dyT{GyxznryVhwQSaIs5Iw)vJ@+#Y&{)Hw}EmzfSg_(u|u|6&1*zbq5XV9$W_|}5q>UhnrJt)fFI@alCTBeq3EZ0kVQ8OVjFa9hZ22u1|Nq>(5^U~2<+G<ZOhkKw?OitSX--Db<rEf{Tcy&R|d#F6=vfYf<?{oW^n_lyA_UroSp?Z`u%a6aG3NWkksknITez@1wKINd<V@Y?ZP29fuag<TG@-yatqOK2tWWhlJf%o0N7uX8tcdr<OXG3x6H1I&Qi`a7ljTVy`y@_*^Qkzi=cvPEDnzTgZ&PQ;8Zu!8l>%>35eb7DEZF(>{xFidCiQz7X-)EF;TJXK9p@^AY*6}V)p6(hMM3JIV1!Sf$xS|>dS6Mc&us|=ww5Ueuj)a3`-eK;)$$1whOBwO|9eqmI<%A1-vMvpbU&wCuSFjv;ICnRK{TFJ9s6*_y+4U8k?WV9z}EJ=|S%C-?LR<`;?zF>nQ3pnrGG$%LoR*wU!G({{B4*x6F)imna01B@m68oe7F%X}I&5td5}}fdD5LIP^~m2@R6qT?^G-X_=}4&|ya_0$7^?<bNFq2Nz%DKn>CA9XSLXk{qJ1$-#xo#vJ~>F>Qu67YDMpz~VrT2HN_?P?gVxxF;e*<lDQ6v<6uaCpo1kRZgJDy2I^WNjfM@9Si^46jom*wvjNf1D{ePTXTw}P31sZ&xGfdC;lPFX9D$?4q<Vn!&@`$^FhfK{f210WLS03{Sg!|2{mXk{8o?7DQ2ne!M!7KOlR+_@Gy$<&c%qaI*?7LA0jxQD+0%@7y+9++R+Vy*ka&Ju&HzP_Opi|{<;rnTxenXNl9is+uvikF#SZpM1kosb`Nw*cxkvy`po^$*8smc8a&X6FPGM358AMa9;lizNW2Ab1QjevP&bYcOX{K0Dy)t4+4@M=;LT4O;D@#eub>m-u7QG~*4=AY-79%<)FFC}Rg{q+_G5&c6>)b!pn`QBCBm>oAX?x?N;KliQ#u!lAKVqO0#qMw9Ar|d+UpC9=h&MJ1ms1k@c~4U@e1W?JA^=Ia8X923E5qNf*wc_0RSi1)0-$)C{)yVSGrz0YZ~JK&zFB!?zsL`?)Fa6j7;x2o(|QqU2>axa%%1Vcbs^;UbT4&IUtbkzt$`W6cozs)VPZg9K(1`Eg7br2Jr0R+NrsX_ZrHARHgD63{o(1G{~Z&UIKuEy_Jd=uD`EQ@~EVp6AF~YkczupT$=rZJd0BX;u)BlVEn4=hEBbJkQ*;2V?a2^VDJ=hI>2I6b{!+;X0z)FIvN|aNVCR6+C3no5luwtH-j9W5UBrxsY|HdlDI*|sN_0Dl7NzG&?A8hy&Qz;F$a{vSL!Ar*%}-xL!xe;-XhY4iY}^6Me6?&P>vB#N<-^z@(lus()zRMKy;vVJ1O#*dbzn?jbtgpiE<ScxR^*z$-ghL^2Nt~G!de5R8p`q*FOIJ|ELv@**6y1pDK!!uIoczU;#6Un|Y{s!YOl0oNzKg6j}*uoCuO%hz;IhgHl~xHZl!X6^4cd?UKp0pvBKNrvu;(It6Z~444q%jw+kmmASDh!yx6ls2MbT?0@G&$kNdZOqd+)J2Cswsa|}q)yIV)RBJy^v7&NO%+CyL6o7nK*g)OKD6UoZP})Uc9Sp-?dWaVdb_i>N-WkS2yqf<A@SZ7oApJDLY`$J`aa95{o>Pn8h=-ICiqN!|V7f_XI~@TAmJ!OQ%-0M*e)Zy5;EoL!nzhasl!8vbG3LX^Fo(TOi}HsLIbyt+r6kzbsOHW-=+P|XmR)Z4#k4jQJ;^bn^*EWe+4?qNK4K31RAYOl_=_gaK47om?1|E9A8ZD7B)|imHh+gC>XD>tHq9Ha_`X|#=%G5c*S4BT(@Hd~3BV88cNUEr70-cp7bl?t>nO~-9;KLQsLrNXSXfYy>6>uEGF_Jl$Op+aWXisgt?RN&u$R%y$d`<l<;ZN6mD#HULuPW*7)l<|MGOZ-aOW${E9pQ9CKYBTF8Xn;us7cN_hd&vC_Hg@&L3ST>bXzobsSZ6wgL?b1dcffb0&oC7#ITaLHV><vLqzY91VsTxp6sf6_Xx1O++D}wnU>re8h@+|L<vB+@T8g@*l!cRhJvv`d%%+>{tpAMcBBMC=vJLZtDhhDX4ZAyUu9EeT*syA(5>R8fP@C-@Q_f4iWbGOQ*kw#3M3If<9`;I?F7g42<}crxcWK2jTfs;W#o??lSDq!Sq)dx#xOEv*YCD^W3xc<d4|~{$UZP>UaFv$|hqJ9{^^{RJ**q)H`;?=TfxF;#U|rya(h6ZEp7!dJ5{H86YzXJWb3eM1Ta%&gWB-yyqD*XNE;Sd|*O?^SC8SNxl|mNGE3_M6>s6(8atq`fG}f%buV?r=3N5%+#hkla~)XvKD$cz@7NbWE>fM%X@x+fWu-FjLs*qW~0QXV7w|aELI65)wLoW`Je9s_}2IcNUI}<<PU!Jn>XUK&moOaJu(EabwG}4NLxt*u^($6k``bARUjqGPkOHZn~1O-@tajl$~;JlWY-V3;soMah0J_~0`%|aB<D8>r1Zw|9oIx@DZyQ7h~4FsVJF&+r;7GbV^1AN33^}<9v9~l?YvYJQ8}-vft};7oH(f;Q|Z^v3H@<b@h~ZK1T?dka#wHRc268T%}>VJLuNm8sU4ytDmGVXdV?bBPxGyY`)8X|&5lWkr4N!9PK~PGjj#^c;W;#NUNM+0PhWC9pW`?!e5RP)eI-(ipQoNx)-3jI92omTL1x{~957TH)9SNBaj0vLl|CPmWq-^s-v5wpda9$$cEz`3`Va>gbqAv@fTo!vC9l?G4q2#_XRqD`HAg1YK=R>H&4zkMWWX);tI$d$n-wW2uRymM9GC4Okf<~0u9w?{cxRWs(D-aoCA3eCzYpCqq>!I$)8~6e>*OoYzu-r|^cBINHoB8)>k&~eu-4fgxV}6)?K8@=Eg?C^8j2+j-wg-W1hB*SmtEAAJ4<EQI7(iE4g4_~)w+A*d_8?QHI?5Y9k*uqK%po5jq${Q9!Hk%!inOHZYLZjl(E3;V>yPZe3>zrDdjlq;hn_D>T{sz$U7akxLx_GsM$rA7d0$>qU22ZCBGhklF0_(^DpptLxg{27hH_6zKp&4U9##3estq?j+73U$(7+Li9`*_00AV4G_~T->IevFGB59x@%Ralmr2`V6kadvIfz)K+8E-~V3VRi#Bf|W;n6iITGHRchnKbFgqH_>?9&f~-Lp<xwh{6iys=SfH5NIuo$yYg@OH{4$_ote(C6AI_u4EI?kyW!#_35@q!QV<X|#H8^*_a|f{y>6REqPVo1^D5Sow*?ggxkIwjO&5z~`)up)!geLTm%-Jn+6as-6aw14zU=_dgnhkY(OnS;-62jzVQmfUWLih*-GMEKTJ7j~-hg;Pq=l25Mife~ibeo6YR>qkou>T~3|Ou;%WIs;jm55|+S)`<_*u*=mu(WpS(RT;n~SqVhoyCvZBq|3$EB06eU)*hs%zk@W6{(i&As(Qj7KxmiV2OH;mZWlC70gy`e!Qn5;?(`+(=g{&-dw=`{VQ~wWUf?fqe98N9MxKWqr`*mj{l2HfBq{(Z>Vs)$Pv;en<+k)V8+B5a@Bg^)Pc(>dpi>_TKw)_WSl!z%=ElI)7$jtt>?1<$^3+>Z1`a&(+lfn2}2Qq^k*BGJso~1|C*)zf8CgKUKF|tb}H>d+mmyw2Yh@&sVVZ-B)Blq;=wOd=;cS7P<$ra&_ZCWGl_%t<$H$HVp$|kFqIj!Bx`taLMb(kGZ4uC)vQoSL}c*s2P9YjOIQqz2%bO|W7|HYqF7k6x+CO)OUsMN#2sz)gx?)0Fh@E13)wp~X<&7(adv<}frZOc!J(H8!?s;;Ajzm_X<wf)eK(7*fhJ8!RkZG@(TFdu}$m|GQY%BLIDyKl5UBzkLR&wUX{$;fSFnL?l_*{)y>XR1;H5)GKoepV&S2UDPA>FYtkIF^otJ{kTh!|6yKP<`QAlZW8mf3g+)M86nKf?Jp0r#Bk{i&)qN_Mm{tHpGyj5AVvENXvv-^cXH<7Jw=jG3a6i?HL9KBy&5p6zb-Q<uY=)n&o8d@~8iwb@Zcl{x4iocu1t9;N0u+(vl+>V+Mhvl#KDda=4rr&=_?0M&&ZP<_u_by%+CKM=J#8wx|ZdLj&}X7a~Pu=oQX`f;5RGky4CYD)hqHVtZ{wAKZtc;rR=1;|8YGVDlwJzcr%ONawR=16$FxTqo!o)H(I<(cd>9iDN1cp;$uF1`vq{kQkPNNYtv~P=fvfLcQ(BYFUaKKqhZJAsF=Zzz_Vw_7`K)6!s&IrVNMQ-lOija%yo@q0}V)>~0Xa`KYib*M(W6$==KS89v8%*AW4xY*SZ4kdf>C0YkOwU(<J}HgmC*pr3g9Ke7G*{!XLej|<U%tlQcd^@9eL9T%^1AU`Oqe4mv5E-3u;OpdeQ^#u@z3ev2C<icCy_+0-txu5{xt;{C4B&c!F9+)yM=V4qKq5*(a|8@5U!{LAcDI4GtCv==Kq!JTZopATCOwHR~B&a=?EcwDlszM2!LaEXiN`yiSQU#);XTd_Xy5)+KTjD%P;oVQ8Sq7b%fz6ML8eSKHNfs?aCMPq`J!Mk-0+YD)TK|*jDj9=2Gac66bGPw=k|!z(b6sl+5loUn4{O!$gxC6cj{Yy)-Msq43Lc*|m`EeLvjk)hr+)y-f`|kLiFuGSJ8U=1$%gcuD2a4+!Q!OIOLoh|n;7hfS5l@6$&e3Vr*eSQ`IFe5{VnK|6~)lXb?nma;xdsv701@|z%-GY#=>y!qt|hSO~ml^gLE4{j(W&woF)t;QbvX(SeU7I6+?;pE21h{^zrU2kNMzw#J=z<hCz&Mms2ON>N~s<Yd~mueaEN3JXDQ7h7z&~TcE$l&Hd?*hjlNBLi^w=LVi!uYH*MToxh6*Yp5h3`Ub1hqgXCF{_ItPY@FpV*yx%gW1VHT3qp?B#sPLgJGSMmKn(gzOdbBl62fR|ODUn~C?Vy<gI_|p$<ESl9$F0e?SfNG!D;2|AX3MgK>yMK*z2oSFTCPxgY)4tZ0hH~un`(J(0h6m#?><vtDRKPXPh~=+uRMwh93{w&AdFh0J?(r<)@fkCOMY7l6-Z({kKDIGH9^!cbXC=9Ri+=GXUzHm{-tADnJ4{irz&N*_XUP&&R$F{Fa*^5Z$~op_p<R;W;WUk6mn>YFCcJ;7+lAKJU2EgaQ$g?XC()`1R-FP<afC@K#5$a%}Y6oWGYx(tBTp5D>ERBMgTL(2JNO@I5_nJlI}L<j!Uc&(6(=%NXU|zb!cHGJzZK$h&g^yb8_XyE2Az)R>h#!QF4-`YFmz(wK~AttTf#mm)BY|31<dO6?P>XTY17C}il8*xI$TQJ^u5oU#XPj^MQrwZj%q?pMF+`hvx8#JwW2)kSkY-A1RtqM3ytIta-YLo!2^G8W9RC-p}*CtgYd7=z_UgZO|}Hqh<lvq4?@ycYpFOdJk1AdR*S03ZMu0LCB?M&kE@ZU4z1(LQC5i9@yDoN<r(8sLLcPE8_vX9{h}O?3=90Kr07FxCLf0NenPNB$U0vvPpr+sPWMIWng?u&iMW!>|Y=Oy>{;CKH_Lt4c;j*=Ak4{o(O(fjoehi(}zEoV^?g7aMtdE6*1szrgvMGlGvpWpmGM6ysYgO1d|t@TbnmrEos4Ip^B1*5Y4x*QyH<w^$DLaUD9H5MwcT_mUFAk#Va$6gu=7!3>|For@1BOnHxBQ`tL}=7UZNdQ)y>TyNOF9aa1uR*Q%@mB{SP6IY%Rf&?E8GM~xtKieQ6qJe(b|2AT}=yA2b+TXTXqp|S>Dke56lhv#M0Y2Mnl=CHoPr<l1e%4_$it4t>_s1`4U5rzOfd#fs7VRSGQ<9`l?&u`vV_NcSJ}IKx{+I60Txgt<MxUlsqv<WDcl7D<AJaaAnYt-Vjrzg5UnC`!n%nXJLyzTU5}u>b0%0%;rnypA=wq!Ewz$(FXuaQb2{%=l^G>2Nx3iZ%*^84gB)CV=tHbKqp5Q~lX;Tk<{qU@rg!V<rQA+H5E_ZEI*eh(0YlliuxUgtYcyjIOf1Q#9#<q_Pbh3?%i_4){Ygo`o5byo2LTE9VW;tH+CP}blPO^wR#zROATgHR|LQY4LoG}q2o)8g4vnU@M76|yjp#uO0;An6>co2Z$Vw&DMt-|he&TX6QO`(@qPcgu~noz*pRLcFG<|d1Qz*v1iE*=!$Oh_o6-{YZ++jO3N7EAmElj}1IB0e8Gu*lFv1l%l3IvC5W&m`DCcKu)Og1JZ(2AG5~iziJ)<gv(Ke8Gsw@49QPT7b4+i+|PWKXJU!#_1G=m8D6}s^v-0H-1joj#>x*E{&>GrcZYg$?Nb5U9<41r8-?o?-?2wOr^h$p3q9ubx5duR60q;ijq_P0rdFnIx(Or;slIJMYWmw+Osc2id)|_y=hx>zH_qcfW0{sN-Is~NiK~lzIhwJiVbNMQtY=8yK2;&Z%#P9N%P5@`8G766<Rp_%dO&<N<__3+D%PWY)w)8kHv4l_WYSxO>lJAK%i|;ai4L8o;5e#SV7oUF@(IvsdVJblEKdrk*{_k@jYl?V~9Va-gZ<8C>E9oOCloFr=&H4k3-m4=8*MiikBpOU3pw`Q;+D~{Q``yth5-qxdH%VFaS7+m`o@UNW>9w97c(JQ%xneGSYz1TQkGxZO8sX-Y$5ICQ#EM>n79znJsBB1`gEJ%x}HDYK3wWwIi(G8vM5mH6u@e9^2_BS5y8NI$*g-)a{v6zj(|Cs@~kAH&_KWJOmcZ5gGjSRdY0a^@3{3t}^L0L;P^)Sv8Kwkmm>)iUWO9D{WJY*>foU9nuc_%(^HE5z2)ENk1b8tb*{`W3?n-lm;M!&-%FO9AG(I7$3l5Q$nWMFzD=z(%Rys!M&|;SCS?1vZ2a;mb$)j8~<&e`tVA0OxIl{ki88ckd@IWaN(i}CH(`iyylaku&{S^nZz*)xT;IaALBF*OOFPJv4PxmuDkh%CO}HH!}{W``vzud@U!9E1K%peNl(-?hKFRp22`h@)dXFMW)3(yS*JK1OpZJ>QS;DnsW9pP-VP0q;dehBr7NAgqi2E@(ol-vJkM@rk4!+e0rqf9Di&OAV4C)`Nsh9)s=!}2K3L;f!PWGf){PNoUpYci{#Yb!wl0T}cx#I=be*ZGMJ3K$*`~cw0*Yac7LMWu#i5nCdMbn#YYTaiK?JHXh&#)we2%rdao^WokJ}Izq5RTe9t=+$)3XYj@A7frs#bvs#_36YxSVt@Nn#kmi4Frp3!egq7#-?F25IS1Tfr+`3N3;>E&Qie@I%94OG74^4d2y*=Zk<Y)Bubt@7RNth{S*^MzK2fFXUbUoqQ!AGRX=uYhkKgNBVGK2V9M}yMCX}7%{t;2mDe`K=-#bL(7stm-pHzK4x-%@mI?aO@KSjJoNz%n1DvMGja0U2q68dr3Xe`b<VmMq%0klD{h`w;rk-eVUbIGy|X_n=z*E9oi3K~xX0HB(F7Qzij!K8mJJtiIpwEskxxFK5^$$Y>tEg+7!9$$$2KZ-;TwrjkcTY74`)*!qE-h9()iYAjc?8p^lttOu8Q-$y+Tm3F9c7>AVFr#^?u|Hyj7&|OT50|`A~~q!zy1mwz%y<c*sdOkB2yBb%|(9C{)_&;aajv&B9K|D~QQusap(5Cvp!23162GB+1An3F^WqJ!BSMw*_pmYT}_#6GJEBtlR}{1(7c-i;a{bQdmx7n|Hm=IHK}|Oao$aO+Q6RGLlJ1aUBp^iOR_;R};8PSKnSviDV%nptZ3(4vj|faxzYWA?Z#B*`Ou(P~Dq=V*HPAz#$bIv)jZWVHAhXaIK3{N~k-i{2~|STh$O<OjyuNRDi4?8u!S-UOZfh)FRdjpU<0rImU)=Br}JG-gyeOh@=pi)kWWybuy8t=CTM_A^kGQe5<<@FsM=q)rw`OQL4sT4V3}WNL!@4Dni*MDnpC9b58b<m+cCu2s?z+Nl^6DIE}-N0GDz#<BHi~x<CHo6c8EX$x0C(W7HQv2gk&BjldRW&6<JPC>G=NqA(F?jwugy`+aVo|G*ITGpEM;8CM|etV*;MPp}hU*^7IKx<0lDs=D!sm<u{+T8eP((1pJH&;*#ctLYoRKPB}4C`pk(lNiYkNex?K`5xKFWQ2tcc}<BB=FB}4nDc_D{Pzjoi8kL~f454Q1&qayz4X7kfh$;YJZpw-2?pA7d}Bju?-PXnAd^1Gp1@SbrE5`srPqT45KTt;d2k4kKkIAE2_tQ^br^1)=l=!)BTJ7v3uxZWfVHdIUHRlsiI^$8I3!%$rCf15t=%L=zu!VM3)rVd?@f5ozBTrS;IO#J1jceB$IG3zFz<%=FFKt|_w;n1Z&kNojR-16^)96lhPlTjJ4`{Xd;3|SRWu7fDG{HIIZyPY{);SFSaA$}D2@A`Nwn{b!|tE#4O{+B47L0UR6|^JI86duLRhc&PU}dv`I79jEK?L@u0BdeuKQmsA@EKEr*i68QL|>wS9N8b%4_+al0>yeLRTL<=I<jq5shJHEhmCj?UwL=N=)<rX2Gj%=FCo@+YE{&Fkb~DcM;3fdXC?p4C3Vfb82tCQY!RzDv@FB;~a?|ea0NxT{pX(e&Im6`y5*if}~2tVN06`aj`0%=9{*a{p$(xHF4noGHw(woZ=+k0bQ<Y1M=pTu#np;^EMg>Kh8~IZchR1<5GP;AXywzpCPqy*1LeYa&xs{P0{Px#=j{gJ2s>PVK~MP?^?$_5C=PqK2)aGK9nE!SI|H1s10%CzixRk0mrl}GdEzcC^AR7Un3zP_9c&ZFJEJ?p*b%&6i-{O9vZOgupTu{(H5hd<85%~y1YLi5;PFfG)Dd1aVbWCQ?z`DR6)-Px}4>-74zJQ_8>#bpT3v&Ftw{xw@AVzLaD8?PnM1X(Or*JmvDagO$G?T9NchL>zbqGfG<`?u%iY51j7sz4yT(0F{vUlwB@>82&zvB#WkJMf50owp^i}n1lnH~Kr@wFtIbR0sbN>Rf=^=4s6(XA37n-`(}-GBr(;=wQREmlR$kqxxpv>B9@>;~p3bG%I8~LYXwT3Vm-$5-8{|f!&LMW{o`8C?943s?)fm}M@t6vb$a0YOJy02Pl^GFczz0FOj{9!hUp$xxlW53eM~bXf!A^>$Qy(ifWHw6_RjnAoF2%V-iNx{&BOaSJ=wr!PI(3eNs}46<r51$X1$6_&UWV7+peam=W|Yx~i-<W+raX0xMD11inp?6F8p5b^sty=n>(=9fPYt?58oV=}KPdk$-Eg`akrml^-k@&|dnThqF{}zsFWK<armF7>#n}!dsD8)^<(>sY`!PrA7@j1K#sE?5j*AXxjDUYVbEVqusF?1(I=BKGF4LElZa57(BTvH}%NlD*N&?xF+J>MBxq!it9sS^IpO^GfaPSIwt)N&B(%pfay5%m)g9{pD3D-}9C7;$qE;bNdSS)o}KdJmMewwvWjOFBY+;H*dfN@)|b?5_rXjBrp!%hUY6_;&mWQ*h_P&}7zIJGaP3vVcaf`hd?Wk~`xaVqomMCdh@o4p{lN}0btRHZ(GxssFrkYUNa05VV;5`J=p&Rt0>pcn~zN~YwgNGlDF4qCQ%dc~duf#QOY?VKKE*4$ka1`Cb2H`E(4AEgFWjT7b|luH&R^Gkw8nNX>lJ7O+?OQxGU88nm3F}XxAi@2WZCes=+%i6)nG-|cP{re(mLW1)pXp|^q!^O}b&oAPq9j}^)2TCmIfkA17=E{1=smKiCVe?K_X8F-vYdh6^e@;d}?Wx@0NvSg5vDBZrf1yHd(_<-=|C0yYUz{p$mq#4`r)2fQ3!T8IO0}7H%0DPyBsDz$@CYN;`jyngRsv5$nlRTV<4(`!t*u;x<cQ|mK#}{r*okpKj4^;Co$y{V?9@cDCQ<>8#L^xA=xAcU-GD$$%rJ9~`G5$roUv#v^b|Sf;DK8Atf$!a^|3uHa4jO$p%r8~wd)@<uhmcDa3{Yyddmogf4%S`8X!+}qHrR=+T#WkV}L1Br_xbTuS|ebD0_A;ma}(a*~z55NSH7z`@GX0%Q7430e3K9{ZZTLDL(z-?!)QM=!7Mf^C3Xy;c2vPd+($>v<Le%%x@y6gM5x@9dKW=ADjm;ghJ4=Qn5j}tpbd<5KZQZkx!qVW6l9CGZ@YY17LtrqX%OY)I<2Lgas7=sFWT|LINyI8-a-wLRScYCD#MZ&btr|d$37U9u#koUFTn&WEjrQwQ<m)Xwk@hEpAe)y55YyzG@!{RVvXM{g-|1G`E7D+a#zcR0MOQf1}RWCjG+A6%*+9v=2EuA*1<|Y#CpAyl9(WOpvDfWGca&!o?#9!g*%-icaB7i(rP9I=Hm$6(^NDbV=#lDb5$<sPg>XXAd@~Y&3&H*7o!pKX+#U3bqq%n4O=&KQ@L7pW5De#)AexZH{#52P>zIE5jL`EnjPy?!YizzHk10O~BVt1Te0gFawukkPdouPa($g`)oB87f)-2Dnu<y7AT-+NN5nVy9nPCy6Dg%RP9PUjxXE=hgUTCoQ;a@Vc&zggdCTm-5xZ$u;a<Xk!)bUoBI%|2;nbcXiwXjbwka+MC#8!jz<LM>r(YE`b2q3ZCX}>x^&cSsBM%|)htm9rRs^$+GI4|A%KQv7CIznxK!qXcXRdkFdLk-nDBufQd!PszN*V;(-3iw?*MsJ=&En=UM&!&Ycqo|M=XKuo@9r!(5|zrY2&!DsVK^z`1oO*M0~LlPT(U`Zt?qlYxZ<vlF-yX1yL&W-e|hVf%go{X2ylLspuE$l{Jf<<cTB4a;D$N6k{Lro9Mp36WQUIbTYUmI7TkdLX1NGl5w&;TYF*c>1moB7+HDAmv-!S0}8f+*@p&Gs+pnz6~aXHJe{~96B&?-RS6ISm4<8qI1wa?s>RzKbj$<;d*%rcdNn5alvdO{jYT9X3}oYzeb};qB}7XEIZag`0`sH1covi=e_<}`J_*h1`9kl=QwG^*MNB@A1(&Kqq}9f6xeH75zFLIgkJd}rxuW42TLL+iX2e{*0!Zl>VJ`uupPQ?Pcg}{lUJL?zdY2k~Li*uBO2dmHt}K*SH9IYrRjkyO-m~1nq7r%UVD%XDK+4Pvf(_}1X9ve<-zn%2CYO`t@RL)whq2@90`jINE%hf;IIisfdZzTogFpA|Fh#N%6}MBqLeogSk+H7rp#CBtU{=5Y=ZVvu;#mAx6x{@cE3AA!tlCu_7QgaIxB{34OMQ=x1(vWfe37;1%iTmiadBfwsb3z*Cn7hN)MNpCs8G84Eg@HM)qh&AdKR4UmH@E#C@|55qKQP1?D?g)sH0L=$kY_rLXn5?38?;1lHe#6|EL!4J)Zc@Ys;vO8RGSP$?y_qxA*HIFKq}Fb&u1~BkV+*kXV+;#;k#={E8_v;BBo;Mn4h!#Kx!>W+q@rKRFrX(CRc1VhVL?c9(q<r!Cb|N`Vg4F_EY*6Qy+uf%p>vj~BV3;<&a$cdtj3);?zdnM^|}h;(|Xq`}~E2_&ksaZF@^_CVMp0TSs63Jn@BeE4FD9WVKFElBZnb3lkWZzDFF8M|)(SX5MlxW3Ti!FtJe)A&g*fRU%MP%Qb?zRNK4hFAmuemKZZYxOY#5H9WHV4oW0fopOqqbjnfKoWp__Xg{%-sqe=6_>yhBHzvWesoznr+0<K$rK<P^SmX4YLu<uUGKF68~4aZ8siAg=|l0?eNNULsv$wByjX8P1w<h79*uUZ*g&7m$o086dm03|jk-*#iYnA>1GbsI*IeOC&WF#(N$CKZaxlj8vEv#phaY2P;X0eRi>E<Dq!~GP16vXZaN}T95UaYqlKiHO+H8dF+h?@GPtF@tc2_m_xVY6fm@~eDl71{k?f#dqC+YE%ID{}R4N2TW^<-A&p7QHXDysadaXb+cJ=6FF>R34toZj{_=Br$tgAV#BVcQwYOQa1{>reH$V1Fj+g^1Q+hn=jh>OP4dEH`os4sQg0Q^Qq?1$eV-lOT|65EaWzWk?YmM4+T0<UQS2V<&z<vUQ8j7Du~N7&iygv(VPpGbwVO(^x0)OF1pPo5kLN(I~4MPXBrNJ|(f&#v(SgF)hw=^Pgl|*+)^uU*!OvkSxH)Up~fW@VN-8PawSy%_7(m>=Q1A@Q)&bAmhopg<2bp5qU4;6V{~<d@1Z(;Nkf+h6)br<ZQ;!0fkgW^-h-AUuv9<HvCQ*18e7oq3%y?LC9}GA`n8rb_ZW>H&a~(VF3axIK7aN<;<%TmO;y_jVa00&}u!TBHBP>)I(6p>_noUcu2JD)hz!|fg?4nWX~N!`L88)nBnpzGTX65CVI9iAM_9n_CU$N9D`u|(MinI3<Bl`E489_DRfiA+d)RlSyU=-q-+v9r_Ub127R-N6kV_`!Z{WHa9K_le$RutQxTIiT-Wzw30<c{y5p7!1z`r#Cm=QN_yg6T>Fc4t<Vp-$TNm|~I*y`N*z9*NQ`eM9h(kMIh=c6eBa~DiIb0W1vLeLVp;BaNyTLtVShIajwZh8sn3g`tu>2}T|D;JSF86PQhNo>sxoG9$s0<m8?dVc&y5|A&s%}R>1=Oe=Usk00m)~DEKjZZPvJ8c}3cT#ictO=@C=GfhG&UZnHpo02CmQRI6Y1C7EX=8F%3GoMd6|8#aMW`+hJF=p-++Y(5jeEar=JVTo*n8pr~M%o&h6BV^Xb#2@*O4}1_26e?t$>0l08JPYtSx>i5-TIw`=kxKGFW@S&U#Y)*!!BJJ$xM&DfuZdu-YP*MA#qtFd@}BVMNf;Z*=ZdH^BHDP-poa<Q=+pB0J@OzlWW>zaoHFFvOX>f9VW8f*9*%-%V<6k~`APT(wnXsTDt8v4<U2WP!*8zOf-^%;sd^u&I_XP=4SZr8RM5CP?`DDpu-0Fx8c`+DJ{@JV^zH5;c;Q#H;i?V%nNlrPLk6{K@{ziY7_2HY&=3UDiKk>F<>DOtb5;+3iLyDZ`EPz=JQ>o?B<-7$<7H+15oFffNkl)Uvq6Po6Z>s5ZZ;Y5R5;ZPrwFR&?L1u(_!0_z^%ZmR~wH1~u=Rf@|WRKWv0(!=A(`WZ5@Fr4kE)Kft6JXHWZ`A)<?yh)}w(qVBMnRZ}EAy-Oc=d2Eyczc)n#CD8VV^7m@wwE2Xz>hn`^Zeg4ykZ~+u|<_bf1>F{ynWk%5cdiR!BzJns*`V>jkN)>vC7cK7&6CXc?9saPAL<b%4%n7{FZ9F;ssw~z)W%{vq9MuzP<SlmBbDx)U<w%({h;s9MX3n!WbNn(tIBeVi($9qt2*{gimb$m!L{<B^)PSedhKW!(?51iZe>|8rDG!A#PK24XZOg_!zrxRq29iS`xJhmW&3GQ)m{CDQj7L1rK=6zL|+Od)ho@=H?f0esCUoP{cZ&2`d9^x?0p|L{8TmLI;j&U8DhHjWP>w=k*24>{zA0gB<inxcZUr;Llzkv<HcTf)>8;@}%lFXiP32=D0}IVKL{=DX3gbpAFEw7OUL)jMJ&gt=+cx^erZ_33LH{WY_Q)qeI`yefrs`M3r_jEX@<?2Q*!Tm$i3<9_6Z*iZuH=nM~s{G*6*dj!+L-`2&sZk3bFKuB>C!;!J>BEW$xUx3=%MDN3s-AtP{V!6oC;L>`aexM_EynK0^Mm)P!6gVXbQ;gVmlX4F|X-HPWX2bjPywAM1rs9x{`NN*HNx`(J19<*Fa2dr3DJScsQ3H0X~S9C#v8h>Jd74ok^Lx;-c(|R8BF{oD~>Ag+hB{4^Bl1uUo>}l)7NhcEu+aKP3q<x;CkPY{#IQe-8I*zl|P2<f3Tf|pja-)NEy(lW2K5k8tCvdu71v!c&1RkrmB(~^uAprb<-kw8^hkVwdE0rW1SLB+muK3%9!@Y&Q@sT%pvMpUHn1~z`esUM5Q|Mf!J{6+9jY!zhMkLoyQzMUJCL#8icz6`6Kf?MHp*1dsKXJRu|8ZFZ)fwlQDL9{%c%=80_+V^qCE6RN8il*iU6=41R+xr+_Z)<!CB2#+)d~%1GkG_Rb&or<m+}}>!(;$}m_Yty-M;2f;#1}ASba0+dKoNB>KIUep&j&K$<b;X_zqM!+weAjsT%LHd=p{HgLY909xgnAFhl^F>^?*Q%qYZulE|lLm!Bxc@HES=+2_lxGC*`mvg+JxX;LO)G%#{*<8Fw_bso&%2ppF$G#Qy-(7@gP7loQ5_QZ$o6weDD=Z~UXzobXb51}!j<|%@tUW)HE%nVGXjz&>R@yrf{rAL0s*l$KMTKXnXAgJ35+Uk2j7Y8cDgFU$wk`Lem=O}fsZRmtyVHZHH!i~dOF;>#dP03QpjrI5ELAQ-qF+yC&YREykpf`MS+j?GXspQ^jTORPhJpoWM+0#%K@?1DS7!oYV;XjUuG%F@)%KFyB!LR{xGd9Kz+J(Uab<s)v3d%w#<QA*<LWWdYug%GxAw;eBz9~{T{7YT*!-pZSH)J?f2u2-^7H3$Av8}g#_lHoONXG)>%Uc%PO=$Xzz-<qg#X%RZo9P1uLnr~avhJ-9L<<EKId4n8p!^Hxko7+}Dh(p>9O?J$uGz+wmT?dUp{t|S9n!p|RO8G1ofDi!I<eOh+oQQS24IqPFD~MV!yCo%d2$3KOn&zlR^?8?`Z}X=gC=*4I;*V^$@YVpE9@b<wbf?K%z2j&3K33;b*I-us~4zmOOl)<NXtXdEbE7r`g!*Xo-65NKf74$xq;Z5>7`?rpanD6!859Hd@0apbl7iYYi{x9FRQ5EBix~lWg3EWqC`R$dmSuTE}vJdXN<jcB)#;Jjkqg~P5j1WxOEM)F1Bc_dBDW@=f6hG9~<@b0;)Fh5vIi3x#Icg!~GOc9+54_3QKo?!<+B&>Nj0Q7iwu><{7@aSSwFK2-#Auw~D#Oa*%A0LK^1J0)lb%m=+&ioe2I!TE;eT??Hjg&{&*B0(V?!nXXUOkV1)|Rb!G-Q+SiQ;FHeVmjtS!5z6+sNe4DD$Q0qA$0<J}VL8a4jCeO|z*cxG7V@$XD{1FpsOrq-izCJn<-SJ45Vu#NB`gHUW~me6vOJ#Y5Y7L|y8{*b*SH<MBqIh>UK$sWVKYZ7HN}1kLEyizx>K8`hf~-TsTJaWH~uY7fD_!!_TK~y6dR2FLu<X*?qaZE7V>KnzUWw&a}}-Mys@$>0KnAUhfQ#P?q#1`naN617Me!VQ`47Tu=OEKp~jaDCq;w8Ln{S49^4HM5@H2>#aV`<$18SsC)kA}3xx{PE5BRdHqP+FGeM-*o^)TJXcRHy_lbpSj@Co$B#to#hqC||abWLN>fj3Y-tfla-(uzgul~j{pBf}#BARgX=&k{wXTuI$9L#KOC3zaZl%0WLml04Dg=ki(J((2u^kyJTkgZVmJTb6^g+e7ePaV@Gh(kM!&RCZrLec^SaSM~3kiPSfcZ%=;4T$D7&=C9|y;1dc0LnX;vH+kB;EmxI<}gShI4;3j!!BqgN*|ckO~KS9x+?AmfG<F7_m6*FG9+MO;{Azm$HQ?1h`EPoDYR%16_y4*1H^8QSfY(Gx>zba9a^p8O5maxXY7dcd?mGUQrDeBDf6T-VT^z*Pf(*J7}#ux5u;*H83lF@3+&E><(dLt2spjAl*5wy9+U@IJ8F2es!8RLyOeu`b+C}SM}TfPpl%pXlZf$k*H>;EGLF=ZW2**HkJUIzJ>}ePY(4`W>(sx9C%>OG%+I#DAs_blF=J39L-se|#a)gec<^uK3OnOyw==M^k7)9LECJkiKp1VazCh{$Ba=C<SSI8{<aP%5OoS%EqhN}YGf6M%x+pPBB47QnjiWHLPPU;crU6E4)hbGQx=F@`l(2!)TVdHuzrvnwnqM$<jA~z-3YuK0_6UScM!7p~io&a*{IMh^gU@g)t>^Or)N%8VI%FXfRabU{P4m8wwb3oj?}yYkJ}rf&GO%?)a_0^*4Gtmow)j)##M=KePfK{o^*O=8;6g^7qBNIagZJsC<MzRyeOjvYDFXr*T;loAj(bhqtzPBG&~ZZB+Xg{|te<+A_A)O<aE+4T(?vhP$kEp@eC|sI7vlNqIx<#nDtco3!pGn}QviKr1^5BNkTI#}Y7{L-mQ18Ai!~AY$_?I;0p8pQlklI7v~}@Wt!?`57oc^hD*!-9NIu!Dn}P=lU{iDQoB$6yiIr_W5^@F^qlA>|bBDieGi@~%|4D4vtywv{nv$RX3p3iA01yl5ku}EyVPku;tF==kxaQ<j+@{86xwr<`2kkP<MAZUZltkugMQFuuV6uQ2|K)bVjDgk=MX^{yZ?$wui}+t@mXRQY^Dd5axDq2>Qde6;eiXhn3sHTy6s45rU4~{v8C(m-OJrzHX(D)k(90CeIy!q~hVT(P>*$9@V1VIH!Jc#-Dy%pX&%?kD&vkln78rQRG$K%<uAk<?Xq=(=NS3a~t?|Ei#>$1)bISQ9ZcPM87`b8@>F{V9nup2n(4Cn|yR&w96q{6pU#ZU$O+WKm;-So@_*`gWQ4R&p_#N0+r1+z_L$<e|_-yVcDnfGVpJmc4U!ad|I;Jsx6YxVme3d9Tjlu58R9q7CUG1=D)7LF?Y$b5}V2u=zL2>W+RYmCeXA#1&%b;Z|^rJ;$4Ma&Jb+Fc@V4sL%$HTj!EwHy;(DbF%zGn56+TLCgGG~*B>;BOE^hizETkU9Q!ns@r!m&|>W`6!E6_p`)uyWTE)t<G1grfts98-;BTHooIhuhz@phiCW>Z#aSnYONC?nTyA7m@uVb`Ayfs3nQpCed|ujRutp2B5bb5x}1*=>H7fH4GqUk5lpQo~8LdU$)VtSNrx|YCNV~a-V@ne=_+B;pd<!nT;`&Sc*)(tAlq&mB`Q(k#;uwaklDowp<%+3Rx-v=DQucZHkTpytHS<x4x!b-vQGZ{5m+qbMQ7G^wkigl2{W2ycT3>)q*zC5)*=wCvnu_;%K?t_-ay$7kp`>D*63gWIa=ri3I7a^4ZF?H|=fJD-_ha0}8)=NJKzKHR;1J><;L+2Yx`uA~*6(%3)@!Hidq8bR!lq(qfUtjG7~p=jfA+dJsbP0Ik6)Q%WhNl(Na4_7*BFjpOLUP6USpngmV+&w1+C*UE(q6&LPmxjq`sTu0%&I=q_Q^+Lyka-+G+`uG~M@N3_AYtTal^^hJUTOpNtxb$%7;V>{TFjNHY#-qHvo?W+54Sl&b8jfnN_XfoIh7~9r2Yg^70|Zr=h?t150YM0fQW+E-4P%W`I~RusM~JlOjk8FR2|>p~hOlU+>2T*f>?8NFbgT@I1V0{?;oygaedLqD^2xARr{W{?p*A4MgNFxD1a}rfGL!-n7ZD*L6o`y$#t9J=Kp7h!y0KDmz~QnOP!P#vR60XS1B8qFv|y;XU_c>IN5?6)?V0MZMD&mx2*}0ak>Sk@J|eheT$p8+l4KZ!w4yI#KIh~5|2{5i<4k0^|Lj^L(`3)z6#p~P8#*W3hK;L_%-@(V-#6>G{!P_H-S=keoeeRY>px3v$^D9q**Dg$@xPNXUn-~TE_eI=bZu<CG1pwpZRV-^pXg2h8-J>|H~Q<cX8Wm_`Pqueys>8P%=Vm`*-#M`_19aM>ApT@XJY<)+w5fQt=P<%X}4FV{&~srHJ=%Eo43~csji*cj*Hsc+V*RD_G=;{=Hq^5r*=N$cGhJZ5p4KifgmD^*!<OIju>%DLV0}`nR_-u5h3t-CLm}6V<`?8m$_`Tg8QFw{xY)lj6~)^g+n6)!6k!-iE@z=h=7{Zrk&t6eF%y;)lmV02U12dEnAJV6bQ+M47m`3D*S4MC~RC5P!M53g9Q}>P$tn7RThN?5s@QODimhc7y|+aC^S$SQTmLv1%+jRh)MtoKt>_}rvN3944<_gdxjDiumEnrN;qKuiC8eGqC)cBlOco3oF<3GgGa(3iH8WqAc(`VY(;E%U<xBbL4eq4z%XHq(1#R;TFN4-X0y&jsLO|g9#<;0jguE7&SQm=z&e2dAPt#ak;}ZYJddgqD=dx=hdK`Ef+XaiQ_V{tmRWEd7WT~?auW@Cv3hn^lWRoL#I`uBM49lZ)TO<xxjN*-WgZZEFfV1eoVj*7Cfj_70F2)>oDEH7>S%AE`eJ$-O}{7SYArKa8!F7-+~eM9GELd7R$Wp&+ob28`0_^?NzrpRU!18@`sYSnB}oxw7ozSYI}s%^6L5eCG>aw<7(@#q5~+=zKG@pf>i5Dl&1v1mj><inT*4JOO!K?AcpDU|7>vYWZjxd;+qRnK<vsgSM8w68?JIF%?#he9`st4^bzF8__9!G2nNWv9ne1Gft7VfW)8}zAr4N0r(sY>fIck29TwG`1b7@c$sEb6h&bW4(B(6(;*2qwulW|y{%7wl@l|zU|{m(r`=<CuhSJ<-dCQZ5j5iC_2N|B@=BBV`vYCn-eWR&XvJkGVvMbgXHH*Rr#i=rk?+V`Z@b-9}*^8khiGI#k28%84BByRP*F|XJEUfU0M*El5@5U<u<b<FfOHAQD$U+kGrTNQUT-|tLT{e1Y5S7u&IW$fwPdZ&538YR(y^1uN_M6c~eKfzsX&(9MTwe#4r>L`7=_wp077i<60V)!d4F@4p>NoyyEZpv;!btUH9O-Y&OQg*s1=k?;WX;vx8Hrk}45{b%f3%GJs6ls`n+tOZ0gKiWhMI&yzcyrO|1WK7DMTK+OMqD_tccoXeaf*HQ(ug{ch}T<+dZlj@PoBaN>!d?MqHhsPQzTJX_qS}7=99CiNg7Q}iMpevTX9z5_A9ma9z~Ld{?bQr)yZ%q*O+pD>MuIYdQEdPnm1qG`&FLLoK8kB{-dq4;q$5g+u6>aah79?j8AKr*}u>UaU2cTooYX6(z|+)Ks+oLrFr};J{b@~nF@<V^G1EM%TQ~D=x>`Wx8?2T@6MU~3Z@1NDwGJ*0tO2rL=*~y2oNApBuon=K!Bj&fr1GE5J(^ri6|2mD3~Bb190F#YCuUKf)FJju|PqD0W??uArdW^5TP((fdmK<g(*_-00IM)X+boJ6o^nHoC6-vU_k>24jf1dOc4f@<zR{cKq87Ph!BY)6bTI!Y~!`=>zn^)_nu{Mcjej!!&=)hccpz>E4Su?_=oDhc;Cps?7b9<bt~s*5uJP@?AegVLirDKM8?xZcYjZ1ZBd(K_JbCkXfs3S71udc*PlvG5FnsqKQ+b!agH1^`RaGQyY$JtIlI0*h}krXi{#maKGyPjFGZCly=i=oMU>hNt6QFDYr1cc^!vL#h|BR6E$hr_pR<uQ7>Ju8E@nXXp1H`JFGFsn|2A@oBDF=S@mIBLpUoi$#1kVT)N|_A*&{DBjG<c5ficjbK__y@I@e0n49h-7Txk82Qr^|fe%0`t=bE<mHhzjmgO$oBp$r!slqr>oN<_6dp>ZY|YwKEHhpf7MT}xf;ntyUdwPm(uM3HjQby?8Z45V=uG8ZB39SX$9A);c4Ys>+R3md}h-TD(Jl}S$gJJAb+2m}wLicoAZ(^~3Q^nP5$IN5lJ2`~=ksYHLUVbr$0)o88p00%<{A5FIKY)o-Knxvi5L8eGM*$Fb%+?eXvUP~M)I?g|QEk1tNa?HJ+wxIONR~~IL7{_&G6gK<Zz9g@UPZ1lpU)spn&JCR+En;LyZ0adBG;&X&hQ>BZv+P6B)%0ziu0ou?J9dK{*VSQ7edFjeZCb&YqQ#|2mJaJ}iOu-VzR&Ic<WV&v?EB{OKp8ZAmszi&4U^~gjj{Im9C5qtb&{qwDyFm72rf}~?{lmhHkSxqncVI`AblOD&&O?uD2%ftQ~`yAXy#`4D>31bU{GeQOotB<(8Yy?It=t!SilE^aUe`ZMgOvp7NE;qNC!e9o0;qvhQfsqTV9z65f-6xIS&Oyl)%7Pgey2vFEZ{Vn&UF3I<i9!7(@zALPaS<MN7jOr=EXzGW|k9NFJbyyj3pU4;(@c!Z2|GWtdx{<4P(mYl@25F(<%8;P<DtJ#T@`ry5yCsBZQOm1xnsXh;njTm%9HG(ml67FqxV2xvm&g9JMJbxro)UlD2|)A=AkaD&=b^FgrXWJp#MS`T*_4Q-nxwsjsAjul@N^GkHvB_ijpRLjS9EzkLNsLHiVvafyF7mnRj89)8sqs8@&hGMNvE8&El5F!giC{aWKZ0!&02U+v-G_}v{(jfnSyX5>9;aYz8_vp}_oBGVJcd?lluho>Y^+w6x9U)7m8JvodV4U8ml1x(>YqGWt8z1g1oz3d|J)$GRc?l=YmsW`^*JQBOXqrsgdD>`OTWgEjVSjUi4@Z)&ZTX`u{!b>qY^J<E{g_fuslPNS9$pSU8@jHZnYhoIr7!eoB00Jmh0SB*!E|smZl|4S%hSi*QH$rvP^Gwoq(g_psKyaCRQr+%>*%{b_M)dYWvTh7f5eql5BPY%bWW4h+S0-2NVi7g`Hwtr<Eg{Z>`7dG9F<&@!wj9IQ1=`UM~1~#NH~@=6vekjM@DLQhkW+<dcT$%3^TU$ta7BdXNt*M7sScnKst7IOE0N6<~@y;oT_o_4o(C*y2&=XDXJ<yysMP=1LC2`_>QgFK1+O3k!8MiJF3X|x~<fmT1MKddMyvLv1w>Jj$%Yif5jDe{FH8P6A6R<kwBsDwvR;zbL<oIFz#GKZRT8*IBM~>aR;5xZ8{u(yI0g;9{u@sv$ITF?jK_+&Rok;(4!;|hOBrjKrHt`(ecm+32J#MvsP4amdsoJ@~=luc84SF)cogs+t+^owtP;d?drax;nb8CArDKVw$#k`I2CLA`=szbJ|1RtJ|zC^V%?u@Icqyfscli?uyx{6*N_~Z!`IXsN|~xzb}ODpZL*a0s0nG{j+mEmn=>i3lIpoy?rO`Px~j_xm#*eF77R~Rms2CJi+LKuUG*59db!BlntkdD=JL;(;jcw>#*e}@j*Z&ViC{Yqj0bzS_wx1MR_Xe_MuY6Q->%D;MLThJ{pIHs%U<Sf_J3(7{diG~zKxTcqh@$hJdCHOvu^k65)Jg+%v38`Uzq8@<E=t&2}RH}YL6=w5h>c`W8OJ%i@wUexX#JU>$*;EaD?T)eFUoUk^SM@%Whq^oC}+3r0!Y{(rA<%>aqKyYlDON&)TpyWHaF))FJXb4?Hk|-u4+P=k`c{k?~~lnwt;u#a*m`EC+E!AdChCL&A%v>#;<DRA?H*ilk8N5FN%m#{Om&#8$<?c>ZNoJXQOs%3&GUTTs8xpUuRDM1u$e5eE?o3Q!^w2@+?)n;{Fkco9OP_I5Rfd~W7u1y>`bWF@uJF_rZ@qulL4`N}UvThG(^#6<}VAdy05#?$9sNsHsbdx=BI<77ynWKc4684-vVXyGEk184$*C_T05yPu=ouQYpi)-P42X(J|m)SU7eVMB?vR+Q3_b89xKw9!+R!rUe<m}>=FfUvBHMEE!V){v59R7+_R>0?7m^wTlR+xzAyZ>m?vFSGbf=1ELeobqDKrN=ZgkN224TV%Ydj1)kkDTT_06#B7_yRX$}YuT84?&RLcb|aeKe)^fZc6nJ->@dx0FU1zmEZ;vj|B=yi5p$i>u@RGDGVlZ!=5FuXZ`9mfWMxL~zgL&FP^cN0Gh)HHn-$2;x>KP!WCBa$cz93;{8$8E5z(fizq|-be#s|k+KzCUuB4DiFbFwN1%%=JC^8z1QdAND;yg!Qtbg$`V`lzbhiO}{77?857qX0}DFs7jh&>es2*U&grqM-JDP0>A)squ*;>OInY`<l+t0Qe2s<V==Qe<c{K0{ilWGzWp(Or+~<WGg5j+Uq{EDQ%%Hq1T=kQNnA2gl<9(s+PeSeuX{OP~yl3zEje0r_w~nvZiN7_8&C+2kkJc6}6bFUJobb194Y*|HaRqTjp^I8lFf5igM?>x5eZjDv|-qI}d?q;dY+79Y!$t?c(#{)C=QPcs@b@?>U-$-x4b*u0F~@-eUN+DwMWTG9OVJZ90dPQ`zeD-?m#!I(P^a~#W4vazAid2Noms~w+-BUXNF%56EFYiHGlgreEFjR(T8G{R8h?jjgfnc6m&)>tD&Us;V)xHQpesUIP>Xt6g!#5ux%1YgkHyiSG5nv(w&U8*Du0=bCToKWxY?Na}qJKyz~DGQR@+=;ZH(>{dQYLDgrem43dV{IXeR9GN#H;FY(zTc-Agp>Yu+MN@pwAQUxqNHWZ=YOy%vxBd?3s({El94I>rgFVkyK{e2VZ7JkwMXu}N6*w&b(NBBJgPr;er;pbkt6k&<6&N&QXOssN=OrI++}Qdq66Yww)<(0>CBI6(Vw-}kHtq&Q7L+G)NwU|@?k6Gl8jKlh<op??b;MGB3+xdZB@%{Lfs0H=z)TW1l(w9jj#7{$7xQ-GDe0en%>vB*#+v5dL07cYpOHxHGLfulX0T+J#J`z9bVk<Y>*_KOb}0-JNovv{dR4Z2D{OsoXhHd!RU96eUF-ylSQT6Y;5M|8Y~os9q}6tNZ4qAveCeVjRqEMG@t=xmZFZUoc(*6_$<{B;E#QyP#cbDoVdU!4GkENH?B@n@sdp%r>0E4wU!!FcDWVR*O%E&vNd2DO$U0^<M^Y9ERrH$_p7V>KNBAtFVwm2rLR&D8o1aL_FindY-t)=RHJihIr|fnQ!g7Gf`GF%8bt>;TQ_VKMCCUBf+A=NwUTw2$Y`scxM)s_OJpZivV?awPtRu$<Kpo4l8Hh^0S68ukp>PNK%k)D0i^;11rnqM7)+7K03s|fkq{w*5Q#(+G6&96WlpF}9(S@07AO#zcutMd_`!7AnNHFBspfU>^US%A*_+FyeMb47oS(fe@dbC&u{rGi`QKV{R=9W<In*Ynqs@z1NOA(|9zKem&G0%ygotRp9KL77*1o;nPnGC}#w=A3f(S;G_g|xm6mdVR7aEN3ZL8WP=A2fE@Hic87cLw}v*~a&swo<-=OxWL$k7xU?Gu)_Ew^J1Lq=#*8;dAnYgZzje(G)9(Iui@_hY-}^!j@%b-Erii`eM}s7a{wbc&U&D*y-tL688$KmZsPlS$+ec{m&p6gjOQ<UxuT%MQe&I3*fvfD&>>0z(QA2mk;800052=XFmh!0h?3N^r5fD*aLcpZ2&V6W&xPcU2d~3&1|TpWjN7cfK-b1gPs(fbgiEi+?5%=@ujpQ?eJ<X4u9zseYR3y4g!x&-gN1M(~8!|LL@9&I61`vgxIf_PV>$0SfJP3)CO4v)ndonKsYVf5@?&!>4>po#P^jO_{6A{BqelE0Vf~)ZH-`g_F-rzNC~nbHG=+_e?CFa-&JOobP)B2HP>oUE;RqEy5}D<;~SH^+zvlShgd+T%Y?&H`_GPfY)bgi%`#C^2OwGW-lqV>tIz-0pq!_87!#xP{}U&Nv~znnCrYf&6=(EHk|$EX}77)wJ)z_`kq>zO7854=$bcP%Z=A~WTvZlo2%8Zd;V;ZKk8lWT&pb}n2BYKy3|GC)$sCSApfG<+cL72IYQIT!G!KKErR3k;lw_>i7v4(*(d01lS%w{hs~hOLl4PoYGiILY74FtRmi|S9;V0JZAB7GOuxhSm!34jY~vX{&=@lk2#zo2p|F@RQXb^jtC-~++Z1dBEZVmjAc6L<To1p3o#IRanoye4@>Um5<jcCS2#2-Upf4U{VdOu15y+J5%GgZih;m7(<G_Zb3nwT<E+u<AfOSSZcdwMLKbBBg7{RR~cR=NGtKJCd=m*j5_JCr%-2hsh>Ie#fNPUB5g<0vt`OGRVNzN2I%ggwgu|uUa89h^!Wm0~tRTc#5Hhy`+<Tn+~zBF5}3KG!OUSdIYC89Z9Ub8~yl<j@h2VgNaVltcRVhp?zdpm@xX1@I_{gtsl({0GOi163lK|Ey)t98(zNgr>Mj3kH;Wb2~?Rb$I{RL=ktEX^KPQ2<~XhGet|$rr5>M3aih2V0*C@o$i*;i{Vm<As2kT2lxp4e~nw2c!W%zxP3Mw=E%Nhk)R1&pCs7gs-@q&|L?1`YmfUgII!%p*lWkd>04tiIToX|B2V^IP;YTm$D%xnRC|3S5$dcmZpds{(sCVWSzxSh`sp7@JaHs2uAGZXZNkGy?ca^#RJt`L~z=JBlZjXqkz6dLoTbUvA|BtdSzNX!52>~M&1z?3BqeVkMEX(dK%M;_sjD&m}FK#MxGyW#eV}fx64Z?xywD6;lNSanx9!hX%EDtWMY(@hup-u3y{cU1{6~8{o3)~8!{R-r;b$ORhW*F5xbssLpTKzrLpEm0#$rgpc)9m4wn__HY>@(CAx(=$whZTo=#Lyzx7t0jnuZ78a26-<CMxU7c(4$AW2(7%Fd9VB@3^WQddgFWWHph0V!vUW#wEZ#ww2MV5FJd;h}-?i#H6|lAZae39d7#*kKEg9C^8r@VaAQFAP1cFMjX^GxZR|_wW=~+AV>uycFi~2|Z~G631a)Qb3mQfAU_^dqgWXlk2EX{71IKDVkUmkU3E;BjvF=RM<88wglaiVtZQ$kQtVczXG0)&|m0iw7u%4`#A+NXi~o<mXprAm=L{n>-#C=KN6{x8yD~~aKFruu5UCDtaE$gjg7U1!C+alC+05@{hrct2W?QhS-GsMw>|08Br_4jYGuPd|50~koivm$c%^%+>Fv?RE(?t0S6~Mt^z%!nsn)z*9cV6A=3o!CngVz-i3I--O{^U-iIoD1M-{E994lKLMw4OL4U6DfaC*x@+Tbz9SFbsYaj*DJ0fRsgU|VYDR*9jM4SF+9vD-4|G~lfyf1Muf&l4K5JxwsHI9ZLM)n$aMn55oLI9S<o5)ODKak0&S+;Td>QpbgVn!1n;26LNyVuA`CKL=Tw@MxnSEu^m=3^Lvs3&<;$CP<^bnh^wsDo)Rf4%hBl0^wji)mB#SM%g$H)-+OkiH;LxIyf9go+U>rAf^zaYgKX|-hVy5Y^DI0*AxubTvh_YfN38QN|2OU4*rb@K2uD)1IS%zg$M_zfe4s2%rWA>AdatKiE%T!K_JGi1_(s*kDZoCB83u>9AY6jPNOa*^JAH-=={aj&9HK>xY7aT!r#5Gb}8H5CX;ov;JF=uhph~}8}2d<b8RDQd0X6|kUV{z8^B97TJ-&i4v|DqrYsZ&GL?(aOQeBj0hTOMPrw`RfdkxN|JFpOaz_Ec21q3}qGu6;@|q30Js~q4)pkhBixu{N7#zA}i>evdaH`IUK)<n_8p69}SBm<F2Nl@zy0V`fF##fCFKesK=>qoOM)n>mrG<XAQ@WtHvRNp|G&?^QAP?cXM!yX@-HhrYMYPP0olqd5mGq4ul8H@%?CzB6ko1lZWY_2j2o@mAt0Ot~J-supMaV>zw|S#}o?CF=)^qFElPj022KHVtcAO~jk5*hZE9KQ2P4sAm)J-l9{Q>9)i(gjXq_Ma+<8-Sg!xcAUB?azOH65K0)A$LsDiCaEVsh1Sa(E&-7qFpF0k5<FZxbshn=LTH2<5$C-Y##a<-`4*GpmT&U65O;RnO7`glF>-n^e$#@#~k^u}a>1yp`>pF+`lVvfoTvyz|^-V>xk7|JH*{(?Q@~w=QlL3>lNFf4)ZMROzQhSOgYZHV2<+7m8TGO32|<;V6Cx>%*@jOivoSS11$ytwvfROg1QpN}yc&RKuMlz`@0O0AY!~bmWR67<9^Kcj@>9h&Zc8Dy?#>K9@`6Xa{M(1;US$+4Cf(iF@~;z%>m@KkuQjV;v8sboeZEyfQH{1Wn7|Bf_Iz43q!{ui#>#7)xNMUyM)ED?s`hrRQzNpuAs%c14pOeAml1NPEzxf%d}0Lc=Kl`QqRkasCfc*-7*!SHG7ftAPJ-!VzFbwWiUM&{W6?C@_RE+*)b$z`CqJhu;K|=EWe=-OZ}CUHqa6DIvdvi`izi*O8kpz=K*WRDDWYE=WO-si(4;X=o2UXf(YEUN(E{@3c!As#+}NxOgO_iJOGARm*!H<{gzfMv069z$C!%#I;$JSvGuPOXDlt9t|K$YZcZMHIgh4l0rLu8>ash)#oAr{(Z{y@fr}rxB1|`oSE=Y^Ds_mr=1k0!}nB!&AXW{e!NJ*kx<Degx^hXHe(=_EU{t#;cd6u|5ItO)fbXqgKqEs(^O8z<HFFT(zb4{8{zv{_(aCE>NTc9mTy6(B2rs%Br=~BZ)A?<{VX!}V)VHs;jE>oQKl|BP&XknRis%qJ<JU|qI#T5uAX%x9OhXv=YqH@^rM_@0{6(=uY}GH`w4(zJl_jzdk5IIkRlL(pDs)Wnv2Uqk}QSBpc_z*;r@bS0LE<ru&JA)egV}-?Y7?Em#b|kGkf7D^J)yl8^DlXC2&KOUx_yMg6+?1togbz49!#f=f^?i`uPVmv9HbA!m*c9s|X?^J#BDRSdMy(3Kb%I1Y9VFvj!;CkFFLa3L6)II+FYVzKy3`0^-Vleqt^CB)NjWbp#zh8nK@tfeN3!3XnyXaUQ3zP5W5LY|IJC(((S<r%cmiVY=`U7RxxJ@L4{L$0^>m?0EF>9;}Hg^Is`v((I48_<ugu8%#Y1nIY?d8&i0`#S%tZVHqTlir7QGs_KP!6`+3zFm?JYQ2(VLIg|VgfieVIv#q0H%>@w?>~($uLkI6mH6txd6M*^e%{N4@gl0Mz6-9=v9kswxBhjYzf@BJCJekjmaZ7pU+%lmm{Mbc)dPz9ICdzf>u~>j%h{DhQ8v41V7WRf^l*QhvltG;e1UsM3XfF>$cjHV%0{P5euwCa0fus>CmT}Gcl9MOB{&MQA0<_TUGpzE*om!$)5n*a5Hlh{}x!Vm|DcnrI^s0Uhv#w^w-=6)Ibq&3obK^9?Kj*EQHpQXb6bx#bMz2aMQcF#ZmznsdWFx*GbZ=B~<0$$xP0(K!U$XoXKI~GZv_aS?Vb~G*O~+GC4|M*gA71y{WuF!b2S0cfJkAoe08<0l$sqh}Cb05=w7X3I>&8yok+Q;L*$HZixzjC4;xu)+9DmRok5U8MZ)I+@yHx)uzf8B+;yw=%{X6%BN~6_ZDtXJ{)d`03_w>8hDK}~1b&}Y^P~vQhlNbt2r<0wFqhWNjVL3;)#}%?OKS<ZVdWIoX=FG_NP>3dOSnP^NT(hVLV$V+MRpL6;)A+)4V%=L(p@emfCJL)>G5wTjC{%u{EtZv$W4|hcpzAT=ln@<873i5%2>??uI*mo$sss>Jfh|X5Z746!t0HPS=LCj+3;t+)DdIX0g;>k5A*4kx(eZ#*zvC}(=waUquGu&U_k~D@d&MfWT77!CN^ccGt%kkd8O8%hHwB%l{Z&nqKjHGsSWrekD1KtLSFE@nsy~-QZ8BR==LwvP$ise>*aA^D{dk3P$|E;=d!E?09qDt6XRpvgx{H4d^^NUsuOqs1w!R3!GX!ABXL@K7Ad)Jis8KUZFohDZHaTikdrojkBj2P6!If0sa8|`uxRlk8S=}M`xSgQ5H_szyQ)0*KWva?O+y{2|I-2$38nz6q_`T02I*>$I0!oXBRb6hS^*d81C@FAN79$g|U4XN1x{3XxK+6Tj0u$<ZwKzu)@;R4#Q!&y~U=re5CLUa-Cz!$Y^S&ZIIXAF<V{!S`B#DIcQmm|FSg4ee-6fc`gZ~yqp3gUd@)c)q2p*$@SV(^HVz$qFx`%YYUB7-CM=d@RoaSR;_BScPy6?C+gxMI81GjX|Pxklc#lh?s6wV`*mY-4md`3V8L2));w_p&+pGfYzN)j_NdCAf(p>7@!ZT#fPe{H|^q1W?V1#7BFfuT`}1Ol*-#C=<#cK9;aFgw<;+Sa4G8osF!jxLG(DxhrD$-RaB1Ine@gi54oTzAsZUGb#K?z_^=2C6oVkf+>qX<S0sHqY{i*CJh2+b#q+J!9?f)Tw|O(HRvi+l@o*i_)J1e;9~zPN?g0c2e~F<bGk-j7?}ZcVxo%nL)Vo<_m>hdeeE31W-6BNb(H_#?O7!RX-G4{{K`B0N#%uOO+-h3Z{5*frD2(P)>Vre46bS7uXLR(!DCBVEGMv^y;S(#TeS}oKEa@cbZAfSK$r7I7xPZU5PWr7O|v}a>`<(l$qIENsYLCaO5Ny0*ZD)s7NFW+MOFgVC5+_F-u&cSdWef!)<uEvJQh+?+le)6Ac!tz-L)(t8BUB^RI+)<9WqKpxO@VNhZTFu-=iwKUtD+b`rS=&My%=5>`L3W?rGCTnl=R+ZAwb8iXapHSpIyVk3mCdjeHomnaCfD!+F`C<H4A2yo@aRGZ2QSH75fdO8DF>g$%wW=EJbY=NqQNb$j^T<Tmoy*mIZ0;Oe!d?8>PUpm#FW)WZ&?+I^dCh!RJk0>gJ;m7wT+hLP~aZ<$IXFlq@**I+7e`&CU4U+SekY$K@TK)!U-`Q{|vmcA#%l4Wsvb@9I?I8O1l1<7GR31^K`7;t{*MnR-bO{(5SH`5;_F7D~BcKmtm_vbTe5T9UX~#nLoN1C4)qubHF-l^s+6dWItHY0F4kHm!8&If)a!)e`?#Jm*I9mnY{aQQ}!ARy#or6PryR5=9T8}I)Io(`s-~(f^a7~YXTNm-)4#Rk6EI*bnS>K!uJF}x|aRF=qC@1}h9`SlqQHen9#U~Kj7UDyV+3G{)*iG@PhP>n*fTZR?k~ZW+DD@EIcBMCnroU-w5yAk`FDo=`3^@bRvdb-s+G|9~Z6Sb$<-u|%Cszu|^{0Y#0bwP$1R5324uiKhYYBV-pe^;}_%RoVQg<aHu#<(N<qg}g!<7v8maW!Y$y9`YF0Q1q#e0;{p;kN;wFcFEHyaUzLRC<)Vr>F|=CgC^sHM(Z(%;=JTFD5o+X@$Z1+N1F4EepKaRzq~YIAX&@zc&0K!;K?G`GOl>R1-N^%x!a>d+2gjXEqN!0-m*1($QzKN1Ls$fi)RCK4<b=FL2>$)gKMXL}4V$nZoy8C7+VeU;x!`;BuFkg#S3=8<x`8aj5}@Z_FJIxjRlLQSbQmLJTTZh;zrDAHP2%q?~<L&QSPmSKllZCL--_(YUYwbctoH@}K*0#!c7al^YKoYNxYd(xTa`}s!mCM_N)!2pQ~0rSFRTZEpVQm7@w*V5VTSo;6;!}Sf~hHl{FgqloNs}+lot#8VzG#8m>swjdX4L$O$Mx4bfv11~35VtEWlcTbyhvJR}6ST*F<|AZjs5bdli%x)y=6P&!;16rw_L~jy_<5+<i>Y2V<+h_uuPi&Il&LrmC}tseUcYs<RiZ{we=byDnMxviFDDA1Pag23)}&(30bZ;ez1K>~c5vfkS%<FiU|BHq>wN=a^ir}UPBeT~95T-1Ahkdn9xMETfmNfJoh_STR)}QSP;|~4-p)W7-ELr%+5o8>?$43DE!{AKxy@U;yVQjJgjrq3Qnj*A*Hd>2E%mf;kU`5e|Cy~nvG1B7GKTcUB%is*Z~l#z!03^$f{novUvoNr??6RLhKMKFdtFNU24m{lfc&D>Ffzi>;BJxuGl|Ex0O{5iVG)+x&TpKb>`ZB2@@*~HQw=*ev4GBIMkjh<Pk|wMtN@^wF{HR|Qz&4kdV^@^rGe3!`>-Flf?8XWq}_NdC6IRaw~YuPd^=YjWyaD{S_qj%5wfP0lF*yE*bIaXe(nxSDHY|3FWJSl(sm&IL|`+YM0%oUkkc`v0?w7l3bIyO;_uU~G~^RTvANB+cje1vCoM-U`a(6%t}6ImLU%n0-uUX+icgYh%mgQ|#T#_>CaA7ut#b7*Dz@mYT(nlV)ty2=@qgZcw76-Qd=o>9q2VKDWYW{x*aWzz8=__G>CuMpl2~Df+7tS<y($}#x5RVOcB|c!H9m$zQSiAshGQaI>N^EP_|~FEy93Bo+|%RR0g!-$cWrqHhyUQeh2Bf75*{rl27z)+v&=(7Sq;KSvIH5#Zfh?nCrd<Z5>o|H8gn5?S0LS=CnFdR&N>u-A6$K6piK(<;J%>FN<@Cen6<Q_0<A&n(|+ims`ZyqIhlhb9kwxT_?p+`25_DC&*e}*$jJ;^1MRaO=%hes2|jp}^TIei){;kq3TPs*#OY!pbJEKX5|u{tLR^th;D0?6-G$(FnBZJ9QBU`DLRV}SP#?UMU{hN+&KZ%aNgpn+nq&D0IN2+sCD1?Q%2*ddGBxWj2BC`c7?+;J0sHyz@GHm<i5!{l7INZ4Avyi6{gmF5>~imF$XJRqM=F;};d0V^!jn@9>ytE(5Xb3UiX!a8CM!?}`}k+rj=*KB-XhFj-hj->Qd>?pP3jS9okKT;$-H5|42=CJeV4MgbW&om%iYu3{B0*HHg=n@;{tTvhXtZJOu4SFET>f=Z)M-Yq_0>=;kPFo-*~72jgAEX<e;@i6qSHTpIr?^*)bXP|Iq?0t5rr<oyAx~Z==dOPv}AOsAIXtT9)6CSWlhb#08B_=GFMtey9a-9JqahDMnjbLT$snPB@iNUuhM_&^!(j&_0h*<v!EP+1D-Sqii_Cs%fwoY<0H7Z;Lz6We~hwWuOwUE+Y{);I%ro|3@^0>bf9gyQc2QX%PWq{8cp<K;-_?7-={X*qaCzvl~D{8ZHAWQHfv}`r~L<R3@XB4k@P&>_wEzP<l8z@DPOsz=UbbyR^b*S2P)>B>UOj9xpg=dLba8Zp4|$G~|L<`cyRlq-|wWS%-1~*@Oiyo7n_F{4)s~5MerNAE5GGAVsrmb94Ip;*%x$q{GR`?Vy9q8%H#UdZ;iZOJLAl>@a%zm)!4@bERXoM#n}=$qS*TdTZ+O8L`TWqJb`^siHOnp^7<B{z4XSOio`O#sYrQee7#myhR1Jag7xs@SGo)Eq|brZ9+7#u!4C`sl*KnbtOsig8gAR_i?7dBLFB-wo<x{w7YUGHLZV+MzkhI*Jh9$Xc^@`oe>GNv!JlW0gMy5orls4me5`J9za|dVI8bTjSXbska<VUIzwAM*#{aGpHS-%5)E#cHox7pPuFOE)COX;_P~_Mj0SpGaARxe9vV2GZ3|Bf2W#ZJ^vJ<>J_Km?Q#E9PL@&ip8&c5Q58r~yj$`cx365#q@*cy(bhp4DQg*=e$G15<BO47Zebe;O@Lr+eaRRb4iqmuv!%#r_>0JJFIRH89r5gigPLxhs5tEs&Sk&tTTnU=pHzQgIx@R#G`j=WEY$zzqWtYtPw`pMTNB&58ZBy=AOz;HNF1#0k`04JK06>b<g1gEfqY)ty*5{g820s4zKb(y-P9-qRvnXOM&l6e5rJLEbX7B;ROLZrRdh>z<o>5n)nVTMjuy6L|sM?MV3^#z_|JT>No8c@AQ)Rp_%Gl{1qSwzC-E+5a`@k%+TESdY|4{ttJ(VsWMW-*MLI%$@eIIsz7vXuM!U`XZvhgoq{n{YXw%R@%3c1z{zpCUGFw{q#4RUuFS%#05pz=WO#=0ukQHylE0jy*)TQq?1o_kpIu#FRs|6HBJo$+3b<z)+&>YNedoj;s8;0QNrx7pPc{e?5SM`?oR)*M7ABqwaYZNF$QQ9Y=aWL{y^x%Uj_APw54=yrZmo>B)fo;Bpx&$VJZA;d%IxW?vHavUdnFH%cKd@u}ba=hZVzbw8eB>o=}A$8I4iIWNdFqE6_rW}pZx0238Gd(+5K(YB8xKSp(@lEs!UAdbnAvh3oD1T_QF?V)U{-uNtWZyYH$+HagE=<TjO+ieDh@25TvSnshz|BFRuLoUrOU4jDVwMh*3%#v?5!tEwSYRcde@5B9bv6rE$e!NoF1V^kWu@3S&26q4fC1KBR<b$)Sn%`cYXzUyn3#;YGlOOCCZ?NDnw<!W)x=iC>z~(0P))n3<0ZP0;diM}pQ#)G%~1Ir{;+#gx2&MCc#Bmc@+?wJ*Bz^Qsw0ZH^xFC>w=YKpEN*@3NW&X)Q|?Ofd-8m**_IohP{5H6#=QhEi_T=l2Y$<98b9x|fViyfO2Gba2hG69%-pI5kY7sn%gva9-g!0Kx68gDmq9rlU;{mh>@M`4mvWq9_S!dXE-+ZHS?%aDUvAynDe1iQvl1RQLCYZMq95C!^S2tR=lsvu>gnEuv!DnVwGL{fq(r-^8i(3*P-m2eweZ?EWi-zg2A;N^u~H`<_$e&?^vQS!>C&Ty(|j%ogloo)Oy;+#uH|b;^GF0T+BrHH_!?Xtf`CMkw_cA`uJL~e132LwmJ+^yFO+k)?!hHn<!LR^Ev@z|b$~wBD$<%Xsw$G^L{FL%qMqxeJJ~hNr)Aa6dnO&=-4j5vlndo2ba3W&UUDeMZA9<{aej(0IyFYrM<ER##i(*!h0^ANsoA%f3E&kPV7`<LNTD$QpHVyrjWaIwe^1!BIl}dK#&2#7W9-3X0DHuEU^~YQPR;2)iSdIoH?{~k$WOvi3va?#qt5o<DiP43xT|$GEJ{;P(rE7Vj`Xt%IfT<lp}nS*q1agW@!F}yf^4;@6x=gp%*iXt9_+|AyJ@h3Wl&O%oZ|XB$YK^fQ?~9>OEEcoS2#YirGu`M<;{Hc+>qHa76cAcAxj52G@6OH=OJE3XgPQfSOV(gm28@h_8C4AMe^lNVHN_L17tVsL2kYf(>6}ryHENbu(b^Z%V7%)zAH;WtcnxQxfeurLMWA2BRe|N2fG9vcmlN#+PeXpwJbKK<K0k~>D8`T-J&MwmO!)SjUxKNgJgDj$&HCzq#MdvS1Z6U0Y9VIkZ!}&jQvS|`5?>R5}d`<pdGyJ^IE!Y(rV~Y8dv2dsb7I{kLie&EilF%0u11GWL8FLcBP#+z$XpH0x;Pu+n#02pBLq*Rnjv+W?w)8<d^_f1kV4#4OzkWg?cEffYdL$-v`6KupmF;6N1Uj)SZ%xQS=C3eLr@hE<tW5aj|7cSYWPv+$w$&96B1Ra-W-W5u$1$lEQ7aJt9zyI4EnLzC+czjE&?nzF{-YgHxO=yNTAC4oSu;h@=_Bx=aSGs$LYifsov=4?r^l3g;|rltzqX1KW6z`(r^Q(Dj3*sj>9&AAJ8-%had5Qzi}FIS%tyXs^j9tOO2cT{6Y=4*81Xjd<?ovKn20jp}s$DZYQQ%^mbY{FmVZ%tX;%)<HTo(eJI@`xRb$XvADOO(d5OE8#-y#g6#>nfBcK9X=(<U@lL?uj$^8EQ23HHh{#E0i2m8#{Q8ljBt)5>phv7^DUTem6WCx(f?{9&kuN}69Qqc>J{mp2Y{q$u+q|X6pPaP>JFz-oSYAVdPScaD@<o2nICH{bb&}9|GnuP$R+2B=8}H1Es(bu`F44lmL}_nv}PkzxmPO`RjsqC(&j*39JPMcShr(Yt*(OLD<xfKs*#)s<x4a4UfWxIvBs#<^eI(2NejJvN<6=kt7Qcg0@jaavikJbf?Q*5w&O&p$S)LYJvZ)iPqai*>d#5r8Ap^-h<s1lWeoaj?89RlT7~>zB8kl~MXU)yJRW}R{Ib>(DL7o7#tEq;`i1!Mfp=GPso@p+acz+WUDRSmnCbA48K=2_C=-1_<<?ROMugX*?JQ;LIwF?(QvW`<D{(F}?7mgQr~?sF%D@HC%f@g%hk&P&d3~W1>-n(}+@Wr^_5ZLAyj*1!CSi-+{SZVbA=c4wfag1IJZd-$I9{jS-xdS6bcv|XvBW9>xEd}0u%3MCiwDgI90^DxU61~ehl4oDHBcGC-E`2HU1E9w`V#DbX3cc<3+8!)#wuxF*N0Hx8Bfd_5-;;CxZtE5KOtWU1~CmQ!=I>}<HvxfU{A*$rK;<+LoGN%OjP=Ileg?ve)5i5(XA@uVra;o|0W8ZTn&7^2(^k2DH0@%ZjFK2;^}r9ZZRuDih;4DgU%;Faq-aKgdu24OF7<$?kuYqn6}7SNWYXIMjaX>^AW~}H5x`6)EHP67WvVlQAJPL#CW73dfb~LABe^W8a;yXB0vV@!Bijy<)v>i^OrK_Vc!2Lq3yo2A{=#E&8ccE$rE3Ww}4Q~$6xWPH`TYSPPZw=SUo3x3TzI`NU%N%FCUEU9R%VwYKcAggb6Y(PtETr9!ETjeZ_4aD#F{s<Kuxh!r#7=TgoUJ%clox$(~Hb1B+#iLQY<Zgf`3xvb$y<wR2c2lCG@PtdmS_01_=<5i687jAnb`p1#H6GsMHgz&<#519*h}WX%p8yh#9c{V-#a1(Xks=Y~dBwzo2?3zdb?i`d$XQ4kLE^SQs~5W;(lGt4=E^qBW0Xh!$_Ea^pa^X}5hwamsKrQxFUG<oV=#j}03AdGFicAakMtDI(Kcd&j)2OK_^qe+Z}M_s9RQekq)qXq*bz0%s9H1ogV_<?@}<dz3{-l7pHmxE>NacMhgoH5cV)5}mz(tNnH!6AgjAflOGH~-Lj8WOOo#jE?QoSdvR)*=83Ui>0SvNA+!M6o7Q^a{7Bv6gp+&D*mrN4BZ=D=-YG`7ST}4w~2MKr@UhEI+V+dJ2weVJbM0kEpuUIIYDzQE<a6H9(dX`8xNUz|2~^dsYi!gQKbJEb0;X5+^H~9O9mu5-?r*&c9T?A}drZkIpX~-EuhH55IOfwJ8Mu+}{#HYCt24B1#P0<Wu$6yu9vkFn>A*79v^NSYC$x*eEU569s+%*kcou%@EwF15Nt5h*9uNFxIY|2mq3hQ=$t|mtfPcv7?=}1}=!$(PYYN!1sPp?Oo8KK0lC&Dw}ljWHGC7a@{7~&G@dxC#IN}gRzv!vRTY(0N`)FW)>FO<(kUpeO7+v`>sVBF0aQ{UXMka1}!23U4pM;=mN)VDLHt3A|cdJq$tjD<8HMr8nLHE)_V;EtOB-_I009P4^4KB4Vb7q!q>#1EebW*5DbU-2Beqhjeyzrt;iB`?MYTTvhQ=f+t|De9I|k{vKe`(>0(Ss#>3Q&G$9w>*Ei84CnKtkQozOlt%cN(?y~D)8PN^=^x`0KXyL*@m0-xzY3#qR`e5Z&dQ&v+&vbH#%yLt|(L~10va<veOcveeRr<wr7E&$?&A`~x(vh&l6Of?_x1<lDMN(toml|$R-%df7L>ew0Hd5{bk!9V=mC$mI2qos(K)12?Y74eu#0Ky3k1!gkw)Bj{R3z_}J~75~j+F^I&zU_bl04{DCWpT_IH<C4+_ZTvi#uwm9u{5s1=dE3xyrfM7lUIe$fnGh(RWWQ+;k|VzzHjKM2)8e=t4L(A8~3V5je!wPe1T~q4FPj0JN$>%e=q}0mHU9laHsYe?xfE;F}|cu2VgGa9#6n@Bn>&rGWVE4yj=&L0X=zDBT`C!Vv2&Kve;r#4Q!-YABj;3D6_ThvIJ>Wo0Wm6OLN}#yW7Eux$!v{+H7jOTG)J(rqaSAgJACKERqsy?ul~X+&O5bKdF|!HYo%Tt#QW;e(Gc`gV)th<sY^QJ&K^!^QVbeS|%TA}Bu#P$T6)u^UVi`KIV+dh~W&BSQ|26FQmr7l{SjKJ1*I7@g6XhyD_j{fk$z?x)^cF$&DK-%~XPl5ek)OKDW@a61&3(|r}N<4b-T0^I77931;}={($fqS%Y9b|oq8E^geT*|Hx@t}@BF(SnBQq4*z@*x%lpqe3ODmV-+@ZclPrSFg9lgBlBFw=_LE0~{A=rnaPvzG>$@h4QOT6L5tjqtCnwMD)=V{Bar1ZAS8U!8FHVsidO%*s{smkfs3ut(XVICV6#K&?*w#l+#_1qH9o$p*WL~XH^WhYI1wQKqzCt9IJp2cBGhDas$3jUh!X@x)2`5N59$*PEeSVg03KtXbmJaj(#uVX4sD4(5Op4gggesL{2@R^L_<ZY91=A?rj#|b(uy6?;rkhIAunIq7=`VAwOl2xTDm;n==`OHb0#o`}=u3#CWzaWA>aZTeK{PA=vVo>08W5vZW2QL6$<HmoSO)OzDn5k9@GF0}r6V<^TRah(kM975irallh0@y-}Mz1qaY!pvl;kFy=t=Oqq=Vn;K2Wsm&<3z!BcTyi4lzL4qaYXNWlkua9wv<5@RbWA801U=;>u-X~(9D*ULu)uwp`4(!tT_q`Z)4OumcB4ua1g3%H2Oje-0+^+;R5qLlj3J+$ZeR3H-O?UK%%2ID$TJgOYfN!!8Zz5kSp^1vR9k)+po-q;R3099HZ0C!S=;rf6mNET9K1-AWBz>r^Q2+&#NiIHTT%Lz^15rIFWK(N`<A<x7eLt!q$z7?V76wMxH!T6+WnQVSb81u1y~mnPmuKu{n8O-4N;3s*&*eFxblg3zSu&Adcaa$$Lf&$_14V(#+*`j%={HYaG>-NFp5+}E5VQOO%iw>uK+XK4hBL^73PeGJq3Q&xBUi2xv&Dfa2Mu>Xl3pS*khnp*ZihiU?o(k&w-;#VlV}ephiWh0eNY8DeOrSuglR0?3wG}gJ(XH5vO%<T2=%eD1+i;Wt#US`u8L()9`SpV0X-PI73t4F3zi%O^8@XnY#1DA4tjY0V4+<(SuI2huCOV8&J~@@Ss#;4X+ph1E=<IR#<KEXa#Rb$XO%txHK6Cn2aS%JHl@%-n_oZu8avGTzBX$qHEVDrQBr!qPvCr(U;qgF{%K%2@2}>?cqUkou+#^uPtd;P$q%<x@?K@N)bKvpn7)S30l$g)K~>lblBOvZJfDZ=VE|ztE?CpYpR2@%m`=5rDg;aB^0Ok&zbZ+hYCw)MS0A7HDC3<9N2-BG#rt<v=b7w%kPFx5jqpD@N&&q2^vd2)e%7yi;E*enC}BzmoZWhLa{5umO~*lQ7Q7iyjBlPVdfZF%e&|c1>5>8UA}-pHS93fvp%LwNOnVR<28(WslU?RL$+b6ibZCVr?i)e?K@#+?90LYkf@8$((uSr8at%!oi!Ma8PPy;PVaDQzJ(5pYg=$+Ef0v8t`MQC>_hfqI<l|G?HJmSVoP239CX_FDtNn+*xf7j!Vj4YKJ?HU@YuVi?@+XR1Kx#zBqn@vZpjR4v?^Vu-iqrvnN%`R-l002%qEAm}A~OF40E!$$0oGB0Q&=ENldJ_ce%$kl(*`a_WUJPUC^Aa7B%w>5Dxhlnl|)Y;TS)P#Ge&D=<ztTsasbeNNy=s<75$twfs>)|?4Cvog-W%CF(UZy1zZBi9Lf*_`~QgFMp@4#QYm;{)*9p#XIq0k&&zWE!*y^pu0Z#$kuO=0IFQV2ogDqjN*Wqa%M^YS5^O-C_&hk_>&A{{aAgOSB@$*s<(5E3Zr6KNAI(80hiZaQhUrv;$CWfwKPm-JF$vMI0_)A`t2GC7{^kKlPFjR9j&s{eWH!Q(xWN+{CQudsmcdXZEN$>4f7N1qlP;GEs=y!MCV;6z_U}_uEEko~2>aD;<Ir|6;-U=@F?ir{JR_8Liw7+`_3CY~@hNr3JlEmv@Mv)toO|%?1Y%yqqVhS~Q!j>#XNc)7(Z7Q?;#&v@^&8A4T4sGhMAmvJZ-;4eYBO`8zjxfkh_~E&U4#c^=@XKiH3#mgmlaj)@Pl`mAJM5CcKxEjeBX6;kRf1M^wX9WiFRIQKgVC{KEz@~-+0ao5sUYNhpZ_n(~t%n_Ni%tLcVl%ScEGMx%Rx5D8q}LcOwV|wY=4iY3M+-s{?uQC5d+*yvmf(3L@~ioRwbm1zn}>4A7b(8Idj^C^UfTc6<!SsxqWz2Z$`qY^#j;lQBEf!!tNM5^WVsPxg0y7S|Z#eFgRXNsiAymS+n|CnKHydMi%39c>2FGA#!Mg7EsK(^TfN>T#9uB}TNyD@ATY(N!6&1?GGK(Z}^JV^dbOY*S>lOSzc6R@&aeoRE?=CnO#bCfJzd{XPTj1dfe_=|%WmFz_)6qlV+^jT`+Mr~lJFEco-_u1X3I8*T?BI(X_nIQ9a9@dQ|S$3y#%TKQ`SWThe*iBI%Es8~T9>s#_{z0EzTb~+q^WYf96wLUue7Gh*Qh9~8rG}N$P!Wrd;da*7U)@rM~_zA%!X)77$!ZhQJX;6bOA+4YA_WzhTu4bl&yEx|YjR5$OEd)ov#<TLVY=m6!+^4M-jkium2jI6tEk0VwGoxWZ`v}v6pkOv{4dMfJSoqH|%76K8obL)qjR}ypgB9sNK^#LH%yN9D?)D-G0+Jy|ibtT!cBQ@?x2>Ct>bG~UTsXR2HE{fB^Mso!r2^YUZ=p>o7PWxulX0Vbe3_K~9_9Z0z7RSEzETooQZG&)8L?btAkslMKKLe-f42xntibQ_7By%1bV5$xueN4KT*Qoc+jw}wMtpla>}HO;*^jHdpII=M%Y-v#op-FP+#t-&BSut(ajHJV6Za$_Hmgl){ekZ(Vj*H697GR*S9aZuq{3!3w1770JxD@!x@{+O%i6C5eqOSlH9OKWZg1q_Zn;|GWq=Xkg@!DjKpw?3Zt<NtBCk#bj;0vJT;&nsW~y}5>gcpSe7O|@O~{#a%N55!1>Eu?Cxo=;+v@D6w@1L!JA^J)9m%+mj2fu65fulAp5X-71>-mtRK6^?neQkyo}f{o6$D_+_EF@xC*;Yk%adGcap*{^!HuB=L8y!-hB5$FNhP(7JVpq14AoI-0WV~N2_`m()R$II$;>=TZ35MS6g=FCk=h0#S3*t})gLZHN<f0Q9bnEq%xUl7Qt!@#<8iC=3`Oz}`%e)B?m`^HD=cjxd4MNR4KNOjmf2?>t6B+dLpxuS_ROCI7KcrF0F|^VV=*{Z?Hm(o*|PTV=1U#Oylk<@R1u_zT`GQ;=>Jz-B~-y>`iG*J*z&jAL8<!MCyof0#1Llo=%++x6_!aQ;ee~U>5yNd#VRyQd_Aj>(2r!!rEBeAvn~*BCIZj7+Fh@liUWZCLr8G4fqjd8Oww2sihM02#1F9mqv4UFRLB;;5?VQlgQO*mk`vss8L>{&)OG*3=~n7iKr-NLl7sqr2M(L0W~?StOu>ulXXeF=cp2R4IiLzma}`K26w~O$n)ZR9X)vm8jwkI?9WUGzSZs%I5)SM3JjN>*#AWhcI@F-`OKR^Gsdj|K>1L4?y9YDLSWwH8I}c|{tV8jYjbm=frhBz4`xlrhzds-t7i%_(isHy^Io3;?06y==GB#rhxiJn57q7tjZth}{AMSCL;JT0?5@{%{Z^0smEJpGqD#QTJ`VfPNR6HIzgKbp^@gW1D!3qsOE|=pi0R13vC(CqbZQB@N>X8ETg~89UwhIrE{cta)rm-lCxDbqZ8%Kin+sg=AuiSm<EAbKkhc0u7`t%Xb<9ymBFb(DOZg6Rg#Vt8v7*{2f41?4oWJ-l82|g5D%#zq~9NMu%j2DeZWV8y7CaAKm-IC4`oK79P)H||noWr;5xI|tK#Ju6z#NT0tL#p$Dwj4Y;=853V)zbYy1OpRk*~kA4sBE+{kVM@Q+ww2we;X~mhwFJHgxI&L4}D`A-YQW24@;~Xsyh8Zwbqw~>+UpI8@m4EdGFv?D6g^|ZZ*pSDXI?&LN2(tXSNXMXfzagcDn*D@mhN*G0A^a-$a5>^7i|bdSv}Vu=#c6lWC0L(+Ppjiu}YeLJ5*UAe)pvWr}7FMgB=>&LM=A1H24gMb%Iso%Q^n>!+t-Yb@i0q5@*)$Ch~A@9Pid$C=Ji;U3)PW%X*S^7t_+G*H8kmi0}T!pTe}Bpy8#t05eH^vxwQ?Btw|AX3Ivb|f!>nY7(*ISX*mDuYn}t6*m5q}p-PvLN9VY3il*pazO)1N^V{{~8=tkceW5=Q|m}t3J8t;ZqJY#5(fp79o(Gm#G?0yb?N#u6-w6-K~7mfhVIc@#+2F@#~2=#MLq}HhwkNH_e+1t9Yxd>Z5Thi2joLt-=DxS_7n>xTejvc<;DU16tMz_V84HSSK5{z3s&_o$AeM-HCKjShM9BAjs=|c`uyKDOYWUQRwbs*-m?~Sw7Tb;+FI*64jeTEy_?VwZyQ#`yu7hc$_!sH>w;UY-L)h>p+i$#<>C+IO2$z4YVp_=t72#+3KVbp#Huqz}oo&?9MstXCL`b>ygUYn*i~o1qJ}?W$du6qj7Vtq4Svn_OXUN)xE>~GZ+pE(^`?ijSqB0t;m58y$6i+oLixc9veGAi&Mn=k>AI|@082d&{_j7AEqceRN9&`?tB?fTT^kw885WXoM$b5MQ`VTPsT!;ox5F97c~DrX?zrj>SX5;e4ejSgZ9m&ec<hM*{T^~Mz{SI(rNfiu&r}A-<7(x)yPO##(u}CA=7|d13DjFC!LUfX6HXlQWj#Udvirb;KO9(HON}74J@AOQ##>g4qhp2BH<CF83}!vn8O4T7>Y&@qZCYWaj^%T?%K~==r+zR^FE~&2$%f9Z@0y<H2@Y1{1S-Pwn7G+;BfssnvrA7ykbT`B+)KRU{xCU@+R3_V9ff=wIeN(znG0iFw-SX3?s}11e{lLZ`*bUNkC!!hmPYovnp6zzZ(=4b<Bj`<Y3TaRI3;j2h5tDORti4u4j@Q!Z%yhGDsF^0x~LT>WCOSZ0Kl%ge|d2DT1t7ToK_+Vq3raPV8s7engw${FKliN`pg0WM=<O>e95ul+AV#K@Yv1T6sdDI{N8<8zn--wTuS5dw6-Xa6VC=XZCJg*l}!P$C7d$(A9Pg(fCS$0^>)`CkZnv(Y87xHvhHA2y1-}xRazGNqQHN;M$BfBz8w2V((eAtA$(PNPPXHdFSPHO7=~KE-2ChYO~R^mg#r<JextKp{AOk32pb`fM55=*&^FFwMHu&{UuP7JwU&JzPt(+0k(+mUz}(1BGKfwBIt?vm|-*$#1d$-b$DHOWBs{OKzGizrjY0}qv^u{7z6MSEUY@}Hs}6U7_A)ymo`#H5?Ptm{9DqWX7px2R84wuwkSY(GNls7jucl1YSQ8*rU4KJN7R%-*wts2PeO?a9x-vqGxINXBU!TOiBd9Pm*99Psd);8Hh6Yri0ToXWOsMIQ;4}>`r!l)-Xu*4JlrA5(Wh`yF+b6teHrMTNr<Zz&M%f@%h8o~4NgnSgCCzEFkps8GB(9cY(+3OwuOFrRPz=oe4jssQ9vm8q|+xN|CKkmSZQ-BAp|Z2=gO<z8BFpb2FVqs-at#U?iF;rac!R$0hG5Z(g%Gy%~I$tOR-xwV7^!9OC6_MS2&c^g?&RbhJ9;Q;P(@kaH&a$4(iq}uEePrr#I?M6C8;sz6QUMXwM=<R~CxslsB7}Rz6&DT}3LYcwEO6!?ghaAvSG;f(`)>wwbb;$_)^aZJ;nMh<>kvwZ5?v&if32o^b$vuG*Jq1`pR-5OFIL58Eqo=AjcaGr2xOF=bS)NPFf9`#*f$|H0h<MU;;oZ2sK-V_5+tTqgBz3Oj)6puqH+K;Kk7+Z~?iVqm<V6_BB7fYzS~**#DvoB#973pYWPz^l~9jMk|bpb`q1n}0zHwG!T5D7%X8#N;!1x)q<mMpBY0M}E)3?vH)(E3Np^)p1RhKwy(Q67IG`+1s@JkPu9$gSP`Km!b4zz%6G(k*a_|Rr5$KI1b&DV3J&C%$+lO-3uX)_bhvMb@wk50p<_FyhGx4dQt>(<Y={9Ef<zPHcUE^+1!cCGABcF*ga%f*_<p_Rxmdq?f7~HStmRKw?~i3YZMXbzJ!DBGp<I8>3me&><<gD^1ee3?mISRN4D;*E%E8NKEbmT;Jm@9CV@w~f`x?BY0Q=eb=EpsJ#P%9V&tZpSqC+Bv@6+$b@!LNP8^D+X9=KO{BD&qfA%0v^*~PSknp~SRjDY9L@Ucr0Q^9yzPtJj1Q9#}4W<!=_7TG_sLZrFC~(PrzY9Vjf&|41e{DDhjW|P<=h``B;`3}ZbIB%!B@}K-RDy`u478KcRu4j|%4|1=I<w%c(<;x{8HjkXI++DSY#n8m{lddSq_)j|o2|wu+1eU0LU53r;82mHmUK_Xt%OWD82oHRI4O*~e4dQ3ilwqzf^lBB@4D2T*rlMwt2xIlR~$`p+{b!?;1v}WL{NqQsX#RlO1%H|3nY579ceCl8GoqwnGuCDLtj!4eylbx<zYmS*RRAbIS!qrBUi>rOatrq;B4Hx{J=>qzO&-MV*k)SQcQZW3xE%(#y*hX{5D(BC9IIG2r%L2#&tmcu`ofR1BEV!d7s#533nJ&ZKEE14sSnsPqR+>Ww4)|{?SEBECq@OI;G89Mliv8Z|b<UyD`F8!ekrI^Y5c8wuTzHUOTBOKL;Q-dkgrIsNB{IX2UpyEG)b)Mg+9245)Ka&1;;3`2S4$I*FRNhu_4AYJAkoq!-Yo?oEc?JrL*r^c$dSBbJt5v(BM7^#~lyPnbxeZeX(@wRu3FfVOHaod+C;E1FtTKs1v5UttVVUx81w73bkDunrIWBXFHJ#G|h{Xh?`KT{oPygXIV45?^T0fed7>MH`Lp2sopSna^W$zl@->!ob-qu`e30W&td#;TrMJg~fyEuZ3OqU4I~b|2SSVyvGfcqVxF~JKG$Ww*5r}=S06Ixs#0r8GFQ-gc%)N6uZf=a&}AXM&$2d1Hx{MW(kIuUll+KAD+Xd2U>xv^ni1SA@KJsZ0Wq|6E5PLZ||k0j#0)quYi8paG+EK5G^^@%=AXiU6_I~DJRM_rO5gLBq2(9K<k={_;L8<pKu;`0c=R$PH)$^7HxP)hcp6LhQ_odS7pLEj?JTSqU0PNab4Gpq<+rBlMsVf%hY-r6>cf3vWjt?_}VjqX{IRHlC&lyTkZS)LTS?R1D{4)){Z{}0t5mp>EC>9#}{@TC6;=FhP54f^%Z2rx{m|cNb$hV%YamMW6uJCpOc-K2>Cx`g47;dOrzen6CuUI*UF!ki6<etO;DATN`j%S&b|Uk1!kQGb@jw}Y4b=ms(-LG*ki_|lwcEc^l@m*q|_;D-&{!w3R1H4(>uwm51C_9)Jb*ua`Ep?E*_qQhI&G)r<QR{oOa+Gt3bIt9tn2`l?A82<;TOwrm$@^!8k8ZrS~ML-HKARg96MQqL1UCx02OCaF8D5wqOD-OiB8a1Ie`r`KRHH+qM@MUG1uEZ!YPEPOXP?m^P%_o6vR7rDKAwdmR4sx`Y0zzxR?fkQMa*3!S~~<&GGF6^khax{rAvxs;CUM6QzVP*5^B@p}JECb9)<{}LDYF3Re`!<vyU5fEcDycPYE7BIPd|3vcoBK6!uMo=@L+zW`J<6k~f=4H4(QDfwFLX2FpbgMV41vu7k(pW}vu{gJcR(=4NJyomVOS7!xC4^>ofF&YKL33Sm@|6qa<$j^*h{5k+J{}y8{rA63EKbMYh2iN-O$<QjAb8Hl#hv|G@*$S04#*SU*7{<Fh3%d%oiM^!NNm_;H~DR(1Y06~`|fD69{o<|(_RcE>Oyu8HM^jw(N)dt{}w`lO_)%*py?%&F@HpjXv0fGJ++P7kheGt=AwDJ272J+H^gBk=|0e~E)ZF9_)>U9|6#ExR7*OaH8fJmnhk#x4mP4O9N0=wx&HL-$C<bDOt%xEK@&+JSa%^@J6^_rQ~CiNHbajt<OMkfq(X<FtVTLGGHgWzD9aUq%G&qJ3U#6rp>GNi+aH?}8<~d5FPOue&mfT|LjxvQbo%{y@jQS!t}oq!d>=8CA2DUA*Ia}iw$1@c`XRP+t-k0sd-UyirX!MG8C$8A_##oygng(Kb~EPELCp&ZWj?icM5i2!xc#vdjbCx~LPDA~1kJ6Rdsn7Wz~kr(P8ERgi@U@C%r33;ca2HL*<WE9$;D{b*jLiAGzjYFgdf@tjZZUVCb3+?{?#k%*X$BW3`CK$H*7?u!}P>LTyQm&N>rbyhc~w&$80_$H;Y*g5Lw}7v#WF{{PlaVI!Y8sbB9#o)lI@|=-koNd_KsELl@SdM;!!?ak<X~&q0_v*dec9Bxa>|l7WyZYlyQHS(L#apf8e=-7-{In2}$eF4|VvYzWg-1fYeCN-NC5g+W*zJ_8`=xuU8f_5@u3AA;7UZs7`knqp><ott{-xLT(FQIZCAyzi%)0=i5?KORY>SJM30;<vfPd0m+@B?z_H<2V8`+5BtQs=v|{rPBhnnrsAtT$wUUey3d)CBH|Y7gESt`6^;!q>)dEj<)AwM#LnA80yUy@b*%;cxc;%-pQo+ifpjAr6Son@zAGbROgfeJ4g>SP!uF6f@!Q3B+WH{Lx77XzIUz!U3O_);NDL43^IVC2o?6oP(wXd-jikafXS;D=ict=-VPNZ?Y^aub0h2_8v4ERzU(6NcYTV4g5Je`9W?R_b>SeBVjxh@HX5G5{<lj=0$do?0ZPz=<YE#vSLs&~q)?BXRxbt}Vh-SA=r?F~r~wwCRz`$!p1%GYcopf`xTul}df?K@iF4!IqwjiNa-xVe2$!p0B3ar5M(;5n(6MHm48&6gr-cdf#;lJ?JcL<_s*J+f5w<`1yqy7H?<&q4!j?be1eyNF9d#XtE6cYCK=7q=J&u|F8_Dv;E1&6Fa=<ZK$_tkTx%1g$BrrQgt~?OJr+1+GT~!i$@i2S#aLDh_x(32wm|3jjBR=Sc<}m2_+~G2!0o55($U)Q*^ktAH<DCu2RPIB&tPUK}100|<+<&KN@+t)G>ZOF`<&76+h+TRgs3HFQ-v}17!o%oCk{Si{zir-Ni&am})~=3WDBTR$vZD#Eqj@>zVR5r`GdHMoqY%cV@@S>2ZGI4QNzbNm45;fUh%mJY3-St%k=cx`bWc<35kF|qR2qS;p#z!tK{qgEmYRV9qWHnPFkYxW|2|sD`)%$>CLq*nj!&jUgAX(kTfcOPUU(>iHXw7OX{NVIZHcy9omvLyhMs~@*w|Xy&~oCK+#I88-=Megq&#046jH-n?r~PzH=OXfk)iK|?o`tk#8+Xi2pYxc3;04ODs71hl8*FYsobEw<1lHKDY_KBUI&J!U{U&Ll{&(q`9$^752fno(~)88X-)bv9YnIjS6Fh%bV4zSLkbsju_)*;>0ES2OzG~sfdvdCM3|o8)82I2Y$xRdg;^@i0RsTa4m7RJm17P@w$Z8;GT0?0ZK{26&cpoA6P|O%(lSNbxK4e>Y(pcStz~}XnIhe)RlILK_hPr5jCi5_50&Ow#PU4uSCfZMH~qca5#-JqQjD5LCKoYxg}v5_G0YZ<fQ;=1IaB{fmMyN9v8BriO|@Im=I%1wR73O*^e<dyakq|(5ULI}g8<S_;P-!=Mro~PGN5mi8Spg^=L{(e!iI>6ySSHBYl%yAnMafQAA_<(V4{<;vHInM^s3VS?clR3BT2vnm!tJ4kY-?_^G5IxMJsj?R3W>ZX<JcvTgUUwPMWV#+?0)Cs6q0Qjg^hPaWAE#kkYfyLA3!9R6#C|)$Sd-j?^fZ;F$aHxE{+O&PBUuT9ki%Pyd5!+!%WrbO9<-pexBm&YAwcCTY!Gc~NpL)>$EjjI~30BoQNs3bEjT0%k*n759bqnpUa%tkW#Ds(6S`a5u(d!xp50fd)h1QY+xJWbd2)(?;a2$xur&MA_*lZ3(%k6DkX7P*pVlN6on8&GcAwc3hIM#dDKOQ3XVfxI0YlK3=qR;r}PS(0CO!4-vPZTP0^rFZ&`-g*s}7$j>(}5QWdzur|JuX$hfFDcUPeVsr;p8D`#|C}BdnQvh{V=A4M_d**?g2dhEbE}y6)kHRlgSpewK78wf=ZqzOs7F}@A6$LT#<8^9ZrnMJ0Ebd)AIx9$itJ%Y!$Wzk^vDlfcevSb^p>TgAd-!xz6_CCfiV?u|WOGZzA0U{oPLGXF`_{s3${)VsOVu?eMpBek68kai2zt(GUKuKh14;XtQgqztA2KKs8T}1n1N=^<*Rv7z>L69-&05m$QR7}J4xv6FXf{knme+sTeT<X2zbXFl{6p0MQs*_OO;OFu3cJz$B8!X2Vfa2=slypYCWid1L_*Fo(538^PjzNChE$P`VjURbqd1Z!BsNb#MZlM><10vw-513}SRjUyTt(MdBh#fSG8NX%N#=L^+{<4NCbpM8ElR{GLf~(IG$<Uq=A}|=ns~1H<%Pwi&EHnB49dTFU1AV{z#x@wWjnlEB=UKVv6KGR%+2w(@@$p|%CMBYyn1MjG(%5dEi4erq+)LJ?l^fGt?k>&M1Q}ujK8)+diM~Ss7|haL8k)8VLi6=Jv`(XSbZZF57e;yQBcE!0wo^S5B^&s*>#J`!kR%=rR6<#>7!oQhRQwK!Elcm9D{YCg}~Lh)xUBh#}`F|0LTppx4XasEpA?D$fUKnrU=6M8i-B9Q$_MosYm&<`vof{1pbp&MmNZ&m+EBXs4ux!w>UM*c2iGKfI}ab%<mAd<jLn=IH=qKId8$WX-?0n;PbmU5eAW5XG?0>GsxLLm3+LnCfCCVBd3I|&U(<Ku3_Heh`2ob7FBLr_fPQUAwvgbmRIMCeURN|_u^6lpmPoV<|R*1gmdclhIZzusPf3Psuo3WtyUY}p=TkkwPzab8H9IFHlwe^-g!vr*Tn{a3+i_oX@jONalZdjtS5uQs7)F8hjB=IkC|kCjhsWc5z*8>OFIs?T?)F!5P!gB&GRJw-b>61q4!n8ZQm<iA4V^QQ$8Ez@gPEGgVZpw?g%;|kO22a<+`DMA*%t2{}T6-EuNt+oBQ5o4<dix0tuT;5O#A~SeL_KGygFw3(hd78x`RL`8~g2xJNxGq_S#}|JCYWw|PLNt03Xi^>OF&B!1k5?Qp}r!Ub^%=+r)b9p`7Iw!uIf1fjRxo2?yJgeD9l<@HjU%#<JG@6;7FU%2XBG1}Q>sWbCW-;-sRsSM{?${LC3gh;^t!$~$=nxVjAu(Xeczdekxdy8oJ7?pRyPqhBYhio?f`9KJuIVdAG5|Pt6ephkArt(hm^mu7%@%<GyAwJ4~ZnIDp|C53{Dd4%>K&-smXtWwU{8H8n6>i4=U>6f-%9eZ4X({(j{mKa3pF-vGD2?6y16ad=r+RgH(g;P-AJ;qjJFookQv-$~SmvYoWiMXC$i4B|N+M;uw3(|^uXi^}BjZPd0}aJlQZi`x7rRyT`c_|+>3C}FODV_Z&Xbeb7)^REqOVJBoev?+siAL(xvSWR$+ZasoDx9tCQil@sU>1K$ayd~Ib2B+u|#XTS7hW@N(`=-B5uCm@7w?-FzI=wY9CRqPeHnEj*Ml&#mBKH$;Y=iXet4%#?@oc(koA7!Bu?3`XJd7U`}tm-<&!poyHzKCi%$H_0@-j6nNYuzwwY40gR*~0-^~b;Z6#DP<&gz6A59@aL{nYGVGny8gqkQ*oVNQG16qli?~T5T2`G>B64>%edNjS>X~#z(M+>i)(4xtNGj@+TZQ+LRiP8C(c=`n$5b+vqP>Z&USb9*-;0pds+v%ZRPmxC-2>!)`tejFL1C`=6BK0B3K`zmbX0eC$87W(#TgAnomgHnTO#XV#TBV5WYA;k)A3$R3aOXVIi1U=JuzUKjg=CzRwd>{HnvGatf;(lhgf(Ir&42gFry374AQIDic&QAfj^~%TV!!HeeB3PNXQ;aI3#~TmyTHBL!fQ+R^aGEw}XU&JI0vXzsl_nj5P9^N<fB}4{cOa2D;nG7vI$ZN*S9%;AWXB$ezpSO}2bqn=E(_L}_U9S|f(gWj{TaggIeFv@}|nxe`o7^rb`0+dI9bqC)~1bh@q4n{Wx$z#qO9Ef$ul*V=_3ewR$c*9l=e=Bwmwv{*X8<O_Kd5od1loqR{VD>rMQcD?}T><bXKU%*v2#DM)WW1q^RzWOi?>E1goiVvPRTL2nNKj=sd^aWgSNw-b(Re?$?M4)s21;plEp&L7cqXZ%YT*>GQ{7Le?mOyY<>Uyl|OK!7ZhH_0vMi<@~K}1y=b%wepe<LdM31GnpnKYaC--yZOUy(vBc$@}FqU+GxUQ4<@>tG(&a5l&S+XbW-nljvy7bh}G_gWm&G@0cCrx|qtF0mEaPAJ_gV8dr7mbNOC%Fq03R);Dobznm)Qt^`rnbbb_1n*MPCRY3Y*X^l&Dd#eZ&`!fp;N2w0E7<hfR{I^#(Ag9xD()gUSW?`-(&qX<%r0+iLgflW2Z=d?$=r-LIuzxLztO@OU!`9o1Ak(BI48KqkJF0=C%^L4II!3tn52J1N}tk^xBu$C8>#LQ%P|^eoXaYG!mIab^p^MBQSIo^pFdb^=r&AEljq7bz7e7lr?t4bjfgUVY-$T5p_&oqh0=vM&4`&DJW2kKV&Z9q^6ut~8H|;HN2-~inDv`&$|L!7#(?I$1i0vmB^51=^J^NIHgEsl(;4T8qUtLMA9R`k*lpW0Yr^cgSNDGrIurm<in6S&Sx!S~JOG2fx=*K}Gjif=o-Zz{^%4;X$RC_g0xLW%?}^x}H#3Gbxa)w;g+*=-OF+~A^+PBArZ)w^$Xy8FPBj@2fQzDN9Hm85OZ)B$?~;>rBG+XxPRJmG-0oFm(3$=3tzor0O$zEqut+Y`%UQwcCe7_n;9)d`Fa;<!X_@Ti+)Z90tDGT<*a%suQE%g~#FGK4fT52>no}ERnkwo*K+NJ;Vk=po#Bb7)2y^F?;Qm>J<(59Te=P;d;L4Y<0Rv2<!4o}tk-Z&4qd+$v%<Qlw_(rq)>?VytRSc*h*B#4A!!^@&19wuqeK%~+(J0_e65iR7el{s-di;spY8YzCdo6^?*0~`6iCJlJpi2f<Rb~SfiieGQsEH0Yl0LKlR(_$=47gVKq42014s)oW7L}r6J&KgK4``hEH3|)3C2@}~ZVDvCD0mB*(hwQZj`J7Va2?AL`J4J%BLzUhk{#gtN*H?53Z!!{WWdO)(YBz=b-lpXytH28h2F!hBp{_cuKZ{7qJdJ|0@23XlMH6h1?(d0vG*KMwDhEMaJqY>+(k6H!v9Krckc=jdm~&C%!n@7v0V;7Ul{I`JY#i$n|ZTPCP*^CJI+DzqfM0k8Qp;<{5;o=RmoXt`6k?P2w>Ai5;#SY2f09LHEpxptCUF)JT$O|6j;Cj`=BEU;PKMQj-ZDeHB4EjxId1<^8PC<_kO9y<!KhKlnYSG-25_7N{Uvx%{gszF;k*9ta3L!r{Hy>@6fgH1VPW`4Y(*r2drW*$^X{&P2r}fD=87%V5rfnys5PtDD`9mopp28D6<qUk+H1iVTQTO-v9-8khgjV`#&;DryFEt^o&{^?9T^lN7!I;c?tvB@1g)MHulk4V8K-N0_K-+Rl&f?cp<W^-${JB5caUH%K{*CMav#2_ki$#*Z7da8Cswo$WL@MHez6A>*EP2RT)NTwGO?M|7GkBB&}W^icQELp^aqio>ykp2U1!h=Sn|-h(scwTWyXUW!WQ2P6cD{JNPOSuT4x^;oOv#e2~+`!^Ae1Vj6hklI~j>5+7fE#m^+Nz#D*nhM{a%sF=DI5-`NhefnGCpBvi-xLnZ^&#eE#&1XvaVuNDLB=|3i;FeO;f{g3?g8BEh8i=~pPw3#iXbC5%@!JFOG7k5Q<teMRh&|-8`_W@m(;tu$bYuKToAberpe6qGgIp`^7YJcwG=Y5~K(oq^J;WXjniV`?M=Yo5OR~eXyafzy83KY|DTVlNRy!farZ}OG^9KYWn!vkGQI_*W;sQZ8BB%<8wXV;Sx0iBgaHv`(COHbuhN60pG1}~}%>g7DLrb&*zGpYLn(>iPA;$Sd3s2|_@*msH*!*Ps8?>C67y&pKKY~#Qt$6-?rcNqw3Vu0iiyyMBWEe6Uz-D!>iHjDzm+_IX7~<9E()Pp$!mdVdsIToZ8-tsu%ImF?B2OleBoEk0aGrQFtbNlJGm})7)qdR0lS~L$=2R7dB{^d9(j+hl!D~SHLnH)Z(DNK-p=5kV#A%0E{Ms}{4t+f1R0K5wo+pld@@|x2r;+s1?Jn{WkS|pU69L?BL2@<TSlVAN&#ZWsLc=X`!XxqbWCE;&o$<;pJ@9cm_^<i%{;DjF;WuhxUeu}YV!b`MU{kiK2?=F&A5YHBEje2a$FKroqa_guQS4Nnpb(Me<6_r<a*d^nz%ti%%l-34qoiMq2<~&~ok@0-%Y73=*Bz2ZvAS6p*et?$I=6gl`AkMS*rJ8;ymHxD|3)j9GHS}oVP8&KC~^jek{Waja0lskR3RW5k|xCeR`X>bl>UOHXr@|oFfqL2fmqCO>jmKjau-=~$>n0rvEe|4$v81@E`N_m(P%cr%<oGq)RL97PlomSo{OR%)_^%mI>6<O5GI%OpN(U*&YInEyNp#U8n_&~^Z-53EgrSC4HT?${qAF)wc|LmQC+M$8qz5yI}cAXK$|w8Da!|2BcOUJ;krl~<(All>R0{0R#4o7C890b1ec{@c9ReVxT7Eut}%fpTV{4~mY_~EZYl68*I_*rn@l!hTq@x0xbu?95FBCCXlRColH62VqD>ffMT8#Y5?2z1;Lkj7uenr1lVm9jUo7|+aU9A}gW-rElm%D>hJSrErA0=U*EcY%ejN%LZ791~j=c~SMVX;zLDN{O+z3NR`m8ErBM@r!V!Td>^j3B5Ep@oSFFS+!N)g5d+iaD%H&Xxk2<od`>)}4%J@q8W$w9&*1*XsO?B0a6IqN-$lJrp%o^TxcQ{NVRy$^f_meJ|W1pQgb;kyJRkoj^Oa=3Y7LQm+JWbS=XrTudCIT4WyQ&oxug0}Jpf+bi7!*&H)(Hixa6jRe^fx;u5)kz8cz#@SYtFOEc$1n(sg$)%4_SR?Idof4|i{=V?VW<#@j5n2yy^PL&5&PG(jLD;s*-JlJOlJHUf>9kvaD>Dx-Cfz<^3=;<aeH<ddkb5#eH)8Kr*I?AJ)IkRFvEH1T*fLG#{B`6QQ}j5=F|w$OLxsOQu*|rOB~52nt{?Aa{(F0Ma0J@LiBHg%+TQfIQwpa-t|w6+G(Rx$UQgSef%P!C3gt9=?yO}@}dcA98}7I<aNEf7S==E|8LkvCoT@*qk_lRhNGGfi9OdkiPMA95g+#c<1?8~Nbop>$wN}XLWqaF9-~5q0-a_h1O#rXY0-9MHE|kE2f0oeQ#WIQz!d4nFa>69K_Pm--{hm(Dfhx<QOhGa(jX85BRda!V`b?Q41B_J&R-sQ2gt{!x}wZ5*HRR?igH9}G`fOY>-{UEucLu5l0Q%a_gel)n3Lp9L^<pgf;UpHtw(&JU}mGxVI2r5>m~gw{3A)S+y*F{ae{1Z5P&;Apgm{DaBVacrfHF0+gM{r7g40!6GOu#ZfH)JPM_2?n#n7!8*qb?!Y(vZ3^g%<%x|b1wRon6@rL0t`Ve+D^VB__g$aFJu%zDd%#f{HmU0&>D~0q}M|l(G*MlSO^AJCS&&$*tSSPG%GUo_3GmcA2`sO3<Nla+xBD~p8t=6J2Ps=J*mI|ic8xgu<u)F%?(?c9UE4I`k5-nX?6<p3Z3<mSkZqajq9;owL16w(L$-gG3b>5ld!}e>UOk1<P@*YZJ8jX3G65Rh}l@6iLw_~EX9N5gFX?(HEAk-*@D>7#bD(C{X%fCQs!5E{XVom4bxv%cm1#}||J~}i#dn{w3k9!4k5m=3r_bgpUf!{_vZbEYS-B91o=DE<QeMB<J=H$=uK;D1DuX5h^Zlv=}^m#{A;470K*Y&KmwB1F>0_)U?S&qx0>ubk&JQA6c-gjYMDFK1Cwg57mPLPyHKrj5Q@_GfAzWu}ypH;gza3SW2u6cVyji|VNC$iaSRpmBn1TDqBR}_RAV`e~3^1RVDdCjvh%bfr{gg<)xN{Zj64&l-3THW%g6}@6^W(opx7_iP|7-oF)lfc=%Epi8rdAQBI>@x?BAo;`Aa=O4DH){Fpb&09+Y2T=;K%;U7jJTiQAn9|>Ua@S5heLIH3xb5%SC!8#SA~w}u<Q3sL?$RWtkfsOL1x~wxn-nX%BCJK@lOh<6mmLTP6bW4Y$UprMN*2h;vhl2wi*n0N}!~LVB@W^EKjMOv2Kt?z;c3hWY=gCH+w@gS${Yr6*ohSPgjeTA^0-fWI`UNp{!bTuOzr(hk0)1%%quYmOu~}HA2P(inczAf*=J+B?aeahG`A#K%|uuM+I8a-w{vrV}O};ehWqclqbz^O$ZfnP0sK`F|eXKT-XVQGyo=p2e>2!!tUM_sx+N~&glPm95I9B$;I`rb+wryilN(<x)Dy=aO7%VV~i0PN1?2L-Pf7!<?-5qxriP2fUacA8i=?|cM*tnBG5ujBI_jREsl2sN}U(Xas--hB@#dMEtrRMD;X~++&q#vhf`jFt)HD1L=~2vlo|*(pm<2RyEA={%%{hGt((Ye&w7x!%2qm7ZKJ;;ixJ#T5P>%(s(uHegNaSpf?en~h|62*khw2CS*wT&C_14+Q(^E;MMxD3zMJkYWFUde#-S1>sXl<L&g-Xtw<``B3nN^8l5`Ji%vtX-bk-F3m}*ILP|<#_Sv)YgDjtH6Spp40NU?&l=+ld*3qumVWMiu;?+vBK7!H8-;gDBLr**yFqL1(2mI&S_v;~~}T7k)NET{}EZM^ls=t6UtZE8hM4vdqa&N{qd8&92u8r$KyeuFvIZ@NwzKecsD=*cl<x@u$jau(x9rDt%a)%yPO@+MXNSy0fgQQGKv;`TQ{j2i)IrL`tNG|!;6@F`{UT#X7y$0VtCjqHTrd)hr}%rt1;jQ-xMGrrZb&dU9S5-dKTmRMy_Jzl0Q+F&t?*R8Y;=TnDW^*?OG7C@C`j6JF-a9BarUZ`M;7la1?`vi_X?Fyixt`p<o1JkqY3y=VEH$?@h2&HnmTJoo;C8!=kUW)x9p9y@5Aj4l~ibfRmO@lF*XR3I?N86QYQDi<uG}PR&E4oCIXswyd03ef)P0>xjfpGHeEG%i5x=pI>Gq!s}1j4z2@4MhXN%<zWd^F!**InwozF*ml%TrCx@(hxx0x22zqa@4IcSagMM9c|i{?8SsWbTB;dQ1k~&^<tWAy4jW+HCToPG1wWw)|f1Wa#g{k&WsC^ny}#O&ulB$ghu^Jm$do@<7!K4VW?Wz(lGV<ju^^g&fHDh!M2D{pO{FEQtp0Z#Nz8hnUbs*xb+^Db+|E2q((&g~QV7MZkUW#{!rXWUM2s&O6!(;WidR9+iSz2i?Nkg^y_m#%uC{4c*ArH=urG*csac>pd0fAQSZ}(c1Jm7UJvT>S83iM{C1w8EqKQI*;OuAGR6)ffX{@^D0u4P_U`eehQka<EpI`V|bDf|AozGWJ7-=<PyKQ(*lwPzHD){CxZn{59baRv{ctil+oTsiE;^)gxDmpW<$VVW4oBe#o$=Q24Vt31f74)JPke(A9+soK7g8kgNp8#sPPge@;hUJ{nhX5!dS8Soj%FesOK3&0xU3LdR}+{cssyw-PBad@9*$+>+fQ#h1^0PcKFE6KR*iVCngWe+`<*U$rjbO!YZ`CYYPkWz0Jv9Fd_C5=;CULh*XUQAbBg*djU=t0wqVRll<)W-8mQDcr6E0?Z1lIQZt<D;rwXra#v{rLW=oRj@(XIWA%%$ap_UAQsrF!&VEmnC;CqMC;PA`(0p$W&}pG>+2H7v02%8>nAa-X1jSSe$R^FBJ?=;aNexsaC46!8Q&(qx@@Hlb2e(aKEtFY9Ye8nL03QE*m#UzGu#-DzxVuehMOD52$&NVgsKU8qNNio9kUdu#W8`W)J*8q|rhv}RUH7)f4gk&wfn*}S$FNj#sTb+jsv>o<;nB!9Z`O0ueMZtEF=cz;2EFdTubqbPN0Ec+hIWt_S4mnYbV)UuHWlzirTht>f1OdWkK)upmQ{8m^YRqA=yf***d>5}(6L1+71)v3;yDf2=a3=K=2#&cifobl9Y@K+pr4us)fI`uw1m0Hnc(OwvnMtL$yFt)%M6;`KoxSUl^EH$cjhz>s|?t{#pV?xTISg5=DA#^LKWjzGIcC>zH8eGRu~MhN%bEmJqP1!LF7pk5fMR!UlV<4!j551S$BSYE6LH`=R~=UfyNU0hLRc+c9jbTJvA;2OA~Mc&ed7})Hed(D+brEO$SHQcQL`Zmi&v)0<u6GA&bg;nEn$U)1Boe9%w6@pcpMqVb9s{*li4MZH)D|0wYo1g!c=rrcyB|094|rY;qep8<$*Eof|Qtw=XP4GP0Y#G$!1;+5J{s$$HO5fa!D8#|ItJdaS~e>8WK3KMJmYBN6=T$V(P@^LQba{xQLy=wo(PP?%rRrf1*a`oOj(`joN&=1=5kgk&Y8?nVu}x}O!3vJ&Yq?h|%;vfza{zOm&7qq$Ma^SMnJKTvz;wN)H$%Vv?qur2FWA#4&9qBY=I4&M>Hd`@eodk^}czD+<Nrd3I<%9D~aZ}=T*ZL1+7?*|?^2qg>~mJ=A4`cke}6K^M}2U9LYDpf?tjH5RIDuX+w*+FQxLQ6~spfo0+1VRuKlGaR$!j$<>*v6ImtpMKAwki1Hgfo|*zDL@q1@7U98(dwRB8;fi7JAStdw{%wwgS;E#455p&}|AFUqTj>r@(G$%`;6JG<-Et+EP*4A45yy0ll|&&kECVUFWo*SR;zg4K_NR8Yz!il7+CD*%5!HDz;~9>&9a(FkF`7!YNPav&k0L`XY^fl7S2&ttl5x_;1D{{w0$ZiAV(8jdWPtSqGXAmCpOgCDgj+K}gu^I{&mw#+*o|nE=PkXg1)1a)7bvl4&a>m__%rFS~)e5F}N{)|(Q%&;@Dd_8S@DPbFb>_5i1l?H=RXc2*j;wH3dgp}VU~@T(S~h7S;xDcL~A?T2|(P*(9F3CPKs9DO6;`3CIp`4pGH4O^KL?zK<^OR+NA#@1F85n@FNz}tLYG-s*2>G^uopMf8Tf_R4Q9HXfZ+(WC~E_5|=L~XIj$4S8GFeV}Kq|1N$Yd*q?TbOMk!*oU@uT#j2cDAs3ucnWan-m_c<b~uQNw^l4YXB+Be+VMsS>A`vcuqqzg&sYGiV4S!$k1=p9ub>gzuWvYX7ifbA3%7<vh6@421Fb6>;^md3(Mk>kkJ+@OFY%+%U_&OVDdb>KA67O2D-VJjBEfeU_3f;9cunl6t$i?F6M-WRgRR=`F3AkptuRsnWbPT-KZ&fCW-O~#D(>rb7xj4;8>@XthGmL@waJ^0N)HyE=$XP*l;Akv5>5}K-(%1XN66<Rc{}#+MHDj_xWW2oiz`BoXEeUUrW|GVzk$taTn~P+Bi-<hw~ceW6%>)Zj<c{qHDsg`$yS-(!bBm(D;!GsCsZ-;h5Fas_sX}$IG@*89soP*yx;5K>AT@a1<Vc2=RrYvxAFD@r25F@)FYzCa8@dg<62OW`N@-D9|qE>_&UT4ki7ebJY!;g^cpG7suNAMQHg89sZc2sd>r=;(>6vyn_NIn7k#DO*sL`w1g5r9F6cMavhpEFd_&Cdba=H6=>6cMg$F_`mVusG!V*A{F?6_8)${<cI02KUJKu7JNZIU53a&iAz(7v>S`o(0XP;hsh3$u4TH8ukUkrj=-Mlu&99~+bhI2^JO|-B0@o?rAD6&vBH$ERq}l^sQKD}!%OX2xH*A}+RPKoAT5xSMZO`;t0kq!SRFyXmIQsANO(oVCe_x3W*yP;A;s+-9CfB>%wsfJeVvscW<Dj+-3@$s4APzxKM>JV0>}t(eoixQ-%(<>JDcPq95Qn>UH0pm6=3GC<Iqk69D()F(_vRhieN<30%}aGUZz7^#YP!JZCf4yq!!_u;G(&;>e}-K?Mrb{lOBj5sM}=%f;RLvZ!u*3KUMlSOr2vr&=j)7}Un5LF$$_r@5dmtWwHHJK9MqvoMu0LWDS1|soOhwH`$noNg={`G0Xz|ej6ZMpDrbjeJHQugTn9**+L#=AZEm!Yclf^dTO(3P)1gYXlTDT0Y&S*W9Ew}LLhB+fQ!8$x&CU6g_iZ_7@{znrghZZE><f`hz|{R4?538k4SrV6;_#p$upju43Xz>3f2{!nRvdXReicB4&|fe7`Z#F#E+E{lW1*}S1{p(iyX<1FskLk=T+=v%G3B`ht5>u)^mb{d!@jFQu3@umwU9lFBuUd$i1<#3{pJPZT5$|2Xw@#Nyuum+@DLd16`g{rh1;M3*F1p?Obrg9CD2uX4b3Bv348157QAdz^RoK<SHVhDxF-Cw1+2rxLU-ff6HWl0ELL>1iVO&?*Zj!2C{IP~@kfw!bM<enkFY&XJ6N%X554@YeGO#A_0*Vnz?(!m6Jp6x<}9TtX<V@P_sNyKt=9kmcn<&W^$^QuytAT!G?Ql3Z5$4!dBi;`!lh>M+`&E-dr{?_EYN{HqpHAV@%}nZqa72PmglRtgRJ`N_-UGiluh1e;-=Tpx$evn!Thql3r1PD5u*YS4yk9s7Z*eqVyrT8Si`}HA$wDnSiZ*!t7R!TqwY@OZEFmH#7+vth}TsZdBC4cE{rui19Y2hX4g7LilmTINu6#(nBXGFd(~st)D}kThoNebMDGEkeoYy)hNI)~iN{O}Pa1|cJc1kQ+1L7PGWDR^EszI87hw96=5}Qf_EHY6x!-s&sXC&$=dUS)N-1TAcSg=KJ}~p1?0De3#D6+beq9<w+Zwjp7!sOrC8ZLw*2N#rC0Ty18KqJgg0IXpp(#`OGTyl_G#q!&7;&Ug@r$hzAzOLVh432M1fCd5C7{=owZHJ7Z91lOl>6Cita4!6*=~Rz+x74r&?aLKgMdkHC?Yw=#&wo)5Tiq$;XytK@6}MWDu60Lw61ME8S;P)B4?vu+gRxeL^6HQl;a4z@{{+7xt@gtVg#C8<vceaOGIq|3=j|uK!EKFs0Qd4iEhAaLH*V+Zvx|$c%Em9XDE73_SNq0?wyg}n>N*-)c}ACfx^H8ngikk50x*U#4fxA`*v0vp(W$q>(<~SORyebmeaL28{2H+<Vmf^g^HM?Zq$^a|B8oeWm;dY)VUvA_z78jj9fE1yOiakN7~Kb{tU4Iah!{-qmW<uG^`j6F^i953pR&VMofskh-JYrue^&i9x(=@3@*ssom`>YimX&B37XeX&Fr5McGPrrjfUcbh{v}!LSMn@1G|#1?_WNJJoL(NN+h39rSm3dLgzlvkd{QSz!(f>Mc*DCE*FDx-@T<fPx(D5Z)$%g5)`lUzMfzrV1N50%G;4Jq@MBR`$x$<xJza;f{*Ic<u~Vn*UhvBp*_+BFaiDqv}PT7payONdblhcS0bPzSGq3UP47KI`k+tJWHKxWC0+2enAO(BEWG-Amx2h6tZjSzYW_Yd>b7I8OxkHBeIkVXC#}md-3lLJLLye7N*sCw{=~Z<zK@av2!(@-LqE^MYntFcl!lI_!kq?;z72irbIxQM28vjWiZ}w&A~&L+2!q^?G^EnjKGdZE?&UTOzb}&s{LS-7-1j7!Q%#~NPH3qy8uP&Jgfd~;^jHtv=Rs)D2abk#F9JN=xp#mS;e=ykkRTiw^JcS|CZ>ti5fSYWZC!|IIk;L5KTX;J{RB}^G+dSu4JkL4Xh^j6msqa!328y&rpe^;i#=Hunl~So=JzbV80-5y(Gxx3-}{Irm&f!<o8(U^>C*>+;c0h)1`xmMk9(sl@oJn6Sa~aAg8Zv#i>+1oD2c$A_W|Pl;n=dz&iCj>2u~&5`_0qT+~DT>tb5s`dUPo$hQJO4=*w+EKh0C85g0D_bR(W_4B6%Ks3fV9G8n5CGcU=-G%+*~7@!C#dQ=`g8vYu*2%6JgwR6^VIaRZx>gN(MRV-8f&A1s(12L@zC<hK;K*Q0>e=i^Y`-7>g+gBrzpYJ~tenR;$N??uD`QfvDuf7J7;8jjHpUb!Qp@h__#6TX#N9WTCpRAC^cku$<Aqx;r**{;jG)U|r!bTJ5*SF8v(uG<ZFGM2MtA%tvg>_br&{2$X(OGA*4}duT(@ytVznsw>_4g+_hM0Z{d=o}mdm5ROu>*L@=4iV%?%MFZ)et2Rf(6NWz#q`J0zu!%Vpd3%)Hop!2}yX55dx7l$_P(4V{LCuRv0m?VwkKrWE4&aol46BmCje0kdIi7ZUH`er~kAce@<y#SB};Ft9y?`sKl*=?j5}RQfZ~LRhq-&aflphbnUsYi*+%P6+(SN>r_Hvh0>?j5fPdJuB6ft5RIjq22g91kf11uqUd*SJL`)Pe#1DabK2i+-8r%b`~;7&y1$1cM2GlS?VLS~@*xWFC6tjux6(A^{UO$!O6m*$(7v}F|EaH!WsDA5>W>5j-8Hsm*A`p9baGBOZFTR~#z(nN=-wI=_>;$AhptH&>yFJBr<?ELzuVRggQG+EQPvovtl%qm#ZT!deXedMX616<`-m41!GQx11?aW|*Nit}*?KeX9bnCPAV~nSFx|)Le1HTLs2Eq$`27(!wN(O2{kN4)JCV-tL|G^J78-YkgM&MH3<?S{;tO!$t%O40j1<NwNstK&koOYWSe?QbWqtGc<CP`XBuO-v>D|XzecI=sg-?F1&Znf$Ib3QSzz-4*e!AOA=UX`I^MgwOgqvJqWY2#Od)9C1HA3k9u_2tcXQRUTr1S;?ulbDf-v9+DBs30CKyra~NT)lsPpfReTH#lpO-5;{j4mY#ktg9hpROZ)xgh^qCw1)7)t9gktH;(dN;#oh%t}j{**-LP=!A1x2_X?8VWhG)KYWDpLGR{QrHn5rty^Og6VKY76Z~Lwhvr^(KtkE}CtKOJW9^4>AwDYWod57;eAZP)=cJrgD)>PogGR@$EwLC&`&=|%B+>RKT@s15(m`pOuzi|n1qG(CVnOpcV01uB7ks|A2@)!S^6$f(E+LWHaWeLkAB29FQ|+k*S+M%<K0n2rnxy+wJN4ZE5o3d?pQfgD&bP2RdZV(kj?SpoXd!Ht&c=|bwQstVrfpM7NI)N1jn9>OOZTX-U@eUD;VZ!Tqy$T7yMi7bScElV7Z$wjTiLe47OleyVHSMYGt(qN^*OW8?SqkV{BJnfyBViECtDez7D5LfqCe`>F4X!sFFt#CHA0tv?#``uba!~@;CP5oh{NhHojZ`XRzf2%;t;NnL997MT49v(V|-d+L;4<ibksUFBXo%vfHU}=8ktnas9>XwwUdzG3lh#6fjk9>M4?h?r}X&KP6&y#V||o%4&EI&P#_{-!)1NbMu)QBO4`-Z>FyD}N7_FjtguxmYn>9Zth6PCl3(;-B|m>tLJ!b^pI|zH!YQ53IIWz{s88zA_E70zqW?LU48M1T?V;nhzCaU3ARsJ!7b#0>C6x1<ADYAJ{QtivB+)GN)<6zh(-m<-+(tK9WN3_9r*GwU!e5O>+Av59HBZq++%t-9ay(6JL9Ci;>o!%CNi#9C#U^B$hA5QQn)|XT(d$$=3MF+@)TKNWMNzG*3a2t1#GQ##RWR&<UCXBE;6-4F?xo~+6zx@y!*?~#xO=M!)?o2)GdHx$f~JE5^zNlt%@ob=Ls1m<SaiQXCI{RDrkie(QNwaGK0Y?lCvbvPk)BSyOv5Uh4RkFdTh|(vlRheqqjOAWH9ERNZubq@h@3R>svkJ!8leYSFG|J-Pq(5B*HeQ<I4AU0UF1-&I8}s?iiEg5b)4@<dG9@WD+-Fu1Iondx?7F27<*3}WI@pr*o>!^nW(ANMlo3&^)%k?baq|pB4(HJjy|f&Jwz2Zt&9beKk@*Br_pf8Xfzo5#TOqvVRww}b0+=QeOls#0|C6T2z5W!^E@$9XBYG7sC+j&P8gmAp8MR}7G%(dAeTZUMkd5s1z+%L8GynCYa4!>v)iB}fRHo}4k$X22KBBWqvc17ic{hIM)8@2Wi`MDPXl6enOKT+UgKl3zUGQ5EVlKd@7c#s7=hu&ra%U8xtaU9t#pgG;(*~$Z{*G@)Z|BYMDP>Dhe#ZS>KtMW$5VCgqdKZ~8y*e^qa_>`n@<O(8PgZ&sQSG_73D;HrB_rml(9M(6cZLcxDGtM=}l_}y&75Mb&-+s!JnADxz*;<syViTJE6x|BaTE%^s6d}vlyox+@N@990j4_6ckOl+#3Kz022g;3$w5%teZYc9a_K7rF=j<8<qzKWm}&YnTyQhe=ZOdo7G_U=T>`>Yn0m<r7e`Uxe*1gjI&^Z0IRC18gd{wvFAWPG3P)&L2r7#YF}0SjGfc|8EgtR5NrxK^-s;KJ201m>hFR<$R4L^@NpW1>pH;AW&<x8Rt+zE?Oi+;<K~ueV4#M+)4?E`O)$;^1n%6{RIK5$;mI?!AcoMiP(l&P^-v4nhvHhU-!`GJL`1xfXjsq!U>ePud}l1!NG(Y;4#byZ(Xr@`kk+|l!tl=BW$64{dsG)Sn8Q}PnuvC<1r-NKZqph|6(;~qH<;<0o%nCjSno=4SkRni0Yqt33?Uc6+SKva2n_d17E8vxd+%GfpXr8A+Z&@{!x=~0nuB{07%qH3QE@~Us;QPVn!2=RmL{I0#oj0Jo5Oh|tqjgi{Kku+^L`i*ZpLL9s;RCHiW(lPs<=^i!dzCdo(t#czF#%?ch0@Hs;YL!bJ{r<ejdHY&8Vuyqs#IJ-yXrc7X%1+(<Qw?WFmpgdymCk>kl^&w<gJ`d+Am^@0F6eM?+xf2ms)uV#7eeL9fdY5YoMU+r?_fwWugoA8;RVAGi%$tV+Yh#HA>pM@OXr9dkXN7g6x07sG`&19FaU#-gISV0e>8)p_MY(XXop7ZO14N^hQ+pjf(SxM)Zky8E%PxVWe)#*GsI#jXW)!A!c7${L@qReOHFzBl97%{-77vwTF4=Xn@C>%F2_RaF$@_0@j#bsH64$eXu@k3^kaPIZuU4n_C;Umt1?J=&P%eGkaC=B7TKT#qMuqIIL;d;hu&{j7D)){LR|a0Z%<{>?-!sv;VvK5O5y){E04s;Nm)?(=T-7ML*HZgBXJq+1W=Mhe1n8!w@y3OdhE2?+_Qf<N|q`gAa^L`zrVJ^LVRx1WmX9`8{gNso2~g(BS{MSoO0?9Q1+JYBS&=c#O1jMr_Z@pdP%yOyL1rJlY<=Tr1f)v@u^4QbXJ8Xoz)pVj)HJ7RoDY^~of?@>DOp@@ctDzhT0h6CfY19UmU2)$>^9~7mbFvOsUQyo7Nw0>HH)(;<ar-7sWNza6jz9psWi~$*La2woAyH_Bs_iptrhb3lw*+sjUb7EqmLK73uD5yOOwRKr1H1y@hbWfN&U33T2QscSyHVxgo^UaOig2>`v3oZ_k1rU$eER@8xc)#nLejCTy0;4++77b&XI+P}XBvq|BZLVqEcXgT{ahow}z*&=qVu~Ra<A3nQ1q22Ib2Bg<Oap_#Jii{D=}_H#sVIuMK`_{#H<sMcn?fC~)Io^`Qx2U)0ZZ1j^?a13X%ywWC#Z_M-qRe6cQ_UlX=BEY;s$NO(ly-bJ{El~`r)c-SeKKTWGMRi=lSZ?cyB*GaZOw4&lv)ygTXYO7Y`14LF@VhI&T_F=vwmwPj4g(-t<d3JpA2Yh8~~l@%iJU=hcVudk!CVu7|sGk1Iv%^`rmjTJ*FEpBNo|@Xz;nZ{7dZJ#&^an%4pXs-%%^Jje|=t{ukd{M)1PTz(Yd2j2tYwjk<t`h4)o=;d@5J*6oXn5N$rG##7uA)Pj6mi^o@TP;=x)Viw7gf(S658KsHtp3m)%rZNl=wytMeP`Y7@l>Jc;H<G9(g(}>;6`Cv>`}qgxH{?2SF2oz0?N;uA!SU6Lb=a$zTP8->(;g0ootKFCVfC(5wb^yc}kYK4GsUnjjDlpcsY1YG|NNz6`^z|UBA(zhNWTgg^NtTb+3#SlEmI4X}t`4RFq+9RKSR;{SmPw5YtbG%_DK70_eG|iVEm{*NCGhojGHcki>h{9~us^`>6DH`8nHw9-}Y-ARdy9<l%TYoaTuhsSlKah!e|C1<2u2JS+u-49i%8i~>al1b_el00LH<a`^C|Oo-B0AzOrVqb=lRZW!9`v-J{1TwD8FB3C9R(~Go`w1juasVXTr>9<8`TWS-953O+@xG8?A!akEz$(rjJ0ZEdsEWHeo+YW_%za@5@RJWqlNS*AiR1ph?tZ1h`w)OswscOum1k!#aD<nrF2YKQd4lmuf1pG%rL1IIz?x|dmkl3U=-P5*e8n6{<@tF#?E1M)l$)+n*H^gy>)>U=1062nxUvU>BvC$>9IA!n;A96YH=M=~X!D8)#MHdQW6js+MhS*neJBwSaK+xJSf^X9^ZG)^O++l_zan+hAoGoTZx!Ql515W=}V_}O~dLb`?3c@M)yguTX5E*ajskuV5av>s8Ic9}VSY<}+IfU0{ac$mu&MHbq69vUW<Z?5F%*73%x-UfiAUIhT@|%cvjA>-x;w1a0z3B>Z3Hu0*4OTdg_ho_U6Y#>QR0CU4S6-y0X7hf%MCYFy0;|T|hQhAU8H`7A?fVnK1$tV&UGnV=mBjR|MgX|(Rvr6voZK<b<kmSpG!Ym1Qyd%8-ekqfwem%R%5;wl9cj%B+6$#!S8npGyV=$fRA%QIN)!VPxE4#rJFZ{G#IO7K=w)SU#!5JXUP{6=R=?F9*YUDQg%93rNCYH!22W;$Dq22JlzB`d`LAc6>Jf$3a2>Y$N4I99%hNQ3pF#E%ulj%U!B#qU*6(Ge&dCG7S~x<u*h&3&jIb~>U_s6Fg22@TdE+g^SdWBkBT#9cQ)ClPC0}sN&Lgj?4xx5PjILy)4kN4#8W7cMA!dqdhi5{|mrgYLmt4dlpf%-RbP&5W7iI-kk!`K$mtU3Qf9#8>DhepVss219U++LG_(m&@E)N>=IUbx`eQsbw8qskl1<{{?%GsJR@RTbqd66)uQSSbFOIz_uU18$|K$|~9%T|u054O+7!J<+&_>Nq$6YTuzxroQ<^``jxL3B#j4eRX{p#tDQHSjeB;K54ack{x=PFI?B=P$fhD5iju!TQA<;%l#?C(+yendyh9HTVE<s8A5d!wS`cmyBswC-tRYNJ^;5Bt?a58`GCq!jW?>b7B)+`_?4HkeL4{7G!?l*(rzz%e^H`2z1T6I*QL6Z?yD7{TJv!`A5*?oxa0t=$IA`hHh$`BN;>Po^)J<Ma{VaJ0Ynr3m{xomWTI#40(HeQV`59^DukFSe(;o1Wa4?h$g0m=TxS1z7j_`B8(h-eROg5H3TI^fdILqAk7Zgj@05~RSdewwgfy_tDDo&PHoB|Pr@pcRG<1r(6oIUe)d3&fFG`<f%_ok!Esq<osR5+7H1GCBhCAs&viJ%VHAv{ZoU=8;U#tF#g~gwT%TKo2`QhG)Fso<E-f|1_s!>CXlBmn@tA@SFbZs~Th*Hv)AVjDy_y&-G};XbAYwt6_kOLUoEBNFZ5`k~Bd%Uys8?(a3Un=4AmrHJBj<@WQ#aZav{&X7p4^^y^^r*YFwBWR+F^X{x9zdds^3vkfa{z=gC9j;V3l=`wbp~45KzJ)XUBW?A^1pF+fxpa1U{Y3ZnHbv{44^C3SC+OTmr%lDd+JZ>QqfB(=uf~(uoID@*`9$^Ci=gLiQ=*ki_P{$Vw%uZ*5y_x0i)wv+Xr%M-Y9G_JZ$|{IYwp(PrQ`G63h`mRxML#-v02Ck9=tGzF!yc~DKvlQZj-WRkhDSPY^bdhC|9O3hL}p^RFfP(V__Xn2@<dudHBL~)sPF<SO9f2cIfLl6p<ayPicdyI%QiT826{-aBR+e+a?$sUdvMN&y#&Je<Z$;$^qhDceDgFzU+8czz>BPA;-Tt0mD?PHt}3lWzu1|t_g%aO*ZOW2{9tHuml3Ai0}n^ubM^p8k7t6L^p$~@je{&tZ7T7;{fo*CyT|1#j+0%oRPa@w%%NO78Aw}DNM>{vJbf}^8u&<WdsG3p@Z0?c{i07Jiw1p|0=uGLcGp1YSm4h<mkAF49&93S9npMf+0$~|J20bcgv;zuH2nKDg%5eWjvFm1o10&dyU8y@GO9qx~JRUTVVH$?USDKdP8&fSgdn6>@}UQg)><Fm?xv^b@j%>U49l&w*Ilyz{rB*uF5=hgknSWv)b8o9$f2(`g7GJi~YS-G(MOZ|e2)`G6(+g7-;Na2(7fL;*4571G|PCFbpFXI-Z&Zj#X$aYeBStt`d$>w8yS*Qmq2X|B1A>!W}mvM4^zU&;d(iG$%NtT1xlpl3_jyCvX2<(m|pcS+c%X7NO5FkP+AkiJBU9O>_OpluVH-MilLwN+^dzPhJ^Ewx!z?ufq&JhR-%2(sAMt$y@{YYoRgLxy?(GfRCSAWmhF?~_dCoLT^TGyocXh(>lUDT#xH0J(^+HlA$9<G)J=nApbx8HJ)q6T0m7eUE4Z@DHhVA&URV4UXRSwPoBW?%%pm<2_izK=n_hUigP>JB$T`%r1~Yj?2s*&mDK5&hCA1v<uyU6EmI@)mILD5u$Wp@E&pCbFv7f;NRM7z^ASH3Tux4Mv>-qZle8w<k(^DXUskO}+)H;6d-TZ;^zN>1r2j%I>>7uCiry_CJnHZXZ&DifzhJ(G-mkF>ShwzrmA&h`>rfP25bH5cVN@MR(oVqBpp!$gA8wm$2e>;Zg%dlFk8mL_nFbDiZS1VNkkti|oiL1gq+{rdRC|w_Z{?1Nxme>72}maxE`fbA|Py9NHZeo0Njn<C$EsqhHkVjkNq)EzdO_fY1s!^enX04d!8S37e3tTYp-vWx?wHYCXH>V-=gaDoCRNEbrwt8)B4QGFwjkPZ&$~;=jqZ>B<EG&v{S5KRk@kB!pASN?|!l{eyBV5qvZ!@!gk5EFD5~Q+D+On9Q<!5Htvip+)u>MbXT`X=3m_wp@#Yd%$k!%u-_Fbr1O3XQg{DJwEqEdS1buQ{gDW4yG#2$(jWoUsFx*%7sZGTpD2qTv|piI^H7!!9CMjZ3FsJ7n-Km6K)KK(NG7<R5OJd@5QO%rx*%QD+Ijc^fYe+`^ZO*Hd810$F3LqOeWB|#E%BN@YyeD+4xclFNnyoof~lvvnih?c2i!jt{ZmXYXjKt6ZpcFf{ReshFaG1m#abMyr1vb(GL-iYOuRPc{RcER<NyqsjHE+u1^dR>GD|MAas=YNiOOW0q_}&0;1c)8HCO@Wjhp(xHRTp+J_ZoiEHOJAGDKRp&wi^O*D&dEWE0f=NG}1fD}<8l=4<)U&v186@t;ahowXT<FtVA&i46^mWt@S%SzA=brN|E{tL1lPF+I$1Pa-#hz|rRdzFh0gi|^aI|v=%35ZbfUWVd}K8dlLX@6(Sod;*tK`q!(=|L&o61+@!5nHV9U<Gw**aN6Ogf;-=f}_VIkwQ)^lXI>bAorbq#iHDd|4M_jrZ>)})8S@8FBEL?d$x{8TRqO%fs%nV$WSl<#a$)CJJr%72Teqivd_0r#R)55(Nkct7CWeK0Ix;QE=;APW^ptP=_v?ae5f-kg~YJ?5<xrI6Z20^kk|_Y@5S@A-x#F{BY0Gm-~#6oMPh`xevAmnkB4KSrCX6iu8u5~6G*>46@ZZ~KIcI)mqQa2h+Gl;7>?h^x*QjyJ&AVyl{qYdMO8a%BGi~|Z@jHEef3aemkh^?S8%ck9V|$SzP?@|(aP_Z!PTrcW0!qYElW=JOL6873;{3K&w|GH(s%4sWCrPGdoGXxyHI}nlecKxnQ2(ER@+~sr`MqWy$1GD{?w}^F4!WB>IvVx-OGs}R2UQ6Z_^8gs0`^c8>4if;Tife$WBETMi=d}o<Lur<)_G4MKGp;(JXYn=lXyJ(*Z3}IYi3ber3$32?x1U<5v%CaVx<k`MeJH^Wt|HlZ_Efv>`B^(eO~L(V-uB_kcY}pYfEri+XUNQuH~2;HoeDyDlXM{-9wbuS;ZTf4p9VX`aH?%M|KbW;q({U(xl5U5vZj-FPnh5KWqOxOC}5gv&nb-3-i4X~NbfVb0o@<P>af{Vo+aO?vftNLi>=`UfhL<Jl7AO>RO1$v~5qy22T&sy0WlaBbBedgPhIr#9kyJ9~_T|2E?gcou`eCi@CL;~TQb-y>isZc6wS(n0jHynyxF@R>E+m?GQjysSMYbGAqq%N%m*j6KqZap{d_A$kRHU~st!M4v$A9d+;cTLml+BSkvOSel{SC%xr`7ks%x+_OYYfEd<T0TxhY^PnFF1KquaHh%XKKWQ=wkWvH&C_;4T12+}z4V`PxA^;B<eT@xTZF(xs-zN4&N7pxT@Q7r@tg%SmbO?#NAMahssFUKXbP7&`5tdGb$`sElmrxRY!YXy#hfc}{VP-^?J?+O8K<HwQkS3=^f2@+Qt}!E!Op($lXKwyJ$XHu!oS;g2Xsei&WDuNfWd$;NEHD=VBgL;C6b+0<q2YqwfT2@V4pyMAYUg`E>ZZx^v67#gy1_UnZcZ!|EAd3vr7)eweqN!2&SQIIN~&f3RnsK64ZzKWdKW)Y-(JWC99OiwXTmeSUNXqIHT^oPs2%Waj`lTIYX9mV9F7A$IATk_UPE!tjxqZgyy1_9dw2ZA5Lwff-@)aKqP8O6nSIn6V`2gS5yWXG7$cn74jNG}z|~hZCM#Lc6HsW;VK|gSInseiKTqi+o$0NDnE=l$-Wh845<zzEL9n6FqLdT5fkr$;#yF5)r3OIasXPf#j*zUL(N0!1Sa%H+k9}yxOsl$rXif@;s&PYn|DaDZFuy=#TtcCCutGe?ssHlK@vPImD#8u*98l7uFRSy}8Oh+e4wFq4NSy=@p$a@l5yp~Jl}ZyNHjFqixN`Y_M~7xs_$-ftvu+_zj2sM&2^9jO{BZdZwO6HUQ};z@qYF*}GB4N^i$OpxeO!GUXSI68;CCf^8pc~*8$KogC=~^m;2_x2>{(`;StCG7tSiNmlUPcFS~`qg8q_W@rd4m43LF1qruFJ{Tc(Agh9YhPF}%BX+O<-M;^fN0Eyv8{>whh=RXax02(Pg@tri0CR~0vFq@JoN4YV<_po>at*>_!(b^Dp!XmznzLD&6=%|tXzum!VzI(nxArpK|EV(|pdxaRWc!eFO|1@he`xH-AGy3x@t6=e3UAZS}6SV_y+Vm~sl<!y&epzgmwwEFShhq_|{+KgnOcGl+TTQK$3F@u4ZYG8c|Mkj(`RKY22TT~Lu8fqanDF#weYdfAcljGje_kt~`1P3#zbqpxBwD7=ED*&JggHBlRB?OyT7uY|Jkh?hnJ*3!|jm^+wKX*^V5i7(v1XIWaGPOP1uwL*n<T-p*B~knkrAhy&pvHVVBDkj22X5*745q5`m<8CN5JmYoW0p}&R6n5EJGlnk*t>kG$tMD@C=<8P&Lh(nugP1j>q07FU8W}CvdP2Q6>s&n&KvATk_#W5CcOb-)lhG@B4cLYBg?|SDMbp`RY(Dzt_gH#F|&RQ=id{4uxDy*M@M?6S|sV8t|a*0^V?9E4bY$0SJVunup`S0o@PQ4?R_1F>Gi(8z#a9z{_B(2bsx(iKSgK8?9E`y%n>>wtZQt%GlSilivY`VDWBN4i=lg2w7bC2ur870*V0zO)}%%i+~7o^Pv}`zNkZ-R;F*2;S`xUfsC%h}hN2w5=CLzsu$5e}dH|92>%Z0^semP0$;rtbA$2LZa6+kl8Ojj?0D^9sgEav5I%NI&qEYul`}#rLH*vrYa*2>e!Y#Sa;?*WxLt&zI9UpMN&!J!3p%#sP)pOX#z|#qXVt%7QR+pgPdiNGef$enJQmP<0OU<v9*o|^Kp+~)(RM{&F|36pV>4>7T-xk=ufB}#Fj-~vy+^Yi7JBM2KB9g6bT3YN^{R^wRGfMsI&#t>7dyHR!3x>X|zRj^CqW^eLu)!VtEuU?i<z$GY|Ml{T079@9r+_Y-Z<ICH_$d+vA3`PcbnR>K?tpl9)anG))Olt%m(Sf6qHt3QX%k@pWfV;{bSWv!_UB&0JRj?_dMnQXLVa(P2zY_^cjG$Axsj7?0u+j{R@K+|)h)SV#Gu%pCWq7sVErZaWTqSWih|7lkz0LBY9*b4oVsf|GY?;h$kWwFN@A#aa|Rr;XW$<6aoR8B2rBULa4;z#gpXjK-^B9*yKgv93Q&MsLtR@|UyWp*2l8b>F860NKf*)q4!?ftU9GH3B8(%3DAK1sBIU~L0w$dgLRKAom-#~MFwrQNV<L?_8OAm6l0AYEH{y!#(s)GBWnxIHNqXEDe?illdY}R`q*T2%i;Rz1m|$JTTz3m?dZRI-=4K(rQFFKI)H?fS3ycsq`Bo30kG#{xu*C`i{6V-KIa>6;zM|bBw?lmCEu%W4K}gAXKogZWqZ3ddNmeo(`QdW6=P%WDRHX0PUI52b&5lXP>p<+d)FOStJSBi?i|=<MqFmTf99=AYTujz!=(San_C}qBe1zRRg;bMGo`@zstDt53$<6!~+mvJF2biVcloTduHqnqEQ&HK_$WBEO#r9DcE8yngugD0WnzS?HR4CiYmb>a!J5n1Zw?6_Fcx#&qp(b%_{5ILU_(N|vb=>Z1O>)y4yh!?*werWaXkxZ2am1bg8cb&CH`=J%<vg7)t3Cp6dDqKYvECSC`#3W=)|cTk4u9-u&?O6@Ga{(ywrsMi>8AAV;=?j*auIsJ)X$U3@a_SkYe8_75p;^vCM>Ds@s*+y_ZhC4Vk!4s+~2M~!4y(8ydK*V?4{iq`$3MEIeS(EldUwoyUjx8u&7*sm(RN(QBOo==7Vpjyl?u084Fyo2puXJ*#f0SRGWi<fO5>HDBoxFM3LTqo=ZV-_i6MuM3Pw89^RuIJpg}aXZ}!P(ab$Jy+`bV{0>;-<CAQr?SO<AR)P#+_u3Df8${LWnn*1}0uX*q!**=~?@|^VpTSbIPgI=(C1wsDLwxLnLjXn9%V+<y+4iDo_U(NfvkA)6_Cl%Dy^5_;!e6&>=t}Af6-Ts}@~NutsjZSsF0~|CC*Xi2>&yzWO0`7fw-&pMPxr~m@@b}AGLzV2IS&rmuVW(OM%#aZ7-hm*oB75k(OA^9Yu~uDDQR?3qjnn_BRSkib=R69fOy(8eQZmLdfKevUdViw0|9;x2+B;x34pl9tP1=iIX2<1mXO8wS$oo99`aiERS&0_><dsq!fHdrn34m#fkuphE)~aJsvhoPp%~O+7&z++JVs|iX79tPuUPvnLERAIN|<hF0_8b;#dF^vw#4!Ia7sie=h3Wa&l*lp1qVEnuxEGeJ>-Y$UM_V7ZrryEYHpMMbxXySCiY{K$Smr?xIv89aal^D46tlP$PGJaAL9%={*HHOct-%~7?FF+7TWp_6ep-I)B~O#k%a{eG~9A>8z9#$NA9dKmze|sAcDN-2`bDkwrG$)y@RbR-xm0qpP0ueCLK6OcSt(uHNsXj&so`?pLx7s;QYQ?t+;DpNRCGkx*7tjb0fXS+6v$t2;kRpY*r#4@vZMbtYVym#EtS`L1iT~5e)O$ze9I)w-iuO-3o`hQTIeb%;+~i5;zt8+W<&d>Fl5l058ZrgYqpO0A1cm?wE5Ggk3((7+r$>O$O{dx4Ulx0W=uM-{uw_@CZ<-wbh8wTy^l3trbl$Bo`sAsOIB$!nkJZ(7{Bn6p0rW9SEENBXO+=G{U0$(S@yI$_4j5#~NfvLq4Yz7aDQe35WKia+tj!a$k@=^OgW|iR-f~A|GDQF4x@I9?EsO$a%9{gx13de%ihCIsfmi$MMEG{NRWi!5b@u9UROj=;FG@L;(70OgPHlH})z1HYrVyRCly&jm${pYq<-~GugLr;rHcLpylW?CWH5ku6uh&qH@iFU=d4Re5@GIOoKl-Z9sZ+JUd%BvH4ZIob@}s*P<a=>4yzf3J&gn+gm1Cg{yK~Y8lOLVYU99D#naAo02~2?GeowhA^hMS8+$V@xcs@az}yw9PHZL^ipS>%QvBP*;^og8Kb0QI}|-azW_S~42N+Kme-VTgMIzemNC4UY_ZrrNRR$Fpz}ToMG{fjG9-^Y<(#F%q%U1q=1dQAISPe3^0^X`4Vp(<1Iabj68^@5<g-GZ;Ui*Y3}v0?!gXavZHA?Pjd%%}99eG6N*PCWP=+}($g+)%JJk$luZKcES2j8ta=;rjKmTC-r(jNFl>5Y+<`=EU_k!s%!jp?!+>MYQq<rN0XbD0Sr1+ro-<M8@LIy#pxlH}ZS$MydQ~Osv?E5nj=DuS#GZ_+i5aTH7dw+kTx!LEuG^?N=tq)UpdDxEc_+jZj>NkDVT`YmilgV``*G605P^jfw3>sj#MQjB>ox-FkM*}Ph|9Ypf3mgDpv++f+0)MnJ9{a4Z&icpt8qS!?rZ9)&8#u4K@Q&nVO{8bHuZ!+f;H&IlOIfk49NxTH0F2(=fqhg0ClLMT6N!OLnDg*obQyQX*@M_Vf>vjle_-{W=YW4U&p=Ii#k>e|-VCf<<i7AI=4@0WwzCOPq~Q$OjHE}ko47?j7sW(jQ%Ulepky{E;Hrl6zetKe(Z-TM;XHrm;fRsw?uG`4mmvAfu&=Bn0@6R!C5^12K!rJ$mn)anY82sE_X0MJP~||A!PBog-KAI!Q=1PAb{0N^7U)&40tML*meBL)mh9iOH!?NNE1X~$@G}!2t1`)}bAfNIr@Lk)DT#oXe&i6-&8C?f!B*4UyB^V1@1=MxCgo|e{Vondi&fA9oNr_TY=YvH1sJ-k!(P@q7bhb<EaWJ<wJPC`;E6sWSka3_{+w}v?xbG~O0*HkR!y7?LwST*No>L#wU1XX#|J)02H=G-fT(_L_F)8}2`tt7JO3b`-sq132OO-*>D|l~k}eIUwws#`X%q9a{i{IYSK3E<Axry;)7xi~8f!`AWX50fMlMqJiX)##1?+_ZiQX4+YLNAfvtQghsgMa1xKH8mhf3|J7<8HI+|FZgYdurTG;(v#rNr0pRoNpov{<7#lL5lbxfpEXMNM}l&DdD3?pVM^sVB!$I`dC|@k4nR>oT7rV?Q<ct~JBZp{nc8DpzIt?IrBm^#O0BTRrUz+g9~;qbhdo3vJ8fh_PY$MY#B&d>h_OV3xGP{Srtq0_XJXzdx0v;bhTLj?rIRe#w8mA==81fZrQ2qBlEXb$@Nhhp1W$4aK+X%jmeUnF^9kof0Q9GR=(jPdd0^u$;MExMrAwi}%90C3)EiwX&?7nwfu+EF&^q8TK6&b&DS61CZ>XYf!a$_A>rl!0}`H2$Ar-t7itNwKC^p#6#nO9b2a2y$RDl?T8Gml^5O6UD~OhVjRqn6v%Y=%v}MNmmkYwaho2@0keSb+%b(v<8fVab3sKj+kn9$eDW3!%E}=QVxg_vOhC;Y4ih}6mCGg*T}U%+SyQr@QQkaE$L|_In^?T~|IN<RA#%2JmuC}3pJTyjHAoQytld7rj+vfMNcCOfp)3ot&W9wTyx52~;>t~BBkNq?;i5h;_Z19?;@ftO&T^T>5=9&?1@_!Q9+U4`_hyL>Yl=-U2((dG^;88ydFGyyt%Y^>1yn$PK?C}@)Q=B1V3}}VEN<u#E}v=FR$7Hql49mBv-x$VgPOreUn<nfqQ0g?1zE&wA6h$+0$R>UH(vhDPZFA$nbbvTJ&;IH0|>vXNk{%VqLr+Gu2~pP*)JV!3acOaDXOajBjalk@jb$Tsnh2be{9Z+O9>|zBTg*qy9kJ>a<=tK+j|mX9d6S>iM$}95z=y<z3lS%5DSZqY}^n+Nn{NgWCjxsW9%iq+)#rMi}wtaqp5u+bw~0ww~qG-=n13)#$+2Z!5QRUP#N_pNqj37*Hr@7*40@H2!D(hn^$8JoSjbLf73m)IWjM`yQd>s_q3rbzOO%v*b>NGx(#gEvmHmCm?T;gIhC9oZV}X?LhL-yjy2ojdTi-h^1*E^1if#}D0}NWUiq8Wsxm33bI1+0DK(sMs!eeiQ$;l9rxHeIgto-RQoy`d=g7aA=0ix6Spgz6Af;nwd#llxW}l)F<g3KD|H*{)s*s1lk)3pUa`}!hO>q0x6W}DQ0Ve`VY1_^0j6(QL2O4@4K%Qng0sd8CQn^l);+XuHlm~WbaEezTC_d_+_GA8?=Zg4Vp1OV(N-b@P0Mu%DlHTHxZ_8EREI~~Hho}uXueBqfQ$r38nK}5}4z>(Q>239KmgmgaNZg)71R?r^YGDQU>(oBa#$411HR~w=I4p(%$Z8>*+WQW)<;cXg9}-{^GkIK}BrpoSX(de8Q4JS~E{u}?YtA$&`$x7vRh5Bq!fzykZ>}J;Om6y-%IR6+lz5J&+awg69#i5MAjyr5ESL4h81?x`uhDr9{xEn>n^A(0U5QpRI*SBZwEePoFB>KgrWm1xEtz)nAmY>lj-9&YYdO`JAsvMMaX8eZ@NW2AWVj{E8^iCtyJc4r*N_EKzbda7D=pnnc|wtt-3Hz#b8fp;IjTQDNf&Z{2+7~qcK<BkU__~yYYmZ$74PO&vJN=u@C>3$ZrTF}ApDW{kW)(39xm%2N)FYKXKZf8oeWQ^iC=`n(Zl9jKL?^Ze1d2z#=?9W5HQu3DU2j;zF|v2Je(XxuQz5|pi{CK5UAI&i*CY(izDUGSRB%O9RiS>mw%E48REMDCOb_J&OMY(EzoNbHmhh(6iU;KRi#YVfyG{5qOV+_^65P&%kzcTp=9u;oTenHNw2%4UQC2Q&7enQh0GykDc%AhJB1knyzfZn-oV$UI-G#%38!zzUY~AL>P=+DDu$U71C5Mf_(B{0z><9Tgwt&5-5LJ^t=u$thv5Kz3`NcgfGC!mZ$SO2Dq<^Zt40?tto6kd$qoB_Q<V`a^I}a%2$Tim{Iw`b^9}eomY=b7mz(Vu5*;c-h`GR%t!h77n?$!}uX>8mHGuib!O*UX-x`tR|MMWLTK;vdDR7ldeiHr5&|bOB>y#<vHQa|5bc3{25sZnsc~tkwMw*)@ORhv(vtdT?I)zyc_3k;U+0h2g-b8UZ0IIhG&5)dTEl)t+q?hhz!d}L3v&CJbG_yuNHJTEti8koS-2ve}@O81~1TmksUa_j83Lxth@vNOGX(;nNF#7{0|1ui0b#b`bpJs)YDc{Y;LZEl(X>Rvr=b-(jYcb=mbE?SCY`jptpv%>A5BRv3MDf;45vOX6`F{`s-oXh0v0RI8UR(}A@>l}%<K(1j7tfoxP)hE8f}03gnOXq(w6^wA7W4S#${=a`hAacil`;k=QBSwuJWX8Sg!V@X-tv^WVsZwOzz02fF(h{rPI@(^`=<>dLdeqaWbK^t?%rXBr%SvqmWzzQdxYio#pHbA^so+jhk7PmYZSw&X3q0n(C$3Xif8W#2sL9-I$T3+w}5-B@OD(5X3e9D%i~LVP#&cwC;?nR{<hC=;B4@?(T?TY)=@qIzcx68dm4_WdXH!ngWjHRrGuCi8`K5D3<b@Ua63Mog6>L_(Eh;E9(69Fk=NP=F<9AJK170cZvq*>coUN_Iz6@T4)AddXGi!^BE>QBjh2BcA)59@!Cew;f1mjN)M;4;xd*<u(eQxxF)ZLKTNw;nGloZF-w7n(Uyf?<WR22ZSBx0a7|vljVxL4)-iCPspZFw`ZRnP}^6EV@CXjKt<^_{$Ca3j$@-xzYKf~|a0`d(bqnKah<S%o2{#dUCmo7SfQkU(3sYk7yre_iiMs<nY3jL}o*-I}KmY*4@xhT0fuhcX>2k%J;A$vZb`ou9c3Ox%T9<4|?V^PrP=q?7QcETKaj~1?i+ch+Jez>B-)bf;V18@zYwYqZ>eC<$Tk=5<2bDG8$n$Ah_Z(kR97L+84;Q7Dr8og|XjI|w~TosbS3ib!bpFR_~O8{$VSP<QSYPo>tn0pG^-gQM(cbPdCgRbZsm+MxgoPvFV&bWZSjUjP39Ya<pN7*k#Yg3}{i5*hY;&s5+z{pTYyMGgZU(%rme#mu+`o%y+6#ct4ktqG2Wy>tunf)msoQ$;3_I(9Gol==ac%sT_R83>Jlw^}8DTw=PG6|NrRw^K+SiE8EnQ(9(29E_>ln<|w?U+EH9;uOx>g8=RxeC|&XZ=vln`1d$ZJXQs<sII$Noe&-_tqS6`vWQdN3LbVNoXW!UV*HrhkoHgQp~lBI%~gR)ZO4lpSfrv%+o?OQ;krLR6n5BDx!8y&$(X6e*`B%(CDH6^5W=7euj}w*2;-mHDXvQF7jK3*u+zlTK8FY9z?w&TF_wiCW+q`(Ll;*Vbe91XzH>oZ5Z)9AzET1!NE7@BR6ce88mh#V6yX*O5y6NY~mnr0bjK*zUo~PV3do}jbx(lQe&uFiks#ciDD4uz9VHt7lk?&ir)`i0O0d?3gax5^*l;YhFnlWE_*dm-4WTb{nu7voxhMPzg#*3F`0btb~Pb!%3we4bRgOfb%0Le9|b8N7#5&CPifzTXYj&?QpE>sH$Vh5w~#3wx%IbT)QNbcSYs<HAs|m{`q<3<3PJU8Fh?zc2SQPH<GaE3?gyWUd&0jB@nrr$SH*3L&1kCzGId-6pvrXlsL}?|Qxg<ulsu(NoI7$VkVMj%l(L20d9idl-GLq8La*k~{6(=^o93Z9Wi&hTz}A=>465%r{#j^2o|w908yq&>fRm%Ol1pdgDED;JaX9!tUEhXjTbW>C7%$atzh`18iF5uWJn7HpgIQ}buN3fV8H@W0awYhlr<NsZRYz28`fLbeQg0*0xR1MW{pHzaLH%;G%{|fm^1?}=(0y3!<9R=nuS9l%ZR3Cx6KYa1*@dglHd26Chj47gV}c;%Wpsc_0)5{M9O4Iff1c{S(FpwdmW@+=buynZACga;8;Oi4?ilzK5u9g;<G_may&aa*!2JXLJm*|d+6@f-W)HiC>JZ}gq5bG3#&16F-q@H^=TGFE5GA|2#Y+0PtyAJ3A&|6an}2Z@wu!)6KG-FS_O2Y}Xy2NaRq5Z`GNxCh(O&ZmHQ>EEA>R|{x|=XGei;aRMyKziDp@D8q*Ab#Q8>ZhJ5d{`F(I4EOHU@$yJ0(8N~L#k5TJ)JRIqaJ$bhPDB=9q(@*02Z9%O#%^76J)UpgrucFop?MG>3&Q0;-5ONm=d^A3)US84|Z4-K-FyFOxQI`v#ZvQkx_u!ri-s154^pg6gyRY1eTNpI_1HCg-+46n9Xj}mKt+Wym0E-+DX)l&q(c7lITK!Gk~B4bFaYz{oysg40^C?LgBs$8iJ=VfPS*i@804BybgwkBLU8|S=Nfzz1vRcDGnfgl`{H5;UALag`Y<tRWAp(EBkfpj`06r(gWd$$a3vT;MFl6PwY`1JAvXGXToY|RlQ*~zFmSs)R_9rqyAgd4)w)38G4ae_lj@tWz%OcHUWoV#I}v${YSh_N?^!DdDmm-D}C*MRuT0uWti8k4xDmpVwmHM=IGai1z}RM=*K2V_n8&M=L<5I=v2wOZ#yU9(GK0hWkss}sJ1<Lmd5<=(x_8_mcoiw9UiIb7}3-7`|60(Q&kd!p589&Ak1@bkORvlg7e_d%)I%+0;?!@6YZNxHLaG<m}!M2JA|O9R`KhWF-=u@6^<oLIK|y76B#t0~>VNPZq`Hj`qhIOT?W!p}3g8*2cp#+r1Ssf&V)HR7JwT$$G{fj_cF=%ppTGaFK`h=YHBn>6xn(#KPZY;dL60zg@t1-)^03RofGs~910CW~MN`_R?y_8;zeS2%KrU5Q20ocBdwAIKc%@f1@q2*!P*L;4UKyY-2Xxz5Ke;Pc}kJU&4ioO+sqJ^5uFXn+SA>j>3Y=2psovk2Ji_RnpvU8b3Eoz4;GcI2F+ssi>jAJUbyT@NBt$FFBTRV>!{J~l7G<i10?Cs9STlR!l8z>JA?TXd$~AA~w|XzVhT6(2H-F(RPNf{z%nK?MefymG7bk05+`gX`BnHDU2=JH4Psu2qbfVuH~2l0rbj4obWMh9!BF-u2T))#gVhK8D|jbSBv#c*G%t&<4K&6}y&gsq9CIQg+o~l92p0a}_*8gC{&VTv1_SN*b)Hnt~WbQ&qtg=*Pa&rkFVf2WY1%_AioiD%j?-?>z)TmBWZ6Cs>&xb7E2auA**EKvobq)<Q*OffS8?e)XXHLG<z74t-gqL{T2%A3QQPrLL{>piR-5EWoLp668>ohi)ie;6<^kBNlP<%H%x3>-Pg?9Pv@3V{&}(>1gjka(sQ>Hu@Iin>5Y>+u()SO*+0HJVLqHFUa!K3k>g;g8Ef(wYsfF0g%@8ixp>+NC}P7fIAxHpH7gdv4>>?V8Tn(MX#-vW6*(7*W=8lX$ncvRz)<StAV3y4EI`_sp*r$W(D<Zdt+dND1{@r!Ip*r1x#H~*9yvYIgvnMcTQXP{e_Nkx^~!(MAoaxWHeKkWURF+1)llfmjBvhAa#QFe242h9@gD+b8KRnS_1Z@C4sSZv+krX&#`4c_clkrj}O8Yfw{>N2G|;E6oQIMK;gQkcN3>jM@SZKfJBL&F&$7)#1A4|F@{Q_u*+X$i6~?;&~)5evrU9YnHy7)_zYThYL1eWTfi!e&k^bIfs+vIlZnEe&}2g$VN3OlEK6PC^%D4@nU3-ms02ab@RSO*b5lE^vZg$Fut_p2A@IYk9$~dPi#aWer6rm1t*LY>nlT2<x3?Bl+XA%1$2>fz7S@<&O=NFPT-|lLuYlUq0R(gN#vX0|-W@sFnw@(Yj|-H}tA1|oQ7Fd(V18E6p4V*DCW&NW94o2O3-#_nSc>;y&YW+ny8jD^W)|OY!|rxqKc3kw7tCfj-~!9hovv$Yjq|lh(+HoES4t4BUB02H%X(z{YUX#}ZIr3dV>v;BA9D}=B|e@Q#^^reB;1fQHHvdz%6~Yv4>;El+9kOj2u^?fs|^XL@s>^MN+^ccJn(jtkT!X&a)0_hK_cqtN^m*%`j4t^NLcCQeKzApTt({P2t~XVd$;mD6e2LtTD)*9`7drbF@BEL(z!^uf_uWa88+O9s!b5S&OQ_cK=A@82Rte4Fcto2CW0uyXV51eZqLNsbVk)typ$2NA=Lu|2NqIfon-?%aay+h|ICjuJOYN25r+gtr>Lf-5$rd6&b-}cx;U0!7Cj67*DEJF+am}b7_s$r43_$8KfLDpMn^Ny63WnbGy3u?d6zgK*MCDHKJh*ko~YWs{Vg1_gJsnJ!B1t_f=D0P8i5rFS4_DoJOyI5C@z(!)3(bt-QE@V=#_Q@h>Z5>Ld1yJT;rFjkq)%{nNnLH7UpUd_;TJ;ci@bRi7IP7(($c)=s1>+EU}ImC3o4m<EC#M`SE#*ve$^6(PPdFKb<h=rlJ=D#-V~unFkDK<t>a;!*sp^<&JU}g~*pF2^s2;lcYV3h_#g%Sn$@I0OUsbVsf?FDFu?f7BX`?k!7(8bGb;tr#V|noic^C;=}lWkM+uLXOl4GZ<GKoJ;-cv&rG~3#i?0rXq){{=ye;%caePBH%seu4MxmVzA8xs>%S(QA`vb{GtQ*6n%!H0%}<z#y1l~rCDl#!rSUyjsiZ}HUoLu!n3#rnG;KJVRDe7UKasc7!B}zc%`w*Mu$w-j*i{-tP0McA!-!J=UfQ)sqJ=X^8lw9Pe_-KJAK;{~|A#q&Zt6u1Z|mda$mpB;hm&W<r-0k9IJFjM{1p=pO}~Uj-7Y!AoA~$Wsk%HvfEZtp<|~z)e865kI?}z4>fhIOD`{~whc*qKzV#F^&^0h5@@MUAQ8#B!gEUA5U1;Au@gwz(2?tKS3@=CiON{B>kWmJ~7zC1R-^tNn)^=z6sW;sL0>UmzjiDUfNVNoaXtJ}I5GAv=SfU?iIk_b5$_zP5L1*(YEB-ytEIL|qX+y&va~&{|)oGL2;r6_j%#ZiC;m8#FSz+uDnIk`lL|qrPSYr0!y3lG43loeXJ*$cao5~vvw%VWHKQ1su-97=j$->3edOH-Z9)^VB;uMzE7cQ<;nt@4Ao~wPPP1d*zO?#1+d^=1Y>?@Tg%6d30X%U1}`s>2)7LRozM>s->Y#S3`z$|ixhb;us4u`js%7@4QPp(u@)FUWF`<S`-EUdwg&|`WM`&nPw3N`}gr0CtXu!vw~83^pXNqmpJalblU<%&oAEQd@-l+!!-{V5eOfM9L(G=U_BGD+mAa>C(FUdS*0wtVkxZAzE2e=Jip+eY#|1C^7E+>q!;dqxeVCacl=Z?9(l2qPgrKF&H66RHs`IShxy?vq9!byg`{#OED=bMSHemGwTEn^p}_1s3(zu)$m6BMFsHCnDU>3T;92u2&jI^VuiZ7kmW$S5-PsnGWPqL-N`sqAm!%fk>0bygh0F*h7Gf^5?Q7vpApeveLvKFfgBL^>~s$75B)vjsVrw{Qi{BUuVG~rWiKi#OLR;NTlxJvvJl_uq9q#&*M3!5T)4mGaziQ@^d;leK=L~S3JUTop|Gq9wWZp`l+C>Oi0l3z31j;N_$dS<xdPWDWXwjjceJOK|MO0SDtRL79`Rq5au1EkU|yf6v&f2lL(SO1!{(vc!{!7`Wh&hT!SY~NM%&8G;;@ri>w{S`YZz{NsFilZQ&Hq^tm)2(o1jX>qW^ZBrJt@8g`#aL?i<z(^ARUKrhVO&rw>WD1~s#MioTpds`}nm4F*T$Ap-NS(hR7+HTk<Ie`YG<)M^8n38&>-~eG$!7>T?ua^G3n#JMY*fWc|wzTI@P?ZQy9?{c^5}d#O)%u@?7)8%#BB@3$hhBuGvaX9j<B6AvL54hfra^iQ&iFWOCTm0Ho+0&nu=yBEr#CEn5ou(QmDny~QHe+5h5t)G$#|*;wZ0%wWCb#hQ+N(wiI=5STvY^WPDom(z)kPL=zKnIU6$p8p~^2I9OSG&aCvYyA+m#m*PO`xZ`<7=S6WftNFuIevi>TnWSq7d9{+)HT!ZRHR(<6eHa#8ah~D6)oV0Um3AqU*#R1FmBGg$`Y)jkf)Gsg%%Qsh;X3y~Fu&Ur9Qc?W-bl#fd`gRl0D-?AV3QwzNtp#A0yc5oDM?{n|hD9=jj`G}Euv!G5l!OxoN&IhKpZ}&+;xk(0EIkTr2#iHikqCUyB&o!0Y0{*j=RPB}Wd<}sWf{!r9JnIBLJo)QSFsPHDzw9Ix@x|8Fv*v8S~kv|i~f4FmOH56j0SPH22-U?wdQkXJ&ofuW=Y2+2*6vlY=)qhG!~!!d-J8L&vVoXm##WmobVa3<^oVd>Z7C%tAZ0kE-*O{(4dZr{!rs0fLXLsq`xHG$PC_;a@{C!N9KHy`+xw|k*Ggn?dBUrA-)+e=i}u6_L6blI26{e1f#8p&hflm1cl{qR^H8(yP>c!(WFw0^J)Ds0J(uXEz|)%J(2HN3C+nMBmilCF|NH|Oav|qqL{;!O$x_}%!9cPt7B=r!z8a_6|PV?QK$t^$l%_Lgq6~+`-`L{9dlNhLNif2ZaCdUi%3M<`?iJ@%fzx&n>Xn7V7c8}Ggh?spXE$VAdBlrJTio5Hh?`C)#!qHHQ`A{TUr>nf!<1}GwjTnA|YJaRyR$*-nEGoT2eyau-K|c>NL~u@YcrmU?<ymz7&PcgD_KAfdo&{HqMlgYasL*a!}2sVNZK8rNN0H8a5PK&Xt;OEu!HFMF_OAJ|_28{etG7ezMroq4qt09(Ug}8bbD=P_ZG{|K-|+i3$J_j=*?P^Qy*TAO_l2g}dn)EG(Q&_2uB$891tteoHWNYc&V%;Lmof_uyAB7vt$gE@=PrtCYHqiQUX$U$Kpz{njojUCi&CX4z)~P3E@ROBV7NATO@7@47YX62XgTX}{^k<(-iWxE&Lwz1~scItrXL@QVEeF?awkd-j}Fh*c4wiy^F(^U5HEuVU-skf)Ff*9eD|yJ+@ZE0xH{GTkn3*f&6Lsp12NC9%Icp<c;IHV}9BPhl}hCt*t)Q|(J8<(R2+`H_V|?QwhA+=%~}xTgSqJ@vt7dEGazmqX--=F4{SZ0(6m<~;3V=51{041O(r?RVO4v&&#xzeyWryN6t@0z&>Hdf7J;EvkXCq>H*m?asmMzMr>tQuY7VY)j4_n||-4s%bzgc~76?@EXDBIcaP1(}GrqYueWL`=kLybyIh`aAlZF0wu@H$;C80`OF~5y>guBpt93hjeTN5rrn)1er&*Rg&@BQjP+R}(N(sme+iZuA=d#+E6pV#9@G-`-J#T@prf>v&tYi;+7YYA$Q3}w5!U>LKnMuGJ;MNZo~1VP%rjHbUq2v&x`06W1Y0By%!E+_3uC>GnFjd-;do!Sj9A5kJ+RqXwTpe{s#)$i6-F2k1kxC$fwl;=$>iYoV#LzT$qB7}G_H!O0eB#@Yd-ci{Fl=bT7xa!@nKE%c<9I!5*T_`M36EVU3|Xc-_S?e@i-C=-Cmi-4EemmutG50Psgy7Iy?4@;v+4$PbZ=D$kB?&GDe2vW~E;aGl#?}&*IU;%i`PNW4hiPGLCCBq<VEr@@!5vBoKD7(EF%uX!`g<mstq;V&|?<RT)GzeIE-$vKSXW!tYL3YSwOqbV&kM2Wh|xeSy-yaw>-ctkCLs>L%zG!rCAijrWS$R}zaxJl6lHX!KL{R3j|(MrV_)zV}LR$j5*s%M@UCD6}f7BSQ%wobA<Q?YRxypwG(_G=>+RP>bL$#1MMBnA&W?C?3Q^0>CsfQmnA7O;J-JVKwO+F4JEO{liz<B<-{&IfHltu<_$8VP$Y;$hEQyVial*3?fuSChCMmjTdK#Zgl-WDR7{Lf9O`(K4?2l)l37238jmupe;4FVLj^4M`HbAm)w)}gUq9+P6^C>5qIUc_~n|i!Y^I=nr+r0yo?lWMCUO#O9d!&(JUriXk1n(vpzNyNo8e+(+YE#fp2nAZm_(kM~xG2x(mj{wHWcYg5(Y0ycuDiziX;P!l@|5f@y;92I6?ELlfg>t&J-jfy<<XU<Pc$5t^;=XEY(b!qwO)>ch=1AryS_mGq3~AM9STO>$mG`$d3*7uwqh%7F3v8=M;8#(`b1JXP4seIze+Ci^etDki57Y8uepqZjocRI$b4$zG;77u-nGuj~azdTSSgH2XMDGoub*FbT!gfORx}ie+L$QVL<QYhVqHmc#f!#8S1Q@+9wh4|?*0BG<-?ULMk+2C6;I_5oUZxx!i-X2kHqt9*@(!0<t{PeV!-D0M5wAA>$(8for`+ky^Ti!|lg1zruKw84+MB`r|8;(~0-nKceQJ;k8+io7H6%E6sa(%~o;I4uHf$-M*Iyl$Mjmm!=O$u?zX1rAbre3VoAD+sHd!toimwHaM<k%7%t&>z{ZL(v;>Tow7rT34DenY?0x1cs9tFR3B~G(au3{cj1G7xJmqwZeywIbe`yHlF``SL5k<EDwbk1rRMSb9DF>HA}V24Qa8<w#6!l&S}H;7DLk%6{O9K#tWv_7L4g{kqk1}T?WrFAXR0WlR1)=YDWSUl$zltgqAkaE{tM27^P@+jDyF81v$uXTT0MHGW#c>0<V?`#tv`&joNRxXFTG@LhKrybwEIxK5{^Y#CzZCW2w+IT}k)kpd6Pe)YMv&LKF<q&PDbJa{RwMWHz&vs#}v?wjz}fY+a;skb(;qda(*UIR5P?%sOA9rFiRTfJCF1rO`E!F|2o}Occ5y0+tBgf8bAu#n|I0N%$;JCU-Em4U_}oH4Q1W^%<lWVZIz)bZa3V@J08Pd*B?4+NwGPU^EB$&4DT+lxlITWMyQ`L1#}<D2}AsG9EBd>nGzdA|o|->(ON@MnjK0QAPmN>Z_Lu;y~MfYY7fN;q91<6f^|A<K)losFT34sy~%5tOaz0yejqp6}I;oM3u=z8Wm>w?7Ksi=sf?BL*i3^<ru;TmAFcI819Ehq8y(38X1gq-P!yh!*;>8Uxnn^xoxfeo~f7H@oD9Sd#lloY=Zu2qM8yt0wZc0M@jlXX@FROdw-Q;Cytd9XS1nST%d6%<E&{`=$3X{+0VN-b00Ei$QiT{sMlO>?o@VwtGcG!Jw8A{CcXk+_`oB9aNbz`@z<LPmIsQQH;-AU^JP?4OWH8AV<4G41}%Q-bb2H*v6)5IC>JKhBkq%AxCOi^#Xw?`Q|kD^b277|(5(D^nR9GmKWM`emT0{GcBqEh^+wsW4kN&G0T*j-SG6{0NVOmnmMCW+9>CDOwSN{H=70@JELaj4t@EJw!$_y92m*q|YkK23@O33o1G=GG0W}*dH;|{Op)=Jbj0DC?Ua#9uGP{Q2RF7McM{#9o=fpDT%-UQSZ2FHB*QD)QV#&n3G*$ui^dNy^%zj!?*wJkq_)2!q1GcQbtK+_sJfh~>0x&d&=2CUYp_xV4uX}|8&8F0-d6XRvU_b&nDBWhSk#9UINbjXT5`&#3+gul%9Jc{QOjX3zF05+zf=vZqn$U;fYAytFiaAmyT^(DpdgbuTb3en7Xe3787}Qy!ZPHe<LmY#{wQo(HfhMXvv#8Di_`omjd2+Al<i7%wS^K$F%#-`8^ClQX1%N~z29bF~=%_bHGm|mxddZV2A%`1T>1K-0Ab-=}mZOz=&+`-&s>!ufwQ}$%TdW`7TSH#tVD11#8LuVDe)Ke89EWB!N%NN$49ir6&I+0+5*u&U(&NpN0?PXz1S%eVLsz>e@JQE`^jDX8mCc1pXENT!mdspIhXdgNtXcG2>{GghaB!L#X~EwTTxh7y+;!+-=cFks-xAII8WYdso%)cGqQ-x8AQ|nry8S$y8bbY!5ugW974GAs{mIHoEnG`u#Z=nl8xK!TA@8Xr?8IHhmgSW;QEn=!fDwiSqbCi+#aVD+KXZDCb+a9;+Zg3IiI8n(BBF3#z$xmw6(Q_AX&Koa3Zp7nMAf2?-zAzS+q(WVXyf&1wb~}IAfi$ZIAK6T3S9xJ`b!R7H)-gp<tY5^R*aoS;k2tJsQ=Ao0|MB`>F<9>-At$$zR=eZ3ncwceXe&f-M5y-#cI-v7rh2kbhV!W8p-5+lMqBN_5Q)jB0B0k`%pVPm=RjG1V($RAj+w`*BUZuo;0xjCJ5Tl;tN9?NDZ8>5lK#m1572mEsx~~eWiGcYENtOj5zpvnP)D74y)`UZh{b3d4K@TN+_AmF!0-W#M{?WRR48khy%Sg64|c&2;%^9m*}GDmC%i3H@eYx4|rd|DF$JCnU!=Bq7&&6AM3|T`w*GLh{fgef&2?p=XPLGOy=MW()6`{Z$<{P&C@Vo_nv@+H3d+|Fn$~w1K5!8z|kE`*k7FHiFlF8w4DEc<sDs(3WgCcXkHW~C3q;R^bA<7^V7nky7<H;*HuuCVEL3W9xMW*A#@-+;+~;Eg9>p=WHb#-?YhIGFC`jA!4cH&<6q6z_x)*jm=_9a!P2clb3_`NyFaF};L<2hw=VKsCG3v?hn9QcFhtnYU2jsAmeQ9)`jJY6DuHc4P3<93e0AHV%4`bZfEk#Bv8wvQ&B_$A^HPUeMfhyBCpM*=y^(h;?>x(J5cp!A-3TXgd_&v_%ld}qG>XS<J@08D(0v9QwXpsjQZ_MgJ!q^rgWTQF0N%6kx?76p)+^eF^_5a%btHw4^@jrp=r7E_n9KfBlhA_G%N|1RC%PfbNs<_!z%6mq4Jz96RJC*1DlN$a5*)np0svnyWfN7EH&)LohORz(r`vs)m`-6M(1mSmg)(rBaoH+5(}XG^2mdEgd{$_Tj1cuc!&lkuP4&LMg#<AfE=Jgpql_cAkuTsEx#$ZN;e2v^=1R%#aDDF9GBmcjR<)ewYk7wono)$tTsb6K#uFz5%_mht+;o(T6M>{scAKP+u419u*e?e=acs8YPtNFQ4}EI;Q4z+a7F|gLAg*t~-45S&n+S_Da|s9lN;(HCqF5-;@EBjk%a$a6d8*fhNM5G^cC%6ie5#hR=vH$f;F-Z-h76c+{G_1vFBO~;=L{6YY$-K{?C5)&K+wm`c5ncJBruw1e)D0cHvpLj)Kz_z6{V$yz)qg8xTgLrtmreLu08g08@g=t=m>?18(DT^O_}P0^VfjWL&Se^2ubncqhH>IG-$CPk@Usn1t#%pMY;zz{2*du??GV$y(zPasn-+jX(v7u5-$lX5efFIAc_XQ09Lb+On1ZQ6k4>W>-Epxmx8^6p{Y}u9h4`gcx+yj{90|t0fvmm<RD(0=xAF?*bFZ2NL}II-FGP)O6awK75IR16E>JOl-zn2eL4pV2Q`%*&v_&AM5U;W#7#C5PWtLapCu?~*$A4t3w2wW3KtCb*vFwx!!UH1-s=8rDCHk)Vho23p<u_xwMx8X2@KX(o8j;`q{482mu@RIDV7LoluPxK?;F<xDErB+5jLd?>VcY5WNVLhz~A|9OcjVzvzXldiG9l}cC->>GWnuo5P`5qUZP2~0GCvLRr}8F4@SMkwIJBzyg+i=e4sXo&T&`Q-O^QsEEWG8KnO&Sg^zmqE7X25*`~v8Hu4Je?c`j6EatZ)AU;_K=x$r}#F9i3`dlz8NDUI@Qv!~j@7=o|sCa6f(wH3l6HdivWZrY3dGz?kirYdB-YCdu8TREu=KD>IB5*6D=dLQZ4OIIs5++z=;e0IHn>SVj?BmK+ay(xx8<?{jew}LCz)DGsEG#iEGud{zgtBm+v0SQ}#0|DsHlFD6xrtvfiSXZG86c5A_qt9yCuMUraj#{DG6n^5JaKR#yx7%er;-?uF1mFaI9T`9yLc7cV>n{PYjw@vvv9atqjCUHhGP2}iU|8ec?`8T8-=}?<HT%kDI8hEf;6<^Ud-Q-P<0b|sM6Oss%!)iTE$VNi*X`cBU%J`!sdxIm@Jr4@PgQlPZr$ru2tj^T#ZdomHYn}BCUE<JhuJu=IIYR(*aW>>qQy$n|+a7@gO^Wmh!yZ=_#=ZtqRf;3**ZNb3CK@piOat+x%ndbfejDBaXI-g{+>eOlR9}FnGPy#dfSy$z2rTbxd%|RVeT~YbI9cHO{!OKs1V7yda@c0tztYb*BF21`f;18Tdq;{;mSy_ihrN_RxhBVMqc%#m|@9eF13921s2ei|O9gp<zyIB0>xOI3=t+Fo1v+tK~sW6qK*nlUakhp#wXakwLGD-~$G!3W{@$HA>OYOebHVGNUMojuZiOwxGem=_PC*{3EBIxbN;i(^tXWZZCEuBI1HQ!zlqMqI5I%^?%kI8fx~?lv*4-HtBt4Y{E8TZi`ZLVmSGmb0p9jECRuXbx&5}=c~vA$&C4f^gvpPD%gwGHP->plHc-RzBHfXBaOJ+LZDvsF*`o>XfF}GoR0eq5~g*TxuTWqw?}~6(j2I7A~Z`)xJ;LoS>Xw2;paxqaQe&5L_39^eZ9F<vfDeUOiR2hcmm4J1~v!GVL9<m931P$N((Z$=A{ffQNY^Bli=MH9usPfN&dwBN@HhH>-aj?zHmv8($prLb$=(OBP9wM^woG2QFnVgNEhG<Ck4NeB1PvyHAFc2te4O$GXi5X{;S_?va?H=kc`Ic;y93nalth9i;Lz><QwD`TXrB9>_ST?xbm;;uD>J#fDWxYhK{iqDIe-pJs&Y<rH7Krhk-QM{J@qIQ^rbtb}kId9T6vWhi0a@>uO2oFEF-{KFX*Xjwi{2&}wn}cjb}G=d;Q9kg>>BcPL^CQoVgbEU+!CF?x-n7W@YS3KcJ!fRy*hOFsujWZ=8S5DfsuqUYWjR{459IL}LkQTb(Q?g}PKn~lilckPII63l)3su8b0T4FZ#kwg!Iscap(W|U#Hh9$nM=#<T)-FVd?|JNMH^t}W*Si-AfML?8<5pbrA(E~^=7_RVlVGc%pRF&bCjTA;olcGSq)HO)Od)rv)jYhCi9aBd~j;X3sJvc&d80E)wLID17-YxMenf?hn7O>B#e{Kw3;R*-Jm7U79)K{Wj)B}R#BjXLR(efwleABwED!?Z1H2+?B%n+g9uh(mzW0DGgy=zK2|GrIw*_p-ePiFu`fv=shwA1Zjyypq;*{q#t-rzgr8(;0tpNfmS<%siI)mVhSoA#hK#HG80e-SD8;VhGd7_S_W&Hq3kp`p<IHo|ug+ct0PDw*rh6(Ccpe(YKk0iGn?TwG7OL}r+)&4m4~7)JNvey@$K4Z_Y3u>;`U0i006Lr}-ZJ)&=RUg4FxA%9zLn~EA;u5{*@O4p#Ab(VD3Lle}seeXJ#BhRsFc7!AyOwGMfye40wxkeO>i6%yKa8N^~T*Fuj2vMUv7z-$z>l0#1o(C)zqC;o~U<5La0eGcNEI*Ni;o-J#T|+WmPcWq+?%^;+aC?n21b;TivkcR}az!gQybtg?B9*&l0R6`7{p|-AExY3?Eu@Ps^^8YTPhvMLvdMced@}LaF%57x+>Az8=NX~p;bl!2i;zpGiLm#1iRt#bjH}i@F_>dV#e7ap34QDdOAp+Ce-kbTjFNqFoJo4SG>S!z#jSs6e^4AT*4|6&o+4{h>z};zm8=6!aOBlI8a8{5fAS5<l}AAUdRoy=M*0iV5QWM7Q3Tgx80;Xg<mwd84a4t$RBi=*zPdkOG;$<t#Vc~!(iM8O!LL}f%wBU4t!FWd{6Q7Vn$&#@vy46dh(`Tdn<@>M0-&?*Z=g)tNU@+TyhS=IvsKJ`eb=P3#ZEb}of1fXmN_tX;o?_iRuBDS4q*kVt=Y@<UCL5Go1uilq5n>`uuarySaq(eK>o9FWsA||p-<lb^lcpW&PSJT`Mgz#=0ma*zy1jw(j}M{dVB+saC@}<>Gcbl$=J-cPU579-(P<ju-wvIVxFVsZF@OW3h(*eIDL^$ua~9FZfTAhy6%Z>*Jr=a>wfK6JR&5#?J*t6@!=$9kCL)E^mv$=seNg*RCXp&)>4E)*l+@DXOSe@^Uu^~LnK9mUK`3=*><q0v8-1G(G8g>;1(B#7L6phc31-c?R?*`4Gqd2XvgSp6f;ZnNR=hXIh;WNMi4uYjA&)7%4-#1k4%rL*4q2kXA^p0fRfNY=d1K7?Dyxh(aR>ZAvH{R{G)0HVMfYtcTg7#!%jlON@q!+3TXK208afiL5t+FRm2FrHH<~Pw%Rsczlrdqa5wN55_eplzJ7>T$~aJ$*W6uT5|*C^niWsy^wc06!@xP+;O|6;nOh=iPbFCNFZ7sLTtBo-n`@<Vm8PZdks+m*{f&hRWdJC%)>PXW+N6aVs)0ky8kKBVpzfc#s<nK8>yuFkKo>lH=`z}FrXh}-i3owa!}i-W+kad}4iWnLPz1&JuC`fvIH`bBOzE}vnuIam&OBNC|Bvpz>;?OvoO#~|?y5yoFFXh#dFe|rx;;8diZJ(8s!;q5x&s0htpU!J6bE=uItyI>DG2Jp?Z}WjeuE0QG@1QJQdW<kXyQj*DsNx~Kk5|1^97i&1I}70QHU59)=)^s)?F<tzBLs>?IA&h<FC_b%A<)mLa8heKE$7$4K(wj<XO4fBm7;>wyFU%&Uma0!$Z0&uo~_PqJSnp8(R5qpO8{$y@P9rIF|+e|3Vzl<`EjfR?q`vJ)^4mxJKbm!tx`#Tg!h8_3qMaf&!G?Va<5#QVy0Md2uNffULD&Kv_;*aqy{W7g}lOK?xMJdL4Dua5(|HP)1%u(_J9)F#NZXF9$F1PQI)-iF!2s(rw@#e|$V~JV&T~)B825I+rCbWFp%{Ss~`YQ-efC8h*sgKwH4kr6hO$Qn5z@R!ndl#nW90-y`EEn8vhlbZix(Y?BNV*HqlQk$q0!39vbsG!YU6Tl9~($&F{vxkB$_y}19r6<Hhcw@gj|v}paBVaz3;^M}#O)KqceXgL#DnH_5Nqao7KnazuxGHispTBRfTUXi~_@-)(==+hr!BP_5Fx=i6729XGaqLhe-qbjo}jMy=ht^{N|{7kjZhj0%QSBPf_MH69M1uq2!)Xq4G#5TJ`4^y-WFl!gWn<PJvb>0{|v`4dJ+kDMZ&1m=nE8N3d0hU0FMJF3t4lX?T2gplA_+e%UMuenr1p#cN8h9g--aXtM4Bu3Se-tPqUcbG~JI$K54)=>v?N$U4;mb{YdMpjFM;j@3DYWg|XFXAHHiyZQ<c1N+BneZZYeS=I0WJanIcQVnvF9$ssPNd%g(*{2n7IY`y<;<*yhuqkqY@=eaJ?Z4jDk&)cngc20d*l+O}+s?yhuhu6(CA*V6yV|MWoA<8g+YsF^_YoFk)@GzM!NoFp?FhTPT8}-j2d}a#{+oEVjF7WxE2w;c+p|Ih%m$(}5u_I%Yz{q^(?VpJ*IB@8+C?i+yAr+&9XALIcD5+}sOQl7_{RK5%NVh2Cs4OR-UBbDBVZgs42PSZM_(E)6q!H>aT&Lq;+tvZZFJ=HsP5l*S8On>d@wV(Oj>ywBUTP+qLfWU;T~BC(F?@&Id873CQxk^S7*^Ek{#2A3D$_~lK^ag6#@HP{La;tP3^tI@~;1ec~Ck~r^k3h`}~dKG10Wlcl!UnwM?MQhwdvTh4sRxmGK4(Dq9R&X(lwiR|{g)y8|`6VbM1A+=5A%Pjtt;zE53>-~*BKAi^q)S%Tr-u3)kzqv|jzXE>wc%LQ4n(ZZeoqgM*e@;38Nb5@5y|3=IEJT}%z+XYwVR#fdr;N^YRo{P6Vv*1+KLCC_1Bne>hvhiGc+aY{L>?eZz2%G2jpDIN7dha%kX4BA*h`Qd<Z)zgUikPs6Av`qWM50`6S8oUZV075(kxJ_s$_x?9?%UTy<lxWFLws><Qlem9|UVHDwzb4kGpCk0Q|(uMB$>S^D+`&;j!NY7CqT0Tf|UtXU%^b330JEd$9y{@~a+<+?hc9z?)+Ryq3~%lL$HMtT^JcuyVcfibGYB->6t&LXnflC{gxruwZ?MD}o3x+j_QTns@hW)GgdfI3=#zy%aY9QneoCjF7Q^gT@5C4!H95*wzffj<_YZol1k<~E0NXWMy}jRQOlfRgvk5#335Mdn`|oEiRT4hP&z2{Az)-#?1-G2h_>-(<uMYZJwDKaV}G_Z}coFzym2P{ohaYPPqlekj7qX}NKModSjr8!sPiccNS%mKa$F9-1mP0wk=O_!E+pq4hSjjOA{_$QH2)UU+`8@Ee|Gc)uYyu!3Of1jm(E#&HJi4xrk-wEasCwQWorI0k-~p*Ew%9|?a{`%j0p7LBf(4F$m}LX0Nwf0jt8Kn`17`T{d1lw_(ILQg<{4!DqgX|vAlx1Ak+kW+*htG%~z+~hb?5Y^r(sb9g}0n!Nn=vm&s?R=u$l#GIkS9+Vb)Dq{WZ7emJ_ugY$3wqFR-!s(x)|6tS?n@57G=bj~Xp}vwBH^D%X@-jBkd5uy5?#9LtX~<ptk8w1lXxhi#8a&Q?bjO^W=akM5{#dW$;dn3${|%3W}-rT2%`7b*?XYd4WHr(0AqNjv7uD0tc^@i&#|{z=~%UD&{jrRURp6=nQwOC=OY!Z27hQ^GfjDTCh0ssP#;gHX2&B871$#LZ~-vJ7nLIu<U(Kcj(a?VuJe42i%zsT_MRY1B6?>KHiF<TKqfx%HQMPz`pID1^B_@YBQKi>@=IdJ$O$zlK-qF~nN9?%C;Wk{RS5%(uNeepYxUgz=o2DmBG9JY!=4y6OPnG1Zyfdw;SzCFYEAd8j<;D~ZwV8(JV5CNfE1&^<<%6OffQE5)>ft34#nH9b*u(l2|(D*BvG1Zq|ZM4K82=D{qaRra+103Gk<85vML)_$<{jkx5PsVA+H;@FU4QuvA~!rfS#&afjcJY+{WeTM3cb7L$qAxB(|&C+=)GZe0N{}0Ha%(la~h(Arqj`Y<%6Zp_%<$<vV2x{G_<dfYXp!rQ~Mm0WK4W5h?_omy4_kMWf<qn3Y3|=(mB(C!-8UCX<L7Y5LcYdYm^?CM75pJ}-z=3=5iLNL&KVmHw;N=J56(Z?N&_7d8t?hKM6(Q)@vxn@80UH)(1iAb1Ghp;@rR+M=?!;$>y9t!v}>07HDBN&NM;wt%O~G8NGipsMIxrRP9J-RZ&_a7EoXo@Kh+A;ZXqAoxhkh>;iT4tZ$$_Pt(6wtP5iHmwV$#?`-gN5b?oj8arj1!_d^xtqc8(f@@5fW%00E1JXeQ$^PeZxB)J&?w8^@$0s9ajNNg#-w0TzUd{ypeF4FS?$7zf>+fz(C2-uX%`V(5UkB-^FQ@LO-Lb6E9A`m0VKSOxep@b!34E`D7^HWA@V>wPo7Ke>IgcwwoK~=n?Wtk$W{U~|8e2>Xr1+QYTQFD{DZ(TMBO0qM<JzA&z(B^>w(sOtl~A|Y+|4znMxw&?Tz;zIU)TDWg|Y-RfuB%`N!psE~4h80kAqUhjSbIn7nU2$}4dLKM6-^VmhI7WD@)z;VZU5`qI4;D2drwFPe0s2g`|tMR4C`qE47uF9OmjZVc03@>N709?UUkM_5d9GZSA2h_E`8{RQr-j=|QDOE`gohir^q9Y_;zVoGqpIF#LxXU=&5k?Y_%J6jpX4P=5aI;+fRhM~mP<d*ui(ThsPw2y>?u!cr0<P_tL4EjqpD(BeYY42hB#Lfeo-1{k1qA#nvRI8P+1i!%8kQSxH-eyqJ2=Oae$5rWM4V#w;OT!R@^}oNxwdtBavb$fmVe7RL3eJQo;Y@7y;+E0R##uieWc3cp>L)@ZS17;Ts5cxJiC5@lSc-rd7Y@=Pl5c<ar1W_jk5$>lX8ZtalKP-&FD;~?=h}H<`vyQq65E%#hV^uAT(qG!JNT|&{|XDmu|$<C6A)jo+cI7Tr?DG&f|%_B{;GWJc2SSp?($dh!1;QG+&nZB;TFsK3E&K%XRzS`SxVg<#%7(kJ&A;?n=~%k+%Uy0(D#qy5jO>A%$N&<Ob=&>t8v~=7Zvf&$sDnJ+0qDT&7N5VMuh~Bk(k4E0}k|?0G)<B`8gFwe7UoV)yY#pQ;^fA*fy9mMXN<|rS|Yn`|EC5Qm_f!!|iCEOd}F2aezP~vVTGW_={OHj>x*F8F5@OSG}i_x)_1*+O^M_{}H-NWTnYKVvED68B!I80-<D|ZeL=jn!%!$T}afH_bf!}Exj`omtiHmMv5q0y{Cz}(05RC{MXf`dpa=Jk;@Rer6-5>#NK01g-0ly5!8z&Y2wtwDq^V63}cFt+g80Osy9yf7~}!RHkhrnzep9Eb9Qo31?9xo`d1K-@IDJ;hp**zI6uH}jOy1m*xSb<K%m}p-rj5%<mU|^;Rc8AO8{*K&5n=r*j(6C@&>QL;;1P`($UNH{R|~6-b<h}mJ5l3Ztsp+F4el^gO<o5zb6{uCd%%;PIN>CXuYR1u+oW{j7}pc9o=>ae7DHx3m7n_hF8H=cGIvUUpu&@biRim?#FFUv;noCun!i!NZf)TA|irGs1H&S20`d@PiW-eqwIK6R`Vxmv?<ooTF$!FZB;7OTq;rSLJ!0i$M*p$wLAT}=XSblF4-#?t;;n*D{+NWr^&rqpl^vD!=->Ltz%8*>O>UONtK&z1yJg1nRr-&0N;(=pjZu0EO9~MB#}$BCYb*<IT~bMi|exNZ3D@7Q#l~VtN;2mdXd}`>hk1^MP^ZQpJ(V9Bhd$1?4D;w8ySS&l!!^i*4#}Cab=%V0?)HSfEp7!x;Al+YjzgO`khmyLU(G_vBMF<2sAYemxhYZZH+$;znAxQhdH>LNiAjBcEPSo-%~3IhmYTU7HvVz-0rEv@TfWQ)>1fEjVC+rrrO$@2EW$IZ3M+-+9>R_mc+YALSx>1=!;l{kQVc#mWi*;Uv&&>o%Oyf=4|s>a2)DfP(~%T!nOSpX~INxQKn65IBtLWg2Y$*vNC_xM%Q>l-v;Cu$BCT^pycUi#AnJXuO`6jP1AO@IW_Jxs}95F0bY#4hO~@e*&1EEJs3C24Qj3kUkYAy^PA{499txQE17IZ9V_!P1~*2Y7Ck}ylP~MQb_<tRr^z;E#EdTdO;BGUVngkhnJ1Mn(tz`8&_VXY<v}B0=1J*!i$JaF4aauON8|I?cypcWfF#}Nzm*8&5I@xxh>}2~0tmu00epp@wwBL0o(sOIa_2?BFR+b!gYc*&BS2^BPWiYax-UJ#6ZCzOCY$GSKRVPJ6i(ip@A;Mv#XQF93hmrRDKlnhe{$!M5;k3I1CQCOR3_M9a%&OGaa}GP-}Hze*BbTFvw^S{lkSG)*|ak^xnUx~r&}jeCtqMGX`qW&kS`q2jq2yI%ed|2r~Dw*jKcgAwPMAKsILaNzuE%b9)mUF{9m(XaI?AAX~y^)<{1!}a|l4Fcv(_d(nLT7C!6m;imlykK)S#mV7+xdaE1S<Q&b?_bA|FbFAOeMm(eINy)koMsjv-v@8+>6!Ru&&MD$9wgtGwQvY0k1iS1pc4M>-pRFP7!5_>7>4G4~x%3Cx8I03LAA@xm6;egx;Wg&Hxo!%qeUl+UIo_!L=_HOenOuH5a&8-C@(Qol~QWycI(}*MV+Fh)xk#dD@yGRRYSZ5ylV%&BO+5Bkejhr;Tw7$WtjWsmh`_*_Nmu8=b#!jEXY{%cA3KK{e#hevZRhfMebbIgnu?ESA_3!1^M=(T-!>qk-4jfMFr%Sj)B{*8g@1iA0rwn#Aqfr;w^Q?;O6AUbe*(%<&vd`d1okp^G#rnz|ZhR{MzElrgcin*bA!wEA!fT5xY`>0syt5+LTX>X3tn*Te^m#OyIQ_xYVgWqIjjns2mRoZ+u?1L#ct3C2g(R_+(aOHC5O^>VmbopnAylRu8@4ir0f}4zXdoDC2_X%?|7i}Mhz`*n8Mow%HD78i6~mD?YGPHLhXR{TE>W=#v-GuZe>hkV_2YZ4qVi!BFux&q+cgPU@vZBBvvZSP;0k$Yc-x|1{M;vTY*xt;(8M=?P8N%gtUA^^x=Cw{NpMr><@gYZnGIhiaq!<HHasEBWqLtYaHc)l69nfmM)1^FwSIx~J`u7Jxw@1cd?WJwr3tiCwr09!F@@jQXm+>?uuQZH)txgc7`mY}L=}KhP)&)CGiN5ZTpbX-(P}g?s%y56vRazTD`rx<OClR_xF;GdFI=d|4)BO@@3#+TITSL&CaB6&M90KFV$6Q=P+19!HAd5-0CV;b_=ZfB_3!arw&M;00^8MCrYK~OxVdgMQGY{ZlP*S`#MSzJVU(PgkOBHft>qu(GzQnBn9|=oa}@Wq3Z?;Yd$Hg2>+x@?VF;yx`QK)t33SNXf%7ap!!;Eqe-3*ld6DcHlFlNQ)4a$nYooA1bO(^?fN64C^F(`Y3M)AXCs)c9q?nz6uugka2EzYNXfOzxt`BX@rT*^kW6rvBhaJnImWF0%ReA8*ufGHF<?_B`l7Bz2bJeuqpLz*SK$h6h7dtr*LVlFr)YegCyG_w>vRY|S>BR$%ay0QUEm&ivm63Zp!8nE3kne6p;yZ?1P-06V_Jy+Ti?wip(o9lvV)L681<W58=H7r6jkA+dlu?@Z`(n*=Gg_x7Z>y0af)tMc#*cuUQlXS1ix3jy=-c;-e7aR`sc65?<|(u8pxzSM6RV5*&O;R&u-@xzSN(B{8iYv25#@YWVGn0@4!Z-q82#*pk`m_U$Z3ZSB}5Az8$I1kd1eL-=$?jl*D1gd0q;5QZrOU}jrBjFOaVa=jXX__4;kHZQ-+FG=ajvSZg6J_q?@KEx-hoqsB?(7{^?Br?hq)_#8_3Z9)iD;#@l{}F&p|{633nRQ3FgNzx9i_iqvX{l`C2K535!o?g$N|r?!?$<Ahxx5V5)-Qj<T{agzfCnXv4rfXqp7II&d}gk8VVzQX`fZ?NM`hx#BVK3AcS@bT*A2~?iVmKvBTubhP&LvOS)>F1T%yK5#epJ)U#qfM>JE5F;uxT=-2+z&)+{I)l~K0MsHT|I>k$C(Y#r6=PoH?=fYXfkWcqI@Jhu2tzdmsYjgBU0@^QZR6BW_GO<aU`0e%1Tzswbn}7aO>kJd<|i6E!G?Gf;`Yiiz|Qy26z_oHd}yeWUxDP_zLW2AqvhAvp$$WyrC0ZAr5laITY(!HwVCY2!rPlJ_-Y^GNqI{^->4bV|l#B)7)Lhk!w_dH`NEuxt2LucEo*?yUsQCxl_+2Q04Zi3D&cZ^||VjaX_RIl{Xcyz){Ivn6^(-2!&Y_XB`!*9!#7^+GE@IP`@p>V!oJT8jb8>td_-!k@lO>l-lt2X}xu^W6&=zTyh4N8%@#anJo2IR&#3mOQ&`Ci3o_rLm+Bju{W-&zChBznyQg2U<YFpEHP{qL1r;akozXCmv;VvRKDN-lOZCd{O#(J5oGd%8IN{}<Zc242c^C1$L}jg<jm@c{2K)6bn-W&B|wBjG?b%F{GAZX;$Uhb)O@QAf+=vYJg{}yh77(V2NdDGr7{qjSLX};JfVQM;QXmyoK{|&k#Y(GoB7FDZN_7_KHMkxhIfNbTgYb~R14FHYWo4TmVq#!^=3@xFkz`A4Z_Am^%zdhKVXN{(XZ?Qje-zFdX0+^KY8%-iMjV}aIuHFX9tb9uA%}jD0p?^2cFjE;-ByvZ?^FjM?~wqE!{@hg@voO4s1@Nrk#w;K@&_?E2hhVYXUFa?l-+}PNH204Q{WBSlf_%SBiVuE*D|1d?HLZk#_relh#ybGqg%^)Z*}1tADn0#qlc5to%-td%1VCnG2(e5dse&V9*qd_=g1G@ARguTLxGhiZx6tIOqt)ji%DOoZ^MMz>P-V&QhBvA<%p@e`nOsdbkMts#m!kKI@a%v7f_<H73F!aA=TExWmt1u+R<+PfezlJIpWf*>&R2XVdQ1M=5E?^p$Xa)$RI$&oc)Pf_gpfd(=&)S6ke8EF0*LlKKOQ6a3tS3vxAl4`v|fh=|{w^Ii)WE9hNY_~11jR*om|8vV4$?MH-_VJ0FAlwf1bNr0e=tsog_@?jA<i8;zVUgY?K5boDifDGYJkXmvG&Rq!H!FxF>y7EB{pAd>{3hCh25U2z}-D${P75GjPf(i!_a79%x0I?l{I2^^#{>Xk(EdQ5*iE%ea#bV7DYSg{0@pUQSLC{ealvxP9wMZ_zywc17)IA|<PBPR{oDgChMZaoO5FeHjd{y%zymRoTdLfjB2<wH<Q?_<C2rUd-t_6ClwGLa97><!15F<x?jqVd1SYS0K;5KZ$l~pa&OyhR8<ar36mAw@7YrJ{iF-*e#-wJm?6-?z0Vb@Rr!~)JJvulX>X0WrvRyBC6dIC!#=zI_L@oGdU0CFKF7%RTnxT~R;q%ZjeC%cjadvJ2f?;luE416Ua#+l5ESjDr*s%S*IJ`^8qXb)zrN{|^>>VVr1GpsoM@?s2w<6<4YyPIG?h{+ErPe0&d6JXM&(>H$PRtdt7%Lca()?Q5KxlRmC8ofLg(5F`zLwXEj$^@L|SdDU9A^$R67k&Iaf}qWbBgS0w>7v=y-_hI${Kfn>i&}=Kvq9B422zB4`_bWBZ<B1*_uwi%)#SIXBe?PpzkwkTDL{2L1lXnfwvZWIjV(;<&ZhlPj&QS?he2ArKU}o8?BFnX3*hErYq8q~Y1LQJ=dBPkuR^6^x=0TyBW&ir*JpuTU=DHpt&4zM0P>wBJI`uqR~-_@xL4eI;oBd3N;IkYR%|#zkN@M90!okf>^w`(8oLGfWU%UAeH*=iltFRr17Afa>ENA`wti|PZSjR|-d>;F6u{VWjvA}%If8~7Gtz>WBDq9}uFVbwLA!4c;kBn2>AqT8ubVrT+d}*Tc^;$8G8KLYCKV^aEM6Sa+j)h`2>PT}=ce7tUSk~+N_k{u>gF4x4(gm-*(o7+gyHW;ax0plL@=g3&y1@3>C+|{oY;%wb~RpUbs#5Y1G;MZ(biK+kE#DMvEcmi2*su=0_6T2G!I}4;gL7B+hKw%X-^QcdDOF8c;@O4N=k#G6@eVAV7brjqR^r`nJBk_K(lDmhvamGBY!nACH-;5E8=F*(z!d$Le$?!dB#_}xv6>gm3SUUh9uCLWAcOY;zO<L!KO(|V4&Tc8bB<>-z|%VU3MPrrLJ({xGL8!TJ|Kwh-fP~mWKAuA2!aYB6<O@qZeNFi#5jayxgR3_~r&hlnS?~^nR)zrB2(!V;mghD!vQ2!vGyaUdjn6=Lr%zh!Wc82=dB4O()ru&!~G?VWkP~`@p&>ieRYPcWCKoP)oKC8csfr{*7!4zgP7jGuv?yWQ{dfmgGu;s$H54dg^M!q5p<pBI)^Mt^HjaaCHYiW^k&8E3%>`z4*dPMW>;YWrxZfxy%>jX7qLk2Qbr-5XiScXs(81Ujt&>)W3P~6g7xZeCUekjF@nXvL|UlYzNDrI^P@VPfl^1vX%o3n4ys8SL#>u8xVE%Ym~31<TLriiVQo8rE9bE&xkOr`fR^V!gfsB0q;~UH2-8J!4QhEI8?%_OfV*|7iW=GWoTjqOEOILjMPl5F%3l<u<#ff`ju6=b`Q>e7X}XQ&egHqh16<lytcPB7eiq<OPSH3p>2&Gbavk>#aS=hYXRzrt+DK@9ucVeXwGJhMVKO(XErx+c|4ocnT8c_X){tp2{3cwDhbRniODyl+|Ts73AK|TCIgX;j5gU{pj#j=z23=It3xBqHWqjnNJW?+NE(uk@sn$p*h~4ZY4Wi5v!cp<Y3829H7@Q6shP$Z6j5McE#b5|dEE6`po6dAD%}dd>t6l8qqIOBW1sOn<S`@_QRu)qQSM)J$@cIh-dv9nUcFh{{y<ZdSt!lp3E@XD6>oeykUtHXIHND%Q#fmc*;F8Kf^|(fNE~0fLb4J6uuU9P3Jxm>!RlloH9iYRZof!#usl@pB~f18+YE7gn7|oYR47o{Yha=Ny5Y5gX*sDYRrsm@2*a8pBQY=~<S7!bCbnqVzhZ|=NoAu;zrqR<rZj{Jesgn^K?VhCF!;Aoa|97rN}zi>LZn52O0AQ$95)raDnKZL7U`fIk%1|Ww6t&oedt3yZue5T9H18Rmrh`xaV6BH6!XUj#{7oAN2-B-Gh<Bor7M_O!<XR{w_3n41@1&XC>rbd_rgs6?;@;9cQk<`sTjlnmI|c;vwCY&$|gOV-Kxdkm7XPTQkUkSBjt$R$%ySu(Y;MKRzL#jGByXg40;Kc5~vBOdE?X|3V9~YBf)iu;*&z1NlC@}G0PHvdII33JkcZ);hQERT?@DJ8IkjzA}SeBcM;=5)Az~lEZvJJqEl|`ktjVXFl{YSVpo>3bHY<NY%Guj9o^f(qD*tJR_GCnFjBRmI(<N@LO=?cK&Qp;WUW&EsCv7juoj%naYwl*9lud0HDjz=`LOePd5buXJ=)M+Ji-LBsNmWOC#{N{+5fRxu0n!bYVnA6M~gX6KL%o`3JnV65060`84SR#Tjwd@I0<0tJpH~Zb)}r)KfGOQjzfi!IZKt~CZ}m@ID|#l5f{<q2;EF>CJvxt8o~s{8leltv)(4{S?BsTrvepM6@9gAgdPjq{CIgAhVe*IPE80Ry`qmQn|-0$W@V^53}u@!)Tfc5PFRKlqSSrjaL#9NXW-b6|K1?kB<P~AuhCG+8;kZ2gr?W1T@VzK1O!TR>0czd)x6rP?Lec}*duG1THDXBbEmO_EEHnlCCl?5m1g8UEXEF$sPQ)CuUH7bK#se|(8}iPDiF1R6`z55K2IBm<AbnM6H?wlfGdr28`FCxt?{L2!!=ZGlueJSs)8{P6&**!1^vf{tj1@uEy@X5wLuJb$=cf#d8IjjUST4)NfuBfE3w&dL`b_KqM}CNSC{O9&wP^|5&J;IVkPp<s^O=4TDNc&V29Y?WbJR1TXHO7h#<-?J(&mdR#K!Y#XX8taXd-(z%VRhc==LhXXInk1+)Xs5vbsZ!7@3Q<K@p-y`H&9O1@JhM~7GVwSeL&_-eEa#+gU(7JEgx$uDwYrkO)uxt>Sig&s-(*U7Y5gTp8o+Y%QNT_eAT80QWai<;Av9?j5LP}pk-COI$Wh&&nF4RkJ*l5X(N?HV~i5!V__0a+_lXs>m`?Du6-PtD$#i)PLYFfQrJg20&p5CbuI*FdSw)^?ewYCxH3;T!tM!Aa9o_B0cgLaV2kj8ItC;7tySVD<`{hHfrn+4(c!TyWXsid@mB)YEa@Z_!O=RWZBQ9Z#dAAtCmid#7E%yAt0BMk*;cY%`_^*p7YrI{a&9lB4KmM^T=0TK49GK0MIiQ*!}AzXszu8iU%`3(~;ka67HaiV`Oq<E+SwkR&rU$5*-It*gk*JzOGO2Vt`@44@o<zPrF~^7o*LG7AT(2v0OBIJ@b{S>N@_{QWL0J=UEw+{FD67MMf&O*H1rB<K`z-(27*G79MK0}M|>P&UPmd0dr@r|r*q6e?^>VCvn9)c-I8!8L#XU)Hf`iF8}yLpkFGQF(E-vu_365S?h}HxS)|3CB<=#Q9sOr^`NwQ#pM#%19X38x0N6GXiaPWl)sg<5`M?9)~VwN{}ibP-qkTD{ps1Pjqc*(Wd--C`KX(Xu54Yr*MVh<|e&=KJ=l4eCdC8+*ZFAqZZrwSt=(&!`oWCpOem`Pw2gOhi0h<LSIm`N3$Fb?#1t(t+Dl|;n$3LTP79WeIUOdCn3ek*)p-L^&yf|A!mr&1WtN@KTf?=6y;HAMHh8Sv%_e%sUiiSk~Ah0@a)}X`<VBnY{o=ZggMh1KGva$?QPj@18ryw(<=*_fM$~qrWxy`ZyWW-!&O=nG8_sGjZF_T&frm7<7-h48?AnTLstnG6Z;M$zaPRJ<tuu$@_wr(A&i9e-+L{ip>Svl827_GLr>Z{CkdX_3)e49%A5^kPcU`!g14uk!`k-{5*kI239dXwON=E-<2UTbnC}M}<<eBLDwTuHyeOQ``>ZHj7-!-0n^~SZsg^`#YCG>Nw>d4+%mCxOIEtc()J1~wqw~kq`w#_GY+Ys99-tj(NdeuiSVYV<KRpr@-YCpd#q7#gh}q9vgxeD>J4m7rMxw6?n~6mJ=Y0(wF8o2PApF9*)nMd6)*tl_{V&{`>(%XGB?Bnv!A9(EKzL;aMselP&Yty1-J0;6rpqA-4gV2zA3&F3U;wqo;8x9Pk7hOZC0z|b!t@sg;*2B!d2>6@)bs~n(5r;|cmm`mjMFL+3tEW`ZKFb$YAOXM!fjoR(<7;5nf-`PC)?oWX{*1{U&H6+*^voLuA21Q91qar?P2I4ANUV48;36{M_~dsol*eY{E)ij@?`I_0&sh>R2Y)->n3qWPgechrp_+UlxMymDlRP)&jfXghx|(yAK{VpSG6%@CSedYVLyP{Q1Qgn+SVAb6tVp$ovwOHzVKtV{-Q*YZAoHG`$_}u2xeCW=9BNJFOEAQ)Nnjql7+Sk{&~G!kztMlx=Y!5efx`9>H8F3n{tnSC9K_zvoSjMp<pBMo(9H1{$X#-%@H(f@Vgm<-4I&3KnVqSs_>)J=u&7n5F$Uxj+ofJ6fveZ;zw*>@m#DkO+`k-L15ikI=>PBbg+;>5iNtxHjFom|4r&J;rC05h_CZ`SYXbuTsqI%&Od9THQd=B9v)9*9D*K_@ug2rxtzBD_RjW62b~<Z5gB9#56nHI2MBVmAag<HJWZLZ)5h!d-=d**pwtQr?XM(a1x+|ySV$R7YaE{J*`G`OM)|djO46A5jEk-VdJz!iOb&f_u_(!faE~Nl3&U|?(c@6C6cZMKf0GYr!C{~NOBB?*6hN9k9aoTCgOkVLAMSZg+M!2QqBUfzNu;*`3?48N>1kZxbL=^EcVW8wF6o4w5iK>O&M~^W(Mo%dXq#ul6h~u&D^~tW`Z?cxFcppjU+KX&Py{I$)9l_sd8UTZ%LJg=|Nc23Li+<vKT7+)LY@mI<WI)0g4XRdz09w}f1GVQ6c6TGNyPO8ptBmp5M=oQX;;7bl~`PGNo11YLtYqisVxeHhSCeh<q%W}E~+Vt2gwU*vEtfiIL+Q?lO@p}%)^7>CVmOp=Q$c!q~v*lz-4E5nX}M64hZ0R{)d2HGNP9@*GT<izyg*@w>>Go4gFlKuf%07BPe=rZODX_t!|}OXOFumj^HgEs{^{K^XJ@SY6XTSW?4>{8A#bJ1(<@gfsrrelZk3{2mCM|Tszp3$;9VnHa{0iZ9&s`_=^fXlV3r%pxC~J`n(%bE!w1({r4Xp?x8G^<OGL26r(CTBe?l7CT1V9n1?HtK2mzK3fWT%5Qrinc`+hk(Y}6^IAqUPKsHAv5`_NUntM78L=Al5VFcPLG{HHlP8rj77RS^(fdnMt;$F`7H;_3|<AJELw2w&c%(6|}4j>qZ2U<1cE(^osDb{42oPggeHFzN9H;&H=nD_sv(Al9|Q~5#Ox{ehoj`ja_^hU2bFumL*Cnqz&4uBV^W0}uVZbi;+=XkJ>D{)osO_<Ja3%Fa3-ZLg%4HjJ?QkkkBud6CV!j|x9u?um6xDb8`5e;LVhr!uP04aN6Is?_g4?0fWLwZz6)Q)Mick1?yY7cVaQ3MG@&)Tw5IuHZu7R+Gr0iF~DJVFd{2jl$3e*&Wf)e~45VbNu{oS!SFIk@`A)<4>u5^?a?g2tsNf{;QYHU=xq2{~Y8NzZzBCn5{fxh%*Un30@<Y583+97Oi#44QMj%*p!SwWnMG*?pdpaXJ2toB7ZrUj(%bk`11bDt5$E2uMVx6eZz;n?D4ezQfvt5q2Y$0K}fO{+gEm=9dZMgZrX@mDc{O5;sz`6T+V2srPa6?a?<Sk>TRiXSbSIH8umOHtW=aPQAoVC3LY-B)hqw*rC>z^~|O@>O@u&Eo3xU{|AZ+KCs%|6uTHn?xX>vFp1(wLXRh3!zqmN1aYX8oLUtB0TfBo5pH&zFL~!Q-CfvBvva~H7XZ*i`RuSH#Trc;qyCC<Qfawo<>6-Eg{yu>dr7;!Y7<d!e`bB&CtYEj1&P>mp_GI*<tkB+P&x*h(0-&2v7fH=mQJ#krZ&5O1y=L7h26Y}1JuL1U6M*1*-lLl&0<V)e>^XQZu;#QLNVpDVBRC}z~z9V&jW{xu2zWcEFRLK6Ye9zk|y%DfvK6>XFDHXNRq}>Ln2BGK7Wbp0}-6#mmfq!hFOdHpCs(!jZ+mapvCfIgy9vvj0d>$oFyER_CFg>O_@}9%~A%TArurkUJN?>ohfs1P?@j46&7E$rJ=AWgXJYbKDlj8iW8LCRSsM)udJ^^E<uJ7TIPna3}v{_z_~^=a1_oX#LIiLwf~Oi(cw0P<d-=J7=ai9#VE6Y*$1M@Ngm`tMxXYLB{vL-G(zO4C0IbM2^k7lm~fjN_AYvCXYEco-aIIw|CZ9l(bY2G!qglAka`i4!Ja7?NyGYvL!yi-o-wnz+|*%r2|pu)i@{#SJ`-cNapl2F%Q1P~wa+ZiuIJrMzVVaOt)~4-i8?%<b=N6(Sm8-LO(v1i{9<QO!vO{I9wn7+TI6Ynw;iRZWWAQyLeuTyxS)>H_vOm2MLE9BNRwnu;tK`NjQXAPF`Bd3)*ThQ3Xw#MnFuX73BbGFj^dwSxzHe;qeX?WQ0X<HvybZ4ibT#Ew_<=gneJ!_%>mH^S#KqD!iBD_B4o+Ilz?5ZK^c8j#Kf&j&R8n~mio(aF{~)%J$?H+gslb4c#8YHB%Y)}6(y<ai_slT>LU4%ME8Z4?iBVYqLv~%{E&rEUBbiZ`X(6p&vbN8w`U>18RazA2u>ODQoGbd8Qe4$81CwNN5I7ep#$;lE%JNEybNmSCH0XYLrC9W5rONqb^?_)OUDks{3wiYX^L$}gZ3`rAsT@(hI?OZPJ`0Vb(B;W;1>D^!<Kp6%AQw)YnvOBHMwZXE)!Yvxs>{lb^rO7zDt#`)@F7Iuy`py?xc*i9+ZEJ1mFSWR174akp%Hn4*)lElz;^M2_Y&!NJSPOk_+DrFG%qXxi1F8p`}+rIbk|C71ZA9S55o#5qW_5JxPg&Ph|O%bD5(uV9E7g6SSrdiL@{>gV+;E3CH6>yL%2p0!DZwIE*t-1KD*+VmVYj$S>SXcoPll&TR|gl<6VTCTpP$jo-c^w$}(~4a$RhUA0O{0}e@SwAPAcQk`H^Q^n_0ABxXCgE)OxzX-nP7xb=3mdZlbGNJnUEN(xHmYB#A`UHx_;wEl`$|+lYg^4P^q@wd<z9;0Ppmp{O9a=9opao#?gL0k^DTPJ{c<^8mv9U8_yjQ-nhwHR2Wa&);IFw00B7Xh&L!o5a>`YMAC*@kV4_K+6xqOsMLs?4yTC7gik|v@Ikxe-d$(Jd<=uhmy4>v?x08wZ6ueEm+xpj{0=*Q&@Hm2~Fya!s|Q%NhH{JoL}L|c!#l$?qjemT77YKJ*LyBSnQ*57Z(Ij-g|pd^o7iyIQ13CtQi-iGY<eGrf&z{$cbU{+L-DW*!{TN*OUC1rg0$NMcD+9k$OHhToHHh~#w`kF?|+AS!+h!NwUB}EgyN_Zbn_3Nnji6oaHjX@}#O0m9uxX2li{dAlimG79ExY(OY%ZRz|_1+$2Oi!E*+Rc7Z3e5kuu5PkNifjDeiTR0iqrPp}em<k?4P73pBGlA_H#%)1k0FEo(sJ1>-kY<9?>xn?5h~k#ZdxgjB(a_C;&8FH3#;d21Ktr5acBYj0gOdQtRgHGnPG*foyO^bc*6^zK2?+a)-&-g$iNjhtEO=w3G@nRF(L|o!cpCJ_^0GJSvJ&gcIj#}meI5}#9%fVPv5W+ge4R`iPw%jzr76lFlc3vxvr=Ac+0?B5Kbi+O76*qh}{%JH{0yq2DFAd<f=j%+u*0w2SN-6f17(}9Z;WA5Uf{ju$F(CSZ?Uk$d+^CAJ|78J!`2Bm2wJ2d@IfcO>9vloXN-RfDfpvalol!+T>gq4ymn|=*U7Z+9wIZ;s**gEFWgF8!QFrYK<iHz?yH;{**n${digzt_YRnr$MiJ3@~p7G&PTSaHkf?O+64Do_atU%r}@86?B34Yz_E1>Pps-wH^NhRLuN<^652?aNfaODi$j^!yJK`G0kQ^C7I1iFVWC$bC7N>9R;jFRDHw!p!uKx6LQ@K)0U4Agtq7@B&&pDMsO`eFpd#pQ&$-$)Omc@4H7<G(hma$?XF^8jmj8=rM4vu$4YS`MhM~LEB!p6BqU$ooQlv=YAgTI7d!ut2KHLw@ud0tuMrDu!RZ4>l}JL%#lecWU@T;uCG0I<--^>lg@2n|noEaB_7;0rHHe}NAmJC4t%*!&8_)@ZmxY8uhHP3)(Fi}sW_Am2ipVXN!<XS697suiF-CByex=<2)Tp3NJ{@aDOwOH=Xi0HZ*EI)0OQLFGhP@!+WIsVbBZcRn1@x?GVN1olquz<UkYpl0NW`&&1X9OJ3ds=F@aF&xEWz^MMIcQXg<ZZ(z?~;83F^~6a^iMa0SB}Zgj(>)27REb!<<j$F(G#9K(`z0F<+wX19;oQDiZY$_QGjL1|$nEC_h3SqG5sKJ<cZoP_&DsJ>kO+fQUlU!``UZ7NKLW)0E#m<m;1*X8_GuTIprpZr_Ho62eCvBL!r41o~TDK2Pva<8;ixa^M+w9&|m#hq87K$%oSU@iW$9-RwQ^0~;+NX@+n#L-4hh9c`QuqhXHGltM=X_{XG{wUkn(lu}9}ciP*C9>leY>~rEm1DOK_1i%Aqik#%$2<Ia2<!b#Kw@uviF-B<yT<TF%MS!T?-rbD&2&OEG{vfxP%<QjGRqs!4Y=Nz9aK^9IQ)TJkR=pRWj3g!tvpOcJ+C+40N6Ub~n3s;9W(UjQ8CBT)@ZrO>rfNo#L8rP+3uBuf=7q>jU?}XYrjl!Zpr}xi0Ws!ulm^9ZiY6*!Q4b^E532^7ER@nTG9w%hRBZdUS<u?adTOdN-dY*Yn5rhlHXP%G%*e31Jh)<1$<*kFql3@fxUe9-p?N0WwdUb$XlQV}%0g$%V{BSNwYMrWM=BZzX^u3H3dRN+SnI~dMzo<;`nIuo6%l^?8~1r*E?Z+$58-}~tFK>j^sIT7RJY1KU?jcR&OexnFwf7Ijp~+7vd30BrsXp$pDwLIV33qV%#!(mhBSjG7L}>v=MmjXGojGqhLKx#gwGAGe9y^lE}6IAzHAZxYp)w`yZ22-*S`E7I*UBZ)>7t%=_H9|K<J*RYRF0MlDOINIvKqmbS}F4ca{%2)OCkZ#@)y&Uqa{X5d-f_2i>Jc_!_>qD<?2;5Q5Jx|9PW63HLqs?;d2=hX0&9Z-}v&&}?k94Js}t0uo8dX!q8`Hl>qhQQ5R6Wng^P^6=n%;L)ly@5)MkahV;;=cESLJec4)*`T2m)v%ZmCCWHF88n*`2#k;oBy4P`T38tzVZp*xAtTW?Kv8JUNy0IwW^;jp2a*a82TFy9X<-)6<iQDvbTg|>#7+o|sh)|w<0|^(9HiVwy(TcX1*nj1+6p29L<WnK!FFMITq}N@&13u5?v1h4;<Z?;I(J{fAzepUvhUnIf17>ptfB5m^81i~TOR+vTQ+XnlcN#Z7n@cp72iY^Ht2uxJ$LL}Ketj_-57$`N9eNo=l-|$$jjb%L;J4{V|;L5`dhf%{1NIl%XQx-ppYn`KFjFt>GyMQ*&jc4mi|7zC%5~pdlB-MtmJm;9bMFI=dK-m55A1-{@!_g--h{}p}($V{^yZBx_cX)gACcheo&fhE(n?T{kQjiPCop%&pG()?lL}q8fBE<{noX&_WE;>-Lb;>(3w3xxa?dmbduf0UJe;wSFYR^TXy_ykGb8xxVjD@jJgoEOHqFqVfXfX$ngTDOpe~~ac_q|xS|l&(EA`mh?`$r@9owvIkweM^w}{-B#eY?ewH1bTeg(oga5pnUB`vfWOG3S9F2?-lgg3wnav~-j;Yfcg(kB3U1jN&?o4JeN0jpcfk6^Vv8W`w*Vf~Tbx`;2%q8X`lqMG|ErVsC14gQlN)Unw0hXsARX|DsFGdA|6I3Lifs;%IM{sUGM)1e4vCW(tPBcPo+>(+=RrKGYC`dsi0PPSGV=hw6V$Yf^mR4GX2+pmhibD9nJh@aaNQ}d0F}5Pf*g7b7(MGh6h-qLPBC1k`X(~914J=qlWEe5P6`|yEZowHWWZ?n_7c3U7Xvi>O?p9MXnQ$<dvYe`uPQ=McWzsR}%u9!psp|OXu$<_Gnf#gkZ?}VT9eZqPznz_9#<XQC<O`4`CME0FeYPeJq;uIC$Yplyxs;DF824H3CaMDm8S;yAowOW-4>e%dkw#3T*YNFr#Ak_^8ZqaGhdDiLGEs~6X=pWRv~tBL50Nnl3{~xo%RX3##r?r4E$1X-fk{Znib?|@PytpMF+fE_x&rmsNLauHk^q>au+fYNiU(pa;^ENX1To+sdHw3}0&sAoq;S%K1_PJ?A|e9%FyUk}mu7^s;bg-CqzQN?#Dk-8X(ljeJ~SNyqR>iW4B-I%$BD)SuiZ+wDdB8roP>Z-G9Vy;gn0OPG(s{S5DpBP4ycp4a88PFKs+59(1}UrV`G8ivjO2j&!)rue`G{BK(1E883AoRCm<irMF<57XG4UeF#+Y%mZ2p<nUCLqpwZpD;qbtYf&=8Ese~XkNnM~4THq!oB-TMfnwXd**IYz`fy9CaL@6C!iq?ll=cjIh-CoC%1tf1(_a^7odm&&6ZA$RqqN+>rWsbW2)Nwpm6lHYeoVDWq^!37xU8#UVeF5BM|0*SC4X)NjA&r#IiN;3snz$YgZtd3yBW&jNg}v~VSH5k1zRdk(w4{66>i)bVHkH&@y=$3WB|g>)D~uvoukd?MBS#F=8=Zqi%SI|gmQ&-zME=jqMpst7nN)PHrU!?Hy$J5x?iX9rz+RHgDmxjEdzC;U!3DY*I>+Vh?~mU4@S{in-h-+X3-@!eWcCmce5HbOQG(6w`CO70GQ|qQ;i2KKZ)F1=<x1!K@wt*D3^Z@VDsT5;TO)|O5^%e$`rc&-BY?cn_xbB<ZXfwbsH7H<G&+|oQV8sNQqjOgY@^cZt&??K-BV0joI54;3MmKXaeKn+#_jG^=e16vk1PbAb-&l0p-KsrEq&)!_a+Ali2#y?w1Lz?lB5nQx~=|LpF=KvRrM+c->cN<(A&DG7e<VuaM?PPYvjW=;(Sy&oQ;XY=|n7YQG`J)ltQb(K?L_Auy$gix&gxm6D0hhe+9(^g@nWejCxEoj9rqcz=6rX6`Pce&2{pTK|*ATsvu#qjRwv&A`OjQ-sojFfBn7A8cJqos*&6IA&JQL-l)+h<3yE;TXuZS&b&-)=ZE=0ISMInJej<09WhV5J>F@eL>H!}Dl=W|Cqq@*@0ogADR+xNVOz!5E+=d)6qBi0{@U9JBo{NYNxw~zh*`!$kJyAUCwsc8QxgHf;I=AtD~db)MvR&m1I@=uO-nmWGXh!c!eWax5a{uXVAcr)hIN5*q9)Bn5U4~cR4Jz0*g0J1C_VDWAZ*V1%{02G^SJ$M4x`g;+agnT-Ph>;<g)kLQ6H>`?4_akv0XzL*SUvKqkruU6ftETko3`=KISMge_Rb1y>lEdkw~YLcua3uMAGYG{Q5LzYbdKk7*fexiIphak`ne@66sW(bDGeW3Zee%FsA<(H|#*e!&6aaF-=6$j4b9<wNQ+UeLxJPpc&GrGC`9k%gku%Gh@@`Go5Na8OHDxYSnm|l|IEL=8R3ux`^1zDsreQmCX4|w^Pz(9scbF<=VZb*z{2uJsZrlrVssY(d6nuD;Ln5bXpNqH9e5-@(+GA9!j0_oSDf(J&J~t(dcAGe%G4TG?^C@b@1uGW`AK9CayW4X}X7(3rECcqMnXws+oZ?FACBb@!&*N8D$v@)GiRnytE1g0yWlY6E#^EpAnPOek#LS@#t=5t7uJ4X1X57j!X|87Sa^0xSXnp;$WE<`V)sshm;9JdGzB$txk$|O4x};C1Zs&dg<2cL?2O_ot>42oMX}FG<~K@*Ssn`MI2M~(t%7Ot<m72rYf2reyThZw(8<0HLd0Mt%iEus77qks7|(t7^s10#FXR7a4!1F*bCjc{O4knywIPN|I#^nT&W+#2Osb9_lr@=w~pU#v&3`n-7)N7#ZGhze8OXX8{_S<_a)r<#J_(%!7(mRDz6+0D;R!n^QfiqXf<Ip_L=RYo*DA6%ml$`ZN!5yO&y6Gz6T-0m611PMi5Yegb;qR^p@|jEsSvkrUMO<>x&)X^M6nU+AbeM?&#oa40l^w@_QV)earA)bItS88EK5|T9H)3RvK3#4W&dZ)aw{7yJT-}A(6hW?8fh+x^~c0LhE>^g0Rioe76J8$8!Txr}_~kAq+sGz(JBIG+;WAkUWq!P%dJTo$KJnM4)*eXyD?^7z)Zqiar>Z^jrCx5zI-7eVo|vsc4W`w;qs8Lt?@yWW-RclVHbiQ*d<HE++0R)P)QY!>|z^?LzeW3uPCbPL+;IbY(Pe%+9=2V=+C&1PT`^5I^vMP5=oa3HcNUaDZ31Kmrnv0!jb_j$*<SK?E`YJp>d8p#&4C00b%~NCaS@12cFPTQR`^4ak79Sd|5$48#(FT^fZ_CO?WvGAwb|HB%PGNJt`tP#6dxSXhUqx*#?v62}!nDXAFqpxjzQN-Q2oJcNKOCLjg^g>*<jJXFe-N<$$K7>wPcYQawNM2%Qg6=8$n6vAKZefH&zapSIrLU7$<<@r1}OsMdWQzk`4MFtH&J9NNUWYADyq0YGl?+Tv~@nu6zR5d?LRowr%>AWZ+GH2{Il%fi!Mv>{5IhLH1Sj9=zOp4^#isq){B5V(1>@S}`=k0Lbf#Q)uFGT|YzuSB*zJ9Rv=D#0Q3;Wz{x&1$cP2(d}=S}}L(<oQIhP_4JsbSC8U-NEztfLi72KNd9Bn%QpJN~L<41{nY1fgQx^-ue&KpayUABw)pf0!pJ`e}n6eHqGCxsSIa*pJCcKIzf1i>%J6ca|zQy4zKLjX62E&)v}!FER2ZhN9(2=44}IgSjS6QT<@&zUt$?oy6I1<Uq6NszJubWRR;32-^p-+}<+utZo#CMv^g|hVfhMtj`hxBR1I}i@y6-`CA|SjAUpUJSrNodHKc`DI2rk7a3rm7BR<EB?VFjMi3*lA|^`}x0=z8Dx0Axk|b-YE;Lr;XRgaSQ#CpohKg`Z62os6gZz=(97#+_nc7+fgI$sI!CW6~3XJ;jQ=;of*_`5Br(6;=^I~~RMq}cO<@3=@RmYszp)2HPrA!Qm&}v*uzQPD!+}#TVSEat)_dGYA8aTkPfkcH3m<$sWTI4o#A})xG3j#tv>hxl(7yreoT+ES3f)|TPlUXbeNg_rvC!;KQEB#<?d#;SbtQ@!B)`=oXa{Pg@<fUqTRJFrl-_}h@s@k<E7Ms^QMkCQfBb8VG^5FkFM{wh(F<v639Tt<@s`zc9;uQU7<X$e{+;Ys^GV{Ac|G7+PqisnZcODk(r0?Y-FBfxOk$P}_ra4VacZJ-{Y(%w8{VSPTQk7h=3pY_F7mCRhp+<+>y3>)ICIdHv)tzLy85q(ElmjkM002@bER<w63CUztBoQw*wme9Tc~%pLT{!DPLop8`ry5mF%hGg(I<8mr{yF%vUAqX~ZO8BL*vwG6-;LY5y86qkofXCeX=tF&bf5#kq)bU-3<YIg<lAkpeUx3;Wp0?vV$Ztt1G+qu$J3FdPE{nN!&+avHMAbZoO*k30k!kNjA$p6k?o>P*`yU#VQweOTQsJcvTUd%*yyzy0RR91lRy9%9w-zE#NlW-nk8AB>IVek2oy}u1msvL98=L4#WK<;f&c*l0E_^F1OOn9E4ty<8X}5^y5Bn^^-*nP5w-o5HOk~7x5hCs`!nq`t2lv15Xk^Dj{3DrK=&Ea5B<b`lNa3QGwen@wS9D14|t%SJc9Mrv1vxtuUx0LrB=tP=LLA}m3X#A{^yl~Y7z=eF(F?P8LjnZ`$q!K0}$XzjrD0+Lc~_gF+PTLI25qM89UHci^$UmE8W%}LO>O@FLSaxKv+987OzLFSD+JBQK8Z#MJY*&(iR|^V!~{x3J1NaDlE{@MWUwiBpXv@YOA!#Woz`|H#9H?k{;6H)*}>SzLg0EMk{cr&>4_9PC`IcGY({et}P1`a56=@6;@{FaWhV2G#EpYpssGlKE4_r%0W?1GqwxpeZ*n9lYIG$nx-;imCsm>sh&>Ka?)ipw2Dv>Y+&|%d)A|7$S$0;AH;E!th=WtY#9sG|ICi{ud`SzYONwdr`&s*w5oB2_@T~sgTMX&Uk?(C#;7+D2iegrEp{12cZy?T_Ds(TD<NyPUVogMA@m7aA<PIqm-bWxLB<OXEK^#@%aykVd!_8S#_#M5$-c!#CJ!tXY}nl4{p=2k8i)<VKG?sX01}Ry+`NpxM*QP7|1j{|HhsjeDgl`59A`aYlpzRxKKri%KVBqP8Ij3-=i6*tT~+waGtT`YjSGK95E&7fJQ^^Jd7jT`^7psXZh?tEmdO=7b-rEt7m2{i6G-0;wjpS4HH}8-R)q7{X_{Q}yB34viXqL5<>mle^x87I5l>|bkE~VUQJN(m6Ex{kR|Ne*>uhk*2NJQ&o63*iaP1TzKCC1n!#i?50x;CK#imEaR}xSrtVd{&&4$g#S>pvvBS01s@L{+xKi%@QQ2>9V1h6Z6QRdv0g=$QcwnGKNR}C6rU02@3K)0R5GmSUgG=r!=i(yl79(8n?|F?1E+Rhe^#N#Nq{@z#NQ%xio!Zf|(-KW`};@``#wj+f%n?K@Ba);kwEcteyY!5kTX(`862x~~Yj*6QgqG1WZ(zES_uN+Sp(}fo|nRsErSLm3HBp}%&dY%v^=P(Gy-)E23i3lF^uuuqpaD3y8WiAb#dcpLowRy`6j)k{!n47?oiCTr>tcv+yHe6+;8HX6<xDgg*Ii1|Blh^9R!-ow%4RCRdH0Ls8X?3J;EN7`od%z`u!UU1yv?vf)peB-}>q@C<CRhaw_4fZlcY-2n!iO@N%U-SltJU$6a*101XTLDAzDG#ATr9IOIMI?)0HWS72Xi@?$jIk-1VmsL-ELzg^vuP#zYWA$W$R-!mfMzu36kJX0KhoxA49!Bswp^g^HydgZ;`V7e;rF;DcATX)QLmy(_8Ix4U>SL|GLNkul6|r`Qyfv;;TB3aC1?#5zN-bd(LomIdn*;PT^CK_?A<^7g;e=E?nReCmj3eVf*(Y(+}#wU{C8tdyXOM-Ykld!zq}vaM?mvAON4mYf182xd1sI+fpR8ymF5Ga()do;9zc&C~egjb+oOUksfb90(>h&@a6oaN&}(6m5(`-+1bPU&35JrPp_R6z4kY=L(I18W>#!r@srGItsV%3lmwEZI$QeIrAW|y)L8>3=hj4eb!r-^)X2;+DLi8WVyMZhzuHY0P?GUE+1=Kys#?e$cCJ9@OtRKXHwv^8K9F@r0?`gidJ>(b3v?LviKK)JrRY*zLBx6@%v1S%$CU`Lr67js#6A)LLTQ_$4zgxrK5=>w>VT1~#~O(FRiCPX1IL?Y-ZGvGb%9a7zxVJe596d!fO7@+vXI8dN7wpTU!fsc)ON}1YoSwY|6btqz#43Nrkx_a-uSn_P~JT=2CTTo#vF=sh+vJ1j_z`Wqzg$)X@?WUjJ^aEprCbvgTe4*Iir;o8P&TPmd3noKPV*|Fsr~=ac`-ybZQbViGl4-<z^*Or722G(2>AbSxsw&KxuPZR4S*`8K|;{V?ZcIMxR6L0=ET3UXz>V+3AO+kugTsBY7P^V#qRiI<Y{b3)uVV8uW-)q~_420MoIGQO$VsKQOgL*0yJ_RLvrSF_sW)1MU%&@Ix{&T*nQ#lH$&ZKcdiso%0)p7l=cVh~a`+D+RG`3lpscgNpv#iyeXo86v8&vF%^1dgzTQ>EA@zgqV8Y2@lZ|qC9z~WN|Eydrw#XBCU(3qq1cy;u5nWV!wg!JQgU8W`!<pI{Q8Uik>CvUt9Pl7hTFet}S|5`i3OE#-`?c!aI?UMk#CsYnC0<)MA}6D?s_ain<@bX!vsQ2`<Hb*RM$utcd`w{}5xf!a?^(Ac%&Q6yF;>d(vu4VM940NBq8f_PtF+t~zp_;HV0E=wCcA2Vu9J*KUox%V@U0%3m=;z($-&2?udX1Qzcf8c~KgnNBh)h9RE>49)-j6fhnh)sY%D<Na%?URXzy(5PATzfA-EHdq|aKHMk0U4oT>w>Xq?&7le+kC;!Z=b=NZUL;rzA)uZZ96A71)PCw=iseb5OZ%IWz^}>dituv(zyAv$JC=|A-zur`ajG=OPVcfgpRn5%Z)(e`UE<8tCZ(}cw`@yY?Je}!!p&gV(mT_AyeaYxY8i_<rV}p#200atbSfrC)jOLOd>;ONAbvXP)h|D8WlB=4v8dqss^M5)?|-%j5P4w6P8n;Zl!IF8U4MNDOQ;K&6PNVGUPbNxfJwYP%Vnz>P;WS>>ZC!6(Zc^Eq0t35*+)_Ux-7_~F!gF6a>ugumYKwxP3){LkS6Au;R`TsaA3kZe^Tg7`X}luu9EpDYf^^=`_ti!HEk3}gwK4bm^O)|r!w16y~?rmJAR`opxpT&(U&YVz;>-HziE2vs{!(t(1)kPjpOt`Qvj!(##E<!R^rrN{S@c6>lRg>J@A9dmC_9@BWm1VRFYz0|3GivV+bUOSAs05l%#ZqC_x#bJfa_~_zz@&VgpBKGRZ<cy>5kL<j$I2(~UKKNP{0Y2}t}8MZfWPjFF>M$~1MTL>O(E+q&Ci&^9cJjR5ae<vn6Bc*_*6K+5cTph&|kE8Ed^iPp4q3@M{)&{a0qcG5wslh8I4j}nK$1=3fHVqPvibj9*mUGG}1swAAo;th3;b5*Y3vl7V!fdd})H<vW1=_cX9hM{|@WVH^NiPJFpef{Y-4?z;`6z&95z7xeCm=|r)m;gnh`6s8|qOe>6NvY5FKbTbjZ#$j|RrAe9)l2s4CA6keu0+z;&`JTuKY=NXwT)>-@+f<}+t0_|h&p0C50erT(4U+q@W`)Hu8%y94S|(*z*=D^M^CNN)c99oA3t$l2>gvmcxQ&s5Xr@WJn+?v8mj<AFyYUmP8%nA1`rRF>d>W@BJBGBap)0I2T-A`)YPcT6~NW_&}dV}^}<b~aa#^u&BI4VAl@w0UKBk(g=>k(;<@1<^;ttxCI2hDqeq((Kkm_<cK`xiC3Og?T8cOmuBr@%+bll_XVPK0(~PF2+<a{Md<cE7!2Swe#cSM0Z2<*@fmB6fbU{(F5ooQ=i8p3a8qpY5mb_Jt5M~VoxC{Vzf|ls~d3c^q#Kx2+iO6qcR;3_N04c<4%B*cy8S=-HGKU4B56tdp?0JqURP+!6Wu~+4R}C=x6q{iMsk6k;EUH?qLM5yV?*1Burzyhl#<<^Hy$aeP;YpWXZLJ@0?lG+<@5pF~Rn)v=eV>6pN7DyFXHIYAm|R(#S1(1kn%Jb9p4c3>)QC+*W8Tvv*7H$L@sN%ocjPTAYcf>qs4$doCdNkl>>l4a@>3@0bE_A6L~ZYAv;%qf$G?0c2`ZmwQYA2M?32_Q+Z;j(=IjQtM6R+kF#1_aI*CIH=)Eoy>|tA1$_(hJk+|?@4F%-a^>GGJr(tmRsMps?#T&+-@!3{--hH=<@a<0ldfroan1b&-Z<9D428b*t3CkGpJD9IY-`tY%zSZn$qY$vf`(=vJ0)%*+VkPXBe+dPqJ??S-U$B4*c_cb_8FWCx_Me|eeM*WyTau}RVaVe~eZk3fq|e^PtRpnI54bW35;7esmsg%Ttz6M&(vW}*1&QdV3sQQssH`mtrs;M5WfW#{3x-m-5K@dOzxav?$|nhNz@@NG$5+a-o0lPY7PA7Zl(n6?n3~cjdx5Uce0$GjXpXud$*`f1VXfS6hBmtZ5-e9lm8dGqZeZ4^^w+1YyadXlmcw7P&mmyfo0bFp^CZpz^wS6nd?W@pe?dz@#V3kXQ>J`1q#B!OCP=lOTC`T2I{R1x38$_DLrOJe9Z)1$iBtcNAH;D%g3~;L2P&NQVRnWi=T?YPF@|sgmxQC?{Xy$7WxG&wsnJ~excI4n806+~g`xWbIE@vWM>>}Lu$DpuE`3lunRxEsgiu;B%yL*iXGTnkQ@|!&8;(kL&_)_%@;njs_5nvO)V#NPYot6zZKekopI3pzNi)^$jQBcHW`4V%N~hzoM2$QqjXfJFo7CsU_%!*e=XAQE>uT2D&Eu`ohgL<I+iDX8;emU2&65PQ$4x03jZui+I76n?FUT=<CA~gmXXXEZ=+bE|LtD&FHB|ek)K5{UwcLchw%z%tZVN@Si!kyVV`v~P=V|Nq`B(xNCbrM`4}EP21Z5sXT2qago6art`QXUuhn+h)K>Ze|P(=-~a5XUp`4oZziR<PW)JZ#9XE$&WSD^P=c`H;ba<mdrFfNzuII!SmWIuK%p7Uyqjk8eH3bg-F9y0cf<VH4-<`RS1<-m5d@ipaVhO{2sxUM!5aQbaY?^X$xpYxPGR7myI(qXuj{345<G8oK;SCB*u1m5utH%oH1*n{CjshoSw$mA65Rl%DARPODI+IJI5694&hS+F22g^ioNpymOdGPyfRBX$g)EY2Y|!-YmQm~f#bYccOCO>hM`Hwv6@d*foHmIVLL%*f>FCMVcpQe%bsD3GnzZJ6Pi2>gM{O2508*8K`Hj7Pc|c%@OWN1Bi=!aL5|IPf{cL#=9!I*$+<To+|l6*+NYT-)($MpNEo!6@D;>qZ_G1S?h~IQQZ-c;1{Ks|rQy$^gIO9B29}z6kN-{==OO&XnRDkTB4T1ro34vq-O;Xaf#BK*;nA3u-rhZe<t4KQ>%sWJNj+m6z1=-&QA%o+X9tn5CP_h?=I^&^R&&nHFU!FDO+s91pOiXdji^Q6!l(#~#=#_+;13-U5A#2Y6A0;Z|(I^fG<arDE`Y=1j~}oFx|{6z8ds*yF1Lmsq^aTsqH>jkgCJ37tKWQedZ&Uh_xEj@^;jujB7PXtne%HVmy~m6VUfF#gVbc^$s=&~#_hHHs+o(le_ER+Vnx3)>Xej{HEKlUwHc{V`;%dF0YFs#u;`x&Hf=;U@?PDlSo2Ruc4Uzv0Q($bVhhg1e%85|X{|6g(2QpcQ_cJ}?Q=<GAO{<dAOgt3jg#(QabLSnLGh&<3qnfq$@&`b$P2m%`&`as@@wdv&0GRxo8cRs#`OY{no<MJT!Ezc4^vDvWWhR<B8OjTLih9#uJv?lf6Kt35~!LCZGzX*h2v%}0|&R8y^FH7*gdOf0AJF<qu$Gjtoxy4IID>cVE0`|l3z;fBixt+C6;CFD_K>M`0f>+4Q&^GnJiNCCSFCo9cDC$n1jI2@8GnV4fgu-5)$f6Zin>R8-FKtKp0$#gu9RMn7H<!U-22Go=Fl^;(ZbPAh4JzrB10?Qscg!$vhfa=Zj7^;~QQC8eX<|t}aX;}L3W@9_)D6F9fj0v)Yp8;F*M)khs!m}2gvPQzSLZQlBt7l}~kA!B}ICnGu-n5+hC-?c0u2e;I{X@b6plieXs`^8O1DFpagGH^90~rRJvJ2kKW0YI=Zj(x=G6*{2J^o>k9Zq`@WWz)u<_hME_)LI#1$<3hyt0E4Wj3*Zhaw*aiI=%365AtKvccG0#I~}aPkpC8z=wi?6pP^^gdj*I&+?lS9!ClrX+SHwcKgwlnDi7cSVGqX;i&q=A5qLB9$_!cps|K?K!QlR5Z6J@(lwma?9;7W3?;RrANKra5@gRsK5n;hVhuMlom%llvLFB$$8TMjDcgb5(SQHILscleaAk>DY&}7f;RdE>m(k_cregXaZUm<wtvi~;8vkcc*-WA|?02=8bFRnnMnBAj5_}SzU&l(M_~}AGu>_=Iho3p6tSK5Q7Gbrly4yD>*#c;5AkD_fydnNC64vndK=jj;<jP;kcDXb-3XN$v=LnS`sd~@9Xq`(X?E)Q%_GX^kY$&y>(^ctNC0bpAh*2}R7q0@Apug;_w$Kk~S(4T-w6{5;W{1*JV@@1AiG*YXDgRr?>L)-s_=(d5Z?z(40vs=dNMk*bmk>s`<Fgkn8!aWG>6R^)qOuf((472Xw*+j5KyX;@r5xur-2x)w%&~X}v1(9JlkwFv%7lVT*~!bJv+_NpXfQfc5y+v`E7uZk@<3a7yM(Wy3|>1u{p+qhUdP%QXRXAzzMfPK(nRO!NMHca<xrIqgbe4RXY8o}bOp4to)zO)f$#!K5fx@VunAGzR!{&R{83#=ZxCOK)16>j0<EY28T}(yTxoQM6E_<$p8?jEc0|$;05vr-AUB{|;lV0)RdK<Sr3afkctD3zK;C*FST65QB)5)IwWulWZJAAINm4+_oTCek)LOPA8zoz034awv|2ZL<P0U)_$LJ#$UMX@(52R}WvX8`WfI;ZK@gNnkf-V==JF6#Vy;>UbuJ>a<$hOT&v^^bcfZrj|qzu9EHMn7)v&e^hThAO~=j$$LC$@xlz7sXFV@yW9Quz#;HQ7l`_R=c<hL=|6ptJ#jkMkZS=i{~Wm6+5*sa8V9HTG&+C>m?vE6>D5X-IlYLI<A$u-7QThtSeL;$3sCE*G~DQJ}#UyATn_|Db1vg#M3+D<qbq{1M7!4C0v(@jH{?ChQU-TAFMp8i^vp1+w!`Qi@6m4Q(1j43AZjS<O;O(yeF)FgPt!bHel&uNJYC@o-XOo|?{V?YOj<u^<|Z^u1(9@(&~?)U?un4nNRWn(yXuYd&>I=JKsL(X3dQSO{~eGU$+-u^hJ{9z*=a5_1Gcc6369*mMK9RjXq+Um35KFZ&EJk@X29Pt_rlQ48Kq+n}G`Cn1pFRZ&K8%|#*B%myM)aMU}ImjWP1G#5{xh~<%OehOOr1FuOd`{PZH8%suKt5j=GlYQ7*W6Djg!&SM7g~<y~G|O}k!AVz=%XPqF%j+s+*B_6qZCefpWUvnX<yg-kF!L0y?TOLY6AMn{I;qImr^@1CLCub4xYIsK^H_^2Th5q8dubb|RXRQQcdg{7PE*jd*J8dZjF?Z5-VYf=;T2gujdOu#g#Ogx9<CzJgbma(0KGzQ<cJR`cF@hm(fo5waJJ(BAc+O!0M1M5IPc$U&uSXt!Sn8i&gSYs-EaDidq8vKr|FW#3_d2?s`9FdkF#Pm;NenuTt2C7Fiv>D6bWM`OGc_ssN&F0X;5H7S3l%ky4OnUbxi)be(D$M1uLk1hVnEv{6u@pkfi~;^dQl&MD~vi%Yg-0tn%qYD;n%2^wLP>QB*Eby>rixyL#gnm$CO+`H2KyJ&t1RQ7y{ag=}|-{<9%@NeHSD*{2REu=rHYOA{oXF&jDV_bxhNXVj6PuZ~iMcwzp28rx6^4tT>3wQ^%6KwisnpINx$BE!{fM@I0FEG`49ewtRz^?UhVQm}4vI?f97+=pW^2KY`VO$*e#ucN8;*DV)gK<uScW6w)_;-wCjYa;!TuCaD*$XHipLmAU4TmhGcBsfJ4S)nhmKML{8q=0QF8h>OrH+}@~knyzU;xB<0URUL23*QhP@W(OH_^O&hGQ>WEI50rNM-_X@-r@XGO+QqHpOPG=`#*$hNX3Ywh%9lVaZT5UcQ;!Na`E1?ub?}rE-HF~Wcec0yl|lE7I0g?O^ass4L|#{9;xuwc2ErIp@Sq23$6R{m>UaKibMaQjF`^~lx>mo!1~drCS^#oi#<2#qzYhb=g#lHCB*Z9Xf-c@T(L~up^-my=D?Jbmu80X^<>d_{iZ}ZHXRFXJ1?5tae)!B;Ro76%LD$ViG*X99(uVH_bzI#hRU|`0}nXwoV7(h$Y%unRFjvnF4n#ZxD=W}SzIVOn|iH6j#OL8l1#R)J6)N#`C1h;jVBXj)y9Y3fVNo`v|i;jY+*uJq$Mr8CNUOp#|ot>P5VLo1F2{bZj#m{G(@++z>Lt^&631IBwR7w8}_SE_)QXf)G%9cJ>)=$=K(1S;;o}PATOhQ6xWRd(v^T-^(vt5q><K^!wc54OZBB;cbYK1^sS1xP6=dDoSo$nVO_PZOkK)mplnmV<W&GwQFu=k?T+UGiC7x7nqkMe>St^#9ZRoU+o%Epp=q!nk%=M>=Myz2zXN9ZM4E)6II=K3-jn#?I5qn=8g=xrr_Mh&Zv8lC1+r*J*b~%>22e94nc4z6#bL~41&(2v$X^0a!Tb-wc$PK{OyY<zrv5Z633dOjh(e+U4NWb$7805>k>=*=P{&{PTXp$_?Frff2<ji;?tx3D<wM4<SkaB(q!Ah;y~Z;f51`Wk<GpIAZD`uro;UDZ*SH^IDE}+9!+N4EKCgFaR)Xa68zHB2K|1(VZm@eFb$c^4Hi>zo3E7HvgJeWPcG(_7<F<W=Xb?RKDKVN^JYL`6iv?^yIk&L$XrEh_m`uQp|K-w0TI}@T_gt|qP{ICJv@7ecfMJmCISi8WDd*f+@}YDy^f3s}h!D<hfT|`3znEJ|L`;%Cn7kVa^b0n@(j$k8;WIIBWJ-boh<YP~oyed!2m9zSar3-UVpK<iYkBF$TN^FI*O7V@`CCc#^^FCdV_HGDWPkAEBKzZ%;7z7+odBeOk8r`E)#?p|kwD~$Qr&9~{7#xFV^DrkB$!HMKLDY&1>>%fQ(LVBeNQzQ`h)AOj(&NkwR9pItMq%UuEYx~=jk5_IJo8(8Fo^8R*Ir7;nO-TW>HEIQv{GT{-_dFI7#F9(myKmy_A-YAVA%Hr2;cCnyX!#K!bIF+x(FQe@6jPFjb&nY+@Mg=Rj4UKX>ZxqZ-Qzt*^EX;2<iBw`Py6OM3#DLRw}}t}nd<3$kBa664a<Joy;WnY!E7kO|wBz_tvW=HjTa)q&_5K}v1k%$)VeWxNp3sp>(`@~W)a4+dF5DPN{pKF>9xt)T~2-1I|`x``k|%MfydhTz7HJ5*1rt$t~x9^bQG9~pWB#fh~l?oM1keI1NN*NpoXS!=ZEW2uy^`0(;u>OeVT8mOZ5;6d7H(^tPNA%9hI-<u$WHubQB2G2JJ*fH$b*o07zr7VrdqZsvD4wrC9x}ILAq2&V}mB+Nn>ZZ$SYKBw*+GjtRohNhRJ7>TY;Hfi|6&N9>{Rayj4I&LIoiKdr*$^H2@4Y_Ovku{BgL@$uZz-I+NGahhW81hs@I9Nd?Jx2hGiyG&7OH6fWqu6^Nm2@2pJ=TUS15Qe7xTEf1m{?Nr_)9#9$ThXPFC2U0O1V3m4-vgH2tEeF%(_IsttMNuepbFWfj1NrH&tvtYR*&zRw_4ogE|MPJsqBK+JLW#hQdm38}5VhWtXdPLFm?eRKV-VlUH}O&|<L&RiY6j{Ge9DThJ;Ywt&L$4Ql106BN#Z`eNa@BiGzqEl^|LH?R#M$gdJ61xD{ph<Oi%+bo?J&qwW@^70$Nbt3j$9^x00CMJ*?b0joxSII^(DAEo0Um!sKi^bFHzPlevYFaz&~E#Vd(re?aG0SK_3V;x8m;~QQ1*S}hnO$<^+dW)0P2g)e2}^>P9?tXtECjnoh<y=h~unq+m7{^H_bi*EG&oR1Fc?Se{Is$g`NJwD=i?S$(Sdcn}t=UiH#WM;Kl4X+Hv#*D<n34(Z<nY)T)p~Ck<5+rn;U!QT%`EQ@FF_<niz@ypl<5N0p69Hht571Kk|&ME`=YHbh1u1pY_IM1lgjJN$pH@)CuZRC#$*cjS?jUgD8059LZb_?-x^4H~yd9G_>Ws)N;uzS3Q7noq4iVl-F?U($3_r9aIifuL*>$>ro(%<fWn`!d4b^Cw%rR7_=dQ86@i{xA=->s>Mp)YP^WL1@Ucs6c~qR8bQTpb0#ba`05N6%<FpGWQd^`-q7iFAP=pF4K3^<`Im{Z=dR}-8RK=U6>a5D-I|OXcVP0!kpuqVFJio_2*}PULpCCftv1`9m;xExx`A0YOR$IC}~Y{14`<~WHZedMIj<Uj3LYxkqiY1@Ct@-Lxzyg%(#=*9}H@{9SmQ-Dx<8xWY#zJ!w3(^vp_Oeag-4Ead7?*jy>*Qm<X)6<oGLDIqctl&5~6Sj_Jv7Arh|GBnEMUKrWG5U`c|QgZB|?gcp26beu@5`ZzmCM~pw2t#yzEW-cMB`nc8tG(NQ}(EeRj_z(=uE$0xKfPb+bJz~-r>#}e2D=_JVkXRY_OJS4z7A62L46KI>09gCw9~{qB&g|@vx}nOUk)fhPxb77Ft*CLY(`qJGG&TFmWnvR$+7ipXa1^H08sg6_X1L~DiPRW{WsfvAaVITyCy{nS`V}K8`V#bV!YMiK-oHMpn{d|2E$A+dhB#fOTK^GT$;LChYE|;>a^_bv(y2G~zX3Fyj0Ob9r>FLmiyC==zc4*<)R<D|Uh3w77lt>9N&h4)>qs##lO7Bd8_+p&chHJ<q>^j8RY`7WQA73eJU+^`l|wP*HT<hvnR)c}*&ml7xkoZ^>VL_bk{&3;dOyUNaBOPzY0VEE)HmK2vne&fpObO#@!$bkg@CT$8*ILYXlEFAR;GYiW8%BIn7FB$A0F2E$Zmbn+?d!RnP>3=0ny)#=_lN@Py{M<jkkd!F%>YbkgSxSLw>*(D+|__+Xn&qTyKo03w@eZ1&9O+hj5iKuW14U9Dsx(gRkolV3#u!8eH9gfsBRt+%^vMxxuP<x^D31X`6%zQgw=k6*u1IKe(lgSC>oJf*)dJGXpV5h=s4t(n#1@Xrk~XCYC)K!D28-JIZ<T<p3+L^D?Uyz|&W~I7S^>o<Z+MXM+9INcZxLAHLqrTq&wzTpEK}9&pNjC@143ktgs)dY_>m1IJZ?!R<-#rNBG;&t`-gX5*Nv%_vKDL<_yqK6%YmxG-4soZoj0R4E=!*x9IMnLl|UQ3UwZsZ0Y@F0AR9`4og{kP<G+*@qYs2v)fP)RhqW5rhitB$X;~MOz8jg}&h%)&Zz>$0(iF<uaM+8i7$?3EO;X7!-to8b!J|qJu;|kp%xAp{fM556GI4z6u0}_DKzg%WBRqkPRc~SZ2RGvLEbk9*I&FkP6Z-as;B-Uy$S&^z_Af!Vd#UQft1E2u@gnmenXc5SqU&<PNjdEF%N4EUEkLgtEr}D;EkP6^8_lFah4LBT9lHey;KqfF05jw9n{(e22(q9AP-2RHLKeDvJW6c;umI?2o019gXG@hb;j049rlAzE$k}V<6iS>9=&T065}AXP3>?gCI**nPVe5O?y2#8~#8bW74DfAf8S$mXC;&)8UgT7IZik-_)T=v{bPhilj(|f~Y;YOnyjT*zZ7v6dBMJ0L2d^G6QwG8RLb{$1o=m-4xE?BE(jNLvU2lZ)-=Cw>SUB{+!Z3pf9HKQQZj7me$3wVu8G$kD8*_Vq%~!GL3EftV@ZcJB)NKKI!VkxbRuHKk%IAY4@eDWrl)^&1G)a-|KWy3T?k$49MTbzd>2}nMY{pFi06bGAeZZLQw(OQo%Re1|MQ$#Y6zq9@QRZQ%2G#kbxEi7MINvX{?`ODdi}BEnGHu&(#8N`{m|L9XT6?osle_d?3MGcxOlsIQ@7@G>CW&OjX<<n0%*BgK>nR4-6vNjg9r7rdG8xg(!iDD}3Q^bZyC!IIOI<yfpZUw-+vltna+uw3s*nNnbxQj=n_O^O`M%hccupV!@d03(9vE&#B)D5V5r#76kPNmQ4#bQwoL>u(QFmt?4L4UE;X*<;H#5sh<B-LW3;jhR0Ec|H&YC%>Ds%hvlt?z#=qX1)&TiRz(I~%Wmg4bcl~X0kX%tgQhN=fWS?KLmB)MSlznxdRkCrMaABgmwBYCwRDKi4hTz61_u-&Y5EM_a1j;m(!nM4n+uSrKQKE*YHH?L;}mKUtl1I;!culvV!xgDd<(Qs&KK%Y<@I2m50vW}7ajqu7H@Ro0&-`dPnM9?4o?ELMo)*LST=UBE7$Za8jb~(38AX_Ag$<-TbIxtcI3WUi?$`3AFZ4(`Z|ohwxfeZK~nWur1rOM9JJ)LKvfq9R;)uY#+DRsB~9}!Le2#NnR7Gm;7yz`|8=|Y#=&?m$DR#sk*pF_4fWdKqlg8JPzE?OIDT5pW5b3&LrYe{?;T9i4~9Yj!RI<fmJuSrp4c)tSc<`oMNeVZ(XN;aP64>iMlBzD6;*vAoiOge1)yy3cN41F0CdPfBQ0>!q2X)X#QLw%itoIThm0^sO}^9yLEI5mjr{H$a8bJ`=6yrVFo4`)?h3Ii<8N){M4$S2oi3(crCvmAfz*pQu|*0<O)@fa<U(X)`WOSnmCaKsG_)6&Q+rXKvwm7Xgh0nHuI=pR_VtaXel67|nqZ9e!Ie#?cYpDczd}Z<`^MuXBX3i47e)lQelPpm+jR`+S;KQoVA<SaDY_o?e|%ID6Kcn}W&Gu^8tEjtRGk`3xBW!^&8Rh|7rbVfT8_7=rD#i*^B2gN&4dotSFs$Vcu?*mPEs*R7E2nI7&^?PWp}4@RjT{=*!y>+ItEEm^o+aASzXHdT}ZLd=C1|U-u|iH`sn>Y7abI+?jGv(M4sJ__RD<yW^M3-mSM21<UN*z7#*W|!YFMGMgdX*)N@MB-wn|IkQ5sQccsoF8wfl&Xr3-b#%!ens3Ji3_$%nmWc!t2p&?9Q%1W9E_MAJz010Oi?4_g{32`VTWM^m3A?I5t{PjCzPA_kvl1p8QaZZHx@_e%{!jd{L*}jD-MOX?_#8d*=2CUsRzd`w`<aw^Uk}=iTNUZ~^!Ajgk_-qmh4U>W^!w#KkOycc#$75)BaZJ45e{jLfFL3gvD@rdrH^15!oV&N3`loJd!d}-wIe6@00kE!^J={IqneU`EhN;s&hH10RD!lvhF&11*gGlr}gw_Fxk4oC5Nj|0jP~|Dm?2_K*r%N`$>3<A4StIelP^bjNW;9HuW1ExHsRHgu)!fT5#S*1YyTEW1x~-o*w{RU#XuLI{+0GY$%OevQPKdFqkg8L4;uxUoy-Gp+m`;s(Ar}{T;aK;0TkmH6yV?M{uS@#hIPYe^Zb|EQp{_xBV7sM)gVIClc5;YDM{HqcqTt2N2JNk}R*9Y^d9ga6;5aOYnVLdjXotZVs6CMhn<lL;%CK#K_E^1KBcB?2rDfV0oJvU<2DOxEB)V=o5SqPH75)AqpOCP*a51i=R4|PMJH1?Wwx-xhutQQ;<Y!eF3%gR2VG|fD3ML<}6s*{B(`r|&N2V3~=nm#t$QE*2k@__#`YR@)XDHNJ+q`RlfHq78Bj|$LzTqc;C`t&a^=Y3=#Z*gn*lrc3N6W6yDjaVn-6%PiNVsH77Cp0Eh_x}B?`0{5*%bk%Z~fRXCCaf&h{>07i)(h4VmAyLCp<H?uIc5&QW-`O3pG`wvSjq4X=MqWMT7{9rP<^I*Rli@1t+F+gA>&PfLTHr*6evH4qNj$VJ_uLa8KdM61y*R;=QKKj(W57wm3^E6r~ny4V<vfdS+WbJhH?}c=U9z>eCMS`CekOL#_P0ra;=|(~NFJEPOxjS_oDV0OZ0EQEPS`PaNa~CFPZom=As`3i2m#*8hnmaI94tdJgs`eEmf%fqggCOH<=9Z#G5u=YDjaWf3$wCtlN1OFf~S5>tBmu3vHwf%s&Ppz&f+AWl2Eol}961!xbP0C)~bA=5}(Td++A-YFi^#!#+dW-y>P6_W|A-ob$q4Xp*&^vnV7Y7QPZI5c3WU`wvMO@8Gu3o&41QHRG!*{#RBzL;ZJiH7Dk3=}{Pf{nOhtsmCM`p3zk3JZCOXwNwB1%U-C)6lS&R8fIQyYq#;7I<h_)@%TTYY&ugDG#w_p<+Nwb^E}Lh;h{O6p)s!Z6uQx$=qYxj5v%8ero4J7SeyRIJ1FnLM%0rixfe?5=dVko)y!EiDx+x5BP@>OUj=}kCN^G0kB5+1UHZjpCi>u!yT(ji$q>+)+9Qv@4Oq(4UMQb7fuC0hqDFh@=i@1jdeFvvow4_X|qIMIX4l4ua(!uhd!Hmh>5~xjS3KB4071xMWOw@xRDtg8i^&DIiv+k;?DP9hh0&}z7vB$_vi^uriFvBNAe=uiTA)m2bEwUCuA@zm6Yrv3Eg290;hl^nc}xE;CD8T<oLK`vEd5g($0xs1;Vh~0eKPm<SL%6(%pm#hm_3sw+67%+KwSaa^nJP?db`;3WUq#s+3`1tb2-Ek;InreTA_38loXz4ju3Pa#Pi>6?{#9Aj@wU5ZoRRR1^K$OZV2TD#%{z^cGhww~T!P5GG!#wT*VW4xTjmLZ*Qu44=%6!PhcgS_@o0awsrsWfr3Mn?OR#U@rCgPKS6P`$9@w^z{n$)(Li>gW)`>vJ{ufh<q4j{eho(lZKxRvaR0+<?UMJ&j=W4;g*?Yk(17UnGO+!k0@mB>heblPXE!iGU`y)Y3H=tJ=*5iR^y4(OtZIOKm9XzZwmWb0NpO+8Z4GepZ})NY@R(!8cL)pq4E-=e2xZlaJj$~3dPhtnjW|P%eFv?3`g370G(AQvtxyjJ(p>w5M&JDq^lxf4NyD?{@(SCqVMdEUL<T^X}l*Je$ze(H*ELzAcHsyDQ7}Q3&#_|fZ%Xd##&Ceb9cg%P4tSC$z`8cFh~i3XU;2lmoivFoRxfpo(+oe#jubY*#cm1?12atG9V|;>qeECw_(lQ(eXNAM1Q|kD;;0N@_r5id*jo=Q>KqxaPS0)dyHB(Mj#_YV2V2z2lqJ1_DR5IAvvab6rlrOSi%NubPsKxIPx*o=$<;w#ziLi6kRHmvhBl72b)!WGfZICTs9`<Wx=-PqC4=UVQX9rcsZVlor#UmM+bipzx-oC)DVP0Vlep-S54x?4ib^3V)yihyf?DOsSm)tQG4Qs;~x7;18U2&lE}+iV$-E~54;@RzNf-2$dTVu$33zhun=buVENihz`osP`4>RISRMY5Fp7Nl7@0r?0)7ikaRe;ik@R1o_Suq?A&E+O*GJSmBL8s0D`+|YjUl#CDy7AUoxf+$=U6EV`ohswK>*Bm9{AD0slx-I!SMr?^YlY(d3%3*rWepuxl3S@ac`IQtM*Qm$SYY_l}jjb5?^Yw$Fvl5pL0s20EGM@4g~7M7xzfe!xQcRZg$wUB5|oUKII1_p5Xq}FVtVKIXH(Su!zAPAljCE{9Zs1#>h{#F<-Dy?Xo=D-n*tdN}QKqKB@Cpf&X;Gsp4wP=l*~{=Y%Hto`_&cSz7AW^Xx}t3@(u*+kMU;v#3*wq)PA9G^BJEu2Snzm|f@3G|}ZyawNZv;Q$Wl6T!U)mtz9)+(H8zh?tAy!y(fUqBt;mZ?nrD1=F(RCP$Nxgd#tAamo7R_SU+1X`=?RRcp;gDZw)6i&i!Z`;bm~{WiYoq;t_OohO~Rx2W*Ih(7}@)Loh#EVTiJt=}lpuY!o0b59Ak8J9<0P3YYLj5|sVN&MwWrTXyVg|sIvU?0G={CILaC#%y{;ki)o`j1WpRreH@J>9;y`b2v^`G&%OR>wuqfI8#55%P&ge7sAVJXzta!WPaN&!aziCE(z@6drITC7`2-%9>hsVJGQ-P2R(@2!?Wl!jkP@c_%rR>+Dp90fl?&je_T6QS^tCkfMBy%A~;}61ZoG?Io2JKcq$sd3HH1F4l#``m4;;xEwW(qI6XCI4iAK1eSMI15-!ms73ika6H{zZD*&snW;b+C`Y~e;VyT`p<#Rxv8FVaaIPn|4*opbsDJ?^IM%PZI+f3x&3MD*u$$<9uw~r7#P*)21b~nkcfGko!AaIqv+In7q+g<h&>TEFNYF{qlGAbqbfNVctd@te1N2?Yj--s%xXltzStOTq?@yXCr5c~)wv`$;Ni}P_?}p`gJ^KR86IeIK%jGW9#umth?LaOcPopchT|b#T#ev>?IHS)01lmH0g`py(j}jZ{OXPzL5Wt3v$N)J9bVMO+Dx!JbsU`lm7WwG8F)RL7wPy*4%!Yv45e?60Df~;G;T*+|!fPy6Ff4&czoa~agc^M{>@b1k{^^g>gtmn-)P(F*a{+KQfN^dksPp2;v>{q5!VER>3)zyNkw$5ASdEyvB3~2d-giOM5NmO}ArQ<L-`-Lx1ufvFK2eow(&g~g-ijH=QJe@;1qTmt@FYY}zv6f)ECQkJ**q1QcQTU^2514k1hlp+h#^27U4?TZ=x>v3cNON<r}tWLA1GgkFfu&C-nF1p77I9`?eyy?+zauLUf6QfaxUfb95#>@KDC3x&kWX%(os(77-G*!3{8p-XtZTqymK*Qc95)i%fE*Hf*!2gdod$cfg@*J)ltWWduZHOs;!&N8<js?6V3b!oX&1~G)!G`v&}Cl0`q4%kqRKM`Vq|Id~}qTf2km3p7Qq%;wpnH93Mx}sWM0@bfJJUV4h2LLIs-|z_0X;GKOkX+Z(YnQ_W@asbPt@E-kdRT2DORak1y>=S!YqQ`uBv^t3?Xm&;a~+Pr0iq=Y7q69>xw#U`wR{otl1w!;rN^r>B?-RMxr3#9wEzEXJ~A|ajND`xSipIl^WrEA9YMF+ZH4zkwvT_mcoq8vRrOA9!xOpiz^kf*gQ0V6XQ;sPR&<cb*tGJE=4sjWa)_F1SJ#uWDO3e)ERW!ud8#1<Z_H_P#hMR(>dDVdwiF+X(>^zvZlL_~38mr5S}r;>IA8mT0)4p%4NcDARV)W+L{?5mB{$79)+_8*%%c}{5_-Yx;(c}*}nl8lzeP=+DczIIDST)nPBW`u=149~apl))3ZTa)xQ`gK#RB$S-=sF=(jLLLIYm?S5=tnIM4x6j3mwsDP|3>PIQO%xoH3w(8!^0<J*`+9YX{h+H<j_wZ6@~jcRC?>I$O7W<raz;?JnRt6ZMGMjqlbZT|)?e$a3o<~g6Jx4WLo8BSv)qv;In&6|fJd>i&Z+OGdR{U5X`|~@qTneV?*-8ooHopv?Ya-Nzg=y`pu4=vY2#9@IU04da)Ppz6Y<U`cnM9?(g43piHgi|w`V%?3rKc1U=7F%`g5de2;at!S$h)aVqZ`xQB}jYYnzQ#)^F%5$$z&rKCH;X>F=ewIFtO1;ch5)ME#em{-%z`v@4wrqw-%`U^VZ6XKjc)yoGuHOtkkNgT)Z@y*WZSDB!ads{%=f-&UdqfG(1ELOdMRbUP23R{q`_QP*XVQG;?Y%mIpWB3O(*@TtOAV(H}@xa!5&Cl~?)%0r*9T=+Eoa*8VRlWv+fUst<<!b#|kW$gz${aXgp%pTNi0p*Yj>E9<ccAi`l7}e~X&y%7$Bu%aad!8NpKRuAUs{~cDc%E|ViQa|dtVQfI_vLW4oYPI8DS^gkckS!;fZ2LhWEE~`M^8C0?j8moT!_d)Y(hrIR9G}92Y2|wKT-5WpV|_a)n{ORb14Zmlw{&-1I`nIouVRgN6o9tA{XAoQ(b{b%ir)@y?~@M4d_@cMo~>U!#q<{R;y0<50RC}(EOh`k`}0TQsp~h{*jaF;2$~;%7;<G6>=#iSScTTwTt4eqb=f%S`Kqav}?3NRbwKDlg!$>>63m4XS=(Zi@RxvRHzD>r?8LR+p#fHYL%$rLFyOVN<7F+Dm8*Kil9x!7%K5geH-sWOr}E_W<BjRvM3Wpk1`^Ob}{AKDN{tfzg(D8-$`u66uBTl6;)+<)~qne@ql31s_<r&`GQat1e|K06DUgZe={H$5jm(^w+QrFHp&nd^JbwQP~w5QsW+=BrSa~vu6jEV46reE+fnuwjwEcZ2W|Ifldqrk$k2njj;L_S+C4K-qNjKL<km<^4V;8`X+^ckvGeCZM=|hZf&ioz)Ku<Zp;g_=1o?XKqiIZj9`4KWiBPyi&jja9slpg@K+#Bb6+-f7@bDXu*KVHYw=fOoNtd%9GNKQLdT9!rA1hn=pB0xmk!HaYi5w9_!EOIGOZ^2C7W*@UD;^00H+SY5rD}D$AC+|kd`+==dbmkBj#MEt16n#+U<fLvzh1EH2>!Wu%s{rRVrA#mL%qfnbUx2^UN7=F4uJ?i8_IQyT+mFOH26hYJKNprGdE<GrV{mef7mbzju3Y8y0~^cQi<R_RDD&Sw3y3}6ct@yl}HI2Gc;W`0Ey1`L){kEtFPECVH-*83NQ8#LsY?!J!I=$9+95@5IaWfG$1~orf{f!HLx$le1m+bRr$@oXc>5Q_)X@nYXCAmcmXAqQrs9AL_S+QF;NhFm~!LjikT{U{QV_!V;2v0;Owo#@zZW81fqJq8lBz3=ZsGm2;OI2Bx9+s$_+-oSx&ScEki_Y?>#j5*FsHzbn^*d65z!|d?6<RHCP5%$kv9j`%lS__gmy;25yAsO$yD{-(3%koSCp8IalYvnIOroEid*<>8-HJ@nqj)ZcdLo`ieb~x$UbA=FUj9kA9@3Uh7F^w<gNJStoNKoOx0sXt2anl0+TS)62OeU(!<Q{>xxFBMk~Ei_QohXgs!y8@-s4f>AoUWur>@8X2+^<opvqz(hk^vr=e%1ig;>jc&kmAVLJ#*<e8gF%=<wyfZMP@501g8t%D+VJLUlfNQy~djTiP)0DyI61Mk9g_yjpa7jE2s@IB_o)E-}&_x`?|8}f|D$u<2@7*kHB*(&}aju;R^-MyJ@i6~y>dDMl-T6L7+C8}Ykd%;_t^F*IyXsQZ3fnn=4Hdg{FuRhO94eWmrQ+(!eB?IY$*&QWM(k(f5ZcE#8@_wM`fQX9EL+X)_kP(K%DE}gp++9`&_TUJt!3l&DpJ&n=x+X0g^ghHKm*B`B@Uu{s_@kJylclepsS>xG*P5<dWuyh@tAANc$@>0Lt66|6WiqZbeoi2{Yhd5`cs(O#`p99l3jHdN$}vcY07iEV@$T`JDj_ufdO9gyJm!SgVBO33^QH8Cl-eh$rN+cLc^gDw9kIU^cKH<_pQejJ>XQw_lELyZBB<DfxZpPf1=ad0Dp~0KSm6`gWf>yfex9b?3%x{I{*z#5|&SAx6g<N4w5j1!c&Ni>O@$Klt~JMbD1mts-Bs8HS^wn89HH80|GK<y`2G65nDi8GZ|#SU8^Wt@CCJP=syCJ0e$rJU9HDPhY9^(Ns!utHU()PxU}rB^P!;nS$V|%^eD!5NWSSv*j?*Z1j+SefK2L5S-W(C&(fPKg4V20+_GwI<~-s@+S)oQ!nB!4U7D55Z9<!Ox{m%4Wb<)8{``6mBUdckfj-Pc(d;)mid1-vg6pM8F~kOJ5BtQ5Lwv~*s43<#zZxrd%+Gyd7aQ81`B$~RNt_=8IwyC}7WwMd*Ri^R=%;<g0E?}<AX*|IEQ7{u^##}Q#SL$?Q|u71&S?lf9|k9jQLDmoODhqyoN7tJedz>fL54_H6Y!M?wE0t<oQz`>>rw_!4cixTdbP{Td}0eKk9HZ|X<Ge~P66xsQbPh|$hmCq#d~o#ffha?*=0rv+JQ#Qlr%o^E~p9sac8jRo~G9oU2C(iTM)F^>$+=PeX|X@5@OJ^B2NpoBWy}Ro5)5D9-a>mA^t;J2SVyo|7KzugqoTtFLxm~2XWH5QE&wljw6($hUC1}8%Axfa2*f=eL5JOgh;55l0YdWB-#^g!ZIaIL1rLX(*%z74=KP0S5&79k{A_cIH{q;P)ZZ+P)_R8yi<b{22R}?5Ph}wd6a1qHrDPKssM!~Q>;UL8HZ1FN}-bZnjo&;p~`HtC-FY0NiN$62R<8z@uwt8r16Njk08*yiE^d;Qa1@9kP~@QnJQ2<G^VD@u|!%&N3tT!3Tvk;x%nsw#qzz<<*p(`g^4-Uql^jBsP-~_dNuKSp_9ZP;8ZE!XvLDU(NLsp5oW3VTo2Nc%A_Z2K(bB5XT6rGPjaJ2^#u%+<cx*d6oBiqJH<9dLR<r%eM^^;DtbJu8AY^#i9vNual%WQ65VU)m#`Ip=9jP=3+6cG5NcxN@rE$<?PbJZz0$RqNyQC4FcUYKlcSO9NDKD*v`GX)kDv>=I)llQL13*gDgw;kFlUTe<(yZXZPrZE8nr$wgoNYKElT$gKQ#A1nhO7Ii3}8vx+tK30bhUz!o$c8A=v`I-da>EugoJ6+E;S~Se&thqaEgm%6%Ak6k0S*W@-wMmxPD{t4nw(SN}jL+h(RU=xCa1{=XqvB-=?P$~ai3pz${|0<5aGUxG}~sZ#=h-{H$m3X7JRBsDv2;*@;JUd{Ipp?Q|EBh?X~Ax@Ij-d$UIlS?)PJQuko?7Zm?e$^zLZUM-Ul!4`%5QIyr6Xx!2(|_6%5{nr2^qM#P`eVQo>*v~r{TEVV7;gq-ZZ;lj1U3#U{l%honb0Hds~3pvu>wb0%O4XI3jHjbUPt7aF@qhoOM5G0R*NjDjodEneJ79m3yU9egDCPOtXNXnmgg~Zc_Xnb^<Dk={)Nx`&4Z~xF37@$q>~#Q5Bpgt@P<~;LiTCcK{%fc!JP0wkcSo?m}6EBSh;^Oblj{pS+xIQ<6a{y5p(v;I0rEJ=~_XFvA%P5PD$`~-UIOIPYFuCnV14T8=bvOV(O}bPT@#<=cn(}S)ij{5f>iK(7217;k&|9$U-hy8CpXf`5|uTFiT|(MnAo*AbUHUprCD^lLis|=9?py_M`^G$q6AtC4|Csj5deJZSEDu#YVG+c#LTl<j+}eO$np<aw+T-i3BL)IuOMHZ(CtO6PSah1P~^DEzvFR9qxg6*tllJ;8$w}rpGi3q~f1^6@LP0a7xP2&8Z2$ARbp@;R&7mF{;3*zHPLIu4Qr1Xg99>uUGkMr)j}j^A;~^Bxe#H{SuPH7ewfF3FjE3V$aP1RFUt}2+<p-VO=Afyj*PEx;Ri0he{=ncvhUIhKi8SDAW(*uq{ot`aJRMBc91nN%A(x@}I8f4usd<>LMN`>l&fFr<-_80v1+u8jZ4%sOL^ma+*!NwF9xQ_aEGL)MPHV2ajBoW=LDG%@A?r;;=tCxAwJHwCaZekHQp;TymM}QuVBZfT!diMykhB#k?5V$*=W}CqzWiWuj{prCga@F-|hFM@+*+rLsl*NJAar2I0SV@&I?Qp?8;8t&YJMwVmX1QT3$xwc65&@^<yLzZ4Z?oxFvzP1tQ3%ewyU4XVEe$jE|554qL~XRB4T`AxI$M3%MV{0Sw!g*_ZsXVqIa;wz4`-F{kZg^=Y^U+A#>8t+0u6%2OCNDhF!)?JSRHHlj8M&m7k`>=5uoO(Vl{+WVdrR>1`c(5l!o=A}$Y)nfs94}-)kEp~Z9wa#|t}zsp^jQrP2SsGnJIx4yHLysAgFZ%?KNkxR*^|UQHM-u^p3bSDp1s?k=<zZGT%{QSmyEf)pGJqM0tnWJ#YMv>)EJIs`RI}A#E#;0mtu^c8mHSQwznbt^+yyNfQ!U99@68z@<`HZbbE#+el`l27(R?TA!c5*r${R*76!t5GF4w0G9z3QFhmxZqpk9fk{VB7cyeCI0R&>rRtu=;Xwl16og$H?KkU_{qw$r_OXNzef26VbC2rU7@kUbBz7xgJQf_#8BLaZpO)MT+8asrD-W|}FZ2>A%ZtEgUwRg%~vD{EU`6sbu^Zk(ygL24l7&4-DfKGk%B8XQ<KoI92aMR$Y;z;XIuI*tWT7l%q>ZObO(RimHZg#)E{*eqFQ4byADQL8_IyGo>C5|-gAqnYoxrfqHO6iWVS0=c7wq&8CcoD3L`!Yl$8!Wp~IAA*3u8aBTq|xGr2c`?4R~TPx3o5A}7h(_qQ2RBwMcHWPt@i2Hht+*pjcO-+^2l&k75+f-7^1$HJbYkV?Jg5Hk5|IXhQ`AI*oD=OeCW91@0K}{EJsvbl?|96_rAjTcqkbS4dJy&oRZw*v1g{`wb-Yo_>~`uh%%Gv<1eNfMO0RnPOu`TL*H`BAwOL^0O6xYCqmTGF3|+Wjen4(;QJ$QDryORg!6ndovqNvL1Ex8k3f&C9EVBlhT>DeUV;WS$fW1+F|e}r5b=h`FB|1In?0a)dEg@DhX`?dwG~TUVroNz1r%;vhYL0HC(_J_A(LnIVm1lm9rcSroLzrHt<6!$5E~GX8Zd^)2PuIM9q&ADXXZ(iWbXEI-_C<ZGBKP~R&L58yA5|j{^>`*XO{)fbF*&5svBH$S%xJj<8$b>O(=5b`LuTr^s;E@xj#5Ny-4{lb`FFmp=OJ(>X{)F<W;@UQ7AfA6ts3_r3&X&@e55SqRVL))p0C7%ztK*Q7SeGb+>pjiCp(|<i_+_Aqm477Q7G;kK;>k_R>K}VQ6nCvNFQ91D-Ta>j=yT8SDuTLo1N{zDih#WX&BPQG3NGWOuM(5&~0_<MYY~$5{1_S%3|2Y}KohzvZBRSaWyYevB2T_#^7mP|ho@h4~Gd{>_Ze<#+~qZuV6OoV-wT2Z`pjn5+~cvOWszlyJkna>5S!(Oich42&8V{Uv+Mh#OV(r`0Hzzv$oGmmHxC;}P+CooT3{sn;KRj|dFII&`I2gQ}ZoO|z4hhI`RtVSlImN7`XiwsweTz{zR_V*y~k;Zrj1#d{hJW|*kod0}i$npVR03CA1A<C{amuk>uRiR;12|Epc9Wyd`MO?S=cU{8^<x1=GrdIbGWNlP=k4ID=2G-*S-5~)k^0SkEAZ7@-Lfz}95;2S=!-H;cRVPnQ`?0H(~B$z)niKYGGK$Vo~F^X%W#PSfX!nGW`Z|Wr>gA?B7<^)p#;BX_Jw|Huir&xq-Zb9<h$7~Zm(Z=ZW1d?b~!N5p_2q$Q8!c%XmDJx_EmJC19m`HqW9!2Sf=*Z*>JuC#};kl-xIbvNo=1nC?d}<EVgg+aFq6KOqT^}y!#w#S`7{}bvRP1plHv%LPjOL5701OLEpWtPUjQbBfkXcm?yvCJiE5Q~Z_zxbGWZo3B(@GHx7B~SqrK6-?h^-G*R=JFF!DRFG#<OZ)gNi?_d7E?e7@XJdx134a_Q+xZolM0RB4pvqYkLsIh=D@pNt0$ER-!zWc+i%Ik=*|;6FqWSnd|`yjzFAEb4iYT03ApOj~HobK%KIcq`~2awwXOJp*2OF|Erc&ugrQ$=q0b0#0o4`9|l#sg3c)cG48~Wut#dhAS*)W09`<%eA8`Ium(<Xs6;%WxFC}u;G{^#Vs;-Q^ONf_IGn_f+{m^jfKm5ixv}7Z?J~ZQfpJAC$_g#GyiSeOg;r-^(UmBT_msvA<E)0hw&sZjkzL+XvM6{}Hh^2}2BFWQTR0!oND5OUswJ>9nkDZlX-l>AfS`l3r8T%Jq0qxLN$j?^k}sMA<_vw^4)M&5#-RREYJISQ3o1Zb5@RiHWG7DSr|B|Vc<iq^iQ|wPR2y_)TxH-ZAh;0Cp^1mg+%Hd*C(Wm^y!|gT>Ep1-j-a+8=78AYkMO*c2)aBU;nh4TXHHm1NaFGTc6lrSub29PnP@r&SQ~D*feuV0XcGDJ!x&0N4J{&Osjeptr780UHja4z6Dx<S;X@F2zK%oplKVOUb9E26ym~`1AEwLQa=ka4H6NNd#fp6Fo4g+oEMYHQ1k=kzNMK3hPU~eiOp;GWD%y4QLcb@{3?tn|pJr=M9k}XIVu|q*uKPsD#T!H0*25zb`Lz^e;>Q)Tkqn>@f6JF?=_M>qFt{`rZcx`)M6${OtOlVi>1_Iv1tLU@h$)nbUO?oai>eL?49}5QFY_UVBnM&ez}Kc8TpBSf45@)OkVa|k1WLWED5zvrtYtl`uk~8OW%^3mu5fTW*Q#&8BFUs@IVWTl8{W7?+^N`8r#=>th=_PJ2E-sjZytF=0tM=Un7L}J$fUZgsPFX5#~>doj_AF11&zln6Dm?JkA}hlDL7V^)U^o$&*Y?f1bNDn`a@4oj7#E2BVh*#B0NF2bjKY4qrdP2HfNbPn{Ew?z;+`s&8AzG5EgL6%vA1ACbsdP>M(8gFvx@h!r4Gg=WO0vAad)QtZH-sd*e3IWU=UeL-+8k_nUTWzPSmgLk&!uMfpJE4rnd!Ov5Pwr0K?>7@^CO6wO+cxa;C3%iGU?PU)^dMxL9_eQx-<5v@n$_2#yd=$g09-;;LD%MB9ta1A;Ujwe$es%r({Syfpp&v)#c;)y8;e1$aJw+>hUz3<K7TTcrE8?g`xC>C5bf%ca55K?o7RfK}TgR;!**UrrRYghXvr>^pvowRJM*qqfDBC2%{B@swFxdAysRpt-Nwt?0ij(?Xm4)X+?D4ILj^y!WAf9x!~RvVqnh^t7n&6s(H-0p@bS%)!ez|;0S0`m{yehFG+-GYethyY=PDN`R73UCb{A2~RNu>B6Jo+whEBG?b9<JoMI%YK;T3<>laqbEn?%1wo?ZYBLOqbdbqWtbthZP8TV_Mln%<)y~j7f3M(@XqLz1xO5175k8Dj;7<W2EU)L$1?y-N5SJONt7kMOPRw_3zSX`{0JsFCaVzPkdow|CILEaGO5`^V)yCWrE8^2S{~b9mT?~F9_-}wR=GMGD!<W};^lv!Ca7Zhp|b9y8;~WL>Pi)a1dHtg15muKLIz|is3vIv|NcBxPl#i=WbY^JI;_=bfi9UAC&lhPx{2?ZSJ3n=DAru}?I1e-g<KNd^yyI0mL+pwsGZbW%vPD)J?2+45!t9omGlN^6c74CihR-Xe+5j?gv5_6s`R?y*s^mEaW#1&q<kDUSkg=Mm}umD=lN6~sC^m+s4smx$tg-m05TCKJ96~TA>cF-WK+W2&*s^~*KiQXoX7ltId5NgAs7qr7q(jl4d$Z{hy<~(me?xhJUqsLsx{AOVcp8MMc9yNHqXuKPNDLlP8)p0o@H2JmdFCSq$Wj?2y_?l&3}`5{Vlc$<SvW+AxGby03OA6Vw%y>u9N`h1)^)jn4wP`d*oe<NLsnfa+8D-m}8IMm`wI4&XTB+LRr&a1-;B^emBbWt-6?cYLPX^qzsAA)o*-$T2clKkPSB)&~r!-RH&VM)q0{sEq&c!DH&<(TR{QxH+BH_q&#?KiwEv(!6)_6iGGr!3p>^?J}wswtjyfs1j|#5BBVlapLt=mCLv^)K_paN@g1wwl>L7ZlQ1~|B6`wG@Z83tUPDRYDVpMMmyoY=#{Xp(&7?O=9MrwpHJeMJd*}C?g_cj>rn}>ik#-ALovXV0ldTjP>VE$NRjU51166fB;(;{T7Pir9Mom@)M-5G9?c+~$Z^2<nt#dWDN|quAbU!4_$u{0B2&zEO02A2FS%*631u|~)z4kz?rZQ=BC?}hZ^ji5N#)lVjcXa4XR%@yZ{-o~>)T)U7>657YP%%77E2qXl5`ea5K~PHGUCj7a3|LrKVw1K-bHz20cz$YrTv7>0>89U*;g@5%_a0o{SDIf=8+N{08+7EY!Ddzy6=hD6vKPHp5vd5PG19}4OUf5Z4B31SnQpX076Sb#q$kb~0+r*TJu=EEz}2OTJbF?20WBnl$k$n1-R;EDH}jQio0bQ0<BM!N8@`PsupL6I$D7#5imeHu9(5wo)btn-dksw~#|OPt(=e0Bw)$?b5*wh1pM`18LS-#XrZ$uoTT@14-S{2QH1G8|;#%Nj_$D~d<Kz}i^79tAU0LIx2F71?bcaw6sRIA2bv=(~Hb4cDiU?{;_lE-fWc9TDviB?vy|r|OS;4VEj{y#3$C;~HsFhW4a!x7B+mC2v;SRzx4aeFhmls;8SQ3)@+8!1E;j;0@+SQZY_klt-W1NXnwA1##-Nm^XdH`i9l^0NB7$i#tgFUUEOUqx3N#r!*RM>#rDkXbA@uz%OVjzjZteYfAgK^fc!$A~QfEuxah+aGKcvP&ZKECHk=bbQd7E9z5)<q#?@n0r#gVo0XiDmCGRLVOTM*Vlo<2V*cGe-Xd$5q@dCWD?On}qK)RK1QYRY8glDwcgog<wa0zCWMreV)Q+ge3kRCLPQn;Tm8d=5s<1QPkxW2e_ARn|urfehmkz@#2fvP{1Hj;BXAAjMm8D!`wn=^}D#p8WMseqwj8ok=+7f>(auZ`mT)C#+c#xmv&)0JOw)zO-#~w=Ofw}ZlFA86)fNqp(PU=%C&Xe1jpe*t2s7(q#4G4R-Ahs46jsTc4>gs_}0gl`zd}pzJ#%}E?Ta%W1_Xl2y)}6Zfs~kJ?_CinfiO76NF5D%JT~U>ghT~R-Vvz{65O~0ToIXdvKdYl-CY@KklOx`5@?V1*?+2cp_d@jl?W}ha<PgsfLRGo6OCO;o$h3aSnw9ePjuZ$<613*W#XrYoQ*)C+w7mP5@czy@Fycq1*>;6l35wEnn}6G%Pc;)MtCED-pVkyFS7XtM^NSM8_K-MAsBe5(YTO^O|H@e;Cm53dF~O$9K6%19Xe7LDfP3+EF|;XzUoAPa9RgXr7aTT;Il7BoX63(k#KUfe@(PVGbf^IRQPr5LRDd5o`8#5P#wkrrC!9d|{v*pqPJuMS&zB7^Kz!>eahPdH>^09XAzd9TfR4?;bid(E--PCg`*+xM3L&XZZrbtuO=W$&Ooqyty-(e!|gJcuS$gYR3)gqUPH;?KHtwOiG?E^@o<-7s3pba3Hp?Yt(<65ke;lhkNK8FdiNC&*1X#=z2Oa;cZW9?}H)&ckDU5A0kWa6p;#Ib1knAn3b!*sEgo>{032A;7(E564G)T?PGJP5S0o-K*k}8Yt|6vr>EYqS03}b(@R*LV`ZDT|KFeP*)@ScY8w7cA&mkOuW7;YvwULGNR_&=mqe8{w{C=z1OC?vf6bW8Z`VKgl#porK8Zplp)&~m7}b-<P-Cd4x1U_>4^km86>6E6HC{TI=+*@xzF*HVW>v94`DD-o5*i1*2f2#3Z+LqTB$&mUz@bGYGl3?~yw$0U#IQ^xk}1O*mO~sRWOW;;K7Ga=Jc5+Y<6B5jspDD02~7a>r}@-p&|YTBCwQTN&wx&!i`Y$3QlL=Yv&uk1A_GW+MhI#%8bd;*l?$Kp-q={2H6BZumpETU$9GBABfdhA&?CDUklKI$z>3L%Y#?M9w9-92+CaA>=L(~w11VMh5*yoHe9vqwfVauZbw(+Zrz<}<`K^;>=G`e^sQ`Ckq=}>c&sF+6P`{(h7!F){48e<!k40;sD3_9gzkr`2;xYr#+dCBPJsC#|z|OY=T0W9Q$_!-2?&ko@wsKSepc(e+2+1q<mNaj6eTntqs*ic(CM+>7*FSM;Is`XH^J3$N4i#x+v97DgQR;WzJ>mu4bw&4v7oExaXpt9LEVND_W9dQ;4@MZ(@J+6aq?nPlk*^JGo?Z?U8I33IdM|*H;aD*ZZEx>1%_q2wgEu6QjWY{#2A+O?R0xWB3Us>34vrkPM}J|;5rF82%y5f>?TCj}R>+u`B?5k$d{hK2Z=hZEHu~(k$Go1vWo=(RW^N&z$_R7Jb+L4*h8(FxNkCol7?6I+m0(_hx`eiYfm6c6v;r}Hu}vx{1(U~P{kWUbNCQbX$<J*3iOiO0+Z@$MmR=bOSPYv2V(3??nM8}^;ikElF;~#oE^`O~GlvOUpE3((62(fY#q#&S?agR3a$T~x_$w#8J;{b=R{#RzIx;B^wdB_C%P*f9V9!q45RQ-gKzE&APFFj{y%?@miK31YP6JJEAt{@~M~)Q}QZmqzT+W83-+6RA{&fN^OWSWO<LQ(S-lKOAp}90OEug&C2J$xY13s!8ek_0g&e%LonSn|Q6d&VEMn11Rs}BTv9tR3h()(j2ISK<qbcrB|_@W?-3AWs8F0?1}qy#u>`@O3Ev!F4ii#2HCq(}=eIXkpJPA%$LamC0$bUk*yEaTqwx4n^W4Cj(lf}=<H5FjG0da7V>V@|kIkzdM>xp4(gvNBY?20R;9<_l@Gd)l_khE0;_RH?}Orm_%_H$<=s1F%?42W&{A8CB8SgV0gmJ6gv)T4VqKNnzZzzaI6*r!i%(Su$BWwaMR%Dcspi_6a-Ir;yg9gZD7iJ2!26s)3?G@{gzheux!{sWJkP8%UQhJLil%vfNk}%ODICq0@rFJ$62ZEvAeF2mo+gthMe_oxW&&!FojPpfA@EP`ON|t8s)`+@BuSebeN)GW))0P^55OTHyZ{fh+QmPrqGi(Y|wfKJ_$r9pHg5Y=s0Ud-oSl&B>rffN7_8cyz`^CxCu7oxUUNd~aJWv-qI)_P6$B5Z@y^Ma}5XYbN-(JD@<akQC&g6%$k-o^KINLlDx=9rvp%(uAC=lB^ArWLAU$&XU5WY}XArS~be%zzC;8B%5ofcA^5+icSxnAKWatyF94{k|M*a6rfBq{o+h6oQ`Q`pUBJmlsS;rLz)B`A?x*3`xID1EkU6kiC@BUyw<fP<OaJdCrwezH=Oh28^V5ZBuSIq!zR3>LT&Z~+KeW%v4?UY@dcdhQEavY>QCYmBap@Y2<u~ZCdP6<zZqW4js$2$CcZ2+!fu5yeijm54Clm=FNXfecwoSO0qxU}TDj~1GMG$bC4cWdlRfmcb2wSGC{Se*Y?wN**UNJgB5lhO7FkKtl{Pd;e&0@KHYG$BN{5UkDe}3{GwLqfjpN{<*<g*12=CkBQ+KoaU1HKep&(415HuTo`}S72`@x{C<zd6fP(-zwhx;>suYZqJ?GG4CJITSY7<CDxYKR}VefMQK{T0g#VgHVH5Y<(*GhcTR*i(u@eM`Y*WM(eO0^gNM?5onnK$OrcKS^X!D86$To*WzEBlyHooK~CUVo(6AV~m_fD13}665raD5#KgLme_^>*i!b;dgyHfWimmShNfs%#(TX}7B<5q$?!{;aG(B)|2{4k%tCAF$f!a`A1!%Lz$KfsK#&~DmI4M~CR@BYhk%q+Yr`(Gl0G_{7rZ<<e`ih@8qrbOtD-e0gBwR-7fKpx9;16H@d})_BAZ`HSRh#9VP^2zX`<Tfnj81xFg61TdBHqhh7*VqR85cPa30uUN^KI&Az!jS@7}SY!6v7c$TSt93jz?LdMt(iY)Ae`Nv{fthGGrHqEF#M#Ol9E#J_431v#69dTY@V6xp!Q8_mo}FQYp188`4B4Iv|@6s|b^4W9*O)l?{yG+tvPu6e=V>&ySn9Ly7-%v%cOWfJHItKX0Q9>S$>z>7F8LHb%jRU|?Cjl@t+;Fs_-RbV1A>x~6F-6kFpZgt>k7%)AJ$qQcr3y`;xz7H-jjv|Tf0TRzF-O<iDbUGq^1)eO2-aRovaKue7R3HO=2NXB(2cSPzymJDwB4!GL6YtW$Fo29fI52?F0$1_@aX$eengFCYbZ@*iL?A~)X;FOUHIg?(@*kFv5DO!&vCHGd<Kp@l>!D9-DwY6p=rXPX_?1uyj(i!1H}86Rq@H`gwS;#V$b`aq;d_a^_R1_OZ#~QLsEPb`=5tx!HBhxTym83;-JTR|i}LsRrDqf^<%L)gQ@+UCB@-R~EF3wao>L}WT_<M{-~9ODcM}OpfQ1vGg|nMOynIx+=SSMlTCRFMzC#d!6QQetJ2ndC{DkK)O&<0RT!0)>4FY;d{n*todptz=(Z*8e^YvnHZKCdas=}N!`-@CqLdEuaq?S1xnE{hV`VA;1T31LND##l-x}eM80e>!j2BHqSM2FGDS?C5@cG8v-UZS5ImzEi`f6QP)TGHsAdVBkFyg9=<9wqR0@^XuSp~sAf!`TwbML<XTJTmZhi{{u%mayDgB$R^5enP<H2AfsBDC=Co*<_~#;zKXZ@iHsweKJB)Vr|3CGU6^!!G20$SjuIYD<jOhk|NL-1$O2>`{N;#$1;PnPl*tP?~=UvRh)8QPw`yAGNnNx=@pF+8YCq|Xi5`O<wG>E9Rw<R#)`R9^ai#ZCt;v*F%=ylZFP!2duxMahg###F#ze@W_8md3h~{=!dCw}1X4oT8(z=jB}by*8X-ujMOy%xy~ms!rvI@2uloCcA+JGW#mOt+%r-E1XE=aW`1dPKAgR4|#o<AG10#O}snJ%Br5TUFyv2}z?mr~qThPt<%h<XxT_z0HFP#=hvR3#kz{aH{&MwdaR>%h?GU18uFF6HT*Xcde9Oedd`KeeDNee(GCc#)Ns+RJMj2SZyI?+babD#NOv}lcdBwmM5Glhp7&;`sq3?N1qdhe@%NGhCRgX6r|!&##Le}5n9i{PCa?#8)nz!5TW!x1d)^-ae_!spwE23-853>Z<lP8k%L5oiWR+zyC7>yhfri!8NEoC5M^@Bfg~znvKPW;2p{sxJ*|taq}5lYNOzcu1-scS@5pIt>C3dBy0*(c5bEL<==kBEbUEp@t<P52hLSW^WNiifZ6JVs}jLk3W>{r0o12gQd1cFnGA<AKKll`W8$*z@sw*WLhTZ(i!BAA<4PgFf&PgL_Y&2SJlT5l?ep4flq9P&r&=iq;-|MM2D!k(jipoInudmBg45j(k>D&?jZA#6LhkJ<f<BM?xuuXbfIP}N20aaCbj-H6I~$Qwgz#?^a=))F6|4U>PXjD*PLW4IZCd9^A|+eW#ykY$69#m@WB^E=rqD+=L+<UUp-IZQlW?CO!OCf^*&eTj*x+~$AaA#8M;6?J-B@br=K4As7ncR$uqE?5X%3k9LGUB2jolb*enjWqApPLCqJY<?<Ikd3e#vo9mlrIZ3Eq_xw6Sx!D*0~*w2Awj@g`!qhPCOOxu4O8(*F^h+D_)ATTV0FWk<|3G4ySRWZUdYOJUZM>5R$?}t?JUtxrufJCAXTf-8EFg*2;mW@@)!9J5E`bAk}TjD}+A2;p1Btt5})-Rb6i;*SO5wh#s*3ST^UU<s;s(@eDTloZq#%rCEcV%)&a(2ZIBw&-={ftrFy4fn_1yTXc&bDURA4Dm3wLySAw{oJ*EcHpD;EJGDJ%4ONx;zt{8Rt40vz$RSDRdopO5!~<Kh%91Fd=PE5<PfyyU}z3ZL|I8b=x$wObqydtIfIWn~9Q>f0JG~uxN(A*;Jam3y*2iDlTJxNg(ak8oa818rkb8wdfJidg9jD!HN-#x-}NFkk;292JVSPRL?V-s6WU$fCVb5ouOO@@D*f5vBKm6Aph&@1?lImW|Wb1eW9D3jm4KBQw)|E%EE=JiL*9gV1E!P@oXjsWFfo>JAybK(c4cY7fhy*elUoNdnbjuLVOhWKw6yEU-5EyA5EZVs0TY<XO32E_uO$E)ufYJ6GY}&l0>+;>yBKK)VR{poYdOhVNQ8ZM;-u)aDM}D#N?Q#ewl6QPgZXj)b)3;z)p=8a!`i<zhR;oxlM+iXHlVqA8OQ8p^b$T?frBLwL!l3jhyd5y5P1G&(IhNwG8c}an<$`(zb&cj%Mvn>-Tg?Ht<oPQhcDws<+rWhY<t|NKT6eJaOT-NQu~V%Nw-nMkMsl=kXj3gvZ{k>m-j!Yx+PAriwcP?~N7gN5LYoGRJ=EzM%%`0ZOXPzn@GsQxkheK~uIoW&)0L;`m0_OwkL*Ih4-i6+%F9Ye(pLQP0{qbY`C`T0aHvg%#VLDRVN#j2DxYrdzl(xD+GVXS80+xq4yl3fh_&<v1Vd8rB8amM2`9OhDX33_4qboX8~hf6_1Pusj#iv<IM@?DA3uJ>=rMM^(NLT^t}BJ{nE{eU`yaN%(t=&+&gplH$eGEky!O4i}6J08;ub*aO5fLcKOALM&8GMVw!Qnh{;?I9JFF%coS=kODojZ%8F3t$wxuZNb!gcj5(Uiq|hd5yjqENb4PWG*`xde|gaY0E#E%DIenV0*RS$+jF%PcI*E(Os?md8g8`-n}~ljlb}A7#$dP;u`{iB?bW`$TIH<zI+DsyO(HXHUY;b8Jbc4vqUN7NL60RGMtxD5%=N65L?YKy)vZrErb3_9i7B-lr%+i{h?S}!bQ|17;e`Yjxpc{|c;s$Thhc`&>m2LPVOS2hP*_Zj0xC*LP3xXufKV)Er!IGFFj=_fvSnQ(om$i6>@W^HGav&lyn5JhyJT%OA7?y>8EsQq61n6<(rdDV^UctH`IN9+wx><op5Fe)5Uil(;RGVDcM>Df_^X1*Gn;lasT7+AuzFb&5iAG^Je3nmWG_VE4;m^v=G%))0u_#w$;}PDYDcGv##<0+yg%?C|9<*_RnYg6IZccW=A>R&bQEs)29=N7Dl@wdiYA%CTS!1HAUBl&ObF48>tccD52H|qXUtukf$Xgu_%KICC(tRE2pqGZHDPfKW{D^?$p+1}$~AAEp9GgX-IKOuQ~5pjFq`=Z-$DpiLhb}oCah4mkmjDaf@m0Qm0Hxt_RUE_M9DFk-DuNQ{lwfA>h{)Fcw$T|btF_PJeu6apXTo-L4X8{_m>DSW&(w@=C76No_BqH0{4$rnS}T{=8}Uqby81v9(ESDFymg%4b>HOl=-Xh28tkp&?~b~RsAyTzE)CO5r?6qCN(erHqpXiv+vw$s#j_--2?Hbx+uvwUsvT|%P%~>zNvc>Ii@<;x=DPz3pB5ys2+TTx}NJ(3h0#|(z`2b_;qer#NnESFmuOpy2TTNT8!tG4^VHS=84jrU^Y8fK&_)*VHK67Ma^7Y3<kd&IM2T71_2-l@w7!_yqhbc%gR=C0ef#4Y?y#iVVGZYn@SDK0s)XPzW^x$hqkx@jG0#N05O?A+j)%KqT`bUUm_Aqi_gk<LUe>%^Du0tOGlEM;jFSGul1S=g+z|9U;X|o4y8}}!aG{iIAJ8$*S0&l*p+Yg>lR$p-bczWX7mMUmji%1F;Fm{QGy8y{z7)-?RStC%E=H%4%)=kX;EoK_?aExH|FDKh>4O1gB!x?OYOxnNG+G^O3dn$n4fdAhTGS$-ft&|K4>e#QDHQI0tcr0=!NuV_Yo>fEX|SzD@0qQx_rQCnZJ_4vChDtl{_3{JVzR>t1ZXba&)3&e>W6^nGw)Eu40_$scD-o$@L>VjYL;53C*^FvST%Rq$Go_z$(h^OAbdJUTrMk`uG-w1_}cAdoCG+uPEt9SPL7u{gC%w(&F+bW;0Fwz)MCpQZ;t$?vyrJIgOhQHh@E8P=YK@9~sW=R3n(eIUFDV4)R<Ru0iTWy9kE6G0bgnlI!B$6U*l+gy&J%L+e3p^02BTLW73`MQ<UPTyKcO61JDA_d<!X-T8?V@n|n0Twh<Wxb{cjHg53emV;}r0e~M7fX1e7N2|o3Zy)9%V++#LJ=xy1Jh;T7V!|1PWhqeT+Q7Wrc)TOwXT7BQC7TD@-wYG;7qadv(*&Qh@bZM4MX`;2F=FAX*!Dt{?28Qf2?k2WOpMeaUFpgRm9}2X_$@$3-h|LVJ$ONYpPs=R{GauOJvLzf2gLyn38?rbw6jLed|8uBUY3kJ9j60jMD<fopPWI{f4F0;W3-XULij1MyQ7WMf21pYedO`d5(Aj{Uz1Ey_Y)A6k!R(tY6&s<bD%eZc0Bkpb^Ig#`!>ccPklu;`k>!Sb#h|lEx%<J(;6#ACezylm!=li;L(5?2ep|AB=cqF7&`ar9pZpob)St>?;~Bu_sLNMf3ib0m)it8Heg?2bkb|3%Dyx_VEe@j`o(pen><FGkv$o7iO@tvjwV2Sa7D}{O|IpOpCf2J*K3Hn<zz=qdfIc8CR&LVr~LJ=7O~#~Op={UgcXT*T9WIPS4r2uaMz|yZF$*c%RDo9b-Sn*>JOBTx@Aae?FGq<)EnZayOU`zXI_BLJ!^l6Agb-^GFRs#Q>t?J@rNCkl=QD5TEq9iHzshV?{vZY2qtI4WjTF_92Sg0@T!K>c?w7gi1hulgMrg@z`d2XY(p9H#oCVpYi%U|wUt2im1$tiULOzpMm<ilWbKpTNz7|Ae!}lG;TRDkG6NDqk%i7o->3Roo$3IPbU|1}04E{--MEb-T!bM6+IP88gVk*eD9w}bgV6^^JBe=*Ie3sCkOpzQ*sT~|GOvR`ox|$zm4Q43!?<0CEu0hekPfKj-El$doGRtc(FX(SlCrkm%EvaG`fY;&!ICou$lE@C;Jh{3?F|Lh*=OMFo%q3XG)^Ko1!zUqbixZYc+N~!MZt6MkPqA<6lf2a(xvx{wA?D>Iof#hOD&N$vmWFkE+Bey@D~ICq5~ABtm`ksTcuY4VFp3CVgIqt$<`ayHcQ~93DP-<Q)qSI%M&|0`L{>siwi>-epsUD0>@#h+X`Wx3-?f?IB!T~+7^E!CSOm(d#FTJH=Sp<n|_6Ey7Gd&Fi1O(1qz(~Qe{rZryLruVWY!|Zr5GYNPOq^EY!FQ@paU8(!FBJ4E@g}JC$H4-8sE_7dn-rR>V3to7d5(yLf9dMlz$uYVa&V*O^0#t)j_De3ElH#PhF7^COXeee|={u`U5he<#5Dgx4vH1ZIL^D-{pa`!#Km*9|d=E$?`+|6Bfv7JaP0+cQKD7v|<S)_8vOWgYLMHtP8d%hD^*A~r}l0#^fXjhx3ZbxZ9)P)bHX@4+5`8#|NRxma5bWDZwugS7f*K3N(kG38}d`+;+AW#4lwT^U=RTfVhY_|dvssL=eb$&>H6tJa1~5z}HckT^c&gZ~`P%2+K;QfVDMgVe3-JX7N}OZj$)ib+XZB0)rYWaA~icYmBXHq;7*kfnnx7o6AOiupr#b>q_*g6Ie{WsM|86GmndX>{;ncP4fz4Tl8=qt>cyIh(CWde(&JSJ+_=r9v75BzZVOksTV$YMSA2it>5OLkdmYt~g{`bUO(WVdb|Mv5ts_T1^Jg1t}0|5B78tW$u!qFa7&J^5`PfQ=E$s!zff4&mDUu2Nymk5<plVBC^o`Rz@BK^0qXPCjmWPO`wi2yWC8Ka_YnMf?oi}<64!csp{OtnjW^snHm#pWQ1{+Bv^ej;nbzFwco7ah7jVsguFURg0>l1s95tbTB~=C;_D=8X$hQ;Qc_KjIjEHVAom7<4o{K#?Z}aksHp#!ki4wF80;wa67wauFR_sr2{TO*WcuF>HiHo1<~$ujy}Ou#sAE{<{8fJSdpek6oW~tvebXhHwSy-~h~wm!AL$`mPI-^c%U$CNJf0R5NUv}w3LDAogw6)k0`OKW*dII`885HMH;<YwqP0+zvwSH)Hf9G$y=OIm_n2)9A=fIF4J0V+AW}gc3R#0#A=D@R9tKbnz<s7iBin|@gh4kQ4%q^#EdZaDD?-6|+3I%+;#EXPu&dL4bh3w@s$2(g2!4Tv4Z@amKt&1==ytw9C44Wi8PHj7z~B}eydU(>t~C8I%eb{vi+dmuMZSO3`E_wNsc?(<0&Ov9&DhyZ<M_J7CZqQs;jdBpI=cR5NjRyem@X3D8tL-12+MmtG!u8|YrO{)>?$sPK@@ZWnQPi4_BaC<e9A5`GzWXSqP8yP)*Hl}1^R^*TwCMt>&^6hJ2C*LXTYE6_y%%H@x3<O&|_6^Re9XKtUlXgrVj-z60tGKg0=Syu=*^sIDN*~u(&XX`>rTXju(GX*CrQ6GBuutrbUBF1}FVcektl8ciOvnGxvpkIgzjHzzT&7{q!L!`;Y2@72SmhM)g)s=mAP(*zd}@2UggCG54u3MhpV~4SC2R>kZhFVfu0jAg{NDZmw2BXhv3o7)s{gdIMrC=jl!?9F5;RG9ai<=dgiCEX<sM_k99XM>mF=mC&WIW)1s(%y-H;OYnYFkFrv?)E_fWCg8^($aRpjmO8)|p2Mh_Vp9TAJ^H+^DE-8LceOmkf6C5{U?mo$d^vX1j#u_{{*tD6;A3eD48l){z;RfwB(kk6bImoC&meSXVn#c1N^22et5ZiOM>?&d#DYlk-dRTiU(_sT?~(EdsYl%ss17`F#tP_V=$3SE=iCG~peLF^W}+kCr|?px>Ry<>{$yMff>CG;G9qQ^Fr;U8;<q}vG`P(3gyxb@z*QyXC#r_*yBw!@R>(T5FuR%*6rd|~=_I@#cgDeWg3z3KCSd&cvG++|EpM;c5_#YM*-`i35~CH%8)A~~61;-9?@R*-A^Zs1Ew==hJMaQ;uKIa8_kf^mr#;$(#(`wi3Tv}Y=0ydIOsphudPB!h)WLxxmG<fw0^;$sXqiGpw##}u>w=MPj+u=X*iB!1AL!s6a-z$;xO<gx$b>1}Ohso*w;21>RvMSUM{AE;8meKQ26`qT?4;V6zxHpTpk>$PX`6(2rZK(C;!GfxZ*+zAooP6jo0Fc@qMLsNo7Gt1#Qe7y_ND^fdU!mD#@pyR0Gi%*T#`D@!2rPrVgd^at3CTqQSD$2ad-~DMC25YD^x?bRIg!9Vrf;@aW&n}&KJ)Ow^6#31E`(*nPsUoW$pXme;Kn80CPlIQwi=^JD4vBSyag~Tsm4P1XHj_*uq8E*6Uk>ow=y_snw_hIIf=zxkE&!(?I?ru#NE72zB1lZC&EFmUvu4Vxb;qbBj+~38kHEEJtSemA*>jK*I^cYLrW9hI#Xa#Ip*<!i{+v*Z_HUu2ckcH(a_?7ZR#5FL#xiZUxS2-(=b76-ktF3U1GYz@nf2nB`NI&tc*`gn1;_{dEQjQy><2k&u(PGqx+vBSlj*7rIB(NjCj@p!f}=zg)Un>&*C`R@@%-Ih!QD*n%ZCggG~uBxjsG*Bw>hw3yF;aqpNOMv?j|hTemG>9~NEVJC^Zf}EZiv>K*xC})ltF9+9+ai%Cvb26@W%6c0#Ilwi^c48Jds+pmqL#-c>hGDg?FKJ*rTdU4@9)}jR9_NH?J2{N+%#5vuu(j)2qpCu<J42}~(5|CwDGVM8ssiZ!Ou`+na04gdfaC7L&|@3`7xV>f|7$IFkw_!j2*;TbJZNOWQycHFv)sHQNGJHomn@#dUr_|ur<TfU1>DcD^d1$h59#LJiEIl(w{J!}aK<snptTUue&A?>rfw)fGT_e)Hw2xQtD$vM?-`EAwMBGfhPs@;x5!!wFfubWHS&w^ev2NE<~g|Sg)RH#UBAJi$7k5;1jg96KtK}9dPA_Ua<rdlk~VJb=Q$??2h>JRaV<)cB3tg_4PufMw<{n)JO@|QlKQ1*E2=E;oAEjN`noO%&1QOiP_P)8C(kMCgeN$BUF<nl5qXWYMrSr>>>|qYj7B(Rdo{adU{hkv$d(S>=pL1>*HU*SB_%*=%Q^RV(AZ99$zRhf0kvlcg$(L4IR;ish7{^oACxL_#9@3r;4VAd%dEp+nJAIqoWk;Hz^st=8_i*|F$++@f_@FjC`ead1=&qWYo}<UT9S~onlE~Av9y~)!LMI>TG(M<L4GV0X(AZbm_?z+^AP(K<b;<J@ug|uA+7&F=@mW6lLrL)xZy>Fcc2!VfqX$`Ih2=~gT<>uRzjIGt>@iMx}i}7MG9*|$Q^(7<{4zV^KR$d3=e&^+hx3V!5!z=Dp#3zWp(>R`4sm?RkcppUGoLs<CFl@^^inYM^bK=i5EL3j+}9kY&mte{v~t($GznbK_BzmJu^VKLQoLYCk}TGng?JbaG+OFqTUEfG*JQ{h`$QeAOjqJC8wTp_Q1mQ6Gec{jGT1WI}$@Tp7~ujj6y2t$b!mEMOVqb5vxvkU~JHKRzABUKz}}g_EJ)Gk|PN$*bn*#>&ashVFvAbM~1RWt~sdK&lwb=h>PwZPre)7O}<qKBh)1I8Gne(8Rt-55{__Ns}A3I1kp_OM0KRe2jyk~va5fQwF0*N=5rKXDY!D3@z#fntysK)gMH@wv4o)r@-URon4GW@to#sHz3)|}{W(w~dNG`W1|$OFW+f?1zn!xW9HA)07=1$Dk-<MDw2p15lW(V|M5u$v3}M2)YcTtM>fq1jz;LyyBXceD&p572?nof5>IZdGQ0sAMo_77@Q%W0V_$;|2A8-gJMv(UJF-530L1`iBL>wUu!d;0O0YyJsasuZBHskxVp=jMv2@L`j=J+VME(ayprAJV>w*FgwPcf&!%75Q`Sga~#?%!t{5;S@!mtv3`yOwut<o5!ua;druzuDYSVO1MPG>!scB28o!P)Q}`uBu;nBeg`ytbUg7PlCY<yY~#iDjFI%CTt#JczX4l2kLn}o}KZHMpP$`6e0W$Ro6AF%3Uj=|66+GZzXEjye8x*3l1z3@c+GP_?rJwJlUcc)HToaz?j*M<e2)y#Y$>B!ey#4*2{5K#c_e7+8Lhl3^Z!{rSTIMaCceYS5(1)W?xN!eW2uJF8pK7UZt&ZSl@iGE4j$)wjUd@vS-B_IPlTlFU#C}KJv?82;#?6my2*vO%B?Y02EuKO!|q^hv@=Aj3BBslgj_x^vFcC0W$05&Qn95U)4pa{RjVKTkzxI-KaTDa?YJ#)1)>{3ESl>o#G7G>1Z2cMLOkB)v67P)swn@9NjB!&Bu$#xOA0Xo7TFu(VOASmv%gCkS-_~wuQja&)k^U!ZKf|5obnL{-F3dv#1juy2oE2%a))sfp#?lp3@YvFt5%j##khn^w1|g{M&uf8cthMid0}0m2;7USS4r%8a7u0tL-RNkFUWtvs;STI#eXm!}Qok(a!Msm_2n$rnMzjJ$^pS#dA*aIZ$TBs(YzMgYG@#oy)y=i;8h?Sd0qp)$U2*zj>M8ULGQAu!<PL&T8d)NMKQF6BoUAy66*I5<AHGmm6R+J=S@2_v41LlV&$$*gs42=+Tbku-hkh>2=>!hs$lZ!+)RECFxQbcby;l0K}^Emk@rb-ev?y5S2@cpqs=uB2}^s55>65Tt(}gr_9D7&Y>2bIVXA^nD6<nJUUB|yb@?0p(QF7Did@TV-Wyw#A(iAhuG?x3&jegiBl(;`2C3-kQ4LA@z~>O0g4e<(Gyx9j#my}Z!h|3s6gNz1hVvw8e2xlenK7AA;FML^vIk3!wUFzd6K&h6#%qn{`t=G5f4K;0keotwgIEvnAqMfmfeS5%IFmnQbr4igvN+wvV6s>;0UPmOx=y};05OUALFfT(!#_I!9iwo6Xj@aEGMcUZ8Z7C|G)?lk<(H>G#BSz?kQdP3P=%@oI5OXoJ7mc7w59sF&XC!*#wo@{^@Q4jJaXP4od*A+hS^l9aa6{QBn+eLm;yk!4ta6b8fTokruSI7$QHgbOs<zv`&e5p6pDSw*-D{ugyu|fRCO{ahg-t^;Xrt(r?$WZ>_xT-w1jnv~j+WF^U5pV>!bDi*<vU9oW_EMyX(2PuuMzX40*c*#{qX=&?P@{J$|3-ge0=-oyE1W`K<Y!NtN_RlhWRg;A~;;sC!}NCK_YV@hK9z5F(IR7=SVTG!Pu#-p<whbIONLlG4Y)hP{hA#-RVGiSv^;5m0`k0vB;MrYSV%<9%JTIU!@=COYYa6qsJ_&BkB(lY0s?=|kvW^2}FD&55F!@_h&w^dxl*a50GFqAIA<ZS=sxmio_-Olf5hrjwDnC5TsV0fLyOrX2%1A;LDCVX!Y$GPbt2AVLGdgcmDME9O+hcyx`|5GH7P4W4BORTH=pa>;rpn|}`O?M|jS*}zYeC%PT<PmT0m=2>VB~~Jy#N|z1jzgqtG9mbYcz6TnBC87s%QQoeut8#T055q>#qvT2H~{D2K6S{Ud;6=8$>K`NgF)QW-mRlLMrf3U6<aPjHl{3if%#637hy5wE^|*IkKd9w?iz-!8c|)*k+Z4paLlQ1k<(W);t(7A814u9XMFbxL&!x8En<K2kA_*5Bl;Am))WlIX4(kP-{MRkkVhTt{qkGoer$@iTQZ?sXoQVgB+--;BF7BvP555V8ZRs|O@@r1TxSt|OclzbRE=$i1(BpX-TgE}&3F*ns#T47uT1TH9i?=<QCj5e7nlW`2rxdJyD7qWvp#^$_O+@)`M}A*DRO`ss!aRi7+PIkCYY`PB{do}qO=OuW#?f7zzsGA$`#Q2aGf@8nTl5tqyQ33S3F0+PdvOHS*F;UQ`7>`h?kJDPw4t`{6L3d$|tVi2kafLV7lVgqcg8LxI*Jlg>glHAon#GWuVNtO5@+q7bls}CtPy`paY3WUNQ@#%+g257qnL-I@@usYlE@CCwN~|#Kh_Hn{_7RyOqVNT~u>S{gH8A{xD(T9R@dQi2AnN8SRX0?rM*u`nBsnuz=nsEVuN}<DlVx#1?u?3rG2^#oixc8hrLge-C<VX_Y8%>ZxeIRcHDU%NbgbEd#8Q-D{;X&#?Ek3v8!pR)@`aSq&OyL^3?IVSCwP4Y;?5#ukteUn+6q6)6}wdP`<*q`9U36+03D@MDg1GGr835?pP^24$Wse4vZV%oBW9Zv$m=Z;iXq!xwf~|7+9JVw&56Xd^9M2GB&)uC!3%?h)Z!U}uP=FLmkRA}i3hjTKfPMQ~jI7@|w0bFSQtmG}bk(Gj80!YsBx9CXBJqsZJU)H-`s;X@P%jy4+f!6XXBx)^`m36&*YPBNwo*_GTpjHj`FA(huQQrJZSUWfW$mM3#KBQL}VyZs-=o3gBysp<_+Wpry^ZQ1+O3!?bXz@SCF=(o4v-=wZ|f}{(VP}HhAAy$Yo8Bv2yb0VCA8MGHrOY{hU9S-M$)&sQ*Tk(-|Zb};~npV=1-SenujfGd@PQbM5P(qgOlwiIVBLU(<KjNGI0UjvEw7U=4Dh#pVrnpJ9esR;qwto=^DNA8xQc&hWbi8pQc(TFgn-fxG8%GSKjaQ146;*qB|50>)eKt7E?uAIR(h~6arKb9*9POzUVVwt}_Y)4QkE<))Cb~PoTF<k&Nb!k-tx?+Wqm@pg<6@js^EI4YEul3=a!ufE1KS;)fVikD7#+eZ76yy5!X6m$cO>nMib~R|%UsSBy-)GPF|h)tqN=L`NVLbzofZa~QZjAmN%)ZwEU2$&i}YV3=)<1;8_j-VkwL9kG`jyQQOZR{L5)zXY#;%6mbM#(EHR9VM(Vhj5z*6&8U(ZteiB0`XpR#|xivw$pmIQ8Ng1n7G^>WqzE??bb@g}TXaG%h<hLYq;koOnoF}I<YHa*<hr+c5c()78{wwM}ihx>cLK6-UM-OAZ>^dtbBbMY^w%Ja6Rp$CGm9!<)kk(85yrM-MjkvHzdB|PKINO)&oOl4);Rfk4p!m&otV+VagQ<AvdqYQl3vMb7fZRp}0v1WaV;ITLi3?6Tn$h*brD>lPjBHmh_g8k`*BQ13c=b@HLSZ*aDmIp9{fuR_sNIW1aCVJHQa|glN1-mggm{KuQOOwZKqcYswxS-kJfLZ{TeZdxI<W+^A~04Rd-SW&yq?s8>Ue4P{~3Z|4HtKKGZ>8`0AYVtr$lCi+d*n|)?$AnD&w8lR5Vjny5z{!<^2!|fQNS-Rt{+{u~f*gCAO&ww*q5TWqHnz1ees@m>uR+eEI_kwK>{_8MZu{fdE62l*0~9Jil$Nwjyjz@k9Y&2i<TUu-TY{*sNL!$MR)Vj_RAaYu7&Q($2aa*t5)^%l32tm!N1PM7~hZ!0D&{#8<F;XihsQ?d2{8?myl3p`w`}dhBLGRx#3|-{sA>2oF$@vJQ{0V4Iji-1MrS7>~)^!EZNsR9zw*+P~uoR6qyHP@5pH?!w@1Kq(sFKR3#hrU|V->|EgU#CvV(*e*EaTKft{`GfOi|DdKL(eW6{J()cJMt|fUict<5p8+D6xPELYXcWolFMzz17J%~KbJTzEM`@ua6b}qfo`UjLdi~o<&!rLI!LCJg$5I^#3RFdkal_$(gM8q<jz!kjgsjQU4cJ1(s}gje^EfHEL~fk_v4)^D?^#V2$Gr@1nl(b`R7M?R8lVD3_mAh*^wvpwwd=$+gIQo@k;d2;f)mIk43HBx-%~CuJO?KJeo!-H$%Br}a=~FM*}qR8N8U<-!4$Mp4A`I0Ho$YFyd@OMnp<d2XBk#LD!@l=knREdFSIETWz$g;Fup2^z~1ATp6&k~8|@CwJb;e^<q6&Clxh>bncP{&bM`&I9^L~`j7}h*6&eLgWVC96Z3id9NW2%Nx)A#~(uPo4A)^dyh`|P2?$Hc(KnNpnnBCe$aih|HLEO@rk_%8es{L_LVQN`ZY!TTCwPiq0*TrR54?E3$bDeNp%x<{xm%MXh;6iZV^1r0`w>n(!+TVPtSV*j-2Amv9i(!q)@LB0|?S;YlYiq>;{pH6#Yv~VQdUj8Uu;+~C5hJlJ)fH4`f>~El4Oy*a_(5%g9CB9e!(oRCi|D6^418z;%90oyN#Kw;Z7|F*!<@2*yc~}HDKZOIo^huPs2%94^T7XL`)h9-?zT42cNf(VNty=~8TW{xu52bFg;w_FitU{U2@Ys|3^Qy9=DoK8p8>D|^r5WpUu)aY0VY7St*aCka!{K$sDiRg79#NAS+JlrDBb+&9*@V~>0MjvrViZ|D=b64k{gC(3Zp?+fTLZ93wcPxy~>@(d6O!EghC+KV620s8hRZbP--is7J)JWM186>D0k29nR0gz8HBq=&IhPajWQA2$;km|{UO3z&LvQb-h{A4?kH%P!BwX0OgJ9>@iKhTOEH;FCleQ;=%?S#dMnjprqbJ18zl;d1KWoh2E4y~ib{-nlvBoUe{47Izdi>$ck%D6|4&Lib{g$CMR`0YlqW~(I(TTbbO;G>1o%hARZ1mLNj^~k2&0ti<2i6~BF0=L|5sA!0nv|pUAaE^x}?Md6XyS8j9>oSpiaz00wg6^(Si!}0_<HC1Tses@-;*V1)UL8DzUu2y2PU2=~|@Uti4`u|5qHU-$Kf#t);!iv$M`RAFFT;@_q>eXzo{@DieO*jKuLgVP|V`Co2|b3innQWN;GEO~Aq(3kh5Rp$#%kP8u8-*yw;=={6rWHf@0VFE<%PFoVa34-e-(weSX;#fBKFN@cRRK=i>i%Fv_Y9IXWlUjc@BWWs}kxEgye>V;Hdu)1svd*0TCFI-3S@RHtiIY*|~teMz_h4xQAUex6U;d)&oOZ{GOpnp$(rB^%Sdkng-`kZn)R@>gs_=_v6q?FdL-!s06BWINFQ$ShY>Y`%IslnI<c0s={8hy<_2l-9kyem|&&^tRNxN^9UVOhka)M98d>Yb0T#PfEIP<Fti^mo~QL8;6tY*h?f^z+@;&)!Z|XsrzGoUoKJ-I^%Nm(hxE-%B4<$>Ru*xDr-)$&O{=Ro}CePTly*xl%F9n4|32NhzJ0s<|?L-)cm1*~kJVM?!?c&MWwWG%N5E;feM1igHARmEW`2N~`B9nQ-9aeVCZ&%mjY2i4wIxE{2J=*38ok^&EQ#^@qa4JN=zbcYTkuL&+N9!_y^6?H^r?&#)MeT~{9`32BxPoJvJWuk_{IC5R!(n#wKDDJNI;e@P&yoQ8Vy%7i4&@sWs8ZJ#IylpQ)WsgRu9NvQS^>g9{k>aO!Iab6&$5bZx0tpUPMYb{VvF=OCd36jT`_mBY*!hsr?yaE5-%b1s21U)TRnMW}p8br={!Q_=p;xWN!y=_oJOUy@pdyF=(NO6IRSmR?%CwP;XQhUdC2Wjo2zH$a5<vqc|Qst1x?3k=y|8gm`vRLcSDwFPyo(c&KgAgjr2mr`@nesnOC`)KFCQf<DS7vE6lS3n<VA&vJdt_Fn)BiD-OWw<@EobIT-AIfR423+j*<^TlP$Co4h=&r$H`t?lwH1w}?4Cg?vDS;N9<Z#om!<+_l?}-N2m$g+(@G~(Y#gp7PWKbkEq1B&>GfI^FzVcK%ZQKFiSJjB^aBDCrc#N9yGG6&r?zk^#%Ynv1&)Id1O!e9hl<c1J}lvwD3b}!4(GqWHTTv;S=1T_EgM=+Xz4(trQ3!pxh6up4!45-S0pFpkavb@lu@W4!J%;B&k7A1P@t&nTBiPe#0bh?KYyXrRy3R?rip~wU7UV#SHXobrW;<DnZX+UvZ_#8iPn`%!ID8yC&Y-DBHRRjr8Hvy^P{aZM$3699Zvm9;fX(;?~jf3d7w1X|JX^b+qU-~N>f?yi`C1^DSbQt(zl+Ad(L?!X8{kxLHNeTHx|m<SSKF{J79;y1WI56Hr5NQzKk5`MF))k_^^?HX2Ux;#)l1z4g@?<4(1yW`Y0(WDHJ{m_L=!GAK&DUUumJ`V8Ft>z{Z9~#wKqd)o9*y`mfOlMCL1xN?0XIY&dta4XD8CGjU=*|HsRchZxK&Im!{xdbQOhM$E#p%ZSNGG%4FLiev5&?}T(fA)O~RhxFNKS(XJ-ALzcWWz7&75^qv@sj_F;U%xE#uFoX%GM_RhsZh)(N)qW~>$E%|Co37nw=&};+1?_dt_fi`&OBJMP9n`L`3OvsNKs}|r|ol*Qt$n(_02l}dc+)i?{r#AHys-s8;7Tr7E>C(*2griaX@`pgC(j-njMum$GI`9J}rJ!+jlX04;Fb2hUuN(@p#@(u!(i-KlFH}hzD~nlUDweQaTz!J03hKwDn=<|3jpMH=`zOQlp+ELUEkjtC7*j%M3KhCMGS)OSM&l42V5BIe8RiooGOz!IK~KcrtZ*_h8ym5lgl#rqbC`jL9l|pg(LVM5X`Cw7hb96~|<&bY`;GqMQ-sOqXU;*aMpatOWUbB@HMNlP~}n93Byf!vSF|8cq{A&<}kAunB=ckhw>9{$2fv+V!QB6!C5*@0~k;@=yqY=DZ)P_l=8(zXURtXz?>h+yd{^ULxPlWCsF9v;X~q>1<>Ga|^6GO@Y%vRNwHBg%vWyKHLz$cw&S_8Wi2HV<@EQ4^D(K?g*fP7dO)Henq*sE-YfvTjG<i0g&B{*_?S?bLFu+56$&-d>oUt;lY?d)HP9rg=0m@0kLz+Wcvn$=Id{uqm%L&k%ygx*Nf+jOL+Sxl>@<mvYk<KT(64<qcCHYTnGobef;D$@}*#z#3mQAFO0s(qXTLKuHRd@khjZg$HsPXEdDo8A*$7Kb(s0XKKxUP@HoN<c$O+h(TslCT@=euyMV1!i4hFRFUvPnWLXtI>>~71*0$_-rIOiS@&<LEP0*Io))nMeOGd@NQ&`Q499MKG%|)DkqB<O2I6faNXZzg=0LDX@;DiH}doG<|eymbPa7P;;(853<?3T@<wfL7Co;Ku#AHTmVqW<D6$b#E){KR|xo#3T3=*RS)_+1-Xr>KaS<KU%5EAc@9gCx!5?z=OtbI%KcELH@DiFb5j#S?)j#X?I%@1syM5J*aKT}rfU<D((yWo3$M2J9<bQ1WvQ=<4?fBOdonqJH`n1GadF5VNskK_#9SNq9&rpvJ|fFaHS@e76FF!7xIwGG+T`=%9f+pkF(ghtQ$H1pJo3hUPAgh^o1(_Z8J&yMt+X6cbvqxwF`^P{BWQLW5fZ<JnK3DMKvb#g<N-2h3otYZgWduL(l2VdAx7O3yQHieI&7Q399bMnNoR>tpU(Z1FQ)*q)m(x+D*m$8A6x@C&#d)BrxZ!A5avL^<k$iJg9tr%lI*iLidTG_3i*k$+QsfF@RIro@Ob8syZ--z6j0XmP<<FOG%Y)?*-uSfrb@ZrP0R*w9l_cuqr?%&!uk&%K}qiFM(X$(<}+kx%w|)|oxw;NQ^l7$OG15p@8VZzgi+C&Z)*o=e+K)8eRa*aYO%1s69^KcoZ;8)?rg$sW9N$z>At6dUTPojaeYQPhq1064nfv|o<^Jb<}1cwY#U62FNp6Wm`B7B$x~(z!gJ)|J_S?4D1A@V1`bE1L9ym{gM@XvnVTeC0EuHER3_X`B=Qkg%u=avo7lPv?%ZO;IV=q3b2l-h`|;tuSg#0<Kk!u>o88qES^j7*+Uk)EMN|i#dkN#L}?xiGYR;ujVf2D!96F5zTX};ms~M$d3Uk;OnRT)&X-Pjw`36UGoR>8n1uoN$a!*$vWt0sqWBc7-3<gV7ZuyyObR#9{w|e{1-%6bfA^JRhYAyMQ>xi@-%|m#x=^Ylln~?e4++3goPAO01AD<ii4lfNv6dylEu|QCB*2uo$8v2HLi^bK+s?cpT~K?xIDE{H}g8p3Srk`XA=LenUKhE{?h1=JBBNv>>h(fiouN6?g4Ho!n6rns;B;Jlw|=(yN$5!snc$xIK>8rplN2GXu)kb*QzjW)MG!XKLcM|@4`&M3v@-<`-mo*$XL@!Uc>rr)*=Tv=#?#UT$Vz_$tbxerl~<ZcZ2KUq`?rMQrdDfFEvH6G-ecJX!NydDBJ-~sxzSkixf}1j$XnL(EL%uWzSiR0&xv^Y?nq2;<YJ(3CaRS%v?&hDOh{J(gUig3YlI^oluk2<yw&~$fZOQrU603k1xHgdI2W+Aw+Do3PotGv8gJ}*8Nt&LhHoFJ!&k1XOv!1SrDh6AbD2elR4Y`;t;SXw?Nfc7P|x*H+!{uZy$C+fIvY5CPu?dL=0MDr%I{Ub*@4K0%K44H|Bi09BU4@>SSNFp?lfglcNPa;HY$YlVq-MNFYeW(L$nvhQ4L(H`B+Fy9H67L!s5pY^|@eq7n?2tdC#9DWIocDmi3)cH<#RCtR4;KaUokxybs0g5?8lAweoBft}@r-7MpaULh?B8kZ89sgOrP{qs+hgH<(`nOMpvg1!jsj^|-5H;ub{ZNGm<uEQZ}2RL`|+f343^CkLl!qa~kk{dAikUIs5d5T<P(->5dE6${ZwpP*y^V*vGcMPuJ1@gwm6d5mn>$+fL;BR?tY&CwNaiNV+G~%iF#Zyc<S-Kte2e+44wMbwAc4Q=+&Yub=bShv1##Cg0^ek$T1Egv)<BLY7v}jqJB${D0)s9pF2Wm}9(|abxlkcx;evJngXRgpyNOxFK!|s}Qs=3UdjHfD9Ymy$33z%TmQ=VY?p-9)ot#%Wp7g`<5&6Qb`szPQ@U3RwTDG^s#VECf;?h+$ji-On2(uYvE056!0bLA6CDhFEJ7{9ia8_mr|&#+iv-&COvRPNTWvvIGzBDUP<uqG@vY05$FMfu4lZy6K<6%-IacenRIr*c#R5s#Qmu{!8;O~?ZZ{eVb+_TkhglUaRbT_4uf;svB8RsIIWfbgLLBY<bD+O9~zq5^R7c;6AYe-G|S3w-JgLGVeXfb<>}KLN>hq4B9Aa^xMRqsja}&tupGrt;^$31Gr6FTs&D&?WliPx$?RSW3Db{6tr61{{8%S6taWvT`@*eo{=>cLUOZwyLSpR{xNZ8)+3_IGDeOJMO8wpG-8j#)~{OS{zwBzE8Q65CF0El=vAb<7bMgd+m#`HgsgW_D5kxnbF1L=m8gBOH<wI0K5X7k)I@plQN=I2hxfa<UI14E{vKe3(~~V#<%cnWk0@OwAew37d-tIWT-)gG{<?f{<wvujY^q0mDLw%-kFgUIuDPqhj2E^zwuK=QKuX&In=4A2$~S8zyj{OOl~zVh$p~808DGobgSOwP@JwI%*{20$5R@}Nc2gXlk)-KrC7b+m`7p*Eh-C}V|q|RpKoWOj5W)K0=2INp47p-)-60BMjkpC>yv87SITc`qQ{!*em<JvHf34?ikl;JkBkDSVJ_G(H;^dD#6K=cuR>k|I#;P=*-~-<2-?XJdFY-VEO8>^L`{7GPM(^)ks8Ul8Jskv^InV(p-WL=d{Ja5dYQ*;Y-prCXKe6*(EgN{dPRLXt%ypvH;I75d=MN+iLKPYK1hjAYntKYxB4eOZ#dMoI@HpjdKukPE(}a4&y$^)bjUuE>=sy?<VX~W^$4O;)qXZBl<SY0t5EsD78a9{X`z#>>#WziAy;6GM4A(J*ZT?VB@A^1A)T2{9hsW9uIjAXQ$ejsspUYL@s>NbTb7N{5Bjsp@snOY2*v!`wWTT?KuDdP$o-zbdE%of|DN?t<=7l*FM@vG<2YqyEP?ZJXAbDt{Xq*LwI?hsNj-XftIn=7s{oYTp@ITZY_X}x(F&6uId6OvK*K(Ok@LbPpp4#t_RNv2%3=jff`1%A>A_Wj@~iwhcYR@ntslI?>-|??TziZyn4>HpqC!wQ0os3d@~-VApb?S4R~#JxFA)K~2_6Cha{te&CnUHPyD=nN_n~5jl;HM=ET~dlKRd9Y9XR%z@o5SLZc3k#_sZC%A!zxC{3?@nM9i1pH_jG6)X}!~*C?;s5W}6;t`Myw=3cO=CD)9ws7X2JG_5;cXFWvJxygWj&+e^e^5~4{?nQ)*sxXhatxKGxPIksW6EAA;#}ur(i@d&#Rt!Wh8-qpt>^mP+j4H_-iYwZvF&;%w=uW~dIKZjf46_?!5AlBf4<cq+%{i{z*icsF+PQ*lYTY?(V_W&ZC%Em#G2l}m@oMw|!pPwuUqe@mozGDyw-BGEv8=Q?rQP~K;7wnmOuR;jZmtN}zqVF??2fEv+fMgn2(kl=knlP*P*f{pAqk+mw)=7NS0aK4U13IPB>C(C2P=bA70Q4B8>LM|laV^e_h*Ag9mj@cLwmMDvPE|m#*E5#-1-VY+bOA-C*gD^tPf-gw??MrI?T5KB>?Ia!oS0R97~V7-Mp`W`y(uLN)OhQ7{Y$v=O{mObba3Nq6`l|q-ej*d!d}$AIkI2D$2pH$cq@QqbUSr+1uq8F5A^FkM@LeXv`6?P&Z@Ao{$+><5Khw5wtFHgc8?fu&NZw6X4aGIoyPc89T6yNC*&{HOMYx0P|EWL{fdUWm0%x#7eXHQrFu=?7LkJdl39!9IBik#C-<;B;fawCwH<6$PVnz%Z;xN9aEueM4|+~(;a+T1#)Y|wb&I%PX*t@F9oUe?4eNwe2(JwhjwG;scOKV_66zpY=B4TG|xescW0&@it7)eFs^f?{H74t3-m3*9&mNP)7bh6<`L+-?VG(Yo?ZJYx7&-58*V}`^#lK!N`u+T{v&*n{;pr%GtU?LgU{$teEWmcV=f)M!?vZ{iH>hU_L&dOPRdTwX}`Ogu05;S+ITe7NI`mZAXTkmYxQEi0^gI`4<Lrk(ny@5|1cM`Th${)=CnJ7X_|8*m{p}p6u{Wz(S8F*bDKcIEPO!b|5&0e0ckHk#X-wo+iW-}g6W3?UGdHm6~}!Vq(1T`+`IJFL$1nENf%yB_1$Iferk6Uec(Q-Pj@~CRJbTJ2_CQp82?SH4C`)IogOP?ndhsb%6c0`5NnnA#Pga3QxYF4U#MVBxR<+XO)+*pA)Bh<YQ+z3Q~j;>`fS~gqRh`n`sYHX#pIFNmDuXh!hnKJ`pYml?t9o3^Lab>YcxWt!}H&EXW;aN?4O!g5i*ZCmY$pBmWUe0U(F)4raC}5a3n&LB%m-lXHdh9o<Y4DUBpa1h$mZVrz=F84dEtnsN*|+gphlfL5+$29TGzuo)sFYOb8n;xGwsJ^m6QoK8q<?8dNyoE}KF`meI-{nm~4>t_K=%T3m3cmzthynSxHN+4T$w%W&2ia-t0~KmwTKc9EW~_HL0a#^|)RJA`V@r>}q~qI51RP3bsN*tVvG?iO0!hnj)?*AnTtclMN+rNIj#9QWBiGbd+fr~_Q{fEq#VmF=wdQ+WAY4t<MjsafJ4@&O8*2{+=tn~}{~+s>_?M!8(oEQ0b9jmda15d@W=2Fjo1RlKxnBgmWXAjtFe@n0c`u!O1rMx<UqGj7skuBATb(|)&f`FcuNe>Ir{xPA)-CS;BW3};RMm6Z=XUErQaC_O@uN+?EE=+piEpve9E(LFZ%E%!jIa%IZ}y~d%G5d~1M3Xvh)=S7k9IV>`pOI>|FUf&+5`R7HCTbWO1Q?(sCv$}n@@e*JmC^GZ*vlqA^qS1=O(l^;>zhLh~v<_a6+DWywB5#n;*+K03FPfQD;0P~i+8|?I8#0E4&b(VV+bBkmgTjcF6{hgN-mLFfC>UK4^i_0Qqyn-=F@O<Xibf+_T={{9qn#X@bi5Q}Yp?){M0p6eVojcJ;{iTWBMzoDhYyD96-+U{idK9}D0GU2%hA2kYyq!c9L{}VvcV5|-oyj3!+DuZo8JAHOnpU)lWDc1M`U&2M!5OK2Yr8BCspck6&)oTxSYZ;+{RFp&79x1l7rR|+)A5b1zjQJ+s=>3^5=U}rhi}eLx1p5qjg>{JrfO+Frq1$DlmQ_8y{B{p<|D?J@SK*Uud^q&R*$V3(a8dz%8%562PVMG9kK!5t}CgKYZh(o1PxLO|hq2FlA0A8beI2DAiLscL#b6YP`I*-Z`)tKPNz$xIcZ;9oj&J2H&b6x@J+@OzN}$^a#f`ZX;Q$!_z@Ls4Rr4!&4N{i(tyVu@_a?0w8=1Ymib8c-S?}Emhz5HM;T}+)FpP{HSrJ46}40TZk{E?d<&TNr-}YuLj4ibxeH&tFlyLJry6I=%5i*uTL_R#abfAkWeJ^Y92-{=n_Br4*++mYr-r*iT*K1g~wmWR|M<pSHL<mw)NM-g8@VexXmE|>dlFm+&mbkN=9CrirmZ<OR#Feyie(r)GT@cQ=`a&diFQQS6{&&*lQav{Ll~+gH*#=UJ%1>P-4ZtJFUj@g`$v<R2ZgQIYEXS<wh#zZCkW)eYYLjYLkstW51*W)nFx?@6-@sfJE2KZP$+6`sv2eR$Nv|=-?075UsKOdHi`?lvgfVC8r#OPuC^9BE{aYEY;EO7vUigs)r1P#1Q?TRrWd*XGKriOx+}m7tUh#loYOR6oOz7EXmPfBKyw4XMT)jc6oED??$ym{59i%)CV$9&fAZel+isWMZ4tQy2XtRsn#3D2M22vfW)6BEY9+EOmwP!Sv2q3#)k`eUY;TsbCQjQ4!xh=Mlx35A^I5dbBE3TNO>qBEb_G<okD0_j}n}EbjL%s%mVu2{Ewrhd5lfDAsyqWXC(PIj6s_|gdT$x@)nnGTnWg!dKkmEfHoX0(1$XwVR4VL#I(^xf%_yZi%j%#;!^}M(F?i^1HFWRHlXZqHbi8|9~*=T2?29nFrtEgb9gJPb_wx`uNbO2q#wT8Bmi4f=fGw!Z;GqO%ilFZg|kic<_oDvHE%B(BF$wgdl_J#R{GSMH2|$d>tEXU-*S$UCx&l$IU$9evqQ2bB3kRb0j-m7^fO`yZLD*9-z)%Ixsct0?>%dB5FF(Eb5SBIxY&{Axrq59JP<&CM>;u`nnu+06_Y&<J5iTAJ(w2r!9Sk+5|OALchOxxtF<}pA9;%Yov<eA$adu@Wj!qEvH2D5Qh(qe6b0Z-$~J>tDeLNn{;CF8pN=vWQ^D=URjqPhg+v49GnO25!{hU@Ity}PPH)TvQr(e#LP6a05n{)k(Y&wE;gI)Pg@E3l{1-T)RG>&n#AJllZ`ye9vC^Df8}Qlut&U$u(kkJKkl?s6B^xH>;T#~RURb1n2FQj9?H8a~sce4>F%LMHKY@QBvqyKs)?C{8@LcY9Eq+}TvK*^J7(6>Fh!Kvhf-mqvqd<*9>{}CEbutr#0uwF_$ldFjVp|G(_Sa@e)Nuq2K86%t?6mLgCDr2^t%g@BJc!+5b^$o1*UlDnI}tPu0=2m3b~`(AC_DiI7C-lDb*VXNwi@_4S)2<Vl4L2XK}Ch1oi;uGW}BG^rDD{xJG%nC8_^lkTm%IhC(BvuzFmQCV<*T&&otfI4T_{n5^l^c-9Wnzw-+)rxWd>hMyR$hr4?iAlgKHvZeXCO8P{)RaWD4*b1oex?G>Ndc;&!Y4o&K?7w&%{Uw5BpPI>z2!2#04eJeuvGU(Z2uR^STF3e|U-m@u~b=Q)mMoboO(^po2kL!yp^3<X**572qEG-cGe-JQ}quiA*vNzpDAPtRCA`cI#vy^PVIA=t9GF^qbIJX;9ng?K^uAXm@mK~^`)BqdMeaqe93+314?g_3{fU&?FxIJHRO9>Fz?!hWUCZ7}nJOmxv8J>9LOGBE=(4jfUI@o9{DP&~MvCd7-QBdf$k|8`<5iN%_Nj+QH!Fbf%6;4}0`so{?#yIp1Z6Ur%t>MKfcmwPA6F++3?%*vKWqmPFVNfaoaK>Or-b3C;$nH?U5K$5XW#S>KG{lVZ7$E`gU9-A^$1wnL4Qx9TKhl3&U(>pGN0o|2AZwvXm=Lbd9pQ<(-NYvBEG<E+3V?_+043@q%ffhZq-lDphd`P!0i4fMJN)e%%3|e}geaO1%P^PBx>U!7emImE^5?-y^Do6Z&60C(7MaW@&;{Auf*JfiLg^qFmN6JRd8$`&>c$+i;Rf~(hkT1gvcm_P88B)n`8c<{1cuewEO3m*vP1jBQpsNMTXAMGd@ol<I6NTbl_^m__$a4sCU3i4Ijq5d7eZ18ieS@%lgGEylnittEf^7IiB-H&!-x&TAnHr8qdoFsDj;u*1`L}^B`PqUEyO7iV++|BH~<#pNMyjnwV*4dPIYLaw?nEVHo6cBE7!0X2%Rsm>V?@Ct!}n^=J%C(&{(PBDhL7Rm}2kkyiY;~vCkKnM_si#u5;|>`hDvK<Oo!_^cgXOMimzWEZd|RBodN~&6IE;-k}}-ze9C-_d(Bo5srCN{lruHRi+J@d%Eq9;6x=pJE;gMtY1SzOw<n!(;7$Y)3r`st_rZ4i_sWQ=*s>t7)VRdax_cE0D-OI$aq~Bh#lk;Pkxpqung65L`e@MuLzq=@>gEVh(;D-MdN+}IoKiHb>72ejj}XSPM>rDI}ChY4BuxW4M})D<k(80?J*$4AKT5U4+zQdx5DAI#8@F{)8(o57WhUE`M15&TSR;M*orSEEKYJKErDE7Oj;uaf=k%fcv%*DEvHxTwd~TeHwRZrKDggg9IS19TW0h0x}JT74!sO~ex4e5#j!sVb>DX$Pf23yW>fR7U+ly;%F<OsWnY3($&EaRQEr{<bm2WmZp*x{Tv$dux)J$kmG3;gq)5*IgK~7@vlnGuHikuLS?so6$SS-$xsHly0;qjRv#YYD0&s;e_bX**r*YfAgcSuB5lxg6Pgc+-8`Wl$lkTWLa)@f+iR0!3#%hrb`fLSmJ=th<6%@jhKX2?}J@f!hk2lYYWkPd=`(l}IkkOg-$bV})N5AF=6q@s3Bj^+OJHiRQaAd}TZSVk5o0PNOmvIeH$V{k)qGp5`Eli~~V*@>{4N6=n$ILukE4eYm7=azyry7V7%IH$zl(!1tanrHBG@^%rG+hDRp`-4QpTjVD{h?cc0R&gpq0^_>t>kv!Lbm%I1o}j3?_;(uAf0GG7xVuNdO6R;lB0o0(uR{W=%EbaIouNZy8&@J_vP|FoY^NEJ<RraqE&J|-~}S$Jef5{X(*VWifL?U?inCJryxDB<Eh@bAW95Z(AD~+zj)!h3d5OKngK*<dObb*hCXFittP(~)XYIEBMX`^ufE?*fsX|WgaVGhYxILIHpI81{^bSwK!D3U3BXRprm|~bs8Sx|ZgEdNT_D6xXV7z>W*>H#%;QvfU4z_O3)md*#940u1SJXUdJZvu4J7+4c&ln?_E;K5g-X>}|9c?bx+`aD$yE4pnM8Iv=hUt*&cV0<4*Lh-BPgxkZfVbLD3F`Y`RC!2hr4_)BY)xa%^MFhc4c9BZ})}TL;U1%P~hV?u1&mkeG9l%E0EO`H;<8-Mb?#QBy~udPNoCwrA!n~i0caliJUe{H4;Q}5!kQ17Yjx^*=^XR)?uMafTI}rmAcyFl#k{OhHZ6Svo9GCGn1cX4#Dm8CN@2|H1^nx>Svk5%Ze(PTZJxjEzS~plU>WjX8Jdzsi*pt!_3R_Og73ZrT9Ra8dI++Eha@j@{^WgNH6^#Yxdo1eziQeGwEOhv;RrzU*s}ZjX~rMzh*WOlUnCJ)FSC{47Ufk+&cgwA>M5MgBLzN)>dO2h+UeZ2wYL_JB{qmlA2U|zz<)G9X0;mtOt+-yAa`JjBU#Jxqydp7O+35;?qEY3nh%t@^jfc|CU`!duPCS+R<}CHb;{YY^L2e^oa6J&%f}Cg3S*3*2vt^S{o9PH8{{sdXOD8h)<SImcx!C!8MzA62)HEvkc5jGux}GjEhEv<8a<=_yV#@6Em~_BS#!B0EKE7aR?!<DS1Vg8D*G$tf`FZtO8bV9jeZ|i*<4kUz0NIBp$iJj$*Ub&a{1*_Oh8BSw2=sIAQ{^;kFF5?m6HI6AwRv$4fNrg{d79TENoSE|9;#k(#O6R%f7*R3KE7!>-R#sKfW_K6<0ThH)A<&HI6)DqT@I$6!*7zYsM=`bJU&0oeZ<@HP1-{t~T>`$zKxY_t`I(DDTJvMNLb^GuqSAkR6a+oOPY8TbVH`Yy(eh(E(=O4EauI5d%uVB>qAB)6FDHdGct8!aEv%8A(C^DpJVW=rMAisv-GeJkckM2ia4LP-@20#&N}!o!5)_I2-p6!~NH*`l8z-=Ni}zxB4rKrKerT_f5;1Eb!My|Nfg+HcNxL+*b!u!j;GXRKUlgG!iask?q?bQ-rRiT$`FG8)hMa-bDpbiXc}2A(tNZG<xFI16RCWA4Ygfsa<KglKB~fpAcT3W5eo#{jexRQH3rjFhq$4nzxE`O<UEFv)tC^^-^`VIJ>U*&`L+2jn4R2nn<xmjRJm@i($xcCZ@b)g2VR3B!z|kKAyEtt<`~K)y!Y4%3d|K{KSrLJtmvB!}@be`Uf|NOdr3^V^}L=%W67#=FIW9<osjT`JvT>%C~L21Y~-mTZh74%bDC;;x~#q6s$U|J-Jmw>50h^oL(fbei5h-etpyER5ce(3*Y99U=c;dKoNHqp6ub(-0;wyQ5=dvCSxv)KuCO_W_e)VR<u0U@bHJ3f(Ton<;xUEaV39OoIm0v`<QZBe~cd8acFeO17UML5Z(S_AB(v11wQ$YxJB^tu{-=IOo^Z{o?x2(Ok~=Y5kJsd9Ty1l6nsBD->78E;b_8v6XV$8@HM(hXlT)mbHy8a1wdrAwuBhZ$tS*Tg+u-JTV#m2ygCR2--BWx6>#%uraT-wqIm5Shh)Wz)pf20ne1LZYBaCx@fr$w~E9`Fy0Qts*xLn)lE+7xP`T>j6{V`Y*JtUm2D0FO*o|%wXaVS&~jXvga??%PEQkx9D}_w8yGkfMp4Gb$h#-!i0F%pfgU}MK^ONhiAf#)(9ij&WE;~XvCPOc`Ne~h&QHb_ws00te-ofnv_xK2r3BBex*C|03(`N%Md<d#Yh&vb&a!P!NR_SXZ+&RQB1O@z_RjJ{1;z~z>O65V#2Vt21#q1wvhg|?q}uzM{2j&pP@^3sHj;)_UPucX<2%xwl|CqNL7)tX`8I`LE@NJwSxhukond?5HPGa`iM+6k7GX|**t^aHI+pI%DsM=?-b8S3rS=v-w~KE9Qx32UZL)2IrwhEmZGX3lUx_~eO3!5YokWZR97)|tUfR`j9w+(s8G+Gy^S!ZrAQFK%VOM+jG}$62yAY-psd|kBAPWT|Jtja1p-PnFYpGyPt1$v)p_j7<Z^}NmemTIbcshUd36y~u%lhT2PdtGzAyjl5l92-As^2}^g%>Ww2QjO0r7YEa&<&#1Hx^0EtIIrT|0F=8+IxY-?0-|L+3jtxO=1M7qf~iz>|QJb3a;P(2h%4Zt~1;e-%@JIG}sp$orNpBwsmUnO3(Ca7DBVc=SX}q2Y8gab+V(J*B6>0FXi|@%3rr0&?eO&_u?b;8nEKlg$QtjLY29cYRdOW#b0+VLQ#`Ap@qH$qLe>TFpoZ<!hP<0u3_mdGVg}6_WN73dVL<Dn_>1^b%-SKF$kBAWha||=&qm{&QrH|lisJY<0^XoaPMD)O6MCoPLQr*NjFJ2EALeGr2FH93MK?KPyJVXe~FI6N6%t{#xYd1?xveiQPepw9imBLqW*!7Z}tRfjGL%cq2J_8gVQ*I7&=!y46CuXDkzEava5r^b`dTJ@kG_wPS-#d5DCKwn=y%t?1?+jk|U~lsTYR{Jprcnj%^e;C)(;*0$!|_VL78m>D{WQ%RQa!eHzovBbYYg#G=Y-tAgj}vXc*O!h3gUISo+j@SfJ-)?cysOGqYCqMZPRK8Knoy&Q|yfBd!}rO$l<&dOj_oS-Fj&gKXa=AFhx-QE4ks;5zx06v4BOptPKo+-1QZ>V!lAl8g0SPTI<(BQ!Mk>e<tBtMQ3ooXQ=u(2nYo6x&*+Z6(b7z!>#<~*}w0N|RG^B#}L?>!Ta#=rk0wPBk{LyD5x>_#5c>Eo&1#x@LFAMxS|uwTExEy9#~J1Rao8CH`}$C00rCJj^!nUo^holO%h#ned^lMUs4X>ApQLfIFRVorzRN+o5YfJbw0KfS!cla2kEY^r`4V5}*`C<nehs15>HhBAJ;1=IbWnd}=eO+n0;HrRXJ&N`SGRl``0Je^ny|J>S0qh%V}Vjq_i?$xFWOQWptF(mBIQ0^!~4$7#Bm6uz&3zpH*dc)Ip1p%~RU|-^LJ`7k3<ke}LT8=1jJF^ySmISTifk?y?rVFAspJcF3)Sa`<_=DEURgY}9hJ*@dcaV{_H{JmZea#B*RQ!6{qlk%bjJ^;*e(o{%aTH=i{BVenD@tSm(M8i*1+5AVSp0iCargo&iE%*xjI$&@z!zc7{<U!i=$c-}tR(T-Kf|1UVD0k{5IY*PmitlC^e2F!bsK)oVM?;QR0%>_l&224B5jN29pxb3Z#s{S?_UF8`Vj8%eg5Mto(cioDk~b;reIhH?6JigTR6Q<#s@))OxbASbj>Zup3{ek1pTDLLx07yC=kjaw`k!_$-z6x4AeE0q)k10<x?Xi#b=XT`EY#c!kR8XXPW;dZG5^170oxeCfU5ts{rp}sFdLTF98NR>{YyBDXI#01r{0ZS;Iwv7MZWZst8hSGT$D?(pONbij3S2_^Um9+~&(E${;c^n+n^K1rf;ezVQyQCHhOhASHtc-lfYfg$;F6`7cNyP=VggsJK*c5Gff30v<-wg7(Pt;jU}iUv_c`x>J63Srnb%p}^SJXxmOl=*qcc`EEbmQt1b|3Mx<-v)}}awLa^qIf}Tz7OF@FtokmT;yQv!Yhe6N2{oUA7ZR21WF*^L<mLuo7S>SGFmlR<;U*QGiu<5beXXN%rb+b4sd!wTZFqlqAa)c%RbSm4%^YjK>`&$27t@d<gO+N7B8)DCIHXeuZR`ua>2fxHq@8R>vr;_Lg>o``01hN^uEkyImw0{0kYK43?cErI#;v3HS(3{IuEQm2I^Wys9Ll<1%PTdks6Up#5KU2yB_=o(QfMqf&>KjgAm~R0j3HVIS*$74e1+;w`kE#X6jJEZ13N|u98c0zliAwYHYOPds?hNs_{YtmThxr!tquYg5>iEKwmr)WeI44R952;%t;EhwOvjqf16Qh?grtGXq+C9RT|7%uHMGC_ncY5}VvTM&0}9VhbIlA*YH#-LY<N1reXeiVs?TEzXn5&0G~+>$Bz|l<6Mm||bulJh)|CwHO`4#<_shZ~9sWE=>eLyO^@%u48P<OjAh`53m}&7jr%%9&Ah6Y=aly@%`MizDgHWF>hT#sk6=5cAaQj-)o8p9}O&*w;p|)nJ`Ld=!1%H`hF$W`h#Uc}j+sU5hyZ)A-I>aBOg%8_r<qh?IG;eb{l$_$I9+*JJZ^$T>8xy_WXm(o-q4T?*%8=r;Rz*g~6nd|B4mkc95n$lME>YVnU9_DE1fSM0R&O1#EQjy^k8Uv)jaZ7}dQ_iZQzyVvv3r(i`Y3rjEe3WB*N%aRgZ&HA1S3bL&>!&qT$h<RVyf%`%xEHBL&GVJZ$P9&%;>55_?f>%)Cf2Pkx++fzD_)Wlk-wTy2sjnjMNevNc5|)icJ4&ODVQ~k^wJlbpTbta6F3V6eAXl2<MsN<}fx&*D6^XE#&eom~!X0tE(EX>)o_wU>_ofqybz2X}mjq<-^X*7mD2fv)L*_3}DW6!z#@O?=o-bP2$~?P6xn9_T*$D+mP&RV;DP8&yhCN&&!6mtP3`YD3eT6%5qy_Z5rIeTo`4Jvr#(@CD0k7UC%$H>3>B1p-D8l{d&30b!0>jk2|GUhKkeD*^!)y6@sF{LD@#kBjt>jygD=}@$6_o<q!a&qm31Hs}Y$9TQd^Y3xGmiRH*fR)wc(sZ1@djo0fRMc-R2&hyCQxvTU>lds-)r;1|RBKlyo;lrTAWYy*EEoIB=u-!pV4fd58udDC_Psu3w-<;$}{#hOwovJ#<dBFk;*L0|Bh+jgW2UpEHhBRj+l3$3TiH5`07r%GV_RrEp6y>MS)Agc_Vs|A^R!~NZh1p==M*XF1O9>%NFB-TxZD^6!eJz24v<qpmc8Sx2XxbWaQXSeOuMjt1-WoE#rQQ3;(5!sm07vU_o=+;xr;mpF-Q(+*VD;l#n%`7Vw#5H3z|24<>9_#rKI1mXdFXkc$YLA29J~suj4;E7aC(?oU*2z572Zz0}wZvl;T2n?(of!y3vXGOGY678t2<!4-ea-=tW0_`EX3q3M4-;JV{HYwgQU<k)`pLAtni{Rtd^^#-VrE7zO0&LM87L{l+ZWL{euDTl6F}em+4m#uRoEb_?*=XkPKrZOf98lP9%-ek>%Da-@(*o(*`(N-`Wq=xR0G8vJ54ORC;S~Z+FMi#9DM7YAiyJu+Y^Lk8cd4G(VO^4f|e$2YR)3Dj2Q^{Ji5@T1;e&&pX41SPRF^;vk1`ewfYZJOcgp85cUHyKv3Ogg38C}8A=~~YSaysQ{=NJ-oAkn_xCHWEEPqp7_fwwwPW&FMUF_%;TpPfc6Ko^qL4`emrEuwR9$L>OjS%D4b{vKlism!IoNqAD)S4#_Xnch;4)!g^fXXFZwai%9=$h%RBo}rQJ6{&CMONRm-mBqLziuB8<D+z20cW)S2fxA&FY;+b$4C`_4c+>(L$|hzDGC4wn#{oT9E^+B=AqXa1T<y#UJ)~cIjFP^(~l2X%^NwOG|OyM02+dfs3`gS$b11Ld+C-6pk7t%K)Vw02`0R0Ws2eOA@^OqwQm$&%$E#2?4rTVaao63EzVK-ZzSsjlQ7;BQ)lK>U>Z?TpCvaH@$^nW2<f2Wa9*}H$Crls*R%K<VJQI6BNl9LE0FasLLfYSVz50lF5~@lncz#aVNU(U<sR)GlC|};?K_-dudS%{xTWJ+Qg(OiYt(XzlL^VhE1f3qJ<Pk2A5t<VgOI9-uF%b$nJ_g5TV>;p*e$Po||o`a#4c?LZLMEJ*A3%eC#Q>^DMoC>j4D9GKs_P{T-*|;I9RWH3;VDfG$~Pl=7YfaT}MvlaPq=K^5yQ2>r?JF-T}*yx-pWt>xqxq)+601HWr)>=J{zZq=nhJ04tz*-lxcFy~)`h#4f~kPF-!RW2Hwz(PVv=h5U}*H+zID@zhw$6CK$G&?!7KgAN+_w)lbb!=fYBe(}akWvBI2}^>{qVU!)^R=;h4@$n(ztrIN2ztnv)+Ld5S?BG%u*iTt?5$%J#Sx$IfmG0y#~dD!foeflVoxyM=2?35H)zi*d4q+kTrTY9CI1sl=p;{(0;#M&yiz(A^;5j~5Jbqkitzu%fuqyE&F;8o>#OmHjqBW)zYkVeSjFE&XwRI@%KC>+)al{xEAeXF(hCJ)lFvzUWK@m`7js_bawNVxfIj6pOqM1+iu&x{<d^o|`t-bj+6V-QX+@p0_&l%W+G;OYGM_+tUKf;LUtTTnV5j9W@wQ-RUk>QgpwYD1*LJ`*33WB-Mi?U&<J4(y*|5XllYtkk;L6z5CtJQO6B(=oCJXgM%kV0^&WVv7K>j>T$fr@?@7X;SWZvG8t(GWHJGe3VQ6$R^1*95VyNi#19w}s;?bp$V(I%oh4*v4YM&Au9d%jMFx}Xzb3wDV=_aE>MN+?6UY2t)A3qjs7K}mQvI8%GlVITtSyS&*x7HbRKmuQ3DcL3}(+O!%VlPCWgIc+SRt-J8o2|IT)Kx-OsvsqU|{DS|1p9x8|NFTNdz^BKj<GnC(Lxl3FY2QiAi&;zZDnT78GO56G<5|fr?Gsfp+~45yN??5oJRCsv)ps%ibusB1AcyL3G7~`{;<0dHg6Q}v>f_Ollx8@=-`NXw#Fy?As45fbrEjWSW!u&tHr!z?l&~C_{bEp~3U9ufib?sogJ1%|h7Fy;Gfy$#YTtiCShQ2l&KZrEH*m-psn{-9#kBEB{{1Maz@<>neuJMm`Tq;O-G}#=Uw(PGw&T=dcVoPu(Sy3-Ml+BQ(Ap%#YwXd=OG%v<4FcsO_6Z5>%b5TN<H1(YRPw+AknS{EcB>5^a)9b6Xw;U<z%E(EnSNqZVyjc$ZK7V3U%e6qWA@*5Z_ZGig<ZZkiVH?K+E|rC%``OXQB^*tQKjUr>+*?{6!QXh%|GfFYq?qRr3nd5@FzrGk(U@Bi+im1|A58oJ$%bmK-{|O)4X(;c3Z{gfZ0nx6sy8Zz{&6`sb8Z7UUxHS3}&;(Tj6*ebn1%rU!2D*yCFDa%c)UC4h30BAY5%geitO^N%4LLMZS};d}hjh;3l*2utP^^on$=uza_LtuHjYQO{|?l_@fBv_*n{0m+;cw^s<u3-AAQp9pL@!rHWW%ogh9Dtcpn*1SbJRA-Tp#qk48_IS|ZZf-;``b^M}tvJ6WUUaU;K9FNWF1c@GHPi+7ucHn^w0(dZA(Cv)2{zmVk!!cZ~J@t*EwP|9r>B9%Aj>DKqsd@Td`<jQE6K6bpkP%8X@38@xF=lMlDU|H6(udhyc58;&^qG%#R<0tqGFJfwy{L*sKPbu)$z<`URUFP14yznJm|YQ_@r=(HC0E}J$wok9k<9KJs4WI1FFA@Jo)3!RdzNeNV^Hd}G1}-*t(i(-he>z<)oHM|gU?XZ#*Cfd3!X=ijlxIfa|c*3+d;=4Tp;Q$wglZ*Znq9(^EkxeVXVbNJxwBzS(Q*ZAI?-kK@41Trlf8lHJ+;0hXRTi{!j)c;x6Z}v|UB+%Y2TMtSbNxx!o&gdT}V80k>gqldQ&5Ok>1YK6}!rKUwkl3I0`@#;Sf=q|IPB!QUfPm_pZlevdv0rAt8~i6JvetkNgZJH?bO*Nze|f2y=WNc`|77-z*=7kdv?Q-lvO^`fhi#Zn7^e+*-?==n;Qd3o=F!Gld|G}hca@y&q8YT<_^FeGPJx2=BNk!KY>ukF0IeRZf=Py$9u(pnY+POs7OhS*R-HJ3+3zHT(V7(6`R1T4k-T-Gc${6JNC0>BnO)e>{y7gfzO<_JHA#|vj3>RL_Y>476)HJ)@#T(&lN*B%Y{@R$Ecu`W%-1$JSLobU#ku?Anaz(TiF0Atwo3?TYMDO{fjs8a1+xaqn*<Ki<onYS7{XC^}%3;)^Y9n^7cL&P_s5A&Q2(5%UhR9S>?L7ft`b92C9IY=Aw*by}Ur??J5+kN}0IiPQ9Bm%I}ZQ7KZwKrkIlJ~GV?uLU;c_*sC^&*O^>c*k{jHPa>KWT>nh$6S!kc@Qq!FAOBiRg7giupVHM9o^wwA5At32?Wg2WT4uQuq>xE00<Pyy0k{CzVLCxHOUiiT~Z|Ir;z?a{c+6mZ?IDJLE$()U#)2;8Hwi!l(@Nm`qpkCpOJ}Af0t0!Ko#2AHf5h{zZB5GmDf9Ck?f2CJ-V!ESDh<mPnfwYBwKRoj5yf9KcB^ir!GB^G|w~I{g!kP1D)>c*2PUhu+f`Uw<4bF&Y$B1|wzBTa&ToUPk<C`bixKU*yklc^uu*Aw?^|Dy6(Wf>yKXCqmNcp_VcN)-kY`3ZVvPBhH08!YWPqi0%zAO{mw}wrVIBPI)DM)Co1A&8tW#yubeP8{~@IobK|>63-U$Ha&0QPu1vJ3=#oKVxEl?P=1xc4>NDV_0v0`DO`@T(pHYbyPy9Cu;0(EGr-(PH~-97EsfyL21vyn4ek$|4dp~Llor`0F*D`Qj^|y8QWy`YCGhr3NPnL`J@sw_JsoZsH{lV=>j+u=xXFxCyUsX3d2rfWG{!V}3y&)7pe0HD$JMVF<HN8lYk%epNs8rc4Od^4@@jV$_7cju{^8UU`ga8$c^MTyM}osE=G~xV7=$o32u0@V9lbU7j8=$KjKS|4qweKixIm_f41sOlquF=Krejcdz&z#IM!L}3H1!K|3;d2|<4SmA*)L;ihiEEqKOnJ$C$95zxjphVbF`9gqiXyfzFV{Xwte|>`x1<3V+#_OZ!gA9GZzqyVBg?6A>Bcg94|xOpJZK))i(8f;0vSgo|9_0RDv0b-qmY+L|u(B7hAU%`J*`OY0j*W)@|fdhCCKqZiy~RAz34tjg6bBku)91(>1iswXR2b-RD5PWEZjap#zi$QpgZWItu-dFao~#^vM(sGUm8`OTu`oR7GtFD7P=y9v9c4M*HYQE)wc)h~<J+SU*vv+~6bS9u4+r&6E*bZDq*di1vFrw~p_wIXT*?&o^WbcXY^LLhC%7Y^9OrpwV;XyvJq84p)|c^L(<k%c!ag-?UIUkp(b&cX!22eWO~23rm0R8AWMtU8h{ox~rC&d)s~_wy>)Nqz}4QOLB5{&GyAL>Jm_bg}V)on80V7VEUz>g}E5XLcYH(BZ`jU-V`BzC@0=y`fqk?fJF>Ur-NH^V18tOAOL+K{}-MOlI7Hx1IJ%c1e2$-YMr|0C`V2RC?Fh%I~!%=aD9A?^WbC<YD6~^*P<R!Rqmj^?Xq!aw1}#$aR!w*gJ34Z2vr(Ek2RtAlux7a7pQLY9RGeXMqvXhN+N&2Lt&|9VId{vPZ++j_1M#{j<0e|3(~aIxoc#IF)Fu8;gRHymXcpsdM}VB1?JYA#f}}D|04?auG*-ZCk<2IQaRXycQsOca6Hizb-qR6R`wA6cz4isjM+U<m(Ujoe-HbXVV_}ooJwuRTc}i*xi{#9E0ssQMDpmL-7nHgZ~r|dj?Myx9d$u6-X0V5$^8*z9X?SXP?D(@f6+~Aeh(-(hcXl}1~i-916B!kJEk&bABciUf4?+F5k+pfYDF^dg8X%(fk_&k?G5xjN$pCKJg}!Uc@fxS<P3pRJUa<c+S1!bo+pQ211{v}pwOTi4m|P8?QLh~mbk>>2^+|8In=@O=Q^Jmfvk!QWjWExfgeh@b1FluhDID~H5VmtEm?=|HFp0t>#75Xh=!B$Br-wS?yQ)|M1Uj_wT2X~R}mmZp^`&`Xydu3J1vCbdr(5<J9}k@bR(PsJ$Ft1x-|L0Ax20*$8ZC-l{zW9pK&F!tAKddN`afv$b&(6n(@FdMM5?K8||zm<3%6roC0eQ!H-??ND{>)rwn)UYY#s{L_8ThTw}EX8>6QUUbmulR`|T@9mxK^;XqI?RM2-KAgwui3Ywp4Bp?z*aV1`dLGT8FbySnnZK)Gy-jc8>(QEd2a#s(zF=#%jh?oIh<d6_35<(E~1Z<sSgD0uIBExEx4tZ&&;I`&(?UVUHe=b-B+f!9uFY;a{^vAii_8skcJs5x*i!uH}Q|(mmd7OOLkl;xpk3!`FWhGa60a<XB!cK*&<P5L}P|U)*NaR)NU5q65>1yV~nsX9rA&*XWQ#$Oe)CgRuoI(-=cFg8SLcSN?<NO>bF$5%pD`n`93ZB2gIdbW+LGoxJ!?N~IpQB_GXh`Nt^;fS#!HF#rq+=JkljS@6l<|bbBHPj_CQCdkN#|<~%S>Sg$r&^{O2<vMpdw*76=c=|&)!Hi<vFt&XvN0=>(ZR3-^2LQ=rpVCM#e)<lN54I$SW6<kt*j}oZ%3Y?~Jt--6I=0xmiQt8Dj2Sq7&Q@Gx<;lckf^t#vQCqJ7<mS+Z<h&JzS~}#*Ezp!hbkhdA@5(05@WIOPz1;_CQ_aQ<Ps?MUbuP<9Zwy+Z40>A2llW$fzDNW}{<}3&nK7GAnptKRw%$thZqq1i=XA)Uchb2|rNrJ%an4X8KYpu23;#YYr5;i4K{YIJEWZw&^(+v#|#lFs>AcP21MAFv}j)<8-XPJ^aqvsH(-xlN2{GGm(il&E6@Y8!S@2MsTos%4E+k&V(7+V=o_e{mdH(_HzIOL4`KWDk6K;ZhQ)h&tZ#Bp5(+)aq4O`QyogQc5{kD(V4q%?t5~Ax}q&9_ycaV3WM5E!(inKfl(g19fADNv6JAS#p7D0V<Cv6C{K?fMIIV@kC)?&oVRReaD~91@s1QxS0y&+%$JI6TwM?E7PJyA0jk6RZRVqOt81WY_{mwdW*Vvkkm{;AD>WX!qcVifj$I7jDVf<--^8ul7#Zgy9;u}$N9hnaCBh)T6pwAP=I?A{i4FG{P~q>%ap6TH8*k<L^U6y4!WA9+M*_l^4<Ws<HHCaegQJ-uh*+7?1Nx`a8WxB%+GzqabbJZI^wwFn2<S4t$AKvsE`mu+O48P1QFTe-ZIP<uOfE@gTAOuVF)Y!AX;19Mwu|){{30wY1XBRiP#xPqaUy<5mis?)KMHuexo`4x>5R#Zhy$iMBB7h66rts7f$uq4(iB=vP~*k`t(3>gCt)5h*lDegv^auy*61)xH<)UfW?AplFd|V%5drM)&VGVfNnRJfn%Cs8I#PLaq+0PRSoQ$vQAd=7v?nm-Q;M^s2+z+by*4ER;W+z4=^$J1qS;kCN>51Di$5|oD=2SHV?~}*h<Q%$@AGgdXyEf)?1G-pC8UTxoYShncYIE(MFz}&hCV?7xtIc0ODg6$?aP8|uh`>670WLzkad&SB#}vJ;t&YIPsBoKs;4WlRkQhv?=k4<+XVHBP_h6yk;Dgy+*AacusF_y)+&!#j-rUIsbzj(TFamF{u9W)FRZ#RPL8VNZwTp+O^MYaIC>uLL?#{5T3iD34|hV|oy0=)uixdoMPMAv5T-1_Z4>f(xK>8BaAvepL&R|%{nQLH;>%w;tpK+t3P0eh=RAcv4SSt%;g~a|w2d_6CrCglTl|0}AkIxoDe|G?c}P~D8$uvYDkF|rn`mxQ5+Y7?6&vZpakEPuyEDx>?F)FXe{W@bR@9_YNw3atI01MAa0O9ecd!*=WPU1uW5P1o&p+Mm+##HYI%UtWf~;O{U7Wa<`nSdEDD=Nn%1Ese7;Mj!7;R2o@%mYAD$+K@3eU=GA!`Mb$H;kPf+L(GRtfngj}-HN&-g4#c8K4Ql$vUW&RU#m;@iwYkPtn)j1~tc`{z{O%vtFbHs8Mtq@3nPVQy1`6=wyzLFA`%eTAxmbo&Z*N(!MlC_%>N97=eZ?<HD>2&Zv+Xgc&JY@F;*VY%WyNcPn@(D!QG>Rg${Bv#{O6Lq9yB>S8iHxA^JyX+W?P#QQA;oy26sc{ulSEqK?+edEM!^D7yN!Q=Q{EyPO>~lARzQ3G7;-%Cy-YH7sl23}d7t*V-uJPY=FKyO<B1G7WRxMCMj_#^x2{X6A(R9d86&f_vajhw43q`1P@8rRIf|9QHTd9m~*<q>}pvrYi-c~`m4x+zXhq71cLj$@_-&s2+^L0CNYBqGff<x<l(+h(pcb~aqduoI@@;SoO#>3TyN)QNlarGQTMUz3eGmPyl(wT*u2=q0D0SCAB;&ZI7^&0P7)*9-C)~i=yE>MoT;LBgrNwxcGvR<aHIe=YpBE!)=WoZ8lB<$2dy5%Fi>=!wH^V#p7Jtq>K7_h!3=RuxKR;Mj4%<Q3=Ofg8P7zGe^d61wHq=04RTl}MSBlmz7Es!v{d9W-_^yCguS0xM3qyH3W<k}*pMC-(aN6d$h2yqd)h}C@(uS~wH8LLqcgFAY_Map=xqWe2Z@{r{*bOfzD!SI60kCLo!R7>>mf;J#Xe^#lns$dvfvoSYfa5zbErHgimy=gX;z?1lF)*CN3>Z1eyRj;h*Ek-n??uPyw2?3%Q5s$QP91z80)tKgHcNE|5h{?lHMfecMKRQ$e@Jq*rF;OY;FC{(yY}*4K(a{$!2UR}`0m*PVJQe9!R<E}^HbsXp@b;O>gdR1%a-aPo(TLSPaun2?wQaEO-+|Cm07i~XH7M&M3+pl?OrUc0E0erBkBV%7sj-7-W&Sq`${`97s;>lb^gZ=*GMDlxLNPbxTLhb%6b=4we$8kL|4d%sY9NxdW0C`HF!X5Mp+ojkx<=L_0QT05k_f#GeH<pyl%nR52eMnyHV1(*>}f^WLJ)|WRBfxe&`{*<4<jrI@`hEHE6c$li;k{MhWOco0(E^T5?LMOaa%&<H@+5yb0FYthMiV^`Wl8@?n$%-6TE%57%<wa?86eeT@);mtNyJNmWw~!AYu5H^jK%;^G%J6XeBxfzeK;sX4V|uR|q2%29I;VH(f{aSm)QE34qWP#~n$3OA$R*?3gEdBkJ#EXrtZ`UFH?UR|74cNe>N_hS}OWCQzzZ$GwO4Z7XBINjb+OB8!yxjb`4gn7F#PZa62FF6&h*lHm2qHhuIdAxC*3yK+1NeX%Gip|{X8H^tGuYq~0g4*tSq_kR?96T-HDmWg%Zw9zBvuhXPG&lJmXZ%BeAGk!sUQHTaSalYv1ydcpuJ@!E!WBL7zEBch!6ksya-Zfah34O^1WM-KksrGDkm!b@zLhyYF#k5<`R0(yS*&uJqbuy%3nJhxr=Spp#u>D3AJ6`h0{LbYBp_f*Tp?v@dZ1%>+N{PVWW2>f{1L(4hi^FfG=L{HTn|>F?<RbSIMFTT0oq6!$>5O%paa7TtzUo1;&%AOI|2&I*mOsKzYQq6=#tIKF%nrS9;iSU>bO({So*IYu<fx>JE(kj>pLq}G&i5-(9qkV@oT~xQw6()Nd}hySsL>hpUx6?QMrP#1mBvU(!L&>SWhVV*Qkg;%3&><MWi9GU=jn?U7Z!R<8uSfJA)vhwc1qekkfvbfqIz%oO9~tu275~EmqM__n#VsxXJDr^0aoP-h1u`V!nJ9pf&EcXp~1ojId{d>idxl74SC}m8ECTh4apGoD~1t)2sRreJUvXT#TnkTL-6wQu)rMEFUa1Gj0fF_#kT#p4l9oV>4pqA%iW^JH0yoG@oASS#wa^<Jb#kZnawN_>2~ZU%VX$4`)&$8vMRqd50>mhbgj-xHr!~uIYR{oEoEQuM5Pa(sQO!5DpV-7zG}`ZvZHG*`~Bsb8yhYq_*E>Uh+ZUvc_CCBi}G_(=-3t8(gOY=(s10Ma>l=~-{K^Pg1A`WyzoU5-{oB)7)YWuK%Sz$B$0~XK$M=~bv7+eaT+qr{5wZGTvQ@4qi14TNV{%dx?4ES+~k&uCFmZwQb;IKUf?H96-NVlX_F9C7K=A<4O}@UO0=W5XPkiMQ)R&HqkGoRi6-WIsS@7Ky=()!GjDCEWx?HWU@<)4w=(%CDz~W#8Z8K8{qP>;Ox+36;+3=@EkY@boO`02J1U@Te&qzzPAt8qUyJ-iBSUN6zmsSV^sr;_ZmCH(Vd3&T{O`5_eJPDQjH<CaMfIk<QuQG4G01vatQy0^l$lO>HZ%J^T2GYO!vuZC@I-%b`aLzz#-kga_A*KP%iJFF3wSQdSb$BY5BDy#^32>RgkWt=Qe+h7nd<@w<SkX~KD7)FOn`hL_baI4WCjDTrG(8^TVS<}kbuB`*&3W81ygp1K`ENz3Gyn)TTTAq=Je%5Br_WXWR0k)Rj@{oPrjAuv)n7F4j?p;B`;A_5ZR9CL87_2NE2P)UlI*#a~D*>dTu%S#0WLHDKxnnigtBcWGCH-W=asOlT!(*n=pB4lx5ZfC*)H6nPo6OgLvQ3XkG-PJXo}f8pkeW2`gtPY-CaSa-}jSE6_B+O(Qa}H%i%y)g5YP#8T&Z;vp6lBhFW)KX;{}9X1UbC-QTu%vTs7s?Z9D(!5EX3^tStOxcXe=|#{e2&D3-VrwP@AEfahE}-jPQ%m>e#wN_%#*;#nx6V!}OCEYCmu`q&Y~JWLz;p{3QA~s)ugyncn&-84vF&>gO`pJUaM{{Yo)(*(S&aDB6xLPgs-f29Y?ftq_#M(N4RH~bjic7^*%7c-jR2N-0?f2Yjz$VR`vF?Ws3AB&i8dXxs~XZV3<FlsvsC?lehi`i{ld1WT2Xm_XVi#Vw!8O+2tt`;N-3q3R?6I_xIbK8S>pm00ullb0_mQFM><qTI_RvN)unRBGSP@?RK#Mz$V5p@FuX99Ct|_L!c0(NlIsG~p**1K!?bI8P35wrWqFx576v5NV`(%f(js@1qQK0gz_=jhc`z1BE8a=pQ$#e0_$`@x2*CEQ;Y)wwo%I~L4}YDt9M?wqKjs#Rk&G}u5y|~STAwQgLF^VP%mgRR0gdd=#<H2C5FLXRiRRrgPkB-)reI)CyHMJt@!)tY7?faE6=3j8B+wGTc0hx*h$rG{5em~k*SGQ5q39{@G6_kA02Vma0JzTnvB0d|x2>{djS%h>*s)g`SG;VUQB-BAAbsyP$vkYp1{R?rP`%WoiT!a%gSc*#gxfgx<W6;l*v6c$kO_-;R2j`Of|+8*SN+>&t12A0vhl79a~wD*TMiXX=ELekGkw@p&;D#R%*r2I`tKbG2g75?WwzX^mRWkb_WZqM_qN+wUB0KAOfhh-!^uuEcdQ>$)^3;1S#n3^hMvxrBESI7Uf;;}5(01c=IhMt*7wje?&<rM-t4+_U0p`)a-@V#=G^A<QxY)a5+PCmm2v6aTV*-}M(S_TGh`f!#jz+FdD^)^l<<W^U0hVa3x}eBvRcN)i8P)i(V)64XpnnC%)ZLFO)e(O;y}d@6NlBL0!CYSuq@^{dmMwLT@)C!SS%DO;}}vjNuyXPp?D+*P++4#2VOwsKva~=?`#<|V%X(77j~Wq2qb{KngpX%@=R5?Ml&Urr&J_E;<6&@B9Y-BhKm!qJPt@)o=65pE-2yI>MxllF(jSsKGtQrrH<|`ojf<)KHGA_V+S(<*946;Zv7|*zd6l(9z7m3?c+AK{2{lCG|(Dg{`%<Vo)_=3!)E$A5~%&=5-8`Nrqf%|&?Uh<7{@`WrIZAt%h!WDN<ChDME^~wi3!(<34U!Gxr?apC(=-ihSB`HjFp#N0|(t2K4+c$nAhB{4IH?aDwoqyj*(}JR_cd?rq(6FF{xnHhsv_>V_7Cq!ETh@y=9BdPU4nSz=n2dc%FPR14d9JjvZd;>(i6i5@=+L5Q)I*m}om^ITQQ$1Z>A8Nd@v}>SJwng;ZM<IeY8dY4uY_>ZErkaX1a*AYs8{!P~qTm0(IRLIeq{6)LDyyD-8bE5Yyi8n2duYWylaXGY<_6qyV0KN@2yH+G7Ka!zH%a=CSAyg$T^ncCQOW6UXXD&yPL(R=j6O|FgZE-1-ifnC$LA2-to$pVlmnp|_MK_C!L^(-bF<V9)UiJ8E>Q1B&K2MQFYsnhf|yKL;(_nT^eKReFKkZL~!c~+WPKNaXf{jAmfx$u=1`iR}3LS+_IG~``2hH}UWC^#Gn$Up@QHpw@6X}J!m-fAqkxUPl<Y#I5?i2xX5?75)*SU0@S4Usa%aL9(b(5=ePB(&oY<QTHDMP_SVv&w~qhtFm!Symo%ZJr0hph45X8$>iv4qdASrE#RFhN@XiG&D?Dus{n6qdXDM0}%!7c`zF4vuT<>5U5W%A=1G~UQI;;EgD)p77HZH;Ye144i05u9JMZ!iBjq)!127CLY@a18va1A@gU>88F@7`JWR@9Ea`AYgtx&5@v$WKu2b8)+FW|6&CIPu&)&bO(m8XvpF3q-*42Nu4hLYI4Z8FP`F9q70|n`>A2_azSvSox(WPhD$pdt|{tJ`}7$k|!xr%q;bO;7zcUr@he3i3?8MPb!Z7dt*`u_ppMzM4r^B1WvZ&oZUK!CR<<yBzzQ99;Vm0WAl)Xogu>1MqsuV-hI+{&KBq8eYL8hggj#@NLM2;R#{VO5JzD7|MG-x}q?OK|p7Wi~1o7pf~0>R47LGN&fB$JA_1Q&MHJ&R|W=$6z}h)q~c+g(exYo$NVNO~E&}-?*l?e2u9GxDx>Ajdr%9W6f{6#@6*VROK}ZbEV>$7V6y+7btL>*<($aJy38ui*pdc$yh7HdGgXOk_mu+Q}ipr2J~(X?X-h?taF*JS{QpL)n8T?X-^6NnBqDm5$B>y(rfy|fHGF*s9IWCGIUB{gJPg43V2}wN=3q<c;4nVI*nN;bLW}!&+Mf;^J0fXZI=326${6Z%qF!}DN1#T-SgSi7h?RD9uB#y?(~qzrzrY<W#xx@p{PyjwlO0?oOy)W!T>_VhHkaEoi5Vt;SwWEs9vgmK{ytb^%J4xH2q^c0l##;-&0SzACWTFn$b@#wPdSSSyeJg7#GO(WwW(G+~c8{668fMzZqG5qpqSsY&M4XxntaN8$Vorj0)5c1j5g9n>VrIB-D~Vb?r>XQ8%o7n?8OMpH;@6Yb!wzkDjKQ5KlC7YEIq+$2pGPoxP7=`WQ2`-W=sJ$M&JVO_!CuW@sDe+{@bBt3t|Bq`KC3VTO~Bc|(#bzC!QbvH8FDn!lCTgXEU$5`x~vf^bBc{#aK?6>R!q&`2C*ulSO-&Eevc8Ml6}&9&;7{j-2(aI?_7*W2A3(y(dw<oFfRly$S6I<^f{8y*Xu$Q&pyCR<y8a%X{4LuOh=00CNfV`gvjnW7hMH}}N@xpk5+)Se5Sm1C)sa&-Q4(^AvbAKjQ8<XhA2ZbFi=Uouz#VUP%+jyev6%0O5M>Hr_;!-I9t1Hl|XP{6^&v;#m=)WAWLHq|LzzsM;|IlW5{mmv1s<R+y<k;K3u`;wHbnd!ut)YXOPLn2+s=}H<YuQT+F8E(=mN0NiM$YtJp?9DSg3FW#lO-r&mvvf=YmPxE6wJn{tK>_n%02mUH%_IVmNF>Nnkbxfs56Y<{&AvOj9cg~YYMO~&9ciB8AEK2m@7eP}^zxiVC)4MHsd&n2{>=_nyeKeNb<tYqY$iQZ4YjJ)<9}}%Ppsvgt}>Q&HXK*<!U1(iFNFFF*bLjt0i*M?HSj>dGAEhDEbSreDMzfde1BV=ke6r1bk6H8%12C4Qn3hJh@ajR%Xaj*YBr!Jb9CwsX26>gcg&?EWur+Bvjr`hTW0_FO%GAefXv=;K7?>dN7k3BxH~KwE7UMgT8_pQg&3TJ!qwct)RO7V2OLe+8H`kkgv9RF3gZqPamgPn=E0UceIsJlQb3f_Ya{U%r(punX)g3mAgdyrmnlONwSnJYt;%(s;bxm~|C)i4Nigh_p*?;SYUrySn#VthO^yU@e;V@7n1@!+ALHy~(&$2<Ia4$}z`SW{g^wVc-Q`y|^eLlk@eANWR?PcW;9XN%w8AW+4PG&j2kalkTvNmKYW(L_Y{xCLdqr<~127DttTj_qwNPMtmQO3`0dU^njqU0;U;@_BsoI>7@^ddEN?qck$xx`TE<$<{+zX+2s$0&J6rg%wiVrW>0S$TRTpyPCUTQ|)(h-NG{nSoh(<+h5-b8@?EeT;r7v*KcFatajv1cZt-Oy#*$QV38l3-r(*;7Faj%huE^KNJBfH*0IFK=-SSW?_oQ3AD^@00?+eCh@0wSH%jjl^SG5t(Zr&}nvP0Q1nHR-yykHyU5Oazkj8aw2zTO9pjjq|=g6*$~dn%@r~Y$>Visxk+D1gZ@V;$%-9QqlnF_nz>0+2;1F;J8kA?`e*(X8lZE+{s<O%G*C?@a2DiNv@w9d62qu08+dC1?an0IVG?eQ(m51C-OLjOgt%j_of9`uw?t6CE73y50s>M(zInr^dY>8H2ojXfn*`)DslwAM0Tld$-$4Hsr<kvGMt2?69uQOfk*~I2^lSa)QoK!H*<?W{kUdKP5;fm*cLJ%5raj(X<ElKh4Gn$R-F<#52%4f>H=$xfBtpvtAc+<I9T$Z*1^q)-<8Fu2C)cT5d`O<Y<=VENGBM(t6YBOAKswe`f?ghzjC<v#5M0BG5gUgMQS`TzM6m+RWbo$gf(Uw;1EH^yqSb8_$~)PCz|4A_)c_jYZBrA0&?$(4T|t6qi{arF7N9Dui>QJ|ECWhCZ?nDhhcr2;=56u=e6R+^>-{>+;R?_RA)7VS%2=F}i=i}Tb)e_Y6f3a!yKeAAx@M9fD@@C@x3s4U95#mw$BHtZ<y4>i_3|X;J7`zb+YQJ0sd-{Le-2Z5>N)>rbKYNKkG~#(UGj8b*)<N90WZ?NxnorWBY{H{XzHdG53J8DM0-<giL5I7H7SOqbTu3KLHzD3f3a0uX{+eZIMjFivwLru=kTnG40_&1%ltt?Wu}TTQ8426_gg#}yzWW%s@)T;Xfb*hz#9~pe{kGPp@8RubCVLujIseZ+hk~ZTohnQC`Q(Er$cYq2<}7H+8|oI&6r$gp@r&)J|f;9OaUzwT$ctg-kZD9)NqHI!}7J?_!+$0yRZa~-N(G_U+s1|>U5gH<fvrW;B%SEaE#L(o{j6G{U*9wa0|Up7S-I36uR>CRoZU`H8qrkp8<$UqXf*PBS3#sytO7Ru;AQ}@00L4xuJi*&YY@~w^tq)Gzc4C5-QT++O1rY#&jN!x_V%;Uv90P?<k>bsAJcg-kviWq5XE;%e(dH{1Sl94O-ID*?Xu$IeoZV15^Rua!EKx*0@6ax>ci?bCWbb96ui0xU6U5@WKHN+1xg@yeRE>H~U(A`<Kg9*`ZxsERjkj9VqR~oRD>5+SUmaKq=|7_Cm%>YB$L*pqFCR(2WT=6nL|@WH5k(&t`#XL6DhUF!n@2V1D0>2{s6<hbM3g+#ikpyvetEx<tRNWS6wkZI2ZUXgk!ZovlaMb{X%mfr)G%`bZ}G9y)`)NTB0JMNcqqnGOJPs_&m!G;9Y*90VmB0&Yz_06Zs|sv8sxNC~cT*U3C8I|Q-q{iiGY+(W~&M?S31?3qrb?Dc<<Vg*77dS`lw)+~;;dy-#}EYtq5(dMF($-X%VHn$FKIuOGS)7x451dH3=MT_boNBjj73(LunN4LV~8jW$Q<e<^J)Dz=n+^T*3?PSct3<w3+2VK+nWe}Nn6IfT(9}hQ>6c&8xM)udyMDS&pP*el)(Jc+|;TWRuBQzrobLA)EEj<L2{VPlBAVQ4&@toQzdY?Bxt1n>*@M#-I#YnV0YA=%$poh;OsT&VV({HH{BSl)5F>vc?RmnWnQx^%GdZae6g|k&yjnESzk1jk}-x{4k9}pf)*=u3RKnq6YwcxNF)l0=-pC-Og9Vnc-tX$Th4<6CgzTUpVysGmPW=!7;tP-Z-0-tkE=p5|;_qU%jwbqlhwUgN!z<4B)4rJ#2vGrry@$m|z_=7wU5;lRTMQXx0>60oH5DcMaP*K5gpeuUVFx?w_vsoybjY$ooS*2U_Xo6Xv&fN&sAtLmTc^91#*UvugAwf4pFiSI#24V;dAul1JfjFAfjy#5CBC^0b@KssEN&;)4#iwZuOu6ruvpR=Dm@!@o4?1e%L!M)l)Qp>BEPFVWzvAori~{~F1jrM4%mxGC@t!7->@6GQI|N45=NVf*)Al>b=~OSi>t%<W-%Q4aSRw-OcHIYVCB#L_3&KWdOPlcJxhiNHNj#IPCRX`caxnv8Z~{;j!B(o%K9<@O<A~tz_H`r!kJ0TL`}7!am>YPJ8G?F7|04nS%5@bzM;Eh~3&Sd<7`sefTT9}XaisV#agl^_ylJp1sJUz4y<jUn)o9VX2z4)l=G2yO!U=Yal2QiboEM%dcKOD#(+u4GjQsv0F3zLatBXb*u5ER~Io@=Sy^|F=fv@VY3J<6d2r#!k)qTXI;GtkjNT2sR6Fc&eadlJCgiqx_&+Z$-Ny9g;nm)wl*hulM>9D&U!`|b?L1>m=v|%5dYzU+O<LY0S*&#9_DFCz$^k<a-0O0<Odoj1kMaDtEfAk>2l}(6^L=yy*mfX)vTOD(V#m9~z`pw3cT0Vh4{C*BGs^Y5u0OAgYV4jp=cNNfI0_`*K|Ai<C4*QfFU@gAt(-z=yP{>_fZq0SX6HEN7_q3iZlP^;s)qdB1fv?>+Vc(f~@1@j#nskz&d_=JAZv!AG=60mcP=(hNL>Mi>+l_n8K;iQYMANIOz9YDhQgkM^I4edn5Ill&y1eEkm9L`XsFCwg-U-;tMeuMJikLvW$i1M|3lkVD!y^D^@k#d?0F6<Ip2@Fb%1_KS>?#2n%N83SK*97pp+1PQNj1Nn)px#`zswR#&u`+-DZ$`u$p>x~CPmMF+dtK}C66#fSWfs=sjWa!V}7Y>v?yj!ggsU)486E_QhmwYk7zN@Ve$Fg7i|HtUJUQwAV3b;N=p(p^tX`^QJ=%yn`r1!DvYr*O|hbWu4d36NSnnapzRW_yE4()D&bia+FyN=y`dOZr8yyIii5SsS67{zg(W}|HL8Kn#aWLCQ;`JjE<3TgnrH_DBrpY_;S8F#B%nT%vBSDE&DmWY8-7lL_#dJHGNCj}iDf)fvFlVa5)De?2)m)UJ0R+#B_3zr*xPCnGb@9A*y}AhZsx3X%k!3ajM;9SGm$Y6*Ud!j8VekN-Jdx&g1|*O$4o=Uu5_BQG95XONrEa}cQcj9OHPNf$hsqjOK9)RKzL4N1g2J^nBfn)K>duvTTM<w@;>Kphy>V<qG7gXei)3WyPsTwMPs=<k~%apKH!D9fjs0fK9Y@N8&U|trt0Z^+MmZh$d%A>f4Nukv>(H?4<Shi<|8}`kOC6D0}G`N#wR6EQ)W)v$*1{C4faf_99c<0PVzj3JQ>{;avHuyH=>`n4@6#=?hYxRzwDVk3V_`_ocjAFr^|@j*XW{w!UMXhoOpyj0d7JREnoow2+!tVN8SWE9vr&neDKWFD3d|m<v3Sy*u09g@@a9@BMY-4rvNpbHhragCnIcr(1JZnqq;5)@LCWUF}G9rcqGz3wqN5Wk5QcfX>WmD;guyokq+jf2;SAFkPbtatMAGws+9gpC?4<6NdinFt$b}P6tnjhmrD{MO>?myyvYL&CZ?usvkJ)3()Er2@n-SyNR@ei_BTqoc3+b0B})|zuY>O6!&+i9Xz674@mZ;{+<02*Mi^{Dt+AxeX=vF4l2GLs*r1|>DE+7hkQ5A!q9;qbSMWeXq;g?(U1S$CK#;7H<1b~BCkx0=KASm3{hNdCSVC)H|Ev(eqZ=&eK^1f-Uoe=}0%kxUr9A(5w>W#HopgLZ>1F56e!6LHPr)M978W(j$`^n}ngjBm7<=CF`nlMLU&lnn4Bp=bFgl$9<UtBNd=UM}Qj?|l{fI#<3~ZmlMKew+9dPRWVY*L9p%H(AoYQ?vDmdIo8AN$37T-9y2QUgvG-~HI@aA|zILhrj?p?;vdCvtzi(;Ax*}v(Rp;YA%$<TK$5-UbZ>%%EBlN#CPD5OFEKlLbi#YZX=jG+j8wDgxYm4riVGY^z(y8@WU{)WMeGd&a>+BGH_$<RxYP*!iXo?6YQ1$N67l75bjs0Yl8t@Ir23jf}uq9$z;yq*(^yc=~qjiNqflvB$ejEhI_)=3c7#@OG3iEp1Hf-VDXnusrL!{6bSoE22H1>+?L{<8Lhbav&M-isTas%U3%`Lj9UDlakb*<ZOOp8g*hSM4+>gr~U}cCUYO)AnH1G|aW|somO@KE2^2v3}BLl*14~!BV-vC`U?mLzpODsfrwjc{t9uMb5q!+>@$qPY#aBZ<Zvi5%`e<c(TzMPx|GeyWqaMsO)+AWae;f8IZdk6b13=SmtZS{GoZ`dvr;3T;}QDz@(?@ya(3>ze!D-9i@>iP^@;5L&Jl>-xqtR8nhh}ZMlbkKCk1x-vrDL6t_f3PXD#YxiE3_t`AXo#f>ltcq&&MoQILqfA9TfgCIf98ZIn%45>zH$t#a_tg>T3u*+uMo4p>Ds<QOP7pNcD1D6na>roQ&Klo4L0Xc?bd}l7cg$r-y>_W^@neZ=8(YYm4kD|z%8hf+v8j?6S4V+0Lvn;hTf!fRoL32dl)5!Cz*`h?TSb|CAc!u*;cq;ig-w&?vbmK5&$Cfj7f6DknV)Moj4Sc7e@q%fL8|#@!%b)Pk+QnSQyEB!8wX@GAOcRh%Ot?=`C%6B#Uasl-K5OTPsWrAr75%EEa(*M{1s}$YCXk#rtb;!%V2&FN{Eib3dP+v>O+u<Mjp4Rr)+UsT*J0FP0OpAl{xtKyX#{ho%f}xwW7cFwo0huWzbAZrfwBw^MfUCkkEc9#B7q;Y*BEkMs?gNx)%oJgN<20ZPOF~qV?+0Y)gZhDE4loyAj04@wx^&<4_3*@$Qim<NpYe7#<kAw_fz@yvB)nM-1%e8lj<Ym!94ZypI5^%k8nCs-a$2pvn;nl7b!>jt-371Hu_p&(y7Ol&322_TI(mT{2`x@#tj$hd3&m}D^Xv8AnBkVnJ7x+rXgEoY+x~>O1meI53QzfXU`lRszpREKSwd71G`RJk6B$KYcmy#QunZGnzRXYdfMlFL9A&asqs~Gb7^1Or~Aa)9mdd_VBlkhqg9!D=S4OIp)|<Nl0W!BUC08-HODv<zLfaUYA4VL)vVOX=oZ~VTgXrl;XSbO(m<D@F5%Aab>3XHb(p1w*i#mufBBQc+cwZBSAubw(~12S5P~cLpN2#X@qzEqxJZr{LeaEkY|cCm>=eZ#=(yUhrIvDj4S*hM9wj<TC0y~rF+R8K0@;#ABEaOZ1ZPJH15)8%0QQFi!G;$tBS&&bkBG8zJpl#!Vx`9wS6flf_^k(4;CddI0Seb`{)p@5@Wpj&;Bno|N3NTH%5^LC7T&{_p}!yre%5I!a9dTdM@42erAZzeR*0S)>++evN70FhzCSh7w^n9T242gGy>nKPuE;i~SEhFBEqrEDiF|uZTuC9?QfoEdyqR*QC<0!wqr*%S8yp-(?0%2AhB{(~ML&9;#<|puM`k=cgATwB5-&AwP*V-Hn-nKTlR)9})RaxGj0+<W=af5ZEwkwygqC=<z_zqYgg-REjZKjFtLzD(hi8;J>fR>}&pN`*T)h4vtja}%0JfDH!r(+E7D^vz{?I!2ax-40)Li(e$;AY}%Yy~7);-wzg~6utIuoWB!3k*hHDaB-;bfmM+>lHDO+Iw#Hee@Dt4lL~66n{ynp`&B4g|dJ&PpnmHSJ|9B_sM*&7I9aTI}Mb3;<OZQ|MGsuOCC^<ZKZ(MVG|?1TZp;=!;BvOmm!rP>bx)V^*+^xtpV?srFS}fu_wu39tMfz+!m7iS?n_7mAD?^p@NcDPX5=tNV$tRJ!y2<}Fuozf9!|R9N8jW0!=4DkMbM6)63{vCDEHs^G7Yolv#Zs#$CaWC{1e!Jtg$NPE_TAHtm#5CU7;Vx&PL(*~Fy3Q?R^b_;B1^W=m<+79{z)-%G;D%)-WR@!s$Y^ByhImGUckW%L2B3utG$(&YAa+(-L7fgv;mzJ30*l$!}2K1M=7jL$o>Mf5|&3_6a<XI1xbsgIcZ<6CR*RLgwxxd9hybP=c>5i-lhNC&sU8O;~lhDlB$_)HO%I_dc@7*n%<ijO`B+*iH>AAl+!`fcBGirqGK6KPqpLW#c7vz7bK_<CsMawvk5#MeYNxPoFA^?kts5)){+-FWBE~%9x;~j)_ZVq5P-zF}IrCB650%Sf8ghbQ90O>3%6+3A-isL>PfPfyg@MM-=Kf(7W3(^N{&HRaedMzf-c_QMwW~APov2t27V~KbC1v^9EypuNj?su?mIAk!d(Zv44%xTN`jAVe5u^u9s1OeJf3czUx^u6z})&ygMpze5m@IuGMyUJX6$sou@Voa!3-oiy`_Av@&<5HDSrdnAO5T*D#DP|aAc8p64@tM&YBnC%JZJ&-%J+H`qE&}u}a<HI-2eeT_h^cozl9!0Ulho6^mfU5pF}f(v?LifWGK3!bttb>n4}=?N=-X4y=$T`pyjHe625Jo6?q)HdXx#za;-%7vSxC?Z^3SRVY@5viVStn(-aw`*;s>QC2x*}gk7!EafrT6*C4kN1Y7_aKI?_#Z!Um|=S7%S~5;V64WbFh}Qq0L43qgudxx{fzXI&z04Tpew#JSufr)n!V)!XY8Zuar<5HHrfr$E^loWkZ^3s_lKamdoCbGakx&|E`%A6!B#h5X|e7IEilRZwc8%RR{`m8Dg`2-a9fNu(^RKfjud=qYv_K0lrxXj_N$QNZ68uxS2T4o9OD9OW&C%ch_z@85;=Gh@jrq!JPadsAu29HQv-RD~{~1fD(~GHz((`sS$QPN{Br3|xp{Cdc|{u(}>Ty(H0Zxzgb_`j7CapY{W0$(_-N7-g1AI!DyUDN0JJeaB=iYaUy!c`qyiQox$w3e4j*_6-Dh=|H+PeY5LD=1L*Nv$y}#0~AaeD!51R0oN<pfQG12L?j124=)#6i3DgrIHrm_qpW>cKYCwRH#Ij*qwX`EOA%cJg_i%A>1`aL6Zj&CYINQ3N;m&Da3^CciD^9U@1gs3<utS!S*w0E=|2YvxJZm^Xu`{kXR6GYOJwIP)$kL8N=7FG&3HK0$W<VuJ}HnanN{vUi73IoN(wTNo=1gECD|1t1ok-N=m0TXPL7s0;iN|MxBgOy`J)@)p(8&`vgBf&L$;Hp!>lxmt0-zUa#q2!Os3*yp>nf9fRScIeES5YrvJoevR^DxAU?&9{A5^*>QhfL6_m@lsre{S_q!o&I<mU0_*f$tL!ztgp>A2>ZXx8$)g#94O<XqIGq+|;&<2X>zhz{o`~dVcc7Nv+nx%&VG35-eK4+8S;pT^gAOx_A4ogV^vK<6)C|Ve2P^u`MaiW~`+;zHsx8bI(8KupDjjcIYSRoeC6yL>07Ym~YC^DXue;vIpr5>qII?7oD4lYS8C*smBB&yD#rTLWl+n{!gnZ70eC^=Vfplso1g&H1N7c10RAw5+k)DmwY$q>l2xUxgliu{<xAt0I=42*BE3+-oFv}(1f0R<cXLMk}yVh?{p1ffGwWNv3lAGM1NMOY|v+p&M}*i6=b=Ny7z()jRj@(?}~re~3+QcQV8Q9Q6cyZ^!rTJF^R;(%(6eFF-i<U8|%hQqLzN`<PE(f4+++UfKRE{K`Z-kHkGqlN&wHLen)Llmj%PAQ*U!cVE%PTbu8Wv0k-i_PIYnP@fKR+<)bPyx(CdKnS4V!T%Q8Lec(2<SWPxMZw6g#4!!W7GaawWyk#aOWSUVY;v`XE0(6E3syoGpxqqNim~7tPjNh9)O2Yqs6uAWr(ftX6-m>K*uGlxvLPV?OTGdSvZknr}Qc>@)T>1BiT<!2(h)e#xnK+8dZPJyVO_rF1oTEo1C*et}9jM4T$P6x;}{a>_9|*pc<oBh4Is}X8Ope1NhP*8$p+8!&Z|ECNlCZ-hgA&!G2AO7o&AaC{iWpElIwfFu<10?8gUcb+JE9vk797sox(UiQ<CE+)q%9z?HomxG(1j0|4)XT^+7+FW6U`Adpos1Vaj#;ohm4S~6?M(U$hnG@YH@MsL<<6piHqW>(*ZE;CB|M#>n?|HnhsE@MlYfVz_e^7FCH>PXEjMOt5i08U7j<0I#-GESx#nF{(}8ho(<XQ73QU-2bi&`-zuYuuv2yu`Ux0}b1Xy>K7`U_4k?h)MKi{Qn^m^xLn#yGf7vp{UZwpn#~i&9E<GqdDC1r+|~G7M@5=%0R&+DEjD&IU1u4AmEWA8a`C#oCqBX45y;n4j8NWUymk$#vXrS2}|wC<9IgwJ5N8BJ=v9-E2_Y~9p@dk-d<W$n;b*O(j+)^*(L{}uVQKfAa>^!1q_5OK959;Qc8MQfmpBqRlxqZPo@UE2!7Z8POUj{_d*kBl~P$~&UZn_+_KbJPC0Z$xmL(LJG$SZ2}J;1$~DU3XrxPZXW#|_X1vZGewmbHWW)>MV7E9s$FY$QD5GWQQ6^t`|HlUr=I{R=6!irPodO~R2LUvpJnWN5DApx_;knSfj@4kw2M%4)>*v*UE3gQ8Jk_TP=wQ;s$C4{$QWm6ka4r{Uw8<diiP=Bg1{-I~riUGo)T#9%63p-&gwp(Rp7f6M>>}V)rvZY4oXM~I2m}Orm%)GcQna5Odtbs{JTkXmY4I|lq5K}da*8em$j&WaQsP$~E@ruEDH5vYo1rP1##NMK%x}@9QcZ(6Ku!CRHg#R;pv%b(jNTDC?YUWU;9Dxx8IL6KsOChsUz1IW5c}3!(Vf!#ADU@Dd>^XRD4j9<LoARL=s1_QoacGI$9Bhm)`&nIT;27t2{KHA&jZj0CTWr63xFC5rA*wUMoYJ)mO}PR957eu^TJgVB-TUdm}6(8O@pXai?V5sl;RjS@=CjB&|;NcP=V_%M!`v}smJTQ(9VgJ((9d)VhygY305&c4$AwW(eIW$43_c3U!pWO_tkk@-FBGXv=argUE!gYKZ)6ZL*nE2^x&y*7hjU6kZ`rifCGL+_l$$_SzD4rT}7Ob|1w@!S=3X>J_gmV*ZRLoBIlnP={FKx{K&W?;5H-*rbCIZ3e15ik}6OwbBr>3Cf`B6QJDP=;-$-k@eo`7RO%s=c#5B+trVx$&BddV1`ZH3Q=RBk$|EgyfGL`P((OYOA{J07CR44Z1H}ZoU*=;qjh?UYD0%?zptIYxttUlNno#s-z?pF?fU79}ASRIeArDL7uI}%YhtGsvj@FX~>p@lr2!(*XZK_e5h>|ob#b1GP3%$Z!Kl0nW4^!bwr!8J+FMw<)XNC@3%b#r(m*B%Wrk#6}zIJ$xN983FbS)e||L!`pP08{Lv6B*0{dZ8Fse~CJ?6hj~Sf$j(fGgFl%hYpW_=NXBTO{)fYipmFt(yG>*NmVm5RPl2v(A8qCUIT@Z*gvmhaF*c#mr%++GX}LTm@SzZjn-&OdK140sA71aK0OZi4KViNgI?7Efdc+RD7r?%kF0pEEM1wfU%w_9;gI)tn=*JH{uNiL3+xR=Q9R=K`i!5j8FC_K!y31_P`7~U&zCq!dBiK?ce76qZfc2xn`H7sz*C$OzdCHy0BdWIBs~*<t8TS+;DLWB|6r}yHH*!)Y*vpTbov(ap3|=@qR2ceQ7OZ&f|+KVPH=m;Zvm7pN1lTm|wdxeQrL#i0bigJDRe<@+5cG&s_rxid9VDU=RUBHL(ouo*a@RjLSzecGkdnesOcRyg-pqIPqnzJ(_4aXJx0xp;0$*vEPW-?anX9M5o)62_BNrRS=C7U7`WOomoG0H7AQdWD`2(@7e*+>%iub*<fG#qkqj124%EeEcua)@XRdjYOTaROyA~e$D}OnGvH-djx)}x;WG4}DMcgQZf9|fUE0D9t=9XbhpJDC7m>M74Ru*5qI~f}NX%0kj|^w~Q+A9Qm%%lN+M$=TVYfiASb|kbPE+>b)K`%3v&%bZfvp|>A4psNXZlrL3EVU3r3OW1m)?1icR)J5jr$dq?fy7`HVtk-8Hf1o2#_G@x>$#hZaaRlujYnYP<rf5BgNLXk+B3&OXj7|(VCcbAxI;PCedaFw1_+M>1&|$iNqpGiYPu&AY{qfxf69j;#bC|i6{5y&3047?kE+_Ld|m+0sA&N7=B#@-S0!4{V?1XmQy<<e*>tq&O|!O%+xt;XGPrc4gyzrqFsAiFsxPk-ft+KevkmGv{4EDAls|A5eet%wm<jD$6KF}@A~mx|7Mj<y%SY`4UtE3<pMB~p$iTJ?z6nNPK&7U=pZ?qbY{E&)bGAd@6b%RpCi^ES0jqw*KPD8NSN@3nP7jp)*TxhXLsIVg&@e)%47`)k;>7JaA9rVxF)O)+fCt(ET}oeAV%GYBHPf>`%EmwII{4@DD2G-AFn$c!OquGi?v+yYX}{*&+-h|Bi2EUZLR{d5Z~K2;Sxf7pVVi(l~2UzwB|13O->m;FngP`nqDHB5Qv2<tEgW{9QZX_b`M_@xQ*x=b<{Bud@Ri)5JzvpcE6XlFxp?AAnb7wMkc!K!78dy#os@^{1`RQXr~XX?5hj}-h6p|J;StF$JZzf;%lZH!nf?5%o{<x=EN!ChHrDo5be(J)s~VcgwkTI0E7_X_oq5odQ5x5zWv2=p>cLF*1|*VjU+hFl3)zcdJK66P^l>n$dn4QSwpeAkU>^|$l`N_O9q3K3aQ2)zi-xX2U;<LesW3-=4Amkm3c~k#E1c$oN%_=yZ6Yd&@x(C&qW|Ps`uSXgC)%DGH*F@2UPQB8){81M>9#4KJ5qN8P5KhmKiP$e2`}0sDlHFH^*LYZV(APys%3ES7+F&&xR)Ed_USC$=;?spwZ#K>3TZ!rjhE6gc!hVeC!>7Fr!LIZlfAHxy34=WX0`2HXQuD*nO)dK~4B!CP)jJjCrPoyRAcnP8LtTg&CnY<RU&fw6}&(2Ly0ySM(U(QmB>aRBdzfTsn1<Qp-CU$8^sY7SiU9gc3za*nc1#r1=D5NLeX|VvxqG2k!`Bz&547`m59dgvSrN!7d&PhVRZ`$D^LD9eDcv<}BR3Ly3RoLisgX@#6V1>-<yG&tZ>BK=(gQ(@18*k=RAvDbbW`4&`n8T)u>|<H)_jbm6_UiS~aQ0dG}^pjPOAxp{F$YaA57jMiZCGfXp@fInlT)?fX8AbFSJVia*8OX@Yd#q65H`8<1n!kjVPw~njth<g7Sio68PMq;Z5KiUY$3Gi<efTX|A&+~|fDXZMrz>c~ermcw`s>_)!ZQ2XjI}g(rQ&_yd8u<kBt2V5&g!~%eQJ;fmRuKvbJVT`gl9D8(D-VHKX1;v{(MDqCOdRVKxz}vo2GmLmvE+kV9i-W|5Eo#C^}qAnvk)$my?l(x)0}>JcI7O}=ZoEpqd|ubAoy+CqU~?sBrAbQ31vC1C1h*(|0$8PKzCzv#;CcM!O-*w%36c6keS7WC72|}>S6<{I^V<1GGJMCxYW^C>2V_e+!t^xUok;Kw~`U!9g9q`pUxeu`kH18bB!`fV}IM1*b4qI1+Fv{h}f6js`wIBEM&3B0M=ZTC~+R-K88vv`}9hq2vIoojsab^SSCI;ECt8?G=b_b(1ufK@BC>fGRLrJgoAu(kDDnRvXEGg0-d)IkD75Mq>U_d^Exej=2$*IcHJ2XPWPn|MReGVM=`mJsroN85o;R7CDH7Lrk*Fr#&38=$f4lV?nd!|9Kg%pIJAyPR#|9yNV%vRZnN%_bjuGpL<o(B;u$WP(fQ=-k=k=!SHT}NXp7R_xlG`@8$p4fXqxXJlle0IBWp*6kxq0;d8Fk`5J8!a1~xzJU1^Dif-ApDd*%uFJQ;LL|D4)3cs-_)toT9qLsT`I$1$48GZ>U&#m8J6;`HlLJwVRc9oN8lDSQvxeZ#fWwb2Cj9<Y18iinv4RpGk5z!)diJQx1*5wG;@ZGe&M?Nvwr+j2u^C3Y$n_q?bGA!yF~Y+%1w5eLLvME1inR=SmEoCY=gblklvLlFM&ikX?sGT358&VVfKfr**Fj9-Uc?y49nKWqpkXE~?>hZ88<=yeKx>7f3=15?uL+;X5ZFaSVcXdW)=!J|*xb?i8nvc1#YBlR{6i00uDxc2-Mk~Ni4G@&YlY<DW7Z`58>e8VaX&To0MBdmlK@MkH4+|LwR=m`Pd=eh;(Z6G^HpJs1Sr01kC%LLFHem^BKuVBF%H>sQ;GaY=?6z!`oiHQk-ai=`{y^IXSoN}zCu$*Mgu=qd`K@bw%l;+5enZ??+*Wwasbn{|U?LcXh!kckiwZN=};xQqOxQ8N`z-N=z?mRAcrP*(o$U}{IZs2FO^<RyF{8<^7U8Tj}L}aTjHwvz1RzS@Mf|H160c?`-0pO8uDfZ@ys~zq{kvxAR?!N3{GB-{j>+XOINniRyK8m2ez`mS7i(LD{#lgYC(Z$pKH;mVpl(rer-pXNA4%<v;v(K2XFe!S`WIVB@2oZ$*QDp~V&1xFFYz!N;cZHtjR57d3oHg6BKSUxtD&FzVZCpI!8HVNM`3n;|e36>j(lZT&Qr|(S=dKFYX~+49L)fm}Q$!gNOZ(q5RC(@%E#4y%&Co7#vVx)T!tQpt|5IanLVYgRhTk?WU|^$t5~OJQPIL?7q;B3@`N54d@)7nKrp$hq!5i5FNI|qqWEG~W2eDl-g;{b=m@0MVPfdYvLz*b8i%EV+I6hRh{Y>9C;PS5xY8H2GnOF_Sr-^*0VuJxJZL7RO?sT0FW>Z&MMHLWo=#}uN!CFcFdzllc#9r@-o?vo}51Z`OQCC0Cckf5lCImio-gn)UoUXS&$jZdm*q}-cU)9Wa#3Hq)i9)T^r&uw=Oh`a`A}L#e=54U;AZ4CTtx=aw=@yZK9uc1sp%S{h%(4PnbFg};^&gTJR`xoyYG-hJi;s5{@Wn_>u4JAWq8C^Jpv+USTYzyu>PoiFQgIr)PyuP+^*uyDn{9-o5n%6|sD*YR$Hz;2qqR(INrYh3Hii3cLYuJUtMG#%KFxy`f&#xg-Ik0lrXf3{p4slQ$H5{Bj!hfnImy#~P~=UotV(Fz1fBPe!<NMhd9^oVLtn~P0!cjlPhxxlU4#>*JUnc{Q43NaWJ6|B9ZR&5@@GSGi6RXrZTe6i<Guafof2m5yEjC#oF=kZMEYF3knRhbKjjOpQ-GugVDK`(=;fzhI#~Lt^@0N|hB&8fw~Xo<XVFN8hW-{0PZsIkDJ;>eHl)KCf97&W-$5Qs0Pp3y=**YJkCDiQ86;aOg`<{V3r1i3DOEjAjtC*?cwjF!FlyAAW5rv|8(${+rCd_RhpFd2410Ohoe-C#@j^!W-i;(fuGA)o6%Zz$<2uo>CS)hTiF~y}&(%o4L1dyTm#;)-?H{?)c&uuSq~(mqy-Ql9!wCX5Cb}F&td5{jgADB<>Do(Jyf5E_ZMeYRoSzjWA{(Q_<RX@}A@@76m62v3t<X0PNAJ6wJEo$3fg}%(s*O~EWgi5NHS%y^YA2S+Ntn3&%+E#cl}NCqv7mEW#9>g3N}9CKAB9j+O2PpZDb-33Y)cjfRoQ47EFzkk-)(&)xRKQ%sI$*!81JFDj$i)?E_r3Md&hR!z4nku&x=xh^88tMs)X~EaLOo0mqN{dTP<Y1U^6X1=+KfY*t8qm=S<8h!}zFMv!+lhq4_cL!YDUsV%SkR6eysUG7@75jMqpucxq8+q11PNwFQ=^snAI$l{^meAPt7$76{g6KWSZgtf38jD1v7q?TeVe!#f+uDH77b(~JgMfYZk&0&S>xOor5HY)tBrwyXSOAtJswLs}2{fYNEO5w-EyN-n*M>Fq{-do4x3^3sAjc=ZIF7lLQ#WihY#Se|}xLU)e;^=2*?Z2<3uij)wb93Buy<@*g+uZ5r5^cHqX&92p6@Hrq65yx5iF%A&X5)pF@iKdpH4MgPC2M{%>(#^|>p}3Wf6GIP!Tyl^|&4Y9Nuz_a4+lU2$4}QVu%WW_^9ra*QstQ(8j!!mq2+ipE6qs8l&G(V;oJuoXri3CMbXD3|t3l!6J??E7<knPel06AC)?Ucp52?WS*ix)5h$0|{9DWcRkEwFbirs<Czz{*!z))!|v8NP*KYsh}o6=woZ8TtXvK)KzMdI5PnD`$yf%`it8Tjx!(|ZuW;b_A1#eQ2_!CWk|F~tW$T7Pw*XWWYF9|}T40%wfPUdU`mo-SjqEbF#-c#11{l^<D@qDFK(Ug%X=3XsB;VWQys57vS3y;55c&j$WbHDWEO61IcMr|#0{EvPH!l<OLwpqIP?k@Omh4AekiDMdv(d3PtaA50ATHa*1k??V~^pBcQc>-fy_?rBvwiXYU93N3H98?+qd!<(GVEZhDC*x*a{wLn>iQyQnbHWCI`HFVf;Vq%>0bY9y}R13%o=}l6Mc|@{WP|0Nf)R<b^Eua}=2(*~xA8|O2DNopD#{z0hBBe@y1?N*4FjA~AQ2Q`y8z}}Toh^<Mj$Duc@a~5_nuo=#?Z$k;w6FIs4`3huEZ3Urq;et4E)@z*N%3H{kl~TYg|Il*X5<zt?~Klugkno79>}(h2^eNtDFKvse=Rn^g+}NqkI5Gynu0=;JVAhe1SVBQXfCGan`Uekhp~xzm1Z-}>ql&Kq5w+Cu^nY>T0!-1)3*xGoxz2dxY&=;Cxyjuawqeubk$?<@$RkbF!`;<Vsnu8`Rl0Css&cVcbURR5+%CJC>wU}L{DQC2I|Ar<4K{a1s_n1)muUy?y!}eEG-?@90yS@^2Ys>)c0EO2p%$Bi-}loZV6!4fGB)W4EqoBCQyuQsy2CubA&{jLo?o<DB16@#^F#_k;2o`$xP#C7c#za9%~>s%RbG-6IL1G?zx3#|McqC>-CW1w7nvD()OmZ!evk=QX?MU=cNhPSj6QtQisa<|4(<~m)n7WF!<tluK51?{1pVKg2hG;BmJ#E3T!k|G;{T@!C9NN4svZi^C&|}d>OGOFN#aVe{7IDm^NPTDgSY!pOMO~-aHW2+@E$oK}~iyOp8=Z&?nwf!+6rr-`fB>X`c!=ZgW!ZBTPFOp%qxHPDRx_DOphmP^M)`iJtrDsTrFKecpD(s-isX@Mb3n5<xk3Efz(<?YgLQ<#h=~oj0XJuZhSAj{s}#FXV<}$)ea2zyab`6^T2F{v4wMU<Xu!_)KsXDzh9tMfu0RkkE>13{4holhU|M(h-L%y0k{!AUu6wo#Deve|-L92tn=RV~Mpl<Cb)(4WhZFm5cGNf`11|N%3k>etI%*lOi{s)t}nXl}3lg>9pEVSkKB{A13PdH*l1q0$FJ!ibNP&Ma@}AD=%nX1jAEE1O++mZrXL9Y0l-4>n`d{+*G)&`|!|QyN$*bVNaBcbi3e`ZnY(Vu-JUmhAUMPV;7xx1>)z9cs8a)U(Jtu_!@Qrv$5bwFfMcjghLCFKG)$-(jnn{v23kX6wW*~=oP4{dB2(sg?)DL&ucyoQuXm-H9<V%<2a<x-~Q{<2y8&B1b8z-2^qt~_No4B#-T9ae>c>2GE~3>Cb6mXcSGFm#xgRyuJQf4-0m=h_*h9K_SGnIdhv1piV6j!;et~ev~Yzo+Pl$l#c2T_b6d_MulJp&jb(-*m<(~m2F1nt6Y=%?;zT01asEU(s@iA=Q;Dgk=+AANYzk_@hjo!HI+#v{Z*559e5qNW3xP1?mpb$Q5Oo(>XxK~lW(}~<bHLl~ggmFwyEUm$A&S4Yj%A-G-_*WHUsA&dMAoV)45AGJDu|qeT3cDFL6!g11wo=kC|Av50)Fg}!lgD_8$hNTz8c|1yRCBRYH!RwR+fi2&r@NeV>FYbzXqbvVl(9t20D+^KGiq2<=Q2s%mrc^(t%d_!Y9m^;U2g(5b;n!E91v1-Jgje(yl<jj2vMPp-DLW<!g<>PH44><Ch$J8j(V_X$XRe5_{hmpQ8YL@C)Zk`|;5lXPtaF1bZ(pA+Znuen?o}!3iK0u6?R#@Wx8d45(Vy-bWfC$;lErp-UeJQ|!4YtwFpuYF8ZN5tI(K^A3F%Ul%zIt%gC`*4Vg19AR(jhiK+8h)glafSKw}Xai6`v-y{mw8&Bk<djm7#(9>sm`MR-#)EO;Y=eJ?LzlLpwD-FpvX_4BmrZbJlYcEb1pow_gC5$8nQ0mY{f;OakojbY(4_j~`3^zGQ5_ycjDf!M2I3%<K*J^*x+bYsH`%pucE8~CJ*etYW`mHZK4YgyYa})rGSs3pW=GV#LX6_^&}v+bC%1ZDqS$wya9kuHFV{2(gKsAy>vjNaFx44$EBm#L&}ARYrhMa}cZEr{ZY(8fwROgG#?rFbuHs;P!dIsW>>Nt4FRks8x&22ack%*+p_q<sx;M6e8M>v3@c?G$aW>*^$<V0mEsS*S=wYQk>mfyUFJ62V$MY(YvzG)PHE%Loe+B_}&}%xVbEgp@+^Ru_Bkt=|5HLlhkNyM|h{@Z)LzziGj*hpH+g}jm#nV&S`P~?)iSgyu@X9RpCB#M(Q$HxIi(^i2zFl@lfeSFVv8qg+q(R-IORm$_!<3l>tjo=4xi!jDj>DX(XeeOR%QFxc`)K;8>%boGh-(zOeZbK|eSDe0N@kYE-rA{l0}fBM?`fHpzQ?C`S5<!svE}-+R9sWPQ{0)OMGhz%Tp;K!Ni8DAua~l2z?Acmiz+q_B16(1fN72%cor-%W=&cmZywojk)KRiwp8J;$o4jAStMmxjHxPO<oeKTCiTWAQ7!f>u9mA>9;d!XUIXy0WPTgv2^5H}EDh}dB6<}V!zUw$7>>q{i&ThdX?g<^Gb^kh2(T}Lg*d__cOYF_cs)k21)&uUVaj><;!Y2SB@r%%K7qCsX2S!BlA0*ZMx|axSXO8-E9{pAFy4|fR0GE^HOK)h0G=a+31?~M*FVi8LN)>C6v^e`n0+<U$ZqeQTsfveu+FDrh$t(KYc+EknJTvk6Ip%}PzBXUzv^3_uz#l2CK~I&waXl+>;!D}J1H>X^2xFp5=&e*=aZ|ns9`=8CF7Wl&$ElLI3k=@n?5W}GgH2^IEddl1^n?bszV~^LUmc|1EGLMo0{rFZJ1fL;7U)^M*S*-DY0MQuA;W5_>D(e#{mNN($)9NSOdKS@3%?*sv6)p2w2E!Gf70Zdb&-s*(zGsjp(|&^{UJ!zOD|8zbF%Q5DD^ZZ7VQfxP4y50fuuB`UJB^X$j8DT#xQtZfLTjPjHx~S!8U5Q~-To2?`Lz)2$^6I<#Jh53<h@u%NXZvyw8TpvoMGz)y@)$oK;fi53u*q-jA@Hzk=Un{@4FU&cIVlvjxI#CCJ2!=t;0&W0jrNJHtrU(Hcc{#J@@fn{RCn!hqb4RiH;KTToiXgA|E(8zlJj<DtIVGNpSEnsq$tI2URJ2@6Td~{`rpWZrx2!V{+Uss;n=-q)13RzTorsQmdqBha``fj~p>0XQutTP5%j{jxGUhu8lL>JT`G8`{8w&x>%t?d}iK0twLSkL|Z6`z0#dEnya4o2~9rAO8EZC7cu14s-}SMYGNy<)!c^6)_j`s-mML*BtHk<Q_c;E04Ibw`-45$#B9shXg#mL>gU$_LtW%hs$V7}6qIsHbYPhIX7y^0Zl3p`$5a>0z~hDP+7fxmgqW#ADY(gnd?n3Bd`2I2c`aAWW9fdV^h@1iVNA8gEb&HZYOW0YE{cB2y_#gCgQ<7W;CoSzZUAHv-?hnx>``wD;aJc`7MoN-3peOk1frjQl}C6Qu$!0TKZn0ld22-tLh~-K`CIH?mkH=_SY&bk5JRl{7gOQU9tcRt&jWdeQH{V+&L5z8t|QxtAccKne2yTbJ8P`8JLa`XE`JM^B0*%+>`31Ox<Rb<iMbG8PO62ZrNO0`3rq3e!<T<H&FrV;3F_hJ)jxVK_uK+E>sDuT3L88V$5G0!%cEl?14CRGN;>hXB_aNV6!K4-K?PDo`3=kSH1wRDZtz)NMa2ltE!&L>&*L+Ki6lFsQtv*N?B89X-E79u?hp5l*VH#ea6;Q8vKC^VkK*gF~4d4&O*AKPCHY^`5%<d|e@bi#*PTM0S%|J9-N_+DVy;xgK)D#hVx&lS$b1-DDY<nG8(jU#zX9zdf|bCT!bNaCftHoh5nax5X`=(HG;>CG5-2a6v=A%q7h+^!#?Z@4p;ZkJW_#=^0}xuM+Us@NzGhu5<dBP*`YrO9h|0ZS8)38}IYoy8iwpJCxJ*-dgvd1b261!e6etAoIQ_j4A<wK5KE^n4Ry0$}ZJC`BjjUsp@OX_a(?}-@}~vZF9zqoeW)LKi0+$gyBJkKAIA@{B>fSY-6}jZ)+mXO#95{Lv%!-M-AMUUU!H5b8qd3xtMWYOezolhW49ZV8OP@n0dI+^=$nEf1)f~fS;DI{K~mjTDbrA@$dS-K7pPK)zOzRRkJzB?LmDHuVYxAJAhr*MjJCV*;NzQ=DPJmmnJebmlhmDy375rGeUm~Y5e)-eRed6UXp%#4px<OebJe@3fz|Tzpcr#!vg0$`=85ai!dGfG6<g!*i=uSPq)SZW!s+h)6}z>bO^ajO(S(`s<B#YaB=^Zih7efMNwQuyiRwsS@^fFdTO1t>B?bjR&NubzmZ#A)w`eL$2u2Ezp#3)*>W#$D|+5df62Pf^L>#M3edAtMrLs~r%-ZGJ4LzeiF+SzL`6!Pc=~GMi`Nqpe;nr7$89{!nZvN%=XuzwZZNk|ah__^#vsKshiSUOPEH!qwc44KOz&-^j;4$!^QrqlQ{-B2KiJ>@`5s$aU!%wS;Di1DoI881kFJl$D^xpSjW<s@C}xv1&t3*~sGcwr3LWl*!$UMl6ZgA&cr4YM@4efvv|WWT<9p9npZ>qU&2|06_ZcDWVo{d{IZh=rB#mkYC}cpi5daV%5fmaRG$C3<aoU9n28_Z%gaSbz)@l{s4wM!n5Y$#B(^!x&;Xnl@FcBk0R)s(S5FH#7D@tS_10*9FJk|z+5RGIQS(gk1t&s|X1#1IcE+#-ZGBTlMP(WFkA=!j1v=JpxNP)(J1(I_NWiWW4;6O(P2IauOCT~X-l%OkroG8jNbrfMo>y|COkG9?Kh<Y$?<#CpHD{-B$xy!S=`>Xw)Tm0yr`shjfwj*`x?-wpR|EDHL-JkvFTl}4Q+Gt;^x~ul~ZhV|Q&E9pG-QCpWqC1H)*VWa(s$EUaIqd%J*y*E_H-|iYw_J#RXpNF1oD&(`Ir;y=&?pW71lC=6;qC*1Bz5l(XS+N1@MVb5keA|6T8oyBF(0MXuei)yjzO#h*Gjso5p*O2VE_~m4T=Qfa6A?g&T6PVTRq^U&O31-5I5L+bna;=ssV&~`fNqYXvpMwE<wMGp*P5PcTo|{6YEj$08UpSS6`1yMfg8t!Z@B;&1~^3YiX;+8KCRJh@fpqyjQTiCwD$8)+Y)S9L!b=Jo=962_i_}C?~N)yO>vkKT~XQb8q*K9dNgx!F?zD8sJy!4bFU@R=<=~iK(XCd&E&XVkVPQ>Ya2?T{TOj^lYyvGfMv(C1F}mM#CSVO0e+O$FS*6ZqpZhT7_3eLM{>XHEQ~=DYmUV*aKMCedBMLRR(II$<w-Yt>d?7r=v*Ms~=Z0NH)ENvWj(-+8Vtj`j2f0NdX-9dLi`NpLn|aa=mgSFOhJ|E7Zv|wQmKUh4hA}tmR%hLsJ{6WoSH%<>8?@pX{)p7I9Y@oe2XM$f*Dum7s}RaLCZ=b!dDFFywD0&#*V7G6>zLavN6t+GvO5(`AziR}I{b#1=lFHNDcYVpG{(pxZ3X?{5ipkJv!e)WfG~`2@U*j|f{#%KNT<B{+u9KuAV~f(76h^-A~P_4UeSv+MKZgmfR?DfiVmy?&{_7n9!y5R8ugE^D=IrN_yswSKqhShw8F*nBY+i?z%u$+ov3xm<5upIsi>iKpdICHZ++wX#$Vqz%iFcP)kN1Q;xT^U1J;1d6uFaU!eOb^G!8-fjijh9ku)qSQeL$UyPDDYIl<VhQL_zWi+dWcz@pmm3!{KUO?#HHVJJwW>m*6v4{^vx{|<k?ZT(sDF=v@mUs~i#51X-dD-B>1_Y}V%TBeVK|9^A_D{v$ebGFE?;(Enu2OvN#{T-TtzVi=bv!l)`lc-SfIeh!UWR^=JpeWCtx$sUCG&bagqguTdEeP6`Uc&7r+pOdjrUJj$&N%ZrhKJlJ>nUufynif!f@uf!hL*ExZ@8GV7$<Wv&SZWCsmtwf+eawBxGHt;?_Fe%i`E<2!~0hz;M4&wAx$Xe_(7uiEUNa6r7N&!1iUW4(bsKyp4MP(LMtc)G%>Ia1)6{l)zoCm<Dicy}H<V#iQX<=UjO(>8_by_Y^UpaRBdav_}fYvvl$&wX%=XZk<G7@gsv%xM8Enqcdg#_UMAIDlkoL%O|~sPP_Z_%3#fYwQwen7t<nI2LQd%<RzAzqoc5>W1;|TKcceuV|%2od_Ge`Zd#p5Q}grby^<Ds1+ug7X%5HW(1Y`QfWx_OhCanos#mhD5PMA?pE1<RmihHOO7}djts)<c7G+lX&T6N*L^c(vsm77`yv`kYs6`h9%G3lrF#L+m!FC*dvO=TtX!gy%1<~}agMD_rO)}v2y4`QmOhvI4dk8<u)<=O?iTEjglOD!0XsM&pW~h%(-jhNXNtLLa3X;YdL!65tu#wOqFFb&toj_)QJg-%fx-?+TorVrjh%(XM_CX!SQ7ZaZe<Wht7h~cI1Ut@DsQuPBFz!oBKz@>!h)Y)Uy+DSVDo}qEwVsT(Bij(f6Nv8861VUR;}q>I5Xk>Spl9zY34#*fB|z&G%N!6=sgXkW<`U`P>3k(q+CDBR33ibNla?S6{jx(Q33Vs9xWJyMY~uY`LzY08~<O>RR0=R_7`(`C)?!$qs1z8)Vwt9X1o{w$%By96zN(FU)Oh=pLK!`MgI~@fo9*t*d-J504WkKFT^YZAwN`+ZbOBeH+Yq7Rs(}RLP!R1GDIUteplc{E~U|uA31bmy%Rvh6lK*aM`?eJVWW-t_2nMv*4o7om*%$kp64XGCa}`Fs3`D{(B1s9BUcRc#Voa@^;s$$`r(?(-%<WG_r34?jx+S8UDR$?Jq~KuTHH_A;z<|w%JQh`T_<arfZ6;C+*Hkb4FoA!$qmRB(FToFOzGffJ1JCe!b|olv91ngQpb4=bZXqMquEba_om8BB{BeH^~)1hOf{<&a>DVW1{=5MGm(v^P4<O}*&G4rWFeEmGeE%1j<(r}3^I@=#o>{@{Gf<U(#2ef$M`OGOfU?G#YMuE6ZKMymKCi^chI$tlxD$x{;76wKq5G--D4ABuKWGFt9#mGgW3AfltTHN+7(U2nZ{_F6E}(ee{KZL`X){~+wt43ME!xSkMLnG)^T1~jFKMIP$n=QY!G5Jm-xZE3<1~WEz<n-)<$t<_=04r3k%GC!ZXsqBo;TO-w*acPN|N`JQ~xifI#k@qGbE8ZRxvNn<Wig&jNs5<d>5Id)h@=L)MTWD7W=UN+8ULY#Z6k4PBrn4;>jIR1F;A)~7`>()N5Pdl4RWa;vtGA%1aTQ{g#4*HO-MVBn?TxW|*&)P8I8Chk+|CAa{#H)@Hy*_aCnZ03-;d41h?^&0>SHSKdrs!R$r3tkABUJD&pi!JY`F0v^ZAwsu5=TlUrwi;Aou)VDX65F_K^qkGVUE>UF@VF4Xq;Ewp>k6oe{vqBV2)h7hV0a+K!wS;yT5rxOH}A=!pI!ssRD1Lrt%i(n+nG5$pz5J3Ew?J&dw@a_n0V3R4foof)Wy<xCr`=xGu*`ZZ(pk?uB<;W-QIRTFn)|%=Bp7IPnK}={qjj^V`fS22|c69*l)eC;Iz`orx&*5+j+-vXrk{!xC+`GPb#Tk-Cc9#bs4ijw3Dk_YeNDl4wxs}W|`Z}Bla^(&fb+n1I6_9WU90}9+uB4INn=`vxCh@3;sxmpk*xIN0?>Z7PqPLB65b$HhK9Wrw{(D?Z<J^^W*H@*UyCU$%DzY@lU#c<z1De7YGT4p%<sDpuRX+-ckk=kjvdoX+(n=T=rmOfRbFO-z^Qk|9%x`iJ-MBnh9N6Pb?Z7(lHb3{2IT!3?6~+IhtpWI}fpVY+slwqEtxRj;Z%aDX6c+i?=c%{%oAyv#il#XJa9#uq#3_G1ObqFO#hd5rtbOD?|hoY-}y`H#p_wk(uBn7!_v&cvx0QhuXya@7}Bw^}Y6-`lZ?!`N4u;u~J^XIs-51^p|ln;pthk!3QPQixrT?sJ;*Wscfk3X$(&%IqJ^y$#i*DZ%kBb<2T^p5sX2_Sj;wXWmdJfZ{<Zl5?v|!{EwPJs@ySeAgpU*azzje51s$K>XReIwaSxENfb%-V2(%$HDzgEJDFVyInVcH5Rh-igX2L}HiWn1iVIL2JA-eIAM&5x3XNcHsV3S~GdvB=b*YMj=X3w6xVrs93MJ*lfyx0SlHK=c69R;bpkdU4TcGom(fsGSbOg0+l3a3FV{jSQk~<EEdmf1+vtC0c6)~3zqmdk`@5y&;cD3NvsVH`{eLA5T=A*wR*7f?+ZC%vNHQ<Ew3#GH9$sWXb=#!IB)ERoS>XN<|5g8l8NLs$~q#pd@Q~?a&(v&un*{HY7@IUeuc&4YNTCGJEQ8&F^PUTb9lH1yBnU{(95`CpeWcNwoPh;!TAXu^_0mPK%VN~a!w?8z<0+l&4F!_gx`(I*XdL#=IQdVSz<>$sjT~mleDD1WwgffH?mLv37HbI9D+R*GuRmcLEwi^|Om$rgzCn$m1a@blX`Ep4J%PL^#s9$_*VYv9Yp4k-H8JH&mukWS<m?H4NSm7n2nn||Js12fkuOIyBM^HZk%TRP0D-AVv0zDMhRxOwSgBuHj2Bg>YK?_VnJ_iG#B>{x|0|I;{Q7(yjLbMx$W#g!M)S#!QDcZ<9D&Ar7U)}P7XnPt3W=wb=F+*AO1wnI7y!Qd{y=A`53|upvJ4>A}p$d1{hOi>ygpo((|6d&z#88Zy)&;<%Rg`@SGV)`UTd2jGgSP(HoXt}}gY07KVL8wLwkZLV2GkrE4M=AQ{bp=-K40BM)W8mZ&S#gCuE4uD!b*?F0U;oi(%@5_iJYgyVJa>wh}{;jL#>}G6&jx^brTTChRAPt6LarEujJVeA=3Tlc3h;-2&kQeuq`ZCb_c-F)ZpnvG$flT1X&>u)O6a!@DgGt3|f(x^W(Koj$+_K4$WGm0@S;y;?D~sehe{b%fMLL`Wqx|dd8&8JxbL}C8sbTC6`?D(2_=8KHZm2fV5F60bxD=HwJhtceP*m!RPzsgbMI561C#g#)?L*S<Qg{=B$dXovla&wxM~39z}k1qlwXi7Kxi6y`y^s=Rou@xm)DjXRp*7(|&-vcJ~Z0mIxRxAO<tb4HR#h$IWgDcGF&w`>9z-hJ*AA9YV+y7|jSA?>&Z*==d?m#^7d!cKbMLtvy`s62C>FJ@<=vW&T=U)aVo8K2f9e$0h@C3$2>tF4QV{BS7N7e&BDDNyqrx;BI*W3pq~i{9LjA>C}q-dnITOg3^V0R^cI+-u8za(MPzKO5&*e>zMnnVGt}l&Oi2AKi;NHjL2o(LpSs9&H!`yM<p~4#p2xmrGQ2Kbt%{V)lBte`LW1JOPM`PMifGOE~yz_;D#!#KNaGwC}qI!fME)UatW5hBk79nVnHv2<c@1bz@~oMSwpc#0Nw^2>H*4|1nlinVW$Aj$PkF5$SWBg=C9>K0pQ-<X0M#|7Fi*s1goO-iVi0rDniX1F!ETJ?Nwk(XEr<grkHr`RD`mgp_VSkio9PU6nKCJGr-&xfx0xrCezGw<;#wi;Con@!^Mw&7P3<q8MA;Xj_Zd?elCezv{GV5h5HxnDQFpVcS5IeEyIepTQ*#nNl`DOjk?z_yPcSAeE!hg4bt|Cx|xi4qj=ip3WfFgcWu8g3xp@7TLrs-pf9lqi<UzsNZ#{SiO%)L5vhcq+3l_Ejb%asBKq5j!s<(aByfv67T-a@R$PIguGZvXt?}~2%{$gK=JA?U^@U4X$O0OTE@qU!B~X{(`RQBSTFCaRz>IQ_F;d*OIFAla%Q+vlh_35QqWq{0d8L;v+H0WIHQp$}uQuZrCzQNLvxt>HK7!qk)D9gr0f0b^dY}~_)z)^PA}&+rFl1OnBKl^Hu$G0UgR9KKx)-58L1W*7DiFBx5A=iR<lo6MAO}Skbreg5mPSRCCGG!vroZt&)KBj=ADnw_^eZr+DxKA>Wm`5t4o+aOq_8c+rTFPOwgFbP*AspTOYv?_Es9G6zlHp=^b`E@l<<!Jl>E4S+-*@+%GyXzT~nO%yYYcfjJur;<_PHsAt^x`y9Qui>4<UOXm>Gr&_^uxj#QCY|2#XmZ^*F5Sk4U)0=dvF460pCz^HKTu*j&cqLvSyJPL?tbecqtJvk0?PDeg>bd<(ylejO}>sj}8F!eUqz$iNcA%w|SM@N1(#0~KqS%W0H72Y)5KI4H4*;VSOe&rl!q`||htPpgxZZ^WBSeFY-tdnr`8ZgF$3VDd5S!<ZF-xzhd^Lz!AN}G1~%w>Av`i@i;KZKzb-Gvw*doqQr2CByz@9dG#r{V|viB5iYhwm@}tZ6wra3D4xlrwgAFrK4FVN%aL%`6~!nB)Vmmr8O#at2pL=B$aScibN%6*hFT^-=}1oj?{a8<d2@yiM<sE=UOAQ8VNAN^d9Q5pzD?Yblqg7W*VXk#p?b8>`5ux9CmZnm9P#wxEBiDws(my5h*dBfV~TmFwr?=(5*R7Hwc9+aY&k3uqfbC=m|KEGSMHRGO$v@Wow?hn`#hhkLWt=~ems7>x1*;Z;;h_Vih9_M7nU$5SppJtd=Euh5n^nq}u=l2JW_nzM)J=wzt#@g8ksltD?fTmILl>po$NCum+GQ&7<qQDeC5-Fo)D*Wwy}Z}+>}=KxN#${MhK^#$3^p7^3J9P43uxYiSlqaGP7tIm>f9v+L1))P{r2-a|NRxAd4&&d!sN_2dR`*`>2+uHZXx@DQ-w__5%CBD!<cUR0TF-7?{oT5*qVn+%4<4U5WGo>e_Go0&=%Zp#{)?$4gft-}K$|oPz9OpH4>8_H+eQ617vxlE|kY=1~Y|)0b8^ui(=IX~u0|i08-v<Vy0zq2A>F2)g2^1fPa+wHyGfP8PL-!lk4+e)Jb(G&i46gVJ4%Wo-6k$St`(OzndccAj9awB##hwPi0TSf^Fqg>6!^Q|>>P&<FV8p2JuM}0V{j_iJD<ERz!2kp59<WA3Fy1ZF128e2EZ4zR$JpXZF^wVl24hF{ntfmrq$^tzp*aCBDoISo*DvNYz)B@FYB3<hej^`^x-A}n!6AqT|68T_c~F$|f)O!pK@y`GrD%nQBU9&P7fNTs(l02|l$*~FMKK|yker5VnBNtQpUPI@^xpNv2Zan?DBdsrJXj6qn)z5%JlVSfZ6NrE${Q{)Xyuf*af)aWE`MPabd*^2F3cJu%Kzaa|Nf49pXD&;B0MfItq<9<A$d(z;4E6#4!83XF<-j9Wb<bbLNb?m^T`8lo>NO!fWlQQYl-?gjcqDL@~9w)?g87J?{Ro!Up18;+pw*5*Z@i+TyL!$M#<)9t4A|G4&^4aa-Gf>Psd-hzx0pny<5qB9nhfL-_$Byo>!lnu-l`%j!@*p9zrf|PQ5#M6Lsd`EO?T(I|ED~@kEky8Or&)4_dT;V88w_;>i?pHQ%kfVT9%s;ZhF6i?bVTbvBD&h(R`m2UA?d-OEr`+sk)<!j+outPVTduL^9)7##p9V>duojG0uk*ex#8a~02$a8BVBo@oshyzzFXfH2RsK38Ey>I2(OY(Eo7h_yV2H;E&<u0F#*Jf{Kbm_s;nAvn6QZs>kFE?&VmiVLSEwjP4LYq_Q1{a#~a!hp`)#(ACk&Un_@tGG)NHbhq>K{VA8m}H_<#b5vfaKmI^Q7Gc$B=(EcZnLbNk9wxZZ@V(@qmtBclefV2Cq2dXGnd4rty+lrfbGnwb8^%&7Hek!5Dg`K`B2|)i*SOOn-*Ro;#$wllPuz3M;yq~GRX~va)i5`4N7!g=FZiv224=&pu;Y{Atz;r_6#3ANi(}=fqDzyiwTlz3I@({LNkXXgzR>>0fmZv9`F?VA^~rW-)RBUU{Z2T<|<O+P~_Z>6)@i>Avkp`!}VxM4L1F%B;P+IpZis|lH#fdTV|SxRibd8Z%Xgk=viLfUOfh%M^_IE=uQKE+aN#lL~N^MM^BHJM{6h~VZJ8do17+joq7X(MrWOFPt<a~mg{Yh0Nr87JxjL{Z4Y87*&MSc0KVU)bpqxFB;wp>?YM4$R2BXoVJ|=uI9nMY!3x1RGo*2P3Qn81!!849Ck`5lDLW7MJ;g`K_2%m&D@skZ<<gayrxkFCiaq+iVnbFX*9h5>umYdFI!6IO?SzI_I>7`%kKbtO|3bCbRejvdE_8%e|MG1q62QWw<XK-YHDUKAG3LCej>K5YVv{Qwomw+7AwCH`)gziF^IM_b$)p#-NHPH;1TczgI08DGLgC9ex|CrXgXQ`fvA%dkkFlhR2Fo-%6s#qT88Kda4H4tHnz%#KpAPamu2u=)AYDk=Sju-X3y3XCfoy_Mg%-`7dLbZI8BGrGVElU2jyd^N)os2@CNU{V=;s_kOlRk1KZLH(xqM(2X8|C}K7dYKBcy4WDRJH?+SYm5el`#~b*}_1H0v||1thg;+q{?xOI}!dlZw)b&AFVPdu<!25R4cMne)tuWPzDdCDMU@vosix-#&XW7s&3p_ge90{A=2`xTFo@hGY2tj!WF)`z7$)hLS3T@&w0ra8HgfgisB^Tj$k*BN#J?zX+<$Vx0<I?%==jKN@R{<mt0ugNp;1AWd;v$tv3d+hoG2W}-8sF_?3?K=IdFyuOc5E<2_wOdO!kVZAIYn#%&Y7v}_4WVC3cD+vDDLiiHgRh*>&wNH=E<uI&E&NLqU+y(%m2Sn)GSt#d{$|C^MWL0^j%3+rF@#s}&9UTsZrBR`HUVrNyIwcBE;Nm_@V)$j9|At;~=qk0g2bXB^a0X8+YEB3YFa7#Q7#d!3U{$;-<dqllU$Ha4@G%E5&6j8}s06QTF&a;mxW4!g8lbt^MW$(^l==sw+Ja(L4TNSjvT0(AhcX1X1KWhsMfht-Yn{;~^?^v5L~C<>3`KmswlspuAr_Vxg%34Yz_2^G3JQZv48p)G-Ii(?IZVnxNF6{aMdBuoS{XS{(_X*|V45^0OI)^@bBN_}ABLRY*7=;dzmLK5?1bHM%FlC90Hr?(^&KaCp1ep4<uK?*sB}cvSo(vom4Tqr5`2pGdtOr_A=(>v)tw+J(Vq|LBo10A`tyUbOdv>#m0>eVJKug|Row#O_EEslvO2#pD)M2fNo`IFuEZdrzw?OAY!I+buEucecxMb_CRq)ly}B=8{~kO4PA9i2g_Wfy$|ev5h-&i4jxgQs3*RRqE(+J*5mtIzX|CEhauV*Bhya(qktOoTol)dd-%`~f=@j*rEn{_pf1}jVON>orjA}NRIg`+^7S=XeI$i~`L@Vyn<)t%*ucaIkUlK5N>fbxh-8AU2i99+Brw2GSJd!c_-n11Fvt2t`wn-33*?WLk4C#EeHz))hK~V(}Zoq6bOhHm452<Ftk>A1}U{)0w4qPBW^Z0i~5Z3IO$mP(LsFAdjA<ejaLBrG*eqwIhp9oR|O&*!xy9}&}Xvd4b9z7j9%PJ`8OQr8%#{E8C@K3B^NMjMSyhwYWZ^?=~8H#LF1k3vJVgb}<x~l>)C19y*Z6Ih~+$<VUG}_iPb`ZT}djZ;KiC19I3L8nLKcx5TqvVH@f87nBXk<0vDc~El^8oA&2XpE>a~l;*GaKfI(VXyp*<@-%7#^zCnOyrHz#wEqLjP0^JvfZqDTi%CFkmOtfHU$*57g;rf*jG(7#a;ZZQOUEpttf@M?ppB&H5Iu8zGGnQGxBBy=I|T|8HFI@o=_ZayrpEXs95O@P3vVJEJCStWrfgzkXMnO6`E7(?DArS|Twr3#7a%97thMe1G#UU<w7xwt1GPU<4n>IeP5I{*LUb2QA%LVa!|~*10B+wH%I*KI9MgA(zef@Ip}#4)Y=sZ3TVyGg`--)nl!7nu+CA|E!u|aXeWUiB-amT%7no!u~b5CU9E!Tjn{TTBuCiXc#l{WhhxEz_|@Vv*X@TIA<n|PL{gfY&oJw?cwGnEYokZaVzZ+;)FUslO>3fOG+=WZQP|tp)O&k&O!Y#!7{&WVcZ_jaiOX*NAqc&P_HW9O~?DNi?HWc_6QaFoluK)6-F-C1&pis$zJHK!l3y(hf{8R7S&(RSoM;h9Q*U6sU?Da{#3m0l>{clVJfrFd;?_mew)p5)P7yMtE#+)#B0f7_(|4{39ECWQY|-PQA`}EQINF75m<=qE)s^sQ7t)^6WD7ITt*(!#Sll9$aOmZNbD>_QL)p}s59V*A^#1mhEJp9k&+cgATniT!9d?a5oSOR`H~@vh+oB-zg!TIYb+YbFFgWO86buCf)&~f*sEeElX*j)?J*S0wE?i^3N)M8a%~lba?+0ofog|SRc&8zpDzYShF}sTS_x=%-Zc0OctwB;NA_L=oHEZbaG+76E>%;Rk$Dm%sIV9pW4Z!?2&AgKoE{+Lw_8{ca*+umX<*Wjvw^%K^)228!WCDrWnGE$fhu>YRZ066*czQT@AQa4m8#5+3l@GbETgM4$)#1NIfyMGn+Y3@bH~>aDZ?b>Z9Spz{2fWtsDg|PjaiF<At)!oNH6^2E>z}Rhjf*Nnn`NhD3b*xlG-oIR=@d1h(}3Y^AO5l7B)Z&_M^FnU1tCP66<kpterK)icTZz4D*K;gTbzH^nQzO6sg5{nrW7C(_?w3bE`7a&;ZF_RUKk;TgK#H$FOvzm_I~4g-;hzuBzu>l`x)4|DDR3Wsd8pa2qqp{U}=d0L_hh$Rr0$jvW`{yZ8l0)Py9NRDP?J%Xic;qag=uVn;(y=%Ka6w-ciN9r(S9x>#5zVtm!@mBXumh}fEmB%@;8r1$22v|b=_MT-Hm*~_+!L1q4NMi;s_V0M%ylX-Lw>O~y%Zz<?6D9xI9RzolKT9{I31W3v1rK8~rb<q`S)I|qro|>a20USVx8<yu;DUF5j*0Kx6#bTxFirz#U%*)#7Zoo$6Esog?y&0#5KF`!!u>L}{Q(QRQA5M`{Vvhkpj9ryySa4bAWSK7@7eq-=bmyt74s+G$zPd`A&yV$V>V}j`=KQ;|OOnNzNcyA6+++u^k1DUyH}72%It$V9gryTFgou|<vpd#=qaya$tzf2b<oma3rASJqoQ%E+VOKtAFtjA!N%w!@UcA&T-ZZtsxMg-=SKz|ZWNHe=S131$nId0RzndBcD<q!6Remj0>Bs~!6lHWE4LR!J8xHd^z&0H6&{gaj4ktSehay-YnMHqEv5aw+UMU{`)eGQOc6^_fE`W!~Lt=fbIZy@pH^6Ky96)~qC?5!A$C5W^q131?&-_luD8TnJA)w3`?^wlB>px64M<QSch;)H8QkgdN<k5=_GG^5$=r6!rhI3nS_i2G$zlZ1+MLon`T0P7KxnopW_ft;7s4Pktvl4N%sZ<)Y<y8@$wZvKccs`MF+b4~f2O6Lta<i<|-3_;y{(yPz(C9E<Znx9Q&0NGljg0tCONyj?7+sq)$iyN`uN#^BDHO?pMIIy^A$2?RBD>~6M~^p!(pc~fFcgg8X%!KOrirLy-1ti-QWb~J#z_i9s&AxRO*MUmjy=xSl&-yo4Jp!pXi5e9HO+N2*!EbEC+H;kj^P*WF*XpuzZTmCG2v+0achTm4p~VPR|^_u{5UM^B+yGDaM7jSx5&9L{VNfvzyXI6bK3N=!I_PitfcMn9e{zR-kx3kfTk+*imw7@tJcx{;HhSr3K)jI7J=$l%`jPHg{7g?Dph8eJvhfk>aophmaf*m536Sr>9hnS-~k<3L&0rUA{g%Z(AjtMN-3LRbVW!8dGF*NLZ!Q2TJ#6=$Gi3lY*6ceI%U$@qcN;zrjPYcR}-+71sf=1%l$*#FdIOay?iewX%A4Q;AnEh{b{Cjypa27aHo#4c^6p=Vc)IXrFMHyW|dnOks+I0cjXx!&(z?}WT?WsdLdPr-VZ#4Hz^pOtdxzjG<(Zuw0jr`ah3&**Nn4(HCJGUm6L8b+sxLY4i=c7Tem)L6!ite9&3qw1qVU#Q9mi5FmhgLQ4g#ohD%e9joMq=xHanpy{M>-cla(*3%(|^-32dYhp4gd^q<ZCff}81gC7Fa(0jI=wq2TG>cVah(V_N>$?DSLZYtwK=H=qotQ52Wfs{snZcDy+@eEirkX2*tw>0Q*)jH5KVEr9pEPSMDL92bo{5en^3W7LSBT;t6JR71bxEW!s4v@m6Ppf*D@FVRU%yH*C*oXz4Um^oOgrbAB$eA)vEj~&c1Tw(Jw8*a6{6PvZa5V?7%Gh-bzt#YuL)FEU*#wKg_dX!75NVmF)e(NQW{w+L@<1c@nU|=GA?qq9V_sKGzI!6}k2F72&pd;a!dRc83{~k?Yy~s!l?)Kzs$|(fK!e}-wVk6y*0(%=7v%JaA}0uLI{a6e^`zz9P)k>PP;ZrM-xUU!-4cq_tGC#C<GYB;tt5SW-Pl0?kO)19Uo85TO9@aWAwoFy6jLRk`Q_kLC@VjFSI?faUqbt8(=+@QPoj4$wjE)4jC2NxVwy1sw{uBx1w;!a_BCI>#$|xr@c7Bec0DDX>t0l0sTCwT0LD&;J|JSo(TSxV+@V?AGs;G73S1WJ{xap;Tf&pF;HX7KB=-ljGpkWhe!j-&PnxJ9POlp&KMqT0k({bD@=mFJ(_2iPTq)$nE|ES_i}fJ6rs8|MAmv}BLngB^?#d!K#C~_1{TTyc=3Xf<&wi+QLqOn_jYn&ywTC&gX!0^$;@3s4tZ<+f9ncS8w8Z&7^^=goyV;=ogFCT>XhLER)o(84pyd2SN0^&N;ENL9<2-aaR}yQ-5Ss!;IJP~k4svUihmHTPrkC*}W-D}SJ>3vmRW8bpJ4_BJN(AWPOn~C5XUemC@ciI~4S1E^(Rh2FoZg~E9i<EZEVz-kbD(7STsQC*S9)bgi&T*`pQ-&eFG~DAEqGP~ZmGBd)FLLk&XHpj@>UQ={^CtQ+m~p;J!e0GQ-@T=W(thOdt#xhdbO}L7BZ220_EojW5|w;-)>Pm)sv{6@XAn7`8rn0<vqLiU2Hw`R?nz3kva{`*aG^&@FPaR)D(3rilX)&i2@QDGdYm#)i?R*9o~wlUjJkpCRb&uLF_OBW?*Fanq1z{FgE1}CZ&`q$rKrqLDAQgZP_+OagOUC1WN)A0u}-n5!2`fsw;2XfT%E4iyQT2U+;Smd#s?3rmA8uVtB9@PA%!UjKZuGBkiy;mqIyHn~Ry8q;-4}fl$h$!`#YB$~ll|wiXoYL8S6%w9UUuZOY~Pv4v?ox>m}is(gbMs!CO@PkX97p67XAiGvOp>_9?m6Ou-ug&`J?=Gnm7$Z8|28r9`Eol?8iw&p}$P<uLI947~o+N~J2veH&Cj}j3G^bvWQiU$!CMhXEzojk{JBGxrRs^l$HE3tBzAeLY)vn-ccrTs7h)GDaD91Uv&2Q8{q!<E&I46aM<ZUJqtl-AmHHOzf&ScjDUkT(ByZM8hp{aw-qJS7c0=QqM_oDDT;A!q`h`-Y#Rb9b|4)%vnkr@=oF!5WqVm3j5L_U#t1C)ZWK`&EysJZd?Phvi-#Rg{!V2o7iD)1qUAH0)zl?d5^x?O?%z)e)<Gs#Y6lQ|nSw3#u#I*($24jBDlbWFA(Wpo0daZ&yi`v>6uzQcjkHGs2NwFIU^sDgK81jBF`I6^)p(P}>Jus8S6!Z?wr(Z6Xn<1kiPTe?E(as<lFeE2MHlw!UT;jfd`3+cTF=L>MLE4c0J`ph7l|cr@ygTpiierYe!PBWFUSbTT5unIN4wlgTn^6&tk_408fw4{+R=I@<d3FID9cL6NMBiFKS-w{ESLLqrJ>Al9XR3DdArWpP)H8oAa6A<qgSree5Ts)e;xsT}%n4QtkGvf{K7s5*>?E?y{+wRP)mb!qLYnu&&iuB(bVMlCJ?T$oIC#Iov=JkA$0G90etZr+9*=<Bqt{Y<~`un+U-$$4Bebig8ntfQkjI^2`B14?Apx}XhK1b*7c-P%q~w{P`WC(~=ZvR^A!!`4I=KWm$)QzIf&!|K(QM}>l2E;aQYV;Xg>3J6fDjd(JRk!VMeNmwJxR5DNo00t_6tY%eJK%_CsDYGsp?&00Tc~UA<rul|+7?_IUgXwCQ0-pdxP@_6>o(|9nRs%8}bVkVEkveqx*x|pYZzW~t$p|2j8K9*lV}NqcpYcgJ>C2AZk>Ptw3g4TNM)>hL_2#&loG79L^D)AN`6ql&wv3War_1c^l;3Qh%z?w^<M}b1v46UZbX`8^{Y^dk{0FI&FUlF&8$S7-iN1Ll5|Yta0$3g;IvgI-2!!7LBAmP|S;`nEmHsB>2q~TOX@rn6-KX;XJB4xnH~i^MyJtqzFSLjYAAJtvuk;zeADlazpZo{qJA^D((;14n0OTVC21G=Nk|@;f)S1dCzu#l$_W0sMDCK)j`TxnC(C6eg-)!z~r*yvmi_@R;<7nJB5XitWAY<aALxR(p{@%^Z{wSP2DUHmNzBwT`yF+)#8^4)887Z6{<wB<rMoM9fO(Ac8?CB5X&x}9#I2%I+mrLbDoQk=VjgHZAW%tR95|TjNCY0Z}9i>?_V*F!7**;grI$8I3rs*FZ7&$44Jn!KELJ5e<_g3Wv?|6G`6{D0B^%B?}h7INiMVB!rC<po5L^Nt>#rV3Tw?F|z$w{Oj^dTYf!I2>JQfM*V;eK>He&l)`kB)U3oqoo4!D6vN3Y3v3-_sCiPPi>tgvb}4Sw27@be|Kr3Y4c5Wm6^r0uAp|H>Z0o_Ilujj7chn>#E@*u>p&bwc><(dW1gdoBtj&q>)C3-!V$(7n$~C8K0eUzr*hShV#j9kMX0Y$RzE4I_Y$G37bk7--GYPe#uPPyJg4szF}XHew>h{<kyiM&ZgYnQS#i2MmqofX>@;#f__P=AC3Jj{bA3K)0@7t)4A^rr<`&lrR)qd`re$eB~ut7gxuUEqNOiBx0D@c^w=q~ogHI;Q<jved@3RTll<+pA-~KfQ*Zum$}Xk1zx)UNODPzs)9C;GxSQX-W68){GQZRAH>aeunJKe-PshmT)JI1FBAiEcAR0=_!)~p7z{d#9N5^7eq0pLB#%MUE+EB=3R~mE|Ed-`bU{<j1#%L{c!hu-XAm|fT7#QxYAFdD|jQ(F4!$JlRZgY2Iv`1^}@aG&cEY+0$@3XG3GOVqd|9c&x<OIdtV8cEa!G{neK0ZirN{rBu5+EhuJlOZ^)R|_RNFViT93n8wWHRl$8c4||KiG{~Y4F=?tX8)?rx2cptJQik?a6sG-c%^3u|%EiZhTJJRZm$aB7+MR<x-`v)!*B3ojr8!9MO7WrpLLZ>UvF5*dCRk6_t&U%83*ErHU%GniA49niYGAa9Jl#bA3us)oDghfNYh585+F5#;%uG3Geai3=C(yC?RKXd(O{Y&MnZM<cy0qR<L(mS4M7YNaHjZA(j)E6DBNe+qQ&Q)`aEKyjbl*u?}EX$&y$W$cnCEooYD{-i+)`bhF9X?M2#anY1?Ls~hhI+tIih{_chg*;%slrXRjbGr9mp*%DIO6_rKFp!Po#J7mV+=4onej@49GBB?;hJlCZHbAgOT3W!*Xtvl`Klrs8!TC$F7U_^)zR|-YI^)l2;y){{1GX*f%$BPEUHqb@q0%J-CT8)Sk*|!-24#QL*nX48zXSz(AB4tbR81&r*1}XC`C#;>W9waswwU$a*t&X%-#W38A(WP=ua6~ZuqPrRbGMz@cg>G8)q;)E;H4_nS3v6L&mMRi?QWVPPmk!_0cbo#^V~2rn`#s05on)8Mkm{(Ws6JiBMZH+LQp9&FmRqTIrK&3F`fvjJsG!E!MG2%jbj*&Kr{kC~jY8h*O?|ABuFIyjMCXcoU70n7Kp9Qyx~}WGNQmgTE|*%OvnLSibP`EzyrDOSgl_N6ENwV6ui|qOc_wF?6JzKIHItN?Q8QuYBX>s$Z?_rfK||LkOctZZZaJ}CHggRg*l{x{4K1Y8JIBXAfzjuN#%JRBf8R@j&65^@c*%r?9|WKlsPq_mB^m($AQ2EGlRy9*8V|^1@^Ca9&XOo0>;oi1iIGarM2NvcEG$J+5Q)$XB#a=!zyK5s2+#xoA(>iSR`c3YMT4jKs|<8+2)?I0urgGz7K?kK-XN0@OJ*;OME6`l$(JRzGQ>>=5&~K=MH4-oaEXGMqMHHpMplM=9YCwtgn?Tw?5r^$jj(@M@G`EtE<X&|+>42%R{<7@4{Zt%Kt~hr>$j{Y5%_zqNJw+`J*6I=DQhyjXe)wmQ)6TdOMGvYX)dU`KWG7~d_{xQ;_^oH3vzC>{piPP(;8vlw_L~Xc6#dJ$y^W@HL1W7s>~F-0>ONv4SM@k&P<1&nq+uDh;N*XEDP@f(Cp>g>#DpxAPKF9DMVGBC)CW0mHd#`-;O68HNJ;n+nMUzC<?;fx2?T-z2P|kt7?>Ei8qoxew6hh!z2$7;ftCM@Gxy3u|T0o;-bd&gWL9tg)-X6=k~&w0pK7^mwHJ`Cd~lb|M_3fz%(k$i1Cy2GkrN%R+Ur%RaeDA*~->%5AN_gXgFKI8DnHkyRHYGi$)$hxkGRx05EwT^?%v{%EJbFjicQW835g2a$`+;@7SWz8=KJQ=LWlk+?;6F%qP~AoMQwSA>0-_qYVbAK81t9cY=E`G(#Zh`w!-9PI5bjqkBsUWSQ*$NwB6Z#Rk_npCnpyqWc6C$^jtRNVSY)rnVjx0nldgo6#P|swzZ`1iYfy?CY_uC%L7^j<^vu5di1jQ{}t_AL~qI)kroiYdWd<`(qdgfD%3~MT*=*F;)t>R^)}%?e)BWIic1ZZF5b<-yB9Bpvv7XrY`&?xeCnosu-8S*`BeipBpF#lpZ8d)U8XAQ9<t75FAasN>P9-v2Q)VJGmUSJbRj&kx=?AU`^%)-ek%27d3UXPB&Kx04}d>u+?#Amv@pVg+nS}PBO=U0dk_LB23W)KPtJs$6tc^vytw$1ulY*#uAy>k?7QlwAcn{A#ohNJhdaSn|_csZ;(bKg_!Ie7Q}No;hT2-q+0*Ig%Y-Nu88phH~EK!iPU4AtE-=C#B&JAQ_T(9-5YRR&{E&1UFRrswX&Mp%90ao<Si{;O>Jc*_Oec7p92>xdsglaEZoNk^qnpt`>P7flo)@}MLOOwrhuS<5{&v-i}YsWp&Cwn-A#}eYs}z{n2zB`Xs=vUO=BXDS8MN0^@z&(Y(Ekw^3or^14$U5!21ZWkTgX{&4gGONJb)M{>eAcKG^~}2JwQxz#gFjQu0cMHz4r=Oa9avDA@kTF#@P&hk~mp0U$_w29{Lqr$sX5f_qV^H<-oRm~(MSmUEXWmoAfImMt!I5w--5%ZpJ;>hCTLl~RS_KuaeNF)(64e{Q-k+yb^cKuT5-MI@84l9+JU1Yd~n!+4rrh{gr4%Bt$v-<pgUe5Ca7l}C1L=<^UN5v{2=_%{MyA9Z>`yfnWm7KEq8IBGbxtK3;%ok#BuEmyB_8-i5iy~gxbgJN@#U@Ogs-;j|i7+xCXd8gT{F0dzBje+P>&@!>HRCwPi@insioj70Q_Cb6*(Btpou}&bmm>Ln?(`Uxgx&W24)9p{P0M&y7dUk`oRvU&G@!V6SxbBkg_y*Ljys^TE^{Umx?thrG=d@V@==&um9nv_K^X&kSMn74yv<fA-HKMz_TKh!{@R%B?p%r?`gf)9+bEHtxo-3NTOiUs4Fx1hsV0w|a$zA_h#0bjOak8EQKnBCtB5|Mgt-r(C4H^YPfA|+oii#DqgEQ<m8{czm7}b~~u0q5w44IL}D?aUM0xd)f+L3=NOmMd+es61IMPYj*XOBoV*TctOl>@-h`n8ve#kHIhW7*Ato5eLq#S+Jbbyambd}eYlA7<yU-j6(Oe9FrDX;HDD7e5MWhGm3DI!&>js1^7!=(KmK+o?pCRBW%V5lQLJAffAtYg@@}OkyIbQQVLT1S3KeTt%Rb+@bY?{|5_kn-<nu0YMMsvoX{UpB&@^-H22zh;yk2;#r<P72iB#92jnb+Y1DFMRa0ZCGnyo&Xu@J$SfROO)4(@5dB|ktI#%L;hw~0pAC(|>EF@mEAI$y&3A*RW$!w)P&jIVWojPQpTSoUGV4f+zdpE_t`e!^;vMVIXF#kj5u<7KbS24=RT7@quSnKUVsM9*N0A+w?F<EtP_Q;QH;u8swoD=)QAA$62k68$h;{>=&oLJw1-QGlAX8Z6C7H&DY2~Rk@qzwgn~l8Lg10H$&KUv;V!Oz7we7Kz+7uTqChL6Y8Ry>1BBu^gucr62z;}h<KrXmz>755k4asLD3G;p$rAR0T9dnu_59Od^!s9D0=M@4=3V%7vg{9k!>>?EWkX<}Th<qB=*M;o0BzZHA-ihiv0t=i)=-5^xAviwECNEq8>}8~9|IU9$uRL%(dlrO^Z*?>h+`AY}5Wpx;MNvrLvlk>ti^Q><SbUm$0XE)*zNa|T4Mc3ZK<ISV(TtQpfU*Ufzr5Xd9B7n?u)Ql+hJ{j_q%>y;^hcA$$b3kNZFl&3+A2Py#BiJo+!p3hco&NJ!`dWX>B`b%1D%HZy&miQ*U-H#Vbpz!2<f7S@GwmRE;_`4Z4UG6^>>z~l;(g24gpjKT$X%%fgcC93Q&s*>G*Qg$1Mo>0-Lt$wX}y!yo%@+8%BwRcmhQZFR<7MKn1YW_<fg^PtGZKJ%~}t72&1}Dlv-%<_-f=Tuk1@B6Gkb&{ywoT=jnZQl*k02XqQ4#%BZmRxNNhg&bpR;pY*d6BCq2MPS16zJj%alr8KLO2j^Xk}Y}2+r`D>ltw~cB2|)w9J$$eQ-FSGd@n{5^<SA%oLErAUL)4p*WG-V(7vq2&J&F<HI!yy-ztFDKfKdKXi!MIQ$T*aagFosFC;F$7O-o*@aq<6K}P$<K>aXkY20Xrv`=&s)v4leLI-6=dw>!@^k5-FA?&f9!HaYsr`Bm<kX-Z-{tL@6kioAXDaLDhI|mE7k8ILnl6Syv@LGN|<mbBr{4-WpKzeAg6xHYiZLa=UvGDx(0)6<AFDs3_-VV3epzxbXmUFR$q`>7~L#2ssR-m8PbN+Ky7ItDe+hqt|2fHf5ez|_iWLr}vDA%xn0wV8Xv6kuAbx{lr!^E^m6qUnwA$;y+Q^p@Re9OusQ+J()t-3u0wO0zd)28!!;?nH&rPx7fK3#q*tjq69)^3L3q#>v@w-y+TS*BFJIOnP)NAehw1Ii!ipr9^!Gvc()ipLH<tJ3sahgwr&nFw!^g3P$P;4ZCbNAf0JmlWA?M-c+|@sl2(_ndgfVU`O?-`qc^0;N$Y`-GBLKT%e>VzNWPal>D)d!0J35V>XU0c#C}$kQ1ePG?eFxjP~!?mHi@2yP`y-IEd6eMI{uaY@k`VydUcEgZq)9m#b@^MqJafY!<26GSA%&<3?h_f24{D1z^8rZJ#r>Utek4UnxIx&gv^6?m&4ry)#e*Z$D3W$dfco%hq_=7zw>vyIFgst*S+;;^1{ye?)kRUwoR*=vmuuo`=gnd5FNmzfEh7>v@xcsX?%cx!8d9-D(v6WgHS6T=B!i|cRR3}S0WY%{v{d}A#@;RzYHA~=21xygMSpLvCn8PGt)$^&U7cIp@Fl2WkI^1y{kLyklF6ICqYnt}Jc79#E2$+NEpjWKPiKE2Htr9Wr#-<LtdwvWFrx`Fb~o3>QAks*^tOeLRu;D%<jRBW?s(-@a$Ffd*qN<t^;gB{Zt6aJAJpBXw_@L%8zBXf@_EoTV^TH*s1i95|_RzVlvZA3`H9`$pQQZ=5Ot^0I0-qf7T1s-sLIwo6B=CE>3ym{ofiYo}e?)sveO}}J2?Qi1T5H*np>`tIokTY&g2={#I=967?PJtrO)IXVXyEBnm#||(&dJ20TE{HB1n@WlhW*U$wn4bqIis(|c253%siH8CJ^)P>4=Aq%bks~S`X)SeLlsj83OedjJCxHtEl9XXYO$GEW-$N~)9p?jEM8-i2wg`ku;!?p-oRYRh@L*hGL1Y&wNh~B{%!T7BhEU~d&@43wM-sz47M^VNyxdgq%mQLpF4;uo^6kuEl$ICr&wicj^&^w^)%u1yOE<*H0N~lnR^U(@dCHxJ0r(~D5xH~pZ?BFe>zF;fL<+rf3eQ4|Ahrv*zv{2l;L@Ue9|01pVbWLlgMky_AT|_Y$@_(aGV*M-67ULchtdDVT1fsqe$cq)AQm3>;qgLvkHhicafF~eLg&q`959X>XCi;h&_~I0MR(Dp#rzrQ+U-Qyn84U%@ypOWM}$?x6wmFWoA+Gf5`<hfGa{H2&&tAz;LXkli<&Hm8ik|mpk`LKh{=A>U~shZf5hMO;e{0?*M0GW5tcDm0BVK|VZI_?#+|9#QIL>|oI2m(--|dgN@%Dp_6GXM$1*$~Tx?J}J2?|Gy<WZS{lnDOu%OJHC1=z)fnPpJL_lsAHK0s&b%B#!r3D10iDGN9F|I1DFxjaeDo><x`9t8zy9^5|dIcBy_TBL$r_d|g8qyVY@Sf0-)nh6vvw9!Ao(+srp}Yv5pG68#24}LyHBFQ7m?->4#{&FyQ^4N{$gURu$b%0$G433pk248C_-kbi5nQDDz?bqAkzlpXdV&n(Fy90K2!v4|dSS|<gj&hm)>LCS#+<`cKudn})(Lqi<w*3nJ~b?SY{HazV*C3^PgDfqluQ1nM5Z)ZY&RMq<>U*SCF<-eW>*X%^NyjKY1{h-y<m52QHW0vl)B#t@VMy!Df9y|WFva#1x{582M{kY`@kQ3Ea(o$DU}_C*#+lpf&t|d&(poE&OE!t#2xKOi>`$crn*}P?#!i_ZpZ(bic<QvhdJ30f5azvjy*OFPpspGZNiClJQYX!sgL%w<s4K&>?bKnPCa!+3kF@D4LvZ}E$**haS~Y8IYWSHB820TqS^$rS4%7TsapXfH1{TJ(K>1Z=S~j@Cxa=lF&b>o8nc!M=JwO`|8xQ8L?MFD=JA8ov6{FB_U>WENX|U1;dyZ|$AMQ3As_V(mQuP@phxH!ADfVsM=(Ap`pNRW<LOZp!q)|?5*Upk8=~%_4-Axvb(=#gB3F40LU*90=-G-Z)qKfcJRr)|^hA5tdL@~_1k6ODMI>@i4_w>#@8}5vRzD!&Q+*P{Hr&*Xs+Ta!77q$I^L>V3((!K<13Y}s_!&2Q5ynGaFUx2$zWwVwD#nrdNRf1bY^V7idE{t$*+9Xff{$^|I+WX)hDw-e3SLLfzXQV&5)?FFggDl!$9UI(tkT($XL*U3&pA+NMmib6-5%INfaM?IrJnc3H#|zdE8P1VS5$D5s}I#GtknnEBY~(yh7xZ=R7*UG7hs)TEdct=a!$7bcZKw;*1wazpGO-48L|Pe5x(X%-qi@#q{vq6h?C&mxZ>0<SWk4RdX@_mdKG01@V+p?7`I~-s-4FT=q96rT!LD*^89DSFq>2$0m2>}WIcTI1DHdVL=LWjZ5&u&H(i~T1j8TsJglSuKn!8#5IrZnb_E)|QyAojMS|IxVq#+eTb>zMSbE~R_7hf>$EINss$=FWm%+SY-R35^Kq=h;WdCy0cxX6E;%A6G0rUkM<eJE~8_nprd$x<-p?Oh8HbW6)Y#k7a-Z1rH{y#<CE5JgM(5xG@tt?q(D5%Udf}E`Z6EJH8C2(9ZVQ*I{RN!B1#q;}izh(O{Q#w#v$@?H?;$s@A)Fq<AOxF{^c5!V+JS2QNJEXiAyjK8dRo6VAW#18!nrKoBjUZHGip7{jv?_RTw+J?|r{$rEJ}mHvuP3;;QcI)Vl9Ke(0l#Qq61|EPenY-WkE_vRtbnup`KA<8c_4LwuCr{T*1W9BUDvmWAh`8Z;hG=*s(S%TR^>+#OzLvLzd(sH97U5?KC20?#RFM%c?kCX$ur6{%*6f<fd|BJA^=w%>E3~DCqpnhRkx1friye1<>@o^=>~hJ(ghd+)B*Qc9pFv^h(R*Wc3>$7;DF(0I(7)JmFlS4QBxcMI6B)f!YqoCC^#rwLZe+uz^T&CK&zGpQ=vO)Z?Q$AY=bnK^muZa#9}01fzsSJVG<+6D8M9@fCwKi3zpkxhu&Z`s{XqxI-Ulg2XC^;sUdd2@V$CYy&cd=4Q{Dtdly<i*|>uFMfbX6zGFuorM$!4mm;IR8gA4wfj*0YW*<#JC@?<98|3hHS>{gXmlYTvONk>KdJG?bsCzwEml?-Dt%inoZ-Y*Nbhx3q-7wf&|6PCN*pt;arG`~yQnc*BuHH{#67%(UJb)g#WN(An-m_8zWGkkYZZx(<Xwi2H&&DVyw&T!~m=#-CblW?C^VXbgg2#wT$(V@+7<N3@3Z?o;q%kym@Y|=Ms`uypRU7%T>Qh)tB;hf2GzQld(f{tCGFod(At6LlGAdN&(zTNkuZ|aeUo|txyr>iTiTXzBJ8uEdL;7~tR~_8+<5FYrrgk6)v$&Ao`=@&)C#;pI)XpQMZ5Uz#Atfj8@l6sy62W}h7g-R6CTY8bs?PHwEud~O`n|B0Oqic81t0NJZX^IpdYtmK7Kv=p7+68(_<#_9v>%cq(i=YK-S651t_UR-C2u+aI!Mu>axwX6OqDimk%6&!#5j-Hfr4Izd*yl}vGv0m$Z(A!rS2|dHPB|Tm%0zFnmrGO*g{#)Y-2An(7<78kR!VyzzVci=XDST)A0nA0_{6#0sXU0k{kAcV;$;dsR-I7hK7St*co;es*cE`z^NJ4Jj^XZkOKI8x;K=b8fz3#;e-xqA}#zwJ3;f}7KkNgL1r}t8B@xs@<vLY<s*u%Yh#Qh(++!=(I{G7y|wp%Jhj#&V;OV^;nluE9SC76r4L}X16%*RmBA)DY;aQ><@f6FPt-8-Q8w6c!DidDEsV{ryH|y;oB8(;mA%=0sWV!EZlWb2Fwt42bhtZQ109s`S~A+j$gfLY1C9;cYTE2wo3tXuQ`4znKW#-N?^M(o7mJ2*)2WP^ZQ1&<uf*+BmSv6i+v{(SgTA&c>BA3!OK8Yu0gtD|XTho09x(mq3IGZ@hmsdCKN9sb#7O3S?Vj{`(SflwmwVQ@H)~e=o%gv8KXg*c01&8423|h30u&!)Xx7Ta2=rZYtaGHMZ9FBqr0WL3eW~?zDsnep8EL2kuUV9*8A|u<{h>#9!uAuiDhj<J9V*_67$*B3!rj}?0pI7<%pC9hrecL}Fphv>d6E$i`Wlk8AQ~VR4pQ!?3r^a8n8E?t<tP~yFKs$aGt>gS%m~0J$>@tCD&~8!0YhkuWE)<@|2H8E5?%B`k3~5=j9Ncfo0go)!;afkJqSIKcysh)W=#pSOgcDZ>QTUok|rByX@dy28aSg?EYx`U&4s6no3Js703i=r;bd%i($o;6Sj4#PIjcn7<b>AS0Er8pp0v`|v#Z>;N+dzr5k^xDP)AnwYG}2!b*SY5JdT{_=-RNSJ=yaTmLHI^X${J}%;?^i4I}`w>TIZ4Oc6m@AwjiN4I}i(J)y)vs9Vh5xt~(e^HmyiWY?c==(rd})T&_$mOyT2F_X)jAp}puo62)S1dFvoNJ@AZ{r{~#;rt`Z`p5bI>nn7y{q1i20(Ct}gJo(r2!-oRQ_K$~gx6_~&p40Ofe@LYXM+4nB`3-4y_~>h^Ilvd&5GRG<i%xf1TCXL(%26DOe+!~n~<q2p_kuW-h6O<NXijx?Pj_8hU~GNidDWGur{{=;CyBKJ>P53C8YvYp26H#G3KzaKlsS+QLtgkoo*bgkBuF-5hP+YOYjFi{4eF|lP-FgoeZWQhfe#X5hEc1V0l#f+E}^(>HKKXX8E;UOO&wi9n?-*4tCy|ri0&gL8pV4BPVjvJ1Aup5;t(i4c6JK)T%uQaF%ix;s$nID4v0R)vsdDH#94WlvL`Q{4Jx!@S*=CRuS{(Dv16VhQeuuR|6ze|F0t|H<)h1agfIq6TR`v%pP4Evc_bGb;QPXY=+qLKv|_ROJ6Pi6K;`#c5>MEkHILSQU`SX$jzh=)#NV_eBC!uxwts?d&fnEh3cpu^q7mAoqi2qCx4!RU8g!d==FCD?Z6PY4J4~z=N0%Ziav?PJN$XZDsxY;x<($GkmlJ$e&OU<Q7J@AN$W8m6Flx4w}j@ts4TDSLScV~;ti(g7oyhv7=#&#!+V3?J{!A#W>n~h?=5`xHP?+Oe_EL|QZJh;3%&h3)?bT-#Lq6m*Gs|yESUq-J|L<`hc3X7{5cAAYzEQfPA)gqhepceJA@7Ewg~+c>SZR^#|9k(EO?`F43r!Th)7Z1+$>JfWT=z*S(Q*635vdVo6~%7&;l0V&y08?H6=d=nt~j7=R?^6Pod!x;1}dxI3!Qb-VYfIKwuhh;`ncLxuQq$QD64luqoY?Tfa)v64_rb^F@&_#7B%$S6MS|h+k(+uMniYKM03GGv<_QomhAy%nWrgoD`=|ba1$wH_U0R48%c2yy(PdT>APq=jNO)a`#uqq5L^-@~=&*jc^w|Gbu;(xvAL0rYy^7!{=vz(<?d_WyT(U1(bg!Lp|1>|9>r{7?cOhofOzH)P`)wopFYhP_1gmaFUE+=e+Zx%p{nWlbI4YTWBKoi-5?p@lZ2DFl(jM_XCE&XBB{mV8cq7Da6`~$q|Z@44rxh+1^IRC-=2PKe!k8)}$Cz8dElAN$PU^UCON)qw&+>sIAFSYDI&vE!*f)-Yo4{q=YEkMo;zyhpf@$2SituwjZM2NG1c<;OC7lK*MR%Zbg?~pAb&EhvCXNe!gs;0-9<1tlO2>z`XESgPIc?5Hkp`n<s_ATd7Xd7><Xd8!tnh@V4d&3@Bi-yb!?mBT|#TXmsojHr0wHj6Cp=fA#y$)&9vB-?nXG((R_&i!A+U6t-af8@&>CZe8D>uXlb9^wutkeU0$1#y>a2%Szv=0_?)(y^v%zL^Gay2OCu1AdGct{l4cl4s2bZ&@1NP4fNFqC`G?b$NTkOO9=s0Uyg1m&O~$dE85VQy(*20i<u%ZbY_HOG{(RIaV5m1W2LdKJJy04W`J7DF6Mjkn-wdMUg_|C$xwF@JFtfA$+h0Wbf%#SEJv2VK(7)jpj?aXlw<gqBd-e@&I|$T%=O4y8Bic0nDHD|N*{&T5!j&-G)lp^rod?CT-mBPW7H8|pKD4L5P-qs4zjQvebNY`qIkcF^67QM;am;<zb+exb9%(`Qi-^iNaAdjwEH^<a9JA~7(0d**>?tcWvgb>50+|jiW{vzIdc_^A>{5b%_Y{_g_vAb1xkqz2{Jbn*^Xj)Kv5_X<K3CK>1(l6rO0cvbK{StkP5v0d6sd_{nG#eWPsN%+z~b@WF!5n0cbI>F<>0ns3U5g)hQRKK}<2%3>(=_WDmlJA;7X}KCElcOs9XW%XVfLU8%-Jok*XtVE3uM^+0SFi<31m2lT|qW$w&aSc9K4Ikie}CDG6VZ;^IUCYp6uy7QM)Cw^nXvn(DBqO!@+V=Y0`mUY;j+8AP;b(IWI@(j28j4&4k0g$q&UizNle=>v*OSR%FmjnzUWG+qaa*s(bGSXy{;&wAQ9k=_I@-5zR>Jl7f!f_tlQKvnitwJ;|Kz51(iryki^d`AtKs9=RTFlgdz1z|TH&_T<kx7UbleN4l4UQ6@5f9j4w!B5ho(lOJpK-w$^*{z3sX-(qJF6jmB~VuPdYU~(3Ys@k75~;lg~SJ0-G81C^lG1vi!dLTmtyWx`+`R`nlN{b&F^lCeY}Iv@pJO8cG70_#$`qqJ&emX-KlTY1F$Eu^w^i`a&_K_3EOb}LfusFE;x&1JA8d0bumIa1-*s<fcT~mNKS8oCvOuS(|8S~X%8JD^c-F(V(F2N=%q{TNtr-&Kqr-TNkk8S5-1dhcT%gNokx`8VpQYlNzi?MzPAH~TTM4*{0&uVu8mDjBD}=7jZ%nr9&6ggLrNeT*8$=|L(%hCx<c@ynJhwfu^SqlPs-S0IMZN_r;9kx&^WTFMl}l;=tFyFeoC45R8Yy&Cb>)Bs;7dXtBJ!lq!oAS#w)=u$C|@ma^G^2oo%glw=JF~g0%2B?Vw%yr);kdpzr)cc|&t+RjQ&P{}-Dpt>H>H=C&V40e4*hkQx}8<Biu7zma+@W8g<w`bQ0<Lr~Ld)ZWJ1U)w4CM((a19o5e&aedIR$`wN(+0Gal_bqQErKu8tJ46R)H^Mu_MtJSXR~E7;0q%`VG*vETqqBLUuoKx9PFOS-ypAG3Y}+b}9E$;aG}#XMl)c6VfJPkT2`tKB&;`h6h%h(era~S4b!CtOm)rK?mLrBVob|Z=n?iSlW_w{E$Skw#^nCB*sY0vu(C6?N@hoU*?u6-^+a{;d_N&`9ifbo>S8=7zM-}{rUOUDIt|Z$-ucZ@7%Sc(I_sshoJRs1$rpj{hS<j-2NNB}>Kf`YpkXIFkzzye!e~Asv018I?nvOjVeFq)Bv`i!nE%eS>@m7VLgme;8tZhPeHVQ}dtuAQ*O=eV~l*ZyqMlQl@#zu6YQg%*2jSH&L`~10+LgzvwlF_^PiD;F?uM_&ZQc?IXz!RjFTt}IV?M`=>%&-56E*9%ex~wuc&Le<>v-)45FrM!U1_*7a5_vRrROEnMO*ye3=$00>g>DROl0>E#_9hd9oV}Gr7lLG0RHnoOL6ex_D&2dhFOBTg>gSe+$kh^?ldpObi!YxJSbZ+6+=R>B^TT^3*^&0Md&}TeKto{PykJ^``;ph$d1TEhS^OLrMKBqa{N5cwJb&j=;WqOJHn?`J`^Cpq>o1(Z-I@N+w0t)hK|iRO2b&35I1uVT^2Xxbo<p->{@~`cLmiwkft}dQi4_zD--b&m)}q6Sr49lg6G(Yso<JjrVzh^LS~jk(y_!Kse(Z1$aLvvcJHVj{`t;zS$oH`0k`bH9E7;x&spgf2wkFH4>D~74)0NKS@_>!IwtlH3Ke-XuLlMIg$b3>T<MicvRT2Cch}c6)cQ)3bPsKDhtZ*>@=dt}Iq>F`#RgY6Z(QhVlkDnw(OuTuK9ljt7xewH55CQZtbc9<-1`(VYe^X)b%S6LV#O7lbghkRDjj?W`5$ygG<ds~Lx$%%W-LH#M4oNaQgdzx~jv@g3XLd&Ko>2!|&jO2MVdeG-5G}5FFe%XnBBiM#VKp&6V|N)I^nArHAu1PZge5-%r}Bw(W}GdaM@evaa9#pP_z+50kRHe8H9OHbg<ogO_0>H_7NJTi!p16-&8hc5O22I2&}|aX5b8mP-}_8y`?`X{piu?nEELee(^Z^?-NKC08f0Hrbuty9Sn9i89U85w*g~r!k9xm=Ni>%dZg`hOFr&?R@OR^ml0Lm#EXz}B)qo#a>!%@Ip=CLH6%I8t8aKn3c;9CMoa99M>=)~Mu4?8uZOfl6GB`*D$^X?D7YN1idqq0HctsHH{N4u|ThQ#h_?2?Tv*H)u0TAUQhs=7$x}dqd3eCd@B0eP*_7aopL?xx5yL<L0fl3gyEo6=2_3%<m95&0m=t?C&hpt7E5Mh@(NG&~fmM0N8C43dw7{yjxTz~i>3)4%5HlaK&;@)xrRNK^v8%{dMrxVW*t2kHrpPdmH@I>(vP>WlF!!#Q?(<QTszJOrSj^bsNqVIB}LG5v?Vqm)$IizdK57~+zSL707K8;dw_$wRvA(xnK<Uf%Vda;i~bDWMLV$#Nc6ra4_F}Km)Q5fscc!;ScHVyW+Fj&7AfH<w6n1nbr>_V>jqN0nWsFK}{A>#yGML|yR5Q3He_`7@LF;B=FCZbbl4E5lo_r?dGVm(VO^7ATWo2J~Z=PYAPht44Fy5z_!#w}>hOP<`3MLDM4tXj%V#&Izor_*bXVa)l7R>57J62K3;mXlKcncONvRk2)r0jmFjz9Rd`(EiR36(K{yC1BPKXw5zV6IKAI8Yh=mn+q~+wd<t1N4k5c^LZf`p=g@iFNI&XV+cNcH$q7KuP+TL(Fm?Yb!tg7rRR>Gv5s?PX?@WHayy(&hJT)3HD3xpsu}C%(qLA_GbK)hM~5x*4#Cc)AYs&EofD5a&P-EjjXX~uYS+UW<Zc4U7QfpoWE?GvxWGEO7AB7CVR-F4wLF#6NTxzn4O&031s4nwsx^8$eV;PMyH8AGNzQ-aFk;U}c(#BhotDCaZOPLAn8<7V0(ED(336W;;P@q@CIvD!a*y;19xaJ|HGHB---+B_9ffXwR}%A08x=T<>TIBpE8aZTk)tvzM1`)F^vTBpD%0>e^;UzLnMmSb3n7iZ%~D&iTX7{+8?*Dp0tw=%=nuWMmOPJf)?#BB?Y)~^BpsDi>~|!%?(rq0fp38uzo6(|Eehu6WlUb2%ap7SEBemW;yQ>R-`7}b=kzWao|^%D0B~(F=lfw!eZqt)3{7dgYj%N_ULrfS-*(1p`UI^OEA{B5Y%Re4b5bq23syK1>8NeWDHP&Gc}q?z-pkacZ7YxQE@G2fE3xfrB|5cw1U?1-99cY#GRh8J%d4Z>5BfInAL-M66MIk?6{hu9*H&Or(79`7VV<OBr-bz!D5;aI56uhQx-Y>I3L}=G-2#aUxVxV@HvxCZy=`FCFkJY6pLi|{qRK?0F6gzE%K`sNm9xlmLrX<&mXQA*?{Cj-PpSDvrDpFZGWq5u5orNd>=03kzjrElDb>b50`n;~dQB^J`nXbubiGo?iVz$<{2PWSyII?YIE*-A>F)^c_gbKss?HCen6n8O!v=yY6>i87BfoqrnYjC;qCAOgT1N9z-kfwjS{VN|6D&`rPfp?1k8?WYTR#@1#F+bWyCn}ub#b)s3hr=GHl;$J*gIvPop+DKX+R#JiGXx3gP*Q=xc1|S5$VL=C^;-?PE|L7$8#@m8#d{>T14WbPIL~t*KEE(_A+L&at&>tN;q1{aspT~WXF4&8IyDt@OG^0^{v9uAj))Fh(ZKK%v!LF5F(pzcad`=8bt$GHW7u~JrUKOl_W@KAgLjN%h2sM1UWRg3OsxzG(h@wHJ;Uy?*Sd+3AmQuU(>`e)o8G<@^`A$=dfvk{~7OUqGN+Wvp*qLd?-CCc&9bf71kA5O_Xl&@1@`c4)d=@gx+KIsQFy|-P#%E-?UDu78oOc0j#-u`gtqFYyAZfRQBnR#Y&U5tuACSznnCCEY)jr$k1khH8Hogco<liyU<AjP)Y<fFTU|E*%X9i0D~P|6rXK5{c`4_i<U|wc}$f&C_vCh8U}4KsWh4oeH4O&x0Z5I%fMJ5qc5_+Qrzltk!?fExtLbC+Z&wwkOVPaTjhh5UJ_(?RF#g^;6*^}ayS?DGG(c%quA^IEAQ6vf>LBcy$_?$5Z-o5QK(HQ*C%_-NxsD_G~zo;+V?8HJ|r>dU@@qgpEh+!@WMZu>HJe>dI^XGV~V=9ci4ho<#v2s+aGW7@bY$McjnnHmnCB&D&!t>6No)P`2V(DiV&3;2`l1`c^T3y;*lams|RLU$*E?OOYq=|Aj6%WPkXY;jX3}-{M1I5l5gUOvWaaH4?b8U85cef1kr<saQ8IHHJ1Xp*n+m3S0`-2HfFTi&2(pVawzk+L23su@})qAZQq#<YFOvA&aiTMWKB1`$wdu=XqXetFi`$AY)`Kc02a&9RedEs7x^my42=v*tK#wjk!GN?mkxYI!!N6{FCf}1=xj>RU){jxh)3f11Sf0DlqJaOu&f;hX$~r`qA<h&*P4$?dz|^N9gwd@+S^|lsHuiWk1d~^v!?pzfM^_n`taZ_^jK>;u&E3TH0!`vYg&Hwv6e`j=fd7I>$Lt!eyIiAS{Py62-S<WEl<94n0zTJUD=_use}E(xL3uzYE3bq0&C>4bEE#^#QYw4q$#>1;O0SzigG>oS$W6_aicEk)P7S<(yldMlbwF_u{`R~0yr&3U<{dNNBt7rnqdR@ks$5A5b3sU7my3>z|-tJk&}xFwRpV$-6xl0hK(ll<$%bDUkb8jL)(nP-<G_O92-M+lA+MZql<5k3L)O_^P{T9znQ3%x;qcMd4&yGtNVU5nIt5#0YQ0o336+;c!(rKNC3IZee8XogcK@~OQN<<00Z)jmd7*?HT!k*wa)%jYqEJAWd%K{*&vUGhB;0w9{anDDg|ODC_jRkM1$uYr}ns5Z8EcTcsx6#Xy%x};Riwcyj;><)$#d1WcsOK3hbLwnWEF5(f7#eW<#lK{E3~Bq8Pjg6~A46;btMAeRDPaT%@h4Z+SvbsVKyA%GJ|Qg4R>D6M&h^y+qVT-S-E{B5Ni20<ueEfVzxNJdemw#S<yiEMs@C)}$rdMXT;q-!LOctX5Gsmd$Q@MIQx&W5?qrX=v(>Fuh*K3ZJ&sPH#eU)1hhTZRs&dr<Gt>1)$=>IZO#aSvQO(An$^K(BG5D{5$`%h(5OCui<iYz5%vjAJS0-Iz+G8@GWc!QH6@czUQ8;<U80Xc8-vqcmL{(I3OSVBkY?WpHGR^a;IOTq~>7Sj&+cCvLIW$g%2Si`0AzhL{DXO)FFx9UINozfV<17qUllSXb8(k>PoTcV+XrHYxS{ey~LoO&p#&V7c%>aY+8`|$&%iQf3>DSxpz*VC!BwOZ6trp;ICAKR&DdX8Xt#Vulwp2_|Kb)wVgg7uvVP_>W`jQA1DT!><nm)H%qG$Uhc|In8?k2*^8G|*tiDl0-0egl3Ej&iSYUWh{U$OsA)VMp&I;!9ho;C<71B_Jg;7rC*{d&vMD{`0?Q0cFN4A_eS^j2^=(W!$uHL!A$zPJVuzCd%CYH9NWg0TZMr<D1~qog_Y1b^Kfhv#MKvq9nkUL4J7<T+D|*!1;^+vXYXhfI-&<!~`rTzb2Pl(E6^NowxicC#e>*{=*^DC^7<n_d>RyIRFA|$xnP2KSGe{=eS*Smq{`rgmfq!;p#yjHSj+?Vhmu2cx%7th$qC!6|{%O3zxW{GY2aBCXL)9ip8FL3q8Yep3B$=t1Y{=h0Ehp?psL%MeD*p9MF;_qxgZy~LN9IRyaBV0op#sY!;VuP~tcORg(=_L#hnX32ruR$qb&I{z8zl&S4%g$UhF~UAs##<uwSOADR5c(CFA(6G?VlpqZ}RkU-LB-=siQ<26{_IY9!vzI&0GI_Q4>N0r(W-00j<T9WYiL4wP8~(j!IpJ2$!t4t)>KGJjVE3W1@Qe>@Nt8$^JN6S5|jz^82(+8<6Q7+RGh_Ub0|TIjxue(}!xxwPycuHa~d5DPkRzJuT3I0b8Kouenmg>bzLt=LM|5EK$TUu;i>CxS7|acZ%;!cmy(Qc?sQ3*RO#|WuRRUtl?h``rg3R&f-owD_fdQO&CsNn<><Jwe{1o`>p;pY=|Jk_Vd90QGS@Ba#=AS7d@o%R$hi2@r!*TPwS$oS^G8bQ@O{-#DV!7R#0c(hMPGJ|0kYP<b8Mj?#K*Wz=MeMQ0W^!2VK|O2w|t1Yfl$z@R0QW5rGQyr{fX{9s2V6fhb_I^EEGpQVH)|Pu<n58ZyB?rB#sSlL08KNdKZ_tb&GCaw8ASiZCE}n8|R4RBBPuRjpYEao^Ix#GH{{G2Jak^otF%m*TLJG#F*`aJCJ>s>N7Qu!CqIei1gUOMz{D13VS~>MDV!LnAj{lNBtthHfc>5i|1DoE;3+8gAb}eDf%>4JB<oE#osB1JBtc!d7WVkL+>nUI5Ht)fE!WLrO`o#pJN-Yck*1r)qU6O{GBaL%3^n*i8m40{Y`5ERRjm1RyUN{n%H29GA#39Ti)Vx*-F^@E72{VwGNlHVylmM#E9335hz|Fd*01#<ZytHAIWwK0wb+4j(SVON)+N`%jrrnRI@y7l;o{nMW{=4a0Y;YKNA6&Xe#gpMz1BXWy+p(gM-ZO+&X-k#Kf#8lx&#SbYc9xTJZYljib`8+@Y-{&z4sPe%1L?Ej3VBFK?xa9WAL5Rdu=xr(=&@{XK1Na!e#BmnyZS@oK2D(A*y_G0%-!ah>W<O5a12B;+3H^UGt!+TknmNzd`D1Q?XG&-aBt~(6MiWdx9NQZNGl&+=Z>CW-0KCZCuo9dtpWRc2C@CdoRA2Fv0Wjk&P*q=%@MxH^#@%483$@-vG7yYLVe`T1pHXy=E2Zm^%5HgTg3@E^%Kq!ARr)RY?2Qs5@nMg_O3Oxro(Xl<o*qm{kTo{xaIn>2~#B+|LU0D4N>I@uKm(mulzR(Y4ieE+Bw6@{z62=Ya%|by6Bu4&V;^ltNJraBC`A;C=?!B~fGJX=OBIw_kU&e5i-O3#eKCHXmsEu1-BHMio8q7KA6=xZ5T$}b0oDPP%(7|t!!i!r?*0tYtG)~ndHw|=bMZX7IS&9?m2j5LkOZj5MfP`_5gMyUQ*oNc@LOC{qfJJA;C`OSRQGoq~K)ek2#RB3Xkq`7zn*WA%3c!{?w{j}%XKNne6}5kk#@|RpM!!1b{if!Py0s^R`|ugg)UO9=BmbnNjF0t{^3s;0v}(wI454=*#{>WM6YXw;&kfd9^r71xP~3jzsxOVMh4X`)OCRIK<*lXvtS~YxQdrHqH%}nS7Dh!eIPeAmQ<!Z@Yq=IdszWG2Z?O#Xr7bTY0?AQ-0Dn~_5yNqv2b8#IpLfBwVRpA)G6S`ECsbtcEt*B)f5=!F?t6R7`rcK-Uko_mEQ0grCXSAxsTl<?AhkC|JRUNBQ=oUwgRB`txY4!YBP1^#Ag2h$uILq;UF72tnoqDxP+d7&zi;7y1V>{FdKJn4R)^iEqjTXhdlV5z3L}DaK=IB<7t5$6AQhy6D$N=>;p?_9v|K>@0uU`tvcYXmPuk`%?+EnGKiA)n2gYX7oDOYct{=da3A|e0roobAaP<K7$l>faCSiWb$(+=UU;0nO#1k&V^oK}XCieu8r0w}r)Txs-8m-aP5`!k%f(i|FtrxEX*6Udbwzu{xuQu8Zl4%YNw^v8rUFmEyj~Y4XdBj<O!CH_t0{^6f3O?g2D=cbWfX#`V|Jm)vabtN70@RT!gq_ElTQLc@4hOmGqy6_%mKbOF%OYqU?=ra^0!W`_1_?dTG{dq=>TED%(;;_>{)8t4UbkDXK<G4ftsP5t4J?suH^PyRm6m=i5MvhVyzJ5s!=h-gf7iLo`4{LW`AKdg@5UjLMVsxxxGB>f9&#imPaWE3zP^sw^0pyV-w*ThianjrICS%~PxVze&HWHmk2`qd_^yFw_xu@~&)c+~kNBpMMa|8^E_n9(>pjNYn4U$>h%Ir8S-}T+r;`k~y}_9B4jj?USe$Q4U0KjzSTB3ROQn$Vq?FAh@O<rRe5Oro&h0qo%!tI-(5|SkPGW6AaYyWm)n43|ssA8>ceg<|gl*yeFs%K{ywiM5jrUF;DwHC<%=gdqDhO^dh?}Djf4p~Owuyy7`mVOd?qk;{rb$-aS(=mw$9@{z^CHw+zT2qzjXeuW7bMLZMqZVKVguQl28p$71jN$<m*$4DId3~pwO|<yD7b_~`9Pg%^;V7p1SX{I37us>d^a%0$W}d!_(b`S{l^5NzgD~IHbK_=Q61z`fXQBa+n@rMFXakyNFIVARMM-#vI8^e<~Il=E7=9KHJvz}O**7e0ba312R?HWh^A!W)yBJL!F|~cNKYStM^w1_(7dIP$Y8Nrj#(cgrI+9ydxOOG1_Hnr`XJ$Mg`AB0f(0$Mvo=!!8qxyutr;5P6p1cp?hu!8C>5x=a7(vrq5}Y#N?usE5-DsI7=T;j<Y4s}rAsP%3<0$T9$iRBqos~v`&m-@WspResGC<?em)O3{G~c3v?2K}s8&!5o-eD$JqT(bruebzPKV%IWS9lf<VGz&;}XUEId>B&YAO%Z5Yp#6RNZU;>Vs%Zrpx`$?kp`RNNdg=F&kkyHQo%|zZg{!EJ;!eeZhfz+zAFR#qC&vCdfE;gCEA`WX>OufR(gAN#}%q&k14ql&Ao`3~^k4W}iS+0koV7;EuL0%?v91$niEtq>`@GK_ogOryIJOLK9Lk^Q2hc5t?z*j}4vJ7#K2<6N-A~Q_9#A=HED5-i`=i0XQg!-1wiTr~oXM@f3h?r4|YDli^Z%G_-|zuyP$g<H$T|2;09&I~}npoBa?`99$gLbXs7z1aRaF60y%&IzWDr*n<#3Y~PTxB>^Ui0HYPjr~-%mTCh}-7^{+t1QMsWr~qNJRDsZLAz@H}I7*uqOGn2M)~6(pCP}veuRz@pWh%IQ`SDesz=i~xp**$w#W%dj8;)+bxfC>KcH?w4ce5-R4%zwm8$d`wyTn7S8fVe5+s<Wz?xC9@=m{yh`USz;RC~-ehsl|H?+m|aKwQ1(YUwUrQj=xBdc}kX{3Gm>3wsFN-*BlOBf8}#3&pOo__+o1|MB{eSL@g?AvW(b+7wa~OZI~sVme4gn;^jy4hBgx)*Ap69rYnV35L%b%@*SQNFr2CekndBdDRf0vJ3Vo5J~uTRhk6h7+xk*ZE`2AQtXC9Zc%8)FF;bu04#`(0gE54_xQc<D6Ro#+?T8gRSd$6{Mec$74NeUX0kubOqTu^0^-e9&T(`|U{a4K7|MtebM~cIZ(s(oE<O%d^)9$j4QuA-1ju8zrGVQrBS{T5q9t+re?Q5{o133u;MHU3Ib<RrA%!Dg)dp!Wm!a*N6ZyrKL=kLDvJPf-IQd~3>xZpA(NtEg`SYbq7qW2z;5~(6sMlxLu?}m%BEf3DxCh|Uds$OVZ?Fv=LpQKO-{*JPmSs8hc~>l2ID=@L+7M`@#KP7|^CU8szXReOqS;6exr5-(Sc9uN08SRH0Qp#D_!9VT{TzyKeHCP89!xefGnOe(OPV8WJ;EF?beGg4Gf{w4pYSt}aKZf*vZhK>t_B7vT_%o?gOVuLD55Gk_6Z(%&>!9a_hxZnBimGi%8vwT7ZX1WPbxV1W+*|zar8v+5H1m|{J76}vvQRIwgWl9BPOMirB@d!(@1}yx>;9K;}dNjF>oB-_o%_o-WrIuJg6$S$%uy(hOGQ?OQiN=gjt9WGWHG`3oHI1H&~ZKW)A!*cr$f;Mk*u9`OgWGN+v+2itQ+0MKBA75Bnw8qr;13;YyMN$#${+?ja%55*~QKmlurP^bqc`*dYvHbO(H{mgf3F)H028BVu#lG{ZT@p2D2Pgxk<F-*_a=PPsP)!?-W<sPn!!MJ^T-hm1lrUpB7h2yhSOva(0+6rqfJ_RAP{@}MfoD(S;8AF~QmUFQa58Om`e;Bl`POui=}rt`4FS+E(hKa&)=2^dB{odL$H6E_Uu&SzD^{cz+OzgCJ7CZ%^oyo*|Ik6>6bvGU_v&s=Gux$a<w`chZ_0Gt@)HvGS;MS>a@SCB78NU7F7llIX(=lVKptGIpOuHtSV4bUAan|S<c@Bgh74aI!YByt}0ExP8p^Qq#e2g54jR_w0<L-VR!NA4SFu`iZAJm#q3>44ZC{BJmO6Yw`REWRzF(IxE~OpK0=3>6`s>e}D$N-F`(>m4~!Yp5YF?@6t)&WeQM0*U8*qOT|oh;PTkfCwD*7ez#Bw&|JjH%U9qu>0LN;vy$002e0M8B`_yD2fstXU8(H9-Y9-tJ;GXM#j7;p*tl2C;oFNVpKfFZL%#D3n<_OYga9_fDPE&Z}N8c%O2+hEAl4qn1tRiDP9A+qxJ0(p>IY~NGkPWN&=3RX;JmKz0+>B>)w&$@R%eIb)M*7-8R!iCX8%h2LlcIREUD&wW*8t>PEP<XH*97ZpG+Q&IL~^jY5Gh@hn)^F)^8Qafd^JV7(H_s9+aseH;fLK$H<Z^Er)7(`UIGDTn%9fRH(7((QRgc!f3r+(3Z3ZA85A(BK&#s3~ZU;finp!bI9?7m^j@X(5BRD<eFQKmeB}@T?eNpk)<0up({97$ywTBALPVu?&c~nQA+jPFiB*_bK425e?s=Jg938I`B>iR|XZGCDxx@o<B(K=uaxHRSKoIcr(DsRl3b2ziR~X;}M(Bq2eFDgP~P#H*VSto#hu4lDAj|g9?C2(?5C@lXZ;0V^(jxzlh@`wSqV#l01Wi`k$49<R~T3Zz-w&S_&<drC30y_y~2Tb+7uNFts{S2L{)(3nQ@_C!icDaE_pY96nwMS5Ty+eq!20UqmI~u)r@@Q+JMekAoqCb(s%5{Ec9Duklf2xT}DNGXnWoq_V0VMj*M}15?N6FsgO}WIc#!!q90Y&$s;miyJnUvkGzkz_mJ?M-3FcOWMGR31c{?LV({7<TUg!%<cu_x^j4FJ#lain5x4H=xt#AUpzb3@_ee;7}ZG&ZI%;vm}^jf=0Re=qivDY(0=+YCrB6TEx+g#!_~q}7N?Es$mbg@xyV`PA&YN5%r){BNu6n<OT<s%AVa`m5NQ_C8D>F>5(;!_c@k&qgG%UF1UZAI5|X8S9+hjjrr)ngtSw3)z&XFWkVEwyQ3NmdF@F?-*J+s&s>QL5^oX#eG#}x{eK(u-3yZeBSk4Cs91J1Dov_~{x)bq#rvn`pNAb%%ObYJ`4T4ypznm?QmtRgz3{P!r>qiUPdk9|w{bF+;Ujp6i)GGlZl@lANiGLTWv9Lr&0ZbHNvn7R&SBGJpU<f7Ly{mRM^%HzmhDy1(fqCt-N`&pUWh*3RM}@d#hTTRve#ZI^e^8%*4BU0jSc)GY&hKxW))R?U<0z<HGzMay66B+9I!G$<I9R!TUCI|V6y5JZ>tFbioKdfrl5XZ;#$3nR=1_}LwEs&HKN{Wr%&wG=2!{F!>c4mOHOJ8BUf6)<KP$M<{Gg?#_a#w|sJo5eG9YXoWdbXVb;>f&wnwXV4&jbo-?Z;Vp8^|DGP)3F@B>pfRkoOZhl+?|!^M3%jnd@L3!>q}S)y%8K|Dz2O07U59)#2Ist0F&sG;_%V;LtR`NrHbZ(XnXC#h?bUlVlBUmQ|-rW<z#Fb)`7?Sz{(+dyKZv<COci=-H;BCjU!WhflK(4q96U1E4k26(dg@QHR<MUjYR$>4;FSXwl7I!P5-3AAXrLq_0(FD~o_5g=%z1M-Mcc{aCRPe?F`c4W($P_o->xac4h&mzG@!oD><#OjW{_2l?%NZFPeGHOpQef$%Aumc!j&A$5B2egNXChL95wtT?}u0kx6J&0<LEX5jb;5?G5X6l1wrS}j!%?tp^g>mf`@=7hs8igEV$>wB$SIF4VA<p?kMM6n!iDcM->zWMEI6)<Yb?cgo)c<<$X#kQ+x`K-ZSw{3=s7JeRn6CqsWM2TLsKcdQ<}vk*^7X>VCBhoG(q9u?e_I+X(`_#3eWx$n(BRV3L5LZpTzQJ~*DFg1x6=*<J-LD=XMvBLrI2D2ZU{U%FDy!(tD8Y6*on~@7^ar9B(8#E;zf3H)`>JBwZp)PSL&cnu0U{#1KY|;SaGRAH||;+VKuglQBW!6^=^#_F_}mlvRgd(6Vy$Ru%?bnD3(#c=(O(O(L~4KD07cOva{kUx+wRR`<v{ZA`2z?#%U^l1HCzagY;&cecUH8)*;_V;ng|4S{|pTNvNfxp^EU^K<{AZXloVRJvJX{n_r~yGMJE@{%>-Tp0weFnH4g3luI(=9#p7!0_`6W8PfR^j42(%6`a6TAMt#{y+`kjB0UnY>^G{IaXbpnF_av*8x1sT+}*lZr9w0F?Vh4#$$(AXMmIW|JXEz+_=v~{+JeC61o3ATD%u4<0op*QjFr%d*&a`WIm(4SXash3tV{4EX#u2IP7wvL&DkT_N@baPV-h_F&Nf&MhxSBKjvYVl!mp7%OevpxdYAcUpVdLA42>54t5ivARg=Cwm(wA~tPsWeu)99TIG49@c1JUV1Z|fu^MWPkJE$Ot!^mxS|MD_FE{9RNa@PA$y|2~j9U82c4Yc5Ews8rGmi6aAkv^!;e^PlYloh!|lmhaZzY+pPquGx0Y=U*W>L+`O2i~K)<x^d2AB@1`^!BRZ^U6x62?7mWIL>dVDWBf&7%-P5wKMlv0FR~-LtW_1KOL=Fe*=^DxK=D`pcTe>I5-T9#p+w>48vf7yU7)&)oFk9=b{fNH2aA}Zkh`KHcYA(df+(6Q@&&;+(nZz{R=eU6I)}n{~uY2lG2XC$eu*n%vsNR=Y1wAA8#9J>#ySkLZ50QD?0;1YmwD~jjx$X>t~hT<ZvLXOL}<Gu$SYDWKYZub$LPWrL7t@9YlyQYUA>nuN{W0M!vwVV)Nw0N7_P5FTRxG-Gt@xi^*xTd_MZN1ePmo>5a_K0ZNyMT+rSlZe4CAs$Kf<iwMccB?+bai=q4Q{=onv6XgnFsZPVB$>|%i6S+uPeNHq*-VIh^@#g`D?CDZo67F^`KJgsg83sfV8tC8_$@$p^mqMmNf2Lfcb5l3z?NOyXJ#txb|AcJrvOM24cTdzokN^)(do~Naj2Ur78DkiYBIJZOM%5@n`T1`egu^p>L!dXWV3RK0a~>Xc`GUOVH*63UP0E?ZBVa0-xFD*}MAYK<LdQzKI(f?5=r78!S}-vC0h5k)cM((9@>ddc+~j=Ar58yUp%4b1OVEt@guUe1NCDOGw8k_XTHG#@r@?!~h7!kR<}{3iOq1Pcmk-bkpb~j>l(mm*7-(a;J25EyzYBp-kG4D_hcIniNc)!<?rYMDKr{JTkQT8{v8Mw@$s%;7LwJcLx5CYttu=w8eNMR85viIem#r%XZ<6v(4zQ_iZ!0`*KdDU$soKG%)Fg_RuBTcM<wq5)mwnWuC26z?G8E+lZ#p)V_h<lEh#*9kxs01FvGxYUlLJ137Y<8Gj$NwBL(=~AtyxN7-8WJ{C+DEf;yMM*3mTuUBKLEY$z#%%a;G4aM7T3JLGIn8C!Y(G9586$b%J+M#>3EP&2l~ou<i=+C_KeH7mu+K;4r)al5-VEWr~uCbOB!JSm-iCY=UP)k^1c1z(cw|;t>J81ibD}mVf5;j81AU-Dd>y(KDah=*Mf$0J8wRysj8B*@XU<C6C5+&QLgs2~mKh<N0jTaQjROo2&a)0-N+E@8)-1EPgvQEChnZRT*`5es&n;+bW#1BZ_!cZbxZ3)qAWfwf$xS80hsqWI@HYBKYv6597i_V>~cua|oKGhj1htqwd%mdPZdx=D(KH2nMV=b58@{Hx|KbUm#Fv*)Hgb^ndYXW!PG?N1il`WIQ>j9vi@PHTE0PIH`D#&Ri|m?4>nB1kbGBa#E3U68Su7sMdy&C0rt6i^bMx_wDs7VmF`vj9#BJP1kgrssE4UMFe!+a!t=lg&NsK;bUn52%p->`$Tp%wG5}bmji4kfXmqDU$r{#?9AJfOzcKfend?I^0p4c50n_*l~YFIBX?@$R&(}mcz`9wWRE3(Xm9R$rJls*Ghc((beKoh8v>_z>@0@9Sf&bD(B2?p1YOh+t-RHJH7st|5+&1&!UPvc;LhN~sLejeHq(sKmuW&j$rG+Wg6T5hp1KLMLB^8T9`~$XvHDj#^@r{oMF!D#hJ^&8?LD%V>|ZtlESKw}ec>8MlxHEj5uAJt=p3ZJ@EfRp&qThhM+(dY76G}~iiU=G1gFw}BIFHy%*~}_1b9`7G_>@@lRz&7@QBe%uBAqfYpfZTrX=FEXn(K;fzJzW4R%QflN0npZ#WIX*r-)c=!~g<_!Vp}pg{)%g>%GS5B`~Qg7XLYPmzmyLl-fiPkxo|#l^W<HN=OV)j>Ya7Xj9D6JrMc>eq*Cl%|-7)uWgQGUR>pi7wP(h$f1;jcdW86wx`>qy-A_wEq`mtaAE&)>eN+>NBX@2qR*zr2_faAyFH{rDsWx&QkK<x`Q>wT70m4GDaS^PqsA8anph<40)MqyTVZje@W0_`Aaff6@Iq>Z9D{y6eGy{7(Z}RlxsgYfvsj;lf+m(Zo+nht-VrOkjoXUs2+m<U#pa8fnAK#Eii3D1R?^^{7}sSmT97y{=<~2S<t+?YB4#AGCGvD0r|}pmYP`hCA7z&A974}@&v~NG-Y!2fsugFFUE6MIT|9QbaL8%M9{ZRd!t6$``An=2n@ha?HWG(dqw{#*yN#L?+^!W)l2XM;2(mgjf3z4w!FxhV|+GG2+%m(p&@@0Fwkz6`QHlBVcHOW#i}PDOm){{Z3CdCDBtX3qA_-jL2<ulIPgU~BX982i)hxUM>{h(E*_urDGYbA{zCa%H{QJ;47wxS3xPSiJ!3(@3J~ChP8%b4Dnb~J(G9!x@}jkvUie8lR9<k9kxYK|tTZ7%NIcVWcrPI63w?HS&fNDhQ6izr6}(KK?c?;kX}bdCkS4+;1FcD-D=*#RMI!|gO?;%KiF_b5f{5&GDAuIQ+*>L5<j|PA#hx{d54rU8Q3(&%V_>8CsRirf56@;pdRPnh>I^O>L*;2kbjd%B14gN+$|l9T!WW20LbZ+A<$qoP4XH?c?dMZ2IQUOKqoolQh`X&F(^bo2yIWRjPU_hYzz9!DWzOh0tB0nH$4gC~F88qrMF;+U{ouJ1`DRb<*`T0(2J{Wg_g?bwG>Tz@{Hma#40FA}#sN3ii$+wE>CM~s&he#}jM)^Z#6^%<ScyRO%beB5e8MuWDr&Asd3N%j?SdY$wBxF8Jpb(Qdvna`DU4sATAmA)M#;aa!hUIscP4v>7>55Fe5}?s8#j~TQVmUN*VR7?7xe4JW&*rVS{6&00W-Xjfz*8WzH^oxgdwU(0D*1en^v%N0lz^qrOYVG3K%HuzSS=FrO$`?ppQH_)LA<tw+W?HlYS-HD0`qqHWDT8zbY7x(TUXTR#FIWph#z5-Eg|5yn~A&EcwX`Kieuf=S2tPs9ASKu>MhMr~vL>frc}qh0DgQ(Cl;slrN=*(XR!+>HHcvt+jn3;6AxGHCzDYPNb)OgK`}s0j*2kd+*x2%3L>RG2$chJ?=o1a3+FmG@Pnvd|l8c{)e<;>H*WO>u*lXwTk*(FpX21gWQW4Q8F!0KE#v{;0+Pd<uNX~3D6H=7DP^BP>;7D9-jwU9BKvgkQj{YGh+!qTY0ZgtAdrkUk97IX)SDPciB{`yZquCTP~%m*bOy`4E?1G56Xs%O+EJGKd04*6&&GXr8;C^5rz^&%AmtR?~`@IFb}VgU>__~vD6R$<eVbwsts_`QbnYqHp{Iwp>blC5bMCWTEYh?p1hKIQHrI(Az5_3gypGpd2SLW(&sfH+6Hio`nXNxOT#;TFJb>Yr(K=Px(Y)4$WcqWM0z);diT9@ig-HugxUl$W@Qk+XaLW}!15ahPHM78j;8InO&su5J*V_l*7R0@w0`zw5L>d4Zmm=i6S4>s5M?UXr0a*70?SwD7uCMt9_nvJ2A4Ay@fsMy4lxqs6g>RDQDCV@-lI7tLn|9(ShkyZceiTK94hmsW6Dorr{g@#TXMQ#q^3sq=zT<9!-1PVSjKOHjd=R`ZEkuPs8<f}sZ5VY%iR7A(}iZuHHw!pG`IzGjZl=ql(?(YwI~#$DaDC>F%`7hq7KVGRegawriM1ZxG1^nDy6xW$RoXrQY3geH~IU8=!lZQIja11B@!=stn*Q7=(8VLYkNznkLIJUS<Djyo|ub?v~fn!AsU@{;8i`j8GUY2rC9`t&6n9cg?m2+kF(SfQ$8oYuUdPo5Mho#TA>qsC#2O+)>W$pq}-VyrgZ>+LuOYS{Y{A~AQl94csMFh<N1^vmvoGst5sl7cbN#Vp#e5ufrnXNpHNHmG8f(paF<;FXakeSUZjWAAThf2;3a4b7piIsT}-%x6IqILd^3sVrD}8W?jN>IREv(M;>FI}T>I=a8Om}z3Lkhalx);CS#0dCiD9U7$-YgLXOFu#i<oe~$IOlJAUrJ^XHO;UIrMV)F?girMdh8F%|_0xMMMj(Od-DG>N&2SkSsLseOq~Z%hmX&Bb@N{n-n2r&t5+KI{@cNIBq0G7dq)dwB-{uUvN=BRo$V>^7gJBGWK(>MXNYF^L=0j<{gbl6Ub!q;t4??9t<ZQ_nhe?$zi3}R~(r649(LpoRQ2Z*i<Ax0?1TGu)E@!5E%~{TG(R=6?N%fn32_g=X|;}xQhR|GTC4qP+1};;I+5L2+}zs4O#mpadWQPGiKVTXXj>DwwF=czb4S=xF7D3fwS54F;xqKv3y-z(}KSw0hRgITd?q)YkH9pl9v<yCyRaXJM8C%9WssYaBn$`g`;a5fuFbUK9E3*O}n{5)V?w^D+~J=aB`3kHdFBZ6O*zWj4MmPxSrC~gZ(j@ea(={A)oX^-9=*+;DWD^`e2P^SPTTC^Xy|E)|tBCRi0vQ@-z_lp*Vt>Rx@FTSOceVYo1BVQp(crUpRc2&4{357gVYgFh$Y8b@rz}0~a*)GhNyri05h8*TE5(gy^{M1~PVxVFP6hAMpi#-Jch#7(;{tdi9|quke%Y=T+b;8bBfZGEc^XWH3_ghuwr=D>MOqa_x&}0s1t}AOJ`eK}hbaO#O!MC1F2pC1Zg&I9c5^)8kb5SWzX@BR}yGlG+eYBDqjrnLJhiaZLPQcD)4MNF{MI&0gIiG}fC2A8F?C>>1FZ2S^9Pej;_U)t2{90?*>iUGjs9><$6zujvc}3+)$vlCs{87V&w~xe;iRYMqac=De^rP*Bk~cJY8UU>F~kkYpCH7}-4=dwtIUG*af;PMddnhqgag`Ewv1L{Aqmm9yrGKsu_6Zr>ZY=w<7cygEk4I#v%*6ABvg*C6)QEJ4rgMkdn$6QzNKnXwVAe>zczt!i?jETU?7>Iunltdv`Lj6tE6G0@1LuN<@Tpm2ZwJ7^q>UZ2f7Mo4t{(KkGimVb!VjOO_?!}40qX>;VRFs74GhH5tAWSw2qp`hFv2?Ku-xdAcFv3z8>X~KYgF<ZB}Z&^)kniy<kYC_EUT=hwfdrj=!28h)=a0$>~k~~BRlNR;!a9!RXqCTA!CBPPlr{a;!+gtC*UPx=p#B_AmcSCV)t^Fl+{6LU3IIpP(x?ib1xgnT$+LOqt-w`X-dS|P%cS@LuU$o$L`UjYu69fPN6-4lxMDTbfpWSddw<MhMaAo)-bE1%}l2}TDqlZn<>N=Mr&{c%c5-gXGyAG^p=lOtor-I-AvpbG|=?w^^CPDS_Ac#7na%zz<#KXRW``g25%Fn8WDn#W2*8@eh@9!Eh<-tPXA-*_kmfNV*Hf3Y0pVc|p;qxxAhkK{AeH+bBf)Gh~PcJQjHym{|k_#61XWJz1u9O*cLX~$f1U&4vwgT+y@3VwWqx}>eXPy3x@+l7E!k}`uCo{T`c!10R?WS1=$R1FNtS2N=-4-D3U@k5TQJ#q3_d5jCQv^yh={G~*N~X9Cn1V0}5(G3Cf+3Ot5CEb%fK$0-Bg~*b@B~k-Xd2`BXQ`K6-9FdUn8Az{+1<S}^1G8z(`QqNF~;bT4+l>JnFDkK6P1g-ldk30+Hp#ePWkQ|cDWysE0>1LTeGr}ZWD1B&S@QOKK;Fsj@|Ms8y1V?&q5(D8GpjN`CNVRLKhyerF(ZeY<UH~GSbD6OS%{5ZZ}*uFyu{9=|uF%f_1i^^2N8)y=8>%8&2=>BaKm7`5wdM!iXV^Z+WEAEuWPYA?)tlS{4=+H>IjT$q~9EqH9I^Tt%V|vRxq>W51@=N%cw9IJ1aPMILQS_jY!qNF@1hDzMH?d0iD#Z*6@eZ-8Z`7`rAR?P8DuDV1t1-DN|j_<}QS$d`;?eUaa-qqKhTeY&S$1|}RkOJ_X@{Y{6ix;r>se9)>-J3=d;d}tqZ9cd$e_wF=nFWBEhs-l?S=a@5Hf^Ry?x-ET2eUR$u6vIn6Jz6m0$WSsXH1@{OT%4<fDwT=%4OAOzvyrC7BDoBg5sE0T`I^us>3BCA21|a)0;M)KH!M7%OeCG~pOY9u=t-U~k*~t}wZA&n7`mJ-Cqqi9{Ruxv=S?Na@HM~Xo*JeOS!gafH}i|0XxU&&ic-dw@d|m3QuS1erqbXjjRRqkc{KQl+2~MbU48M}P?z#SW^cfuyI%CHi>SGvK2kxa@H9U6%Nww6X%(aYcEQbhNT=#_s%!hr@(r?KuC2<vqpN<q(6{>%29j-5f8EZvP}WkPKc&wXy(@jw#_5wr_u6v$i?Y57Eu^+<e7AJIf2C4>jk3x~;j<4yS)qp}=yJlhU%k$XDI=Wzp#4bab1Ca&WAs`b#wj0-V1RJZWWtiQr0lXpP-9K#-aDCmBqMQU?_KjibS>2D_LeLYC*giXuD&jdqO_FJ!tQ+YN<>KLK6=eOAEaIf2L&}LW9rIWmPJ99?p6;Rjgzopp^XjcZbYB)GV1rU4-Zf#2$(if*C;FXw7v)@?2dbRFn-e7OzC>u0TXn~YJj>Q4PZdR05r{4p*<p3Z0^{WceHGDj#i~E2>)}7>RD-e)eKXscy&~?Sg|P33E)YhT*B_i`obwMPu5{|U|1gZcsx?{c;tlB!xi2CwP(N8sQ8!XlG4ZP>BRT%SN(z&295X+va~W9)Rfn(amJgu8VjH-_huS+A50dwP!gmIMQ9RE@5ke@5Fr>iAjOxe6QKP`3@ituA)y2kkfEVmU;+{bMM^LwpnwmA3KXD$1evC35?@+7XOz)S>9kJ!;*3_t_uM}D*3oJ0^@u#~gAK+>A6D!C_D%TJ<6Cr<KB=WO%CG-Wv$<$E>x0wU2_4q=D*>Zfc<?|XAp)oGt&|nYYNNFNu}W)ed@kQVS#6y4xwSn>n03;6nMit)xf+?w-6V|dVsLI2Nz9uKizz0kDd9)xK!9*33G|Wlmt}+k<Q$3~3~wZqprQFD=!U)+(a)Z+v;!3gD(&h@yDnSI7ASsh=E9wIZYQI&-4G|^sB)=3nxdmfj1YD7)_iX#lubQFEQPDl7!na|(VdXvbS63-3=cF&;BiA070mx}Pcy?0C^R!5Q0L<F>0}f7GvTv~qSMJH7OrR03l|pXvuTgzf;<bK>$+3;fGVz(0l5)pI`98h$%h+zb$$4~X`g&i^7ZMcpjBBcmf4f`hLC<i5c~;JhEMnkgE_FQv}<`R5yt9J5kNdtb*&Gks;p0@!c^D=vP2HlJ9oI3tKtjfaN&2W8CIJMC-hHfpD^#I<6r#G<rq2ve5(J659WS86Fkv9+ekq$lmvoku2d=>Oy%hY5T>pOAXN1nvT=DR&_aI}+Ou#Y&<Dc+1Cwq5efokdm5ALq(0%jP(DR|d@pvx9f!MPyHYIzr?W<zz!lJFh4Z<m_#zN6e9l6{PyxJ8(rGc&o6f+l+X;@%(7d035cs%TRG>R@?SXlgZQP*{rTekzd?mHGo<7k?cb-tP6M4bt5$9)Zf;8J9vu3S#Vx`?Jx5sMG&RFumyb~+Ms-hb1KUD)PBb*zs3szX^9YgkC{YN`2Y@RQJK5QuvzkS0_O8dw_*8f<{1OM;5H8hC`$`8x#(GuPcn{9MC905TPXk{nlZr&nVQLOZVZ9_fzN*IkZK9});uadic#Vk229jIqY9#x}0%YRn20T#Lh^;6u79rmPKXqhig9mWV1a<_8aCRP}90bXXkM=fZTfGS^{Hga{H66-Q82#ND=yt9x}|7eg%2$5kL6A;M|gh)mU%lx<YFN{tj+8J$`wU)6YgX|R0JR-Jb}4C;!jL7(QRI29IC*HxU*lQ6=93zAq+MJ#xZFBeCPLtSjCn-(hL-|ugP1ue0lBNj++Inq{DnyHzoyqT&nPrlWe+x_Up<xW;N01gHdAMas-<W)Woo1YAjA<FnK@kqPgce9IoE*X-Aj?GnkglDy>3Y&`8TgAa~DeLv4AOx31I{Z1AsxENi-6t-W4pHb&pR8~?IsI*PkI<CRRfYvg17*nyMJ-BEEH8v&s=5~$mF}(-1_>k(4Z6Vt5PE@wB!YQ+-j=uHZFn!R{`Sy@VKRD}Jg$qL(hxKZQCaup%fVpraowd4iLJknCay7BiU|%G;C@6Q+c&y50=F$V(mLTwXYG{q&AK_q0FWpKY?ApLwY*xV{<tE;Nc+WVfk|oX_V*|j5CYv7GDTqxmwrjS<O&ia?)pl|Q~R|bnNps_P0z|GA3pf$B3eL0fl0$PPToQpUq`H>IqOddBb-rUzyp4wNNI0B?dd%!!D0PnStj8u%NDG}GSwM|;Xq6iS09P?Y><ww?0WbiOi?)YxpyxGsv>+mAnIO<JuU+W5D*S1COqx~2N0pgU?wp4gE6l)N74;_G<$3qV=$Bh7lQkUEUYo+JsI62!6d;$0tnpX)1IDOe>@x2(7lJ>JVlz&7H8yQ3KMVc$HVBti3#IQk7zpN(HhRfhSmVDLWJkI6xE$|#-44`2bg%u;8<X!so7z)>-;d9wsquJcr=7x-(}PxbZ&c2C+DNs`PM~SA*C;?oE1XMq5;;}Fa5c9(IXbWA-z~mFY~clG!9mz&hS>s>8+=ddzF^j$?c0Aat9*(i`0sU?<dR#gi76l12HB2e+M&+LZ5qPd-~YKf&*GM4Dot(`h{~JY_e@^<hxqq`-e9AzmBuhTF+^z#)9%-|IaAhuTXuj`m6NK=c30$>^y0+=t1kUK7IetD)<Qd-_srE9N6QZ>+gU1?W`_tGd4JDEe+?S_^7wnh7i5IrTs^v+^DZUm77h1S=~j?G!F5rbQs^z7d$%k>R^Q%jRl70K~4w%frIYCI=yW@QI(0SHKa@=1EusWNEV)9@(_BAkVZM-+i&<eC)P4dD0L!lh6V#gQec!&E<{Rv^x@M52g%?dc|hr?od<O*n~oqt1m6$;=ya${F|lwjJHQuprF)&k%o+D0lE<YyC<hG_Kmf4LJ|=F4Q5c3{cfq1V0jHBi{E|T)i*`fT<GM^Eldg)Xh^Yn%9#>;>ZbGABQTcG1dljV1Q|PNLyr+%^{hB(<`eYkcGxX=0>&rHtA7WGRQ~cUS=@Gt=?_zquQ?}7ja|Zj>9eI$znda_~(ovU<r%htGSzRHdSX$T8Q`T4Ay6(vPfwQqB+P&`K-PFyN%7jsd#YRH{g98JD+g7JJpH4&PN*zgJ@s(*n*lr|R6gJ7{BXJen7UGXkYp@rAZrR!>kNqlfzMmYw*|2oBFWgBEzxHL4())g~yMo+n^J`UCO;?CywwKKP%^mVdmw^ch(REqGAwBC=@I_fHE5v^FT;f$&Q3Q#O0FwAfWIkFp)706T8(R1_alp#KF|kpf2*<e|a(Uc@cU>-(dn+59*OGnL1xNpASLW)-Sh(XQMJux2gf$aIc{}J!%b(`=%X)OzeE8LRxBjMAzgmSBik9bA$LbQoNF@tXZy|Io{pS6|=!yQ5A9I&z?Sdux;^IRCU0e;exQsuRR#8``wd(4yWVENS&Kb!xdnV^5i6ps`<YBOMj=2~QHC7##jlob_F*FP$BA!b~7ZE`)I6ntJqg>z#>py?|7f)zam5P5k3E%GP;Uv+c455`%`t+ADeb2!(_<RjdLjU{GD4k`jk&IBntKwou8#$a<smSN=)T^Ag(;Afrfx<tbr2Lch-pX4nPh)i`?Zd8;-FE#dqov*)`^D?+S3@-H&yT0KZD)ItE@@vb)-SOoTpZP3a^{G%$4|SE9L`rPB_^R;Ea8RDZ>^@n-;ZI62%W(n{Yjmz9_zz!CX>lX5(>IjJ3^~z+Pl2Ux)FB{gy+JovAh?IVi&!>oXfFD(Zm#MaHLFTTAXt+i?m4plKDj#Rx_^gax^7A$uGQPgkC0{VKPiuQlGS7Nx}FxiyAx)?|h#I!30Na;D$IjHopGo(xc_H*TEqHL`x_Q;oxA>4H7^+;J^V1gE`@&GTJ#Il`j<GqY*wC<Jaky!py7IC7iQH3T>5Cy4y<or~Uc9AOQmhFwXeqr2f#YKPc;4IxBr%-@2T2zO6I*R|u<x^QU|dXNA(jr!Pv65`MM+u~KQDq}4{RPT`FIs-=-y`WuEd#{FQ5?V=_3@b4aYqcW0vr7g2%%()p96E3?Nm$~R&&8B-H0fUBUU~q_NbfK)ZH^OlPux+Rmn5i)u0002c0;50x92^n}1oCh^7K(yA&a@vSqKVN;PX*LaDHIgqDF|gK!VDvdI3NH7gV6v0CMt38ZSEWV`T*x^SL%>{_%T7ib+?8^%`IpuOeXh1Vt97q!6#1&GEw~o_hb-tUT>+P_fnL>#J?2uMRDu~ny4<Uv60M8H|hq1cZNUEkL8ohMuYacclE$BuxZ`%K+7>`F=QJ)6e1myq^_J0f>`;rG>(uOMHXROJid>PL)oS{+jc^3<eBh2ml>5Cespo#?rKzv{+F&kn7)SHw9|YOxUT)^_*?DGqI^YmhrW`O&QVbRo0=JI3#=ds?+=2z@i_?SqTl9sfb*nTV1VhOF~}m^i<so_9bzu%2#rP=2-mlt`D}evnTk78>$+ZCT?ph6T~}-X(yUY6BCSqurfq)#<^1q0G#b=<h<O`8OGqxJqM0$TRV^Co1lQrF6;VW5Z0)%Ix^fQ490dV=gUMA9NM>ZFAxAHw!Yk?Fh(r}>DS+nnKa1#MT`G_RcTE_VTn{*fkOwZjsiDwqRQaMZ_HV@7IqRBhj4?<zy1I-Y%NHjBXa23^BGnoRw=_`EN!5Wl{iD@Cv0y^Gqo)9blwMkECWPJdoezdTucodod2sYD4r^rl)ym9-zvO46PmN!(s6e=0VOJ4Y6d%c(VX}lna9ZA)XZvA^z!^Y}sl{Mp<*{;d9hjXYeoT8*OC68O*w>Ql@!N|8M_1_Z?xy`9d+(yMIJS2T-|*()AnX>-6NBx!<N%oUmSh`7Tj&E@<G0^COB>L)4GNmpM%n^UyJ=8$*GDqV1RQPiuh0~yE=|A~EhFS!z;zZ5^w$C~^y$&cV-7IUw$8(vq%mssCp7e_+$0Nxw=X;pI57!p!!ce1CoKN)nb0kpTY+Q$R`%S$-1}hj(@E5G%caKDtjL%xkVMd?iZ#gCb6>`!5-E$Eq6Ns7+#`zt*3s$ulUtm>#-Zc98Ux@sHvX&O>pb)<L<$Gktx}Hr6p;o(Ys{(06nl;yonoAl8If5XHJmVD(uy))f!iu}1(KtA0(5CI)Kk4nYJnv8-r)Q9#&6)#@Lyw&eB#MRr>25gEX9$<J9nC}%k{ZsEHkMED>vj_O{?Ak#KFNfDa<&ozAW`e5z+~4n4u@HwEmg`+2^7XH2^kzI0C4{moS`<Bp^pXNKuykd(~{it|HW`J653@Zd?&iJ<QF7qAKi(-!BOYCOrCNCF`m>f#y(wPjrFeq#E85j2$NN=Hw7E;1&N8G)>{L&&cNT{dd50paTHD+V2uka*%-YYxajw)2X1q0z3>r)p5hX%rTi(;^>Bej%Fcs6KJakS>?J2v5VkPsTTLjZ^XBG(2rk%c3D)`PAiG<^d+m|)-Yo2r$__c^<a}oWaN6ZS9L7a4@ln(pfihRB#&#b+O`J852P=WAo&-BHB)jPwsqIah*jzX(%eLX-24Ek`d?Hq_l^XwBG-R3Lm>Clg`Km{X4rDtw<|HYPdI}C`bYe_s7G5)A$on*mJO+z<$VneLiEd+u8Y+_JWJvNAY>!j5RS!DZ~^0Tx#*e?3^6Lr9Ru`0$6JO5LM}v0VoITEfg7G8U7~@;!NP$i_oE^ZMZUp~YSSiO!(X)u=D)@jmV{$l*KJh5r(fE1+i5KvwEvb!I{3moN05O#;Gj;<L4#C0yg40&OmU@Xp?Yqw@v#@9kF_Bv-ew((W&_u(g>ubDqLBj?!c|<jVo^+uHdwke#fv1_-6RwPnWOofp`Ir{6*LG=%Cz5?wX6(dF!<e{qW!IE9SdHWgGSv_)D;LD7jPun&2=LrD_dyv90jKo6C#H(aq3amRAIaaM$iwD8{)HJxXyn>ot&|JE$)T<1%55MB#PDm(=lKD;PGWfbUov&1GkM3#huRzQy%^7^k%3rs|(L!tA{b4x(=}GrebD_LQl03GQnAwP>RM~Nv7#+uZ7!Tv_Y{v3iXV-(!W~kQ{1WHqa^^Wf-wo4kbH6j#7q)30->4T&GV$%yP1!#itFEi2kL4t44maCNmb&s6+s8xu)`>edtYS8@}Pac{{(<3ePWKT8`U>Ie`~Q}ZMf3CEN*Ws3oms=&XE)1u)W=T(#bC->~G=e?6Iev)B-<a$Qqxc$T32BvET(WL7atz(lj}m+L$W{s^wf=VL=#&&l@=Hyb#0?I8jQ2+#Bwz6|OL%Z=e&%(^ihzQXP<Up@ckqB6C^{zCF4BKAl7!f}$l|Hsu@<gQkB6;f0X>(3t>N0Aox5c+n!adPE?W?z6dEC4@&Rvtk`AZ6vCD{xOInJDQx*eTn^+7}Jo)VtIO&q~bz1&roO}xElYw57pR8p1MzGUEM~efh#WBIL?Y1AId<`QzU5Xrrys!ON>0oM>^}dueT#(XC00blFo-*L031TW9e=V69&@H`+K7)Q*6M{G|cc%Wg5hVNs72WzIs^Hq@<>iv7ci_nm+H(ro^AENdVX4BW7aP(Q%{YL)YygcvRO9tA7grHTVXo07vp>25CV)a|!3;C{=dt=QMGP`N;?e<pD<LN`H9m!!V{@A^j&gY!<tqAw_;D>s9^SAv8!5fl#Ou_|=uwZTi}OGJq;Vq_l#ZleJC(h5>3dpQFXVs7$=X5V^Yb0?&Zc=offnjHr*(%KL-^)t1D35x|BB$77k`z?z*<?HJKi-J!Htik983U6SHKAZO5`jJ`?6UIK&am$9;)M~o!GncSA-YHR`<C2Y~S;Vvl{_fWv%4yobW?&II}^h5KDQ<s8i8hL<A&HxXp;HrNb#`S|)b~T&ID1RNxwcMfBk`%-c2y&)chkqFy1DI|g?o3$$4s=fE4?6dyFSy`&hCsbnEbG1dsUD>D>hYRkE~@nfxe7_T)PB3L>0_F1f)OM|3QK>>)^rl!x;%q+xL_(f%ORZt6Y(NT{WPS!l@f70sEn`mT1c|2jF6lj%4gMj3O?>!N>;{418L4#{z0l^!{V_<JXZ}1w42GHLU*9}-=zn_p!l3cL!J}Vp$|YlTp*VO!)>CIb_u{8-!+;Y;lNW#&#TSO@ruW!v&!95<;Z@kf(cuFybLUYTg#UNc?dIvgyf_uBG`DI=l?aSIYRfSnG%<}#5y64a9Ww<6Neap3Mg1F0O&8(k|E_s2QT>U8W{O|`8=N(X$Pmo5#f}zAHf5B1ir8@mfCNRpctifjN{7sg)TCJuc>mogIu`L10cXd34=ion`Q77BTl-Jsm30(HUVQO=Z;pC;#=o##p|G$`eV-s4hTBqGC{fUF=l;G^hO^eOz{)k@Rl)`WaNEz9y{u*g8m-MevEcwl|QjbIFYaQIKea6@(`Z7zm1)uD?YLe&3ilgFV41v$<7m|fk~=!IZQzT8u@f<WTaBY2?HQdm*kq68`7Z?nHD>uB?Xu(d1qJRJ4X8~#0WV>W#_2TU$pg#*3_Q7$I`G6s0d-rIQV74nSZOvuXCe1$X2J5+3*;IFq~vUD{5a#cHu0;7}z6&@+3aE_iQznIxfIyQ3RzSU5T(70HTn3R|rQyYsRh&@orBtvO7V1M@|C+k;%wYXQLr!wX{Q$B3RuYZ!#j@{+&zKn&~k8xUe80aL7jGw|BQj)GzeP$ngt600fF7eYKIHiMg#o{uC^UcGN337a8{INLIuiu08Xi%n!65LTz@bb3`+7VQb^&0M2%-MHO*IH;I*4{Y+c@zou}0e4ON~mBOeW3%QTit?f|GopiYomJi@`2~ZwN1<;vkJ376TBe5~I{!aO1Xdq^~8ZOtz3>q-4Cz+~O0p(CTAaT~tk!}C{fy4;efiV3Q!&0Ym1K%-j#6U>k9guvmXdDQ+I_DAP==q0hg{)Khhyk`AgPjYR;TiJEp_z>wT;KE_>eNTmc|*Yw9RUtPJgo26#Yw-_{SCY8{7LeC)t~;8e4!=t8K8&MI#DEBcrqivce{2DG>1FfB0%Q0*iE*E4?qdKFbOx>jnRw&>3g+RX`=M;hfUPM+~a0$4=jB}zIA3J*mL`}TJ22IpUI3~0L0;Awjb8A$N;?V(w-e=Xf<4t>a0tm%%~CAU)B9+u0NY7Ox=ItTFBTlVc{)DCM}4V^r0tN9IU*We&-}nXCi#{WSRn7HxUmNW7$`8q+LL>Vb`M!4<JgsLLLz7$%rWaL@vb>CLWyLxPNyH=FqZ{aV<!^2u>)CtVav;lq|$PHv<Goo$*OVOLs?qCG2b<gpib4O5&hZP;$i7i?fy$(`JdbM>)Y4x@5P!3y_?#skYoIQ>70RUh=f02)L;Z-GWS<dCh6YJyvfThBqadd2N1*!zwwK3r}tKgvAW4_J&YYiyL41ceBCEgojgZrH`-2@k@3gT@l8cjzUN0Sh5dT3mt;a0&c8^$7p6n{xToC)rYYT)E!lpT?(+%P1iVRrD$T=oiM$a(Rd0F*2BVnXVuW<eEHclH235O`a>wxgs{GVm3#0R7V4e<z~}DZEKvVr6hO<6$L#_RSZ_i(Q9z`qpBn8ck1x#4EOBpM0^Pb7+8ArW@U?EG&w61;K=);F-xxDrMSxcSL!co%$-`}%o8c9MDR$K#hG&BiC+mx-7Ia|$7Qa{76+HPQO21Cn!GcGZh(LBy)~#Y70HLDe*4L>9iNLUjNe2X#h*GxO2arf}V{G*~52L*%kLc<(;JW@C=zDZ$E%%w=z1%O^63Z1hfX&>uJ<Mpt9lW&NT;A{&JjNXqSQ92>{>CuwpF1R?781d*YS;t1z&1%rJX4m;xEEFubxxKOj%x$A4j>Im4bh(FH6Z7t$!#sS8*Ylkgv>)a%*Mx6S-_IV*Y4O7fq`w48Z7jGL6kitA|Ig6MYsjwK2VxKk)#|fXiz4+=s37@XN*mb#==0wAPH?^<!Fqo-7zeEeMq)y)PDne9xwki36*{R&`LqE+;_|oP~I(IOT06sd0EwVy3izw!WT6JlOjy=m@s6<MWy+>9n26GfHm6u1$}HO((>!)9n_DqA#VEe={kww5(g_AYqQV+gTImMAT&b2Lm?HJgSRdm&5l-)4&~l8>OR{ZL3s}Hm^7zEXkNPzPvH(R&15MY93|V<+`25<9M|AkJeE^TgRc5EsOtUr@$JQZ19;0Pi{l@_#fbv4pH){T$B)alU2M>S1HlV4LJxO6xPnoD706eD$81~q@+uBGo?`s1){pL2q6Yn`e@+OP{{A6W6*xZt%2~;Iy>1WS)n+^|FxiSmGPQ#OZL>Z^?5RV$u(5rwQJul3E;eqRKkUTsTZv)gwrC-Z1K^58d*-~RdLSg%*Ajjg&ss>&&)I^o-^_#e{;;}&8}neSczeUIS!e*Sy5WEA)&&64B%=`FaR2RGMu|cZS9ar;X1)p6pzYvSY}YS`K^IV8OrJR8ph3+G&XzOe$WS~PM9?MbsFxyUkdx?Bb9A8Qpbuj+rBmOb7CavsGgXiv8c8b~hEwEbOR_-b82MlJokA<3uQFjL)Hd1Cb%5yrqu^t#L`P*;hVc29$9Htt5-b&!Y|kOA4LMnUA&d&2e~@OO3#6d0Z3mDduIGCF)aEE3$Y7Yh1#(j<O!@4dG$5YFSq-OK|G_kR`|3bLvmkOULd&r91{WjIIzS~gMZzGT?;9#<xBFxgonv(n&49<C$292wl2gy+E9DSFibg5h-mc2ih>Ag5f?$+EIDs7dqOlMQk7@ehI)D^*)du(1dkqC=9dd}$E7JX8257x^=Nb(>Lsz2hS&?YGJg!S7vrEjy7pKmWEG3ooaIlYHH$8VRac4^hZOMscLIK45dBXbd>6pUop<sC%SmeMY41jY6iusb1`RJ~fq6GR?W~Pt=iMjDN<j8sh(tXzC`se0C+QckhTnm5Rlv;TC0!={)HPgas^VXmViwOiI8zunrTZn98(_^a9)7kFmpM=w`7OlB!NaUVCPyM7Q>RwaWVNt8!N;FvirEo{Fi$)y0!Hz9b==gcV`+xji#h<$|-OQ8TD0AxtZMDPO3I^|+U??r%n~(qYf&jCwQ^>;v;|@9~=?Gm^6;U#~jGA|*_mS>#`Bo-wS9V*iALC%OI^0mcc-r|h_^dz8&QQQ<@{&Z}T6IpQ%TNvVIb24Gy{3EwsMSO|%xq#Oeq3*-six}uoX-xY0vzr8cDqR(L9-U(VDG+VVj}ifR)x=wgmhR{49G~KF*kEtxv^D<$2+kkD)TD#<zoNOr~1z<kLpB?-X3#*Y!+5iO2ANvmo8_rjBJ*uc>JfeRyk&siw<{&J}2Ef^ukc<3p!AP%01Gaz||f;z-+X`-#3OED$#&Rj8@$IP_uLu*?YRnY%xl<IPhv7@gaQswXK=M<y^ZmusC-=IdzqkBLVtYSsG=&fUG&MvTEV1ihe4nBbCGgr<h8VQr&3b(yQh-)E!1IDs`IcoHvDa`-ZYCbZ1x<1v;R&aA8P%=s-$v8-S)3MlNZVmst)#3tR*YF;-@sepmzF`I!1h<nc_zt=$kH4xDe-ib%mlxv2@f#1C(gl#3*V4F-fVj18TC8ma2-fhLUPc%Di=6_pj8ag-dfrC9_t+^X;4KbO*G>#wT`D@}B?%_a-EZ;jajBO1@F*I>PYC0sou*x=^Mo@KB5y@iK_n0T}FML_l7y<{LvucObg+gmX!u2Nc4Gu9`?0J8(KvH%KL38-4Ki61J#{wUH$%mNoJOa|eOTXfJ9?Mp>nq0d5+bIm@n#dhW}4SxAT5pJ}ZG9n9iF&BdvRdO;2+*u@keXqzvpS)9<B%)|Rv-OQ=!_Zqu3*F90+`k)D=^uHJ&ip1Q;}#)(C{BePychH=xslODEJvpw20OH^_wonzuFvhvObI2IANOY$Wx!0Tngb1fWxd7}_Y~!e1j*nU4*aya!H3(r#{dJ6|JS1t`ZBD^?c)qK>b~Nnc-QSp{6ks@R|C(jaMrUFeIy2?8K31j#!LI<As`ohTq6pY`Y08GWAOTt2*@ar<gUGEyj2snb91F`ZKZ3GLLn@t`R#(y-4RQJ{v|}{*PSHju6HUpcspgnN;w&VyNf=k6Sm2LkO94sq@%#`W43N4KLkQ+<7bo^?x%bGXIi>@MRfT=bF&qn6fVny{z0bMzK`V<W%okSPOCm!3^`m><W8wj4)p4jN`zJg((!ln5@`4-T5uvP<5e~#W^6&ZU(3*F^72=e#bfNX>Hre;V~+I4hRlJE4|p*1Stef(04~v*Vw6~_imM?D9g9@@0!=>Ay~1(%a-iR_|I}E$0Rrf7iRheAw+e<3`5U35ZE%7BTE<o2!KhtGN36{Ykh%VAclGKrN@(?ZnML%(x^6lX)zx3zKvG~X1BrIDB}De)J*&L2Ey^+tbQ(2VYY^u!lZce+n&_4YK5c+UKim3LGwIQK?1Fpj5v;i0$8LhhME151KNe#nEMy~H@U9#icR>P#LnBzKNBWr11+AEq`q*KP@mhve6F^i1hvGTV@U=d0t6;26{UB@x4&UV20))sRq09vHKdS2)gEfhs|32<WnbhAhSw@r1jM~}-HlwX;R^P)AY1p|bp=xE^BdRa4c6H9Gb4BjJNP-Bj<O3P|M5x4%jsw@v3{%1pfHHH=SX#qnvi@SO#5zTu-X!?=-7{Is$-z;pv!AQvIiRH(Y~HK|zkX>V26p-5Cl=4sD0sUAHB-U}AvW-(EK`m#PVn}Mj@+3>mSV`U>r=re?Hp+aqjziYF;7!g-r6Gug{a{2zlVbJ^=jrB54)*Q4<wM~mbIsAQ0DN$A^O~}fAk!)`N-A#zwhuIzev0RxSN2YIVi*cqO`PyE41|8>IQxsT*2@paaj34EFF{jz@Vm7-cRK}TvQazPW|@2qKNDY^2DR&$2YV4hxh<WFG2ma=*w;K=(9%QPZj+moSskl!t?DKk6u?me<nzbwto?wXr+@r9!$*v%3+o<I+`w0ZvS{;HE$N{D>=CI8m#6*!I1sTMx5PJewx8cl^jZv!zoSIOFiWx_$9%{Cscjf!?x!sBCc4`bT(F1cr>xrsotG|4mG73m+hO)_I^#QC(HBy&4_-%+YJe1M${S?SSR~t%)UwF66~|4`OXMFA`e?|L$#coY8Z#_lW#<rBCEQb9O$q09<p!o({cVE!2uqh=w%SD0+9Yg<!Z<D;*0@AiU|D0GGc)-(FM5bu>Lm3ioMA8prwh1G3$p((PA*b6KfE&(uCZSi?3Q_s9$PLfGQ)0vU_DLqNnrp0}>AAS*C@Lk)p91CGS+lzMk{589%*bn&(=ynoCTJdi#`}b9j-&GbhfC8nl9XpVwg;R5^(|Kt3WzK(ndn9k7WH9)f=+Kd>_d0HRN{-Vf|dHwBZDrh#lV&kg8Ptb0_o9g<vo5h@9eNl0Bxk<1Ya4?wZ@*8|U8GNp;rm#1$bvJeyfgp!{XZnoQ>U`8{~!52LtP1G`rbLm9D-6}COm^+!|wXe~8Zgy%^T`JvhzKk3rOjl7Kp}o2f+^P}hnI&BZRt4gLh1nHrI;et3c5kD#kNg_x7_a=9lAS?OOi3V-P`-Ue&_$D(K(1i(*=>bYaRhv33OG~0DVox^rD)LqQ?!3Q%(*iPtk`iU6zN@BiulIT{z`y-on(K>NC%c-ofYol5G8~m-3cyz3q8JZLJOSot#7UL65v(7U^G-c71dtEhY63(Zaqz%5eT8Imp8mN+3@Y%yvO)YtPBOM8g~fF7sI!ScPCaD)72^1*PtqF^^9)pqd7?rW+_poDp1i_ZM(mYXhV!Xt<iLI4G~}7mLoo5L2&%iox|4ABF<E{iRlkZk#8DX8VGZzJuchc)(xVosdG`g^(CpzG+=E8lzyI8632D>_u#1W{W``BgV6~eRVs>_{(ATUlg#~I1^1Y|thue{xc%AT`nkHi&s|q#Z&nj-0it+?$%SQ7w|z}LkL<Fi>amVzVs?>1>Skg_TXV<jB@hs|kyvS`ve^^gqS_=j_?QSb+_BzVix^v18zh(;n)b}%tguXbFSF;%k-F|x&}$g|-F(+@+@+TDKKw@sv!uF>_#FMRd27X?&39G6r=jRHpkN64_CS1sZ@cGD+DG7-j;O;}nP_Y5aH6hR?ae1Bzj=1f?MrNMpOm_Tm3|Cr>LxF9!aX$*@w?7P#X*{UQs!2os5!7^(NU;mExz5~vxJq06!2CTlo>>c*J3<b0f>Wo1tJC9H4TNi-RTjMX4lMWqN@&dslYlR>m7Wg@oD95K(aMnraoXC=$Sg?_8=rc!WM&Msc6xWfo?FGo*wh+{!XXN^aM(K+QO>ITzP(efWQCsj2d`>QD}DonHkSAXCO6kZ-x<MkFRs!)bUhd;zR#o7+7<tS6x8Os)Kv4iaXTxk24350{=p(54HyyR=Z)6@{;9M9BW1=^v@=EM3}MJpg@UgMJu*+d#wVAkI{AcM4)7sQN;$5LG9UJvgGK#vyK?+bWr)zc0!*rOsS<ah9d4vkc1OSlH_A^^;mn-jo?9wi>6jYt9J$y29c{+fozqQ=6hL?w8zya#31r}<@IRWQ*8c`J(iEh!>kR5q<d=NF%ReotkN?u8Zi(vY~bY9_i$(?6EOPP4kAYr%?EN!>*w5dm7UH5hiJ~T9YB>d=<SB96UG<Q3>txlGuMMqK^(tW+F;$OrVu0-kT|fyWvMGIsQZka0s?a)fOoQ(8xT?c3xg-L>=qS-{`D&QbxB7-edhGU>_L5R&V}Ps+;x~`vr;;rxqgL_7A_;w8RygTbIb~**g;PE6Vf@)j?QTtGi<ibzW&kQ#AKIZr7QtYA;>J<o?rZeC%G4P?C~L#mHS^U+COKacIpM(VZ-B(tuhzxp3->C!9hBY(E?wy8S@EBYq&<f8r;j6%vH_wXcgePIG3`IyHjM}byJKTx2LDgLt=S+M`Kmt3TsP)88#8Lk%VK2hEH07us%Yg#)|V!k&CGyG#BS$ygaDBf#^w01TVy~)thSAfi`jlXtEfISy+kFR_@TL^x;j6R+5u1)Yhz`IS*3wl-5ucJU23r*|(9ePf@)GM}FO*vxe{#y}27%THN5plkdLqiIAGgsnB!+du_}HBRRPKaZwOsarAZy7L*BtZdht_yF~nJ7*uFRl6yojopMOzjw9~nudNJbV=P;fx9b2C`guPcY{=jViWIYdx{{pW7rp0aSScg#+hTXzv2Jfsj>5%wXh9efAmW??g1tB1<EJfzSEfU|#Jj%}Stv<1v7+hgc|vj1C*)*O5uSc0RmvhewQjNKA+M;gGCA;@va#&ooNdv=Z`7b-#q)lPEuv2HMO;j~JTABF&FiaRRD$4E26}|(BfNCke&rFUu&_oDz#HDo_ryLb*xYOC@?Jj=wd|A`@@Cb1Z2Mz2X5~;L+<f?Cw^B)m=bYx~NeaZrBs#`2zarZkF>Aui%6#gX?h!xOG>}tUr-pFP=nlU|Gu(t=Y{+*WJq{+cHKRe2<zMMtm8l=nN!a6#s-q{=-AFi<CPQpb;pDP0WJP_$In-^6CfF?Ig`S^=fS~BeWS9;$YJJfr^Hod_p}V2NBNy)oskOw3HRBZY>~>puK@1WbDEh-cG|y8z?embr>7=XAyKE545$bY#>(Wt8u{>|90IbKCSrEa~moIr7Avi%(rcSJWuiT9$zMBk!75{C0*~+XVzUmXg?$q?QMHq1r2n`Z~Evu8O#`(!D9E8f^qaz_$Wy_tSEncn(bP=EjM)5}27m5`ROyJG*vE;Y|kGc5i_F!g)iUGQ>+-NeCv|dzS`bsH#^C=O%*j{jL5g|F-;VA#87TJ8Bf%-*<;Q=np#}O5VoDSG;i<F#K5fp~$0x>Zusv>4Hz@VH#U0T{ygJSj=TMwcy&|dD<04{!qQ#!ptDQjjlOQ*n$(8QS_OL!U&S`cdnp4HX~vjFgi7~pL}1n*_#$mMO!tB`l$3ks!K^z(c#t~+JR!@!*b9y;izAtpi8ne@;j-`}zHz6!{1>-dHj@%0&gwQbrW4qMm~5B{^}9VMOlDsD>dmD;raMUtr(1^RfMQW&dG|EhX<ScIGBLxToj7<ek9*!V6w&}ue(Gv*3t6-VPHEh3a^7M|mYz{)y<DVXGhfwmBT>yM)GgB2OOK5L4US&ZYgl{BeQB2D5DQxlP2mm5?h4GP}>*4>_Su(|Do9S_guv$ZYI&1e49bW%y<CVBm}8}u4F?eK{A@^6@SgZ5Q2zKq)+)44`*yB^We1=&(3w+Wijj)_|++!vb+_PCF03<5rh-WBBPpv_CQ@_)hXCmW5nq3GQqMyT}eTnpQ21mJe*iBxR@I?I%uX?Ndh{a-e8%2G|mbbU;M&Ty?9p9x0Es@bUcCNX0%{J;DmJ91QZ0r6&l_D5k64cVsw(pDV`$Egthu4aw~I48B<1}-Q0m$k=9dQ_$jSQuPD(rOLThpqZ8e3ao#`9fK8*741k(Wjh#0BJ@p{6<b3xLN$2aP?}kZWHOGPnziw?R15$WYe7J*32{Ac};QGew2R(t)ARsefEmjvnK#sexh!a(b={V8r*?Vb4zJLkMJB!g91}$rKWdODcC|IWTB`#89_`tYPgN~v64zjIW_%}0G3yC0*?R|elVTRE#M;)*Gi|HR2%?}z4nqr1yN^P*>WGZL+XOuYS{*Rc7lWmMUDSMgLhJMldR&;tKeMFuu<JSwEuXX`bA}^W9YDKJ>xm1Msfk*A>D|WK=DM;NKBJ-PfcRLn&_oC87CS^`cF_xAA(-aec%g+dz@UE$xtA+0)j-6VwuSoNY^1*z<<()oFHfbQD8ve&M#7PMooH!iai_IbLWbIBwa47PNRMFpI9iuaU+G@-yCnAijYH&Qu=Oyd#>m5OLyT+$m3(Nh)bk88$TsOQ0JM)u~~{ZHZ(Zi{8NBJ`7%v7!@z-oFX<}!Br!$1M6xXqkPQa|m1>1hqn}5ZbFeQ)yJ+>?Fn>c`JqPw$2eJw@)%CRO-`z{(&I4%pUNep2ucl;<ZVGvwM~10u8FadXnDGYMZc&<K<fnvs%Gw)Z!g0~pz`ii8_8;u*|6<BUkz(*EtW~n0<!Ejb!jaf?r~oCUT2;JC1(e4dE%eORbG$<2BaxQ<g8v+Jmd4#Sh&5l~C3D>lennm#;13Z55gH_fKGsAE=e+87(YzTwABCiA@oG71_i0({QMY#6o<$9E>8S`%>)ymZ!j`~YQb9~ARGW}pcWM@rffkuYBr;TvXD;kMI3-O%ngb6IT0Bd}+KkNWMTT!TSc4}cW<4uO#^Y#Od)bf6^zMnRwWY6T*lHRc&40`Ijb<q;N`H%)_<|v}cfQ{p?5ahI)bBvT1peQKOF(WC3#4qChgQ1cJ*WWn{~Hc6MDRxOm<WYfir~&(@O#e0*Yg5ghc-sN?{&0pfVF*={E%|RpI2$qzO`W(ZT^mNqRCBFL-U>X$pJ(kI27c}8FO%y?#nD@lQ3h#H(&$k3nTRo{cNjrZM;Jv<Z>Mx7G*Z)fB9j80c8uWiCOlC3JE~ofGbDcMRSNJO?gtpW#2FJt-Y{b{zwxgs;BvdkVdY-ZpDF!X{GF6YrC2iHzTk%S-gUmmZ*yR^Q9o;vJhtKq}+!!^ko{xE)E4t^=iLjB#Hhq9=9r6p26mXKBBQ_R^GBYj&&r2^=@kq+KmE8{l%%Zp0K69b06a6oSj*`++*((Dk#Xmtb#l@LvveXQqLR!$xxjVup%HIqp%ng?DZ0mRq=HQa<`$H(M1km6|<oi^hxy~U9e)0Jn0jEz3!sKp1Vgr&?$F6&2+(vVS=NG>W0V-#{043q1!xwh!2;li_KJqYM=QCoEzsb(#;Iu!k~dVk=GUxf0lof6~SOtj1$YKlFz8PnvbX|`%@RL;)G!I8Q2E#y7itV7NgREv{{7*BpD3XKjIg=n&-RKKB#y(d+WWNEub5w2U`nJ<DW)!5R9R}9IO18Y&4cDLCIHb<ul1q*n~pX2t_fXA=-FD09CAAEL;^NNHI_cFhwwDvnr+FsS2@yCNGgeA)w&i{PZ(=eAFFu%@wtO)?%~=;{&%f<>@EKCB$Q&KHdwPC9Sl25pA9`mE>3{!{qokfBPt@yF$|sPET@Dn9g<-a<_Lmm5D2b@D+VGnj6e>mUr@_-giz3M|JAv)nSG|b32hfmN{1TZ<CG}&HIV}4tR=gUR%N(ug$@7`L&`^$fl{5<{)gGX93*y0_;4S#5a(VJ~>eyz~37p#vpz@@`^!{J*l^eUF_&2ENSJ+$xaKdFa!lbE_(6JuGAmUa9BesVknzbk;yWyYE@dv1$}~rF6Q)4f<A~F`ml2mf3&uJ*<9zU{8?e+3K4l=ZxEW*W1j~jg4a(^Nco8WguK?So{%;3^Jqjoyd(z<Wto{Wd-;J!u<I}vB9C`}w}3bgxJKX3<c1o>EBpv0;6C{)L$p-!6L`so<z_Sk0Sayw5SL=GECg#Xt>$yTgb6J<?;G61#3d6^tWqNwgsJT%9GGe#c4?xhq_clGYF5JsaTWrbtbGRvK)}fc<{2)k^$)Ig0*sLH*`hvDkQezK>tbKZjNruJjw9%1R+*-oX?*Q8{3-IHvkA%*W+9&?^;j0LR@wZO2uL<Z4FK_det^op-KHU`sB~gXLQ1+^OE|MkhDBJ=QH24iYl1}=A=iXqOD_R%Ya<3*XP~sO&k2U9#P3q@y_UlX33@Sp86V!@VG4}m-3tnm0_WdVo&yayPaTQxO-pqZxAM?E?~k8BJVx0+wfgZ^7{H2)pK+F-(yX8_3*`uI*71i2tPR0K5JVUn@0?czZ+Nz9U-kXvbd~30VqYApEofF|c1VG|DlkaLT2k*qG{Qx9HrRib^9K;xI)Ud}%e3Il<@;(p46)ui(<NFHI<0(HN2r2Hyh9UBqTEAvgb{#n;IqeIXq8f;W1NFH<7imRL=j<b20oO>pul{S&oozppN;~LfK+FqjWz&h`b|(SQUV~uZm5ymhudB2K1<AC;UKi4FiW{E6ET$;uS@C5(lU?IRh3CJagVBOxhOC)iRY%B)|PCTm_Q=}t^G^j+=iVROyCCQm@`cZs$0PiS!jruunF+d-QG%({-?7Y3<A|^i266Vz_?q&*mO?8A~I?9;TWFNYJtP|P&D9xUS&h6oToL-NLap>m{%65U$thCsPqxYQOk>?1le`=9D(7ttUMvmvsByV6$Iwm#jiPgKj^ICzJnN48Tex`r5bJV{$Oh?fjT($v=kHsW`>LU=ViRA0pdoE^NS2;9r2OXs;7yj&@h7em>y2}vR(34R`S16LdCk&;Pl`t>l!{(2~*D<s5&+<5BS^~B1`X}XnRl^8!6z)p^k%+XyxT*$7Y-?M)@Mq(&1>h|IYJBiY%^)>{fTu@+teTEE*hh3Jx<xj1xL6=aV?3(|6ayYP#%@_PXAf&4Cru8-A}<2-l$6M_Fs_AYdBtJ~thXtPdX{0f6;Lo-CIccNcXx>Jg|&<eXHh=`aqL53oB=P$tv-^2u*T1=jqh6Sr)Io=!igEULH!!qcHkrgNkXmt7LtBf{xVYY%a)8d<9OxsL1AUcZbAtEaZ=sHk%IFwqV%|I^S_<;0UoEkw+Osgid1f3B_m=RSmV4QAkvwR_>BJY2e4ejEH;a=X`EY(ZX68y;Wc6AH4C<QZl-NNJVHm8>HR(YYcBo?=&P#<&ZjFPEpP&zk$7s~?&|lZ~FzS-h&r>G;Chq=HXuy~Ak%o&bj{yt~}BFVmsl6A1)b62Q)`1w&=#ghH6FyK)r@8A90)7{#N_)w3HW5Xwv0V;v37a^Qp~GtHWvmLw{?OOiW)%t?UV0}i93z+fd;!y>ZHj>R7f*|}^IMuth%MnQg{6bM5EH&h#KS93<rKyx&;IF*W>&XJXxAxK1dTy3lDgD5^nEMwN@Sn1YkqZ~xHtYnKHm}qN@FN_eF{O7_1!~WwYGs1Lo<$2c$2enOxg}DW<h%nbC`G7)!PolpY<bloF@5b@>9~GPohjwlJI#LuMK}@Z40~Kdp+*0n+&Ww-YpQM>Qt$o&Ecb;ksYL;8a-^Ei(%wnES>M%XujvVl~e_e0t1sC@Ov(!saSQe}veX^#YBt#L;n5Nxqu`$)|)WcdXjtpRrrZ~r~)qD};I2q`2O*`Py5S`ZKTBtWLQ5Ci*oe!qycy6PT%w}Y?RsWIEzMQYgiaUniFQDT_ZUs_l|8K_iXtbOu^7ylx@s#~F%<t2aaE#X1Ph2>dWAm%WmG^i$^l%jzA^8?($?!$ib3asTQ~wyEtjzjpCkE2gKCxcRHOc&fi5MGid!1{{j=hP;{Bc77&eSCNYAHr{{!zgM<5^?_Pl3$pZg>IWP*U;=7kuNojIox9KfI0{BTl~>@5kZ<E?|?-9wWpCy9N^gA<xxP5R%7GZ$i#kUydekW@xsQasqXMA8l}L6=Er)8{kEc{SapHMErDZN5)yIDyPr|4ZD8vgYKYS2a7GgtBpF2>%+4Y7T)7?l%8dB%!1EPugj<+`2)!XB<N+iXOj+&J|!<R$13x>&Q(s|n*L77m8Q>H7&XZe3<Yo64nCK=vEtKMOcJ}9plBNs{q`_%uSP79D@(n!tm2&KKN)*YMPad8+;$=}T6o%Y2=zQtb3DJ0e4S=*zSxFtUPWVmfP6T@aTw=ddJ+$nv1EwtB{XRv{sKzrMzO<+)oU4Mx~q$FdDP>SQDt?ZVs4tYd`$>H+BC%t1O^`P{AQCaQcfkcN3)+vD5o51co8_E!|mOu{jd|Nu@AimsN_~6qhEfbHfv9ZC0mSSYJj8t{6YnM)I}gdD%%tf(5+vbj=;?PDlOD`lSl}1Zvgs9oCVVm5;AD}(DSazSSZa>nCGYqAVVAb5`HwaplkTtIo_+W?o@hRXiRUcs)OSP_b4Np#+R8CNqk`}0>Y_{c=@02)kZ5!0I$CK+Hhv;C`8;RTXZ=y(0JADfBaDaMqK^V7z-?>k@R$C42)zh<h6Oac9WHot~<WLP<b%!t<th~kDR$#?<yY@22xB39yj%Ip#hz~{4x$Q;#md<>mF?X!#PIcAw9EIMt?Q1*TS`cW-}U}PTJ231t%cGw_t_U)T+FOj%L_w8yN_aF}Hd;0KLsa8eF;fyklkb?H*O|yh08fPVi*sL`IUS1=iIs9es*$O2GB9l4sxasccV-gCupW#bwv%;S$@%yv`R=GG@M<gliI&eymLlggUWq&PWMa>ru)&5>)mKCsGb|cKN!0oIiv913DLiQwZQ%N6xsquKo4fgSWnKlHF$XLZo$q+OvSCjUTYZr#BQ$rM8?AQRr$e{lP#gaIMBj=$EylU17<>YLvE{*uwYZz379#naXwED91s(0<0XG9M<019O?g6RV&#R5ucDZb_Lmat~{?1uJ0_^c5_{qcv-164nLuv_wFMvm?d71mN_q!*l5B`)Dd;CDXLXj1zecz)c24(gLy5>71vyml1eC!t(v9zktX3w=4;nnfR4;A#{;krO&FF5dvQ~G5umy#qglYoTs6WGGNk6()n<5toUwl-6%-D5iavnnhp!K*ejzss^VscfV`WLfkBtNxd2S-7ev$RR_kxW2cMMoDvtz8MmIMNy7yu!5mc%T0U>loz(Bb;54I^+JM2cUr+-c!}V0p6DAGV;;9<@YL?Q6sQ_Hh-QJgpC$+7zeUp&sllTw9DO=@Q#scum@!D^MRx#OjJl7~Eog>O~e}fMx^<;i=n)+q*b%#-BRNL_;iEq~rq94MIvQl%o7|JcfO$5P^mC4g3FDGZrRHm<ZO1pkIRcIi-P-I?sR@Z?XX)@R-Pw-=cEb28O+9iqN3V5FH?rkr-9t-Z+XkU%)?j>8oH3sdK=9Zk4|NcrfBNYg-nKM8hT{{%~ss$^T|YysBr+z3fb;oU_dJq>&|YIp+k&0z3xBN1o&ap3f}Ik~9?+^1j62QO@95D?7WetI+xiaKMWLk`EmZZYbDk-@#(QD}D^+<T^tY241+eMrRoj^3>=7xZl@@D#xR`NyPuqUz7}I{5no@zdG<4B^p_2una1J!s38|vE`Fh+=>T(b35hc+|{vd(j5&32zK-xI)%=@V-{$k!T=d~$Z9LqWB|{ymHh#F)ZuM!A!bT_T?C+_(Bd~*sIiz6=+ws`Gu(~^X><29=m&Reu7?s2!vECu?-=1=CG^TXs~ng~=49#!N#d~&@{I{={6a3IRTI`Aa_vEbc7cOZ_bqu|Le$oeeTW#q({*v3A@ZxVXQ%x<JwRrme;U;5RgPVtKa@x<_(CHmKn?nB=#v7!06%eJuvO^V1fcbk<eO0Hp0C9`k@SE-`OSfx(~qU>3_^&s@7$rz1HyoVsWdCsM12xC&6Rzhe%PCxUSkSOba58>4kztkTw_k#f{sA%6SCxHeHpN?DsWOv>low#o|}AK9@=gzko2JldC6@B(o+D>XHl+A*OJ!TFI6+EQrEoe<!vBQu&AfddfQYHC};4l)v63YJN;etGISkyVtk3{r?6H8z^$3?VMAr{2LRf293Ck3zvZIj9^9gKl@dq-O7axwWakd(*oI6e_Y0)(uU_et^MOHYZd}-Mp^%RzL2`(S=pK+Nj0u(F7=K&B9HBi`3|n8cy?|if|8B=xwNn~%wd9GoE>0pl=jQU;R|F5nVd5~W9C6i3h=qW}enZp<o#iuRhhvGd10^-)+OQh`Ry@MM4ya&-9iX*R6>)75N=4o`v|Zm+q$FixbcJekk!Eou8p3E~>Z+)$zIG=H8%^PU-Cjn5>UuBut2YH>-g?*sk$*0l@$LMaf(l|iW&@~^3P-D0xdINg052>Q?+HFYt2@c}UtDK>Z5DiM;Gzr!#&@7AsQ*O<)RiIlVz(Dj+ig2m-;{Maf&T(@<RSw}s>FSClFr^9m7VWnVIV#C9*}#kmEeoujIL4})wg(0@PxXqdF$=zaLJyEBnC7>DlQTgyj}rIkj50ie&`U=MKL>;^IW<)yNtMoHzinDBN<m6(@ZY_2hdwVN^`VInJkvVN}fR3B|qFTkUpcjxE;_C?Afyb1ym19FHRrub1`5Sa#?y3XVQIuT9`+mDwF=)1WZa-yXmDFAWt+U!HVggVBd{tViX!%0VfEb@D3rB5Q#E6j=G;&!<uGDTSf^-I<*o8w{&E7zXIF~GLY?Hj8CNabSx-2Y3Vo`kzou+Oz4r;+&ya;PqCV^L|W<a*)Yg%1pQn2%+FNLTxoj;bpfVf-#m>r5fg`|W;$-l`PQ+c-Cn9Z>6<7wcv*V76pwUNxm+hx3w415T=bSb^0d)^EkB})=z7f4-G=C70q?xgBc3A@1_v!$$|!>Un{n!niN1>UgQe*}0Q!Mj1B;Y#Io(&+c|a|KhLAaXED0gEgl!2O3G5noOTw2yXzLfxsDPKG)zP_Kcv%Y773tMYshS0jJ3S0P{YhZNmE1rM*pS-@11ENxKA@s-VsEchc9XZ?rbzLDwuYGgnn&9RAF>8o*v`$YK6q6_?zCtWIcJ$LBh#3tEQ>KFd=k`rYHi*$$(4u~AKC;!NaGCAfgfKsYf4Baa86iTuG9T4>v~KP4MQ2G?LGroBO+i(NZozK*`XQvy-CjKYReW2%nUcv&QecCXDJTcy+?&gwp8Tcj53Po0G!+MEOfR+ttD4Bp@eOCSTbscXId0`#WR`~G>~`uyU~Tjhn=7ndEC*@2NYunI{vg1B-nZ9Bi&!NRARp;I9K)q2AM2WmTADrUish0%q(gQ$7qa3=nngF;kMX)u}}}1msU|wXU-Eqjqynn5sHWdN|AZ^aJR|x|9L|9kKXq2;JJkg;bo29qJ~<jBtPcl)~rkd4p?M4mSrRUm6k$oF7FUd$v8pqtQL#rxRSA)Fwwj2yO8KI1rD~Jq!??{g+vKS!2<358g5qHW6@b<za+@affP!H$|6#^a)AX+4?kvm)B8V)q#6oMHU+{oh{4yA9{ABh_86x98{7v7#Dc)|PJAN`0+D7^Tf*~%WmioV8(Ox@0hi@J-8_CLzSp`pcbK%8sxFRBuFh`JsuF-Gnwc;irA{FOS!}mqI1`ahs3cB_pty_;FQVLWmk901rP`T<c{Kja^7w&!HF-bag0!U4zBZ<dbkd}fC#j!0bAVa(;9zHPWl--XP!xrXD0y=GX48g&6<Nj9jbWgLM~2aKn$5~78+fFSxGBO<#vx$m=b|B1MulI#9TfC*B%1VqVp0H!C?w8XMXh}TPU6!W!~+O9){6d7A~CVl^SDpBuSqVi2`C>rUaIP}`cpHelQdB1`@vK_Ddce>%Ien^RqtL69!j<un9wD90$>F&i*fP^pwR2|ujM<1dO+?WG`+ngu+l+1t};Ad6k)H9`D15K61+rHf?bEA0-7zRn(3%)>N_3{Z?A34v7$Z_V}U?aB=v>%Y8>K$GV<*kkA2nv@>v7v2u(*PterJtvo`vqU8qb$fzY2SK@xs;^Se-rOCd`_x>ha(*{4s3iy{#lN{caL_nuHZPNzzUdEfjh6o}KR!2hBQ4o;d``l~935mdp<Rt9;@YEJKj5{3J=auoru`E+If?G_IT){cgS2e%-sL-~XzO1js8aQ7}>$7YomNN*J94sZt4#My$BaeLww&pRu1&bvuksEx=Kb9$iW54F-Zw!OR@O~`!H=I#ws1}?XhK*tkh&J_bbCg$?Mu5;4o(zX<A1(4)!=nZIJRJH{S)YIm|-k{Hhnb*&$L=`G`(=)JmN;5XL>t!u04_d3Qp<yOd^0_j!DM&Iv7$=!JmW&xqN9y7<HRWoD96o{QVsK*&A+Zh%h_U8*q_P!~hq$EQ&SmceLQk*ro2Hmkpvu~eP7U_jC0w-ZMvId_Tqwx}67Z)xWb6Co0pjzCho?RZx3KK_iT_1>ve{j8CR`1+?JK<8MSO16bhCAC30N!8qe7^g@PKb99M9@~PAh=6MtwQX$BJk`yw^FyD4+9X0o3z}!2-UP)`b;4glH!YFn{=y^&^{XLIYojSw^exiS|UEnU>2iiU#p4uAxU^sqn$*oJ<%P8c$oo<aX=Fixod%Fh861Qj2@}q^|hr^o%&$Eq2H?A%A91;E;eWO1si{?O@-31YnyS+eF(s#bXol$XW72bR$81;&C0D@ZC?0NGDG?>Gbpz(+Tqp%lT;1{ZX3sE+xI=-ik6!I*c)CLvn1ap;uDwd<~kmWZ1CBG*!}pAR;VDy!AV5LR^t_mn?qB-81j`77M#a`x|SSEFbZ=D4V2UbeiziL!bk~ca_GSp~~hfu7xflSLiB;$Xwf7S&p5$+^N*6A+=VOh<rI}w?>x&iw#XEN6vNt3B#>J+{w0{)DC6t$MppuJDGRWmeBPKRs*vT#UtBOPr7frF|n=^9o7D;k-&u;I^tjNrV`9ObD}5d2<O!kBm3I&|7(-mqK~<rp-N7g9ZO@zlD$Z4(ZjE%8vWjTM?2Lq{ZILS;Qv+rztwyTZH`Mzbh#-LSAZxqYxGqpxR1T4c<^32q~?5YZi<c391dXURjuu%>O#In(|b_Td(^ttBJ6gNUzF4PrkP;L|60^^Hict?O5AnN_8s)=z6V)H8%0^+l+()asm9NxlyTB0ST>Lo1kd>(sn|%S!eZ7ki6IY=B!|<Nl`*dhG!jZJJ8%>KSm=kd*+~_fb<$vUD)eG>)dA|<oS_stZJz2kAs3%|!n}dw@pUjbL4*Mo>2bn?JUw0^p$xT%ZM%E>KXJ%!9n3l}LAO0<0A_m;h0q|Nly<AMKNH4ErJUIOmfz@%?SDOKaKF@X4~Pq%{3@%#w?(U^{`45QTBtA}TWkUUAWvU(*nJTt9XOrmMvjR0U${azY$e6*oH4_f`pCAB(kOgTVg}TK>_PeAAu7&r9U78D7x$;mMVm>S5M0y(lNbyr3tI8jBF;S_Bj!)e0D|178QtXm@<Lb=Kpaqb{u2N^Z?fi$-9{<ALOPw@9NO1o1*jtG_5T>D#sXhY%H3`e{*08LB`p}SIrR>p2~1U!&F0|aSpT=PF8I^{cGZwySWv~6`)r@4G=dsVl_gPmlEmqwD#zLGHu@!o+bP)3=!FpXFF+^MZp_?c&$;o>G}FqUUP!~L^T@Z9z9HrX!5!a%as50m2k7)Q@E^OCDCD53Qgu%&)uJ5th+0oih>?KX;>IhiK*bf}j~@w|&CdMhDT_FrP{z!*@BG@Pq?d@U|0yH*h4Ex}N)a*^e1x<TJB3nN_T3`_q!al8eT0OB{<3rJ+y^Y^aWO4YW`c=Q&?G#As68<QSF#`jR4rGIK<X;EnL#tP+SQY3X)1&o*zPr}j;P0wZy*wAG}uDSzQmokqD-?ix{|y91hqypD2j$fx6P1*boc-{!tbgEOpt)V)78DP`FzC{Q_;3efzn|2rHM|IJxA4_<6-&H59$h&wVE%}-Ap7SK3-XTu{`$wbv#m1%8tg6>b+5Eltl5J9?A(=)<jj*N!wt9>bMcsI@GTi0Vq9O7A(jYOsp4B!O-Rk*2rP|IsT48BC+v8K2IrZpa7=1<Kt~argItfD_bVFg6hA@OLI%TFN>}J>{`645Uzc9RgG_XWpb{Nfg9W=S!+B`p&Qk+Mr&cyKZ4?qAGR!quA5SspQ~yo<fk*Y;KDr@Cu5O1JW0{k`~|dg-!*`JYU1Oj@?~^!s-dM9gGPie$$vEJagI`p!gA#4r5CAjo_HB0q%30zN{TD6tN${3Z4XZv-+S}^xg{8><o?)2omUf}>%1`{o-P;HwL|u8uFPPFy3o>U<32!&D7Tn{K^$jy(L1<eE0H}ZVh!)o?m39%p-}L&d-~dXzLKa|^w3(+Zatr1GA+>$y2xur%DgP0p8@MOf{^F{C8(Pn2s%gaHqp%0S-xFOp6vko8PzD99&rL}bd7)@Wf{Wq@iI8z7V+S)wq+^EkvZXRL4dvP4)@y_W?Bo00R%J>Fhl~-&9sn2X2=k@NR?R7bwYC2dtwd;0r}m3f5N#w)$zes5`bxllmot=!&Rb>=oQ_&9rCN-IXh>VJ>fj*K(7^);_YyZxzTgC$P8_P#aoXt2S*}6ClH_pGsFFoRM3UGhK2XcT&5uSf*!KIo}dfM#zQmtaB|KYY+cGqL5_V}q*MmZgdbVF6@&ohQI9zrQJF2>eHR<kyC8|Mp<P-D6;>atv|>A$wz<K&NdapjB%Oecv{#{<kYir8cla37U%E=AU%u3Fw=q~0g=m+FE)=n`_7)6I=%aHAN??SQ6;`$*iBjz`8QJvynVD3>lNkk@@4^v2i8ATMYo`gkPDTpiYsU(E?AW^~#02_a@QWDLtQ4Yj$by#%!q4CgebTr)zn>Or(6wahY|H|i?}Hk`i@>QTCaW)CD^LWP)ME?=TS{$}vD@`~n13W3MMH5TuC;(qt2knXd&|LN6vSq7W2~M*zv;n)&ZkCy+AaX@0M+#!e}xkpYFJ6@jM-Wx>NrkoIKMhH#+LVrjdo>GE4d;xh&lotX1z5-V!cbphyj+sXradsrAkObaL7S_l93Fu<<ygwdolV1>fAD8Lk6_o&U+t&0F$kKox!C3Q7xqC13%~=;<v%;OZxw5id=)itLAoB|9e3c-|aD0jMNuPk%OgJ58-HJJtU1LpWk9tp2f<8#{a_ZyrPuLTOw(AZLw7S;A=WCkGBLGXE$$g#PTU{!7tR(88OmWoJACq<EOm}Z(yMFS-DG4N%PkgzT3s~7p!F9T=sPx+e4E#sH{0-7dyeOj){zJxv6Ca5oei;idO`+M^(^-ScP?Y-u7@c4)#<Vo9CV$uMY}^;7;TgW1GX@l3U{63vo<t)qQPOaBT{%j3?+-{@O-tcrOVbp|{i*Ug*e`*O&3CA*9qJ+!*=m@bn=qfN8hbgkRC9tBWpTTnF^qD9DvYq~hXv3ahweDyGXpj7Bd{!ODjDYnC}s`A(=JS$Qu&g3Dc(k1(rkTmONVR77Q=6or)oCJ7La_2UJ~{?b0p8p;}k^9DVY>X(6By|dc*zH|c=0Uilp{qe2|GH{;V+&6i^<n!kQxPmW)Z_`O6sE^B1VJRg#ycAN8WK1-rJePC5p>Kc*dje8sM61ev3-UAW4<uI&=O@4qq@8*-RkLCVzK$O<)?x_4@po$a>WVKG^ZmNJ%3$8a(_vVpP^1eL7S`nIL~A=j-EQ9`9drEo^nDv0v&eVB*k%>e9ohJ5lFS9KEGXw?2Jr`i;a6Kc7It4&m3NKB+b2DDPb7lyI-FfF%s|P7)|i#v_2(OEK9sh@Vg~%=9W;}PfDazPIFM9}>iU?PjC-oiZIKVvP)R2k@O@iGXbDtMn=Vu_%$Vx00`7o9>V;Z&Mz6pD!)Gx0S3g}$Na}ifgqrxJlz6Wdwe}~ILhqk#X2Bd^DO%twE=1R0La0SW>dQd8W`v=y7uzeWOb;XTdx82)^T!k4Vh@Wz!|u&A62T=Qc<srpYQRyTyxJD+QailB13W!bct@n=HW$V&uDEhWN)5hrB=_uz`GgE*nQX>7%M>YvtP`Z`J-Co$^K{zxX-PeqVh+<L2tSWbNO3M*6xHkbeYiwnQ@)__%3vq8p{Pu<+J}cdMCG92Sbu+HxEq87e-tGMNbsJ<?BWgi6gs*x2{V#Q@tzISa>lhDtsBa5VV6#3=)UqC&2Nk7s7Ci%4X(dm`SUM~r>;tX<Ld^}v_;uYF{n$z!2&|{i`0LwPdi24OT07LPz^&bl(r*CMK>WQfx3X@+9}Xf1^se`ghDj#!V&cd3}wwfdOo2+bmn%l?d|i*SO(+ax|;ZqT1=5koTrh{e__EC!2w4=E~y<F<=chqq@6=3L*dbjbk5Ho0z?rmR(8aU^1B`!HjOmswT=K0BVUJq#1Bhu16(<hQpau^?Y&>RM{t=Tc+e!2!&f?=^!7>272up&E3Ox}AlSrq-+Yo8J_47sQ3-v3vck&D&}<Q7hrEMXaX&T7ER^d{CG51L?;{#btv!i9ap_j|VxnRG_GuMpl&D<c-xOkyVCYCQZdz309X!k6A<;ZZvQeN(1+0TT1~m`I1CU80-^dyLnAn+DvkOM=Thurz`E(ZYP8Ae_B%u3b5kUK$dm}ImAC}R(ZI%L%5%N#|Z|NOL?%KqwM)mJ`%U>$SSp9?WNvolR5V~QQ5kCM|JQqi>S2@De^Rp%0+W2@W*epD3L^FiVlWJn6Oyb+&CAVJ3Qh~2hXEs6|!Q|T=R2RlC>aP{;iE^!WpqD>tPY+VQa4ZuKzHt*UW4k67#PEGYE!m;a0f;LxWa$j8P~4@x-ld*Jpd<xfD(qplA5=`bic_Zf!2!=fZK)zjttGC_6Qu5VNE6pu669N^Lf#k^y=OH$t1!(-5*2HDp9fFvpMjRblc!>$Phhzs`uX+rXRRE)(MK~?{&q^jAYjkQhttQ`WM~`AhIy`O3nCx)eItRgY+GKheawUBFDNVzUZ#Q0<7_V+-dLd6=A*p-*rUpukNE%&(fR||{~rQNaybpgzTwi0gSs9p>I2=n!%23BDZDH0gfPvMe!N<Fv11z?Jc_q+VCb#LUkTZ8Y!*-j?kZw+$6Hr7l3MO?ly*uwD?v*d2kAd5gk$Me%qKf)q8HUwfgo<ODX&4Iv`UALt3aGygLuKJ96`j2ZWL~wUl7i($5ur488}{7PJL#oAWAqn#|;H8x}nf)NPugoDq~&o^y$jFp%W9lp|0u;^~-=(X>VxEm-Z&jy%)^l%iS+MAqoe0#spw5x%oN1rLMr&j}UovVJCqu(LhVP`6WQ=XYm4W8R)yj+|z5zma?&YJwz@#;M^i$m%0QCEGuJy?n(R*sGeBh)hJ9`;DbNfi70{(laP2CSRc`2&D!Jdr8Pf)1OG_CLOF_)toX@WBoV*}=QeUQT3yI@4N0%yE0p>~y6<jc9>9O)1%?W$D&$aL>Y-E#msW~`E=j$5DsbaEa;Pg*c1ln#5V+oF?*wGFRrPM6VmkQpP%>8+t9dA&SyVD3W2&Xqr3(4{ym6O1L}xh%!VfuFW{0Xl&hEw&pF705a^eIK(v^Rmif?>dh;`tdV&nmZjJSsW)xs`KNQV7iML0B1STckQy^<CXWk41aPjDK&IM5~Fn$B69p~neuNcmQ2-14>7+Y9FRdfJ3`Y#6@lp4#nx4>uuH*r=_r65SF)hez|6==M9aR`o!LZk7I7I8tb&^1y$B-k}e!r_Js&*(YA8yzRb#Q*C>SfA9i6qVDL<_=f}n3R&i0P8gz8E+`IwFf!$XbJD>T5)rwC<E#%;Dtp}vUHe;*rNC&*A2NPtM~U=9X)7MIWrcjWIgIku^Z5udrbMxk_=W0ycrc!3y5N=XN-Oa;Qh&TLDFd)nQwSL<g^nEGK_QJ!rE`+QAYCPIFk)^B0FAzhOZq4rLZnK(2c~8_(lGPBaXe_whYhKYRGJa&A0cJ|?8s^glf8LnR^&hG@bHxj`7A2CX{J_K6X}-1Rv``~Ib>~R@Tszs@Li}4Ezf%mUBwE2QF1TY?CN(F9_!ju5-?TGCRqnUu}8D+))zp;jTXN~{JNKU)>LdpD<O9)y<UhM6(sBe1OnlR$+CF|N`x@P3w>^f`5{?GCEq4OEhMMzR`=yQaJG*c8!gzQ=^LI+zkH5)hae{fPA6lkA#&wd=PVJRY<6U9G`;5WL}L%+5g5YPAMS+uw1;eIV7@nX5+5tx&jQK3h3=p2LcJCm(162XG$?7PMfF>s!lV*tvkG~FC(aI^IGsMSZa>$)9N#qmNO8Yzri|%B23OZMtPcB53_`g|0-%Jg@=Y#<e#VNk{Nub}Gl&T4o6xl>EVPZNH_VB_oe3&3mOuTBFXzd@q*X^zf~QWJz8y4WsDK4MX&Gr?4Bq%SyaOUL`4R*-#DaX_zcO|0zO(D!8abDE!}{3L)n~8~ihO$<>#J*HHyhbXlvKhp0+toEbNj3&HV<|~du%WxIl;nRRm2p~2K}6Wg@yt(sF~=t$@#hiT6nNiRdyD_mRdUY1z9&onI^^k*t@M%^5NTo;e+CHu-*ugw7MAa_0oO<5kv~_r8wHv4T)wJZQbGr&Au-(b=`92g7paDd7Q&t9MU5`b@WsNlNs+SdnsFU)$1)P*39yqp$~Si)%XJrLb~G~3I9ft=Fn+;2*vfgU0;La(^;(US!(#_5XCz~X&wmCWCTm0o2fc%3Y+OLuJy<>lVoXVPQIf#=TS<)=L`w*N?_9OfNJP4HDZ_`nGjRabynkpR-xMFGjjJ3dB1OaKJu_QNW)2OT2w=}O7m=^l}bd53*E$T;Dm9V^Mo?b59(^Is6m&wWbP&mWly&(&Z}0t<;kq;-I;k0^D>QvFpaJop0zV0>Vlqn1P14wqrb#ClVH-qDKaz-XnM9E0qT-TP<>petg;iEuIB?XVoHK1CZ6X8@5&<t15+2?b1x8L+tNuY@P;qpUJ`qWk5gLaa9!SVvn)|Y$0~XRlZZS0NOsqRyQQdS8%b5_7<&emd|Fvh`=^UzH=*HA66cN77?8r@OT?VVmd{)|J&9E5eCKzb$C^vI@Nn|7g4W6aYWthWQ2-My{&W-*kr3v=Byhkg6%^B169{H0B^Gg$mwjM(RZy$Y^1C5Ndr|?_AC-^st{nK2D0O+dBze<t6S*btF%Q;0d({qYOd?v>De%xL5p^J~onQ^->I?k7)^a+k^dL~V8Hqbi8^uG3A!N|$?u7Yt*fJv97K6HcKw7a+)c<#h2AK$WW*8Vez%26xH<laiA>&ny4bAJAIUl~Pk?5QyiG;5wRZzTQ07`2UnTArSaF#oFTTXA|%MhX6W!&UMwxfO-;eqn&F)I$-etN_f*1Z{pY<QT2p@XR$KrZuZt<YY0hQe2Ch<ZOSb-5<3p$LCG|68qD426c`X&+Y=GnRS=xlLwDR1?EMBV*?RG}{zY;{&}};A}ewzIt`m#Cfi_@R0)zwwF|xBCYLsB+J;GgNGcvuz_)`$Lf$t4w_A>9?&~DhNF%FD5Wgqd*Mqa{&3iz<`Fv|>*ztEHZ8hz?jMoX$rTHw;V*x9*wO**+<H09EW4o}AnRIy@(8<Ahq@HirTAkalGkLl#-8uWa)C>p#M!5TrHl{(S+kR8)e*USAUL;4$r36rI7z}^mB}H#d~y4>4b#pl27i#d&K<p^Y9PGoFT5l{MAO$4w%R0=ke5LjYU^wNKG<esfCR_6GE4M$%_>2BrgaO$`IDLtu%=e5LtB6>aVTO|VY#xvrAaZl>YgSxjLMa`EVlU~366C5QL^S_A<s@@uKqgmU-pJihw5F?N-Mk(oGd)4_I-ntCK@#Sl5Sqq8AoU6KnmXsH4v|+m@Sb=S+a00>oR{N?kQg2rbi$wFk&iyMvAo%hNu4`D1L$lJZ?PztkkkdYi8oP<sQtG1~`a({~k~<?wb&g291nwld^nhEa?BZ&_1>gw+M&KBQaETWOFNk#Xo;bd3lSu6EI798Qx2-jU{5NrMo+aAji$9cwP%>95_S0I|@(2aa^w&fJV=coKh4Bh?Z|WZ10#5%so48Q%u>j0zudDNw!Pv!%llg(1ThG+MuH`xBG(8-cbIH(Ok#b_yB6<4~F=5J2=ddWyPcItXQG531DBcV-u9osRxzoJdlYpNml_k{8hvP*^vvjsy}aUx_@5uA$gD|<_j`L22aMk*&Eoii}}LihOY64EG?LumUfencJ2T+%(49kWOqR)SX;WJIONMk2Xz7)mL~A}Shm$n@~B5|_O-KsB@j}G>omxI+GbVYy;-9QLh&%(+$*}|0uQ1&36itkXNC7(mEUI`EMA2{xBC%;C;W!T&96>pf6;<Ae)pHaErLqY1M#^eJD4SmF8vbu{!}ZvBxcN^fQff(_9qX7fWX7y8}Q8I`eP<l17vq?A-7*>JixH)f71i_%VoN*x>#}2Iw_^VNM11xwF4WoOr9G=O3E=^itNtGtEFz-#_>Z|30xJe$EOUq1vOP-H!}g&qg2S%w{<fP^3jh=oGqu8;j9YBa}XkhOkw;8rko834%M}b&{MU>CE@(2acsw984vtNHuPMh;F=Ze<bFXd)Bs?(FdVP<7l7KrG{Yo1&g5%1qea{Ukg^c1)|Fp5L&e+c^;^jScd|Tx;SrBA>3e5-<Od&TMwALP$nBWZY`AVIKjnRcaF?BnJ2l3Svzfu@<Ke;g(mXKLU@ozW@`y*8W{5NaCy#$g9GB`Zf<&>R2*AlVwWdd*7SidAK$?HpL{uG&-jn-gk>EGK{ncz{jO)Y;+WGYc>4>mt*Gw;OZ}co@{Pp0OyQ|@p$Pgt5Jg<#Kv%zkmWQp>#Td9J&)5u!4k%vBgnGBpXAG-SzFx~;P6bBEOyBhXv)~xW1T#^j<dO)TV;p87;-@wFo#C5SEK)SuA&qOY1h=&3T<2R)@RAI>vu#z!egaqxzcBuq@ae~5|svo%G=J!Mu3K|oE4(^;Sb-pLw{fxZ~;e=o|=UU%UspQVr&nCR~i70&NddUdgo;}vC=&u6{322e6*gQJ=xFI!T_$P=5mjYy@9JlB9`YEwK>4C{~{$_p);9Oe-SFAQQoOb!q(D*FrZR)I!3eL&FDz@;fhA0HHZcs3TP+7QM8ALWapKG6eTdontZNoD-8G%0Q^(o!H4gwx+FW@JbYGV^aogPY1?q?lNyHULQJd;XHbYa8|swUZlqQ-~P&s+1Z5qg!t>f7-Xr8&ELbAcTSiXiqAJ`&)i-h$)tMj7&Pdu8TvyjF-Zh$&mHiomWrI(08sdl8QwEmr7*5{vev0W1Cn>89;FMX*4H$L>@#`QQo06+9-<m{2;q;4H@_nran(m@JQNBzb8JT}RBUPrZY)Ux}0fspeRYZ%qm%(zo>fvN{MxFg>qxhr^EuUbg<t9%pnVgcc71r0?M<<k$?{*{e($7;Ny<rl&od<^c+UZrRuI<5P1%JOX@NlMkg1H0VUZ5@CS|C}%dtbx9>RjEZQS8=Z=842R0YE4Y}*+nspmMov5uF8}~vbq9@~*@AJD6GG#PHbQ{_F$RNJOhJ{WbpG0wW^hr$4T7vyp3Q8MrjW(&-&9Du>}tlSMv-QJdV^M6XwUiHGN@{)0`jmW@ciN+SnRD5e#5}A`1c+I7tD%4{e~QQXjJ+r`NQ2s8baz}>$2gDFnnQT*iYUWtn^03f^zjYw|+JfA~wodD3<mGy*q`p_@>2eDq`DG*~2KrgcElU3&(DSNG<mCZuwO^K}TROG4+9+fBd+!?z!k|$A72XS+g+4qLowW`xq>Jwf+V!p`x1o`z1tjxm93nV=PEDMT6jrD=$kcdZz(ADV95g2cgMdFoUatExks#f`Ta{=SvKyqLB_dW0-R1mKD`RK58HPVt31=i})c6$S%MXXzHKkXjJ+U)SCOgxj2dH1)YhG<2z(Hi7A{>_DS>%A719|5T)6~D1T`tTr$_tIRa!Mt`u|vT<<5)afJ~Ctp9(|*A_5ggf&a`_7l*vnGv__Kh&>4?k7N4VTcg4p95c^_>@pp5nFH*b@+O38<(WdU6c}>I&*RGa9rd5a;jm=qcEQ$+MPyQ-B!_32Vy&>xy-F&Grr)`<l#WO<7+hZC{xm72^w6`Rxl>vnN)`ZciTytQcrN)>?6N37Xw`&aX`|00WoQ}O@paA2-i?B9|FUdEmo*5_te+zTr`2(_^&!9jw%t$dLZct@Q@5rm+~iP1z>AL8$u4<!>w7#eyCI!&^lgJis`g!xqmL$EVGJNS5bb~xQ+Iv`!+(p5q2zNm~k*R)<MgBZW04AXQT3Ipt=^<WQHE*{C^JynT+AVS(vVHNogq)-H9oHm5XsM8$%IQ-FI;sg2$QvOP#&p;udc8uyoS5;IDYtfK%J?l}_)P%H1>Hh;NvQiFe}-Uh1HXQHlOV3xr1FRQKswxq~(UD!Hi(BGJ}rixUxZ0E3v>Xk^*Z8U$>NiFx1OXp=%HIDb29WX3-<o*g>!!(ye%5kkj=`v#x@fP7tO8S*ef{g}<Qs|I;xc4ll}-!2E=I5HFp$92@QRh>U;(VWgCzzyihYhjjW*%Y^Ea>=4($?yvdrz`4*>CiVNFS1*E8x-lYF;^zP1QhdJ+CX!D6g1gC4Wr3wKb-4C7`qsZxv*$AzCZuBdJCn>2SX9V>C3Fa?gJCcpDF;kgmXSvFsTl6Ci+ZC<HSp{6E&P%ZC210<@or|9iArm(8VOy)MqI1Ffd(kb3XKz23ptQnwTGNuG}-OpU!bkesNjbDvq-IM8Cn5OXUx)HaI+H9>5{V4G|atpPsHu?y*+_zf>%kBhz6;OBM#h0<BT{Ai|uX;yor}7V@#gRd0_>^+nH)whd`73jQ8d|Bwj&Fd#nGUK`peEGU3}e4NE|?-K0+o&90|y0+1idJHfU0b<c(InsuA0-Yy`5fo|+_Ju_zV%~cDc`k-2_t+e_%a~RCEukc8KbkenKhG5M@b7S2xqr@q)^7{{r4EphjnpJC#3Uh7`!g`*v4_w8uAz!Mm@{yZaPjU{`qfD$F3=i$N!1^&vL%lQ*1FPT1|1_Hlt+~GO45;!8(rx`vk@r=J0zh4UBmHh=9+V-sFA1N2PEbW&4Kh_vL^nwvSv4BFjjCxkc|Jv30(Zuhd>?(A!?*NcCPs!ZIc&pc?ncPN`B+`t4t~DMW5<|i`0HR--ZP*w+O@zl|w>1leiobqs0Tmati*t%tRkplA!a{TQlHVY$x0Re{%@_>d>G`|NkAU*@%{;N&;gFy6{*NesecO2n3LB*1{u>%Tl?Oz&h)~qZw3DUThJhe2sSXq2u3YOj{PG=`$@5RSGk(wm}383@RlxD&8!B_Al9u_wL$v@q2tVbdi%&ScZ-(hQ*u`s;5O&a66lo+zkL-7^ehT0nBArh1)AS7-r126l`fF7`t2TeAKOe7o`&vdne7(kQ|(iZ(Plm`C96#%FIeF+eFxG!$21tI3D8O^q{)Db>I?#@_b}8eCzic6VM#gxC^6+-zw1QF@r9}Q5%t@n#)%0$yZF2OD38IO$UTde?UJR$8s2<#kR8io1*Ev6ss`;`*sAKG#p~>(T;F<T?@_S(a5z^C{lp{BF6FQGPt3C(Pfg^3<Rv=MFB0~ivFaj`=_+1+rIXKeghaU@c|C7)RG6J-~2AWHus=e9lVI!A_pU-z5+Q)65%F>GO(QY1wIez4KG8J<ZDdvf}rud*UA{?2j0Il++-w-XcNbH3cn9ASb~W4OtnkQLN=9eB(4G&ft+>2f5V&w4Idi2LF(mcpE%ns%fiuV7y@W9-Y@F#@2#B1;3D|vhFMKo^tWOM(F?MoT>Uu!+|ZxA9%Aa)fb$GcwRDUN(thdZQ+W!W1u(fwnD7Guae8tgE`?>VmaJm@%jRFz&?6yUS>i=jeMox%#Du8&z`?U7PV+{gB~U}HfYyAU0tw`pgsr@?;FKcdm51a~T?A7o8@3y|8EhRbMUnjWgdn12VWP$1$;HZq96}IZi`$W*02VAYk1|N#YtLz1R(CI7yS8Mp4S>)NiMNUu)w}K<ReJnCPknjWoTT@qKd{c4o`pHqb`tI7rL^)rC?r8nA}S<!3UWa>2yJqg^VDrB4Xa?^Rcdl~LJ*lb0;C;yH7b;(JbxU~j^&mLvV?0-!sDT=sy^HBJh}%_p}69LjEl*&e{-LtX+hWAS3D?_Hd~SBE3%GQQ&*v!;=lm<75s=$^;U(^gRk)aJ0ej=Lx_b5Bv}Bqv&|9`#LozHsk2@2j#m>MWnx(FzwIS(4ghCU(B5fCU>D$p+hr>Ub2mr54bInDgC!B+T@8m%1+qk@y?0^*-FVyk7>n50B>*1Cx}63~PiM(cMm2IPQlG=^&`NVyQ6+Z(Ut@Si#tbT7<YH|=u;clj0B*Cq{oQIOaW>ryTaX4~{-S7yV@L)LcK}1x?z*OTD4J2T#CQ728l`Y~P>Q(=w^s#f1INe(rZQVz-9}Kd?6vSiuP=)7`rJc+x2@7?(YElUuC~syfs^Ti63mAXRS|aMt9Re9X+4@mZ3!IhLf~_Kp0;&{mK&={l*hJHztz^&$h;L~DmH~vLc66n3k%D=I`+2?jCJZYd{5q8OR5Zl3l4iD*yQB)hs^ZLxYZ8p3t0!6lR}1JO^k*Ux6X|h>*NUYRreDBIGJs>rNo!7<N$I_sE*FA_E5V_aFs(YU+9mrLtTxS<jWh_SeY(v6UT3A!;sZ0UQ`F>AS=xY<0oKH<gr1eIeS~#rc|l*MeK&!6PTb7Bq63%MD-+W&+_AmvH(Ah*RE9kk%(O02oNi(r{L+FnL|o8;E+R*D8^JDQZdsqH)Psq2)D+P2mx+sN8OxlT~pp*K3$@kq5JZ|Wd9I5y#Nl?_Qw)=DS_(8oiNUPoQ_5|40|&F#4Fpj2CReYygt*+*FM{KTo5cBT-uqp<X4<bzV`ZdYJX{sOi3|;-y5V4RGwmx=T2CweYgFlsBU!jFViY0nt2$hW+P4;6YK4m;uSkC?6*9_qQO`tumP*<AK6M?c>1u##;rn8-aK6z(yORX0L<25;|{i>k4z=ToYYQFL9YNZr<GvJ!>E4*rV0G{Zq%2okPpAUJ~81i?Lu?SEUVQ*j1ioB`*o2<S=r$~4hp$VN8gl5cLKhjol|tCMba?4N$9H<cN>*OZOYUZzHAaj<_oCSJQ0FUt_lJ+zA}YVU9oD6mPpg_=T}vU*?SV+=(2~HxUVoVM~ytj>lGx(oYErn7k2;&)oIJJYPWT`=MMAh`oin{GfTtZUXVS|fNr)joJ3`GyoIqpJ*_tzOW#Cr;?_YY56eb_LnyO7qbWUjEp%gXVx5d+^P58Ys!U3<CI54<ps_R)#_jk}b9b+tDC<&mq7-eQDNZQZgfPR2Nc;u+muiA~$R9*G6AW(NwBuh>Tydr+N-^KP(JsmQKg!{GYcrewo?!Js3q~SSv(X}N0R|r!-8A3r8yv(=#q~EFuKqe<H!4ZO*~jS}Nr!HG@d*Y)3Nk67KaHM*1Mk)~@XhCZlE(|?|F}J2CL{PLvt2=l58y>9r~~7%1Q)4(Y2Dvj@axfpEufOA+aN70k=lAfb~jPD<X92VSfgttd=z9CB&Mzrc;$=MVvo)>A2E`nJc|9Vj4YjUduXa^Ta9&(YF;p)Wb}@Kogijo8CP2EJbzoV5`?%V=XCTN5~&c*LBy7RVHTeg&~!ufoG@!rWk5i#dSFg7nP*1eK9_4BK96P69J#5%e?P0l<{nAH`gMT*Hd)K6=&3YP{)Uf+revo=+D7E`g+2||gqRD8a<MfQ%NgksZN8KOPnCR>6+3CNB6=1tG77Rs-K;1vSf_ehVtktp?4hF}gN1GF%GB!wUVcx|D7STB!YLR5a+=Wil(}n{20}8&71=g_H?E@vnl;!OL!VjlHb+1whEV6uE)3~&814Olls{cW5DysA5vLLHbai!bJ`Ez1u5{Ot4~ldJ`;Gw4YU_YIcpfY3BuDL%8r%kj@IQ<Q#rkx8A==&x`1eS7<(hg;P|>kUIWgDJo~e||T+`{wvxa!TRwq~viTWV9bm>ecys^>X@DQWoA2-T41L#3z)(etq^o44f_2O$;DR;%JVR{2aDr*GDyR4227D*5q<FaPp{iM-dP3~7#`(VASBMo5%G;S;SlvWDEiwG;4IDih<ZAoScNC;Dy?FnYY8~zWo8+R5uTV+EFX~&xd)QF#Z#faI8Pg&gRxbO6yYh8fZZ1*{^7t_Y*4FsE+k&yJ?vr-f>8L}SoJ5vz=e<h}cX6EOeB0N?TVC?yOek$2Q-zrunrkWTBAa0G3=4US<)hjPll@9(RvgEzS6k8v-9M=$A_1UI;rzro<nGJP2vpIL$X*ji`p&pn^3Q@j8RoB$S^hSm@{0p?NNLf=`tUdBT!K1lozdX3(lP7jLIu)S57M9O4uLp>T%9Qy}AD)Z`6jwhFLMJ%$@Jpk?c<RY=U4xj`{m<U9xXjyAa?Q;D)TB+C7a<F%2~|T~_mB>29_d<60HJlXNt-*zr;DzzI0Hj+e~sc={-*dS86bvdGkZd6zlcv>BcGZxF`Pw%?>xC7%e+Oyh~EE96y1Qz$f+!A$9aHN4E~I*;X0esn`td4w;HZ?wf1kPYNidkD&|~aq4s0!d&Y#BLQig{kYsBg1;VRc`OO90SE#vKywIy;eN!XTMud`+Up{z2<z|b&s!yVqD&KfIKA8%X2r~sR`Vc)|23pmjZTVNO@iYvyDsk#o8FE^y{ykToy5CPffE?^qe-fck9u;^&cq>_egoABwVWm8)fV1$LyKvFF_wmeiDbCQZHEvRRpU8TJ%uNlDw1Q+2ZEm+%94$};2h4e(JK=vGuab#kS!K}NZB#=A8YnN>yOM^%HWU5hQ;e<#nOsc)OkzlfQTd9=O0p;2$V|@8D*&qhJ3g|2t5w&1dF{HcyyC|HQZpo}Jm%v5E;pHJb)8wa0kRM66Cp!Z3I>E*O-0IQ#$kI8%D!dI%C>$DAr{In-R=9gdp958%XBPR5B70ns!N^jR{=&(!*^~Y__9ewZR7D9g=xx@4~&CSB|pu<U+&lbbHK6~E1~kuN;wCRq%h-G+_gERviBs?|5Cpc?Px&I?D|<~f1>BH$~pIj&8n0^!#$G}?DSC0A-@^xQJ`@RXX2WLq4CUpJ`T`s!$GlzU>}&uDOv(Nb_Eb-tGSvg8gytdRR1}z;H_!`?hQ@U5jx$*q>$37&TFGD+tGZq(l<IDt`4<`BQjnz>MPg$3dc3^j`S^`)wz<3rsh?6Q9$Cx239{`f}wu??mW_Xie6}9QU{(nLKA-4R)aWB%S8L2cgamjP^{u1Ou;M#ImpvViIKA!FTW9t2Ltxc6G(!$m?jr1S4ETitb#@SO`$qKL?~W$W)cpv#J$655_7nt`EWY47HiXW(JB<kw&0BJ{5kFO@&JE%gZ}>~y<y(Hry&bBVHmfmH6@dw-W8OHb#|y0!2`vIESsGfK#AW9%|)D=yX(b|C2bFp;64^eM+pZ?4l1k_IXXLSxojajxaGQCbUsfKah<rbX0Z6~yG7E$Y67L&mi{);fj3fgmBUIit1W+9$P^%WD=*J(0htTog~CD~chKqvmzZlekOha{P9Wmu)s<5*z$US`6nr{rm;|9fgChM(LnUO)-bpz1Yf9Z0xC5tSN)S69-d78Mduhq2M}E1K!=>2ne532e29^J&kgjAz$dF;Jp4o*iY(K=q>dSo3u~Sn%xZBj}h6YAxAy*tbtWDnYw#!T~hezF3A;zrWEm9;J`x9mamw!%)3y)Axs)KhaMaYpfX6#{+TdCnNh6PIzfV|t>Rtkke`j`D9MHtM+LhfZc1q6Z-aTh@oddPtDa^ir5Wa(6L&In@gnm*;#wWr`o@Kjn?+DJMBu!=s1q~VNv-1$$Ojr{gJ#rlFaA&r23fVTOsLy*XKoc+*-KXSw!=hVf@=uSDwUzF6RzeHDOgW;9T=Y>}R&5~TYj(xcnblDS~te<l78ZegEzd2w3$S)XHqCF=~eRz31piByKlx+u<^1V9&GlKAL9@F^Hd{AcxKrD%;Wq(MyN8Kt@X1Qqa_=&8&Fh)!;e+}j`VMkz0uuGA@nty7HFl>v+NQAcvgx5hJ+hbPG&dV39B^wGv0?A$@W2#F_IBofNg*G^bWE9I22mWc}rgs5VRaYmp4Y20HkkKrT+j0l~BFk|?m$_QRAn|6Z0tl=RsTnL`?ALWc<<K%zpVL%7D%)>EN*Jj9HAMJ6)+@eyr3P%H8=X&I`~o~?wUWpN+tMN1zan!3b1+U-QoSK`A@f<0{P^VxrE~aI=bw&X!j@Z3{>VxZmWPf}JKb%3as~QfbrT;J=zQuF9f|((OAsnWqsassBR~u@a%|-hqfNGZY_@r2vw(H{I!t+!nSR&@KzhJL-_5c=?6nETkLRK!y4x->zGXp%4kVfY=rd?TCx!@^tM4v})TNzr;!BNA>Uokb-B3U0T7{sPpmgEk+b7`}w+!}^Cg_HXLVxS)#|d(2hm_lECQmGa7+zifT^ZkY=is$f?x?`WXCWLp!Gkwp?s?!-OX3g(0%Xj|+-4Ij(HT^uDYR(B5gCoKSQ}Qz?hkgLtZN;4{J(&)K%>F&UO|LgNf4;iQ0Qtn*g~8?!n}s-Nt)>OPt~1!Z0A=BKo1GSNAw}A&0EAtI8d406s6YSnfdc3s8FfCrvz{eQ+#C2<JmgeFan*>SXO#~@HhcJ&A4ISv0FBbpPR_C>THK^XrTn2C)oc8lTkfA=DoG+E+wmhkr4N;b~CPqeJPfZq&!3Dr$d}yX^%x&Wc(VnS13lnw~cmi{pV5H{b~g74fGW!cR)<*lZT2VQ@Dzu;`fts{S}wsOM(^<43ym!GXZW4bZ?<=M3ttU|3G?<Bay|>?Ho3&)c`xT^4$>+)WH#*?A0*geoCJ|Rlw;EX?Dgpc+S|7SFO|3!!~(W|CpLfCE2z~gp@efvmaE~@V__vGZHu>V%*^bIZHSWF66n_=0Fm*Nkrr#$`;=OnEwzz$M<b?edfYhW{4zfXq7cb;|`ff#_J0%28gI>OBq%R*(o2K$X2><CLQYVSOK*xzLVDh{z97B2C#=(W7m8Q#^jpW!7)1oDq~x6EXbaXI9IU81#!Lf6%ly<DYdUXm8D>*%e4GHa5St1Fh@XZp%3b_&@VsS64tI;9z{0Z_L<OL<1CXYMfa4rf20Vz4(EUvtiA^J=ta$7bskv`Hx8?qv83#)c)3RF4PM}Ehbd{%rkbuI$n6#z<3dDZLk(pU?QFu#IK<z8Q)nRu43-bRU9$D;3Fj={OZaH4zk>HqoKKMh!z?BP@+iSgcrh<9!4nbzNndJ5K8bsF1f84Pch{161Zv^E$J)cSS@7e$dh-%AZa~oG{V!{wRS^D<uWn9b;VpsT`pc09Ngon3$lHr1-GxN3Fk07akHxWGs1KQ&XO14%%O%jXn~OB8xzm^$_PPmvfKy}ha5+~~5DYtM1^AYwT=^O#5zN;RB_1Obd2#LPJUC@dO$}B);Qm`GynUk{Ct&dp<o+gQ25JcAYFb6aup)soJIF45*M!IG(tqZEkMZcL2t#xYVUmho{ZD;&)<S#(+mOTm4$s3WhKeD)xEoPpQScx-l_t}VG$RP=IPz8H%Ta@LsYn~o_+M-QN>kWnhH@NV`jlzMmI^gWp<qx}s{@Bm7kU3edRKepP0)gp$>HQp(C7~n7L+G^AD2BoTxJ-I?l!C@C_}I$K<rDI>=dm?IPgq5Hc)KlebA@#^ogAt3gi|tKQp*SUnETeEHA513vY+grthK`&PG_dfF6cxSJGZHOdCmLN=-%ap3g{V9F@IMDB2ieDR`AfhDQSt4xkN`urd&vUiPY@m5`41fY)o7wO@>!R=$e2jx^JJi65J#HyRG#MRw@1fyA2ogXpsF>Rb)_vT6Bnbch}NF?K3a#5(S$iH0Ny`y{HB4{w-!2a|uOc6{@wySPN)Wa5bo8iGPMoJ(A{t^g)#eIVw1<!Of+>`xa{Zjk5)@mgA0#kOCzPe{9zewrkVb0a#?I-GzpA<9Eu1IReH?eUm#z&az>0k&$%8R}}x1{eF-$h{nT<6TS0v}q-{LFzlLXlvXL9#=sKh}WLcJvZ<Un)9(w@`YzWJHbQroGB#;pU9}A3)tLAt#K(&^tq$fo+dwTO`$Ck^@Uz3zPem5nROPmB)#62?MkVVfgsNPpD%JclQ8uHBk~znPokOtNAdhA82xqpc%0{o^}$G+@g<5-^eT%8*N=4EQHkWFz8?eKm|=ijf)2jfNzg^`rl6K4uw&)gJAuEd`6oV;d@|$$0L=!H0JsLcjk2=VV93vNg*W$IDR%AD&DHzG{Et?8#WK;Q<p;%s`5)Wpo-&G2t8Wfu5zt~PZYOq=^V{N*gJnbIuQg__UFrL#c0?`{VEC1RCf!=<<GtPW7iT)8rB}O!*}CH=Fx+#Ih@`_St~PR_R@E<eil%T9)F3AC+0fG|-4j@Zu_)ZdJRnJ|V_dPPgiP4NN6DUrM<wmSHm@2((Kz+i^3bPxufeX|7fuoZEY85ZyL=%2f%=gcTzvCMQqmRF)p;VVzkDVZtBJ<_2;ZA)AsR&k`{3&#7s2+d)0lEVbx6ZC^)g|mrl;K#&E?f24lVMEw`&a4BwtRS3!@SNj$GF5$(lrZh;MoAx)tsAChnUn$*x*&9$Rk5uqYmo998lhN#eFY8p~J<qR#!0KE7y^0<rYq1;UpT5N5dyc51NxprEkJyp^HaPvZ?;zp06aiG>AqE3ijYcgg+P!a}=zm0O?GyFvm{N^9FEd<WflaP1tg&Uho6`21QzuN3SZoIdCdG@iNwyJ5lWFu#&wTb<q8!+D#OS+EPICn2Q&o4Ohx6GAz;`6Gy7mPI<LBV2xVnjbn-G?~p*bZScHqA0$rgBvtX%gjD8C$tn(u+trvzpAZ7-QO&(oG!M;y#Q((hkB1%j|L-ei10|U^p@;&0NN=?MEH*J|GXqP)6b7k(B}dDyhxWpsTjBGD-1DZBk%j~_I-=M8Id}FOvZz5d<<p}06xfoV%w}Rm;KVBU)r*-Fx^2jfajW5{pKa?y0HDuEF`gO#Xxex{3@n989*PMD(KZ&uSc}h#T8gNu94)E1FFEXFBafw>aME$m`7NJxf23{1LfaSY`OF_?oG3m7XTE1%wz!oj0xd7Z~3(|=TA9I@E+#VUT9JqA}S}C{K&hh%tY&@sN6zB2_7x>0Hg(#rk2*Xgtf(!Qo#*nq4E)-dls}Qy)TMYu6+fPr&-`LVKf0KV)0k+`dE=ps%CoxujDo(T;se1nF7N)o$phPUKpi`$KVvbosf8mdTGws)!cDHCpE)bbY^8yD9{4+wKsjDw&Ci1Kh{*YmE3R&>T>rMFJ#QC-rU#DvF?Q$YtY2?g-zIhf9T>=ngGN4AI`}DkNgmoBZ1SKi$ZyqcPNsbwW&A6t%}flpCM+0zAN<ZkwWhwW1e~kefDccc#O8SGn27lnurHCUJJZ@HS``-Iku;5Y9G}U*<sS=0i$<(=9-g$HVz^1APIV-(mcBrLd-=`s_%0->zIyg%A=con)Lb3!&!d~?(76TWwXUuIIyw9<$Z1PgHuz&u`(W($+C_<kVzn-%VPsnMo~Hqh2T4tG?DW7!$g%%6(p2@woy{bLS;!`DfFubooE%J&0SIV%gPZD#fF+w_;PQV)1~a~{^z5bNqLxd20cCEy5e?!L6ez%W|TJQE*TU*%O~p!A<lx0GTRC(rWe@Qy=L6u1rL=QUZL0ysVmFA`g@treBm*5_ivmpT#`bmM6`+_L=KsW>L^o=J{N)+knR8c{x9T<dwo)n^Ce{!7NM6eW&=IawB&Y!Tp=<~yrVLEu{R2vOZ!U$f|OEV#}t8G>mBo098{1(j*lG*d`qEOn5CnqCXgGDpJ?hzSiAST{t1t_$**^SEcT;mp<F#z=<1Dn7H71Jq;mM+Ip7CNz<bhPvrF3U7%_SOnzt~P`Gf{=%5K30+ng=z<_iwcD$?yz>X}WI@S5h}?pC`j|C~nK*KS$?On)fgu*+46`soR;l-%0w)uvHte9f`}<dd(WINiU(VW^5*U$G+kP!-hmyw)Ko4g<6IB&p$HR0?dnn-~F@Ik8J``q^zN)?RH$|2MP@C~A2#@dhq~va_LLL5k7`k<Qs3cn93K*_nUf5rAkHnRGX7Uq_LF8C+y@7+7*6pt<1ypQ^q=sY&G3jtToP*<x__jd=39)I(v)hH%(>&jF=lJ*O9JUTW@;sO+wbw#<(jL@<}($s5s51t@QXxpZY>jNuS{_Uh$A28FJ?F=CIYs?xXDN~XKFd+&=F`1?=%G@A4)BTaZw@Q(|)kspiyEX@O%DSOh6>%@Bd9o*GGlJj5eIFpCq#+=eN#^ouM#|}qh`<e+OmRcF4RqtcozSmllbX;e=ie6kn=RRvs`jMtbzs5pQ$*MF|lmQcxc}a+O9pqxCQI+9qfMTi&j7;@>UPacNZPbsvqV<~rrnS3d@1rAOBk{-&+?RyVf+b5faGY-BB@TQPEaKen1|rqR>ZFck*{N_>_$@3Cp;Ae;HVKKHB`bZ{gN`G<2ybIi#>3InHT|?`6gU;Bq7BID(eyB1;^&z7klogJD(NAKP2>+qp$ixhKsF$B_qiwn-<g6AG>+;`32ZH=NpI)@c*$n-7ptJJU|&EKiuOcu*X{^3uo1*{5rND4;bN}z0LzvduKV7VeTP31eT=>cas#>C@shQoP+fK-6&0Vl@Cs?&{;dh>cY!JA8=dyr+TlH;bwY6AGL>NhVP0*Yo1U3JF%MEOG#eGY4w81#%IF~3fo;Oi=*4PKn4fK>Vkl&7JUZQi=3YR=CxXs6WC8F;bBh4@l4D)0d9D>DfSybXmj1umln-;#=;WL5)dEWnJF{a(%ZF$vG{~NZXE7AW?=JB-T#I2H_fHy-9jU~JD<6obUS`8P-+fARl-CsA6z?`RJf(QnN85eV2itj%G3v?KB0DRM0dnKluql@kWT`6SxchTS4Ir*}(OB3UF7}rZn_CMQep<6|1^00NnRI|jUmN&*k+yG}$d?TvKl{f8$q}ZpAq`;>6HcZI0!jZ%!2@Lr9@1$#aZm2^MNmN*LBIOW3(ON8Yae=GWS9=)M03jrnurwSrHk(-4Y%8?3tPX#vhx5r-_tYNmx$!KN397qOytF#K@^@C6Bp}){Siz9l)Y87D810skm(+Huv5GB{*Hw^##o=1Po2nr+Bru?%-<22t0TZM8m!u0d<yPRXi%=k8Sfq+&NUVo<RXx2gXzA7(nOM1Dqje{x<H-(m~0^D9Hz^0k_tt;hLIVaN)H1kF{UCY`WxH}IGJ&CrE<ulQ#Cn*3RZ<Vyz|W~M<Hh&S{Q2;XaW3uUWllmkO}G%6>RT49d)~)brb81m<e6d&1Hb>0B~AOWvI9B^U6HNADh-H_{SIZKoTz$cHtCK1}zfU`iwq-blrH%4JF@F@xE#pt|HK#pE&3=)@k@Kj7xN2TKJ1vf?#mLSa}H`^arn$A0(j#U@R*s<AR`h{fi(Gnf)CJcsu@s3`-U4p&O4?u8oqS!bJcUutdZqGdatsFJ~|EL-FZLm1@g*{G8zcI`|I=e6<9ux9#kYwc+C42F2b}7K@-L4nXCQoI1*k|M!ohT86^C2_}?G`No@q5Q#1ba*+H<iv%=-17gI=Sj6gD6;@U7w>T+KlU|gQcX+m=CY}_vdNZkf#|Um}7?bPBuQLiM6BRm^LKjd`z5=E)0R#FM8a493v}tS&|42-!D{?U4IRcsg@RPNvyZBZ3g3}0*^WEb?5^LRcfpkZCp!CMtd?&EeXKxQxr~<g(-1~DHQ#7I)5RIlx1sl&79$0VNpdrDwmvrI3hNC?VLX3&r#4MA+uCaz2z!jRv!p@%04j3PZ`=}6@MKPu~|7zc`sV{Io;Q+qrPj&t24KLgT_IXQPub~)egewF}1OYEX;7o?94e$_RSV1FKL~Kzsa}c39k-0+Kx~_G?wCmvFx_@zb#C)!Du>uvQSl1ORvb%d{q_?C^&Adb)%rIkw5nk#7(gN86mI`MHy4Iivhyes@b};w5NK~*O<!0lYqT1s&&auj{*D?=_hmL`|2rkQhEk(c?*joY~@lHIUc~KL1d?`<9k8|n?%-7G(7cb{>xTy+a07w7>(*+!^@)ZrZOClb(Z}i5gP%fJ*O;Oc(WmLHv4D^OlVfJy5H~T};z*FHusBx`}0-KvcX&|YkH^H`DX|1+p#jLp3O?+Vi1EZVz3$?L8HRbA0_Y{s|LcnxyyOh2N;ArlsF%|+wU!5;tTb;DAB^T2=DN<F<t9sJHNTm$Sde0cwsGjRe@;hu?D`P2FQ!HK4{8D2K3rBQmP0gAGPl|ZB5l3MxW`h##+~-}4#oREwjMApgs=P@h!<VBHQLOU~b(@UqH-kBiLhh2-NPuz9z}F`Rxm17%aB7G&2yY<36yX8HOHiS~4S?7CXig-^B3_LIeg=dAP`Gd<XfObZ@$?Q8{y*k(SOQZ=RU-pqSsh1nHH*`x4J9+;C2_BWu@(kHT`q%2LI)$^YBUiZ3Q;<~LlwB0fnjcIEt)Pn2_1ny4g$eJ9EGB}EORpr8il+@?3IqUvH>9>-D+A@OCC4~pe2csbcP>geBeZt5kJ#Zv<02Pr2Nv+UYzqYDyESgBgUM{8$<vkp1k@=TD4D-y_KBB;Ycf+^MiFh%F{)arVP&=b)1fmzfRu1lCr{AF;k>T<$`o$OzBH&&~w-1yb?OM-W5vqq83#jwr;2~EG(cJ-SO2#;$2YZE31N0!MLDGb8ATiBsl=x6a;&}cTGNK)4M98^v=GPM%|#k5)ub-2jT!m2mpiPH=ief{;=r2@Th0l_nh?K?v*~QQqspOGTjbK_<!D{_A!n8N_4H6IX;C<j;*0FDWISMYWA!{%Ga}V-vgtv$UJ|oXH(Z&dnBE;j12#xWA(yFx(gK;^h^>zryu>_U?eon+?;kWzpk+A2KRH>G{#7jslYtm&$=FllLgDjnmu>H^t<uXO@~~imF}jA+b5PLX_`JC>2jyru%IOpNtG}ChpVsJJ;~6$+e*^*+-e0$R7#RD2_Lu1nBix-)nkElCvMX16Um+8M{w8mSgdzHJxEzD2*C87PuzqS&BUuafREmfhGJS6%yJWoE4?`<M<G3k9>q<bhQ8PLUI|d<VS$4h4TFjdB;&A=z&)@)U>YQnE5T4x05m>|29u2ckvK`RICzk;Fll&*G;1(!r($Ae{8htCr><Jy7N#v-SuB#Pa67v^E)W-DeJGMU>5t2zG^<qnR>z=a@SnPP*)NzX#Gwfb7Zwyn*@W&0+9=<AKOdwK!df>L`X7AO!U?C8?k<Tx-`5zQOX*QYV1+N%hL60n5gYA$sPX;D3g7;e$Qp@~XXnotWqo$Wul2p1Rq`MoBvK*qAxa0SqYV-G&(atnwZ3R2?han*i_~W!G*UUAes%LbK>1Kw2_!Np{kL^KpU+7ti9|T1tv}uVi#*7T4|P6=l7?s@4tBoz==+RM%KGu2f5StneTc*-fjk-C(ywnN(m_60=<0;i{lWL1dnsLoL?)z0o<!RDAfG-8qkW*2LgY&+rO$Ws0aD*T_u@Ya?VJ(W5V02GPM?gg0a738dmF3#_yC{t2xX1Y#U4Q}s78kmLK*^Hq@g1cLaMtjFJK@J65$S92lQyV6!TNB`ScNFx-;D^Wg;xo^rpVk23Ps$^q6_w%;gB{lV0s-+hW`pN4nPZSMhp1IXzkwmjBej79Cx^Y&%3O|8o0UCYuS<i+WZe42N~@;D+HI7<Y2$CYm3jNH-y4!QfJeFxT>3mw8+5T3p)1luZ>~g;iBKO_(&&W41ny=Ab13x~_o$B<>eGor>}My`o8lzw*a>^NSJ{t>WU9sNl&a(mOi7i@~_47bB}v)TAxl7tI%z3Ptgv90VTB8LIoaPnNir9h)COQ2>ybNKn**h$N;sz-(E#OzwuKWwcZElZx5Kgrd5ZTXADlQw&EFb{RerA~@F=?#6`I6q)AK8?ZokM1*JJ!L%YI?N4&+iGvO2R-5D|Ykf2sAI+5}Kbf=%cSmk0>i2Eax3TLylu;<RQh^)GD>jpl=b=AbQDJo9UQMQ5-qGUsrN3(2|5&?lf4jXCP+)KV>PM@y49~Y&BlHQWoc8C0t!JF^{n5zJ7D=VYS1-@Pm|<baxEB}Ek_5Q!iy%}13)LYARTrUvLZxviv_cb3^H(_XTgdMfH^B>Hnp6rRJn8sFhmNJcSK@?k{?91ATgD2V-&1#bZLwWq<#?fB)iEr`yGPlUSP{#^@wtc$aK@t1XfzrOrlO+JMCvWQ;=Ql%_%7W7uv*CI{HdG&sE_#JybysNP2kNJ>svyW2w|i&-4F~{Wt{>F4Jlko)Pw?2Zd%=4$JUMU|4whwu`SrVxS$O>S>4O5pflbW?!zr86j9?f7{g;~fK&;Dt%dIMaU;&<D4^i=!wmW7uc7%L!q4Y3RU({<VRbjS3U%fF-*e3URrk}K$1YlBox9k$k#wGJUl$UD_agSgOjlJ>=NPOu-@UA`c%$c4wbMDAH#ZTfuam}K%`Y-sSX;O5shFQLmfk3;xhm!*S2tH3CRH8AE2CB1m}q7^epSt@(7VVO!z_&5JB^OlqD<nd`ZnF#cNZ!QJ3zIVBpZYBr{meKK$XLA<I9>?jJ9sy$y3fYF;o`Y_$dQnFd%D@<Z4cb?RjgA)klk$8MZeojOo!hHl7$54`vO<>@ZdfUCc)V0VFjygC=n4b}F8iQi-m_qSc{(8`Ism{2Podkw)VfL{KDHSa7hg;6Ondxc7HCAA?Hj+^2J=@bB(IJQP4Pd9(5e*uw!Q?<Etzn$T~8EBxsG;*oRCDOMBov%K0g>qA-J-BRzds*o6ZjBOas36T-_;Dj5~#85I8p#ywaKS~t))8IFu`Gn>X)~rrPuU^=$cV@#co00t$#q!<!9P--In!h^@``Gf?glwYHv?zJ9hvMrrtYZ^|nkVFFEyVdSQM)3ZG+KiGi0a^2!8qrCtMIuV>fqH<dXl8k^hBf4ya|@+XcZAo6<pn8g0&J9P>7hW`KS3KBV{lb5i&ZLzQ9FD`lzc~(@@;B!9>f{&n+){{ym;f)#*$ecFb8B)=d_vw*m|WiMrQO^yRF(!O%r8R7Ur5W@`?Gh)!=dcQc|e(14~mpn#?pz<>u0aJbz7p)N!MbtQB}hjTAu001Y_xtx*vd`T<P!?tU!vsSoPILhhswNnsit#^9+<aFq!*Wm#q($OzaAhvh;m{2QHh3zrA5c^yG12~>Fw+nyzJwc2WJ3ms$l;g|TG%AHffWSg7X?+s{*BBvu+QXIgoS2vw4b2r`rGb#n+J6@(k6^8p#l)`BzUeb)`tX3^lD}L&@wrQ}rzxpI>kABP{nbTAhMPFmahkcuIUZ^@A)06vCR)_7nHlre5iU&uCNw%$6gHdYA<~$jOo%8r6Hz86`lEwm^LT7zjYY?emAB{sMFTKkC>`}^r}(hmTy*=eO;9gBhtnqNOizM3pw4Xd-&50T&7S+K)5Qcp;7y;_H3sVF^f(V!>(!%!)-eN?U5Sf5CijGPRUlXC*Xv#OZ=GR2LXW<9=?sfR3ZiqVsz?>aPT$ce_Pv$b)8p|x`0&i1mt#i8a`FK(r<KHhfH=5UlF&(vf!#uJl#zpGi{>h+30e#W^Whh*h-W{i^q<D~Rlan8(M673?N8}$tE5muNoRx*%1U2$q;C0R<*KtB6RR!MJ@z|xY1VlpYL#(Wh`(dY7OJ68<=P(|T9+UJPE1U=MPtPL(S1IjG|mVsQ||*42twe25KIo>xFm?1dZH(mSOdW$futL+T&Sctx~TyGAV{M?0303@NyOo3FceASIM38Q)B#FS3J*oef|Y1gipC(6v4}FvAYecM2nI7r06^-CpgWa+#Pv*s(&Qx;;Q;SH)^p>482CAt;`71m#t|^t*xVp(c&MLs-oS!(y+LLPD`#$Zp%h0Da{RT+V)D277x6QN&!0_u)q@{<>6g7eH~7sQ45+(_Hn>ZXN`sjpav<GIcRI79t9*JISNO=HIEVkZ1+8ifk_TMA37pm+=lE+f*iF$@XQ$&aNT^@{k{`cQj)A%xV!m`Y{!#S0lTtn(4P8eo1n<pfOqrx(fxUB@oi#koCPgA1>bwC*q;$z4k+KC?JMqf2;-%cx7kCI{X`NXCZNKZvfK57Gq7IV(Jui}We+HsoKs$0_BB6UM1^Y)H(hZ1-boR;^CemfUOr$%}Or#5{|5y8_GY2VaX4=x;UMH9+m5}=G6(VUVKrGTC1>X9=OnGPL==ey-eE9jyYT!ffyn6x94qE7H4z2i7$l;dDt^vQKjD#)`C=!*d1ES!NfM=LAxRvpsONAjlWkkZ53^C^M=ynsqs=ak~Zok!JT#9~sHDAu%W`jn6M)&pZjiD#qzGKuaOr-xiXHqR1^weS9U4_?taBd2>{>p<08+>yUN!JD|2oBzAXYjq|H6=6d-#@8U3o816ppz!4+*tH5X#*L6v^~p!v7Uc>xw&s>aOx=7yVtF#5%0L=fT?R70b<e*6Hz1V&!by}l<kmN{AxE{+R&4hHZ35rLR?6sY&k*sR+WG)ZqQWI3oOD*8R@8jqYI6L=Scy}7ySYd5_nP+25Iehqs>kVk(nQ1WZF{k-sd0nB3Bt)i1>i$07Q)T<jEO}16s*Cp2o1{E^dhK61Yj<&4(uTndrs_sQzKsS&c^2eI&&Ddwi7M;g%Zy;}9RUa#4dNUQdNAIs=}y)-k<+2BdDt=Jsfuirg+L@z%g|C66;AMlK}k3P9P_1CDwMdmA9cwU_qiuZHfHf!IUBw|qAPgw#QJa11>Ot%b4%Dfxzw@`M}V?=2E1ZVu)m`<{+HF$9l*I>6Bfng%cyw&j&Zxynb#?Ux0KI;@Q%SjcJ=uf-0j+p+Rc3GOo7F{?spZ0MM;;X#~zsj>u<8wo>|ZMS3qiqA&T6CJbP;=z#P-Bq3}Tmabva>tG(=hF5LMC#i6etI&gQT_{>T+4a2LvBbU2DPxg>SB22kS8E;2xO0r2zNN_d%sV|BP~rd*BMD&T-?{*knsvs1=eu-de<~xuS(H7W;OhWGAOBygv3Hzf7y`fngUhELowP&tK+IchA~7#*o^}h8u$ZixpO+UXe4zPKF@|CNMzYWSUZ7|@>8b<`O2E<!dfVr?aqws>8@zPvUXd#b-lePEosoP7eSgx&P`51=#`4QV7?3Ve)|$g+PfbpBF-t(-$bf-$pLi{pNIw;e}OJV)V>$69u^p)Bx2!mtYubUP|%T^w{)pE{%I~3=V1}*C2ju2^<lEBS@^!w51AY}A*cAxzskvmDN)1%(kEk~veWC~*xHHk5(v-)x>wQ-ak9l%BuTK$own9#JZ?Tn1(G<zLw0aBB<S)%A3_UX?3^zx%Ef$WZnQgfI<M#66OgGvNc!Hhfo2+71cM%XO!K<L2r)A^v#8+SR!bP6fCQmac7?9~EqXSic}M{pqXGG01}_+c#4Qb>{?d9dYp{>IQu-_AuIwr~j+ZvAYXKzov9-mX3Mr91Uf)_HY7#A(sF9utWZSv8V-t7NKsZ1E$P~?H1=|!n-p`qCXGTR?cojC(;tqErelRwy)-KLNEBg;~e(@*+Mg#Gp5CR`P#*i&^_Aql+P}ijNhSnJB=#Ec8jn*|@v^tq2oZrH@TxlTFY133AEOL*bva+nu7097W>;uT>!dew6#N;d)^N?xoLOYvBXwhT}6jj~lhQC2+hD;J5+2sTYD~f7+wl^Il>$TGS!Rt6R(K-z&7(;mVd4{lmky0B;m*eTMaWJK!`q*?seyjo|d)p1gNBJ%m)gE1-Qx(Q%iL-W9c!^Ns3`ej0%uzx3zr~rV39k1Z<Aky{Zn(zTea53M12(K}06ytG&i!ggzG>5ep%VlIfAAf3G2sSRcbJ}S!lfR-<%5C~vd$|FY{5sSu;B`m4r|kHv!k&O1Uo!Pd5Uz-WxunfEGJfx2bSgChB#|h7lp?JoDU1FFm>Q!<c!20x&rBE(fBpAWyU8-jk$P~wQg)X#1&Kr4iQyCsgO4w(^?q;6}C2S9Ap?*QV%pxB6k1!wL4fh_ISYnM+;$=Oi*XHgz_gJBofsXfT%qRK+n-Q2^C!AN(n9<d7h|G+ziHV`wRr8zQGC&n2GSiUoeO2`HOrlW@!zAdeQgobWWroJ736dS}G_)R6*o=`J^T7Lt^k}1c*EQ9V}4XZt&WvBh~(j0ZOyRi|7*RM?CKLS!9U@_QZdC?odhU-xcK}gJir3CCt6ECnaLBWjD{$Z}X7l8YcP!${PeBhGh1FqqDQVvS#u#hT^;lE(*M^QAH>1?sA8KJVX_ZHPIWZXQ+I^x{}!8hGp|bU$LO6l}=h(eRyIarI>&6Lq5t$6Qv*EI94(8RA&t7Hs2cdI@o+<0U1zB3to6L<r;*-*UWF{fKwsBM{I2RJQ(X_OnL)>_l4xfZ!vRObS&~hCy?fdS7j96zZa|21bAt{wD7=rrnE}B{0{`f*A?1u<)eB<!oYBLDfPA1pf3cIGSP;q4WBDXyh0Xlqe4v&f5HZ41148yb4@B<VIH3VLpAay5D^8^15<XWs~zhcq?l*W7HCK%FU?`FSmuk{u0NW-jGcF#&0*j%kb#M1-GL-LYN~f4jvo*dfw~<>Bp~cecZ{MGZvY9i@RuI#B4ZdVbZsz4It%{J?{Iq;oE7V0$Z!I^vP=pd@oyx%3(ggMo`j__y4g-3crEiaEOEoS;55q|G%Nio?yF}dgNT3(+X+;pPP~OM*>d#LHHTn;2tBrVLEpwaQ@r32X0*YtpS2?kf;rDSK|rSTu7%+2K*v&y*oOvKS#EEoqwi*{^bbHh2GOEt(YQCR_p!bQK52x}u~Eh?JFhm2^$Ynq31l8DUT_v<q~v_P!AKy`2gq+@N-PXsN8Rb^fYbW-mCUIDot-phZw#qu4o8Z-dS*|2%5*efJe*<B!ht2E0t>d9^q#ajJfoC!&=C5#QdIM^A6l<cSJjH!Vx+HK1C>8hSv5d3z7V)ZC~Cn-0p6T`krNyNZvdM7$y`K#5ZRYrql&vEll_r!L_>uDB985AcLOjPlM-qiMQ6yZ7!5w}IBotZ(|@~B<t-smHgs!9s^fiRlewH_OPp|u!XU0C=^R}>>SV!`!SwUcB@}}a3k#g<(2(LxTzV?OJ&*X_bHEq1=6W?k{+$F8nlzVDC1d<L8Pi&#vx>UO|F2qHp~h-u3~3lf1ec_~C~mL-=N7-m9Ln2J8r&q|I_*6z=9=a>R=~&O<Onf$T=@Jb2%lWfzXwp(Ql)oqT3!5(-mxwkDG0yIYzfY7O2xLOp3DNWJ<AUikIn6iW__TwWaYqgI;~6^IG``b89;<j7`+Eq$F#;}g1gr|on6b4H(MWw&}G|LTu$l+I5>tB3q#$jR&hV1IES{gl;Nk8l9{3XT(@aXbmlMAhAwjMhSo2kX{4i+6_yroBpetV^de1d)81=_2~7bMR82@{9Q8NJ=*^ua<^Mk1u0ZfOi%3B3zfT7QwSWJmc&1bU0Re0~6)LISuP_<cVMoJkXWz(n(g5g~eohWr^IGm};WU+}?f8297n>5&7iPQL5M4FKF&)Pbm`%-DF%E=Hbfk-Gb!~)g2DxyGa_1Zvp{_oVjB8ACdHvY*s1rk<tqHJeBxS>?ZT+dK3MvjmMcmf>2GmvVHS55dMJ)&EjS0a>d_5p{=2yf>{BoXkj7T9f>ag`!u)||OXV2A|Uv#K5VY353a`y9{7W8RQABwm<KU|LWzcTE91kHzPYPa!p04i-|5Q7xZYDbDu9x0Zz>4$~p$+pULS%y0hgnw?N=J8oejW+k#CYSDAH%Rdo%~4UBho-&CVJz?L9k-y3du<?C?<8f8M$NNpJ-G#(u3J_FFEYu!FwN7UDlmpH1t1$&9~r-j^q(qyhZMfnA}s~m>_20%;Q_&&q1zjgm3;v(f|xhQUOhgG<r6ofN3sL?%o5CmII4}*OoqfDf-pHDG*O~jKFe3)^@0tVL|fDW$8k8Wv0zLKPK=?~J0`I+pHPv%7vrI)rqb3(GHs221D&q}$pfEqZg@_GKpC4<;Keq6Il16@z=odm78(=P|15CO$Zh(t!fhM&PGf1$B6;o0YoMeu!{P}q`@;(D@N9c#zMk4$*pTI^ukv>c2M8j$+f>#uv#Jf>+R=>C8h@FzrA>*k%CC62Q#i9{!#;BBVVsrL|IkqNR!^J;<xVM<vhYe-8|=4RF#33rOG)Lqt{3hjjS|HY)*!nLRI@j0ysZ+i-jl|(UeX|eq%{1{?@xAjVcf)dGH)teL7xTG3pG|P%{kPe8g|b*MhWy6l*A1w^jT?eJtmsUUU=zD;3qx{w?*JEr9fS!mrZ_qo9%)+fb5Y#%7e@g{6_5XkVIl(zRQNsv{7o`@tIeD2L2XBsM4MN%1XI~^(sHnlBFnTT!{41#z!L&dpIZLToewCBbm|&O%8uG>(2|y<$V|VoddBvJJ`ZG?bE1Z_uM+Z@!Qk!gp>7anfu-w4hct!otgh#P-Hdh&VTCFQ+ChZraUxgJ-n^d5fBo=Csse^FB%8XXGu)roX9p8FxVh}<yU+H0VdAkqq|~#BFp@RPO8gsG${|^o&w4eZKGi-bep?Sx9RQ=`5!Ff0{UfK<p<w7SzR8tQ;l3H8d_G4AJk|lFE!Eq5d6ZJ=rp?eeU^huX9iT>%?Q6HeMW!X*^qjMF};q>z*u`_Lc;O)8xi>EM*(3p{5R(LUu}d`m>HzCXh03CH=kLs0mlvVgZtqFMCbO%Zlh$HfO-4#@9%yjfzWFCKuML!?S~dyZ>7n)g3B2bsluO*5N=z>@qUN@BTf*U1p`@}0yT>2Pv>n`U@t@Z!3!Ky`U~-B_`7jt>_^)0&V)E>P|V6vy!gxc1>G1*(}E{dC@o=M*z`mxmKKF$w~^!N+Y#{cWHSosgSa!GTQI>gVT5O3QmjzJsxFVKgPPUJ`I5vv=alyfZm1p*|3hv~Ls~NBmn0Z+RL%_-pQ?IP@ayf%?eDCC^8&{f-y2WCHIfbwlmwUqsfAuyLpT=krYlZKqbZFUx|<jXhANIZXC{GneQ_J%^X2Iai|a|zKg_(x@oLi`tXNk{DCXyu5<Dhp>SR2;v;?fJ5;N<nJH_!OQ|G2IUpZtlxpUyxa-fZCY%p2Z+cCnu29oPCvmy|lV>98^q6CiHq|Nmx+9imo&B_ZlgLrwMs2!VP@qWBRQkD4?{+u)Tex3yptX?U1ka&YGz$vAB=~f1w*}&IuYA6`^9E~+G%R77&fZI=nU~H7B0m?g{nYnz0P>5-goIrqIt%<ltYokh3`zksYYJ;CGdC9#qqilQCKC_BKF1XBk!q%um7@gV;Q|Z>kKjhH#90(G{&JM6vmZJYvxEds{+}!8?HRId~80WR@)Y#4vw(c+hcBKqU{}m%1yRRJU36u{L4VM`_1^C;aiEy1~(*~PYyYF>+nHcNO4_V`sD?|RqnV-^pEfw%iMBQIPHF4mBYanJ(BJm+vUvLUXPv)(V78c6<C1G?mq&iE=hQF1QRI%U&z>#bA4IT~|^Ze*7I0>jV3;fO^Ze+aVbMe$AtUb)t6SI6$Tt!AdWwd&Pq!DeyU;B57V>4-*<Yq6x*?&#Ez{*xtTznKoS5_R1Y9HhWUziwqVWBzpTAqADF&tNOk9{j|^cSBYmIkC#gx4Zd8$hXm^_fc|Bv=&5s5tl&_v2#G{`w<KVuxZGLDpQ^%3-1#h5QJf5e25C@85+{+%%)|!qLQ4f6fr&z&%n*4(|ZT)4(C4&@5CkLp{J|pP*$v?A%;sA!vBq<9`#Thz5w4F!Pv6qkNFVv8SdAh9R58t?m;kV=@%{<iqs)c(n*5Vtw3kNze-2>v71AMfcixlk8<P=)!cA<Jm7OgPaM-iAP~C{+UdT>43kfYYLN(NTYr<7lLRZEc2CK(bB=ATu)&$FacgVf=NK4ezhUs5MUDk923b)!R3Gf<dGS6sK70Qhm7Zo9e?l48tEKSBa;C+Y!JK`WHl&`4kruB+QXM?LTyXHjZ!Ncb?esVX6w|%+r>2zn8N3~__k>w2Z~ETxRO#CrVZ^lWCkE~$OyRtJ;e||Y>Fn>-AhDEg#yBr7W>c#>G{PZJ&?CI)k$$dZ6v+53-FjM<|O-#S)AT@Qz8{XN|}}I9b-ap<%>poT?jo-fRNm!InG6p@_!jd-E8z5*`8ExD^5xX6-4VjAv<bm51FuC`WdL??HvzZio@=_trI&-jF`7ri<b~hTWx<~wI&g_>R_`Vf$>d61fF~s|KIl18+IcH*sY-Q7Z~8ZD8dY=q#IMwGV!MTzhN(jde181aBUKx>z)r*8Bj++32y|-i{i=<%4-@?9d9nZy!(mGmPo^jGA6XmM#vm)R2;V+d9rC`EIX-8tfQ6Gx~3fRyR~qv`4g6PpujDgVCMi=#OCV{GEGu4HJiEM6@Fm1PN}s}sVV@$lo^&^z1xZ@4zPxMh~M7wl_0-`_Ki5wY^gv7u*gLlA(Ba{f=F(JiB-z`ner`;cz+{1Va#=6H=w<2mNh$d+km3XIGG1&G5l5sr9h<|DG!#3w`G}T<gKo7m*dWDLBl#?E|2LAKNEG>XT=t=_cnm@p6SXE9XmRNp)(vS*3JyIddgN--V5;^SXw;dOd&Hr-eHro-CF)=w*51UTI)5Ln}!14Cy5|Mi$8(L0Gn3!84&ozt-Ve7NHS9R`B~~QEqXYy5Fv$>wLTTHR-^||yn7?@eQNeZlr$PtvfL(T-t~d}uF8=?nzpY7*r=Tw6Z9FC+z$*x-?yj#ai569Zea$h9j+nfNmZS9D*1-JLQ(Eopmn!m*iLE)>z|}QbY=7Vjo`gqWe`B(hdHNP4wn9<mEfuV9H|!07!az>@od<Hq4EvuW3;KSlky9Yx7~CHTn_I{MnTD!T`x68p*rTF#N;t%zcfZfs@}Wx1c=d9UjdbdcR5uP>uzZ>EUno{s`&`b>j9qmP%!v$oZQ$#Kp2xT<8P?p+zc`abfcj0mitFk2I;-Kqv&ATbaq<U@s9#+u|a3V^Izk0yNr|jbO%!QU2J%xrQt-9`dicn)J~d<Vy~t_%dBb8=%ET->8v{)Ws;jJ&MFhSKY{n|8}hry5vulPgq@^Z8K}rBUYzyfX&IxOzx298g%&(qh#v$3pMGcReXtu>K|XJh#<0@t&dm1NDgg}tpQN%wlky6x9S*@R)nyGVgJK&+0lLwBL?90ELImA>*sZRz93CmCY+tTe34gTQq#Ah1NQ=Ez0{&}KlA&=wfJ;njWo-QeX{XHAoV*;JX?6i5J?OAE25ctdk}vE2)>xh`*k~omy|X4M!<H(VD=r#FfYC^Ls4XvzOx`%Xh2BiA|E#e6^X5lu2i=f%R72Yl%ZgxBmzers>C!0%`GdvLYImXMqFSWar2J3SCG8lj_=gp+VW1aeN9|)T$rby%nrTNbgHy%_*De?2wca6EO75sA31qU@PK80RCo%ezCh(XXc#Jv6rvldB*`{dC14}GFs^p!@DUOJI)GD&`d@5V<D_wd-+~mP|z)9;7S%eSarJ1zC?T1%qLZ3Cp@C9#VQbrJI!^CRtW7O>=nmaw4#jfQ+Aqa-T62J&$G9=3uQJk)_o{ZMYlk?mm3FX5gW1&Cft9h`hf4U;?z2|(K0jQmc#z1Vx79(_k2sMUrocHM(bdue&CSOBAX952rCv-Ulzrq3|C-g`rOek96f<dp|sx;~@n&GI<+e!d;X$s2TGIhcy0JY>~@6DV5Cn;Yl%O_%5dk<RJO*%o>G&Pq&F6+g7Q^%L`XEX=V)L7ejO2GLmYUEeb%xAcP=5brfUQiJNx@^VecC(YF6^aV#pWe)R5SSE=Z^t|f6TY-jyC4dRPx2PX0EWCpheds;0Vh?$C;$pHKq<vQo^lH-^7`bqStu^Y8j*SWUVO-mQOTl3_GIXPieAW`RYBQ1i)|YtX{qQ6629J%WKAOmjD4R*BQnvzKBYi-SreM4SI^4@EGnp(UNfWy?-aQ<Jil#&(MJ@bC@-j5@DI>BW8Qa^0Ck<;{<h0{sfv@nQp5kPTR#GyFUXR4@4)NI&1{#=HX6dWPaY*o-80HGsDU77*I=?*hY7Yoa;nfLy!bq&NKtWW4R`4xF&+TLy&p9@Yjv<#%U0m&$Ay4-gkJ3BRQ>xzs_v3y(ObG<#&|sl7z-L!*wBDfBHV~wY4L!h#!0llX-I-c(DSk;OZqJoHoafqB!qw0xJ{_Dz0I>PL|P<D{#(;Kc8QTgkt{uf$QhwX*#a1J@fGs*UtfQeS+~#uGO*(daZ{{r-EZYGoM>4Q{UH8;YjTBP+;q?rXs8jHeqq6fZQQh_9_j{vSnjS^+;DjDuUeHS%)xs5&8ldXbEF1duX9h11R{3ty2-m#g-tgFI5)W+ctI*XuhuDGH9V$_gAXk7>XK~tG4(K*U&jy%zR5c60rkR@u?$oQ<-;f9#({94g#fH>65V;@x*<f9e!rR$x0wq6C4ycVUQ9Qt2H{;7JsZ>w*>?xl!N#r^>Iyqk)(Du^3tiI+D!l!)YSH*ph>ghrvYmTy0ODnSz6#?`4|N!QmhbaGa+HL-gY<>wKjWz#7Jb|I<CT&v4Rsq}gaa;R5FGy1{$69czyH2<d<BqyR2CxXZ~8S61Bb6EZnS<fKh(j4Pt~1h23?@)G(Z>prqUPTM9OOhlsnp*fOXT39~FTCx-5bF<<N1&N+mEHs6*2QlB7DsftpTCci^l57H2PjYFbvRM@v+tOyC`>2~PaALU+*<J({xH^!woyeWzOzqP17_8lckWd?GxRKO8@On6i2SyF2}+P@CLJ#c9KUIh3qfeM+8z(V9K`k{X5KAe_9}AZ<{&AKfbtD1c41=7?QwuViLIK*LUY8%5PhD&{`o$@~t(;s1<lw=yoJP)?Oa!r7(@8@_&+qM2@}AhkKAX@MDcWVWi!@ASEKKJijeg!j1^Lx*XqzDFcF?;Y{21%HgUN3`;zqb2-w=~|ZuEA@o&JEhJ5GNQE2kENsnDbuDiL}P-;p;e`|;G?M@JKvp^1;oVxNz)-~RSN=|6b~y=d9oyb!+6}eP5eiY!IPr<;1Aa4owSGIzoAKSkTVj<B|frIj~*%@-BaKbb(H=9RqL1z!oOl&u{WKyub@JINGwVD<{VQ$DS(K(4P>QkcY~3|I($;Pyj^g>X{UBrD3QTT`CP<+>?}kVtZeRCgX~>4t@AU9>ECDTz&1k?zC&zpKDb6WgCC8z$s_J=W;*7!OedEqEHJS)R^(i$&)MZWC$mhVnXe@XeU&(NEY5dt7u3qgc^Ew)w7-vUXO^{(z*3D4VtvWR9&Dz0aW=KIU_ZFA*5xXymy2C`AIjG<f&%0eIg@Eh6(0x{=B4QZU3`*Mn=!QH>5ph)m5(k6nS>fzv30H9<O7PFI_9}t+I*dVBp#EH!(AuPaNBH2ybJ0an+<Aj?cuYH+u*<vB1%bblb`JZWPot;tpF0cswtys2K${4+|Vm7acF3*yy-|AzAtT=7g`&tWeOZx5E<^+kr{Bq2_46*qfYg(+}6|-GEqIHsYk-pO#Y<<0sgr`R;0J3Xy2#g{4a+`eom@!O>kHkZs@U-Txd<4pDYPb%Q}Wo$QOXj0U~g%cFU@2K!zGe2`P;Ti+5}dVgDPjHzS)<3`aB7fhBaKPX+52%2@<)U%U1)#VufF4#2(`<2+k>9vW{5-rdy|(umgromQ>7d@ZkP1C^X=lT+BT8m~j+xgo(R%Yw>)?BEX}!dzP4`5rL(wh$SV7l#n>pW~~1#U23zdVwXu@J8^70BGgLli<=YLQXR~`2Z&PQ82P!d^0T{h3UiLkN3fzD7g~o?6e^@lzSX{2Ql}hZ$squ8iu%Jw0UbTS*K%*N00IN4Sth}72gw=OaPduEYJ!=1VolLN@F{AkrN!KaC~R$E5e(G;F)s_UYzj{0oNR~;$@A-*><pTI_pF2A-N(wMM>ug!)lrb&c4|~v^q4W-j>`Yjj^KH)`OFHv7DSouTIuT@6iUlxL1R^6fO_TJaM}UVeER9CC&WA{cU;wp`x(N%30iG>y-}|l9R$J#`vs9<*|+oVr^U{Vc>|co!St5xKv&P>p~T=c10VAm7zj(J%dq1N$Jg_(A_aluT&$6Y7~~da{#}nuZ{t;=@5&VOWN)?Fc`S-C|EiN2QdoCX4=YcAt1M!h#i7pmYu)2R6AZk`b;&hrb3(O{wP?OVl5UkB%(?OHe;*NX-h{Fqh;BNMSDlpj=)zq5ZxgUjNvN5RpfY!`c<_zjnP4T+Z5;^Tth4pVSI>at*#nCX~4A|6m8gs4j7TmriCSZkLon?L}QdUM5GUXF+E>dKnw3R8({6%q3S~%GO>(PyhEre2guW`-A$m|(1OlIbw`-TaZx2RVilA58B0jji^r_AAY7YnnNv@Al*#sXNmJj5lB4PaVU?k)6_7_JhZgJEI_KA2T{fOvas!rIw+A8-R#TP1xm4G2sS2~(yvs_CD!AzOYkhu0s9?W?P+aPNPaf{cpF|pVqy@@@x1W4vi9;5`tHsAGGQn<U9qOx~<H#V9*AJ57TTW`~hEyTQu028LqYTE$*Vbc2RxK+0m%1T0J|OJIGxFeJ!AMwY0XnLSws1i2SccY#Vl>U@IHf&6Y28oxlwD=i^U&4qjG|$2G69R^HVJ%Gv5<j&N-@nz_y18acauyCk3AAAA<ePng}*H8a-EhhPe&I|y94sxdsil6&4^MhKjm>pyt#HPh`h~Z+Fp|J<)SqVE*UG%z{YU?Kd>Y`B5z(V#C1H9QwMAF)C#b)LBr?PDF_(uApwv_*az_cf!0cOB@$H`;-?mJu!lnN(&Me2Em(b(vg;~XFtWSC9O3cUi`=S8r!1@Ft0szeRmoY`U<z;DZqr}1XpC_ZEvn>>U*heVda$gPj$pO^%0Z)8$m>K&*w|31ltGbH?=Q3f%a3E7$#W^;bCM|Do3dMjm(q{AjHmf>;t@67>JFEPHqF@Ia*F?yo(tTYNyhFg$9VYE4jt#7qBgDgV@{yB_`^hTkhCKm&SqXGlWw}`Kr{LG7+lgwzNQP*h3S&0SXdCJa4c~p=fSm3M)Ahz1qa>~am*wJE}#EjvS~8u?&8$2e6&7R34HMV<^X3}Qpp9cOz-7uvp^{U!?uFMXcYIbp;CQe+e;Nn=cG*ENTD9tu9=xs?*kXoh}qfCW%>FBhhi^@jGE_JNePs+#?O_BeXS*z9%cEEfudeCbyEKs<3Wf^y`Kg@!-hDVghN-EFx@qXNOu^6?S&dB%r~?YOI6sdUZOo&Kza&Zx;x!G_*EMqk`7DnGu@PUO$IPnr=o1~QwXYL5EAb)WJgiSs5Jx_BP^VB(Sdg@-8SYe`cGrWYV>b1Bj8$7D2Nj&o{%$<LdX#+q-u%fG%5&S?qG6~d%0spkUccW;hnV<e|sWWp;xba`nh!o2eJQW7|H_!AdCc4XW|kbOtnOQ`*8Ubfg2K({s!}py@Ee9>?#Gv;bzSI9H^9?D)|fX<=T52YsM1#(V3Nrgzt&rw`BLGMi^^aK1D880VM!<VVPNc0dxMTGgq^?7{j4Jkm^|YhRA|9bVk_(Mp#e>R?=Jhj~hoF4^KWUms=j5rnPcx={`=Dl-(8=a5b9cpA@zAMtlNPqbkiB-c7I$n~?=4m<rz5{E5Gg9yMhA7*O8>I@51a^RURFw%baFaclr@M&=!(^yDL^3}3-O`GIoC`b1u)=`QPpZrg-NUPl-diHO0IyeIKna0~oxA%f6hS5n5IJBA9jy5PRBld+qWe|uo}2)TFw@Qjy5&OYykIJu^cu3W-px<7om1;4{wBFhFKyHZ9*A;fjP<k6^fk5$Jp+R3>4h`c;2YfIfHA=`KzK#}}uEw6l&CdlX|OtZkX#~6P|og@@#w`8*%BMs5wfAMd5mn%XVC6vy5Z*{;R!F5s^L(Jqa-i?+8i9-!e*zkd=^LJ&@CoLhr1P^!w`AMq2!z~t$@U!EufdPlLG|Mu?GkY82XMNeL5C8v4H9|;N@Pr)ivg=JY)7ou8+ftY4GKN1Kt&XQ<S3;eO;CVoF$WpkqjykY@_99BZVsR%3vug$LuBAr)+V`8mrl|$lGB0CG@rs;-3sX$+f~dPEd6i||#y1XdGYvMTKqiENP<sAS4Tjpvg)iudJgbI4q9>Xu65OmnN-={XjIT|@A{BLX)pO7())fY$^-ff@AIKWSe7JLt!fJz@X2)DRn$Q=Rrc=wHc5KXY@^~`--BqU4Hx)jlBwUwf-yN-tM*7%ED$I^36A#e)DTlCJo+y%TG?cR91AaxSRx_DCF!TdP)EZuL1-EKRd`sUia*^<*Qc9{~{nRv;Z3<`>7slC}%Od_MAXXNkR>hE6JP|cwWeY(hB$o(YctxMqf>#u&L{~}&VOUhIJ5=x}W`y9O==FruQtN3f?MPb+$|g;QkFd!f-l_$Oe(9&v6O1rFW#ZbRN6^6)RI<>?xH#((JRG7Y>NnfAxFXRHsjxZtN5sP-hgy0)CmE9jjK&Dzyos8<BhKZ+;#t265C~$0CT=uLY{->mN+rD~?F}?`yHe&F)^GY^aHxiC2s~;bh+7+G2;AilerX7}1o9ibWAoJ7KAOoMT!C3n`G`?C%I{3L?21N}By{ccvI<$*no;_9$WMX96Jc+XQw=zee~b9aYfUV642;|A&xeIx5@tDrMX%1-qKG5wyfX^;AM-A7@$uEl;GFXw0kYT5rP+1q7B`f}@Y8VL%`P_o;Rnx3!gYpmuDTlAmC3itC6@_=Vt$CbUn%ahPQN7FP#D#s{;Vr`$#k$GZ8xpi=ddX78oCDqgnUS5>}bE%>w<zpSg01vnzvSM3dbgat%PsUL<L%wZx~ONCq3m;DJdO(L9*f|wE?YW=8#CqZ|uylu}pZv@eqf~XB@DDw)(RNGS*2Szj7oazSILbFg3P-DP30=hmfrJZ<_T3wIsEr?92%QA@qf|^;@$ch1XAWr*dG0P8pkpU?cCAReHiva=>GTl;nAbZa-hJ{rjs^;kclPsmgzct1&RpGk0SPGHq}{B!$<FH0b+=@bnbOOpM?ioEKGgO}T`Eaw7-Qj#KAis?$~2!mo8_ws^@ou>(1Olvz$mm8;)#$I;LhKW~Zu$F{dS<NgspGN|Et4TkPr9$>T)?OLfa+AOC1K0jr8sQcaY;SuU8I7rd^m#E$E$sh<Y$Hea0IqjiS3JTJ+c$t2HoY$_xmL0gdu%%ry#T0Vf+yn@Afo)!)BY*DbyznE*a0EKD%I9L=Cqfej2G)s{&6_<7v5lu*AN~%Gvs0mi30#OE{Na8lIQ2@wf@d?uFOYxuJTa`j?-YWBsyIT>a(XAFUy`MXjJFtOxm6!k0^!u5X?RjQJk*um;NHo6*)*U*aygA1zYvg%KYe?;%_N;@1p0yZadub~xD4w|O1>2)=@?fU$uG9l^SsrGU39s<yij?W2-#VMRE{QX0UploJ-qylH-CX3`ffYMR~Is?SOq6`<oDd9Ufrvs!Q!K<79-XHnomF9@(`sv2i^pY0tipHFn}LI{EjtJztZc-g0mh(IyuwnvT->j75AxHy@~}R$8~pIL`>ytCu;&Yl@S?Dq0#q?s6uTn|9ZxPIeWz9oD_!#E@U-Gr|8esW0K$uY9tT&>t_$GBe%HI42}FE&$6ap7#zZXU!=!lrtaYkK|!~!ksYjJOBb9;$u3ZXzFCv*<moh$5e5oX+N$FeYS4VJh~;0z3c<&5Z)?qv5Q(kYcJ&i`keJ3Ar{(XB*YdIE$4E=<Hc>H6x<tpF$T0+p95UTyNDa3Ca5<EkNDbvYi1uZ!2%;4p8kkhSfDlmk@9bt~0vcF5mhh=yQAmCw2B(Ppx(ZWb@tI;ul+a+zTEaHEqqTErHtAZ$Jtr9HCUEur%S{3r5Q5r&dKNx94oMN33Sk$yRVi1dQ2(3%R!*?WxALQL>HQL-=*SX&N>(D&v|g{8Hm?6a;RF9*Fc1@iL5kR4G6S^qQmDV2yQo@<TZG(ZoVO~Cb1({utF?$1Ab=cC7}{alT}`R+cc%~34QB=^U_(2l&l_?Et5d$?R*&QrtUW~mF*6nl9HT8F7K&0u3oUN6@6mKPh=Od4a#4In4kyxip(EGGh5pY!jZ9E6Ec9z@cyv0e7;^vTB(k4tqXFWpE7@mgJC#fDw#2#4d8Wq(JX``vUn7|n^e<=8S7*$5J3f88`9(A77%vU@KDyI+L1(vQ!h*2|jO24BiCG<2MIng^vjh#UV@tkGm^PJQ`vNX+c@J-w!I3-y_JJjy$!h){>TA+2hCw=40<Ch@09dQsnc5r_hkaRGr)%(2ik%1xvj++4py<J)5VZm|xwXp}Uk*f6_P+J}e={K)h4z^VOSV32ak@k+xG+*PG!6IL-Ntc+7k^_CVF2(D&x8Xp&f%uyBBRHicBkVIp4A<|!6Z-Btk}Pv7<)t=U-U;x3NZ!S+GSmpFjL>>4&vs~d?l=#Q3BfOd!ScCN*=8rLg@DfgReFh<RF7oWfR5a)zEcMLm(<c<e2CkLhVhQb+p{Ny0l{`Ba*L5NKwG3Z1@hD!{#~~_P7e=vHQIC1}-Az@NIA7n-5zzdX6v{!{OFKWM0qkxUg_bLpqrVjBn3V1bLIpGw?;%Dau!8zHY=gFNDNsup44iA6*D6;I@_>>;~i}V3Ku1S;eWcR!(a<Neeao$+4S<(zGm%jVa>VD5v*5>A&Fe1wsGG7v|sG4mfAKMPAtMs<ULQ_$;C7v2_x$TIr<2_?xzN09(0cmz7mqeumD@q>@431iqfjW+=g~^5wch$ArlX=T{q0<+a0C#~`lntB^P3m<Son47N{djn69vLixNC!BgnNP9IQ`GiA(lR!(hLnx-X>81frozz(hlRx%BAmL6i{`9c-WLuR0xzqcf^#R%N&)+Jd$mHw6i4h_$=53A)>YZ&A0XAq^LKiN&*efW*Lf9uyk4~SYYW|6%}b9@!6-%ftQFfRa1P}@GZ2}$DYkoy#AF+jRHW0p!c6H_TL>iTeed9t;>ea|tY0fX+dsHmNfQH;|)|6dvSwG480^ZX_A;vE1Z5LJllLKhwki20=G14)WU1pO!zffBhwtg65%<NP4wOl7-jo#Z?GY6GcaN>eT5KgRN8=cjX=;6+7e6jw!&_Hai)_g>8qkmCu7$tv(A__Fs-F607)>i4wU*do}uV3p_}$ev0f6Ue;4ZZ~6cqw-EZs~hXYdKJl$q71sO0uB#&9E<Axg+oHQ-MeJ;zpE+{;w|Jbg7GfB?ckz97C#MPM0l`d*=$I?LNB!#Q1_>0M2!b&bl~MnClpP%`*7<Ww*A^w+0@Us(z{;?P&jawHK_)&x0twz1i5KgrT^=y<$%k%$pB?Fxg*(Cf^tMWkxk+bs^k_ldKC>E26~9wX?KLy<3%`a`1O)f66+jDrZ7lJ3<nDEpY>xL15zEC;nCwJ2S5@wK~#b?Dxgqup6~w_l)q+4#Wzf$o-8nbU!mCDx|FdSGZudZ>T~9uxKf~As;la>7D%0$+`nF<?M+uwDRXbJ9E3-raf<RfEG@d&2pPm|pYe&o%u60hN>qhq<zz#y42=j6rZz+2GjTcXJ0u%6l0*W^+=Lb^(o7jF(s#VoP+o(v(Pmpv0%0~DkKc~uHMC0(eU1V&?FKZaH8pOTiQHbpCw)d#E1Z9>;jc;m`28D6tz<zvoxc!@3Z(p4en@Yf$-Zh#u?kUkF8zs8lP!TZ5h1Bv28{$E5w9fIK{$<_NV_UA8?=N}FbP=6A2`q$wm87K?wOu11+x3>Z(v0?zZFoK#`U@wS3HBlD<Nt_7JE_WP>AI^(j;KKsRUimd8PL6(1hh`4d&p1naX)r<bA0w`;&m}r55gt5*xAyoq9oY3}51HQaLdqfCW>Dby^-HDGfD39owKoQy$$Zm9m2Ad0V2DF=Q%aWHaw+Y}M!9WiKp+|CgQ#riQ-a@|(q)!cb~w?NFBlA|Fl|%0a?RXC;lx0JP9_Vm-N-Z7uahW5_l7Mo<z)xV*}pR!kIC6a)Qx-Fc|Un~QQROa{p~kR5#%(7><dSCuu`uaK&>mrTH#6|8-t9W;rgcafd{K;mZ#^Dtf~J_1sMtA~e=HW<if3tTbp((}Y<)LzU7Y@{sEcYleK4D?S9frAx#J`GH(ZC&Y=tp1VHc58b!s1kH~nlFEjRr|fS8gvC$>tk#e&z~?5=})+^#{ZE?_7QbUD&X4wxO<aA0OzhN2Ii(JRq9w={91nxhZa)@(ojbfs3e;Mo$%N>vm|D{m`04uZIJzTCH?*?NEOKA#cJq}=Y^K6^E5kC%=u>wV(lNiic=`BK(a)zQAL&vG9KvPB+BfAKgSkvPsR-@Y$?Yl(l}U`-=XtT-yhkBI+eXY67-mbHOw#pxeIEGR^S5bX%2+Q7lsq=A{pIZL))4BrznOf#o^{`^8$*j3GBrgX4sl$tOHjVfCMBf>>3G>;;<hJgYFNsTQ8Bhdy{5>E;pNAbKsoRVWlc6hbVlG@P`E+He13pIiExOvJ0inQBbAV7B9>&Y<Dr0wk8~V3HlLycqp_F2RvvXT~R{uPw<Eyka_=Wis3&!js7u9Hb^w7e-iQw37q5Mu>hV>udPb=G-^#LJT=vYtIzyVf`GlhdZQx0z9=M^d(SQ;(bam7YGT+XrgGH8Z7NR`Yeyzefm>Y9rqw=SkK$Ve88a|KP*fil)r5l|Gi`md8QPs<gjQsdIX^#G3!-*R_E;enTY3<C3D$Y<J|A3!ept;c_&_Kxv-#~P7g2NuJ&Zc+gb8u`(2ssp9lgYQx*b9AEfbG+%Oi*Ad~YyCI4qR-rezXkNTl)XtBq2094rxeYDA3b;4-A#kL3ioZ(c}5_*=YI2x|6pQ(}#;q%gLC1LpaQ4|=dz>Y4$SCK<U33}fZ?%D9>GBP0lhAIAipcp<#srvqyRP@LWF5eM5WZjd{X58f69dtnUQ|7&8JJKQQ*Jun<P6Cl?wbvZk00JJ-~3j_mAN5Y*(*O>ejcW2P%Ux2X}jk1$dRs;<PvBxU9cCwK3bwsdOIpG@CV=aKtifpAT#}XU}eiembx&2%OuD8~ZP-r06s|6bB16pT^o!lfdH#;`$9AeE%Z`=V4E-d$KjZS@<z~?p(NZ|0;ABU$kB8P+EG-yUnDKH^%i58H))LH9DG=hYSO~p)fXcIc?K5<$jfCc6o;$n~$E(N(PFvj@pQkQQ^fAT>Tb(2SfTu*Dnd`iQywUXbHkyh6G9(|6Zi2y^5ZaTZ&Va^H+!nzh^V-jI_09q^178Q{8XCrpyY^_+hWI=wd0A$GI@))zEN1hQJ2MJn0tTE05?2J9ka@92Fy}DRG2w^g}wDP|`>V3eiLSa7K=IU&Dy^M9oOw3ALryvctng!cyvAgtBC&GEkwPa%i3Qx>Y=3EUVgX;MQ+-yFqjq?NuQHtL1dhHD){>OcQk@?G7JNz3f5@)S!7-3BGed%)cJ&wIGA%a4mLqj`AG(a-7Se{@5+k-%fH5#2bdWW`ArF}N$6#TG6cg0)MI$lzE%`V|MkrI?f#=d&MGf-R0B>qek7a;<HKx>`-VIVA3QJ$-tLuEB0+&gag!}7YUvC#xo`5UcCCGuQ?{F}g^$X!G9^^!CcOn(7D1Qdyc2N>=Vj<P68#_=*bI=F_)c*OzA@9R-3kj~0Xs?l@NmeSaBscT_=zf;?o*Ux)<orF4n9<G}$5Uk9pLir*@8ogCXMo|^}`SmeW0<DOOI2ZJ@5O^b%7e*q-3Blm(<YJ79hI$ZHOBiys@_q2BNu)OJq**0UnNY8}$;D-a>@04Mjd-MH0++u$aQM~me2HWw{XOtM5&<d7|AIT(cxV=ClvT$I`+<(_Y*n>IKZu)(*dNOgrgH~0y5ehxyrYZYzw>hn`^&rjBAN+O{>3ScU)YXJ4OfP>2v%53vGIXQ_?s}DT|q0!Co`|uIsbSa23+ke5MUtROO7yxsXEd&Id)hmldI}r`C3!oIU?;`i^6gEJJ1+XX=PCX`H2Fhe<8?~KZQ(s)3lUtfn<hu=7YM4^*#md1wS@7M<*ulA6qfn1bK%;lewL0cEvhKm-N^%!<IcRI~Qu|pFK;6TzpsdOO(LI4N<}Bptk++IfL5#C0$lA(q4cnc=|u;THOxu9Pb(OCWQnLc;<_;;mgvuWA7DONes#(ya!Ue8aeD(Q{*m-rW4BeB3X7JT1Cqpk-k~?Ze~W|S3I6@@ogVFo95GneZBSqQ6i(Zj`{WKVY65kbd~LwxzA=eE~(f^6n`>y=V_sDM}=~$z+Vedl;v}*TrQrGl&5GdbeSUQ=D^E_jHcH5#tf<vWTe_jE{bV<7AR=bQiZ4r&PDNqN}CG9uKERffDO*4&`3!YU*6p*kvTu--0`GHe?ZE)cb|q6EUBZ*oN6FIr|m`6V%8D0B5O|p!@2x3+h(!wND$6FXGN*w1??q(*evtuzH0xNXS4vK=?^JjM?oz%#N!pP6Tw&Ql_;it=msJKc%2W4M}){il!u*2|99;YY(I+E-tA2c$gTl%V^ikBCZDOBRfHN-Amkp3uO)`VrQ*W#=~X|fQSlkh<3Iui>NW+)2W3<p3N2Wj4r@zUNZW>Vd9>W}@e@1t1%M!GWNz0XI`!p#kjip$decwvlD<G=^7ZsM1{aUP=LgM1Il%A1*sW_q**~TcP4hXzTV+^M59r^i+W~8$cRT#xljJ>Df1*rk3dE=})ncr?<DwHRm-wvyaH127#=l}vHs`i4F}*ghpCVTp#-jQ6M3{Lpx5p*Mw<^S*@&7&~j#qf=*{0ded7Xs?jl`@QVK%G&d<~u(maAMynLS5ja3&gNHfTSUw18xo8{w`Q(4c3*K_9reGxz~6+(ju@-)F<uQlLdNKCpVP1)~Lqf(uj5p!PJrJZ-t5_naZRJ>LKlg1{(%CclS?XX)B8O|atD$FhPRS8hKc8(Vus^rTiw3l1hn2@knk1U>nN?uVuFj$D^74&Y_?H6oOODgXq;=C>TqU?2cp6DNvE220msIZ=QE=ut2F&+j*aNXz-87j##=Y|Xh}cl{rI7(mF8KJ<v_lQSsrU;2O9h-$=Ilxz1RO8gVApbHq+^eb~&CRykWTCx%D>oTpT2^ZX^-8@<S`w;W_S|$lInlaav>sdw>HP=SU0fqz%o0ETUuk0;jVa1@}N0~>WaN3-Gk^rMH^lIijR;x?c1IY^SrEQia;3!5T1L3}mER1|U(a!wNxm9pJ<(C8;txTyLg6mL5(b4~+Q<H>uMfs8j!RdoBs}6%LO;=5Q*BelU@N<UWFGvQe%v1>e4rhEJ-$tCFa`nz{v*b{PO%9Q*=Fnve1EL1SR64iGd{u#ttqSyJUKJ!Q8CUO9qBT+4v7!0$e*%M|LJcevo>lx$X%tay+3Qeki2t)(KK!#q8{*dne+W>JWqbWvaR`=|ayi-0yHuo!112Acq4p{ZBm;(poV&hC6Y+x8iY}fcxrBEW8x!*%z;r}B>?p<qo)DQXx?{8ft(b%qa>xuF@<TXgf&%>kA`{1tlm5WH$0)Ze<~n+&K*Y^(^no8l7G0<xArR5PpQ@m^#My+BLQ*!8@I__K7`_J4098ZcI08IS-k$0ETbi(q2et@SVwm19U#Qke1{PR(cd`!}foedikLf`u*Dap>-c%Hp{YE!9=h+FX^;!J^?o~9#+tC&%58^_$+Y3QR+c>2uRAdNNoRwG*amLh^zdch})S57WZu!QN9!zm|2Mg57o}7$|8OcSPXBnFIP9bPbG@XtpG{uhGieo*UOc3a>?^rgx0}}gF7JU{?5z1Z@84EJAI?OOo{ScO6P8$vi2r3NtI#EkVT#qc+$^5ym8T7iFDQl}FS5kU}Y|8+E?6oqF;bQC|9(hrKHfo`b{xFYgiffbnay26Gj$}(4zF3NrM}<mTQz@Aq=fZ&tw@l6y%MXp&W?C#v%<k?$##LIDo-Df%s&uS1hRxba<ZKPyZDY#W4MwS)j1PCEwCGW%Dr#(`-GAO8pdL-cm`Ru<$Ce7^t7w`JK#IIHyRcD$$7sexU?pRXBh-(5_eYzU3)FG2z16k?rzwQkP^vxN5y+g(w$@lJ8XyV7blQ1gPi5xw^zo>~&f4=kFC!gcLBP`y$Wg51tOCnS_Ga75P~@KHykD1|YCA;=9eAKDUbtB@82U+HH2Y)Fhi=NKC)+vx_Lj*)xIt5bgkN#xGv5P~Cllcmh$RMknCVi}Gn=y}i#5h$sDvXcXr`o(q&X=o)52!B${I4#Ma3kQBt#c)WHh1J88gEK&Fy6o$vGsLO{<QukxdiMz+}G%Yt-oSY??|M%ZyFm6B$c6$|6fCB}ZH6MwQ6U=+n<~qvEJo0(YGzJz@a?sW`Tfw1yR@Rr1cYfcCBUv|oVcwxuJ+gq3l5*~1r{xj}(TF#XE@>%I{^vFiyNfUKq6C&QNN&=eEf`J8$4;gUO=2FWIdK&%dRdiKxwse(u<ee|OhEBEj!f%gWE%`bvYu<l%NN$G=D>t04Cu0q+Ksv2mlB<O5D0sO3cw5O07<8zt>LWv)21^b<KSr73+L;}*)L4pTKfy)-2FfWF$41wzakgGZ%v*gB*|C!XCeF<Y1Rr7J7@YccqLjEa#&;5%~OklAvmhvK{yD<FIr)?8GC%v2UiS|QNR+Zd#Cu6fz7+E%bKDD*WTGcjA?U=6Vy_rZm=$X($=w%%w4B5sD*h&(%kNniv;bG|Kw2%^BisWKhK_cNFMp|Kz2g7wxap+c~sEIa0X@eHQqc%?X_Jfptfn9IUm*v6iwS_$QOPX}9^bK02fwbiwzeG#SM)(jPzXEY8Oqq`ZEJ47MJeLv};QFkmSm1gwLR$jw=2$44avlnEgrgCka_Ub{*~rE1_U3l$pTKn#j?Oh>8S8Q&fyaCiJuBsUXMRK`XQ_}}r7<b6HNX0U5OC36#P*lsPs-G>uPRL^zieJx^BeK2m{8ZETxBv|33&VgRWP{t!|aP`l7a9@amKjs=VUqnmXu>Y+Dc4R2y7)~8^dNt$-tzIGg>4;wWl+$H9-pY!e9bfza+<Eb2REAIY)M1hG&Tl_<xP!jPXS<#xW7$)%y#T{VmOX6@|*-9Co&o|0m=`RO5ihH=A(%r7BY97^SgwT>-<;k;Q4?tA<N(>B$e7f`N<L{DcM~jfNZNol7fx`fDa-%2soVPc}O-AU?K&48fc%#fI&((aycpUo_vcG?Sh2j1L^kvQvV+ZOq`9OlxoK8Zd&^CK|kh;mj*ag3|CEf;@KzyO&l^aAG0Q4jq*ghknpqOzf9n)aC7eEj|eqJ&M$h5^x*b=xBK7D1yJTmQUHO<j1GUMiK&Yp@wav%ftZGFeeVTn8F7F9dmyTor>E5B&0C?3VD&^zG;Rk`{+avCBvmi=1=&XULONTO6$RhV0JvGyPH|~+rgKu{w%LIm`%b$h9CF_d)(nf&dmQkA|&Y+2=%PXg&;uugJhkubP^B^Z>#RTjLXm86uk}I>7I~V^%h<Yn3!Ly7FpubqobGK4?KL|ZnOHBZw14s4Pts(8@C_-E0FQr?JEeVY_5!T{u^{mjs|?sqej0sjXe2zzJOSz_5vO_T$jmK&IdG}Vv0jz_RpWzN|mNrbT^nMr!P#Vs2b30`Xr;kpTz(UxZ~RLqX)|JSBR1nTmS!)xk<@qD;C}@qr>C)Q=ID_qKP!q;J-d#w~>8)%#G;eZIHL`B#}9VgfJh+Q?20K7*h?pDK5?Q-X!0?^Eycxepne6C(NqxV2J-bDvam~{nrBr*RY1Wx->HG+$=gPI1X{j*1WaWmXwrQCCez}3|D{wm9OTg=!9dV0HEQ?duwSD)rO%N8IysXv>c$TaRjMm)kJ0}D!V5fpa2(5jqS}W$QA-yfR6N%l9De50oP}kvG!U;ri^=!`K9J;m0_JcRE#Ng>&fx6CNvJ|Sw(-AItt^ON3e?K#v3}75Qyp{*QNGrMnI8~&rBc+@ki1RlBr+ljz8?`eSs-6i1qngtG<IJ@h3e)5gM@>kh8li&&7_o9?_^><l&Pzu>r6O`7$iTOZu-=tdm~CDI4T+my)XRe^ME15{|K4oN*NV%4u1e7Czc+){e2$SJKldkf26_%%s~S2qrLNS!l4c{NpkUzeLb?>Nk-yXM!rC6ALP$*#pSiSYTGLfRh@mTXCBF5YG)F40+$`5^)hHfSm-MFjFFrohzwa=zK?GXIx;AZ{n7J6Fmj=wk~P6O8<1mmsNTAI9oagYEf#z=fYZR`!<#0Jh6f0qQGnh?lRV-jnk8zXHWJ<H=ke$gqx|CL#aCo9O2FtCqVh1TP1Zt3PFw6o15M$^B`=n)Krh=zsgpIp1-aJES<+wVk-9++OX>Rqvn@ea9z|04K4pUR0b-eh<Dvn3vAD!N719_3fp*Fg?G1A2C8S^Jqg-!9-ewgX<A>UpuG>CsD#u9w!sf{qI_HhWDW4Al-RXCqQA-Dniw9_pkzx>GB-=bVhZ~EJAkfom|2pI3^Op7Ola4`Am)(D94I~n!ptV8emvu6J!hOkS!%no$z{W8%>nx{*JdnA`(yj;hIQgvD9<+-K~Gy=zXRrw3iF4!U*VmvOMn_@<m$70wU=j4pCH^d1GJUiVqpqt5v&xEd590_ox}U*F{+{-H++8FoplMnk!NziQswTNrq2~uuspRH-(6G=OkVRBUg=JrU&OrLq2^`lsjP%0?6*HFnG1<iIE>^-05DJUuOY|d7kk?<kJObsc^?5KQxtutMUKo`af&1WtI5k!w7ak3aA^sok{=8+MWjC;QUL4WsF!K_hcv9C4xfNuOMNji7RuvTYxB%|Q?QJAx686zQ^1RK4Miyb^!8qDTB-|TcHHo2O}xs9flAxP&^|!eX_D;k!S5V@n;vYCD6Pm4W5vwm8gy0e5x_pT5p|^a%TYhEO$e3UF?Yjy3OmDiENB4!@84{aOxN!dnzO0zTP?^G%jU2`eT%f|i~8?$rk~)-!faVq40)lNZ=0eBN%KKl8(3Ci#1QS0X(?_(zenKX8s?zpSrzwWF&q=wVAcGSV@Qk@+bZ%I;ZGMAA9DSLb%IAvgx9+R-3fOLF_7Kyq^0{G-3yo8<gpJ4Y{%6qG(m#L_4t(uje|#t>qzYD`v3YtB`0Ht4eZyX;CLHWP)qHL3G+OjgM4Yhx{G3*GsJA3?3|L$r#rk=-_*Br)b9;43i52f#HXnTg$%>Tp$Mnfv0;P~pIVL}44*!9gsEIQ`Q3@QlD|D%rLR&U0BKv|V4_X+;Q>4wQ70SmTF%?LBhGx2jDq?uu80`+)!Y%U`*Z(^<tRBQ0VgG__>gq~Ml?9gc#l}4I8fkDvb^}O3m%lqCSq)n)h{;RltU`GbQS9ISrpe|Vtcr|3ef;1g%XHU8NKkHm$6Gs9(XB1Xr?EGsGTZE(>lsg)m1g6_p|{#W^v=jwSZ*=da*8$?ZeUEG?=$Btm$R)04^5Xr8m?hB2S=QnAc6DPFPC8O`)Xh;IW17bqW){uJccS!K3w|aLuzG%5P%5Y&3X5G{S>i3Nc|%D4&`Dum~6c)kv0{){OO7ff|oUqB)>?8772~K#^{4Kcf_T;zTPMhZjgG$(20t0e0q`(R({8^F576t^2@(5AVWc%{nq`6hec(1akFk$Ci8ic~Dh9<1rCAJbPYgWn!Bmnuv>Q9L2LC?7E5vaSiY|hcmx=XYNLfWt(Mnb0Mb?2&oe4_0r9XGR6yTY&;eL;M##eQE72h0KEwpd7uV|l4Qe+*EvG4nRZaNcLf`e+0?hm=M9??-@VcQ(6zi5_Hm2H*eiU8Juy4~)XT482OmlPcpzhnwj1gm3CasYr!JV3{6eT}{{Kfbksz&Fn^cycBkm6|<I)Q7HC^(^ff__7k&P>yF3;4Hso}K2FY&mKk2(gMZoIE0hdY9PuK@^T_W+y19Govn_2PfrlK2z-cxjMS2x(V?0p=!Q@UKTLqZ(1y-vzHmreqFsFfC{)8_%<v5WKc(+NiKp;B2720BDJNywkcM1U5?n_kQIRWOC~ij2b(N;8X`M*>R@Z+CG=US=FXb*ghgJ&+MTzFAa)c9;Jq_z|fN<y=X)O>K>=8#v{xt7OJ9UH~5Xu<Dk*^RvRz3slxXzJd`=O3hMU7Qm<=lR3Z<!WK4lLOm}I&JZE1L7<JFi&-XK1utcP$qclX=GFuP;3b+ao2lt0b1?vuwrA(@w6I3)fa(p56K%fri8M$~8DSNtG+U9^f5I6hM7N^@DTc3^XD#^Y3SbNUwoyqL;*7$dG=cKB(-2Uo$4z1RJ#*z`*6IvtzT_*0uML14IVE)9kQoP!P9?<k%10!%);$`}X)2-DB+JJoN(AvF7M|7d4P}HgW)zE-hu3G|-P?ymBj06dCSTZ6VnNV7T8!sc66eJ&K-XR%H8lDGc`QH+Y^6n29PpBkh%QV<Bu>_@~iG;WrFi^BCuX0yq8Y7+b#7(Zzgwx;>J%%j%J@H-*$Hc9?PO<4$^;@eb^rCu-#Dr>;fv18V%zV*aG4p-Qg^O6ik#Na=S(^D=S4-Mwo`c5}+D(p2^bVt8IvIPJyvFG><E2aY*8~*UZy^|*@f{c6*la5YajYoC-bSk82y#b9ICdgal{!h2FrKswEQ?0E8MT9(40w47=TocdDvJ=Hd37>xkJhXpWp6mO)#Erd_H>M~$3#`Jb<k1Y{Xz$Us9#A&0~ow3q+L@>wEXdGLM@8w$a*)X7zE38+!sFS-F#wy3F;y-dml~8<Gzt+=pFb1^sHmhDH&UgjNh}8e9CbeZ-)CMzN1teKnTfR0;K~;L--%lk@1*nqw}C>z!+BceN@ACQ4z#Pap>?btb_`jkFWM+WtUMEL6J;{)wRH=el&zU%j;pNl;*-B#{1VV?2yjnol`YE(Kdbc>5CIJxEHUVcV!V#y<CF6KlaLTUq|*_r>rG(Xjj+D6m*D)D(m>WMo1gJa)%=vaYpXAH@0`5dhe3C2~7UaIu;^*0b3MgWArz66()Bc*eDR<MMjN&TjhamJ{88J3QNT@KY%PCc2ph^=DJ5C5RnvC0naC~%nrVm&h@jw8B)-7YS@Llu(rD?5F|rG<rCH=fs3L8pz8m$YKqhnL?Hq|`O!e~w%l+=9QqkSX9p|zpg))Bx>Y31QngcmD&5zY?ga%<NWHO>*sqp}Vjm>ktnffxk`qP+c70fJoR&>JsT(luAKC9vxFi1j4c|}c-;k+`K%xoYaOnFHp4WC`aruBP`BNmfqKM)oD{I%gbFEh~>#F~$ly2EkHeM1MLMyBy;Ua|ah#?s&h2U^llT==|)*>g<gEjb^{H?KuTg64}m|CSDbQm_|4b#|2IRgAVGn_FeCrAOx_J6CF=g6fmBQHZBX8Bty+9vM%BiZtIb^n0H_)kb0L8{>sgneP&$p%S?QwN()V(<-!f3AGU$=s`{IPe+(rJ>H+uaa<F$afC|(=s`re?wJE0z^&jMJ9p%Nv&a``|}lI$ow&l^!>Mt*xv{E0~Cz!ls)~}mlMdUM7an9xw_jXJ$t3Lq+8nNMNg=J=iHt80V)=~gAolu5DvGCshn=KOmB@gI#>Fa^pF)HYa}2iIi-M*wvSFMw*Tn!%=<q^jtTAM+_lh(2CgclNd1FksZ~#cfLB1E{EP+#x?W`s-g8b_{nEjWhizbv^-GiQRyyB79GC+?-bMDRK_vs7Hnl1VD?dOr6#JdwWk*HZW$P;}LRQ4()m~1OM1s-ef1-{;O#Ca7))9wgBvsiGk+>_VXzKlRG_hT*9cUW*^Pw`6PJLcj10*5q@!8-rWo*9Ll)CFM5-nO3_axAnzTpR2VD4#GnNkiqF1H^@Tnl^_cztPu6VZ8$lRhZ(kY&@pjlUMj&>zPRO>Dz$mX>`dbQ4`30~~)H!mLh&9IXQ)6(eaRUMO}M((@69jx5V~qd9!|O{z975=^t$x@&b8I!0%!!!)S0ND8cqW&p$R7+gDwVHBS=lGSk!CE3Xq-Ww)R%mr|p6TB1IvL5?qzNZ(Y?Mq<d#qaj%uP_QZV8FQbOP>q-#to&=Iqvg?zm`t@VxKJm3xB1PuL)pzk>zl;GcoMnct7Tlh=OVm-zvyphZ7y+(9x8%Vc%B}Nh7=fGf-54y4)6tw8U;&=PZwfrZ=<ndvh>5er8vwA69rhBBhPX28$Tw3;PQADa3u_>fljA3yrrT@zpWaw2A|n@nVJo9nmT(y`y;Iip{|)r!2!#cng<Iiy^KuCp4quUCy+4?v8V+wYu1+M=gH1OxS<`(=vh2d8We$O(O!Cy-yznLW@aGwik8TDM=xZmN^-Le9Q<uVv`eI1Xh_gm$PBY)eugVcARb_=UkYKGq@5MV=ezIP9N86os^VG(RD`HLD5Z>3jX0aTrhYjTbX_Ey5f`8lbS&w%<4u~TCJi$K0qK~CM5vy+rAy3mv$pP=ianF(%o9mEr6cVYVcxZPI`};Yr7ky4g)Em)2ntWs~(qNuzk55QfP96TtoK>Cn;v2syt1Sb?{Wppu{geYx2{}rv12yE10uQD&TBML?|iDv>eizKNMd?u#61N<NJMY9+SCYa*K=Hg^F~FItOaX)=gl0FPPDR;M7wnIY)A)PYq|I8rjhrWyR51y<_M~JS;mFM5}xn;Ie^}?$h8J1spjASa=Gx1!G^eNaP-!fM76GeK@-D)qBZb^}=@ns&5)VhsEElFHEa703DA1E;c#lc-$qGNN1ZWlBy5GMjDA@&?{1<7DMXRtrjo419SeUB<-WHeC;%4G+>hpzJ+E2F(crD%Y@3FED2=1|3UgEZTZ#`hHu0P1ioAnKqMoH6jjXkwl%8<eQYgQ0U!~F@tKKXo+KnvozBLi=LUPH%pTNL7P(GrMYg!ZZa4OsGNLL~rZ@6)+Z0acO_hKfJlrNj)<*((SxEK1C))R~ZyT1u15+$a@P+yXNKtIgFyPe8v*vI#pmW>D;w&&I`Dc<fPVQOp<?ywet1f+K1|5IgcVl*ctJKopD8lgv()3H#6A;`AQKZ`u43D*|A{cHQOEO3JS*X5c_W%yavKn4+o~*AJb3{%fJ`9#3wC@%)<6UeIKPD8{tDWqw86f-UnJcH^E^ClbC=J{t+FtzHjaLN36<o!ngyVN|K*)Aa*}<0{<9h^6YI!j~d|<6;I|QUDmF|$J+W!7E9HhS|zm5rQB2+NdW_}jV<PZ_cYoU>v{l_VJKtJI2s41&)5y>I)xrU$^Zj6*Q3CFg{vZm&=)e6r_eQ4kR4CRc|czK2@cfx8uFj}do?IA9-iE`M57IXvr5-q9(ks_lyOqqB>`0OXV0YDGOG?MgUjiSQbwDamZ0`~fH;}N}q5VIPU5_B6g65y`7c#YG3cc~%Jxx*MPoC{8W^SoxhEFB0SpkBQ*YO%k_a-U^%_fQUR+UE(qkN}`SUyK75m=QB$*hw*uZctu8byQ7prJJeR_^bi_!%E%335_EopP5DQ)~ooN{0tC6E4@!cMXkHym+=Px?4}?o)!K0PBGqhkOBQ3*IVopkJugDE9V;!otu&6!iOF$yAISCHm&ku%#3feYZkc1HLj^iII(&$oxxyDGN{)rFzLp!bXQ)i!2GdwO|AqW`J(a<M{H2gt-h?8XymJWQf`ZR)cl6JyAt@}5Z&XjFJV<{9;^KeG*3kr{*&`*%DsZl-n^)`t{^ZTGB!dSQI;|qKF_Q_8Bf}g>$TFOi`6$*o0H|}wsQzd%PCBOpbp<jv|82-K<<G+qIu({AMyP;anFAF^PUr_$73Vpl29mbxHv|KKkgetUVy<NwZGacG{%LZ$JHsc`excX{D?cYdX+ID1TsS)<5MgG4BxO}AznYN+rI1B@rglJKV2)3|BEmBCE-=Fpw;vM}t8Ir?Z#$337$%5}YQCBw&NrLhU5eEAVc*C=-#mE8O@W1AYer$%T#$ilO)q{#BpKjgPwgL9daAS<0O#kOiS%ekjo!c?HM+w~-P2&cG^?SfOVE?`4}XwF-E1q01nMOXy98V#0SFhIMyE@&FL;3q25Qh4$e<00%64-9Q<PYUK!~LXpgib>>e^sfj%lMor9e8N41H+O+)ZpPTIWS6dj;yIiJ>E`O7H3vvHRK^7u~N0Kfklc^$4RgoOI^<M>S<Zp4wbgk$dFL#f;+aS`h71-^oNX@B#u#;(+n}b?H_$=v@dw^I-_CQwMZAr8ew<YNfs~kZwM&kC1Sjw0sEJk!uH2;kn6j1arP!NY%P;l!ZZy|77q=I)d?Z5Ord2t-gVxAN<C(0KVRW5XyCLWdP{=r8Ukp5j`O4YV{#a5!9wd@UG}s)isOjtV3Dwm^w@P89JtolTg75L#)poJzJaiHfU!<4`qUd<%v3Y3hf^z;pebWQQaEc!e5$YsLG>~N{V3Bgs<IMiosI$AxhRJOb7kO34hhQQd8}AJ@rC!p1!uhI^x-^KPE@k13DSJDR)LSKJmslt35+k+qbs%3`IE!HNpgmCX<$}Q~-~hhqVML_lYrC6Pvso|L)#;tzu1gZSR^=$}XbFDMh79d;fm&n&T=4Q~Bk4ye+M0x7wQ&e7z$o^Xsxm7+dYRfr5=+DxhnWi@iH?Nx37ZSUf%-QqC#m!c7g`tGoTY>oM)pk80^M?S2KIjKlG*aHKm`6o#TAIejrLy_;)ugC8j1*|;0>EWpA7AZ7Bkdh*2lEJ2?DJCVO5<Z@jWCS8v;M|inTJdyC&60Uur6K?8VH-M=g|KBRw>xn-r`yLh#cIf81r8+Y=ct!yMhTzMm7)6%-IORH+{@P$f9uklz1J`D?p-BM*S3s*{Smgm)2@!5dx=P&mvLR$FIx+^ifJxR#H^J7eoJdLLCDxK}Otcew9q1kERB=5{;iAE?>=uMIfMlCL_~y~JIfAf_ZQVvXq{XSi@K>*Z2$40j$7pd}MT))Y{yF*WH{phOhHOjKlyVv@J(eL0yH64IC?Kz6V2G1Z9-xYmi@RHkAybOIo^v+wy+U}@F6{MlCjdR-*IQE=g)n?Qb>S!pk;!)0B9rae(TeOW+quEQ_8FW9kgYA?tW>k4H)kx5xoB0biSdv^T#q?QCjF?Sc(VB2>4x|_XF#EQ)t)TG;mu}rO!&yI<Fcdc7<fDoG_bp#$MavqKH!PdkYiwyz&c}`Y7U?gM_-L(ckzNQs>Fh3zxml6pvS$4mna7n;A^7%Hdhe+G#+cnrshz^^v`N~J><(k50WE7AxBry)M6R+vLX#=gbBL@u^tEE^*&TAy7Dc%wROil4sXdxNj%H@K$%TD*Q!KbE?2hnFHzjRne*n4Km#d6=Yf7ChE??-GpR*;*B$hOHZL1ja5&=2&H<@l{C(*?>-8JP#iPnmMHPjphaBehnQM1O=Gs9b`db0d7eA=WdQnO#r4mvX03-Y11slns-M8h+Vs&CZ{f(6j`!|<C-PY{%X#n(1me*80mzb{*mL(T9LOG0kQ47-<O$S@wtEwq=%>8Q67a|~S;I%S@?6yDg#UAI~?YN`7Vhot+C{UXOWB+?ys6-wr*!O3%wT7x3Kgwm<a1p}0@ltggP=dP+K&9Ohs>>{4u?mk>KYQW)=ZjEpBIEfY@v3Q-4KQ^X$ww^afn+2Ws?ex*(mDUf7pd8%JkuLZfF^LkxR6a3iB+PIW#pb8AX(Sedh^W0A>Vt{<R}G4WTuj!?SvLP!DKyGV&s#)eZ%jg<2!GvR}{C}GJ>cN)^LmDINFrC4RNU)w~__*HFiCC6`(o27DmdbO<RED8zV~uik6oMD-nDpR~tNpWOD1}>Xj5LL%D4m6K&}Ki|WNp%wwt=)b|#FQt+W6Yrau4$~R&KZ@x`L#<N)L=jmyyJ(JyJ2_P*cLw?!9f2;%<vVhi;+c!@Y^EJDe3j?SP4cQr6!;zTqqkP_^%=MW2U%yr@*3E~|o74HS%gIYP0C(QzM*zfXZ+kFg871s9yZd$_7rt5cD|eK$UMx0Nfi|BQ$H&`pkTCZXsb%H>FZ2C&?X>+IpfAjIFY(p00<&8@AOAV^*4_6a_`YNY^$v?lqV9pCbR1vRz?}^mA3^SHb>LynU(Nj44$C{ZAV-hK9@c(>wO_{|yWYq87HBLBqcsbP4oSf!!?b|<a7a1%!S|MNQ<jv&BzN(g5Do|{C@lnAMR|+8;i`Mt<iqklNQp|*k+9$d&j2x*(qW!c6;oEDRh64y=RrTER)ANP_Qd0{Cub<?>3N0`CVJs!4o@Yf$|V7fE>bgx$?leY4&yW-=wM9g(PbhtrB%1uP9?l-q*B@<jLDQu;;Q!28~qHBo1}DrQ~DzcimfnyV^0qlAl^ss^xGhaVyxH_t<?`uqtim#9GeS<W^NT=Gp-mT;_LfL4C9L6w&4Qj)Jfm^LQDo^UC5wWIo7S%FT6?|LJYG$BtsAg(6RnS?Z0b6-M|djb7A>D8XqCdlvZiH7L8mklZqo5p*2~sH?me*FnfGkhA!`lJ1vmSGQ#>s1V;#9sSzyTs;Ly_htbZvd6B%@ar_<gya?xiSg4$v)hZa);=$Lbgpz{9lPCZyL`yum_V2|UY;|6K&#D?P{06H#KN-!jS8<dxZd;n`&QcvX2YVjlsEfG;xLE<C9~K$&?VSN!eAN}&JQnrHeb=yLZwWRc61k%1wf+j3{c;8qkK{RQN#peU{S{6DA`#@$W#<E2Bm~9?IbKf->tN(egqT2DfQ{CBViFlJpKoZox_r4Ut3J!so9seh5{-pn$Rx$Pqi)R83a&tmp$t}w6>X320)t?T0AEo122O%U0h*goG;u*?_ZKzBH7@et=G)$uJ%n;d+|JdH@{&%+>2mU<`J5K?w&~P#=o)*M3=cW5?Y2RN)SXe%%dppHIwGOm$eX=YN&fEGe@cxk++iJ8rt*58h?`!3n^_d{*3YFXW21G`X|gzApQbx`#2_F$Fz_MbD#js;61p^aCZoo61fW;rqur3SjJdQZ<9SI0%R0oyZ~_~$O*ST3*^Ig@Uad^eqwba5w#o>{@mtqS8vfu|m40{|;|Gt|0x4X)2Y$I)&o9*hs_K_SmMqXWOL95mdlERh{a14G@gqikAOa>vho_PpJ3rFqozh4(*r;iyYycW2d+M_an@n$XsCccxf!nNz2*0R#mLyzK4|y53d9YI9x|Oh%qb|2uA024Mtx42BT88JrJ?QpezSt8k)WV1krqD&At|a>hg>gfBF3<oQR5c=Cs_HbKX4p@3tz<I{8tIB6XqItJk=K_;Vm(D_rzAILWOiqo)ExcZjZF2_oH^Qm&Tf0GP)t8ZG!&Ntk*;h;1*@-MWP7YRNZ`H-OZ)a67vio6m&MIzjGb>~0KELVudOq4H+WMAE1Bq8q13J@YoZ)Lg|@C8SZ?Qh(24Y%aU<4gxW=_IIS5N3a?@<ml#&8GYm@(c6Lt+qV-}@1#j!WOkJKk%{sg~sFZOI!A?w))kSKPmWO0>ix~p3);0t9){z-1OD}HN2-r6Zq9KIoeshYyL`$rME<JYm{v61E=I}T^sciP<kM=r<05QZno*3irxIZ-|<ysy>0rF*>@!i3n;larCqG(9W-q1UZf!?_3{4l)o}rc*ZE$&8rBNtVyuUF(kO`lLZN$e<@h-uzWptu(%?E7ZQy2s48a-Sd8sq}7~`BQ?!WqboA2=4YE|l&=DmwL5RHdCM<Itmfu!-#G?XW?DispG;3`&bgUDc}Ff32WAewYjLvwDo!6VdpyFff!$M_M{o$sKf8Zs-%X-Hdp9;%{{J}mP;q4tIZH8_SAytvW~bkLLTH-xhrzHG@rWyHehtEgY0yH;Y8LSY!kD$RXRe0WlKz9jKpRilB;Q~qckM9aku{#vI{2tv^I%pe9Hn8o@CboW1wpKTViupM(;0T^I>8K@1+8&+7TcvOa*x&#dGrB_8bt_BC%X%bZyH?VZ8PPsEvOxOUQUJ>?2-H;?{?(kp$Y~;mk!1lFq$0BL3gWuEdbAePY6@xV^Lq<xl$kwKH!*gczNpzi5(ebM?M)Ty~JYx>>6C!ie9C{X0SVWaUhb&ONE)UPOv7d8*3FSfy+TD$w-+n$Z4n`^rMC7Sz#&q<gM2@c1t#`fNj%60{@0an9Mgp4>k-AUgMcleN8-oK%ypqFewkD(a5?b@bS0nB2Kx*32E22oX&qi9uLst602?ms*6bf1hyl)^^M5BUB`>Ve-56#{xnX3NT3WhAmRueFB>+4j8okf5L|!2kYC&fB;0)gR$QZIVqO9%q^aAH{zv_pxZQ|WzJz1-0LAD+lgF0{@X#9}k)DgSP-4?q&U#k8Jo6`r$Y|H#?lOL%IA#;grd`f_tzGOi8;ft|g?PJ5w*_!TEAz@QpPIW?*@Fi1H$%8*Dv^70z%5Xx>#qu111r2b;C52Le&}|0I&$Y7lo5o1Er>Hg4EKiuzw9-&aeDf+KBe_WrUi}iB)F=g@Trh87+=|jE#K}dQrrZ*KQR{+bDAV0Ci+3r?PHKYSW7bQKisGHx31%2eVjC9mDk?E)g)tO7gGQ!i<k<967;b3_e*~J6ssfJ4PzJGJwus=B<HMxf(vo=hW)@^T?qlhl4)aaxH95>hvH|YtVA$avmTK%8=+J$tJ*Q^Z(oBMV}*ehJICy9NkV>^xpr=ZHD3y69w1E0-_d@r$p(6dKyfbUQ!?C!vew&D^;L6R8!2mQPj*KYRyw!Zz;z{7&KIG&va8`Y_+N&Rk!BUn_RL<h520@ld^)AnY`gfFK_rVGIS-!mLZshnC$iLN%iS4rZbxWZVL8a!>Q+PD^cXkkde;b*P5*~&=rwvg2#B&S`k74rE5aiGi$Ut}PKY-$Vy^gBF;LR`9ElLfajNP;3D#S;Cx?Gf-_AMl;bzHYJBJe;%5rk55<cGXJD&X8a}KtA=B`GHNJ2`1D5q(%7zwca41=+mvoUu(W1MS!nhUSWd+mv9{7L@j7KF%h_KQE7KgsjsEGi~p-@DP{%ATPQs_fNjwl2`rhPWa%j|<qLRscO*;w&6vh^$vbSXV>vLP;$7DmEN9uV%%4FV&f%ios4H3;Q@uk5bIm>kV>gpf-8hR8-#(0BkMD)Tn#u>0x*2Wh}q6sh80uS$n>2kTTFB#o2}lKq#c}X-9vefQG#d8}7_0DQUI$9yQ8!RXG@6U^TvS*{66DJ<R!OSWiHQ!)rmANE1d*2yAw#Agwt(xXT9=g*lS+7*(K-^OK^e9s*EK3wXMO)mR(D<Fc7N$pIWzyi8|w;t&B21J3vy1^1(T3MLhF=bn!5WYst>I!gW{%QhsHMLPS}2xL}so)@XO_ApBw9FnD&?+lR;#fc_JN-pH@J~zE$oA9154F+xt<+k^k0RRO<T~ys>QQAMo@-8UFEXXv{#MG~s8+aK9sr6Ns78vPWniXtrBBLz)mH?U(rj$XMZ!mT+cp<dCuS{nU1UXyp1xkvZh6py9P0@TN&}89DszgT+Se;_wrnR`DGF9RUUQZw193uhG<1g_O5u3J9uG9^(CpaCI^xv5OTB}~5>6YBuOAjNs0Ysje2NfU?Kiet|o*|G#aWYiLEX1+I_nS$8Kfnebv5M6YX70Sg5%`Lv3q{xzXi8V{4p#d@;nv<RHTJ}BX{y0t5`*%?iME!zmtGb<bC~Fiv1vLbAOd1(de_^O{|j^<-ZlFr^tO8!gQiJle^+zE^1Z`tOGi_%yag?fE5kyi2v%nos|*2!%af2RGajagOaiuV;Lwn9m!(GLY(T<=gZewjoD9K3pFR?}BB3N>XgnVCCK<*l?05RIVT4DCf*awuwl7l$-5m5S%Bp$L)4#<)pFCptu;cMe_K!jcU3Z)?tlL*c+?@r3$Nx~q2EeUaC7c+ih0&ELxsF8=*SOH+zs!<RdRA(emTdha+?y!c(Twb0+#<+|EgDL&+OLwHYm|P}kK?xxYh*?M)3$vX&l52Yx$8j^F#0NDJfzaG&6tv3n96O)#UL9`Qsa9z8Mh@uibHomTAr&8FhLY$Bb-rCnS`B@_2&V<(4B-UqnL@GS`=TvtX4oCb5ng2n^>RYqrb3Qp)1gQw;|Cc^mhf{;sSZDf~JG0*_T5z8yzviPVzu~2arS4hYVnmMEJk<&j9sllHX;6RwU8}w%aYZ-tFYY3D--Ul!Vh<p`}x>*`^-lNzq&;rR<iyW%>HP4QY}P6B27W?b0Trxmpqp{<mGNKDf$*#481jAc69cFrW#KOf~C6--->5Y!hQC4Lqkm-G1tK)BRERrNrGzp7wU5Q&NPe$&!Uv^d7<|glrmYpPfHPyL_O!K2;_FXTYPT7@u-`XFw7534lQtEm9)5JMLRWs*K+j)a=0!%Xl{FMn};m3MpaI<2lWaqNRl`z<4=$0Q&=o?Yw&t#Hdl{3m!imwuBScXc-tV-y^YmDe0<u&Q$j7qT14dg{Y=6p4m;Lc`*DD&T?dS8Za!t72$G{rb2mnMll3yB)Ih@nirZH|C0geW%#s7iG%tK2#t}2_opG09$$x{2LTpKKA`5jTkN6&>ni1J2v|KrH$)XuS6(RA>cOw*C9?Xb!s{CIlnlNk0iAI)`X!?8t702y3mut<<+cwxDX%0evEg@0GEJm(ewRTgU}Ajy5+FvhN=r+AhR=kz7K?<{EF+kcux1dXoJg6CMhd;)ktE>2g?$YqjXqSUG*sLpg6R3cRYLDYQXEn;MqZzSnndFD(M!T=7XuV1AyxdPA?*}^oyH#~x=AEO<x#cj*(W33hoU>fP7xW!d%n@WhNv5{Xv7!t3uI@*I&mh6z+IE)4w<IAE=?lysN-cqO(Gok_BJ#t?D+WK!ZJkgMx_B;u!vnT9pU=5s=R7|AR?2vR<;pixT;+iMNPcq-_>8tSP?9x+$1FF?S~66Drb+m{_Xvr3^)s@;hh>JI5_XJ0Qtk!qs|Y@y9Bw?NDC<Kz3=_x>aHR995`dk`Zo$=x?7?EqOyiKGW<-TnUiydZ<_I>&F3<sdu46;6C4ou9_*nVmt3-?zI*{M8^aN8;+1OE+5%W88t}HcE1e9@dgSl08(TUHwN0F0f7VEDWpME0y*e+i$C)=3dv`@Va-85<`{mri%z+tz(b5*s%*nO?NAs^ID-r3=Nhw$wUB+kWu?s&0ug$2EPRp-|3l*3l6(6xO$hX|nsMw~LWiP%>M`k<7m}JiM1p(sS_0ZH#fVLyZsB=<B!J$WzL}mo&doUixVvG9=C-zl0H`YWF3_(&wsi@pBA0zLB*+>GjNTjca0QZ>`i+Ph1cnJW|O06(7J&Y6IJWLTKu=$53*%Q3up@6tgx7cXc{9T$tvOqPU{(=kCO=&HdxyQHzCw3&jgN$WrF^8L+ZG#n_o12-xv~+=V31#HjJek`mo*;l|h+a4wQDBpFGQ7=L(%{HG5ujiXkES)Yz}l#Rp5xyEM>1DCS}O5!uQNkIFP~GzC$2#FKmkW9&G>>;Dd21PPUzMzQ5i!;fs>1Z=fuD>le&|AIFhXX?Vst2u$pk(fPcD1w>I>ivLDC@HH_D);V7Vg*4&O9fHC27c3vsnMK`6Eiy>AHzj4Z*9%UC(2^hV3jz&X4-t|9%NmJgJRd>9;1W7eIge^I<V2ZI;_v+Omb4KhmNj*LArK^+FFMVNJz(nzir4T>Vy+gn)qyw!^-fb#eX$^Ihzg=CV&#-d>Pes8PjDlN7cLiwj9%zH**fS?aT8dSYt$lkA*t-foGd1Z%LVI^5vQFNG!m~5*SsRn~|3IPdP~Oe&7zW`>drxqtHza$|V4nq!58fGq#shwd*YtpDfvMnML8~(3bn~cHf{5e{Qe>o$HB_I1H<AHgO|{dc!2We@f`PYUVecR{a9#H!0f(iBrYtuX{Ral0RZ>gIHxyN<x`-;^jS~3nK5hcEl|$3}GgP^yUBAdKebgX(O57?v=#mboSqNTJ@~$};A`AlF{zf(&iG};~g*Ul7mT)Q2BQz0%&VB0U#0g^<!Bgd560*VsyWt8Z7tud%c2^w&2WKFQ^mMmcppOu38*5#%q(se2Q6Gpl%tO|%YUM~V>6|3}>X92o#`PS=w;sco!oiq%2&(dW+sIn!3I)pxch-X`-?dd#+9p%ePrxIbyu!|rn{|;X>TnWsqg$-{(IA%<`0+l0ktIY;Veh9#>-gKfM0V4}xW&CkcGp!3(%P>*O^yOWm#o^3E>hi%aFT5EzE<akxnpVy?C(cTzd=R3R-x~w^?2v!5wIpBh=797#wvB7Ig+p_M|cGOAm$(Fcy~ySwUFARB^a@q*Sx)qE|Vz04SK{zeC8f}_M9DW8-r-&c$l;9LyW=#4q&27;Jvs$f*k0D)yd7o_67I!lpT4r?1!?5kakBUuIlM^XtJ14+D5pZE?;s9-DW+t=c+ddvUsH-#FwRvuT&bO;}Pn$9>_vM1iQZPG$9aCWdjW>z&mU0JWA20<Mo+=;F&@H^>XDh{0%}&g2p~)hKg63&oxjO7lMT@*CFG`tAXct8&JkJJ;!8ls;Q%Ynj{e$Q!2=mu7t8j2r#u~uchO;$!(m*s`GJYWq2T8)vPO3I{pc{Gce(Qm@Q7pvVnO<!yEuIw~X}UKXs!5o}6kPnQ4=p%J{eQnuxp7FeU&7y~-%P#8V1(VEExjaud}47XJrH<b*-?cY^Vad;}<V-Y$-VM>}OGiBCAy9g6jDBC)Se13A8V>sK#1X%j}A$$mw*d@c`>b)AOQ`5MVwC!bEtdR~A|<2EUjCqDxJjz>wh<nj9MkRVYM>6*0&-sqMAC($GP0JzLG5_OIDn?hAB^9)Tn-y2jYn37}kgbtf|sz%_Z>XLdNhc{iereXvr;!A!x%*<t-V7ADvAY?E}h-Hk7b4J)xI+NVI+33yNY_><n!d(BWqxjC$XuKsiIW(ZS*^ff}$hfd?4R;$AS?mcl6hMj2Ps;=RNcD(8|IqW>s7LDwPr1sFLm!rU*hy3?7<tyfryFYJ&?bC7qVv-yXb18?k(@Qchu*RD5W!ef_+Uuvwp)rvA?U`d8&s!%m#f^Gg1Tda^`?`usbz*3CkW!(JuRWx-+=|@7|Q4{I<1z(9M+g%aPiCLJT_UhXzmN==e>kxp4C5~H7JFD8Wf(#t!X%3VHTY(1?n|~WR%S<*HQn}<SHFH4MsG4N(CO)l!hhWd29ra>~I?eFEqhQ<7BdWW3b3Uq^Iw0*fl`;*e_U)g+(eH!mL_(;kss1DeEZ#Yf`DhoWMMwDcsV;;EkXtdILqUZm{~}NCPCP&YdzyFH{v3FsSxJp$D6n1a-2MHmPxJs`t<CWevm7(#T4AL#c<x?k_EV0lBmQ(0S!`_<*^Dx-WPW%N*%?mt;OQE<4z>uIt@1jTpXN1;7q^*!bt%hS~C#-lF5UE0Q;B2ss91Dn|+q(Lj*<x;twpG|bZ<HVfcj@yoV;k2b+hp0O4S`{ol0Z!Y<09Fb(+?-C8^MHnu^2qpC+pl}_=8A=a||NC^=bX4nnVL)LtWmk>4S6_PlB6g0ax*dN8H5}m(51IjTwh6Hu8Tfs&vQInK&t-0BMdM`_PIn8p(52DNy}U58j|P>)bw%%)rZ@51G{~gd`TX>I1a0T^)+FgIH%-7T69~lJ-on>Vl$sitSC(;pF%(Q376@o3;WF6<q;hBobXmHTsDuS+#h>~zxKcu>7uVK8r1P81+~dyi<U>ObZ|Ke_(T?n3S!zgB`F;<oPW6GZ0pwaf{kWf7QG;>{(xWujZmK)q*=gd4wj+1bnC%P3TRP<UPX{k%(I8E&#>7VuGX#UdN7&{Anm=5f48fVconc$Wqza#6gKL2aV70%6Rl6#uQX5~{5EH=*D6VU*B`gIlV**iEz2@!yea6>_6|Gou)l|WMiG(DGzkzSCHCrMeEe)*!%+v%<A`eEKQKZQ+)&bayY&kHpow1T(QNQ>=rX%~4G=O-PR9_Y%UA(cmhkJsY*A}v_&+{oE7Y76*-?gt+hk87P37A0#_Ul{#NaCeqq9Pmr9h-BP=Xo=8INiK061@Txu2GRAKZYBT_I$GQ5H2yC+1JyW`GSwN)=Zrny(SO0%<!P+HMEbdhZ>@2m1uG6VpHYlaN8zzK;gWUp`)h63d7($yVS=Mwhzdh6Z<uy>p=j;r!uBt!)aM{J3H&Fkb3Eq>W44%L~tVzuw1dNlR7tjG&pgFv>=c;mSsVHh7Dx4R(9aY#j&~A-=d|dfPEs!h0c^LGc0EE%0ahQv_~TZ&@G;MhPGU`Bt(#@!{DpPO{xfi+e^f^mcitU2xZxP-m|`px@+$*gJ}8NSN683M^M^S&A6IfyB@V;M1*BlL}*Yrxz>t7^xWeL7M$;f9-gDsKdbkCMR-!K(UNk-<<J~iPrZ$*hGW6KJvq6HvUJj9o})sILesZFDP*+_rby-^x$?_>ATyg>WYh%e7=xq5h<)9H#VXklbK8t>F8PaN#p|*?p&z-(pI**2n*lWL8ok)pBAa&RrT@?-PkrK6!BojME}RC+B^2_HYzu@q{aB%}hovPETF>q%?Svj7^IC5Ph?piCnwM%xgpzOTq%Qdoxx@Dm8j+p+@4*)h5}M47Mnk`^%MmjwRD_fyZWmK35=PGa2F*Wdb3enT9f0}4rt4&1S2K(zW*=mXZS9mLrGjX5n-)GtqlTT-^s@~6Pn>@uGb3D`Gjqa^tSbPyz&%Do>vo5APoT)pl;A@3RM|`B#rZ>mXv{G;ilZ{0`3(&p69R@k1x@ild635DH;KnXJ0j*P$5cH0hq0Y|fQ6CY@f(Mw{~|Xykxc`k`=CGY=Snvk%VPvq$UO)GND35PGkc^e=5v}P5~A2;n*pI#lNh9WqOUAuFBH*w3?q1K{R}mqo?DI4B({?bYgQ^t#b`dCpo`;^F0?$3rFhv8WBlnrertJ24&5_tFAb1Y#U)tZ)CLdrn@e_Jr9fsQDzz~BCDrpt)CDn17UIyJTg)t8s?7YXy*|psp>YZFs<*31B1vOESgDC%gi(k?+eca+KAlj1E+gg^J@%j*5X0QTZ=2NtBrWY^5I=z8B~l2=260-c7<$kH6iH4sA|v|wOdh0s07ZY3_AI(YjwTd3_uOY23ze!2$g_I1Gha*eMYBAu3T=>}+h{=9TWyetITh&5UMN{(VUV!_9dfnKSI|;9=yIG+{2Vkk-v|SUi%mju;}e84GiyX~?57RFt2dhzl7y6!)MX6QF!hF7Hh+$GkpWgI{+-J9Vbc5~zATyxFjx;yaTqzoC##gXhHXwpCwK|o6k;IAySeQCHW^R!hp!&MXMke3CUgXCMJ*j{54=@1OLPS-h^RX<ny}V^UGH3?5)0zl*!mXTi^HFW8d2)d<kmw@A<5=po3kttC`cp>jxH?}%CX$=7y@v~UN;vI56f?%Zg$2Hzcr_s1=L=dhbO}VmZAfJ_Bz5)O^=QvES&hx`Lz<qt7zSC9fds{i5#aVXhk+w`#Di}w&A4#P_PBoi+uTxRNO|h1f+-KR+#ZsXNL=QnBy|y`wZR7GO~~%vpuccS}`ldXMl#^J5;cB-xJVj?}G(ZpGDmPx<8iy@2FDC&N01l?!(z5F5zW#wxdm?I_dm4b=Sql{8HeTcRG&L!E)(<x_~6d$UZf-PS`i;{~0syWBZ~>e`&>Grgf$@B>BejRhb$Ayop4_tI{>$%|})wk|_t*`ar8Ji1qu}WOl>Tvqz;xGDI&q1PsvSxjxOp#|%IVZwMp~xw(>5Fcjh9e-0`Tu>U6*4tu|t5_zXb5kT8KU$E*LU+GLnk&Xl^s3v4^`YGcrAU=txciIpCJ{f>W1xcz?Ow>Bk-h&(6Hr4h`#q$nCbgJvzhWc3dq4RU+h)<!{?J5l<vx<H`wB>ZXd%scP&>*zL%sD1K8v$Y=42t<yt8&pTbr)?HxGi3KkYM!C(JlR@&j!Y(X8A7^eJn#!2q6oa*7tYOnzqgEaeCCD-*+hP2)#5+IlE$;!}(_c5NPcE%ZC0Di^~D2Nn_HgAxZY=QSa$SKO6uH3UUcZT|&oH4Ae;SGm?Ghy2By8z#o9P-_MciutvJPSL7PgT-0HZ)>k@!P2i-TI>LK{?k<8Zr!kBslvrQ?KtfXpUp1AL|6-gkvYPHqiP?0s`f=>Su3>IZD~$n6PyjbzTU!8G0Av7cna<-!dfyLinc(|vXb9bTP-{bbB}6(xq_&71AkRV;8vy_H44`_3a>n^GM(C3HCYY?_{KvIGhC#rDtI-bu%n@3XODVr0)$60M);V8vurNmG$117(lrj+#Im7tEsX_&Y{km2;>tkY79BL~<lc7w*A)mVsvvj2v;!3M1joWn6B)>7FGdhD+R;5*74yPkH&x8mJI>MLE4WC9N<xSyq`Ye0K=U%6LKZ4Q8c%dQgZ+*IVFBv_mQxvifU;e8P{7L7&NjfVQUWKWouZD()gh+z`fuZxD^Wfp&2$2S{nkgz=&fJZSa~kUFVWTsM=p$qy#SDgw=8QBt44Z!1bA$GTj{*wrV_6IoSR#f7g9<Tk<9oIC&3`!Old*d2NJ+efbkgZfRq)uLjWXIQY4nWT!U?Uv3Fpr^rT;^JP-V1pTKfK``@fD}=d%wH=d*FfD4)Z(&tFFhV}!J}(+`7Iyt0kUsL~iirf_=Fs1#~Kr==LrAnwK;lM0amqX@u#h>O>x&>d|MJ+}_tLsQ1Sr`J!CZHxUNwn-KzElP?fWbL@vKx(!_IBZyoq2PNgI7;Qd{v58~`n<+$#eJO6F}t#<zsf)A4?;@@6e|%)^C4#qzhjGx$-=*zv|$=Z=E4JZNfKqLt0`7-nsy~@MyAAAxnu?LhfK2<dEu}2{9nqt!2Ct-f*&~6rvCpy9ypIsISOlLLa~1unA|5QK&Dv-!~wTf*1iU_B=B5`>W5<q7qTmRL{Te)Ssa<d)N_O~*O`Nz;xEW*0MRf}^r<%pYwrGs?b2ZRZwfS_fdo{<|8F~QHh-qU0sg!HKdD)vVfGd{9efQ_D82~vD1a3J$A$-FSIvFvcetqYj$V!3HR?27f!GCy;M&8(LLiWgT`a?~xLH!UcfW;!=a&X-DH8GRCkEb6FzwvJ?_-p32ZF*m(ZHxMWE~Q;eE=%WV?cnPAl6jZ@x1n-PzkciquHjx;+^&0QXLHVOP;YGOP9Yd5Und22t~0jt;CeCps<od)^Fants)llw@GE@I3(eqrfq64O8~AM6f#4ZBg?C4+g)9WZX2OBW&%oC!!ptY2)zW*sLW21!PyL3-DJk;;=YBgxb^e}$A})sdDKC99m`DLo^F@rYLW>9$UCH>V!17*G<s>(IURZiYuzOVSM-j%q~P+yWCOkNY!d#W;1sEjNJ0TyQ)rQfNC(ourBslSe!zT>1ql(rkZxm(-p{c!VeG)Tyuy~r?PXM6pMUt3|K5eGOtHk>ErXDp4>nIdyJiB7+T>ldZtt;817SX`ahYn+k8U-3C~E9;4MDUJ%hzkdyN6ztPAHV&Ewl?6iP-#jFTwlQnzO{oD=^iqOqHXRJ4#9(Tji&w(YHK^${;%LpAO&W*s?M+D|UD^N4iH!#iy;&+?WimU9&2Bh}G~2+=o#?6g#3a(mMpP5O<&zbCpH7p>;ipLQ%FCTUZ!O6Q9p1KEay3Fbq_=PsT%A{ZKPEr?LXR+O5lO*5yMuH>y%g9%2w9g&AG`Dpbf_2U8oIIZpt3H3^5|(Wg)$oJ~HfZHPi|9A}i|vReio8sh1m^Kj8yfx72@SK=Z94OOwKpBe>FXY^2M#Xca(s4)${!3UOkIZ@!xSE@VwW0_Os7Zy`;a%}Iq)V78@Qv%m&<Gx?}B!Dz6Ei<LtthX4anK!O9<`Tj8S)?T_?VQRiX=Mj3(xbqkTpl$S@_-H{)TSriG|~mdpWET4Bye32t$D9uwImoI*(NvTmx=hKq_I=3n>voaO_^$_j+X`h!L(tZWS!gij_8%A?-HguEyPZ2hwc=8WT_^Pc~=@kNVfewH>n>M=BCrg_-BBi&~v#{vR$%~%zG(-OCh{|+|+IXFc|>B2C((reaMsg&B7#ti26XKH$$kIQrKi41LJJ)57)6>{)?0}7K7C$LTAga$w{=zKgHrnN+hLyC=I48iXMaw<}=#wbu{xzipDE^tzcqG75u->2ntuT?D-OJ6lUuA0?g7RGQS)7VF?zu8<}ywg2s`DeOe5GrcioH!NR65#6fQhyK4au)J+nZG-B-#q>RJRq}Ev2Wwbcr7*CpiB_?>=k>MkiUSh@D9sM(Ne`z0%FdIFS4$ug_s`p*lnm_|hRjRzU5ez2xSyeR+m8ue40uit(vyQLi;ZGzAIt+y`S<2ce1=!j$VpfYtHM6vbG{iztQW$N5Xs0x+DvID9q|Wj_${XN((r6anutj+uFcun-;I(Fql)QeA<db&6rR78FR=|-WP~MbhBDE;9bogUX;2K`17|~@+o;xQI11y&Bbg1upl<DOMkud#8eE~pPue=3lvd$-HE(Cu$YBNH&@k_`&Q?~Je;nl|42&0BlJQv;c&h)LQhgH-p;-#)1arqXvr5^V&(S<M%w*^1<%c)tp87)yzQCcZw8~ay_h%v9YHk-W55%iDAidd;omLfx!n9*GdG6z^{W!Mp(^G{6tv$qy@<RDAavj7*X<*!IcEEuxi2iAC-W=d%;;96&Mi@dD}qA;{1=^WjFDg!EsknHO(ec{fyLWb7L+GX5^L|=pslg+_2DpbHmKZZMYCUhk9p^z&CK9%oWFz}2=N+t4x5PA%Re#Jb}q62w71^hMdnmEEJgCm8KD8cvYBWRIZ)G<t-0p1a+S_Ek)n03%7_CZk+fucCC5qR*^weG^+5(e`EDnh8G_&kK1!}7JH#yGhkvp8J~Xn34F0eQ-~ztUg8IaZ@#{dQCWky|W_njdAXfieziX<l6st=^}l9^oi-NOTs1s@X^b<bEh7LJUbSazo{G#^^N8kzk&M2>{`hvm|}3bjo75SQS?ZNC_m*>_9;Wi_ugtIfFvgOd-CMW_!SQg-MU(9$r@Ig85m<9$nmB!O_ui%hW8@xv^S#Ke@Gh?3YZ!=!S<VS$QD2*w88zIx-M;n^nq~q{JhbhlNPwO&|nS;e+)SQwTp4ZR+t8^%Dwyp$c|Ce@C1$2-U0gVRI-}Zx9yVHYnMsNhDlNoAk-{2pQ%3qNc!H8W3V?5|H(jguR%axQ;-?SQ|RY4#VU=e3RQ}h)kSDXTLN2RGfTwkNq|k14EOm&@{RFnsx=PP8u3C!8WUK6`u4;;fC032^5@k`dosQn8c~LWjrwrNr_cvTRsZWm1|+9;-YC=1BRiOpzQ8T=Pw0qf$Ll|0GM&O;c6_1*z@jC32Z#Y1up2LxW=TZirWl~3n2-%5r-3sg{<9o#AiYr%AEc7{C5^uYm2rqlY0fMM`vvLr`2^T2X_YtQ*qYA#kz1>(Nq#<QGcgmc^Xs`9H@%-B%ml7R*`wvI1_EDX3P=%cmOJNTn!n3si2Sp-N3je5Qg0&a?!gYB2s1y3K`f{(g4u_&j9D9tt;C<59}l^5LBiUMr1P4Efcz*9eOx%OeBm%r)KD-VTVUyPmH5K6eQ!Agls1yEclxaVpH$BFl$9*7vH;tF|dFF3UgH`#8ecoLSu&K5T2q?>7QuMh&;%TjfAkYOrD{HLYQ30!BTaY5eaxr3=kl35la;dnV&)B23>}6EX-t()4)maj4qNUMEM;hN1^hHFeB|V(Rm13d}ISar(h<rRaC8!()-*SKl0!R!og*NOsq4F%|a4K3>d+|2*ZP@hs!cAH|t)_#UV5(RT-O<u@Tq!gi%bGKl(5RP2+f?Zz+-IWikZH<+?1$snEblvQYiyY?RdsIyPZD9)?rL;2(Sov%<!KLLuDIBt$nM4IZ%#LUi+|!v}%`0xX11Vk}3fOeWV**jYw6p{&G=55p_rCwLQ?9>@hHo~PsSX4GI4p9ckZOLQFwK=6wQ8t_NCfb!BjoWq=6AC=H+be0{&PI&5;o3Uf_K-r%lB0&k4(p9aE2>6A=CG!z-pK*rKm>7k&yEYQ4SmQE@r}~pM9!+omKr$>I0j-SZ!Fg2qf(|3cN8C){$9IVkZzL+8);U<xSIa9mY<MPQ@*H8B-Vh-cOFDdz*up8Q{VXtGwk&-wmkp7QRP*>K;+%C7kNz472V2lF66mO6kD<tr7)l!K5F#OI5QR)_gapZucJl=p+5#h}jM+QlC^ewjz+em%VGxorOt3p8);=CNhI`|LYAU5ZzyV{l>lWIIl;Nu>Wjj(`a#aTDL&J&<RPXZ@J|f{EZ^1Ldkf_v#9y5WQ8!AI!0L7(xCNg5$Aai&SnXZ%&noF3k2y;5Nh5VF4O8>R1yxmj^f76C+?BnP;qu|>ZKEfly{74`U^F!GOvhyZM2v!eae+^}GSxX6B1iDi%f@d?)U`r)IVr*9)>JV<@Ae2!V68-)<W5marvN6dzbhVL^{bN|pM&0pKEX~0o!z(zEY}>!56`s`91h^nhm}5aPG%kpY-kLoTb%-oDUm`BDGL9L0k5)u(WGYNU62u|T<t{a3V2pG)pK#z-_hZ*-eTDr_v7cB`dkzc}X7ol2a)r>WgGQ^ttpg+U5eyOvisHCj)?6YZ*#QvQQA8s1=AU={0DXJy%b-g3lH>qDb;g*(dI>$?#q5E_k8?vN{^J>fcp(N-;{wGb=CZm>9UfjovR=Z0gLwsiaAcdc;U~cR!M$U?wX3?2*Z+>Dz<L$Dswm4FouS{_M^u!ypQ=S-0g)g_6IkNTa5XqVT@U4_H!H(Md++i*^B`smDeC0Q5}0FJAIh<dBBgz29N?Ks7XXKFUM*J%L)9i(fb(-onMX~IeOr|8E-sdSnVArY)}7;L$^W5kkw{7^<-|F2)GzNK{EXy}(UNv?X<0gSh3=n<q|4Z6nnuz(RjXjpX1zpo!^FD2oq)7aFAA$;xLm(WSqs8U#k-&td?#00-OyftF%dVvpFpW@{1}1bhU;cpSlCE~XM4I+Bs2b}E<Q6WfnfVX(tn!&wsXx7{nEsz!fkqGiA$x4zFuX&4{e(2wi?Lx0|}P6d*w3XG7dTqmYWsuTp{CW4>_-wYRvZk{oD3Vaf2R~t9XbMVv!Ohv9y<IV@V=9dttG~a@6%n&*e~$<<^z4Vl2-u@kvwC1>#=7c~d5ybSn{e@Y);lH0T8=dxN4ZYn}Igu0CkMu#hlVtqbuigCydcZypd06GeZS4DG!Tm=(Kz4SN@U^??6R2n8*@O4|0x+iYs}Kf}x$yI&B1!v3t@gIV`ZH6(%VrCS&?6Tnq1ZQx3OA@ovUZ|+Z0L|HnSV3LrPVtlsL7HZKkF1GX61&b-!8dEmGpF1tlZJjvNr+<9?xpUz}JC+4_L>AvN@J1AZ171D{CF-DC1VDTf@gu}McJu}%#kBlK{7!stLeQG*N+|0#tZFu+$Q{3`XhAhU6;%Ut^w{yp#w+jpTMT*%79Igk@M)>6D;2QvLhA4Pm{tA{f8+3f8r8NwvM?<6gCO%>oa(9$Mk89(B_=DYs-rO1d4QsVs@JKLB?=TyQJX96d3jslFmUQSm-7*&GE)YQjY;f{ON#?jOn`nvxG|5g4T|Ec2@6v5Enix9tS@2!tM$@WN=RF{o)@)gn^hj(<9m@dP%ZFecZ%0FR2KS~RP!!Z^AbPXV4iF}(dn9#`|q!$*ZS1~!g8!?QVfi>q?<0`@=XGsC&4;^^9*JCTe-IxEif^cx&~S9%i97HJZDS;t~P*25U(#1^xT{Z?mt*dFAea;@U1z;_Z>!_RrlAcrVi}(kZI&o2%igRJQf5BJbQ@%kJuF+UnhvzNPE&-d-K@pQ~gA69cMjxCcSZ(M|<RN%hPu?)b~V*k4R4`&mVkRj8^d``eWStW4a;WKH<69{pfpt+ek|`ZGPml%Go1Vpv#CK_cM|z?)<F_YH3n-tXO0Qd)5`s=p}ht&KeQ(@0uLDo*<8e8~Oggo}NLz)1JngzF|Kmdn~)U=tN_7&rlPpRsjF`dU?m+0CFWg0fMPJuV~g|U$=ml0zOCk-DlB%U!(`ohmrzwz>gkHZ&+iC^z!`gOfLI=qPMeAfhkIiYxj?`AM|^+JQxA4hSU|9Kj%uA0(TUGoLO$iAH1YS2m+6An6HCLrBG$ZX;tx}8OXXYVObyyXYd6kzwB{B;()C{1XwrSd29lfV+a7bKPtG&e1QaQG+82~&~GWMhyhb%D-UMa8Vb-5o}=cxLIWFYri;3zM8BDAmIXc(h}TJKUuw)1<lkct`DlR{{t~Wo(NY1CbSfTqD~k8MrQq9OhT_b?3smkZ4;{M6U8m&TvYd4#)-DU5NQ3g{*n`#1+&y#~ZRu-a12~_P25Q@h^*jO|u67QD0J?fKJr^p;mUgn}P-8l%&OyXB{W~HzM^SW-rp%&9O}MOwUV>^HmJF|gs;Pwhb%c9TkSngz{n~5DZ|&(zY;2|WkI^#W)PZqV^OzO<g0J}D-5enwkm_hdgyRL1)O|Um0opnUJbsZLYIPM)#ishE{G0mgoG{>TqBkJlZ;2h^hmCEzJQuUV@6vy-;hFoJ4hwO=_4^E8ZE|`!CPbtLek2Xm7dnWgm3K}0I`Z2$qs%t})ZE1|ZSy>j#Sd7y&k+L}o)Tn^|8|z1wJyK<cWU#fSh4de=AL(<G*llTCaD>p&rK3anGDj7G!U9c1URf?6{|}YjR-n59=aK5j*V#dxoc}9zgzBzsq^&S=U1op*1>a4GXgF#JWhhN&jF3skrAiHr+L>IJdF$Z({`fOc~<Dh;+a1wpId;&Guck=-i8+#nosyrj~+MY+qTE!W3{uABmRJTzwfe~O1i=?z2aX$cMzY~3U9$Y8}5*C1&vCQ1IM~IADw>mXmEUmj{qBV6ejQZQ?f7Nqq1wdBj~N^93wm|;w8Od-+QeeZYAKM$bsPaOwn70FSp_b{Vy%UL4Imy#7h~Vm^<ECbTWEheDrFJ&<3lxRU}ZvJ99(feLzOiRfFIbL;ebdzq4GDmtW_p-{JijjD|-L#@PBASRIFa1BXhk(8iY-3s|cfE*egybYm}pWo9_X3`%Lfn}pD>{8Q*GLwA-dpT-RXk3(8La;}f15CUo=sJbq=+%Oh}GL$d?a(osH^E|h!RQ_d+!suOE9XUdqZz0Cp@vf|Y_5p<v_Ii`c`7DE&o{oS6x&_N7B?6m;6QOxAFAw0Q`Z>!i9JSE|+*!wx1ho_XdOJKmaQgZ{%PF4?7N?I$^^`zgUn^*a{^g73zo28t8he>dT@MD5ff3_5|2s5b?SObJtClw{?0FFIP9`fUnZ!R`;KW52=pZ6-UbX@4NFfu!MJQgyz4gD3UN_&~b@M7aK+W?Mk(B?qZ~4j`^^-??FY%cO8k9=<5|@1O@j&k%?N58-mZC#&|0$K~QLcVBcuhA5;OMGnSj$L};}qAtJ12L?6C;_LWBZc=NHVZ=4L?pu+;vI+qfQ7<jy4Z=bGLi?(bkzLVY?k4BJ6GcmspTf#vQ`MsGzaTp}#Y<=YB{fzVU{i#|?*u*Rs)0!!svKqAh{?`Ry|0orq`OvV5B={C)H}xRXL?AF9p(dB^73IC>*vGRm~w!7`xka(-t4+~@Fb$}zg|ck`gSzZw6UHuvrX@AwBS(ndQwb=iXZDUFfNHdyAy+s-A<rDx#7WLKB%&42j){C{-g_SPuEKhgC}QdqE``+PyVe14Fu?#!k-?9+YE(t+uD<o);V<Gz=ueU2)}K(n0i)T)I@qO-mTvM$t{yWj{Ob0beKd4|J>w3`gW!&?ohS+sya>^2qGwPga3tH_G7FZ^=T#cb%>q9%aDQ|(0NIrjTWY-Pz|z0qCpBk(QDZ1^zl<$PiWqHGv|c#VV?EZT4Bls*vkSalKG<|YF~d>@zt={))1Z=bBdORK&VnF=YWk`kzbd4i<iLDY~hBcd~CXi^dG#tchzDK9L;Lf}B}e0lW*7^dc-Jj1RwSYI?DV~!L>GXER30#M?PSbA2)2Hw*npp70FxA2(+1yowKA|!pC*pGx9Q2e)_|8C($ssaQs6^PoZDg%_IekNn#PukME-bdZ%8fWzPa_jv%&E+4hz!hE?8enz`RmBJLNbO|ltwX;zAS0dkQ~;#!dgN&x{@t&p$_7AX$ge$||3Jf-W|3_KK%JwRFkMkP-GcjgdwO<LgV6D*0Za=r{84Z3qtFLF1EDNQffigpmr=QT76dP2Z(oxhD`n4r?CJ^V63+op-LIfX$^#5#zg83+@YY=gYZ~m`^S=)%XoSM}-|W3H`q<Ov%`a+tp%j$~B3*<-Cen`0F<{dHw~&02sN5RNd`(1eK*ZhL#fKML4?0*>hAL*Cy`|TqV}2ZH=snLCI@Ss02R*?-g4mAUfjBm=NLc{(#+1E{E4K4pPsxSo$UOj0loS>KtV-mL*ua&n>@T>~t{o60sDTBl;W0CuxO}qdL%f~~rQo?L%S5aU6gMhBF~pg=GFy-4{D+{c44i}jrvIfR@U)~2m~!u(W|$si1}6<&TExMFdue6&w%6dm(^hRFyNi?%g8-fYtN`5H!A9NZsU_#?-D2%ftKM_hQn!nv7JkfBvyU0gl5e|@^U5oE*Li97rfy$vtL5Q3Zp+kGOT6Q?J==JD<=rhz#xFZud$yK|I{ovQubbDme%!gNdy3zMylH*AoV$F7+rQ3MZbapG>ZYNtwTHTy*t+<)q@1=Lw)D61f7ZCNGZ$BS77_=f!fbf0YE|XlJ{5yf2?`Jj2o9Ug!e+DCXk6W6IZtFUkP5KPX@a7-mhHETkVudKLK+zvj0*^aY>mYkomm)rp%xlXOX?#>QTQpz(4BXg^!aE|EGXSvcYF6*%*vMQe3|>ahtT%cjJccFk>mgF)#oPXGV0~`Tz%`zz3ZV~+goW2q9_nX8@Bc3qW0lg^C9Q=s%+m&&$;#iC5A2|iog@%Q_7}knhv4@G$VgrD8(TOC{U5;)5%OHQzz<4>U5?~LV;4MAnl~YixywcxAld`%r>+?@osT}B0yQx<4c=ibSG8#m-<l~>X>LleKs^0^@%(x9w&%CERjcYR0*-nWKwj!DOoZ((VfI$k>W^7XL_~Q(e)&hPT)})`b)QD34v0mrl~}VrZTd4E&vk8V|m5ma<kYp@NhaR7Hj3|V=eQ`EY}@hBHOa{5P#{qWq*Ias@B$2S=uR!7Vn}&6;i2gO_+mDr=zq<Fdvy0``Fd6hSPv>7EeSug)%8tfUW{`nRu{F9;HwUkTRTiuf(RzE0^wVjX7;HIMtMFdR(elnE7dmKt2F_%>JhBC1sNV^5L|#EAI?{QHvQno;{;>lh;KHyN-%+kCTMqh$PHF1qL8WyZ<h_wgH9Etn&%`UUid_5F8c}2}DAXp5!PJrPMwQAI@M$8CwBj9j?~ktMuPmjx$?os0qz6<Vi{swZKs!9P{x(!m&OGH(`7TRIz@()1ZSb@A3tPFonM1=~z&{@NFnA<Iii<p(iz8X_OQu6U(@)y^KBV_?S{iDxcmFYpNJu!eC2CY#n!42&eQtvz#8@aq$3Yuq8{YB+qK(Uf6Y()I17PnyjQ;akN6*2xZNUS52W}Anm(JM9JJ{6%hdb$*t)7MFgi}1&QqtMD^nJA}ezSVf4e?)kFM+!KY~~_}D+k0w9n-?H?Q7*~B>#k*c3g6}TUk9+P|jtc7vMu}Eg1;mE};sXnpYH1Kbj&)-+1rT^!d##FQY9h{~yjA6!&Wp-fl3g0N!$B-)pF{%+Tb;3URXjJp#9*C7QNfGc?WB~mJ_t18;u-mryNhBSoB;5cYh?_xmhp}63?Sls*#VJO-upv+vCPIjsvpR1OQ&Ldw$}m5TZZxj(AH$I=fkemWL0~ec_0vw}rbJL}fQSeWtC&n+U@Ut7E97R|mVS<Z?`oZE2Ae~Yg&>2>Pd1sW?gg+f9&*rZeTb?QCB&HhnE%!$TQ%%=wsSam7Ao@pTs`UZViR14rs$qooaB_fmfL4#$Dv%f=@3{P!hIR-?{Le_27T~|z+o;aj)X~eW8(QZP+{GJn<7KFZ#Ri`maqkQoc);eZc4a_<r%;3`)pBDiaev9Q*s3^*J~YfUDPv@wq;(w$uGgnDdU{04_O6|_?5zvHB|MDgDvVb^lZ26K~8_xL8+qdcT+aR&M^Xb2|2hYht8T{t?)P}ntX4cUAoEOeJ16|QfPXbR8hg@_(ENNAH0-q*TSNIdcB0q!&_X57A-%<w8a6!W@Hnc>8B^GQby~hMp7USH?U<$!V3z2M#(2gpfl1|@kl#rLV>kSdLx#cwbbmz|8yL3@DxTa6xgXkKBWEXI@s@6Brxd@4LlN@76w@eGgr*@j;@DPy=>wchdy~8qE<!NzBkZu&48nu%bcZaguL}a^D1aMo1QN4fRhRY8!@tg@)t$$vWIHG#c*%+h3!UE0WSI`64)*+w?ti1!&rT~_3|5=NVJ4*dUWwIBl??|5U9dM>8t4Nf+(&I1wu8PTvt1dQb8R7n`x*DubnUe$A$@=2$Y4hq%DOT;6%87ThCZMk}+x(NvGI%$_5TI#zN106EO>IpUfNbJBseDz--R(C8y^1+7{zu&!T#Z6PO(Jx65kmo1-EMhnWobb7f{(CzkGSRDK2(6`eqDk7`L)6^Y<dHN`ccdRGq~|MfRdZAjFY2B=bQ;(w{S$d5c3aV;EGrzB^T%ds4(jH6|Dm$%-H29Q__(nos-aCQl9YXY{Rwy0(p$-i<Xa{Me-9XR+c$s&)i!7V~QV21;7Ndp(Lk;uc`t-ty8{sZwuS=W^#T#dGxNxzj7DzJt8U-izZE#y7_fI>V5F4>9XCI#lg?&Ti3w}511Imhat<Cwr83*ZL52EW_6G34HYCTqLU-B>2qe4K!A?u*?6a?j7N4&z)P5w-a_J4L@WoibhRyIkW%mwC4}=2!-7L?Ju~H<>-_)+P<${S1yj3Qp~VQJCgwg3A+DXwW%t5%<S0i!)G$KN_r*rT4V>f?U{CcRKYU;y3Gr3Q2s=+f4=1Z;#ZW@IGo$wiRS`AMBdNro&CTs*qlU1i)Qnxytb)h9Sv99k|COjT2rFb-+0hP>bHz_1))_s)?Ju)lBZ;1&*6n7LWxDzwa11_Pwze7Np@8AVnjE*&M(wN9T>xMT2(!5g_;SVdjLIMMiZ({$639^oAm&6k}OK0I<@*svAqYG#d|wFudnFv;~1mgmBhUVeoWBBESygT{JS)FRt9>M8~rPLEPC-kgu<*7v)KAOb9!;`5E9FX-&>MnnBJLIyAxJC$#pZ53!Hr=xX2^_6Pe^#p`OK2XCY#b-iMUlKE8~S-5JoBU=cpMEmTkY>1L-1q@yO)qSO^Pf-9PJFh=xY}!ghe)Cw(Ip%wGyRB)dSML}J;c3cUY6pAGj(r5y?0396npJ26+GmO$7|BPMw}Z-*A-j^fqBQ(i9)^GVA)t|?5Y7#*on_YZw+$|a*_eM>%Q2f4%{VR4x5d#cGD(o|IY}gKK1g}Jk8VZL5<{3O6kQ80$&cB}PXa-+P~#&OWn9^e#+R6RS{?s~Eg9@a44x|WKz4*CTFr(AiXS<{Fwqb#dizzxH$0D9LjJS3NAdqA;=4*1<rL~%9{Z90b0Q@=SER=ybxqfT&aHqY;U1yx??BB}rtfkC2`imA{+Z18XyNRop5z^e+^r|UP_0b%MrjG<b0GXK&s~?F$JJ3Om7rY4V2VKviVp11OVXBsfm&*Td>O%1Zo(vluh#%0AV~oPo5#itd-%f@!!>!5KUy$*P0b&E)ZrTS-Xq*7G<Jg}#%L8D?w2n7ha&3A%oxCnE#QnnTwgy88rmJ6qpES`;;oCNn8!41q~!J*??A~ZP>ZkJ$p(OmYL0(g@)5@PafrU^)PgFL4EQQ<{h8s#2r=OYg0~@&eXKwYeR+R}G(c_39x09FFGe72hoYB$2_w}4qDyx}t-_*3Pdi1=fJ=y-pGF`WNcPef5Wy+Q+5*o6JQqAweKQ{Ck*b1>*z<KH##B{r${I9?QY#QvG$libnrY=bl`rv6{96?KZIHbFUv_A@VF9-gBxRt%1_RO$@DkOj9HUjApG<Hu+E@54G@XP)cnE;_U}l1&(U43f6WKGB4-8{1)6PJ3>EgYsL#NH%+jYG`Y{;s^Mky++$(=U@Hz{KgY3u-o(uPG7_P^$7@&E!5$D_{6!1El}kadIIW{VI`&=I)`nHUwkk?7=OTCUM)T|qA2CHtQq60=Fx!r4g%j4qe+(ear8v4t>KKm-Xjeh>yLYm6Wg?*D|Lo^rArnAkiLbh`uj(;cMQoN01YVCDNltFPu-z;kB4wMXf^NHz@Z390POkHLx&a-z-8nE>Bi*$N*=^-F~I7bIB=4W#=Zp{TmLLRlPd5L9dp5|JW5Hr1RCuzO40Z<!bYd#a1%#<N6?BC{1)cp3a$Vdk=jgzy{*&N2KSg{@MrduR<mK&sA1wofXQwu$K~?Qi);7Ly<S>Cyx}FlP=(a~XiGbPeutZvhvdy-kOtWEA=OAotX(rwAu?-Se_@NpI{P?%5j+!+?RUohy%XmzRIM5W&G=TkZP1of8iGyXYMIcXiZA_L-i#dn?WHJVz`cOeMB3dPs`R)`ZOaaJYolV?`EWneL(d@EG6a$??V3L;e!Bg{YQS0Re;udY$<N5F<S*ehC@thO%GM-4`F}zr1lwLX2$)J5PV9c$WOCzd0dQ$ItLj3YtYIMfK;KFAo~~XcjdcCB`=DWj~iA;98FS_{eEogH|GO@FCkwU=C>Cb4YVpU{VfyLJ?xu>x$eK%&j?}JKJHk<}Fm3;lyfkxjgM*iQ&9By_bELP~P0egDY-SW=hLTr!hHm^bL|F!T4cCP9pIF_0B(cKgo0Dt<#_FN^i4DMzHedni8j`b33{3w3XSK$GxBdR<62|3UDmpB!-wV`|*>m{LUk>I0R6xET~aM+YIaJDK@?7P=HadTLEf)!>pN_7Xq-XBYQk0oe{%DHMy^G5*$!-$sOsb=L37z1C6YFwzDLpGMfaLq-#i3KwVC0hDUU%jTR4UxqEg?ctEa$h^FK90v-NjV(MM$o~vFh99h()eL^AuC>>3XuZ6-P&Y9fw9ZJR@e-HvBv<<M_x0;H`5<6yux4@=(u#<h=k0N+ghO}JPvjL&zO`^3e_IftcZktN&4VVNvvE>DlMYVJR*1g(Qq&t3=YIOb%`k}H|T{CqbR=aTzIxJq{4${PVOIty-Pd%SUjoaVFvRVt@5WFbVpMv>!iDuN<iG)(-{~S$b-Xoz;+||V8-s9T&z6~Y=7O2O|!|2iX2%a+&gTvqP!3z}9{-50t941HCC`NR?E)B@k1TYku)S*gyQX`8A6AgxWo%${#CF)2w_CbT&d2_p-dF?Zk6|J0a-x-Q$(j;o30*p+`G#kbi1dy3dQ~r*-^gHB~!Bx_v-tjr!^{A28Irr2Geg0C23BA~$@HeqRkzV?iY3esn*@3J8LBd}%c@op1QBhuNH12X{xW+Qxp*R0{Bx}%g%*4@&(A~VtAwE;Xrw0(yGTD;<4nu#J`+l4PQQ2loyMhOIO)?i=uMV?fLBBB&uN&ov)pda2*QX;JFe@qRT|=7oIaw<h14c8AtT~SWAo*YX(j{Zr0l;{;zt!tts5)FNCp61Bfj8$w;lieFoGU<alMW=^xJ5p;>}tc~9WX%OAH;z#d`Q`XaMvy$&4WaoOiU$J$w~23b!C@ByBpDz3x!Wm93+3jg{6ThEP#)x0$)N*pXqC{<w)`Mi{Au9ee|(E!5<P)0gLtmhQB{Z#OSa--Y-}ZB5w!jPgsj_j<;x`|5HI?te#N0CosX%FlRQ5B+02x^MVx^|4aLP!;&2K0564Qur4Vl9f<5j7rJ{zlXD)wFu4~LQ<VeP08IW7j)dvqEB`lKw^XF)xvJxhKgk6uYRR-=SXT2OVRT$nyhbwUH*XwmKybrUN@hiu>$~UJ@=p^UXR84vZTj{|j!QYX%b)=q3;}9W&<-phliC0b01N<pWm5CO=_#xIQ&tZE000p4H}l`D?9DAxiG<sdx<>#Kp|V8Q0NMcE0F{VrYInC%>2_!L@8~~$)M)%shBJ#R&&t15^nS>3MXJf~?f(p+zxd4-&&)c==Y#Qie7>NdnHm$!w^o#Ae-z4YNHLt)=r;)cnOQzrKb%Qft~41Nw(vur@j(gUM{i7{duyN4==|4jk{(k;5!@7eNYFGSU?z=42WJA~VuF=2sP$zcbOKBVrgU`~epHw!zJ{>6zSC~28izjjcf9`kVRutNNnbKQjWPO+@TbCj2s<BAXP04>nKDl2@@_zWgp;99kIud@#wgv3BF|gF*_L<I8&3ZE+5L0xpK>KeZRn*#j_fSC<)iH^rT2pt9Q1v<bHB;asqE(WDEs3nW$cH2!QQ2gzt2bMXpHi`Pe@}cks8YP-lNYkG^Xj_<z(hk%gIkYPKAq;cH*$aaUt%YLn(VdVw+`)VIF6x7-UuELfN+K%Y_Es$tqMsArU(4`QXYHA;Xc`m^m=QjAqpqri6KqAGRo4q>bI9Y!Uj~wYak@BUufQk=(L;juf3^tyCugn_YPFKn_pn@(RdW5Cz>`mSjL$OZWKP)sm710<}>^Vr`EazbTG$T_Pr--HYR{Yuko25U8!EB+86bEm#{-A?qx@;@QpufQ*X3M#6@w%>;m5SC{SArfrQ&9?qt2d-K=sp_>qvivLe?)91a>?Y|}TrdCwyhw^MbF4<*8WdJ4*!(1M&0iLm}WR=BN)_J(~e!N;4YISgr<gU%dR`?S3oJ$)%xgu}x2_cOCjm|dVQ*Q6xCd(J!vpCQ&G<+Xr^ap46obS}1&UVU=%8t|N%lGj`mh5o;j1fj|t1<}vcW)6sXJ41lC7h7`eH_8=e@z<(A|7OS<LL3-=L-(j1zI5vAm&%i!+{0G+6nXQw99o2u26Ipi<Lz$@K_n>+i`Vq|6F{|;zyVW9{GS3Adl>bMKZt!R|v~sUMA58Mf9l-g(BFco@<*XjA2PSv@2!M4Yqx*tS8^A3{~S>9Nj@uyQ)ptbtkown8bZFhbXO*O4eNmz}$*$u%C0HVxlrM3=-HuqX@t}|Ju&R6`>t~fUHM{%Q(vbvTT<v>c-aBr+%n)*M`D;J|Ixr-F*)>;zm9?O{IR6HrAwp)}(zqDnY?y6VYL=mPHw^9i~|1Sk&0Up)Dk|t1(Pd9X+dHXbxb)0=*a@M&8m=1}uxAthAT8u9E-*Q2-bmj?cppc{rd3F&GBY2Qk8u*jY?S0z>cJR@(k4tDu&42HQ<mgk2~MDH`qjjS_rCnpDc>ra&!b=tsn#N@N1V^+Z48Sw#-15@vH0Cy-E!HqFl%kB=Ysxco9{qioQVZl5`R1y%(>@IqVG%qw?Dr(a4w=#McliHK>j%~q-#8DMZP(<cv7$-o8E(Dg6TaB%52LNihTz0XQ~aJ*$l!FcjyC2DA@{`Ue|BoqvMbi(=C@58(J-5`Zxqx?-vQodMPp=gvWdlWgT2heFc7Ea-yWsheLwA<P?M-3f;2pEJS_BO6k*4=mFXs1Jcz_Y|<7s8l%NHv%Nq^rFUtnqV}7hI%h-6|_x|B!;z@{~fbAp>Ss7evIH2$S4op={#ldH?q+IV;5}Ha!lGQYxjrBm%56fW_&_aY5>8#f7LeFJpZ(i5d15l+aIz+L&5BG*);4s=lrvj1bW8Dr01JYN2+JP~>#CI-+bdz(3Y@`Woc%HICrr>n#bMaj!%(Pks#~$xD1A3c&UR`K1qIjxmY_W<<^mw<a2D;42XD5KO_3I3Yg&K6YN&hZ6T8D;~=slVT=SQlN@%p}ZfYeKT%Y(xW^`*Ltk5LiOy8J(Eii%FM;(=X8gQogY#|A&j9#>Ha5XT<A@h7jqR@d>7j;@q9ue;1L%NHYT{9R%da2`l*<GWkFkKFcMku7q;^(epfo3TSx8}ps_-2+Yk;<167M)W`nN3R2J6VYHDblxu%3IA?VZ5!&zJo+t|x*8+yUnyVlms{R<)f81F=#&I=BakGZ79k}Kg-$sehVYWy(ke_x*_R<3<wER$GXFXO8_bbf*6DuV;4D4e^)yGkjeXUfE3;%W;i)TB1+u1<U(4^Hur$4q{C7+oTJ)~106{;|n*-+8@?ABtYi)Jj`;B_V!}hcZRsD2_+(1T!!^CFKmph=?oM?m&}DyqxpG{9Nb@3d1QKm9h~a^dv9FF*R}oiv)47Q@{3RnwFxvZbnHGp)lF7Dk=lSypovP$xO(p9yN#y!HtBSHixX>lQ+bwwoGGAt5-OY_%8!RZA0xI4B)+8eZO8m+sQ`eTRUI7OTT~(4d#!8*;P)r#!wytGyP}6FZEw5#RN>dfrk4AQB@SoU$3%26LnQJP=^<jH*YcoewYbeydyGM><oZ@K9;>q)S7-0+ZG3Zgd0$K(X$$7Uu8Do@;3Xh@9AOBa=tAeT%aeNjLKfR`_#}`UqZ`w?m00~J5ry@GT4QqXlkp@Ze(+%u0D27E(p;k1orZe@+MpNmG+*uwRnZLnRim)S6i)R{FfOM7jF9%&Qa0P5BX7*N5+a69Nv9d5XJvJb&4b$c%L#5+9*(N-Sv!tsaPqz#&_r@H_>?#U6#Om7lmG<Rb&AmL^!-r(!Een_yB@Xu12F7DKl&7Ui@5<5{ps#Hxw;SiqAJmvZn&7dZuj*=;x4Ag?`+?z_i~4q#oPC7yxce1Z1beP61$K(TuPnB(<73OMW_tToqd*;MZ~tnoWw3=>zQ1Y6T)E<V)qGly5`olDU*SmZUPr=g>e=-uWInKlZ|}0TPJh_j(uom`>8ggany|dqpNO=-h3-acibva5(y(HQXUiY6SzfI6kF}n1bRogk<t@(-R+MH+1Y11Scki0@>GZa#Q<1_O;Qtp?>V^EzFo$msc2GQ-7n*$^UOc3yN#P?PA485btlI9CdhP!P~EXjhRTrKJWn#fKvw-QpeZiqBda=p%$1euj_MdP9suw)m%B&1#qAyTt8b6*PNz3jnRbRIiDz@4#HCbwe4|PAfZ2dUX9*I2WWmt3~uQ}R_Cfuxzs7ZV(0^bkef}>MF(Wy*0lOQ1h?U9CDvwjPqbZs-v$@`m*(Ip6=1p!Ab$EdPk>)+>PC;mngDiYEaVhCdEoz5_dHisD@RW#RQ?Z4>%W9Z%Pb5U(`-#*<o(Mek^yAG{5RxN0^Gu*)PY7@@S7#Jkw5-KJ74(d4_xNSnZabp5aTAmErbAzz?>)mQQn#$NNI1_`OYfX#|2ak#5-34GX<buL~nfEUj+#UC{DC=)PXg>WC95koEIK_k=~o`|GWZ{?`^82&7RxN%^nJ0dDXakC0}@S`LO<Ei=q#+k@0c7%J*2Gy&cnM+(h;>#3e}k$b-|=TY$K23$z<K18CVNS!rO2*QUZ<d1J%UWX;;-1$KGLV|NsdO56VwuP`4|_wr{lvr6gd(>Sj?=l!jdXK8k%B!OOUwXa^%XwXX4Oyk%XLR4K@aRaQ-&1D&IZ9+WV*=L&0HcVPsI0bke_agO9#vM7XlY26rlPWKXI)!rQxgSj~kIm~avYUXrWoHV!7}Xqn>`(wX$r^r;1~ewf4bI*O(W|ZA^sK0G6qZ>e<p)wjrLrkQ5mWScuo)X;1NtG!1L*>aAO#*tSRA>OVEly9GZ2BCXHbJ#;5wq~&g)V87+5cZNKcQCF2#zcGKLQGmvprefJ|g0xqzO@pbyx2I5RWyztQpyAR5vRwpHGA7CG84cyNf;&CFCFCh)FoEyJ7iK2+8ziF_T*mP=|<{Uvr>)3qNB@{2uK#^cnZwR^cZz4|zh3*fYvDMQ8&q$={m&$y_U6AR85_e*9K_?SYYFGvyXF(|a=Nk?6%A1}7u(pHpE^s4dI=lyBwAf*xFSy2bCYgQSe+s!0e%~AqrrZ4~#DEC_%$%}#f=2BJN+7c&2&PtWn{w!2jh_NJm!iEw$gmpJCLNoleNPXeq!}tl(&umWpnjJFsXyjay+VuI<+HR(>pF|MLk?y>~njy6*1>ibve|N8*H}2Le_NL>YGr6XkTxQz;Mf3({zH-8g2}HgfIfJbOIBkXV^%s(RmR?`0g*Al@pY6Qo8DS4*@S*=5?!@vgBq^7!^*8^RY{#YMu%^4>Hk=<%cSE$TKzbX4S~NfZ3{RDl*@K^rbtr^+;dAVGH>0tAW9(L{@8CPRP=sd;>TW)V`bzErVk)ZxXek&K9|G>+YwIE$$<>?X8rehZC+nI+DHYtZ$q7Jo^Lz`y;>*b{B4utwNdzgFxPl@Kbb#Gm1%3sGm6)uA$9>6>OA9rSX{g|+V)l(zOGuSIJ!scm#w&RK;2>>Dh+bU~)dj2L7ATRP3-cAMAEzd<3vjq%OosV-5TLsx9eT$SH~_kW3@O)1u)K8>@mvKa69xwul73N%>plf!W%E&K!N=9taO+^=ADHL(lhN=(i5Np85T}RioIb+nQQ(@G-996WRj_Cv;)M|rZf|{+m;+~ihIH1cfLR1FoMwD+2qny{YPX&poxwzWD72+Z5l7aqnJWEo@dN)crgG}Gpgcm$<hJ0Pl@R(ViU~Xn2Uw!O#9&DxA3J~ot=SbGF1deUx^hSc4FF)5*f0Ck!=O@!a0W%40YXN_MXu?ysE1)t<Eph;wC{zoO+74U2c7rXj<EN}K8V54ZN|Vz+xXM8i-=ovkG6BKGb|EEA(W~4?z93tTi2og27nM0<F$$hx2p1g4(MI?+9vB*0dap3^OBySp93JXL6stLQ2@4jt536ycEOWW_G+hnr21(Z_qc3?Q9&Eg*+x2=<*bk6^K0jbshI~>MRg=Vm&FfNM*)O2zW8=S*B5e{58f6saJp5xhI#elBoeSB=5yBHWx?p5{w9#bLE0?!-f)GVbjE^=ClO-xaQua;uFjn*6LV3}h?j7uj0k_g8CuEs2MIgqo5sv|O5L929)}f`u@~LaBGnmvRsoAju<1G%6eF+8Q=3ISN_IfDp31$(^n7`5V&K{TiGlo64K|T*%CXz4(yeltnMTQJ_$Wx^(&;Eg?cOPi?o|@1LQ0)jHQ29f>L3PDdANg2Hp#BKk)8#J)!*;h(bc4}M<E_*=~Lv;JPTqc^YY@9nEW%cxKE)Jo-_J9cyuAoJp$<7J_thb(M5fAP(FGRvC>@ON)Yb&<Xm-#>@RFvb_l&6f^aQolTNB4N>k3W^zXFiF47<*vKt8x>*HDM`*jh!gi&K37$BnNQgbtkaYW-wI1_VAzX^qoHi=qukYwufDQ~wno9R;dBInx0h}pct3w0vXHqj1t3bUSxu;g(4kJJkTO2koOTimCIOLjTTYZvHcG#`<|%}$J;GI+OAE(KQ#0ySa@l3n_XoVChQ_HG4L>E^e5{2g4~Ijj)N1s?94Xe)S8Dn>r(h)M+*XTaI4RR_(71IPE|s!bg^!LEOlEXNAMLLRH<ai+Nk@aS0B7;DLu6LppC{hv%X9oQwvC}QXkO7*H9URa@xNBwlB;jJij^_{fIN%elFSwJ3mMN92X1?o)L4iehE|9)tdN4q}nlk)?#EV_tB_M+R~jPzJ^EoXVPw|R`^$bP2n@rqoLSt1w8AG*w0Ai|&mqK~2p6eW~OZ|{WSr}<PFu3DC{v{vn8rs)Pz|M1KW5C+jopA7J&Pv-xP%BaPF9{3C)*o9yVIIa(hB#A%?d-l&u+HHCDy&nh}8r#JOXApUsG?hPD>4W=!ecIw^!{I~nVh@S0U_e64-#Q(jlf3gF+t!#V5CVWc)07Cz^h4t&(pC`l1Jt=8px<j7q`Wx}lmj;f+b#6(neGR2(X*FPq_@EV)Z5&qyMP(_wSIu^-|7!q;}@o{4FX`MOy<xHaFyU~j|0^L7Avl=zN-U+>UZOlSrgDYv}DP)pHgsMROclzlj@f0(HLR#TMhxtCF*BHnsv~}Qkv8dhwxN}x?FV5{1(va6F#f#p7fAVEArxpjEbe%ZaF*=b{*Ra`}3GL9;#PV(>-AHAd!~3qkUqI9wTTy4ZQ9XNQ3oZh_0vBEcR4KU9ac-lwHee;z9Z~V3_ew3$UC%|F>B?+M2i$-v^QMlt)Rm>e7eoP}|qSIYcav6WJ@fA-q*3USb;P>_W)qGO(vAKiJ+hQ1#ebT@BIzvGh3Y_Zf3uo%;p`*xkDJ@n18ZXI|@bKGLArW76#*?7}Jg@}j!e4;@CzhI2KG(OGX<@|6uV!jyd-&S9QZdjd8=$|}RWQt6DZ%bl;tb{rz+vyus<;m(gfS%zGLRqQBy?HSIX72vOowzB<BJ64IK0mle;e^Ms5>|I#+IEoIgt<<D{C6}APuI56#Ae&`~+yx|NAssRWOcAKN%*siU_pUatjdl?_hliM61hZ&1o4zJ*F$g$5@`F(<d%Nd<a=V&0kEsVryjoJ=mXloYcacj4Q5+Issm+o1>5z-It4yF>keec7<L6<!3_(HGXssY?nga&YKd(3||A`hTcnFq5u!*SdJwt*3N#XjKhx}zoPQ#P|V8=$7s7nzG01DIOHw-L|mUL*de_K^0tqRmc)TutniOh-#KpYonWA)XwIy@YM<K<HXNh%0%pJzt>qJBU)%VizP!ODR>`m<Qa_k$m>sJ*p(?|^;%SW7gsDBydyk_iT#@1Y>+mex;W*sqmTXnPH8y_!%|p*G;eF!_gf78Ad;;>09l`7=s&eU&kPU83QK4!h~RH>PNCS>FA0k{QJ!`NjF#Rf1&>F37TLcBj~K9R|mc6%jN=U5lJG46c+w4`|JC*BS?XubD{Zx2mdn85Hw8s%E?sg3k-m`AOl-A4*5!DIKddv7)75xrII;2%1beKAem+M<ofBQaWJ(4ygVDFZbJ1Gm9)s`jy5)oZxzfN-5;w9JUGLK1O~LL6{B-5fG5UNWTT(o)oVYegYIwDl#d}04q1v&yeZ^gM<mQQyhFB8~V^ofab+hjlVQu@ZvM`!ew2fs83X?NE$!Q9@%Zdb1i6oJOXuqW8ygY{CP)E74S~As=|p<kiCp88il~sjUV`D+aAraGWIc|(ceFO*ZW-&y54vMZgmj3LK@z<)K<eyYPEAg*h!WKgvA|vV2pzEVMuH~F^#cgT%t4#0?Z>05YrWnHzTN)6}>JpU#yKEaS)=JW97iRe^&`@-|~pQG9l0~6gQTC*n80<V9JM8e`+&Nva{$RNBI(6c!F32uyCaHi`IpIE{*n-zFJ#BxzH63lFJVEKM)G#11V%ZqNVH1TIi>tq%R06&-;}~mR|EK8`9R9Yo^^q+E2Cf@}AGJm!%OL?w4Q*;#~p4==%mF8S?9HrO<_iA5O~IaQz6G9MO)N_Q!&9U5od@2-sWXX!*?LP|A!{w1QN(fJjA-aF%IrqykUDCIP#NlTslWJp|OAkTHdufRDkU^cidoKp-TT!e--vx3Xt_w-X*SB!a#dQ7CC)Oc5x76)-~o7Z=Kpv>=`aU2T>NoY3|-Y~dZ0WKxkbs;@0W9A7N3&G_I*6-IpJhE1bGfvQLxi_h=cpr4Tltm6bE`E<?g^!Nr7jNqigE$q725P|}~pM3j!go?OE0X~z}0)#PLsQ3*t;m#6H8pPn&Kt@xaS!Hr0Qd%(fMl_y^w%I6a(tkxlEPaQ7>~dM3i}B}fd+QIPy|5}+)qvNj_EHdiGkZBfN31M!oKlly|BF#HOkCEyyo;_~;JIG0&k@pW42$xy<SH=Aj22^`jWhsXMVl>OW9gAFpz-6}t}Q!`qZ;QPiN9D=Wup-jAtN8tBydIsX>`@8VKpg~pgv>%<DSL?2ydo8;GP_zwJ|ie3G)|Js)z^^hxcLTC?Qc<gsC`B04HH`6oLpPxM21I-9|aXB|bw{T7G~oM)VGC1C|Zt`8ETLK_IeoVWs(Aayh@&fiLn1mWia(fU@NY9H~}(foG1RNxmbC7(|&kdq5L^>Yp_WFp%cm87I1{LI=JwL<M)r&gT5RP*b~y-$b-wc%JfQ33YznY5hl*-Le>Z$5~+31tu_`@Lx{{3Be)Ut8Tv+ChdjM8Vp_*#jIv+Fz|?<#Rtng0EBO~P}WSX^Wtt6d=A6`eW543Ld<xk%Z0SBuMTJm68^JAanYZS=CCV{og>fBMwKT7<M$zu&>``8tZXgDQ=J5`X~3lhF#&oU^~^5h*msuH=uet*<t{E65TMA!AoW7^+pzZ_j)Ad^AooQRHn}3U_u(*__)6Ij)%mrk{2KmZRV-z(0T*89Q8;Vlu^C(n?`Lr9J*HJE>UkD@xpri7>vWY-MFWnY#d^7Pfj@R3$(nGz+B2|Yec<ahk5^QskJ?GbGE=QlkWS7w7JL1s<E@2JT>E>lcy^i^)MT3WE9_JsWP%Ed<ZF4Go$D|yDN^B!l&q!%F_$qHw5l^EpKcP)52s(Q$*vQ0J1ZNbAhmC<p!O*cNbBhg+wrqET<n}^IRvh*;*`rCMmwlM9Bt%UQg0R|B{-i_w#>>#s%w53ranuSH$w*)5sF2{$RgqNLE)^z=$6SfPruG;gi>xCc&MS7GlL-TYMtnoH^dELA@S=aU?_tJ>c{|l8#697>)vvua3>WW<vC_}*aO@6z*NA*bx({R7W`dgeM%ACqM$W)9x^cVVdJ&+qoq&}imbg>IY#Go(5n6$35xiKW#`=@vp7#0MfiiNzb-PeRcN$ilwzX-3|K=0Cq}z4Dl{0VYJ_+f1$I8cI$xsd(ve09mqKE^_rS0ewy|Y_vn&iZq&-^@D&QA};Xj4!A!)bM-oxcggfECr1Ty!4g{hzHo)R>1NjS*&t&!LiO*yrvl3phx=zw}ptuXYBl~n5Z3doeff##)wPE`<&l?|@r*5XG4R(f|XsE3NZ3ILI%gfMZe$0vfAz>PN(GN-F(Iq!&O{LFwzV#6eKwX8W0&<_1ywYwZGh}kU8e!^rgA_jc1?v5Ex!LX%y4h*%3S(dvn6fM%-FbDRp0f*X&6<B{8h+-(d(=i90bHT?oY{^wsC~b1)-AJ#dIla&^GGQ?eP>1Q)Gmm1iUVIK_>h5`ew{J0kwpqaPLa^HdI$c+^cY4QK?#=0PP-zZAY7B3V61D%_kVA*%G(xBrF?+$vxkmf?m7Hd=seI5D(E@#kb|1M)@w_QC!^nrl#{*mB6>q-Al}Xm^b<jz2nJs7Xw(2~Q*a6z@Eu`r!l+&Vzx_<$3Ri#VvNdaIg*ae}BbV~k5o+e)Rg-DGXWgPK}fl~-;?RX4gEw*G!9pDlnI*|kTQ8=^_Y%WHdVpAKcNo$54q*3=DEuU&aft~=I5dPq)1pQ8vnieldIEyzQ$5)lArtldQL#N<v4}M7VKDe{(TePPh5ZqPe@3h6Vf*v<oTHu-az*=)f@^W{2X_~f11qNHr_;flDMwL)SFzc4c!N3?2X_swJc5ZlV%@R-3t<`P7(J{G?`!>TkmIm&lk@dZs&v+?jYS%f~i`PvzQA|s@E)oD?3K)p61c^3mAm(29vyRyIViBT#y{bIo8gY4y7huIc5X-RW#_GBV5ia<T_p4K?dx2v(o7Y-OUiL_N*j9L~T4CKDW+eRiLxfHLWJ1CPZNv^1a>^Ph2&}~!y0q7RbYUKR-xqx&>hia89}^Hq^r$S8@*#79pBe#Hx&;$^S!Mnc-rC5<PCp0weYaFzby<q03$Nc_n)YN#&_ju+Um5DV7Qqucj4@eU&Bf+6$uf#Re}%$Uqfit56v6=H;o8POa<R%??I(IglQ=<yk~f9<+dI0p4m+BW2d(3LiL~@!Q`yeC#ioK%J?k)oM3XoxtsGl&Vrl#VGur4FqMIG85R`0*`<&PoM%cZ?)-2Euh}0QCyK)`u%ZSyAeW#C{-rCXhWC_^9s4wIfOAl_^OwmwS|9`2>WUx;+L}~mXcK|;z6KsTW8cv&}WpWcG3+pC(^}e0rn1tHEN}Lyjz$C>!pd<Hmwhg66WNB*q=q)LL7=wpb!ecxw#u+R=*{p%$e|z`h9j822d~%Fz$39pXGq|1R8?Y`-`eA;j^|>M4Z|<_X{AgIvUY^Y%657R%=`uoT2{U3$%ZeCGnqsO>KHKn|l1!6myUZ@4&M%M)QJn%kk}#xm?SeMiDhz=};y_B^{h%{a@6*^&3W4+>Zk$SD3Y2Y0M`>z{bM}&QlH%lB5F)z9$uQ~h#oE@HDk664qBy(D=t(@r?7Kw;Lr)vc;7G)SoN<vlCh;7S{nBjQBxvVP0Fa>z4Yi-m&!<Lo<kX3E;wHloVMv1y4cpc!R%h`3=FG;r-i|YVxVCh55*f*}!YTtBF9k#m0-swcN#lAUO$v>VrYrem&#6`{p;zG|OG*dkV0s&Gl&Tnhp^Pv&4Q+I9$X8WUJ~gio%=5(|7|6Xq>*o3+z!9w>m!=yNeVWyEu?ZL|J(!g)xZw|GY9L;whEb9qj8Hf<sj_?GOs!iutHyKJGmfRFmo{TJK@r-HviNn)WQKbPtZ<LY?eRoB1{<>Npa*aE7(Q4<gi?|E(GCRPKnNNKubIifoI=(x{5GQJoHTomDulb`7Zs$Py(L;^1Ixtp9(bG8CwsCz<n+i!SL;tDYhF*!8nClh^$ZpCY6u%WgiIeq1Oz(e>YN5Z)Wes_NJpHMnp7tu1LyN3)uQd1_s+d%K)Wb=2q4CS-wz`^;Ue)VAkxd#YjA<1?Ns{8K6-TYk)0Ls?dM)26`%$tsj~9Azeld%bXMDLLR*WW++~amfZnh^r7<)lO&>=aT!<O)lGGhV8Svu}A5sc%e-@kp4Xb>I<xz-mUMt?Nlb#4LgVI89+Wd@b`{g+`TBirOB}0I%J2~)rMco2Be!l$Nw?jx-koOrLCN@SuN6R&efu71DMHQvvuSfFu%79QsC=0gV4>;0)EupwD?tom^MnHOlR)N<W&_YzgBw!R7xKXcHj-w7w3;QCFI`uU?gWoBNzg9f7K}4@Brq91Ug-pdKx&31RjFKGqSnY2cztT~ZPb1oZ$nPw`b~e)tD$2AmgI9>7?dCE-)uapM++W-@#ebRETaWbqaf)7S_?&*>CvJ&X6fpsNyb5x<?=;v1zNYMxo(qSK#vu^^^T-!Q9ifU;sFa@0Xgc#i%cSc;sNnF^<Om{}<_b1>(V0*YjwCMR>*15GTI??OAzrf%Ciy671N068N|az5Kk#lgZtxn<c(|9msmeg|@^MB6CrDB8k*FDKJpbsvk5=A{g9H8QPa=Z9?r?S^64~9GFE=+b4?<03lfmJIssWGzo&k`0Tq)ch5X#%$G?ALcQr6~Vd&V(o%<<niw{4GM*v3BX^T4csl8cU2XSavnY`B;A!M)Q78M^Q<@Pa`x!)T0u?>!LY;0Bi78@PU5YoJs-rJ>i{6Sk~qhE({nu9oJTvg_pKxh7tktHRkfhEytK_uap1`a3T0g$v#Mq<H~KIQZap5n+u5A$QmH_&-9)kO2b*imytyZKE-@QYS*;BBF^bGcrEX?bx$GKn4unZJ`O+^rmCV3+yHrsF^_9=90JcAgJQF?&6B3UABIO`RXidYG8M1t_SQIYG?**4gEn<?=so8-X@!-IhS=&ljrBIN-~*r6A0&g&h>=cgnOD`7Yur?0YJYY&G&d1W}*RuX$pqIG)7;K6)~oX{Ff#X<n*~?a5ToI`9d)UVp@9*<Cpia>v)qS$6X+oWoT%;2KW8sv#_vG78E*K`mHQ1EGiG@TwncGw|rAlv2xiudz`~u*EOeY@6x<c8>}uGrNIvE_qnY(O=}2aTBAV<|MFSY)8W$Ea*1Nj!nFmu*vR)-Hr~DQj<@N_g|or>DO|J%Q?t{lLE+#q2Q0=c`&%()D~{rxk~J1d%wow#NMQ-e+00$7b|%k>{fQ_#@2$K-=<(dC6xaIH=L(XO+X^uaT8g0*CEIt>M@uu(-$<=dnD(0X$Vp+H<m0iO5XD?=r*CCTlydnb#H4$n&xorMa+3R;PPOtR{Zc-0u-3<P+$Ttxws*kBG?zd=rNhAt4RTth!M3k#DE}eJH=&kpL&~w#jm`Mmgx)4?ckC|R*Ulz-WI)~qW<DOnb@iYTUReKe?zShCqpuy(oP7?1d8|_T4;?x<ea$5D1x2d@X%(=df<3hCe<)>p(<hy4i&J42N$OTzrBbEE0>Oq9<MnxSHcn|&y-)Jn?`JZS&u~C>+DP8%KJVr=&IGxP5^=4|B^K=c3`Oz}@z1a+Q$9(iK2#TsOEY_W*Fm4p<!nn^7|lJ+ca_%6+BaGr7PdS;GR#}O1*MsC;qTM*8w$91m`t8d;+t>w$S0&C3m-f5T`H}R882jvatdih!Ar~@7PD!BK$)1q?5c6nGsC=PgwMIhA_heuszW(E%*Wx(amj0iY($Uy()rK<6(GJ!l>!<VG^%unX*5ByPE)dS@|-q+$U{R07;!N`0RtE?z$4KK`IPo4{_v)Q0@ZG>v~QhJ?9GiAVnj?JN}9<y4+J!2Wv6BtB_y%1vd+hntPvKkTPe-v|8b7)QQN)^RVpow{M4~7<*h)MN#R=ZyIV>OnmZpJYOhonVuvp5^B0S+<b!<sHqI#V05MQ0yeb<TSyP7&k@eiV`n^*LyVmD!K5bLA-MHP$9yyh&iCL&pscaviXWA87o~B&L3~5mrmTaewLWfROx<TA=IDK7LonJwAkFL*Xn+xNCki`R5j6oRcDvk#RG8F@((%7giPU%~qm~A#Xb~s|#+-o%6JCmwtJUWes=Ii|Mbh|XGTXBuFHBPd>b<snb-r>N(;qV>L5`-&+GYNOs<nHx?7;<Fpye_`}sYzxKL`5s(R>Ixv5eAudWLqg!r-~sc;WJqZ0<ZM>^Fml<)l%es@Z=!M<-*-`>Pfy^JHUo-LTnp@9`_FbjX^Zwfq;TG;b{RRmmWR+#D3zn(IZtkX$PKI-Hy;Lfe9gy5TABCpBCXY5ZH{SBq5DpBT}SBq$**j35lX^aHpLj6)-G`%7_XQm)04n6jmbYfaBu8S(6PDGpbg?DQ<;%BPNV8L1}caG!a2H$hcCPnDc_*0dq}M8JQGxiYi<wGEq!=BQDl7O%W-Q$eitRp;S!y9zlKLdX;e6fKy0Q@`yVHSBkJ5mC0n|fvkiRGJx<39^0~Z5YZ1HdYX31`N6}12T_$4NNpinKHSddZZTTZzzq9JqvXRz6Socp`_yf9);0cPBNMl0+c<6rWH~J3gHB4462k6u%9u$K%8`7cDZVJF9{-}1qJ@%IBa}c0Lv5oB!ZJ!A*jCR7xk%Amq~L6gUtK=GSmAWMXkez$6!apKmPS~oC?m%Z5FIa8R5+Jid_~6D&jm6Ma&)6R**YaT>zsY*1WpG97sTIO*A*`=UYQM*?&jF&-oj(s_0iY{t1#660cxm5D&fDTedX3Ey<<60TCxw&bXPb62#cl^g2S54fk3@>veRvqPD|eXeY?T|9dF@iYE<0@mqMr{nCZD1&;YYA03aZdi9_;uJQz(<B#a|J^kGQUjSfcTFeMFTECoR%fg#Ea3;@6Y03ZP1BxY2qgrr=bhmAa4sTd5Cd+fs44xxXalE+FwP~g(rN63FP>GsIhE%k!;+^GHIjv!1Qu*iK^zmh=Mja~{`s(N1k1&lY+jdg6}Pe|ny%_FY_<^98r76&zJPHh2?@>N-^xXU_#;ORuiPqkUC)vN7E->GYy@)j+7tJ?ElEM!38fJ#ehp0rAA`Cc3r-G~Z}o_5R9=ks@WP1^e9C_w68#{+SX)RJ(qiNIof5>}@2$y&yX3)i|vWr8=p(}5Zz7-13tOQh#?XqS`O=e2~-g01=BFI)D199SmJs)zl2d~zORGzQ9O_L5~i=cd#jkTG80!@`7}p1BGOjVyu`cfbD}&3a0~slP(R>bAq-RJbO=u~QkAul2u#eBOV^Ge{a;&|3t|!mDT_WusG<v_<W7&^J<8IBLu}_9ibaB785DTX0kPY+aY+CU<18FUj4Ga3UoQer$ZFoP#fLCq**2_HVPkz2$d6-qaqtCf`FN-F7}mr?#z2vP%?!8I3%pe!`Md60onyl3Z)yGy;LriMF%O|LaF(`g&m=!8H1WfnBh&43kNq?^Z-vNYFYrBVTJy6NWI`19Ps6tWNe`KfI^+_64lAV%64}`ikUXV#uM7T<<t-Ai|2mo8{p~CMVf=;@?ydW^KBsQLk4tveeXSla!JRd9wZ0+ze&6lHx7rZhIy*r+yX1|GYde$a-<`O);DCG$$#N-X{GCx?uW+qVx;D9!uv@`ULsGl0bZ-xT9$kn(UJ0osOr|`Sh;&=+*N*Xn03oKNb>{p<ES72ij~DMwm_KoCDH_<<4B4ts*3d10LDzN0KHv(SY}mEA3j&%+_1w%n%rP3WB;Q!1@qhNBC~$l8G!wdchoH2VpQ8`HPe^nzTfi;<XN@6OqE2djDXybgZ-yNrM=T?xf4)<lIL%^gx~)VsHbBA~oA#ufadZbtF4FuSvTu2oSEs*=~!wuToo?nF6bo<~VJCAZox%Tp>;v#vdrzv)v3|fRbhJghgdTU`Ru81PEm`DrMElU&scp0ryG8Cpyw8dVN;i@+{_=T6-58DM>?Ms`9+2DpDjeyQPQKwKUp_OHr)NtFDJY*yahwhPlYn8$h)TFvo{wF~-7Kf@^fLypqh;N73|kp~2~m)B@C(hX;uD7nP{XF-RT3-+v+C$@m}nE_<;$V9P7eaw&3zPu%LTlV<2}0`bXs(oZ1N;o6=7FxG|D+cn_%udP6&PzaxpPn3~O^S(BxZfZmd+egEE-<x+i<!RVQ7un`+>6k}fy6%&fMi$$ouzeqBWJ=QuOelOh5GeeZmMJBHd^1NA#lVEJw0e{LC%c_|>^>0=vLoi_E|nkAPC+2p`~>b69`zFX6F?%kOhn?#U16FCbWPO`;<FuTX@ZEUyx58;PlI7_)uNC*GdC<EDmwYM5(^u@Vdq8;s3R?%{jT}#eaSkMS)r8MX~v-#ni%!F+>xIgNWSA}m@f2%qi{^b-;>0aqa>5NlML5V(UIGoP3-%N3c>ficSXgYbHNThS>Wh#YQ~Y`$RO&<pw^}AtFcznQRPuiiSH^-VUoz_cX3oT3=hcbz9EQ{Jg}s)^g(+7Qq@L$B%KM&C-ABFqI5bMpI!&bKadWIE+VYWVKeEzQ?f18(wP_~V_11SB%^CGnxd?QFA6w-jqa*Yx)VVduD^L#j~haiSk7%f2UcZ%QGeXzlEW!8500vBKS&ku>Hw<V)0jM6SlEU(IIw5w@(k2+>-PXWVg`aQqLr9jxfQs>u?BfGN9?uNJ=g&^GMUwnJ;8Y&&!SHY7MgK+IDV-;*lf;ROC~%<^FH#VmYAb~(`Cn|IL1soYObw){w+Eb4{Rx%>1n*RJhpA6349qnSBZm5%cu|~>A|P~sFy2jGjy-^usKV6WL0W1LzS12753Hc_zU*LWIxocxb9Ed?7SfuIqbU07+V%QPmm87ka3!)^+Ga-@4S^7=Nthb4b)63mn4>F%x=j&L0Px%5kmKhks9cHJV4R;Le2ZkE6b-cG444~uoZe}gC>^xZlQ8K%qC8ga5RJ{g|46VPO^Z4D+UQXCnh~C(myFW6p@N-Ln5BlR%4=*@K<=-PAVJZAtXmulW@S*zlMM|1uUNF*G;5zl2H8?WU<xGK%mKzei~N}MCzvgChMjW9fnmh4Q3C{p8>40UEj))Wo6eKzzu@Mc(BN1@R*&l5!IDuI0m8dbhM*^kz*v#uv&8Zawlk&1Lp`A0uFHhneMseyg2IOe&#kraQ;c*jfaK^y%*bZwqa!zh%iy^{7wKp4Vc`BqIwvtA~Bz?`K^?taS3p$=796HI0{rQEt+gAuY354h@y^-(VH5=!%s*DgEs>@d_jT<q4`roYr)uAi~Sf_XjR~=GTq4n-v0sQU=ti<nYq+Z*?3V|qhUrmJx8YUxKnM-9+{yj;)`skEO^QQmpCqv<Blaq3Z)0z%@Bx?YNd?8N?9b*BG-@SYi&K7I2n_9EvPztI2MbiM6}h@(Y{Xr^nIC<wg{+ZU(;HA71chU_EW=Y)c#Bj#BlAMQWgxZ`{|%s=GHnqjE>~wXe&=_-q`=eci!}Pa-F(;5>+nI>4HAYUDh4t@rbCCeFW33aug2^SW6p^XI<{1^=Scd>Xnfh0q!-ynDn;=4}|?r!OB#y4javv*`Jtrs$UJp5kP32lRdxSk1~pL8(|NaAv{)ket~+U;>(w1aNjvwJg-(x4?PV}a>%n<Bt+zbO#dPbZ><ul7BP5D0UxuaK&R6Lo|2o0>+r{pN`Z24asnjSz?PUU!>O9ozd^Q0ejM=~BPhu}j3JGH00zPahB|S?mb)BI_Z+`2SL`Md)adeBs%_j-sL;R4f8WEyFT&~4S=~pE%ID+aH(*N4e?i{@fMQr7XAb-5nwHhKKKBZPKwbyxO01R2+>>=u{9G_jhwKAD-PS#FeT1~+-u`pOvWcuRe`ZxacB$r2P+4IIxhrq{El($x4A=Y53*-UA_88z~+!;=oMro3{$5{C1NSE8i=}}}bu(Y5RYbrNH0!k0`NuHid(74eU8aR`Qu|ez-?Yp<VrU0i~J#Q877l?<P9p5?{A+$KL@GD+jR!3%42}s9avSVVDW09jr1h{2Xs#;^*{Y!;L@SjR6$=F^r4B8;xx6YeL08|9BG(ygf%3vgbPtw6?Ai4>v)B%q3FQ8s;&-x$Ov>{=PkQ6#_mS^CcD3~R2#E5o<gJNqtssbth<Tx2Bjvw&-;KEp9<sp*#KRjP4{aRROYZTi?cCg}70cg>i3;h5mHPHvpbrN1X81ebhbu(4c_B5&A@yL4dX){IfNaZ(N9VC0mjdre;nPQxGc*N58S3aqrBszw-Yd?vP0@?K3D!^Hj3PA|0OD5(V^Ok^gX0l5C&&>hIdlrMQzXpy{Y7n@x7@z64qWHuP=n*w1X=;wdi+I}~K3!19RLVLE%z<5C7mON!D2TrhRRV!`h$)0WAT8fZ@e-y_ZyZRJw_zMkZydY9JVoKs38W*K{x$Yf5$S!*bWIvX%I7LC2K`AFxIII`qa-%eCF`i+0`lxB2w>)*EldPqHs^f%H=&^EHZp9s2m^wN3SbzA&rm^Q*alMAKx%Jy*Mijl1lQWR6G196wt~*XJ^+8^D2Vep3|vFxe%0VXYK3k9nEgN0DLw$<Q4D?7w6>!??|?WgE4DL1U75uTJsTl3)D^p8Cv8f^l2bHn=xJ3wD>Y)DXo%;@(d_^=8RknXO=G=>W~Z4kt1(JR0SWwrJqd|}PAx#7HM+w_WilUA*b7s-ni-{yP?+f8JVksAs}(XPKGrjYPpO<1w7%-r#|}8LmuzN+vND9)4}D7)mjv<kMR`<v>S)wuv%Z{Jh7=1G*tsBj*3T;Jid>w>h6hE#cc=tB>tXSPX8?sJ%)0*<tz*AL0D?XMD=Us2t{EI&E5TD(xF=w_`sjQ+*q0gp_10Gf{?rJ=f+hvS0R7lB-9nlxl2w+qMuc*lwpCfl`3PMTduCPXa=1(78d+~_jY#XkNMUGq+SA_XahGp!Juz`xEHL2Bva6(@y=#rXHg{R=;N9Nkz7YU8yU|MnWg5|KsvGioHosE8l4P&Xmi_Okc}cR&#8gC|BFamwuIGASeIEKf3b5;66@c<L6Pk0*a=?*&#et_yyL?2QlykQ;z4i2f#Gb~>-&_75@zHwE{lJ8(LB;qKGOLo?Ri~a)v{%6IHenHljGcxF5Cj;Mo}Zi5_gB|TLCG$79JZBQi+xfqMJQhL<>(+VKY9oG)ov_br7oVJB_&`7LJ-(v@eu)?38c$bI%3j6H#ykHJ6J&gk!X_>@~4T4+l-}I%I|FIA;AXyAr1fObA6>?EDW6ZwUOeB@^O$hspn~NSKk5}u33Hg0dwMdo#d%;2PTZ_(Tr^fI!N(bTP*7dj1(7$VMcJ+Mjp6i{$qT7n!(FScq<pYob&45QYv8|&dkf;%!F;=?h`V99qorfjr{{&_DK`?j9>NB1fv;y6b~|REE($(|MxJH76L8l8hv$=pNv1S*xLL>y%k55M~VO*r8i-$T^l+feNIxuj|=VsV;dM~SY)mPeRB&R#W|N&_|U0>K+4#E3}O!Z8E^G+w`!_3bugDt{nxoE7t!vVvzSq|)>(>qjaC%jbG*^ma$rO#-3im9hgbFtelXwxb?TgRdm#%&2v?}q?>yXm;f}ggV(ylw=y(Z?9~?(nHwZI{y170dhCWd|`%O3FoJ{n14^*#Zu!d3&;CfO^ex*-%`h(~>M~I|2D1EV9yLE)|$dbP-d{*;6j_llT9G!?3;IEUV_lXiQQ=+;YjtNBnoY4;9W9?Dbhbvty5l5sqKwUu*u-dED8cqn{<oN@Ti8$q#2bv&8?EWzpDH3i5RnsI4LOjQD;nzD_{JI+9bqMMhk)01+?GyhTtC-;rhQ}%>u;raCV))IA0iokV8!WxV;7|#Cb8=61L;mitao`Aex#c|R{~vDg1MInatodzC4;Od@&pKGmJ;YnHzF@VzQ)MU?xi5u)5tmONl@)wh+W|67t+Ya|4yd2PA{{VGGw+#hm{K`)4ENlwowWXua17|Za!yv&ooTXFtNaG8N_EgLFI2p<;v0(^hmu*ZJ3tIyEtq-+izkI8lcg$`+`=drg3zLjUf`ipX0;HP*ua`>nrlC(pfqiqV$34GqS`uk9-x>`97z;tNn>a%<2PX8vsakc%;vvv4~h@kdGetT<fzJotDLcxD4#zJ@mZ-?fUB7A(-d&PN0%K})%XI>T`e>|`)zf?6;nqo^npq%i}<KiAMz(O<bYf%Uw#nF9p6N>s|JZs`qfA!5(f|*as+vopn@W{M4V!Jnn8+3%6QV*+6ZqzFD<4#S9e}m`E!%!3OxJ$a?6k7jB`dGNkKn}7s}u%Y!Lq%A2|F&0zw>R65LoVWXd|?3so%k06);GqCLYEAx3nC(O|d&$|A8)0Ie0igt{ufH_;81mQ3~`SkzfovS6}9`!=Go54|*`?SeG3PxL|mgW(>8w>Ky5O2(W4UxD6NoRVow1vZ2>wvP{9Q=<%Zn(yH)+Ft1M5#*Vr2mR!hv~{YO7i@3URBN|U^^|c>IrcY&+fsFng~+e$`n~#zT3?TGFXeFJ(tA#GIbu){mgmjE8NhSZNM`JO`>^~5Rxx?%{{6C`1%vtbX}qhtrE4ckj3dIklgMPv0%Re47yD@n6h6;oFh;GT3+?b?R_dmiyG3RX<t7L%`w`C@Q=)X;)-E{VxC(pwc5W&JEbhHx32nbyq(V%8o^BJkXP|7z##FE9oMc?8s#Petu@Ja98QdszBikFn2TP{3y&0l{l+JhT;_ql`X8_wg5nQwpu@KXrx)d~}G1nk^s=s@eDq5$w>icn&_m&ToFGv1b{4VhkFLeN<3#8na;(6oJLRoAxo~hlfXCTJ~;Cf;d{S(Kt1_BmOO8M}VvG-gnkoW-d%ytQ$(jRy7{2!}I5CuJio>_aLXS};uZ`oV7hS`Cv#GQgq(8pE~ADyHV22&AS*&z}05AHVQvKaa+aeQ7M@<ldFGusM9g6wE>esNkdmeKmNmk%0=6;V~j`q_xb<ZCE4eh{Ulee@??YzcNFc*n1MFxp$l+uTs78}%!uDHX%$>FJY;Db@}kUq9rqHxUXno97C+lE9``Gf@%AKnc1~>j9S|euom0+;(P0+3YjY*uQO>-=Rqq326W-edZeDKB8#t;ynV|GAQ-@C|&zMK*qPg!v)x66eDE5TXJ-c?6z<a!L~~`If)4-dq1G>+y59ODmQ^x7n%(09uU?~S#^TCHZrN1Zd;n$wI`_Zy^E`dpjs-nx(5XCRtgxZm;Aq#Qh5I{fGL6ASpM3TMmx!FUz*sPsCi`Z)?8p`^lKy)sUCitA+_$nr;e{knW&d9RuB{oF&#KAoi6=}4U{f*Gf@^kQ;$y3k;6uRIj22)rmVC|7#v0ukcI~A$~+-opjg{%d7ZgiU=J!CD4TTu=%Emwbc8OH+HnPbe7HxzO&%&9uLKT_z8f2{X{hm@$f7Lsw1fE(w)Ot*-$J49Bq&jk+ZZ<spP8-uLEo5_wDD0=M=A}g2EA14+Vbam$FV3J>Gz@`dx&8?`<1F^`2a=p_;nJkZM2~P2NdISNu-cWY0^6oAJuyM6S@WsOAqKq#H7z1G9<GE0EvuUW(k99S(>&g`n|Xh=%T23FX;~4x!QDn0~DnvFyaaD2P77&QG`6jg&Dfe`pmB`+5~*dq1r+{&RKSG$Qawg1`7~YfveXfie_X)AXivX!~12UYPOe$4R?bnZlO`^at7yX&!s7U69j`1FbEa77wX^YXV3@vC3MP<*D88+In8OYLHf8=0NA;$&;!AfIjLu37CqX}_cfUKY{Vhk2RBazfiJ3g6Y>v6z_A?FU21IdBBykjH5U$&YEh03LZm9;sys?=UuK|4hs0-k=@$zYTh^Vy+Cf*On`=2p=cL2XZ>hwHq&v*PWN%-UtlKpaTd?a9=q57=VQWm9j^;!eX?*rcT@zB3J`H;nk<I9MQI35{FWDXI@^V*E>|np*kBxwDa-H4l<WwZa{3@D%X;MJf>}DLZiz1ss71wq?_-6XU;ev074&Z(piT45Gxy+meR(hg0%T6)-a%Xk#V2*yGH!)u56bZSIzc=ceh@1IZc0t-gy9m!+pw(HMHwp%*O0E`I(<*kOoulH`HFT<znTAT{4zP?adHW#!Jjy@1xjeIwT6GBSaO(|2XKhfFmIRok2(mZ>tzZi`x8#Ej0!wS%BB=}|XH#x5W=03-G#N7LeyRd2O*<v>%Sfc|x4^C+CBuM2L`0Q$BTMK$u!y<Ff??&b93D?MOlus6?NUZq8#1q)pcg2v?gre)82&vbU@S&IGKqH@oYqeV1wK3{nVNHuV$T`7+V%*^Dj)lSvS#ro4XO)aY=X-GTI_9$Ge%QHE@l?SZ<YX1E@e@6C&_f}(9{JGKG5>^U2_!%M}SQZSx$J@7ELyFYbR69Sc->&W2}WxY)uwWHZ2zr{6OkRI4y-aFQ{~JaCOPPXEdwD;=iplF}OKCo!M9Cmqq%q88L1g#W0dX)N$%gE;cD#?#o>AtZUAN3&P7P>`nuyYu5ofI1G_f!)z+J0fb%ktId3k*YZEZWhVnx5OO5X19{$qpQ|h$%0H1V(sR6ff*l{DP_fgk>Mcft&e-`mP>jpAq|zM{k8Dx)Y=-|sYE4ahO2XXbim=B29YtzvI}23x5WXNRwxbp)Ib<c|oPI>BV5zEK_*83jjXG2uv<onNuu}55=M>CNv{^`I!?<v4%aCA$ozGL@zJC9JGJHI1(D+_`KJ7VfeeR&oA6%b<5@fekI=cOu=c+?)o`Ppq05BszaBx3UbBS%5%xn*0w#S_fwrl1m7}23J(iLshhKdD<2?m(``R0?w{pF@0?46Dl?X=>XepLmbYdO_o9~>12Yb$W&6}SL`0=p{9q;w*aVAcNEJq$ui;y4L)q>fb#R-?pE@D1Phs0H&ULb4eOK<VqbASJ}H%f6=v^+FyKDEF1Gx>um<#5|^6z*0wjoNnT87=r&4%3fmwjJ))f+|lXlij7xEx8XN5^mGKNHdjv`q<qXDkZi3l6!(H@AE-tIOZjShxJo6}V}%hug>SqQJ?xqA4R>br_>&51Xss2;c|Fb~BNs}4eHfgmcvf`eZJYS1jWqRVM{q`@qdK-wDH7@gJ%cCXQ4U|vJSgs3TOY85$t=Q|<Q-6>^N}xAf{}&?9v)4KsQR~ds+Yq<dm0i9#KDQ-LS9Q_?ZP1D7do%gg2?nriBs|4oQNq1^my>V={y8Zvif$Qh`<P2AheMV#8HdWDa|Yirk;eUyih*)zZ4o|x0mK>tGnseR%|_BocUjl-&q&sf3c~Y*yRpJ{ui&OXu_WXm?*2348Z8jqXtM@)lcwJDsyS`Hyc{qOL{nUhA1C^sZ6P_n2(jbv{bQ@>m{N3SoOVl2<S$%X_0DYG*^{bCqNn#ipQCsfcou%a)UG;?NPR60qf$#00O9p<WSuLc!ou2ZdOyp8g{wt`<E!VI8A;fsRP)YM1`xZD!g$ZtLw$e&G2-4#EQm%odTz(KWm(h1ywgE2*`;Vp<8+0h%NMB@j7UCO&z${kqjd|EX{;lSOV+iq;BTX2^)6Luh`cTs6HO+pNt%}7NxC0c!0&)Fir6Tf1BLDMq!Q9fC6CEl$FOP%!~wREjXON$JJqxS}-3ZC}27I)wm|#;b1$lel|aSM!*f1Y*>uZ;#!X)A$8-mi9L&I@Z^(&4aLE$csSMwlm>PofPEjR)gz4Nv5{~1?C;3NRCK5xUBL&n8KXLt<54&7L|+79Edw3I3NI{9=PdP|tS14&tsx(HaYBnOi8S{YEMXMElZgaBouk;AteIkje+3pcdEZ=-n&%vDsdBw5Uao7ozw>Q%?6de?k(cF(^*jUn!J)VJLjw{C1ME~l(CS8G{~q92D5`b-y{)J$`7v~Z{G36%7c(E2AtYAamoG<if9b2aNtJ4%gQX&i8X!a^&8IsbqjF&UKd!9{nyFUJKU;?=aFwhF8N(i~wyW$GHBoED4ZhF?7M^0n1e0~VYe7ZW-K+!N%`E|ySJF_^&=-{;&iBE>dUw;6U^*vBr3wrMAyHD?CXZ0N<x}#pSqeGWs8$3=Di9bt07MftRi0W`0<;(Mg~oC76djE<i%HK<R_d%iX}>`Y9-tl&jM>b3yLHjcZdoN&<^)$B@sxswk|0xTJRsri-bQ5&?6iVNxmu5a5ZzFG@wKeyti`>WPFvu<FkWW00eXtk3|kPbnDd_|DD5)=8H;lq0*l9Bw*$fk+8v(u2ffXggRc9T=wh<)&zF}Us=&s^!}?kimkkyZ5iLSi*<dj{K}C3@U{hoBf=`(+z-LLB;w$8KKY{G2Q9CiTa=V+3j*so%W{OdWucvf_i9D0Uw2n-S^ESO{td|vC#MB$hH1|DgtD6!L$Ce^maG5?~CfyFZ{qx&f{&)CzL#RO5kUtLl?<7lo?Kz?r#}kf{qU^QD4_?{=)Li2_^K;Fl^uHKr_MIgf3OA4!=zXdC;@rUoDDBEm;sivvQY9f51Z9-DHxdi?Al8(C=RpcFi?LeWY=eOMN^hM26(N@9fuscZin8sQc98hW$~ISAkUdmaWZ3LIeq9TqzM@mhM$ZOJlmuMdpm;5sPn^O9r=uJcl*XSJ7yfkwf*Y+-N;^3F*j}4TzD`|*CHeb1VWkWNNfkj)MFbOdZUSCH_K@V(Xu@5Kr3U<*G?7XTy)&7LTQ4|olMRYAl}G?d-pB%=B_T`2jtm}r?t?uwam|5TqnXMa);0JpS?hvk7Tao`C*TN<>jZi>zIxGv?Qz9mfS)cMP-%uUk7h?Q;&VEEC?VoS_u7i730e}dVl=L}KaopZp>L4a1R04~;5sS7&oL=npK25L8<j%0H?IDo8k9P@J!C#nSPjhd1L2=ViUS@a2N}JbOLe7~DqZh;71Cpd7R*pueVsTMVPSkf;Ts4GyLPRSQG9qL>&hC^xx`#+cgyvDL9a-;gZdt!?t6abs?{ekT%VDaRZ5fI3V*@X+Op^GL>RbJ)IV8Hal}zKH0BMmQejLTN4#=uyf(>nCVw5KD+k-Vr!A(EE45sbpnMQ`!9um;JHxBr(fZFoIJ)VvW5QOG2#y(KxV#~s$>3=xXt90o6@I@kCtZECH_FMo5I&tHa)8a!<k%2*dQg$W+<*#%DC1@+z~ac9^`eaFY;}0TUGdO|pgEA!(Qs;9B4Q->afrxmZrU^mu+8f7s|71vZ79>SA)vkF@F=w*flDmW@hUvVE|9_%z!*D&1{`0!G2A2NO|a?lLD6KhXJl~+g4C63508|m#;v}}&a)wa;tyFh!D0EGA<O(VaceLREg~9eN?G{Bp6?DGz~Vvz`vxfS(T&l<_%HtemsRo6)dkO-2|@NV6MYy!rwlJOoX|@=jAcQUx77g7NKQ?;i^G*~dxNC|v;xUa@z0EkS8ODr9Xn7bMLD!w%G)#<3P9osb|w=+D9gGD*N~!C@#vhN5k=Ofun4J`_lTczcBe%tyR&0sVS6-WKNM_IlMg*GkeKuf#VmY<g=~ghMXj({M76FiFY~2c!9no2%hnoq2Q=KAj^afUabIj_KH6~bnue^dNGO40`j~ZBuh9;7QcRteZ812F2lp7LGY<#XB6QFUNubIyj;`KAZvkX3^$ah}o$$Oo3QYK5B6Z>;g55XY9alt_g$!SYYu$|w;N=3VN@ZHtV>2dXx<v*O6m^Ua__I6b4Z8l<V;Vl!-LF_1uNH-ads?jfc0Eu^YMIFaw7){N#h68|1>R`ACJ^fJDsQ8VWJ8KdK`fbG;S=4v4t~%P*B>1R$}ZgFBx+Q|a!Z-XD1Vnel0?C(X3h)Rn6is@a0whHfOr5hU_K+J{`eC}P;$pPXdg<lAB1{oELkr)b2AdHtApWe`ldE4sGWswfOFyzjtjOV=J1~CpEee}1;Rm7_2;5SGv+h>ZuLc+K_<@{_UQBz?!%by7~I%$S7UxC!&A$qSSAdlMT0Cw6IL~wiMZ;uE|rZWditj-z1yF?_$)IYJ_rg>;-gWob)b3u+LSXjH8Vv@R`+-;Du>Gw1I1Nw2A2}oof5q{Zyh~VP$=ZdkMnFd6YPhnB`Gg+3rf;01j->%=c&<yaN{d@^kBm@=Hq(B0U{cLgS#QWD?&xT!<h(SwHwup^AzOq`NAKLy*nnbH9c}Hi#FQ2+kvlnqOL>}ZMW^k#B%4}{+ofuqc|q#2D${NE!H>U$2M6;<(~Jzo?6I687V5(3X-3A?+(~r3TCZV0x_pOt8*{qK(6hP2<rX3V3f#U@XZIlp=7O=`!?Le&Xi)5^Ew~bKoxiui790pl*kfZ-<1t%SL(6qEH+@$%KhhrSLH$+%_Xv=fwkY7COEMp*EMZE^(;%E5yC;h2{1+%#zlUKgDeQ1G4~~!`)huoiW8nbz1s>Q|34J1^U@gO!ki@3dT<hQVFF5vw~MZl)Si>PxBcGgAcly@CZS0YRCY;A&-QY?3Zvfmb>{*Zv>Oh)8UGm<S}cKWFJMz<4{{@(#~#o9lq-U!)Lob$REA5594OIVbE`C$p3fzZT;*EV0{N99aIba@cuBo^Jiy$Butg+l#^kVmq+Ew}SvAzT)&NOTNmCkX2VzGbx@GhK%#^hmBzx*#67nI@7oaC1Tr`Y3^T8dX1kW*7{Lt3e0Q3esrQG$+N+n|FQWebsdP<_S%3#i!jG1*q#xvNBf<+o0IdQUc1o+LC6CF%F-5)Hs9FQ8SO>Ri{+Ct*npqdD2gP<hBDQGk=sadtiqg!v6j<B&rKsf9ay2oFu@|!yCQg;K{eb2C6D~;-U{+-J_W<<fh7h?dOPn;mKND`$0k}XqPvkY~xZ$m(cwxXP-@PFj?koEITPK#ysyNELHz+C{V=~=J_P+*R*S;}xl{r|(g)hqOCBuq9G_ppSSCB5~Hq&4VDHOX7f3=f|{JgFlvcI}l5vM7I`cH&{{1cf)=Cs!#<66&xgiiC9N6DoDM@f3a<BP}&Eq^aF^YO*YS+dd`U1N&GTJ;MD*7@n#p9tWWZfc*`=3gf^7VbM`#1DmPuM!84+z1Va3%Fo7cE2O#S#!I8mB6B^^bp80ksuOZjEJnXRl6Tn=mC^wo$KRz2z47}ZKWc_JC;5?oww*<GOH}6sgLgE)m$$;xM!bs7Jsy@XlZggMqK|^~=<EbtipYJ3Fm53LHHZ7*oS>Y#V<||mR8H#I=jdkHSo!1!+<+uf@RcQaI?7(`EGBDZncIbQaUlT8l(xA&obmd@b|baKML9o7a+~$5eBN@pK12OzP*DTB$eBONW7>-_ZtU&!BnL@>=}wM=n;zjXIF9Kro4gvr@Covkhurlh2h@ozd&uA+X>4*uj0GdSun59m0y1~e=m+U}_7y)u_;Zm|s}N5N>~t_{JyYDNeE!vEB%IcTELBO_{!h@t7qk}{UZRi)U9<n0?fxir01wTEQb#rjxK&TwG>S6zq+d<K<(Pt(#H(s>zY)jXSM&nZDz3Y%GC7o;I31*FpqvMeo}3n=2I$FAeG%Q0q^+#(G38^e;kCo@RXmxY<Qc_p`I+&IX>MmqhV#brC97PsPpc6t4@<RG?q#tP^8A$p5wozJYGv!OMXS*B@vp5PZsqGPiXKB26$H~vOIbvQbP;Zk%=&SBxE8RUjlF$DGE_Nx<|gOxkZ;qSfMc+;gSn9JCwPs-_Ojl`jH@`uGBKyY+&Yb_nr~`jD9lGZZVi4c^Nx+(Urq@mAu_n=jIfl%MoODc;V}@_Yj%}A*n{*}dJ1_KjtN@qiE=KUwE!b~(z0&&a;NzRwMhXMy`~DYU0Z_8J2;<9USU>ddO5vVq4_^tPQH%?#X8w|fON!JRh8d}Aj8Ub`66lz{)5fHlX!Sht3Po2&r2rMb}M)n0zFHtk1BX5^Y&--3v0fIi}Nm^^xQ5kFhrUxdIXsbj>k>osC2UN1zeFv4KH~(!}uGHZG;>x6b{UkToX7-L8o2V5pv!Pn~+AX*&5&VC>BO$;o;8UIpD^(WTX)TVP$PWy549dS+5LE=D&|C4QbJ8E~y@eltUXIuY}<;HXsofpHsT0P(Z6h1|qE-)E{R$zh;b<LrjoXReNSgS6=Wwid#FQsv!6#!71#15nnZy-KVFLK%d=UdD+k9bf7k?xGw;liQ59PHxlbVs<H$mIy|<s9xQHCiz}-TpjMFK`Td|8i8W1@pAO=w0-)IQwHk`9Ac(5j!{p~83~jn61pik2E?H^Ke-2n1&C$1w7EOsD`@|GY%SH3UL~q^trxv+V6fX2!MyNx@V^Ku|$+mpi%2Up8Ee`t1-_$w$qGB2rk@zvi7-EKH!$I%SvBs`qv@zAtC>#qnlZzJDX|@=T-JNQSAa@TV=wQ5H+`->nE1`qha%05wCoW1D6qmz0W>GxEdl21?f}+h6JZe@vE+s8+V{mZo7$_^m)IHAqvXzmgqy~?5MyK#&dh?CmWPi^~L4#xO8yEr*nZPVPyxNcIY?er-D8-`i*gZjgB|Lc|={A0+xhbDK`<*cvzVC%r9vxG?!{V1<m$wsz2}LHG*5V-Uns`1nLqrZp$D{S0Xhwtfb{OL`le#0g1A?*cjcxLiAd!M9-{eTFt4gcqn7~hC`rAtOLi~I>;TLfqKu@zFHA_zVEdlzA+?mw!AE0Wf7#2XO<f-W`@o6jr@B=t8l=#3gDf{gsnHI1BXyP|~ZD7$+h97BpR8q7h(7o%!W}i2{q2Fs~A)wiau;kbN(XKIntj2W^)EZJgMH%Tv31uCg1Z1L7THR9_u~&w%ukUc1{QXS@Z}8;t4++5gjwC}L{iXzgF1U0NRL-f+!SIGx`+>_0`9M}^UUCbVELO+CQaWAD4*NmeY2+dB(BK745|8`_KE%*ZD}xAKwi&QKa7*jMN{VCwS{J*V_uq!MnA^P-$$!w=7!0BW5vHsa0-#$V{>qNM3X|_hx%gartw1(pOxoyf-E6WbccA(T+{vl*(nW~5+A0R!2kCUHb)6ysA+@3^JF@L)QP8&qHZzmDyk)ghV?;?%jfOQw{)S+=sQb&Mm&?0h+%(a}jj`g<NvF{^7uWq=-(wVcSW&Yq-mm5Fr4Dj<{L$$%b-`gsdaUgfCsQLnl!cJPbl9@tuqN6Clc{+Mn+`w>**_J|46sm4gXShe$u6Wtvr2H(`chGk*X#c?m_FHk#FV>+C1V+}&XV^p@W8Q`w-7=X%y=JxaQ&2o7d3iN`#-(+y$lN*%b~zCnQ=_MkO^+>8=7zFj*eYzHzj1~LBo=ub;~-dIKGdc&2_X=Aka}i;;9Tsn2^=4<7d#xmj~hJ(4en2ykpikm%z`JUesg5WGF~Zh1znaGs=NQAvmbM$8zF#k!;ifFE4dqt0AT&%J}+-1ePAip?W-1HivKjZZ~17mh-~oS-iD@Jqb>m-aNJ|OWl83@lxP7VI(0WYqks!^iXKTGDnoy+}Z$40SJZH<=0{j5BZyAGgk(issIA4qd4aGFL4ZCyE6@P>gc^ny2K?(053#Q?&D|xx;UmB(BkHu)g?;`5h7Sjzz4bOY(#EAh~!vRTDR`0jH(u~A-V`*%<qz?g|lEr4D-UK9}ex&8+1xni}>iRCLX9isxiIFaGOJH`Gdva(kQaX1<$M^Rnx8SpCP>V*=tY)%9De=IZAH!cGo0&(58{900mC;2;!s3xdiG4zKivute}>_0S2usUNJW;FL9jqc+F-kN@Du0MMi14s0c7Tkf(6EXuFu35;uA?ocH;rB`=eRV?hqs&)vput~93B@1%bcQh`iTLbx+8=`ydMRi}Zre(r<v8^D%DB&Al~lSCj0H6fN~Io+b6vEv%h$+J)jEm=n|KCs_r&3U2bYHH|{LQoe#u3@ViKyKnq@&a49)yrx+;Lm7dEn{Wt&BQmvl}m>vU}CaKt;HhMW5Q_mz8jp}pp}ze^Rcuw|L_M5EgJvBJU}Ssfi$J`LYJ-77-FdR0f{Ciso~+Tr%K1oI&W<|JfcWk6KC8KFK8!x%{T6+N2u6m@+{Ju!)YP%kJJ|5YV5oVbAvxebZ;8Q!hhXVuTdI_fe=nD9gNyQ3B~xU!9^T6N8t?Q1ARR*>$T14LlRhP>LqY#JdH*^#r1%K{=IJP`f0DBP8902XR1#Cw1_gD7z7OElzgIcdG~%3EcRTFAD8TQske|IXzryo1sh(u98EzYd`_L(ppiJBIWw{S2oJ_7P({qEDJl`hEBX!kyx;wS9u<EsAt`6I_*Rz>hpSq$OK2~}N{7g3vIUFP<&tA(3nq}c1SoE?#!>bXx`#&z`&MqKc&?mIr2S-*#n=iABMFBRXkI1Z0y$JE!@t*F94fiQ!(t%1dQZjl0t|-(SGS9b3a16fhe&Kh%I@P4GU3A?lIhF6$ZNp<+Vmp;X7PylixV6p`g|WFo{lHb>VxQXhVAGPV?4qm=%X%4=cJNSjyqFYV{tBk32HyO4~y6Sv`vUdQ=v2KUaD6nvq`;~77wd|V?>Vr-aR`j`mVN3r_5mtU}OBTyMV;im>6yu0h8DG+pA8-*woz;sypv8lGD;fIL|4{Nfv6|uC$Z;E{<|}jii~pHnYTLNagPDw93vTE9j)!o?Jgia3x(r{Hfyg$nXmYS>f}j-chM}9>1}}TqBArL3+U!0+g=)#(CjimNOSx+e5^D&L;=MO@pL412hDgk(`;cPMx;g@d;_hC{dMEj%U#V!nTS%Z)V0CyarD2#k1clUqJ0VMB|tQQt`~mgqk!K4FSY6-xnZu<7}v}Qc=&77QpAQcFPR7tmU~-PY3!rM*azir6zh}<(Y)131eQ^JzC-2Y(v?(D?hV-yH=mg^L3Qa=5j@xSEx(691qp=yEm8~oDpO95HugD&)ukDN>5Fbw%pfUSn(5bnpL0^06eah3@A(sE$wL{(E}v?fQ36TgxY1yr`<Oq25i&|71LUEXoUa2>C<g4>(mK3Js!=C92(+|j5+I!`;-};tLA5tSWsuw$d3Ow&ro{6iLbAklia_4?udMGU)H9Qf474o?LQEzEND=iC${RN^esQ)AQT<-C)1r3?v+Y1TlN9x2h}c?aqq?$5mYrE^?KF!v4B@C@OpR<$kV~orTev{qzA6km~fPJM}|Yuoiu--$(8+}frzS!mDTb&6&6EXaoKq+zo2R+2e*SUauoI+bNI!ohPW`x*-47Rl}}BHyf>&+;@HX*@1b6KUsPf|cLIF)TBbU?)cbUk2q(wj|ApUTp^xN~>xW_?{jdv)K&B9fM^3J5iOPTD@a?X@EB(mCRFlhDI7L4`^bUwpi1>3%I<T@68$9I&^a{S|wL{_t0Ta;%AXcwPjJ`DBdcyD}HYHr(x#@?KuPMH)oyF<@5fGS#y%Ok<ArmzpiUx^S8=@o6hNcT*8dFdlY;mX70%i}N%qFO3rTAZpw<gk((x3$9t`P`=Jy?)hv>+~-`SakKN<xq!U`2)NEoiV+EF4gzODEsEKNu3d4m8PIG7RX(K`BiWESxsRH{0%kO2?u(e6ap6R<m}+B<U>)6&?#x--IWrAe@Ug@R-T<ku<a819`1~l4fjvwbj`D81O|$00U+dlZ0LtLbV1DBmO7;|4;nLn;6p1ptuprt(#jIFA4%u;^a}c6S6Db5N8y32-(w4XLmI5lzCB-QwfhL5$|zha_c+1C~b>)SVMIc=Rm}d$)GLg2?t`*0w3}z0iCVQ&DY^JFY*49;4Q9lJ3u&}a80Gcg+IW}dTU!9^G|6Wr^r%iHP6qEQVt@4f-8Ee8T*HTlkgPN9y%t30api#vBElKJ@drW&S^S-Z|V;&2!?c`KgMZ{QX0aw$Mht+v?;e<<CF%z4rrv1ub?c{aYEDS+dV9Nqb8Pzla#BR8LY(^#Rp86EiKXpRHuVVaOZ9HVk6{-PtbQo!qA=wm`6Wx3ne`%BQm~*-OAWkV9R)v;F?iAs(&!D;002eIUHsh#%RE@16izt9SwE%>n{G7$W1K@0C?zrtNQ_Iw~D2TWko5|D1wO;N81+{%Zsxr)PhsEe0^W|Ifj!w2!%-@S>wtwcxzc%a86X&c~i{r@y8}$cx;C{Z(X|-YAhHf&5}l_<dPCtsDC*nbd;E*<VVANFL&k-se>zxS%PM3E4Si)XcTEXORtTIl|3(a5)(-AGSsWq-~JQhGG*l?U<q{_2r1Hs<y8mInD(RN@dE;gL_oI*B*e|Tu0R<bD3;lTp+5X_u}WuKXS?5{EuFqgLNy9emqR`jH-a)1COWmGAYMcdUZ5*&ik`^JwtiA7O@-~k;gbLnOr**C_Xps=w$RS|fg<PvAHMt>=MkoPU``hs__N~w19k+gRabmP{x|zn#AMXBjn)r>V(B?H+X5%EV^B~IsCzRhwSpLfJtKAHzd|;r1c-fZT=Nd%tG^)=``}W##4?@g9RfOF8X7%x);J-%7!VK(!j{3!SR<M;?->1vClmCTy?^Qn51NR_R`9@%{hW0nqF<nx1aTe`Yv^4J7aj%Y@dDU#+SJ__IphW%0ELynJ}Zp598ig}rfm(J`5xn)pk+<=KrDL2)Q?|!n1AmYE#ZrbMW2RO))H6@DUw|I%2>!b@Qo{+d;~x2J^Axv0I6_TiHl=u&o^%B95Y)eYwOPSD|H&MCv^bZ!yb%<*Ulb>?GpOxbm0a~6p<Zm<D9{xQl(I2k4Ji^KgT?G(j!3T<=4i)0I0-S@FwE{4Y|Ot!du5V?xQVx`%P!$O@>=t4rIHc9EVRRBd^4aYKJvS(0LKG@fSC?R7=QJ{%TI|8|(#_jOzn!?P>WrKz=2N;78A{#kL@1-^1-flJwSLgR_4z<g4v`DwwbZIdObVg0HaSGxCvPXCoBHW*^;Ur$M#;wa7=ot`C$+)c=Hu2O!Hyvn!92$B?cG_g3@9(mL(-S(Fe8W*D1)=f7(SV6hDQE{oh02j)(!w*FMjSe=0xR?lMi0Qd2SZ-=8_5nt{cH5u)IP)y=N1>=sF!MqY{XOFT4-$U?7|8pE*_^h>n;*hVRm*XAlR3)1~iTu~XjmN-VpOKF#!TdtvFi~{GVAymtpwGvtk=v(>(@=Eyg^+(=Js`xwfkU#33(OITveDDwA);k?$Duf99i(lm*P$(=H!lZ3ybm6g7!uYIi;&*n*N4cK7@Y&&`1GR{USJRh8;YG!TaEmax$r8PNwq;kwYG#}#$Y9x0~X)>%54b1nz%ryi4G}fY?&w%YEDacQCan~O0`IX{3pVL7(2NOKBXpmVv_U~TlwwoIBy>#FK|6RWd@}XAO;XqeR-uOSF*VwvgXiV&=u&^tY*_{`z~<(Cins+9M1K;E0K>$%VD9k7)~3=ROwE$^(3~gT~MGSx0mGncropKWW|}y9kn_bEO?)pfwGSefW-u@vJ59tsGj!hMAVN!%WzEJ=-=gNMtnXj6@bM(2#4lJID0zFQZHtH*oKC9%FS6#Zg8GUM1^C>B-o*>ln}Ksv81vR`;o7PqLM=zory-;TglvkA*?Y^bMcNKhGZ1@4<ix%@=&9XUor$b%&vr!K%z=aJfQywCM1Im2&q(?-5TI#oC}Jo<SW*LzwP$iG?II6<lvL)-J{CqreHbFcwMZ|jZidUO((|T%F*YUJS)H|IP)~`)|_m#G8Lh+qzG+41QEi$fMFS-vvC{hV*&EdB`lS4PBi`q-)SXqWWMp>{Eae+ltq-MffaBAxcieBV0lasdBDrZ6j`Xa2#?2s2k-;!U>qBZGe)41+lwF_;nZ$|B-t5x2)Q(IT*gR91ax!(LNV>tD$-Sd1%Fh_B}f&=swaZ6<koagWT(uBBN7VH10T@jfZ8uvO!G7}eQnfGvi!j2ZoiJ2DmA9xHf>7a%cMD270tA9c#?W~L&ldkDr&Nd3BgMMKo3&T5FeLC7BKEqIZb~ZOvs}^hy@h(@F^LXG~qU%;c5)12R?9vK8*BXErOMFY(h!f`=$7!Pl<O3!&0&rLq(+S)@_u2*5~&&+)ErJ$gB{H55#{P`%8CDQhem^vi8JPoLjgCXr-7;w4@aJxOWZU2bLfoFWCuEp|gRw-lb^3C!~~1W@}+m?qYs5*}E);7a6G~ilE+%Po3~Uvq~N(GVP=yY#LiG#!joeZ1yoc0`8*f;k776F`Chr`MtYot$*c)6L}eGG^GnL0B{3yE~4xAr!fB(Zm6po@V=w#)iNcbLw_QAHYZ{-VsXy1i9vyC8Ng~KS2<@|DjOJ4H|7!ag9DXbn|{j}+*?l}Dp?auyjHiC(Ry!S%RCYmyHzIZiw7hXhBfc37uhQS9&KeJM2-X_MK#@~oJ$Eu6<$9411UmjZW8JsS2J!0tfi19eV=bW5edM)M}~Q-)*v)U3}hI__oQNmxk5y|77^7J=Y(E#Qw}Z;F6F@O<%I%C(Y5DsZi&sV0*Db<^CIKrdYCv1h-&S+WIbPj?EN@MeLyiQ&~+>o!5rNZ*3^q$Fvq}|5f0=%0rs$>H1HaA%)s6m8&Q?!Z-cioaUY~40je#}irO9FnSyGC*d7Xhb8ji7lrkx`H~nmoiEPCAXqf<&0F40dyYi++|7McJX?VD>dNu(ppf5jD>SI%Tf^nwr#+vy&$53=D);8Y2UPv|;o`*v{o$`%#VSQca#<BW4Kea!Jj*3VRn`EMTD77>hUs=*nZYNXvvYHsq&ttTv84h21P~>F&<lXG~oY{C~l1MU}PNTVs3uV4k?xSjKiisj|^_JKMzph;ABR`i=CkvgN_Vqo5Gu}KEqX`Jq>y2zdTdhG#TR-?WnO7c{V_a+96}<j?&r&?BZ&s=B#eUK;eNvsl-M$W5v1eWiR>z=!tl*%+!epRDfHGTO;cAH(6|G-|DfhWe7H<4>Um2F)o%Sn<L*qD3z1i}k=)(C>41~W%>xX@CE4f{Wvjh{AG|K=_d5EtNZq)g0rZidZxp~JT+_l(_ypFyf4_oi3&O5}~UXofHdFz<#u3xpq8D|yC{lE29HQ27WJpD<r|K;gyrnOpL&ohvJzAv@3(g<IWq@>rBwRT$Vi=?S$8}83Cy`<T@I;%WhATWC0g(-*XT24`jv(>+|NnJZb>jg2U`_>MQp?xHhzrV&)+MJido1>r@{bR=G>&wGq3S~5PKXkes-y1L32+4e{QaVJ82n|;V!@>hhK@4%1xOAkovNo?WZU%xuYb7vH(GpQwFa=uiwW7!7R}%02f@{udJyTzW{OgAY1OtP^#D@oXt1AEh{eH))Z~K?JNJ|ub<l+OvbOmW9D4_J_jX<Dsb>IZ*C!z$vq;^tlEhHK&wPH!B&O65bE!urwzm_(=DW;FV&u@|St{#s%sHB@_HG%?jAP7J(AQqH~CZh>uix|bt2jl<?6^fMvhNu}!H4qsF3<wYa2ml}f1OUE*sX;=)X%OXgt5`Q1!h}7dRp5`4Tx0>m$#-n@zT#pekr3l4i)%P~<%V+9#C$hT`T7z1JG&F*aa4YOpUce`C!w0a#udCq|MMsgS?PEChEUjGn`kW;Dnyb5{!Vv(8U0(k@Cg)zzafH0oVooCmXOWIys2<tz&tJ9d<xtf;|757N$z9#>b4dj3@*u4c5DaENH^WgYkAv0$`!W<P9MVAA)cT;9Jhg`7Nv_cQWNC}b*5!Jg-Q@NBOu+FL&!kqtvaOzyj|68tQl6=j@Se~-NAvK@@6;kRwC8coi;T^5H}qrP)*x>A=)%Yo6tX4Vua8~{A$w@<9oImjs+QPq{`j~ohMOM8axpB(^D*DSRt#Rnj>himNer<?WX4g+wYp`K=1A5Y`M0-8kh}bFn+Uqm9fbkr>j(|TCIIr>a7oX&Zkr9$Z4*z0_YcDNVR7gIWECgHt{5jMXb4OZ$Wbxk`{y4Tmg`_<e4V6#q$73TYFWjU<Qee;I$y)v>Ty13N#oqhC`n;4ucU+B_9(MGO%R`o9mte^%OJ4iA2k}(2wRNt=$5=P$Um2S43@Pp}|Jm4eWM9cpkHCyC6b#yTvkrjU8qnrn+dW7?xDeq>2?vG>RD30D&s3c>WU>U`k1yU140nJ3*qf<gDCi-ETI1I44_M=)U)Nf@zVS`5NErPqXLngB|=UCBB47fX|iZDRAmr8=Q%n9t7)12y@`|e2~2gdm-poq;OaNP@pSiJ)8zt2SeRXYR|`XoD4mh8L8ep#H$r;&5UJiAi|p>Tyg@TC>P}LOqphZSo?R{P6|bGR3Oqx&52wZLN_%HUT+?*i9MOX8rFp<w857O#R`0M+!_nbnL*<7;Jf~?Sza<-C@a<h$N@_>-*~djg0v1U2;6dy1>+1aX4E;C>VdTw(o+dz(;>ejTP?ORBN_7(!D0EG>n3h^iZWv+sViG<&&XKtN~=}N^lV~Ok!y#s(|CaME^2~J6FfCA4x4dB%zH=&VoVJ!1arJ@{~`4kEFc^rMXHHQVOS|Z#Z<s)e6eWWSuDiLY_fQ=J_JJa^fm879)q(LR(G+q#H<^n5~L&fRyj6Az={>q7a|RrNti}y(b3TMJshff<zIYS6dgw8<E9+gX;+}C0!A<iq3zWT$~sZ9SD{2g*)<TYaPpVHw{<E+d@NJpx`sRt5rmuyxa}g|X|5e30G$msZBZ$3w$83?H;+(Z*=y(;qooUC;TSw>h!ZcrZNsT1S^8XzEF8%r3m_~c%Wq4uiKI?YkU=txjGq~0!(qNc+Lbzu8B;zTyIXruov7d33l$@zGth@qyv>ZhC+91Etlt3$F};4)#I_OX&l^jg<+ADZX1q7AwlC3~o`A!2a+T4O@Hks<aMH%;sXHlX5kC8<a)R$Cx8K!~N^;ZvIHn&^;w+pB<ke32ecYCOSH+_pgChhZBztfY_cSn$9%|H@4i>7<-kJDAe77Cdbe~UBFs&&!8ujm+-vyk6EmHKPP;5QWprWt|O!;CI#XaXtnbVIn{rRlUDkZ{-R|9elzQbg8iq3J}T`h5L<h|MN3vcWS&7j=Tw_e_#E&s)dxQ_W>Nl{ayifXZr^!$=wN6i1~@vCUe{mVg>d-mjIx0ohiJ5xQmy>czB_wN`aC{Qv|2(`Ijp)EZ&Hi?)G%ng%dDt5nYX-p($gh1Y5dJk(blEk10PQXSW0*l^6(6(*csk(GLz8i-F2pt+0mDR7&3y(vdT7z_Kq|geSJNAzZ1O26%zJ$Wp!Q!VLFAxhqWaNdkcZrS6ay;1V3^Mmw+di%knxHU_dE}T<OT78r5*ss(n}DZ|izyH44eWKoA%y0e@2+^PgLZMnlh$$TKf|?7yKs5TVqJ`nk;H?Dao|DUZy`K|FsF|c$>%Y1Bl24U-*n-qdOvp^JP4Pw(-Pdw8r=|S9q5!enRrm(XMZnNOwKMKPzm2;&TX1g8GKyPo$D-kJcSGKypIXh<AIilx_qNdrPMa1bC6v7)3mYE1HG7897_x|fNxjM12r&ldL&kV-^dtk+R2W7UqEd9$a0EHQN;mLXshpSPYn5aiX0$(*-g`k-`g@!FD^1Wa-axfA-XYaAdm)a{?-C@!>s<=kEud~_()DsHN`o7uPevn(xOS3$0yqP3NcP?Fp&tyD;b~tx3sLWsO2t7V?rK^9?zYwuu5Q4;<p$igyxK<8erFX%BX$N+t@;%BrC(6E*1kQe6y+go#DDnd(GgCx+lR}LJxMC$LIUnL}^vOO8T&rsMY9D`vhm3WDB$@hZ3Y~meokvwahJrEP6Kr3kc3bl`P~0u$S0~xqw_L<`p$O?iT8^5|n}Kr40sK%h*k-a;51Q3Yr2zGG!dOwx%CC*Qz7(h?B51^UD~#+z?7F07<ph(FrA0FKheMInx`*AC_a$uPJfzWVpeen^~_@tLM}QnHli)%6e*MWVD*Rh|up#5S!zk)r}^iT0sY%?OrX&VA@B!r7!JWymFqs)mOPj&|c6)=1bVx0KtzC{?&577EUsL;cJaNkk`dN+`3p#&q&wvmcdGH473Hfx%PV289s0MasvnOCFu&CD~}3}(6u5vI_gJ<l_m!(K)9)St71aR(q??DaAlc^(lM?gvCBWEo`#<+9cs@1Xb(z49G8(qO9%afLjSzfBB<)*OD=XuzTJs8scPV9aRZ;51hQFHv0Oi!n*I@r4Ri&DKDO`tVO=QFfH|3o+$@Xd%)l4}|6ZP_b%3+2ts)>vm__)~j-%EX>N=sJzdQ`u%Oonh_?{6zm`HX3nepJ+0%oNsaoumm(-jg=q(R{+>|N}~)q-?85GKMpiE6RVBA-9FCeV3D;jBJ=cyRH-hD^xy5Eoj9Fulwq4cB3SZYWJlX<2REQBZRapdt#E^_iJWLSLGYhe~qEIqnX_3SUD_#BNJnRT<&5n<BGHY+xMw^xB#bD+&dy+aLcUt~6xOPhzAyvfVoTf$%Q162|n^7{DsFn+USwjK6s+${oHS(R^~BCiub5-o>bU6jk@+D^G>d22?@GSix7@P!<Tn90Tfx?qg}|w4u86j+JAfN`NS{ZaK0fC`OXf`ZUM?(eQuK=_FP7g6aVPny@$KRaipwz>5b;<)2=`FZ#;J5_ZHVBj&Hwfs*#M+Gkw)WQM3fE|hSyctQ!ymxZjk$D#x=drh86lcy*|Fl81E$SE!@OJ?sOv36sIhd}LYnDQi?7^vaRUR<M#0thSr8G?>T9}_)_Q^R3x^H_?BEwB3>fh(VmX<Zixh5xqlt8*3EL-<KmM^mZx*yvU7ig=-y#*hNbh5wYIWw`YE4q?9Qd_W+}S+aWoi%i;yrsJcEO;<T+9Z!ZSjW>cK@U?{5Lg%AyE@5=Zl@WjdOyiV_popo0MtYDr<xH6Vgji2rS_e?nqF2qspc|M$7~zXvni-|xT)MVAyM}lZgTY(mFSVrvvSa;Rjv%5v7ivBd)KzC2=mIurp)gWWUg0a?b4Q?Xa$j!^v`B_~ynL0|f4&Rn+kt$iVj__JTilj~`ATP-Uvzn$u02q>k8^|Fn26&=BPGVS$}mAsV>dU}3I9Kvp)H|_qi$XsgqaDjVamjEhvmqHdv#dK_Md4H?5w40>{~>Vyu?NM0I5zTXZrGIv8#6C0*AfUQhz5ny<sxuNoSJ|8Pgz-p6Z7geSWM}CpAM_Y~K$6P%@8rUg6UJ&9X2$0(X`)CqGVd^Ws(jK~g$a95W=rw^K!SnDFPboY*4_Caxjjg+>^N_1??ojrR|#=TSRhRg!qP62#WHh_VqCTaB}N7v3J^nRBy-Qy&D8ET?%Onl>TKpjD!LFpZs@K(KPnhtwVO1Xl(Oh<=%pF&^2vrzLr<p~+=dpw5_P*CbW=AHDT_G~RX?=1-hF#N9|;O*(cz8GF2-!cYE2qK9vB3RLj(gc%zZw(k#TA#1z`9A_U1ip&y4pj)$XxS3}dJ5?nKZiFQ*m}^IhS#J~yh~OeMiUKE4HsR8~UnG7|FY_ch96}i_%|{v%38M?HV+HSW!6tC9Vm<mOfwh6@Za$GqTCRQK%1c`eZVJOh*=UMwVg(YQ|0T`2z=b|uok>qr#s`+vGA)972VXv#8O)ruV@A3^M7m_$gr)oZ8iAEf#Ru=UCv17&bG`Uj;#LLU8SxcSiwIVoyGyz^NHOOSBX!>3Rjj)8vI<5uex5;^wLN>tg&82?X)a4fw%5H={snG46GPJfEoLRJ*pEux?uSOrVou*pBCr>5ir-d&?)j<e4AS<U`&SV2hOmwN+qU;hkxIA8>9j1b>0(WQ3<UgA*WXGz^99WVZkh4)xgGLQOof^^loD=L)$d_0^xVRt18UjNE>Pu&&%JgG*C5D5=Y5)o_<cf4B$97C>e{>VOE>NTCINmC&@N&P_WJoJB7On{HuCuqUWmGoMOY=v@M{I&e4@%e==n^wYX+T1-do|QPnywDeG4tzj}T`X7Y`#jD+K(s3K^BI)7m4zv^3t9v-mA%5Rfcbe&D=rUCSy7^6W4ZvLkX089ld50Kd(U+|h)!>tQTzLdI;=Pmi9RP<M`IcPY&+%%z0a$3GV27@oiUcSM*#_`7|RCt5n*Ai$+4ozdsj;g-9jPNdKJ2Hpk~$UI%9%tgK<*!FUSnvBJgS!E;z7YqcQ9h9d!BZ>7jvL-x+*f72W-}F`-SFDVE%{gp4I?@q;&al_?8{}pz&H$&=Qiz6o83Vo&wTWfU7WMTH*O%G>f`L%b0z5+#V#D`<qMf>K)+Zp$H~JUuFoJEUyH5@*{gHg&T(+&+OQ_NwKTIAu%;IOa#K_^Wi~E1&kj{KWEI`Ym1r$aIK%6y-R%)NYz|aP8!940Yz3{V=PIhBJk`(IM@%6GfIN<+;B_~hJNdgysE08TZ_M~jKsU;?KWM_zIgs^hA)cr1g)oxRNFJWlWMRzz5e421b->sY%qH@?w<nLK&`7i!+V@7{4Q%378;@n15%z>=nbq#R0R`q0Jq~Qg76NKz!s=2w??SqD64z9cKuciqmK}EP5B`if-{P1w>Y|shAh?s07AMdDK{^MS~doW{HI`Kx>ZfdA)*A%OEbNJ?O6gg*jxCTyxNKH9{L#R%w9gKgp!t|rlE-ZfH;;FP9g$$7QBx02-vp~UYn0wMZ0O<$Ko0;OzxAEwWn5mn!7JgD)W2}ux>+UAyZh#?8F;XupOo9qGM)v+mQ&<K0G%jFcO<n7>o{(5Slv~gFG>>ZRRQFs-{LxPsXLi$q%PF*z1PWsD?4tybeDqEhyS)Axr3}<$S?uw9amY*<eB>+As%VsxJ}>q3Ww_BCq~z$2k}nTWm1w)8B(^upC(42jXyHnnk<6oNz6Tqw3;1z)RLgyI$DqoI%)GU^a2%;Yz-0U?Y<~>bf}2E0ba$|@SW~>)xzMegePLA7y4a5%gHTEU@KfPzBH8vdr*Y>}7-8Dp>|Rdz>XFa5dAX<r_k;qXWVyo&AHU{g+oC0A(^M8+OL%hFXRmdRIETkk0c1<X-jLKZwn19{tadCDROM4i*tHMR0d#*6&MG0cw#%a{7b9J*i}h7`5>Y8q?x#ZS=vg{eo_^3gY@1Z2;!0+#w1HelY)#AI0j3qren=*Zw(m5_)D&7X7kl=jZYDumvy%OgE`evK-RzcBS;nkTxO@Ai6b^~eLUTasSI~ii4^75e&0~P58#ot~5i2ZIgkEaEa#jx<*--yRO@qazV77Y=G{Zv9S;-tVvp7QJ@2hgcaOkyq8hRM1r&Xbf=)VBPh}5F<hTyt8=)vQuQVq621yxCgh-jmZxwxc#FbyN-Nt`T@o7TDoK+18f)e&n1P#|K60c*c-&0b-9;Z)hRFc-|%oR$A%^n)B(K-;C3Vb^=djTFhJR&=o-8p(=#k{ZiNdL{dBY|4S5m)~PE6uV4lm)CX7j3`9x6@2@a?-b*3<}kz%I+@g0-?6Gc&HMp@`^qQV6_LnFHm$>?npd|ho&!~SKgAFgeK>L3MpZ`30h*{P!&JNi@5%l}TspC$ZOz&Yqml?M|8nKF$mzwjiHRBgyVlKrekLif{^ysbs*qUZ%WTA5QtE*`)O3bDRZ(U})#JUA#K3ckX}%7jYe8&O7n92+57tW}o_iaO19sLzqJuGogED!?@CHcPoMd)4<5k&$Aj%@bcBX?7P-6X_sf;fyDfHF=TjMpfAeipDB}zqHHye4yQgN-F$+Z;-IWno6vhXS*zVzv192x7u8DU4+TI}m#a8Nn%gQ^}|qRl1wpvTwL^G{cUjFj%WW{AbX7(gSkhiUB<2I4H+1*QH_ZUvE{GzNx9Vcz6ksn2w^H<=07?(TnOh+m<dQ?nb6UrI4T8T1)+Qth|t_qU_%PH;xmQHwjF?<%zmIjZrwv-Fi_m8GkV2-o6bh?5=V4Tgkz)8v`f;0iz6Br)o4-Vor&s$UcSpA$Sn!A8mXjl(5L3lz1}!({gF@2Cffg>L*{!igtm04v-2{YwOueKF;2@Ahkn(G*h-5~*>Xn$Wi!&~Q#-ocNjBe#=D%z2l{p%fFA<hC7n-<->p&%HL{?6uqsQiYUGI>TIb*m`bdte-2@vE?Qp^0v1M}Ntmg~A9D=_OmYxHTtiB44!{zE4J?-&z`}~zx^Zp^pzn&|bf-~1{1|T;Ljb6$jh1cB`=OUN;hmEUg;BfAe<(o6yp<cAWLtiP0t1*CHo$gU=*zh{x;_}mqgN^`<i?Cgm<kJ;Zc9*x;8ap)p!U8kugI3Iq(!NtcFP3oZHZ<s4Cd6#D86qVRlGLvGAF94jI5vyX|U(b!D|1j&|}gNK~6Q+M0}InwciV6+akZl$tp=D7-FA4ewlL29hf3<1l?Wz^EH$9fak7jBgTQJzv$GSp;Ay?Z$@*{DPMbJ85U-k;|`~SN%Mx>lA|CviIv+)bAL_i^jU`TW;AF{LsT~(YGZvhH34l-XDWgN{QaoxLroLfGpABSas&e{Xcl$u2R`xAH1=n*`a*n61qmfNXyQ7DRtQx|zK<@<^bRru+5Uwn`$XtM$^cb6{qEM&GP9}RP3k{q6=XqVY_!I2H`GFknwggvXA6^TvZt2R$jdOV`W?)23dyr$-duR{%e=&-#b`kvwy8Uo>F_s2TMIn;n~Qh4-QH$hG-^jM2MVYMbh@T|*d#7sh1KSjsIv$=ERcJlak>#(HWB=^)07lKdP66|;qt3sFho=+1|^nf6;9ufVLF#-6id{EH;GZp?t*bQ&G?Y>_}|c^$RkOV#UJ!~&?LD~NMO%0+$2o^09NGc)rcw})8(l@VYGkfeM{V=-)Z&g!yV{u$s1<8Q9k4*^YOZL3~;5#UbQrH;V|AYU)Gc*#=kCQk5LabA3q=!kd#!n>$+gqy6QE&r8f*!db#-d3Vtm*4%Ivp?Zrt)=Ikf_7p*+qD9M5o9PB}%3P3ZR>Ndj=-6Y|ISJFmYzJRZwq$9HbVC&TuH%tNupo4Xvus|!)=i0Sx5)PdCCSUk?vzVZ5?q4TaHGN!zxR4^qBfls8r8Gz<4jQFzQ4l+%0_BCB91{bJ!I|8WMKfK3cp>?|edkrzi6ly>JfJ6K4Q|1jO&L<^CEmvB$RTy6@Nxs55JQq4UmMfJ8axV{7T7$nr5zY5+(c+_?{BaN38V5)a?%WC-bsu-s5HTHbLjhrF2N~<&Q?@h$I-6JxZ=lmJ?1Vj8#7~P+o>VLoHEXjfQblJdld-elPN(UVVruf1<BEpwPQ36jjS1^^?P-rp1N>;Dd+dSWWfwd<M)TV<5gjo#HG7UFvisbEH4@=iYC>JzGgsQk>pLU7;+O)<jHChwoZ@RJ@^3WW!L%rPjsK5o}o;??qt2tIB44Dt*?$H^<-g;7RBuOFRqo63cKBHS<5ir_vv*=Y>Mkj0**0j@4_5;T&>KbC>gRP=<`wn5l&1CIz})p!wy#t)$^3HUbqU3NFX$(+z#8G6ds%tOAiJIuQ_Cb8HRfmFJ?Y)x2fSIBFMu?3`JWFb)Kcnj}D|^$SBaA@+e%CjTP+e>jdQ`12(pa@=9;3V}bdw+1UaY6qco!<%Fc3|F>Y2@1^RXpXa_DBRlXXIzd6@k&Up^hobPWA0YbgT;fp5okyUfoRfQUMA!r%;%_2<R$UauZ?T2}yxi;}bMjuY>w#C+rW90^3%-!`BjKO?;)W2>Cy$S2Qd!CMFSssnh@%lFOpSx*b*TdhcE-!mn!AA4<r8B3e+&`1ET%E+Q^C!;4XyuUV_~%^1Sydo%G0rmdn)RjEn3y_CS40w|H9C`-c_a{=3(-V&y8m}CYY-bhjGBPbt88%gk*vk8U-o4Z)mLi=6MLBj1$|hR|{Sign1V}{B^W~Fo?lW@@Z39miz;@m(BXkQ@~KSh9oVl!#2*-1nrxIu1Az_>Z~D!@R0~#yH1V;l?ncSa)SnmAr9~t<H-&it)V|=+xv2z6;9^j@PKk|?7^oDbUR=+_Zo5$V$0rdOIjfeu7x#+3<`oTC~_Ov<!%j`{trpj(Sm+2*G$qXpZ>#BVtS!SettSMwle+oDhQE-L?W`=yzLdOqcnU8Eb7C{-Ghzh5fD?%s;^6QxikzH3QBSktMkgKW@t4`n^t&yd}6}m@!+rF&jJ^vTsngCLYAFrZ;TwvvwF+S&7R#iX(8R75@IRL<whh!*L?O>;WGjnaXUA;jgI9>(e<cNI%mj}R%vGtLt#mvGBItlenTmu8M#W>b$;1331TyM#w|dGvD5myO#nn(5dp@m*un3?f+Jz57fJ>a(o$T<s&N{{cm}}ayUN6^UGO|TI{<p-hN2egOzXs{i4k%MK)^GH!e@-+tN<Eu?*iW=DAC%vt=@ROAVkaV5)is#26Ru_qU!8=b0G<TE)k?Jgtr7vA*OgPVv#0~c`D4sjjH2%fD$`|_!PMN)2bSWn8nC%dh0c|&t0KS+JdSTQpF3=6Gt8-6<vlQ-8SkX%9Q=p4+o1l#IN=nffbpig#bCyqfZsSKk+x4o8og678dU-YRD-L7YDHE$2_K509`VlPoM}9Qg_5pg!;9l`cSXXQVw9P#bZ#E!-T1l;EaiM06`eyw~9^D&$YtoR_sz%Wc8+d-`GEG%;oVw$`h-R>Hl8#+3PjmW@<pbJbKJPZN_ekxif>4`-OJxYH8r~SjuETk})jcY}*8xl9tgrqxksGhsRyB2sWa|%doqVAF<-QN_Z~!v{6un(02?FIF)G&o^;0h;Ayb1tHlQx$rNiASnxtzs)3%aUe5k)E5FKjx1yeUkO)`Jaf8+gYbxJ`BTzT~*7R%Zr$D6FZM+Ra{5IO{#d68Y#jk$ykoz&rMhzIrSqC^-2$*u9=VrQ#Ql2|uZPWYhADc)dz-CbeM#!QjwX9Q4(<8M9_@k^n<q)Fg^Z)K~+g^eBf;ItIOh%xyqpyTsxFsR>**xs07_wMj0KNysX<pQs3s^g(lBb^n8p6@evTfQ-Rn)wq)k1a8b0}x-zMgpUmfhE-`Em`{a=ku6go-<+m$+Ik`(tk}3iXoDU&}Js@#~2j&^Zx9?1dKhuFxqI13_Cn96h9r4c;UR2!(tvfS;RjlSeVV%mF6W$kLiwQBeQGZ9nj3N`>2uO?tOAAtV0&$1JiF)3ayCxY87?8z=hyaVJ8;OY`&s(^PZyQT1yMw5!T*Ne)T!3yGA`j$y?}xj0$WGAEtg`o%>`(_uJ|3?*m+ACCP-4WE+Q-}NmUK=s}ou|e%o^xA)s;A2I+seE)L6wb+$-#dWq3^RcAeCP&FslcrLW^JT?Ro=oBj4{5sDG(}&)hF^&GqrDs3j;OA<eBiq1KQ~48xl?KLRlhrallhFgS!!h2!nyY%%8gw@lWjyk`iHAT|%nzCT=TxW~1waZiJeI>U3-<SCAfX<KX&G9=x`m90`Cq?5Ur0flnHw8a_$_uuU;vX+GkaGV{0+sj0kOi;~c)&(8|^#D4e)fWz=$yTa5#b#(hKrJ*rlFEoC=GNpN*>WJfmF}(7-L_FSSQ7Q4Aoyj@_yI_%|8OITH-?B&YKw;+}>`KkI@2+L;L&+!Zu?MRS$n*OI6j7$7u#-N7Xr*c)858oh!~DfRy(f?y6Uz6Z5vPhWSJz>>MphE3nH(<KP%dU<t)D>hNqVbNlBO|2-C5zbu`3DNo*9#ylcqoP38Ulf9e;F<xvN77Ca^dt){uS3v8xM8OlwLHysch`N1k||Mqm~7MRmkyT;77U5}-+TQ&{^PoZQ{rOh8c#OMiB1$z;_8-o&5FiKUvWCzXjOXj;k_;<`D>vzjWPD;$gGGgC$fAi}X5W;AxE5<c!X@hFU+YN;R)4>dffTHS-%|9-^E?2=6vrrEZ%Qq4*inr}Q^gaKTrM;9Dx8W3vK(V!cbAoG+XDuk-}%)Vlztrn?KA}W^j>RLm(YsKbv6$muIN@SBkeupSxC+i8X@50v)xWi`@o7@El4r7|4vrpn`mW``UN$F-doFEmR8z2ESc2!nC^%y0Wx4q?_tK>0FQsDAY!oBy6L!9IAJ-1^+(v3UVl*I<JO~@!lyIL$R7;s_YPZHt`mKN+lfH+u)Xu1sB8eac`hhBy)`OX&L8ItXhtc~7*r2r5l?ZygvJv<f@L04?gdu_41-4zjMa<948oak5AxA!BL5i#0~GXO{#_$sph*}86ycB3F*;=tf)YPC!R12U|)GAdtN52duvBPPl1!K{E0FYNLw>QIH(DPo@QqZK)SKxlq3;^i_RXiV?D5!<)!UtJlWj=l4TGejlH1_|OWVMJQ*l}xm&|H<#e9fTyxeo=O7qEnK%2$VuPA6;`NQna!*Pu{O8yMt#88|6Pzl+41F0&s(x+M*NmKKMXSN1`@@Qeotsa_$$q6s$%W6AJZAI+wL7@;_0!VK{To)o*FFAMrI`oOOR@-8a2~OfLMSs_JB0(8%nOMGe?p5e(C%+!s_=T>@@Il$7bqt&&b%*Cu3wkV-aYv(hz?5F$SFJ6EY~j=(GqC-9U*d~O|!oRdlJ136M5>+%q)1X`q+@JM73d^;(3`c8b4-0R2A+eFcgYz)nv5>z<g+oQ$T5v_ob8dMA8<fKG<y(K=<MxN4Pu1T8UC#AOf)Wcj7+}M2BK22eC+}hzzhX}-!O8${AeIIdhDC7nCCn*?rITSWH!IwBh%T2i_%#iNMX^+~C9ahboQh5XSm3x9ZPW?0yh24@c!vwft(zO=aAR0sDB&BId_x#7a(g9230S_?SwW+Wa0@FShioUETu8`B3bd1n$1v6T~|L-|_rL<GujhvdO65#3<QIR1(fAREWAl*qPVk9y9iHD{8`eVU=w}ynBDq4GJbLx(p5f#q_V0L_vID$#{pw7lmmpddo=sfxZ$XcmYvZh?BN?gVTa+&v_^wH|mPz2~i4(yAdbb)!-S)Q^xNj?+gdgcE8Sk5}Rsu|4+;+$f7fE+(r;y707kXuCZZ5r`;sg-{`zRuN#Q2?Z90++Y~(OlOLUaKe}=+B{M^r_4RMSp=XC4_i5lbE6uNnQahSlc^PoH6L63baCun0pCzh6Pv`_($FjCf}VA)zZLD6803^379avHI3M(Gj}DA7(X;)S&{tmmg{rz`d_}s1QKLCTrIF5Akk_5xVj|`Yeiao(peWol~+2^o@d{s)FZ+{_%ana&3cQ7efPaTbV_h3^a*S8)l{YP@P1o9n$je45o8bi`q^2p?+6}o`sUc4VZ8fv|3U7blya(iwy|P??#1FrO*p}q_9r!#D5xYz0P+qTgER|&<0a{Q0R%PRIK<OOyj6gheYafhz!so-E_nM^G?Ew4^G^{c3Q=af&Ui8N^Q4q@a<(|wdsV+hB9+vSFIz^!Ap^?ys|SBqHY)n|x|?7dKR5sBf%jRlI2q8X(5d+bmi^;jaaP*P!xqc%>3=e>jK0s>ab8b*injV8)hY-dpnovD@J>OEd^CnH{{u4XIW5=0>eR>3`SN$<+(6ETuM?A_JW>ZF<W77Rq*f<p{+Jk_)0-DvPdW(UjjVirofH>la<`q<gD<JftFob*RR_BePTm~*niG|)CgezNPG7VI^v2t$-oo)E&TvVZCUL1!lP)8cYX0ee%}3mqF8OET3h;SqZ;BzF6bV!-M}dZ*E0g^JjXIg8;VMI?@(jxRQ>VLc!R#gGZc*KaVQ}P}lkVDh_t=NpkXhQ6w3&fH@@E;v!~&HdP_4z4)2I76S(r&LMKgc>WkzWrQu8>xfjtI4Y!#a>7l{7~ZJjNF^BK~u#+THxr)XelpLK>w!i5oeNd1dFZf33in5!Fd0^|V$dXwB5Mi6nE4gdfE00ruMjY0k3w&fTO$aS$Q+WhxIyMOzsA)v>{W;^x=B`iRG0tO0ED0Qp)CU=rarj%sw++;IGvZ|`7fWrZ<0ha-X0j&c;PT^K$%G)T?XtsKrO^0fSf`I54q5gP6y8rR2mK5dp7`7UPW`vm+j74+D@ld9HG5SS;d2y;|NCw6O8!d#|31Xq@SUxo|6Ei6e*v4W5T`(fnvSu_Vv=;-}^mr7zHpFUR6Et^s0n6uEIP7ax7vm<AnMjaQMXKhhn`Jh1bhzzQc6A?5@4aYhGE?ffbU>ez@}xx9dq{Gb)b;dY$tH?;PYAQo+%T_Y&Z$xKT`Qs%1;b_9IPA2djnst+S53+`DPh2tFgR1pI=4J25|p(JNGXqEeWnMsxNw^m`#p7rcw8b3%4xXDw(Ih!hIm4hrOaGUW}UhzVM<XL%{4QNwKjKJU|?!l7K%oRm6;nY)>_LPk0n_+9FG7Vj;BL`X*xPGDg<gXTPA~1F)>r4XtSD~Q-w#wKCn+PhzI9+Q>IqcvS_5>3Y!>K!P;lB4G+)bxp+AK9{1eX7bd2R-~C?P=lnjli56+BgkA$wi=EBJvt!O(&g^H=W=OkWX7fNfAG8uu(4dXrAoVN=m62g>#;S#e<%BdV6-YfoSw$4qXdD4kHJYdp>Jq;sfQJ&5%TjApv^_oeumhN;#JnxpC^>rydFAU4#i=TzpaDGT{psU_71DjZo&M%Vc+fX1IJJ8~9~z$*HsZnwj*4{9!UX&A(nCbZ2=^?7t{ex?4Bg|5?wh>pO4yl2A#ofPZT6#(t^A@y?n~(XJX$<V9;J^8HU=7Kpk$aBOHR`1mO3JRtU8J(Fv6ETP1ZYjNRQ2M`R(qIdxQ31*0H3HwUKDk49xqzGdd9_g!^!rmSsc<Ow*zdHrKi7CdgVUc0YV@@gpp==(<jcZI%{I)y(dCvbI^4Wzc6oFx$?Sv+0ri5PE0RVnd0&dC-6LaaT`5@RL;tBYzcam+0gQ<>Nb%eqHK!ax!&DM85j=WUaMXZfs0aY7R*|ozeO_k|d0jL}EHa?l`6PNTZKumM@9u%SoIcBqA?%Bmn;{1MAIQ#h1&R6ERNQahb$N_o-RN?X0~<g_XjxRpu=pMtXnCm+G8Zk4k#C#*XNU3}MvxAa`83nd(##M`vR)!KjLM)&t{?<aN!HiynL(-$XI3Az_EP-!Edr6wx0Mv4L3|^;+`ps?(%+i`WpQiU<@7P?xRRed|@VPI%u>R|T%T*5iASk2qB4)>+Yoo9(qqmfh|_bp=si0SoO9`=J2C$Ni1G7`X0jmXnF*4`Gx1zB#;P_jZ&KzLzl~8+wzL#dTfR!ml6-+5zucLhb8LirH!S+V=zI{l~DKp??4Gw&VXtxVt^{x#S+h%EdgiOCBTt{G)uZrAb_2TZRaxlU^<J2@rZLt9f%XfA}~jj`%NT@ctsZgzgy6`?sT}cyZV^kf4T!(EH8sLIoHf<7;gX|L#vVG_kEXcE1QCJ4^vB=LOT|Q2ob{FO)=tMnyTvO18%~opTXo_y%0`m*Wznv+w6~xwTyV-Pa{A^{cXOqfaV`!K-!-&ml!C-Mu5^w;Xy)vL&oDznY+#^{=S*0{5OrnS~JWo_sDPM8f2M^<@YOr!La|wlGI6ALDuTzG20B^G2`OyQ50(z2f#_9V5>%&1YHN3$bF}$KZrTy2-z$kA+u6E2+A!$TcrX<|l1ZUCo2d4yE?#r3seVjrN%)NQEyOnYD2O3o)_X-G<E&GebknDDehCu`!V-U6WUmY(4H?wJcKvSxB3aJQ8$3GgCyFnfH?kX@s!=VX?fPR4SBYlod}L)&6*?^ZAbKvIGfeL*`WBKv2OFH4S0~vS3&~7t1m?RP^n_7I8eA7BawWF9gG~tPj+nW;JTFb&%INsJZzn{)_gZxGUJv6R*EFpyD81cHs6<z=v;_OM&Ues3_bQY38;RBb%MCYUo}3{ZkceNCSYIuQi$!(L4K`IH9179E!uCFrX%6KbeJ+O#G8#@jQyp@A<kY#uFSgn+Vc`x-5w_T|wEvA#H}w5eQ^_SkoZ=ba+y=v)UTKsJy7pa<V!h;SAkBKEC?W`0vzLkLPu1$5w~3pG(LOZpYro+A^AW+N#%T{nl&=#6^jVh7%Cc^XC^^;=+x1@R=I}@=FWygsb=OUEjN}3TAyKW#SE6O88lafe9Iy1IgI9cb}in3hl|`$yE=cRH#IHmv4{&b1(oD79<de1LA-@9!|q3llKGx2vNxogp1+^;n)<=VJL(%3P@rA0T>_{3@`w_!Z9DMW8Z>~(T`dPl!zH3huEg!5b-I@vmSZD3b!u=Nf|_R1Bjci_XjwAy)glR$F{?ti*4E{!L23!xvpAkXE4q-^xg_SmZstTlqhi}$bEExUA8qJ*UO+U+p4tfT4eV_VD>fv)^tocZGAICHaisoR#|md4)}5%?uvWTcvlYT140n9aO%%o?c*TLkeuWS-0WC@xAAjPfms3CghMCDJ~`}&Jt!h=;`H?*3EC;Lc>V9*CKP(knCm<Xoy-FHY-=Z#qv-s`u{9-TqE@J?J6V7c-}+CH2c(V8cxr|3UYMj{455`NhSg?t)Gs0i64bhi8$Be*V$sJ0k9)J(VeZcrfLuNt@f;5tfuOc9Ue)4!PfRZ5tGRI78Y3q|lz3$UWb7i&v4+_#h~-2f+TTfG*q4f_j;Scz|2|TszdMS!kpDo88k5IKpN)$M2&8qWw_Mwc$km{pQ7pqkdZ|v$-eJ0*b{f*ejL!Jx)aq-w5gipDY&<*xcbi3{lUgzqHKZs`_Ct%Zi+VvcdE2GugI(_r7O58YP%4N52Bjl}Tmj%=XsE<q$lUMIcodNYJ3uP!&fhZmSg{e)l-}VvE@&@v;9?2q=DWO&ERgEYX`M@J*dd!9qsHtt07$dbDY)^Gn~r@*NN&CU54r#oHXv^N0f*IJG~Kw{NL2DZ>bPXwC4}6e3K!_6H<2tGoPuq7PnTz;&g{oVi8tbqAX$k^oPq&`gJW<D&%=B;ino$p>i`L6$JKnI+>(wiM4}qZ|Ni0x7e!-It`9Oq9sn(gOn@Np5<piU7?Ibkl?RVQGpRKOWBRn;&?JULe0F@g(Tc2)x~e8d&A9tCx!FCE-zXc0WN3!&gG`YUv5BM1T4Ho7$s;wP<hvRNreLJw7yAAyuegt|WNo8#K!f(xetw7RZpc7HVN0D+fq&Y`ff?`I@eiohcr@0>Oej-7loP)qI-o<y>|*z9g$AoNHSH-6zvk=(Dy$Olr5xi|8>iEZ>pI-vBQ$TTpK+`*;p=sv-8Q_s+OI}PHAi+fSwjL(Wq4Fg`_^-db>M_^2RmY<@1kQx)Ff5I8G@#r64A-i6z2B&F;Xhqg%z5epp92AXuZ6a7%;tN{iqaOQSLb5zA2FD+5VLU;Zzn{5rZe_IGxKJI8QxiWYPa}^x{Jg3JxOKiI>of8{hR|NJ4gvP3jl7+~%Y9dU{xqe-OSB?cu1bLK#|v7~zFglXgB)OQ)pba{kSL#^)8GY@=VnlH|@nDycPmS|KsdnMKO2cb#t{2q6bjHvtU6dlx6pTqkFrq>1S=!70w^D?<IMZV|&B+T7~S^4`6PyWB$+4k)|-MdBjfvO;zV4^Y4BUs_;d{=i72KZGzo`Fb+omz8rD*14nrO&5{tj2(eZiWVfaH$ZrW3J$de=>8?hyBp6_8?a#5;(3B@`Z7`8^^s@FL8;jfy%3J@6VGU6QHsP};fN(AQih6z!pEUr9vWrha0{G>ql%z&rxUk?Ae>jc7X96O;gb`sFFzd6L<>i*Y)`#KTiaqYjIM0}!pZVuUT87lRXrcGpd$(LcHTXUUbDGCo7Jkm7DmH2cDfsiPvCZ;4fqYcSC|Mx(~IM?u3g<^Es|GAgp#>E4U?>Ftmwl2Wl{Y`bg1!V!|X}taeL$noJY!3Urc5Ir!&F;DES4T?r8CAx}m-*#a9DH>la0Eip+|Vb0drzr%Q<7BrhuP$(CP0ZMA1Y3Ho$fs;CXBR(^oLMVN&c1@bFP@oq*Iv!fE|ba#xcF`dRNepCh{1GBm)%(O3En$MTzs6LugzmCxQ;xWax89||1pS5aecQ>a>A@7ETxZ^;9jcSXO?j^08uN76dBReC7-d=@aAxhsPF3&AELD!TGx{yJfC2-^VT+t5-K@GW*G(voAtto92!0~p*k>y}+MV|2USYyYfMffR9|GfSXif(O?@dzKt?HAG@GHU|_{oazokFC|<aRqXnHi_gw_`LX>r!NX&HF)%PpFj$@ir2t-7t5!Z^1wRl<Jgcd=z5NZS#D-N5Sw0$t9lLKU;q5Z>zirU7PpxN1@+N7NKJdRl^b1z^ZVM-4nSGEej=OoT1i|C9y09^-BfZ!F^n@xnNI%f6aJPb>AYqpW!h`UA2GR~DI%s|CM)>cxOO?)PQBp(PFTV<YaGsUf+e9r_es)bHI>{pMgWPxiRu=po{!t3qdlhA6*hB@a_HMA?Iq0<`R&>jHd`9dKAW#8SVQ{&-6kboIOzQ>o)v&#D(`GBhyuq%KIxe)jGfz!!5W@rkXF5Xu5w3cqO%EM!@CgoAATvfXf%&^U(KAf_=X$`PlSWQQye_LKvWO}VHa+S5L<0oUP>;qpk48CCs&=jQk_{XX7zE5l~#?1WFg12)!|Ld8))*W<MD^4Sgi2p;=vhuwABvg+j;H-&fHa>kAW%B)sl-`*Z@aQ0@Qn=x2`~u#0pIoCCUfS6=XMmIMd6Irc5>?#P1mxdNP5+kUaWFg<hcWqvg-Su%;-b9ecpjw4rs-Qs$aGW1>!koq_i#Cpn7K?6i!A+|4hzB?*S+hEtuoG3d;wE{}R|T2x_;j$~qCC84RMv*F|{s@6ppjRJwybT1sFhi7owoyEC^dc2Q{OTxPsM}i93{=vteN|n!pK>ON3%=0nnG%6Zu(I7*q4Uq0gHe#xsXqVkM?=W{g5aOL%ViH!DhOY;72Fd~wOr|fxHUy00`b#qkH5U2kU?ms@isgbAtmZgMxy8ySyh8uaENj$}`O>ajQ_BeE_JW?W1qO`KjWi#spR-xnvk%v?CJ)IcZ^Ni9p2aO%UkYY>f?Cz|^>FzH2q;``GtCnIexm#4`p6%CD6#gmDJ)UU`sPeY5}3Id^jp~q;3$Kp%PU}|C<nzEi}lVK6*sc;WHR+Rfw;AU&%ur36!lHg${r^0f#@58S}YRMt(_np8MxjB;8)B}?CyEB5S^^@0P8;tmG9xv#PxuNnEjR%5rny14p3E4ok8mkiDh4ZUZl%bFvqhu5-V#De&>L-_BYe3ex~g3UVfV4DmIM896y%&&oQ!wlhp-OSxt$@1FFr*a`l1;^h7+EWlkUiX52YBmVq?dfQM+r=IG9#uL+|&tFvt+DgTLii8s<2i`VnFbunnccGO~Lw7$>s%%Fp86i$Lf$tp#|<e78UhX}t`_&_m}U&K@gCT2@EGM{E|GQ5I7O%KA#NCxDJ`lg;d$WR~j$qbDc*2{_KOKPYzkIZmGQy3EK*rhJgLtJ~u@*yE^Y?~F0I<mnX{dK0E(c(YFrLp+G{o5B;yC*wvg$6Mvjw?_WnX)^7D9&6+5bS-ZzsidMf+J6_8OLjjjzw1Du&D3ZpF47~mlHAQyMxj?Oa|OIY8<-PS>20FBjO06?^u(O6nwWs4tr_dKWcMg60dE+*9;u3<-uH;x&^{fve@TfbC6Tx8*jwix^pmO8+FCI9KXy&C-lctYa@kP-ENK2;pF?(3PfR@Rm620A<BZe#kwZ`AIEccEv<*}!7{s@QwBY)u7A;?NSp4-ngnLF$o42-%)h#)qRiEbo+o>vxsITT^DU0Vf8w-*{DNT`MDY+cZHnvU$?ITO1{SiAR7HFX8xsm-u(H^=IB#4ZB<9L)YP-mnrH7e`j7C?xWgA*l2Il0=2Q<n>X!%Zu&lG+4F>`i6hJ0oKNSrolYY}A%UKUY6es@6@9}=HkM`OrdghB9yz3n&<9!|E4-aYID&EbCN`N@979pYW>!Gx%99#&>LYiijBe2yFi3qV*rk%+2~sPavw>AV-aJ&zeMI{NdW`km1NFZKoKK*4bE5i>NJ0j|6pvcDxWXPqC8F(4@ZT|s$mmK!)V#WtQVSCw+5Tre(a(LY+zc6<{|udsutjaeOJO&6a^%69-Nc5_dW>zz<kOJn3WT{=U|g=mHeAc(T+O$4G+qi|#DJ9IcMr@mKA_n)~*907BaW|y-9($`x<NjQU46q0&^82QJ&Z?PU5^Uu+?!H$gT0n*n6CJu?rj~!166*7S`b^rGvB73?kHd7>~9}%UGseb2%Za_HnsB#zglAEBQYFRPpAPj;W<L74{3rv%F&bOiP$~#-!un4-Z2(S53bNz!dg(6^YSKlv+bObf*%R987+`hWll=}A#Da1IOUu+Nd^S=p@Kdde`)h+`s#@Av~YVCc7zzl$BGXnq~Q;qCKC5x>w?n@pjIfge_67rM#Yrd@N`iy#`JhFl%>N1Z0QzZ(tvHdRY4pZ}}Jo{Z9azTAi*EP9N%w%V;m_azg$;d4Bt-J^5%!iMBScXdvf}J&r?enP)_|`CNF+Eh;J*Oxd4r7Yn5<mY*w5Y7}4MNcO6)_5Z><+^|mOCBLq9HI`xp)Uv4QJ3A6xhwjkaxDUb8771S%@Yol-5UVoByU(d>hUX5o*dm%+TIA6>T@P&1!w7TsO*fa<QZ!BJq{%27N;$zewK@FIas@1W~NtW_aiX_lpB|j@wRosv3yu-w0?af<`azD9oO-EWmROMUvb3NFoq849lkk?b~pzeFv2Z`uI7#4}!Y8`6au-**2CuW>^&i`8CnZ(YdPxdI<dt9;+XP)!Y2P{E!NcR0vR!5rdQvQ6~qdD{|Bxn1}0=-j=}49uWBW)5rflT8=Iju+brFQJdle8|n?Kc@d8mx9@>|w>lBG`9XO+yC`ZNvQy?OEfi;9g#v~XL%YFx4YEsR%}`l~*U>mMKvpN^6b+UZrOo5YgVtdfM#(P<tClgq84JiE1~aTHhDn7Na0aKMBgrtQAFf71i>*7H5?%0NUu{B!%J#qOmz3KD5QD;yEJXQc?~$wCQ5()<iAvy4-EzL0VF?>pec;*P#hT1|b3JU$Zvut$D2>TPDfp8e8nFj|j)@B^06|4jl+ix#{fL>;SQF)hL=A}+kY4p?GqxY;GGw;?F)190T#f!KY&L5e!^cPBK_^RO1WDSvaZzt$OO~i5>`F@*H3gVx6`ajEakY7|<S}PvSH!g9T{MqVWn<Iw)6dk#%~=HEvIaCj9fP7s_PR$+tb1qvfU;ER5UAp_MJD(kV1hmACRW2v1?vg?mFR^x9$D?zOVg#r_%e&zLm*-6%uApRZ0>crgaij?i+#=R8GC(bTKYuKTqpL?ZMTy}A$ZfE8Nc5xcSknI|H(pr<-9E-rvJy}0~Kt6clwljR;tMFzrM7H|M;WH09@*SB-2~j3H)&m+>kEnJ0DbEAiKswrjszmp<jHGh=i0j53mK8S)&3HVm9wJi>hx^Nyy#F9%c7oBMN=(xZ+6Lpy_OEvltjop@>1#UfLHyq2A<dghWv>;xpfval)%VP8g(}`MtQ+g9MH&6tH-zQP5$bb(|Z;q>PKoRJ(AwlJ@9COEW?2#=2OtpI0rbnerzVstPDIwtuyLaLZQ_>N+x{FZq@DVr}GIR5b2r3+S*MKxdq=gzobedAmG0Wl2)Q6QD>0w>-Ob0`!le4#WAttfR?Ckd7(CbRmjECg-J;RX#Uu8*j6j*XD83MC>B;dN7|B_wzy0+y4<`-)|wPktSk5H&F+sD=R)4|HFO6ik>3jjnF5s)l(sd;wBAL$~CMu6?3h^yUv^^pHtT(`DF@?eGYeM0&BEz^Rou2sh9c&mftG)_zHSrSBRy@;swt-zu#m8&{+=Fku|pilok#-g9HYO<B*n}Moh&o^eeWDD{SAQU9smZ;>Hzg{xD7fw55N{Jg*z}wsW;hwSv%VyIs|&2JY^kx5hLIhP6J_a`^Mzhr5_nMPw9+-~wHXk;xz0?jKh`OeNY3HH6{j#AKV+u(}XFl&%K<b65C=;#S>o6zixKf5Q=u9}N^~8h7rav8Q$lzO+htV8*Gd*528XMDfrA9=SpjJ(n{kPa+7W>aPmuVA(TT*ktQ7S%DKKa^<62Yr{W_7DbJ^&>OlBb`jU!e0yiDc|oN!s(Soj19)r~&^`eeEh%RQ_zbw%Un0Ej)y-FPb#_(bWBCMWT86{va3OVKAzMlVXa|KCzUYe<-%x<bl0X_w$g7)Zr%0qgERZfHumMWC%?9eK4t4mv@ZAHn_Q=AA<Adu%4Y&v@U?PCyHVCw+^+?0vO?g3hQ5#s&3FShgq<#m}&nBd%q#N>BQ|mUdQxI0VK@th18{>6;<iglFrQH{h=Ner`jXL<YQwUHwhe7S`k~+}Lj#Yw%L~sKoP6N-k1zf1OFiu+gpZTtFA!li};!szF6N&?+!EcMz{0D<J26L84@LG~*iG<o|?IYmBSy)76H^i6r{ITk;1QVh^Yz}j7_VyYIa&LLWRVr);2Hzc@F_anjMhS1?1{UX&4H>$q<TR4&(if5>hZ-%G_j;W<jO3D(hCJvb1Q8U(vo+=aM2%sfSUU#u;FJxxST}-dunV5uP**lQM?FF=tA=qnmrE$PJO=vNEiBJ33+7{zDdQT4Ic7HSn6OY+7aa{olFK4~4exk6@(THJt3N=SWvGqHet_YARw3o_X%dwaTNI*5TD=zQ-$ehln@p8Hv{}54F7ApCar-^90zZ*1728MAUVwf|WWdv$7i31N^p1V`h!{XO)lm^k{Ja^K^YEWAUy9uQ(n1cNxhep_98q~Po&@i`s_@x`kFLmj)$rB1=4fO=^(~A6NjS<?fi6%0T)ao!fl&fZ*Q>=<niq5scc2oUf@qopI6sLWzxzuIL*EtINqAPbO(F%#YLCOMOjdB%me}DCmfi3wX+(MET{|(t2x6O4y_t#ojLBWhN;h9Vu1~wv)PnZ<p5idIy$XSfqLL^WW#chCWb%(`sHe4l_d;cdww;X&|I&t#!*PSm3;Fay!ea+On4ws8_^|((NCRz7;eX&)JSv_e-Shb3Uw?So3G?v=V63DDgiwt2(O0h(RUzT<Lg)=JXBFT@FFlZK!q=y_q3uqD&Y9$I@*^!HN@aycDiM}m#JWIFu<QDOK>YtWYLJ5ktnSISB+|n!Zly)lIiXr^%D%>2vdlA_w$ua!(nJrg`i7-}$Ud9D_If}f8ffg;#cN(N07Im>ic*)l3<?x4k&e*>Lo#$Vy~>)&dgC7dw)ow9Ai5)<-^+6>VzM(xXHk|)|9~fhx$0i$X6oG;0M_VBfkH7P1^Mg=eoK{$Aes4k)PU*LJCrs>@I&Qr?LHE@qmY=5hN^gw=;5@n)S@88LqBX<k@oZH0B#gN6k%kBy$h(<{hBKBhu<@T8yWO!mLGWX>N=Pq3rg>iFM3EJWL!+T;5*NC9`}L!*I~|9eSE>9d*_47SG-Jp%S-d=v4(iT;}wdzHGY^4KlG2%wN;U4B5lq=u=wseRx8S;a)xX*ip_?$Dwg|483>7inAZ278ignXq!G^qAD3^C$PN}D6FJFAi$0DMe4r=0TyhEWneHB5RUf!mSnUn2t#KfyZ^TqDMc30<jC9a@)j+oooqP~WutVfbOWJ=S<BQW0#mzIqj1byY4Nvez8?{5a7>AOIpm=XbVyk{H+$+op$|(8*de^f96^1!<fUDWKibii{3#s1hHpI?O+AVUJ<5J;{GRaz)w64Ko@5T@<MFm>}oC9G!pjzEcz^GwJOf;n>kgeN~h~(WK5fqiUnp|(IGC8cmJ+dSdp~-riIgoC!!@Q&JC5aj?$OL0rOib6$R1wo-zw4>q>Jq+2ruO@KsLHr;JP99OYmRvfx+-<q$>KQIib#a16T;c$$X<o%A3Q%|R;1>DfSgE;5p*|l%etu%0B-l7D8Q5V!YV4faALUM%Rp2$6uksv|4+@5yiFD)N!<=&P_z4))Jppe;@?P&hw>FVx`0!tDWAlcgO{nqy>Fb#=$hjch0Ph`gWG7!PCmDi$)V%zCz_tcC27BvicCGE<VTYKTcvRYnxm>_(N1kc{&Ut19fh|6F$XXC8{$$4YDMZVYmTO5NS?aT2e>P|J&AV^)CGi&4AZ9Q?gf&X35c56N=Q^&z_>Gs_`Ftm$}=gmIyGMe=+n_qbaDeF$(sLMuVAc;m)MO|F~t97+3cDrF;y=ZOeV3yQ55v=h*H2_yIhQ&x*CjECa>`xCkAJpg@LULxu{hYw$_0Dbs-R2y%&)<TCTi_SboF9B+i<7MQw?yx1%ftX@%02WbsY4o8AF?8*=1!i#P&dgyEY*BoEc7Jw{W9TV>J-1kmBbbwgj&vN@oHu_kYn7liMpc0Rp-W`IG=sE!67nHF%JgpDio6DqCW?z(+SdXy$q3_Xh+ja&SNVUXi<hcb9>j>8UO26oFYmLN>sI5!({;C~V?`v)_v0s8G~6HKUwlClIh34Lt#))}8uH`B)}TN@!cv+Os6k45;d0Ja5@%h@=v;REH1ch&y5B>nEG*=AfV^*BNup7QM(zO8j$*PJH#%JN;%m8lR0+Q!+$Yu?CQ>S0qSyWkTkO{1geP>I61?szSP4|`6Pt5P;D<Z|jdQk|hiVM0^4nG5q=#~2?&9QXbPh+ajA;X1}JS4hleP}#Ou47KC&NnVw*-aU3f*I^&v8#caUwtoc(<b3ypQuI@C-l6964tVNIowhx+TJ(j~Ow_|pYX@+|{a^q9&?Dq><BgeHs0!wKW2>r_=W-GJsuI=x6j8-xeo_52oD4GC4=a;wu(wco+{c#O&ck~${#8Hr$<^iz=I{d_6Z+eB)Z|Pl#7(hvm76(b@(CfS4Z$!+Ft-%{`qJ?lGcY!jvxO$&^fW1Lq5w2F+z@8iRKYR80hQnuOT;Hdwm#H*LTA3OoAl}j?Cj;&?G;a8pgS-v6Z8(qQ`y=XMCp`+nbI;(t=E&Z$N40uTePLX05kx`6!a>up<CBZ^4Vw#%xqaguEQerp}$Ld=i5ASz_!Ggm5d0Tr(S`2iOk0R;6S?mtsDvAkiKWwamSLm^u2||kQ^)l>yk_d3m{t^+s{W^F5fyY@XWY>9VS7ijX6pHZfhCoW}9S6k}euETLh;9Ae<>qQ?Eiui0=0|2yF3r%5#23t$bM!WtlJWAniDlQ>CE{B8Klaq_hUHB*HfZwJEA90R~9QT(U{wiq*=nR36I14!DKdbG!mH+fTsCtXXq=_9p9vY6~V2Bvj>Ma}pNnv$Zb^Fz#Ny8xQw%;n+F~)IpOd0j~p$gX>@JrVUwrQS0Xb`PbtpnDoJB2RG-5m_x<48yu|TqD3w<?az_d#DyM1mc)G3_0mlPD>tfqOC}&h71(C<{a%s2s<6ofz>t@;Ni<-{3a+`sx5@3-PO*(a?s2n-hvCBow(VH9XC~5x5&4vGgRaN!f`(%8D>o}8mdj2alEbE9^w-V)jqweaF+kv~S;XH*Tupq@?B@I85Lo#d#Z{T>-K`Bmq(Qi9L$09T@7fFm2%J3!R9PIpN$yGo72j~4;B3UPtQpEHPK4-i@h&Yz+9k)<sGTdu>Fc?Wu)iRD588pY$9yz;w-%fvxzz?u+fpP{d`lw;BK*=unl*#{?zq)7%S8oKz7xV(y5dOWE6J>o!w)qvBJ!h##Q|!}6hCMG8E;~_IL}u5Xd+FB_Ur6D_VcXvyhYP?sN(A3)QsWk17&f=JG_pp#4L2j9+DLXDKsu@7Tg2M6Va!^);w~~!w*euHg#~(o(I|~s*`no`&BMOM@Ea`@eCU#ZTaCf^zcd2f-~;Dl=fgydEMy{CH^Z&uY2{2L!ahL;$L(f^1L<8i#HV=6r!T#DVs^$;mhoqPb5%(?s%=d<8}SR`GS5OjWrJX$IP&X-zbO00y|{}F<kS0+LP9z_+g)5!iX?$-}RZ>0`$R<PpRBsCm6fT#f!}W;(%P)7Nu=E*fS&G^&>VgW))MU+XG9|+7arG!OuoJ>(|LV+Do=g!Fx}~(XHN@LRy}gA>qC*MEuBZpdKpCZdim&NjUb5UbZNC1?<&U`l%R5OeBvBB9lffmrRLR1Pi%3TPB|max+wPnEos3JT(}kINAbK{1eXXw-wc|Y?b$LtR6xgvpB(=kSR>I4qy32*7;d)KlKs-z90>oR}a#b!Tc{8_XV7_(Ny6f%48&)V%Gfy=l$cz_I5!r9iOX0yx@?NT^A08KMVK#ac69W<<k^~=L`o^Z$o;-ra8C=H&Ik#Gm2z}6gf6>hSakG4me{r2KYJ^>UuDh8QD=AQ;(nZ4s4SBMfJ9ok0VK&AE6<MCO7`y4xYSGLsN(B;Fi~_CorUjB+bPs*N|Ls-1yuW^aZ6^amTa1C3dIDEVPEcbbI9L!9zU<_k&S##0;KTh-t>joydwu0~9(CI~3@5eqQ|iLY$q%1Lea}wI<={c9W1~_^d-TVD}DArm^|CU?Q81vP!YPPN@_Y-l8WxM@<aRMY!cB1PsPXDLXu)Bxv@H%TFGKzM}b#z#V;SPYW(nMZsbCJHX((!va$hIS_{J$@2x^bSaAKkd6OQRyj|XDD9j}JI6DWli%FKJnrSM%+wuzUO-~gf(eoKe*`v)M>7mj@SNlPXRHV$qQSMC2Fn0GE~g66YPu4_3ud4v%H!X>r409Z-XfNNf5S_(Q;H4tgd7LbS4dmI2}1(U_y{RACp7unyGN<@tzbwna;pgPk^IT5t(T>pck<V&U_q+hj**Cl7&7|g=57Z-;DWG6;*f>1-0YOJ2d5p-rpDY^`mxK)Q)>E9Etm&c5ku$L%C>x6k`TS{2jU1PbQB^_1~o#_H_ySDRl;pJ6THr#=7~(jVSxSiFL?UIfo3u1UY>KSgJE0rs43@e?BLI7s5fSuZP`2(@j8rCImk3nHA<D~KnZXbL^Ka4Zi|B0_T`;t<JetYh#xW^j6h_kBJ)b&;?iAD4TfR~^vC@*&QJa>4DJ_R)EK{Lk*6`KBSg8j^m%DAs318-j!G3%HYa`P9c4ME7t{JrGBAw4waIL)q8nbf{;bg-8Ii<vNwLDHnz5`BK)z%sk=#R$=h{@zQ|053SV0_CtsAK^1VB66Qq1~t<xwg4C|qTnaKeDZ4dV;zysWQ5I9f=7`H;Huzfs`{`QPUU63H~9Qdit^uqDE8TKkFhCI-r%MCRI6+?%Y|2>wA`>tnER%V?B~prOdUi8*K&+Ua5{_WA@XOi|T5Z4!PFqntNgmfF!+t2N0#0a>$v)m-4FhS@xKlNAy=O-PN5H#ABia0jUM&j!>IpC3Q%WeNu;xFpP*1&&{k{WQeUDvMHQnnh*8X<bdS!5HdNg4s32&Xp+&|J~@>Fu+Z~*jFmz9t*7`HnshiahZjF6cJ2N1u35Kvwq<UMa8XV+8>JT7s5#zR<Bc(9EiP32LR<!?jw4qa%XhuiDhe+qncAb1AQE^Xv~4>oX!lrJs?Ry`|zwi5EskEJ4j29Db+-p#UN!|l*|$x=bT~+pe4Ea&IB}$nH8MsV3qAMkvtyAjO~<l0>tJt`p&fghR0?o#+8Liax<v|;ii4uL9a`EjsvSTil2Abr0k4h_7kb+#_f;uYkK32p$0&kCq)B36d$^np*S5<&L6|a4`)k2kG8Lh{s<3vX-I3QpjRLFY9gP^u1_NXfNBd`!Hf|b>_8vk`d$U`nXTsMIRx2@z(zv$C2Wdje{=M!D+|~X`O1#EbQ?mvOLVWDhqXpty92zU1>us4dC-hY<@kDAP_(b&L)Cl;XB@``zq;2Y4M3&cKR|i?><c6#c9IzRbS>j2&Zt}vhsa+Hbe;V`rvE>_c~uapc-3g&lXA>8>T7d-*@Yyr(Pi2<XPq@EVh|>yEz<h~w#Q#n0voHBtSKrE_h(oz*G=c#1kv@sdTJ@Nb3nfWz{1FI2X?Ra#wL@5{5r>k%=}{sfF<8^_2&`YedMS3a^|#$J-2QT(u;XeKowR-5TNAMhd1lxjY!7QiFlO)j4~oM?_R+_OZ)>Oe>>8P@th#el-Yg_KX^iVH`IIJg3cH~!f~3p?-Avs$UDUdvKNt_(tgOpN9A;)now62yD?&Xpu8aUuN4t#f)VrV&=}t9K(fUu^f2_MUPYk%HExYiAak*|7nCma4@993q+072yK?)N!scpfNC9<oP*OWHQ$B=D4&;_2<qBSmk_nn~CCOKpU>~ISP*x-`T6W2sTX6TrSOYgfgEeX^Bd~$Fsm_>`QP`1=BA1e<{&4@eZ8{oe;jq}G0G`A8xk5H_DF3yNdDIm3m*guwa2I+7A%&R$;w(0~;{`x0M5&=yoIHHbHkT;BP+`HYdVb5@VYr-F#L?|E2ZX9qa&c%PXPkl?WBOr+G9*|rMi64C*opV^8o?I{zGez=iE&Ws-q*v&d4<Cle3IL(hpKAiDFHP>D}hnCy~SU$_Zp^`N*wfSi`5>r6obMf3;DoisrO_7DRU7S!CmE}KjbivxmuY%n&Q5d6T&cXXD8KLhS6A2ohcFZSKE_#Spd^qBb`lo`i={85y%4(2Wl*KuW{IqjddkRYmG#9s1<cTH+Ozfra3@d4*KH4Rs}ulOB0xcJLwNdzqX>%hBNAr*$84durUT8@Z&6woq`hWNN7QxmL85_exlzX&Jk$4@dVXVB&1>ks@m!p9=rsRAbK&tieW4&_>Bu#pC}onioyt!gA}f8#EG6xm<Nji?y6fQ@WWlLUkiM3{{s&4QY==+mo)0zCn3zlgf3xkK(x|^bm&(zPjQH_0UgxeA(igGt%E;*!dGiUAF0)MMn#f@(g%LMqk`Fv$8MR-?NyAu$G0%Z=qIFsqB&12+<KK^jbicuG!U~xZf*Ao*<ul!>8(qdDZ#u~|MdJdG=+0$Qx>FbtxuNYsbCSr5MX8Osq}>s#hZgw9m798o89sfCIM6@&yZDumQh)>`)d!dG89zVEj90=eBOBb`i`-0JmAQbL-F8|i1DwP2m}E5o!LBEfP(B7tvCd#6~^dFD_HQH4en%|Z?!Tzjyh5|rC>l4Ocg5!9%Yj9E_kPx?n~@+!}C*M2rsohBj`#tz}>rG2`ONGa0t_wYwyBa1$h*+3y#xr39=qLH#S}Tc>>#I6|iq1t5Y@~VHJ-luuy3#D2=p`SYR#OdzW391|MKEEyx+qISr_!buEsBYqR8yc24Yy07X5o26#5{l}wA6fMaWI&X*wopd^tNFFi~HPj!!#KbH?zf{Xoe=e1bVP-cjQK~;uypTd8SJ~J(~5E{SMz|J3k-p}-+k}tU`vmPqWL6GRn4lQ@dw=Td>gs(Lx4qC0`G1}OaJwSqih^lCA$><IEhjt==e*>(6<c1nq@@B^-$@01Q3T+lz*w*o@tdPb8K3rB@p7H-E+FY@3BGwX5A9*$((vZ76bQ|*`ta1!^>P|Q2{^hrs?Svsg3u+<xnn3$t*N^YFz{W2I6dl0C{e{?*p|V^|88Ov01o5zX7IKFW43l#x3ZgpnJ%pht(@x-xmz!Lo^4A6r3T#vzcFj%0M*Vo?UsETMOJO*SWr6s&?j*7>@y?b~Ln5a=v$E1GdV2hs(}XB-eLyrsl))*%7nHL*19BjtRB(D2`=*DpkASxtjdHfoiqvb+gHJxXBM{0b4V1v;4S#V=VXZN0EVat5!bKAr!1YlqSVARTNSj`9NE%1XsXE(C(G)&IGTM$qm9(!6g9kC#62B3-W{9K)z$jwZN1Yl!`nf13P+<a};5X7$adeIE>-O@L7^|sM`pD2_zInyK$z=QGHR1h;Xi`d^%YS^s$%vs+ue&)b6I=7&48_38IygBIU*s$AD<4$<F6K5~X_i=iAouK-u-eol$6k5+mMy|y<|iuV=D0FVU`TZj7TK)YPCef8$%8vY_JC%T&+|w5vRLh2GG0ZlThHY+nH?`wEX0Cg9#MH%R#oNf<W&ks@)^!Zd6HerjnP#AiX|#wm1<(G+5M#azyC<0*rV2{c8K1|QLfboQJ!u@lSJT6(3`69I!0f!HLhD;8;GdSZ!~b2U1oR@f6~LnKfGe_jA5mnZ0>m80l@?GBpE?P3>=$rg@~BzWKr!+6!ON3<zwWWHwQuj)^*f=-R03ZEcj0M$KMD#31|=9`(+I|n;dlFL0F#Qff4Zk<%l!scLKr1K=m(`&Sz)hDd5^1J*?t=k-lJ+I%^KvyHKi;aN9uElQRV0QIcZz2+e|Ze?5|+`^kbvfw1;o&xh^KOeUf*osOru!lr`%h8fOvFDf;;EEEG4Ji>U7%28A~O0vN7UNm`vqK6FElpYBA)Xu3jdT@*S%AiDLo!A&Oux^ig#rGQMI(MYroY|N8bA+Oqv_^<j-eLR6W2~CO54i0RnG(x~n;`i3wwfOldztrq;LIq&i2hcM+^_&Pf<8g0@s9FW&u*<VZ#Ff{yoA?4sJH89e7P;+vj=1DMRIssC0hcLt*BWMrcL7DfXb-<nket6N&<!$T8mtTRMf9wWvgMW*|hi<Fh*+2rl}BPJ=$|^&g7Uj@8bXz*5AqwGA%JQ(3yzI+gGO%&1SqsIiXn=A6)om{a7$z)kxX&u<iKp%5wG(j@?~><bS_=;{rpP_>^!pefu@T1y-s;)wi#Shx&g@+faAq5B}D7*dK}@2RC*#tFu!i{u++KeZ=3^L#x;5EKA$P57V)bB1j_~ot+=!^xlPobqC-qmqyaH@qc~7*u~Da-=|Y~lqB$qsLhxzxrRmYdJMbQ=){0Vz@;j0Po`!VYNe<r@ylPYzC49!okN)1BQ7pPT}dX<6HiF3Y(u%#R2-kclCQMwsPWxi`HB<$^`aNRW;orHj4`Sc4~{?7YfO9I52{Ccwj{n`WQG)wAZ2#w@%nMjl~yXD3eKlW&}gm^QtnkaampP=B)2=Zk22C`@PPHHqY1c!v_{;yL_AbQD=Ru=Z@pxkmsPn9l0O&@h@q{LTIr<cgUUcUPSj>_-^S%xggz#Wf7`l@@v`=D7Qu?7#tK8@es$Jovt*em4fGb~mCNoI1OeBJZ;<Dg;1TsBj6G%i6{0qPAth{4-`a7aFIO|eY7QcJBmBh<vVfebYXCtSU`iSqP_L7eNG}b2p*YGqh~JWInBpE9#(R8V9LD8=*;A_=|3IxwL-$I97oa?T+q#$37CKjc!6M4Ko3AQ}m2OQ}$B}>`d@^c<_9`aT$=Z?b88AV3&bymD?-DHqlvoyig|w4S6_oT?&t0ktstw^w&q3Do#!raUo>{_gv<9wFgw?R4G29-c-pd$oaZbx#+~t}pMZ?WK@f@Zj?00Wozx&q=$u2SEls83VhJD~0qJ^vM^B*EX&*)vS{Lbn%$>Z<EJ?aTp1l#B4l0mnT0e4C(88h=Do71SF40paD3!;LXRAAX%nHf<Dhp^(>3bo3y`K#HSrN3}t5r**9xbCa*3<8Ev<1dlz#dPV~B;i8GK`+N_dyQRwT3j~?zd;qy(gOs~?Ml&^3OrINY)KXO@Bf*FpECvdz|bEu5*TA^TIKcr%Rqf9ZZXE#1<G}iYO;<P6Bdy`uGOdIB&+>S(3xe_e|k~*AwxE6y<!AA+$+pLzE`bt3OqCQoas;ooQ!vtsTLyK)H&up!WYE1paN6|scALL^6dy*ZH)hGgt0`b1j){F^kpfar@*8ZGWSJMYsrZ=zGEw7`b*eFloNcNn4NB-R2!)TbWBz7NI58sS9}*<&N5HPuU9gahAr;hIfNFZYOx!ybxWp@@q^%|-2cWGOT6%}7ddz5p2sX8TEtN#11TyX@XQNXs*%t2XcB_-M@c<oYiV<FzSYh@n*yxS7UF~{O5<bZ1zP0(r<#%T&|AmQn4kM1wu4a7lJkA}C_AvGj6h|Xf={yrl_e48w^Tm<6EnR)PBU1;`|+W0xR+_f#1LZq9JS182+bsQm^DmcIEftiI?oI<Zimwxry6YoiWF`n-}irYW_gM`Q7$TDx4K@|k4qVbb{GE(R(^6g{pT<HC_us~0U*9&J)x`eoPsmY*Q3+;<<X=*=Kgr=n)|HR9EeQm{&=qAL}GpN{2GWGdJ9s@3}JvT(82L!E6YDC*6g?R*D6r6+c?a>z$1(7ku(S%&qUVV(RG5COur?y36hzKOR$pfq9FLE!Q&>1UA8Rq8{nsvC)8LlN{;&CxUo))j(WwJ3nUj9<$NdZM#y(uM;72q7Q67aKu7t3bny^<J3PZV<TX<p=qe}=OY*g~QZSwJrlgUx<caOSerhU8NCW&SG5uT5YKCSm8&^*fX?U3G7GXwG>f<pX6?c-i-P#ma6NzIu2#q8hPw!w>V3DY6Q!qR*73X6Pj%&3G8=ZmUM*M`{C(v+pzQI8K%4AFkXk3?>0D<f+f}D52zOgCjyc*P6-xeu9fQ(Jv&{v-<_Jd+&6kZ$VAXQrasH>nK{^x@dv{jv4g?*%_SY=mcUH<7iDZnQyX~Dt*jj?wllAdw+4eI2uy38L$Q1H3{hSQ|iT>nQ1>A`+2JyVH3Hk+HClvMmTOF?GgGPX%1!dx}Jf5;&RraWC}#+vVr+7^0{7oHe9=vLygXpvm+v5trQpe>A>*1jJXGR*IlfMIF@ZBhT9UfcY6;V?@x5P0HEbv0MaOt&@$A@qiz2V4{`PmVo?Y{Q0K6<QJfr#~#jVtI>>cT-Ln2Dq-oviZ^wNpAN&uOS<Hap&>FceWLG?a9F&E>PDM2~zrWoK~qL((|nJn+`KiBaHymr}yD@8{uMd$inQ|KO%=zD9bj<+9u^|h!1q?1%-UZ#G)@8LPISqWr-9c@*fb4DK<v?)?OlC;Uv^7=Ghsy-e>ibr<W1gcHu6otis`d*rx+4Pz&All*??1mAG5KV&M@Fa^vVILX=MBKCW_0B3IC-cV`U*AgFe(*|goy*y#3-p^(Wdm1g4-XH)7JtTtP2u%80FFNoobT?1QoqQx$RzaW*65E>47u};*GZ)6zmtY0WqfuC<PfSYz3U;eFvzg-3`xIGNV8AA9i9yeR}R2GDq<Aq1|&7d!*2&bj2CcZqc4-B4xJVYN^@r*g$1s4$h_l7aRZF{-|+cI=cKCZL=`Xf8@9T`1T|H#<JlF@-3?PwFAKw|^Z8$MOYrB{`(9MQYJ{<XrBtbaCTukAkq_L*ZK_F13uVZH`L$nKzSS-ghcO1E9Z&RTbXqX(rUibwO2kw`@Dc}I^OO*ZB%8(H(%dhtpOr(ri;*i&(KF8KCccDUD8vLW2hWItF63S3E0{zi*8gX_{9AxzE3r<d=15?34&v@g9o=XsFk)Af|PKfXf138?-&#1%+%Kft1f?BY6wMLwpD1R}rBCLCpJAd>}`mY;m4Rm$PG;_(_G4~4r7jx@kq-01T2VofU%ykW>A_jqw%m^p&QT)d&95eltK^0^q$N-wN31M&VzkFC=C>4h*qz^>~f+fIXdST~Ns4*;<RR#rUN4UL-fd6{UqO<Mlw6^6h5iVLgM)MRbHuADeAL(vGHX2O22$1lJZ6Ej8$NK)4P$Tzy)J6qt)ty0U1=_<C%sH|@(4I@r7*{iQcHaK4SSYg{xrNqT>-)Gt6=RUHC_5|3M6WXg=V%h?eGO_~Wf_>okAqZLiOZf^WaCRWInA1RG3g9hv>@-pkJJG)+7HIIcE`re>{h#1E3nRe(SQF1dwc3xg@kb$-L@cG(!}&vuKvgGyjKILem{hpwhPcYp5OkdCia=oK%ZLEN47Ur(T*D#&#?R3rfV4Jw^|4IM1kg|_0x^d+t8jzSr#qm590b_U1B_5~sccxPMz0#%hCm$p46aahx`?Yo0^~a8Vme*?VI^-{pG$`4b@&22!}~WuU1W_QPEuo_>%r#ks%x(Y^al(q3N%Kc{^CepKx5wsjqYn@1r4@`yfAHUcrv^vFJ3=D6V^&WCgg!J$T{-^X-j!gg=ou!b{TfMB^DOhjtV36sf=mLkMj~uM9~s{vb@inD0F+{|L-ig#v)#G{)$<<R`fbVDX+Nax2ZiU&BvOQn`|?&4gimNbkP}ZvA!zr;m3~eQII#RBQNXvu2B$fyF&3~RAmiB)I4azR&nAoHad}_=VLJzajDWUJRzDroz2pV#1vH~Ixy!HECUjY(Y$@xGccKNTJgeWx9vvLQxgy6dzCyW%XdZCg^Xsp{puAZ9E=03-A78gYsPrDp`~`PCAQl)$)5#D=)W=xihF@c)5eL!h^=F!VFrsLb!hS;YJm7|N;wN`YZg{WJ5Q(m<N}0+8-i3bjW~^4)JFj$Fu<3&B3N4Y7D{8*>V_H!i5g5h*C*->=D4av#mLK-qEbG~yBf%on(Za?sG1QBpu|ccfeq<>jY5k4mxd{)spw@t2$@2bG`^fw$_9JG)`BUh<x8<AxUy5t?p&+gttKP1Hwg`@oY%nWKM2-0EYMOIc@ZMwW=}K3n8qm`#$5qP<`}5KV5eMRE$aqU3U~w988-kdg8VwpR8lj2(KM?kM={7`>w*IaaVV600;*a%9X*E`9gGaF6DP-zkUfSym#8?cPM$ZIgUkHmMj3X9p&}{jzZc^3tEeKNS+@~3UOtE$F=AZuzQll8xRp<F?HW7geZ>-zdH>T~T-9=B$P(9YO^CSq89ESLNBO`NBm}q`j|gtZvhtSMdJ{v3)5OYqtX&DmI=@<1o*<7>((Sq4=XIG8D9M)zkeQdh-pbprXM}=N2Am`xiZNe<Q+!N{lGGF$l>`kFzF8wuaI@c77&!RXzWf&3gG7%(!kyDIV$0CM84^7Kd#Moq$EKAq^MNN5$6t`%#GgtZl8&?z1l5SO<8h$wz9{DLTs%%Mbz5mINnv;b8U%%s-%ySL(v`RpqAynVQqJXbS$O}2uYe2pHUw8f##C9b5kqHNa=mL!E$TvC*8yq^JVouqg5VVmQ0<?0aKS%>J6|uo+EDdiSXvhn#p$Em=0t$&mu-7UQ|CPwpdc`E@*fY&iMJeefelWv^dUZavBb(=Bm4Qzp<ykP6>jw@736E@(S$6X_g-nM(_uIH@7@SLo=_Y!)9X5#Z-TKMMJI7BWMr(lvWa7k_B2$J%&qP#t!@9IHc7U3s@uv$#E21SXVnlxEgv|0q`|HnG6_wYn+i1N-+d!6J><4_ZDN3Dg65~rETLj+uVpCUK#90`(~OzgsyM^wJXi73DhgmY+w=h|I_CtzL2TLxR5#^A26-^+O#B5UJ`Frv``Ts{O)tK}>&9dDkR|jSfc5V~R1-GkKj4LBo6W@KY&9NF0?2bdztaV{>%>6oJ03%VkptC?<!^xN9ib0zBAk=&_P2HsT}a1c1oTqBFvtLdH_?Z!=;)9~qJNVUL;GW}rRpWu7shQ09D?HJ`X@lRMf>OA9#_c-U<i-?dOzhNDi(>25h%q?0tJ{Eh?YlI{Qb+|J(#HnaCily=bVlynS_css04Muq3K{HT-w-lEY{uIo7-Z(=t}GWSSIPZ$WH>Nv%lAGNw!AhKUt!}Pr%qwY`T#UxBf%z_Z+7crFZw;dR#zst5j=U8<p}=GkN0ip!kDAcV_WiPTMBo90#>}97SC>BX=vw@t30r^)u9<TWii)U!Rop$0<;jPaG)7?EO8*m+C#mb%psbGq)$Zf}}*RuiK5BH$9C!_<fr(V4d@~WdY3bp2)e>c~>Or#zG!jaSC6uSV~ulbIgK6cjj5^8V@*xc$uksxPzsLcT}y_lM$l}PooIidhqO%>Kf(=(gcSmks?U8tmY83sFV;cq_o44St5siF@|emf$3%EB-SS!ynQ#^YY3dyF>$<DnL=<MED>O<<L7PujRp!JuLw_RfDbywPhzQz(zpC!LP?)?$1ofLBVcA2JcElY6oIv@r3X#`(g9j#m+)haZW{E}s6k<D!k*|P2ot<^SglTtk_r#RFV)&J7p~N0m7dNl+;Cj^8sfRQrZ;X{4yc0DNU!l#g*xKZOVdrf9q`p50LmDM`s=uBAsr<x6ZKOPU8Rs*6pUPo1kr-C1dObzUD9!S!sQ@W=rD`n`!b6>yX9_Di$424Qa?Sie{TgiS}v;Nfva|n<|FN?{u^DCzM55zFkrXj?|$C)Dr!~yE||>ZAgZ3kQqQH-i28=YU<k_xKdsgaq&q8UjnIP<P^Z;y=6&98rhQO$ZuHO@qGzM;j}{&|Z7A{MES4y0fC8O-bPO`02wj3Zcae6K37}DhnGO&xv1i1Sk_xyW7Ek*0+h|N{h9v=%*?GwPadGexErzqI_IU*kmx_K|dSY^$I{$xV_u9Y7&EX9+20Y#F_3RA0V%?~y1*i&#i{1ZX@c2Ew({Qa+%=`lLMPC1((NveF*SM)1r8P9_8lT@+#lR1L)>g~(3R}Nx+~)?o1w94Yg@qD+Jb=_c!u0e?9>aQwWn1t@oUq5gS(=yLg@BEI2s|&A9Mw{2;8X5Go60;OqABV;Op(A3mU=-5hAQ>%Mblt<@vS@ingm}t%EH8Y2nIZ*r_cDWfU1Bwp)&5V9SvHS&-!tvRhBN;FDyl!v9F?UY0zS8Ucdzc?y5k6lD-vu8^a$ES@Dg7$M@o_!S<#AG-^3e+j`(SVZJVTAlVoB`Vzw65k;7EJxDaV#Ea~KE}A%EuWM&)yRUcoEOT!woJ!zV{^OvINeESv?Fwt9#+wK<>wZhMMs6N+C@s+ozl_kjyF|!3d(V9ToA~yeAd?ReVJ>DH)!Y56S__V(G~v15r-M}z-a&hPF6K#6i-&7EjF~}mrf}N|qQWoE);{iz;hovj0-H)U@R@pDA*EF$$Ne&V@}zCiQS4TBGC~GVJXMSs6l6M~C`n}<UjR>Pnb|0z?(g~b^KKEcOlpmb+$dB;pR96c_{ssEyadv#NcktEV>$8)csnvDFfE>Vg~cs2D{BUECAhW}YB-2TZxgK|_GJW)evDm#>r9V1)AVe_p`6saiyCC-uZy-qy-JPv{bxv9((jbEpkrwZ9i;H#PSbb5+D~2Razk}RujWZxA)h`EM`GmPoPo|tXf!K1^&H>jCCmCO;(F)JW>oAqx)ZcdJg*npE}*S_kElNiBwIPyR7N~{xK)ceHQ4E0UT!W`^Y-ok&9(K(>kHzR=YJ%++Pa;KFIENYrJ3JGTY)fNZ{E^M{x)kvMYog?ohtIOHfseVY-QYOaykc-8c}QKife}zVKN>;<-Uuts(?oqj>Qk&cvZaVm3Ym~sHI0+T#wlGawp}%ZgcK6Rmdakj{yWno~XmQeqN7f!9@RKR)iZu%Np?l3gaDEq5-c#d?{-npb7&((=G;XjxerAF<ULiY=Afa>EF9JGBGQoE1&V2e^4cTW1f7$Ptna&TG@lLNaJq84mm+`L&YNBZ__y$=>C|5;33crp%#}^J!gWTVw%7sDuR$Eg6BXyqnyjA*?0b#ri(*PD^ed?g?z4TJrUkbI1*P*muT1sY#0IwK<DBCt*Lxz1BI|?LjJb=6y9BodDAC_(*nCkIuFh=#lX_^_5hOX2%kn;K^`bfR>pmHt*&+SJF&nm%tp-IJL`mC*Rrl@tDtDWeI5dfW(53|#Gk%zQw46ina>rd4z<#%EfbW~O=*lwqg)7TH`~&0&i|a?g8Wy}afwd+8#?%=dunq_l#Z+UB#7^DBXa~{Wsbn=nD|yYRn=gm;yCIbAq;AriT0Ae<PoVt3p%1yRK1`>ZZXg@HJ~e(a{;<Wwhq!(8-3tGVJ<<c503AUJ~s-Lx_<^300ih=n_9`tK_Y7l$Uy*!MNF|lo-pN1pAUb`g_0re$(3G7ZEsY;>z_l&t^h#bYy41-#KzBAtLSnyfP`ITQi5xrVC=w(yH|4I_kjg)<vFwEIN_-6<ZaarX?)&UxR56k@Fv6xCyE=(mDiaF1|$#SYV?BLrj`cN=US<!h(3;J78DgoE|&($@Xp6w{w&?1#!27jF3{bmtvNy{JE8&U64Vn#=V-cDyR4pZt~@z0>9cyDuwhF^XMR1~No;H#W;*H`*Shku1>Wb_qEi-5a?6ClZQYr1nN{pLHTV!l;Jse&q=<FmXi$0ZMW}QqSWo;6xb=xAd)I+EhArDDBBKqvC;(TAN4_JEI>*u^*G4QHFJXm&=uYAHj|m@8us#`&Th{Bl{rk&#nBT8n?*gWsci@;)Bo?$soib83Z$Gc!Ny}XoK{>ciMM8g_*b+DT!NX~@Yn#jR2F5}E6EB8sgvI87mpLD{ts%VV=lp}sO{f@Z9n#-K3rDPRgr#bjnQqWLcf4U7k)3aZjhS$$XS=HfZEJQ6k(l>iVB=LxF%SYbWYTYzAV)p2+Z~>=`1S~t#xRM!v%6P-xxRrES}*wlA0n=&s!3Ly6Pt7<Bh`EOshHxc<!kKxN0C-(T4DIfJIJS$H!_cB<@7@-$_>ft7_!TPLEb6cCS!&$Sgi#e?BLQFcumLH6cG@my2rPFX5TR6_;C4@{LQI#LnMI~8RwuXUeGp(HB|M>0xmi$$`uE6B+eQ(m@K{PXyZ(ifUW26|INthng4yz^L@Bf0b?t<32S`LivkrCcFT9~b6ns17}*M-?fYGq-FT4*QMLupw=rGQYwbyQK<RpI>3Y>E!zkBp5D=ZKCr?zR14GJ#3C*2k1}syqDY)og2KD#yVu=sR7^mRE`HXe=bw@>EFo6IJ*vYMs_!whmh~gLM6Z=NgsFBiu)KdiE_;C;8WG9c@ojT<CZR6ZFrjU8&d;v&G{vdpnuJIP;TyJB<+LB650`bb7m4KDge<>$W0v3=QCV8@B6#_jh`7)4Otx@mkifEu0LQ514va7LPD0Y<0<NP7}((mAU{q3gTe}~|L+lJq(ujtK;l77~ar97cE9iVMIw#GE+VQD3#`T?7B{Wh7zTh{lO=&F0)7FzrEP&C@%94HhF)a@*5ygLRlA^__#iOkLp(FkVXHMAb){8@w(!~^jNsa}B0c533;>rrtq9tPhFbETot1embW7$Rbdw(i2`ZD@!+T{^~*;3v?>6V~#8JR|nfN(j_@E-!+|QjSI3PGLI;ys^LU&%YWn5x<w57ld4!#r?P^M9)yp;S6~meyAf@`}IX3Zp+8<haDLDYu)mm4GHWIfUk!&)*#t0+-T;XGV+nbu`(lxKor5OZ-h+&4G0UM;~qbRG`S!#4WP{2M0HUY>p9=b!%twKjPqrv?Ff~@zy^+&Xug);TT$$(UvsryqAt!<!D%M04Q`VHfR&$g*`6u@cmH<FTMuj{$2ewC;(ZLgT*=M4Fe9ZGGS9;$32otnFT2FxebPnM`5r}+><j}<+8iAJ4AZ-PvvYuFOIRlpReht=x48ANh45N3|5n?S6Zj+<ML_8non?%mC_#xaw$<kF%z?G)6DQd#{|u5-N+!*s0W(E%hov#FtC&$zM3Y4E`wgalM&VI?gW|*HQ4Ti*g5^s7UG`H%iM&79q%wq0xI_`p=(T)899<7(uc$Bq;N+_6P>0IY`au>ewE0fkDa<`^K7gF6kAYecVcT+mvjH2$?`o(Ea+#iqY!o9r{5Bw)SKa@R)DC|LT9yqSlYl0q4yS5_HXl<=XtWGN7H3$E%>g(E^vy?@5f!{KFgi8~#mt<SrS2lx!YKhgdTIhLi8Z~DasZ>0){d^i!D*@pDpmEP7`arAT#|QK;6E#Tcr~C6HKT?x@L^WUDe1rUCuk<{Nh~yrjM+gDo|a$BJaB}abJodTI;g<lVKD=;0mR=rXh~Ei%TxNBg`p!GWz$~L0-BLazfmdRt$3YUB#od<IqTtFvuvBJ_y`mcPG!y-^U#`a1L+f<#WU=ts4GkHxgI9AU;UVr{><8g{s$F?6f<?+xh6(G&wAOaxbs2TUwJ_Bt>1MeeyrwnEX;^Mi0^=jtPC&t9(n`mHg2X0zzR(r=#X;Gv=)c_dM`Y{PN4QT&UM5234;Zjf5Y#&AmseFDBxCnHNiF2d#lxs^K(aIlH_4=u%1j-)Z7LB67Yext}=<J`<Vtx0swtyF|(6IaJ;;x;AJ?PW`qVO)aid0xWr3_XeBWg^m(*Lu4t>R)XXfJcq%Q=>Wq6Wq6~@Kk|{3JsG?kmz-AA}p%BY&jTaZUwvnRhAG3wTX;bN)2@(zJGoTW1C##h5_F)4ouJKi_UgsDpcu60l7)O}yBo8a40uAn@9jNe$nt=S^s?)rEBPpr7U?gep&u|+!{=%%7Wlvec`_}nDPzl|2R<aOh)n8<D1g{UBN^YGL#HTXIBAYt@DFO0EDMt#TC^e-q_41O^F}7ahK?TXb$3dOnV>9LB>}XQ#F}7@3npe3}q}-|Dp0FXRkcaZfX;sm(p&Y^_{bO$f-lz78T5k#(ELM;(o;r~SVVT;fZ69g$0N$l8?6;%L9|nZXPgzc`?g%8u#vu%%{0X>t$!V(U-`e)}tz}<AjMT_bL1*l@WK`Nsm%;wkewd;kSRj@y+6ch>bUf$?v0!^$QUB$zb({r;+oyEq*lL*8rx+e$PTVMUNsCo^vo5V~{MD7#G}UQcBUG<#>!Ke3WTJbxk!Xl^mc2DVxL;`wa}5r(lQJL54vO=PrvgY>3v4D3T%kEH<U|-uoL2U_+epP}BnG=VdPp_PdxX7Aj2iqP%Vf6xBg^_kx4$muHX=~5M|uNUOnaJQHPh;zR3aL8dr8GibC5H&H-03hc`41tu#Z%KCUIRwaVIa@=d?^hIxPWu%5Ce9Er+6qo#niq`x%lM&{@l|3$K<E1a|?#Sx0RUvnsx5dyTLe!cSiZNQ9PDPUU$<#OP~zP&)yoxHEJULGOyyj~P74_GOI4YjZ;ovg{eK;IGk~!9ga=7%>J&OYt+zcn_n@Pjj)5W0@q4p>w6NxN<Y?bKtd?CO<6;iEkD9VEwtUpm`7sL&V8}4{jx37tJQHt`;~-S}91U0rUVC4G4!8JOjW<a*eFiqIRMJq!(zk+?PcG8T6w%IwRiNS?p~ZQ=XBV9s|#(cUNG;k%{P^mY2nuKT~0ph#cgLDB!l|o^-B40?k}!R(dO&9*q!z_gh9-WV#YDH26td<XZc=Z)e|rI;tkm)K<~iqSVEDnA0C>)6t%I{z4}iJ^5(iQ(F)v-}TNbJs@emLxc!$L2qYBV3i%3K$JEp_3t`>9xjzD?FBW{I?)$6fuMU93R37{+oBX5>ft6LzhFVBF39<T7wY<Mv)CK;J@forqn8*h;gQ9YI<-4{wb-VAV`jZJfd*Hxtvo;wnaFVYQWVC&a)?ZsY&o`<Q(YZRD5vfG&{Ao3VZ?P@yeF2$++qg5ljOR0Rquf5SD&16;2R&MRIabh(s)owV4fxeoK+)D106E83%r40O4nnHvjV9%%b3m7N^j@h5CTDs|L5AD73T=3j~!D={apPq`pbi$)eqQ+qbqz!Z1$z;K%zTy$$A%CQt!L;_TtokN&4CLt`j8>4SJqnM7*(5rk3OJ_7pfjJJ2;(U~|DdbGvK~812*&yRS){Ts#5-t8qxF7-BRmzrW1}x?(d{n6nBC!*EpK8lkB}d>9Fg0r{N~Rj*?04TioMXeV%0gKeSZC%0t|WxiVKAOT@>d3tVrIfQTP21FIp0X!EcDT*olrjCQsl0u<-7P2X;Q6KqH(&v%Ty$0Smd2+9SO7d`Z;4m`5i&1`!G-pjc)dQhcbFoneZfWB@$CtKxa3w&a@3nSkwpJ87u2}TxsmucAU^Zenn_&QVB@Xru4R8^itI*~Li6cL#u~VbBVE9}X`t`0tk-p-IR~Zk7yfnwyfYpRFJ{X*>@Rz|+QPR-G2uwADwEW*X@ic$tY}XU!<bzeLXUe<R27VBtvF9}iu)tN}dWFg^IP$O}&qc_IxIZ*|yo5~SqNl?EpSr_e?ZxL%nP9IAQG1F<;DlCs(Iif6@v8R%#n-yih=9TxCUIdAjj$%NuSf7AH9SCC+`>hwy9Hady*K92i_sls6TH6dP}lMiNArNfYGmfV+B}_+6`G)i9%QiU%wI-~=E0M(6+N2nZGPf~RcPBrs_ufp3~aV*NotSKW@<VSBCNjh=>o}q9Ac!y5=w(^L-IK6T?OCu7s!*{La0rpJ4S%%S;y1?C3pn_`Gv4LmIq-FY%8X;XcdqqbSTidvtIa)=g^#=-A-wlDW=PgTb0yeAu&pDu#Z#e?tJ0d0MJ2P-MnkVHW}d@>996!?lYJMWw>ZqQ?pvRa*}<HVI?RTIr?>AgF8_@TJiKBiyp~eNO0>|>)HF<A<27|Y8a8AZ<LzOR}Qg5`X|X4-%`4_-jlZwTmy8wo8}oU!h>W|ZC+atKisrApAMTeLxlc%aF{{Dw!AQW_%b;-<sQv0lHclo|9-IoE?YS?eJZ!dgCv7{Fu;VFMCnDg%)dNUysZM+VPR{fv{DBtI9c{&Zje*qa)iK!+-2WsU#J3PS84Q9bTG|Yl6}V$(BYv-tfFT5l4m`niM>JAfz14!)&hz{%qGEeK?Hovy+WYK{A(w)iPCaq(rBm%PDbZ-h9X^EW3qog)zp*(K8|h^Ad#_Qg-!C=7n*;9I{*T9OUXfD`<Koiji(*|dpW>mR!$fU9}k(mfq%>8jGI!jXo~mNX6F_MW!hkcp}LmaYNWtE*j!%vv80&qFGHO;XTdxpK1FWVOPT3mf}*^hB`GpWF%FlKi(kb3b|0m$_#oC21DD3)qvV|p9K18&s5Dnl_V^La=(U6P^4q$93+A!tmO(+C2{yV{IH_Z*cde!aNtXhPiC2)k29$U9600JxK`=k06Hai2h>8yabPJezj9pTBDx+ob5`$ZhYux<id<QV^x`Efi6IY3B|09Sb7nx@Dw?=g7u@<RZ8*&>7I-j8>o8B=RQJ50@o|CnAJm_k`Uq5cAEHkRCwRYvm=U}<_tQFo}!(G6k38hK<0!}IHAD05DJ;Apf2<VuyG?DR8se%(Zy->o5XOsAxmwklR)PZ_rO~Xw{A?KI?lz}rqlIbWMsu{dlLU2>;_Ivb~Jl=V!^@(o0_|vz9q8h>HS1<aWd|D<zBxx4b_h(6T^9D24Y@Gp)t@dEHTEexnO4N*~nKb$YY+lKU0YHHyc)T3b*Qq3qnbWY~xs5!79)RKknwbe@goM~@iRUWdBu%0CJv}uG89L(VKj;^gW9Xo8;bM=bs0#Ubqc6v<hQop5s+fx5BBTR{x}w&HNX3dl>`)l}hAOV2@Vx;gc?Q~@IL2zlPMrh5vhgV@W+%K)R$Ar)9-#0<gN$S}2C@(`QsNHp3wc8H6@l&)pppi`7kT{-u!vQxHliFN<4GJ*@~SlY+cCt<@CKR!-7_G`U8Li`8S2y6XSY7rwN0KjcBMRT#?AkY8F$~W)_E|o1Bd6+%2@FT=4Au(SV1RxNBC9Mr6J!rI$__{Xj9qO@1=In^0H3BeyI5>sS+r`jA5-j3hw18?*g9*4jc8EksNL1Z5TjweJu2{*|xq%m+&C=v&dg_ry#JIEbB#oaP8Uah-Zw<jkEaxIFV~*h!TV!J=v(t0_sWZ?7IZne3KDOJbQRxnboWG$ulm-3KK{YoqqBI>2>mK$Ut^MV%<gaqo7oe;c-C*9M$jh?AFeZ)oI_4nni0-pRZF0GvLDHq;WvamMlS2wSg24C?KbfMv~>f`l>qWm;XX^wFn#u1>+@M@ji7%fJgT`sxjFDS5Z=DVmJ`CUA6NW!WqD-tqxAw3~Pj>7TX1{lC<pm_cl_1pR>jR-H}oZk~?Zj2U&)ZlF-*aMEMC=7`I2stSh7?T=_OUPW~>M&LKm~Q<8V3F0<;)pe(!T>{GC?@W|6pcp)c7rVl08Y9)8Mzf?r`D_{u2%vE?FAA5?smw-7^f%<k>#y~`HK@iqND4`#2Au1_AY?%9jwLC;%RNsQntqsu7wK}nFwG2B~VXK(*)sFLV&rqNRyeU;aTOdH<NU0@DXfJ~2x-pw*b%KUP7$q~9)hzAOPPVL7gDpUypfPTb6Q_bdeWE5cE8q_Krr?|I)SXG4SW}C`?0y{vc6a|0$z`<xOMLue@(Z*3StVk@af$UQF1|9akMvE7iq5%Zkn5VF>XeH3RZvoTgZY#^D`~fQKkC}baBI1XIaNOZy%DoZ8Wv~c`n(LOl;1jUYSB^Nek%+Z+EIqd3sX|go7cc_rDVO%XW;JQ29R|$#8X_lkjM8^dtLT<t$(}N*w;?VA8hUGk0w1kJaB(lKRO^U;F1dkxIejpP`*}AtW)AR_m@g4Pp{7Xg`bAeg`7v!WFJeTgaPeQh!qMrgW)allOR<xo`_zvj}Tbj69h_MVE4;ugb1XHl+3%Xg(f6a&Xv@BRTL#j{3!E_aDqVSgTW6NrMYx;BKic-oNZ=~W7Y~DPsReJXfI7|$i<w7xB2uCwI~CY@IXkKURREL2ZxEBA;dlLcJEBsPm~xE)AECDbOzz==MVv1V3n0OB?TS0A48F^lYLmUFvl27`5oHqlrr5_D*05CpEMl{q`Lj4FgsBLCzJq@N^#dNE{3Pd2ZpDM74B>+wz~lxdOqgXiJBD6*V7FEE`Y4=pc`bmc~>EvzOob_82Aj=_V^n*@q*aQ-C$VMNDv)@dOmvT4uWn1es=uAE$7L-mJlU@p+vdn*^|phMrXXAH3;784H4zh8QlSpFd)izRG=k>*@jrdvWg!{Zix4|Lou0!N9(5~lGDop32-c3>c_s5tk3Eh`NoTt)+i-z=Utwe*$E6aD%%Q-$;0Q+&H*hWB~lx?>tpEXcU^%_{5R|wyuT9lf5M@&W5THwpprfV8P#Z3N}wH@)N5W=N8l08cVlTge$uFI%d4)#r(%LMap4VEG2j}^!zLT!%MRc!N;Y(&42DN<W<8j#hUP9;&CXBt1u6T-BlwVih<}1)Ky^ce0YoBvhu=lzJKmBN$S8>~MrdsAm?ak38N>aw?QV0~KbHIMM$X7E{2|EAoaobW0Sa<2AaBeen=8^2Z+22dM0+r)Wu|{1tAY!~f_C%2*a+Vz5pFdTeTy5~VKLy8sz-oSBfOdb@*H;z%F|cJEQ=#-X{rS@V0sb9v04S-&RSVqD-)dR&_R4rM4bx=BzBiw`sPtBM6xz;p#y_!EMm$b)VDqV<pKDaiZnOQNms1j2hU+x?yx{%@ooR`f}ldbB$rW!1V&GHS`THGSrHPFT7Cg}4Y;56S!8N_6Aj90Q-j)Y6`+3g%X;5H(gU{fqAqI71X6ScK;;7G`$elVz+!L>oyZN9r`%B7UcYUQ#Zwd9X;Mm>HRueZYh4yh->k>=jaE-+9`pkpnS*TiN6+kqs7_Z1TO!U3T@JQ{K*1sQkbB=5Qi)X5;ORL64~Jf*aK}o+yYz8YV;|l?ODKRvLv7?NN{o7=BBYTc0=o$7sC6*N=bywxIrRQNf&zH}L~sYPbZYn&P+vZP$^hXr4i3*7xYkx67X{!So$PbvOLq({zKKpIEBPX5{}zGPFYv8*5U%xHgI2*{RUHxLgLQ5X2&%rAFI~*@lB`CpUev@e@jx}2<q*dnmhms~xX!ILwid(`K^e+>S@&si`bw7>X?=o>W@(OHany|pgan~3Oufq-1j(YF67<&Hav>F5-}ogA=-(xoYrJd7wRHx<WR21ig57;^)CxM2tOXpx<NXIIs>Z`=WetP(uAZK93gz_lCmC?@xM5qO;Sn-ow(y(SXAkc&rPb~2f+Z+U!}moZ%R>3#z^x#O4b8Yt|BNfk9AT1ygx38KS2n*x+vZQDq<u@d{15gG@T1<~=C2K;PNY`}BC}0<CA94jjVVIwMEu$+X3}T&tzbG$k3z2C_hay|PnnOA&(xLT(ScTd^3br!%YSNLD-}>MUSQMG3Qh4F(OVQi4V3mzza<Ec@#C9Dt?NryxFZbskh{d{L8X734P2t_Tr_CGV<B4)b)9Y(DPk<}SOfVW^|1&(4aBR!<Jh?5JlxnQ=dpgp^)T!p*%Lf$M#h*F#rFaFR?rYT;F3%S=o3$;K~)t!!At@jTJvVABWtM?7Yz^56issC4qiAykh7FMZ@HzEDMd;)1gHKsGt98@7%v0?0sR2*0Gw-X-gA3@$?dwI@43K=7qz;`@WIM@Ap!|HrThsSH5nQ4)Izh^Kz*Z<MYK2&w5p(Xla-^CId}lkwMOr(0)&hwR1{o@YQgf)4faAQZ4+#v!}Kk72?{=?{pv2I?QF)&32j!+R$H6fEVp_6pO(I~vf2b9O@4D!R=HWbZ8#es4}p&{)Ga5B#z27dc})bY1b8h68lFc7yL{;2ild2z@AtG)yxX~qzFMt(u2!p+W?I{jx@=Oal%Z0oFeMdV)MY*BsJG*k&e`?*<&58y%w@GaXl_kJqw;x|E{&E;trUz_%e_nDpo8jU8T>fF>2w~Q|CUykTf8K`SPhs+$3O?uR7`1TY;06O@dJ9->nITfL`3>asmlZ6WTx!NE;%YUm$Nc$o+6F`>h<ficCzjGtZcX1TSF4My-CHSvPrplq}x?ZSaBKaM~n*z1*6U_dQ4;UxA7Q&-k{PL@~_Bi<hmM(#1Vx$o&p~Pqy?JHH(Pf8rVmqzE6M-xZrVC6&z}8~I(3tm<~Hfcp59bVvuT?;+LgFErK$R+Wg;C^=W^WxCJqcnW;StX!@(iZ$Mcoar|<eeo{mTJkw6MUbMoJJcjxXt$tVGK+`{s?x)3X$_M0-*p~%U|8-3a%Wb|28QYAgvM=Bq$bP~dSKPft8yOkU$Af(uc!BY3}#h9}bs)fPR>0Ze9OIcbirg+%fg2E_Ji!tL_w!_uxO%g!J8W~}61_Dwx&7BFSXcWkvcQNcfZArhoI!(~^pSjJobwA~|{JEsh{^rm3@UQ*9`E%Cozc1A9J*nG`O}6gp)3W52H}^i>OI*9$Y`fV0Ro|3r$?Nq(N>Jlu^?5t&!uj{b*8*joo{1S?BMf>*A7*{IGKGDR#I*+5DvKYgm*-uR>;hAqMN@<@V?`E=a$hC)zWCE{gglyyG5op~#`oTPL7XcazB!dXH5!!ZmO*7nEBv3(O8--b2v!LiwO(E-&xQP2eHX(SgcJ;-O4w)x)FK871{B%_jGeQezMax`&-(A)?6#$)lybjWZa%crQs~bT^Z$$m@-2NRtvi)9fJy~NIxi~l(Ewx^Lh{}f2WnZ#LYB?RNDgN?%-gj!18IyrKw}p1_(F{_4rGs29&=Eo4tBG9p$5xLBf)Uuhc*Ty2ZCfWjZ>t^E^Dlf$Vjw{K|_nNOLkQbI({z+8_?nDN?0>-jHLLIJ>U+HgYSB*(LgY&6A`>D5)Z9%7|n#bmYBI*zONTsS}SI))0UHx6OWS7=Ct96naDDMS|IYqOaOSvh#9}35Q**G9N>r)WIzZuQuh61G<3t^x*Q^w@vOueCrtnp0h2HQ6c`i<MbdyY7D=Kwj01lew`zw}F?efTyD*ZS64(K$QzY0J821fgKD$_~7gjN3+&4VXT_FG#n(o8c&f?_k)R;Q_D)qlMAUnsD4O~QaZRFE163E8xDTfdj_!8Mt05|u6hf@ukLXU>gGL5yv_(ai~-pvh##QF}z4GB)7PlyW?tJC~B{g@Ozd?A_#WEG6xnXK`HGL_k498uAbWoWt2W2>EIZNeehTvG}ENUS5Og2hNGuOcuYQs_%riAeYwZIF4nx4ES`rb9L%o;$ur{wEa=PBd{ZM)rz4f<dEsaNmLkvVRw3Cx$!rKV`-<;XPrEk6i$29J<Fkp;ZYFJf!oKroPTm<Snd$MM?%ZhL<~WZ*svt(2-E4D7>>_4T+*?y~+Ilj0c(z(tT}|!SKR$cAOWQngtFB-y4md+<Oj03k@1Lhrr>EYI$>uSEW<=SKmWJZ5p2OA4t(|Oo!-uN?hOLu^Ofq(r^(|S+4v}lbkHq>ixN*Jr60Z9N~t{;V>R&_1_oy+B5BW;wJfSO+lTX1@-r3ksCBz|IBrdiMII1Cph1|8)>a@#Faxxq&Xu_2He67FdDjJdikCwM7}OB<4{nZ;qLg42=`7+E!VPuYmMUlzfk-dQ&qy(BWX{foe~eQ^lFWSVu^9QmQRb$AN&|aVFQPZ*oyfR$r@fziy^%1Cu*j^Q=RCf$HiVxGztzAlK&U~BROG$B|W)m4`<ZSDvrN0Jb+)}k=ou%I+!9reJxev(gpp1<jyrI%wMc)5f*x5*JlWhC(vSPnf`ICROdOv)~x#xv10ciTbN3db490lu_1~6@HWY?Ye&VS7$U1`>wXW-Q1CVr4(S72NdqV75mOc)6?M86-DkZIW9v|Ayx%kcLntVvY0IwQNCf2w2E?Ezw(`p+)urUJ+Mad*9@I`*D<`Zl#SwaKuD;wxl)U2_XN{nJp{rNPgzA&$EJqC7I%%H3qR=_}Q{^qWO9i$BJ;AFrNm=9Mo93I0TO75qL7BZM@{Fy6s;c6$fSS&|nC&Wl@SB55rCU9$VsNw+gE{ILS-OSR0z)q{se4pfUTG(N%hTP-dVLmm`qO(w*NgS>j{|#ZL=nmp*24T}gjBZNq+ZuiB9MsiCq47X<_Wk(Wm&*VN`)<vX+A|UBg16|?^T|x=o@4Nw){R~Y1qGo>2dNENKwsnPKE5Z9^f#%JRx}V0Q9qHXkEKg?u8my^;R^AvjP)GnrbQq42gJCGsfnZk2a1h7KZxt@FKs8KqLBHoE~ULXm4G^*l<B;ffVR9#f8Hm$XF{h3tVcUNoy-H@>4q*{L<&jqZ~`=_dADZVTd<huvDe-;ktWcAQKt-;M-BWrJ+?|XaaO8XDbdT`i!iO>+^NZpe2MF(7Lbyvr$lt7&U|6Eq`;c<F>oBz>x99W5|Zu-9JJLU4_Pn_fW@nAVSq2-JJ6(e_M9@8W>NF^}aMs8^oQAs(~*YznG>m^tlY@ofV730{xHlB3qYA2aurqu0ZXd7G6Tc61%;j8=te39Wk8F1){QBiLZU`WW(tws{^$0Jh`Uu0;T88o5ZU05<hMWl1ZR~acPHZlZ%d76IEgEkkZ+eR9W-c_iD2xjry?-=kr`)Ge*|ttcvjrU>`ox`PEZGxUq^=I9o;6#qFLkv^1om;q)|wUv3U|j*MjwI&;ioWcmY6wr-OMyKCroV$c8$6oJ81kGMyV)hnGfxScFa2vxk|`fUsFjT3=$Pdeq72<i-uh#FJQC>{DkVNC);EvFdfa_tqjo<Su~9a{T4wwe5C8Pl!$f)zQQQV@(FL91))HpHV8wv@Vn^bu=IY}%^BnljRY+RP?(toUw?YM*1;o7J0GF~#-|s)?HTe>?JTf^{qexF*&ZneiL~ZIs1bOsY}PlYp@FBUxQC36NteV%wk6lk=$0==j=ay_oilBNN@}lg<v%)H0HOWkxp@q$-*PKY0+&q?*>a<lo8bsSs*mFF?>Z8)*Cl41oiCJX6(=8Yf~`@`#m#YqOZOPj6)!x2OrraP&c)@fw}U1!NQ)6Jr}S!w^~brT))%OCp9&R*KpbJ3IZITa*(CKvI$IJ32UjWTZFM+@dbK%8mkkLD9A+t}jCTJ7%==(Q*4#8w#;e)lKzyY`!Dtc59pa8*lEVOz8S{A#Eo7*u7GSww-I7!`KJAQ4O?t^*L@XIXKQCUT^d8h0MKDl_x$!b9gd5H{|%{)z(I9<4<F_9SY`uhx)7SX@{}#linNOne7`UTv_jQg65syNo78aI1l?jHHN+HoB_HpO~Ju$jKWixV4-nID-*FNW)Bp`3i{582l)4)Ev|*eXrB!7>n@9y?%m_@aUbzajs4y|eDOUqgjtWKPRodw7P7ajJs;#u>=U|7S@5#Ke%wqSq-D65AKtm??dYy2Il!7jW4Ym#TrnJn<*VtbuBqGw5@_H_Bl{^O1G*GA2VS<Qha0Ejtwn5T1ac<r!Vl~f1Z@-Qh}<2sxpp0vS@f`1Fi><cVPn=TCxEtLs|ELgw2wKJh%BYq4ITSgN_e=MRE94Jga0~;);cvfTw*qO+l-ar`dCL@q!ez@kndRuB$as=fB1<o^>40W!r;w6az@k1Zc_Vsyq27hGG?{yEYO6YOWlLvtV%(Ts+t2`eLI9F^!0Ofz=WigZJB=|Ej&{JFE2KAdA<pBf~8FOx^*`Ncz*{tc;-(T=pPm&B3m_i$P#=PCWb7OYP<EbwCeeF;ui9$3KT;9s1%ah(@0)dtNgEoe!sr2o@ddWS&FApH32ydEaxB$Cj1UvA8NKF<ex1`3(t)IV*4VMG|sKv(q30bp@)#d=1BF*30%7-J^?G#i>9luh6LNnyHUO9Q4)$s#AJBl^F;OaSkwyhA2DA6fR;u@=(Ufvl*fQ>)~emZ8k!RfdBO^dh>RcnDiEnqsR?91ru%tf0M6pSgbRM0_Yx+-Pl0n~3RnjzHkmiq%wqkk_c6)`Nx@B+VTovTog2po7jQMPk6SxAfkHfvTMt3=LDpb0z$dsIFUPCPERm@gmxRFUk#>7w07;G35z{0FckZ#X^AjCPV#k3=uDuD&Ll->0qV!oNgfx}ZZDA5ztlNh;?a=WOC=hNqo<2lpxQGCUS*_{g6Ey&(MMU9dVP?j5<PP|cOj#$`THOq&M7pfX+*I=-g{j1V5Oef{#Kk%YG)QE}l)3F9WqTVXz7c?9nbJtr3JrD8<KbAlafR`GPqpmpwRm_sS%rHIy-IUOD7hbJU5R3;;U-Lm!i^5L0<xz#(+M(y{&rJX3;=~8I1gP+AOIt+wWa>d$czm0T|kz$wHu;knqMVaZ1q|tU9^~7IiQ#YHAmrdGq_j5SG$KyBzf9<5hmOQjPaoq#DYPI^cwwiB&Z~-tJVd<zQZ9jz{PQaoVQy<P3WMuGKWnh;Yr0<2%paBH{lpEws*AoXYHi7MQ|oIo!C9}`Q#%TrfLjoUwA~UrDqAFdWbr2J)t%zLyuI?zWD7*^bF|H$wyaGv3$zHVvMSR#cz3OLa%VJJOzcpFjS!exs5$Y?y#S#qmWRz3K{XmvPNk1=TJ2baG@V)1pg1Icc9VV8%UNQE+H|nlh~|~qELjN(_ie=03v{z_k%jxSyqlhwU@xf|HrqY#ooy@%%ZlZ+LZZx0;_bS<J$B}reHHeq_?^XhRHX#lG)qT-nxS~!-}?P_-3!Hg7k9w*-NEAyaZ#Q9>?)_Wk&M&gW9&c4ODY1Hmp|b9pXW7c3FSyJgz{L;BQzM?KULsr3xpfWk|8R%|<G}Vk^TT%q65C`?Xk~BnIWtgDCAGxtAVu>Jgz=v-eE5TRhEo{Xy~K2v}EOzEmqlIcfc)*+0Rt0~}z0!+Ub1E~2+xT8oAqiKlnXTEdO37`~p=5a4@Pgt9+KhJCI(tIjypX2<`kBDwBzV5*+K{5r*LFSBt?MH5dW<4Q|;|Amy0>BwD!8O!ij!PO+&>-IyMrmpJ^E1w>KhnoJ&(J!&W=B=bk`MMGVeLy^)2KGIQ76mzBv`vHd>f@<T^L+(>lq&A00<loqxSG<Z$k~r=WK^24O<xJYzMEiTMaBypn|Jj6kp&>8*9%V`%^={S82;*?69wUIfXA4krA2H_L%?4FR%n$9kn^cZ&mx+Gwy6bWg@%+wv?!LO5TL1)MbM_nrzH;KDhd_I81a~fxYx4Tep}+$T-(_BYee+9&;&;VX4ralfG$#JWwiPlB28yC)H2Ssys`!H;9{UxlMRDl(Gt%801)XqswI2X=>z-J9wj-bf!pGG0tLxq?+RyO_?Chi{^2YLXm>#$huXU+5rpBkHf5ChbpjZzH~1==JtoK)e%ImR*mwwV8I-oMdbU!mo4Y(~h@us9y`p*-sFPAT_j1{uPY$hY5Q4wvl1%=*Icy5O+;6Y*i;TF$9@jx<+!~5W12j-mRasV+`q0`8@psS?%&$lb0mO!iLOS^`dr4!aOVjDvYZ;my$r=tc<4nDfpc~a#5^%*x2+<v0u>JX^=g`TsYl^*PH4eP_m)z~-T;a4(je~wR(Vu5PuEIuMX>1!oU})d&t~g=nsR08aC9Wfk&^#ysLnw4nA;VuvFPsvAB8yS2v{jT|nPRT@kjg%{_r4A+!U6hCN3q)nA{_VTuXk;-N{NNY42kO}lpWylGHBu3=?m$3!Gbq(yH5X=#=@umX$s8(!r&h|6beTZW|jI_{H*)hN)`oeg(OO?gRKfg#KM@LEEY0Y7`ITRDjrit0peHeU|Ewqrm>G3U>SH<RBqtTJf;*eG8lR4R^Yj<pk1^_l9b%A6pVbED_FUR0lxs5>1m3SI1rp;=uPVC0!c6#A1)8UMXsQHrrri)XkKKPb!~`34Kmi1OKdwfA3O4lh%FmHsK+ZMzIss*6JRd`wna!&*`F%^O#eNzW=$4malXn>e1D{!dQI{8U>-i0st%w$_<U&N{wMq?SS{D2$;hFRtoXBYHg+9(m;Fqb9TI!mW^~M%SJl2oUObs5fL2~mouwT41+k~>tSJ}oO01N0g~G6!&_#QCE;VM+RMg0%3rMpKAc{RgC~v8ZD#Ujn-7|?^utgre@>l`R&SxR3tYl=XwZZGDXmHouOb^%gX>FHM={m#)l^-dvK}V}k^v?t$y9PR84*JUt2xxOO=^vB!<HkLRaCy4aD=)nd@F<`=qIsT|=_6OJ$CV>%o+e!?Gd*6Eg49rF+0>8<RVA9qKso2~k;!+e{O|6?BRNm21Y>4Fl!z{{19f`{>oJBHC+-GRdIN=B3aVcY3sj1zosZRz(st+d=M`|9vdg2EA}?USW?cZ`w1T^AwY5cpdxYKz$7H}E^lpeNdDY;$(^P=C!h;dQX*98JPWdP9F4{T<s_@|q7SL1jjEtb<8Ls`(6-lK|eK<M95>(=41)9kqw<%JihiDuap`z#%sSYq9OeRYm53o=hyE(ddu6pyN`9s%_AqL7Y5qs*G&(uasX{aB4+}q$|f^fp(fI?;hnCn9ZKz;OPeYkb}Ls@<-@h9vs(%n1LlCU2*T|ytST(tlx5U|J@$Ds(0@ki7q=dtCQD@Aey0YRFAMXkMp_j&Q9lPPd60P07?UXS`@Kl&8gyN7nt?L-MDlpQ4`eb%qOB-MD8Pb@}O59hPvHMeVloPnhfA619PJIfb<J)R5TNBzR4Dk=7`+Xt~-7&rN8{Kw7OGS+re*4{3o7M|(xsdspu>uw_!rLy#_kY*%<_!f-MPF{V9SgCeh_C-mIE3G_(*Z@<I!S$5Sw#w;MWJaj8O73Caf(y;eY|8`7bCFgmBf5|PWoYJp>@g2;WN@a+v0?6Fj1%btjam5xAV?vwgTq)Zrb@&`D|=cZ*`qXh9PjeSMhN}*6xa>mMK)eabE5N`(?b>$|1C-t2P^bupmQm>_hCyFVMNXj_ezV{!Z|GLvQ(5pg{UO030FmnaUhssQ?ik$0P}zWML-GA{6yk^)_Iq}fX^}>9DKdwS_?g6HT({%pZ^LYiM?fmy(&v{JTdCSx+Ns_MeX6?q`Np7N$shnrWXprNwiY*62Hd!>!^Jub!IY!=lWQTai8?!;)lA%{ri}o!&G67rnbb8GR(<BC;2?uMw?NW($Xyd<7g=ejQ-G-G|Q3YoJ;{<ekpkGtQc5lrbFrgxSgRWJcN|5r_3l=GPln6HizZD@Go(nig0`lkh6cX^ACt)#_r2UTfyNY?Wcb;moufU9@EVQYTx155p^=IHZTf{kHuf*VAv^}<mjeyhmbKn;^elB5zq97PBPqm(1HtZ<SnlI(+OGi^$ZypLeG-R7hh1aLO3gp<*IAC=2`(Z*&S(l&W}`LjF5_h-;~M={daqm61Zs5yCO>zL$?FjhBpk*P<j)OtwnoHeb(Y4dm79R!Q@_lMvUOciRqol$cL6ia;NTq+p@&#^mF_-xVw@#NrnpaThWf39<PaD)TB}kS7v2xFAy=*`U|)QviwgT@aIod(XiiRv$P^Ou|@~l2Ru}i4TKv%BNYeb9v*<Vjbta>O9+Y6BlX><5?`(;93TgOU~#(Hg9V<54Q@RgqV2V2S^Tl6H$?G{D~b`4OaS~H(z0U05SzjS7hPiEpXBd6xiMzT5N#U_Q(s8v*Zy)oj^eFp6}F9z5U)weJv5&!Ts64*u+e6os9KrM-$_bV*@IV_Pm9SnyDJp+>xcnxpCI^iTUry-P|~@;hx>P+8bP`ffyIBdoD*xZJ~tUsB4FSGM+dzINV~Qd@J4}TWh(tfa@^JEgKYxHv4TGmv(iwe9BT>)H2cBqgZcN$Y%172AMPF6vCs!FN|F{a6TiX$KBp}CHNfnqYrVR)YZ=T@vJ5Y@C%0~~au);wDnN)IwXCFq1^6yk?7_miHT=uj^@AfZ=lv5lVp}hL%ztPVQLJ2%GT^BvwuC+;&qvOD6&~xp6v_qtA|Tu2;jM_#DYLxMKnV2VMIFo&)qW&eldTyTzl1DhqoG9}Scm7&(m$wCI~K^8pbRI0f|d}|=}3tG03j@b1}ae|ff79Pi^x@NcE$#fd=<14lXuRc%BXVx6%w2}<0!g5T1SHU71ffWeee6UPNA7o(*moU;hJ)$pP?x6w!KSO!a#@CpU=}Wqxs9RlKT8Y#t1+S{3KDX<!01`Q87esCX6^W$audgnPG0pkH29a!i<LrcP53xn%Q9uW=>Xy-VCH}Mk-Xz!CYW?qi5$}!y$`QWPv>uC&uyFF^S6564#)?S#XX3*t!~{`vr6s4xI=!v%}6};Kcrr=sn!(J^idMq3(Z(ehtYH*D}uUQ$b*x60`daqIMZ&K&%F=10o&_%E$?J5TF({$C#m3P0Xwl`H2Q-iM&Seh)j-RTy+wTANIc`e#UE12npDbY6*HQMx&)^kbI-5ijl$>NCavDpny`FKcqzu`FQ3=NspaG;l=Aa@eAx+uAPumv)&v|Kmw`fm$$KJKz^do#tF;_F9}|cEg*5hP9R7VfQbRlEOU8_869x}{E6Nkr$>Oqe;Dd7<6bq1qHv#4gsWGT5}BOp4Aew*5;K_Hmg~1I>~+t0OV2SDhkyl{qykP-xcxh0zb5>f@f6rWOBG=A#o&X#vluTSU=T-iD_0<hhwzH<HE|}(yyqQ6RsPi*XWnG^3G@Y69vkB7xAX-cDZ*alM*_ZZ00lc43UH#xYOlc7GG|5@p`u-bT*JG`v6f+n>5_N_kbsq*sY-71BR7F^xS1lt39lX&Vfxtlk5AK0pjuDPld#EuE*S8OuUQc(8qk(xu5R!&zvZF#3ll|JU2NNvC}QQ1ny{_<lboRXQoBKwOrJ@yJ6Gsw34olzc#q=l7EeEJvdPnp3)KeoF$gCyfuJlB5{@Z(ltAy$+r8u2;!?A46zUucX(wn&T1t$^<^WthUO!8Jfz9d+CyGf$BDT(T(hSu??z>hr!G3LU)O8YIZv1VNPwq_7S4;<vrw1ZglytsnJ~PKX#TFb9=*x7u+i<D0t-6?n6)IptRPd-ni?T1<;k7CKjN#-ax0T`YcW$cld<93$OwCI_<bEE#NXjB1pi%h>lh-EAP{A)!1wZKK7GoY>N9_vKEf%FkY1wbPv;UJ+eOAxtn!jXpOom9+ainld`gdZ<Fi|D!$aE`^MtJ2s<+v+7L1Swd5Tt9UEz>(k7RCD%G#su6FpvmGbaxK*FR%Z8-Vx(LSbhT)<a{sxu2JzCvzV(h18!kTKLSH6m*8TNueG>uO1}O-Mywn+TS6_0c`;h0&Kr?KFU|nOKN~7ZdczMaK><^*>*~5xv6(C8hPtm&IYd}{nHAfN<}Kc7qbkx-P_u;yTh~e_WNZG>5@X%hzM{=+oVd*9?cWt{7K|)yX~9mMPJ*sik%798p!+P6=nQv<AUMztEfY>q8chP5tHqlcM40N+>BzAA{Q48V9%cw0S}X85hAv^(5FX7V(Q`<Qi+HYsNYf>5Cl|Ns5?3}*SY?8K2N*>XC_v<6H^J;BeH)53e>Lfn>|~jQZ)LyU-{$U-@9U>lTdlZld?SLS7OZ6?kRA@}BYY+}>eJB?K^N{!>95b_w|=P!Nm!^pj&ffZrP<QOp&<S?X8!mS6*e6-z=Z#^+Ys&%1XIt4@z#}45>>nZBM{@6jJp`!4^y#w@dz6gQ|+`ltLsuS?fIYYg+OyxRw4dD;Ja-th6A(^MU;I~znR^LU%P?o{0+&=6v(%ztbg!L6AQ6r0TGa-cS=GN>$({<{V5RRCI>;Zpb-`d9M)>A!rIx7Ffk+=ddqsM7%j@e)ox<TbZo|^tDkIwknOp{31U7|R(irNAiv!Im|N_|d(h6!&O0afz2L##%J`iab)x4}Q_y=#h0)lu)#ny!(!+q9eV&5CqXj)xcV}Q*zba{WbL9#L2uM`jY)jTNH+^Z3NK!FSXE@br^J)V<OFqc$w&gOi><}rTMA*hJ(cBb2-5=B&T5{BdIEAmFp)U$-7GnxVqvR(r+=NyPCcA**X<_#w<tdEf?Cskhz}ZVuLE|d<2fA8aX*fbfKcR`!$RWs~D#@Et`?r96Numi$rhox(%a=McHQ<zh0F#|aKO8U*^lrb}ORQb<U#kAI91#%&^iSWr9lC7e?tb@ISyTB0)SX(2Eg>w*-wT5WdHKM2@!uw=yIj73td%!-AUF1)+_zYK{gH<CIZBOEXG920`;k8U_!b(L8@b7V>!ORK?FeNUO;KBECT^~xH83JiN}3ku=@Aec?U;<|@L@5`u)Wdgh-3hOigfhUJ;;nFhkho~q0lWim{BUCG3wq=)$Dc=&0(gr6xl%C5iwBx*2BfVMdZSB9l3~>Bt^lf%o3#d=LR+ZGH}NktxM_G#VZP(Mia->ru&(KlcOZ1DHrk>Ifn8(ks5mI@TJd`;in2$a=@ohNq_Udvw=?9p{^av0!S`ySE%&Hi=>)QwrX^J(W6BOQGp`r*@H=ej!w#RRr1DB%x9iCWKeyYM#LMgI4p<oc0@9*;3~#)rI5@Z733A@@W>L|=oUE#A9^A3{{or*B{{bgF2kNUkh0m00oFiV>dxq4Rca7(bANVmR^l|Lk8#W;ZooU3d;hI_YVs)t;}f)?_Uyvd-))H@r4CO}aR_DRo)$Fh5le&_-#vd`7%j>e<b%TGblhu7Zaw=oMN;1jY>G_Y-4Ji$>^{h%Cn%b|n3Myh(iEw9G@};iG&`l&`o(-Lqus#5o|WO~G^%0#7$9Vz)TvX5ecrELuv{|<{qLAn{orYjsTO>=()Vq%YZIGz7!j@Z3D~UxO}PK#Vtf~_dnvynnO5uZA@>*b;djY8yGG1LY54J!B@s9~<>q!VSZkPFhJ*#IjqMwZkUAS?a^kKj&s9HYsx~)?NA+(V-!TYD^n15kFaRBL&qOOsgxC?}M_FA9P@*G8+|Tt(GRliEn1%*UVdFCluN2SW$u#Gk27xOUZp{Oq=*jD#79;nrFapLNBP>uDDX;OeO=o0RuoJsW9n%AME?0RbOni2*z17}S*j4N=g|p4fdufy_kBNli9=o(}??3EBPFT<F(vq<TW|>OzukQ^Iy90%%zi?`2eL^TnqvT>Wt-@V!(%fW~O7J(f-$(ot!0U*%;D|!KG{iUHq^x@v(enWI7LZ1sz@g+xXUp^#j45P>`^|10_sZJ2&2+d89;zn{^uZHzdyVpk@g2iZvVV8S6%z`$(8*LoQ9F5Z6W)z%SkO7&wAf8SqX_vM^ambJ5_pCpDvs<!BIIX0JW+@AWRz=1YHz;FV7#n}vT-goz)ny_F!2iR$X^HH!9q0SaF1t3T_*D^)qu-@TS7Iml>DG5^*?m->S_4MqNCcx7mhGd&C0#3(5%P1mS>SIiUp?;7XJy7TlRHqavTQhWjvvoi$>Ya3EJ@Em!o6dWb81AEsR0xiIFyu8WbX=X`lI4ekoY_MJcgNJ25)p&~9S9A?{~yvBr)ji}329_L69fbUE@r;Ci#Ls?HRqu=6CDvmqfFyeHVWcU6>(1!oQ41R00K-pHn@Og>{>`LPO8#msE<b0;OiLqpO*)vylUIkj_q6Itvc3Y)HbM@O94>IV#8-6YaiwKu`nM*%IWIV>XN$I#5sp1UoQvORdZNzw5UVF2|n7ha}U7>L}<!3=hFbnRG+o!@1yV!@GNvNya*w$2X*>EpdP>4Ww5PQN_Q$p7Uw?v1(QkV1ieIw9HDFg!c6#I^Zt)79he>|gkIygWpCAZCOhK_Ru_l(eTab@oTyKz7#wovtpAuCbMtvk%cBOs$2IkU@bnK6dJ&QyRySI}-Tni@wa_rMuK4`zlbAkr<L#e5VWMEJ4YdSR<&+?hCly@7F2S&{0-Bh$sGQ8bzgrGmbt<epf#0t`n(nZ#f$e!v|$Y{!msSyiTAa4g2CE?{hSmDnPXgKf+pPMw|q`ts>&cU;2`aTYZRO#x^6e<1|7}tj<!Nv%%Z_sQiB#d6u$Li(BU+#F518=8>?=f=Xe2y)Gk_14(<oS~P4y{kv0~RCI?2L;?530al>#x8{7xNey-7_9sdKY@pLn;d6)T_0iM9L2X>1WWh}vQ@1^x&1OJA;RqU9<F?(W7a2efQt@-@jSmMAMiuZ>({-YT9cy9Wk&UdCG#E6+9{>k1S=X+pR?vs<FwCgzPccH_f9l&K$waKseHy}aDANQv9(G>JHP8iqoYnlgiq&#rxupCwdysCc?VXt8oX3ch9&b|rf*GaD6PjZ)e{%}t&f%>}%MImdIma1P)v6c}g|3lRWzz^~1kg0OHO5j7Au<${8>u$Ys3O2Q+fSU<Oi5RDRR&|@R9x{R&3ek&=O$4z$r+I37}4|+7n+ucP&6C+E=@%UPO)<$#)cLRs!BbkF0yAi(4nhrI3p69ct7ULq$Mh?CAXJemQp}#LM3!5OcYjxVS|-sF9fedRsGk)S2fkCuMb@oD*RiQ)1;w;L$X}fkIZmm#K|YX+h3O~$G2v00yp3EJh#skjbu<dxjvLMRxGLhn0(;P!J!sMH17?}$4O4}B+8Fdl+9ZLboNF#T|jQGIRO~3jQAy-iB(qvk;)2w4{he5pD4a!8a?)h7?C%LaX@fNg<;hL=<M9lgc=^1k%ZVUI(=ed39^jk&^2Vr!~c%WGUUckZOvZhI)RhkXYVr!6H0|IVZf9Jx^RvmP8yFHYk?cfVx=q`77UeBfj~_9nc4>$s}wtRY951m*UFO4%DiC`&St1gdwQh659fMv)18UKLD`W6lxR5oA&h%#V6Z55tdOx!e&SN61Y1;U;5i2HGoVQ}j)&5lI+H)mb-?us8A;M1Y1jVjp|mfhDm1p)spqbn3%?LCx33RgBz>Vz>>V-h<ekrjZHiNO1r@TSGBqn?Lz@GDPOdoX78Zi?%;wqCbUOl8w9ZQ+Jt%wSBjcqc^P=hu#r6&4f_wz|;sFPz=`Id#k1`!lpvRA`NZbZy7{`B+wWlrI)NAW=u!O>j?IJq#X!oZ#&a#`@7AEW$RZ$ZiJk2si1txc#0*{9Y9g7#I*rvb$twuYtbYx~cun~$bVUqMv-v&F+$eZEzVHi<ov_&y8FGixg7XGA|1Zih-C4IZE3y+`zGgc|I?qUCY`pH1Wypb%Yvpys0*%|5apfA~T5{yC({%V!lf5DoHiv@Vx(Yq69O#?tyv<qEM1<^(sBFt8sxlgG*(+tDHUt4OOF9&36|8u80*h#F8-2sAw0vZM$h6LCdK1>cEY`o%g@ffRp63kmIT*!ErLAc8>yipHuD*l}e8^JjyW~AHGvPzp%yvNtuprv*0cZ83-8jhkg-7&m4m{r)>XzNvHr~&$W6QcTeFh?oZe}ZcvO!k_jHD1F)U<J+L{VlRkkb&`8WcpIfEN_oltCIUdj;zKXok?|PM;uy{qJ$O@ubkxou&YESB?VcS;gTK{n9dufpC%Sn(m|RDv=Wr^MasvdNKa5|C4iDJaY3o_oa(Niv}`Hz{{Lpc-NRk3THDGK<4~Rsdvzl)4k6VeLFImp30S3I?&Lc%4%41NpiVdq8c<eBcav$1=b~S>wmWw1OWyT@xEVu(d{+~5t`z>NE#w@sJ?H%ay#7!X3qemPJalH^1WH+14Ic;}kBe(Z&E;8p$kQgaHW$oV&Ols26wzw1c|4z>U4nS{cwP|*e$>pyMyAND-j(@`yj}SvEUeiuuSEW<a_Cs#`AMFmQOg9?rx$6WJF)q25Te-d2jY_|aD(mYf(J819wZ;7wwPo~RLo((BXJdbtrsj)lz~~qZ#4)Tx6g8H&~53xGb%MLjSj=X#c8H|-+~zaw797!xnG@lK`G{2YZm9GzMt&OUyA}nK2xr$Z^|P{{Hr(J6srwu4vt8~M;vGYZNa}O@E$oKQi{GMFI(d^JLsB0Apb=$fe-%Re9;Kahpcbh=sZ$EC{L<}dU2YqD=9{vgN#L0yb~WAM}V_HC*?<e&dw$}(+!yMG|;8!ON23Bf)#BmU?qw#n0NWP($K*vLtvhX7c8bkAs=te9fhzsIAHWojfDSlEt5>@=<>&4cyF}?sE>*%TGBp;sPCZ5B9$r7Plaaj4V@U^&j#8!xtH!9W3(B4oJT)R(!#kxY)J*pjU&-w*hdv2A{u8rhHNFo*tY3d5`Rsg-4vw8FCrdXN&6YPV~UJGV#PNKk8z_U0VxW`%*+j=_-SVBjwC4v*p3L2*_Wmmi}jqKn^%==&#XM9OymleSDR0=ss4U|r32Lv^m7N-$BANorZ{2VNN(zG=Zd;QFtpTa?{KSPxcltLwc{k+O}4YZ9(A`DTRX9(Cpz3_qNrI*aYEMA0H-c(jbnYKC}TH4)mS$>wycrnY(D8pq8F>4W0mG?i+=py`u|HZ6UbLXz!|$@wOk1a@51*<Vt=8g`eS1T-`u-anqO~YL=2n~m#)?u`*RqSHm^*u>bH{CvzqR1R3DE<fY1m%h7!86o?4YyCR@-~QhWnEQ96tepF|?4MLXgUY4g%@PAoIZxVd{SOdHiRYgNiUNrWFxKo-Iz0<WwYS2H@fZAsKeW7ZXbIgUYlfa<YO>%K>@rX~#TYvF|o5|kBshZzAhME0G=gQm!4WS;N@`~^NS$TrUsREOGoeWv-)-jjIx^dMRV#!mx!B+G8@TYQFdgrGi<DLF0W#Br#BM*X|wY~Eh=!nX?WJ1&sD6Vvor7NE%!l?zl3yU>^*3v$O|HyvdWG`WHeIe_*Xg3*cGf|%Dyr!f3CUkJ2XOu3YS%%xpB&4^m2$=@U_>RWSgVos%+gu11eq~G%lfYrBw0-`M#bBo^A0ttG&D9CnpS9z=|sJ)adTU!kWUEYKik)>8JOz#XN?`Q34Lw6Rd;RKxN<oUP$-4*Ls6ODspWT2^lH*5)nL2;li8`CUmT@=NV2=jW1v&Z&;yk;i`d|bc|5JL`gG2QkYcexOU0XzD98t=P7&R2e|Tg(EjF}eVRmL~GRXh&2Ow0nD^jzyHpm9q%!a35mGr*5^IS`Bp+4H~~X2r2JD8dtjbTu^hI(=K!qEGQ59`lZV_MG(JvLjMr`bsk<X;;1g4g+5zZ>wBR$2-Yqri9&7ixIO`^#Y9BK{8dfwKIG43e^?ecr$Y)3%!mU4S3{9(dcE4(`r#&A$%pYo>ME6N9P1{gvw3whbaLqXc$LU}L+v-U{{`Iu55HqkgV7T1!|3hk>qV#QJjYSPQl1P1=|pbTiy{$uplc*uqf^pT>e(eI-np%n{U&i^tcgeHg}yx%x8|_ziEFHdBxJ&)mr_IRGdcaFLr?-)97h4LIzPRF9>)3M0c!H}6{#ggVjnr?_>};AjvgLF6wkTw;~B<-w6;^HmMpX~1^R8nPI+oA?p#{HH?!8g#;+a!{_#mDg;I1B?5>4-5FfGWL_Fyu5%p3aHSOt~Gx&TZjSMIo1@W_~`5e9zN-UgV44qFCs#&&l?mN3j`-$qhg50z{Pl_ESgljXKMxlP{W`c-wse%YlJSmuYXiJ6f9g<8lACPYcHogAT6t;~>YGI;dY(fx3It&Uw`-<Wa4ARD)lZ6hTv>Gkwc}ga6TEjv#*V*<tu_7L_2fHh%_fE2^pzzJ-2_J$Jb!jI|`Vwgkf))3t0sCrf2~;gmF8`3zH^z}bKyl+p15!3ZsuV}eL|Pr2S(Y&%#HN^&uo~|_W1<HEIi;`QyE7#SGph<9VeKk_^c@Tu3SZP2H~jo5rKaoH<Pn3Lm6}6JPic2IDrCH2@uUjP&9m?L$4AjE?Z=MqZ~Qfj;;b`kszLl2<#{9ndtT@W?VL*3G(>Y;<22ErRBZ%Q&fAx}n09FC5?Zw6gW$Z3L1`^ufrO_By@h4&n)`PJ31qNDk7TeNa_(*1ia~&%e++MeQ6{w3UpDx@rz=k%tghLH`tdpVZ{^ccv`a?_yy`pmBG$QH@x#^LZ$mBKL^U%?&@|;yFJ9jI&vu8bgSWVVd^?0B;*U5X$}pqf=4seEf9sKgM7;i>wC{*5MDP)u0*T+Cw`R-10+tGWlrlujLNvQcSU?Py&w6O14^1tb%T6){j!n#yaq>t|gTe3bd5|FW;}@7e4DWqTZ+#u94T2b#pk<J?G1`K#4OC}ep`iFNk}MN?>8=NkZTZ0|B5Ob9(8B#O*eENRGLeDlkA>bOy=V6w)XG_!aTQ~a?=aR%yPk(qJ>`$1FUsi{kKQB3%QXeVz_kNke7WpW=-4v8{D{VvW32JzLl#-1<8(OnCv}1Fw?<JApIsP?AE4`F$1UXbIpke1Zw`jGIs~tOo{#UtIG}T33!&`+@*>Fvj<2Vu)3u2U&!bNxBAJnpaDu|!yKY?vwF3(xBG2^sAP;_B0Y({o%HUiAWMZWUFSa-B;cmvjAK)h#9N|)zz0pzR$Kc_F3*DNhJVy6dyss#MP91$_;RJS62tij^j(%R{j=}-QDn`+-<P*I=gR$5v=sDSX3%W)V1hIRRhBhapcxltN%gm<s%HLREpR5mQM%q(Xz833PxfW2<-3{msY83#Y6SPwE=q+(waK%!!vJ3$mBaGq<oG)1)mMh|ZIh}fJe!Q?Fj$lwesJ$Obbzn}kuxMcwq#VqC<>$+2XHA$C<|{Cd3FVIj)nFh1IY{1oR{JTS3AmCa^@ed~bEzfF?0i6@?~;_GKz+NUte=N!LMZ&aJ;Dy6jXU5Da*NT(@rP~=E&sE51waz?0#z8adKj>Mtc_^{uC$gJT@V&Gp^?B(VUthdc5p&EMMCe01`z1B5fGQ<muxi6mj#NY3xQxf+I++GUc$}%$Mq`ZO}T{!h<aysJBR=Y4Dj{{>3Mjn4A*EFdlnJ74g#9$m;*VDz4RSWN$>6FE!rp=v+t!5vjh_I5!R{iK!~k8<I5v}wV6=LTH<B^iCLS3;N&9tjJmE;Jov$RB7W|V&3CIrCHf>C0Lbg2MN-Rz$}BKF1;c>KV!8EdZ7y1cQwieI<Z>emanFkV6Hx9EKnb@pV4V}aoEj*zH(mQe*hn9XN6#C&Y<blurj{JQ1A@byX8D5>tEU)O<=;LrRrFrQd&dI{Ci6@iHZyW}#&jLlVz&i!cIx$O@{DXWeLziTmBMy`&Im3KJLXX0i#AyU0x^RVt;ElWFHfJLgI0;fVD$x_P9+d*=DvNK>Pee8)Te{u(8z%eJ~k{bfVHeCn($X_rx@niAwB7bH(2veH`gYl&@Smo2SI=db-)5vAc&VyN1|jgtAUtb3d`7;g=6RGJsq(*9Ymx$ja!E=Ac0nQJ0~$#J#~p2cD;dl_4C%ZX4r496Yv@@+oyykW^kAxuV>}3>0d3$p$6=sr~D3!7d8F?h0g=#oDx*77XhX@)ocJTViv?-UCg;sM6+s+39Umv-z?W-R<}-wi9Y=hy%K#>_JI<$;awf@N8@8|j-Y55xzDHeYd&ZL0YQ+7yn#>pNf5IL3qgbV+$sOsE^F&l7A*nF!2P5zkGBASiypYC(*Sw8QW|oIyuHB4wS7SMz6X08`#M=*N|bKGXUp2>>syeo7AQhd1T;|1Acs)9l2bH62k(YChQGEp`bk@$4G+<2Fb!yd{+7yJaQvkTg{`_Y`e=($Gl}-<u-FiitgAmC>Rh=vbS0#Tx)ArZP?~!VOh}Mc`(SQ6E~LGY6<_byutywmfBhU3^l3{{hl{}K6Eg9-C{YO&M7$D0*#Py`emP`dCxe$_x0>ZI;rs%Eeh66dl?QSv0V7raH*bs}_fIFK8km0RaJ*U!q$xVc33ydj$m48*_C$I+3}ATO^%ecCFzcHZZg0M)8--t;lJ)Zby|E?VM}aG1UY_^004zzJEe=P$hwOffT|q4$fos74*=}6+OxEgC|DiR<J<KMd5t!o1V`9H&V+A;tnKnllTQ1~IL@dNV+ZTOfU~rEA?Q6i$iXH}Yz?4Ar06ujHTA)FPqP~F8pua&uw*gr|c}RgIto$fpnK5pBG2^(A^)~Jty%ue-d)-`!_wyruG%qrl70EnONNPCEo=UQ$m!GXt-W|j*cbzOidTUwi1|{TeT?81aR&99m(4+qH&=(WochG-eDq1L_l{DDy%YAVVJQ>{ZN+~0TPQ!`57vnKMC7HTCft2?6n-6c@Raf!`$UizU19XDWQq|uI8o%4mGiJAWR3&BNK~zJac@#--;@#UCaz{88hhP<ZJPbj>xw#P}ll1ALB20`ruCEe+noqTVIs6Cv-L_FY;qSK{4AJ8BfFjTB7>6Y`qXtjSK<-}N2Le_~VOu#<Snq!E2d<ySrC>6ay67}%VvORHKv1od3~VQ9{F<0Qy%kv9q{J_`N%h0DPT56ECu7EaYT%qgQl8N_Ab!MQ(X~6wW3>OZ{m%G6dDEY6URSTsWdaz_m2AeK4sACU3c=uuSNRy9c+3_GOaS=WUVTO)w?<3-(6kypK)f3MXYzo*=ny#_uKhAr5ag)XM`Hy2C&*wFJF<aX58qP(*{^iBtP~l}8E+CfFmx0)a{6?~fKbLb2XsHa{^=_a2}@(+jW-(n05-%AIh-o}_}B)JAAgGqNL=7%5US!{X(K#1kp&tD53T2NlZ^4KtM@jCc8g=1!)Fx$RQ46gw$m0F+v6#Y&cZPTM9ONt=*<fG_6iH-A;L;qJ!u^c5wV7R;-evu!u%8|Ex3V2Kg}p^7HUW;sfOrKS|k)-J2bt!)MQ)Z`)CJ}o5{qS->RXHYyD}pK4%L7#@O}44jTCi<xgo_By~$WdV9kD(%AMX2w4LHTD-TKXnbbEBEiR|^7lPjWQ5trpQBno)E$MH$MvL;h%I+>BjREdM%7=g$o{nD06AK)zi+-v*#~(c;OHYRAG%?t!qQbR*o&{~qSV?zk1hbw7b0K&4u_z2yCb5AGx6RZgj^Jb)0&nCz!WzGr$2~|wYng~)2u=)jZ<@iDn%%;M~_dP`b_Caz0%gk9w><CyjbYa5P#3Ni4w&f-iGxQk?vuJJ;vSU9>>OK4poc_!l9bJ6pk@j76&ApM?646um_;aL?ZZ_1s^qTvkP<lFqxb2j46y^rV{sF8&2YoupceNnhnY*JizQR9G){Sj&)*b)@Y>Bz=l)A8{&Fx$}Fm6fe{7D4}~h-19)E20l&|wis@X6!zcC^TNnLAj-q$PB&NNW48EGnm5#qW7&uO=!KnW-5Z0%{-vc<^Dq)F+Rb67dD;e3D3r3ZwuO>GEaSe5RiLW70$>Ws+j5j516&(NE7@|rkRR9<-HPB3VYw;r@PH2ZD4>TTLXJkqt`NH?z2(U+$Bb=Y$Lb01iyzEg*BZEiryme4&F}uSc8QVI8UXPxbPk6>beANtN@xgyjEa_rJ`=F~ro8c{TM+T`r@3cZ42?1el-j0)31wFc*S&qIz*t1ojneRBPNUf<RjaP?2PokAI0z58oqKtC&H80hWM6kKxjV*TrN%suGB}>L`H{5~Aos2YvN(wy|6ez{64&i=|E9v%e<!WhBGt#$$oVDUgxe(Aqog`!N+C3RtX!UG{(VFDSwJXugsRZ!fD-Q=BRG(NVi-mN}QUaSp%Eh-;$b74e#0d5_f5TdO8Tr12##uC^4avX9dz4}%Gbq<sex(gJW-MzIfX!h~nbL$8)J6z0@=M*NSh>pJki}^MaSN?%3XbN(Rcb)7o>V|5aT}fL<r8hxUb(~e9`@aS<7NS1VSr$e%mQY+VkyA?5tcc<mA`0vnL62;lsgG^Fc2bgL@Y(Z@GlQGUDea63%2mG6_xnz0D#>Chpi6NdrgvhK68Nznz}ukZ+7uM*NuoZqc3#_w)}e06>pHbVnp%*TU)2>i<3xZjb&3}@y6W;#!%NAmCuhy*GxHbQ_dDnagy<o(v=3J4K>g;#vcrP0Zf7-;aeit%HFgfc7Hyx=;*XMtfb$ZEP@dD`j;rB9MFZ84*5G;1@_7y^02rQg@6k<|B>oGB%z#qZ-M4azCm$KiM>hOM2O=URSKPSgyjaohnuAB8tDSgOCKOBdmNs#trr&n?bil&l8!_UhCJ~Ne&@m;0V=fN$UXugl)M4S-k?;I?@z=)3JCEk+u4_#VIsBLgwVbJN?xAxn^qJA!K-cBc?JEojNh*2BSf~5i7KjEo<_~=JCBIN`}eERg@UotNH7w%P|s{whM}M}e_5evWA@rx1D~^QSOSyczBA9d%F{Kyya6Z(^O=eq$JudK`wXCIGu^a+#0mz+8Un2PW07sQde<#F<}oD-FT`HESMU6@6tc~pyzFqb=YPpD9+c+!#@?!0nvNzO2D5-QB)^t83fd~LmMS?$Im}k-G}I!y7{pdgY!va2iCS8#-XGSeBT&~e-%M*DMrhL-VvFvSB-!?srZt|3ENX4^Iw!TZ^9{5$of*giR6AH<$vYs-(|Nn^b0g2$9U@*arrI4r7!!%9Z#X<cVE_<rY`gvi|88u%5U~67#kO@-UV1LJZLei)6F2|K09o+W4WY+6XWTOqfwQ}XagS|=X&Bo}uPkQ~YA52*=2gdra<<K6<7}HP<M5^<1$2uT^)_fY+t#NI(QV|JZJSzV+ZHztwn<=G!Zuweeu6?TWN!ih",493487),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",55303},{"Dynamics",27011},{"Geometry",136517},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",87136},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("truck80",function() 
local t0=os.clock()while not(G.truckReady("cash")and G.truckReady("swat"))and os.clock()-t0<60 do task.wait(.5)end
for _,kind in ipairs({"cash","swat"})do local m=G.truck(kind,0x27463F)assert(m,"no truck")local pv=m:GetPivot()local z={}local wide={}
for _,p in ipairs(m:GetChildren())do if p:IsA("BasePart")then local r=pv:PointToObjectSpace(p.Position)local s=p.Size if p.Name=="Tail"then z.tail=r.Z elseif p.Name=="Bumper"then z.bumper=r.Z elseif p.Name=="Glass"then z.glass=r.Z elseif p.Name:find("^Tire_")then z[p.Name]=r.Z wide[p.Name]=s.X elseif p.Name=="Paint"then z.a,z.b=r.Z-s.Z/2,r.Z+s.Z/2 end end end
report("TRUCK80",kind,"tail",string.format("%.1f",z.tail),"glass",string.format("%.1f",z.glass),"body",string.format("%.1f..%.1f",z.a,z.b),"tyres",string.format("FL %.1f x%.1f RL %.1f x%.1f FR %.1f RR %.1f",z.Tire_FL,wide.Tire_FL,z.Tire_RL,wide.Tire_RL,z.Tire_FR,z.Tire_RR))
assert(z.tail>0,"tail lamps in front")m:Destroy()end
local a=nil for _=1,40 do place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})flow.protect=flow.time+3 frames(6)task.wait(.1)if G.cityLeft()==0 then break end end
local K=G.convoy a=flow:cash(v,module("Convoy").PAINT,module("Convoy").LINES)if a then for _=1,900 do v.speed=0 place({x=a.x-math.sin(a.yaw)*60,y=0,z=a.z+math.cos(a.yaw)*60,yaw=a.yaw})flow.protect=flow.time+3 flow.arrivalUntil=flow.time+1 frames(1,1/30,10)if a.obj and a.velocity>8 then break end end end
if a and a.obj then local tail for _,p in ipairs(a.obj:GetChildren())do if p.Name=="Tail"then tail=p end end local back=(tail.Position-a.obj:GetPivot().Position)local d=back.X*math.sin(a.yaw)-back.Z*math.cos(a.yaw)report("TRUCK80 drives",math.floor(a.velocity),"tail lamps along the way",string.format("%.1f",d))assert(d<0,"drives backwards")else report("TRUCK80 not seen driving")end
report("TRUCK80 PASS")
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
guard("cash",function() 
local V=Vector3.new local S,K=H.convoy,G.convoy local Gu=H.guards assert(S and K and Gu,"module missing")local pr=H.profile[me]
local t0=os.clock()while not(G.truckReady and G.truckReady("cash"))and os.clock()-t0<40 do task.wait(.5)end assert(G.truckReady("cash"),"truck not loaded")
if player:GetAttribute("OnFoot")then player:SetAttribute("OnFoot",false)frames(6)end
index=1 for i,m in ipairs(Motors)do if m.id=="kaban"then index=i end end spawn()player:SetAttribute("Wanted",0)place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})frames(5)
if player:GetAttribute("CashTruck")==nil then S.offer(me)end
local first for q=1,1800 do frames(1,1/30,10)if q%6==0 then task.wait()end if K.car and not first then first=q report("CASH truck in traffic after",string.format("%.1f s",q/30),"distance",math.floor(math.sqrt((K.car.x-v.x)^2+(K.car.z-v.z)^2)),"drawn already",K.car.obj~=nil)assert(not K.car.obj,"appeared in sight")end if first and q>first+900 then break end end
assert(first and K.car,"no truck in the traffic")
local a=K.car local x0,z0=a.x,a.z local seen local far,tr=0,os.clock()while os.clock()-tr<34 and far<200^2 do frames(1,1/30)task.wait()if K.car~=a then break end far=math.max(far,(a.x-x0)^2+(a.z-z0)^2)end a=K.car assert(a)report("CASH driven in",string.format("%.0f s",os.clock()-tr),math.floor(math.sqrt(far)),"speed",math.floor(a.velocity),"why",a.why,"leader",a.lead~=nil,"extra",a.extra)x0,z0=a.x,a.z
for q=1,2400 do v.speed=0 place({x=a.x+math.cos(a.yaw)*16-math.sin(a.yaw)*46,y=0,z=a.z+math.sin(a.yaw)*16+math.cos(a.yaw)*46,yaw=a.yaw})flow.protect=flow.time+3 flow.arrivalUntil=flow.time+1 frames(1,1/30,10)if q%6==0 then task.wait()end if a.obj then seen=seen or q if q>seen+200 then break end end end
if not(a.obj and a.cash)then report("CASH why",a.cash~=nil,"dist",math.floor(math.sqrt((a.x-v.x)^2+(a.z-v.z)^2)),"v",math.floor(v.x-R.origin),math.floor(v.z),"truck",math.floor(a.x-R.origin),math.floor(a.z),"enabled",flow.enabled,"closed",flow.closed,"test",flow.test,"preview",flow.preview,"foot",player:GetAttribute("OnFoot"),street.on,"apt",player:GetAttribute("InApartment"),"limbo",G.limbo,"ready",G.truckReady("cash"),"q",G.quality,"pool",flow.pool[40]and#flow.pool[40],"hidden",a.hidden,"K",K.car==a,"wreck",a.wreck,"drv",a.driverState)end
assert(a.obj and a.cash,"truck never drawn")local box,size=a.obj:GetBoundingBox()local kit=a.obj:GetAttribute("Kit")
report("CASH drawn",kit,string.format("%.1fx%.1fx%.1f",size.X,size.Y,size.Z),"driven",math.floor(math.sqrt((a.x-x0)^2+(a.z-z0)^2)),"speed",math.floor(a.velocity),"driver",a.driverActor~=nil)assert(kit=="r73_cash")
local spare=0 for _,b in ipairs(flow.cars)do if b~=a and b.obj and b.obj:GetAttribute("Kit")=="r73_cash"then spare+=1 end end assert(spare==0,"another car took the truck's body")
player:SetAttribute("Wanted",0)pr.owned.rifle=true local cash0=player:GetAttribute("Cash")
local ch=onFoot(V(a.x+math.cos(a.yaw)*26,3.6,a.z+math.sin(a.yaw)*26))local t9=os.clock()while not a.obj and os.clock()-t9<12 do ch:PivotTo(CFrame.new(a.x+math.cos(a.yaw)*26,3.6,a.z+math.sin(a.yaw)*26))live_(.2)end assert(a.obj,"gone when one steps out")
local hitPart for _,p in ipairs(a.obj:GetChildren())do if p:IsA("BasePart")and p.Name=="Paint"then hitPart=p end end
assert(flow:shot(hitPart,hitPart.Position,1,V(1,0,0)))assert(a.cash.hit)
local t1=os.clock()while#S.scenes==0 and os.clock()-t1<8 do live_(.2)ch.Humanoid.Health=100 end
local s=S.scenes[1]assert(s,"the server did not take the truck over")report("CASH stopped after",string.format("%.1f s",os.clock()-t1),"stars",player:GetAttribute("Wanted"),"bags",table.concat(s.bags," "),"sum",s.bags[1]+s.bags[2]+s.bags[3])
assert(player:GetAttribute("Wanted")>=2 and player:GetAttribute("CashTruck")==nil)
live_(.5)local d for _,q in pairs(K.drawn)do d=q end assert(d and d.body and not a.cash and K.car==nil,"no body on the device")assert((d.cf.Position-s.cf.Position).Magnitude<.1)
assert(#s.group.men==3,"three guards")local guns={}for i,m in ipairs(s.group.men)do guns[i]=m.gun.."+"..tostring(m.spare)assert(m.vest and m.kit)assert((m.r.Position-s.cf.Position).Magnitude<30)end report("CASH guards",table.concat(guns," "),"health",s.group.men[1].h.Health)
ch:PivotTo(CFrame.new(s.cf*V(24,3.6,-3)))hold_("rifle")ch.Humanoid.MaxHealth=100 ch.Humanoid.Health=100 local low,t2=100,os.clock()while os.clock()-t2<9 do live_(.2)low=math.min(low,ch.Humanoid.Health)if ch.Humanoid.Health<40 then ch.Humanoid.Health=100 end end
for i,m in ipairs(s.group.men)do local q=s.cf:PointToObjectSpace(m.r.Position)report("CASH guard",i,m.gun,"fired",m.fired,"at",math.floor(q.X),math.floor(q.Y),math.floor(q.Z),"foe",(s.group.foes[me]or 0)>os.clock(),"place",Gu.place(me)~=nil,"clocks",#s.group.clocks)end
report("CASH nine seconds in front of three guards: lowest health",math.floor(low),"goal line",AR.goal.title.Text,AR.goal.sub.Text,AR.goal.far.Text)assert(low<100,"the guards do not shoot")
assert(not s.prompt.Enabled,"doors open with guards alive")
local kinds={}for _,m in ipairs(s.group.men)do m.h:TakeDamage(999)end local t3=os.clock()while s.stage=="guards"and os.clock()-t3<6 do live_(.2)end assert(s.stage=="locked"and s.prompt.Enabled,"door stays shut")
for _,l in ipairs(workspace.NYDLoot:GetChildren())do kinds[#kinds+1]=l.Name end table.sort(kinds)report("CASH on the ground",table.concat(kinds," "))assert(#kinds>=5)
pr.owned.rifle=nil pr.found=nil for _,box_ in ipairs({ch,player.Backpack})do for _,t in ipairs(box_:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")=="rifle"then t:Destroy()end end end
assert(H.pick(me,"rifle")and pr.found.rifle and not pr.owned.rifle)local tool for _,t in ipairs(player.Backpack:GetChildren())do if t:GetAttribute("Kind")=="rifle"then tool=t end end assert(tool and tool:GetAttribute("Rounds")==30,"no rifle in the bag")
local st0=pr.ammo.pistol and pr.ammo.pistol.stock or 0 pr.ammo.pistol={clip=17,stock=10}assert(H.pick(me,"pistol")and pr.ammo.pistol.stock==27)pr.ammo.pistol.stock=1e4 assert(not H.pick(me,"pistol"))
ch:PivotTo(CFrame.new(s.cf*V(0,3.6,13.4)))live_(.3)report("CASH line",AR.goal.title.Text,AR.goal.sub.Text)
local before=player:GetAttribute("Cash")for q,fn in pairs(prompts)do if q==s.prompt then task.spawn(fn,me)end end live_(.4)assert(s.stage=="open","door does not open")
local t4=os.clock()while s.left>0 and os.clock()-t4<8 do ch.Humanoid.Health=100 live_(.2)end live_(.5)
report("CASH bags taken in",string.format("%.1f s",os.clock()-t4),"cash +",player:GetAttribute("Cash")-before,"stars",player:GetAttribute("Wanted"),"getaway",player:GetAttribute("Getaway"),"leaf",d.open)
assert(s.left==0 and player:GetAttribute("Cash")-before==s.bags[1]+s.bags[2]+s.bags[3]and player:GetAttribute("Getaway"),"wrong sum")
player:SetAttribute("CashTruck",77)S.ask={}assert(not S.hit(me,76,v.x,v.z,0)and not S.hit(me,77,ch.HumanoidRootPart.Position.X+900,ch.HumanoidRootPart.Position.Z,0))S.ask={}assert(not S.hit(me,77,0/0,1,0))player:SetAttribute("CashTruck",nil)
S.close(s)live_(.4)assert(next(K.drawn)==nil and#K.boxes==0,"truck left behind")
player:SetAttribute("Getaway",nil)player:SetAttribute("Wanted",0)report("CASH PASS")
end)
local function marcher(ch)
local group=workspace:FindFirstChild("MidtownPatrol")local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch}rp.FilterType=Enum.RaycastFilterType.Exclude
return function(dt)for _,m in ipairs(group:GetChildren())do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")if h and r and h.Health>0 then
local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z)local way=math.min(d.Magnitude,h.WalkSpeed*dt)
if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
local f=r:FindFirstChildOfClass("AlignOrientation")local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))end end end
end
guard("route",function()
local spots={{"6 Ave / Rockefeller",-640+4.6,1300,0},{"Broadway / Times Sq",-1380+8,2010,0},{"5 Ave / 42 St ring",170+4.6,3250,math.pi},{"Central Park S",-600,20,math.pi/2},{"3 Ave corner south",1840-4.6,4060,math.pi},{"FDR",2740,2200,math.pi}}
local turned,passed,all=0,0,0 local clk_ local tracks={}
local realUpdate=flow.update local trafficMs,trafficFrames=0,0
flow.update=function(self,...)local before=os.clock()local a,b=realUpdate(self,...)trafficMs+=os.clock()-before trafficFrames+=1 return a,b end
local defects,worstWait=0,0
local maxGenerated,maxStock,maxVisible,limitAt,maxRays,maxPark=0,0,0,0,0,0
local reserved,boarded,completed=0,0,0
local reserve,board,cancel=G.taxiReserve,G.taxiBoard,G.taxiCancel
if reserve then G.taxiReserve=function(...)local t=reserve(...)if t then reserved+=1 end return t end end
if board then G.taxiBoard=function(...)boarded+=1 return board(...)end end
if cancel then G.taxiCancel=function(t)if t and t.done then completed+=1 end return cancel(t)end end
for iq,q in ipairs(spots)do if _G.ONLY and _G.ONLY~=iq then continue end
place({x=R.origin+q[2],y=0,z=q[3],yaw=q[4]})frames(120)local first_ do local r5,no=0,0 for _,a in ipairs(flow.cars)do local d=(a.x-v.x)^2+(a.z-v.z)^2 if d<500^2 then r5+=1 if not a.obj then no+=1 end end end first_=string.format("%d (no body %d)",r5,no)end
local last,evil={},{}local pops,lost,jumps,spins,shown,near,overlap,worstStill=0,0,0,0,0,0,0,0 local on={}local text={}local still={}local side={}local n=0 local cost,top=0,0
for i=1,30*55 do
local c0=os.clock()frames(1,1/30)local c1=os.clock()-c0 G.skew=(G.skew or 0)+1/30-math.max(0,os.clock()-(clk_ or os.clock()))clk_=os.clock()cost+=c1 top=math.max(top,c1)if i%30==0 then task.wait()end
if flow._visibleRetireBudget then
local n,cap,fixed=flow._visibleRetireBudget()maxGenerated=math.max(maxGenerated,n)limitAt=cap maxRays=math.max(maxRays,flow.looks or 0)
local active,pool=0,0 for _,b in ipairs(flow.cars)do if b.obj and b.kind~=9 then active+=1 end end for _,bin in pairs(flow.pool)do pool+=#bin end
local parking=flow._epochParking and flow._epochParking()or 0 local stock=active+pool+parking
maxStock=math.max(maxStock,stock)maxVisible=math.max(maxVisible,active)maxPark=math.max(maxPark,parking)
if fixed then assert(n<=cap and stock<=cap+((function()if flow.pool[40]then return 1 end for _,q in ipairs(flow.cars)do if q.cash then return 1 end end return 0 end)())and(flow.looks or 0)<=8,string.format("ordinary traffic budget exceeded generated=%d active=%d pool=%d parked=%d rays=%d cap=%d",n,active,pool,parking,flow.looks or 0,cap))end
if flow._epochState then local _,_,_,epochFixed=flow._epochState()if epochFixed then assert(n>=stock and n-stock<=1,string.format("ordinary generation count n=%d stock=%d",n,stock))end end
end
local cam=camera.CFrame shown=0
for _,a in ipairs(flow.cars)do
local L=last[a]
if a.obj then shown+=1 end
local d=math.sqrt((a.x-v.x)^2+(a.z-v.z)^2)
if L then
if(L.obj~=nil)~=(a.obj~=nil)and i>45 then 
local x,z=L.x,L.z if a.obj then x,z=a.x,a.z end local dd=math.sqrt((x-v.x)^2+(z-v.z)^2)local p=cam:PointToObjectSpace(Vector3.new(x,3,z))local seen=p.Z<-10 and math.abs(p.X)<-p.Z*1.25
if seen and dd<400 then local rp=RaycastParams.new()rp.FilterDescendantsInstances={vehicles}local h=workspace:Raycast(cam.Position,Vector3.new(x,4.5,z)-cam.Position,rp)if not h then if a.obj then pops+=1 else lost+=1 end if#text<4 then text[#text+1]=string.format("%s %.0f studs in front t %.0f",a.obj and "CAME"or "WENT",dd,i/30)end end end
end
if a.obj and L.obj==a.obj then
local step=math.sqrt((a.x-L.x)^2+(a.z-L.z)^2)if step>math.max(2.2,math.abs(a.velocity)/30*2.2)then jumps+=1 if#text<6 then text[#text+1]=string.format("JUMP %.1f at v %.0f curve %s left %.0f",step,a.velocity,tostring(a.curve~=nil),a.s or 0)end end
local dy=math.abs((a.yaw-L.yaw+math.pi)%(2*math.pi)-math.pi)if dy>.13 then spins+=1 if#text<8 then text[#text+1]=string.format("SPIN %.2f v %.0f curve %s",dy,a.velocity,tostring(a.curve~=nil))end end
if a.curve and not side[a.curve]and a.curve~=nil then side[a.curve]=true if a.way~=0 then turned+=1 else passed+=1 end end
if L.e~=a.e and a.on==nil then end
if a.velocity<.5 then still[a]=(still[a]or 0)+1/30 if still[a]>worstStill then worstStill=still[a]end else still[a]=0 end
end
end
if a.obj and a.curve and i%4==0 then local q_=a.node tracks[#tracks+1]=string.format("T%d,%d,%.1f,%.1f,%.2f",q_.id,a.id,a.x-R.origin,a.z,a.yaw)end
last[a]={x=a.x,z=a.z,yaw=a.yaw,obj=a.obj,e=a.e}
end
if i%15==0 then for x,a in ipairs(flow.cars)do if a.obj then for y=x+1,#flow.cars do local b=flow.cars[y]if b.obj then local dx,dz=a.x-b.x,a.z-b.z if dx*dx+dz*dz<30^2 then
local f,r=dx*math.sin(a.yaw)-dz*math.cos(a.yaw),dx*math.cos(a.yaw)+dz*math.sin(a.yaw)if math.abs(f)<13.2 and math.abs(r)<5.8 and math.abs(math.cos(a.yaw-b.yaw))>.9 or dx*dx+dz*dz<6.6^2 then overlap+=1 if not evil[a]and#text<10 then evil[a]=true text[#text+1]=string.format("TOUCH f %.0f r %.1f v %.0f %.0f curves %s %s pass %s %s left %.0f %.0f sig %s",f,r,a.velocity,b.velocity,tostring(a.curve~=nil),tostring(b.curve~=nil),tostring(a.pass~=nil),tostring(b.pass~=nil),a.e.len,b.e.len,tostring(a.node.signal~=nil))text[#text+1]=string.format("  cars %d/%d lane %.1f->%.1f / %.1f->%.1f signs %d/%d round %s/%s taxi %s/%s",a.id,b.id,a.lane,a.desired,b.lane,b.desired,a.sign,b.sign,tostring(a.round~=nil),tostring(b.round~=nil),tostring(a.taxi~=nil),tostring(b.taxi~=nil))end end end end end end end end
end
all+=pops+lost defects+=pops+lost+jumps+spins+overlap worstWait=math.max(worstWait,worstStill)
do local r5,r8,no=0,0,0 for _,a in ipairs(flow.cars)do local d=(a.x-v.x)^2+(a.z-v.z)^2 if d<500^2 then r5+=1 if not a.obj then no+=1 end end if d<1000^2 then r8+=1 end end
local pool=0 for _,l in pairs(flow.pool)do pool+=#l end report(string.format("     within 500: %d (no body %d) within 1000: %d, spare bodies %d, at the start %s",r5,no,r8,pool,first_))
local worst_,wt=nil,8 for a,t_ in pairs(still)do if a.obj and t_>wt then worst_,wt=a,t_ end end
if worst_ then local a=worst_ local w={}for _,q in ipairs(G.people or{})do local d=math.sqrt((q.X-a.x)^2+(q.Z-a.z)^2)if d<70 then w[#w+1]=string.format("PERSON %.0f %.0f %.0f",q.X-R.origin,q.Y,q.Z)end end for _,b in ipairs(flow.cars)do local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)if b~=a and d<60 then w[#w+1]=string.format("CAR at %.0f %.0f v %.0f",b.x-R.origin,b.z,b.velocity)end end for _,b in ipairs(flow.things or{})do local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)if d<60 then w[#w+1]="THING"end end report("      around it",table.concat(w,"; "))end
if worst_ then local a=worst_ local b=a.whom report(string.format("     WAITS %.0f s: way %d pass %s why %s follow goal %.1f wreck %s blocked %s node %d %d sig %s at %.0f %.0f left %.0f lane %.1f held %s | for: %s",wt,a.way,tostring(a.pass~=nil),tostring(a.why),a.goal or -1,tostring(a.wreck),tostring(a.blocked and flow.time-a.blocked<1),a.node.id,a.node.x-R.origin,tostring(a.node.signal~=nil),a.x-R.origin,a.z,a.sign>0 and a.e.s0+a.e.len-a.s or a.s-a.e.s0,a.lane,tostring(a.waited),b and string.format("at %.0f %.0f way %d v %.0f curve %s pass %s goal %.1f why %s wreck %s",b.x-R.origin,b.z,b.way,b.velocity,tostring(b.curve~=nil),tostring(b.pass~=nil),b.goal or -1,tostring(b.why),tostring(b.wreck))or "-"))end end
report(string.format("%-20s bodies %d reach %.2f | came %d went %d in the picture | jumps %d spins %d touching %d | longest wait %.0f s | frame %.2f ms worst %.1f",q[1],shown,flow.reach or 0,pops,lost,jumps,spins,overlap,worstStill,cost/(30*55)*1000,top*1000))for _,t in ipairs(text)do report("    ",t)end
end
for i=1,#tracks,12 do print("[PLAY] TRK "..table.concat(tracks," ",i,math.min(#tracks,i+11)))end
flow.update=realUpdate G.taxiReserve=reserve G.taxiBoard=board G.taxiCancel=cancel
report("VISIBLERETIRE64 route max generated",maxGenerated,"active+pool+parked",maxStock,"visible",maxVisible,"parked",maxPark,"sight rays",maxRays,"budget",limitAt)
report("natural taxi pickups: attempts",reserved,"stopped",boarded,"completed",completed)
report("turned at junctions",turned,"other curves",passed,"came or went in the picture",all)
report(string.format("route traffic update %.3f ms/frame; %d frames; defects %d; longest wait %.1f s",trafficMs/math.max(1,trafficFrames)*1000,trafficFrames,defects,worstWait))
assert(trafficFrames>0 and defects==0 and worstWait<=48,"R60 route acceptance limits exceeded")
local mn,mx=1e9,0 for _,e in ipairs(chase.net.edges)do local d=(e.count[1]+e.count[-1])/e.len*300 mn=math.min(mn,d)mx=math.max(mx,d)end report(string.format("cars per 300 studs of road: from %.1f to %.1f, cars %d",mn,mx,#flow.cars))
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
