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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BprQdA0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3a}90Gdvj4edaOlZgrgcieC2tqJ2bAS#;G{#bXW{kof<j)929mWtwt-^FHXO0KOcsza;>+m)fCw7bM?k;V~m9I=-9^i`ysdo_n0<Z$60umjCXPfyP#pCbWZ(PEyl~#nCtRj2~3>0s=$tpO+#?D8jB*%4_$zdcK6hOGIeNa_)@uhUWwzN)l!n2X7V3q;}w9m?v!&30lr~WxVGe`;7Cf9}MB<aHCkw_quX3)T4f;c!#0HB!fY3FBU1nww1ECAx6K?K<hCa|}Ljs{y#k~AAUKpd>s3S0mMFn|Uc5Xtyr+&SIHqm8Au4;Vlmpl#r&e&&>{lSwK$ubf15B__9(k|Vhbo1Mv-+~wGXIF>|5Clf2RmNQG(Bgt~z);eX0PTD73_XC6k;>gxLT^-STGX%r~2Af)&E3PmQ>*?ZJ^R5jDhYAlU7`_+ZTeY1K?Wx{~1`;6T%YhMHuMP<iI8?BXMkC{|6(4u+{Qv*gy|LwVFy3*F<*(BKsd|!N1f=m00RaSt3=t$;j%=kUTbc1b*-TK;IIh&#0F7Ad3~mF4=!j_251D~xa3dgacz|H=5IH1*WC#Td5D18aDQhiJc!&Vf(2$^J=~@X(TH-(k$OPZIdV@P<hX@!zA|!0BH|!~jtO77VC|C*a$*1d(aRY>h3Jn?=++Jz&y`^k11|TXx=5>s#o~8sykakoh96|XyAY70T!S}6vL|?f9$3)}*-^vA1^BNF35#qh)#52ZEk*1Srs5b);wgLw{G#*IXaexgnsWjL(SD^6_O?O6s0T~DPB0xf+5n;0jCJ^qZppk(HP-tYJV@5gx<U#fS7)~wgWrz?Z1*TRy$c{4`HSfFijb!+^Y&i6G^0}j;9lbNQ_FBlErwkAXsakxsUmHO}M8t-`g2S_Vb*_=VaHMp2Bs#h^Fi^}t4!%Jx-HJ6;0yDOg-d9(A^_Kj?iXDqER-m3PR5^zxvv>aAS&g28H*zz@V_tcxRlwK-6?EVM4S0YAFz`U35fMRx1Q6=IHv=D_fCVHVL4pQ`hY65tHI4?Y6#xwZIN$;jU_b>(L)uhTy7oreVtn;fZ?1St`Ch5!o%3|7#Z|fiF=LNxJu!?-yf&lGG<w~v!vUi@^`6vZ%IvaUD)p}NN_b){W$GDAywS%f%1Y*b#&UD6xkDj&6FOd3TL@xHO`gePig`e3>L{aHDx9j(GB7S0%<Fq*lUVu}nT2`0dIe)W&{AnBj-D-y8&9=TX(Ng&eQ94pi(B;K445UnZ2+{YVtI91`Rl1er*j{f<7$4$Ezypq-0Pl|pb;%|)DOQLVuT+^fnfF^8znUx5qppYdU0c?MMC?cq!tAs%lnPbjAGuPM44F#<9K0&{~wfz8BR5!4yQ{Wl;R|Elco<isgi~4BbhjN#cxpSSqj;R#_7o{x`p<O5rc()_5;G4saIt#bSKOf^Wv8ZE1{+;UU7{!y;yID8OCGfg1>ADXNPvW^uDO63M+Y~omcXPxX#<7T(9k5c)x{Pd}7TPsc?E#c*UamW#J<QLWcvyh0oZ+i(`IvMsfsSuJ81V<J1{P_?~P)3^#q%^Nnbh=*$mF{LZyDZXIh{I_FdJ>D<|&;L&FO*J_9IrpNyXp-pX9pZ|H;K!-bw8B@78wJ}P#Qkf@Q7KU#5(x<11KBPmRJ}nuy&3#zaV=Zx<*>SY%JC2MTNB#pL7(tzN3vryoo8{zp`$gqaJv*sgQM!Pt*7iGF1v?I><1A!^@N)6(P`>rNll+5|%ueE*#(2f^+oT$v5Tb$RGArIi1*^8&ZKHJ4C@$G7n2w{mEp}Uk9jjwOPFbd=lm)Xa%W|Jy$<3P@?Yd|$N{ilkqOxOk9OpO=waY2mCZlixX4U0UZTu4;5h&0Lmepx0rG)AH3@-sMZrrT$IEA8YXc6IjEbC2*fvWCFjsiZ*dO)frc5-v$TPHWPqnOD#=4HSTiQEYd^DveKVla;35zNH%*QTN(J4|{;S?~Qm^68pxJ_(g+JgYTB78DD}E#28d#>in1TN|SY){sa3c$_f4NcjgPN?Y~K*y1cBOk>1!l982gV_2hW<%4#5F?u;aHQm27lQiu|i>Wx(sYNea4M%o9EM?`6P)umrf(OOV=gB)}7~W0alX{{!!h9_-qSZp5&Pk@#Fmp1YMERs7{YKZ5)?SP?LR<SV+lcy$QnfTb(Dx&wt#Nbl5O2p)!Y3#C{{9&6H~CJNCYq=v>sL=U()7g)N*8)^vRP*1197E~*kM26jnH=#DcU!nXWK#S@NFJo<_Q2+0=)VWwN!=;2wI{K4hK_8gMUku$~KW#=$)p{MTto>rqs6cxprh^lnM2OGh0f^3EhIjXE-3HcygR=DNIBoe|1Cly+-2F8DRzjJl&MtQ@}xJk-?e}cAbRK^3CEooIfsMy}z$m8WOz}7L+u1IC;L7`i_*pkTPGRZI?>M#X`b*?mNz(uNK5u4(GOY4`z!JdFj=7_uPi@CiQUm`81a(rI1xLu$#~1v96h3Iv<>ulqk{ZC!}neEvm0D-h$#xE;gFGZI}g95n1e-piGLSJS)o=+w7Kd&nOyE{t1m7y_M>Ojykc0s%_}cno5%D@Ra9EI8+RSNPf&Ea=E1m-y$-y#gkot!>zp&^(;9c(4f;D8hgF>S~_^8YGdb0kHch+n!@?qjh!w^7S1=pNmF?x`W+bKzEomK>Zs|g)o2|qV(D5kP3M-n7bDn$?TPBB>!agj&SFuA$ZmPBjp&^*dL){oyb)&na=lsVYb~Ch(vyz<FTbb^^``dyL+M`ol(d+>D5c4qOqNP6SpI7IktZiG2d@^_8ZzMH6QBIQwwF%YN~*P`T7pxA>69sjfu|ayOCd-yq5;qOoe~Ku*aO6fQ0j<qOkh@PU??WfgR3Ob%%5Vxghp2?Vd=&iG@zJxg<;p6*M-obbCryR{=}cSzK{AYXkGsL%VztHx-57>t9p)GmtU4^{DL>z*srEV@r&$nREKWq#b<v3-{g5b`vnvK7zPluOerfZeeIzj!w-L+$Kl}rg1Iv8QkxPI*;_vH)@Rleu@+2N->8s#sySA^Au|(9Q?`#shKGct4l2)6VO9Lu<>Ni&w$gu4uv$t@_wg_Yde^f3z#32crvPIOpMb&uEGkXQu!D#4EEw;=!ENoh%VuSCe}VYsh6hqBVWz$>m#oX8m@fq5jSyOizU-ndmuqSe)UNF<3qDBl4Hyr3o_~#BaSq2jI;pCvf;wXwZv-!1T)e8{R)cJ4Xm}tu;dGP9P3F6I6IlVhB5Kjnw7J=AHkwzPw>B9|6D^IbRGL_68Xzk#C<L-ELTTSuSk+tiLYK<@kBj6kljCI9RS;=K&PE%)YnT)=8yxa1*GRYqLJ%H67pPL(wmrAY<mIH~t_QrPCLfv1?PkU~37;U77=D6_dxQGN#x-`vicvLMY*q|{6`S!{Y+CH==Iyp^+qP8>J194WJrWbcyj)jBt-7|0Eo!&(%ehz8wz*fn`BNAMJB#Ej540@Hx~68SB-E<dZRAx&E^;b}!yJP;Y+BjES2bO`TJ;;}Hkf60ud8M?Im@an*DSv(*CduDsidTG&Oer<vR(!=iI?nr0_RUI*BaMC5W<5SFFbhfZv@uVa`HT)ScQ3o&Cj^&C%wuPKZFN<;Q^)^zlFy`Zn|#6iQ0r*MnPTnfVv3n%nqeQ@r#wVtNC!|#y1>J<(h((#&3K9fD&VhtmHrTW@)~!sEv1`5$^r&l%;%^);eKoCARif`dms`ZJaxb(4{HLO!94<k`&>D0hj@(^fZh`vnGH7!$1HiA`?$VBB4AElQ5GX<bz8U$`J*m&@@Ryk{M+f7yu9u00BTi001Kdz9>iRf*+cb%S5G;@aGv_fdKP%DB_7R6E&DC=;YX>;@pe8bovzMcwG{LQ|~go|LM*Gl;2AP^7F=REi3a<zysLN;e&YRjOvP6b$Xq(NH}l<uk{(H=3@3TOm75KJ;oUV*Y}jwse$r{s(A=$bELjn18kf_Z)y@#H6=qB?d<1;Mp8#P=D<?vh`Q%t>mIAMyPhYa@S@2mdkO=2b)0N68lyn8wgOqGeu-e)BYYO3y}pfg$y~kOCDX2V)641z9TWoZ>@8#>yC{dSdPvkceMjlAYK1K)q_SP}I%R5W11!!&DJ8Oo?QQi&b{%x9MkLc@8K7WP^VA{`ElS{$Q%u^tsrv8Vs8R=nKpJJp%}|~evkqKnt%|26Wj{80JI8gbd@Xn<r%QVAKjI9w{at24&1{A@SV$ihK|VainAw1gVAvYP3%Jv10FrmNJI>YkUy6k##vm<(V+d-)u_Z9nc8qC>HbmTzWdNLxm;MgSYM*6I5)itP@R?DuRtzxR`^B}O5{Lmnr##|-Nz>1S5^<3#eCKWd-R-J6Y8t7}+?>6Jw;yu+!bIbndzxg*v3@#m5-98;PY!yTP>&FvjKdsV1|bo;WJ5`#&>6g3VoB5CUxWtNF?u)p8&3GE;Rz_}*ck=K9f2w@=5_hBkdLG4yuL$eAe^%YuI;i4E9aMdD;{_!3yem)z|+UH_(dgfp)<yAgq=kP-k{S)W+=-RTVld3MJWg*rTqMROyR9@OF}2DF148r<$#9SjdOw$k<Y(gxUw>p!Z6GJJrWsf7S>r=@kRsWoRHuGPNmH$!$DeTvs*|(zM|_p`@5Cci-Su5vbHQKoXqYn;IYp?D8q%vwfJX+j<g70L+~=x)j(}RD?0PXxGQUmiJ(|Gd`g{mMbeCBnQ>b(au1XI`NRJTZRI0}kSS{7_4J|DhDo`@mgwJ*A8RbB=f02wJ`8}TfFi9aw5Zl7Y-$wbJA3nhMm`VaQRv!R!6OT3qRZEy<3CYFYe_qHDrEKa%HHY=y(yIVx>Sqf%Yn+t+K`*z)x^_O2;4%9ASbsT!zT6jf>`t3hu!yx)?4?$m}m6Pu-UP2PMG$@>bPI~wlF8E5%n|f38E6=HgY%eSuMi8oUr?n)S65q-^-us?>PaT_tjdOJA%0@M6;9CMp8ma2o+%#2006kws^wU<b|3fh$n#qxyXp^jd-syK2wlvmmJ?{+#HOarTBgtSsf$sZf?a5%z12rr~q*Yilc)hm&xqVj>qD3R~27T>cvK!UU8|9BpF76Fr~e=>LWp7YctbVX7JFgbl)@3OeK@Q_k%~^U-<=MwbfvDx07hAeb;thsl0LOQZB34ghucj%)rQ=NEf71n+Y4VRT8y$qNU&vIu1+!x19yx+P(qY>k^1(dl;A6o;3`ry&xN@9yW#NmZdA&yTBHR*WhU*jn6)%pijv9G1>45BHZ=L{vbLw&7~YroKMmKjbaszf451X@&!C{L^|H_4598>Q4Q6|rtFmN1ZjQPTo@C-=-$jYNMW)RRA4IMV9z_~ZE=#kg}R#iFii+OI1u*$tV^z=r?h53)Q&$A4DzdxT7x_^MpOA`(a~`OFxS^do$1q7G8(F}cmv;q6Jd7WWyyW0Jm@5U@X$6fJeu*Z40ZsGjM5DZZ7aS*ZML+juoNzkwwXz~vUOJ#U|HsOqHn!caRC2f?7$;(A0{R3@&w(Uf^Fi8U2r8yy#^4Y>p7?&=#{D2V_{ghW`qB<u$^yXu(&@!vtly<_5N$b@)rLIV7$|kL#3uC07(6&iLL~GCP)xAqcrO1<wsIe4+g26PDWaBxkmhcIN9>5=1LE(IFDG)`DeSp&#8}lAeF|N9J|gT<vKsTz*Xu|az<d(*AY*1OwPkK*cQX|@A++{7?Xu6g)dGJd8JeR9~ci4pb-n77esUTo`Dj{LSJ_(xhP4(WCcF3W4U)vd`ZY8GVX!q?3=>ltLTDefv(`hi({q-lS$nZK^-(EPKd`H>y+7@yjMCqO?uvIx<#?4!cN2I@F9{ew3fGzcq+&#)TlrJKZNRvVLGTcWP8uZHVtpvBtB(G4O4WPVkW6Ic`=CvNIyhD2WJ=Q&_ss}s0?lIgV;Lh-N0Gicr>x5euP^P@s!g(a8$(pFVU0>Dig>sj$`k`aM}v(cM|i2_*pblXdS`bYu{D|3=t3gbjl#mMjMAfTSM!w*{+1)Bc<(lQo3-Xty!h*mv4KdN*9ckU#pSKhz(mUMr@ARe!y5FIGOPlPRkC}yl9f|ZFwEv3zWxwqNJaJ!2QJ~g9a`Rl8;Zhy`9?#`5g`+zji`?!@$S5yEVGUxxd92+0C?WO^70mDk{!inq(>uR>0y;#-&6X@a8y^`)0FGqvo?>!Ei$hEQQ&Nve`eA8T@bs+&7=7&q>sRzN?X3nrxIQoSq+qb9EWBW__moNv_H{$`C*;T@S@zHF*}ypHm)<6c*!|Fh_EsEcJA5wq$fJ1ygU@$L*FH=|ZWx2?~8SN%SM?KHs@XNmU3r>Pa4GoRG@R$djHlIcV8$yQyQsr-E$K<*xYI*Eeo9l%(U)8$a?Ei7pt7BxxN(5Qg>btC$>@josVjMC%|DO~h;<6*7$BI3o-hxH{owdPPX8zV5^3A|is04-=*p6La<QDp8%tP`rrF&|eMvK*Z{}voO^xP}=*~7w7bi@$nHaO_xH9XD8|wT%#I-;Sfsz)ag2zQl9O8GM=xe|H108elOztjFyM0JK&D3>jf`a_CFsGT>_(|jr>92Jr&fQeiv_^16?r>2Ceo&CB3VMv0vo?h|vR%b_M_m-Js*Kj81$4f#{(9Qx?z}Ejb+&O2mCi{?Z5vc%m_EV@<zj>aH|ufqG+Jqc;ZhVrWAWPXP`b?CbHgP(^=#cheo4p8)9DK`mn?YE#L3E9t_vvmOtOw)AtA1sUSSzbB-xkaMT-;Hw3Me8$r&T)iM0h4??RL`~rfI6;ZA8Kl5N(V$XsTnbdlFi0#R{{X_@;5C6|Le7SOjg-_XV5`i_Q8!#js44N71Q|I}!StE>s?9GGqruAX4!)<PtbZ8q4V;x*um~c)I6u|2r@E5Krphz&-oMiH=TzJb8@4n$2uw(m9%Msd>y&RERMmlubYQ#nWC6xs1MmDzW4H(ng}{`FH4{$kj+~UCd(&LP`uP#>aiK7Jc`Je5eiLKlJIrhDAy@g{vd(}_Jg%n(H07hliYye7dHo}8bn(>l0<^`lLen>gb}sp0HM(JKumt_Y0U7(x>>|Or(qSc-Q4-tf?~BFG3%>5%eT1WL*W9|OtUwYforSNFXIc9QjmL0)L7#p(dXvdl?!<0*(N9&rHp){9V~~jpIT^0_UikhmR)_~YUz2~G-y=E~#C=WlCj<qpjtn^=JftLY(w)V+RiTkSIq=i-&iA|`wOp#N{OCya(j7U%jApO=iNB@>=}PN^UiPQwRd<8?w-R1rfFX!<a0hK@l3r=9q{O_9)7w?p2|JOm{Yow@U7}J#0i88Ee?LD0&Q5&bkOJKG1W|C5rCaZ3rI%#2-|D&mqlB)423*Fz-oe7SoTt#XPMPEh^uq^oL@K^2S?p-p{T0bO*U#%!RywtA_h*G%N&H~=bgkRvxi5Ym?nUr{UEneH(}*x072g&265EJZ;k5fkR%tpns*ug`D<H=F_x!FqCuBVd3%CRhe1w_dVI^9xViC>CHE&5&gm2U@peR8+m^PX+y!_rtTdIz7MJKIFN(E_0cAkBsP+E>21=-(=Z$`0zifTh1d&rmCCxzJ}D9^Y;k)AW6+;ENrQP^0%P0700nzuHky1NuZ-nCFr5l@(&gT+nckIo@A$IAScGi(MGwnfRG+sZzzWdj&wMcAL>0g-G|8APFPSLHoUtMh}b1f<8K!;3UQ#<wc`wVl}Qk5b5QxDMhVT*&Q}c9S;r_+Y*aK{VJv{}_u%d<_XFFl~_}AvN_~=1;cQ^I|PtZtIHyZ55)EuS^G82$h2S9HD-zGgmkEhI4z2au%N``<>bBg@Pt<?1|E&9!xGWk|OX+f6<<*osn+VJ|i>g|D?^XKJfdjSDgx2zNazkr1&u;Mr6(w(xD;sL$txz(x28u{!$E6GXE0geBk-LWM)2X;4qDvUY}G2KL3#C``4%Z0VUI>y!IUDb6bIu{E9W{$Uf|)428>prR6V75faw^J|$w>_q-Pz-cNP}zU)LDG?87j9&ANzsZm~B*@{@U8a<((mxWSCS6PCj$#~MFoo}H}DF39f6(}LgUzdBMd9d<I|FxWq_^^iL6&vCU5t}|R*6Ul~XS#AG&_aiP8Y4Uzs7Z3cMm8E_X+-hv(@<5XocGXt-e&|lGuqiXuYt`)D{*c53$?8AW~jzl5#iH-&Dr?McISJJn$}6qO#@^*CT#&C@>p7+avdIvP6B!QZpc~-V43VX;;Up~nkI#0dN(8UaBK}}=O72-Xye_Qj=Q_&HkigdwQ?rNUQoWjUf;2!LfpJ;mO~W`I<|5ir3IFA<FUb-u>#U~@St6P3{cGoYXk<FaXgX00On>@6oAC(Jq>e@LVg)C;>JGv<aZ{S0*R=Uv|L&1^AaqDp6Wtv(|)`N!od*aVz2n0wvpnmoOqxZ1Sw({)xY)%9D{l;2R2oKVrY!pu(lu%Phn|K^qw6$Xd*BJQ_h-5z^Ux>1F+|^1Eh<5T1WLNpkCjvIvt^>FIc|RHtc?qC7HKP`UojbZpzhA(yGwWisd}uI$2vF1GxFgU{^`knu#26oKqJ*C?pna2i7_lw3=Sol=RD}-$IHvsoEO%<crsYdN6qO=gZn48W13CQfpO~hF*0F8w$lF?sq8-3z5a(XLGz3s8h87fHaaOq6?`VZKQUwP;3K0NuLQksofM4E5lm6Q?adxNkklW#?Es<)LrdiKBHQS-&;-2&prX!4FHwP6K-jsqNg%j0*VLW90R2km<OYd$t3HNavfwkB(uXu+lE8wIdOp^%RX^phwD@<JKU-n{J1&K1$Dc5nOmD_(AAy<caxVS5jjppxyD*dNt!B;ObMDSHq^MI&~0*H1z{DwcMAY1J_LP}$G06wZ?bCP8+=yC9rj556y7f?nC-G@Nol&PU`1!MMXRok?Xig^UG7C?n(E3)zCb+H;iQsAZ`scA>?D(g3+W=9cooLjqUFH{HP6zxRe3r|hi9pXHdF)=T?;J?Oj2T$!%=s~pjh}v;S(F_L#-UEvf0Wo-z(FvVbO5`=J|M8$*y6OW-sx|WLiSA5ldu>q8I>}0k=wA*e{me!7lI{NqGf0h!0KGC*#IFuodj9Q)Hu9>2S*uY=Q}_IpLA&FwUuZyn##B!jGE4ERUn@v30SDKwk-O+b=^ai(>i(nDd=1Xtytkz~IJCBNw9Pb@mYH*=t5R-4sQV+DE1?aJF&N1v8S1yC}3)Ie}s3*!^goSXB?3m>yenr8HaHqzEE%@d{Q10)RhA+OaItmSOCj+8z^sJdb<T*g)iQvj{AR76Sy}db`9))mE2M2@ph{=&Y2c&)9Twc=DMXLg5F0DS{Zj0eHwn2G>(GIa=wn2|^1cgieFQcrfWnX#5eLGS8(ZxNl>i%9}SDa-@(S;@50lzG7Z}CJ$5I<qXouX~%Hx01qLe?anZc;}Ox-A;)$zSU?7nAW{Ye{w(ZWhUHs8$LYa<NQMGnV}+4vPQD6N)MFk>k9>or4R#uEQqzP$0x#Nc5F39UF;%8VU~vngY!~G|;Rl$no6tW=Jpz9*v%`ylEq$8BSoG!hLtfWx2!4fippz)M3*ctVF;&bjTEKBo<*B;7+Jw#?q>${S0An5lQT?fbAp@kq{s`s<OD_Hy%1BFsJP&Uv^s~Cx$HfS6{u4kx7wgbxBFJnN?bKG;JZ9Ye7g430lT<E7Z4k4AWfvbrnk<LeeKTh3G|)FHz3Uy+d+@M}zlrj^?@D>%0e0M*Hc=QfGvHQok~HRT4)52h7WN}vVO148uUTSMEf0+KD;5#&JZ(Cz<ByP!pB4*l_z?p~)cpDD3p<D)W2liQL1vH$b3mXupa<~=`tUX@MKpxnW$s$>s^FA11h(M;K5!qcQZpCwIKpTsloXQK<B`I>Y9%)CWoxcYhsu+PZuBE%(KCbTc$zT1M8@ytS9H)bpuY^*YU4$oKRAFo=!$shRM^CE<4<fx2&+#B6)tKV-2lb-KKmU7APyd>`=CvLOmbp^FTyA1cx8M9_IhA7C22UFP1ppf;o*0hGJ-(Nvr6X2!1k)-GX=_InQG;y9RQ9Kj(BUX<BI#fWpy2AC>sadu__`@pb9;{oIg>5D?FgkCXx9X<Gn|#tOu1YF}fXZ)gC}!#MMiwU?=ns?ntAK8_u)9cr4CDUe8Nb4FEi=7V=Lle#)W?fSBn9o?*GUyX0?-vij<1st0Jfu{+g@{!o;pY<4_aM_~wyT1G@jvv$#ZzM5$)0T}H{%I&-Jf}@X_GZ*0!>vxy`J5MAC3nU1TR+U<G8i>di35?>N$Mp@8C(53n<aCDz^(Ry}e%4u-q#?`Jk5nblW*I`wHR9xP5`Eb?b!6zlP>i=419@R-xrw{<l2`yx-U83CN=m@eSs#+Iq)syt`7)i+^jr;Fz@JBC*1J|+Jh|ul0U*;dZW2-cECywxgBjSCmC`FbBSG(Spaxhs87(_Oens68_#pN^7T@;<7I(SKDM*^>=c>EfVlH<E!Ym<VbHV-F^-JkplludewJvI!2{g=#y@H`xR)@$=DjU(TP|D}&=y-R*^lZ(?m(ShI3S2k%ANvdYp%rfy?dMW8<Dy7NUfI*_li=&AO55Y&F<_tlQnPz;uBEo0fflyG?q+c`InCB%qJ;+8FoOI5S}};Cu^|=Nw({86B{=#o#ie&b+2F;)DAc%~<YqoouzbGuQQ*pyDEF9KB<z!g;-;$*9s5DB9}IS3NfArTkzFXop2^rT13$NXHPrDv=eX>EVts1wl8Hrrv#_5^ro=JHm9`nHACTGrK3z+o$fc7&w#s<hS-4{B@<r<}X>;RnR}Drkm9U4h;5xq(<wf)uf;~7U@-9ei%f;j{Z{KAK^sAvBcHZEF@uYyzT+Q+FmD6r73Gp{ipd3OIlD=EbP{8qG=f8z-PPgk#3l2Q2YT4YuHya8}Xulemy!kZ2AdP?+a#{=?2iU3x<^Ax54?T?*<}|GgOxA(``;);S#4JMlUV_wh@df|^_Uj%Gy=7j%qDNB2d|hL5wJvNuG#a)#A{U3=eGz--ptVl)tzHxOa7>Na0^3d<NOARU1LkCkr#kLceBf?Hza!FWy#Xd}O1f3F#&b@Gn15JNbs`U_v4Fl%z9gyDBYRmF5KGYL{bJBu)VBJ+Hp7`z<SD}n`iz+AoSC5%EuOU~ks=nXI0173l@zZ`f&R!<ghL~!N$6OErs1$ss}_ddC~k}Nbq_pLmxLT#>zOIiGN%uLf?u4vR?P5aO{$H&>8~LHJZS`M3=)gLuS=6EIbLT`+K{-5muGQMwE${1gfb~!9=NuTc)P;KYBeQrV|Gipi!FIuYh|o)N7*66pBCr@A525cs2iMvZj{3<VWv#A%Jvc<w^HCZGAQ*6xEUCDaa7iZ(hMQ@eCRb54S#NPO#1179HE0U0|ai1g9M5Yiy_^C0Pr8k5OG4|T^EC^2Dx=(0-A46QBx&*?;f7qCQ>OmmI%Yk939DkLO*y$*Gi57r7MLpMb6-iJ>=z|r(SWGV#t`foO_DYp)}NLMWgKwzPBTua;;>z#r9QIEN~!aN9GR7tjOyl@Gx5bB#kT5`4xvY<1ivOI3hm0?ehM&9Ami{ND_%l2Pdxwplb)j4wj=XuI`{5v!0L`9u5qKF827-`kL?dv=Izd21Cd@fA~UBN|cw}e>I3@09Zp5@3mq!fRyX;xzx)6I4?0Eq9pwYk4dm$TI(H$g&SX2$X<AQ7V8D}+Z$sf;nxM#BhWrS*XgTS@iQ%uM{Z;)(|5@jbGMAo_l(Wtv(wfV3P)tu(TAX@=Rv))d?x;aK#5USg?4LYS*vc`R+rm>4pZrZSd?QmGI@);Wh1hzI5%A#?ir$HAsH$TDagUj)iRqa7iDw{Vy7F14(J|a_uO2hggKsg&>NfKt#oX>F<lyhyfqEATG3O(`U!q8Six!{lW@zF1NSkAjWL~GYKj)+oS3ohszD)}9?iP}2Uub=Mzh!hDzyuNON+s`#5jU0>^QL-MqFkp_sq~%`M-_g*vKdEJH(}{WrihO>CV;5{t2X|EcI?krKn=S%9X~*D*u$(=E@NOe<wui@6yfsALk%!V`fj6VOFVFNaKYTyVwo;zikUKCG~nAI479i;v2(o7kBP;kmeAarwIlUdo{<?xw-jhG<u@G5l5d6uV<^&1tgz)65we^Z&3`KOl|<viChpz$BsEdjOop^Y)M@MI63(ZH%Us7R2-H;u$km;=;e(?)~q<xOtXmY!GSf9TJ+G2@TCH2r43mD84(O3YYu4B6drfK84}-CSR<`820L;;WrA0lmmv%Oe57MYDqwK*o*JuGLE#Cam=+Imv<E|}Var!%^4>GuFnqP;^B*RZ|8KAO5WwNa!KctFAN)LU{-EW7DVD>D+}2lvtX)x(s_Q+Rejvb1=xMI}J~D}VdBkIq8$5gArR=E!<p_PKNlX|;4HQSfmTzlm=W?*3w6Me|zs(IEf}GWU{3)2d(x?b>i}=YwNPshdhr6Xb&&3C+W?z6HH59cJBJkEY4rcHUX!(=3OBT4dBfzRJW81emHtaQ$*UA(K>e1}Wgh&_&8xEopzLgMy<JAQ}Y>vjvGvQFG3FxpOq60jO@?hWi9xw)b4j%oAsV~^Ob-OIfl%yj8yGs0S*z=GfT}W$~ovTZYYSii_Dq^xki!2Oq{BWePZwT-->QY*%YnaWL7oE?YXt_EqUfWc5QhpFcOG_J2GSR8b;NZ0vgghK2vJkN4I&sk+7?R+ml@ldJkU&PkS~d+OLH)}>pFj=HUV8keG>j9!M05+9d2!#8-tnBV*yBGA*W};0cJux_DAp}^>lpr%kYR$u^>YecgPllg9#9*#t-e7CMZ)t#)KVZqnor>4OUA*|FbW*b3$EYh1YkdvS_C!JR3-BH;hv;(-gc-6R?uLsm`<yu1fn?Bv_TYN>C@gj0V=z1T`H7XZck+%E=(jr@iO5V<@3N#Zt5xwUr4O~<pRJ+bVc{^*L79a>{g^CZdLm3(-_2<R}!(>b@vEKjfRgljKT=~t_~O~;b@*eC+>q}k2oQ8QwbjJ8p6dv9n;p8K|Btxcin1)9%7qW&LzAg6}Xf{c)P#7jt6YRFV%2ajr7SFRx`30S&#mi8%YWYV(rC07zns&!vpfFb`jP}x|Y!{JyKr;yoiP^)kj5l<){+P%t!G{)Z+)3V*6h>3~t!X)YIYMN(+1VOx5q3SLieU_Ij6cpp<I4KaZl4w3TD!fRc1Fl-K`04F;{$JRjEkMIvO;(Act^J-4bE;NiDvVjWYO*l*g7JnLrsDe^o9mCHIsZZHPmoYQ^HY`^Uxk7C7y|Iq28sm)c~Q?updqG<L*cLe+xWe?AksIrmLGcRyOX4YG+5H=_rHE&&ADy;<n3g`vlpS`ouqGV%I1qCWlD|X<h$1bd8<=m0b;KW{>f8H!whCNhA?qDaJ9;pf9z_n<ApP0y&WF54P`iYUWlioEz!BtwJx#k<#>9VVjWECn=WJyqMR#y}4>(3Iyn(~U^pc@5!%|4e{RN??N;fXvJ|7a|Y{QgR(+An*fj~cy{8+{tFh>fdw5s1l|oy9KuGf7;-tv4`;LaD85g|BmIrVQ%srkbDQlr%m<v#>1zIpP6Z!}J{tb1>p7Nzkn`GJ;=Tr1L109;gheznI0V2q*ZX_iD~p7$Ahfqm{)-8zCZdQ*)WmaIyT`+@pn9BTr>8&R-?$tY71R@ScYk2AO{MvIJRx>*$V$Q!V6D;YPkfk>%YZdZ+dS*`x)38Ex@5c)9K2Ul26BG1f+kN1!;4d22z4c_#DGDF{v(O8K1Lj%|jnZesG7@QQlpgdO*?M%EI|^4)#rjwYrMG~Zz}&p7cwvh;%7F?7FW-hasT$y+?R>j{rVk{eN{TM@_3EjDMPQ}qFu?=;OHmGJACLhkP}4fNn#UR|R?+M)N$ksSyldTrjHZ0$fr;Lf2c7Kx#PO0J4x-7d_Em`|r7e7ghsQvUVbUtfOgtXmBF0fyA#^b+W)ApixH!Bc=?dCy>Si#3T>?^*Pr=o)<fZL@4MJij*T+&;d1+Q4?uX`C}cjo8TwU?<7xpYyMgFK<o^!EAKvBwHnsuZV%q<Sd0wIn9ayT(&qF2!Q5TQ{l6yJ_KQ{=WVQ`)6z{_Z%d|F?5w)@^OUTVM5%1YjHGpsE1z@XT}?~cb8kM8eFU1GQ9%EK*c$NpMukKHn<+#@-o!wQTAaGbTu?hazj-5PZO{``llKlE`Zus))ApSw*6SXdmD7;1)vlu&%r}Oa+<4XN^Q9N61Yc^zvv68p0lkbg`3FK%6lYhJ^3@H9^Ze(X+tt~O18yKVLxw+MgryO67F3%Y4U!bj$|36_!v-`$7>gj$lSVFfY%o&|0^uIVd!}qfGSg^tljs;ev5thfxMx%*N_5UV?cfKCNYE6|ip=>~5QN4B`Hd`n-Q9=2i3Zs;<pJ8!QbL@dD!_<eqLy_g3l1GRhQ<6{6P+b|84Xb(6U<VD4F3rdS0#Kz+W{h65-mSZmqWwztg874l*x>=oe8<53^O)dz|H5>g9&{?_uEBAuM5_#OlJckY;=a!bRdVW>gK4JYP&4RzEJ#S-L!wB`v6?nL@*Sy@s6-nfnv!7&V$~7uN`l`-ub|n_)LZP)i5G6QoyJ%h<6YT!wNWDIn$i!%Z<F{`oR10N_aq^{gENMJ)rnoAoLT9&|;Ef2XIM&dzdI#KoIB5qNcbxR_{uHJNMxz+1PvIieGCP)6%GPOEEMRDr{PtSH~8@$%SJT7g}yHde?IZlo0UqWQ_j<p8@x6WNvf>W;tNv%$yatT<4o(1a<x7GpJ{O`E_W>`e2E$%pqN{nO9aQ<GizSl2Cj&nK&7dSBV^&)&fzADn6UjPzzor^#0H@x+-^}^D`kI1Pkm+34UC=L8|hJ^y`P^1UWCgEquB>T(C|6-rl72*y(BfIOT9nUKbH>mZ1_vtR3J;bbG^-hTjUMFr0er5M|hI5{*%WbLU``oaAlO0r#;MMBV9!@Q>JSZ!^G_LA(k+dA+-45<TSLPVWumY^@`6Vlr-a7qy*5Av^+g8{1ejHXIS#QnDboYYK~Y(q(?PTM<X<x9B~@Vv6cM&0!aEs)d~KB#)Pf`d$i-(Y8l2p{<I6oya_+F4G@72u3?`=Ok1zVyA=Se?mF*9qh-(nSLYTzzWBTi&OeX+ZN9K`f&Z=OWZYO6}pOiK(H1S17A4hiMYqI<K~AGU*M(!Xb+X#t~>A;2)YBl%$mO#2aMkkrwhbz*7Tqj(5-5d&pDkeVcaD~s7yrCOL!4X(ldQFZRB7CIvF?a=1d;TP*wRkJLSlcf57gI67e86z;ReB#yMQ{j>Y3t1po>t6AYv&_h%sb5HmfhSey*5sNaw3s717n0dkk&>tzuEC>2j(Cg>-14gtre60`q3%ig4kZG;Wg3~xpzYXaxKGnsj*uSGT6T<Nl8dP9u^f;c+(Q~9BQx!3P(*48n`S`-a*RAp+KVnm%s+I6Gikkm;T{&EN)(pAH@aXx{e$!`znGp2k#PG1#IO+3fr@Pn4@TFCL6m=y;$AYeMaS?o0xGhR}L7Ivx3pz59iJpCQ_iEXJ6_#0O^KF~XwJ}X^dUQbXAD6)j3JR>`ij!p&{0F5dvH#fj&iHfFc8uR6uX(bu|GaFNR)3uq=cT^N6&k6nS8&U>o_ff&SZ!KJP=t0CANuWBz#t<_x(}>Z?1;%*`D1mWk)RSFTCAV{Ema)bWplorb)5XMqhzz3Ljfg;;C?dfXu;6e>nO$dA9kLj<uGcryd7Dya`AN>8CQ54CUZTAAK2A{Ds9O5%J{bjA2$JUA)FmObY$>4yR;_&~ranIu)CPCfQ2Wj>t-NDsefrYR)PrQQvGaxpyOQhSHb3qqI}0>DbfblSH9@E`z^bW<$%sI3hA*y73}%XJ(hZ<l5)QMopp$PNBKD#=8D1ofq>aHgCr>@pn{lDc;B*bS#v;@@4M~RWk!8S8HC^q>hDPLK&e2hp_wjlSBDTynYcAiROR>iWI_<h`;zV8(WoeFO>39ZYcZF-vj%m!5&FWE@CDiMA?+W|B5a9*}%iCz|#p`xY2~MQu$LduH0N8{{4tJLI3gq&DBb`v+cS=$NV2W}=bhrMBH?EU8<X|%;rMSOC@{QtZ=UKoVn&)3e<!9i2BxLbg$<X&0Rxw&qZ^CQBX7W55n-5i3d(*?FZLdt=2fl=F_%8M_5LF_TZ32IVN#BMKBk)$BC=FcliT3ghgi+ZTj%(v1WH}dDKFJyb8eS(twmf9TE<rK$;P3>e@LC1|N(#U4*5hu2NYG0rMR74=jC-!uM?byso`Z(q?wb9?qmY;&1wGLIk=;;LsMi#FJBPjr>E5{0n^hhrQha)(dj9&=>A-z1RB2vt`)vbKlj&b8D&=UYAh>PD*^Uyr8$7TCBaR5Rm+*yNv*cTZiLg#S(Hl&jS`?xVh43oJb*bhwdB*6{^0b7=6nItlp4ri{8Q3L%Tnj`)^Hhnc2xkUpW#0!6vF!qtyKC2(#Y@j0i(Jv|D%<;IW8N;~Fyxcs4Fd4BUTTraGNzfDorwLR)jZH2ln6%Mz7kuEu?e7`N;<vv(Nd3DK&Ox`t7Cao8i@QIogV*%%M{G!CtJ^GCBYZroN$I}#>uQu{nePl9#9o=z$i+0w*=NusZyUV&(tW{>?R32tc5mUPr9m6G)nzJvJY0*Nq~m$EQ$|Y^Rd#Uyr1NrOdVR)64eYkV1R)*c|h_!&n2N#^{{)@d-a?19Llf=LW-i3l?_IaWH2KFf%E;eQU|hfFN&g<hJU|%e2x)NdsB#*ZcvD-sTx(TW58KOjui{Ng-=y3t02+UO=$l1kK1{nLDMq-MGQkMm=Ce|JM(ZMt#~#>8joNneh`b?F7Nv|@d<|+3Xmj&b4Y}p2)eMd^CxD%N?a~46N|H<{#fhl`9)r$g*4St3Xc>x1XQFmKjD_-#_tOSTQO{;w_vNzm%uC_*AN}E)S0~jd9lM1Cb8xYFujRxSA4uF1?r8C;?Rh4=wyu<5`=LO4anbqBUodu3J|W!K%)>H9CPp%x)C4^p%f@eB|19gN7MA745}s5E#*KZ@((G+AXG7K-GgGPWzBj8&{MM!_FAum&pU_4OJ(ydYpOp@ta1A@{ilwxx0Kp(5b$W>SX#4{DiB!k=8q}=T2%&6xjfP130MMG?y0}rn3)Bcx($JCMJg_*jM_KaZWdge!Ut%Xon>RoOFg$e|6BA-7CXv_zv(f0t~REW>wVgdOP39~qg!Dj(8mDC{v98=3MnRoOrswu7+<-41elJM)ff5B%Uc5q#S8X=3k0UTA}xluCVRzwoW>on0LB!6MPOm5OF-h-;-%I+!$0hEyDwuc+uOc0>z#RqKe#(;#Mc$Us*deUN?|U_*r7sLM%ZVP)by1u&AS?Vx4y8JEuKxRpYdllJ(ttHLk)}Vq8tTk5{Yrfh}umpN=(`#4CE77J9LV)c`UxmRtD9fds;;n)~-t)Jx)S{7zRX?l}oF+)qyOFN!_p9tb#z8{@;_Q&=t;L_9uqm`fcC~j=8OqgmqA1uDao4$f{A#EFSB;Q0Ie5809|Rqoh+fm!VG>ufN0+%#~6{2GaRiC~%*GUB!O$9qD?o5dh)_#vLnz|7}K>3fTSqWcaTDsDmX+3uO#1-EKtiDY^<@I8ogmpTIuAbK-$!6jPQ?SU$6hk}VfQH8}09R)G(ZCsJW3UXqBiI^W?8vd-(>NA;kC99Slnzpu&d*9I(xUYRhILGr29eq<6LXV*>cVNYQu4|3-oT!$1JTWVp5oW~-JUu;DT6w;;@VW_ZzDFbEHaN7~Uc87<Hadupyt3i#D?x(`@tf)Sw@fD$M5`4nw!S95-53+d=1Zjqb9^zy*2U`RjSItcl#S+%lRA5r>WCFOvaD6s-cxSH~v*Q$?0iak+O=+YTFS`*Qc}-=&-EsEaWa%ZWvm}KElZJ}$Nb}9o^Yh{2j>W$tNE>yG0o9g~83Dk;U6^J0OVc$)G@r_96hk%Tk-^2SDA)CofObZqvV`<R!GZTz#|y36Zd;=kb7EM1%19tJ{39T@*dW)YTU!V{$R!zDjw+eQOa7dK?PnlH4yVXJi(@KFErBtL)7>QfVC|KPY7qMV%h${+n=lLXosDhRMCgIz4NmB`!}ub~O$z}N)|;lmiCW<oymqg*S75*lOzi_2w~R4D1t1%=lr!n$cIvHiS#V{6YlAx`2c$e25O`7JP(L+rr|#%3LI;o<@YlTvCsvzW{Pn+2C4cdk4fD%Q!e1eaTTouByMdD}eo_#F>HWzjNYbCsVySCn6Ep+S84p@J8bPy${w_Q{NLo@(=UV4L2d(Mtf(fXrZ;EkK;kc*ja-+y+XbMCcLpu?Hy3fX95gCamwrJd?NHq?J(Z0eG7fL6W;{h61LP7iH#=L=t0!tCsEgG%84QTJL8*P9N*iQjBevL7!-l*pWjXwAx^hRtFt<6~$uPo0*N)lD@sO(1!FSsy79x#GL+{8l#FmUtB=_@M&4YDF(*+6XkN*v%#Q-zZ2>9T<w$*dXvR?|DvsJ`=0W?ZPi74|;YGTg7i5(2)bq^R3F%7+Jf4u;NOtER!^O`@)@EMitaS2}=&tY#ucA^`Jpc%;(~kBF}d!FSdanoY9>Jo4q$XjACk=E!kZmblWp6ycuHCR^GqU__IEIfO$GH2Vocrh|?13rJ200P7-SSn~aqE#(*)j>_^Bsf?@m@IY;|rh4t<8FO6YfOGgq&+g2Cg&aaeHf!`5gTWop>I9lpCI9-!_gCTtwgs}<t;%Emg8h*Y*a|l?9pTJK@_GP~{C(TY3jGtx*@aDc+U(hXvQYZbUHglsyL<@Rf_r#payBW31r5B5{UEiv%QbW)5ipAE{tb(_C7&hAK<vQaw;^Ddo)GrUf*q1c@dRT|bkU!h(6vK_K1*kgPl4?W2?fq~@o&5r4JJJWJDjsSG%$T32WhBVHUwHhZc8blkBIoA=6=ta_pzs_|DBXjg&?y#BHEiBF&~4lpgcB1(=L%#gFJ1TyT2QAL41t}mxUsZ@JG0mj09TT3_ZS03yS#YX_k7~pOzJx=8<5DcjI+B=<57H;Qh?0Xly;p{S)xX3v?T@$+QXWZA@2Jjl^}(7!>1na{5N{D}5!F2*^+Lg-=XpzPxR1dKg5ZCp7<hZ>NS!+t^%%P7<T?)M4y$pb-7yOEENUp$(@nVA;eLyholZ<rgM~=HP1rNu~>|G%Z76z1p<r+BeFn9=TM05w74Qu`M8L0EIOLkErhnF4V#R#rY*buz>dyz$BF4=b-56%Zud#<eZmZND}-76MTb7s>MwHv`EG|==z45JvL6MHbRZtLU;|)5OIV;`$m)iOW1J9K%7#nLSyH5nSRntNVNlfQICL9HxMP)8D~wnnE>);8M^Ci*j@k5bPzh~*$MgQ@31bf`4+9!Fmlnb?eGMM$8E!RHaFXFP;_NG{Syh{Rd35EU}&co1rr@9bLp)D;Q42S+>3WGbE)Edzob(gZk{#92+@qb?-QEL2`hqzDC}H$av{%ze8zX3%b-wp)-2jQxF4W0a*bI{BM8o49Ychl_fI(YC;S6sEuK5-wU6|;1N<)$+{8q1E~w4Q4nDsBUlG0jTc?0l6}m!_i&qd>mB~zKL?QK3mOLJ_SJatwn4YDQY%E~+`BA)N3u=Xt$3!y3`gz>}!&9Pv^Irg6KeBd|#=$!I`Ntynu^!r;LO|CA*}W`4>uKiE^6VIWz|963l9Q}(k>4iEYF3Udt7v{e2eWeM0C?(EpTqW$ql<0?Yxz8u#Le2L=+@=b171kl08MNE$(L;xYP3`2RG|*kUnCdplUEQe=@U(LlYGYV15_g`xkAlSp{Xc9iT%>O3-2kr*}t}};7=6!F3Xu;R~bXK52OasBJO#Vz}^q|+b~9geT-xsawE3p!>{+JgfOBmZh6+I**+6{^fi~SgCLl;7|-~zAwUxYNXy@iWY9rCDT`H$L#)W<jrkHeIJti*u0e|*ymZL~-^cYyr8n)Jowx*Q<X78nXyftZ0g*o)rN*FQ*#*vzKMHly|J(v6Swux58{#rr(=nS#>kcY{Lnc{Rx?K-S5C@*%*mp+|Rm%U~ilT%|^{*QZG6m6}Mnv>SR}SICFyx#z$vS`?kZK(RJ9OtXLZgh@EQBO!avG`st&AOR9;faJd?3M#THb|Ck^zcrG{K!n^B6jM{znh6F^&8|NuO>6{)(5SgAo9CcAN_^w=Vp40UXVBjh!O6W0w1^xHzOH?rJ`&WrKpcr^+~%5?(S3fgzm=rIE29U7_tjo32dQBMKz@pM#|7-a~d^;|hrD0)HcfvYyzb9erbOKPM6a(SNKS7KY29d7&cqshMqdx})BG@`oNnX908O(G(+)RBEK7=Fl-EAy{^9r^v$Mkx@hNr(gne4wGO1)O=R8cFq`NM|2E${Z}>L)y-ET%LjnlX8a+L-OoJw5?oQ*cfu=TdLkziWitYCUd<|1*;F+TGmdu*R6i5`tUvNfwNbJhIUm_RJqh&&?FJVllsYNY0}Ak$be*O+Cp)O~5do-RYOnjhLZ4kRPE9d&E$fjRc6vec6bY1p1n)8rsa1wBP_wiJpm(mpRaig%{Kun|xPD0aZdVf;ma%^exLRYrI_=g`$1Rj#q|R*9eMNT0Ue}0uw1W2<5-j76V4Y~B4euHd5Zzyb8#y0_q#$SA46U+&%3_v~!KjSmA-E-J5e>kxE6r51hhnq@PL7d4a_Yi`@Pihi12xZWUW#!cfX?9+G8j6oW?zJX?`2Mpfk<>fS-U<6hG_^S*M_Y_NJr=KxV~msWJZ%2aww9|piNUwhvb+PXD+13VC<>hf8_l|*->}jqfx8>+*EfoO$?;ytE{$5_NO;Tyefpj?g$~-w;x9YhMF~G)p#w}&wj;};a}etPI<&YO8U0llzU}=>nN2FR<nuytb)xZU$j%%Ptuw}JE9uiPb#B$9F|RUmt$_8+8(jFueu|*7*LT@^%Q}JusJIq#{gqS8@gg+8po?NWV*YHVa*h#MN6A<I0Gz2N_JteD~)ZgO^HmjwOh*L)2yMs4B5*|-|q|JJAO(>*~=XNOezQk0Z(WF-K|uTbLKc`Hn>WXC^}w+`W<NrTsPq-eI#7kZj5HWC7|T)l10nlnsWA@e?($y5@9A8Yc$q{ddJh;PvDdzABMi?UoY=AQN9VT<{8?|8t2bcEZTA2i@dE7ej=)f;nw1O$xuPD{GQSDOb3_@wDhbSKT0VF4-1GE0i|X=ocan#`0@4%c^N^9A(B;8fcOW2x%>r19enp!)V79wW};rQh)X{3n3gzf4PN}-w9u8o3&3QGD;Hl;h{L{=6efg<=tYZIN35Zq)B%&%p~c>MzUjM`Xy(iuhFmI<M~0{9gJKOWbXe*P_|Ws^FU@9q?juJ$yPKSN`{(Bq@Da~z!~4lFA|o}AHLgyB@0Zp3=TgZ;i9P50=b&q-a)LcevbN-yk~@|=J^2IT_5;?*7ID~ye<@HjTG0Cx%*-yszv`)>9d#=KL1$l694A=UkOBTw!t8#~OV4z2>W+E|OCMtoRExaZs}jPfwBpqG<!v{mq_0YnfF<}ta8!$nvgNO2)rdxN=3@9f17HJfO=w-4>Qx(mEmLqG%`gAxK5a&B*?Xpq&Bg-?UW`N=bZltn#5lmIqc;PAoL(tdZQnvO0OIR3CqcY>m0rS*beYk8*ECl{u4zo*AoD*@A3c&Bu5AD3?PlK7yB%=|jScTr;^#M{13lQ0YQD-y0w4|@Ond`NsS^D|$7)XjE(659K9W{XMMmj4IDBF{p#(s%F9`=JVJFH56A)Fat>{)SzP-!I2hvZRoRS9nV$M2YQ5^qh)T33fmE&i5{MF45&O7qN`OS70EFs$Z{sU<2uKRN4%5b*v*%aa7FggUb@7`jh&;pvArdsa=euPY|Q?!&~G^wAwJ}oV`Q^e5Qxeo+irtpd63;RFNkQed9kRvV?H3g5biv%r}*g&Iqz;IJhlHPUU!6e487J-<IW9^puA}Y<?^#L#Y(|2d`$WzRGPfqr`$f|vmlpSoePvrvJDC7Dm`!xz7aR4%xgfL~qThJRTD{NVaEpd*Ml3Qop*Z+?r{<oSeG3znEM@c}b0N0jmy(@y4js|o+5tSM*fjAE}%>kQ(jH%4X%oOX=6D^`!f?C7ujZP6qn^9k8dt`4xU(?$S7I0yC-YF+QPu8SDqalA&{T2-BC`6#^oE54Tw(zW{&HrA%rt}|{xGhnMCXo}xgNH1{MvTv!x|=|3vOj~Ey0GNRZzw7cg=sJAj=lc@`FrqY^<!snj$e%iAScuq0!r|VDJ#G%sSWdImQ@k6Z!bDimM=A@wh^lXk!5IQMMOl2#XdUKe3R=c3K)t45PJf=0^tIV?zLf3u~FH(TjOuo=x{LU6kUJ2b-w7JfWo0MBt8)&ZUg2!bRZyFn!sgwoaBdRAYED^4oI&Jxe*r)Yk};-ya50(7@~!#z_0?N4TTb5S}kg{OkSp?)1iRqKs*eQ37^99P!s}88zRv}p~d|+<#u$+{q1;xMne3(we;llb#4Fdo7+ZC-fqgxIit&U?U@^<ze{e;w|(s@_iC%GGaaYqvhy!{dg4fg+-IA-+>h*>zV0$T(baQT`?jrJbKb_vFqOL-d#B0XF55R}zpQQdx7=4|xXmqX$g23bi<tlEEApwVt;ElUD|Z=gmTSzcH%rx-w-smhRPq_F-^O|*(TR|lh)7LlfIo)E;JF~GW@31wkzdb?RonDRR4!ZU6E&AwsG$ZcH7n!eq;nEV8IW;I!^oa0XXY~*{1_U4fDTZ5Aw>uopqgc*MifALyF@x|MxqgX3{gl(NG2(P>N-?bZ_U2@nFuU45-4~`5V4{D&*}Tl%j%k{Z*yzao7?Jlb)D|tz5#+zLQ*&uOQsuJ5;VFAO}?O70M!}iRyQKmC^uP%3Iw8AmW`>USk-8$Nk)054>ORU%21LezE-<8t@h)Y#V7jBcsyRrpT+NyNw(Hf%U!9pR6`~~c^VlWnFt;k4c1uIOo@9uRxPgGxwoyegD3_1$he$FnU>K25CHU{$&9xeN|uPXJNFRk8XdFs?pp&x^fMM%ZtCtkJJFkS%<tL!-s-shJFGfKTf63s9lC#;o!for=Ek@{dw09-_PcS`IXeqM8C_n8M!pR7;h`A`SxZvs01-{oXS!I;dTuEOD->27s8G<*)C8N%RxV`O_}X1AwbZW*QIez+wZ4@4%uP#;MlIKzc$BI1no9N3#AF{&@k)lZddg^cQkg~|)%^K<aH9(wUC8QzlP(#YHXoDb=W|hNGa9;<Qk_#~VKKv0d_JqOZ-gx@Qd+2mQJ4!94~`lw02vih(uH?<lE%^#6A?<w(gg>SS}B@0fdzlVpU<ZQvsfgN1e2O2Nk)Ny-~s`8>OpQcZ@_3Y(!2>DpvDu>TWcl4!G?h>>B2@!t<gk+Vxb;1n;bxJ7)XYJv@m+SQxs^KxF}$N<v}<!V8^7af&z)+A{ya{NGK&9i;oEjr4|NJ;&m(|pm<mVGdW?u5hfQC7bx=4LC|aB!TBg<;Lt?Sw1#l32uorDgS}5))I_4-c|mhSRy+nq!w_~RQ?!FX=%EhvuCMaHChmd?r<%>!8f#84H@jxj<h16?0rI%)41ME1Z-3m!n^)UDa8@&uTbqM{;Y@)OiLcuY4WQ4*eUdx!lN<>`NB+)c%yiBwo_w_8vy~UPO9%SJXU7zc9jAd?whmtoN4a@xray3OZ#K=vXuvpjbf{~^=FN#_{;+p8$8B;rt$4DbA9Cr@*1^2mj+x^eYIWS0qNzVLJaRakg#q<vHS-sLF)%P5Fdh&wbSW$@z02=GPslmCV#ROMh6btA=}dGkJc;a}?`YdTJ3U)wf)*7MHxNuvKs31cVpv>q7j#D}(xIb-#fAF;ITjNW7X=J-Dk>-@I298ToX&!Z2@ZvV3rbutI1s^7QLz&ej>>`J(UOTE2TJFHSECprJj(<^Lcp0YB$!t~f&`VlODL4_L@I=D!Qv;e@Lgc6iNy#Whvg-Bcrajr@o<q61vV@!8Ym(_4E!y45{Lve`dEuZfdiEl&tstAV7(Pj$LAtHzo|1f*K2@tVS(<LtubuX!qI9FDOf40p+lh-27{4NBoc3nOd^q*UWm)6&Ga<VLQ2NO0ehOVkfIyuk|LT$_<`>-Jq?lcL?Iy_5^j;CrvV^j)S*7sdm)}@LgGoWP!Vt?7`a#}A|#tk$$K4=NXH1J;&KUzETtrTn2><hdO`>qOU(oJz@mX-7a0c0LPE(Z8OE_v7zc(!0m!(BP(XAbItxS5fmoOh1q92)E;^W!5|)u6umNG@(!wr8MAj3z7(E7)>4Ui=W3P9NpFR3&GQ);R88Ln<%UM4ame-!8u5QUP7q7BinvOY^w=mv-4eI|74${Lj=fS}_pt=YpqH|N-K?KD?VtFl!*Jdq|1+`IYZ5}vy@E!&tLp*PlFb~P2gq38xlF{=RDTSz6SQb)ANl8X+ri{cuA@$&a0|yI(fh=8kl1RXZhe9BrM6J(9=#4_E5gvyKLL?H29*GEqrKGg5tkHt|1If>3<U~o$HrTPA=~A{Ce$dO;vi13Bl%mwur$UJVUx-G=v;2HMA7_g{-6jT&jMdMy44V%F0bvg^1>(pkGuhxsKmv(eYP9kj)iPSE!$O%*#fJw6$@7db20l(kD7zEX$>>92LQpQF7LgE(NNB->*kt)GYDq1N<FRn4+^ncj04WAIu(GmNR8*D<1xCT*1f&^Nr^$zg*}I@pWMmq}$ezZGO!`Xc!dGoAbe<(sW~0j(I@B~_Ex7P9sfA-T66Qg2Q165IaIF<mBo+>!krNTj%B71>d}N9U`8VJtSR^f%->Bm$2Vj=6%trb2NIc$2XXH}-0n=k>#~#BZJ@!V=l%)%8Y*T!~@YMRKC6O<sL76U(riY!br)#OY?Dk#0i84WP5G_$=lR5z8X-rm4PeWp|NS4Y6=rMUPkoQ=MMn;5*%E{~Eko*+}C5^6@l`QKs@<v83pB<QwSso>+2BQxO4JvCjSg}kV(7FH#q5opXQdtI$<z}^Z+np|P`MtAwAKR)rZ?2tsc2j(3jM&_=*)@7PhuAm0anp7!oww^IFEg&T#FqRk7qy{w!%kgB=4ZXK@jLBx>rL6yp(3)cOZMID?fh&{*Pm{a)f;P5c8%;@Q{Hr~S@E%Zv3>1I<;Kt7n)BE9HtbYq^>5uz=2TR5{o1<yzsqe7^|RaIZbMve>YU5j^wquoH-BuZuIg6X*7}>Zow~)Q-T1rsn9Lm6^}6rBL&RUzZ|>YGy7#{BI_=%%_Ll0(tLyu&cl~`aT^qWi+qP-W^?UMSCVO4h&*aA5+<#HGAK$TEOKoiUi<qt(FW2l$EXG7e3TVLzp)P-0hwIDV=*x?)@p3wLM%Q$@{GaZ8+jhEZ?d{)om($UkJLG=v?bf<IyUo-@=bUrt?_9%Vx9<229k#~WGV>GFCAwqlm!o@A$Gh+GI8R4McW4K@hr>NKi>9d^93c-iV}u1ZJMVX|V)wh(WM9s?`)l*+vTHZ9@+N0)YwTRNSKl{RTbZ|={jnSR>#Ebw$JNH%c%8l5Z*$C4Mn>1+NzCWygm8v1^c!iix^<zcp6t?fGD7iqPzZHHmyRNAxGe9((#^lQJ89ehs_OpTw=uH&j$`{$Wo70we5kS%@#V^L>bbJAH44Y=EnPC)&(_k{9kO<RZLPCgPS{umqlF-Yv6vXcjMh_Y;&|**W1h_gm;tCXbt}D$2mk;e08?@pAR3TIL_&!;4x>B_KSbk85y;PjqW~?Gsdy5?Aj}wpfB^(%fMh^|1O!_F4fw)>#+tzqdPoOx-q@KFq{Yz|r*wuAwzId!L(riMn<Q@Jtzdx4LZ{w~uXoqW=r4$r{huSy6eu_WY(lcUdW1sQ=tRxT9P<J?gr}8<F#3W~NQ!bMAl&eY9~)pxVinfgj3jaA*ofyn7VqQ)0OQh+v5VARN_HY3JTS-Q9cQD2P%O7JUlvpk|M{lxHCEHE8xL$oo12jl_cZ8bF8-4cPh5+}nVKlY$p*S<zDj-na$@od5<phH?)5Gmf_2_V7%Ky<)xiRYs|va7FYFx=6bTSRX7YM(WBRHAxgfW{3Cmr>9uXEd(bCCiCOrv*3vwHFQ(8scbn1Q1r29o5GQ@s#LEgI(I|9Do{}{?+P|!TuJ%jWagWT0V8w{DC-!M?|!Kf7SC`0VdIN)aFpR;430Y;1%D(Fg*mN%X8WcNJVitkIHU(ABW6-Y?Dy1OqaMGq}$Ya&O(AfrV5+L5%UCww9Hb&4CNAh@9fK$WW=lKtjR{ML#FpH_BykWtd6x-3!qe^~i++Dk+Yi9lO77^H}^t`oDB^2O}LRNDhU1qc>yNhdincn}+*0X`KtlaA2AJFE-bH!4J=^G*d6=p<n6+YMfP-Q*&6p+Fh(;MMpSebJMh%hABOwiA~%bN?pH_|`26{Dl?gRo7rY3X997cV+=(i8palrHb{+vwaS9kCnCwECKrq9|L`-z&DUkupDSrxf&+xQT}1!ejiqXJXYQ*(*foXFu({oPW3olh2>U24xE0sW}>XtEHZ!))PX)V5JiENSd_Le51OXBwK;bDYCusqR;H7~C<sa-j~-t$&q7*7rU;R8NWhE(?+0d&i}5Wb3C_~p;vX@jNP&~Zue$Yvck$JpPR^k*pw>(Kt4o?x8NsHylqFeGt6>Ok66F=oG?;}OoU{Q!;<cs28P6}t#eBquBTd*4mL&b|MB(jvWAmU|zuSv>J{ZBG`--4RHSgthN7FmWJ`;y`VZJyL%7_@X7#x;X57K?c1vIP=NaB~ki@p(k^CWkD%8oW@g<zLf?I7D)Pw_!%5fk24qm9dV!0M&5TB!?IeKtRlYL;11YCiI<u7;s`gNZGLXri!}Ljz*~!W;nz6H4YmZ3lBo!)kWUiL!x&YgUlme}!QwQLVUQXJ}%+3GwugZK638($E3nY$p1?k-=#M@)3TqMNQ(Vg@On%iFiwFx<h~Ndk~|@G)DlpF_|l%l^s>_he0B-NJga6jY=Q}XCFXq)WX2)L%vAN8@9u%P_3&D|2-W3$PMp9HU7j&G{IYWXc8)N(q~ie<sr?}y}R~gU)<|~Cdi2+Eq?0#tm=FD<fuEKFVCHNCNz;62Q9ZU;7&}_HNoj+_!3X^`M&LDg-1aDdaBzTn#Lqg{-zA7c-HW}C`Bbv)9Q>VL+uC1)?A{{gaqjQ6Sws(j(w4d0E43Yu}fc{3#cRbSmDtsx0Q_vGw+lDONRD;!to{~KuKCQk5oEoI0|X9RQ`V5Qfzbn!~O(s{@f)N<|wX)m$kcmHpv0ThUA)ZP;lWu@xAF;>D=gZWf4macMxv92U#hF=#TXa=)?v1yge;D%>4{|nab^#9WeF|9B2f4wP=yP?e1HN*<sseX4!)RuFMFlG#IW<(itnq^&7vKJ?U@rS}y@OPJAVl>GcY|p2XX1Q;K7?_DrlwP$H2MbpD6Kz8hRJ94Q<J1o{6YzZPIf#IfJ<j7ETxYj*P%3Gf6<!6V%waph2o4_&n*&g4CKSpE(O_l2>lsWCy)Ke^<aT4QP@X9#SGJYfNa#ptjcQp8QDM#<g(06m{t!(l*2D$z<SbcbABmUzkL-V$x<Nx%x#|8tD8?g+ok&H`Debg{D5yTS+9c-tT~A+cwfxXq7oKp9z~_(~?G?Wi0`5=yp{Q6sU3<b)iHhfSIWa0<qP+0YLQjLIZ;wjj=n;R+H#;_4tl?)Io2@73p5B*v^F^^t{t8+@tXlzldoX2urYVw&M1aunA)`e#Hrk<oETl?jR2RL-vY03=NtLgbIkO}Zh?;>2<WehA5;rf_{Epyk_0gh#RIrB9VZ!U|BJW2rw!W#=_X9z>Qp8O+rFD;r-iM>KW;)o?$Dgnwq&PVUOV^A^nsd)Trm!Hb*ftxmj3l0DGbCX*x$2W$A{8aTKT5Y;%BYFIcgtzC9RMj_lrFqBjWcy*&oX1_(!+Lb%6=z4pH>AJoTGp>|t+2Nso`!|YY@{cn~f;xmoqbTa|Zqu_dXS}v3-8Jm8gT287Jt^erL&(tLaGin1CUMmE^eW0pd}A+VT1oJ=z$6)FaK=a~VZsOmM?O>g3wRXdL?60+jUa2{3xEcUk_=Rd8@OUCyou1I$o6pLitZ$rCPKy5(ZCLPYqFJlHrUf<-(b!7&-knPwv5B3eZAIHv4T*svn!DRZ(xly9(-vMUsm;6G98IeghTm$lov=`T%%mDfSOo@hBW2At{Du(3S2im@_*{ZPqZ29=z@1_YSW{-y|B~x&*kEUfCKgT(yUcwAUYJ^NS=BMvG$_J2!NgKTEW<rvHBoB%z{rgSs<2KNTUF$!&zQdheM5PvtG7K=pz3~e*m%|Z#q3MwG9&Pox&6w8d7N9wyy+4EBeFPR3bnV`M#n&3mT_m3rC(P8-&%^U;0a#E32dPC*Zt+-QBQdK}(iN$OInD57dDHirkORBoSo177qQ3soe=7st*6H<55T4r*@mGv5$L&b(?(C&|2ais_KA|_e8tKH9I2|4+FudTm*Td*MYFv^5bKKbw5-CZ%|^3NI+p#ZZY<a<z5D)93D`3e@2u`*d|td*)O65SV6TUVmgQY6;WI8et+AQ_nS5VF!tU<O|EP}$mtF#<FCu)j+ORg2rC*p%{AAr-W2{asL-|$YUV@<u(6xQpWe`t`~ijm>;pm0Ej~bkV8850v;VWepIcPRq9}?JF5Q#3z*Z}!IX}v97)%Q6n_-P7CgS9zMYP%|F5!}G&*WN&XX-`Q?#lJemmaEB(QZ2@#DKW<i&l(^jfQL+y`-W3?UriC7UEAY^nKK&bj@K}z5E=cMxxHLg!273U(b+UwX!Q8#zDon)tyd?18ESX<Df!&cs24DlxeVE12u$QT+qa_nOM#zA?CI~;4Y{K=8af097v3NNCX#lrA4r3XRr-p2DCC{7j2E9UpmEqP6CkuJx5jGS|OJ~Xuut_+(*%pp&71HC0OSnZ?}C?q&e6e+$TM4i`Kb)qB*a42O_~((FqP47iYVvvo6dW?d6HcQ#dp3+lnmHqvMXOqPD4^3H`{{3nO?yvQ<P(`lfLZTSSZQq>4xLiE!!x_%YR4^UU&0Uyw0Sy3Hq0f;YlJKPAhdQb6k5LY8z$8%XHr1XClqn8&Ne`?yt2Wg0B9*7Qn`7^(rBQ^wsd5JhXBJnMrsb$~ad#1x6})-}N3K$-5KsRijpSzF_~o^*FvPOy8J-gRV0H|hH(gi8kK{5F5t_wW}Hln~GnLnXi%QFnx@GT9I>80gI;n+hZ!=q|}WEV6U=iqm{I+C*bXK|vM9yP~#7%|O>krci`K)o^QGd(g{aBCiv4%&=OTyCvyJMLG5tb?>N)syL#9)AED^Tv;|gcxn(4LD$LEX{9RI3)QTS2ctkt(TqR+l4E}FtVk!+vsKX4oFg<DJmUFRgt}7Cqa!LmRS}0V*SSSD@^qDU9Ru}df(A9PIE3l60Wp_7=t@*#zK<`CG3I%@dXea8f+;k#mgkB*)6O&(fBY$l#dF$_`<XGns{RDoodL@R0t;~j!0uO;$8*vZ-0R>VntU);3Xb7+z*KVpLA;~wU^{8<cs@zLMC5<!>CoU5&_3adGd_x(D^_F+WI&ROSmp%8v@2COn1l>{ixzO!rAOs|Z(t+X{Pp?;q*KLmLKhz{K0LJxxsy`A@@$6#1XJkTsXn&39*jZmo**m|cS?LRqEf_2XOYsS=UA|;ibS|oGyF`;gaRNLAG4{x(IG(9^}@S&a(<Yl4c}j|fx^>UBsD}-7hpEG?V7x(4kQOW!Nz32^+cP!*jQ4P6T>+fT~P>RVLC+jzL?F@jFQ^%8(}(f9|pPi=XO<yR~YA!K*5w9E~Je_CDs#o;$aK$v}ms%Nt+!kotM(p1*DAo)n*vngJ&}p_TcC4lP|VYmr4L-?2}+_8=5Jpe~BX!@+nCAq?Ns%4?7MRgybRZRK#i*_|59=;eiXt>@cBgLAt;a)SB1FW+&gzvUet*4uwR20lV(0bz_duvc&GVi3OE1?-;aTQqHWhhs=b%xy2DxE(#;(o8{Wu?%M9NrHSc3o<7}FN8R+cdElcfPn~K=BuE>*)1c2RpDvwT8rstxS!m>FiIs)bS&)$jl_^WW%@VUZL!+Arme{=kJ~^IrbT?;|#&y=Ti%#T(DPC0{ppsVMmsJF&3#k*(+1lriK(;l&4WYkRdu(EE&T|3nX)XteiN34fp7dR6t5V^f;!f55>kWCiF7V9AqQW6)avQ1Yed9a1Xn0a$o~i9-{2ooUf(>~*-D|cMkPq!J$?b7vAL^lvr=>@CLoHJ2PLFZWC0wvdIFWg9#dkI!N>)rHUiLpJ*U}v?r!_~$&_sYB(YMjQdJMYCPuX#PvnEPhv%QZm!>|%t1iUdL#u6CvP`z4=YV7IhW5@9MV$|dGzi!cRdXPZfQ!5|S{5aJz&(pRs1&!%k{?&TOuii=#_5H~ebrlqsQ#Bj2Rh>!bG23}_4|zLw$L-X7yRCb19&Sj`=oP<goD?i4*v7vToo~;y({knYA>|qKUrniR=;^&kPrF#8z9h{+3__>aBS;^9ne>0_dsAv88|Urrv*N70B&SFvb#g$wq`*y|Iy$MOu4&<!3p!nQK~9e6R;z$r#FQ`nb@>dMu*?=bwRx17e+2=}$s&meT1W&hBQLlusxQLW@jMs664*`-oPMhva;hmc&hxE<RD`8cwus~_EE?TB$TfA+UTBZ>N@62d60oEI0x36XtT_}2*AlOf^8dJp5K05aiPM~b6A;Cr!e|0PVXx=0pGs|L_}Ke%VF4)sI;byFz^6JVopqHVRfa^iYEG<6(PEGavO1gYqADo<^pv<kD1RrY--MHy95or;TMechwUU9la3ipQGzwbtP%lIP4_a5{h`0d5B8GaL*HpgUbsf(pgkyt$0*4A-bf6VJ+zh>`^t@x~no9fKC0;SiLz=M@f2NK*x+REee;hK*tzXnbT#CjXtV=nV%7>lDG`?qf@;R!1$Jf8JuAJyp->B1ysw0JoKP|(q^0S845{vK`&_Cn11loP+Wg%DGYv(X)pD~+oi;ouYxuq?nQISuP9AKjeWt`kY-sd<{vTa@_EP5U+C~ne6gK<r;<gC*jIAn5hw;AHw6z6_0gHePd%wxpNrlxfO{<bq&`k7dYr2jT-d3eaaCZ8}6n`^OPA8>bx&eNe=eW&!7oLK;NCIN#5d=Ig?@9a^|pym*kZGM9$<W)-e*vq|GV8Z%z72>(g20TW3%OQ3{)@-GvJ7N%giVfdaA5!SQH!HIG8UfzD1JW+bbBArZpp4EK=<g~nIH8KTkxQV8Trn|>i%;vX8-8q$xTZr2C+}K@+1<K}0S_l1ls-cx?gl|-=C`K&0(MN5*%iU^H1m4%{r<;uCKE>D%ZeCpixj0q{oGQKn>YXlgm<k8Q#CQ^YK1|R%C<ZHLy$Q<$x~(@&B=QGsC;W0I(3266;|ogsvyEE;>uzLk{=id=7fdJ>8KosBEJ$sZs~Y&CFx<#5>ab@>Zpfta(huo_)0hGGf+h7o?ul@{_G@G#eA%ZFFphcX}&W%VFys$v8XqZ4PK@cViz;jTbSGNL|_XLYzn>}r{2&?y0du(Am_`REKKEEPh5Y42vkDe#O@(;%970kb`Va`>oVys&Z0)3LJTx)ph^JsZp`FoKb=M>c&=8ZeLR_ATWFtI0KD>W9d1ty?6AL8AdMq|+_|$?OF-x`x=w02L|1Bf_?0~GUeb<XQ;pc2t}@*r`J=_U9A`#mKp~3330TOoX_T;D5&3+?Hqo9@8kCNmi@V~?L`*QYZn|6kKqd~}WV~eXW<}EALFFW8j0)0`R|v(+z4nvr2d7N2?;Cm)f|Z%7bMGZuX_y<F6bNV`b;Chw@)<^2HE1qo`*f&g%X0Ps{~|soI0~%5OaMv4?8J_io&rm9$nmp*aoN_A_pQFsJi=;%mqd_!J8cpc)wG3c2axVcqDaJ-@m+frUzn{9__Uxn7^E}@Zq@tSx$2Kb9eOwc|ET4vus=~MGUB)eygWSDV4`Hpl-yd5135)&2noMeVh-9*8{{U$JG21yQ>uP3P7Fc-k{(#`u;dVfN?2QlBw}-Cipv`H>Oo#|QIHAPZ3vZeBz>#WWjN4Ke#qvn=8Ht1^m}bgGwBp*HZ<9;vdING7OPJwrE@<P^5qmI_J-P7weWwUA1izvg%Y|*H^qp2jS&jc;@fxn81i6U#Nk?J%gX)$9n@csC`_&4E>A=(804%0IO`@Auu#H-ISmMHR}(sT0(X{6UtAS339QQDI@HsoKyc1a5{OV3?B#n(9X_viG3=j7-S}2_Jut^)=wY=4_>U-PF{eHAQr;a5@lU3p^iBoAK)O&CK<gK4yct$Jw|3zU3L(@%yD8y9a$ivbTVqxwlp6`Fosb|4RQt}*7ya18^lGRjNf^mm3y~+_eV$4d0c}=#V0ELPB&GD!(O5kJJ;a*_QnMswjNfjEBvl}ge~q_5S>Z(#LTE>KFl_~9%+Wdt97O1X_z#O490ca`1oAXj%dU<r_hDodl4+-IjF&}di&Iw51~FC@YUaUY@SuV+@TCA$F^b?Wy_^MXO~NIb2a99yN};a<ySSzD!RDahS~B^=g5*J5`NAf_>hoW^9-0yEK6HQ}VIEOrR89_$#k_uG@o+jue(vFf#l?13*E7<LB^Fhu?inwvFEbVgZ~$E45tnBLS0_jDr40bAEWGf9N4_K_8cz}auqoMqbZfvZcd`z^61MRIB(REk@>x`X=OPdbinW*fhC7xXmdw&H8b832YZ7w9_=LRBufJ<G@8>s?L9QzRexLq|PnB@F_h}(Bp&8G<SREL18mgQKAVJg+t3^F9u^|9&5oWIH-`((N_3{1iv*S!%o>Dy83smOlazy_BzsjSsn*X=<+YwlDUmd)FM*cqrIw`BDkstn#Pg2;CmQt(-&GC*=A^Q)O>-Z~;3;kwXIdgA91b77giZlg5ZTO#6ol7^rd{Z&-$i*vJbVXzc;GCb=*zT-GpixG=prhDQ<yji_m+A;?(x0y4MStJ+R!-yD#~Dlu+9b*ELArD^K?A_(&k>qIl$JeV^*&jH5Y+Q{NPd&$0nrt70R)P<tw55Ya=%|lJB88`Gd7=@;#cpa4_{LJC^T6$>?^^1o+LiI0hgH$&sU?EpFsK%N$fQllaqSZQD5n#c0@hz?Oh59d0s2<#m->FYx1(&^LQ=BB(s)4&M^CY43GnA8MD4>Y+CP<%R>(`)tJ#_ku$2+pMt@x=^RifK?kv<P1s0_cWpA#zv*A^-3>0SB-Dp!X#AL>d_&0_Nkp#-jGT`{7k$ky8{7)7Ht>yALMi^1-n~$Ys$BJp>j<1}+#awPa}V*NDP8p`DNK@MsN;uC7D0M}`6!Fr;K*E+5IXGw?ny>p<2zMM)M|`4!RAiKho6cML;N261{NXy9I0Nm+7jphKHb*DyXW|Tw8FyWN^Cn+=l`QmgcCreo^N5%*N@B$RE056Zb6pd-eZww{EO^D(eZNAgT&pS1QH+jZDdYt?+*}wHHi-+wCB#&-Y>Tl<Q@EKn?30P4fVRX4LU+gOZi+@8+6%vQOT$91S}kC2J(rYQ703tLC@JbBRi-^D1$MyeZm+X9Psxb7m_<92;2yC%dH+2Xi?{_Oy`?jU1yLDfZ3mXK33hz^4wG{ZOvHay!#7?plx{oY2i+nWYaT<w`eoj1v6%X&~jYV#-V6i;PeYtm~(A?Y-eC+TJXg%wi#>2r%)M$*4{sJMF#GEEC9u1j#~h)`i|HXt7icmj(Ps4s5yi(>zaO7j5MjebO3*>qmNJD_4z^vXU`?Jw9XI=f`AB>lWSn4Ike)12gRUl`9abr+B~YHn8Wq<NcJZKpt(OV@dPG4o)l2y5?@;}M#-reuHUz9-e##-{Sxy4(Ugh~N79+7L+SjVk;sP${}fwDwSnO`?S4X3YT-57pOZA@9y`Y-bDe`Mob5Klza3So?SmL4!lI6r&xQabUo=|yt#qNw7O<SC=7EU10Rv#E7k7T4RX|y#ssg`0*ogE&+>sAxu^0KuDf~A0VxvTUv_mB40OXJXvuS6`3_=xR{m}U(IZFJyb_bm+6WQTIh`JkGPPsuVa6~;2kfK@u?l!*}6`Yl4X<5Rug%N>r8AMD^t)6W7^W17TtrCk{&}`NjwNKK4Xf@kM$Z-<|Pj^EehmN*}LFE|kb6*Hsqpn}vk_wlH0n%@cjY!-7bPbeC$o^3Q*XI+Y1fcv|-n=73BT4{dnt{^dfqY=8r^84z@}wsbqgBh?9*WitC-u4B2lV1(d-Sl{bc;pSZP;6tfl$d>C@^`I;%F(|r&wr(DJ174zZt-ZJd>T-FfUw)KKzoZn5cRyWS@+_!5ODhmuk-;dpasG&q0y#I%$6NaV(d_%eCVdmCvQVm-Iy^l1&<z`jsk6(hKJu(~Kq>+IChg7dhJ9z85!j>7HxsKefQ;NnZDuYX=1t4@kGRiu#_+Q-=Gf8o6#5Z{t62&H(ac1J>5hf#G8gd%w_(Jy9}0n@{j_h&U?qkKyE+gE}@_l+_``OhIo~5w~&Vh=@WPuc$H%AeX42)f>H=^SzNaR@c;ax!RVyLBfK@4Sn(q)Nd}69;*LFIX{dJ#C1?1jkl0+h=&IA%wm=k`_I=ozzx-hBO*-6>i1A<WgeJjFnVFyVI6ZUOKJs$UAR8ofLj~D=K;a0-2aJt1?11&1C^B*<C#!9Y$sV_>vSh{j@kQHg3u@;5Bd!Yi4`Lp2W94{t~I3R$VhRXO0i2oS+};S6WnDxm0lfdkJ%r+ddL7N4e!Q9aw75g83!mdY<C$Nkbd3vx%B?D7LVpx<px`wQ5PALd@DL(gbz!~uvKnGpLUfIlvdlB5M+wYV3}1|0sO{do)ha?^VPBoKsz!@YXm^JCT1Q=w(YCtVKgp7$Zct$hvDj!#_Tm&?SxTf;`^hfPGPG0Cze;kTe4DO3|qiC8o}g#cpc%3ZN{*cU(5&5v^7Uq{1?LNx%M3xiA8D(*SHVI0)z!(lxhL9mN@t<fLARh@DTGR?p@A;@i?@TEHHd9pn0U|K1vJ&tYTp@pdl=3zO?ohD&iQ4j)WI`k)zID<0GX)1RTw*zm2s&P3d0U`1aS`jHRmGPMa;;9ve3uRpigfc+^w+pWj^7gJNMy_PexsC@`YL8~a@>2I&MkrbR6o>9)EcQ8@u|ycS6o7p)?ZPJ`_YPe;-edIKQKitM(Q-iIcTi`hR-Ac)O-5Z=u(YPLdB5GO=%Z85(NkDB9lEG^u(cQBntY|!%~04fJRQ7ueblP3daBLWwCQ&&bX?N6(t7V;m|zgyB*|D$~$iO~{Idz$o@LD##BT#Pm@NMouB-h;;i?hDMXZrq*xh(vzW&Ajfr4x&fMD&MR!XLsPBTUVk88E&({X;$jjG!TfQOX|seG`d4Yx<xzC;4P_%hjPhkf^AwuT2+@&2)jo-Kyz8El0_nqF3iSxLF%Oew;H14UYC?N9pncpP|R9`-d5+O+^v^&zW>+>XUY%-Sr*18l~=?ES(||juCn$M6^0%T|7ZH`YPg-%t6kovhMyu#qS)EEK;g$iRHkiLHka(4e<;IGLsW7GcG89*A<iU+2H`i2g(T^hb;>LHzNYm4q2xpe9U$oS5@_=?5MC3Q{)5^><RI#at1qqF^4$j!`ol|Sf#Q5%bIOTjTtK;4XutnsMojYItNSR@xVKp34a4{sW&ulB$f~f_gs8tT7LF1v3y0%o3kMF+OW9gD*nW%iHwu0F8?KK%LdV@Y+Nv;C5L<kZ9Dt+fy#P2`oJ0z`oXqUeV*X395ptpX4JZ<+XplKZ%)Xcn<R`4V@C@AZh3W>RISwG&c47rsp<w35GU_GI724XU=;Sr$!A~p+ssBl>mzYly@~<SC5r~$j;|tA89!ySflZ<7-<VmvT$*_jjEVId)&XLi%7+e;&E`v2MQ&?m^lj&Cf5sW9++u$7M)9Zh{2W-zlN`!XCSHzr@<X`i$dxFsDol!w~KMn6vJIoJ>*Q+9vmfEqjsGk@dQhA!XJO@n0&DP1&QEyb3Pe<)Df+Z#KBoMt%hkzdEN@V25cZO`OIb{~sd>vW@fPU->e1anE|AKn6>K3hCS}d>rwWoa7w#fMNweY0IV`wG_K`>r)PTUHwPA2|qhADYHc`g*o%qW?;^-?h}A;e?!+$KK#-i}WL4Rz2e;h;XwT_v~3Z8j1mcyiuXn>P;0<==v&O_*_~vFTH{ix^G(W^0vms1qD4bYK3i)B=qzUMi2njHH{A1C)5FG&iiw+lW{(vAn5-C^G6O4jQ7AONy(@Jkaz?B&_XBRwwNH!g@i@MsO9*WYbG(P=|`UMnOl2>L+oKU!o0ZX^6!P8?oi<=siH~EYe9#bdp?RL=0X09-O)9glV|iztu5~(<1p=Z_@25d0=!rLM_kGqvG@5ZS`G=!9jA1N2F(%!e&6;Wl?DJ)ug_l5;Njf+0WabTW*6_?X1UTW7yv$yo~~Lxl#5OdUJq1X(ZrRS2_KA`$b<h^;m<E&dC1ht%Dlr=FuI2nJ`s#8SA2i5(InbM+rgWXEU&6^Z`s>K$e6r46RI(d>hPvK&T~MKh4B67ZhF*1<Z~~LX=)&lCaD}g?7jCiWuCeI<oc*OgDieGE^Fr4*W8}ZrsD?ApJKe<37vmVr3Ho6^kA@zDV}z7Xn2~?Fab0P&xO4MF0MBzsJ7N(?#^&h%kE3BFipS-zrakFw8S2L2b6r*pL(?a<GBtOP|A4=NpDI{5U#sru>G<XxbSxqUynzbPxkyrV_tiR`-C4qa4|l%oD}o7*e|1n^(=ouGY@YNPmDKWlN``k&|XsE8tQ@C3&A%q&-o2%x8{jfk{)KTfT>h{%dij(oQ#|4J7CPK-XfxFFDspCmY^OnujdvEpgmV9&`y0pDz;Rqa5yI964?Y762du!^gOL-^zC?EGXdo4CE`e5y@>}t-Jr&kxqgAJ(B@o8AlbgFfB&tn(|%i8>t=3l(^2b7?=`EQc7r(;>vZa8m{K^k@p!9u`lL-8YoxfRlV*<GAhZZ3n>#ZemufzbXQgUWM@hrP17Gq>dQ~CT0xq%vs`o6?Rm(?0ZRl1+}f$um(ZNcbLfDuA_*6sBykH+oj)qb$In41hWZR_oJo}qd*YC$U8&(+RO7Bn6(hO(hoBo)h%zD#r$+ps!BC=wVTg`|VM4Z@WjSeSrNi*EX!H}`DT@}5pHu##jIGHF@UOses5TVj=2F5=juvM)(6g%ow!pCpvHF08gU~Rm&I%{U!_tcw;wWtXx~rg^5;(ZJGdRSGDMxTk?>!-x!=X&)L&S~g<7q)u*a!)S=H(C52_66z=ZI7|xiyIcZmyfGjtYd~lfIg(-g3tiKYW7E*rJwEii{7fSq<m}XUoA+OTUXkn8buItt}+sG#}Hay!8vequGvub(^(EzU-5gow0<)d;k3H2HJmIDFCy>`k{%<Tg5?-qc%7<j%}%fQsVbrc3@RLNFJ#o7g*UKJ)3Oa21YMvFy9HzVdmLKhZgH$ZEv4~5s@T5MMfwC=}Lw=8g|JigA6o9(%ERiX^y~Ct_%;CC-8_XBLnya;M&yp3cT-Az1Uk60?YIv?nz|7e}cqOpwJy-#tu9d5q)n9jT<+X;M%FleF(ME`>w0YZo*FyrVI5bOb`+qsEOi@KwEtWYXav!dB7T<-}8$^rH(lM{eO3n4)aBzY}+9hxP@;*R@b{LWWlq)Bl(?dB{6vUI%-nUH4GYp-4S1bgho0-{XyXbg9g2=413C522bd1n#Ge&OIQhUH-3QDu$N0f1SVM&^`&?KcBuYJQrAjud!0^803HJWyWuMEkwd~Qik=?Q-LE@>PX)ox-2)SsxkF~I6J1t=j3*4r{oj*w)8jjuNk|<^bPK(I70zxtC}<LRQX}mW892>g#nz%E4J$cXhn*QDLDN1%G0`5Y#Vj_YO7G}kAy+5f(C-WrGa}T3jUBfRF-O1!h3n`sEv<e6w@MmRKYQ#LsbAlEVDmy|{lYU}@8@he;ft6m;F@Skm|$;uW#mT`GvJwb!Uxb3dQUJo+w|4&0$(iPBbu`z-P-VJq$c|atY%KAJ~C<)Y)9bSTB-w40kbEfDJ>Sk`iiaARBD8}9+A}f$=SK4(%-&ytKnf*3O@MyUWZEbiq_mA4iI5AA-+`IanD;nDr%pL#im1m7c8+B?@SXYlI?F8(>*M^XvyxtYk>$k7$WoL@h!~<mSqgVDG(ZCt-fq?w}ssu{6$5bpyD}_+y=-;FbMBXdM7fJvR2=askQjk=gd}Yot}W;)&<`<Ic^g7p29ein-rQSAmgmacO?fAs6O{~Xx-uuQh%s!R9Tv0<~l=e-J!y@-llD$SV725CS{gU{;NS_9EfmVbq%M+)sSSpW{{c7v73g7*xD_SpeJhE*$_1w8MX<$L_&RmHU_P7LfZnHxCaGX_d=hpHCQ@{EGdvQ<2Ff#v@KbqP%@!3Lhzl;J=HzO+o!(7yaOe<&lkLRP2wi!5j5Ifx!J2B<r{jVmw>-J+}xMm9(Hu;iFbRpemD+Xt_d+|Ty7~U?}+9GwY1LAQ53f6bky7M0o1U`qt4Yai#!757+aAJ1;+_hasgiNmqk|^zdX&gVJ2?Kt{nqj*~DdH#X2c7of@G2lw0tXyi_9^_%l<zOA#dPI8PT)Nh<3w8&NO|@DG8Ks1H+$kSr#6_Wl;|CxahsN5LUhMKJScOx=No=U$x?#rEQK?nKO}<oKq{1!_Yv#{@olKXnLqW@%JL&J|vsbGA5vfjTY?uI>TKiW_GVP&SJ*AkmyXrw#5=5*^;j#8}GjjxjNx7uWQF#%Z@zm^>YkCX*N_HhXpmbBEAx&iNFQ?;(s+7?XM05te->>+cIAnXqxv5UxqNz$XNEyr}`59%IhSBaqEA3mFQ{A#27nO9&DFVh2eGZ~wt+H17{NVVMLRM_XBd=d)6Ku86>vCLC)XIDXq_*=LQ@?_Kd1WZ4`JXr4GpDZ!ThzJuwdTlw#-^ae5Ajb*7Idr3wmkzxWo_wLCxy~_1divJ6ggqKPQAKg?DYB)^Ocuu0OL0Com*ha#A;mhKVy(ZV0o}kJs0YB8#!#hX;wVMrN--JSB+4>bvpHj6M0)#74nZq}CmV<IZ4=$tfwR&awYyp#oMcs^5f#>AfMx-4Og%_nZ@ti@U@tAQ~f^W7@O?4TxO~4v9<eBXnJ6!~*3#n%<@tdq#<Prtb$jHAD5H!#LLES3#lJ2OGh{inAA+C<8`|gdtW$;o?(MKO>m2gI-x$7w~`=02zLNT>#zqQarsmhe~<3oxb67z+af(KDN#9XNld~T^HmfmDHtLPevu|x7$fu8l2+eR2+Vt_S<=m#bzu5Rmn3@$Mn;Y^?$>0pDz{q_MRj4NoQjmPu0baqT)U}3AWKF;(z%W!N%ctZ^c#1k~lHNqOx%&9DCSZm$U;{Hvl27P<bD9IE*dhedA67?j1NHi4BU!_V?uEs1G@I&^RvGDIduGm5cUvgI=m5d%Qu>th!DG%H8#tb254ld;48fr}C!(LUvr1_7nVcXr<ELus$Lq2f%WMu4_p$5YAsmg#it<=X=9ui7<Dm<RL4%B+`%ODgEg$&+up$7<hR~k{v9{EFm4^*ygD~K|{{N}1S`3FPo%B{7GvlFvZQjCxeTeQq%it&EvAI*<F+!vVM)_$l&M{y#>qU!v_Gab7yGq~vH^GGsZ@{MoRq27NaP2U>K@}Aprqk;ft>r1gqBS{c4Q{daZ`0VMQAGQpLI=vBKuF8GnV7WM&U{`dR2p=q(YBocKoHUt~jJfogFpPcxaeB+D&+Kt$&K>NvuK3p-dUNxn*aANwqztFjJSq>Tpp?<*4Hb{Ys0oF>dSr-mhYt?)V-{t@B8X?aX4b`?*;2qXKm0!S*tg0a2zAKXuT!l|)j5ULAU&|8_S`R2u0EcAFKiu4#VO{AV;L`~cO0>BYw@`&X0iolW>^wC1b9FbD8(-TyOEEVibqBmQVn3wgZ2@6kfFaJog?lZq)B{=guVf0<+o~gPA<o~lyxEhZzq>l6DUgs_#87k!weFn3Ex#92gKv5_&+2|qi5ufB!f!YeZEHy#+>iZaZJ~s+D!2{^7uo@ac~*dmsC%h#<RS{QQ4YILR-Z=-BK&Hk{r_VavOf86)Uyd(J*D%-JFB&>(n${T=lKxoj#~5<B<H*>W)N}N;pIahPNKDC;T2>>tPt)B<f6VX%%`y4|jv7cLo2eW-<11TnQpx1dDACxNbd(f||#5ZVSSCG=zcnF|z|J!6_@tjw0%lgqH3~&ulb3V3m{nNC3qxpalfVttKsCSt^jsS-l=V69rBJUqH9_;HE>W#}$w0Nlnt=kvooT&{g5>V#0+4-Q&HBYDcy&G|X-Rzel#76K-!<xs=f}-bnL)_$fjY##`o5`r4(Y6g8Jo|B#@EN9djeno_^V-YeFo{H3;hQU>WwsZs_L@nCijV&7rNihLblIW?t6ZcD@ESqV6OJPo~yquQoQK~6-#A~i_Fae{d8UpR(yk#vyQfCC2NSVC)juVVRfXe1{4vh5U-BRp??27uvSa>SW1jey?}ArRWlyF`cX6USeajD_JF3|9$FbSi@{E+A<f=UcS56uY@gDXR|VN?flUChrWrpxIAjrX~5Br9);9VpiwjUB#Tqq?s%4!49byI9bTAkF8}c4ahT4$ihBZy^f5+MoPf5WEfPoLc%X!>@XqxgdBk6#g*ZOgx0j_?RV+)fZ8rUMWg`5hNsU&2SSl8L7PYjgB&6Yjevlqxo8IEYn<-#>iQ?Hie<2&Qp&AX1N9hj2W7Mm;v!s_N|ffhAm8-3b^M>Grq9Xo-<AO4SO87Laj!duip0D+cH@(soX#U{2yYGX0|fwWojS@*hxvM?nq0ev4<s-~u_qdb+%{7%)CJ|5kc3bDnpm^szY)`E!<q<AQX{I*{?ivDG|3=MkYAhDDSe-cyP~Zw*^cf-8$`GY-8O9fJ<D%;=XLauH@Oivc9_|1reH=bU_)Y{(X3kQXT_WV1-?vbSh`iCy%fF_deTT6&(9ogkN1|g<B&qM#UqRiU$2l3ji`ER13@+A9!GXc0D9GKzXjcEIJl3UQF4D%cjRZ}uO<8^{*`(Bjmp}JUsXPZ?XNy}7b{MFpaHZzEkZ^(Fu9P(TLcnMwTjX-HHlj_p(qZ`by7yb)7>XvC?vGxaFki<Bi4+ylCfW_)tJ&JXb3B9x9}+uJ&58z=S|w!$YZ#Cs(=|jHs{l<i9b#q6L_a}oUeHO8^XALYN9YW^GV9pNHnQd?xy0xoxE(yPOQiTnkLwnL}b|EheHwIc$8?G^khRcRL@F#>i|W>VTDz<o->{yr-~4)(K7dNwY{18(nU=Mv^gP?ppXAcGebj!$T{0I2w~atwm{|jlV-t6*H`@?>Go9ZVl!xv5#kFDWp^|gA7)?OSKsyf)HKMFc8o8BG~X^>&fx*=BnPM!AaQ+P0iJ_0iMdV~Yqfp3pV-Hf#H;v|pBkhls3pJK=eF8h%;T4#qK=OG@6$n3lu6W_j02)6lFKl^V1KH$4eGME^AF-{-}ff#r;Vqh9jZ^w#!`pa-Ly1zjq@}3DeTjt%PH_)qoK0(9o){MEP&m3Iz0eKxT1IGh$MD4iKQQl*;X{Ap-mr)6cw<;du#^4zZii&`Nl-_QGP`q;L!TU_$GvOw1;|VPcsKwO&q>&kQLq*(@$X$$9Hgha*Y3QB2So1YD^?D{vrViSwTMMf{vcxX5L7)dg#98$eXS6X21cpnoo>ZUL?t$<sVBmq_r{FRA-ZJGt5NH8*NS>Gay{T@IbW%ryb;o#BJD|hcP=$nc$D++RgY=llVC3E&zcuYjt_epgNAiO3eNq*4FeBc8wGxXP8ZHaq-}gEq*q$elR3*i{=rVWt?$|OPz85DsrbP0e5zzY|3SQVQdou1KaeVn?~ivFX!dFI3v!}gGyg7rMs>{Br6#v9^NkWgQC4rDT@izDA^@8Zlq^tm7&a8$yDt#3!dWLI9S&9e#2I)`m@zJM9+ZX=6XB`)UD=K&pZf$pn%jft3j=;K(<iSAe5xQ@>uLe8GoeV?QJ6^H9%loVFD2#TDI<tH-zaluX~=CYDQrMrBP@HGpy1#SrSs-xj!RkQcSk|mBdSo$rqJD_{iwR!uoUO?S~z6M9%;O&*Y^fPn$+2Q<Z2<@9TY*>frj8?Sry2PfIK5fY{mb0Uk;9#rlk6xyt%<_hGA#!_IVv`6Cf>rewEUdNR?1IS>yV-T4>yeU_w{UFe3MOr*0U9kzJ?W2B7o{Wtr>k<7CgsGEcb;^N<wy9BZxC2*c$qFm-?Z1Nh1XA<xQuDbU?nj(WM9(5;Jk{Y72V>Qc`xB+g7uYiu(@+<D56+3bgO0v(E3KITwTs2iVvPQu}x;m4a0;|Kn(fx7uXD(N2$hTyS5B+^13OV^|If#B`BQG%KmTb~%i(OUZ2^1~UXbfwUz0BY|=7=WaT^%0(bhD+9O{JBP%Kuh+*9c^Um>VvWq)s8?s<Tvb21;g#X)f=mgd7#z>=&)OmV6x9R<yLBw&aIwgTS*3*Sm^&L4U)6FsJ0k(N5s=$~u1{#fQ(w$%M6NBMErifC#SugWk##^Fk60u1ZtZ8cRl$JQYhZb<al`U-VnKzM#I~htGO0H|+%hXfPC^{M0NPRgdunx>c<(>+ZUCrMIZQ@G`D_irZwhz`r^o-q0ld6lbv$1(SYW)^+8=pFxos@U_rs$i{&9q0@aYfw&*Uj=(C#Nd+z~Xym=ySoEZBPZIl_>Sow<LdZ|5)Dg086EVSYfjN&$o9)1aLd@%=ruhPxMiO4!onR}u2}CwtS3|}8n>SErP&<yn&pkfps8^xWmJeU~qTYA{n-V}>Cmxfih&7l6roTRErPJJM$PZW4u%&n^LvyI1a%-+-<Ystjvdpod>pZjd&=^{B2`|DX$z68A13-|Ur!LMdTwnQwn6ebl0(97%6IY948~gm>e>?*VVX7Mkc1avRMeQbSwFT-hsBPgw;me<+eXTAoM}q|8q+T9HJQ`b3t=cHRpsQwH&Ts~wTnZMJTjh7jC=yS;1HJUG20P2|5glh7aa*(}Tak4M0%K}r1j-MKz6MDVWRz*A2PJmGDyS4T`6#?fgkRBm5tdfdmt;g`fahKZC%Yurj@NC#ji$HCF&m1>a@<i}1idWW=_0-0@D2F_A$iR_;l2{Yhaq_jl^p!wlv;17aE)YT2nQ0u0(0bQRbZ+^fW;?$aLV306!i`){Tgxcczf}h{!o^j7>qE=8CCL$2MgJ~_0dX6X!qJ6j38Gg#>W!BarzGh^Ss$-G~&<yn>`iq<VMJJ7^k@Zqzu0(=VxQS;R;v&>`J<#hszS0ikU9bQT6Cc_@_|vvC+!Uj9Lxhm)6L=rhDbwC}e`EL%`0@)md5h7!;*3Zn%AqiF$(CXc;%*e!A7gUS0Tx1vtr{+xLXB#y{;Y6|35p6jrCmf>aF%1J*)ZNc=)5Fih<QW2^?4V;c#<kg^cNKle2+BKJX@ANMxKiNP3alqseQvQWS2rR;VZgf12$R#*kUb+U`EAY`)>f!$3|BoIQyV8@d@_CEL!j0wJfykcaVsV5)sGOr;o!E~Kkq!ta)2Ey^`t`F^b9I43NF+N)9Nk06(iF~=RHC3hPlq<&!iGS7u5MY;1&s&F4`bOywYr-Ln{63=dNa|^281o2YKbhwnB2Mk?I7eM2^#wZ38;ZnB8g9CzI0p8@DX6CnO$#SD0&^6dxGc3yRc006u?|tx6@E|&nG%M>?fF~dc@Fq*#(~KPfvFHtS8;nNdFoN|QUBIgIPg4_(BA&MT@5C@k-+dt^l9JO)#%-gj&-;g;VLg>RRyB9q**6n5F(%?pV-AV<Wj+q9xhi1kOL(&R|Oow-AlaxeHPHa3>8!25~B4tLO2D@Vs?$Bj#WUj&DvaC{l?BD6Bit~(_^Bt!3sXHNbI7ucv<lTFmR}W&|`<-piLDg^HF9Kg2+)Hzp<14zQdUj6r?C15)$+NFNk3$Rr4$aTA54PMABZPf~RL4%eLJG0|%dzT!23vZv?D;y1X5%x`Mu9-Pq;&`o`#xc<vG58dv8Ik%S7H)Qca!H`o>tkxx%?jeGmq!PY==(~LnrLTKK@Y^apty-~h7uExKDD?P^UEQ_8EWZK_2`Q)J(Fbdd^3L=dp+mSUPebF2Ql-}UB8VJQIqIS2D9W^)To!e|QeL8Jqngy6rE+VMYIyV{^eRu@RE;=5~^Uumlc3dUT&1-+W(R#%AZC@eDD|xR+Ex_q{&k_dCNlkF@%fBGj>=Xz8FD|9OpbMfTwnVlg$N^i^+$FTd<1Fn+Fn8S?Or9HPw>U~@bDr80Dre;lqEJ*t82B=iLsS64Rlafs0ujjz<jO4)Wj1eB@@5J)<`4`e1*>Fcr{u*tq>e0Y=<P!i&Eb${NK^@2xd6Jas1zVTRSLraKWR)ttu?(Lte@SGJjF;UlT0a<k>hNZVYoLw0W|?N0V54CnPE|X%8`<w!{Tl_y1wZo?OH<|;vTM_9%Lz81a#W)RG(^{MI|(&W7-jwzWUy4s%@##$T7zo>sb?~C_1~BlqxY~oDvFmcD!Ge;;VI)nqrZUMBn@&cOT);t%>G68BUZ;bD}BFUSuh&C@)<?>X~$9w4o#8hc^^8+OY+DQSL2lggG2Kb)!eEV&72Cc^ZQvveQtih%+LtZpzVB>(vN+6vir0gJ8D6RNx98Bo=%@2ok7^)nkhBh?~fS!qo4x_px&`mTxH$DUo`>%?RssAt62bKvGeSACHITT=;cU)>hnRRLNydoUa{;F8o1@$wUZ6tui`?pJIurXf%{poAvP}ksw(stdC=XrRifz%A;dQm}sJpwA;K1njv2$B%KDbIbnMiQdP?0UxTWj;D%(shG8aUcv|kdzdS_ZI3`n`si`f+jVBe0(CCpWQ>y60D9X_2h?V9P<c!E0@66e>{0f&tt_y{w$bYpddTKN!a&4;0(5zk`IIJ{~hPfNHvEt?_l~HRhnYCx!kIK7J4w{9jL?R|j5ygnVuIRQ59VNM_CabIDge1a^m)2R7xr9WKoN^?3gy${_*0ZwI#=4wQ!}XrA)TL3}T&sT`VYSTSMQZufjMVnjJ5e?>OCyuHZjs&)<f*7PEVWKnqjfU0dd`{F&2TN9S=n5y)nKqx!|x=gKehU5^-))jVk$JlbQE2q{>MhBRi}|ij6!UGE<?2DXpW96B1H7%A9O&8e&I<S@4|`pFG3#ibTaK;ty!HaXqg!%-4Uue3{i0B0#%6g_j8mnaaN?eax%3RQL^$9vM}`Fh_J7ojQI>(?T{_P0r@2&E7x+A8_f;VU*let;gB{DsmnA%5z>RY4?9_L65JwQnVHqY5ZXgy@}@TakBKT7A>r;ZmAxu#g?Jd(lFO5rZ*rMwt%!*9UzDC=a<McLigrWsheRP%D=!g`Sr>MUNT#S&G@OvUA!#L?i5lmYy{C<&nIeWGBM{q)pnEEPX3F@i#@)Cq<Wk#N&a6MhEVA-&db;wG4BMDE+@P0w)~u{^6q2%0Lz$X~_aLgYGx9f^5X)(y$!!jC#&IDHGOl+DS5{GOZAP3Dr&N8+Mx^wbET#FhEDo8RGj}bfA&*qbQ+kY*lND7QaZEf@T1_eH)G5{b_4hbZn=S)IeU&+hC!9IajQ`6kHJ=#=M`3qYgyjhr3lW);)0$B14<ZmyLBa$FMyP-$peY3_O~F6`aT!dYKw+rE3PLax5ch&vP{Du=GI*eX2?tb=V8DPu0vHS)8UO<w*Z>Cr1kgZ(0D3_O64a#n?erp_8vV~ni7q4&4K!Q{Uju0`OtHLuERQOp63OZ3nFX;jMWqNuM3?lYgrix~TE>A5k7r@>_~?ysD?&9vE2m<{k21%U)YPh$UPiWQ)XW%VWhOY$3!^>+sdC5WPR+1{y;lySQ>oIIM)Aw!V(NrKiQVOt2=usFQGd(h8Wvfz;>Oz4#6rqyM$Z$Cr(WyGN3@w27X5VNXp1lD>rp&$6jg<XVj3fzRhMDCnizZ9;_Lk1+fgJjDb<O_jEuzBUzS(!G_)e6*t~SQO_CxKj45$GQk<`pN(^HxlyaQ^k`IF_vZA0*5~jYQ6|cp7>hR@KpK6u2s!Ss$*(fFr<>ZTGTBlCQ|24V+iH4}ej1CS@K>#yG0Spw0qF|cHnw%LubVH34h|Gk;m>5PxToO{_hyV;g006-dg#`kF0F_h=EZF%esXvq|@j^7hFlY~BaAZJ(i<En}%;1U6k33zG=>^+%E||j$G;&Y)BYWF#Gdl{vLoJh!E86Vx#^zvxx)uGOBsl^G-1u_W0p#Eeg%4TA?vf@#KM?-|1AJHkA8rm`+74%0t?fG&r|{p|6^g3ZVR9aewlB8#?nU#lP*m8}s-RA|i{;w>f|l|#yX9=q3&ff!yd=!3q6$2>!kPV69@(WsjgHy{x2Z5%!A?y-#AIF`qdBYJHR#jww&XQ!QNNDDK}+dh;ccTWE9&KH>p0_Jd4+{g51SE&0%!;m44>dD`(PPG_{3R})_G3i=-g=G7BEOBjp%7iQ%ptiQBdC0u-CurHDW2gCuus8_X-94t~j^%=(7XT0F6u>K=T~D0HtG&k+Zk*C;XF35?SECW3z6nQEQcP>uCEucwXcc%bB(HGiYN!;E1PkK?DhmQa*yVSjE6ej{oHnp`9#dH%wq+zi>d@T<Ztf2b@CM#|I5rd+UKm%A#*4lDLv%`%qy=Y+dJ;=}GdXmLGA?nKso_$*_i*h^0rHl5sj~dXC-e?*jVbYpyq73%DDBQ-KM8<WzCShKdklI=SSp=1*vQiu9Fpp}4lk3Fi9ybu9yT%eSf#JT6y-eqBv%>i^VhEb1h@-KEm{nI1|H9su#DZzvf|XS+r}x+n5M2d5}akG4-GRJQZpF=Vn+4GmKyb`pM34U#K$aUIFKn@j3TgTAxwca_)NJbM6ji(!L_;+NP5IhmTJV55E*7`C+*^s2!uauBG@plFN+Qjvne#^)df)LiO(8nlfHj%#_W&`1NBL=0;&cKy9OQ>O9=Z4vOjV9jJ4s>ob%c_E6@RIGY^I6q65x?=7mfkF$7NM@mjaQRgnCD~O%oz0ZX08oD`nN2sv?sf7i3c2-VoBRA!DrWlsjuxR^lH}>8;9KgeP)gAnOX8W;Dx6ze^hNRG;oB3sTIo(kbRLT*o~{*wqq`b<AU_71rK?FaMy+Ti-0t}O;>wIQ3_+_?6|-rabEtJ+?!jBQ8hzT8F#4@R!fsr58?dWPc|@n5)(MZko+>XZEo(XO=qenaUSIO3-0m=}HC92(m4k*nPtkUG;EvR}cvqnqCQK5SJf0uT#hPkzbeMRSy*U5|QM(r)3^wl=WCHsSt(flc#>qj*iZG_J{1%_io%oL{YtxE}KwlYDs|Yhd{!%y*){K+2t+ASv)&)t^qb#yggY`J%3X;`eO%7sT1m96OI%(Wxh{DeR$gr_`k7Sa6l+$dG1=lXg3-w=y4M#|xK#h=`Pr{K*MqV?ZMeFF`C1HwrW)$GZ)v#i%x-q@bAAef0xR-R7j@XQzaWW3PEvlGvlm$jMB_B;jrfHh)M$?2nlu20-l>y-9R=ywPagH5!F<EIX1J)N?D3PBnm>M#BxtvDqVFdZ3N)Hyl__0*ObaX|_hSiYmWE8R>vpceBnvhG|)GJB7hy+17q1Y+OGXK%ln9Nz+l|IFyaAxIfI<^KpqdYUws_VFVkwF=~Y_P9>GO9e+dHlO7H<@e8%;!W|4G~H5AAc9}>MF5+l+jh1Rvx*3+N#1fkB@^JJ1GzTl;{g>)#hO6PwM)XjW9v(AeP+ztc{~s(BQOi$3ZuFt&8N)50Wb>4=#nm3KoDFDz=e}+LdPKZo^FCz$|o-^#klzjL$-99$sXfW-4i0b$Tinnv6jWs7bedt&4u)WraZJ_uLJUpi1||+vMFkQvAv04y@%0T^nf<+oQ6~Do_5W5E5mzB-vAIXcdERO>Vzi`$2XZC=UphtUP-309$FT#AFxr#$_#U!y%5wugj5-$FWvpoFiV*K|CONOle0=9jQ7Il2rijRk*)-j`ql36x<2TmiVz15X&RMb|*WEe3x8{e%bT(4Irn5g+fahj%`(%+BthnH<mmWLdVM_I2(7JHYz?wy{GXfxITKj(mZk-GYrQvdnaKn!r|bDbQZ+Wcb&BWPu_uT7IEb&zyrLP8gQdz9@PdEp_V8{-6oG6fUhCO@8}WhcdVY&8f@}>EmlZNW8~05NJ!C&fX>pP4gnc7?n}0`0PAw#8ix@fJ8YP2!06;iH%;6NtAT-0*XRl^+)$Ch7$I~P0JR)-6wTXEr(&Bh^RpKwEtMs@SH6Zd1}-OI<?Ph++>C+_jRaskX1z^-H;%%^B>zrn>?Pz{)@3ZYeJIA)l2*rEX6LOY<T{M<nt!uCES4rxGTwgHb^>LvneCt^E3ppsBFdczE9>K>CalTW=6t5!J~yzibns9Repca=?SxtyUrcSMPtDR&0JTOd=mA%$f(i7c{4fST+Wmw}a1b3>6>J;T>R*FV6G$Ch;0&15d(i)A++wtjaenhnbMf0*p#v&PfB}ltH1p%r@#WFQi7Cn@-hTbz0vmu3WFQr@5hbdm4*B|vJH*4jpR<NUN^A=+5v8qqLz_V;kuJnJLSw~tpW9AEBxLKjhmhFU5AzwWJc#5KQt@oby}8tsnfis+){F5(4hg_^HJ0@9sgYqPA$)O;^m;_hm>}<`DKVu=7&<?Qq4a%9@jH5`wQ6?9oZXrro#&KSU_T8LjYoK)Y*2`<TLQ>Q5;Qtg-<MOCpawo4EA%o7KL+r-CI?{6t`mJ0R0mI)`*WXB&TnrBav)4}Y#qNnb-#i;#ppcmfR=}haFJhwSU9Ut|A#GS7kcwP)?(ANL#{<KNICO%Opz)-6Xt6SPB*ZEs^4S|(n%>OAJ7gjOm71q4ze8(8Gc#|(%?r5d2Y#ESI?=QwB*m4ct8N=g7hxNtQVnrvjS1E*lu6B9!hR6AVDsrp^s0SvoitbXgic#*{)K+WQU7zida+@vpDrTIMrbnf-a%I-bNw6@?&B@)#W5U>FeG$dFfPktXNaQ0xrVb^Hp__Cd)a{b!6P>1Y`q#Mb(?+^5&2*kUMnT$hYD5?mCB?Y<L6$9Eh(}nkxM4uE!<@;3i`E3??057S~VoyA!%`qr9TvmT+H1NT}h%OSxd?y+_6_!$oA7Mlkt9?OjnbT_B&|OUBEYhRQ%ZJr3&IBgG_Oa?Gx3E$)}@;uIkimAV(Z;~6OtZ8;+GDo;fRo`4{r#Gmb$wm0i&UPBQ>+*W?Ly$X$IU1m<FeQrMlG+IA&htt6UHLK&15uiKo;zt0xKR&&jN1}v@<Sjdy^LYZL2boqZ^K86npHre(XfL?+*4p#imf!{X7mTUZx9Ax;2<0;&v%7A=4Ms^>(U!$hI{(iue=38M-Jf287G=L}61>z>C(i5;(AtsxhdHhge+XYOO9wtJrLSSBpfD`coHaavZC)3;NI@#*k_xhjFS!<qo+z2q7_!F5SHbqHYOl^NtzB`(BBaQaL=lD=SsJ>vEpEQmRrbV;i1sij{BJDBy=x7@bjhI|M%E>BY3<H}^+)&U*Oy=ciGl@XT28bZoxAeBkg15btGax!fAJT=ygNJ_TyjUFV#99NkC~XXwoOByQY;&sE-&<n&}dK@^egeub5+@o`~v(ovW{nh)ouVks=;$A>|IOIEOr{K>0f?rDJyNo=7_NqIa)nuDP78lDuC<eA~<m!Fh1e|eNyn;HiwRR0Zy8<fakIVBcwHqaNE<{`dqt{f2$D=j1Q2jkC_z}+>r)J#2i1kkx=H}gOiT;19ry!Ov}rPu_9J}v=2n8Z(Et0vBJQcZakwrz-g2<^Wu$}m99kH23!dn)i=`vCHz70>eb2{h3d8qwb=M??99dPf5^f)%)>bynqwnWg!3}^{d&LO1wu<()Re@VGqaKM288tJ8<Iw*D|!1Uw?U>vK_<Y0chiaM!|#Fd0eOC7?xzgeT&yyXm?JSsL_-2-q>4o?jLex2x@+(F>(T9;?S-k$I!rbW4Qa7$8s^ap?Z&ylC-|G(=p+rZ?$`;a;4clu>6sH!Vx6<Cc9|_b!~Rr7dJglSBX3W-LvplDGVwFZ^8u6jiYAlZHX@XC4dKbqnbv^zD%eSXjLe;UBS%VtNxspX_#yT7#zcetZF>&#7L*xXtuE8D&(QBfSFeP>ru<6+9}KCTEOLnG7x@3%_pPzh72+yMm)Xf16riUkMh`H7xbpAK=>r;x7$Cj76|$hf!COU8s4ohw(Clph&rCe$*MFr5`o`dMrez%vnRs&m*Ct=Dy;R*A(sV2ZKL401y2pwtUS{Nm*A9``$L1N42=DrZR;`abxgPU-DOkU~JDb?0VZ;;gQFFr&2g+A<IPog=-j!Q}xBdXy(LHMFljNy#D9vfzLz>~zf;S6<I6&zJ=%b{!dsO*52WyEJ6ba?ENDJf?)JTNUasCn1S(1<VeTWaByqXU24<oIgr%GqG0hmYg)##b9th$pHRyoQ!$+I7$b9%I(1w?ow6t@EF%Cm!2w~#!X?Ns-n4lNM**W@Tkl#=nA(pXv6;&Y8}7!Osp_|~~Fn76*zA60Pv2ijJ=s{lex?E1XzkMokY<-cWUYC@>p6GXP9Vl54VmIx1b;F@U1x_=`OP$wVufRV@#bT>TlR4Wq+{r!VoMuDh56tFp0e9kHBuQ_TlyLPQN`4YrB$;!6Yq?qHaAjd)#>Nt?lK5f<4t5f_jXsAUQ)nhssf|mL-{LjU%!9TQjVwJutCe?gXYE9_ZnG6XRg=Nf!lZWbK9+w}@l9d+cwIXn1TpK1G_7G>%6%q&@AJUpr8iI!q(5cI0W<J!Icp5M1^0G3EBj9!Ru+Q0esHFjEDfmVg_j#qss57N82)m)^EGo?F<BAJ0ldivEO6mIOPPo+0oS_3(>2-9lo!;r+LNq_H2beysNsvUTb3r5f+N{VwhCEoa*tYjf^9Q|h5H_paoq5Buo(?789RjXrDeqww4SRiZd-Uaxu}X!t|1q^+6(2K-n%%%dbGBDZuG!^j?UY_bHCa%^$W%%LjWioGkg4*cNJr-XyVfOLAV%7TAjOt+jV;UcRVY~d-9obL&|(FSen!-T`Y>9c#AuRK+J=62VvNJ><dz!2MhsVi9-)jKvtghXCUl3Jf7sWn?pUuRTszR0)St*xWuUcojP)TnU8}htILqix0|S<aAV&3(QG7~r3pMu=so`Wa4Xgz6iknlBVzjZ&s^L^zFZI{VV;oK!-JXhlwVVHmDAZ1%L1<tHi-(;5#TBcI`%R%1ZinR5FCUzb%{Y!-c9(@=zUyAa1m#xEEmDn_2qu8Ks;L$E$BFmjvkRrzr<V{oB~k)#T)5+9(E4Pox(YI*qK{KtG&3-WW)XsopzD^tH>7l=2Lhnv$R>LPTVWvpORM8~u<Ly+!-|qpKHB8#uD5*QDL=pvT#j*O@Y=;m>GA7$+tWkCQ8@i}W2!W}aygr>8=g9n{iVaq#)fCx0SrMp{+&Pi{d-m*)-Gy_8d1|!TzXxuPzx*n6wki72a5hL7W#;CEOsp~L{OxXR@#TZ>g+iTg922Ko@`NwyBdH{_F#oOG!|sGt+;WLM&8wTG8jyJ&C4%dD^Q&1A+a!Q7mY(ga4$@(jC-2?B2>zH+FmZz>Sr1ni+nlty;OtG)Byi(^;$?7nA}|w<`Ct-h_(ccB5Ng<7#<T6q1~Bl4Dq93LE?wANNl24EGs$cspE5`aZR{6K|YtII6z)*FS_PWA<#UT``XK_>D}-Q7a4F%uj9Qjfr*huI2K~nfP7~wmgH~jNfaD~;6!U6J*d>&@bw}7QCj&%<fC(ase-2f%Ax<v)?~mI9-e9%|5Qf(<R6qrx%4v+Cd`3y>j(O@_;%XIm>tq+=uSh{SzpW-=W9rRO7BDG-E|LwL9u%-o|W^2y)s;=mkvw7LnL;2H83EvSule<W*jPhThfs+4&xI<hoVbk@_D#KRURv(Q<sidQ3^Wob9zN5YyQkjR0IKiawbh$vVh`OJi5;8w22_BamQP1mTu>cz(;4X6`SDy69IA`IJ|rVdO1NiHUMdi+C1H*|08|qzuZlHi5COo*$`p9vX^h=2YNu>6}ZGi=kD&EQbxw6B&4oE<NyDq|5pN@11<wT1JXH6$GsgzytAE8$zbHAP&%c|t#VfvBok4cFdhhZ3T#>Ah)nD~t_vX{H6(-zshkAn0Hd?1|0<W6HdeI`n9WqHWkbWcTD4vQ3LM7tswt8_x&+3k7^`U(6%`rnl2KjiW~{^;sgXspaIC8eGQp|{m*FDmL-K(@sk_yZU;u}p?t%)XSv({G82-6eiv+Tv_o9jF2$TnkrMOtc0tQe#ww9DYe2{#K5_oj1RsOY{-`{dWF4?toWTakI0b>)rnTSv@5wRF<x^CB+!(7~|;_V`+kF_ER&qv#v>2z;qNxCNeQY4AUL?C!~%UW09bj%-hemgm`Ot4erxPnx*A}j-Cx4j(~Ul{gm0peha4I)bod$2+GnL5>&H&T@qfdQ=pi4Z7KrPN`lWpQqWeAoOPoa{jf*~iC67p8@)Hjv7>+GFYKgV-DnC$=wNd|j9H*w1ahqU-8Pq9B4!azYftBh_-TE=;KKU`5=!pD_{<x7Y`EQ$Ieg%VnBs9yp)7l&<sgdDD(hUpljdIYN(gN`_1i5MZ(s5$rurV0TY`kQcCplc#CoqfdAJv!z#i|0Qo+*pl>4en)-;%x1>{-^Y4vMmc@oCDz@`Q^bH^VZw0?;8clZS7V_`pkf)vqJoJ`)r85YTd~ZdB9ge@n<CL9rfOkP)rxB28tA=DL7+kafvIT_kU)T!fifhjsXfrA6%alQs!%czwQ~^>v4n(J(?ngaa%mfsilu2#Dpt$1E4o-LP-izPJ|e48L#pM<Lm|T=nuXZv5UeD5gfIqF=VCB1V4KkCOkZJmq0_NC9alS7WdQm(3k3p#O??2A`D8p93u6^fh64I51qAwhJQ=BOEG$436`!pe&~84v@njGvOyp8co|o}hArQ#Yn3dV<x+Vgy3bL@MsHh5;3WP0eRJ&YP#CBsB^jXV7V0#@%xDH?@B+k`kMG6xUQ>EbGSPTq0WvmuVr8H1X4VedjB9nkylPXeW0R<=u)GBo-+ld&9*u)8`5daerOtOH0N!qDy1toKFarJt;Sr>7>z#n8vrN5S3p=|8uNa2)`_E#vC2V;!yK{_2qNvS~RZ=T#z_BT@|5(jKY6k3moXb~vX`9hl&3oSZUuxJ{oqDCPOqy`ohH-!3tYfIoT9TFB<0D4RhOA*RkOc^1_`=%}YK#@R-bV?|DGJQ`v46p!#1P=>DP)zvxdMg9cHMa};tSJx>j~}OuQNI4>hYdd=Gd2H5MSsowoDeteZ%c;rD}zYAD;PQ!03+pUYQ{q2gZ$b-Zt2if9@|Z?KnT_RLMWM#kt^pWgmXp6?w`MY*I=LB%yV89<xCX$U%i~4pPiRAJUH`&+3lWPyK7RSnSiuw$#Q~mbCi<0KYWcC>9ad?)5j0v!spJ&eKN-0hVAsdA-~uDk$GfHsf3gxoGzcCZ14CSzUVGt#Wc=u>Vfd#<IBmDO6twdl4IoUWrwHlwOdzdP%X~pHZl-@Ka*aqM}L#Ps3n`KMO1gPgebtYe}wETRPD&b!rrooanqP~)>xT@VoHXwBfCcysWUiCoRfI>bM)CS#)dBGdqW1<RZi)Q+#K0`{$!u@|Hb&2P3aWA*9PsF`UHuQrMr!jXG5PW<p<7RNrLwz``#Zq*C-v&W<KGZb0K|i-%^)uBWY1Tu_M*A9c%b{#t7f{w}f!P1tw&CUJjwNoNnuG?4<E-y762syMPAO=mf#Ae}@UA&Hwaye8v+xKc#+I2WUGCkofTLm|Z*Kq|U7U-$KW-dY*om0a||F^?fox@0Fib@n@S@Q-^WkGiVuoFd;)R3f(euvpAi3vndLF)D7*12<77`fc9f+WfI2OOg>GML!ea7ZYl!P(08q?QK(kNaV%78)M0J)czih4axF#V#|`hNd>ZbL(qR5Nuv_|OGs4-D%69xTa&yCkfpIte`J}(IPudsDsC3kX?t{9JCJyc}X>f+`$uNO{Z$=6y4YJ`iU>K|k8dS4ax0wvV%f8#0jQvkpKAkQd;*3Az(hd60(xpfC_J*c&%8iW;8_G86*xerI3k#I+u}|h^bRVO7J@sPti*8fjB||(oIB;ZVD(U<NcaQzR^x5H2%W`}!pOqMsfLI9XKgS}w#qb>?bP$jVl990-i(uM_y{)cB7L&{V(X9v5@;}n?t9WW4&}7dQRiuuN5JKI}epP+FPTTO)y<^VEvdemKaN#k)P813%r=x&Efpl?c$)2}l5?v~b_NXo!c{ByN2sbTkhz55b6(|&=9ygCLHBqKDRaFbrT6-P_S%4z`RD2@#SdBmHsW=Yh;^JcJm(xLZ?JmYi;Y&IH<053kB$Ez4=kfPlyKDBY**l_Tl8$LLE*U%yJO+pm)Wd-XroqOCjKfa&H!^+E*LyOv=T$CA^g=trBDNC)g8+K{VYkOGH)d^y`kiJ-C-OMR#fk};O#LjRZ{mzh8*8%@Pi;1D1-X)(hU_v<i4U~@=B8R~s!3+2)JHnA`~!c$Q!lFzuuo&((P$waS%>jm>(p>zCML<mR5d)IQDAeUI1B`g8ih91ImrZq2?hodAIpJ5;msH4D9-J)xlFkJD(a%z_ll~DwM{R8u4}U&5Q_3&7i`CvH^z}Vy|(DCwvMzN+37GAqs6}ML=|(LPQ;DPxIo>)0?#Sblqa4i;_Di*ue<Jh3lL$oG~Wiy#=(@ederK{{%j|=(cBJF&yM4%3Kr#rj%tjW(?nq?D7I94*B7h;U2pONvnHz2t+Ki`7fmBorV-hdY9!T-h_$&4q|$^i$X+#Q6#G{{9Ub+0DW@iV#ZZ>36B@&a9L9u^S&$(?c~BCJIaN{8PSyqe_vYD;8{2*r-`+5)tBHcpr}wUK+W<67!`0&et_mIwB)zXOhoxb6N7gy>YQkVR7+QAh{*JElXqeV6AJxiO4-ZX92gfB-ZFEhcLaI!&Ok(S9vHHMi`upiSthhOL^JC65_Jptfqb_6IIo;o%eBM2ur<9ZaTsful=a$}*b!@nlI^~QAnUk@MMt{>W6R-Gdhq4*CnIB@L6i$xrZbnxvyGP1%LKx+D)5tKsrXFWId>LoQjt?W1kUHiLXhG&O7`;Kh{qLX9<NuU%%8t$yN`F1ur}K=E!Pk>*7B+18QIeAWlgnJP<BI26GhQt4;p8Zv%8sA?I_2|6gXyHvCxuZm{FC%w^TYU>#Wx}U(`ZiWJk28GxN}SDlpDLFER9A-vE+u#GBwzsbc#k(;kLiMEn7lBI7BG_McN+O;rsIlUj&^+uX?DQ?@`Imwd-QBSWnoI`jjz7r_Pgp(|?aGrIhTEBW>#JFixjVC2jAf8k9rk$?&m{^yM@C$=&T8yY~Z_42}a$g;+4rY^XI^0WgaK0;Ng{G>bs#*wDy67$XV}1YE5PN0r!agNC}Psuned`zr1DmNB+fd{OqS+ME?@GZ`5jAsrcv%CQxLsXaIiwxM=IHHEQOEM*oS-2~%qN=~X(k9S*pOI0=GlA&5tRa>sMY6Vm6%50*h%2p)KQ8a32orc61HL=I@Em+lo#j2ZO6;0()FRC5JDo^7ysz!w|yD+n>n_6u!Azn!og;o>2Cv~b+;bq(D@B+u$Y;0&Q9n)h4%Vn+ltYwQO>L_3{fQ2p3s%+V}m92f26k@(ymRYm)Q68nT^b&-mS0A{HDbk?c#c4zuQz(*bXeFTrj0M4D)sWCmp_)-Eb#qat0IcXiWw0S+$`dl{pC%Qr&#G<;(YPi7z^+(*;H+9J6z4#rfel}}>T&F6jlb7X$Np|6!H%bN&RuAqrSu2^S$~pe#|OK{o>F!;x)ZUa09eyx1aKLdNK-iv8Bz447cm;43{B`!zJK24=^iI_*wd@K7z^=>{M~VPN8FqYz9~9Hw>$KIj&LAi63Ir=NE(eMen=JHfA7)gQL+#|;pD-6(hS|yNuKu0pD%fc+c2Mm`0$W0$P<z|XLJbze~vvk@rK60M09{$aY7p`4UDuGW>GFMS4D6VOamgqVNrNo#)SgI0Y&Gk4tPu+n~caN<1@*?WGt5en@wm&1{$YqfD9WLV1qwD!-Eq_e+MWTcE}w*oY5zfNy9$)Lpo=4m=2RNU_={?gma4+W)m&OB5;eWYO#xDK>`vBSw?o+R4$gSSeZ;_K>{KnB2%TYShkNzB*`wuUM#>Y3JR8GR>TW*fH=r72?G-2wi~$%goUYMJa17XHG||d4%J%AOtmzd3d05V-!Mwb?yfN!|6;aNVBQYxKbez0P><E1Z#Fmh9*g1x&{y$My3~VPWj!ra8jzxkX{7Qs!lvd{sZ+hEK<>iYOKYT7Sv5_xR;;RG0YQ+|6^L5)uZb#GsIVA&V7YwmOchgHWIPIBv|aPWi<PdafB04BYNtRFx^<YGI69T@=AopoRmpVwRO<{`|ALrH7u~~^vxo9`>hn*XMSY|!4$AeEbXS=gn;2JYc8BUj$I}#}rvl-aD&>M53plF=V=vgUeGRGxAuAFhQZ3h1MXu`7G?k^|9sg?Yc|YapsITCPK@Ix?r`D*nRyxL-K>z>%0Mjr493B%1Bm#j%9*23p_f+CZlSxiw)F?R^l>$l#gRDUY0RjUuKp+@M5CC^DWgo(ksdnUW91806<E{l(F-rx&`3}r(m7=ZykIf_bTRusxCj-;p@O3E0(DF6_^p!89!nX+mtrn6Ekp&IX5+s3@PvSiz;RNN_#;i#lTX5bPRfPHf#pyX3!6ZncR8Cv(_N~1)n?E>MQuB2s(r(b=+7<d`G@tW6f+KL(W;&T?Eer~oN0O6%zevNw^4e1gLRW>F{Nsf4B)IMQuhrNdn9Vf?kzaQK{oKM!Z5Kvw3i-2oOlhB4vUvuS+YTPDoahh;nw==C=e?*=U{65f6m3)@qD2airtj-m7ZVrsvXT~j@|&34&)$PBrxz%Etq01T^(W3wDq4f~F$C^^NZg9%k<u<W6zed}=$cw&w>Z>kUL%>8OUALy%L0nPMbfb#og-<@uuXc7Ga@K#C^MzR`2z+8Ldu8I^Sn^@lU&WKAf9l_75eb-l9D4F5ImVEKCp$nK-Mo;phYe5*Yo&0bi3|#Q95sH!d{zbo0wCz1&9I^N3JmGPd)81#r9j#ZF`flPN*aR@^ENL2x_OZzPK4|-<L0#0|OP}^7i<3t0auMaIs+ed@LQ>3s#}$stS#f2qxs`qMyrxZn4)8hdex-21cgRv-Cm7v)?Ri0(GP%A|lD7CBe}Jjh03sgC>whe-{zyz{2)hqC@eEidW~33k!}hRs%T)DfY)IcGhV+W-2vQiN-|ThdS@)<5*afllO`fB@!jidN)PZ2n(x+Yt|U|oFlmrrsu%&h)s{<Lpi?Wz6;<3=<PbD3KJ{SI@UIIDX6@(&NT~70Ta4kIJ)ijQ-RYW9^YsUL2a6H+X<rB-1G<NIBinpZodZKPVB5Cb~x;`k&mG$&o8({%Cd2(=3)tf(4dwt1Aa>B0|=ybh78ewVqc+zlm$`_V>`-z))U{KE;BWst4ofglEDmaY}$tKL%;)34)F8&(6uc;+iA;)#BBOWp!eU{@C|lY0*>vYd@rnriqx5-=q7JLK~w2n4vNe=qAU-9R?oX68liDfABBXIunO$zOZkgbWh_u)%cO6W(cp?H`V*TwN{?xEYQi^QnE-B`-wf7faT;}rhHZUHu97p8c&(AKIOuu6!K5Q2)sq~s!kTmF#lt}<XV?MeO5G~~w%|xA$2zd$plFv;nloUGBwSP(*f`|O3Wxa1-DJ9$#d~PS`NcJ&;A-0m;@}T4D1<>ndcy)gSD|k)Xaj#2;xRgEQ9+`@#NlzRjC)b?yc|u)3N7&J#ZG_9(tIi%*Ir90lR!o!!I)3p#lWfr?9l!K3bO>qJ6`GfA7<2~Cp)<(0RmVJyWy3|_)*aoY-G$~mv~eGuNVh;ge46xu6(19a>wT@4TNl#P1L@?O&GNQC->G}t|`6jYd-3<j(ny4&(VA>CKF@;$1N%*bYp5oAwYl2Wd;gLJFHM|rL;nqh`aaa@H@^B(A^#j1kN}>mh5t1JMu)o&a57RZC(t(aH`}uNy2<CdhbMB2i!Qqll>?mRJk!Xb_`sb#H|Ev2`_19Eqe{Ec8t?xBJgRbYBm>vYk+i0YC;;+ilIP|i_QCQKNsYHoi5td)^H{+iu=!&%Qg!1yX9hcC;1=v)Oz0gbXM{RUDO4L)*0-ea`ZGGqJ(rf53u5$#%qO3(-w{e`7*09Jq}2-zZv3fZdw-W<1>Bvb`42Y?nxV-8c727^f>6a&NaM%tDFVH4u>}0dp39nrT83(b~w21{u8YqxIiyTO+|Pm20G-%1m7IeSN0;}UAC~uiEP5%fVj$lni=hW4zRNTefQ|9>F~L?PSE_&FFUS5Qzu|UO<igl6s!a;D_rTE`#XcD5C0FmHhCFk&T^t)=XJWCl6IH_!3kOv_Rd^mB%7Ab+~uPrOfA$#e=VL}(h>4Ky?7B#F3bMVWpZA?92=~aNI{|Z{5q{3n4Tf1`vuF=1yONB_wf}iZomoK!gE`)i-2?5(d#XeR|5^;Lyfs9;ZeZ&Zi;0pR@M4q^onKsI_5J(B#hy4Sh^FA<H@nSPb@N(%E#Qp9{TnR6nq|W_?<8C7__>J^?`rgeKTLuKd>1?rFz__O&xVf{F=5>mt;N_d|t0gV<~iYQfE@9MPDupiqH}>bt~r5<DtLF>O8W|sPsTfs45s?AuUz8DG9Z%IWtE*ZN~MKmXy@EjiH)UtssSUxhPG=<cTQXE9t%Cw@0su1DT%#*q^@vZkQWVOmxIEz+NEtRLbPNYt$Uwqj|n5Nc5gkEr4aWow9t~6rizQAc}OA&-c9+8e@dA{A0`g$ebp!&E0a5sAq6)->V^uotv#<I8g$0v(LLamr_JMA@Fl$c{xIDG=R&u{N?}EF#Sl>T-dr@xo|t~*kQm?P3yTMf-&@Xx?~32o9(^1)tq8@o;TdJpUIyoejP`JYU2k*RKv3slfX&0B?`6TURrJl#w!}DI(TekGzvf(th^{)%faNhPs&B0gZn!rO?9rUv49pyyS&A=EWi@_u|f}-S%bPv%8@a(LdYkZ&CeJs9iAL10bdW_u*{QEa|J}62-pTjCFiE=veariNzs2T%PpJwK~kNV4Uwxk%d#fQ$;I!u7}r1S#lHW5-|Ur!wsN2u%I3D3?bxL&s7rJtYmlf393ydByMsJGel-d9P%ru@0gB?Xr%_>)v;zK(m(bztO0?QSZsur_F2=@+xc2*%%*h+h$IxR1qh@X@hlUGa;dV{yxt3rdbNgZz(aCJ|U86e>#AuA^`pq*6o2-1qa&+dkO4>{_cQ)07uSA#qdouUx@bP_A_6u}OD>N0?y)fPlAM87mAfG>FC{ZIM29nzTkSTh{$2+`f*X@i)c?x@j=~?|cgQh&~`Rh{D+}_CQMt;;)v&b6^NF5ci?Nv2aTX+SoD{aLQ$HspJW{?bd)6lypNVNKV(AI#ETO}B)xM$Ip?~!1XN)ZAQ(1Qu0ZL?h*-zn;Cf5MGKb=<|g4^PDAB7>F~?mbw^3wp5&ig)_KH0+!<yo}(zLrj1c9Y*(G!AFM;YqEtvv&nW1>&0XB8S6_9@ge^bSIl5{v$-O^rN|7&rseEX1PpS=R<7GcX(BIAB&_b;%S;M*R&2FSy1vylxvjMlT_iv7UeiP&C^0Wrc<Wx6mZ$-xPRyE#s`;Teq{q~NbI=vhDEDS#dJ(^}su-1+8%r(Y)(scS$>m3|5M=M*XMX+qG`Vy<L-iAP^?J<n)167@ROJ$pTT49y&wsg{hC1QE6l1x3>qO)#*<ysJn2wTCg}cz8nSBt4I8+tWJTbdIhUh3pj`cg2dVs6Emcj@Y9SBzf>@b4(Vb}%XLDlR_w%aI%vcIICoxYRt@@wJkNZaW<^-ow<{=^zNZi!c<0w;KWEC|cGuX^=cCEs2;)AH~JANI}2;kR5SiJ~|w*6C>F<Yxcvem6i;6O_|#6ra*|glO=z;9b>;613$Pup~(~*UVwit{YqZ)Ed#%-A-}*Vht8kL<RmhOC-8!ZB@Nu`9>mRZvV;-3*f?*zHw^rsPE-%b~WdbyUYGT6g?;2|6_1{PY7Q3y_2vQCd~aOtw^Z-aJYUuP(Z&;qqJ7ECgM|19|K=(7sz{Dud563Fb>6ce1@X^dvhke?x+8<O1rC{2i0L8L^9t96&1D)hl7(j_L(lVZ-rTYslf_+fv(U;fSVv#NGq)AmZCE-K^*+u%o@>(AXl#8!7<2hCScW&J>9UmTq?`)z*4@bO<movR?=JJJ5;En2t&(IvJo9YD8kHWh3qG&!0GN*2VbbJ%PLIr=dQ876pBY<x564ILq^i#u28ku@F<>nzaZf54W}*L#B;(&*NLsb?9}UZ^87Se*>!ex&cU^`^E@Mx4ZWjT<PX%q<yEttGb~s}Z0Gze#4bYh=cN<SSgayk4RPY`Rh7HO6KN`9$!k%Q_8CMrOyBv~P{ITDd!INPmuN^kPs8blYR5^W+dm~%#{G=#xkko#>zFvn+ajm^8X_W%_Fi@rjInmdd<vv1F+L|N`k^pb9@OJj`Myhd%iDo>^!Bhz(y-=ifh81@WST)30FO8H9hCl37C$+so;0?Q`IBdpIXm(;#Zc&cf>?=iHvw(6ZMsk|e7-MpGVSt?bkP^sx@5Q)ut3ldWWQH#j36CS2e?aasek;?DQ5c~^ZG%NYTYq71Mq!wHchi58nxBeK4WV8v@9%BB3EBuq}?~F{FQg*gX&t}f`x>Be}b3V&C1(gmF1zn6r-f}YPH?U(4XjHsqRo~C)1+3A9+7T&7ULzYQ67O-`xEsUU7c!o!C!2AAEf@p|x+AAY=F<qV5vTJ%j9k>BR@$Q_`qXX3<M(MOYQSa!;pHs&0ko5VeAH15@l}4NKx}UgVCWKPKQ{+`E+J#E+Bb&~#@+HaH-{Z1cTamPNueSwJI%+XEbQ%O*qWUbNLM@^C7-gCeb0Hq?6llY1gyX?-Zv+sUS);(8_uDS7$i-6`9l>yx8^6SyZcUqOlzK+$f+!s`Ll?99?DxFNmc7evsL%iTqkK*$0U3ct+iWc{p-cpGI-2vBw#D+6Hjv&qhn(uk&+Mi0DT#h}mg$KskY%*bPFlr1j~0oYXD9ow+F3!n4aA=C_XG($JiTphpSe0tkiQHy=xn8c`FQP>w%iKeZov)Vo#3F5#KCk)vHagRrFK^`*=5d70Kg!Z&t)Gim^dDW<HKKDcJfs1O8Is{+uL9P>qAq#0@103Li#-j*pLYWt)XeQefT<IP|F@lKT)LSIAqox)<J+Uz}I*C2}3B18;9+D~9>3iug7&5!bg3D={-?D2@jMr@s9WvKRIMx6Zy47_mPdlAzawsT`5Kab7-(XE~^7428s}zMfa)d)^s)ME4%YV#I@8#&NC->a0+B31DkW@YU(&v`D$D~70ivmiVrTMCMb1E+s(COjdm&k46OWOkp)G=Ma4xZL#b9+!o#bwWp{0e8!N1Mt!54eV^L@>-_g3%{|ic>K%Y%IUgL#~4Y>>bWtBOifTZ3)LXT-USAZBczM+|fk`MSQXAR{pD41iBA02ookn0<2VW@;fb0afS1j#K1|*Vu3T-9f?s;{*6oUr<sbM2>V<g(2RX==rS!0&dmw|v~Ryx2wWs^n!O_9D4-u*QHBhgfmriU6;w0?g@dO3twZ@EfzZY#^OBVoB%WlMUFXzTze&kz#VZC|9%(i-ilu$B&2s}munLQnEtG_o%F&E`pUtIkvd#IIU!XVT5pf%06tpjsHV@tMIh*k5gWbCK4IPV$z_~0sBhW+EYKl8Fq)L1ey3rdZCz>S4|9YNL&99|K$XL~(tVyY<g<L!qJkmjo5o!tDyd8b5%heR<rc~7kGl%-13G3GLDXK&r0VcwUFN_q9`+m=Ei?E1OY=+~cc;ogW<+N2f!fuS6ieVIoN{XInwD7n^jEII$NDV^fn_GBb_{`|bnX8uZ$&$6J0Tx1#wFgamUl}G9#QZzRD#f0G_hKx88W8AfG_4Wh6<d+8uDKWhaATY%y}TH_)uN~fkQ~)SBH;i`#v?@A%MJ7qtSq4Arovn;mQb2`N+k<YaZr=Zg3j!ew^_WQA^MKdUiBvOHREA?^C+y0IW=IMP0ta+RPntFhzIV_ShmG@6bZh6)2@F5E=F9Z_x#JFccM+NM%P`nNYRy}V>+KIG2Q?IHgS@+rtdm1zKyU`>73=yCJn377ZB<8!oH^HU8B|RU<3r}?7s<{SakBCF!OdK`rd_BVKANjV~6N~L*O6KBQUO{wYsqDe%AnFaA;UUt|?8aamsi*4r)n;<2OmzSaU8`2_WkD*RbDi1)KHO$FkEM3cXg!)@)2x4ooS;Se@I0zx>Zs^nMgA*tT|#4HPtsPVaV1Zd-bkLY!6oO$!FLMz*n~kc?Cq`Xog}gl-E=A}((e^_7+bWRq!Tm{*i_h-O?=;0lRP*`n_NzQuzh8@>D)nj4u!`v=;s&=;D0esSDEMJ~fc08^RyA*3B$$Y?Q<=7gnh*8HIAR46?&`Ws~#2`)QW_Id;E**ctqF%BYUZcEN>J@14pOm14%K1!!xnlfbeHB}pdlpLwZM&#J#cw7*-ZYX8`^K78gy;kB9I^^~Zlp9Mb(iJv&s7~@8iCV@xYGRjIxTv?*f6sLV%j-y=>_z`Y9xuMWQB4yWc%ppzTT^T-d}fFE%h8s>TtM!~fIP~Hc-Mp#zf@X{{0I$yf8D7PQrrJYmr9=%&izln+1JRazb>S=244m~WmEuCec|>i0M|sSE3SRG{2^&enpVe;kNUA^5mzh=g9_n#K~<$|3C*3p)E@>GiE<;O9dm_ON{nA0C{qOlm!R~0$(B-7bYlsB6p3#i1w=)KfOxVdQ;}vAH9DICDB(-y-)a1<hC?&(^`>k%yJexTDopdfmULX;beSy6(-&Iy31)wRX;kHggZhYHV51EC)mC3hx8*(CgmL#=i{4SOJV+jC0xHQUNfIra0CI_t2>puOER-O|A%BX_X9mE!S6Dhf96IFvjhcRo1>-4DE@V*UZaXBvLdALD_}A<34HV-2`r!#mS&+}5affiRLA0<#Sz(o;%GxvL>S{w&-NbGL5-0}<WX9v1b6z>CAXS3ru=q>hPbqa3FVj;dRYKfXyk&L`sKn-tqPEYdL}k$z3^wM&H^6<aODDEM5(fJ1MB%&x0Zl1xfFY`Il#_(v*?g(_oPuqIuhxIGq#+7|fIV@G=CK?te<G&Jpm*o82@k$VEnSk?PSS<2L19w%P=kzxiiOZ~^6#oZTB^m=YU$V{i`f@OQ3NHDV#_Xtw)$X+*RM&0W}YX5L;%c7r?B(2Q(@RFCb*XlF{jLzH$>LBFSCkDiF(L{s2j5V!GXy*(i4zNsKyq!=9bY3FNEF;l%xCg=*PnHmAF+;tiXXCXLIN2!$W}x-&VF*cozdO5J36(-CAD&GB!*ulpA7!{bAyZY$J^SUtkC*Ig9_P2PobVRoawu7y*URGpCz5<~Rw8v2zmrOFAi=Kvk_WnOYZy8a$!{LpLc>rHsgNL0>R71n*FyYWv9E4cq>Gp#y)lO@FwdNWpLmrcV*=fR$h4yde+YI3{GS)8l3PBipl_mNr>OU{M7x(XyDcCiFA1Egn?uRYI|Oa{Kz8qLgJMxqbL*tfw^zx;$}Jx?TT`z$5~jS_HC`;Dkw%KbFESEd9bC3alnr(SC^*!Qh`T=U-8up8u*Co$0lQ=oRBr5;uQjoXIrVz`qkD0Y<e`N9iiKsD|0pW}D3>P8QB2mMm}=Ml;08z;b3(SY}2kiuIN#%t%5506>^ioO&AG=juJnoOD~EqaA;kQ|+JUW^Zk78zwXwf-e_Ho(NV~ZQ`QF)TVMXP`mfxbKhg-z;WT9VOlsN?g5*g)cO{Q$P3xvu!Q1iL8KpRU8IuZ4L5DD_zGR^J6?a%Pc?UX#4Yk$YR3j(h<NerZxcXETV=S<mEswd?x>1?-nJ=8XAH2f2<<}~BDfi~Ly*4Xyc+&3A3c2@Bk@~do;>fNWR;*upQAmD<Lpxh#P`F$8`JHP0ILUqvSFzJ2h{lDpI?$qCf}TRK&3Ye!I<jZW|5V~k=3E5$TB7%tbh_QpxsT-Ga{Ebv9Gqr|JAAC6AhIA5d~LyBS7a7B7n<djALCzl@H_E%&ZFX*(%!-Kk80#Tr8b{bK!`5Q2sv4&<=EBK{e$&eu^uFRbN-u#t##gNKR5*^GbY%UtDRZ$c3`2Z1ew{?4+#6NiL+AGs&h)Ig{w!?kf{G7I;BYfg^!8@aMno0UyM|xn*mTAsQWkynX>F^dN^S^nfnc%NTB)0(!QOnhXi$^+nEhsep1!8*2g^^#IIvla0O%=t#93mNCS*1A3m8tNI19;YCp0q<&|!=IU&fW@m2L=_G2|=Ai6i8Cy#nmz>@Y)h<#OyKNHvm6gxFwE!sQg}&0QQ$R*ycnTaZzzW(;m#Q|;N5h-l4|82_qdU)*g(jG0k|QsPHCDi9BEktR5J~z6CXAtjKvM2pjT8MrTbJ<Z85o$w+0PfT;~&djHs*4-NJO_>k<SA_4tSE|%fx35)pv>(UyJ@&WRR1)a6<uZg^|@7+T^>K3JQ2>mhc&#^h#RiS&FDM+*3eIL;O@cgSv2gCcH>Quk)9+zalJ|3yOg^#g3L?AF@&?m|0>=Wzi_D{3Y#*U7B0p%Db(5hJyJgpA;*NP?td_!T5pis0ven_N#qN1xgC2VcTJS=;ildRv=tosAfy{W-%(1bLfK9iT?LQxj0k8KafGdq&=~Y<^V84cU4=*;R70Py8xG<C;5aBlg<}w9Ndw`>y;IhQFdp)epYjsoJiR&!a>ZL4l)e@Sola|Q>C-bzj{C?4~$2KJ05xDkZd__%U2=R$e+u-w@!)~3q98)yJ503hT0zgg+sh6Dod-Qp40|3D!B2#r$jiDmY6#N#KzFKAK!RlRylkO1#-Oxd`JMrPj*W>`EIq)OMh{LEvG?}#$`Kjl-dov*M1JJ>ciXFfLiJowzWmhU`XBr7j_o>i7aRnG0IG&@uX}*$#nlAPEnD8{O;fO?H7x@tmTn7!xi3$1>t+mx?$SaW`;Md9HzN~JnUMEEQ1QH?}cHjpk--{<tF>B-f3Pym`T5Cwc+cT8jcNmjR8%JgnX2%OcKV+W-fw%T&JTRymkvy)8dIlttKV1GV6B{iA$r7lIlv)EX_nY100?d$_5N4aR4{Pm>Oh+#=n5IATTYL&8T5Vio}YjlytwZ|CQU8r3fWX=A+5NEmT7vCruQhwYtCSFO@nSEB#7Vn3<dEbx2L|v^uhvI?D(b^b}M4dZyBRR`b2@xCE`o|HYjnxHU#z&bc5I)3xz$f)S9{H0OWuQD^zgDS`3cJEu0hIqB!jp*9xlq?C_(NPoE3gNBDG4|5%f;Q+z|%Dn~yO!SozB>jsfx1j#TVX~?1coGiq%xqB3sbYxmITJPj@K3lzQfkw998sh%@H<9Z!?I{&+A*sLC-V${$fjY(Mo4ItMeydjjMbSddVzq2Q#xFh`mhx!t<vpq)KgCQO=Rf-q)5DUoE*@OlxUa+E%7*jsS{TSS`Pwa@F+_mBoTZR>GYb0Zvdzq2GW4v7@mb&RUxZ2a*BzpXP9D&=lv1wHAqr^)vOspu_r*UJ~Qzy-eiF%yH^SjAT8ldM9G9<Y7Lp37nD41=$3eww05w3qw8xAFf>F8)GDe}K0rjA7&y!2#<QXhAnnn^;z&>Pd#3z&)m6wM^9ejG``rD3M$COdbdfoQ{k<zUN`L?tW<y)~_)YT(^xA{U|Nmw%7O6HB&({ivnURI?D1&i}<K=k*-V2<&BB9>XJltOq4eL*bLUyist_AUV!E*!cDGwV89N1f(0Kza!?8&8s-K*+lQI)`i3A@?cO8Qgk8LaX9oR?B<5(+cKz8&GpzN|oPpAp<4G6PB~pK=oLNgF24!ysrU$geurAF~*+YSA=Z8j1`Hj1}ue&r(*dj<i`^Mq#;9&3`rUM><%b+?dOah$*I%PkHPy@K=myU_5$jARlgLQ9RU3MI+6a!G%QGLY4kBRmu&NvTsJ;5E}f4U#kuF_Btzz%sI{TO%EheNt(G%3~T>@2H2SP1B<1&q4e^<x|&;iq&PYciQTlUC|gn*v8)@<sAC8BPf!B1E$%SU5-pvgfhSP3^%S{b<KO%%9XcT%mvFeDvRNwxZ>77D2;m4{Rxw3Fs=YB6JqfnSAZ8pA$Ddju=2l6&iLOp2TVpw5ldx~!#yl9LMZOL0e-T{4;N|vWn}WPzO2I((1Gdc1Vl@Ae0}Rv+9dhp7M#rxzd(Mga9LeG(E))l{jK|d9q-2$-2+Y{({#l=3hb4pmeh0kg00m~_+x*hn+rgoo<=NUDYR<waUH<w>QaU}g2XGyQ4!Y1`++>P#uCw^IyMSh@S2Cz0oYL8QZOHSKW10afWkzi5(T2ET@~YZI{YMzul-`maOTOWZ?b7cxS(-C%?}+oT&;FjZLj!B#(R^Fn+4^X%Iqdm{nZnrR7C|yL`c;U2KV4?>J+d))IgDWde~Cf&+H6>=q%(?ZhnSjGUc+z2C?oRpW<*j*)ACkRv(U`qV{f=9!l$@h)d+Nc5oa1DUG;RS7UQObKgo!5wE(BG;SwBwK~kiN%OQ9^+O&KH8VKt$90?citCckJ{LXr3y`u(H6{f5mo30jglT)sTJ+QW;U0tOL8dH<QwFdPNG_7aV)zk1H#;1NMwnUJeATIz)<O;yPYOJsUx3WrzxkSEz6~x~e{>lGLykr7SJuIDAA?Q7non7+~{0d43uD-nxL^5bnW69V5xT(1(P}y7)wwqx}_oCpTl(F<IU#zTv6J1Q|#S=cf3i_1P*F!_|NPY9*xgzz-?F{&`rLw34u2rb-DE2>!Rx;Xkm5(0LW#1ekB?wJfJ3>t+WLtBp8ytQW^}tW&wEIH9dPwDoO^#S|z1Dyj^Jte|61(m`^-G;~saz?!ieI9~E<rr2S>KHn`E$jD4EF#rN%=M<#}UIIU|10*$w*<Tzm-@1Qw39@^Gk%@*5QIfggPXSIG&_~AS%^uP8E@*>xOL~I3|r3iBPpx`S~tdo+919fp=BA`sn%F%dcky!UU$cp$U0b|2oV!2*k2N(4}Q(UK>EN3}>a}+g`1+QK^taOUTZ;cK_86Y8{?gh)}gn50@6jt?}zd8Q-2j#WZz+%6df4#3J^Hh{{Yq0SX9QAg%<vDUuA@+pV}A!8dOXi^+2Gy{ay%XjoU>8aHf|T(+%IvN-2m1k2gtB|N_C&>T2Y9A0kWveTr(?$5sC?(#^9Xe;VRTsEKG&{!6IB{Rx|6o`d;<zux(nxmJ+lZ*!bqpa=TLM=$-u~6hoZ+@#JdD2}9rh(w!w&{Tc_M=ASAR=hD6`UU2ILEfVOhngAw${j5JA3fZ_xqtR6neA+9ynFP+#TJ%_=3(aCZ}iVw)K<|Wn2rV^cyvWMJguBz%l2x!Ue-nQ!>yFW1!4&N)c_M-P)O$lZ!s+L68pl?}qtrvm=4~&C&Ynov2wvCazf^E9*&hyr}b-4xdo#BJ^SLv`U|RDKe(tD$o#a<N8~Gb~`nluI<<C_!KQ{f?Yy)oG{5@aX%SF6rUhMo^)hvX2Ba#5(wz|-i)=Vjibf>!A>&On7+Sq1qtR<qaYUKU??>){0V$DCG%U9`Y3<nc9BH^CkROjJ-Aalqs8V;n$q-+G$flgMCT}c_*9n7J;3_SY=EgiPj(d6Y8|_yu#0eNFQx)L5IUQ1Z73}u>PTxgwOCV<VWzeDe6oK{A5O)(AIyVO?KOGC-)t#>-DEl@7h#?H3x_I<b{=>|cwhBc0#NavEkTw{t;;T;=CtVqts24X_2|Q`Isvn+FVjQ<EA}b*H@&|$>7{9<IY=&r_I9U$bwyf}v{(WL`=T)sCTqT#^7qr42rx~vk=49}gP}f*Q)bGJFVSQ4iMfqUdZ|WQx$HRX4#^lw#yq1wfRP<j;ILuzwQpT^CMn=R(*r`B10M4St-J7{{u#3oxyJ^j@YW2GTnp+P*-6c0r@f^v)Qg`-BBYK7A!|NsCHbswx7D9p01iB5%!_v3A_kS@t?A`@sW30MX?au79hJMKhXkT&ZyXp`%hbx~iyp305-nlY1BY-F+MiFBRGzCVB<;<wy{-QdQhY-aO=I0ka%g#xWBI*O$guK^m(|7bDR}kXcu{qcyCMjS^tHt1=Wy3H<73AFD4>LsFRK!IeDpW}Aw-8U;^DbB^CLUjNZIjZBR0nxTaRc7OM@`<%+dhbxbbF6K_fbLhQ-IB+)&mN)@Je`yfqpY79ZB9gtnk0GqLB(g%UT7__u2g5f*|#Le0g#KhmMm5Zj3nv_@BFJ@650<-sDv3MH-5^&pDq1S65o3tHbJ@y>7I0lRvstP$VLO7*54x!laHZh1JM<E53(rxifJM9G~dt}CAeG4nOjg=&VaCxyvM0<=iE8LuA@X^N{<%D5o+>N>Fg7<%?q&ThHyHsM7$yoPF72gIHCHp&w*c&rI_Qo->Mxb4c=2uWTI>zE@Ps1GP)N*vtLvCNsMc=n!}B!vJ>Lc4x2B#Q8_h%vXr#Q}-kVLD7U1!CF|KGTW4%MqoKo1nIriuon3*O<f=7u0==>bT4&ka&Z_y~fQ{wxcu(CVHZecsR)L_ppoo$C^$3mrF?`ma*f_0VIk+@Y2pkL363O&x`Z)_>a5UeGH5I?>r54{#PRh@C2Z81Db1N`sBvZ&qhfdX|c0<_xPV0uVxG%&>bWbZ5xY>?uQGPaoljmGKeERg8`I*ZrHo90oA>%4<zQ7Z)wE$Nu4Y=rg?1wrRuwspen>DRJL3IYeb``r|{=;A|E!ssKiS`luaJY=K&h$e0MbBb~lBh(aO>3kS(*gAdEJ>pu2yHj(X>_!O)PJg;&6Vj|Y8)i+B@DuKYml2QQpY2SFA8H~}ea^hzd)SBYc5+UN%acz&cA|F%X!%<vXh%aoFJ`dJ*EU`HUh_acrhSR3R+)|%N}*Q9MO*>4*(4^|CbLi4e-m*2E5ApN4?^Af;&VhP!7(PLj`J4%-s@&3FX;~^tA+@PeZ7PGeXidZu!UUwxc$3;rv&L@SC$45WUFqN@oN#ASX_kJR+>Ht3{ZNwbh6R}tIL7ErN!q&o2p74Ig1M7vKrZRngk7AibGt>=!r8hTD!H_ZIpoJ111kxyvn2s&nECk2E)!CB3^Jd~rRt?<T_O=6#okA)FJJ&P$RlAFp^cRiNzKY2XdaDly>xBLW@O|s+j3)Z0zDR}MVg=%JJR!Dz5D5ptl(Vj8NO~BX=OObmJE?l(1tRUX9%LBOLdeB8juu<OKq%k2_QxtQqdTbSv?7=AWzIK}Li&X@5n9)-wJ<graL%UIeG*(@N}ik}WWls%`Iaon{XlBn#MKVQc^z@RL;Ggzbf&NFuEE1#5vuk_TEcAXM*#RaLIzE0#?S`_1oJ_l%kuYA?p8jD9*y1Bmc62W&laN<Z#K_@X0S8S;M&7J{>!WS$7o&zXgf1<OZSzIu_)$5G&H=`kjHOnAlz6=EbuGpP%ao(=p09t?lLp#P%XO2%V;RUbr<}?quHx7c_G8xKsK!PTT6^;b7PyZ6g6?Nb$Ya>=-u9*iuL-%%J4>edhGemd$d+;O-<8^p~q=WVRh332fQxc*C!wrYbH9u6tDClq%zi|=gK2PvIPFK!yy@N%|G6xGtP&KYLjX^{wdAm*;ySE;$0>1JVYU2z}R`5Qo6WfX&Ax+Q?Ay`r&T~$7#?lTEFWW4a!&ew_?CAQ0ooi0JyKta8AdGo0`O)YE6NE)g98<w_nRJk05-hQ-%EnS{l5=-?O~B{oh;ue8SIbW5WYK#Oos`sb-n)scKJbg$JbpoVjr)u^3&TWRQ>=`MdEiWNt4ALeV*<^W!kwIy-M#62n?@l5rn_>djPQg-{&fv%E;$iz4U?L>^YRLX4MhSC|4KJeGdyEsj_UgzCCy~ygE5(Iat6(?UXs)bF8c3#U51E;l*g3zIK`&*qUbi%9y#&Guw`W1@}~cXA(?3Knh5cc6Rvw3yc~O^`gq~a9jC`EwwQAINlBfs=LHheq9HTF^x8&Fg<|Cd=F5|?1hMMKjH#EPq^)i#51{9q;Vdl{mVzUs7pEX3RHYzaQS74`md}o4Gx0k<+mGNyTQ5?u*+oZ@a+hM819}?;j<9^^})t{e_KBfn>C9tZhzDOemM-unHOXxYF#pnjMj0|Pjt2a&D&J561u>?bifni0NeiDPRFQ4pK36cIFD=05PQ5EXLZYA;JUMX&^HqMGF3;2t1I4N6SfMRX4zUHiN(a<ITu(#!;{!`eH|aeQ7iV(lR=t(h#({Y9j(w*gkST1)gKEz+bg2*^)BswM3g<S1l=KY7+fbBw(`qxjG_t46wGxitzh-HKPcPwBgB<*r|tC&JOlWCS~`2kL+^YpKEPxaJgb(oS{1=Uce<3RR5rV;8p{}9LmfG2J$hTeVhs2*whBsuFKQ)?YSvi@+jKxD8DgAOWU?zs(TXVP($gGBNlsIg&$+c}iGdDE@C&2!lVphy7hPtu>fe0D?Ba*O<Wgn3lv;h_*m%eU1I!~)O`1HHA#R?qmYf-LvU1=~iBCL8>tmT=Ai}gmc4{0}zebL2*j9?7Z8Ql0{!N@!!UyAK@@LV3N>U_d^k!?)e6Drr=O+>L)MKQ1e&E;R#1i!miiI>J9LwN-0c^uwAKqiV%afyvyGrA>dVSENl#`3))Z82ac8pQ4DxD{I9BroyCgc_SH~MqaaA09(Ra%Gcm~%#Q^z!iq%Mk(Zb~G?n6(Xa-H4jdW_o}g0C>76^2XRTYJ_sgnGIV5-5+{OI*_YV~C-F!B){nAZmTNu)UE4&eD};D9+2T5Z8T&)Urnb#AJLfVldB*3r?^!?HrH4{u6Gq7!CoNTFER5pOeGyF>V?o~%g<ojgMKCIy$z}O+%^aTFMti(#3a6>oUDvuMU9OT@)W=8f(_aB~c=x_$l<&W>XC$DioHeVl{{;^y>~GHQZz6uSB7@}pSZgYKwkXBY5zJ1MQCE&<!xJiQK7U%eL+i@6fK}RWNyZ}?4-HXqbu(W({WL6E9%X4u+e)u1rYBUJX#rG~{?9srCTM<zjzPGwo9MITa;t~JqHdjS4kNtrC7}KRb;tE)JH=|GakBxWC@c7|fWy6q#kd@rLb}0GJ?nnLgOmR5FH?73&j8=q>~z{e1u5ZCbpS|?8p(>@u(yU$V)g%qO`C^%LwBBl&U5-CQbv^X-4;45M0hGQ@<l-!{1?>?+&99TB|b_}CQJpI&{gu>tO^u2ozD!yPV`7rcHB<u5y!cM-2g)T?`I<PhF(9tv{B0+I@`s(pXif95z=V)ld`k~p&~K*m@E))9iZOCtYAJ_3Mn>cxu_w~N%!r@I?$yOE=tj`kH)$_C8@ZxSpg9bNMPHF5`y3+S=jIeswJ;Ol;zpU)~|qqP@jxE_u+Mt!iPOsqJ6N>Au_#f!3{AfhD#%Bhz23B$f}oSj*8nbb;x{IzvRKMRA5NNHVuGBD4#AFM4U5I;|8iwf_6qI-%!K00|@P{4A)@F2MVzObJ-Jj`Oo}8O{SEW+~Rif02v7JEp<#ya_pUvM$uK)ef?9(rt*|2TQL4^B)x!UCrYVEMJ<#(Ga}S?2Fn_#R)nyNs&TSkXan%f@G5;#1_?mPN+e`RWxZS*;xC6?FpAl67?ySp(L+=LIoG8NQQ&pLEHM}&5|o7tTyQQ*G2)$OMG4i9*}@xOcz7y1d5btIAhO8K*n#XPR~ZoFeFxGbqW!$MQuP`nL@AVIkI(2g``%h8xuj{Ao|ZJAubCQU;9&eibV0YNXtNCX^S!l%ama&}_tBCYd)u3%E2k4UYGdsNvEPpK2=uZ=PTP?Ys)?Vna6fXRg({eGJ%_Pxv<B#$T1IR?50BsW^#_2oC~#O|CS7qZ?LW}4WxZ!Wz5!nFp+D0oaM1LI+ahIz9r;ePlWhw_dZI4k{w3y1Z)G`=Sj>qu9!}=lJ!p?#aUJY9tXfD%!=?yM1+QP<**=3!zTj3m+6-sajJ#&=8Qf-mIf{thD#rv{USDcPEk*7=mvDsgk%?6_Y}Kj?$}Bol+h=X+Ymq{%S++s>;0p9B9ZYsp$JWM%h4dBNe2#K>l!u<BGq54_Mvw7g9zatP+bVklOhY78nd7;Yc@n13G<ENAE43+_NL%9ZV#RI<q`DBCzo0h1zL4fJM#RxI=$aYF;%R?h7kJ3S3-6=AB~eaHJg^!FWB?;dT$EK|Va=$L+kZUsuV)Y;l@cr3+|ap~uZ?Tsh2X^|2*|!b_Yz~s1LYS}=D?)idmYaN3A$!@`%)MN*_sYU`IX^nJip|;o#`o}JRn(zpf>8R7R{p~>y=gf(7CmQk7u2*wX%QtccmV45#d<L_%|}2<XmUE2fo->3c#HwAK>jfOr^*!ORuUp^|wC2Xs>@SC{UP82T6PzKy27%N0#s!x<vFb7+58~z_^{$Lf5az1s5RKU+Vf?&ulnjHS%wB>EFUb3l)kBN7^}`f0L+v(fC?*SNrlZD5<2WDo3KxcPPyTgyz10Hwf)4$=;UCliC=%ftv#%peBjX_rR%#1Y)AV{Gf0~kiomBUn%hC15NKvDB;Vo2d;pWB%**!YsDndvGFp@3;D3RKqahx4?3drsmJ-dZ|NX>WbP`~bDd)_V!04DuA?FO3bwz^eviJ7E#||Q&}mEd*P)i!DNeDSujrGlL}^zr{I)8_OI9lIug8|au|*qOA6;uy$_KHuUon(LMvr0+7R*CfXE7p2eIt!tJ;SNhc11<2)?t99dd;ZOIVASfy9Oa-HWU#!$ujd>geqzl9*OCaGWa?TM*}9uT!D@(0oIcDG&PdpUG3c{S?JTEQOm>}CBSHM+b@P<$>4Hq=Dok6hTuphB=w6R9$dJDv@I%s{B%jzRFU>MKbpcO^0fZb_ZNzOYdRi!I`gvPQtYpau}rwely`*<4eIxL+P|UL+uFUCkmmt6By;C3>%2EpC_q8G#RekAp%QHIcR=R6Valeu8*=fH_mP2Iv!DbHVGMcca{CDfHni)&F{zhhpsL^PaZqTE7A%G_pON}!U&fi60=xQ)GXgJ(T{FHg^A~EA%~+Vt4@qHHU~{W-Zfya&8p&LYvhB3#Q*At-v~Wna$6)m!0J@6enCaLJnq?)QY$~SYvZe}KNu?OM)@>(EN7Yqw(dR%bHe)#wTRv0%TI7PE(rv&|o4Yn7yB!Q|sienDwJX;8p~o+pbl0G|BFXVejugd{9;}*wk$GnMrByJNw9gg4CsG9_A4kOK2CNQ&Uoz`niI-T>>HafAKdsMA<&J!TmTNjO>LbHP@ZbA@qPn38MFS7vMP&9wyHA;lP+0OKlfz%g@NIK_XbMQYQ~4JNU4D0!@rM!X2z^Kwuq8o0Hmn3Smmd)i7(k3=bx^K6FmC&hO^_N)*zmoH`%NesMb~Ewfkujyg6C=_nVQ4Q%}Z3K58lM|hj(v*I2*%?DXaWY$c{#^4So4TcS}o4Uuv9PSe@4ir-UW>zV!5uP9>!8z4t<ME-u4ymrO&Izf9d-lOf5H;E$b)AGLZkKGxa^@LMhEVv<ob1(8+E%p=s(3q8w|Y9Rb-u>9l%5yRX>Namn@C6Ft2R=~-+SFBb<`Kh_Q4O0t)fxC^j*G7GGbPe)O6PRgBT28+is8%*qO5@wCTI9?vFMKn{S50%iBL@osyJuv<vj7C8#4p^A|0E!AL#sjL8U%bisj$!Hij87jCb0O9`0Z{HE@~yL+S;5!69I<Bg^N51hDH*HB~L`ilFqQ}jKlW0+R0;G+0ff9hbuH+WX4d-MyVEJ?O*$5(073#RU#P%WG!kXY<iBi-ih2~zAu{*65TDL-bp3*R++NMw|B<6FMXRneUb}3=LkI^vnU_l8PbucohE}!=F7-6!ca<0<P>4lcnGt?0p%@QR@M|KNSvT6Qz%5r{;%eNO|AcxF-1=N1~ieMuIT|6<CknzWE(&W!%oOYH-g54{wjAx=HE3PkEeh^%o^-)=x$=lb$Xf&J9n*Pg^;T2=5fyLuCEY)_{MkOvb2BN+jdRH@>g;Kj#hN2;v{v$Eh-H#-B*(2M(lmm_rgxPKw>~SEVSjc6#D_{JQf^17?MY7BF^Ql7WLXWLyK!37Qrsfpw0j^+U)iWBowv+P+5erjq*tsdcA~vWE(+^Dy0*^)8-Jx%m00=qpQT=#iMPvuwvZ=f2QcCpcS$El|erf+8vnCH_{HCeBmr4>YtxkA%JdjBzQL6`<(4;_@+Uov^=jr(JrqMs;(Qy_h=IEcI|E3lrBv_B0bK63VzThNu#mrr4TCE;h69gMh2#sB^dWF#e{YXp#8Zasl~&pir1O%JBYwDo{F&{#m(Y-Q#9;J5Ya+zy7<ZhWd0PRnwZo;@>W^b&o_hc#wO=Atpu{u5Q2<7Q0u7qi#)JG7$_l_O#(Tt^#Z=M41p+elc<}@^yJaH-=02{MvR2Hozc`=DQ3870+s$N)|R#GLt^SeF|{N<l2RzW8_ToD@YtHBR$tGwfLt0bG?Lj88xG>`={bg?a)`L^E4)-*b<YpEqrdA2XRt+d#<3!-tb{Ksz8XL9ukfm91jjRqm(0a)`WS0sQX;Awq7sZ^(W{$Y=wU3DMZN=hDtPqTl@#;?+wa$k;M7~?)RGryu~XDE{XTDg(E15Ki1fK$e9|aMDY1-kr@i+I7gYVy+n>r3R(93!mjD1GhdKcdgB@y*wJW{9cx)ptZXazt90M6&WhRni*$)`5&=UVqrdEDL66<BuGSt`T^h<C_q;>czBd<SHgmel#w?G5%GDC^QSR=ysOtD?dCDqyhK51ybaf}Woq~EyfMYTDAPzbF8MqMSEfU*(ph03NyRnn-r=!TnD#+lq<V!Vvs>;(t4bCS-9B%Q&Rnt7o@$=YV23<XyohXpI{w;>63qj<%qgdWi~Z+3A$B9-552q)o@_Kn-j93pn?@oji=T{(m856mu$U$6MBR<@lq?5g9%O(&2QN<1b~!9ROpODo-&x*^bwNKjZ+lcxiB%z*t)XU~YS^#UZ2((H86viq2CjpY`Tc1n4+X9r1b`0~ZSDkrCKAZ(!P%s%qVR=3eQ|8nYqrAJGHmVp0J16vZ~d_n8$J$GA8m$8}t^}lk{Ulp=Ak}eQofIOC#PwY}uRW_1lef?BX`~whSuyYdY2uY>XIm21C5~_Cc4wE`s_y$ATeJF{jc;0Y5&P8A8^yjG9p3*zwE5K|;%?k>(qhu)0GAaTkc+v!5sy`4xejNu??!z@`hjr`?Vb-dim~fGxUm?q(;|N&t);ZM%Jrs#eGgtZ)OTNsJ;{&6Q(rc#bBA$vk?G%347Aw@N@of4lHI5rZOO)OM?9my{us0i&X>VEsp@iTayte`a5bmq@3ff)`ppk%qeG2hVPWH<1Zb3DOyJU;yzK0bC>5$C$_pZ>FAgq!N9=bWGtYHt`ka@yY2wEJeKDmNvxV4ee1(>e9J<nL^Z%)UyWf$&-Z=9A_BcFe1u{6o~qbztNo~?r4>FgzT!It0W$C`R^X;5bs$_vzw$WrdQWK2cs4S;Z(1Kfd&jn6a3^|HNlPRdcxwG4%ipNQK%*b8hQA67}{1>e%lYFc$_SjNxui=CVF&}(p0iWm+NU}F{4vj`}^445Xw;+7i5EPYY+vVLRRwhY)Au|xy$L=E8i^!41KmG;0DG~PZ><S#>^HX>CxixznPT1)B1;4#SL{rz`)X#}^D0=zCGvplGB-gMEAakxiY(qmr?@}1uQMT92J0lbk>2z`5nXIF>BAD@KIJ$5Zi$!DBxUZPl`ZitBJq#Z*He31*J^>E!0t$=F8!`3}0t=I?+TZ+xKgq#JQYXP-Fb<CYHCMTt*>ia;>h?5T&(N3IzgN8K-E&L$&{9NPg5~6bc$e_zWyq8_>PmI9h4&YD1cpLZ{y1Ay`$nMZh(1##=;`r=wd6q!be*w@NNVT^L>D?;KBBXIQaaSbR3c=}22&S47J?NSgC|~Eys8`Vva%JO5O}Y9;yc;B3lxST?=39*T-*GVY*qpS$G|Ts;KT^yQh`jWv%6_Ha$d~4NR%xU)^eFf|%pYQ27m$;TIRDd%kI+q0`<VgCAPF+bb_cK^h-j8{caNnh(f<U#lKDBvC5%(HWDjfLAo5#b^NO#}a@`SuWl^Z~0CjEvkIY{?%`o#(GK)JJkN)fLof#5z@GD!LiNU200o18%xhGgi7!a7$J7`XtA=Pp+3a;g?iw`SDWs<r$k=4w$L~8aoFO$vw==QQyT-Ig)4=p*IY-uISbZm_)CE9L*pRZ0`&ACA*&cn?wf$v}(ml!Dbf85U|%*+l8EGW+O$|yF_<jhG;GWA!(>CR19M`Zy&(;#owGS&N=_rfckoegnn<=6#2HKFq6p4hu36pfaEzy+7`p|{#9VmE9aLtomdff&ign6}shKsG8-bbatDvA~AZl2d$lSS>PDF?T2hdsb%l;|8QHCduK<UhgMfR!LxSRyh&NY#|O2#8;(*@V5496-je`d=!s`7p6z`T%?fcJ_111;K!?lc&&j6ZhVUb@E%H{K}Iz&1HQ`Ypj9B#80k&iWuXw-GvaU)R5l_3ot6>FF)#p9DDC!+pNowItyi9zi=+W9ksvdmMd%P}RvQ{8=#}IJ)4sI@L@yNB{SteQsR)QFF@ocAF8#twpdv|eV}1gmv*HK8vtz1y!UFdM1krU)p94*xNO~SZQ`mpdD5A6-H|$O{=)Zf3bl}X9;{T<w@M}?^ao6v(Y4)pwX!>OJ+-M7nkS{CnQv?}S){<^ixD7}}_$QlCc6%Ddm>u9baLt<O(MhB}S?5p58~c!2RwYGiirhBcFz`mvVIL4O$pZKpAy%ND?HG?w>n_XfvnV(Ma&u5Hmx<Tcf00_!wq_)Rrg%aGGqa3E46EKt|4Z7&h9Kx0pkvnmiGW<87LBv=?j0d5r$>=g^1MXfqWfCObhtH{p`x8>fiy&Eq53kkuRtT+Y8NU6cp_jkE_VyEAJNbKk&=H~@Ct*$Q2~(>S??LWkgEJf7R#n~hfuw`hT)m-{Y`QM=v`d!QF6Yr&>h_8tVitO@5t6`Ldz>;_kturp8Qnyw>;?6320mHbVc5UjiVIgw_alO!MxD=&eOU9UgoXz<OhhUpZpQPyqcyQ-p6aM2}6u8x-O{iRHH(wEQnTrN{!4NR4a7${CJu97G8ac0;oW??rJC=A(j^3QiNXZDU8m!Fvn->^8YO49_6nmw=GQo5=I9qF6M`sieGJgh5#DElOuJeM?|;jSNb;mL`WD@w+w^lS(kZeFZrM#j15-5V<1imum!kUpabGvwq|0D53?`0bSxGZV{1hSeO+O&v+pwS3*(<?EGcufM3=@jWECW<XLmSF9M54*W1djl#thIM9!h`$^hxEoGZGfnHV?gx%b?X~N-!==Hx=|;?78U)v2TC0#u5Bkabg4!fdr^r&;156n`rQW8}A-JK}jOb+arVVI{@R-UR6O~BK4Rsl@#T`+21-D6u>y#Rvg(h1maB&q-#|u@}$0-PlQrh#%{~kOOxAYiZa#<rN#-7sXChLzL_<Or6C-Wu%-DhM?y{6%V7o}lKNlM?Xqs5`fsTE!mh9Ol4pYcsE_Y<vL*6wKH(AHbp1rKnz4@D5}+Cu-;Y%n=Vg1rg4%l5d>8`HnzSV5h2Eh4MPR!@>HqEzHO$m{^UAr@jhk$)6)!ccO!@P!K##~PzuzYy0;J~XivW~rc8+XQqs~zXNBGg9LQA6Z`3b}cY(HlN4e7_D2e;5$x~VsOW6RN>ZA45)=QGsh#(<rnyAFbv<DYe%DkaXHNC}513KTN&g%E|6BsNfzWOK^_bVmev%$|z<GeGw4kN)6^1>pTg6@w@37Hy363HK-r2%Lfg9X~yiy0+KpnFa#7Rhy?h4rVZ0K`0~FXUIKy&`bPv0ka@dx+sxc*fEI#$gB2WCIB3RTvM*r<~wjsdMcBB-y};P3@7!F(@bn4Kqz+wV;{f!uvvQ{!JUUq3AVP!pDt{6TK`LJhZ!&rHo1oIt}?jJ62cyTe=+M({Z3x5Spq|sP9nsL$wAz^<mun?xphz(t23wES1#wqJMgp%;q_kBLGl4xM_C4aj@rO(FK^3Ky-i#fBtY^5Wf~HXHgZqKxztl5>bM$Vw4(T+CectZa<W51k<dKfXlnUOVl?pTk4>Oj+&giY#@1S4OkkF3AmA}S5R4WbU|G5Nq+|g+Y%^3vc2r140Mu68le(k;()uz|I;H}{EOA+uOCpcT!2ymNU_j#H^1v9oFDAJyQsa(Jb1H7=A2CBwEI|q0N3nOp@5SHEz3geIraVyZ^wFyst>0xocNk|f`-%lUPd5(LzRdx;^K$sIT0ma3>4Yj1tQc$>0YVd-w^wezN-+b&l;oxdgFE}TYO|>)X_|<czj_;B@E&}{;;y-{;p>+eb46aLH4;c=o$xU+GKLcFjL&z<#x)5Ow+4va|08&I4kiRd1G?DvuE@od1eRQHhJ<YGaAGn`FbIj7RJ2-==<6;;>>xNqL-r4FxtGy~MC6mEpSLo<)51yD<EW}hNdz(sL^i|$#Sl2f9E{qg!Y#Ny1`k?B`!@=V>j;Vh?JBdOwd_&lpY|Z;%p{v>1^)@?1T$rGov@5Aw0$V}JpSo^Xgq}>Gms5}x&|7Q5X#v2m{U3F2ITB^)F8MpubE+!Oj<jc&)0U^tZ9cBM*ihJ!9<FpyX`O{>@R8u7i(9rhxlZsmrEJqhI_(&gpg(&C<p}U&8R6UOuh}65|9l{zpM`MZX|>rUR#}kY8!kc!!`{`*h7^xmEd@WU*h-NNQ<p80kCgG$~hC|-{{;yiv@9ItwKV=FrKevHUl<VQm(8=zY(dj;jd0IAOw-?#H6leQ=%>4kVLONYF~BG{c|1W3&sk%Fc?3tk%%0O>BR#}*vHl}Cfzj$EOn_@QzeNE(vdY~JW~mUpxlv4(KYxs$|>s;jlcot)lm*|DcnvqwM@aW-7=m$1A)UdtllpJ$t@Y&^C+}oYWbtcL$Up^-eG*DEAyP{JYI&ZwJ2ob;(@}@9*J<)kb`Kuo}s*C`jPF`<64;hs%(?&rHbfl5wx%lv@nSzYQH3y52~}&9uN^z&9fB3UsP4<6$Xf2VLpd~StXEE40IA_>3ha!p$1OHrbSWDhND?ax=F7Of(D5^Di(Y`l6#6Lm9nRWP;}~fJVkD63qAasV!(4+`M2FchXFZ?EKKPW@~}L=`y|c290}w0Ca42;XXW#c-F7HWCsYoc%2D|gvp9I(6C}$PS2gA<GPlg)bAwzC2yN!BwE_CgW9C3;ai^G9%=vhUL`jQ5$eJ8%R8~p`v=zV~fOUyHr#m=h&|1S^7>DI0#<33niDE7VVr>CaFqO5>52#AkmT3z|Gl&)+8;R`(D^9yfh*du+)6I^l19g;7u(5aKp5mnqS2l*wR`dJbsx6Mb0JVt-UeoRt{~cUv6UCO=!>cHz({Dn)DwCHG(A*tp9i53`w?n?<)0mY!eGg2GY`RV!C}=*6#5<(ALDP<b4c5vb>*$af2kJjr^Ymg}nnJ1y=d2(MU1sMjQ+ecM*>lTuXnr!(tZ{^nEOe(d10}0VPrZNgDGfF}(LG)uFQ}UXy~I_M8#<FNx+A#D`R@o^Hi>kP|6(-mI={%>GJ;VwjgWCQj+IYX^AJUQ)!-3<xM;>MBnc$njorS#m9jHDhNONDej1R@k}f~)!FV##9PXqhbeU&1nY}z`g$oYu#_iK|kKrrfNmb|BYgi~d4Dq%9_!?<71|B4k`Nlph><?-p7I~MO3cIlqE8@%KSFYw)jETkf4+PVS%Zmy6*0pjQK<#l2vCQ73B%_DHP0M!gxJ=_9B*=pezCa5lr`<EJzQ6XX(Vz6p^PX&%(X}Ek1Vr(QqW^>B#OSY651H~AZfw?ElPXiuM%wlO+R*51@(x+>PFOi1x9_`5E;RYtR7Jhz>P|5naztYD5fh_PC6aK%WJW4nu#;DVLZ@@?YZ$RtJ>(hW>_EKOeOYyj2h=r#8d?d1eB0&j+Ozg2;RKY9SeD3W4$EE~!oka5zR!gQ(JeAE`=EiO{aI}sj}9+kQep)+EvrGRqXm_K@DJ^2`LDV(fjUVxJ3^7CaQQYF4)EfwMv$C>ih|q$zMG(Ia2)7wFGwO;eK#CUu}5>ojK1htUUwNhb%1~-v;aGi!Z#`|J>WENtZ1@Q=fkmCo=;FJr#q{UPvX+mWokzfKCioh%Dn3`Hw3-%(lB8YBB@Zgl%%fzrzLP*pP`%~vqy$_`n8P8hTsqjt;&Xo?IhdNcyDT@QzR*#E-oR+{x{14b{m8{m>(G&O;C=Y7)p$0Y8#kWc^#aEDN6^O{Qo`F`m0B9a<GY;T&AUX`G}45qA4dVQmZlI8596FqbsX=#X7u89rpR)9r!*n&cluACaf#AU0$G8-xukjh)oPO_Tyc{mdLc(Z&7q~P+E9`W;nMA<s^ETUUE#;LR58H|I9T*7mZ?VCJOXp5(97tGt%=pG!6~GLoFTjzxq61L8CGNkDvOaB#G#Wkh~QRZ4HV!xtt#fUUM`V(b*Zp=4vcnfL{Rf&Tdph0z2>GZHh!rq)F-DSjoUfQ`Dcnw6qnjTQKJiPzv)Q&V2SW^ZOvt<$o=_N(!H!2PomjCIWYKbj$a%9~G**LF6kI{+1IKmbZolZ|G8<FfQu2hZe=z?y+sxrpdwyW>Fm(6{OD>ls~f4-w;e-^B3pRFoim<&+>(BY8%R?UAU=?+e=U~;s$^(Rb@px=qenhDG4TUyY9?3-zPa7Epc4U<M-X?1d@Ti0bwAP1qHk(Z4LJor+7AhDYR??Dkq>@S!XUqA`=Ab;c?daOkoT;HMkBqx<CsiybNg}huQ6j)l|4=#E=Hy<W`=l!$W(=^dZjPWF8|sB~jz~)2EEK2rQqwx?7IB`W8U1Ihz?^te$VlB^hTeMf(pq=5>TMp}`K=UyhF%cOA+#+JDy6@m+y*T=6J-ECz0GpeIHd*l-EZdA$)kr!Q@Yk?melI%w6TSjwJB@&b!+kgP^%MVevX{%};lZ#XG-F!!bC4y-YGmW(QdQpK?d&9}!W8$x&GF>w#7&x%i5uVLf?(I4gaYDtc)AUa@6GV{srFMC#9etAXC>%R0VAd-Y)?cw*YpcpMIM6J-V|Gb3wZ4Vs~V^ozy15s&--P@xA--hi@Rrw)Fe4S!B7`q#G$jx!E#g6b)Kob~0l$rc;z?)?1G{3uF?_Wmoj)Pd`VheR%!o%?8_Mh(pgzKKRU?*(Qc)wptURSPp`rfQ9)5Tt1;Ly%sSs@ocs4HfM-faHCt%G=L4s}8yu+t(Ves_gw!_vxGWOu?vH1c|dC?V8+Thgbq#(7+lm8+H4`yd@hJrwCdSWb49silCXNQmwoO+6kk*8%yC{tKIH^G{X_gs`-jX`$x!Jx+5fdX&*tn!`0TM1-qbPn02f!#e36a>vV@N*RvBikGhA;gmEFy1l1F6c7zSe%E7{t%6Onnk$_5_*(}g*$8hyR1m<q1zRqa-L{(qw7s(A$#ozegbWlaVpjuf{q@FXr^2CkLX6xC$Re*`>C=iReb(U6`XOQrL@$K%Yq>L(3}rDUVA2)I1%?9wAD&7^l?0t?bhU<K(O6jGozKF+3Ob~=^#I)o*X(igfoSAJ*c72G&@MNDceZM-kx^{c3tYLYCOvD!5~0)u1KyuJB@i5(!<76~9XLrBLCTHc^zJ1iNP^6k;r_eU8Y35GbwS-BIDqOm;J7XF7|N~NQMgRE_c<w#fc4A6gk6H_=CHPIvl3&bU3~sC`LK495fx$w@~D9)NS$eHwj295EogO=_v#?pd5T9+tX2i6L*vk?sAKb)F;}J4q5g#PcF1sux&>)DEG-aeld|YY>9MllbKs<n1r|R9x{Pt@Kph)3lVYa2<FF+8RV4L7iBe#cSO_qr!U?emYlJS{0~~xY9*MM8*aRq6u?B29!__UEBZNrC2(vYOqYkuyUw=@Cjz{5Zj$5DsW*obr*t8oe=U5(e<fDI>D9%c1HmQ3!Zl;qMV_Y)<HG``=9J^{VpA5%zpMyf^>JeBONrYfFG&VqGc`96Y%20D;P8NJc9Uv6*<{(U=1u$N*G(V}#EHOadr2UAoeQCXY6M&Wrv)rirG0<u*Jr;9s()Pj|B<zJMF9%?Vz`#WOf3eN4S5uNx)~zfx!V11Wm8!(;>wt6M2-=W3Bq$YgGnD+=h1q_mOQhmhN=$yb5u2kvc4N1Mq0hz`wzIo@)(}i{j>5gTX17h!U%JZ*_0UtG2=NTGOkU0?0&2dAPumPWZLU!qxZ=fi!fL~-PyGsp?Jip0NJVF}kP5!MG@@a^rxgwzU=cn2-Zl^xC}iiWN-ti|$q~L0h<c*GL}n$winNUEB_!63cs2QfOMY?uy@62>jgUOodm~E~9Ck+Qa<xnP54NaeOAU(I-lukdFZ)8;<@1Wsvj)LGLJ^*t!C^1iY-7U3R8?o$mlKdGX@k?V38WhkOs}3V#r?Iv5xW*0Y^DC_;d7k3d5WF~o^WHxGI0_iFKP*+!7Z>h5pM4{bap?9T0lFK$Z+ZY(@;oHFNvI#?cawcXi7Dbo~S=&Q%!)@;wr)l9P7{6eRAo%@AxIHZZ3fU9c~s8Z!CILjMGO1-<EIxM2`IX`FSc|#zJNlIo{JPqsHSV5^au-A!(Fi^7&*|INfLwGtVZ7QUQzE`naZP(Qm(>t1Tth3sSnZ+frRfrQ|6@&rNR2Mtl!wsf<9=D<`U-)oh0O(rPsn&mA`|rSc?OX>&df{RY7=YjI+)2rZ!?leLtLGU3bG`+ILBuMEcz7(~L%2rrZA=AGP(qYe;IU!nVA!Bu5v77LVJ&IGmFt%rnYhOjZFJMPb9W|3mVg!~=*Q2cm<$#WdW7t}?jy$b4c3CkQA(j(M-c6cax6nW!5gVchBXebgN2COu8OLc+{Agv2nppOx&uPxieZ0;LlLkyc07y@mHGc*u@KgHRHwL~5B2@AB2VP^nVvEh_NkZPu30?VY1E#tsRZyEnuY1d39Ap++L?hzh@(GWXNK%ro!v`dwm;f0f1VZ@lC87scMt?FB32!<fgE0Z8_n3=d;0u@Ws9MZkOYq*Qaq|7I1Mqb)ExhUKac?N|{`urcIF-~JcRE{hmf`&eo=LR|v{v<LGqX_3v?2Z3?Fw=A$tjoDqOG*UhSpkTznsMO_8dlq(@f|CMcbc)>J~{Y6MR31&-Pb<8z+7Kg*v^hZOnrU!ut`E}4joz;fc7q3Nph+<2dN0~2V?)PB1)^<sLlQG3gmd8^i)MGpz{zLs;DSf{18f_VUqVUKC{TUCjCG;Zh{+s4B!4;X2`Egu@D)2SBDqQ#bh}Qd5(J?S0#!KP#T=kTI<&fd0Oy{z84U@0)>ybSuh%g9(#b0%V-=q0)v3Sy?zS-H5W8gXOjJ3Y&F+VvZ>Z&qX-ItAJR~-R4JnMvH~r>J}*Jp*8PQYw6Y!eeg_2#Jx;>5Oa-V@7-)Vj`xNO69a}~FkBKA@yk`!b!%e?oosfK-K%8o6$(<dFqeXEz$gLOSp&Uz6fB;0~U?~S>@ts0$!<FIax<B>FyHr!OCn9H5+qF#_aXZj2$XKaV*HvmWJ;9*gzp=0VKZ2h*C7gb+t~t&yXb=@YxhsB?g3*D+GumDtK-BhICOrnKyuf&M;|U$_W7il(_;UzPchSve8!=chA82TQ1wl~$7fcU;os!g8O@g3eQ1-EH>iTf4i@maF^>z$!Y3-admN=S&Ayj7rKRO?*LikaVRuV-yRR=2p*SBMx+wWQKK7cGWQ=~4SDz15DV9|VtJZAu~#`TxYU4R+^f<tSJ2t(wkLd#lz_!tqyO2Pol(d%;0oyZ|17{m!vOp9X<$rSd~X#RhBLDl?#&_oBEKoI8Pra(U{@B^ge1`OIkBZ;~Pvy)r#f=rGS{caBga?Ae%?g7=*^mV(MP`<g`UdslzZ(nI*VL7&+^cXe)3IS@FK#D9dH2AhPP;l$QlV_TB(nh$01L@j93wTgm2>RDAOnU`nUJb239jOSKt%baQ_CO4%pD_bvh_(iqAv>hZaDC1UAUsXZ@Zf82EtLGqAiC_W3|KV0tt}0GXnNZv(J_MHg)U(;EY9DUXL2%?q?BE8#4ab&5N+Nl1lRUS3{=7!Ak%sX`Xr)&voo#Ah7&f1hG=0TAN*Y<sKag?3s;vCp7jLJ%d9vMh(e5o)q~iNsCZcbYh&S|c6R1%ibkFl`sgb<DL)CuVqMEjM2t;yo)&!{!4Y~88Sld$(C)=0-Q16j4`;!sA`fP-EbT)rHbB<H3AazB+4S(WE+R&%6z%C9nP+2JC{c7v<Kx6@?(zL=7?`ZJRXx>mvo7cXZ|e~Qwf#V%Tks``ssjXc;sdWa6p5u}e2jOnckFm4KI}t#6b3lCBNRm@9JsfR^>!q_4<pDMK~1ZO8G&a%>_}4#Y(xS59P2cqyUYUEy0{bF5jSDb8&LclFc}|6+pOklqB327FJSw}MHxV;q$L>);MAHI=I*sGlI-k|CW%WBu?V2+@#tpQI9U+qOmKvKAq}Un;#FBwc(Cz5;knv@ht=TR8#Oa86B@S;Liz-O%h&_w+pepl`I~F2n?{oWumJ5VDn<a_g;G%=zzn@D!y7RN!j9-7p*o07tx0~Vjk7}&RVdsJeW*e&y`N}7p&v*dr|j?Uukxzal=l<Dq6yEYw3|J#S-9y_V9q)e2c`GZrVe)K4NM2^rsGDY!(o;iJt5jLE2E}Qn;K4-eQ;x;HGpihi%6T{#Ijl2M7We8Sn|w%;}00Rr1X|#1xk{N>hr6ZDZz$4D!9;L0!wpnYyi}iGZC4s!A%X>P&2q7qB>B0qS_R&y??~<NH?Z+Gg%{_8LdONOGC%*ZY?7Bw3o0OtAtB2Es<(bgBy*3lze*^JUv9ju|Npwaw;uaIa(jT{zq)7#(j)C)hArYJL-<jXHQVl;szeNA?}O4nIga_kO^JF8mxU(7c&M3ZIF8>>5eIZjfP;v0@?(UUy$@E!slXP!|wn$U!Lj*3I~AA7|h)FDkre$x>hm>JM91SgOIq<^Oev(8WfdSAg4L;prubvCO5eKt6NTcDM)6LYB}j*;a2kb_(!hE?&IC1H`}}F7paGd@`aZ?iABccQBe&O;-7fZb`XE9G8?Q{WV<SYiAdF@zmtPX2~%L%D>2`pE542Z!em^9Q|4O-9=BasFZc(BgH}tY3rcUMzZvuHV-UlI%|m&D4>{tO3=(L#*_gu}40JnXyhV<6R^OcL7HX16q<wrQT(E6TPsYX6AF0H_V-G-<r!(-bczPT!-gNVqnfqt`w8yIozMgzmOqINE5bI+MbRK}RS~L&ynj(w<Oyc@{s(zua8F-5fC!BsN?UCQryIHZ1G4;A-UcK}@PEkQp&2cdDcZ@R5C@p8r)nJP)-CZnT4ckgC<{^{AOpF_j*Vc5JNvU`ESFlD1a6Mc|U-<=TGp3I7s%XdchduF1|CxdpfMtjIJ?9QSYlmC3DTaE{9D|#%7iBL7X0L5)GE0KdOgKL&88M7ddMyWO;>oL)JwK=Yb=b<xvJQd2te21f_kP70F6S!IHXLKjaYv8t#rDQ-OE7*2qdB>C>~ioetDt}l(QhHS_E-DQN}(Z1v?waWHfo9!&eYkJ@&SE`tnKG9z(rHiYdY?#vMyl@BlOFk2|wpXFc0+tWHQiELPi#-5GDo%s9uI-RNp_GHQ1Q;G39hSrktzWT}J3KS1_fSUPy?JYBcT$owucQi76P;->~70yIb39Dd-U>fMghE+zTT?WOncjyxhdE4DjAbNb2?b`<?QLt8HyJ*Cn+u$kMX>d06%-P|25Y-IDGf8;rdnA*`K)@bq3=`3J7<@hE2BQJ81@WzTd!@5ThmFpf);La^Ol#7d1?pJV?}WO|MAt0c1p9jl_xy6JCH<6*$~Aqmv5$<;aDqSDwgMWjl<*m10ue;~>hNs(#%nA-IU2_8hbaA?8l-OlfFVz$fR6XOFB0H}st#n(=mgQE|U^cyISZ++Tar(dAPW2W)7C>3Q2yJ0takv}#scP^Gh$S1S;D&Sa@Kwd^J(4x_kG6J>au=AR87^m}KP>U#&Gc`9NWaq|EX`MRJjJrhR9(6VDQit-)g2wJQVp<YD2Pati5o2a)gs0eJEGWuvS_m=ydt?83BA=M-!^DqPIGk)^^llmtsV2Wr%}`f8o=_O^nM>d7`8}*jlpn1Q+}x{yqpQiA%k9$OWep2_kY+4dfpeye10S&KYY#o=rfQ9*TACC67;W(tBXHM;a7{H@pW1w0sGGSit%t(A;z~Lr;$$7cH_Zbz*y!+rrxvAqXSW%VM#=bt0FKGmlbbh6;)xIET7FQZb!$?;sc^!77$c0c;Q;jRKY`BZ*1+LS8D+jcuj2saBL{=i0~jd=j%dWJ*6Rd;yz{xmr{Q;knhumJdEwhrPg3Fk`DOtiylm8O4S~l%B9JTV=NNL>)AfXI945!dqee1v9N_SNt}H`IbTy>C*dHLI={<kKfxt!8c}l1L*6)kC467}p@VGUtVFgNBf+2?dcqp!j;g!h=!_}nVk^cTDSQa6NTqf>g-!Bk$X6v+|Bh-HAV;`>4NWmyK;r&`+!Sp>jB(TGeJ4eo3vydrxcid+g<0DNC7{|hWqtjkhW73=|E-3%DQj8|u9B8h@N;`Q>;6atlR+v(VFV32km4T3xsWzZ2EYONW8Y!3q0A37pKgB@^5$BB<D|t<KdNh;v3-eA!frTPX1X9?~V?_q)uishZd;3z~$9UY`Y+oOL(8HV!dvx>`XbRCJU2Kc5p#%{8*ICsLR*Nl6%Za=LJ!0Z<IUgu^iqnbq?<}7t0;^(cnfT?s&+n$yLsaqej;)FgTUA4onz2n*YGR2Fv58Zh#LA}5k+BLEhEwKL*R(;Uc1I8geJ3S2s9M8uyR2NUOqN|Q=1z0dgHN1Wl`VE@e%-#@1>E7%YS1suX6;%1*4;t&*IoB&1_j}DBAPN>l8>DXYJJxZFBXng=1<f0g+jDvobhEGGBYpH*g&%uOGU3UiihV-H14F)w=)aJuRBEt5MFYJW5>bW#tJHz?m5nDx3o5lB}8Q|QS$sLv}WA#wK<4CjpXQneLydB61$i3g0~BH7)(u$b{RUPIwiE^5U%Lk8f(Yq)5e~N1eDSKZ<th;g=T=4WXioLM5DO9qwIjFdHC(v*95QB6GlVZqdhFa2=Thw7BuH*Yy7v`>nO^<RxEPc^Uxd7YZUI?t{%2F>J5;vT;77v11D%I*A1#!-w1sql4&OWKEO+HO=e_4yCBq*uB)a;T}3^K#`)EHmJiH_EO@duyiY-Tl{Z304}Z1s3X=HfTDW$}PjK%q)s=rbUW^YVt!wzL18=|+EYz>wCv|B<I%ep%TxpE9T4)pfqWPFysb=#9sU}bw2Gt-z@Ae`E(zclvBhEai-iy)q`G2vGeuiuQK2PE(MA|6Gdp_QtS|o<R027SJ*xgrPm!n;ufk4|yIj`450xam?0-ZVB3c$!3)jQy0KwR1)(1@raV0jEdQ+`R5Vq{Kzuk2goY$K9Ee|j78J0U%51WFx6U&{Ec8CQ*7mCCH!74yq!r@pn$9sid8zDJ82S$W3P4Emow4x>Iuvb;;;U9HB$d)&u$_#U8TDSigXG&ILS0%$a^^8Ry2+G8)kXbqw2?R4otSKeiga+bQ`0q)j{Yl@2KdRoLy8u(tenjvl+svTQniWwHAF;bh}zcdI`{lR{#tWWNSD)hXcen98A*Z*Nm{7onNk9B`L$83;9mjm3Z9OQ=vtM4xz<^thII@5DjaAZKXP{EX)kzAuRAHT4BJqrp{p0^p!Gr~H~p21v3<4l0wAxr{bZ@)&*y9f*jXvz<lA_v!b2~<d@sn^tfc2gs<Hw&#GC0D*H(Yi`fw@OmHR??AB0jNOY=<&BurMJv*Qg~95LSy`njeP9PBy5V{((peAJhCVwWPLh$%BmCMAJU}dYc!vze5n)e>}gm@&+f+Mmy{t9mz5<c<TIHG;aIEgC%kvh8~W>TcYBtHpZt0V14J_Oee;t&MEQe(p7N0(M)FK-bKu3WtLqUuA@z~ByPz~8l(Ky8@4o0sEF3bQM}~X`J5?Wqkw3vY0Azuvtf;K^u4C)sT8tjqj}hgb-=~S%GzIv39K9At;2?(KHmG;harhyl9jt&L6(uq_!a`1^s~GIxUlFckVW${p4a~=6^tA|92>>zjeL@|F)Gyhl#G)Vq>N~g!W~RD+7fuR0s!-q}cl%FsMXAd!2Q>@72>Bf{LxU4bVDW89Uqe*^&@WLs6*c<4@h4m1TH6egyGGWq8tVwbSKxEZ7CG_?_Ttj91c+2#lG1^YW{`z`xKajHPX^H@Bn=JfO%`_5#>BZGyAAh}CgfxG(jcWow8XC}gn8$2@*2%-Z47=+qNDu$Pk2G=2EFHKi*h~3uL`dVzr`7JpUqB4R{4^knax9o3+O3&zxG;LKq7Lv|6(tymwr2#RRiTUe`mRbDJI|nngXEz({|-0i0ucVqcFWh6nupWEIGkfp^xRRfxI?(rXHr}vFVP_;;|bOTj~lDDAvh{Cx07GLZLu@Q{4#y5?}mPaAY0>7oM=tQ${QuV$G))7gdh09fC7Pe<;X-_R~e$ID?)9jxVB@U;DE0%(K%rzGcim=DelqTaNqF?`ZZpt7?CSO497sIVFb5aJXBEB7dtjC;qD;rM{d4<d*Z2ls<scmVWkIRUUy&3<omoX0-&^+2~Z*Yfkwdih=+J;k42g55zEB5&Pi9O9Ct+vdKkrCTpW}vT0_a$_+AvEn;2oGgb|>w*l&lBpE<JOPmhFFbuPiI=R~TYE$(($W0LjHOAnVVhQ6>M@tVtBV*$jcnVU5NW>nUVMr;ZOfsb;awoZiUO=Q(jbn0z0gM4^0Tf-W&58#jK;f+56<xcOu4k_|oxcamW*whoe9HYD%pcP6n!DF}x`ff2oj14kcK;sgLp)|=$-_KF=bq%{wf{enKvU>qT91Jy9v%_XRWh7>gYYrc)O#|~=E=KZ%}OZxB`Kk$&ibU#)O;~6x+81YtRg8-CN<EHDbkx*T8AMw(W$v@u0dVutj@+~8!{y=j$T6p6hImlJD2+R4_!83r~(OLQE0;f3Z3YASR+FNB6jR4!t{>;7oMX~M8g+C5nu3xBJ1&ZJdH8nt0fPd3eo(^$AOTADosa~K|Vk_CL~x#N0jj&k#?dB3ffj#Kfj;NLs&hzM<zwjsWmN)tvyIXaozkL`!+emNt0SpN57()eeGVV0s%#XG?C|<HtXjMLorsh<J`oB(5jF0ShM!XBKQb+ttMfy7T=LECG^oJ0`gq4=C={oR+|~Wa;)rsXcPlQ^l7`zI~T6Y10X;Y2>FnZeMyx>(pJKGz`yt>W$+cH1^Fxb${H2P2r7MdI(<>XM<#7wX*{7M$i~w~<BFoVPws3^9M!%WYUK&%K~@p%>naJauOX`S9y4WDnqmrNU#fWJN&S9Et5~-6icCyYy~X;_Le?Q(wc08RsH!ZRm?F`K+lD|6>@NewS5zn3G);6;JJ}CWCgrF=SX6*0cEdpN+TDYZNxi^^?ga-W#=LawD-(aDcFXUhH8W4&{0p*)dU!<i!pm0j0u)-Zg5oh=BAF?UX+h#Vl5QQaw74#b5~Z=20KxzpTz~-p3qTZUpuqqZD9kx&q#jV6)>^83o8RO&n#W|iE0&1e2&8m>q!vd#CRnS0Omuu;K4RHme*fbqomC!5I)Om#A#ge$5<$^E?SzU5BJF^U=x#XH6ViNW<N5b={yVF~qeEIm@NCwjSx$t3;yo1K*$!i%c-3A?!HkLWq}q3&_jA_jM4LC|u?k4J4Z#UCN!A<h&UjID!cQHF^7(jsuik7Xj&`<GMNgK{+qvd;ZrGf^W9%(Fy46a$FcbzZRqk8rPEJDRk>-NV*^8_(S}^g#ELx8w-Pw6FCeC?0YP~lvjypD=Y`WfF`66@7%<M&mku@`JXWd!P$!6xFWO?D}_)gTM`#Icy8aDH0v*#s)k-e{<16+>G)%AKUpJm35qFC4fPaTO}gLahi_?S5+)6BM`Y>*r4uFq<{+Kgqp4G?F6Qa*^WaP)X_e-F(Yg!6)FmooA$50fvJi<2K9GXpVGW-cEeRVZceYvxi%K^8q`tTU6-VwsoBlrRHbbpGJvd>*iP;Ikcx;mJ|-rer-r?uATB-|3;<ov+pAAA`=_MedFhGabkGJhCR=TL+zEXEVBl-OoAM6F=77JKMDvJ3i=kUGHO(N+28}5ST=6r@KXF*xB@r8=D<F*xURmv~=_beOop+WNk`$VT~p0iGzKj(ig|(x#_vJ`DmJqU`tG-c7~P=V_F4_kA#Ybz)AhKPROQknsb_})M|B(>V$0-JthMhJWUM$3>&5!oBeD{j`E<C?X~pB&ErS%iFg2Ed^9>27BCK-3jvXzmx=KV`*iX@vdS@`5pnq_j5j7NrWcgvq8a~BNCx>OIGT*k0R<%R0OG*|0}dGr#`3@<AR?B??C{|5UYl>DK|umSU8GL71}hSbfk+AX06vlcwgQ!OW7(kFCL2e{z=G!z4qQ%Ar9EY$-|lpAp`UdPszgkxy|NI|_7CECV-}ijA`0Q#R<OuCjyU<cQFm}==NdNniD)OZFPXKfORF_%Nv3Fo1{(z6RKCK;S+pOioJq36W(p_r1kwe)MuF_FN>Y9MJXjE?N%$VfGE9E#seJJ%COV6QYo2VwFAkZv+KxHsGwSkN_SW&-@g8%HS!~h4j@->#{)ESJVyq0;uDRu42D`|bTMP-x*ss}~-TmBT<(A&Q4>~4;!8C;Gx;>eEUgVRR=ucYOa<Rw<XJoHi`y%Co>|8Gwi-R*}=b47hEa|2|f(~G_WDqdG@*tA5lia$A=Un!ad8p)9Nj}@4BLQ<T02mx5lSyO}c{ohNG>{L}!3k9g&jiFsH6B(GAp?megdk8LAOJFg0002XTF`<}yB`ai<B4;?Zd4HOIO<XpGtocIU0mByI+7uQ;4YHsssJ9BCwaIl7+5^SAi^mlD3Em4NI(=*z&7g0qbX6eZ;OvIkvc^Idliv>d@Xo*&<5ez_M0%Cnu4K(EJ@XoqYVN$`QusG@+wO^je*CNb9V26N5Oqowkt|K7W1nC)loJ&Lo4dlT2H(F-dQwIs`9s%z#YmT3AK=bFUnzsP$?qyUp<l*3hJwb!RwG!Sr6sELNijH<TlK(b|*KmL15hY0DR64W@@9c$)y>3EnAKJ^+OaU2!^vr9J4t=h(1yK6@Fdy`C&;L$y%XTV<^GYGvAnG)N(m;iZ_mIL?0BU6HXn(v!Da6g#q<iW(Km=&xf07LsGDcb^Z!r+x0#W_f!^{k@?lrc(D`KG}&}k%wR^O>v^-Y=@OezTM#$<37jl6&(qGN${_<(kVdgiH<;NqetC%I(vJC9ywO(De#6Uvvtuxu>-M_C%z(XDs<GAdclM+}veOL5e_P~4Swc+e3ZOKJOPb5c3e)nbLpnr1D0WO$CZWe{<BpeR1|6VMM$&>BU3Bg858%3C#pDyQrepj+RuAa~1XC7d0WmFuQpQ0a*BaL_Sf?OAzjVI`zkU6<f2!^4QQ!8P=aQuMk*)gW?-yU7=)G-GsrC16BsNS`d`FAJS0;(u^+4P24#LZVjZ?<~Y~4w(uPO0(9GH`sCH3+^0{iuj0Hi8q4o7@nFGTFByrPx94f}`8s?{5q8P`P1JOXY;+8wJCxe8jq<u-JJ7WWP*^r9xI83ajQHcB<G+b9fqC$fjlqtmFQ7&oolz+Jhqlb7P{y4C+uZkXZ5x;*{MTqBrGvnnRb9ngv)LVeGdIiNtLu#+Wr0>6E1F2L*ggybRLIDCN&IanNJ;(f?ij<V@4`Qib%WY3AH%KKpCi>s#qEFJRt<isBYjx(S7BXNM(yJj8+v@6>F<AM80kpP9{4QHpIZGnx3<$feFoRWfc<h7V*z#;;sEd*m#<F@>(4R+mz#%+ECt!CH4ByP@zXkTG(WZE-}a367t$Y7ETj!FocTkof~w30kCRQ*o(g4riAv#SNrL6b4&Q1tgG34*fKBMAnYC#E2)RUTBWHvUbJPk(&?qdx^wzUNOiswy@!-$Ftu7X6wr>R{AX9d6VKh9W?^c>xfSVzpCm3d0FfBtrUeuz1TnuZBW@5_rw|L@|p`)Y<`u<M5{To$-kLjro3l2KZ)`m&eKWlJIQpC$3b=8W{IeZY2m!(vS=42pM*^dm`_Kz4|1Wg$`5>$}P_7t0eD0D-kRx;4|NxLu4<tZ_l&^QC>?!FC};y3_Yd+;(XYU$?(`(>$##faUY1QTBY2o?duDtn6-8`1ol>>_&9h!Nc^+69?w^zlDF@Zbl~vKT1Dc$orz_d3Vq!~S5vX9b-C_h83ibF99j^`?gJ?6ynf>Cj^H4<^7g+?$|;w|^XfgH&YBe?Q*|fjA8l1l+@p=F!UcqQ{4-7=ue!5bLoOa3h7*yJersCZ>o3BwbAU_XkVWfDtAV{mQ9{09+#LE@$WFdVfo7Z~RLn|$_icboXaaPby2$s5pNMsq12d_S#4NtqzT?&pbIidspyqz)>Y57VcxT$@m%K0t^e0cx&^D+w_wwQ<)%m<l(0|nhbm*c$=%1e7Kc!Ua_Xq14bPRlIJU6Qbn&=l&qH7M0&|dXgr%h8*qk$`X+pgtCE;$F(1I13<r3O|1suwMDc+Xb}frM77!@<-sSN*T*cmrnjikU$lfy2D3Tj&UG3_+-3_Zm>^v|aHUbs{ka(=7T-d;!{g?%&B>SYnNq9worJpCZJOdMJIZ`nPK)I1Yjg)a?_=QPkZT8A0Q9Vw7*$3)Xr_R3ti_$q`)929-qD&zc4}b|^MwH-`futZye~NiS5NQKOaBR{RJcbHn3z0XI4IO%S}Y;xE*FjZt46WrjOjO&0PD{7^+Gnf6f*mZutw)Hp;eH%<P{9ZlivDHQM6FSz!;m@oV$7hH{vr8MX}5p8on8=e;i_}gfpn(Y!nIuWQ(4_YSN@r?Wp(;*&6=m-FYO#*DvazRX%Id|qj(IRXqEcQt*1&<U>V?PH6$i7(TEKWW)7(_}L7zctySxWyX^@o+QU;mGO9fJ)1CUUO4kdT;3VJVN)kq*2R(iP_31DG7G0<07*_CP>gY=Qwo0k+%rQw4VOj#-=5!UB8bo_aEY7PuN|T1M+H(E6|9I|<t!F~9=Z@8oq-!<HDPv<HIb_5f?kdj3ubV%4%*oMxcwG-RoLL=^#Q48OaFhV@24_(5<S1vKiq3d*RwQG)A&HBB~2UGqHP*Vt&uqR)Ud(f}cWp$a9h{ZAtv<uPHZ&je8Td#&gmLZwz-2Hal?!MeTE2=k0>JAIrIP%CAH4qm`j_v}1y4Qe2A%{CP<>Cs_(XHnRif!^hCubY2>4(qv0w#*#f6-LNLzwPK#@V}FH*K(4ZeR{!sOAYAq{|rQt%?6~pE&O|V(~IPgN7#_h{CaoFg&wb^d#c&1;@4)v4KO-C4ZhM<YTvoU1(j27=d7_%MOew;QH^|WBLAIvMdWR=O%sRRpA!msZ)KrDp>MOG``W>umLk5j<F?7KRBBWv&BPwJRzVJm7bGr@Iojt{i=R}Q(cxeVQrER2-_T-^w-r=^e|WsblY#?aJFRecDb!%xd7opaiZ4>(a=jg%aG|fBE8Z}2#ZOQCFfl{2&7rP)mDmBCFhX<(7~eNjM7q=z>em9;lGv~SWW-Irxd{X#sRuD-ec*y1?MYob<=c<IKc!U-l^4%aTARB3FhCpbAw?qyyl+@%1bCguAjnozEN(7Og%@~ta|NdYm?+RI!dQWY@`_n*wgrTAyzzN>EIPen>odYW{(_-Unoh48js+#=;@t%2B1Js0c}a#TOD==5g$8uU@~))G#$`9BA+3t<{N|dMktm5{OK;D0PPI`4T*-jo+~I25J1PuhU@K35oG=HoV|?hbD2gL)3V(n4%7opxoSFxIUpiJs`On328(|v@`l=;0#CF{nG@43y!_qSthWm8(f9eB+tIFS5U?YaZlU=+{Py+$(DUEDvjo|g{*u`#gv9;atY{bKEB^A`%04ZKMeCoPh{3Dy8icnyzs3d{fLW^9Q4iuO$QK`h-gwL8J7x>Ck72#oD&2LIvGkqZ@T#K^%Z1t4ugUtj7cT}R!2+?Gk3MTVa%c(z_?!Q)v)a#H+F5V0o-AcJJV7&LS$CV7{x7wsCH#p+3Wd@0*Jgr$62`a+35>oP>hXvTrRY{=)S-l&B9ef2_`r|Xbd}4r`YVw0+6GttRy))}7PPb*M2rj5aWs40RKos&cXv+!jNLhtb9>d%7Ht1xNy~)uE$g2XT<ia-WhF5JLi2(n=2?N5)!+zy>j!W$<*F%E06Vn=AE(DigEJWpw-ZTjYa+qePK)X$r>Ye^jIl-d{;YA3ZnIsQW_P;yDsqo<ejA+|N@MywkRIp!OHuAzf6vC-+XxkJ~R%&Zkua`X_!$7MK(RL~o6&*;N0;4IB#JutZyo^0?({vE_YB>a!7Hcmtcr_kOduz9>+%qot+(5Ku^kUZ7p@ZEcC4%Kh5k{sZ>L*jh_M@KMZdelx*I-<x&y(#m*+R44Rj8ljYJ>P}ijgLqyI)a+VXBD44FSDKJBzu!O=DS0y>EC4focX3T6>+upMKSmqs}y0u+4lx2RtVSVg}1dnwkVf;GWjrxq%jc$B^TkU~F7)1yOSIh|EhI+=QjkgXx4EJtoI?h-AIB)tf&<Csmj5Fvdar<Q!UQrGa{M4}Gk?tSlgDkTV*2g5SUH8ZdnG6d8fMT*+Fv*V4$EF332A0b5az5V@kPZnJ+;PASgoXX%?c#D822<AwdszX?6WnWjdy(3N;Z>SBi*x&T)Mmz>H$Y7V8FYD9SH7Dk$g2&44~>=gdd&Nf;ft)_o-%fX|y#zGiIp06=-z3M@wWeN0nR`H?ZtJ6YF*%=sOG09`97#w({L`3fw<~G!f)w~k@!CaoPyPXV(vC)nCAxsE{2+K|-9Jg+h2~)Mp{ZB99z|sx&!Fb=s2714uhHO9*V90RdLbMbeYLY$kC}zSmRNmj{7VUCgHXI4ld*l?#KWeLtN!q)ba49IxoOXrYzgyb=G3x13{(brnz*idhktIdAHBmlXSj?)qN*xvG24Fv~Rox2b+UTqW*?xgqT21<=@Ae1i*Md5Wn76Oy+V0olIX#c3*eZ#^myq^Nw$>7U1mhEe=%31l!=h8z;EI1%KsXD|4363C+MI%*590N`089+%AvQuh0|*iIvyUUk<U<^(=xlY-QS_k#jReK$f!e5%35HrgP(#C!D=6SVWOm1U7Y*f9Lg#=RAPT<n<Sb5|`^Aj|3hBVbpG+VqGl|Fh%Q9UBzH0JMB;V!aBvTGW=%F#fyGjQ%a~bJ`<Ds0tBb3{wc7}TmA~CK(c612K`26+d9qMa^FeC}1NKv%_leXajin0F={tCgFF)Jz8L0p5I5qEldb~OyU8VB;(>ipkcp+8@vDvm-az>6axq<G)flkEdv7Mm7wvo9Xq4gM!7H<-t)G?yF(byzBwxTqV@pq6VnwAaJh^)COC9%sO@_B3vit?dYKMI58ahe52Zu;gzVed&@<Uo2A$hi?2U)bnP62RXt@xzx_Jfy=8UyFTBiBT%tgI@inCL$>GycsKDKjp#pPUnxqI%;`e3kkV<xEC+EHDvS#5{oc#idGykCz^kMhpW~&@>9h$ATr34Ikj7_G#>a51hxQV9*@{)USb=2&ksMd!U}Ij&`8^px@`?5yPv@5elTdP0oqk+^BGcLnDV!TzP^El;<0Dx+YZno5Dqy!yN=OkrA5yqOoFO~ltp(+5l-Uehfu+_N$*DGNL$CdWHW)H|rtP;5M$yb8OfKvhsdY1FirRC8O*0i*<8k_0u|c#sm~VXFItA^w$Tqfl<GEtDRAdXod)d%9@s1iktGI~61B*~SKR_{~r{Df*Y^HAy882RJ428wNT-w~|Go=hjpn|th_RSy|5veb`_;1v;M&e^GPE476_F$=s_Qu#Q&iJsuO#C{pwOcLCzJR3vsVuVIP7CGdMKKZ0F$UFT!xcrm;sOEK3tavxqfYkP)@dMY?gRtE4aa;*x@z-E6Ix_ixDBxd1>1Dsl75O+V0t<@8uDww5;-wh+yL;YCm<x7Oea>kHitFGLFb&~Q>;A}f~9UQfA!u7@bOPaC)U6cFQ+3|DeRY?786ggsZRGvJUKql8aCy^ZN39FQRP?f8Xz4w$E<q}$Jz{bo)<tmTcx@X!>Kecxj92yk}SLq#!;V(V&|oSn(sk3{1&$NS1B5P%Fh;JU*Qj8<NuhS<_+Q4Yo8G}t&VWmW!^;eU9(!?X<bAt6CgZN4+y^%G(|*>W{9wGqgRJoQBs0%0nQ&PqmVNy1fy=3!w^cp8ld+Wtpbim@`<u2u7OL28>ut5mXIE#uL_c&a1A?z2!kSz>ne69jd67!Ej9ln><^Lj6OmySOpKEqj}%VGG&5{?@HM3$)!P}pZG*L2ATtap0Q={2AIdE9A`h;Krel2abo_9BI+H0&fptc-$EeBxNQyoMc$j*L57xwManc|n(%>~<KzE>)$v#)@1^)1@$#Gnj1572;_m$^vXQos><IYWohTli#BEo7^*sQB#^mgIT0?`aU8BV-PCCZExf#ow$wsK6#;##sFV(7p&Vr_se*v1DXpsg-@`1Q%-E}^<3g?h6tfpqEd+iLd!;@$v?mIrB3?4q?mo(!ch){(OXNp0pvI0#wv(Y=cx|E(>Tk*(9&mq=v<2c5rWzEQWGWf>YC-x2E!O&(dNj_qSk*1*sGnI@m#+W8VZ<W$&>fF9q#3&~Jv=LvisWfyWS$PEGkD|ewZnn^vyV;rF<%ssfNEnp2oub4vgUUV;i)!@$+)ZK{S4y-}-4`-ZZ!W9hZ9g0vKGtF6PPpEjFLy6yE@37yLrG=1mpU^TUGk9$kWSkpIGWo(XbIc5p&pPU3$(hFZFr53|F|3VoX9w!m7QdSC_P@K+Ecq@M?e|&3))z1MZ~m#FuVY~P_^R?8%mBh#8BL-rT=cDUF96Fi$E}(Qm=0)Dd83d>YIx~foCZeZk>D6MhxX=+bN{^ww2MHVuLWEm7?y`Vt<I(9A5uJc0)I)E&kWd(>M*t1MORWo0|#8s)R%(^KMxfb9=eu_p8YS|mqS;-TmMpO?yPHnCR{=~M-dsXn60-UGs%9<9$lvbE!Q?@>9QTGQTDS^#dQJ0YEl%$6U-@bI^rzQ8??i(h#bvkOc+aVe-n!G%zP~-YI1jI8i<l-3~V$_+BZOVqTH~ipnl9P<YZ|Nd|wb{$||dLb?~b%z*SGKAv_}YWhx$Q>I9}-Rln~d*Q_d_k^#o236`AP*{CmxF@R?~u9&Jmh5F)ZC`Gcqm`h`I5_8S82$Ho3O3m`y4*Bm)InxX(l@@QlxP2)TV3fvH?<0u_7F@~11Yv&__jEYrgBpaXM#uomMa7Eg6bn0em6Ia*HHy0-+2zDCD0&%pfA{IOCbi&#-jKPmQ}_4rk~xG48pjo=4>iCTucw{3r`SedLN8c)V68Bx>agIC$-TKEAiavx7r`8!)caRhz_3OO7|iWtSORZ*BnO?oe~_L%smiEHxTu;F1b>S(CG=CWZr=pRm)YThA=Y?o@(NuyBk@e~(AoLnrS;+0)hS(Fd<$LU39{_pHw(KpAFFUz6O@Dt#0i;{5KxZpA2o?biaC}RZ#tM&>XtOD+GNL;*Gj^}l*@Tw3&*q~g2p6xN?GM!`!~)^@q~Z^;9r&mi6Pyw+#@IfbZH8bak*rvE;dOIUEv{mRa>+WzX>%Abl79XtKeZG$j-7DQHrs`;uYJ7>9yrf@)Lfa!|~wA6cWiu`yu6h!2flVLsc|S;BxAG5j#A{zKEwO)KlXQ5pB?9x;#VunhsopR`D^@TgH07YcRb-f?zBdRzp%+4b^Zhbd(Z{?!@zpTq$m=z?;QX0cw{8rUcP<4+g8_;mt^IvZnHhz8Mu_`02*i9M0v=&8RJw6k_I9boH{*tB3?Hh2aV-FC+9V>r!!`Izd=c>|3M0G#)ktB75dmk+N4=vmL2yE2z$y>>=;n6-sH@2G^Y6?5BY=!=(t01T_QmrD4PP`1=wN%JCd&Mc^dY7efc<t?%T3pkIwAlh#Bm=I^60D<GyT&*|Ie2qpi5A>d|S#fvm<t1zBQG$=~I4&!AnAw*O{*oIJ*4kiQ?&|%P0$kh(}^evnwJczrBzVXLX(*KVVVrH7cNE%4fFiuX;Ba6*0ENU1^O75_Y-I-uc5kZx|&*l!<^9uBLql8f4Rr<RNz#Xsr!OQVrQ`MHxqOHm>rbq-oLBJ0r^}*@+jsjw{X6GTlC@h)i8$n+qhm`zxUotx3YDQ7Rc%SpMHiTs)+wpQUlPlTRI@A`jPp(SZOrgg^!XaJZinD8tkuLW8YNxSWpJ?1}!t?E;WN!lp>T4!o5ZZ`dKB9%#uD}1HDYyiu@B372bqjt(Krt#gSs=_#d%U?<1@)ZQ%L1{YllhsQ_|ceoT9Ux8)4`ku$4~>MEAyG$$ckWeKbYQ7#$SA)oF6CE5Q?72Nk}Pu1#|CwQiYwl!UlVp@FIWe(xroI^u>}3Z-D?=PF*i)jG)(5zOCLkE#Fg;DB;LCC1Yn@ex#djv5uj~2@3Vh5@FBA%>45kyim-XrxFr7$XEiPtAKfT@l0yF<M&NtIzfJp&3Ii6jo#{sIKq95yrSoqaY5{^+-{d#G(x%`N2~xr<Hq5jT8#*4v5K1&m}D*e1qAhzIHbN$ZnQ6)vQRPsU1QY-0n1e^liMKVZ7v!z{`8Jq76sVQq}p}BtvGvpX2x*XyHxkeY-Pa?V@J22`KDa#P)SGJaQryTvhH>u>vb4?AU3S6Q1spZLjS>0XZT1(t>pzL)Gky;5dnj_QU}sa7fNKWV^h&xAOU*=O>l6CmbM%8P?tTN=;-C$S}?cmH@`Z?^4JCuqL~Np7y)m$n4AfhG5J7ML!L`1xvJB$N4z8(gN)R5`lrq71X&clNJ2+LBjjZtQ3eY|U5^dzj``s=(HMepbqZQ7QI3KG9$Htxjx^X6+&s{QXs%7fbf{=(>s320s#7J9tm$w6W1l!LRXNok@Gmd}&1LR1G?(V59yn@s(k8u4$C5e^IL+pzK^UhFZCOxJ<QQl?Ug4;zxz7e4*%atJ!czP^RaPcUouLUH=a*z-kg*byQ`o3?622#!BcY8ZW+ZuvXAMB&G6xw_fO0xxnK9Z1d;wrU$MrDoNsz$72+s9cm?8@**h;bKl&KY~8DxnDRpC=zPeh|Ak+XcT5jW5VH;)&C$<FatRmcr9(t-kbK~{i(f918^KWT`d8FjkeqCt+6Rvz0US$<VT<`Ef8G{e+6bq9<`W$W>gK`pDPOS_$(KR&URu5!B51Z|~wf*{X^Jta=O3l`2lm-yRgiO_d>gxC%QQGN3XC7I<yb2CRJ6P^)AT|h7f;<#90k)~$`ukBaW-@Utl?`lJK^zHA44+fp)lZlBXF|`!Rf-XokK~O%&U(JxI3%FL#OY$jrc?IBBEUyRG?}A7ga-MU$m5?mI^wVz0zQ9<-+M^X~Si%m6Dg?&=Bi_=0+<(VeZ~SR@gzdH7LDHu%1t!|o1z}qbt8JOLNZJL#=MvjLc0zWc_a(T67up@GC6OjF<@tKDnKc!v)zDj)7q2ydkB`*c?qo^FR*GEcn$1QFUszdlx8RD4L<UcJL~JUSN`vqN%hO%2;_M*MKM?|B(EGerV40BcG}_*{YG^H#EvmCjsi07<K_JF|gGRcbX3^}>jTD!R&Y&1*a58&wi3%;EHL5eFb;Dw{LdrA}+*SL8i$t#kC#z_b@L~fD3=M-PIUd10KLo6;Dme~=iWE#L>(iIM8HD@Hoj?&2#k@~YQ)B*|?!V0&Wj!5CC0tvjJ9k(Qg-zY9($Icc4tT$!se>+WHU7W6)$8p#AqSOqnRhNbC@?D2Y7Y7YhODtv;tF30We;iMT<0|IgtbPtGB`30?OYhNBeX^27$J%=4muJHiS^hzgDCl>M}SwCw4NXRM(l4V4<-^bigS*F>;VQj<B*#?Q~!hhsh>`u>18B~{+}KqF8PqCXx#BlnUlvF&hsHS8WVyoZ)-&VQtt<eGL|R0Qdqh0dcA?!3qbMXbUIcvLk3`jV7<{>kk%_6a~c&I$xm!0JU!P_w9J6MLL33;Kk0+s?$bUDaGNk2k#NTNw*lc#o%HMeAf3EJg`_7WJ|z7!7-A&qKt4-$^uGWP!2^G}DCV`=>hX8S)b7t0@hkKYDkzx$*13LBhMjuQyg6@bZRiQ#Rj!<UfNMRktb^dhK8+u{gjv^sa(#N^_iUHGRIebhl?^dz*Ny4Rn+&7moWG78Vo^ihj#bk~!Zu;5*Gedn087QG(FbC$OtTW`iH`)2gj$@tn0M+dn$m;aTzURVPs8u5wieAdmMyQR$G0u`!~_XdDYH||@m~PW2@Y}=WwaK~#171iV2&Qxx@q!t2P!G;@x|f6B$eJ@es-1x${rt-65L&Wqses$fT(t+46~Vo`(vyj{!?2!k5s?_P(MeyqTs@{QH!BkSxehGLvLj0lmDb*uL0mHv;i2u8^%D!82tqF;7&vQ<<QtnD88H?5p|%6EQ?U~pP}Mn%V0wIUPz<47xBO=;a$G)`yAe^p;I=BoepmvQYC1xl-%|p&^0=qY;3{i=esGJnhFs9Ax8JA)vQ}){@<hi<#9aCFmI>o;i8(Tf2`f(B&g4hdW5)*(p3)<wW?G{Dq2BJA-@wq$J}FvRtMKSDR3NF-4`r?Cl?ESp(AzSto^TEpebEOdVGgaiV95iR3BEg#JFwd^5zIbV4GdCp%L0-mQrn;8#NWy7*r%)yGbT0mIx9UV+tgGTW`$_z$M9p?OR3^h2HBGNZk2ev#dh6x0*74v9yP0p`G+Nu3qZ-p_#Jk^xqEKM>R1t98OmacOB=@@(95w&<}5uA>Y=Al|WCq>?_D>n(Wdxx8GQ>g=b6QNa;wh8uV}!(F;<TZIRG}8;X=d8cAvT5y=u!OWfJT-9a<dc-=FA0MV-<B&JY;^hquPRbi}gkNja&Wt32@5QLK=cSPswUhEM*qwGOl?fn(a3&({5L{Ax#XO)P2LI^I`4<U^K-=qVTAoyxahMz%RBJhgWXFLwb`I!+<_zQr}(EIvXU^3YpeN1*X)Os;`-qT|b&ok-|btzG35P2(}R1c=<8$DvSxAZ5g3;vW!?}8&?q#-XeB4-)aANn8M4c;l$6J|h8*5fBLqZ>YB><P$u1z2iPAHR9+S!0$Werii@96%!^n{T*I86ycJEynJ;e&fs+|7fxT1_dXs_=b=EV{z;j7Os=u`)SqIcGwA*4@Nb(8XW2?_*i%ivLlYMeX!h(^NE5Ri>v+`AcYj6WJ!h#h6$AlSNkPodLw<o*2|Rz58jj=>3&I=Xs0&?0&IHz^)UcW8a%mxqCaq+A!UNLKU60;sEU6Yr0V_zztOy9SjP-mMX1F3a<lIt^iZb_&4>cr^&-vpn+dtW5(%6&Ajz*-jn7@mm5Jt)OTgE|8-))l7wDd{Epb|VnjK;qj9u23ebcR#uhkKLw&;+Xs2PjWCW>Pr`T*}2;ilpwGl#CMN9?V=W%Rw0=0$t--gTrz5^;}tQ$=xpr~<A)fG5X|^pp(^VqVC0{}cf)lXJw7vUD6k+;PH;P>t;Uw<TEkR)beB7J0zh^u1{or5nJAu`w$wbQQBJ%Xvc}BPS`i{JG@a7|{kU1z?%y4^kAsGF74q9qk`3K*PJoY*BBVuUx?8>4dP~&Hiw?DmtG(KMKO+lD2pbtu&QyD~OzUz24(?sgOo*g7Ye~`pX3*FA6mzZ~zJDRoO8R9&xbEwpYomeVUl-7+mNz2v|002~{5o(AmbqW`*@}q3fIv=8xmkg=oqHC0??QYo#1086zUs;VF8uG?*2`G1abu-3SEQB^VXtRNdW4K9tpOrobrMlFs0F%X{+fTMb+jXQgTRrk^3-l9(C${*#i)J$98fh`a<YwOJs(hh%K`U6skW%J-ze;~|MMjYUI;>IUGBZP&k8J;ynSq@RH8obg=}GM%=1s?`NMK%#DeAj=L|&FU)h1L<LQBQ@CYux~LH#6^scFSRxWDUSnDW|^T3N_ilU#dY)bbibN4l>j8Sess2>+O<MN9ZX8hRCj$vB!Qe}2D3}bi7Hh#q=WyXDmLzy_@eq0_kNzN*Vzpn1<P-~Xlca=^$~v^1$ZQ}Kp9u?V;o@B!j{J5J4bzBk6_v0VgmnRhY%W{&@H6+G#7F7GE~Bv_JJabe9t+&DjLHZhqY-oV{t&QW<%YdWi~tuXE7V{B#phQK6k+SSsQckZ>)&G5GmcEqi!3h@W)te02U5fNTYJ~xCnRB%QZZbxUtnB4B?J8Y}SGyiY*T!(z6#b=qGBaA1Zod06WEVDX1@NU>zp!!ivo1^>7nCwz@lD2&p|}L0}monR#SR*)&6SG6iFrhqfLQE7cI>=>MSv+#$zAVkhWXjM31*DpCVC>UJDa{)e4`bkp`H=$?uv9IkrXe(b#!XV7%~Pbioxx%~g2Jn0|6nVDaO-ikjlkyAa~TdFXMdW_8q_YS)(OlJ;F1S6WOw<n<jp>k-ypxV_cUI$qbe7|t)X97Q)cB%wRb1OZ7hru?Tcl!ZYxU|ETYKFp=E7-#3+EE!b9-Z;V+g8v9nAR#+fL2I^A%3;h?$1cM&NxGUa3uz0js(!|(0D;|G}s0)5E>N^$O3R5ZfW#+`H0?UZua6#Z90Tdyw+v?2h-B+94mrVAh<g)5#ra-=}*68R69FBX(I0ry(f27t(_I7<NG^bnh){_v$;-TGbLLvuWQ&&R?RpJKc2q%`*)!I@v=PO!B|gnbAGN>r#;RxU&h$vkEic+;NGx%hk1CN^Yf~XAU!T222!xWC4|+KHVPH~GK;#HMqn>jKoTD@CUAZd5ba1Lhm2QCE=39vdzUo}fKBxjM~Cb*<1eV?+gx*~#{q--K__b$0P``E>DuR=0kL9EO^AHtDZsvi5Z3)&6%JPI{&bg=E>&h!*&Y(22fG<*x;vM;R2IrGRGXzy4z!LJ2{Mh2D&s2VM@*#xQ=)0FVqPw!Ut9;IGmOa0OT+VXz`#c^_H6+M9cYUu8hdD0#Na$|sG*J&a0&4MrEq_oy7xY8;bSq)Uzw;{boo_))&Ms>JUXW~JtY=C&H`C^vLWQ{|J{14;U{m|*Ebvig$;nZJfx6&rLh$?JywX#P=CbEO9$8^>9{5h)fM=0hc=!kL4#*Gvf8{U;o?UGnE!7VX9dXEP<E`4xCte)5Vb5ht-+8{HR885F2XqO%p;JYHA30qBCG<}@mq~{#mD!|L*CL;G7JiA?QO<~sU%)NL8<jiOtH#@|ATG;75t6yxxf7_sk%&kS$38xthZR+mT;irN^njf{oWQ<Vd`0%{25f#g>|%sfCl#YpH<sFFds>_YWA9Ia*5J#mV6BzflyZ-pRB$3+WvTcee)J=Mi+SMkQ?vdoWb!npWJr>D)a%49ck^+k~tm66@Fe6_F^H7AtYTWp2s(q<zZFvo_!F9u=YKqzIVA^(j(jm3NpGe<^Aizpe?!2WMgfs3tkpJ+w}h`%~}BSdf!-U!aJubLF2vnRC|VL^M?UFB+veLU7O$iKKS)FKBa#%fXmnD{mfj1x24yS#3@%_6lwbon`p*mH8(;$78P+~QM2LK*MPdiT}fj`f|&q6U4*X<o&UZI2O^ax!N@-bf~&_pgFH0gWz!y8@Q0yk%(FS5=Bfvzg2#^%le*bv-4>Q6?fAhlM6TJ*08;q@fbS+tA`qhHMYLJ63fK}>iKr`$2?*~Qm%1o`+Wq3X75}d(LxC3Z^26$K+CWzwx}^{58gipXnPGDJ@-*kCt&`~qqnc>%Z=)wVt_|mC(Ris&H&{IBqDIVUL)EK++=v-n@44`%vsxqK2VD27FgPLgz`E{<#H5_~1?YeJTjZGL5}$YJPA84p2)VtT+ZXOPPEfFk5WrGS=8e4v69|OCN!;^vdV8+Jr<C<*V`xIO9<uq&G}fb{nM04c<P)*gkFYC>6nfA4SK9{paxQD&&Tw>7GS1gj$?gUuz9YCz^}oVYv~brE>XMa)m9TJ++MTaHNiTp$wfM#y)5c9>-Ls3?Gk7d*!?ed74kG2TkiX`c7>8!|_|0YxMj1gR^#w?*P)t4ab_zr=`0hWl)|Hc7lH*!gzE+6*G;7UhM;1d7A|U`XDGCw5G;u$fJoeLD@EO|E@C337_sJnvxfI>dw(1OJX%rB#Jurc8Dxil6bPCK+XylfXHW~IeXvA+fUJ5n8H}S0kgqH-5wr5MuM%*#T58*JN=M>=_Wa1JnO7^m&qj;2}N38Q_$vQJ-z?f~mEcIvxNdNo0c5^SNB7ur)XWO(wssN@EC}k_rQO#ypOhdq`$^>vWijg*xQnKuLz5o3|bKB6Ve(`&C0C}WaeZy<Dtw2eW8sx1e2>=gTk-}1LpSG%y<-%zTki3gN|2QImb|jfy;KvD$!v?TL-G~7!7e;IJqJzpSs0*Pi8mitZx>gCiHfI|QAppIvrYzymEA`1w+0wq=py^b_45aWB+ifMr3s&tHA3~PI_=_lCzU96y|F|>430Al)2vNUoiX1o$Vfrkd9dv!5j8G8NTZzdRw13e6No5ZXs6iN;BDi$jH6Xah(g{78>p4bUCC#h)%D!*ElZ(>{h}cJrt<!|I0Kn7$Qhdjon`ji&d6Ekx45j;_Ta|AFYgLvJ{^jkF`c^UxDS80|U05%=t<fgl%z#T#(vTY>b?n!J21%zwOA-=ETP!c=ORR#Wr-0qvZC6riKU0rbbpyFIq!GmGF{EV$j=*-0|4WZLAcqyKq~;c&|5AbYJ<JU!xu+qvB#Pjru>ZDTPx6_!UQq948S3T2Y>i!+W9KiE3=B16?jRP;D-Q;+N&KgBzeiqA;Q*fr-wF420~DTnv)$!@BX4YbR#<d#Y?%ArB>L{xSE0ltX5Lut0=&|bhEUezQdBV}ECD&8DdaHpIVjLwJ)ZElzZ0o~$uil^{Qfn_3=6hZjcthAW9&zoZKX*WT0@B!d7CPklsCy~Uusf83X5=qW5SOo!M%6J199<A5|$)#s0H4Q57=V1c^<r7Vuf=a;;qiMe{o1UqGZ=-_QmanXbFR0w^^E+t1KPQbU=Cg^X_~>|B8B!zJU=NFi*@9kWpi^Ff|Q53IW((=&(|lrX4D;;CU*<dOH5ePe3TR?)E>dF^GRK?vG1)VbsOA8{^_#SNNhlTxV2ta#Mg+w*mlEM;B~X|1*$LMP*i3%&O2-qz9-kA-k<lT49neL~)85!y{J)M?Js{93+TM__AlYk{<oFyQ#!AN6rgF&9wiV!fjL$8J-M6-F4baI$<$l$93%z>K+{mjW+CJ$~U?NN5nzXN_jdxuyDh76yMpIwYB<#F%&g^wune@a~)hm0?$PUaU5{A5vm0>;L_*=yptU;SJ;|G(&aNLy7e|!FwmJ$W<n|u=}K`V{Hd}10tKj}(S7Qq3Psw70*_^~lgVu!z@0T-PtWLc1RH|UqkpbXP<coBfyYEf4Xx42Cg9>7g1V4Wmt1Q+2U-ahIi<PBUx4ha(E0&@BS389kLX^qrI9f8O(MMGF^?!_lA$}rBAT8G;~X$UnHxt;qHh_{<|E7?p!S?naNS-Rf#WQ0w7P3?Ytf<ZoH$GnvrfwsD3%2Sm^H-5sJJ6Q0UMnK_-BG-y)G95k)GNOd1P4+#{;a);++W9XmZGakvb9%(4nd0AUABR8^&Y8#d<k))ntIIs;v>ERd@MEGCrrC_!=6oXTan-wJ)IB@3(<DP{Ui}5W0^`Y2wA%%Y(=Fh77)L**Y!kMA4jP{Pd0F`PZ)maN?gZ1kHND83zo?tl*0ID<A7mGww5`n*{5G2}CXjzUV@6-jF7LHNiI0dRhI}57inmN6-c;FzV^Y83QTdADFjS{xS^1o^+aD(&^Zm)@>@H5FhQv5OUgK*U=P3t)M)nBpwPrZLF-H&nxJrW<P}KK|WL6K+~G|`~KETcbkjfk8eCKDKve}*7fGjU6N@yxYrv1nfND$A+|iQg!eniNgabrM_cNHxdb8^N#7}MpLnv+ej<)CpmM==GKT8e>so3xB5{VM5E`FtkgQz|_`_^P=0zH=(LJ9otb^s;#1@8Cl#;Xsqwl#HI54(|%1M1aV|>rFs!!>XeSomqn5oGY#l^^1=^ZjLT?kwmz&jwoH<xA7t7r3QMJ1C~H$C?ccsAXt1`vYJo=UnIqcjCD9C#ilAn18m@6kXqP7JnhNVi?x@F&c?pvI-^bKz4p*?FiL<`e&gi%!Qe!))DR7voe?B=e@$7WS+f?N9MfjX?;#Y6=pRotU?q3g_|+nMx}ZuPQT`rDW7V=2*){XiZTRaT02)mKZV3rG+{%8bG*qF_N2=_}ejR!y@*hJKtEq^l6Htl;R)CP(~DjD~4W@j1;Gt#fw5uS&-MSvpe&XPsmyIAL{u73{rs;={%`0UnCx{Jpg3WslUs?z;vepic+LM?H1v7KE+46YBcWtf8aAN)a{)K&o|+~3c&s1ia~0?lRKUKJF>&yGO9C_*O7;MhB^R<Y9{UWQ|C+Wl$mgk8-Zbz8o=>>H#^uAg%m2u;wcP18(QF$nom8jmNe}P%wZdgBaL4k06iam>IP04#42SHDv9ZAE-bg{%q%Bc35NM#4haoGk#c?kBJ|B!<QTup0MYLEW0PVHzRR#Wur{KAx5i21L4iRR+<F(qd};lco%*>9+d@@yryw!k^dz-Dwc7P)=CIuSz=@*`(<856DtZuLva<U`a<4WDVc%>P0&C|$zYuiJ;o#{)s1={DdLr9dezI4WW67F4h|F?6+@XLa=1$@?lN#k{qd~5M*#;qJX2dg@E}elc%~Qy}$C>SS2V}la5T7$8s(pWVM;^0exnE8MJvqRNh0jqVIe=kZmsC4k?vju#)Efipk2yd&Agd-hK_mnq1R#U}IS_wc{g>Q#{e3&S&EDwaI*z<a7m2mC)`(z6rlh2#%x#xQLiVD_0Dy~yiU$M}1jYj$$%BX5T^<Pg#ehWy4YAw&?0A#P1SRV_$@9cu00;yRoLfpuZ{s;)&TID5yfnyXcMdMip(VU_?k`DSO*5V|9^hEloRhc|jlc5N>#0MMNF~_ZQX-w`<ksTl!(>a1BYhGb)*h`C9<CPKW#znjuq$41lG(U4ooXW;qrTiK;;Gj15=W%_eOJl11swPOH6_xsxQLd7C76+cYUwgE^eJyqhmxAu`i*UCB@mY0ef&?Kb~fviGfn!+&xy72C@>gY*euq^V_UTI-d4v{ed70t(6M<2vltBL(U8%qyJ`GvnE1Z`TJPu!?VGZ)C^7l+u$Siq7!Wh7V~hV7jEGf;i|V+W=Yy@o(($kjkYr&Nd?ua{Ab6M8xiYZeFj&uqQX3i)L_8H06v-}+LxJI(%cXfP6BFzT17dh=BLgxJ0-}hxJe|5{>8cG1kQI?oHBJI|$Do0=AUm;mS#e>;;QMqJvv2#6FaY$xDpXRg%d;?hVaajFXud(j&=u(+QotpsIiX6mSR{xbggp&3sCYJZAFofN#PxY;m+d;ZOwi_*^c|<TT}ylmBNFrWM8dPAVPr%RA{gYs!($;y!02Ou2M>=0hy)C-mun|(ySj=<4K^6vgNJ1<UlZNKQq4s~6CdqhW*ZK?^1^#%A1>IY#Yn3SuX)3}MT_}0sxax=QnfhN){zO7s)%~BA)7B+GInjHP~Eybb*dhf2eXLEBpT0V6)(dI28`7;9deOLR9$Rq{7|&LGyTkUxR4#NLqu~TfeV<jgJB1|4rXCtVUZ$EHJn^s<=d%D`fJshsJxkv#{VuPVE2HAhUdA^Aff>U4G2I)Qo4}nVAdvt$*4F!aD<5TnrZYTHbPv30YO+S<p#sStZ|kHs$=O;8l1>^IO(D}kI3>s=VGCAL7~lr$Ft#)G@hqJhXS4n%rJzwutY$Eiii*(l7|cA)w4k1!E=#3GH6J^e3goX2r$$E4<H*G345R9z=R5Ov@|e*Vey1`Iyx*Z<wneA;oZu2K1A%}1H<y+qIn^zH-N_k7#A43HdKmi3=o3zdJlckPupGn^zs++7OMNQ=Ua)(*FVo4ajnDt>&2yie42i{{;PG(`Eb*p-B&7R;-z}?(q{ZS{7(0U`MB(PYnT6Ge?E7{wQHD*ovO?4>e%^9`&TDwVy{Ex=hc|$j@O^=zmD15eC?@=^_RN#X<{CtBj@4jU%bnR?~94}mv?#T+MK#lJ^hdo58e9}nHASI=kcyx$?v(c9Ss+HqVHbn_dly+b}}aS=_TvGvL`mOC*IwmpE@FAGWuHXO<fujY>>bLK?D?`=$gFxF2WLnTy51`-N^SufC%RAiO)}M*ml;`kU4efqPouvOjV0L8GI4DwC#3MZD<aaJ8Fa4fJ}qt9u5$P!g=6<2G_4{Z0k}lH<YfocA{szy!N!7>P<WrdpIDE1@mDMSv^bTSRy_yFu!gBCDO9HW)E$TotNc~Gc7DK&oZfBre<kajv=}FIx-C^7({>^0FeNxKmY|YsldQ6H1C5!^(sI_lA0>M5RQtdSUF87DOkZ|?8Dr2MhI0oP`u(wNlt5Q98Zry10PVj-91akJVlDbIdcYf5vRF`Jh&{j9^A(+BJL^<LxqC^o(9iDVaZFJ*%wmv3NP<o>`_G`QD{XDeN!Bv`->K5B`FN`J}*f|3OPk7yWgN<bxthB$HECnMEkctKPj@29-|4Aet#6mCAJGq&A-W2OrA~K2E*#~oY`>jf)kdj_E4p*L_}M)UA+_+o(UlfF!+>6_$QGb%9hzUIsW6XZd6G(-%^DnI=7`Grczy9pO#%1O;&k-(Mr$cn{YBlz@OU~GBw&oRg7{qN|d4!jMR8mSTc;J6j3G_Y%&r_sEpwhYJwmKB&V;E^>H8-f{>EXzN%H!YuG``T_`cpU?|_IlWcQ^6{BHkTd_(=vJYsrIf7Utf5}dqve4#)Lxh0*p^YR^L|M%K_?2%-FX*F$Bus&rp--*!s_eT)|K1Q3Wu&Wg@-&-^CSt#G*)d(O;Z6HQz4-ptRdY>^zKhKT>$#K9_~$sLyE1aGUzo*~-k$S+i0tYb5XSMR%+mYhJ3B-lA1oLt(bmy(E}nZfCM*=+Ombd!k(3INu0PRzUFC1@UPSc=k_Zqg6bcdu13;hvQ798AOqf8aAc0U}0tCo}2L(KkP;fy25C}xE0O5gT0wjP02~h+}0MG;|00s~qP!K?X2oNSfAP5#JKoYP3p~3_x0SWY=fC&dsBoLqpL;!?R!78vI0)z+?BuIz|kU$2YC<zh>01O}q1PTxcLa7kpf&MD(R{rgd%xV@j)m~*Ti<1?<?Q(@%pL3tVIJe7oJ#)Tw-DZ_Yi#hc=de@)>*+zao=!5R8zT30J>u$I7)|i_Q{REMnv*aXs*EOD}y_l)o5-xi1@Yr(6@0kbdi(msixvKN-$Z_@eGRAQ3ka-D=h@<#;C|zw<N+t_7!{^w7q@)`ZKUyOvc5jH%+4-GoT0y!PQKG)cx0uVbyzcZg-10`$TfL?MwZd)+bwr6?FXD4e|Bl~J^U-(_5y`P++WP?=m&(AbMdk#DbpQwE8i*M?#*0xYyxdsGws)#+DdnmrB76F?#<5RM)?a5bHYIfM(NGaVQYw?Xq-WuG1J@>}Qnvk8tuj?BdrY<L+i@$IkI0D-B|^PUg&{)?!$w62?mE#35D0)w8YNHpbq*Wum5NFNd0QqLvpT+d*>;=3z<5Upy>ZczwWGy2RqXp_yB*!1quz9CRgWVnE;h-l7DWUtT&kUu$Bs4fI%CXp5FjF+RkP-M$H}Iq>X;oe!|z6wg8-sT50b0y2~{F!+0o3vSU{ZhHND}*ny++!Lucv2EH?KUG8hM=*l;k3CH|D-5k{NiV2KQF3)=a*Z>w3i_bBEs$lJ<0POd;HaS7`$LvDDN#>|~4@pLtf7&~ouLCezm_%rt$+r1$@<xECe{}PQ(a*Puo20$nfga8KicF*lBc5V|foKNbzFqqrM(beB@(H}ac>)rl=85Pr48>=4gs#Tg8;j==x&J5kcl^2V7iCh|1Nd;G8u1(y0i-rW|7DnFW>>be&(Re%_9^Hf+i!H`iAd4{<OB0ezCX7l?qL50G^En@SJN8%y9!&&0U)SUH+$WMY<fV8z?1vFcFkK}|IIEg-G*UYo5l?;b!dBPNBx+JI>HdR;bK%frm`Ze#kCsk%lN63~ktr>Q2nP;!Nx#tjCH05}ZPL5_Sg$cZ7bZH{4sAuV!#N!;j1o!2`PiH<grCW9+#$ZGe3lIdF9%Q4X)=P5nqAkRM6#t6&f#!eP)tNPbT5*Gb4JI-BZSG!0e$&-nk!xAvU?mkOH-eO`O3q^sUM972C$EjIr1p`chxc;7pC854o$>0D;1X_e_m$#zjMy2rqt|w?A^qNygl!GUg`_a!Mug&$=qb#p6y!WSC}e!gpxIrJ=!7PXCyXF+PlN{v=e8k)>)@8?@yx3wTFXrsrnvz&Bd1Ep<TMMzvNw1=fW=1Bt286n`<1E;b7};o|my2a%*GWMpr(n+a9Jx4^*m2kCP%!132MOd|1pwqQf5vDkNQ%yE$>87p{JET~~gK+l_{Uk}=U8Yvoqz?E2`7DY=t*2eX%qi;0om^TEQG9Pw&3TTGjL-`<jR=HcP&UgHsIN7Z6>eAVj}^Yt?9p7B(6M#RpV%g_Fc5ECzCPCJQyq7>zq7JM97hIVyNzgJc;8`Yz#*KJJA)J>;S6P>YKc9N-!3Gvj6^XqKSHMs?28tOf}&)X8NTnycM*SXTWUhAX_)5n*O4dmWFTs~|wH>+0euPL?FGnm^xb?(%)3(`q%r|UYN7P9goZ@Wj4PPiY#4<qfh{^EWgUi9bLrLnOWzng1EGOke(F=<3w9U=pMrs?+ancx$8KZSXB5^v~-$}wZW^jdRSPkV89wNo3^*a%Ck%89^eJR%+#)}cPmzm{}*?y>JeZ%0M<+iTQ2)L!i4J6wkYv;&M?=4MmpOH|d{+`VNtPZ(>hQlv`_y9l9JRK<zgM!UJd5ugJL(|qWV479BYd;*f6AU8C~!u6;nkwh6fU8zta61m*dJQGg?)+TYmTvA?w*43i*ty=7Ab=U5$qc+aUSDq9Ri^|ol3+Gc}-R`rEsez|~1`-!0^)e&u<ipFx#lv$<vcJ2jOZ^d2#gNy(Y&1$u2@TAJYe0&Gi=*f&sme)=>+8<Je4dWSOBs|!a|)SVjtC&dMAO0HeE48Kd}L6HPu@nJ3yTa9=0o%0(Rio`OoQ>TCStKVY<W#w(#f4px@Fb0ogXSi4;>#_PbcZTTEOC^YwDfhE!>>!JGe9#Xd{Y4zn~0j*Vl6_669R2uFxgd_-T2;hfw40GLT3x!0>o=Zy){8UX>!Qv&~9kvtrjq+Xd-je0NgkGeOg_c02519I7#*p^+}a;5DA#m#VnWku0>iexLigxC|TPMw3QFg3&My=V?GCWL<`tK`yBxd1WyE7ZX8V(F{wc60dnoZ$*1ZkCg(X7jgiD&5)>QjOlPO1>GyD@H0i$^HC9@*dTd(zad&mH(y5Yv|R~9#1ypwVn~VlbH_<-p}RWrwcc8<Zb2p}?v^`!v_5go)#3Hrg#9g<anh83epYyq$46gx?sK;}&s24qcV@V^Qu-&<W=&>PS4@{?rDyNAjON$46grrk*%{%|@XL10+FnDmj|0<HpB)-nN*qk%!6zMPm|dh-jpg5X%}0Zw%ns!Huy_5EUi<oIhr%J3m-0F^*{A6s*N#(Sj7Y9`_O9m5$(^5v5!m_p%9(Uua;X;}Pyr7h6|OD4LX!VAR;Qchn+{zI4H8J=t-ZW3o{osMpN|GO);=-fd17lH9<Iex>ova(jBB%c8=MVMl#|Jw<#%5z>#K9;TbN_E&$HyBZgyi>us4T#8+Jn<p~R9AD)RAaYX>ZpbsXUu3RKWgfTE#*1q}rtXef~JY$zrBG#B-Z+0_!yQHepoZ8?)JnT_CUP;p5a4p=zNr#Znq!!_ZPFlFNZ9Q{&Mm-Di<b(c<%*?|j_*gTFac9PSylXnY>pjPIZirF3U{P-%8b*kMW8@8tOka2oU*=D^@T?_MPNqmhZU1U|3j)#kB$kz`9i=4saHK+K@EX|LE%IoTxfF+Vflr`8$PTZh^7bOgD8%($in(-SOJ$cu1_7q3IM<fYU2#_EF0*N3&!h{4K6hOH!z=H~r0Ru=N5CJF{FsVQRngD@7l3NT|V?wl0nKT;v1)(sggmkLKH7o!K1OU@O02mgNNyGtpG#*kUHO&vyfeDw3kK>~_EgEcq6mmuyV-z3|0000000M{I8!AZ>Ak;FoKJmmMMk3&)#M7s58tx%o<-0w5#Dv_NgR0GpiCLeBkA`h4uw2Bx*b5wk)*l1lpV`Nv<0>qG!j8Ak2+GuAflJt7qgYThANKV+EEcGFJ+82xZR*MU*MB&(I95j9cHgrstSF_j<*h&CkJVeo`lRG|3VNKwJ<;(#FC1P0KsH^2m!AIflzjD2+-YT$Opva$LX;(XB>z~RK$kTca8tbocGLSFuj;T{)iEz^EqyPl<@L~a6FsG_<tD@+EgNqd{CjU#3w+zHj)gjepyW7ZMcU*s`zA-SoAK26N;k5|qE$K78BwIU%Nqu|QMwL{4R`QO$wX&WZVcGG*Io?A8*Tg{Y+KykV89Zisa+E+don^0{qdT#)G9bn7uG=XURGqq&~a{RJKk|+%3`3$Px`Bw+(1_Mxa!zdfc$8V+1$icdqc8}8=Y4=={Hv1z~+uvdy&or0I>^E?e&ibZTJ8?p3H6%jOT_nOXP(Yas-1~@Vb^HW%k-w9vPu$!?|8KcqQ{9HR*~kCuG0lhG{f>uE%m#Uge7BdcGmHlPlV)-ky8QTc77F0xnrO2X*|g0e8?1V*<cYyzVA)9rRix%uj`k0PWy@yxj^AOvE%;u&MN{B21UGqNjPxau*seFz>*^86*1TeH>!ed)NwjBjA2t)P@9pbL(_{1p`%>%*cdtKjgU~oRmAVuy7n!l%WuK4DshbWG0VyHOiJwW;x}OxNyM6;01?ZG|rz}d%52%nRTz1mp|l4_O2}4`eX~v+X(Im57C|X0bgjl4F*NtViZ6~%LDodv#N*V%(C3pRuf|{H|;a4L@jD4e5okQ9{e7w1Q*bq`l3OTbI+Oj)vVlV%QQDhas^3>NN{rXU}ZlZ+l%Q5;3l=hbT%FB0KBn>bwr=cY7<w2o50Q>(9jb$-j^?UcpMp)&0)b7LfvXn*$&&#r*A7X5H#KCc{XlWQ1|dm4ZuWcBzGx9UNn#(bbX9_?2A)?OhEdPP@OtA9z>EUm_m+eIPrNVrUo$my-U(XwhJG2oP*DJ9y#bLJfxfnLOF2gZLvx)coNJc>T_}>4R8R8j`X^;Jb7)7i@qQODI4LCHNA!iMAc*^`VqMmN5{Z|tQVN6rk6JfJ|H(2f$e<x#b$Hsv6mB)XZX^Es9kyhhP+UB;OXN}7#>G;@zQDh=9$J9%mWS^kad_v;Dxp0oqOwSqQ&$E_SN(ngz!~>PPoTNoNs9E>dHy4>~at|xTDN$lPyd5*u+sOSqBa$4p)=wN=~`8b@K#IlpjsSaY3U1141SHp+r&gKYOzwP(x}2biDjwoFYCJwv~V|-(9t58%@cUX08iq2}LSizxYf)w^sg~QMoG>Cb^Su`UD{t8U;kCq&2S0PMBZGVzAQEk5bvjr`PC)0fDh0k!$+^32_@=w6+{RQ{aBl!k!o+Hy;MU=^8a)!2-aMA{J6U?ij&^A&&$F2w!O5J9t1IhWLfnOQ3_0LjU;m-_9b>aj>2g{Hji)yPKMcODQ@f=jyc45o6^O1%DB+ps27&pIIGPcC|7qfh^JuZR`JKeiQswz{gtoSNq0<Yqm*oQ+@~S#-754?!1x{ZBuMLy>R?TM6zmg{~BTNO&1;7N5(m!@kZzx!%$;c@)P^IhebnawL@nxompWm3EQU7rvm0Bh)sp<J9n*)W}OH#U)+~kv*te15yKYUm0$G^hHL1{wNxusF8%2(id^tEbu0m>JM{{FTRYMIgbynMzD^zKgyAZo4#YG|hQpHHR%E@zy&&L~<}&DUcz4gdp`ds`5T-13W@{dn6ph}{A+cSV85@xQ5TDl=P5U7<totB1QXEODo(;snRk~I`&S|Aya}q{-CahS-0daYkK%96%`3Aj{9nU}$FCwNh$h8UK71${uz5c;45ncu4e6iGcMw+foputdPx}@k3S=Zwi4hi;b0p&jCoW@<Rk>-^sR&8d$8Pmx9a6FV?2Bx}(-SzP7$Hi=;ui&bu9CQ7yAHXj-*bG9HH!>MOCk7!bl1DnE)moW?0Fo#{z%Zv}B60`@@#iagt!$_QX4)lEKtRwje<4L&FAw3PL5P*pc<WxSEbA*2euet1th}|NG*jjHdzEbM$d13s%+?j$xTE91*26o`1Je$!Em~+dLIO$$oKJ+IrBrpH=AF=I^r5cAwpbh%QU+~`Ai0raLcG8ZtOyMhwg!0_FzSv%U`*qL9(f8lYc@stgJ$riLUx)K&(%MBHyF?qdG}h=kwGQq`o^nzeiu}&VAnqh6R=;8%J}PsxkAL5to2=|t7HEc*=Kb}Bc0W1(xni)hCe~p(EL~}cJONxJzivVBi8{a5|ESgf|eqxj5jloN}9y1E89dz3vGPh+d$VsB+}TU7^%?rIj&tfAoEpT+QwFHZk}da&n<UPT;N*i+xEv;<VAghS&u_liJop^kbhJ_e7Lmp2Z=IRUD?&ft+>N-bsscYUThjo5xDz2IuLP3V|~v0M|{q1^WrGveE#Cxqp>I}tONXS6J%d9TQY>f=Do_Fb#HOyp5|S6m0{Lh@hvH!XIX?{jCmwZS0I0J$xF;w@y>e}=XzlS#3HOxt8<n^OYT%Oxtx~%82R|#1o*@)7pa9fUrAq-51qMk64G4K0mm&Hy3Z%w#Fk*YoeNb$T{$%An(_wY5`A}tVZs}gNRbi%0p;xdlhZg=ha;(exKOhnEKQ7#*l__%ZuWEq9qWKXW>sU{RYldk7m1E+g5r1i?D4;NURE=S?w)-`lS29>7K?eH<40zH-$ch>iRm;5ru>8Y{T#!{3lCvMcM!_IWK5pLEzz<kbWwd?<1v6L*W%f=9=fQzJlhENAaCsKY{3?%Q#O>ZgAbYfKOB)2+s3Apc7Rnk#}VYJ(*lTBbyUj@KpKKaxYYslU`4BZ%I_2M$@q9s#{G|X3(19>bW{E`IIV4ddInja{>}Epa_FbzayJO{&^nb{qWJjG!|&sb&sjj~PZ>H@F>flUJ8}s>f;7_Jz}l>H?~{KABgH5PQQ(ur+XYq@yWzNqM#HQv7(h7mR4f;@!|xtYh4!$ZvVVuw_agxBwaO@a4Y%;^sPdlB$-@CSL7ldGMvqsXW;Opjx{+~*1kYEkAP5Y0x7p#)FBwfEs4nl<S3hE<!RKA<YYjXn{o?mHD`E=+56beo!EW?AUg4j0DT%U6@miV7OH)W~3nnBM6#l6qn($dA+=`>;mU2={V%3)(4L+TYU<#0uY<dVcSO#_EDmlRG_H?`xtH|96r4Zn9?j!3--+!J?XuhWyl<}e$tT`NDQ(+2Bq<gF|BJlh(OGEM!lIa>COuPF9=K%&U2!Lmt<n_BkpVl1>aBnnBREU19i%WKZifRB9-=4trb9;q}&iC2@a53`c5*T2oHrp9T&MEV^`d}9+v>jpl)uAHyVq@CnDo7iBE-HLMiStt^D`$;KQ9r*b8j2=;{TV6wak9miTvXgj?))%x{7CtHe`^G(|4>VyA+FAQ7X{+eD+8IEu#)yQKC{(Rd(0gKV`JJ_MB6#wVUI5CTc=IF*dINLRhPIx;ns-9OZOnI*}o2)NulxZAfx$~6kDobV|-7?YV;I(r*<)ls`ZYTSF8UQPO4<~hk^8v7LD{Fy!I<WBebDqfiT%zIx^P6@bG-z${}F>;2>fzqV=Hl*ZTLodATG255B0h0@g;TB}gd=6zncdDd1<m3<2gMr3L55D5@S}V{5d__qfO+R|UL6^^B5)PA|ytWmze7Y9^zlwdKhTb$(HGQlIhv63899Ny!8RNqi|c=W4U_1;uyMP};#km%JPRFi-`e=T1_o5<5$l+VF>%4Pr2I68Be54klbMCKq}Y#en&@b}erq{sM3b?9AnR5(S-$`%L?SrB#}eGZCVfYA6~?cg>lZ7<{kkA{cZ4s))rYh@0gL^?UYALXuyqtslrGrL`Re)fzk-OrY{#ssMA}MfPc>Fcg8C;UY&)E3F!HH%4A(MS-mU!__5eU)jL59iG({t1QQw#$`&00O#xC+Nz^$92zdfS(QD}$TsgsM;rY+8v0~K6V@CaQyLF{>2NWIStJ<E70$<krmD;W=3HY7jl@?hn$#1mkU@8jL__;z#&Z7K{*S`;jG|mE-i(A-<y;^|Fv6QSYPH}`IM$*c3_V-ASC!HjuP+9Z#bwW-sGjL$@e`_Yiz+0eoltjHlPU{fZn7sCbk|+NakRok$n+JdH+()9nLtEtmNJO#z*Y!g7}^Z5J`wOha|h79xgSkU)VKVBBi3=iM$l0!+T$LyAa=b;>uu_B;O`WI-k+B$5Us3^oB?k&z;=_p918n2q5H>9rF>OM=uRH<OkL2uAO1as?Q~JNl4?TBjUU+=?DDK{3%jtf>}&rz&63$aaW9ibKS+KZ#d?0hit7cmKezTn<lS(8h)2XuPRd6Am*)QiajBxMdYD%66ituJf`B!jqv-tRZaXwzJ~V$WNpCYKlw4}v18ZrqT_z_4_vX2>N>Kpsif!X>1opb$4=%Sj^vPgUuJ4z=hSeanfuuzw4-%~kGMG6IE(%nF%ZuqTDZt$a*#tXGK;xt}ftH`Sx=t{UNzSjN>51G=EpdCuBs@hX61d-h_C5pA%~;>O*<XC`B-!G2)tJ@aUMVvrU<p{7gT5uC<Z~=?e0($LgJ%evhJ#q1`M=^6OPTT=+NkKg9;$(P+@<_AKK(R>qV}S@hPyIO*L^FW-p<2|xAZ4SK>~3sQKQ<+b%4|h!`XaY05-tQkIL>SVqyaEQb=DxL!kf~7{?3wdV0{qbZNP5stI2IWmhGqAg#a_`Z6$e(1@tfP}7Js+j>Yc3YC&brU5liPFHQ_Kcp|3zZ6?ayOC1`;|c_oQ#{a4Y=hyHc<c*Ehro4iE^{`pT;Gi<2Ak;AR4{0N(i*K7W5f6<*?<yiW0hV3d?IPdETMsEb4Z=gXAlVs_4x_GxzIxRl(Mfoia97;5SD(_2Ec_+szDn@D2uBZD%M8+wDKGdR4?}8L1+}%0x^yTZ-b3WJ=sp$-^+E7g?8`I{iIRxMr(8psu4*P^5UGl;8lLdbWN*D3SSZ>+tOUwn(}k(+>?R}vD+-n%Dba>WIL#SKSY+7o?B7Ol4<(N%|~d*sq8Q-JV-;a6>n>J7(z!kU3aGA?v@7f<=(S(wGleeu_^4pf-ASuJX%<XiXoBF6xJU_xKK-`o*nsJiuk3ZFha^}*9cT-=hyM-ZWjf_O>2Q7!s%!Y7_mtkD-}TAt{sX7Tjhg0Kl1<vLd|4s&0GPqC)SppV{rAVjw_qN2<M{GPaJ4b2Aq@tbFM$w4lP^&bD6t)1#I6Orxwz60Q#1P&?181V#d$1_{a*i)VQ^V6At!}q1g0wet6o*zj()g6`#|}ilxDG+JX$C6gfjpIeEM<%lF|exOpExZa|cgCH8%xOG(Q|L)nnTm<LTv$OQsa-!RG3(!L}qJ`e>m-J`G7c%%!@iO+w$pGz8g*8r6jCtReFuYtaORyCi$jD;M6CZHGG<et_AQgQS6QGio7uwDy*xegb@LGmm2!Hi6L1vfUDSq<=DsY_Nf&`;<O<(JD4Jn<5b#UjfE&Sf#|?pds38xD$w{vAjBs|D2}_;#fPHjD_-GsT>Q*aRPP{Nf_HRq!8VIZC3ffbmp4PF>y5@6djBm^z;5M^wuu4K+iB$g>FcKT&}hnRELGKrZ<*Npj7~Q&ON*Q~;po1xJf!Pn&A{){QWMU+@GZ{U+s@52E~Cc}{f_U9=;^7VXcB;mSAbqc<|a;d{&_sbc{{A57+lTSPtqln;g=vJH_+AqG)RFMxOEn6~NYtZMwVucB8O(Y;OmuD<29CxGK1Ti6^}xIo(l2T?gqZ<*`790Lefd@TkC<B6`$oly>k0Jo7tEB;Y!W`-OHxP6^>;d~5MCN=NnJZrN^)nrHdBV`lQZNxaf$Y#oZ553`6Eg$%@><#fM<7DjF_6i@4lgnt2&|Q8#X*d2p)jZqUiTw$r53Z1R^+5n)n<65k=o)2-ejB*?3sBv>g<1(e_cvM}Ps^ptyF9m<yMR26Z14s2mTMD7_>&zE4tvg>sfXZpP?MIcrL%8X8e`r^u^ZE|TnypF1ewnIDuP!HIe1kd3X+({HNL>D9z~fV%*3ma19K!uJy+}`M~09G5fURO=&6TLMs!1{Eb{TCn`G+@HwfThAl3{KV0NJ_;<2kYl3qldZH=~8$<JKS)(Q{&6+%!Kuiuu2$0#?j`j=FZ-O(nz#P>Ei5rU*j;d9?zVBX443b$&5fmZhnbAVkiqhr50^YZYrWFiVN_!~t>xQe=#_6{)nsPogb3Flxl2?~O!G^pdy-6$w9Nn0C@q;8K;9z5q}hUzOkRnu`h;ddHF;lb;!0g@W{)7<P<b0x0!L0-@-Y(FnDPtaTg_H3b$0_isj?+Yt*61iGTZLqtz^mUB9H#DVK$`Eb&TE|O&-?luuXkwq28ek?9jf~wBW`^Y0FKETuLRbLn+R=xM0Q*TBqUt+K?4H2_8-bz4&d?iOAXH#Z=KJm^#w!#V9}3>Slp_$o(l0R48jrUJD&R}owxP+)lol^D?|TAJL%2+?nUNKxossx>a^vH)D?-~RGu`N+3VKkzD|;3_2yZW!x{}|))8wsf*rb0spDA?CiWWJYvniOas2#L#SM_sli*H0b6Yt`fnw%&@p^b$0hg)r#C!r&}6gCQ<0=ALX*jtnE#C1Uw<H^A1)1P>Ap|-Ni3cpo6P&*OtTobc~z*%CJu&h8SBVaHfoQ10rFG!n~^~t5<h1F$d9WZA<HPu@czs7El(4-swY+ZoaVGb1l;sWUF5+Po7t{N$jdm4%b;riTWP_}u+1YB;kt0)>0xoC@c8CXJxS)089X3aDkhX`$&24f^w;1vrvzjT(BfXKVNQU<)HbC84t>!M9BFeb|))8_|p%0?S}NUq6eH4}j1Oct%Hay5Tuno<a)x(j0TW8=t4=jK3LmZmOpQ#8ZV2RK>#aEb;l%Jn5obn2#BQf}aCae7(HIttD=w!K!+3lcdj!1pT(0l0;_hfpW~8WIoyflU~u2j-kX?gW@yt!x8+KPWxbT4Oa4L0l6Zo1GfE^LWAYlhH3wKICPriwwV)QDvk}*Or9KfY!jUPk7VpM|wz&l3?f}p@BS-d_RPw`jB-r0yMOiQUU~3B&7wrXkg|1uX$C6*p8~0>AyjN>JwNfa7_9S)a!DC=1-p*?GF$jq4?8g?@iNyinKR!3-UyO)idM=f36cv`Yf%0D2cYup_<%kh~iMSWdK{+FoQC|jEJd-wG?vT<q}jfvr32->jA%A#}U5{gg`C-{{jarJwz9ejl3vl*lMZ4poNb5!_+D>z+fzR4e*pGQ>JiUibt&=GpzaT4Yl<~?oEg!v00{!T0CB7V`KN4&P++yI@q@wMtoJYmLgzMFUFq$93U(T>1&=3a@~(Mx)w6#wQ1Gr1m}UUYi{>omt9Rjn^i8XSvIs(_3P-PKo#{qe@(mT=!mOW-%a*<2<boSpkG`<QKZ=nM}<KdeN+`*A}6^KKoJzEXK^Z;hxP~&jrUcyC9kgV5In$hiiOz3aGiDO@ULzv0_H;#th@er0R-YsLfBG6rUSllK&(FnS^5#;*HPB1r$3URB%CIPOh4vp1kl4g&YPB|;2>CRsf=&)D*xg0*ZjOjxS;RY{t%%(J)A<eF2F`Rd4=vi0Qq>5hYC<_4(?h?K`TA|>Nbv1YQ&}0=muMsl5!>xAJ1i<^MfVF7@T1IjRpIR{UCG0aHKQq8XtW8eu{Ve9syZyV~fF~3wUc<Nu)B+D;(AE>g&;XL3+CrTCws4joPGAJe^u+D(Ssu%j5RJORG1GmyDVV@{1M#Rf%hb6Sy<U-|a;9Be_JOLwW%#$t!HQbhwpc;ICWzz{#|mFaycN=Y-MnRg3kcOP5CxI4#rz3*Y(;$HD*lL<M$7wW)>sFZp1ww|TcZHrQn5>8wJNhB$<^JN%((1l|5PP^@cksy_sRF}+02G{mU6BcegNN!citol;E@Is@8l+E)FJ>O=ib_-g6Bz6e!ACKXb-?(4MiqC?#pHBJ-8|LR!$T&HJnRxj+Jf_Q7<&Wl7}zoQk54GCqu?4L3J1^^7^tULnNHUm9v35KAJiyicjTgJV4!9LteoL6PYE8;G~<TaV6Qsd7VYxX_k;lr?=;Ybx|o>L(d_GKvb&=m-r)yYScSZ}K&hkBF5Eb}0^d_!JDb#d%rxNU&=pR~`*!`TC@asXfFBWmt3AH=;pH+KWnfyNP4afFe&pQ3$oR}A%qazw^_rKf1B-Ay|$Y*^rfeKvjpSm;|Stk%O1OS#no%ao{u&O>$s>-LMNz{m2=?|@}>E|=^0LRxqL7@7S#3ShlweRd?Ga67?2N^{Pp{O({Ok8!0pSwx}zFC0hu;6`pMJ4&8k#)B>?P0QSRFbMr}Lh9F|jO<6%=g^X(RMFZYBviu;vq8TrI_xK<QF2hzsmZJ{T+3mnPCSPl8%9zkX2A)aL5k}rE5;mqj8{+*mBo!hn-*FK`d=wM%ha~Vtt7gaENGx_C8HCq0@|qp<@9sDFWKmfuNo_~cz1I`&p^;XIYQHh-u$z2Xc9h>J>+;owq&S_nGlr+1rQu!;*8D6c1}_O4+n|8^rY*28ACc}mVHnW`ul*Pkf}=PUNJAscqZX6EvB|(z4*giAWaQ5AYtFi?GfPn(rte%k97vIaOBYqG(N?PiR|6Z?}R;a&sy{y8vu&+#PYG~57x(i(oB&i$>dz>8DL@zR!;DMxl*^Ws8(ne%P`g!DMQy98*r)vFSusf%Lld*js(1S+3LtY6EX>R|86~g@~(G=jqOoDzYE6tiI;ved0^V!!Z9ru`;QKp)Q~7g^PpKxqa#}rGbPEC7t8?t`5KTP^0VOop`4q|v)qhI7ozz~H=H7Y$u~C_CEqq#MNG-Q<{cMH5;EB5H3V#eN)u2oKUSb4j2enC@!!~H>823QBqQ@?2L)2F5IHCtK3e5M&Zx_@e&Bw|w9U2=7%8c)YLPqIL%ZfQUi^Q8w~0#7=vI;v*IcR$e@OLN%ihpr1O~y|iE<WTUJgxQ9_f&?<&CML@jm4M2+;-WbU%47#^>0ssY_DsVS?FK@Am6nJ&&YSpg<ay3M}R!Pr4JHo~t)HS;Pd=a@Bo36B$}=W?)Ckx#`C@;S77M<U7GOZt)JD@6{F&8w#Y&JbD_4=`l<NKt^#&6X=+^W&f=HMU<<E1%>|GMLZ1kWC-++n%Fosg5~eV--JeEbYIC(>S1DFRh<|P;-U)@V?Ca^B_S*!4+!S~&m>kE_04}_jsy%*0$RUe>`rA%Bh{vtlHybx6wX`S?7*Q6CXcQnUrzTlVtZAkrrs2vN@jBN@ECeo_QBqkD@j=@wl%mTRz;eV<%gHr&E&##1q_f{4ho$_-aOP(hU}~+7^1R&#65Cb;~r8y;qY^y<+Ee}Fe*b+ifB6C_G+S#WHl$YR;VEdyddX-;(vi(`8Jh;{r8T)=r-W2q!RsejR{~ywyDg>7QEODD$rG#Jq+o=L4vMMDB^<}(GatiSovvsZyZW@O>9<MfJrqAXj~&>Uca*7Zu6J?i$p5uzV0lAMHpHFxlz<nw~QKmKZPGd5Z>SO!1x@W4kmc>(zh<GDb#7A(6~hG7Y?JGZN&a8u*nWl7{GC4En|u7&V53<nl!p|w*(TEt@%8GqY~(5a<x96gcW0wwPGtjSZ<gN|M1x1qU6?G0)Agyh}0$Ie?H-tzZu~bxD<_!^5195PSjCmd>5+-f&_I&2f|%~f?(g#SW@P>c@&|TCPXP<Q_O<^iWXtAX|EYN<%-w`!ib#*rD(Dv&Mev;(t!0*HZoY3lccgvxkzVcNVrdn8y@6|313)hFN|XY)$zdiV^<`Q<_8BaVM+XNUH8_L%$3i*lOe$_g@Fnn<@;bY=5U@RA8OvuQZXZaw{|YHpo_3ko$Eh+*iWFk<9(|9PR#u>(auXdI8RL!S`L}L0>B2%VpkrBtWH^F?}oW2?p(xi(s%_5tpo%#a6`^%Qi~Ex;=_yWMItzeKGT^*A4!A}yr5%O5!ETbxl5+v5z`i03`wLG0d^xk;4xKsAE~F7My?N57NJ?eqNk+XYBj2X^OK>Z;5fxhX#Gw3VQ7Wi;{{y7ZU}R*^q|lL8gEQxAzh?S;?R8dQ7NT3^N?rrV$Y#`>D^R%Zof-Ge-9Gto+-1~RX{;XZLmN}HbDtbiNW9QRe4x2C_95sL!47wM4~DgR44<odHvdf)i8gf%f-~H6KoR~X%#h@q$eKfON%f|CfKiilCArRhvnNxVaiFc4JaV~yB2BlmPDq6s^ihPtTh%B0MJf{KZ1T-A*gtn%++WabOpg%3tEA8d{IR4bqMUbX$v8%#G7*R<0-KbNx4-Mz7GYCaKU`>zFqF(kxSZBU+mRsgN1xF$N^OUGj~3nSE=&2em7#tOR<yO2|XK$erjHVD^JC`ZBZkBC~afWOZ3>zxs$#f4^{Ri(og^OS&GWsDw}g?6%k<7h4wlGPTt{*jYIoQJd`}hWA4bC^Ua|Hs7k`!88j9o!94E0J;KhOpQY)2q#&KWc^?9SXLLME61)hsurQCJ>xudtFu^n!%)BDG_7j8g1?xSw78OsY1GNkw#NN_#lDzkBm=NxW5}gATcSXZ={+l;;AvUnbwX{{9NQoRF^y?2)Jx{LNE_&Inq%w~s8|pm>6op6bCiu9stius5RK%*VjLEmFgmiML8vy2O0}nH7;x>RY@H}|oR*LqDJfH#PNMq%3IzhyUhEgDT4m%>udA|ci`vc{rZ!_lq_3*gef0+*{yAu-*5V6v#D#fp0r`+&i;K{+E@Ca{G=HN*05rC=^Lplmr4waRt-$W@#DBBeT7Piwqdj-NGGu=b2>gen>{8(TAZCoot<9zT9?HU=|p2(dWie%Sx)OsEt6W_pFvWk#pSBk6+Y`E>N<409q?f0dVc*>fRsq-m9!dFfUzwt2Jr$t(6Jyr4?0N{a+>i}e-Dp~hq2QsOQj(=`4O98_}TXIAZo2^fZb%{1XZlKsS3lbPy`-2&Ts-eJJpS{fKml!%_6<J0<`+c~2=I-CtR)ls9O2E6Nvo`5_`I~$`BK#NF?(BeD=UYD^vJ0*CM~zUP(&|Wzfk$Q6%Ng!8v;uPBi(a!tN(5ONaX^?o%8}!Rcx&-xAlDZ_fw#aDG~tZI`QXJtliZ~2h@#(=*A(<Q*(1qXSHfy$+Kr<x-c8P+V=)VW!K>{yBqJ&?PZm}mh6c2oGSd3KUb#C*)1Vg%4kVT{7w3hJyX$%oP^Mvp?@tctrbY~{9>H-Bh6;)rQftvcR6lX0Iibvvw{<yZo7p?NeVIWR17?D&pPE*CRcuA~K)xGUf}D<z(|HQ<$b<@H#!2ep+7`C?RcI~cZ{q%C`f&_oa$=OF!~&o6uC+4mG!vi6c?#6$>@GEg9Y`ca>IviZ|1&^fQnBIoYE+ZwTox5fR)$S9C(3{|5_NY2b^V|FNp_HBZC?b>DP?+fnfpNO$X$Mlj&~q+Rl=nCWW{&kf`6NqF%wl|I7{i}3?^0$S!H$k0!d-NFALF4zu)69tGVFYsh}l*atSJ!-hZqN<wXYUwRf|itzg%3FwjIqC~D}&2}EkMt12y!!PCIks>Tia5w$cId7IKl6uYJb!pL2?X>tWgK@b^V1VKWIqS)sp8VdN<JrUU!pXlF8VeH98ud+?`z|9^GST<9XVtRfhPJhJf(539<XPhP(q{cY4kp9OAk(II+t|9Mg(+!Q54>U0tme#mgO<O6v3ma#7s#{wbLhpTneV>XSB9>@cGMa{`NlIBlEpJ0>dWCehB!vjHf-;cer4+L&;Rd`>zU}`b%=V22`m^{oMs6RYatlo!SMer0Qz)_EixQ=}KZsfVfjQe2hlPG4Q^PnyM>2|Zo1}9Thmdak`|d>1XA4yrC<|wnQb_WvSC}2v+=xb%h;Mm~6RoJlqP|)*fiG;oED0s&PG7zSQ(2h$KSZNYVDYsNl+0tO@Dv$l*FZFw)NRG8IrPs8>w~WP{|L=r@n9)4`wVe`Ed*qh;!YwSVWSJdfcb8SFr<PiEUGnO`R+0CRg5+4drL?ROJPXz!kN*1Y6#*QT`r;uaD(esC~!cr2_@|rQ~|)RsP#})8nXhoN}Igqo1n6k2<`Wfu_feUN~%h}2Wwn_0-Sv1mPdr!Rm}x$_vZ03xqz^4;WRATYA0s#w3B}#pwb@hgqxTQx82VP2vZ@Nrkq#+5b;B!{jF$X@f*rP2VF*F>qf+%k%-p@R=~*&$$6>K0?RxolGwywyftwjy{t8vU(fxP%3?%bd&O%>BY5{>FmgHX%T+tEth^6!Q<q+!v9yccXz)&)NmbQMk^>v@<L;R)qv8=NBjy^P2F!iYznHf0HovhB1(H)asMIBD5++kMLlo=sFg<pyz|R@NaY_@GfbyFQ7cYg7bxLU{2_#?h3@32n?{%_|MGLn)lJ1LNa>R`eMe4C>mo)e*9RRqpc_=kaOlQ<8P4Z0PyTDdmOX3Wz&H!mt@M|mGwnGbq18nf96dGZHmyB>R(0Af!;c7Tk<silQ)$J(py%adCN`hpSTBqjaBNE#D7)B=yD(T0!#4Hz9%xmmPunb3JgvI=-Oy61hhZ*#n3exoxu$Wzln$&jaP?Ec)Oghx&pw4Q#{v{q(&w}ZdwUT|G7ZOh++VX1)C@@XhU;@&c@%aN*I4?a62JD+h${XU!A$ae%#LxM;JD*5DOM6p3WX>B?Tsava{?v?yRN{|=5|oNNhI)de>B=?A0hki@VlTWpCzE>F@EShTb5BgF7B^hesL35df%t+S&&?wSN3n!5T3WjmRm`q2P~Y;cgz)8nXjh)E8n_I7$Hx2#hyDeh5_t#Y$9FI^&eX*a-=wVPCzi2?(MvWl3$UbUWD+5-@Ft4xj>|o%wZK>?&wllbK6|QIK)29Wv0)$!XJ}a5Hkv(M0QgD6_9yWdF-3_9s^#bS|4S;zw=8Gihgd<n%hsn!WQd)QMU7$*E30Lpro5@-?4mO$8P4iu5krTiqS!Y%)X|S}I&@P>D*08vFwU#XQGkxSqQz8uIptA6A?{*@fKTFOe@6>o23EjuLeI+qh4Vbm3)+YT+#$tKpj;tOf~#3<MNGL$@vOT9q(cn;w-3)-)W^1Lik_q(?w&ER=e%cq`5sH<n2rC1WJHJ2ZIyc83+0sZEh1ZVngt0Bh8LVorpOlCFVRJ1YaeNhCCwhDeShOaLpcA5vhNM8>o#QW;Hx|#zjkt69z~l+`<t&~Cv(mYJf~BgRS{4FCYOr7ZrIp|xH)8#*`d2T0%^rlD?>GZrfy(RINQ-Ay<YKS&90I)JDO%VUPNjiP}48Y3@`w+hyNC*tl(F7VmuP8?pKo$^CjqC^7?;lEtRZJqFH%AHXN@U?f+i#d6=rQ1--2Bi{HJ4S_J^7B^R>0<6wgO#t6k&a7;a=m-Fc~e~Jfl9K1M)_#O|(Q8_bhN7C+%4HwvDPW0N-A%@rH>*ESylO?6kx^<OYJh^K88iN%Z0aUXONyeh%Qbn{?8&4rMup@BE+PtoKa0+zwNgIs5B#Du?ny49p<Y@W<Rg?Dfn;<#w?m!ctvrHiMPi+Y8P+f>sl|jY0vmdMwLfLIe5;|T6r!%PG-G_7KNAoJyY9a|2RDgks^mmGwErA<4c~4^30w!)s6NvL>j??fh2LJkkv)Yfkn{2viTvV?|0q30VW$k=TF;koP2c%I1bJYIT(qBiDm#+%iHAn}%5~)o^M9Ak$Hgsk0oQUC;0szlJ6sa7YaGC^lXwEf&jV}gWaSF-inEchcP(Q{`J0vEX)BRLFpOZj)xi%=i2gR)05%~NN-5daDNZ3_Zlj1-1vu_Yk-|(ej>yi>Qm6-Vb_ji`S(<?IKhUS0ES3yAM0#K^F5^fFpXv>!3`1aq6zir)=_9xJJH%1yOhBimMJs<}{r7~Invok{{gczV4d4~?@ITB;XEx70+s5}YSiqic^FD}}>uGHl$lerp7{<{?UAWlfCR=?c-oxg-IyBACU^jkKqKficLvPvq)aL~D9PvkSg=%yzpu;r&%^kcwUC1!qi&LhWS1C#E!3e;e6!1+=sef$TmDXNRk&<u=eA9By)G~%<yNM(la5F!-q`v3dY4;1ymQrU}*(J_uYT*ukUQTASt>#^q(xOiZTD$vm$R}e0z3Z}RgMh?O(Z$VYmZ!?>adFqA{kN8lU9OlTW1T)Y7ozEuH{pT%y7o0VgKDo`TaJUx+LQ#|tr`F2YkEBE}^Fov&PtjY4FIIVlS>uC{sLxA`1NMu<yjJ)Wi|5AnTJhdiW4)A<&LF^7%9MsL<gw_%icjINYY%#fl)SjP8<kL?=vW2BEYw7&j?LjqB)I#%RhC2xo}hE#<-yQ}bOp=6KMx#h?9_kG;U`i=?x`J*OHV+^KU`^NTQSm~bTJX!H`wD&Br143S;afEAi`MiDOmU84}3m-_ZHGYjMM|FTrB*t+AOkVj>{$>EA_Ldfo;Uf>N<}Sj3{{gdt3~PL;6RV9t}&O?`*TIPwC;CO&-ebEn>>AQ~(OIB_;RPA0R{+MldaY_5rjbkIjRo*Y{g!3=br*=IW=L?VdHn(UU&yW5wXElo<~r_6u5c6LB;6_ho<yA+5OKi+-QP`N;%mr3TpTpZtN%`++1TG3122O{d@NEfZzQ_*s1`>u3@=#0>Ws(9Xlh(%4Rezw0LJV%0LDQ|nnV6XH2iYgW!A2II*zJ0~z!O(=mp`f&nVf#?l%qvDwXvGn7NsYd$7lk+i3g<K@nOdBFfuMC~aB;S9adk)|*)8c&=5C#`P*X$mf><lh786OCg=W=u--oauT13<h1%cTEnyT&>&V~I=k^inzT2X%K8`=hR|s&Qp*yM`~ULA|4J6xZ#i#N9{96VX)CO4jbnTky0X=?CL4x#<Qb^ShP1g8I^6C^()HYm$0Xe8f?4XS`Pq`tdQFP=4DoAF&S)#9N-r!B@#&vL&Z=7v&^oAg{k;p)`W(vGbX^DD*yO4SxJ&T#k%3t#u-?Ng1jwvmPL*=<F%_5HA;wV91p=2>bH>P=wp)hlpD|3O~ZB^dbc`6C(+_r2Ey5%hOdY%hRiWr5SR!{nY)Aa=mq9FLd*<h>HponKxBe_=r8s=(t66<_%14TJxF$P;{e@`nxr!qf}~B`uI|pQ!`Op)7^U<E4go4i<C1`&$foM6??1(oFfZ5qw44dK;mei9)qZ)92%|s+jA2CDyT~M+de6v6h%Re3Re*Cj$w;v<DSM8z`IU!e!ig(OGB%Nfe6VwjBLpu&5yQk8>Eb|eT)a<%tHAz2?sUo$*HemNXdmhN+k!?N4PoMSR?fvl3zkT=%*hLLF!LRm3x`ftZ-?B^P=8KgEL!JYZ%I^4^vZ-l#w8igikCjpL$?Vo(^C(7(C7=mh~%hX`4Hl#B2^YEX#uuX`djzK&UDl!k<dc8Ygeiyg-;V6BCn)0E(}qH&_Z)UKBNF#e&jb_F~|czrF*h$F<Q88*GswWR#dst}?qS$tMX*s*}^fXAh+xXcqeQ&LN>3$>mC*+QEf&LEO9s65z_BT`3`skuZj2iIc}m7bXGfR}n$vC^APm1Rh3DjFh;bQ`{xR%7H@;ixhAnxWQ(BI^ERP{NsANs>7woj*}o8p0fm^t>LsqO|%yS-~7z%9Tq{~WGljeU@(ncdEz~!IgAx=28u|7;n+}{bew{`@b1ClIBipf@Uw4LThT_g$s=H))~LUeM=xA%2SGHOM4`kzAV_vZEwUp!h~Qd>>HQmr<g%KJQ`z&E7M=V0?_lz;x!<6}Vb$UggEsN{*n(xdV)(GJ*M@6VL4UUw;A|*dsyc0RAuAHKIa&q5LXIIu+@x5Dxy&-HdU%QaK{G??DqH2(1>!9O4Vhi?R$7QaLGaj=(bxeX7<fN*f=PvfYGaK-JSF?kUOY|nAd83y3h}6c0|T{LAedgg`{Ezs3q}tmc<8d}(}c&lwEH2As-|7~((s8Z)Cd$IA-o6!OGk)Eb!E~Mv?5H7>T}p*)gi_gW$jgTNifs5vWVRfp(D25=6b|CAktXjJFR$xygz8XnX}<Oj@gBN?7$jLwHz}7!Q80QbzpEJ(vgp+8=Yoo(YJ?&OPu##lK+O$#vY^hk>Fh08XUmIv%DRq?tko`X&8U$GSpf$7p2{bV6&sw$AiB!L2hy+kZ{mK76KCz5eQd;JIBI8uaCjB2;KJzP!*?dLSaK*R81TM$(G;l^Y<h5D42E3b+SoYfTt$}cUCATvVw@9wf5*J%(O%_TqwHwnK`s{_p$6+=G1mW;U)(2!%RoyX>GX%CpZhpkq8@G@4n(UNLLFw=Vv{UnwQ-(^vUZr(h6sWclyjxUUH>;j}YoiD)d75QGA*U$S|&Q7IvbfRHc!W1mI5JHWyUDrYQM^`q~efJ1b`+N2h~?0MrzT){|5yYNg5_kfSxAlOUbNqUS{dK}a*XKqlN8(5iBz(k*^lbvmiK<#&95iV8A&b9+@RNuQS+0MxVQuM(5zh+3;ul81?EK-PpeuZCw!8K&>vEOGUl({mE>%Uo?mtbSoWZ4T{4KaIO=Rzkod7h@2c`ET2pmv%xnZH&{BQN^=`Xdp<poA<bI$9Z0%=1~*z0^8;iu~|gkqb(3<v!pjR$y_X#xME`5KJ}c&v*9vD>K*7GP+@YdILP5sa=_^Z85m!L>dn#`G=e~e57;ui1&G8v!VKTB26~=z_m2+(^17X#{G9{wB}<DPgCRX2*KOaF(K>i+L8h8U(CSIU(!7fih3tdDfR0a=Ma{AUfz*S(J<GB{nPJV3fMQg{{E@Yf=G;IB&7L&~E(GvUOg$Q<F%Eb^PiIZ{h<x^6Ep2))5{pvQ^G_^=6e_xXG%b2LdZNFG1O=|)5mzx^W7zCbAM_w~^tvh!!9r)n%BJm(OAw%2&fSa9vUPtAEFw!9YEJI^Wr)@U4WTQSR#Wq_^N)ulUJM1erGMw}kUN70^oIG>iu-yECrob+^yW2bVFXASiR&bQ)qtQ41)2#%C#JeU^FWYs4c#qkKb)F#g8~M_ydm4SgMB>1{ynMvu436HZ#Yc2+!Zp$!Chpdfswx?;Y=j-o*5iVBZw=s>G$+>Jq!5)zJ@-G@_QzI{gMp<wa<7DQ9IcUp#J`A2R6#?6D;=LMVKhvmExf-_}Ln&r8?!(@j(ydR`R_xE*Zq}X}>}Y6+M7}IV9Z#h8Ua~sxcFS$!#r=peNRa(Knpf%Km9(-r2~XMmV_C$z4A@M!36DlPuFF47`S;klPgA&5eITeNp!ff2#^1KNkzF)M4%N1uFkeefneyv2uBsq{J<%a}95V61jiV?D78T+O<j>u7(`pqqUBu+O7>LXXEE**L6ijHooNz(@sS5dN}sd;(H-d85z-39OQt^?54s@66rZLCCu57?&}JkZvg{^LQRQ5wj%g2b}-`L_SE~w&@RUe6F`t2v`9dGjtVMiExXAt-u3VpXp+@(6~b7|C>RNOA7c9O5w1NL_*~VZ{e&&hq#s{rG<1OS6n;$f(c?r@b1PfPtLK1R?=`X=uGp-C=aS@~KJ6;=`sS?p$7zq$Z98z{cAy$jJn1y90&rRyWPx3eWI0SqX6k_mhYQ5Nd%V5OX6*(?GG@r&^eO51l#vN>M$3>8ACzf#y|@ePS%BHo#0_umm+~>(LFVXz@Qt2Z=ss_}=WJ3Dry|fvlOyKN(QpZzVrm6H2zV;soRi3;9Gb*_y>M*S{3f2oTgLGr^hij7<S3JlxJ|!ZF59h|Sgfc;R@g8g@1(Op|3nCnQxJPocEh@h1@LCtKEIBtAt=(A=n0Hjn&+Wpp_0{wy~C-D3Nt13D&O$WfMi90`26}33_qc}tNOL8U~lHa;fhIDwt^&r*I-N}!!vDOl>|g|Xu{@)MF>|kRyB_l@3XyDTo&|x{L@ZB_+QZhkSr?&a`QIXhOR&h!uK+<)>kwk*A)PSA_V}eRR@zF7KT%nvA6@j150W#(>~wJBsQLq)9aKw@|@A9`nSXD|BdVazSe`f&FNeJ1yvv(m#GZ>32i_fuOt<selLN^7NcYe81Ut{Lnl-r(>kjJcK=u9=XVA5!c_`KV5^-`a{-k{mC(Mn!Rnk)F993Qv9ESFj*|(`Sdj+~wj()N?{Ai`pZMCZYy*l8zsm%M0BBi7SlC3gH{ZlxLY7M%`VOp=zoe7LpnMn|sX}+(<V9;iGq;z6Nv%OKr2_RdErbu=Yit70-HJ>F5I2w=A0(qErxg$*YSjsKm6>GR@Y<5|a%fyA<O>m^gpj5bMbhE9!H^0ux8xNKkMJPH9?<NrRK)W4<r%bsg)yXVu+gv0CS3BW=5XTF?bxmltA*6sB9+FLteuB|$FWWMq;_1mE9{(#@k52jtr9!up}z}N$~1yn&5Efr#E*Aw64ieafs;(q^(-Nkvw@#-cf{`ZNub7i9Jt-gu<)y3l8A5lg7pnV2DydYfE8sUXu-_s%8rrX!qG;jy(Z@Dd5|jv7Dy0X%4<!;(Ks2TB{vf$(>YJx?;>mF6-{oV(FJngPs-Zau}qL8pZvWG&}KDf&5L)Eb3myc)DO`^Z^2443+^Ps5|_462Td$s#EWV*K@@OEAaIbH@t>V1HWz`k5DfS(vzjWTU9KnZ9>p#>O}>~Zv~AI0oy;WAch-pFvrBYtII1y)K?W&$p+bOy3$IW#6@~Qtq7R}xr5p`Hcd5K^HODyY*Fw?m9e}JND$#&JXt2eEhvwH%%7v}8jSRl8jhq+%@pcv!0b{_+^GJ!5&@k){yq2i-Ktgc*$NF@UQV8eD7vi}-JTRapjB>Pr<XuDPFE55<9Sv%&QO^n0ZVNW2C?-~TSK~nbvI}Lb`C$&7*mf*aR=$dyX&k<BlVdoLp$#|x%FtO}cshTqHK!^z*h7E^K!x635TS@$aIYMjgAJf<1);VYX)Sk(CD9oi>uTik;&YQ4m*Gk3B(;bx&1?eW4S{9;(z78bHmYtBghdMSOG4Y+nV<M0iIl3ct^RmmCP7DN3?mPnhv2kpNPxFU%)eZXIDN66*x=8TED#kQWe@*40EtImc960V>C|mV*shx&(~IcPTq$AT0DaaRLr2SAHo&>YFb^0tW~c+CvskScUg86EsWx5&(+n&HreYSM*2DZzS^Z?CcE4MyNre}``6NDmb8M34g^rvPvrCdDyAD3=kx?WJcCu7<LkY!6z;~NdXm23pZqv0QknVhi9c4T?d4L{I$yQ^gjdrX&>NBzRU7OFk2-<IYRp%qdCL>1H@`d&oB~U~3%%Fjh5<;{YfwC@>!*0n^w95M2pa_)0fVMJa{So9B&9*If0peobLcXDQJ+|Rf1NpjSWf0RjuL?%U@e&YiIU+agNQ89n_Vkn9S_T1m1y7EUp$$X%5eXILGn{TBr^+M)5+vl!i<YmkhAY0`OKwYy`Pu+*c(795o7i>@V8<Y_{xSmV)=*u(>VTk*W^WCp*f+c;lDBU86_9yhWb9i&dgkTZngzf#<U0#OI4yit0ce@?1fm!JxMHcK8EW-lRH&$_uzWbwQ>K%eEt_1qzfHjsGfGGV2UGWmaZ?HqlF_MuZCQLWO5&Oybld~U2o8}jVGcP}%tY~)hC|htoaa3MeTRx#4CYy&MEIZdco@lY2MH(B(9TEFp+XkS+0JOw(25}7oIfS=by8*2LUaThY|n%`B&+DH9X@G(jyW<f<|xz?VGCz>%(mGpqQm@TZ_r7OB8@f9j_rl$&h2o+)7_YUO+h_&^V#PI0tihaMIC+d&}&=p4uke~1fGBvmT&ALIlCNrC8S&PxgIAN=)aN4N^HIFZTO|~bl|gQ`+@^vY|OMo-BJn<&rg1uu$D+=+A|7?>jjiN0g&p<mp|}HF#H-E81J08jFTLr@8)lz;rDeHw8&AM$+Xel@AG0qjuMAx#t>o&yCWTVg*ZWFKBJ%c&O*vvA8~ry`5U9`M!~zHeY=T>jd+_94q#~x0Dx!hhSvbN%028J+QaEi!$A~Nub>pCk?ZmzMwkUj*hV(Ivo%T}B4Q=Cdwg{wIf8NTl3IopLXwlFqfi>ZPMN>6J19a3n-m>Xdmp4Ze9~}xNi@3lT04Mz%3y?2WMTq`d36rsAMiZEAvNU5;X1+z{wGeMBrnrW*6X1{(;SabD6stzWsLerN(!ZUht1rYr%~7i4RrbT?p_PF!*S`*<C6V?R1LpOLKcuih$-lE#&WNJYr+J&nz6`KH<ql7RDco*O&X*a+Mf87Ku7{ibHSF)Pi91#O203q&{c7lM{ocHw|9A~ux2FSjI=XAom${r4iz~n5|;(U95wyDrDXj8JHzEEQ~A<VZaq3srNFZMY}Dj%86@lyCxU<ZIHb)sLu-2gpW$>ocj2>74bHgMVUH_jxbMB@!eD}m@Paa-sHcOUxedEH%*dTr-ncNX9`<F8SgUqAigv#gdB)2Va8aBIrT^pc^gYr+k|v*8zO5oc{TV$%i04x6=KEAgICaeLu3$6^&1TCJT>o{4!fcNmTVnlgIgUWo_%vQAt2ztKG&;L|G}{$WyUy}TWO{=kPneQ3-I*AJ7hKHIjD2%RYJzGIEA+%a1;W)JRTchHN!yRI?j)coeu;kTz5?GBPH0+rx;q;|>h<jTUFG@;M66IUf5<<wNUMr+NkS3s91p6li`YdZgRBk?@Tnk5E)mgZ=RTrq$KzPcLTNY^Iv8*U_9<2;LLiE*MUB0Lm-Q*>$vzib+s1VNKIw+_bm5<b>UoVn;&y(ohbtEbRiMq$6I!gKKGLhX0NK7Ti3ArPwG|Va$Y5QOXKg#XkbP<$WLozGGo>)fwgcTQ0x8yBzCwW%a<<<LsKLR~opJ0+(%A`+4M`(_QUW=6`+K2wo?Y@U`?Bnwiot+x&u;q#fJnaqX6XwEafZ`gBZYP2F<l>`G(mG>hY@rb!ZjD5S686KGpqsEgZz6LWFDkI`_m+gKzdWF8gv4y5zAvD4^@PBj>p+W!SMzye^>y$BP(9E$&JXrABp4ii`^6G)`TI7eOvHUKYIwn>moQ6Tr(Gjv;rVt1xL={LmDIF#Y5i0Jd=ud6fs7UA^zt{y@XThm!<q~pa6T|ry#A?Ng`|ZV^?gQg8_zET$gt&yg-FXQ8$qWJHVdBb7!@tbq8h<5oIev_|hFnbyo#`pC9H)9wyCw1aii55axLfe7?Nb&}<qoe-?19hk^TynZ?}n8(lHH7?5XAWzT+*UH1dOzyMw;<=OkTGI0uF#(K;2dHM2%*^*t*08ov;Mi9XYQFvT_Q8ku>1pQ{xO2~U?>K1b@JvnBqLor-8C0Wc_fo5#8s;zVqNB|Dv(REjAauBnRo|WJjw(Ag_FvT-ZJTD!CaPwQKoEnsdd}yLITaQ$uTO{(KL+COE%?*7~eDYmrWB5Mw&!yzuZ$Bg!@WLAI;Z~yE0A`N;GM!nKF^)r<m$_PKrZc7X71}L*Tc!hsrvoVt+M>7FZK52x2v^X)j-Ta;w!H$chAwjBCWan1NQKX<RnTeH-;}<9w#uO^5bvNb_&=hov@1kpI?@?U2L|n*6IaJfY$=tun;A61+|x&^G~Nw`?WRwBq`ZC@9TB>omXl}GL7EG`!h(yX6RJraQjpmbMWLBt>tYgDlkUb0e0roq1oI8w`%R}zi<A!loFx%%+yE$^z+`1zrAc3`hi<=+fg=xSyX#kTH}ZUHd7l2uP%6^K>=Y8SQ4_MQEE91_Cy!Qj&&SqcFPq!+At<ybq7pxg1D(ry#q=U~Q%Z5GPOg>%j3I_QBMZOGzsKW+4hR;Cbi;P<oe|QHtcWWNWXvTV1?;44b3_})tMLQ@8WfJn;s_cm2;m(%fDF-2{D8lmMqsVYWX#*ElK}}l_VYkimy=NwCvXR-1QR2dDMykfKN64wW1eK}c=**v&2@+U8~m0@b~deqc-8bws5enW+eXC@<(_tE-zav=99vQKt=hkvoxWY8@RyC!sdw^{6)PKhW0TU2ntH6yu`b~T+Jh3Of$p7^I%+DHP?_`o_y*@Nl8eUGwB87J-{}V@`Gsw3&O$+?u#w~|XPKG5CS9MqGVLVW$60ACe5-=GOcZ|+Q$)Z41<ZzgmhMaRYucsm^QGAwqvHOPV7<g6A}ggKiv|OSQU>U><WAqTrd#<}YC$d85C!I*v?cYTp2)Kx6IE3Z=tIUOai#}Cv*VHtEwHvFMYRwKg2hF0w;7wIXMZAx&@i%gWITI_5CbVH`Ehy;iR>PAj2}ceinu_~Jhu;P%ch;`fSRE2u83MbPg4uzaC@VKiFc=fOWw;(l6{Do7-K)IqitJ)QAaXio)WMB3^grd0R)K}`;;gjhFegy#};18^k20qgk)p%^-E{jxichw7!biRRo91=q`6NI@D{4&--yPZZkT1z(_R??v|l#I#P}mdlIrzH(W+Na$Y$&#D!w$d#$+V5no17+fq*}=bJ}n=vpA6F9k`V8bAGV0VqZD`z_9_?tMq`aF5Po5hI!|f^er_Wk&1R-pX5LXlacTBUv|NJWWwJRL`8mtHH$UvI_0+T=4FQ6JiRE)_2#a)`bg?v3?uJGBP%%}chhj8c?DlOb34p!Mt9!c*Eo{#A+{W4O<D!Ot~g*^|6hi%B`}nP&aT0XbeRg3sW7pylCSQ2UH&9+xxF;FctB291%CZ`M&W>DCMtUgiRa+`C)~THymr;?Q2vS0FGdLnjI#8OY-13M+nuMgchV2}+`RHho-}#Br%K5qo`**4PPYOIu}m|~O~8(m+N14xTk$y0FD>{A7cA%=E<deMz%P`pz>i$NL*IWuDyuP&^Xfniu0I7eNL1>?<7IKbA*cLqvHYwV%29CM<C#7xE(28ms1FQRkH9fV7i<W;o-zBaoB!`800~Il0J`0UA23<-LIZ2+S8IxF&e!m;8JsG@cda`fLKZrq>HQ2)`|9zZo3j~96&$%ngKwW&?`FvyHX-Qg$@eD{H^lS#@45FDDsLFhTe3Ed)Bh^C`aT{6LL~RfauN27sV+8U9naOt_3U-tBGI6;R-4SQnKu(c3lG0m<sa+59DYbB>#)G`miuO(Z?{4G2}(@c>56{8j}Rng*WA0IJq}f$JaUJ-A{~-dO9NiKEJf$_<pz>LzBT)0Xpq?2&lLTdXdkP9Y|ffCd=eA>Z0XK=GTIp1)GQ1PB+Tt~k_^6(bC3@r+TE#a6>w{*k83<l)Y~_BuEpPz{6HbJw`w?@6vgIz?Bz{LR?Br<i4gCsns@9Ffj$Hg;F6JFH{ci2eLy~5>0TO(j>KhezqhHw=I;$4G0p_l-Bb(fK~R*;-(zJFU|1^VMFK(c&;J?sQLP&iuU&G}D*J`lJP>j00(4ZzI9a$aGQMSU!(d^FfkX}n^cW9<^W#z5xYGt+!N=~c(RL`CiJDN16DbM<lo$RthZT_AsqL<U?`)OSiTI~PWLYdB22++24aFBixFN#emkl?}P!1Vbh(|*&a$y+uwo-h2&AYF2O8;OX$;ZFG6$DW3xAztMSm2Dds}`n-StqGR^d{DPb$*ENeu1D?E#Zakv^yTpmEMcT-?J>M!Go!Fy}@uZ_7B>yWu~mui&vI1+ze!lK+<(rE^7hU-L1n49rS!w*Y^FjivIulW`FtQr%7tSDFkbiC%^Z_`<>hy;q7XIoQs9Fa(kP0r8Tl58no)rIwv)7hCer0#qN{yRe8gQcqeRzO+TLe<;FYHJw#*O$=1KYF5lEvfd~^(JOA%=dGbt#_YtGj#~jb?WNv72HL_c&+_qH6vHc3Y+^9rkdO_Z~HRdQu-Ap;5pj?uIcw2Gd%KMO)<4uxH#iD*xiMATgNvow7jL5dD_~zCJRf~W*y`tf97CDJD7WkM1EW1)48xqEW$F|cqJew|+X_dtP%MnGPzsf?@g@Wu@<_$eu%N}iKkwyWcDOR!q;zeG8@uFwKON)mnh>!A2>FIeIx8lPN=gc(Q%c^qFI7m-=Ds8qt7%Lu&H5xlwdr&3QOf-_%YHZ9P3wvv1wW<+X&JbQoNP>c#tq)UOk{eTdKU6bDt$^W;L`QWO$H@kTi_B18q#n!Jj#1wnif;tXV=8xYFGvcBkaKk@4o^d1z#Mu`1XN3vu!(FM)=pSO`IQdQT^_dx#V*23SfU+WuUX2D2p-0t62?iVab<BV@F580<VKJr@6aVkyWdIrHaZkI`mWn8VPTDt>!-hR_Bk3x0hvm0uzQa{sHXke4as*SSJz?;yPv9OtSUY~>FCY(l0cj6^&W_ip<%Ub6@va`I@KIi_}a0o5|8frnnTQic)UbMgai^h-3HYg&<w>rQN7V>EG)X$t&4#8vDmyvaxFWM56Ih)Kk$d)2lJ*aebMmw{1vgQIM&iNU%>s@7qC^ofWH~U0QzOd0Q`u)_1!1rymvf`kH*xrWFRJ~ZKNgV1(R_(w8y$qVcSANp#SCX`*K&I9Xmrq1tLLQnE?xbQn?@P;GJH}S-7hYZHRhTwjpvsNpU3Bgf|E(qEPH8LoKAZ5drh5Q!v6M&1S=IW^#E~T!fcBcWLC{S*Xhxk&2%+>Ss21m>z-cKIw%ZiCx``Gxc1biR6JEmzM0qr5U>bM}aP@CX|mwx$~Y)SlW=MRNnJ%`8pJ+)`7uRq}^B|MDu;CCOA!LkpR)RUbhm%CE`<7p_7d1-^X5K`{C#<t@aqtfT1ZTx7rtSIMr%Ly}%Xm@V1=x3{(w_7bHd%$%bUzYTCpV9yJT+JT86@4BRvN;cWbd=TY<)e1wnZ6~G_{NzesDC;_CyE9TFYm8IH62!oNvbq-Qm58vkJ(pyf&6Scjsmwp(td9KN|UEWYG@Wv9=I<4)EP(^K`V|(Z?veb-t{~Q<I`3lUe*)T%ZC<aCA)pz|{gk_8qT&`LM#j4+|bsh<cGYHGf58$F+EU5urGDp`0v_k*y9a%E>Dyr?w@jy##ewV17S0_ubti=?WYtxo;tEK5pvm1=k1F-bfY2QMZa1Kr@`NgGNi*$eR@tLVpNSplf!xD&kWJyTmJ5|`6bA>oAiS1jC?=Z&WX;K4Peh7iCQ<YT$E=80r54C7c-QKvyE`27E?z*fn8l;FIT)GM+Z-(}JOM_ae6Poo~FOm#;i>~~|NiSm`ADYeU$pMt@DNA&7{y+C2>#L9b-E9#-y*1(^_5)P;?g|ny@uv80DozJ)V)iJ8)p|jJKN>BG_&lFP*`H-yZfXAg%TN|!dOVT_Y%Lm1eYA?p^>(Bh^|kQ;vqQ=E9opl!n?!`_Jg^W}hg44LYo>e#?xe>yO)$Z{6aa4$zGp|*vq}F1<7}D>$-@}WTgW`S>W=x3opl!cQe<pUc`y*5csQk>G*mq!Cua74{wGE@r?8_^c*L84nOxu(wctcO3b{9<&1g9{`ULUiMo*Dz6a@WI@ac?dAQSlx$}f4i`O10q`&GUnu}8w(I<=e140s6w(k0w35D63c1j<|2-`~q4_L3Ep-(DqQlCg3Be>QX)&gLuvHh#DBDJ#B=?h+@awLy<T?&NT!{4LG7;*PC*SMGvadn0-i%or)%u}+S{Ul=%%Mnh+S3wxTV6G*`EI;en}kG8n|8Q6g)bn;xPRq0e|IkDAo31DO4MQ?8Cd%2*EYFbrJ%xRQ}U}%tz2Dns=^gug(zHS|o9UT)EC7d6Rq(6@NtM^wJNB(v2$@MN=Z5N=erul^?B}KJ#zdG#$F%v^Ktf<ic3g7F|*x?hr1c#o>4{%Wq2v|;ElGCVd6a`L^vLqq4`BI}lxl;KXSma6San_^doa`C$#Otj7(hSpF@c>M27T!e%+XrM!PUkIU^cc08FKiF7M|gorD5L*@J{JX0yu<0*RODm!=J<DDWpDlvF6(d--}MLcSl6YFi7Cdihc&G~YT;dcNTCibqC4mI70|n{)k=a?Esd2cN5rN4VdFYvuuA1G06%gBGm;@ZuSn(?=za;VE0G*GgiiNtEo*Un;Supb2Ml*1;IT&^ZDK9tcvEmkf|w;gB(`iF(<qHgjkJ}$_*niG??*}t3INPH%+yXo5%0Pj;MweC#jg?b-x%YEia|k$XX1Qu&7Vs-?|d@FB$SU;aPO|ePDZ+SC$r=RDv+(!FW2F{uwp0hb=x@cjsre77E-okQ|pkzo37BX)_TwnXJ`1?Chb9pAWr{w0BLjDjY}6{)JS}MKtD$q3*lagY`h<^1tMqam%)ZfPYa>DbpoV*%od`;S^I=|my!sLmA|ZXG!fs8qMGv%!z8}DN0DOB;#nh(E5{v#U#o4BrJ&g&BkyrT+xl8LFs9aHsW1R}*2%3-ABi7g<4^U%y3O`}|J~Y%AFP?@j)^(&(0HM+fui8g%oag)4C-=u77xYi5&^OhsFv#V#FY@lFIkgtACk@o2kj{chF&e1iVvz~7K5Fr;_2-=k=Q1X)B<3TV1uO*JbfdJ1)kJ8oIc9$kPHxLc545DH5}Q`QvZ=1a?x<&A;N`K=wS}mLP1=TXpzI?_?0xd4&j|D|5J?$@&xIVKS1rFGD#cWF7Z!|lUT(*^<hvJq*Y9fm->&%`x7&yfTtqu!439823DOV_{Z-;0VLazHtGNJ*9~xTvw?#1q_|TTUOUDG<uX*6kZ-TsoFsj1nb{aY3=fd<C~XIx(gG9!=mPEJ;~MBtkYygamhMv?{Xu^g@g3&QI}-{qH<3*!x?qjux9X7<unveFpxA!aiZ)H|c*_@-;sx=}dNo>F%3>)iEamyNLOB~ec~DSk04Id(iOOtLkhITMTdbFdkTez6zS-^?bBV%D<{4ui2LTmFA}*PCOy^j<s*U#x<<el38g}$UAn{R%nb{1PPIXw@AH2w8VR@SOoC8QGLU1GA*)`6*^<#Fl-Cu#VlEEONe<j0XZP8h)!$4^D)c3%63VWb)CB@&JV|Y#tJa{N3Q?VJ1lkx~);|Lpcl6D%&S9#x?e!X75%@l0jt}JQ0o8U$k7H$%R#_H%+>GfuiYxkO6!td#9#d`!D<x{L_Vg{38gj;g?-<fHD5T;M;TgC()yM(`*-)(GCj0BVW8mB3V|M%H=b9M~HG0TJRGVf{2;RJ=0qjd&BF~Cx5Tq4m#fo=4<a6p;4(hx3YW9ahsjzSYyG>7^NjpoeGjdMoCmqgRcg^<`AS6@=h8+1Q`oC7nCm>7~+ivKS7HG&V`?Rd=|8kcfN>rT0!H<DyKm!gHL++PF%=mbx{)eWg6L!8zH?l7#P8~jIou-FH*(F}r#B|wSiQv@UgGL-wl;RIabSCpgt!rSvKw%64&BOI59s1*Bwwqgka1=c~myKY!vkN!)JpsAv$h#=kO*@A1!B7s4XZ*GU$7}3Q-E)xgR*W>nHBn}o=>PEaU_BpT&U25`s8UFpE!qu~kP1TUylzxOvX22-~V-W~~p@=^@COo%Q*G+?Qd(kp1i^<7wOCdHZybU=9<lLac43|OYhEu@=?nhIui|_U2tVWeyzBG${;)8jzNF>|!45l~s1H&;cLK&MV#lIbYN`vIbIW7qXtA1kSpR1hI{HqZW;1|t0xkJ!RZ){z^7fmw91yK%&>JHa%0#rN#I?*^JGw^Dv+RVVKGJAa3y7bodUt?*xJjqD`DhT2k?CXC~DBj9VJEe^9mb7G$eiV2HLK%1nL;^1Y76OWbf?=Wzv@{Qukr-rV^nomCDnum+l~Q9FKq=HNv{@|_O7q3@R7~e8*lJjXYLrAPDnT)qH7O61stSfp4oHFdJPQp}fx&@KivW+xm@@(7O;PR+m1sg@DRpsiF<DF&kY+Nv6AYRY6U3l8kOWT@Wr%o+AV6?1)yrr@#Z*P3Lgn(*R3Z`ctwm+BX%mGqm2;&)7#sJF2vyESEVP!+=XpF2NAsMH2gTy}g<#X;e-AQz791Wn4`>i67uPZ8V^+B6pMZQbf=eFH4TF@F4eSv}^P86mUPoJybn<y0^Re)BDs!@`X;Rfts^$aDxg2pH3W8=WECm5{Dt(}jswqPk9H!D~W*%j#m&M}fR4Sdygta=5QVNPdFij4P1&1h8c{n=za5UC6a11C%x1-B}rpf83V(92&$xILt|9DQA6WV5Cf)da$Sb)GrxqR&SakFEEN#jZvArO9EehGg+k92gnikp>mF0xCKjqlsLeJmySYq;=XByM-`8GgIh(7Cy#ccn@9Kjn8G;h=KyW>5k-vUIB?oW#h~1Oka0Wy5FK@uTu?nx$#p<gTX+A`bJ*Z;mOy_ib=_y{X11N7{Wu7-I<eUu%K-r^=;9rZj3h2RZOaF91dF7w`g|5DVyhV0@HfB>GFzlO(+ElJufKi2C*(bs2lH9kU{4J!gpR1^fG7@?Q8N4v6p_#7hj3%G;zJoWJ~%o&TR~8kNUgj*S-rfsvK38#5?qEz6GxBYXzIBpi>#Ln6Hu9>A{Vj0k!7+#94zj~NolPF{b6NUlMOG(`C1zjc23Ejd(=4#ErtUIq#VK%Q&ti|(awKV|u#MhSm+y?Grfe|Kya`^EUL)r(Lc?5Eu0BA;^W{zaE&z!Z#1VE<eA{__1UxUX@LJ+N}IP-c#WLh-6MyQni$OY{wyn2^oQp?Xlhe$T2dY&*7PX4a1?m~^bNS2xkNZZv|ww9?yzK>_{2GIT;rmGInbDi;n<_U3uu<L4rB;wF;iN9i3w(VSD(fL%2JDWKH*#@w@YapA9C134_3$7-7SP^cp22#<<U!RTUytJL*`zn3%SLGQcf1JrySsw&oHH8F{lKcr-X(a!g1M+q9K<xg8svu*h@A1#-GA~0(qxIH%eP?!j=hN5lrRqT}z4*~*0vf&Nfyz+aiZ#3>^qfrWwb(RtWxnbdD%?L-w{1{5yiZ!bKNQ5QvwPo)i3Mx@?H)ATGl13PqC=3PzJ(yiCmMP(3@~*yJ^^f%*+@$+ZDjq6x<C{(?m`p3{QvA(~iiC>3^K<MTC@#BCt$(xwBku2G<y;grDRi@-3sD71!LkCTOCe9xpjkxR5C+4nC{W0(%zfJ?$LkGU?^L0@10-o8CaplARFv&8KFSC!jE(EubReUAsbtU24Npf0u2he4J^Av%$2(en7$Jsf#^!~WAhIDwwinV&SygVw9#NQRP_Rho^E?Wgrsn6tK}H0G%5We-rvshQZLSb0K$?7G|F#JVFd#~p4>~J*E0nQ;hsZ1=d`Wrh@c4^UGsb4uK|x_soI^u{Lw3>=mJulRJ8bue<VhMN$FHTwh3))B_imqsfF3keA{)!ZjostEbggB($1%432VIk}L{G2^5(WNU8R4_+k8TyFf{8Zm!#sU<-1?EDcdxQ*_e=e$>38pKg8;|&{jp0hK!c>Qz<@{uavT0Glnmo*bd1e$pFMvPKHnE<fVkJ(_M1B72Sv+K<HM%*wdf=hkLygIzxUmsC7*;!DS1(q0l)v{Q^}>*4qsGtVejX9Rh5hHIll*{j4cZbC#AlHa_!5onNu-%{Z#TR`BbV$<$e=)@Wp@T=I6XLK5y;4m#<+J8Vz-gS^+Kfq-&3Nj|!Fi5Q<c&e61_fx9()24Gju*1SopP(9X~jPWBy3Nd!jv@x1)+lOR$3*Wy>MdndFS#u_NXSdrUg#hSI6sWMrkt8u&RaBnCLPm{v<&$3ndGWa^O!GFZ)vYScxOtpeiy5CoM$^KPTMC>a%s|Z)$t~X4iY=7L`(C=P_dM!1&T$Xo)$jM|?vV1CIGnd;j!a)6~rI@Bl6x}ZAR=W13oLT#qn-mMxzmg9EWq0d~uY>z?5~Jfd=XG(>BMZCTwsO^XCAcLRE)Xbf$K|&wLt-f-5Ymv9l#6afi%B?)?eDQW!`Rx;aj!Qh+j<WQqG%5&3*G5-I@+A5r^TFzr?s4Dr^rnYcNlj%ikDgrV_qDHsMUdss1-s_$`jkT44COaTnEAGUXIgY?KrF(ni73+anTTHceLkn%t7FQmQuwi7%-6oozJi)bWt$v!Gg+|y6G$jmJ3B;6+w~e=w-ji`#}$kQ1gK>Bj!#<fe?|&IL$O3umIL(15sEh9$ZwkQo%TpnjDM_4Asn&Z5iBiL~-D@ZK`g|j5%U^G!$n+Y;H1a&Ib_|RN4h&s?y;Eu+fH6(0zt8M{MM3d|-H>9QGi3XmnIZEweT)!={XNy5KNpB_e{Nxj84xl}w@940Tn4c4L=vsT+kk7aS}~0RjZW!=h1*MjEQIFjcBDsi^`jUW&7FIM0J|^=CLU1*vYUkHf;8Fc*bJH5yy=aNvMC9mO<r!pzlhF9P&fIFIV&P6OuU%sD%qjxGapbU7B~_Te0JLMKM-!vbvs)@8s=3jqq;Z$uA(SQJ3v+!N8JT<#00LDO5Xab<S&=X?(~2U~E^3;<1uaN*#9f<n_Fli4Jg5eUsln+R1HK#X2dq0v+{5R_M`{OH`9wf$jRsH`e?m9Iv#WZmPgV@cvGEqAo-;`YZ<L-XtBFq)l>O1vz|UHITmm|HrQ>dYFBPCfV567EwG^)|Mk*T|eHzxMw7Wo*1sy3_1_@3ID^nZgp(c4HNc+_v8R+dFRNl}wog<=f5vqPxEbI4X_6{~Cm@#S4pvuuSI|vI8)nz(8u~l^G4a&kQ8voG@ns=mVJts5I9p%Hx0@voHW49+b-D(Qq&piV{)YKGY$JR!oqE!$>8KMLcJuk;D)Jk^vwL5CDJxAC;_u7CAr=j8bN*lKDS+3Wehb2n5pc(gJ0fO1@bokqkqAC0HzO)&rn<K8fI1)i!juyuEY1=4ZWfPOIZCY(q1609y@ZO#g!cYnU(9TVZXor3ts;S`ye=lOl1aSSdJ1psf7;jeH#S(&8ohkTJH#QtLpm;*Eh#ccL5KijNU|8em-QqvN7v&sizdNMqf;oyHnxBwx!LUI+GxD??hXCp9B$a$TqqnhHh%4<B7$yqKPOFT~<(=h(d%C7Hywc5j-W-0zAhsudNX@jU4pu!IzD6(gd<kdNpyY$wXDcL_RkeNq~CK&aqEDF<+XZ9}R;0rks9j^>p#{q(+3Xl)d1EiKD?3r280R9gdUh)wA4fsdyaR5#4b-_r$B`%dSscW}wK^6SO=-HSjE3R2LO-xUg%sZU9(sXsORVMt*gl?A-ez+FLY7J>%`D^=s=^pDq)H5s0yYTaBk+Pnb@QyQv`K-Z8-X5#=&WD)UaLP0-7JY{N6p?D@L`z|7s>lBB(cTqIK;}Z`OA+;&nq{|Y1HHYxdwS4#ARED_OsyUJEk;gU8h5eu|>Rt&U5pPDntnRAsi@?S3Xz%ZmxZz78vEj8ooOE-dOh8$Ceq5IyrNC_mR=-47oT22`p7myDASXr}7G;zZxXw~wc5J}MKQg$m35FbXV|D%@Xp)JrWWtvH|6{!?)aWX#<^>Ii@|6`2#RiiBoTGn2{T#q2${5naT7PvN1_3PN3@h~52G6!affbdATlQmmPw8sLv#lo@-NW<*{p0^p>tXRyINmo0wJ_0b7XBd7@7jObShnFLC;Tl6ue$k%9fuZx;n4CB>XaufC6{i-kguvrGD#S+4#i$8BCT3KIRckZBA5ZU2>N9m5>oW2&(9yMKlQX~DZI-H6pJ#~Z#W2CGS03zyK?+e3BoCQLO14Fahq|DE%HDdwuZW3#}0u^Ja8oq430ctHv-VP79J&*0VR4VNo0*sBe1&U;ko+Z;66wT2U)`*DwPh+bgXnCT7sd=fiNi@<GH^hI{NZNF+!>qfu&CyKj6EA-@E`^6DFpdN}i2Xvx<gRpQ$MceONP`h!$wz4_he#+|yWTKb*00B1Gc<C+Z3X?Vb^q{E(GYHf|GsU+F=PnZmUg5anFPS#+2mFngu*Nk!bAT&B6&G<R5%yH!jy)<$!!Odnji)NPdkl!k{nW?HHW4}!8su4MZf+>8^!tdpZRNoui1L%lIC2RI>LUt~|3&~Y9589So_|CQE@?E(s`I^ZsW_1Px&<;mv%(U2M4X@yJ-=BZ}lPw_f`E-Ihg+KqJR6rfH`ipQs#zbu-yHv}<62JoE$BTzqH)c&FpqeKEzTQHECiHBWtpEL{{V0zvk>WJoz=6+^<u=N~x)<O5W)0`E+_mb~tQ+)-ii_WL3JT?mPmL@uF#Di*-DyPY((Dupvc--NkXCgS9Wn$^mFJSWw#9Gj-^sYH=Q}1g9@dNvRkl4ugkg@^SM4v+2=}G8mpCA+ij0C`lgk}E20t07(W(bnG-Kdwjd+e2Z4G`>7Eq5@Rbz0NsB<c#TO~Yhgs9I`(+1CgH#LvVWC8>jb^)er+_x!svE{$ISy)<C4Oq_IMgJDHUW6y#_b8vAG&dD)`JR&nzic(D63di79hc|i_?Qj<9psCZG+wg8yaBrVqfx0avuD`5u@7Fe^{K6)}+wcYomKncPIVW?$ZGE*wIHU=wFu(cen5RW5ErOchQU%EOP3l0F=H#2;O{rlzu<P{2n!BB|ck&h!A>Sle?7KhNW_fiOK@jDcHftUfK+us_(#gGrB&9IbUS_=6qT%2&Zf19`CheEd-djZ5$koPMI)6pZlYfpd1S-#_Md9EYw6`<asPi>j?+QLuKrZ8K;R_|qG+C)}#8v@_H6Z!>1u)y3W)cl>0OOs1=3QH<cs!kgkR076l*Q+tc_$Hd=q{Lwdx;tkJ`n0MB*KM^n<fl4?pC$GT_vAZpagA5Yx&1s_*l*Z&q^8C2bKxQ@d&GI=Gtz2nW@ADwj^z2p(Hj7!?$Z7P`31+Dc8Z0xQ#7ji6`!TyFnEbeE1s_1C;Z}O4n?sgIY*U`)e7u%-Rt(4()LX&wA^#(_vhkuAY1uIIjD-7c45EiXDf<Yn`}hu-v#>&vS633@!2*x&r&;_ZTX>*%*(Q3WSks$$ey@L}_UId$GMEp?_oY(AzI&lqLeVsmmy?<eS)E6HnygqGl#dOpZMXI5S}=Qx%-=T?fgbMj@FX`2G7Y)mW9Na#g(Jkf-lDV`8SH)J2-rZ@@)T!5}(r4JGQW6Y;8qSV6*b1M%exIiA79&w{3E+y0ms+L>u>V$m*Qp}{8q67{zC8$2hk*mmobQx`?KUKE^qMd|#GV7?XV@tIzv5Dn@MAqci~W&WjJVZ^uDA`ZuLOb`*fu~nS>{u>ChJrwN|;qU-+!}HuWLILoc0PD~|!P%Zbf??C1%IfVpNwiD~Wwn6$E6pu~T2d}vs#9h#xP}Mp8|F<OP6P@tV7U_!H2&P7fp9~<vfGUED>yoaA|64(2d6n<6UdPhJ_%fR2h69MytSR^DBa8jdxrBI(C5<a@9PLyLw(Z>pv!3??D2c|Ib;jI5o24ZR3x?mXdZJyKGY(RcB0<*Bi2okH&k;v0OT(DBl=+lty@rbyk5WM88pod#0O$<&4oZ$?_r{>c2uoIEOI(jDi3CN*mLFI)N@0ap;R0?;?^|F(5#Gr<w?d89PvXHpx|`Me{R4`2Yj_Jl~K31A`{7M5<~$R%?1h==CHOLC;ZyAv9KiyE(j=tOsu#zDlvFnQ;xe^qXcN;a%s37p+&hI!Yj-}j~!|==_>V!iBM6Z_S51T1DbY3ZlV(a9Q-5-^v`eA(8lPKOGU5CK#a}&OZ{g1%|POTv}xIW##khbyAsbY4g+sO!XQUzzJZ*|E(AD1Z~hN-&KMDp^`>E9xCYBm_;BOZ@fu@VdghHX8OL#+4FNPBJ*(5%8$wtpiHxb0^r0&{R6}&0Ph%75k)f+eJ+U7^t5JZvd#7B;osG+bg+;27e}Z1X{o7~KLW;ro(OoEN1^(zoxzwTw;^SXkAUS$s)dJ#7sq|BjgY?cI64CR4J}(f)rjVr#wUtoB7)3q`>lw_c(^79=Nb!oM6*l`G66isM%uv%6MghC~B$ZuZq-;vfaIXc0_Bh`1)h60W3E*mX0J#xHm`$xl4<@}YTp?r#b0Bw=^(R-h7L3J>kSTr5S4CCv&lsH>L2%+5!x7(d4B<l^2BFuY?ZY=02!8&=72PUm{&6~l&&Nn@)=;d1rmmJNwQjWvDWd+UPXx(Z(~SzFl_kN%(#k6YKz7G8|KNAbpeDaptdF>{b4CAgFiF{rz9vSH%n<2MyGWr(sbTC(uJv%+6G`?ItDPQiz#g(27vG)wdso~Vz<FiWSpUBtdh9b~$Lxh)UKII&%B&F^tbEKd8Ym^V3+3KMGu%{d4M@An+BzTvK#mF=yU8?y4{kSqV5wYmH_Y>9tg#go>0Wqv>ose^u%yN70dwyFu9Wa&)M4DC^jC<_yJ&YfvV}l%f@0(%WqT=W8m<Xlq+J=Bpt20X+PE}5zm2jZer#6M){WwvWCogZ#A!9q+%%sfGK2w!U2Hh0oTd%02wgqjB0TaBw0?zd(`=@aVVVOV?MIAekpvEhI|GXjk~utu`O5-L6^NRa9D)$#Y#Wy`Ovg*E*6Bk`yen&udzc^c-A?e^u%#=5cJda{#hwcH%!Hna7#2j^9{-@2c1TR8;!7#eAkcY$P9ATmFk{gHd73WanU}oW4rXk!?B|2I^5lrm`IHdY0;l64HTH|=a_|eylN(GD9PCg~<oIm;V?TbvF2kT+T94*f5^ws{qpx_Q=mZ~S%g447W%Ma=*l3A@4rm4?eK68r+{!3)6h#5`VEEBRf#ewm(1zD|2UPr^JO66Lm(@5DLDMI~d$;l#wXs~WT*lHIgyUJ#L3~hpCQW+2h3tzx%7{MnwKD|`oCeji$$>z{*obIBJp9G$G#^$m8MZ-~&Tw|l13!vH@^eK1Ko`ifs(gI;{}%}s;PhJWTwg_Y@Y^#M3M$<^)z$W>6XU8gUIqBi-z!7H&K+9v53bsrZXp<5{;B6pA)3RHcaeUEbSVU2THxb7OTZQ1^7qh(_#}fB+j?4)O3I)7IbP8cs>HF3=30BXR`TrWtU_N4Dc8%TbhQM7GI#yt7LT)m&+B7%SDvsEit;fT$=Knr^^KB_3(b;-@K`U^mN`rkL@h-IgbgIAI`<^e^5+cJ2T=zNMzklFlC6?0|DygZbQ=sz$ynS82=XDB@6i+JX&2zlMPO~OqwH*c?UH%QbEPa@_^@+G7yS(&Sv1R7SYC%DJ-7!`6pQtX(<bP2@(SU8;#ciK&G%0%&>xN4#Wa9;nwT#mlF>Qnj@3m*VM&~5rSnK&dI<VDFpPhrfg*U;Dq5Sjp_&NBt?ls*JHbr?V&l{+;?U*UDuP%XM#hZ1I(Gk4%^72>$y~t+S_^WFFy(apKV%^$etD=yDqSIdl_Mc(t@@WHtCgB!P3?b0o+!NxES4ZR0k~$PwW%|)QxtkA4&1Stt;OGh-+$MNYw<CzpZWO1A=vVz>u1nuKpZL46aqJ;?*rPba`3Ld5aRM-6N(UTT`fHTT)a~><(~I>9$>t;yrKNh8r^;Lf*(a85n%^Dd7_Ew9ix!k<K?Q+UW7^&KYrvC=RUBm1OZ#;bhBm`2TD(Ri?MXdO8ankG9?k8+ybZ=(Eh7F2<ND1_L{nU?0w}qEQaj)CYbOy=hHq^UTljsG$lp#IFl9Go2)|Z(VBvR>cq!wbj3m_#Ub8P?X%yVUXFYHDg^cn6<3p8)u0t;bZdcuKGha92X+P1cWypERb|o#NfnusXdPB7F&Y>jl1OZJ!aGJHJ*YAni5}Ft&%Z}UAMMWi!C|QOOS4`IR6608VYsIpr2I&ErQDOSRvx>e+_U1qr=}6RyUvXRbfCJ<18TquVclqJWzYOoNdB<>8*G<D*2Ha>vnA1urq^{FU61b<UpSac6T;~08db9ii6w^0Ha#obBX-iPz^Da^_?qGWuToau&Y!~eNPB&RlOq|soA9Rueo&x>g^S86#v*&la~Dm?B{z`dgw9BsuahR<K}SV~TQ*7j3C*2LAIskL51BS?TWc|(|4&+ZpD=J~>3omSO8MrR@GNJ7-_yaYexx8B4S4RdSBCP?TdU?uzFOtKNqmj;Nc-TLU*ifukt)M}PgqM_qi7Uzjzc61ATKPQJ{JXaJjT3U*9PI{HEt1uGlyPSSE84J!ii@L9oaS!h?=GVEm*d$+c)9(gw_EW>k1;w##;FxPBoRm6YM&3uQFH?FeX<vbU7IJ;zxiYG0!!ZeH{@huqux!j7LB|5&V9jIH-B29R3lt`S8x$x5NqK=}>s=n7^G%D-okSiYdoj07$iZ^0q@;1?#WW1cc`1Siy^7XuL);b6xG(s3?d?Ae}?gOw9B|Vlpah`}o4dO_f5f6#N_bn0sC%C)1HOYo<Vb5v65A&8gUWYR*VISLTvWksne73a<vxAUO1#b33Kd<?W0%A9$I^xg%t$ZKJPVql-s^{fUf4;8K#KnU+n<lgR?R3vb>PXl?B+4AayGDBATGhhl8*X$mgoto6>|5M41$4gu;~(ILAx23o9t&$DP%sZt0mpzk4Q{06$AwiQKCZs26H{|2JubF2bg1v2Ss;M6fqel{6VnNSO8QVm~AIylU`TsxB4%o?M97`R8<_-s~OPSQiT@kM6ClsY2od=-6$NfbBDn072=BZKS<P!4z_b=JK;^)9m_U(g|sxEi$;Kn-b{V`g|)ZGeyVuvJk8E7}x`Ur4T7EVeEecO5MTUiEnn9PXkOTzV)lGAs5eJ%=$=wF^#Z3^K}#BFSV}A}9)x85f&YL>WFKm>C96C=K!hlVU{zgu;D2Z1^${3{*~MTPHOme#0JKW0MKhkDL*sdngG}rX@*E%g?FD`$>Ml{5nqP2Dm+SS_z<s3o_Q5#1v&CCzjGJ|C9!j%BW$~f*fJzH2snj8IBMPf>dhi;q#%)^4;+<wOHH6eV{V}lVniWy6h7P2Sq!1&Te7obn!>5x<IhJffZ5Y5==83ty=7rg6EqJv_kT~yU5JThBXTWJ!^t^(|8g!JkCS_%KW6*O+AT)osb$WF9{j>^CLK|ToXYlh=2j&H)Ax*P!K9S>A@3$X}YS{8I{sh())987I%zDR^02F>hC%+T)4ffJ;_q+qB47x+&tB?+7<o+EJQ$55}{R{ADF)(Xgq9GtRDr^cF0@<H<obP|E~7R1<*VUaPkD%YWUF%lpI4(=si)2hGRIc+U(yc9AGL+$Olv0d=%wl+QJ77lTkarrW}iYSa0R=4rJ*Ued<bhE61(0X`7~nCXQvP9AIFl?aqe{Gat>=>RXITLxv&`U0vLHna(f*ZX+e3RcmNP%iY|NBeB5!!q>^dhBKBLazjA)3W9<Yq^i93!nxhx0BZBn=2=ETTV~pA7(Mr5W*I&HeDMF+e=e+buyYAE<URYiH`5yTvm{ucH94W0PxyES372a;hQg*wevanXerh4-x^9!<KJ+g_8QI;rLAOkk6#8m4Qc|54+>ILdajd58OwU4Z2h=2>6ppuN5sJ(`PdAQiOlj@0PbD7cv<QVN(VZd}MQn0okS3r_fjqNEPE`NID}AU~w%1tu1KB0E&dU4q%RXNS9=U^nvOUMW!);CsmZ_B?V3N_6F@e)1M~1HI%q}WK=MNdMKEhMdZvUoDn4RI>A2U$3a%^OTeU5}pwPPiU28c2|)}<u?C{EaooA*@mH3-Rj&6NvxPO0-0qyC&gMaLr_D#VWvQo;BbpFocEkl1`7cHYr|uFilmCa2bhI|M39#0`TQM+5FczUWimMyY<iPCD9N1;>n#JnsL;ZaN*z=jNce5zC2GoSeLR>JHpkl`>#_dl1lbt3-7p=MP~o0`<|o>cN@WNJ89p;*5+4M;B3f6S{BE@qRcd8^&VD6LIcV6~-Z5J`2$dD5=J&wvuS+O52u#V_(2tk-)0hL$SOdO?4iwOLEEn<494-X$P~<G_FAgn~Zb!T1@({pN9<u8{N=_ix{H@KPHt^oGM>}F<!U&zJ<n#hyVmbroI$95mR;8iJ5<VZx{Z7qZ<}gT)H8`&p=7p_^D%lGXen0i^mk2p*W}mCaR~3;AUANI|=k7RPdZfqR@o*QE_var8bt-?{SMNV=Io_K#bN%(XV;qIPbJfj;B1*#WaE#7C6V3aN^Acf1s8t^F%A&Q0LDLKNhqYBDYwrKnp*Mv6m1vJ8C*3lZ5Y#SzpAOUe;Ifrr2PMVB<vsA2I<=ZPpt^0Z;WsHWtq$QyrH|53q|ut_vf>745;XOweHt;c+$sXHL&71bN{<<R+$?qV+<d#RsJxm%6j;RtkkTBs@LElp=MhfN{){{?E@~g7$xO|ItQPTB2cj15}%U@FF0^Vm@NoZXbM07Yt38&e(|_%G)q9Qq}w}$Y(f1)V`_)7k%cl=CN3WK@4w3ssCji)I^GqR{>@3@4r-BmV6N2*%I>qu+Z3Fk*GksOnC&|pCjm|+BdDPcEBfkMivjU3dEh=@j9(;t#B7x_|+kXp>u=PXM~hS{RL^}hXz{bVgVTuUB)oKWNL!b*{cWt9AZr?l<<G4g&-RT^o8qSbTOBgRDnanSa59^HDcfVn^mr$auPhy#9TuoWDflY;Ayuae+94-S`ryq;WFtN0L#gdiGb@uSe+>J7SpCvr!fp(ay$?zfP-UV)33PcX4Ytj&BJtJRREl`qP~_hB;1LzL(Ys|7f6o}DdlFsI2qEAr=61(ftTPo6iWt{fh;6IbtpssiJ)k+$(?*_Bc;mg&PQf=NJF)UEyW>91&2+e%Tt@T;avcq*i~RJPo9FuJY_kTYDM~IpbbVxXEAf^ZAL7ORQn3;aa90WbMB?g(*ESTvdKrcN^fP3l>1<G)^3VZaHih~XYodPxG_W7Xs^p@8t9;Q{lvt`IGf#aA^t{p;z(-wu42WE3xf2G@nzy|gMCJi$4YjE%NfAEN@ZwTC?+B3zcRkaz5&5Ua?sbSra!?luFQTZHN4bsjD+RySX7oPBH)Lz+Hz{TW7mavg7p4^dTPypT-e?N_seBq;AUkX+YZf5A+A%8B5-QZGi`eTab<EAvYDuFPddUa4H;Kx?#E>djs44i!p(y-dVY}M=;46#18%pcr>VZnkQ0qH+WmnW-7*EhHlYS&#P>*PYzTVJ^G6M@f1|z;PR>>l&UZrBlp5%hht6ff&22EQ`VVhpLGF<)3#N&M+e+ohO+;b~2V_S?{wIXvGjN){N7dOrZhUYiUthWP=pwRc*EaS1Z{;oo%PR(Am|0WtE)_=CK`k(Myu^S?+Qrvb$h(!-Hbja$y-wtPZzUX&f+bYH2Vw}}9h3|Fr*-Mn70Nl|@<q+kb8Hwm6B=)rN*KXZMj~EN*}@H1s+^giy^Ja7Z(CbYwBI;@F$h37R#K0meMwr~)z@)F6|E~ij$Z+E#QV(dGsIe6`TY6}i#tcO!R&D?mLSyo=k0Tmg6tCT9cr-qz7Vxa>VN+@Z*rl1IevE?i+fCgqDZ}bzM)WjX-o+kHuIM%jJ@H_a#piTUcp5EHkk;p&Hi08I(y?3KnyW4$mmWi7)Toda&)UDlH8j3&t^wV8+-j$;ij{W*b3e<?e&D9!FXFhKR_p_<sA|=lDt8XiO^q`>&urBPQ`8U<OvQwhKwgs@P5?lOjR&ecGYG7lhl`@)b72T$TXIz@8c}B^V8=HbXvk(1+V0c57#8E#QfbXW&57}Y41Jx<%g?@2#a*-#Jf``6NK$7GSg24vM}U=y$auyFzrh$ctO!hO37It6#vY1L2m8h9vHpT;m}>H9KdDi-*5}jGP5+fJl?TL9+T}c5>a4O1M^k|cUB!cgOD9%%B0w$annAq(sa7T3TukckHoHkO+v?A&KhQoX5bOBFCTPdFm8qb@ES0rZ1MS~nT-R_<xkz62kqvuEm%4(*>#CKYYySW@FT9!@<Qg)JvI!HHYa9vrQ(oyk#p~=t(i4Ed{)LSST7Ti!V|Xi-bLOFylK$8u;?Ql@ucP{zWzg>d$0lCw|DM*o@Ims_3mUUNe92kOYVu^s>9+oDc9q6a|)6YwLZnXh-?VMOYyA^MBLu&qX4;wekeYuEdFXR)GHjeo|)6%edMZ{*p;*keOCW|3@q%RgEzrY+&9R$MCesiv6m;o(;yDj`Q#Fu9FN{9mjNpnZ=>@_>_5IF0auee9=}LzjgbnbU@1iL6=E`w512`W<irL9ZGT?fzb+5X2A@Vs=duWd@!dGeH9n{h>DLWD_XPg#G8n4_$f2@)Et^v27?ofGzpL*fP}=A{ac1h#rguAq>wVho(Kir<T51mHXz%Gb9nl!vXgis^uW8zOj>ktq-H9^i&E{Jc&0z&E-psQzH%ciR<oa`VLK?|qVoN=WQ&Q9Tz+kNX7LN8k?8x*p?6Rh0_N-1=o2I+v@@(CVb}{Um>M5^@2;v(la)`MbO!&T!YUB@4U4N_7Ug)s4Vl?wlugHm!sjryq{+c!2o{Vn8@tgW5RN0U&RtDl5Mm-?XbDZ4}*d$34$q<(6(`<VmDa39ypkUw+USB;QMM2cCV->*lLNM{ng8}B%1N7VFSnX()#fs;9aE)vhIExlMbXQtTSnmy7)@!?<)Yfv^u!p)z40Pm#R)%EgBe+pMYT*RHdtf08ux+}6C$&KE6#k=J-k0g(e6Mrv+2-(9zi+{Ue(hif+)^bH;}%(W-x7FxEjiR{%VM3r7p?Gbmx8hkC~vu!uy5BU#*d~vxX~Ew>NjR-jC6QQS95GxoHd>zdoB#7%(-C;I|wqWICt_BnR&^h+l$YPHOP7lR=_WKF+>xFncQo>dLirV9k`AvFSOy8uqCvw3^3r(eBJAWR&|;QMuI~)RB1ZRCkj$hkOBUwU%64r=K^3e=%IHPKM)&=?oKzhwyDNC=y-$8(#Ss-k61*NV_>C6K+MEE0yB0A?=*X0QGM!l%eCfPz_z%1arP^;iLLB4txALhXeqGfd}hNHEjbFdf&&AM`~b#4aCsU8Z2luQ9FlP}s6FD)k`gPr)YT@#QBE}DXf?m<wUM}_M;e|}Kws!^GM~iHpy%4>17_Cbx9bTR#aoyBW-qt9kQwr5<VPjK@wKUNzFo&*!@$|1oWvC$c`?38omgv>Cm{X#Xd#H4W<yq|QWo9J8>uAB2?q0WHwzbKIqfDODt2nF{`YlrTmj#4+-}NFaHG;39{(9v#cQquzrSZ1O%3(|xQkYX`g%S*EH|?oqLKg`^mpQjgoK4lRL|HM`KTU-rN*0NtSWwQr4vf`U&%&8CVB>;s}_2A@b@$1#kaA3KNRxKCiurw%r~X}nwY(|qD;;eYZOh}4(3Fv`b{)Z1l=P@*-kEqewHiWG4;o!^46gxksvC_j9-i?sU!~Q!U(fiqH;q=oeDaNF($(!`ZvDOfEV`AE9KI+vH0Fx*UC4n!_Z3u)4Z+d2#C?*z?CCfLWK&mJP$gPoVoVwSFdSuKrV8Y+Nf<1{Q^?OV45<2`3HkP!l`WVHY;U0QfzD*jMJW{YOo_GwA((*9Yu|Nh)?<(nscbxVfSaKDS)H3s#18>(3w5b%hR4pN+%B>t!m5WfwTlpup;Ic$ZipX_>5AY*?gF2kAuFMsg)e7dA!8gj}oh8J20wLQ?oY-^rH||bVNsP<QQ`GlB*f5cP4CetrGz{gGwze%`q(oYCm!1-e?OAW~-3$Q91AZr8);aNuBHMQj3X*G(T%(jDT)(AcY>VPAbPaeH#%dcnw4|(fpGQB+cD1l?8r?WyS{O!7SKjy>eMJV#E|GAVdc$O}70q!p+j0YzN+Aw8FP!RWL;@r!k5k;Yx7R(dppz@|v&!eH!yS-v4DsXpisi*4iB1FyZoKAOxkR=CqxE#}Ln&H&WsjDQ8{R0GMeqH$f8ZwpdS~i3qtx(~-Au5Ok)A#j9ZQ2oEZ4Tq}Bpxz+oHH0}%^MT0`+OMMqtSx$EteI*kAA*)p~-1UZGp+8xqA-DSk#7SL{)#wklVlt-S<hpg1LAD4mNZ3lEg~|hIb3uTLz}3NNO!=szo!_<$_jt|Uga^$g=m$8;IUldh+;mj=bWXy3+>I5OOEmhPXwueXX>6Op$zr9+Ey!YxLuZY6j)mh!s(TvYpkxEIFy#mUQbWWTAy`8x%5%fNWl^3+{?q~<ks<|>3Bavd;o5-Xw73d@pR5S8tT}JPDX$}RFH6<h>)&_w9wt?XtAVa3btd1+HU$_7?amT@aQohoMrU}fKJ*FR$MS77T3&UYq5#^=BQ_o~|Gd>sVix$NoTQGs)KUEymsilWXRO0=%_u;UDsVI|&)<|?0B?f)S5ubr_gEz=Bd129o_SciRo8_B;tfo^rQiQ{7O=2&pH@B!8=a_kR8YOatdk!e|GrKAZTnpLA6S|`*~3bj#Lz(sYi8Hf5Rg@RvqRIs+z~G9+?RVI*yoYdbStVE(H^DqSo*96#DyUuJy+O`&s#623euyRcV)jX_RbDlvqJB;W1+ft-s^?R54Fb!%x^P9>yB^Y9(l7&ZZIEd7naOkAAq5>E8+WV3nFyZGta$+SEJkT6YZNn6oQo9>|*bQ3|0iDWks{a+6R=*y>i&gvTrlIcbxE{y|85<*{IWte!5NY)B^kszc|p_Y!ns>ZZ}&KSS`jwYJFHt^9_Cn4QqXxdB6_bA)?q1ep>y)AZMD*-AclaWD<l$6Rp^5V(|c6rH*=K?ZgNo_Ng_!uX6J9mWjJ@VsMRzIA$*zB3%VBTp-cGS<i;nCeA3K&k5U}t01CA#}-bbO#X(ejGR5C5z)@|nZxJwaU(`kp|wt*Y;R?sH`LBkr&NhoVXO_do~yk6>@gRtUOWY$y+!l=+(t{KxnWEz9Jx3^sOot0w)kMBnSozMqL=oLc47i81H!mbFL@@IY(1b{>JACYx&=czp+Q~hzpafTZZ(}-`igU2<2HJ^>?j<p=>Y0S>vv`gYY-RTSDDq3vopX66O9`V2H1?|fHTO>C=Q$3017x7-Uym#arj8X*}n3NvwI8AM?1;k-4zY=<i`B;uk(%vS=t-Nmo`n@D{XRo_{}DoBsDwY56Cnj0aO*mm}CG~3-O4#ymo*wt$o(EI<&T@l7kHVPk5Ft2t(L?s~obT1Up9$0{5#NI=Mh|E_BGh+Nh;?5yNMDxSzNpZs0>8$(jQ%2U&54c3&r&-Ult4gjKRBYlGZCprQcyCJwR}is;r;9b~}Oqy$!4ZLNe!lmPof>W!F_YyxJ7ZZL(2%oj|ycXP$p^~Zzqw=5X85K^W8$Qq0av|A!;tQ_fFYC^bmdLC?}5SlG|_{ipkgw8=|$HF7KCH`aK^cV3g&VOr$%hB?|7LpANQ9&_su(C$oqy{Hr0W@tZBL>`5g;S=v0JhD!jgNqN3dm~g?Y=8d=lg$-!vGDC%C!r+sFn^pDx;&VA#<8-P;f2gVza7uSx<uNbGnZY7?El~CK3}kif^#*lHNu2$-b@-t`uMc9a4Gc111zBup$r{li5+MITvj)^&xsbG?w;92Ge%sYZ$j10}c%AVa3%2+c<t}#R{I`zQ77^hF?eeF|uNBK-w0dZ~e$m+rw|*1x_~>S*+1>9YvZj(1{nE?&lUuJ#Vr5gp9kZ!nlo=n{3pT9)Cs<Yg5B<G0uHD=Qi?3(_9MBV)7fmmT~mi(92W(=oa5jxqIv8G*)$akQcvu^Np>OTd<XH#t0H4oU#akUyN^T!GS9#h3Rf*B0p>iM{(vVU@jgY9{^jJIt;#b_BlbdA-n;-x}<1iO9<UiamAW0{?U|qGjpSKVk8$RhyP!wD?-i>aVOBu69vDjdP)p%wQm-DV_*-bo;BaafFq*%IaXT)`gn_;r{oZ^*?@2hRtML6Fa-oBG`?%l9m)Jn5~80fp{+u%1=#BoH-#3P*u@Q--67eb-ifqGD^k`3bhX7&kY{I42R`vBXc?$J)~oqW+HFJ6k1!CUY)&<B2WX1qQ!C~M(z}cW?+f&xmP=i1DZQwUV3dwXYAWp;%1hJ%UVQ{1KiDw#(fo>Xk+c|e4-TWkjs6%3Fis$ZxV`*uGzV0)at2l5eT?!1(c^KxEbf<iU7;9WCE)TehswjH5xmij?KW$|QXB%Y>P|ajwJ=@f1x0liKrq7^C;A*VkpEO}s@_7LXCZ<<q)kUt?+2Tv#LiWbVj2bw3fjRJK>SXRAl$v1q?&evsn9Vo4z{nj8$Y-;Jt&$y<uobai?uhG1PXn*yH?T9i{t^2)Kyc)%>j0e-y|V)_Nqm(G}-&cut@`f=r#X3Q^BAgE@7U(x{`kX=NB}oNN<7Z?4Dn+jv~WD7#ut;${4gWIUNIhSO_8XbPIi72nB)xNsOkX?>L2Mx(SPy5`yc#W84f;pPsfSEwL}pV)w(P$%`oeM&N~@s$Ls&zvI%ihCy30IYL6!4mBAXg{sPteikr+_8_tjYoiU4xPy-=YSKU?RwTt1M}+CJ&vbt6te%nod_gz{YL{jZJv|$N=*C6#)iNek6|+lep0_8OLs3N(9YtqyDO)U08WRRP>>X5Jk3k>Nl-#LpX_|oHK{&U%{&>CtzHzta)YSx7W^GW!C?__-x6lk$%p7X-vsDln$nVq)HGeXuU|7ef9u*s_j1|-Dpk!fH_Si70L9$(eM7mk*6-py$lq+3n2rd=hbh|JtTszedqt;Uko88sTrY{ctS(etZKa0~E^>=jNUx}PvhOWYTBVjY_QT-Jd<ddFFgf5s00L(fuWb!>tM@$3xm-M#%(6hjt(kO|WW1K%;kcQ^QI#p#L?IPouy^406?`E{{c5S%ptb9asoB|f}F5n90@<()1@%kLJOP~_?w>GiG3!=iwjR#y$=n4{d38_(HQy<ZczzpHoIg$2{ouJuL72~>z?>dAEyrbQe?oVKGV&v%{;rHj}t0Y&jMqztW0K8EbBPiRvcGAhE;JKn+;z7VqD;3B4c7kk%JvalVsHbqyirSPz8o?x9sZCb8tjn-Le%Mt8=LKjKir9bu(F<ImruD^WQlx`2xqXrWZi^!XD+xfL#Yll_P{Z)5FQbQ*NXv;(sUqp|2TXbt{{~<TEGd?`nqs4}$C(}YXJVsAsKQd@r3{4$7t_`*0VD#76cS{k8Vn+S9H6Uq#LtX>4zhlKi;IiK>Ox$gM3G1?&cOS{u5|rl96G!Q4P2@N`Q)H;X;J4))GGyNcpp|7BR?E;LXBA<vwl=ACEdij?u3^TwX(txxNWnqQS2-7218hotMh6FX3|5Z=<-4Q70M`P6FpO=?au1{)1v4zPogW+oqteok%?Yx`1a<${qu@-N+S6`n{K)sKM$6cfDeUuBTC?eh&YXuD(kSM+d-{K`S<!!$@0VX1j(hIA}mM*B~1tELO|dgVu@Ztd`;1OAr4T_*R6Jb6^3Y`Qv>dLsA*I<zkjH_Ymu@zp|dEQst|%l9nH!_fv%Zu(W8m*&ay;JYeOo9u!TK9u*G)@rxMK(oL{3vIe7cHMv*U_-mj6`F-EW0APSs<3_i!cziE^+Fwqt@xHbc#B?+FbV#t}*%Sojc9@B2&Vuth$u!I7nVNJ$0Vh}Edf7t!kyDm6K1t@FNi<Yt;b#s7?w<FA0B~UUUQi<9G$h0F5`RmH?MP)fMX0BR*?5F%f=tr?3a5HTdE%ckk-M`?ZP_L@OZk~;NxUL1Mk2jtOuQ19N6B?(#@==mBB$R!kjs8lgH()|FtO?bq6N+3p^M{AqA|pW;!2elj`rPL-p{fa;H_rOt-1MxsD@b7%evmZu{EnnXH8+N7FVU#-JzCzVQS}#Ebn*i|14Sta=53yGmoeet`FB1c;MnxtUtxP0WBnS_*iX#WrHz2yKXY0!Pa1_0gAlB#&npG!sF=!(5&n#_0WdkkfdZ4@zi+BGg*Fh@bflB?c|3bqsjjgB>uFI<Obqvp8r~%CN)g9hm9^N!mnr5;L~{sC!Vb8RXmb#UB^)g-kGZ2~<c17}l-z|;^n~U@bX!sE+%f3%`xb4HgLHC8k#GqrkSVqb+fxErxTu~zk?;n?HU_o1r!5!4XQ4T0{%#|hYJ}xw!F=%@3#`Uxx=7t|0uoZ#u`nsXqBv0n!-VA_8LlKa)MSJs|M4fajd?6CqL=~HOV!AR5u!+FOI~QchnyqT%|4YJ%C3*1Dx<UDE3ctGa<*C!p?S5{(r0ST<?Ij7v2uVS77M*XhZm^xc6fPNZfjB2YF`C_=2NCSl!Ub~aRh~l&lB7=UuN@(My5K2zsC#?OD{czv;bz`a?+DWd5Xd)hRdX*q0Iip<(i4_XW7^~o(VgXWlmSf)}0b-#1%?Je-*0ATX4HdjHCfQtvj6r-@&_Lw|9&lsY6&#Op)w&{mK%CYbFnb=u!yL)c^uEoA@NZmQyn+&VEh#1&yTP>!2~<ayV|NT3v}V>i=X=C6vxKN`h2^T>@)1YeE(S_ahmS;f4}x`dI`9m$^SZv{g9p7X46|{^S;Fr_HX{Lgd?)#HH@s(n$xB3@``qHMu@#etpkqeUgNu90?(?PZa(PK_S5x)36iS!|hM!l~HXgIz*h+mj4wUxrJdyzn%d$mvB2PD{^=YPlah;=Nb{X1sb}}l@r`zR?bdE4EcQ<zjr;EQ+4-hAT==G1WhRLCL&;58EHzqI3-k9&)s%3rH{gzFz7Hlvrp+@Pi*eKsY|K%nJ|gaQt=~rBH=WyO}AA3bJ1T3x2A1(yREihKpl|t@m!7;h2Qnj4{M!o&**!D50Rxlfxf6_?|M04>kYs5ss>z?M$io9pG*=yG%-G0oD3*d`(!FvuCTgVL1+kCIh?|PA2{`qAa0{lLO*8us)i}CO(q545_Xt4;NNVgeWG_Meq#J~fk|r(4tvk+Y;9j#jM_8D9%W@godG(*B&$vsKBKe}uH`{UU(jS|i1rfV49v9@d>#5;<Msnqm)boEW8(PWMCDIdSJBc|;6RLo_1}9hV{0wY#A>?39G1S<iB12d)32=Y=H%1gV^2S`EuXKax%2BI2?@@|$FU^F@QPJLwuuZMGyYmpDH{bzTD{?TAqQ?#&6<@D>y24>Wiy?tz}P**j0$=o;|$Z@nqGO37x%u1&|D;tMqS8^V+i6W#if0$%VTHb(8|<3s6qs&gW4gH%y#jT>P9MeU#2l!ku)4y(~uSIM}LkGD?^U#$Yd=}T*L{MW*@+!D-z@>7Jy*e(3gB%{f6%=>HwN|@X?71$U@G*DS&cFfXsq)wB9wRNpNtYB|74n2hpVgXv?*+6t8)bqbx~ZBGv$KAAkH-tdj&^-VDw&)$j-H`zWE9IYDVOi1X@nMQn-8(3iqhaVR;p!0kQ7k)BXeT#v=+i+$Vn#Olxbt%0fM85Iqd+_v;lIm|J}qhOF-C!-Q%2iIrdn%V-oJ1q!M#kuQMm*;yDS9#lIC0fHaf3H5?##1_;7r$fU*{)|U4>e7e%xA`Ud_z7<7VjdA)koC?2uinEYPx;6zM<_AQ%GA|z%qpGM{^|A)1!r(8TS`~6*(+PO8u^oap${t3ShhN9TMkm*OnTcrOU)ZR0TRth)*;=CqTwh6_weJYpm!$X|F8`M=B-54&p2bbfn;}EqR%eVL*hjH(G;09TjZ!nBYEEmZYE@AD%nTXh^go8e)UnPYYm}|6Z~R(^J@hXkUN85baGN?ac;_wWV}UCQkprSAjsZ^v-S$-xqsq5_5&7?}<`hFK*bqC2l=1JU10TIY%A2vk<u8o%+CmMq1Mg{Yrx`jn21D(7=H1fLmZ>2;&5nKSKlla&GyHASHT=PnlDrtrxYTxxSwe6bqDJdDVaJ&0SbnnIC8zusEUrN&F4|S&Ss<Cixgj*Z~ztg|dPOJ)b6ucxzl?16X3%&{o7T)H=C^F5px4kVbHD=x_aE`U(Qj+|OgVBXz=QuIz^ju30-qnw2ISvbMJ9x<K3?uxmUCr1l6cLUU8n_3DxqWEjy-A;av^)g;Y+`-hHu&ehV$Iay)hKkAEkPYfgCe4LfGY(EV}!E$H!A`}h}W;k>Go&0CsRG8sU7JO0O<cc8!OtByQUUaS5`|~n8oc)=IGvq8gtyIQj9_c%cK22DJfqYNjVkbIKEiLddcmT;8H)!RdkU*j_nVdrvb<qz0*s-}l#t+BV+hl%|o-E$gX&wfhHF+lJ)pOCAkoxfpR9~J+%6JD=<bXb#=O-d7JciC|^I%p#ZZonx@4rcD1Uj3s{vdkln>EqrwOJ6zF0U0=C7WweggCVv3&Uj!fj8-qSpvCyWLd5(7+AAg1~J5?jaR;ukqD^K&2xtN%(c7Ulrx+kCj4M5r3>%yFfQZhS#Ik&ERwCroNuHdxlvP6_RA4G5mzlG(&V^)P+YINtbiNXffzE7#RZqx?#S|+m7wNP$Ve2)_eJuiLZf<}+z=06A;SgP3u^O8o5)}?kP$L$z#?_4xR>RaIR&-0x@A&hl@OTD;DiI&)IeSJ;<_nhQlGTN8N#N2IUP8bhooxSxik%rgk5v!IU=`LVQxTTYy{^N5bi-*;YH7FCCfoJew`qaZ`}Ti)*A^KV5GS>H6xpt-83&+k06hrjF-&Z9PwNfr-PecKVkM45uaPGwhv6KAEbZ~JeX1+gFGL^YMt&mvWq#QyU-+=3=M`p41<gd9i%peF9y^m_n|m#C+UUAWE9hd-i^{cN(O0@rHC+KENiBd=nOETn~@2M33RZat&v0sCm1qc9-tQ0RS*0abxfCSr#V+*!{OX0Hi}wo(FtZic8v5d5gcCZNcW^dAqdY>7W-Mzh6uY{l`GlGz*k#}GE2CE{V)v8iOuEOOZjSaci*@A+I`Hk4&_jcNrRx-IEJ*5riNx@4a?Xm<VoN{3iRXfgFg-QcE{1+BJ6T1DZwoX-z-{<pRePLPJVL;DNWZJrSd`QZ6N*Fhu`w#GhmzQ+2D|QXQ)OzH8vwVHJj7IOaX+nO1#7%j|6g^N`jW>6%>;>ZXzm)rHo*zKZFrw2LL`bWo=UAsT}~2-Jr;@$Z;&zki+=i4ueWL=|6!MfS6Qg!tIB1ltw!p)gYTAeI{(^;-pM|a}K4u)abMX^%K~$g{AgN-p1^^<jJpXH&3^qAJOGrG9OxA67_~}LR5LoByFtwP)X@z5{6vD=aD;0Kfy6A1#2q>eCz}eSS{24wLaqpeGfIp&?zQl(VC+u%UxN;+B_Duj`7Bm<h}={bAj4H3kUR?hqvu=bta-icL-J|^Nz@Gmk8Jf`(REUwww6QmK1#Lp<Now{|i0ey1>fY?E@}n7!UCNCo>nlsjBQJzi0n5jJxPs9>JJrA{E%Pb&E6=%T$CHmIVZ!un$Q8&THW}v&{ViWetv1xcvmv=Vqd4!0U#r>^dze98spjIVN>!*~JLyPE^>(i7!HXlT)?!&6TlzbJ^fQtnRIv=C>vfEDnB1PMJ{wPuj2v&J7Q1Jxa5lgoAt8EbU`uws4=cOOcBu3IQ?vF;QXR%77<ypp%0g?asrs{imP}lbRKxHv`E+nlb>G?hN%{Kq|te$!G5klOqZ?Pj-fj5Qr>=2zIiV%M&&u8n%Heuj*hE#p$4ZX8hZAfj_b(KasC$8CKS)bDeDCAUV$&OQN?dX-SlCbKYw>=pptP<Jaywj$X7K2nMCeq=OB7FBk0vUFPn$S+SJO7=I$)$R){%`Hdw?430T8=gggXBnB;dgn*gw(Kl#hyJ&BUCV2W%`R0)Udk_kvCL6{xXDy;;{`!X@AYTgK6|}Ln0^)ZoAxIIbDiye^P*X<jLN8^}%RVMfof+ez60qgJr0@%(VcK)+%LBGna<wTG@S<cA231FrW|5`a@lv<U|0J3h7Ig=(!z`N9<;n->g-QW^{fS)ME9Cy4j<Hk31PC)mIsELvM{hjQ60~^+fS3Y=`=#DVaS_?vAp7<QGJA&^gWl*RqLI48*WY&&0p-))E|vVA!7gz5$!c5PwnT*nx$3bE(JV+>y1e3G8eck(DVgct39TNeSj@#ZclK4S9q*P)a<Y=LC;-iIP#!X&{u9~z<W<t_$NVawB?Nxdgcxr<0{nh1-~lF#C`GO=nTDw-fE?uL7$xB14K8l|33*<K0NfmXAos0~zF0DcW*o-#p6o)pk1`rOh|S*3EuMFN)>GoGPGkv=-ON#91j(&-3L003%#9Kmrr69$X%)+Yc4Ur?2_)!8a0tpgD>B!m!uYTHhGw>LX_KbeoH=ZLMNYa$S;;SNL0fi#$lz<Zv<3+nZ++ZLIZuZ8+GszBWsp8_?$lv-se!a}CLm6@)ckTy>jyrmXeuR-R!a9ek`sqKj3-RgD0)JU#mif^<#*`xz5eVtUmw-^d2Il4RA4UqMXL1{AJ78r_-!nn=PU)FGi-3FBI36*tGZV)WDjN4(%+0R`*tWdI`sa}&ovn#(;K^l=MX7Q-5PU+c;<5*cgD&x_*ZIiWsObaWP&&4obA1$K6svquj6ph>GjVgyN_DC)=QO1R%|{1&aNmGZ`nQX_dWY)#mBHKFfhHnD6PqX$>G-xj9h&)=chh{u4SY0$#4S`*;E5AV%b%YA&zUna)QUpHsj3)=MvvKS-{&E`xozysanWE<M?tBIUh&&zD=%nWp$LJJtAo%1S9KB2@Q=wT0|2Qroth`ekO#FaNe?WsXj^iubYHU$h|`8>xxf`ReZvQbU^mdaiS=f#AJCF+gDm>Ggl#VZ`mBuopbW-hQBE1<>*j1P}%#%Mb2Nl&52w<ee_{_mqUjQUH4x_s?-B-8rwwfA`|+BXy&le8~GN#6BNJPdh7sjlSqMCQqUd?a+U;LFyx3D5b7Y`GXyY1P)vGpWoJ@W2WcoLC5|i5VtBBdkZLQvI$1oWGZ5nD6iVDA0sc(0L}r5@p*2C@`zCVyJt{3+Mqh0uIy7H?!{AiJM>cGO!WC-u<F$02nJxo_8?=&(1Y8r}N!Jiij!`9Gn%vWU4)#-My4h?O-HA2-C90C3F>a2t{zi!X@wZ`*RS$q^!F$feXXlTovvF=R8i6({b{`R)XI<;mqAH<?UrwW-WBDy(u8mN4(l_AjntF8+CQ)ivBZhM!C)y#5Q1M~O##+Zf@7lxt{IwnVJXn){+KIB|mnMGc;VVLsyfl<or3IcNnNL+b77V%T`1l^+#Z&trjp$=NEo$k#a8I!0^Xp2R3abSE7o?b}1=>Ilptc!_*r|<mZHBV`CHFqf%p^U{Rxb(0S97XgA|nc5kycxK+qUM@3T)mAGfBG-4y<f?R*-jv<F&)J#50Y(yG`exneczS$rU6}xk%*<xaq6Pz+;pj5R7LVu#Of5lL6t3CV%Mv0KH6*zWj@x-cfBHNWLieCo<4_i8nx+Fa8>FQZ3&3?|&s?>MX7<VlJ-&-Z9j-1%6t&#V9DIhf8+pAjr64XSLbTbjr4UfHrHR46DHaAq8b2MYA4T#~GUIa<Qgeg|~tni?Opy0T0akjBFne6s($SPxX_~nr?nNZ>W$QKnJ2}72Z26D#*=#z4a-U(+z=u8xx)r3tls9w>G(zj&l(5B9pdY$!TI|4wsH)7haE3|HyGPBEdYg%k7mI9bHb!K463_0&1L$8#EAUhVuXb0000+Xrup#`7uWBLA8K?c2!FkR>5lC{sS(TTE)v15}E81rtFrHrmCs~L4mmerU9)13hK>DMcc^zo|z2vq6oB}@R+S^U~J8%DIaFg#A}IZGEy4d*(a&$6;;XjFq#?8hTYdkeZvKW5YGGTQ%xq4r-4Z6`eTk_t--IZsZ5$7c4Nswq)BqtO{B(~7W3}V=dfEJ#O?m8Pvro_coKs|kbKRA2NuILOfbwsLkZ>64D7G51HDauc2`FU0Jv+i>3-N+OUn8j)||dN|IwBV3+sS&*S#I#PE?0rvH%vy1yq6K1mFU=Z46MO0FJ}>b>6N*FYv&iI_!Qh(eq`cqA1TVB)?S}3;|A9%!9;%!CB1bRz8yBj53JQa9qO*q4PWgBUreyXM)Sk+|V6HJ9!xm5)Jl3?#(uCzGTG$-++7t5fy-a-mrvXRhRo%MdhwzQIte8pqgaroGKp8k9LTPs^NQ6RSM!eokHnmf?Xsgkp?H+1XfF0;<`1^$|jjvAala_5!#YlNp7v0avoe7T}lg45Dn3=sv3$lsuj#ko`|<V!1!d+3x|6XOcF34Sa4`gY=+idVXYn=ztHD=8m3Icffi>wPAw1%1oAJ3hlzwS%nl!O5PEKLU0ZZx;UpKD1k!Q)(7${RTF%BL<*N@rh0nX|{<rU&^PCX95eTreLJk8XD^RaJO8WfW!>r4&HVh+t8g{IyZmClk;e>utf6y;_L3wn2#~S(?wa@hGn0Yqz$Bj8@6^-kPK^rh>Vl8%9H`4k?S2U+NbjdfRgq-)*{UA%WkuOp!`(u50+J{|@j<x53<k-IH(3xZ0#=+w0ororAvsm0kpR;#}BfFNdcO}P3Z?rzqnT+j$Fw@x}*U|AGW-8{fm?@Y=Tw^Vs$vFK**ROPlX)p~JzyfK=?wyhnMeQAm7=$!9K@$yz5+PLW4+O^GL3-LCSrIRI&^$Xvp)~i~LJYy_%^UM<ARx5<M6i4iH-+Sr9!pYVO{*m9+DX+yijbHaYc#fqZWasI5%*^=Ab6p?#T0c<(_O4-nkLs3gJRIv@I|63#-lmVuG1v>;zh6^-_ObaCJt7R;>#RE-n~^rLq(dSvbdQY&Ve<wp`n5IPFVBA`CZdAO{>!V{xBGD4WN%cX+linPP}|1&^O=)5hGd`ds{?fNF?#~l<d5Y;7RMla4cW4;n#JMxDXv(2nZb*qq|L^?}5-k6v5h*#bUZ5lKxN@`*W@k(+9D&zD@^g%x<>`Z+{W{>nO4@YU!<fE=j*sEgehU3Y_B($C}Xlo3${yLdsVlo$Gf82p1Rm4Frdyf-neG)zGMJXfDer8~Ba+Gffc-ZdwCT_VHrC^>PZX7bo;ZLD3GQMI)?`&G{Nq0E88;!fp2l5qo$mcqxv!@og4op)?YS*d`MBHZ=~`#<APFfuk??Lu%=9B}-o(9Wn4ZDCzj#pGz*}5uk>GBRDib5gs1t8WY5Ac*E<GhLYF1BGH$Jij$C}%fc}bMU`vHQ6{nb&r0+mc2q(N6q6z*p7?<^{)a7=hlj-DPCPCT=J9x}XHP>eQ#U(Q)5Po)NU%e9Jh`KHZ7yu<ix3P?4HxEsXY1;k!i9@))AYO}6Xi0vnv!^hf;F-_Zu}-z=nBv0xYb>izLj2FRStG32m@r&>lbu(vGU$t&fpR4Oo!eOJT8w1v!F~!Xx6anPjr?zp7FV61y)1qcWPMt%`iuo%esXAJhY%)l_B)_IFvo^?>#pPvQGIfojUwa`Blz#=YLXZUs?&NTL|mdht;7RB5M72I_H}*Qs~S&sZ$8+d?}@4sibWk>&zIb!zg1%mlW2Q@VnYs<-fGF`a|h>h0e={V`sbLjz1fnXs18=AEC=yt8K3}LW!2M+8U!rI_ukriNt*?Bc&gGdIu5f;TuXgIN<W}sg=>=i_>}gyf0Q>$AvHo7C7<eJJHIIPIQ<`>!dQqhtYbyltXlHUuR*hxRq+cI)OWZJK;&V!Wa%q<W7_5Qo&%Ng0g2pXu^_a3pd`0<~_cU3Z=3vKw2UDoZ&EO*p-5Xfd<~`&5_8&k;P$Q7&y9nRVo%sRW){0f~nogWZ`ycomN6;%r^aoeecAx3t5pF^L(IZt&h-R@72_*s+t;8Z=ILUE@R_u+_~!&Rd1KFubIyq`JVsnH_jVa9rL{KX&l$w)#;lIa-<`!nU3%M>~izeT1s8J#tmEyX{f7zA&`SA2#&JQalXMAl+>ZACps<eg13SPFf815czmMy*jik<K(H<Y8+7#GvYtXfKtvS&nFpwJnAxq80D^!3qc8v<AdraU@qj!ckpv}9KXjpo63WlSNCd`!U<wHln9+zb3KS6-ff4`-5da3W18Hqd+0n58hK|8#>frAUyF_Ox46U~y);>WqL^mF0shUVGq2K&g*8ZisfI<_-9Iu=|h{2J0WlAK5w}*14FP3j%uX%ykD!iqh*90LEObnx*D1ksO_k#6$PJRPf;dInu#vac9qD<k1{2M}ZsV_Vqy!Uv^4d?$|Ci0vN`G1judgFL55jHKQrXlG~m2MY)EAWNTV_3k>Q9AMwwN<#ZrvK&P{bcPmwC7NJFMD$5`G-MMJ5*JT1~DTBF{ZB%V=^9VMR)06>!L+XrHLzRHkXiqHK}n(#PuZ4ihHr*1;5W$l%HU($*DZ-Gwjv9U31WOrs&;&?e^+(vh@51HVp6nPOAma#Cxd2Pgc6k>KsbKp>igMr}0pW_|2#y%^e4H9Ns2iDD<Gyzv`Kcdd@h=vdG^{dc;#IvA{x}Qa0L-_3Os;nvGdSSjReNkPmjE&wvdT2qKPl;76a~z|<B3+7Fl%7!y5K5zDR2m&iFQArp_}ZCaWp<mXjR((3zBc}q=t*Mn}D3>b=DszBa!E<Mi$jZ*T&@0DIC%B^4_#~%~XpEX*+vPhLIfszp(40X}&JqG>${!ulaQUY&IrlLpswhi(mGYDQ9e+lW2ghvcRjr1I%VM0Mx`bHDeDj2YfWS2k+X4g}aF#1gms&0gEh}EL1e*tp@hXAkrDR$;QsRhbF6CZ8mOq`=DANs{^0qaM;F=}?=*W%!Bh02|+SP9(hF~K)NnXW;c9o%^@gZE4QA)F~^2&f8DZAQ{z@9bz6>3iYKfl3n;^YBWYK}0fX>1ka%WJ>e!S$*qnPgiAj*>m@MrV@*JA)eMHBWeXzhiItg)691Op{5tYbWn~g0sp4cZ(mjvFggkM%cgtCnA|=>h4>W{pTIAFsYHc^!Kq>4qM$sL#ih-?N5tKqD+Th$-OJmq{0h1#Ne|HpLdko?%76J*L2uZKo*jTLXseQbTTJTkVp`=KeGR~huCu=iMYLiuuV!P4qRNyGyKzzai6$4+NUUJ;0f%H$mO~8`w@REmP05;E#m%_@*=Hv9xJQhY9Mm$xH6W?Z>52UoC6nTPH2FroVXO|&`3&BhPpYWzp=|Sj8OwjlKJFI^rSCc<wzjcFiLRMOCVmk_X}kjezz1zVp3{AAAS4G#P-nH+xk8e{e*%PsqK*ipOHU;vn!FQkWyYMMiS!a1nzuH8gq*Yu9uE_jtF9B$*oO5sX%t<;I=|Gg3}6^L6_T6GGt&#fGyagOTp;GstFIMdOO1}f0jsK8vst*;FqoglMUoYt`fXc2He|<pE${ABT4F1Yhz)r@aAbWlaCj!6BS@M@f3lU+nsq~i%NwRh-zPHee%%t{?N2%2#vkAk212F2#792cFYaI|lMNdOaB~SDzCy0e5$gTF%bMak<>-c`c||q=JY<z^O=@`HEc`HDm?2GyDs(>!ub?{#?A~joJBOIstMbeBSbyGDnb%C1K>VmF2)CsYz2IXpeH175x)+i_XnfMQFvwWC5{o!uAj!@86l-xgkOMoJpAfZ9=O%~3TZGzZ!q8+f=dQ!}4%m1`KGeUb16H#<^Ej!F!J$J$`Ww1@&qa!#+^cjv8J3wd<}6H7;w+GdVqx)J?4v4%@Lv(kp7xM*1VNlZngMVO^_&yah&dI~IrGHvv<MeS^1sC1x_HD1#cRf)qR3{4_eP5OSPmw&09#s8vDMb;sHrwZ<8xp_w5d<>qSPE>>pEL;5WWMPW_Ujcbl_RGRUad_q1S05DfZ@U#E82NK#>zRW-PQ*y23km=N*_kW?ZURbP1&(C!2-t(C#cyir>NGo6uY-(X*?B4@{WBYQCyZu&+{oR*D=kOlVXZQa4Wob>+@Au8?S;b!6*c;~7En3hxYB)ls0GU=em=e^1O6bAa@ovnd2AbL&oSvRC;CCwek%^&D|qK>OW(#IsKJu$Xk68`RX18Uv41hdz-i>j@MLTxfRW$iKtKx!PX+IFbW9n?QSZYyhJb^VGiF#;k-E0Fr1!9V%^`ENYpuz=NrkD3ym)D+7erBJvO=8c7U|WKnb?s-{_4Y`17V!73eUS{I8rns*^~r4nHqjGApVyyJ+JKsec*1sh2Nf1gP@reZHBm6B~KbWhIi4#=@{sW=!!mCrD9d@9lLd#w_1fii{UDRcT#%Isx!>JZ;$zKY&?$M->fF%OwgP|Do^3~ysZluNtEqq!8dM@?USIt29acTps)<a3U`;uiYIAH;~NcyB=q!>o9oy`EI1NEYy+p|3l{0b-$$d~t(ZU|!A~PW}1(a5@?@Y9)&7pif#k8>jP#(%D!s*<uMyOZKP8>jxc3`qx`rY^j`qm2USSJ%_YGVjkc}Y`1}7h1t<@Gb*1OMvbFvH(<{tnhU&nBix66t!`M~?OZo{+D^5X#G!$6rAl8JES-_xY7d(<cyy2YmVL9mT>J<wq4McsuNgsbfoUTxD%ilD5^&@l&%<pj^_CF;>@P6^CRNw3p!x18pGWRMeLejr%wa2!W^ooZ#{UU0YCKo^$o{Z&$u}#N&g=ZmtzfRrlyZ;3e=;Y_D2AAL&G(J`mS})W^n!Tjx6R5~B=-{npf(U&4g@H;)eftPCSwFC>}xp<XglEss2{I#zeZ#AbE6mI3qhflLj<GMPt9XeLs(6yc~f|VZ<J842{zU|#{~>Kh>v(<mK3-k<Z}vM2&kkKJ?xIfUH{NNrmbds48YT6aD>1p+SuZkslWFA;|js(IWnLiGa7fL_qiSIshlAz%)~53`7IPv2e>;$@zn*m)C)<oe9?TLBXm$#Ym+XT>_0{wk<rQ{r)A_^Aya+(w4hQ{9r<w)e7Sk8yw3{Qih>r5g{hzg9I{LK3VV>k!p_skk?hwXbcEIDAfby&n$qF_XThc<dJHHtznTHG>nz+DjE44C(m*7S&P>!Z5SaVKHACk!5b$~if`NiZ4Hpbl|EV+TD257htD*$Gbh;Lk$tUp(exF`<e>G@ESJ-w~tSmm`8e4Xfm*Tc;c}TD*6sC+lndu0Tz_2#;m%djJU8Rif#LQ%dFodLII9^UW3dLO}u<DNE+914^U%Dh>znDKT0R`q2M<LT>4AE`F+ZyLcu!7VYaJ6lv;T`78a#6SO#ANy?w*xVbl-MuI$+;tQ<1?`2C?}MD^g|sJW5%Y`^8PUe$fMx=W|IXynC~IVw+St}oTtRC26l(8dF&n@Tin#GLe_k`x_dz)C<Yt_riIoogjqyy`!}DSj-9~y<m?o}g@>a25$<MrZ5Zplepp+H79356oTU+>qeI2qa$Q^C$7D<ibq@m2Ajt<r^))+Xq{ZsdQ?4YzB~Z^LgG7Ds0uTRMH_|=H=$r|oI=O&J+HD}Q*Jv~5C}{!Ayk^691>dBol}6Nimv(yN-Q~y&xaUNB(VMyA!dQAevBuCp8oW`alv2_vFOG{JSSWz941CEO$rKGJlt$vLi#l=Z(mnCkq!>Mrc$R?I-u(J3XCF)62BKDM6Gq$*_WG+AZaOI;D%|Lm_nvNp?%?u@i-2G^pR>!4ixt1To@eb~2~9;chWoDkZe@A<*jisYcO)%E3w!2KK3yDy>sl~bu|5)jrC3qXQamI;=zK%FL%E1tV{R|-S0t@gyR-QQgK&rWQL|v;;blVweztgX1SdX9h#K8T^voVMyN}%kyLS)viC}vstb}(PpSu`}kn^UY6}hK_@{W2lIJvgEB>fYp?W{_v^6B+;7hQD6Xe0>;oyr7+@<qK93L^X9i!S5bmciQ8!8!xAj-##wbpc7)QoxI^NY%kQ)N!)upgI7}1-JwkPAEBGI9&`ZI#ftacKRzvX#oGN0!gnoaMR!67J#}0pB3_08}zp79>}4I#cq)CV1QQFP2nAj!Xmw_*UMo(Hbd1j%*Ik>z=|zKsc%WIbDam2V9(~=pE1&76faiQIgmn|VWKi3chiYc(^yEX7lHZ)tu<mSYN!!PG@s&vCSqlI1Wo<$4j2J_aenC<NK~$~lS=x2wa$_38X>;?L6Xd&^*AZ5$aoAN@53p_z-W|2_3%nNEJ;LR%F`6qFl}!*ebH&N=eWBh9<Ln2F+Gl}fT@u+bA_Z~oHGZBw6K7u1X<P6L5r`>8F63;a=C^-XfaFY0H)j;qy_EK90LoV?eaNYS{KD=d&JN*`jTDm4Ef*C>MxAXO^W|}Hjq(OlA9=dH4)?`lm!X;cVQ6qTP9><APzKS11baF1D7wF&@P`5=pzd}MMf%u$@Z|z@$+Bg1Mbri*gJCw#`LXa3J)OM$EC)evDhN5{Fck}`YGx*VoNMh-WL{!c)cU*K_SthlM3ou_dt4yAITy7C+Cy4=>#Y<<bncZ31gTCNv&cXCtDp9Yf`h}*|)xM>D7U?qnSb;r*pd)QCY}TeD_0|w9OIKrIuu6pKlo+%-J`aK9ev{_QmGjv$MV+Rct1mOa17^SoNwr8EZeat3HS;m)TJ)*ew2v3^teA9AV)e(Q$XZX0>_}(E^BR`~|wE<-qwYMnG@a3UhWFL@^BjOQ2e*04k#H(+hGD)=fj-tRZDmK&>yRX`JMY_g$Z`ZSvI@q%FpH8_kQ%!bSoG_Ly=^0iJ1$OTq~(6ml>jq@z@AjmtjK#Ey1m!-^!IOVk8HX7Q?wfUhr)L|BpQcyD?T9xrW9mh!Su34nn>i2g&lrpmpxQ|<XB47_M8*!*GB`8R+0{TCgUZ{mfBT#4ECNnVygVvg|f-jC^w5I}G`P0c2Pllx@~jC~O#L|;&q7UzdW4MhY5P{MWZLIC}7W?_T^`4AdnlY|s~iLjSI!lVqj*!rMib+As_8R?O|Y5{(s<t&{Q(2232ngonjz9KDdFm8l~8@>@dv8cpafwR@-clU2v-hyEzkpr9t@0>snv1cp6SJ#d(9nOAg=%5{Rd&a3op4?S6s&^Ycn^#j$a$?S2U;-R<nY;18GhvO)bi5q>sw--Yh-}(@T`!ycYO>Tt%^m=;@m;T&9B#+@{j6oAVzqiAKe3%)!r`}(IHO!vlm?8i^c2h&Fj0ZH#t8<5<J`gXiUk<%YIs^ndoe+h298;h&6Mj6T=DY|A89dP5X_XEND<(W?j%vR&S?!Bq8g>F&^<R|kc|C6(UlbdZKm>&MLE3fIGfu?MZoPYYaH-FOLmH~8bmk=3#fb#;**yKmXYMIjErOo)kIeKYMeSNVO*>_+^aO(ux*e>L|yV}KHESx$#u{&RnT=3qZX<N<K!AutQ%-1K{8=Pg274c|Ct<`QsL7T1%BOFo|qX7{Y4<Oi;~LanrZ_IU{hzzI2#|F(#yEm6w(1h4h=jTG)`%~vh@QhdtP}9_=amFfyIi#OYjud$KEUx;|2*J4K2)g7?jR@Q2!UB83{EutFxI5LuS)9b{1<d6YT7GYPq;`_3%o+0ck}cRPrkib%`1#L;mdt5G_(oli5ahC)zdOSF@6}r3O@!85EpYgr+Id5_jE<;`Z|s`0HYUplkOL%j0M0@*w|~_|wxl(@UnNSe?KXJ2wHbFaXwJ33YcS?ul*=ZuEue2G$5wP`JGi%%Jt%x*9VO@NVNKFz8+2>HmoLLoNDT)=cuDg0y44g~5)PwP*OD`#X5So)D-QHo!PLk4j^$VJc*k5)b;b{9^H)a@^DOATgs+SW*kLN0`axtZyP{B?MRD#Iph4=s}u4e_`U#+_4Bihh*V$B$>qa19uvFSb@b!uWCvorzS@U=Y$JGWbFB*A>uGnZVIe`vR$GbXRdR<e>-(N!GFPiGy>%)ex`i7k^E5%?~m8)rNeKIWxDj#1QUX9lt~S=>+ork|JyC?x`634SB^=zAEf*g!W(~Euk6GI%;i(3qi(RxHnc0P%OD#%$L+%VLq!u?q>yqpyou4!KxVxkF6arzw`cL5M2o)D&zauNrUcu^-fS-By_2}=Yn@?K;K+TZ(uu_AcCXnauiZO~$I<S+azsL3St$$w$38QHo5ANeC*Kh(*F^Nr8@ct&#;oO%d-BUJLG^O8BmOh1vY6mo-Bv-udd9NTf-5KrgLk}2AGI5tQG;j6?rr%MXhCNPDtf3iw4E`xqmsmGVX3U|d~F&k1Iw5!X_h<Q$r2A{R&#qj%3%l00e!`|YF3_cgpu~@qMEPmMb2?A^(bAO{t+IPC?wC~G3rp0ZftXTKHNS-6yK$TxhuXHRKG{yS;L^YztNT<!o+v(c(kX&>>P`6y907)`09(DjjI7Y!lX7mUP`F+|La@zub6eF580MQFdoSlts%YSdx0<NbD>O7M0ThR%UJR0`XcJfi{|<cOz2jGk1-^jUo>RDTYelD`Y#vR0B%%o)075Ln?fA@Uyl5TI7r3-`hh>>yI7{PM2XIV$0aZ{Z4`Au7!a)htw><Q7SBM#=iEjiT1=M^AQ7ckEKzV{lLqf7Kj%+i!*jT7z2z<ddf)4afNdZdJ-w^djdJ>*ZX!I@iaKw8ZA98xVIXu&t3xUfGX0X+%F%W6JBGIZ@u*h7+$2YxXm_tEH;<xn$Wu*53STJeIs+_bF|!^tf~{}eQ63rT&^{@s3ahbiYT~0|qBZpY1l1#`;jE9Gp(eqAgU7Pmn9CUrF7T*%hv}aZ*c6NIYvSDy<Eh?9gt;>1S2A}zAM{CDq5~oz@;A}Em&1_8J((+Nfa?RmG&WM$yUZN*b@3Y0nm)1Wi%Jl7a^g^7PNZ<u8YPB*7Ph@EdCguyn`$&L)D&BYQOF}m(X`5b&Ya`K4bIF1;6?(0W7wo}dj6!x4sh*R=C$H<$ct}Wg3GAdv`&N~9)OQxGUpQzu0+uBHJV}9_L)%)=1@g1SY(1*b3=9|7NY|d-*~p-33H<nQn$Ddh^@1gB?{8TBFBkk_QCP3N^+(v_eD}-_&kLmwSlLj!JidF*#2faPQ_Bdu_FV_^N66E`H`FBJt#vF1~OuK0$#DmF2=UF4fv})!Z(+7k3xzuJuwc!bg&}ON^j-IR0Z>8kYa2SpB&yM|NlOwCZfnIOzkF$XUWN3FC8p@#6{CT0oP6aK#+-v6kLd=<5WI{jjlRGV6S)Zs}&_JiVadILmjK2@i>>U+nX#<2yKOM;v}){T2q>@=Pm)(c@v04ZHZ>yUhH0iE4q+QPjR8oPJ`u|{)=i8$GH=^F58nl^>M!dM}UP(K{Z1t0!-l+Z5V@GC|iEEQi)aRp}U!fxW+)DgPG3^kO-#=B;9nIK#nSr5Eofpp$I6Dcea^w6BS(uKO%DfD2m+YtAvo=JkQObsQPr84K*Yds<8F?l<_~f#cVRl4VuhhkftGqMYx0Fkb8KW0Qnj%N-&{lPu}cCo#w%Gr@Gu*Jd&iZt&wiAEZyIo#wS;)wM12((3Nb%a>$CE+z5~+&H`G^vTVJ<%8GX%_u2FEB)NzHE!X0}h_UMu*jkT}rI5gI`ID-mK9yQ`$n9KW)nKM2*3;N|B~-uz=UV8=XxdH=BTbrD$PC0@avn-i|HXvDM)B(bHDw}$596V;P;R=K+9MK`FOG`pl(6mofi~anz`NFn0JLa>?|Un0_q5#MZp{F(Z35IAh+HY<5x~ls3=#Zha&m-UQG%!Y9r2`?JXAvW<<>!*+y#i9Fnfr&GvZZ=`(nAsLKV;#zlL^MQ2T=lQ^8U((Yp+oC<r*yih{nNn#^sS?@R`7CI9IwLJlyj7suD{l-aW2kw?*vpGHu*p2~G_-|iPBu7&GO4r&-~$hNZ_AY<B}q%^B%LSu4h?dlK(7=GUQK7K@8c&thuS~_o@2eNed@5g|+(+7!<NVa8fSZzna6TmcnZ)ax=k3|!r?nM$ExMv9?daF2oAzK<7QJ&q?PZ-i?sB43?(;QlTWx#6uV%|^&VO%%}B3BS+Oc{%KjKp{Za|VLnU~cM;HO!(V|IRgZZ3=8iBQ0_23q*1n;ImYliJQ!j`?UjFR|VoodBG!v&X%G?weYi>ho0}<4ogMB3P0bdpA+%VNSmCBsuXl||BftMcCZEj8O^;}@+r`OuFc8+JaCoDjvM?d-e5hvB*2TXw}S$d9USm>n^JU4Q|$>Woe|Lk-$4i#8o|C|ZoFbe#irlMs{dG<9iHCq$Z%L>b({bMQ)v}s1V8qJXSS#_S_AI+ry(O7IyyCbp>u3a(myywKk#78@*s8@Tk^=o>xgcP2r3a>XtM+aldENllS3C00w2uyrS~f5NI18I6bkFYn#pMNH&*<1n2%4%k8`Vv07_aM6=iqnwJ)M<vQ&>c1hPv;rmokt34>F`r#s-Qdl~MYOJ_wS^WYiZn?PWlGL5ldsecSPp8e;gq7RPbBSUi}f3|Eaq^fOWtQ{%zv`1w6;q*pghWjQSD>qo@I=BmJv1M&<wEUH+1`!iB7<%;sM~wLZp@aHg>9OE~25?-#?I56YXy4tI>v<6(@WP~9vVepL(xhfS;rj^I0?3gL99plYG^W}OrPU_-mUu~$7!%tE_>tQOTb{2#n9Q3zA&!b#;i#l(r0?_yCeJx?^$G=}d@e0yL(mAUG-PVEgivFtDyoDBd{pZ0N2Ybqtq9Y;vag<@hUJWDyz=TQv42!>Qp1^1*`e2y24mh);yC%CYgre_`A<OT*#+YT1?|nMoE-d@cm{Dy7WS4!n%vjo8V332_)I0p^os`&!=O$(T53C#4@^)YWK|!lOX_axCcj-d-FM(8pBuM)(h%=E(`!j{Ln&Pu`lmct2GftnhrKDUYrToW@0Tg6kv_VSz2BfNaBUZ0qfY}A)DyoeaWFh1#DG61Fo|`iAXYv<5}H>K97N*Y_!|%e|1L6Ky_^@tEWSoMoXAurz9_;YI4_TG8_H!hw7bH<5q&W1n~K6kk;69M-aN(tapi$mzLcO7U-X%YWCI%J2(v(dGICe3VI7Z1U<(G&@vetEz>nWEa7<L0I$m#O08`$X!#7$!J8#VYY*Q2Ywb4Ce>r{JiXC&8<m1yGcJ<iWQwkNtTxmq25tS}?mA`<8+Z|3x0>JiUxyrZImCvzV5tYPP0enVY;N)shY7*Ix%f@?*MLRe1!>b!W_!Y3_MesQTby2vo4!N9PLhcgFDT<csJC<U6tcsgo9o0MlW+Ps`Jckv+Q@;VhI$3#vJo0^?gHZP(-Ifbb?G{%EFFKb3PZ(e@hBkoo)&#sAyohG}Z)UPn<quU?Hy9<C@Amg^bxz#aF{S77QJDU_mEq~G|zLzN!8WF@4(N)o$>j*_{2OxrDPH40f@hC%_i~_e2Jc$%Wjp%~J`|*L4ZTT}v(I43*49HpKuUVDq?dKnwr>FTB=YU66Ic1}{N_1(V%<j4AKM_(-*}wcqthy!U3(fbHR`aMQX00Vf%*?b~O<trth@&x&qV{6-2Jhr?3dnlXqF=mSarlJEZ%DX(p)&0%hA-x%w^Pl(wPI=&8d=;sllU3Fs%xZ3g|((L0ZO<{7k?>!)AX}6+lj|@PjB)WKg_|TGd%ip%#rP5&Gji?tO3p4^=9}Ps^|VtNtFrFLJ?c(KCmWTzG<hop(#ZdF=Lm0Xvj=X7%P!q$QCW-f$$Il^O}|7m!y&joHN*de=17iWZqH^+24VF$<)2U&>|f{>G&~<@11bDr3JlXz1FZQ+w1Y-A1<U*fqqj5TVfZF0gUHS2`LShJD01O4GIB4ewFG3a9NpJx$F$hOveYyh?=gLXvQ<TCCmI7Qc-l<Rh#bKNk13!f1G?FhRrKOW?1|g+hj*hRXW_UHA3h~nA*?|js{VkN3P|fpGqp@5DiIj)A?fE#mP(SD~qf@J*bYHAkw)ZN2DTf9TIavfR;LHq49i&0awn-Xu{BH<7p-&aOdg;$+aSS6PIJr+*_VYA!ZOZd)v`^8m%RjN?eN=f5H%H-qz*Z1k8Ob*jKv}Sisr~6KtH(@`+Uc1j!NB!>Ia@%FD}Kw58V(l^nA4%nY0BleYIlKwPAcyDiJJgq5%0WFxTQ1~nufj6i#$4!a{J!Q#*()ulozoaC{es=F2zxIxyU{!$9)f#eDPb^w3EA(&zZMz~%!PEu)G+eS)_zgSMhK^E!?F`E<#l|lN}>u3s*+p#k#BIQ1w0dIKxnVsY}7fi|ue?9O*+6@SwY64bd95JAvfQl{*huL2o`UjwoZHelzaLE{aQA#6>?CQjMRgZ1+ViDoQe#FTmzYErwm$NIcv<;?_|8Ia@ln4Wn)}>TZ7%wg*A99v>I+7a#BH7gdCo?p22)7qyW<yvODvdKz4=lY531O0}xs?4+04X3{35%h=n8UDp@jU`uV#%Ad#1S%gwr)vUz<Z?KY@Q}HI4@r5zt8t%^RX>8{v!}QbNW$YzQtF_vF#nXbZBhTFY^)6Fi=`UH8n$cxI93*uy7Ut?=|_3yID(a$$|!AHyL{=M~_>ds(zKV#+6BMEr(<yF$LHOuNplrOI1)G{G_IIrnLoJ>;Sxabr1hGIUk};CJD%pc$y9)>uslBvYtXi!B+{k86y=<P*E|0N;T;t)bpCl{^xt^%cKZO%Zb37c>|d(QK3gpM+m$LSLWsUUdU4=RQe`LI!un7bcAKJtBTJOP(Ee>k7C=sV-s;IK9zmMq~5l}25MuUXpMM;Xa><2WJ|BbArL`M+IGZ4RPyaYrU=yU;59>Fy{%@P0l?%vkDL69ApQeXTUB~qclQi79HQ>lm8XE<umTj2eF+BE&Y{4v9A0eQ!TsE3W@7bb0;AzwMPb^LYB0v$!U0JDw@H<<FGc&eZxoVP`7{u8>LUnI-t?a<E8qK+K0Bh;CiQuGsEEH@GfJ89PCy3Z^ZV$p(clNa6o5}Ho<OKw$*H*nWE5su`%<{)O2BwJBtn%mz|VN_nX;&~(|)-|&Oc_q1L^i0Mr6{x+n-ClK(P!lyuZ^e3s_>rSwM|fHD<6<u0ADCaX{G-c=JlS_8hLBBk%)XNSg)e{+?DfPl^*1f@q;NZx+iB&Yfo+Yw9${AvbO+1qXKF$ik6x@hBZGIUkBIRjrt5PQzU!7na4pg@@MzpGTOap}L-6r&Geh9W*Q%LO<7=5_i7E7ejov7bMm$X4Dc>P27;yYyL$SN5kdS_B1w_gu4!}%FRBIgzq;Pl`>>5;lQa*Nz~GAEh4)WB9Wj&&15%zDKJp+^*QuHjyHaf1L}6Z`8awE4$a9r)}(;Di{4_^K8+Yo4%uoFl$hcR2&PfPuqeHzWCjPcZMp~r{XsY#{dV7Jrqrb-D`YXq7mH^XOV-oY@W)p6cpVNIzIHk51!`ym!Mm-4oMUjF74A}Ov!Q~rJF1FX-Bv2yy~8>bg-k9S<lDPVOP3dWsY1MW5SZR7Ry3Cc|7JN7i#WNtxRACGKqovGY}v}`p|uXxH_v*b2#NuWH4frDRlG$+=KW8PtO_+REje(NOny>r$WRt@nVFZ7$xA<nfqVivwj$vZKRs&l+d!INlSQt**8DN^X`LWfQzi(Et#(a=9Cspj4*1mI%`gGy70@7vGwG%4%*;y>Z<@Sm0TkA-Pbn!GwH!^1EO8IK0!{aa^m*Uit01dd-S(Ep>-OtR4I{#n&wO3`>y_J>vEsww`KT2LIr|FhA7B3f`*oYkSg1=(H=NO{CQ>YLT>0`QjdQF(JRn~$soz@zNTSsm_Z=RUb$X7#Amr$AxX>dcE_sq<IZkSEJj-rUD5X?{k&C&Z%9IqmXY=T#0@hf%IZ$m|Q3YGhl{ljV(M8(tmrZq{s`fB|*WlAA#bgw8fe*b5-qZ9S5gB=<OF+wfj>o@oXG7#5q@3K}uAsMlwY(FzZD+QGS4`h0{GX#DU&z*jghm0P!KC4;7wt|0d6;t<=Vv7fN^kNJQwq3zOhG<qU@Dhzmw>z!Eo_$|y&`Z~^RF>~ql@CW(b3D&ts@i#9Em-I3k63Dl&ffT2)&%&!d4&43n2j7HT;}SxI^tcK|47`h#|sa8Fkt}wF|sK<W{a$(SJbPbAV_n{$>(Or>w5tQ95ckyYL_NR~+Ft`rBLy&lf6g&>_10nV9$I(lT6f4=`ff@W3!jC$w{6B~Pp{45wLEAF3vQG-6(-HSS6_u@Iz@o(kxQnTdu3>Nu&Cc)5vMQiId(n$_d2y!>tV4@Zm1Q6y{p7V4Joj1XzNe1iuVODZ|JoEc(5r`Mc|5FMY~$%e)>ey<)OEBB@rU0%9EZB<|P&r7qV2BsUXo(||HMAJL`Juw_tyaCudRY8{Lb^};Prx$1RC)zpQ8T-#%B_ZXu!Bukmn5Oa>Bl@Kx>5A5wXd$;&dKiFPs{vMiN4G~Ov(SyvPKsbVw?a@st-J&L{cy=lqV5nq+p+bkWJ*j*dT`u_P>;LD;83W6bVdcng`8s-wq<NL*hT^5$7~GdMf)S8drKjDiUm4yL4@da+qBfS@tc&-ej>x3k`_U62AIa!0jq<4p)l<If?w^IjvSc8Yl)s013(m2+4UyT&41>VpU^Xj&y?pg5+MuR-vR9iAARcyv=dp4H{4Q&hk7dM*7NL`L0mN|XrS1>!SuY%>E6b^(yI54s&QvbxK2;xkz{yz)}CC9^p06al%wOwp>wPthWyCc^Ef_MFVxq$1BMs~)o)UtoSE2|7(@_5mh=#Vu#6NDHAvl?uVIBSp#{BMFeKn<X?VDfcr}V3P&Q;gYio{N|DWH~B<Rk$#TU1@g^{0G)g)r=a|Mj{lnNxSHX`m@r-78dQ|G}^3Dl_wre6`__iq^hGJf7V3Tv3!T#__FG=qMp@)$UvN@@HLB5I0QO$Zk{^pU4r9-$~pkb7aRsuw2$w8Q($MIIw|kpx?TqJZHQK*gEZgP-{fl$YdKKs~Da5eh8C`_7KZTfcIM5|=>|)VRxIP3)CK@VD?)t5_|=hbHfr3E`1ezK8Tvkd9EWZqFE?nrjR!#{GLD;`5-zU%{&UOY0dhu+A0bfbD(|H&xmdk0FKpLr{2P70~%?$GsBtj*t3*x*SLG=vX>eX1i;qXvoJML%8Gh9Zb!5SyKnO*Xk&77m8gvt^oIZD^3okz+aPD1nIQLM}^2!fy9%M)1RcF0h^wqtF;ypM+6kG5CPN>z~n5d*V<sRrSsnGSRGqqoHM9EC$eYOk=sP<-NwMyOorCEJ1SZFFP;tVH;RV={|om^m`0enDh#lT#5?h%yOcw-p1Iujk^2D1;!_oc)`2Eq{hakS2J7U#1fn7ceNlZhy_D2TF%%rdx<&j<1+wwg@sj4tH2xjoPk0@DKK4y}8Oje;v7VN?fQSswQm5={tIlrHcP#8cwraN9`2RA@uMtshK+ZYvpv-?hg-sjgy;F;`u9UhfWelt2YsO&W8pRIKJFSB*8Z^$-KY!hklLkyxp(i)y^3j%fP^50yIH*RhE2D~^cWZv-JopBy?YJ%%IjK<>vgK9Zx8#ZWd;(6)V7e1+CX9(hPJ1-@6q+;R1R~;00dceca5K)nrja7(yql`Lnt5cW3}M@|XuK6pJI6@pluE{uElr8s%cGot`cC-Cv(A?N>vh2`b~9|JajD%b4p`~2hHH*iNo?-w+*%_?jv7gEm`L;Bl>gZZVi`%#qBD6JmOUVetnAG)#Sq^$O>eRWWYiu-Ksrq;H-{rM>4FZq9-azG*stnNK*K5;%Yf0jAK;S?{2Emihx~p>3~wGrHA%65j-%6};dZvjO)0z)TNFe!V9)}trShZ{DhGb4>N4OO3V>Nv?ULH?f9{y!r^3pI{249W*@U{;nCHE`Pvc!zy|(^;!Eak(@J3}ILoZxD(PqVQCszps(|4^a)+T6~y)L+B>=-Z=I%9&#DaTKh*}sVi9zej&P9|}()dUpxr3dxRFaxlj?B6%T5`40Zf7zUPlQb!X>1$+S>5|D{#2$Ls1{a+vhtgf<0T^owvB10;zK%1|)ElHYb1Weq1mL3KKhXsLz{?aPWJzfiBEdr}sP(GWnzj(5T7s{@iD)>O0?s`t$1BTRZ^ryJ+(rwEJh!H3zxe*d6X)hlh96EAdM{<eM~{4O+{_H_H$m+)w?YN&tZK0{XU9m}acFISaD4CLM{lX_y=h47$mS1cjXXB>#n((@O1X|``-FxE2pI8@b7SLy?&oPtXjH-y8v7b>sud+Pmlcae%d{1Yr$VFNe!^c&Rd-XlaFLXWI(wu3IDDZFRfDZ0EDJRn2cB($Wm@Ke5eypb|I+3K@wJUF!JqG<HV3BFU{OVKzUc1J+u1z6lvE%mV;{|s_{UDyX&T8`<ewHW|9!|~k>7#JyyHf0CxX|(Q`Qik0%`C2mqCECy|MK6wq#=YPE<l~a-(z(+4NnTe8;T{Vy7TF?2SUdt9-12-sKGrTv|1!%EqY+vT+pM3xwH8?3xaGe4RDTNjY!{Q~cvq#85Ivh2SW|F*<k{z$@5m{%b;0x3YftPnuNKjBcf+a5d~kNkEg*UI3K^;~>FX{q;l|<c5A2h*&PjMdrabkIv<AQH8F43zx7y83i3EP;wkQWY56lS^tKg12B2<8J_S(LQzSw8F4W#&Fq};KwKixIX+I6>rloQxPQo!uRmKgmXOS)CLfh+iUp$(Cm1>ZGDA_ESAieyQC1E(WC?`S)F`@p%;^#S;PtUG=Im5tjba7;mOk>GzFd=&;!G->KD0@m2_l#khivHoz8<wA8<z1F5^-CIn12Jx<>I5LvjlGN?U~-oczkGnDEbH_TJgp~8KG28k#zIUbxm^d)au9wuTksUI3%&iE%k+ImYXjnF0sr*=4Rbmg@Vx-zlsk+l|4jjhKY%YU1_2~IoF^xjI5aErb#PhKEYGLRYU3OU>LaUSNUEFoAt<SzH;C)Vgbj9c}UI{6g+j4u7M~S#*WWn!<x4AriJBjGHa?IiOTwm8E6E%#)G$116&^^1^o-r06CwX_acFh(?Dnr)n6qrZ4vw;4JW=@EPwzG+lbXUb2knARpOw72twMApc<RERu!0@=@KY9Y2%^?i<Znv^Bzi6Dq%3`j2T^F=T^7jN?cQ1X$YAUV@>*pGbfn)-`y*{I?b?SO}u)LY7wfH@;Ng(8hdfAUR)i-uKx9w;Zdo-Rl$uYBri*SfK4dAq?NG1YIw~AP)VqRafP8t{^m^3mK<ZZz|*`osAA9MUAL^|{55q?<&`n$;P#q9Rk45@s#w<NObXk%OSJ3|iGN(T_w|NafFCCJj5TDR_A!9Zv#`-ic(4}P!uqeUfl;g_`(Qk3Z`KLh>JW>17bP&wa)4AQAe3dprIeNc&Hg=zP#E8QV%aBDPZlTxU9#@UP*7iW7leQ6Fn=P|jS__K*a_IS{x@ZHVTG_2Q)D8t>oXxx`I0Pni_lp<KGR6}6~O-w8WJGTV(x;xT&o#uVjuc+z`JW;5p<|p^+dHM(CDqNs}@}>Cgy-II|j+_7ZvW)<Ovlbte{w$lCM0f6Nj256;Q6xHYS=<Z<$26camMoho^{|JYOndw6nhzj))0TW~EMiPc8Ni!+_IIf3yDY08d3+0Kk5LUtU%uXzu5m+7i;WU0Kmt@2Cu8FcafT7`rn$lq{(U&br^H$ZJ*>`^2XW_HRw11@Q<pL<)=&*hkZaW_wm&VmT(BeOxY@vGsJb5GrPqM6$L_I}{Ik?<*^KF`@!X%kzG=OneT#{ECD6Hxz4AQ!9L~u^^05ZwK}U5Tc!B#(z+PTjSZHd2#Mu^#AMR@eMpp**_5lxoR7$w25A$-}LybwT0}Rzg=KsB5clTLGh$pmrJ2U&?hbV9iTly=dE$+v&b|eP`steM<ZWk2V<{w(^T?+i*qf-75_MsX<?_L{l1kHJ9F7dVLbW0i=uZj4M5Ahx6w{_UAjvOu1NvK3VkO`e<Qz{$as_oyHz5MW(daqG7Ik7N{$__DcPE=6*4iDMZ|Gc>s4T(NdQXXl<wi~AAIb4T)~%Ph%okBwaP1pDbV1}eYtQ%99d74E0bME*DtZoGwW0~wSj2Q7<`qgfXoDgULi@rJPpz^Vr`4ctX9|x6CzOAtI$SS$@wm^1s)tK<@2mRMvrOC+<_R48<ry7l3qg1o}EEpyJ;DW;%MDWS1NiMYHa3TWf>^~-(-LNLRyb>%nYmn>o35qrhMcFHdZ8HT>b*)^nhwtp6YN)&E_zugKr8Y4s9c@JplLoE<JtB8^|RE73bjn(3!y0H8%Z`5E)35M{3IBtY(4<W(hmE<okb*ue~$cGY`}faehk6R+tdnCMP}Ob3}`+it+gQ=u75Gk0bN+3UL4cy?d>1s4w#?;kj2zMGP@V^+Osh5pZ4|-N{o+0uJZEHs1&vLfe||eXCE@l%Eaqc~Y?Dc0NqAWhNb7?XR;Vz^!UoY0vQ8TyYSwS=x{|h?ZcS)Fhu6ujxOptx@M@4*kH+Z47Fj5>YIb7Cyuy6U1~UsvI<}H?@RJPzt2K3b=Gj4;T(CK#PXxHQVBCC<?TQ7OXh}Ep8JZxa4PLC4ME4nr8uTFq+D}0TmC->2jgu!di((lRph=jD0)HqvN$ncyFPK5y*k<6p6w1J`h)Ua)&6IHvjLlf@>>n=|VP}xmT=llWR3N`g(V{U!ntpUelx&5wvJiom>noVn@V&YkK&j?wkMsj#fG{#uw5Hgnby)Q?4DG28zGvKSshUboRE%c?%nIx_|atC%25dnlnEZEH>NH#jHS6m%Q8!K+S8{aKe9I;pB4^6v%+%1tn=*k?ny>5bQdZo8I~%%!}fJ6HN2q4?6NGao2d`{*W0|hHci=;0fIi8cc&49G}x4!d3wRLs{1V{m`Q5mxGX{>TRj!JO11WhL=7ddj+cV>7P;g#o5nx1|OnH9?<}Gi_AZ}KM$m|Rc}kkB8mwcXv1?BN4vc0l#-Z_)dCv2Uo*4)siR-WcidCe?;J^o1|CZhOdE-Qs}txSUo~7|%IR`0UGMyvrCU(6lnxAy!*#?dcT}XQSLUg&1nlubTyQboY6;&Z12ndUA1GzA1d@Z|BPAw7qNI?n1`1L)s3c5MX<8NvbP)0#nFCSsk%>tHh}Jk;sK^~Yisnlb$S{4`h-ybbrC@}H+-$@4VrVi&OL`UL_T_yxA2#ZOqmdfjpL{}5PHDFRgiWP5uz8}}69j=$!|_f8AT{lWOA*qPoOi-u08a$0L)pK=Ui1pt3V%a<Si;(hnX^_f1o`>MG3b<_l+Q!__5+X{r_aX3#-U%lf^beKs!O4Xc)Y&cGySk>;KQ)5AKqpNNyQ)?o0c>vfntFVhUNY#+mKl~7J>Fk&M9r<m+=YCWEf7h3!z1%A)93%7l4sG6mVkStf$@*gq(s|8+>scn%HutK=`7~gD)I?RxX#u4g91~R-iuB@JLcmhz{9-Dkv={@n#xtjmpl`Np+n?5!(!B7K%jLUl_wa(*-I*{nKrMCSZMp2D?JRbdH?fK%tpy^>v3@z9)ml9$anP`m+SoRS+}L{(V?tEi3xx2IDMP#b%y_(bH^dw+p$Ceh99ISKqwM1aX<LUyd{b`#=kPvGbiQ%9C@yI%<5AVqo5)U`_p!5am2PJ|wv&a72+@!Bs9yN7fNy31wx3WSz0q#5d?w|M{HvLO2TssdrA5Z<vq{laxknT*_6cUPMblR49_B&k1?O8(K@GB3VNc^dMy)-(ncX#nNTEJE*|+ESgNNDE&C1955xL(}1%}KZb5Y8lss(VymD-zjA-$sMrvp6n&_sh2bG+3aDHprh!WDPL^hbz`-5^aUVf#eCfrC7TGCfkExOb$gp#6nRQhr%}VAG@9WyqqX%ZW%ePRh9qk{%!<srBE2eK?gj4S`1B>>YuUTY8keN&@l=d45%ejD^22)uR2Ab5w@5Q@IvI$9K&@E#$-;vCjf#L&_QN_WG37&j8YwT`wTxn;6E1-dRsp*j5crj$7xt7N2<Z^Al28asxiFW7iO-qXo@z8{#Mo9Ia0M~2so1Az0f+EW?@^yba+J~%2XUCsG$zetNr<xNF_<net;CZs$?ud0K^y3N&9lb8N<1<wa2+!~XblC#_+fH=Mj5p`+JlyY<dcLT2dxI$lMSmD8fv!`|l3B!|NNXhG(cnU>$abK8YLT##{hWRM!ut&nQt95im5=5ibU}AYZ<>H_h=d*2{&e;V3>j)9;MMR^XwUoCw>Z}q-lig3?Vr^TNRgwgA69Z;ohpcVv6|9T%!94{HpeYwDiLONlnwm;mMwB)^<|I5-!P*mK1vOQbQ|6?CU9t&GfrZ7!5A9LcZ+qTW+bhOX&I=pCt}<w1+6~8k6Aowi%Sz|`;L#UjbyQ=YJ(jv<5-@_TFV9|Nky<a30KKN+qjrS(MztmS(5Wld*xkF&CrGdY%0=5a7a$_cMj@Fmma0%y0v_XBT|FU$NE^Z&@!^;Lk3>sAF&tM#vOdeXqcsg*xgeQn5na!5~LzSulqIJk+f+&-h-<NKLU&eXd(es7McG{mWCzQIUSDHiOdhw+BWi`6n2o=z3`!5+CO%x)dLn?KQ1TM6jvZ}l8(f~0DiVIW#{#Ip)#xIkwJqt;ctTJB@S$ZlSspWQ70E7KKoAhm&QuO@nDizUsi2t-63Yav4VBc34(-b42vLk2W>JU_(U;y!8cih)I5$>MXCV-QQ0DX?=}o7r_B$+Sbu=v;12H+T~`R~ot4y(&|(kI8~iqql6C+v-Jl;WcrjEz?;m6c2H^S_qNx*OzmgwfxxEG~LSOYZyyzG~MF}f}azqY^VV4dsf)}c97$0hi<d9iB(2(s$OCB#vv`66YV$1uo7qlAtV#%1wzJT8q>Z!~Vnm)6XkO<bQj!*=^Rbgw#oNnuEl{aatq$_Z_DNZ~oTP1-V|J*>g%UT;aW81FE#UyELp*q{2g@$$#Sj`AQw{Zbwm%Lpq4EcO$Nu&ad6{V`WIx-Q1Wu9G4$Ns>;O|wou)R*7MgqjWRTtlek5p`yVqD+u}2{1CqBC(=kB1MgGgt2xv1o~CX@WYqgWMZ{OS9_QY*a(U&WEHkxh+!t|VGW`__7F5e6LtD@jbrq~(RFQ%bT=@@egJow8?;yqWRQi!^wg!95bO?Yxjod+voI4|x*XUj_r$d>g~$1Vzu&jyfNLqaeg90>3@n5Y+W3ohXgaH78G)M9C`)FArf7u}(8r=CsI2z6Sy@jCu}v1`28i@KBG70Pv0!n~fD!%`<fiCPo8_4HE}iz%*Q*pSsR`u<HjHAGO$=|X^+*{ZU{Yd40oWE8bVC0z9^B{=ReJ(fhq6;bbl>D)c8tcu>jc^|JFnaQP28#rBYz0~!1;TCEE!NyAT}^X6_%YG$(1vY!%A7D!6_7vhVwr4F1>uH7)U(RmpO6;bFukZ<N`BNwTsZrzLkh@sNeXi2XNT{X0%Ji^4+0{Lg)w+IE5(5VZIYqN>o(N<RR}twfI4!Kkt$-4+&CVYRYH-rS-fx$$lGVIK@g<HCII-`5UoMcjQq}JS#;94LstcZ0%HS|F4!mI=FDbl7`WDkgjg649uBp!ALoqpJ87oV0ieoU<A|hZTgM`bB@Iv9e{k<biksijf!Pjh#d@BPN`ZUKsX-#=pOv)Vm+2#Jham;!$mIK&b89?k(Igy(*T63=pJju+!-KriU}kzhtB4NE;5VG^oZyGw1pII`&rVp8pNNYZIEmm59ZUE-O2NC4R^yRMam`8QC?6KS}I$e(P0-Y$3@Tur;Tw_48K;S@@%OJFO)1q@LqFFa{0t}kvqqLmro}6Sw_A%y%DsaISeu4h~zONg;8vW(Q$FVSj3?)g%190n*`r<u0M;l?J`D8?a;!X^%oBJ?2$2Am0j6lwFOk@g9iXfyz2=4ZVwv7S9+dAl;caqI-XW%2>o2j+2|et|NobVF>SPRc~M73tLk~6_30LaJ#Vmt#kwOP{M*tu>wigC#LLyN`RXw7RMT`|SfikK($WDzrVx<(sxhQ<!d#+~XaMlYZ(!#LKmq(PX|$oO;V`>J!C*l*)5?kmK<GY7Sv&^|`EHj2Fd{(0bFc)F<S&k#tc*X_>f~hl#CB9$)k`IE7{@4=DB<AlH@d9n*3ct`j*&FA66$?J3-tN#euA?kTs7wDL8I48DB?3Nrb%*)&>S*0tSKF7s)}qx!frl;p>pJejE1se``V$3be?C+;mWD;<(Sf|lx<3>7+#+v@f?1CjXp+VXheTVd%K6ot2~A4q+4>m)Auqcoz^gLsA_DJO&CX;=)OdMz_`0#qv}34e}HI#nRb;zCvt-mxbwL<DiG;8#!YEQ=#k*v2zg$k*8cf3gd}L8RS(o|ZkFr-x$0VUOFG~}CW0A!A)FowVe>X}1hzH9n+G1FHBYoqeM};&N7^%J#{h}*7(g3R_wOUIAk8%Lf%0Nfyt%J_hL_<@sR<Gj1rClMbWdi&mDZl`R~c-J)IqCW0$$@~Vu#Fh{5K+}_3r>D0&d-Jhu=<aA)Qh%sff}-L%~9Rt^H9*Fb93SKwo(`S}P8_7ebS&k^%(F&h(Et817cD2Dn070yR!6$CC#+)0yHFMjEk_G*@dUVL%@^Rh%yI#H%cRPM-#|^vop~o0Lf{$7g#fmiFYOjRe%n2Q?Zs`X{3(gkCaeud}%yth#!i#NAs`v1+gjfJ)8GHYR~XA9l;C>eUsnFr{YDqfj{301@Py^!s2&>T*zt+)Kkqj6;`fQ+=I@)>aBjs*4cq9#&Tuwo|Z+3DpSB=3*wx&jD`=){>TOuRwj3?&lj^8d<|Pnmen!Hd;*f;c9NU>03xQ&on24J`_37Ie?A(g4{(5@o$p3=j|L`M5yG|iI*y(0<uJoA&hxY>Y%@)ujHKTTvL_oqJ|#yqZ1V$XZvQjEgyB~Eyh#kq$Vo%)Q;s*Y8eTL3oLO2icjS{Qt)oZ>CC`4@C-aBw-gRl06I8Ol%j+maF>0abNLxe!mKf<(Grqoh@%;TUfbq~F&e7Ei%{utObz(Qq)ccjrA$etltk{dw-JTxW(J<mI3Ep`1MCBs1JngiY8@0@hg*BumsXy;MK>Gmhvt(Z#xGCahrHg5iKL%xB)^v*vU|&=RBmJY-f&;6A1tN;Oc|4gDa15QAgE=y9(%t>vW?djuO{O!-RaUDKMAsw8fPUpekfVVr?JHO>~c6A6^GN2n)D<o!)9y+XTigS7bi3)I$00fA%g}C3V-Q;VNqd0L4k2ukP0X#3}GyIIQhp~B|X}ZC*GUQmdwHD$*yX*u{CQsBwNv{t^v%2?)}w?pJ>~p=~1?O+T9+VbwU2>t}D{Hj^=pAV0BeK+FdcuNF|D@(y)(ex;7IZ{NXqxHmc?0tNPJ6x=K{5BSws<Sans2Ht80070c=Bh>9UprB`vO!1by^Ssh_vA;cj!YTbX&%2@3xsj@Jb^-^;F^k$m7+D0kPT?SLa5n)ZoksT)AsxFSm7{|A^u4=W8*El0}w!AWszM2)Pn*Dfy_|y&zECM??PsKmyJe-b9#v@V`OK;8RbQ`juyQ``pOf9)^AExRlaUj%&1`Z8wM@NUWv3Ppdv56E($9|q1-8H9hr&}Ls_&#|feA?2t=9^m3T@E6pDNgu2q%BGFe0}OH2&tnD!qi8teCp+u#W{%$lh8yBRSkBu99^}!ZC`(vEMJQmjbcMN8&Wvsx06g`d=xsT-3%i?byI$H5xQph;yXGYbnf`lo8+51mr^^_H%*O0Vp+7iqc^>5YS^#&(djTsru*LX_wP-kbh+#<C!Nf*mp+xx+h>O6r%$@moiaihBQveY;9(@co&Gn^jZ|`s@Bc;FzEFOA{v66nMumq$M~BmJ@j8zLM3TY*-(xRbokT8!+Bi3HY<w640pV!i6Qi6%ifPBm-7aZ-l*4lwV0c6wc9fD)CqmmiJR3Bdki^D_1_~V=yBQcqPh7Z=S-?=Z4v;jewVHU;s@Y(uAj0Ir<AHJ^qE=ePQ-N?sq}|kOGr?72qpqiF|N5F<y(iz#j%PEBi7f#xsH^yrm>|K?W^K}C8$KDEKdbZU{ue@?6D~Gib0vfK`TLLueQ?SU|MM3;ZaBX8jv$n1#~=Aa%;*0@NL@RIm6I89oNg(K@{MFc1N=B+^w;mf_;_->JV!G7DV@Up%08RhUGs?l7s@%K<fk54a>M>9mtj+W4^KcNlgj<3(_h?&@kMTr9ow5e_Wc<nWe6iThnV(Thx5&4`24{apNvsHo$VX@%M`l)H}}COJ!QnNx$Xw++|_@K!N#r@JZwPwc7Gz&!Gyt7;lngpaJYb=m@=3;SWjxR-}`9SI-rRfh+y$<4F%;hksy6Gvg!HqSSQ+}R{L4e;X`qt;KvxCEkjY^7Ia=L_))Z98d~&p=`1JjD;9<gQp>;-An=WB_8QwXIvtLNPN~stY5G*yCK8XT<6H$tvSHq)PQgxX8MS0NArc!Vqm+z`_KOgUeYFt#-rcA6rktubDaX-52yvM%rV%(GaZvdR(+3j?%^TMSLO^*Sf(XOW6W-&W6FhcwZBy%pBb8V@ITV@}wf~hB0SQz9pi4}xy=gV9MXah|OSuUX-eb)rb)W$dQMQX=Y9Btl!PG>j`>^^+JmEg1#-VwT>`s`bvG6Q3T*#m(DL^(Mls(UAjyAgB0fPq&mC8~aHegidt7@tf&gYV?2xpsCm#8x#5?v>qlTNjS5LMSl$VWxA)ur<9_RkPLN%^%;IPpX8_qw%(6s~LxvZqFAgTMTZRUYVb3NN7C{aSQNV{3A9#Qaqjh$mZioRlBMUXw2`=m({h+DZ}1$Q&|bWuk6(NUb3vY8A1;NKWFI*{jOH?W<WLW@{1~y9;@83uzw}_c}30gt^ctDCh;nfCqfgsFDIuJ6aMf$cAD9C7fUqfNQV9W-%lv7+67x$K!$!tl$G}_Uyw6;K8A^f(XO~7+{Eykbpu?I2cT(DdBVwbx6Pz0mqDha59;uB7-JG14lp=TxiY_5738*G$4rZF@2j5rz0a80ij?-HV_#R@$qCvFdh+)444k6gVA`8l5j*k9~zJ-WOKpev)Ld@&&T@@!H{@}a7sX%k4WUh(HOBn;dGF2G8iZy$1O1m!i4;0gA9bQHy$GTS$K$iG?cWI>tJ%zmar5|@G2^%7J_1`sHmproMckLR00M_DItEESjf(G5HLf2JxyS8xcjQ-Sd1KK3a(NRvHMa+=$^|k?&E+oN#cOg^Ipn5ZiFm(Lh6H+n*zz){+CYPnZEc*qfAOil<AOOGuh+OaN+Nq5_Yq*ge-rXX=J$3xf@10G5R9Ib&n1wHW%G^#f-Zj6?>^(IXl2kb&PRmOYH)Ax<{Lp4c(SaYesZJ|Ep!QOfR^p*7UwAh=-;{NpfTe<8+Qg`-#F{+VRQR2-62B03o$4y(c%rhd&+e%bzZNj8X1du;fqHwA)8E@RWu3<|KlI4LzTXHp{kpMLa}6$?Qy308YyEIll(x_ccu*z-FmYk@+RWJOILE_TVx1ZhWU5ctAEw=jgu?HuRDY#ZEhcY3K8)GIh|tl8OTCqWf&KG|5ss)P}W)W%~hTp338a(zI`vM8p~CG`PReL5W4Hy>*y@hTP8QQnH;9hC0i(ZPikZYLBbRXSlYSO-jcm6NPM`Fx#>$P^fKl!Sjri$uKudPvLrm57`@(JDqlWgT5<0t|1c%g${Y{^x8NQMLq7<S?yFy)wqtRBbKw$a@W;KWCtgz$X#r%DvD%jtGY0i27eY)t!rWYwjy8DHgppxjjtJ<MbsEWIjP)X9$n-KCRum4YTs27sT&7Nmpq(SZPZHA;_`0gNJKVDI1RCD9g`+k&r-9h)<8A(S{2(6Rh2+k)4&>Q4g`uFCmJS_*uXSUM0?`i1c5$6Yq4v!W!KLodr#_;$0nuo-iK}HlRBMuvE4`Ka=vB9ZnkY-{+;fTa*MxkZj=-WXFIAt;e%36e($AR=_7OplG?ToX!_}IW4AQBe{x1j|6b3GMB3^mAXVfhnKsK>|He#(nQfG`F@-8mEwqwDq4ph;w(iziRV<_{<$mn6w*Of}2_ggHp|)jI71C6tj9Payb|Y&aPy;Qfj#i>7sCI3bD%JgNt+IUTTg?a4m(E6TcUtPTZ?&p<YgNNEr1tchAFgX@d;ausot9e&Q1y{DtOs9&R;xZsr)P7iSQWAlomBaXSjqyb)mCi6x@rdWSw6~-#$)aCt`$>xtVgLnXgHWm2UGIQSjFl|wVdpeaX-TLmZov?AO}>{_tIkVn5a(H(^<_`IX0?gL0c!HtgH*O4TCw5%RnO4;w}&f<XXp7R)tx-PE>E<TbN$Tv&<O2CRR0=DvKUmQbl;$Xj7JQT3wPQeW+B8{py1yL`wDcVtF<sWU)@lc0x^*p)lBJrKgXvjubMd+TnWb=)E?*R@JBOl+}#tO7f_rr%$9Jff^1TtGc8*;;YM3rMoPzS`}BGBWtYh&92lc&2DWQsezoxN^LnFj`yZBosgwJryt*(v{`zj^q+c9pG;SS8D(tdei-MZH1g}n44Wdp`0kf}@`5WM36AlXXLxbw6Y^8|^NNojA%<U^il|?Yl@~1^vhysa@$6M?xb~^;vz|KgG)xuQaIVC&QPnMxT*fG6OQy3qrAiMN0fi2}Hg!nfr(-#1hYJV}lL9#KjT258{i7VgLZ`81!}(-%Et%m$+A+5DIC9I6?!m6vR%z#izSOi7m~u@?J4%t-2=Z&m?X(@X8<7H43hbaH16QZIkCfdor2qv>eNa-y0lTAiYPOn;>MbxV-ju-9fCJzGJ|I!hw=h5h{GtR8IG~6Y(gP5l1x5!T5Q20LNT7oeBJjZjE-)wuAY7mY@q#ZZ79au(tO|BvBHKhN6I!;?D5Z9^+JvJrnIE(&t(lli7@@QcHmI}@&6P=PP$rLTgc7=11F;@gMnV-4CL%^al@m|{fkrweA|kHs%C(~riH+9o+0AITy0S{J>zc6Hcq`#?LjHDco|7l@jz*GS?CttpJ78G&*eTWG;$j1buOUKQGB$9y$k_M%g2M~PklM1bD(k8vs%!Fp-E^WfF`Ku3JWAP>btg%E-Cj?RPK|nW7n3r*#-zIGyeXllwW(9vpGJ?~{PFw)#WRg!$_79_bTzseVU!MT{$Z4Rfxn^ScK<J>%lwr4-0er$c2cIVX?L@^YFc#m2%Fi()>-PZ!JQhwlwrC|6w|`_ytFS;N|thitC!h7(BmcY+R~jfqU<mIc!|^k#&y!Cb4$ugIW|K{!q{j<BlY?E&EDtMd()*n{V{KUrdCh#H~fGWPcQT#Ey0L7IyRTA+LVuGR|Bpbug`nvCf=T>1z?-L7jT5sCi~imG>#J7&><Z~3_9zBGvTOD)B3UY-ft?gF&%ZXO=ph0{cxlFlx%PuK&X{kwY=*JrLJ9YjS$+$N$s^okuZhefhjFEQ77v0Vz#r}>Zp>Y39Bv*4L19mFSn&Sbu%AsV@W)!spUJY$^KA=Em2_XOR4J|wb3$Z`dl&%I7QBV`6<))=crTOgDDvWO|`VjS1_5XEtStlQ(YgmYL~vUBbHJxA4a^BG5RZ~jFXu&kmRKsncws6x^nQ4K?8+_4wnrT7*2W}Iun@$M<yY$pM7lqZPs|Re#={o(x@fUBrRB*YO7RUnn=y0)@E%+Yrb{_#xDA{5A}NOo?S<hrs;La1*6$6_SxMIr=1;y7PT(6+Jwyxr&KaQG<2KyEm8iz_e8snJEuiz`++se?wao^YgW=fhO))-&av0s4wFf()rX<|_%Nf*LTvK*1Ig$|oh=q>(Wo_(HiPU_)vBVtZ1gIIrFL;!A47FR@(O7*jaOMG8OljE<xZFEV5j4*cX}F(WR6~cv?+6JOe9zpSfB(103gL8V@;rmNrhb|6LGr6L`<!_UKOWlJWNAlwG1S;oOM;)Q<aT6zL^w1KKT?r_@?y7a6WuEVYj63nI}W$Z5Y>Uqk=fN(Tgx37K2Mlou<}MP^yJS4ze?-MEK~n5&!@KI+H*E93B*k1mbWs9L<s}PW1ug!3Y%0&m`1XEgGs|j$#>T6j6YH000JpAOQeyqt)bf27QbdpBqT%B4eJc=q|>cUsiXfs7Q@@f%@H<6`S+q0OP#{`xArQac^tKolziE&tk*0+!<2@*qxk35L*T6+mnR??GkxIxOAOo#g5PP-mvW%ykUB>%tfKDW2>gl3OK?O7HU#qsdJ~k8K)i8iy8y%sP(GpIyE!GN#}Xp1{E_(#TTtV*NFVO)EQ@VDCAVRTH#PsskQ24-A1%OqE50*{<X*%KR9D$k;<?NzL`KV$jpQAimqS1ZkC&aO_;@o7Sv9<GA89?Wqh4H-T=Lr{?QG>91euCMuZZDjmBny0BUUt;|+F3&k}8jcWq&s7RYYz;_e}y=E{G%Pmyt8z{bSx9kTuQA<D)z7z-p}KRXJlnWiHG9tERBtGG)y-13Hq;*dY)?kXtiP8OMJf92{0uDGB!ieQQMYvvH4(H=zdMB@@(!=ebA@p=f12yU2$aX$6kh>3QNE>i&>c$@r}t0H0z?b~gVRv{^JtfH|1@46E2O}PGf`K$I#fr$+jNtT?>Jg`eh>j~pQYa(Dh%}vuajOB~olRkk;b_io1+DZm~8p8_P>YxkI;*u{+It_T+?!@Bd3wR1Fw>cu{l_amq`9%(Cw9`JYfq+9W$(9TYsDhADI#-jkR2e1qwxor;T?`F0&`7DcsOCn2<lna$ICv_}>7X;{4lsEgAIo&e3te05xNtg(U@L6Q#*xd^$ZIf$gaG@w%sKuw8OnmRfn{zN<b9;gStcVv23412ww3ExjfBydjCr7wVZ^DNqOf=e_YU0$%1FYOtarM|C1?7c9@=H#!}{$x)~}AJnDttPA3Ay66W}W$FC+?eju=qADt$e?m@r0fj5wNZt|ZlETpTKnT}NXAQ==5C**g2-Z3wqFXy&j^s5pQZ%omw9{awY<U|yQMsqK{=_`3fVW|scuHZnvo)azj(4xwj1Xg2wE9tX#&<>`(Z9N!iRRSnl4bN>d7-{$P8{8|UVFLPY|iAot&IPj@oP56j^x!xix`5k$+aoAK%Hc{N3r;HQ*h2h1B1@mY~U|tP6yVBp_oVx`stJo@4@PzH{(oiG<4BwN!gVD4?bFGH&_H7xs*}6irVZ*I4(3k3?%3TheO%!uLMd{(KN#S>eP{>Fd<|TusU22D+KL{NM-hNP?g-M;VkrrM{LBr>7Q8J2?%}E(<dS#Vygi;X!K-c3)TrxJXJn)fUFwh8tgaD1gW$CyqH+uvi8AgD#+N!9W`>zW|^OEg8A6lvDgr?I>I$UxON<8CwZklE~z`WdS6yk}=l#yI&Ba7&4@y@P|3E$uQK(f^I1;ZAmcj`MNJ4bxI{LHpdcwIju-SXFP3rtei?jM^%ge~nG)+&4&=kB7CvWYmz-B;r_c}<ME7a`;4Qc(+CxGY34)(vpsOv(2O^3*`6$wqhboH;XuD;^d_5ge*oz*s^ngVWVA{SsR~QUM>ytps%w7%(kYVbAj7Ud%>ei+F|t-kcReg0kG5$?Bw8Iyo6vK}&C>s49J3hV`}1(amudIV2mf|G1mT{WzHb;>yTGK8d<vYw8ATq}|+pg=F5K2q1h2L9+qK^>Xv`-6xJ?t-s4Mm^Lv-#LrqT>@l8bX)M@{-mrkh3?^dy+))7$Qbe}{$_-*0*{jn=*4?k!HX_SaOJ;)Qp(j9L3Wh77@PG&k-o8P|50XnsIsf14d|k;kwIXmD4CF~5#uEfnLqmQks>1($?hX2}!cJ*E$}8Ah6lYhnHR1#_!Y|4l(!D}=vL{ppOj-{sIFfaw(gf8ad8D=dJAV2>2?MbcCYYT*j=KHJ!0`b$dYYhGdeH*lE$b|5UMp9}!=p}bqtuAYNn8qKK8<YVCb`8{Jz}?ogcs%U+ageL1Kl2|U)q-s+FALSCu5rtAKENsZifHbN!@FIGc?5fnQn%|7BC;D)y=9KfiO)BEXw}3w#*X=mE*R)RMVlOO|B>V!bfpso+5=ICiq58>h`&A;z~-gmzmMhJX{TcY-1+`u8~QaVd<kKD)${!lfvw5T}eRVWvQQhViQkF>SHi2`YV{MH-<5#9HU%I;Ta;(GWD>J4ImWP^XXg`Pq|a8g7h5uWc_mB<X?538qDN)d*;TmC8dkRS!Hw&qC9kVjbg7W9+Sm1`tEb1$NHWK!J@ZIx?c;O@8s8kPV3?`lQXvx-I=jk<OMW!KVxtxNbJO6KIeD%P{U}DS4dveL#p#|LMO3FcmfpkPY_^OPabEq>M*0Lo8f?%w2cSlegdY;tgqc$9K@PT;+i<L-J)QwtW+8$QwQ1=VJe*srm%xI_h(Bbk@|rup>Pb4#K^!ov?=5^S-fZ{()=|2qqNghFFZKWAtQzfCJzQrd@!*Gkq!h;3SQKCE(NyZsk^E3UJEEG0GeYH@0AeYEs)@$zb?SN5YIDY6Vpf>)Rj(hPPh;SD1>3Q;eP2H;2})m$@VFT#JZJ)FSr`?=j7P*U6CP-8XMn}Ufqk{Ffo4<$xMi@&nMW#o@6A)TYn4>Jcl%N1utn`e0nI8wE`?36&d#%|L(DX&}f--@z(R#6HFahtN+4>Z!%j_lg1I^l(lY1qG;^C&OvTR>S#8=c3Sf_(DD|Y*Gl2>VXOSd{x#=YgipK~_v61Ny@4CSYF$9ZY5;596JC%5D?-j)5SJ!kJCO~wjvPUK_h6h{M6Nb6cmh*Z9_Rm3P_TY(n`%=YdG6T1zf4|HNzhb*NX^mol&r;z7mZYge7KUNIEFz<LYM~`{uCkEjK-4^2BYHFnkuYZGxurM{jZEbe>GSyF&z%D!!6m0;Nu0VX&I<k=g|?+8f573pBEXkhLAu{9J<hzPf<+aJW+Frd{Zj<HFe5^UE>e)FfC-u^0B|AlJ=;;lp8UpU-tZ1>5})RMB3OToSq;L8XM{?yQ$T_3mzM~84O$QFu8^|CDT4tdwQ|t@sa@`C#O-TM$VZ>XH!S#;e%MjPe*<I^5<5#<i{Et3tWFPjtA)dzi|MO2l&}3PrFTdQ*Y4qAC>Tcx?(tIOZnOF2<6X?MD$a*Y?=W%CSYnNnxPn$Pd*Z71maHgNZru=VN2+>SM&8dmZ`ell1I%iolFJNa`|Pw2MhiNb&fMn*T@EXlCq*=_VXl-qcB1kaF~H6$YL|_86uU9P0wVES(rzwvshm_gsC^whOcbYlN&=T)T-|sOvm&Z#l#VETe{8{9L={CaM}t?YJ6OE%X*xI;rilbG2FAqa1j0rI;K1w?cIwVR$Qj%Lz~-c@QCsXQEE$B@G%QLl%Y&VL|~PGtqdTuwqZ(+k@TkNSBe;li`H|R;mn0*z*FyE5vrjs1%8b&5-7jasSafboi208#feOO!-cYu?OuiVM_7Y5NNE&+%dTgbj9*%ni{2v9+LLxm3QP?!Wyjvo__<2Y)W(X>eh5pGS;<k^S~32pOH~UsDxpbMbfK@9rK%fz&gho_NWjCsjjZ-*#yfZbDCd<^sjh=UspE_0gY)!|$CN~43OA(XL4+#zp=Xa9C*Y#NpC_<4g;+j@#O~Sf`ej6l*_MA5RdEwny+QWt9<7CxE3ttyTy21LD2M?=JsYji=Mg*av*7Ki!wSy`AF&#`hjRm;=qrl-=pg{S328tr77B7S2*CFl5KT~GFYX{gks?V_Ow%z*LLLZ=?t0N2GXOplqz1kz&LpJ+q7PjT0doX|mmioPN}J-lD8Q9ac}S(5@ao=L>UnUrE@!CVB*zFi-tz@;&;puCUy8r^EuyyAc}<X$uK=kEW&#fE_X)ADfBf(!Kv-R5H0Y^O5yJ{>$hXj5l!qXNZx~FFQM455eGPlh_-rYtUtbsTQ~Itk{`*Mqm4X!*=(x5qE+r*VR5CqHVg(QhwUdl~RFMJ^qrTbNr8?!EZcb6#nUpd{yp@!tQV0~}6V{pX`%P6*{sW}svmnHcZ5chi&#{b1k6@pUF}uEB03%^nv(s~9mUwZ+j`vhI$-0>Bk3@JVMdWV`)6J4RK#LI`A&#<E_yOk}({A#P3?Eko%{ylCnRFeEJur02^hU>%lkL4hQgm~nX5B19O>#?(7*KQ|u-(IQU+po-rlBo;4>3|d{wfCZ$f!W~ZUsAB&Ma`H5^@wxAfBq1e4Oyu=&S<_u84mbp(CU$PhU#p1Eo)bHMT_@7R=@$_=G&&0>BtNLpr}s9vrxCMcBiDRv;bF@tnBa&fXj3_uykEC7fDtjvSYSQ!W*Z&vkF*4ZBq|+q(s7<+-}Uq4u-#iYWZxBW5`SScYA{D;=8j{V}Qg6wO{Y3N0JFUo%F2K)B=7Tf^>xONa((xY^?WMF^+^B5AtIa48cO{`@>YP$KEG#gp3AAn!Kn#I7cme7Y{iI6|v^{gZ!SI@5>qNO`)~psO~MJPi0?B$_{69i%5ixxOe2b7s#jM!~{CO_c)CkTwD3cU&DP?~yb|KnlAkL?|<K^IE!R;Y4~+?sjHy)_Faz7e0H|+c&=;0MrFghGjoSGUbXhp0jI|a=E3oWK~%fgJ^p|(w-XqC1{UY&ZBI5f&$0fw7McLZ*&VKKGiJbBgwjN3t9#gQ}TeClNzT6)EeTl7Ep_ol^Db+wugNmI7J+KI8ZAPPDEpCI3fLwnH&54o4!%@sNiIWJY*TcTTztI#=yy(s*Hr>2cZoN=~&uojl+ih-5Z&e9xK%ujL(URdsPFTk%90dK*}b#HlTQ5;<-Oap%h~n3;liCj@bMrfg0y*gN@VKMH<lu5E0_-3XU|YIgWbkS$Qn<M>BCgucE}0X4=~^;_IRece~=8PTnyrG%`<`9~<eR)E6SoFk#crX?COQ>es(7!yDCyo|g`j)s6+B8dtY6)dXGi^QcqVP{Q44weqM0<T~hTr#|#;<zoTS$!RUjHqlOXsCG(;swmX#|0=#VEa=FtY9ZT2;G~VYXrSidRHR3IBf<?6yP>3yWZe)50%1kkXj95bJ**k=HOV}Oou-nXIGd3$77=2hRSpjQ*#Go`+f~=gsavx`UuS_=5GTqe*~%bSvqW&P!jkkn@Pb36KXyltb8E_)>EzE!lpk`g78DU#%^z^$5`*rGz-wq#y10*z^dFot!%rf`g;z=4mL--S_!vy6Gz*r}A-k0XCJUP~31{OeNIM1+()d^?O9HmorSn3moc(9D3W)|+0hj_;?(N~8dkqCK|MasQ;wY6qjrkr{vkRW*>NtfXL`gX@pEyj-LS1bEqCyM)Vs*7t;LkX>mO!^cajC181^&xSO*#q9CfQg$W1@X#NiDB7D8rlx&WLT4zT-;^$`xXmE(aMnrC13eO~@AE9nRV?@EF-cw(9dHj}-&1=rmRpId>wijjHwVC~tznC|;G!D;-w=E4mWj?lrZa%1+Qeo<JLFfFRu*2UZo|2=U|oJkA!Dmg0`;3i`z&kk^x0iB?jr*9H_oM|!puwZZ+ieiA3I7XU|CqC6(b3s50vdk(0xB+Ygd(9KoUPZl=R9{+_59vSPa3Kng_0~}=ABj6^BB(rVC2FwvY;kuav&{^;Rw2JVnRo>~m@r-JHJiXHVoqCEy$%+Ssf+{3zd{wBD(3ea~NAt0<@PKCFK!zwfn2w3o2$WP}2aJyD?41csbDoI}qsukrXe%*<zx`ZBXLO$aoZDH3$_3GRWO@`;Q8jptnz0ooKakW7j@fd341eku&w1l2>C9G(oSz4Nf__3pUv0|Jqrdhxynh-gN+{d#<jD~stM;jap}NIqf-DYw@kmu3cgswQbOYZS;3bGa92r9;Cp-=iX1&_@4;HR}GT6A(4}K&o2x}lOrTSO}6HseoP(FAw09opZUTe+;)AglQjOW~1sxoRgHmAa?%3sj^HcObZJHilP{U!;+c@~QJtTtt8&1$Q0>1vjVJF$(Fi?y3Ix6#(AzDc0YYnCAJ&LVs`Kt9wrLB6*_DyRiLTw4XaZWcGLWS9sou$y<XP%LvY3tSIlJ<*cEIo20T_RG%K4EHpQ;ZB5gP9EZ!Zso`v4(Tg}(*dgaJg{Ds@zlRl8ja7JGZoS;n;h_i`9twQ>t@54edh8}mg*xTWTUDiEY)RwuR-c46d-$xsZn8{URzhAK4w$uvud3RN<yjt%gWr;8`<|m#A;Z%yJ6SfSWbO#_xWL6DL=a3L$m?l;0bj_HQPaARR_$pLXpT}3<FJ(ByXm5lxDlQ$?*CvurA^l&N@iA)0zX>m}qEj2a_*8!Ga@!+><Rn?4XA-8#3TQG}J)&WjGfJc@_*uFs@ysYAlfDzV8KaN5LS2MNr#6q!qpco92Ygk@`o{@p=b#eU7EQI7LmCP-}8Is_DUzDD{YwvJEpp)}Um8z%L!ub?~Kh#diVw^(%=1Rt@#tJgXprY_-S)PHhhM!Ocmh6IMv^#{|aLTU{{4WI8ySUq6so-G--ASwaR|pPVQx!Bx>^wEIP=P(HQ7){HxsjtSe1e=5QNcqfGkF|87SbsfB6nYoakPf8l&=!wC6?ur;y_()?rW=@4Qk1R?zU}c-CM{X*^RfDZUCq;)Gof@#_zbD2gE0<Q0O1R7A!BIHO#5qG~x+u`Y|3=ffR3sLtd9*j5@(&JWU!C;SW>slO5`ojoM!%RcPz${jF|+Ob-LXimGdWAi5&b+A2aQ=GElH1+kx7|m9UjyCk>qL)Bw(JEe4T3~7qXwfLK4Gqx1-))OflM7L<=O_Y1_DRhtQ!Th2;&{87IRbXtNyrnb-)(Vs;~wt*~O%K<x^n*I$fsld_R_tFwYdMujnQCK1p>>3OfEaCjhMvt7c)hcaJmI@!_P-Z96zXjLuIaaZhy#@dOFXT<AGKa-&_Cwmz_1!B~T0jAI^NKX~{Ht}Ntqz<T$p2mde--a|(4}RrX(Km=c#qFD5Llx57|J?B-FD^0qq8pnHn3MqqfHe}0$tnx61C_{@HQIwcn9d7&cPj^*#5h)m0`WZc)T=Dnoda$i{%KKH8Z!BrxFm-FN0W&zSgHNolC04sk#PJ~kTc#yZ}+KYK74Qx$c_UTB9FKNryl{^I0qlTp)Z1M2`}60t*1TAx;zl%oqJ|K$Y#4mlsg@3IN0ISfGojqFmz!bi^x5FWzQT=*4IsACk~xqeETZ9V;1mCNzx1&gtC*zh=SFe4iv2B-PcC>@^SzrXa0ZjHJfyDj#Vh*s>@;k7|m71Dt{(Gi9fiFe61dg#MS~}huAebf?eoPCszmmkWRt*3I9+Axga5iW|xjE1Drs_cYlcUJ_Pl2e^{X6&W8Ei9}=CUbGEO`1bvM3CMj`id8VFrNqtwL$be)Uz2`Q=|F3IrNjA9%Y%6dq#c1#-FEmUKv38{3Fv6AwBe7nxqq_qsRBCYcmy{pqDdOYxaBEK8_nU+X)~pe;*tyB2(5j!9T_L!EGw}Bp-{%NKEXZF1(PKl)3s=Wtz5@RfJ_c~GH!C94Fx6{W(erlJ1%iZfUyT5(msqKAl5jzu1Dg<@VDafh?gBt_YLFde5$}|3Vpq;i4^2j@l8iSwF$9gyv@+m{OwC-u&O3KgDN;#g&YB5x)-1`@zhtf?nd=C}mH?t+yHGw`C0fFq9x%1Q%Hke~$m&UiP4cC&vlPsd6Z<l4TGbARDE~Mv4>3YUGK{wL%-^vb3({KlR;m5mUqqIlB08MuUkeI!nlPWD!w%050PA0^P2KVWll<H$y-G!#9yH2)DC_Fxzz+mb`iwsp7yDNv%4|mgfXfQgYKRAPBc3;&oqLwPdmH*|Ihp(MbpNwCs?E$1pQa1bGWf`8tElNFKFp5QjE9Tku^Xha;Yr~^V9P}aEEz1DP|rb&W`hDKU5S!+y-`xy!7<5w{q~4Zk5DE13@@g!5hBdiQ<nxJjGsh<2PrN}mGdQDKyrWQV;CLENLP($4i3F@zgU!d;|rHTcb%MOL|Z)`vf43`ZPtZgc!=lOkbFr9u@NEW)gc}#-#rB?o_&fO!+jTyurty~&^t$aBVHW8LGoEBEFAD+4)wpWvO%}Yk;`4(ahl;M8Y7z=K^B&|6}3$(ZvVY}FDZC1`5R}2X}H0)7z2E-lcqIl-uKbWH1C#^5iIkvzQNC}b(*CPhM7SANVAP|Zh)<;@KoNM#;sgSgA|;rA#2%-`2>}5W>zZMNz0Yo&FwgX9mvS5`F~2_QLn4M*%JPQ2md%GLcT#$Gnu$=P+T3TS5U=TX8Sn5pwkbb_EXBxbl-WxwYSCHm^DkpIIgDQ!`BU~5uCVo_6_J%to22&2AG{t(C>ljTfu$())fuUcVc1xb8fFmHE$rh9bCjgecdmEb5pER>eLCkiun@)MG+YZ>^RJ0=7BtOk#Ung+6Zhpc78QmLc$FQt2s0fEX!O58W~Z{+)ue^Y4|N)kBZo+-;~f9=vbJxGo{I`E<i#Uz97D|9QCK3NSLw>)o)4>;%ZaBa5}3y@Syv@Sq<c)JyyUEIQdqVvK|$tOW_(6&#Qph#A_9pcC!kWWP-}->4SN}*VEb2AekJHHBh9@u+8eX_0SZ;i4%84CZv{V)qsNQ7?d*69C3cnq@oc6ij7RD(`R(+3+9JL0GA{UBH=>qdOYlcuxpYSqejPqZ$pk(c*w`MD&7eC@o^fZs3`c3k9~<b;;cYFC5>qb6kfa@yTo4_4yB6W%hRf??Or}^#@YEiB8*jx$kc{ucF{KFpDYJ3BZa+H(b{^R5eG(;KNEHcs`f+0=~xun8i{%t2ptjLk-R99I^Rcgt~%bAFUx2ZX_p1|+evDVu<7^P=!~QDlsd1o@jMhLYZV5eDo^OGXlrKjU?dW6icAB&6Y$r{AisR_1@rC*c3BU>XVRhwV<48Wf~dQTXUh5w_H0V(8a_17iNG7G0|b9{OXgZM+v?DkZ&WWpad1|Wd<~Mw?TU8|NuU7K;!4bLFNPLdh8K22?JH?-d)|RBU+lFI^YHJrjjShVacrG00b}4vF0To{I|>rOFQ0>r`-t3|CD5eI8&k+uKQ~C0B&5rv3=Q+|Yfpoij*zWrw(jZt#wN63t2Cy?G%qxkvf-o*tk5s&HPXT$2hZ+`8i9)UM9{u0<qA+gz9;I(lQcN1CfbMcm!ZQ&cwU70bd%JZoa$n8h4x}%^dUqpk(uAx${{^dsQ$+jy+o1}5X1N-l58RseuKD=hohFu8zn|{OLeVR-S48*60I6(Lvg=Ns&A=V;6JAKgiHSi85h|(P6^&*8rKCw3OIx;8d{CtKsX6Np0MgL<>1_;*=z>a5k+=XiMWy0XhuBl9R8_gNd|5z2arg=ZeB#tyUj``EUW~*VOk`Xv#fmbh;|%mLL;-&wzG0cYA2tvX-*b-QZ+^3uT@6fQB9Z#ha3I#F;AMxcLZ;#Vq5C5N#ldql?B?Y5nfr3oAGA|#DS?m3hrfwk?+SX1u+IwZk4)JPe}ZJ+wdk)Uvwj0MZ?Aeo+-p_29^4<9sHO5>X4WdSL4~os9|cmwgwT$Fp1bq!fDV)4JIAD7Z$RY_At7Ir<iL(K-sBY#+KLXntd9}3QhSk@bWpX5t9u4uA-+O;$|a)xKW01BMpIx=F*`(TJQQ>DRxAd4tb1N8Yr&Ds{T81Dd<eYCR%57v`7$88IM8PT9w1gQc@4)5aU2NHCS@d2$b*lO%uXE<-5H(3$(n39ZEY#8OV|~j?5;cW1eBDj7L!{za_^`LCW^@It-f+cxrh}Pu82hoTeL6VbMP8$?TKN34`X0qad+5v#dbUImtX2Rx}7`(CCD3XBpMj&}HxGx}L=;KXcV1q5hV_gd!!;x1M3;^s@eJytO|IZ~WMCbT3rJ7n5bH9h8kyDn6mJZtt`2G5n}w#XFpX`cBskDS0eOU7mEXWCi{ib&CZqm-FveTze?GpjG3fEB_)7GfOQf4yAWA2d6r_4E3&{N_BP#rppEsYJjm$#1|YAE<$Ll3gbx&TZJLoM*UFw8^&H{CN@D4%=?2l;yUuSvPZxSxLfXhw2uYWxtm49G$Q}ri@R){(#nj%*HUKm#BU8(1wh_Ss&mJ@cEEgZOqh`$w8e$QSkH6}`9gG&Gq!Apm^w$WmJOhWUu-kyxR(g?Br^ICx#TR&K6=d*z0Hv?`nn6wd(~3!oe@q$^+6h<!#9=@^L40hA@&KQzOtDQBB#Z#?(6Pc<FV+*h2JCUjoF(V<D%R~;iFB8MX`JU`Vz~WO}e|;(PdMQ1ZcDhzT@WQK^2+Uh<Of3tANoT*XmypVmnR&7&S(*2}!yGPW8){3;l_L@~3{KJKRn#0UpL{GO2N-voY!YP2)9LnBzhC?+{``M!SQ?$KC=GM%cKq{?C;!S#n4Zmyd9#`J{9aPq(2T_h_-)3DcFwxQ@h;IXjLzSQ_^g^J>%m)Or=8p_Z(Y@Y_TB(`%9+GLWJpkv$r_i^a=MXnQ`deThP8D3e6xV|?Wma+s5J(KNM5zO58P96pQCu8(U*A1(tB@lbB#plB~ppdE(X&sjO^A^vz_Xu`UtzMY#-u-k=vZlrbdbVqk#K;RE)z)qkM#mERVjc*nSkSB6cUmgiUg-Td7-OG0<{&`3dD?z6HDIcb0mV^U>Qg<V(q5?_>L@h7|E*AS{1xa(!ggn=QH~|E56V)FJD!VmMzgGQF!Z6k>#`@u249Je)uWK03pp<cgya$d$9J6o=By-88mDEBga=*qrt8{$Glds?)oMWa3@hgEc;$PrfGVOzxHwZB%Sk~)}dDHQjT}X#X?~L=DpoC_w6zO<`2?DWvTDf3%sVce=Ol)S-LX^Nw?z>cC(hPNHX!Ap3Qm3n{knWe^NnVa50RE@4!#Dsy%H<PV!0O%Ha7e{9#tCNv(Tn5s#FD<JsTHec@|C9c8(k(pGEG}@+>1lpk3OLi#+Xdktc*yFApqMk#TIwM!qX+vPDJ0Mp{KW59)B3eG3<TSXZ3`0e7?m38*~`#GNkp3P}^+yj;o|4k1}UIwUH{lso%dG!(_A)a8m-R_gl1<SN&z;6D4h>I`<_f51V0dN+|k`A<+)^c@f~DrPx5810sTjw!@5EqgKTqC;AV_uXm)&N0wtd<zx6qwzB-6{MjEPpua~6@K9_?IYk8iL+<Tii#l|Y>{-lTRMwbbi^yrT;1B<CFP|I(q%9g)xeYA8#tGLMW7}YWpOMjWb+6o1QVBZL`N*!kXs+wo!Z%NGfgtGLED7=Lmrw{QHFUgz!I;XmIY`#c&!J%$i<KpzaJvoxT5$N{T%>y@VFd`>gu}jixR^=2Sq#8rA_K1L@Hg>hei&l)h=Ft=KFT+4L)>@`b5fZby#DmmcZ%#cjg0dLW;}-1p-F6^2(j7BObGj9pO>dJBJ2<t<?{+wWDip?a|}XWxt^R8PK)dKW_1I2@~gK8C$5cm=$*t&((MR|UadodUbP9za#1nb&GgEH&7w{F#;jHET>fDB3;<!^@=tOgD47QuA7uT>Et(x>1J2AXy7DNZ1#JWhd8IA97#98Y`=3jR6ptS}o@&YCPYOsBn?>qWkHIJxHv6PP@4$?wb{F7iAy`Qxg~_F)+OH>6@SH%2lOSkR8C;edvSAKD4R?YrYF%vS)WE0|+LW&7J*|qs6ByX;7G-qM>)?^CzXmy!O#7PM79m#wzoUH)!=`NZ;Q?nbf@-(qD-npl$QO^Gtpd_Z`h_jSg(ZNbv2jXYOf6g^8<GvpY7zmD366Lqjq||R{Pr4~SyZJ=8JMxnblV9zJMxPpbd*#|5~yVYdYQve1%{`-`Y8_ku}jeYp#$3qk@K(yVMFtyqxwu11w`<%bn&Z$OEc6u$ZHyi;nXu?p%%eb)%jOJnkLe?=wb?RhsfAn?^Gy)a8`ixnMj%z@^p^-5%cdz4?EPJ!G)6Bi<2vvPkxIp3?SXq8;bv_{WcU*jMs2zq0>hal0F~5gU`1c(0^dsQ9caScXIv4ONm)uvci@rg;9Eb4Tk18s&s8@O(^dU{|0zt(a^pE=0KskS(q&?#~j5SdG|P)qD94onJ%*10Q#((Pow)DDJ@<nq(zw6XOTb9?$s&3?-Gli@`}w}E(_SJXb%}}D+sgxzKefIS-Oo!MD8#cr#dpOF@7OIBrEs1M{Vg|0GcI);A!8|f@M=$QBfd^>kF)I%@grXd?F0xf_^Q6Jcxg*#jgEYry)DCQd`YTZFPK5f=@Oe&u#DwZr&p?88FrvtW|CRTye)a4Pu1J9}H~d5d-o;O)S+(0HNu0i~5fF;|^s05O`T{pfrpQ-riLfSl_Ll2GOzseZ0IhCar|>^A9bVhfb_2BEX>S3)**9EffDQkYcoAG5^E|mZW7FQ!axE*r8z>tqB}5E|IDl<m7!CBK-a|A%m*rhTl<!k2zBA2=@VnTBU1g0{85`VG(aT0kcRg09|S1H=LzULPmt0VO?N@k!}hE75OC-bgMn}w8X{|;lAsi%x`x)OACcKLgr&qPq3Aw(KQBI%hbqo{#Mh^WI)nyft`zNj2ZP5=Tl3AFiBu=%BYjR^G32aTkt)!xI9IM2!UNr&@LaVFdF#37;eKAQdCcTtZA#7eG*C;y|tQ|ixK+>i>5cqaNO?)lC8#OXi~bh7@;iLkuy<5RMWZfwQ@q}V<-Bqhz>>txN1RBt3Qq5URGz(t2z#l`p3kx5-3iU5T9?Yo!kUe=O(#PZ!*#SAMp{A)T0jlHVBnuwSsC{um4#fn!v0w03hLrVKE;BdiXW_#}r7OEe(D!+_46J<DX+Wh)b_T*W;3<^lU5^9*&Oi#oWKD!NXzHAoE4Bgt~FwZ-+I2dd}ZXd(8$2r3l(>L68m)U*j#-SB_S$gVl&*BRQ(Xu{OGK2fG?sFXxcr$)ecz)mMgvufttKh__j(c`K*<ci%f>QT5HyqGAg;TGVl`Cm?E)k@1g<B^y)I;w5Izm_jYdv?v-)i;|$oljaaMh-}f{4ydkIGYiL;sWzchQ4Eq*HZfn^7W2jvN?9dqJU#<?CvPrlM6~Glc(8qYz8hrjiJqDP(?!?vD?RcNH-xPiw}F3*O!Ed2=UJz$>A-ky|A$(wnR|a_49g&8SO(b!Fg(1N%1lW2@S-bY2@lF;sYn(ViL*+>@`(=Dv<!wOL*kGFer<6bRf`pQ$w0-zI;%x;z||&_*_7bHHP;<wZ*30_XcrpBhTVhadUkQQ^ZI&$xq%Lqppgx>p_xrf!c~{kJgby?7fo2(=~R?bbNmL3J|zA@;Y5q~$o2vc4l0LhWJ>LVgQ5r+KJf*N2HARLSZat8n95UTqHMj)cu>MU3>HvwCLv%;$=KhvIYc;K`wou|`EPzKoPxLxWE_ofy{v2@7iDS=CT{|;II-s0L|&A@_km=0k7-a2)hZssu3Akss#1m<)wo0^B6w6pm&*b{a@b{?5Tn`x(p?KZ{`iui_k;M#<rk8?={z6`ow-8#^3O|jr#=$5rE8t(p!_-Z@B-F#$RF+=?#%c7AzezvM!F<FhKkN&_$HzAk|HG9JN%9lVn-6%k`|u=Xs9C9DZ6ydvZG7GgZ=+<PP~}-)itM9xyq0$=nh)Ql%As7d1?m8nBsdU-@IZ-?{Z9EIJb}@p3uBC3fs<K@#48VFwBy%+cH(x-p<Izk-bO*9xO^NMPVbiRN<{dc(-26ygv<~s82hcnsIiSwa(rar$Szv^6=VHq0-Vr>(b+7OGn&dX4D{e9rdiMST`NdSh=b?;4~5DRSZ)C*vJoHc+m-nftx8q6&wr-&}zgk)Hlyo9@jDrX*5t?=7cUuG(Qzw1Jr2mutLA@$p@F>EtrhTTmN+?A$wt09W6FF{0lbgiomMe2*Z=peAt%S-M`w0jsFTeZmv8K`xOGjGTlfyCE3FM{G%xS?f6=S=Ci>e#BEOOML=KYyub{>Z9(`6C=>xeYQ5d(nnb8lH^8jU*-ESO=L{K}NeN2o>JCqfiCE_>(pSf^?O)c-_pcI7-fcu*LrKS9X(gTR_L(-L&emnoZdOmV<wCvQQj()7La_4-?Uaa)uy;xv#UQ>TQ%aC#w|PqK*jXaz`7AMY7oSpL(n;+DbFf6)5_82U-TflZDaoUjOB60Z%=AGe+9y;x0gJDI*2skQsLyJ-;aejb?4viWM(^N|!rT$Zag9p0niYJlEN#$8zQ6?Y*Cn-}VrN{f%{f=!iGb!#T;7X__+T2Mh@NF;{5v%Q$E;Gq=g<tF*I=m;=I`0MG)26u%tCaJ_0cn0O|H=e@tTAB^kG|+rq`2PKQ<}^rBg)&jT;NlCXJVMd~Z62QcfTp@EmRp8zXHrf;&s5R827QG$h;r*x#-(0jqcOKubgY!5uy80sYMd0VW9vup^i(oh~~c`Iy}hfU%h3F}8F6w*UrOatV$Jmw`gt!Tg;-%=MomtbEKgludCRQEVH<SrD)YgtRhx$ru_HB7$VF)kfUGZpns*sP|<_JgS8SRjC1_E8lg@x3C3PN<Fn~dy7={dW>7Pja+B9Q%`L;8|M6t#d$h$zrsKlxmODUlz_DL@B}c!OgumV;-UC^!fN@`>}%}6KVZHIzu{O?WM`h5^l<mYS8>pO&0y>eeAzIAx#1&v`i0W~sJJTeG~dx(M-g!e#mng)P8sIVTJHw(VQ%F?A;X_yHYzsPs^$C{jZr&nzbG_%7ZWkq2#rojJREWyNu1&pD?L{LFd=@R>)v?M&s%5^_NZe?I^!QA<RHC3<NpY9X@@dZB&U1FE`SC|au+`PqJGZCC!P&UmKX*Rnj4*@M<C33x11MZh+O^JO5vv0X`yI&;no2Qt?n2~B&Q>=x}ToFY=Lk}u5Ka*=Dz3KiafFu4Jr@;2aJZ?_ZcDD&zY*rR2ZhS15YG=(GuK&sH*DAt#l9B0*Q2wL`S2Fx@GYbplDL1ipOIc=-7gjuQDwhh49JTSbr_&m9@|y-G<@yEoNbPk4Ypr_T}PWFA;}_vGZA6i&oEEi#z%GIf%}MDhqL`jOd5q-5>d5H3fLdVBKA4Al|OmG`V=)Vr>$3+xX~TlDQxsYb#{i>Y7}#9_wg_cu|G2NL6#*lbV}tH9n-)&4q;4_Xp>DGp=bs7G@1H-f~HM8de7Qa|-0Q#C-2jnlL+f(cmsYE%KrHaPH62<JNZBPLw#|$bq(>8|yoEY{gv9!Db2}8DE}ssYsv!iUV@0*mq;PjkiCDoPn=>PaJ>KbSi0pl6pV9A{G+EPK>7R3K5;)phHIUCUBKNffFLODtgl^q*c*E^x(>7RX`hLu*%Gxe4Mq{hrtlT*f+9!;KVq9?3RW>PEKA%iJP~14Z9=a^)!fdzg4?@VGvE)Z2rTIkHF3uK6DYV6D2ONHG$bEBROdlkX@WOlUFUCU=w0I=JQegDpqJAJGgaE#Xb?L$7G><QZpNCnHpPk^C*y6wwuwKZTIF>_@kNDm~_h1Y&+1LA!%bPO-yScHsj2MK|-H;?V#k6V8PMg9tMptd(7)dI>rv_UsH$jAPj<=F69IfY`jsSCCt%}{XzgT%X3$dowH2SrL+%BXU=Y}VtO{Cw5Q=7w;u5j;W6Oy6-!Y2-0Jf1Xtzin9wy<A{G%;miuo-i$FUK7Kq?A_+HXs4C&`=??k8RILZ;zluhJ^>8-dwSRncN14G+tpudzzt@nNDXBZ1?04(^+Quk#H=g5yRg!?OaA<#T_hOqYPBCpA=w^WM_5UwVxizAArLE^*@|4jMyF46gvqbu(=RXYvPpAjlSeHoAd(p2i0d;Q3tji%Zh}l$(kf{3fUK0{P-&5P%J{l>mES(W4C8XJuT2l`L3RA=M6gv_tHg7;D|^E$V40e<1$jx>!n5NIiK8{s|{969FRPOpoZs!8|oQ#xdYQ%CH?cpP5Bl+CAlVrz;@!EQp+1M-4eTf@vah7r>DmWDEy$NC&9uJ+kHy1m+gnZ=hW+3ZsHF7IMEq>>(RTMH2AhCYM}B2oS3KN$1npCug@yg^1KNbX$=$TXYFI?Jm}jTu6l+NAUab>XX{q;S!iyLJEsA2T+6q=t<Sq*3GVg1lZ<=al}*9l{DkuVM{?$6b0zr`oK7<^ya|xnWWW<O9ag{i5U(t6#sN4i{_>Nt%?Mz!M{H2R5;L;HrmsLc?&4K=lr*M%x3kG2y0LRzM~{dgvQ4cE<BUV&YFkZh^ZT$k;ei(yiTE5lr#XHi>PeA<z-~D@si_Jmf>J1)hNqsrsZW4wLFv^Nu!^$Q;$yI;1OL<Uy=m-#4JoO#Mb0?iFmz+tVl^Jdl;GrC+)>qSbV=Cpum>YBct~X#46cpN`a89M`b4Jevn$!>Q={~oC?Er^X?;^hJkO?Ya1GThvs9FfJLl{b{@y|7+3pmvkge4J($Y6>{dto-t&^6wG6(A^WUB_+5g+#BT@LjHREn?4pA@JU5o6R@x_QooD0oCWp@QSsj=ixXJ{0PqQS`WW_CTji#sxLk*9&I+tfVCrJMXo6G*CYQ%>@ZX5sl%jbNRL9Pf6|!z6=j#`tI4G2NCKTX?3i<uhrtKYr^c7E|nAzS2lw@;B60FtQLfPV$B6EBV9_jEM!<k`akFLExVIgI-1S)9YH|7vUnGGB?JD+9Um4GLC5iw!LR=j;&%LS!NR<re4Dx1w%mO)@Ab<B;f#~ku8ZV_D^TUBb-0I0IOt2HdNy(Kf-e>S#TF1sSWZnAcE8cLCCf>=oRhN>tSR$Ci&Vj{(T7=a#-8_8$m(O*zKhkQi>AMlvfTZKSvF3?c|toRQ8}EWJ^m3Zw#7qfMd^8#tDSb2hbE{$gPxwlM)4d)6goRz-wsZhydp#Wa5$;@2Z(stnrY7{jg6Rdw5%f4bg%g`;OY|zS9X&)^Os%y#UncX=_yCIru=9i#>-45*d&kCB>YQYKWcw&=6^Qpy88o_nZq>RA3~#EkUmJOP^TD@5NNys79YbRo4G{_j|Ngspo5gvYdWO4u6>*{a+IzhK;=_kITfaBFhOZ=&j?U27+ktzzF$@fi4@TUoUJ|hFUnXAJB>HC{d(BRc3$-S9P*_o0WY(><uo4NOjAau`}_`Wbz545OJI!w6j|eKHm+qpYyRvR!)#|PGZ1l!JaRFQksyzIRqNhN}^^B6#m{Knu;d!N`2+l4G`#?2TH#okTBTy_2Rcu$uLAJVz?(*@f>-weBxiK%<%aIdI|v<5r(?-MzEe8Z7|EifT&83fOd}-wJd!jF9_lYB9H`%sRVw1`a`J&LDXnj?Ojo7W-*01dqQQa^Jik;p8CzqJYCTRrHy=V(H@u|JjB0zN=724I2br3MNUKVBr<LxS)oJ5$(o$i)3;VrYeF5>#saukwoCi5O`ZI<nLlq+07z7EK@{25md9xG>h;t>NkR~m5FrG@QWY5TE#<aQ9`USjtzSlU+H8g>n6$fVOpy=+1YT%@$-Uh=)48`>*n_sMA($Kv3MSbVTrLHpIYYS>z~HS!bE5j7MJg8(WM^J$M1gmbik0e35Ge~GD2_~%9$d$QEaAikv!CX?IW6PWNzKVFKh%^LDG&h(Gif}8C2H_Be$AQnPf^3GbaB(oIZeECB1vUojs?LCTVuO^0PT>L6tU<sd2s4@I=LLgTpygG0O1rw-ANk?5QzrB4{<ggYuxRa4(-g3(M=)&(t@^lBtF8o`D3<~M3tfy$h%Ie#m&xlHdVKad+GCWEuDw=wsAT=?G@ePd8d$@iya&NQPE$mqY>?cXO(z@{fcMi`5~%ln-sNrxt&2(s+W)$XsZh>2NeZ;EMqmT=KQsl7BS7)u$_p{lxiwwkWi4nS1fAy#j)R@bcYd-;z^{H(fv3TotJq2ApB;X{rP`Gb5_d`nk@@KzR#zqGIeT@cFbSRZm1-QVJcV*LV#ixFNdKg#%ks`<zYvZqk3Q*7aSv*eJ-Y+Q;JE3D@V@hAo{ZkL>F@444b`k{+!OSuo0^w7UjTGS55Or6JjRNxaqFFwLSc|p3xZhCT;X!4~E@gd>04tJO~-MaDu8UBjJD&9DG3wM6_%hkFw<qXWm=@fj|{ZoNK@Z;%cWzMKT<&+DA16kEg*ke*5WHeV(^3xu+n*ss^a2DF--X^RtR2iF^iGbunJ_BZsU3<<F9NG@c&`RUPm_{Gc7;5^S}S5~T-<Xs^R4ZU+`X%u!uo36l*&!+k8K#l|B;3o`HYU(YOdwC56Fnvn_~ka^Pfv3z1JCQH!^T{Bqq(q3)`iOZozUj{X#D9eV*yVMufAr4l`C`p#*Uo##l1>+epYD&kXaGhV0@b}x5Tq;a2t=$6)MBJj=e`l&sV{@+y;QsMlt>PvKDTH|`D4TmaCNDArGO0|=G;E7NWXpq$9%K$}O@VrjOv7DiH7bqY*06D@#I*n^Cb7+sy{|}}P1VrEz5v7cm5$6PU@~456Y@do4+`{<i=W=w1gU`mK^<+WHW_#R9O%fmoy>xNRU4Vg9wxM+TbZD*2S4(e&CdM3oETgbm(ZEuL^oBCiv<`OsZc>VQbr$00ov>)N|hBTkYn_n`;A6)0!@&1fde;X3UXO;ffZ6RT_JT>#U~v@Z}&95pv8`T`WK?(EpTVfKI*9WQGAW^kw8?3nhS=ToQ6TATX<lza|*yQMOufqN*%#}LZD1O$|@i&=cs9ZQ&7Ib#Nyf^Cm*+m8JV{cRzwb(VN2~1MGq3&@fyR%uyy&G*80<F7IXypsv(O#LyVOw-$QxgdiIIAWO+{g$x4|ZcQ6%C{sBPil?iBRDZStjyDzXK%{%TQ@i3q)ctyBrS)jMgJ0Bv&yRHqf#%C#n=okEyVp!h5ajy~^;twr@aU6c%{TmI!(Zhu7N$`ssfRppH@=Z*Q34UNAInp(M1d+dYXt@~i+76uc-QnD{^PWHyZGr~8TTTz->jlBn<Y<zy#?=*L%Wr05<kOK57wo;PEC0XQ25c`nK^+0!ZG`pz4|ti)0jszsGvt37qVX8z37NqnaE+%>VDYzuz!0B_KM}h+9sI;L>>75#3#r}8RWm>F9_Nnf38Syw6W6tUHOu6KuEpzzH1%3&sYo<2%?&dl2ExUY`hW&x=D{S6BRzdM1^IHQ&MYP)<?zxVr7WsMFuU;C{%ipHl(ZG+(E1r2$~VK3ovgJ@qpKlB;%yZ+>Z3n(L^V1!-{=StU~i)dk;PQR^igIYslLY(voxtE4#rTfJ^}LO$m|t}uu4;ij)idB(=T0)yd6qVWe{6yiu67Zxk9^lpy3U>Qs8L2`bB2*=a?KDL-Vk9=Jik@`J%^s#8fgUV|n*mj%Is0^+8oas$TXprS7Ur@gw}Uxte3_p21NiyFm$PdrRHx81wsWevsS|BN%bFaqyMl+dN!9pxW6qLQgi!ZlRsQ428H+qRf&V4$*;ThYp3tgIlDGAtGYFXH|e8r2{kMBYQQ7L@H8J2l?%ewZPe=xYJCLQh1D&M-p(>w&8IiB<Je`nkU-LhoX%PcD*N297t6{sT*HJc1Km!r6f@VFJj8O>kd#VmCr>=$z2Bg^7n}m)(L|Ot_Efsfp;wDAY3WMqJ@SyFU!8Xgvot{^AX<=u6w{qHSheCU$FTJKgaDh`~MV6?{Vxk`1=t)76!enTmn4>O=*Uf(f)*|mDZQ(x24Yu59%HorN^fd8&w2%7i5!Et8;N9GEhDLd!5yy{CabC1p~)q&W<?VQ);$I+e9)ofU8t-RB*qw!%dQeX1qDrsccQg5($(41xlcMOJ$0_p=vQ_O9uw+A~RxK{ONZrgpge6NH789{%W<gq0CF)Sj5zC#$cK^5pml5PQYZARX=&opU$xTDqV?nA-yz9%$0;TXPO&5G~(d{IUf9aePeeN?(jZ*qR#C1bfjk<Bb94CJ58#=thhveC*m-rWZh@8rdapY>d0aryQP1;*4~cyEuiD#?!_YCZGBx-HwgM|pABF~9bDi}WQ2v=*k^rlIv%yjQcubh2-qtc!oR~L%VHc=E^o;ZxlkOI2)M770M(HpTATmr7=fC{#BtVf_Tnp<c?KEMkUJ@~ysRR&^ztSy-A;qu*LH-kI4$ziuZQerE4KIucAsSllkZ$JD}f=<umwpIFWzTg0UEbG>%wV9FXy$^@bwI#!CtSo3@gd9@mFXJV=J<?P!p6%+GrCcYGCk;{}{$s5_lkRc}{Q7O(U$66N=^j<{%(WLYfw<pcLOh`e=;owVuH6^@^J(N$Dq;(J@3qDdi2YTs@+EV%v$MT$rQ+0kxRGefpuWd=5lSZcmbGVG>D&N<d1fy&YasIZZkpoG|9&y@p6{Yl=tNCcSQnfq`g25eRYm7gxXVfm4<#iL410>YZ7cH})hEgRauD4T8XFLot>($&6?kz4i#Qy|FA;i7yH!(Fcv*W(v5~)FNY|To{$eZRk7|p=Gdk*K*TGm7<v6e=ql#A?jN(Wgg*~5D=%AY3HxW)MXsJ;DJ*WJw;zxqCE`d`_?q;+mpI?mP}51W*8)>&~Z4zG8L+83kDy!fojfQs5=BuSRPZ9<n-bi#hDh0ueC&k$K;(uTrgo>eJf75N#j^P$2SSY0?7G3wwJdYpd3Pt8hK_E7QVEmF1BU!@J)jY*yAHLX9O^H%sP7@?u3A;B5Z`5p}}OGv0JO2wqWlo$*?i!Cg2t4N*+dBBLVA#q;R0IWwyh`3yLem3Bpg4N5<!)E*faG^$p+x;XATJP`1pkw~1=NV@ctH^s71H7iV00q~|hIB;N@Ggi@X+rkX14C84|+)1}hh)Rqt`^_r;)ny*Y64QZ$~$!5Yoee+NO#GaO-fI8I3O|Sypj0+I>x6<26u*Nde$*?;_oI2{7)GU4>l+W1RX?*Y*3?%0Y-TgM)6|#Hbi6sp}-A%{jyHCO`576)l68zkaAjVRiyu0f-{fsA!Bl5YY5p3lbi#wl;JYj4YqoE?h@H6m@<nF8?tvHPIDOK1-xb9&(?SO>a6!WAj{xm?pu4c%3oi-2U<LNBiC4MnJEi#>2oz7_UcXAmj{QIFvxR4aWzdFlngT|;B3Q4C_wzS1hU$`5I83fPRGAt}s4hc=+c^`zG+}3m_^2mnCchmC`#Fh*UIS(cSkxD%QeZm$Go0}Dvb^ad?iksCsf>lq!ynz{jc6)1Bz<2R;oup_NKLDaGmT<}~iD@~r_UvLgrAHNXjLtltelbU#E;^u!J3-pCCLr<`JaSB5uZm}epfzY?mc^lt4OG_j$R|@3WiJIT1={UdX~E!6oDg|<Cpa0R&;|k+H@LO~FoRoe75@^vb2MzwV~l1Q=bROL9ay0+N9FVo5rs$wME`(;7Io0XoTGaA=XzL66qS_c>v<kFgy&d*E6YHTF(vUH`kVjI{~&F$M!CB=ZNks+vt=m`3G5#o3lh_}z0||ESj&$V&DCT{Rmj@a7wpBnWhlkWTEe*b9)<aWcw?6UB0Yj;j0~U#_A8ALvvEq+^umcux~}uZVRVA84DUQ;n>97K4YQ3ZeqasTYM9l9{>fJ8naqPEjtyDebUn&}u!Y+c_))s9f$Oj^hpkmziK&yph?z>1+-XbB>=d<nqTPDH1E7wY>~f#@(Opi3$Ox!1L|QI9><@4wwYG#-9V5^LVu1COT!t>?lXby)N?&5+H~v$@V<IKPSpee+LoS{l0hZM|tNSaK)<edPLG)QF1;l!2NEB{(_gYs2i0n1UE{C}lbU;x{H~9dmp08W2hd)ueUBC8MMa!6z-$%wVySv9C*Pp%pQr7?li@@(OeQKp#)ha@M)4ZL?Zg(6Tp{!0}2<PgoIz^@U$T76rPm0YDWI6NeUb(OTE)=)HV3!c10ho5e^hBqo!u;B(+Y)9UHlD%x=egpaFX-&Vj>jAi4P?m83)$JmkUPVBLiQ_<N-Oh0#z4iLfC9SCR%1H^2tz&DGlGPMA;=J}^*tu|0)iqNm$=ikrDwLkrXUEAcOKq4qRs}XWoqGVGROPJ)2S+eXj@JJb<GKXhdZG!nv6+~Bc1Nj+VP|FbTL;=H-rNI@L~fiVm;1RdghB1*;(dl&(QnpjJig-OL!hs?!5C{K+UjEfLKpz?kg00lfYybJ>eDF`ur$W$Ja@lYzPLRkYsGNHW6qorC!~E$P(5KW71LlN>^m!P=H@f^YAsctA=8uMVjva#kwUYfU&`lg7_{LuP|*DAqwRVR?8mlw&dFKEHl`c(#bND0mX@UY<@G*;o2Ok90m}X4)~uQBm}Xry#qM?1Imq+h!U9}P}&~+%@i<OHk}ks|E?qJdtvG;Nw~*~0_u^AzzhQ1?9C0;T>qoGJzPRsUGJelmJ+pNxm5}7ZnZ4KLs_tFqPg@a=>~VUe+EpW-5oS@)@0n+F#2=>HwqCJ7C|ivh93-?Z6toxZJ}q+y#IdsKVcmKR{QMla5@4$qJ)!SI#$u<RX-oXmi5Kr&Xy;b#<h3Uu(QB_ZjTF-_lJNLGM8gf!?5XWfjy$NhNnp01UNXDbe;+JDt%^xs}^+L`Mu;&wrba*K7JQbtB)Jw7*Q&m2;}QhKh6mg2S7Ot>CBfM?I-?zEjr1uIh=T;rq`2l%rl%%ik$lR%G>vgsN3aDENmE=q@f-K#Fq+y#<A%)7Ng8p`=Q?R9A$|6Xxjr?FAsQ$`$_?Bue7mN{mWP+NKfs?<@O0P;U(i6HIm$i*Pl7C@NIml72_gJ2zib_3~{J;WRNou<&a0X(S^#x6+>RdNDgZ&YfgDyxDKO8We5is*<m;l<F+4XJS@soUaMV3TzWq>m%#ue7@tMfe%J7n_oKZ#&@C@h-r(TO)|iyvx^oaZ;k9zkL+=hvfjso0N1^aoyp)2Gx2efH(69WRh_e}88)akTFrVpgJt^2MXxS?HHRRCK*F(yO9Z9T181@D=0E1^eoIn>L#cR8%4#Eh(Ej(#LiX(VAUyLU>D6|5_EGXS1PPXZLH0_nXu+`5D69Ygr`QA&j7b_+zhVFEEG1hfS_4#l1VNKt8dlyp|#qY1fLOEJl5Ud(&f?gX<E0N>n(dNlQ;A^2q4a9>(XEvgCNc^IRo^+jiWk>zo7rVZQXf$d>`nxhx5rPBIBP)h48BrnTKCUoan4-ITMW&$)P0fGsdqiv)<j^d|8oMsnG}I;Aq4Mgbg-M*^AI=V2ZSAnlfTgGv>;gdR_S8gizZ14I$ib9;E6r-TP+MvC76RPJ++9won^M#<CsYrP{|D|8CE0frXgHcl1bYILJxN36+aur+8(ns%_BSvX)1-5;KLk(u2P)vwZi9*%MzluId@ug-<e*(d#_BWvLp4}om9Re4BtN({2CBTGx#d@L5Q`4D3e;ch^Rf4H2B%e-n=66)-@}a%RPfFs<Ieq+xCQxfhq)$vONsI4i7T-#i6LbWu^`l7(eK@MV^xp<d@@{UjD4&@9*c_$F&gCx4JF|Ti*rrMg<)57Tuz@zyonqrg#V)oMFe_OxjuC5#<v}E41RX=w&p=3H)Ke+3)6RCln3KH8-b!4ncD|mjz^|ydE<(>R)RiI;Sal#WbRc@rxj-zEVN*qBqC{|504k5%xA{U!3fv==&x$)f@-Y{s?EjsxKXaF_vlE?_DZqfHetjHOJXS&m%}8)v`auXOJ8O<W(uC|cyej;_!tasgL=qXDL721R601m<~kuVfkOEpEM?DSElIKgxrjq0Xc-f5T5F!^Ji*B~d%gPq_5Y9lzy9r2=QD7%6S)V89mq|19`>-ceiQ|6G;#4DB3)zC4b*qU{3LC85R1kJAxTQRl-XX840ol+<2xr_Fsii-b45I}+{OY=&s{_XKa4A&NER@;HrO-_8w7-gPric!y|kBLxNc>9-fI0c2+Q)GjBMTs+@`wEclACCB|?OX1_&6WE-kX16V>l46APxr4hRzN8?Brxz!*Ku2jXvgI2_SjN)F2l?<9<F6cjZ}*LN6!>~OTU)b6j)7wdEatOmZ>f^?Y3Rf)qIQ)f`fb(K+D^TLI`k}~nTWzh9R3BiOL?E?4GZ^Z^`>ImSSVbdO)neN@?(ap>A5yhLAcKU=xY%<>X_gfB1;cD*bm7Pg&fPcedH=NewPE%QPvQ~4@5X-SKBf6$(D04F}9^+h&C0UW-1gHo~?`u0gEv>GDvk{jbY8Pk}%VWAIV$Dm}>4G4Wm$N!->4x$H;>>tl7xD2*c@9c0BDCs|dG)pyq(LRSm4bN+ieYs7@;Q>KC2~t0X)KtRyLx*=_}efDZyD<&a;_u^;e_D~_>;fOmuTtCqa+3*%?`I<(U_)L{tK(p*A{m+@yHaBUg}J>Wz;VqH+DHJN(*5XdS%3XIFRHB7hJ;FxFn1Sl4<Z8rWr5<HlFaTtIF{Dt(6LtvS@Uo6=fM#8t(!wt}{|q09c&HQ~C^#tuB4U`r;1VGB^#`phN`2j?f^+9(r?<H}**O>qEOMm;NQXwg7ETI(>|qTKlN7R}o}%+&Q6~fjM;+E}VcnutX$uAie)hIzh=(@Y5gi^jx_rem@c#kPu6TbI}FtNP_4q(qMsBq6O*#(FFu_(P`4`iXSw=XdfniNieaDe?VQq<_7DRs>FCrEsA*!u?706&4k$h4fHn_G|d)p?OJrtsa4+Ww$QbfFdy`avaQpTh1?+E#m+To1Q1MjE%_lPEeW30stKjtHKWDQ9P%gy9Q5XaHg)FjKqVsDsIy*{o(N-m+gw4b9=LG-InVqd{-tdKPlS4501s9z)G9VeodJZ6fx66-3`N%_ZS3~=I($R@Xu#MO5whQBs$S)^+}`3ZXUCeRAebo2rvKVmFB!W;)L1%-4;QGFGhmxDbRhzNR0t*hi%A=rc`(`Rhozb;bT>tDI1}_o(ZtBU)EhBvY#QulZ*;y?Y<aPPeCC648(DClKryrfE}`EMVLycW-EK)v0l_j7BK{Gko7!6_uC**a{J|-NeLSrCMG@ygu+b;uXR|qc{1{v@sO~j}o-~oWO9cz0Tag<#Cz!&&8Juk++5$HP#p(x^$_PB*n<hYi58BTh;$T&jhFo8o4u+Zc_<udBxMDijH(wN@Ji)tKu!-WObi(85Fv%b#3n{}xvifN&V9h2&$S#O8zP|0hjaTY^Oa8Zv+g`^3*r)5(W!Tj4A1_5Ye;k@X0?V(#Qsi!+qRCXwtH2V>x4kf^;?;Z}V5p#PNKg0`&a-_&aLA>&1z_?JNv$jNuYNXFb{Ex+j)**1jbi~gO~cX#_CYJ;qd=t30ad148c3##fmWe!N^ad_`<joDO075-H^fGi=#Nq4%g2{iL`)>m|EN;G*A1x_ocl<<oRhaTX&ASqFR#bsn)7Y4f_b3%(%_-~_3bW)iueblcVco&r#R<5jEEYX(rTRL&DdWfC!p^<ND6j(W3V^i{*tfB84aeR53#DxS1z&Vb3Sv-g6ffH#In1-eP}MiHJi|~>4Mha)1r+Y;%}Kw@nV<l9YynI%7IdNdq@7Jvi^qJ1WCWA{BhEUMb5_pofMS8C}l#1Qy3u*p;*<&9(%M@i=3?7pub7#3e2{bYMhrnHp-Gtq!-roCb?ARY&o|wJ$qFe612$ZS|{(tU!otqk;?nqMPx%<1EwYtL`AmqpITGqP|VRbQ4~Z5H=|EK#aA0dFDVUPS>}N|Td-q&ETW(8=u#o|%a6-t&q|7yf?$ypqtvJk`(s|tPbLVvGfsu-S$yY|nnLGadK7jI0E?%?QUkZ~!1s_Lc=P6iZL08pG5Vi{q)h6jVXLu6UGuFyv1k8dvI_ZhNxFj$b<*Bk)w!53e@eB5sqW_kMJ4Js{X{j8101BOZV?@lW!^|yaImQM$UZ)F>jC`r)V0p=n38ihjQ%01l<aTWK&bEX;yZzb&N|doULf~2CvqH!UMrJth?Z5eu}pG5FFrEO=wXIJ6jhTM&tLjbO|86jo#LCi<q5-o8b}BRX8~F|3;L$yBr$Qf;;q8E!Zc|vnyaIU1bQI*#$`)DI^M4S0M|L1J;$KLqtTi?*bon+wfTsr05<NMm@3mVsglu4m+v9i(1;I5oYM|iVi@y1P`YEL@doH<9AWj>257E_7TRTq0FTUxcqt{=(Xo)6A@gEs6_gXlJj_~d5DXqu057NQY<>3>z~N9EJ#PXotL94W^QIG<yl};!nCmpB6d&sLo5Y!P<+Qmu=ElGr`~ZjITq;|YsbM31ktszdn-jka>Cc{wN8A=ph6h66S)AO0M}CfT(a$xkVPMp%WpM~2km~!t%4)7~v^gli)-SrTR5cWsNXDeYmz`^&JDjD3n3b0edKoQ^buGCXu37<^*XLB3q<zs0(NEBnlSiy=f2?po#g%~7*Y=QjPnV53R7aiI<_2Uv1LGVN(w(+{hArGwx+87`DZOAB!!Thf80^@ZTvPt410ttAw!(hoRwY?<jwh6LDF8|gX3<H4F&L0z93Y{vT09L~e!jIn14YGx>jOE@lKmtV8?3kYo~~dCKK4~=LODEi1dg4;urBNMCK|fKb-6gsN!wl+P_Bv$4%t{jtnYuPe)Kxd=m6OS75n@=*g=(QuItYT<;HXR8G$52L(+puTrO(a4D$&(LzMSE<pAfU^vUO@BT++y?pS;yekgDy3UC4g6Qg%C_<6MaA@(lrvyOy7Dond`P_bKpuIE|Fmujnb3ThA`{@_<?)oWF++k{D~?Dp6e(*%^~EP@5NLcI{MA=F$Bap5>;w0F+LM}lLppSHQLiQ#QcU3UUxY}+n!Sbk(q%PC=?R)m&w0$*pU85s}Rl<B4b*v5smPlDl)$Os|MPhF|Ozq;&BMOL2RJKj_>^hyXRu?IIZ#f{rpHkQEtQ<2X_Jg&bgS%hoE>!}I#>Bl5;2o8IQ>du^;%`*w6lrw%!ND##=VRJVh(eS$RG_-}<GWaZ%JgC9TvMhO%p(OhI;GtL=eA5Rio{~X?0ir(OWOWwJ$hiF@qQggR$@l1}0%E%6xJjzubU$@Urh9;a2A!bx4?lc^+ah3iw2T@Y?!1ixRfF~&V`$oN?V`b7DM<QWfkYG`{z+pJECdGWdIx+EIp-ZL(hD+<27^+w?|^t-NU*8c1;Gmp<p5y*R96(g@XVrG1GrZUKDhlr-gF)Hq4c1Tb;IkS14O5_Ca595?GpUzZ}_SJ1Z|}ND3k0s1LW47S$+M@RdHAfAIm&$sEYSF;UK0dvEl-MIxY?hY_KR}K;husCa&>qz>H98lqr-U4Paa8fTsPnoA1{HVj}~0>b?&S36L><5NP05s=Q1qnBiLB`&_Ji3V2?OEjTu+fdPUd)0R*v!C9G`bw#h}FklTr6u15lEUh>J8o6rB@8D3d101n#;&F`p{%73<f@%}jH&Ha+$=Rl!<6o6#i3zE|<IA!wV@Id4O%9-!<hxj7RbN?u8B@X=L%JmON@$uvWH8#r5DW#Q9(%30EPgOaOQ&qwyv%&D%7eEq)b@QSVde-W4Mm$lX{c=+kksVroEG7?p2nhzy90ZR){q~S!1OFty%JC|(R-${(?kwERYB^uQH}8FP4I{tori>TFQtfQok-dMIW}2apIN))lCMrcsh*>Enrj=kt#JZ{yZ<o(2}K7mFB-wwW&wwUeJU3`<-H7xXcj+;WiEU^f)2kYkh=H^H=(Eg(vLL%i-9;L2X{aSt{h4lJ*xc<j3_8vNe3i!`k!aB_m|3mScJE+pX<w0CfO@#H#y}P%*<i*oYI+5W(1B#wVhM)H$&o$$k>)5_;w_VjW-q;Lh(sSyT1@V#r`q_rnjdnS}#$&+P{X|!mS*V1UCcc$L@_7%e=YAC^vH>>JF1uY*3m{<~ql&imkVBgl*-pqOM1BYD`#MOnR!vPYij-sJ@O$rIE2;Jl(#tu<OM-4NhQ$`sm_z{#W2CKE!k^?u->7fJZM_L6tod6aap1*qmqu%;hpfdeZ(NjP!>_HGR9D_u8I+JTe1B=r_(h&EYfszD6Mua~aV2M&n><bdDa1=~?39Zwmu03fA%-R^v&rOh^PJ%Iu*^K>k^~&Z6oej~;XKGnCPN=a~5lIF$kCG1p}2>KSrd3Q3qafrn)J#cO&zfn4GkiV2iXFfCM!UuLrs6u-Q~L!jCg466V<wcpbK`01tP;O$d1(vX`A4=g5k0U7#rYUE9#;;=yP<z@<UHl-Z`;M!p-?o(XB*hwJ~)xzWva5XU+cKq<nApQ!4VK@rz<eIWyO6SE;LK36svH4wO2EN!ytcIiGHjs|<YdBdacQ4k`OhV9_#B?1KS72n;Lq#NFE?WUq=(HyyTzB{!uZ^8x8Ef?n3pw51gXsMosF{o1M+*p}w+*I^-hhB=!%xfK|1&;xQm9c0Y_Z1;laX%-Pv!$*1f4(#l%oIGu#v(*+POq;BEA-cJ;B;w&53r)JeR<i8aS`5f0k(E=wiE3oOD2SOUniAjjJ`iqFWy_ATSSz1D4qXog`?_>ET$^M9}xR8=_Ovs>X*4Y0SyDD#ESM(KN2Vt*0b_rI<{@%0?dz6_%zLx`BD~-3D=O-23Wgq2l17Mxg>h7pRXu#NUjp$J_7F8EO-)YaR_X002fY;Pn&nbZg~(WU))9V7B_o8$FY?8Z9ArPzuBoIl~@I6Xp&)nG#V-`18YfFbc7vzhEHbxPk2wvvb}`$5;Sms`0?$D0JF53$|`YY?1$%GpGO9i(0#Vy6-D*7Jv>>r})y`5jDkRGQ<(!h90D^=-Vd8P@qqX1|4eZNo4sK&ZmI(1ju`|7AuX%^9iQ$>i`qPv9%;1%sW70N)3bh#6Fz5B6|}~Gy&+t^T!?QS$kvb4pmiemuo+OV?F1xQwGJI*O*GdL?OwLLm<|wAO~(hc80`Y-*?<Ou80YJu2LCl6bZEm9nRW}aWGmZ<l5W5nJi=JSbyyBx!GLaEL(;_IJ=0qBx27=C$x<0tWpGy9y%!*U^qp#8GQm5x6^GHS$9^l)P(0&m|jka3xlZP8Itx1Yr_v_2ax^NK%f4_rv_+7Dc^9Sg}o$&VR<)Mo@({%2UIhf1VB%~C*c~0g$LC<4jgw9-AqiD;-lx(tfmmn?f<etF}FwHfsFYwOc4YX;PZ1rrr2{!Dd7xl?eT#Az%sffkUA=`dB};gB*rjS_9FBEac58R12I*V6d0~zr?)9@FGLVp77;`y)vw=Y#9MgVWHzyhVM<Jo5wXZ57pMqOShdcHM#~{39W^7w<<svcJiEk&Ye8x?Qy|hc%=XP&S@(~wt$m0MkfD!iEfx2N{>A?tR81dXfOevdQDW3W-q7%TE_0%cHRu&<ox{vOQuZ)b{-+faJV*$%ORlZH^I4hMmj%l!6WFPxD-vN>FTzyJLTYz&W9l1U6&lzgM^WiEp~fIsQ0eSEj~I9>Rph>3mQli{OctAlu(A|;m~B{;`qX7Im}aWyLdNoXXGr$K49WLPm2hMIrTl&@pJ(By>By>r0H2T%PL$OjiTWT}?vMl_^dalMy@r4RRXoE2=A8g!#6y8^aIv5orG0PtIQ@zTs&PTC;r$pBmvU9$<S8<D{lg`}bqogcpPi{{bD*ue7fP`iYlsP^?`7o!Aw@k!Jcs^3WPZ@5>kgqHL%xT;6*N0?G>M+79$yf0f!|}nUt$yB=Sv=_5F!+}D3<dSD*9Ayn}Gjedn+5TU?{SMpJic?3K7uElvM1hD?GnZDbS>dY?T6?>392CuwR8jA->l&HmHbi{@ztRg_$#(ne(&NQr@0Gzr5f4E;SR3euGaMCm7_iFUkuE^loSn+63==J}&|QW(<8&V8v!3jtFE2&XNgnuvq`872W`|l??f77Vs$2`5vs4eiHAEd-J7^uPWQkLSMTl00NZV^r{9j^dO&(7Jp*>^*kv~qSR<^5HuInd<Mv35rzW<fEJ`BA9V8*Vy4~iD~i2Ly$lVQ1!RumX};ZggQtJEyt`NcZ0zPr0@Xv{%Y9>U@uc!bg+J*XhZ74)Y20w+rDJ{bC7OphS{^=yR1Sj&cF4y+smNQ=EKzUiS)U&T$ghI={Q6zkO%2cuhP=J)DQ#QdL6i@?CRoK?r2rht3%(sO?Fq*sCv>S7%B25Ab4J8%hhMQ=a4+fo6j6)N;XWF#ek;34(m1eIU~dXDq-QB2O*Q+lMoCVz#0~Pv!FGcha6HW-kWpe8tKV8TaR}ezP;)-Cm(#6Jl*OkL#=M40tVX54_2gq4TrK@NiAfC@GFo>M8{(3;5K#fudIK6R><mP^s0TrM3k$to%WBV3h)UF}wvxWrdWj6fmL*ERr+#F=zDtfN0Y|mGb9vPSz;{eYAJlbLb3oLQ%@q92-I81v7AJK7mVKp!WxqHusKFQ_@6bC}0-g*$4DmCpbA_IjVbPX0s#l}nQ0De^6;r|pDHXRMz!e>{J5qErTtIV<fPGNl8&K8>w#^%&$E)Ebuboro_9=~{BBt~&-rPT<fCj-1!A@!SRep*nnS*$#&k$nn^xn9vn?45&o5*=b2zcEs&(4;C>r862uLS`4xA|-m>gT+gTz2YZiK>)9^0ukR4%6tdIOD;()R-@Tl$}c#&c1)t{1*lNzizKV3&hC~a6UGWccxaSRLN$k6G#&aglh4qz!EQUX0HW>uj!LA<Pm7P7(Sh!rc;Kv12b=b8N@aY%#E}42g_dM6-c>M>|;~SLgAEMKn|?h4NSO_u<xH*igng$Y^2oWhEciF(_^_Efc$^Lidj_ol?w|7V_a{y8qa0i_5rY><qk_K4q*bt*AYMvm<=C18NHeQ1ptuL$-@SriT#0QMJe<{5#K4m;fjTA2PIBr*uvVq-t<NU^L*c80Ay`R4YrrUsdm5*LTlhGxIw9BNhN)zh@nVWCFuURksC6cloJ)d4kJ>9t|hkF^dh?wzLq#!{YXPAC!sQ^tHjJuN#P=CbaG3_oJR(NB}cGCVK`ynKsPfE)7C<jg6h)Rbg0Sa@rT{Fk7L~9fz;-{G)J<xAqFp{Hv*0Wpw?jcb;1;E4TBQvqftnPTEx*QB{3j|D4kGjFf~*%s3u`3F~#f4ZLYaXB#1UERUsNZnw_hBDJ@?i%OeIm1<|HnGTEh|`ooy?)bw`22-&%CqzJH*l`n-hCnoPeNNx>!$b9(>SUD#z%<M>Y-^w&()jF!OA?q(_^kvT^ZkBF%{usHxY~K{5&GsAgX#W|{QmO6)_00Zoys-Rrugfa9oT0?lOp%#auxTeB7TDy<;efh0VKweTByAuMKe=!6Gk@UZ)s6#kIIw5|Dt`*VJ3uaDC|z-*V>UQy_EH<!$27?%%LTIpBV(Tv4s-l*I<56tQpU8x+vNBdx_#I>bPmFczkAHKTAd&;D65LHdXXeb$EF&y$z(nP7XQ=EaK6LtTy+f#Gjbu)F<LejQw}!elxQ1zkz#4JUi+}LvnCl^3DyF$%u<Zish-9*Wn0U`$}7nO_^7$yO60bcOpCLYPF$0Xjmr?CR&0U{CKm2zCg^t0R#}WxUdgOiL)lRMDE?}fsWj(Lqb(Q3rkcS?+?4(zY&*F33H}r3b{g}GqM+n(9gLRYa7Y|#ehmn{d#4n6{J0LKa{xN0{nee)WK=0k`+%$cT=qdGO4B$KPV+AT2Vg_+F1TAi=H0q4gR_Q{Qfm!v(tnNZaTIo%h)_*%I}}*usv;c;6YWDg>JMe*iJj7{8BJ1>V++8NgQ{inSx0gg?Mtz9s`sz{*WrTblO<-9kDPR|J!i$WmlR(C_6*81sxm_po^ay+MDy-Qv3cW3T@t8*n2$`~N8}kXrP%(yap=Bjgt|5SrnuQGl()Zv9K3%Q`0(piot`rSD{;ZvnH_;923iw@#DR%)xws2Pgo)I;a)2<<>b|I(XaWH|(?s|T0}*oHF;n~=hvbp`Zdes+cUsPq78Y_<hSl9L9BQWx=K&|ExQy8}>-41E!i-~Zbk*J<^58{c;ecE8x0lV}omYC;?dM#zKMkqJO$mp;cB?gf=SWZayk1ReAfGx=Y-UjpYzKBvlm<Mk@Ozp>*0l1*wCXNX`s6e4YBYOC<2{y>|GqW#mIT4W9m4m<3wEMlGBw%wGm{xNIx`uNqcZmU@0@OG@^g#k%9ev>z&U4*Z@hCUjNm+{=`39V2na-Ugq%0-ER6%5JrED+`G9(P66gV?a7+R6&1(tk7QhUbV&r6uX0J8ZUR1k6WDTPe&EH`CRRKWd34A&ejN6e0O*M`!Fi8*J?-$NfGKHt;f&V^U-p5LhMj+-ffv=Q{L*IskTu7H30I;*(F%>s+_`D<cc!#+qc)>`D-W~>Xezk?`!SF0mul)fW@>HrLKB{>NNmpQ)D<+1}^Vf|_0e}RmrV=~fMJ<Pz>2%aNalbU`&=!UuDr+n>$GxYC4{LB;#^VxLpm+(M(mtB^SIo%lXsLy|TPLq^dOgcjZL6PbvK;7{Ok9q{5@Vgn328-fuXu64O3O!IbZPtAMoi{@_Pj*NCEof>vHo=wbXcNsy#mVBe9&5nK5e~K4exX@ROt0iSgf-3)cdIVS>X!;mBBsuRF4pmORxM!LN0mgIBX5P%)!wd6swdAVeHEYZ%IYNWGNGj3A&SY>Z&=DYdq9ITEuFs6XB#yCdIHb!)9bRSJNl5`_@)-^6a;cEn`aS6kqoAdJyX1V+qt<K3yr7k-wo4NQb{H1cw~*AZEwwg2T!+&Qiew4D%nWQ>q^T5V**(|An25o(i1fvnL8*K+BOI`P$<e#{p+Hi{(c1E!Pt0P}Cv~@e8JlwD%o&xa?hM{>eK*zSWV%PhtF3Li;;e)%B&rJCbnlhCE;c<d79?kN9FEdy86B<k3-54HWY)&gx)SD}Ck2yb9FoOW(z8AOH6#gXtk^$+7WkA!PJ!Mkb+hF|dcI<33yu7nmpUq4sYb<kui4^?<TJ2KSIET%+GssaY|WtoZ~)<QqHK4YaK)c;`#OX0N+~Nc7xE=dEfdN9JDq>2lj70IXo~atV9skXGy#9k5cp1c{e9Fq3Izx-GsX7avGf=jcvtpiWBFFzRISQ7xpS<DUuHRMJ8aCI$Nt)o-cYF-V0y<FG+$+_2+SOLS|`wZ0~#nxw{i_h9T)glZh;0V{&u`1Z#EnQl#D)l@xudD1OZ0m)Q!)q|g;%5r@W=2>Y$>aU6jNr$<G5SFnJ!`#^(5%K@RiXLyr1Eij_{Oh}^<;?sG)l}2lTE%ubdBp|pTR|$r(b<=F(jQG4Mq9=oar05MuB_P-Ks@}S!Wn7<rtWKortB+mfOP$GFOhn`1x<Wq(c3}n8^2CLV-^coOiT_A!Cq!KRCXp}28YzsV1Qq04=x{PEl7G+Nh*{($;f^TqAwQoJgElnfT3pyqgP*sa(HE-RQ0f}*b6-xEFVSm-QF(EyY7VhzdN^t+$cl}nVQ$=NLo;m@r}@M^Hc}7(%5iDixFOoGge5?lJW<K-}+i@xa9!Bk{gk@qEq;KfHYdP?~8(8(>(D^zKE-gW-I{jOZ90Ln$130f{AP-uNbn77$7rnDc3I#JZ7yEd>Wp!E9cmbR??Qo{%TH6+sIA7V6F#*Er{5j@K{Yy?|JeF&#Xl6rbJTMAUXaSir<n!91tDF-zAY9CCI?}kFh8f<O}fKbHv5-3K~x{H6epzhBdh(73VFHyK%A4*kp)9^0K4)?gY3>7d*eF1*kd7Od#Z><1JjHlLDolQ}}?q0iM_V&JVU|r3Je-1~Gt55cN>*Va5j$DxnM3VqMyVOkS1bXz;*+qA`RjIQ($8Qtc($UFw-^bzT<#9sAu6SMVbh$Nn)~a}53>zi**xFyN<{n;9s#y(*u{u8ZD_NkM4mPKEE<A)Ui`7T^d~Dxu){z&QNFS(85ASKkL|p1R92L9t%8gsmvESdQRv6MaF6H130Yd40@)6*jUZ@?=mIPc-v3QikNFP1~iEww8gn;912INrffi1t@+Q21RgRRxR0o^!q(%4R9vla+fg9kB9%!{L*RF{STHuANo!Wpb(Wqo!3=C@xo;nwhok$`PzEZvvo(k)!Y$XqWco!;w6T*_y<Y?rH`{K3McjD8Pr%}1i;Z~l+Kab3-y<etZ#H*TRQdU+31UYFXdE6QCHbknV4$N3uI#QiXKY@*Xhwf2S=l02Ylg+Qtxg`(39WrpDv$`_smDSTk{d41~y@bV#wIsy0Ji#!oUmG^<VLZa<BGF+4MQm0KM`Wfi1}i;Uz*!sWhSlV}J`W({`pKU;MV<m${%JdM+nSYHX0kVb~~2AWh+&|0jq>7QmC_$=j^Rs<@E`k9JLd^F=@)jXM6puDg|(`K#GQ9X&s6rO}&^Knv>NWNzq?CHkHi8S;}n&7*VehaXa~#jCiSjuQI*)3-S^`dy^{ZPA+e3#VAXKY6K`+o?=&E0*c&W0(FfzXCGWc+TcP3kssu(>B;)M5pX6)v}%Ek@0SQY%j1Y_}8R#$#*ron0f_0?277g$%xgDZ6`fE%ZLflgS`<&tjI1%m>~<|WP0DFY8+~+AR(kM-f||!`rT-Vfp7^k7+^!S?E&Mrky2DiLL7`BY};hMAH-qD6{tz9cERXaNMde*qEU|JIA2C?6}&O9*7bs0)~r9J9lOsDl5#xrl+#bp(UCRBO2OUj<&D~a29+hY`mc2R_(KM1wAdR1s%y+RvS+YO<zPGkW!oRUk?4pnqp6%*72r(eRC1`=UMRy3^3kO{@W!IuTIG<o+xM_UGG%|rkWfFq<n%unhB^XTe}yZ$rftbMf_84X+S_YUtBKVhs^bpThUsQCnHOEPcRmv|8!EM3Z*?ob)_ZLlszuZFrE7#RL7V(=Dk2}BWYd;Mf$%r)fL_T|yg^#{d5}h!LAojhxv>s9PZlVU{kDXB)}F;}$l;w+9qG;o+;wgq-^LwF!b$cr=1s>;-N23n)^Q1iD$&bPJ?Bzo1-o-YcpxfB7tfiHflLKfP2H&HvfrbqF1LXYAF5Ff2Cy~M{3L&^CdX<eW0$~LZp&6W!>cQiu*zNZYpMdzKPH>yHBJ~3d3L-d{tahr;Z=<4woIGBg(T(;l%Ah?+41|#je3_MboC0Thz(7S&}LvRA@^}yeJ?vLT$G{XeU1kv#-7D3Ble*K1?83JaGRc)Pg&#8Px(^S^l%PQgMLojWo66eR*YCdcI0x4YRyyMgw0R5pKJC~Bx<}NsDe*F@_!4oGFMB*E3LcF2=8n8&LnwFV15FnqQlbANYI2Hr@>d4yHYG0c4`GK5K>Fag=sqUi2QB)lE@h#R4@{n-top!!6GxR)G%HwH<MMRv5feGQLZXeZZmA09@X%CGCOi~p8#Q~?vEx@WJCi-O?#qFnOU!UkYa$_J%^|k4JRQ*uDtT%$q~^|u8AbdLy9B2#FZ|HOjlBLpMPEl7+s(0rE||<_ynhkXt$<Z<U-v=8Aza;!_@j;?TAmbvLQ-7B!I}{9jG5}=c<WJr}j)QFAd6jT*L5b3Uay__+fr<7G-i0M)=A}Laz%pEc^x=RGS@ci2lqA%&VgiHkXkFixn`VJO|O}P|hutYrv_hl6V9$w?NqjIX?jW@QPH}Zl4JWn)|<L;|2Xi$}_R2C@q0`rapp6Pvw*m6T-p(euN0SVVvX8yGz1``h-RPukt7VM+y_BG29{RTU@eO^FIj<agaPtHxIwnVtQ0)%No%l-npm1UIiRcAdB2e=s2JjfVX1L$G@WpP4hy&nbmaTbOtF{ahDs#*SdT*J=bB(Bi*?mF;+=85FW}7%Hsb}6caUteLvcJfTWV>{JhXh&KkNEhVyiwYzvfI@PF2g5(>ie&Z8-?^X;4g`%UQMhCQGi<pzjD&<&J4s5ePpDY}4Qb?1C4C6~BzK(F}*6mFe1|Dx}A<<vj3kXtXd_yLk7<kQNhRu^KE3RE;R&}M_C4xODbZlg;FWDNh^{d%F-qU%&vA1$7Cw)-Hb5$sGGSQ+ahWV&2yt$RQzqN0;0h_ez9j!&De9)EYCpzH*r=U|^!bko~wy+@eCKuc<2%RU%R6HL!HMuy`2;QF-~-y?G@zU?48L$>Oz(hM>$YAnl3D^BoR0aGR!yY@B^kj^d#r#pOo7gFSK;NQa0Ue7;7ZT8JbNQx&;TJ&bF-<A)Jm$!-wqP+nx&wV717diBLP~jkhBm4o%(osENMMo`yt?ZqNVqb|n?Zz_WKrl>U1(Z{CBZ;a|q5oS7eQmcmF!eS8Wa_;_z_A<p3Cv1!hLW{8c0jz6^U$TWMZ;{44m$kLwKnjWxa0{cexE#p=f32w3c3{5yg_e|!O|i}tKLuQ;Y8GJwL7j8lCP)+l6`41HvsIyE4mSr?MrA^kIvT>=UDjDt{A{XPaz!<yw(PkFQbmyJ<7VwU&I7Y^#FweQ}|IAIH2g2q_!!`D0A(k<Xm2inZX#`KOIDDYpTG>J*OCIssQ4=5$ed+FO20$JsLiuYA))+^O*4l&@e;S*xkpu>aZc3=m5zOP2*3oNnfa6aPIZ5a`6*Jc^fxG^!B>I9>;Fph{z@PD$nQ7rIk2dm8^<%6tYt};_+Ge=K{fUDPJBKFS5{)@oC)I)76qciCLF`SNXzpAbm-Gdvlo59eWi=9TENOvOV4OBwZpnf})5qp>u(-G}?`=!mWeBD^E!DGkk8WM#xT?s1qKABO;m8W^Pr`abhh2w-q{YNX~$q7RjOW$`Dc0LNh%XvgzyfUndua=54kHDm9sd2S7P>h_qaa1v*vgg$x7D%@dtBxsR-0TFH0`i0kwC(9k=fXfh91i9@AB;~oAM&iGQD*bYqS&y?y1s$#l#adRjfjx&J=bDy*~EfxOpun8Mx^S0Ft6Ewlw&4<T;G^<t<_$Pat03_Tv4GwTQ)DoD#{A?!wgh83cuvILMNYy+(sOCs%R>NTu5mtp*sX2GtES_OFp>w5d1mX<IT%@?ldj3F+0XhJ#^QyTYT-a+cs}spD1!Wx_O%&?qVW-OAN?%*tTaQgx)bNl8sjnT^8AE0uqN-^i#jl<%GgsF7QR!v?aZ*e8uFqHm4hD6DRlYP610!lo!%_yrtk9>#cSK+yR@-$-SQvlXqc5u<79x(Pbq9C?Vr3Z+uW;GPx-hz$a=Ba5>~L@vJR0Od_e|*TP1rvZ)faUFZmcBrs2wJPh`57W*W8)(oC2G8M0#B>JB+;^9Vz;+XTf_^rZ<z42kO<Z%U9_34lWaI`o%q~&!s=?3zlWE`_H+?B)Om&ox@YMO^YlIl5odFHBcE}F(faDx{h06DLqLrHptPLLEmx;w{rbU^>Uy^jOjsfbRy%PQ`VNE$-!NdI0Linv3Hr8S|IvwYB8&gxTKk$jODadhd;CmcuX<mOy)50W)8QSrmbH#7zfE<8y~gS4(#3)L1DmlP_06*9{JjH5nhw@1(bi=U5e?2^`MVr7gN&irRtetgFvXL>S$aOiJFm2opSSyS%UbP{6=Zqk6sK^zpyF`EbwrK*@goVEK=HxoM^Nlq;*`(eq8(`18_Bm;0Kx;#&iR!$$;7>%O>WuM>N!!JTE91u+FO^|5g{4-U^|ma3G^zzW~37_e=Lco}PPbOKiz+@5GT7dM9n-#DNW4<T(<{dLzZJ-a(y6NE;vX`=AqqR>EdRY8FJEh%Hm%Jz$amx0_gJci44mL9IDsCstOcH-i{`yt;D;NHa<OiBa_!3eTxk;wH|%TI@OM5$RCE)40GesWY?4ZEMG7XBn`N*dDpkp&lK&(gm&@lTwKeVBN&d{f#j;FxlL@J#Ry;9I=z<>IjEX)e=}jC4PTerz??;ufd|*C!Ml4_gAh+Z9Av=$QeRyq#dn_eKE#1!>c&0(M#Qt?zfzp6)4)tB`QS;y$tkH9k|E|;2*B&c*BlO1rxE*PZQ~}jtPZNmxtp~5CgpA$d?K3hjjl#(pQX;=NCMRz=lvl+hy(6fwFSRvM-mD4wg@c*blu93~v=TiLCJno)wlI;W7SZ=K1Gz*VxWL*BDX{utU0b|NGx{N+vq*s5#n;_NnnkO~E=vzG4NH;}le$^S~C}PNaMXi3@ekN4eTXs^lb9{hK8LY`Pa8-+WB(o*jQc$vc7L_l{s3@-0WSBtvhD8o1HcA)<pggO_Pn11&gcCB{TD>w$&lCx<|ZGyZh1@s@>#Idk?;FzZ(skOk+PZccChc9$RE+L$i{SkXu!$p7$wu-Te)k+W{}fgOb(^u)yY!iuz2k4(C~Q<DR+MP?jC>n>`KJJ!~g`>RlhOh8OvJj4|9XChM%GsIh4{<^U7BY{FC5OoHV3SmzHJqyGl&Kc2G!<P=-FW}Z^+SW}A@0%Ns2UE&<ehD6t^sw1Hlbk$B5S-KP>~29F@b~$N3Vd)pJ`nNaD#hWLxa~ma2f;3+eKTRz(L$*bnGO}Mi*AROl7zu5i!k{f8OFVFb&_Yh+PK=hBkd~lTnFbvGB7~a@58#IQ0sB9+_;6c9wpH+iZA&`K3vEn5a8*TAVml<;kS5qB2;+314@b08bGNia-#CYI!1f5VPNf0sTjl%MhEzBpaM#q10mS>R;^8h=M5i!!G7OYwYbptroA~0<YfJzA!XLoItLipK2`EN<g&&GuGjQaK*ce1T1Mf)D&5Agr`HWFpbB1i8@1%ZTs)uJ5rT~io_H*OB_<j_CRmR8lXc6+L!{YOW1Y&oKokIu_(QyF%GMdI3bc+O+*=ZsZz*aFMh8bEUT|<HkQsL?7%i7ZJdJ$Ur(mCrWp$ZHi2%osU*sr)2$z}0+Ay(IuVWF6YI}IPBXFRdkj6~7)iq&(q#O+gtksYJfRUS*N%Dy`b!N8M!{YO=eR2&ic0V4QvI2$4;Kb>Fzj;IKx#7oU!UMwn<QD=Vg%h;*K#OV3v)1Q_ci41-*b;U%!^=OuDVm9C05;WYo2PakWUEWH{nw9VBlfMsq*Kszcn>>#BROsQ34_r!%K8tG(}9h#;4|fj)Y`4Zs!Da099<1=rN(o}#NjGc5(P@sAb??WEu2WSAt*o!TOQ}r&r+7g<;3@<AWTKZU%owanbd{c<tiVRWecXWe7g#Tm1&4=mtD^xVJ!HV&~SZjY<fH=hnNy5K`#y$ZF7lHfAT2@8Vy$hhjvs|kN?7z*|QW1oemO<t}|?)jL+~@c%Cdy(asZ3b{|cj#WUyl94NnXV!Jd)b?y4o4XoX>z09dyEFyB+4fCk*fAaxSUdJ*LSZ_pOXJ_R;Tsn%cIdFnB6~q!*5(UQH+lR3+k9B)v`-#fJiSmv*_|H`*dN!6g+4afI^-^mpHbb<n+dtA^q#g=~!{f&WfNa&_r`vDsw}Js$l`gd>5L}}h!Y2ZT2a#S1u04$7^(U4&<rWBzokjgWiSG@&%p(t|TM>-o;Pw^^>d54yU=;&c$D~_eYHwSObjAvX*mWc;TM~&_z>drC@6dWD0HPw~s<SDqi&+QugI5gM=7zw7Ikx2qZ}axteUl^tI=u9o=(RW1*b2bqLPb1XrW(tF9HWWl$NEKl0$veAZv#ejqsR}p$ot5=lu<7xvWynM515hDq(H@P!?CLK($<Z$X87pvA7i0U(xSu-?^da8iOfiJmXj~wdW7et9=JdS!LW56oQpFp_a$A>4#*Q!)g2bx+n@K&8@_m%GVgO}Y(~`>+H_|EjJsjh4yRqOcb}Sboq&Gu8YzBxMj)@3st3)@vu%Cv8K>1k#USSq>CA;Dx=JGSm1p+J(V9K3FMm=QP9EtVoaVa1_57T_p?zzuxA0~+F9ViY?F<HQ<_VCw^0)Y>Xk<8DZ8S;~;t?2RCp9KTih!*6t_Otm@Gt+hsrt52ljn9HnQ!@Z@DA*u+Wh8tDx-+SkP4Ux{z!$!f~lVsJ?@p=Xj|1E86K|F2!PJlp@%pb;U<cDs9F9a>5B;H$$%6W_*m`884;4&9i2ZD(XMk}v|7O+naw}fkffbnabq33ospY3M``2Fev{3<z-Ub&&J<QVP~|+nbMk8Egc49b97>!7ZPo<eUHQFw?ylK?HLVP>lY96vKR&e?<qY$NY4*k#D7q4d(Q*r;&x8k)Z}0a`tD1`C6bjV&hdozDi%11G*imv9rXXT;>8K|7>J1ffpDqyWZH&=7Cc>yX)E^PqW_hcZbChYfOpFdlUfQT%WGVsSn`StUk)UkjK9{|;5V}kT4xjvKS?;Xqmcz<7vQ~fbb|LQnyA!DHn>C8Y&E|L$Ml|I(ps|yYOCy%vrHN5U%3EqW*D3*1QB?+X96Pl&lsY9Ta<VGf*L6mUuK0W>5ts6N5F$E3r~7k47hVfw9AIdlho`_KHp7r#!<^ZD)}KC@JfFAy`7xu~p2+mLFc3wxFd@|^SRXTwwd+Zp&09EQ_J%}2O`L`LclE?WKs6Md>`IdQx%)4QgyIs^s|B(%Sy|YL95W5O@M-7lw_`>&5!Cpi-Hj+0gmy`V;2?{@d>5DT6)6F66(-R~2c^JD*6dv{#}OJUFX?YivIc|=)M6wUL=|xOJUZ>VwH6Omqyl72=e&*#PkdO9(DlYDu277*7%U-URp|Q6_*;j_mJ_331H}%mVk&aGMqhb19H(Ky_wXq7K<YIJWCAm1QeVGtUkjNBOsL}smTR<dE^rG?nZb|HmydU3sH|hFYXjP5CxF6IP~!ITW9t;->y;I$WmR*Y`p0Mb_%ve$9R_Peu%LF{8R?khw8_Jo5~3SFYX#9HEHwJ(Yy`Mh#QYDG9Gr&1ca1-Ea(s4!=CFDz;sQfzRI5;Jfll@#77iaFTQA}c8>g(9bg&k+3p^$zYle-+%oR{H0#o8M!wPNDU%6>B#}=>^UygxDkp<-%<qU>Kq@JaM$`h@CF!zZ!FsKV`C-`Y#BN5LQC0nmW{oCK=dFeFpb>1}iAU-j;fE^P(7zb>@2v#E<%fv*dhqNr^?p-ZhNN38!%X-ls!Us^dWnT{<e<1#CJi6oQ4A%}5N`lAtZbaA=6SjTKk9U1pvdAPWG<e?CRdf+hL>oa&U0&Rs>a;K&Gu0VYPa0bc>9l?>fX7t7(3ICUR5(#=NXPoKil;VBs2D_H-RV!uwSl5mLiLKTOLTW!^%i**3qt&#X`)5Gk+!#{@IS?1E==T?C*V}wnH0oYQ=I{O=+OMm7-*zTmwL2=r4Oect+)1W8uZE?I)y^H^KH@%8+=hw81SvQQUHX=QA@~GbqZ8pas-G1?fJ10JG$Z^yD$0B3)<VOCo_?vxS4f_eTjoq)NoOx;PZXfwjn4ypfP&4sU?Qr5oW<=XI<2cG8>#_6<Yi)yCEFELKGRlI)8jq6RuRgjJXZ*o(E0b3>)T-<@bdq6ln}v^h2yhNwWa~AW8vwDj`n41ALt>(pcoWBxa06Kb@N$cG2sA7NUe2zYSJwGnS@`SzsJ%K!6&RAW4NGIp--#KaYuHoC{2gxRw$y8Je3hTJ!Z`#%LHzSVl&0_q^7Z<bP_@2Ys@n%le`tEB3`_`Twtf_k}WsniZ`3fd%#~aW^VibidxSPEFN9l0_K<VGjQO8cN9WuOr#j#FLh?QeRJ*{n#^bfXybZ65`JZcO+~ep5nk^&5FBg*7G{QS!dq3MQ4Y=B{%4|%gw$i+CJuk+F`=(?pux(HsE$TK2Y$>AhigS992c@`mC3*B|-?xJ7lR+g_x+Qug1Pfl@&M>R%fwyc<k^Rp=C&_tuXRRvb}OWbm)2;MDdnuS_wcLjD7;5nY0nSu+NDHCkZqi0EKI5(-rIqk%UuLqGPC2rfv>wC{Tg0Gx9U~4o_qfWXx@YL{lJNziX*A6~f167fr%UhEveRAagi^aOhug4C^@aG>9}sVTYY~0abB2KaSUjQ(A9A*6-@2R8oI51Yl>Ya)=O^*wO)@AEr*_aMj6Sw0glX>>^71m>5*+!KK3Fpv9gr2xtrr%~u@9JxOBGjjo*^mU6K|XR%^=z2p4_u9W*YT!VeG11xGBg~L#{$l4zP&Ql9E4iR{YkC&Xq)|#j}i!u&g;EY?7Avf8{0153)<fD?s^Kh{XIG@t~2OjWbxj35?;ZQKq^$Y}p5Uh~`qf|@jz~@j_JJgC;TR=u^%14l*rq%Bt#K8|@s0F{@oJeR35HDrL3}3(Ye^0jEepdqf$(-tvVq{dQ^&?~;#vgPk3RL)Zw~=n$gN~!<x}>gd@!V3Al~$0Vsq2e~Cswnyj$J8{j~GP68wQ*3(^tL*nHvv8aF0o+g5BKnaD}px_+t=*j`MRTJ5I5rzd4z>vH-dK{k{1E%tyO9q5fgO*eNczlGn{F^;{hRE_qmlJA-OL0*)6c7C_W1p%(Z+E!^-3vS_h@va^-16#){N7sYc9R0<-+(uo`7hnJxvA62O0{nxMi8eD4vik7S#N#Kr%+Az#8!yH?z0e|`z-t2Pcm-?X$aoUxqqk#U95%#FoYLBL@=Z!|>FRM)H39d2tUG-v!(8}H!`MnbnAtogkVvI2nW?sPoq5;1FUzzmMY#`i!E+7UeKhCXSf|~h)_d-TKt9-`gLuVs3Fvs<!+wZs5Y2W}0U|t6+46a0BT|1egmY^p<@F!H@ob*SZw#VbS);U;Px;LxLHJy^7>}2Y~$xgrnd>k*-A&u@TbK)jaYAa=ELLpFNGK|Bmn2K8(u(^~Cia=TbB6zAasP4|)nd<J0{GnSTX9G|uM~#@S<kT4)^Z;p>^9F*VNTr<M#0#$~<!9P-K#!Q^i{eSCbUK;Z!4Il_;9qL7rQFQb8(w>-n`}H}_oYSw-|tUV$7)ZfJ|FgHH}n4OZ?g9+{@?9?T5C^^s~n2*cuFWwp7n9)fZkFL@CN7)N~3HWh$NFBpo7uL<q;dWHZ!waB>&i}dqC9#UstwKMo2Q7gd_tLnErp3W$zz1uoNqa0C@x|P%xodfW^y#G<4LOw;)0$DuuvS&-{AZj?KpOxmn-ci`!!OZ?lm772LnN6R=l^ms)D+XDJ>8HGG!<xNhvHYJ{g)8|jRaxYYG?i%nVr##RLvTEu)3^h+TE6*LuUsOhA!VSx<}81|Rxu#s^B*niJt0Kp3#9Xh<E__RVh2~*I}LLbh<&z&}A)H>^bF0HpOy!fLDtZs3f)%(@8{-uxWUr(hw=bVzYJQ|VFA28-(3yWoSOxkvcVX>igWfqTvd5KApwo?(>He)DeapnDzpI2?ipv+#^=+?#-8|vdzV{d!ujGuvUv`wkg#w@(}G2Q~Z^;)Za`;g8rZJbVze*)4Vt}N^YrI-w}z%1%R3s)cWzri2YNU@3(B`T&IlFV+vk6{^v)_N~67#7pduxAuQJEe2L-22;MTh!`WmC3hkCZXu*_qCrJHf80tvb>ba%a$$BIZ^iaY0bain+LV^9AzP}ODiwuSXW*)eu?b_VP{v)mYUgTp3bQhV=>t0LtKqWPZLpKdm=unggGU{AWVw<Oj%-my{3zRSUJX<UAG{O+lU4{qK9cjh-Q+XJR-zG4~$vnwf6G$LdDLSqjogW(H!_3Xul`rP;RG;8Eqf2@JIOKG491@4_2QZ=|B=5Jd}#^wl(GqH)$Ekn5wPLCnZ<)k4GM;9tMkZ3Y8<hX_0whFFe%^D7S1`LK!)Ak5I5X)O(!Mg3!`AN{=T~r*Dr1-YP1Qt&5?+d~0UWtaJc++)$``KfSn|a(a};+}TPmT7;r}5#<ZqD5SFf7-P1?3`Nr8a&?K-0s?BB(uyUg<Pi^^x7`LJK(~DSVb6K93JferG3|Uy2}L`%Y_Q>k-5Ljb1h0ItxZ@2-xDr(k^~{aAeft$$rKL@4pH`WKe-u$da2I$`SwP6(`6}g)mQZ$ivt?4R<SUnO^^!v%tkB>Sc4(HZwEwY}N#eT(?}p}!&G^MhhC-dmV03g)B2!5uV*_<2>)CB@Rp*wwGYDl`Te+13mIZGG)&R8XcC-v2KwV+nb}CKh;hmVYn?&u4;p$D>;=2N?uRC)X^D#>^{I+NHctAvHBhl#A$lBZ36B~<d;D@Hd=1HmPVAI*u4_pQ>Uy^J}RH-B>XY&u=xe;yB?VKo!oI|1E1PLcN_&5RG#@n9z06vbVqW)K;Cgo5=jM6BZND;zYab+JB7%;4$sQg@}zQ03+pgO|XENo7N%d%VCM+o+tv@886xU$Rwp}Z>el4-#AsxomQ4pt9?5*HJeN(%@DX;b#L)`|VopV!hk?<SgXHuf!*(JYvI9aHP2FY5#$fxub;xhez^u~|{Y6y<eg#w6x~#?MKcOr{S!VX{B7Ge6NgpWJES)AQ3+ml{^xa1<~4LvLg{W0}N^Rq~ONLvpl4fJ7p2r?tTB``l11I9$9(hYbWU8_l6FI&55U9FS2rSZ6f#O-@cus(cgdFEm;{oyniZe&zMBz?E5njSUTqOwLHk)tupEXor7|MjFqT%cBr0BxK{g(`5ifR)3k)^7%d9NnT<yr{w7&<ZXMa%AA;mX%&%Dhj8w&v6{^cJI(2EKpoDLT+15ov@FZgSO*}yuw_vY7ZH(GuT;6U+!01iYiOhC@}5sxlTfPVGo3{GTuZGExzR{Q^RHiebNAK=bx|oH%q~%G)=7k+TZh1$M4FyS9C+iKm5TAPwUJu-xF^<F{I2xgn&H^+ka-!sezRKVTl*NMISjB-b8@5Lh`S?__cnNHw&~3x1@FJ9y(jzl4VG2+eoUX^@qCwH6yw}~>G9AH5B8qs*PpuktDVa6WVFg_UvmDx<4<CZq7srE^`sBV!>PLx8Hv1Kq$!)+^oqS!gNx>tl$1n@vPv+Rz~Bj+5vcU|dMO9A0Fyuf7#fcV#NmK277eF~oahI%!AO-#&V-2JN;EbDV-U+&!U!S?5D3V~U@#y6PopIYunR984pQeNE@){+e@Wq0bh~jwx`|QGG2+0(MEi(J(r^&Go020G*=OB|lm*V2eHDE1iaWk*31iwr7at+C4#l3Txw^ysT<$gF|G8L8c@q<UjFcI{%+-T=8qcod)Dw8`5!rTAA6%X3!#9H&yd|AnP4pv-H=d}@=!zJg-U65qBct{kl#v>}lN8J#*Q93##}Foph}JkH*NuPYk~Bbko+$aw7t+1pb=@Rmo>3N#7bt=AgumuDQXEEp2IG~TPuCYtK*e+^@uC4EZR(o$+x1EkzeqY#)=rz^HDsDG-(=@`01=4OqY^2!PP;@ihdbZs2_$tlWV%+4uviH#CSHe&=_KE0!DqKw77;L>JXI(--Le4o%&Z@`tTc3l2#V3Cj@$di>XXazD<Y0Y57GCm`X&UY6LB!R)<76(WRtJZ2?+$T|90nhnUr|yK}u~B?<V10C}%DYyCM+k;IPiH@y_#0pgoCErEi3Xrkwa4vG*EJI}mTqKIP!sb?YuMfz|vJ4fTh#8Maob!mQZGE#kLjBdmHs(SbRJlAiYXlqJs23gKtC9$m&4?PgLTlzyqj7?(!dvYRD@G|MzM<7VeUK~Kl?V-h|L7+=^}V<xtls;sJHos~>B3_vK<qz16`p`j6ZWCXC1;U&=cyUMHPfX^41pdo)}*UQ1Y$~cEyh}GEs*8dnyG~o|Xn+e&mqc2ZIOxi%s_ZA@Xwmucm2*hzLWE-e~nsi(p@_*PW9d3#=W>SQNR|WxSOQh?b*)asdTbmKFC_(Z|EY&HwtcnA65qt>`ICeB>f$Fcq4ay8ANGERVN=vaBC*t2`Rs-SDitA80FxRn8N7oD0$AN|I-<2%DAWjFmbwIAY*NMT8Rj~+Zv{hk&Lt(SozsG+D!&8U6aQyqb&0#;eg6v>h?w5FzzY`x!gPITT=e!+5>q8YUavYMXMXB21fTR>~C%t11cTYWn{Hnx1+<SGB;Yn#JCC@p-zN5G{`AdooE=7WDGq52nJU)udER0-PIQFv*?o=TH2OhzONMG06L#VFf7qd}-pt2fiNT@+8;K+5NPl*XdFfBa5_AuU9nb7}l=pci;m#v)yg^<f&nrjKb<>IcHfLX@%ixt&NyNzjhBql|&x#v=*Ie~q1LS456#>!tq**0Qji(4*nj^Z(_WLX#`UK8-bhDp<ksU&6G#J*~SB5VA?Mai?A6_|{xZb6Q^*l~%yn4~(Frw^bF*3YaR+o$^o6GP$5h;r(J{+<5H)23s@Mq9Is5mt04%A$n%$X2ZX%xuKSIf7N=->pTsM*Ib1w>T&M0pRx_P$=E})~#o{4l+F@1{@lS$^7r-iBSbH6s&WvY~0C0ihL@0W%UaIZT^jfj&Wmn9Z`qLvgRG9P8*Em;JICOn%0f_1`R-9FG$-1Jx1DFVaL}K2-!onFY;$mBVi45>S5h6wc-Zxy;Z*}0M%C%umfN&BJa2Nnsl9=#nbf{3A31MCpxs)ry{tSAL04r2i~Hj-$au#3D~HKI2y={z^t;HZjD9>Ksxge2Bldp!EQ$b6B$5J1yU5SJL04ztM1^Zigpq<W{+#tLveoraM5g3Iiu<VO{*;AiWH90WwU7bu^br#;@e?o<qh6>r-^0^Rj<vsa5xkL^kZcw?V$fA5#K7O3cKbac}?ug=bIaO%p;L@(OiemAu+;I%~zS3iK7z}=Og|rg51eu@XE4^{#6)DO}(BT5aH?6E;AhzT_ur8n|q^zV@N6-I@uW77Ml+!LZ|j9F-M5bLHmf&)BLMj5P->uIR&AgsXLE4fpJ?siL%gInH?{ig^R_#SkuoCgV9T4Y+@Kn>dQ3@-6*$ayvh%7OPn)H=&A0`XQLeg;KA+8I_?L%EX9#*tel|{JJHfl!yweah@-xTx&B=A+HOr|3Sgjnps1r**5QkfJ_?Nj;9|QAMDtr*yi6!nizTCAZ=k7x;oMF7!^u-EhLWfSXu@=gLJ4OS<ekyiuAy+`G*kJ8(qG~o{T&COfR_b>G~MC4f_y~RcmUg#s6pg5C6GY*una4uRM`d-9Z=$dwpAhV6py>lTv<6Qg9X^>koel@BQVF8omTC(1YKYdR#%ZCw3azmmDNptt1zr}Vt*fl?7-`*S1>P#(`Jx7hw{l3VSeG`=cz7WEG&yu;u|-6g?eotb~r{g;T7g0$);rtT6u?AY1yW$-T(rdN?9h;-g6aen6#=?pN58>v%BX>i)$cS!SW^#_u5tmk5bX1?#_kGmg=(?ib#I5rSm{_=w?RIhgVT+3>N$2SK;KX-nU(UEarb<W&<Z8_{x7D6+Cl63swTw2b@iUBvJyamUp|T#+P3`EeSc7_n5QBBmMl74#F?hN>*J>s$YV>_;AM~LOwS|xLYwgbyrV^L;Q<$$n{Mo@ss#gPdMS}KMWlOP~N~!$HY9B9I<Iks>rpkLjr`>{R5@9Jdro1h=>8TBhSEQs2^q*Bs8#7UYoe4S!modAQZ`S61<^-nZ+#41TfUfWxZNdi$Le44~CeXHVK_T)%gM}x<Q^Sim5>k@R+@ehG$twnx7<+Ml_d3s$dgcO-eICCdKPJuQLEgh;TCR{j{hqSW&*aMkcC}Gf0E0m8zi{k&u|IU);0-VELK^#}$Bflb#pa%E!$$yOS!L3}Y=ji)0ewR2X3R@`>FgYOh6!YBb$nC|uwdI~(T`C5DX#gSauqwcQWxoPCTDvD&_QLM>F|wqR#;ue~Btxpi2RET(D7f%l>$Ws|d7A0z?_sI0r&^%7HZIRU*!%t)~m&2mXx|A9)j06F^zm91n}1wq#bNU{pjfr%9TdMQ5=SMd_Slc$8)?muajyG}u5r1*bN4I_b1Vo4BuTqvMN2JF}W<W^{WveAq1u_ziezn{W@j=&T>b8q>5^`Y%dq{dL9%m!Frfe+(tVyo|7Q!AnMp<Z!idSqo9pfi_ZBJNf~1B#}0OdkIbkZxaK!8R}*ICWeOcO`yj4uBU?AHq8(8IezslOPOQE0pjVE#qepA-z5p5o$=t?yMsnhRu-B14M7Du~k^z=b&*Np8wB;;wdAhQNPQCt<Kp2Gi$h(C=0iVZ;z?4_D)~dGicS|W!ETS3v4)7hQ!C|rGBO6rFBZ;3}Y-R(kNh%q6E;Lgoo!_#h;_kuGyHfw&yjb*a&KqwqXG)nwi{^D2R6j-yDK-y6-#ha@wh%{=)AS!LyJCf*t7Xx)bYs)KZ9ESu7$^0f~Bww@l0K#PjK_y0JRiQ1Du5fqGUjS9c4~jFIP%j7?JQ1i?Z|8leA8b#))IZx=DGZ0*fu(j&%JY8Vw8MzJNzhP7jSx2n>^{49MT$+H+7L_tG7ulQU}k1NhaoKT{^+sUX;HeMq+qI>=!{Tp}`3SEW@loy3S(Tj7;;zJ`%Is*{u!_H5Gsn>$zJU9K|CrlE0=7WGDC8ko7eGr<D4tF74x8^545gd?O9g6Z)k1Z@)b_Xo4;wdZ4tYa}De*`v2at0Vh)fDH8&A8?Jqvo8bOxXf@?LHQ|U-iBpaGH~=MVKVv{JJkE&<<{BhX`rJS?SK$yiw_5-H{6ZC#78n(h_dD-R-h$fPN^DKu$cv`5<JI%hwj={QyFM?d0%a{W7=*k+;1N8fAb3(l!PC%TT=3+5H1bqGaYGCH-&<b+sqzEy-W>x-@0ix4!#yav<tT61Ny7^7pxaBQL#|?^E(=6*=Q5^D`>PXSE#Xz+9~GF1YRT?*~_f*<UrrnR|s5zz6UOb%VbGL~dV%zA)LKLJEp0zUSe2;GN}G_)Hsjy(X>oXL0bkH$0@Z^KsAju9mmGlrf~N?!yR%lmK~%EJCEZ!gXL1I2`wz@icV>Zko@?{a)0qAZU?9e*KfyY0TFj@lB5(iqW<fgD9{1A=bC7B@lgR%(2C$BezLmQAgOEN8a!NhjqBrIjA8ySX~<Wbacj(iqr}Y1yzAKrlB7^OJy-Z_FTBANjy`~fn5Y=8__usMr@2+`q}$@Py|)7IW$+aePg`b?9a~xm^{Go@j3q+RSryl{u5pLR82aLT%w_4`Ld6KZN|_!O5?@#e=4}G;8qJIupy6VmSJ4w>0iID7CEdDVs2sGW|Mr5IHKJ{fq+h5qOsRO@G_(LwSW6oU%MUI*cg~@Y6$WJj4t8p+Mil3<3kiSana^+<WwR63SHqv>2I=ZatA9nscMx0p&X@sM4R7Mkgs`za~--3<A&aBg|<ac7RCsb(YSRLVB0A<8BfB6nWzusB(sd{t96*O1{45-DPCB|c^pfRy2ZS&wfjp)ZxRj^y%@rt?^ETC`LsR{ctNAXe<S8Ro?hr%_`~45qXap$&-nABC28^nn7!Te!)3eqqG;Aoj<`80;O7=I*~c;i|G7N>#DiAM9zk#spiwnfg8_c<2C7?dvDj_P$eRE$P;LxRR>4>*Q6!aN&r5Ow!%_)~FHOAXiS5kQ6wu!!n_!gRYjF?rpTw(PvT7%bgX{o;xRkinSvJ?8MkF8}I-Sp_RbsS8Tyd|!dMXGX`FThc${u>oyz_$FSF-ytYik4GZQnz`P60gds(B)9UW%D^P+W1)D&vZg@^}h?L!eIxd%!FDooDMtFb_)KZQJaH@$6brxm}|O*Km?{Ngp`mVl)G&=s(pL?`QBYmfYmhzx<5$@tGgwk>OI7J3KbsdjI&=-^X<ra3Zv{PRre->5PLTBgTnwLTb-X07+vNmCK8r3Ost$$^vm3{4!!Dgb%z}<f>#TwbO<*%!8bU0en!ZC4j~z55!v^&DjDH2HuM^*O3ru3rK7EsSn!ywX>Ox%1dev^yD3VA&!?E$bJQwaBuV0!IjDnXctYG;N4~2exi0cj=a71Pj?efzi^CZ@-SckFz8L=S=JR@b@&3xA+K$Xl%#JYI<HkS7tcG8pizA2&0$z2;Tq5hTamFVn?Gu#s})-sNPW=NYqWJYiZVYJX`c%j0+WYSC@5Tyh9DGd)gQ#*c=c?q8O~eSuM#Lx&Evm~U8CMpZvO<pMU`1{Y(O@lS|X+y=QZQen)&79mZ|zVKqcYyoRJMTTmt}W0FYGmz$}@=3$GA8G@Lex{f?FKIzn#tgHq1CFO4{x;R&aanvvUZWp$B05Gu#=_2HP3g-{_2ci9dRS&UZp(FE*BeIC?^199o4Ug~=KGN*M~0oOA;2Is6w$+sJ1OnUmnMJ+u|T2~@l(`Cro@DM7TPj?5NMCmHaHKli?Fk?-Lz8hhA2x{f}FHNL_fA)XOIu0)=2Dqcmk8beM7MBhv=0Q2;`Mu=a`6<MeEr%Y7e>A1I2R;F6+l0Tl@7a;?tnHKg!W~v_xd+@5qD3>5$)un@sew|H7scmsHORxJn}Iy{4gYn^2n&n~EJbPtG-Ifn@*e6NIqfH;m8^Gr{TY!tQ2&-nFeP+6^!z*hTDcp&sS4wDg!2)CU!h{zijVXIpdl`LY%Vaf--GO6vtKLg-fOs0MizrQPKcIpORS3Ifx|+{T<ZGyc=YW7Sh6m!xD|t57A*9vbCJN;rXzqjK|uwTPgdIi0fbgqw9ACk{epWZ)w+JYw3FD@MXW)>Z3ms}zqwR$ha-Gfh(V^bw0#-mJ5z4qmQjo>htv@Z89bnWJ^ci*xLLXa|5wpskpjpv#Q;mQB&$ZMxbhzw&Mk9jQtqXgTZ6&y1mjt7hV68oya%}Qjad579GD$0k?F*PC{AObpr#l&1}{RDCK>R8c5IdwPBnE%?@i7E$mS1zHG$^`W$N`IjxTGc5|Qnk8~0704=MkNk8HK-wP=lOVBHj+ryE0;ZHBZobPkUp_~wGd<aOqfZ!aH_=AXYHA^m&l7xBSh(CNHRmx&$&;nDQ93Jg`q(8pCIbdBR}ll)-hX?FWrvsb#SUo)5|5bc%siI7y@A_V2Ik<F9RhZ``9&6oghme_M6VleL@8n#d?3i~PZ-2vJLH8nQ2(utlqF$Ca~Pyl?=1KU7=7Tc<7y1epg66ENAs+wcF+sG4x?|u+mRMsf9d5T|q5!iEY3ZjY*@9|jH20^|C*&(KG5x#wBV+g;-y?E2hua7gqFpCSah2T=!&(7nXgdD`*YH+Sv$5b~kkEIgWQ&9oE2Mws&dXkAO<|TX#iE@V*k_~Eim&ni!fV)sSCCuWNs97vj+PF@>S1{0i1&NctE$%Hmejr}JZMp}bt%wL^s<t>G8F|T6ax)iLg1wB~UR*a+)9piCjY1WayT368{tB*OgKhlr1BRFaG7pFM2@Jc#iShU*XcdF+31wT-Nny&MxWSt(1}d)j^*mc0g<Pmrr;G--Uz7ovz)C*vToz%Di1tc+*KWS+v?_0CT)QB&c|X9iyK#y$fs2yrB3|H>hwv$MgjY;y4RcmHu=_<Unx%SprjSVA=vl>LhfFKFnl@u5q3%+~>_;ye`EC@OV6<A&hcH!q2ir0~1!aD}xfb7@Mnqg6<NE4$vjNVZMhv^?lm1M*z~9cqZE>VplKX}OO;?<$p7Jb?!t20%s{4{?R%^qj3pWq3$W%`vy<t=2C+kRJEqIDP2K}(Z<~>ppN_a&+_M@^88rGwnQ_s5N`6aW!zc}*8(P<t-rrdyScT`rA2n{29SdY`k&=$4Dp*3zPz*{~1@GTfLoE#+VG7nrFwX%_Naqht72}?~TGMtE6tCp04F4I7SUBC!HQgAj{WCI@?#DRn$SNRpyTHjxW6E+A5(TK(#i$CUT_8yYJEx??Hvo|!wb#^Os&3tt@2zPsRilATPLNd~v!GkZu?TJ&LDzSzg1T<Zi_6hsRQQXO}0!I{5q&U0H*Ys=_$-^RR_If`f(V&eBH)%6x*rXOxUy#$Y&JMz+ok@2QWgiz4X+A;>Kf;5FW_NXx12Aet{<~uO;z=j^T2Ir_qCWTw(GKhn8F80S*N?Y0qy1w~fqy3iKphc67_Fd(r93vj!Cm494nyq*-lQh=@QL)UXwW~cvFrO$J*h32P$tvT57S5_(|q=pmff&r1gs9xpv%Y`r*crc37b%e0Ct40xicL0bvqpNK5Jpod&d6)L^KN2Q4%8=!7EEUJ$#@!XK@4GmA}>Nbxf@itq29jja9N?4j!EY;?%;jUNqorkkEb;&4|kMw-DoiKlA7LA2NHi8@9dEj*I6?ea_;+MX8iywV1(|ssvhL*($sO&mT3uQ3&Un08cBXj^VGN#X&B#uFVIOu(-cZaH1DNDBxpQ;l=j){$9?}so86IrN)EjEoOIs%JkZELBA8}(*RP7yLn5eCx^lVAXxEpC*T#!MP94U*Ll%7<{>SX)CVf6{OmOJ_}kjdNXtSBV0>qv-z>G3Hv0${j+&o|V#dO^E6Pnzwvp(uX<BBZOsdC<8?$~i&_=|0g$(^r7(;l3x>fSCA8h@LTwz8B20{Zaky7^h<wIaTrsIUxW0}QNj^oO`BnNx1u2?>G*7H1=XLj~CdYTAcB^4i!p7Zo7lf>e}{Km|SQ-gW8=GacDWBtRma=Uz7rYeRPqtH9OJsYN$0_pt+fs3GyQi+yGr@O$@P+&^bHE#MQC3BaaM#PBCjY}8jAz}FanHG_`(gq2#1La8#APc{5;TXP9|GM0jU|PjP7I*{KYYxPv1fclEUS-Y*RH~#8A!pl$Ck*nXf#x!yAO{WwlmM0#nwj&;aMwAC7J8v%2*`>!L<ksAbA}anFjm2mo}!H|Q2Ry@VGEU3TY_)WNqBJ{+lcC~>KV=AE=9Y@vM;6ugI*E<$A+QM9-{C_o(}yA(Ka!_HXhof;h$K{=mdDrM60?y+$4zWz_v4y2mQA{F4EmU*itNtuC+8_LbyM71QYGPi4AZ;T7q`_e-8&V0H|@6h44a=rhTs-@|rR0aK5DD@Z5(3aFh=S@f8G>W5Sf3u8uSMAsR93=Mf~$zd-ARXrSJOV=_9>1!KAeFZg}1=wLhq8E#y<V^`g|jCr$x2@DPnA}FS0CvRGY@~DAQ;@lb~5LO?v@b)y82<-<;5%%KIiZhepd-F2F{g+K<REe4+Z1R%Xc>i{Fe+@s`h{rn67@HQ7AD^cwF=(BcUxu9}mg+{$B9_<a;Zlkn%_J97g}g0b!0=ouff?|;5HL(kOs&Nfq^K|;kpYhp3suIP>I$OwR;kiGy1)|#uVHIEI=(v9m}a50I?wN%yhj)G5~d1SFQh8N2z!k4o-27_pKdq*T(tzQXJg>{vE&5|+o{OuGddSEY9;Vk0g`4kBqR##ki*gUd^XtsPE^Xf^fOyeI7UkKbD!T!EE{s}bl4vus}&<V9S|w3`fECT*?BumD{tcie*N@56<`M!BRHv`E&N}=K~|&X=q(u|0$at)c&{#yIY<&mW0j}E;?;6|Ne^Us2BSgpS6xC%5jib@#tenuvP1gzK989iCEW;!Zi+;H_??*;@y{#`Nz!NA2quYU5g^1Z8J7J!2+ZLl<4}TGOyjKP@O*aOd=*~*_wbgBd#n6ZvL@CkwsYr60>z*h3yl;jmlj&%l}r$=oIZ?JhN|Tt2ig!lu;(dmNFP01`VDsNG5g#ddR7hu5cRy`I5b1E?_rOp)&a7KbU@bd?5H<3qE&-UU&0GKA!CO&Z9{pwFrUo+HZP6vQx-i+j(ip=>zw*7WP5-iPjoQtL_U_g!zlNNSuz1~AMY-Rh1jhD5FXONRknfxXljvCqj+t6`~FLSENl?b>`Qp(3)*T>ZE!j1#5)=XTwk6zpWk(?mNC(ptw6?#8eUz6T9|C^1iLtg9x&76@t~+&*&J0VDtBx$I<p!1Z*r^Xb^L%vniX6I`UJlt46+vvfN>xhyCPXky5;&Z{NV*M^J^TanG~Z1b+u+ZpeHe_#Dz(i8S7fPF-E)*xaht?AH4QO9IDXksw*B>K2{9RG(DJSs~{i3*PZ%vdS=7Rbqm-axNjW?D&x6TzVR){3cDjh$5r<p)YcI(j&^0*Jc%F%IbWO|txBi{1`k28GCQ8bLFjK($)<hJmgVW0ok8Qd*$zxHC6fevP{hj`%woL`ToI?3G)C{9W<vXX(IOz7bjBTul6eLF)Hh$iL&1KqKMSWB;G|~LxS}uUQ$yA2F>j#7IVf;zp!!wiQ^ypzJI1j{-e~hX9{ylvOl<0(!9gD!3cC{t?9`&!xgZuQ<qoi`%G0mg!Md`!&|Iv=L!rrUfhjX<kT`1r58<6u>kU9ql7L;oAy(EvW}g*ryZ@LeOVX%-TYK++|JGYqfGMqjN<8jC<jvRF5wAs4FiwM;|DXp41@hZn+Vd#|NVB;#J!H(`&fjR{FL_ycGv16FSs1;X`doWPpS*Asr1-gN!){%F9UN?Jy_$mEF=k|uNeUSy9+L2rU5C9$hmv>0`hq4A`5UDn;v~7aFf-I*(Pc{J0K05Btcnt274y9^*7=aqMDv@%QC<Dn7skXyz|R#$aH@?dHF}nNtC)$fS!UnMDi+K)M1vF-XBB?aI0=h{`m3w?R{g%iEVx`wHq5+9?3AW1QQyl7ywKtJNqrjna`s0Z!R~FpnhvMT#n|BJzexSBdYQ9}2U*rHG24juB6(i5NSd|b>Z3SrE<mK&H@p9E!<UiR?i&YHD3ei3DW<)XzWp^)o3jU;Fj~<8{!PW=1{Ydh#xSS8r?K}<&H@)tUeX9WzL3%Qe0eTo=2_VRw(AHO10B7^$Yx%@z>wPgRF7C>daee)9cXqms}Zx9R#6OP*5DS~%-eSw5FcYAHsKt1qO&Yny@=DTy^@u$%WTE9Hy6_t4iR~_@SVUaeap-ir8pY!u?brTSRJhPUu0GtXOvO+STm05)G1iKzp6UBhII<Tnr3y_nS11ZD(zkCG}BfGt*kSqvei8xYmNf?z$#h!xx~N|tfhX$j$?0f3IjMK=m9aYeU!g|A#n!ut)7W;@`+GQ+vT36Qio6J;MhjNk8$3U2JeBh)K;nUEXKHroQTCpQ=|G#O{4v&_{8^5%|ttb3{Z^r!Wdef;TP5qh<J{HW)fuWRyrXH__iSo(AT135FGRiRHg)c(8`C#iU_s{?~}b2gKaS75wv~eBgIcxssMYGWxd+?Q~Af&oc6VEi=D)`xQB8msSywGfNBePTtc(eJ9`Ktf6;yJ=x0q0nt1wqX8Rwgd1l!+@-0k~<UQD@ia}KSGJG%OT4w`NP{!jLm0WI6G81j<+V73d<W?mD4mW#7%7HF7+9ZzdbF#&S_iML?rdCHQlm*YZ7yJf3Sg~$I3-JeHfhwsA8VE54&=R1!U%R<1>|Qu<TUhK%&%eVY>s{7IBBhpjyoP0usPG7oFUC+v*uqo>$lQu!WDnWFY>rn~HTNhCGZ1~`!I`77IJ5wMjR-tU>l2P<h#`R{UxZl0`0#=<!6uw>Fz@;8FA+*n4n6|hQswJd_@7wX1X^oew2lEISZf-2K@pMTBKW|?P^_Y9iSwk~wkEGGSu{JsFM%9QOqX}1@hvMvZ&+o`eso7@$z76~Mr6`7p8_?6)y{5u7g<;{YTZaBM{)1UL=u*C=J{B^&998R9lV)X=fU8v1<zwO84Z!7G;SmZ+mOgZTZVZ215cKFdxV_mX%S%Eu6^b?YqU;HEoz+qJl;j*Av`mm@0XH*=8xBDnk@BzwJIE1Ceqp5rDMyuwpVI3M}=f`Q%lrF`QRj{<GVlz%~V3^g&yFPkyS7m+YgTsw(yGyzPB8s54ADJzE;1;iB8;t$u;ltmNGs+-|7qy0A3K~I`4=ylwjEo6w_=sh^*TgDNqaR){BTPKH&tmj+AXfdGv5fE-HVXB%<Xw3kesP^G**Fis`{#W)K+I5=Qfkjl;X}b3{aoi(HRh)1Zq!O!lM>Y4vkXlx*|#NNz^fl3#F8()?u1RuXpe^rt3tYE_(7({%9c0;;GT`+@{_SVZ4idTo4J;Yii?yi}P|{Y^j%PEzpq)!vtU^j$H@gE}TILUtcEQ{AmaBAb!x0C~2rb-1JT3u=HiH)bq-AcQ8Ac*c=Vy!zlp7w+Znkf<pnd)(%A`^7|`>P#fnUAZO~OynhH<Q8`HciUwd$WOXZiFiN$c8y>@N-0~sqAorK){?;Txyj@poFQOax9z)w@dE#V%bbb$b&4|TbO3cH(P>wjLz<wrfwL5QfV*WfpdCCUEms>|n(P-RTZAe1RAn9sVASxiI5yCFpdFNhU21ep>oLKiP+Clbq_Pi9zg(yfyre%m36#NuWgYOUPoRJ>lD@TNC`fH5qK_dvtru{lcsP-9rDD~5U=z`*52`fi)n#YDK3AhreZMGR_O2;D@Am%LCNhImRjSZt3|}nF6?_nw2D9-Vnr8SD-{R0TFz6Q~o`t(x+saaJ)1Em<`#{&mkGh`ZZ}BK!i*82={tlXsm-_jiiC;HnpiSx^=i?*v9<btyd!d~rgvvD{Z@T+P#rspOJR3>fp@m`#Ov;}vnB+cy!nMC~o(M}%%F6v=?S*gA+5Iqbb%vF->WC$YKO|iGnw?zmq4PsC{Z8G&Cg)FO=c(uhwH|IYS2`aH4ubS)OR-4;th~k5lP(x1lrkZxJ@pUb`&&8=0eTi|G>*zcy4>A_mZDC=bQ4Vqi24UQLiPmBF=}!vQop${J*ROz{sXD>AXa0y8ps=}(w+}B?UKhJq@q=0UR~o&Ko}Y!Y<372i8t=Rj2#i(%Dn}cPy(c~Pq$IUPIRVY3A3@jJj>|^adxZrT;l2Wdu1^;4}93wh($fMRgn(gA||VCV%#q3Tr8ljroGRANPh+1mykCpQQVmb+s}+At(svudMvT*mp+wPhLzbh&}d1rVsk!)`R;L%SY-UT+0)#f05ae!W-Yll>eNi<yU{t<f;FRN%s@a?m5(%jJUvQ=nI8v=PPOR;HjPPt6Z$H<?G<oH{K3U9&)*Mg0jyKb`n+^V?QL*+{fWDzz0*vJ6<*T1QhCrq7f-D=l)^9ph}WvY_U{WTEKKRhQ8DgGL6whcl`D}mctFKCrxf_^>}s_X(;-z%8Yu4%YO5FyW&e;AvmJ_yBxRP>oiX09Md2n&HikNx%>6QeB)gnZ1HRj+4t!XK0{(UjhJD7Fj2kf_Ld=&Q*u8FNL(NpxsFWj5C-TB)v^K#!nO%n2*K;DHg08C4uqj*w2_qglJBqM_GBmOB_EzrNe{|Gh+Vrg;@h#jftkaiQ4T}$XaB7!l5yt%S=CL6ofj%`5`aB$UXMCTe#OotmtlOz$=mA{yJ6&gyQ2vBGa#$P0rI?|wUV)yo&!oGGm=-Pa;W4(aL37`)vP#*9IfVOEBD)wpnU*SORcOE*-`i>Am&Ch^^!{gVCBXn+KxlT6g-hAt{09?hLQhgII!*D~=T#$iv|=rH&7|qo0z=sw`;dn^%<hOk1A#PKo#TqsMVfcWgM5!^0XDv4M&9W|w#WBUvS(o`1khIDXlfglVabli7I$oM+BIPx1Scsat-;C_cQ676asAQvC*3nCwO)&&Ad}pA3lA9&-t%T4u%YzF+<pijDr4fk)fj|t#+Uy8bm@GiDgHI1WcR?g`HyP==6yg9a8L}T{i6Ox7GW(tFE@a_pz{5Q$fuq`UsNKJSv#!a7$sol?Ykh||5T}R<aS1XJ=)va*(snvB2#Uuc3ZL!0+yHI@4&f4H}nPlGr)0|Uey)VC^zwaK`wzJ=<SY*%U1QUl3^h6Fe)ubk4zZux@-MJpn{+q4PS?#qDLMIgMAHh?erg4j!u?m_0z!%Jjnf0@ryAzCRmK?vp&tyiqEsuA{l<wcg+;{5p0Qu;%7>zX$-uOsMI<37>OcRcYr=vLz9Nv47QA^sQy%(T_}~JL{&b0Wi)SN$Bb+fj7f*^i6X9z)aUVXG50Th_I-Do@|HZcR8ojoae*iT+d@d`mf;VV6WK?Hkqt4cp8<3MPFk{iTOgL_*}H$*hGZMMS+;F**TbN>%qSRZ?DEcaIHsB|T#Gq};?LI}W!KjA`&#-iE~uCVUz5Zg#W3)<@dN}veL&b_&4P;Mo^G12fMNV=I|Rax!Z$rQJW7dp+OC?;*3j7~_gbTKPS?S|Vh-KnV(ebF$+wG;sx^<&BO!Ff(Cv4eGzxEJXIo+Dt@-e2kcv=9(r{Vf^5G(!S)ZyX`<ai@_Te9EWa`A|3p?q$R4CN-Q?0W>X5Dzmty-NmK!dIk(Ts7kB*9{Jrd;TJTbYn}X)Y)vo)q$!Qd>4LiSqMXhIus*?h^&D(x(5Cfw16f;Lp5g-3b5sg6bVdxz99rfu%Mb93(s2r+#*KDXN&n^X-EZND8kk&HBI$o7$qj;s1~V)%72V9UN@<B6dXlx^sFmE#%jV>JaDP77mbpmN&2W`@9{nPeh8GJyDcjAKkE}+?`i?+@@`bgf{PbjCz{ce%g9&#Ef0@C~()!$jc!7^^w~8_Ct2sl@zoNK-xNt^?d{VP<5+Bz_6)Q;L$VIOxXZW)9$GpnW8?8P6hNBUTpkvisaWgd`0{-&PhpaP6Bhli}~3y%xDK(L!(f-Z}Pa*lIOUzWV3P!PzYAt%u<f54Edg>+H9TtIi0qDmYxvrxb;<I3jKeH^YEEJ>%gbpbn4>1_<B_QR2^%Oh-SZVSD_PSLQt$~+x~nbNkirfCPa<a>U~l(fHDzy(h^(%q47h$L?~w97b3X*QQE4q1~A1rxavnv?~2n;krdX)MDM_Zw#S(;u~Al8BiB-*`S~^!70ZU8Scgy&kp-E>JaShg)l@@qIaUit?iF@?pCG+{o%vZvKY!%$hh{b+{R0gyr^<-xJo<sLcnKFvC&m?%HpGPnC1e|2h{+j`plrxVV%!0P`Y`~ai#E3Vtup)$I>ktEFCz*mOobLV58sSJ8ATh)cP;Uj+^_-F4}0W>WFPnuENF%4!2hb}WL54$4x4bBI0u#^IFFm>4#Utl09ZG!Yd2dED0rk!g1^TEs*d@mU{faD0J40Vo}%;3Jk$}%Se+=xJ>EmiIB99mCcy>DIT(VsKdiU%hM4rx3S?#AB=^P8Y`Wj{@(zxrTyDG-fTDFejaWBko#6y`fs<VXBzH`a!<b>Tf%`{OCm&l}ZS=+8<^;G4a%EN&?<!(8eT`G|{<d5<b(w}Bp2<cARy3Hxn&1eiX0IHpn?p4wpb?%EW&+!Dbcq|$0KGQ?!MCv$=dVj}XrD8=vyu7W_cx-(>W)RPP-}rMH#1N^{U6C4odg0P5qP$mx(0S9O_^r2rDnIM{~+qjA-VmX_i0|!iJCnd9j#P+JJG#jWJd0kOMKm#DX85Y5Rp8_0R1)Y7~dvP`vE-)wu#lZEAxrV3r}<pbHpqjiNV#S5ycZuLz7uF^Rud#hSU??V2Q)h{Azf7es|zkOC}JoSA&WNKqPW|VquvEnIBoGiH|_gX40nA786TgTEG<t3(oTl_UZOX;V5w)%r)I#fT8o-e>v7Cp_Ifb56GCHXE+mx6igtLYfEtyJ(Sa8&Yt+E00s2#w_KkQrP?qa5*93_NxzDCk+b6{yMf~Dl4PJlh6H++3}UEy>Cc&}20zlNbvdYdN518r>0MEIaRc-_D7~R~+<}~vK)n{L-x^xpLQ^@`iZ@}Z4mh1ONCBCTVuh~r+O|Z7ml+fo@qWI^#%`9$9Dlm=DxB!FwG<s{?eaOJG4=-__rnkY_L2Z1@qz=xmQ^^|#k0G(5=LGy>7`kpb9Udxd1@}VEdm$Gv|ITVy~v#z_$d4`N<x)I-3Kcg6$d1w>78!0{UamR6Cc52^Z^69o5Q@$9Z9}rk-cvUVjF!43r4>z|M9Ca{cvGWb=34m6N{;D`9T&V#NI@Cuah(p9f!I2ZLH^Qj7QAk2T>PK1HF#;!W)C6gxoGLki(rg-@$+T9ajRHAi<v(gS^ooSnxRfjX8LerrPTp>-crsjtm=`s)Q^g6|zQjd2Iu^*7SvW0swaxJKzPqCeY5A#8|mCw<oI>Ebxue;@i*10>i&#{I;$<IWU|DkcWvd>`tO)Y5{&yXkCMVgAVX6m$_K%Oo-c%a1eyRl_#lKyFln_IF0qz7Bl!Z#^2i3070xojt+oukg>B3s&tSoV`|6b#lv=LRE0T-HSn9^8wY6MXi#nD;C_xC#GXel6It8n-qL+Hu(s6fYe%ySO-~s1w`wP%sHtTOSZslOu$oexfPmeB&svwWFXX>h+YU<7`oGZN2n0>YT<fxt_a*0TFO0<i9QL-vN+3c{LzP5yD@4|JD+84T%7?vAsLwL#A-B1EUi>hHtGGG(=5><=ro<^nk)otbzv1QSSTM49elY4sONy{h9YSBhPJ#S3V>68{)e#ptkj|Xd9aZ_=ee*Jd%n`X&W|BFLKZZHTzvG5;o?1OgkRZv?LIuy?_1hKuOZdRc@$n8Q>3`{A=a_nR)30798h7!u5nMm&m^R+?c_K>@v{!1GC4kJs7nHcawp|Qer;TTd%@;7a^rBCj(NqCl+lXxv|BaOm7bBLv)T!Z@U~93jAdk-CWSOjVR(@Hsb+D#M7BCaA@Tzv56DB**d`BprPnANncQh4r<h><Z^(s$aJ!66dkt`k9<0NeDEMCvC(cE!*w?+p>o22bH_}`c_o_8*0@!2xvCQd{vAON7UKa_Y!Do4G^=8^ywB5KEk2w@X8BkYvGFnSknT`BO$qb;y6$ys^GK!)=MZP|@%i~l+1w39kJ?t)tf?Yw57t!e(vyj`uLi{ckB6OyS#`mt>tK0Ta{_lSubs+CVd`%bofq9u}7LC=9-CY7Kz8hOWsG*Kn$zA7G9`8kxp>j1Dmr5=O%E+$VS<H$xUGf8nUtc6<Gagp?>KcgK7&y3{1Ggmdld)#M^s?0Tum{ga%WSc4|G=jB|5t%Ogm3WP)26T6wd~$PdfVlw&A36YM?!|yhhF#@K(ik$~IYydcAb>H}w_OGb)7$iXB`B%*B(46L2A^g5zdR0d%cNho`~u3g#;FbB$9RE54}QayW(XmmHHZ+e(WjM{Om$xLyKE7g7E+Qg8l}MWMJro?fKLV>Y-qH7s|^|Q0o75vo0dweOH^?Nm#`^G)G3LZsAS8p5{iPB{lUr#XTvdpO>j1fj}%&TsH$Df^fl^<EuWK2r6L{UD(pa-eZh|NZ_gJ?I$5!ILY|}gL5Rr1r#N^0b76_J_%Gqs*#mh|l^G*dFs=&1#(}E+P2jx*M6oPh0)n?xMgJPLRNayR^&mnD2LgwBK<e+RizPmONS|@YP)PWc{ZhzE6`|>s@;g5nR@W^yuE$P-f0?P!cqKPl5r#O;C5iuvetFIAEuLxKO<wI3wh<4m`*qSFU2TQ-=DYSGaUYc@R~p%yUZ;cS0)XsGPxS&h52yh|-uM5I{$7!?90q0>plsr=x>3<P5g$wRu~-=#fyW{{K^nxMPHiA*TJRKx0=S27Njsy!{YJT<y4V<NPh&)p(KKOb`cM+p4NHKtDeS3l@j6GF6Kc-cAmgW+$!z>{HwJ-z5GpIIe#4B~=xSs(9k<6`AgoetwO0WtUhs;KA5>w9q;7`*5Qi6l1FszY<_Hw&c=yYTHCNxVWaHBgku2#Ru9Jk4$9&olnGb-+WXr3<5255VFu&&<?}d>7AJVY|#k9c~fu8xPJ9j!bF7lsW77c5di<`0_zJq-{tU%O(*b=O-{B9l8=5dfGhp`I}bu@_(uSVkIe5ha*h|q2a#~=*=sYI$;&@Q0VgY4vD!tHl|C5Yd?1<og*6}t0CeT#c?#urKASuq=YO)_*o$kae2D;Fn{{A5{8aX?w6sZSM>MZ+HH4TLs|%@m{D1FZ3d0(C)dl9*0WVi!1Geuq+VRw$J6wJGQZ#74k3(Xp&pWihnjkRrW{IX}8NSuM2({QF=`mY%Pa?8|!$49;y*ud!zF1U|zVtBD^vfjv2C-M0E=N1o-;bA$89?MtC%aS0eyk~Uckj#Wk5H^g>^s`))a`T}axs{*L_zp)e{=CZD1<J5x60U)Q?p_cH0ttd9nxFdiVo-dsFtZNmNrw0-NU-P76<TAIxJMicihrgU7#ad1bm%9r)-{6JX#rK7{B|fqB8jRh(SrCzeief=FKvuO|)lC;r8y7EwlX0i<vmY`Hu<%Al!eB7hW>P2;7kZiJXu10CsF&UP7EC=EJC6wfmIMAno;q^o|3r#hNV#uReF5lOi$!<<a66erB(N9OoaBu@N2lRnN#9v%;JS_CZn|+)JA<PoRo~lT$QK>9db*La`ryiMA4&8&QpH@(J}|RNFfA1;Q35a9(Oa~cLlC}1+?A;o0ckj~KS@2J_yD<4OBuI2J4ZQyBo2S}W-?Vsg{mT`rzUB3W-XHEOo_^1E0Za}mcuIG29zB@Bz(v0@(~`uIa>v<aLpnXz9dSL%@iTBqvbNB!G^S1rPlh;>crXUZ~#YyqUa6nI{zeMY0y8>+BCh<rziYMaOj_|^Hmp+@}RL-8BA^#nKhubE@d>KCP(Uv@V$P*DUXwk&Y5UYuhOm8$LCr{KQT6)-fJlpuui2rs}M>S8|i+^@m6UnB)X4*Y1+IlX-ko(Py-dZqmJ)Hl~?I0p}#)mH+bmY(%Ka~4?MHV+eCe<e^8^!VGs(al6zKMOvz3L-_5)u)=&C?X6bU4oK!x_Fh5WmfNMWZ-JZF5+x%l#EenG@8zA_1in^l&GHelzEv@8D;z-?u94|V5Y9+p{C6MWtD1V;{J@s@3Ms&EjXu=+^>NZC7(SR9oYsBLKJqWB<$rv-}Eh1^ydR8d)$Mc&WVZ34`LrpU;Jt?-R1GgMk$`{y~tR)oI3L{Y+__m8Z@}gOo9GC&G&_RK2HVAmxAQhQwKJ!*fGfx3Opu>KzOpsmy`u)f^GI*_ekEOm#)JMTS1M}0TQldg?bJ8!=Z8_IW!B@gImVJrcP}r1G`6~$v-c6mq%WaPD1ve@AqU*cg=6CDdZ+nt2_cp=UwwIAmeS3Fzo1TBh1iKBq2qnkubI%&`3QKlrtkB8y*4_erH+^*9-fWnt<F1~F5p`QFETXdA+^6YaTyqBhP`@xNS#vD<yCq6dij~=8*Nr68(_|3+POPEr`gOhKbzJm$GMy?(3vIDnr56J&85jzC)DjTFry)_CV$7nyS^C8^rE21}Kgp73Jw><<4Wub6B$iN9Lg*}FhV}j{rLwB2d^Om6E+rFk@0BZqqt@>+x%G|~6^2oRK0i<PhHXJs5?U9>$p(QmyNsSfjlJU`+iqnkFwbjlZ>V0(_4}K47zdl7s9sE6aZYd40O0~NEPI0T>Y3H409u#SvALexk8~~UTA}y`t<^v?&75ufmW{f|OR#x?zY!p4N12y{5s5-zm7vhKw}q2V2CLVJd(&h5#hiE#lX0^f4WK4fDh}r1z;lo_v>xt%r7t)eE~E`O2XTwSJzN2?W`L7?0J-)=vjd{rxS4jQaDB{|up?ClEE+MvT)HR;REYbeZxeCcX;`AlWhj9I$sowc_;r=W=wr=1d=R4U{EMjbbHmzS%s^oS(`CmWkSUge`0Bq1H4~nav5W0#u@+eEOdG1nq7%Pl5HQxXj^V5_8%HZDM86j@CT-I&SDnWW-v4nKd-r#A+ex_T{ZbEX>boJ*CcIS9pmlMnKvHtJcD#Ml1+IU+XxHF3TE36;)&ZVjP@D=z#_+bJV_6ZzdL)&Xtwd;Pp8Z#(6_NgXA}YECj-Bi#Z5$|u@<|yXC^dY=K8PgEwMa-e?fgAuaA9VgVYbk0OOK@z+;`40W+FzVo67vyjRFnM+rcWe#|7`|<_J>(9`puBdn9bt<U?QyLo?hj-msI<sXKO(XWEuCMo3Q%&j2puays!$HGn)r_O<wCel775-$6DI8Rn>i<&*1t27ye}F%&FyC@XYu4#JU!Obv}9YGy7An_0#VA~@3(dtPgQx;P?;l-GJyvP9W($V41TqT7a+zo}B#Baz*qk)bcSKb;nY;(Mj)mOD$q@{9Ic5Ir|j{#rTt!7RJSzav%w6WyE?y`syxts8E!kV-?%XmEmo9|C{iXEyYjXGOc}()yy0JHJ$GIE<}34M_;Zq!mMlEbm^!KkLzC+-Ja+T%m#7MW{LTc^-X7vA+j!sMHG~3{hQ=>gGCG{TUhwP##lU>BV6XcRRBS75C{gb-KV?vNR>q%;<w~(YuY|#dsGH8L&kTk9NdNXYf0~=66ivBo(Dn_*JRE(3#S7)ja++DQ?zpz%_1rifbH09uon795*%HxjwJog6(RUxnE5xr$>8Kknb{xxQoa{D7{di$tl~wWpT<WP{t{30rr!`<O3ZtK*PJy?OJy^N&eXcO~NaZmd7!bdgY92(HRv!BqIVySwEao_rM;N&p{P~%tDxxFK=Awr_XY%95#S3WLo&WZ0@H|tz_dxkm-o7S2A(y#O59Tv5Qnr!q@UVcxLPwi{cI?CGyCT`nQI9j>0rcrO@a=!VRazPB6?WF02K~<cOMdJBu1PO2xQW1!JbfhuNgj$keUtiVB`4$`B`^oLmgVF^)58$^1(lF{*Lm9@)&nWDV($f62j#PImd1euXNrU<Q@e%3w3?6l)&X=7^60yY+s|W9)_vzUM6E^Ic5>n5^L~LwtMY1AihPKz`A42~t%})_1rBS(7EH<D>GngPI|O935L+oH1SVV@0>})8lDn^(o7sVT=+mH4MyZ<U=akGl~C<Ob?2|lPh;@DwEPYdxLrt=VfCXF{im>8+!@@%$+KzNoq|Cvg~1coM!dy&F`#?3io4XOTqACF3W0jJ2tg!u%)y!uD10`rZs+%HRr?Lme1ktGw<e%A6%jb34UkRN~y=^#$Q|f6M*KNQOa%uN3GGU*C^3<PB#lhe|O*1HFAQDUsme;;VuMIgIcC5uHrDfXwz&*(0J4aAm}2|5lGVw(%)o|rze`fX9Ycl%h8_mwzlh)Dl9VI0m6b+(Z<GyJW)3XkG`F0RsukP`ZYiUYqYLqLZAA4ax2$Z3>8~Qb+CLL1P^#r0Ra?wZrYcC%q$rmel4IGnbQaz>q(JD=}<V8g+Xp99ybE2Ut80{)DaX=qWRJS!ixYm=H}IJ&&tuw*59az1Yy4XT6(#?3;CQA$LotA#FWuo)4%;kCylL{3UNjNO#q<dKVopeb+avk1jhGaDo9F1@M3|aZdxoi385}6JvfmG=x*6yN6ItQC*@H^iKn(*usVaU0scZT#)BIBu^tvD$n?h&{zv171aG%4nw<wA8`*<g$i%lu45qmvw0tf2d(KL#L#qL5-WX7ja!_oN$m4}MZS;{6N5IY+?O^E!qF`s5#!d}MBnmYmfX&_4PcYGv*H!TGexjyhh)07MDPBJQ6mVIuh__rw+gLd?tDMArs?uv$2*f(F1a+mpy?cZ2sW&}GRdfAOajiUgbCM(SoM7fTIlqkuhk&BbbExgzK9}c<Xb~%G1lM7#tW5^|<oRfV8FGIL$Q4h_b1N@PukB!uld9MUv|#H7DPAI%X~Y=>gvKLv4k~f?K5PH;pYO3~={p2{h_JQqkxJqNQEn)L&4Ck#M{5<v%x6Ya@?<+d)UH|3@FEe&<`-7Ie<wM~L>7nO$H2tCBj{xYx9&O|07m%!Db+pCraLKyjIZ}|K1`tFX2|w(pui?X9InftTIfKeBqZX9iUz6u8u5+ACJpqZ5i$1Sv-41eI%*ku@Gnv`Iod{ih7U}SR098uW&NI;LMti@;@M$~at1NUla~=?)`l9FgeAhAO2tO;aNNkE65cdwq>Td})h}DVoOv}RTSnE%7EVdL-(3q-N*!!~_?Q)g<=Eih@ym=byBS2#p<eG9b3sloiLNDGOC4<SI_CU4l{_+t2*TXs7M7da5WGIhy@&w~ad*skBBlJDWF}V~RRn<3b1EHOrejO|=QF+SG5h8><W|v`8QKj;nr53R86ab|-MgjJUH&-`^jNG}g-yy70xPGvPcCRubHGH<*n~Ga^fKrWRQgvaRZ{ra`7tt_Vx80pCf}eV@WYHa_n9(tV<fKp9aehL8I;W<F8IkKuAeJIoXCzi<=7Y*h-4*k#8CseY*!j%(UA*BBIR7)b0f|~1#<pk&Hj;FwlHxA7U<&j%FTHZxBNa;(EYwD2pmeyEi&arT<pDad8r=0a$!}tyhcX@Jw(`Boo>Jqslw#O9uj6&3rFLf#we`ZR5n>ttQLxB>)!c%d*Vu{4{Zq>BLie9!F77-th{?APhDxurOuuE(L7P8?!L43P3Frx!KpdueE$xu;-(i8n%q2=qsu7?ailc&4&)72lZ$}aTjXL+B&ra!w>pol_|-7Ol3cQBA_ss=@e1eGh2qs97FKp>P!q3fiMezh>0Xw<u9Iq)_at7Ot~nUH;>3<4d&=Oy8%WsHLB{ftyOOUmzZu#4o~;wf-_b8;lkq`LC((%)Ra$b`Nv3#DsCW+u*FPxV$TzWKB`p3Ssj>BdMhj#xI2(<u9(s}nsJEa5sNa94Hsanwf<)_f!b{A6j|g97+~F1GMWsxot8LW?7lS$a;36e?vZC`lNper*G0+5iR?B2T?Mq2MHQW-($-)c}Bn*q^p;Rc#5D%$MBOFdIF6;^jgWfO0Q|%<4=vc;%5POK_zly2FzJH=2!r0I=;eqjDarBX9lVb`$t41<B;Q<|a8Fn%NcJ@4){jWk*Sa^ZbF!EPW{7W_G9~*nXVjN)1$^rC3VeksKz^5XUc&Z}y(M=IC29SN`Ci$-MHLNi&I}AG&EQ|uzW=?#j%N_`UTjBx7Q}vQ{!qIdBBTT5^@kQQsI*y9m^ks}fG)>YQALWN=G0fLT9Cs0VLXxA;DMBVUD_c;_%^3}44qt(^h0Z45=jtz#3t!`xZ4fqEH_;(~d0!)In+>~_0NJGD>i!U#3(S2Z3TfgIzyVk|X_(nUcCnEJ$ta!uF2<!FRxJsJOG?)ui<Cpg99=_iSfs$8GvZs3xF|#;C7k?521P*;)!p&*m=$BHAvt-Pj93_hKf1+MN8PcVEaBUV!kNTs=K+OnF#h&bH#8D7meZ1ZGm#N3gM|2A*xX}-Sx)OKgc1q~og6`%E+cvU;fv4&kkItUT}c0}h*Ad2&l7zh>f;J%!*2+bc@)G~H!a4jCrp)wgKf<T)S*J>U^;v~@RVQ0E$?u-#d}u=GcQAUFJY}(<P=MZx2n0=I3=Im9u1eoQ2<=3bQr<3SO!TjSY+H~;H;`^N)@6of5x=ZWD_aFp0@Cokp}Hxvm%t=8A%kh6D@IXO9GQAenBw*h(372L(#{fA5~jDwt+lo`P~^;{FK-XeizaBJ<Y0Vc=7!cWaPff?KKY+Dh7Ek{J(@^)UBI})hO>^zT5gb0n)Gx8=>nKQaew0Q%%)~mmD%*b6IHLwV}q)Bme{s5|Y@MB9LCgK_KREEraFcVA0fb4`a5l=c1Th<X)g?XXdvv&n})C51k7~m9Z04Jy7<U*KOj5XR*ifM~F#nGyv>a;oZe~ewVEdbRdEn0AQ}NM&O<<59oRY4a{p{-UGk$9ipG(`4Jt?l>ju&<whU+*@q65<{JDQAk37JSsrnPP`gMTEyw_BCY_U{rBDEsl=P&&EvnSH@}l+90x*-F9^lfUkQYwDNDU0Mu%?QrCOq4chm+7?F<7)E=ayKKyA7octd5#VRoE^rn*ac~9~B7Tq6s6JM2J`2rk+|EtNPTCfBY*0P1K&J9HLo|F5V-82|=`{M>@4AjW^8`p}TIkbYoWwrna+%oYRi|Y|XF36k;H(A=~$9w_anRD!n6f+JA`&2Rq~ff08PgO<p3{Z0v5I#~NdgZCXDvTE8_oEMo}KWs`NTanUGqE)y7p2bkc<10OS|>a%TW7f>p)syP||g#JTT?0jmX+vG{oFE1HBdTnUBi=blXD4Sc5wT|_h7Vw;i`@cNO{x9qXh;}MDbil<r%ef_z`Yyv0!Qk%f#d(VO(lr%{14(*%)!DSrz;Vkk`-2#Dm`Lg78V_ISs6gAs`b#*?oXM?<dC(2G8YFm!yTp7zDhHbH5)f-gIa4TL6S$sri+F?Hsd387Ox>u^$0QR!Hkv3DsI*X-lb-VG&?Olv-t#P=*91-^yT0C5-H=kBszakkv#7^&J1%qH9U2#sf|_}-0fITm26M_Hl}(kLO08Xx*Q{DFKJjj7xA%9rm5UL!2JcqkwGn0<Z<_zzK|u^<rGL>V>`u6zNLTt0aUR3D2c<VJP!%Y%yTDO~+ehn(`npk|g!?&ZAe?@hO~3KTxRjF&lvXk*$X^29vnj@RW+^-&3#eQ+?SxgJ)Z94Zf~DuC0g+;Bf$m7k@YD*BPrpTMie?P3t+#BwYqJBOE<+Jy8}WjA)1+YXEl_ZU47{GaO8r)23EVDX_%<55h6&jcHPx-&riBNT`2mW=@E|lmjne@$<0uWo@QzYKkOumJP7!~^_k)}T9_-HIP}8QpFu@{|Oev)l`Q^@j<+|(W#+?fe0t5m90y{m$4zaO10ydiRF53fQ0|FTU1qnm}EmYuOyZn=zmJ5;VMGyfS*C-OfmX^=NAix-75(e$ZI`Tf#y^F{s9jYWDbY9Ntayg{QP|JFjMWaDW#<IxZaKzC_77b=ZoD8(c$fyGo!bG5IL}gd=+R8|ysaam;kH&&UBxxXRvNXz}wKOm@)nkJkN#bZUy?877UW4LE#Ba%*lmOd5h)4Pu4@FO+`|uZvBFObw{*O6Fq9rZNlBIJ0l-B2KO%pp@oD9r(7(lW+8_Q<ULUayhES`7HW29V*F&UWDAQ2Kt!@&z@^+5p%!$EU^jRAx;3W-8$6bsWo*BA2GC+aEgGK<TGfeW1L0IsuV)~+mBql7yJcI;Kg8`-*}sLFCp`ra+0^Du%DMzJVxebuT8yX2Hcas8|c_i^sYo$4&H&6SeDC?3~Gv!r0A*zsNewjtJr1fy)c(S|`25XvHmjVCi=RU?{d#O8YTXVJsF{IN*?JtP5T_zbzsmRr{{OHbFHznARZc3Z2<_jHqK2F`^z8A|4k^-s#$?b10{?x@_*(^<3<Ea2?uA=zF+;O*XgotfSG9(u<;ec#fXU3adl>#U6=dC|$7+kAfO0y{2IA`PsLSMT1d(;JXde~Z4M17S3h2qWc%MQW%6@xmRF)zMJ_J0MH|Ow>L$kOd+|77wnC00}KFSy0BxAXQB-&4x}3jA#bTqJS7AU@{hvhV(WYp~kF}IrI$rXZF&aBbGSSW~q-Yzq4h?$YGZcZ5WawG;n|%wF_tI<(aN-k7iypZ!OD*#U`?>jl~Cq88(n*BXO|UNR|(@Y|z59*KazlVoEyhPS$0*NFCjawBotxR@#;m9z&c77)?-1<JOXL@SD@j=hWm)m3`dCB7ey3EE<{y=C2c+y1D0wcNt<ceI)?aescg8^iLD&-GFFx;Yb_^Vy$Sc3r8c5A{<)lvEwcJ4+Fy$1A|}NQtmA4Te3jZqj|LQ?=n_ib_gcAHGIxG`8Bs|;zBUtUankDXgN}zjoPXwZmP6K7aOb^k%=@cX_i@Jupec2Z`oqAtGF)}Fw!;=NlGa<AO+^)7~%+hy&@$x2as$LED>0>9TY(o_U{SUkXM%t<j>T{+Uh!~Hj0YAp<Z8UN?rBtE)uA5AT9(*9K6lT(F^7UBSg4htx#d*dPqT83x3ahkY7t-HGZw0Gt=;2jm(|+Cyg<c8@mQ%x$<HexrKnd|HO@%+A`U7W6UXXD&yOzsW<6~tGG70!>}sJ1$Ir}e%wqcE)pmes^Xf98ihjPT#o|-LXI%)J2@Db8w@@G3qb(`HHDhKW|xf}`+igH?`Ozac~b44CeKVundwdatkqrW@T~&+6iRn;x|LGO>pVSUhg<c^ROKj+a-H`cd-DyFlv73<rm0C*XO@mBrA$2_60$IKtMapphJ2bF!$oG%x@MV<3lX2qqGXwQ%=M8ZN&y590!KiBU^#TH9GJ%uvl_0(ff0#dT;M<s48uqiQU^<bCP^NU_4zzaB?;80oDvBEB}Y%j0y!FTNE`w#kpt)wJqQ6|A`Y~oO-9CADp4SLj+|1YiVYB#C<v+OIB!N?%?%Q(Ivh<x{9)mJP(qY6iM{LA_O3RsUTQOQYt*y%Z?1ICT<+&i8JBhSpRL0KjPpU4{wV)Y<RX3q0n%MpK(35gKg}}Ht7q8B2fAH9226zvm&E4W#@lc@C4;g<t>IR_%h|(>+7JIWmd|qiKcVomSVE8aqtur-GZ!Qz@Yck<3e28L$NZ|5YmKV3Ged{ESvSh-+4&^5vUky}#`mnoo;|cZb}<6MdpRlWY7`5r_srv4!&Ll*v!^Q)lIiGJoxxDYGJ}y>X;phn&Gs}VS0?KZ*3^6jw$pJ{Gz}P@WXg83=WMkA-`xJ=n%?p?wkmKd1JEDsY)8kQ-*k<w>&?8zoXL15hkCaK1`XV1_E=M95gMFM<0c|NA5ruHNx7*E_*bERFBn1Z7HOy<++&@~bXCLHTT%UGWtR55_{SL6d7(HLy{cX_5L8>0L6>Kj%d=cxo2X&u4}80U6uo-YRLG*5ne(Jy>x8q0ppNkcjSNS}F(tEAZMC9Oy<+!#cJ-YYzpIH)?y6gP3gs1w`hI2QpL!>%Rn%=`r<%C)IJKt0goqgFUW?o5EZrt9F#^WwNY_Ual0{`LMQB;6{A3#dzjVFd-4jX~Yfb7aUbSSqR$28@sXR85>&<3sqqxaLGb_rYUVbz3`bXVHlh|wy?{kb>ZsUi`?~$2$qEPr*Zu2H)pq#qWr>>pJnCgd@Z_~+d;`8eGb8V}M;*``>b7G8UPR)!r0dkO|cW3Y9BYli{T5qOunPWRq-=@pTUh}jN?qzN6RVU?2HCo>YKcIZfd#YUVb$a)X&HuI6{H+{SB)43b)ATwb2?>?ylXaamz@|q9o(rVx75~z<L3DgF<JQk;Gg@`bUXq|6+%7!t^>#O>G;G>kar{bY%DUN39ovSf5$S>_vI*tIWYH>E?l`a#$xh1;9+1NuZ%P&FQQOVkAx&;w<*V!&q4RPqm!$KbpO%`gKIz8nDBqfHcaxHg{jz`nN`XWPg%pA$RtLgD&<U*2h>CTRB*7*iJea_!?18DG5V)zLO|_D)ALW#*th`qfuO{}~<W{9mR8_z!`&E^!nRQZEmlBp!s8n?=eYQaX<6r<75Rs200+CFl$Vtb*4@80rmB|k!q&Oi6MkED+3^WQTfB=FCpfC~y01N{$e~AWJrZJS2BT(x1uFm#ngW1eiRNO-v#@xP;rKou{3tDG_GxX}qkj1-;hOF>}TFk@`fV0GTzU29yLVvapKYIsRuM<67PyIqEODH*iaOR2gAn=ul?@<j8sVj-;WJp|~2wAp0KL;OBWsM=lW$I;|BW97uS)FEtUu7`)@m{1UqdY<HDKimsmnqHnlKgOy;5Qk&BTjpwJicgGF-m9qS<Aw-pP*#?S2vkdT<r}h+Q9u5()`a<2AiiZlAo3qtAQb7-0rUy^PjH(?&zlzx-Gz<{mGjUOEc<XanAm9rf#X~QBz>7?$usbiR5=nbIN?zDKWfp>yYIye*3+4synHEb7j^r`Sz0Uc3A`1cl7m)a6Lb7!Gm(@A>4Oi=QhsoqNn-WYZc9d|3if6@_3r3!Tj>Z5TzP&9-j88x>?p79;#pqgw{^@gg1aUoTsWZzkSp3#QjjuZNP$O^K!pwILKg#?0igqg`NVtX>fiL1~x&%bCN?WzaGLyIofAy<I@WXDOfRG;a+zfFU0JlCJe!a$maE;?BQ?Js{?&9$ER~JXJak+OkGN93mD|^-=KA>ZROBkMv%$=j=ddk;|rI(X8rw&yJJUVg@R?IeABpk5Q8fyT%NlggDJfUqY-7DQE`>XnA&b#G42Nym%NC@JhfuDZ_tR@6p(0T(nxB>X$U_$jZNQDt|EFkQ${GY`R2IVb_f9Z%{DXtn!#ujki;jQZDJK_bXV(&@IBc~j&Q~PG}+(ib(Yf?<1E{xDI+L5Q#3xn8pG7usI82h$F3XsDHq#XW@=HW82iF>S(_~S%q*;i=P{r%^^Y>bS>bwKkmFUoBS@gUFk2$V0AnR9B`a#MC}7U)btv7AS)P*(%=!(m0TAoNw3(v_jh7LwyY3ZeE$9JPIeH-Og|B$3JLgIA5hF15f|s{Jn>}<w4qIq1{nfV^iQ1$+WT*FMmF#41g0kIo7Q##`$|+(5?Tn@ag9Urm0kpzo+1?@s52H%fE6DuVYr(LtVsOsvd<HL<mG}}ATRtR8yDHSMxA3V`;FwP(7kUMUEMl7Yr4=!!_VGw%hXyyIAEvryaNnaW*;N`sCzO_Q$4D~hBqRMH;U9<aEM=}u_C<2&NXq?%CBqeuP^D~kZbng?na1!Y6&AK_T67w^AGaUkuh4Mkq+%n`OVU7vOyImA7otrI1O`H`Gok^0O|YmOdE{pQ*1*obP>E*7QE=i;V|Ko-R8UL2?F)eRAiflkLixrEJJs7gx>GzUpD9M^GnopHY>ZKG&AgtuHPtEBxz6`pM<51#6esZ(^NSwHznWpK>D#DSs03<n2>_y|qUF9am8oe@Jy55gBE&`|ed?(__Z7rN(Y*vcaTN*2a=~_D1p(8ApiPVZ@MV1TP`3m(m5Vk~p>G7TE&EIitziXi$m1W)HI<`R#U$hQxG4l-Sd~iBv>_({mg+86kWn{po}l`lRXLC|Qy{vfA7Qvl;QTw_!&&8^k+p4_5Cne;%7>~TFHL-SXutwQ0$W!(K#k9U5a;c(m#mN;7aMlXJ^;V5K@{#>6F6=G+7Yrylv<hIxm^rp_^kH#jBjxW#(UQ{oRSMsQm_IvtoCc|bAdyUrPnAv#^;N5$Ol+nY@fp~#ZujH_TS~FaOY1JRAOEI-$a7rmDt-qoUW;nNEjB4gHXVW3RCWg(7=6k3~iipss*P3!l%*P6cfP6l%zHJhNN&c8|5G#_olyi9@p0@5;Trh96!OmH`yLL%O!*U+5?$qsR+hYv1h351pUk#PyR{qBw23v)Lyhm+AH9;+q(Fhm1zawGr>9V5lK(8K{RbLnjU8t_&tiLdn!88Efd#$uy-KL@+e}{DGDvqKD6z44Ksgkso_dsV8p7AYatCH#$4zZ_~Va#XRTpnKX&hU8MGZOJVxr|p~+@A)?DT?jA3lCc33vz#m4Y-7hY6KHVx{Q9|hlb)2cM;3?ey{fS)xK75oBBw$MR;mn2_JF0jT^LAFnF>tqQ1OPz^#C*DeV{Ls9UIVra4HqJf?k}joTCa<eiiTZ_h%$as3bg(*UJY4NfqlZ|9V`01-UFXLEs725cZdSd*s;$#stTpb+yshx55m^H`yXjWlP_8m*+7SHkY^z&OdAzW3qo;R;3bnjQ=(zoPX%(zpuBfsQyV^<OC6)G|e7CuQb%F+*Ga5kYNU<IlDI@sZB>jM1GOK26c;HZQmc5C<&I^3bfk~~^w8X2on23Vl;(b*<Y!GM;&*K&tAF=-UR-xL@L^Z7T6<A$sj}fgzJKx%rwIe>DrtiSUM7U2IBok~8wZtzH(2|jq5}aI)z#z8x{Rff)D@5XEQ3b4;y^e?O9>{#9LHe(hyebzAKclxp_}Du5bTuJ*Xt0XJCmw;l{Hd&p{ymDnfY+e6h{(`x2^Q@QIVzG3?FSaxyn#$#z(F8?t5%Hz0Y{?!W$i~WD0>GK;17A7;Yuv*PQM;~;^%eWb1SYvX}{E1QOURsf1Q;WX1fSz!u4!6jXVc=?%f>eZ2j%w2Bx6kOGmQpwMziB43k7P5H7l<0sNkvZ2Ab_HNNEL6H{Cs!fXGot@Vr$=l$5Hb|NAGnM>|VKpcHq72Gg1Kzri_DB$#P#0aeSVe$Hw;t{2&(lZ7ZeF+uyNm`vE!0U(2K<k^WJ2iDr%pP4XW{%Etvp%5Xn6l5JjDe1@iYK#SJJ6HrmwmGFg-Ww<D!NikgJvI5tbN_s3bTI&o-jszFQO$3Gz&svXoB%*y)4e&yO&#k$JS<ZHwWXXge{PhxsNS*K8}(r;Qa@4KuCF#4Fd^I;~0|aL>>$=wmvbX$UhT!*bX`i^Cp!wGdq*oLbLin^uXe5{q7z8x<iESk2zYp5ZA1}>>(jH1WZdaPy%fT1dtaZp@9mT6h|;7X$h;qP_C+;GfDDjA&=8M>Y}3e>@4a~2tr1}iU%#5cz4giOKLJSVmx|>%7pQ)KcO6d?E)er|7D;_K)t8ok_~uM;sSvYfjYmDVYJNzw6aLZk2-q@qBpy%43=#*#V2C{`v~tM;RU##+HfYUQLplYMn;}Vdb#FNTSH7`Fj_#UieO03X$wpB#E>WW({~-o!sAH$W1ltyuFfWNEJL=Q5&sB;Ls$<&#3<z1%i6%8G`UOdMXhvxnGR)+jUy70`c223peMV^-MgyvjITwo5bDQ>ntChg7EQ1_-;}aTrBrxsu*)Tuo!#N?fB5~Sqd47Tk35>Z@k`WQ&KRZZ^v<!8gQ=<>Ti}6o0s*-7soTe%6d(%NgY;T7!!<^=ty1qMAb3VM>r9OnI2d~48tCV3R2nH(#ZL2rNY@L=YY8Rg7uX$v0}Nq|%}PChuX~6rC<VxF1MM~?KnvEsnPS|A{+*!!_`j<D8%h&mODU0kZzDTsX{%t4u=tQ;RKJ;NHA`>qkI?^y_@KDjWB_7}DF&XDxx31>`F;`?p!`B_6}b77^MJKvgQqRIiKj7``ox+SiOWj-OWy^aE#qINfmCzXUuNyLRL+wy+ZlrFr7l@WQjjcW1f=!ZSP0TPpCs3C;Z52KM$4FXLxEeMgE9ofeR8PyN2E0`w6C>L*H{@)rmDG+Jb4r2_bqZg<Q&60)fjjYDJTj4n;1YN4MlTQ*jli?9`~FD)B&B%AQ(1!JbH%|z%X|X#Q!@7wiuTHD1gV%^+8)H)vC_Q;j*nX^B=+x(si5Q=d@AYTDD@elAFJ?&=#HgWyyndE0GIuRWVec95XMjYQR;{p$M$4*nCm6Z%}>teQfA%okRM0{YBfG&QT0!Z}2P!<x1Ow|A)m$?v&0U<r`4nu@J`Wm?qQ1n!_+?7|@Ip<|mYPue$`x+4AJs48$LQl6?Re7Me*(&Xf!0#2@x~TdXC(wi?FU;&QFabw9BNE;stHDotF0d2*7@(ewL~tOL}XW?V5&ruh`6?u8%2Ak#oJ;fZk-6i<fe6-JZXNP&>P-_{|+WjgJNmbf`_W3Q-5+*=vAz+TzsxY3<Tw*u#a$JpV<s)~#Oblq%9*BIOYWO&Rm7=*;Ca|{|}FlX(I#S{5?3>VJQwXC5;jv{oZ1B@4O4+!lA;NT9}r@+)w6!Y}K2AI!CvDJkzNZ<J>88V%^qhPI8CO<UU>1LHXu1Ff!jEN1+#|O5se)EQ02S?IbXG5yI-y}V*Q*uy@V4P%~@u}&RK=B7<&*6@70IuI1K`DHw<2a#g!6>AJ$rK-Ih`|$KiE_C}s>F*Fnv?u`??b+7LVLqksz&I&U8hJn(=9ik=Y)A|jRG`o9!x95bYJ6cn>;%0C(h0CMDg?__U2#5g{dbyU_maAeonwfZ5lWpGI`-l@s!m}0DRqjbOq#4KNhj|#{q;#mVZUc0*GMRlonx~G2N_<7Oal6;mSY2t9xLiuTFgmi6}rjdHwAAqJHv$IX1Qk*MNYSbbJ*>u%<pQdKfofeGF(L>94el$GbSm5Mj~EhK)6J_8?+%2`NZZ8Qc#B4SdUwsc5^XV&o`^RU$N1SA3k8%C4FGT1KYpOQKs&sQ}=7(Cz-P){oX#uI@hQQM&aT!-2aIXqteAvXeBeZxG`Gg2uqo@(~cykJ=<jLo~{BDRA#T0Y1XS1(?^xw|xQ%WG2J9c#TacK@0FP$x<|E4ywh5SObr<j)$jumYyXlBf|`eahVD1fdIK_p0{hvj+ae&d>idQ7|a^SJZ=fWY88P;GH-|p;3e%wnU)v_cl?pL%ZJx53&iN|ufE9~;sc~08xDV7KcdlOsoIa)kRJmC8^{dfq@>0|EfwYmRw(AcAN!=6;|-WGWAQ4?u*l;H`o<+b94K^%HaZUi@2&jjQKa)QOc~=iYL^?W%`_2llcJAQugYPQS#>U%sxtb7@6(seC1eXnNW=O+)%Yhx11c+wp)g^yB8oQ68x9c|z_<^01q6U#2u4PhJd|id%_wdp>_|Y;`k58Un=*r0%pg|?F^-6+hcS4qbq+fY|3XSh$8!=CG$$Z(_i!wtL@EL@%8L(E#Y?(Pl6GrT@Xs~zoU!1as*5%W;-=64F1Xj(sOp6@o?{R%YfH*XSLVTMaXT^<O%}#3HC<9M6Z34=LboK@*^GVF?&b>NSr*5?*K^qnd^$9NxfXtHl0c(FUH>Mr?o$muK~PtwQLn%#cS&|*pQ6yHIZeK_9*ed`MnVAY$z$7-2gd}MNRqG-2yXy*^3*$?Je7-*#eH>A-t$x-Gx@b2klY$vSM7o5D1dqN4b9W%(Ipz;GEa_PCOrv;8hF9*o5;2KNIGZ%mk;zfWGx7MNwM`(IjkQE^2hg1=gfxsodec_;*bc%>3{w>4a_(O!G{N4a3hSko{BmS4u*>K5O2SUAjsop#V$xP)<h$<|0|UVs1l3;AD5krPxq<_uF4V~UtoUV09*okgR-RRx$rO+0O}3NnKOsJ1qp8|*(EX8BfKLNJ1fi7CKM5ZV{e|j79^NV;RDr8R$(n0P@B^L%Zvg(qcQgC^t?>WTrg>`J;Mo=j7qZk?+0`}-7rEWv0<;*|A1@g(0nB}eTUX!c)>IazS>Fpkp%o*JM)WG$7`=%IrbTnS(A)n-}w|za(G`tmTOYq$M<Y8iQ~P!reC#M_Aj?N16-G_L*3?B){P>*OYNq>jpM|rN6F|A(??mR$K94R<q742*I`mXcgaxHd~#>M;S1)B@;)BsGFhTBGFTqzE|l=`vy|m4@~;yf=t$(TvsCy2c(o3(qdGt>w^Eh5Z2t(e!4<0~AZ_Y+uqtR<HO1wB8SDwtwLQU<R3OKU48+j=VWOP+Z=(0?et28lf`a^V*`2Rluc$4v0w&a#r+#@DGYroO7pJHtI?I;QcUh{MH!m=DYqd{(lGkfoS$s=GCAoR>{SW#3_|k9*&v8Q+dzbna2-?SaLS3K$Hx1z;qXWxV;@5#<d}uL+`;*Sm(WZzf?Q=w6`U{t(yxHwFv-MO7E0IZ7R1>NIxkpttOc0ZwNNUWGqgzBT9MgTs_I)u#7bHBsv&@u-_d~QH$PLuoto5V&XOAi#>2unLXDwnpTDb&zMKx>Xq`A$vHBkBy1hmMj1sLekjZnCAZ4Ym*18l-lLF|coYJCxsaoPEF1(yVb<fg~_t>kk30zN2-Nc4fDqCr&=kBiR3d$2|FICd2YPbF4rMV4Yt{B#3Brg@a`D8=B47suGt75XSc+Ci9~!(xAZEeweJ&kQ<sSZ+38w2V5+A$f@?6XFSo9HJ^Wt~d}tlN4Tk;+|KZk%D=zZg$&OzpeSJA3FoquNuMn$sMfUuD9@ZY#DkK$Lf#nSb+j7ef7v>Rwn)4fvi602x48zsbWzDk=N&kKlRqi#CXFYvm74?kVl)@P98#PiN9g9Oe(-PIf5%GQ2j>j)QLA!AQeTREt0AGXj+NUN74B25f&3C&Jg~usi(0Vbybs@o6j-=VCSpLjhmpRG3_?y$7rMR@bxrKBR%5^IOO@Wopo_+(my{-T{qzD?2_is6gW&11Z<TwA%y+RT1Q>^q$RV?b2Et7KY>;Gi;&8;)<gV>h@(UKgE9~K$^Fz!fRxG$&zqr4rTZEzSdh6dw~k^k*d%Vk03)~u+8s33!4S^<!PpI{ESY3B_1p3l^t`)s<~;y?n&BK5(k-1p)g3;T%C4q}*~)>Ks8v;G<1g(-@q!^h?b#G4W#zSNK-O_=1gvPD_=5nBh6Q~$4v!(6${>4z5mn3t)&aXI6pPeeXjgP@vtsCh-}5d;E;w1XmHJwg=@dP~d-4SY-&O4HBP>Mi_`ErXO73>0q6DdzseERWEJDQt+ExXzpF3e%Za-C|lQIG!lG>L0mK5*J90d#pGpE>}*PYPn?3u{@(qv5yi875~ehqYVngUx;M|&(MGHI9f6C9cm{#My?3s7l?!E;Wnm2rr_8X>gV`5&&$kwieNuAJybv7Ls3vt>1AGWHFsaG5tDiNAg-={)ujei&_*XO)2U*K1D8B!^{l{qkMR<1KB(3&1KE8qTWcaWwb&m9(Wh1DBd1nroZLP#t6-eRpw_kZ=)5v}u{o$=n&7LASTT#)p5qr_aN+xHypE_wj${;DxS_aO=%usIQ9|Ra|EoBLGno5p+lbKxZCQT;eT9?;Uu2F%HOoK1*BxrG`jx0vF;y1&NNq!0~MV2|Eiqs>`ngsF)t*<|&yXf1=q>Ueb@)y7QZNdSb@ne0VWMvtB39C_UktkrMB&^_{?N-qoAE|30ppa~Tb-QDpx;*tIZuMol1P<_(dqLD1+VQPA%I*RQ>LAs8tT)UwyFF0?J+RYT}Yd_b;P#?+(oW-p3TACD+obyPVw)fSruR*I98;#VUa&$zu6U#P%A0@1`&0Xu_?c-4CtAb|EFPh=cC+eT??SMO{ji4id;sjyxwqpn_Kk)qta2Q@&-(D%?6u4pKnAw{5aZ>u@A6VXJ;AZ__C)GkoFmtf%9dKCl5%bEO=O(6$z&MFyf=S>a50F)wsAUCMv&!xAV+Cq^X(WT+phaAEt;GM;16U9HZT1|7T1|HZS=5ydW2tW;t-f1@%nEspG!S7Hx_rs5~4oA0^>z(>~?(j-A+6qqf_DP|A@I7(s#k#o^P#D8d7_e)oFY8tXS<pK79Z>=1s=W6ia>IMcKOD^>rfjQ1YZDpUgQ7w#4fQ1|z&fN$T$zsfMF65xz`?ipbo`jnI&P2RT@-*zFdF`F09SClGZGw=f_8ZC9g@+bC5ulb(5TX8(~@051<@0jfP>0=0zQ<~&<^p<(W9MB)$%lQp-Lu4v1m|!J!F4r%x_tQ%We2)tx^B!0mGMD(ip>KbR+3R)N9g1N@#q?Wm*;;TaLOHD#Bd=g>vPD<28H(p1qhe-EO|gdLeUCVE7F2f2jaBmIepzk@4_(C2M*^R38zELC?F(#aAL=+MlPX`pYOR4~1W~uPdAo?xEr8slcVU7OSA;24>;ZBLGEG1UVaB!&jmEx92<e_I>hVkjNa0(B)p&YLv6;2e$qTA_4z&T(=ayF;0hDhRZ~DYN=kI0xE5u+jquuS))dQ2>MBZa+y=P10kXWBPuCKUwZy4j7q#Keh^0EJf;IOH8{DEQ^iTO=KuOfiTOifz`rBopJdr(c|dG8v&pPC78gv^Fyt445l@EPL4mSj00E336#@43PfY{FBW1rh1Az*e$DU3JwL(0#km>4NP)yA!0{VICXl+O4bHztj6BSxaZ4b4T6{k&KU+x-_7~TZA#+_S!#^ke7Y^k3jL)C(`r}?}vzouCn28emjIQIFq6nB^3&S)%vAwMib#V~RZqZ?Pkxj_kEw9ScCN9XQ<wb%`ayKQY4uzhOkd=O$`Oj|BCiCd5$Kmo*3{zMUNiTa3eq(hJ**y9hiG>gL{uoiWImV$GJZ$+(R-0OsVmB|6&zzPdLQX}|PUu;!B3rV2>R?8d<;X%040%eE(6v1OYhM*UzfgV2o<<j4PtIADL0H_jtArBl`u{t@e2eGDVnYksE2H<lX3+#q-Td)^JY-VPvGgvv;BYZe#d5Fw}Y4fC^SW~`k6p+}$3tk9Y*XrFu>wubI-(-Zg<+~(?hDfp3RVAmBL2xu!+3U0me#Z{97e=MxZz%uTI;~PiA4;owr%;dH-g8zVseA5E%(NEuG7!RpHLHg0Yk6X12^T!tlwoqH3@bMs-U^104*9~gmhY;F06q`_IH4I-gR0F6#r|Oo356IU(2--%MAizCAy-2xz!mkGKgs{^01~#6Ue~HDLu{hM7Nd#*ow(rOGeV@ZZ@I?C?L>~y(hH))QWQLnn3;}}{fNQjKKH>9kM|A5Zt1Ceu@Mg&UmFKKk1NPkt^kO57=?{9dv;Jj4U-xpA&S3gnS4mM2n`liAsf5PXx*TRu-7qj7B_$|se{0p)UQUiDWM5U&_pEtd}IJNjairv^q`C3X<{b`j8k9#0B4B{-|r5g7>?KW=D@&nRyY9Eh3zW7%57=&X@blup1~j<X0G1(N-eoA|FO~fLe1x<x5JvYlca%f0Rz`J_ccPa@5zOyLH>B1yEAS{aZ)Xk;B<0s6i13op``WA0oW<oG#`OorFZ;cE>-`(VQ|R?9H>u;7w*L|sh_6*FTN51-Sl5oC>kruvT&vXV0p2wP^84Z<i8@h3P{#G5L1eq`j~AURl3;~km0sL$%{Z}hV=dva5h!O6OtFDPq75SjD|61YP88PeB`5H%XN+ep+kjtRy4^2#%=zFXrf%~0ZEjw6iXgzWy7h5@ax!<QK;Fn3bpOP>@a|Tyt=UI99b((#i5sN!VozWGf@U&6JJP}Hpt}jeOkoZy8{N|aDU5y*T=<>8n7q$U57ih=rq&|M`}|7%Q89N^%=8I#b!|R&`GdsMVqi=$Ss;)0pvukVwN@ST3Uwz#0oG!=or(N@m$9KywHQ})}^xr8_D4^l23FoRr&kReL*no{zs!o5>SXfP%iKkXa;}SE0Hj-3sCW7p}88_V7m?sTG7OJrRgYR5l;N*Q;BptAMsw&Upb!z(~c5clDQ5y$ZRJ2r}5xhw~l$-5XlX#fRMz(7a-J(j{wt)=PZE5sj5DL!~c_y_RA9x09pl~?HkzsEGg=;bMdI%l1GaXh0XAL%*!ca6!0;((WIobdUwnkiBU+yn%jw{#2Z(TjWJz|rl(Q@#KAVRPaes2l{f}eZki~C&?ldp(NN8@xsLFa#G`#P9<8<YLL}Rca)u^e<hN+1qrmq$Adu1l^$+2VG|-_aZCN9a;2we4=%+>mQ03LV-X^HYB#=X<{Be@5b~vNxAd!?2oV2xcRBHKWgTo<Pl~#p@+1tdcQ?+Bx!;$6zqN=T4(-$d-V|K{v^`6;@RV<_b4ciz+FtG+-nKMB<N&%avampNPW`X}#h+&>AZ?zh|u#m~%g+3e-rEzl~&fCtn!|>GI1f`8C5B>K)s(}p=pFSlAUxb@A5>AC=to?KY+WV31j8pVkgA#?tMU9jHT<@yx=c#0mVe9B^{gX(X=f5rJLn1ndYA~7*9V8W|p}-e67-f>BK&rK)v8_tU2IwgYl|KT!2pO#o;TE0>04Ipg`<!_t$F*B7MD;=7fSs8#V5hsx!J?gYp%*UQfFc#KYibvn3Q{^sW(R)C&!h1Kz7m0mMTUVEZNBN06lh?Eh1?9-R=09rMbDG8{@^)z7#eqFvs2CaOi*^}?wu7FR1YvQ1Q2DLa%j^;lA5KMW)Sx7FV(L@eo=jB_`P&=QE3%5vH_ZDY7JVZv?{KE50}(*?zQx5m$0uFsRZ1ug%Z9|tb2G$mM$!ImYDqCDe_z;OgCZ2msVk&Tvzv8sbZbDo(se$-~~Q`lpyr44Z!?t+7<v$Oj*TN@D3e)#)TrO!xH!t+qUTK+G{E^pPy<r+s}?F!b+vK1tm<!5%P$TQH1->H!)UxPy8Rig_2{5a<)T(LB$-spLLW_P^|F<#iD9&7Rcfs&h8{5esB<qQc%yQ(ajg#VmD^hq%naYnEBGr&%pAxA1-RPlFl;yqTU~)__EPJBFRE}G>ituKF90~YbwBSg@?g3F(%-KqGKqoSl@#eiWhp0THLY|016}*E~+&5*VFVBZXx3fz9<L-&;JOoBE9`I9`J_|xGPOH_WUWR-hRKWDHQCP<ahmiG=ETTfJqC6d`HA}%VNwE5)5i%2-u8b4Lry%qUiu{EfRkdf1kCvCR#l@`_$TM;HDBAMa0|=xg1+Lfh8QM6dP9n8aHZ>=72l8{!lX~mMV~e(J|*M2b|VHt0SwzHtkOVYlfHTlImjTM^1!uqwR~eA~{UVo5L(7Wle+td%!jlJ*$rXmvMdXjoaHb9rJEL*P*Mmp0-@|<?>>0_hF<i<25KN)(eS!Zc~wgt~g3K{BT~b9jG1fAsd6$0*ho>mG9)U4}7cwyvJ1DL;F1KU{ry0Eq<01EtRNvuAI~~RJPNd@A@UAjpMjqQQ0mM2k^t-H<an{x{eSblCG0=(&;w)7yD{@s0FL%(;srSw)w@94lM(VgrlGrn=2%pS^Yy^7*KdlRHuK@(l-{1_>x8OQGlfE8cbEx!I@vt#N|5iN584U8MZ{JycRlC<OsC4Nzn`EN+!cTG{Fxu*cvglH*&%uWEPw)MtNBxCl!sj^BT$>1b61Qx(c4Yux$9=)2qhzu>v9(lO*gx_LjHdXaC-9ZuH6aHj<n{_Zj^DjhijkCyFIOM79*g1r{Mg7YPH_SsocXi}LX3LOUGE#TXmZQD5f?V@kNdBji7>4e`E<mu8PZ*+d945d9@hcWfRf?$g6+ageJE6GRar;n7cE0lY7&ch+G8v%EJxhcsl=*(gs9T>+j6CdRP@^GRVEeYf#ipoH7%^RqmVYg7$kK(8#H345R&j9i<eGK=kd|4lfB6y8t9j7GAn8Rxf?Ezcy^JaLzNn=%cT7%GTofsr}t*B1xK85`Zhp^a^G`bJi2Xu%IO9zjj$O}Ec`Dcwkb>+fNm>Mcs6`vJnD)+_#l(Yt_TMr)oHhFx$ukB0tuQ}r74EN)rH7d~#4=@5R0Uqie};x#)?8>8@Tyxx}03O`#ZX^56o{_;Qb(0+fau-wDlgYZ!^mgEAS17i+lyY2ykgC;4@5at*wFQ*&G`3X2nl(t|)FZSzh2ieU$#q|}gGGRKZm^uQwnzlw!Yehu)i511rITn1PjA8nda*R-O!mz!Uy+^fTm*K)X=Y-^MZ*89ij`pX!3QI?IpmA@uW?KQd8Im!5;KzA2d<X|E0Vq|vKe~sb3l6y63}0`zX(aFmVVBFU<+N3G49$%RVQ5Jvdt051qB$_6hv@K4v*9%uv5whbn2Q7g^EjztS06gR#X?@Pg8Uyh3v67#R;vXy8elOINQ(+t0;WZH)S-O*DVDy|83Am_L!UgvTZ>gA1aNcLi$8C1hb0ZTY|MKuh&u^Vs}fBZR|y6zwt9-x14W2Ze_&fkyFFqWzaocr()_3S>ETBS1sIIdhw;(s;JL0sEU@cK!Qez^@Q0{pp8%Fj-9QMZJ6z%AU9>tJ^_X}m^ACR%_Bn7-k><YB#1mQn=@CTaXp5$Pa<p&rU06%v9!Kse%n;sNn-Ip*C^LXU8)^gptC$yc8xmyz#+3$ZdkV{(7qGs)(Q2oU8IrUNcZ+&DG$b|I?ab1Niq9kav*wI3EFMN|&;kS0@y~SPB_7HRb2oVVaeNSn-@pM$Pl-RuBPUaKxG@(yIv(+@Rj%q@m?1XWLQXs{AVsMSUh9qvApk8SUS2}s8X>}&KUb>=9s<Wu2^>U89qB5DKrAn^PlK3|NRHXXLJ;}YHgDB-<%8JjL4gi}u`MUY7{S-aGPg9sW&M|<aq=8Uzi?i;u973hHqdFfL3a?$ByBPKt#i^pf%e)uW||g00?~aLR8=n0F%RAz05!KoFp(Yuvg#?VWo80liIPvS3`VW05L<Aw3|MUNEeZ4$dI0U?BKT6ipaQD7k0Zpp7ul_zI&-kzZ<=e&g)?`JzAdN3zVr{9`bDEkgo5lnz3;tZG!cv7**bhrO6)@}xrRSQFpW0~cWpnG3#Mf|an@riD(KuJ63Foabe~F}&rgP;HfG#t^VHIQnkgL8D~-sRH5Y++h|rb568YxDt6caV`TYGkoONdwaQY67xMGKSJc`F%bk%<WL;OS+_e8UJbdd%>+P^><L5G50yPN9a4gk2|-O%-`RjFy!lXB6i+r`{h>y`*P^bZ;>!>jbkjEW}nioDGaz6wV2NzNvB(KCUmZWaQ8Z_4rZ;PGW2L~Mr?;~HC%EyB-P&jrtp_9y=_`?EWNg6EnCEmP+wdrVXc$+Vlu-llR~{8ar=e~o7D7|rZqFi2I_$6N%X4(rxFvzy&_)%^ETSP$iof(wgljW@#efaWC;5j*l#g`69t*47boQuyP67|@z$1B#ZpSKag9vl|!h*u^>SSu{jIOmjoC0mq6Jw?UmEGSr>1c1jsz6V#lgbLM3lf>eJ4%-}a$z;+nflD4!@5wkB;LmjW&^^1jj=#{Ak7N|H6Cs4G0I^6gzP!8}X-F`ZispZH6B(4iyquXe(>+?IE){b+k<fKloHeA0$v3|B(6FvyZ*vU9Eq2`9R2Iaq3k`gJeY!$Yy8SfZ%Rb_Shr;8x;v61=QRDhpy-44Fg#~VaJM*xZh1q7Hf0(gMmQ6xrFSo$tHiY={6yBy7+-SzG5_%y&<?6Tx#WaySt&h!#fC2PS1A7~($G1X2feMW#?ESB_s9I?}GUI(f#UNklF(ne03qrjA&@E~0GbtJ;<sA!P>(UKz5or8(qQDhf2!k5|otAAchIoOE<!#NxKYyY@mZZ!@A3iCkr89j?uCb_xm4v&_iB(6A&LvIwR_P6Tp%fL<ciU%1k$j43kdOt*28uSPsD{1+H?N0Zimc%i~ff5h>6O7jrDXp@7`%Xia6J{`-)HUN^YDio0v*L}uC&;Q+k90Z+YgFaId`y~w#aHNfhm2Xw15l$Wt0S;(PbrTV2*4r*4|wIS#h(Mv;VAxr-HFq{VEXQB3VWzjX?2_jIx4`lEsU5Ev4sCyq>tx1t=RYK4Bf2SN~iFx7H;YNQ|5cZ_rlVyZL^C8*vQi#CA5C0Uqqawd44$g;EZ#f-u3~d%qD}u%h?%_%GiZs6$XU|v|T@iIh>|bz07<c90*uQLvib3iw{ZWLzwo-bo2%cGprFWao0(SRg2(F#4hb^3_zi6iB-r5mvS(1xl+&pfaamk+aCmL<@vjHoQ@LPdgFS^&2hjTvM@$ntvFA+A8nf<_|U#~U0I#&w?BSsp_hgRifX>vm+w-Uxt(;?NGXS|(0pYz1MbXv*7Cm<z}g-uv*21oY{_-E2ygI+_ly-)*9DB0x&fHKs+SZw$Q(yWb0|6x!DKFydnbwi4l$es)iKO&;Eoh7AJ*;x3*+iGw~emYtldr^zVY&a900U7+NIHNKboj0yLQHBa^J}O*EIy)8u3cz^GuW{=zaSC!}{bkItY6xEW4Yw66oR$**^-iZ&8>+qVx#4!Ml?z+Q%@@^@gY97&k%mzQeF|o+oekDCYKo+Dh=pKm7#5SI9-kDRx8r`x<i~1#*5dv(&*y>$PZBx|iN;0%)^U%b2RzqrL~$O#FMeh^wcmiXF4QTrVW8X!WNt&^l;KdZZ@SvPB<$iquE6pB7$luw#hku6DDj{~9f-9%zthG55)c_fGv6dRL*7V~k;Y9Pfa<v;e~!|Dpvii%}Gi19Xt=t`z!ODo!x1GNe~^ovlD+PRAR0>or)GCJrett2b^i_Vc=^3^Y?i!Y{rssKg;INyiTvb-Y_Elw8ks2P-G+usL<YSWSE<;0pO_^`EbiVEGjy!YyApQG9+*M&qUX9}+1UFAI~jB9Qa*Y^d8MYWt3$5dobmGV<6&7|fUNu{P3YZ|%<y62SfeFd)dE8|QcQEk;5?>dxN?D!X?+cT9t<0gdtX=xDS8Yt&#LUJ;J`tDUoxJE)uT1{sz#Wsn$_hO$n@BI-a*HVG-E_2{39!nf*YYf>v!KU=a&RAu$mV54Yi#%}AQ;1>5{7+uOSGLk{zQ9ok)L(VlP`Yx5_e_chwvKB?YW&gAAXsVbiX_t`|UEG%cTdih8!0N3-=){LBY&Qb;+*x2<GKSE7P0`?GC5Y%4`RbJ6HJPrh41<fQr6DnTOdKg$0S`KqiYfJJ*Q~|zKvd`?Xr;eu#gEtkumxppyG$xCk4<c233cb0j`u1y@Vo(V+)wfyyufH|1^56qNoynf$K+WWGsmRaw2f9N));Z$Gt}cy8<#Hw>1h9RK=QP!n6_$^+g~Y?D@QBTed-}`)C5oB<;=VSV4eLz5~Z#FFUK5?=@RdA6g8lfa=2o@)c09e%?dlVDJbj%&90!mC~?3>L@e;f2R|TUT0~w9f1O%R7Z8!ZA28^oqMK<!f#Ov<D~FyK0?AP$H80Nb0|f}c>mJPnlb_<^@@-HqIwYp&uj2hBxh?~Ah@R-})XZfb&2LD|<5n3+!GHRGZR?>}$*-sgypa1RlhK;~n<S_rRckNw>?<ko?Qbd8qM``cp~D}@#$-w!XLXB%G9;&p6);qyD(;i2^5eIU*S2yj(xx8~IQB2)Sv<a7>{&XV+4bK~?MDR9nh=2`lO0VQ6nxrl2suRK@F-6ZERVufi9)~&k{m<Q9ZfUdvlm5+H&5GkWrfL%qP5c`ng|quRDMvq6md;d#0!ZV9)WUQ8RK?#&q;#wduVDq30PrHp&~{eP(n8V_S7ZoyyfGfh;lCI40^^@-^#3^h(Qf-2^muYkgIT?F1VETw~16;{{*EG8I{2c+0J1)e@_d0qY|MmDa5zk#6jXw1iaB}X7SIDgw262U2Dq|SJAw@K4Yyhs)vNl=_bZDPDi-?5L%3>kP7R=@J6Ja0o9N9d5wAeDFT)jLRUs%sUyO3lnuW2A~po#6)DYzS8&8Q`f}IZg42hwvymc0ncd=OgUBTas8&hXGx(HdZ8$IeB~HD+!$AGv&sLJSdNY@y>@v$PNr(q4ia-_F7Q%_F{k5}Vqdav$CQDqQNnnqu+gk)o0vbxR<(t1v8kp4xmEezwBbtJS2Hm!=r$~W1@c|Sp&v0RyLpA@eI5cV07&Tj)T|cx*1^DMnj)vvIwhgLBl;Y;8+_^@0d5WQkB4H4JNd}pcr3(iGqFin*he>Q26)%9aM_e~02rZnBzRQ$0k`3!F>(kisV7@Z;U?6m^((=Fvbr%ewjI06){cu$)6IfaTTl*gL0q^bkOCoC5f?)O#2F4K;db@RQc^;y92Zft(<o1E$I8z6chf5+P!Z?)r_RiWq3~MZj5=AebFiws&z9?k*jUQfv&MfaV?N30^A#Mm`nINfGw>+<h57PE0L<Y8Gv~z1X!J{+Z-b73j_RG}D^^rP+*#CUG6SUk80b!`C!YePe>!PV3%*um??=aJE?HgX(kb;C8zD%c-ta=I7<~NUWlc<+LV}envA%0K;<-)X)eNQQjo6<;FZo|(5+2*tp`T5tRzhT^@Ld8!ES;PKGBZ0T^NYXw4&bT>2q)#`^XoS{ru{teOO{4;%8bDNoNHBC^0+(k7ZvRBmim6C>yp5T87L<YV%{CUff%&?4<}h^0d0ikSL@$OYEkYO7bQi9H0LgM>D~14*tD<0E?2C~MngPHB&<*ju!@Lx(*D_Lp#MqZJ=T4c?%ByW^5SLsUTvUqIy-~M?#|U^Ckh~P6PX1~E$9>%WKCO$mrA}%a#@teM#dtc-Ka->!yu!%uf(&y~um+LDQLnqAYLvW{ZJ4OhbHua4Wbyu+qZC>o+h(jt)q_R!&riTogYe=q9ESubh_!Rm*7K}$zd>$KsWVYW@9LMnVX@&#;fbjHX`yS|PZ28u0hz_7r`}#E!*YN&i5Ft;J9E-tiB3Nc?=fJQ5N51`xuD3j4uswoqW<#VqDVZ^&f<gC!Y(wSVUQqu>gj$z)4}d!073ZJk*ZIqsfpZ-zx?n*Qu~Te512Wvp6|`5AY@dB?bENrjEM4q%h(p}FsyS4VrDz0zhb?-je&h;px}D#4{oJr?)j8R9HCM8mcL_%H7Sxr?*-?1Az^c6#P@?Pg8_bhWUhB#gx`0$HbVJU!A{~G8$2~D9}wH?OG*+&#sw5{QE4K$GC5OCQKW6VWYVh$#9PVc4TJ9C6%DDP4`Hr%0r{aSOqh4$$kr=DEIqm>Gr)7s!I0gldAv4~t^v_qg!w8Cn|yBO)Fw`|SSue;CcP=brF~XHu%ei1Vp$qcm2>M3z|dlptLA|KE<5B%$IZ?%KvsuU{d8nuV_E{>8+Gz3_aPngaPQHL&IJF*BJx-^QJ%n{a&g)eP{u;>aPf~(An(~9sMZ&THggpYr^^FR24J*;KgQ`$g%~0&R|5{^NP7C20GqGEYiM>(j!j(N{@CLaN!B)bBbfLc`FH#51>BE+C0E9eXKRFY#K0ktd-V|E0#^73a@>x80BND>C#CT_S@QURU_I_Wq6m<a4RleLPy<Z5;i6r(?-bV9e5?`77U<$#%blJsf;3d8g2Y#27@}-Uc^elI&tu@ct_TB+(hZ<Z4}VVds@b*3s-%CqJxlXGOH>r40WrIb(d-Q8Gs6{4TN$*RT?p4pmE#L4=<>9{dTs@5F55#-$-SC^UF>S-73~->W)#A+6u8n38(*m8t3jwihj?Q#7o}CizD-0X*Qhf&vN?9&{o|e)^w`+vM;4!93vM%Z;{~l+VBW`3C-0+*0X(w!R#TQ6B^SgWm1iB7JCWvVGQ!x^iG96IeGUe$Nw?C^ZR}0<!))N`$J`aL)gG`oW3_Sq^U1PV)NVKsbkbIb3@#6)@td{n<lN4nBAvVyp&lbKguD7}m$O-V*$;3gx3QPHPy@TLo4+X63g=hzric8qpt+kh!2v3_voIw;O5X&P76-z1(1IM4=)@cddTOY}Q4L8dBRZJcBXSZgyxKcA>b<0nY2jA5iV1eTLVDhx*Fd8D5_f<19X_Q332HB4{tDH;xY)$@qq4gjT=?83w$gTzmeWVKToD$K;U>wU4m=}mYUC*&%Xg_a3qVM{nYwU%$ofe3pvMEo_ZBRDxM~+Z?w*BbD;C+_s;NW+ywCjiw9HDq(&(vG)hmTwa;_sNQd!v)97kx;3d)u!2%1H{`62eN(z9Ebm3(kfqK)u)M_L6isS$bCk_yFINlS{&BVR6BnIsF5$P4>otCE&AqzvOdK|&yJbh#!g$9o~wVsFD$YgG#hOQDfq0I2Q4w<`TnfoRL|p!Pt_LBYIy+R5vKtA8UA3l=QHi5vm3V%)I+(M8ajD$MHow)5dO&&)UqRE{C3aUQ04gNCtpO2EO5CEEIsEeLj{Gy^Aff~;J{#jN0|jLN8x98%RikJTVIV1eY7O%-g^rM`L!sQlQvIB}E~3<uX2mKMBo)5&3BO5QqOM}`PTX|AiJsdc)ng>MS^O>h*7BK_sJ9>UFxx=ru{0eF|1Tv=zr>i28GlFRcjn_+}V8Jtg^)}n1irdW*o2reE7!p>sPbmf}iSeoZIDr+NFx>M6H!L>Rp@-D;|C_Z)+fVQb`zto;taF&hef!S0pMKUS&OWalbdLrF=cI$XPVDBjeQ6@XAIPf0p@>it+j)RbetcFRVTT6tSwqdMn+`1cGAx#f~Y_=<^K)_#XhLcl1vZ%WS#>pq=N*sVb2YjCh;gBz3_%he8J2!S@vR%dIlPu&|v3Gzzo&^o)S)puU3<m)UU5pPdFprW0z(hf`)y+pPvxhI3hWdRhn|$uh9zqC7P@q>tL_}(b+}o6SZ7hZKU=IHP;sEFXn7q8q4LZAv`<mHAB97C}YxIoOBN;glLk-j(MJ>|TRmYpoZl)21mN~Wg=CF4DBk#O+d$P+#h*N2MhJzDvZro`bnidF1Mn*=)lHr0wv4~70l8Iy`7C-{bOowQ)?Shg}JW@&%)?^})K&XjCBS8e!5ikP9SriJhPy}#LmZTv-L`6iY=)e%bmcmdL2nB<}EE^FZ2r4*`1<oToXFIaoR%9rkiHWAdGorlqcsve7yiH@b#=LD>8<~p;%x3K$#HLzzny@ep*swfJU^YA;&qKo5Ak?KHS4Pc;dCtlB+N<Gu%V=btDsJQX+T?=@wOji2e$l)MZkGa`N^|utYO=SVJ|Kq5eM#o;d}e05?}ag!SIy@8h7TIx$_QJf`e;;k$b9P2>m@{VwQ#ocs?z)KQP0(Dr<QGd`iyN+>4T}DfC3jq16$blCMv1)b8RlA(X&u((ZQiTG@cvfvmM`E3hm5`+kcBDJqeBo|Hhy?uL~@%@*t9?4G_3=T6%pyP$YHjgVaX7C7t|iPuEOt-^%ml;{*NLA)aEd${&4ca)pI22PBE51C=J^NaSEtY}Ga+p)?-FP6AT~Gj;p-+Os1=VdoC-t3c4S<MiX~qlhtjV^xhb1J2abUcS@$k+V&yyRcfC*34r+#azzW8Wjl4%7?;Y(NhfHVa!4h%YAgSKO3k)&ZAF9k3uw7Hh8hg%EcJ0#EDH(=2|NyB7?*jL_8c(p-K!+6q_hykSdjBa9NgdXn5Q^oNXS8WzmPZn5SWCbN#os`<mP0Vq@c){{GwTj5+z@!Ubb-1f(iSX-7khX}24SZ!<9!h?T?vp@LN;8=A*?bek_O652fXX4w%c6aTNdJ107JH+x>PUCsMCRW&H4&)3T^n|paMUL@XkA75*iNZ<m4UqU2I#&B^!$d7a+dX|g3E03(0?Y&|WD>Jhb*IQNV#v1Czo%GxWS+aM2Dr@)QX|vn63p>Kis!ulQi^z<)xtVQoa=gvtzujHvVU2kM6Jz4CiMY|j*h86nnKE4Xuu=;B%@#%hIVc6W#|I0{dfL4zC<p`4Kr!<nm|-xCgRFTey=7*s-z_-U*MvMEO0~$gb`D|GOG`~m)#7yL;-$-A;L&{BOQKJ;KYq^izc7BGefrk!f&rLPb=swnPjO_RAn~XL$4DrA6fRhlLLkAqBN5~evqp_3!^~3>+S8+kk~tk4v5AglQ+dG7ri+Zoy8(-6sKoX<KBEC02_s<u5Dtz><k4_E7!>SVhdHz%i4e*U1qtJoU~C4aD3W0zCQtwY2MP=UNkIbu&5HQ&;Z%4#Ls`HkYLiPI4<4*Wh+&qg!F!f~#d)`Gp5>O2-i~~sGnJ49TAXlNY2f3<rP=Q&K#y1gf!!{68{<hJ`$82^|0@gnN-I;+khZe`Z5DYUQV>HymNi%#63lmHk7RMOOvG*Dg{eRn%_L<a<MhA)M}&JvFw!S>R^7b`7@6TrTU2ho5XYwCIRNT}TL)a=XYfD8Giz$Q&UC~2RQn<L1-2_H-`w0=832BB$gZfq&RPA+vCyVHo<j7p1?li2idi9a)Lm@-pX0IHWONZqtvR1wm0ELXiUHMa5fj@Pwh{X^dubkL6hWOpu=KnYX0R&&lm6a#s|dS%G@N&Oi?>}};kw>@SGmuXMW6iu{9f$5Z-h_MU>q~rxG?lON0%Fb+{d9%P>pyIN5lP@Cv`(<Y=KXoqZwC;F>$_D=N4JVvWRZG@?pRex41!dWDr|O=KGxpY5%jNFX)}aGROr@IFnkT>&}FI^X-#y{0h;xC|AL8$KNCs@^>$+{8px63hl(WwU%8V*9PYO-fV#S;}w1etcLgD&@gei8k>f%zS*UZf>X4Ghwoq;(1Nan2!DqEedt=&KmM5F6p^F+?4d8;<P5?n9{X|VBtMRGzMdb94`_VXetpt6l=snkUW`Yu4ZS$`n(@UEq2wTVBe{xgN{gTh!FmKn23sZ<0vn8Ad+%2cHFLCfLz(cU^&CWl&3(AXI_k$xUgnCK`)2d3e&<VM8(aJ4@~Ko@b;sd*Mhe0@y!ci`-*@x#RfOe`7H^G3B!wLS#e_=_pnjR8848@SOlpYgNUyO`$fu?#^(Hf+c*rWw8}I;SAwAl}1iAZGih{iMjQk?9vB+S@m{@5zU#*Ooj)a%-T9(o59il;XwZn$W{;Kbne=2pUdm6&i4~}wuK5Fq<&4VW@vH0y)Jc2~rczLpA>?o_w?W1$iGaRlI!+wmKAt`q_WMFtrSihoxg%O<pnEE7Mabfo5v!2kwVjUP#f`cqgs*@>mA%|3983f>FJXJlw$p#yCT=r}aV&|hbhmHIXSfTv{!O%n!-GyE?wQlE|U_tIzEDN_^g|dG+aq4n(MzXd0ctQX&$;h-@D$+cRmmx&oof~ousO^DrS;B{bj)*V0>l2lyuN^Vl5HbM7QYs8dLax52szb1=N?J#CYFEOiqs%ZOHdNT4*ME1^PD}lO6O0vT&eBKriE+PHg!@o))-9_fb*cz#Y{)y(^7Sy)z>CuyU??zHgEkqgV9VSTBVWH~9*>~4USyHWrf18k{Aw-1tj(hGGB?4T53wcQwXSfdFXuB5EKQ`-V&LWxuBQiNk6wc{mN^wN@|TJm=xk$9CMyx73}vM-&n=8PFNnsXFjzAHDlqLSXVYU*fVg*<p_!_oLKYm{x)w80siMYqLN`c1hwW|V%T+|MO<mzu{fb*r#BHAInVzDAMHv5YikoiC`F~AV;ma2ZOqg#5BZ#8A`>`WVdNQ>PF4FAa8nLx}I9&T$FfW6f4g=NhOZD*$OdFpQ4niOR;`}24W<V4d_f$f(qQMGFsrfh7W1kd_sd;qfu;?e<e3fXsIR$1Wc%O&KEn2JCxhn6;0eIIk-{EL!^O!sD#IHdWnAnE)MU4sFM&&+UO}b(zQZ!AyCebD+?ME_lvq}M|eMoPX^shO~Qy}Mkt?9v-C*5r?10auBPQC`D`3N0@m*gLp?t~gB3pny?o%B5*kqB5(ACA%k0?BEf=X2;hEvvr7W<mVm)%AY$vs8sKP-STZ1bjuP4ew3vps;Rv!Xbo^4{67l`b@pcNg%NW3A0ZGfSS4-o#=&FG6jhh8iSfC<&c+<aA7zciMt;^4st>eTsX_tiYP#T&H4B}7_r2lqHSl4(bm2}yiL!H$K0LiwNxsE0c>3|91oB+venZ)W&-#dB^eM>^d`rEN;y`?!&f{%A#12WwjQRPrhctx4ufS2=x>Dew6(AmarSNK*XfTUv28T5q@hL13P`W*9u+BIGT3&D#AMpa_e<ChNN7jT0Nh2u`U1WpYul{y79$Sqdta}6<wrjng=~>leAPHCufXUQ&>Z=_!I-*&n0I3!Gj_av?zLtdEPaXJB%nR>i};`5r$^NhMubZmSo-t$4!HeR&7>ATm3#p}OH6ziZd9{{@ek+VeME&E+IK$4tp5&0!2Yd?({m_(MNcS{`=u{HAjj%By;Rn*@)vSW)kc(H@jCy8qR8?7WtIedbWNY;|Ca&AkRKHpfU3khv;V7ceBDn44qu@>7HQHZvWMXkX}9OHI>YN=D5UkniMMoq(D`~B<~!vQLpjWwRdgo|{&EsbT=O`{aKd{SiZ%jI9JHwi1<(($fpO=eTA)sWuOmYo8iViTUx>O^w=oi|Tca9W-diN_DGAmiGZ%d$m8Whl^L(za_U~1)u+D5`I;@xkWU2_S#>q;&mKDvGA{3y320{_b)k|G+#U{Jya^*Eg%lRHs#^HjapM`Y_62`1>O4D1qlGjO*%Oy(8KA`fV0fv@E=}ssF*D{(xxMk^uS+#nZo*|I^vhl!dfAfdI0*u!5HJK5HD)Y4IDD={2&$XSxEC`>JuG{KxK~Izj3(JN~;@;ytB|rO&;}*lGw%h*=>1F;OL_TjPcGN!tlGthPPJD;KR>T28?`!g3HJ*jIfKDz=a6F`q@MZ}fSwOSV#bV_Rdglr}KdJ<`7P|ein^6NXMvN;h&KG4r=$sd@h@|UGFh81rOw`Lt-fN)PH6E?t_Y~t61A7hQfT5H>PzKqLY&e&iazKz6wLvRx#nyIx5SQ@{L*ft-z1}Q)*0S_;_}&uOyCZZa$o%a?6a}FCO(cW8*iM!K-vqjDccD^fC{)DYar)ow`)B_=^w*koneX+RSQ&tyWCAqHw!ENRk$_>d+m<J#c)J~jg9&Kw-1>6vF}GDIic80DH4KLIHs1tGvL}B^6)soXZ5>Kk-x&?pC}-GieAJ1iiDFYWLVQAKT@duHg_w#uVq-T-R?HFh@rJz_R3z>^V~PJ8uEuox+<>OAEp%!?SJnhJ7497tlj@3We6Us&Hp1_`Epq<kjF7OM?A&2e8s}DVUxn*==z}r!g1dof9RU`B^6C)w!Os^r*cy>F3v_FMrr|8(5hvL-)CIrd4>Xd;!;2E|bhJS>Em17T1xC<0@cJb&#$TU2;3d|Yj@V-xbph{u1w_-P{`Zh)`l$M@RUbcC2deIIF+MAqqMr*?pEZ8UBiX9r_V$T(;<JPHVS>S@+3zeeHlkBz0Hwh|T@G|kT@BWF!O~&cpG_QAS`Iw2F<dk<V@17}!93(Gn@@)Be!=V?XaQK<C1KPz|ChxDsX#euuCHEccrcznYt4NZ<&vk^rwA0m$KIONh^&8$)YNPfHD2E?!EaIhFz6qhQX=`V20reW%X@K@ve!}yU~o3u;qpjTC=Edy5DCo05u7&wnQXkpif=KnG5cR{oEWRQtJ0wvbf*L1;#JDD>C<NR56C~tQ`&iYa-dz=p)D~2s?H_Urg{R+c?-|Q$(;T1&K6_5gUO<|;I8B7z9}tUb6#Skc)uwEnc)JtJ;S!w3JHFv?l=ACKv=T68n6SOUu;BfG&qt^t_%F|@g*3K8<|<wnJ43`e=HxZ$51Doj0}EN*gxuM15vnfcN{#oPWM*((RbKd&9b$h&%|RE0HGguBb*J2B08O@qVKC>+X`3X8ba}wq#~pJVBk)fZ?AW0)BTP>FqC%wOg<oR9ChM<*KBcpwS+ITGsvr@8EdT>v;pnL$OeJAh<Oe`LC}ZC2OOk=bsE{p5azn4GyZ?dWfJzxER(JVkvFc7wT1id^xu8VYEiCo+ED$Z#^m_+4cjJq;DQ=yA7L$7o(8)DBmtmiE)|xizzDO`nNEK&2KDX-MN;tobZYWf(5>Xbp9Lr$^<u*ZyVG6=S{l{H*1-pn){3N<>mm7KrTZm%wnVA#%636CLBQou67%@_op2f;;bY@)1_Z%3`lXRO@^K6ffeY}T$cn!vM7br5X5)tCIDU!Ft65S<nzG9-L}%`#L{P!gH(xIl_1=(TiW)AU7FIBSxVDPBd)Lz*`XqQ^bH4(305<0u)L2BqvUdn=o$>?~r>?WCTu7VfZdrcRuhB{euKI(7S!oXWFInWDxD)PkD6zO=9v5QQin(P&TT|t56z!@GcecbyF4115_+uwR^3i$I^vQpocO>g%^eP_T5__G7Rg)rJNI`(~^uwI5-g)GwstAt;12`+a0JaFNzEG`2$@0IIGBUr3ay&m=eV2fz%U^WD{_(wcLb<O$G{iPJwSn`zqG-deJlu660W$UoQF3#Mx|5oyV}Y~ylFT#=@MOfpY|cfMqv{>BSN+2vPsj8t$H~q4ZW#?qXwKcG-1jaTZnP0>mMsY6Z0ZF}=!#3mP)@Q}P5!YeHKkddHnv|Puz@i?0V$7fII9?pspj-s+@|La%M$r*?+(O71L(xmPCgJ;q8j8XD1~}tyA9hp6$E1ip2I%z{J5@F^CXAU2z6}7JlrOXE|fI%6ge(l+l_+5sX<r|L1DFA-=G1nF|J|2T4`gq(>jo`8Y}Qs&XckT(d8tll=}J*nL^@Vj)MV_FqwnMix@jGP7&3u*=+}~o@?~`T$x=c4maH57c~CjQ~Z1;FGt$K_j8AlU69x%2Z?8~Fm{88MuH%pTEER6CqUe^xls}4dcICBm4mzS$)(*vE)mMPcsmypQHO~;XSW(NRnddT#aAXjJ1HczxB3w}HHLe}TUvNzOz^EK404tY&GsajS+~PYXjH7{0Z)gEbjO;`(-@{%uH<6R9WHT5|J;s6LB35soH{VWmU$!sH~lchIE?Zcd!;%lu5Yk@K{JU=%wYJY=RIqG%j4|T*x=#5dQ7o*V&cmV)n^WgxsjBbQr;4Eop3hH7aDvor}<kOAS`9{MbV8<EhnPozX1{;3$FSsl^W3@gP1s*lZ~3*<1ekJ3T{AxaQ{!ok^vG$^?#%-KoWAz8X%>fXpR|D><*LD)OQFmkZK4xTrBP1aGyqeWKeJ9E=*ClsU1sKLi*O}%Lseq_SizkPOgOv=d#LOuY1uMs5nDI-p)2b>El>6$Z$d1>r6j(u?yLv#rg6>iUgw26uhc4uFUJbs*D*fs!3ujY?1MmOs!ipImYLqo+?Ar<kMDAb~4`zX(ZK23K=?b8IGJhDq(anjz-ITV6eE3!=^8;_%VLDXwBKN1C&K56(GjP(U73d)oxtP{JA{GaWxkJj){dloKhw>-ea;5n?42l1>Fy|8&~UvlAto;1$chtvSNjr{3NTZe6<rsN($@N<cTSGKNT7hF?41>kQdtlU~!*HC$b?2Y3Wx2At-Dpk^~7G$eNZ{7cKN>jeh`@-|TE&R^_=Dmc8Wjvm{D~&J%BA14$JlG(!f+j3@z!DJ6Q_@|!}zK=AEpEtW^>w(~A49%KW)e><DBDcn{e$hGklm(nlsoKsj*-BjLF*bXaB2ty6kkN|ZT89Cy44IV?fsZpT|Jp8lqo5dP)_)N3_5tmCQ$Wbve;w7uakr@G0Gl@UU8dR1GWbx{YSDhpEvg546*aIchQZK{eQCT3y;vDbQKP{TW6@*<oHXMz6`eGCywg1t3ZVT&r6T+42DGURE90B5obe83QBn|{X@Lg5jr*arpef(PWvA)?afQ{mar}k?+;UH59<YEsmiD$|>!wrQi{#D5>>0KhY-3AdPA*4Nqmztv^?S>bW>lLpwS6-mR#7@&{j_DB7m*mPtCCXe9BUDt0>&0(@0UGHR*-IN$`ro*!EsRw)05z+(t11l{WoW=1FnD~6@JEx@B%{z2eQ{T^AhU@rWc2lg(g;Eu0)(Atuuua9hJ%DFE{wv7LHVw98MtBO-cogjtO3fn5;s3;U6AwM_F~cjfTnr4#3|04J2#ITZpgWBE#S;8Sq9Hr3%kdupXYsm!j^<a?Fpa9U8F&|AM}1YS43ATeF<U6SfqjoawGUXUp?CT^}f35m=l%W;%|2dswI^B`Hd|&2r^4Dj7(`uz8PHAbwd0cMf{c(Pcin%hrmtZa8krC21!*Qj~Fh3K+WW;7RQe6Oc66Kopi{^eUb3*-4#ry-l$THt<>~rMC4p(c8=^LWY(4SecEyHd;N8=Qv7QAD#(#@xgTu=p7wQ>$ZhV-i%)%1)y;K^7TuOHoS^9`b<7f@1sUTt8(<7^GnRz))|SqL0xc3<!{~U@q=v7`4hgCWs7*gQ6Xe@8T-n54oh9=F@*5r_nPqQGynacmm9Xrlz*L0y&{-?P{}o!Bz6h#TXmMlS1~3++N0Lb8D;#(m{-Ad;fMz6U(6I6c%m}0SOjJtVdY?$D4bz-C|H3SW7N*Diw?9!+TCY5k(7Q~gEohk+TSR&lcGgee)7Dq$gWL0K_|jx_>|B}+As82F2l>XitCMwxry>-uo)^1SKc)|Z*e9P(snqd85n|pUi-w^XZEP}j+*h)#1+0&Nr!#7Wc?sfP*_(TmT3AvacXd!4Sam)Huo<nn0Cx5w7Ihsji^9@OC{kfG8{VV8Ak_-PXVfb2*T4^e`HUFR+jfT*4()e}s20kuswAL6*7Aup-0An|UWB4UA%|RqV_qnlSAKa>(Cip$9pGL@sDQ`FiuBW_edw#-C$4%O0{AbvfoLtTTj8&zU-20`85cI#tH`8V-@T@d9dP9|(4vi)NK;{f#IK5JRv2r)XWo}!p`hG0UyXwC3LLdp9X9AYL{=?nDas3G<~mSsig~`}Fu&bH0N#g;(~hq!R1hKc7Ln*zKtbh=8t-yHO01rmZmkSwH6OO<A#qWz#BD)1Z379GYmqg<!@9aP%Ly5hq(nmoW21%DfVBXu-XM)T?g3po^i*`RjQu96BSgszhg?D}eKa=C*B+}4>cl5YdL@@cTwqh~QXHsDs?w2A{BOnyzQhi_ZJ;?tRmqQLn-j5KRf>}C^f5-*O{@$Y%4tt--n#1MOK+j$DqNx)`c}znUgL1WSXy3J=FExk+D8qzycO3r#D_nXqVr0E^?aBr<!8P@Onc8%P<iZ7mt9m<UPChBuo#Fzbg6{(g}7A9?mCqBBTg06m`2zw`+b)T2Ew+MT;>d>G)Sd!9rka2hfCy!T}K=11&3w^pi`(bpp79D9SRy=(UM2{DvTgAmZ6a!!3zcC89O9zg>6NggtOjtVIkMdnU}vD1yH?!Zc+<Ykx_r9ik(Jw40*BjIM~)ERjBJ}-?7tE6=ij?f6~P1=BBE|hwS_O#Z@iDqabk-_|$nLbY?hP#CbTfqjlia6t7_nPmO}kOkRl8e;!7KHMmdHr4B^s)}eDQ05=}nN;1gpPp&jxQ@NZ?VX#<kXPQj9TdKN$!OlmA*qN?Mn!Ll-2ns9Klkrljt`k>U_{+A8fS*aER`c{YeC3Ln>S~-*U)Q4y_RibrgyQr&7SgCbj|@y%s~Cfzh6f{M_kmpq*>fGD;uES*QizsJR<uZp`{7!I<oiL?+GLtkQMQW*11GSbR33I7aQ|7mo<1aYeIQmDk#*(}lNN?Ymm{Qp3yGbnt#KM@&9v#U$J2wV3u#U=kFQlX#ztAjiC??Ev_zR5l72o<swms}jQ?x_MB)AAm2Jyh?)q>W$S3zhxAq&FQRJa&kxPihO3aNCQAUUqNTO0XTZQDfZG_zoIUv)HhMS>>;)}LHh{$)G;4zrG!fP>vRktQuVhZl!GKZ5gK+&WhU2tfINod6Z7`O(;u8(pue?LaG9}6%z+IOwpeALy8Q10JS;M359+62}b)El!vk+|_84$-4mc&bAP(=Ix?*;tMiMc{xyOr<=}RcS1xdy9QyT%K0?P-`X<HaAv4chh6kfMUO9ESrI7=$CfAan@e|>=cjT{t)a^O2i2O0(q)_`>@g)$y;AQUW$^4qxVXug+WyYBH~Igp99^~IT%vw%=y>KZc1D;Md@)SGnf6!_Mp5frB&|1TSLhGCoD;v)Iq#{n?7`(G~(N1(b6oX(TVU<>mo&_a;LsIz^*(($yBLcr|$p4T@j#Lyuq3O!k-bqu0|50RZ@eDuVJB_GEQF<eK!m9b;zBVRbjUPN{3?MtIzS2GU(`w5N_D-XBgZdhHAnHZeRfdHwa4Xh&}pM#nPeSKJHPbFQxX~kCjdoL=W*3h1(D^*l;c-eM8bXy%<V85MmtHH(Tn(2$}8Y-GNbz?`3932`)ySYA(q?23t-7zzzn|KPW)O*o@AeU^9p^A$t0Md&HD+MdQKa_Ksi|&qG9^NY5F=sCH(zxWG+`yT!j>@FMsNffDhA<P1&MR;UQaTH*?Rs6LT8X$p<-01YTHMf3S<6o%X2|5DT3AwFPT*lw4EfViSizcFWk9*OhEDf29uF$H0)`rQb0Ku@rl#muCLgu0zMM0O3}O^>%&S*Kv#$PysS^Hlt`MboE_OZ4j@62OJdslO*U*Vl)yq?$gfquV_-ZPz|;;1FFB=KJgsqgkp3AtVd(VS178F8Rf8!v+H84`I77Pe@W$*V+M{CK<<s^Fm9q`<po&5;7!Vc?Q(dEpo0gFO%>V_`GB7MD6%&a8Q}ARc*cZf*9hUZiZd`0IyFbFun?`wpB-4fTzJ_sx1tSs06CjYUUv#t4bRBu2RQ$S<^Y5svdj2=Amk>`>+mdB3(-W1|9&pHT2bH<ub$V4?26`UMW>M48voNvF{zkhtPD_;i^CN0N#~)paPox4N{t{J>FwA)51vnT{PmHu_mVs*IoROGi-nu_ELB;8G3w?g5#1SW{;UtuuHg)=A-Id8yeuAt6r&c59|(ff~~Y+DJ<FKsw>aMh)fsWYzCdYD^^lP#Xf<D&`H5}*QAu3#J9J6hR?^5(9*KJM2vAAthx8&E`bf3`)szZb+90nTU&hGfcir0f6(&XFOi_dP`|G&E@I%SNC2$OnM<3tQTw!2ZcTlm)r#8geX2xl^feih74uRJMD69y_KfWVwQS|~wE#7qd*YPlUTV?Q#eWavP$S0t>e6!A)OFRmtA?K}DTpnB6n}r7L<acc7_itzRxQboXpnc6M4$t}W^$sk$Su`?R_7ceZcrPPmH7HbT6@I~+0Yfg8NpKryx~NrxxGR7Vb2_dpYwf*V$F<~$m1JAkHO-`*~x)?AEncB9`H2H+iP}N0Dc%q%rUOA?<$F3l0)d;+J)F`Vnv{YzX{;qK1{q!13yYL=NT+{ppaJ0OEqSQDagqfrYrg%U!wj;Zw{&<&#*tas}gE~D!LVu!7dr50TNeD>ulicqZ@{7=kiD2LhW4$*CSe<pt>L7n=-5Oj_Gc-H)~MG$<_Y);bJF35mxlB*SBF2<@+T`S*I~%{zEGD!BEAbA4^Jz$p|8#sF#`w4801$GyhEYz?FsUA^z@XUur!Abn$e)GfdlI#Jfs2^B8JIqDG8Mr#l}lCxEYs`gJjb7bM<?2ir;Lm|L$=7)wnu(NPjR=Y2rNjH5M5J^Z0r*E5ifdMq?9)}1m{x3}vj!HuJ4B9TlE=sd1bz<;B~OwUf#$ieGo<&Viy<&aa^kNhz;4BukEiCB<(a0$Rf4Rw;9t)TS>m#Q=bbQuFG(G({~uoMxs0lcxZwY#xyC0i6=lDx47-S#B!s5ML#=vn*LqE>&kb6#pS;xyxnc0#rId#I?A-MwjNq;~UqbPs7te@b5#^k)f$0zU#n0<K0=iQ@?6!+kU|SGrv3vPzdXwr$01v2)L}vZCT`%Qm(LvSPkjc5>oQGS!C&NhAW1K3d6{c<`t)QwWIa1mEU)E^LIAh`dxz<jMhpDUvzux}J7v_o5ht2$8!Y3wt!M4II3<R}GkUHMGcY#mpldV<pZx40G9&*JT`(zKqseet=<ouTTA#PwfI9kp<*Nx{bz;xKSL5@L$ui=eN7}b=|wdR>wto@?_Zx6$V}mW5_&$PZ)NkJG7uRf%bYE58TdOx+E(VkIg0odeON;Tn4%<x59#(Ib5J*H*`6W<*pO)idF84MfZd|d`Xt2^|d}9%|nY5bjZLY{aw>FF-E0;k`t@ggf=v61#`S@Q)<xAT?sL2#U+JO+Q>1B7Oa(v-Wsm9bsdQ$DnW!{(m^23M)zu=0v2*NA$*~?N`{PYyH0kaPNdALXpPQDsZfRR41F>#o8AraidUA$ap{@3Di7);BIKDcon9(+jkueYTuF90VPOMa`-OB%d{^X(WqmwaiAn{lnBcc@moHz7H$s%?=wOvAQ5Tn?tgHQI+}ZcK7`xs}d&<2s$0oN&oaZukK}W5PLy7LQ$oM9vB3*p>GG7(vFw2>6nFzx!iKFCk9+um9@V&0=fmFQdfN;kLw8EPQ&qbAhIw8b@G1$eH3LqAY1clwZ;v8ooq?ceXwtLxSAZ|ee5J0%DhGw}SgUw|b0j!i<Ah7TO=ys^KlZabg4`wrM4s@^EG6Fbmbv-QYzHQUkGy-!Eq*{&mH30L`cZ3NJM+0HJBtQxn5h4YNkWGmWf6@Ih992_g$7we<o6N>zY<-MFkD2#Nv-^C^hF0qtjW3zM{n*Ln(K*u9@M1^uRfwc=*~Q%Yut+jY<*p#?i>oj;=@6}4=%ZznNL-q&qBAtjL=$NMSX2RMSF<h(k86?*!zv{2LH@`4lvpW@dky+5mzx4a3Ue3=PyilP>6YGyL$t+P0EWZX8C&|aAK$|MD512FsqOFD2ONMIASFdpz_wReC#11jNqxT0j`E$_2w|OeMmgcz*VN4n!Exb;80nTZLP(uXYU^9>et+Ar`q$pTK{o7Ir_1_uT7C-SyL9{WtAx=~3MZ|z-y@{*G4nMthJ;`;mjKsCiO$By6pHcv;f%GpX;V69we(@NJ)^a?N;_k;ZCP3hrF<J_mC~cE@7BFyGXBDg$q`!kaZ09Nr*s%AS8qrqj8uM%O*!Kjd!Yb?<8c8A;ejHJ{NH|CI;nIB``drQDPyD*!nZ9Yq+H|I+OWdv?e1@Fl`r9}55M6i^RH<@hD`w&6Pyl-O{czm_wIgZWBqFF?5-Bp8r%Cn{>SDiy)C5E#_E%Dd>iAmHqPlbHoKf&Uq&h`=3#^zjzI!U#d@U8&EARUTYNHgKh;U2Nz|@JDqZ`NxT{W!l$J>y2(vDCvySF29b;ac)wnCS*=ahgi{+-qU18`9rKo>ik&`oJ-3(64CtKNE5ue<u>{=1>kDk4i>ZM%eEcGg!Pe>0Kt$x1jot&)R6OpP*Nx>dG)+fVhq<k7HF2SC|zOoEx`C6%56Y1imvR0P!jW_G_fgkCiXNrRk73@HQ3lGBv6{NB}LSIg*7hC!WspRpR6S~iTfkKDKX+|&tsUX4GJaB?3yr}<?Ih_v~!eHm4b8V$f*6A)>E;d*}5}FiBI}+6z`Gt!R3a4xo4oHmu6@tHvp!%RDb=xE~kZG3o)%xHI##p?78Ck`EVKrbRHgHk8TAbSJ&-m5CDk1EScG}rd`keF|&bD5gPT6nU<wtjy9xJ5Me@;1ng+{HrwAI%Cr_n8q6T%4LbV<8yzdQ8_q4en3v~t$ils5F)AFJE;_er}lW~Z%EzO?fnb_y#+Ru1iS>GWmvDrbGS^80ON`5r5+l&7`*9W@JKt<!1SIAe_M?II+$aLRT{eb)KYS7=;)PM2<*+O||$8e2lz(%*V)NwwPcy`{VDr}X_Ll`y_Ut>UzA=S%6Z-CO?q6e+#aZu!<7)=I7QZrlCu^)FQRio-D?#QV6f!;!2!FyGq-a71J{oy*0Af^%>ClJOUdN23uwaq(d|kBghQoMi59ac*?tbue{N{2DEb<=?rCD@+*YOL_akf(0<Lx4T;$wAXPw{GJyStJ0V9>uqs;xY%+pp~#8k-CzU5=Ku%~5*!YRO$iYh69Og#-o;Sz+n1`IGI1{EHbP`q>N}NUh%Hc})rQgia^j+N(6f90`fMRU516}mOY!zTT=Pl=0E|@XhOX<f>1T!W!-tPd+r8Q2CO*IQi$V1<JTSaKyS)!=h7MeWpmA{c2FHIiXFv%IUs$x^a^N@a+3p<IjQjKbTw6*8cM~BC-HRf{3xd56WhpKZidBZ>8nXsy)9$8e9vNJ?Diy1wFPF|f`TJulR}s$ZrT(mpvM}hVjSgBmIx*20nVdMm5_MH5cS}NCCewm35wPp@G8jlibzdfw0)(wq{E&fs=ouzyRsw_#{lld{z)53&=!W0$Vecj2AngxWYn){A^*t#)zN5^`SVkx(E+<A%96L@Kq3{R_mRY$RmVz0`E)iC7U7~9~mv!#-K$<bsHS<+Rt2;QY^EKjJrSNLrUG!%sXIi>@<k;V|zcnr+#4;re(WEIO6FxCv5{!za#7qu~d8mPzdwqj5_n}M}kZ2za!{CB}lu9T(7iau725luJ5GY0Kyahyfcwn8CiU161D!782y5!YRTr$o|rh}abql00o^ocm*c^-zW9q_V?#nIlq+PxH(;+08b6<1oUd>9rJMmnwWcKm*j&|ut)LTTLhJ`-Ozv%ET|%H5pUcrFg-zZ(KlUxq%8uU_}$I#%DSc}ScRQ&1e`l1QJGja0UzAEB)BZAMJk?-C(9gs-1J+7FX4-O^ogzrGI`7vlt5G37hC-igI0mUT@Sh?9tOMXoap6v+Mfx?gwKw=t0_g+S=MlJi!}D!k$n9c(g&VK_AsVKOTW!!QgZ5rPB5RBnk5Zy?vUc~+YD_<kY5{asU0nvIOa0JM=lwK2Y#G5Cy`YQof+sSzV*J4cE4$C&7W$LA+h7bVz_H`AYbcMYHDQ&TMsDW*;ShMe*g=U0uLaO5MUe8wKoKso`)qfFrVL8?9o7NHZ0^nnlu5JW_lLdYgBeCPeAV^AvD?3d6VqWY-x7<wfd0RSKo5G0d802~^R2!#T1G#t&6EFJ6v6ru<d3eZG|u{tO)1XC2rz>EZpAi%%?6buN^1OR^smMX-9c|1Q^8!ieC_YDxuCV@JcU6+9#7W>f;1*x+`DmCYE?hL0s_`d^u4FT&(?d+#ET&%J|acz~wqH0PxFgxUP9cA(VM&LNW3f!MSg;FzL-6=em=<Ff~G*6zqo`pDvMl8i5U#?Z6Rl&@Olf0UQL8-pW*^c7nNeQ}ZpNepd0PhXsQfK%&BTSj9&<7<XVh`2WsnjuGV8ceEJQtXB2E@QW{tR{H7G##Anf!-}*igHRK!tDKMh!X7A1`2PRuXrjJKu+~UcJp?0z1xj$WVo;hx@&Kk11mcE~){f2-#F9^E~c>8QuoN2DWLW3;H#z>uE4CCKC7ABqMPiG~8PH&rTKs+I@D`^?_ia!f`DMUf=xi-egmL;C$&W`17CY!1M-tOgDh<UP0Hp!*kW*#pd0Xs?zM}c`#6XL-4Wkz;HT&bt2N4(+#A|FPVK85*-||NoOjtl_4$}h!wb!iAxOlxl6&Y2h|Mt9YJg<1?Yo|vpE*GEbXkZlSaTlY%>{Gsmc#zqS{YG(rqA}#0O)`|DQ~}v>#(VspIb%-oxp$3sUNDNLjPoMWYdXn<JxQSmKjWOp~C>VL=PD=PMqh9xiWqU*5T8J~qEvdvxV`(B-PX+aZ?7PTL|_q)~wbDA6e`3e>>mYH0WCIQ0#F>MX+pl?HJ+VwZ#dr+Rtzy5`(^EkX$g9Z^-sNyW^JP`=#IZfiP6pZZ6znNMrCvjt(Nwlz{79Xw^os<OthM4uWBzqwvYHObqH@HN+A9(8t8EG*O{adwq{d~5QuP}VlOqrEWN0C+++r}C*5lPbaX1O68<K%2@ka{OfaOmF)=rIKJk)i<%)U9)wcnmha$8fpu;V~ngxuJeKF;*-ZRcL)N{{%M{E@SoOKK%YUEaX>jDn^HGu(b!b)?Y4k*IVSr23~Q6nR1=yt>5iDfbL+rX2zP!vzrjF^L*-xqn(`kEXAnsLjzW@cM{ZMbbpIwoS!Vx#l9Xjj!Ou00VG<>usAl3b<$NXwQY|YdQxk+CKythO%HG3R-3k$E0k5bL=I60(pWM<M2Wv!4CcwEksZLyiS9PYcn37GJn$q0;K8(Mbo~Vy|kRm@(jCCj1YTlXIy()R4CR7@%ZLYTH!Vt;>q;~Je)X~`=m%xs!%KH~L{d7<Dd;?{L(!&ypLWTS>9?0Ebf}?R(DGFI7_D=&8Czo}W=bNe-X-U7O)x@B{n;J|>PiKdubZ*51;Ie~Vq`Hfq@*xr>D})NGO&UCsk|x@!#*|Y0t7I4(+9en)PjvTo;0F14CG%q`GM2hVi)VnQ1_!(=qpp)J>BnjFW^6Q4zR6x;)jXFbeADPps_ma!C>eLo7kMghQ--iGqkG=BoCS#*{T#xBreTA2_XZahwB|Po*Eza>wNgQCWyTY%;l2%jOIsPChpMv--rx+D9V>T-cxToF+NVoMzN!KY@53MJBF%J+fdFCt1fvxu5uLyBPze(+bQ6fg8Z&pJrDKQ?omGaaX>KX-)hfJUJ)+KEY>&i=>-xikpdf)y2#=s5iA8kONQecEWMoq2v$%nBlkM1H5O)9uS`kW-w5enf1Cm3q<Zsu&LG*u)(Z(ZoI9x>$0EV<@phVUFEy$D$5k#fFWAfI%=)mP!&QYX7x=ilF4BUam_Y%3Q7K4=0-(7qvr53_sEsi|I!iWK_-AM7b1+Y87K=vbwSeJn&G40o|zrgWf$W2FystcBt_0r*IgiJX2$im?(=j|TT7pBG`x{@gHe<XKkdS5|IJ-<3H2!X^niYfi59>GhUr<V#X3tr4N1V1FP#`NASVg-^QDb4)fb8AL$w3N>C{@klJv0+sAg5IZKH~IIaQozCNKlbJC0_MN%@8oufAAc8Tf<JV-ry)9?KHH^H2&BwTw=QHSR1Zlg*$o~8*l^0=<(`7u<w`!+H{f~YjR4Z8cTy8W|3iv>V9f(yh%b=^R>r2BZ)Z3fgLBE!-j!^)5zD93QZE?*|I|RKzR*kBt=XH+krG!$tmx%32!*iyP^YB@-UXOVYI?yUM$n;-ljjrwX$&9j5Pc|YZ5bjrXp{>2Lr*y=mam}Q#BF(OFrBl+sKOke3PFPyqCwhIe7b|gi3k+5Tl`jlz-CYUj@HH^#{Nd$k8o<n!&AK~$H38=wilAcHJ=k^InGg?#r2yw3D<>nRdqUfhH}pzZ+8f)M`CTvN)PjCHL~Cb-y-@#2x^H$N^upawdl+1Y45Vxsqik@Yp=wJJiwjxLpL0kSV>Pp#6+`E=qwW;3xp^fMWD?MqV@9q2Mg^sEu6IiU<>54G29P-Ih2Q`NOCRAaw&Mk4>CFp@p;DdHp~Rt3()gwcVeST)FMI76`2d;TpL_X2VD3C$v@UsIW}U;UBqR}8yZET>!X81-XYxD`VF4T-pyg5(A4UlsrRfu(qEsD*<6yv`rtxW!BodZt5`?N$zXN87z3Z_vS=ZTgYfjfFjzko<o-b(HGKjYE(AG3;n`rBG}iyxl!0eNDS7c3z=*%7ObxU;#|nrP&hOTMSztdZ$q*exE03OukLedfH=oQ_)BfM>{3Vbe{SU0CmWfqnTU?4Is@K#DoKr6go;qN?WisdU?!>@>95L8Zt`3?ubj=hA^ZJ``hT#T%^A0*U+@NFP_WrH*6@p6&|CQy!aN3MYyNYkft~E$RzW?d*LiRY4Y#LTA{&X6_MV!TUY^(SX91mra*RG7hGIB>h#=pB)9ys1T3&OB&bu{woU0Of`;IgNYD5UGz4kXBnE?6!sKBZqk8*f7IDY5AWBsW4Ibc2>?Zb~2^=5h<e-A+3O8l`C1-qd-qLa9ws_j0}YqN&6<bw~+mcUwNss(VI>9L|kC5jHQp3xN2y+9YsfBfrFsn1)-wBGuXd$Gx#i)cKSW(nSU7YMO*Zbi@POHqD>+Hy=x>KLZ*L1QwvP4Ey*3Uk+@Aq4E^c5p(pJE)X>Z!)m|Q(w-IZDz#f|5+&fo6DVZcdvyjNJYcEa`!1i}FsB?#;4YObE~X2hQ6>xh4g)tF>%5D>IUpR+S4jw4C45j)r4l0tX9_coV*~yW`n3DL7~N_$K!{L@+sdP5IJ<0KVO@@t?eYi}U>!fp25{Q#^y1M?BO#U;mSiDqmMwlPKshwN0HSXB4NQHU*pD<DAZhJuy1q+5{`kaP6Ahv?T4qh(DnQU*m+3QTP)NH|U>w}IFA4A$tc!0H(OGkSEd?|o$s8D<K8(~FH`F2R6AFovm1s@;0V1RQs>BCBSh7$EDy-+^MY=&#>(($xB$NY(hwTB#?x&BW;2ON6gKFDpo3y3m9k8#0mCYFPkFEeGGFBHUJ+vXpBXnb%D@s_gs+iS+HvCArOCvvTUAEW(#$<ZVxjRBqC~@zg(keF+n9SJumpms6n`LS0GDNR~{fe+9uAe($Te}h{*RaSNjK8;7yY%b0D2C)Pu`?2-`%twI^qb!(A&(n+<@z{NcYVxOg*=7#6^vH5sUJQkX~xYL*1Oc6F3SolTK8pXH`P1p5R{x-o3ElQRVs6wWmS?Kc?>B4C5m*=R|mWqk6J&(<8n8t()5GJpech*gg5s=Ciq<-mR5)jc#}Gpl-qId2>~cDjvjM&$#_OqmJ2E095SZ@9Z?zngc5fCB+{-T*mS*NhQBVbYKmDQTqwZ<iW(CQ8Z&fx%w%!po<|PdrzTPn+)9?(CnGrjh{j7V6BRScR8L!4d`!g~%$2?72`8p_)Cu5&L!|H#BDGQbCSa>5g725^HDsuHy+Tg^*Q6Y}O~iVYOXDLaBJ62je_ODX@Ktr;d&6?0b)t9G4ly6(EBrTiu$};33o;p#z<WgY5+c-WnEh|&c-qPxHMSCif%Gtaq)zj|+8V4!UQyM`mni#eu>`M$7(zE0*!ZxwjIO=oAPE>C{l&5fPSbRZ;nT)v%21*Q&`@e}C|U_+{bD>q12%{sxMyj&aOnDEfJK}UFr8PUq<tTG_C>TYhFqx+!)6TF=K%lva$(pW=I_hfptkg;nF=?O%$}Y7<P$-Etqg?<b8f}=qVfz4F%W1%#z8$eyZ7SdKjI53L+J&F1<t}U_n6Ugw#q=ueZU&#AACYq(A}atBp*zme)ifN#?ja&PiMxPnos1!3y9eC=<N+FOUciVZ4HqV^6Oqm(<~n;?n3)!<e;dTFkn{{>a;Pq%3!$8QzcGzv2yAr0!?}H;I}*L+&XlMKd84O_;4}4U~Vc2s4&yq%?5rdKt-bcYBHez%Lg7{{l3FxykSqn)j{4|I36^^^P;BAr!bw^pE@xY3Z#tT3VjB!uDlb<dCq_jZ2gRb1%(ngRxe9b(ZXKY6u|?F#4wQEw<N(UVty8$RWc#`3!?esf{oUM1uQCADg47k_nO6ISN`8b<@4<fL8C+$$iFB$H;|90+Wis}8jeJW#X%d-UctZyHw=`E6$Vb~)8o2h#tXbog4b<Is>F+4`H$z77J=S{@FfO`r6K5|eChxa>txb<!CV2iX^<ldvAprZMRKcb)g|%@Vy~cw#ad<ld3sQK%_KA%KJn0n@PNay!Q+5{&j{u_qC9hcH;9p;q@k0NXhnCa^s_txbS>{}(71~AJiE!z06c_4B!B1Zqf0AuM&1F1f-+Vm{?65si{S0yFG@{1h#LLD&Y?!pT8E|m)UbGT@K40wN8$w>s?fps(J^cQFo0r*C&GNy|G}MU-o+;&SDac<RNr&0(<Z1wEcT{B$j5{nUMWUf+CMoHYC5l8=H$b)q+tQ?&Jt_1!2*904jklWhdH!P>D0pZS*2A4=6;Ih*qBb0775v@yG?nBzOCSpUvz=P!MnBHzT1!F6pYGNL>li7#w9eHdU9l?rC0hovvfu(V6E8mvx)$!PYlVpCSwAI!3@7Wv;aTc3iyp;Mrp=Bx_v+E;@&9qamfb|{-3M~kBgMsgp<u9l5MOrw20si^BDkW<Mi}$Z)3A4_Ty4~wL=*OG3OWquFh}Dd1?<`35lN9)8E2}N{5#xwwF(OqHG{ZF_s)9GN*;bw$j^AlD)76QD<plcHOr)RE$QMw#hf>2crRO`vgG`G|_(?8v~@sJ`e*E$>;u9Dk5Zz+7jIheDFb+!#B>M>?m|EIB*jT^qqK4n^HCB?Dig?^15`aX?~KrGab14mtxRH>1QhO((@YT^iTe9oS+Q$Sc?#0Q5m*L)Vsz&aa4SLG@vZ!3Z7jjr^N2WrRztqi1H$Iwaf0Sze&+a%v$@A0N<n#ic1QL5@??^ZKcod9*Fn3SFJ^(s0qTIW+PnONdouLAavFowLqC0a?}4)1i&WB7<^>z9V`?p+%?a;S}?;H^IQuzj{^h;Uda|RnLA~9)uloPXvZuVq~Mv)@qu%i$}>cz9)%XZkV2KvX$<-y%85R#Y9UU}oU>PQ?bQHwS1NryqPS4T*Zs8$P_FoSw0Z3{%>*W3CK6b55xG~p)l@R0ClEyYwWz+5!y8P)oz(bH3A5jLFQBSzGyIW?e~Sa2@jZW@+24yuD0Dqtl9BQCs`Gd;TIa5=(py?J754~}O$({b4U0r(j8HhCOfwNG119)DjhuuIDFDq$(_s?uSO-4FxyPfFS{-@(NXR_rB{ODxWE|4%u~i9{pQpq~C@ra#G{RTmUZinF4L5oHP)*5N43IrPM8&dD;;?SN#8r3!eC(nD+`TME+=}Zfq%&G~n5_CS+YtDYt)<N1KCg)pGgvM~F7X|4XtZ0jsdo1s!<?uGU~EoN<P*hP4HAqL&q2}e2)ZFL8M>2n)siW6a7I+K83Yni*aJ{=hT~U*d2YLQ@JY?aGau~#)R~K5;Wg;tc{Vk~Y0n(A;Dmdvz{@+X!7Ny`Fgw$T-vh8$8iN~C336QV!3=pA4U1qG_kzMQEi}=+-4F{b(;YbSuPhA_3I`^>PZ$swxx*k=hHSgnj9uL`|42EstdeN6E%B^n;CN9F0Q$M<r(_CK5D5zngMmfVx9LX>l_4it886|&vW7(j(A6jH?b2fS{2N&M-?!;Yv%k5&lWWc9Zy&ZfQW3b$F9Zf$l#|t!W;3EzQtQ+r8qdbP0!ZRoKY^BgJ0Y!9idwn~LRF{O*+~Q{!GpVqV2gq+o`UGhTo0%B1T0tbHX17_!9ShYg%%;veWM^5B4kFqb`KgWxaEzS$(YK2DIWS@3p=&nQY?3gGDT9t(ONZZUg^8%f?};)5E4x471M1&gW`7-*{*=A2~@bzuW0fp+x*GS;Axmi?=B4w2(m=PSDi+^1OHBjaP{(TotaIZ(hU65Z}kZW?44%4U&Pb_n_x9`odnF$Qk-yL*+c*vhW~WPRd@}n5_LpP@f*N<wqcayCAw;Gm;f^ktCZkp_lrSiEsa<ae$uYBKceiav>f{9asgs7O00l#xHuVzt=TBRmP$ZyM=yPkwmFC1PFfCst|~fWg9H!WmMP#6TbV_@o=4Vh@TA7;srGG<tu5IfoqzxLz+gVG^=D-7#qNcma<L7EXxT#FVHLYi70^K#wWH(Y@bN5D-P+&^W*^SQkrX{9ADO6o@zv$f<DZ<N;rU|&5kMflp+Z_du-1P+edO$Q^kpTSYLgUA$3<2TPGbL?^*<hfomAc$!Q2B`sQ@Gw4<uL`EhDrzJ|$seq=w&f(PL?vE>zrV9RQ;R&EDWylM)$2U||M3ma*bnYbKHn%^;BP15$PPlm03yUlSE7?1Ln3m|8x;`EBdJ1gK2CwIxc3fvFl@&D`GYjmE{}Wx=n{9h?{YN?x4aMSUk`06pZw0Q&gBD4m{B46e*htic`^ti9oPS>%6hEtUECD~-G%CNw3<d#~SQ62d(5Nnd1BD59jhTGU{koqDk9i@~JJTr$F3cFp;aOWBYCOljkhCvPiK7BO%dGSe00{RpB>UR9rd&LQvF2M7_uFF`pWAn`EIVeh*CXf727EJkMEJhnIyzKfz!rSuwq^1^jxH9M<X5v5KocqyP}urt*MKF!WtES8{%bGDC5C}?k356JCO5flX4Zt^OZf<btKdW&|Q1Q`9h9+I1QfM6YIvkV4JXEu<7JlN%2<+zT*(s1ew1bFxnIWh<QC*2!(PVFwrz~F?IHIWYT$&{dVu`|Tdu^=uqjf^QRRy`vnpYjUC)>SaZiff16r12f?JU!LBf;{zPC}SDb2;tPu!W{?-x1v{I#siBFkd?|NdTMZ70OZ|j#!qBP_J|mixRA4L*-pgfW!$I2F3sF%2)aGhed!trhi;;LA(!Z^wsgdv9|N7$Sm+cQ)8KMFFB8W$>{RV_T}!kgrKzb@u;0J7lJga<#>HZ99O)F2nXNwk@~s5-iHBv0_uK0a9|t|&L}~wL!6nAYWdXaU^ku=>w#QQc%rY{DoD&=du((A1mg0f=vi2zTx#)1;ny5V`xF6SteXRS23_qGbxg9m4OFkWt+5jpKyL5SFf&hXo>7{ejpl!ScU8Ops`ChNJXex}G_lz_q0^eDbfLZ6Xc7)L9j^S+y+7*cshYk{NQ4Hn!9_qr{@1X6IVrG^*Z!RC;tuT&&e0i=T9%l`jTF?d%>q+AF`UQV&KlI=L%}kVx9WTwCrX|!ui@*rL^kiVgVHPXA*q8}4T(U!6?ED9l^)3rKsJEybC5A4NtJ@_|<tWGPDgtUZ5xF_KT;`kvken#^W~z6p5=N65l<goOtzFLF6$@?L{C3CF<xSWaMM#o4RvYrNJZV3O@ewg$d(N&$WpaY+t%t;EOb=1%?d)1IP^F0=tpTI)g!Pe!zZP0jZE9*M0Pi4&Ke{>WNe$WAggpnOTUrw3#^>YrR|Dcer8*UA7ED9{SLkpp-4OR&eqSsxQ1(`~_u;4N>B*J$I%4EchjUN{5fwDd-V%C)S*&pOV2HL;)21>@V2T^;*vUB$EBznklQ#dz^ZpU~$Mg!XZV%XBULadf(!ibC2x2+?)wFFxDdF{>BQoA*b$~-M`a5WGsZ@2ReJLlrY_f}Lq`5!w2YFGnjSw?BBv<Xw!f6EsWNw*CC-gF$%bOdn>rEAcs9nC2kB~ix(*+}!17`j10E{mgzK8d0b4gRc%U_sVDb^h9?+@yff-|O^wYD?)xG<oCWr%!vVmx5;f1K-{l<Hx|F_`W<=mH<@1oy-jm+7J3MxzZF{YRqR&$oBBii6Qu{hb(d+j(b8qIqW(gbrX1Ey+b|M=7U}xM0mSxPgxEN9~4?B+6L`5nyq_ddl;uU&XF(zy=hts#tCks*F0ohsu*!%rW2EAOOz@3ZfNU4UAC!zhaQA!DSPUVV+ATO2#i&dz96*I<;je(=p~K8+ze^#!6!zhuZ8<2qZ4r@e`%r1qOO4HqiESnZqBdon0X4xObrv;R5KRZUvPdsv|Jaqhu%ca}5w&uDZK*U-fs;BkGv*u|wbuTqx7#JNPY<U=rs$9DkNnGVe~+fV?sxZMKP=#BH+5QtXyY*26L;INT$*HqE`NtfK5TVc$dXD0RqBMt%D+k{PUHSOeugHk&d}D)gi4tu^}^gN+D(4Vi(|kD4n>z5P7a;TD9%&nCiG;)FpgAP0m#5LA&4UBHl{Ii0s=>ZbaUd~C9YUJ+t;Y!B=CNwyRX%Sf(|u{@*JN~baRml_M1$WY!q6_3>9iFo*(N+ga11rz@KX$pN+RR)ESnR8-pN@ff+1iACh2gECtqD6h0_nLb~Ptsg|Xh^9_?qzOD|Izx@F$zX~8JxFDF{VOw4NdE(6TQ|HMMXe-RA}$ZnmK#?I`g<f&}@G&6AU^aryPAZ!UAFDrk9!db2`+)G0Az`PHX%i4no9>ZhXeO<~Z{W&#TE6zsdpS@yLOnWKwOMUAC?7IAWjEianc}yoe?_-;oqO#lcZ#{OT(J{ObVq7|{Hp3wDaZ?*Q1jV#g3C6glqk`LmK;Lv=_<GA`qsGcU?OgQ-kEDI1OgO=rI-N}di0RV)OvdT+cR$uK*tf;5q=Sc#1VyGb5BLY-u$sdtzgDdcUMzm}+rMSq7T#rUOO*_cF<1jp`D4w^9<pDwj_8xE@#E!IF;Ln-oRP2(a3K;h=}WELDU$|gJzgH>9^5Ib?1Xi|+mC%MoCtWmoOU8FuCkaW$%m4W?y4S8B<{_t6=RNjDH;W>liO>BVEAXaX(6cBHvrKa6D9#%Kr1a)fKf)1NdfNl9oFy9YIt#!HR*d16@AC^J#y+i)cH#v9pCtts96T(v4&AFFF`k@!Lfc@{BOYm-89|@oA92)42UBrFu>1Q23(-1H#{j&-%49oXIiq#NjJP-~xAb(33wbJ_g&(t`wb%9K;NXr`xuFs=<{a_t2uU-T)4>i4<<Wh*lcj}k9p%Zpq8Wo+H?qaCU2zzS`%^!9ZkITnO^j+1g5jD)xT9q#6J=vPAEI+Aqi{k{YE;#^z1Oe$<i(p#Okn$FlwNhZH#L6O9a68l(uH*14iRv;#q}9F7=vEmD>IBo<+Le+(p-lqv*m|~ou)<sk4Uua{RofVqhrj0M(?bNn^_zcLz)+tL0=p<YUVJ_U{WZ99p?|AO@8RVhraS==KqXouTd#Jqj~y$kVwTEC(Yo}VY%gg=YWjg*txHj%d6TnOQ8omZWhchOD!b5=>mJJ#-jEdph=L6^tW_unMPd}+3wM95R8?R-EpQI_SQe<j@~UUX*W6`RlWIcc`qCXvlR^g8e>ngX1~zgGh2=Y9Zdu)aVOYd?b6)_HorG)_K1>caIZf(1<S6L$);hm4Dbd4*Jl2VW*%0==*vmh}u1Pmp5{pAm%u*J~jD<J+9Gg=G^zstD7g&e13`fwc<j|eGoH+425x!!vXt2Y+u6xxzjJH6;I%>O)aCTYhK*>G2<!7W?6l*|UN>%84g*VBkd|20lUbzO;LF>6RjHR!byoz9ynXwzqU>7ch1K``eldMZNDplgVd7})?JR_W_R6z6@fQGz%mgo$c#DL=W?<}z%gZ6F{02Z*=B3dS)u)(Uir!*ETIwRiqOKj1Lj&&>K*ZzzPX0CTuyrW`~YX+!x^TTvcUE%2m>?jo8$b9@0;~wPDd1?y#w9n`Jd{7EGR9-l_73+H*)x?CrHBx@p>HoH!Q^${rf7(fwQA3X!UD^;jw`tbCwSB-`5g5lN>ig9RBPK}0{Rwr`yF<WPtL^YQJJfMl%hO22b{0f}I5j97h&O{Lya|PA+=tSOhrSW&KVE4wFi6Ixcu)PjOCSzJCoEGyL}Nb*6o|teD@f4pN0igEUE^s-_;fyVZ<`9Yur|e@8%k=f1DTvic!|r60)R)QoU>7b4T0#b1LTT^3eSVXO6-q*;)c{}H~KrDhp}Z}rorN!E|Q&Db7Z-LY8LsSB8|k5N;%!B04Yx!aaXyAP6e*}7sql)neX!(ZGvB}CFfbeKBXi(;qK_>UpyEDe4)D90i*PLu|2AwZ^(z*Kp@rXU8O63HrBda!Ywf7E}i)SH+2G#`W2eviPsalk;-z0{zpyvnFb^v(P=npRITfm>}Q6d2iIUnHEfl50Cc?Mifxc=_l=AjjW?1as04T$@CLeD_B+G|MSI?r4H-iK*G3?kP96H+**wG8iJl8*Wt$7iMiCIUZK4>C&47WvY=_>;USk0wBMy!QZIcmwkMh||n8~@Rf{s4BGAPC6x#e@qDUooT_2~GU!VVj=>|wHJmNAX=y!7#)Dy#L{=Li~-ENB(1;q(>QCa2RDuNyTAY$t=P;!4&>75j!>JH`jXBtt^3^@$|hNZIW748%BeT%gyWN?zf!Bt@s1(A<ANAs-fyM=FdG&cy+FiOqlvip};B?W@lA4!U3=m?#*Uht9rYT7`rMb7EF3Hz9sD3R?6H6KM@i6I4M?yYYpmE#V!rkv>pwIekElE+yAp;JHtt6Uq_E*e-q|yh_g333*+q5%@2_Q*ub|M@+_ANq6T=NBytV6)R1;{4zIAD8SuWU4BO}`rcJ>{8^)JGa_nR<bZglytN=}zlqw;Zj5u1dZribCKLIby&<CeL9#nuCgB5tiKu9u+`dlVj_lQ#=Uzg_(-J#o81)Q`FV9{^eRfzmK9@0vWOvtQ+9bI3{S!5Y2xtn7&Donaaj(eEan{^yB|1Jwt_XKVUERBUQsqy2RCLTNg$;eXR#<%W(0T<ExbdgYgB#zKmFEjJv%|(9GY*6<L=L=o7dSKvq&|u{MyN}(OTsHQL$TgX!PkB97%1rRvGJCLyo8%km_%R{3m6?hA=u(*t8UNuh;JN*qB!#;LjrJgK%agbIPyJq+<9Wd8w5MH3abgy(DrX(Yx?8<ecUBIE?H@DudQD-$<Jg2_Q;E21~NYrK%7#zUQPr*Y7u)x>CTBYsOC}T^D11+|B0<&Gr4$6EO(ZM2hM)OmwT`yDM#YXo-FGH*@XLbpP_hU!=NMFDl!1EAAFArDKFI>UJNUYc^4K5Zal@hamMsVPr^fTb>_w)=DfcyS~{d@rWA@G8aavp=%3jKy?ZtsY<UV1jlG4|Copa4;=!OqF`!BtMZ&U+@j19le9)60e*;lzuW^?AG@Q!k)p>8WR30UahX;oVCBbtx@?mh0*BPR5lKz@m231!>S;$qAhcH(8;hc*H^7ADmhlYd0K)4GYz`f7Hwy#N37?gDYl7+&yc)D(=VcB8ENglTNs?Lcb3`>>JD+QKS%eBy|%A*ci!6XXVdJEVkk<&;+1N*(Wqw5Io4$B9WnjzcAWg)VVu3}l>tisvRMw87jhO+O80iH6EF8+o0O|6<aI;HR@64?eRBlCAQ^$P^*{9eBf;H$vm3VL5aW0y8N@8#B+8LcS79sp?i&LgwDy6!EPPfqiufJjfhg}o%mbymnY=$bwLNv0CO)fWDLcrC1m$?r>;w?;h4i(zcY|0C?xAEXSAb>~Tpp7)-K4QoXaAJrc>(rJ2WiA^xaMd`O}5hdF5@a&|sWar^(>>*B3{){uir{fQIr;+&LahU#+GmYDlL;~Pb+GTiIM*51C8blnEP6n2}$Po&aT!F>$gHP`0^(9a$+P@UY4|$2%RQ`!GfnEAKM8|y$CMGTYr}*Ugj<}5$iNZ<gz;jPE=hR^DgRT0#^ZQ>dVG{4uFwMgFCY@i8@+Ldd3}q(ZI0dsIaR^>Goo_G2y-X)>vxv^2G1P&hu^S(}L-j1(zt5|%ZLV^=p0l;V96FO~mC`}4id$qjFO9N57JJN(DYj&rj6KE}PAi%d148E~nu3)&C0jp`T4JR9x4C6YWo6m<0v_;(_+9ofL3?pOR3smgj}%qM@*`VunJ@`JRS*fQ+DDLSxm_n!8)Tseg3k+82}5<k{wVx#8_AQ6b^C*x|73|Ih(>2gR4tY?6YpT?w{?^dN=J%hAh!{x>w6-*sl!vKr!cD5N<*<Ku9g@V9*ugX+TeN^1*wxn_4s&%I5P>QHI_ep$XzqluyB(!Tl^BOkan~T!UZDcaF{rnfZ?U)sYSJ%9+=9HYM}hFFu10ZQ2qYxB>BXBmwhYkMRNWe4r6XM0#plV`(P;t*hH29#>8IZ7vOi6Gc5ND1Dswm7ezpZN+wCa=g*RuS3{bKvz^G%)xG9s=1O{9#!*38US|V+T`kK)0y(vLBr4r%Nl88ir814KGme<2p@}4}l@OBc)mds1yA?v>k79OXESVrqp8k-%*7EQevixjpsAal}%hMH3CI7+%*Fk=RH1Ha@F&N(3%SOR$xpBw`=Q6AHVVAyhwYUx`oclGE+BqsK2*2PlAAnI?Oyqu;tv-Q56_=;P-ZcYZOD~bF-Y+)eH5h`Piy8F@p_CF}$`dbb(FLm!64}%i%qfKYMd^|p0N%^MO=LU9a0E@PR)V^#O?1lT5l|`Zsb=x?yZAcPIIl*c_-8W4Pk}W0S3GKA)cFSg)vXXg`Nkbt!2Tpv*vnNjK}ikCo+|lmM}7%~Q20Wo>6S#_ZMXHp3aj$v8UsO1!>I5PUFjS+Vtg#b7IeIp`xyU9g<9koKuaZJEg`R-+_v34PpSHjN=?&G44KYLB54r@J4Ea*oOj5)l*-pX{PQVQdZ(3Y{J2tiiF>80bRNhN{>=wAb*HoqAubi-4GRF*@2y5L^~v`dE3*msfh>Y6Rc^o#r@nkGk+{39qC8ACEhF=TS4v7ZTHv2(O!y%KIZxx(64?B>w|-or^xXY8#Y;}50vRnA1$R(Ugi>@L&nwxdxAjGG7!cUdup(`d(dSAiTzl5UopfRY6bY#{r)tE^c#g%o4MBpg7a=+7%sE%yYpNHKy_T6O*YvedMc%ApnF5Oq2}3_jHY7;`{v0WK{l6p{n6iZu!iwminF#D3(sFq$<dxiFqhK1#rgO;Md!pJ)!7R!J@<K>p33U6uAU8Ny!3l2y4N#4)1|omrM?i<T07c8^u4&?%YBcs$jvYFg`L*fV`ea>kD;pQ6>`yiDz1E`#ubMG^-pUY8MQKyPvlLpuVeoR>b26?T6`8Bh%^k!1sn$u=f`8<1Nt)TGXK#gczrT2bdp<=&tbFceT_B5r&keH2cD%fYOhg7)zq$X#^FS=zh5iinsZn|6=#3{5S3#sf1HHiA=7XZ?7js*5>8Ui1CQ->F1voy^(_@xQDzGVIALVlJgHra!-wRt{^o1jq5}Bzj6m4kP6>C{#+X3enlAytBi+X74MF8xMD)JZ~ya>i!jdM{q(;2BciuJmG=H3lnFqKRwQy}i_&utf0VYLZW`eYC5$`1~UZhYsr_Ho7kM^aViDc1g^)0jjF><AvsH2jpAA`GT{;h=7V9=7{Hx%FPx;u>%FwY>GQ`}-6I%96c^7JQF+6vZAm`S05<MHXkAeTm3<-hecVL#hkXg@KW*<W$PZem}Unr{PYg6CqhG%^cuj_^I+`z&Fv1f*2)<hbpX*SPCDwLYKe|wzHVzvX^#Uyz8cB00>K98&i{}=4(tj>B{`Ak=g+U`I1uGNyM=PHLRGeGptJ?S;Gi-^`hoMxXsBn43v5e+oD$pz{L`Am4S-S9sUYnf<`{2RiNyFNVDRD>Epe{?Uz-J7bw{*gf^YK?k8Xlh{tzaz{$!q<qfj#SXSRbn)8aQGz_ufV&+rQ9*_RDC<*c+?fnl1GNp0(W6NeRR5SDg9vVlWo;!FLNU53$OgaOD{5nmk8fRVwwmuT4{IvTjI<0e(A8vtG3keu^ThXFz3m0F1WL#?QGd3b^O2y`(?JGeds%9Nf`E=y*a4`IGV!nzz(f|r4;O3*GjUqkw#dt_C!A0FB)P8S`f7kl3f}DQwv25|sVlfAJR@_lqjPfF|nk)veo*<olA>w@7D<GGv1CO%vL~bW0)L?l3lTI!w3>%rsmjhTMeyLE}4UHlS>sIVPaxRAKDB!e_*U;Y{6<ECe<VUfMKLRQ#Wp^HS^9ng+Ny66XMUrsB#)0zG7o^1OA`nSvze&~Z^2_pN0aAD-7c#Yd!X%LA5guna4DHvg*E;!Aw&~|}_!V?{^;c(98Avlh`AP4QsxZcszx)XL4VCR>eCu&JY%(zDg7IvXLdr3n!w*u=xpv8pRLB4S5cH$36t+!gq_-Tc?eFJ6Y4x$8^ili?+DOrqPNZv4Tz&;OAmqMoHT_GZ?a{Xkp(nm5zH`FrS1D2IG1>`;%;nyo+@eI3f|!#adfP3U_;zU^3X~y&$`IvM35n!ymhre(NohfJ(HfHCG|c!HtCic0rM#QS&_@|@>}K3#IgRHCbHCRK;?uUu>P_NqIuGsHmK2kewGs?1nNm=3H?sftb>V2@dxr^R<~^{?KmR}Z=woF58iSit0obPBkVufNAtGYyw&+ScRX$0;y+yW?yI`x>iPYl!{8wMY0h!q!QQtiMd{eBJJpHa9wX4gPy_1C#57{~_WQ2r{SF74nJ=MgK(<26Z2`GCV-aSke4PBw5VJ{z1t`xJ69l-#tMaMXQAvS)F?KrPrK-^F9&^p#nHhRnU<&^?uwg>ina^w7yG1)PLztVnMHOu=ddjWa3?yHpmIbMD#w5f!udEZ3re)P1hU?zNNXTUGsEO>SFBB*S{1Z3_*S9Ywj0Po)&s2^(y)tYclxw{CUtG4w;Z{z7`)!=XKK(z5xAA4BASoNkhDUrOUMCte!V5VYvY?Scmr6?1wEn`Xyf4Sy_Op==Z^_=>n99v?-45s~W<K;m$NZDe(A+YftpcP9j3asF2f>0LGIj|nD=ovDLqZ3Bg2B><zt4^EQy6rpxP$s8&DnOrdXJWrjWr9YtnL_j<@@C$u!wT-bNNmPselg(<5Wj3^>3rw;_gRZd{@IzC?}%qOoX$3toK&B}6+Zob`sBFyEu#t3KQ0?#un3!Ot2QMCTR2!Y?3lxiccw;g@&COpE&(#y_Kfd{qOweh5e3y?5K-54JN%&^(}t1@=4F{||5AX!diZdHrJauJFtaRYdYKMgpWE#|m?Xu|;l(`FEM_9HY8IJV`=^aaRl~yY!VRt&*i$5}jy!!-w<{TS$}Y)7g)LA%@e*ycaVG9Q`h+Ngaj5fGByUkeGA@JB-%yE*!*SQKz-8h6s;Om+M<mATj7c_AB4L{SI4hLZHkkYl?a~Is=`1khjz%w0HEV6_W&iY{igK;d{x}m4eie#XOzgo5beBpi(Ee*K(6Dk|?EQH|D==wHIR;d7);4Ztgwi`zHlsa)zO}G{?!fc8NKu7u7lb?fD~mq5;L5iUIGxoX?M-wKZm`WX@Vsi-xUv7Mc^Wp%C42jMpz%<@S5dhRa3B3Oq~%s#wcOstKEOtqd+RV6X?e2A^%vj6=h%ZB7$`w?8a}7MP*yGS^=*+EU;~ft=Rwjpgbj2xZzHNqHJ27$qu~GP{R0pxP#MS7B=nBUO9w~6WRxo@h3<R2Lrz_|S+(~Bb3HPU)vxSNPw{}F#H4}-PN|p)%u1gCe^`y-%r$DUtE-1ur>SovgN&SUp<<%GzUYMqA784mQf4sf<t=R+AFH-T3b})5Kzxxh^_%kC`X*{r{Kr)iuR{ShL6H?IbPbI~1Q#>%Q@L{(S^{n#An_%juo^D4>a>hyI7T*SNKCe+4lmh!?OrNblvURc+KCpOU`xrv-q&Qm=-bHZQj|)8;IDAk<i48(QxLs_xmX6tqKPvv!TXU`erQM{Q*u-oMXiS6h`BEC-ig}qR$E%_n;3<oU<HYSvSCtaY^+9`a(G*oXdh{~mgKm|$XQ+vuJogfjEsMNzjTa)!1!mdbA;iONY&1#KDJxesXGVopXV~Q73pZA13eA%R5)S0<22b1kLt({u()XQKtIhHog2jRl=ycrc%F>FNhSXbvo4imVQ`d&KoK3i2*RswckLa?I!O4@kamIVLtT9~+j!<i?06;gYu7&V%J+d)!yBm7VIf0Ah~T}5n3mg@Db(KX2`-*dh;@gl&m5yz_#-gbaT-fWqIXtQeL1Njwz(%(7(JCi$%A?2eni#Q3Y)qq;C~dUS3d)FVl%f(73)n*3;ICqOUf{!ZLr=-hnS(kQpnIC26hgI?qd9n!=6<y2jaqcF?k}f6MPnOVx0CkGq=W(u>hDS<ndbrB%Wd1?ZWe2heL2!UBy;VeHkB$F#s#t3ezgQM>siXG)sfkki_<Z(|xx0zgzXKI6onRyMGXuWPD6Sg+jhDsEpwO8zg5KW31P$@CIFA!nfNS)XX#Dv|=u%30v=@JRJ;~XM!J*S`D`)u>;hdHB2pF6dH7FrTP?vdx~#{zz0PSNbSvr>40%Aje@?ev2u?H#Ov5dX)n(TFGf+QSpX43zz7+TjRo`}k!-K3Vg9GpDL^X$SjcIsPoR0ks;F0Uj%sUUo?vy=`%R$+HRb*W^J43qC%hgMfmBJEZ@#BfMJN{s<=>DWAwusIr$c|+6K&82pEIm0JX_oHG_*a;RUeEVspkigUmr`s->h{1oEX`+r7+H*Haj576b4IiLEr`*bD8Z?ZAvYYvO}n0Z(Wx8k}^+H2FO=EgRiWTbHe-B2lT!ul6OI%;e~EL>jU+>6BaP|bDPoO=*U<J_YNDV`o>klGzOfAdEJ)dhU;ADWk&fI5Q2*$egvW3LKkOvP*qTtmFwEThO6S-suN!T8hVRn7gYfvlL_SnO_ekA`(6w&hg_|o7m@r_Ju6uyIv`x8L{UtLZuDj6Cp$msh%&MXNToP6q_ejo<gk6A-V28>Sl7}3TVv<+DQ$Z5k-&iF=j!};Ku9M|=iu!<`f;um<JIg#8l+54r@pTZJj_0R5_T;T+a%mbl%E1jY~_N}pGabQa!=S#dX+z1=bQMakqnwz(KXR1Rl-nUym)<~uV;d=y)EYHTF`Eg_RTM(NKRxtO0Sr?q?Ci+N1VYMtf*EaXiqAL;VZtfsG{box;c^2Kf6}ZY%tD2n0<1EZ1Y$)C?+7Lhl5c0zyF>En8ow~h6s<2cX@6HGty^Fg@pL#$S|ss+OUU=aJrXFPI!7`<aY8E0iBqx&-cW(5CJ)z$s2rFIa2P7V`pKJfiBu%bSRDeFRjy_lk8d&i?A^AvP_Oe)aza=H@)9OX-6cq$sx))(;E@BZ<d9s-uf*2RU_v!2GJA;Pc49QxgX-^aR)z)?~2mwHh4#b9vt^LS5mA5&RMf}N4>w^H|ECPqu`8~5ty45)Rs4!WR$lJ#_-<A70s$-{-(s06bGZ9vgZX=3Mr51nQ{UT*e*@l*|XP-9T%RNVfh-IiVFKwA{G>O;I3HZCFt9;4-$BHGxSrdmhG>@+P}&h+1I>&uN)}`^-eDnmNUI5LT2)zlHlNvOhzMZ?dWN~tBcxw4EU3DD@#3=Cgu^KKZRptg!-cIHeE<zAAr()NwbE8xgX)(aJ8lZvKEK{_O$HM08nBMd*`+mXGR0Y4U|70s5`CR0&##0g)~G$XPFG&&EyzOT@Q6WQP*Vuu?q56Ygb=PaQA)`59$?Q^lQyFs4(A4dD9#cK`_L%^tzV9U!wbP4F$>Y_7YvZ6W7%yG6~O`QEYWXl{rDCO+xZ&<HcF<o9&jZw+Fz3JybrP-%<!=uox`ItbvizO9GF*OJaL32*8(qkZ`v(PSl8$0#92OU!DLC!UOX?8xrJL*5{;zxcnzCfsPBeKFh`@0Fa-&_QnnfZ<;r5tBvSTkKs^sXOH2nt)J-PVkA-Oc$S}~pkD^L!5VmTqvh|_a>L)%!9^Ql>w@ecwLtmO3fzMN1!C$Sb={8${uIM3u1v0v<>wNhy1(jfB2(S*K#f`^z8Aq!@+UrsM#&VGKi55ig*Hyik0NG8E2nnsrTkqK3SseaVL>?y5Z*e$;H5YmOVHR5$L<Nn<^XFo|A0-fiTq1-P6X*W(cyqP3_uqkj)G5+;rJLp_x=Hnq79;%f#5%KpVw>E-(|9zy3WYqhOQ<PLn`vd3tJor&6h6P(CJDt=1k=NQ4j8wGGv<nBhCWO5uXSEUCJRP|I=XufVh=n0FYHl+w}V;v?@=H7AFr@5%?*UOl1w{8(}m7qBCVvD<Y6ZfWwPA3Z!@ep&TiZ)SM+1<!2ImHln2d8*-QlFd2U$t@J%6u+%RcV@N8nf?tY(xYIiZu$@H_2zv{(-vUS=+B9W4ZH_29C2g8qyv_MB>fb6K!sYARm+u8OZK2u8Q+qwW(L&zu=;rjCppp3q$6WL4md3Eo&T#E4LN1Ef4@Kh*i*{-~EepD1Fax8fvgj=X2o+I1)b<YWWKyFuwBi7Kt+lHqH*^VamQ}TeCKPbIu(KET&{{u4rErKql+`Q*TqPoN^=1Xe%R@G;Q_O^bxQn!5r6$JVhcCpmu8K*5=sOHQ62b^;<)NWd4`p&S-l?{b@xy7MYB)=ww&E*UfGSv1BS}j1ua#*Mpkv}P`>NU<lSyeD&TfiAt6Ye5d=**{5yPe-n)5Mw-_fWB__zyR6RIdzndmVgi?rUSCzP;1T+TH8FAT(+#UA4*p}?dYU$}h{E%VDuujIgtVqF{@_M2UBX*?{ipI6X{Rb|_)YPOP;e1T@g?T`I@k~dE{L*GBc&~wNjAWp)>hgBP=fiAP!HJ|*8DG44Bk7ONM>j3n_g4GXOCeak39_UA(Us@n!4uJO(1zuH;er-C|Ah0Dh^c<r|-jJ?jdV@H0jMl)`t}Va8Y*|b=u3Tl(Xbxhs1MF#}^nidX<w<I7${<v9h*l(MLT*O}AqJP^0dS9GIF^qX-=~<jfAfn*OJ*j>d^0n=n@Vb%EnzFE9`J&;q@D*Y00is_AN!;Vg1s6u)w$+suar`@aeN%=O>96B75Ui5dB$Vz;h>Z^n+qG6qcUUss83@|yluFog2T5^+!3auCsv1Wxwle_a;9jtR_AOA)B}&$1(Yl!9Z7QD`UBXloLUScw0QtQiSWJ)4}K0UiA~CPUsG*JJnUx3t6nsssUIUmNPK{?^^ifZ{vT4pI)srC;7>7hI*K=^=4NufpP)xFQ8`rz9Q#!~XJNown7KGQ25cZ)iDQ5TEy3@W5i-5P)dy(EuUJOk_Z|yB!Wy7ETz~ENt{+mCY1lU+rpMoAVl5^L%q51<HY@YSqvaKhTT-(a=OPct<%=V9shl|4NQnHi@iIr++(TJR_Q=H%$_UQH-d!gb0Fs1<J`BMz7nKs78!#eh8>t8U@M6Q{JquAU4?CC%zFPKcl>+$y!zjx+VLU@3!xHYqRZ-YaL$>*~(pka?ct^B%hbHt08cU{|AEWb3nkG7R9n7gOx$h6a8-r|y|JPbHKm&0F`C<bpiP~op0*}WVUuQ%Dw@;HJ-R<+-l4G`spY5-Haw|nOp3fAC94w?o_X&R_RiK)QS!KtH#UGL}la$cM(ZCpc@Zy&NA2om<vF!y44PtIg^`=+HX(lxOX=7c+=*-Aa(aWi2_e}-x6`*&$lM@Stntr?i>%5TAIFVqUPdtW#!LfES7{b7ze^D$_P)$22XO(nn2KDcL8?GBk0cMGLeYh$SKoL{YQFg4Bdhh`*LuN<4G%_w?CFCK2;`k3-5o6*p&cLp(SbzfOqg^#m3D{?EvB{h7U3S-l2a&b%j$w5}>v$X4)zo({5ehSnAZt+fP~JLL_!HHqje53^T{nv`H->3D)FF!F)M+tIYyuS)YB11@PlXJ7OnbaYQ@0S5{fIJnvjavq$GM<t(<oo?C1Qbf|0ZVPTmWz=kaI915tVlNt&ek>4>%stOL|V@efC*7Mj}A^F3fYz3HbI_2v1K<03;CbX&XCS7zG%Ti`)q`V+=*OpfizC*afT<qnCkT@ydvqMkv6g*`KWFWMC!^<F_KsWd;cbY2%myO<M+daWlIbNGI)ZB;!+PsgWGM1OLL-b~+eplR(CChDy?=X~{Ff?`T<Fqm>1SY8Nw1^`%tC?!RlS@k1-*Fq}dczS~nLp95#N8Pdb=7@n}m1P1Q`E55JScP8uXd>0SBLHUA%6N(kYfs5p^9i=?0*pqodK<g=~l7-K-lu6+S^Z4-lnZ{drqY&KH=>QlU$bKD(wU8igq--BSSmbcK5KKX_0QEz%3Fso)?hOl|c@f<>bBzuw3D%h(Aj}WKN?nK#MdzCU62p<<L!Qc(;xL-)b_Y(%p92`Q!$H;qBR&kh4Vih{&st=KvA|b|^(S1b#q+3r;T`mipP1i=11kgpB_Llz50UKJGmc5+w~;5#*2a{as==-}IdK}+iu0glW8F!3ZI+C8n9QKEm<K7Eqn#nCp+3#3+~h81<o%)p+m?&VS6Caf)sL@R<PoK+K~|FaZ2#Xal6s+yPK4LvT=U|+08cDZGekfI3KR5_@}$Vt2aqtMz(s=wr>m88*J#ZlG~I;jeyX%)qXgo|<lXdSRNtxxcWIB=kip%CWl9Sc?PmB9VWrW0R6NoyA0YTvY}X)j{-6ji042c$!X43F$N#+s8Ln6ozx=tIyDn%>MAH4`#No*NawQ^F8puXIZ_#Q;-4XOIJg&PV=xe985&%_TZ0Osu_npUL12aBgq9%$hGkRnQ!}|ckIHmNiMnAX@{j0K6de0H&wWsPI8@&YxEU%d<1UzMS8*vd>%scXeHwJ_O66}n$wl(5h<j+)^n22i3g33T*Ant5HKJR9S<QBz)M&s*L-b-`R{TNywj4$aZYI>T$%@xMNb?o;X8*x$tB~aPdzso+K>g^*!7rr?9Z+v}S*U))1HmLZ|f)tu|l%Dh+GYT*2YB*>NM9gu~9a?hT4di({ceSqe-NE#I+OG1c6@w>(1#t>CFqcvxiwEZ*izq&Drlr%UO#XXmG$foIg)J%ngKzH8S|)}=XbP|3;A~G#uzxpLcp_4U&8?>{^<}@oy0$;+OqcR&A?w3*V{U-lF=DIva8$Dm38smE(BW7l1;rhCr3~jm;jm;Jr1zkbpVt5&HH$r;XrNWk!_a_C2vio*BHBr@RB7zh{gu}E0v{OrLM@13gRWv1k0_PTrttNIYlCS0B=-m<yUK=(OoYM{35GHz@r1*sx?_T#oJ<QT-%`T@+Y_LVegsdzfpA#VS0A}S=z!B?o$h=q>$&b%Vcld8k*=XE!CocM&k6=Jgh<)aY_d9ahLkK~EQ_CX^;cPRBjP==4YzR?GM03%bau6<kks}{0yfw!_yHPwE0_F}E_=b-Uk{!J7gCKYxFw{Bh@OzTw)<B5v8W`8i5bOa=;dXeV^2{&UKnLdSOX{e*8~^0?>jk5bBNwC{Mv;E*F6D-$S>teBddN(vV?y-7bMLmS9y|_`bdI8LrUQu@)-ZZcGS572ozrB9mY_14xS|u6&&%rNL*)~ctl8>2Y%Bs41(+mbf;i$Tb6_s)QsoAuC?-5wJu|Em10&;$cXeT6H!uj3*=|Dx)Bl9?z{}e!UwFF-bk>Sh+c|v=ys4iE3Q%$<?e8Q11L3eldQe2h05PVZ_eKWeKYPm?%RvCnlDfQaTfg;&xJQgiFA0VLXOJIbK6NbwLbSM%L?rh66vNGOrS{rVJ*^Q2<l){Jt?Q-W)yMXIaL2a>6eIndH#E23IX95EO32C{DR^3(_7O>#{^hrk}4)UJPOG%^bQWjnw4E{w<cDp(=+p_PWOO0fh}~qjCwLTBDEFd$bkplEqH$&@rP|H+J!p-+Cr$r9=Zu}d;BZ;y^A|C0=9MDmEiAU0c0^rQ9o<o*%R7GC8l~K51E5yH&}xMaiT6Kjvuv!+Ne2<Fi*$yexGNb@B>r0_AGl<3WwIJCcZsGNr#xALih3EEPWn1mlkmLY0XU8*g~Dt1&hxYQXvF~$!+(L4TbzlhY_{HkN3G1!PO~pC}Ur?QiE?6kV|M={^<j)%C<57r1FoWEaZ|Z3W#z2l^%-fX1mU#gX?yIPgW`(){kcUQip8@1T*8dwQ;ECZI$t(T?S2Kz^P7yEqz!qKqE^w<~_0R8&5X|H6o_|0$Ejm<4oG4Q-PO(CL2dPv@@`Gt8cs+hW`d`5Lfh7`TmdRq7#r@_7l|HG)(|(xUfRdfww%K;ww8Lj=#x<Tp;vMSjPPS|5z&uHy!;ydkXKFwBGlf_lt`^-Ylklx{fOVed<S2cJqYR7uAm%Uz1wZ&pN$H;DEqNdX}JJd;N=NPrO~D^7W`mQ-)aD7a=0p_GhbHI~cQ+e8E|&<%uUgEURa|h@g0P4y)i-52tzgeAu=PEqB}UZ8FaTYAlg1LE~H8!rThKc1ed95t}O)IVfc$=I(|2;sFe?D~Fk-`m0EjV{4F|<mzWNrfbUB)pSPi-3y28=u%!X?zWITfm7WXpJnzKC<zY91VDp(BGUl=`dOoe!j}B+QAIXAl3sED<!r9KT*)=pa@0Yjfe~DJHm&$E%!s0lxG+kP;Dj@G(g>qW`8Q4N<dWX7?>m@aW18-{Bpz1%g6#Jj_87S)9h~?G7$)Uf6#ef+)Y5pNV@+P2?BQ($6=k9=7`**p>-f4l9Mo0)E5kY?IltV}^KIBqbb;r}3DJD=Uh;&afPy@&VGj=NmLO8x09wS75)3kP(Tv2UDcWe4Jpl^vi9E8LHCSsH0AsmW87TbJ<xE&WTlkUV#BE$hn@SAVS<+&lnM^H6BeHb0r%|H}2%V`T$YjYa9qY_!B7q|xPPmv6wYrr{x9bLP67(krDy`#gs(9Q940Qn+&cWr#B#OwcIV{Zb;0kuQ#n$69H2M@W6qTzWx)D(SXrO`+K`AG5!J93&><yeIFMI}H92$8i*03fIzWr~HW-)<v=TAKpodaVw;iNP#lzPgFoX{;yK9jf<Ivt@R!X3ha2J5Cj(p-e(fL{Zz6TXWwM~y_Qw)3%oeNc#b;VE}rJh+Yk2jUHofU7|AXOwWH3;0T40UQ}_5Ij4JRBq>nHj?s)hYs!~)z@*d`ZM^$eo_;3pIH!wo~2x<Um`OHm?h$Al+TcBlf<_yxiqc`gWU;9sDD^mi_h4G+y5zSn(kYh*(94#m-l{k`P-qm5H%K;IO>@F*`bmzrf_0M)NiWX?xlq>Z(CQc{c6H65bHk#L(Xme@ZiZK#)Z-Uc<{&O*cnw1g|IWmi9<0ohU6+-hAF2JQ~-6BOqGFODS+2TL7-x*T~Htr{=Ju#VN*>X`Oz%W@#diVY5?2S@NY=tq}CoIbJ<+AmqZK^urfW)Jx0nA$%oJoK^w+GxbQhr++CxJ_t3BCrltK4_1~M%YU-A={=b(O0oQTMf!>iyH?lLrhjj&DGpiy85`JrRxhgj;1IQ<Q%to94pe|nVJm8Z|?nYF?L_-1j7)P`Z)G54{(*)upKegvpC)!!_fT)aFkN<gS@9?~)p2RjeUnAC8mpQCAw9ju$42GOoh;l{H3~gfcS=6w_yw&VA9CFw49@9v{#E?kfMDYPNvk#0xgpy1#_9W+r{s;)%gd6Q9_YIOw9+bG}0};Sq+r=ex&nPl}+Zh(T3~kpol4Pu9BcEIz9!*Bq(5F1X=tipjtwH9X?(*+IRa_=mZ285JBk%(RJ?}C!=OZ{u|A_<}`s*~8{n6Cba&p5gCCCCDB6LJ-Ln26O<btuDSUJS)u1hpBrIS$|d>RmXhfGe)3xDJ^)YzymoRA~bU-T=HR6t`K7J+j#d>;H2c>pKQV|Ph55Vg$U(<hsi?!Vz<Rt=AWkTpX-{00HmbBjSUfA#f6wx3o^+Uk8s1R49jeKHFn8Acaz-HydpfF<rQ)|f*9Ug*CBxhipeleJYIk&+28H^MlfZmEzkY<RK9no>U2^G8blekMB@V+$YbXpfP9@3SpRbEA|m3*j|WgRXGe#veUs+<!TOt2n;`ppAWiTeT6O9^(dXg0I>S$$?D;t|=>)Ixu0^!6v{`7jg*-R{kl1bFYO-w9H+A=oY{*b&36d^FuWaTSkgT^B-6$XF*Tvs`YcO&FCSv4d`lD*vtg`i^Lzpa+71e%l{t_gb0&!Zbkx2znJ5$HhYLPG0BPjBSNR0`9_U;>tkW1;4lG?+%>S7@)f;bus=h=9+3*T)tBHwz&Hd?_XpvxZ5hv*8GKF{ibG?HL38@LThQ(-o4*O516KpZ%2l2)km``f8UaXKQGVFRNPq19<nsKUDFM;!DQ~z%2sN`cd;6JXGVvb2r?9X^{|g0g-1K^XFz9Ba7sAG@ri=*!R+54jT5TBlwMbxSp8$2ymlq<%`sOEabb7(@eKL9RSxt}ppm?VL@SdND6Q<0``NsF6szgdFSAd&9ZQ$VTru78KY3hsx3^bC&s=svaMI!~1H1Q2f6L};w!U(cQ*_FwaSzjr5I;?9IX#H}U54p5~MP*;Fm%z69wF+M64>zX6^w|aR+L>HT4*ThDyJS?21Foq~WpTx@;Ne6}zS@R(`Cnh84e177UGXXRGXLez{VmlA9N5;wDENi$-Qld11M2C9jR_y5@-o`H)n7QpQAK@D5C7Oh(H(zZzw+FHvu28WHWz3V17iZ%yla>zjh|~FUvtp8#9YBgd%*qZVgw#Lz2oz}>wMuQAT|X6;v$eU7$esDCH87#cwiZ~EHxL4Y<$GeUM8Blw3`wW@8Rw6&QsykDnMKx6$5;luH@gh0$lRJ6=QKK48z6UXRJ1%4Th9SDKO<|*Ts146_oU11u^W?XYQmd0LceqKsDd(*lEdzHRNFlxDO_3Qv#%27i3U2m09hq5&$hL73~h=|D;qNlmR_MYilRr22+@7ukVd*t_51>yP;$R4}x|vI`cB~goj`o7LW1mDV)TVf4rDn#g~crSwf|Io@+pkW0qG=RxU3L(eh~uG&s7HV?Yr}dYRqY1w4#q3MALU@w8@Dlc?H0GH@R==o!d@Vu!>JNrRwY+yLE6C%t!3xXR8jhcn_s`#nD)8alH}wg^txXsjn_6T&2sBKHB<)`)LT(%QCu7f+3|#Z4eQtX(oK5+7oX0mUW=>5?2bxe4lu1Pd}uHc%heCLSNLPk{akV+aYX@tk)ogLD-tP)PLm>&JRG?W-{2uHFOnn=Za7DkEL3=|V%ip+9=zK^EIN|AZgd7g3F9gd+~DR8aO6p(t6TjAc0V{bFty{^QvR-oR2HkKy4TjZ=hFX8<QHR8$(Zn{Or`8fRviUq_~^MSEr8Un`jx16Zsd(m@zWFq=x3rzShYS)R$!Hc+>yZ`wqzFucKcChY%U+MBvWQT5<4I%>&Ed}nYfZl~(E#B-sHPy>(-D+6we2GCp#1fG6SNGR&IvwO9P?}DFa&|Bpq-j0ygC9e#zs|)G3mJ*MUu`rxb?#!lvA7*+G`RbxH`a<fUzZL0U&e#I40V;e|+`u#O@JSt7<?HYsl{4kEvW>!uxrwNEt9a(1vVJ<YeiDaN$)n#AoQ8Q|I-iZ+OlTj4!1ckV{U+FMr=Od2)5DMUii1y0db|nd^V~2IB5STo<Rt^m!Dr3wL*u8zJ3A+dLKsb{xqcV3Nz)|iUO07o7cl&2Q0J;d-L3Q~9}B{-b(rWm!ONlK@36&NlZ5T)s$ZAwn5ff^bu<KXS_{p3FiP@`8YwYPl6hkOV&}CgN{&4GSl}h1n<~o46O&#Z5}S<v@i6<A4<0A_BBtz5bXj%tq36Rk{%GksyMIxKPvfiJZ%BV<hU}FQ|HjU)Fa6q#D)<2cQhT^uphie8JEFlD%cs?JQ@2+Lu!;kWzXJ2tqPkFv_A(dW3;2r&8Dvwsv6s>5&M;uKGI(lU3|Fe^s$JN)xknZ`bDo(DmjpFTJpB&?NR(v9u;ya>ZSMGRS_Wm59aRUu8%h)kmdrkO17cn4JlDQyWdX<4n6ney>tW_bc#KcWhO?iN>W+9hbQliO_eEvqzGflk79Y_j*NzZxx%3=&Lueh%alcUBwv&S36LEf~^(IDj$+JuY{~gf#BpjKf{8Nv6kg@(m?GrBSr>YbF%iaFQA*1*lyU<z%h<q1jH@l<JV&+Z8sXamH;Xyp{7?3k%1m1G<=!z4?XZSpQ?V0sPWtf`bN6~60f~YI92$AcMss#`%#YLBXpSdmk@4KgahxM5aSB!0R0gZ`B6}<KUErRrRBs;Zlo>&eKd-CuW_3VZ0YJ9obE*S$2rS1omWZ+0jAG6tlAUgMn>p}2`KpxK>Zv+;e>YAQpgyL|*1Il8b#SYuKVTD}$PUTycW^r(}bs)Cw0|644wcD<p*s^cpn3ctU446Vl2<v+G?h|uewAJgr$OIH^&C2}8J$*D|1w(2@So}k!i(D(fSzcl2!I~vxmxx4F=d(X7SL)ImlOi%mX+7@41_W<fr-Z>h@Xc`>nn^QopGc>A5`4?gm_;8YU`r{W=S0Kf+Sh(dB}m|3!H2)wo`;IB?^<9IxW~YK4ka<DL*Ov{=gal;`uu8Z7-IC)t4{&h4L>=duimbrAv?ma*u16>g8_Fa?56z2)<pIPX<wj4?$g9M0c3OrL4vO`l{S302>W4|><GT%WG$x|iBo~cimpvH8VkQ50Xp$W$wjXs$zz=_#{}ZbeoNq*lpa^sD81Wg#Ckjcj^?^$--4FpY?L3CHBv|Y@Ynx0o!(92l3#pecO9(H&uSQ0Xur^t^?U7N5zkTggg`4)>nC(%{iTqBd_~{R;`O0{viPtVky#+D9d~E4*Ixzz>UHZfUG4OKwmpi9qk(u&di=n6&f685cT|@XF*Habx;83#rAEe5qI&wL9W;KgLCaTT0^k`VIi$f`lxhhdwP8?~=rkO*USzuRCn-s(r<;RSDLHsp&Ym)3G9`cRjmPq)eScmtq#erzKg+92U^?WCKQj^3&k(DY=DB#I@LI5G^Iuo5r;}4gYBv3fjZ~ENpxi!%1Ajfa0RiRMdg5!VhDCibA-=hXy_yQf;#V>?Vea|P>)VbKnAig^h*ie9MA8$IIYb<j*7tePF7MARPbL!u;C;h_@i_C+tmDdY(%N!kI&F^JY`V5K#!|<e5oFzy3daHMSL#_40mh&`d&a8Ya+k^n(Hgs*61u__uIild0DI&FX#ud%_8pOkEYIX37dPjY%cn58vc~*Oh^8o#os%5z;S03tPgn@_34yc((#qm)1M5Vd4;~(H@VgiY<LFs>Gl454*i#=QsEg67w51v1_IJ0iahSPsPbD$cRu15L#i@k5ORHyjFrRve|5<~zjY@(_`r1meU?2<sFb0Ro-zfoX%k`58!wv5gOPc|1R7V!B!Q%gHo5cOKFoRCW^X{d=hTURR;J)KM;dvUZMA4x$MxQe%#R1Id>E-rhLdOsf<Qbr>v>%Ej2Q-nz2?<lN)tKZflEslH;x*g>ODLskM{Y(1SijN%uVFn^1cTzU)yrt;>$6JG-(-mD@u6K*2zf$a)H@f@36rbaW7i@C0GTkv(`YRz-p4HsH?E;lEw~7VS#kpn54_y@$*>zy?_d>L!*cX}>j}6>-*+dmA-m+N1oxq^$IZR%9q+4KkgV<L(E?hjH`wR<eEU)XG^W1y-Wo^g!Zn$!s&`^WbwvWC^rfB#W|WQ<-IG2}M$;0Y8eUS`AlUTBZMs0vQ&9npVBbegzYeOkuR-<zs8_3zS#rZbXmoj6m*I8%Fz<wmq<FQa&5&z)%d5`n`2{9=OMr_d2y+39+cScu+yA^lzFhr6B=1Z3OnL3(Z)mv#|3#|Qlp9D%&hFI4!Y6WGy8H-e1d+v{)Z%fKwP3=sLKz*nrV{k|4h-E|<qVDIif<fC$+P4;$g9WgI`FTS|DGi|pKdM{kea5BI43;7Gz{&Wycjzes4Pnp_glg=k%JHwNKcw;J^`=_J^?%?Vz{f{3v}?QJ|rb5SU|=&m2^wLzEinuR83J%NB3dBxUJ-T*iuU`y1yH17_FMPtb`mZ7c!^2em5)BB_C!?1iAK$5172NC0j82ubYZ9!~<|Wb*B#rjbYV8sVERX)<fQnhO7@*eID^St!)CmXL4@5Rs7!mNDhomK!0>(SR$@K^!^9pHawY<YYHqFM}hOR(37o~rcI0skDe9&R&zh_xDQomQ$+UmEqAA*ymnuYL-o&27*S-=5mtk{>-~<jFr)Kd6T<)vU_uoHCJt|nfEa2}J@S3&g&2f`tLdzyaw%*|<XpH5mD?~64$Blao=mn*U~kVGK43H8-|^5{d=Ur-7p~Q%73>)C#V4X0H(1)t=>0XXm*VGoYTp6z>kxwcrteEl*cJ>F$Og2s-#J*9pHq-7J9{Lg`3Dz4pXoq1KMDJxm-pv|9t7yRWp}ptzYI-k*A82?Z2)Ufs@lv436Ed(gg#(={y!LR3vH$qu`D=JIAue?{kJBd81!&;9-Cs6P*vrco3d1HipbkmUC&@!*hK>kdg5WT7R=+1!1X!PzYQbd3=bJ6oVLXjECti}7U|VNAQQgyQPlWbFnkAV%VRkukTd&CG72t&!VuVzkqoYY3UzNn-TL}h@K^sSKVxA-jsA8wVM_p9RX6_#k6OWD2RIveGD};joNAQnxslReIu*)fc~h_>=vL;RI~CW5$nT&n+_dI;|L3y1bRY_9-8b=@#gUzGFQVQD+Lvze7`rhJ+~+Sgc`u*q&sjvy%DD>G1>kDXKG@8ZJ{OP?){-@w=Tc`t?oovmUU}*6!VZZo<kII*=}f$H{QIA774eW&m#aZ01<LDb2#D#exlKZ5XmVWjnL!70`uubhz_3%5xRJKhT5KL=oj6!LabVkLux%@~{sTG=JxqbNB_Pq(5~u}Ym!u~6`Oyk?Yy$2tb}Gi=ui)wSf`90&*l%zEaapbDFwRu(4pJzS*;?697ihtp5e=6T3*Kv>S(YYTl7xsuOxaRKhRVb5n8ZXduDE&vQEBx+4-`DXP;{|%{53EDQTZ=r6nwh}>!-QA61&G0QpGBuX&5)sLI9voGr4z%9gePr6vgf~XX>Pq6z-~7y=LF5*anl>039ga7gjceun3)4XH>W;$2ZbO)NtsRGF;$TMxlZj#Phw0X&^1kBUg@r8}G1b&sf2fqrA%1*Qa7#=fRWRZg~gd(ySxyaWaWM!xt~2qT(N+v;B~iD+X|}1fkKAnhM8#o#i;<C_j3-7xI0-S*n}%U2pj5IA}m-1LCe$Lpos<3zb{m^?pthpvtev>#BLhMxgrk)?jThXqa5lq<b&6)1f+ax}>QR6Y*f?`1@yUH?7-I|9t0OfXq{$46w<9RZrq~j4Uh22^@|Zt=tTYiLBnV6^D=LVX!eyD%co#1<2Sbz&3UwqdpMPF}Fwq5h!Ah^<qNBqh}}T5x9hxz4ULL?p@MQfM``ZqD47EHVY2*TeZ`?k;rwmyKoTnyL+qM)yjHo@K+yPQYbuAYh4qO&nSAy#0?_;OYSty3ZrBqrf$qh0f1u34IEPhsxpx`Lf}fKxDA+sFbEO^G(jMc1QB!r(257hOpXy|&>wh$r&bh3cK%uFW!HYMZ!=+h0%Ui0?~MHJB-Hd50T^S99{F%d1C#@D15|~1vNN~)(TmHStd0O245k~Hs9fxwbS=Nuj#G+s%6H$e%l(L4RW1ydw`OG{-6rBNoYOkmeENGM9lPaOHY^s&pM^qRGX8{j^SS!sg)Tf`OZV<{*zyT{Wu%KCmvk@A-DbFa$eW_liRh69>uf*ei*KiU%Lv^!oZjO{8l$xGy@knz5knZ?@<^jwJ}WCi*xk9cEG#N+N>zc9CAuM^Yeo88MWPO}T_GA{zoykm^-0w@vxrYc9&Jnac6OvlB>8VTV4a)tx+<pL+WJP$0Lw}-hFz18b}>kSluEUh?y@0MT)~+(<O{$0BEMTlY5m|k1p{Ehv9om6gV5h}=&HMe)5Qm^`m`go^2vwxLD!Ks;&<;(v-X1hJ)|m%34V?_(<S((qpaJ~chm=|o-QrCgwvx1BaRFuvqEEU49&&4N~ltqc+Wt!u{IlNS}c;wa2cV9;+n4sZIX_6vth90mncwbV-}uJCX!D0&q@3s^dwK0$XDU~+Fu=O3|-EalOd(l{)8Q*^QMwy_?q8xPYhFsEHsy#oB2ggv}`aXMJZ#;c!j)1sd}nKQ(<tF#(A*FJQ#e$Y;>rzuD<wfs7v`Evoqk(T`zjpMbunSPem%|5}wBAemMiyEv<gL;ATCfQ*}Dkwf$!K2H7yzR%PDNRli;6+kFWG$u_FLZs%JlYpKtl(&vlbmA+}?^hu+8Z8`l#Szm<~Qrk7YTRPvrQYpViS>>eg*$1Jl&_fe+IpN!{UT4LW5l(;5ex&ocly$N(daVxQl#fD0lL<@KlCsMZL5($`d+%iOkxayuy?4z6(X~*o+gq|s9EAH3iRkOHC`wBiE$q%WZv=#d?xV*%AEaIf2L&}LV=B5bmt|3qrMr~_N8=!DSZHHIx*O4Fyo~z&tiuD8Ndl&g)HTXVJ*_Xo3A^K79*m!~HdDGDcfbVQvKXN5M*{!=fdHE3o6r-HD>ip*%R5>&y2a6|)CJ*xZc#leO|P0^Y89`JiWVyt1zG_-Nt8?29a&#E<>kpbtPTvz!yb=EiXM-gaC*3+`@i<=w;C1y@?28-cs-r?{{5<7u(F^L|3Q{kMuVF2nl;XNGXWn?b8mulc?o?rh4<7^r}yLWP>2r;8j#{k)eF%6qy?6P(U4FA3dqn<E-(QJgCZrE5?H|JK?MxJK!QxuG>I>*oioa4r*vAUeQ`!B<9lwOeCz16_IgAf*TDwkqz|k0fBPo<>hUeQN}try8s*o2sM%aJob|zJ?Su~N`-OnfC^&E+fe?Yy_g2aZWwlXS|5&B9H9nW`pR6{{`rO){Aj~>xy-XxM$y|+0=57+kb}=|NizMdFhQ$;U)RgcgIu9P)NdkQ&{bd=U0Qu$VawvK*ypd1>W?*Q(37VlVM)b2MEZsl_f=au((yq%EvjvKuo4Igjo!iOiY&XQoII3K#kEZA-5+yo%Ywm=ysi%mQa5Wku0)j2N69PF-XQI=w@Bo7Z9ye4`!TcZhG&B5wLNfybbuK=iP8Oj*5k9*pI-P7n;d(Z$aAAQyoAy{P$fNMNuDgT}sNzZ)kQ;HP^Zsv@e7Lb!*N5Mm_Q@9|U!RT&T9w6OnLTOm2k93C!H*zic!aMoSOd#SyOzfiVXO`n0mMU9*ZN?p%KBs~Ood$_ON2F0@4Vq&u8J>E!-e0iW>{@5jL;vUJ;J=7j(_n#mt*J#@TvYMKA8LYMDRrSY$FB1P!i~&xl*ZkFqNknK$yBBfKb(Q$j0TNKnnd)Xph2;KpzYM05E9=(5ElRQi<4&1Kl@o4Lu(T9FONx9Ed&ZVpD#5v+b*5>%yX~!VSVHtHwgnO&z)15WLzIL8XDN2NW|Gl3`F_b{91l_INz(c{GYHUszcDby3%KmRq+2yY9JTaWsymNm=KcDNfXx@OIqS5C|?s7V667RIH0=8Wpkluues}EMuo5G3Wg^&De!)K2*o*$get-b+Lwp^sbhgpT?8WX^@9|IUq%-7%;Fl7%<q7t_TX^V&D-@=kF3E%v^WF&ovqdAX7mo$#ErjdNtM{wBu^;k?vT19Y?4S2?VORx&l<Okt`L)SYuaX8y8kxjoASQuEk+-;6u79rmPKXqhig9j)*ESW(N;sRP}8{bXXkM=fZTfGS^{{ghWI{#Sl~lakp*b>Ruh##SjbhaTSP5T!^YIDch)Ul^Q9uGCH+VzN+!~(qQ?btvc^|7}OP4gFeksaVjjPuB$kqC!vIb3yM%sK`3~RFBeCPLtSjCn-(hL-|w%4f{swo5DKKX9BHd6&D6|P-W;25g#-)wfnlK`qS1x2*4_xm{df)vB(L&u*!*083sJ^@iAUP?zMEa#bIFh>bZoBTBRs23P1sbt-YO1`OIfcU1tGXB(&5j^RCR$9?>=$4bcjNK`ecRE$?0#SdxU0PP>?WCmaI_Jq7=pQLMW!Hdy!G;?n+sZK=Qz#89eZy6*Nd9n78L`c{|>Q_X6v04{aDGqo>K^y67nlLBkN0bzi<579ZDL`j9l(`uk|&8l$C{;Lri?M-;MsqkAK8+kzvl6TWoTPD$Uan{ylhiDJMena@$nt99y+D>96<U#u3Gl*Vp<k75BK(0w6O6xML*SHw%MATi>uuY^3cUkZ{b<w@N1tc>!ZgP$&<1vC_xG+g84EtK(f#44Jz{)8~X86^fh;3tZd_CD?DJsH7a{bgAu;VjD(ti&?a8HV9JOcPh1i1uudj;`!__#sSDIQF@BF9oV3J{}NtFU1~rL4${f1{4z>*Fl4aP-8F?nESz)*P0{ghCZ4-HjFVCs)75!eMA=47!%zi!6bo00tnpX)1IDOe>@x27Y%gp;Wtl_CbY#Fxmd!)oBQ!Fx^QB`xYHw=4tcbO<FKJIz?&fP9G9ZHv(DJFO&S3cPZ=Bwj5IYnjCT29G;Qn1ukdIHzrM?;L+IT0oKDV1vGc8qwn9o@Ryiw#m<0o@v0wUg@1jR6enWb(oL=T*wP+fwNPXe0l+#;JCHE>VwUgTyIphsU{EO6ri0>!N#)C@Tg7YvX{eK5Dj6$D#W_$YB#DW7_HVg53b^3*KA8fL1Y~;II<NJp;`oE5|(^}7Ism6lxVE@l3-LFu6ullR>c{s$*lQxSUv@Yw@_YbWDA7TG{y5n2}d;D|#{ZGH0)x~W_24}6M;hYp7_4e8iqPMrS|7esO_0^|xvq><kyXcvwA%2w(;~TnyN2gvLtZ<{Tz|c6z>EJtX&|O%kx2-3tGI6zrl!;uRls*NC!Y@o7LXQ#BC?|aT3_s_@+Jy<FPUOwdSfEG>j1o$PNQsX=e5%kO7aAlEI%?-Z-O8pTkbvO(;UAq2btxtk?&SvfqONqWlbAW<UPSV^ln2$IVFM5V*4f9z%`ghXFzhN=bU47lI$6Xo8RW5OH*`I&%QQ0Ss+fwHVu0XrH74gKG#VC_q0h!*dAu8SHHMOgWwe?)%lc#+Rx|YG`m&8@hu9SS6u-7ndW0|JyO<pClx=j>oWXu|M;st9cYl=5QkRXVO=7rNT_L1cTG!H3)>qxS?#SDLv#})Fz0Tp?)XkR4gi(gYMgzh^!@`2wR;M|i4nyZk9Z6#Gm1#WKZX{X~Hp%A`aTDAY;*U^kuor=D+49)066gEL@tX}xXZymP<nU`>CMmt|7rQISy*9sAb=CBQNM?J<+~3?GpL78*0U^3Bi#Viby$Zf4i)Dq_ubxLlyb3Flh-e8=#3v&2(XyGQ&eq(}!ncV7Rt}Ddjru@1&h?PX<08E4a;e-~+2FjE?7J>F`bWDmS4YOe9WN<bk@Y65nJCKJL0?+_G{0Zgqr2wAuhzTuH@*7RDzs3vJhwVlmk>rOS(thXp=;?k?<Yo2^q>5gdqis&9MKmS9~$W5YOuv+{IRr(x-zX*SBE8|J%x47NT%5{IX6ip$(>m8FjzXrTnvXAs}9S?U?{B^ngtOM&m*LRh#nT4UxS}fD)5B$pFjSKC$y?c#lM_{Z};_ZlIT%}(8?)&`b(I;=U^CoK87cu|NUr`&N9|WMkwJ`aj~O~98RoM<nwpxRnFUKjmmpK;h#`a{>gf8<t>({u{xCYVOPm+yMC3?Qg4p^;`R2cAsY7Q$J5)kv%N@{v@aLym)H<4j_NNtb41$Xr(H-6=PQ;Hlh7@e@IvReR#V~c$1p{NzTl7kq|R24^<g-Z$z&u61zoEhq180)U0!9~h&$)ObK%xl-U~*ti(X&O<yfR>Vv035QYJGk&bgRHTBLu;{2~mi8P|9@ni8Mn72YvIFO$A77bYyJPg<~~VEmg!3?7DezE6W-f+I3;LmV6%Uw?Gz(Q?|`(2(GvC6s<>XfSC82_7D3(12vYobXW@?VOOx7mD!F2%n7c>vT(D=2hzw&RHXcwn{49ZKeIw{(M)EU_k>IXMA%~f9Td9l=Us0l|HX;UCuh+)*1aPgw?|NQ@)3@LTTaC7o|rDzuNy;skBehYNJ=DaK?Yt(nu}+4Z|AaelW#$(UNoccMiN!8OgoUmf14q+zg5dmtBp^T=cFcuy?2wn5i)u0002c0;50x92^n}1oCh|7K(yA&a@vif{D?JPX*LSDHIjLF$iTO;s_&(I3NH7gTVj*RiC=jq(?FS2V|foTvh2u4KE=2&Z6gxA1XeSB9IDFrc+I+bzSd)G}bmBJf-5p4@9VI&bcZ2Zug<h;G7#jg`;y_X?U@Uu-2iqFF1F81I3|pXbCRofaK4}JPP3k9kW^mhPG07LAyXj-DM%7`8%B6Eq&jIp}9q~#LxOYXhTtqjtx>vw0Dth+P3uI1zsS~I}YriSP&+LUt;{>{3Qk$H0~T(GykoN!U3sITd7qeo9x~|y>bjcyba0)c>&IK39(WUqDErxM^-x5&EE0?i~+=(esF8q8ad|`Lo`eaOC9QIZKOlcNGSA^EIgs)t}S$y8bjty5{vgAG}VT1NmDuhF2*Sb)-3;#%{CBL-&EHTyxf*MLBd3lIQTaA4PJeK_pU1iNMG&XkZQNv>B5r=8cDv8`ye8o9mgOdCq+?I|H3^@>O2@4Y-y_ZLevNYz7(mW$ab4vP<@KA$9PTG$A;ORVJ#@VqDf#XL3;{x>0lYCIO}=Q<#1RKWqT8*T8^2DE3uR{Ol&R1Ye!9!S-36MDWap!wxM6O^&~fvCj4K?jEW3DDx9_xHL3;irEdaE-@;xGGiMXHhQR1RzI!w6wu^HI6(OZ1G*C}S&AgBZv{{6|4523YW&(OL-=0c<nxq*d@#v2u$k5ya&xG6#i7$wgM$-U<W8Tj=@@EwZ71vQWa=Fee<irs^S7ZS4tc#o>v7O!wx4(cY{%|NX66y{3ybS<LNG>+xz1WhKr=KXnrQznMDBBNPgkOJlO!CK^1OdLmT~ZNAG%}>2+b<&Ll-4sMbr2g0;GO=Lqn}v+2jn2|6DHeQ4}!wJ2adMMF0^P=$!-~wQ{gQsxF#AO3*sJaW+BL*zDbTVpCwU98Ark}2Go2E^Dk<avzl7eoY3@a3iMeDfYACGLOZ@01Vho)ad%37m%Izz8fm`TEN4PJSv9K0##I(SAY3fCQt);oM)LGc8ga;K%RB9Cucac)Eypo&G1#>7SU0Z2ekW;>*`Lu;LqTPPI+EjJ^CIe;E3DmJ@VaL2yszRASk*^)bOX)NL4~fjmk--hx&S~vEXiV&{mNH0{@%=KmhSboeHt`<h&%(}i0M+b*56{9H(a$dl+awgE^o%zkLu%&ojW@e=+y&|icK4~Kf%QRdKlJrR;cAaDebfHCQAukJmHhz{G=8P$IhmjsJUL)peG0*c)|NyU<(Fjo`cPTPDrvX{|pRTQOa+zAc73F)u6ZsNsOsMJoj-@6u?DtDJ%xOj83^o?&4J>9CY)F3c$}D_aF9h@u0g9(HkICrLJyemj)8gm~+a`-a{Q7T%4jPA`v&L5zJ7p6?uYwGvnwA=%e||>r(1MPhC|30ZH86gUjNZt+}PnxJIUYbLK~)M&T<Kf%3%@SDf(LOR=SwjMgF~8?s^|E8O$Lqoi8w$<R?BBqdJs)``lnu_v0T@R|*o<)Y{k0JiOLWK)NaZaCjRkK;!Llq^H{)!8@JD`>R_R-uW^JrHOI%w-K(RR?mj69Ee8-T7fkMpJcC%24$sw4UNjJ(6Xd9R}hJe;{7c6|<2VG2uy=E9#LwFF;seI{-|1ziW~ikSO$PYKMWFOu<&cJgx=RCAGjtH91h?kP-oa%))vTxCsPVCv>?0+P>+smS@W|icd$-Q@8@HvzV=&D2d4FON`-`F=BbAkOkV{0hvf7!S#?=;aIAxkycQiGi%IP7uT-7wp8a1<R_A#^%uM~qQowzmCm-vI&9_8+$e(F{QxoaKU6UHj$~&d*MF4zALrBQotzJ4m>uoBC^0%SIKz?fkHWgBM+;5?dwsBd7*b`+D-Df^=*usiji<jdOS=LYWVF5zp2QV!0f@OUG<q);IuXsCKloX&8=oddE}cOzWua;b8=fLoqJfCOVo#F`Q3V)9w84gI+a}(_UzG|?M~#a)3CE_cyHPPuzjW!g-`YE9|GJTMP&>~Y4R`H=f}0#f46KmwhCC3m<6_am>$%&G$KGWgYrUX&4>=ac297YF$$B0{s|YHbOSwS4qV@i4c=-~FHw|KPgVP9PzSlXId!GDP&>+~7X)~^92_HrnLL7h2{HLnzShG7Ew75x8hd?;F&?DJy(v1KzXrb?O3^*A~h&PPksK;1S3*&8L03$>$J)V6Bblx`VRHkcZaVvxxyR+z!C|U<t3wfO?kNp$TQ4*C6G`8auk3LAI)av8W8@k5BE<7q*?J9lhs==;fi@7U~!_Xee98euY9Ui+fil$3mv3*DC2D#o*v@@!s{c3q2-_AFG00o2;c7$kJ;7JFZB}uyagT8;Cn#XO78w_6+)^8^rNYr4sjh3VSs>A`f2-tLk@}ivfKK#t(Ve$Q<2Y`n9#QtA*s%ZZ9)?)M<xzcA-&fZWKQ0knVW2L~M1;_5BvtEqA-^TXV3ywKyHBiQgH4H}qVT7V!!D8foxaJ9kXmUAaGq(_4?YEBB0vwdgKv%nfJMXq)3uiy1`Fkt7vjR=}Y6j>Tc?c$BcCKD`m^%S6o;at)IB9?H52}(FIw-)Tb5hO>X3+HFAnYjE4=oem&0vfJfS+0faz}I$(Oo%FQKI>%Gb^(9rHxhfYK8{UV$H%SBQFtd5;F*S#4YQWWk|H^VlWAfgt?EO_o^COC8+!I<*D0R6SxFM8{@1><Ifccfz^Q~Xgc^{ZHXxcMPOzP^n~mXqFEy-o$Y*9E8x@pK1w%rLtO@>*ODcg(u)nSnTApQRDFbBY)%nxp_pD2we+fK82dS`XzqsoY{2%j9RYBCAJHwg>Z)zD<<PAe5>0jf5xh@%S{tK&iY}7JW{^X<VML&K9Dw4`_xTlfJ@<^sAubSfdH5gKYKI@G6({}=h-Tf|GnB|aiV3Jabhs7bBc<Ybx?T<I++IEX=Q%V*IFeS^IT?Kv&{99W>~plJvaZD28FVRFFF4jWEee4*fRXdDJl=0oPmL|+SYr+lAsNABbHv9<|Bf~As)I<2HLllf$CAVbN9}<YmGYaU`6Xbde$n#U>1!nMo5@`#S4>TCxRlZ#GaT&%;}2CiZjTzi#eMw0o=}>fw&_v=Ov5H#$pJ8+%C6u~3|$9(WuLaG?&q(FT%6A4S`>uv0?{#5k)<!gYk=4djpis>K#t03W7x>OoJ$>^@d?yB#$&yUR@4Jpj|F}*JlC|ofa`G=@^+~*fHaK)MpTFt;r%Vb(J7bf@)+7-Ee-befp(PC!(5i?n2>s8>ETT=&Dadbsm4@207ynu_gC`}c;C5HA{if>qd8~!0jc1H#orouCN3;^H*$pv*+6l>OFIVxqd8Mj@Ej$OK7f_sf+e;VDj;gLOE4n$uDxXj&Jb=qACGm;$2cbaRPNpv1^ZAHQrM~vWq<_ETKZnb!<!%+Vm#^r!QJb5epi!2^mLEnU$~SA*1@|6T*@3jacE0`z$A6C6#uCf8&bYHc!lq;+p(X^=J||~{++Tu5KcA!2yo;hIHA2^sULd;zR}V#J`qu0SI7u3At$#a2Exse00Q|+=m~mgA_J1*aDt4IaqIzDUkO7ws#Z~TqB!GB=q^TvKRWMPA83TV1X)5^mjwkyhx!v@t)Fa2J;kW8ke8Kt9J>Jt`k{vGpJg{n_>;?k6M?O?);T9Hk0q@8gy|F=;)7)<-rL=O%C;qN_D-03K2jl<!!q1Y_@^5qBhxU>ivvTuB>&9Z=7(077LkaS24FzSJG+GMnDJQ{FWb~FQZ<b_(RN3AQVV#G<!#5KB*Gfl;OB%he`u2m=T>wOo^T~wF&Bg_D#^#MDCa17$Wn$L*pCchB|Z-Kh-@xpT+qX!Os^r`udh0lq>#*42p8IBc2P!Fw<MX_ohZH_r;Ra@*~k=^(I~Z}96@p?SnZeqF%s$i0hEk2)7y)1B_%?TI~(V358FmKSm^7K69qtC93KvRHM6IQWz0ZcL0B#AP^tD3a@BJqi54fjg3L#h-+4c<`0KI&i00?C)*j5k-RoG2D$tBh9V==28LRkcO~L#aILUV_g;6~gb005TyP)Jb>2f19AH?YqU_5jRpfl43bb2C3Vq<0fmhzF%Xv$=?dM<|<Fi2WYGFGpOlw0k9C$@zn+x|HMi3zd-VcIK(O`X~Xvtxv9fk2N=K*>PbxE8kS%p=Fq_86|?S(WtL0suesbthzOF=WLjGeZGzUFLn4Q&UXma|K6Ev^Qqr0lX)R>-ekN`t2_GbE@}2fBOIULSN>~hu+F`Vv$hcuZO_hRpA`GI9%oymwDYnG#LUPC?TA~9JwJFa~uQu?{&K}iGsoJVWP+(7UFXc_<|4e35l*>&+gaawlk#-CZl@+5Dp*1K3K#emFT96OLmx})wvec*(-^1qed`)74)NleKuT}+WU!XjiYDs!oM7yG$~ZlcTcxaurf4tz)9qs@$l(MdjG{~BKlOqmapcLcF|@-SdVf&fB^A=JRpuIV=wK~M?z*wJak!eS8o-}iDe_wG7veZ8K86_k5=WWS%@6mECZ6f$7eAtjXM0*sI%b}Azr!E#|^w74#Xb&X3gN%sgjl+Jq90<lAU|UBstgPY*~P4OCN4MyNpOtX)B%B!joyw8hU0q){Q6)FFctcZLW+TSrwNSklF}?#iXwGR45vg8`u9=Jig1?Pg6d*kAH*X*Q+hA2+mCnLO1+TvYl89D`I^C?^DBLF*C7#nS+DXPe2aj7*!T8McK_U*FbKiH8CG6n1-0~cn?t3b752u$IzvG`B*VDhQbe!A#`r;v7VZP+wGHL();ybUERR|P=9;0BL5+e@kJUiB%E6!N4)h;t?*19LX^$Cd(Y|u8hTgO7y}aFJKdyD{iGa#M#$nZ6lRu2|Cx$UK&!Tphj^R&xEF>;Z2Uj+&jtvbB%>;0<?D|{c$HuUb7Vv@qZ5`lfaoGlUZ;%QsuM(IDtdhMbuuIMujv`FfUqDG+LQVqFye*82A%^<O0Huusk()1)=vt`jBi;FI}?19d(F1w_xBB?9E@!b1dmyVd$#+_E7xvEX2*v0Zh_2oH&ps_6N#upA~?wzwo2EljD6B<%BhXliIqFS$@1a2eBjgpbVmsx+J3pliC;1~*YfAU-w<sR9-YI6eSDcVwqyeRGsGw`#cXWhOZ+Ry*^hm+GxSA~+=2xTFeXS(5`$eD(u9X{9D42;!z)L_FdAa;#7fjT21Hgu{FuJI68AA`%Ru>#k3UpGl#oAYVNmpsj=2t${)Go3F-vLw6_rgc<wQr}Ukz<iB9c5J3?k!dY0hp3Yp4Za9F1c^pBjm{jrw^9Dx<8znZ9#0oGfw?#Y@I|F@zoWfpaB&M%Z{<NQFA^j@V|`xfbb>%IHQt!MQ~MJ_$J{RjFakYarVxeVIzL_k%;8#}<mKnTul#_c}8lkx6LWOkZ27`c!_T=lXY(a(ULm@zUY8;;ZW?{IcZG!eu9`jZ}b#c$Yx>hu8quWfXQQ@fGkjHs89u<v@o(ST=0g$N5Th_%Zc2M)alNKjb<GoE&m;+_|8`!xygF80CQrTNmk=LZHAAtdJro>(Iz;o<7@wPTQM{@l2fwcBb@Jrm?1Re2``(xMJu+LLOf|6v_Futlq_7E!y)_w;=X6^Mto}*xQ0@a4>w{w&70}+Q6S~{$K2N0T5}jQOI!Q<904m;-K&==WmOhQyDbqBJk^?Yn8(hi_f2+Pd9GRN9x6lWf)}ih)2dG*cWZRmr~1ABs!^iI?%76e>0ic30hL?a2Ogos?7`y>9vr;Y4}o<>^O7c;4c$Op%UR#8HS02nT${zzZ_4G_Z!R6(b$ztd){mCH4nC=OGzb_=LBmG9?MP;CJ3`IqnYyr>FaCB!N-W}bUiV(*~kYmxNP6_-*vQ7HM^%25QSq_i|g7)Fdc5bI?SP2u3O76`!3aoHb_(s&__)(8RSFh4K=vqK9xj=uoy)1p<>W74dQ?5R9JFq9->6mrxZf0tG{WmR-i?LE{X@IN@6cH_QfJ#TK;fNKq{zegN*CFLV=eKIYH?a>HaVSwC&xwss^H?Ymf&&NJL29*`+zyP3B^vvpXGob|W4%&?E3l&&87f*us6RB<ht=5n~QE)Bg9&W;Lr;FvXK6a%d6?z|sQ+W64f=bm_}sf`!g7Q_v*wKVCT<vPJ+&D|m8YWOJc8QN<Uj!~bszEbM%N-<gD}X$4oFH0Z-(J_5@22)O(dBA1x-U}`jP<~90X;cb_N=js|Gxf9H(zYU7o))a48g3h-J47P8n&QWZckw#pw9a9vFw=LoGA3vGm*KSM{?4%-;(fI<on&NF@k4H=pLkr@~$9`WyV5IAyf%CrTfeGqygvL}w<HasPCy(`XgvuwLpfaz3oz2ptco%65H#EPU_WlHXR(^&v#E_Z1B{8>Fg_GhkMWZzinnPllDM<QhOCsTCj<6R$HnUSolW=~L<%3gWj0XF+U7>)W3JS5Jcc(#HBEDHBw%dh-dQnwuWTerUk+~hY#VQQpnQ9W1e4F-i?emX5{pSsDbK<(*-nrjwMyo09U^ql;mNNlHW<*pB$J3ftIc1egpD9DHlinSAnd|dKYfy|z9%4_y&K}VpY*xbGn?hQZ@p4JLQQVDivNRfndqk@oF?zT_d^IVdBfQMD+FZlsq<a=voIAgNbCt?L%K4x*jpSN@oB^-$@7*j<e+j7TO5zu%m_F-H=VxJb+w(4T3Pz77U;jxy+7#@2(y|b1##+&lA>JYz4#cKzs^s0E&pRyAq-1&J<uqyF;&@2CGRkSI+EvR(Q6Q1y=Q(aIgaC1%e9KoP{4HW#P4E&pyn&=pBq?k#AckSE%<qSi8jKDUz)0Hj6!M8Esi**;<b+z9(>%i^z#eYBlmuIU{25^}o1^zMNyr`6m_;z6-ps-db_^`x>men-HmB?vd)@9W%t#1ZZB|eOJ`cK92BLd8AS-t1lgjKPr4t!rby5gmc90?cpJ*)MnRWL3fmQaOl{O+LP|<>G5DKsbiyARs=I;vq7m}Q7eG?mJXX7F8{1=FDMw?Y}SR(npU~N$)lR>J^BJ%71iWK@}m%}81)(Ng#|Cly3ZbBN{_EqBk0H#|1=z=uhH$fG*z|qHXYSiGppl7&^j4on1`u;H3g>98>YS3DJ)xJf`n^ffE=j;Lx9w(*B@kn1uohrqxMfsS5fVf2iZcS+5E4Gohg8`2I|7Z_=<JIJYaRw1}YjHw+W8!N3p)Rzm)sC!0?OFIg68|I?pQRjwOXKnoNBli*BC42rUkbrDbbSd3D3U{x|J^g(svWjDw$dZB(hiYgS(eWHw%jP|OtZn)HAwjB)++eYJC7fXozme+`3-|RVIPzz*6e`D5ZFjmRD>Wvc34I<R6rx#XS5mqr=wnAT03?kO5H)TdlerQMw5enV5Qlz@8yRvd8uhfRV!N#IWIbLr?^QDUBjS3gjNO8@qhFdX!s0TFheWDRW>7LOj@UZ>(J;6+?Vymqb{^+RTFhZjhs%8_yipiHJBqyCez4<DRG@*1z0NAD?UpDt9yz9Ei}<h;oEyTs>89r)YxAR#BsP$=zK(viuP&y7wo}pOclB9sw7lk^g(PRR`~@GWM9y_dUdHJw0eC#B06GSd%cJX=r8UdIk1z-L^RqKk!^X;(a_k2VQP{tt$?j%hy&yeVs*7KbOQz7HvpBN5ecfP^zJyOj&e*2Rr21GH`2vK?dF0XyRlXlvav3BSKW@gAPT|($}1f&bX@2HR=iboJU+*i8WO1qe<*?j@El0^$Q!s-FuJY&Om+c>sp#_j(ZL~8=BD|l>&GzRne;3FUPbMgo8MDBMpI=t+9Jx#?(D#;ky4Gs_T1(fwN~#9*B7!DI%U<oBCE1ULWEb^fvkPPRN{$FforV46wL?_`rT%RwW%_FpD@>Mogz<flJxjZE35rv+)&HR&o%L!q3sM3Z`MLzpEU93x`1Q$6T5)|eA!``B!Pku8Tgu!4aXR_cYD!B?ubUUVaQ(csn=U}YP36RcT2mLzgZUa!(;U3Q(4)RN6b;{)oqD~g{i0q0?|_I*;6ejQg~S)`gk~hbWe}@?&{9pcX(E~NZbI-O<d8g+hGzzY->RrYI#`}Iv?7u7+*&0JA61Uoq#v6@+np5zvksYRGPDkerwlFMA=U6-Vyxq{mlv)9z)wD)XUj=q4gb2)+pqu;(mlv(5Ea5`8L+0uOY|p7)L{+F5)b$sH9JrsT~I8rf`E!rMHxuJNA3bOJIsi4iCJ>p}7+<s(xmMW_Kz(_V0Qn11xgjL2JBHKU9=BSK!gmR8!lqmGQBNcURA~b`|Cw!PQU+^v+G9rguk==*=#CQWKNH@|1MN;~@C9K?2K(DhC2<LErRdUmae_lB}`bGP1Fn!?4&;_=jS(PSSif9SF01RrJ%dgx9(ai?_ggoGZ+1fXDB78I7w*B>Z5x+d<VK<IRvd0#cQX*rb?fkgd9?mrZN8UgSM!(M0Q*y}<}P5&RTpbzrRY9j&CmTNcKuAFw8OVj&0h{UaOb*<bv?OJ#TpXWYYzX}E{vDvZ~Ys`^~tr=bt=1l&$v$;zUBJ!SL!4J7thev{e~q~QH~Gfc+wCf)zpqq~+fvyI-;ZC<cH|1<ePm_Z2~bfSCxT<5k)m$X|9<kK!UOV97_m$vDKgxiZzNq9_T=qf2PcPdgsh;`r{*zS^9UL2!5$qU35m<TzP^{o2Y8X*Ep!8~VQv?hUz7AVIhAp($f34_3#mPrr88olRUlZMr$QVM6VxG}?Y74;F!tNYlST9KU@%x7R*I0sm~L9xV76(qiUcRGEfj**Tb$<NgLoNi)*{(gj)=CjHYnuNsf1%J<6x1frC*)u}98O39wLD;=S`~GL5HQmD;KO=L99Y#Vnrlo}u!&nlaq^AkH&@V-GeHrsvK_L#wLMPLG0MfTm;2UFnzzIP2*0~`8I^~PiKh?-l`7HvJ&~)k6f>Rf94rSH3&aTNI?~MmNhSwovphnKPJyE{GzD+S8bim*(*T5WcRVzEs0Q4ITkKvbcgs7^b8paa8eT*{OX!J>q=9`O+_#-88Pl*Dtzn9AZTW_UszWF6)Bqc>8Qq|I7n9c2~Y<szGsIJz|_1gVsNd=|@D;X&INm_|GuIFD2qY(G&s7v}qLmH<RQxy8^(FaT>_j486WAdWT^EeOnCxh$W>ft|Eo0FYKM!1iN;uJOrc4yqSBMm&h!VaR3I$k>i=&(@)G8pac9B+_7n7NHiOoNiOpV;5jCaK%A*RSDEX6C!a*cxjfK}XQ0XZB`=W%_!V1z(Qjb+3Y6!)Wn#yFTD9{5k94KSJCg4Q=qxaX*`eRw3Gh>jgeRMGpf-%AiNq!{hkeo<E&m0S}c!{Tj(c4P%EsS<QfNzDT37v-<$OL_GV{>kgdhSD-%p@p26JbbQ3OIv*7ZDf3A^uoAJtfd#IM@{zT;?f#i1J{zQvKV8tzXeZu{5z7id3e-EPDR7M$D6@SFkB}_8hO9<Ib$UxBWrkkw0BMU)D|>^Ut?@GThu%QX)FHPIArTU`7#v(gZH@|bgVFT#m{<3AT4nBSpR}{BAeYR6r{<5{{1eZpg%=o=b`_9)cPMj-PLnG$tWoHApXa7l*%Y=D`a8l<%&|D<0wRz)2!4gIL-IbKId%2$7fJ=29B8r{Fq4!QPOhR#Gdkfv6WtMY#_k3M1FD{o*rM&VL||%+-enVwi(T~f2c!XGPufaW6#M!fVk(n1jz2)B&6J^`UOLSZK4%<2F_Dr<gEm*OwRhi$>{0~kWQS;B&Y+C+xGFbYtL(~r=jlijQ~j<O1asRFkLx`#Z#=TN<WU!9-H0|iQcK(#e>%V_eF38#15u23P0oFPZZlaX(bwXjlRjt@a5h@Mnk}oV(<3;3PCHuwO-Z2NZhxHsyf00Jd1iQRJ$M$B@QWRh-!6`eJu;ANz-%ZEThT<7li4T}m`4GwlRb|=w8P&YREp)ip&*RcD>~Mt)=KE}q=z04NAv?O4xdQu!K}%dV)^{^E9{uN4F6`8&%s|Y%a@uOGUiX%=KQ)gXR}J!@;ejh2W=Bm2Dpy0ygLN~vQRtN@co_KURburr%x8<f3;{IoQc*i6L5zO*LbvATsWYi@i7Jm`8+{ueNE_0CfL*y4Ebk>UNNbxn(@&p`nsZAnjae#k=@t)7CWAv{x%GW_2V6_szPayE*<yRWNb4Mt|1H`*#**daE7m4<(T5;EPik(j#71b>IH{>keFe-z-X%j#y|tj))nSL6brL>NlkmZJf}tnelMC(5xk&Vdx{R9plEJd!w-4c$d#&LBj+PUYp)v_c&E)e2q~JBHgW@T!#^{=0mjrpb10&+n+bH=B0h;6<@!ge)U3pDYAJYH8u;AGsf})ec(^H0of=W@5y5nZA(aD;xR<}SLY9cZtV`am^-KEa{TQ$z1S||v)P8$OI^q}fMVnzmj0A6Fy?w_nzD4;9596-|;Y@&tlL`tp-h7W=ClFqX4(+7w9^hhmw%DYLr>x5fg+4o>Tho;3bf8VCZ|n{Chs8VjS;>m27TnaAEoXE7!SKDQ<B}E6lS{RjgQtm5Dt5^Mxs`HWKT1(GgQ7C1Ak3}c<v{Z*FhB{X8kYwT_jcdsU{sL42d>2X_k!W6lVdPH3&X1IgW;H&6>2b1hLg)mg{_@an`5OVkav>km{|N;?(@W~IV|g1PG?HveC(a_CWcNt!M#Rl_|2X8u~Xf6KIQN@q=8w6ju=_LLXAVFZ3rPjsvWJ5Uf**g^(sXdK-(-PcgL_5>kVl#wxOGBfiOQnep)62b$BM<^s=FaMQckEBRy2_23aq_qZOo1<0e)MhoP+}*u#r+7SwR)DPE;{SnjlMVuRD-L4CHf(Nl*|5)L?*+gyr&yg37VeqOi<1Y3-GiQ)RdB$|M6Vwii~H@xux!Uyh+Zwt>nc}A>I2?+bDn74<*$VVUq+6TT_|6Jwy8MiYaafuIuePEmBbAz@(xhCWFVGgW<fq}i$j03+l*tNS*asLGe2Dpmic6_r^nE?e<PGajxEhy?*dLit12k{V{U0ZN6ab~ik!|5)tFKltZe~O~Z?+ILN;D|gMpWs+siwK<54HS4P0Z}ozso%virl1@`UEbEzo5J|pSkIj=UGVJjg;;z?r*w+(C;=%lFW!LBqCq%sV`18ud>~FAc(JVo^8xV>GeFpcDBjP?lFO5tSAp-sk0@fLXz%jgZfVLKhXHv7yl=@(FBF0ZvgP6UMZW>lE0#vw)&(yXh45xL-nPk|Ds1f%Rr;ToJF=hoB;6F$D|S;{+IfyCjdW9d)oKDu$yLVlwOBWghsF$mVeM%|k?LJ^VAX2!CKwgoD(=5cLOm$WEIg|dL6wyT%Ph&M0@@?st^bJt2P;r@ebodTvlzf@8)8yrHkuR@royqlp4^a-AO^f$KX*A^!CpBKHX3Hlw-vR(HlJ9L(Fv<eno#?4+qjD7be5Fet&@?qjjM0K+%mLpf-|nFcCn*ll(nT!xTa*rIVQg7Zl9|&*jJxh;~DUw?yjI*2RSdrlmD6Lv~0dxSSfY?8R4z1b7Ef9gn)*n=TD*uZY@*Prf0pbFA2`jou%%IS@SW)he5P*f5!YIt6`()+r-Sp5aogr>=29BMe39Rqo1}uG=f0`q+2y{8`DB2zY1j(*h*^UH++iLUy>dt<%^fL-(v{DX6rSOfzawV@lh5t<tt>#dBZSYR4;O}#1{GxX{%70=yXZII}z*Bv>HF8SD)n3Becy5mn|$cp{>@6x7&`&fA`4#09rib=y(PwV#g-{WPajEC8KD!;$pS~;N=$KhAxV8hz13&*Rn~!8Kp?NM({(?_+$j;c0{?2*t0T`AaXi71_3z1<-|7vEUhRyaXpP0nQbdg_Ki3^8hbQ)hFV0Ow{m5lZimzbyH(=pb=m|8D}*BA-wj^e%nh}QHm_oBL4$U6(_Wb3`Rv8jt%ae_vT4RsOpVk>zJsU{dCcI63c8pk!=9S3fHk2{(K1dn!uc0aqhb$w2|bzE-Q&a#+J)jb?gzq;gjJNPKxzcZ*yZah<TpSb@BsdCUG`mS?+bvdN9-_>o-4GN_vnJf>Kxj~{={t}?TsDy4|B|=sqi0)=85l&3AtWKES(0&mmlVe1-eHyqj7Z^0-(?2ip|wkuo)KP{quDv&MC9040jLQoJc3>;fNvBg&}MKfU+id+9oUfiGCJ^slaPuP99eO$zwNe+u6g=y2n)5Ty>>Y^4)nm#|oga=uUzHAC5A{r~&46{4%Jze^HnZ#Qcn(?cvh+b)Tw-m$Ez|W<`r`2HM5UVE!O7d@ioBh7^FGO^}ieRIU_kLY%~I6AG{(6-RZW)JY!uq=gD>oyC?#K0j$eT=1;X!FbZPd6LlzHOX~w;8*_R0M!~nD57*ET3Ss6Zs1jg6V08`gYYBmGp@F?-D!)p;N9xm7U9sKWREC-3Uu@CBMFH#Bnc*`BsO{E!ntN`jAfBqM1)c4K65em0h<&PvQA$hQ1qZ!?R>}xF9PRwH842YG2XLY8M+6^#!EO~rlpNQFI%emOqff<Vc@r1Vw{umsoA&aQ!mJFdt>eKx-M1BF@Ap|8}LQiB*H}_v6fYi`B9~5Ja7C@<Ue38!%EaBtBJ52YaZO+1%Gfxd=uW913rIIP+Lc916Zw>l7n}x_^|3=+HUO>qpu!jOf<$IFf?kIKG7V}gqO)*o5AE8m1&Kr*o0y1#0E?QIbylELkgoRJ&<?!hYYCOSEB5(=r77sD4=Y>IWhD8P%;6?Yj9;$cW4eTmMH;>YV6cy9_tm>r+;XqMTIhG(9lH1*NJ+dA*~ec7j0*=bh8GF=ZoJ!X$hz(f4&PctQR6nT`3}1X`)O6(BiPY6i)3$2$1Lx`N62N;2B$)&_y)LW_2tl!m)~k;12WXLB3HKX<Qtz)<x?MJ2w=bh{HjAS3CBGp%Q`oL@VZVRWr9`CN;1DkPY=B0V^Z&V+e~6!G_0DEFWJJ=yqGt04#zZ3sDU!q#vyZj{+cjWZIvd>#d_Cwz+%UfliseY2pjC3-cY-Q#VC!K&Fo!2;KMsWa_k(RcwIurxwb`cW&kkV`)AC{sj$J69Kr0Tuc6yuX=;kFWyt#Z96-}Wj&%0S$<x)zDd`j&*OH^>n3WpLJWfrB<8XZkl1iX|L9Nbs$=g~mYL#l?5({QNrCeiH1a5LXgrM@phKzq%FXeUv{^%T2}+)3L&qc&;6xO1Z{&dy-Q8vx0rWQCVyCOj=)`;+FcP7H&8p0TCmw1CP2N`q6-`0)`3XaG@TfZIiYsCNJiutPg%6~O$zx4`O9+E~n!FcWmLz`lTGTwYRCZ%!2@}+Bp7xQ9?>UV<xKPO{rT*HT$aG0^f*>YayqECN(iuRG%H7+g@b=0i>}Sypvy(*pjPA-nQ<g2+|KN1oaKcYi<GizYa}Wu0gl<j<%CDV9Q!h>9G&SLBULByiE3ZSUNw$DwT96Z10{p%qq74GOBhwfpf|Gie*oA;jf|7R5o2;%-7emMp<h~alXGeVs6~!7Vafa5Gij*ZQ%T?t%E&wlB>|qXW5;sEJ<HJr$yyde^xN}`tWpzb7SK`P6)q?ozJT|Q^BFXtQNs>a0Ny@Hv8KjPxaj!xI;7djT3znHBvyUGLdtH@y;ahz5R|TMFVro#&Os3i+yiSka1iT4e8Tq4%qryv<EQ!=F5L|GxfW8!gMIcy$X;+^6B}{0^dEe|8CO3JUVx1bvAZ%?f<-jz4*lF8DHMsoaMy#3w7`hOUd2=^FGXh99@TIn>066d+xL>8t&6bEdK@8=0D;MEXmV=X~I~+i7v7o1ArrB$c;iWK(PE63097}PQjKH!fwJztc)<E((P5_YW=_6JK-j@cw)vgI)o<>sSLe80OrHp2R+bZ$ptZ5}0F|sDHw-g1^x;D4;bb?B2eQsfx+Wc-v?=?G|lyDc#m$B*%f{MT>*uA)bDRchb#yC)d^Hh=eu2`y(aa#{v^7zR9;W4-TQ}eHGg#uQm_#5Z(6%CvFvd|jf_Doy&2H6ln#6*Oj@k%*F#P()m_ErC1QdfWe@Abu{+Ja`~^Fd0;s~CgytUY=cKqFXYXNd1-mOnTFru#cgwz~dqEZD9FWi!vM0~bn6G-%yUI?^bR#QT(J29y@sMi_wrr!771MBA6r8KV%n4-Rc>3ECKDfr>+BUJgi%JkupvV*^>jk5CrNL{%sNH^rxguBhTK3`ABdabK=G%=;<8!9u{`iBg>Mx_yBu(_X{2l|{`G&Qle=Xk6x0fi<DPb*fxHI{>#{W(|R>3&kM}fm<8SO@_b)m=#?#NmD<QAC@;E;?Az+E8s756mgSfoBa%^=OMMC$<6BAlElS11Q(H{l@8x@PA3E$zK2rdD)CYph2#7VGox(swbZ;+q&9tOc8)&)Acrj<M?Qq7vwxGqZ*dEAK<A9MOFbYEruv1GGYd0kwdoyVK9GS3e5u@pt?dWP#9~kf6pN*-u@N$K;m<GoRSg_BWtCsVILmV$S@k`b=!1qOxW+W)#4qcTw-U+Yl{QrLrN;CHUu9kR5V9}z2cT;1z&=Lf&a@@HgDBf4x7ciQC;Jiy@tVq`0*x(KVX+i8L`#Pwv;Eih!8PI|B{iEd5zA)>zp{6hCQ#wX>lla7VF_5`VV!nO9rl<KL(JCo;l~AH!@QA&R<Wl+CA7vGc!!hI=!w}!;YdLEXe|Jk#^Q-1OE#cvb|YzeiiSDq_elp>xR3$ddZT0FMwD-3GrAa0Q~Kj$E0OuG^vSH{5fDwM31oW?+K}WL@=Q$}f0}r1wA2czhO%|k_v!Uhw6rg^5pG0v$%n`Qh}oaTIFtd0{I(w=Z;C4CtoY}~y+607pljvAec;lCGn7X}v&KJD&J~x*I{y})c6?It87VT4g-DvPtobO|B3IixRoR>$g%GZPHQS7t!a%nKEetcO4_+;;lrA@+DILYDPDB)Mo6M`=?bSPkDZq{0W~JR_ymm0%`t1-ts7eC7?uH#|mrkhO!q=tPg2;L(h=37=8jYSEy6}M_wQsC$P%KAZI7`zk*<>U-A=V??C0jXV*gbq0Wep7Ys~WzS?fY%PnegF~mNnuyKAR{MjF^luF<t7}vJsRE1Pt_}ZADKhX>^XD)gY2fh6ZRm-}Fv#cjQWiwxy!aKU>a`x@Bm#Sb@2Sw#C8}nYW*PO0e-CpD`oW(^a0AoN%d-FYK6G0!y})_R$ZJ6zU`xyTKfo*M9fdzvZZq$@sJ@1g;aV@(9w`I`&gBV&9fRm(^xe4R1TmoOchhO1V>J+gk%MI{w}}iNw_NG^E3T6=kH<W1en3@g{ITRai$aS0Ny<Di_BhNs<sk7+jiOv-QUOiI5)PWN~zPJ(}a3wD#s36Vt$eA^q6#Acjb^*3d%f!Boqy#by48x(vB35ScBD9iyIK&iR7x_$o3m{3gg8r**5VN>@TloCmFPDv{$T(hP*`ZxH^?o_=B+z8=1X#vG@hd0cd_rxOlW#1InE;zT*VXg2rLYF+9dH_9rlpSi@KO6?!({ah2x@0lL45t-My!tB)Bc}yHP0N_YQlHV;w>&_k(Pq3f4Ch!c%P~E*301ja$uW~^yuHzW%PQ2g+_!yz}>+yapNnixF`7DtEYlLgi037nLEro4z3`P_F!kXo2a$*%T)G5bV7e2oKmTv`?WqJ-TKj=f##q07@eP$TrQ}xGru6x*pjQ;=!Wi`mq`)+;|e}orrOhEIVk)sqY!)=ybeonY7p2eRUS`L94;+|r3aA+%eF*{aK)@7-s`xg59I#+txM1(OkN3Ru>FogHwziLI6u{f)8GoNTNNWSS|F5CoLN>`R@X<Eeb&VTy#oQuL+wfOBscC^5>d!p#gj^=270r~dMzKC&Y4Veo1{6_h3^y2WG-|ZwWR8^r63`$Umh4=|*rJG_0Asb>cEM!0}8sjmJyG73hgzDO4*;1RZb+j3Xfe73?$nrZkJEEMT>c&_<N+G9yZTKHJp~UsBwk@I))3J|<0H{QBA;WNfEVg%!fhBtdBx#6aZv4DOUew0{LB?YC4Ro#FTaB2^EP*U2dy_y8a_`~zS)Aq3hoUhkIH2di8?i3NQk&;KC~jOXo{9Y-E!zCd^<iEa?k%dHrMd1oOm9kJw$ZfXkuk6FqfH^nqaqgXkhURS`OoL-qZJd(tD(Lsf!V?f0r%-Gx+)pyyu$B4pi+A=?fmH^!Cuk|dO9-(Mlu)j+8|H6;o3;o-A`aBJs25RdRT1_F1S$#6dy$c>7I0qviNY&cut1=A^{5UY+{3Dk8J<Lxg+z?kjW_%e>H&D#kEGW*{Ysy*w2cB3n1fLa8~?i*;;2uo&B_>OcLRNn+iFJ(B=Uxtvt)xaSq;g_fB_SIR`Ql%(Zi}AUV`x0qTo1pH4XC;3`td-!~yvz9-&6PQA~foNJO$6<cavqY5YsGgnTcG>JkzMiB#<fLPAwcZ6j2&t_c<x_yQ-lY>uoNew^##0I?#oh-ov3E(V8zq?$n4dORkZJmUBoi0>DhB5!d^MI!xA28$dJ#1zgTMm~YbiPFY6$BLss<Auti<io-N@ZcCs138&^7LLW>x20)<to^yNEqT<X*Vo%U}>ZtS5+)vQN(>RH})_R#Z`I1W>}<U;eQY7nnG7nh9=Ymv$c1rqra?4T~$8*okSQ0Gow+aOT?#ERt|6ts8h=|?j-rOd_mRR63Ub`abjwv<_E@tZ?Yx3S^)|MyX=5rd>lJ0r|Jdq<wY&&VuyxhlYQ2RL&%VlYk=q81Ubg~5iuwP@Dz6d{yuy^q@)YcDC}IfiyIr4g1a&j$>aePS?WdRM(;8B>8~sh8<rhey&wdFNW$7r*a3{MV4LtZx3Sa2c`$0=k`PIC1sc#oR)A$!oj+WmMXTV`Q7xzS?@g<#_ISsA$lR{E^+Nuz`@i}%%BM>}n89sgMXsccSYo(4LUM46ff_GL8U7h(B)X~W4|nz!#x4I8BI7||(Jdv{QkR#Mo+vR7pCcf4`*q-z+c&;Qvv_(i@xmlcXH5Sz{h*Zwfpy+>iMwe-8So8?C1Q1@H9}>-<qpuDuZMI>B$tmWCZm{$lrK2H-qPnR7U_imV0Yxc3Kd`^epXoei!|$x5&hr-59<B~zll_Lz_aS?LrHw)%DERILI2qV+50<u#xae?iB6$x@seHY{5HD`LNc5oSDqicfGV%`6@yfZGvt6<9Sl$qQlo>5L@0b4>N%ak3&~s1J3!9j2js!@1vr)0*HD_KXOpYN(2tXBXPg^OqCYqAGCf9e)36L(V(sDJ3S%pgrJLg6XNSJv=1^)n1kxR_orgR64t<4Y-!TV*gu-A`HnhC4W-?r}Ol*Gu7)5yNwh&V`UmqG!I>D(M7s?%T!fh}x_z(B}RJ1al#ud1m_t}lHLHkeLWJgjuo`j^~vicbSE2pQ2khC6OByY@i%$LSOFp0t1u^xHsXGRCo7*oq|2t?7|*WbhNTwE9A8703;b+_1$zU#*%_nAShSFPB!^M#`Qfp2}d{b|k%V}9`UlI#;c19*$pqA9H3YT4w`1*lc=gzFta@xumU9yk__;|Dlm-%L+BPYDAo4H0MKOpb-XpLvsD`v36jtd}Whm#eeLG@POn8;=cW7IZ3kzweQ|=!F?-OhB<<>P?;t@Y9jkrIvzH;fjxKp5`YNF3SM;-zm9XbTrzEcd4YdJY7vcm)8YngSw0Y<-VrM!@RmXqGA0n*8FZV{JF+6@yb=VQMjVsPPcD+xTm!K0Z5ztHV0D((ULK_2e&}G%IJ{*CwYN3*|P&Gt+LX|+XW*0CnxFDe86ip<%~_ZP=iO4EIFf+xOXI8#Duyy0)N|#jnJBkhOH9Ch#W8s-_2B&5blzSt05;c^2*b7j*nDeUw8brUJ*y^Gly$75@P=D^^>PYf0mCRyC2I~87QKWPs5J;Tk$vrc0hs^^Z;#RRK#lwQEITSgl+GpX1G^}p(9kB``C)c7=+o7sjv=Z1td7pT+uX-DDABXYLk00z}-}j*4BFxsupumcKznpCls{$afoF{_2)~p<JvL60)emw*A+OTRW~C7{u0#gH6!o^9YopCk={|IaQ}-^phHHyAvU;(%WrK>eM8Q4j`bJna6yK+NeLF~N!E}(QacBZWfNKNJ?Y#lDh<y9eso7|l)mLWX$Ex|5ZW7RSM7QlJuzv7thneZ_<w~(Dq6!2`%$W+tYYRN=cRPE?80RY6UnV`Qz=e%T{6k#8(h|bl+bK-Gy5#HN{V8!weI|3;L!f`w;eLcYw)wcAldpAIxaG@aVcTn<zn-E&A9u3t0|9@Tmb#=1xzPb)9a-Opg}Zzf^n&xxZdk%LKB)60_qDNC=Vf)(2p`oj{2Ti!}<zHTt)?t1h-lRw`MaGze2_f0+8)-3|Q#&gfE~ujp$erk)aYtPV}H^*q%C!Y}n_roUUj9pD+wZf`(f8Z00u3?6lpETGeT>ZytY}*@-?=^Bp(KeM{^3wntZ9Q%sa<aanm?-bQMxT!zWqLtWtjKD}jh8Lec#_Kzq-lpZsv&O!iXfqdT70pY-u!BK%Ng@Gjh-JN<Q>0V|s&r-u6Ae7(MjYaBIP6w;ayo3)yOvKC{vqs2c!WvDEOpbe-CSkA+TIb?KD(NM<>gbLxLdG7ov3ud5=w_GWA`c^!E-Nq=B^Sv793p#!u~s@|Vi8`s#yeGt0F#&6rggDL+sIDu%-!wAzm5SDHfVFD4=$(`IZe4m!`U2WR+{xZW#NnoYX<$E0-U#=^blW%Lz2Klq_`n7@ZlR}nsQkLZql=bVY(#CG9Ht!J`j_%#br3$h`@k3ts8YXqcsb?_sy9K*RqI!iQ;DBc<HI{OvRDA_o!*dwv!w^QHF{R+PO{1VtX`HCb@l+|LO+Pl7D9Gr$y0GoY1I2gMW8MH*&~H>_lLZ!8?))MLmZI?vE8hlAHfMf(dNPA>Q^Rxzbg^fRlCnGHp0nl;?KLyqm^Ze#T4+S!6#BZVTPl2z8)yX$b{w<}(4y7@qVIVMu|W0Gam>Pn$dcai?<sz_#yO9xPN$e$^-$HNMJI@&ixqPsb!-Kt~o}S;O|%Kq(mD@`<36v=am&DzFfaYbMKe1-+|f7xFJ@;J5V-MMO3uq}Y)ZL=oNZ*qLGl7KKx4%Clwuq)<6H7Lm%83oK-M_%Yj@UaV2%Yp68YDi9__{=J;^SPT=gF=Hy<_CC<z0W}<T-HiZXAcEj*Ig%MH6AM@TR<2DA0<7fpl=vfny_SA+&}_vd>f&i~`*zDrl@o{#xCoO*>JzeRU%Oa|HSuwxBJl@=0NphR8s+%A9%x4m)mS8a(RMSb;)jK6nfIdwNJlDJYfW9Gk|u?mxp3<E1B^D0$(=D2ff#NK>8bTX<yqVDXB#%GU@S~#47)98D~$hX##a7b;gJ>MKs0-DChr=*6AiVpF8ovKpqQt1f=N#TW*d-jL2zC!>hA+^(Vw;<9)QZRhUktGoexXp>Uw(lTEgp^K=Yy9QXMABpE_V~Bx|9+3R7uHq4)(kNWZ738Wk1m(o;K!2`+UL0Lz=<jAKkA3m(+_8pk43P;l?4>3J$)j}ULJW6TB_UP%~X&8Yi*v8Q<Ip~?7wgwle{o;{5kOqrG>RE8I>N9I6~Dshfu9g-vZ0)f@oCb0s|+aGBr)s&P}v)++dN2idFYI>zMX7&q;cupYqOHAT$Khr2Ms0K+P4kumKg9AAl0p~@LhUU%0$iD$kB%a2p;9?waR`3(}MJfb;p)}bh`&g!VQ<e$}ipZ@pdBHKKbA*b*+q3ct^R8jd%Fb{Bj|=Ne_e_A>8Pt7z_TYk!t3Ehm663aWlNW*;5BaW{QJ%hRNM78m@iOO4?3dGKJDL%L`3k5`AD%;*?+x2R5=YxL--Ng;=aaG1@FM8sQ8Fiw6>*4}eXcW~yt(vmIX?l!fg8HQBrghO?LzIex3KT&zhUsYI@M8y#gp`G`c7$#P3?LK3)h2Q=W7Yf^hQ4Gf-FTz#t3soQV)_bjBhGjoS>#s?cmB&^$ZO3nOexVqof#l3LZ(lLRZk0D4KJTp5W_gdlP96IT;sM-_M^RG`qBo_PJr=WCHIZxo`&l77xXE?}g-hklVad!iB+DTz*KuC>C=TzbZ4PCh+x@Bklqsw`#gs%eDlm73hH>>?TOC50tK1^}MGYK)V@Vo`kVN5D=ek&XScI_%e_%^hA2<UXk6x?GMr02@%jZ;K@disVMO&UMM6Z@H?(Hk#r`^Wi$m!yxi9?y|Dg1EHx)_cBjQtuw8P|`s-B1Ng2`GU7Zx(9zGE$raDdP&DIk!<d2Y!u@kH$pbMf_X|Z;^?p~t$C4)EM<xaufp1fdXyo1?Db!vEAo(@ZQ5I>s96P!FfZK-rhf5UPGniSz!L3^)S-Z^bG$&U`xnDikbGS=KHi920`q%8?-_%=-;=>UPyN|Ji?ZrTo4P_LyWIOP6ZdrrfOEzSO(wE*9a!fwbW1BjX?WGfBcpz6D(aVJQw`2x|R7m+G-6<AiTUstwfw+tsLj1}KnwL?VU9Nl%%rGo`R69AAS8z8}K?D$0De<z4T724x!1b_-J-JEyYdW6+5N<;CH4!+Y)fNo8smxM>Pzv&?u;YN;l=X<3kau13)T{<@3cS`kM8^ZtP=dWlLTZgAIk5UKSSo%qL&>FDVb5bpq1>^{}IwSs@`;YcNng3C0`Er#L_7RP1mc_g13B6RldIYDl2^D<aD0$SFhBsd#Fdl~dmn%+dZl|@d*of&ND7{amds;gISTq&B^u8%1<VQFyRa}{tD4-%_ojG|oiLdWpzY$(hRF(y_GM%Ym@d{*g=o4xT$OQSHJ;+Nn3a6)>eN1A=!*(PLGegBN%>NN;Jk~=C+|)l7?&0ifJ_T=`F-WaMU65I8pgb3{P^ylb7mZEGj-Z}tkNJ2Y7K}2GwX!1NO4-(-rzr1}X%&jw#)SSOPWY|OS0`{!ZwC!fY%ij4(gXDRXO;Xj=d1{klgDp6Mz7go*R_F*XB>Y3`R56UVjARIqgrY`9fDg=3Lmn(7Vrq<;YA1C*P?&}*GcW+I1m3lt2d`slHJM~D|=}k8Df|eWdLL>LEV@hJRB>e@awHYLs&j>OXv(}tB(^pi+VGZgI5KhExp?AbLVlp+=?H-*2}!m4f$Vigmn)@Gz!Fjj-%$;RZN&{pafM&H`1Ep{{;pE6)CU&rRvnU&(}+HH$+mO(e<-lgc0YByX!dNV|8RX9M~A)Kgz5qm>Tx3+QoYesy0&DequVYr(r%z5`z^;Tr`IGIB9MZ*O|DzNJfkT*x_CQ=+w)`Ts}5FDgG5_+6m@`RH2$40+!kvs=PSd{4F!W^6-L&&L#tYvD>7=3MwyU_oz~B%Bf)}{`7@737ipb{ND4EL?O=jm7pPZ&mT{{h*Jt>%v}4;uVG4giRk*DE`mK6e|9JQip3;~z*e-Sn3JXZ%^^@l9yQ=m$kfqbcBam~g2e+D*63vRkx&gyk!M!5KQr)CCN}`QMZXBJu7buHnBK8&53>GG;lsea-n`00eYbpOAOWSp78vz0?z|*rrlpaURNyBlWpl#|XgK(5246sg53B?KE=Ks22+*94mW}0iE3SkJwPnJU2D~p#1fnb)RU0gpP@NyYnXXW>j{7p*%|=z<vjU5_(xds`t4GSC?9mx=PL0|oLKN`Zp`-xIqMV|t+rD8eqlPfTU~H@rTobgi6hS)NUcG<{hBU5V4G!DS(RUn(WGr6N36cW60YJr_ac{f!hGn2s*)ARhUE);^np?EFSnU2iGx4f`aD{iRYJB&V%W`#9+hjG#bmDmtI;5Uw8sAO-0gBIjys~?CJyn%@uBvU1R}kBR6ZdX`j2G)RBZZam7Z{zx+kjVMi7-typ3y}b4P9;+l<{s!7ek|RISO2ZMF~#{wn)%`#N)_fGKpoU4K9K`{wwDdJ2#Ol?|J<v8@k8?j}|RzrAj?k=g<(Pdat;eoy@m}GLTE@BBkVxec%+|-f94axb${mK4A)avVM|n4TxylZ;RGCp<ZqKn%a_jAfaDO+&bDW1s}A=jG&*UbMA=FD)d!hRW&$*OFw{8;+Eq9&B}XXwDfT{m{!eOa{zxvbt=aP9|1zWBA^PHiSY7i;~RWM+`g<WE|Fwp!f@dc05*(>*xSexuSUcG^^_<J5uM~_PHP{FNeDz<WuD5V>9{L2J$|F!>C!yy{W^8%=?)<P9z$=A!g?m*i0)Xun|2{3ufkm3oGCl0ccBAHTPf@0m9bhO<Zc^h00(OC^Vst%B6uf=CI)7b?Ip*u{Im&{)3OxOJiw72V|kxApB{~IE_|5I*$ufbWlSZGg-vLb1n#dMslDZ${vu@;o}I<DR>OVKyGcqQ$(NH|9#|7rFtA>U9E^I|kTOYtc=eIkLI<bx^&Lc)ty|ze_Tw+pQkk5u*PPqrB6b2L$n=#tEV#T?vm^A#mIvB8!q|m1-O=+>)iGym=l-7<)!$?a#pZgUh0pvx`oL?4E_=6;H8_MSg)Hypr4%oMD<b$WZfNxjzB&hilUd;$zzlk6RNJ0E5;e1^M%--2gPyN&HG&zyX*`nEPOg=n1w=kGG5|Pb>5(zxQjnKlB#zJnaS>gofHhT|vuS%HCLM}rOa3dC$RNP<^rOvpgJ=2)0OCRUYKpa@hOI7q2Wev-Rw*bh?-S0c0Gc7>&0rW^ZJbKpINza=g~NnyP0UyiOcinY62n@k)}e9<(;_(V#XgB5<KddR?Q&BL@B^Fs@L&j2E&SwFkpYoOt6jseQ>Ro=w14G2bRH%|!3*!+|9*;S7QqWEb+0E*!LHkF=PDGP7mLdgPlN~7G~#<UM!sllu|LRS4{@G9DB5}X<!@W1^K3KcO}$ePI)$%oEgI{{ZLx&%Y4YNkwb5A^lUS^vqmrvIvTD;{itDVTC2^#A+Ew5F#{3INEAXy(85HS3(G4ZKoMDT>X;<*XvbI#FW#%2TtRISZG~44WXq~D8O}L=FuvCLRz3t3%(;Tm<OhRzCaR+<NVX?=JU%ZbJA2+rywgz+I3x1X-;I&|Eksc0Eg+<UW)jV@>jCJ*?z7ly|`BiFU{5p)Dpam}e6~myM;GcAzkNf~{J~K<VGE=AcdnmWcP9o@`@+l>=%002z%Rr`FKI6S3bO|d}3!pP`M~M)=Dqw?PfK9$xh0y<9r45se>0%XsL8~XUS7oi-1#z#zL#1!XK)%sSZESzJA*=nJ1;8(Nr%>E?ZzlfYJZJJEbOhYsi|E_yBqpdbvD7Zu4kdUA$-Wp5gi@}{S#PNSU;3UDH7cS{CErT_tVP4Js)ipEzyWDDz3Qr2dIZ15k5;u<2H_GrHI;P5Uy1p99fQi?YT|_(7E-9PLai@q0(YX`9YL|S)g&Er{QC5LD;BfpX~EcL6`LK|`fAe31+T2Q=0yqrgCyP;VKo-zo_Cb@#lpxSz1T}6p74kq%vl(il5^J>7-U?}CDMG5YFG0G)aDH~(~8OoZa{{NREk!0zBN(zc${k^*VRZnCu`tKe~jP~Xswn(Q_*^uDq6*yVT4o*_1uHLKnxgUT{2YNaB)FWSJ)$T;+9h3Jyr}yKB1YsfA*IJ;rQxkVV{tYy$d3WR#mAl!|a+Jea?Doud#9jj7-xD7G|0ko_LE}D*^>OSJH@7m4rOB7i?9{hkxSLuFFeZ;b9(}>6yYUA}xQpuy;+ql@r)yaBd^HXRp2|WE#sr`_%=d7%T*+7wsg#1#+2ZF=I~+>Q$3)U~QsHc-MqPxXl?|v`!Ag#VDGhh!*cHb%L3{!z4vvc>5D7i~o(!^dk$OK~8{2v0y(^4rvUuYsh3l(V@wCkgzP>nUUq@LJrSzsTEhDoKiv$GY?rTlZZ<$`u=M3`a6_A6`=_AZ3{8pd?0AM$<`jjxTFV`YO3W({Y?79DL!6ovShz@80t^~9+8#V1egS>5Y|X<KrbpXha%($%9tufR3fk{!#3>aWB{=l?nz9E2P>l#j3>ht;KRh#L;yLSLqbnW2?oh+HwbbiHfJDj_qN{k3t0e)XfN1vuKy6cU7^@r4m0-e0BKkqv7y&!^g|qB9aIB9yh#o4%fWEE`n+fP{PsP@$5i9d@lbAaZ+LRvCvjSNb2KcB3oeRT(?fmpi)8p3T>OU;D#^*}J2SI9LQKE$0A`&1R1UHbt~iyl(~i9leKBgrB*#^yTiJ_=hTU7gJ|J46@_~Orh(UscBZatyLM2r2+>nRl@FaOFfwGnZ9UMZYJYRo6q^*0Sp7fu4P~Pw^z29e3_}uE5MaVo=)DdJd-E(h%^LPA>hcL8S2Jfau3NT*C`}x0Z_n_Qp3$OZHQRXp!sTgDV58@}Th89BTj$u~((Yx?`9RXj(FH=u|Ey>p8<E6Y=sImc^5vgKSbR%VQ+XO$pbrOgQ&Q0a$`7{6%RChc^IPXmlc9y47wd=QD6xnmyqw9rZnOOQpo`53T&Yd7m;3NE64W)-9Rf%)0GeM`xO0797H7tS`+4u6hT-R>lp@^xg?-?+^G2jVsEmfLSSYpfujMrf4<CB|Q>ain_$|J@ymV1}n{&i@yhe@Q->Ru+DI%U<YZBK^9n4f^Rg2?CNfn2S3=0+OrR9tgPt|Y)#2Op-Znqtr!$x-jjZwqd|%y0*RLK6~s{6UjfnBQzc9tTfD^f7=(95%8bQ}f$P|2E^}$yt1WI^gsJoR0|s#I`k6!#@0S4+rKBSookq))7&%Lp?k~420xopstUJ{Ls-c9OQ*Ia*!ZZWK7O&9?pUcQe1f@Ch?5i0c5)ElR)Q5ZYjY*8|TuWD}*Gstt$#UIzlhIC4mrcG8L~tDQUHd4rr11x;6Fg*X2OOi*6*`tbaR&pK~iAJQPTvu0VZiQ6Y42I136bZiPaP)o`IrDEeT@ApabRhC)%AM4@qA6e<d}<~By5Vkyn7K6|CUf6rWhBhFA0z=laQ`{$<F_y~c2FYngly$hQW`bh&h?ba{JD4Ycj<Pm_@<Prga@F%tIlfpV~9uSw8AGqbb%Nsle>iwq0_y;NxgUc=GSmf*deWsk!U9CyhJ_<({BvT)G!x3p<HBowoBjb3GuvVk+(vR|Y<e$e1DC2(86yF+%l=U}+hM}8ewicM52huHe#j!}F)SjC}M(N+PCxo_e3TG5D*ih2TrSU}EGEw(&2z2B6Xwth5JM2RX=zr`JbwcB{0C=*1i}}wj^oT3D^A>7lDJtXED`ln?;->If+pwY?;?7bBl8m1$&5j;HPWf-AeXn4>pW(6+;L2;=`w2c?7whzO!-)4J^w>|pRTsd}NmBSvGK0OUzUt-?P`m+4JU)SycJ14Ee;Z$BT_d0pju`}u!EMR4j?e`|e}H`i*gop6CpGQqU5_N_phH_FC5Dd#<!EtZTg}MX3`PUD-7e|7!lbzU@bFcxc?_QeW;T0Gl~0|ZGMoE4uaaOC|Je&b&$OdHgAb7a6nL2fJ2|01S*JK4L}Y^V$?$NG?IC(3#@RVcV)eC`zxEFuOBbV!KV<jLS_BEP%T|66Tov+X<G{^l^5k3YK*^mVasT6;Av3(3biqI0?N)*%?fu#-G8R_0ov`r42}!tiN7Wg9ZCYDnK^gV&Uj*R%M{6Iq|6UU=r%hdL19P|?%@}6iWWAMGhce17L9mOHm;&aJ>&VUqlWjZ`4*NfJB=42)`0SOXS5Q;M59wNMqEHtEmk4c|yQ$W$*_}}}Lmqw2GByf1zRlj^*Qv57WE`;Pj<!%;Bz(?Vadoql-4XH}8@l~}d|esx6z$XuKw?1;`cQx$W%${}5c%NaW7!gD0)!?AGjDE4XF#&pN}i1f6)a9USlFMtq}hI@YP8*pCWoptJx$n<b>M>~H{T47c*vpD%NfgjvKa)f(YMQE^{U?O@rwppx49$gVLSjjWqe)hK>n|;UxUGMtLssNg0xxGK&=5z{htuaB}#~VYL6q((gfrJuQv_A-dt^tbwgZh47SZmdyius5M=BaD%H6TW?fmsZE(&11MCF0;^Q$Wj4*(>l7H45HF@N7-c%B$Ae~vn#vwhb+A%eenK9_k#&QAPP8t%I32f~kd)iGICIf7xon_7f@0;Me5e|r-(T(}<us#g8fUX8u?atb5N%zN({Z5X-Xn#6TDJS-;2MVnH?c!&(FUvOk1n&i~`=iMM^X)ww3N{Aoggv&Ikz6a`-Vrf{XoE@uVZa5R8K*9IBHMz9=invYccRL!jMgGdr@KwTrq*ZDN@aBy@XG9cfz*2@zMs{NfXJw$M4eaWCqq=7fLnrqR^53Gv8TT}Slk2IcPQqr2eVwT86h=~f7(Uuc7*kSo-Gicm^)M{vF)8wJ<v>($uElKE3|bNJb<n2b{G}mBRbL#hy!2ywjt!lD`^yEg~fXZQW^qDmpgDKui}YF!6)H6v{RXaW3?GsQbmzMvPYByBhF-1NJ!mV69k(HFj1{Wseq3vMnxbR`KU5yNEC_{0JCj*Y<F?jFD8&5nO7VfI8vbx6tuPAYc~5yi_m||RvF(j_7A##N~=NRE?Luf2$ky;7CjY3>v;lVsyp)Y-jHG%`<Xk}4LRGHw2nM~9AJphU97X~oQXeaAGr~VaI|?Ah5#|jB#<XuNTx<4Ro8P{#=)stA0{5bl)J4X)B^hmN$ACc2nOgtl+)vq`X0z$(qaZJZMZ@E5-m$aykkW;g2^wQ{tHB;`2e23Plqf;)0h+jD@a<1sHdid*sa9yC#>@vYPd*Y`e|Z@W{1wqOHUMZA-*L$4`U6iF1+CLvgT>!D7F2S*$sak1io|<iMSB+V6q!|m5PG#t;qvS3JQ!^$z>lcJRJI1ZuwBi(Vn#d>yPqZyigAAxhS=H<?eRZ-9&wFHw_O~gS~2nmXnBrohY=?Dj5OLsw)x=sP`$aTyu3gs(~O-gZ_t2O(F_$#DGoAbaui?9X3IcZG%C{K1SL^C%XTyM3amKHZ$xDp2MvBf*Z<>_K<NZriNy9%$yuPtVwjv!bQT@BMqn$F#v(LiOk#^R5bIHD{7~A@I`>o<7GPJxVBlp4Awvl>ai7%Z9hF?3+vvELKYsb!O(Cj3(%hV%_2-FTnXW;9-?lMAG$@8=wO7umj1CgCk8?z|Fn;*iWy5igWYB^C9;WQpvt;)37U<Hsq=vz7dRi<yk3fWG2+D+LOAO{SM4QLN|DxnyjWx?&%q%VFW$i1>9MoPL<sFG)e~sujxkcFBAH_rq+VPl6AwEePlLqnm38#6qfIMV3UsANeSL{VX*kFqo__g+F>bx7X137KlaQ4gKzZ2Q4MU)!y4w9QaXy>ek9SyUMPlBd6P^3C@c2a*H*3yyRx^Efk1u~)kL-)`LJ&zrQkh(VmoNX{wgJgmCGiKP)fuFhR0UBmy+lSNjwt)u;#OOw5+3ppqqaW&Z=Tg`P{`ppSLRWkp!p^6pK0|1Js(h;1F+PJg|Riyl7J#+JC`dGxD+j}K%La|2CDp}ablS-QsYPkA6wR(5~kD%=IY-g=Vfnb>Hxeea_EL<fm1*gRsVNLPuDjCFe&CmoxXHX9pK>mq6Q4q6ul)<lqDC=WsUXc;T{+IJ8lH!avP?yw2>kgTIA_V30joVh{RO}z*<`t%({la?%ji#&_D)}kKaoQk2?}#^FSi-JyHOui{1Vo7u?6@;WFX0+8!1Ioqg_wNPG<6QjY)Tv;$OEQ^v`+b+trBYw7Kd5TtoC63>fX4LE1W?vCP~IvS6vCVTWewG)aW8shUCpzR%7hPla38;)t@tX$BQaFXr2eQ0R!LwQh(p(Ow=!7aGp(i=)nF`9RujSu}){$q&QZU>PJvS((ro%bqqX2I#ZmL`JpW9*>#g$6dqBQaz7b%PE1c3l5=$#jRk=-oTgCoK;$Cj6ahwYlZ8*g@)r$252MH#Bpbn|$xKNV}Z>AWZJ+&lsmbDp=tQlbE0|XpZItFMT9x32ZObOu9%UuVQKEMMV!11jkAcaoS=9fwvf=3h{+3eqQi$VFZuCIl(8#zt4i*y(+zDZZlqQgw8Gq<G$q!&%;cT@wIB0Ha@^#0#7H3|LE^)Nv1GsLRX6hM?GRCUp;f(@GoE|{(pZUbPPNWz9D8F?;jhf3LxLKt#dDg#>azg{c|E_UlFFU>S7BaMV1l(?7wyDU>@k5WjM|tvhGikIyc)qua;W#A`hkyO0=qI75PiRtr<}zjymQq6`F*c95}bxAZ&kJ)7f$i41KC_B(xzq$rMJG<jUC)>kO_Pg`UD@To30=4QD$xf$_i-1cv4s1@Bq=PWl%VwI;2%2s`^Pzd=wdtQjV&afAH384U*6f9wm<N?iF35^C38uZ(Q+-;&k;7hdR5rn$4(J<jwc<LFs|28$hY-VMUl%dfrSVDqy7|4xnCaW=O(-8?+-U!n@N2No?>QOY7lBZSCtz{&Gm5>RaU{gNp4#Q=Bt2G;Z_)LJ^77sx%Dnm8W?Pjpwlqb2ywx4*hg^Ie^EfqHn}D>@=c+BG5N?W5tt8FoG7=I&CM5*d-ne|5EdA!iEvpIGHc?6P8yZbL@WRp+5kKuv+~nh!1ZN(S{`OysKnVwX*xxti^rCBpgzF&>b`f}GqI$?4sq9fdAd<Rd>>BO#FsCB&o0!ceC4N>o_d+Mxt%xAH~1@m$h@WsV8>P4$CO<;I*)gZg4Y(ZRzB*$;D~v-skYA>06_=Pl_|k%3%p`@Vy{KK%rGTrcNm+RFyY3f*;}nzR;8ijBOZk4{pfKmUPvVkqcI%9C_{ukSkRPaddB=kNMk0PD6YZ|7=LV`!HeEyv9g-lksasN_u!wu8`4Lx^fHdxH`@sEdUwfI-x<v$}}wgmR5A+BPnOQwX$ouMg@b>mcUQb^|WKRNJu_diGF~Sbyn6n26HV=h=?LpbH~<;BTT3E;PRB8*lGFYme6*iN1xOsQ2uJzW^A(pct_C@;3l$`mK)(8xhVmT(HPguPcaB#FQ<oYIoqSgu2(&4|hjDE%x-mu){oQK&*d4x(WG?Fj%01u{#Bt6nMgz{2m_Bl-8VG<lMtO7qjkv+{$BB-n)QD)DcmtpH1HE?yq8aP;=~)ZcWw~>0w)(tOjB|I7?)=*YKnHm96hQQv#ZypOpdue)i<crkdS%AnHMeBR1u<S!hp)0Tn`so3Hi$@u^mbN1bWAe4)+*?LLWN!7dO1;{=IuyQ!oITM^~aMRW0u!Bcre3NGe&GRqbk$cZQ6h3|uiZXgCTCoyPqnr36Ljj(J04e%hAr?B;uOMh)&nNE3cV|vyqvnDMO5yP?$(<!Dd%&IevD5|GFqo6H#)N@;53(7mX6ai=nOiwWj-aJ7LcETX&Z1-{};mIaey)=$Id*l3o_`{jh45I1bcG-Zn>U%?EcqeZ&SXm+f7CqJUA^I5@B95zBP(Kz5B8X{b5uO$owTLYdFAYBl6BY$EtT1*6BZt`2|K(RL2|AL!#E1uWJn?adrc0Tx9Y8$gj&Wh+j#g&w$}xpha{Y~-1iWe{_hKR%xmBo+#w(sQg%-g+QYM>G6s7@eQ<!&H?TBXo;05<ETj@l&oPw#MIY?AXbCC`@W0<c0Dznu@_cuA_oWsiSecgiufVluOk@7!M2Z8mItTnj4y?7m(13Gs)Ja%{zpHKiV*3(Ke{J>c4k4bavAK%0$TxzcY6#>GbwF^1{ajgl1gPjosPxLqFYd=0P_%zEMtqEdhLlw8|5bAdfX-#;Y!k`P<@4D~$_#_vih%H1Dby<3E11?F+U4IFVIF`6C(^g~R<-&8z+h;yS5PI3QwyYkf7|dy$cnCi~%lv{X*#i$-Or~S#k!?v2*STJS;$p<ZGwH49b(JD`t`>0IZPa@=HU`v0;;3Bj^^>gKssvMYi%5g&(*I@ZEj;x(Zq`@2V}t!p#$LH6j>;z4B}LMy;UPbyj`qjX3LvOC4D1}bCsVU7a8XK~XbvwT7U*f!CO)@rCT5jsT&1C|ao+7A^=(eSQIFDM6eDwNltjy{I*G9|XQO{?KdCLQ>|Qe_?vED?avj5y;nTVDlM>aKxsEA-_ZA~~Zj4>6x>w<3HIKwFl}epk#8DBX;nKAG*N>~S0XH1ut2w<hB#FbkLWh~){Rf7>`#U%ql?bb7hR{@I=qAqUWYD&f6IXmecr=i<UP(l42@tn7hA%rCqPphIEidRdexwkd@>gt)t?>`xXN!#d@K#MZf~}cA+G@4^w<mNqv(+K&&yw6h)mnMV-X2?(xAWke>?jYN>|H0dimGF_7RA%y0K6DIsu5-hFB`Z;PWMriEZi?J`*cMjfexC;?joa~w<$gu0J&HBC0J&%4F;^|8=%Q@n;A_OpH1#qgt4j8AGbQYCH3blE4DbO_8Aiqr|+i<APT4neqbwytDnhWEt6%K(WQ@I{etq1H5RyOd1eI-l;eNjhVPKVS(lQ<TAh7}hi~b^nzN_3C8(V4*C>80bLBy}Lv?C$^69^<t#K6Zr)-<&BH&RFTy8kGYo2Mf#Pte{u<xEOG54f?-Thh5RFu((JPQtQhsByvgb)Fqp~Id9Vix6C;(8m7OyN(@E}1qC0Q~yR#r|dT^;?PfSXph$DfutJb^MtXkIBcjgA4Wt$LmB#HprM6Zvw=Of^jHr>BJ>Z5~a1#@Z8EoCVJm~`gv%FDc7egTm%zQp;`h`)P9_Am=8Y_;NjoI?Q;K&14q9F{7oGuBQ<i9zz~z>Rd(b9u;QJkJCLU2z$NBPr;*@!_d@-0Jrj3)jWnqShO4YESOcpO(n*XiBp@dv-kN=*#?S(Wbe3vF$3cr^+gxdo03(Ys+gW7Jjp8#?x0{4ZGBaI>|D~*LHwk$fqCy#1qvN<>*N1>@0iq_-YvEjTsIionHt-VkAXPgI`5#Pi*0oP9!i}hn*zcDGYp$hS4Gls<*8<!C5~HI7f>Ho)z%mmVEXgbL)KN143`!@=V0&|j{Q;o?q<{S#8?O<qP$fyC9=e%U6Q4OY<ca(rGHYR`kLywaD}hqGgvm5$^E#|nL0OGP>Rw0QCrRThPSZ1O5GjRexzZp7j7gVr8r26RfSq(K_j-5jyW}^=`MkiB4J<>zT@4HR6Yf)@D%f^5OYZgrU5;~5g#g=SS3UwG+BX<wS18!p5{%td?R+#=zh|Wr&_|P7X|EidjW@1B&wMQd8d?U2mQ7;5XJNk+3XX^J-ZW4}-a5HN;?_NUx#pJm#^i1e>VgS-J#Q6k5GjKS;wTA`(#%Dg_GITzi#!ue;f00xOn-V4OeSPuKjVtocZ7jCT#5xknDO<(lQbNX+e1<bcd-i1HEdI76BKZ={eh3L(`C3r5z%GX*$njT8Sj7AZHkKe65%JibhUj=k$!_smH41x84HpE7WDfVvSTi6SlV~7h<umzVw6VEM^@)lFrIyQQVwj){=nx!e(Plj6THeO?h#a;=UN%9{J_h<efu536m9e!PX+WLmTM3(hfQy}CeYHdBXQ+FGRWD8{u9jE%<zL@=TwiK_QJkx`#nUQh5<p**4?Wf0i|;q9T#CGtIcW}ZFbu}$b}#)u=>vfpbfp2*Amml;y70V<;umVD74>xGOefJfx;)JN(w(C5J%4xGN&*Tu9H+uaG9s8COiVf>!x@S-G{U;a7Mrh!!ktmdXu8>&(?7*>)v|(?LmT!n8D0f>7Kq5oMlAvuQOpgVq@(VB5166#cCfPcoc{NS(v~*JVmjx0)`MoU~$`ZtiggY<WV|l!R<L^%j);b*9s&^+kO!dLqdS!MI$Bicqst?PfZ^Kn;+&f{4ZEr)3aob9kFyZc{5f{f~qBuQ;v#^!9Wfn{6i}4ZJj#FN;7%J7wswT<`6_4Q1$2$UJbk@>C+!)W}BQ(x{xT_lZeod4b*3gDvxI0gYCCAK;w#_u7cH<kFB3x_3aGG1e&cVynn1-KDn#V1QOV<ei1w(w6;}2{NU^Lzds~8XcyA3fFzrbdEc@Xf%p;ueq&agq~aA*`%7Fe_us|`&bjGqirPCs!fOekZ|k-4CHUqDx4|GXi?n3Mm@De=scE0c*ft@y!Hu`Gk8xoM+X~?QwDn|g^mLYtTvRb_r{rVY4!tpFR1We3_?nDor1+qUK}xI*Fm`<3qv%GQ-?lsGBu-}`ON-n<P+GLq;TYNrtzE`}vRi=ZU5bX)EY<rdPXEfJ(Ep$mxf{{mERuzdNK~eh;YZz4Q2#i!vP1V1AB*`+lG>|VbGyG5s~f9O+G9Ym=^7L~Tf|#TjpOUYH$Z7Uqv~vH=IRz<);dbtYLu26K#6e2My-CU*VRZAE6BZ)!p%^QrELof+rtU_WQWy^vFojuc*7)b0>L?FoFhnWQv3smpk-T$9o8nI0W{}SnguEhatAxOji#{<NOevD{NLD8SV|0$Bv&8~M2Z@A;fDyy=~ZFZbFuqTHm&M=5-)r62qZzo^l@}gsTl6|iU-jv4wA0nFMctOGu|3hnl|s9Hf0rDUnDyKop2ZwHV}HY>Q@ivnYAq*1lzH2K-yNThZezlzxK#Q^|*(QQ@EsL8C*8z7A2fyMdde5_l8UZj8ivHB7}+_JGU2VdpIRz%u|xqe10x(CHu6p4RF92Y(Gror6{O=?1XW^$BpXnDX_QwGrY3Kk7hbT*1j`xLf~2X-377Z;O@?t4Rb{S&vkXboeG!ZWU>(xNGuOMeB}{<OsKyCFlpO|7geju{w1w~Vm)=QJ+_n5#<RP|d{Z&PYVj7(u!4*=3HMiu{G&zkeNE@NWbZz@!_9h@R=A3QJBvRY=5m1Q5(q%VWJo<-mlvQ3ge9o*2ntZRVIqz9Cws8LydkMiRc5HL`(Uo4W&b+Km_l;le=*W1S2!T-ph{@d5k2Lcoq!Q$=gKqji80b=(gvU4wq~cum@?MF7m!3@YyshtCv?;aduf1;ueosQ7go#AO5&pUc95!0-Z&;qy_kfU=bMhiQ6nGodQBH(ZlCA<J3CP4<m3xL)}=aFc8B4*PIxf?u%w|vVX_Baq3f=c6rwae6=9uUs};k>GL0fQS!UzX^JW9UA=GovC`AU<3R9L<*vOD<mP;Z1u9G~$l4l7l=)wMh88sb+dGRhzRB$N(QHn#MDds79nJ=pZL)-!OZ(xpld>+)C5xcm&u2@Z@6gbm!qkiALftO@upA)ycF}$4xPq4B;h*}|wX9E|v0#YAnZ*$)I9USN4z=bw%F19+PG%$F|*?So*(oVO%TxtMg;Go6eF+iU#2NbOH_RS|yk;gA##<!2cO!)Yy+g+1Q4gf(Z3`XE%2_91Y(z@SVV(Za_PM{<y3m`2}B0%*-^g$xs<XEAQZHQ`xeH0@XBp$d1xRozPNgG{UKB76tcZ&T=8B?6{Y|&Kxuo~-WA-v?EF!Wx5T}_u@iCJ3uJOd@LW`wlW%i(AvB=R9_K*Yt$V2-&C5OqTpVI}KTWg3D+d$U%UOn^bae=e68uT5Z*AGyJa|Nd8rO+ZP)8gk747a7N@Jf#%ZkcN*wQ<}R%nn~o8hOP~=hnRa`xmY~=$=h^=H(%Ptb4WhQzC$$l5j_DfvR<->WhylF>q3RCB|c0i&(L9(;nLykChBzpt%W84D7Q5*;q;sUIe}<2$lR4J4JjG<>JNB7D=ymta~o_;0LiR=n<G{yhM?xbu8_wwcU1WSY3yl^{ytsxbi}Epc)AJ^&c95ON!PS>{(&N0&3;EfV71`)9c)u>^(aSgNdo(W!WreoOR;{azQCCG0(kd)Ub!;3CV1Ad3Qx?{W^XH{?AN4~<yo`Tuhj`Ghj1aJHeFUD^8hw7Xng2_;UCV1mpr6E<yRCWmHTC2nf33rtTc1QtP#CAMJlT_%)6|21${`cig8(k{QY#&UFPL0tBY;DtQ3c^#*W*s_>}O%@OBt0`Zz#`j>kn&Ni7@`X7(5^@rFW-*=02g%~NIDht%rL&TGVvsxfQ;!3V_@9TYk8XNN9818(<LL0o*}{{}*w$4JOl-m~T+CjD98{?15=<SHe4p_$p(O_j)MVpcT%Ym1cd1B}`)J4h2d!ns&;r}?QQq*4xwsV12I9>U)KMT)I@T#gSATY<?we5VEf&gqG|1+}@%z%<9-`A1LXsKS-+P^pw?_Pmkdi2s87S6J2pt*z5MQ0IN0*4HiPfAS<QM{Pw)s@15djQoKKqL8z+orOcz?xMKQv-=4K8h&BZ7jjQzdCTWZB=WP5EL`(uE4hYeO*GJQ&7;W(s$*hK2l%-2nnwaJC(O{AoY=!X^69z~KIpr!-|V2^Dt}d<`vypk*jS#n+IQqeuaQH|?F>#d!8gO)nBwoE?+Wf?Q-%UOW#v?wwBy|2r3Pd2e<jZ*+4EOd$OQ+)U1|JVQ^jzDt`>1FUZ`!X_O@e!x6m`0DWrt883N%2U4FTMXCE~6i;Q}O2UBWN*oeUJ<uA=IFL_{LV_f~03nbM}q$dl3N?_EKLBB_@<!?4RwB=gLH5%4$R!p42B6Ch_)p^gzQ@6M22LJ_oMV<UBjw7QE1Ir}KrbDpEtxFMO4Re-N8?_4h;(c7aE^BA#GsaCm?vqll5Rq604gDusz|8F`iX(x1t-&S_EG7I;_p4;eSXQ|-cRSIPz!K%dcvn&xu$`huJQt#?VGUQ)XeShMJeBWDSxFGmjZVmkTlXIW|9XQbIHc;IuOuYaYgXI{UZX$~{9{hnU*RS_t!|&|H$cj`eGFv%B*FM9Nz|QuMl)=6K-p?pbJ^DK^K-@COCkII?cU7?z?wr#*5h{^m+DccyH9}0)2E#~5Zu|MBDO*K&G0nk<wM3nQ3-i-fR_EW{}`|=#!9Gsvp~+lAt{Xb6%TF>sl+`QvA>+IY&-fPFuV4n*CYIStmU)rUfV5Y=y1m*1v@!Zs}yfY<|xp0!&zK&Y-p^9pKlo2g*qtI5bOg}IYr6x#y|k6+^SSlccl!?t?Fav6;)O7sovd*IzsW=m^UDu*16F0XKK#p`$c`V!_{>bF+;`+op<H2U*UXAyd8a*XLab}qNX`WFXBi{*}y{POFWnSzf&4C9^DJ=ozwvdLg>?{t=%9Nx3p>#dY4caGsP-=2r!tXN(PlYgcx5|9;;e<`1@en`5Q@a!qcg<S5(lsPc~V^_Y|T5BHr+-4?x`T0PY=LlOV?(&4bgKwOE_7A5x)5wgn$_SKmCJ(1+;D<NN=gN<-cKng(9jgvE0k@mWmY^{}Kw@MdJSh!ALQ$S5p^00jB1pe*9t++B%CSP*-Nn2)fSFiN;{AP~S>(f4L&BWuTL)-1>EqSJVicGvcytV(ksbJMlWfWq|2EF*kCHvz2B`3-ARe_3W)iAl=YR?VI5r7ai7V?f0GM2}<}w0&y1WyB3V9s7RG6qVDRkxkS`5qwJVFqxo0eImVcqY?;a6-mVCx?Z>!y@Q2gY72IZy-$MtP1usLP<~S>Cql8u^6k`(O#uIm52PfbkRkI_J>&B(%xcJt)u76pYfqK<AZQ!o4UrADZC23fur{ufw+&~4*@U`b=7cH08@|9h_A)Rd6ks$(9Uh_ksSXyU6s<!pOuvUkKI_4GOqG>3a7V(DF1#{@LMF@p@rbaEjfE6udIeII;pG+){T`(NVma7h3>fKDfX)bT7?LjL)s?H@!SUX%D{UH`-CgjEX{SNbwQ-M|zjV<^zCEw4veG6D1L)7Az5Y5>qWO-;9NH=;$F9?{SFFmolAEADiS@LNE%iSATuu6c@OIEFluL@SF9Cusi$*6epiM%91XlW3=L|mxf_Wm^6WkPy7wH1TQ9-7<?V$IXw>n_n)$cwtC5tqZbp~1xl8oo`ZxF52tsZ0+xCX1AgN1~-k_o23U>Xzb2<!q&RWN0F9;ws|HIW8M=~0<79YM(UQ0gmD`GTQrLuE+d?Zs`(-RVP1Gc#0yV%(5{V#UOn|IE0JTx6;W+Ns?}9y&ZQK-V`pl7o3rT-+>QS=I0olbA|HI&~j4v!1Zr?$*l+4GQmZl-!TT^3##}{k4DC$msI)xOYw|2~&2Xv(^_sILC<B$rQX+I70iEa&AUb;_^$_8v?y+J~Nk}&RhW_*8TALr;C@#lBClXSScd&5aZF#AU57rf!XZXv|@CfPj}Jret-Eep*qiKGVT-v6k*|5hCIQ#iOn9jHm^`EN`qh1DSwQeKXd@ZZu-uPtYrt>Hi2MPxe=o2#v{fzMe>`2q6x@)>ILUy=Gn5Ry-UmM5|{FH+3qC2o-CzD;^)S354cZI(#p<FTs$T%gGJT^K;g3WUz7DC4UWX2`}UgNXK3}o3$lN|<FUFMc~#+qDuDJ`2sfwl;1$?C*myT*15sdzI5LgcwBmhqZUqod8Z{h|Bdmrs!ip^M!}v-!ofcXBuiF@EG%B_i1cF;>3RKllI5d20AqO5|Zp-yVOZ0kbB_{6Yf%O9Dg($*DmXMom7IDHHDVg0bsb%C+9>(0MYN~J3L_W4I1heL)wH$51fKD)%xgFpiCy17YHOyOXmeJb(61J_HtKk#clE9N`?0=GED9`+P$XdB4Qel-Lh{DzG3%3$4rKLeB2M+yosP$LlL0LAAuaEx9#0dDX5gvScJSt?r8lk<DzD{urxVL_D=*|oZwHYc7L{hF(aWY0NkpPfE*;C3AK#sugHK0cIH0=h)NAWlkwHW&6u)<nZ!1pF+Gvbl47tzgL9VXnN^!eL6k`9wD<oE{DkL8K7x|n(j6TIrLrMXm~pDU^0hUR?MCUiId@6BK%@nuBJ9ga7UgsX7Do*QirG~t*;L=K`H<9mRqkMc9W?|`l--#yC=S<e2yiMgZEAj2_UU$Mn-O--=hu!_YRi@;TFHSx{#Af=DUpq7QAWqrn9NWU-vd;Af5$k(7<u9+c@xn7`Xn+;<IMq32A0$oIx>m^GO{`;?|eH%mY`D&^b$<G15L8pMJ5vcimQ=f(M*TOxpcAex=RN}VJNcOzWGFd3PiyHSKX5OW6S;t`Id*F^<Xa=hb2IW+7Sb>6sl)0_Sm9yT!ODHf*)D>ND=qmbYw+KFt{A~cFaW~O^rOb@~e{)OW!!a_)-|zL4t%py5&*I&?qud{QX8$KDMW7jG@iQQj1gCF3dCUYBNCS{`&W^Nf+_NlnVx@ie_71)s9^)RM!opnbW3V`Hrg>?O8_-L6+pM(E-xt=vH*;t6@J?*-&}GC}>O+1W(uHEj2axz2#%r1F<2%*~${@4yT;qpvxkNPWN_K_!?leI|lw=|z-w(EW6vt|c=CdPS0DFVwkjDcNz{C;iC$gTBR?jZ<+p~exuAu$_1K+aOr*G8b8(V##(r;2eP$&UalOzgQ6ycw#htbg?Burcz|1&?Un3<xBFjiL`Cav4c_tc2aTF62S8v+R1;aWgr>=+D-m=UQg3Nyq>X^j1mmId*KGhV8MQ)R$W6>0vA{tpEpc0OHYDBJN_Pl4>%GQS2X6#UBuIxvVF8E;Yu7Gi(92{|Yk7@sTy>;2izIr8Awwm-!uWa!f9ZsTR5KnOGihz%~2-OS4P0}qX3gK{&hIC^sUn)pG>Z=7=TGfe#PMdDMyQ-qsosqWD7R3!@MWbR)H=)iF8Chh&gw1GpW)Krx0`HY0-sM;GvsELuDg4XiLC^hiL0NPB1mASL&99I=>g><x0#JosZ`*XK6W$wE54=Bx}_}W))=0xx#WS6TLICP|s+8mpenA5mhHn|**Zl1y)W3r;|;n}X8Xvi|`lLc)}ctf*07~`Q@rk9I);<o}Pt4n0vAt;|)E&IE5#fxmD@0|N8&38bs9lMwgL8ATb5ou(V+Op4%A?;H3X_73c8_}?J_%6nTH1u~DFXLF+U&@SQ;CxsIwxcB{wW}eGp!Ev6dpXR;JCcxT(MoWGtanPH)Hs`Dr9vR%F0ohl+>jkK=fXZ|1<$~I0zQj#Axd~Ei~+<iU^A3T<5Ftb=a`B+O|IJ-TvIUWi`G(n#Ex9<Wu}+pwsMkXr6r}ZL7c7=Epo<_FyRP{_;XyGM0Eu|<`JP_G<N)W+~&;F2V-T%NED&y)rb&oAL$$+XOfd#ehg?)#UQ=}9m-~&po^eLLAi9pj+JU}0{<!V5Asa%$&p(C^c%<lKn)D9U=3M=;XTh(-qQD{*fq03F7hAw->cU(VADtw9Kr|BKemnaOnCSYjX-GvTJi}xJ?j&{?Y0NFWX1VwO;&3y9nPwb6Fw{t{$K!Ex0cTQsfwl3yUuE>h}{P*q-%*+f??`TB7Cj^SZ$#xWL3>3wJz0KP*Yq2pF*2XDWQ`hpZ4J{j!Pi1j!DFxPcmWGj*`_0kLs%juY6-YLfe>7Yl;Hu=?1%^{Q8kjV4Z+@cPU%^6Y56-aPiG&Nl725tFw!={_~kwvL+h)5q>w<j%Wl8?3=G&E@J;#=R4^E)gcMj>}7(P8lLt~G^b~5I5*T6_rO@5lYDXh!l;ugJZ(U%mvzs#Ch;7a8Q!5K&kDGS8{3t{r`EH8tza<rhtny?ubLxCWZ7Q~%j!a?b84keUf85;ReG3$IN$`NT`rwkjnqD3C~TPLaB}oV+R&A8YGMTKx#Gs{*<<5fqA7r`=r13<rZPHC(IhFQ^4znUgIn&q=*PP?-diR<S<ApyBANr84|Jc72dY4JSg?DTAF?E^uIKh@-X`~KPT_P$5Yk1Y#s<QK)SR4r1o2;SB3pH=mkF6>;m#yV1~HWzO}V@%ik#}`3VNpnYSvK`9mR-%aF51cAk-A@YKv<{7voOh750q{yC>K6qR6XyT&pTDOLig%t;Hvz6)O9YUwUl%DTOFVoS~m#(q&+Sal`j&?xj)VV}CjD-U4t&q~?!>^g;Kt{kI3So{U*-o3cy_zl7+Q_UiFRciasAx%Je8ULJ6l#ovi)5}W84$W@rv#T=9I_7fTgJ<N~N2%2(U0hz~fl6+Ee6%fB*fyJ3Rks=)PAXa!EApo2f{jI^4(>;whn&tKa%mEj~S%4X1a>eH@PCJqODTWE&7e4z6xM)MHRfQ=4c}MX~wBi(%Q#D|>)5RKq;GoicX^)qnzj!tkw4qv*Jwm%LjCNl4x|k~yVD)M?cq5D?c85q#*?pgJNVZD#%6|vr^0BvZ-X&AuL#LDDsYZE{XiUa{iuexy!%PR*d3BY0oFu;na~3_RmMavJK=aj`jy?=bc0Y+Vv9@5I1|4$wh;m%(<$eD35n`=o(CMx(LGgkfkl!CNwPO(=jsDs>Ios9kuxW6^oej;J?vNZxVJ98qhB%y;*1a%9a>&Tky3atZyS;~u-ABjty1MRX+Ir5M#)f$$9&TYR@NRXj`$gs0Fj7)!R8!=FNt-=!-LW&*&UD#*2)2U+;ss0dBv(i-mxl7QiE^sf>_|}_L-ucwPhYl->u=TYs+}(7T?y%xDTZHq@gy)WK=QG|Jn+dj8jVS<KtvK!4yYo+?)(J_cWP0B#2aA*lum6xC=X^M%_)n?NS}MqFE5>F`&2MpaUPeIBSsXPHP_<H1z=9s*xTL1jB1neP`?=ToWymB*|mZuYxW7eXwdD+pq5$o-W3wG&ujHzE3CU-AhYGVF~tiGC^v)!RXw&-2HT!b%6x`}#nfSc<BoC%aY`lPD260*$VpVAOg)EMSdw+D;G_0m=q%oKry%E}I#n8kf>M`d@T8Nlw;Mc#2nXUFKIX+<zZlN=eI0~kEWl2-0(z}C-;-!i0TVbrdM@)m4$bbBj-DNX+@^Z6BFaQ^Kf?8c9&ZP}UM#X)M{@z?^rxEBhwPc%XcUsl^ubfn;uS?6oIkIw)ZQ5}A@FOPFi?XS0?=kRAl|n1wqU~-VxVod>#Yhi!%zZg&B20)p)8-SLu4=BBn716P=LiQ_8{tEe|V*FyBk*v7Sl+(WAi9uzNWC^f6a#)75|z~MRXh0%=Ncca;3OAVDD|Bh8M0hY;s3`1R!(aE`|E(U@9|uwdwuepf#X+d9yN`E`P}d4b?qeK(FQ&=ZfGRP1<H>{DH?Cqs^y_T}S&m0tV*e1I-_a$3;ZjW^u@=#s)h~B0?jWu-eJyz(qGo$?Jk23VAj!f~|X^m5!}F9nSN<<!%f;?%Zfc-t9KRU|A<{^z2k{dSjU-0Ta#)uiFPwJ?CdoXzWI8draw<bbB2z-8DvNUu@uyWa8)Gqz{hN$BUhRTuP1HTy$pH1aei`1!P=D7TWLNpa%Y&<6^)WJyJLB6t^)hPbofjIU3t3O&C*Z*&yA&Pk^4hDy`I^o{=g3u;aP?Y$ORN6_28~UW#mXqanKt*pkdkPrNT75IauN13w8UW~4C1R8RXVvT)c&mEsi*ycyus)JC2<I&uq%mwSMMBqR`6vH*g!VDl*Po|hyM*Zn<+R326*u`G$5+Pe{HVO0nPL569Qa5ziWwb}ajAMr&n84E5RP^XINH$vl9Q<*LLjGVL5^R(4h&gEZO;)bNM&^>G{Xy83l;1a=f15S6pixK!B6f>YPt4zw@)^Y)QpB{ksY(9Ur3b4L<E21#8Cz4NccS2i?Vp|t6Rn{pkE+t$%Hq=$zk*=<H`19)Hogyd*<Z{|C$tqmcMHzARZc`WXaTTzSfGVuE4Rk|mug!dTPu`ulEc_w@gn+RjwgaYT>92hUDV63aM1Mr0@mC@G3kGL4WiKk7Fc|g6MXC6`t!*J^FL&Mxv_c^SDF<2rcBt(mD7lncS9H&{=7gTxw_wQyjW#^ck!GCsNiMZ?N2_zDW=Q8lbRQD2|M4t7RN%XB{Pklo<Z=Ie2h<~Vqv6V%c%$`WcmOJ=WRIh!fJdskjc<*G=i)fKZ^E)I<MFYc45B2nAu$j)er+&?QaUJgWgK@uE~yu+cv~0?wc*-nFq(a9Lg8C$Zdp+Z=bugo*uJ&FpDz;NZ4+C!p~Cz9$XRx6L?omF7jfLl)UlWNf2lf9G{GkI$eHZ~i(Xb0HzUle?;wZSLb>*<tVV}5F;O(PFeZ`=Kwf_NZvMMn=DM&YFf2_X-h8hHqkW7>-aKmgV56a-?H!;1jXiJ?5ZDjF#6#JGMT_Kxrk0on$p^cc+qdsJ+%YotdHvpr;A!swGh$u@k<pJx#sINuC-85OhXS3HX@L0G_^^tx!19Yg?lqWhPAGPXu~O`l`%VS_z`P`j9A%g;Ye_29)iq3#(b0JDIf=<CtkExUFS&%b%@zM4dz}-I7|d7|$Km}qj~pqSC1vHW_00lU_Pj8=f`TWgVJh(6d)b@zM%GOaH%BF0NjJ&>*}Xt-H3?8}bMwmR!yh}TAMWEXG=cA4D7=MJ_!%58u(c`r#B|+hix?$etJ0{|Fl38R7^d0a>Xf44!+3+^;IHr(4-JChg#(chK;Q>2mmlgu3&1`rDS8E2zV}C=B7*&$1_0h2K}`W%Ed*)^%`ZRTZm8OD8OHe_zntj@>fpkJcxq|PW4f+u`nN`pY2PX{*k4rUi0;Npe^se(Wq0?^NN-7-G=h<VF~)F+;TQG--vaLfUR9OGbZ<0oU@ld~R^=#&FmI~v=RVouVlWxb6LhUb5fOw))C^(nm$B&JLCQ|Yc~v#Yb)4h1VXti>8V?-=bpTwJ{d%gvA=q03k$5TI&}>x~JieB<w8u$NeZhSF?0oThu7|s-A`ZX;4yX+v?(!E8+$j~2+c$diTq>8%m#(Vn{8GBy4hP+_T$qKN<joFYSO9hSFlt<@Wr59Yu{6=t)1zS9uC!L$GGk`k>nPsvz`@a7eWvPosJe3Xr+W;CK`}tx+peWA10K#TSqzlEI;X(4I%y}4P1%^%O_S?twyq~FjCAVISnpZm9@leyNq&coYh^5@)fP-=H2>6?Ljw|hvZ&k5913r$n79*HX*6bo7VTW<U5&=<FucstsE>7dl}m?Pkc(uo&O6j~I<DUi_B1NFmPO|PjdKXTPO-=*1TsJ>V$vu)!T>761&TkQLxdxMt@qNbNRdXo918pn3<Plaa1XFRK*gAPi3$HB^F6GADdegVg0Za5!?_&G)2NPR6DqM~aqq-oSsG21xez1`AB~2~;Z%S)L<#vGb>L<Qrn#*(iMs4GbOsJN2?i%|77ORf&D~gN6tY!fzjVBp4+@LvUX*n;<$}ZjJy}R+_)*3Sj&v#UGfqacpjVibUqaf8bAHFgG%}>b*mHTK5MbiTRzFFvc1p6h(qnl%(#q!iV4aWhbke0M#B)cTr{m+Vl()a6tngjTmT6LHNxCt%bf&fFxodJ>37uQ-i{*M!ldcf6?x;CFL^V3(uZqRHqR(Hf3&(}yiZ0EqDHD-o0lF&+_I~f0e9WkKRmSO^eLa=BMSU$OF5-`*09Y{qN5yYGD*!#B(f#33@38N=>A&48eORTWkF5!HKWyP2dXrA}F^>F8bgh{~9G^-i$M*1`CUEc&HG38!<?H#mFTzn-WS(zX&#11oc1b#G86o~f$LfcYbRRk}2%;u_Pe1zK(O7VrxjhYGeqG_!7H%lhX^xxt*M@!<T;WIe8IYWFQt?utpJl62vp$sd-EH+E)^#aNzaKx{bjVd&>5ihfo#Kg_C@K`1GMBm$6q-VzRQc0~`1-5elMLOvy(DeVtya-Q<s=!C@Nv708HT8PMJP<S;ws%<p<F6H0N1*piiY*>sRt=b3Ib4XdR}o8VmKAAUI2XbhBz3MrO{Zff^nxeC*?4v3DUE;%Hz=Y`rd0H+DuSzki)5vv5{;fItRE57z#}Ug>osHY7Ri-!>~Zf_#uj$CQJbrHXbSw6O(2R$Ngkb%#8nvc<Iz#6r81LOkWtx<SyLKGLa0$rLaPl$({5_#<DcKT>MtYpk?r%x_H?$nrp<P3lAF_Rb}anZVB2b-+VtGq!GeeJ0AKUeAdDVr<Cqai9g@h7@te&QBGimFV={kyt5M<?VG6a{mBa7{-nq{iIivO&lqKWcE+#uy`7aZA)jPYC2=B32dSeG6Zp^47$vp7XesUzUg?|EXC*XJIiG%Y^G!hcP+E#)GAaGHbv~cZNlBSRIHj#W-Ts?A$&3?qK8KWuXeAPMzWM0;j8Dq?@t=RhORAli#7B`l8Q;>cZz)njPFU#bgwy@O_nvzxU6o9xq)r}1+BqSgJ_@6qpp{DGODUz#cXL8g-#_=_KML)f6B#kFR^m>dj4wh`C+d3}tNb_tpYsT1jnTy}Nv^0yhYw0x0^KB{ClX4kyDvXzBu+AE&LLb0x<uWI`K#BQdH^=v4B2$|w5h;Q)T8=RA6(_5)MIArZZ1by-}Guf+bqV7aio?t{atLmo}MmQ7MB0i!4@60+OiEHvHZ;Ki>Y)rP*3W4jW{6IIfNUBi*Q^@q8n-c$Rgc_jYfrwLDF2y*SgG`)viXSQEcg4(RHw{Dya<=XL`)65Tv=tvJhQoVStJI#n0zr{C+Q~a^b%`^4|QSMMk^0cr7w`vdZ+3j_+zXHtN;L8V;>%&;TzkE*#@gV*cnppHCWRgq5o|0!2azB9uT$z|oo{j_Ql1cw!C)&?K5}$L0yDDgcX$MO9f6(!>=A88EXvWGeRq)G}J?`pU)Zqk?f=%)Pj=sw;-23cC;?4H=wk5ci|P7B!*f22_8bL3c$3=;8upRZ!ZW<kpn}KAc-^ldD)(h|>|`+^O=FN~>^p<c6ev-#UF8yADK|#d0qf_+fcQrxF59bci!Lls??c*|f|<TKvxRUyb`8YZ>luw+e7zZ@$%!R%accZ?i_|6H+<t&k5V5XPoiT$j=x_rN>t@&%)S&f#|pySJ9IOXx*xM0E{xgR9(WTx{3)LE{#VcYgF+x|AiyJg_Ykg?t(1}s&Y-p@TB7x9Xgi&eu)#l`9GudZW$|deqY_`wZ)c+m172jRR>`~-aXqER)q!P_*_K?yuold91cgL$+&Phk$Owdc<(bjzDw5tRt*`QKXvmT^%6gvA1dh51#iAsA2Y&42xG<RreJ7Y)=l8h5X0qERVoqXrq$hb%(^lDU+OhFwg#J$jg1Z3pp)0V%oBR!4dO;z!-5e#-h)9zs0c}=NZ4BFLLpc3T+aj!UPH{1fBqtx{~-*8LeypAVR+pSzD9ky|Mwhof7cE5=dq1;S?4x7t|T3(+pUcW!n+as;ij)DT?MPncP}$EUg`N&?Q{_5&0WOm>!k6m<`*F{tgTxIUChrJOK%w0v@T{#THSno*mQjuTOIA<#z?ax^48V-8oi5*H4MYpz0>H}vM8JQy1q@f_T7g|!xp$KHp#}I{0VusFVW>R-1xHQm7`g=@8l_GqaZGfZTyspG#rpMN%A$P!}h#2#%iR+%M9C_7Y7w-92-v#jtH{{V|E-?8(mF^gF(bobF)YRpYG@4c`X;|PE4|T)bE43AD91wF^k0ExC#{(4H_OKG(1RD5)1DAUC!sAk~;V4+&TQayA%@$a4K(J4giBdaPnpXEFpPTVle{vFNlEadA^JhI%PfuChIsqaxsu;7}#(<`Z2&DBa3n=<+r4IeH7L@=Zg{+#tHpcDVJxg!*EWCoWKVs{Gcd?lCcOS;KTZHs@R_gzYWbdG|yno>a_Igh3)!hM!aP=vj4JRzMG#*USnGGcgJBLTRxkRU0j?NB~J!be4U4NOo34YjUcU!JRwGEm&BAuAJAV>AsjCl=lpLSLKkGUoZd8XI9=gzIBx@HLRv<IR0dZU*<h`P2^=b>YaVJI*-RVFMum*drBiSfl0NFL);JbNbu=0b)z2|6g8o6E&-M9G9(L@pI;@*4Qtt^G4pVin!|3a=?gv9x0dXna>zS=R94bED>D*4K;vj;qKyaX|2Ozi*fyC_yNp&R}s;i+ZKAw9SL;#-2=Xy%+^Ci7V5ZkV`&U)c`;V7ri*Ir?uwO;D&lT)IbUWp5mNk{*HL2U0bvY}q43R|S~A@;ZW3qYPVw+(;#tw4+yJ3ms$l;g|TJgS9dz`#Z>X?+s|*BCK`8pM_LyttSf5zQUo#i5YS+J6@(mtd`z2F32tzUfzJIx)fFl+R>B@wr>^)S>l;hPD1{qoc!7p6Wc!9OND!HM<~Pv<??d>e$STdFu!*4gwb*9WM);jT0exTv#qh9GsCX7Z?2z!m)usHnPSd<i^Wegot7S6&OlKJz6S8tTz|kK5Q4&ix1+okv`OuqL1h^TmAPH^;)y%{_1qG0SeyqX<dV$j!uvRakXAOI%pkNVA+>wvB>0}&{~(sUHY|!d6)fLhnSJkqc3K9!z9v#=zO{^Q-$%<w^WLK@1^zxfk4y22P2^Q^K$Iyu$-Kb%xNjHCnN>jJ4xs!2EmT8I7_L3W{u`5D+*eTMib%}Es1A8r}Ur3_*K4if6+ybUF}clZmXnFLP=+Y5XwqlcBF3kW992(K`yMuQ1{sHSf*JAvZz<bWh4HME!(J$MwM%S46kOalsLMn0RSLKvp@hG9urB#@n|p-N#i)r#66?qHIxuy>Eoh4p^$$F9_OY_wiv!P9>JOgB~dhi5I`X|*4w5~e<*(KrX_MI6dYL<boTu99pNSveD&e*P}ID^O`5-;bU!&FQ{`;Mg_9!<l<&MOa1`Jp4Okh(w!btB;9<`&Tg~YR&C0p*N!h0wcNT8kP(x^QGR&^X@ILCt)q1GeRQxA4?!si_;&0l8w(>RmuYm2Ta2KBRQsIVZX$g#+bf_<pm6-3TxMe&sUsA$JQX8a!XkEjrOUxxg&h*QigCHcjFBNtFT(;G@85&MTb5GUGj@a$hA&A+i`F3y1N3kH2=Cp4!z!d0_X;Y~q6u=?7pM?<zY-n7zom_CO0`?njFXBV5r+D-sB7ZuvZmEIi!NFS;da!a$o^fpZ#o^39Jhqnxf6{)Xn3;@%or_fjaRq0UWkKRMciG7U1Zn6j8r<MTNGs2@SS;^;q%Rvsz(B<8xu<4p8v(!^dTawS$5DPz7RT6tNX9X4u~l=sR=((&#_X3ag0)}oPsGo427lK6s$R5hFdnG-tWH|yxjtPidgNUS3JpHkIsnpx!hM+`*vaQ1ZiNsm5;pheFDO&i(B9rsKe#j(_=ewdac=xw^>}WM5e5(gg!w%@aoyhC;C5}iagt)#o!a#IwE8;wEpcxYVM=Bl3;*Ucfvlm*O&8MjQ2*f_5y1+DMD!Pk=|C;hA1}?S7~}CyN^53?qWg_X1{~|u4#k}Ivg(ko`*TbE0-&B33aP^fMeKhuNIE$blGclop^z4#qmULCq>vU%|L^Tdeh0FynTd|}w&*NTUIF#RK{8TzVQEOcox1fQgYq^A0?v_x`5*@~E7*v+^TF{GyYNESFX-)+Li$Qvb|v<zAkykYps=W99g%_)-k)01c8kq}EET=9t<i1k3<1gYqg!Opsy3->x&5A9xYYFa(r~SNn@3Xm8RNe0H5{9C5H_a4ugJVN0Z26hbo9b{kqRI8;G8Yob(b$h7PPmQk?1k<7kpy2lz|S-D=ji@e~+Y=Rti)BWs~kyxe4OC(WjFac^G4Z>js|eCA^8zgzE6u%h)-~4kz_-K#^<2`3$6Q1yQ#dtRqATDe)mQOVVy`PD_+_H0mT`wX#qe*>Y0ht=a*sDWIvf7x;%oNWc;ON6#Dg&bI<)FAD|eD-byG3*zXAoI08$CvJ~~khIl`z5lhlH?B%-9Oz-+8Sxmca*}hv162t;o}^F9&22i|WqL^;nuo^hGtnKxQ2qO?vl>Q1eUw!D`_7Qwl9n1w<H$a0F`@>^ydIh?Iv_kijaa+@C8T%A-S#;+wHGaF$*thI$}u0dMGh?L%0Sr_vm5oEhc@7wOYhk~-5GjR12L3@5IN8S2yI5fgCqJRl$W$L2;3UN>ojhJguh6frgsz<iS=|WtQmM<)d8j}@G}6Su=c7n%2hrBd|ysV)T3aOy+SFL=q`4E*skA(ic+WK4u}<szd+|qjR0{TOO+CshSU|R)V8GsLhdq(gy@(Bi-*S?@51t2;(}qpaByt|D^3E1xNi_Q*EU|HC%76~8=l04m#dBD9O4V=gKY>G6H*Q#0wRJypKgQ@lE+9d*qM0T1TN;e6{(pU``SBXU$LXWxdVMYYs?o}DKCs!-M?4H3u>B>SbwFzn`+WDK$ZGHZW~FPTm|MYh7*LXD|SNzOvqaH#f&Wg+0X?p-S7$$i7_ddP9V27>bE4mLT36;Ei`_4m{DK4BeR(-3rn}YVK0hH8vED_+$NH_$x#p*MX}vf-xa-fe+gv8?gtVP)Rb}0+Ena+Hyy)kCIkJ^SObu4xff7{Wkg_)(!U&o@XZ(Z^T?6txzr{x)5%3wXAugQ3W#WZaM{&;oc!nqL5`g8FRGWnAY{Y(=w1Oeky!Y}!RW+z-HBrf67&Pz`|gJLw{cb^+OSL>Y^~=vo<0yT$v7q)+dtzH1ngjxQVYL+dVZ|V*!$hxP@n1agTcKgwNe9;=Dj0>t~2bKr5!tH^SX+8nTwQJs9}mzSGb{w45L%R`6~M@m>U&&2q_w)$@xJ&FHiv&T^hph(xNJBuvWW5{+F>`*;ZCCF0FW1=U9l?`iuY*+S@u_7+Mo;dLNlAVUy7cwe#I$6S2`i*H<v46g_iL-4vLDK$+agjLl_XF>KK09BvT)U|e?A?#UAe`={pQ{gcg$#>oOE1g<!|aDe9QeBZ3yO;9Bc?Qi0s`)0^8a%ucv&tx(_zo~R`#p}~)jH$|5w;sb+Wi6pAbV31QADqF3KV@Lf!wE&UjtS@nIGg`y!DoJoDxv2F&Y(huawI@};sgOX6xF_0N4mw*Yo+uDX>ihqb)IN227l^<1gHKDf;U^8IHg1IF_nfIve6AtFbIT2CO45R$~U&CwyiOFsz1*6&Ei%0#pl536}|E?#<W;00L~^OxZMi^XSHA7_ycG7L59@@*jm{Dc#nW^mM%l`HQ@*hte~yb2aA9k3AbDsXm=MS-0(qPw$~MK>>6rd>A5L-23Ll36v|SY7>0cw``|%TGo|+~!<x}jInj$eK&<3846dfUa6cyD{hV0B7Kfja$O-;Xj<DZarh`FSQ~XF{%tZiJ=EhooT>VzxkT6OpF?nMy^|bMz!lW;a?}l-C<AGKlVhgWdvjTH#6fb!2XrYgjcj-8GBY!G}M9?*Zx#4=q{s4tHH?L^%7aus<n^2!%SB#$-PP<F}5fU0!4B<!0V2%^=7i7JWrRLA{;_KAu9Hbx|V({D=D>6ml1o88)lOC)b63aFtz+&*X`oS=|T{EZNqWCM8am^YCn@b`e@#>#jktJK(6C==@hR%a0tf+iBAm@#9!s5w2Q6d&Nb@M^{jp8)vVZz{~R6;4YAJf@CGQ06BGaw^isLq=sl)$AkRXu6nn<D`v7f?|$hF+LGbLV<WnnVm&BAc(O6$@Kh>9W)6!4oSm*Zos9<a5u}Dg8KqTH%R5dv;B?kJlKatC}qq?*M#Ru#~quuR%bw%X|wXTr-k>#Acw+Bcx6U(i@OwznN_OL@<&Sc9G3dC()eA+KF)eyEY0a0WZCtmIF9Xl%kQ&_`zXrT~QQ{G>l#e3?r=%$fpEF^o5?%$!%z+;iol;*TX`7RA{szM6gsXn{y>?o=(N<<4y?}S{pTS9#JM92)2@kc3r0+SC~PIkA~E~G+9!y5Dndye>DDPEYJPvdx7&M_$40R-HP2&aJ`d4{46;7(}4gYv8c{;#fj4N0~oCW2;pegArr#%Y_0B^EZg}A9B!MXS&@n%7m3U(fJ*JrKS%<AaIQhJlTaYmF?;mDvzmv9CGJqKrL2yF#@a=LP+b}_2n$GMJLD?u#Jfc7T5f+<bDRQ*Hf#7TpzR~f6ze>mM;pqsXJtTtU|Du2N@PkeV4)#9d<H2-@~Nk*btGFe=tuIPv<#FjjLdR;a@^alZ>%S9gEW%#UL>=uo!4!Nbuwa3vhN-&hMWc21XARZcQp^(;qu!CO>zugq;+~?n$zlFl?+?pUQYVtii|2sf>R=1J;$3dWr_w+4hIZcS6P`<z7TgN{gpNhZ9GXM6roQPDXJLY()8Bs71-bAjr4WZK$A3;tp<?Q3qh8rpT-p_z`xT0)qwNmsiAs5@<r@VK1=8>s`#~Iaw~!wXek5`;@F<{Yk&o?f{?dycR_A<1pji!L)K3*joZCLZi#lw24@Y)3GX>Knci78mxWm<j0dVJ<~Zo_Wft@dwlfb6yW5etVsNf#3{o`fiKjxhdBh$)XEt#$i=7d^;Uv&Nq)C=48O<-?t62$0qNp+Xk7kRjM5R^=iJf0WwT|cuxd{ufH{*LmQeGvc!AcUiLVJ(cs_C=a?)M0b93jJ!3uj|vIP{ADW&!Dzv;6T!@=kYzhLvc<*8GYgjX1X{_Fhf>l7-AZxj#_+n<Fn;`mFVEl*HqjWlXE^078zF!V+RGLXI02(~i#sTdrN0T~p>E_PUDX7j+|Cj`a-`c&!u*g}Rqil_I6QLX2~Z;HS*OOlo*ew{K8%W?iU{j_KUZw_h^SNO#k*AuWKEc*@|oRdTKU^ckcYR2#^EY65wyQHM%O?*}Z>YOLUPNp#2AE&_5lJ{>-V{vD#mnZgQ!WpG|pR&4F=<zpN&${A*leVgc<C!iz!i!(4a4}h;FX;Gda#@GKZnJK}wFsp#B+Ny`m_BrwxyVI=23xTkQj`Z)Nu1VBfaF$L{i=7a2nAL|vwuiaWT0gKJ6}aZ}{sO4Nq-@W8t*>6HphGYed$u*+uzYJ;6P3nCRO~@Nm~hp-*8>7)K6QS?M`*6GL`Dvyg{>b3lRO4)I>^=h=Yu*in;j(xXD@AUgFZdHZV{LC!-XLHN{0Oeg!uqk?Sjt`=4d;TFi1%?VI(V$ks%AAe%Q$%*-A{8;=BVvLMaL>ZB;f$FLC?$afz#|X6XU1FzQzGXqi_T$MVAOI3oZ~*G8-K&ZNwd-EwwQ8MjE{x)q23My8{;sd-YbiXaj!nd9K%NrnLw{l@~)A>}Ozgc%Apb&gbQY=ds+G4)1=wdubLQ^lKjS9};^O^Gz<;pkwTSy~xDjj9_UmqOx+Bw<YmGL>2?!Sa2zUbt!{Q46qu<7JNPB=Dw%BSp@u9oyI$q)?G7-QuCArW#EuF|DZn2IP|i$pgD_Zrq&8rW>|Y1Y#TiUs~{2U;|HjJB`xmNESG8<huh@aYhY$M}uO|>*eW75a2qCVXuX$7f{7oake4FRNIvnwkix%PQD$(LA^+6tte~atjdg8cJ89|!%rZo(0;^TWr3{e^oP0K?2l_MY=fk=AoN!CL-wYzmUf2?i&)v&26gQ47+@U_DJdS}>_UH}9SVpH!}9cI&^%vF@l)cbU($#_Ss`Glf(D83`?((rjCNd?&6}DZz_UlbFq*2Be}M{GL*=ZFKY{+D?s$g;JcAirWLLJ43)DR+JoM+9wx}MWlciG;(&T||qgzYo(;g6zBCY)B))*b$S0pff*I#pIBxtO3cP8G?z>Tb6<F3>AveJ`at$LSQvc}<pYiwY&$-+piGUNnn7m4G=BWH%t;Nh>fUh;whdEXtqd&QMvr*t7F{Qh+Op0kc&d~G^r;@bS$Jb!n?LE%iXKjwq`3#`fs@Si))_I~!-)RB*=hwwuklY?CPB-8NvqDlbt`<L082dwpF2Sa#MKE@`P$pqf{=pxo~gdn`ol5*K9BFfCTsDOg&Yc&5R+@?>)ZN`d2KHDm|qPv2t^PrRw%j0=;zOea*hAY6o2k#n%OilPa${~#T7Xu~ckTq_(9aFr!<sYue0Or?iH%d?LGV78UNU|3=9UNzV9l%Fb$PPZ~ext{K9HUc(mms~=0;<a09-jpq(8D!2xRW0;C89T|HcloN>aERZM)xB*2qnsAm()UTFEO!2O-z;v9zsr(2Y*;X=(p^n^d0V$ZG!IX1t{Tk$hcM~olUdedX)?vOgc=7ThK(q8^`NMKN7EZ%2f;o#bEyhR$oqyjK-O#odltxdI|bs<05uFT6B%5Bjuyp1men*<fv!_alCSFHGw6?Xq&OC@S1X!Zcm?vTB^>uko<VXlxGSSsB{|t)NRc~EZg$i9T>8yoTN2=toq3D>ru+B;aP)AgvW^CG^X&ej$$wydg@y}J%c8CWnDSu>`gyXfh8u59=ajm2iCNLxw^f86ot6`^Qryhhhn6pGzQab^f=mb6;8FONF?)hE60wK;_74$mm>mZc^R-8>I~!f%GA~9(y<L=OpaLgwO{B!Z2}%Jb!$WTszLucq+|Pm_*hy@T9h2(B$=Dq#B>P&W3xVkn?qYRYt#<Rt$0%&A=z5|N^x2Wl#yp~6|Ba@{UiP&{cp;%Ub-fMXPVJ892?3jo^NAK5b+KyRl)Wz41!H$!2tPMz~jKAfD43K<Rp>%3Yka&@ieM8*H^K15v#*V42i6qRb7Pl_Vc<Fav@||6Q+wg^r&uYm>4(z{v9`?t62~nCU(*yS$g_c;YJp?auz-RuOH`*!#Ie0Q)A|;*KVl*uw@o3#ZJuF(7y8h6Iu?XXy}IEdFLBA4&kjYOfzn(?;8A+o$TJ9UoDLzh}eo6+b^YAj8s4-J-fmSs^h>1Yl1GTj;e=b0D|l}`Y>-LT*Ub4CHr;hihjN)4}B|IJYoSD&}gk$!b3Rh)$_xfc_JYbR_D}C+=vXxXDoV_@b;v%AxwQrOO-!M%5wq`6oc6&A9mpq2{UQhw#{DIGvFTY_zJZe-}k7Ch*$9#)jG)!zK$yLTSGhLwWN?iaaFBmqxV)W+AjuRD-EPu2|s9r89;eK>od1fB-k8@w>aDl4%xn<uk=UZZ5?Jv1liEBRcS{z4f+APkQk?g--ipMp=m}JccVF|{+unw!Cs^U9V&4OoVg(-)4WbXTODv_@|k6h==@b>*+e?Hr&1<NQ3hx#BJ-FdMp<)(<7Q1^2t$xEwpt_-DQ(Dv<P*N{gKv>IDE7GTA=wMvL*lC*i^Q1mP7BNV!iDLVzPDex)Ny8)9#3<7!Dn(mrUT^esVT%gBE0*Xxky0^nSHPHi@N?1wNeVl@`QTn2owSKvhG0`fdC;O-<UaGJT3<?Aeg16s|0Q%JX~JTjvcOrp|Tu2MW)T<q##i)ggoeljxGsGu!pZ17X#`dFhi{r>w1Hq>*>@iw2Ql-IRzU7A#dwQ^b`aErU|9eZtI|G$WWQIAyah)9ZFURv?+Sw+ba=)4!8tY<k3T`2$wIW^FiK2N$JG}-3#gMPFQiI>5$YnkMs1dn^LH-D`gvP?}7-chcA+A<U&*7GqM!{O&VPUh5pO<<!0k!arR_qrSWt^C<ZNl68<-qw$+4PVb4I6Q0}zjrEucT7<NEliB<m%%gK+-<Ye}Dc50Gxs}{8cNeE?7)Zn4J7<fZO-7`0Gh}eo(0|P_67q;?;RuvNz`4Yd~kyG$;;P<S857#CFH1+y?jscmINw_REyqInb;h?4w9IDNwKW0A_o0nTy>B^ehEC-p84Hae9BW+o#1Z5{diFoXzTGbSDez$&(wOGQkf(oTFUbGxQfY^L3K&FW$Q@<H3y}|{B_9(SHDRtLaOWR<v=|N{G#Ua-04)I!kd=<mD1hzRdvMkl406`h>M(i;2t01OE)n+q!8K<yrBff3aR2Va2*bTNSlO@fXyX^`HW_(ykv<Uu|)Kc)IOqCbGgte<o1G6k#;lg0#C9gphp+tD8M`9)>$PE-*ah~w%9qP)kGadoLpg0_R(w(DbMpN#r_Z4Ce2qHYfFNJ=_c!x;df!6k;Y5Qj(6s&8KU>aJ$J_&(~TD%>RSvF+L6+vb$Zf%?BW35Qx|C3T@+UMcKx(EU(;`ONzwIX{7@uoC_!Kv93Q4+bJl6IRS^R656yC%m6X{cWf`80KwOwi|va6d;SeP7~#Y`km|yG0rjA6%o(`Bc2`6f`h+rQX=1us^pV>rR0Q)|+2HSY_*ujljEI$pjeVPc&y*4yuoyl>n`Ob5sj+3J^}r@l|XTP&swYv2&)HM?pxAH~V)7yase8BvE?E-4VrYpnArkdf_pIzeFRFbKdJ_s7KJrU15@jlUAyd+g;j3xv5!jQ27X2>jBQ;pkUB(oXXfTfG`GOW_q9D*vv8rH1(cwgZpMwR_DEFq6=FfIj!SaOKbyCXT<k&<F;1D9f`3cdi^fnxzTpm+DLvZ>Lg<)$wk54&Y;z|GwAV9g-1GTNJklCq?&G(hVJjmnfA?J=-Oy`J~7%6*;dd>@JbYC9r3i$CWp5|my?=J1J~%cfUKkoF7<Bh6jx`Mx0F<=Om}DY`DaC-=UzhIq(P*j2Q_gUFyIQW@>P~<<GvMcw0j^BA1FlJU=M4ptKjQ)Q#9M<?pxxIrn;0%a*Q-t$x4KUR{@!xG6J~3mR4?C97sDaTgCC*2#IEwRMIm(d*i@n_7nLI?{AcfvO(jl)CcdJC}nV`qM^t|6QW@>Hy&l=nG2IQN&iA`?7M%WX#c#CqHln)MmtcOb_8b0f9elKeT+)!6eIaT7FxAC&{H%m*25I?&*&v7@m1_iUau?Ei}Rs&Z3c@gR`i(ZvX{T{;)9Qt3u2hw5i8W^XeOIA+5Jw3K>+PA3WY{?XUun{$+lAggzjwQrslcZC_gB`J46ZhKt2>v<dl3WCe$lc*67=*jFGO%<`Q*7^WXvXjKa;tZ#<LFx)kpP&oT`bU^L3ba`Z83canj(jLrJ4<(rT|Gg=9Rj1Dt<<%}qOu98fSYxT?7rI4ilVG+*qhY)HWBIJ**$aC+#GtK~bXTnwx6ST#s8%UvMBDs0D@dPD_T>knRI(1UfwQaJe;nK|?wr$c_WWuD!7rr2QHR(K~T7em^G-}%5?~rbweBYuIpjimsCRD%Vge*xpS6R*@raAGT?J%ShsF<lC1x~UG%r~LYCI5yvsZdL8xN;qwMT(=XPp_Yi47`eSQiBEB$i5{nu3`-;$+FN%s{X_Z)Pu~XSmAa{SVwr!W^aN`P&{_G(E4}rQXO<JpoZsG%~8P@$O0v01D(r#9?GK|Y=lv&AZZBY^ohg5oW37Kn>t~XKSfd={{_JFoD>NggRoRYBYM8rNiVG?hI@3LqY*LIKn^7wvP=z{st?NLl0XwEz1NKU2EGlsQnPQ%(a%R2q9{!89Ks&7RAXLtC;{?4`ulC3<$FU;y7Y#BmTI>G`(F4Vx!ioG=0n*okGBX;;GWhdBnw%TMNmOL#7<JHT8|TKG3fxhJ-E~CCv~F2ObxoyWoz&OmA+$Qb~eUfp$S6Z)S3c;kZ4{^0aOY4#G?9%#lu@eFk=9D=#vF)JwSy&YP{HpahP}zI&o4r-!w9U8Zh&OorMiA6zbov8401NS6l$z%iiw27gF^RCH=AXmZQW-LYX+8!Ac%Nq|6zE?u-f%{=?UwwA3y9atuWBh4w^`TMs?C45~crh<*STgEQ$l^K0r8!5nG?xL-If^ZYfbn}E8}JuJQ)7B?K8PN-HUg=w$`WwR=&<sPSeH+Oxh7sIQbT^%QviZ%&}fc{XEgEmNoc-2b;#Ef_;<BtMeUfq$3J>C@tD-bY*;b(uDJy>6ODmWz+!u0UTk#T@Ctq@#>?$8~2&l*BvLK9b0dT*w%y9Cg?!VA-lS}DBi(#^(P0O*Q=I-tJmN?p0mz#1n@Yt&>~GY&TeS|#*<3g}@nh+m@@9Flo*IA0YSj6*&~;pICvpdMvAJVtsn^QCZVwb8$`_TvT4mWG=K;zVLe$qo*S+25Zq>hJ&GrhWw!5tXg`#Z6zB2*SbF0T?--JPC8~%qh~Vp8;_&Q4IkLwx|$`P*r&;n_ve~Et_t-;Ukj3_yLwsxHt58*-=SW(a~x5-I9feqP3=U>6*=2iWTpHjhX(9YO(~nBBXamTfoWiR(uwn#;m62=Kp>O0_-T2gsV0^yoNsMGw}*jZ!UkICR0}T!tPGz6ze9psK9NgZw_shbxd(HfFoGXs#D7r2f3big3t!2<*XaafJk_c)_9rf0?PeL2uSxrZzZpKNy93S1kbNxI26e|Yn~ZLTf_-!>2)@n!h%~LW^<<7KatwpG+AIy8IR4d`9Jz>@%dfaiSV{5#^5ncvG+(S&TEwT7L+p&+XIcuQSfs35$MJ%52)q|EAAveL&k_kZN5rTF{I$9GqA)YBZuZMYp$BquW-I0DytcbLyx8}$f}+MbP&R)<Q!zltPSH{=Vj`T=npK7?kgf#yRM_{glvOj;vmYGK!p9UoijaDdrnV*%+%5R00*yQl7N5Ze1$)q-Lrx!?;*jLR+~FtHi@W*dmdy3*}8#?wcXtSS$;=wK$=bscF!M!V)MC>gX|=ti!s|=`+)4^Z}#zH9MiYYf`R4sZTHUH-dy9-aAt6X_a)D9zsoHBlQJ8wQ?S5&Z7BlIo$am1$%Z6a^z}gmNM*zhDD(BK3vv=U2}KX!?Umyjr8UbVFk)|jo+Pqi2}d+9h)qE&zz=RVXSud!%SCC853zOSpa8nAn@QWGJ`02m^3p(ME?!Ai%@pn6^eZ$$$&bp3t%L=&qjfj1@Bzl2I{fY}jjK-FBxVuF@v;+$+yJ*E_KCS1n;mL%f%Eemw>iLZf+!XBaC<HRWUzKhs{mqqRVkzCRQr22+@LKk<ruV%>U4BFKZmwVfqlu;GO8Q|6B)RnBlCE}Q9O>}rIL6}U~3xH8lu4UmPbOBnPPi^68{lHRv6x;@H}P7DT0Guegai3nBbNeVq1|(=+K%-Jt-Sd^PR+W$fAI36CyCjWXqasKo&Ke5>gHkmN#t8=JiLg;72yM7}j9U0t<4Z&zS31*IDXEj&{*xJ6OPuD**fBECj1G(Kp`MDR+Y(NHZ?>d|I{YQa3|YOIwg?+|GQ6)dXFM=Mn}d-V2HkvP0!T<UO>QXPNQ3+q}qNp*Td7e~y{+6?_Er>cxTtMjPQr1i_V~NkVeN2xgku&j&!k&%xAwM#?nM7EB+`P`r<g>E7C;v(tjqnAKreB1pWy0~;cN*SLzyQd>ZCU!Cq%oxH5a?^(AGPkdcnSO-A3vPmm?A|Tj(Q5ws!EKXjdGSeNHuL$Nd#InvYpE{!v1RO5YB9b*W&F(>Q`uNFfiRHUN;z`6OK?ZA{81}OkH`T2m^(Ar_BK9MSTpt|b#dz`<y((!{y$2iqq;w5JrCt$m;0fea2xeDTDQVLt{%^}$K3s-n7Qo_nT_5srfjN2QV2o2eDzmI3Ki0;v$^{M)2mTBd+clLM*jH4MKvy)QxPhu&R~BY3LCR?!1>TA5aYT*qRij8>J7>zJA?X-X8Xc09Tmt9j1jy}BsdQjw7|oc?CMVw_Dz|!(7J?$0oxen?eW`);S!YshKW(DeQ7~bOw^%HZNJJ%XMouH&RwO<&OT?bY6pkv%z*ox=-BC3LgIB?I)bSYg%W9YzqkOzgC{RB5YFHH1U5Drqi$?&}!`pVqv_Kj<&<EKJ2Oi-Uu1*6Ljg1}JA^We2f&0b=v_P%J0~R?s)G>x2GtD?v6BK)*emvs3sQ}$n-%<q?J@gn3;x1Kjs`{9p$yuttD`o`>!gcRvANhZ$m=wY;3BnzkJ5?Xntun@1fp$r95VN-HoG{!~5ANhdH(;^5eY_S}Ppj(BrR9%HQ21q=S8Zg3!Uf=ATA%lc3Rb@C#Em`nWWq)Mc_hOgVbv78j-Ib{0FZ^gq7#_K4(z72D<p<<PzVxjb#79;wv#%(;X4HBx+mB2QKDn=Z>p@w(u#`l<t^0B2PByB413O3dBI8%K=yW#UrgLOmhm{*nfe<Rr+^RWtox}1(N#uhJ>1)!Yc$4ArnZpqEP;>p1tuVpI;%M}{XeH!YywG?I89;|)KHdz@RwcJuTvQ3(Y|=Ud64^^yQ)A;0MWy8KNojy5I2m4;U&F{^d;NAtRTaHHgCjvZA9kPjODF^@q}z4o^C`6V9b@);0sCHV|;Ga6oJ$p6146J69AlIU<h7R=}?uw*qen+{01nadhEF8603SC`}Z0ap?3crv8!I}2$g!(j*>!N^?_WFDUsG?OW|9w8}}D;j<H{Dwv-~_mkjqDIh?4aSFoDFiJ+tsa<@?uF>a^?%D_n~fjc_DTGX*_{<%u^Ikk%Sa?Pz7N^sI#Muqv(^A7Dp=?+C_nBHsOGU7j_gbTZxNiO%5BT|TAXC>!eZkrCrG3QuZd^JShlG~9E7f4-0lWxE0NLBcE4gSeUUcd!1is>R!F}xBdDwc><&U3L&HuE<41t&(^W|}45Tnmq1ayOX_c5y`Ado&Sv06r)w!+^zRNonm@WA^e>%qeM&VcV|52$RoXcV1n+no0?j&R<O5yrZlQZkS1=i*pMRhuJR&$ntJ=LpcNz8DY<};tv#e*&b~x-(@9g-(f#N2L5t!szF~0gRc)4QzH#t4s*r=2`9((UecRDNcvz5LKO-_%lBs~2K8OHWNbjP0GM>UZ10?TmpL1t8wplV&!9=_nr2|7zK^o(KLnH{oYL|#*P{qAhSor5jQRuVf{Nr?+A-oa`uU6<$LYOgMi{rITvRHg>mg?jY{#)n2oWE`DZ0&n*1_I?@N!j$VDKi$vC3-6?)LQBK@U*(w6Qi%4r1SC5YGdnd!+IbisgQeC^eS^_dwoMZ3+oT{zj6I5yl@j78nA@iLp~Y2UJWrrT7cg4cdF?_+aUd=q%pE#g~HjjdJ&9-K9@j3P2WXne6|ySth^%)z3c)nyax`jB!wuZf-1uwXtAnI-`aJM(C*H>GYPZ$IY;gUXTx;@|JNBr-^ON{r8lOD5;_=T;EIiheB;BeLMkWqDr%D;}RIa=B9rM%n)zPmT0Tf!3`-t15$nP4#nGkB4;_#hP(1zoCo0bi}}J(owkVK!dIYECZZ;?EQ6Oxx=UILx6MOX*F~u!5g2=tb58umx?I04u5djRm-Ib!r+$G-7i$(S7`vFgzYgprAs6-rq-kyB?7`g-2A8(6B9{<C=j6*X;dk&uWWgxR<jRf}LiXt;<B&?HTBS1mc2H+2ar={Cd&qqfm&WUKMx~$qvc5NIX7&QY#nW3e)%YXONvf)IC1^KE1d;2Z_yt_M{HQ54z~#&&;|9zIB`4i%2%gkLemH9&H>p8m8$O<uVk?X1oh6Je@JPNAKYPb_#LuSb`!wBa;2uI)B5xVOoEawYa|`R$NBRG)8X=zX=s{?8*{vq134bdnZAnpFAH#AECBV~kR;$NF40=GqWGQk&gPK%7tCs^mfrv+l77GRNR?i0T8fBPaY7~~#125yw7@-7b3zH;*gUEK@LzM;D#$W5Vi5h81TZ{ZaAlSW8O%9dcbtCBcHnUG)zekf4r*2m;rxc(V$Csp`DHU7js%6o(tZPrBTTWDj9gx*|e7LWQ$i1~@^KOnj0^$qw)6g<dBwNVrOBev>>4sV9o2m+_DqJ^b&m1nJ7drVQE5(jD3LenIDL3{<UV$Q=y+&D%0BXq|rZjVg1H?XH2%w1`SIAXufZI}DLN1EF{4eQOnVjkr%R&J?%LPI9=D)uuN)SN>r!8MIsV8D6Tx@5I1nr^0Q>z$|T0n?ws^`_mK){RY-6<7TMN>U^*!p`SGu3)oN&Cwd?$?YA_FJ_T2d1;&+KK$cJQNbfK1@_uWau2sekIqBjOQ~l!Nee%ptieRfNK-|rwSCu@gf$Me5i$zIgl|a!e}h@&D+(Cu5g}2ONH@Q?qCl~o_N+n^-6fy_M6RUPf}w|kdjR#s?iriMK#<ZxYq`;u_b_!p>u!6OGC&C<lA;-%JXV#G}Amtep;T#R0538sdbzQzxF+<q{n2Z)Ahni9}Itf$CL9T8EDr{OsfGLOv$dU9B9tjTwrJmQjEMgVRnp620rSHFDjp<@tu*+{}_w_QO8$Z2G>&C2#{OYZg$6^?cI<H54j<0H!p1d%P2gU1=lk}o8xM7S!IRrvUEbspSatVGCk{zmy{b)87&&cy5TPwCpP4szG^N2i<Z5H=wOs4ACjaUEvg-McPPYiHH}$QtyMD+u*tcr`uDw2fu!CWz$wAWo$;i4C!I7M*=CH|L#*H8AQ8%M?DkV*`y7zkVNvBbH~<&68g_UwNJ*a?<$4FcBnfgjHnz+t=~vgciL4UY_}d39M><N`u_8_)%nhCCkFue@kw|kIB+m+6G2IoKY1<90^r|WO*wYRv8Fj~3o-Zta!K<?dxF9lD+kb}!G3%UX#8nHzaNU9^$LsnxxcY_w@f7ST7$FdxS1-RzixPLTcn*|^Q^#ehOLx~oOY6><cuC#314n#<SxiZ+wD05L=hp^+u*4L7i^mNF{*fRuM?k3taqCH*VcNj6W;O8K!+w9YG(F7!41CxEb^Yg~NOmQH^;^ck1~|2+Jv%4YpHhPIEiK@fA3$GgSFvRWt}e9hLohMTs5Uno1iNC}ik~AEaCB_=NW#5{yIG~NNX{q92@4|XTSerXb>-ItR;wKTN{!K(LIDDOGSmB@e{x)_QYhSsOqUDt%6pzNW8phNL4p*AXJ~Q3lakY7>C3oVh*_-aqirD}b!bvB!H61cWjDB2;BMKHY4CGSn}J^*<Kj=wGFO!(O?_nc!23^@stVwTO(tcbHL`OI0gY!A+w$UXi^2}G+)7@e{L=c^X&@zNw=6VAlI+D@{ya8+1Vmp@G6w2}66&s?Ss3l<HL0BUDtJ)dL06}z>cHAhr)<zf#LnH`%m?zpAHcBr2q9#T)g509bL`96oFUzT>EqJZo6?B)IqSTN_u=7gKV9@><ZIkC8z_~m5~A<|`$Yjwn|6(Q1~oZeB5zK1g8j|v`;UHZbM>6qZ^rqshCJtIdDekP%qfP(x}A?_*AI)>@NFFFM3t$km?6?gx4pOqH&}WQoYn9aXroNk1m=)V@nA$<Q3acoou&*13N9}H&SrsoG~C<e86N|(wQQmyvHud|tnuW~bmKz4coQJfO}ot&Q>scdDIjv(5+Von9w%3`?>`(FrH<54><<Y0(A9LbXhMT-<xoIo#{Cbt`KutAo}>P5DgYEln~1_GjC}ot6;W4Kkm^fb9P5_=^6qHGAD$%NtU?Ww47zFU`@;*YB@PgR#@~>IzaF8a2s4D&7P-M{?4~e!aegab;KjF+r$y663DE+jB}RFyoKE??epqb0bN|B!qD3&k6$4_Su)iGzX`4$yzRq`1nG`@$O=g@^RT?i}6m?fi5jY`WyqYkE&2(KY^aJmg955wkc$Hy8Q*PCT=l~<C0`!R<P7PP1Ld9TsEInMAFG636U&W8JX+-Z41sp_zJVx1(eTEWe`Mm8HXB2~e{+|qDprYvQ_xyV}9jjPD|HnyW)N3O~y;rF?%iyFam;Eu`rw$h8GZ8#|0))OU8K&r8PM@#M(($%5`*u?lO$cDTBJ*8OZ{$Ut4J#9ijF(YI4w)p|HL_C_A%x5ljBu3|V{H&>n*>`~Gniq$$zuyL<-ORyX1pSu`3Dftl297HLKO*`_$ahottfvAX&Ulv*kSU7)u3_sI)N!ncJCO2?tn+x9>`~EYnL&3J;06ZCDy+XW&&~r0a+$QZ++B7t%p`WQ>1$6ob1o34cQ8r`1K@WiNqm}la#?Rhc{V^#OXb4en;XwR*ZiHlLbe!o}YSREQdOj?+7U$>h-#{Te&Ksfat3o6q}&=O4w^gNqVO*gyM$uK&>CN&)z#VzL#7uV-_OECNi$8LHRt5kf;pFQPhJ7wZ~3W&T_=p+YdvHTkTY~4FLmcLwa~X+-riev!am4xq{l;`!>u6b`FZ~1HHNdX66|k4mVDZ`E|hKawItfY3n#JUOY_krxr3tq8DA>D957Rx^Z-`{Uc24y1}#f=r*wcw@vY2k0LkGfK@ljw^S<q$+Y&lvv3fYWV^vAO+*>fIHInPIJ@7Iq6_X`5c{9}RQ`p#@p6<|!Vd*q539G;!@;WB`ZE!W=gvV0O_NdpV2fbo%AiWW&w$xUEg3XDfiIQWd>zD<XSpt3c`$h+{A#1Byg%_(9z;%kRq-w!(<vy;xY|iw@+o3q56txll?r{;X#h2Osw`{m;1rHcYpQu@MyVpq+z|<2MdN~(VnT2{UmZ2TNCH~(dtWxT@IhwXN^=aT+Fv!m>EW5EM70EY4N?O5ELtkzC%eJxhuv`3sQNW$1EQ@$-8n=w7gw?J?IbD;r-FP5%-aWBkgZNjHsM(oOQNgnb#Zii$B(^5myz$vlhD3idvtA^2D<-LMR_9jeT6RDzhMy4&XaS%vuHATt{X52P{mf?b@IUgB}|I2TBMli>_?dh6p$-#stRL%oOhDQrz~)-6MKh|Zy+cp{!~}`$K)*Rd^V1w;DqS?brj*zsCNVw_^O!}a?DC%nk!#Y?DbyC#UViM$DUT>TBIles1hB3@l46pbIg<M5oSyVJ$#It)!{1xwu&gPC?~E>!14gE=0&ajnW<22ck?om5BwoQJV%X15F(;yCAi?Sx~DOW$P&W{o2XJRV|xh(*Zs+hD8l24&gEEXlSC7AAJp9r$9UsvXR5=O=kB*Yj0_9Qmev-lx9}_yLEH+XuKaK%@4)-?eQ9#1+^H?7M0Ow^-6o+Os#Xi$DTWL#MohJ~Qg@u)@e~~3)$8@6B$*tTr7)=H!>JhfkB=qJ2&Fov@Vv?fAAl)ULR4-$6c7bE5Ak=uCKqKy#Yrzo9~>!vdeh3?(&g6;uh2vm>4(_(@M4jE5NmshEb!<|PM%&P#EpS-l*zXM7?eb#aazhgs&iej?|8!sf3)eqR83w<O8n~Hlr2VE6%G+3Ol|t7XL7d?IpirclSJ#vELc|%5S~6y<nLXpQN0G2mCc4wVqmrlf_Ph9GPGq3{b~h@*bT^WYYk_ax^n}QoAg0f&DA_!!!RU<;ukemvDO9c{rW;qD@pm$`k?}q2z$?Vzgk7J+4?7-Zp8$WAz4zZqo4$`R=g5~gDP89qI2~yHmC}ziUhG@X5f4=gm6%A9p9WUX|%-I&%+^Zz5+yinjO2;jWw`PmZt^6S{{eO9?+2l!06i-#Ef2y2JmTV52&@x0S|eq`CSqFSzPuTM%B9}$QhOwvc0vlf;LC^V!9b{4<e`u2BGJ)F78p9LkJDp(4$v88dxq#1p{!iM4!hKR4Aqz?r-%`Cn;4Ou-N`r2}}|j`u>++vit~-jh)R(T{S5_^!bw;9A=Ws*)KCdLbHu^!(srn6a{*kTxSJg!?A*nRZdkgBPs=$B<}UMXwL^I+FUSGM}{tTY_y=6Cd<cO)<&;X6}%VjfQ@!@^yxZj5@9GI`y+rvK`YE-bS9o9Ne#9m;TOd~5H1i~G5<w{g3&0xn3pRREOgf%>5?+_a+G|tdf}cRKC3;F^p0%p2ugEnc4mYUJ@qtU2FF^DptrJV1@}!y<$SMC=y%vB^zg+0>~!_;9jg#PBQ1zSlfsB|OH2$5UlD9J0+-2J|4xM#t^+9-1_a8SZKa&>z&N{)#yUz{yIV?;`*B71{)(eY817w_^T)HVl`P{lyIssVIR?ROIeYPum5&~osqbL6N@h9^l+pBrfWd#IEMkzU9qBYF_X86**m&O|eR1!n+lK(Xynj3Mm?nRip^w}(Wy>a@pY;F+LagH#5;h>&n}b4Ym!PdEhC;+)iDmPNq^k+%#TjDQVgW3W)qncl!NblW0tsBkV|k%lpm^3x!aM(H=Jis%#bGY=8w@CIkyB>+=hS~L<6y($wEwF)=gVHMewEhsCafS}md<wNsiZZ~*-OwjuZN$)Ke+JV&2$YGiVuQi@peq^hpB$V^wcF{+2TUtuFj%L`4Hg7r^nKKLN!{H=V>UfE$}_84lW?}qtRk`$lQ&-yaOT-806$vXs4^)j%sGZO%&Itk#r(GQP@58cB&U$o&kvYgtLopbz{r`Qm3d(?eYk{{mc~NUd!n3nh09oXXRY~!HUx17!1a$!u041?RnC8dlGqY(IVz&F6Fa>RT(yKXRwH(N7BR0;VVq2xR2F{cIMEv80oX4AD<lYV1#1iK%4Izp9o_@Gv6fat^;W|uD{x_LB~NACeQtdF;6&o+fO6#PJ-WO^AZuRi`OVZ$SpKV+|ZYbjuudYc@E>tjW(7pJDe(MJY33#v2uB3*v#t@x`HL+q99281T*YA4=Mr>TyA&T0X7piTTYDIdPCtr+y&MWnwZiSZs)8XS`I@AeD!k<M|1A~xqxs%=b*Ak___NSCU3*@J7{~?GCQrJENs3X!7)KBpZ>0$xO%=O5JV{lx#TOA`v*A;w#t`*f&)KaZGBk5?=yglp>N0r)aQDwgOq&$KYwB8kz`JiWrl@Atb^f=bpfMRlzU#IbKp$f+06r1_&mPhi0?Hb(xZGD<YrB&nvmE?3-P|xf;18heR``oRUH%>GCS*nDy?t80t^r0Vp+LcnyFb}tnGKHn|hW0<%1~d`fh@pT4=<CNW(H~S@eO?VtgPiqnQ8DPqkY&-Clq%mv>9BzKF7tS_&RSs;jPrsxtc7VY~9!RxE8&kYiT>mN9vG%w^I?Sp<(&!Wqzw7*hcU<By1??aXqoF47O}Fg#jXk`Iqg!*c6Vm?$?2<}4+5#rl0lU*hW=O4O~ZV5=Y&k8-IwPKi5Ej6nlxV)`@Zu#sdW&-Vn%_O>?K86fr1#0?aj{`ccQ=o5?#8eG=l-k6cxY-LRUF&Xkz;_M4KX1NIw2t8vIs)3*Z;nm`J5^TsndRo<Je2k+vOdB2P++lt}^vDo**CfsA&4wviniwYvd1~nP)&D<B>~@gkmWg7UB_H%?t>rk3y*^cie7Lz)b|b>6<A%9b9(^7g3t%L_(MhTDv^kLf2mBeiN8v9{(t$$v7am05E|GbJH5p+fYZ6r*FQYSp>!`?59H5TAF13Q_yher@-6&RR-FpsnEzIb5Y7X<--Zxm15c%gH;bwb-3Arp#6_Kn_M^&p5)r>#9(uYcz6<x$xf`0Y~57P6(_M<l)o1;#Ofj!Z@wQ{tCeN`*`*D9K1%T^^U6#?n^wJ;NWDU2?hp~SI~XK6-JiOT~kT%Ep<NPooN3-KdKk>chT{MW_?vvp~#nppUnbIj;fuvol<xRn_GU;{xtCp~+s@;g|WatLU5f=OYYYg{k(8NbF}=+e!_!;8{D*4~DIw1+7eF^~m+cg)!-XfF~M^WvWatOsBKTYHN@t;cuHwU1#Ii`IU`4y|N<sC_KIlr$(9GRrk~IF1yS8ACTSDJoMxQMijQqFlvN2p4Z4_xKhUUuc>;fbwDQ6LsGOsTqbFFopEVZqe%XcA)4$a8t8GQU^759#b*wg;TSWQj^2883?h_(8~V82h`j(BUm?T8!_MeOq*lUW&VTq#?)`^zoX9T_7TaD&d^CBBs`)lU$o3ATjmyf2GP)jRQ~9-&@0EtyQUjOp0Sua363%uy>Dn0;?IXf8YL_<uZ0{6X97{L=F!=RPF<XD&<g~Pxq(&l1Fx!k)>7nE2DKaw`M^;}MPee<;n*9Qg{nU)d>U>yEs9vr=Q?r-JX2;*pJV~!sHK~mm#ui1ns_$cmy6(~YA3x{@$js^PfZJZf|wZ=-3%(rOzt{N3aABWoR8v0aw_<|V@@J4Mb2UPr2KgUQpCf3-sZHVk1l_=cz}$~-&DJzhp1Qum=%K{Sx{^nXW`7?HdSmzi^R^gF%V(b%|8{Yy+j`F1?Z&zM!`e@NIb-YDgYt@M(u4^jL&2lAPSi<=QAGtD22ca8~Z*u*(J9tTJFZtRg=RmgSn$g;KEqJnS|8>wWmM`9@<}vrUwwkMf62qTCC~f+t?Eo1WeTpJ<t@)h-v28R{1+!OTm<eD(k{DS@FTC9Q!q3(9;Ojr$blc%Y!4872#i_khUaoK{9pq&vUpDkE!S<lXG$)=ml7gYp)UzOd~XGZ=`AU-e(+GYN;Fc)(F3LxX~x6rBi=mnA8-A3B`2OSa||OCkJ7m$%#HgCxnd#si5TIZ7?yto~)lTS6UdMd0dD(^ZeSLPpoEDr}2FLeMCIoDqrg<WEXy2@#ut8<~Hld*pE-rxuHnPMNqS+MAl1XUlsywCUg}b;N^ztn$Z%sDj?_suS!N8i2n#sngRCN1%wE6Z|xI^NY{dZz%y{crc1CM^e<00Q|O&<$QR8wp@SgV3ZU2FVGu7{uS%1JJFj%A(8QGo!i}xj8KM)Xypneg-lH%yx#&R8^`>L8h)g3V&F28@?7mc%!N3P}BCxp)lQVb-?r7b_$&x{yTD4AuRR9ju`|$Y%A0W~;pY&<n6_u^|;>XL2RX$D$az>9iBEAWPA`&iv-x8u4nHJ^n{aB9Y!xZ$;{A!v#E+lOhdxKWeBKpFkYFfSmXWDsB1x6o2c3sQEVKimO<!m#nYDII6OIh8J@Mm+n?=dR2Wo%W<EqEyvNEA_9*Fh2xR2ZFpKaUA&4SV3S@_t=3%gngxsgWdne+(4{AD?1(zt^8AIG>u20-#o=q<P?YG)7UpzgT3c<awEVNdw*VLCjT$iA(e7?vE4*sM0(X-uG%GgLzpAy-mX@>X17Q=ZliNb9a{<X7DD57}gv%{=tBx!6~);?SrT)sNhwF-dw9fM@zW_YzmQ9HUMpKElV<BP^=BWpoMu8MM4@2YcJb|+s1>RV8Vr^OvfQ6ZQySTc!ToS)k-B;;*{0VJnvo6CI*pwr-tZPS$skk7KfdDb)SeAvelk=0_Y_Ct1_m+f7H`a$q`2+5BP2{-5B9#1HNJs_Q*jsbkGmsIH_x_2U<-WA^TYmZWb!J9X9vc7X^ar3?B;!5@6AN>hTUD8jaI3v?9?KOp=0Gc7J+NM_3GHgJ@CJ+a{)54U~_^`~BszSmpsRbd`7_gXN>FbuzUD0`E?|W+UJ+Aax^pAeF07CoiVF2@A7P5S;UO60*Zmf621$tHkWk1Y*!zh+pVJ=&x<e{0T)3%N1u>c}JWDGyq}Geh0cz;Edt9ahmP~wQ?WaVxmrEjPfB4`Q@2~Ce9lKd4|HxB8p_0(^+vINGC%PPQ0v@$9o65IAxbFUW-uXDUH1#Gq=N)lGHEupW#HdPQc_naO>10fp|x%be+H-x@J%ct(inNTTV$a2n47MLS<i|YYcnEe&-R20>G(VCVGR5YqInudAF;PL$@JC?XJF3@caxa?MHv~dE9@82)N~?CPvPQ%hsl%1Yic|2V}GpHt}T3@t31xGz?6oIwG5G%x;7!XD0Cf;pDxLa!KprIu%xfNSb`iJ9ykr1XnQ$W60PVqI{kv>wr9xm;4J>_B&E#Oo~?Wgax7B*!L!96J9|xZ;f9K0pN43#CuZGV=Mwm&qEc)LZAWuk6))9I(uI-uhJV}Jpy;epYJ{a_sUkzizV)><Yf`C{wP%1o|a{ZQOq5>&aZ7dlHGxaRO5velhmN8^hIE{*&II6!iuAv`SG?)3c?MB7)uECtaqk5Fp*&hXH6`fIDAY|G$rIacd}(;KS6~*G8AJ9&)m$^S?MpF{8b>3M?NaSsgy!=O_4DiN*>G@C787r;7GQXU_e;4#701vumThCJ!7M9mp{Cz@UTqW_8#;sg({17suVEV+9g$jcSZ$2%ZrL%#S(RJnzV^2qoo4+LTiT=fK|r-wM6<>(6?U#=6vpn#)NAAygY(0+RmUDl%)Df=Y@46Vq#ei8<^J;>63v=H8#cE?fh3e%zY*TaG!AE5O`C9oJPA6e!w7Fmp+49WZ8Ng1>Tf`+xms)>fr7SZiPP4Y9q?<l1mc)YQKgrD@>ftM8VGrJK94VW4!jtfMxL`Qw5~9TUJ6~5W&NA3rIqs4UpmmeCEZoD;04)7-UHg#xS`tp@$>2p)Yx~d)2^LD4KQfmWQCq-*Ei}naZ!LV<|#tfB%4w!Gu0^o}rVbJfhj#6z`Sa?%`N1xs5FH%|UE?vsE?yq8(4u^jw&K3wlmSD0DzJ2@}!`8`eu;n<;<i{N^%9JK+<Fm*^s4K_L;c3}OOgkjTcT=pqCadOIuH=|F~-O(UZte0qa05`kUc?Nh~rxwVCMPD%=^R=N*bq=E9~3Q`Gto<={DK1yThR3fuMkL>{3lDrfWr1$=)v#z@(oN`;LchhKYb>qApgQ21kt#WFyPFdm=?W}TZ?4QAN6c#q>!{YJsEB)R)6D4ck_FwKN6Evcb6w<H@uyemwgC0=!U4*<B&R=BemsOFPP6XJ@ob@;3=c7W`HeCQKUcGnx_tk9JjbQeK7fDuo)O3y^tRHig{1x$I{;Vr8R|s4sWg5d)M{Hoj^OsTLhCYE_Yw%R*I)E{Ye(A?zgK5-}97nQB3@?iH^TIPa9Xlj)j6RWygZML)&4&Pe6O{+x9L#1=_)kcKXvRraZ$_^CW9?6_{iMMGQh{OUXHL<;ttXb?!gmrW!7z#1TtiAi8q>D@p0?{rvPm>kHuS||))dBo)UXw-WV*5xS3_kRp39}R$SccIP;@SfZ%0cKe1gjxW?*4!Rz~XjIl;Ro8pJ_`%NqqvDf=#7-ocXG=c*?PP9$iEj!J`pe&k)u?w1%>@Ah_%PaYN3Q`FvEaB1AA<8)^L1iw_vM>4t8#3wZ)_2zNmpAD|7j5O3>6&x;@Y5~C#^DPYB&+X_dNWtdS>c(+pZ&r*G*MtWm4_G8%D>tXXUP=+75BnkbKc1t}g@(UVe;``m?9&^x24Vid4~oH_8rVe|=H@+F_CE^*cqDN*P$2$6S*J#p1WXxkObkuNt?@Ed-iGdVaL5k5#a9D<#jn-Xy|@9mk@80XUvst-te*ER02npVV_weW_M^1|NjEoBH4v2mR|ev<hmPj;e{X9P+IxdHPg$Nqh`W?N;9-gDYWl4CG~=ly36NO$>2Iy<0}+eu2D9+=RgTS8KK)If6xQmq62bX9yiNWm0bLb^ghS~!l;8L^k?L&4M%@y+P|lWev@TGdNHZa_i4FAx_S0f)B8zT=XbmUH%28kPSR8$21!cvU)M%ipG)pff`CXm0thh9v`CCw7R;B|vzI;?*r~UU|hgEQi8cdjGR6DM@QK{gTRw=tNctFdq(;dB721{pnIgI&wH3dbdjtz=nI!}J_(d4Jsr)?ZCo$2I!*jL40dFoiRJ!8SVJvl=G0($ykZw4d#Vc7d~=#`p6zE~-)aAC%BpDHqR-23L2I`LJ8BZP$#Ogx9A91EH#=#bbH#j`-8@LwKb$*63+&_xL=RLr@KJ3ONj0O|6~7$Y}7bn`*j`UUPcVAmk_FHL`-C1JDzbgN`B(ldjd5y31t`x5aSLK^A?UCc!k?hhw+6k8;pmjLl{_7~Ocvr14%gVgNO6Dnl2RED$Rn3NEg#(-ZEuAIq)?=H<cDwg-^7@Yz_>L$(?y45hr2T?8d40haZ%!uF@(LzoU?s0}MsDk-nfrn`JZSr~x>>d_Emj>%s94bEqia~>+>!VmAQsXSK6O}W5Go(<GA|-m=A(-rpuQ2jc-1TpyhM;cNWm{J1(8riqRTvm&V})ZIrA~d6SZk24I8PinHt;4&nH3>vTunZlp3pon!zjA?3D2M<GWBIt&rx7K?OYTAdiAAMN$(@-9C*XH>1<@)myMH<%4;69G<FO3o2b5$AvGloD)&O$r{R86`EvQMOKv+uvvm4YS}LP6K=%N(e&;Y(^nC3K^R7tY>Dgn38&de^{cI73Dvz<<*4}8e&Hx3KxcEpn3V~>pFhD@oO8-a+U0ZASD-EuR5k>|e8|2J9TA3DGz)=_wgUUfpiJ&e_L7Ze>P!B_TLB4aK#PkOzJ<0TA3_pvXan!Ta&UBM$nyEF%^kc3KpeOB;IL?j2iG@=h*<kQ7EyjFT-+wOi_G#baJEtH3H3kdnN6cz7^WIWG`0c2Tm87wJ^C<M%7=rna5BR(c`;f{Q(_0xnVtPdYWJBaFAdpCMcVg)uLX`uh77x3NxPZi4K1D3ut@D3;$-8XQG=r5PMut7Urv^jbRwAoN&O89{X{{PKE`B94Z|q0|mv^L?u$U1N2UFzWP7rs!1OT_ZAdGg_t2oOR4_44LEHiNU`Tc8f!ZuR}+~2uj)tUJiRKrScn_wbjH+&jd-Wyq!<98`)?3w_?M|csD`S-HFYtzs!h{bcoqs5zlqQxlLxa)`2$7sXaw}CHVJ}y_FxN=)<Qm`0XqXfahHILycWOUS#`K9ieI2zmxcE%aL{*b>G4;uwo{(a6Ssfc==BBg2kzJ*0hvA#}cHl!nm9{=H_+o%O^kB9BmG31fdd;_pUfiVZ$Q9w|+*7}N)rtJ``{eFSJ?&es{g9rDJNvuD-ywyX?W*GJdCZzd!>%sgu4pEx<TMqSbMExDfddHna43ug1d_MlA@gg;uyec5EnsAK`GLdLqy^<Oa0*Ahd48!lR|0W;42Aa^YSxHRtfzKvZWlS)aFi%#xxepWLT}h+*wr1mQXSsAf-R-Rk$-AXQl~RzQux7g<H%((S$Rt$!giCB44-sqeDSX7Pc=`^;l`72SFFd`Kd2R6Hmy}8fAgIJ?X*xB9=W;f9&y0q(dAoHXI`csm3SJYgG;7#bUJtxZO}7)?oaDv?oO)UDp~&smi4YW%J(@Ui#8jKelKZbKd{92$hB01NKPQ4{_o#f_IjGBKQLc)K?P0zZVgX7sM#OSuCgER~vDKdZsHKE+K2O*(ObtP;>sU_J$g0s^7zJ=ni{TU3!j}=qgmuxj57Kbc__>XDOq9vXYjJp&WJ1j>JOgm?y6$Rq=t`?Gm}0oeWXs8G08AmdP7V8lBjiJCj^};LR4*->JP_-sAjkYLFB5!7jVCJtHvr1X((E(iR=WVE-c7bY@Owcg7^*=Lol1YY5>HA(%WXn0lqJdas`tQT=3>!%A&&W~#&2@=0j7j^^|EFsvm=TQKHq&g?6iZFm;XFKRDr4K9pWx~zG>x^TTn|x>DLOy(;(~`n+oCz@VE|VetBn3jo3<?MfK(a&+`fwC)A?SO%hwI6HI(+EY3k|2XS9vsHk`~Ia0fd3l4L_5JS9{Au}_|_VU0+ZZ^?v>bwcch&yleD0M9-3tQaU!(Ks<E8RCZDfRMGv4bnyKaS~$qS+0kd%*3&pvo<nVt%3Qnor;m&7nw-);D$P$PsT3>125=?VT<F<Uk71-4Wahzw0y6WLRW+@asSBd*_Zdq8mSI#o=nw-!%qd^B%INh=cRFP%lncSu$18uT>3_Cm~iJ3{dnE23e)l!mCEq@Vka*to7*Nescy|&||PxQ-d8>%^Vfh2}qOA*9}?(AG=$Z*TB0epwC|A0y#dN0#n8=B#hNTEDFwX&!kUOa8@?!6PO&S$1}q%&3%U8*P#;d<!f(}f)@>CPTi9ctHB7I(n7Sbj3<7}^Eli3A5ifUI91^I1|?<kzJdZDv7E~qJ5S^hOc|3J4ikm+vz+sogzU3tVkY|85pd_IX?F?{A8%Wb$cS7;!+XtOZ@#+Yg{3Ig&KN3Tj(omAJrJA&L`H6k#4tSF#<u$^Z{v)<w36wzzt-Q!=9FZ{KDIPxTr;Ek#4-H4-iU;;mY$zBPfJv5YVTr%2|`QUq040axd^Gr2!@{+>kO|p(vM{Nu)y*^%v_Q_ntN+CgEo+V>Ch_S(h-Bu2P*1jfHWQLmP=~@Xs=7iGoyBbEG-F7hxJoyKgVUfJjM9Oc{(JNNu%X~DbrZu!+7WU-4lp}Tp0#75thmIV<HhZ0}hI<<y5?;EYHZ98iJC?5>hNY!sAroY|o<ALq>#@iCHu$lYXo23cd83?)soI;b2sjlxY<00rM=5S#>!T9PKViNqS};_p+Y(O#1AY(|Y7^>Cs^rOec<)Nv%o!<#?=ge}sU-<1JhjXPn0M7n^hBAb1od(rpAm1Vbj#5tu+^HuW)xNdOPa1v*6*-Hcq~Cc|8UJ$vd2T_q}ncV3Ll1x#y3OI=q??WH)DI#CAW9x~A>5J+^?f4|Tr5bLjG)_`5@CTO?&50SCnb*@EG&06o66oZ6v9rnT|9XFqFFL_-gW^cfx%+5Cg4*&QD07-RB#*wNz$@+y>5}h2!c00IF#A%cofuJz!B@j@5G#vCZ9V?FMq;($nHyFdvzK=IRSO$W4C=RXu=SwJw`RHYze0Euf5ww%(c(@k)TU;T|vymQ#pE)ipy54@B;Ecx^(%D#3PA%0jKYh$(P2vRV=RIDeRgX*1!;ifM+((l=w`^+}9h<ndLf;P2;^oMG*8pg1tsHRHvdxGHl2q;esRCV6AAt$rvkr!6aKN^+)fk%W0Sn{K12zhTcu}cQ<TyXD&BvtpOksH}^DD>#+JMT#!o+)Y1QF6x6|jC%VRpD=>7)<dnQ2R1OP;~Wg+SCz#~{2JRQ|Lsd^{2zfWrMUQd8J0bKW6flpjrb-eL-2;(I9u)Wcu}7Wx|#M_&b-EVWbgr*1}lsbBC7<>7yw%=~H}DB>aMVP$OU5=8hJSZ%Z7xU=r`Gg82;Ev0^6p^oVI9DYBLe^RAxfeuajlSBPS)n1E_K-Z(1<p0^b^)tljUXrf{j*8aA+)wM17+vn1Z1`t1R9C-`L{JFrE`~O)l>LXZkfb6Pmlds<9)W-l)n{=vd?GHwmtAw3ufv4T(vXT3l_RUolNU4Q+yp87!vD9_Q=(jYgYq%}Viw|BQF7ucyT4eHq!0%vu<whEdR!Vi;m{WVohk5xOws|M<7^25&eJJ$o6IS0!W=jiKyL`<w!I{*N5tK+K?+<NXw&G<B*CUu^&<I0|9IB)>i!JN%QJrjNcvJ=MwveW{Mi_TbkaTjz#}J+a74lS17UUhZS(Biw~&&w&B&afHqSZ4*3Yk4_6)8!BuF@9A|{8rQK$Sg^7UM~xTM0W2v~0mIlBB&g)~&U*V%T4k8|FyDso7<huW@16=h(NL`7<uBugRt^dNZM2$ZhMprGsZ`N5Oxlp#oTAo0)}La=_6rJ|J{A&8X6f#3Ne`&LjX*AqKemAB;@PY7jZOL*N;p>^5Zieq?*qz$$A6D84OG+B31^CBj$#fkNy!?IhIokApn8#pv2|16sDE_w4a{rr4DD<(a8UKW6ykb?24Ao()3oj0W^)sYrYx`BIM)S0OB10`VYm3x?Sl{#{_A7!isrVe<0(M}c7i5NqE_vWR-rhRk#wIoAoyegWQ0QW4R_noRSbXf_k{7*<A^b&I15)c^-*XXlT?5U*ZMut9uEQ3yS;Ky$Q+KAjQP1}&w>h|dv2evxLpbSM)?G-fw81BUU?I@KfO4bNsQZlr=ljZu}Fyk?I>^A59orrPS*dKoH1Ej4$z~q77ZTw$Z2Xeq~!pUFS6>cB5ibLne#|S?!EB1?1R^wj%gioslz-Ec4;i_)REB}@c%+VJGmC^WCNx%-0bOO<x2Dc3mUPC19$_o%xQBlj~Cs5V0Mrl2t9E-qSY`Ngg0TAHlv!KYa<jskgZ=6mDVhB!Wu7Fb_u9(XQlM-S(-pUfk8B^9(98io`D+=_!RRk^rqjtA&4rqL2SqP+BxG=3P!o{3O9vug82I0Ajk-xB3-En$a=!am1J#=9jEBKs7I`U~=BcL(9k0{W=?BhzhVo6CoDD!BRAtQi!MxY%x74agFhuP+G45sJ{+_YU^csFvje#t~5p;s|u*PmJJxVBFxbzh1eV$L1Z`&23K4-Xan1%tAQSPK3IK27(ezMX>!VdUPcRRqZg*bGFZ1U&xIVFyshKAz5yO?gMUv5R2=q&2OkO02Y{cUEj|6sXf7ItsMCCbF_hnTR<yv73?zO*sHMboKDa3J6qXyCyvi-rGX7aYyGEM|znzux&a3bC$dUs!7t!l5((?2eI#m?u{N@k)g2!cFz#RWJOe|xPaJGk-jKVg{HKu34G#O8FC0NDuq(?7~u0s(yWi7t~II#{kGK^MpwXN*~Fn-<&y#~nVj^(23H2-U`~K#J}+A^jH5;3-h&MY=EtZHqc^@XFV(AF<}5(;4FjyO92&ZXsqY5Z0`T8UZ3J^nwxn|Cym&=Ylfw{FBc&QdFH+rvnYu5j#jeDVCVvSe?e8pKY?`tx*sp>wLS|UZKrJC<Zi-HJ^V!q?AgCwpKWpK^H|Ho~2~H0X>%n40Rq|DY%qmYGyHysUAYw{<W<{8XD-uhfvoZY{&tA;g<#Ux4+F4(bf%>q?7B64zsKR;gZT-A7HPD$)CEyR9W|N`y5mxRjx%%u$_I%dIxXVB%Cr%O<g?`bE6{`yj_&f8gQ4S5L!S=y>2@FC0QDKd<dsu#5`51H6)$cyhMF;nNl<xmPEkzuzeuN=Sv7u_~uxq~br8Nq8+_Ne!ppDC=^hBCM^<K^#0)dPhgBRhGB^Jwq$Z^F7$WqMq#YtwY1lyzig!1}dC&M(8Odml9<;1GX{sfx4fgeQOi)YgC%C5HpOff!f{5J%I;_p*-IMZVkj}W;nFWDcyniOpeaAvCBO`fCeKca?<>hGR4UqYTp1SZ<dpOt|eVvF*U83Chz9A^*cPTC$bWi>vLK16P=A>rW|q?nKJgqeQqxSYsZ@>%Pb*7qSG>EOg5&8Rk)VKp<1b`{rnh+A!%9H*ZJtpVCWi>88RlhFibOt`6C^;!D=udL(glD<p>;KH0K@M=6Vf%N6fBX!L<W;JmoDQzr`FiUk28$I{C6(d6BZ(}&|+&B%+8*1jSbRhBo^={1Ur}_&Q*!0wP4|a;9eSYYM4y**wbvWtfGD0(kRqN&G=5_@Xt*Qx0c*<1i0@85)9;o{$PvgkAGqZNy@@nv=ck@9E?FdsScXcOyL2&>icpQ*UwMyq+5WpLaSTP1wCZ$o9q>IqS<D#8zYlpK1F>bjL2a?Y2%kXa;K_jb@d;VCdO92Otgh^m$U-$xplCv_b*sPBxM3bp@AUoEsyQm&-t|EAlS1Rzzds!qn@2H@?fW@=Aqt|&fWW0ytwCYK(L3%1%Tzsc&9qy(xn;DC&GUtlwd4=TCPhwF@GQeS>RTZI)H}&4}GVGmTD8s4GCup4?K&^vBR>Ku~L#lEhufX<Zv{tQB&Mpior^0S9LgDx;b2M?>8vSOf_?wg8jA=XE4J-fv+qyY6&7Ur#3wWE;KP{rW6PKa(OBDaF?c;fr_QO1$3y(trAx;M*DYt4}wi!_-g^UQy)NK@8<oNJcL}7=A1!h3c0U3gY@YdmC(2nmUx}+cQ##fV^^JmkWGK%^_>>K6p8w`)Nxdaew|0tJ=KN*y)Y5(7aBrk;a)Yj)p*-EP%R{p0-A|=_OqX%%!iS8SM@p^$TjrTlsLH6VcwI760KY&vrxqeCE4mhbulY|R?b<<G@^m_~hgH~v)%AmbHW&0WaQ!pMxC{$8pULM%ibS=KHaH2h3rL=W|Ed3wQT}&+EBIjjR;uXkEcSBz~O3%@W=kv8sF40^~O@5P+NrD(1qb7?N9@Qj3@|4}8b`c`)4Eq)Ft_5|N`a(@aIm=+cr_?V;y!OGWH@zF%Ge050-S-f0$;O6>Q?02b2L8e4wZ948A+7kJCDQp|iZ(al7(t*HjZU@u9vNZ~p+9{>Noy^hvNoLv#MF0Rw8Goy`sY)(T7>-FTkQZaMQNEet<^yRb$EaKD1v}=K-?AZtQx_D&FWB{Jg&^DXbnBajFZh^%OPkuN7s6qH=$%_+@EAZpy%m2c;f7<CV%j*sUB_(XxcBsKIG}?NqI$BYMv2yWk#?JeTXVGJkwpVain<luJF{lUGKS2-KDSMves}mue+rYnt<{HAKE^Rp*P+<VNA~S)LM))Inz?^F*Uepp$W9IU37ROn#_uY6gM&QdrBrp&%d;{8l+goUhA)>6|&DLf=f}1#NLaZj^=ntGE|o7i91?>n%bKxIC}r_@~buiF!a82L&v@w_&`Q<affcCuf~luT3Y;%QQ8{H?PD4m#kzgAuP?UfAG@Sy?arB2GC5(i!o54MQJ6zTYEoi0_1;!f4_-|H?aft5Qx*sdVCH9}rN<?Ta|vt&-U$&NA!b!^l8t(jbA<Z><PwRpEkE`pOv6p5bp!6Q@w-xy<(&Bc>icN_)gi^!Ez{Xc)-!AgK!;xdMVeLiKErim^(%%E8lj16GT@EXE`Su6xMElxV_P`T%ARl=CMt0gy9{CDW+h`(6EL|QdnWj=%FTIXCW<V%C8Mo2)Pctdol1;h(<>T`|Ly=-Cq%ZvhgTPEk%tqpv2Y8Pa&B=w!}|pxAlkXtdS@)I<{ekB{Xb{F`b{~X!?0#enk)}PNe_*#u-ik6UMYE9F${4;%7ge8xrld9GlZ+gXmwsAAHoO^SBTA>J6Yca(cPNUu744G^7(+06vn89ZFbil;;%Gi?cD|$Z2x)Q7-?;N2Pn;m^afygq{LvgCMgV;-uk^1FhNfbXvL!WenW_Mo|O<f*>lBmnQpcYtAsapaa}fs#lQgrS9iFdc!BrSFbq7D402MYs#wRy!Q0`B#PwNzQkOXBj7pM7`2%U}daSsMvqaB506!^830DP4<lI<Y($v--Oh0ncYZ+hiFG#2+6dfWlOs&trmKAZpJtZvW5TzdRytB!`;+1b>s;vQWaX3xBpk&p%uVPEIGrLNZauLZQ^1Z|}owz*fsWyDGy1Y@0LCKSzYLVLTcRgM|Xxz=<>az8{6df1}j_(WOIX!N}yxt5s%4p<-dfx6gD7kjUNUkm3L*G{Ld;wyB(<>K|QY&d23>dzjPvUKy%Y7pq7CRv36X#gTS^wrH)a_kP4=q36BJvuJbBPhuuQTPa^C+Kj&r_J<qKUHg4Oq1gjv22q^reVQ1776O$IkRGiDJ)o2iPsjlZ*jhITp0x$M{`amy4l6rSj8hY%TdH$0%?;gr>+RZM*_!8{mrFwt#21LRHw3uw#SEgdx2kresBqH{l>z5g!klYy*s}jHGaEjf`8w={L=&gLF<E<3`484Up-<$3la=i9yIFi^Kyp$g+LUKa*V7_G7JPBBKF%)O4q61DTokvqfBsojYW`kr?er->Jv%Tk)L)oL9ggFc+b650?9o+@ns(tWXM-ZJ%U0VU6|3hXW|uUW+tkgrSXg^+o_90;9Wxg$2q9$?ON?AtSk$yY#Glm2X^9m5DaEv5xfa<{?N`4dQ!?Kq+Y1NLAjbcF7y<nm7L-M9*1t?&oQ3s~w)yWD6jkA;ZDF!ncs=7;b@9i(5!c)y8Y~B!>o=n{5&;tVWw7;Y0XqoH9?|%D;*|w2&Jg5{XSmJ@qEv6p*(gyncjCRXeP~Fl9bZGn3XY3mxEDWxrZSKI>_*qYSiN#k|bj)<J=}n-VQEZ@jn?wVR<k<p8UJuFLVS-Va#W;@KGAskiUG7uWYCFQ|977!voLX{APd6#(4X$@uK$&ghQ@=1tPfQg>M4x&>SHcqd-tXZJPgnBX+?(Y+i9OY>UIMx#TPykua12p=daXX)&{jos8A<>Z&Uh!A>#=`xZQmQhjiC~u(2z-;2@bl*_I<>^SOaDqn3j7(`WZ-m8^o@rGjA=tU(r|uP*RpnFhcy3Di88~syFwTiy;IZMQ8>w<;KV#Wo=5*Ozu1An@`UoA2TQ9n3%8K>LO_-vD^Nmz_{U0Rfxb|CeU%CP%{XwuLof;?lqf^6H;=fTVH|P)K&(mrC55#;R*b+_Z52(^%KiXV97ldVoDyAVmGz?<et4g#2ieSaR1?HQRqV$C!|6{FckSXKnSmF3|m8yuC;QA0-5D3%pVvCx%*R+3=)~YA4^L1%__EsiYXe|4T{3$UCsu&?a<g7Oqtw=I^ux*(rJ4;Dg_L}9M^NpZK7`0&S9^gJ(8D%dcKy~x-_m<+sm&;Q$oEP0fEikJIJ);E`U-g7c6xTeF09HPcc&533Z-iEBExDjn)gSE}ZZ`g^Qo+4YL(X$V8SQp9p1C=of6wpS+%JHQ0&*vVNSklp2e1RH{yFnl|99-#!#1{^DkEO}@w}#Wd0E-VG5C5ZoWmK7GwS!z#3{OnAha%fq`XB~!Wfz6dInhsX3k`<`=e=~XhlS2$Uwq;L!fic8*d%<iL1|KCqF<a^b14VNx=WRK}9R10WW42gdZz@KE6GM)fmyGpf*!BN%90}vZZLI(#l>IHR^O+M8OUIcUvBP@|@hx=RV_~Mdude<T-#jEm|9Bi|Eid_O535a$qZvfCNTml-3zkK+#(emjuH+l<z0WR@!l&6OAlit&ZzS<!u4v8=~+rIxFNYEK9`(3+rx^V-?gs&2s6{N?7oF*xiZR4k4!!x|DR(!A$K)X;)J{1R;Bkxil$*^Fsud^i*R=K0Zh`{z{f&Gg>rW9fdg^v5VwplwlBuZ#6S%gn(YP`Qhb~k9b%L1njvGXru>`r~|z9zapP4q-GX|oNze#W!+p>kn-_%M%@<e7M-t?{2Z%o(&kjtC?9N310PwzG>G=pDn;kUyaBv;Czk_a^h9L*0=rq(zN9APWz6EiOvTH#0a)&)+;V-?pxLh`W`FzA+6R~2joW!4Px7MHE;`78Pbt6B@~=k3NIk1SGc*`{giWi-X(s2Mf9xv2;QTWR8zLw#(-9&DB4T0<L2BVmZbIDbLjQ~$s=R|T)t~bKTBpyh+Nw~1$vc!SkOHT#Y@4#HubMwHc2q}TVujIXkUDOot{_~C%Ns7XYh}kQ{N}H%mT<XvvoEa=^sX8y|IcbgCaprDTq9O)Tl}D{={cQ7k!eNER%KcWi9;k1exy|Qb$2dD{+pU^O`B#FrSlXwek_l?&sq5iRCf~hEEf~&t_Z*&cH6?@HZi)tvlin8+T<+TY)ZB4)>QDr=|X(LFu?@np(BUFh}`Drun9wuW+ojMJMAso+~;eW<0S~wA<0P6OeIbfuoeEM^^v6;vJ7%U0MXOSoA5EoERRETT(8*^4`U8?BdF8OZ6bFWvBQay6N$UnMRkF)L3T<rPbj>Vq^@jq#8X$%zM6Vw&LY$1JXVrcdAf|;GzX3DWOkLG?b;|`04SmEyztJN2coan?f*5yx0$xOnIF@Qn)4JBl+uwLMGKi1cP*LizjmjKtcgdcHQabgqDY0C<+J-|RQvpB5a56fzGjaD=5$tWny~aFGmBtwx7#U@UxbK7eH<8ikxw{fZQDSy<p;%YS#^!CC=5x9J?3lZJZTgm3|RgaUgBfcde>4V9%<k?bprH3Yc7XV0Yw`4JB%0!RlQL9H)z?29B1gA?h68-d}w8LI<Z}9mwQSmh{pk-ILac}NtP9m(xh`5hwsduY@r0uGmd1j)T6N%kf5XHhe}Wi-2oT}i_v7cOS4-QT>)T2vl6Cm#-eb^sYHQN@PR|i;pSUcKVRgiJ93Jn^dcTHVAmwR)|6E$)rIam2?wH!ykusgb%vU-f?-w*0`?MYE^}qV!cMP)&^^6FPZl8bj&B|O#_f5r0+^qsJ-G`s0xRDnd-%wZMEuR%_xZv3N3Cmu%%vPBp9^RMr;ndO7f~)2-bp*&1U)0jdHld0_gHm5p)MZ%A>bT#YhrKpEt=5%{Pn5X8|g14wE}Ii0b8=@IFRu7%i!AGfFSt+EPjCkAOr53YlW<t2^ta(3r#(Z^mBO6#H>-KM2;htDU^2?nl(Zua9$?}S>{~KRP9aU%`;is^30GRqA*&6ESGT-aLgfzHH|r=$=W}ZeVpTF{)*aNN}+r!Tas7mDAQcqkv;exdefL>X4>4F$J!#8to}}LnXrO<2b`4%c#g)xo$mCmgJ4Q9umW)&0K@GW@X?)~B93mC(Wi99$b8T!e}b(l3NRHI42GL+*qQBGw;)Y4{uAJVl5dhEt%+{nw^0@n$XAbyB0zq6yVp7{-p9>MsPtB|tvxzc2Qh`<vN%SeFi79S2fw4+XFyHQZnT?w+B4uRBvob=09=TZZGeDu)io$EEMgk=hV<f2cc}HObSDR1n)L(Bve8TRa;`b%T<mL}u`n2D?`6!sk0it*nQNm)cz{G<fdqu9`Xk!!x!AzpA<)AGA(0ICP{u)9s;p{njAM{A_Jny9z_+<=AGmH;;^N{QSEgR>21{LGG~!<vYMzPf-a`o91CL#dnq8jwut1RoF|Y@ZejzeXwWdgoiA~E#&K0Bzt@)h3)^n?gH+?c~G`;KkWn=$=1A3hmAp$bJi(+Q&|I%-fYs6rCK_>(aju>FRw--u!MIsTobBL<yS2|tm*75KL>N`wFe2UDBEWqLVK9bC$s)(8|y<aE426GIOk2_V9C6b7e#*agKSqul*jtqw}qOxHzCLiYwR~nXA=wAEXHQ0{-6ve;8a!QHcjFWuT;#{^}!Q$PBF#eTi42skTYBn|LD26QCJCDcIL(stTaA|FrVpT-1qPP}-wC^Or`l@#|^<1WkuX8E&iprc$@q*3b#E*PF+tV9F+-Gf)2{WL+h5*u94hd1WQqaS3lFeAI>fkJ?OQOGgHIuTtBE_bS7l7bQ5!CL5MJ&SJfDJjmDbplr6`;!H_M8kx0T3Neo$YAXL_ef)7_4`r!y$&CuKX1mXUqCr;8RB?8AHMWMW<q9lu?E2BOOu*)P~{X>>r9t@O3K2Y8VnHCOLY>YA4H#4j3AVVW4#$N=f+`xJRJk!Q3BgP`DANS4Zc6WQiF-Wr@y^8q=Jes3ZTBOFfWM?S*scaCU}fh#^r^MwE;AUE8J=Y!d{-p&<>owZH8>G2pr4qzj$f3_yGFb#fO{$E^M|;$-93XD>pCb8GG1qlHQJUcxGxo5)NSUQ5zV32EVujLTT}Q=yQj8B>%{2SOU(^a8yUNkarMDYlvICG=$B`BWvf<gkLlLJ8L5LuJmxqrINcyz7R<uE#Uuw<MPPp>m=d!EZLbZ|6Tj|5biXP0DS1YttX&Yy&tsb5Rx`0(}2fDh-CfB;kayjwup<Cfx6wFfoAfMZ~(4AuREE#lriR(5+9s6zES}pDUww+Tqsl?mPA*F6*0S!@OPchY#9X5tqJ>p5X=2NvLTQkfQ-d)BM&xhX0lt6q{!D*Mn`JEe1Ce`2J1>My`9|Xq&7|0epLCc^HIsmLitU4zM!RQK(PaxiXuYR^$O}SJ|O~o4ceRnM;6SFB~FoH*>zgjL_6bKt&cMsjegOV3H@yrsBNwWCL?PN)&Fy#<dkm9hP-aZP9h}AmRQ;V{vjG!{Z&RGs%0@&dIsO!f?KQ#i2b}mgW8v-}L`5JS3ptrp?ingG?<7ari=EdnuPuDj}&IMcBHGaL=UZvl$r;&K}B&74;^;+CwEJ(I_dCA1$9EeriTY)AoER%oD*}`qqQ>i|FgcIKh#@R{A7gA{DryhCzbVB+&OPTT@HW8XSs(v<$pDZ~{@d-}XV_ZW1<)MkNPusyn$`VI^vQDxmm+qiSV7mm6~=*p*q;9`^<Bispc3L5+!qp}$xE78k8^6(y^On&36Ge&~o9c9#dzgv}b7He>+KBtmT1Q2?k+lRPUM{2|eTtleI~buTAxAzTM}r6ebYUM)S0N4EW;9)+$9`?d}A`>5#)Fr*K{HT*c~6n}RN#JY}Yz#lYMeQzp*PN&HXLC)Af!o4QEm(i@G`qm4@Monz1E%4_4bVV-in{E+flj7Hk4ZFANqMsS$F2OBWwR?OW7qTh5_R;(tU4(!R^wiV>3=l^xzIuw~F@lk@Py7d6i%2O>>$tS)dBT001l0xemfL8Mjkr#mXnMiqz|)g&&dq`&z$kZ<1WHGHe|gNp!XX387Zm><wyqQR&@viR+}q2&M4&1J!cE580NSkMKNO}hila?r&0zgvM}K5I88Cj$3?a&s#`p5#MKKh&BG~GS>Q_RIuPFZKKL4~mvxB-7h#qx?S0(c&2~l7}55g8p{!nv1UF<Xj>wI%g7O-AHH;h%J&M#Db?%?^_OFWvH!tWx!sXBcdo_=ur?-D8MZ?Fw9Yn;q01KXd8ly}mTSmJj`(y>w6{bl$`6&N2C3D7^6N~0xzLuA6y!UciVkkPJ_Q28J-IhC1>vrhEFQgE??2K$!@9|4)dw^6G{EJ~C0Rx#ebW^v-cBl56HQbZB&QO^<RRpCE42c$wg4L44KBWRq?44XtgseG-Ln+Y>6{ZRZf9{G@QdH)>w*N`R<OON<BzCa`!9c(js0q)9t?lv^tBsb+XXmzYWlnLPDKEn+z5_Y%0=42V#-kd*R)%&m$s-tr~a^nsQU_i<ePmyf^4_8!+p#ThCQo1S?GbRKZ(@la}^mdVAi{|IqzyGBFmkgi<MD|Y62p*hwQF{L4der5^^zN`K9gwwJca#-Rd)ze#&%q!9W&WQOroodah%IaUjtuMRBsn>q_$Eh~Y?fao{a)?&egY^0V)=T|aaBu*)z`5AX5)3lP0YAjHB}%4M+25^M%X4pRgd&L?93L9LM?a>ls_9MSQ!cUapBC%paaMb#pJspavX$v&wl-EXY(n>z?j(ru5bc9;&J%b)0zmJP^5H_5Rt^^%g_iv!n$T`mQE?INRC%wL8=Tw8{~D@(<tvhFLRz5n*!&d#2DJ=sSA$jyH8m`dj^e7kWotlN9$`I35a}IU>zPfE!y=hHWrTbtKHmK5$S6PN|h3ea(i}Uy)U!bMAn5$Uq21*zoR(wekUFhP*1y1uCVUMp}!ui9IB%H8<YC?yIYk&l)PKa&~^JNrf%F%dZE8v1?o&%TxLfxHt2~R3C!SQwO%N4+kM;c%kzzA&fA(U*<FOAJ3AwW9n@3(5NT<wBP?eBNOu+53`l~~0*J^g>H#qIW%qZR=P<sf4m4`QS)-Jak2_k#6I4hTs(i#HcxNbRpppb%pe7}|<~W4Tz!FtdsIF*on>LrYC$n;CvPDc1=Rg0MT@i*UpPTU8gmW94?rQc!yig+(J@tj2D4rFZ5jWY=c?!-gm9wOWYI(jy+wdQ!^y$CsVe$dvF3*c7fx5d2y?|@#+@tCa)R$|j5swfd=V_;CXyL3LDja1*&ElbH2UzqiNCDCm=K^<bt|SYQX4>-+Zu%R~QuJoy-AYTMj_S1gVy6;z()S4!wxujQ(@|D{W~QTULXIEH#8}B8cx2zVXKH&Is4FWIT+?FhR=|kiy%x@WC7)blJN}0*e8+0q{7%C;zNHs7LwfbugPeBBjt_1Gq%j^?A(Ev4)CnAgHUuFlxu*w5Z3pDQ*-lZNK4w`h3#35?9GmLKNtyTmY{Ccca-`iwpn!bcS0S9<4qdk#L0TV1ki}EWwQn6&%t{fR6aY2)?UZC9P%=+UxPe#s^}Bq8K>Db$dP*EsdhAjpr|Ae@RmojvvQ)TZdwTC0B<#ZUGaIJd9sMvKF)=_QYcqFib7dCB7=)(`UJ``n1a`@alH({j?#`>y2+|yCMH<U6tr;l^rN-}FZ&K3A<)t^Hf?<|P;aE8#?3^>iKzrm~B3U(uJJ*YM6A(c69WtQ2K4n|0M=79&!<|OJbZteI8QI3f`UUP0PN1+;J+dyz)*FI)VgM^ybZC%v%UWzt1F~FDee70QPdZlCj366o0=>AapPi(W0+06bhzds$&`oZ%tK|&${y0HaUaB?k_O_mB1!nYPG0#wu*oW++VvTp#JOZeZ2m)Y$=~<;xm?Mc5<+lF78^o*uUhnSY2pFXMqK`&#^7@S~qZ*0c=Y|g9TH^C>&sje6#(QCqhd3Sx!uoKN0t5hHjuLobT(3Ze@71BKW;%|7TfBfFc`UnqQp9j|N99+gtaE6ynD!+j?Ln7sNrbMno?3BL8SuiL(deZvOJDO+8ieDW>ZLQfLarlZ{rYGE0?}9l#Txt#YjGY5(biEInV|@oVRw5gWEt!YTBJfui(`h8DwX0|N`(tWm#+Je6Gy3e=XYBu)0ra2HkjTNv_F54co<W%0!uGJWitdAKQ64G6NFn^X9K8nro+dMkuUIkmTJ|k3ArsWXFSXarzEoBE76b(0I^9%BJnhzQT<I$&2!9bmz=`-+vzOgZZ?b^2S(5`O1$DJSv!!ZXfmng+Sj-Le+Kz#pnOX)5Xr}ZV%OHiA@aBy3`PF!Ox-MEo!>nSo~cR>WUq_rt3cW9Sok(Sw&R}MM+>>mL7lo5^{u0)EM~ovB%tv`vh>Fv!Ewhwwl4|2;wYp<B%^czlzz9kGN_m+yukn!bAPC;2Kwd>?T}HQl-xKQ1s50O7;$hz#h-4FwK0rI#m}Wbm;a_Lk|!eDzocg7o|a(tR#$#xl-pq$rpGy>%2Q}aE>zjb&D&bFk)f|SD%25BooU8&B|W&ci@3zEKlq}!uuRIgEj3xl3pMcM5*^vf!$}hLNR9rXBN?X$%_lrT+mIurdV27cpj9hk`M^h@T;-TW_;j)Jqa%m~VE#lV`G5~3hw2d7iA%_cA)8RQd{#oB$*!<a*Tj3Pq<qer#s=7?%kQRk3et@rh=+$!LU(@$yuLAZBJVn_dJ>aB<9xS;GMls3b7+aQFBHqYMEN|Ml1FP$*?t-np2t1Za3o=R0bNe$HFe0a4iVS$ET~CRI+RdQ=qr<o6V{R%mMG`3P(HGc8a*k|ghWHeB!S0ZFGuno1nd#6VaC(G;H50^sc;0bs<9T_7Mm)iqY~hgDi>oQ%$piqOJgW*gtL@4U}~cVu2PNk1YwZcDOQ@Fc2TSYbw5;n=JUp?W1yTq9%o%M#kTJ$48u%=Q_2-e$e_00i}1@K(ZYxxme-X8Y((Ufs+&dS=<Zz-(V}tlQo`oSA3W1};d=`M?9qpf(U#k}EsxpTG93pK-b^-@qY0+3$G(vaWU5_vT4Msu3;H9n|GT2T6ze~tO#sQhXt5CL_XLQsC6^XGq?D)kDjvPt4HxV}VfhF&vJO0bGK04KzTxantG+D^iZo5}SYvd0lwRV1o!yGMBR@m4`y2?qWH7C5;@p7*{>f48&gJUc0k@l;@fr!T-2zQG1KRQ{FMUMQTyQuR$!m$dOt_o1DpdOtKYaw9Tbz5#C*7I(lB>u}<~RjfU^&!PQ%0;onfPBa20u&%V%}jKAp3%9pdtdXgD%Nkuwc3WNqdeWWrcHbfhLHXANzD3my9Rl40^a3cRoPbQT`Q&g<R6tc~DKNPxl6>s^zDg`)n6A{J`gM(eztWjrYzTs3Lmf{g-ZPU;JU|?#9n`hINNFHnsN>A6~@}90p%OC?9D3Ii11~DE{^sGb5@M|2Q_dteJqE{9RfYLlG78@k*Rn5pVtCj@(+78n~FW4~^(+Ccv}LHZq`nO0HHbD7eIAiQ{kJKCkB1AT|s2GeC`+pg^Q8y%}Rjy^3`Pdx0&7M5l>RG7}X<A3x>D1QP?m*pdXFLePUZ5?;7dk|Vz;0Ly12InBk;UgR0jt6h_gCy4+<R;7MzN9kj6DIYbF&;E|asjug4nAv!`*(g%0_C%(kRFEI!+7s>Juk%nU0o2*|xi#}VakLs^I-8Uxk6{5a=)qdF&k;fm8?@qb%G%&5AUoVnlMq7TNZ~0!O~Z;|aBmjT#}L*BjLx4SYDD4<0fnHxrVXCdyS$n^OU51blazWdK|-?-4kS@)!c$%~H|x#>k+y;q<ASe(2og4^yBgU6StGtim%oXCrvhdLL2z~YJ;BhB$rF#%w1P5<OK?Z=%sZ`Rhb1A0U;xIi%TuUAAKdh2kEJXkXMHFyb@O%!h$vMPCou@oKRV0XreA@QwQ9yU)-~XW86(<3W)Xy$GO24j3?h#neo)By9_o?(TK)6*rLTA<>k}=eS6srxM#icsQB}VZoIB4gcP~q)hUeKOj8G5^HdPU<M(4WZI+C^@#Xn@mjf+`LRp4M)uNdXm@nW$$Jj8ICcE2TSIIK9i4F4IC>r3fGU9(BC+HlY-{(WJ4*SxVJv^8TV&J%bfiQ#Uifd_!9B_dnl>P?po6pOGl9b)V`28|@4U*x-%e6!<b0nO>rH8a7;+q%5pK1BMb_fU$+t}mVQMPCU`0@3d2b?4GGX2=wQI*EyWDM<>WgZbTepH$6T#%66;{xH#XtYlV`M59U{{G)7*o+Sc6^uab25Jz8-ojUPfi`_52!XEP?fjVbqv&Z6b`j~?@Mj>?tqn<&aU}wsHKs7q-h2V=bu{|``$vlcfbr}4v2_MiRg$*Cgmr;Gl4B_W{$HO{;l&cV^eYgQPolk&;kOJ?!$NIxKZkR2bb%gt1N(t5qax?;i(Wu%z9D+m&5?u?IqiXx-9xWtXoWOqp(WC~!N3~sF$!V?;0h<_h@&frUshggD8Zf?O?F=ig5+o*~g?-}CxHrAf)p26Q`-_;sO!s|Q%Q3M0&Vh|HfQ)A@;~!!Tks80ny@9O;KomJ2hv<2#yCZ}ySS|6(!#j&(d^~zk)wB2cD5efr5RgZqU5yh7CEJ5h3WA%DLP5+vSQ+}7fpX6@V!oyyg>K08JRMM)SusIYR6AMABPYC!1nJpIoG*$o0eJv@$)p;Q{boKR>L_FA%^!z(7Ke1BWrNPU?;|4Tq-!avGcN5YbtU@IAWzGkHfY$b47lkH7OXN)1>B20H%&1MgXyWv^mJdhIK<h<zTx^}1T~lswxhlUGIHCflI?S`8qqksX;5M6ruYO&&P(wFGKO@l=naLEe?Wtm23BeBPHw$p>TnG|WIcXtFuZs6Fp`R)9S3v$UrzJ}^df8&f-r~<UB-xQLY3$zU){&EJ5+G(=n!;2wUDtZ@mAGLQune%P=iS{(XInLz_`RIHsiUD^|R>L55Wi5)~Ex6TPrw)OqvHSPI^SZDxnyR+(=PyQF4PY#G)g;?jInIl;2|8){mj6R;Pw1DAHjbRDy{oqJ#Ojb<DB45WN?Mn|z!DwAAON$jzwj#CxC~8Kfs`MPe4cIkoQltEC~MU<<?*`ARZrU;EhwomN&`(TK0;EnH-4ISz`aX8tM5S%nDM=4t)9iqm_0hC*ZSz`;fiPk=VM4{)gZ0M8CkCR+j-M}k?#LeX1V<C{!#2_*s@Ga4qU6FeNJ9%*d+eF^+A@Zw&R5H7J$e-MWluFhJm*z7O+inz@4-6S*}ZmhV<wr)VpkZ;_*BIP1Ln*u0MRSGh^VOWY}n#Ry&4@fKTFrM#CPHwC`>9dpz8lqjDZh=!atItrd%?>DWSAxWVlSx;Tp?FfA=b+OBJN^G6u`h}RSa<3*!L&T{MU}-~u|xv_imZqiDbQ3+iVax_41Qt3AP@rum)Jx_Ajpn|$ljS`Ca;;I9gbB-sfT8fR|2>JLjgDeXI4@w&Kb=&*_7^VtdQ(siN1T1JFA4NQxPyQmKoX0VaavJOQ-3UBaRH&wD00Ep}Ur~J=Ru5ynSWwD&?-7y5p}zI;^vqM#~a6#+lbW_3WmpE1Gegl@P^zl%3ddes|6dTO;x?>Ep~&Qn#c^c6HCqr`{_gkxP3n?M|p2BDsw|EMY-!ii&thaG)#Ze4o7xVgzq!jzU8v)7cI&*nLD-r4U&;Oe482V3IT07fw$ohimL9J6I)qq=r~zAmSKdM8XKy>HUgfps*D$(h!1Ba6oZR6i|Q#2`*GX0Kotk7%nha5P*^4Ld60T2L>E07#>)h@Ij;Tp*UgT%mGL!3nOSi!6F6_aey$Qgo^<_I9fsLpcCqtAVdHZG(vQkU?6}F?w|w)IM@W3;Xwt4#Q?y817i+3%uZ%u!vqCmgo+6VK6p?SN)X_}MhFIjf(3<&5f~aOC@!dAR8WHg0B;3@fJ4L~qJoAA4HX<1Ab@aWXn>d?0|SSrC*zpbg-h_LAyyeb$U+)jI%3?oO(=lTff{rO3ew|%qXPg_S`=_Va9m(8JLW7TxNu~+U<U~SG`{`W;+@z-m)m&QP*!`osZHKLBqe6|xlP`iGj?;Xp0iG_Jh>{qWGtOd@AbR2saz#n#8y@<8?kcb;%Ti__s!VmR1%LwEIHqaN6pAkWyVKYA^kcg{2be($eDxIB3GHD4haVy;24iel+W0hRnO)R*_lu7*T}51)N8I2qixKlCHBxY8oD1H&5e7^v96@_)LM0*0f{Ozi4j!eQir?Rp&ODb(~GZ}K2##9f22G8o;xDWmAFK8Vm2we={<GMBwRz1s$HGgQ#U5xnLpm?Q=OW**2SH(Y-%(;)s)(4{Z(RHhQ;#Se>#U%=Z~=@ByRT`8*7oBe5!mpj}gaA&iFf7UUm|Zt|U5+uT`wnjyN?RO@^)_lNga(pO4)9W;R7dQzj!q2p~%GysYqUWxec?NkcT3t@5^NYVrjiis^S63f<iCLS(Or@rdYFa-w<WNX&M<S!)&5{KjM*_3m?O^E173cKcO4-#6nHk!;is3DM3~daNZPqAI%ITz0F!s85DCbj^-OYV$=Mq9ac<8+vGJ-;Q`kG{xU)&y_59*2IXVE4q93+0R!;63?7o<MY#b-E6NZx6I{<hNLGqrs+uOx1%c#U2ios$(2}F&y@rfYsyHYIpeLSb81_2D$PCTlkR9!8lp_6bs>$6YCo44XQW*BuOW#HsAR8K=|0VV_8yDnn~$;hs$R{<3{5-}6FJ3mZ5q$D3z5)_wTqQD{Yj&3+CNuAo1GC;db55;ynC2@G0mftgSD|7{VCU|Q%7TurD(<{@7?a!1`WpiXXL-xEj1_qS1rA_*h@|-=jdr_s48`4QY_5~-I)U+2nP#kFnZ($h5doi3gaWfjmmjYkHNPw4OX}~FgV#Dg-NJz9COiNg7J~V42p{i3XO>iDkv9_EqvHuf<o@5fyZkm)B8a`OeOkA;5ZC80K)+n6!3t62M-=P@ZbeSFBlXO;s8L%78xWyMJA;5fd~v}P#DpH!v+l)F8Df>VQ?I318MjL8eE8|#4#X9@QBi=qyYj%2MG{3PNwj#%FIQpO>{Y8geYfYBJ(0RB=6`n*-SRCAYIq8;)o-mmc>Fy93eKG%*oX>zfR9OW)goBlAVDtHz)RDGrcYQ(NuMm>cde3Lge?=Y;2{wnt3Z56|L?gpRPxDai?l0_V3~;rziA@(N$Yx8<up6Dpe*NJ?Wb9<X(%lGueq$V`RA!k+nm|p6_-uH=a+Hc@=d|_8i3${YmE<<lV^1P5Iobp(;tf9}$^dcbjdm`R7*u+*?x3bk07fj`;Fj>H2vtN|7YjRl-Py?w8mfnrZ2`Xns}CHdi*kO#+LStR!*kDQ5u$Gcy4g7!JuoF^QySA;%o_4%VjzLJBBPc5KZ2!k=6)Tw59W=LIjU$=8P;@VQZR+}km98FR`K4z!sbq$pi19*XGbV#ab@Y(bgc;qv?0siE!4bKV-S574^EE_PL)^8ayr(aC}G-mAss)j<uwXljlQfaFubxYd?;b<@%S;M^do`3N`TjE7<v@cB!FB%i=M7SD&E^1m$y>)B!t??&?dBPf2~M@?tRiO~Ygx8hd23d=w}{S!@IETLWh<S3zmIj?1bZJc6Ns=yS$p#(S7lZWgKL=~3>^x&Ywm^8t^l!gYPxFNtOw7%i6nVsl%Dj4FQ{SP#-ZrA1p_zQ%VyEWh(f>iux0C|8eqC!A*P#maLZ<7pEBicXLy3m;u4oDIJMG9LGW-}U!Uuo?7H$?*#F8>AlQ=cxbe|1>UOlTXdH<So5<Y8mx6;``7ZxBh+m>be?0UV7sv^?*4<<;i2;k?feAZz}|vxmZSZ}l5X9NlJgNt>VoS}h`0B2kWwu5+fqQ^Wsm1+hFh1!;OCvGQ>hhU1AZE_FF!I6fmbTOb%?X@~T~*WSRRixE~0_W^@&o^sJ}#A5dzm75m8GTrf;onBQ3d#pp>qtzX9Eu4I24rpD}d0B1Bc~6Mo+16m#juVh4*yO@<rVQ9!D~rd$mfP+y<BqL1SxeRn!yG_Vjh)cW#TyhOwg!=&c#mahPM5EHE8gGI7W#TT6zQ%BgxX-U)ra;n_>F(cMF|PvQEum$C0x>@FcseGUS4zHkSe|?+b1HFUfI&MGq!x0_YAHm1fH%w_rNPQAe1F0@kv)L9`_RA;<M+bwo)>5z<MC}v{!E+)O6Rqk#?g>#_oYX2=wm{IDqvlyz#EfFFam^{lTI9u<LW?o^TNC>~l1DPH`$^pAD$HX97H)=X}d0q!LTGIV2Aop9$6Xp;aZcq7+3z%XAOC508<)yd}OEh>*X@P$6Q#SAow74-7dK1`q>c=)xuB`+qX^_x`@ej^gs(AqjXJF~k#2yCG#3<i*7~N1^ISOTwb)u}>gM$c#q40Ti1o8DQde88~J3DaT}2j^^-%&==5Hf`AcT4vCSKC!iX%k9@qVEGS%F{e%L^U9U6beme7UKJ>(d)m~UQ{=(^835oJdfYyhjdMc#weLCdLDKpTiM)g=}+2Ed*Gnb_Ouq5EJuE3B;9KzrEFWJ#wbA{2Vl^K-@tV-(Gbk8-(n3@zSkH)4oX{ed+{TcYtPFHGxbVQp3LyyZIDl@ur!n~g>11Oghs8PmkhUI-JwtnJJfJy#t1vv8YvKDEgAJ7~*GXJ5ZPot~d_;%$^f?tpR-kukz=L1rEfrdWKJnvT$mX}Qk2~af<lUEnSS>Od<5{VW9mLwt4wc5WEiYy?dZ+PJ~DR9gSmO4d-Q#+D}n)WBecg;~yWw|w_A@OrGHTu5#(XEM0!19(8%O!s*bS?=h`@0;lzRM18>X4JZV;aKzvVIMy)o*65Z9_BIOiJ6*!=83|s}mr3=EZWpTmW?MXSGy>7Ph{py?1b>t`rkxb3y<K6}LGfLsQ2+Q9hdHZebt@!`z8-oNv>+PFB(3`?43x<FCEcyD2ksyE8mM-oO4P0NF>-sXFl8LhEr=u5Tk}d>p7V%0qc9-g^z%MAM*m6QHdMvGRv&7@EniZyX?&tBa*3Zz3avri@TgJ<<5Y3VEW5V{c4&XM(+uxbj}OkajFK>-nX<5J}UTd-0ChNR}pyEC$3sQp^v(EigP2*-a@o+fi)zGLKdj2eR%4j<;=;^wExV%A-$j5X6LQTI~K#H~I*duw^nC3;=a||3QH)!$4BSnrSMg4te6R)|436nPJu=&z+vB!XtSor0z`|Y4qgMojT%)8fqta2$#v%DpZ&&yIi=yDTt1zS~hp^oU7Ycc%6M_=V(4;Br}tK#Hu*}ZMdToNZX*29N%@xjJC~M;iu+9g<@bHz@7gA5nN(&55S<{{=ZNJSsSjJ%uNZKz%!dDID*ve2m#_83W#*sh&{Fpsp#=egUW0z9Qd(9LL0&bx_h+Q8lgH;a3o?sh1_&$hC;jBk*TGI$b~p~BH`X`fhmfIZ%G6m>8$W+L}5$um44BJj@y%ppC4#AumPL$1&+A;a~WZ-O8w$;S@PB`-<35Mj<*U83VPH@)$r;i#l50Xos7N7`9WNwJzU@yY)1S~;qwejS?z%*5E!iKNlL%ZUbJO*4>cq6zGCEFoTuti*KoxABUzKzA}VY=Tw_xtZLTau@CV=uq7Ly1!(u+D9G23~si*`AY^UEBfu#Y#4M4NpcO%!|&#~*iH^P}a&JzJ=k2p-qDGkWtp&Bi-U_J#1!kP*k)W=(uOrARj1WbA*9!`YNyDsLa`F)&)|F_?8=|eCsL@F)tfnux~ghiS9tZ~g|&4p9gd4**-6;aloofP+L-MgQylk4pKV*e23_esbCwpbz;&P}&QYSNGG5^CXuMkE|61z5^W$r-d$XW0Gp#@%q?-g~%rhzUSg<-#w_m%Ezd<gY9f-@9PjNBVocS%E0{03^YAMZKb)<Te2U7)?hQ@}$nnzSGF<v=+<2nHhP)xN_{Z<dth%JdyyVJ}+x?STE1&_1nZBz)V_apk-N}KDsEiP_n{i+J|Ih-XJSa>#di!ZfKvbGoe7*BB>}~$MDa;GhF=wbHKZk1mAtcR}Yi2{=sV8eE&tM4*Oiu?S}iI$!57no>!97otKQqzkw;Lydyzpn!8XRbN;KV%b?{P<}F;|ekUl2D~S3(^{f8--lzT1RwJ+dpV+QGc`94{`iz0ef~C9(ct9rOX~j6xN;P@=(ko0oh~nEeECY7n3DzQp0<kpNB4eo>olL^E#Ztockmjf*$I{o8u{4&~_nwr%V}a)vIFT}ONt#L~2XDuq^clS%wRe~)3&PF&ysIY`uuw=4UF$F(N>D*<Ij{M$o+UuVzQ2{sk>*8Ud+g5c+Z)uB67Fy0Xn>adl9qUa=<~FC-GiF9v;EP^xY}xHxC*Ur)|tluN-z2xER2d#UXaPO0Vutj(Tg)Zs6R1|qUZw?>_AqC@!V4CP@>1OupMSCn6$Y?pVOu~=XTz9(uK}MnGb&R+^cZX6z%|y!NJ(X)B|r(%6^HL=|I<bI-)m?Z<^BVQp<U3)cq%^tmSs%B&K^q7+S-i1!P?XtBSZ1Ir>{hm__<eCX@&|yzOYuIQ#5_Ep|Eu#*KjN`m~r_%rO8f41l}W4W{y`@Jguu>3X3e8aezavK2-gOT0J^!ND}27J~$nAFJwGs}gg5rl>J!?^KtxK^YquLgY%DpqUmpb=Q+F<pjlHi^e=MaD=VJUgfm-tqR38Gy*5)l58ub*n)&j{5*FrtsJr{V*S-BqpcXDNodbEx2ejit-=;wB=}U{ak9hq%CEA(Z4%W4<SGoepAF~8mhTH)bL;f`VbVj@_J9?wj3V(k#@ZF}U7j<W7Fz-!=Kcer*S*!ycW%Mi44mxcB91}I80oN+<ePV<XR3WthsoaZCa%3Xnz;jD6<Ri6!@}2-Tzmr&B=z0@S9LuYJv*7;C#?yjoWz^dS{$+0e`7G)^zmiswnlPDuO6Exu0Cueg54|0g~`+CyODj`6Th}Z_fI1AH7v=mzG4A>gZT$gLAgH|tD^sf?~<bXZz2X;bjpyq?swAtWsNdFOq(Y8eS7v~Sr9qmH2R&FDvtdrPsTh}jG}E-ELjM9z!iRRr*3Y~_KuWC-V@gK%s_;{AL9jKk3ArNJ)UM>@vskw*@N-b-uhZ?_W;_dCJ26fofpQF0;MKBc=YVfn_xY5n*}OXz+cTj$+7FdH|`<Z<Fx{9!jCGCH)u4Ah~WI;Og<-PC(Ld~1-^Sqd#~kqrgoJ6xNo8W$YHt)n9^}2;AR~K!bi$E)T6bntc5@}70lO{Rr{^1>p)&Gu@^Pm;q7cd(mMPFQrU)cLhoQ$fz4sPk2BW^m}{tjqjN-|rSp{nj7(6eNTDz(zQv2C=yo$RjCp?&UrtCpdWBZ3E7PEEVWR&PtFgdd1)?>KeZd}jsT|iq{i$29`Y(Yor@mLX0?LK}I8ESm&r80?HT#~Jjbdo79#Sq4iS+v`XE2mWcUc|pqMUQj;>|?(_*`uMP+_Us(P3A(EmQg>Zh(OQ7XH>t+Q?1$Dz!uIb1mVMrf3KSlBB<c=nzg$Z|4vkYyWa`BQ}aiwUj6*;!}v5T)za*8<vJIqoTBgr9;f!MEc4g>3-=oO8?!{*NCxg+Mh|v1er20*rS8!;g?~>5$}W%G_}+bgb4W;V3PYLNwK$LdLRF{9_)2ZPO_=;7XFFHI;WS4Z<4ia;q#&y;@^3*x%}sfg+G*k!i!H4!r7m9I2ZU^*GTWnPC7j}I)zG&b0qy&--@7WVLKa4k6}K`CNJCsn5o-(46FJ)AH+kcU|%@{nzc<cMaO?xo8G_lFjM)Aq*<Haj1@btO7wh1%5(u?Co;!>aFZa)Tn3YvelardXLndfWme}5D-awq9w24lUDjtOlSQ?W>j?KRpYu|u=O>5SFAtuGo&X9^c-&B^bGScKPUsZhpHw6l^Ru7ekzDbod`-Vdc&t_B=mh4yias|;ql;`0d4cBzu6YUmW*+K*aC@Mm?LPz*$*C1b)THXQP8J<h;uF%P7sCr=_3rcFEjHkX27<`AE=H}K!wTqL^mx^yIo8y#@FBN>s$ftdek1$OL;ZkHP5$!*JqzF%Wz!cwNet|%!~KVM1e^_}2Ts29UhMNxA)hPD(19O&;?A3Y1{R5nyc1#p4Gia32OX*R5XIekDmwE{lNbp+pd2CX>rR_|Vmn@sIF}#-On6+4Tw$f4G4`znodrX_Y=z29z{Xe26;N39BQ&tMg3F<#elvp-X0VrSISXgY%ERN340OlS^v}H0JY&El59Anm4NXsG0J;&FFBf)afV_fg@(x^YAbI9-Tu7-Sa~TCmT}zIf6zyAZ4$1MFqQ85L&t%Q|z02%4X9jU>dH}diw@H6Sv<`%2Gd&yoRU3flNWIk?L1r_h+DomUb+kc#gwRO!a`$c^_w|L(goX84oZ>30zBlw_YsFpA+ZNJ!DYgJeW6zHXnUq0d9&z#c_Jl@)G7x|0s&A)Nc|JDQ$-T*-Z0Jw?)B<duRp6xX60T)KXh!NjG}cjy$97L2?pqPff4AOMWf~%6rwCU0FA6RnxTF5bvwbi5kb@p3FNFt}MBBEq&@Wp6`?O?=dz=6DAcg#M)v^33tjYrD(R)_nFuYV(gawb!@<W7$`9}>%HjUC1WIRi8mm$5a5|Hqwpe)E_t);^334k_vLqRmO<1y3T?x9_U0gAs-IQ)RVN6QX*;g(>pe)y0Epz$32zlJx3uVv#=!w)AV5g1OLiz=e46<gk;cy^rZwW)I1M<i{139DXC)qO$UjVl{h{1t%8gEW<vu)AppqPxj~_W_91;V<R1a^ZQ+1CVlzUuSHTyVQWME+trbn|4*!g%-4@OIY71f+fb+{b+PrFtY^=v`%)`sBMQI+$Z=?k=@=VLij!UWs<ex_uN+vNJqiPIqxoTDs%I6p2qx;vEOgvJtMluuJk{l5pqfp<gno*xI&b|TenkKC(6y=G6OthBcWWx48~W*ontn_hYV@5WCUW>t>&(ix&Sg(Fi6=u{1oYhY=(li)wCUc+l8C2soz=UqU`Xh8rd2Ab1l@@CH(a62z|OxuIv~F@wf=jMA7VtR^7Fzxz$~6^RHr##b>@bOU`;2c=7=&@P5@gMJhuob5R1PWe_ADk9{GZ=^||cI43KLcFduWKgvr@Ln;~wELc7dflPJtdVEGlZIwLHBs-22?K2O;eE+v|@1*~#*fu!TDZ#ZK=n(xqu|Y<|14&41Nus~s#h&eB^t@rEgzySrpH4uOgQW=(-CiG!G51S*nE9(M#{75~jJ`F;+YeFY{T2nD_6}nJGYVDV&G0xrWb4jDb1-0yaDK0Vg|CX3buRshxVjq+P^geM`cUu(MaC2(x(J|rj@rVUo|58QU}bM<=fkTIok5LcZoxPj^Y-3pex2AK{1Po%kk^Y1is8lr)2ex|ny0Lkk$ZI+5a7M||GAu2kQmm3cww)?$^l-assctDkzf6%GzA=MP=8q7U!fPgHa~69O27IDL_)e2_dw+6n&)KGiya94%eZJYA9MRM4}rL*<`*gXRI8xBK?v~M1+;f9%tUv4hA`-`orNMCj20P(1Tkl<Ms(chRjvp>00l4|-Fl3P)AiJ=7(M$R+!IEY2Mg85)0JSua#`7RaEZlY@Qk52EQ<37Q|Q9-5ygif<QzK+l#dz_fjVMvo+7_P-0m_!uo3o$`$qx=)X6}dssgVrt|0cs6$&BfQ3(J_hLDep6hhAi@bk^VEubmf0;FFaOQy2e56vb)38aPi?SzDki#Q3c*C91!wnLV0stA?JKJXK~e($qQFzj1^2Agu=e~NFJeULZl3`QcUGT9mE?*TJ)_cNhy8(5DBU_WwDVY@SRQ(WGv4;RWX!vYJWf;9EK|MhlXH*o(+)(H$a7st2o@4eiAG3h>=U=eiH<|de(G*ERX%oo)R&_%6vVIqOKA#8Oe3Jy&cv)-0SqSb(&70A@N{(w*>RkPb1-b8o-h=?_WUONaL-nzflE=`{gn1HLvKsF;<^{@Crd3Fu>`{WM)TboKW%%}z@iSd&X_q!oK_Hy=LCB*@GQ5)PYh!5#>W3Gm>$)2K6m3G00U)Tc-&;%M{1D-84$(GSRsfx$1ur|xA0s~QELV*RQ8^XwO{nNI5fK!EYAO}VrKC%u$zdlfmn+nh+oFG1_uE)9BN61JJA6zsmWH@bgL$gFD7yAV#s()(B`x}C2IYj~?i>ylzjZzI)_2Q6iwrpEQMMRa~Mw6LDBw33Mwn>Ot0=p7iNGp^EVR<3haR-R#bcII#ML^kat&9o>F#rLyTUKXDWJp`x63Mk8pOCGn^~k~%N)OYW>)@F`7Mb7n#G_ZP37KF3Q8}c>WAbhB%+bH9PMOdp@nZw@wbEPMMPOWh64ib#?%X6;N6Vl{{frS3uz5=@5)p}?7&y2`K%_(9G@JZL0bsd$<MQ&jF*Rx0O;TPKl|SwEg|94r_!w2h7B5pSbyY2c|M0v9<^BT*9MQ(xMW@?)4ATr(o_4G<)e=9tWAxh7*rOZbnG=@dhY?<%_%=CtdxodiF7OD@R+{T241BF_wqJOKGoeRW@6jTglH!l8*5{?s7atG}?{MCaSop4H%W9a}*m=UtrAKCy{x&x@I4f;dV+F*Ds{nVAP!M)U#Y~Wla2HkwvVggY3~oTy1CcbL-5O1>Krqcu&93-=YZ4NMZ6-IU@QPV|wy9`_r`o;Tu!eS8mG}@F0aa<@8e&f^c^f6iHcKep)2RB+=RDE-y|x<$8e6l3+{jK=egH_%IL<*Nm(ICnFkII?Mes7W0*XEN<0Hq5KoOR2eWyl22u<ct8Qgn7BEkkUe4#$Zy_S=O@#jM2Ieb}^Q)ORSOqoBhw$f{C>q8qRfpwX2C$0Tqm25iJL+N7Hd5nXXH@|7jj)P~lNXsbcbs8J;!Gq@dQ{ebrH){3^0iD!PYr1z6+Ah!?xt(Sy34o0b?Wk(HN=KQo4x4J`mw@>Eb8(&8i|N?R%ganFb<wPb4+c976!TwgtaUx((QOH<oZG|)ZHM_3Ctk7?Jm$QW7V1jdAJukVX)v1U09(|vtYPctGTbfQaWRs~HY<QOA<TF@)x;%j2LSgYDGKh>k(8FdC+Vt3eMq}E2XBq{Y%(Mf<1D6Vt(CSn<)75C*jV`%lu35A8$w&+Cy|kWQiQdAD33H1>2?rKn-9w2UZ*5KBwDz%*IG!doCAM6H`mRo72AAy11YH2bpo_|R>^OjyzB%kwOgq{vf@WTA?#aZP&5UtnH20q>C5uqXoTII3&55hJ7l`Wf|(%Y1ZFa+m8Vx2>9B~SjO-mKG0`+fPV`8n!Fu8~CCF*!=3?KG3A6Jv>FyR`prYRUwNS%;HZD~!Z6o=a+$B#{GmfV!f|ekct4f|9U*+NNQxrB0F)CSaH7NbJei<*;A{RHaY;%ebM@LBztqDY(!hWZsc+D7f_Uk=f$o&J2i;8cgr~Y{86`c%%H^LYZVC#{)NxSGl)F9~*aC%0d)LW85(p{!J{PipX8oxnjY%V8cX3R;XR}ahios-e`An3&oVuk4^i!T7m!+PC9EwRocGmHrS($)q@w>6!RLyT(;T#R2EjpuA=D1>I0n<gos6zRe!V-^vUy4n(#FT~r@I@@5Pp@R7MUi@<ZnO;~EBc}=$pTAPz*&(;M1S(%ZC6&BJ5Z5Lv8mvN%6j^lAhwlE<<$yh>GH`(P{Ke6$cWdm&lH~8{S;;Ssd%sdfx~Il|KQ|J0&`zkx01I}|?m2HOmy|%XBxerT0c`}T98n6bziMdf<S%~3Lfv3oOpttwhA>ISSsFJkz{DVisdgrIL!h0)79sH7PUnyZVGYtzs%SnW0)*s`oGXzqf~-@M<S&znbAa+x1jR^{^iX|>TVyaXj4v7MJcJt9>sClvx5+g=^o%edHs=Eba(%i(?!tl-{JsmA6{4Er_mi9=$v=`Bxrr6Rae6+W!Qbixd5WrEDJgLBrAEv7U#hf_TMiaAUdjlQ#yHY$UR~*8eU;iX!qTckqEGatay4iG4jzl*G>|%^++ff)V-Pk@58ynD0RafRI#`mz{G(2$?8O>zOMv7Uc^otm=*(g?ci3-8q4K3rzJ#{CzIVnvD-wlp0hKK!KTEFcigQ%K&C}fV*k%b{Hyt|O-+x=n*e_0_b4>^!v}Oa!{Fp6C;BID|12D|Rt~dPQfs<I25t7U4$cO7+@v+hPjqOIvPw}S-?m30Svp$-G9m8H4p&gmkcimD-DP>CfQgTzHP}>q_m=7`h0+|Bb0=WYJ9_iePMT-&V!<PL$+vlVFd(QU<B~+l|)Bkq))O7FnsQ%Y<PU#W)gns{6{#~M+j*@b|_!Lr-KOKkjz4xg16bJx;#Q2kTccflY2oo;89)2oU@eV$m(>F@&H_H~oFu1lc$)wC-Wb4i?hY`W37!?vebo$^<mat)lIz%HJh(jfB&<A?2BV;*QQr!P?vV{M3TYF|@o#v0Mv;AC0e$_an>jA|syq?9wi`wR}XloI{|DP9Ag?;|Z_pV-Cu!RM4Bn^$j{UprvXm?lIaR2ZB=<*|d4pTC6rp{W|rnTcr@;$<qi;-x@kFg>AC!=?3I_+CLeNeua?;{{UP>2ooTWdz_e-xbVkb)}7RAdN0_I$HmDoXX_;3;88NBC4eI3bL3KF7~Z$^T`J8cfmnAoHb$W}=<KGN3?UK!G3-5;~|fpfCXfYc#3#O%l2anu=`0C?P;Lh!q2?`wQ7+i7V>;N7wt$BXsu-;H2X0j+B)0sf3Y2pb<jLrDNG`C{1)q>NZ3dnNdR8@afC%Unr%V?nzASl_2%@&axr&*$wAEefVh4o*(Kn&VP5xrOU{&Wk+tf^8GJ-{9(vHtHi@~T^y-Q0t3R<7*b*=MuP$6rHq9*1XAOp;Is-GNcG_?%PC4a+L2B;qx6<dDeOA=h~bbhBT-5nO1r@z=?_va;gk;{8;ru9a>D=Z7h$!(Z?{-V2!A8w^vCo`f7MA?tdn>^AptGy_is_QoY5(ieSz=OHuyuIxofS}H~heCxI<0$h{VofmsK~^YpGf<2oYwEz<vkc@1!1`dQYFvAB0rDc8Bj@z6b~f5c%TMMs>gacM<i65#tNH#9kP?U?dpZOqB6yF{I5vx={uP6)H%!g73OESOdZbQ65lGGPkZlL!~fV(*z7GRA}Z2jKPOL9q*jxv2a>uiLR?@Go7Mnf?=L&Gn-8nVa@DTo=WAj=BctuY94Oc)6n<=Z*a-Pv0N8lmTR+ts!C$1Td`_VVX=5Dt^H4p@i)w}Oj#_B71f0mM0JDyBu$ov<$?xdG$a~);p$Ow7s}$bQp=3`P2Cp`zI=E&lGSJ$yr~<F=1jGDJbO{cFiyiX8ZIvC1y*^Qn8=V!Jm_F=IhmN4$ULydxZ+x2_UT>XGMtMw6Xx+Swz(z_?<Kj~gtL)sS_W=ev5T?Ih9j%N+2%p5{>V^mxYAUz7-O6fQG9%QWPF<W(;d@?EfmnFVjhd@0}5^jYXns#93*J05E(c~pfJ9=X=XXg#KMqH^0Z981VhU#x^8gsxsDI?;bl8C1lXC)G!2oSSQyv@bpWEdWN0qcWkeQi><WQk5iC!6jV8{JH@4K?j4w@5m9e#a2Rm#@OW|F2)!Jzd?gBr|;M%#^cOB5J7zGw7)nEkxi3R`>Apn@e1`p!n`oIpA%3A2aWu0Y@EL#b6CA)R0muQ_u5kZ%Wg$3{KMl9np7wUx%2fJa5-EedlMMP{UCM@03wr1*T>8LfXHQW*az!4O-I6~#b-k<>C04Wia)ek9qKTAcxG+bp_m<`6RRXNLA-U_y`;QeSiFy=%R`=00cY^mfiZB)Pkg(9lFd9?GoVf`^=nfrsGqNw}aMd%<88_5{oY^UBk2hK72gzpi@M!iHBC@w#LN>TRMJPfihbbaudha;<==U9iK+4sV$HA1ZbaQr&XqL{E1#tEI$r5wJwn)i1KA(SyPMVZ1#HOGIZJ)e9}f&)YZhcC)0|G85dpZZ8qf2tofUDBuGd{I8xvmeq(rG&D*)vi!6{<DPd`{7SWVgHMg13f;cFo;ZKFx|Q3%lJ<p^$sEbJhqE39eBA+vN$=T->Vss(|k5O3vCqXIJYrYvx})hFUed;o(n0f@Hae|oBl*j7P`k9jK+F-rbH`bVF6jxj=D6mFtVD8^;A@M!z$Xw(UD(OTh%I|ToXkSSLt-DSmy0%wSDY1!Y6^$WTWQoK}AWVN$;;OTZ2Af>R8&xA`FMK%#UKqCkZn&ZqrARt?1EBF>k-GE-)4ht%c>BMpNZvttfrMCYS`P7!6y~t;*8q8fIzp=Us*shJK%#lJ`<h8n#H98iJCA@B!;iBBwgSW^G!OY@?1wmj5KC?_T{--bk!X-E1EIuR+SCY2!zd#US^q(V0F;`{d1{QnvnyL2p=vocd7^F6AvHO<@f}>7j0_y?xvr%Z;r~S48~|VNJuPVH?dxmd?$qM1A^*spR&srOej5dVMrq9@(?qR89<iJls7c4UuU><E5&B@kGL8gLT5XBU>K!ChiDhv0@q;)yib*h71|{)y(3yid-cVZ6un6#A2{>t<9aA-{g&P1_YaDx<pPqnGE!djHq#Y8V&1S(5K&<)TX?0%i8Hw)DA}kKTen5{qj>Yh-#Py;~*<lS4@bqb}$vSLTcT{FSAzCl&@sNgmdAr$J6?!_U8<)To{|O>dA2S8B)e(SQe|UWZ~tcPGER36j0ZusER=Y4u-|@@Kp4t^7ia+k{R2y(3?2$!N@z=){^vVZz5?Nr<p9LiFBN%X)5UcHOaK_wM&X%rfb?%+#zGm%^D61TTs_eW7kzJ%euBdJ|wGBC#V9SD`V8p2dge6thQwPecMR3%4r-cx;V{+FLj!x2L{$KtT*%I;R_gvis5MD<!|f~yphaSm5S+4?;ekHrp{cIRT9v3ZDf;?a8LEr+8Ngl3QK_k^G@_Bv<j?E?V_M;R%vZLRW)s`6pRH60S^*52Alu`(fLEE_sSq}6gUM~fB*~F0q@U{2S^|T455H4;7aglKm@o154M1|_k1uvoQ(59p<6fs4+lGnfcXI>0D*gO$A54LY6h`>K7F_V6+xs>3Zzi@5Ge>60W}~$QWOZ63VrSX;Xyw56c`a7CI>hw3#?+n0Pz#XhmMdCUOG?~2I9RbC53Q!7|<Y{Lj21QU}#hj&?z7Bs0l$*3Kj8BI&dl!MN#N{&_EZ5gOPZz?eH2xHhk!JfR3O~o6;QtNgZNG#$wr6fMx_HumGeb@QCb?1M_)+dWgRV9vkSuggybv5yCEY{HZ%$c#}1aRVN#XOL1B{LJ`{(bA>ewU6nRE?s{Aowj7Bn(7Kb}OQ?HfyWhLh(2BRyACq#EtC&c2a*?{&DkkV!MT>02acUy#jw}4GVG)dB5xNT7>rPGrV#m3#`+y@Jg~sD^4N}e>wh&0i<Rl~-(@<0i&1&iwpfk0da!M+~r~dGt<%0m!@reKhT>Vs4<tofo9Sj*}=GgGm3DZV~5?dcDvk}(~5l7HHZ?$eVH6!8E3RR%y73YjOvkrhv@Ou!B$}<N6po~=fj?f{d&0JYB1PL8=0?Oco4PRq5yK7Tp)pAxufk5bSVEhAG4b-$DjBLzlS-!841V|?xTvWJ#-qF5EMGmQ_(SQGA1r+Imh2}tUfd&@{;DQHzAN6~zn11Z10~0}x@v($I9e<>w;2azW&R?ekO*|mc`y^7l?mViP@OD#l_|sB{({h!BlI&CKqt|g{$q{@WpWFH(D7L%IME^imyfU*}sIX~hLyfpInT@t1iukCU%F2ojkk?q_SKulzA_KtJs?3Kw&I*+w!$;PNtXHP4R6NywzR?)MhrF7)sL3VWCFS<)M<;K^D3i%t)kSq5!<O-2425g(ibO-jx!?3!x0b+nMeE^!xT-4nb<(zbR<(m|KGo&Xq6w)@){1Q8$v_we2&R&#<oCI<63_tCKmZ^f5XvJGfjk-}F%ri49`vC|6ikoh^gty{RVW3Kj0B1>V}Jkv2*LmX0L!f)7nGl057e(1qr$c8+(bh06W~uaK%E8Yl5x}?C*<GgVz0s!Cy=({VKU34>AlUM2C9<SaSI-&wWlC`yE|6F>*M4Pl-k=_JCRRp@ev2K?Bg%jp?rR0=+ya}<a{NL4Wku!N3oka10sjx`-HUV1czrOc27mJ1)Ya9LhXc1P~JItU#N7KPhz>Sq+YN1oLClS*~uJvQ%WRGw7DJ;j%wnRuPq{Iy!qC9dp=|dm*}MlT}n|i(_k$X{Z0K<fjCkneaa<$g8&ZO>`jTG2qDz8(i3nZh%J-X!Jy)NQ|asD#IJeI2vuNCyZd^XaS>y;NZ3Y-f#|O|)vg8eVxJU~ly%pVWTr}xKZIRFET<AhRI}WJ6SF%UTey=>qggHtnN=YWIrGqKn;vF<BwLj(SHS!0eK}jg{Acq}<Lme8DG6YupP7eQu2_nPl>Q}?8{bt3Llj@JQl+N6^{H)C)RkrEecTgRKz3C46Gxs#LI4FW=|1}Z5uCR#ZlTm;!gC|kP<P<{xBoisJNyb-z;1d{P~_9g^!rl0`D-j2YmbCfp@=<sCH&pLE3`NUIpTCG;Cq266LBwDE)YD`(ebI>3~qXrko0+sd(#O*%ZQ`)j2OEDsL!8rjyjQ62_N6zVGcI|b?6VkvebC~QrB?iTDdyNHR(V|xJO#TE`=j78J~n}YIax4plH68Mo?Gkjde<+W{4k5?qI|8fIqNsy8FD6tXa@?U;1U;{x|^3G_3mH&#Nb?o~wmM$>DP>^dVTg6!4gzpL&2y=u_q@9vv68BtiujZ-0?yEK2EAP~q?Cwx)2HOeTRov;#{U{cSK`_!#malCE3CtwYSrDq2g~Ww@=glt^^8i4+PiZ#qX`sfAXJ8y+ne#2r2h(&f6bhz!If#W~7NRWZTOop0+oxP&{2S%%Q|+mxEO%*^$h(1z~)Thz!#ozD-{HW;haRiwaGW7tqXs^pYx*#od7)|w3sMPQv6*I6v_`dQhQAkCv;i#{HhFQqIKWD@lKN=O!xxXx|lCz&I|oQmxsHsMBslOLfUCK9^A&m6YSr*$TOMPf9WuF&WG&^MJ3lZv9a<RL)DL^ix=+jN&=ZFppn-ZDyK9dOl##zrniiG^Nw5GrFYibvjwO)1fwBM*wtd%5?=>d{7RI#=Rpx}*eOo7^M3%jo?Z(K9JmteGIuhkgu}<9mq`9;OXsQcK>RIi7~)Q*1)$wcGWfJTtr|yB2HZX6UYpq@gt%P9wCYCz(p<l{tCDyw)`ntOFjo`H{4ToHawW^X}?G*~yfjawZ2RA_b7TDBz%l-yl4aIfz77?Rw$I*fC%*GO9%C?FzJfnIc<9)Dw|*n_9HdwYqJw5s4@<VyvWr<)n*`(B^zB#MHA5AV=(qRM%3)!WEW%%UY9C|KfK9-?pgsAeAjM6Ny?Wx}41ehy|Rs6=v9a<pDo?Z<=!s^zQWzfl@Y044D+?gj8LTlCV0~g{(~&0G&@PiJ#7)*H=j|j}$voZhwd(B_07x4VU*oD2fzr|MXP3MnEIxQvGUkFMS{o82SVUbH}rMvm=uMy!ixGjPZWv7xx?*Pn0<wQ8ZDVt~fpO;oA6ePjGW>QDbxg1c5PJ{wL?1Y#1Y-rhnhxH5LVTmkL8z%&kr{frk#~=*cHnd*(o)e!nv?x*!O>9svU1^(v$kO4tSRQ8fYy@2}^2qeed1w%eWSdebPUIIxvs(dDV@vqSWyXrrt2+tDV2+QvB}5jVMDqUTd>g6hjxMm)K~dq;^<OwG@{>O6Tq>2_Y&iADN2jz~Wf96z3o^MSip>)Pp#BP4W$%{Fi;6OY49!jwPfn%doBfgL5F1(^YrQi(4YgJJqmje_}yd^jnJ=lJgz7Kwf{$e9jM=PW_;U3Y}=B^zt8LTxu(ZbFG@Vg%rF$J<jM2|b90Y0NGhM#n_Jo<6o5k)GT!$Z$O`IwI$65{S@KkbVER>s6hZRP><d72Z7lMr?{BW4^8!TX)vC8lx;n_0Uz6?pIz4Gpi)$ileh|VnCq#Mgb=$L9t~if%ZTZP8%1JU`Z{1+sm{U#pKbPy{Yp*lvqfN5;sDA4LAD^eVV5&w!J9Rz=CgTey%CU6gymu8^EF0D2~0-oy@{8-kbkk+yG9AKgR|fFgEjx%g10Z4kwpUA7v-|q3%+w7SYDNRLJjzyf3t!0|Uz<WS|hYDhz;gWFSilt-uoE9)FXFWg(A7%^3FHgR9&|NTvGuHkpUUSya~Yat|&Nhe_I=HCxANN$|&LNRK=T7jyLGYT0R*TC5kK=BkM||FZJLvvmolHBS00PaCyTh%Y08E1$ZhRXB(;85w0A%5@6cKk;vAn8Bkx!y`4_Lgn$03LCMz_GQU1*%9g%u6rkKb=$}U7MAoaMh6j@hv)<51vkwW=Ryh*<a`MJa?$|W4b<SfN|FU+%;w#ms9LwS2w3onX>y=^I$)}spqY1w*TbKHF`sBGFnWZT2JJHSb%yBpwV4=3tOD(!0=m`CokRg*u0|d3u!{89)C;C`C>96Vwl+LFe2s~Z-wIK-VcX%Lfjk@G$R^W(6Nu2>&?Z*mnRjOssaO_N=QuW0?UV~Rv7`%e#YCQN*1XC3P}*>9CDUUpz)lvxV%zIWG_r<uyTkk-T8am2Wd#pNQauW~(inyyG$9u4jAG<G3pBBo+)Ug_diTH?;X)7xC^;B%Z#hei8oQsFy`rOkB76~uAX3uBzMZYC0R!p?^tRv0LeKeT#VJuu&#Gu!z}DO*2h(KeOR5^d`8FH{%3cIbiIsv1z9OJB$My*@jceeum;=epcL$Bpfl1N4)S<J%*saBGJ1q1n8KRQt>v9eM1JGh4nz4)^xKKHE(KlfZi*)giC(1e}$r{x#L+{B<*id)yfMF(a^dM^nmI&ymp14~js4f+RlEuoeh_61bNzMz~VsEmvOa@b4bqHZBc29}MRu83l1ObphFC{k-e7d)$iF_@pf1kGc;K%F!_6@{%FFK_p4X(=vJZiTL(&;c#a*ma)3~Juv|3%Tf83gG%#opAZ)utOorN~{_9jK@gQAi7KNVn7pJ|wW2ba0$?(FMwToWQAT29^PmR|Y`R-vT@k;+%q*Q$fsCG>?~W#JE?-G$>7=pH0rE^MYs0sK{-^GLc4xSZUq@m9?UW11)}f=R#q3Rh$O*l*q}Uc#V-@?T2Gd7qL`(Nmxh3U|9q_r;YYHiA(R4)kN&inK&T<l)F<Y_`n8*#k4e}Rvi5s3`L8_kuSG>B6egKKJqZXKs>Nj)kf?+mBRtG(HHkq^eqCW9dZMl4V&a|@~_#3?}6JRZaKP)_faA5`3^c7u!zqe-c<pPXA~r7zBZ<&4Cz~oewB|v-XwK6Kb49GlXWORm#)*rtVluKwj1*!qySuv8uw^RUhKxLD#Q0x<s3)DTzblKJjmnu_-`c_xit2v|2$`YFl>(i4amCFgozbxDKg!O_b%S&NUQDQL{4O|tm$x;&y3hWOO7u2$HF+5#>YlW4BTCi1ZLPxAaXx*ZLXYdU|t^HFB5s3ZT;tHVdxsG;QwF!xQ=Y;xJkz+vga-(;7ATe%ym;#Y7?l|ok9)n?4L?2+iWlX5ww%BZ@q*_0MvvYoIj2?%3yH9=US_1Ah}W6h=U^ZbFitm7b+jvIw0X4BpW(#rb=GUT9~DpgNK4e1;w%<stPIp0yr7f7(W*Mh=XBbMJbXx(VJdzeWK)?u}Pc3EVac~A=NT87u&>3YKhJ~ro?OQIK<~C-7KnPNM=&B_CzMd=aLiw1{L0LMIr1V__T9#Uy3Qc!_$?~vGU;r1?`dCuGUF>y!9IRR@Oe16oL@xmJEhD<}|_R)MeT5A7JC)2S|+FdkqGs)bQIKF=Eqi1@MX8<mLHI(#?Fqi%`FxxLi<7r*LI#Ml-ya6ksO+S>y^8kpq=F1f5nrvxx7tT?undV-FVCvypQKZ_fLxc?u*4<|A52{~Pw5i7FiwW=--%%9oZLCA$SLX#VnlB-x}(N(+q*0)VG*kut}MV4|tmoW*;)2}ee^tyj`S7!^#^46AVVLTD|V4M=gldvBM=52RuyK!4{BFQUjW<2w&K3jA`UApZKFQ4DGPRbv=q`nq=j75-2bJTdK#QuZ%}r5$Y{;Nh^KyPauwW$JA5Y+$ue*UxV{e<$3$6wxs3->Pb$)ME*vp{}R@&JNVXaFkZt4C@8kW6O-%#&9VGDB>S#CgdGZtpO5U)tzRji1~oQi%`JTK#n$!#zb4@3H>py-;lxe@sU6H(22v$`s_C&>?DZI1~CICmElNm=$l@g+ZnD?PEkEauaPFo`qsoU#5q)T2aoPqZmX~hIHi3C3)CfE7z=m?gy0jNNh^}Fbur)fjy({O1p4|ctT;C8#@-Bx1aGe6Py4m{OmKo=XEXF*P+!*^ub~wM4LODZW3p)jv%F74YnHWTg<5gQXG%$rN0ui2XH|jrrc31-ksjC@1=)j<muTt0X`?K>z3s%Bs_C@SQo#F~<skj6Ts8jF+@-$<?`W4NMzZGYW)2#h(1@0+(#t=jok;x}eR+Lys=sMX#0j2B3?KTWl-D-<ILC}pBctz@!R&ukFw0*-XwFN^0Z;q42c9>r=tq2QoQuZvMyFpUHd!ry>^laD2bQe12Zn^{DJ_kVS<oDQb?UC|M}g$C3A-_5e4Va8;$cw!@W`yFOVC~lE1v^#OjjQ3>l4x_LKT}YQ}rq32Os30^oRK>NKxLDl;jSCqiBzDD(_q@kd8&^@_~bn_+Th^u=EQ=;x#9Scc#FE8Bw<IFKg68d`$NNS&pX<dj-fyJe@EwBg~8PVLxrw%D3SDq6HMHY4%lT7S{EC$ddsFCNT6a9&A8x!ojW0yLuCN6wUzJi~zpPqNqABJeLD_<U5ym_{810bneytuvEBvE>mrBnabP1nB!yqq1F!}H1^`3va)B>Ga9*1vqLj6qv+2-a>=|TsMy1tE$g<VI#!NJS{bXrqIvTd=jI=kV<}?zRM3Rs&^5GAz?=kvZ$*d=j6QH@!Xo-C&^H7HAdYfbAsIb1s3FrNFo^%yDw<Urx>bL8Ynpla6s6`jC7Q>bjtDb~-)d|yFKoSM8sd#!BMxkL0(br|+I!vM;0FhJK%J6vt_oscgm443ekO+-f(Dn%A<Ep6n}?Uk(t~5s0t;bSQSs~ZW6TrHwBMA3o0FU#E&<hMgEh{_-?ux0#jn|Rr}H~K&zg{wEZz<aZMQO!q!lrJ-NQ70S}9)AUv5CORA5dfH$tq;UPR72PXt6`0HYl>jJ2NAhZ}b@FNMelfx6Zauu`H4G+gOX$V&yy5HUQyydM3H*qey4d}p_r#rjDb)JpQ;!arSZ@x3&{GbTtdqL)9~+646ot6{?*{D8HghUKeUP~w|M0&<EMNL}f8fb$;sez@lWokJhOb)^x&PvsoOzf){+QecMlUoW>?A&&Btf^~q7dx*keePP>1e{rGiYF+{YDBC+NaI9b`e-0AqbftUBWt@HrAOJ960<6t+ewWH|Biw`HXwoX8!ZAGd?m1aa?{&#mo5Cx&Dp-Jimmqux-AycN%p|jT-C+Q}rBdp75T1lewqaB*oCRB;{n4mcwc(+1Vzp4yj{_3(7^NRnE;DVwKmbv-sKy&R#ki%@86^sQLTHU;EY=owJ%x>Cz9{N#Ykaa~Cy!{Ha#h5x%IEV$`u*XV$V#CFK*fchZy<$pbQwTZjZt~-qN4!pw~!TF&HBxq4+^d<60DKxp(jD_0mvWuau~AQkx8MQA&?j(y(E>0`~WR3M-ZX}6&<k~IK@NLOHz27(~7S2OnCFuv|03Ao&O@`A4onM$$r0h-%m8mxN+vcD~P1`pB#lUY6P}Gcg%wter8s9QT_xsHb3QXBfC{QWe@2QR@H9{uDBL@uArrYD;N-oWd_Ana0t{j?5+Z}&_^X(0D{F{vXXm1VrXTHGNz%#h71s-F?l$j+#d|0-~jR5QQx3(4ft?-$;2tYF%_m$kg=jauJ{MVrE@Q7wn*?oGM`OndI<C*w%68KyOdx#s^(H|M%5prY0AIDX#JHcYgLFC%C1JBizxSDuJ+O!r;XklD$5a`0v>t0oKpczC3~_l6|#@gZ(#CBp62Oa7ThA3vzI1r)l|XS?hrR)cefiEYqJ11q|0JIemU~<T&LQRwOkJkFG9?ob~%1z_HQ>u>arg&kWmU%S7+5r6Ryp#H+0BNC6p`P$>lbCeG{qX^Lw5~``Cm4*lR|rH*Eu%?A0)|h#V0RxFrNPsv!*Rjm#mRAnjuVPz3n+jz95tnc5izn{5Oa^dc6({-Mom1!)mYc3$J?-fb_Nld3$u7iCYq2L_QNn=O7zJ{V^i06F+qPE7H%zcNBKEiRs^rPgz7xdljWLe5O1(OF&(4bSy%cp9;Pt`+=z4C(B4fhShPou+?x+vJ8?Z&_zVcGejxF4l`ew=V7s<^f)w3h3MB2;olBSjAM-P-ZR8{G(u-axWJ2%HZ=0g?vrs5ouc;o{k+G=ND}kV}a>@RuQ0)(Fs-Mn9q02nB*C@4fI8+%@Q5Ai*?^_q}>&`#}T~+p_&`!hK*c7iP9y7p75U>kaBqd`0GzD^aoj>3V*I%RXS|0XjK#u3CK$q!U}Ln=yy6>lIJtKm31VLH2f!i{w{$;2@eCHv1@J<+{clA7Ox7>c+iB;kJ(@U0ZDudP+SO4#yOzn-Kx^&$k>Gg{I=avlVwj(*85$4Uw+2`QE>~@ntqJQ!1}UcgUxN+s~Ot1*zL*_{sh*gpoc<Pb6cS^0>Gu9UiGrQySf?PTLG+@KwZl}eb4t;_O*8b`x*5aS+FGUS08PSq#oD9bThch9re`Z>r!U*^5rgcqN$^zPWjVimIwu9uWssO>0$F|%^bT>^cN&rV{gjpOIgWbq#DwwmTH?PstFI9Zg|$+u?6&1`Mt6U@UJ`+@soVQg%Ulk@QF`6f`Ir?Ie|)`pzOP#6PtdW_ryJ9nbq9vAHnbUr^Xg4{|<)|J*<uKTV9!A0+{q>rzE0}q;$+lK(!#qR~MNJF1j4!hC2PNS78^%-m?p7OcseK`YG4RXl)|~Zg)WMmrEC)WSvP*0ph57+Y8dYW0)eKsi$sx?l7T6C3Q;B@iJTCTMIX}RqyxWc|eKk&wEifaQUN;dk1MwgX;+%_XM1S;*v9p6N`_+-mbF>{EIGz1bmf{U!b1zmR%5Gg>6B@>R7CRQEL*W872{^0@m&bepzuEvZT)z_JtG`a}=sv$NAc6Xi8s#<X}V&LS^3z=Ueh4@<E=-EY-wc6e(Cl6E`-D0=FV%E^Z9;faYYDrRP9^`t7v2*a9&75Q7H^Zq0yC`n!pUPyT>YDAip}Y?C540GTzX19Q}(9GxTxf5JsNhrHg)z&;JhYFhQxTNGPWUBC`OSK6CvDlk>9RX+6V95Isb4sC6+hxL)HX>t!++j|70A~(=ri?TG;oqICE^z0M$C#3NI1MeypV$qSI?2D2ft;5%$cdlaGV0+@P%>&;W&hF3FRGhW-DvlR1DfX6Zt&Z7!k+WI@*KtblE%`Ce1vdoU=zaqf?_9(nW}X{ZhGc0bf~x;=33v*LS&--!sug;ZA(w1F8w{Fg;GdN#kyf+aRpc%Jeyq(LB?DAHt^lm5B^&q7mFm_twUw=ZAEnw3D9k%~^O?TN=P$whC9^bLl?mhE&eI8JjXsnXIWS4jvG5YDU}tWy<YQq5EY)>MQo#&PDBLq11ikQQ9rCTd$^xZ;c2e|Zgs$#q=w1Ky!oVn^po*Ev7-t^{@E>8}q@r3H;By}P7%#3^`Vpqi%s+=30>w^un_^%L1s}UG41^yUp*sz~^{GJZx8~%ja|BZC;k>J1KRRfYW<TMoS<<8-ayCz!u=0Wy*DY(t1dPVTv%<L15&-R&EC!wpnXV_BUI-c!TDZP8*E{G4Zsd^o9OzQ^%BH$AnM%c_$QB$qjM+|Numt332@Z~5o7%7ws2K8s6uvmleiY0a$6__UiIW&?7M~6Y<L1{{y7!D2Gsj363CxCcb0<S*_!ic^T%v^&?D-DaW>ps<1CF-aiw<JL@YJyDQD`8(yW8MVkJs`E!)0~>>nm~v!2|L0%db=xr^`PP0O|Skd4d!l$49Xf8|N*C&WFhPG*Z0Iwge3v62sf_?J<r2hht49_f&<|*cI`H%N=YzHVPKleMoYVQfvnhfdOR2I-7oUwP3ldpPZ>yGZ}ShWVSEz%;3)CGvb7uos<<>L8@^4c0q!WEuX7}`-=JTVwisxpo4JrdD?Say23$UW4J!jO5APhQ*`@b&J`%RIZ>Qhl7Sg|Ab9>sM5{4AnQ0!xP>*?Fs$Vlmto^t;052q#X}H_fZ@_$m^NagmrXcRnOhTKWMW%8~mNT;$h@+zZ+6vsf0zZ;a0%|HU*QJ+8a`Z2|9YtW{I4*=fGK=klRVT3@9Lo1|v_Rxw8bbkZ`ubgv5)`|<!>^#O2l0Qx)ZkT#IF?R~TI$6jb<|*|o534mBe)i^8*t;cFTDa0oj$Cwajfm4vkeV^j)=(2)l>)RKd%o+>*~vT0llOI)cRnvy4tX;(xK{!$5?~H7oih9+f2B_9U*!uKm~sLtktr--ffap7D|#IhJC1bk|OdJPTa*!zWTGDawh6A1Y0P|8A?V^`jhcQk*{XHOmi){1Ev_W38|9q06-WI!=>go(mea&Nic|tZ(XM<1$ZdAq2ECqXdEtgTAJ$JyTJU6=5<~RPA?Q&Hvh2~m_oyg2W1?cr%fcYpZSUS7l8nTHk1K`G&T*Hnc0LhBtdR3&@<Z?QG^WSDO_z$+RvIVcZaZ-+LscOMgwYJ$}<*rxk8=xh3+YOSmy3ace9JTFJASiQQ7%*Lr9MNa+~@4dM)miIh>$FB=Np9NcgUpOPu^N<xa_!BZz;jN<#;NNJX^SNSQJ!t`gE_^yaF;<9ZLI|7`2rAUH;UDhF1(x@clR9jc}BthWGohUUfj)l@n>Q!cwCBnn<olmA@f0O}OFVWm}WUV=#c^({q5ZyAl)qc?-3@OIK422PBkERYETfJE`NIxN~#NqH<@qikK%9xmQ8!w6+PGa(HuGX=+;J1OUcs_J1c>RPqxEychGA}_4{wS5&HP)9Zlt$tW-6Yv)}t8uDRz&Zi3f<VITVL&YmSMqmN9sbwXa$f}1HUWJ~$h22DSc$5i)DDUvOX1Ql2xEl7*4s!pwDGzi!J>jaX^eAAanKN!*Mck!z65~9{5{npM4Cr0U&RA<WbTt}(yt)t+9#;V(H51Jqe9)ui3k#6={Sh(P*_aK*W-7x(ftRbgM2W+<6f4e%LJW>38SHyOg8xYA9ZY`N1Y;EE3m|qzRffeb<V+Hy+{J_-nt_CyYQ=HB^uuqF?c+Y$<MGKSbg99EC3*3fL+T3tzs_j-}{dRi-+akQ@$okbD3^1iU2hIV*Z2~&cLd>`f}3tmuK^1R>_|>SSt0a0a8Dq`O@rTY(K_+c(oq?QVnDOtSLk#sMvTQ3VZl>y9#s35+!PG&}&>^kr5-t%R`Ni0NNY78#(Z9dJ&Mkl8!bVNT`Io+&;L>cQ<+jlUXIHNd9Obgd;_R@`$Wk9s?hnJ&=PRW{RLH<EGHPPc*UNwbIfSp!zNM8#kV(h!xiQry+l$sB`j@^36Zs0d_#R<7HOREmYUugDP||x1WE+ZuJznjpwnvy=K&pz<$9QlRwTQRMCZu&$V{doHf>}A+#m%t3)M?>+@4$S+K?T6LT2H3aQ(y8-v7+LkNyzknDhP5nG3c{XuW)%Rz^VAySzv>hrzjcf(*~b75V+XK;F@M#NqLRq%;0I}##eP!OrfCBbF}t>Z&Xrl}QYyZ7jNN<8N_DtEEz%n@DwjjHGi&$mjqZ=`oeOz6pk!M7=#2B)k*(UyAELq*D7O>DEG_So{#kCy3^$fPyb5?Q`IEB+3HPmYQxi}~Zm{?CdAyY{TP#Ob70Qf_qZdBZ)L08MG!8$4Y_C=C<?$i91<q4>z;0)<a?BZxbo1(RKQCEizgR%#}ed!X27EEB*YI*6GPC_9(XI4&}@irDTk(G|p6$y3C9DtMyEY!%tsBjq54l}YZ8xA1K!s7SckRr$sZ1V_D)mi@B~7&a1s)Sy^9nokHZpG}7a49LWvOD=ed2m&Ro!AiS7s5oAG1;1V<g(cQ?d0|Br!IV@AJ(UhjpsNYMh3r9+qgJ(-7PLO}IYA;7j5>m3Dh7q%>@m2~g{btwxVsS<fGjLRg&!Hbue=QwAThi{Uv%fnIjlzFT>=>GnEA9-VNbvq{Nx0*(fAsN9ys8NVZpClN<pAzIJ1<UQHf6p9~KFYtJz{|l}*5t0C`umvg{q}pcRh>DM^s3VgW8EUHLibg%eT>L4MsSKD|fOf@5ClVpGUyMsXjQo!^W<YZ?cnI`x=dI0xUAUMp4Q`;5zH2o}juTBV*i7|3D#aRL__7AbAv%K(48da@O|v$!B^f@KRe{DK3L@)i2t|FiGi=1PGlQ@lPLk<}lEmJ5Hu)!Oo(cVZa$EZsl(oKVJ5!bt-SvOdFLSsWo-uJNY3bP@?3Oh>S`catt2EUomcB!h)PV1<P?Gw(9fprRot1C4ZZwhJ1DOqU#U1?2LAeUif_>Sdw)U0crncbuL8qdnUvKa6k%OClR2i_&qk>h#`_!@MwC?4b&q1q4$gbIiXErbF(}2|Xx7KT^wq8%0C8SrCyvxl2HNc5@r1A%$%Z7ws%qDrHC61RDZsCF@aAhX^9k{oJi$V(b7ZRRPv)Hwviu;+)}bE$=){&pPTSn-!7myx?Z5Dn>jWp3L9sJ2~I!fHnVwYIFw^?haXIw24H6@oO;#8`;I;4*&bHAl;QSlEODw6`zb8%51+F0Zx|MM|4^63ryeH-zEA%5Sy3@sbQ2R<Ebf2?_Vba+EH>WWmz1-d~j@)ZqPm?L5k;k?OW-UBTYL2q7>z8In3&vsdN94o$VRV2zOb)L+C+@YKrGSKcfk<W*a9*Ees?6-Wi#8qwLNN%RpYy$Z}Az3Qgwzz`#9;73yb+d<ESzjMqE9k`J}6_q-f0yCMo<cb88pw0a=y5t5ljDt}-2lzepj;CVt$T(PW#*!GwJr1%Ws_Lnu?ZDZY+{Em`ipr1S(+Ka%9X1Enpo<FjG4|oNT)NmP=DS5&d@hFz!g9Fv?k2v1nywg|_g#j`QZyxKW{SlTUzZ!~Z4Ig_veQ}En-&vF*9S~~wiVw~8PjhK__J_X`VP4IAtM<OIa9En47HLVH6U+X}AAK?RuI+OpjV6q+2c~mE1+yVr)BF`4ukg1nnI!_~i0_Yb=46MbaT1&MuPD$eGMaX!4@IJQRWp%j8zY}A9$X^81ONy?%*^M()SuA=@}%4uEA3-R><7tS8cW@S&Rkjzj>B--zR4aIl*~d^#GLqx<3c8hxw`E8r;XQaow(2({<^5q18z)T+j$X17R8f^J$C&UHvmQugXOo}U74i`<SCIUo|1u7?ck!=z^W!O5u9FIJK9M8or;{&^PB{odC!Mr;#89J=t!^CYF@t<*13`<ld4CmJ2Gyc!{smoyQ(<Zr6hDa1$+XDlS{#iNhQCntlb)OKN!pJwak?pl8#R%hs?SIY7W9Ke}?D*Ee19ppDSpSXv7EGjQFmn3gNr=qcjgTZZytw|HpTuKVEycW?+x>$hnSdXUl6-0?Bi-5;fM{wo;tG9W46&*QcNTe=fshG2|O{?ipE@b<YbktL0<adf_Qv1reJ#YzN%8!et_?L|vvmeRVHahFqI45oCOWV6<Tz@SBz1(646YzAo-ZFxgm2lA0dvqY4}jV%D!Ab-{ACUu8qe81<O{EH)r%<)UuFE562~>6R=h2ktlfgCzFIJx|*yJj-k}!l)2Z3C3uHYT369(#O(qK!!b{p;>$LfYiD0w9-3L-uy3A(IlRy7#HQ{qt@(|kh7;x+Wr<Dq)^YEJshI%jRq{Ds76AeC+Pbn4LGHj6BQ<X)6|^_BA_iDGR=5G^l0@4itPf^!aGQ1;@^4f^;5D3AU1dLijWvC#p*x=cm-Bz*1b6|v2v)_k{76Bicrt!XaSRK=YfFRdJv10)9jIS?J&8f$ORGV1Z(d(PN7K+)ly^4g)V^k|H_0I4EO}~Z&&akv-+R6Pb?a9lG&smqrB>eS6motbO4(MJFUI%&03;r%g`#b1N4`~9LON&?2lQc;n6c3oB~{$gN``eI;(!kmXB>LkUAVJQ#l|NGD>c~@}7XiH{es!quWPGKx@!wgi!Me$)o+BmnAZ>gx^rbRl5gQQ-+(`DT#3#l2o2if|Vq6J%5|ad`3ax=L?7cfzVF4uRiio0mzogsF`zh#C*d`0Jg=yqYyfxYDoK&v)syL=DVoJI~gy)5qcIW!xU8GD|TnNQUCW)f2%Y7QWDt>xf+<t%<5?Rrqvp9#hUx3cP5Bu@R>{zDrj=W0huEofcm6i%T)+(dXojzFS!HQ(=+Zr=;NMsn5G?m8bw-<<)xzC(_>`Wt=T?cy2tj>CVDLA{UnuYWjl`W1%Q4c2n!cI2BaOL5)9Y{G<!8K+dD|k?bUjcuh2MRUmTu@&-%{wpy%*Wpj4-URV>4PJyr>_V@hEkeB}0%%0h8-ML+tgHz&Fg=C@rpc0;bNq6W`ux{Ypy1w}l5&s{qg?=F-2D4UN`>EQG7`CE~HcLCgzf^5|8FWi%y#$zeKskkHc5kH#(7+`XC8jy(;v9bh$j!9nZh|yR}B)uCQFleARrSaTmS0w*%P^4<fm&jizu}wix9?goLJ{$k&qM~_($dMoAmFY!{GWN#vBm<=2CKQgNA_Yt>IE>L>n*2OZ;S+<FSC8xQ1=N+;Gg!`J-{^ZqKL~^GSH#<1>M-B0(R^ub_Om{M`r{5%s{kh!YgR>p7;8f#newsRXIz~l7h+f?^^yNW-LJe}WMGIwrdiECZq`}$>9IWEQ=k5`4sh^1abn+OOmDwJn9GbIv!tPL!~KsPccX|42C2d4vJS~fmd<o|uYuGcaD=fZUMry2BK3uE4@g`0y2tE3R<_p?&R3CSc9~}sf0JioXUsD^Q!>vRhn1|%8aG-^Yk4@-RvD8;FX#C)8i=@vI@PjTXe{a>JwMb+*5Ot-cUk)w5>^M0W(t)>^rVY&dqmQ28ABOj^n~~BB@zndNHbrYi-vupe)NgKhz8+8x=#>U5`vfIEwrkNYs-Z24dx|yRJCTiPeVZ;J#uR>4J7Xj*WD;HV1&@sx<#rJ>1!rDSIY|fuB!)qQ~YX3@k;o4L5p2{&gB8qY_hK?E3_{MP9djVmaE8RYR`5sCC|UWkq~(wxyW>*>17pK>Tm`4K57{2Q+@rRA<hb^SSf;(mErG;(J?%p&32G@{7}6=u%w?$SE%im?k+n&i_{xc08J+I&#)Kf+{0z`E-p#it~jtoYAky6BfBtOmPTypj)y3?;zSMSa5&6JFq|kt)?ncbhp}3k8aS3fXHc+%s=To?A!j$O8lU08efY8PpvB-}r}%afsdFGyw>HLFZ}efeTf^Dlf{m*~8qk_9iH<{p!pEm3X1Y8Rh=@PW|D{tX)+!+wk!Az+lxBKqYjn!iCCE&xi5k+HE;veyn=Db4Vtg)vJ?wrNwi@E@(@GPduV_Me5hmbdy*9_)SC^axZb5KmB+egI!3!kA)#sc>7I)O*q$>olGtBU%eNZW4U0|xGgT8?Pc-r#|4Mo%t1l49?HFNE2HcgMqzkhz`p$X?d2G%57{f46ju6(mVo)QbW$bJ~o8?B#$MNEp32)*L<>EQS{og&@YmhU%80$D?ASYM$&wS!;7Fb%uPccd5!G2?;Z`1J_aysDsV;%R7j13LpUMimzaE#$p+5!mvTyLStQ7>yq9?046R(D`jCG^!1Iiwc#*g%lK3!~-G?cJ35{;B9uvxzK}BsRVB54kQ`_y){2|55#SDGP01Be?^@6A$4qtKA}w~?^!=IxZQojhWbTji*v)P`%Z3mr3)KMr6TaV3aDQvP9EiM#cywJT2)+%UhJ0dZ+7aU<GFWOEG@{eIZ+m9$b=AEyysmL?x$uI<f!6!dhdnKoOEUfh4@yf5y^@}%yoy^<}=B;$*nSvjzn+`YPC@K_4E&+te{$m7p9Zh5bnA4G&E52oUSnhpudup$-4YWs)`|oc}mTleccjU!}2#52K7OCqZ|`Szr8;X0$%`)|LNEA77g&?Bb`Sj`YmxwMtoTOyd4@IymlrXG;0Z@-N`?kFf1qD9D9OlLO4?tG2JSsta4G^7%z%fK~Y8nUkUrrCvM{>TlPaurM5pN!73{uvh>$)8WPe7&i8@Jl=B?W*}pETw`_zH^MuCAEzn>rahz79Lv?l}9{^4h3xcu+U(lq5<;VI{r=Kk8MXcDSfH{KOq|RGdNC9kKTyrgNF=JvF3pf#ngUZGrpb|ha3s@nC-3oD6_71Bk_JEYz&V^?MN>IjFX5+0mFBL5f)z`F1PR*34d%~=$6d(6Ns<+j;h9UtOwh|*dB5k-R>f0j2mZZLqZ`u(y;s?sUVl_`kh!8IE^ve~2%kwubfav<z7~kluQYl!)wZ*QlExJ9(s97@Y*DmxD1347_i1|#_^}HlKx}7>JA`TzSMeJcZa@oREsdPbl6j_BO1vrMH@Bh!RUbBjW2qi+ME?haY*>4mPrJ{w`yWh+EJ3#yBel7zCVj&DYDet|&3w2ALwty~P;(hjU{Zo=u!s<a~{`?*21uSeN#(JI^gd^4q`Ev|z?|ch<;cj)isjd6jYRaM3t#CQ>kaql#=vGVdMP>M!{Mnj1A?sVeW5b_caYBg$ERJMbk69g9Dw-?lsc#J9r9wFs5Z91Skpp!J!2l2qi^^LHxlso^Io-i2+M6|##2ZC+V0~x`RmC#}Y*6&e(f5+XToSg>;>GXdXVSD0&Hr8r`}`-umjeF@$C8ljqh&;rhe{$2J)oS7kPUDefKgnm{IWptkjE{DaAkO_0&-v-{e<7U)caq%sepcyEBhB2g-d2EyO8m#kDCSvT$OT?fxC9rqZNf%ip_kmxXxxJ1%z?9Qw`|So-9#yH5;l4A+#?ra=H-|3>j;vl^nw%A-Z&&vY_~`yp>3h>yJ@pA+EP0HE|DMu}~VoEOy}8t4L*Q>w5qMQ&;U#=-=|JvO7b`A$G5ERHHNmu|gwt2!&eow7@-ct>UQ-Vz>T9S;Shxmwu}VU-38ou5PsK@#c)Oj)3-5iyF~#;Rj$?l=I;7(^gSBX+3&dJMZcHNZuz=Mnwp+&viMt)`vmF?xaV+$|Y>9G$7@GyNV?ObCIR$$YIvcKwaNp(kr4VMeARQi-1rBLGN)oBZ9^b&ij1<x??@oDFgZSWBHm-x}iTs-!445SS!cFZ*yVWf_*s5OISJ(j4{r&j9IN05_}<kE>%=-h{?R|iltF=38Te5=#c9jE7W$($DVAmhsg!BX#KC{0n9BA+`5$3fNW)>Bnvq_AgN+f(S-XYRc#Sj4X*9~M-;&-ri@tP9Q~b`dC<Y>5g3BFJ4<78h$RU9M`O{Wm*I1*YtV3H=}lv>Al+2eGNMWhWQnQe=%Y6LfHQuzfDsMO(L;eeX|G4_nc5^;f&?aG@)9`I*3)Pj25419fshk5_+CRc4eHd+{UwY^5XAv8s0%{t)J`sVcYRa8@?7NgC&+fG(DIj^dr2#T4e;<B%}^4EPCcPPSDTqR@7jJG2*v?$A~vKcD!ZLmv~+#m(*1$TEB;IsuVS^0R#y-QSLbAx^iPTzhluRz2IjiUB^B)k=A5~tI=5I-P;RDz*H{VXujonfv^5=uR%O$`*wh#f2-hVFl-lP?Je4|=uXjphXwuCyzzPNRp21|teum?!+clC|Q!C^HGekr&W@7;<y5aAQFUE~cXu!+Z=I4rh#WQ=rV{i<48a`G%6N5l2tfku-s?Z}cXoSb5$9;>=8H+?5cbI<00)8eE6zQh>71m#peIY(>rb=YiDK(->^xco$42W;lbQL1!z2AMdRCH^$O{a^)oNr?cu)F#=tDvz=5&?C(@e_Z)#pu=DI#e@@<w;IUlX1OM6!cuzDy_6zc3TwU(x2p+ypGE;%#ahEc(jV21dC4wuv@M@c`-*IINB;3jl*lVs231f0sa2GrIPhLetd^{C9YP2^p`FKK)mk;wc&r2V-(8R=ZrmbPmZ{20h>898-ge!e0QDl-m-TgB+f<&f1q*}i_<1-`|eRR!>yfaVDYb!{dM_3b^q`fGZMg$C*l)q67w31h^O+th{}zFiF$rTwdO)_%3+XkFd(qjtBO25@w<2}5Kvs1>4udzQhwHpZD4m9i1*lrs&l`68NK}xMw=VXDB;v4GBjM_RlDgOio?&^20aVr+3pZpK7yT_p}8sZY8nFNzB1vSZzEb(0-X%OEw0d+vhp(7eyJN9Lt{xAl96)ai?Pc<`%vIjI*xi_J36fjj?mF>$>}Dqb!yU@9t3bNfRbPzM$2`seJVA`RU0vnY_BtFr=NlzBKvfGs|KHLfzLG}wfDtdQ~9rPP|N;7g(|lUiUY!$K9~Ljn>e~jN4Q<OxsQ8$Nk)}E;KzVm!ZM{j7*9^9nvq_ENBH4Y<%J#&3*@QvbkY9WVbZJC$)){cr6cPkS|?&Z@N-)_Y(j+5#EKcH95h>?4!nGL3|dBYUkC5u9C;smqd9THDnp2c!KO7oQBfI+&B!i6xf6R{R-8!7%lGxM#*ZSvC$S~giSK=R#^wxpIq1O=7rxFyFOtP=9>P54VLT`-jBOkqN5rM&lK-qTId@<Y=x^a+Cc;yDI>7O%_&$U}>ZefXKusst;VBpR3s}?Rp2Q6gCR$T~SUngq6zuS`X^QVo%XopupmsU&O)+0B0jDdDfR8NpN}%<|@=W=GSV+7c51nzgC|%IDm;&M$8v>O$kbN}DY<hq0!u9eNY9eVUBPD?D+J+#=gF{k_N<)GfBTt5DWiAl|NGbpbOap#tB<YS=8vVZh?<SghAWhz40h=o-r7cZj;lwb$Xgj>*8;b_?5&i$TYE=@YNgvr?ELrQmntoG3U_NhPA}2dW()iT_$yNSKo7`mDN+9=d!v|1@2XL@v(p(meZy#)x_L?aBH8BuRFzhjJVryWuHf~|e)r6f1$CvaXv<_m1PEi6zh@W<fmS_^G97jniMt_oscw$c|H`jrN7Mh5`I@m!m=@CDF1!$=vT#!k<`H+_$&>d~dUx#U+#G5oRm`xS=fU5I3Lx5#r0&d@1-z=AZU;Zs2V@soXehy115UCWd$QNPyIucIOr|RwDQaA(Lyc)&=>ugSziKZP*#rbQ_KDb%f+LK@ygz%7Jl*|6VlNzDz9Sa!m?^EG(8$w+QcR@{rnUc@;@Des^w){BBp~}O+Ph?S!EM0clBK@KY$fpD`@8>jnR}W$0(W_WNdse}edEyyD*NH-$nM@SS!oFCO@y5a-NA(K-mj}FC9BJlHGSeX4P$3=Ywsv+f)nOM5iQ=PZvnV}4w&5V%54&AubSm2wr9FdNMWoPf-|elu6tP(r^sma-<VpMu9MM6{BL$6BkoP0cQU?pi5p^ZpXbMk%=mG<ejax?%VoRaT1EYvgjYG;p;M|yv_7t<Cgb@W!I<zFmK|VxPOlZt*B9E-B#Ji#SNi!jx3G;#^c_T^aA;rVi+qu8}Wg~IQ`ef$9*k*_6`>>E4tq57#k1ohp%N;_JZj+~=4uQLpBRZq#w~1GG&X-H*JA3DKzx1(mns*VZ*_kfbqo-?3qiim@*OISs5lJ{;SDO1h@tae7TnUN_g$Ur2J+zld5$}{A#E*%foo5INfd&50-1MBCm_7n1-5ub^ieddT#5itEe`oN~oHfOfC2reH|1K0_$}EKify|ESL^)kS%|vbm2@Lxu`Hp`DQ70>peP*C}r|wnz5aoSpX+}yjUDutgI-omR9!qNEs<jLVnh0Vi!OdC^in8DsgN-Nm^_We26XBme;bj#XVaGd|MJpl^>P@<ghh+ZqPF4$#<a@k8!Z>Z}u#<+EpaU6&v0;x5V}toq0$!6h0%z6+LuQ~ACEF(!D=~88=STb(2SZEu;$>-D_g1O|78{{&BB=Ef%7b|0$`?KoO9ssJ!7(7FNRh;CFyYG^_xT(h?HXz8ZH7vna$u7>LGGmq#&lsVhhftNbCtUw5++KV9c=>0;0dZyB(kS7rPdEJ0cG^)J-+<9%_Q6_dKUNzS71fft5md-e8TN$YqVd~42Ve(i_EXi8A@faS2@9z7@|9@t45ip&@)Eo#;Dp-PT^M`dJ14IcgbExpiP9!uSN3X5j8*xPWUsT7Uc3hQ7(Xpw>GAnafc!5n&A_M2`i8-@oTvKxg1Br=LDBEgrfZQ(Y`v(zHRwLmI1reL+_LN`o-{oP)@o*%yDul6+9_7HP1*AwoUrT-Gj)6VfSnMZxC}=O2fWp)NZO$hSN}6GgKj~Gi;|7Q$U*BJ`P>Y;eZ!}hD)W!N;~K&3KpS)tBxluhs41X>exT|*Y8MIbL_<svv_{$BAec6<6tgVC5pWx9=XFdyaMw+Ul>zD^9#d~12GY`TGNe@K6mF&uA>sBvGvP^XZ_xK$c%+7WR!~|7!(rai+RICh-I_}Kye;@BHLE2!`Ox1coqQhGgx(E;HQqTCVB(2!iZRlJ3sBF)3>DX;v){vICjO{#_%JVZ4sYv_lZ2>UfLjL6XPIRI4b;0R&EmkL}FWnCQ7CNXyZ^O6qlAJNcifHb10(X`A=le32yjZ;FfLnXi1VGw(`EaBLO`|SAOA<uq==&ffyL5`XWo?yCvInc$&iYlAtUnBFCCm7?=UOD}pcU#o_$Qu~Gt=_!|}?pvp8GnS^(Ws3+KTy9^5SI`z0778TPXyz7Bk*HJ5r!9wDh*>QUO2)xzll3?f*ZZz1mb3@(t35LjF8~sy<W`yR?vjX7TBj==iMDwSC^z^cjxwdv_t=x&u$c^+|K3YEpzJkfDgVN?2a}p`~u^$0wI0iW+=uC9s-ijCsjG>EpGK=?TR!GK3e;9EDlt;wHAtw^7Fk#6jvWT<-@~8iw+&2cr5bUZgAPt&d%>_S|Zd9zecVgJvIHlOz?7;b`J`ZbelXdx26B3Pk8~-@P0*e?2kvD>85^MmQVBOO|2?er|xl}CVTCxBAQ2(OIvV|qcV#AE6e<jO*XGW^`*wc6(en~9fbVuW1|IxF$G#}!D-Z$VNWj`drV5y9=G=Y~3F`Wa@Lfbnh2g1e=M6WnD$j+z>BX<yE9Slj>WLHvTzz~XwgS;XkA+frneaLRw8wdecM-@U*EhVcMj+jme-VwH@o2-WNX&sS#^*oS@ri;*iqhfPcp}e|cg)ZeMQtrxj)NH2_Se~-c95D6<=B9&`&D9eFP&Xn1b>pXoF(w3-9;kL?dP7}RS%d<&fhre?X2FDLoB?7Q!W6!)|B?ut;WJ#Bf_jh^ZX|_~Km=3f0>h^3bmLOEsUSXDQFq4}z_NQuap+`g-C1erJ$vuLUQ*yYfdnbAl;7G&UGn4(LM5h3X-WdcIei)+Q<vlu{xrHV_AUeb46W`d<(5ds9YLruEk&(-(i6Ev{1hfr66UAEUSPuRA%n3niC=w(vor}+npLWt2>30nscCdLT&Gnm5oxBFdRVvyM0VA~e3=%-h#&;4_wHz|ii-OW*fI?_i^Jg#VER@rvKiE;wfh#rIj9=$84zX2%Gl5w&Z?|z$Pkl#iFce$lnMlUQ)(p-l4o`6L<bGUBty^qpp}9IXV{1odQ;Zyl$2x=>y$h4Xf;o?vPIAe^(hlB;Q<Rhg|&Is3%_+Ck2X^JL#)6^H4KfWib<u6C#ygF^Dl)X$0Yv2uruchSTo@U^c@L&A_QP_mkR0hodeU*1PFS#@-x?LszRg`4R10(fg^T3e6D4iL3`JueiLo&8Ne-JE&2-=gn%iLM7$1HVfS#stu9f?SCE5#+;Dxs|0Z=E2&FHHU<qUC=PnV)egO_kVndiv27~K`b~?8y*G(0B4EC;;`CTZ)I?rOi8x?m&dU&tqjzMPb&kv3xBkcMD;evhwvWg8>CG>UlwvP}JU7)`(o_Id)ae-i3Bhu<gzt0>Y0bK<czEHL`yYoh_lLR0i(Tg#s=we#zyw$!&=D;*B6VC%b8M=Zoy0b|%d?5XQq8V9+-g8g<^un^^rE&7&B@V+){qNzlNGMSI=v4XQZMD~|EJ1`}qv}jc7OPlVjIWMNRTOz@JaqUSU#2I}vNMUEu-iU1$BvG`3I?l)y?p@p_<ig#A7^!Ffgwu-@8CT$NTiBd02SC?I52)`%VQiV+PumT+%crgt5T#8lFNXt>yPnLa0p2!oo3TgQ}#z~w^`I<Yty@Ml&URYN8*Ay1K<@;ZUmyM?O2G)Qw!@;bYxg#VJ!UwapF>&#7n{pPSnB)VM2gA`o%r4vrMi0M9H_X)fQu$k?^RczVdd;q46~pVUn*AlC{XamK%5ZH3F2px{WmfWg}dl2#h&eD)RXvLQJ@G@e_e-fq*Gt3a!UU()opxvz2{jaRajAQ4URU>`kQ^RO>60B91xS;y9-Zimr62j0&r!gHQPxTw+4ZT<{>rJ6xdBAtA90F)D=ae}>LLfCuX^H*|~dB7kn4rxF2Rap4d+@z~R<hdrmC3fb3KdhQJ7h4JPMZ<^!o?e^Ws1Zm32eu<B%s9+kx$um%u5av?Q)tV~{u#-p)31+U4wj~tFbhKy}*W89S3CafYaoDbPsAd1=6I_lDtWJA*N0WFi+ObrZaEaLyEn^(Nv3?^kGZVu&dkmFfIj`3ab*JAZP>jof7uCzLYk21@3;dZfHcTADLMk;9IHc9d{Krb^9QHDYUonV4A{%O>f%$)V<+^p=h5|1|Z^^753r`y&!C@eCFdT(><(-=oeTO77*jx^AC7~KCiO{MtpTWa&@t!c5Xr>&@{vgMMaX=@VrUGCw76&`~g>Fn!C91Jz6wDBUSPe^6H-P??1mjK^3b|>tM`Q<XEG)4-WNAU(tX(0+y5Z!u!ujBL=^Y_9K<!=!;P1OSyI%hnkc~F2ov<wyzrb;W{mq2g6%7<)8ir+?{x36s>VJI0rqz7jB%}L~FfU&ze@(NXGwPT%P;=ExUQm;<_e1OH;^7H3VrOUZ`SkYkg%ADe$z})si5pyZrIs4^ePt}?rEm@QO?ZT`oIm#?P3TGS#;+gfA>~BY`)hg9dVU5-jcKQ%0J|Vh3T0KH8=9;Hq>mYp3z@hLfr0(AZj%l4N?6XjBBh%x>Ya2js@T>t_{59G!H4+zdQ^-=Y5VjP2IkTX4tl#Rkn5cqr>GOh?5AXoHj0$jUAGzZBUXZIG!iX<9fFla=M+rbMG1zpiU|O}6~a?Ux4ME5^xr|05Y5V`%&ZpIyTjNfDHv9Tg3`c5``C_<y>5`KkO1!n<2hs-VH@{tu-SdW9gl4{3_wFB0{RnZClO%e-Wf@e3TibPmV9=GTyWbl;MZ#gEu5nK=mR`zwUR!kpi8Akmv7_bley&3<Va4(3#Ngh+xbA~d_)Vs?ne&^_w_FSbUGm160*lvxCk>_K*!?Zn;Fa$UWb$MSp#Rp8F#^;T^trEBTm7J2_YVGtm)w?<-ok_H5Di3JId=-n;gXydHu;WKGE@dLBrh==$sf&*Mu2$*U=D7Fjic6-!3bBbZUntYPG`yd0_qIYX-i~^^yj7Ks$B#Aoa(l7xjYODAe94f3Lm)nHQ8@7L;S>U=q}f^t0>pfKv(1V0;TaR}_UMA3PEeHhc5}Ea}e}YKg;c;2!x_K!-<UX{q8Oms%#UDtZ?1@-~p@A|GT&Xj)wY;@j|X1P`pr4(<Klr^iLn(*1Z!eZqhPs!!p~Gj9}|cInZj^`AbB<u2g~+yC$DUO%eB;z(>jy?xQCFe)K~3=6Y`X`++F%y)+x$ue!iObF!T0fdk5?*M(b;LCNpH$V2sU0?WVjseLlMqiVm5QUraD|iSN0ir}M=W~1OK}xC2&NoTG5I4`s0ROoXswpP=MMUT8@aY+0AYyHno<?AedrXiH1--&U$>_al1%JNh=6f?y((VV@IX|Va3?yJ=*?7^dyQ|Oy3tP;8m`$t4nSQ;8we0NxK3Au@pZ;B!_al!Pyv%}&vsHkwv@n2@_4GLgX#4sUh%3iwm`w$&O)pT!rWkg>C|0!ni+F{g*t*F+(}Q(NPd`(69fa@CiWEz2PDz4wz16l7kw(8N0h-3MU<mQ_Kh8}d>Y6`hz?Eot+Odx}IzO1SD}e;;9ka3QCgUbH#feTE&#fvC-Ej)ju6jS3jgPJFP`r#!e4x9)>5j`m(53`n@T^>$#=u<!xx-)-fw*O;H_eJlfFv@DT>eCQDPc`@Fk%WlR*Px*53n8*_}3_ar$~VxcEufm65Q>@tPC=Jm4O2}F|u?-|7X`DrDI^V6h}jz0+u#>r?OVk&QFO7VOZ3Y$tI*@h+07;$};)uz?Z2^UcgSiQ&NT$15FY#IBOp52xazzR?IALED6vaX)Pf>>HX96Q4;zaj>07dsrUxY)4GdpDfT@JZ2J@{riH$&EWP@O?}AMxX09NsG4)RlWidX_<pf`Vw5^f`l07B|=L<_jEeyO?WzrEDYRN;<Tbhw(L@#S<@!7qO2~hHYc<9uz6mOrYX_e}{O=QecVkV0?53?^T-wlt;a`mRRs^YaJkpTefP*Og>C|EE?AbgZH%m_vq-@pXUfv-gMMKmn&M`fQGuKE>!WHidi`GVRcBdE2BOksnCuvJIu<c(uS)uxoPb==6hJ9nUQ=lWr9H#VGbOOMHA@V)nl{(feS6W-?(`Of9=$P~a?D?C4c;VfrK`x>Iv)CN8!c^?RcJu1Nmj_7cw%eyI%@@K96=D!?uT>Bl?Rx6I+7*m4R4Wn(vVQoN$x_tFBeEFPb5Ay!%z!9W{$7H|!qJc~<tUIgk^KW)jg!=u{b+jx!RPF)ls;uJcX<$^S&D#NM>jzMiE0b$vL-Ki>XMLouS}>)8W}8_7i2mhU(EeRc7AMl1B6CELf(c$AuRteU)r*|pY*>klmCmNqJd$ET%{VlCI8tOuW3@yBOV0)-yDxjLo<HO!1PPa_3v9Z8thT@jBC}B2z@q8eoUZ_F8!#CgYTg08CQ1E1p@abLf(*0VAfYnV%@(Bym?&!Sg&~PpR3h8wFSa#5mKN+fU$dhQoPLHq6PXOd6-uiNjr^SMW=CQLqd)>*XuBbejCLG(2H(q%$cKA7GOG<p{WR@ajRV^lVt9e?f}=(N>(s7AcCd{?v8hmMmJ+mnU%49mC{qmlJuJQ9WC7w48mP$v6|ur;&TU2D!8;&7s#FYRAi8G<Fi~Ts;EScu3*}uyqUiuCza()VqAr0l4B-e$Q3jV8DHpM(VKomUf=C1&%|v`>x-jVRFgxOTAJ!0lFWI4swMw%LakQO$uwD7w4qvow^wPkT;wW&Ll6jg3l+KnYX5Rq7rhQtgI-pKf%Tu+m^}uZaj&+Fp2jVn3J^dU3%pM!l!^I3n^)}9&1B!n9l=Ny-dZb#{wA%a8AB^K2va<>4XfDSc$7hYl5qV|4sj31p08xWKs_ufmHI{K<LXSh`WCGr_GH|d}7Jzw`!KGSO5?@i&FS-Es&qfKP?jSi!4Z^VUQ=_v0r6pEcJ#0%*m8h~)DPk_l>v-7Zlu@42HM@>7{(FH3ebb;Xo&nd2+ovoH(5;M-x;eU~&eJJZa3&!Nt8)_yd1ZK9v&NuguVss~-0Kz27f=QaE(aknAb-kb;}cU3w%$tCDm|R(f=olg_lU$oM`;MVTw~L3m1G!@3giRYcvClZra`Pb-2CiKvfE9=lm!U9$NpqTw+Rp)1s?KBpFJk?Jc^x6A&65<o|uvCBZZptoQc=L;~Y45i=g|45(w3E>GZ=9$$8SD+q{5FDegGQg>`7>FP}Jh(eH=s5Bu4rlPg%KiS3!?cltPq6c`fuYwo=I%!_?HDPs2|YCazHN8MZ$Fry?!G#=W0nDhNNp<tqoPit9ECgJ>1lGb5aUy7;XTpKo;lvg-}Itgi;RED);pJy_3ak%;;?T|p}zfs~}+<kBmDu-DG>^%I;$Kr7CbM;aN22#QjbfrYlE|xCY9beXKB~5X3tD%}S|C@34E(>&F1-J%XxI3h+U~5!Ntk4m%6a_y(OOW3gG*e8*iODycc9nr0Hk2&j@4><VtM~P6ZUd+vGdRY2UCW8qs6ZV`*#je3iKr-o>ktVBszKgWsOUvwnzW`BnY08a`B<9C%=O;0NpDzc4IJmz?U~)2@uAUub1CU{xgMIc=wDzC5LC=rjf@#=Z@}%b2w(0>+FNYKGSqvf@3%uP$UBh>`_^10F+lqu<BS~))i#Du0>Qa9!%urll`N`d!Gm4ZCVy`=(DSKQ)u0pt9eu(DOW&rSFt%+kPC6(8!cd;T*1Fm}a3qNUFzhXo=V&bQ>T5?Jq;|B6>^3}j8fmJZ`IZON&-H2D0URnGlFB<I0G5jp5J<kn0iWbi1=)d(8HWi_xC*ACFw;LaHjzz&xgL1W4FN>2P2kC1;W*N58`xSIqLD3oQ2Xq9^Um@%!mW8*#BvL=@1L&+F8?+6U>m>CzSa-`_k18nODX`tBOnJAhb)#z_4ITdICj6zs+xyT($$h&`TMxc=LNW3(!f+8vm#a@^kmDSpE;tIl&ED#X)F_yYg>UgG}QH_b1qrv@J)D9Y7f$bX{~|63P~T!<8L_t3U(2(6}Fj+H;U+wPU%67HayZDu6{!|M{kuwodQhzU(x`3&arx`eQrHf=J#efN4#HhHoX1|4Ooc(w1iyf!+)DSLR+JQHG05#Pyb7LrN%CDhT6SO$n$laVr<;s9lP1B^&wsYn{DYrEDId$DU)C7H4PL!c35}vL_<tG_S373R4<&>YJq6C=m`8*EnMcsel}DZY(6F*-q;CFX_^;hzr>(25+&SW0vMe+Wyw!AFedEnYXCg;q?#j84^lQc%=5I)NZpLyiu??R5YoDu!0%TIp-EYW@E~U#3%-7YE@%elE2HDte#{@M50i#t{K-F=u3IwIYS?@fL9WeiyI;M9RX}H65g~ERvQlnw&KacXn9@oFB$rWUvcCqa4YhG^bj~46TNgni)XZk(<V^%l$1Q#g#lqQLK!V%(dGlR8#JbdyLUuXn@qZU+YLRb9L_uwaxiHKknzVp`_G4=lS%)8~v@%5c6x$OF3qSh+<`UKws>we=V!|CHK}h-#sP>+DBPb~9E!ZJ99TMX(<--`DXcGS|Vgd6o(|*Imq|tsSF+08`7)Yy7J_J?O_fwD=Cct#>pH1K|x>bL);Tyj!1yXM+fO>g1sshRYLb)7fC<l0cyQ4p1%)IkfIYqm$^BxhL^Lx0^jJY7Cv1}8}kMFf^(ybFeUQH?Tw5@j{w_X_;wAfR?iJ%d2H;?HCt;DWK#*8yc(O>1Eyv{Mhj}`2Qpf^_j-!e#iHL2>wqRGXPD;&XsjQ6L>uI->cu0!Jiu!zS_6k8l$Uvs6jdZ<bcL)NhSdrh+7wslboWw*G-p_<u_yz<2$r@nl0{0QiqKHizXCT?9ktzps!6sbd4;=>upO6(vZY;>gr=tf&FME}`dI*XLDq)~FCprI*-3OhtfIc$qnAIoVjf-rT?@Ei_-65;|7Vz6s>#RM2G6+11jf|WBCW_)SOXwQV9w*tO`4IAiT2#<I$!C&G<j(7;Dy|N-xWR@tJN)CR6I&x0Sn^DkQKZ3vj&c<=c_`?~I6^fiDt11zlE4!*~*@eLA7C!`I+wz-h8SH1H(Jz_zE)ZR9yb^h|uImzUMK@ll+E!be)S~f0>`a)3oy8rSIYxCSXXxIfH4TDf6s}k`0;~uR5T+|GZ*`%Tm0fUTo=zLfv|+Ytj!^>dv%Bh0cFTHx<+z_*cw|}LE$^l1z?845{s?HE;OwH;9Od)s!Vcm%z~*Y|7ifg%STt0w_H3=+a$z?dM3+q-j4Yvu5lGn9GZ7u|tA)D>NNPGzV&30d@@l(~vi+Swj=lK^t87*>@Hb7*$NQFb7aTl=VA%<vhn|sAPX;q2c5;KYCoIr7DNlIoAIanf_$a(Ta?5pn%Ar2G$-o3!URgRMX!&j*p;b;nWHBQIj8!_)?7S->0qPYexI$&>!Ag7Vh{-w*gou4+(Rcbn0vUpdIvaoW&CjfVI{`OC1zKSdZN$Pr`$7rh#Rz3mTu>NkAxs)%w`Tc8LK95bf(IJO9LJQ=2<AfTiiK?$&YW~dM+Y(Y(>0=QD6nb9N%8p!4+=gK(K^zDJVMsozQ<R8V+5ZTa+|LEf}kKUZFtzmL8yS|DBu-eT0S5qeZ`N`F@Ea)u{4bazi_kBeHANf$Boh|u?JjZR`hCHCr>6;>V&0tEzJ}!d*dSi%$~hv0%9<hPyIiYuG6nl%6wyBISn9IdnRMLrOEz5Y$IUehGNCL*xDt8>J^)gP}D|nQJ#ISN>FAyv4L=;6}K3&(fW!<j{$*r<q*}{792+zG52cy#rly=ikSGS_!uF9!T3i5L{3ekR{I1sHijL0+UE#(!?%Ga*%A7V?sB{RU(k^v;zS&ohcj~$@`wnQy7~kVAXo^6;8X&(5L>V_Vi_9$oZiy>p@^8#*KsspH&RA<Ye+H3cy~Znn%!;XH_~E1TpkfJ-*pP7JUf9yszop8HWO&V;j|)ZAW58<k=macH_dZ0NbKx9AG1|Rey>(jJw}YPkN%@()UQuG@Y^vPMy{!Kc7+ORofZE`x<?k(lYWIbTo?<I38<Vn=m}(JUT6Ou!qUB9)eP~%CC|>Rp@By{5Fe!X5T2CPie5{(>Y~~be1>{rT|niBLO1ZzH6c9*#{p3VeFJ1`xwIvUX14n{qD&rFoKc<`j!e5i6o>zB+{#u@@Cr(<mgeKqAO?`hQ7=zIxCv)Tk4i{tRPNd&Q6Ea5=u$VBgAI)i@?M2y++r`9gwn!igAln}&)D!O?;+KX;#*XP8Gpg|2C_~9mlg9<%o_3Iz@2o43<|v`US)}wXBAX*N9J^<E0q=PI&~~qBbNpGrwU0D+<Mi%pPh0Ot_L|PzfC?~PqN8OrNw)6ntWq%7n=?_C5*!PzXuX$Llje!$SGZdMg=5;QfMK)E+ZL_b!<zzD^wuGQz-$f80Pu53NePSm%qqPTy#y)bplRVksbwUb@{E98z8MZrZYg|N9W*bIZ@Cf@E)~hy!DKAFm)L1#`Rw>i-O118az1P_-vVi{-_T7eRA|HS+)-K5DJP#jmSbFxK80Sg@z8;h9~*X{B}~JrtDC5nfn5Pckd|C?FSGhS|Q=mH_al2htiQL^KDFl0M|QE>UAJe;n>de;bAnebqGw2l{iIWoSn?rMRu<gAtZ{Y#?E31%x+Y<cA`58Ek}`+aF;{3WE~Xw-$=zwJ<fLC&C0@iCqiiPP~Gg3X0{4FmdtBxy1yW1u<pbdYFK~`23{HQ|3v}GB3L)CR@LB0`+_SWF<N=xyuh}xc;Bo&L*uSJgEAFxmXrE#f^djTd)m9YoEq8-LMY<XjmJ)lmj#>9hB(>}@}2EbvkgtX=v4CWBentl$L7C<6_D(fvL*M5(3Hu`$x?`=s;b7yOV=le@S}y*$DK>7r0P@wm|HqGOt9KDS`Z$%F}8X6v5MB}9npYz417%N2dPiXn$v)G=>2P7$Y{Z6wc%`bNRs++5Blm3kg*dCpXlen1s5&4T)km-kq!)V_IM4BsEb%Zdy|1ELeoxnFz|T~ez9T8nySLiCUWmaBx;iO!s!zP#SnlxMBdCCzCpdzN>M6$d4KcVVyN6e$nwJbiZppHX4*Sd$4*JebMd}3Lqi@1m<gWRDf!6QVVSTH*0IcGV&$AbBi{JoPFaBuqH|yS1D(`&|GP?YfrQBn^*^k<58PCNcmV}h=2v>vDUI54DR0QzgY!pXb#Ax(VYfD+oGAJL`j?T9R=QG5_5ilVt_)p+q-1OI@ZxndMB3FT!_R98P7#u|8)6W(J|^4Ad`n<-E(+iq9kj7yb3vJfnhbCzZ47z<pl)Wh6t1-b4Ipts^oLUkX**wZxIc{u$;%YS_efP=glCvT3j>}#UPxp7Y-i0k*A_kSF*%X{-WJmr^xDzV6wi!-X>dAHM7!%UP_^nPVAzTIPAA4h(j1f^oOQ>iVDLVvyeqATmb(<Tro&G2-0C*>?szVYmmP&Me#-ifPuX{z&Vx~~VRx383D?yyo0wE`ACLe<Dv)QwGU9F6GK7z+XC2(BML`Yys_xb6C5&q^7GXv5ASWY<inZ`Xh{K45-rgA=&Tara<`~|cl$<;x#dfzMyK3cwd^kFr>Dy5Y{gWqBT<{!3@g$OZ6eV!%HuULUYv}@cEV~c=jl9I)=C(*cmgsp{HV}r48-9|~Bj{3?F34KK|81EzGIPgY1EF=Y1|R)hxTXs`x4%5&^wkgcMEt1C`duRIiM@L|R(W&9(!--3-_H?8Va54r>Udlb021xm)^`n97ghTqTakR6qEPsO!hd^vuWgE>mq=^Nq%Uy_!_(w6t6NhlsN1s+5=gWcXNAG2OE)&<e=(Iy#|Yf4!xErM#p!c^w_w^{33+CLS-?}BdvDD;aIXohR;7<V?z}ZYzmcWF7OTEBzF4w5(}q_=$^D_E((td(Dn!XfkTuFaVGRybI1S1s_afdzyUlkaUC6JHID4nIBOvpVj}b^+2Q>3NTGr6Cs4Yz?cfFfPc4IX4m3BF&n>d4nlZ*jSzHE{gBXDrd6*CqiTig>2lN~E-zA-S-q<H3c<7GC~c5~WXr{2$t2knw+u3n(a9c49hH%sLa^3(>Ai3#iPjbuKXRi-3plgN)k7p3eAIGCYM6^|sWah!G~sG_PkQ4MgQs?eE1?>6!W--tN``VM(Gj!H7pDO1T{&wy>51S)?Lgg#v}ek<wtVyL^5(Thf`g`8a=^xPD4U%M>{I;CwMmv$1RC1->Xi%D4y$u1>=TLbOj2mqRrpdqkRQ1j`nQJQMTIK9b?h;<F{C}mr05_Qn*Zzb)l>jF6I4mZK9lUlWSR!3zO?ovn8AVqI0Whz$}fXJ4+W+F6^>`}JF2c<1M?a&P%8>W}^jf}_eYuOBwG}JEP#?`4BO!K<LQ_Szn(|FqJye`%sp~97gI9l8o=tEEqiG%a@=_Xd+#0@``ML-xb`3zA0I-&ESNe=hInfh#(Ruf!Zj|l6|S~L@vY9};L{q^etjnDL0zL_5PG#Qfo4~W#Q!*8=keczV)L3=8cI&yJ!2!;)0reV`%CgN-mlEBc)h;FpR?2)B_vj<;pb~=bLQ3e65o%9~|c3UKS96!$Vbft^+M<-Ld(-Q^kAyhqw1#t^ubAxx(hYLi1PHmkNe$(=}y87o(?4(9{5@K;a*Gjdl<Osg_L<T$s!_$7m$mjj2aBp@QpMtM?4_$*_I7->5FZ{z{2S9en2yQU<nn-|J3)zj9SMgrB0@59r?f)1yV8$y04*_b1;VHJ&(A{qwk?#nE01KoqqY!v6gS(CrE%xUi44E0DcZirm%JW*&a6Rr37BdPN#PiOO@guw_X0i3&61ON2U?VFBf?nYj!PYNBhgO^~q<D~8hKIN}BB3K|jrM_+m48GPL`Qig)A;dDs2(WiE6kN}#64O<Qeix|yY8ca^ahmzuU4RUQ7<I`R%9TdJ|%J-g*&ZK7hLMpLGx_c)f8`SmDmQMUalB2|Mu13g`P@=JO*u$<bVk)L7VX(JA%4tQyX;LoxN%&B%48>_N2hv5m9nCzX9Y<I-AdBgNqjNrxtsorap48^<tDfABnUW---9Hn8ftZqjKuQ!X^P?%so1KJU$z21c^Xr886H_!fmP8O+7d(ICD5HknY5VEY44B{gAB96^Za-Ii>F-zC7gPC@Nj*>@M0tyn{QK=9l4%t5v;0YHUSbby_}yAM=0rJ<cS(Lk%v+P#O6!vKDX@DZe7=&X)WIwGi)m!ykcK?&rCY8}xXk{w9V9Ltkk5y%o#X(}uXo_~S-DhDwvLN>Z9J&w@+wWrVQ<@k$}@|MW1RX6-_qu!)2eCd9o1f|g!rrac@$_a9^y!-Bf*idt4f{c<t0?BYt@Dc7oG>EdXtfE!Ro7$wM<-L6n6Cf&-^b**jbL<3)){1<fqh+ti;Alhz7sh6&|VIXIyfA4x%nfc}ihGtbzuRp{B2pScmzo)){Q*)$|-p}X?+%}f1lOO*+f;q*3B?EU<<f5I_5O6y@@X6WW_i4}q`g!g$^`qaxWEz8DU~v=8T9j7;jbbzQ|8fa(X(QkS!oGY_TXVAq_?I(f2sm?P6cl<r(Qat<%od@eN6WM5##K7ppw!`w-EvC-9!67KjkjqBL76eZl+>idl?NgvmFhkiiob~)Eo*LqVRCmMQPgq}!o_Lr*eM1|gy^^+B5^n?yi+)K7M1^sS-)iKnzy$^s3maE00Bf+2-3}5^^-|WFT}n$*awZ_gK5PCLfp-ad1cv}3!?woGP+y_wC4Y9Pa@!AliLpWNy99@xVO3n>Km*t=Wx|eWW01%ghQ+>Bkq!EUlf3>D3p%q)ErVHF%nu(Xk)_4npK#&a3i!KUTbE!5aaRE&A}x{RS72zC}(hWpS6WhY5xoy&H^(oU|)BPR}sw!smsuY{O8U?PC4VZ`5|-0AK#u*o^43}-EfTwPP&)ff&|z3gLZ|YfKP8IH+D`EfE;p6F*yX+Otd0MbJF6~`*FgX0N!V&jC>Bwo)onuXd4fDlD25MRPV03qMGz73z<W=c(@ih6~;u1k&w-^6C-1#Cu}AosHr|Fu!<WM_#;7rhRvw=1QgJ@Z583Q11$>WCh+F9BWsPZ7yOPxg(|J_G;J=-wNzo@Y+nv70s)H@7}Zeqk??0JqaVzxm{+9?g4JC8Gx5Nqmp+fBSP{wZ4XVx#TF9oEarD*z4!xGV3Px$^$zmR$q=26$hT~CAS7h$?&=t&v9UQ5zwpVi(_NM=*f$b{%y2eKBI`y;M>XuxsN$L8|(<2Teows$utrdQxJ4N>jQ3IgyXh_SdZZb1+nuChL2;gElRUaQB#KBz^p@UpmP>j%~f(;-ixVJ4lR!xjW<*W`*Q7c9XZ`d%(cvgtGVWp=n)_pgGTbk)m!pnScYJRV6esb(t-f!W+OiBC}oz!roQ4$~ygBap;W%^bjOU*T3j;JKNgNZJRI9MQ6G_M67C8MBvMa880MNERVDOude02QU1+INXrq}iX`yS8go$3!5?G0adqI1ue#PU~IVM8bLGR;vlB?GhYoDYn(Nkh2-dgZxGw8F8CzNx-3?M;5XI8?in5C%DEyC?z3`@R=e0PTKu#@vZ+#L>nY4#d44bX&%L{-(#Yewb0X5?__KtL**aih!x>#oMkr&Jr_|f!dN3})eK02FK4S`@R*n&2jH~#2!3}I;{4tiJXE_<+E^B99=0IFdoteCa?$gv`KnwnO>I8oJ4M@?PXDWYnb&xoGyk>5m1TZPl-!4LlQFZ7!f1fdGYHNUoQe+?5#woGi6>TQu+E3Y_lGZw=~0F?8nP6d_ndJ-zT8xIOa39=H|sLZllYF?tu7jI8>zTp81)6fQGjy}kb@%TmZh_jiBlEQGm}8j1+c0dl{F0STlln(mhztP63}7A1R=Ndng2VH4PFCdj<Xr~!<CKzm4&b$j6b}FjOHHhh2>_r;)Ejm#f-aLmx^-ZZ1kU<#Q`L8J|IrIS@<|7bdQks<kUoHp7CT2cIHWkMK{&<;PgJAV6Su4a%%BRXsZ(oIGbM#$A?G+vt-`oAYJ|D&7C|Q-&_blXFp5dKrB%&H@S52l!5U}OK*gjocEL<M;&D|`r{L#hxFm<bBTRMl;I;`pTbaA+ji%Tz@eULai~ZSc1OZh&5vy9Sc$01SE-GFYZZ#J;_R!6I#zfgslj38$z#(-PvnQrYL1fcu>xBY%wD~(gupN*g|#Ai#(BDIz{dR+sL$>x^q$UQp+{s=(S_@%F}VT0vUKgABJ_Nn*?;h1&q&B9@GSO<v<x^O>5yy?oH-TSrDxM-%&v8Q*Bqpq1QUcjI}wSB)KD?+ZBLk@u7)rvD03trMy7HTtq=%&zR(^+plrRGQRNa_q@=(qO;iTg5VfaDWf2hJCaq>O3-PltVQ4hp#X!G`kHSl=BIF;9^C)WgM11-aMnQ+(53!%a|GrY99Yq%Qh=e)i(1loFVYubg?Q)>zfZgYGbHPX%ZlX*&HY^-tq9+kVsPBT1NvhSa*C^>wJcMwx%LCpef#vJmloFt_#^{M*2el4_=pF8sg5ic*enUo3#BEg}gc3dZ1U&KpMjvV>Al(6|a4~kjnrm!pbH;yN-uduN4FDWbA}Lc!GEL<+#w9=kpe|tmVgOwL8rPCRQ91P`RB8U8&r!9xF3*K%8!>bHduL8AM7Eo+8?zp?Is3U*IR*}cxtH5!>!!83`o4>jKO^mH&1IMtry2BWl6-r5qdlC+eI$M}CfS%tjE3}j<<R4UFNT~AZj8qQ<6tZ}q77u64=0LlnmSu&+Of)a54Os%7nit;c@%Nl>pYj~oqAkxX+*ZLC2E(%PCyRi)^}dfJ!T(Ci4z%jH(2bdS2LGkn#(yOoi5G$@AZlhiYf8700|v;@~;Cd$2F(=|FZ2yg~H7hRmObnHD)W)fzI2k+3b6FIhH72BVRr29iS-Ll^?h-@7g1KzxO`$%vqKcVEVOxgTZ&7I}@C-UjG59Vs5zW!_NMYIfzhTG&q9A;DZ-DxNnzlzE}SZqt1EX+`#gxiQ}&`@64n6_1-G;%|EA^?OJ^~g$K>%ZT@x5daD;rbAPpE`A@w`{Py)5Ji2q!Gp5&Au=QVEIkFY#s!H#E@LschPb5Efi0Sc*?5H#xPKuxaV*m&+FgPSA6b+|S(h?A)y$9q#%T@|kgoUUT2}KSW1_~e$0000I3eOx)JCKngUayCzszipK)PhK;KnE&T+%wxK4yqTF%Cmi{1qp_svfGIZ<%w7AQ&|0#YXt2%O^{#0fDK6hV<o@iL9Ab!h0kA@y~c6SaIueW-SFwHf!VxO@g&!P_J&Wb8P8gWFI0Yc;9z_)y87YEBXWatrN|DDI_|)wOM^EM_tZpQ#Yfq!d1O{y*>>VE)~!fi`4Oo{_u%<XP>4$7KT2;H42N#tXo<gjD1iNgT9mIk+mgFal5TgpCe;n0E^cyglbV~ADpv7Rq}`9up`EP2^1^nMAJ)s02KYI%#oe^{o|z(J0PN+{)ETg|wFv?;3l|DsgB)s&pb{nr{R+dH>L{YEi+@X{1uMUcRZ8JGbHpq~(ylu*9z$U{MVcTyyEm}EQlF>WZkYD##BhsBE9f~IG=a>!#4XfohesEm8f0Rwhv=czg!y<T;h3%js6%P9q$Aa~6MdR{Q4s|zqOoQ)CgaY_8gi_X6yZGLP+=EC{Darpr_}BClbf7V@K^O42(v=3)r5ReNW(hdczEKPAp>|409$w7x$Om%cTtrzrd(rSBin8z$hI@$<}F_Cl!8F>fj<)g#g@EVuWl)-PAA_;`5+-z;S!Q7lWRi|#tX&;R2aISr3umw!=)EixaO*aq_A}*ki9`Sl7PaejsAmy-w+YtgGdup9w4L%#+bRfW;#2st{v@XceRS>n~?$R;GfKxzp8_D+9$cs@b$^4RAI8vR?T8D6Yee{Sz!;E614XkH<L<FaYO)QN(O{T+z?A>=ppTPW9K0W?QGn5QXWx^A;Vr?jqC-O^Zprv&a(fX_9(`N>uU1|8xt3=QXc{OhsO}t1!#p&v{K_-z3zGatkRKYsW@+x>aBL-`N}AbjRbZW;VEU$uz#H|!c?xKfW|&pT6@3;nbZ{3;k1g~S2>wFzKKc1+Z#b(u!R1zbB{M?FsjRyNI>8ir|{ZBFfB$S0c4jv6DA;$*E5$^0;yU|s@Wmvwli1>ACr(~QR!{BwQYQNi3h}Rco+QJwiG~?SbydSu6Uiaa75fd-5<7-T)>uGDDza5BCG`*cW@LA@zrdQUB__M%Rh+O=Ra^F9U6A35&_M>Yg;|cyPd`S#^iNs?J07<%ngaLcc?C!$~lr%!o=y+-CU`Y`1;fgBM(g|8+L65W){ST$xpl;HUvA<%bCUN{)?q;7nZKHFA9?66!+%4q)L@6_4Q>jqS~6qcY4`Q{qex}2Cb1NRg`q-ou>2XYd;|LS#OnjU^5^^^?rZ@C8vn*6L;#9EQ^#Qu+LI)^6I3YSHJQrNy!xW7$A4)cA7|sNqG{<sy)VG@)|_mZ-h-)jlIy`xRR23=Gqyr{=LH~Lu}VY3>)F2)liprdF{16b5SvHS_FvnNL>Zu+$LnpxAGoLf!|5+vXfj0tX%eBr=z^8EB6D6U%)b^M`kE!Nv*XYx#$AaIp&R;<b)TBesPcN7RE5N#3MtL8X0SLj{DKf<J$**@-$NEwm1oJ(!ggtV{C+a?tVN9DS59@9F2q@HlU6`E3@gHnHN%Z>P`|C3Ts)gXUA-_P83E&C_!rI0$b31;nI^|<V>Ajhz-sgLJ?)ory5!aLl-Pr@#6}@R_b7{F#3GJ%7Y1-FUln$*Y0)Yq^%FP+A#4oN<}f@HSV9qCC!ETFkeh(YD-iJCzjMQC}MhKLOu*J@;S@ij5PibaLE{^e)jpb0xO4V2;QeBRJ@<(>iB@)Ef^mdaYj)K7p$XxNz!3SF;^2t;<z!XSm-m$>JrsOJcDS~_Uyui2QtJ{F4Gv<<9(;yg?@V`q@~YWw$aNE!=d_-(ygd7QK7)pyNP2H3r_lNADGSWsK+2RUzdL<`qB^r!i=_*CZtHMqsdXf>{-*{o4^GE_LBM=v$Grpc>$M^@p@hzc^sxn!nKqVTV?K-EEoLUlIw<AuxD4P!tQ3*ql6O(ZqPZSdDy;Bv?3DQR}<>u?e_y3e*hB!zbiCLEC&03{vQ!JfI=h9V}yrP7l@IjWF3B)0QjE>?*k{FXS-%!=e1TVV6{k-O7$zVcPIkce5lcR7|1!<Kc|C8xOA`79s={wm@jAeH_zaS<i7lfdEL5xRpMK-LkY1XatyL4w*&#kCX}4f#D7;7Eq+1_hr&;#9wKQv=g5APtu2J4M9fDBOYRtczXUpdOwjqQzNrWOjn~xO;Yn=mc|BaY<LC@hSKl7D0SFmK=gOQj>IlqNhUauKK}}0#je<7@rp^M_sXCD)JsH^ykIQWsd;o9y8Fxfh^1p^YuN`gH#9uPlYn;vGW<JiuGt*M|9=96<P9-9Ut+R#vdYKzu+5y0zGY9~GvGLffd+J)Jikh_qMAb(Bg$ImDTS%wLa=k6m<(5xvi}uo4QaT$ZJcrvjvRgsqcNqK5>T;-gKI$)yW!?gEDe#ZAH6*Lj=QJ=sh~HTr?Uo_-L8YDD*pOt0`r!D!F{cth3!=bV4jD5mfm32DkQe;`QZ{BP+X5XCVsm1IT)A8Ael@=mc^!SVFlkX}cX9}7eH0{DrOn4tA=oUXUss~|i`=<M9e;o*yY%8^Zc`SswWZ)W0obWVSBF?c(t)uOw09O4^IL4g2lr!6ox5;w({v^wBHRb%JLo+7baU*rwi6_1oovvb)=_2u(Nw)i@M)KoI1}1#Z|J&fzEvYQe9Lc>oUwR_1GlzPs~k5eYfOsG{C>DX`%#2l*8GI>lxbW*2Gx7}vdSe{V5dKc>)t%z<PXZ3dHk8aj`R^vdDJs&V7EZ+&M%0gHhO(nLu{#$vr<nQn5fENMmqW@QrHvnVJ=`{9b2o|dZM0XlN;OCX{I%IsSdc(<k4qz$n1*lEhlN$F4w`TqDOhw@zI$q#_Q5&Tj|wQzu1Gl@LD^VaO4|d#?Y3TSf!k#?U#*cl1TaCkK#HAPr<Z(r6lAVXGTH69aPCmoLA<FYrcq$yBn{#T%zTBbiqL8%+I{txv&kXBY-rPw6{M)*P@ujW^{Y7T&z{Dc6M+n!|K_Gr`n1(e&`sasRX2eBh;-(Hf3SjelCUq(@0G&=0v3)IT<u>2NhG`P|V*dcU#dTX3l7fXpU^k%0ilWLk@O!rE{>);Sd!Z*<9?Oq}9kaNF}SxE;IpFRwW5r?jvrr?k@^j9XhJ*UUlW7q?r~GUj<Kaauliksiqx`rP`Gz44Nm-epRqsscV%A$VrJEfCqTM{<+5w($$%*xg{Byf?_5lKz{s9KS;wt$4}@I-tCl`U72chX2lt|sBiw^NEzvxBFJk6tx#OuTWo6{dj#rcbD<k?o<Wu8#UYk7hQLv&V!si^ve<OpHWLGybs?u#Do39zu&3>JQAse|eRY<GP>tC2Ce#}J3SbK{nm}*pQg=ljih?QyR5Pd>D#;{zHp<{mNviVu!qYq!CphFz)~!8Ap^h~Ty&4$>Ua<79@(YLAyV{GFcGqrlLH1@#`7hBAYGhHio&Oki^*U~Xc3auXjisutrMR7WV!2YU`2R*$Iv8sDXDmbUKxTD`uJ>j{BZ5=t+AiNs%=gR<D~7PhB)VSWRsA<J1q3{w3`Z(UI|o7@vymMp6<*!Q?l92DdM6&K=yHbJia2FN4p6VE3Nzw0cu#j1#N~|@r!{diW+lN{zT}kKBBd8+^B1%JZ$tY0i4;+Q_dmaYs*rUY5wbC-B`E~*)^zB=x50OcqsOTdyJ9xQJYRs&lOQ$+50}d&57x^qVraMF229|CL{wuk2W3*GAq1shbMm3m9A4Gu5JY|H)Xr2Gsgzg+SSsTSPYU@pW0mu~S`hee*#{KYao=o#S7O99%S^5dJ;(`Rq%?*XJR^{~Jx0;79{OYKsLv|>@gZPTPDDgi&nKeIvM}hK5)Jo1=7Nk>cg6C;=FZZCMtmZsH4%7+M{gGr;h}WgL#AdN7$T0<A^y;KhTh)9vtV^w<10fW3GEY?-Oj6}ln2US|Duy&f0(krIc-9^8HtEm2E^X3wp}oz+RdHJu5_U6SZ%S;0T&xNSv)qFpN%&qo{=6`*xOQxaewoUfFjmJKkxvY03{S?CF^enCP|uh)M3vcGrzw<JskVo_~Qy^H+cZ7+4`i*N_2w7)M@IsFA}2_Ou0)W;ylAbXg5YfUlNx%IkzsvMZxfnEn053F0q#WkMhcgi<q*X(FhhTt&&AtUPFGB28pyPil@*VHa<UV#Swxfj2=C~a4vSNcPL27K~FNIkO|=C4wfc1KrX8Q`W2scV{R3J*cF!3Iip<sT)icO_^E-wo!ZFzBOz}}J0}ap^#mOMTcEgjYZKg_Eq>Vq24EF7jCS|5m(x4Cda%wTRH`s?vmHU0=LG$>b*jvE>aCMgd(akI<eXKSwCt#j!~{cbNtg>6(>Bu}z9)|AT@7T+skJHtDPBVk_q<H8T7R{DoEqZEsn$)zHwi+!f1w$E;a{8#f|M#DMmfSiSB|rRo1}rDbgRc+GaY|EaB*!UaA5pnoNZ@a`BNv&&`b*R6+pJeg$ncC;VD`)56xRGC`gvjakVr?A8y^7C08CcgH~vW_@=ii*LSHCi07oOB3=RCkIg;=G@&^2mLi0scz9;A=ykvB69=ZzekKb5;^Q<(?86R*>r^x~6t(@n(qYuh$P8oq6H(B|rnAcc2kp|`)lW<Lrh-lSa*8Ur2@%n#j9-SHyWo$l>hTAs2NPwolP!tJ2bfp;9V9vB$&=07Cp^~bU*fhgQqYGjb!%i&^EbrSYLE8((A{JA&@4%f(h$s;f`x(3YAOy}UjnSET3zX67Wv`}x-EQ6w`oHs!jD!kC0R)CbRrI}j|v$>mqLY53VYUMdY23%#Ck;)tQyFZnA+Yc0q&?76*()$8@hZBBw1f<KrbH6=*1fX_ooA2r7Q%nMOd#~q9@Y3$b1(@%CFeB_f0#T)>vQnftGyMknslhAsLtt2&K9OiuC%b8}kZx!u#`OFEBCe^)x<;YErZNX{iv+qq?Q*V!4(lui+W%!j4$SHP2@pwI~Is<~_GRmK1V|e`3BUO3Ov@3vS?G02EdRs&vZQj74+@348Bb8=<@^zJ%0@Nd3X~tF7#q01yB+sC{UGS)|$9k=h{~An_gF@9`w0mo56ghGp~gxq_aM8p?hB-nvVvNb3$X3f}<ebtnibg<T>h28&8FnUWbpU0A%pDB*f9R98nL#$fu;uCfyMX^njOFLe{IXLai!DpPo=AvMICe`_yR)QARSOiep)CbkC-WIwJXH17LbO=W{s`sXMahMsr4S00o%!TOHTdqx-Sl&WWYKdw=<OERw8gSo!r&XkS0u=C~AYnW&m?<3trJofGf6&cEuK1dCxW7x7d_GAf0cOa4VrIgA4)}+%*j$fL+XuV!Ab7;K$uyj1W>ynr>WfNpv7QpcWl0(s9o3YnC=o3k3^olVy6^ab1aoajne6ptmNLqIDH~9pA_T?Eu`uP~(wZ}oLZMLF1rmE|OL0S}Jio)QkOX}vf(DIidyf4q|_)U4Pdj}k2*2aY!d8u0Gqd+(866fc!13@Ql2|7wKU6>uc=BcMAvgcbO*+}@bB)9W)pH#ok3B*I*DUP}K1lz++jMs0z<JnZ>BsuaZr$SLs!#K}2<)e#gm@ovo94maQ!bXKX>^nicWEf&DQCZAw)h&<?n+jXjLjgC6olaQT^RPut`4UxO{fyd|sq;#Ippza|PHY5_J_UtCez4Jy^AiV9?kocF<z)AiiLmVJFL)D~uq{!O-+B#4cnPqJ5afMjSA*A4jZ$c%tiDj&N76hQ(@sQ0UmkCir1F{Ly4kuMB=$xOGqn}6>#_|5tRF82PVVAamu|%He;6=wDNLjEQvsV9r%pf0#?-1eBzHI~)Rkkth9N2@3s{xm4Yjsb|MAd#-vy?@=jpt=bF;S`7t9rj0~|1Mo!(snVh0_DSV5HU1C6V8^EHAJ<D>%X_`(oN+1zChe-*6;7{nQ_`}kBi@%}*Y(qR2|{1*bO;ipx0h^6whn)xPtd0gz9vNfbA{#eHs>?CBtWYT@VYtVFIh*|ogJ+ebaYiP&pxP@G2#FMx<d{9b{J^v|R-7451T|+H|*l-W&l41y((aO!?t%4v5HQ9!DxxGUM{vn$>hoIj}6cbh@XMA{Yo^?<KoS&bKO$vBkej)mGNYr*~(B4aQR4*a`^HvjZ-(aIX0uqZk<?EX+Zw4(xQ65Q6g5}POjWa`wVP>ZAyzxm657~oFhW`sLBI42rW*0KSqP>xT_<-u|{ZI9%-!OyN9%T_rIu}Wb45@rD*2f1DP<wN3TJdv~C(~9Bl2V<YC$&oLbr=f21M0%mob?8!3Nv6XVJg+KYb0oHbw>4}hQ==V8%qGhO=tiNU9pv4gmpunv<?afB-v8Jj)mkj(|Ab0q?}5S`@V>p9xQ-==60_Qibq4mDN;hb5)9xmCv(pq$+skp*zy9>BX!Z*zintNwIBk@+}RI0Vn*IWx~SglVr3yAKg9&;>GZaaOo*e)tA3<8D?1e$aHC3NHb9vjN<Kxu{h6p9DzRb|CXw~e=5udj`>#?J)Ko!Qbd58%lIk*wA{}d75gBEv>RW@AI0U`>O=dMo%T0j4(xV`S|DT98o33IJg}=ogEoyiwHWY`n=~*6Ac7S#t%STo8NT)l>5`r>Y-1^}a1^E_W0T&Lakzul(NuF?tq=5<yu~!{UI_LUzI>xq`m3_SFy>I@X(D^kUhVmq8r2Ri<pG<({>!!xR*PzE2s9o$*GR@67xlHKMuC)J~a;5A55(dMUv!N3tmBdFYRK>?Xu{@S$9YYb7m0Ne~6Hdi<dGN&YR7&TBka-L%IF+}xOuFMe;b~Sl*18Z3S`<wd%y=P};zX~kUT%f51-!~caX(LSkPAn{af7D9nglC!;mA#-zrnve@>42%+P32jLf{eYj7Patb1heIJgon?*+>Ore%3hW1p&w8=eefcs8o<A0Bw5Jz+vl}1bY?{^9Ui-q~banG(D8|0Dm~OXNIUXU*UH(x9^I}7lsJ{G$93IM<*rJaBV`&XQ#5YVz_3p1JDl!(;Tle9<W|WL1lhQ8=|G11#Buz6=L4~>JQ1E|CRHN9eF+$mwj57?&S)srM=EaY>JCc?{_tf{cP{m3iXh=uLv^O*4J0!&q;_`=Y{|MuB=m&oQ1X~9G^-h8hj^<3JUpZ0Pi=WyV_#9G)EI_<Q}zY6QF{?Ey(m^N=<E6NLUwXWW=_AHH&qkfA`EW4%7-(FAjTsVoQX&mu9!OU{q7{(ext}JXgTqN)AEtrw!@T4r0YfxvDB^Gbde%`o$<Egn1@U10}2i3XW}|hFTNapL%NnID6=hSWT5EGV8ynybO+bqkJ4Dln8wszsC=@Gu{Bwc<Apq#fFtO&Dv01{XB$ONHu(DgA-~nt2gD9Hnn>h4-#sG+f3vH0qyj;iz#&oGE!w-?o$07HKPyp0&!ylKN*m_-oyj<>LicwU2X}5^4^3LyRp%AgUW~2ed=Is2v*1rXmPN7Xa&z-&xS;W9gFIpT~LySP(v6=$hY}iSK1MErgJ>5+_ds!s#RQw<EOJaj-u-MNY&v5R%zUItHtXG`Hs@GyRSfK1m$H)?|Eu-BQVCy%J0%JzRAK|;+CCDbc&ti8%Y<(G0<I^n5{q|?;kdn8v53?TxzEA2~66<as#q&Bj%^_rd6{unIKxSTCKY=<ZXm}q@Q{ZAvqSxUeWQVsyI)hFeF5dAE_64Ct6ePXQZv4k$nDoODL(<7*J0uoNDZq1iWY5$>wz7hg8B4c`M=%*7SFNDAfdBLv0=JN2ynI@x-KD`pWHYb<psD$1uXWs8`<qJty{-b|utqHNC>zbH;MLyK4ehF)RJm)Cx(}bRR%lE+!Umu8UM99_((XQHY!T63;hP?5;2tk7rDPjzpZs4(ZU=uHAd9ZI<Nc_jHxoAVQz;pl@|oYOnhRE2OJEotaM8%SxHV-j1H)=|C_bp{l*uSmA(-Q8!e&VId&T&VfQWE1wA~hR14=5=z@^NuO+72-7;)oK^*^FbIjzR*>TmiP;G`L4zRnq6K-ly<)q&$mTF6RCM#CO3bp!CQwqQ4acak#q$v)rpAi<#;3(mTJzppjOQ8y)6@#|3ys>J=net+**$GXucS2Z0F@;Na=?yJo_3m8v>PzUnooG(j2`Xlfl(aErR-cfvISmm&m*UdEumzKe@2?ck_;TZaj8N;Y+xg<Qo40Ab`n7rAgU|1-FF)$BJ6Zt6OTEYuM)oROfHKt8U&re=5K&WLH`es+?<mX1=)z>ge$4liHH*9(wjFbqAecE*XNN3$cbRK!w7o29E}`G&wGGK-;<Dvnm-`qQONOr8H{wC_0)(Rwlc3;89YVq=!YR9Ucv@pbe9B?ns_xOdg~YRv$zwfL=`Vu|4ejx5{p3QaAB2e&O|uuUz?}&SM4tM8ApZEAHpTOaNYs0LA7kr3EU?)(D@-zl%Rx2;EuzG^e<(xFd3sl-%mRCp(?UKl*=%xeC0y5WZFOdT1U5f|NHG1y-B$cRlf<SI`b_cd_5BT06Reu^mN(rit2(RfZO4^$@*8TG^lH}IbcC}mW_ZM=RzcOi23`bTq?g2DB^H3p7O0#spBHwNwPgQueMkn0{F`LoFvANbPocx6Nb+0q{-*>D((3;QTPapp}o@(3#T6TSpvYFRfS9jxiC(Ylzi8t;}dPHBMy_A)Cg=+I;*D+43Z$9=Ii6r%;-{Shbc8gph7Bwh<qvkjgyVxfl6|c$!3;A;o+owsU&JUO?y=9EKlDza&GL%)HGF%Pwmm*2|73hr#UEil9=yr7=}stEHnZ%M&)#DX&DaqZ(qq53-1B*Dz<A-eH5zKS*|GC5l>ut(|R}tKivuxwaouNxw`_TrM^K<P4^Ot;})?XgZK;D$z)jAMJG%hF?))?rTgk*0S;Niv*pFJ_|R77OF=-fpT$IW+dAT43(teD8!uljNwTf;=mrq~rDn*QBC9fUvkP7~^q^5{)d!?V-HE5zN1_Y_gI6aflsd(ACP?*~-}htDbMjOZ+Yg9Sb*2EwtO*v!=~JI+K1s3Z=aVq5^zaCr3tFQxk>viC8im%}tyqDklu-BQ9xVD$%+<daC>VL5JMmB^ky1)SUezkF3cNL&X|klcewH34JbHAh1*i_MxBmunmYr?Q`Y=q=eu}u0g0QzmUktOEyAO>R09yL8Xnxt&_8eUN3*KV^2>@418bsNGu|&oE&D2~P9wu!*)jwSjC13HXP20Ci2~-FN_XSj9oaIR4dTMxoW?y;h=woY>)=!m`+Wi82H1#LB0B|12b4g}(+tJQw>5pSq!)G_({>9ZlcivPpw$OY9GLJQ9O_+i&$tT$?t^Oo9)$$J4jEvs>hV;^G0jt!NeSe2WyhC}ILG^LDI$i-HMZw*-qDEc;JtJj0Aq&dO>my>)WZ3iW%Aye4Jj6To1Gt{JM5rG$TWbT%Mg#hu3>`)Qkv1Lt|Np<6YCE*ubS%X2r0VkAF<}TcuSM_v{r`r52*qZ*)TD|LsstYrgPKDjY5FF2l1ZkNWbfQ$18^AvR0V~K5Yz#`0i*%h^mr7z*28jO6Et@h1m^QF8uqoSi?L&~p-8Y&NvhV(HWnTpZabD;-N(~=FPfaqlsqyX(C4H)E7A2Hnq($*y^ALuk;HpKnvG@$^J3<l8b#l=Bx+SQT&7LKPAl3-eIVhgS=lC~4cO8KXR2A}mS;tRvUY*A@+#J6V(3MN+q~HCsdEG*6KznA!&$anmq&HPGombQ=6W{kri3X)X*k#1EY{lGd9i`1Wnn5BC)Q?KYb}3xED7`R;Sm7D@pLCJj)zA^fk1W4w%KS@OwCk{qK@4;Re(h71G@x^Ja5X>s#+Khj4Nznm<4N}#Y|v4k0;~#@SYp{1Bof)ckgq4ADcvrRzhz9s>RM`<LNQy?#JwR(dJ0YXlC<3KiUW<WY9uzka|{xx?HTitX^<nN=VaUfz%_ERa9Y)7LuuGAag{6SqYTLd}Lr85V8SV5dJdDgzzVab4(<bX%T=06S0JBcpUfBnpZ?AC5Q~Gs<~zmnmHSdjEoK=I2(%d^xf@L%MY)F?Qbs&hHZx7#E^<9?<0NBUrwSaqlp^cdN2@Bd+-8+1Lnee)yoNB`v_EXvkM(m^2OJY>hH@}l2=wKyy~R@v4Xy$gB1Z7`ep^Eb`U6p<I}=QSSZ0!k`*G@ke47DBO%<g6S{I6JTr8UH@c7Vt}9`0_Qb?}r~onhPsmn&aU%C6^nMY8F?p0iDA*Tdkb#0>Vl25yr(0@?6ta>!iYYL{mpxI|3jmQIdvW>g?vPu9_F&erq>j}w(WV#7`@JunNaMj}WTu4)F#_YX=!4C5Zn`P5mWths3>P2EFuJZYVjHGKQ+2buS=%hjGU&4(m~Cgv+4M+$2)(m;(NT%r@u2_e<F1}`;3=yRM*b?;KGDgR%Ey-?{kqieBxUM|kbL#+$y#IDyemyiQfd^EcKXu#I+7%elq6z0L+&`Gb}7;*<eBA9B>IvPXNU;NiyjETf2+WHb64@@@<)jnC+@f`;-mZe)GXt6)}EunN`cub^OjHJufOF>b>1vUCB0jtM|4GoFlu~|JFeVZMJPHZC=`sc%nqiV1;My8dEGh?<P>g2uDp#R4ri-<9UUI39xBqoBZT_n3F&^wtDc{b73KFBwj70Kq?sAbMRWJzsZ1NAXA+nhr+SWDHX1O|MyQ=47pjisQ&TfFlhS~7Ty#JgjmBEmjOK*)QXrFt#nkARXjm|7qh3$`U3HojZw-qmSu{?7pfX#v`_`*!rSQI=E(=_Ft;hEwFL9{Ot+S#JZnoDdS#~=J)fFT`1uC>Z>}P@tANThH*S*bhBGLRIY?9wMc*)+5GQ#&VN@PQC(z>{=>$(<x1xe5hc-IqZUw2Z>PQ%x}A3TQb4E6hew;lgq!rcv`&n5R4RxXCoE_syv`zRl5i4wPActCo!%q2kRv8?9J&7ARZPAKBPh{5}d>=L?bJn!F*nqtOb(*S}Q8ba?ELkkpae2lNPG5+13Y-nP!`$ZVpX*RT+8B806>OY2@p(ZOD73Cx=*&f?;&PkNvbI9l~icE~ozMs$K7IXD?UzfbpFUz{s=oGKoH9QI_TIuc`A;0C&Taqndo%z)S&8(k;YAtZ@d6d}*0q@D@QbHn7{#Rd)oN($Q?QaZo)bcl;SML@atT%7;ioH9k<lZZ8FV<1=9NW)2RQIN8G*KSZCH_eO4<{;@rPioudwTF;2QW>Ed3&-^a`qJR%GaHWQ&mPm4ovC&DI|my((Uv&7a|-8WN2Wr=n%^I`zmT)c0yk<?_+SnB;Dj+Q^>+gqLox#m*kq)Wb>3ZsV?WiW>rk$P->rEqF|df(LU1@v2eyjW|=5~d6?MlZo{UBc~K8DPP{=-Y>gyJ*W{HXTaUX}EzA@_7t(Gdj|3Ue%@kGU<|z}>NOREvgLyrvR4B<PE1o`7JLIL#=R2~?5h9=+nNx*B0TZ<hq6NZiU_KcOGc7Foc43P?JRNOhfZ5*2hGkhFs6owY)Mg&mL0;#e=H{#TKQzrg6n6zZdgAr>94ZacWdYn68#2CKE`_Fh!=i9s#F^VtlyvNTRYw;YDC6&+s$fGL0Ni}d;iQP(+5d<X3d;CFeSA<GkTbHM3`0#O{#m(r9>wSPd|eb{2@aZVg*2fqPb5t%7AT~>_zZEt<+IFbkba_SXLW%M%ZvIfDXSC_&d~ki<Et-?|4x1NcwU!wY;`F6xrF@Sc4TcCO+0PYYqfrBw$$Onhz|`Z9ir#YKkSGPZi9vp4?c5mz?T+e3RmynyS{f{7R>t03dI|?l<>3e0unBm$fd)*`}};gCy*ysy?JucgRkSGsHQn2EMV@dCZ%4eL|T_`Kml_w02CG?kcb1~fH)uzvnbQ|1mOo!h|<G~;+A-92<I@Cff)rLL7;#P5DW$w061aoZk$$F)AT)%wIUYC=2|;gbnhKd^mIOC_mSl}OGjLjim9C-2)F4lb<g2V2_bpJs15bM|Hr5;)PQ4MB5GT!z9s*mw$&?&+RE)d8KQ$>VM8d|%^CboB4Cp)dG=A;j|ZN12A5?o0+dWPyn5BQ_}AJB6<=$+#4enXkpjV@Vm+ibUu#3uhW@rV*V=>~*V_6LzSDLSDSFz}#Lu}4U5elMDDU<ytl|8KQ=vr6kZGVceTN7`VSW&aR8^GwqDYiih^9c?Ji-5%;_Gp~$Bx=A{|~h(H<AY}(RDi8)~v@=Z797J9G1f1{mk#il@RzC06(<}JFa{_P;Ii>79?!zc$3mLZPs-9oVJWIUpA|W;Hxn1u2p!;j_Io4w9=Jt#sYFVSX6b~JjXexB1k%R1r8>RzsLK;RIOB@+JwVA#P!s5${rMtHgRXWVhoLjEdIVaZS#b#W=6|A^WJ5FDQRmz5KwISmfAHXrpXLb?KoLIfp2}9$OBhKp8~Z)4lcY}Fy8c&DP_@S6%7>;0tq6$#A_cC%du9&bc=hl6<}`fnm!~Sm;B^{#_3U8e3EJ*zbCVk@-MV-ZH{}VLzFtQ1SEFR$e}%i)E(e=Qi$}WVgU<LbbNmwO~G%PA}%yk{$flAZ$i|^A|gw)?w*#b_9F5F)XNde&`KfI32r+~xu@cWbl)Q}9+__Y3^yV~#I4~D&+%@v+vwzrtgwbh#7Q=2QOzP*5cRn?<N4s-`Ge1>8d{SIExDjf2_fSGcxV#heJ^Bfdy=BNK4lA#$Y|$lPChmU#I)1v@M;6?wJESpTD$q~!ZH^q^K+8vvRmsAl*cG>dJTZp+35^E34q(VVN?J&ZT|;d=o~iiH~v7X{$8{Ox!YLg@!p`g<YFMW?@+A;U(*|3mfdKAZLm$3OhhudVMD|laY-Us>3>3o0ZBr5aFb5SRA!WTB_HchH)e;4JyAhP#4bdfc$R+=#R)NrECi&&b_72FTw;+KL*RFauD&rMvssT19%E-xxe3Pf$-N;S3<*o@h;`#1S!H!qXUynvmv4%ldpzGhjYFDf&e8{rASDPUj>>8YGjt>`YXXMvYA+)NBa)Ap_^*WGhW$a<j?)26+UL~sJ8L@u10f1qYQ_Y9X(uPlc)rCtpjTtiSP!O!GOZH7`&#L=4x`O3%Cn^(tVhV+raW!UqZcT`k$~^IO#<3DwVrWR;=&)W_O`YY#|jd8tb^li(N%|yYP+gcv~w#O5_G5xf3>8xo(TY`CTeo9IwO4+9mKBwsJf*Pp~jFRK%S<En%A!+CH*d}gzSVsxq9K+$7>8%^x7sNNqIly4vzcgPo`(|uP6vg*>oBV9-ZUJS=_*l{+y9T|0g097e1)WiDb9ca%NO~w-H_dDKNmPU*&qck6QoexQhHK_*&V+vAg<hC>t??YX(SKctmO4o4U<O8H|6=H$&-<e#=1;F~dVi|L`M*ECOdfrrfYP-!@+$6G+`!u;uNMosd?Y?B^s(rk4b#;I*&V|B1Rqj4W?+OFPxPdoAR04<!?@<NlXQjCf0g>=HXcDJ;F10@L>Q2a#^{z4xO_&4Awz-+-{LkAk7Nh}y|M2W%ZJ7L;j#))k5Z)V9?9izDy4E>B$&3x<L71c2&*iE~^db(PCe?Y?miaC((C<3fs3KI#g59FT}wDk6n<fO^w~eF^H8ZX!r;@*G`b-E={Jdd1uNw&CNPRDbpTa3d3K3Aso<b(*iX{m6v6wgd$>QH$xIYv@<odF*02N|3LY><0kJR+8E5T=g~Vo{p(|Zm2^7{|aruAM{>fM>d*X+`u~P>Ly!JUST_wZte3-^4VlU7ltuvQCk%r{-u+suGfy)tvUtnm@?G~llj2uBw+wOdI79E;`*9?Nhe8})c~W$MR7`zeWc{k2<HumB}62WI}~`0<rgAbE;1qBJ}pR<{)4J5KR^N6Wnoo;Fk#8Pn=z=_v5Is$R$*%qO@1MM)SHn(zPjk(+Gi-ut(N8VurjBKj?inzW8}6O1z5E{htyEMHKzoEydw*d(18N|^r}*vIm(o;d7N%XJmVqlRfTauie87VJhudUuE{j$0+Tqq*^R5A>L)0KL}ZGj5zS-k?6gh#j<?q%%LvnUJdni$%H2aN)Kl31d7T-<yR|ju#Zi#hFT}&jtgUdYdnbh)A`8LG1#)p?61@ZA(+=i5rSOB5>7%zYgn6J4uVLt2EX7pHAG53<R6M@S@i`h|)|vT;YV;b(>9w(co#PwtWv0#>|Hc;7;iC<pM(WX?=U|b^?|VlZ5X!dFXql2r<!}Xf$dE#;mXR5QVHhY@I{6bp_&2CD^BSa->3?Q^2;_dIh?s(zbl_iV?Ye3^wT5yyVM*1jV>rVHo<s*7BuR-?2<0vr0TK@$iqb%J<hVWL_Lw$(V6!5Wjo(J`mo(xyw>Pe^{<r|rAj!?wW!KQYqT3XU7dE}0l-acrY(PKT52GoV2sk~n!C*x@iCM$93?fuh<SO@RCMpL)SX>uk{^9d+fkwM{_ub7&RMC*<;)yUQJPm{YD-Z=n5MJh{a9vAmmKU0{Cg?qU+*q}Dr<^mhdsa`ySV+|fHCf1^5eMFcV!lg0O)-8(iv5HyRUDY1r(f+r4m%I@=ggfLh2v$4r}%Tp6E-+R0)U9s@3vnmQfHy@qWpjGyMhehpKO}-D7on?E_@*a?4I1B;9I!<JkJZ~{BZwSAXUmPXvc7SnkKOhN{W~#&zPc#;G^X|%7No?nlvoGkju;kKWu-YDR3%>Zj2l=s^+8K5R2++BbH33Y$s?cklApSimD~iMFU@86}A_p^k4|i_FUo|(>m~@VxGX(yCXrZr+)<FPcQ1{8c_6hV8OGPIt`r$&1hgpYD2p_5^2n&PPD%p!5wlbIgmi7!I+rVB}v@@4Nh5*g6Xmz*ggoxaR$<iiZvE-bYK-qfeCTJ4OWvG<;t-F5MHDHlVp|e2ybbZkkqz9d3!-&bAbUhx-H|gddX|{diLo$HpWA+$lGYP#WQh>t}g}APEeXk{dzcD1Ei13y-GlZzs=}g3&ibLJCs=6v{o#KS$}!DB#9~))^IDs4{&6p!+AMTDVk|>@lB{+j508?^U&GcIf1gZ^Ge0d6{?-xSfv^?uy^SOZP+zJ=hhAn92vgc1yr|DC;0U|LxfIN3!pxK1eEUs({<_r(VPAE6cKE+-yEh2#lU`c6q4D#9-K&q(qN9aH)<=3-u$wU^#jOUg!&o1(;)e2npJo{7K44P>R)zbO?6j0Q{{@1ou{nLb#FC@2>6NkGRxdX7SFi59PbY`+JJ{>+a~DFzIO>@maDT6NK)7X=EZNYGZwS&Z<~cd^8!)Jo>BO|ljnd4v2M7|B#M)N?@FF2u|6s|k-|sl;r$|ux-l_Zv5}QFd&8<X0$T1MtUofKl%a3dNq&ZUvmX~|#H5~VdA@i=r4eO@%Oi!ES+^nUBKhGUIy@h;a2LHnj;JG$Z$eLV>IN)wuOKv*<=X?^7uN|&5-v2TxKV*C@NoXrgipm85*-N64>PWkDuBAkpKG(5Y9V~7myo{c+ZTTrxme9aY;t$pmJVwGZV-(F-*uMaqAn3#L-hC8;99EERVxQ%n)C<yo0!_ymf;Htjt1c@SNPZh%_v!HbFg8_so#z_;tW{lP-Yulz`N{1nF&Pb%Tg<oLM_K`)yLta$}tg0$2vo7>&8b^_9(=<+8+>2Z-xw7Pupk3q$_JZpsqjophzmB(x8p82g~+|QOsWf-$a?Tot~6ksYy!E1pXE=0s{i;Act|_kYr{En-+`f+sW%!sBDe3t5mhVg?$PIj=r*3cqJOwTN85`oJPB1mkq%TR*a^Cxn=D>RL0ZfP7i1xMQBNq4l^mP?gM*{iVPo=01!~^!`34G-Mj3ppuf9_Oni8BcJX7#Y6zRammb?OeLS3!5_*r0$<pB-LgXj^5qGdl?SXoLZ!uAssng4{Yw<Z^5Uf2;9N-N+j%ec>C`fiMLeGxbF*@r1p)7hv+b?#)pacAHa33=~ngOeOIWS{OCce(w#^^#YjBo`tWtLL|HD!sOZ#b874_&bI(gHjhjJA3cSyy<2f*Vuaq^8lgipX~gDt2>^$@R|bZaHJLH(e-3%yqS<>03QnbtD1@kVfG~Ya+bcd+e~!vJyzb1(PO?J<r0LzLw)j;us_ZP}8r(Hb?NjacO)ge2y$|N5;J=kG?v<84{_rgEMJ*$AlY5|IbGJ{5*MVwq{Ge9;J`%@h5}stpfCjY@ZB)n~0!lb>jCR44Itb=O;)Lm=0Xd-_+n$8STJb2*kIj);zr3{=1n%0Yq=NwHHO71GTG{TdJU(0k_z4s}dQ~>$u!qY##6PeG8Dc!Y#J2E(2YPlf{;W?ESgG44Bwv2F$px8rh`S727=S%SkFD4BfCKz)#NBe3|MhKfQTMWJPUM>KOe`{UzY{`W?|mL+u>!?3ZoGbqAQP&*TC{A3IlK=7<r_2Xm-zv)&6Q5I#9wFI<`s>}+Rj&!=9&7lh+B-b2#vIK^nV9aA(&{KE&t67ZZaQh>hoY*9$HJKFZS-swe)fWUkO{*Lx)ID~8Ru<aj3Ue0Knld+?2LH40gIzM8wb~d%@*pO!)sIf#VqhDC4xVK>sTlH3QU26xXML`UGL=CGO%*X-!+&)Tt-6C5EqCvm6VcrSO7e}mmx4H5ZI}qo;(eYA*q;%d<vT}!Elab^et`c_$&6LBZAk(*TtewHi1bzG*j0u7|%lv|F``H#unlr5OKz^HOv~=#$1Udx$$f&BH?CK5rtbRxxLMmib#E&{kfSQvl;1x{Jy&^lY(3PD?|HdBh`}hMfqfE>ST^q0wU)ExC!v~qj2Ue4ic+>;E2aEdY#A$PU<q6v&**uU%nP_R@tO1@mWr!c`*hDngcPfu!+PVO6#f1ZzDk-PLpjp&6kE%mhhtUBif+j3mwg8v@AD0;1u%b{R6;_EUsew)x!+h^>wF@nh=qG{bhL8FxAw;<B`n!HZi7tQ{BM^x}l;7nZw&l&gb37&`31zA-=euVXr-7;m4%J<(s@Izn!^ZwnQ8-DVGZ~i!e*&V>{oqeiap4UhI4TSY?egBQxhV}aF<mH~bZBAdRey5W{K%szv-KsD!lB6Z;ottYS@{khx*{IjvP2Ro(jJb>aT^=2^gUr$hY5s4BgN6;Y<lC>rgD+T+-A8VNfqylJkDWPO$%!OR2zxUA_$iCu|4e=^di|{0bU}g>+&&_B|wBg*WV?of_?!=#FI8*HHausoxt`)R(9htv;DN2F0)!Li}`#Aq_A?l1X_g6tjp~&I5>~#)~wIi>O<25CVJT?y@sx}MJ)23(FX<dpj&RS6CeMl4|xLTZHk!2A5sX(;5yzdQtnA8=3@Uvq$_jrE$9h_Dg8*nYZVZ<>s*kA)UEF?P@sUcFc!B?=!yM$F<EHRD9s!Aro7C@1^R*6j0ILyX{J@lxnt}=J&2`O49?67ffkF>eXu!VBs+!TQxk}^mkYU{k~8`raft-Xd|QU-Lj9p*kdFGj&>atNZe$i<5aywX{%+1VSAq!&mx5dEBIA@a;@B*WZ|laHOsIV;S5|d-rC6veP>OB;`u*URQ$_l4WXOvgDC5Pdk(bcuz~Q0KVRt~)NMn&l&v5gGLUL-76%GFYp9t=i*?SV8ZB8R4>IW<xEg(t-m@*C*q7X7UuBD^pcxl^yo6vY|(vl`_7Kze>$-cPnl}K;qrw;pM)<BI?5#fCkZDG2C<D*fm&m!vSi3M-0N_cJK3OQ15QsgLC*x6JkXcdk>bDnw5osQ)5Q=pXnT@(ci5T4D?kdT`1a2F`xR{88JXt-UqmZFPyfYy1xCL@^5ayHzr843V>;rbcG&WU5tGj)jbf$91}&tW^6hSk<^)t;S2+{9VU593TgYz;o<nd6qd1Q^++r9@PYIMZsB3KW;;l{1Y3#3lf>yzn;nvG?r2A+j3MSq@ijl<PzD^0yc^n?x&84WVf>12WedQEP+`(aPX|;~u`@qpi9@rI{cP++0|FG$^KNc+N*lPwkZXQWnTxuv1r!)S)9;#zPMXas}2sE;FXaiJ)KAA9(1HwP#?mbh2k!f?!x-<)fjjP3bHef8%r^=yV?dI@{WDruB=TeyHGIPa5AHm8AvDN4wzf8-SshOLc(J#s%M6!0T~tCYpQ65NiDJO_1+p<+(X7RwEWdPHAxISiE3Gzi96pJ#ZF7q>+z=H^c!&LRpOkGPndbG_c!jh)&h942RspJ%BlnELJrQ+!c%g$BGI_vsBgqgBG+$cn(}wUVwIOfqMPXT*#MHX)ujx!h#8QLjZf(x=rm=;DH+?aSTf%?tUIsW6V+7ZGb%8AtR&q*S*aq;u@SYp>|Vc8Z@i83Lk|;$e_ek#Pfj*m@3YP6AII3z9znqacZr7`6fKY`cNdoZM9f2|6r$$q3JORiR=DZ0$1DfJp%M{7OtW)0`UzXe;}om0GjA`lwodzy*>Fsv<-*2WQ8dm<fG^_21HV@QKEtbg2l>Y8$!I599<H@`oef}c;kNX*4CM_B^S;$WGzpY5IG?p@KZ{jsA1fSHGcsZoD1_70}<c`{=vf;BFcvHQ6hA-YB=uT;S#!+H$^}9lqK6`5qcyr6}ZNg#LUAT6V8;93%Dkb<gUbT@U7!fx+3Im^Xq4WB(-VN4}_f0D$YC|O^kAJi>fISJ#P+hqUbMht5c<;yoMKrio2fYw`VF@0bQg^!QoRb7vSE743e1hUGI@Dy<@9=ge~Ys`Q*tG-|5CqJp9himmzmQy_|y|tO^=pj?j>d@7?$QS**O<Lkr~P6ZqQP5E?#EeRRfv8?@J|pa>M$7w@I)5O}~zmbHk=#0pwBAkYU{R3PoJ&rd>y>-z%F=uA-Tq>0r{0+9j%a5&+PLn=7VD0Wbg-0()JUq~awnOD9<k|CwroC3@}Zks39IQMt+HE}~WfJ-gyo%fU&Q>%;+2sT|3e^Kln6PlAxpT>E*jNJ<$cMi9IWZ}gGgdA{fkp7ZSj{qJ!9^|)(RqucMpOZAusS*BXevJp?IpXb1E&S`ri=9AoH^9tdYrv^xU7y9Zy9nzN4uAw_fVr)Nee_bMW0M2DJv6j!^3Zil{2)J~Wds><XrvQi>4{jm;RHKB83Dv!0FD|=&~nu++188n5{O%Qta?$XXq%$Zn2DB|ofYDm;7ghqfUdk@eGu7l^D%h+Ktv;hQ7{ECU>w6$(se1npg{JLB&6K$q;^-!RklpFHg5czz_0m-raPwnUI$?jlPg9$7S2@g4|pET2iJ9Oeecd-T4OE+7iN-B$oky`zKNHMpqXhJgus-54nmqDDxt4%cP}R0Q5e8>i5Wb^^!nPc<^;%E=p&qNMElV?m>Zqm3Sp$(Kn|!^{YI6nhl3lzzZi65$qx(U**;+*qFmks2XwFCVBF*M!*{x69`^zF*5O*KIldI7dzpix6t6UP%e@3_t&eyylRSyJ%s)(hN$f{jwYrd7J2U5+VVAqutCicPGG7+<6pnzlTATa3VeE;4DBBoMjhs;Kq)N=RAFDr0WQPrKJ#y(t3q9eXFwhGju5yBWz#Da5RbwrTtG$P8YaEu7Z$#Z%pgW~37COp%RlhhuCx6Hq*wHv6?p?pS`FYccZ}S~tMs#wzMizX*M4gi^a=?!wfWNmhYpOpu?o|$gGA=(0ybF&5HIIf4`1j6mM59AnV`|y#60wt#cKMlde7bPgS+X9|t&0)teIKIVkZvx1BO;&=REph1s~U#NL{o|Q*}CH!&2YEJCPgK&to61aY!$0YN0u;<6S7_xN9YZzFt3K|lc?Dphv1PGlg0U&R!ff!TGYDIP+gLo$dqc=16hol){`H^YsGb2NcXABWfuJNQPC&N+#;M?f-DzP|H0lz?1*#*B+`i-GkR+yTGn<A0U&k{LII9>FRYHj3;u?CH4KoW9G?D_U}S%4jbKa4gOJolMGUg@{+pU&|0w($>+n#}LI5IXDzfrvu{pS#N@#qSP#Fh_ieg=yF$~}~K(N_?Tj}LEewB*`Z*j4-7pchbLQ20R`FpFt1wfPCs(GkW@ys9I+M#pRHeit8HSmzQ)LyLt`itYEl#Iz!=dN5kw6~{{90aF<t|LaVDG<Ea0!RVUIEx60wimE+CNV!R_MQz)RzSb!UIF?JG>0ZPa!ay$KR*>1b@A%orYnZ-zF8ZSXG*lD1&_(}Cmc~r|L#KyP-U0Pf@58SDa&Muse@$j@1r|#c_EijS;^My=dTw+H`V(SiCNC%UF7i_vrht9Lw?jY7&WJCaRKj9O*Vt1Zh!#T`;lX|TSQZY;Q~MMwDFck?U{-?{Lk-BASo{%t{baG?U~IJmo*8ZykMGs&S1FxGm}QfM|Bh!z_fthNf=zA{dj5px7O{`(ei0xcIa8u*0{Ag4C9bKcTnDQBOa<7b7%KsajIbF$2lMoRDRKT*=6I)+NIxGngAZ{ij+q1>~I13cyr=&^kv3)WpN{<Cze4W;A26)E5o)B$mLoOY<nP3@$BXw2d>|JXttBf9zD+bhqr+}BfL$|>p-W8{<9euoHBLTK!-V-{LS;qrE)KI!W0}wN_pt$D3n&1`Hq)JSbxu1=BoCU3o)*)WAlmqP<SqNTdOe7c7pRU#CvaS?&wu=2yUqw=3>Nbbd_y<#b$9leBf1~^QvfPx(+J<KJxD!>-=XzOyfr+z^L~@<sCF(-od5%)T!6ds)aD57C=4RwH6IW+*}5LrBp)hc)uca1?*s6X<e$^Z7w6luZlq3yA@T+%<oyB2I3$azOdJ1Lx0u7<F;BdXAc)r*Ee;FOs+iFvAX~GxbbhZx+b$oAy&TD1=r6mlbM91iDzN9r@5u&>&uX9%*EJD_boJ0q^Bt@@&BjbIHXXrrGkSm2W)~H`e}X=+48D|gpOWcyF64sp4dxow^#OpXm?;jCg=fBjk2{TNYW{;Cb~tH8m}jH535N|E-*_W0ni17DZHzAL$@xy%aW)`X{KdRxynSqL;szMrY~}Ff^EMuE3aW=pn7He5^>IlgM;k;OF7!X!8)B`<Qz-w>1)!60kk;*_9~f9FXyy+UpE~sZEpCy_=?2+QBA{6ICB&_a7%oo8)6bE;B=ARY%zg~DB4VI7rlx<LKL(Q_2EOoQ^w*Mz4L{RD4Ki&53=JdP6Z9hKngU;kW%d39SGYfXiLda3E(1G1IZ?V*X6AYxOu1nJNPZco<kYn*?v}5+N|aduA3kkR7fz1i%=E1&56j+%?7)yDsK0mZ#;bH;>Xs3pv0U67|1(7hqe9{n>NAo<$gYgh(#LbWMT_87;r-pF<lj#-9*eWjv{gya({AsO=x<|c_ii~+!$RpQMrNTTbcmEpo26k@AnGjt4h~J04%&Do<v*)S%EWmrperX+39Tz<sNSqDHtvRW7{K_ZOlYcx13KFZP4lHuKS_#{Q7RCM3o7HTR3c|LVso3zl*TpN;wGpB4hYj5qAt<sol^o4*Akvqneeu!0VO{Az~4(66#ivH+F5D0R#rm0b3RrZ<0ijG2)xDCt4bD%r!%O#X%rCEZ(Jj$hhP<HEJ)#6n{M`B&5H>XF@xO)}2pJpRHvQj9YC`v@QG(6<=WkC<wo!akXYhymM_)XSokxSl-2HmX$b3@s(@)VfgVg1_Al`wG@IH{t-XKe+Io+4$iQxeQu-|(YR^$ruUl>G=WBbXMn1T!<n0B3{)TZ7%SezbQymQu82LVD-5nshM;@72izabJnaqnT(3l&Jhge$*A-1<&QAOEti$bB=^DlvjgG%#R!v&_hX+&-EM5z?xA*92PpzGG;!!T*r!2Hi2`&!KFyDlBV%=ta<=lDkkpc%@t7yp8X3~lJGFqEYB;6Z19{;<JR#hOJQ{wQ`VB_F>TnrrejdEBd&^aE(uvPA-^RyO;9QIWR)5Gk@UHRNb(FYS`N-4f^!5GBSUW^-11qvZs9Bn(3kr_3gA9n*Iv6ymh_XJ5h=t*}NcQ$HSzfJP!ND>+jpgkQ*XZ1b^8tKdoG^aE|^ndHRVccIg=!k0wM<HXrP$bjH^~w_-R16lACC3Hjq|uSDHHjL*3a)l5Q^upR86vp#{wv6u8ki{@?Hp8mUd}wwiYm?3DhW7N`=Jf9IA2ak1*V0=M|CIFQLS;GdT|A~84ZP39oLqDJ6<%z1^i;8>E+{<BP7FM7X1YW?c<2}cHuGosH@UkaLD?uivqx(y?g$$F-hUtXsUHNgO922Rr<GS4Q{|@6x|wmMKW6o#Z{ak+}SZlz%d(JdYx&y9!wmI?3iuW(a%-|n`G3Yn%jz}k;KxEiI8NOo6m0t@ov;YsY7~V%Wt_8$XP=|<08g2{&pKTFy{e}BxyF-@mb#zpJ@V-*7%8T!?}7OP%pt<YD&6r$q*6FQgMAJNR6W*Mh7wt1-v_dJ3jwNXDRWJ`4CvmNl38Wq@Z!8bsidce+M>GqB|Er$cDj&QVcFqS`Q&^kz~)rC5D$2+(Jx%p?9Se6Uqt*f_>xYCl6a+6YGw<eRFH#3q~navtfW9!0>Nj0XWgD2SfY9^KIaiDav=qj`_HtocNZgC7fGqqcd?=L)XJy+-s@yDt0J(iHZ$CAjDP-3)qYT&9F!XagKA3v0^q64at(ND?{KM9aW&H=~}=Go`at9hqrkf8Ls)fEm{8jW>w--X#i}Z8wY$}!9s@<?4F_i)e=9sGAFe5+smdpwpa_15Rk3Hln>@7>!n_ndhaC3s@Oqlg&hMq1Sm85pe(xm(!d2_9*Kf1%5oDn(w<!HpqrYzGy2EQSe{bvL%(32cSTJ8WDEcC^?X9mg%*e-8R)38crsoQit?R<V<QFbESva<EyADhD$Wi6x3$7IOk8%`>RbjnH?jG&ZH*x6+|8-@Idi?yve{9aXD6@Qo60F*k5yIEdAdgetUyG?;za*X5bPqn6K@=U1BMu%%=5!sc7kVKc1IkY^n|38AwmD#kHz`v(FJe65I0Tsi=uhz$R;$D7cZZ`pYbk}S0q5+G0WzZgx-h8IgQ9PZb=5T>RU@^OILJTcI&$ueQ6^Sh;9~E*t!|3Py)S$3}HwQlOMV+37mO+95xhI!m8(_@eqLVqPgnLTH@`Xa{Yt2I#J*RD~VgkL+b)`uc2I}kgD*@v+_Amp(Nz<!4I60S=mUgIL5&WGLNtnlg3S_kU!(Yb*p%fY}0Z1gPGQ^!NLlo!4~0b$c;U6P*qk+SEqR5392v)RRa{0Kt)_TZ)DlOL}OXHBoB@fOE8D!UCgJ3J)OJB{1SRk3yTyycuOI$f{gXg7HANwA4lwE1_$rDWN^*GmS3_z4cTb5FR62nMa|+gWRpDlyt<Sy?7C+Kl_^;N%6c|x<0fFvuT)}+g-9ee0+73xn1$^~%45el@+bd{U%Z8he2T-5{(C4UT?QFxz_d=0tw7``{T585V4vi!%biG;{Ccg~!fWaI49jo?ktmc$=Wyf~^nh3b=7%S<fp9Dr>j7G=D5(}{&Yn?5RLP}wp5>$z0I1}ZJJYx!&a7ajGvjKPhIu^u8LKI46%j<t-dl44ke+ixLRXfz<YxZ{9+mbM>%4}ZFb+JM@IJA`Cbnf13sR&~8@CeY2Xnm}0|ab#))Eb+P}Br5gJL?$IX{@kk2fp<Hd>bs{W3q`MT}N;L4S?h_eQ?OTb~#J;BYf{!;C@y*8w`{=zA^0X91U=_krwX!A3{+7q1G=zUJtkg)AT$@|E4?==KC9mnd30PZvgTr*}26)#g%zdHhUD<%sacplEi*x7BVC*BlStzxvrr0sy2<uK@D;-5Vq$c9H=3l!V65#Hg(h=gEKJb=@DNr;nz-xmOUfc-4)-CrR81^;>0qp^o(0=+dX#4xM#9#GqKCt>x<jY<-8O1nyQZcquA^+()wjrkgHyR-&hR^$Ju{-hd1I|LTfi1=ilo8v{@X$vVe;sOF|60NlRy>d)zIU{s~xn=>yc?8!QNkQeiSAk|74x%MQFd5qo5b`%-IC(^4-WYUO4zI&{H200%P|Lr(0#zCey(?9w(vf>Hd(4_a2!inPUn8qn(c@a}WkunsEejQ>oN}C~)92NdV1y}`FY&8&rrt+H6Q>{pWsf!p1He=+W1KA)}Vbq}}_0EAPEqKdF&CEsJwx@KdcQOh!Z_`>q*cJ9(l+ER-!6p390ZCynG4VlJa_qOgX`0}zl_1c(H%S0m0%n5V%T<vGRN3uqw*1`(!y3^9b<heVBiKoCQ@8Ogqr`^+McyWW`NRDNHvVY8g*8hGaCF7oVenk=N&k`MsE$5sip)#g$_MZ~y(l21<v<1&oB4PF_6yh4^%dJ4zP>GzC`nc9j#fR!au=VpB33=R>S}=SoJp<+HRZXcpwXC}m!T#JX2u8sM*q(69#tb^Ex}j101+|ngWmhV0+_cF`+}e5cJ^IGi#z}T2sDW>3QrgC%Wd8o_EH?je=Q}xqZV&a>PaEj@+<Y`Enp{~A%#B3_&SF??2-Dh&R5;tdvj6&27WK3UY7+MD~diP`mxk-5{BdpamGlhg?he<z&sY@A;cLUi=AW)`y6A%6{Ph<B4@QC)XzaIzsTMk2#>#f#jvF-oAu%dOd=rtfelz&9cTj?I%G1!bsSjt28hkL4xUCAj21C8$0y7Q_Z}PRCxLU|v)wSGdSVMgw87GCjfMv+K?sO&81Q8%tP6e@2iAQJ88x9W2InZ4E1MZb6B6cObaK1muGV?puG-xKpTPel22m@bl#wtM;_VkuRAPd^u<uxGv>`3@yO{@Zh_V6Qd+v}~*RQR@pL_nRbwg*V)d!>WWcSSdowTFUY{z0Zfz0hL#=Pg(fKKEmxPkJVCsLTb`(w>?^0G9De1}{{_b6$xHkZk*%ZyIJylemTtZQh|=djHsNUg6=uH!ix5Cj*%dF=Umz!t?_2W2hipFSkJb<#K)woij00}n0ZwrDA94+zRorm`Doo};4LIQ8`%mTx>NBGZuK8zU6si)IU`2q^5hJ6bHm<6MV=I##6>qjRp{(K+MfWEH-Z!q;&_McpWa0fy$K=pT57Nls(I(OfzS>wF#0|D2|?)bd2o0&swN=z{sH0NlYrwZ&XnOJWu5T*I!u9mNt~Jz~|^47c+H5|mXyxP%;yvN@nt@1#Jq(!^dG>7Q7Tw{Z2BU8#n{vSuO#XU4M-sIjXR92xIs2@UPszAK7|`bGwLrr|3$Ei{5}tTm1=V*=?(LNzYEV5dC!9<4stJFYtKuEzkpSd5`QBUT!fA?aX){~q>iTIwTo+*_0GKmN?mRHBmS_p0i8;P8APEteev?lNIr_+<$1-TXLc49Qa#u_;v#5-coYZ0@u226+C%XykC<H;|l497`U1*Z}vQYp>8^q-DtxhRUk3Os5W4i;MUFZ5dedn;>L;3#iympW<wePeWaKAQ)qYS><x!Nnt&J2g^d3ZH>u&wp2gznV$NfNI%|e0^3du*&o29058M}<AQR!WyDg~7D%2Yu<#GT9Utf53^4WCatOXDQ&hqmm0nsx=C3}K6?oenUi>LT8TfecT+;+1>tHxIWx+YNZZEQ2#+wtRR!^qAjV^Clw70#P6OTw@olrz0%7Enw7nEan_;ARflv?mGN7V<1203p<1Lgd}70J`!V;!V*ry!JJ8sJ2gH_M}LhEZd7EcJps?~2Bj^47mxaEwZ(oHo(TAqjvtr<yf0g<1G=Wwav9QPQe90BmGIfBKCOGD8gv09y;YPFB(QY0O30gbJ*Ef=o!)yU}ImzI4pfKZc}E*&?gTMDyyjk-7HE_U8TO(Ck?r=R$frNW{QbuL&*#i4FCy1jS5c9WGuGU+*LDK{s6eZg)1uXO>xiFoD?buWD0!$Nv8IZAS@%9X_Ubz;V@*03+4CENQc9DSPo2FOOx2TmdW@J};cr1!(nBOgz0DiXfN&W+v&U*n(MyQHJthUe(&!N$zTm&<OyHrl!iRDWXdR6otrxo77%bshhR(|ICr(h!oZkh9T0aksQ(wsyW@;CW%Zze6p|cWr#juHFjIx1c>-OzbN1^(fsuya@fN~KeA%;8PjSzSu!}^gt`FzS2E%tn7)kx3K2BtZ&9I4r1M7f@MDG@Zx)1v2<xiwLaw6$aQd#qA3;NN5{Vv4fy-KmZ*n4R2SIsu0i(k|q$A$^-3e<O$3?${Iv=Wur_!}S@UZ-wMLLg6>S!xy@2FIY;kLP1FRT=Nuq4Iyh-C)PfA1@UKgNQ%0%0S$o`37kU`|BAIvsy=WoCna3Ns8mT~xVpS;hv8c|>-Pidj_g`D9_}y&&?0cn?|D6iX3;suf>r)W8JgE89e6C$R}=t4<S672hF14%`t{a~wwIM=TWcM1T+hf+wj{pE+s@i(=a`T1sdS7jp4Ypj>}*Ol97~>zTRc5zUb_t6}MB2-*Z8{yWN^Jmc2Ryl1ge=3~5u@V#BRC(3O<&h7wnc`ur6g1sf+^`K_bVA>!K4oiyq*PHUVDsu*o(CTqTLe9PhoUMkpCf4F#iZhZejiyqJ@AR;=5fdEKGV)Q3g@PM`k3*}A29Bc(dHX7~qgk7`>lHMk^CTC(&N~+5ty-2%U)w&{Us-4W;LP2vX7X3=16>5932Jku8A3kZ0!OO$^V?KoL!Ez1)uCST2Vm=M(jQzw4jcNar)IlIycV2leZ-HyNBh^lS~}YW1EwRMq7Dt}u<R^0DCVw#>kz|PDj7-D#<%-~g2m3B|4(Oo6yV?$Uz@R3a`TI#@EBI0=|=z_GA$`&d&`=xNh^h)#58|B59BC}cNz-hu2*m&>PoVVp0KdgN+3*HO`G@xJkeck6&l~EM$YKhUnITOZHC0PWbA%*Vo>}cY`k#j{Xly}c}sF$HfBig3DV^UJ%S!bfI_lL57B%|gjmh>CC^?pNN1#bLaM*d;z@iq7#<EE5;XlcNJrw%WyC`_I#AIu@75*6dE3KnOv+=!0a3viP;)3fKe?1m$6MJ4E^5r4aSg|W-DQVm3{7kMXDOrjQ~XCrf1kcSl_lX+g~4!PUSoE@x*&jtegY}TIlRLkVeCZ4Ulp+d+#zAh`&N*C1G<_#Pjh6!>*1?(Z~&BFUGoUi;A3hv^Yo&pEOBXA3B~cBK|(IciYo3;GT7rILk2DnES^E-_y=n1;lou$AXzO^dH5}+AyD(^i2s66UE^;4#SAN@8{-(~1?E8CmKC?E7^+Z$M}{+Pf(86gH>K|~+7wV{S-wruPOeor5=%WxP!%;a2yb~#(xta`<WCDP3IBEtNx?o*104-#J!sgLG4sXQ#+f()Yp%NgHs28BFq4J8d)D*a!)8>wL?x&EkQwtdhA$rNq6#pViUj2_-UWqs)~iWJ{$9vZPpnq7J_;@wXd9+*r_6*gV;5PDCWrDT^95Ll3Ie5ykrCI_6P3CH6IH{i)!@y=FU?tb?G@@Fg0Dt#yBd$6yZbau*w{`)mu^VX_s}u)auc@K6y>KS?k4g#NDM8S@s4C9CFPw7g-1fuTC#foUMsWIa;7RD%I_ib2S)vxmaxEn8Caakr5R&P0_C_!@nk+s6h)-NYjyE8$w9aiFwYVbPp{DRklnMRULV2AdxbTS%~i`!KgdiK%~Y@er?tm2F{=kRPL9Ee@IB#MPywo0(W?5<d%M$EZ7t$8vRs-fiSuSzG-avur@({@nNvqmMah{q%CV8M{t4`&=4`%B#)>o%;E<_=eoR&02>>YUcKAMBj<hFWvXv}ZTNYR19BQ~_Nnkf7bxR(|IHKRCPk)<^CH;uMK6UP{H4lX+T7*+11u0G-fZ7-MR72%@9~uHm!j<$^*6MH}h1Kq(n<zF055rYb^uR~(1&ZVSuN_8yLb4y^GXLKq))&O?N6v`mnX2QY5TFtZ!4I_s6(hyu!>Am@6LY%oKh;95Z1Szf@vdl;5f5Uv++~^A7n+LRfoLGaa0YUK?BE!-yXQ~yMK$tbD?EUaEVuuPisdQlLAm_LZY6s$H!g4(b(gRU%cwfx=%2rQe18Pl#0Y%#azev&IR)7~OP@INOSzs#oBJc&H5WjyIV`fI`*WssoZqZ$w*bTqkTM%(UOb`}=uJG#%5q#QX7<}|C8|&}aU4$m;gNmbNZJS<eI#ou>pJn8VBeCE0+R8>T`=jpAPIh_!NY}OcT_I^1}N5QCu%Go^?-*|+{mDFM_sEXv`P?$z}$&d5wIPnt_DbQxNfU0kS6(|AXJjS9VCZyTs18Xbj>S|V!YUj5KJ~$rleOY#}m-Mo|=l}SjtII!ppMRtOm-=MZh&k;vEl<-O@7BH+|eEq=Ka6?Ft5Qag;dR48m%Jv-1v!3iJ`RDg|TtrK;yKjN|xpVf|oWFEFSGoC(CPPT3x)UnCiewHn{~5&$8Ciy-%wL^n2NJ+J0B>)c!NL%FfZPnW7tk^)Jr)Q8vhT$H2bS9cY3s{cG*g0`iT3$>5jFIKro*0r9#XbyZ@B`q*5D3GphPSW!{z@VN0R@eH22nVlQfZ?Fxe(T>DAw4@^OWRgnjIBD;G$obS%~H>-c)^;*mNJP(mmkE*VK7hgn|Y~lM`@i5<joTk4!)IhSvVcn9gM|85VVlH=Cg0cLXOb)YKE1X1XR@jr};L2P&mx94FpVhQ_O!WR^Hr=K_9(O=70~u<+rfMN8YdzQUx7}B=d*j*D0TBctpk-RspNTqHx(&lDxe>Tq_=W375y;?rcwV?GeKsZbV(j2uR6woX${3Sm#+uwGA_FV~hYur=Q_sH)>`YWFe1dSBIRhfPb5Ev{UMGm^;uhlt}lCu|;1H2%St=LNO@Dqkjn)gKP!((O#B6gWC&ZF>hgP<`!4qoZc<6Yn*mj(GBJEun!D8pceY*sU)+_jl<ph8-)i4$PK_m5rp}Z=bayxC{95iJ1}ctZb8MdhPmzLZbr8oQXvzA$`+eqoK0zBu##^%>HS3VzToc`ySQxGsX@CCxgeFbLTFCpMKw`_qmW^sW&LKU3hcg3^v<+feEH55eDxW$HQ2*MOh)$8^;Fq<wX$%mxdc2ybU~?YA-K|HHBr&CF)*mI<T2w&lV==y7mS$j|1%5^we7j!x1*u9{J0LevyU9lD9LaD?<1>-7K;UToY59cfxQO8dieB^Yt~W1Ay@Bu{Y!->vi|NTdlg>~FaVF)+jn~b&*a*j(0u@P%j!CLE5-U6_TJL*TRqf@Xe!z%BhmKP6O=u62H2SM8`)oA>)(~Aj0UP**hk|Myx@CWc1U+xNkX}w(Ihqyv~VRs=8cvx2c@MxNSM@)?<emZ=u~-vQXjcHmpPb5qA{*|e<qOpMsW@C5ZA!yesqdj-NiKtiwstO5tP3dG>tMuV0Hv9JzwLd)bzq7spEx+{0OULs%ZdfajnG9;hQUoupc3px@qIS(BnvN*!laMN2ripa^uQCH#gd1HULZpddSuBQv~w2ak@Htk#^T+h(_=={80S1Rawzu2W`~LCuJhx_G9^jG+6SrXI!{aBPOf*^@-1k8Kc{GniY198E*q4?qw`0DD_M8t8P~Lqh*2dTjfCRqbsLfs$_i=IE*1Zv)BcudxL}Ev7}K$wW1HheS^zJKKD@~TH$10P0-#P64ML_vXK>!6zt<n4}pZ`8;fCKVl4*}-JEtODWJeGVPBI1#zcQAT2QivauF)>w0MHK21Wn_RZTn&s1g6A%MT*1AbLu#2e{FTfT2zzFakz15RvnL?{A$>xzVBc6oC;aZy^Frvc`@igPn?i7AI&$pfTR@!eYTO6JP+M2tXYm-joeo6?Z_CH3$xvCo*2urI%slj9w+S4T*X%6}V#RaRpbugrDn_i;Z=a^~D@dO4%ht+d6zn%&7Pagf8)#pfz<Xpo?I0-_*6NNA(ieW&<>KYyN^~_n(nj^cfArMg(0jguM8g8wy<9CNHuN(9~-M9TW1*(BjRs59EQoULhLbgrD3c-Ti1oZ1fdIT&Ro*_A?lXI5|Y~fcxHOwwl`B+W&hFq-^=t4!mOet`*G|QSw#XAvQIPN^?t1^fJ=Sa0UPpKe_-Cs6(I18`$^6pDgGb7M7H?XxFH$+pfqwS&Om;<mxVMSpPCy29EaU^SnOB+%8abGp9SVr=hWQ8kM4GMhD3WXJyc1QJa4k=GjaZ0j+s)Vo$m?_tc5M^1aFz0#0#-;i{pTHv83+5?0{=t?nZw?;0@PYv5ATc!2HjChKNFb84VWN-17oQl@d5j+Qh+71v-CjfN&LqB4lsjf%_ys+tujpN;3VpLBpQaRX2FnITR+n_v{s4O019@PQ@Pw@~nBt%k0dm8fAz-Fc$6isRCZiV0S}yw~tq)oLI+qS=0kN0q5xfDBd&XV{R`bviBjUv@~TNJTyGAY2MriaxYSrMUxsO$dh8EZ^JO%9RB+qvl$gx0*cPE>Dmi&I|3Sf7r9WVZD~Z@gfAp&0ZWH#&}NYGjIjqF~{Nu2Q#_i5zh@2J=qPA_uBwNbo}DTFi|s{(X^^3$43B<>w@6`2~cQLfo)kj9(s-`+K(95(oVi3A%Vb8>U=MXtdpk`%z-Qaq$xu`;@~4im*30d`87gudtq$^be9isb3}}@Y&IV-tG>c8)-GJZy`9KOnsJKV#TA&&tSxah?>P}ykD(ueE8_`V^)bLTafqNhEQ?}hE1NGIPPs<jW1%D*3;ER!d1@Y|7}>MBAKzsPpnfll63jgKA-#q{J98DBsBn^mQH%*2oY=W28o191!z5`K;?3%pq?`S2!(zh!?Wb8RP$GI9Qm~vZBmM*3jz=^v*!v0XK0>LKjtX}kF_i)7?To2(uIZR3fyqTIAjSg~<ckU&X~pjXrS25VS^C2hUL>eLd_%bhh<M@3w|cRX`eL@8%Yyvv#00pyx9PW16{ecOMi$+0(e?f{HPjYjY8{}Y##59!mNSn&00Dk}ZVX7#!t#2RV?)sk!;)grrjZ^<Kj#J93Cr5e#&jM<fDFKRNB@vmPNd+d+gY4Rq)+FgM@vNPtJyC*2M+)Co^a#LydbZ79*s;wy^KOzy$y@bf6qj~`GiowmtIG%e9;)&F+LgXA)_hHRYV+ZC{7!jWM+5QWNqsLwaKMDW~{Azn)o|%)2#L#B6Tt|V!B@C5Las|vnf_n_qB=xCYx_AQxryxH@MQ&#x6<C^!iIN89nSmLfgRvBE?yg&eNqX?F!)20n=YpQ3_fB$EWE8pt`*rGPwJ*&gm~GSv1_>T1T5t^rA-<P8yFfYb=p+W{@Xi(d08(A)w>orZRD9uJ-;U*zO+&vwbp&pq+12$45w%<}fd@+?85={^-NogmcYf`quZMYv6dyg<i@52C4n<rsWY8{T(u$^6v&Qy*|J%EFLw+V36m@Ay{T^e*&2IW`7&%>nd5m_V1!a?xzr<d6KoUfKnW6qv&VS(O6`~slN=if|&^n1&>T_rfEebld^$>N<;_znhsS0zKylZVjVoc*(&C&?&<@;%9B2b&=zna@rT%!<ZDCzlSL|3!c<4qh;O}CcyoaghiW8%R=z`;0_c2|fvVR~DbL?bp8hx}p3uq9EKbDfOjcUOp;m#TQ1oVm)=F~kqBEg>Ms;-S<~eJ|B_;hi1C&8*1Jzb^e=YHHyr+4r$I>u!fMi!>l<0ML*T~(_)5z@Kx7!8lJbqgiTzdC%=!t8*8fYb!YwX@#`{H69S{=YK>kL_yO|7?hcp=MWrW(8*EG5%H(ygAz8C_He;bUvL*HEErOi$3TI5bfm8Dz_PgZYa}De4qUHWp$YITU&`Toa3TpK7O>{^QW?`{E@7;<P0bX9O$|0`_47F<Kq<>i++5pa9B>*d+#7?<-!?B?O9cQLrbJ)U>+_Lya&3CWbv2T-`zjT8j?r-^4c^U`KWcJ>KYMr@uH2VqjC^sh<RU;I-q&>Le*d*lvO2X#-{9q7th#`9RZ#4@4x0TI)N#ap<CG6`Wu-EnjBg2+u(@ZK9(ls5(Th6dF+w9Jv;Dkh<lno**M(1IY(Sk&Blgnjj0C5%bt3*xZ9A4ic9sU9q2DW|(?gu3c*TGu|OeqM*-;tpT9r&FBwM$yXzMWDM)0(Y5P$PUS!fc1uq2^R~TEL&Bc!ycBoVpRB1a6GRT(kRYtQ-2a&YKp)judDoT%MZzV`a4YpW%)r@uW@o?;j}Y%R9{&mC@op;+$74~r;RAi>UM|O$5e4H?){%y^L?*386%g9fw}ev>Ps*3zuAXP6C$6J0b(xD0K;)bU=#S=ugI$YZo~SUnJ<Tdn?|~=QH!ueD-|1fqiCsC4j0UW4(7oPYHYZkWwQ3=!aAfVOERG+)yI~mqm5PC0kg~{^{}~hN+P%iw#wQt#0oNoPNh(Iv%(Ha0POp%Ko5g(HdACrec3Vy;f%gCa`FEFoMWN$<4~T3Fj1oikRya$u+q)3sqaQEGi=}C<6f*jhi$qhIe551gX%MC`=72N_gy<_r{gP-J+9|%>E?kqqiGNx2TMWV0NBT}p{wqWyz&V&#dwfWP)<#x8A~nCI3zjR+r?XH|?pqps*_s!p04ll)AoZAU1>*+8CnPJr6*cisIBPJyDUgj?4i^7AI3mogOP(e#MXvX*ygT+1PG6U3beUDGcVmwrF~pTS*v_i7`{v1K@_SSCR30x`kGUPQvQ$atRe>P|-b84lCt9jDviX=}Xtgi=7HQUXDht;64dz>bM0w@}!8Sk)bhX>4Tkrogt%c(D;_t)e65c^>eF@A;s6};rIwmeb6QXb%7L?duoPgKc`S1$ZAAwEPAaIAEuF#<gBp-5_pFCyS0}Xb2NA_|CPr)jt1`6^Z6s2HE9hWpDwMcE004wf!z4<L9>LRtkMRep{g_x?^5w76D1<wIR(L{U(>0b`|=DJmxPZxsc18J1-G3%%V@l0A<tVAk^r}q!7*v%FKkAJLg0mw|)ok{v-#GjnR-PH<GiUx?b;`di#Oa51*E$(lTwx}y<i})n%;ab-kz}in;$g`okqL(H}TRfj4507H@UxmraGA5dBntB%5W%bJX<iUF97-du|G`17iPdtkh+Ro8dQ$gAvh32gs1S%s=en>!z6*Sm!T3HU|#qtR4iHb$_3GAEUmg|2cy8NP@izikE?4{xDL|cJLUvJ(LOWqV~`|Y!oFqSIvnlx*LE^H0lX=2a{CWAw3!-#8lyuqZLSLL^hu~o&R3zt&|FKwIM6dkW!FiQKPtp!IcS?+{>Z9ieG|F(m~KL&Iad9uFF^^<y@1rt4vS-jj_Dxm}*6w`HJNaMqQ_%5u0V6_YY9bF9UtYG{GzHFrq5P@s{-+#XXWTLf<uJS-={-^6Ee|f5xKSg&^DPW|Jg~r`f8**N0g^Jy<-+ptUpzBH!LPAe5gj|<o=bQ?{x@m+*R0xnJ>Iw(cj-tz`V=sAU8cz+mxvN%~3K`P^_vBk#IFd$AfggebPYr>8K*w)DZ!BL7i^4QCI=^ioh2xWZ-}Lqsk-*wPk%x+WOkiobI~62ZXihs9#~FA|mi>PAUDr1HX>36x%tlG*GD~xU<;Z%_44`Pn`#j2N%?Rv{#FOW4QzdMSA>Rp9$D-0ItB6{Vo8nv3EiTbu$=1&|XJF1ike}MJa8V{O1rK~bUbOjJp@qv4GsCyw$Q-qbGDkLXK79MSw_&i7;y6@!>~x8<s!4t0TVqu1)VG+*=NEKfx)|u-3Fz3sxqw{LF@v;mM%Q>qQ<R{8gQJ^bjT=$j?4NNe00Dunjnf#FbCfj+t{^}@Ag1IX5SUV<Pq#k;K>!d}<w_N6$s1DPRf7ZBTLA)kGJd8Hpo|~YDp;-(BH>w?WI~ZAP{qKC;+b4HtzH3B@>FdpeK_hnd0X|y8ew%7Sjdwxyh$g8lkE*=B_6hvfzA{$W)d#j)cBzPT>a)LvyUg51+vN;%cY@YxXp7eUo>rswxI8q5Xjm@lR2`59Z@6FRbU83$56W0_N|~eSBadAJg|C86tESBEx(@Tv}9~ntQ&RZwWjs51@AL@&{ylEa!b76vhK`ygjMRC8hH95fL?*=q=<SmG+21>Q7I`22qzXEa3hE(Yu5pD%si7WF(VbbfPkxsqxDyhx_{9m*VtOHE#c|pa;NnEpH2@*LlYYhp`_Qx`};pUOzf}ncd_7(2so-%Bp$anPH8W-YCjL$slo$Bf%5i1MdDMPBoiX~f#!5WYa7ydg9t(YTNgt*!p_eD>5l-lT_X_a=L-jiP*^rBH{`pCf|JW|gqv#cfo^aeV!Qzak=lHOGsNJ~Lfy@Q$~3PJ5ybUhzVR+t6$nWaa^ZUoLGnDZ<eg?^G5rWWW8#Eux4BC=aDC$`ltGmN%!oK{RbZ@mIX3Z4D5`h;=|4rbYi;a|iLxi9vBmh5TZT_5$jCfy%HfAlDYw+>C1m#piaa9uQ^qX9fUg2H{@}a8{n-_v4-pW6G2<s6R(~)=>TtPN_vQpjKS;GHGNw=%NEB^|HDEQ%qAWVUE8+}k5@!K5QY5`5v~ir$|Bq+t|8hvTGpjJ@dFuF50d&@2D{S<g8m%hz*bTJa=iIRO;o1t|?)O?<c4?7jQFaBOd1JcXYpIbIhtidF>Gajf_ED}Zf&ka6Cu~*EI53+}B2?_`W<W}5(!oE7WsvfX3P3*mo=OWo&S)&-*BupQ!3rF}U?;aitcfvLgXn!}FBT!9#vz{uyxt7N)emGCpPhWj?qrIGZwu#c7>dm^XNw|v;<Lc0be6X;*-#rSwk@g6B&=(4{|HK4`foqUDByrZm_+i9RsM7X$!9~Dw?<`s_Xm4jXj>v^kX(&jq1Yi~9`z3ymglJJ^=&tn{+WV{wKn`-9m{IwMevzWM(BiAn1CjF+%l#CiY_Zb-~)Qr_3LNq53DbD0<!MaEx_;F+tEJ5xdr?vs4H34?sg1*lmOh-Byu|cpv7lkc4(94ykck*l!ti4MP5+OcB*O1>j`$e7zSVSlBA*RL_J|cjB-bcrgfMzLv092KsqK#GA78!!L8-DJfDEldTNY&T@8`Pk`#*=g~2=sys^#i&xaam5qo-^_kue0)B4Lyh#zInVMp*hqf9d}<=59BZrsPghkY6HAKW^fof=p;fUgi~^sQsRY6p{l%H<;`j&)!#`A`_MejheX2#`L2`#ms7wQxb58`!kD$>cgKc5%Mt;ul~bkMs4b?TAW(fle`Aa-J+dT2YLtUvsJ6qOPQ=G73msn_@8vz@<Lv;$2h#S>o-+*m@v19OD2%33jHRo07eDA4ZB?2|YJT5~}56lwBTD=A?^VWHm+8cgh3JqYhpF3<<h@N&Vo>N?5-WRdk_K`?<-oh5uPHJE^t_6Zn)FMIcBQ70VBy*pCuh-WJi}*8@V;%Pw$7`x#TIyqLyCLqO%^@TE0jcYLG79Zlxq#|<WFM(I+0gRfz84IHkKgJnzp;Wwp>iu``CvNNcgIMoo3k!1NWa~jWJCsvqf<g`_Fu`|mQ`;i4JEcg!ZQ@}kS8EqU@&x81gaNcrjO9S?S-__j90n5Z4*_T3iqDFE-x3GM?aUDJtw7U!*Gz>(j5Kcd=H6I+9+-TW`EY1)*8wbD)sF#mm5DR?cF?5^*#c%eNth=aQ(*J;Wcxp9n1*;Gt-GxSJ9{#r~pVN_uz*W_s8oBunxeRw$%>TRa;gNtAHKTYV@QFN>6WV_kMA6L2x3EwlGSUKRGcDgNU%e47PGcs^=b(s#he?RU2H3y#5t6k`B9YRsA`BS#ST<vGrPoqk`V~z<f5r3EBB}yq(^)g^nl+^Az*kQZRg^h<%2R0u1OP^O_IRzEq^`2S=Q~K*{^7yB^s5Jw`yW)8GG?;8vvtgUo}03U_2Yv~zp|FwTV<^)i?K@R7=oaFkl=wFSeeM=yEi0~8`?z`@CTaW_K@YzbQXuWdM|9%F2(~duK41Lgh7wZKgRDlBHaF46zNucnBXk<_tw;ogmZ_27Rd*4DoK#+fVnGa7tRM8ukry=@nIS{1b}dz#eQ6f;H2^jzL)jZH22g^NX~z3;Idk>^3})K?8u|vjMb@T6O3n_P>HlqS0_2OtTJ-T)=@zbQ3YQJb{ndWW1`y>)h~{$wjGD;zl#w9VQbc85Q1{*vnM5&P6yN&=tra2UxQ1o8`Lr0{Zc<hJx7>`NnTn?1s?8_E)cg9HJJICsiSV+x#j5W-D4vuy6=+PBJc#WV!7nU63JUfGeIQ^ceApDIJ^IH%$0k6B`@ISpkRJ#Iu^lKvZs`vnM+wv5Lu!rL8iM)+A+rFfJQBA`c6CO9y~Ty4sJ(J>Of=L?WcKL0C~!o8a{<x)H3xXj|i(Ok_|f{Ogu66iZ#i!7u0%g$zT}<Ny}5m93ZT@jY<1R-w*g$>Vk-N6pb*rGQab1@`H~AIaUF=0hvxT#LGz2qyN&@w(l&PdBR9V<{Jb;d`sS?J$0$T_wAf%r4EPxY|&tVeNNYgE~5>)*A@L=3R%TmU~l@&Xa2T^>0yciVW`xN5|^}86>X%c^=<UJLP`o<(lrA7x^E8W4tGo+hcS{R(N4Z^fNS^b!&$FNes<yp#_J#jPkE{XCu=3M9mW;2b7z$?gNd6x13WfSoS4OspHqZX3)x0kqQtnu2U)vV>*r<}Zgl%IX6_>5uRKy*=!1G+){mKXZln?|x!auFGA*cPYH#jH%<)prn<70@MwkgO6_=fkY09Q0A#Brfa%o(f53+GVA8{7!`oo!YXW+<w@Cv+(N+7q3fS7gmO~dMko9(v<n`V?+o_w)hdvH{~st_aa<3arrP>s8{TO&QDSTnxhncLURFJAvN1eOKyw1Q8~bCd)b+Rku3Kr4KoS<HJ_W&WItot%+bY0SzM=f#yVvy}sezBGu^l4Rmr6AjXyVhULff;L3V94Nu{lXOvR2G`ZpqNG)V%QRpWUZVkLn2u*a^_12~yv~;06(C)a7UW)9itxG4t@Py;TkDGNng;W`dRxPE{PfE@NVsYc{Z8|;czSRZ!jQ~CRp<dp^w3M^k0j7Qb;f*eWv-z?vAg}&(TdDh!UYYgrTtrOd@gf#x1Z6{<j<K^WO%_ySdYK>LrhdZ&zleH_$m>;0Wm=fx^J`ljKvj9$_I!L9yj#1A{DyxQ4@-#jpV-Y_2&WgaHU>Q^P49=z^GxSv+zcQ9?V(}(V@6`B5Dp6^;C4_9-u%i!fmGKpS~f_fjoN2-4{H{K~m??nX*G|oqNOV(k5sdLv2V7kS;?LLSJ-+0Z{&ush(PHhULVsu?OXVq(wJuGNXuc4wzR)%PXHXqrMZpUj(OjQ0p1rLOEE9k3w3m)8`{@C^E2``Tow@FHOVk0@wxC0K=fJCxgQWsYl6}6=9`+aesY*p!olD+02TwEKol{Qbzq;6ytozgC5im(TM9&_?~R^p6M80n{sKo3rR}$U4phG`o92upti`tB@Ya&J~*QG@qkRy<MDY40Dm>mr50cBV8*$XY-)^TYl#`a+@0Dy0*=*qq*UBu^z!eww-@lnvmMN$4m-njRAfvl%LqP*2Scm-&JR>?4y_}@ViF)Oj6s7z(b|J=WdtQ(jRjxAd~=b#Hv4RX@BZeeis_X**G4LmIeyb_Gtz-WbM`c|V^*VZ@;$`o=>(7l(KvW={}Ylt&;f9Goj{622Sb{KPbJl-bF1A4R0nPr<IBdEUOg67H(-~w<_TMYN;FrL^yw+(fQbnhVj!ECie32+do>Nv5Zy)?>w_dGzt~u~BDF^N92NaiUFEM_vBj%=j}AFwj@bw+xHOI!o^9m@LmeY=(M1ZF$_8o44t2~Ke=cm-`%Fp>cCMZ|@7^2up@b^WYtX^uq{7Ef%8uXA!HT>ZVJU)seD%n~Ho}*_j{%)^XJoaL4@%>LeLBSSoE?D!T1j?qI4#1f+zAvu>rSHq#m9NWNkaI+n%HGMf<M&wP-!s>7s>Aye)=vhE{7b6?r<={Lu{72m5-UO0%}krCHGh6=?v}MhZ^iIVAYZTnvr4$-+L?bY`XXR2^8kgMjNrZ3-)GUH`mgqJ%D}GYeYz~`pSR{l;AkDm1>qymUNSx$5GPFdnLb|L3XP{eXCv3y7pJ>nDR3%P#~b|h_m_B4})!6F@asHPCB1M(acfrg>iZMhJAM1iDj;sZ#nK$T#H3&RC{4Z8noQ?aZ(>Chf59f{tVligmd0nZKAo)_)U~y-7rAS%0cEN1&$%qEg9*0=)l}pP`z2X^nZ&U$U{f~=~&CPy0<gd^(^G=IKmB;YR)kap+I_wunE4X6ly(SXhF9Iczf59Q*^fvo&+|&_Ae>j7b~B>+LMO}clF@;k9)0UA@8AJGV7Gvm`5bD_3obYs|r}Qat!wg+`bC~0QY5pTQ!LTi^Q5}d9vPi79n8~YoWBV2bt$2_sM9uQ=xK1AeLNd-}_#u0%DhG1XFZ4En1Rq#~EPdX-f>FX8F=teV~c4K~`kU^gXb`G$(n}>CiPOLUhdCDd4irrxQX(rPm9DO6majp4pu)5oBHC>f=w*RZ0S%K;06o$f$Z@wD{i=x;(X(qye5i$zcoq&z%3v&lrDuIWQwDFBOJ!j_|#~e9J|fn-aGW#mBDM`4R^+Fs{O=70PX8QGpmJTL^xjU(9#DrM{hsFwa2A{x+v7WtL<@Hcxsc$t~(mhx=D2e&r3jk9<^oZm}fc6RYAw;k^J3-s51g7&2&o{4-7QbO^cp#^0QR%`Up1;Hr~$qf-}7`kIPe>(@Z`m%v)kE6Gp;&d<F_j}KTG*b?%|JiT(B)sBd6QBJ*RmkH0)7zMoU+<Fj!n<btfk>%YEylx<IHOfvOt@PLROjSQp(dC@=X|>$|Xyl$?hL&$uJQ49=SRv01lY(^{?$7ao<#g&!Z_ntl{=Svtp5t`hlSg=0$DV+bB$ReH3OIYPfAJMoEg9cNGT>s%S4jp*83ku0^TIa=F_MJMLiQ1YO&vl?G8<My3US6Oph}$m<r+ZYSY+_clKyR7x9`zkB)iUQR=++ez#m7;IRXp5uX<6C<Wpn<WRiYiA^1w7w0*#1?ROtEP_@^8t36)`tDa{>F)X8(q~^sH41n+?f%YXeuM<KX^UsC_xytDU1C+r9I<p9+B{5>JaTQQNOiUpR_w>#dGK9u)tgNr&W9UW3g$wshQ9U@~jiH5IFXj`DvB=_uWtB27{;FF)pNgG<*uj5%7~rnrj`s$53J7TTaBRR7dua}UgYhdmn7z7vGFLKR@Brmf8e|QlF@T4V?UFmZ29PH_Z$NZsa)?>Tf5hvfKoVNT0!JWbIKJs|V@#Fap9@1t32z=M&}#!qa!;B2w+%jxyyeyfx_0Mj<L@QUf|K&U+QpDtg0&1Lw&idi?MJIR!2HAD2Los~o~2(@(KV!Y-JXz}8YL)uv@X<KwY;4Eh=uxgyQyv^Xf<F_c!GNkl3&P40-23uW<G4i+j#+E^|9!?%(nEHAmJ(L%_0BpPO;`5vI@NXK<ycfBTz6RJ%0Ovav}{({D|^ANPCj25(wy8)Z2F{v*G3mR>17x9%WX)vXf`5cqaZz5+(IX4ye1y<KThpHi<<FT}Bd<D8mbf1-QA$=dhDFbCw(ThSn3;qIi8>W0(?`w@v`Em$l>s8epI*W*AjK%1RwQDiQzH9MzFZ{1?U5V(>^rjkloU%bXZ_8{Hq2(IgQ#{*tDgn1HwKpq<Yb_5h~ZYA`ata7{=VI99MHIm<rlw}>;?98nyly;zEw9dT2-{$+S1`BLrk$>DdQ9?XbY*Gj@r_#}F~{mn3yLXDObA@3et%ldeOvVtPAkHEsuBTs<eh0JG)UKBd3RoJxrl0Dq-mpPMBR^i=z>}Bp=a^*<Hquae0gAvSOga8wvx|+KOP)T5r*WAy?RY3%mdkgE34M2R^t#E8xO@}2^=2OfDYR7z>?a0uAy(uM49*{Y4VE&P%e{J8Dxda<%onXZxOjTwu*mlISlpIjoKt3~2lo+?pi9x}cK2eXF6manFAgH1B=FVs!)+l$F?kS(??bcU7D7V_iQegZsed_DJbQoa}aEWCYE=-x%J${ony>o7UkgF2Hbk@T8D!||^!8$B?)^N8(A9aOn$+RpHb85-|JOdU?nulkm^SqR-SKZofy6F_<ek<z7*)W62bFZD8g`<HHpm4NKXW;H-x5zp$kEhInkZ1eTQkQKBJ%3x=*w?YjH{<E+a!WkBer|sm935C8Pf0l@w?E=Q1z-D8tW!6R`+x70C%eb}lb<G9#r@OkWXBMrBn{f5D+>}lMkL`vyx}D1q@1*&m*FFn>w6kPiwbys<2phFFp-&gf40zYHPq%*x=0m;FcNW;r;0Kma<X;s!|~2iTK9oIsn0gEL3&4`u152?dJD9;p)@rq6KQ(Z%qMkf(SCNT19Iu0u4RP|j$xM5hr8o_-x*V%0D~cskO14jC$JlR9s;z$DoWne3FuuvX^<~_d}u9#s1Xfj|Bedmq;K0*OMWWuPMTaffVyr|V4bWNC)GeSwYYc}QHG`01OL+v5bnAaa;M+9TMg&NL`_2GW7CcLJ9n%E&<z9K%<e!qp|Bhtc>5Vv<rxjhUJ&o(-J~(4kz!q&c@pi?#ge`n-vj-^50}X%mXMObK&)Kz>?z?R(ld^oHDGP?hIsRUvhKXsD!|3JHNdfjnYP$kmWmfXZbbKB#WBgtp(nN^h@*GQ3=l<J>Uh7i^RvGVrt$og*1)wlxyx9|>>r_?&-OXSC*bpjcW{QI#HNkhQyJm<1tg#h|1EoF9$tyPc*619F(JGPP^-@vMlCdpBpMDH^EKnE-r|izx>2qj^Q6n|s8!4EQ_&(#EP0@<2x6!6pv}g}4uSO+#R~n=4C2c+vkhjOsJWn3bMSNg;t%}C5m8Y%WSdY7$oP=QfP+Zh!R!+Mjv5^WFowiWCvegCiHJZxjNv~m-EGzFzoGP<vKZnrER7)GInmj*0u)Z_KfZ=TGFRMBycwhjFt%Wt<C*@`S&0jY6VuIKu@PPrB1NouSkE?;61sqIRZjshCHpE0$Pl<=5P-fqXe_Q^8>@z(QH2d0M`cx=JFdw>wtB%y7+nX8I{H*V;22!?hqt^n%pa<O6O|UYM&48Pp$^3JpCN&t|B>F~q;*BceV`fEn+^-8_q{C$FJ&ssmE_7bSYX6+r!|30bC2PGsP$L$uJgvM&qSukIFU!R+H|9>uORlWzGF)GT)1lGx0AXH#j<mX&U#R}aQOc7s!YurA%iG#1M-wh2a)XEHobZ}N13LZlCTE(W|+2%qUam<s=i^l0?lQ`){zMo>i$SF0}|EB72q!sM?>4eg(pyOm_1DIJEK&h7dddABRKKHRjJ+T%dQunT-p7Gx7ZR2VrQdGIm^K`-8hF-q%(*vi8{&zgS^Jmc~L;G{}ZK90H`8BgcKSM1e~W&2jn$IRjzKr^TxJf17t%1^?Q<)SYa^+qlIrG)smG=ljy{SKuiMomOD79dbvTXPOypr@&3VPd;rK*UkG*(MtB*ZcIzJXb68=%n}BloXAjA+sCqc(rU_e%NTi@`yn8YBP3?T8)5J`D|F}n*fL5I1Mi^m92n5ydGS@*8Lr-75bws(CLev{S@`ZoDfC6oPT&$2Uh-_k%F70&>-BBwIv|}wYCBRxA2@nYll}prco!4loDBDu_qIt-=3dQX%A{t7Pk!%b3iKV;!9#L*x@O4rGB@N%aktP+@Zv{?-60yOlZu-f%LfjFiSxIPagt*Z89h%le;7J;`SW9nV-vB@O4a&#0p?ySpw;!_ls8>R^9k7`Yv`*}*b$)JqX5Z!~sC1KWoueP4n0?967}3tSQY!$oB3s58&iEAJA+%CSk;DYnm7dZRKabuN0cfC<uyoIU;D{LCaPzsoR7E+W-iI7ZHm6g1$Jv0nY3G=z6?{anbwyXXMVsVCfj`2JPs#~G@OMGH%0H^j9_Qi49daJ+9j*t!&VLF1@aQ874NY+F<$c|%Fc;}M%#I>9Wj}6_i>X|jyxiRKO2f1g81Yo=sEyuk2GumZfq80H#^mo<fhZ4G`3Y>4n+Hmo9kB5d-WXgSy5XTz>t7^L$iw!GESF6nNmOyCYisl`%moH3iGKqD70!(NXG`cf<^i2=%H_#R^C|moR1g4THaR1Mn6p~6F1Vbw!?Em`4mVxT3tje)l4yHWa|>rb@mzg4o{6QF-9?%LLpfQQ>GBkcNsJ8#?9JgCt}JifDoC`E?W)9CGa_Mokxl8-eO1cIrGpyJL8P2JO&!VrHyuoXacgr0%rr|ta3_SAt}>434weu*gRS1d0(1?jS|f$?bXpa*4n+Rx$(a}yB>bS}jH=Rin)6(;2`vM=d(EZKb{jB@wRXrhaCm}X-dTbxHYtz8uT+>=-+kI^Z{g%Q)157jya0{W6u%iq3Vo)wxCBlc@qAH5EOJ>~tfsBd8*E)07ZVbQ=LfN^^ihVkcKcTO$`Tt<S3$WjH^O&B$)E%lAgPJNEr%WGht7l?ai;O+R#2c~qcN)>8WHG6^_grpjJi9zbw2sdwUxVpjqU;1&64La_coR~qNK%A-q-;dvQwRI6;t%inbg8hBK9+^0|ar<nfzxa@Kj2=TZOS0?^1~}Cuap3Eo|R^OYGsmvNcb)^L~S1`lY8Gjj-33vuD~52Jo|#ArdAO@WK0M3WWO>{60|~4}vWcYHr{q!5}LXdsXN!NZ}6us-Y`?J?tyEKp4e4DexXkc%r?@jBsEc-r5qMnXyb8z<3iimwyln20<=*rXX2;tdl$NCk1&uQaP!l#v3k81DhJ+*U-T=ijkvAczq=bLh+?pv4Tf*uxq?;&fCZ5%RBzVetceBC=lxadd3D~Z~R`5Ag2Tu9+)<%fgv+ogHaP*8ChvD*HP0?fcYIWizZ_IF<Up%G(s}`d*h9YQ0cJ5OpPh^xn0ayhLzS|E%Rg(;!RqM#@5Eeze(K1rm}d7iyQX*6@}iDIS}jJQ16Td6aS^uUvB|n3q?wuixSKyKs{T)vCh{?WM#2D7T9DlXKhY`=tX~b!Q;WUaW!M&s;xAn5(~+>Rop8!GNvt;a?OGTreU-&Gs8Y4rPPhM_?$?Q8kNm8HLzP+fy@PA6bYf(3mM8%p@domS|p^<YQ+AD!~WiUP}SX79*v6%dFl;9o&uKbFgwk4^W;BoMoWvE0_S>mjUlI3SgLE_e6&v>mYXp$hWK$GcdOV*vM_gxEDy+$b?*9+MQSNtE$VcF43cm3Evcwp4ws!-Q0frH81m_uIG0^LIo{m&GD3QQ0h)^1j2At*0`xIjry_AXe%9bO0^oTQ^(+UPtv4je7Hwyufs*N9I(OwCB>cgvH=*V)db}kC+TgU0N*x$Ix$UiER7K=4W9hq5q8d)sUA2=jAGclasthzx8X;&(_J_0WX&Fb)HX+l&tQ32v_)qZN*ad(`CKL>sztL#^eIR!M+qLLHrBIv)8gw9RLikEWQKw`3!{r=E+Mf10tBhJHUNjIIjAt?nmE$1a)zV?Qdk33GhOw*7Nj>z<{9n)X`O2c$TqQTH+DlXQ6-N-PmjooC=Jx1IpSj<8K&?!?TG$oS1O^AqCbuBhbi6POkf3B4DMZ;^aE>iUHa3CTz{xo|)OeS~?z1v6k?12NafjJ@ctj+rg(5Bj_75WJ=*>6Vny*tCr9<e(<mLrj#L!V%bcbIfJ|3FnX>5?GX%yNI;O={H4@i@0-XyGm4z?n_z(7>^5hpLK_8_*A3Bm}Qv4WL-Ufuqx5OSdK2y+@c1z7@-DV12gsl5rR>9EeuAe7!-MM;C8^3}2{V0D~bJn-V`xRif3Xq{{!Y0hGMF?dun$TeuZF@qFpA?_tTr?dOX#-pJlT3Hr<)6FB*`>?Dl4Z`#6L<K)*jce%UI%px}Su?2dX9snfSW$M}fr@;eKC5YiYO-<da296){n>CK!IxvA?(wCfP}lZl>Sb-j8wLrrKRj*x>%nhfS{x1k8SKrK<KzY=a~+A5$v3j_rk&r>yf64}{I<QuXr`(uC^UxmVkPGDc_ukPX7x?eOTXjG6kgnh*&haqJPVP>ux|v?u65~=z)kS30rum8@L7B;PGM;Z$H!jxIvy)6Hk8r${wC}T86>sX#6pZ$Tzn3^m88ZZD0fF06X-+X#B<Xg))m+u;>SIx$C`@{HBNRtO<Bc06mUrB({NC1w~Ofq*c*~mPS03(8Q_``MBO{W911<?-{V_lOdLz9$1wVkN|d|NFYO6Rn`8hGm1Dblt+FgJ)mh78Q%IWkVu6U@RHz~Ya=Kyv#)e!EfKqZ-1##R(<C~SZ1J?l#+pagXn+oMV=$N>miHoX}33AUh?cBNSbwoY_lCbj3Gw`xL>Ik6=#6>EZj#f3PdPduGq*!kR_ya7m^;IR#?F{!&kGnbANofiN@&O7|Ob|QZk~#<I6Nk&PyBoIs|3e7Ume55<{MZe+R6}%e$;;cj(y7eIum+%$S8ge#Ov%ZnHQGxc#u%f=cp>)y_W<btlzpV~@k}Tn-2X{cD%-DQ4uo#rbeqoI`p-Anz={{vy3hdPN*kd>r4zQw8X+;Og=WE_`c@^6SaBh$t#^}_tCc%^2+`I?Z>$0Yj3?L>_VT10?xoh+C)k1q>RW6R6r9RCt-F-BF&Zx@GHSVNuWfF-+~#&pdh3)|+N(g6$=O_$R&Muh8;%CZQ{ZDvbqflUH4q@3K1)C+z+0JQcpaVV0-^*vjw}oRH>=gWFS(4~b)D0$>pBg+w_$bJq?8FmrBY!`D*li!dB9=6<F!)ScJ`Ds&ekxO*76_|$*6qZrmxX*u~r+fTDkWmCY_KDhCwgzN}nhW5&Q>@Rw>>ka)5(tDyA|rG&Cxp=mEX=N?QE*5RvBB+VX%n87iByORmbzCAD0esfcr+x}6-oO!;=4T55Z1NK&`Ss<0}Xl$*!8y^6w$%V;ko+5k(p=y8qB-^OzQx`Rp&kn=@SMy=0CB#tQ5@fi3dATiKnKH9S6^W<?daV9xEyhN|1mub_UvU>HCo9IR>>Z0b!o@m!Tm1@bvSt?J~w+s{Mgp^vXM{wG>U}WYKhc+7=5`8?=);jBKeIQTAqxmWcv>-$&&!6t@+}$V{CBPE5uzal&$d$A9JY}py5tNZP`g8}#=+jkFCmo-RrfxP`&mvMlsNHx$Q|aTsm@!ny>VhcLKji;Xmeq<i4|`ieE)8ZeVoa9pu<IsE0fZ$ZBPEQ5fZC?Hbiy?avgiGE{j4qP?6zJNw4Ke|*4nyf<$3vQNvHkMNoR+D?en9PQoGIX3-$D-)$hivt=l@iyz=IzQ+E^BF1On*wmDU^D_fJ>_draLlh)~%u7`Af3cm$POT7~}xJDOrtWJpa<z?#nAc<!VunvnJD$jcsc7Z95rwAcd5=%-nE#>4tg+I+k$fNm-;a6H+{Qv(S&J_*cyh^8<42}A2U|CiR=cEBD&qMCM$1nz=cEJ$Sg~1xFfLX+#VMvi(z+6gu)_JMC-PF$M-t4#Kt+jG<yBwYH(p#ZVmY2_o!9dPiCzRK{N*h3>f+L+NGVsX&gyet6ff;7HkY#f+lEYmN^Y+(fV2zOpWXvKSKg{^zK=xSWF(<^-xgPt687#4k1jC7++82x*_>sXfR-pp>44iRB0wc*D!-f@K7wlCg9seg?1UNjU6V6T>BPqUM517Ma^1a8J>;t1h5y9`sEQiTXA#aJ9%k!tCuw~UTXRA(IP)<-fPDUHlW+P@|$qBUjkRLMv-~}UQ{6irU-`^nMh!$i(2{uyp2bRdJ<oY&C02Bd}FaQ)9C=!aK0ckK2MR6L(d!Mpuo>Z~DH9Ncbn61W00ee%(*BIdRtD<gpIk$JLV#qkRJkVXC;S`?k!`QnxxqYcI1@$Ujn{7ZA(2xy}h!Slr(l7*(-QAS~6HfhdS_Qx~&(Tk)=Af!X^KLPU6;8ach)j3qM!#4;WWqv%lj9SPieim){y7RkitE0xOrgmD<1Zzu{2)pt{4I{68gdm{&dro?XW0}u1Z%IUVDLy>5nW<2!mw9S;u7ifMOJDj44w9Crs!?7(;O+FbSU9^+VKCj;_(wrSQjRH#XtbjXinRffJw6UW9-Ce%YUUgUR*@bZENI?{y{CHJ5wjLk9bsx^hha&C7gV`g$vv$87VQ~*d2IFE*u{nSu#c82^%etQ53nG4D_GzU~{H*e`2W;UbD`N@<N80?|{IuL<6)R&*`+_Wr^qzOX*0h+xGKR&82(wFKDQphi5zuDdV2&qkK<#(D#H_!vrJ4M`9|Z%7;412~e#bH(zN=*wD(oz>rBfjMuI=eUW!O_o64Zt#E4!0^BSpv6MwbP}lrpG521y#g#sd_`BV7X^|sN96~378*v){?l!=H(OuEY@H~UobqOU7wB<eS^#6F$?l8%cEz7vp{6n~f8`WS}k-hh1!x8OheBvddBC6n(QUl!i)bdZ@haC##aN6cp_%@Ls@iNoDn3}hZ^OUvU`hKzF^LLSu3G@HrTcmtUfQ%0~?H!EPT64y){0#6bJyPp>g9oMzs4tFBTsqGWNCRAx!2HGNF2a&BcEtgr@C3q_mc1Is`gflHwPph!5&y^!0>>1ooI^NG)rMO7gU2L8X*+~H#t_p{Tc=zb47D07np*k*%GW?TJ<rNwwa87^fS1=X7+dX1P3W6^GK4Bo8Ex5H8i{?5U|z=F#KM0;S6!7{4BJB{-$95en>=CsP~f4j=IZ}#>~bcqG1Leo7bx{AsZf0qo~6aW{wM7TEDAek7*f_Ucd5YMq_?PB6Blc6Isbf@IOkDw7{9X@;4>CW5veME0MuRf;wM+}-Q658>hH=DRm`83@|~jsgT*AY#vTL)v-LxUOLOg{w>;gP^Hrbym0rDPc2Bh)_i-?(-WMVCk*v_bvrJ_nn%S?Cma~bd_$e!nEK|S<D9bW7ODcnsN^}*)L>ex`hF+zoqJNNCuyylUX2XuEe2wL=<|0Uw%2lG@dP9QYeGb7}1VCqs8%y4u92RQaskdS(&WcJL@lrSVFEsWhZ;VZkd}m-RGA82bnU3x%B2DzWk4T^$t>3$bQSQ8^r86+8b&K^+hcREF2te2<rXQ^^wEyp9zRM0*-W#xhOuuQy2}4GHeP5M14Qt)k0|B;BA2N<jjR;JGEh|9xaHBXD<^xQL9M-oYLzRgjAT`CpQ;mWEVgw&}ZmGndjQZt54I;*ch24~|p8kx@e-)R>Rta^4;Ngn)=mw219@?_Et?GWktny_+*ADSybOHDR=G!!l#k9$I-C5C}D$wvqi?DU63SQPTpJV#((<&rHoCLKuOz7t<kRygZGl1CdRzfbH^=#}hWp%JOk0-aQxIkmcge8$FO=YD*`p6Ne;A7ew+R~&|*6dc8s-$!VO^&Qt_rKa~S)+dJ>iIl3*cu~iA*x~?1GtBe_<qrs$Zo7*6>eA21-adP7HJEqh&Vk)`0a)R{v%^Agz_9S8a4l@lGfHrVt47VPPn~c{RnC7bVRiE7`)PX)iq?mgiHAqWUsgYUs?o>x7_Kvpv@W6B85yjLtxqu{WB5>#hhYrq`h)ildJFyrsUKCZGsCm`E2=y8>=sFtnn0wD1>!d-ED6}jHFnl)Rm!+n3Cl9RUJ={p(Cj6wbJRp7g1LGT(!Mf)5QHLN_0@&tBJ+8M}Lr8$AZpkVvv!UsY9xvEGU*q83mto$dwn8mqjP~adbhx{y2GZuGblzyFBY1HP6tZ&7D%>>^NR6BXtcjGSK|0&{_V;!!*pYX^Kn!$%3AWPz&oK@y1!p;@6<W9m?ZzrhbG!oB$<HtsGn<ZC-y$SEgB{CK%wygF3PF__-{WP{_>HQPk`wH}a)Ay!ox(F?5g=wE^wy)Iyb_UL6357q9Qg$K4|ndQ;8w3cyZwQ18PmZTlbk*wo*lL)%=B+pF48giTeqq=(1mDhAzbZSL;BxvOGA@3#x-vhe+`fkHCvT*CrJhTVu#pv^1Yar2qrxJ#ybo5#KB`72cuV2(3~Z{kWoj{m#b-onTDg?QT$<ob6M*2A8RI5r+`wDFzseZz$R_YS)??_5zTYh}dwng3}u>}CJV=fZ>uE{j?;hr%4pj7uiahCL#CAakrBlx#b|#1CycEi{hX$;@|lS)H^aJ&TXbh(Bue|CQn3?^%G%jAe{kMu2KXdU`zcxqna}a%IZ?m+jEUP52;hKE3=X%}s9(bv;RC)?E6n8@}X-aX)monwfA-GA<BW0~hr2N1IIHMXPe)t3_RG+!1drqE!Q)GwBx|uxAe3kq}4ZzL<@&*|3CG4|_3z{t+ZLX0LII+5T+C0Afh{W0O6)QX<&!)q|yUnpP96@Fo0!ScK?)rp6LVOp156vB0iA;%I|B&V>Q;H7og1r*%<`pCF<Bc`{5`>($4mZaQWrwV$`wA`()>tk%x7j#6@|1u)=83PM#CaiFVyhfr%@r?n0ku<)TRJ{CfkXDa07MfEN*O?*nQwC!29wx&Qa?mz|4;3I?i!=^-JJEn&)|9E8ElWS9L=jkl1?S1`rtlTjFgbIEngXDG)lDgI^U&=r~mG8sL6X8xa#7(K1;PeAKIYfd9e?d2}v6giGtR-E+9cjCmfk-8ZbL)7+jWb8rJV>cJ-eu)P7rS~i_U`oZ&eac#Y;BcpR1dl#2^}P21wC;$JNjZ3k%|20f-g>hU8CM??fYI(#DK%A*|xy?mJ_a?6GJFONgw<cSSpN^1hOjw+B^=JW$};1#VyWz^(O&4;rvDgcBvB^o10<DVqGiJW26RYj+?M2Q!rD2>&qQ@=Yp`0{%}Tta?m)G1srxlRyCQ*zg#(#<JC{~kO?J`1ou@$)4yO6(s0(1Z4!<&_oQZXM3-t|$90lHy@{Nmi;h|;y$2J5b)~oMNP<r5(vI>v4p;)^!z~RHgXo+V(Z^x3X|nhk^-mgsDBMdb%(#vu5x<e;>I7R$HbWp0{TnjZ)Lcnn^<x0T9DO2ju^J`~K0TjPhbRR&^TwmU4EFCjntW!VA(MK%8!HxWAJ2EK!a==eg{SbFzt=pgRAeY5isL*sAuN@ogvtD8LU;2}%nwhwk!g*8Y={=Chr$rhL*EG&z({3nr#}<2lVKngkR@2{p=e6wSD_bMN36oj)@QDPQanMZ5%Z}R?hiC+H=In5b=r{`CNKxa=FqhjfN@NET{ayFtRdBv?1EU|Sqbgo;wB;I9TZUw+o)yj(21m;ga`}MD6ROW=?0bd&R6`b9eZ2E%!o~txQ7}rU}S@oi$TQ;E3mHgG?U03qR}HyNCA|gDz9fBT(lC&0@u;WrENTxPvF%TBZX-8O<t0a4i5UJmh~@;sZb@iVSkZ3>?y}lkSpnVjQFsuSq$MhB$Wo3VgWR|_h%Odpb_!g=`5#~&<EH_Ypf6;sE9bHAN_gI2@hKKJ4nAQ2B+%SOZ>&><BM@(?<ze3QQJ;7Wo$mtRK}-cX?i900FyzX7dnDr*PF#=`r6>P!@(P92-%$CW?4ogdWrHm710Vegz>A#K~NlJ5c5z7&D(t_s^&;DRtxox6Cnt9Ee&@@SN$l3zg<A@Hkj?TLhP0>^y$H7BQ3w8k0lCoJt)Z5bt2-E4?S?TJrt+XV<ImijBVf^*S3)d6|O%zFAmCeUFVUSB1+)YKT7|>jwxU$MxWjjFYBOWa>=q3O!pk!<JR(YY_;<BloSBpzVa)!31Dbr-SOKQXEi&HI~93$7e$!rNzt!U-1eT0Yf?0EbYxtil=X{F2{|CyHG;UxU-e2&vf?p4%-+;<XjpOP0TxlSqa6Kk6*kxQD(}~OF>og0;cQ_4(&-bV=4Ts6+N*6(eTnZ||55(C-#Lf{ZsSL>Mp0`&ZXu&Sz&3peL3?hZQj4Xh9$QHCy>tmc6<#?=9x;%Bb70tHKj$mLn-LyCx=E|XJ_U;3HmtL%RzO;(>Ny*OHAz!7lzFrjh+@%3q;i0nDVG8gjXW(2sJ<vb7-JA(31Ux5fhkpq@djw8;18bY^I{VT-H{RXGyn=Ioz<oZb&E8@71(9m-pXb(g$KpxR4o>ULq#c0`T-~U;nt<9s<#jFGZK|NY_8j)dIH7du{e#>Wq7LqH3fLKw_WIh{v@^1ZVQBGvo=*xn03Y(tvBpdtPCY6n7Q@6rO|jTz#3F{qi42mSSPzK))0*>_I!ngE|57&_1ER>p2rR?Y#@S%27yfQc{yw@db!_J=OHp;2o<h_Z{NJdBp3};dSxps+wx>>?*2t<sr4PCodaBi<tS~>lqLyEQv}lKrKb#~j}!<8I^?9iogk3*EIGS65u|oeD46kO==pat$Czs|r78|Q?F-xORA1pFmWzX$HbLSGK$gHpJZWqd0fCXc-5q+uP}@uf#Ohw>qHvYg{WUIhu{{QnNH4c)#zaVIw9=YSdJ<x;(?u%&+|j!LII{zcdl}WJ9|&>W`@Y^a$#P8<qE4q5-YYcls>+L6aPb$d=fxvt<Qkv;LmCSoj??;@UBe&)I`E2)rg>%cnDuP`(P0*Gsih>Q*uhrCXT-vqzbh6oES_69QoHn}%mO4*NU$*T^rd>AFR<Xe{9JBuLh4I99~rbIbt`(gtq89B97%>zSPF#j=0dG-#y}qN%Z{1ilwSzW>)4yrgV+<Ijo*|<ULRMw{=J@!37h|4rkplJ)?|wz<q{tnn@<7x*2C5i2=!Em#0TUkfvLHdA+`uJ3HLI}FVKH4wi%QkSe!?iukMeCQwwl@98CQK`{Mv2AUz+)5GaE`TdI3)0#<S8mepr=&g5RIE=Ms|n-FGAiC5Veoi5EwvTtz}&s1NamG|RW%J)YQ`xiSw!^J0#6|1hx8-}oRQJ<cljZ`!h9khE<Xxgv{(`$~RUCQW{z#WErro9Vm1j%2;l67{<P$-hQhzzeCVS3&g+{c?~uZw-p(k-cBEx8Bo6NLwe!s^fd0)aki@MO%Z^0EhF&>WrlrKkN+qZGtHk79KZm-lHWzNjFvovvQ`l%eABdW_9*p-T;<jpR}RO1R55cv9(ALPdCAbhdnWO-(`n-Ku#c*MWl|=NH6|m<-#Y@E)rk<8ipsO#^jm#@HQF_2ejrx}>M`q5FN)?l6AlH;F05!eu$|1=yFZZ9tJ$@Q`h%#SveR(9vQ?1|`&@8^ub{T8-`mh#6clb$2+u;NH!N`ib>K+vozj!*FJi^OORP5gdDlcYMiN3RKu1D0U`7rzEt{WU`Rd6!q(I8A3)VYIG2*1GJL(OqLG7e=!_@?iH*4A!#1K72%2jH%#O#b<9Y$(Uv9Z{2%u=+L*8otU92ulz{%?m;n|auUW!woySnt8%sO}J5bH{&SWEw37nF+{aBt_5G#Z@r;20W_y(mTDt7a@q8bBy<fsajO_8e#J&IGj2Bz~VP6+^I5}8vENn}5=6~o;_``GPvNho9;ElBnZUri*1elJf%M^=01v$rtM=!m}<(;;xG;*7WJE+%-i7r@`L3!C&Q_I|ksu|vIA_tVDj?SwKAc~e1t4x>h!K=Y{=c-+@{CQhcZ<dcbJ9Dukg#$QQI?T^TYc3t=FmKfJ8wJ8`;lhtTI%BQj{*Q-0$9$KZwVRnEEjiziD*5$ceh$$JnXaHI@b8Gcz(puUnla$*qcczLH>+c)O`85|j3E9E1>n-My!bJspTF=#-Gyxy)5>h)zb$jyZy73}2wE}ZyZ8O&j7E{JC&=4oo^=6=lDFF9jOHpD(&JKr4Z`h)GEzE4GWPS?8BCV+@Ma#G(Faw2TBZ2}f4cA0K<Y4@S=XTZwFVO=)DNrzcrN`wK!oX@06qYUj<&o0fg@e_dKXc!ERFQRyQ{9W&(!)uraWVqzS@20O_DqvVttg^tjrU*Z@0sw=0wvGmQ)0|EqZe9V%{30acl@wv&)PZKa*s4MCo7*Y;YFU3jJuS!X8D2GNkK6BL*S&Dza{5H3JT;)d3onJ!a6hMQRm$4Oun8&!}WSZkAiP(>(JnDSmcZQ62Ga51KA)LgCq_8SRB*sK0aCp4#%^fzT9l<l}7iNY8R;W&diQ5lPTJOKr6l=e^P^yOxc{6?l?Gv0#YzeXs;NNOy?+9!(9w5f$&D2>bgIikTqD((1IbxA-O=~Gzly8u~I2lj^@u?Ygdy!C#`{gWIx8Vsc!S8R9fho+oRNh-HSpL0i!s7639x@Fu*Xxn*e`p<b7;sKaMm{!xtf#ppme{(0!bI?nHJvwCpB#lEb7eOQ=r27<_{ZtHjAms3@xy&E@p)m}sP?XsW1k#b9TFh`yE_r8RKtzaD_UeWG55%^aKjD$I$69cU2gP!(?=@c5ZianKs@08mgxb_%|Pez*-%-yM}^b4B$5lKAsBrW+bq@`-4<uFN4uUDK9Dk(G4AiWktKn4QK1;OMYfD<}-XFHA?DOS=AP{_-syV}1^ew_*D9g$R1yo505@+nOej7U_}WHBY%`a%T&N4X%1^w0}kcn(3UHP-XRGaJ1%$GWb-7LTg_gX8?RB2+meY3uY6gXcka`f2Ti*@OblLK~T%%#G2ISCOb&WhiL%kp!<Jxr+WcGDX{qX)8CAMyP`fACcqhE`2%Du4P(l2p+K_fe6tUp-|KKw!M^h$577S7bTGgqiG|s?YvSM+%#w%&%x+!lm8f<xh&hz*?LuvG3qP#9lt4iELj1J)O42C6cXdT07S^dDnw;G}IF32_o>UYYHPOf2hF1B6<O&!Ehj!xp$wE#aIZLW=#qJ$Y?%0b!jULZ&RgF8z@=gNjr0-ZPW1e*TG2WW?#}N5avlN3EBvQjQfnP`d(;a0*f%`;-Hwgx4370w@KLrP{%W~ZYMq?5*@R0xcl4|2;XF$QI03y-EbB;!gD$1dd@S`*IqOO5;B(ASWl;qjVe2eQ8gPAuisuUjAcjNpIG{UxN?-FkeU~B!6?UorO)*LGV%V}gR1mwU^{BkV?M)sJBiQcI&Z0geQey=k_y^;^PVZNI)PEyxQCIwfs0~WlPtVF&Uyd~t6Np0F(P)DQZ&QZ-FV@qVgXBF4OJy{G%cWSZd#&TBAg#>cB$m1#lDie;P2;sA`b4Z}j_#}EFoRCgeTbHorPrzP7>4|IC&L65Lu+6~Q{Ya>7Mi~%Y!)vgI2NL}_5$AYM#mq5es1+OYMp1sLff^#WwRZ%POM$JXctsEUZb=2>_1_5z&k>k_J{E)0QE5N8(NqoB)k_`(&OA_ne-%VpOonb`u43sim*|}0N$~c9Jg;ac)TT){!C93+A=b+q;K_oY_^ojWvu8+xov_G|xF8+W(*(dUz*%RG|6*(-F7!Upd+q3vrTAY3^^CYzc%iJ_XW;g;m{KC5pgIEz;m>A<FWxfw29v$ES!?N;V{ypv9+OqTB83YMXMbzhzZnFK9b}<$4qtr#`!$R476JlsWL&wDA%X_4gI}d%QcMlq(N-m3w9$1<#+87Wfn~ZOZoj23?MRWdK7Q=@a-+~jkfFMLB4>9swU!w-!U!wv8tNL}P>!`4*L^NYD}dxtdL~wKn~dDnI^lXkgu_%eoCwF~;?FcNy4CK>Z%@#Z;ke#FA+~5Wq|ixQ(p??zX}+|EUI1)^Wp&?vC-IIahsw&f-Xu8z{!)7jRd#&OV0Ve|vL#@d&NDoUyjzt0_`D`hA1J{Fg^UkQED5w>kqTZ>@<sqE1|koLXWpfbf%7Rf76MIoem$`guVZuFuO2<jo-ZucH#3J~(vXOcS*J8(5*qixpv{9HIgh%V1Uxqowh0O&Q*>%otmEmsNEWZo2h;93wy2o;5P{$yDt84Wm6ob*n6N@4CB(!Z)nrj7WIJ*d=?ANvymMQXFMowqopmetVdgqe`f2)syZ=%5NpFq1DNKlVX@)DF5a#<qe*n~HC_Soo@oO<REsAQtZO#3kwrYTQMjE#R@6is#qVcLB#DXF%Kg^dCc9b~nq;antTzQyEIP$<6wgpB$blZ2!pEdD5C4$4<-wqNngzk=Q{;Bof&%16sYRPZxLCzl)ytOm0ag9Hnv2a^dau?XxniX7%*0dJBFv&;0W1^MXX6vYNuoP=k>Yo=m=;G{l*t4L*s26`P6C^nG+NSnPm8iL5k^?*dEP;=;od_b$oIUnV+g*^3BAwJ}ubHidAsgg7oft)3)>kZ)j1z`z-o`!G^}xs))&lIr>LfaT6)7m02>LUT1lV9Y1bGA!j-%iVQsyME!&y?BLHwyc&;!x#>*-G?dYC18XwI_dpfkdD)wwc{RL>!CF5=0B@}Wz{PPQV}C8KOWWR-~s9bjJ)goMcX?(Xa*Ga8Bqf3=|{S+|*X*vg{5Khn{AAM@XmHcxSD0Imp@Ev#iE%GMSPN6SwH>f?y+&s_K(q`v^kZ;fC~$ORJmu)_T)lx7QE*Z~E%G5VuF1=w`pfQjqRZo^`a5ZgT;rd?OUmPpmzjzElMGH&v4KMaW-(2loa=+zdHv9m5cY5V^Lj^wk2Dh08k;66-v7=>?;Frf%OnbecG8-c7h|DGctnW_^1gtYY!1#seyR~C#yk}jp$nfR>Fc!kw`ILFEq$|5Z+bZ#u`stPl-J;D-DXBY=-WyPoptgLB!YIaT&FkOAyb_;LMSArnsE$g6n{;J_?vZY;%19uOi+~U1+=H3fH@JU&j`cP**pIVRJlQb<Fm78L2eHMC{g0qjY2zWOzjk+5iwjEZGcF*Lkuv-6!!kcXyhnS{s?NLc8AI2F*cx>L{K+gsYa<1F*PnHcJovG~F*i|&u;iv0#y<s^=6&<Ij8XDT7sA(gnAU#UHo4-w{WH8A9V4vo?VN#y5CCrix`Rg2e$t`Hhfcyhf+)`SOu<<i!vW*;q>Qp6}1zVS-`)y7_>^-K40&$B7IyF7u)Hnc>jYwx4cvbdpm%mFa<MUtg{%4sT)m|*IIw~YzqHUa9zYkQ_R6QkECnR4>s*U=4fm1==uNW`(Z<Fh_T$n({6q6aKiT9wyn^-LUU1NQ|qRFWt3IYcw8y~{?#xyJs-emZ@s712rg)-<?)E^uZ$2FqYFmov-Hj9(W5kQT0tk!q<$PJV5yU{cvtQ(+$Zl1aVA!7iF7JGEKXQK^BQ!1l@hS|?ab~~=jttk}&axm7274*f|Q()a9)x!Hax`-AkMI}})kj(w%gW7SKA*&hPOX=6pD=gis3F>OTex|e;TJmYiee`yYp&rk^4!xD6>tAGmf5Pn?G%947-~11zrjvH4ZAUKv?ZxlTySq6;a>|p<@w(#S!y-&$LLC|5^Q7oUZ*%u5dFa?@kY^ndp*{^JD#H~V7ZsktO;D>N#aQi>CA&`5c}*-ly7~6pB1h3fzrp&yc&2~N=9bFdu<sh;XQmr~aS)e`8B$o4EXLfx@fDmUK+Wk?IOc=}yo+($e~U~_R~3W#(OED!yKwt=TS^~C2cM`gLTGVMlT6i-(!!+g9ux0{7C{DSQ1Eg_?=_WV6aAXf6^jNo6<B!mgNJr(9Ar^FC>k&(Yl~88f)uSZqY-o(h|;^`JyvUnZeS70SUoz8*Xif@JQ`CvpDCmy*RSeQu32sWeg1au?=r$vD-cfUC$`yD_V^vh60LqFRcT0;FZXddz5wf9!nsIh)p}g}9R+>JT}$q*5j#;)epX7A2<{G=ayv*kHH<TZkY(P+at(HTfekanQD>FsavU^ujGI)X)|Vb<D##eJ+RZ#ng)RcfM5m|3%?AprtfoaK(Z@mR=k}h1vM&r~wt<t#_ze4%VwQD6z`RqfCV<7wJb=}D@;a!+$h{<tK-go1kPt?6*LLNdv*ZfKO5F^}^nf~-tJCB&J{xTQVs8qqioLVJ*;Pi(Ey~R?iPTXKyJT3A3HERv@3|c>8F|ADu9Ezc_ojN?Ipm2CIQ6nV?S`bWzbG2b#@&2!E~!{0m<rVIiTD%na|E2=$f#bp;Ts30Y}`fE5W(p0M{~cxAaByyAn>aX6EctgX6MDd(pzqG1h{>U#}gx({}cFojTm68xiD<qXEwA=2VGscWvW+Eqd&PR=mzYmpflX8?52RH2>BT_0uPrKc!onhe&Qi9X)qp+P=@p_s<0!q6}QWrTv^k3aZbm-j*JR1F$6b~U+3AQIhw(6k4Fq$2F-l%yk%-apqk3s@?I$Qiglv-$_AX{q9bc21523jYbE?rXcppqShL6=_=D4d#DB(?EW2l#;)cN|G9F?=XrpXJ0c~jff>cdiM(i+Rw_%Xn;YS-F4JiuJ5XuNhep##}QztCb#V`&yXx9*z5ce}=G3kz;BK+M@&XOpybg%sHzTTKdnXt1-%bBOe+3-sS4{wd!J0a3x8mMXT82P?rM#NrfodaUaOi)1zUoxB8-bsRVXkh7}%25X|vaxf5i9FfzgYnkAM?hTp^h1HKZsF;RWp9E<RRJyO1(q!EV{v9^^_;gPWhHKH`#GZXFn}7!C7$`+1!DB&fP;OV+IFn5oiR9vP;=z`+2d@o>+^3#dKoVs$Y3$OtzU*8NxkU%k1-;5Vr4)5de!)XYpiDHNV+D!PFnT^nEiXlSC=O#9SCJ%TqtaRG*#`HrI~(IACldrMyHVFY3oLM$ix#mWY6EB<j7FtIOk2>@kGWqQb$d{eWEWReqoj)R5t|+GID}sjNf%Z-D{BGAJz<&S;hhD`^I%jdEm0E2f^!q7o(_Lk;PG*kl!^`-Sw6b?lz!?@|ahs$Y0fUQoNvpbT~0_qyDOfL<OitX<I0?V1)V{F95_+`Kz6j<N}8n8sCml7tSTji4~0OJR5w;N%el;NH3ZyW4LwhLLd{fJ0A_BC8#*!*P9usY)}OH)m~r=s{UZ$MAjV+APSfs2N;#cUvl$NZ#4`nmzt;$*g$t6z^5BXZ$i)h`Lt<+GC^nBgin(wn`k8gT@PA$ZrgmHUMT>_NC6Kgk#8Cj9joA(rrS%60#;V?(H*SSexPHD4-gB|5s+LBZJ-axVRG?lonoY+Kh-xwKqU8}`!<Bhz-Iz@F6rfzYs3YPDyw;RmFnd@ANciYRuJv>@M=G2I8PT&Hr!<N$zYV9+GkF0zL!&=I)^tbEh*a2%Sqgzs*R#kgRUE6jEy=_k-TZLZN^gYLS#5AHv(&-S0TXJ{+&2yNFadf9ypA0seHso>hhG8$xRB)q#+<_J5Kl#w=XSDP&6uj*Hgv9oC1I1)IJv7FEu=}EMnnun4+7*pAiS2^m2?jNJ~tub+<3AEQN!{LzV8XoG46$g@TpVUaVU!()L#vUzvKQzC^PuXz`toPh)Ei&StN&9=PGo#BnD~W`8kTF0<y}tT7$wJqMqX8hN26X`z(ViI&9vG0A%~e^~7i{rf`j^^;RLk=oChvWb?7Qi>z2E)e9EXaH-H5tf7*vFbJu8JvQZLjx}KpGtz5UX1;27S<-Q7zo3tFm^ZrM9dvnSHt6gl1}DDr|p1PM3z5?uKK1v{NK?7<65l3RvOYAIyl$+>=jd?pi=P?a!px47wi~5(s<5TtM%#?t7OCRVvL+T1v&#CFMWVLrHCM6dC-}Ecy;JZ&l@h%FN9h*PqPYuaIQ%=eJV*bs3@XL5de-Y?76o-2kXX;F&7Ky6MuBd8H<Vu4;lamN0!tycPMh&8OzgI$8EjB-+CXCHdoIcs+1QM7q#V%bWWAIa9I;`HonhA(sTJlX2kcCUGqiWCMR`UP^~4ELsKbJ+U5b9<mzuX6hk(Z+3P(`mzhiT>NIAg^RicUG9D$F&sa~)Xx~|Efe*=xt2|gK?lR!Ei*!J*J$^Su;>~?w44vIEm|7sE6s$s}{)8^Ji_4_Z;GZgJ$(CxHYp~9miel8yG|L185SS__P?{;v>D<j@vwQ|<RX*@yS_<(*mQZwhlSDOr3;jH!W>UAUAw=C~e@zg+Ab>Je>L=AE$P=V03DtdB`2UkNCX*^6{`_<7vjP=XJXM)-=(1{Oxu;iFzGM@^YzvC>Z<!SRMQKh#EGgrz$&R=^8C&9^5@_^P@HeuG*j;TDUP|uaG6)KP*fHy%9e}NIB{wyRP9ih_S+0E+P&klb60F7h!8ugF;Rc_3kYTPTgv}~uLDKhBge!*O)OdhV<KMZ_Mkq||Il;smKhlOd;yY~bE_l@$KCF90t6`<I<7!>Nv{;d66Dh7TVYJiRCnVyZk&UEg;}?z;BH14$O?VAMfXmSG_cxnGV+F>EB8eB1%!&nuR~1W_a+Gz#>F^4(yUOT@RQp<B;ZT-FKoBL)l{9AihL-YXfB{@ZKb=uPo8E60F#}L7ul9*Us@ytKg8(Jz2kl5*=2TCE(o#Fhi+^ec95`HYxoj)g8Yl9E3i&a@IKnek0F>$107M-EU8nJp&X`#SwRb<$m_S*Hr%fj8cqaV<`Q5RCJMykiiXAhR@?8&^bFJ{eZDD1|Z@%|y_j+|zZ-|gk_>qH$6Uf)3YBmsFEH19kH@7EVAuUgAeOYw1^#<Y^RYZUR(|Bfsb`0Vn={Y5wR-;C)+@z8;C5+8y)2*m4Vcm>`X$t<8%b@`S$7*?QZ@X@*Z!gjYH>kNj2$7!QFXBTnK*RPH%>^^vJgALga3$Hce%oP#NQ4l*b}P$JWj$WRo~eUP<Fgz;=&pXBGTKiIpkLvv;WV$mZ=sR1b@am1ajJ$+K#G~I{SxO;?`JaeSDj4=J|<S7J{6m(=GT`F6st{X4$hc}3;<{m{J_5@UgB{KNQu5BFCjx>Kp-DeA^$bSRL}Rr^wNT6VIozgjq0N~DAlD#dO6K*EGdSbgKVr-<cW`cc7XO|PCDfO$s)flH&=2_X<EG3my{!Zgd=UKzzSVnwEFU+>zku*)_@bAHF!#jLXK`BJ359q_^gqi8nyc6E|*L?)bdA2dT;RrsI!VGTFX8M%kCgd@ggZu*@b2S4-{<gw+ysDPw(dzJ<&|_oJTTOl1F5E$`h4OH)i6PBpr30;2X~1hHQmg;O2BNZTyYHP*Ho0cST=ZNu?ONKMEN^%OW-kmt=!%2JHbT1%|j4eq~1LRV2$LU^{_CX7y<nBVtaF7A#iX&c<%R3YVU4T3$<@WZVCKL`o+EX3%E>q8X>N@|kMQyb;;dU1$~6m-v)Yt779;eSGJ^kt>Bsx{_?3jWo({F18wDOCUM`Y@#SkNO9s3(*Q6qkcwk^tuA9fLG@5K)VAG`=JcP9N%R)0N-~t@j5<F1EC2sR>BR7>O<_gBOf0-OD!G9FPG+AYX8EH{23vFQ+BCnW_B$FXC3c{!H%{a*c*CR2%GdLdzFHODJ^UTx#eLu%`hilg@|##rjG>H4Z>E?Bn4<!PL0mQ>5Lo%(I2QBL@=7c*gqzYAVkC2Q8UwDf1}?d8r3iika@~DI0J}Bgil3A9l|;R5%<PCO$C0-O`aBl4@-u>VYVP^0R+D-_0wwBpBnl8LsZZq`Cyx?_+HU7@%p<ul@uP!1b<}#VCz{^wJt@_vxzQ@4`DxEYvV`+~3w_iF5KIDDIHyQ15{Ftk6q-x!^LCvVA54JXr@%R#*y+u(`zGJB4@eW}LW2!i&^Q*O=qMl1p8;jawWi+?l}=<|F|X__g;~7$NYZZc)1}-Xmk!x!<ZAIhf0O03W-W(ja*!!3>RB;ElD8L6R@3^wDcV+gw!~Y*Dd?4rdUa>u;IXnpb;_!-l@$|6{U$bueASR)1LrSzv1?DyzSS)!CumH^=lA-Lr{KT387s-Lfu_B^K@!_RTtHwpW_HxX6|et;c_@XTx9VZt+ZxRtSilL$H7|29eQo)sa^Z~uaS>};RyRP-ufA5_nFX?D6b3FWt=54_tx-WsGwq3fiaM05<V9f1Z-~*H>d-FuYp5eI(6|%^NcGgwSj>f}bf)iItWYvSK%vOjFGT1k8WFscu!`ufn56Tng$(hT?6dY-QyF?~ux3~{)KZf~<9M)UGZ|{}udMVQA-_HQ7g@j)IxtaS#vcS6&O}n`wbg#<m7AD%AI%e~s$7!CV@Y(m;*~;z$#1sDStI`&>dVyU7PJQf@g4IT%t>$`M*mLVBRZ|la}YI>ZZZ%^lU1vbkVwaeUnA){l1Wip&n`i~oqM&ir}p{BZ1Jc80hA|a7Q2@`RSeo8Edqe)#n#YI(JwxU2#Q3C<IqhGhflZgz&ICmpiG{A#~_XA>;Pbni6*G$=og37@to76X<_3@@SQpz$)c1g&{H3cxDz8$)v5x8%t*j%Y!>+s9v{A_kgH9=1}%K|c#q#R*(n2ZRxj)uM4otcc9f4PFZ$`esC+iPxp7%R4Hl<fL->}0;uZy+`!C?AIicH-Aj@gUq_v}ju+vP?6d9l9{J`K$S3Uv?CL9`%*;1!_KoZdmM)Ga<@sK|8gQ5}bP@FI+j8GIAqXA`>)o4yb&X-s(=}~{5vLD6lf66*>iaZorGV=8`Ng@v22I~hXkIrfvpe{EhS32bSMvG27NlT;*toHBI0sF=b@26Q1eBhy;Z;T;Ce(LU+1_VPniZ_mU*0dNF^vd{%#I=a4o|=|AV<Hj(x!g~kH)SRmWj5VEqTwn4j6Me%ICsq%>sb6LrKdn_@<D0MN<qM{r&RKD2Qp>@jHp7JcJ`gU{Age!`|aTSvwmfwGOOF0*68;u-X{Mr@ZuEVlrN8#Mz+iv@lyt+%!Z`ODGa#_W<#@Iu8Jyt2@Zo85f*w2R3!CeTUhaK*2`$nM+VFDZ37$u$z#E-_(Z(gN7+3dRiL5zi-jHcl)3bw`;|jYKL&^URz4bvb}k2jSOm_!n3~pw{a|bFcchkpP0h#{bWCB>iym(klL{r(*$XE0-by3U;1P%DvyJf0XPR**^Lpf0BE~*c%y%ReGxwB1p`pJfvv$ZqNK3_iR3?05Pd_^n7NQ}FvwpP72d|a^XeUMj^fOO3l8AyD4u1c{gFLwxzt{X>bnkO|>uX4D!o&arEelzj8wz4EM!ok+8pe+?Uzu=1zj{o|_0&G`<kP?$^6rlvw^b!V6A2&vF^Dz6p)kASBYvc@#)Rsj8d^;x=y@ust(0-JPKsTO8++WAxTa<pxMEZkU!qnD75IuTb!qWMc3pfC35yoi(Ftecoh~%MTVp7IXNLxREEx2$V>{$~9O@R#o4-I?6@v38l@syD7XT$}!DxF}zJ6=L;PuS+)S<)$<x$Rv(PAV@$UvchR<|la%)s&xZ8Lp-$%B7aa8m{$WpFM4GFb^`7rR95!5(8^uS5T05nSS<ZFI!zV<;Wr61FBw9#ixyUJE6{siQ4XI4nD=Y|j;{K{u#kQ8++!#V8RG@`>D^2_^R8sVcTC3A#oIg7|^j!Gco~EN$QHGHOw~*&7Qw&eQj@1neC%`{vP&vO}D7caXe+xB|dNJT@sy^p-alzi|A{Eu+GH2%}*FGD`wUZpFD@PF+68kEd|Nqf~?se?MwctsW39u{&2~s}QsA{=Z}ItjU*Zmh+_`iTsgFU=|4U<IA)UL#qTf16LALZ`h34+%PShUCT83PSGq16tYW-ad}83y5Q$!2xTnVIMN>*x0qXwKPuDEa;~=EE#IV+6rAK&ZwcGS*~nxVN^)t@5=C|^M@s$_e)>IbM>nL?;q;Dx1Hr6~fITS{7>VYgEKqA(2pA);#y5Od#m^>xtbQqPC$^A=^>=3LK?DHn0B`*e?7UN%Ce6m)JAnwrfMBOFQC9(%(swYAV`NsXPyu&f&uJOV5Hx`h`%n{ohtJr`QCA+YTbs9+tfg<}Y0Fwu7|z#{e^b|m#Dh2L6VZ8pT)F~9RHD<Q1A$x@G9(P6s5~pvk24J9ED}IoEsd*II7J}Fnq2c@ap(csKQZSr+(x*F0oXb2<)SQ|J*%-Vf{p%MJV1HSHOi~VV`}vPyawOvY=S?xV)eIi%@*9#dPQ5pI7&R6Af8vdA)k>O%=GJs7rW;{XJ?wY#>U76mIZW~RqBdVxKzG&%gqk*1o$jZ*4#qO07xsjGjhn&@aN!DVljSwxuy5^fknPA-=^7VPYw1|srXdD1e3dr*vNZv)ml?D=dZMPV#sTUS)?~qgEexx`H_&~wxo9*1i>bh5e4kI5Xp=_p^(Ll0Wo(J_P(orMx8zP^z-I^qJVYUv<|OM0^RK9ki-~#28dU0y&3gN_kwE8kly|$$`jApr;a8@akwF`X9XMcuh8XC8urj*`VNIx|NY^H&x7ck5<l0AnBO#SUgQ^X6C|#F%enGG8*1K$)^U(?7U6@1lg`$h`0@$8(n!qK(ukVvS}pmbaV9rMKsIE#&j<D^9yBKbDaiEJz*?VPh-o~AU@$1-lxyvxwmp>%N>y1C0{RH>nd7h4fs=KTM!l?*1`d(82#nl!AK<(%!5&~=S!|dby-b|9tUY{vOY+qMMd(Bz<_Z?%LU1=cMIUu=Zx~|u>%qt`SI@v3(bHGibi;k1f8{k5OuSG-VP`I7Mzn>xmV~$3ZZw3S-Zh)}IUQXb_6Vtmt#bYHRvOd}ToP2MeTc9fZ@#U~ir*G%SRjwMVFCmNh0Z0Zqeo!uPm6fnlwdpuB6=o-5`fA&aydlqf+PdnkQMe<cYZ-Y0s?Fkl?Mrx08Q1un>R?*^b<i{1JiPJ{kU2lV#+}D2E1-oSah~P`xLzm10b{R8j#+4nDucB7c}2PjKV)ofpd93zOnuCqrmN%mnZeLAi#jmx`XxZA-jA_&z}~9n6MZuvRw@OpS8N#f1sYKrg5bMlk!N=c;uK+abGLIe3=dAiFD(N?WTH#xMu0mH%4%de~K3O?J*Rohk>y$CDK2D?;3(uH|WvS7Z@7!8)&y1kh#zVd6I->qnlcqjD{};gc~VgbC9Fsq7CD&o4@paE`*QfQl@;7tg5uM8P0L1S4(=_Q?69Pz#Vc|1-)(00EpcHm0sCJKv`8n8(vgBYA+AHYJurHP!FI2QbV*&L*~BR+VOB$!EM}9%KV_yi0dOT9z#<?REI(MYtPZ|;nq7rC9f7ioKDyP-4!k6|E<vcyPXck?6gKz%_JV3Y6!ZDA_>{v1Fa$L2*<VvS@pwXI2EA#5ph!z2yZOHRK{^lzyxX*0X)m$0I=VvWyaoqzlC6kQk))$>D<0KEXh4;plQaZ-HXdWlTr%U8aIVC^Na7leVtQ)$;hiKV5CVLiqnU+S78#^{?PbxF@JGu8!=zOqTF^tKxs&)WS2w6T=Ud`{X$YJB5fc<#DSx0_t?c~DarOr)PYh3#&ok{y>eRbKL=N`V0=1+tuGV;+ZS*7V?5KC?RQ}U-n#bMAQG_}Ej2>ZO56ZZ4)m8T0DpV~aZ*An&!RlY(c=$Ig8K1_p(l1ElYt(tngXid%5Cu=5RUrQB+^oL6gH6hWK@6<qL2;fp}PLC=q3qE+Tu8G7_D^I?0rB0s^syp4IwQalM0&r%VyB7hF%jhqBN128XXR;M|1OuX{^h7o5Oxn+$PAgbO6fn74fFM#e}_oimzv(mV!-rTjzSSf<AbIi9B>>X-f;OgD;n6xEdb~i&W&NNNG_GF!nJ<6{S#nRRJ4BN4^%J`nvqn52e!Dmf=U+<^h?g%;A(3^l>_$zVCAu(O?WL|LdR|Zc_e);YCufw4;YF&@Ww#uLO@ZpzFl@j|bs185RkaHdTJ(QBFpfJ^wk%_#r#jlX+TCDv3~Gw-ZvnQejjl$`yd-wj7v(796+Cx0QVWHUW;9#8E>xqNy+!6%26yRW+6x9B5pZTj&dsmOpDAs8{n=Q^ZN1CkG*pqD%mz<zQInhO+b&V$*Cb&{>*QxurtXB-%=W1AAt%s4qX;9Vu4Yp3wtEtvPQYJ2Wa!?l$pQ(6O6uJ%z`u&5%dj!8qpFc+616&mc6bSu8{0k==7h!kx(jM583Ye9An6ZC3v1|2Dh0#1FGyMt)4qE+v&nc(oy|L_%n2;nu%UMvVo+FDZC!x463r#4mu@1Cb2_i#P1L)ev%1NuoLUQ+Y0QbPsSdO9qKPrz?KTQk?$iFA731Crq`9m7z#Hj~J{^E*EHjc}8%YW+)^4w<N63kYfXIx>d>&DXO|;(fct_t}GZWQNEho1mg^Kv`I-rprOE54t(E~>{U$slWK@6jjKHwFSV$f?)Lg4q9@Q!)dzwb-k8wg9r*~RcSDbw=S*gJsG?nmK;E*0(q#n?6})w*A;j#FLo&%a^XPlDHJ|W|gZQerjOD>~o@mmI6J<eHtt`WP?S=sYeb#AFB?tjvZoZC_R|Vm^4Omva$=kD8r1^$8%-O7I3~gM8Ks%xpJPKi4;7^%)%xb#Tki?;J!@(_gGC`M2z$N!A&~Bgx7Mb8V;Y$i_X%n6_Umb$u{Hr`2z{=v)qGn#-3I(;|R&^l&N}btY@%VW%HY8iGc|}XKE4P%RnS&4D`&S;uKB$6{PjV0MY^6vx2L<!pmLOw|G7<{dWB#wV^gm2`BNAuV5JM%ufA3|*sAv4Du_Tl>LLp=MB>+Rf9!V)ppk-`?%1GGFT{4!dj+j^+Riw6%L@(J$6s}6{!|LY?=!|Tm)628MP}s``*nUL7ZlA8)|7sW8VUk-swk(!8+&4;@*sJmvc$cXYAd_0qtAjx`qF{*qP8j%IgH2{Vog_m>I<~6|-}6A>d*DR5VJh-RQqE_to`R-nvUZ!D;N!YMkrwo43tp`QT6D#D?W`CoOIIs{EQNs$blv8H8rv1C+ug^lR_GehpKqV8nSoPM?jl7oK;k2wD-94f)IgkQKNR>v5|w_0=^oca&SOE?OZ=VeFw<(CReUQff^hn#FX8-euz;~0^5@wW*kppp4RMD((-!N+SC0F@m3?xi`^*o$10AeL>|v_qASJ~}*FWhLmYd8TZb=(8(jhoIeSp68d~43eKCX?su37Gw9f`yS67iG&HiiELDvY44@CZmKY5#|v&aag3Pml~15aLy)YXT_4rfL_2P#NJ#`oHHljw-C8s>#~N3UbIOzg<%oK(;K$D5|)eM#0yeM>50H_gBzmYFK5EVEngGtv4)BC}_36tnjq?y?@sTnzJ@p0yJvh9cNwj#WlUW_7wH`TqXX+opM$m4QaEP65WEtY-Wu$8CLz~$ToAmOF>lgSTqXn@~$1p-kGly@?lRNcNlEXuT?UhV)OiWZxvelOH;gsajqK8U#kMe53s8?T^u7kW-BK(9EDxI#8%L5Tqx+l4y?KE56iq4sOzFP1#2WGfx()fMRy}f_QJ7X?e_QqI0yg$",493230),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",55303},{"Dynamics",27011},{"Geometry",136104},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99102},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13913},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local a for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then a=c break end end if a then break end frames(6,1/30)task.wait(.05)end assert(a,"no street car")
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
frames(60,1/30)assert(math.abs(top.CFrame.UpVector.Y)<.5,"the post did not fall")frames(420,1/30)report("CRASH81 post later","there",top.Parent~=nil,"seen through",top.Transparency,"down",G.postsDown())assert(top.Parent==nil or top.Transparency>.9 or not o.off,"it still lies there")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(20,1/30)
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
