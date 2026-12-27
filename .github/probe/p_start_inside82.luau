local PART={start=true,inside82=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BphIaJ0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCL7`0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-V&QRSb<-grEWQPyiqtk;y}1iAW%a`Q!tYp$yyD6^v|xqQ+CAH3N(QC$K<T_6~M5{MZtGAD#<ip6Ogr048r9#C<`X5xkqC(;ab1l~6i`V4Gw&jiIe$-w!}MN&KR^c&Gf|?Iz%@y|Bl%WGm36DWi;Wvrv*Fxx3}V4%`l)?2Zp;Ul_aI<NVfGu9E6sQ?UrXro?+Gw17*}O38Z}w5UB$k*buRuy}c9cIi;>To?-1tG~?P1rS-40^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX{Lug^hyWQt5NoJ906-A{z}-0Xl)rigg%hSl5N4VUW86+LP>H-zII|@zZs+6lLU(t!iOp3enNmtA<u(=Lu*d=cKm?o$WC3OYb^)jNv;l}qM1|yv<zJ?2^K<TN`_A3JoDZP~_oE~<oCyjFnRsbN=(1veultal*}3w+_sa;0_Eo)<1Wm@*_p1N*!pwg4e5?u*fiPIKqLIk53j|kD47xww?e2H{&AC_IXJrnZP9c&zq$0+_L`{VX8jfGE@(tgebLjp(Uv-sQBB;v5g)<SAEy)%4r!Teb%a)rBe$#&6tgian)UAo2y7`j9G!dJaO3`-P^r?HQ+k~&*>0CP)oe_I<4Izk>$Qz&czkbj2`T0}c%J&zv{Gh|cFtOrN?#G&yoxkUU-R>6lS5W^;aWoY%yKE>lmtq)vE?q+if1A5|yH==s0rUxto@Pain4mD1iHm}!GMTt!Sq9>QWmtt~A`<z~O6B^?8*J*}>TBobR=-<6J8sbL^SSU~T&EVmAcIxFDi}oDCSg^i4HzsoNRS%nqrrzu-^_hy?bO^&Z~Oey-v_<Wz5c-12z^MTQHE0c(17s1B6Ht)`Uv=Vh6Qa9^{9tE7SdrXln9Vb^J56N_1|@0qAGhlBMa*;JDt*8SL)@GeZ4o|J-MI#J4&uvDpH6NShk_iy($z)N%&m5K4<mMd<>m|fU$G+hcFp_{5o~tZO!d$Tw=t(kFdhk#QCXn?9aK@&?rjqfKwUvaVrq(YVsKJ^JCZQ`0ZoY{m-MrQ2~X4pemRsfkKpk6IO-k>D-;&X@^S(E?K;=P3#CQsp_k`%L`xg{Xz{Ojn3tnizQ~*Ki_?Ie(wt(5p+%lgTN?B$)%(&tLLw#EBA{P=kcF1e7(*N{r$nz32K5O(?~>2`{jg=VQa2~&vW%%k}`BO0;-xIgUTtysOMm?iVTZ<X{G%kD_nPH=UrA0kuo_G6&OUO;bdaPS14~`*LMBf+qL`3z3<m&1~8y9F}uX5x=(p-;q%q!4X!G$y9=O=80P;$tsogn7#uDFLqU<yT+fW^)D@w!Yo{wm$D=TbO^o1e@0}F7@X-((OH2ld7mfx3%e3ojUM7JqNWtQ|Nd@PUc?Th^oGR#2w@rD+#7is8cHfq^B==)~Poc*~hp5B>X_%+4LMmdDQAp@Ih1(-g2=wt`J^^#lU@ouS>(4D47g8MOoBAB;D67+d6h;#py62$3K7c7qZ74PniU=7E{0P^3t||0>jBDL$KgAQ6LPbO2^iv>oo$P<PN;#|uH1ks#4Mdb6!Jl2aCuM*%)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)Y7gO1T-XHcA`u}p?K#7RAyMh$5k3l6N>QkADi}?~1Pw*`b=57s6Veq##sB(xhXVO3sSGATfq_)G!I#d|Md7F{R;xLNX*CBmt+X&etcbN%NVIIF<v~>vA8WO>MpyicwG%G8><N{Kbj|!vhP^N9bYC_T6h$4SD>rfO(z)tG*d3q^0XCXtjWVnUPzQ`mGAF(cmUU_-4Tp)<T3VyZ<78Q;Y5=P_j}ypRj~3CBgN9{_OdKSeAz?{RB-)ucNJx^d9v(PVO8}6=gNQ1|#KF>hurivbQLCj56P1)E0D#uAFpM%Hjl^*ZNlu{$Q%GXk&`6U~<g=mrNJ<mar}L914b7yXH3Lo$rcR6en?y_w9{?<>41<M0#KYrcoif@3lV!^INKOwXiRpBzFeau8rw2*Ic|I@&FliW~&<G>ugMZQi#6l94+yHH(Wn>N&(I-Pkg96Q=gCZM^GGTTwj4bMc3n+kK0*D2Z1gtD#4S>lq43$|bADKQP4OT}-?65iwHk*qKW1%TU5QQEx9F!bPSXd}Ih+JSYi;K)+;UJ*^%X3NVp@BwbDyv;saBy&Bd_Fibk%ktrJRlK8<#7OsMx9Pahqw3JVe{U0>hIfb0AVsTOq>bKgioo1aX8h-0(&-iNTj@Y7k=^WE?m24k4xrWx9j_x4H9N^&uKO1FRk`zrPZvKfWyUlJQ|V?es=>dpoPcNur;^m>w_1JX4Cmdp1&Ym6clFRLRGhye#`=h-mFCNPRB8X0{{d7<B|X<7z+pEGO17%VoN;)xL`CGVlXf{)Jz!nSEy<F={d~35>dzU<W0+dmwa=$A}JR(L7r<>(B}Ecvz9*qEB{J?f{X97rc2OF5fG+on6+{%F&UWu2BiO{PkWtbWY~KK0e@)l2#T44ajRdr1LOA`^I#U3E$k=xJYGPrdUYlO(u*$d^kVTm+T3hoCPaa<htk!MJDyi`w~3rSTiRX;=zV#-0|=N((@jmu&c%5`h6vl;iu{6}7w8!0$d7E}-c)&|j^HzSw>_C@%Lkb@VzZL#|5dii6Zvx}hzgJ>5j1lIT^wAhYgJb~$2X)Po7>4IZ-I)MEIj2ZJKPIfjTgWo-&>)w^37f>_Sd*oDg!fn_$_~4q0^!!(o_%yoXOj2LjEys;m(lToD^dO$4NDT0{lf(Y+PtLLg^p7q%oB*)s62+nvo%exQ{SHXF>?uP1_jJ`p<6SDeK?_Wernca}m@UxJz5xRVDE$VG4neTD8v`uZ-l|Zn26hL2fDqkPr}H>Jx;Oe0(Mvq<c%pfdD$DhV1qA1*hdmThjmK6fjH~)5kraYPpKFGhnmu+w|h+3H0oFr!UyW*czrd12Y=RF#_lRRB@GCrEWRrG(sNFIIeCk#LpE=XoS|h;`x&j5rE2G){Lb~1NK-X5fIG9Lp-KVhR-pVeqNc7;#h~9A3pObyr;?bz5~n~$mO*`#8s^%V%??dcvT@6Q&djlU4SbHb@vxEMi!KH_`d2mfrpKe`X0AupjiC1$}2{!HYrG753_Vw?8ykC8v%o+GJOYdo<ILfr1Q@EI`%-%P<R=uqstW}@xP!|YXk+TwaiKS-!zh?h-$3&%~!8<yA(gd7AhpyzDOA~t3(cRtqdTXV=VX$sv=<_R)Rq5iDS2kj=r^l!r^2OPDRPgu%Mf**F2Zfk`jrLamjL;m{Z1rr`q&|H~6W5nyVNWMcBii@PYwK-m-j^%S3S%##Bn0<{9+|`j=4&HGxd5mn#)OQ1=(F0<>YZ`3|~O0v6Wu1=knaeF;+8`(VOugvD1tnKfNX(g9O$*xP70*F3vvCAyR6>C1_EcK*Cb4nW-~t_wzzuV0Q(B?8rOKr$lrdNaiF?=}9(yHAEYtf(|BzCxNKxET73$(3vfR$yDnePMrmo!&5@TAM2+dU{k9Z(>?f!D7PzqlB(B)fu~Nd#3ym@IyBJYF%WJQYpcs%pacLiB?O(gnap~64v^-S<JR&>c8+Tt_06d1YwfY-o;8-9}GX_8>NgDPsFHNDD&@J532JXF!e@#eMA<5=vJtPPpv#wX}RcV%G-Xw9i(9vX=<MYd3tz`K)yFy93JLzxX25OHcJP@Sw}deO^s|~92o`K+nhw|DEF{eRD*F`pSBtzF!9DbZ5;s3!z6MuGY10!t*ctt#GtKL+pOudyA+n5s9PoxRkSjRD`5ZCyH)EAI>kl`SIU68{BB1ti?aB%TMQ}#nTIFSc`C*~bygY~kVUj?0m=a@{Fsp;8RRxtC_iE^uCx6l4T!6H=bY$PU$ki(j^i=qvfd_PT#LoY=VhI&8SpJ$=MVQrh_;IZq@EhL6BuQS9kFzj^0@-wre~+jTw5!*-6Lc{lF=TeAlVU0zQyoosY9k4DC=H`<-hnZhKHe@mpo(v0M6&-lg*GrWaqW>DF!JtF>&;QT-h^rR>#)c_87=;mP<*+)du=^-T%|?l3=?s6?Qr0D_1uj(c~)Fw1yqa9~QeUWR4&wdy@0Hv<VdA50;Ea{pS0cXlgGd-ZLbxWtHXm@me+}O!%pmYN1M)^z<l}OUyl7mvkx-fr`%rjBaEbg48aRiOscIQFf!Zl-iRkyaSE;uq=6lm3V@qRSDRe(OFwXiEEfzwGeR1Ozp-L`MRYp*!)3?GT)p}B+rpr*Fh9-QIoM%US=U#j$9;LFo|oAC~lZ4{5&G;y*N40Ps;wwB{D{`*RXpmu!qUQ8HhZ<04Bi1V3nmFE;&tUR@zGT=H2OnQ;Et4Fz2&NhM9&EFDr`tdT<=PvuUN4)>&U8|Ji{{uD3=Vj(%3znp*ULpa9uyemq>=3c9b_;pvBYi?k9Fdz~fcL~*^XYdpNsLEKdXNT4uRtAtxLST!oS#5s`YONMuOEZ(75c(ZU=WF!XpzygL5-sH#Jq(lht?TYY=bNO@eWQn<|58acg?Slk_kr)ip{-2}ZD`(Ry9L(#?${;Zu>T{%ixiFfyFqJgW^Z}NFy!CZxcgjYK5T{TQ>1U(3A85#^!-rKEqFp#QKE$K~Z83nP8D&GRnYLY<?MzT;C-yyu-LE7da?xN$v_Z9RlX}M#C`v?QxDbR@N{ZELkp^GDHIpvM-Ih<7WaU7OU1aDWwfl&_)O<7%P{v~XDK)$Z(=3p+>rfx8`UnDezna?vMIx|6kQPRS#<xOgVJW^rt<@vuse&%mn|oraI#1M8U#SM%U8I)2VGCZ3@{iZ+f}3pu<jt0(T-M%e7$58SH=m|Rpfo`cbHbHf@W4HcjF6kH3-hgi(J{5xw^on9<F9XoUBee=OXgd9J*q7&ohqN3g7vbDdJQ-H?f`uPq8s5pELu9RcSHe|ttb;ds(EJxr`_UBy+u9)*uZ{RR~MU-8Fi;=DXZW|cmaz@<yi|R_ea$@c(_hT%r6${B40YG;CKWrfw%V@jrJd8FY(phakE~TZ3??K?81VK_=mOW2Q$+g0sHG<3Wo4wc9nB5;$YE10j2GZlG6=s{!^sX`u7EtJxLpQ?F(t)^NB7deN>idBgZeEAY>CO`#61rHY7BvMoTcNH?DG{lVN243uXZ~qu*~%c_;;4s~f3h0_(aUgoX+i$U@mFLHL~9B@Zs@|0#~2>frOnboX4N3<n{-kqZ8#aUer5BZc=fD}+B<-k0DnSyGvN6wqX0D<-Zpu-_!M#K3E}<D1t$1(=0oJ;fL_tJgg`A5yVGXQ1{6tK{rvqk?cc(MwRsWk;gOI>}5g>1xiqYyZv6pxgpFH|SfcyF%{&tJb~0PsjOdhfC!@$iw0~I13L|AKk2N#IJ!C-vht6fi>XV!TqUZrv*mUT%LAI7nCUA79EA#Md;;kKqNuh<r*50LWTI^t$QgeQ3`9K{iuBNh`Ef2*lI<T8jAAW)m(HsfPQ>^g*1?!<FH2+V$Xe~06<Nvg`h9(5d8DOZ<T>5Ou3}1p3wx%lhqxPz1Vu$fPRNjN?lozGGYNezVQN+eIQ|o7jFhxu6r$>&nO)pbKK+DB~eQHtd{bQv`QK#CRbcbSb_Twy`xy4B)XF&O&Lj{jR3`db*mfaCwxE9V%c^hwwNz6;vStK82_9Mx5a?dWh%)4x}DnI<Z)X;BD8@edmig=2_8flHq+ZY|GSF*8%m)kSEyS?J3Kr;+s_9xi<#Wb?LlBv^V7hK%_t*H8RmcK?_<yxcrk=Oo~@U@l-mMAb>a=$bD&bLqYRnIY{|=f^U0r9rLN-GZGS<T6Psd6Bs1a!EGjV(d*q}C%yR0HdkkVd$yrE%J5ah75SIfaPN5NRk0wL)ntwq-D7JhcLdx(arKVaLcZ}Q7?)kmXc`gviF(vC=6@j4Dozg_!shX<oy9<&8fixim_-3zdhN}wZbRqhY5yM0U&!Jron1Z(Q?3y}{WHMM?0#dW1kkeXWaOj_)B-P7|p%<Sl3Od9oGniCK<<^tA$>D;ezJ_t;ll_<-E%x}Qky8N^N<f`k6~7XP5NPlu{HQ9?Zq<a{!Vik;ernukQ%i4v0}<SD{`>6Tx$^hRD?1HohC6CJMzGuWOHX7%w*!yqVR&bA_JT>D>&jtBel4uG9{F_~4L-oZT&0fEi^wp<S3|P>0&csrW>|5lgApZLD}{9@HN5qM1FF5&Eh;chdM=$J)rjr|BJ*{5u1(sVo!}y3QacNd9*nI0VWP4%+~a5OqT_ky3x3?_TSeoDmT6O=9F%X^65%oq`JOJmf)dVv`tV7p5|WNNk?=Z*x+B}}mHFd~&=G|EVxes&7bR2QIy@oNB$rd9f_H9uv2f-Ug8o5j>*v>rMV$kp+Lb<9R+p}aBCApTJ_~l%kg6h^28<Giaz%R#@ze>nh2Q&^^08&IQWPkDJ@UqqFXvd=VF*Fak-6}EeeO?$D;$B3v`!^MyiG9<2OQPzX9Ff|A9Dx&=e;T=HUON$gi`OF1VQet;jX`b8V|rdQ%b>%@mo^N^WP!q+wQc!H>USmV74V$EuCJ0MLu(~pgVx4Am^c(=+4x_p8zAm+g5DHX}?C9a0-hutJD+BDyK80M-a(PvSYSf`VML?qb^`qY`)6FK+%t}?~KEiMVheis4x3OWyH8`xY~Poo&ss5EiU*8f^MdRnEofiwhq=+_Y!QAF34;~k=W=zKk@HRqu|e}OVU$fumbqIhB8kZZLE)&(JXJkTd<OF;^ac10SN=syfo@uAWo&0{WUaf&-VZP6~G?l%r}lYk)f~He(JYS*m&TS{tFK%Xr`tn<?p^2g%C&c@b0J}VV2h-GSfOqX>Je7DP9z;xirJi277VV%F5pXM29#T(wyTDkHVaXdzm7FW(gs!66O!}-(_UnLB?K52V(JdX#aORPCFtufY;@4#n38#9Q*3GQ+Z{K+`!*x5Wyqm`Bg*M=$jc&(@9Wc;I>PSr+M7VrIj$2x4^hi${**Xw@gwqEI4XNePv2{H7V9MtdBiK4NBTce1Qxh)Wf!;6F|55yIOv|JQR2*zgSORWr(5Q8(yOyVk2$&L<#k>R!m_pT{N7*gkyT-tm30Pf7$A4UWT@bdL0$Sr)A9>2C)pGVXr0!hHYm(mfq-QlW9E}_LXB}7?|*`fUss1uRp*N#WP%t7hx1`R1MAbZBl3;FT!g=v$23zH$Ajf1l~6?QT%I2+2jn8bi1u0dDLrO%!5zP>5PCU=*2Ho<3DWVWVZYTcAK5jI=i%rS;uXM{%Eg6?4l%gERYeox))w&8*3bYAyu@l@sh2PNk8BOl25q8Gd=5J2t{U~4hY>nLiIMzV!1HABf>(%%iKXNYDH=`UXuQUxWPkiK2D?pQa55m1`A=itZPh{P-KBYKsQ`XEroT~^_E&VNu3j&d<#^%!SM|#TZYruOmu%l9ymNiw=S~{@_0b&LNa%=R0ABtOkx;?_e8VM^RI7ylip#PQ!eY*eC!dRj0=aLSP6ZBOL9NMo7&1m3T@LgL1%V0L2@6di|8%=hZc4hMf~K2x+Q}k<|Nq?{b&IuZtL{5p$rrE`sYe!%M*^ne<I`V=_H@ws8=^2GM88!2*{X^>_0#GtKnO)qscB+#=gY4_@~V+2ml96bx97oX=cdGR5mz+4z`BF;;CHwQM!Is*bfDO!c~ZYg*1Eds=Njs(#7Uj<+}{B23~sm{;m~FJ5QxlT7rBj#X+%*T>jCnFPu`pQ2+`26;y!vpW$5UGQCoL)AQ!xw6uNJOL>*?*4C94o5Vm`$9{#f5nBywS=i*_p?6$ry^7W{?W?phz#2l-S4|S^u!bwvs#YX~sDh$(S{C@Tp~KPyU|=sRF7#R(+9Sl{s`**M4vru(akURUPJPf;*SQGTI)$lVW48QJx^iFV+xdWu{Gd^xggSk-B3ycl3@{btbOd+>K|L-d>N&XlU$&MT)oQ}F!s9luiY&2U6~vOV;}t6hAGAfz9&YdEx((n#NcOuey_v$qy0e1TrKoJJ0R3uZ*3Cl!YyzNKh@9W~;;)W`P;OUPS*s8N=*E3Gff3~(QBL|+a^1w*AKX0IsWf7JdyuLj?Q&tP!$@rA=mASzMdkz0ZG7-u0dz^Ys9r^B>e+|Ss*T_m5Rlfy)<ol~DZC^{Lf(}EB3JwBR;F#XOtzx#sM>$44p|xU6DPeOLAT8YE{XgmZu7zr2OuX`m0P^%@T+GtEBPXlc!Bs2(OJ)xS3p89IsgN$BXd%uQvsDOLO3h2{Ss7}=1R*zdy)zPyx?cjJD`M9)jVh!@~;jo1Ay*=(q!=%7dG~2Z9J*>(mo0Tr%x-~f2U}!ZvPi6!h7|r51r_##53BtozT;XaoF{l|2rEaG%9K<w-dTWLpLh$n0b!6IW+$))6ZKy07_mlksh?E+{vFKO{oH5FHN*iWKmrpK>IR}qRsVmhjUGaQE&q)RxR*AUh#M=Vh-XL#Jwx&g$HYl<`N`tyvAl<#{^wk(6Y4>9;B{`t|$hXx*aSuTFIhacuc_QI$U-lWcj=lfGyq>4g$lWcObWJ7C7zttCo%(;suteQyZqhSEqvGDEG7ol!`#)KXcljD0QtvG#az5n*Jg-OD2)X$#<J~sYPG>h^eaReZx1dWw)}=O|%v6-2VQREFLw>whx_zM<*bxNh0OkqH3G3TZ7xrXB3sXVgu^LZ}|8ABKb!{M|!UdvqRfswzam5&mk6?FMgOBLcOF&#h(7Er`@RPa6svdClPxhx3%*r^6{`J3Szjk?spf)!G80Nx}Re2pm@x(3c5+qpq0aG(jKEwBKqqarj@`Re~vC560UL+x6VT|r@l_4NTEB$2~iJrEV~-2Ij#oc<4`1P_bD>S2?%1lAKUSDp{O0t){1E{g{(emQ@NZf_ePsAGD=A$iCy@DN*3_MHR&)Oq7X1`P|;i1-JY|kAVEsNhD_5{ab#z>0bHyw0H&N*Bv4rgXk-#m2~1&yk|YM`Nq`_&UK}B%lrp7MgnX>mc2vok8c6_C09F9-B{TiF@TsqC%Dex}lTwG29YzUg=1JLOdwbBGy<5&np+_l~A>{6k93lMH?o+S6YR3&+E<qRa1Ot~V_2E(l&a2gcB9KOdQ?pgszfy6lPQ~qR8R;0UabY;tE!w1#nA;}P(6o#<V7pkf{)@r^i3+WvU@&WzFCsy-Yu?h?xh|CgbtM8-_}fVc*|UMo%Dax&mdW3zgv|k7OZ9Ma!zr*+8bW~%O7GOtI}PA^cj7``7dmy@td0jV*evE7pOek8ciZO6C_YIAF#?HZ&yBTSz6oUUzEwU9WdU)(kHc6z5|Xb~QE@abb8{#@NDN#4LmEG_FYO7N?u@>3#{bBYy?MszlX+Ku^EXFG=m|Sg@7^h&o9^5hcR#Loj1RvhZJzy8E`>kg!jA?Ck^_P_?BXy4gJKv3Ij9&@M-Q0>tpl{{W}tB`sUvNnZu2F%f|KP7Pjur71Rqk05p~N2FDHnWn?Wg+$n)$kNFZ`kgL^!8QhJ4%b8UM_ftIv;8WI4yh0utB!wJ`Ep(wp(jXj03<QEx+AN(%_`ZsUv%{nC5_cFa&O+h@tBI_0vrY;ml-xo07ryI_3X~XqBb_wWdrB9p<6*ktTeSHv-OO>9UFCRa##bK-Fkh0_9jHfzDWiy+02$&X?wCP?mjhNrg=UTOW2WZ~{#Mv!lShrYaP?vqvF2$aKo^IQd=X!8@oV;)|gW6ye=>zgkZqnqkRC~7_Z+DkQBt<H1jxz@tu%qMx`cMk0stby|6b|oPdb1fmP*{m4!K6Nv%Dc5~)RRCE4O?o3JqWz(tlW)jl&ggniS-D68`zO@&AX$)>PuK*4Cpv~^}2Ib372%Aml77kqF)?A0TPYhhLX{uazN3igiN2fk2F9{F;)ILrNu9sbmdRjn=U(06H|(U+_|o<Th})W-o2abIDU-%JwMgi+6E~wjRsy!Hvu8hv=%*(4UNru=F_JQIz%H1Sr+SQB)^aqJC^V;(L&WSOb}=3oTyAJUd4*fJzQk6_*4@9CovWqZt2C9kis$_zd=Kf?Sdh~+e*7h>QV$4SE}$GxHl%M(`hNdx7vC~irK4=|Av<1qcsgkg|aR_s6$-Vhj+SrQunHX=Iw$Kw^xGv<;30gUODMRNdkGc_kpD1|Eyk}T@3NJLslQiW4K4G*QC*IHc7SI@41f96M!jl1`pP`Qq*OCI)rPHipWEoA;?Kj9$&k(;!NFt3u=whMQLZ6WslWbG7vLDVKzte)BO!IT4W0|nI6ZQ1mA7$N$zw9c6)>Np7n;}=PK0ggf&>S0l+FE<W&~^)IqtM>(VA6t+gOUM8>_SfNodPAp2W@998)XO4npX9>QG!jd6;R2Vw_mh*ONX_<MhQU<k4<7*_ZFKKm`ICAnWL;EaRUsQZcz-9~7uyKMo<+MDI|-0CQq3{+sy)5Fp8J;YgYA{0*t*0f2Ua>6jy27|CccfA!+MQ=uy{&HNB0id;T%^QL&N%L0~pf7qN7c48AJb;&5B%Qk8^}zU1jj9UXJL?29Zw>9HcluD4zOg2ZX|W2U2H11xKwC`5IRxL4eAgztP~-LlWW$x1xK-*3N}S4w0KGZFpj>R&`u@J)Isgf+i1`B&=n=CEs^A3`pNBW3kxg{HdMCFXBVd&7cDGT|$g~ii81kk{WOI+759%d&<HQi&mYI28k+J5oqtrk_oV}$&0hP7T=yt4mm(5NFA_3KC#9UUN2hy?QM4>8(Q^+V|6cSxF5x7&l+V&tX(vxC5!YpkNK=2x<{^K@5i3317As7ND%wJN2Pbm!(Mt3lBpVDTn3+a!k9Xc7o>8`<ISD_{zlELg-@j<xWaS{BHF{n1c*3!wUqTbRms;HSImby2FVF~vP-VLSXFPGzeiW87+Oc_?gJ7KJEYU-`SnPsRCagBIPo*|VEZcM4Hlpga+b|jt9FHRIMMD>H~0`Pa|K%=S$F5%(sJV6vA0A|r43$PV-p=D&7%}Lw|9snHx9RQZQmW6dA<#jK4IkXX;y)RTS6{s|rp2jKY5dLohfng?X$=lL4&go-fPA)9BhqO|(?efjtXPjz0@uRQ09P*?px)9{WHMjOz=`o~fo+V?gD5DC&_%q_ReGEN8cbqV*Vf5Ybgj@@Yx(rX=@PuD3HWr<NIH<Cnj~mi30t8W_DWtSC9fJ5k1y!n&8xH6&fj#n5UfsxIQ3-aISU$)DHDO6J?eq@XA@2GbP+MxRax3TlrdtUzq`f%XoJc1^ZZ)_zI*#d*@yr!xFLOONIiNH*2A=AsvTfRC$j!#|v5hn+SdAJC6ZO$}H-h;0#9$e*>Z(Y7g_=oeoc)P0nnX-$nPG6elZ_J!GBNX=z_10UpS?sWi$G0GiU+XX;{vo<;RiZAY{uKZ+$16!gK#+2%zi!YDxB&nlHlPS&;VLCB$HQs(^E}V*9tU6hX7K+e`@yj*y38fSO6-#krnfF-1j(L>7c<=4jP2ZL}mshY%Bb^B_2HU#9q4P##Fw%^at9i8t*xia<LT5QJY%%V0Sb0;9QQ!TB}i2@Hpl}{?11vo%uUBKzDdqEgbUARJ~Y9m})#5MK~V(#mo{yR&gie^=Y-|(K;k-alfmO>4~q#VPx3cb&h~^J7#QBXt|#bfyzXb<z+_D``^j?27~ajiV*e;njJ(SEw-E+;Z8QJuDE;z>AgoHf+odXJ{!eS@+z7?`&=xNvVo3E`)btv<_RC)D>|LnuuMd-&o!7oV6cJv0YcU64J}TmcXxS9NTI83Dt1dogZ4UG-TF#%42OVQ3IQL1sTc~|YHCNxMM+P3F3EEKbT<tLv`~5nN6_duEKps6@Y=tcBHTj|FDt=M@1arPUCx}+0W4G^3{}<Tu0YNr0$LDnxqY_yO`IF|Z%Vlmw=m<4w1BaMq+^AO0<narPTy$l@TqQKo!$oai(&0l!#2<OFV^A~KLiL%V?esM%-k71{i4@#$YNW)%A<Ov!(W>PTJ~nlmax}*lL2932IV@mtT7vbOtQ~LYrT!Xw;B~^*8Pj0;ejP2R-mcMG#7Z5vw^4ptCkR5oOSGtR>f;L{7E60@)=-YX_3w+<WJGGnpKC(mN@z<^7TH_RhWf9-TO1zqG4FBpRFD>4cyJ38(je~Rwi`dnDz76t$UMJt3a2cpr2j_%FvcwPG#!`<1G<7P|dlycH1=5M4-H{HEeKzFh|hDJlJ~Q3(ip&i3bNs=Cu$)>S}b-9+wR)+=LGZD?JBbZpjEPaK~nXGJ#b0(Oc%;@i@-!bXWRDju^^A4x=&C2G6GmwinwG2o0E24qI$kv<OK_pIC&)c|!u^?+fhMCq3&_-v;U-2(+jy*q1vNP{@G&UNbL18=JxO(T7K?u6Z}85Jp-Bf09AKv14>FnvL1&`@ZF7f(AX}B@{{-X|Mv00rHf7nh2cjq_6=zMF8gDItsA01K~<~nND(CHvl&PH2^!qaDJhDjagyjLrB5e3_t5lT?~tOlr&}b8#p}0`4vufjzeCE5N}f3Eu!rq>ZOfYS@{N<b@f!?Nh$5iM$`6K(9D<u#a2TmbG^&Go#C`OG1FHddD-_<!fnEkD51|k#t#MqTA)JugvW!Zn~O%I+}q^dIm>p;E|C_0beLPq!V9mcNh9-f%~q(J@22M&+giD0SC(QqVP|PqwYiEm5qs2pJyQftnU^Gj3!24enw<#ET_anNf-jLXgoIc&fikxoXT!57SRBItw(g^k>G9uj%iX3Lgm9?C8+Jak!U$lPeK1hNL<?6sgWy71C>f4OLyCxqNCrt-45Q8j%?|8ZeFZ7VBP_(FkPs-gz+vmXw?rz4I?W!0H%i01I#fLX3%$QH0E@&`)Q@a*_T;bf5N*%T{;14ie6pYq;0f&{AUW+1WXO~Ti=FpSy_GF_cp(Q&3!;>pke&&{^9hhh$)TF^j&8Y{-N@~g%G((W$Uhuf4NeJX>Ah(N!n>Wz(18`8J%;V7EfQj%RX^+ls&p8!TQ^K{jTJ$%d*KSXi99%jUN~<CgS~*jpQ6t5<tZab;g<l?-#2&>OHe4HeJc^$Sw_S-Eszee!nbP|**^u5|K!&Gb05P0utWa;2w-yp^`q{t$ek~UXB4bT5ytZ$Jbr+&OOlTSKYu!M6puhR5l_C)OTZoUykkQzCW~H`mKCjxbEc~3xdj7Z9ci(;^_w^W{3as=_l-L;eIxcN--J`h4x%%1{BG|!sKbRfXdMf)!9XlxX-ZX=nfu?A^_H^r{sVD6K!N>w8!lJIxi1dcJ^+4epJHm^Wb;!GrCo#t8W9Q`eio%Pn`eZ#KBO9N{sg+7YS;&B{Q*yFi$HSLxjmt*0r%Dg<dVRYZ!?({x~0{DuBo6cP5lDQ)<VtM;v;3dF!h!`E*+Df>R1rRQqFb3FNW%*ZQW*hlqUWA*(;fU-AaTpT|^ea=F2@K>9Cg#@_IcPammxyv}Xpty|XA?0hD>`p`|lp$M9ZIv=9kQ4db4$^3!=<J?nqPf^OX~s*=AhZvm1i)-Wo3g@n_^Ml3o~xAopaVHOV8kIG(RVV6t7xn(bAw*!8(LgUcEcG@3Kxzo=)bAWFDSe!5}b`;a|EWra0VZc6GCvzZJ-)p4sf{deMKA&eM|KhZ=#H<2pQ-LkSYH`Wek<hvzl%v;dyB)6UurQR!MG-hraYB*Y3!aP?%76ribfZB8`#+_Db#Kfnr{XbVcX6I{34rmvNEYG9Mp_pL|CmE?1^FeV80D~ugpS)RvEmQpGB2@*HRZQHVUYPq(g_fH2fs#T&S8_ucSqXUikrb5z_H2}@I_@hBS9?aUrqB<(ESh)>V8gx%?p^yhpS*siQzV3*~^EJPhZ?sGvy#egPKF@9O+`o4D7Zf$*^_AmI~!K6wW95GYl^qla%#>-FNFD?KdSpDq|Mqw=j{>F`1nA;iXv66(;*m%))O*>S5Ma(JK{X;*#7sNA$H?)SN<=EanZ$?RV9f6_W{YX0p{m);dHKrXhB=wi6@?Bt7H=gnYO3kSaUa{Hm&5j#p78D1Fw@o0fog9SHwT;J>$S3N>gI<$4A%xC9Y>2M;>LkB^#>9BSWQl5~eal5=!ZnRlGytKcet@#!&w7mrR)rF14>SkfAQDbyH6XP&Xxs^olKJH;vBx5uyl`F^Kq57BV7-~KRi`&Gf$Dwkkm3pntXP`g!F_)@BS=4fCCxe78%-Le^w9*gIbR*0u>h$DygZ>+n*?D-xfB?Fq&=fIw<HGG7UKC+u2G6R*!*XmK)BfF4wuraEP(3;0HGLpUUT~al*O{gUxqlEE<AM5+W60+#a{RY%38gOk0e;A)1QPAO1x+jx@qJ09qT9nafUy*`m^>P^E3j~_ky0zWziV({1;wG^>4KbT}<>UBUjYqZ~hGM^We%lHNzK!gax(n3i`>deS)IW(A>lJi^6{j9=>M`0XJRt8pp|Es6+~m|(Z?`(;xlFzwZ(rN1v8PAm6aX{s&InZ+7OUiq<zkgbD9;74)-8DjLhr2*J(Z%4ALohrubfNFd(B>y)%rMJ5O3X=Iok`$4G0aQn@R5opL($cf!;E9vH!l@v6}5GHD1myby&+)mQ(mQVbEa{#;Qx5>YhPAsdGr&MFM>=IRsj`Qy1(kY^9r#C#IidgDB_X-0L7``nHv|tY+z-rp<0Su!L<MESLUGe2q^_ccnPQqW!RJ*L1m6<14i!ErM40U%fym_cedazGs=|S@$$(z*9Tnh<2{XGiUz`g)AxaR`uo9A${Oi4{F;AM24HCYY0l;B&8>MS=Pgky<Up?IHKts;8s2XyJV*X?NcyV$DCp>RrA~vm;r2i<u37`|2Zcm#LaspO?8+>{9bKxYLPTsaC%n}=Nd#4-PifrPI}jPzm&?`X$K~H;rRk*t<NxITy$=7)%~W+P{RJ`&GA+S!1QTo=$T=4+fx#cwQs=?&s6VE3y`z%3#?Dh7^*RkkQjZEAFECr1cuj}#t=t8uDTOytgL^b44Bpxd-cpmpQ9NX4vjeUD)*)Hb1aOAcaVhi*MJ0rqhMR_^hn|MD+nnqq@h6WI=OTKw$dF3c+<kqz53$|^Uq5J8mbAFtk{$8qY&P-EXnmTaFC|gt;@u$Hq_0KiIvB7P3!wP^B=`G;g11wEs8Q5D#GU{9xZF`U+f}kh;r%QIc90yA1XD+C=!pUTK<*znx#%{Bs{i`nLs-p(T0n@jnXAda@;Ic<M&DhSjSn7zPPjB6jjRPrt}T-+=XlEurKQf>G{YkTMB<+n)Bux^CY23HP{#dFY`ehI^NpSASSvFE}~rcxA+xcuNuyf0eqDJ`f<<<44|bQBw=J5wF3a>1k3=)0LK7y)F$6WHmTkup_PgteHlqTa>sreUgia=dLU_pBFZ59G8NKGo1qJsh<l9$qD@AEGLkSfVx~zvRZ7x^kHz!*Gg)d30k%VE6w0K^h4O<$BASt3gcRBcItY+pC`pHypz<5!Riq#_lFck>Ej%IitbLrudLs)tM&i%%#=!ANA9id4zv~+vqljuOisk00=m-jZsuFJhfzqfcOll%iQfY#a0$>w@W`1x(u~ya9iejOoj=ySX8>YH(0?EVv@E3U`h5GdDfKo}64L6}O6FNzGJS;yoTPO0`gjKzw2&+_{MP9<16XfG=Tpu$fLxLts%7{|cGo3jP@^%>8C!4$ENC-OlLP4sR=|uk6<{%7943&_3yd2po8dl@O2q)%eQ>|KgbwYAbnP#&U{OjjvmBi%0F`GPMavL)PJc4Mrp?h2#qf<m9V++?X?KO_90P{485(&@bf~Tg6Lz2e+XRo6IOp$r5e>~4;Q?XwrGim2MYeL~>biUI(p`&24W)Md+EY&Qh;Xk)iGWKwlZ)PDZO-l&Xi%v3=sq=8D5i!a<Z%7#}cL@=ykS3=|XijxW9)2aEj*6)Cm~uWWaYbBESbJ;48_yVq)a{jrcmj6I_J8$!K?fzLDjGLChkbD-$|u)Q4P|$bMug^<meeB)R_jGYqwN1QjOg2x6eV{?$RuZU1(`t@mtFz|I~R*MtHy+;93hQGGR54ZJ5HBP!()+@o-{-abKIzQ6Nlk;Xj4#OvX|;dUWd_6N}E}N$mxha<Y+2K#f&Ati6JJpNd-j1cNQNKs&!mU*nXy>-Ae?~%ql5J8m~@bRB1!L0`Hqp)lkNV(8^+tJE>q<a-_OHC2J(dpmS1^YlbDim^z^sUG9ibx=ob4DPlPm9oJjVSJCCM`;2cgC{guT9lCUg<J$l?v;t@W;uS{Y;ury?ZawKzYM4y1UPyY+vWHgSB3`^^5iDzZ+Ke(CujTi{nMsi`;5`UDOTw(P*JBifNH4CN%IXqkW=ksed;yN*<XK#4{&N|jxkgI#$o%1VLcj`Whm)w|$3ye!bAk{IDhrCGGuo<`ode?#1CziKsbEY=<D85r$*>t9f1~fv3+#tJtYMRp#AwR!udH5>2!iHI`)N`r!2~o!f^)Cl&BOme7%((%+iTxpa;}r%meDKLZ?ni{9rkY9Y@oN;C0q_%Ghh?MZ{&!G%73CS%B-U@^&(BDJc=z4V(<Z2-*!oJ#52ZYwcqq#iC@H!+D<-r)5=LSzpLmH+f*!OycFhP5`OW-D^{C)3-lnsUn(mSSemK<2Vp8*E-JoDUi8uCO2FQM?z8IJ6mHnX0?X^xkzs@SVOE|b8)X`DEbO5W0S|cAzYdI(T<A?IT}86diN5Q{^N&CqTHv1rj!4xz&Ln=`8Gr;W5yr3gf5_HU?iil?`DrvqLlq?RLjU-<3DvxU8jzE%cRj;N>AM&S+*EGDTP3#U3>N}bBG_h$`yg@1<pM>o3lKcE`vcQJs#AOPixiuJFtmoQ(i}06F*jy0-#JuQt7SyFH_0@8|G>WBHsoWyt)(X-Xc9=y=el|)UEd#~A=}~}nvOjb(8@rjBmzA$9e4MM1+_&$%vJ>@J+;@%VmRY_$o%7gW{>-gY7^Wrsug>2Xl{6#L$h{o%IjpxvwVp&P#=#U<>Etnqme-)36l1)h>5wpn+UY?0((myf-wnrb36`P><3uC0#Klptz*?6<x&?G3AIcqWgQ2l-BXU~s#vii8twWN|8;}N0$iL$qFlF9KMVfZYIV@eksO4eY1fBBoX&*cTpw@n+L`jq#lNf59L;f-{hotc*~$Rw`datj)&tRC>jgJB(A25q1>SRL{Tmnw|BGIaS>;IN?nZNK^Uw-&zKar2y<I~zqhdK>gkKey(0Kb0g(}NebwiS%`IbABX(|ngMZlQaA;H+kN0Ky<%_7Q=x@It9%C07Vt#Nv^6+9UF%DaRVMoJSqATjdb7gnU2Nu|Q3U)KsO2FTZBeWt}mE@O|eZ6xvDd0G$RNt{-{4<eV1PlvlL5CIc!JWS&eNDBli&cO_=ybxHgYpJ^>7M=_gu6-Yxi}gmibTxs4+HCy>zckGAg_QHDhXryl3NVt+CX($g!1g9sjLmulte^h?ohY=uEDfH0IZ6hu9oigC87nrT%}0bbrgK+KYz9p^PpZn9Ni_~5&1Wf*5I8|n47M7BJqiZN<)^T13pJ92;1hT_AZdMbwuT(6fVD=5eXyJoQ~TwOUjWSrg445H*5(86ToL7baV`%e^b@g=#`6nOm}E5~UPA9u-_gEtk={RZXg@%)2MS*tS7@qz`A^|FDe#O)GpMUin=jtKT}emLk_cASV}Vus%_vAGS-o3IBS)b$HTk^F*-dscglwDJx*yVT8`8H*%>VSkMPGk=6kF7vY!yY*R{h*5))3l?-n&Gs>EY3PU8kpZ1ZF+wI$f4-To+3e`lthkCeav#hvw3Pny3@5vD=aRltcN-s+;>(5SkZ-0uq7#l!4bLi)R&NG6OAHU`7DWgM5}k3t()6Qx$QjTCj%;)8Ikn9z4snav=o*d!9{;IG45iVwo*_aCOzx%v5c=9X&Mz1!V9WGv7|c@<pAMt1S4SxEZFB`W^|!6e}W=hUv_kadGem8K3L;d6HoMjpZTHrT}Xj%1xq-L%MkH2y+?z5JnpEd&PgiRsLMx)MSd2N8p+(?rAEY-hpTp_kChT+v5gUd-a)X@JcG{f}9OLSWU9B-(8+<&$Vv<&RPY>Iay1=mttMc?OZQ1p29{JF+xZy{bm#P*!{JY;2&wOlGC>J*7bETcH^hcozf=)I(-LBUP%o7+42yx%;P9MkA~k1Ro?Ix#?{2&<i-`Lrm3H~z2dB;03pIpZ>`qzHj0FNO@j`2OKDaj=SOcFIrU2=G?ZRvu)<<j83vPwj@aq`h?e|!GE#@h(bd+@86{ez_g)-H5h(MXVH&M+v+(1}X67YdNHUsg!v3nCLTBQ71nh}|%?*ATU3lJx>Q{92`V)HG&huXtIrQImm`98Kk8u-D%hN4G9s}aH@DDtHv$#mbu)rcJPe9L^qpZXCLTR}`KJB=fk<Q)3wDSJdV-3;LEfi}~O3Ae>eN%DC28av(z5mTyjTgUc`yLMah)C%Ogvq$cri(-f^Q0RC-^7h1V4^XlOH%tyVPu1fz{zj)tHvX@l~_oBS+md?Sa^@5Y<>R?>EVthD8VZXP?5CXeeBq($ver1V^NVAE`-hJw=M|8-|L$VZa2nI!_pm<m=Lqftqms@`$T2Xl7CdDA%<^W$IEP<LBHW#LMt)gSD6p!JCh|i9cr)Jz2gST0B13td3j7S|INl4D%x;3ko{)U358;{YrviZ`4)6+2+kf{9KVfrH>yd^!bPQXl>s-qZCy=o|JxZMp%zhJ2YAsr=p6a+VZsL(E>8R%IVC=WgqluBxvCz+eW?1U08L*kb7?qw{XCLkSQst00q`2b{MQWk2LdhHtG`vy0hl0>c@aQ+l92Tma~RjE95&!~^V8FK!3(zsk5_Xh|Ff?+b9^c&7xklF&@jbon&wxEVcT}vmW?J=(-rtn3Ya&@3=d0k!gFV<E4bqET;R$CkZ_Pj6be~9c`;4Z3$d(I&LKxq8;7bnAmXxOjqEizVWuGs*n3MN0kPjE%~vuZ-#Htu6$JKWJvu=YEb~PzjC0T(MbYiFzO2(~S?V$>{+`;wzzlcSXeJ2DOy$;90${}mg~7vpUWKM0tK>$EBu8>K2iR2vG3B6cKvoQ?#O>Ts*ioucs7NgvdNtgX7yTPo0_ylALj-x@iBT2MLslT%tARTrcq4iEm$EIe=1??BNTUabER8Lr=hF|uFPdjk8m6oQNfhk4lgkXm(s1231%5x#rGmNM=J%_`5XnH<<sgSzyNMf798^O&7_SnY17L#=5BYnK>ML`0Y?RM~R`OR({g|J<oeeQlbs!=|P+_Ep$W9H2R||pa?@tZn-pYp|X676B20aR{{RH+b!H$o)knVoKTi=AO#5Z33NvgN5l=M3A<O1p^Ff!d_gu#8mvvXD!`VhP;l&+CoFXiZZqf~BR`#@%=$VaIT=r;je;voA~!LYWlV7}?N3wZJ`CWgYj8{=Z!+Xw(*qsJC$C_1jo865Va+#8CA6eYyW)2yH|7Jbl&qed`rJm3)LP~s}XZk?TIn@wsNDVUW=gXr*HPq9Ex9{_xS0c(+mhYeIj#JhgCQAHK-=vi)BtRjr!1TE_p7HxX7VYn@)0Ri0N{U5Hz3HFFv{`Q^<3aNT~-TxR+(gOI}HaZ+H(#9N6_#-^)@el7iQEVQUfUB?+faZ8*B9v;H`~s(9JdgmJNvOa3LyL83e&JUfJE;!@JY+y^C2+enTpH3}aQ4fMeFpqPTcz?=ETX(^d{6vO`^;;gH!oYjgLRQ|Lp;_)i>+VUqn(u>f(~CEMRr_G+XPsG4I3mMy1!dEMGziG9}tcMgX2wG)<k3}e#9!kDQ=$PA^bvMaHyVKI{Cf_(@1*ti;fT2zaFJ}36&YShL%jOcSQ^^G|<(v7yp3Ze8c6;=H)9Jea3QF995TbBFVrVD|={>;yG0)v(!;y%I;K_WR;2`?>I|{WV}ZCa<@@FmP+7Qf}ioSN~HTFitk6BPQTWSq+L^=5LaZtvKyIdIriQCB}G>l#JAl(SuKPpQWIfq(1<eVg1TgBZhgUxRWs%%QD%F-D)MRebB!a~lX7rEu*pO*SWx~B{wp69HRY1W$<TpUpgGz$?^hjH_$G~-ynaI#Y|lC~jKP`^SS}I<SxUxQ-|)*y?~F##{`&r?3TSb;`$E~4IBj$DFlN=yV9Rzk@(ja4PpU}#9T7ww;1qDQP=I$Le06Jl1i%|V1(UMSQ~D#`rb0-KGw82-0*OU-f*gKQoDoSx?dCe7E-x_ilMRmPHjb4Mho8$Mx$CA@NwbewTlXvU20?$;f^m~1jUp7;))U%S+FYR({>_zrf5B`3^=|<p@zH5wAsKZF%ZU7d%vr9nF!`VW>-C#U>dVa5c;trT=7Xts@U>?(*zio@f0MQ4O+Yl=^=^@%@P2j~AH|U6JvhTCr5@gxZa-A5!~_fP_2*aglNYAoXW-Y46bg|!v5)dveiZwWMV`3jc?bo*{?`4uc;t(!HD0oj=`;ZM`l5~`8AR7J1W8FHO$K%F*2F|s?4P~$X=hNS*x*1E7IjJt>g<ovD1mU^UUC&M`Ue3!K3%~U@+iH&Pr_l2bzhiA(A?(l&I*6UCoWeN=y1xn_-+)>%^E(cI|b^4e7Lye!EsH0Ad4S0c8rZ?d=y+{>1vrO7Ece&!MX^)@nz<ThwR+EgjQov=ZKO7!N>AiRLkH+x0mk+8GulMeZSFJ7%r{ZCA9|Wn^{>bbHPD1yk+j9xN!P1C!Y9=lG#6OAUX|O*997|D|02_obp~Ts|TLWYyBrSHduiSHY2ndwf8z3q{wsdWx!NG&4UANT!)%V0o1OBw2C;C`F2F2D~bo?ciQ|ty37}mJgB*4L2QuJk}g&7?b{po_gEoNAmMKc608TE(i^)uo_Y1}2FzgtGuMN+p*TnsAvZj1Xe6iX$yJ7ksf}lH77%|pmnZ*9pa#V|cmZf6WH;8u9||2IL-(NvK#e2|w5b>qA}A`l7@Zxlz}jG)D2GGlRd4HdISN}!dJO0ByUbR*xv{rsd^;+l)Tp8yp<mroP)dOPhKa$~@!=G&-BMZ$QBP2(y9vMdeR;~nfL#<Q#T(RcyQ@x<<oU!8f>JFs_;9%nCVwJAe}WtfBZGq2J5h}$pV+c@s(i(F2{O0`Isq_i<PT~dfP>un&k#LX0wrYzV&;B3OqEkZDJgrI#gVE5KK2<mq*hQn%KuBe4EUJu{3%fe)gTAX9V1KgzznbLs^z*pHwP3k!$Cs(OO&EZ2Ze$A|NbVlGW?M%*5s>Nw?Y7C^p>d8L@{^gSbIRedmBqn{PxI|@i4eS%Cb@eE~aFASA9P%geL1mKbQT2S2fQ1^pFK7mrIbw_$FN$<1DF;{S6mOb@<G_%?dnzvt7wb&|H-=`!&1S<NB7Ky5j)m;dh;J9FW2?UI^SUr>BJ#5=Z`&7a=w#PZPbK4ALH)%y`@k`SszU+?lY3Cy9>GF6$P0YI3q=%Cb%ygoLZV8op>?c=ODJHRj-S6&?X}8v<(dTrEK0j>c_t;Ze*G7nue*fC9YUTcregqJcoPKn+AZ@WsK1*vJ*q54r)I3Y`XEk2I0U?(X)MT>0919K#p`VT2d=0<r?60`s|y$ltgB_=Q_5u?RPLMfevVDBkpwad3){osnuuj_Wv+<6JxvfN)<Mv99dmOX+-VX{~C7=cALU*oq8jAC@hMwcw?1{eymjkQc69C?1}pC=Z*+Vv$suLIsIRA|X)$Kr6nhou8ExxTh=u0mVdxNwO(mu(yVg3R_ncH7iU=B&^pFTmS_Y_&|b5#<%0n>P9|oEVaErK{5gD15foc$7G>QQptJcE~YCha$6}ulA}~+Xo4n3@yeAz*hNP#7b~@vGgH_nN^{-TT4jn>+ACf61ce3S$<|$6J<)qJ1;qsln_8PIzBmx;>f&1St`7<c4i_*Ld@sJYYP(_DRlOD!G+@XSNXK-&LNp8@!NEcvj}U*c7`c1s|Np=44GM8Q<RHvnC_++oML`S6W5QwpiVq+%XrMr{rKW6Ui1*6}fs6-osRsyjVy#oS5m=%trb<s_3Yx;T7(ilzg2Ke)l1Y*!6&)lL5(`z<nyQ!}KoapNpl0e?3R9X20fc0OZ(Y5@t+E6G6eJcDw$>wdHBI(`50VN?;az!kB{Gh{Fu|e11BBa4RlYZsE$)DVgJfRExaz8MKm)a>O5sV$7lOfqh77)M<|q0}5Fi+j|9>kdM9+I*2t|nZo)^y@UrnA+C!$^tDC`ImOgt`78^XXQxnwHrn>Bb$Ox2whM9{HtZv&Q!hlR}~Tqqne!ovd#DjppOnUl^Sxp4h|hf@rDATmUmfvJ@evIEUW&HHYBCmBXI9}vBrd=9y2NbiiTy&baW3WS7$suo}E*JjXQVX+730P(C|o$I7GASorHi;ixO50vwfgl|w&w_;DVz>ICB_th0&y(z!2Vy{FPGf-DosvN}A**pL5tWIyiJGnXIE1r3(aln{_5k#Os0tznZV4~t-kwHTN80x*(gAy{>-~tT=JU&cpkX-A5JZP-|JOr44g9{?yAbC)qt5VnANn4DsuIkMdZz|tQ)x2}AaHaINdz$hMaDwsLj5^ckb+Zr%oa)qjT9+xa%X+EQyUI)9i7}O_cQo-%AEziYo%<cl&AH}KhUH=CNV(cd5L@dKT^>_T1X5E^A*v<=sva#w$Hr6f`rg?rmOe*@aU!pt;b0N8R9cFoXA9%TRjpLoiQ-CM+Lut{7`-?I%oN@>0PV_PUY%y1@>C)ex{=IrHAm#8Xh>7;b<bYViIzF)h*Kougd>QNVD=;%r8OV1@+6J);>S*ng!V;AF$+qX_aC1bt@r~IWo9Le<AoFce^MuQK-YyjtS)_!ikHY$nnvKIQdY8&<>DMA{)1xAQprv<R!?Tpt+Zc^A3A)rBM|0ny{mJjJ7M0K8{cSH3AL5+itDuL#d<r;IwC74{AN=)JG9lM_eE`KSjsEyJd?M?b>361*M=&1|AuS)g3UM4a7xkej7D=xhmRNtArcfGK4S|nj``U+$rDU*eWza>r_MOS_v8a&xaq5&??f|2XO3Xvhpx483t`jJIp2~|=+00Akv8+cRzsLKJ^n{1ZECw3{m;z@Lfm1@n99AWjgi8Y%DjPsap;yWeY&b>L^|~86O(cK+z56())WVt9Y~{m2a=Hk$&a7}C#kb;C604=v#k7X=g3^DXD2mEq&TFiwf)d`!43rKxD6R0+-!V1l#e~{EFa-4v$Hs-Ij#}?HmQauq^RK8OpV8psZ?9-wo$ri7`JR1PRCi@7P~FN5EjBDw=`2zOH;ux40E4;$<Lb}jk3{Rlp4KrMP&%<K+b_2Y81z4pRB?I%&tx3+W0p}GE`6x7}jYjC57pH5PtzLe%ve*ImW_lxDnxuFzijrk*@AZE(1Oci$JO^c5?IMTPHuXqnyb(=YjYznOqEw^Ej9VayZ`M6Ani7l#fP6b`|L%F1ifQJ^_2bpM1Kfo6llp9?xpc(gtQja!YsKkTG%<h^>v&1Z&ABk33EoU&MR_6Q!;CW^8em6Q(g@TFJ>uxG}8Lwemq*y*Ry`->U9YJQX$VM~kgk)u~M{TMbWkMyzG!o@8KX+Js2P&nU_}W*FX0-;-JcCt5A^>6~R+jWaJ7Oq5Sj(r<KKY3;>WEwr@{vz@5F7$fLAlF`=q;dqF*V=3X2^!@!i-hc9)PF*}vQ`WDp?4;?78KkcCWM#9=#t7m{BeARegf~LpQ^aWhfSzp!vBUS7fSo4*tOvaM6SY=`4-A^35fBJd%Y%PY)XF}SSLmIl&c%yKGp5$I^SOqE$S@P?31_yJloNUfi4OsRnBvKSwzW7Do&41;+4r7{OJ{^24v4xbyH9|Fa03K3A?!K{A?Dl0gE)`;0(*a-(L5-6GcZVL?y&NFE%hBSe<5bRN82`;5Sxt)?78nakG^7%gE^er)<v8xTI8kI<K1&x$D39};^)(xqO>B*cwjf9%VS+Ly>v!EFENp#)lZ1oG;dsgb^L|}x^R3vx7xOfhNCgr3Izi*F%t8zEMIK1TgyGmcue^>Jo5CGsuM!$#8#^Ip+9R%Nvp$Eo_`@xITR-OIh)DlrZ9Z72$3zWECdj@_Eyw01*zacr$aRMdhgYA@KV*r(4`(%kvVD#=W{oPx=2|#Uj-{o<)!F{V2t}xi7Bb0r?b|hg}8{RtI0H-o9bSiU`=ILR7YJS9Vl}ej7m&)%X{ra?~GGK(H!NCFyoi&%~D@$arKt2^z=`0ij|?>)V_a6-D}^H7Sk6cb(xpSQi})8Urm4VBt}KTtH!m65HRwKU;ba)ODk<9)!I@`!D_;^%GBz>RgKf77$`Z>n6Xc`o;a{$LMg-of>E&=esD4_QG_c+(ab+%0)|IddSU6VRH%?~@vBmy%t^TrI&?16vCyOV7uPpZ9|dBYr~Kx#{bo@xNP*b(Ajc?9!QA5%c(afFYhoDZ$RbE}=$3MP_8jnCqR6wKfbq|vfI-XDveMGmq69J=@hFNQ7XCLJO2=JlGkX^o*=v6C*k@QY!6sl}|Im=TsySx<Av*|ERko1`h{%Pc7BW$!fmQt3W#ql(w$hJSuv%(WH}Wcy^sZ$)Qh7Y>KLK2MI06+0Y+Ra_VG9xFX*%A5gxlJ2n+*%m{RZNjBO*wxgqix@Y_cw!V!jfLH$rGB`Z9{O*-)k?L5;FKhQTLUKBD6#(etnIGY$fIM=#fPT~KFC<0arl4vu$a9E*?<5fKsOE}-r*xyyX_?jkjyYeX$#nl?Y5&qwp?^Vp|@c_QYKnadL|PlRM82bD<nMJVli4eWaCUg=V~KeCbBW^$bDx=SLl2-;}GcM+3HW`s)~=AH}pKncSIX(Lr@+qUR-nY^5o93=uNQ<ITS=XSH>+=U~M$q$df#{FS^<l`PYW35;<+RCgI3D(Mt&sL_beEq!Lwr$(C%V7uQwkpxZ{4g)qT~WIz8^;#4+xg|(uWQ@fFW>yFN(FWr$!Q{pVHif4n&y&FyJGi|lq+%(bV*#rD^gdPSjI5rnyy{#`j2y;ie`4NyXG}H47)JbFsEFuSuo6UNz3J+k1)%Hy$<IRDYEkmoPVLX_PADp7%trC;lg`=3Bab7m**3$Tou16^E>YPNxw41kKuxQxPYm~-ysr_pRW6WqBbFySyGopq%J}`vqMQy{NknUYet~?@ec@exwhct@f%+NP-2Xcm;A`yOwIQfweeOo!oA<EvXt-AS}RPg#Ma(QpGzsLjdM>CI#o@bO1_Pgq9U9y>zDti^fZh`vnGH7(?9?yA`?zUBB4A^lQ5GX<f97}$`J*m&@@Ryk{M+f7yu9u00BTi0022&6hdl>Sca!R-A#h>uT)`vw6f8mGF6IrfP5T2i|(9>U4gz%k64RJV`1QRK9Xu2nZ5SwjKQkQSWBRLJU*b`<}KtS2u%~-#u{npI7ZDWAEcV3DFEzj?t7;zN4YM6CHaxao@s+Uu6%p_BsChxlR0|Ik1*=I`D7liLWH&sS*VtWq1z}qn}vJpjJC;iz2YXLP47UEv5Orj5--@d&qM_5{HXPi>plIb(!FR!e@CLSUGpd;yo&=A%)=}u;tUyU^*-!5$b^wfMrX00NKJa?RUj{9yk@6_w0~Il&&N|`l}Uj#>X@6MJgs&ixDaa<&uz+nZp@^M=UDTxK;5ja>c@YHGo$y5WC=F5nW_vS_*x1ncNa%zuQ!4@M^!HdPO||Bh28KtwDEr_7S<Spws4-|=?%%2z-Ze+rX|!Ib3+~ousUG*Th!MEYfYjf)<(i)X2J%TV|48nw?YM84#1r95C<$>L-SgsTxj5?w|R7zr-rEEr8zTpwjG*%$Zv#+2H!YQ(Uj);;fzV3v<EmjY-vP2LU=aDlXMvcL};!JC5^&o@Og<PO$dMynw`h!-S{t@@Q(&5p(tQy7QFX!s+<_s<<lZQj<NIV4&8x((jI1Z*%m~dCGxF!V3EvVC|CqeztZ9hC=Ls4vD70JFgg&skg|9}3~X?TX1Wz+B#;#T^ZPNow+1W;EwsA$W;Qqz9)>bb4q8M$<9cDs%6JOHEyMS0WxQTkfwS~n9S}L8#f?y%HmD3adZk_T90j?Kuea@sOR=vmE@5PCeX(#dV!J?TA%Luy4{!D!*a{tK5x$1tWvr}$+5;`S_K)N4))xDTuyF7cTkV3R8Cg@~u4Kc#Z1NTl|4zJ>j~qg#sEOCpht@kLtqxjZe?xYxv8SGUK@Rw^1D*hiu&U9T+@o--QIPNK%>x_typxEb+Fk^YDxkqG7DFH3L=|l%W!R~J)xcNwBUWfLphW3XMUFQNgia!d0!6<jgN{+=7NYz)-FhHb)n5?AEH_VVyDMUG?E}L+!#e|JuZ6V2+>=$u74$iVIdP82o^?<Nl>)a}+L;e&5%leb?Nd~XWEz=Xdv$+LD(JkA)@tAt%vmA2<*PO#F&aW*gkc&)TX4kUi(4aqYH}bR77pu0My8+P*^K`g4YFNh{GhReFnyNr{q$&cfW*65t0S1sp@wk*{t)y-B}pz5-4R<ROH+PT8pG6xj5xRA(tQat>;Msoi*2-%gu&LDOke5BMPu4EX`%5+ChzhHW5mGPk*L+P!PIOg0e(EM`Mxsq#?)n9CJzjb;34%gBI%+|yp>^NTP3AePjnt0LW9Ew2)9NdT&sf!_j&^H<RZo;9JGc6YcFIY)q}YZvSW!&dw19Z@v4~GNb&h*sr&<3Cr&CnL6o}!u|J6Crnz|+6z9ttpmDRK@n4P-sJ@6-j!4Hjo*}7wR;s};*_5B^iQu<}tz}gAN389Pg9Ij5K?SA)4sN-J-WF%dTd1qO5YvRvg9C97!29GndP-{sL{{h`!63gg$u`JiVl=*=9-SUX1e1Iv>Perrl(VHei#q^9coE+JU*6n_$^}pQ2T$!Y!=zgO%U}=C$SGgJ*tX(4RAWn;3QOUHX`7k2D_?hI0hXn|llj)06$krwd<Pzs`)g9quutgi32duc?3^p1>oI@?x`gBKP2Ng*8xe+aZ8rK(%kAhk3XIExk`=oGlJCEAthV@4K<3_-B&s+K13=Wzp4cT2VdA<lCkm(@P<}K&Rrat-eln8v%VP3(>Pe(RH7#`7<ng6t$e-@oKbw5q3~2{za;@u3DA)DrxvY1Om@_P*$c}_H|AY_M_RSKeo6kj~6ES}ztDbp;m{~ead|-M_fTCCzpAcEY2aKP}7Ea4oiASfDCS&n|TFSj|V^v({lX1T{XTAI&V}%AZi%JD2Z0u@!#7xR85ey?TEn*%s+NW&pfG6|WZQAu_(=C*}HFg?aj}MV_p|#9`#8bmgp+*G)7%Eg(6xBh!V%vMjwrP0VCNU{PYM54+DKJT4lNX=Zg8W6)bg;T;m@+z)fFjVBAN1CVzzxjuhDH+`^+ed>5scjSfkH+6e~G#rpt6EZ;|22~hcj1bN0gWc#81DO!s{sQUZb`=U`4#(({~0TH+mex*%}(UX0H;2t(3Ck-RZ6y?dU2^s(h1?Dorp>eyzqb<1=iv7@<05{1aoz;H1V|*epBr^CCz<xW{#TI8YuJi;~6$0v8uo)El@sNIpL2_P$ReWPCV;jN1tr4a*|q{@&`Y=l)h=C^XY`8zG7`DyTR$agqr>SOJ1N8I=-gz+2<Y?VG_qU7OEJ4Z{sBuoPw=$|eI&qW;4bd2V_#-zMP``tC_aNw=y~(EB*>;ObIlnfeU*b6=J7l_7{)x*m$qHHj|RA6(uCDg1LY;g4jYEZyncV#x?x52o0(i(4->;)POmQxrOFBIpNHp1yOFl2r(K>d8J3IU%*1ktscEa?rZpHmGBAPVwEP>s@i$*H3P2C{g#YJHF*p60JTM)axB@2tf7i@tRx#Bkuj0iFP6qw}`$ll~fp$J0tWNz_j6KdPPX8zAnS9B1DEA8xy7#ll2vIEm1X*A$n4s+r9+jhKS90u`tymP}*D2FU~cN@$i*CO_xFrXeaI$+@TtR;jl{p)hSCESEg;BGLf$*{L${vzgOcsjn;?Cf8=h?>(wu5_Lr=_6tV2jWxgWtFoo4?ez$901ZOb|hEQ&ys9w;+sPE?hqS1q>opr_rZ@BYJLno5KS47eNFooWX0GtltdQ(2JUm6+&6cP&Cohkc_Y*&7@K-ZY(?2Q|}T(z-|r#S}>==u1Mv7+_g73tRFCt!Y#qn5$T>QoHgefzKyU5|%WC;i-enG8wzw=L-_<IyBreyF@4jPU>5RS)u>5Eti^KvP@I6M!&q1c`YlwR$QpnF8`NOo=h_`9Sy!zb1SpZrK``_>x+A*amrd|3nLvS|krSCzB)9Nf_tP+Tb$L4Xe0!Dtk)G|7SJaKwR4eouK#6`RS)^sw;(Tt~{gAJ&{g)8pR*4VH<NpKth_RAnOTNr+o9Est#zR1IMi=2$)Y*d3$dH!)0h_1g0?8Y&h(9w6qZ2o8~s=(;s+`D}~VuS_$;FofsqEVP10&S<2^;bp>L|aeX%6sC~6mM6QU+OB}t%7LT1*t}PZ6`g$2?^^zZoryFa7<>@3H=-hzzE+VWiT~>@4CEHHxzL@QX!Rx-=wfKCD=EOxT1rk^3EcqHa%Gz&e42Dw+a_P6RH?e%JPR)iA{cPm}`%EP>206Hq)Zv=%rQzUXsd!NTdH-|uJ*snI+vi7rBv4r6NSRYALuw*Ntxwl&6`CoK_BlQEd`~LU$fX+PjRvYm-SH#LnD$DUIB7OeS@I(Fiae`swKTZ@dGX}{3~eTaM{GpP^on*R1=DSq-Y&{6u@lwWuX17G5|xq~?7Y$W`}q-YcH$?86!Os%(1SZI?RwQpZ?M&V@%RSJ89Gkda2Z=Y2MfaOK4sgwW0J?w58ueKRq=(wVy9*IM<m~0zrI^J+thm9p9ON|&ZL>sg&iDgKKyyu7r{3YfQQmlBjEg2`OEDkaPhCgMfZ&y%<+6xA)C`zPmFo*IaqW~JUJ5<PDvc_2s4AjGB#7iBAS(J-V&_{-#9`*QG$3dZ8T+g`MsM)R2>C~PFj_en$nICo_(WOT2AQ;@?nB;8ndCYYeN?D@RS}ZgxMk}%*TR74<2HCaE=5~$XL!zal50Hvu>gJvk(K`wa8HsEtwvR#YN<+&S^Kt%KR2oY}Sn1BFmrK%08`R10ZHa*q`D8k+4(YPzY+D;ys|N^X04rxySRs3%(#@?<xGZomlrrY07Va4&opz$hDRBmo{|$ptuY{SXfO18q-MNECZV`ZP6hiBK3pwQuNgGVjKgv^~FNR4spp>KnGWdNWtYCL4He_e>Zyr+eL;@i_eli&&cd0f%0)IsoJ9*Di}eMBJilcsEFkbXg^Dyk(u^?Qfiye_?6e+PFZZw)9`gZ{@4>2nWiOoG>Ct=Z7{ZUq*;-}6T_X%zc)D_YJRVcnNJ&7Oy^A9r%*x5KcxEpRVja1$ye20Q_lF@QxwTg#p=5|9`*|jkuz&)(F<q@2@`^$Vwm>n-3tQVPp}1FP@)c-7%u(?Tj{i?s35MaL@X;sPkZWRA=c3qmmq04o-}M}T+k<!f6CZqN*wjqzuwp#toED#8je<cqanCrL*nJcrf-e)`xfGuE`xo%(m|ibsGbDshFrOkg~qltUc4DJRMn}@`#+!e7-7yxc6QEdE_0DeWSc@oEn~bHsBu<A_%vW|Hn6hy!JZ?lb+L2f1SyY6M1hDdq#B4`hsC0kz>>ZjvX%z)CNi)1L0M3*K#&a4%@#Z>Tk-Ba$fH2oe77d&?ykBGCNNK}oC%f}l<%+6chsx+%}r;~RLenEU(V06#d5CUIV`1CU>XpQxNFt{N*f6pf#)-h7FilJ1gy#ep14v^ICD_%k3mM`+b4zGz$9Ye0F_t+F139=>{3us6>{Trj29_C7@RKV7iH2m{`r3t4-O+lO70?k?q1$86wc*fwkjYTnsr;hEx_>3EKQ{5GaU!bGiG4IS%(B}m3?9e_)IuJyU0&#sMQ#(xBVziM;PhL%bG$FyPwh|v$}+tk>Ze+y~xXY6|~J*3<sQ&xdtWxQ6CtbkaS~%COgh-wZON8T!HAYM?pdBa4wsGPK^3nB<v=Aw$nXL@%pX@|4)C_vaZGhx`nxhR%pr4RhO`#n3%+WSJHGLat;0}$Mc^$^$P$~q-m~vA?4jh%1;Z$`~cweNrorKrbtsOESR0z*^2c<tgr*wkpe2s)fn@ksHLDiZE}A0$;xg6h(x~OmKqhkli3<jybF&QsMf>uo;q$W`7UYeAl)IE6FwR?9B9w+3lv}WiSs+0PjuNmSH<8r&FL|S+pU(l+suHj&Lns-d3_R*_f*6!)<RBFOnE>`Y=yB1#vS!;lS3;AlR&*&07&s6=$kyg@z8w}S6kl%sY32BL+YpCeo?V(7f?&O5pD%4`j#!Yb#-Hp6)eSaC~9<dSCr%+1XEQf0f~Co>;=vaDOs!0F6xQ*af~%BsXngBFL_&)%;|B!PL*n`qLs*7RA4Zq5+ey5HE;~thrbqn+NdVf@K}{?SN{24(>@&r9&a#D&&x_g?U^KdlUF9NlH-k7Sf(hgp@f;fRYEg<vGmSu0hh|k3&z2JXxKv<Z|=ESabKDu3yS>?_$=Kf48+8#j)aioh6=|Uvve(R)E*pp>}}Akm(K*wN_f?Nxm#8gQ!fBC=gC64N{|QuH|sQdA!A-IkC2|dW~9?=QD8!BWa<NF2{%13Q*yYA`ec<87-lZoj~0lPdsvO>v2|B!M&2pF?E$?>9Gu+61=gwn(E6Zej@3;^!#GZ~3rhSzj~iBjfu^Ttg=EQCLJJ6XcVj2q_Bo|eAc(c14z4!MU=z;aVWS=b9N%^+jEjT<_#iU^Twke~Xr+fu5Vu1J+1IefBkl>Q@q;?uTdYh_)FzS@9^P`x(M>nR0<$STw0W65d9r$!9!Q(i-nzL>J_NYNok2K`4n#Lu&lY{K;1ec6S^)$6No(<9<l9y{>Vq*RND4q<3*$JPbgKf9pm``!_1#t-Of5dqs01C&0g&dUuMHyp=gU(C04N-`AcX94-VvODX5EBTlAvkHU!rzuY~|Xgmd$=&UKql7W&`eTMhCJIK`;QL%pMEi)j$hWg9<iPj=oLk_yG!uPxD}&HuCBp9C*1PWu%YbYOsXW&k*arlC?ZtmsZceUZEte$N7^T`M70^j*lS0RW75gj`o>x^TB8%<xHtubhSa+4#qA%AyQZlW!sp+uxUUAsdUu8)q7e26@RN31OFi9{eq%#6>Xw?&&=SXM<j!uz#%JNo0_FZu)q>f@OWyA6;d9E>C{*XE_QEqTogTmaXqy>_<-j-jzIFq`wJNn!6~W9hQ!bC2y=m8FfbJ2EqZw4l|nSE9Xl7V@T%&}Hbj-d0}gHht-59|u{f$56tV!cv&S#SK-E6D@bzonW{0|yNNRK;vxu32aj`T(JROeT&cEo~GvKV;W3=M{o;}zQHEI3W(m^`o81YYP!wFW85Lzgj72Swp^FG@R0U(ZfX?;*iyi9Upz!%YHV7x9q1Qv2&7nYnpolb0StKl_fnl(Y_*V9Yp#F+Lf^GuCqVVO#D3>^T03g>)l?z!S)zr}PNHxw2Z+|pVgOt1_+#@wG#!U-M_)2hfGjU&CMRjQCGRp5OeZ|WmKNBrttb)hF{4enM$$9>bYcs(ZXME>q4t3Cic)fDn_EM9HV1;{;x1FC_*{JaEj$XQWqH&rxfyn&tS5?v_1q%7=sJ;bnJ3zQ=wva?ojK31A3gaDfDO2jSVdcmU~xf2&r0_%6@@GGY<2%}RFaIK13vPd>HjfCI(E63#xk`by(;AVAagE}TuDSq}iFsTz}`y;m{aI+j?dkwkrJjuQch;=mhVKBD0GMl{Me7zZKdTA}7D6oTPAYDob-B=xxRnoIFQ9&8E(R4u(TfooLWY)RTSv>jWa{-WXnm6sJ-%NzE&-o18mK5m~dikJL^`Pch_ZTe;L3?4{ft(PVJ{IA7gBEw0Cl%z5>1WkdX)%ynN5U%*Vspv;IrX{HE6@Hx+O;ij%|u~P#cG40p;U*4J}P{eus9ZScJyI)|6EY>u#0DRW(BG<IG_Cl`%{Xymv-_}`ncLiFs^LK?I?KGRGsj0!I-e4eTmGyplZ+0&j1J8z;Lr5HY~EWGA^NkdvI$09#;(B(AbcQY`Z0F>>`eiV|nRaI=6;#jwGr~Px3II1C}4XcPsccCBAy#TBP(DwcKjTiSBj~ybT7ANu`J<8_X`&f+rad#>(e5TwOTv$d9<JV=<B1<3I0tzF0D!DlC~NA*P{>?+Hygj!)C2Rd6XpC|`v+mlm$Db$rnqR9e|MPO7t>O-1mqSzyk!i;59KOkppM6Z<(+i@Pz~%!~6hHTyNQiCwKQgG{LcXrgdZe|6sN$%FW>69|VP#iXgBro?k_+4*V1m#5oJYvCgvDlM;d@EN`gQCd?2dv88t8O%8#<^(H;7Xfy#Lz#ZK{ztE|r87-00*4C|<owwg1gaJxX)jB4!FdCigzUOIk~fUi(tJU&BE7CRTy1c-7<-nvM)XF*f1fJv`Szw6eI~CF1`ccE(r4U}10lZNZP*-^;#0kP%Ma*V5pT(~!0>=!loD-0t#RJzP{%)@P#w_&0xaO>%D+m`>M<MZYGMfnx!rg+7eKA<t7SNoEOF%ZvO1zSAkSro`hsT`N{keXizdKcKr2TqQ|u$DiKoya5)=A#s5SiEY1@MG3&(A_PS*PmF<>zVO+8~lT5{{dQxX<&*Qy%aS(Cnz5B>E;04|M*9iwFv@ax}GrNHOeawC$F@N~=%s!>24#VEr9?t!@NOFma~zFci|H>RE*yO>pXD_34^T$4;PtK9?*{Q)sFin@V0)r~paQf88=maQ+r_htY_DFagbkeh*r7gvPrP}*>N&zE9U(f;W+$CRHA$dSIpc!A*NI3sAk!(`BDHp>5Qj)*H7x4Af7HQLQO6T*CbikdRpd*I<oH<6XHU}YFyDk(_@DD;76cU=W35C~f+bL9-q*hgOX%=#LK3X6lu1>UEKABy2XS8QzNz*j@$dAyZ0w`{M5;^HrI{<!TBVKH7G`i2phC$G5T{a2jfW`q;D%MoSaC4~3+;4wC24E9)Dc{q4KFg-gUcCZ|A>$^i$&6<Q%IGk}nzc|D->KnHEwT&=T-3%dt{2?kPQ|-QcUwVVM9)#6VFvN-h4@kx@flDVGfLdlzg_1GqYD}($8N1#L78rYVr|gNa=b3M~;l43Ul6qB81%md$L1piZ6?s&FY~qHKOwY~6@O6K_cu#7Qqd6^tsgOlD94!b%1z*N1ty3-l?3e1YX*gZ$g0&{aDZLyBz%X@gh{dT_KZ{woTNWY9ih|R(z^$Pg8k3>okcph{Tr9h}^if8)AO^Z&>;ms&b|lROB+T%6cD=<6iN)u}W8)<j$eh<v>k>WH*G~X~AunDt@}%^G+I>dF?wZb-c17)XP9|Q@JwU;gUhLgEDSowlMLq2Mk$?+<Y<8CXZ;*kjdz=Uw9K=lJyJ%?(``<EEZPYO9O}KRVI>TX=hjU#s*#r`mm8y@a9;x`ia+TP!s{cY;9C8i-;|;OuyDSrK$2o4==-JcEFjXoR)A+81ZHB}6Z@-0rl6uVt<_V^K@tNWH#hvjwXme=J)5?LwvYO+;Z*KcC`krXrz_DtNx3p5)3(2>h)bO;ETPOo36E%Q$A})y4u_%s^VtTV!wxq-X98Z3ho227dDu-oIlP)<Os`6~oHNB2&c1)_f_rSWR7Ckp3+_OMhZzEPf5Uhe2nWNtt2#?mk!WrMT))ZFc86CN`lHe@O&ya<EKGHFy7CiaBr>@n-;qV+$qDAf;?G#X1*h1Pfxei2K6JPEB{3i{yjoT{{1TDC4kaTdB3VvQYpKBSzM9||5?hCX*)6Slz>bD+UJAYwb=qXC|Kbcg$Jj&vuRy;dnrs%2G<rqISQBIh<9TXqHnr~}a=Tb7GG_l06-_1QHf|%8Q{2`mY(x?bhi}=YyNPt3whr6Xb&&3C+W?$ezJruPRqA}N44(50VZMl(G%Mkgu5dctMi?(TVlv{2j#T8SK*5mHWG*9plwjM;SeQP5G3n~kKSX_-+XQH7L6Qsj}S~u_|<(~cFdjRn2IY{&?T3@6$>V~o`bCQ-M^eXPVanDtTbSbT2cFry}l99WYvB}9gErKx7dg7kO{vp8YsF7*yvtd5tF1k4Pr?u)nytcdSDfj^wEj6uG$<(AWqrt2%Q1j4`$bDdIEW`zQcudwwD<n#4K>`&;tZcfO1pm(heFJJ;do}R!X%+YU644qov+WKWy@PYcip75zuGznF?r8pZP^?()<|+UwCBr0v`*RAp27{5-1fa%iTVsQ=g{tSLhowY>HJ{+emyMIBVH6zJ7hE6aL}5QHP&6v1RVA|d*`MTe-p<$;Eofn`Xs6Xu0*N?Q+MpU@_l@E_<qW%PT`82BZ%kz!o=hY`@h{;S<@dqQZ|W=ze@QI=<^st`w4t~4>$+6d?Pld9?kWxN@i1acS`t{q>vrU%W{(drjM51F&MpBesd1oRBj6!uk1HXfsZ3`P4PnM%imByi5jDfxx`Q2|SFw#RX9zD%1&&H0sNIOKvjGd?mt4542Kr=>)s$>jvPi?sjUELBarVGJ_yODw0R(whyU1!K-N$IRA3-A`Tttg5)oY?VaTJAS=A&RreD#A&z5OUSj6BA6@^oGB28C6DQ}y}gA^W6$`#o$qB&AyP&x2Y?z{=rzKp{FE%Y%PE1%oMdfDh~TGEu_lU~EdxKCyZa@Icr!w~nnQ{4`rf-ntnt6}c0G&t?4~j~b(z)`^SJ%-;5NN6}&;yxMfE)Zr@QsgH70*)sc+JBs}%q=%D~5Znmm%^tWK?JTlB2ow|wGjH84l{SKY#png?p}nxtLY8Bahe9n;^BsCXV|v!OIQK6!FtJ1C_iYx3VdFxP8W<#8mexdo<k~gB2aI!1G73SAO0iDD68+k&bSkP)S95~>EZKcUaD-lR^CTSBrmF#7>2sZN%aMzy(^Un9#y)c_<mR%PSRxM!GBplHZf0elTAF$bM;E=e8&fpmg^g=}Jw)#;le?EKt|%^_GdFMvh1ZrTh3_*oa|v>7n4X~XX(AuG+t|(l*~FvRu=JgZ7E<FYXQ0s;$H5P@CiM0y3{+GWU^||nNC3XH_bSh07>J|%uZq@4mk`ZxGr#PgiCKO}?!m&A`K7{{<U=X!tV-i(cp`@o1`{s#G8J8cEALW;OD*ow)<(WU(ah4~b`kA8vQqVaE!v_qxG>wJUIaDBF^=XdexNv^dDub7?DX?_Nsvl3N+O?LAKL>RZer`mFq`_!2`^6N7R@EDCcLD~9h;{Ru|C9RzB1yaWO)TSDCoYW?w`f=UAHWB*ApI$v>TyLlR}nVTj<F~7wZEs-+7)tDht<}LjK=n0`%ZTyt+e`v_rp?GdwUt^cvqk-&(+mKtRGOqYy)e${-cRzBQN`GPh15e7hU;rTA;K!oU36NmmT|A%;}U=`}DwLsbfjg9iYU^54PeR(TSY-t_24(N+33+vc%DJalc?xxEYd1cmOP)6g@{jdBw(0-lIdd2Xzccl@MSu-TaHP1cyyUy%V*3Ac2wl9?4UTuyK@fC<lGQ)y<=aUkQZ-P>5f$EAf9uUn?Cc&u;n2c@tSg;GJ68=-WMzovDHyQ&tqC*B;9z64KAr@$YJ7#7(3E(^&Kic^TZ-o&jIbuop=T!eObe)C4`Y|z=YFY!G;_itdwCU#s;KG%IVE6<Rz->zLz+_!)k+<4aa=T|R?31Vtw^ne<^!fF}m_zw;#DK=M?71a%k^8n5}7pwyt4{pI&Lok2jhm9jDET~o+jg!RBP9f`3mJx_57>fweADv(<yu(x>pkp6<|4zY3Gb3?3lV~4)5FI_ZxcpIRN_4jM)7caolF%uEm7asK;DnD8^t&j1#k&u)iALNC^@AnRwS-DR3xE;Pg)JRPUJf2~+za^2CO%6zSpcy{6#p`bjN!QwmpHvd=K;c4ayvgyv_lK<tgHD97Rr>giG*Ckj4*dx;|}PYl?nP{_tnQn+jZ7lrgK3NHWou`=#fKLbaPZmwH-EW-y;69c-pVgeLhZKB0P%O2&U|=AZN+opG0o}){Zxu?){*b{7rQ{dl-}%DQ8p=#BmV4;RPJFoNEU6RYtyY&AR*YOK2i+`Un&qVzBsHAoz(@XjsV+25=}KdN>zsH;fZzfl@plW9~}9o%V15ZSVeZ$nR<y6VfPlGaZ`t5H`Kdi(>;J$OT}P3@UGXJ?1$%>I?YcrHqRMUxNGAW$rqH!5qbL#GC_Mv-8a{g1UXu2BhhK^*K<;=0HSPOyMX9%qs&bNZ#c+$rnCcd!%fpR|y>2Zh;SqVmrIi&`EF;DnH_x9hkh(5JVvhg7tc(1V1j_el`Dz0QmcG@`RV(9zb27F4!snZ*Nk1r1Uhlp6a<4xsP}@%T@^_){bl>+Qs2X!*7LB7*@Y_h%($aiN+|xxpO>9fA+WOfcuzlqVIGW{1525xFKN6G`ED?y5?WQL=QP)r*{N$s@73CG0k_|Me)wU3eR5Q25zjq3}?jmlwgqiHHEL8bV<M4g@~E<lLQ}P5k+;M=CBJn)k4ntlE+I#eX#|{Xxk&1(bmSmPGpQx7w(TA6r#Ph^AM^9S<^{2o=^~?JJ`a;ntog1sD-1zWqkq&X!Fheb&>tuOO|T}6{-(4NV2Agfs{z+iMXlr<H!e<uVE+yc!6Tv#&!T18uV)=W?8@Z12F)R!Dz))S@m*+{q1&>J3XG1K(X6Msq9J9ZMYXqGJyh(Xx)(pp0qU%;=LcslCS)%op!~Mf54uN0`XusfN_{C#y>m>CX2_(5`Yy@91NtF`)C;Y4l_NfSd)&fgx`<Ks6{M*LUI$sH_s7+C|#aM%xXw=6HSiYlHfo-p}k2k+oTOuJ6=O39}4G=bE!G1?~7Wti8->Q`$A1?1W7u0rE<D}>0c0SwXIucE;<o)OlE3|l}rslT79MBlC)_K{sIX(($z;d07HV&<TVEPGp0P=!=JPuxS-#h<0oPg<wm|QG0QVBdzR^-d)W|bnC@vAbht~E0ik9JkoC;C-?yd4;17H0IJhurz>ztG^D?~{c(^}~cpFn}I+_hi0XS7*e{2Borz$4a?3pk1Ppdir;LMn6Rc959-UTJ0I>P98Z&o4bTJ#F+zQ=G9WDl%v?xE`bi~-Tej3l6mSU658Kv0lGr<|pIm0qGmQ_&u0jCw1_P9nxdZfuaQM<Vm##HK~AfE@=VIKA#{d5AJtd%mVj!0k80*hs?l>`-R51;BYi`S@RLLlsbs**nS+A%N7OW7nBL4y0}r(6;iBlm7i^XdBd-gwRjI^q(CkcEy)kC?9Yjo2);)-EF*!Tk_E-iCat+(JTJArb$x`1*@57CintjKfI`YVk#qFI^AHIrAyH6fKGdp5iv#0Xn4tTX?@I6LkT&c%8aXLnA6?o`il_bT)-JNKb9QB`+PN4HV%=Ctw;ZA;wS5s2+%Xzqq#JIMw&sk=%nd(i4);%l*xIYrMNP{YFAQ%wnt-1V1Y+fno%ca9aq@mLKinEZEuOO6t8zZy*>f&zgDLt0KjKVvT#4vN0-YMj#R^V-&jd&K~qEteY?30yt!`Uz=cgq4#f!$nJr45Iu9woX{P$J+TekVBO{Ay4u%|bSXQ(o6BELO4a4)m7L6#gY^@cxSxaZOIl38N<6Zd8K-`IO_X+4L>;pf%3xQRE%`~uZH0_7a3(aLSIj;JT!0%jS@gxfw@F+`>k`k2-eG7_>hrttp!mBb4P$;22rXG(PluXY7Dana>Vw!Q48GrR6`W@s26UT28PlE&q>Dx2$Pvj!KMxEo<`#TmO<oCuu->iRJ$np7+;`7U|qyzuCAf*|>?fD%DO2+zJQ7K1D#mj9lPIj!+-SEI>m^UK$xQr|Wn<YUZ%!GBOiQZ%qXTy+vD2(flgUd>$-!m|mo~|ckr@;Gkzvi3{!@wl@;~D`CpQqMLMF2MtD|;N?sO=3@7_RjVMC@~3CW1*9QFY`o>v*$Ff+3n!Z&QGm^>#%*%6Qh+tX1%DR`Wn*P%bbw_Z0(k%uYb|RNm<uMoVb?DmwOTi5v@#@<62S*y-_Ry3Aw70JB35S2Di{;W%cf0-el+%Bi0!5CBgR0}i3oc9XLPyKD7vd6=A*UE@x?el5`fZnCc$Vp2*7R=bY6R#7xwXHg9Bq0p5u<*#M;_;rjdmyl+z0RaZc$vhJ0373R&)#KmMURm+ZdnlJhFjAbZSGF>OWP%eB0M4J&N`=Xqdr=6zG~)ZoqjQXSjZdL%I)FlirmELx9U12UIYwAqEn>fR*@je9H*R&fgK+2>4VqB;cXAlMa^Hi+<C%vmX-~2t+qe{a@q=LG{&|DPhbJ5kQILxa(jhABM9_tuoj)=AW#WQ(*?gpJ@lUT`=OgkGGv%q=l4+#v5U`cbf6TuoOMYKoY(>D8eu3?FSUj_sTtj!xaA))e1kMmk(5M<Y(D*jGVFC8Gl*l(a3M3=i!ICv(h!V!3Gyr}(M!-jf5I~TXFGs;TLd*eN$RnHdg@Ra?dUjN@kFx1c8KaibzLuj(=paIhK?ubNv<x{_3qI==Q>W%4?3!K}pR<mwmx<@wttmm85aia~)WAx{NKk6mNy4jzV`<G+>p-Z2oo}Y(Ye8B->E(&a55W?+ruO_a*Gw;9Do2E9E55*<a&O=qyM1sG37>z<?6;NeZv|cU{BNKqSnLEN|E9<2x!O2VuJ<uFPA(gg$$kZ{K#l>0{hoZh6H=@O$wp~XFmvU05nv-$R$t^hFK-bk6ff8-ArPAKs#=`iYVY~>(TE$s0*>hf3&%oJmxm;=C8l1J8vk(Tc3;ODwKrpRynD779{BFih_{P{cRI)OR1LT^V}OcDsj5#-($H6eG;uZRZaw7MS3FyRehklS_FOg;7j+SX$8rPIgcI|c6}7rrl$f(e7`P{pcIXpH^H_A3H4G|8__T`bsa=;uew+yL84Ma|NiJ4%p##zy6WV9Fbp?Sm{=X$pp(~uh>`#oq_1VA|9D`q{h2aoHP<6xhNY%q0S-jIzA;<?1QOZlqONl+<OolumUd4$dlC7mC85k&N9^ft!yK4N}yU+C)BLIpU*g#&!9>Dol8ngR5$-rg-T?b2(1gacfGTwL%TvTK}s6+#MHh_abq{0KvsHOUxU^>l=r&}zBdU)K+t;S#?k0!%#yd)EaalV5ya2>Dbk6MEcIZ#ZjeIJsWx@BGrgR*N-?&8y_RmoJq30^m&k3XfE+{K-BgCVjuwl2dEKMzFMeX$)e;7FS@bf8iZrXJN%)on*Y?G6-1h77@^SvfRE<&O`~Gf-1Z%Xf@cV)#kl2EPTj8m!IR6(k6~OvowbAS?-(4mATwBu`j{V}S`d$P-WyXZ7nL;$yu`%8nag2EY<AEybChz6?S*I7XE@xW~D6lcN{V&{7Q=3??ea1Dj7u&)$cN>lO+h!F|~A8gygkW;6hcbi1s@@6Oj8qWMjiqZAgEF$W#@vYhUp1hNMO*|OFT1qb$DDL1y}c8Mf4NvdJ@DL;kP$WQY-#=2Z@ZEXvBaGhpM3aVQ#Gud`(umy}7DNa#)8psS@iA3*MrMrRjL)~j2>p>>?FNS9JdB*JIr#84<6QM$mH>k;OSL4encP*qxSZ}lZ6FCJbcx}GBm&$;_xY|v~Zh2rt9zY6dDdE#c!l^gmviy}7S15OkH^?14^l+)h%RgP<0J;NQ_C6vo;4e)<Qml4(@s~oyO8z>`ne4B%gum=8&WDMu8z;^L_*Fp-rsH#)V5<V9f~BrvO(+_O@_2G~G-#PMq<8GOLDCvprOTcd9W>BS2yTI0@=1*=5#K-6lpDf2Ljxey7+Q%q)O{u_i^zCHvnAsUMXFIaj8>JlxKld53=iPEf(q!TXy6q-bXbb$Ziu~G-hlC4y@3wifOiVG_LGiT>Wx?I@5qN=1P#PVBHE;7^py*l2uP|7PL<)9<pwuHL;)j{=uL=KpaC%-0N*l1py5{}kj=yfWQhV?W~xw1eOz``Sy?N?pYr^U6V>e8(vCkBn8IG#^$~fjN`t_$mUMM{<MRGMU8AY9e3dnrJV`{>)kTx;=w=tRaMV=B$OJ^64v%!&ArSk@EkM_t(zl7I!AHA7WqJ;MNlU(<jV9=FzKXbKB<hxKOc>EQXb|D>3(ahzpKD?DJQ+$;2Eoe67`DQ|nmsvYgrhQXMJlT*2Ru;Ptf}5xc}6|gIN&(`k+D1LU?GPPjSd_A$zgC2v^s$%MM=Lt#{HFYfoFjLckAyle6fB>G`Dga`9L^xlDz&$IDbDEyTbgOa<*nujyGF`pDdPscGrHU=_Vh7w%}gwnVe0YVWEY1xgYGc@FGK>P6f=#4(sD0aLH$~$`D;Jlx>I`W=o7+vuKHARXy>Y6xnvjrW@a(@Mme6>nTh-<3nKrF}92^&B<hW!7g*uAq}c<<Sq>@%Z5iQsB9_x_mLb=)ZFwrC&2cE^3S6Zs!?Qih(zntBSwS}Cdy-CXeBmMcu=JSwD%3eFPF0t(Zf`<Sq=%ZEhXW^t<vMm1z{3iMPsg)1#6jsX(kpe5m#O32hUC*D88SQ6^)8#d16LBd5LaCHj$p9y%@?`s8M@e4TIL)4yJF!fUOV9pdoqF&hU`w>X5gsO)Z0Ibb#hxAMn+1X&alXXo+i79y~zb4g{c=dntp)IcS3^Of8#Ollz!+1^VTO#~yr~K$7SJDNSopz*n1|-usR@wM;INUxF(HNwNiG9iYHK!D0G4mm_dxKx2Li5cJ~Z;D>?s{9F|EeCc9wfE@SpTO{eeU^?zENvwFlpO(bP6Jg(9wMXkQ)k3IYTNtm!8X}HR=>LckU`Z=3nW$5WRcI^?FVjyt38}WCFX|c4^BsF~9c<S0n~5QB24#Ppi```onN}jEUd<!_`W;sJHQpMv8YV9qCJsk{u-rC$FLV152<ck3)L%(psCpxe0+2?&<D}?3nM-69x*&iH<VLxJ$(I@D`&FXqe6yl42I}VYeGQ>xUU(TaL}BNekPE4%<TJkOTn34=vtrFwKMny^kYf#NkwNg?f-(I4zJJ27KcO8UZ|U3-tZnMfAK-Qg|0Wh9a3N|&cIf(j|BvXv-a3)Ds<tmBp?n6XRhe%>(-cxKd6?pvJ*7^h!$ehjWMlQZTiL}Co2nj+)JtSZ?4Q?(G(GKkMu7%sx*E$y3tXvF!9S*9AG_o7WCV19kwy#yw7$bMEYB|430&JCqglxU7x`_nyk>Q4S#k3NtuQO{Pk_Cj^(}A^zq)uwxR#k?N!+Y`s&-vYJ>Z2TF3_|$pnTbOrAIr&S{3F%{iQC~J}CvSa)hK=!IWk;etb1fmMjcmEL;~wD{)m?ye*5)R`Jia^mvFOySp-PR~*Bp_ARMsbgzS+8ra)~{`SVW(2s#Eu!@%s@{I`gtZE_KDvVocG*b;SV>8|Evh<<|YID}}IyM;4z5~+cyEz}U2sCFds<@;(auHHrRStIgFcoN!0mfr6o4~1f_N)8z-k)1+phljy?e;bpPlAYS(;-a^B9>j={P?3#C;iVYaFRt-B(fncqdeWRnY3<=A~<A{g{9l|paSs#3eJspR8f`u@2x0GxK#hT(IL|r|LH|Ud35DMUJOIdX_Kr2*a4~5F)(CzPD6NraD_lfKqSMH`kfjP-_6tNo_r@7EU497NFo`)3`dpRDKwX<rPsd%0UOiEADs57O5m_~nLW4!xjV;s2lMC3Y8${&Y~R``f*WSJ?~03LYGSL#p;|U5pmwT^V=3V!vk({(yii&T%hM&^F17i|#2;~1wx2j?n(kd>$1$#ixWMx_LMro#-`epv0QP?(aBz6&YH5GCC^QW!n%tV<Xtz7q-A2IZ8FUs*XC9m}0)eGQs?^*AV<Z&Mu5_rHSV}TP2o97XFlRDx;-8|=YM0myVs@d9s^7m)bDz5Zip~B2XlzC+1P1*~t1p2eBKBT<rKhQKW|B5oAm*!?l%?&w=AqZCl7TX3!j;uYUWqo!v?%8z*rz3--m2f=fP_Z5jP(!!kdlDY(B@=Lg+6+M6)fy=fmq11ovc$TrY_Zl=H^a3&=M7a(j#$P=^=&4PzD_=odgulHFOo!j}ZUy*e|dzOaI%|gm$I;-vX}GSiMfNb)s_XB`7O2wQIjpykoa(tVLX5y@m|S>_&WNPhvPf2nKZQK0%bM5A#`)XWdM@wm`GMQp(6t%JMATk}!t`U;Iw<xY;vwxWpufCy>;16*~YSvCxOz6HqrrccXwvc^Zrj+sj!|gjsNAsE@%aJ2<cP5AFmtGiBF<7CEG&DT(|OGx##2){HRx=rowDE7!zwIF@I4)MU)`9Pd9*0aC)Sy-(8y)qi-ZW10>`DKb@t?g;w>ttWm7al%d|W#PF)L<GhlHAHE=p89J)$(C7NUkhh_#bBFs-*1YDX<vSn{}9gj%s#4e&?winlj_I+q5-GE8VXO65quo7O?iQ1MpAC$*s5>!id%{*$+`P2!baIxnULRtV~`n&gKL^-b{a9dfCsSs6=tSun@y1hl$sRZ!qg~@;$%C949U5hqOZ@zV|^SlKQE@=m+yakFd@aSll%s$;0gj$sYPk$Q;7@JaYv1C<|IaR#Kw9n(tpVA&QDab@G1V7#e_{@<c=hZM**A1>^*5rWb-S-;O4A#)&+M6)VSXxbdD9K#py3xo@(Nt2{O!oXjdA+oe5gBRe3LFTO&`#RD;efo_tBugJQ`&qxEbJFad1pVH!V*Zw?+15b*~~RXy<ay_3M>#R_?8f*(UE3#u^kVF7db4T=&7^Uu^~3gOHQf4T^rIq;Ph2iOq2?BcaJmMIG81dPieKA@1rzSI$>gn-CJi=>X3Lz)BuCV}IL{gy243oHTjbUzItR5Fb+FWv{jI$P*CtylD-cj{-F#x~C*D?IBr5diyFi%(#oo*0M7n`4}fRz7E3$qlx#t7TtD<svCo-ur(?*GpwMdx@oO$g?GtOm{}|hs!MmtivtBfFr(BU}&@;^(j=TVRnDjkwcknS0E&%T@i7dz^fs{{~3zgwV{_}>Ex>^_frV@to>Xqo^G#r2+wJUQ=^DKZ%T<{m&6B_K)C2w9vPL(UzKGidI^||Irj`uRnn9=bZrt>-Fu9gjeQhn0CMtlgW$8z+BQp@5h%#s4&Ce45zlFHnDa)lh7N&RX)^mhgk}Kd*J(ond-qyZlpP5+gZysIOolkq7{o#5aGpMQBr{yug3lYHdq21xN{Ah+VXTPBZ;%Fh)FRzP%7~+29PXv~hL;j1T0@U&R|7@{{JlPkUQv}t)^l(eVmk2&fS@l42V25U$OjW8_1wLvbT>Y~%Lzx~58A8}D*mOTdBd_e{Lu@v^;e7IetG=WO;q=tbLDx=b~h{o+WP;=i1ZHlnrO=u*7+I1W8!!^6ytgKW2EN>DqgBv>jZwZOt@FH)N(YfpWHt!EyvfX(3|WF;;wV}Ni&AmC~Rmn`9!BDjy^qQ{jj@YYNlAn!*{O8scnkyxA4y-Y*@>o_{h0<7yBZDVd?rtKYLzpW2odSW{7Af{Wi3UA6Lo?ciN&d1dbH;j*5Yia;H3CnSO(q1|u$Nt`)A<ES^&w{=CTf6Y&)o?8qU$rc9jn;NQEHP>q1?OWEEfO^ru=otB9H%1pctR4skNW<%skGtqO^I`~9~?3di|I2&`-#EsLbtFS%dv7p}y_684hS)MPO6j&~8THxW3>#2T?CUq<s=t9y9m5o~%7u4o|pHowM4ohrHz(VuYiMHSk3(AP(^PHYD5If<|O$;wAE%~kc%40Ik%DMsX4nRmA?_y+_8uPz%{E`H13X1s7Kts;Aj?R96oEOg#lzVjn<QM|l?Mx{vz$~c^^M6y*h}pLnJxX<3Dzb8kS_6?~Xm>?KM2UqwI@NrW>naKuiUJUN0=WXt0^J%SbT}Awo6eg%cF*acfWpBsB$^`7<c8Gd(1Cz(X(E~BakL*A1L@)maX@O@pd4}0fcU|Pc>@4oFhq!{z^nqJ2<jxjge_`>B`?#`=}<s)ARb1@lr052R7!v;f=D!_w7AA>+dtj5H+PL75s+`sn7+0?|FYIxV~#yro1JYl_nl7JvDVE}zd3E@p8b(|+mZ1uS9Ptc+~1A+^)*E#D7VGh+}^Uk_4%FZYyQ46vc{OXW8chrSL(JqTg|QZyHnQKuf~h9dt=INdnGf6%d&T~C3B{>rq3ZwcQMp#$`X}%<pv$=UcSNIU(Z&)*Hh895*xGSBZ*Fg#6*N@G6ViGJO<Atb2Ssg8;LY*jlIjJN1~J$s;0S$3UfmZP&Jt0VbU=Pp$y2lrRiL6w>8r;8T}YM+khRQ_(GBZGC=vtP>m>n^cY1uZAK!Id@D~zMn)zn!7jVp-e=y=+*A=*L`b0EAwfih{nlEa+c)<*w)@N+^1e4iZ@<p<zp>UJK_?(68_1Gzws3-GH=*el6bqm{;~eisv>Np#n5jS?8eYnlLe;BAxFs3onLf>6!Y%`el05RdZ(Q-`Gn`M<IMeYOyFb{iBclru75*!Qs95&M$<xT_$VlkOXtW0JW=Ou{wQ6zx-_DG`|3fK|N5<(i%CL+EfB+y5jb=P-Ai<FLcdkLK^K`wixyBkA!dqtnZnp25t7|@UuDiW@xA%3;T65ri&N6rGSv$Bl_I8f>!M)k)0<67bcE`;bhu!xtkdx8nfoSN<P#zr`5fDU4h2ujsO`qw4HTWDV1}iBm4pdS!Ry8jLcN0S30eT2cb;DGnQTQ4Y&#sl)s#1=tsmtRj)-Y@w446C_WkB>Pqv=Uy8iADe=kv+UE^HRF)dMG8GC6HLrqAbdQHnDfi>Q?Alv%)Dn2OJbHTaFPg+)>eg&2joIO*W15dz4lpwce9%ab&4l}U-{qy=}ufus;c^C+-n+w|x2;lLn^B$8Ot$Q!|o`uIrv_;~7pZZ>bgXf)D13LYR&6VO9kiEyx4A1Gbc2o;W|krNB`z}Mseg0ns{>!YQ!qdi4|mWhi323Q`1Lql>*yDBJ<C@vxqPKb0u;<50UkWdOSnNqV`D&fSl8dizPY8+8=F>#S09vuYEB^{iPT80gc1dT7q21-DQ35@kVdQsDeg4PSX8?>TfV6Y6Ot2Tu{2$Uc4kTXATx3-$Rpu+8{cQV$i6W!jw%2qjyJ#T<KPF+LIlUuWY+~>V{89#7%RkeMcgMsl)krSG2*&7-_pO5=!bLdAm6qKLcT)k8EIlO7|*@~vVz2KcXP~&Xvnu4|CG&EDj@yy|Dv-ef~hYfaCw#pa{m`@Ilb-wA%I^o@)eplx>Ru0EEO(JXyIrS{#=;n3T&G`=bx@Jwm_8%HrayT5sfc(R&+Bh3yU|>98JY-@lQ&?P_xtk|FA@}*46^+?8G)SFJXQFfA(d-8`4#uph>nl@L5a*_51OyWl5DhNR7#0`h1>V^Tb@?e_acO@@j>W{pMF9hyiVBJePQ`=-r?a49f<vL;k`fmT4n(k2RPcnv=Wd*IFkK<JaniYH)+mMu50*ek2sjgF1oH|=jO4C&357DANQLq(z<v^#?*aoSun{~C%S-U^V88<7;X)+}M6j@Epojo5__yFmpb^l>193!w1C<reV@Pp;Z^gs$xzMJK?RPWhY=CoNk^ia8^V79u7~S;Tes{(K8MT?7Mp{70lsH&#Q5H~kBVABL(<nXiU8biYlAZ_z#52+@lJqnHfQ&el2fhd5c_kwr6bmIGF@eYhqJ)fWG9>SDNFf}flZs0y1eKcLQ8EHT_Jk0yrJ4upfkgwgE;0;sfrPYGGHU}-)&^!n0m!(7P(XAbI*6g@Kp>_=0l_k@iw=f_WMyOsM1UZ2X;~K`A^1WrMvtLn@>u`b>Db)rwpu=~_DY698LfUR_{*OP%VTZnqBC8p*u0Bz)h);J5c3V$u;1E)gY?jv^Wfkda$j^3;mW%25OU%mvAh=5xIqkAPzrJLz`=v}Fc1pjc}TK4qz;lrlJQ7JuVbWCre*;xBoY#mjM_{YX@NrO!2<^l5MzDdE<8yjz@tMU5I~~v;}LqJ(5{5HA%YNzM4~q$`dBC^Ei5=%_<tYz*@&1Z$=4=1u&u>ioaqOSkG$~n(Wp&{VN;b7Lp~6VjJEXi`Fwt1f1FJW8X3Hwi5WJZ_3_c3Tne<2*;TU1k$?meifXjdHmYTW*jb@WsKTRTW8`^87y}+AqZ4Kd%4FoBFd!$FQA<dOB_y=qL9i};7ll#_ZakI^-K?mjfHnghSXsdp6%|xTSt%AKAKs~4OFT5a-X+y$=hCRo_Bcjl+J@QC6+=w-N-||O%Zq_SO%!m!rFls$8?2Eq50Zm=pUjtt7*Zn^4j>Ve5DY3Vw#kc35g_dicnNT%<<d6mCLMsmU73yg>5X(e6VFiGZ3Cvq;BGyJNqXyz+S;Wq6oHv)6NaboqfkO0O2e*2&#I^0@~dOI%k8*1Z6&JY#6g6j%tm*>$J3Osnx1B)1V>QmgY1|(*2jAbMI$4kM8%{nZb;u0CMC^c3n~kKM4pJqr71^h!=Oh=s=>%3r9lN*qZP~K0pZ0*D8FI5rMr~17b+&pBQw6_lDEZ7Ns>(XQK`<|zB=2?^k(YqJYT;<?X;PD|7C6NPF|+Tv>PhtvRr5By4=~_mZP$EyXpAZ_N&W&cKysPm0g?qt2cG5z0Z2tw)5<Fj<sve>b=?0ozou~b-P=yTh^4@*)y}$-*3L$w7t{YGiR+iWiGd=yGv%zpUKbmTe+2OTi3QV#@ei&zw3}OW8S>i-8xRT?%9~LrS|&dcFzCYn#<<7>DYB^Yn%VhZJFIVGq*p}{cT=;ZqAv%J*WP%{7=Vh<K9`>XD+AeYRkP%wOK#=Z=B2CvVFQ^x}Gc>XR347_^X`>?9}W`NefOWm%A}`$<N(9pPSRM=2q9=`KxZZThn*Xj9uR`fB(jqx%KneyKHao?2I{U?O1g+opa9VH|JPtJO0nc(j{ZPOjVoaI?Z<r8-D(?b<Ny79_QiUaE|5Z_iVV9%z~{h$42Nw-Wg$$-rwBZdDFeQw%U)*{eN3;UhZG_?rqjqWyae5vh%iQ<@N1m|NfTF^4s#dZQ7ETb+hL0ch;DFs%~ee<M3!|+vtF_hBDM5XbHOS0^2oVTr?S-csf!-&eG|pC|NSg`>;6s#@?AQ_SSaSwf4`fvt8@B#ZOgGRolv!D!7?XSJ3V23Myk1uKk%hUCB)u)8}`&{J$+@uFjM~1ZFTo1R0FQv=(NBPvNxj`X#nrnOm$dN7x`zfGDb=L!l6Z!N{l)so6s&kw{Gs#08iDs6=%Oy^II|03ZM(au^^QkcUJ<i8v0UJPkiY;|meU&x5o0Fcisf6v80Q7=wrb1ZIF_G(iFa(tQ3b@G{MtD%!*o{5OV98i%2}A`uLi_QyeA^bm}u-sdTR54TC#eWK{sgarvVxZ<4g2l0nDq7$>O#vS)Z<P-rpHhj|iU5QNPSmwIi%UT?sFf|l?YvvUmAnY)Ji;xcBZdDOr7{z^@(i3IoR>BkcAuYF$Xac@kN54ZC@R*kx%()=HVHju&(Wov0SV8@gJq(}VtbX{d+J|A2%YHI4;tK+&sv%9o0QOuoD^>z04g5hA-uOnhesky!=^1dz^-V-JzL9M9#FFHWeFYq~Is;rfS%MO%n6HJ#4bVtaTgXI9G-mkI_*O5GKn)^5cLmHMSOeznasiT2<fo=__cs6Kt#n`=H{loMiCJ`ivIfXFBH;b4HQ(9*oDUugtgz&~jfH@HPl{3*Zx+FK(}S2JQ1!F2Nvbs=XTIjoJ|=8Y8!dUy5ute)bIFd%gkXW{(o6@i#v^zmU{U7NT_BW7P<3iN2LS2bdN%-o=K4>*RKT`~F2$YaBw*0ze}L&XUdq0~Q7rx6GFoociZ*M3XVks?0N{Y9l#X)1h<bFVox1l+cFVm&i#b6yeUt7?5+|EOxhbZYR($(+B|ERgV*Mm}tpX1)^#5o(QfFa*6R3s65+}KlT1Nnc*p3wYuO2w`8Hw4b2~M=mzpA4DOm1unwu#Mwfs}&&|B?R{`eCrokiWd;VMB4I%*vBFQoxe3I5P&ZSfM2HZ3n*(!=YR%LKee0jt)Ef&z%;3w?vZ>PKBhu>3$@MlGVRT%Yc>BotDp(@9qyfS3{eZ?H%5Bw!&48Qrfvu`9&b!?A1Wf2J*1iw>niks6;Miqc*Em(x$Uy9^EerAJ}V~U(R}FPMQk>F&F4oG)}6#mjXyl*(Q^mIDG^8`jn6_VxGl}Egiy<MjCI%wq_0z(4<%NVE1h;q5A1KT9QS=ex+)KYRe>Y1WiRwI9HYC6~4078;a|t7~t30$%z27`4G*A1?v)Sc=9*cThgKFWc?frjDQeuwWiENGQ>&tFzYl3U}{ki1uVR71*yeb8<u7ZHkD8Tl#xwvu77`4daHo+4G6WF<he%>L=l8RECkqULZkWw{ud_VED-7j{ki8s3L(!T0o=x7u%K3UR>fZgiEI}i!Qr+lotTb&evLuPqplDC(gDBU4i=$OS{?3tINXsN?)_?9h=Xo|vC`aRI`WF|y55W$&|khg@^n~yuK|%!5(`><di^Zbds@R(gP|{2KMQeCMdSw!w$iIo#mP7q(+%+z`~CR<+XeiTu<U?hl{DIyl1G%LL|(k`@bVN%P72oQG)0DR9`Mne2Du3`=wK64?OQUcCc$w*5n$7JA2zQRM|QNz;2_k#T^b0plj{^dl<Ns40LwN>R`d^KRJrTqaD(vhFI!7d=8gpW1>VEwzHun1hzew;z^rU3$E^~TMF#6M6g5h|1?Z`o(P)#GS*X@QX!JhBO-cPa#s8v{IoXNzw#YE|OG_ruwjXv6Wx`<3OYW7xL;Hj^)(Q&s!Cm8I-w38ihPayfpX($VbS2iC;GgU*{LWY<rOz`0*FsWTzt-6Fbmf*l9EE8AO>K$zDQR!j{9RnG(M80-jMGAp?alHFV1{bOdM-F8#9zA<XXcXAMu_{WQ7$DAnAG^twt4ml{^>4@*Z~0~wAD35<VXyY$?fS;4DIBR04_Bq1P)nn4xb>xy@P6$^mq~EQmRr8Lo2+(tt>*{P@>f-kJS9_<3=mw%aGvvkJjro@6AZ7dqc}oRkoMMb%W`*#6i@PPMwM0{21G-kyr|$gvbI9{dgzsWHUQT6MG13#<P6jQ8kz%;4H(2ldvdGDL*I+g1&%P5c*SY)e;0@*Sw4TVwS^%u$5jPvH4f)OJ}7t&&DM){LnK#2O0^ch*wijIn<ML9EgMpNsLKFu<ajcQWzFWHjsD9DZ(;}IoiOEfHF#jV<7{{n3*(j7kSwgOc>&<uJb<**ngBci$WkjXkj^nQSAS_@wYi^W0g_O=95+WHH!jduTDS5!kU7HJ&r4Asi~~$vR6qG0bOq}snSsK<sXQF3o1uZjWofAf-}*|V@G5YLT##sl1Ol^H@0QgRwRTl#q*A?NAsCLln;X4l@ga7kk`XUqJ$-Va}FM>Z_z|gknW=$9irz9hZd2$zAUM>H`LGzP^tLPKeYbW*-+XfF%l`mLUB^CxMx-?$@rG*;=?P=8P`l0FiO;r<J6Zzw8B);$4jn}%5VfTk5QuZI~7q62W%N?BJnJy7=gJWD6ynry4Z0zcsHD~EUC}N__QTGSg-46^3|v%&#-CfuiXw2L%hu2NhUxOSpK9(Oqw`HRz=N8ho2$BceWyt3nVdb8XX*iJ4Uo2=eb4I3~1g4Vv-(Zm3@ICybZf_L7`<;$U<H<yfW!>x<mx<f~>qW`_USx4SFULRW-s`GtR;U&W_~$Fd}5EdQj0}!AFuWaLUAtT|m>}2q~*CW4x6zFAE{?$iEtIU_{8<sh$_v($+T5GK;OrXf)!jh5%7@|KT;2NT78-8nB)^jg$1k(I(1#3wG_40FMg9wMG01kDj1WmTaY#s)e#)q2XA<T=!QY?&t(@LD2ic867aSqL6*o@XtP;oPvJpw7EKI;%k_<SvL(O9P!huZW}4P9NT-@v84bTh}_3T`ZIYQYMZS9C`OuFu5jTOQridx6qe!UqHhxH#a_znK_QuE^m@HEso=};&>>(nRf`e(IoMxB%CZ4Yc<lx#-C)NE56!jwl8I0mYom;Y?f`4n^}By+X`_*Ij$-u|@T-(Ut{>#gaY@>ecah&?gIzNE7-ms7g1J+*f;fWa;zi7!oy^BsR6zq$WhNXIqw<$-`w-GT`B*vd2rNGXH>kX}&-ak1wc)isCog9bv{-5?WK;0}_(qBz-c_}>Jxd5f>}-*?ZEeOwd<(rAQ1@&n^<&QBPZIjRbDVrl8w?*)30A{Sokzk#<D6k=$fLA^wGXh-Fe2m5ImND+aK1xVp{`<-^1g^}h*AsXg)dqK@k5=s|MMR6K~69WBnwkY++F-h3@51q)Lp?M+C`aLhcR=y6}mg6X5KHw=YJGHs6msd+He-gMvxZZ4ljqJX!&aPtJIXF_C8kapA^$SuJ`>@G^HhR+dr*cTO5N}kcD&tW5wOGo%*a3_Kf!Xq4Jg7sefBL%X~Qwi&fGw(rWVF82d88<0><rV};qYf2BmVbR*SyXa<E-#YA6I*ELUPpMix;=83l|K_}jL1|}|_xpk_5?ky1*8hVC=Y$TfUf{J<?)>uK9s{dE_!t#7?f5eEE!R>-oEyFl8K8|ZO_=1Py;~GbiB&W0iW)AezhtW3BUUar)-`7b;N{Yg}-%~G5cKZwNPcdAwmrk_xmpg~QCZmLa9<dhz#u)V@`0T2c;sssKCL&YNzh6T0`ysrYn^bY2yJ;X)7HO)IU{uhJ1#5@8hh+L8-c;yXbIB7#9#gwc<Y9=3)!YG+&i~;tlBxTkxM<^ul)b?dUZpj$@ex*Lh<rCt#+R6?s9>SaNXah?&_0@p-7lQR?@@+yl6tm1qIOt>(eb40g-sFWN;QwZbpBLC4`VKKi>yhBCE+?6!>dWo8Ck3-mT7Y_msg<6Xkw-xSHNS;ur2B#(u=<wdcszw>pn7%7+L_b5En~j+U(~!qx@>_4@#Q_TLui)c?6K{S8$5Y)D>jcsSHg!ZZPq|=F(oQ>0;qH)pp1?ZC(a`$u`L3d;V0~7#Jv-5d0A*MKy|7WGWdD$o*R~XuY?GCm_5`2GXJ|9ElPnt{yn45wN(Djpz|712I}BhI}+cWj*pd2-lvn0p!daAcyLHeNOU%koGe$3WGyM`-`b8F`T=|ooP51I9G+vt<{Zvs8walg3P~k$}{wp4tBvSFR#xow{HXSI&5&}sWPOdsA|84{#JF68OZ^pm{+73S>1f{WnWY*6>e(iN9NZFf~1TJ(fuzzy|k(dJH7_jolFNpoGI;O%ia~9n-Y+jZbyUsXDG#7Qb#-u0U|uxyCG?V4VM0zin_p;k<p$rO!eSVqe8o>0N6x-=7~-vAQ=bH%uF{qA?-3-PXfXVkw2ZXR~;8G<7B0IaQkaX{i428xLZ7=1Th}Ya7(2N|AHFp+Os(jcH=CaG0>4nR55?nKAk>%2QCrpT1#%xPzJm~BQR>C)wS=Lv6j~>q7=a5>_8vJMc5tMe#|zpj_CYJTlngySIGk*wf1ySSwMoC&r5B8V*Nz<<khg9?z;j%$MUS4KXYj#*wCtmx>zoXG#UsQN;fXiE5J{es*P?>L!zQOtL&okM1hvq(FY);6=>p$y6Gg;*<o8_7$eY04G>8v-_<sl7$~t_wfdSLV9->fl&?=6EoE6W*r(2?-t_(ES+YAdrewF`Xqw#1Su3tMPtDjKbeO(tyF6c{$6MwBuP0~CMgw4VJNjsTT<QZbW9v!j)jScORC0l%9P0@exQeN@yX?-K`p%_cg_0_GpAQ-{=QGtbylJS05Rka)=t09AN>)$KTWr$|OV`nCjMp!`BmuFNlu<wx<Vi2P6{NCydxoxM6pR-4Abj83?%N*mUoNW17Hc$CmC84gjZBc1IiLUP`Tcv5UgYlt)eU$H8q2B5#v~yQ6LRo(-XITYi|uhcWWJ5nzc>Xt#Au8_F$o9}Lku?A-mz;_wZzj6k=;Ynn9)}g=|g)$FRIYq9Vqyr&W8A~6O9p9d}3bwKke=m*U1L;tnsgm%KI8-$H<*lj4+LJM_A5IUQ)-p<fp<;G)AD)j=0uV4-AUrLpm@GPSF;{fhU>{6T_#V^t4(AMYzSC;B~~iu|;hw<Rz|$0hpOxl$evM+WgHmc;L|A+SzpYITelw8RW&D<-?g=CyD(0(OpSYawY9c0xd8b4oJ~Q?57dxxD+*yX%|ABpt*|dR-N024nYYhm;^Vm+<R-)22kDmOG^rr%U8Ec@B;W2a}uH3;I!fg=}P&D@hP^!d!TyR=qoCvL@7VAB0}nS3Vz#|d3@AF7~dvXII7hM*u_DB0xT&s8-IOTz7Gy_mGkB_*&cEKgjG{q>@EVHB`WO=lL8k?@N#%re!E!?M%?onMJcQ1clY>;6h30cREB3d+L0<lRQGd|!FBy==^;~Y?g8cG0RFmk?%?=_Bs$POE}pXgoU*E>kSe79AyO$R{Or1HyNYI=58oA`LO|zk5+s6bwU^`>cB8nZ8Op{0eqM02qLp6IVY8y~h=c|kJ}BhmujxUn>s?Mbx}A{!uc0WBkQ?l|15H+(&U>Mg(6P|Qz0LMVfz6L1bzuhkebxvJgi#+*$ugWt5(fL#2#kEk`Azrx!9#P|1tEXD5p{HQ+`5|5tl`WL(3uDjFUq>!vO8dpi^R1pTHLa18iJ)&x=l~Fz5)^JGhFVTSsJi7lE0Gd9a1AL?U(a8_=ziwUu=M)_qoZ>svQVG0XiW!SblHVV#MYM!vIHDa>3as(wQ{<s~w8@WJr6O>fUfMJYsP;<U66otmggJ{SDMU+wuJjdLn$rIaa^T=Q^Mvo6NQmeZMn-FyE_xl(2m>4&zs3@TR6H1*qs=i<*i9;DA*6njBLVS0PIb-?Mh+`0Ik?wV9H#m)IQM>qpzCY`iH7<V~VWfln2&t|(tg7C=&9ARrI_B2TGuFiI51LI}O%k<A3kTuj8Z`F^P$^ONMo2jSDZBhPRW@4Orna&oQX&J~jf6QA~_6w;eVf}#bWsB01JQ5(HZDa0<OsJ8&N(}}<qAlMXqy_|YUTj`F&C7{8VVk}UsxW51Wpg5z(vFW~t&>T^w2W;@1Ro-R7SZKhG7($HL*?KPlA!nJ$(26^mr(j50MyPqdKe$$(8B}<IaGP77&h5C$FwmbPdN;ROK39<N7^qHGJfuSBd4QAh%U)c&VP0+cok%g?Ir)#8uphsE(jZ<Gy%RjB#xy3bV6FIk$~T$YBN>%G*u|6Lgn0~#sQ9W|nvt-zo@!c-@Mopk;6de*F@g|g;a14xW%^Z=BZsHcF{^s|^SRAPtt<C|S(yqS3={}vAyMxj^dTBeOzkt?XFK$$Wy>-S%3vm?5<bGEFf0rOyYz(p>s?M*U1jj_`MVsmrJ`FUraXdef^;IQ{C4;V8FSb?JRfk}N&-qOol%;-I@g;m4g5VFItE;EhM}q(+gB_WjRwYNfqK60YV@B7<VnJ%p})L;*T<q{lL=%nkN!Yq2hNg4ul&Hcp9SRR+WV=1>!$*1H|qZ*0FWM-c&b~J@pxDtaw;at?o@NpZ2P#aFjDMEqRfbM9T~Y+1sM)G7H`PP+gH0pSh9QzO!JgMvM%Z@ME>s59~L#I#O~a#3fJ<9iaLbc(E;~CiGwS&76sOH#F+Gm7JK9wX_?+ZB?CU*3xQajDNVQpVFUR;C5lSRbWBgm2?+7fz$M=Nge+a=LCcWP<AsLB57(9LqAV_s2L5G*YEE?%r4cgrOBx6gbG{p#GSbHZSHqemQ~thVuVYP>jD8Kq;QbMd7Av-gAvL;_3H^8)toKxM4CDvu^3#5?ou8H2yh|(4nG=>BYMBx*NMI2qdN!uHgvtilW&s$CGrLcRhNhoA)_9(J2DA}9<xtA293aiXqHeP?4r(_{Nn)4a9lofifXm<RkVG{)(t!S($iG4fd~D({ilYczd4@iCgo_o3QQ+F009?d1Z2$1uNFMcMOC&eolI>)3^hf()QF^;Ys)X5uwvsZ3Y#}Wy>1Ot{vS$S-nd}_!l~Vvd>B(8}Hi-q18MpkwiUqSAxaXD%7=8f_0D$~Y^+S*LqYSJ>SN=cP#m$_sH2}e>2K(qlV4gEPLhJpt;(=yNPq&E&6&JX(R;MH=R9Qm}vTB&2#HgqbAboM=Mj)0LNSfS=OE>zm;Cb&U*5R&3^Z+#e!%D&d$*q&N+%7eMzu49S3Rlzf=UJ@%rOOk`gqr`AhBaC0`Z`iE6n~h#RSExP{lTixN`H4kJ<uBwK(3<zD7yZ&MwsxM18QFJp;4!wx1H2fChB|?Kp!(vZ-qU*&K9uhvl&|z!fuS521)qvCqjJvhGLw^5jy1PLPWd(5S5o=^%kJVCo7=@U4d|29#{Zs&lzzgmHDm!l*vabVRa;X*FrsJdpH2^9K*HMzv!ohEAloc=weeCFnF^FDntHS)e+Lc&9@l?3r0?=MJOUoWa0d8&4UhWNoqc_LtDjYbReb`e`zCN%{=NBm;L{2bgiDJcib_}e`PY%o?7w~9%rB?40r?8uqDj6kcJ1VKm@8>sm61XH;*yU!U3Vb<i;UMfIIN>(zc+rsDn+sPjS#Y?&BzjKS~HzHSWz}a-?KFHAf3gz2)m%+<Hu!0+|UpdBjnT*Ac^WR5LwA-}5s4Wk|0E=p|<`0zwkA+ZVqUZ<1*curn@Q5Y~0<&yLwq8J&8Tz-Vtl%}?<fqCx2DFHXW}qB>(4nrM0~gyMD5;cg8%X=S<$Cy&Fq3JLWmZyG<wY1ba>M<QOYf(z%P&_#~&%oe)BGYyQbPB;q2#g`Y#V5{H#0y_dpTQv^Y+#SLmJLObGMOTsH8oK&jm*s$N;JwNyw{SPnBt*|$$a<3Q*P%`jlOm2I5E&7tBVi!n#B}@@zm-LTet!yut!hF~7*8SuOULM_f+$K0`M8jsZICzvCqk1fzL`Z~Z!)_O881h9;$%Wiy#bo>FLDuTjNbxKDMxG3FWc;+m;GnePu2kTWdwlGaF_ZyfW3h*&+pFI?1LUqUQ4xokZT$=>L+X4;LFyKNk5e(d2llH&rdamoh??I8*_9=a8S>_48G6$sdsojo-lKMb?$l)xF<-u4m&BZrmnl0uJ_Wq&L9Z`BNqj2Uv%rT(V1JpTCd9WXY(YTR<yp-=8ij_9d`-9h;@1e8`~x(dWFc1F3z}Y>8PqQlN#~(F;&j+>x)f#GX{^}OF2=P1^6zJ8q4Hl1B%V$wm|yo{diMMmIx4Mtk<hX9}o(EQ+AZ%w27E>C{Jk@K9bq)a)l#156<wV5<}1pw2)rnFYn0yFwo(;7E~{1p=6vGHh!VA+m7=yr?m9J)Y1S@lbERFTq4aId=>t0(P=a1-`|tU%95r1CCL4$NfihV%vsoDh1Z~Ii4P#uU(}dtzQa#C{{)EC>f%^D_w0OH_E)TP-H5ZG+f7E7n_W-GhZrdFJS`1!8iJF(EN-!H2|b@ZzIsy41AcWw20&FW$nuCr8%0qn3%qhLwxJJdjeIzQNyXQJ@XEF46iWPB8zkxAOa9_do94C@G87Qo0`)IxpoFCqJnCy}k)R*mfXBfuiV!*|5iJF%i82R>ZS%}1;AEbqVr4Ar<S^*|#Z|6eQDe`_cT=8!^!TSimFwf2Em@~S3#x^fqbFuTdhECy2e#GYX-D{7{1NOZa(jJsEtm-w$d(lm5n{jHH9vJi?V*Cn#|l)jwiEzEBvXEoT{qyY&Y&iEP!hakM8k$jc|?=QTjf$;m#lTX(DqqIGaBsJJuK)oa`9hZ8z2BmL2ksdD5NNQJLZE;)D^XYoA|lX=MpC(ADTa#%u6X64nJ`f9;==ea!fW;fX3luq1wEVT?z~?-J`I)HjE`L6UCBsxhVM6?UOC^&G>wCfk`(eim?U9{O}J48p%w<@6L6Sm6gWa?Ug}K8vv95--G9UC$&20#*u=L0z5NXMlCLxaYoXpI}T}ZYP*#>e-4Upg1LET`y`o@5T|{HcM(oEr!ycO$T)YjHzNoZh3Aqm<kTW`Px;)i*6nsaf_OsiuC5LYup;!3P?o-V@-03)tKRDLNx7cgTC#)S|AI<))W<a`lu9Lm&NN1$xcI#gjC1H0V$-}p6Lax2(*NZJaO3jhh`cG;_0#2A^#;@2jUIrut(RO&`fH(Mf)vZ)z-!uW%|WCq<$oJDPX4|yY04VMvLgk$d9395kN(7=Q9Dk>fQw@EL3<w}o@C>r8fB00vWUzY9VyOJA%1D3$>OG6zh5>{>wUi3>-Vcy8rl%0hgGqW6%wby*$A~)>@WKO5|?S8rCvXM3#Td*Z%yfqhLDz|(-9Ow_Ow*os=wW6$Eh}Irs__U^r|gJOOvjq@tchG4>a$ZrIz^}+7nh9Z&v2=Ir5M$Z+}%Z0&)$8TuTBq52v>%Hb_i&<!wq+p+B`%Dpeikvak(36Oa-Yc*5l&#wLl@N=ei27<(9h$q-Cq(QFmrz;vYRYR#w+9E0m~L*o_>O%97S9uNR&p2)S>63zI_HnPaw5;?%ydAQmEV(0;=>`b9i&w&KE-G#5fm)u49Ey~1#=>|znCXBVK96I;9E@F!Id*lNB!D=q*Xwdeow@1x}ht=w~+HK+P!BP{I3ra%9w*6xGSQh1@AByT`pL^vaMiY~qZ=lm*kQms(RcbuE>ZK1-nv*o+p{oiD=_(rNHOSh4bs|sc6aZ9$)J8P#{ip;e82-)wghK2`?oUkPRtcm9@<gQ2Hq-a`5IH{i&Bhf+$J6-+1us8h06Bm!f?%FH-54>`6KFsjgc!@qfvYulfB>-Lr8&N*1LFS*#(5H_GmY9RL7!zRI=ToAv@zHQ;^V6WjRMc4_+K+KHz*I_X*<Vc2irq|KElMZQ#x_DEu4S^tqSU^pDfv+U)fvdfZg#QVjaLDftVoBEQ{)kAtG>_=VV<ITUj7fc-RX);PUZ+@r9f>5R83a1qyOZZ8n_LWQ`OW;R6W0e~b^Uy7OkHdOHU93cTbgj1@6y@*!O4thb_WazfSYP(`37E1J9<Uv};6T6CGxi%|<d$5zFdzHwu;N<fGdepJ&}%3YZR^-~m2BR_toUEWFrhvt&_0`c;&Qd0hxDgL|ly$yx`Q`SjW9U$t366p6cB)kSN{fD|^q(5p2+wa)Rk<GG^-Ntj5oZ;zA43S6XJ0RHX!{6H_DJJ>wH9Hl%yjRLi#$FuPzbk|V6Dbc<Oo`%mT;&jAW92B^Xyxz$rj(tPBaOB$k3*n8kE58|!#AQ@#9}vA3ndq$rvY+QZ1*3BwOQmK8BF{p9rhoYwL+6@$5EodihEb2k2n~zF;j68V>TvEh45Qv)en?Aavry_Xd^zXc;E!H>ZMx^+Ynr`a<RE_tNc9LCDSuWq}Ykqf5U+=i1YUyIqd!RrXcWr=%ujnxnCQsx8a!NxXVxu^U?hD@o`t2o}D`xF5*8B_I)FMjVh*devb3B%Mv9DY&+j7e14WutRnAgyV+~509nhS8KUfYowXPpw#C7B5tmb+jcEb|fD%lpe|gcY;i;M!)qs3aJW(v&?e|!dK5xr3hp*cg43>v=XRu~+cEz|Js5X)2)WjmrIKv+6ABV=^8QEy478$@kl1a^m)<m+Ol*GFm2iPkw(Tt8H&*9s(hZbTHcuAXf=}&Zl7bw#!fG+B+o}p`>7E^=87L?pI%^4%uEt)A#EPD^)#m12shmXYzQI$V?U@EUi1r1f$GAeHF5`pGXh|-du+Br~@T_31TQTMaiAW_#dZOJQhGV?`6JsEAcO?pPU_&M3>tc_t;6bl-pt1e2ba=415)m#qZy^kihu;3ycj}#ALM#8Jf=@M@r$=isbX-4w+LVgq^YO*?luZEtJlHvh#!JKY7328gCWSx~__QwQgd+v>AlNDpvCLQ1$TYe5*>-QW&q>~0rQYH{dY$=v1(sKbFDl(l&`4xFv5z3$=hmhv(b7|-5&9KsRcLl|Py%+~d>fu#-;AuTG4{_Cx*sMn<4u|2bBhlty67&I^lR-mcloJ4>O8Tf<&EHRce!gw9`V7&Wo%ecV-f)V35uuD5MNY1g^6f%mT_pfC6rwn?9c=AjCg&0|8{c1zaWjfc#vFr6zD&J>uL9Rz;n4ta^Di2aEXJ2f-5_!A-az%=N&E&%_XulxD+qgL(aaRyKZOv@G><0Kn1u=F1>VMEPEf`hjvZw-$6$H@_8Xop;<&$RFC7T|(W(@%2m`SBtRhVl3MwZU$yAII`DMYOYiWh~U%@<dO;BNZb6?lsp=spOZ%A~#>6$6UDmkpzISL9*ivn}@HX3WuD*=ir_Ae34uGUB&G3RlSjAQ?cJWPES(Uh@ou<igvsF|Uay$sj{6*xb#H5nk4Lms=lLj7)fLAs&*oN2j>%Y&EX|KZuv4Q=pAsw?<?EG|5WJrXpC*@8p*K=0_DB`oaJ`J12Oz4rK+SP$;90ffuwMM3%Xj*xy1`MiYdrAzfoH2Xw(DZkCeAVUpv$7+Foi-dtp)16m-rrHJlkZ2sbkP(*LSZj+Oa1>{{_AhF@0M@i=K~zN0hy}F7wG&G1tgFO@p1am6vA9zu^cPh59H0MhZASd&{7?tgx8T!ejNDbrvG^K$Nh@lq-duqpFLa!U<@X39)m^b=C|8SqZEA2btG}cHPNjC%gxTgyZiz!SVws;bY<8qJzm)9UyrTy!iC(&JGAUnxD*lC#<3DAt*y=OCaW*Xt@QU+cyHeS|=#||fRm{T{PMmHvqsrJBPIdU%!BAlkhUpu1=~SxSWV&h5u>&w?A^Hhs{4K7Y1#&;5a_!I$FrvceIA_2VDM?X0om#{=(94cO?1D!s&vgrHNGLnQ$WA8=56j?KFrkS4MXG`lEI`V-KuAQ_l&5e#e4m_Pj<m9ohhTeU9^wj8F&Yw1=F2~%Cpdsi4klCCZEKPQTvB%dTPjM!C(3QE9rz`u$?$={vCHg4DS#ncYg^z6ZI-E{RKFJ?iZT<9^|r2#Lq4WG^48dVM{OHgmN=suXW1uG_m1Tj9=(}c93b#bSpr5GyG9dtB$F9D4zbAFIHIHumqh;W5+SRim_BkCxj>1N^rmLR8X0=oHQyFHH=gGn9Z-CWwWs}OMoQ#M6xk$z)GLv6T-X8R5ZRTAq#?wD3vvR_R2hyToj?+*Mg|8H_qD0dFYsbgy)kT*f0yZH{U-9X-+qWA|LBeg*A5&-h^}o4jEnt@;M&pTK8Uu~{4Uo;bHYap)1~zADF`tR)F$PQ;8x#MDWh|uKmc~0Ng76appN8b>T^5A4*Nx*Zq*@Mou+SVv;O`S)bL%uV?igIiMV-sJG!puJq#N3xWvzPN}~wz{h&>e@WWFo!%k^Zx=RK%&B36hB?^Vs#t+A8rpqNaYl;@dX(^tF9qNB~)U^Y)NT$=?H5b9SzLkeQTF8Kl-NS@>_$%+gw}!xS(_v!Pd}P!*(Pi2qa}a~_e|!1dbcIR71*x@%?uECk!eL4$A}SV-tVsVwc;{_e!Ci<-!+wqmyfwo^X!Yb0Oy=>=m<6YF`8%T<Y-)it7@YCVjO_K`u>;A6*g3dd;>sGPHKm`>RY{cVXF$Ut1=+VkY+hH{e(}uT{GT09^bk`CN)b&VER-i;8(Brgb$IlSfB|Jf?-B-iyYe;t?~5hvh(^#zgBn5}sms2B<(L!LNQR|?Uk&bHOSM9ket4pTu*sq$AHbkBl#a0LBeb2XoqfR6$8GrC>JDb*Uo0PUaj1Ywv&?-sKpkEcg01QfL~i}@k@1|ne7X?K(J~F0XPm$yS+L>M^sv|@OS>by3q;Cvi6S>o6rB&OtC5*gDU{ZAfmqw!Ji2iC`HCdC;!z^`0#GV~3hvH&Ok{4%n#3_vjpDiIw4)##??5wJ7jauM+%D)n-#C&kwa8=m7nGRSPTpLscH(_FZm~e6{!?g78Je<Yc7|haZ_6cb)AFRqCgt9hbIXMI<=o{Qh)rL0i&b;j(4=2849?||BLO+rs-BLZr`+IdD3>iU8#*r$%HPEs14>b#Z5bx+Q38v5vM(78=H_Ed=uQd;pCz-r1+wN~GAC(@0a3=EqMqYhYGXo`10^^J4Bv|;am{&z83wJy>D8j=8xtue1gty24iRq;Ivg#F_r_bVIKF4FnSC`bpj0yPh_*p(e`oM0iH$tP^tSQ<I&$S9Fm;@eJXAT##Czrq;zTNS@v{5NLRDH_o_=j8MEr5rpkrRy#4)jAJt?zJ5u5?bANjhDk<mbtGC_Hqq6Fp0TZ-C<sndZFLd}Hv_u3|*D42qVXpCO${TJS!6!nfBbp)~cVn(+y^%NQ`W_4_e6z1vE5{<sY$pbRosvUy40Q%@<)**(dCH5KltMKifyTtzk6`(e_z86rK@SN`eWdo`KedyUcZ;;cH@a7$N?01IOv7Gt7zXmp1p0;P@SMP|_GwDaMBV^B=doB{znF}C+;KS&PF|j|hO|Xw`Tf9)Y63$PW$Tc#T9i`wvhZ;gmZtQ|QOxez|V2sopg{D0dEJznnc7^HiHV4*CF#gaKs}j&O8o&a~JS!07N*@+h>G*G8usceHJ|VOHM*Tj(1)F1Q=I8jrVQ$IOOYVy3$}iMPG82=QMlAJ_=g6p9C<aftZ@dYr*MENM`(L_7_{F3!YvAMsjVqg{A1rtJ5r^1p?=LVDOnlYe&K}ndNL^(fjqh-o^G<L9STLK=-{^|StbU6vZc{aTfs`vOl9Tc~tEqC~4_r<&w#UM<c7U(nqGgAuz-)5CAQDB20z9pj3eKRFv1zz0@t^Hst0`03?(d5YL1t@Z&N;YcLW<Cyn8&NyvR=kCK<(dF2y)VZwQk#asgEj-q7jto;F)8UUhb{+7+gK4N;(KyJvu81bJsF73oh}qQgO6tdt<eo^@}awf!q<s9Q-C@kcm$~J~e7T+qr=@TJuJ!SY_d1=q}`}6!x#T+!~=Clf&}qrjNHcQJ8D*V{nO?2rq!Hs3zMKC)wvtc(LLXZ6!{5>BKnMg$1_G%BIurc*-$_rwj#M5bubzR76R+<`HFQBdncl7I%^_<n@hTqx^yR6-f6@0NRtzL*l>qra`Loz8l}ujvYBxPlSFm18K`fd>^kGT`PJ}#8S3jhkn^oF;0Y}O1UqHOFNj#f>U+D{Pcf-2Mil*=V-+aFaE&V$>`W$q8b|0GbzJ-we6p4KO{W&)V<^9IsoBhp@M@CfMLMyg<K-YZcs#}+2wcM{cXY4x*$O%`i@IWsahGVeYXx|oO~#pk~7kW3eobWDd+d0e^4QkF~4B)+dfl?Twy~x0So7fhXH?KsP!VGr!)ySS6x(<f$G#qpDwo`#rN<7MqLq<>wCwS?vY@gQvkTDZ>WwxsQ&^@6a)gGze+I!0xqG73DyQ&M>yW%BD24eU8H?7Am-}#_c%HY4DC<4G<%+q*}T2qx&oMPkUN<-%$CT3(wj~%c<daiB2#`KKQ4eR3M|XVBco!SyB!g@HM%Mf*5y4*oLMrK(v}WPt;MfPk8!Jvk?_{6aXSy%^qv!64f?F5DEfc-(q!Y^O6b;{NU!HjoHZ+hxR>0)TZ@S?nFlSTm^Yr73g9<Sw1a5@w3GsF2Oc<KfHQ!g9?(W0P6pCO;*Ypg`6l5(BBTYXPOg=+Y8WpzQJKz$>({xo6;fX}SkD2lOW+4aZZTc;C3?JB1=d5+X(ZdTkqlb#yibk@4GhWpP})QX{I*$+!*nfFza3|=`<`q{-FcLrc&orB;OP}3s9T=^tb~FL?cLl@bz;YSTXnc4{F>FU{92Rd7*~B7<rAM%c#ks-jXBDIrgqlxh;=O<O%NPbtUlpL8I;_Jx)6zD<u|*hHug#VPsxUf;h`^cLMaw`J=!}dO4GtfRt|HVmnaT--R=FKz@k%QyqPK?Y6;my;=7B$77}Z6@*{Cow+SwwoSXG#0aKsUZ_auL0opp89QFeO??rwZ$vUnQ(MdJQ`$rBM;XYMeU>778mUNHtE*l-;<Dt>HW%E5UoKFtmv9fJOP<bN<*HD&(iI^aYL@DuK!sL&+g#AN0nNb8r5@@mb^m|=#q~M7+=I=5F?BuFUn1~K)_+Y*p;#TDA083X>JTh7}$j(YG?c`}xb{t<cRVw5}2sgVzB0?vK<Xwv+&xL}6M9n-foy0Dq1N?}kk%N|a?7Ou(l^xN%^?d;1VzVQz!!!ct4Ur*~O!E>Kx~w>WMC}!Z5xdw*8rmu8eLmpXI8<zT#-%u_Z>1Q{4VM00`&d3p^nyb^fcZ<1dz!AAJv~63hjuERE>px^RRcRDU}7=}xDK-BKtDj@TqSFEvdVQ73|ou{*HY*x-ik*b7qLV7_z4pLBnc=($q1SBu6OOJ(>T37O@>GTj!jXY2~Ai=wzxN0HwHUI7MB2WS$~Te#@0Bo@=63OPB6>h-=q|!Rzm?c;sXlwA7Yo3`n4!cz98r8@plLK;?0@Ep|njY2)xXi6VI|<$BH2HZP{lh_&J?L+YnMFlmz5}z4cLak`5n>rE<i29m0-qj51F&S-EXMVJMV#?VjYNc{E`{$y<}tBW6|+meAvLpYwA;GqjFDPA*w7O;Lp(BzMJ-T`H~arDYJG38c0c`up*3>hf&qnKb+(9d=kPekQR*Em%Y1c}63)*1e0V1O*;V;9%*tqrGrGIS^VREm*)gNS_@oZKT8s@feT98a~7m550B$6u#bu%KekfPe1~yB7I9M*LJy&wTg0otoH<H=U;pC3ZE<Ue3~j{6Cd@`6xQFq?jTpPMuEi$_;iDe27U^ok@Ey3`g9kCSW1<Ls$x+L)pznnZLc5Z;86T!$?p2GYz2Odg%rceS}SyFQ*cNY?M^vC#DEed)|_YK+UU>3@Yx32`>0W<qluqL9j|#F>liF?!Z-7A{WOchu#8PHSFLc8S>8<rg{#2q&Q3hJ3G^epAQ{RqFCd3LfO}AB^6AO=)4<D0gLhIzZeW$LZ9KgmXiiy^togICty<%l`lf+E1_T<xPSEG5uW7I)qPSsf?t}pEGg&6&`Xjl(#t*C5k0x}=-C}Lf6bPKF2zqu>jSs6VnpeO5ZFw40HWbFMK!#5*UgO|}wj?*I(TQ(W-~m=s8Rc9kjCE~aB;K0O)25%{lOH9iPS%p&;IpolI_6QeSW~CZ4*b)ZFwCU4Cqui@Y|lN+uN}Z@YJ<8)&ijw!H64T#7xqZh=?<09W+T);Xm9)(+{gK4eoEwN`Ep8S?}^B4*&ST?Vk_!uJY^nGF#gcHFfd$vn{?}EH=7@tGHBD6Dt`+2bpbX2;1f`w?}3<zzS&>V=XkWfu|WzU88uCi?aj>LUX#=Nh7E=P0Q8d}viT!6QC;IzoXDdl^XW_?<gY(~!t@V2xuBS6xUDz(-zGZ#O(B4FUUwu^3#X6qKF*U=LB2!OYFb)?33VpO&AjdhEzm&e^9J5bIDLR?k&}+VAsHI>{9x&tl=%Rn;n~a}YCev?#^owd&02ZEU8|0y#xd@Zrys$Sgjh3<g5AX?N*6rN(nYTgQ(uHc(n15k=Q37Z;KC3cz?6y8Th~0@TqA`l7B*%AftlUpP=Foh2C%W^n14u|=fO$eE`-$XJ2D|DeIGA~YY3U&RF$hMIjZhx8aKGI(@vY`c+f@6av?)3JFaQocH9OdyZ)VO%LEg^@Wy*K<U=faGw%2wfP9D269Qe<>L58QN(+G{1nDyN*=-nqeA_pjQj6T_oS<1@pm5@1COsylImduckr$`pK#Y*H6`NK893^Q)AG(7!2U+ih{tCGgJyk`O?fh8z+$H0k22Kx%IL}Zk5>7KBnZ?bxlR1mAMn{989i`xUvI`+7($q4UG-`MDe1IoYefd1&skX8{fPL8B#;TdFT>wku&Q$aDR>_UDk0K+2qdWi3z|fKuvsb$zj8y56fS0ZMBY=cdzei)A&nxsS0_rBwM7#i&lKeopqU7YES%}HKlZ{&ASR_GQfW~_t^AsAmW2kJw6915f0Vlw4$q8U#84G$C2H(~$`msZqv}OD1uOZ=d$F-@#Df=2A)6{_26nHJ}jW3XeJ#)EILz)d^gy}B{RT$G(ibL-|D)P89H^cUPvFKq<J|EFSOJyi@vKPDVW196VUP%7<UK?qJ+8V7y&;)R&cc~!*hPhFjBvXwM_nM`EGf*)bOml}%C7w|bWWSj0wfb?$X?Z3F`$8VcHhw(gyMAJ&3&a}^Z1hcO9323kYOM<&Df{>YQY!q4HkN?b45)hrqVNWUf?g|VSXG+5*jehO<!P`KBTk<Q_`<!)H3IeNk9s~au4xGfD8sxV%18s&C{qtG_)^u<S4lRit-UGrEtf&#X}>9}Mf;^G^@iW-r;@>VJe;)Pvc{AP?GI}vN3X?E!)pUFhmQ6$MdBopy#lQOPA(w3%#hFOMi5zlJFD8~svD2(BSCyp@Q&cUO~(w*0(L&m&uc^zBAS<r`Uo7LA7#9h4&AJPB$Rr<J_Z$>?|-1*p!SV%wR@1tQ3pe(h7a}jMZYomHYJF<U;F`45sNqr%74Yd=F>zX;vUX`V#^sVL=#lQf6HGhrJE6}%VKIld%m-crZF6+jb7xCP}S@z2DGoErvTks5LfAhwWV+*N{6rzDzAo`#Qy!!`EZA2XRCJrHb@-SieX4~HATc=t!_b?!e@3~1YI3kuI6YYP``|WNHyj@ZH`e)MWmYeoIy8yo-M7m+pP1F*d$(h75wRa4Q`g-<1y1Y;^b&eZa`KA0%O&N1j-E-#Rf^buy0doZzOigRZyKbS-_Z;^ShMwLXft$$Hj;SfJcW8zFpF?-I-*-E!0(>WoBivs2yv&)VM6z=)5yL?0g9WXZc(`!MG{ne-gc^%7R~XYpWS&yhlPZmWO1e0C~0+Tye+{p!i51h$0vdf_w+Szs4T?7RY?fxtS(E3`QQPtulGl#D)0Xf@stdYPUAbF3RPo@j*ybD*i*k6K}>^op|&EXcq=NizG5T<tgevslqRc^4YjHT(Q=nEtswV;>vSd$*+s1Rz30>0NO%6210oV(yNL6y6^heXvw78fJ{VmV6gLZ(JJc=gA!*96>e2Bke){y9r+^CFKKnfsoU6a2j}v0t2!~(_`AAGrHl)cj&&<8h}!{!z?$4C1)m7QVpv~DbmhU^rg0QJ77@Z7d_VM}WuMIXA-5r%T#B(5neKE!2IabDN-d>H`&j(5LUV9{CrkMnl@6ZJ*kuJp{}8IfJ09-7x578znCW{stLN51oq9*hB@KZK?&<VuZqncZ5ssO5J@=j(NO^ZJ4sAt)<jD7z%1gh~1(n~SJUjDB;kP_TU}i%7be)0bipr|{aSy_H&*xUpJ)&2xG4Ce*86aPxaH@Kavs;4%Q}$CQeNtwkbCcf2(dk7HL_Iy3mgL}g$+>Y#VtIR&aM}Qm+lV4b;jv}Z3k~q<o=%O&Zov0L5=<%xnhTM*O5eNGRgdyVyR0qYz-o|8L;v#@HHhzp1g5R*(|e{(qnAf})|KAMRRh#X6@1=RrfL`<{=&&JnTmPI&4nSVFvlPuUDePU6i^0Nl;{NvtrtKu)TP8tfbwyKk{X)YEgS7UqZVabwqbYmubjzzF2Han<co|DtLntH*a>SAWN8U-_f(_Uo?e0tn<_T)i)NF1kpi75vt#r=7ce7#qA2_@5`*LyXi=x)^E3xqMvU34NnoY2ugBzOv(z<Ah0fJ)n~OYMWWX)EE;NMh{GnyiSZZ$uQ(`T|$xB3p#1I?)D_N|7BIulZz$zkUR*-R6Y|9r3T?=&6j2@XJP4giyVJY`}V<tV<_rG#CJ;nfR8qF9;=^k-8=5ZsyAlOujYT8}fm7T_QQ5FQUH_%cIlwuWp<8C9BH#f3#ZM;x@nsH_F3+yp2qQcV%Tn!k0co4RW#);-BugZhF4U*TNl|0_tQo?xY=RS$Q{nt~N;Fx;PGHLFqCR*_8TM#?)7B}gOtIOZohEXbBBhwA&G^=Sk32lh;k#;1yyD9<-=LYI~di&O_FYtt#USX~%)QvF))1Dd03h3de-=kcqc0MU$aNmm(%<CpO8iW6hY_vlzb~0k1WN?Rciwt4Zt#hwd4r$4weSFc+?1Ds^Q}IQO>Djm>EX+)E$G%T+n098bun=Pt^uhPzrHH2$tN;S!umHNOU=tXCsU$hrNhv-b&^pL)!QK@Sk%%n@W=aDz0W1M40f7Sh;3Di$D#BdZS1u;S30cVW(D~(I<2(c8T%cU+tFywk9*U$v4QCL)iBJh6A60H1%7V2RODNTL5faX8DB&7WG&|S6CUV6e{PH36Dp^@K?h>x{2tyggDPb+9e~3!W&CI9V3O1{56aUx`^DI%oa8w~-v^MBKt1#uOd;GT0#X>HW<Y6>HSHQ`(E-}x@BJ2(o(?C`NumBJ+z%?o$6hIT`0n{W6mL*hpJ#;?kQ)tuIV>`y?0^;^huw(BO4R0>@R>{L;WVA=4A@M2nbCD5+zFnB{9Tz+FGaPu}527FmB7_kw`C^aRxI*`y=KfS{H`h+FgZLu7c{CgtCHN5B{6H-@RMtmW7V&+?n_L2k&^8o2!&%`MgA5;Gib;E!MwlVypme573Bhe10inSuMg8oDcQ>0V$24Mst!IkLbZyZZp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xoE*82$hU5(k8t7OiMU=l+tOGpX^{OR48J1L_)aN$lnN@bVA5thtn?l%=u=HJ2=d?;53nk(0E6}*wEA?ZSF5jOnf6Mb4IRL!y8UFyUqGxwhdO7S)q;+mQ|LsRY8!(=&>+os7I7F5>XD(*!UvInh~0I3PEug7RHHPzxZn(8_hM6P@E(LEg_U%K~NGXhWQ^97S3EGc2IEJ#~lQ6rcR;;Mrm7Qz0ZIGo_B;Y2VS8v8_ollwZAP5Hz-pdPG~M8h6TGQ8zN!)4hSu>_4=ndDhtizWrd><#^UZS-f&<DN16|WJQnu&;kOWv7>5jLZH0&*MEbEUPMii#5|yFykERbDi#b$=<MF`pE8*Fb2caILtk2|d*tk*%ff1pFvm^T-A`G_>97;U|tq(m;a9~XgVW)D4OTHs0v-@1>j3V(LNX6X8M1rMK&V&#Z+8`0f1euYTG^re$D8}{}F(JZe@tPNDk`Q8HO~}XzVdaIgQ0M3wUWQx2_edWXA^s9nThmzZ)6hZP3@ta5K~CW}A#Og+Vvb?Li-+n#geF7MD-^+H9g2vCdwn>{>Jmz8!jz+s7L?&boC;Iej=`V?%U{GxSEO;%)1W+P^tTB!3pdD(phy#e%!T8-97Ry(y!ba3W-FI47abQ@Uc^NrdQ!{~5e?Hk>ZQG@JOu^Y!7WDeCFnO7(&Zz)F!29mirkxs1QOFYx~s9Z2VyqT;}0_;lx@MQ5sL7z2N@kB+=NU-R&EW7@w9GC)>?xxRAz73MB{+`aLE~>q%9Lc#KnZru2~H+p4li&!<u(k3WkZ$0!K%LMc_RNck%WhOz1aA<wR^ezTyJO=R)%oN%$?_2t?%y<#`TzxtIpz;oXD@|HGNsY!jME8^y@=X5I9JVHfyaBpUM(!<UFc4G(-!(Li$c;jOuHLsZO;%rrD41cN5u%pGGj5uy!p_WAzv?MNg-n2Ec27=a<eT9AGIsXt*S9SWud#VMoImbcqxJ1hic;Y;|O=@1K1&m4CVP5sA@1);5xu--u`>;#7oABA|Zq4!PMguRUDb7m^xilw=enEmY|4$g%^mLr$#{{)FOsI+VjE^jl22{2F~h~jCY%5qgYG{cS3$O~oDh!hMC0wW~}K?DFW1V8`=hzJY>1OcwL=i|3^!fb-e9|F-+oRyM|!MI9!-BacAlem0UN{JJ4YOyGDYkcX(C)j(yRWf3huHX}eoSwNHS`xTr<rF*|BppH$WpdR4)Nn<~8E1eF3<j0u)J*GWkUeJKh(p5yEn9RZnX+oSfLP6t)_crrROILKyJwppQH9E#aBt`<@5`bw!$p7F8eckiqG?Tmb?2W`KA!^?=y~ovUMkyie#6no8z-SFX8c%85o?L;wge=Eu?3xfW}d>?+C_-HSvpNV9b_?2k|*bHUJ<$Y9Aq@25OFi&i#Dc+&}n#zgzz9o)YRqE&G8~h=7C@zMXWm(KzXb^g-1uFo$q7eSV!IScX}*82Y?ZB5mh7f)lBC>JR|`5k5XxCCtD_x$UApbbnE8n;y=-yv4NkvS|J>ks2S^zO_;97OJu8_${ec8Z?kYseyW;YYO_2<qsrUW?ZA{wW6cg<5;}NP3oAA^t^f-dXH>2t*Ep6sI-HGSoWoiYO!31y%~(jh%dqWoH={Kql=9&DibkMtH$fiW$*ENU7MWnGc4EwA7-ov{UTT+i!@=?qVEG=HpE)^NjbSv*9GI)-SqKKK-3;l$JW|5Y`$%(cn3qzst?b<Sc7kFb&e6dy_IgCbYhWZj)8p{k1lY3Y-gUO7w|@!FSz%5M9z4CkOOe8L1uQkMvhr$1^P!E*{Y-T&U^|^wouI>ayT2WT^*Nrcj~}PzgGib~^DEbvFIORensbsaos=Hr>6kuUC^gu%>En55a%R7}weyOGSXNmcuGMaqo4g&=GbPQV{c)JyWWk4G#4aauIVnK7%mJ?W5|9kKC^&(xH6WOyBn*ouyyY+B1~;YNOD|b`fAlF!TMyGQIMF4vlpM`XUFn8GBq=-D6kvp&D&?pif82Jd(EYS5M@w5>gOefQbFb4ykN27!OCZ?lA)4(E;@rU0azIH9shu9ogai=GnuTCSggSYpEWYV^ffV4#D9BM0NGq|t^qdrLZT9qgEZq%cyXs`WVsc4GY9;@+s0V3L2_ytNF2*kGa4<|Acgt&Vke-d)Cf!UU!s^0K3ux0}Eh7qcxs_TdDhVSgXkv#0A|xoo8mHo81yIJa8j7Z%@BTZW%|R!B0b_L{XRJMcMWqQlPR1O};;eVbqGELpB?gqfQ=~sB{c7^JS>O#^0g&+EM>*!RlK{bGXA$JLHUCN1jjSko8AK2(@(o%4Ry$=HIxCb5n7XR8ag1wH_%Gyd2o^$~jXrf>1$GhqakI{*8N9GFCbz?$FRwE{n(kflgpdx1UbZ=4SoBojcE}!Fo!oMwlHHj+n`o85<p)b`oRU@n#`}jg&keW)yR<@eMg&p3`*^ZcI%lAl+NQAq2=c2CT<dJE5rEv7P{vy<pF5Xx>Gl415GzTjg!;^Mf%ce{arB8zp>g%4{S86mUt30;PU|-c*RQ5`HTt#vdFI=B&(rTm@rWM@v|Y!kTZ@rXmy^igse8JbT;Wr~oNjd?X}pvEWdk_%FrS4=d3F*%urFe9LAD%oWAR~aeZiE`{+)9f@MShU4Y<Cnd<RMVSaM|e@b1${EZd_Egg{#X27nQWgj8Lcf`no8x9onHX}GTNm21fWIKpn@3?8{t<C{r8e8EugW|!2yO)lagK;+|UC-sN2Ysx>Fs-k~t>-n#7OH0m%3Ye~*D%?&n=8Ly;ySW<AKD5pL3gkB-w>DwCH$=H@A0LHKUCRAaE8;dp1Pif0g1GnJkhPHk+^<47COETy<Ig)zg;AmHZ@LJ)yf_E~4xV~bq1XvEmT_h{nml7DxfHlQh1hBT4|?;WKE#wnTkUyuQ$|v8O_5dq)&mN8jO&ojy-i^2S)eTLVX&U9(kzRa6N{IWl44W9Q){-A$UBw}iT5S6`=(T>e;1{?EvNrs1sh_>qcpPS&|n1cDKDlD(yqLpgcQ0mOU)TVzHePIoKN(f%D<z7vXr)z@+LgaXU;minYTe4#y&5(>5Dp;0NeTq11EO`q?I)W)zs+~WOZ>S;Furrx3kxc{uiLk|6O8@vmT4tPb(@B9e(7aJ02{wmGEa$4P98o4oN^7!^7Wa;jD7ltdmNWsW+fdG!lMo__BrWQC_v~cK-gFhwCv3qThOWtk7WNlg=~im)gvK0X{WMKhxTx2N@}1bZ>2hBJAi@{cR4Z__y1tm<sy+0T4&>s6HlD;iC$YVHJr<Q35I2zO(=h<czzk0b+sl=Ut(hab9bs_sWj*H4t`WAA?n2*5`S}Xu7U9P~fQkRIq>HjMAMkjGt3Yw-%Aial!1{iW47UU@-Xa0_#%KrozYPj&)NI{h-bNW>ZDZ_;r;CeMprY&)^HJ{)c-X>3fbZC5y5$lU-`?PqY!={#jkzl}njS6dCKON#I`@w(zYs{=WC3cMfKosg|PWUv<Cp@U!=%Fkr|5?N=}fIaNg1Br(&UL?{`!Coo_bAXk-1x(BXnzp?`Aehbgufo4bAtus*BLy+F3#J^Q2nP!PbYHdLOZ-;O-NyZdV_P09P87AONP&CG^!}@*aiKn*`!n`Ip)N12T2gB0@yxh;LT@<6>XXJv%xA+vB|GB*Ccv}F!D~=Za4QzbnrGCuU{0-qRWG#6xa7Y))B?kdWL#7rw)>%J+2wD)zkdj^*vbe6?k?*hKWV|g)of%hXs<iGL?L>F<x=!2f#2DZSFx&fhUx+Fc*OlA9ELO3B`6E3bG77DxP}(P$F$b3zo$qU$8325><~G<9dc!~s?YkKuU+w^Z;XteK4seZc={E<`s(~zyU5kX&ffq`|`iU#+lL#)lT3rKt>TauzA)qrHxA2h_#eu=enrQ<3iBF21(H}gcPyXPufGy=@mh?PL?rVtw%k1?xVRm8mJc!xG60^5qs7l0!T{PgcE8<;=@p}C_b*>J^KQCCMc7PgzRIC^r1U1n2d<WZjl_Bxq^b=}No2G$OeTkqTw@wM-(*-Pfn(gSM!4Uqd#S(}8zZ(3P|2BA8F2WjJs0s7GPMfnUAfBS-vr~6Q!!w|}P5L%Cev-7nn3moJWjBE_y#y4OGx<X05Pp~VQ!~0Me0S|Bz+X5yE9^$bFt!%zpg^_ED(gt~1s1I<m`ycl!vxgh!E6Uy_)4eEJ1tG$lHk0zXyQ{Y6ZZfgQ6ciOOwqkl8)<pS4*!59*+LxPJ1_laC&?{oiE~SHJUIVNK2+3T4WZJ~6+NDrtxUHF9$h1+*Tt9%jr&DRM5?yN8;iGvL|CUkM*%)X@3H>Y6N^D-td5jos~Sbgaa%~16CK|(9ObQ!x<KNI-$pslW!gJS>gIFr#{Dp(Zx5GO0eBZZ@Fb<Fl-4btsMNh!O`r0}A(w<zWm(vhF}X_IQHRZ$vUDnQ4%0@KzHBW1_}~fNezpn$yd6HtnJmrj1sD`Y@W|fpBwI&v;#tq>y>a?xF{Ll7n1}_*&_yN$9J4HdY-9sC9Z!=T?O0i2x^^v_{(7m)R4sgsS=z&$OVq<+t_XbTD{Muid{5PxjO>A(b0%`y$no;=mKRQDD741PfC$M4H#de^h%>{{9tSC6CXk^+ZoK*hg^TCG=W3k(L{?Q0o-MN%jh0<zq`t?A2XqV^&7191@^pmS5ubN^Sd2Us$1D~uOEcGNx<)@*3dKQ|-K%CEGu|~KCOX0pzF;0qK2<Z<|8UFU;pFtlG5;SMbGp0sFS19#yl8bmk<lN<HJHhO1(OAMowjbUist;RA~qt=S?DXzvOf91N8V#G<YWY5<rj6pDxPg}CR1i+aj%C-Jb+<j%-n=+caI;~1~ltB+yr+<K})7*ayH<jre}A>iEOd|TW?Lrvd8^O$(wOT{&UjF1~c_|(nPI&utb7pGgRtnCT1x@Q?q(GrJDfAY|<j9sXf?e0FHU1_QBk_9v>D!fn4?n8OXcSM?!tAPf1L7{F5O;P3oZZ2vQ`vo_5PFqZqO&96qkzY31MRtjT(Ud)U^24PBZLJVa#d8>u~6RO9V}Y3wJU%VFVHRuSvS%B4ANU%ai0zY*p&crr_~Q@Pao)8tqYf^IqGv*|mLC+3GuZay6G18`(PdS)4TMct|k<=YzArgBvgS_EBM{P!b@i3aR);No_n1#*-H?KnPX^P*_>!(VmZU9Zx_X37$%m7JVf&XSsJscV@jj_8|EPyAjckCLnyS-nNY`2$iU*o)K{jWl?Y*WrAl>wM`4|B{o<Rm3G+!o`Yn68f^$<~;!UCYJv1I`Kp<&Ez9CP13aO6qk@-i<3gJTP!Ww`Zy^tsyE&0%GhN&4l~VtiFn^Z=hy0fP7VOA-PoYeoaBj$@YNVfF}Qqduat|P;XDbrX0fJs=w)+M^q*aMLQ*SFR=WI<p3u?GC$RiOk~9txfmWUq4RUWwtKz-0_(g{k<P{2IX3%&zrESdg%`=CAIQy1P!OdvY945A2L!7BuD`uM;HUhUu^0Vy#wcHnArT9!QtT;<T1)^nb>1NdKy)4iYDBd@!bmc7?DPrECDN;A>$_%(51zjf{;H`^hc87?IIb&zn*bID~&D|%PDN7Qz=VUrXxy$*K|NJ>)Y~PH90~g#$|N7w6muT6I65Z@2X87bf1FZ#U3OAh2fWw8{D$(ttT84Ma0|qmA)->M&+Jf;+NGn-`|Aso8L+wVD$PE!XO?up-T^d=@_ONnDTiXyeS2PevrI8?w`R_WgSkq2aeZo7Hswmf1{){J4;i6=r^)^X67;Nc3<mp>df(U@7OJT>TE_LWbmzQqEZ5JO`qY@)ml*c3wr4f@Rqg_?{17*4(bVQ^zzl#(}pVR04ZMv6u_q&(L`nn;tb9+z!ydOZG#M<6jJW^{u-OW*xk?+J3_2~#=rEj&r_v=(Fp=04Qojv^K3wf^HU>dYYaK`<abY}BUWatcIAuG*?1rLBEj>={(&+=M)Hz!}>)?s_}w-S6YBjlQ0q<`Xg-a9ynZ%<XeT;+E|7i{d1y$@`4R}Xwfmc(B91Df`ivh@>&){&GgMMiUS%(hTncMWf^mUthsIy*B0VMV}9_W(i2GQeb|b`DDx`q>+Rs}t6}JGS~6b+-g6FeC#3HqA}fRNf{PNB8Ov+qMmGyYw3Xs+T8~0(g;Ro(<0mzasK97`xi4mtTbr1A@(qk|A8KvBT3C3udb#tXC83y7z3062xqXN>_5=lLHXOzuji2yo0?@m4eAuYNZU43;f?o{uIyww0?A32JYRocOI&0On>f#q%9V($<~58F_?KMaPGYb#LD)56si*<$m+CejTtq!ck;v{hyV8~%*@9y99z=F(34It5`r~t5a3J_@@T);Gww2EqN`*w9~iI}ae;cxlI1&F626ch`TBF2NI?E!M_D#c!v4I=E-iKvK*EN2bPhibgQc}t14fmp;K7Hl{Sj(o4lEX~QR(qb)bd6<^`kWHpSughQvBT9zAuMJEjyR8(39(t31uan5uL|BVEPAd+F%HO4SYhD{mv%uxFRuslBZ9ketI2Cp1y124ax)iUTUa6itz-8|5*GK1K9-YZ_r>hh|yv<Or&zO26a}`oX;IU)bFO(d1%Hjple^kv>_xnB3>m4S@QTk@%F$&6v3_I$q_%8p%`uJkF)gAxr?l5C7xrs7$nhqzl54g{E91D)Ls2ytH6W1SCxa@Z=K|N7f(J`QGZ@F=<|^V?bB(}9H))=KekN5pdhq(1FARqHa8GwjM@Mc0RR9^=-&)BH<vF4#<QU-{fDa@M&4Wx@2&;@zl(w0-8-d>j7<^|GX^aL000ma2%rNk12h956G;6~Xb&(vov8k+oQ8F*Y8^5iR_kSh^KnttdITtN80=Lnl0G^G#;6#}p)4vYLYqNhGAc~njFosJHM&R^u5~rhstA|iA_;;7LPBM?UJ?l44%A&>sZf`Vgy5fhy+|G#dM}zl;0cunilw+(go6SoURz5-AU;UWq67^*x<*<4wVdDIazifLwRB{pUR6PB6Wy7JP%sg(7;d_5NA*W@aVv|ri<ls+6-jtL+TKj3doxSYHR+ckNrWcifV*u}Ti|rfA9a2^IkHUP>XoUK-R^c=5!^=fY~k^M#Ricjr$yMH`_w0jdE-<?WI*dYqJ)Z6DRr4?Tbx@V-%<V!&i0^$4Z_Dq85qM=DUW(lkEO2>Vt;&m#P;Qjuj`Ut`?>8`bX{FZ6hzR;j}Xo9NVQz73==Ly*bw*b=Zr+eRBQv=sSvKqX?mhW;C${<I?v1JO*=k)>C6)52tCp%88S5h!DJ^Q+IybB?w<T0FK7!VGdA(jr@Q{y(yP7yk~c1FNqQ&0BfkM=v*Up8W4#&W^nI6FcQ3Q3;Q+&g`zYX}N+i1+3l0Jm+deERDwfHpTd~ceB9ge@B_vq2u&8Q9wQvsfUalNa9dH1nI0r}^z}r9>5*4E!=+g@c9|l!2G!WH;2?@D?fLM%8m$P7~jf&+$X;ds0M5V3>bFo04-KhA4tVRW?maENzhC?_DvDF<|X#>(2OrDDYV-R^f9#3UZSHUy2uQJR$7|sLwxJv~BLP29~0Hpb7L^PMyEFet<^w|ms^!bQrq}s8t0990cwst_<`D{l-lTc|Pn2L!!4GV!l7phsBy{?N5a8;0nMMXtjz*HV>AvIB$>x$ZL?0(j&n88YDdl^u;3}hxG&edf_3lkBnQgCoA1_qrn)=Q>VC=`sMdGIGR37DcJi)3+-KqY}%B~N8NQDYw<H3DEFqDdAEz@%k$D=L}`SFg97^$_O^{6VHv`fJIS%Eo?<6wZp}!5HIvkWPnDRxHr@n<uxF{mqq$gaO+Tg?2L$Z9;`QXP{;U0~H-FSWq0PqDCMOqy`pMLXE(cO5idb5)N?yH|$|4LYj*yBlLLh^o1WN5=fCw31v^F?@0#%92`jS;2?rx!q?XusSX|@C_<QNP3af*{>xrwvnFC<LQY@yegeSv3||f?9F2lW1cZYJN(O?A{dH!5Zy(Srp*9=lnNCFr(*MbkA+yI0a!ZG<^4N}j0w7cK1DT|PMy{M4kdG@ucK`hKy9WF0W}fq^C~Km~|LW!Z{Or7q^5D%CX19BG?T(V1iATGZEGHT_M=7cM!`FzBKD#qFef%&kd~S{0Cu8hw*iPRY@_X$co5#kKN=P}v>GB!M_Kwfti|!IuOym5fA`m`&d^veiNxj)wa*Vva?C|uxcIzsQiHehQ8ykrKoAip`-=r^U*;uuR>aq)nf=v5I$lgNLj!Z7?ZHpRH8f<5cwMi(ZWEeZLdu)+<gTur*iFZFopZ#KN=#suSY>?eu<&@6Y9NB&TWS{i^#rU{Q=@h=#28}}M(<4Tf?lw-I4SlYZA2@#{3Eq?Jdw=L$qjWsG`Gj-Mh4j6BOI^CiqJCn>scE~`@b!!lzVB}d;Q|a)(D=L@LT5SM*4<df@ou{DTrcZDW1{Hv$h3cl38c;c^m+Wo6FNVgep?4<I|`71;NLOZYe$^axwZdW=vY=yq#tI0mfv@MpA67@<!@E|NwMZIE_?<peNaI&H45D_bGJCXO}*Z2LRYaU1fgzdH$o~9-U4VLY^_bwK03@9V=kdmKekg78i&4hH44?*K3ofVjXJEYBAXA#UaqBNP(*%Ac|YaTaDS6V^XGxx8a9!>+l+9wq_Q19joeI`G&Js}KcDn>_DTC<8<lcG2VuI9CJyc}p?JghY?wg6HzS1%DU$LinFbX!re?3MGZ})neYZCm`=7FWI$b)%8Gpv58}y&0OONdBl%{jajg1W(N@~)vyG5KYE>Ob9KAF4G*RI;vrd|<Dy_o%?>(qD25DyLx9NC#lI-lb1u^*T|J3M+>jt}OuQfm?q>p=bIT4cvmyVdX=BXkds>XDJL9D9Im#A$C?jjSe@{i9ovOw0dB$FE{Wfk2Z*uE-*Fbc7P>cJ{04>y<6#=k$(0Mz&qn!-I>B0Lv&8)DMpW3I);yre%BHl1YTAEP7L6Hrg}=xd_J=HU!1p$A!w&rpJ^=nJS&bblkliMZB|}&v&xH$V;JgN|~w3U1g9=M3rSkAlxmqjR-<mdygvv2uKA9&g1X9cGvA)vv)+>BpqxyE*nH1Yy^l9bn{@7X|VA@<FFI{jZ9zk^`6Wu@+_AmdZ8U@QCrr)Ab?(f*uD8>s#&X<e%S=^L?Z5iv7&-TQ$GvoW0w)uu{z6`QL}j~$d&wP$S&iQ*Z}q4+!Gahq9n7^=_8$4zJWI&(gxaxYVXmYLOik#<GWTyxiS+>GQp~bD^L~KOjR640!EEOojP$~qJe?L$8z|f@Mes273Y?9FcYr7YPzQOy`rjWRHqq0*VWn2MES1^wrk8A<4B!espzg!9%((&<7q8Mi+$^fs^&bNh^aOs19c1xJXvU>C!Qzb>l(4IyY71<h_GHLUrMI)V9HuIwQktIEpr>q?cnt6IDV>VQBLS4s!fxzDMK-}ov3$x(JIjOCNngPQI*xrxnQ+%LUyGZNp&M?)ZFG#aX=bmuNqKO`&U059rb!C86|zqOqZ(_sD=?Whruv33o<08jYMlcRg<*Lx}g8wJo_=#wx7kfJ8kNUO%OVJZwpf!0H<-dZVceMuz4WqeH3$CD7!nd&YM>(li_G+*|GaOx@tpZC<+6iS{b|9a6mdZFq&$kqZTTp+Bn;!w(eG|5gez#pT5J2n`1Y>=1gNx_^5x>WsEzg`}>p6yXW(ia?+nGr*!_@(p$EU4VO}<oDm^^WNf3+-}KDHE&ke}>;`V;hZre^lcT$v(N)Xtk@B1nM)}<|GK{aO$Jq{F#@Vss!$>8hj@biRkGTy-r^vVe{S$ippK?yw(V0T&uV?#oo)I?qdbZBOhAlrzQqq5Nn@e_F@my<0%mqH29OYBlu}=B?(O^1h^hsfq4gVzl*ZeTPZt+dX|1_GDx)$4qJGZ1xnPPX-g`&|-EV*I3FbYyodWFNWFtxwEEn7lBI7BG_McN+O;rsIlUj)5HuZmDP-=mVBqb|(FYCT~`>QlxTojOnYP5(W%lv1)sj<l(>!#JHfm9)K^YD^B9C&Sl1(wEQlC+u$T*u76((C^8^!{f&(W0bGI`C-FX&@jsXP0?R7KP$wI``eP?{K_Cw?+S*F5oDxXPSsp!e2`xUt+lP<i?U}$&1tb#labK@(xJhq99uD9)PvJ#ooPE$Qy6Q-(q{3|O*HPF<eaGL@h(NZovI3g(M(iN6}4P#)e2bc%8gCTvKEPR6^-gyry;e8wa4=@SoOihs;jZQ=|$DkERW+fs)nU;V`f)7wd!O-ypkviEhl<U@>I#f+dLs=_^>(~8yrjrd%SSLtW}@2e7Qs&1at(r@a0*RFZ(WA+1h7GA!ZC_nK@fu<y9(6FF{CpHG<1v8q>o#jYxxqBFTnU5~5@-2bfhsLd!xmqgra`qOt(2C_-(pA!N!Ea_eUki`QpW$3Qf$NdT~`RwFp8R!hY_;Ba8Wm#%so`<dhKb=0w+VRw^Y$5T4zF0{{5Za_TNpXAx`!LG5Vl%9?5LM$nOMsYL<T!tp%)Q^XZD0<S18jVnfCiEzIy2nYU!=7H<)mn&O<nNBVJL2YS@UiF+-R{u;d4hqcNhBSKBXKyK2tl&={(Fx`kCKJ(2`3NklWvea?Uz4a@(`CYpM-$0ku=B?k~wE|2?KwwJvebnV`L&aJgzvQ6iXu`Ev8wOi_BG<lV}`|5Dtq%#ARS8Fdk5NuFAlMZ91BePR3`Fk<nZ(1f5Q3#s(Uvq(Fw021xPeZ+LJ*>F)p~!w$K_hco(QGNJ5)KcsU;hv_hB14h)zNH|kb%XFf}*aW5`t6B|nS%84lLYI+c9n57dmPVslfItXH2&*_2+x9hyB-zE-3kU78uyEOCMeLx%<AJ706p$KIyOFy{U|<#FITb}xH^>j_W1^^*nrd-67KRM%zhRV=-5u3v{EOLcp?N#B|71@3KsT#F-`r5}MXZSxKwrg2>Cz2TwKZd~EFeV}Y^3rv(pWQPsjOa9Aa`Lcra2N-Tg4cyR%N+>AV}&8G;RCmM3pa8Sgl2{Tt0hP#S|Bs4FQd|qeSAxUV8e6UwN+f$wQ$jPm_$pWBH~;Ch2QgG);Y~b%w2fLCvL$F2a?w$mH+S=bt)j`Z!q}mFp+z&cdk18dq&@v}f`}$Be}&Qh9K&TDhRd0?x|8*o(GpUxTVuxCS5_0uoX$7poyxg`qgr#o`_RqTcg<%F|6>!4-oj`yz~n>Zz(0h@z+`!XOJ!#Gi^!WKsOtXK^2ui;D}^FQ<d-+FgvZ7eWeO%J~p3Ksrq}>EH{eq^RUpD#Drp01yD<FaR7L6A45Dc|abAaX$G};>ytp4rIhQH5iuSQ3x~EAY%ZL0U00=3?v8uZJp|2E^D1i!V)H^<{nQI=>`fLsV*AD{{+7MPG}Yr<NL!jM<r%z<=Sx`Zzq4MSh;2c*hISjgU_*blq=#Dh!Ppk&to@LYxWeY-!(@c^PItO<I=O=<x!a)b3nO$<i3F92k<5NlZt^=q~&Ux#6?gHuLrgeOffXNrxu;@?Z<@Mcf1_wI+E%;1=%Tr+FY3cc>h#r<*t6kzg6X|0&a;Id_cZ^*!By$vgFwQ(saWT`fh_-g$&qxN;e`1#|)VR%ZrK77QqnwaTr5Z_TL!3pQ@Z`idG#t_$-VvN>K{O%5i}jKr6s+-mk2M_Y$v(gNe-a9hBaWV8eG)QVD%*AB%orJvGv6_Mq#$wF6DqyMit<>=k7}0D3)lMKp?IP<`AU&Oj<Tt#1S`(#d#Ti7m0dvDJnvq-aa9?1(+4$KZ*Xfb~VVwL~*`fW_&+T$%^<DY;6nOlq-avf`j_0f(LboK!_})(LA$;o6DgR!)%)V0(3A2k1XX`&{Rc8Hcf563`A1)si?-rNjnM4{WegWBkeL#YpU>5zaxbv7$`d5bOsJ#3UdL64DJ8r*rjpi-8{y_973YFOv907*h`cV>R8qi!U{*C~K;K))Nc;PbjcbS-hiK(9HvxGDY%yzw2guC1iuy3)rCcocuW|#Q)Hy$wd}xPogUf@%ge3HjBqZv$q}b1{LJjz{#G%+5{chU0g9pOeTm=u9ytDFw?%hshfV4=AWD??Xg91&u@IxT{;+2%l|RTdRQhH+-Y1bnrdbvHzNT48N#XvukG-$PLW1IuaQ%x4#%#^ZZWRw6$sqncrF#@96<D<`~p?s1|x1UfD}~mal?e}xd**+b6xK-)F(4U2|>v%rV%o5w~4C+H6<QJXRUxibTt&Gxx@g{z)YcD3D%&gyCo)BRwIH^Nv<{i!Wrd`0Gl}7gl>}_?k}`G-xfd{(d3=KWU~3|AKhl4<@*4YL=^Ki-V5y}cJv&f%!d}!be0~Rc!&L^&y{G3VnLXgM7xsjiu-N#dvq(Bclhxcv;a(oRQ3Mr3<sKA!X<i~b6kh^tN6w&=rFHS8*g?t_;_SPElcYg5M4YO+R?c&FRCQky^uvnG{QvP9B5ZI0ij(Mu@HtZLxzAL&rnO@?gk5}vHZVH=qhd^x_#c${Lr~Nj;}fat|$Zzf)cbgAgV-nQACM!#cl#TZzMY4*+%9sr<Df;8`76cF=_HV4z_7g^mkG#YR2>~vz-5Iz(3M(jB6?SQkBr;+zTlYa)I;*BIbEp%rUdhrJ(q4WDgxcA(){M+)#qgGeA^mrrUTG6&`V|b>Xlr@kMZd+JWpA&sKvU;2j!s%kWA-k8FZvRIFNiF|>;${<`Dg@)Ni)J{%P4aaD?+_iV4!pe6M&L$FnS2Y>>CNA7;u3oQ&{RAPN<VzK0#)al>eENrFP-sirJT2Fjks#5E-0m8q{iP;7UJ%TDUh!en<4^Kt7irKdngX!_Ay=!+=*+y4;h$m?sjIxl_%wCFHBH8ZJOnilLNtBkf>bi{>O;d>&zBM(4rZ{r4Q@*41-nZH#!H5C|Kj%}GzX5KT8$-Ty%rn4HAos+|**#FuoZO@N{8OyxJ@uAHj<ipOeB=v2+q59ic9os;zebHQ#;p9eB~N9}aoI$jzPI91yy3$ruwWkTSTUeB1(K`JfgM)`>Yf1js3NY8A$l|rrTP8x|JtyA1U45!!LKYhQg^I&z)`97m=WC=L7r~12JB1iz3FXBVu{al+*LmXP{l7FBI26*A1<zW(ZdOSPCK;?U5>TjLioR7nN18rqG?N`g<)jt3wA9pTaFFsvj-gx--$}9Lt_C8;7wZTEz)4|4xwYAPON+zDBo0h{wX2CBiZBl;wb49Nqm5i)xn-jJuDeSnCj`s)-y8Hcb(Iv=Iyp3glpM`ZEDPz>=tb7gpISBH6d{q#R24Zou*#w_=lLxcWH4bhuNWRXXM$AU9tj_M74<x@OqFjlEq3BkY~uRvM!{W$B&X|@GpE+EJlfOP>gs<7o4m_P+R15{b%U_Os|Nd{cQ<Op33<&F;>{qEUNqy;leX+^U(Tok(YjMe>gx;*via1s49WWgfUpcdLXw+KOfPEetxaefa#K)y*~JO(IdZu;=T~XdVj*$30vV>O$Bx@p1Of=8;>O9^AQ;uHCo3&!s}ltMI(9i131muuI$KD_~?|T%g-Hz=R}_m5c)Cq4ILh>M_ob|MqsN^PU)y#Dr1a*!{IXScnl<Byp{DXQ0ES1hXS=rwM)1hgwraqSVg@>(`S!7U$T+VH-IorfLxpIq9Vv)Yr7?4ldY*;+ByF;GJF}r$8haAW}efMU4XyyUmlCl{(*%E$~Q~~qVXJ>@rr#qT&A<lBQ&0EyYXsNtIzYEJY!!dFLBuqcl#WyDO(`S)*TUOS|td{okVgSGMFa(dZM12g?+B1SebvTmBj1&y~(Y%R*p%G<K+j!!%$hmVuD>^>%DfwhkTNb%(6w*^uaxRA6Ec}X<$SWc55SgQMcl%eIhZxmRfj@4~q!cjhbL#qejLVei89_xs-XruBX?7{Z^~h(@!Tuk|%Yd%_{g-!@5p`20otoVQi??4mEXSMa3%=t71@<+SimUBOCWz{}pIHll=rSSd}71`dKSHE|p&MXM~Cl43z;Ehky#O#!5QB%3YFCAX8DPT=Zv4g)2C{w`}OxTc_KZ7h3-Q#8NnEiDk(JDxUR`pmo|;?e(LQpO-K(JS-|7HZ$_wHy1Q&DtPM9Sz%fCvd49Y9UwA-x??xou(Ww$CWNI-SFxIeF8M{GN|LXdxi++221Y-{!&&OCR!xVkc#EP4Hy6*6GUha;A9q?lv&q=2xTP5bfJHmsuwLH5G7&!4G-ts`7yW-CElMnZad1^na8uU|lkgiRz}quhi$vAlcy}I<hpH26wngMLHmIGQ5<1vk!uS7PlZdD?BE@$D2=)B)al*Xr#{a+??S71TRoDNLl+1cn4sD0x`<S!i5oBr`%`8_aZv_V-WL-_Gn=I61i+p`**m*KZc>aoQjRYczE4{el*a$!wne~i4G}hcLDk}+LX&$LfdWqi2RItVZRKQaoLyHi)$Z3%f;i%Bc(Z^cg%IH>apQmnS6;SZg&9sgx6oWBz5gEu6BXz+X(W$dB#(6%o<irgbexN*z@4C5{mPOhep4ao>9~$B0v}~@<h-*9MwL~Osx}#Zo9CU!oVDPIGNg$p3>h$T+0zjR>OU2n&6d}wQLWW&gb2-hELDgzWWPg@!Tnsj9-dV>`MZ@OvpJq1}&DTDg;_MIHj!UH5H6<3^g$~$1L%Q@<fMA+;Bu*1MY)slSmvLFf2z+mx5ME3K*QFJ0i=KEEX5&@~z4MpmTR>v;M%V@2kmW3oUA~f}pCLBy%2Ry@LHxlQqbjFB;bBPO+@zr~JCaq*ka|8r6_*y7fM~Uix?L~quAwuk*qI$!tk*D!L~$={fS|}ps~69JL5M_$lS?<G_H$X)@Af_O1&<~@-D;2w6!Xq(4E9Pk%Fwuc!g%^>S=g=zVSTm8BHyU|JLSp^Ml`nL5ykl45HD3rqlzo#mLL97(vs&6OJgg$ctUK6yXLH&`2^K1=M5MXen147^}bh4x%)MQ<ov(CAwSRjZ1vmKC+$4peew&8x_q4FuaJYJqaPR?R701qWl!7(6fSY)-p;1C`6D_ftxL}}Qq+@5OU+lqNDb#XD#x+5=fY>JA1BSGVWdeiI6_OYjr2xX$l*I79gQ%BJ%AIz1gUFVTTLfG9~!?W>-xYcW&)nX69EkCLrCULhB%d0Hc}_Z%ZCVRp&V_Us2*Mrp3XqVDc%I7trb;Tuc2nw$;SwUv~j&4W=)ppWL3f?Ry@$r(q32Xdv5A(DO*6av*B4Kz#A`7Tt2xk7|wEffCVeEl4iRyXT!imhOQA4L35OUT4}XyWz?y}oaZB=HrCP3x<Mf7m?PhFu(Jy<Rws^eK@}l|=~^WobC7iv`?O8u6%V~^=qw8SJW>UD3^hPVFqB%9-MCb{tu^)eqPh$I3&H<SHCE~vdEp0goPddJpy}@Tn*_=`N>)qyFh-*p78Lxadl=dff?`2OObpGa;?@()3M=4U*76f#2lH8qxMZXE(obhdv?ZD@8$Q1kZb5N1Zc}KGyLJLt6S3y3G(mZr)6FH%h|;+6F3>cieTvFUpdGIgD4645E=of??8%3pH?8z(hS>Vgu-)BDSr+-<xw$mb!R;tnX!*>z$N_p)(4Z4-zG}ay3fjp5KSzD3KuttTdsjgHrbE_&!@6G=4<5;->~qNX^z8hpQ<?vOt<O-H?mc!p8VabuD@JBL>K6m#wn_Tl5!D+7*JDg8K@$gx{g}9yU*EItb<#nANb{b>|4ofx=vM}%gl$WJ%#<8GZ|AvOq5YCL@*P{Oa7ME)aTzGr@6vqvsTvTCcG-{QwohdpQj0;i+9hE4&BUw1DNshe-XhaX&xfqI8pCEQUcM#;#XKSUKwE6<D7<_b+Sn*xMQM@ne478Gp4#%QSFg6j`tkAIW-~#t{6w~mZb+ccuPE9=S?*Fhnr}3F!qHCPWRejf&cE!8f`}V-8PfG~EjYS`+0}$KUHYzE$9J}A5RXc=n&Td7Dk=JhPwi?+=9Z}pQpzMz-@?nHn$^`P30n|vag&bM3I_3X@ZyPn?ENvpb!ICzGFQW(Ia5^_r5x?Y3lC1z6D2Rj`-DV%+caql_syI+*@+~3+lc{Q(nj;5jHbD|&}_^k_QFhxOS%%ZX)#Di3?drt9Bv3H=!)Ti7gN_cxk?1tz)RMuf#O1ty$_NZVr8#X@bTxt+M#>q_U2l8uRFlW(j+KEUF;WOWAhtk*#CHUdWjaib)u~3kQ~K~=8p%aM;ao^ivUB4b{|kqMZtUp&nI^$O`<1aeSt|!MM()o)hs~p7JabDm(?orHB<3_a}gem`TSwbO{eoOHUE1R_zCXC?s~hCtP#6^%dWi<CPuu4vDgf}J|TRED%c+Sltg*qaWZcXG9Cd0cxeJkpB_DIwM5pUs(qGgFpQSCFYwuIggw8=J^rlN00qd~>}Mowpc?ep0GY)jA>S@E3;nssKRvSwDhB=lFai-ZRI4jqm%Au1215WL;z{WYjZ?a|W0%@B$lqyU8_R98<N+~6*#@U}lUu^Hj$coErBDFvX2n$L@-rnb#@yT%amfED)bArE1v}Yumq4LhbPa!H$hB2N8N*qdqEe7RH8PDYgJh&>`$CyOh!AUm-{Hn{q^47gXl{~ro_Re{_h`mt1+GYrm%X+e;6%K{^3juz-rR(mEC8@}BYHgS&%+$cP?<Cc1i;iVLoV^O7aeVh`JC|e&5EC!z=c-NOz5U9d$`v}%N}p=IgIynvRyrL%x$SV#^Vkl3wsH-79ZChOw$bcTut@0EF~do+0Yz;K9m&Xw0q@s|GdfAq1Q^(gq_@Fb>&*SMP!nB9@TN)6H&`pM^)egp-bu2W7WII+LV>)x4j5o1gXBPBC2^T4No-CSGIzTB|>+lzYSfB%*v~fQIkhI@om4DoJbA4kx7{PAJ!!R@fo<Sz^ZgRdOKR}w^6+{^$CRs)<$I@1O&|?(HD5W_HTwnQUc)xm){ku;&-L|eAI*cHDbzg9;gwj0*l32OVeKUrRs+P-ISX*+ALR;N{N4B*<h-DajBnfn<^fBC4DS`nfUTfhhDEzggGZGI2Ff?A_T(7fFNI5@||$8RaS@$_-twswD0cqg2JF^h<R{*9Fxhpcq+@XdB&_d7)yCARn%k{4ElwFU-A4>yM5ZP62?Q%=kzKS%Np`kqf!h;iIiw$0!R*p#NbzTdx!)v9``|X{v!Zl{7j`I$Dv*C&)2vdl#!i+N+E+*b=xce=EI(ckN3Y0VxbV4?+#A@@D+Rs8aL-34lV-Wl_kw7yVf3NR*A`8`N>I3@Iw7Sua+T%IXsCob*W$!-<sTPFWe;4;)&JrD!H$1DJ}aNP>ZFnrP`ial#!*2GT56BUq1ypmre{7SD1tC+{UVR!J4vez#bK6lo5%A7k(jlsDh!wD;*q3$q>y!N;7$U4F);t{?ui*Gq;zrvJJ_R-MS>0cG6wuR>4pvd+3`%s3f`rQkQE3|24B1@*zRS+Zm_Rq|T#7du(~7sVy3o$hJcb(Vp^TQ3TM<(5ci@OOI2onqj{8Bj&8Ve7;f8d|8U3c2G|RCJHFq-#ajdBdGM_N!-{nvSAn(<b^`wIYsaOEQ)DZUL&sJ)D8KuV^FI~mHH6z$UD@Cg=b>8%iPrIFd66z3u0Yz;fo<I?_yYd_cl)a4+Z?2+FJZE@|!9`gi}i}h=5aakU2pzScP$?PHu<7@c=1e!|1B`5z`NXp_oT80o^}9S}P+~A5>uDC72%{RLu?9+nap?iL9r*O3Ir^hAcv53;X4kKA@4GQ{Ip`-?)mgYwwY~{p0p@$Y)DWM-fyZM`RmVZJzR(gNuhHUzR2;tK39=e@#3y9hi}NHq0?*g7_!G&T!}UM(Byq^%tQkCCT2d^pa&@7tZ|B1%=)uGW2z{MW8t}2-8=BF3W#>jQWG@P<pkIWs4gbqSR*SvGsQb)qufn%TTJ(H`Qidznev~ozjs_&?a+<3-dAKgloAmDw3bs{bIT$iaQdu&;bZ6W)z%;cZ+&slJyP;4ziPmj>`S{pyFEs%e_gudGquI`4@pMt#!1fyjr82F4f+B>z;Qr)HxhHrBJJDyguMOZncO6Rr2O8xFk|^Adp~attYAEBr;KSED$rSISz9`vL_&SDD{^3e`<6A^Ql2p_MhtwMkSHnVT<|)^RA)d9cJ68Cl?P8q-bijArah}YF|;_&|Z!3ET1|1d|mvObz*(W3Fr#}KF#|c+IW_vWBBRktc?@nkwD?Y<NjhHeFwDI;(y<z2_@e`@rz1MD#+0K=faVVMBNjxUXf(XbI=^6qPy0Ur)N5s&rV)#U;ayr#S~pA|2qX&?`DP0BOCyi&ltyrikKG0l{Tv$?SFSxfPR!gaT{5Bl5_r;|Ne(Q%g~1Lveak;Iu87m;&flvCRaWa7D-OpN%P8lhCh30sK$k|tZeh+o9sYz$;m3<jPvV;-8vKN-Oei$Hj$K(<pdW2pwQ<x?ZMhs!|lp0oFUe604og!Y|v?MDo6qu)1xuGBo%k`*0#V?)*BEE?am?VftI$(Y19qO7AEb!EX$ExZicZXy=y5vUVr_C?}Zn;Frku!Kii_AETIqdP|3TLHMPC<r6(wt^}*yB9Bv*&Eh=jz>X-kVP26Ho*cJMnThas4%csL0OT3lLx0a4--h+mRyB{}Q(a!i#uZtBRqmqX&4T7|w-aYCU$`IrC4-dwmgg^{;uCob|LHldMZVZfei_M%b6Au^5)@=NIw+Qx1vp-+ff*cyj2@sFZ%GtXjQ?cmsv6O}zJ>rA{*NP&mHL%GikqS`ol1<@rAk`b#ptTfH;jpJ%nvVD}dIojZGAJdH$jImK_3eP@GI%r(cZy*y0~<F^+sIkgmP)~Bsa_?;#af;l#0rA}_do{oSzc+@S0Si`Oo&kw-`6?@fVM~Wr^HH%u_0JLgwC_yg{)vG!*GhGZ^>e#C^xoqi5LBRivoVi!GDTDFr}YjA;=M=`FJ`hMn&ODp3#v@9FsJIa&WdP)<8M*;-zX3l$qRlt$qf5m^hH~>SC7IejQZ@rY`3Q3c{#<jnvx0Mo!vE=GZ(k&`@rhPR3VhYh;pZlB$Bs(iWo8B>H9t#x&~ci2tfR^~;49R@YBT1KQQx@b8%}9JEX>egnqFMA;8!d-{uGUq1rPS#xyIfrMweB@~>!l8|QKzQNq6LFJmXjPJ|X26k&dwpZ2f&G<kK_Y3>n0#|30$L}jFiw5Es>(dzJCvG%g_LQ4S@X)8I2tj^#O#;b_WiM-q(7fmKH?QzeU9(tJ1YR?cn`RGWuKFSDa-CEY0IUIpkyV<tH6OVN)y?E1E+CGi!@1f5?wQ(yIJ%i%CQgEUmCJ7i<K;sZ34DCe0VC!-%&F<)38q$BrN1$21Bd?7r$-^#StOL^NIv0vFNm^vhm-WcyJB`qKsx4^U=14V7pi7d@6sQ!x;x5{5AvhZE!L%=h?889vz9Gr(C?GF#dJem!g|H3>L69yUzQIu2Z-~mM)8at{7aL|^ngE!sR=n#VLq$d-gg|D*7N_x*+JzdgPtuhJnYiV`u~QJX4W)HU&vo)Nyy27G3PaqHn2RGXY&v|mJ}%wk8(d0?#-lu!jy;lkOUyWF9f}w76uyn&<T#37kF4uYVj30lJ<D42SjF9o}&jbWH22E8-q|xxX>vJY19$1*k@!rx~!p)Xyd@qQtUZnLsQ(;pj{(Vw2CG0bd|x6ky|r?0HE8up0WAR)&EUtEF7&*?tEIpcdV%?=KHT(-bN-Gtpjm-93bk%-@W04yGLa?B*jW<>rseRqzvC;MdkFRf$L+s^j@za%Rn!fc|ehHUKP(6C)y8?alY2P8^T*pP_VLRBH!R-XlJr;X=;F<fTxfwgw4b@WIXmbIlJnn-q&SzwEVl<o*v-m(C>>@#!{uhwKyRxq#u)K)dmFQJ>+82(=E)D#g}Q}T*lrwhsBt?iD*QE6A7bah}oxe78e%;5TV;^r8aXtK0(J-H1Bb^E@SzOsaX9=eD{hh0UxE0TPWPNLy(q8I}4I$TlB&H^`Ef*dsa~6y6sAk3j=ev4Se|qP;mQREPFy222nrRL)iVPURJIWXt=f;N6D-_)?Qa4z8<_(+DcNKbi6n_S2n@=(}o5<99uBtYT<V$0Viqa;?9K@>!kWs*H;QxOq?X+^)Pin*?9P>ORj+(yoO;lnUYHN-PZt#lw1ikvdazH$Y+PS0dfbqKWXeo^4QiU{zsvmx^L7;BSB#17!p|wRWgIBjN4P@-h^^vNTOGCtsX4at6COO*y-*2JW#iitl)Y!mizHIFp&%oQcDrMyup8cHJ95+9dsUWyO=7zWWpy}mfb%x#}1xfq73x5g<<01c|j3wZ@{lrL%Ff6fJ;NHbXz<y;P6Yumfi>+U$-j}E)vwd33z%&b-;A1UZJvuJt>Z-wN9NDGo2H~J(*{Xd5E@T+rG!};G`b-n6C}&YqhtF=uNE-<Q2VWj~wbJ%~uxd($8Q<x|Hf19?xPbXo1`HRB4BGmQ0h(_MHMhGZ7YKlvWazsu=~Ut=$FSu=M6%cfflN5FA7Xk~-05H87A@u6oTNHKVZ!E?;|sDV;1X!jb(&U>B3ZK{ClW*OR`{SU#>&ioUC3a_KCE7n)BZ9nDaTl^$&HXhWznk*wOf`W|F$7Cgz(C9k5vCeUxs?}1$HJpV(3vkq#|k3d$xEdnJ%eb>AdyLmDhTQU-m^nR%-L7u&Hn4IQ0mVbvg4C60Ra>_P4tV+svxYqqs!?877yu|sAZ>fw}Yl+0(YDE*89XR<7nMZhHxvT!Qk5J|isHLldHr0a76@4QS4PGt4RW@7%$A7en<Z(HKt&cWMzd!@Ux-0?cGW|hQTB6ulAiR7yL6!ejwM|g&f=IO(>l7z;L6p{HX&bx^g<lr|5(0J0nRT5QJ`ni9mQpekTovSPPl?0<I3*hIT)<sehS8PC|EARaok3U`mWdaxu*v^=I2D3KV@a}oUf}=2=m5=oSWYC1SZ;{)SD<}!&YN$YTan9+Js?j@cp$AzdIpWgUE@r^TKvU?FHyl;TKq$3;4+KPJa~jG{*FEbE_A3G)PUO+^;L0iP?C#ADRfoZBNp1LLj;jDQx*=Toe6!UmejQjl)|u}&0PDwC0H|=WQCWhmVY<5Wa_;0(g%8!x1%Om$^FU|^{XI>$nCm_C#dU-w7*Z<@{!a%kNF8esVOl(xf|3a!fZ{Z765bL<^SYaS$KNM9&dN`at^`pe}{!}duTCACGWJA5WN4?R*rtAg40B<msOU(i+(EqZZ$T$s*nu$QR-yfW?+SI1#aY>d|`X%LW6*ZwQv`3`keCyqM(Luu{zeq?xBJx<P|ZZ>V9q5?)!DGM%5R3Y_qu+26^Ndt0&Xm6epk8K2TweXsx?t{SdfJ?{8g1M4Hut#-udY>k-<_R(_0PztVH)$;AF%X9QH#URQ0+=N?5P+uAEJIlIpE+VnyPAK@z@oH)|rUijd|GpxgIWL>8IbqSGZFPsBv*0$Yr##VbJGrp2!i-mOMgKQZ%hrx;;@aE~qajU;cdyU8&M3HMk?5p)8R<{MyoTtI?QuR&8Fe#ns=M=GomH<rqo{l>rvOv8wgL3dE=hDzZsqaI@YEa-uJ9^-FCo6Z%_Bn|(ey4mqx82l_K$KQaoyu=a6$V$<l`(D7btx|B8p7PF9V7ud#()CU#Io*FF9$}A(32oFVdMPs$yB*Q^<%L0dpJqlr&E}<xU8(xEO@s2tQ>x!HYofdKnRuIdg)-yjoqO^Yx5(>5c8I1JlA%B=v)>pRf@(!x13PPVQ?oY+ma7oB%Ks%*ibOoZ7m>rzU_?l(nc7?o&eXMDyzP8y0R1Iw2%@baX^$_4|(%Gn;7Pd%d+K+b7Wyh^+u3P3K+N*n9+}R_-$CR7dg<y6e;6mec@F0p7XXb-YLK^qc?I26B0@0W0<R)q)y|7UJK4uuSQJ8L`Zt(Qso32l%1@3vOeJXWV6m3PF3AB%!8IT1$o5vj5L6qWH7#JQw=Ia1XYbzN8liITulrppu(65f-K3`Cnl|++H`eRd%(qdNKmeP0Di1*%~WQCTa6qxy@R^@GK`YmKPQMbPE;Ja0$P)VtZ4>&UsDMa7$3;?_syDyx2+Y)YC(j<&OTfk7iN(y(c|~&vDK#5=2W^<b})A5a}2d*=cax`h#Mg-=I{aCJ}+B8DLfbjdLZrv55T(yhj@VhNavKyn$uc1^$I35fna8R;+O>18mtVQg6RPXk?nEhTAwW$*tK17b^=z6NuRP3Mmy6a24C`05kq^aFfZJ+<S6Zq-q6xcfPQ&T7?S_p;L6;+9wel0T0+u`hd>VP2}Yo5->VR!aD$`0#r~Ki-kyz-eJ(n=q&(|zsk~CK&hP-sG~!Snc~%{V*}7N~z{8{TG5;A>KyCE=wYlC94q087Qe#mzKC_#FBLv47*dfLz7@Jm-rfd?b1J1Ep?~f!^(|9o_vw%H)-}|n?VE6z$#`tbf8I-9=k~4K8JfB_%dymak)>?pO2H3MWZ^dI1^5wsig3eJCXk(Ga|3NS_kh>rV<k88p3_Jo^d8mL?K}p1PScu|rB2v)sLeKZ8rt^zT0M}9~evWU8-*Z!rzOL^!SsuJ#lv$>8Q3w$Pz;#s@$I7FG7zd5yt?yyWN18HgEb0?);>Cqr%5xQnqW+;e9svtpSy#QvEK+e|H{gn&`@kRMpuY0nl=@`{k65EmDmeaw+YVAjMS-2NjFXCi^8?0BSpawZUg$6?o+!hU#6dVMp&vg3l2z1D1SKqS;-F%89-W#^fe^OHA0Dv>XiaIP$7>^{qG+k$Yv6I|4r@@N{#+(D8s0*_*?2Qedjzb3X_lxH4=)}7J}lS%qh{0pWvr_cvmZ{SOC^edOt!pmwYhj)aqHO|{AasSnWQu|D0XT)?W-LD#zUBo<c<>~-L3I~W_D82w6$6N`-o4?I&+up?%K)3ybZKYZfFZ*9K))}Lhgve;4F1RH=cdiL3MA^(PQjOy!N4?vYog<6@3hWqU(@LV*=6=j7#7E`(pGdnE24P$hh@4mQW>#G4qbOi~!D@?2bm<&drI4x*|G7WYdaFh0&4}7!*;hliq0=%Lk#j=z%!ycuqmMWF#@kI1qLn=VkR_5R}~?Cs76RS)znE_i?Oldtd;l=le8Mw>23=g}0ctj5ndv&*Jn6bOMBXy>aG#hAR*0)`X#UEIiZ64ZHz!5^L@SKOd2n|EAgIKX6u`md&|TBsXgRkF+wT2zQym2PW(Bjf@xs2wAGmzY&+5eAQHuPLx{X%M_K)pG1e)`Ugs27fpqiJ*LH0X;XDY0QhZded*!DD5{sMk^`=6p=#SO3^S2eD&km6XKfQ;4^)!RWOS%)*;jhLgNgweqC+AedVnC!JnL<x!LEWFFOQCvDI9KB-Y$pGk=%0AuliIE1sMdM$<9Q-dX;x7p~qTmG`0Aa971&OT-Xwz;Y+{Q2xC88ek$CR;T0btQ$qD4E=dli4s$GM(&MsO5Hb#tnpiGqG)V*MMcLR?h|L2I@Phm>p!J<U{+JRw<BkoT=H-fAskv<#q+eDNabbmI3kQ>GJ2-0GcS@C}`pgVMR+lxm$7eg-c~!A7c<yk-*|DQLIB(7u?fco)mpCv?(`E}SEy7$QumJeUg^ZTyC4~=^432?dMCC81+*?c%Aq~4tElY=Y<t+v)7HFPx>|okNbE_Zjco!c3j?tKi$99I{rqkC3X)2$Ecw=~+VF|zcpruio*wn8PP_7)H@Ei-4)6{8|Ml}^xm#LwqD`OQ5twx8kWnHFo6WO*_q?Q<{@6{8}Nw(BThxCXanY|8wI&AZ-kp-96^t$jn*U_47Lot?zL;p58#p|X=GkB$a-zq^YHBB@U(r;3xsyeI*#+924#TD6aL<isyZ{28@bn@9$*&5C5KbiSSbGYy?w`J)mzq%+4jB*|gC|z(REQVpl+^cH-X~ho3VC##5a7s22j1un$v8>G)z~#>9`1NPZFk)K{h@^RRQeG&U2Gk#!!1ONz(8QZ$+$(g@-~BaLyrm5BWcbcj5Q#a7p!~DTDOi<TM~NVKB_J$we7;rZ|Ck%oJflXQ;1641{`5aiC@1b;*x4EK#0A#G!<x22&{kci0Q@!KUx4jj4a}!;j{cQHj22M3W<^wW^24APExBAgWVj0n-g?=|P0d@NvXZ7{e8C7cGbZ$gv#f>+YQR*7<74bZw}WNfE*ZyI`^<XYmmS{m+@kvD0-sPoKL067xy7SBXNr}qPkP3C|K){f-IKK;;TsgX>^dj;2OTG~dGN;2WIEpWRIf0?u}2Dww<A6_q1SIk#!$BAIVH+`=ay}Wi`lviH0x#B0?+C?ay&F`O_1gCw<n+SxvGiqUCEsJHXsUOl$i+OQ>h2r$iBQc+fHUSakenH7u9H?IvU=|MuRQ7V9AS&Uh|~s-`cUwyF}<xtHAO(cq`+R&D=^)UtDCZY7R=A)@w{AeyrPvmC>`{I@s*$8;SdpT*rW`^6roiQwEOkZp|5OM#IQ`)F-@=N#wh}aTVhzAO6a-C6zp$BMboJRtzpi9|gPW>y4hR=daXyx52F?s~+5&cHlmVOMe#I_Q#gK(7`f-MmXE2U;#TSoox1q5=;5Iy*~n9AAX;f1|FPHI3K%zn<xpdt5u7{Wlx1X(SnxJBc=K29h1~p?&lj(-u72~1^#T6^pe1fT9XE&btVLH9k3^K1ks61GzVbpAPOjWv=Ia(+Y}`)COWxbpaBUn!WlIc;30&7*_qt=dtVc~6;=M$RPU2gZ6BjK1X%?j^+@zX^T(~truqwx({N4(-|CbDi4I`|u(Au@n)b=3R%rg$D)gJJP#)W=<j7LN)LbDB7;Z1OrfyW`)0c6b6+|X>1x!EUq|l)rJIvM+V41R;sQ*%|!c-9=tNGn1OnoglBkSFBzAo;v*x316Oh%=gZ<dpCb7a?7%6tWNYEXHUb3Iw1&s@LTOFK0J5$9EDLilm^B4V<W$rNEfWNf$6LA9zH7;QItMkU@$j<w>hFfZH<BvaY}NQtVDQz6Ttc$#tBW+z)zBU=g^%ltxJfk<}c5b~~v<ymB%YYt|tK`S=spUJ<2msi}2pJd;4-2)eDgUymC0ry?JT~&-Q>ZZ?yKtoxUzE2fC*tnkfDhNgo3$K-EcorP(#jXXMriX{!uU&nzO2kpK7xvG1Hk@bL{>7&ISJ1+dX$4k9?OyEjSn^??(RvRXfvs{~=U392J-F0D>A14pU8!Hk!`aC-Kbmk2N@zo;pCBsrTU`c2&!fMrxUSDw4}R*4mUFVS+_s{Zqt+AF)>Hsh(*Qu3fIB_kPRFDH=~eR`bFvj$;i=M??LQ-|c_&`~I_eI3vt0stq_WvSq$u-HESSybqea**M}xxPD4xlM@WDyXFFbQyu;;Yn*-i!9;UHSxQWF4qemlwn|FJW`FwV1prlds<ceXoEzRq)gbSXR4vtKCsDd0Pm2N|h14E~GiZTcVY6%$ltGzm;ab;ypg-;$P!HO{}OK$SW)qP|V1^@!t4;dCHE{EagK3y-=>J-1Oi7Q1#u4xb<)Fd@~K`zdN#zR+kgY7|*J-kPAEgIT<MHwynDX8}t?x|5Np%euj(5`kKA9G^pU)mC*l$*h1?9ystvfD(P{Cd^@z&8emBi71@2vsID-gS;KCJm0YI5;R0IS(-l>^^ih+wzvTJR6+}^!w`N#pxtWH&Af8AIoLsYSMlu`-Zn6(-!{1c50XzK8RVHWQ|1;_D?)Qe_-|<RPIZKitYmZezXNHqK%H$!`tzze&@_C?O8^D>qzCLI#Ov!AY2{d=B+W!t>F0t-rQOO>r)<H(yODbV3tkDPB4q=?EWyD{Uu{_yU9IQ~78U#1v{0(nGee~GM42yu9usA#B*v{k4Z^<zyIaO*r`oWhJ7k9h1hTD*1Vte|g;|VX;5wtM7sTGVD6{u^0V>K@AKDgH{Qc3P>}e(7QF)X_b>p68zZhk}YwuAY+lc1Li=);H5047R=!gKLzkc_&K*=agqv97O`1_hAl<_eG3>hA}&7%o10G`hlg;Gc!6~9k(ZluxPC#;+);8h#DeTZdK)uVsS8&<WQ2c4LBm=^z(8;Vo`pQ36&`-T}%lGJ{Iae0~jHa<Qm^{)iJtTSow<AVGLE8F~ga?{)03%d3*>P!MndzmfzVEQP|l$vZO7-?a32<~^te0Zd+APq4@>d(V%zQwfO`;x7L-{P@(bd+RT`fu=hn9e32>{AJ;QV`T|nij67TA{+m&rhIO%!&1|P)V&PmZ(AGiUkQL2N?;mLIGv1t>DO_8Mj@fP2Gze$eJZQH6QGAwYAD*pmprz*szqon#}|#r(k&`u~-InOK)UYUChIBlQ80PPC(v7YHKURu6mfT3Yu2z-9jZ;M0>d<K_C_{9DyYl3iOv)=Q~y&F7Pk``3#(3#v+~;M$(0H<TK!1yx@{d6Z73!jf0psBI*?-`>^PFRP}8zq@8N(2`H$&mGm~qU@x5E&*Bx=#AYvJ-^IN^G0?vN@Sp6g#G&*m?g_4RMfG-dC<goA^-B45%~71c$$19pB%<s=@;^cQ;B_C(u8!=6s<=hxtO++~u(0XAy?^&Kprc!i61yYjo{TiC=6sPl14H_&e4N}t1bp^ErV5)bE32v_^_xCuYwwURcBKGLxk-0hB{t||N15=8xkPmwjEqNA!`O|}1J|+0h38p<zpnSW@9cOUMH2q)7LtWa9%_h-vzJGsV3W9R`SG>4tPbJjfaFG#Igdn>VNw3Zs-QiPo$$t~9eLSH%4n!P@Z!0CKwzvL5mJ{OG>`yU6nH+U?Ga?X?Oi1Wn|v-pcZ_Fz8To{E+a)zCpi-@nk306dj4ZsK2o{LMs=J{5I&Wv3E9cwj<VEI<;#96l(2c?^MBD5C3Cn2b+ug6csk3=LI0n|1SmUgePIcNTcJdW%x|P`MF5_KqQA^2^#Q*uR%yn$9#x|vEjLI-0Hk&IvLd>*x&ELfqAS_+T-%;DBu~&&sw3=Uhwkm$aTB&Lo)nbmqnA%zpWSLE|5pE?9`L>}7+k{(UI+g-og<)DChnw3mN7jMmghQO1WFV+oHwY|5G-KA%0gi?=9Yw1%B3?3pG@~WKH?@^;N~~AEbEK;m?r+*w<WGJssQ~S#X-D)^D2Tk_%6+v8h5ILuPt^{+tf~}S)jpQduW@l`VgEwi*-zUBIGCsybt@JEa0$u0-VL3#Q;X>+NNl)7z`I9ybJQ=uK3(PXR7HkNMdb6eKx`J2z!ydlp?zz9BUXq`9XRmja(SHiyG?x!?9qfpeB|?2|Lns!GgCfi>~w6vOOER{4EBF%fwFyrpYYQuEbHu=+Ul)UNSCvh>Qq)pZLrmr>60D@lz3d?AhbqrCdXOVrjBM-$s0^X?z;@AT2e$5tJm7#NfT&<O73HU(kjAOuEic?;=Z0~!A$C+9F^>)&twOPLAEmH%&ffPVm@O0SR~yFsMeY6780*Sv8e}>|D6Q#O(c~in_xt!fdM9u<t|Qqm_bZ7VAKLWBs1YjJkZZBth*&Xf3U7i<qkQ6mg02c>LWz=I1KkemD#9u_LmaPi^wc1?>_FlPO;^O$&irA;m+np1{75CPTubWx~|DpRxTsf4KtA{@LK}a7)uEXy!=r-V1OFS4nZzir(6#ni!e<v=HZKX_v52z_^0m)A)G`h9%WBSMCx{KkoQ`d13Zf8Iq&lVxlIgnQd;suqCI!i0(~tE-7*>$2i7xWX*&^~x8e_n4*S%q)+HcZ0LMc8T0G+MB&VT2<TCxXB4e0Q;3jW*Ruvs+wyvEZKoGS#$@E354$`1cBU<29=U&ramQ85XVCUq*kTBDA#GYt>)IVM*SCW;Mm?FN2@~OGJ1yc(Gk?;0v&(wV5cTLngjX#@^)JkUuP|f){m1?#rTL3o+Uf|6_$DMl&OCk_tGTksY&zjJalemx*_YzdUA?6??2LfOeeC!RlP=K(U9_iRe`u1iG2cZy)vY*I@pIUUdPzibkxxtH@$@3y)0kQNk)G1!7cKV;LwDWe1JTgk!mTFWvQ0kIctk&K==<JCg*Ht^IST8FOO3%^GwJ@`vFUKa1#D<G}GhitKC$ubLWu2kaN}qx@eaFgBC#NUB9uMc|pKd!`+MVR6eQ}vrYd79g(+%1UHV+x%IPSdVGK94v1vL}YJLZLNFC6S9B5FUpGFfQ(uXBxyA&A<=#Uv$56dCaHz9b3UkwDN=-p#tSA**OiXZ2JKh(<;hZW~U|y3Xz9?Y&d$kP=c-T{%wb-93l`kiGF;ME32K9hhB9IX|>yWw9j^<CuKixDb`EzBy!)x)CcLb-pl_&O;1Q4+{r5gkl}R$H$_z4_1;K{Tg$b(q*fbT9P8{q(XB@BcU@04Kk;ChWnb6z&|oz^QK&bh5lbc9LjybVM=KV@Sqv3{OE%`F{L;$Q1Mo^_gFC(VtG@{N@xKy|B56B6~!<roLOnjC#4iKjKR;PUB##+ks-KFUFAS|u=u7a)5ScX|I#kiF|6yw;*Dt%nY;FGc#2L;!C0oVi3Dr?lNhaAt5TCI3~^XQmbIZ>nj#v<OM^h+GTr`SlEmzxv>H2b`@ROK8wJH^2)(w(e5-$alD=}}G#y_N7$Y;)4&BUP;Bs$G^+>`X0z}AJ1o$hp_M{riL#}nu{><LCPz2Nm%w%7c>AhfCQcsYG+^@P#9lZ-$zv$i~{3FI;ZhR!k<BKueBo55b6=P<tl<6{JDOxXyBxOHzt5Zh8V?<y%)pV~ME%21awnl2S#2W??=3c+$qWM~E@U`;mcD!weoYUX00=3w}vS?9}DXYUTuU}q_`dxT4HS+Mpirdu12VJcde#A3~BHk((o6>6(uki)f<|2)P+$Vap=}O&gZVT@RQUBbik{62`Xx&^CK;OL=c)04rFCO~Qiyx9e`6MO-cdE|zaN+Pvd*M%^B&_vUbwCJlj4a6+qo?n3Kc@VOV$b<DTJa@ogH9Q;ge)i=#}W--o?J`7C7@siM5ME-IA(({&W=Vx6<zv=RA}^iy<y0q@$(DVg1$CV4BZ+#K+r_nAug%hCHDzJ8@@vYVUd3SU4q5t0dYd;LO^QFSquC|++3&}EvgueN~GI?d4`_zeHI(emL|PBNS+f+oQRhU@@ix8hRW@1V93P&{AeohbiX(fwhO~MI)(QLPGx78Je=2(MkSntM=}<2e{dYzu^5qa<Vx6C#=ji9bU^mbw;GDFggAd4p*35BtR+z|n#$2yCLyglV5)}%SVSbnu9$pV#!G_P8!Fqt7!Mbe9E;eei7vZnn{rUn;52{(YrQ*Y#>kBqf0uH)h7%8i&3@&vT{f(Z1o`7c4-_ccNoctJMjAl!p7#!Bao*F@YJ3^Lj236~eyqTK<hlE~o;(`cx3p45C74NBaHg@Lh!Y@kep)5^kyu5k-z;9$bf~(W9RgWl^Z|z1_-GRGdA^~&Q;AkZr$eTaWD4xgry$6RL{2XpjNVX2C?jw+`{y^snH@*~`7tW=$azn*9#+V1h1ntc=%g8cUI$s?j$d2pXXo-Dy--aCrJ^KBjKyUls}C?^YJp}&m*}bNw8KVVcaJeI7PDE8QdK4;QmFK_vFFh`f3-n*OqkdZc$J3B;57>Da$GPxT&#bQ0xSZ4|5M^XQM!7Dq6oS!nnVIScO$I0OApB$WA9FWR!AzL;1Qey%(_X%A?2hvW#8hwKj*#{_@LSNY;&gO;{Gi3b(+U%bD0Z+z)M{3tvUTix-g<M3Zw*Y@R{D?b}ZPdnt{wL=ZBj*%3{!A72})hr<EFTB^fm$B@KYsPeR-USDVC{*tN-CP|nUGNVU-A;hn^Xp9ES0DFac}_X5`9y-wSGYD&jT?ESs0^z><fZzQN)1UrL|YFyNG%|_6sRGj&Sd6&>AuUJp8ZCM8FikO~(IHLx9jzGq8$GltUYFK^$1{pr4CN^>qoG1$rf3BtGVgNU&!~WW~D%*f#NWo2)u)93BbMCu@WE_&m2I)WN2a(+>FrR`j7@=T*s)oMw!oZO)jTtA2cm7~ujra?puW!uMAUApt$-exddcP1JX>qttfYz=0-(ja?*H*$NfGy!hM~1W@p8tRfwVHOv_EWM_usUfVKE=s}%Y-Km!2#S_XDwQgcYaQDgb6=zJ<6cjabA;w?@vI#b5HYUW^e)o^j+Q{nc1CC)4)lve8tUvqCDFRXF!qZp+>ck3MI4U)FP~)n+YZo5|!kn?bN9k3Ac2O4wZ-DhQTFi3BI>OU3<44n1qg3E^fN60{Qkv(sz`F>?~4R%sEQ(B>^dNs3R-mME#<3jdM@0dywkaIQ=xJZseuFtEuDwMSTB0qfX{i+MubQIb@4Wez^h$=^@C1$4_MOX|?NQqJXs`xr-<&P{fCgAVk>S*-XXiBR=J1BsG<i9_-H9jHz~Or*Ig_BbnqHjR*hmdzh&PKk>_EHvw4g&ki*&OJ3;i3Cx5WDsGx&85))7X|4{VSMkop)=1K1D^77Wezx4Q7hK4YJ^tZ#HdS0})10F6I$VCVS`R%fo7_tMwz2T(`>U5(J%yy_zHDefFi5~9HPQa=i{(Vcv(pOeFCPyR<p~Ns^T$cTgC|$y+r)%{pP2~q`md;0HJyH1<d}`UmucZ$#a_CAla_WkDQiLJZr~XGP1q4&*kmz%n4<=6NIqg!vk@q1Ow`fwA!2s^Q_?GlIKn|+q(`dq6pKt5n#=1AzAX%D3JoGJ3B3-pz``A7C9JcZM8vi?%uAta6>?dUtQ|$vcDTe5<Azuz|LLd;AXIveM+!+>n+(jz8+Bk0l64bbRbl#YYbDo;Y}GK|O)xak=-4BQ<1|$^Om+IuAIz9Bpb`jN8snaQ8wDM$?3rtk1-c<26oH24&}e3u(J0&t<t4N&xks}y)%`sSosgM`-yCGr%SB(2MKPU&plS(;4McCmKYd%ywMsr8hamW*>n@+wP3VvmGT0Qi2nw|nQMC0N(#B692AYtp?<miJit1tLDq>;ekIzxkXcq_3%x?EYuN`1KFzuz}7Gkj65a@`%&E!h;oid@+^r#mZcBplraWYQhOA_VQT{Y=1;LGH7<rd!A{x^rQGF-6p0Tb%53$~&~L|=u(F&;SHBO~z7@8b#o#;sruh(q7kmD-~z?M}bh@Ifzj&N3FLRt+z`m!dFdJoI<C6<Irz1_Tx0-|8Ca2ZC=eA0mnXsA_!+fy-y7`O9Ti!YN+M==PF}+f$O@GDmuxe_<l{&_|GzJuK0dL*D{V%FtV<S7-){`r4+Zy=U4ctC}~mxF6bSLfZ@`5bv}1XCNF9=Np5UlGFW~V%UUlRDVr&NShm2Au)pz)WteMbAOKqVLNfL#pJI1oxeD4M1_BPM>~ve7VWQDh2#<a$i6U|^ZnWA<V=m_^m+Oi=CU^Q_QikI>7CyyUbpgf66x(gm6`12#Y?)jkoL_HSOJN*+keu?J=Ms13FTx5F!bcIi$>JN<$uU!oqw9S)$9W>axGhQ)83Yg|2g}d186y)n$)R}5**T@bfWl5NG46AIv*xHQGl`6mORC%pL!6Wq$4&hhkd)_r4Iimh>@u__$FvzzNc6WKJtPRFS^pet_4W{O7vPngel?Xr7r9mf7v9*Om`%rs`py+Q!Gd5J<9Oh0Zr5@fTzKaFM=|?tpB3%n;=>}Q-cS?xH$sFX)zkGF9MgAu$=Xev6Bgu2eQ0EJes#4z*GQ_(D=;v1fiBIj|ScBr(+mDcr65#6bbYsH7!z;Q~%n@#n)Vot8>z(p?xO{yAG>O5hi8lS=pNs8iQQEEKO}cNs;mVlxjA`c;->s=MBN%2Mw>Jx}xA?D~Pf@RcQIIO31GmTv1(35!#=2iI634gozQ9vq5gzP0mv95V>@WL_Rim775{)o8LZujQ{237d{ic`&%}C9t<>DkoW_2gJT1cxMnSX0xT|!i?_znfF(IVPtR}RFzW7qL*sz5o`L;BhX@tDNN*OP&N7Uk+ZctB9vq>ckqKJV-Wj|=$9ucw>S>5eF&&%+F5<zx;LUff1+|Y&DUSy6(EbOP3=ukru~nbiaTRE@l6pj-p+Td6nlO+J`i>DHRyb;26<DeW0aaTJ)Ye3)uwQIDspf}$;<oCf<Xd_WL`W>ez-(Md9K8H>*zNe<wr3^?DC2FOb~w1sY?WaKIoB$;^9+?_V+MvJlIAE$3e8eVlLxRN!DWyM?v;alG2#Y@a+>2!w=x85sV7pJO%6#4@vV?e@b|7cnJ$#@Y|WYE*H?(GX-<CpzNChmG3uF<H-zIRi6b=O$5Zna^Dm}0)?QBH82L@p9E(73((0N?r`zXd3TSlJj5r_m{BQ8#)%OdZdp)NQ4J?hm40Ji-0{d1@fa3Ual-*MSB}UeSN4#MJ&#`)_c8y$gslmy9^TCg$qKk8mlZuSP#31Yx_-7Lj&r2EcfVfbp#6SG7662u&ECn=pLWj`oxPZZ!bg>rOqIgtfE*kKRDyh?NuLPf-OG&Z0=3YY%d>l5xWkIi@=#{et%djjDEl2}ST6xVR7m$j(QYEOkxyM9IRWt&MIDf_7Q9l`P(NlX3Fg(GQ69i198Y?6ItU;fo_#+iix$J0h{6%jCXhcF@YjqyeoDwzJ=wyVp5nx^PU!qI?EQJR!rG%E^OkE>@k(o?=r_0hk{+G66CWYb5rF!MU8qZ~&s$2ZHScO3^OTHINk};G(i;R9}pu321EE2_W|3#Ef&orrl?CMLL>=pr#@?lAl<zNV|{R$LlIRXZwm;&Y!Mz34i$99WDWZ?SvAcxTHV5t6K`1C7{e62>xs*>`C9EKpne=P7=5DF^T$55>?3($)LN&;~iiGWf~MmwfrU4Ilv+#CN`5=<epGseXBdx_Fz_yYIgUsZd@CYpX0*j9$Q%bJ56)@b$vL=~+EEM=lCJ_k{b00PBMiVvbXCZ8E<T2^a&-M!;pp7{+ItH^-dEvi~V`mPnu#VevnD`kxhmIU5T^m?%b-muZSvf$GUF$J<9-HaMHg~=HLaf0ple*eLNYM-RmC1``nK-(Rm#Gvh>BoInbcS+qnL=%aR##-896N5TagvJS4|E7ZqEiRUrwoDR`$1p}4{7jHvGo@!`JDTXY4Rd~yhFF5^Cm%9qs}<go!`rz*aAlbS_nl4AelctT2V<<jC0Qh6ST8<V=DvD~pzI^KA@i)JP8iarZJQkxJa`qK2=LP?5?5+m+)}}E)}-LaviMXPP!V_HkrNe*ZJQb8xeE}gdG-D~@Sl{<J!hef63ZX4PQvX6nRI3nrx|CeuY@xRe~gS-mysqW@R4xrLnK5)e;)D(7En<ynp%W(Gfade2ex!T##013r-%+R6Dcjt6Hxa=0I83u)jq0_sAmrJfe3CR5V1gxg)J4(TaSZ>mw`++n5hP`X78>_e^3?K=f0u$uR_F%Jr%b<FF_Z^M20h-1ZiFdhQ{D$+8A44XX{3HtQqKbRcWC4Z-3F@M30u3bSKk5r73#`>!u@_&93~AuzwrOt%q8;Qbq>=o;f_)`xL}7${@?c06D*e<;O<`5lGv@iEUH?-D9=_X>qilNep<rC=1;MVaT{sh*U>%02D~v-{3)sr0yx;Wn`^|%o&H}m&Fl>^@(G5aV2lTR5(%IuknI@@(#n4e<w=WXHiUVsmLfTW0nmJ#o?G8E(1+<59ZNs{H1BCiu;hqr<v(Gqw!8>V1n2@HInb<f}j37yjidgZ{lyFTFL67Fiz9E2#n{!XiYE42^~j)gm=uF{4sApw6uC9R2SL86r?wZ56y!U#IuG&n;D@fzEQi;EhIBzXzHFAI!=PpcbR3p6^5UfEM0#}T&QSD&7xij$(HWsR**ot5Fr-KN|a$sr0_wnzzu&Rtk+nz8$*}S85iqLgWE08F)I7-k*&*)6n9Onr$9jK+`+Yn2c@I~CmzB=g-4zU7!f*9LUPOGOTFv}+B!Sk$&m5CyE?$FS@vhDyyZz;ZHWY1&e=i^BHsU5S6HA;uTr_RlOO(tQ%bB2%$&o@5uQ~QzX5u(G?C`YD5j~2^CzTBFSjphQiN$2EB@CGR}wrNNt=IR7{JN{q(yR<;mGx4`r%CnJt<=c^as#s*M_fpP2(vf@#zq-Lkq5G;T7T9fql2hQub8P9^)F*Re`_VgpZmg*#zUnZ0&Ow`Y5`GZD~l8UQ=ymTLS?8You8gj}a8lpsxZuZa<EUbhX+BM26%h3Z5L_d}7TS6Ns`UVE4w|<OZCgHPe%TX6M}LCz5w%t!lEpC-h?H<v{r)(AVsAXfAo=eQMJNwH1<~umWO|4VK8pdunMt9;8*ym${H6=}y*W_B6NTT8A6z&FH8iO8T7z9xl>)v_|Fiy(HEfYpkeE040h)j+jzQaejTnv0bFNBcQXF6p~%)Cr6?UfHf6BL8@@GKsjzrL+?~ZalZV-ylo9fh(m%VS_r#gVS-AP9{x0dR`kl*v*9>hjzds}(>_ss`<FvhiGf6Xx^~|w^Al8V2`u<!?Sur<Qgw3wY^-NaLvg)+;~GRxkK}mBP8d~&U?X;N&NdL+Nrq43GAyP?k)$mz)`XA#SBK@(nwLs2W@I_QAl*Saq!j_G4LJ`0LEnXOiBq7|KR!k};YT>bu$fn|H1o{@2`26Zmz;E@M}UYkSpb|zNmlg=b4a+qDGtkU+V`C<T+@IK(!EvbYlm8geHpnM%|sC*2X{ksNw&#!t1`8t&~gyefiv(>@scFtvWcsqgYc2=cdr?<Ow&q1SD+3++JG4>be;F1Ix682PUir?=>zmin;3(E;FERW3MHS!$>yxchi*Jf)Xa~QH)2Lb;Vy)C!^WcC#0)s@WEZ1^%>NOuQECZ7;-ndkDGz9&rSK`O-(BP;gO5bul4(SM&KGQXCMcwIe+}Znd8vQx7LzhIAW*7}^K3HPry_%l1PadbqE%7w`Cu+`(O?&oo<#wDgk9veoGo;QVv$gdDwe`jhI~>1o=4vMeFT?m#=<!n1`dCYd18T2<*h#J!)eyTSMwaVT+*?ofJ_1XRfF1vR`7OB$Q(rasPjuIDN5Y>guZ2O;J>oj)f-5)j?3Ixmgt?labz;jJ<4V=>WX;Bx-TsSSc=G3_i*q(jE7MudO&XFUQB|@JW6T~wqGvCYEZ`Rq2vx++74m+;b?`)iX5<)Yi|@spa$I^`^_Ptczoavw%M9=0AATS{=kg5?-~U|jW!|zlU466$u+;Bjb3A%fZFJw3vr!+zD|9dfd^%gLW%6^F22)JqP`q+L;B~`5gSjxUwKlYo}}~C)+k`Kx>dH35q_E65%Lku)1R6|_<|SCGwQry)*v{8Y<=1f69UA<h0rR@YcaO}ZLYLJ<${vB#G|;SBKBJA7k)fTuGBR#abguR{{ZqnS>LJeOE|w!*)LDDCH&*wWurT#*-^vHcF(=oBh#;!DT#~$a8(8vCztfzsao)JsCQV$*i$99VKRPZm%x<cT$8={D3;1y8Ttt($W?-0-=-`2ev0?M;wWIeiCluP(B&Z>R!}EItywh@I{7!}Djcz)f?;7^nXe0y?Eab5*IwA*(8^+9Bu6&ZJ!b0PT>kN1CvJ5Y@uAl0p(4_<nq@Cs^>L$IB7jqz^u21A#MLmJfOA;$DM;6PqWy)}@Et3zM2UcC{;h1Q1+jL-f}(d{IS#&b0neS^M@HTdB8Jc~m-<YHuw1<Aw>FEel}5Mb*<VlSow<7xJ;{5TlUBz&w!|sZa60_Fv=I+}DMSd`GY13l`g@h_Q_pj_T-SP290QOrNG8Hm{-W8MTvRgL0jhpGp(vnikwIIuNnPq139pMyG;VW*n0A9%hx`?EcQ<1+fs#vA&qNhl2Z#4it<AoDN|d1(8$?P9eCFAh+>pJQP(&_LLKilDYEHY5{wj`;<Zwz!*5Rho%ESk0=mgkwcZf|LGrE})YcL<q(KW+xlMD%Xsa3OaxG)zzJ<cfQ2%<)?&dWL<%H5^h;m9H2!8A?f(MfXA3vL!d_AVJEs)ubE^W|aPF)G2uO6ZY9!!7p#*&C6?p#$5I!pU@Kw?TarY+o6^>=UMJy0uXS#cC${;tX#StA$D}yuj%uL86hi0ZwGI*}U23bZa$IUTcI1rYoLMj01dekGdowXk^>`Sh;02vK}s~d@LO_+KE*976U}1lFK-RfOFY#3UCX+gm{7_7rryws11)y^PscwP$EzSEs~rNWhyLDJ^~Ze;Y3NCwL_BrKpFE?Fgc<SfH<U^O;VdsBi$liqi5N$t%S>TvETY^B8OduR9*qO1?8K|))2+QhKw-I#E_8B{KJ8H@rW9$#NL4u4x=29_RdN+TNk7TqP1Kak93y}!J+#yATrT6!E9se>aU$u7^`3VNe(eB7%%EFc_@-4!$2E>or>3Z9%W&>K+Wd!GZU?RG^{B6V3eBM+{dbkRx?Fl8lY9%TgQvHebRi#1)GD*d<V}>1O0jdqdaF(*hFKj0DQfaC6?dD%u>7E_C3Xi-h;N0(O()(w(Kfc1^z1fzTeB@7<=z|U^1LGA8A+#<p4r49L+Ma&=OyiB3mMk<EW#W1$Mlq-PH4DlJLR>&njFnRX8_BiKhe`Iujo3lZ|9wU4Q%L*WoMByIEO*RVzTYV0dLRB68zSQN6k+HLk|4d0j;|y1n6zK_L@lfCbL&tNJ3{e`*(<%sSeS>w3BM_0StGQ$VNB`i|abRICE)2lO5eM<xn*MwU8jdJ*@#wr$^ijg_}7FAo|tWc^_a;jldLy7E13)~=&XL(3LFS@DnoT(?O=paI-7TX!&KT;ulW>#hS;Rtni1=c=2ZF(a95wA2i2!@&5MB%B-ElGPaD^?akVs6%SGu(^+XK%PHaA<Ohmb4||wKzE{r<of9%`Z&#sC+y6*2$pKBfJ5@6@?*CN&=guvpV$#OFreS?^w`RmMV_7&7p#@U`0w+3s(b+hpe4D#)t#q$%Rv%vE;MLBl`{VMj8?ddYBRDBDd<sZgl^3^pkMK;=6~3cnHi+LI+}5;>cyzUD9|02u!s6_buHF4ph8boGB&m|I<sQUc90M`8LpzT5_id5E1uc@%q%5%&Q~2oUm^~56OIlU%mLGU+!!oMzs?y%>lzR^DjKOJ;9SNmhJVpR3R^PIrR-ECbG@xKvFq%jBr%c=%u@5+{Ezuq^T;qDFGoJyzCK{zI7jvS`slc6iQFSZW}Zwj16A@ocZg^|w|HgHmXK)-S>1yVN>Mo!=<D`l9w6iV$Z(mtsO8_vKD7lDguy|=u55y7V#DZ+J?aY3j@0SJ$h{J%P!23V**PhjeEt0TtG8(Qj|1Od_%8n-716;GQtE<Tj<Yb>hv%>821AjCQdA)L+X`i1s#=TyssxfQTMU*Yl@wzU7fGPjcd%V3>^92Q6>L>S+be=>iddjkOMs_K>H||@H6I6{I{LzMZmuF0U>NZCsiET1e=4LkYJ^EL{m&Ld3%pM#q?mR<coGvf@&zpjcfh)oR)$qf3@AlX_-SLM6i(ONXyASu3WPrJphhVspu2%Tsi;FQU>5Bq<*Be)FFi;l9pJymsAGzm>}6kjW~kQnky}D*_l&m>Ft(Nr>Bn6aS5w6qD&+~GjVd5tmatqd*D;dM-6<8B3Zn`fRoerIB8%hDkV?q8{O1l2$o@kmubQ+D22W9?G|NxajmZU(Tt_9BQp~08c|RI_MOqS(;=2mjXeXi#J|PJ7Fa||v*+TuQumlB3qb=vNUi-20&@ef|aBMwx4vX<EcSDlm;H73uKBHD4lK^{%C~)GDK}s;m(1Q=5=t=P`^KKUKHV9`Cb$xaSJ`PBC9p5<x?AUhNwp&$iLDVbSb{uUrkByA?HQoHKy;cGEiP2HO@}FZXDu@bqYYyzrC=1Z&{+JTsaEZn++36u66+UCB4*z%f?e)HDWQWyC8&2xT2}>_6nn<e{2xmX~`}X_*@FxNa>2ix;10n|9ZP$x#YC=hei0oIbqkYS?#%e(~<Ukb^CP&@DI_HZX9<bOb?|Yir*^TUoX<vO7h>wtF&G1fvsETVG09rC1c7}t{&(Qp0HY-O6gy4PXCe9#2NEKaKX%a_WY=0R04B#-ohQ>#nnvtAPiEJ@m@YDKEeVPB47pR&Z_@s{l2h7hrW)kSL9(jP^9b(u!=q17Wb}QRRww=iqMYH8;LGJzEfTv&-aR49@T==??W?jqB#u(o8UxXq4ReK~rPdFpewrG+p8#EC1c(7QKM3jeKbUh7PP#3|);XkRFNYs2qc2;}9vqf!p72mGN;QI)b|14k&B3^9bI7E>oo7kf>o7g_Ji51QQoFL=F-ABMIO+>GM(nJdyg7r9tE_`&9j}Z=`H=Zddn<UCPZ3(wHI8n5Dk;gTtgcV5>k#hBJb2+4FrBu`9WOE_J=6tbg96~jZGo@r%=EH6!#q>-f#o~(I3Nw(tB8lAkl|e`wv2GCXBNi_fN#8~ssus@B)32zt?^{+$2eAFn^H?6JsS#s4{|sYCB5(i!0*YJlz*;<--K|zJox53(8{@I>Zdr^7FeS+B7ew?a=o4Jq2Fd6GV4?%{w(%($7oyj5X_A`g&)p+mvpi!OEUA+yvupAmh@ARmXpUUyQVYn0)Ihty8@E7}fKZuTo@4*vE}SW`#!nsT_bwkt)>>p;APU0Qp}QS0Gf9R_WU|I<ciR(Y(uN7eHz!HBG|%E8Dn?7VD8mEp9&yBfom|8}?#iFSU93De-HfyGFAx@U_xuh@+a}c@0aq)$u=3<4p^~#plu2v)E<gwpyCmzv;$)E6nK8YiplmiQc?5W5P4Qu36r|GC3jR%eS3V2ew9G!<Or-CE-rcLqJ2G~9%22ai#cWPkZs44q!rr1BY!(U?>VyHs&M}^zr!IC)H)0>5dusi*4>y@fg;ps@P3r54dZGBDpOAvx$aSS9k05jvlq>4%4kZawbH&{*ie_)ia^vx-;?SK<jYF(FL+7EXkO8by)KvHvm(L5BouguK`{*usi`k>;kD3b3xb*^y+bWc}%}qqx=7j@pVi<83*CkYMNgPnIRFa$`>7k^c>5<HW-u~?LgagXpD@7BL?hKBsA?Y;_rXtdXiYKT|MY{dN6pt2T7&lV}EgI0OXwzHmV9Tv7vUT$Ey0N4oDRvXhCaP93sZ8nEFNuZ{QNy5?h)1e4aqVD!{rmrMD;V=XmcXAX>J_LHYd;M^#FLv`=r3KRMrn$nCxE0<321~d!dqqy{B6T`T@5m_3+xBhhK1^1ooPYoXGBiNfeo+&Zn}yllNTn*Hnkjc;i^Qyz;$(Iphmv`&<`PTOV2l<fvC!fc|Dyz;<33tv#G%Uu|JjE+Cxb{bAJm2lg7j&?-R3gUEA|)7q@lrCH}G*4k@<)5E6Z7fR5AEDAoek=5L40*EF|zdIjxOnRrtMUg|(2(UcAXtDS^!@fsY}!9K7ml%IUAGJLB@ptJBj0#`Jcoi8qhnSNu;w~nC<8=IQ)8y_Xa2x?Wyu&+_woejHVL-8?p&uoEd<u8AdZbjR3GJvp^HWY1+`I)K8_psoP6^?s|G-=%T@)h`Q=0l)?tCf!WrY_a<WB~e<=Vqk8?ZD!20NXLspPSRQXfW~BUuR<=&<H?JAK}E)NF~rwu<3f*10q)aE9Y9l-jahqk$k~l9zP|c<~mBV=ZOjkI3_)TLzs~%bimPNIP&?1Az8L|h)1EwPo0Z+2SjyU8u2T<0Ca6u(|i^mF-kZPp7syQVIA1t5x<zaZ|C7J+UBd$gQMl(5Uzy8j4?4=Eih}c0%bb0H0jplz`aZ}7=w{LpOf3^w39;c0WF6OC!KFv;4g@pkqp~rPC^q7E3cj~m;C%22XMB2kLVp;iVF|r9x2^I4l0r$=`M&L`8EDHIthP7DxVy0(L}%dNr4Vgy+xQXs1Fy9AWf1B*LDP%;Y2Zvuq{s@C=D~h^Gt<tWU8|}aQ=gl%r~+Y_ioiEM^SrpzckA$X0xBfI(XIH(H0>Sk5Lg|m@|w5e(?eF+*BcUP`-^<)Np}zDhK!B+bY%zD1c&!XZ+h;IXAHoHgI^#SZ4R{MogM?(mg53ic%nahil1uP;vVwOZh98<gfAmjX`&A9?P4fp(eEBNB5{y8<Dgzd3Y}A{>X*X|J7v9s12{}`7}H9j1X;|=U_Vo5jRS|UN?yI1zD0*%Y{C&20aU$w=oVNF+&c-wZtmg-qFr3+q#4>-pgj3Z$ET05qyLe03P<C6aEtL*woQo(u$6lWwc5eh`ezO%1^0)Tzzxp&XVgKGWrpI<R8v#Mo=|S!P9uka66@D1b5T0_0>5Bw(liBivdV96Y4O#c7%!W*gls~=jGBj&Do}gCnxtlo)h?3qaTzXdxFD?$GadcX&bneTY48(>qM3rXtBYb{QAM}dz0Qf+9h2x|3xQ=SAb`4mbw4gfkcerNg47ftQrrLm=R;2i(4+&f*X9oCt>qRq9bn$+t{(L{I(-1?W)Qh#AXe&y5J;8`zRQAzF(~uh*t1lJ?(AK=R?YE$b94KU)%k^V3ZlUfc(NU#sN9uzT6U!1}BN-Rp*E_CbYn}^|h;<+g8~i?~Pr<U$Y&iED=NREJa!I>kY=W_=6Kn5uyrgcXtDnO&<pN%Y~39H!I{Zv{{}Ld#-GusJO%U8Ql(uvEhXiiGc%!<l4BHRF%-r+ri#Wq^SAqSpy$C&(5LgFh+hBN_^8XP|5cWlQql{;X8}ZpbI#y9W6h3I#oG%<Lu1l;T+1Tix_Y1AD%ZmdCJsa@P3Zg?`*Pry&Xz8G?anu^=UXJt9;HgM2}0Oz=2d_$*OZ&bUaX<TO2Tcb*kAQ0RAo-K2de1{EA-(K*?kS_(kc-v?-#$axeFFAT}Id{bigJ2|hZ4-bW6H3tQjND2aC1<mf3Rnd<5=0xlH-1`5q9In^EisfT93wg!dQ`g^)C3DIZG8DCMl*j8$$_VE~zl<U+HeHu74z#N_>Y#so+vt=Jf(A_>l>4P$M>sUwKl8h#--xbCY2coY6tNfq3EXt+rWQprW4V7_x(i9UlZHP2lh6($D9$`UW|375UnG)-``3S81z>4n?nx}6sI0Y!q)eT)4MIBn1DmC&nt~j{a5LE$4iM8*4Xv>j#-h9&87|f19M~R9pV0oxmIEOOhBMx^L+1>zxnY<wBrVx!t-oNhRj_5@glH&D|H~8nYyz0f6ArqItr8TLwB7JMu!gg^5?p(O(o~rUeI44!2v;U&aZvcE-*loODE|9+4Q3;Le)M&;n=@z%N%BIOi;j*T>Q$SL8a;sQn)@e2`-p5gvDRY`OsHx8nYe6T~%#NnkYTTX+^OY2{s}rG9eEQ@eO4{=EF}6duXS6)Zi>>bZMeAgHE8Yt5(_UlO{Wds3_)bJK`9c!LZZx=Wyn~9Rr?up1==;Ki?LnPN)8Fce06>OmK4IxS>g;LYF(cxq*QnUV6?NCi(k+R0IrbQw;kJRr$^Ck?WZKQI4b#L?n6WI~aXqeOv4&6r;sV)3z_5d&%KQd42Lzl>@f}X}ZD>Jc()xxJQhMlReYeZVu)wrgXSyMonE!evbw$`ENdLzwUK9%<ggg=>AVeNo7A5w<EB|NRtLW|{7imt+m9#8s3s}}IRR!zl5~plAa$S9Brs&q_Cy%d-j)*cvDr}}FV)DfRnTl|+%A$!v4ic9&gXF%dQpgb-+aROMO0ipA{z<9nNYJOlC;Tkp%#+q2S+SQ@VAW<nA~8(HHnJlp8Az^hcWI#DuJOgizeX`FGj6S$`U9Ra!6X)LQ_L!3?1l)Z2uQec_}3EDDt(6Im_<+xY6odsqdkW4!J6FFE=9c2GqgvA%xLu^<M#UhGsuWUMiquZIxLRlD46>`UiK>r{#1u)Pk1~7#~h_hRgJP_6k2vtF5ESjfC|#)_`vkELT0WS)e7D>K-bD4Nkm3HU_6>Y(;x{oF?yz$mwt<NZbQc?KJ^BjoFc1&kfqj*FYPzsD_o5pCX~i`#kd#pBi~r(On=IpWCF90t^Aa!JF-_PQDQ0Ccxkt!xk`mzb*7T)rb&pFrO48*6(D4&XHeI^WcxQI`Hnqd<7o^~Z?{XAy7E4Al(W=L5Abee9IsSZIgi5`q%Bh5U>Ok33GEm)rZ62qfg;ki3G0T$V?t!#iu%A^ui}ozMqq7Z{o*N@oVT9C2r1pc&gdERQNi(gmG%%e!!lM$Ta-q8*{D@{uDuUn!S~R?Vr8?Po18DOd3`<)smFi`J@3Ly98JMq#>$C<?L#<1b%uFuQ+50VIq0NsE*%Sjv-(t~-?dl$Jpxl>*c%BP(2_4-g+<9crN=xaVa=243*tZ^pXhO(d4XHLJLy*hPbLh6%jS@FW-2y=OK%4B5>!}30Wu&YK7#Z~^b5aa*z3wq?5UKk8i#~4B(k%yEI-8)ro@QqJ_;S0tOzmeYCtgKv*%6vNAkt<g9^E`hIa3yi8Ek%KQnIe0qj%S1QK$2&}>C4ZJ3wXbYt<g>FPoOk&=t-9&-!^@gZJA8NDV`J^_%`3>5h*UfRCFQQd&DzuuCJUy~dVj_h5en$Kq%p0YGSm*+F7c1(C8h9-l$<K%IKBBS9<s2E37lvQM$#lgb949%w)mA$_r+{w}(P1HCt-z3)V99LH|GvYp^{Z-YSl&3q8Bl0CiSqWyOx-=tvN$Uqu06%==r)t~a1)Cn#E}!@sB>m(jL{}i=8xymJP`%&pK0O^J;odzez3FG;EN<$?)m)7KY?_7;v=caR%@Fz{H;f7-jcVfWaAn;QN^4ZU9bvm2g(j}%JNg!uHsraui@@D31pYnv=Y}0g>g;<vF)})Z72F9M&GT*z{$ik-fd7lBBjQE`DX9)rReie<ribn2%H~8JR3EPez!89mk(izZ)QYyxX|#p_kzFprY*^>XFf!n<Mv5q7ME$age2mTl9#z7GyizARD*C*7C@wzb!(a<sLq3d_!8tR59NTnLLsQrwr2Ef)?8QcLz>-+Pfy%o0XUM(Nmmxe5cx@gI7k_RXB5Sb^Z)M6*zL4%4W(;ezrXWU$01>a>FmwzR-To#|(L*%`)b5>qk^79y0wx%`Y+WIWIsoXI25=A^A#RQZ3D)Q#jMab6nqL#Ckr!_0-;5PiuFY|6X;4Z&v&$0mZsL6d(mq6C@d#y!BWpZp*Xzk0vJ^(m$(}t7IG}=N6R$L4hT|)BUybsNxb)9$Lk!Q}+vq_5D15JUf{<)=6Vt7g^XD#iQq;`z8|WpSHc91?Fb>F!kzdOKUUnJD6#4P`BE8sZ-2mOki9mKw#rM&ZY`<dmZc|X3V5#pkJ^{o>pyqq+z(H-+YHEJDVEC}^N)Tl+2u#03A1qJ#e=+etfNVxGXv8NKEeduH<`{3~cpKHoYx!sw61Q3Tp4^U@R)4`xCoR30(8vjB6$0OKLA|=`<v0<9m`l2A@sP@ToDwVxF=fd6RGD*IxCDuH1hx!~8fjR%JIl5#zdLkRcPPbL=?+a{UQ8`6ScR1f*Lz8OBxC4*KXR&S=plnFfE901Qf{(bJzY%IV{y?qC_pYeori?#AdXDC)GR&={2uS{I}CCgmTYbZ$a#u$x^^g{<<PrWN6Bt-d*+7mV~_+sHCZ#ivZMhFwE>!kP#8c!Ynu+kFbuPiI=R~TYM1d9H2Uj*w2sx{<G;;_M$s~Zevw!NLlG;5LCqeWVMr;ZOfsb;awoZinViVOu;u210e=Bv0n8E&7&+=NOVPO}d3o*sM<S2($sn!AJP{2I3DZ?FjC_OeG1b&N647SK8)D7L2l^!?pQX<FqL0*kDKd0N*09+mQl2bopdU-3Cvmh6KQ5wDbK4w*dc;|ri)kA&6)lDyL<1N+942-y_3t0LgrHCy9Sr(hRAAshufrTHI7EmYTcR+1GN8jV^m$~s!w2FHozG)Cold7Q27EOH!bSr$e==2kCRAlOs?4#$kr8o$Wn@4WzX2%+%78)JD(mz+X@0_L$vv_N(x7TdOJi&A$w*u`zsJ5!?r@Q$7R1q?Xl7r#mzp?$X-@{~eA8zAoKYyns&br*=<r!JMUORWj|_r`fY)jlCU)XGGM0QEnjRd_C2M~Ba7~*TzjB=HZ)DU12AbM#^Uj6q@_+~&3Uqu&$9|*=0%;4`6u`guC4KM}qXqdV`pOyg;BfH}Do`$_nNb-5R3mx7JVfDQA21u1V`JNcj|3_R;Ll*Fcu03GSbmbE^;rD2{cPAa6Uw$;kBEq>pIHA{$oj*pR@-C&Rg+~A(gT{f?Z;EGzYmz7s75qNim0SEvj34tiZO{WA>qNS<^l8C-Gh-uy}*TT2L~gzymU<BDQdU;Hd-^Y^v%B@i>QXiLp!`|B{O(FOG;p#;vtfms+bQzoI}!W1*OGxNQ9`&1jhsu2H4;N3;<XFAPFE1G#KCk40B2fsST>qT1%C0^NYMD^Oj5Zgd$=00VUlJskKp!2-YSX5g8kne^4}*-{1HMXO%;dN*+)92^-FLNWip9Ye52nM>}92x*Ck_d@}#hbpAV>f6mI#$dD5hI-2cdcJp|^d<XNK<**0LtM*a~T11p3)t&>rf3sF2+Po!?O+3o&2TC4Evc7nC#!I3WUdm9CY4Y}7t<gvr?QAKDmhD_~J2!03-!b+R8r^CmT@=a!mn!!iHAkYWwK>sX1Sp&myrOHD()H~1rt{Ze*&LT-e9HY9%-@mmn!DF}x`ff2oj14kcK;gcJ2Yl&_N-hiviJ3S0GFdW=IVOA*YZ(j<S5L-23X=m>>!k*l*h-+Eth7t9c6>uSa(gU^=f3Y-35oEKq()zP&j(5xIYNZ8-%lBX_xZxDi9`DC>19+IOYXfro2=(CRHe9?`!4}M?n@nTC6jZlR}x5%arf}U3C87+)NuLHcZQr7M=`2Z$j21<X*_6^qv0M-T7K+{xRs>UF7aKEz@y)&m(K{y>-wzb~d9+*!`T7PPX(UzwX}IuD#gtLAUFAABz+c;eiAMB9PnZPLUUOHhts9X2%ZpHh&5!9sNPymdy=Wn^IO-W64^=V2`Nug`s&)dTwc^Op_4o3z4XuA?3oBrh#IrFwqVuso&NJ*%V51N>i0ut-evUu&toSq)OkNPG79>4@uik8b_!Kvaxj0c%mfkk~^EyMzybgS~;?LkV!!Mx~jtKgNSOq$1ItXrdT4`k0f4MQorBP0v95vgVf2^;N${(1|TKi1DGHIYy}GG#<D@TO*W>Gfd$VY9JrLANqb2|zg;Oq2A$TmXCgsT?bQPhZU3H)H}*hN%|j=ATMZMJ#}6l8HR=ys1F=TgxrPl+59NIJC9_ubXmv&{$r7c|AcO#$$!nOLK|4v^NRkycOE!@ukFMuA_E#gRzD)(JXVWBnk7FMuKlW6<_|y^|<$-IS?7}M#E^oCRbI@nh<+toD<2mC!<{GouqJtf|o40%mkL9FT7Oq`$%Rvivku|pz5tOlCvpKu_xyi~cy?q~a%f(`82-S5vBKfSyCoj>Tq%@^Mkq^$uUbl8d$_LrGRw|SS&X}EF8a6Yen}P^BfQ@oNzyL}C5Tsq?)=50)vO5V`Cz=a7XD_nGNU_8UGiW=JbZ6(ah&b2jsP*2gIPTbdvgvwz<%`TQGqV>NM%K)@oi%4YCp$`(6%3AVL`AwE!~N8-nRk<es04U<KAQk@FaQ`FD3eKK5_vdG!!VE!wBgAViqAx}Ksg>(@gxI@1;!XsARquT0ssI2yZo*6ZX^>XvU^9&<14d|qw7uDq<!DWLdL1Pcp1_euCKM{@rW`fdCJ8<Spv>g4*>F#9+;{)954J*n4q`m+gLb}soK4Pw=qj}%&R==NZ&C#k&B`QuG|J9XtnK>G97BNngNpJJdN(~no?olJBfMtK3c^}3PDqe0~I#@9(viOu=O3E?&1?Otk)6Fgqf^Lp_edE?m!kZw1H=QnFAm+(^_Df7x>y^!Xd*>qd-6Z4LuP^lCz_TV}27^+F`r51QE|F0rp1ZjoDW>-*Z+Aa_BJJR}+a52)P%kPsG7)-nltxtsQbN9#8(0Qn)Bo^f*Zc-7Ge`U$Q3Y)yX(WTCZOf26QB#)k0u;G=^jewG-E!!F;YUK#J^|RpO@85RLs~M<qjOT<<eykr0yMkna*kxVOdDVIGuIwi5nKoIcw@1x>v`Q#H26UqvN91wpVl1(d}=H$DrGy754<m2sB_+w@0=68eka{dj(|5iU~K2geo50^kr$f_z5r^YE=sFdqTFAZDOBsgNC?Q`qku3kt<A14DS`;&w;-YkbSuAd1;`VXYOyIU1&F-yP3{?bt2$C;W?6dwF#DWm4mZKXj$StO1#`=NmyPD#f@UiI5RR!nN>j2(Ryg*_S{wrA#rXzL<G6SP8O%!s%0jbGY(SyNQOpAaZR<f$M-c1N-9y9;4O0Gh-gVT49vprgD;T)m;ivZN<OV#rSB)jex6$3d`B*G%@jg;;)W4lDzQ_#^cF9OE>b9%Tr9!RD|y)8B)bcx`(@qDDa>Qa9ChUfFD3^{QAk-Z5sy}%G<O@5?oMlM6dVq=q$Ujj_SjimT2>8E)Kq2m6$=MtD)Tq8P=oL2C#U*F!-@3>9;j`uT*@;IsmvE4vDNgtrhhaY=RU&q8_kmSaI@Q1yXUAQE^b(%Spi=p^5W0)sgQU<6_Y5hg`(tf?342ZH-$V)-fZ~@r3_S*EP+_=_=E-6Z+U@$d5EV!}g$d#Fy7Isl?Bpf_{<JTc3z6AO?Y41}P-H?SklM(2Vlw?)$Sc4pY~Vd|jJpqy3)CbL~tXO|IDWOLmmoHUS;^d$bF&klIags9x2~cwA;B3Nc}+hLTf9=;(jl`32~vkgN{LpB#p(b_Wplh6SOfw@<<9+pZ8R`dAYALWEtcFEB6~I6-okPwrG}c}akipQ1X}_0VJL_^ERyARK}W_%vt?p{R=(uRyi4#)jV9OVtWU>&SJ|$-S;<Ya|gu*q;F~H%*(<?a6`Y_w7u#q}sMi)%5hZTOoqLx$*a1z>^MrlRQ7H8?bX-K*f*!xai_klfQTd>r~B3-ux(m<ypIt5-~&!h+V(sT2tUSU*tkY6PLEn=NI!OTdVh$RaE-(MjL~Na<7M00XUXa0Z3U02h8g?f@<L;OM&)bcESUt^vJ>DXou;uzVP2Mp{O}fuIPW$-Tc~1u|zr%=T`y?l$09K=>AA4%yA$Ulx=IzP5D5=`5)W0uxlWrI2oXqHW}V<H+&+X%B9mEK|F`ExenVe=?-Jy(=Irm-jopAZ-@0(n_93^-_zBmJ<rGXHN?&l0zqZNSv3Po7_=@{d~IPn9(Y)O)IxtlYD@vQmA0dx8IN*pO%CkwASTT0gEQFF=7sEvPj^*=Xz-0Sok%rp!2HmE+Tdk%-Ax&#-6(;=0*8=H5*`f;F4ovy+1?oV*LK(<Fa$KMZ1rg>3vgtd>L~;?{>J2V*P`|;mt*$?1s2)FQ-#sR+Md2(c&lG}M6xgNwR_k;aDPy+Qx!B7bqMibEL@5>|AuaGIQBOGWDVArOn$|j-WBG^b~$VZTkwAerrr7C%^tL1KHCq_b%H62!PNyMaqIP7;1j?B%vtxBtNS^3Q-ve1HDIb4tb!Ew#YwX}Kiz!ERcg{e<0`6SZVRoka7I|k!L!{feWL!(a;eX^Z94<LP5KF4dT+%LEunAxu<#-P$eAM!+NQA=^RZp>+a^t;Jr2kP*~*5JMSVbYnpJu~*)+4`;8aareTCW3QXwKMz?^^X$9<Uv=R-WL;qIWQjo12GpB*u7LxpQ^a(rl^{&}vVtK|AWJs~hLIYOd|T=$;40|>$h@jh*QZ^okOQZ>S0o5MG{;ho4}H+gdtL`G6GV#@k~%l+pQ^LEOxAH|+g-?RuX9+b2;=`vjMHg2&<Lj<qiWStTAxj0FXWf4N4S)K|l(C+3Mrv)$t5I6!vflmb-Q_}E4lJvOE<YJj-0>|%P_cJ$xo5GrU*KHiPNYmnKf-5E=JTV<ezLaz<gI{_OJdkr%LTBTEF{edZg=iU9oEMX*lw+&E=klE@t+=jaj9KocYukZT7<{0v7=N554mP+kQ5sS7M6w9q|MZy@c0M`yUj)j_mM1Nq6RvICGp_4<BsIp_wJbP#DvJzDKX4lt)kXHymjQMw0e8X1J<eHnk)%vb8y2V;vL+kh$h%{gkmSJLbO-i|r?!<H6wA-1K<RWj@1B;+I28?GgJVK11a=IqR;d_Jq*s-q;^MwPtCC!_=|hf$|9!Q;QIVYVcQN5ifZgEK7c9s&rA*LKhdnez6K*P=R8uVu{pbn*x=h5cLps_2X7K|r%cO@h)5qdg%b)*!lW*MM_ptRC?vyg9req}j3K>dB!tD#Ylb`-4xe}Mh?htlp7d)wtZ-r7y$!`thLH$igcj<ZO?<?-KCA$c9=8H)S0JC}&(rDZ)XVj69?k7Ie*)tvh+a@f+sx?SgjZev~H#`T&Z3je*`hlMjgaM05<oq3%8egvWLf%di5Qw{wSGpjSLyz82j~E~@&1(hihPH%w3%Yy)aW#aL(3Y8)3<e=Tw3yS`hYuJ`+otf%gc}$^euQq63GP9~UA@{32e?*hTYOC}dw4MeZ5*N-u`Kc(NH+yWD=~=amIWYc)=&#3g5g(9oy@dY`_ka=cyQTUyB>Alxc_I?ATlFV>edl`6OYuREd55<3oPV*J{H?maRGO*Rs~$f<6?ZCROHFFo%M(bf0F$S0tZtTnz)V0<%Qp58i{QJ>qlZOcGF;<8r^$$CkS=d^djVX{l-7t<ok|*X*zHL^Yje(VGh`Ttr@mR395>FIvBcvL@{OsNar6cj=>cI<AxELL-Z37R+I-32^sZRv~2@<{nnOze}>MZx<p=Y9LhyjbZ2pgi&rAjqkys|gCtZ=E9Ou;4elJU!ha}d1Ws#ZW^u0>E@Wzz$ufFuMeUMrMWo**c@er&iC-S_8^VvnanZ%gR-GH34?#o-8wsJS#3Ol#-N1AMc1L`Y$@OA(TqnejaPJl_Oazd0X9;}@d!wBpSwvOSSGk$Pqjhj0VMB_pedeksZc8Bv3V7B-LoWxXtw6cS8Hr)?BjhxAHiEZE=GWD2H;v<YVf{g1o{?9(=Mf|FMxBbpBPI>YI8XTH8a3+>)kenOXTqW7so8mCeSa9}d+A!T0U5xM=EU_^60DTcd*;yS6h&3}I-pZ_=SHZU7?U?;fOJJvqS`G9;l$)d6F}XG6?R9PwQz6v3AOwa^b>-w3iy>J{ckssd45<7`7BBCC<{x)4xm*W7>?TLPzwgXz*dt@-VdMlukF`5_n4@3>e<}&_U)2*Mo-VFCuwQ$8`3_LtzAML!R!eLZCF`24CK@`hVj`}K)1nJGL9LzwywW4LA;n234#VT#70{W4Njq!>{T^#{D@^JIySi|7A2_US#Hcc5LaRZz)%Z|>QguX2@2%1n4R$6I73PI&^d8~cmc4y;l;UUzi9pCN*!J?{2Uc!T=C$%XC_JkF-)F`L?}5$$`q!w9>$IECT5+MOh(|^z4H6Ys5VtLwls)5bq!*phFONu*PVB;v{v(5Z2#p@S}?P=`5cN#I~5;<0M57?@n9nM!Oe(Lz1&qb3~3ru`RqIe#$NFt|4$XvpmD&9@DL}2aTtjYLLkKLCOOa+2O9=1le{*VT`E!M9G1u~m78-^Ay9>Ma&c60FuQtz`{GXa;P87WH$B#T%ie<6u*rKSc6|8I_nls!hDk>$QH+@xJgyG_^@9j;;yFT)WInXmdOfkLx>>sniWRVPZ9ny8SSP?N2H(-N|JidzOrM=D9$<W`Z8yvozR#${Q9*f&UN^Kepie%mItuVPUe?`wFWQ0UQaA;Y_bej#7~b{pS^~YTuT^@ht81Vqhw3zJ;iY_j4FX7-h~QIpe&xY5CP$P-kPE0Mt-Vlxtb-q_R19!9ByDGpk_ATrcJ!pSDw6p)3fF`xWN+Snb2&SJ?Q0I=#d<5*)P`l~HS5y`(1@?1{nqemYDI|1^KMy6v`3httsL(z;|Q&PI7_WaCfbaGuiv+2g6f~LrD1gQY(Y$%vXvn`Jv2>me}^YnF4f_YkrtmLsJhX$G5<t{Niw927(WYoff&lHil)por5li70e_*)h(X{HS6_C2Z>-N7JGPS?8cFj>!BQ*Q6L7nT%VA%){$|-$eYKo@GLnVUq@_YVTXoE9vM9CX7}U}}P}KH{0t6r`u;eSO>dD<(paHizoeW?Z9QY-_RdE=a%_no_hT9gFY}11#_-R*xPN8Bu1iS^u1k0*;qw{r7@J%M(dtXgs)K@Y-&AEL~YxadBcttbzv#3i%X!joVVhv7SewtG~wh?)*Ogx5WJ6(QU>&WgFY6=SS^S*OJAz%7y0GV_SdG{>1Zx6Y%u7LII6ZOr9<As@U7x96Sv?z8kp*}1wocjqBv<JUlT;|?i6Ex~(O{3<%AQFgE{wP1q$6{*l`}Ev|a|GYBc{I)U-_RiTIsjtm07s-A)4X&+IuKEvNrL5PUL9gj<q5{Cc;dpDY0hXztHDVcgV{1#SVs#gxSqmKpi8fY`QUH)&cIrr36x5pm^72y5FAK^45;Mnue@7q2yB$yCP{nHx&KCnO87nwFCGk#K&OG&@C@f>FM^vi(P|1?w?Lctr2wnX#=AD7%}ap1X2Hk6WaU`xma;T+lVa$M`;6U`eIQlwOz`m4B|g}R-?2)Ah(H6xw*kEYQu59~wr=o;y(e|#8g^&6Os`aF2De#J!B{D7S~UEdD36Fnqr%@=oh!Bz?iom9%!z-}uT(;MO!=f7pt-SQN)^D#O%@#vY?-C&^lrl(U;^5**~4^Xol8sz9K-XXkp*1UEN`9YPbJqUP_(z29^5vxxjq@fT3UykO+&nyABpH?@j?LIG;kb3x{gFoI;w6faRH=w%{;5$c8+1ld(3-|;hW%OUEh6?mlY8Y_H3=}{FdhvE}!eO9a(fv#I}*4KI923?i0S}I^~Ze31SUODKwKpi^r5u>z#WZQ$^rhVzt<rcneVQm&wS>6ZG%QFv_`c_#a+7>&GV<N{!i29DBLCQlW4>F^3ZGu=lXvP@le#w1{Y%N*lbi3NqR$OECH37glD5QP3Oig3uXmd{|Apx-!VdHD?Fv))rrl_V&Y_$1M4gySDLJVEU@O{Kxpz<kx~RjephQyf%Qyu8dHD4i||iX)(akflm{T1r5i=q%5P*WYwx%7pE~2d<VD(8zW!ze%-%n0_`Fu09g6v4+@r!ze?xS^N%QAeXrInCY}M?P(2#0_UcN?=fFXx$?C_!gv3K-vxfyrMcMw&?IUB3zkAjw1?}<uc_x4$m7$3EE6rBV$UL$juqPr@0W@k?gy}&VKA`MI9Y6H|!)h}Wyr8rbRT$zd6jw3e?}`-3W^C9<Z)Xsy#2J+>_W5-MZrU9sehgc5&Vx7b*hCp^v><4_S4eq|ET}p`3?wU6n%90Oe}!`WyP-yO<x97DurH&VSgM!4i)kTO-t`QOBhs5--K$wp5@P~WcUUo8eG2`>+)$4+WusTn{9^QSY7v~$8c99t7ajhzqTrU<G!8D7z8LhfEWr3X-#&hch%0dQ6vM^-Y3}Is$=nsa2?mk*1Y@<=&_F5d{tDOO3glO}(zT03PH_4%<o<BevnXigg1w0b%`)C!yytSb2?~#^Q6DORfmvKTDpM7WfE&3udO)jHN3hSqj*|9Vk<5CP9be?T4Qb*lJAA%&0GL^J?rJF^drXc2?d%|%a#EwH?{HB!=TZ9>1xf5vv|Q4J&zDQX6+<lPu}KPDD~`l$^6<*?!yVj*h}9{n0)6XO<LR<&y^n|2HAk&wUn3|93$zItV2~l~kZ%hd?<-U=EM8Rb5U6LbVO4$|Td@t6hxi-L0}zf$Xm<KFVwFS<el5kSGu<cTAMSWrKqQ9bB6E+R1kEL`LF(<&r@DL~J-me%YPD@qNBnBkFwo(P74L$cfY>_AVuW&O3d=EV6SmiuyTDKIoE6j6fm1joBMpU={{e$gY7SM&J%P*j{{`U8AZtY2uWmQWSuM0cB(nw@B6K=v0R6^yyWhS`$_qnm9nxnE!gGk~(;-g6wQN#KY~4ZR7xAP#RE5=xsR(LB1?CE(aK{WX!h?5_a$x1~>3p-#VrZco7IP@no!6k2rW9g`&5@&JSI#LCT#D`$fG@M~Ti8ptphAZ*p%~_kLTS8h=n=A}?;___fy&>g&MX`qQnH8sb$6<aZW}g`pxIBhbOIL?Cg^Ggl@rBs`uIl{&_2eK?IK_<))y8H&Yn-%5gdH&Wk$wREC%gIVF&<pRG!n>_2(`B2t)jwIRg*NxU?_?l}L)nft}%%y<mZ;TiD`L)eRN|e9&QyrI6VUo9J7BrlApcqkNxPQnDY8l2l7G*hq44r(r^V?~!;+5m^6l+?3>DwY?v~oRvb=zt82)(Rm2_JKr=EAX)<PMc^(kfWgRdx7kliP-&CpFvCkypFsErNBW@lAxbf4<hJ08dk{8Gh#HmNVu$QJ^IspwRT(6#VN~oqSvTAmNqzh_wmC*GmThVe<C8n3UQ{^Fk#Os;aK(|dJ_%j@zN121+~1CHH{pBxNZOmjf%mEe7*y*_FL!QX-o*;Rh|Mkq=wyAST-`Ds5nPNaTCxZ?^&anc=7O5`dRQQ*=n#I!5I-!Ro?;~Y%R89IaqL4!>6$o`OIeYi?%U}N9r?{W)aduArdqUNp9G`DwY2G-T*TXI#@q2NQ>M^{ZKhhjNV-`1_VEh@%c(`8ib3e6B?oICRKxdlB}zE5f7#gms2|}VC0WnZI6<^}XNkbGN_BwF3f^5aXKaF$3EnKh=v83oF2qi)82G*4?9MelCkZz#i$iZ46OZ~n&a~)7Yk;fW-FCOLF9nfqqNB)#pkniLF|2o#P^@a_r6xWm0^5VYN*wmTJU99qPAQ5)Kxd|E6Ng7@BjvWV=IvGpX|A_immvo14XH*mpdpSWpRrt6%)8uMIlx@76~MFYuzb@JJM>9MHXO|k&$G@N$WWV`K7>ze7bwN)&)?6_Q6D_AVP*4z8akVpQG38(uBMK3HwMd~?aGsa@5S6cjwTWuqD{L{JydQd$dDwll<O!r&3nC0zr4+YNY-R}R*WsaJDJ0lvm^PaP@Bq4tX#%vt^`1d1&53RX8Hn6a}p@(ETe=lL+w;$e@||Oa9xknMZqdUFmVpS%(&3379B_C0Vmh%!H!b+2}T_#A);3bF|)q#X}hwWgleM%e`|W}f5a%xp^{w91+uR)faaWi@O?~$Q%9{~v0Andw!>3r_#E}B)Xt5oz_2U;UpY=ISMN^LY`QP2A8&#<Pn}ZSn<|=VNM`7mzx)EN8l)#(>?RxRYM@~<IuqV#U5qHDcvb~SoH<AlcPPg*I5UPM;L`#}9rv?w7ca{PtLv|)h>GlZDPD@@5htwJ4z`xasJ}X_4MP$}3FhTPCN7jV_;>Z#O*+RE6(~2{wiaaL1t|oG8im*1{JBL>&0yxU%L6&iMR^V#5%*OU+^aK~Xhx`Wh8{5dir1r(qs@M4wtXW$f1Cqpa(B9KNWK#Dogf$vdpnP9i7XxuGWBxbezNb{qKX}qQ+=rk)iX;)V=#wVKRjoS#-JodgNw-YZ~;#}!+&j0tAg(RI{d2*%h5+qZa5>*`JV6=v1C?DqI~#96=;I~>lbc?Bs<3~^SpeU;?FA(w*tm`@X?NI*jKmFeqCjdC8?jLLIy0qotU-Wu!cnm0IWj5_&>`^n$`Vx+(koL%R@`AbyK22b}MO%+g%OY7UFH|y+vX!2s{^Dy1y5)3+*6*>nz*u^gjszb*fV9$<(f?eyti?t2vczsMh~R&6Q3@X5J<Ba=%bFB={{gIJY8Np}M5nl$lei+$as`KbbA^JjGU)fu@d7g?bNeD)OQUUqmDC8OsdaK{0_!_3RFTa>3;ke_?2R1eFXw58Z-sY1ExmMA0WRpG&mdBGy%nYg$t^vPlL^qd*wLFS$r7+Hgw3Na-0Hmkf*A{37x+{X^%-ojIoF7!*WdWm(^Fwwgg2?&BE>{NT^2cF~IZ*H`rC{Vyv)c~(04F&(2zV!c2h{4ufYj~;>d8__!G@^;7nms!0&OeZ8rNkSDoqX+mLUybF_zQ<6&T}=GLe}dnTMwFdZ>YZtOm91i-$N|ocK_>#!7#%|+F$QW!)=(<u-9<(D=>!BEN~ksd(Jx|u(?*y`%qYe=cp(cI;EWYt{VCZYlrxI<3!e_$><9I*<1z?|kH(t&G`5vI#Hv4?!<ppw`L-iie(^1WsQ)}sQt{lv<--U)3jt#TDEI?Fh3NsEBl49UawcEr3RG3;Nwo1Uxvf_|rDdk+^F1vP|07-RbwBOH`R^&L(Ft=b^)|5f4Qjql1`Em=s)vZe?qjP5g|SAc4v4>Gr`-&=#VfdAzZg~Itr56)pbh)l__2ErS&xC4i5XmKfnET#a?iqy?_K^}K8~~?WOlDIb-_#x9@&D15wn3GMSPFxr8lsRuO%xB$f}6m`TDym8HVbd+;$woAESIPGpJ?SZOp^6gSV8*N`<D;F|>b8bM4ZzAqmnBb!6^=-_cp+(o^1Coe{f0i(gKiE}G{eTkNODZ`;O;2~w&O=j)hbT*OEwo+m7u(S*))2F#Sv4yW4y{v=>WKvMdEjpKn%s;0lM>~K$!!7L~U+KGMxz&!~7EW5@Hv&{MUW8?7sQ+GR0GTZ}DpCesSpyaa={h(O8D{YOe_BU|I-&VQb1-L322*&>#V<4lL^aXnFV4=!#McGg(Mw}u+Au%Bf^PsTKP-}wG#3XzmbVex`k#<%BW4@eyIlR)~#cV_^66p{9B`C3!boSuUl}kMNY|RFycT-v1DiFRiw(3o&S$8q>FIxTA#PJA%c_J&~%N?SYw>E;FpcX%B58)Wat)@$q!&3FcXe~2$oF;%S1qT_u4zBwNVmpoc7SbE<EN0~M6Dhf~)4nQSf;D^@<2$qf74WKj`nlSQAZ;_pm?PA|c8X-DOlbEk54Uk@-c%^kcO*TqCwW+`&nM8w6eoU{-I{gpPV@lSw?`BKz1N~gx^umLS&eXQHvE1eWk1LwEGcnZxbXM;n<BvXzZI@ePC_``iEaj09ZtpN!KP6*|H3AFZp$B*Vm+l~ACc8ivZ?LWhM-{UExU1A#VBz#guzQhucHv#equjvGcbj2DAO=1f+Uh5ak1mv#m*G)Vn3XKbg$9{TDb`7Nl*lO;a_W@<cA@LHaVIrNKtBf#`8ydF)JL+?4`ftd$OJvm<uUIp0Xg{Et~h58C>=kQfqJj;7%q{`>Rn6fBn5g;FU7ZH~}EXG9%WmCxE8UH2bZ<<lh`Os&zID=*2MH(<8`vX#5Ygr9|5Va?w~hp958VHI;pA>G9GtTo==RhLvWBg+*p&3_&~{{vR&iyi-dioVuJe;V0+7Q!K#|5|G(iv(#*#*AeppJd&a_Q7>=gpfi#Uirh{?AQB@H=l8neA+i_BI9w5frzcQ@#hLoCoOS&RS2F+om}+M`?BL~tp*ma)4)u8)3t)%Wl+@P3m%AeQ#Bj%AUB4|5^NNgE(%A)LLZz-NloC>$|DF`<Wz2$^Z@UYT9~~zC(mfFk=bjILHhgN@O7uwaFNkjFCc)|t$r4=Q@Q+aD$WJK0v9%1jV@6*mFU8*Aobxt4ZPSLFqO-ar)m0|MgfzKCs%8zG@+;ZetQTNq(*N=OFt%$Iv5<uW`ctFnPX4DJAqFS3v=_2(pxfDM<HYD^9d;4*Ra07yvcZEb;PE01sW|EB(6#9i`?bFvpT^Zk4=t58tE4HA4wG<IEe@6^U^)n)9S+#RA<!V}#aYiwLG}`K?rb%a4hRSgZe;}F^<Us^F^g(7XzYs&Jy@99H?6XK0~j$z%!q}qaCYT<afsEZAcL0+EHOPsG{L2CIQE%Z%1g(oDyc%1G{gfCe)pI?>W%XiRk?I&LU_AL{hK#Z=lb_b0+=qvD9@j?t?u6nRNJsX-?&``NTZG5JU21`5IE-EpdiU)MFPE4Rm=iXJkpIFEiUVzv2(2mCr7t{n@uy*)u75~w$ZxT^>l9XzT`vZ<CJt-NO{BKZPszUltU_GB;`68<C{-|daN@s?%r&*K+wIis8FKnx|`&TvX4y_b8~~#TYg-gVAB=Q$olcxb31SAOB6b^C~L?+yqf&NHu4fRNJ7caLJNkR30h6IO#G|d3hACi5{ha6!*><{2prXRl7_Cq&O!0`X|Z*d`?cb(D#WMywqUo3dPw*oGtNS;u1cN`2Q?n`1j(~WZ>oUh<0c-`+D>3DMFa`U%x7qa5iwC5D$$Q7EAdG;kUS~ZXM?_7kl~)e)LR61d5w>-<TSZBfKtwyFl_%gi~=>&M)|^DSWkWJ`+UWoZm1r8N%UKrR<cl;_$!luhY<@P@zEcHDE=>n>65(Ap)(K_EDkPK@sFVo^Z!wxg*HFsk-uI_B5Wi+U{fEiAcrToF-YLB-e+@R2Q&yd)o)qmCqm^++VF%*TDHs{2cutkA$h;-ig1U3(wz`>yPxW62MYyYp`e8%DKB;X@FJUIp;G9*{mq?`$<c<iNM}U!)_6pEWkwp+vJLKsN^I(8*Ld!V+|%tuhk;!DwAn_@Z=$EEf`&7)um>CP8YXnu!-|C2jF%QR*tx2-@3^ccJ|gGnR!XLeazGM0sn1H#4y~*r)nM9A;poJF*z2X6*}s8?RGiXI+?(}d?=Q`P+>vKO0SChQAx+rR|3JJ5{dDN9fQc{{+*90A^`VF^Hsf?}vddsH=+G2cLxFr038e-HhuQ^Y)P`K1a1@bDaGGx&@@)I5TUg?L)D%->1(s$opUn_I-!=S~hixdEY&;Bf_Kyn9Aw6#)=!X3$;I)2g48UPPd-Oa%DS(WtUEzTKsR=lY^&e2_PQwdg(#SXHl+f6CV0b|J;TEF1MP&3ea<fMcU8dtg@%jw%zl_ap<yaxBK*)ZLL<p3jr<(qSP}S^^6*JZ!LT}DkH9DtH$FA>;R4oXAWAm!Qc1kwEqOL*K?6W=$``&iT_jrW+C*~y~nu$QF&3~@dPJ4LMzQD1`7Kq<};J9JqofCMSLxZl)KzbcQZc@0!CB&oyI_fHXBf`2#?6s9X<7s?W%*Z)LAZ?aN9&9fKxsnm0N;g23xii)K!w<nW<55x{XbI7WF9tW21KnevOR>&$dEQMp1Hy~k0Em1D3E=fXYO-sd4SuE*UP<E+OXZ$(x;@m5f|A0F+z&dJC>St`Fzn2dt*Ei47YRsZPQjlQln+j!_})Y(NOAMa*YBPKxf`BtaW&-~KOjOP_T!`>hSqJ%mo*|Tp?#1Na46T32rMD0z-72sV;%EdbCDdFX7QM)a^dnHa7Y19dThK>Z#pFwqR+yz@Z=&h*xCS2zoGU^J9wiV_}*X+Y#j_p0hrRbG1)AW$6l#V_s%)HZ3T2(c1p4g{JBG`&w;<lpLVjaFtx<wPxQ`+7YGG}z*I<Ds!BKZI*}}LY&I|sR+AjL7#^qP5%|#-P?m4)RSE6*twt-^U;b!;*OCAj2F2C=nsZ+&2`Hebw0=vcQnHzKT|WYg;y8IZNBuDz??rs6oQD-UN6bB!pbB~=5hwEebKCeZA-m>&h7vErx`ZL<>S%q=sw5s{kLRt*b90(NqG%LL0>O(;$i|~8Yl(U_IGzc=$)ZiF&7T5t^8lO=aDd$^k~&2R4FI!N7i;vmPFKuA+loeCG&y5NlZEqhkjBz*tZd%p23Zki{zRPl$kyBZ2Sq|b60edxzZw~|WG9P6)*N-_nX0Fnt<I=zJ8fPES$Wj~3|0l`CU-uC%s6beEFgu<DgRjZ?Jv7`dQeuY9zh24|21_Vq4)95^eS*u<?6p8(LPj@EOJ@je~51(=hrPV+{64Q(3)@;YK+8y6W~r4;kTg=+4tx;rEp4m=U7>o%{Um4X9>J~+L7aN7$BKAwg%N$^}t;4_)Tq*Ma$S5^ia|dyKxNBb;peGCO-i3+trfz=xYv(wn|n3TVWNLx~nmP0X*ZX`!P^^P2640{#xcpwy<94>O3bFA*-j`2BlzAdekVm%%*9c=0;Y$G8tjwqVVb3-N^&na0DDt|J@mnbqijsY#JDk15>j%N~i1bso0rvYakwkXZ<S1TS5t(!d{-3+KCSU=8t>l92DR3^E2Hk5uyB(+}^q`mA}pjhAeN6E9%L1dn3Wb^HA7;Xq!&ya)tdA23I&?Wm4;aq`rX$>aLmQ-eZFIJ>J$4wo_@<IWT`X+T=cmWsS&-4kruYe5djJT`KW$4Y(aSa+vA^cX9kKxiPFb4EF+xxYn5TB1%*XrHV5OBYhIRX9Kfm@aUvrLJL-WLhfR*U-KQYM3?fhT5AprGJ+)a1yFjSkNK?0nP_+L-5;eboukzR$Cb1Etnlk=OQhDv9S$RWA^>wL9ud%O6122T{L^C)6@9b1xiX>ZGc&84B)aUF>fC5)UO>ci7{^<=FN=Hn1(*R+Y?#$F8CyJP0B_4xg_@o>@dZE7y9JL;&pc;26*BaPa5gC76v5b!#%%3^Ugof)Pn3Q{-P2;p95!V*Fu9D!3N#LskvHBpzcFY$feJHZ`?NyZ08CamW!verre#?CgfZ0=iJjhJLCri>viRBRMgItL+vv7|*?qR0%-gZQ;ThW2Fsn<SBd{iwfCuGBT}cB;qgAYO;h0WH&q{9}a76O?zk??BjRl8c1I(g$tbo>q(bvD|gz}2sLMV?e>XnpoRL<Py7=s~HqbGDz2pn6bUj74M?1OJIovKA6VdssAkrIP@$Ge#ip*K<E_J}Y4Ynb<D!Hh5qU@ogcu3R@iXB0!oBZF+_TOZ`43i@!~Ecv?cU!+5>`oTHS5XXiQbP;zA6x>((hkmA3kJc`Y=4Dc=UzP84&S^R)_DiwFGJY%rFx@>ON8$ZNA=&UeAtee+?f&hna;RVpq~}Ot>$`@!L)emJea8$IRvq1b*Jd+w*99*viSTs0!t0?IuBtUkl4GPYmN&@>SC^F<()W9_E6K5+l|<ayK;{}S=4d_pwX>`%F}LF_CAQwlVeOQwxdjcs44`}u;)an7(hze<6mbgL-;7|7`OJL}|Ms%x^m4sy0j|t(#UD-vel;=kZj0uh2h$iO{*$UvBuh^SfWp16aSOlI0#CUY?&<)DaCVJXSad-`On=`og!jt_(2@o-Z))oTT4@zSC^zIfs~9U*h4gs}sSSFT2?$k>C;WBfM5<)4Ok^{^e+`-8fSnX2I_WBab%O#`Ez=#X5UNMKF)Z-}RjU4%R@JM*7H)7`xaGNV&pHE$cHGm31t<*Kgm(lbTdV!Uytk29p`C{as<VAx94SY1b2XafxZM>k1tX+2OKg&yiNcwVRQ_?^-Sh5WqUY!>Ghz$#W>x_iC-w_clhsQh;QED$YnEx6FNMk{RYKgEj6d@eFakH8{o^!-^A`;LtWYmjU5te>0zL<aFZ$w2MMeE@KrC!X0Kjyxz$SJ-t+GT`W^QFD6q*ux^6X1ak$qSd+WB(eUy;S|nCPJE!Hj|fR%|)nKb9AzNAdhN63f#Z((r8FK8C<;XvZ3Ni(Y+Tg5atMCeD)sl@Q^NZi5c@*dNIp$AVnM0geN6kyp5IgM<dfCz*e|`Uzt~HRd8lka2UqT-%1D6Oc4;c-bCm!<vm!vICSG0+^T(4E@uEnG_}Tt|5BJicr={T_DqoePk<B(VmAyQZu77>fnr}EP(>%(PYocEj$1nFg&5oXqWmi1d>PZQM<~$gV^gHwp==Rhr;u;g$G1mD1f?EYbuyt>3yiEhx0Oz%CqeG0C;>LCghJ0FWD_8Or)0x^mwd9)Mr}=kn$RB2ZgzX<lx2cV><Cn#zqW?!;WmLkTN_diw#O~CihGg7THzsQ0d$hOsMmU%M-hl3I>b~G0&(7^Fslm$^wyRf~!707V@qk#-DRZxS#NV9B{QyxoY}4<UA%M!4AAzA&JNhF#Zk$wBpgg_<AeuO~z64IB3;S<M9}qt0!=Lkh96aR-KxI5al<k#N0p9O=R%A-<fSOyx4=lec2sbuX?>67GB?I^qD~#O-%eZBmuXQCyYO{-fO}ELy)OhF;2^e>_rXNOz0-TwPCW55x`tDSj0X&QC{`84Huncr{#Ku(6IB%x)%I;`YtmFDZxbawT&^&)nU)i?-w>YR#H|r6|v9y?LG*p?PB+Eih}urJe(w!1fM-tmgn<2RDeg&?gS+CRIiZRjo^Lns&S8@Gm!f?-lY^e&SdNA&7F&68fb~so9)leC*~a}eKg^9w&i)B!6lYt^@m)7Ec|F!gWD(co3~#PYZ=hF;Nqx8RqS>3Ta77kLvsj?&o)RDy#~v}?Cg1wjB9jrtjqQQWG=IYAp;ksA9<-)FRTs@nW8n~udk@sGd0oYUe+HV&KrB??4uYkf?3LYg{-%cS~_}{9N_F)n}qXhu&vP`;11Iz4gwy<VpS}{VECp6G$$&m0GN|b$O2sUI`#t{Cq)yO4HZ(}s~7$yo;KT1dMP(|<0kIbHe-D9U%1u!7HkZ4H|>np>>jsDtJX$n$W8sHxTnU$Gn1Qbu-wmJDy=5Dlp*tO#Tlx8CT67>Gsp$q*>J5X7Dc3lUe*#zS~+0V(u@ufzFw^J8zjznROMT}K5EyEi}-!SGD`XF6HOKn#krctOG@Z4X&`t`=vB+YI&;QlWb@&6*8E``Ho$;V_#|Bp6}F|tlZs#ggF0b2jxg}8X%awb$xj=gf}C~uVC|B|_2N%{#-Kr8Xh8B!AdU$z47=jBiSwt9*FR=`$f?Cj6I6LHK<ic12UAm|!hY^sf=OM^`?aIQq8t|t^DDD^q-dZ>mYi3Cw%PC@u9W@M13*dBd4U<W(O9?f69jtsP_Opk)LV>IrjIAFF?Pm+OtWj5Vk-gM2j{fN35prwcMzcm0gJTpT?V79U_X*B)}UJY)lp{u;spaZXn4RgvI|&>#lA0X@W)Xf@1FM|X^Li$Q04Ti)?HV-Rx}eYH?whVbksSS51)!E1TR|&Vj{ak8$y6ssEa77JO)0Do_07xdjpilpI1HI?5u|8RmtdxO)`i~oyFo%@E-XmalZ*hy}8j~xPmeItAjY8G~y|sL3#|@NY=-h?{^1@zE6@aH>Iw9ue*PbS+(3RLgX<i6~*;)u#)`E=uAP~s6AS%yE{cWOpCyFR^f37>U82=8#eTs3RC2}qPxXLj{)ACr?Iz`)2=TD(<l4uG>B93HhuIpIHY2E6GQ|pDCqtLDbo@Sf)!2TwqxyJJK|_-QpgtE(v2#%`Dp?3Y$^*9B(sXAMsGc}XE-t*$AUJ$&WW@eNL&M<XH1#i|DKLk9Yx;xHTyGoCCv%d`@BMehtWl)9)L4cnA$M{0amyT<a?;GR`{Fq4f1?l9(cHgw%Sg;-xNKD{CLYgOS5@fsM}baT57Q$2$FQ7yvwX1qreOSsHan<LoqNCag8u=^)4nUC{GCy`A&Og&Womny42Fj@KrpNcki8eAE`*}st!Z?zuQPCnv*Ey!J%~y(@1M-c{+IDs!2woE*BKdHZ>N$KoFGnf~;e{#m`ha=Ng(roHeSz%=9A-3Ya7xqNYzp#=do0A48>ZA~5t}*#L7Unk{_3KE(%w$P=jjs|DyNZ1Jlcf9l*GaD6)tQJTDKe`3Ras-}S$8NI^u(@9X19Gcj;)wykZxz_|rVv+}}2FGC1bdcG$CGGbzTysG5Aug{x%Zqzmw~EK5^a;9PXzyNyY`3Y>8wqhheyZ~M#(~F+X$`k|2$xV2Mw8JIohbeAuxX>WPNoR;uvP&)A_F>)l|VWmsVF(YB7h)(Ab=#$VYVO~Al-4=1J2%E_ECiY>(1l+u~=JcjRYeqGcz+&_Fp0i*-L5z08Rm20T~1s1jPee(fBJ*9hyWs!REFSDMcx_7B3$rTWT!noA|H>X{`Wpz1S}Es|VZS7AKhwjiys|q+`^VTS+|CTHgJ>tK{3`-oLIydKVbcn(zcSHc&0y#)f|7FX~iM6I;KrZLJi-(z}oU>C?_;eR8HrU-?O~R$fI0gA1F*`gpwOy{(R^I>j#&p<{C<!+ADrwCZjeKO88&@4wbN`a=7rtSm}QzC7&ZIU)mMW_4`wACn=m3UN^#ck_g>eONjm#vzg}?1B%)BO(Ov@;cWA7MumEL#d7q5j+x)g+)a&jmN3LaE^vX^Jq{|uqzCR;jxYks6j+T5plV?NT=>ux~hXhWJx4cjf245Enr}+$Wkm`T40zh_&(jm?Av}K3;;Q>3YL`X@-EC`SaRGmnr{#>v_*c9NVo(wCse7IO9T*zu!jK#7Ej0S<MnBjxIQoKvfTz6Bih`OzT*|QYl&IiLW#t@O_A^}X&D<41PBIw`0!Xr5it4`@ZrN_ArirY>*d;s+pex85`zv#|L|d%%hyEzuvCK~(ZokRm~}Mp$_xL3ZQ6{qR&loBHE(#gs0x#=E!B%-Z6BFXsgkHC8?yPLCD&F8)ve1@r|MCGFpH>cqVa52@j?p?#_AdmxlE$!Vq4><qV1jOXU@Zg^ne~DniL3Jz?2>gJ=l4$i;Ihkq!P;E<mxKlPG!<xt4?O4$wcMNgf#wl0Re;H9N^gSJQo;9FrdKkKnO`n7!x1N+JrC}l?Mn95s_Xqjow6uh-)xlh>NA{U^<vJ&H_PoE+1-xBRLQ!VKfIKSs>_OEOam`w4nfbIzSS~^LX$e;Td6uK?Fu3fPsaCh!E)m2J)T-3Jx9&jtH2~Vu=7jhBClGq@yEY?~@vsU}26F85fU;=i|fDQf|a-7T&FV2ZY2zLNYEOFq$`_dINxr$iP_qfKW-&F@Olp>pk>EKW%sQ)5~APTd3~Ko^K^CU;jLJ#I+9luNRm8@oD<)`mfeC=fh2Zc3-KOiI?ilOPlfU@H^cX=Hs&GtzG_$pU<6f?HcA{r|R;%I(Gij{?&<^*y~XFc{OIb<MpTeuVXehUwi7}rGA>2hv>+8xcV3GGUEGUBL3xFUb;4?u2fGyWW+=Fenn=*wat0FYgh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mU~l|296ONBDg#t0ZAyjCa=Deu(TjoTlH2q@;wqE&T$w#4}%MpAh@s&LnbMf-PfY)-qP+^&>_L%vC;8B#s&|QN=6ib#PiWllyds%&m&>!<H7?Hq7KPKmtq=~K1ecbKy}Y^!4=<w07nJ^4k$c;@W8S_g#t|=i$VZ`1k`sGOJ#TcUOb>7k5l0|@HoKW`qkH^UT!E|Z!Ja7czNw<J=LRlF7|jto(m@ALb7_6%DG5{Tws131x}=8cg-H!9y_ng9cNx#__}W9Stj+%)T|B5F(g-CM}~pL0tgWUA`v1L2&hCT6&4tV=6x`zo<#^rQd7kz!ch?wEvE@(1udA2eVCih2%&0+id$SO$!U#^<LND6AOuRcyJzW`r$~7?XTHEr;xrhN2iL{cgZmhU#GS=quxKFRVemW^p8Uj_eIZr1@bd1(9$6+6g;wOycf}F9zi4q<vcgdB^O|I&kXN*_`wT2rC&gBTETo7?w14~alO!GKF`_`}_g8^@V!P1P{F_|G<k_@!=sDBjpaxP{uG&MDiHNppyLu}yJQGF~SnxTK@NXhPlr1wGJO1OZZq!LP-%^bvI=7`Grczy9pO$Gbnym8vqLrS>N8x0IfIqh}WNNgFsu<;JoM=TS8L9EKuw<B&B+4X%O-dvQl`)(`O%T+;<n&dtJ`JQo5LOb}SG9_I4L3-+3nwU=4COm@lWn%JVmK^qD^?jv76Pp{M-Xe|KUs=b7TTn+2oaD!w9y2LDvQ}4-|{`_1$~szgewp;^r@C!mVMXg-y4FWjdYbxo@Rs5NbFZGJErS3ylJ1P7~kKzYObl#cd@}>J$LdM{~X73S4Qr247=FU+jIU8kzHLA!aV+zrFY7AdWb?mTryIkt)u5)Joj`^Tq?eq<h%?cDJ3FZpQ8J^%HQ6-i0Td|5FS`66ebS_ct8QFR3=cEFrh+W@}R<m2@WJUm`G4T0Fek(vGBmbWCA2Wga{FYN&wIVD1ZeI98eHI00<8zM4$&2A_!P`P+<auzyxw2VS)jb$peT25fG_Vun8!D@BqSu2oWLzCXoRuD#9cJzyc`pfI<X{R4PDlpubAHm4CY<v)V;XwO1L9#rd|&7H)mceJ111?Xq3ZoNryXStrtBPQ8xaHRwdPkslEHpgXJY_AK$b+Z%K9p{F3SbC;wf@4CkGv==j#Tf)T;A0Asi`91q!eGqh@Cs*a&k>l#`Wt`#MA@dU%5=Zd?QM%f!l}s0GhR?ATNl7^<ezZpB5T&#8JJ+;=bTQ&YeUWc58qe~&)4S!3sJD7;1FD7H6zZrFy<WuUn*JTXpC+X7BqWk!$+Q;)W?=RrlcK{ipaXMF#B4Dtg_j)*+4fGgEu~!5L}X8Y);RXb$@=Te#-@alXM+U<S+P*=l3IA|z_rP#v{kE2)tGA8x8qteACVKGN`!iy3d4qWJR63g!$Ji2NBRJwc9$2zerdSKpdxmgpPgc%;ACAXnK3}*0S7RprPuKsG3Pb=X=*gcXLk)WnnO!??c8f5eKp;9-f+NUU2{%itQ~E}sbb$Z+wJK79QCGTHcqYTc_hWfCVADWkf4Q2wR7^=u|{5JjCmd+gv7II)_m_c+0;}W(?e$X-N<qeM3m`8a@9Q{O9U-Dni-gjh_k+?H`K7^EzsFwbDtrDc`%BN2a|Z>PdP4Ov^fu+*x<IHov-`0nss}RV*ZM}t-Rx83zQR|u>LaShIeVqe%y%@Pgm23vD0=Jv@ETUKXcEq-5b(V&TORhKhfwW$2cKUK%@di2v}fm_uS56=Qc6J`J}!pgSl-SUH$KH(H}ac>)j5585Pr48>=4gs#Tg8;j==x&J5kcl^BbuA<<}9Cl*|Zxi)e0FB}n=Ul@6lv$w>DL<91GcyttQF18tOfiA{iEKO)ap)e}Fi9$L_&gXpS?bvx6fHV^9d|i-#cc)C+khkLLupdS|!E}{4;jC)T;YjUlL_Bp~*y<XhL`^Ct-Gkt8G&(dJrW2*)qovc`WQF5kWJ=pX(xHQCq+jU%lDfo#HtF4dtk;;I3lp7eht{I$;T#VdjFU;k`PiIqgrC`P+#|lqXW4l0a_}^rCM6lE*>w$0BwJeH9*ze_1%<>z7b8tLZ+u`pLYT}Q(3hX5xzc4cc8?=xY3iFWUwODVHKf^~0s9!4BagCwS8d~QVfuaU&`4a9ic66{FEjn$IcHT<YIZ{Qjsis9p7%X3^@ZnP-a_<bZZdDrc6H`j<5!qEd4!TR(;n@R?>7>gChgr}ds>RKRO_r)nD;4>#x+QTbg8+#52Dv-*m68Hjc)8Oc^B2eu#+@N&y?xr8b@V1*!r92ZLEge+L*V|m5=JShiMU&YSQB*iNgR=I29om1DW{nCxQw|SLJR}T<C?XA6?g#-{N+&P%<XEW3Ajuon0S&F(r30|6ul#aWOH{dq7<Hk|SQNwwN~gzP%^u3<Sj4y#_?mj;h7%_^Q_{=Id?PJ>#kD4T+sKYoGlWAtqkPoR$(jMJviL@o8Wg+SNV%UTMK>RFA4&w=p$SH=RmNbmpS5luTXBh^J~ezfLvz1!EfOJ-g4_6V_ndde^zqyI$)g4W^GTADhU%fzSZ4&D^Y7xxc2=R^MQ5`_#Ep*DgpYy`8S>cv{H1tGw+VMM~lR48M%D*ZPb5eTdPYXBv%-z4+Z+Te5MDiik-i8no3RYVb2nw~x<=Pw4#==G{%ap&y!QFum4X*3(|xUG3BcIacCg{yrk{`6&*)?X0OGbL!GXb)OrUda-ANPhyw0-A*bF%_$Cw12PPn3$`%vP<yeD?{FOs&<!$nnVU_WFHu!*bN80rJY}r4T9Ga{>|&&1Q57j}8|~%-Lx2q~OasD0YG_*{oFbB+AUCwg!u6;p(L@<KU8!(FBGI^~c_<zRtZf2=(MWj-T33tKw`#Gg)m^*0j@qnz<yj%Is9fE`a6Tv2?LOO>7<d?9FrmSuUS@=ye0bToczBLY_IEdRsXs!hIP&_JjYg?Cv4O$x4Oo$IaTJ{;RXK@qecd^j&-3wkDTBIbP9d|)@c^u#Xg)j~5FreRkPJ%k$y>>Tagjm7fM`NM8W0A=8p*}_u;oSZNhfzY>6TT~c7CW8J#>6zJ*A}cs)WT$*VH@1TewNtZ=lh*2DDMdp<mF3wd?CSmkDw%S6AqhYy7mt;6tc!cNa_|6kvF~y0?#hXs=2U*V(2ev01TeqwRupG3LEHsq-1pe5~CM(=ZR!DB<8pCt>g!&+kiB+~-Ud+FZZSeO+vf8%-RN35LTsoQDCGk#!qp7STwS$t#obznBPei*8stm3Yl#I&}At9xH`NZ^VEFn;}ur7}Me63c6cTWs<BX#6m)mLGt!~!*ugy^iJEAFi1>M86bw7s6Tg{)E2s{BVX&S_3BoHqT+73(?{zQ*IXT5&r#Ulk{Kyo`R8YaCwYAIb>}{JoAXRnr+H_Fdn=`XLT%P$Ms>xc(X90B{g%=E8ZkMuGs4B;m+hFfJ%?tW2d1k&J2bSEIvB@;Pd4B%!$_|j%fIoOkS0T!oyhlL@A@UZ_Vv$Bg-0$g<#}kbPqRU;9jDY1lt`|3_O9m5$(^5v64?3q%9(V3a;X<0kOT*j3fGoip~?RmtJ6*M&4=#Ah6yzBb>7;`E93cySo;ZKz+>$bBc3O=_Tk}LJhfi)<G{E!tH;6N5JgF$+*yA2wX(iCcm9Pr=DXygZgyu}u(yYL8+Jn<;pCDLD)RAa>jo~Bbu8f=2~^-npu&-W1&#zBa3rwtbZ8~}G#B-Z+0_!yQHeRgZ8?)JnU&yUV4;yV8n|$pPm_XqhKs^C;R?n7Ir^=rF6U)y>n^1ra|0SoV)Ho3Y1+xV1w~LRb4|tUj(C227Rfr*ZjlXJQ-0VuJ+5rC-ly(``MV^(#*!|wDoe-1#WdvW=Yd7uVDg$%d}fwrNJ8ax^^D+&q!N|Epd&dk0}Ec9FuZLr;Vx*#Z*27BUCZ(4cgX|+3jq-#L?RF(M3{hp0|}K2130J<6)?ag5)ptx0h9_9pb3!(G`Xe08WW-g3#HN6PbmuF0Ra(8<K!#9&SAs7Qc+DHZ_7kuR>xN_+io)%8Se<8H=<*qd8l->inTQ?00;;`kO0#_02mmPNyPDZG$2wWIjs-m0ScFk&*P&oDH@D;6k<jaf{e@v0000000Ea5?B+S1>jPVd`~s|fbe`r%_m#v;RNhBYUy>GSJnKX#_lK-5<yb&K<E;?Y3>tEJNF%Syp|*(nM3o}q4We$m8NPU4#5727QF`bii~)=2$<LVak|7f?kHBIFBlIA@HZdz%*y=_j0BY~w2nk$P>s03o>cp9}U_yzn<slXRnkQ~y)g4w7!~S>-sK$S+<B}<{E3-`IF7A>_>j3!Bh2zb*IZM-fb=Fy;b+5m!KRi&`(?qy+%T}g(L$4!PqdWYANpiczVhz+h1v!!411G`^@Z;^w_TP=q6jzpO@0rPhiW@tQPm~P`KRin*!*`$f^_<Cp6-`fQmZ%Cgpv(Eh0%;}ERqC%<3F4Gp@X-fAl8qQNo1z^9=jOc~!Kh}IewN^tu`}Ck2#H1be(fM`Bf|<qlCZpQaJ5Jh#D8Y%BNwstl{`Ai(gX|I9=20)F!73{R7(GgMiPXmDdi7iJ{6ZYNYC=ssolqiftk`N<dlZHIZtGc0jj<CyYIX0c*PDg@UWl%2F-;xb2;HC9oXqxRs@Fi2{wSrikZAG4$E;%`kKzv9;ai$7eg*(r<7zGsQX?~BUl8QBG$zJF;^h-GjpBwcA>~W!oeccb!*?X*=@b*RSD$|w&Wt}&mMr-FSrj)`WhMzq^>?+I<5aSQ@I6cJh42v&#-6^UV8|Lw?g_Wna+8??3~1h#VYX3{0P$i+ts>VE<&<hCT50f2Bl2{W(l{O23JaGNy({j7o58^pB#LBkOKcDi>8;|ppixqQi&a$lqgZI>)8$nP$0oP2LIk7kXIHQ3xdeSdR4g%MS>8CF6z*CX)VaJ7q9B)rj?HXMlGg-B6sqf^PB7Df`gbSX*~wBQ|hl|IZ$czqx4VaLvQqx#)`4coC{}g<G7ecT0R}VIc~pLW!+jJnU4ygAd`wVY~h3>91H1w$H=6@5TSJi3SSJS9?tk4*63i{b<lxGp*KDjBW)4Kaa1J*VYSI%zbnnPLKt~+3*`a-BSnH24__28CsFZ84O<;xcJ-oG0$tJ;Y%BU?q7n{jz)vLf_bUym*SKjnr@#dbgBi*K+<C>491?7OTWb6%BDK1I!SiEqNLPDmU*Gwn@rKx1!%(#>`4d|gh~-CV)rB_Ty;)_f4%-ILr)*{i#7xZ&JAb^cW}T3cuck|}Sko@v8Aq0f%P&L+Blz<xqN&yZU0t{@PUc_-)tCanGS>w^Xgth4XA;Y&*rST})TfoZj@q1FX2}L~=e|AUJ~w!UgGJXIdASF!Qvj?G#MYLY(K2Hw1x)XmQ_NB32MrhirbbDRM*R>P3SJYWFK!^k(CUqFKJTP)F#IJZCjr1`S`=#w$Xcco5V$TX*|Il=VZ7S}ZN<C}I%-0308fTU6Fpcg0{KDe6-#z`)DfO0bcaGuZx$WOb^W$*sDo;2KX-5LAseC_sl7xgLoy|f5hI_?u?L80-07NK?t`{}cvBnvz?Dnk%9Xj5fQ8^{j|ko;WnKVLBSLms-tG{lYh@t<C@ByjfSf%>#44BvD_F)ay<-rl+t~pEbNI&)E2o&HSrn;Q2&tvfUdc=}|C9iJRp1a?`5>;;rbhGkoOZmFow3RL9xVV#$HK$bgGWyWpdGF)HZ5=D8<c{lPe~(dsp{*(N}(?)0%!V0Y@n;0v2qJK==fmCw(1E}%X<KT8<5l5iZ$=3y+HuDV^7*j9<0}FWLzHd)?Doe-Dpg-|Ht6qQ{c$XxRz%3Sj_&7&Q%Ccj9tO1|29-$+Uv^vC5{=1h`U*PyH0lme+RP9UP`0)tJS7U$>|Lxf~+9;u^#g9)dqT8Na>=elu{%B=iC&%5Ly{*2O%Xj2@ZE({mua4_)vL`u7$_|vZrH&yYF$$yz)W>sl3FEb@SXH`?i)_0zD}ny~1Vn6Jza)Vt2HbWwY{8y*c7aR~*&k!p9$ccd)23UQL(9-A1KbZ}PX8WlSk>Csot+#0ZVQQ0shRJKNEBi<6si(HVutN&#L+@n23nO9QRE2?vz-Hr+Pf7?-E}J5#8Dr@LfsrCiSn4G%TaNz6*&>Wfz{@o(LQ_o}&!cnlHrt+b+ZYY(1#gIJCg)4wlVPznNzVC%BnLLOrh^3NB>T#-^Ve~Z91$_B@0U!hnlu+w;)YGB6?1<JxUhu4!{*GFK&j%1WL*}(?2mIRtYpJJ4wat>Uo4<KyrOGmCRf~8dX^gzc$fJ<3*T%}c_)epJEQ+D_8+c)^}$ev#?P3pUsEUt+t{X|fb9sc;)sLm&#V;d6F7wBGoF(dr*Vt|ALctwGQYJH-7esRffh(J0VrMK;jL6K1rTAiEp=({f4jN>4$fp(f<ESytvDCC2eyZldS%i<V%6MqZt{%}4cC>PZ-QOHA69W~Hl2#dLmLFhratZWTj3L=Mg5V`IMS|NEQO(4_s5}s(Ak-d&gv;ZsCVqy6ysdCN>dWtud`$CxD(6glJtzfd*aet@#-B5*NDVO61NF(PYtW8kwp^bMiNQ`m`#k)yd2X`fr4TC|_s1LU<2Z-%jMSn%Dv;~4b(3VuL{Yy^u+XWC#uriQdLo<9aYP|QB6%1uM*yOrtmti`9PBoGFGU%3$j~2Xq7J5Qhwq?ym2Z71VHOQ^JrMrFVQQD~Wg$rvi?A_l_<=kaS7+feZtgF^WQXdO}$e2Q`F(t~r5@c#1wfaUPzgY34=4c!{OPcAJm|Li@S~47E%2fwyG&0jK#Tw{A^tL1FribJNty_}tC$u@YoK-<7<<uUyCw;#IUCywdR8hv`URVnqz<LoWvH*N#q02zjuyrI!D$Iv&AQU4Ni?;?qUReMe+3f7kg#K4|!SP<WTHV0gTD&=rjUi$H2m4ZilS+Qwkzflp5M9Z-G0tYBpW0}C93d`?zodz+Yt{yfW#zSs^lRy9WU62}`q5PSp7Q6hP<FHGqf7lPRU|2LUjPC$@>AO7oaW_->+$pRwe(BLqW)F|H2vd<NruW)__q`+FS4A<ox(%fcc0nLCS*FsTVJ2DhbHTdjgNRD<Gc+Y^ja^|7|C*w<0y}^Cf>;ZQduTpKjQZP=a1E33Npylpl;bn?D_uTB8Np}kkmC|-*~F3{ODT%=^>5M=>t<K7+@HkL~JG1CIqY%o{x1swD^d3(<d-7m^myTX;qs5%oAt61#l&HRLroMGOXpRHWCC0x4JMkDFE}y95?14<rB^?2vr@$#uiYR)}t{|ZrsNL8#;s;*8T&c3^(5}Us$FarR(wm>L3&Bs67LAc_1*2(<l-sMgDTsohzQA5z52%#%M{0oK?|$9Jk83&|hs>MP-~?@>dbj`v`0VBJMUg9TZh~m@s?QX@teC7U6Hh_)F~Sq?{Z0snkC&tD4+1M8(t#HQ}O%l2#N+OpK$LI9am!oLqEiszJCW(2$7*^kHqp!nnLt^)`qQ#eF+k19Uup^g!6ZdGWd@FZ-ZYH1NTTVJRk2!-yJSPDXpn5`i*Rsq)2XUrf?%2fEcG%OmY<%<T`!gfr@L-{`PlJUg(86U#E_S*rf&OPL<M#C=B5>36P1m4-TB3U&9ybrB51_w+U3>65hRax`sGt3)^!-!K%0&4oMfK|_vN@^UJ+WgW5ukT|bm^-R|E=&BLUf?!RYXmu|)Ie!%c4xTmXwfF<Z^S?0b$j@h1u3+6pCJM5*IC;vLHdM!Ie9F?q*<F<>?rKdq<DtW74=s}t0K6zh*JV*RCk1YCVT%N$4Y`}GDq2$K90TY#=8uN+A}+$Pjim}3FzkI7964x7X8wXYJ=+&^-HXGiFT``e6{|*LeeLBCywxAHX7>1Jn7|+%{&A|NSH(~$h1IjKg7W=*@4alhv*N}_`CLM^$#zjXFLEw$9(!0~(?Hpb-4%*D$KL2GJh9&#=`khGp09*-Xn$4f8~k~vBO>MRgb{!;2q3^`x_Nzo7_-2vHd<y$g5}0h$L)Dgmo&I0O%|?XtU6FympbE^H5zj7<^)2tdBV!3G)aB+X!Eoj|J;$o>{)_o%W#!C_t8?*ArT-zFA-VZ%dODAGp~bPfd=YgWa_jF_~SD*@plwlxsq4_SRSte>*zVY^Z$4aAT0_^P_Jd)!(}eS85|3|PvzHVW(ILdE?=D_AaPzQl{HHXmF?gzAxSIDZ@K3A@t9P;<*cZID{_a0R2)0@dcvhM@eWc{<eU1g>v`R2K0#(5m#Wr%>5D@vjhqtW-d*Pz>cxd_A|!ekO3S&Zf&(Kksz|w$S_fwk@SaH3z5+oS)xA7EM^VWUorZq$sJ~Vc{V)R3E*~{LrNFAFWY`C=AmTo2Q9C4_Ykb9;E6}#~NsWLUN!&<4H>*w<G^-yHm*y2^o2KD+PTO6H8P&y)Ux(Y}-GGoccGC&FG`WLre2CX!y2{Kh0i58%+9*ND0>-E_-lA+^Vzs|m>6L>hAA<I~oDC&wA2VMVK}aVg;6)kXrz$G$G+v?bo;Mv3Nq`tR32vt!VLex6qqCj;Q?n%S;Id{dX+opG=8G{BycY5_?Ge|fxnI12RA^?0rcxT^H(I0DkQ=e%&=Kb(z+TU3rX01(<W$UGvVXCwpJ_p!83QR;7P~dydAOU@g~|uS!-rmTsFw^Ciey84cC8cWa0(5~2G=f8!lG*ppCs#ez>hD5-Qmz+-wM32#dhGAJ3hTj7;~Lhq;E<4P$4NYtin2E4p+dE+Sz@e%M-t}<VaNeL2J$mt=)PsId1Ib+=LlI5JdT}5s8-w*;ECRejQQ#*{b8-5mE@&A$*50FDz^gD<6}{w$jrcTy3nsWf?!hNL>pQ6GRFRpE3^4J@VZlP!U);a|wh1>!i|&L;#}#BcUgxpG?p#%zrFw4?`f-Ky8O_4wlPFwD-Ynd?)f>W>8_BmNOt^@54Nee***7+3*(GkL&PdI!qS;-E9eX5JP*324x5*pQzGnBN8I$L7yGEO2Y@5F}XW1R!rgqmjkluL60>~*H!!^u#hy&8%gVHfMBVLj##TUw(P3aoM)MhNJI<=G+m+05XKOfoZc73Z{U3aYH^rb<sdue?J^UVQ6;j7ZFDm}15j9*4X*j=xAbKGYcpN%ZRN+-mi4}qv$yx?7B|ohSk+Je86h69f}sdLUn2qyZ6RE!G2zBGM<E@*?8$%C0cd58r_+XI<W>)*+%Bm>WPkjp=p??8<%ON5%8(TxE!4rHIC_mdxQzgiw|skmat-Az<@{6?7m%ZZqd>dYCSY@WE1<wHc;tM)FhAxAVM|vG0y}3Gt;54AcU{Q{#AR!zUgZ<OhaFcEZXs1l$bl6LB5?zO{=`Q7)SxPeo~%u>0QwA_nzYnyN&1t!#ZWTRnf4irJ<Kbb02aBovd`d6^6e|`;Q+Pyh3}0n29@A=Et+wyM;N2St`0r{3{VF$1h~=65BVj`oY(CDh}6jjYpy1GWHX)BMBfD@6+NbB#5g{EmQWqkW#xC%elwi}Z7t6LoJ<`<4ZU1VKl$h+-4RVS=`IP3<!Aa<TyX{<)O5oY*kTuG1F`hmGL)pdAM4*6-a94KfO=u?=8yDEU*(6mO7jlFIrDnHC%$REk=}^VNaleuSde4Tpl9g`5+7=UQMU`tNsI1y`mws<VnY`TI1xD0nAIv?sCgS*6<<+lra*>Z9InSp)Ck_<#pgK84l>;JnB;iS(_^q>TLgXXG4T;a8!7|&n4*)Uj28C5Kb)sELw(a?*#3Da@BOP6c)6W4lrE9YPYPn32eDbmYT&_2)EM*6HCdJ!w8+@y1Pb&w08jp%)XyBVSDB-iuaq1IH=dR?3mXrP1rtH<FDH!NB}<|}!(7Gj=*%CaFtXvvz#lhQHK**n*<59Xc*6#o`@B;-1Nr-QBfJz-_+=CR9G!;84f|p5<FetpmbfJ`aq*|N@qN0T3w>x=psj%nl3(+8rTzp^*DRDgWD+KY(mj5g8CrsEA^i*XYnFWte)@U^Dv%7plVEetQtwL!Q-=-m`%)9j<wCQyt**`N9s2=IvAzo}fk(&u83FVzQ5!7qby<~afLOx_=$d(!=mjVXWaMB20DYYy#R=bqJv+4~M2g@fFj#{b_OUCgwXI2-;A3e4GIQUvgDS#hbFHJyBK1b2$$LwagRA799h<)9LD*oczSwf3T%Y(syXcj<9SkL9wkakRC;GP{OOn*f$p%@0G6lK#`{t@6H(~Uj+p@jWO2Ps~WvPcRwDjR3U|1A%c-z^d@tw1$ff_{{L<_n`BBPeou>B$doQLDWFMZMKw^d%mNg>x1fV8Zub^<gQT6MukOrm>F%grVzJ{gEs@J^2bgxCGGLZ}UD&OKKQjl5l+lOSoer{HKSJ5(c|3w=sH8awbT14r9#bvhO-bj59rZ#T&b61;2UMnf!7|1JB^vzC6eCUOlN*}3x(17tOZBgriUD>jUJX+2qj-D97YdT<k5khFkw|M`sI7dTs@j~{)Y%^dr5yQa^Y(B8%ywKUIw*3|XsLHT5L0mPAUnPVoM&zROcnwsRM);e$Oa$+6iI0#Vy?IDur1dM2jNx^5tDWyg=8YB@AfssP57CAgG-$xXb%?nREp%(Z>NvJM_Vqr$gHI?La=M=hjWy$<$Q8paqdML1ni{^0{Y-{x8W7oQEMiJb*2NY?b3oxc;y8B3|TtU&Lia4m2K75B8iJ5Xp)wp#|<P#*xURzJ843gbOt_H%T^3}VlML5AkwM%&JNnv3)&Ew%XT}x3&`wV9VVZlBc3_B@x(yCi7`;!95WwF%IywP-An(agAs&-;+*#D5R|KI9Tj!S=CX#H{rhMlNku-hufC1S(^i?nu3O;)HZN39*V5?NsqB-TvwyB4n8cu)+=VgXcg7;lY8?AVd`tqw%{@*DL2QEN=7yGEwY5~2a(0cJWP_j2-(z_R3}EWZh@Tb$qY^MeiWs}a6YSb&j)Wn;)ZqOE>>+kll9QezV@bK*R%J)l~TQ39Fi?d<EgN2R<tyHKI4YKnOuNO9-C4;r(p4YWAx!W-hoyjETOf22B8H?~E#KkAO45pmF=*oSrjBtog=t4AjL+i<ZM%;?{0@gh*k*#y9laLe}A@?`*ZNIy1XJBacv@(<Dh6;dXXOeVqTi<)}!R*+$`^-tc?&$E0G5kNu^gfpnrkTYV<r?LQ$=F0wUJ?#Rz4S!oUeii^xn@KoY#&q5;KqWfBvTkz#%~|r6_rl2E2*XAA&hl~mn^cDi&An)a?kb?sKV9;gPlg8e>Q6g1Sqgj=75z=BN7;y%Ry!LG{H98pAmS?Kyz&<gcw@%$@@m%TG3<bBqZX>;p&RT~1kUjBn&Jlv*)T<exmSSaWR>`{Huqp8f7c%l;6Cwb&>et+tty4vXku5sr}kjXQTsKWzm5r#i<?m>volhJ))Tb6aiD=tckxiHhGl-A_y<t=s)<POIbwk<ATjUQx8rbA&!Gc+iyx~U!dqgDY2$Z+_UU^x18tCk6EJYTLnnt078Gpt-P!`Dtz_X_b3!xni9d2+o&N!Hj8qL9sMMwSoQ4#%?ay1l+;PGzXK^yxTcpRFV7mRnh$Lq4<neXHPVYv;xNoi|HxF|pZeC3rr~QcKCP3)Z330kKb3g$`_W_#`r4x1$YeIkSf(JOwXm)@Z@ifo?h>@6FYHeeKrr0gJrp~|mkHPoxN4(mGklJ_RB-HP?O$0KlyT>T#70(trRIDD2L`N9eVG}ai_**ud<(}~sFzhxs0=qoVsE~W#GwF(J7YN<zHb#`@Bdzd^3M|bW?jSh&jw45Pf6UTwlflA&(C0l3XN|F4B!jt*rSFmTdcLSPcOBXXrlx=G=c0NY6n}<ReDZ~8L?KJlS7=J!g)r}X$jk>zG`0d*RvOr}t-pq5FV{kvxT+MwgYE_)JB%FG#|m`ip&Mm+xDIKgCl9bB<3OPS^6UA)@}mg`JpNN^4%}Rf7;9iISQ_b!NJ;-ZbEFDxq|s&vDf*?|)<sIw#;uu=U~^7^{eHP<PrCXwElFY(?HVEB0?d0Gw4|c5e^P~{4)i*?%GcF3hC3LK|Mzg?CseW=XI(FnUq?nUu~^c0rN(~QHWe}>n27KpXB+5GJ!EX9(aj)7Bc`qFnP{idc7sunKPPXLk;3@y<3f#hiJk}!s7;guG;MlJ3{;*?!T_?5F@DHK47CCiYKx`-wL>mv1RB{Cv@7`LAY@kymt8btXc5fv;&7qa4lw#@sz?hgr%oH>BwUfjY&c|JY25|<>rtI4Hi@~Nh6i9cc&yc3$2FFG9+jBHC%33DJMWZZ*)Q7Cj+tiHp@5oLyLf%Y`ZzD!)YJeDze|z<5X_{WV;*0A(hb=)7Dr+&kLX2yDSBi1oa*I9f^7SJHr`ZF0kL0C9WC~TY^%E>zel(4mDS}&B?@4ogFj}mOrn{LX@YP0n8xRQA^~;OkjqQRppjw1@y(`TN`@-e&48rm_=)}y$^!O;a!kaAdZ_eWsCt*&b_!JRCu=VHC;zqNBDKCpI%B6KP3Z?5P+@{3K~P;k{;l&Wt09N2x^F+}9t&r_k<f7m1()fI_;hrUTV0<sYJ|0Z<uJ|kU|Tjs3x=^OCmx&b_I}#%cnN9WqhizCEGa~4R$&=rWI?C}cSzqj3tI2^WH69(iiRA+N09)p$8JH=5sEMXSnRU>hqw1)ZqD1ixg>WytSH5m>3-b^&_i1VR!c)%X>6wRY2ujbIdHlYmIf``4t1qx=0m324z!YTTKbB<I73@6`Rj3;i@FHTw-H9f4-lnBA+=IU^u4YEz1fGU33AM=wnA%T4@*o8D$W1B79L2)85;EmXKY+Bg8c9FZ^me2^ajb$>gj4=g)SW0HK%(@jNF7dIYv|=y9%c;5K3bcmDzu*jh+dmU9H7oT21|&2J@$P5}Z}~BOHPXZL(8_)?;1NCr}d1v{PQCylSYkEUPbj42@>mvxBWJ&r7LH@s;G2Rs<TW<t3D6y~!zb1(F_)9(p=`KmDt}4jIo_@HxB+S$*VQZabp15AkiJ<)C{&7YZP+gl{_EI(#CXq#>_~SvX$@V5NA5)_K7l4xjwr{ahf!I&FZL!|aq;uq6S(^`3~Or6Jd2Lk(P}vV)O6I9kxBlLmZn(;H*1MOJR={|$(|w(^^msWfd5fwuI|SkONN1P#R{?@r{G?tYm4S`Whk0FEM5>qb;t_ju!%1UdPoqq7)V^TC)euW)reRzqtifMi6_e(yCVct#TH0u$OH#Q@kAnQ2xwyXc(8;FD5Y0GOI)*plXhcvKbi%$M1hm+&d3yA}5HQ{;yK;D@0eH0vYv%f|1&fJmc;Jo6_IM4JJ9N-n_BBm4Sx+sQF9NfzSdmLb`lneuT1coKv=8Y~oQ?oJVW)`U_D(XD{+LGgM}#v$LK_7R93FRajc6ev#Kb)x0KAthT&gEWI%N1lRKs~9zH52=U7amUF@;pBylV#F*r5WELdf80cZ3x7}|H5L&5m~($U*$w%;P8yPSs=}=xQlBxb8XS(S$r#fMv@0$h@kq?27j#i-)MNaoDE~<ocZ^o?U!E0U+Dm)80}a&#cu!3~v2yp&bnMD~5f47B(hBiID_&bZ?)7$0(MfE8V>~UtrY}FT{(J~oeI!=H6Ep2`|07WtAuM(F7IH+_x4Bwa1a4YOqpFD<K43;C1iZa!_R~GQ0m%T$%Eb-@T3U#!yHBIUay}31i>PXhpJqZb|EIMO1wDb{d&3uyORp=MM*XH+i!Me2C=T7v&a8`yy<)XBU@R!gSK8J}JAu471mCK$V2$N6Uj^;2R1!1QpU{ayoGe1T(>r{zS_l>jMO}>f7(_5Bxd<*{U|xMJla=RxiISVFUCxdZO40Ug*l|nrVPsa!mFVr5lv4R2waQuve7WU9v(3Ij{vIMJGEAsFLZ{==MAp6{1;Wb{F(HKz{X&Ku&lhBP^*%1{&VmwpQDgCS2oc6<_W=Jy7eQr%sn8LHtv)FTgy}k}N_}^HVYs_HmnrPNonX`f3%PCJ2B=}jV7_L;Qw?!_2#qy1VkdJaVfOR?v1VCUJc=~U7UTEB%Robip=p5U?j3&IvjYxl@Bf!miVS@_6r5v@RltRb8u);Ja;7g*-w!y55mW^b!6N4ZaY}2TIE1@Jph2kw_hSV2Cp$}jr<J#3%<8rZeTclC5#TJj@gl~;8l05TCh9A}B-6w&%SPqQEXDAT#g|hxc9v6%E+=*<J*>&=aeFFxM}X0Bm2n$1%-X-fVVA51#%?%TMM`Sc7sj(HAWiaQb0fBxwL&VvSVBtYBS}$p@^6BWXbUIY$U<f;lTXY(>_Vgu&aHuBKG*nAcPq8oje$+U&p~fgT+tI_^dyZmkAoKSOf>SR(eu6+L3|*OOA#^XMtzGrzyFxWkpI&<z9lac;Ux5GW>u5=Jn`kG4+FIv>WW8yla9W1dUGO=l`Sn&kaIY;RDCbJTu0f?De!8e2HbNHmdRLpYHvpd9PxYf^=QLV5jaqfPxM(Mi>)2G>PJx?pDtBzKV>=$JR$3vv~s1w*@#TB?!tbw!r^wKbmXX6KQomKNYH&HSg1iWGXt;RmA04va30M7(eIcEpcIso71v<gf<|=vPfBJeuzzT7jws}`-L1Gf(M$+1h|T8#3c~4sHqUAfwY(t`{G2g~;**eu(rCZmGkDP?{a}6Rli7@&$}ZXw({Y_smF?pbgyH11e|tl}w*)A=F!V#}Uijo8O(I)7DyrU@)Z~z;8w@S<3ZIA!XQsg+3IE8>Esy-oOC`2k@iFz|f_BpIFw(C~FWQ>K<8bG-uo={wqo;ju_-g$Y)LzvFq5E7kIq4l+2Y?7(+l?fFuRwzTEQ~4I;BAUY%NfIJ_t7mD+!Wmmi~!W^&&yqu64rB|ou3sZeJF{ZqKImF1xNTJx)f?^*TNXl@dTA7Kx2&DChj?8X2Ev%en1%Y(Uc8usu}pewiU@NdRMsw^Oe3|U{@%XTU4Y*XW@w(av0=yeY+gm)Ze50FN2V)ps`L>3I3737J1!4ZT{R1EZnfPA+!wpH*-p-CxH0@Ky?$7=pnc<Hk#1q3RCb+VJw?DApsj8xk_JC*V5O|u%m`Gb1q1}%?Zi-dU$>j^e#X}$3KvoDv?t6$>P0m(7sKtn+c&GC#H}u2T!ZzvRTNg0n+*}B@2ybrSi>~HJ|yS)1sYR-Q}HN4>+3!gO&ju!FPAim&9xVG8ld$RBPyBgwTdF9keY-*s~Q^i-uF+VO(mamK*+)MqNo5bJQj9H9<odAc&7(1i6wjnT<dtngo2<EeF|}3JPPT*!GBAuhfRUz&j5|RW=g|pf(s2-aclXpJwObt@$P?nIxhrB??#-=1Q3w7NENfn;iX+7qJt*9j#m+sDui6uZ;uuRmQChrq?y&zKnu`NP2FH0F7|m%nMl}<|T^;zOp<L`wfp};c}n>;dCx6l@IKsDA?j-!{XOS`{9Qh)wd6z29c%#7ab{IKoq?I=SoD*5eJB=_dpx$;j~489mc_+{$nH}WxnJ2!6AuAo;`gE{ZqG<JT!x|g)}0k&?_Ar0^8tFRl$4H=DRF}-BR^hl=}-Ijn=!$&#&J)!zjw8CYaIPKCz%0cV#B3E%HS=CjyYn5G#;4+Y%9|kEMvtlz)T*Jn~#n@&*m`;unGqTk&xpFJS)y!5hIh<T1cU^`F6|#=i*!`Z_TS^4%RI;?j6&dHGWH67&ek&|Tc2LX^a{C=}CBI^hx`MpX0SF9s{JmD*XITcsz_I8GumMOXe8$yisvOR*WdA3O+$-9-*?!uPU$WPMISUWPkJEY09WHU%!Fvp$E)$5`Kfm>j{9>U9>+$(P~MzHoQp08t0!{R{HQD>&Izv<VJB+8$l5HzJ#Up9!T#y_1~bwdA;=xpVY2x>PVvgCyMf7hYlAH@LTw6_|p57S$MJ(OzmtQ>wVj0aa^W_x0PREtY5qXzKbqI7a5u5mN67VK>N{Owward~8Fog}S(@GLv&7PYn|r`!}W)-={a1Lj^}Ixh-Yfo}^%1y=aT|Yiz>qTY7W|9Iw)ZP_e{$q0UPqbf`KF{R#;NpBW%9)vFEoLn6+N4C&8Bu^a`Uk&5acj44-7n)U#UVjdAu;nl%s)#v$B;9Ss5u46YtpxR3@s=?bz%J#<q!Hg++tU}QppqPQ?2IxA)>D5XOM0hZd{(n2fax{_frhuHNRa$C&QZJHj*rwwUQXhWgc}(WfPQ76In~gex*(}@FWV%OJet6B{X#NXDdA%`1)Tg#_hvwk@V$w!7Np%*7?%(w|dKSdStdq=`m=I48(L~U<PJv<4ezHNzL!tXHf<9_-kDyFGPSYXDK*U0SDNn$m`KyYIv(Ul(BkjGRg$&@3NHNf`b|s2A@SmySF{6`$$ZnNU-vnvAzj-sOla1I|#*e2tjkJ$Zh+}9r^<eK)6_6Dm*1Y>+xF|SiPpfr8g(vLJ_V<y%uzeauYh`U-!FG;#yH=o7{`aGrz&O-{!lQTNCtQYVCkZ`IWtoXDy=O0G;G1OVO{B2NFHz3!#qAT<GbYA)`qcpm+ZEy`-SfGg94u!b?-G*$N#Cz)6+n}=!o{x|7ug}~AnF8#oZp%n`fyav)6ZFPc6ZiMCxH=OrZv5-$SW#7r)KXc&$O}Q^NhC{hIW0Aby)25TtE^^mtCN@P|EpjAu|0(%0S&tuW0X?d(LiBUp#qf680tWg1e&vFbfV~kNA&KVIKcflm-n!1q`8xP{u1~q0qI?HX^n%-QW(jk`hD)2pUuuJ{ffWKJ`x`NEe8*1|%}yhVES|g_+YDrXfPHaHC`UU+Am!fucL3W`|Ho<tWIrHm%CpN^quFPW}<kn=1EQ+bxj(JQ5P*C>|edFCatP5nRxt^S2Id_++&k8fb-O22clgP-fk{?70cmC^;e`_7}?v;mc8c0-x;kp%AaVdOjpgISVd@t~alh;gt%9*>-5Nq@`vbP7EbF594H?k1z&-u=U@MHc$BCuNZrRT?uQ_`Kkr&Ca-<GtycDG*`@C8r{VM^k2;u-nt!gME+Eh{X`vI+=r{&Y`1=A6eYCZDZk9v;;>#sihAY30{NKFuPFD+kKn@R8-#dLY<(+0i!hy%UdvaALjNPjcr)%$Pb4WT$qPz$65?Lq@kNZTg{J)W_KZ43M6b9W&;Fd-3xgwk00dcfJh;PoYsB>QDee^Aj7!r8Y%W-HUMBlLmy1m;q)`PGOF1}5^L^F*^u1yc4w0lKw-%tbuz0E`Amom%|%n>(GHq@f7HMC4PU5FD7KHrzg7>mdDNC99KAVNw19ZAgZb;B+1>B|~<5miwpaLStFHbRR5XI}uV_FejhEIPf1U+B^1oR2B4o82jWAuiehsi&!r(!IL<u4?Z6x#~WClH%|%%?KCK?Q2UD9WFLaw0J`az~msxZH_LShC)@EYb|Kwvr<>AG4nZUyIS8vkum9##4~wfxN7Rx6n*%-Wk=c0*i@SlA7+A`gIYE%Kbt!#Cg<5MF4qf*pS88BS!Nr?RN?&|U<vX&l);tT|Bru}rgiRKr0&~v)&R%4;9B#%-{k%X)Sia40j2wOUb39?DnZ?UIb+buPu!pg6U9vkm#dP-^FWugh#k>^OTj?dlBf@r4E`CpkM2c$G*3-nssU-iCRPacQc_g?R(J5wCj^KASna2er8$QAiw0fBk}`%)&TTD``v`+j0iO6ypqc=zaZ{B**5IKH{1*i!>2_7{1_A-L0+_n0|FW9uaZ!p*(XSRD4sFO0gU{ID_ydonmr#rzCA!7|pz@22`qLe$T_?fek^7A~_ngWJgz;;OYU$B3#zGF*5Hq#D{SN%Zx6Q-UFP2TznRQMPiStku99qpOIy3M5J=G>Crl?y(i?HQe`d-OdzTzGPtVL}(6y<U@=dM!2v$GUh-pQREgN0BpiYBR0($DLi?fBcS$X!?=9#4!Vcac5%&6XHt`V8QJ1vT9q@)T>5ZF<E4Vb5fVK5=-v8$F>w&RYe{<bp)!4u;2<%CP$YRGvq>vf$uyY4f5%bTy6#gUFg@?^=U`BM2{D{K=WX`fs?!pj=wFt<LbLPt1fdz+iDtR4TYQ*|+>GE-@xQ8hrbC20nMaM-<W+Mhcvz9CLowHuG#5OAZQ*@%lMw&e3qyxM~yhjO!DaEk_RpzLw~zgLwd=Lv}g0Q-E>VhK1Fx7GnNZ!jOe2B_(@HMimjPZOknCeJt5M$F`E`4fy>X>M@C-7Tf9#n*AE#|I=OV+<6dd<(P-bwu2g-MtmQvd>6r-1XzgbO7E{z{;<J&DOv34Cr4muvV!FU);UGqrm?I$!9=NK3#0Fp7M(nWnAjgfw)2n;HRPA@F26;;SWzao+WJ-uL)b#vde0Fe&A2yBP!NVq(?Hn&KM;;95Gn(|E_@V2i2P8qf@9ElqW+l5PA)3<X)lTDS*KG1;CI^=pMQB~+B2Z(gn=XQGP|c{YJ)?@#+Qncy_jwX_A#XP1nAnqBJ@|-@Nf@iem_&Sy}%9uf#gVWvgvXxnHSJ)t9{X%>m7`ff^O3Z$4@BF)27ldyM<bBA<+UC->4hq85?gw@NjP4?@K|a;4mdaCcS0<K?}=OIt4xGz{hAp`G4<X#89{ZZ%K28cPE+zFost<^qrV3xVHyi*vP`(j(p~}+yYUX43sK#Ij=Oc)^&-8%L&5#cIZiU0G>LIc%(fEj$Ug+)4v3IipWMX1Rc?%`avB%BWaE)k0D?uy*Jv>PY3m6zPRF*teAuCCrL-zM%x=X+`V2){0tyz9u3;)tM@sw#y#|z-vchH!PJ!Gl^Q#T-zZAQVxOXR&X=nw(1f6oZn$wQuYmh4lIBW##wN}-L`Mub_(SOBsv|iU5(NY02cjx+=*FGkjDvAzLB)yXwo}-Z)~kIa8w9~9xMAuR?#ZYW_k%)%-41$aH4Jm;4bHyf1X%`;D(QIJ&|!p($Dp|?ErJi3u*AfgPwFFdDQW1BQURdai`|E-Vx*>nOi5S-t@=YeNZXK7-7n2)s5y<?-H$iy;Aq0?bweTK!?-9a_XUZ^@cBzi!yZ`3QwER%48`r|1*@$Mc+)$j!UE8$oYY}mI!Gn$3{e0=RjsuN_3*4-cxzJ!x?~C&NK}L!WS3Ikr8NKjR?}1vn*QN021fbosE|}&8wKGo3lD4v87P8KewleM$(Dq*)tTur0FUwqGz<QEIUqsCn$IOs?SS;UIowQ_qJF(zTqzaDkUWhT<zzv-6(;~%V-ZK>kIauBA^=8lMhdGiD{fP0b&6wCOPVDo*u;jEPCx1Z^>NS+r73_U=y)Xu?0E+^a!W0uCezu67v0a4#ES?zxP?BTK1>r1NU=$22#Njf0|C=eQ*0VfqNmVacx|xQf^e$7cJS+rSCk`T^3}{JAL<o}%*)f+Ia`<rwAB5eL6QMMEz1`n(9T*1{ev5aD~6otYFYCyB;)?%W5FD^MkpbQquiFGQ*FZXp##fA#VBb5DGZmW0`U$|!7YBc{%gcSAwEb?Lumm7`#PK$wMk_mhMOg3jG}Nl4de`BRkX^V5eQb?8ESO-9B%>U2caoh#vn6bW1!QQ3*F)qVvKc0`H1XQdoeW)Xckc-jN@aYA)IOVMY!Fb`+~-culXOU1we1p#~~i4ja{f|4Cs8DOCw2KJx4@M)g59Oq#hv%s(O%e9K_J{|CtL~)DES+h^B(1O>{KLC=2Ws!W~iWE8a!DL*XO}zBSqT^29CXWtlDd?9C9*iVzoF`jlga2xiJUCh1v-5sg1e-vFAT#wbbDRHBXk#rii2NAGd;9tq2xEk(y*WR16EDvZYuexZH|ksed6Wn|I6+X6Q4ihjJpJN7D+^JRzQ7qal3W<f#d8(cA57xHl^ponZ<SD>WWvprOF@=~iwNRYJr`aaJdsdeF3zpmqC+R}(SA;q(TGSQuMf|>|q>g&@)qotuJYPn6O+jDRR7h$We8VV#~nIA5{!+N(_IZjY7Agq3Dw=9Gm$H9-zbV3jJ;AviM&v@sXWdGGfI&khiVZyXTkyPTm>8U_~uuEm%98ij*v9l3OC0NahgclIZW?bXW0%o?#HfoL-*L(#~y90d{B(7LZ>9n3Ap@^r%|K9%B0HA_&Iu?PK%Lr0Z$OUpq5rG!0qp@z`h2tSimHEUA%vrRQ(xb~wIV0T#25)nq?*E}5pk6>+Nzw#!vEjDCu{lQ%w@Puot7gsBZ$|G+jMZGW4Yd39(rj}Yr@I=^W#hP=N1&#iY_|5cJ-q5P**5D==SDf6EjB`skK5uwoRX)iT2Mxv{xxMYY+$n#Z4axw(rb_sX%bfPXz?k^Hhq*+DpFH8{nIB?3P30FTP2}G-0_1`;4^Sc5jzcQRl_Wk3_!MtMhk?pyyZBzYXh)BbH2fM>xX(iHs)@F_@<@Fc0(LEfYxQ*45bacZvld_2H@(bA}bgSMTN0uyMfB*PKH|afpFae@jbi0pt6sROu*x{=zN2$kLkUqj;f)-I$QuuQEsTTn`3-^Egan%^N83n$u95DThxebXM#?-Lb{#1ky000|35{36o@Ku=kfSF-?l+}b`wNob$Y$ZU|0=0QLik0uFnJty5{+|udU6~BVqX`ra?a0ouGs0W>6p9MS258#Lj4#B(BGhr*);QXoz!5b||)`A6Nvrr#u1E9Au}kdEgNgGm_Xc(ZK}j8Ok3$42_tWYOx2B?pl<$5ZXBTXDgLz>Ugq)-+K#3WB@!1{QXF4yLS;y;c=I742xsr5HTa~Bw=E$K&do%PL14LpuzeqnvoVh)9?-5G6^?LS|d!R1XNV=x{G(#NkB{fqp0JUy((Z^zf($Oc4P%4a_~9Fs3wfcsiT@6OfTwo#Ajk6#D`86ILMhy0l<*-;fVMhHn8%71cut?<v^@iyp%bjv!U(XoGC3{QwYs)#V5HB`G)h2C~`$Zx}-1L=#2}hHR#`{+F=^1GWt>eb`b*GzM^K-dHZ5xVvp(i#t#yvkDu6DskQ^UZadJiuganp`dGkJ)67c3uZoF8{~9Wdt^Nj=mGryH`C4WOIFVF|NfV+xKNs(65j7kM#9wMLly#7nlEbRZjP$q?dLV61dK&M~zQJV3s;2Kon|n6k9Zx!nGxa++YVE<mgy*<V>=%$4uVRJ77V-Uy<1%^bF`3{Ycw(k9REq?=|2N0K3D-=FIahn=Uh!7Jl0`8ZAa;N)sijPaYx1Ofb6B=Q<=R0IRgp3p4$G`AzLIt{t2fKJj^nq}l>#J;DHZCX%IFkOHj39ijWHM_qNYCDZk$=p0wu9~TFW6u<zJDFaL;nrN{KlWfD@-Q_Y_O{IGT|mD@xGP?&$fhlewVLjS@S&iJg*cxPQ)3d*J{+MMQrdWS|Gh5C=?vSS&}Cqr>g`HN_MkKYVv!fJ)tEERLHv%Vpqf`g~l}`&&%##eOwM0hQpBFjPqrR{rF7<<G5r6kK?#E3daRT7^jLr(vjh1Fe~L>{9pcZ@Y^eZ|vGgJM;-KOBG#~&1>Bt{$Bm1j?RUyK;EQk>l<?!x)vj@pMYJ$z<%9g2vFO!)lOj!J5dQ`$B_i{8cQN!c_uaHl5a#uzS+1~^We(lD&MGLQjJe7*MiRDciK4%Kax3s#$}~hH})l4QDIsT_};D8`cq8E=`#RIfCF%6RZlV$c(}d-j|-T1_?Fo;CVJts;!-7iE~65F&@;x^f3)xZ%gFuD<AIc>nfCVo-3mqGGQa|Op$bs27?>`G1Xt0sZSYK#4gh@HgbS)RZ{36$-Eoy`{s0oaur^W!I&OXL^TjLGl>p1!xEZ;Cl`wfj+5EiIh|h%UR-gl4l9Duu{O5z+U%uy8zT!ux%{7rgAY-^GP;5K5H}v*Hp$u6^y8|n^q4cD}E%PCkRG38;_WCV=gzi~k(g0_SJYzji3t`WDvv+oNA0zVtRtKU!NlNCFj0*yJ%1Wp57nXcCj@sIoE*h6KCj&P4O0oiLP8uyw7`hPk9KftxGGvO|^U3)I88Op+k%ESZV4}48(3G~>_^K?(?WGP7`C|0gMLfsVY3&P7N3IDT8UZs6P81e+6e(B;#{OfOlc2MfrRu|Qd{tUEyUePVsZ*koTU--uf>f`QAn8jiK_j>7+0xUWeVSPfWZNAMz4Wl;>X?+s%kp3W6(GuY>$m|3f=5`wbhpqxH0(n74yjR)mV6q<em(?zA%V8>*OFVQNf_FBuCzfWY@W~EC6OsCf4E6dFv>eV(5g&rJ;+8?#=d{lK%ukf*nT$7K*EXDhTKD^*xF>4cokuBr?zUjO)6mYY;Dc685{(1aLAM6ViG7l*hi)U3>@VVPD|b{2a-Sp;~oi=U~CjZHH?~1B`N4dX#jC3S8S3TdNEL+t39I{j{3vLD$|-r!S=uC4}MR&j%E|RoEzlo%(%{(q54w~!mK8gY+yuccfA55r9<ZgaTWg)(*W!E5?hsBe#}TMu3?)1WdD!@so`EM3#b&Rh6yBSy3Oi!DXfrYtQgvJ=sr-%VHkQ!gn~!JoNt%3#Pp3y-JzzdzVCNks&bN;8LTW$|89};hXM%$9Tx*HvzcJMkvi_)-JCLd{OWed`Ond{fMxZ)Ui(uOoCAQ-d%EBgQN^Jb$j;>`AuJeY2M1_hfvRm$%}$)6>_4Mx?H)b5fZc@7GJVv`q#vzI+?&X~GT^0u^cxg!BW5l4u#OafJ|dij_z65of;(&$sx}XSZJ-u<jm|^Z;g0GY7Z3r-^G72?x=+j#dgFOg7YM_n@?*SCHpwIU9Hd5wgj#X7x2w*N*(H8x9s(IiwOgAk3$jc`8v&TIG<z8}IoJTfSsWdsXGQ^DR)aPwpf#(p;$I60*&E|S=KYCyjdF_*l%T&fM<{BzIZI)GK@NME9bn4RWE%oq9;s`FfeJ3xZa!N%gP|-=<?oHQVsYqZ36jgN$6J7huH(`}d)X^n!10Ee^!psPda>!lD}q}u-~qml@y(cVf(JA6h!QLydSa}>?D8SX0!(>N%BlP}D_Uml?~@b+Vhs9Brl22Qzw{>D84CO*Ja?EGbIopp(heB}xY87p7+ftB&cS_3%@8FA_XyK<XC(CpfS82La8IZ4rxE1qk|e8$?Zk(k(Oa{li9;z=knkp7w0<qO-}r-=u@MO(7kk+T0CB*|Xtxm?^o3oa#Ln6fAGbqSeYrmIu8*v?DWkvhGAUu)2(v)vGiB~kk2DRL?zK-B(@6j4L}*Q@mNGg@;2i?h1Py6YVKY>`4OhTcHe`EvQBR_mHrqA6ayeTC1ZHhX36hDUk8!ljocgD2tCFO|q&7ouy(O9YKnX*O-dT%OE<VsUS~4i)P!F<t{*Gg`)){O74-`DaBinaiFgUGQesF3P^dh`TO?f<w3#$GVR4A&QNL0^=cE>?WORQtvApMPlB0~)5k@OoJ%C!h(Pm?lkvpz2R6soq-5hd*(U?)zYOhmJ~@K_x$m5y0=-OvB0{ZIe3`Smbfv#Rv{Uy_>MYI<qirl^fB3_j-3%cWqhv%qv(RzZStqC5BxGua-jou0S=xHwl2BG#N=G~f*z@>WzMg@Vbu`=<<-DiXHxScJ5>0I^@drg99IN3B^s{7KaqN1Qk&qSVjo&2OQW_4`uG$fa1zebE1Z+GP{QDlTkB81fQCvpaBus7}y)ggg1X!o9g)?eubu7mX<Zj`#a_f+m2Z;~Qc4>CzAb0BI2%Lv?XE1Xq8kQfpVj6FRfLl(0DSmrSCJ5CakmcG*9EODf@xD0^QWnXKsL+!kG!L!Rca<d;p%$ZVplW|o^{p_ok=zsOVa5@D7jX2aET*l15}8wql?hKb{Co)(@SIGh!89P;1iKgI|I@;qJ&Z;cPAI%TAk%4gjYYN+P?k3!M*6^CONWtI$+Zt^&DJ5MbEGMX>}2|RTd9BRkE{YR@G*kOCIX+a*A2ZU6RDpIShUnYY<LXcX-I#8`lFt?~kc<=sA0c7LgO=(DAnIwUU&4nMAX|Oh65JC4-!guBY^!oZ@u8j7PB|rL=0L}GB4M?oyz$ABw`T4KjbDN#}?RXZ6NniP$)S_HM)FF8>CRh5kA^2jh5M~saN2+&lC`T@Cr)RXL*|>5coMsIe=GJ??D{(8}^LK@c3SsyK5P~^o->LMO#_n-it+1TnVvaSo>gd=U1gUx0zi_c8h8db!G+Njf_R#cAeTifqM0xB@PNd>6Jr5BBT?60}l}Uu)&BO2_X)4Ig8J1O=43V?h34B?udtMnJB?J<X1T7EjCp&;NnKw139+t$Jg<6JD2P?q%-e&^Mv5z_!pVvJSYp0ew5Rzi;mhR$%qVPw-<*y#I%nb^2bf^=m23J-PVOkUiT9`yfHS1h5ne*W@2!hRpPZd?R@&$4rh+66ZYvrd5W(J_>0E7zR5>oJ!uUm)uekwA`D+>J#TO#dA^FkL7=_O7L%0Q|F8;RM85r|-GSz{NaWmjj4;G+e%EtceGWZ43r4p@|69{;XMdwJ!n<q|WZBm;N!o{O0(JXv7AH(U2RlETHKZN+&fs){Tw;&f+;Wc$Q}lU5Pism#ElLeK?KAjx3niB^!JviX|<tWPvpC$e<O#u);3+UW!=B<x{leQKx?<y~23J4;?rQSo+fd^@brbN4Yez%@b?(ICaE2_&!B--S@+7PJ%+(m^9sC=v&v6a(FTHqvk<_P-ZH>Y(%V9#CQhNnaqT5%e&|VKhDRYb9dPnYa|4(Qg>`2L;drwPFy;@wfWLz<2!P*b5pe=x(Ajo*UfEP{(`b;?|K&5Y93|O2X<LxZUH%;MB&^&00?kP6Ry2JHKcqKoG=|eT>2<+mPe&xjO@->eHOVVE})^NwxmRTI#xgo1vTWMDPoH8IB3%i$>vCjG#kJVZfDHN}_WE?nkv556tRB1W$zUt~(Iru2RVcc$ir`OydhR_-*4LoaKxA<$Q2M^Dl(@Q2H7ygZVQiK5=V&cW{UUfzDoKul}}OVuRN>15Q;+u>UA?@)QC?bu&5f@~;={p=sv~3>tsRXaqN*@X+=@mD~k6>5V61U;R<XWG37cuZbg%_P8DZ#|#{1(1K>ls?xDV=}qvVa#vGj5HpLOP2ia5*BKCDdPA7$5gbG9rL!`h+GM4JXr(o02yvskL>)vQsxod3s6J7g_g%0Hx<2LqrQ{7407*A6(UsVfDbXeeFvQ+Rx<t}wV2yS!b3V{at9b2qzFPxnnGOt{hoQ7%3()5E6K`?_IHG-;-n=JmbY-awJK^0<IT^CS2%jxXsS{SGI(>oqN*yyH#Rz=?QRuhQ-T~3mkp`2}4%(lbdfzhorF6QHU?7XwO&{G1gdOx&seSQrEBXO+#A!WkmdZ~D0i^#52p&c!SY;KYFlMS31&gtii#oiN?j~;F*eHPrG8;afn@-&Qs(jFvr3bi~0-&^jnpL?-CuV3JEy+R#lys*(y;o-<<a?^-dFM+U&!4r4nzA%za~>C&EYm5~kaw$kVGN5;FC=aIK@wW-Q3RYt0?u2%I(jK`Gvmh9CO4V^hY<-G=Hce9=CxL%A$_5UPHcy`Gn(5+R*Ne=;^?)G0PUn{b3_^1sP%#!Dm+HY;))DW2nHQ0L-yNF*vv%%PC?DjWB^#*F&W;E$Q&n|OhA0e`Z_TxjESGM)uV8wko@z(F?BL_B#-kMy>8b24c?{6{F;VX1`+;U^irCLe4~7ba=IOQv8Meq*H%>BR{i5<r~GS_5Y9$r>g~K_#mdHNFi7bZrNY_gpjwCzIne3zlzYdmqj}|$`>dTa2PhfBa?y`Xi<5Bj_y6FWPPDNQ&rlyJd?gvW%O=*>q%+E0;p>G<b5<l}ZoN?6mCY}rg!((6aM`f675Y+sO-t)OFf^-isJP%tFl*u=w58H8HNt?F(%<El$or<h+{AvO6x|XPQ4h&!T+%TLivEQrR8{KBQo=6jIXw-{WtZq^;c1d7s&V9PUT%}S-&ibN{_jca8n1E)MuaN}R>`^23sMB)sN>T4z!8cI<kl(8u$Dx^I(3vZCGU!S5&5X%6Crs{3t=)xr+}et&*hO6s7)_g9oEKe>y4-*fA6P}?E-YQS04*7GHSfXN=qSLiLxGWczw}N*pAb=iZ_ai&JyuSRXUg&Af>_z%c36I&oICcdiZYyhNpu{!s`zai~vR_o6Cmy<MAZ6R^4dV{T4*j2r(C58dc*ml72!Z*}s}kqwhIwJF{9GC_A1l?eKD6{Cx2McE3n$0Q^*X7`tj$51wLP4oiBk8fT`W^y@Qg%mHVFe*Kr-;E)+%okBs#PyFT*HevtSF5kSYup6xxtGJ<D01p?HI;3D^|LS~&5OO0&zm#7|SZDq{u&L2VlYQrp<S>aXnXCy*#EYz(lJbwBAuLX3NnD_7%0`A!En+GhNQ&#D`_{`J9~QKiE?e}<DN5kQ{xv8Zk7vws9)@_%`%M;86YPUlF(}Ia;DKVI%fRSMkY}I4W*q!^Dtk`)A<fPGF6ft$H&iq!d4POq+{)?p8i-|T)!anwadH$L&9{}HsQS{Hs|^DE?qS5)gtUIaqyk^;`W@-}AH>#`v7O6IYPkQAQp1j#6AvgSP<VLS=oSyvHv^Wk^&Xq_(Hc0X;*0)Z_$HCZK(cT{;CGjuFwUTQtq>rvya9HI7lr}8$rKGiNl(fua(7|F!lv?F5#5=E%!PG`^42#np!khkT!+biEmd>m9zVE8wRrZ-RAPG&ZO*@m4DAqS$(iR~BB<P>IBy-aX;v4m;Pm$X6FeiiQOhcL#Wqo(mNwptlIua=5nJL?XT>qO#bDlM#4;XMLY2qY{cb#U5aq#_<;DHp|8KXqeg2d%=nO=^Lz$jNKHN1!+q7EvJhJ>+Mi%)iY(oxjx5%vWBL)qFO!bOsbeGtjAA|iGdJW=$IZicgBF#%Mhrg8fWC#hfY0}Rb_*CgHA{j2&a{w_SdYT85q;o|UeAoC<aJjU3UX4GQT(UxFu+{LmxQ*pa*h}G*-bjw@5h2*AG^xdt0$mXxz%`>vT{~Y$QUS?+-8_IT#*oXtZf~arz~3|4WO^nDf2%F5D`Dq!01uUg<1iD|ij)Vrp0{DBL~U239APo_)#Q(~c|NnF!gxAH^G^91Y3?+2P{)0RI`I#HZ#1tw=Vx2nprsAJf|T8Bw+SeViP9kq%PQ}qmCyB$niWyqrQhYk%`Cgr%luR3WLebt4W%um%|uOwP{pKSFB=Y=A#sHmjE{z+q0lJsrWg3&FYjnmQ~ypwX5b&e1On)M2tG1jq;r1RRV&)m?@6lu@lZl`@hWwQPlNMqhAp7KtqQ*#cz)>}RnJd7*SZJVtKO1udi*b1Fd|d-qKmedvTjCeMj#p6$|;wSiro#JU#5ZeKps?I&0aJ@EE>c0R)6cs&wtf`wFG>JUf;CEo5I~UM7QiTca$>yF5ha642uS{ZRo&~vfbfgEnEfQ<M^tE;I-P_)|*WrPX@H1Bh#NqbPv{g2HKfZQ-DrnuA+=g95gsk$S(jiu^m=aj>M=xTf@0I!1cG_<)*D0k#h_qeswn%@!&<+xz7xpq}rLC|4uO^1$Egjr7_i$#T=o@^4yF=p{{E+Cd7A3Z!nQXTJaIq2lw0=IlbQid7ilcG`8oMq${gZ-x^ZWfydeW2oH!+U?3O~IZY70<5uWr0E9b^$t91nLkHI?sqgHfQAX&%%3lE{ky#*K^q2VU0s@NeBFbtCKuiu+Xqyh?W}5S6o4712r$Icom^>d5DiFvT9paF_=q1xAnv~dTq-T)Ud&{(1ofoI3ex3{BZ-G#z56pZdT4qmwcUz;@h2brej%rM9mBvk~(@=>N6FRUsH-(%-?WQPsOt*XEF;d8VI4>>jc$yUk%+#bMuBKCoK9LRGY@J1h2jdWF^VoF4tQY2M;I+-@>se9X9Xau*nsDKXxat~f_9LPxP%2=_2y{74rg>@EM*j+q&TG3ZJoPd5UIcoGv_53oh`17D!1-Ke)to_h>wK-ex-Y9}oAjhCs$%+68NCgan6=5K?}1DW4R}lB5Q^Mdw+ILAtbkfB2c@icI>ZFU{d-BuNFYt8+kAS{SD~^$IB;Hxg*EOaae)!POjY(drwCrbC;B!z8{N?ROT6hz-|Ky?ujzbU&st)!Fkl@G0}%dU0JTtLKyWf+q_*w-V#!`4W$zM{sH9|fxz(_nkjYNA76Ah94R#~=F0O_k(1Yob`}VoeXJ@c4frtuLMo5D{soHDF1@0;_jbf^K?ijzMWDJt)!W$hHQ85;sp$e&N1mAp;K^b9%W>fGxnp~C<9|1Nm*ftq?M=Cv5r*~vMhxHmW&C<YjSoFe4o`3Vw=*aGNL5MenvwUSVV==%{Zbim`RPy?0*;f`z8#YR1V*ahKLjhGC80?Bv6eU7k($_q}B9u3Yl)l?_^XzH5kh%)(8YeWos1R8e$3D|)@7K6!Hl?o&uLnnGGW;EzU+c$)%lFo!=H3KBVp4Hwpa;iFNFDSDS~y3q|GQ?epCJz?@lNy<FH^z-V7;UPz%a-{5G%dXZ#qyfV7+do)Kr8Aj1ZgiT4`)}_&>|uvVgs>aUA+4PY@e48ee_nk;<oUZmXEmn#~L(dZSk6x|$(^%?R9?x;Q%OVde@PBYmS7vU&YGw4=sJ#u^}Kl_e+!`DWJgNLrl%OP!7uF0Qbonx$^Kw8o|__`i3HZo1@9ot5MeIw}=*8_L-;@q#r86bZAPKMLAQG;d-y;Ohrqs;h;;hO|J=5{vT1<*+I#L&P}_qbdN3qq0E=hdQQP#O3`8Y_6lE`vk?_Uc{(4?X=pE1(_X-jO<j)AYm&fVvp}yG_k?%cY7}PC)sgbMv*9zHHd-M0xc{9`n{!DjRlj{`db&t0lm{!E`Z7Iw2lXj>`PVw#VR<9xj9=#*Ad7yX={FAQBv<zz>2E{RN1@clD1O89GyC>gWO<FW|U=Rffs+4mPBo#qXa@{aU{2N+WvJdQxU6Pg$-B(jplH*(E0UtOc|Bl_#v|c{N;~Y>bINZhN?ZFjB>YBP6E_S>mKeT(Y6QJJ%7i5H)+MQBR$z9`E%w0%>{jL)C($v`d&E||CCvQqNj#gl~ryHpeY`_Dx`)%2C3xn{=fMReRJYkF-GB$Q*>qn4Ow80_KXzWyn!qd>DbXNTuV>B18!v?%a4K|oiYs~Xgi{QY0ZOiPJg}w;6&*KBrNEB+xLVqO5-5CCzA*4Urlu(s;}!Mz0xc75)?u`#Y#eUmGXjrwr?7WRWM9#yhGfKmN>NcGS7n}!hoAlnFpuFN6Oira<`AMC>VE_1A1@7EWvc_lpSj0SYZ&u674f^2DrYLgyKc=3g$x^Abhmp+n=#D*@UI%a$S|GE-jxDA0z-a-HHUKBz->@^rNO{$So3Xl3j)dI*0{-zYq~R(i%Lk9oaG7C{y*M@!<P${99#zg$U!1>kNHb;c9UKYPifV{ZdjGr90JWM-wwOa>MGy7K2`1Mxu{6zAT{oxjeu{`D?)9@{-)PwttmPD$jBjv8|!TUkSe2Y=GoXeK_lN%oT%JF5>||BWzYnHp7@1FamfRwAZqOjf9LGQ%g@7$5E?R{Sl<<2>UbHkBtpcd{+Ue@NVeZ!AFdy4ylMO*2f>AW&K0as5RlO>bjAFX)=BH0D@ykcs!O5>E)rt?JX6)4G_+C>-3ST&_ktifLfJ*M#=}3R%@mL6eX4TBU$qEiYr(RS}M7BrS<tbG_%3oNsB0Ejs$(9B`NM{cSDDyZDLtuVN<%2L?{vQCALD3X^O@rF5Svbe2^Fyf6~f=3;^C3?zL5*Na?y505*0q%3lzdH@Nbnqo?@d3H^Ve=1-@3GE5m}Qo|2HaKEBaK*s9%zqx7e0h+nhQfTSDh_n;LpAE8jNfd95l_PumkbcN%g+=POR%GBAUS<4{o(MvSAQJtp0O3*E=^Ka4=*hi6K&QzaoAN!Mfe1seDOzXlm)(U)^A=*e<s4}IC@Tc#vwnmyj}jRAn?F#XqJ{ii%5mm7desjnj)cVe*C&&svm6F6XRU3MAH{ET1>Tbu-HU7SK_aEAC3Jz*vpBZ^{Lu-B8Gd{VV{e{tW_O#={9KF)7MX|v!;J?6s|g)EXQ&7i#th1tn)nI~YWR@dKz>$-BQE05eTm!&%aF=G?XhPQK>X^)M)?DiSsOq?#j@T8C&D*D9X!FT1O=%aLEX2@giNHGSrB4skz}%fkW<qDtoX>tml7Iw$ZA9G7(y}B20i1r6pD=ti6?yM_S2mv?J&lRoXY4%xbaldPS%M!fC5Q;e7lnT9i>F|WIlxZ7X+*}8JYSClSd&AN<m|al$ECX&#aAdfzxX2ItS^s!@QW^{qLB>d8~$0%)>h8E=Ic>7sJcdV}eDd?t~{F+}>qF=rIDo#G~Fn8fE5DSkM95mAh+{g8<7lS6=SlH>wx?nutM}OX5r@)Z9dC!gYlssiamn$pM=p4jJ+eux6!+Oe+1lXu|83okfAMIVtYYtT+hi{tPv4@JsnZ%K-L}0N*SA<VX_2%4^|2ZiEoYvJhrbYe*o<TRsp2JMJ|QFhSNLHJ54}Y&n)hRmT1JTw0G(e%-|oh`d~4e<GXdDGbZtc`sr+tYCA=>VOn#APY+2kBswSO~uZxd%~DjTwpZl;D!F6EO^ihFo0N%^WCC6qK<LqO))a{*s4>f#vd<{N!|3ptLO~CI)eAp#JuZ3eU7Y~NH?-?P$|H?wNPkF8{jA}EOaF3gZLmiF6%4+)25nTaI4O_h*JyblsB+OV#Sl~gex4lJEy>GHEamj<sch5zLFL-gS9!r*bE?NR60{IJ^Cl(%w01Swk(gFrMhphlrsw(^h_1RJpmR>c(ql-?!f3;i2|Pi?_Ai{2EI$h84>+o;0=w6evRs&+ZnU$kN5S4dcu2eqw`RlZNr}Bribb|#4tz?X<S^w7if-ocj*^SXkURt`tDRauE=C|bE;Xau=lOX6H~xwwfYKXQbDwf5dcC*^%<qpJx6%p9;g1E1i>{qdPhLQzT$!Fj{LimV6;3gHliLn`AOUp5pY3BrT8GyW|<Ha!8%B7*I^2X*zb}vHSs9g*riGz7-4WM61HamKCS~42H#>KCgMQgdg^;G7=^G5y+JPw5{5{|h~m&*257$spYbfiN;1l&rJuMaGvE)wpd0kDG(~pZXj|#3tH_|aU63-=#hJRNt04tRv76xx=-iN#84ioiO;EuI-p8)oi)Ye@P>rcx%4-&e;ZyRAPb8bc4Ek?O0|r7|L^5n5RR4B<4-KFn=g%S_J^hK12kw3n&o{`J$1frq=MKd`z43L$FPg?22Shm_ULU$^MPYbvUdGMMiMQZ3D!}x`u~|ndA~%h>I253CctVl#$xNn80v=~)@=!w%DDg1J52?&hpru*k0WnV~x5kbDPMbx$Di|-TR2&zutxNi`e}O#wP!YY`Z?b7Ybt6P;Npw!;WDqojEz^gcjI#6_1|FxJ^AHcbNB)UMR}_ByM=c-pqQcrkEm#z5y|OhYSJ6Nu$zLmhTZcb(>q?>mqa2J1RT`-`)gyZ-5PA2Iz78wPdI<e1+>(2d+wjuHos<+C1h_6fAk5kE`*Ac^R_boA4^e}x)*=fx2*Wrfu4+zjT%TZ_(}uA5KCFl;DPL&53`K3l%n#uRwQS9t@dh)@=mYF*$Ele-3u%1A2oitGQb4xe7<fZETa~b39n(qJ>mDNRZ5(L>nirx4%T8FHWY^)|3=Qv2L0k?DO0n8Sj90TC*#ZpqdHPPO1Q8rQLb`QVg=2Tr(-yHzTFUhoa%icvm2jlwb~Bh~x;5$Gav<{6WUT$@`<qVCxdQ?m(A)nLWi#fH3XV)-vnkITs^%4iOFFa`*N!O$HawXf>GMTmKuB>4N#u_fq}7ESF|Pxq3XQy#$v6FY_v#w_3n(HB3O_%+`Q401A9sAzW9UM9p1X8^1;0)8xEp8tgHhj3pXY+F_LX+i()k~V2CJWXTh>pM5lmkMdRlEfJ0M9!)CK?y5G0_0Ae$9X4bU&roCT_ntF?xNA7VHY$$R~jt4gY(=OlTxySsa5<oBjcmDAx10hofrxC4{}+5-qaG6R+ZnB{cs&BijBIC)YFs!$Pg)Qy_*^FQHmtxW5yl{)u>2|po=Z;@+8XIHXZ^hmq;+n*g09*%Rdb@cHoorcw-A7;^UY{BNx%7^)|_pm4y=9703#v`^ol)?45yOS$)JDE%lFpr^_**_!fi0SGWOu@tBTl=7o;Ix5V$k%`Q)bY?O!wG@>L6y#%oR5M&;Of4)3TQ_|97te`#j>Jr4GooRA-V6~(w(RLo{~4UI}r$pS9xDYEDx~1Jrd>JNETAh`11XeTpHXZvl&5%qWX0Ct!dzOFO4y1fAj*pfd2xmSwEZyfs1$^E{evL7U;*7u1j~*dykMl=#vzg3d=!B6+9_swRJHHum0YB;DIA++Z?}`zfeWpcC3|2JFTQngpdEEbv342;TufH!y;6OLw~@Jc=yBi5mMlQP*7oL$8mT~6MRRqu%S$NvtZG8p>KW8mrJue4~tO|KRDXsKD6^-j@yrROxjwiA^`5?G7Y~HiNMb|4#a&AqB+$dn&N|&+M+ED>_#M$rA^RMz;zr01YOWrh_?~|hd1{sup*3bj0)1@z`&R@namV1MXY{!Xm@DqI!vp<)nfQ5(v9b*M?zxZvV3SrxiJI-qOCuKa-~N|2^cp;B9~w6$fCf!2~nEgqxfR1uj52c1i`--iXs(g`lL<rr<C-mW1!%)djJFvzv|Gv(S>+5&IB}Dc_-q5{EKOetws0<dBB&q!QmZpY}se$dvqfMr;_gd=4onXaPxK6y$q@zu>{2oSU~{#awlk~dD^sr!sVXsgVT*6t5hH+Rni4x)neuashB1OhJnKKAVpB+5ybF^;5pEm_Nra8rmLx%8&x}%hiO8Y^6$mHa2SVaC4g#x0R&(;TKVtg!+&2eb#?pd<MH$T=fO`XBLvn+ogY5i_v&LD2VUiL^SOL$A4*7_N{i!Rd~`l__+*7NzKa#;?nr=e%KrHxWkF&M5jJ{2zrKCWmL}BNIN|ZAUM-~aDXg<{gpOjAi_SWe4+D?pf7<C@>z6aSqy8QpLrXsdz6l?#J$=l{7y~?IbF^I>cWwCIiV(Pf^~lM<GthUkfW8sMtd0t)aXK8*aqu3a!y#*w51wwu+TNP1Fj`o(FgbC^D4cLkM}$r#<p7n=H<^xqSdK0MK6<DBv>$&?X<b*2)%_=Q{&-M`TM6CrN~M*~Hfaoy!w@md=$cbu6{{j5tAqN4)+vO-3Z>5~-&a~ceyuK@e)P3Q2ndRjD2aaOwzIw%;WvzvI;Z{J)}13`z(4R9tNVM$L3D?I)y~<&DBpnqUqTt_b1O_c-rqqb^@M+D-`kG=)Yr!{Mh7i*2jYS58e6k#i>+TeIVYU9x_4{iqueKSZ;S~1$Xl>O*CdN|$7YPv&G+!%ZR=*i(INaOYm8Ak;4AmUPw6Oqu4W?Uq;j7C94KhOfdJj!4O}zchh^)%xL1KSV*#W9j)dtxPUi{~zyQ_aN*cdE!lt$|KvMs0rPD^FD>zZs2|fkJU7?`hMxFu!LVS1vOn3{S4mcx)F+vXH0fOVbgf>>E@I_hQeD3&U$u&t3Ol5laF;<`UIcVXNU#s&e>2nN~8Wr$@gMy##w$k|)&icIIF5uuMmloOc-@~5uYlP7IV?#J?&r8Aiq;v)WUh^5{KLrGUaKK=|0FVb*hjhAA`?N|1tQCIs*<_TK%IFe;@OTow^XWR$m+SGbT_<(y($!c!ww6)K3Eg5=TFT6}p?O0moYP9^hz<!Om9@FyBa{z%H@_-nd?{(&8jFZ{*7l6x2ctJI_i_Ug%C<k*%C;SAKa>gaQCa8whcDx^t};3~twitwMg$lgyEepPEbVjAd=W(3pL9VW+DZqdX~Om?qNR#}z!XlbXTAoE4QOeC&-eBKLLpH8ZJ5)g<54?K#(wgH(C>1pJ+&SRR^Q#{r<hZdbf0Rcp8G>FGMM^lYFg)f8)5WDWn~?mQLWKJ*esomAyaFoOKI9RB?QFtk=6KIskd~G2np80C?7rooKHfqgtniC1{Ps`*n|Xc`&PECutn>zK9&U?_RBO$PkqkpbNgUq9RC|m_U^?g&&gIksD;qMhUky_v<bC7&5O?(UX4%XpSyGG9o-ooGBg?<)ZwuDOXrQ_t%cABe7J*Oee7Y4A<_z?lpo{M3LDb*(4(W)u^FL5!~~qd-_*yXGDZX&ZLFJv15c1})`#OEI3Ng>N;{>;pLRk=q#f&{bW`x&K!E`s@-bZ2H*It%`>mv1Ep?CZJ<|ROVTG+iS?iRLWu+}Cl>DLwEBX1G@@aq#e8kcR6i(@M#%bkrMtxF`Hit?L5&f^JT==~sYz-a1b>*4x;oxB5yGU75E1{g<+|V5Uf6oV^S?G;<95$vW;&ix;Zlbu*7`08`$?b!`7>txrkQQPbhsu`^ViR71eLJg-kaBVFbqm#0Teqo_Oqhw8EjA&;^dph9#@v@JiQZ<yNhqnCqOQcDD2i%bO*E6~9^OovYGPpx>{>QO2d{xbbT1{plW4Dc8osOX#ob#mJeml$K;dvRFSN>fCIiFs?v+^063wqeQ55A+biYFp1}+2BO*hGiLAe(np-l7#d>~CEXHzf3ut_EZUCYSUHHPJ+(4=v6jp?k$Mpww~o*@~LlOkUA0>@nA^C0U*$q4a^E?iFx7U7)GTXj)Gz0y<>LKFFLd+IdbPx9V-^12FD5)v8cxy0$ZTTQbVdr#X#A<+@ojHh;)sHxQ^F;N`lFy8HSc3tWsX7?S1s)lIdrgcd$xg!f8;4l~r7Yv3%zxX255q8JeK4;Q@U8kjj0C;2Z>4ui$I5ARZ7xU?;d^bBr6r2M%*SWXv1#Jd$Aw1$^I;=(T1g{hYC`_=H;kP-v2-*P$2=&+PfQyzNDJso`^Bcuy6qJ<!E^rtQnMy<=o!1CW*4JFo1jV*~^gRoGgbfsKY?;92X71;9(k<Qzg9SsqkvpqTlOMU^z&9YiL((8r=MP&noN9BS+Nj!Ha5Nf=hG<x9J{y*1OIKi{>i7OsR1@))J~7eH#oAa<xZpP6bfz<{+4E{-kyk~<Mal<1Vs_?MnM<qISO?q*J;oYoAR3}yRXv);G~Hl^1cY%C1BOdTRPIecB7um3LWNn_5!Ou~r4Fs%=TbrsPX?udLD|-4#iio%_??P_L}oFV{khd%<eKC*CTWVKWo{(F>*5kb3}97NRYT1KC-$1>C+3>Rr{_)1SM95cpRsG&KZE^1=7B8%r~avV^@im>Q2kXf2-(wA4L(hSa9swN$z)(f!>ZwBue}OrF>Y>`hUHo4I~&ZQS;XQJ81UvcreX_~3`d@y^)P&<h4P6|E{9V1Iue(1{kDh%<>BG=10z98fMGBz@_k8=ky?Uinuo83VnfmWAg%L8MB$yg%h36^22~d^Si@Gkn0xWi?oBYkfaEf*u~caiz%+xIzPXA26pZz*l175ov;>cYQ89en18dX9UmGagD^VyH_wK!K-TtK;K5cJ{h74yMZDR`VHBhK<fyAT{Rj8&K!f2|}npv87k`{Ysk@&6AIFeQd=O%vR#n5>>3I_M$vJ2HzSNB8<(5fnK)SWDsO)RIPak}qU2>xAj@2#q;z44lMO;`AN^q_lDRf<QI<p{prfp;qeSl~^E^Z_0b1-QKDP~5ftFynA*l8m~SZq@T%DXD{+fkHn307fP<3J(<Yx(W{u7zHk5(hm*{rJE)YUBF$yUEnfIu_g-@5tovH9vc$|Y|I5YFOuL)uZY5h_u_Gm?}cKbs!({7M%DSGBGIoa1QiT;-j&`Q5kaw3u~5N)EOfU+K~YgrRg9Y^0g7D;s)E^_RMz->t=jYZ^}QFr?!|$;m?aeXb)1Khv)(I;RaHeX)_k=eeO*R{_wnYf9f>--n(7|u{E6=Qzy8zwd9*Rh`=H0R=B7TKT#q9<qBW!8d;hxp{H%4(){LL$@a36}{=GyksverAK5L({){E04s;NmyuJdm74iHhe?GTcrTaM&L2^%<<@eW#Yz{dFr0RbUR@W*~nosGqXXz4<{XCH*^_QZ71dk;v`qdg&!NN-3J4!d)v5l<H_$9XCj7UOlBVZ7Z*?5-uLLaC>((fJg8Q*~@Sbvv5%g#|}G?`O3>=#3cP5nJo`%6pPc{O931s>^z)Dh8%$hUapG@p;ddLllLP@WY-+Qyn`DXzervtsO4t4T47dlbi`3eM?H$mjPTD!9{Q{?JlkNZuPE)C1!kCMXQ)IA|j$b5fRU*r#<?#by*)Q^yRipJz4Hl(Hl!kjOW_RG<5IIGdJ=C5v9QiDhyEq2PifQ1#v0f?|P<R#<8Zb=#2wKvzVrhq%lB}s@9q|*R<}tI?a!`%@`rjtO-Lg#SV+{LtIheV6m{=3(LmBuvje4FQ_jYs+%hnMKL#r1^e^Hk{f!{XTy~`2*F^AVY41!$(pvFPtq`rqMUaGHF4K-T4V8z#(E-c%-B(kpeb0og<D;RqAx`|TvZF}YA%tBL_6<1Uz-~5ZO0>yX)FCXGuT)x4Clpyf?m(M4ngNkV+mbrR)EuQ`lT2g{$?;kk52XY9Qw$4)uH^JL&(krxjP57D@E(|qyOky<g^N%7#)T9=Y!r`_kVTIoTZHBO|U?fG_s5b8G**NL;nUboXd|s{NRHgZtJ05r_Tpv^m4k3Ueb~YOVe-bnU2j0NvDmOWj}Y!R*SXqw5}%efTuNGI1by@PptmX8_Y60o#<qYk$q>~?(tNg=-{leA5w^Ag}Bv7VOtDxz|^=p>Cac2+~)zw&wC+V%ts=*&UC)sBZlkNwcMR-i_Rv6psxrSbYY&7UG74|hnP_@EDo;*uZTu*B)=k*?xgECdc>eGD4tMp>9_8caYB;Vd$it#Ju14OFeczb)eb!@h{N=gA>&B=aKQ82*2KhfziY(Nlg^wm%Ln4U>JWybi@0YL-Q;+h*m_v8+^7Ut`8nHw9-}Y-ARdy5<l%TU9E}q_Qg@VL$dXDB#fQVSaAb-{8JMxgAOy$^fB*py005*T?BcJHDQp#<5YhfYsC>06{Q+@p3cfp#fQ8`C;SQo%;DhN4;0&6hrW&c*1R00D$>=PD^}<^SR8$k1N0K_jI1<v*O;t$5x12;qRnBo=CY2G{bGPnHrC;-Mob8tkiV89ekv`2jW0n;{;cy}R2W83<cW>&nUZx#^n-ko>*z6aK?d>C1pI@qxsL(E$vVd9`tQs;FR^{clbZlO^DDwU}3{Zu*)1>!`_Rx|_o@||zk-S?6xR!5t$12v%jQ~Lvvx47u#BL6h%%GfuO5+aEC*N4uuNAv;H7j4nSEei3jq}sKufS-B#M&kocQ{MEEGVG(tHk@E_14TP#>yqhglA&+J=$9NCuI}PT}fw{zUa4@8b+SN<V(j}zB&M^XK-(ptD@c%3O-N3vHVN+O?a{JrCx_85BwJBXv{Pi=L8TS;?=;X8btE(9Q-{SI5|iFNDEo#N+oH0pDZkVZ`(XQ@c}bg1Kdh{PLTmG6N#GVtcnCX2?@N=Ly!lr!>(B>);*L`7YVD#(}wYO0BoAGP3E6De6TcqmAZ-`ieWecyTH%lJaYk7*|Zk1aKHPVU$%=r6^W^MTOKZ?tM{6Ycl;wQB+pOya3nY%eH^TMR?!(r-lIQcmCTwMwuCMkQ<1=@3Gd!=OM)jsmFET@z;*^gavTiZ3$_D_gMFfG=s2drTK4~?a+8i!@8m^mRn#eSH!M(Bv<JY+Rj$`Gf(O0AFZ~PaOq23{pRw@Z-AOA~RBQ0&P=~!+-b-Kf=U5d*9KxD-M8tw-aw?b>d@-igSF~T}LQ-K33&||3W$avHX-3*4x$(lk4nGmZ;U)bXsEE{MKv9%JsI?>v#1rQ(bx0m5=~>~So^o^mw|(dm0jo23=#UV;8@jLlA|oUBn{<2%7n^emc0|%s766m-ko*3XgA%mxpdgsb$HT~ompG^F1Hk9hOI=Jk=QP;P@e`K<MA#_x`f91`h{_@q-||L^VwoKr8>w@Tm^Y~f*b+w%Rt~3QjoK8KD}qlbNPXUmMsu{=_UwnW28ZFB;q9PM2VPl!os8UyzGvjpWHnc(i<@bLk&>}cneVCajmL54xjUC)Tq&k<2)#5Xa|P4TeoLVge~IMx*i7W3$1)Q>xbhJzt*Xb)SE-e()EZ)Mp#e1{Urz++uhexXBpTPsuywHT8F6-nzz3~#Qec;0;Wt-*Z*#@WecKkZDaa~wL7!YIbmKQw9P;SLI;t{z_WR;<pLN!=#3FU>W`&TbV4%-Bv=XUMPZ(a~*=5Ik`dNIWuI;-`M{?TER)qsk4;Y9do+_8j*p*5@Bj^8RN7$$0Xev{JdN5^)a{oAJ0S!P}01cu9QYqJ%7Ln6LwR3jA+ijI6*sgr3*3lw<K3=&Ua3ZV;kXoad9ydt|6!-3I*kE%w^*E`X3cH{bYPO|FdvX+YCr8dl0zHV*n8WrDRqP}10|mkYl`<stn|&^&k(aNDiFlI%QFI`9yblG2c|bvda(6>}xPcLYCMiGeMzJUY=Gye>u)>FrL6M*&l{2J^TkyX>wn)%;ZysT=hZq7esw%3FLE*!#z7~-+V&RSXVwmK@yPO1^I`@Q&%g~s`m4JhT+Gu48oh}nHXW5oyOMi}9v|smmKNT?P>27h&a_$Upb-TdyH>Qmp<N<CIb{iyCsU5KIeC5+9)VS6r1AF$Rxd3zCxSP-~9_#I!V0aK?B)Zv4YoP%_r5&y^=-zl>Ssn^$pxhqW<@>sOwfK=)gh~Rf-@XI^C74#?qJp2;(|SGaaV=GmNp2Ypw;tv<pi;%YV$Qpp`NX?}<?CX7!r(@ER2Ju=P4_=-j>3b`k8&I;m!M`%(|Lctg$lB_*`VA{;Gck5MuPVh-)_E<8)-Cf>9+uKFt+78iv)YJ0T=*6ivu`R328@+qREPbtoZb$2C|*dXVi~a?pI8VX>QbNe4!DlB#5xJ=B9ZRYY3YODmR5y;2V4CHKm5>o}&Wx62v{;_~{Euk@=h=DFhCobhp_Z++F$5BPI&XWHf-Cmmx3$r3Gh;c2a#eln4Qb*vq*B1#B6(E4|Mh!v6P}mtnfYQgr@8u`y5IDIzZ#x}^JlQtJjXU+jovXlu2ZjE2iUijT+$$-C8Z0<Lhd`s!MWDr&c^cM(v1Ul!{11gw_@tuyS&P7AoMOZgg)q_Ew{Q`<2ouTkU(`{{6~i|U2a^0yly$c!Enm4Oz{KvSJXBE`QXOPe$h!J{dI))ft$9{a}WeFoS_&wwa!n^6OVfzC^HwuWL@MXsVK(Ux-6qW|Pm8U@Gwd(HT207h3CeOOGt60)&ccF$sQmBiqXGf~v0jOLC02$9LK_R7!JQ4m>+OyZQy*Frcw)%CWbC%7tvyX##om2-;;Ug(#0711|nK%0P0(%Pwzp^gxAd(`NZqaav$ZB4h@3)Ao*arRLJ+(0s!Bjv^_#!(?EML7cRkh*aMCOOKuavvSN4(6Eg3u}4eumXfK;E2tfWjL637j3i&{oVT8;+`OaTGyk#!;Y1YsUt!-HM?%SIN2yh0VTKv;3I|crx$*kB&Q3UAbm#dqOZiTXzmDizuaR;)Lej-U5U05O=ebH5;CMiVs8JgUI5-?+zz4+A!2Bw;-e@ub3cV|y|$DqA#e<sLz7V+C7jN~U0aNFk8vUBL<Hv-42F#x753)z)|{ypK%Up!_pV?qDb`&h!Us&->yPAtbQ-v)rsXxwTyw$j^m?mf@HQHHi84_L)pCAu-uxt@0O7^sOa3gTc`)iCFsE^-6Is0Li?b$)(PoL~2E56HUv&xpb<C59_F_8&amP_ZpP}NW8?TNwytUVbJ>ALG;T{?nxo(LdX9ohGD1He$f7AgIa)WAs_e}w9((+EQDSv4zk#rp`tgV`I65=2tBq?P-^pOBoXGMJj@{k3gXPfLD+C<DZ<{tdU3Q~6UZJX~65H8pcpZX>mMjH+uw9dkg;N-1B4B34&%dB0qD!5iK>h3`^X|`uZO?Yq7nlq@yao!cAB8NRx@1vgxCl^tdxj%t(Dl4n2e2k9fqARFu9IXqXYj6Uxd{Hlr;&HqQV9&I%6Rb_UvG$<$iczJ4N<b29Mew3ZMC-r>b?UKbP<<mU1!e@t7>8VEIN9t99crCc>hzz9G8X@#4y5YdV3L}Kn+G~reAe4jWGvbWR4@-6EVDuWq5)=hjbYy1cLo_GUN1#|mkm{&uzD8i048g($oe*ay~#YFxNe(w)6$Th|M22MohDPL17<6IwtF$L{KSOBHXtC%3Sxs}QQ|g2R#D?FzzkW!M?lmMKmjuqK2}${Mu|e|BvL`kSL=^tms9b%AEZe+RQvwmRjZESNPJYv@g~|B(Q3Ua!?LSr?0TB^8?EiFrY|Zz_M8VT%XIL15DwYkxJsV7T2)s_O2)Z^Am>X4Jmn9nmd0uE-JIkD1Lx%$UqQ>hbZj^}hJ&<^Js874^Rs<2r=zbZW<ifwuYFeF^v<~b60PQi^SP@?ea}P~6#}pcU9TpBw!*wvTK^snqDm)6*qDa{?aL?2AS3^}7)@)JvJdp%PzXgvfCwg;`o{m=&3(WZI*(Q|hr&JFm8S4D!ckx9qPGxR;MLN?c;3;9x)bEYl7RPR%8;6NWc*NM>(B%R_4`huYw;~P{r-l0l95iJfjAe|LYDHHJ7{_=Yqw-DtgKm(4cE2x3%Rh?O&!g|<nf}yF2<J~PQ~+iM3b^|i@G!<r`YGsjtk}t&8DA77#jQfviD3xM@mg%lWuYSNXb~GtUPHyKedFeiKEnaoCcf4QgOmuQ=8vfxa^`U{pHzixRCg9oFS6}T{AeipLrl?8@4)*lI~wD4)0u)FO{a0*P(hrFL)h3bd)u7mIBl=HqwyQoFbwN(Um%B1OsW?QFEi`BaPTd5F*Jmj(p&DTe@+sZ354s(4USX)5z%V6T$3gXSP;HdA~&Ez;!M+&lqTO=3xn&@=;#PkW6`h=4719#=!y%Bto=s%C)`RJ#W>XZ*Vva)dd?0ZF)tSzY`cmN2qV&bcjmCET%|aVigkOo+__lF&&!k-l>1eXuo&5U8YF58i8E&1*lSSUszN<!YF{ES@-IfZ$J&yA2}kwKz;0*5UlAUU`j}Z_#xL@A0Dh@?n)pbJ=>}N*Drn@S-=WF(O5tn0po<P`W6Wp>8#<p+5i||RF1AdPPJ+G>NoAlKCzNQ2B(obCx}5T6;>isS5q+E;{C|1gK)(5OsRrE>Q>#+Z7hG0v@26n2XrD#FF*tw<!8ORz%#fSnT=6v`c=88$$!}>`x;m#_-Zeyi*k4nVheV?hH{D>6Y6K~(QfPZnfb}R3e%C_bjmYYWJLjBe1%TI*Z>xF8Hb+WCAhhENL9K3m0BHvuO!J$9HAYp+|0#tn+Br%JY$cv-lGa;3NEww7|fR@dcAW`!iIm1Qaf}?8j(d=$UwUlO8~l&%J~50pih9#?4xLA!_CLM_j!x|6crE1A*pU?R3XIre-SKm_Rr>wqyegDRw#6wx-WvgSoNS+1<-IQkVl8QWG_BDnG7M<;mK6-s*`v;RPnn|H7bZV&<H^iu@MCZtGoY4$f5BGAG1;5*WKlbl!4(s0%5!;v0Z+vHdje(>fDaAL5foxSb<HE8@9;NZ?o6NUretEeS*p!&Aer*;RRv>hoUJIJR4hpB9?jRUkH%ewbPjiS^sHJb+1wO1U0I8wZkCB&gcrjT4v9FzuIK#vbbxK!;9~(uoYf@fnNF5C0b0b{Lfbh+sZrb>Fulz+qVKgHwmqh%C6?e(0O8kwa2n;?>eol_A@yg)x}|guCpUH%Fih0rs%h1eV%TWp6q7|=>&$gbGxC1LA(!(>URt7F7W2bMq`vUXxLjp(XAt3H*IaJ`pdx1cW#!z-tPkE*^g2lN}g<K1Co^>%GS<X5ZkFE<P3m_!KxOt7Qvb^p;j%}P^rt>ViPkd>qM>%4F7j5;~v^wOrue2@a)>QAtx+&diz~#oFP$oKE>cW3{sI>a8i7WJ1=48keppc09(v{pq~aLR*Z0*RLRrU)FTk$#9&}VWMEep#2X==28E(u^RlfG;0og!EUB{*=u6q-3E)f#3CbrJN{?c0e(Gm0aQx=9z%8XF{tz6ZOn`;<wVLjhQ!nVQ%bC~h&N~V3MGDUWyzy)6qfTtXTp;Q+^ak44hDrtgF+Bm~uq-^w4mF_~LJEUDO<acdXV&5{GoG-yJx5-jXwW<LoYLD7R)V*)*G)vecSOMYy4o<JI`Z>$)MheA_19^rQhyVJ2T^~0c#$;LQUXJ+Ue1i!X7F$4D1JolH3z=K0^PbtWM#P&pBS=Blf6vaeR}Gvj==sUWUGj3pLuXvm|UVb_?N0gS?%uSY4B`0*0@dxv=XKgrRtYvd#{A;D3Gxlh$d?`eJzW=14~4fw4OV5-?Dzga1ei8l|u(;g8pG#Rf5ep$mM=p(W?l5{jB_LJk<KqKj0(N>nmA2%&64VCE+gB2iu=;|66mIiT*E#9XkS^2QaAhZ`5SXrT<N1Z(EeMI%kRBc(5q??+eFH=av;chI2TQuK~{X1>Lv9!5F}ZYx@H_bpgyMq!+)pyrKg{D7J|7ln5-hq*)#jn5S;o0};5Odwq5O7^izL%*Bj%tBdVI|M9qRf}8!vozgIBQb@P|KS%&^f#epaDqc3NLT1t@N<<1is+9`Wlvl#Xfb+s@MaecJJ@cs&G$Iw^Hn4=aiNK>$iLBb5^eABfDM}$9PvtU%mc#%ueUDZIL;w?c|2nL0`IAXx6zZ=Qs;~I9DS5>}BXFAn$5T+C{3WsRqvPZRhCTjcvhGosOYSg<bl1c&k7GqKPp1?q%AuIX8K|1YP(8?+W?#}{@;KnbsiZ(CEQ);z6LS|rS_9-y5b;M1ac%j0H1Y<V|CR-p+=<cp0FV4T^!;g+d$C-;CgvCtKsWh_J1dhiqRf@@!59hVb3hHmx+WU=a{i=vPx5RHQb6%whZ+I=E>VvPT_#x8dID+p1srI1AN8oXQ>1WjO(vsT7T!W#HpJdSn?PvLtBJ7?<0vOcHMFvRL-o6eTm6^^kcHH>Vpvb*)ch&8ohYrh-Nd5#ke55T@RCv8rum3#Jm4&nGXW+byMl-DHKxOT`%DwX=1@g1hVcM%-H<JlnymvFOFv8Mgb@f#?JeGfjiPO-j%abQxp6US4~`#FNgfqSd2}EK=BZ>;^z+cPg0qfFwm;q?t=R53Rz-kG3x1?BNqh5-1l1JL^IR4>WGOaN$=L3DSpMok_*~=`!bwrm6Wa-<YvQ`rltzBITa+&}Df~_1L*i|U|K5jdA_{w<)@~#!T-X-<`n2*lTQmi?aoy4l11d})s7O?4HRf4}V5=hn@OW4FTaie)u|QCn)v-#|j#EB%L<p0F&>av~R0}rk)KsZ@d2wS^Hfh_;V(RBL=DhM?)J4(h$pk&*Y5QCg6lFItkNYZD91P1cS^kTefUq_x1H!lk2-DxDO^HEXPV7AUHpnWt-QCI|PGBI7VAeA`NI0niDe}pmKt>mMh|A-yZV4%nT{h~1Evl*zemQcEDJtz#M)H;3?a$4kVC~aQH<XlEq`Tv*z3%_W7Bj$<cbaI@kya&UOdbb&zw}u*H>!<FNiN|gJ^8PYoaTXHfd1cG6mZzjL<KJ+hq^Qc#wVuK>_pZ5fGxQpd$`6<3IxzD&hoBiS@ykym3?s^$4uq&bbE2HD6oY>DkW^aI<H&yQbfJDpifnWot}J=a`XJMLnym1duErfx(s+MdM)TPnkW(eNYjalvO2N<G!G=G7h?jljZW$T=*nb>55uj>P>ZW3X^2EcTBQvO;n?<W;GS<Q$Gg@Z0VrtG(Q;lQ(bKAhTT!M)JPBafKyal5MgTDUWKrO+krNUA6S8s$A*LtG@DSm<uifj#*<L`a5|)CfaYj7GZ5!Ls6V<+#@IqX$;PwYMgk0=uZ-tqFR<CjID=z*<HJN-o_cIx>EBRetk-cZ)@aFi%oKhvdJt|kUyYmiO>$5c#TH77TvXnUS<)C)SExLBb05UC7KU1d)Dr>A62x%RAo{1No)(E7@I3ugppr=Ff(2%E7ogc&QogyR|i}G7`*Zy|;HzBj^=XOq`+blBB09}$f;4X|ma<qo^7Xs1Pi1PkUPa)PmLwW#cht9M3#lUK+V#aTRFt{CZf<*{4#=bo~HF-RPrP4tfY}I=Fy;)RX=AA>}wji-Ok;dBk0z)|h;1|X-86oHOUhP=dkU$)#4?Ln!f^v}Po_}_qp|`QyR8;I%g)47_=|tRSlq)Oq%!)J7|ABTsJ8(FFSah#jz6lpVmvK@y*15`gmtQT57hTIQ6tFAwJ3l}Kngas2NfaF>9<gtoHNr78JHW;o73>qpeLGfE!Tp`6Ik|T1_~?C)n8G5mnhhF-XshsCc%dKkv-ZtsNp#PJ0X_<d&MCZwcB0wDf?`$F03J{-4+zdACG$Cb<agoZZie4In6ZXnA}-%!)_0xac;MhKzL!3S9lQk`Kv{9tj6kC}V}-wirTApXa(7sS4|B)Zqhyy}5E5k*-1XQakO|qyP-AMVwBRuCbo+31laJ#w6jdN(4W2Q)0S(s4(nxCDD99h-c!B*j$AeQQBzF$yXX^%=k80D6wUPJu@^Lr);B_PE;eNB;$|EaXf-aIme6kH!xxNXjoMLkGN@uQdTrzACOsc{4zkV*yzzF@^s;<ua8hdlnosFER>XdF|0Wo-!O1k+3(j(Lhh>C~dU|LP7oMt!lt9SJ+Q<S0tQf?n?V`&~>c~u=Ip_%Mrq(=^O7@}{|_ty-trZ{qi6bcUKb1oqph^|{R$~o1N`o>0Jsxmy_qfH^VvaSWmbv0v(jHUKb>@on4z3H{C{iE8E7|!e-hF&@vj5evnk?_}-sg9EKPYj_q6O88+6xWjFFyX(v62$Rbw6x55azqxVJmlZy!$^W`L>>U8RdvRorTkEuNuP?YtNQpfsT=D(Ke6R>uhmb+bh+gtvn{hT)4nt}#nzPrbJ>FB0{VgWfv)Mvrn4#h(mF-`(MN7IDOi1ZuDGK$VifW~Kloj_DTZ)JG4SULCc*sF??3kUrg`bWK?Hn_HwX3M?^?!tmh%Gh;w#R>K?`V7MG?-7^RjZ=Kwnm5yX(%A$U?1es_Ge~1KWi4<|7k8Tn--8>#KQpBKLqJk=y`>IZpnFMn<kYD~RbM*k}vZrSPuTInc&tGf=0YOr4yzGDRuhyzu!EeTvxh+u2@UWEj&z#(+}oQ7+nC!yZvSUO&eC06DJ3FPOEu-dN#Mv~@@zV!fTyCWuKQbVDf>6#)74uwNy40>dBbg;>F%FvAchNor9W)+mMLbnN_#v~oVD5%PO7wNV3xspB7*hA=tnh5mKYG=n4OByaSnH5r8ShV}k(BgKnK;pHisOCFS*JW$H}bZuS~!zv5U92$YV^DnO>9^PM`#UqM}cb@%=NjjUX8mS+9>2E`z|NTvX5KzJy0*$Lf;HPtRrteZI3VMJBkGg$CncGO{r-<*0=3WOYYVWcLj(O6f4HS>6=42Z#7mm`YCwW8!B(9DRtXyV5736?2S8Oh&@|S%`^$6!5*{4_Zsr7&_S~-ERxg^phyuj^q(~(-L_t?M6Nqo4WO(S@uuPB<obz<CDQohVky48t`lm+74<WZY@;YrUMJx*=8&U^bUd^b!oVN(1YKK@XtoE5{Cxs2OU^KU(7DxXGt@8Ohq8edgPq^JOETxYUlxV0+=xLDm(zoeNy_UjMx(NJ*8=SpXu=wX;6|6|?gQzjNR%^jX*7#ga6{ZR*1hP3$+TZ(*OfOHk49biLKnVpoxF8!gkvVk$Ot^9H?W+(>^Z#ghCTDiVcO^LucL3`Pr3Qaf(S1IS~FB)G`<K7@$%}0>%(-^r#oiMdU%j#jZ=82%sxR;}Fp^ge{D|G}-FpW{>exG*;L1DR%<>HXBU@P_u<QAmM=F~!FhizswxK)M^>B=R|c%xf~ndbmW9o<aT#;lj8&PB&Q-hvP$^X@S-K<Xkl8<CP)9_-i}F7zNwXw}ZRgQ&2Br1Wx6T@mA?4oS(TL+IRfD=%(P7P;5-K;1rpY0kYD5p0I*+&UL{wbVb1xA8R#+`=nQCk$^k-_1mVJLRMxo>mAqE2<YwV@p#hV5aBhJUij8z_eVcM8px}^>~q`y0OeKVH%EwBLndwIdGrc33g<D_-v{x<H-@FVzT*=43SrOv_Te#R6?@Sr$OxK6Y8F|1i?!m=gw>wAS+9T<6>bOE?6S@LIUj)>M%z%4;F{IQI|%ga5B&36oa);^Ddie^q2BLS4%|W34=-{T*$muZG>B9<DQj<+%_7F`3qGd?wC=x8&p$hRu<}w*HQ5!c#EBxh?J3fW@7`lKm4R^)5fH`puGn|B+dZB`CZcl>qqpW3dmmzgE{-Pi~gbcBkM<XQ|M(pU*wb{3{BP0dB=~9d2wjMiQS142InqLF=ft<U+J8l20i1_x($(kMBsH*DO9{TJ3d5)M8&ag$S>0N4FZ{AlEX6gLZNNwWT7HB%j<Du%aDXh@;^WAC&0@UFoJXdm=g6BKcl}FETiJ4E#8=^N65h3x)W*v>MnYl`OK@qnP~O=W!^oT;rddydn!ajoNl+mw;NZD&C!fY=U{F8Rh0;)@knc<r#jT(e!-XFh2zqA-{YNb$JQN7G17?9)a{)bJ+vMt)dcC3I#k)j*>PxY$Hdp2MAYK4HmL%j@>B7qGp#MiV(DPXs^jr*o%0dXWFG?2vwWmuCwiOt7xqsvBH^lF9%JMKN>l<WAm}FjTt<2=)&Bpz^&O=My2go+X0>T&1fWoRrlVzg6aETn8B1kXnN-?OlnhKJOy<MNXg9^<5)61mnqD#f{R<NDc0QFMJf&D|(F~~hK2cNR5wHVc&y_7%ibEs{a=Nf1NKoM?3Nl;J?hX_)B)qrr;EY2iFX?e(vk`>%hwAG}$7{ze8Jn!A2<z9W0&tj>Fpv!vvD^VNLCaG;+k1z<q|U5ZKe)hXc$Z9=j-whKvA6F*0-l>lq^w(@{rNYF7i~Ue2s&{W1dL<)O;mO{CBo4)HYro4ON;n-GhZ(=9_3mi-hLk$HrmR;FAmg`O~GJsSA1$Z0~v>GGGF@bX~&t$-bCnsgt?pE>7*>~+ZkPQA?FJ-*F&@YhjCgy-hrJ9n1|UuF_gT_TNc~n99U4<uSz6-C7V6jJZ%<bIpD1c0NdkVJ*&lU|3bDQEdD>VVrelBj>rW&ty!{I;d<^})@mn<d5?(7O<se8W^`mspi>Sy4VUqU`X?1e`ZS#6?(HFZ<Hf<tdcgiL6Gl|~r|A@*valBoYYpuU3jf3n-2&nivD=GosmGz9KRuHu<or5n(T&n@an-gl)<d#ZSB~Xo$R>&ZHz?*q%BZ}-dF6sn3#qjrH&+~>f`(}JS_I}sz~Ae^)-Ow7d<Pn+&+`TA*f4lqP7<*ucd)yFF8+mI)1ctwtVwY06rVsa-$)t`?=MOwdElZ=Cx(Dy3r_QfN<5EL>OPkh3k+;#RI={%xHG)0vi3v`XHFL$E_{K-+p6K+@__mnoXm<<DfW1WfkIGKr*&^DziyAPstS)_9(wt9Gn?`B#db+pL>8=JSfNkzbMQG@zQh6|H-|5T5Q4)*Ggwu&>iuY~rrpf5h$uq)07g9r4WBA*a72diAC|1Tp+(z3;A*A)Nqv=}K;tr#Q`V5s{hT)M6LN1wKqs#DD9iU-X=s}{bJb)`5;I8aWZ7zjhrozq=QZe)6FKd`fcl{se&W2`2SxHqdI>)><fWN5#NTrSO=|!qVklv>(h87h?;hL(urAkt@V=AR4OW%C?QsjQ+pRNAgzTPCQ#spT%SB^0$~YY3gIa4Dv@gj1$?Jc~e&u^v7nQo{G-a&R11c5-=-&{eaf|8?4`>Wa%5-Z0Q989ooS#o+o&1^9iM$m1FDOD5k|zng<0Mra=i*IGq|^*y1Tkw}na)Sn+93AQ62mRsYiO_?tAc6Fl@xeC(Gj#?VNMHyjrQlk*Wg`8#bg6(gAeHqUbZ`li0p>a^`-^8(xbyLv7`AgQcllu7s=bMT9i(=?P`>o7UTcK_|=ifZ%cCw*C_imm_Du=zulov<2l99_pB^MDJu^#qJUGs3vz4|OuaGO<-wN%x<Sa09}c*%{4YFzdrDDYqZ`YhTt`|6_!$d?|EnBLD&3(GJoFBGOAYlbJ?sdGNL8p|;hxmi3U{Gpf*OO3A5mxhsr{oH6tWVwl=%;@J&*xpMGBLUauV|P9keeK&hz@CkSUJE8&w0Y#Obq&mU<<){nv{3kI>qsa}PA*E%1QgODC0Zv4&2p>KIO_tY&p&{sdy4Tx;xxYyv(=Gdla$5dsozfvBSaK*Rt{R8|e%_iIOwclqpZ<9|5nm>iPw!jD8%``{muwwiC+gRy)dCxDrQgROeqaV^lVllyGAOwsRE3bGQE&97sdh>)i$+)jA;RVhEx4S%JEbdyli8)Q%Bj4Pf%8lD4?r6k>e#L*N9XArjKx!8&JpPwb6ufk#3aJz>J>5VlaKsEb{7DTk{wN}2`!Bf2*JH4Z|pp$Lr##Ww`cDr<fZ9%Dc2R#3&keLMT5MQ=qu~oSxG1>JfaWL%#cg+Kz91iL>vKTk^9IItp^17XkVv!%!$3Qo_5=pv*lnPeRpf;CcL@(Z{ORxUmjDPlf%GZ?q1d1cZ^!os08BiGt_v^L$)k^75!(Y5DQN?0dq6q074?5`b`RAnk#8~EkvLsJNs(%r#v!J{1u~0o>Xku0)3a5kN;aDWyo;y3z7MF?&I8p2|40)#HbfZST(%`*=)nJWr<>~HWB>Q}M=1(r5^)6d!$~|i3Lr32ZwERh&dW2c6Ue%*>vp@`V*WWavyi9Bi4r(<ak9tToSSH1m7OYSWFsLp}Y@$~#2J`r|*Xu4)vnkat(AFoeg(_>V|GIy6B&f8?@u^t+!sI7LHHk)-I6EW#ONA0wLlFh9(-xLKNbA8cCD2?EFgc-#-<3B2YJ9Zy6&8uwT{71M>w$jqpgQ1yFr{%hv|rPEks-8~r_Y!Y<p?DOg4_+gM!k5b#SR~7E-H^W3t4Q%0}mL;0#sDR9)!nd+<Zy+0&0SBSL<m(;l6{Ijts2AD8VupK>@K`(nL3v7;dUyMUEXZe86&!Ojrk4=Ns6%4Cx645mN~Sv<xW_T-^UXk>vAi@uLvc@VfF0_OL}0<p>)NG$fez1xv|@e+DR+It4TuY_k*s<mI9Mg)Y~4yC4nZaMkWQDIPcD4lLXe={Md37uQ&W+;6E%<PwTq8dm`B%-#5frn3)_Sv+)_)}w;&DaXWDBWD>=hJeit^y*oQ-xmReY_$P(4#2b*6=`iOJL{cob_lwyL8vyUWa1K3dd`~wf2S}YHj^=%!%rpiTgG|Afd+U`&HupO(o7R)&4%G)5qLchW0rD15LA@=?#d6$jUIzhw^f+}*CD@3sh3ZxMIP!x>C9BC=?zBxS18y%zKi(onvu;~I}Oggm;3?YWI<W|ckJ8o7L<=%#cC}@gUkeCqEOj&Rvo3J-dOHY+$zuXn9j=}SR>MjM%n&AjxuX_WLquF$DCTqsnF{9k+HK&ert3k9#9Nu`x#lRrrHsd<aEQ1XK5hjr$GA$HwA6bM<ABNW}&KZT~kGDdWqo|&NFOm<Pg`9)ST$|j%+czHJ95gj|a5J47sU^&ayF)gKsawr%*-OIC(F*IVEmxKTO7{FmCk7bb<zQuX_F4i6h$<V`p5=y3da34n!sMgqWsW+slQV5Pqkh$+K|He(<`R7F#!Lv$X{E7AJw}u>(FwQ$y@sb@ORW>>PzbimSQiO)JmLR#O*|-2J)9Z&-}ci67{y*%XR+rfG5@YxJTvODNKlTsgi#Lz4k?2z~ri)P-I7?%XyEqp`$iblwZJd4RG;8N?yxhbF^W!>D`y?YD}3S`X(|1$R@PH)32t;sVN@2W_Rl)Ccsy&t7#2;6Q<c>|VcHZTKUlonhvM)rZLfTKL$6T4duO@9{$#^SSCk{IeJQk`-1+tC%tH{#YV)E4)&5HA8T)f8pY0heq!T;;zuhfT?UA6O@{&_{<q4HBA@*0U~yC11Iq(WOXGy=r+fq!u6c<?UdXA-;(&rxq~O!WhqKjGNb!02?h}M5y5`|=&m_bce4)Es#u5$O-vSDxml=k-^tDLgl~etML&F^@%1oXQ*yvbIVr^b9b&ZBHj38Fkl5)GjRz-!%)ywaJDnVtF56TyU4G+pD5z9%Hr<`+`*X!=ogKano}(^iZjLafe9zkCS@^3@t=Zg$2->0Ttk1&kISR|2#T+5F-dE(!Q(E`d=wr`Cx17lQ*czI?X1pnV>xeq5Xp|se$Z_n3`@^&6ic!%#`4r6=`{2}WQ#6-Wtbj9Z8JrJ`hV?g$Q!y>xO@!dHK_|Vu7)i&I3l+bz*}kx>Z#3?EmJQgH<c16t06aMukQWr!@Gk~O+O<tNOjf%^MZ@_;md9ho=B1=0FL;c7CPSzf(_N>DoMFw^FQB$~oHU8w@zC-PzigTamIY6Vneb%0E%FZu0f<QVpzqDfgm*g;3Hgwlx;Yjj!$R}5s9t5KfN0n|lYSF?tQy|p1_x$ol`NDEDPUyd5djbNW+$6P?)3OTaHpd(aA{V2l_!r?=b4H*QARo1YjDr2^lLt1f-7%t5B)Vv)?!AVwWT<;)}tg+^JXvk$^zrTz}wFkCMzk^ekXcI3vx_H_6@zx!f=sB!TuIbJTe*8kC{<AtT9H?z*MyU*l!qMdNgDpp#=j)C7&6QW?Twx=j1Hn5=#m6IC-pgGdjR!LzbNQ#;~#Eo4JI27U!mqFfnlgk|Aey6@}(ioCK$<N(U=0fyl5dMIk&#dQg9eez@p4n-JNd*o5x}9{Ea;*RAY0lLF3++N8P!4a3F9HYAr?kNE3`m8+SFxLVuhGlB9-@hR#oj|+U*R_`%3zFe-4zCYxw@WyHxaV}Vt^t^MOmt4&Kkh#Ud#(mp@N>sbD9tdqf^F?MB>)pfL+_P3WS~T&$<b$BX9wb3wf+50Knl`$e#!;G*Jx!HpGL;%)@Kj9Ipu0M_$1^)Yz6Zt4sBt!-A83Y*!12r;lGB0GSKX{@D9V<xvv$~UOk2X&LL8jDo>m|U2iGzET4C1+pfhy<&!wche;Eo$mj`<HZulM)`g7H8ENR+|P&?`8P1aTp1aOv2ENz?L;^jAmL2(gye?Ni(wtKB0!)?eEw56o2{SWdMsXNU#l!$5xgQqjJF2cRSZbSdSG#zgU#3c|-bdsAeJbob=EMJ|{ab(kBdQxfvP?3F3avaUcxK_Ng2lHM33Tr{KRGF(_wiN>}FF2;A313W-Eua|sG7u`mY+iJQy(LF>CUgqYm|WxmPMcKmC-QDd)^dxR)=q^HW2C?P-9S}pzz0<Ex97x##&ehV*^h`ba-G>%@}B{I=-ivEq5Yqa0Vf-eOb`EYYLP$Hp9~u`rAxBc4PxydI^k+}2zu}0<fd84BNb>0WuJ6CrFDw!zX732@s+?p?GwM(4wQvjvTPhF82{Zp#6R~#{-2^43*hgR2_EIrH`a9_O4=-@oFKA%Gm*ve1&8n}Lg#RYW}5Kx0E-`=BoLsFx{I256&Y-RImGDz?XD3sKtNzMq2?0c{Q_QBR2K_u<6)N^M*{k(3im|ngo-FnP(Vt_ryW%z4vi(RgxAKKt7@%3o<!{b&Mxh<DI85+Tq;qZlRu89#Ha%AlFoduJN6D=z$y7ZkN$59Pi4CRbp3z?46jH)+|N>&OA^%fNJV#EqcS9XCZ=5&yI~!QfvE@vRh%f~dPWWI#Ck&Z<6olHR|Fh{T|*N5R)mEf`>>BRx${mR*!ia*S#%w(r!6OxZGRfcsyS^j9<0(wwc+K73cXrh@3XaQe<+u)x9Z=Rtsf0Y@VUr>07NC#BRFzMOqNmqmJDt|9*lNft+%fKqxa*Y^7Jc<BH&bzZQO&Nx@L9abCKCL*YAYpLX8o+nJx*6BOPYhLnW?0EArn_xI=WzjSCSX6E=eDTN`b6oJRH>d(~_j!2lJV!+u=JJE-gx?4;N8Tgg-eGEKwdwZ3;%E>?;HMEP~w!%4*fy!5G3xyP)~M>OF#`VN@XN$+*$mE)sXYU~FM?_G_MW9Dj#v?g>5In&K@;ka!0D#)jqus|G~a&dPVeBu~j$Iqcc`1yhG*-K;rG+bqNF2c(JEzzK5+qcw3L#!ue4TDV;AQ~hFgO$U8tb^fR2uj?48Xhv@=I6>X+`XKsPEbjruu56!;x2J^3|5rLTlpbH4>ty4RF5WwflKwuW8rJhe<6sIwCofpTWVYX2&|6E+TwJ{iL|OW>9T&gqz58qY^{OcMc}+FG8zZx=yMre3OhQr5ViYHbyxw@hCb9$%!LwNijfPCfzy8dPe13ggObX`ISfnaTq(6+Ousn&2F7`$iszhF3SmNN!d}IE%U-Ueo)r{@U@sA8v9!GA3BmO6(j(4C1lg+mkDuVa#|rhdbG2Tw2LSB8x7@tqVSY6|_hB{kcFbD+<VZ`z&Z{%>c{+r|yjYm7YsA1oZz@XRs}ptI*&sF=M7GL1Urp$rsfLB`|M`2ksc)&&Fnne%vbU_NZRiV#reU1gB)>gZ>%R=mx6^N~{6H4Bg{a*U1hJGY_;83!Pz+<hs;_CisYS4**fIVC98-tuk8$_DU8w!9eOm5kQn-sQp@#-{p+i=2OvUQ2R;>J9dl$60iB%#R&@YBLSq_KXUn^13fm3UH&reXW?3`~B*0m7K2<AXRMS@Lin?R7T)6Ri4#s24MMax!}7Hw@Ab6T>LOs?|p(foHyez7fBo1ms)o^EBh>hxlOgF7Ohx2cDG_5ad3KRz*mGPDX(f31t4gvGV<YsUITx)`jzVqkAal2?#Mj_D7gwQ-ATSGoFQ<6?}hE>CpeBgxmj0j+s4?VRMbuTb)N-wGtvxUUi~N3{KtQUF_wC8q~-yuqX{X2I?~cuSQ0JB|e0xaT$EmvNXiRUQBL)8y2kzJ%)phhr5GK?v0~OFyy${vi?aqIyfJs`IQnLE_TKu(!4AWcV{Ve}VFoH-m4|bWKRf<&0d<?r>0+JE}J^1Q&^f4eRk-gd<DNb~*~uCsLP&HPno!ec{oM<vYMt$$5xWh6bvn2(XDn_-rRypFy?HF#SF1F4gWzKTEM|wA3I>g~JJkBlf7fCO8zTZV~#%r0}TX_{i9%E)&pVN<V<i#6U}*%F};LE=1uYjU1GOy1|n2Or=Fx=0XSjtHB)XRwX+{5<axXYvGL2@N+-^oj{)Ho5S=v0<si%Xqb%sGaa)kQ(;Lp0&5}hAM#*I1;x>IjfE#4Si)1|Hh`G1icOxUDE5iqEo%@Ti2y{WJy0o-O)>P9Ck$YhfYsOauV(#T2}S>}rHUn5Tc0^S21A;Kk91X{WX1%2(%z4cw6S*`6EBVcx)4I<aMfd=art=twr6(cr)m9QUk?eJDWVz!8aa&_EceCY{SC{+r+n?R5?chyR!U82-M@*SBmj&-N0AU`<Og|D_WJ>#!A}5A%*BVw7F9+R%oSoWXk7uWi<`w_==g;Q?wxgut5E^&2<|kdS*;$4)6?QwZ?+2CE=w3oD>bSVC0*&Vv)B-va%QUt1e(pqP+Nh5mZko6B|^*8WiY-NUQy&4N{$#<NLO#so237y%kZ*CtJ=o-^Ae>BI9tqr-xkAV!T#AG9t#GrnE{76Ei?g^k>R811P9ZtzOUhl&@*8dIZ_s{Cqc5tAgL|N>vNYnIw1~5lf1>DrTCJp%z4Obl8j7HTS+Dwx12;rW(j8}?(Ya$e#Uk>IoOC6{nLA)mIVv9KG(|?CZyH@mbM3q<vw;#&=M__IFc66+4PG1TFY2Pa=|2&A|)}tyJ1*Hj6KuH@8+k^sma$BW$hN_4QfMn=sLT+vWHo#U6?5(k2W=YP5jG5H7yLX;%Wth*c=Bvhe|Mz8WCywB-{fGT=tlXQxfFHm$s@XO`KAS&F@f7!>_poHybo*ym?BjY_&xLJ(J7vy|uN%e}8Gt!Sp-Wv%bwoX#RdrV9~_+<W(sI88O5{n7=V>IV!S)c-rw`wn<(2{oi_%kdPz;X~hFWjPy(l9lw)|y9Z@qVCHjQW7?mWMI;-ji!kw0^+AGyi-C>wUg{H*i+cO*fKThDxN!byVz=l<JX0vf2q}n}oUWaNQu9fdpnMV-`Mtj$xpG#7P{*%@x+6sURkCiY_x*$%Rv>oA;fVDkhV^C&b<Y^2^qHAnpJ%*bJw5||?M^6~83-50v-;M{>0wa|;Q6W?l>XsR<GZMyEEzTvMS7OVM}Iv%D%)qer)K%1)Z^Z36;d>)M5T|u<M7d3`Yn1%iK7<VxFuQRS|yzifT1qf3`8}6iiXMZYh>2@Sc_GBg)$KR2Yk*2t{;|jV09`;YN4OfK7a?Cb-5E27ZRQkrVQZ*N?+oZu~=^~nff!r^qjyP2ZC<>vqvv*+?jJwioXwv8w+(bFxvg4g=Si|uj~;Z?i4n<SHH`aFgD|GrGkHNqHA}E)@*N!hr>JO_g-s>f=N;zZ6~!>vJAEnlXAb3>+jX{{6l|`7f}<mAsw5F^Kv+}wfvnP>S>!EDRFO|TyYGkN%w_+EE#W$u;(X%u0e#P1-2hQ-my?kYBOLnC_=MUp`UWJB7?R2=P#o4eBAQ!6y(<oW7(BRaFk`de?FF6$aSl#s<lI^1hpdjV<>ep$Ov%ob6FZ3J2~#@1qvYXjy0by5PdRK;V{adQi0?=w%$~f>zgv@`Vdes!Dxa5GqAdZVdT_VaHj7jA3Uwemk%E7)|{PHI5~N)G7DAeHF`i0UdFH%G)kf?B?qrfMhMSOKIqtE(5h={$b_Sf?jKHLRXKgWiC8ZW2VNHGiK6k4K##NHhlJDA@|u{d!yRc)#DpCV6ETe$^?4<MmtZ(Ak1;NF67ARe$0xTBECcLm)s-I_BUj*N<ya0OLt;%J%QwZ#`C;%;w<a92V0|>?dudDVC>s(9%XYE<eOVt^41M9tK#RUezAFM%MnjrDPhrT_$c2w!%qLc*w!49@RO$+XQ&%Ug!0+$1(T%#&|KrO_pj(W!0mdss*4$ST5Di3J3UsacCNQLqmCzd}Q1*&LmdB6}E=$HQz??STO4X662%^#;3$R?72d-;W^e8#gQB0^_a7R0Y2C=Z_UPZbFX^`-oTb2?lUQ<@ogeQDMenaL?WRD-d#Z4|k>(~bqMS#u0$$C~<XNK?>{t`u@fdCT$5xS!8i_-wRP1L)q^GT3_RP}>A%N{|4vLgdA9Hx&h{Rs0`W1G-p{`}omD0WFc(QjpScLbEG=L@+jzqc>fp%s4Nzt!xd3Ng!2)J8NM*Rv)8c~mq@nuP|*3K7mHLp`XhXK-3EpA@E(f^uX1Iy>S}(V1DWbjZU9&K2Yx&!bbJA;pWVU%+QmitT7R>h=~PEv|_ncdfNwj-X{yI++2J;RrpGoE*1+zQlFiN|HFRN(gnDe4NN}>Vw_BtrO?9eZP%mynxz9@CiKF3-Qzdj0Y`<F;QV9n2{XBbpJ%<eDu!B<}_^f%op`mx57)}Y+lkh7c`;i_rL{)UG0KDj!w%5orEx>J}|UFyI_DQ+9<{H`i9Vj5awSn0?n7hv=zn_pr{<nv)qHu_(91x{OTtUDPJk|(--{w)?ON9)eJMbWXx5gu@SUA2JO=(G7n;Dv2j9>qz;`BZ`!5z;<`{zc^7y$jI<3t)-B;c*-tL0Drb{(Xwy9get+|h;7X3AIx4x2u^?Im7@~UzM0?$c^JPc~h(*YyXob*HdIX0p686P($mcNudzprAa?xeTrQ1iw=w$Q;Agdy(Su1L1$O<velE4^28xvl{3q|jZNBNonv4;IDbghZv<04l`d>iNU*{bnW9G8bg!iZ>w$rL1tl$OeUZCcD_4Q3$JcG~DOi=kK54bs-0;03Kk91J$<ll-5)F86bcfU7c%&NihyzBwTX8e(V>FQou$7nY?RN9(e<5v$|E9*6K-c@oGGqW*4L^@WM#^`RynsM<1Ih==G=OS@Kp^%rnT9~3}1@d60-xTw%%UkP;DNRFQ>vea6yLj+L>G$QthJN91&WQxA4zIS`yyL$ViT}f6>IBW!~a<Rk!Y;rqUX3Z>7O}s2LAi*dm3ptzwhIJ`aAj;ej;iUoZAND8o;p0(Df=jz6Z#%D>0!n>+SVIun@&rvNn4%orA?r0BNum2XO6eRS?5qj^V3Zo7bF?!e@x?9<=#|Sc1)Um>O+n*odqKcNx1WsG3D9cp4x`I*<`{Zvi84}B>$F}ehyxw}n<03@gm=VT#h_94QX_wMK%EqYk<Y!jVZoxK7FBT{R9Mnya8~Ln{HQn!u*XhHVdQyP4nLk+U5<Hu8#z)cm0^58!rEbuuhGFs;pWXB7Hs!w`_%)UolM$Je4##k*iUN^IdC=dWfOiO6YZ547%-}<arE6sjRs&RIPg-b?o{$~0#C;2OAcHNWgL=rhmM}zHv9R)llZJ@hLk}IetKi<=9**&a97u^5R?RGWMX9Sg{V9d4Cd{(tA*#;t2~f(^BmYheait_dZd$XI|i8KF_?d+j;lwaADf9}jq+hq4CB6ihKJ)#F`pzRG9t$hktZ_^D$nfq>i}qrzCk;dkYnRTvO@?fjBlh&>jVSL`J)tnyIwmuLlQ{#VTn#eY+;9DTYD2hVGfp(!h!|eXn7_IKM5nMin9<bAf^Y+fm%0PHGmp=6R0(@a(a1qqB>J;VdM{1@>@N364_}ePUSjwdK4@xa!xCQH?7U3!6t~L1WnoyE|%QqrOgBskO#@Pe19!ftkAbM7?JG34lq}J&f$(LNm!Np1t68Q%{qSGK~FYoLG85*c$iZ2=#dgWZBPKwMmlb<k#IaJ%kHHS5)(>G_D#Ki0@8+vn2IM`dm>dA3-<~};{+*!ymFzMx6c7IrPTc8jaO2<!~4Msh(=cM8$q2tYLoUb`^NG*Q1tDl^wRVqlQ69vh&_OhdrB@kN{(;dT-}t;EP532>S${^QGqCtaNuelJ@c#$(gX5=JAU$@Dh^RBD;-|(HRNwr+j62(?<byOA8N8CRZX)V&2`}8R%>)b4!|iIm)WVL8jha8_PFl=Ins&J0yvq98Cg|lTGZ)-v-!N)RY3ROg&=Gtb)c8b1Rm^qpM|tJT93Otf(g#M*rH<xDs@mZ0TslE3seibT-<syqw@M=0tz?k++7nr>|6w8#Rt{b51W8Af9pd=j%xf*2NKkls@jvoxdA9qF#@oFtHOQ#tv^}Hd_y{EtoEZ#zOm@ZnCG2Z!v5A}*g*9XWxSmF6f{D-fsr^vhz)VL=Fe=Z#DUpPs~e4imxNqL-~j}8U%)Bqf)$|&JW2c63km`%$VJtn&)*$1PyV=GM$oY9bJj$$7=wGK9A!e{hSW9%FkhBjsNJNprwgMHu(x2m)Ln*M8R7alNE_6_K0bdpbXo^RtsUO}Mu(87J9R<5W8%KG2N$b<FECFYSJ9>YVCX?i#-HRddaLyx*cSk!LK=;R?y5#;X_LU{Q-vd^7Pyw6C;g<H>*ai<%@uZ-#qr((==zq_?#fFlS!_M4AM`$nN4oZe%+qwi-_tyE33T`q7o8?JXO#yf#P6$;=|qCxb6>nuEgJQwB15e4tB%M%gi14RA-$~&bFYLZkr_u%cK6HsN?<V%wI@VLL17}1@)*5_ptOI2m$+KC{CArFlCskddlVCGIm3{?#?_m|K&Ceh7jd}=M2}POc6{T%p&2~BglintSO)&mXyVIDnFR&K|I6MP)u<ST^nyl3No2!=QlMuL&)%Ok9^1tSBDt)Ba0Kh74Ro-`9~GdZ90cDA1=>}HTPE*`aYT1stW??2mI0_hQ9k~iY#nW$hC4idP|KfgucUWU<=p*q8jHT3d8T!7+p5ri%64d73J12trY<qdUs_<{6KO;$KdOYKAUVMIh}^0dPH;3dtQ2M-D%z^*TZT18NU5yaQ5E4~)t-WuOm@G1w48G#!$FwK{p==2$?;opBb*-?@??A<ZZ~-2g+PQDY{Ug3>`<&TfNOsv#?j#Jh7GLDg%`1vXl}h=f3mhIC9G~^_^5v6K^w4zPlr+BFLeXzdr)a{1VZY73C=OT&R20tM;eWIssbz+G3~7b_8h!+0VpGwQWI6qX{?M@yskc&P4o9*26p;ipy%7zM9aXf#=V*2jN7V&Q2n1-^{miF7y<VC*+yl@Z8`0$GbF01a7BfWjAYzR4f6yH*+m~$5fYQDHrKQ24jblfF+gLn+EV7YSLPe9YepP2Lg%p4vTOVvTs<U8PQ6JmPEen8nc1W_1x6Te6Q-QS1O^6%q7X*MedwFaj|xbBwnI%C0I{G0?hSbAZ9*+%{>>n~QPRCtOroB=?PGjIUK?2Z%S)(sA%!|crE4X1=2JZ|i$Wb15h(HpyJEm7`A-G4e-?r)^})1on2YKm{LXAXss@=%tw@iQ2w+CD$4MWQdi|7yaDN5#nUM->7p%<l1#05Y!h)eQRn%i6&W{XC?~7ItwR6mM1XI|`;QVRwe^53Who8zVAm|s9N&}4+1eBgeUd#lDwSxA*viU%4W<6_cP%=NKUqyV}^|a%OlHny$Dk34J3Zg3mYr%Rpk|W)KHaS)7==8e6OXh&?U<`FKep_WV3;NB9l3!W1-2fZY*m=ZVjt*2thdJeNjMVV^che?KB9BH2SQ}WCQnA5QQDU8EZOJWYa!|J(8H68^Uz4I+5Vy0DaAvm>eb!WR7D>=_BGfI;BwVndPgERg$bTcwoLLOGqm%<-BgAmn0R>%{4p-EY#o(a6+8GW3QY!2bwz~GCn65-nWiHiQzOT6+NZe2E;BSg8)B_Hm0<FQe6ME-yF=arUoQf*<r&%tqhmmP9AXD<!1@j0?$vZstV!%qiS2e_0&x6sy>Us-fnj@2fVRx^RqR-~l!(F;uCTG<@_ZR{ZWYMF|;|jMcO*W*ln;mck-!?E8K3o5H66a4=&AiiA17h7E$@@Z>B_&;n{we{N%}4jHZ&f_#PUA@q(+T<Kb7S6TdrCdDu_Do-zPS`CT88w#kZ~r(FqUs6{n?fE+6HpLpwuB2Sr;FRVB=jY0rraJB01jclnr9<hW)3KAP`cDBg2vy!%V;3*P!f|r@Y)fPht++hL0ysFE^MfCT;uAa0V#kkJYYg$C;u;&HZaxdKrzvA&+t{{v%uJ>{Ku&rVH^s2rk!s^hZ_&`S?c|@LJpT`Yf-m*7zJgm7$h=hTg(Hj~;_8mDG)1%&Z7n)FX7yWTl~B_aZq(Ld(tMp=H0uQPBuAW)(-d%y#x|P0)x1EzY7eJ~F`paR$-rAu`bGU2T%Xm7JisGvpOO6KQorl>&~EEuIe48CID}trxvizwnD>eg{zt1eOZRokW67$VBkZq{o*N<9KGr2W@T(Zo?0=kw&xPE+G0P78WeIdxBz1gTb?^i!rrMDR(o3*MfpmR<X|SZp^$xaXf>;x6ssgQi7!AQz*cmR)3{VFL6XJ7vK{i`MYYB-)lig)kFQC2pt6|il5JE+XXN!Jg&CQGb_G_*N3gP9f2>@aFwu|VZaa-)-^*g%9IyhDl-(^!v*X^OlzJ!1YsB^6%<`H=2eQ8VQBfvgPAj?Ke~lAy+ZB>C(N)WD2Yd+lD4}nW21_7yWP@JWaPp)!)X_2f9d-7^?s}c8fwy@9<_k-*Z_RW-yYnE(H8NT6Z7wdUQD<QS_G?Gr8Bb<52TSDyoT9xB+u1KM8u<7cSR(5Gjz-2@}+qYqin>5Is~#((%gd-a!?|Uayn`hB+T!O%yn`Tod|JF&3K>}lYm*K!evNVrw&@6fFEslkwYz$>6O5`Zr9^d<+Hs3GU)&gLUkZ-Hej}34wr>@LQJ(ALmN~uJuhX4#BysRFTv|wcudxsMDZu4mxk8%miA4#(IK!N^VH^{Yvm^<h?J-R=&KP?ghuvuA`YGtnydVB1t6!eYDjMMna$A$%rH{p{yn|fNM@N~Lc*Nvn-G%`#?>k07uWtZacz(bbYvj+sS8Xe2=f1BohwHKM7=aG81BF-aXw^N^|ZvmN`GAqpyccD$d&M^7&I$~*~B?4Wkirv2N3H?!WCjWKZqeu`l!@u!kswSK&zR)f47qb_iR!>pe_RRb&A*mB;Gziiwh15L{CLggZ%j$g>#K2sHLxLW!AwHHkZI|k^!K~xNGl>mc^bAt>@)sKp<I~I){l)3`OK)v1VibH!FSnzQpjBR*bCoxVHxZT%L|<lQ8N|f5vxhGG(*Uaxf+I;x$L=JzQcAmZ+<62#{&Qh?-e!^dOQA1`8ZUm~%?st;%v`n}w0yq%2S$9}QA1+BQaZBM=Hy$5Nn!V|wpjFCp|Qc|eJ?{@|CNjTNeL<!+&~kz0<4r*uIVdh{K+GG4h>`$|*}iie=G&4Y6@wCALXZ`xdX48VGS<{wnX4Ak@c-fHkUHm>8(WPOTF;9Hu-&J3{rR4<LeQtgc0QsKwon^4S8ZSCan2IFC~@zU;G-MhG3M4TsCjV;l;Sr4;<)cADxmzBa{&N5qwWJ?=k{tu)P+=YH`Bjs*ITZ+t9mAS5G0?<Tj96SA_fJeHU0|BC!J`FRx8Oq-k&gxzW-fLrP60lRG?JjgzfEP-51}gu!hxi9>E4(!C{@<3eChkX<>$1*^lQ=|-vXSm8%>)r@x5DJ*<hieg9T7hbpqkt$phNg+RI&ccPeag5E2tq8*RZ#$LK7%ij)jSb{Z>rLrNPcZbT|#&R&)~_KttNZ&MK0iHr%Zo7Q$<V;-C+P(<%_*Z4cKFPFT{XI!r@Kj>c(}VCC^fDz^dz2%n1gH+U#o2K|Iv#8*@5m77yB?KW)D$$LC{Z>rcaO_m<WjD}L@;iKhoNNgF4%9K!(CX{)}=XTU=@MHUGFgKh_{4_-gNvgJ%9@_u@inttNEfGZ*OwzqH3Vu1>QU9R-pootlL@(7*ima21qSDe=SV~Ul5V-Wc7Mc-?$_8f2qj&(7S{eUFeK)9zLPGv1V(T#kbvUo&DGTQY%?5PUWEMXU`p*}f9m$Pk8zH}R1%}$VQn8C{nK>x#S;S2KAP!eJoxg=ui#^aX^_Dm{MuQ~)diIDLD2Fz3T#yc5m^-PJRZNDxGo;giol0N@#R~YD*1(*Ln_rceJu)8xF)vxbdfvIdpKKXw_YNptcWA1u`^QcjsuFk=<3D>>J{?;>T;!LigyVWIFuH7k&KE;QKO~#{`Zv(M=E1ZP$6tlVaib1^5B;5HGAi5mGI5en{da@5EU|Qw7<bgnNxeiBMSEg6PM`3D>|Lp1Tar^RyLl4#_1UE7HG+2z-Vq72d`v22X*e0NN6F9}noKObYhQjZ+rUYjwG?Ft8#WKy*)fT>63$@Q5P{KPunpx0sugBe+S{|4=!T3dT*YGpiOdrII+}r(wh7*VkN-N4Rg(K6#mqR~DrM=wMr|E{(X9j|qrQwq#X1ex1KVSYZB2g7vkA0LBKB@LqSV2geZKJh?H9@)v7R9{Ks@B4YKA7G=(l@o*JMLwLUpCXB>}#W<=26P`ZF~(X|Yz1BJ}PWiy+pu0e)E%t4Y^uw6l<Sw>-!CA&$pDTV37+yS<6pLoU!Kr}7kE(;PDxIbGdfh7&Wl1k?&upvd2MVdAmA&@x>>mAZ7zdc7l~mEP1h7OA)aki~Loh-a14B)q9U_+4HT0Ivyn|6D3!%g0ZB?t>E4;L|Tn*X}e8F)*1Z2;2qoUf*VCMm4&Ku*C-`DC~VJcG80q<V;bL)4f|$gTc|6C-MLD(Vb;4_;3`1{z-6DEqdyO#}txBzBHlRD?%lRhrV434}YqAfq*@GfHRH60qIHg!axCqT>H3v84QoVx&rb5YybH?ro${6sZy7+t61TU3xoO@KTPO=vsy}2YTTqXv>-1Pwv!cenF>P9k)Y!A*J(rL(ar!u=?;XCZJ)g+^0`*CubkPRzg<n@s^JM|G}DJ6a!M(v3FZoV0Zo1`u8^a@CB_l*88+Nmi-qHtAbOxp<1>^^(u1pdMsE9uUH13AH-%GLHzbCtur#|v(aXPM%?Nu{ZorSkTT01*tYzZTn~&%YNYpe{QQE1X1WH+b|GR2vD0R2Y4%E<uH;DF_|AUY(6W7+0FBhNm3{A^*8$lkQDx;ioP4z$abB(H#Wr=e~$u>pSL7sh*%5L=GN9>Td1<X&HoX%e>_K08oh~6U?bqe86X8d%z{0n{05{D>zo%i9IGI=-3%ZY|dHrJ6RY=a0zqb_bD*mLe+KELVeW5v1uA`w}e35@ry0s6MRHN#A#3+F3LE48EI#GyG8xS1Wy>qpem(d{D4h%#h@SX$+keErJTSkg4oT+&B&(i>OcC&(G=9;2A(M$s>%ivvw&br`V{DBWm~b-)aMoeaOPo4MFfq3CyBd;HQXP)f#p(cm_nFvOIss54<zxyhWDxBi^5|NK6~+U9R1)llY4Fx9EO)?i8RSQ4^fa^T6S-vE9h%gZMleMH!cRLUk#wt^rhV)mfV0qM0p{1c|yV%FPh!)eNNS$JoZZnq?eh^u@jgk&awCK8r%FwpkWvJBz^jk(Ay``j>vc1n~TU3(=e7M>UQlKUGV9(&p`&<eT@xG*K4%7|+hevR17&@X-yL^Q3=>Cu&<P^;oBl755O8ThuC5y^-6*A($F(h4{d973wRJ-PHpQlrfeMDjRaRS|0o6x&Yf!pv<$kpK~Vi|Xi*C#Sg(mL=Q8!R`tStjHI>S=t1wRK*y+LN=k=unzMHhxqDn{(!q<Hi@x3&TeD_i4DsU&DADU$pLgBfs|odNSAFhOOXjD=byO!Rg?{4EO@F5QHu=?ern4lgpu>ET>vfBjI~q%CGwcpw#Fv2+`aF^@jEt8i;k<3bpJ)>z8%el$G4_fL7veUlaP?1j}dHS&hP?8etAQ7BwnBT3$~)ZAV8jdHPkG?;il;xIr4tAJRf&fy3z)=xrt<ciJppDEMiN*M_d553iDLraFv#GrA%WmSIpxdlp&-VSJT%F4=SG|d1$!GO|FX?vYBSoNngW%4Ms!ShTW4;dPS;*CL=H6C?!S*Cr+IMfJ{l;0-T8$Z$p-_#60QDC~Kug%;d~1qR#He6hMPfYO8RMbwR1LMu(sPL2i?dOl9VdQn{Od1WMYN2*lV2Iczvtdj;Pz#Qvv<lNo^zGY4fvxOpF0hHMkwKG0#GBq{2}r~JgsL9PA@I`8V9I;!xjjt!P#LJ=iCfq7unjET=vFH!FSjlTSXh|=@QZmMEH5C4EHAP+zdj{{&p^+Sp^Z={57=QpEeA&JOuK^rGh7d|Kr5-`A2&f;JhF(KiQ9!?_urm6KP%`Y{Q%O57r;xlc@-{ojie3ve+J>1#Cle8Kxilb)($9v1sZpg{t7!*jhnB!cp+NK|BC#bU&$BvWoChVz!XB(@geta0|N<(F*hx72aF*vj>CC}C;-JQoqonIUT^!^Eg16HVn;Eqh(KbrF~<Kctw$*2(4rY7fp4t_@OU4pSO<Rm8i$B#>BHg2rHExP5j9Qwe{Q-cp1QXj3tqFhjwS!OQ}eJLyx60%I}grrPpnHyT2ayL1`PHgL6_+MGL2hY+`-VlsdLCEC<$;#^ioV7OxpcK5cm`k_Y&eBGYaosMiYOvvt+F!^0r%jz%qsxB77H<Lh=Nt7s3p)jc$;8<(#z$O8Q#q(+=#GT!=iGzWzxH?@|2FC22Ld95YZ<<8`kt1O(yn%<l1c^O?mK;7uLo*RkXeG;>EnQ?d!@JVL}Z*p?G35PB;Ou8^Fa?1+Ixl~P}(p|ik#%glO_<Gf&;Qgs2Ki94|-RzOr>#3Wm6YaJBvrCE=#)*Q6wJ1l&cz#Jn6*@&Y4hwfcWEb#>5C+FLEMPPrRtG7lP=M>k>X>?JiL91eY>AVj?+Pt%;4yqt6lE6zo_nYe1?D<XhTk;QTkcujk^5vj)9sU?Z|UJP+tR6{uXE>_f-n7b@sQ2zLQw#23hss7S@WSO`O^30+5!d*|t>;V?hjiQ;z#rQ<Yru@v&D#Sp&V(@&CY7i&gB@?tyh#SuXkO?q_AdIv>YFDJBgZd&!EGH`_|k$~|$gTQUA;@Bg8Lex|Q%5Nv${ljKsvfv(w8~Z{yLL8Ob)19m1^*G=yo3WOMs@?)>W|(*RDWfyAKs9{Ys!dy#c-yOv^?~CC5O$a(Dv27YgU^;vp($H`d`Fd>W&Zoj6B?DKW@szfE~o!$_4rLVcEio5*l9EX7*jpbQ$1AJkEfhDcWF2g5Rk$lbeHx9?y4SlVox96ABjI8bc^tD%yx-T2~?Yn=XNY<CL&;Y$xR_C6lZ<F*ko2AtXT@0Wdinvihn2mnKd!os7M&5F`^~@@9F~2nDdc|$?%O#`ZY)#=Vg^i8zr}%EFy1*Wy3j%Ct7nQ{;DNPc#MxXa{fFBn}sw(C<q%=Yil}NR6Im9P0jnm2I2c*)_k#EDGPf%RzKM4+B{hRaw^c|+x4cqfQNml6wwn#s*JAEd#0i==)ziYMU5QuHQjXdfoEe5##JnDd~DD@r0Iewrl@+c+VXMJ{-$o?8dpf*^%2sZt)wVBDqsxz&qW5i-~K&j0CFSwU(s~E3AI-@Jkx+;IYC*LD}TDBdp1oAXJCs5<z8Ph#MJ~WXqhgIXm(YNEPX^_jbWh<1nIYla{pr)EI>+!X$5(@KcI4UA@D&wJ($q*>4m_4$3(_xW8`UZR}?`P*YMPe|45^4GP3j_@{=z1!mpF#q(pbn!rwZOhCUlK@F>K3)YqyQzX@plh*kd-k#qN|LBUSpGra#`MMf)>v!2$L5bOkkhC60-F#(kxfuGsT&20b~^1eIOTy6}0l8({DSU`)&jQPLD(CX*;GIJ&JlGw1eoAgu}%gGFjFw!NwP86&cJ=3Y9F$`F8a74S{o?~>6uy}Mc>r)3}03Iap1uln(!G_2sY>awCaTpaokOOCB%4fhh6T6|_ozoJLq~N%CS{V`yWQc)CP?_A0NQvFaCI5LN*UH6dA4snVhsH<b6gtikPLhql87=s<cL#i8Y=MQ~{gg{ZUzYT!RxzZFRKN(REp~#v&CJq>oUhOxR|UzMaWCzbW=`ts+IovC&GmXDQU7%9)?XzMoW&x-S=L;R+eUvj;F>8VhaHrmpZGs%sV3L;&p84TQDT~_6xTB*aHK*cU*g=Y)h7@h4YP}M_yH(Q>Vl^IfcQayEA*l18#o)u?!J~AlT)y95eMYbaCH5~U0C#w<)B=V0A_#kRsb9Wjor}`6g(GlFiuxbc`Senw9w^X;3066OAbwRA;Ge~8gQoQsY398?gi;!VY6o4o(P634UHRbZd=7IcJN1YlS2<@oN5<C@55bVBRFrLM3Hh6mt6e>XZZ=B=-EU7xC(P1V{gZhMh)mOVLv<h^V1X=apW#hQYTNfn=+I>H{WZ90y>Dii;6wGlK_G5tQPEi^l*F1lLHgU3Jo}s*!Q21jb~)m^c7@J$q~m7CKmTpTn8QzSG#ty=6`+evI&Sa5NmNb^@Indpg;)d(|eepT6L}f!Y)LZ%P%cN>VsfTw0mGB4I@n_uKwA?;Ojf6CH_0?(hE<~33BO2$@B_)1HvSXhe*YvFaje@FR~NLjSs8rQ=y@cDGs--V^Iok9M%{F8;-s2TWL{{*3H9r2vG$c#5eI*fDeQ|OVSS_%WE?~nPL8`3)*0SjYZ+1-XM7UgIy4cH+)SD627liHpR6FKF<HSpv><Zyl{=_Q~V|ZUf$+26j+f{0-}wQq+xV>)68<W&Lu}ZiQM@;5uBUcc7!`AAu0@LxzFJEPKYs>8X?c<mRTUaMM_`fpfD|B8VAaahB}();KIA{ECMh;ZfR%(#zS2|f|N1o4}t`h2<D8wx5$48(B+=g!okPn@uarqFG<m+C<OLQcCu|%>Y}++I^2B-92VL4@g=qU;&b?Rns2V;S8{{PHK$hM1ublod$32{I`#an8LoIV2x+JjrJ_!jZMJJksozkUvDmO*|K8&G$WCm2L7|f=OSG0U|4T3$1jUP6+xvotr|u?j0B@{+%yeWk4W{|>pu{3eD7j}F_KXo@uv<%>XGT~w2w74slK`!~o7PU1Jx<9wgUt$JN-Ws53HvzO8EV$Mc^+?f-B}M7Cki82p;E6DSbW}S8{_ExGO8`ib98gnnl0aV=(>b!&WLc?^5f2;MV!o0o}DmMJSTo6iqTi&fzKJJw&vQ<(^@ev!CDz23TW8^^)4!B%$py55o=teLprIU<7-y<H5E4MeZ84Oz_YS&@VuZTkRS_>{Srz78`UXroAlwh)%${sk=pRe9D5s<p&t77>Mf_1T?hci(+`Lbq}5vu04}Hctsir`Z#S<x<)Z|=Ai`X-&j(AbDlqk6fIJ;oyCS?5?bP&1tYNS;q?{?iYey`iEM;I33?LRgSokBp2!NXh*25E%{Fsr_Rpbmox&qb=g1pR(MS^_|P%%eK-V-bjT7erSrB^Ki?5a0ImNB2ak5}W3CASGs=+^qJ^vIzjskTV0oHuGJ2=5ob=l!(#c_gH%Dx3c3Pz3yK+Z1oWj9P*?(9Qpexj&+#zCn1}azA7U^8AIzkTyUG=H>A%+0ucZ$2d))joK)o_=WbPbRJVe)5Qkz7<-kPoeid8ElYBQ%e&*7P7&l<`+f9`Ev$v1yTu=)j7BLpY)kMdwTacqcUiZscIOE41qAXabU)sM+fIp-A1iSj=AZlw8;4O}CwYIR(sg?%EXVu3^i1~3Ml`mD-Z#uSAZE^)u+RbrC6gqd*cwhSVT|lg;3exI^WcvV{Q*953KmK}TZqw9g0DD73_4eTy0!5oNOp7S0$;v|;xQ`$&1gYG^va2Zc?-g2S#4@LZl|XW_?Jt$60#GaKcDpb1UF?07@`139$1K9sZ+do6oUj?!92>Wu1lSFZ+mIa-VMuiYy&B_y(`A$mPI0=Z@U#tRsu){52xT-OsoT(oQ27DSr%(ZDzsqUaJ!~(el$HRPMVCg9>;9h7#gqiYSJSMv#q7azL~*j!QYSy^GGssIACm`viwD$+v&fZHP~^)0WZH0fgy4ZGqAdO(w)|IFX6hCqrIemsFtu*8A5MH!!NL}w`$oZ;1&)Aivy>Let;td71QLR>MOUpF{}XifqKfi>kiZf6<4a0tS!u7IdweeorU9n)lnAk$?I{_W36T4^anFzV|i{ju}47cRk{U!3pfe!2B)+OjbbYW&5frb7NjXrxf8P?$E0}^Yz2csD7kyWK=6$v1SCF7Ngnc$H)MF^Y0(pFr_?Eiqe}BI!T5p0>cJJ*-n!KAau_F9eV5_Xze+!h=jxCTx@h|iO|V^G%3yC@4LAEW=>>_9N4?K*6OBKECpWotZp9_O{ByFZ_{hTX>gp)0X&*60q3_3s$ZIxaJ&C>lrjH>xVIF!0vVxQCQRN{x$x_-U;)=8uIQ<uxHX;|Avg2r+n~OJr#+2wxR}H4{v5h9us{q!CcA&a*I-8+e!yBS@KnlQc;_D2MEnBXhBtqKB9TT9o=cN{?)@ZTor8`*JNM66z=;*409MS=v99H)2B)$!Wu(JuWd5YOO$6t)u>l`W*Rk0S;v@K)KHF(*li4xGgB$w?~LFQ0k6EGWvYz-%q7Z&L^ME2lfG|JlJOc%z_d5N3bKe|Ky(HvtZ9zCA^Rx4MXPpfnv02hk=W@e9nV;TlR8p!u{6Pf^Wo*g*1LP!u&TIA1zXA*nJp25=#VmbAT9KAOBFNiV#sZW?DQEQ$#!%bnSgK&&WdC?TJ5)e*p&)q<H+zGt~K|^|>jaBPz&l@tQgxz5W<xp#b3R+bSyiC#pg#)8y&nbbwAIP+7HsV!x1#U`~*hCzAV;+QP9PxB>J>Go*%6*EggsEiVwU0cS`0!6ZqoVqedl3N>g%GIjZY172hUi{W?!bFY+4jzw0pMVCX>ek*^p-o!AKi0ru!xj1^iwWS_ha>9n2$Mdr&(CoRwBZapXm=WaF>@)(Q=RCYaIC&e?pl4DsCFB_t}_9%pD1~M)t%?%zu0qMdz$H3ERVir=kZ!+zsLKpttMc%qXGQK_W(j@CoIK)k!(Mr}GI-fj4VUL(j|Y*n!?@)Nc_5xFAGd+}&+CnB#O{4rO-`l>O*wTl6f`&z-WkERatbmgojBmLR&>BGLH+etH^%u*5%|5_^&mT}|Ar0)!w8RWvxg+iJ{O|I3!RyEjq+N63@>zOOPk?l5+xCjVikRR%e_VY1P_a%p?I`vn447d&qg#%gdfsNfhM4_c6k4bl!<UwH8ID{asPsER9|B0~OWjrhE1Blcs<#VMFzHupjBrhNIfaPouN%CBck<=$Pez>Y;T%8W*CO~(J-wjBFcG;+KmS_2c_xSY^9ns)UBIviwdfQ#;r;M~*_G4{!<ZH)3VmAk^xQzflx7mo;C17*R$G05ziL&TAmYB!FoBh*@>O~Xx&lf)X|;2H=v;KA~s$(4fwV+i0`-fcE9u8|9OC-`32r$f{@!wdTmfOxSdxLD2TxpOU+zl82N@eus;?r|GqrZV-Gy8fl!=;H&tHi)gbE{tnufDx*SZoH;5S$4&JlWdP0x}3469;h;RYLMz#fzerY8E`-@h?%z}uD~sJFHG1c5QAceCMp~i6CDh;D(x}jdknv=)nY!zF^x?3Fx?HZ3`rxKg-dP73<)3Ma5Ff`3#V-^<U*3fdvZ&?Eo-LUsips3Ks*7lcqo)TE&YbKK1|tdSW}I-Zg(&OLmhijQR^#Qkh*{1dJ%TcrSjM8{}_2t%BNhd%r292%ssT5BFhjU7^bxBko*F2MD|+?6N+=ov0H63nlLCb;&bLU!P`Q-2FJiN)I4<?1dkB2tc*i5Tl;=Tj*~=RqB0Ou+78pdn^54iKzxl|+-3$GNjU}3&Aer-Na7)<5791sL;FFot=5@mk8>K)A^RXq3oVS4dNUVznDEcj3+0+<LM{~j1I$|LFe)2VqaYQDv<)Q#l%YqU7zzRh!+Pj+_L=e0RnP~86tcGYKxl1k{1ZBS()MLtM)W0b3)m=AfN<4(`i?by+OfzSD?Z{CWJ-`>@A=Sn7Iws`dObXgy1g>S+P0ElRk*j8TohvtRg-xlE%x&!&1%dsB<pkF;&)lAIlGs|4V7ku{)Uu$aqejC6{?F7!X5h1YPf>)M-x&H!*f6UJg|x!p+`luf_qCS?qxc*brp99TX)ZzdD;k9SRm>V`kh&2^oP^$t0F6Q`0UR_Q$!tJ1kf6<fX-536g&*x0jzN{JlDiH;o;#L(4K)`pgpZ;KU&EAO<$=3t8N=xPw4K84-XQ2Jsx^GC_`^;a2)830?q{Lfdm1;L16-%3VIA?5G5kwsNs1h0LG#k+E|fjn`7ma5kBstOBeKrfF_ZNNU0LcYW)SSRb3(Kfp|C;k>{ABzvD$%{tt(HPXz#@_yk$boO`*$2zTsWM@4l$C_fNu#H(P*(7Om!VP|&)vac_9CJFDA(*w8)AY6gi7E6&)p|L;AoD}OM7GZ<9n`~jc<_mVkaJqh7VR+Cb%Yt}?5U0{2na*^AUI$r&nahsggor!Y`ld~eh+AIZ-<ub8&H)|jg`#$xY1Rv&-ypO${#+CIfQtZIY}<~J8WtmVd<{MmHaLX!UBK;ZrzopNQ>Mv{w&eMU4-*pzUTZ{m-{*$|{oe}}fRjumkJ?M90mNYQ=rU`_hZ*?kutg2eRh`(56Mi2SeN1meihz6)CTIxX!b)-yChJRn{gYie!WMtha_9$6C?>K>Cod*@A)*T&cOton9v|w_CbkE=R~b{r-O+%D!vd^0brCQo^tjjs-+8yQ55VttDjzU#F}YxC)9Cwl)QE54r$Gm&57u7n=)2AzO>`#s7Br5pFb4G)#=r?}!!WoREu@@Mx~|-qZDftM-Xq2o>eGsh)Ss`pr|}mvY?85zp0mNP&lpG|`8MZ?TaS}%RS$!G@wb!T7!d1fJp4vQ@V!)3G6X)M`*xWb-0vw&t~>GmI8eCu%qN2Scq**s-g4sbdaIGmS!!#s4dZGBMTc7<{#wPO$8>KVR7N1q-TbQsxquwP__Ho@ays&z{B{<ord?GajA2?K>k{8w>|yHd=A+o@2v9!->xf@7-m>#Xxj7atU{mF)vFmH;1%O`!&R=~{+=Cf+N-pZBkhCopwjFrQ>Za7kwz!kcvzB-y)SpOuGertRAarf`6g=%%&p>^43VNNZdwQ+i`MNFO`4EI+lsKv1cR*ZGFlO;;BE3B=tQtY#wSL%kw(6<s7=3AoLQUnqu|df?s4EB~<blcmer#?<8nhSYyywNJ$i{yR2?Zww;J7=<RV@PkD~myaOg{iVG4*ipUrv+ydqAOB-%5k#wd3%)ye4iO9e1r2WLfYDB2dXfZ|f#pQ3O?WH!>)kJuLT$UREutT~qrl6j7FI`sg?v)W{!lO&J+i1`0_SM553$Dzg4NI*IY&Zu)i1ErXuNBhd-+<4FBrawMrndj4tBCKZ}DHv*YmP+p?wqL!V9sMJj=94F@5wbPyiUJh-=%2M3k<-y)GoJ6ne>+A_u{TKixJWFoU_P({j2<5;nC2gDPhp)l*aGwqiZx=?4!n5ifLrvs_Nb+P0?U4u*U<65|5Y`PdC5Xg5EV4ob$9@2Csv;1o);}%T9qH2X!RX|j>))8BFcwv>V7_r&NLYh+N<%u3(reEr0}o|V*!W(;oA7(+S$BNbhMc^EEwegRgJ!I_vM&Cxvz!ai>F$*>M>gdPHZyCx!$GR)fC!YgNt~{u1Er;7|I{Av2t^vvs|3?K(V3NS%Mee5gcckRgX(QxqX%G$@swPOHeg(ep5Ih|)^7mJSGCb|HC@TTF;*nyES8{6$UnP<Vd)F|ZBpA2=>UAELe!KeqZSNJjP0h9s4|{0UuMPyQjMjF;Wd)6<X@7OVlzBGZQR1+P(&?z@)XA$Q5VJ-?#|akvYn_!P~(+jD=+G8I1Aq-PHSt8^LFCjw}n~n<gQfIkpdF#onBu6;RBdWMT;;gkdU?VLiDUPaZDqo4|SUqQ6J3QI+j$-G3$O3q_(s4I-kOmNRZKH%cGU#7tt+Tsle{2tG3bj6P$(61@@vo2-1mwVf?(=B~g<9n>!ikm0d~YnlE$DtwkJn7O7E86CJT+U~OTHb1>g+eW1&z9A(|O*>%(cmgf?Ix~xy~apZB80x5JvpffjF6U+8+1#eEoi2mMD%Xk1&5L#Hw<ALHwl8QI_cD|55nK(th;G}TEh+zpu0s}s_k|LRSX#~<3`olIjS|fb3kb|j`h4lC=B;0;k&4VE+FOo!=a&JQr#bJV?XtAY0y}D6|B#h6MWs&8i09Aad{}4-SieqA62IVOZTTNooG8UR0XoSiJ<9>xABuux3i9zGlR6zz5=!7tUjp`jlbd*4^b;OSl0eWja!Ezix$g0(%2&(;=`F;Z%5NYW>1NzW-de82qG`*rI@|O<r)NCH>X_&EN0AMu3Rm9iexS5H){L+LhuC2>(yjv~G%nfc`YA+g_aU5jk|8Q}vvK>v{Nh;>m&`5=X0kfR7DRxQEJhy6D^GeVEz^QxYpd3XJJ@9bp&4ERzZmcD#+VyP0bZP!DEV*T?HtLO`02jj4l#txl;mA%3B`)Qo>*qJi<>-n1rESGaNQ85miF9X;%QIp(K1CezhV3HKN8aa<-ATI_F|baL<0DbPsC?43MB%np<>>@)VPUSo337B)3l^1?7&S!CP1IFZD{6HB1t(NcR1L&j(9WqUVH}ZfchuQ~?<MZ2i_+nqj_Cm7rwSQ@cgPdKDX}xY9m*q2eT%l&_Bm;xZjq%GuWq#!#wpsDwTHEsBl;4Ep`2-$lObOW(!k&Xo54C&0H;d<lj!;171o)3_WbZRzM1{hN@gLdW}CQ}cI1#?T`jvPn<FM?HIsD!RZbz_C<YD@EuNJ#Y0nb1&v((NRaIN}osFpSwGBzu+nUgmMR|HcLhIQ+dW!7}g`Y9u?J!iZjG;h|3<YBu3P7RMw-1LdqkQqAe`!oQt<R339Mku5(0oA1^!nR{M<GWiWoiNZM^dz!k9xJ4*r?hb5iC>7^|?EDvWXIq$`%l~JnyJ9Bh*8CZ%aXlx2flfh2_l$=Tqj;6JJ*=Ujj6I_A?1ja}H++g0?2adQ*U08s>!Ipt@RR)UmT+ut+(=)wo)rFb86gj*4+XALB&p*qLmXa@thD7sG*g4J(PcQbs?ow99QGWGUVy;%Hb6e#av!+FD_9V$gl&Gk5d>)(HF-kvp&xQR=+X!WG;O;f7+gzrk+F!H+f~D7%CRGv=-KNL3;fC{j&xFQI{9PDU(qN||TJx24Bugq$Pef+IP~9Hovgc*csz%###ckCw>2KvMP@wJCK9*i1$klJKy+N|j7B@~}wV;a_=~NBhMTN&o{Bcrv+bDZty(7%IL-h8T>qgUm{)^#tfO3@m_s4M~NZ8#yANjBP7AgUnf9_^Y}*4s9s@s;>CiAH`z7oG@E&(J1E8Q_4m2Hp@OP39zu^4DzavrtwB;x(UxN6QYhucrW~do>(|(P{Dpfllg7+bnIpcW18V6sWJwPf~JGbWxqCiCdddbYrSG0eTwUJ+|*k%K3-K)c*P?(N?K>g$rE>$O?y{_Hjd#WeH3=a6bj$5AGvbpnrZbO)$%?1>lJXFf<6){kkqUg(XV0W9F42?wHneue0VplitG~S&`?Onu!c~U0hX^4@Cqt&^D~@35DyQtTo|IjL*Gt;Tk?r;M;{apN<|(OS{`uXbh_8|vX1_yA_vf&{SW8Zi4f+c($fYxvrMW&+?OpJ1(^`teJ0^o5EMzUW45JACQ18Kwk64J9SeW3Q1d@^U|kCJ|HTA&SNPjE9LljUvZ|-6onE>0TX94?M}+-GX%MWMit~32Z|{AVQ*H5Tp-33EZ!}`yT?E`TWqv6iU_K}$dNQ@v)H@X2kfJ5*jC{$IJPFzO#-&R6c|?hzrX;rU0K--kH&1EgKcaaOJV}$>iB>I7jC$D47wf_r8gAXJKhbn9If?K6aEL%Xmh@%K9`bU0?G|5v*_xz34T@&QZJB9cEVOx)I9XQA&6a`9+5)oFDF6e+X5j=5WWcHOHLN`9HaeT8(d@83TmMo3qauyj0WMNswomlp%FP&=6k(#RA*2q?X8XV1_5&N5NsMLNB%l%JgGF|o{%xbf6><M-LT-hzp#jSC#~F}oW8kX*ht1s&fGMcpVmy0?nKeeZo${3&t-PU?DEdUg+V}3uU{@fTu&wuD{?kErDyI&}_D+k+y6oFP#$@;nf!KVaYFPWCgoKy~awyAVj3co`to(-M7$1ueDIZa?t+3{gWFHf!ubCAiR;9CW%T_5;XSGXIGgZ_(o7+r>Zf3wRFYZWD#3zv;5p~h9Z+(b;mF8DjyN;5K2U0foKrEsY9ivDI+^WdtsZw@j6lZ#2E;92(3mtQ#fk)9PD8%+hewnex5tr2<7EFF&8EPc`K$e3Vo&J~o&Gq?ru+RYn?~q0S2S6Hq27aB&k;k6psJivAPSdSJ4jumya~(vN=+HmM#;<722aaa3^rb=#z{B+S=c1V;?Db|xp2^A|?AE}P`*`B3R4%8j+{N}pCP1S?;_6GA6X80manllCV!fxPQ!y>v`+fE2K5OXyd2ZprlG&CnF9#=jJUNVzfw=qy8DSt+nW2}!*qek0W))cts^w|#?b>7ev!p#Z=Z~$ATOWYx=W=ydJk@#T%dU#BLOm0u>l^Z4T8x!P)(h1bkg?`zsOkQ=;)Vtj(@(Uvhh?7ayWxWB;ow4rx%G?Eic(9`7wszuxRWqDVVH=0$FkzM=b<LnbeUbKS3unr$3~~q4JbnDIn=kuhZXk|k+msutgEHiQJiI?!vF;vJ&zk;49Gb4*lo0vTZ3c87#zFMG7KmI!rKKuT8UnO2Ictp$<h&XrI$!E{XTxU_QmzaKWJKo>OE-GouzX*kqrmF2!z)X#ccn0tGG;)7#H@uq-gWynumqQ)a69yNp}88ZCb{i3E}j3`pY5crFmc)rj(*-=lFaw4m#*=xKfc}H!a}5GeF=V=N8Nbaoy9&Y&(5yz2+5-aR-XcSh4-eT2|0M;=*z@qlm`A$qxPZ(r=Ji%ZMU<lCQX^Jb(p3QJs)OTNR6nTmW}T0<tn%l_sJXYD$gXA~0+6flhFY(ch-pdI<m!%yXp*l6v7ZD)<N8t_eF4VWmT5$lCwZI+h1mB0bp@_-yzbI#-yEDwlM1XXKO`@|s0gjkJm|7h&u<LK)J0aK-TdPEY$C9=65R@qc=K164T+)}P(WDihQ&ub9oS1;FJukU{%XRcVU%eFdH4L&zURFL&*o)p40a!+&HP6b<BjEAZ$(Q*=Y4w1O-zAez;0cPI7;E`3Zgp3pXr+@E!!P?1#X5FH(A-NnG+kx}wO6RbFC8BX!HeX{W0{`2tTa1%H|2R%n`gEWp8h+!GaUFI)n$N`brJU{FY;2D%yo1K#cnUsm;ncAKVX+t-N^}~5l`w$ehRU1vhAyv03ss!OK8bJ#k$CUxCs`vB%$+rUCe6uV(W(FMX7DP<WY15l85hQyxdiDJ<T)KAWmRiK;W1Am~5)+eYJiCj4o|G}BOH*+vh595K0ugOuk&XF>hu>uxQ>u@%hXRx9JhQkV7!&&sS-^)YmLJ4zv#zJ76j_LB;`Z_v!lDIzBXL-luLy9CEL8}7G&^^58Hfr^+!qOtRqlgxoH>O-3;P^X^8^wgfrG>{VrrnsqsFnI_R>Cqa%Ximoh$%BJU!g1J^gYCJa(%F>g43USB-gsWVsPME4bZ@ECnPSx&_G(+SzplBT2FC-#y;Qr~{*!yHAZ7VA<t($$l((drGL_aASzagE(DW#BCHt@>X!VWoqk;iSz)tD}*CcvtuZ$3gH~XKIH5=&nsQXP&PzEu2;ig<{A<y9HE3jz2i`TQ`?l@h@|u}CF~tWFHjlcP_RVk1A()qSxWbb&D~l%ZVa1K2~v)LhCIQ5@!DZwbW7DAD<kN0*%Rt;FmxY~{jqbPeW53NWS)V9eu&_PVnpVG6&`}Ly0Tt9YkDVwoHV->$r{*BPC>Ce7YqlYA9TX!Twd47+W*?7Tzzz(jq`CiXvPKk&_MlUwvuE6eWq5Hp(!R3Y$cr!aWauF1vXlTzYRp#PAY-rSuzdBmU;6FuVYs}141x4K)|#-QrZ-PPy5OC74YfBG~tlpfYoOfNL(#8UsG+)YvGcThBMXTB1zBa=IZ73ma)<Vq~^&HP!h;w#AAI3HWYlIAxlu+98~5=13=RxN-qW^n|Tdc81n?NPbplrC?o)!5+g#m_c*ust<!XOVKZGP3qLNeK$GmVLzjv*TJ3`R4eqJ@lAo1_n|-ra{hHW2>-MQlRNDZV#rSBcwILBC!gRJYAJ+aVjYDjy1De1*(g?AiJ$lP^r82c`c9;cLbEbvemxzO`hh8vq1wOL7rXHGQSVDF@|3aq=8o3;&e9WJ>1Ri!^Kq2!O%SG1^;xvngk8&c{5wWBRv~3J(=6tao-v>?7aKlt#`@+*1hm?Hq1K%DHALJv$5R3Z1A?)I|sx}2{d-Gw!d<%}~0sDEkQW;6xmy4<_W+J>))ke$+7Kg95k!Qcrc`g?zBedTNxesyYM_AM@UgnUrV`r06gfbTpQrF9Q0tAtgK;lhIrnopmIX%ia(Klrrn(+wLcW-*^zY{zhaE2jgWg_zcP==R{sT85&XU?1^YvxsMnfB!}T)0izk7W81y}-B$xdT`@A?yyWE0wXGoZCC~$x*F=p_<0g)e67`F^&L+dJ+PF`86c01NWWJMtM_6VP;!e1_IPl8m9&qCANwkM2u~5<pp~%MS{BUKC=P4uG^Y?)K5gW+WJZ=>TGq^Qm33FW0sPeOj3^KpHA2fhsfkTT`F5%&ry<e`>MS}m6q6s+XJJypoMkifmTnXIXs$?#O7D(0R=8usy7ErG>5oNe^d-WA_;RdF}L6Vfp={^&OgC3>kxHb73hwITEdWJb&|1mh@1~^#n^Q+g>4jFiKHCz-b$Fkg<?@*2FcTu#$B*Tnb=i`i4B~_Q3?W9k(Y=_wPBS$wEBpMtwAB<sYJZ2I?aQsC#fCeqdQ{ML*Rdj3Iu0eS?q_2Q|j#S!}3BshREm%G~a7$|DBE$()=d~9;1AT8o@+{Jg%)9TZTA|1(<h6y|dUNEOg+Bf!E94VV*(P_7e9<`LL+(K_Y<j40lGQ0i<KcUw#aZaPbh^;i|n$fDo-JqbOh<*C(c$=`+gv1^6QYfwW~-^J3`Q;5z(HG%S0Ubcfn}zJYRu_4c1Dr|%u~C$^cb1NIB{51!E8)`Pm=7z=n950nGRzDbsNDrCSNIqF{mYJM8U#Zi%I8CvGI2YkqP`}$%S4lPjDmU-H_!J)O*!*1H^L*%)KUp-4aCz0h$Zg-AGgeB9$U(lvHB*VhUK4O_e%I%>U((O4;2`V8<aNL=B9xB&m#GI>|aG<^Q-c4VZpmP?XDbw53CRbHQI<y}nYp;2`HF$vQb$68#3mn4TXt5!dp>cwfr+U-0Mi-y^4{`idLlIn>zma#vz-q{|+X&UkXL0yp9AP4;=o7kFTxH@m>dtNTC4yG@l^2~K{h=Yh3xZ(35WMvw3tGS!zeVQxGo@^Fzy=R1kxD!A(7mF9Jw#`#iP6^_-Jw8f5b5oYrX660Z;?X0KPl67J8%H{3`zYYYn7?|FW!{M8v7#3l-<+;Ao((|MEg5^$l<MlW1vQMLu~COC;5{t9sSHZiy|3sZQ|*|d)}ZGKfPCgfL~)o(UO}_4o?`GbG0<i|3Vp1nOTr`**)0)CKV`=^<ANc6wL(kEj%`?%!)nGku2KDV(bp9d@(4d8p01W(wB=f`5brsjWx8Z&H+pIh_0>P7}-%mG;l+-K;uRBfWu3Q#$=PQKAuX%QJ>?HGKOGtq12aRWBYInwI>(oxEi#-V~Y7=CzTc=bFG*6R-s)zVjg6d?Td0$ZdX^LEs{NIT<iU1d!5Jv>Kljc|1-Mi&_xj|GMAF`)~ZcZGGwA(Do~rmd+&AO)2jGMipr*HHz^b#B&Gej;I<^(1*E2{0mB9&6tn;nLXj;NI}b}mHo3xv_i_b5Cg8myo~j1F^^<s|Fu)79b$hvC0#63CoKrPWxK#}tenoP8mK94pEM0ApWi+1|V$jdalNz?A^b18v;<ZChhn69k2dzZ1>snP$NzB#dk19bR$vx+D&`;6WW-Gh(gVz4AT=hp|f$(W9fe`!AZ(HlEck9!1h6E}%Aj>~v%Z=Vi(2#S(BlZ!mJ?l<~kdlBRAU)Xwt&Jfc!>YpFZk0a!dpf3bVUDIYQ6j_(|Ir3YWX}(FHpoA8f0vdD(0+|%YQY*?*E%G7An)e6F0vw!$$l+<)j+_?INsEQLc=K_kca7kbv%uLG(kV~v8bgJh$AE5CrVdpLe_Ngf5T#iD!87WZ-jFtuBE=Jf^*~u%=Xf3W>b>cEOmK??luGc!>gk>6m8~gxU({!Rcu49&%w0cJciKLn-~OMI0gl-WfTut!8dia<AlP;bKM|N#3ij5(EOIGN;fK}(7D=HW*jVqPBB6ulfUmT13g*3K2H=4Ev4G|+I%thPcj(dC7xB9&wuS3z!q5_cut8Bwp?r@<a{5(GZfC=!o#=1XjGW)CYOBaaLNS4o__|>L@Xuzm}P6@5N(6H1(b?~taXMAJgfBn%&~I0g{NX_8tPkG!<Wn(W>85cjS-A)<h9BGlm$Wkc{*H6S60$pB(bPfr;vk?6s~5SVZRJGB~K8dNMUl&f;P)WVQV_xk?BP4hNLEhWXIT<!@Xl`3;z+-5_7b|D&YEep@}IYwJvWz;O@$Yz_O{eJa9W?$pKLsp~if&AuZC?8Rs*In8<tjz_O$EnBLR&@vv<Hsz}T)_QHin1_T>!C_g|QqG9RBdu%3uD5#2MHsLLkM??X2*l*n0;-s+`E&cM-vOdvq29Qe@e4p#h?rqCLM@O@>$A3x;kgtZ-3A1`QHepqt!#JNigjSIC)DF@M`ptVYK8fOZH5rOS*<n@42L0aXAN#QDP|2~X<LhOK_x5>IcU5u+yrllyK5NULKJ(Z-otM(p#o#|1X=!X@j5io?)^o>6z1JRe&{<8vp11FQ7kEVv5q@^XMdqGIhseZYAP;epx#R2<F^sYIWylkoM~4Qa)zXKW#S1ig2{Zkt4`pBxsKe_kEU_B_B+YsfS~h>&LxeH#vd@tI|8?9=SzUR)Oo`NcZb>iH&=r22u5u?xMMM^L17`n`^s$l^1#}NR8B8a8y`~3F`pQn*y5DhDQ{SwY2-u;np3iP&Qr6iwXU(GLJhFU0FK@{b(C0B*72tb5JC|&rXKfxyvm<UHG3<2&8d~W+Pw-BrrUT5tH}G89jL)%NgDnINS~qa&p?ko^>WxeSNX%M~o<*XuiMh6Ab3@8{cq5FC#<AfINY|?nT1qKXN+~6gJMC>m@b-qq;XRYnlmq<(xdZ(hw@uviF-EBdT<TF%HGrty-rbD&2&OEG{vfxP%<QjGRqs!4e1WZTu*R>|Q+4s+R=pRWj3%ZFvpgoL+C+G)N7I1Fm>7?rrU%pD8Clr;@ZrO>rfNo#L8rP+3uBufriI8+NKDvSO(xg;P(i^&17^(Ws11tS6irmdq8>)RAJz>vS!kts+sKe`PN>-SZL^@Yll9b8X}q;Go-tKTig7r`5t)%;b$PgAl*!cSr=!DXa#+}q-q1W0?^^S4I5svqo@Jpk<}o%kq1s!OnIsmCgEUE+B?E&7*2=-b5pAfIzHw}xWrQF9#(mzH%huS`MY!MN>g$&rJ!@W4-75cpk@R9a2VpwGJU?GHs#`Y6A8YZLm(Q$x!n6jFQDPD?P38s~QVpJ1RHlxfNpvgCghG!SMs9Too9qam8(jIE?B<er`|ZmX;lK8}@wR*4WOVJz@1gU^vutf;ZkSGzm<EJyimHa3<SvPu9j}wo`$6ZTyMJf-phI1E7-igztnwvv&K@uDzI4!CYJ{)hd%Ke2LIxrD?DC&C>XUHabN}u^c5V32x$}k+7Ze%}j)uYFawDLT6^(XpJ#14-X&07FYm!FBXRVJ9&ITSWOY^p@<QJFOp?pqia7_aVo|Fw5TG5LcVWO<VlR>jFfyfZS5P^e3^}^ENhzb=h3Ym$<0g6I%&XSHfH5&^PPD(619V!+l^TIBk>4PH@>1I}&h@B7_Q#})V$5r&nIY_yWdP!hz31A`Hv=syd2n`k|gYC-jxK{i)o5%LA-5X=8#e2C}b?)AzL%NR8WZ$`a{x<vGSwr2C<o6-}wmklSw`|<DCubwHFE+JUEWU{-VCaAGJ$LL}Ketj_-57$`N9eNo=l-|$$jjb%L;J4{V|;L5`dhf%{1NIl%XQx<Adx7cKFg@z&%I@T{McFg`}m&R?ziqm$ZN8a+o^YSQMaADcJMv;GP3)7=k<LX=68nvx{~>yNA~FMZFCMYWC!~}iL$vMWZw7R-upTE@ZUb?;Iq5S`21;<QGWMZ*WTLe&p~#_3gbg(_W0nkbGgt-b{Bg)WPDw@a$9WK@wYwZcI)d9!l(;jyA}0^5q59Cha4}^%H-(%9`|;5gDVnY4ZRIAgt+-d@9owvIkweM^yx84B#8;x{46^<w`?iF2mg6DyN(Md$|f_XPAg^7%REs5O&ZG5Ev>FI*~KJL4hTd>NoeJwlI&hvk1OUu-MhQQT!hl(qNQoD4?IXn7Lo@v5E<a|6C@8L5%6YI832K$0TW2cXfOol_9Fy;{2JTLx#2`4)W$V2iIheEFB$?7SOU-vAu;A6#Vq!$>0+s+L4e@gYO1IM49t{E)q=!0d^Te(l8nuRVi#>h^N5%R)-j?gWtfJ7tH4m<Vj=@c0WJt8m-7qOV4(^bSjfP_<)Ri186?czYHB7F&PU=>mQ$6|iAYJQP&z1`i9zv@GF2WR9+woIBqo1m|J&`LT*n?;+HYs)m@#eH3fTf=iAl-&b)T&%1L<7$1#+1kdoJZ;490zyyNT-HAVYppu9KEy@ZkmQI?{+~^cuchkoYbUQ<*{L1UZ@WWRr<nv~NSJX`_`ZMx8{)ATm_7H!cHV9vAlqr?i}uOa(SEAuTKlSbzu2LQ(*WhLi;Qv6+Ct2_yk9H({fh5tR$5fW*^r0SHvULGt?L;RNX5NI4;;!vz>f2pJgxfuL|QnM*^$*^sgU0g?keBl5x7xHJ?OG$5K50ZnKoF^Y769wbHcf!A)O+n8`THc~`DDwz-tLPSnJo(++VC#2&-rUU9^Fr1SkoDh$P29$!50ohdO_-r_M(6jMy{~(!>jt~wBX!A)4`EW2qDpWWeBb*HhDxbCtEeXni{Dy;#?&eL$3A>7pkdMaFfz%{DfkrTaqo9zOhY5*-Vv=0*5h(>y2^0{mcz7vVAR3*Y`UiG<9ZL|9yj9(soLlc{fFraS;Y8J~_%cV`e(E?MEQ&Nba?WaTfBJgi#<qB%P*DJP*}qE3d4sEUQD|eOld{1Py(X@wgIoJG!U&srePJ(r<&|$+pD%Mi87=AFwz@y>h)pH+RqtA6XNiy1!V2RC)-C+r)5sB%=#AdN;$<V1A<Mauf+GJXW}_>s-b^YwSM#Go!(IgUZTE|<X<#qOW|f_c$Gtotbsz%W44vch_V-6`efZI%fA2xniiP{RSTegv2Hrx!xhTQr_IxhM3)?Bi6l+MwNyA-V3k5pLmCpC$b0tX<Xx@lf-tNP;I1qOm;C5N{y~_?b0C}PB^ViqhPV$*hNg*I<bS_<_4%ijS6w3uJVjPxMZ=LJvo?`Oi+$pJ7NI5W%+Y(+kZg;Obuay#gWFh#h`@QZARZ6IA={vW&H#t;D1CTBx43Y;)k~&y)Tm7*<i(LAu>QxNBSE<pVw{=l3j2K7ZvUMsK$%k#k`KWR@921AriCE;K=z?D8ghn9)2<|~(Ed@n&!vzcyCj6nlMFmC0#DoM1{h(+V+ayCF1C)P@O_7t_8{u5!#au1^`g@%<l+4alBexSo8j<b2QKL`Bi7Xbk?D(3UiJ5kOm>-m*kn+Y8%G=fvGsWBEou*2JVQQ)}6UKfrRHgl%skfDKw+I!sReTMT!q!qjnVRLVy@gP6F*BR=+Z>6QX)N@JO&N2Ju&1j!wULkvZmUwaqPWv<#Hfie(0r`awA8~iBap=~EVft!J$@0)N`c6*FjP_$rMcJvd6;O0D#dggJBRBWrFZ->2%EEhGmS3lyvOZda~Pd&+ZLI!>%K<!Czrj~j{2ZwWG@ZPkL?=5xXwL<8vSc;pol5!fTWM^^hM^6y8)wjj^i~F>GYD1=`D{)dR>fPAKRF{q0ACxNG5Y7W}<LSOxUwYq*Hayi9%Z{g!-?;nEqefu*1fO$D-_FqKKp!UCgO^p&1wZfEY+YGo+Daf+kOvnbFi|#wN^XI@NqKEWuZ(RU>9r`V^a-v58q25qnuh4ppU+Ie+PPO1jL$zr~<jyVn$(J}RSUBQdQBM88`!xt^#61DcagD}t(~2GU{v!H>p6sdJt)GkK_2(Qq;woeatETGN^+6N91-KK<A1F$@F6H3u|J_Yi~Wh?r2+(@{+|H8LhfK{_KIoTw_JEMqlLyFeim(<%@M)L5rY)MR0NModoosSK;dqq~`{qBS*{>3SVYGEY3Zq867^6;T{66GMOEfbp<0IhCM13Id{5XGJ?EEM>!zu|gV2w^k<tiPG%stTf~ti$166GgZ3gW#K96n4*_1WEyFW1`jn=(fsgJ<(aTm7&obDFTZa!)bmC)Vv|O7vQ5N5Ekq-x9FK-`(O1S^=+5Oo7o+5b{-peu&e7va-5@^rc$dFlj8eXJ{B|oCa`VJ<@7*QXL5rnm5x9hx_-zSqkG((P&ME%=YY8slGR5-Rq0oZi_co7O8jn^}Mq{7ZKI)kv56jGujMhjz8Pimf$l-esGF%yXS7x+;5k%<VCrfYn9^1kgH%N5QAi2KS5kCJ1wOu}j+|j|;81A;V<o7so`<CIq=9=fFGtwB_)gozxwKTRw8d`~1sMj%EcFEq{L?V4%*^S>tb?u<9gx2v+<zSn)`ED`L$8!Txr}_~l9bh0$;2=pA8YDVQNE%2RC>OEF&UtWS8_>KBCV+8fOhx4*MW2jI`mOxU2<9ZkK2mJ>STszm+Y3mxF+t%KGD=jen_!pVuHfjfVNl#(C<_@Pc3~qv+KK4(7|Jj@9T_7gl_Tjhn@J-bQ>V2FZDg|>E3oLqtAGuVfUA(O0S0^kT>}s3zyl8OU;!2qqyZ#gffhWAwV+7A1Xw^_tjY>e7IJ~WE{#GflOM$;8ke~1nz}GnQUW2Q!Z_gI!aOw91+h_)I<An4NyXR)<@O?CaycnE5dmFLKnw&D>6C<=RLYl1Ln06vY=zyUdcjWdM3Gok1!0rn6vAKZefH&zapSIrLU7$<<@r1}NLZN_78V&a{Pf^K;v$0viwkwmD|lPDgorU4YND$7VXET(&rRn=5s^7#x1kkPI5mz;$IP+hq{J*vs%BOs$5u2q9T#DH7-N6={5h|Oa}O1d6nZNf0QlYJYw`7itvCPupjK4a=WfgY4`JK*2-SJhf6X+?m9JrMk#}m?^Yz!f+aBwvMIwW{WdPCzNkTjRs$>ZW;X=qk#k%XC_E&{CrZPSieU<+to~-Dn4SMutC|Bh^-i}~DCMWr%N5?L*I;Y-Qs@&*qSNS*Q<lsKHM_0U*kS`@FT9RZ^I5;*E*Q6_|8|>UyecZQ~IQxwiXck>B&;XeXa<vIz`yiIvTZW$1jpEQsG^W!qev6&;SwdvQCL3hYci$?1>w_PX3{As_MI$yb-}oYBV-+0Z1NLbVb4*!8Abr4r7^xL8C5v0lXh)UJ&=g6MHB}fIEAlhfWu2)T9xX#hIwpzXH;Y03$Zd`$B&<wr&62^cNcu=z8|(^<`tVnx>&FnUIM*vz1kJ=;{*u|47<2i2G*jg<CwAxx`B^Jdf<tIEt|eb#gfH&y1%j(m-|l;!8&3@xT);3vVS_{l3JEQ88#)megvJE{p&xa6vDJ$oV_7gJNhCpx#iYqDmxm=0E18o~dcj-ihmN)FxiSv3a@>AfCyFG=F^GgEFIDTKsvQpdwr)yN)mjvb&FdW_lK7#K%Bzog@c*47xbf2%F%eS_i^*+O{5DZ>ivF*RTny%$TaKAqW`3LKKbHw@v@OZw?&E@;^u=H#24l`EQVp)pG$)Gbu8^CVji{EXe<o8+U}b{AFx*6;Tq-D6gc==g>rO{<nhabGR(F!+YGg<x&<dR3003C2xX_X=DVeOQB;v)!)``TJXEkvchO;m<6w@Gbs!`RnEKOIa<9bE!pMx*kwTsZ*cKrU1%?zdc-MGE0tG~?JS!GO+h6egf2gN{QWl9obDk>8r-)?(N8HQozhRH1UtV=(j%QJaA9ZBj`M?^ZUuiYA2k77=}HNb${`ACpxCzO#5qfFVP7G_~?r^{b7rkc$P$L2}_$q*qjMNx<_+2#W0{~OW9#x8I4vRkris3h3vwHg5c005If02m%96iLMKXgHcBS)A$v1i}cE%g+SVP$?Q!u^<IA(impQ&;S682!a3rb%}z_$N6M{@Ds*?L}x4uev;{Uorxn5x}I=Fgf$e(tvEw+x;#@LpTQVXV4LR|?rG9w7*KOSosqiJ_YqaaLHV+fRF}&vs8GjhI5L6qMSnVz@sW_qUNAAZ7ZD##Q|b9+E5@Ck^xi$a#miU<>vwRh4;0>_%xe``bc(x2S}Aeb&=l%SGiLQ|_w@)dzZi{(IO2};lBLT~aFRGqh1Jv^$5OIpbNvV0^g@K7CBl#acB{V`nq-3dyV}yEydZh=-z!(lb=WOt{_<@hvSOfB3Bwo;KxaL$(BxMc1AqnAa3P5}`ORy;YJ@-j@IwZE8>B<|g$O{NpX0U(^fFjb<%9dm{c(@v+K4RaJGf@!e5i_U@ZuH^dff5nf{+oT<k84uOb~-coWI|kdJ9bcu~e?$$@A?}h)4upu0s0mvFHM!S*<#myInZwb(S_A!>uPEHC`l^)f~%B6mNVSUB;6pg-3)?crDG7PX(G()dl1Jpye%a_n|4#&D$}Nq;M+=9Y0irlFglMhBZ*sw@Cmb3Wx|$!V8e>mjn~br5O1O=7=y#2+#~%272kTvqu1$VFVCW+seqf!@6MnDw}%{f=W%{Io&|gVV8SZ;yKC#-8AE(>MdfUfTZ}OOp7rc^=4-a{l?SLtBvTLQl*9=c*8QilWN6m{o=0$@U~&W8y6E=ks^oH;0k}cA9?`Ow6vOfSNv=8U06kkAR;);z#7r>C8Go;WMA0}Y-f9^&QmCug=8SwBwfo85#}feroRu~MxY2p^RNhrR?v9Qj3p2GJnhBwYuw@^6*LohC6dW8l}V@yyN4I|>^6E-Of#mb<X8|5%5pJGQYVeoLD3WoTC|a(B<bg6SXq-C-JEAJ1`R=70nr3I$9d!fag~d!9M|J11J*Aq@b+hd6hRTY@Sz%QJ}p;%qpo?2yuH?+gE-hT45TMJ3AwQGooERu08ww4pE(vxgy2&+0wSJ^ZtuzsvM{ojzs&{Yz@}>d7G}#WQ}v<e0l@U_A40t$#S}cT`7)CvJCW}Gzb)*phHLCZ;5-WCNi4=Q5@SOHPF5s=S^F9d`UjCpLF7iSxVeb#9cJt34P{8a@N`H=4Bcr-EEl<8#jIdc)^4>DtU3XyVEcEV(+?^VV&^wucCsSsCN7D{ffSe%f7}8@3kc3hw}g7F+-v@iY@A9($(KvKu*iJ+?aWOALR<B?Zf`?2I#u>4?5F%WI-uLX_BVX_0Lqn*X%^%&s<k#(%#CNfb~5tsZ$=d{6VuHEuto9Dfik!5A`t8nj733DOI$>efd9zw)0#G}iCoZ0&jYEfncJn%!UP3Slh1v5H?gH8FEWOIy_bX-ka_HM0I4zw&|X>|0m~W()jlUm`;?R>${p}0a99{g2~vK?^}PbS^^sntUhyQZQM{dk1x6S4aR><Y`#s%h;lS^d@gV=PWU~G+@ZeY7Mol3c4~7}ZSliS^O}Ux92cA6Ssz%|}70b#3%a%9Y>&GtG59wapB^RuP$Sw3Mk<%YZbEZwGEL!Yw-SI{15g}t>0)*_!K{m&^hp64?A5}<Dutw^3IN{>;Wmy6gijy9g4o@3rv=Na}vz}o#a_y*t(mi16O{RYLmN;@O(|Jh-Z1+?IR(>e$FvNlq1x1ySf?23eo0~hO(n=kHDy29E5XQ)eI<%p28(l=@d(-?j{j;=J<T^Z>*JUP#S|*Py-*2%vEw!FUf5&6g$}WXpro=wg*)NbYDG-=r6Yz=@FbwSL=U-oNw-Y@z^w6XeH*}>8ofBU~p$tZ9;^<zyM$D0-XR~w)A|84rN((j){dqfX`aWj}m&OJ%2eUe%H$Kq635^rN8_FjbGf(Y8#%n%?&v-#%x<WP5>UhE{^RdD#`z(_7`}oYUPigcxbn))F;t5`QmbU)^!#ABuQ<dQegT#v3kc4S$AZO2Cf_1dLu+^*;IcQCbH)67&=g+FILID}!Gr=b;iu*~wCOzO1LBBp}#%j8Q?)-tEP^-_ldyx1fY&(?=HHsWTefPY5bVN=tjy(~fDx#17$Dq-`Zs*n(7<v8Uw7+&=@qi!<z?6yyaLPp%uRj_{47qq#av+95lmv9m+xscVEg?0K(kkQd*BW0~@EbSOtbVu%f~^}&fbJj;O`<Q;YQVz?O7|qFVw6Y4r}gmAp(QU8Xbqu=o)`^f167<q88B((3Hyc-kd@%q5d6$}dF#`k5+J+WkF9K#6v_ZwX^%nMWpk!Y*Gb+KwN1aopD8s;V@tQ}|6lEG^VlNxVA!P;lMUV!iS3h_Ul>!47nOvZuKYT6C}*dfP4A6|pGyfprF-=&9k)U~Dc0C=aDC2j%&zwb;sJ~!YGS9%+EL11z4NaBID~)H#p5hPYGV&4l)q#W=@0%A#tiuMzo{0a6pE3A!zH^R4sMK(OaUEc$fTQkHL$s38Q~+B=!4qn5LzIO))v?+6VPzUGL@d>0Q>4`{)(u~>dE%K(_z5DmT1xxql3?kR4_L&Zfzz?Z^LSYb=b0*N>U&`F;PZt4EtVdg6=n^^feX|M~KH{c~>JG{c99Bt!}1X_O2SD_N%dRURHGB(X)pYRIGzKfioRVgp21<{M=h}%}`bjsY}H(@Rsr;q%U+<hOk6z%qmSY3`h^Rp`Emv3#XlZNeq}PptrdpoN}6>$&F<Zg@+P({1{`%QQT5T9ZD6bTV^C?PuaqT%WET>dlmj3p$uMqq*0hRyB-H}pSNl<I&`9SJcUO}*frRd^=Mnzyox8ZP3%#ka{Yb?D8yOGftFsSJYScymVQ;r!K`pVXdY=*6#1;tF9YC!hox;8^V5t;cyK7^RjCwOhiro8i=OiI^q9wx#GS$p5+3=40yhLq3u#P<h^y5TvNuUsu!02Fmu38=ok!ieF&ou;lcH2j_8Sx0sgx`217{dkfW=e%5A%F@G&uRpD(`_Ov$v^^3(u8(#1eEz&Ivq%T@>r1k8}Gbq&~1vSmfxDmHinHN-XwI{15_ABX&tKBWE~rHLw_9>P79<0CAXbgafCoNrD5~1QK>A-w_ZLdH6g$j)*!&kyQ%Sld63}z_i+SvE)i9I%8PR+*WzXXCQz~3uq2}DQ?Hki1K1P9YUO1>ym1Q3Ha;ZImEvHIGQ&F7wRItollL5xFoEVd<)xL9*)hvL8A&8q$RlCZ0LLfVoPDxY+gd1(w}8%@dKk;3URN2=4Cr*oyiGl%&aul7|yOgs**%pEeIHy9dMlf>+E>oKTVXMRC5wBZJ12uOrX$3rrlJydaSbfZ^+uhf+#nlgLLJ4jxj2F@B>8%wEgoE;DpAS!s-=heU~e4bg0sMtP8`wbA=}_PV&YOZkV+pv=YLzBFx>QHsBmO^(pTR&~%l?yaRimnYE*V2STS=Z-fwanc>BfDz~ZIw41HlbXjUFgNoj~+dV|!?_8!L0~5zc_6JsGm<dvM_ik&P9@Ol-uM+Y@Ch(H07gEH~+i0`{0Ouh8(nA0yl^%1Iv~?LyqBFLwS0k8+<mMPz!J@z@bY43DPaNEPUH9x^;jid3pd*#I#Ah`J<R|Z=<pEE%;5=HM)>VqPd7beM&ywDHw~7o~X!0bz+3xU}RgzwvOdrg|mD8JLpz=FXw@KgYl6s%g>~*8iD#ZJ>#K;GPo1DTS>~<#^84fG=5&mCtfT}+da(5XXCt;7x&-0oR@t-a7)E*l0u%k|JH7x9d?P9tSTFuv!`~zc|KAgvtr+aQ)Br_>Wz#c*(l%;DmJ#17{i$X*iFvn~ZjB&1@Qs4_IF)6=W*LBfba_cmtu%fVtN)K&bCE!^E-5V-bccx=Xte?%#eLq)iZcd{!)P*I(!9IpV<>oWh*`-U$>vhc8t1Ls&*&0`aKW$|R=0`2hk;<Q5;0K$wV_<p|-aP;mf<;6m@w-_;t4CFg%&QS4npIwnCJi2WHG6EVAWru^Nd5z-^I<Z3H7QU=l&XeP<rh)9f!x1|8sV@CPFolQoKXua){{UmaFWMnbesJk`(Sa^OT*D@+5&&~>buV4D}2LD_QEc+X69l1ouAuM+Q2md<pdHB$Tte5PK1l0@B^QSf;S1AS+|)Zq7Fi&;e%We^>5>FB#oMztG9j1L#aP{|L60nA^tQ|-hPO$31xWOCGB+Lj78DN^`)KLNRLT<p}?dG=klB;db_Un{i~|HetqaEy?9nT6og7%-O54|B)|Jd0fUFy>c+V7N0A^0LRaki5U7=}4n!wIYhkn*JJqb(8ztjKp^xOV@fl+nBsWSLdD`TvHn>HDjsB-S>cz(rpqSX6Q+=qlp+Ha;Dbi?}QeO5g*2RY>sXOdEmi%<Yql98vhy`m<I4I-(r)S*KwsuG9)H)|!7Y+h&3E7Z;DXytiN$2-yGR<Jn^+$@aI~~suQ`X}2buD@O^6_m_07<@zz>=4k^mhsTqa8N2et*Q}1wtisAsHp6m6C1wgYuId7DMGLnMa58R-z+|FJ<<d4c;JeHW2pl;Xg~l&0=@rf2MK<$$oJXDOUM2#cS^E;XU^n6oviMcX>XoDnT)}_`PNdcydNL^&mJ(b4r{%1J0tQ!dAaROF2OD+DEX4IEU{qxE|snr<M>Jl$lM5Pizz8&OYNay+49m$2J_pm<UdcDwICeOUv}i&5%b#*<}iNWg)4_7MU#0S_nW0$6uzB@+Qv}xL67xtSYXb<k+QDt%IPv9|WUd)$b~N<N#KTBycO)6n;{3f)HgO%|`gLy9pdvRf!Rzn)_3AHpN_u-_;d35zDf#M{vHvf>G2qv;f_7-LCjV`hodLtURv}T91j8`YbQ=vanm+a5_thWJkE&6eIRDw;}eiKgdO#?L7rc(efJL*MvXtZula}L|2Ajm-5+EH`@UE>^#7aB5+&zFsvulsGW<&7BsITOo1=ik)hC|LgI$63V9OZl0xZBI5yTlpj8-RTM7i82n}0)luX(ko>yIKM+oHALovfBX<S*ON{sB!E|~8Rtml(^Hf^IJGGIMMJ%Xul4Zh6J*xHjH=*NN1#IQbwGqrENdgki&%!$XazXkjRP(#JI+LR(jKm0d*Dm7Y7$hJbclq*77<&y<l{T46@1U~e2MY=w2^qF?k4cTm<C_(U9X$+a15IGVK>s9MNSonW3NxBpxKOA4s_?4GUeOd*R7BM&=+_D*Uu~b2<YAysu_a&Ve$Bt{=1XD9$PLr%Ex1ifBEn%I#jD~=#H%%DM(~YL@LI_puSJN7oqGp)@W80HmqS|b`9c|t9&4#+WnMdZk$rf;o@=@3N`K%M7rTTguZIAJ~e%!3dU=hE<?t_!<U%rr8t9zEg#7;hDtYB>7|CM;n{G(xfFcF<!5D{%UX-CG&kmWLYI>3tSIpIY=o*6ntg>b#ysrb|qf&)&3Kb{B#-aH?}omm29Rr|<5Dp>6eOMkD<Y^{#M3aQ5ES*7#4W2<^pFIzf4i_xh=NVqQ4E6v58k-0vGTZUb|TPAz+=+qZ%pQqE6dPX-Hf*XK<`af7GmlEE%1i^(E>PF6xf!P!fdou;2;Ivnpc(<#8=n;2tjX_*tn#v&?pbTAAFw^7XkI-VEdh+I{A5<u_bqaU@WgTd|jB=4kRl&*#X4^%GA_H~pyF3AS6bznNbOvvTTKGHHVoo?a(qW{KTbUy5(=Vyur<h?0+NRb~1&$?%!jBjkyD`J-8og>0RMJyk2cJt<yi*sSumTty)N<dyXYD4)<Q9?E<JQ3~+!S?c(-+CsfMXorN^7RD`F_WS!vpbG3Ap{0C33TM%@c)8DAip?yR!oo|1&6T%|o2iAwU-FpLd(uDy1;}rric$ZHPCVVy<-Zc@`m$`h4f3sf5PTK@!%!%&GjEmVnX<t1lP3c|kD@KyHJOZzqF>w6v?Re!d4yuPzO*SQWp^6~Pf!Oo?+tXsRUC`+jxm+}all{cNx|`{n9G$zC1Ia%WXFP7;vQ%7(qD9k>Mj=I*w2f8)qV*qEFV<%lvl6a<ZlIYdcgoRL~iWnJP10u|vAzY_?+O1Kzv6ch>+eMahG&~8WcUW`7vA)>u4+Z|(T*@BRPe}xSQ*c&TwbZ&n+N}Bu&fI6~cFLGg(P)KzGWY5_N<(0CNmq%xJ14_|gbfzKzL+R08OTp)X_WX7U;0<LyA?swRyWPExb*kpt=5dGk0viGoo%#`<$$rK|A)I(JeBc#h>H^%>T$nw1EVEZ73zG^3xa_eLLV4%!V?DJ#z~Z$*)QSt7AgV!T?^aCnb5(H_beJ>UY(OLffYchvCRCP}XGrxgc&+KdOLiVW;-wE9Y_52Y4qX|ty`E+nygLoKb)INZRhkd^nbQHgfJ+kqU0YHsxFw1AG9yy_t1x1`8DchN78@Uci@2Fe5r_dISp`TxGPWTMs{2-^2$m(hEMBiiZn5I>h~%AkmVS_ByG3+39n<jNA=D%l!SFJu!#-bRZ+wZ*9MI|49U4v~x|%+A)um$!xz$oh88p$eleoovD+__;Tdj6qtN-QYB9xre_0(s45{$X7^u}ep*!;NYKBO$=-atwD;8w$NJ(~Pp(+wWU+jW$6Wx{9Pc#h~nx(n<%B5z?ra)um=9pzK7MV@Vrm>c{DL28azedKlH8O;$Fio!Etiz5FBNp6^=^w@f4F^zl}Px(YfWKXT169f#9(%usJ1P#1f1+bL+$)K!DIIY3jQSqeF-x)^Qz0QtYA4oW*28aKU{D@4NzJteC^R7c6mOqJ;&x*yxLbaBvlFoqgO1w6+G4fw5ZI0k<2gVhMb!>dTWOZyoD-MWrodOPqY9+ynQbm#ZJ8$=JMvx-xy9Szi{Yn~E;b({@*huCHE`d&DumG4K&6YC~aoySGdX16lA#_TWkntu^qrK5tEjb^QN#h#tf#>#2k!oB<OE2M8&62wMm-Lk+w;qw$GN)B$2g_xvWJ}nS3#J}eS=0j%^*(uElj1aXP6l)GDNu$CKrQJAkeA1(d@^6ALaga4o55K7pENM1RXRWScUAIJQ@YU*)>5OIkC;zXq7dCfNwc$>rf$7QvA%kgo}nU62pjfg4}E1f_(*9f)AgH+Lw$9DW`@TBB|i)9HN>lBBc2?dozG6cQ}(`KPSx{=>JxE2dP#F6Ow+ZQ8GLZIRW4T(AArT`#KYy`7&QrM$eZxMk0B%WmyBXfsKKF$sX;-Ot`y6=Pv$HY*D=Yse%oKDx29C}89vb1KohO4b4!DK19+mLh|r8|$oUFd9RJRTa4%S*NMxgFAW^|o_0AP~QR=;4T*j7bwSf}D>T%%2kIt}I_x;`>T4%%Jk`RzaWKSL9WtCOlwLfTSMp)zk+Pk2PoiQvyPaS2D;)VGcs?WkeaKI7nFqa#vKwMUi@~qDt;TgKo7)_%+WOOlDG1s)3KfhPqOUmm8-s7yUzpl8BW`NJ~r0GD-dpdepWzuqZ2bo^3Yp7qDoz|*@y_%JOWNW*f8=%)!a46rSaVz)Ipakd6kR|JdDnx;p8P#*{@ZwMG=7x=6E@V8=eAgxLoz_*HY_SuBhs|+JINw7Pn=IUOA*Kf?NvUGO*jPBfc<6^5@KgF=x~~J_+Ms`OJR(c%O<Y*>;o)Yh@l8~C_A7L;Y7|AUA(+$9^65a;A>f7jB`=!&H%ROcc%&k?j&2fZ>Od_HB<p@%oSP$+BBGd3d&~<8)Q`vu5byx5g(WiL6O5Y#Q8HkwYUeksB~*Gq^qkj&z**+-p^-s!=3dH)lcpT{dUn)D{kB}4BOPON+YwD3_%iB=;UHv0%lG}7i9{^wk@Ut?#jdUihAdrWA|6%`oaJ3UkYS1ZJR)Cdca~Wlyc8>gI=B*BHleV9Bp!GxnSkA-=`mj5_4<J{txTiWjk(8WWV2#xos&X%+)1=ZrX)+6U|t{@TWhdrdCu>3Q_<Xkwk9y@?u%~m!OW+HnI(ycNVuxI+bp}Fk(wm=QbV@jrjuiL79eD!h&MR-gEU6bDZ-H-Bwh-RIIB&5ly0<#1zr-LUAiNUh*JvqQhZf-E)F4^;%qgKNYAQ*GBt>sX|zodBqIXIs6rH~XrMd~0@{HT-V8hDs`qiFbS#{2ouS56gs$~?<Rpp+oKI^`PY#jgV{B%1G|57LNhO)L*`)1lOxn>&Or2la`1}E*)e?h{sV96ZT3cqqFda$o6qhl{dN^KXg1-!zf_VT0e_DX>F{v=Zn9$R(WYk63CW@6Bc$#u?tuwTF0*_0n5653a<902Cy#chPC)651Daw`fv=zC%CdDn1BzOR+$~tQ}bU;(Vj<?rPm1wfC2|V!jE*p7>z5gGhW!B@i09}uv6Q!uRTu10^LLdNs0UHo|TLy)+9Gg3D^g^}^-5`RVgk2_)p<&X#hBSz|gwT&>ggl&YenJ>FkTES2^Q7J|J5PRKf`94BBP|j(_%K&WrKs3DBCU(sd)_eQdOHjmYC<Q(i14AnG4uq4myS>lHv(!Wr&+XFDOpUOeVDdGvi-*~>(WyPDmY_O56Pwl1dx144nC3kZxHMQQPlEnq6B4~N7oh6Jy|wQbizjZl-D1Z>I-}e%#La9xs?2<z(u~}luDZ9;5xF9g5R<1&=TPd#3HxJdtaS9hh9#a2{9;EQ6$_-WZSkz+v{;h`?gw?1hl7G4gLCcOQLt*sZ2VN!YcTlMlo@SjpUY(GAOBW%M?2Wo|RG5efaFBXIm5!uoMAkjWg=5DhMn&ZS>E~JZV*~BX~yD5T%|@JPYEEQ=lyxvx)>MjenECI80YmFyb9XGaYCZNa&cdd1U5MLfyi)K}?D&*_-zyDmEVROd)?Wj_c#?V1euxgv4N3?QeaI&`hmjYdiq7Nn9q!I88TdVAnx%8IqB;pOLrl1gF&yP`m0qYI%`evk!q;A;XtplTRBpB9+h^uNeIyf&&qhO=O6tX$a9VVuzm7ilzS`?W5?P2*|v{Kyjz63f75ho}Q<7B6XvKMS=i}0EyeysuW&Ul6obF83=@<21qW7QDF%`G9h49e&3rcLVNkJ1EkxH!Lm>CSlxt}$1Y0?@hE!zmQcV@q(x5;%rNl*d6dV#<Z6HBGz3GcN_)H7B(}($*q<|G1^(+y%nC}#DbK-Bqd}-FU<Zd*0+=3N_a2MtS^e`fQ0)*lZ>hUkq=@mBd2LJ|C^_4v_7~(E6&8)Y1=Z4GGK_Esgi*@aCxF(B<Jq@{ntb%~hjVw|=}3lhkF%sYr#$RVL2^dgBEVU)a{YGNwu&yO)p+>I-|gW$<sPiVIUMa5Rry}VzcV;noqfsHQ2~S+;EqH30s{#b{79>AscPX=OOCcwc^v&srk6Phn=k|uUJ#F@j{Ifza+`w8wYS%DV@o%>fQq}pH!L0b_m$k;EA`ndzW+5Yqi5gN*t7r$ut`<!SZo=G?@gd)<Vo{NAz?*{kHs%83OU2g_GU=-SUwYhH2kiLVvjXErN2=|w;?~N#Z0f)kwRUMsL?EW!5Nzh==BrAY2prFLmK+VFEQT^)GK745WBDT_@K33{OWk!UDhy`OkeoDMZGzoo<}V3+o*jsaafd>4?tgH6|qTo_oBLZk7Zz+#!|DGWU8nFlZ|-P0r?9*8X7wQEJ$oH!}n3QXf`29>C35p*>dABQKI_PKXu3O<Xqrkq)I0J&M0Y2g88Nuj`-(z5c?B^-`G}_FzO#zA1NEwZjArAz?X<w636l{-`N2vO~xbTrOO>U>N`<k(Hb!Yar9@GrVbWKUm03$9-dkoV>IlR9MYqmq(40;i6H}0FeI)wVs}w^8QIOA%y(OEP~(>iQK5=1dbJ(q*|{{V*a+EHKIpb*kx0+8Py`}g0uOj7Cvi};*HPdIGw!F_t&t#Vyr_s!Ufn*s&L=q1g?tLix|cM(c43;se=EQVpm7V-2$PL(ZdpL?bx|JzfC!OFr#0Ps?ob?gP#{(Us{JS*X2Uya3OQ1jmDOnoN>@a27z3#mdzuQ8_M!<15sB~t?CnyjKkihh4#-ck+9*Z<YzBV)@LB?Lx546iOl=VUcsm~fM+rw!C<zo@@}iYIA;i#reab2buJPnd;2BOagM#?AK!S)Z@TU~s!CMgINexoW>y4wx0Qmw*NB31);+)_!GxsmZ09nuiH$IhM+b&cUF%XQ=4*)~z!L_*YN@CK$bHRM`lVOsEt1A}nm#!xHi%tNh;@Ah=0KkIFSGIr^i&@zryWX19N>xPIhRIeewI;^Ba@9<1)6{IT%fy&y(gsxb!WH+U2Z*SkC&M>qBU0n+JAPbl#GP>S6oj-Bv7bp%d$Q%<P(6-&dzbK8352sZ*dm1u`cidK*6KzuayGopRojwJnKM7xNO^7QXhy5yG8!znKDpIPEy~J+{?hP?OJi!Cdts3W7BM^}27O?7w`1VE5WH$BHaX5A@dAe00Z6W4Hu1+h^9N<7J*ee|<?x&Gz5I}^M9;B(_Fwz9@6kWdE4GYJ4mbdT1~xL=&PL*Xs^pjUD*8~2l+<YO2bOU!#32Mu$_=bU4d=fG*ME&%oM`~PVRT$w8E&c@(;jH8$nL3V?&{lOJx_!J!P(#J2Jda3Fd0<p(c3^nOj)yhNXC$#13TKp%KcZky@3GvPc$Pr={*a#0)$D3Lt3@xX3`FZ19*_gp!zz@n_QXS3<3JnK+HgVgf~tqZWxQ_1aI)FX`4zZRdniuP8@^h#{~TtST|v80UKf1W~vy<d$zBG0)w#Q-vrxNPn13K0u?dH!AbLpe1f{TPH0wbfG2%DaeOc3ylih$W+-QyB#jle#(im+6#lk~F>I2wJh)1)ULB(o`ws7WAbf@~2JR=xfhWKQ%y0+)2Xv8mn9X8J=px!65iQ^mOXYQ}&<U_;<L~A?xl%lS*zs0tk3VffqF_3yQ?86oxiG9JGB^uEEJ3q`K#7b?6KvJbUs_t~`GX3?qF3_&L)zaFm*bwbO$Q*LheOL+7ht;BVI+K9OG))s%LYUOZKQ8$f({apN@9Fde_`oR4=m@R(N*99+6UZ~m>Cv$;3kY9Bd7qQEaI>6+#_gJKnjX}VSKQ##2|?`_w)r<h0h&CdZu|sBB*=9<Bz0tJkXl|#CDoR)w7ZTD>GR%cftscT#<xdNj)I}8%&_)6b*IAFz~CL>fs+P!50l3ARt7}gH?wuk{cb>F0v>>c#pP<#s0W7v(q>p&9FS6p798^@LN32KRR+_B7H*_hk=-k{Lr<NYCzD{YI7_Gq-mc|mAD@l`5j3Px6iY8K<1lqa`5=%&0+zGd^dF<2|88UhT0R0up^>L`baO*bMSW{oGJr)5|~?*4`uaE?svT2(8ZX&rgZAC#-3lJp=BJ^&e&StmiPDHM9o;V_z%In;Z!#lW=mX;vglRb5|yTCY%u}T#eaJ$pVewlWT$aKi~oAVSR8%+_D6l~`E;yYVtH9@b92Er!T0*R6o9r%mIw6N#gA`UV94W&cNmYCBSSWZU+DVVjl1#3)bXztPoIE-+H>0KY>G664P^d;z~Y>FB1HsOJf&Q-*8*jO@oBZ#ZNHXjXh#-^#AX&-S3aoVQy3Y@Xj1r?B@HF%1`8EXv}U;zr{OWe^a%zG^N5{%Py?&7kw;)U-TK_*{BbjwKQyDP7bp#}n76Mj`Ka%74~01LfE-;TGFG<4%lZ12IEThn6@|x^?F+zn*5&lq?+}}{!eRbF3M_C7Bc_~#Ij}>=^jK3Ogjb?#1<95A>hyp=3(|w0<c3)&!`x{|?l}0tionXWKCx4@5Cx$zB(cl~MVax=4|b3ke*$XuV@IeikDw_!B}gUwlG(b|^m<y0$V71Oia7IIcV-iYf*ldCnbZJmLeePA^Vc#X(zJ%-=w}&B$d}->Mefv0=*GFyLT@t@sDLu+g5G)i?Aa`AAJs0zN3~>u^%*FIXI6*?crHSUb_Kwn8Q&OEs~w(1k{Ue~MdV`idPiK-Gio^6uLS8)6WPtwz%-$Pp{94_5AhMTU=C_p`62WL6@9%&2e-pmHKIuO=M0>9tFxP`BnDpTPmz!C6!J=@=Uca&9>Ll3yGHLBotXTTx-iPYxLz)fjZ-06MO3-#_0R>06f9Z>m?0cgE#?b{NpBl{Od0S?rurX@B(ecX-*#*RA>O2j?!vGXfE$bO_M|henA5kyaA}R2;Cn1S3yPd@?%)To`}BA7ui3!Cl^}@iENLI(Ycyir<!Hrm{`zx_nxm>!Z4i+=6xGNGog>*T7%|^B1sM*)9p+yl&a)2NRtEH7olgQ|?m-*Ii#^PS(Y1A-xYs0KNJ^%aYz(PDQ?w5=g^YiPG52^F&t}dO`a($T6l2rQk<ng~<O0}6ZQ=^Ou@+F-6!h$3G$XvwVfCo-m`2FklDWGP0j=N5{Ps2x1MXRqc_we%Tpd_am~hym>}OIaUE}unAIBbM5OD-`igG&6_4Lo9))5l%%m(4ostA`0woK0YCBrcj8a=$2WzOqC{rFBv#VQ%R(y*k_;gXi0uxDsHc+I~S%fnFLB9R6vCjD8xk=2+~am>aA3$6?O{(9@vUqNNrWDM_~_^+q&yPf~n&(RIY&=)kyU>nT5TM|<EQq4oHWEn+;k=;%=O3h1dK=UEN6bcObx<}3tsN$eSxfoMwotza#faNM*1Y*c;E5mmN4uQ4dHxrugWd_qHd?}c-l6?}=SqiefX`4gtWvX}!>5xmt%7QA+Iw#}gj_D<k6<>TN`XDor%PkPqGOBo}1g;+-x|_@f<ziOxNaPA*s(~UEV^m|ws1Mh|OpJ`v3&IXN(S(@s?Y`w{sF<dipnZSiT{FL^)0-|rncrz!;IBB>r#m$X-qz2pq=S;ou~$XFx@h2md5AOLp~y)lJAfyd_+M124AN)J_cFQ8rvO8IDMJih5-iK)Q(A>8X8~=OR5ls9)ECtLN6AUPiFZhms;gM$HVd6<lM#SQ-%dr%Q^u4T3HBw6QhJv|_Lp-D@$`f<Tk{$1Jl!;&kORZ-8N2YQI+*Q@U#YXF8+d&hRVxbEd4voRtA&RRZ|0(t0q*`J(`$?~aI@BdV(c-LH&Grgw^UY$^uT3oIjqwW1)JGEm_Wir6QWp;#;2qFq7H1Q5~dJqA>TB76R;(<A2MgNd_}wm+a0hRlh<I;GoROKnMN@U6oJK|6^TYpmoovO*gHPxH*WKhRPh!T#ztiTTOo0((N%M<kH-I^jk+SFRO1?^T(tum{r>{6sM8{VEsmRMJ;Y=S7-B;vY<`t&;bI6Rig{_i?!yuD;1IXXye2--kq}~ZFSrmJeqt6yW02Y~ZM^CLS1Hb(uEGRvX{57+W6k6lrQ5X$9~x7F=L+dp9JA%QEF!X4@h#yE0aQ{MOvO^-a9Q0%4a^MM0sg!>Yue0Jy)37Mg51c2rhhgn3EEmZDsAYXw5POBUQr>H)N#24*K00uo1#f2{g^S!qaJBJd5Lr(DKS3Z6_pfI`6Xxz0L5KXN$_tfZB7Ul_u3?|e(4b{FOrNCFaGHBjPlbsr04F$&PE54u6B<&Q>n2uIwqJF&NT{B@do7H5Ha|3nNDPo;z<bEOH8SqFq-LEW|r0PCb*kb8hZ|Qu6<ScZo<Z`o|Y!wXJuxMZkj&2QoGeO`W&yNP}yDvz7q34E$jD2g(CB07C|FpgO{kC)XwEi#}I=GqycpfS7CdkaWJq?2H>e??7_&k;hqGr4Hw5itlr6i77eurH+t3z^!Ez_pCqJWcQ8RZUH*RTF*_z8xEPtoirKC2yW+B5&^<V&AsHx#4nCDP#Kw<!VLf}qL$j%CCmOdAI18fY-KTZiOL9-N5D0*St#hOxtlVs<M|{sq9%f(|vUtrQUFltO8ip-yrIeYLEnlP{x{r-y+gLq&BYA2=D01p=EY1VCwF}cu<fbABG#RqcheyvWXX1$>h{y5siTKJNv$td+|A2-O-nsjcNS}+<_2CYKt&2wzHW#rs)Z-%^xL%E@q6<F_fL5l@LFd*V9bI6DC{J4Qh0}y$Q<<Cof`yg$gK9s;RNqr%lY<fHI;P>Uo1)NEya>mbIW($I!ga_zOJeUYpq^b}h}EtK<>=vwoNx;#VUOm4!qf4Q3l0wWO>W2Fu#G56MN+vpMgRZ-Nq*tqya;nPUdX|J$vPne0kJ(3iUq<HH?q8{^c&%)Yb%MHq7;WB=*6u8zO<raNRix-!0L8-g0lkQ1i2~;7+7_Wbt}@}QbepE4-5zzQr=fac0XsTO1^?Roe)Z3GRElRhn#AspY_uHV+#_}trPv{s>+r%p8&2|l)BN6jjw|#P5zMy;2gt*xe4>djs0uk6GI&;ljWFcZtv{Se&m<UgT2NfPRx!o#1^lfxJGu`+2^2BomAParLwROV{?C43d!l>CxeP9(g6Q<jksT;P3N^?;0)!mwwTOJtKu&evZ8f$6KWTJv^VTFD9eFNTHhXIQ(&tJL>kjfA?!~7^Sd|kzGjP-6!P3e%cUZjQ~Wc}+a*OMYO_|Uh`dLR28%wtAQ>9P+dZ5fx8TddK<NwznIZhqRCi)W@}}L*G*j@Tqk%vX#d-};9Y_R>#M`5u;QOp-+`j65PyBw<^jFe|;Ces2aTXFQ43Iv@GQtPJA^S|~?BP*)51(iWSuBmv46>lJ^<bU@S-6(s#25c2AMHiuV${X3vyChQh&QGorL{ef^Vg=Ma^`KDhRcyTDUw9i->QWUkVMbqHvdKMADpMOk5&HWsgKKEjTpPhSR#sI92bX9U|TC8FtHdMGj|kTNEt3+llR*5v`^Icm|^Iipv}f_reBKg9}21FcC*lC<KB!RaA?kqNnu%>Z36Tqd|=pOEe2oSXBcK;Oz5+eKNw2zSTG)o!yvt0dl)k)`C<nxqNx#{!$GmlsB!WG+1{uhdEwZG{b2zA^2`cyrB>T?Da8Zi6}msJ;Cs+$@A-0%(gPyISqGHA))I8FTPw$`mofIkNfI`Zr&=#Fv4GKUDMTFW<x7b|6lz#oayybtN$-BHn^&?MZuuRp?7wkgt5HYJ6A|<g24#-z?5uARU0noX_|AkM2c!{xzy>&;pmd&i$SsfWFU8aani2NTN)+#Hq4vuQ)MTm<M&+W5lUN80s2Dh9lI!Mu3Z%&&#RGvgd?%&~>OC19Km(<Bl}cRt>8Gp`IxL(q1+km20S*SRfms^Z11RkiP`~5m2GQoHIGC?9Q|+Kf%fzm!rPd7}$xk2hC-I-u7fVTU@^j<Bx8bBpvP49@DZV~)Fy_=_YYa%_%-a(ulUckk>8C#4DFdXk3x%xK0Rg2`Y??^XuRfBu8ADJGNrLCSFLRKB%Wh$m4U~{8pNAp~aRoT@*Rpv`yaFpc)RU&XctXFQoF6BB(%|+%QiiF<+uB~uW|TOB;6>H{h4YYrKm3^Yb<$B97k5S_-dR-qzyfA~rqnNUof0&D#1?Gi3%i00)9fKa+c`;5kAvRb1V*{iIzGFFGP>Nja4kHPEU?C~+B=1^cz!BiRp{LjJnEyT;+~*X)t;`9x8!nr(!UWzX;xo>P=oE``}iqE`aZ6qxI%e512yEPF5pOAnGs03Yf?3&)NU|~h)TfLhZ2-l;5q(aDF8!3fa1?i3Oy)$%dhN+l>}{``pg0gjp*3vlN-D$hHHW$-nh4m!Ra+*#SK!q!@zlPvM=7iLhTBYFk74*bKW<Gt7Ic91;UfaRrgSrh18;ddN~;BxM<gbyQS!G82F`L>!I&E#4NL*7O{r73ozFMzB+&XZ(_T&#~JGdZS}1OnXBcm1^i7k`<cqte(?5QBsKtJGoE@=IP%Hp^%&SpUqA3fQ=vHoJH|jK&m|{uhIK*^4K_WBA>^Qb3<Rbs;V3JaWt?(JF40||G&hrKjAXEmG+28s*CO8ulH)z@T`&{)V~nqm3)8>-XbXyvwum{6e#l4t#D0nf$tUeh<Nw{k3pW-5e!)ISsIc#((qt?E17t+phYWyM0HLRd4)NJ7@iZ3s+&g7CsZdW3i=$(z!?|x2qOVf;Bg^bBH0(84STL-jD`74_g9IG(Vv&;o$o}a|2np2eGWbSz8gn$RBK<hkCc^IG&twoI1LBC9xQ}eNG_|549S%pERwQ4G;NEux4UN?{Zp;bhi*H{zn97ytrV%hqQ8;RF*FFU^j%ge#BIyu?=p9Svh8O5du@DFux)-XA$yq6JV&@k;mr#Z91yTgCqf0m^u#TQ|x+_gyJu3+Y$aPg6-pCkXZ_$E|E5~i>+UZGAA_>I9^4sH4b8D2za~ME2hlUP~@-ucjN>(`~%Mkm^Qkl{gpfN1tI-3hHDV*eUTW(YO*H*DI^u@H8XpIv?fVVRn^gVY^^v~F&x1fVg4CV{QzjbzPlS-dt67$Y-vIHPY03w*<dhno5ZrUJ_c=4|X`YS`zJ$6f=Q>j)_NJBwnz#z5igg%?ZzOUzvI)<uJ+Z(ZSkxVW524IOe6BpVWT2Ex(F|Y$wZ%vloNm)i><g_sJm&YzmGhP}3d`KrNV*+Yxte{i%d#9!Ff#DSx_DK(==nbwgkq-7me5KlRh-9&jud~GidNTdYAFxd0!#%u@9prtqx-3*-)jx`Gmbp-@A`fyT9|y};6-LoH1O%j<{EJxwDtr15tK~pqu(Y}-y(xz;6-MQJ$}XPriJg1nH_P+;MYl;Cxev&;Ge1Jm>jfn+iNPu}a7q@^36spgk-_9}9YLLjQdtk!T8*p;O{)zegnK1e+95P`h}$+Jec=R%|Etz!B)M81*EhYs0`O-t{8NM&f+H;Kz<9m|ZVUB|)T*JE>#Eyhojm$U$BSbw6HX#<Q$j!4pm}G5d)o?|XxoJIla(0#q<F#Mk2r9rTUsOVc#FWDeh)fE<=*}CEN+cZ;+-U2DTV5dl!6F~KU1lPG`AqJG0DdNN{IgaNKiNu{^3r>@UAXcq-1M4&tT(WSfU0mL&u$eU%ncuN)6A+x|6@zlenOT#ViPTn2ok;184&#F~+RiXhWy3+i2(C$Lr8(b`PBf0Z(W6E|K&G_<10<WE8g?)A3Gmvby<Apj6N<M;bu*LjG7elNk3W14N>w(!KG!4NtY~`lxGs6Qv!(X)~PmybX){kKSh6jbxtK0N&LfG|??>ptJrMf&B{R^L~A*O`8<8uI)nGR;our4B>df3JJG)#*o$ewwjY{E4ei`rxx#>NSfM?Rgs>WzgIM>qCGO9P;0|<hhj|RhfzQ{)n-d9y%-744(5GQL-4C*SVt|{#{RzKkjhNik!H+i)o!RK5)Ud^9>$wu7Ef`%=a=H~IPilY!lM||9rq$ezI{GHYo~HajH`;y*?syC2t?mo!J0jJ=X{l&KeG{we?;ZLPF*$10f<2Y?QeIj{_SC>^$gUwH-Dq^MKFdw%oOF2-h;4$7^+b1GJFS`lYyVUI6_Alc~)3u^8M!G*$tFp;-CXA0SY_CWwOeg)y}p=9FA0tW)_^MtU$bKNmy#@tOBYuO*zpsxwcj9nozLQs;qjhA5!EQs88A+Pvgnas?|Xm6deTcX8{SLsc?Fr$o6$bak8I*sGxNPOYo4G^e(q!9#~p(7c2@-l+@1L9(t}{ONdmE6Pc&OJ~ofVV@?!KU`hxhFN;YNLVO8o9LR`A21R$MB$xVppC)ljF~dvd5qRvP(K{Z7KqjxARH6z@^z!|{+?SGBr!~g<g8O|ySMZc~yWyO#05J24A6AS7AvB%%)bSLbuE{LOfJ|WnO|9P|FlY%0gY}t1sVPuSVQNhtsm7r3tEG%pM{^5hGAUYR?2Si?Yo-WI_y-HfA5moAf>qQ}Fv%H*ETM8kJN`mflbRYh!?M%b)dt4r&jn0;+r=UWC`eMK)x8RNy4A`5^x#L6G5Ngfm*Wb7aEVqE9H^)23P^#mkzp!?{>mV>pg`Yl!f&_&`D&Ry8b1~hy@jaL=HS3jsau#<jBQ3{^v=lRQ1K}|T5ogeFJNq;o_fYa*(7kOvlEO|4aa$r5`sXmcAIL4n*c>b9kEDY5ET``6nQ$0w@Nj^e}+JrbjvF6EZOkXoJ>Lag~6h^Bl8D^55hCA*sTZ(ni-K1jZ3S6w!7{82GZ{Er$*=x3&vd+!V4l8(}jFhQhyHx7uWL?b7@vPrIDGk#NENfTCoV&qFv*N!sYZ15r-rg@i2GX3HxDS9{d>!wZ<Vb)sqh4gm?Yh)9RxXn(FrhH&0CUk}0s#8sd*G0|p&_1ME&3WlayIau974Hw?y~k0eh_`Ut+QbT}%+hzTP8-i_+9!fPEkE2_iUX=e(7NJ$Wl`EJQ2jL#PYuRmXvvB6jD1TWwGjFEqvAsVvxT9o{&)g0iuvIK7l@IoT8_<w-QEDJ2HwPRBIr~SvvE(0?o8)<Z%LWG6J?gmEIOxTc=tD(S446}RA3raxx9<3Vr`FAY$rx_gmRnKbN_H_Z1K}6c89}=n8%cZhk6Qyq!lK~L!JgE#cSmU`$;zsG|hf|O*pHlF}WWk(?2E~*`7X*(rDBE+*#+Z^KU?_dIaiDxQ3fU>2u*s%$)W6PE60DEX>&Uv%75t?_hzL9z7o-=KP^Y(?L8|IInXo0x{yEr&at#gWDVN{3c49tFx$s6I@+Nud@^@cSqLe|=t=**wf=LlNjRW^@>PlB?xobQso0CUutdBJM+5uIM-cK`D^UqAd%Z$}H$CsL={vJOIB_tfRpMi5%EQ&6nA&c3tU^fKoD;dSZa5Lc4S5-2PZu4vD8qxdHB}Vj<JJeD`IS=5U4U6Mto!JfB5jsNwZc4N~wZj>7pzhEOZoJcqRI?)D%|BK75%eC|BSW*wgP2cso|=;9?$`&2lT?%Dfs`y=u}UQ#b8Qfh^FeY*_uSHWn|NN{X0Xe1lAwXY7dW%=MJ+?JRh>%`MR)^Gd1JRsDrO%xKqa^b_zGVpBP<e(bKF9hc>;v7B#o4(;I<Z854o1z^#-Q37S5mFK3w+!Cq2J2P<~@GcKA8K+id+OEqYTI5rVD#*cDI*U4Re+eY{Nx{lwAKE~k~M%kiPZPbVIg@HvXrQ`BfwRqig#N%~0VZi84_J<IeGX#@S0d73>BK#)0OPH0eKZQ0ttWD)=_Rpod=lCG`bISnen=%G{lwLLZ;CgT4hK|l-E6yUJd(hoVEPXcVsiX-`_xnhMw5@$zZ@ZsG@tF8DrzBFTmP`{~6Z{EGwb`zf%lu2J*^rAm<hApvlC5r~{r7>hkNobSNpy*?Xhu`VJ<JSutou+V?;A19|vu}Av66P`5U2IJ|AvW>$B%!Xjq0NW{j<#Ct=Q1~o{f>qSMiaJ&f34OJO#98CbLQ@;BE!*oGs;Z>nzv6eFr*GH(Ir2^(%blbeeoQhM;lyE3L^w;Kn+2)hgq>0c&cD)2{+oW3zvDhuMYw8kRe|8|Meb$Wp3g`a~xyzr%m%*vyqTvQB%B3CAQG=D3>EUO|xI@lwjeO>qv13!ICYO_>XqieQAI7T+b<i6VNcQl13xmxv2ntZq3)F(-bU6YpwlyK0<N4?yw$K8`vnW)R`VDGH{`eS|+Jt6OGhJ;-U6n#@}(-fxu+4->@{zzFtdM%MHg9L7WsdeyoBk)q}pqC+TaAf`QX3G{;K(Pi&**5Q!5X6`;F%9Px>g%SYi{FAkV%H-QW9Lwos*h_c6=B;djrroI*8lwxi>f=HR^#NTjQ3rxEzh)3Fak2*GK39Cd5zk{M?+v)pXD1~pH@<l1RCfGsmyk%b5lSBqO^UF3G0?7@IF=?_JnLB#(5v2Z|nOyI_P)y<oU_r7e>upoT8B^}!36amy*-M1W!rFCZj*pf>5wUN-+|dqEePZT%gf}4|PA}7<rzWyb32<Wp$5j-L{#~Nk4dsK@eAbhhy60aqne@z1Oi<Br+-A$vl=DXze6j&p9=A~6D}W|mrl{t$;u^6tEgBhXiI1n1(+&+V!=n1EIB}B3Wc*WGO;i>D^4)A!-g0m`Y&9_Q2rKOSnoM1=TKQV=#D_yGm;oD1(P$pj0Tp|lRCIwTQHTjSrom*Nv0H5!wE$c1GUsDfP0lOVS8YtR#+j@Wg5h}gEn4@AXACZt6NIQujSStRu4bTx?;BteN@K_l6X|ci-UF&8UX(oy(yivKCC=y_tml$7k$kzs3oV-_12xykOQJ*3)K$`b)>9y?*h8iQX!>AjM&3|8l5r3JgxO35P_<f$<T9)|m*5>bg0)rPxs2<!z_Mkg3eK)!ajItHq~@@O5R_5vDq8ht5RyE<dG|#bY?PS-kNz|WC*PF9hcyXTb3o6?81Q=&f}l=yn%&*h>8E)@9nl$kVvr2KcFcC7`-!$;{Dq1bhRXoj0(wV?w2i}-KPbUnF?A0gatAIePaz{&<_`_(yPCPsYZE;A653Afg7Aw;)?#RC%cG4>eRsz3!s8Ehf`#<52P}|0Acl+}KuHNpEsjbKeBn1UF@xyQmhr-r<y2QFkN-hj<~FN)A+t2BpPQbb&}zvbj9V}n3}GY@Fd%I4P`O!gvfls0v%M<Y*lq5y_!2N~DNN3W*?zZm?vdv0_6At%9SMFeotVIX7C2i^Wa(4|9n6X0)7R^U<3z_y@h#Ym$`p!x{P&0Vc|a~(8CpXX*$~Hez_GFhr=K2H@I49~A<VX+q=^gi=j6!CJ;B2;EN!5W#=#Pu;5K@4d*YYi2ct1SJjT41#&cHsGlFUOa<>6QY+H!BK*R#<+X8|nlia`|pc3P?M7S6!eJ}7~<21)YAzFhijw#-}+aLVA{rA#N*C=C~Qy>0;pRJwBky`k1Qh<WKZHaR1jHP0<rd<Vjs+wB6cEJ_R+wFCc#!9%%tw<+d5K6L3x=tdsesm8|@O%Iv#DQ@lER1l<*aPWy#epDkt918>vI;jfn+bbH>AFgWZA(w9^DN5Z=b0>`B)Whs!RdMsfiS^aTJ|U|U4y9KM~7X+b~TSq&k-d#U+z?boSQjrMF%6cr3V^0itTdC?~yoK4)qG0Y6!Gk%k0(U_FDU|uG)Pdz#oL6UyPnEg^_iIc*<bIh?)v2*LorV!&yV(3Ck8&raG2@j8>{qxYk2n-5K~&DszZ^XebBVaPkmt902b%w%x9$H4A{C0(<hAs$N#N+SzoryB$P(zk+1U;nh~=D|SofyX&jHwpiCu4vQe%qsp~nP1Pzzep9|Xk+651giu;VVG`ncuzJE(d^zJ@?f2X!5n0pm@gnPQdlzyDz+lno`T&3&q4tcWMgy#E!fmOp4_m&$r5^5tKP}BRkR4tg4|Fornif)JV+H|+Geh>nkV+u!L3-%oCV+ys%2gv90t7?77&Br(ql=LtTH|{x<;71U8+u%ERcY_CKcpbQp?5Ynebmmz2xp4$#$}H42ikEffKV-`5H>nc93?NdQFqq+Ks2_obeHrPzj{tL^4jttO!J33H?R?F;yluOE{J5>f=PRZfWOc<U6eb&wU7mcK@Zky-ed!lds5H7Lhzv*CQH#1j6+-Ik5U`wDBWakM*t-yZ>vRi5ovp{rW$XNC34!zq*LXUE(jDM4F5sr#cOOgj+Kp;(cu3@Y*?Pl%f{er@zq$oQkvO9l!-f7F8k1J$#=^sX0V}3CrMZagcGsY{6f)jmtz8lAvdKCY+H|B1o5O|2=Dv@JR4nz67e^bwms}P7?4&rP2h)LZ;<sPoAKYsnIF@=>akSF7i5Lm>JNRcU`MV!K1O=adMKilBC%uo>h=YXZI;)eEZi}nUxP@s!AQ59228!)Z81AeGIDKLpmBjG3Nx32plJoe^#-E=GQ1?q--XP)`9A$jU?~h%^Xw%k9f6X)gn2<aQseq^)`#Gh(8cP$wlOS^lzC1deeqGM581H%8rf!~ao<<pV2>yAdqS^P-XR(F=3sn@V4>gR=rhxRwaN^{{uMQp-1_Wl_dj_xP+??I5Hyv{;QDeY!B16uCIEp)N2eat(LU}9R$C4vOThO>-c+;J`nbsR$&4&ppI3>$j*^)khMWz`cN(Z#;lHwi@sUN3rDS@5awEEjHwSXo&n9~S^yOiI)^8`!{1qm?Q~#2H1P2*6E;bFEJrP0A7?EZ>e6c8km01DIdNHnNLZs$|WeC;NkhTGas0yhuE*U_2>h9+yEy<+jeD2W$#Eix2sf>*UBRi>x7+>&Xn?IKn($mm%6jKAQ=CUR$DdXexn%C5P^h7ln2Re-4(X%-?g9J$V0d@{Zv$&QTH|%L)g4BjRg<?@?tSUIc$a<3K-Qt&~PQ;A_uRht>V9e{wGp1~A)NydpzlMDFOoTbvS0Gr!KMa4N4LHJY&jz7;lsPHCRmWhw6&`pJBE<2^IbX;V91N{MXhf9C62ppYKCSl3KsdZP!w}^Jg_=+3E+5MYBm+Gw@v-W4NiY6y#(vHBc{`leu;N##^HA<y><Y3OH2pUaosesx=@Gf55Saf$O#vjHk1$L}O2q9_zgA*|du4lD?}NL(M07K1#Q3|{#Svu<XmTrDE=i&k=00PSHSA4yH*{uNh9+2l06kh5hO%gsVvVDYqcx|KA35}84~zSq^oL}JC)nD>Jp)TtEBp!obWM?x;oe@FXAr||{SI>CxyQ6g?#jR404?vi4qi)c9nE16zW$HzQX!e{DA2GqlO%gy0$XJo@<fkda@(k&X51%ZuuYQ=g#?jS#h#-;y4?moYM*H4DG;vb<KLQg|1(Wy{QiE_1xkXnrzUCHF9uZEpPs<JHczZW;3_U{v9Gb-3K^U<Z*Hyx?hk<*>C4D7gN!TpSK=1rXB8Zq`Y9!LoTsm(TLZ>3Cj`Dhgma#H(@jAk1Sn<rS!4V0i+Q9kE=2Xo6{>@Trx4FI#pet=<w!cAMdEF9ps@XqC=?OsA-X=i@5b9F<d|eSm)*{zE;n|Fg%{9woF5*>3spga8X3?Zcv<0AIlIP{g{=e*u<AclD9N-_>P{<hFj#;EbV5!aff1vRR#|iz&w{z{i#c|6M-60sn8G$k_Gl}w5AOewqV3DX0&oBrD;dj{FE8|mi<=UNbd!#7Ch!pSRPpLgG0@A(4Y?>&eS*3{7Dv#`g9OwMln=~48NFQINuHCDcc26<+XY6~nq8gei+%IPtG!<D^{ChDzDV^516#XAwU;P2eX^afhZ)9@B%uHq7iS}UCYxUL2**cPimbOdi&i5<Qn|)5>;(b3jrI~8Q{vP_wH8mzNRzs5;ozC>60pG1xMCM&brw2<O{rmnOlOd}BNTTx`4onZEV$gfCWHntU*6M5MLg4Xgqz=%(r58UJgm_Wh5gZ`J-Fk>GQ2XkU|Li_(8kVbu3p6?^e~ANQ`?{kBh8I+9J}}q?tn&tOS@Eix0c}@7qgak3JX56NGIEA<TqR3i-{cSIM@d&0U|Q4GW}~STuA9qly_Vn7f+O04cAD>FPMl9ZHQ|}Yt$&F2Qg2l;&C;)IbuEnym>Weu~=Xc;_JWV@@&AbmU5bzdFlpi8}7NG5lj^{?etTVs5Q0NiH#YrYg$8@EA!&VvCACAip(X<5G2CaPxoO`z7Ad^Zl~X_VJQB~bm_vH$Awc~TvL3p3RwrI<Ojqf@JJW&^g<0G(}Rf8nt$d2+Tcjc^|*Yf-;;LR2=yRJ)KN1|Y;sVs#(0U<{Xky(4X17E^N45*Uh<mV;|1Ah25^i2<&(9%5~CzoTq+DVFxOZjS-=C<UC~zMY?YFgQ9pnRILc5iAPLdMPIqgEr=?KFK;nvl>!@P-KW=Ut|065}zy#=E76|e<`U9q5NP!=0!2!)eD1;VV*;n!Ef=PO(QgsJdU~USP8q=(__Yu2^JGVu0x@1Zdku{HKK@2DKrYCRs(1=S2=BpdondsNhxSqoK7!|h3(VZ83-+L?}VFeCyYCyPP19!AUPUt|||4us2Ax}YCf8lC=d_{~YQZyk!<kry*4Zo9b2J9SQSU^@t*M(aQfOf6ZgyR)g=LB0^nl=q+N@n~$Bz>F0$(i;%X`Ae0wM~W=s9dfS8qOWU-nh*)Sbg5@(LEI%^hVme)LNoB4v=g+DL>!x0gWy@Lrx>$H{Dl{M<B8!q*&`qSa#Ro3axoDPzHSvpU3`<nzM8wiGm}wE?+$n`}ejfI;}e7%>HxUIF#~Oyh(%MYKQ}<hT5rByZ?6jShfN(C+sz_Tyx?L+@Brr4dCMeF|tU=N;P6d5mZb0Qoo$^YmI`~i?ZY`*G`It+&#rMOkF%J|5u^{ZO;4`BFv*gy9d6Q1e`u1WAcY(>w)%054>vvhv|aN9?b*U&h<v~ADfb0Asd}f7h82~K+Jr^+ztvP5N_=7fJ^v0BJ2-=zs*||B0@CdMPxL>7*d}X3TO?94?Z{rVPA)JfGFbJ2sYwm(%EdJlD}L&4Jmnz)q_CfN>ZVPZY9s4kzqk#nVPZKHU>U$6HP1%cPStE9cTmwr0pRIiX}F!if|xTzv&R7tzDYeLp?;9&Svo?N0dEzmv|*oSd>oL`xz#=Ci9SekdX|Zwg5A1GP2p#Vo21t)I|}N7+2<hFXO#+9MJD{({V+cF23zc5#u8ZOi&BU4`N+kHy}r4ss&X@3f9;K48VA8JrCHTpgj`{Ud!{Ol@Qu;3D^R#z~8Ki0on&1om9K!=_W#7o=;=9z)jO)X#?{h7BW&`>4Tz5TMimHTd`h?uXCl;?s0p~CrG3APXindBPaHE68TbNv6WBy3C}!K7Uk;(&$h=sxKDJV#ug24bo?~+n4EIH?G6(U6l59z>b8A5mrxNW0m(Qf6L9+H;H;*I##6S4p1=9=H6R6aoCmdFNADPt1GZ)G3qvfZ2HVhwB~b5sI<YBpem+t_RhVbwK3&y*JlH6jjo8R_!zlD+rHxj^PfVxyv&vT8RI~Hy0HbGoSAR3V{{FU!rMq4J@Y07!{>PG?ILTlnABx}r48d}4%>DzEJ?hpXn5^7=-Xwtp=A0Wh!je5mWl4Xe$Jg|xTvz67pSxvxuIdf>Ymos8C{M+wskfe;7Us80Xv0(845Bd;+uK=Lt<N}gl;E54=p*wT-6zFddJhDfBow?l=MlpW6{lZIv4K9iC{@1@^X1~R5_#?=SX?m*24(U{%!{%I7~=N~JfUJNzI$CwW&D>9fzJkj&(p7D%WWWe`z08>vH7M=ZTy^b|96rqGjsEBP~c;)8Pg2#8B8Hs_I$d+x?+biX>YOWlpfMwZ>4#n?%AACsmX^nqbkQoG)R+ap|au52pzQGsF@*xef-zG1{jO$9jh8u%ren1+z&}1S$iV~X*tt7#RMdC)?t+M0<ha$)jbf&sZ25nx{%Grf3SX=<D(U@9Vj$nt{MPf|D3M_wc@Vp#Ez(&Fc@B~V{kCQ2%s&rAP6Pz6*IRLTr8|}u!-uTIU7y1pY+j0Mxq1+c<t)L5W|(;Lk&PHIPIsujW3X`&HeJy!N#MB2{NTg-HTpp6}St#GvdRMTgnwn49R>Ck#5=X<3Lv$M{(PN15@Rpg%IkX1F1}2UQ5x}V=cso!c8rF`}4G<5VM#YfWhPF`-^uwTcynhm^omw7dUB=)e!=7y_gfjfJ-vPNPgRul+MSuc5zMMOea0L-dOWE5W!D9b7xM<4oqlo5)}he8d47N`wDpBLw>}~{baaGGoGW#Ee_=82X`=QMu34qr}EVyL_?~c|Ef$};U^nY0YndWV;P{KKsv#kw7=}KB|OnBx?@%c8{B<dqSgt>)%?_oYy8hCcqi>&cEo;yn5;doZA!6RK*i>Q;=i_&#UCzP{h_PtRJkk2+b|gakXqujJww~VuIU|m!Iw%0lra#KM#EtGhR6ctuSOwq%PcR@TW&rgpi}rAl~?GY#9$~-5@mw{MaF{(3S)aqF^USV<FFl6EQh|K<Yi`yWMY@~L^!XrU4o{-xNv+94;;c_TVsgiyS<6h@BS4p{+QA?XB-w+LGYxk4J5XXztc+eIy@1C(1D5_d>(`#491l0&n~vBr_qcMW`>4=gBefO(inL2v9uv-b*K9PH>7&WXEWiip@JeUzKhUMu<4b=z@h3;1`pH?depm%!E8JsxC_(14B5^tV47QPZz;GnkireG@Bg5cZ8L4F*R&iGlSal*d5n2bo^QYc^g#2T#fH4l9Akjv+-dKf86OFc!9GoLU-iRV0k7Qw$fAe4$wz<7I(0$9#9HH)`yRf|&M{KODJtdV05BKVu+QY+W{?7To1fZvg@0|lu8)=H<cpuYat8#4Jh2DbWQtGQS#V?ep03D;ZXQ>ODoKO@@$T0Yb^KFE<Twr}lv{_QJlQe{nvgT*`;frpEU^S`K3MQt@iYJlb!GU}V|h3O$?|6MCLxLS`>>#x7k<;k=n%dJaYK;$C~q|rJ;^xVM-N#si|O3akpkqo<|C7Afirn_luQHm0>75vaSwQXFT+0oMHFjla71oCT2_N;JKka1z{y3k8B$<1B*2Vt4gQhV67;)dlJzcc5P=O4)S(x66C8$Nvo{K23V>mpm<*v89?AiT`O~c^{=$=mwFW3(EqSo^L*H~iYKHAWq3AN)LkEeju_pEeP22x77WZf~1PHN}%AjP~aRA7OJM+;2oOi{x6rPp^ZfF&k?#Zc56U>SN`RR5ZzAS9fV?cugwB4@}1nZ38zbJe^L+(Q~b!<BsuFpNKXT}cw{8VxuC<#hq(V?foDgCxURFKWJwtDxh+!KJXs8$pjZvumL1=lShKq0l2O<jdPR9Fy=GZg37TUhOPxJqF0%<nOgVR$%dYU0a`{7BEn2n4^=`#1D7%1AU!E5{RTqDeDUT%*+jDeFY1fmIIpHdwsH#uUGCKl@U`I=g6+y-JqNpcOFc4N!)HrXD*DdKLa4u?VXy*1U{;Vajs1uBZ2pDWvlWiVTG`gVs>pI3SzJ)lo#kW<5<L7exf*Ey~G1D#7S6Ty;_$%0z3K3Z!K_^jIa;ZPOaurzFNBu5=z7ay1q2Ju7uw4q(^>4D=bAmMi(3C)DP7x6>vud8?cfC@A_I6OeFc0F|K;e$l*;A%WE8f{(l>2Jp^MkNnJg&)?FKt~3ruUqK@DDx?vl<Np)b(By!Kgp@d=1lgk~Q;iY0f+6Yf5#irucy_X-G6pu{ZCJVHFJ)5jO8HGbXttTTbs1Y~p{I-*%u&j7Z~pxt_z`o|Sp-iR$wJ=80um@qrKIyOny0v`%y9DdLq(IC(pURa^=(NDnk2E#fOoU|-p8`KT-Ars@B($bWF31)ns2&xk4@j*)<0SnU9o)E%W-PNM0(8T$m6#TjbkKaT};BG+V9iu-*Mfw=ur(+I^p_Y<ERR(b}By7;V-Tn5m<}is$Z!jCR6O34?NgxxJZUL8Z;(`&jllCaWbt-^*%du53h`no+Y3gX9XrUJdq1hfEDu|=&5<f3Xk$fFT-?m&GAv%U`4@l%EJQ8;F!e{fnKmZ08*Wopk4h?^`P!C&-X|f+(*vLfd;2Cs*bs1EM2!DA4pfSG5I_>q+iA%&ofb%s5h`_N^+RCD8>(G6O7Tqba+^#+J=Kw;M3ag@ZNuf+G2a#NR1T1=EA$hz)`^Qu9QaN#UeYbHurLE1-UlO0s(NrVJhm=Si!ufbV{|j{Yh}Z8I6&=m5eI>`U<xsX6``ip<s|M#i4|7|L6<yqsR=lXD9vy=QTcX*ZGA@?#{gz*W@kX$Eg%ZSrZ_rWV3my6Jtrp0wfT#lYvWk{Env`odA?F>mwF@y8naf(L3;LF3d~|RMQ&jsO|7z6OqHu*53~^`chP+pvr5phXIohM?_E52ZH2M1g$AS{bS#yFi3?i(Ugcs3Zk1}8@pCQD`rYcSfBFiOWc3v8@E_2h>4RaOU8tS&{B<R;hVeFBOAQt5pukIcC4P%`Z*|^J!274J=#O8jkIdO8-p2hN|%a2hIEt}*G%gvh2(Xm6=E)ek=#P5ZMAIRq=`<6%Dj&)3x#bTO3E_GkG)#`rWu-%jouIlojO8M8}s-f1As^<2fJRWxo!}ek}PA23fsntsAm0SGe9ZGj+L_EM2?kbiITaYK2s$M7K(X10Z>D%fG>CmxNl&4`Rrs-__*qOSs1jiLl>P=^M2Zq7F!%PqFUKs_+o91PxJdqr-i1nRW*Kcr$nPN8QyTjigujcSAFxFV+Ga!qCrs{b^#9kT_33!K;-7_two#8<N4;_&N|>G=CL;tu<I>InQFtJmc4A8a3|lS6e9!l8QJE(L`i&yhMi>9Tc@>e^-?~~N-I+a&B~OZJx&ERg>WE;Uh!Umr67>hGGq-K?l=KlDM<2MFNsshr1+xca8?P%$m;(fUwFwjz?cSzIvKgx&1M|wIPm;z7IU$Uq!TCzG-^m?(>*#jQZh!usrd|OVk(r==zv?duVfDhwxTetoN*Yw)6lJw3NkF+7@K{f?zh6~WGGhMvolZmhEiCpB?-}2yh*m{ugrdIn^EMw_qehbf3mcA%+2HQOq1ZmAY||#-9gOCi+yh3KR1dQBLZ2-#FvGPAW9*lpLf!WO)!%(!_XNV4_v~r=;sTmo7D24pvzWcU=Z5-#Dfe!Gm(iE`>OK6`@pijqj(WQ#9>)%;ycOZct)FfleayyiCB!a#AeJsMMxxpiqeIjnywIfAIRuP#BwV>-ERuqC3?CR1cgQuVrEmo!`^l~fdp+`A2vfa78N!hZhHQ*{{m9AG>|s!Jch|&)bc#l&^GSo5so$IS1b~S(>nGWR9C-exCkDsr_}lq7nJ+U%#@J@jVn{xlS<c&{Ghk(6wiVk*5{Z4I5sRaU=>I4b#2;-L0nr37)%~<dSa@maMvp%lnuQst{b9dAoigAFclMO%$zZeSQ)O2RQ66hREN;g=FcKwGW~`6?ONuUh1SxMwP)}?Z-1OXu_9@OAUWKSgjC*ACVA5i0Vk>QhPh-=sJhAoqQQ4@2im25h(Y9N;RYzog;Rs)F_2%%dVv$X$l!|xABe_O49S0XELEFkJLg_5Vl&B*08FgQqy!>{>U!fjq61;RmQ79%X&@U~Eb1FH206S41yPY*5V#P>$I?1uGwhF+^sA5v6ci~I$rJ_}pnf*n|FJew;Ic`m2a6&h!A1+cpqbfvG1Xm9=|hXr6d#q9LcHnE`z#_`p+doPLmV5L!}I>VcK-j&$(V?A;SyKgfr0)@zW&-LElhiZNhVGkWJP0ScmujVI0o{?TWdd{0c!J$ejvcaO;e2^PY3>yv7gv6TSF`^04FQS=)Dk$C^Eu(U<Li;3R+wWrbxf46q?2Ix+gQlNZ9nY1Ty;mgIW=P9Q~z{6o<j6ZPG#ziQxQRA&UzK2Rx7#EHfW~^G~2zyFal5e3sfl(rpGP8pYXD!+C?o{-F~>v9NfJ-R54r2EMwnfcm7^QaYe6{^5%2O9?@6<bCmd^We#2WYUMuTE4?zMVI9F-$>+nS7upx)-y<tWXNxMJ`em|lAHDH4TQX1_mpK@|Fe~kytcHoUVZ=u%5UGEo!9@>k_ZFp>1EP$baF=d&4Zstzpthg&`?n>oVi)V>*zMSJkqqSMXl!mA>xWq(Yj*xtZ7%y<#vP3G@ANA3s@o@CMbYZ#9k+^heL!PZ7g+OOfTWBBuc9{C`@A0T313ZR5n~MJaR*iO0atjZ9tr(b$|9yOCA|l432Xjc;q5%Aospeq>rx8LaER)D7O^-B`O-P<RasGYKCvplB4da2euF8q0=P%(F%_(@4E;{9+Omry7sMH3p$d`kzH-KIK+}I3AMcCO)1sv6aw@&Sc>u#S?3CbCaXvwzE^1ug;^2q?;w>5YpV5^DRl?RWokmCv@USCMq)md6!-cxP*-BLp9vVmmvNlUON8iuwX)DBbIRO(%IBt(DgBHGF3>2VLC_%>Q`$+DNTZhRAb`;`dgsphn^@(^&jGIsC+G<Auj77plnsQPo^*GJ0QBRw{hP4(oYxr3u72StNeOgse?1Q$9*Iad0wbj!ZUOA~9&>Wo{=@XY3hn;|y#~D%H?M%R*}&nQsR@?rU$iu#NvIY$hYj&9jOYzU_*xy7hCBkZ7sHB~@sOlw!N2D(Gw8;KnIXu45Y#RF1+wT0xFxH3)fBJ`jewQ@fypobem}&gOmv<0X!K=nNR=yf#u1kQr0+q7G>ZyYfv{li$4TqCaa}t;9~duM-EZ{i5E7<j9RaX_St>)6(Yfz^xDZLL7&cfuG8K2mlK-2dh%O>vr>H~hMw>W-M0BWzU3wE!6%qWoFUOEkizx)QSIScjC6k1y0r%qrwU0BbboByE#Y(b3{D~MwB)~yWY5tshNpeg~$HLQtS^ww6L>X<Q$rnB4$Qhl+M2NW3!N4N}XZk~!GUy}m&e?&(MCu25W-{Y*x}kOL&QyrWnN%Eq0KI)o^F21CwlSqSNcJK!e_r|l8bDa)7zVKxO~NuUOe{v4^yV-NBAp%>10v+o2{VNz<Cp{M9fsnicm-GPs=FkEh_#Y81kfwlx!Qo~avnl0iX0yyCiRjkc7zNnU9OLlj|(iMisgvg9_plW-P5Ea5M!=EAu>^c0d3F%=0<ho;L9`(Sxt_rZ^-xyx^~%d0FD?fJPYIT-IzNWV>9Umdg67}v%gg30XcKGPrhoO>rF>s+^LthMnuL1a!!~WHk^}Ak1^CG2(xh)Mri{@d&3W^pW_FxrFLKyho_7q=<TO91P0`Ch&aVyq^JpJw83tJd(*hsWc1)4NlNUefn$zYPRCs^t2CzVzKyXjC+CMaSK=VlV0kazj?oG11=&@BXdBTcDv@gJVH^U2<M^Mj5~qPg>4L3cPXXK~{k&zvpK@R}QE5<ZEQ~BT#N6CWyClhYO0ZjJ%d}#|NOg;BHn#OGASeSKgMu2P!ikzzBDFY2b>axk=s0Z?U9mJeV$$b+CcAD0x5^ljR7_^i%3roZT`E(xr_Z6Q)@Xl238igt>h7f<0Bp0a%LF&Xx$DO4B+_@{UB}$kuo27*by5v5pZNKVTAT`Zq;mjFqW$~Ha4ITgOuE6<SS@=y5+y^}36<twh@-v1=c&J|9*Eb9&fPsp($!i+DZSOWD#uA*ih!)Ax4v*zH0aeOaTIN7bN%6|o`{AzJJB39kW3g@I<DG`%sQO3(E1dM;70zlzlJQxv-~on5Qi9yCs0|OeCfomZbeW=Kd&k~sT2P1?}e2o&<7)@U!f2Zr00>?{wMkVa0>WePh;0Fss7@_d1WoC#VP+4pTawbf$@aO)zP2XU-|d*j(22r)@w}?5#M1Fcg0;Z(8DC+isx9pmii7m<vn<wLx^yNfkUL{n8$vb4$0q`-!L#@ce;}&9ToDd3`4%*KBtJ=>H+6XVGl#qx^z`5ga`Cj-JCWEz~3WII-@QG?d)gRt}dOn_9I=jCW5rhfsTWic2{+2>m*jZ|E54I(2Q!(*i_sl=n8lyiw)Sh@TFU#u@T4vwSEgB^y;DUnk$N@?ww1M|FAVRS_uZg9a-;<0d}Hb8RD`cF-{Ca#E@}c3R=J4PX$vGyJmu}>~yOJW@p^-oI95e2(&X#C)w9hp+ZCl`}5k4qVf97XvWHZCHIA=jGl@4XNn;gr<JK&cr+A?fmboOy)O7?vC$PS#26KE-YIK41;8#(;C7i{+y)GylaBn!q&YqmUO4=dDHwzvkZ<qh^_2AFyQq(5`JA{o7&CMQm)!8cgWVyNsn|8A<sEs(d-g5mbR@Z*_AnvBS6h$=jpu`UZGPd9uTmTFNzDbzx&q2v@i1VX&u%~p4g~WxmDnkYYPpT+s-c64`=uHC#Lz3zXJY|<cd(#28NZ6-l?4zeo}Q=t_s<JBW^`gfYw7Qf4&Sg}Pc=2Q)d-vLTAEBQmLr{xbDl_AT3M@C?MhfV{OY?-3S@J{zuhb~1wL~4?bfvRzeS0$B|6PRP(IBG)@tF?R-np6Ps3B80q=yX#q&(fBNh7<sUVyj+^H`3NH}u&mtR(7`BI0*fxQ=2@S4l8Qgb0vTpQal^eRjiJ;4kiTF*}1=h$0<New~EU3;A{4z`)H2RpMNukPkzcp`h@Z8Z*Oed`z{Q)&|J+T)-<QI|wwpw{vWvs^~ChekTx{!d6u&d5WhNnVB(^QZAx1&(J{?Py6UY6Af0BAPmwPBL~XCzi-wpuitARsPS{i>ng_T#zY}8+FxoPT`Fuh%`nVsPJq5e&}KIJIg#&&w}QuvkGB_zDq-2<#XlMX~)te?%<Ur;0wqjOTZzxhs?!Ua5K$O5Cc2r8)qfsRRq53$RGtyhfCOFMh5>E8G{KSibt}MTnJg8H;X1Ydsp@(Y@xP(XCKmL-r~c%;kl4oK~BIS>NdE!XQ(h5MO&pt#aL@|Vi4JJOkg+LW>t|ecLl$_Kb4p$Nn;(O)eg=IcX8l}+XyI4$VI?wftNdhBQ1AprOMWkc*Oz<k5(Cl_<ZIPfLEzVPc`Cp7B5L-zHk_-$8{9=iLe5SI)YFsvrkg}Fxg#QdfO0(c}P8NI&U@+%X_Xb-+ZbcYE<0=iKm*V%{ZrAtzDcSJO-$VKM5eG2(Y6m`ELxuR;5ur=n<-8t`8#kE8R#JQ1yN30I>waeG9$M9oJzI<4Jb0$_;jah1s2-eK&!x*;%=_67|ZfC@ZZv>E?Ya6mFPu_VG;mw-ME7`(x#9-ij)!&4dQXBx9s9=_<q=eNAZku0#s~pf`S5rASe2LFUUcz}{ia9?vQanWshECo>Kg(U2J?DH{lpqy=Z^Qb%*eG%G`jw5n2}9FRQrCBMG<pxH?!@D4a7oG_|zd?*K27cp`Vv=x1!$8_b#g1+tArJL$b32)!YfS`_oMj>1G!(63>T{2RTW;aiD`YXK^4p^RlkNJZR`CalF@G@Clt0l2~!=t%Li8r~0Qx7Gq&-o+|^P7;n=TsHZnvxn_U|*>|00Fq!dBkxkH{>MT4IzW5kTftV{Vt?ooKZG7tBsp`=kQO{)t28#n>vNE#2dW9oB~7u#2AkAD7ClF<%SU+07Pp}2}sx=6crj`%p`+1;2FiQrH!Ln@B0jp`B;iV>oI}iJ@*8(ua@`sQ?nWtb{Muh2@ky#tt6@a@tMpw<Y9JX>>FRLXv8T}cYqP!V}hlwx|xWZ3=J%3b07z0AM|lCc7A+Cdl1ZbW4QU|RMx%QEk+AsD7@6LJa&hB$o{HugoYpoieErLJ<*8uMYli3{bEHKxT6)0;}c(2_@F|rJocC1`rP0ESik98$ACYb7|lW5;8qz-h&DAaHXPEnej>kX$M=dAs1LUYlA$8GKV!~ksQmi$5`*6od8CTV96*Bk3B}?^q;$UZP0kc5YS`Dr^7`}nWJrrqaS;{JLus2K5f##g7TPXF)N2Xz7NVL-vl!yX3ts#_44Pp2tVY<|6!v>?4zNvRv6wwPCpJR(vF6+#EJ;=L2M?4G<wrdYn}cjKXE(GCn<JA`O4MF=N9oVpQFMs(NyIxP1~~E0Oe&?uCs@=+p5=AahGIm|QEA-UA@fUNqYo83JY~Bk^&8p9f#z54G)jb)ic6fYYN;5Rz=z_Enn2g|N5f}))dDQQ&KI7S-gLoLzwJMney+jQk6l^oXD<ze%?_O-$wt4iplXE~Nw0Uk;&t-f?H5hxXX-`Vq!5RL0)?wfUK1odq67Be1Tj<9(~-megW%I#Y(wCd69+Z(!|D)sG)jp&<)dF0iJuk_lJw+VtcbtMNu~XE&F=L5KqO7K|6mu|teC;8+r>3{4!Hr+Eq-3>iw<QVydegCPYhqV%9zcC^W_H&fzsDXy8i~TmHnp&e9*L3lW47_HTnm#5rpeM%ByyJnA<g#Bl^HW46q>rFRZi<Q$VNF(shFmJgccY_l7OhHh0M0oP8!nd^>;hEJ5YQ_Fc$duO0?L{Z6vavM0-vAf9E+gi(XNLy>Qk4@5|jO%Jf%kXSX3>UJP8SePYZCnEfA+~f!cVM>7tg4<ZZT$?LOwIzUHoSc<URHwO|JmLxnWtv`Y9Sf$-7q!>uNIN2B+@(M=<5IF?a;_e6v$V839)_dCgg!c{*jOEmIhM2e+77#`eK6=)DvAO5+Q*;PAgy<MR6%u)88mwVYayMEqX66fECi>{c7ZFTqf(1OAsqw4TKfrw)`2>@v?hiuoPv>#hot+)l}P674;c!zd=H(m0-ezW@Yofu@N;m7UIpk8IM){br<^CQe=7F=tnG1x^W+_R6&fv}2svU{Tm8mcml59uQmB?E!?kX82;<n#2X-iVPa<zysu%}<^KrkyN$?%%L#;=e_&U;&735KO&=Fmr4EB5RDNY}ZXf&uGjZbOS>59YuJGYwc$Ng2Gs%(|+eNf)f8AzJyXTsMi(P)CtW>aOsu5<HX_j}W=)iD{<SeR8gZqzfL_0i=A4bbAdG3BQOY{jkl=C8FUbPFqW3GB*k*}5vcs4W=K#EX3)k)Xq)V>7(MiT!MO$J_niaL009#fVm#0jD?$VqW;_`AHQuy-$u&&oQh?uRtl;FzE<o4tz3l5XbG5w)4TEjQQS4Jw#|MdambUuNx>4uUyW;b*cH37>94lQ&mj|=l6=h^97v>TlTlc-%7Bfms`Nm+;P(~e>JgMJD(y<#m%56_{1sxe=IAzTFRi(y7CObeXXlZm)Ef7dm<`=BwdIEx9Gtc<p6@mGCbL`R&YX@CSti%uS2uU-@dQ=odNs`MzZN0?-*S)GAl~l;Kgd0tWp|Vizkd0t1@Xe3nS?j1ka~wM?&|Bcnp>DI|#)cG!V6EoaK~M_jZL8VYuaU>}c6{B9qxl5U-{VSq=6Y6{0m{H!@2M=_Se_CPf4Ir+>!L&8t6{OBh2o{OPBiKqXc#Y)Di<$~YaKqW=veSgVz-T)`#*3Lb<&eI+|4O#}y4V|p2VFx2C^@uz81?_z%s@8F!q#5Xd+Cn5>OzFa7hfp)|<Td^TEJ};_Q$1AWeBby;sL5!Nkr_pSkw*9Qu2~o-#307}`atszS0GKcfIor+!2{}YM7C7Y@_%V@Z;^n26usoQJ6i97#N|M10G4Lfugb8%#(DZILcth%95#d+4)z8!Q3Ns#erfUY509IZ+79l1jjT)+lEPY5l!DGqVR&DPTqrfVKFHvBZyef1ypcb6Bf<Ut2+6dR&+P<04bO$<v$ZWm~UTa(@si_BVAou7D4YI0LuMM0G>;SHq4aKorr-0<ke-H9k62E=4O(UlUaD_oP9gf`ssx5?`m6@P`U-leLK|ZH+Ye+arjRt$ztjZ;h4uKlz*<h(j_g5SP!fNLURPu;|gai8i21uj(y@9I#cLm))vk+Q8v={(MVdPr|JYQG3NrhgtJ<w)@qK=)NG_KU8<1&W-MgMxG7p?1TR*%-6cDwr^t&zy5$ys^VM>E|b#8z)WDOK^BEr^URpj1tp_dP~;@lM&F0}8PFtSHy-*n0PvgT4o`Lc<C;Jhoxa_fAF!^a%VV8Q&(O6yIUPFm5*VRu7FBFKUa8V~0+}LW(vfxm<h0gI>_+6sL^%$|ySIaF+RuYpmz5c5QCLNCb{2-?X^seBsIu1s77)9!`6=Z{|LnE+sN^{aN9h!7qIQW$95pSfZm4!8Wg>iP~q08{3jn;lL2KV4m<4rV)!keWM<zEBXtzY?!`50$AuQp_uFa{3*&xpoEfnxaNQu&3RlCZ=*Ffp9Zg6(P?bpJq!E^(z4H$*z>htwz_%4YsNMn$JDkZ2NK>l>aj0%EA-po1UtO(ffNL3mL~;l!*h^LQ)tR3t4F8T6^G3D*RBZTt>-2kk#J(n%a`Lv?LcL3^WU(+YCX|Xpd$Pf1<uHO#e})c;@kYjC!NdJ9Wyp2*Q>9Fl}=GQInxOlg%*I!J9r(ve2uVt(F52c!Y}HqK(XLK&?_LPp^L4%f^(VJ@ITRn1d5J!pVCA8t6ih``m=Fy3r2A?T11ldx||-a9`MHGQo}yaoXn+|ELW9iKT#C2pykMdvu5kw0^usWJb?V3s1xx1+*$ee0^%eFg@8l(!k{F5BY1nQgYWI|4M&|P`j-}l@6SoPUl15RMm6mjLfCk;TfB5!J>WIkH0g(P?i51QPT8~va0jX>zhBO1%zFwtnOF<p{)SGzsIwZ5Ep_j_1)|<*p|%W))R^@O)^Vn`**v@KIZkTr^PuKCgc+BfVs4erkU?+ZW_O)`98>I*TWLxHQ8galXb71VZSzv7#3}1+zTLkCU@~JbwDTmSHwAXJ5;d8*+?*A%?u_EW97sA@3ugbMY*kap>3ybQl})^M6X206TENy54lsS&)RNV4J`Zpo?j<ml;BAwCk|mn8-C<;yE}|8A%%d93QnQ9%68ls-7OjbQq`7$9m_m@HTz2E!XmgQ@D{J?I_X?~4%ulPP4Y;Gq!F&y5pY&zWbhM)o!iSx81UG=TCvOQmdr><9)u`V+u0KPZK}0ChKo!@{)_YcDburYX6=E_iF<-O8VmMyw#*|sPMuFK_*2;D(fl9wXAzs94w@cZ>tWNl-v>uFw#`Co40L}hakOU+iE(cN<dR6-=cfpzi0%tqMqdX{~6v)&G8fT)#qUV^$E>pATFj26GI|1vSIy;{!@Y<Bf=hoTx+Vk#_A|Xnbv`1#^nJhg}^M(=DM&0q)<!>E}`(GFnk`H^3#V*#xId@}8j(qB^_Vf|c;`M>C-Z8hvLflyll>}*^<Gd>wPLe$YIlnWgluY65JTud+9JCr^)F=)>GHz?i@@7qrmnP9}F^l)sWj6h8^df0rR%`T<=ADeCwN+PkXdUo4O~?qzVW4Gd-D(<JBV-tvnwlFH6v-~{E(%Uzz*<l(fnGIo2y~IVCMgbN?l!s<cL8%iU!#4E*-}>QGxv2J@W9s5NG6+_7{$8$W(ycPahv@9f}`KQ7^uD|sO&9ZwG3+x2O`X_+E6;tq#z_+x|nIYXbKs)Fdd=?+BW;@hDeeDM*+@8(`f-3QZh}RWEp*}OGgf>F2#FGKTGk3%#H#@elgwe@d0i;x4T`WB@EtuIxKQ6gqct98L&msl~~0aZu%M;)afi~qw9VRogfbaH}6QzI;7mPYTiT4NsMuu1u)9fs-hP2pHmxJW!146rO}VAD?o@e6V%ZJ@{+Ujoa};bs=}Amo--2>Z4YX`%``z`n1sw^W!t)kxhzvvC6)=Sbl66RzI3mY`6^TL0+u)7xxdB6c3_tNie@=bdqOB>@Gi)~XtiXeP+`8I=&4>5;On*S5-F-Y5d0Mpc>?Ej`#a+&J8AbT1S^dZn0OV-YXo3Ca&vJ=A_`PHffAL7gu;e;34@Esfv5|98PcnU-HR2R!NRa6eqar66z&=iaZN!sc$uv)y>}03u>-DGv?9+Eu)+8Z3!d9wT1W=a1%m}#?yC+KbRGH#0}}DGq<=Q)NTU%HDXf){Yy36LQ$Xp?yPbS98J-BuPIT=iY(3>m_GjKX9qqO9DXWc24>|>qE*EHuQ|#Qjry#lqk#frtzt*`O^TI{a$jP7gFRcWyy1INQ`IwOnar^;L?*vhP;y-n;G9*dHg5DoBL~k2rifZEwre>^$4&cB89YM(_A1wGj;Q}z5QKox%85)wPneF<C2}Z>*SwNzx8>r5=y>SnZjg1l7%8e8v`gaIe%hp7RJd)`o<R$zd04b&y&ZHelWYV1#8&rw08G{gYaB+RyaT|r+Q&NS#!USZCaZA9QDLd6Fp_1F$>M)JR5w%oLsB2AzavcQpULcFyi?yvFU!>@8g6owDwvM?J-t;{zm}<_`B^-*F!}jpZ@&rbLayi{X_osTupBhT^3x+$5fB;ThUj@W6TXC-E2)q%p=QDdp4sMk+J8Yz`yj?w|w1Z^{VR`p+MAPA^);>c4*;Tc}3U}+O&Io5ADP)jU{!-l(YSK6?H?F%INU3oQUnKX)2LuG~2om~tN)bvzKwE@4k;;AYpkpGB22iIkIdO1ujbW?V(6UOYya+mk@#O$Kcz_byuMh@zR{I6^bC`d>#^1N1Eksn|P;lTzVku5hP3b?R9rbZG;VSusa3w2=n>6P%rQ#Sat;0aWm8L4*Q(DOnT}=_*St*e;C!1yVPq0XZt)Gc@i6>WH6IO@7WL*vCfxJB0V+Z>}5#@!W{Sbb%>vaiM<*y^?`cebS7Z4SOQS%Y?3l8ZC%8a`m<IX3I=VMFxDZyvGPiz*I$hQE*09R@&!exT7R?W4lz>$`tTISEf3s}^Kq%joUac3-mR<psuet%7XZJ^!D&>nfsb`q>{STFf7Cb{VAdOvR4vJMMLaL$o<KeWx)^YMc*;ZcgS!5U&x5ie+)0SC4Av-;<c5A3;u*nFxsBR2onG=qsr0PNKJJx`Cm%vKj7`#=83M)R$QDX8o8h5dKfzHV*$4$RtH3HlF6qx%?Riah07)ry(LDg#}49NiALV#S+eN_&+yNhcmP!joY=mot7hbS#j8?V^Cp<7t*oGuM(+{VGSik65a?Z|b;CXqB&<W%J${x?O=l;xw2HnUv?CVJr`(Ppy?XnjQ~z1D~ptdLPsl1-V=rg^~dS4e<*IHFx~DM>jpo<XZ}W4o4E3p;I<e1ZRkVpSQ;TXdlIVpwB~T@z3e}9EjYE*e>0}x^@rq64ox>BIeX?5Mw#*>UvW6-+Z;8FB=a|m?I*vd$Cd;(kVl*fzEqDUF(QF8HJOx+61ua9_wT~_hUT9X{dXA`48nM`Ya1`?&On$^@3_DNFv(4`)@*Qq}1@?rTL)_KqYmj6XA!zTZ8~5({WB0Y>@26fJ7+p{EU{_C97aA0y5W}sONm?F@b%LTwyPeK=_&hgoVSbSYS~cM!{eMz!aBnf%R>xX-p9-Xt++NSO>FJ+yiE`;mMoFIs~joFpF+)u`YHwdlktzr+EPaZ-DRB188H%2>oSu-0$$hG0}BzdJHSjygP~RIxsYro%ysBYiimUmgJK~+}#FNcH_YmeSvB6^ca>@n0RZnU?3=rbS6VqybnkEormgfcm}dgSvtlZSfwS68_K9s(-PQGxGX0ZLB-?>%vfM!Wn!(29(;@QE_aeHOcoFflovWI+P6Qk&TsXNnI>`O9N9Rlu>I-c0?fYQ><;@`uM1~tGCPcZ@bjd2U_l@!KhPG!n&-uJ=BsO~)&zqbGIR!)ChDF<5E5;sO01E4tmpG2nKBP^7d*|9!gYJqFVb&U*tb?1V{Z;K68|{I$UMkqo(MUS1y4IbW>fE~NTakP2C_MHqBt30`tZTZdso=-|MJI}3TWFK@?89k0}Q}$4&K!EP#wHn{Kcpr82SLhcuvBl=P~6sde`^n7d6Y{568p3FnZBZj!+Sg1}&L_H1<m1q%ZxpP_|nfC*Hifdh|$79-Y?{;na;?v<fzm%!z&kfbz1vY5{cY(2*N@Ue}I4dmeB*A&pb4j~X)y9H|23J7>5WgP}|~iR1Psqs`94_jbODo_na>;N!ooJGmDXdBZkt9V&;Rn5TO)IU)&k=s$5`)-xZ#q}lu2fK~Qj`Ib^e{-Nd-9AZyh2A3!~8x?#{Y&wnvr$DG;;4=@T>y0?~j!_s@+9)JY)hy@ta@-?bkO`3o#K#*57m;5;CZ-wTCn02M+()$!$VV4rfCDLKUY08ieHp|2K~~H!o*Ts7^=>?>a|n%MSg{qEit%n?4TkRIrEiR(cUjF8vhtQX$93SYsZVMf9cN5!2nC!H5IKoTX6QNtjc$BO&5tYVJR~zbq7wFJ=Fzy_=JY!VEu4Z>v6%^J0dOX#S$`eDfR?~}?#IZ{wk;#a1&h3BQ4b-W;NqCs(ym|IOyxoqYcMngHQ6le-_|Q0vTB%if)+{YV*MZad4rpv)LI(NpK54_+~Mr(4$frG&Oyi6L>%Jd=su2e>Ebq7W(ig(<g>U;u?P*MC1DDEP|y{u<j~p`w%MdL@{<1MB<mbDP{`ZCpjSZVchzZoYgGK>V-94>wc;d$@}z-!Bzli4vXZFrqUVGR$DnH;V`qJGTh0S=3{Z5ahpE<WI(o9$frfTue8=%a02kNbZK=<k>HGYGzWT|8IpM+)01n(9x{NIrWhNORS@2(hrLvBtt_>E+o#6^g5fhio->fqS-&WSDmZm04dL}*-{>KJydf>egU|8+?&d3sZZodN76dXF!1_64Ku%)JdKIw9QI7>fJ3Ubbe@7kvj*YMddeM9N3{Z$fDQ&L5a2;J#NEH^ZdY{`rxcAH9K-eFI77g&e}td=!{m@8<B5hAzGhU*!N1?8sAEVh7Hd~u6!C|nT0=r=L5kVcXUP~Nl#<i|wbYfvPxMesw98<$jA=;M(s@gDm9Nn)4-qVv}6v+{`{N_I@r!c1ff98rzb2^!Ow9#TZbcEu5KuN@5)y~N5s(;R}B)?+vX*&>@OGC!RKDsg{NQL^#)?um%=Fk$_|<w%V(>xT@dLJ9J&76TmtEZW$BJf`yQ)P;rVeo)oGa>=-3h@~F$Jv^iNg<4)4k^&zs6l&Ch*7(qbFK&=T>~8;5Z$kxGiK<t;E~C3_)#K>ZToBrSHViFtNASHR$o~YSlasFPdXiVwfOkR02KJ0$v<|&4$51D2TB}DK>~=WWwH{!1(`t{La#NDZom-P0*v5~Fdh~tub%H=U)DrTZPATwpHPVSoV#VL{9~fIK9^8GhaW5<jcTn|IHO0;FeAbsdNHYzWCIuhu?syxT!2=wsuA91Ifc#=aZA4Z^DJZkwcvd0p*Xc>Zk1xct@hi8-do{t2%D0~z5YKtg@3zgM?$LgKXhNYjqJ2L7RVNH|s2e3-@K@=;KQ6{OolB$1RTIi%B!$S{@UY2V2XGfvfw8)=V!vULttbJL$4=6SQSnJ)Hk{K>G4|=2IDS}QHpR7cfN5~tRM6I-&jkR7M8X0xf~$Y6ED8S<rVmN7c24#oK-L92&~p7>Z|x0bA~kuju7MojS;B7gvSg+Lt<{k^ALOMM<q@Pl_<N|Lu$%3Uq_2s%Tj~s*BGoPv&>#$(ey@fB>ca4vp@AXw17;QY8ZTI%aNbYns(n@Sod{PYVB9V+`>tsFm<MXb1Y$UR95mQ)cI<kh2-sL^iDzq6RSoN#RbngYLhSAUOI05tTf|{Cd_xXda5%l}TI3~X$5L3ATd6kqXe>!|x#RA^=p7iFEJJg903{ol2yjhOLc?G_Ph4<oP#Jt0N=-YgU}FPGIKa{i%?`X3z^jKWl@8lTPBHB~ASWneMeSZBg43rwlKNY39@n~-C1^36g|6Gw1E&dpv=x9b|KX-Hq^To27{w$w5yunkh&Y^Td6}k4RKrU>`fC^teK64jn86GY0T}poo$5LOJ`beTpNa_@mFdR>wPFI7qLQ;L(1bx)AUXu82y+lF6>GpUo8YjNZYzj(EXxy4{g<oa<nkb3>a#pZQ4>)fY`(>#jSCPz?N{<Z!}D|NvoAtxE~kQrJPd}jmks>f#>!$y#I2Q&f~l{$jyv=5E$t0MLA&Mj$S%Ocl%zmE5Z;B%20Sndr*?ydLvgpmVq<MN9I*+LaTS_@x<?2meh{yA_NLf4kJA8sl=Xakh1%RQ=qBE~5<*O7He7I1p{jEwp;X;h#$`WH9yLPfbrB2_IEtbHzH_@wHQiu((XMTa2kvWI2mQ)NK0dHuyAtyM)6Y8-G7`_V>y{DpZ}=1L;exWN@gE?jEBA*NlSZ*de^Vr-v_LEValQHJn2+vyg7JW%&1q~n+ECeQ*l*M2rUd%R!}7X4l>NvOvO?dSHh5qn2ryj7s_AY*7ULEL)TgHv0v!}_L|VNk_vWXsp{bL5)`-hBybN2-8X0t|qK;)6Isv0&8uYF97C{=b>$NYpPcUSb#`bfqIpPu#5C{VCTND=L2PQ<nq#35k(?(Joc}pw3H)tO*UQPl26qZRxOtvt#WlW=#B)pXEw*XG({wt>y){fc|-2?kCoD`m#e<L7EeBp}N-Gc!=&i~~SIo<PlA|HkKgy$(9YB;^grcadD?R!E!BMHzLH3j)7IfwOr4-boAuVsSw918bxE%#?HBAQmMDr<CWE2*+3eI32u%nN^nO%_|1sQFY{FUY>RL-MUjCnZcy$^C3~7b`T&xAr!8u(`hm=21hxFYk6u!Gf&lozB|rDYz4#akpnQUMAJmf#zr*c~%`OV>32~0&O5LB*_6d)WQwZ(4-Q=0r&6>#uz0x`1)7(2u#lzyM;#my3!qxasuDpQk}Bel=yXH(!kM7sl(4MD!4x>vS*D@fu$l@{1rJM9LTnXOuJK^8cmNLK@nq%VoRjX{>kV@!dxvM7xLrPyrI=UhyqwD(z|Y5gEw$mEU1FyrbUTxE*Wu@ft+ONWuDw7Ddb~pg6fr6D<p;RVCy0Ynu5U;?VZQ2+21`-HGZT7zOGhtk6|Md<N?blyflVO$bTf*<HJyso~`vNn9C}E)N-_{4H%kSP9TNa^~)qgXVWdJZW82>5sT{20uTr^hR61v*qOql{wsrS_`ocO*K?N7#RrAh7$j!`I*(i%N#Kw;Z7|F*!<^E?UJgh95o7%AWU6(<P4Sx=I=@8>Dt+y3!`;>f`tDj+iNs<6n6`MJMfEBwmsa-X3T~MQ2@Ys|3^Qy9=Do22mI0yxt(!V@R-~}h_)2a#lBbOZ9f6N_ARNd+9qv@-yv>_aM*5%ufj*wWmxiSodL15+wUw+xA54Hym#B`(-Lre1-2Fptz`Y~q15~CqnTRc=<N&l55#cT8?9-t)A?%Pl3Rv9WC{lJPn~)ZH8Gh)YAdyNX6epRer{B(c>(pYV(%V)W<%!M5mDoP)FyQ{npQya3M>%Eu_Qw{)W&Z1LuyYyz&ienP)FY=+&NOv8DN`p$>NG-HI)nr`0^FnGDp~e9$tnsUL4?8*c@9{ch%eU3|CLmBK2+pdR;~}eJ~<I#h57%ON{nCr`=HK?MB*bQXp!Lsiox})`q500Yrcj6t)MeSr4mc)tII3;ovuat&D!hr_J75o`Y)t>+E}!|cy`uV=i?TxKi)540L}f%61Bq5i<vl{D(r0TWWC~a;odrf4NfAu30$~yF@uJ-W}=ijJS^a$ab4*^67T?N1Jr*B(m{$FLJ~;e;k>06-e9}vPy<D&Ocxl0MzBN~c2xYMy>Q_$xQ?4L&HRxp%9&#dP*sCNBi;>e%LOw66ebV2YNW7$Zp@H@ikAA#@Ie2T{7SEO#`pMhU-dcV^sBbL&+!>oR!J$XU%zL3(niksC_Y$UDx+@9nZZ}al|jEV8vV?_2l-9kye%zQ=$)JsTs_>st}J3wYBw?*8uiY{SK@iQMkqBdDg9lxXHY6J3d64|h8_C(ZtG`npDMIfhIVH8(yfKEd>O0w_B|7sGLIrW;!0SdB|n_XLaV-KaizY`v6XY3VwN#S$+44CIx{tMW&FOBXymXG1u{p1gu>1%_<k}g&=X-w_0)>8L`0R}v)Ib2=gUkuAo4^|Of-f9J=sKw+9LP5L|ZH7DQ0?(9fZFXA<pUNaJuVzoSaG42p^s<O=`dBZajzGc<elGGSVtaa4OU!z0#L+XYgW@Gn7}JQKVSZ|22VtavbW-D-)Xd#!KQxwOyi{Pj={#q+(KXH<{W;rk5|qs=Lm|h||(!A=-O3ngfKM)?TcbV%EU95+;u^{sX3gkqzv)<fRW~eg9fphY&6SqHRraU?B*#d4nw|%Zwq#$8bSwP`dfkJDrZb)4R4(UKNdn${>%~FIm4n#-*^rVy!=^Ji0G>Dk(G#N}w($03fqP%Kt8)EZak9^CeD+k*&<qC?<nWXrY6Q9fDPrPXE7LK6x*(wwswT6+~{7APD3jARHkfQwW7r@*(>;2=?e+Ek$FN-SbB!){0@N2db(qMpFSW%8p<Fg!nj>X)P;}V*79`;&fL*-Cp;7dcC%Vi#m7QIO1P*;``Mj6@h>RDLd(K@5q?jRCg^bHuc&x3ATYyL&9ccL)*iLCmYg4BEiYo{P(x!-dZS!S_7fO#DWDDA&{`>=HW8eOlSwfwa|ZR<f9Do<{*jkiWVuj7A)*(;lQDVY09qU>EB0;nEdr~8nV{XaF&-w0%~`0I)=LnEQ~MR(88D)+|e&7>O?EinsOYlU{=%#FCwN0N5Nkyjo1JDXzPs8Zr%ybrha`qv4`{Rv9Z1nlt%g<JE?Ws_WnE3RMz_<_0n=m-_F1EZ3n|W=e&}!EHd%I8@L&JGwOv@Ua-3C>w4amg)<x{^YD(|bU90=*PNMGhK2T1K3de}{ora@qJFQB1uV=8czAShfMgIjHJU*<{gz0ik=e?k5><&39?q3411gYuOq`d`FY@vPUNEoZC`Ul+)lwKSUe$$Rl#qNxld}DyIOZO4&Iso-!ue5i_-w4Is?yX4x~*GPGX#djn^a;@*|F@eABK6?hk|*TOPG&T=*1J|XymbVRv~bMorvOFiSbOfuS_OuLfDNl4`x*<l$n{2xa4RQWgc<bJ{Rfq-rri^tn;tO%dclG1p(pl0pjqq(qc;E*ZNn+K^#yY)?hZZNwcC8=QcND)u+X8YWpr?-@zomxiG!+Ii1dX$~7;J{fC{-B<WnvVbaQ<Qc6chD5rxbg|<HA{Qrn_@M6=1J!;dBNT!dHJ5?eod5M828Kp&uQEl}Aqp>L|DQ}vp6b>smbn=6pPM%8dol9F9V#$@gR61LVFIa^Sw1@?PsPvzhmRCxz;+JfdP7L-slrf=<>1_6d{oi}}@^Xh@r)3KB=p{sJ<R!0kNHAJ&AE?ms;%WKqG1}b10R}B%y?970c$1f`y<@v;TDz#NjJX7x8K@)~d*ucc38O#&7#fcV#NmK277eF~9Owt6p-9%rjzq+OAsQNDIS6K?G0qTV1O|jeFbEO=jDX~7t#oyG{$ZPZUKEMJVw&*WQ5G5Q1XTvxA;gr?@{5fnVv#(O-=2|FJhCcA*hSJBiO<=%T_mf&1bP&JFhM(!TUU^vwx)}JkGz!pqm;C3l}kaL_VklpsC+6|i2A#U0GNGY!7~o1lyW+e{#Z?kl#RAPfQf<dv?rKUkN!VtxDp^Qto;7wm;Fn(AX3|wjwC+&@2dNyL0pLUL07h+bx_5I90#Uabes&t1`=1CJNgbX$-TJ|1fdG&=H}5!3Qx*GDRIUb_K)JK$$wHV_)^5Ptydbtw((Ii^9<$A!m-bGa90I|V;*}%q(92rLvWv)iP@OCpmI!tNr*-(z`Quo*Te}meXvKsk};H6nFRMQ=-~gm2(6vmg%JH<a)t4M*T7u~!G4l!{1ugW`@U)T5^kwv<>%-O&jQ2AiJ5K*-n$0?rEkQ_FE&o%9JR;L5@cZ%y(Zuc8)mH)Q*me9M0C~8M;{!=JtE3-R;VP`u*I}=A-^Z~LLw<$9vuK}nEtr7A<gb-{FoH5N&gacan3vC$Wy3elr)ubr6jEX{fk?pd>mM;8@6J^7#N#Y<HkJ$S|jm-F|RnC{hQ5vz{-}cqjhsUT}QqrZ~yiUFPWF?Jgr;ME`jC4tEQdgugIrlkyh_>pwYh}i88Vbz#{6xPUT$W(9s5y7d*F;ou=iZz99gJrx)BJpvOpUaoEK@F(rEnS0kfoRJEA3O-(=lOHIBb-mIvF1ycDs0!9azd(XQ|drk6ZXR!hPFkyXh?MkO__v!vH^Fu$M4uiL>^p<GS)<l?UvWrIahF4{IL0TiK@sMi)!W)SI(;)59Sjh*VDAE)K^v)uN$#Qp0NK~uz#t83P_1))R)L*o&svNx<?Dz5oksyV`vV2t<h5?Z=9J@VqcHZG#br#VKMRmRz5y!O{AY@j2vhW%>74hwIs%+OB$$H^i{9I}|#ylcGFgi-@^Dsu(de|)4XX5Pg#GS%_l_2*N6c($w(r^{VPE+SeSqVKo$>pVk691%;(AHE@mo(%_ZcmhVy1+Jq;?Su+N(^?Q`=A}f=xGD*HiRf-#H2uwZ3@8ytiZVM4pL~$*&Oe(SsE<L$Xe?8Vc=gHWYWS=Ac7skFtRQ+;}zHew>+6yBA4n^d^T2F0H|*ctk3-0nO_`aL*@((`X^d+HKZaz%o*w@IK|J#s_kyUOaTbGF5)236b*n6=~>oTB$l`6968pe7Uc0uiKF<V-y>^kz@NJ*emF_-NJ@!r8MksyQGEA|0%Lsi^=l~fP;6?7P~3i%ho0m9@F4bOkmfpESNw)#jfmK;6&kFzDUlhp0es9JO0ZF|;sGlJyipZWPH|^*&7rAVAuJfDt_3TM0}&;@w6yA@>t|qcvGgiyp|z$`RT_l;t%7r{6B~QfWe0wYUcrMPPMbsW)ZQmE<N1Y8V2ja!DzGdFliY9i4)v~l*fol70;t!;W;DMrXo)yArMCrG%>W3jltOU{d+ScDInb(;e8q;YdUp?;mg~W`66H<8YP3-tJW`65@5>82<kc^VtVB*dm>!15t($p3pQfVjFj!w7zm5~*06*8-wAhXd4cwigA!hymsOFiAKIalJKj2srWRsHgEa6#wHQqh(X-N#Jvevvc9%<*lH3Gg;rffVrX-f|D#f&??1nRkIx80V;*By=yM-fk+BiFx7l*;LgnBfG}e>n3Wz)|m=&;Mm5ipQp5ts-xvB#9cW*$0i^nr8TMzE6y-Mqb5s$iKiYNHDOYyf#5iKQ!)3Clu{jB+i$RnLn0h1fV}V#kpGalAx6&4g#xCV+oyBW`ijgQ6bzGWyau-SSH{COM@+xuO+Fs5}OSpRno|$Cgs_LNs(OYwUi8Cq$iqD_Ab<GtSFnihJ<P~87#vGO4a^8z{uUDFm38!uzYob?24-0q}>ZGljG)64os@t%&0FrYl4-9seokoqR`zX1g}NmYkKV~6fQ6Zn~h_9=a7vCAa0C@v;|LN$u27QIB8#`Fahbi3$R<<i>X*I4?e897Id0&EPGL*vdNHh3ps-VgzoOPivH9MjDeyNZ7FE<DqT@a19itQmS-P~s!y5KsND7WCs(0$V3O*8C*=pwsD%XZpwxX!|K}?)t|k!~3H$GnSzF+PcMO7$0R{AU5wQSZ_6&_rHhPhQ(?|pA_mdwWAuvH){hc<uzH^L7av_rF?Q+*=`{5kRkn79WjY)rfa6??#hpgNUdg)S3cDg||ptaP3U+5p=a|@FZ=o8H5gGXNbZpxG<pYb9mhL%T$`tn&nRbY{pBn5i{%lNSgPH#B`!;K<xJnIO-q!DE7^b6zCZi!X5H(ak^&gdsfblMd`)iJWbo;WqwO$VbO%7WCyxKSEm=%}ymDO!2j&ufIr1s<F&L*gN2UOx`Or6wf~5+X0M=Pgn`z#w%B(48V4szT+^x*uT^pi*J;2v8{_sM2kQ1&s7Ex&2xYk3rucLSl8_U*6@;Qa}CW<V%#tAR5RP>Qm89ZY2q)I6XOWgA;#^sQvh&sgM|erq3E9)^Rozp=%Uq1s}{?Z{c||^2``xtg0RI`vpz=%G*@8`9sECkZI+w-~2;+WY|d!b6~@qQ=(i<3)x=C%IrhXD+iMTOUywHXkDhb&)eyF;=G9yJ@tJSRdu*=Xe6gx89t=<^L0&VdMH3~F%}e^QOE2U8fk!Ys8B!9{wAGzDL9T1FAx$nP6<9ABq~y3jt8<2Qu7I1HYDiQ@Wg8b&yH5dL<Lm;B~8j-0<Bl^OpXI38E2C#1QU|jhl*H_aP(9%fXy-k{ZTLJ)zw+W?qpOf^xitNDrU_Wx5ays;1j#XryCc0h^+`|s5tBHyu5#8YSonrf=x<82hs^?xofksY@C0J3xr%YZ1^C|#w*o!-eLeDDt0b~KmVrVN1a}L-8N7_!POcF`WaiiRE#nRF#X9CB6#}Y77S@muv?P1=rz-oU6<z!w7_8lAy~Ynl*p?O`5U?P4mQxIN2|z-Q$)~C`=GDycnj%@6<ol1r_X9|RUm#BLY}Lau!8&mUcqkvD^N7uj5W=f3`A3~yj_EaoWb4++;q@NXXe}7aevp#L05u@NKq;bTD`*%chEP6$m>36Igt`f4<gHfRM+<oY+y&_e)B60M`7T_XQY4jb{!5{jw0WE@~w*bn;6Zx^g}$_))9zuejZ}~*0m6#AB`D9Y^vmfKo;d|%y|?GkUX(wGj+Z(9Q?UEvNjx@nXe*M{FFsi7{;Wv`_59?>ZYJ&iyB;G3YOkQ$8Mul2cnXV7(_q&pAV|6N;9XuqE=yyFh2nOPo(w(9OFPQq4Ctgz|TKLU>#RoLlL7tG_`7WJFtx%ozr3L#Q$9cx4*5VLJ5v-kbWf$8I1Q!<7#2SJQCy<qS&~WHPKE9w>t=!)t8v;ItaojDMI_#w$-0LM>aMZ(}XDmeSp77_?9xLddb*6g*)!od>m0K5lM-z6r(f_m3GI$T0yD<Wnev{)PZ<oECu;K-vCO3+u+<VJX_VVNR5RNQjI*WYNc&E1vBJHFq>%lz&BxFBS*as6H-7405$~*>p&96@=>=q@4a`Qn$erI15S$}MCpB0dNqsIXBu9(vGAiu`x>nmBB?*5G4HTE2WTk1yl6vBME|w7m;PP0L|+We0_6xcN40a^!YBIxGXRR~?>|V;n%fa1UA~c3vs46t4{s`Xpe{j-U|A3mz~T6fH6mdQOVtxemD&kO?ZDtsa`2^~cRsOma<zu@Zv}#ovUv%20R5AwYA;FQWGx`O`~F|9esv^g?yC{`iNa1t{j_%G)`$l5D{4Gdk0gH(QYG6%k5l|v?Cp!~_RIpH0mbaw-7iUihkrDO9&NH@rh1CkJ3zpAGf2svLhKa?8evyFiQgn_^GvQP^qq&Cy<5-jCY9Sy6}t_3@DBC^Mq-kpQQ0~Jf0cfaf3S?tRQ+zx=n-G;LAETHVY$QDq}$ewZ#jMYLkuU;Na(ckflUW89?>!WGC@d1d>TmSR?&xFJgLC5M=fv=yX!9_T*7gfi`lN~Nr~sQyI~s2$q43arOF0yHhJ{FlhGU@kg$JFocVU4C~$yqEFW;N`j3gd+7V*5aG>ek(Iet`l|jx|qjJ1uZ$_k|Jau+)jm_R&n(e1ncb-7pnEdI^?SKkjU?$lEY=9TOX#%mXbE}SOg>vbIDV_33T~S!JN=(J`zJhz=Lx(A}jo4mkhHuvyJK8EzufAGQLmH_gboHn$T1Fx8*~rkjkRV}<lYLoN^=R%u!2<mI4~`ECq5AH;o%l73u+@V9x4kvMo@n+@onJ(oSB{0tChZd8KcipMi`KwMTu!RkpFJcY(9fBAxH&g?ss;o}SPx9eE}8NQQHbFLli2S#jMF0I<Rj394EQn=bsL^|HPysWT%?>MSr;t<jdH9vFOMmi6)LiD7rr1O8)>D7w#hqEtxp>{IldRE7l$5TJw%<x;(CUNp*gD@a`gt0Ou$>@2$CMFo&7w}g<_yi*5eQY_<SM=e2EgUbZSbeBZZ|kC3tTni#gne<G(aW2bbAlW7ZK~P&nL=vhz9jYlI!fn}^jnE}ord(wjnbcRBP(1fdJbJzNH;rY8)|eNiLBvbHm<(HVcaTRz~n5!IOCGOY>ftOm+QdMvsXeh{!t*I7-iX8%_&MA!{c01zp6(2PgADF>)O?6e;z{k<Nu>;IOS1M*kL5%1;WLCDkT?_re3Pw80x2<sXl2n%h{ZG1j2>2<ldLUm`F{We<`Yv_2{1FtbZWyAuiw;|vNy>hz9L=OKh(4`x3e&uVkpF+{#R$3Nj6GG2=Yrt<?c?qy3D3X@}>S`Mxa-tRBcA1d4UqEkBS~)MkcBD65ks4$M?8J5b;8af5;|RDkYmm7_8ybc|XTBEBUKAtXpgv;hihb*^$INIJG)-5Gd=*y~$pF2e81Xlliq#B>D+8bb08I`JE4;Ma8c(iHRvx|H*i6qK{s3ztk<FX2Z`MMMD6BZJqG)~$C2_IPI{I0fOTe4s=j@uWRtV9wHvw?_bFSyQX^I~=QxCE@>p(k`M0S8~$ZudiaqJIpNKO?{QA4$X{!ig8&=_jC*;2HtImQaXtDi}n*6A|7oqR-aeqM)4_OG-b^$*q~fX?f9nbaH#U^MBez=IUR`8b_~7CK%Lkab6d>D^8#d#CQjH2JoH8=vw@!Cd8|g;WjCsd-}iunb(l*@WN?6MI(vpxFn}<Zrd2)2F1~9i|%8r*KR=sN>DtPyo=2@qE$&+dv2{-l}T4>R{d6YH<HFw_+=@ksYz`Sdi<eY(j<Q6sPwhT<6~0p-R6D7DYr1nutb3L`mJ6%Xg)=C~l2A**z~Q8|Q;z{u*S<0;P06JLP*)83?)6V6?Q3Mctq!OVv|P^$Z5@_NK<|Ni?&VOT;lGb(LPUC8@n#B22r1!jN^rFbjK89*|NSF(dgJVEp?P<R|sExLA06K!AbU)CNH5h=@-cxCn7FGT3D0W<Fbjbke@PO?RW_+=nMMiYQdCzi}V^3Oxa!wlTqZhByW^4e#Z#81~H_OXVA<)rGGeB?w8AVMaw!#+!g1D#r1PKD_#<+`{UFj3#@(Py{VtB@ek1C_*<7MG5(?ZL0~@0oojHt{0m512m#F3?Cb3*^9E{V$|o9srXcxhF8LY8-~_8mh_7(a**orppY<w|Fa5_hjgy!tu~iT!j=Vw*+XA6T)5GOV5qR9^}`hA9SOnwT9jGv=3=<JEd+6T#^tNOo7Fjw9`Q#+pZH1b-hUg3E2T)a0K6$UWK`k619f9@L9e6xRBK$(?68d~7verDikx+l-$ukBKWz`mv4AJ~!1Klq3;0NkD3ul2t{*ao5MGZQog&#CcObK3zmWUKk=Hyjr-Xu#%&1V3d^L>0upUB>!5jjM%Qvn_h*>>E;ahlTxE<`0F|S+PZ#nV^^k?8`4GU%_6`ZK3(laSQ*Le8FE`S(dnmAi0zSxfq1w}#xBFl{GDBh|=7mk^Pc!>`ix?9bUc@GIFTiCgT*%Ld(W${ULO)Bn$HcI!RE5d4xi#AAeDHUD@+$XF)wSEl%-lO@K_Pv)HM<vK`?Oj$#!E$z9u1R~JlcxfY?Uipvte}k*Zr9Clw=rHwR<N~ag*^zZI3)f;q$n=R)0`8rc!Y=BtMD8p=Y?oQ@VjDKh#5~5olhIk;=tg)(ol&LQO4~?*Yj$9(Edt~^?xV0LLIo?kJjs9NssLeaF_UjBT!U<H>pZJTq1p`LiA5H7JWCWPZ$NSbKKhf=!-<c&gWxk&<z_#!0J!~$&9?Qu6}E$t_g)xAV>H;cZP4@5{FUVXR>Vc+^oNBk*oqFmE<Pl=i$<A4<GBz*|h=h$lvPJdTXop#fBD5R_7C~5mnC7;%tWr4L$f^Pr|_ykVBDpva!hg)m($j2;B`cqiJo#GbnglX>~D3<=Bd4z@jRFUzl+f2m|jM<tqvy;hF&C%tT2QERv`z=Tq0Bd@L-nzpM_T-Ov(z%)9V<J@;&{{z7c_HN0x$0eOqr7rdKZ*R_z_X<{1Csl{FD@bu<Tcnh#t{Cs0++Bqz0_3}FJoTEJy!qPK9MW~-0svbYJ%}B*ihY?8K*^io~Nz-QH>mnBUnN-Ny_;!W8jp{ZgdaPW_Y?PBKw4cVT!3NrwIKv@BpB2XNG(sg^0__jB{!Ol(5eEiBQBejh<MDDRFz4QJQYTZIzAFc|a>%639!3|ms=DSq{m5$*H{3lfc)gN|e}<lu_bO8nabb>N=8b#7+%&K335aEp8)8vcd|XeOho@BcPX9F<CVLD`{ew6}@cyavUu4r=fYVS2O4KoK`i_#>mv%;=LC(#qi(~6C`rddJm$TA_;@JV>NzJeQ-<J@EFY;WM7bpBy5y#4H0BDVZh?D?S{@|)iXb~5Q(h!Wyo8h64eCgF(d=%vHp(ecvNugBc?3nw0jx2>nDj8^55sU~yL=`<*ogIwbo0y?mOeM{}ktocdv1&{5O}Za1&a*Z4<bbF~vw5cnT=e|K*pWea1i&%JP&g0KJ)+s6e?qiK46rf}ZKmPhSYreL@ZKY<iyntGh-;YbOstFk+n?0zZVw(S7DcRugD@f7J9h*UrMt<Ej9XgbVG96t4kak5Lzac{#UV{oRu5BZ#>_dt6Lk3WM{Fm{3J6i0#VyAk&O)k=%lqLBG0e|{Tg|^Pb<!g+zS3ec@jw@{bqgr?ePz-?c33i)W6-v*oS2TG&Bm(O5DrC0LS)TUcc#;*avyOHi_#g^9W!5-HAWjP7t2WYIcUXs%kZ_zGQwnuDkp&wt@)?27v=bZ?TW_>zHkv`b*>LK4MTYhJWXxDrJ#jTVV0c18?}faTS-JpDR$jQD5iq!ZTNsexm3{~!6SuumKaFiJC?^*0kVk<ezhZG$!)6J6TJhcN<7y^QHZ*RT}f!nWUC9!a?t9$xif!{8_ZRYDj-uKfrnT2sLp$C<bnG%jQMxf5>h=IHP?>?UceB73WYwSOVFrAfx{9?n$bf-qO$WAPJHb%vHv?SC-2H!u|>l1HPx@u5WY^?kO8N`{1MKsl<ZU^BZUP7EQzglF~hXjD&fS}r~ae@Z0BOEArhLD{|gGTI<y?kk}+6dtI!!C>Vl<%aN<Dd@_>65bUCQf1KUPn<d*!^cLM~H8UmoPu5jb6le*UQF}p_jHu9w_CF34WO&QZKGjWC_>@Ib5wy*jO2(bv-vR4k0Km1r6bRHVd7u{s9pe-PO#Ps|*-g-aPZX3>|#%2q7?({^U7%0Z0kz(f3hBaP)XTZzt=fKPGT8?<2Bt#Eap5pfFqlXHM*w=ZpKhmKmz}H++LsuL-WLEp$_IO&ud*Iv$Wc|%<c_Ud}HTd==us@&V?y7iu#nXkw$>vt`9$4G5^3m<cr%fu)J7_hs<?M(KZg!Lo%-t|5O2$kI0y&L$7p!0GQGompX@FF=LIKo8({fXAZ?@h4C6X;ZPi$5~d_jV?T~KYGoOB><jkDKkPn-f*KUND6fS9d---;T7uEIx{&<DV-I)@&)>2WhIZ+X4hl+9ZvdSrBFH1dPh&C%=l0gXkHa2fOoQb#yJFB}Qu05P6~=$VuY(3kNC7-S|;!;AF1z0OC{n)yLb?0$(09hjNGwX$Rk>PFzlJGtKO2pD5jvuv-fAD2?BY9!Ke&|y~ed&t*q_H#WZFhA8TaD?FEbZ&G<`j&a?So9YP?*OF((fiQWg<&J@tiquAK^SC~P&tY%0gs*RgQkipo`a0gKd^;<9XojR08>h?Z=9KJ_~fMI8Nee%EKqHCY@=Zz*cLOv0N!&+Zp9`Yqq`@~IF=|8uAp1^*&=vckPsfT-I@VLXe#!SbO?RQu3C+@ILMoW72_MU&S1Wen*tw7oS9^fwzFF^9Y)=1r~VZ&^nq=UJ(rc8N)SHRM?|HZ&w7bIIs1GNx0RBiW3_mYG0g;QWw!<{Yb^*m-gQ#F!4Z^%(-R%S&iYOE$@B8^)_hr#kBV&C3;+9<zICTn)^ez*@Y_Wug`HJwVl*6MEx7FuDyBg}e!EM1K8AvKHrJhpjXB(T`lI|Mt}<`i<QY(V{6y?w`{eN{sPK!e4a&NH1Ketx<<%58$H<dKwxnw;J|qn$(=Y6$dKGr{^@YGhJTpqR2rs#4<2OKzs==cSDeO|?u#hEbQw+mOOYO#fMDu8baJr&rUln4~8UmjAgW!%~!nToVmsnOY%eP$y?`4S=%s)Z*1`}tIzL84&MLPZ6*%(v({9yL26epXTEEXS;rjDtnh-$0RSpTF>3>|0%NSO(DgJ0cTk7g;^aQL%J{ZCxxB+w!e`fbc#Vs=iRUoFzcXt?Xqxrse=fJn$Um;YD715e!28pkDK(~k%(0=$zf`{Sn;u?I6b@M2UGwzuse=IAb5TE@gq1!%u_8_t5qPi9RJJiZY2_>5pKtLMwIgWB~C7-Jp1rDQX`m4V{g9ZHYr$@J`mUoq3{XqPV&ofhzL!`I--TK^dC{1BgE#vlqf4)EStf9r_#Hn*jnC&_GOwI41f6b=#deBnD`l|G)CE$>rI;IRo<{Am)Jrq|@-4rP@2{8)pA>Le{#y#!r#78UCpJgrUduyZ|fCm_bz7A(`|2wMAQ)H0SFB6pVzgor0Hy1F!gC)gf-1S1yE>=uS$NDv00V*6|U0#5Lmd$)QPWr_)*nl3ISOOp;Cru!Tl1vcaC=QKA5Mk<&}@OeX%Fk^@8D$*HAd~3fb)W~KQpZE`W8CH(tp%Eij2tdoT^U+$pBf`$poP)&ZN>`!+UK$F`Ik44}=yHE+^pw00T4m5w4Z()ueRBO`pbfVe1#NCV($@)76<bdzIl*mg)iC*-_Q$?0J&AJx0?Jns;=Go1YWX~d{n=*4d(<L-o_s9zGqDB@boygx8wG08vvQ5h6l|8ttJSl`AX)nkpD^SGvjLi@GjZR_-fwU?6IJT&w~fwos}lB=n*t-TU@#Z85=QsgvPHoA)^3fspl-TQ_NwNr_y!)6A`b+$;SXQ{RsJGq>?p?4YM{DT<7mtRy>RGm0gNyG6&faa>asQwDag!Y&m_Bz!Yx1u7zmI@+r}A_xfRaH3bJdU7_V$7@(CmiKKh7(FNm_Rxd3{Nh%`*wb+Bf<oQU2Gh&6^eW(sAZV#vE-kn-E{#KfY``s}*J?w(|eWPb_w(bltQofV9rsBm%#MGOOr60(lNMMd+&%p16^pu7^zqRA9~3Axe4Zh2RVuQU$yh7D`>J9h*dhRImrM22R~6s{qRZFcXO$pX!YhXqv`iu(yBh+&0i*2TJl{Hk3T<IQC94_4&B@r<#P(I_`%MI$-#h7}#!GK$BqBdB$6S`Lq%lmQmw+9o*XTHBO1=KQkAHsb$qq*>;>x#Fbxs@G`%NIm;n6*^X?6gG>jV@ss%4O-1rfs}w!>()jva56IEu|+VIGeqe_`_;=xC76t>3%3!rpopowH;9pfb7LldZDo;FVbwU2L$)EV5@s@AjhPN0xM<}%9Ez-l;P?(yqh2=%TsJim!4}pedx;;PWQkf`mu>l+f^e!t)F+?3({jQji51v-rz;Vv$_5JtHLx(bgTkmniV3@OM9qs6-;aLXpwm5!a8gHw`?*V$EK_<U{u!AhzxbdO`(!B58OH1BPXu&oy0}%kRPF3St7xiUkZ$r{l++%)HilZ^tlRdWRFS0qCPAAGQgGsG??^u6%$V*$9TykLnGx$Q8LlCb&A@d-Ufb6i-%;-eHR*yeT@r#Jk`xkQ4@Vk|^+Co3*K|Ydrzu=G8uPmEVj>%L1_aezxXD2#^3rA8g^m5(*p(0PfOP#S8fkw`(qQ(MqAl*{F1`T<b6`3DWGx7j6mY5Anz$37W&c33D%16MvKqA=)w`1l+7)5&PKp!`w^Rt=?spFs%pp?F)xv8{){T>GV5&%}f<^*#VTUM*MTuJI7RotDY6{YNOu#6l=nf&F?EBU)AJri*<&RzrW$<QM2i)oth#*XooZd=fWTa{6+sVGM3mJtTs#9F4Lp2|-fM`XJVcN{<G7wLoywRvWUV@zU#1yZ0dmn8RVL>h`Rev*PFBS$0J{DtxQm-N!GTex7DQGGfa0`x(g)6eQb*^_w&-5hPLWPY#RaD7p@hF5=%8tV8JJcO7wevsqUbictjhO)l$GXrNuo8xQ=V!?^%D9f-)cKK0){kxD1eB~p3wn!!luuber~N%e#QezlJWKC8D|d#qqu!$V@{;NQ471g$Lr4-ITDWusI~~hIcL~ifP2FOfd_I*uR<Qu<de-7pI+rYSf^-2xvPqy>InmXVem73wG$By+)JwqkG3a<NdKPYI+(l+~mv$2oMMa0Hf%qeV`tfvsvnNht-vq51{bt2foW=n($RyKytj0V_|Eeg$ekn}1%d<fUnW_eEbxqHJ_gEopo)%ohm$(Dq<%mL8_oik-1E6WYVH+(w(L9bNSZF<@DIx=+?N;qyLh0uB1`s%}wzKOf7WLFtRR!BcK$f?OfnE%9aX{_g?70sp{T1lHg#45e;T|I_^k_Wk;E@EcN4>>f`jE>stZb=;MOu<OHm6UR=MxuQVUM4Qdm7?Wy16blTZel?oO1Q~4n60cv1Z(d^AJ#pdN7P1FdZce&5r}1Q~dz~o5XB;6FObpHYIRqk>CRN&EFly08B$UE8wjQ;-lln^mnph?R7J$x^7tOO3j1TN<6jN2n)kIB3?29Hj^*p;xI*GkBUpDhbpN^0^~=kg##7i0;RxrXY;M4m@TPd&Ov!UUR%X*P}ZEJSnW`(yrgoq-Hp;a(&BG&Wn-Qvi_$OS*?IdJc4CQ)s_n)yAd&4YY`m(bVcm!h5n>)PLHTvNm0`LndR{p+>D(7`fmX4s++2(*+A?Z@`*z@bsm+S%Ap)evZ%2`CPJXvoNvoARtseDUqiz~4NSlS>c9`_#*NN4eO`hITI${AwD7Ym5Nyy&@;vWw<T@1Zxl5HKTJ8zp84(*PsK2Vo{gbK~3AmeI5-l-n?S`#)g`q7%SA|_Y8zU!cViR;|&FEa@JVhMtKl}L&P*vwf4<rEs&f%o>*_?*ltW4!SJyUAaG&r$To9>G!VW?#S<h3-=Y%bX4@?eiA_JNmp@?)TF4mw};;`uu#sd^jv#J_E@*qa0a9iihT1Q^<D(J@$?7&><^*5Y^**k!|Kpg&;&_C+fC_Vt79H*iOe%PD-oogZ5HYg0>l6<QeSYYTQ54e9{r)sb01yzH*k^Z{bbV!FyR5s56x0O$#WZZ;1*m--3bYvr^H=(sVI9)07dMLuU8j)qIfaZ|8jy7~nEbVnR{>BilJn@5GIaFQ~Y9M8wk1jujQNW&Rsh35$Y+`SvWAZtAsENaJ?Jzm{QnZR`|Kev#>RDuOM!d;zL=zjv5eqSyBYV;Rb4mqzev+!8na{DKhy4fIBiinE}Jh?HSq;bA0Nxkt_$?wFbV5~X>ddj{OD-lB#)6vX=)RNHBfuKd|pe%w!Y2KXR1r2<}KQa~`Y)@M{TCsDKA;*I3PRbNe0ltdsN{f0X#A#xd1AW^}v-^WIaxSR>tVa+%i1PN`^W2SOcQJ0KrYgJnq#GiLk8#|!9jeRB^Y!F2v6H`Ct`NeK%2b6Oe%)~>a!lmL|#La~P_7jB=R@lSuTh7Kuk(@1N7IJvH9Zrs026rOr^Xzy27}h@wi7ba$;6=rt@jgls3$i@QbvPiIjypRshXTjf2ny1^|EEM4ap|qtr!l9>OT_>@aN`I}4t*r?-Np-=<(4j)uYhjD*CqwRoI-DUU^_}cc#=*vHP?@}QAHz;k*>|b_v0+RZSw^k(SmR{Ayq5{!be1C<DuK*IKdieWw}$vP_6k4d`GIekRawVgv%$rC$vdbnfF7VzwIL^)|kzCQMT>WK;w{3Q>Hj)Ly!X~bA6Vr5}Yicp{D(#8QVybSYmYMQe%WWM4@=WiYWA$w7s^?VxEOG`EzZCd0!yx6UFDUssBKLAmD4D#miUBj0Ls@H3dk4Mx3WNOYPwu1Z%b)Zg;y>L_JAqx5tM-Qq-{Y`vdc{)&}^7Ut<as^=EI)bg;R{*a6}YD(XpW2w*F!L(CH`01!Ph{^)n1^R8f@gcXPCfzT@ZW=2K1?Oy4PG`H;#YP;)sc+g#|E5>wm)a@F4fjcduS_8<VE2k~Q_>L=%*wWhA4cA(Xk>&A+qT3+73=^XVkE{%5G6#6lcTZ1%6{Txg6<x>hZ{rVsJHL|~GkQAXyjQd6I+?#O*2}6eqxIt&+Ft2#7smxlo?{Jv%%vp)QovPmOF1T-){&B1=K;~_uxtC;a8YcU>2GQ(B>fXp*Ju7%K~p%_1&I67-lKt&3QLd{%m)Kq4)=_q7!Qio*k(E3`ze+A4}@5wuHMZu0~@3mOS;Mha7WpbZwiW;$ijAAfXl7ikO7Q;HCIsw&%1*3fh39bG10s5DZ1s%S8QTc)_|*{IDB{+D$`{{cGg)liD-NbEG%=8?rORSUAA8f2dRQP7$g@<-L4HEl9E3n`k^Hn`FkUQo|}0@8;>HqShRqn(&@{msRcoxp)A=(8#LyO+vOfQBH`)ipbig!F44xByj66rgk=~B5(^52bk>hGxZ(GxP!{usa?zG}Up8#u^uumunc2Y|ggdR1Zs@Dzxj4hS)CE7W8(V>G49*MleCaXt2tadVv81zm0wsZzlHj{{LL(mn6_4iB>tdE&(!&Ezm=$(>l(Nfi*`qj!nFB3$Epp;Wa7_^U+b);a3X^_XKvq{=LzxWyR{U!$?;xO=Q;N3&=&M~f6zf)nZyaM^J6TF!=KLBtj1KvdILsq<oo1`mMyam5xdL}ls@e*Lt%?}cPjD2d-R%%gT_*X%r_CtK6%7OY#P$Of=o)S{?aO2B75+1xh~P3um$Q-l*L%b6w;M;=w!1`1+UJma2W0;FhSSwpE!pmh9x~|OU<UeS1*F1Jtw8Vt@yM&G(Wnc>DAVjvdG_q@kK{VfCnr}SKP759x!corL@S$bCc0Nx%E-%^ir=y<^^x-CBiA2!iNC%a<6{8SzLs^th_m{ZT}$ydNs4}Aj(CYjf_HTxMoJ2&&}11{*jv@h15%1^uwb~`f0f*8e{|W%#S{L`_d>-3B5LaPFkzW6HxdETcI=@5Lel1a?QUGuv;YMM3(^>KFi5vgoLAyRSG@^-0j6G}{!1iV!pwz2KOmEV_0lGi2c;E4<ylmXx}lt+LHERc0+hwSAF4I4sC$>en;6+(CW|TzL|BT;(VgwiE?a|*%sDV!vcyoelU8S{!UPDfCc^Obj>5}{<?~17`~^&TjOq<SBLv7!WVJ;SPy@na>;HBwl@r$83{wHYwxodtvj8c)&=nxfH3(UsLA4{^w@o$yXF;0TaOZ_M6V-MUQ>bO+gH>bDG!N;8AtF;H0Ug8>2Zjd%V6n(&m(xlpbip)Av)P=pJsjs1Qhi$pT#zH_$^&|l*i4P1aH&xeLNs*)?y)NlNRp;4UDWL#2b&q+pkwqQ0o@I;ujh`KZ#CTBx0RTUzHAFdpP7NYKK?&kG*=Cpp2EapMp`t;V!N?7Y3+4_v7+O;c4!-;_LPx}Sv;Jm<1KuwBPkn|ahLFy3(RwJCvJD}oogRA15JqF&qptBG+q=uaBgHyph;6Hvyt`w0<~j?O(B&m79tN>Rr>B$!A58L26q7<dZ#N2xlhQOvqO+{LlY>wC0O8AmWBbJoCk()&<h#&!Z~m_2Ot@fZP=y}Xlft)UTC!j0gDdcuxsX!+qsV0kg)#=p_C`7So?s`)%B1SQ697REw10%6zD;WiJS;PO$1~24az0nUhZfI!$phRDW(E*OKU_p!v_wh!0kfqpM$$bAGH5GsvW`R>fUOiRl!Jkf7L#*2H5-=g}#zvC^a>B0m~}oA*@oW&HiB>@L9L*{Z-a8tM@@kp!stez!pIbz0f)-@}kyx+Y4(jfWY2jtRg!1X%aSMcjae&M`xg#aTeH%NYt?)y*2y#^C(Y&aCHa^*u2-F!NfQRC{i?)`!Kw{<jQd<9xb*0IH(BILFEv--fuJMSZ(iSJgP=IiLCCGnrl@41r+K(fv!55r&DY*3`zcdcD;Ids7*GYNsesQ1Z9wQ*N;EKJ0;d9Ah^lNrAGq2<2yHa@>Obg*QJdBw|*Vd;GNIoSzej;P$zQ*WK&T=3Bgs)qT@QvoWX6eNY7=mK0S`68@RUWZIi$(>Tg&Xv5cZlRkRaZ%YXHFbR%7sTjjH&mnGA|8h5gQgMdG;s&!77*@5nt$Ao+u#n#?0QbD=)m~7dhJbjgo2@)dNue(Qm*jie=j$@;_<CKMs5R5iS-f{4->1RamT+HH+XUc`0cq|{UU$y@TV<-`--sJE}BnyGMV<JsR>i0G~iDDS0i}zm5cpTIg%lCV@Jo3PoQ%qoYi%jP~)0}pwXLH;?>xO;WO!c)CyHzYVtLQ@G9G(e1w8$owt-+@y(ecbPabNQCYiZwYs+YG`@+vVh6wagq)JAiRywE191iAOY)guoNC2%=%?G>YCRL;e81F$BcQ^-t+4u-3Q#VOX=%U>}V?btF)(Ept+s7$)#juNUeCF(#_CC<+6RFUV-Ya!{9ne11!8p-zy-uC^;YtIBT1pjL2P@MUU0oQ@>vjV4fahm5_VIF`pV<cz0U=7peo%u(gqym=`J#!7d2Ic?19ppZ!zsvH=%hf)oHlP{f1&`k8hH{&!gn-U9LcGL}Rz56sUK)4NgIFx2moKLe3TyUOz6Al_0DvXD(KWZ))`0?0-R16Vsif*sew@`Fn=(P2GG`Mtzx-;BC;-d;-4Nn5!iv~_ZWIgcx#)3Knwsg_s8@!3&WlPNy6bg}KWWDWPR~EfU##l0;z$xwDC1W+kcS_oyWI6a*8k1II(r~psvv+)l^6CAU{#}v_(8Cj@KEH(OL%;us$9PIB4kIvU@}O|NI%4d9Ug=otEW;PKe_`r<Qy%0O5q){QjO5`lKjq2riSd!4>a9LaG042rfJDh0E(di&q)GfT)&=>e#@{T?}kD<1>{*mR9T>ORIj<Dy#XJ8DA-5kMUqDLruTI4EC7i8x2rlN)j=_UNSD=nq`z0CEQf*F^JF^z@~`@E(mRPjmT0Y5ne7;lo$UlEkIqhQl&ARNiI_C_oNrWiMm7IN<6L#I6xN=QN8#Bt!PxWx5~}C;!r3g>AG{*^?>8q=Ji#DCOEo9w157rC?YI|;vap&HvtO{+ZrSvquF&1DV%a*a0{XnTipM`F&=SdH@q0K9+r48~Iojt`5t#9b7atd{z9D5psktB->U6Jd2ufa36hQnRIF1*;R^F$e=M<1T(@~ECFfli<F&oNagFV%rjZl;MbaY%0J`rpfe$K_!VnKZeFJ4uFC;(zhxv%wZ-LlQ2CsYrM3lH5ii8?yLgwOf#rb@L)(`G^_B?74_RJATBpe!zwl6A6g{{BiE+`fI!=d3Kc0#AM0Epnz32jV#u8(NuU9=>3rA#x%YCy@QgzMf%FVwEO&)n3Y>Er2?3##lj2@zz=($mbB$1r|wSewY&L;J|own`*B@q3D^SGB!X0``XUy6EW{%W<p4c=qx52bX{Uxjsx)JgE46fzG6NtFBljN*fgKUy56J5EPJdnzqkZ{WS#2_)CV1Tnxgk@PGPkdL(T6J$W)TNX0c5U7R@unZl+fw_Xy;-X46ZYQ1La!Qq<dJon=F23n~MEe(`)Q&4;@<*gP{I%osMla3-&=p({^s1A=eFlRn=iY=gJ$F*6$e0*(|5IWdgjThOY5y(b%U6yh#ufJ+Rp&%Kh2bq^{E+9`p-svQD1T@q$o1{j?Ftzwg1%GATcKRqCWYOdW4=}!psGT(d4RjA`wmdLlD#L4VDa0pwD3=a9Ok&^!dCvrjJzEL{^qi-@ZqVC;o)7+S}(`GX#uN8BYKL_{HJ4u1-Y!nxDH;$AUZ5*nd(+=Ym!EeC?0Ex>7*9h%vU9ZCv6La>_HU9_GqODRS6Wxx=qbXi4;fw8DLunBNjXYRNa!U#h2~=wGV7$C@1&38}_(!h_r3!Ql<AS>CzGr7>zJJanSQ!vAnF3EdjDo6yK#hq6cSkZlf?qgm6Z9U#EDk-N+~Bv>Aw*_bE~7CtNt;6|hYzixJUf#f0HaWp`+<-0&nK)G^-mU?=I%Q1B+Uhf<}!h=55QF}n_ZQ`^ktErm0QCqqgQH5pym(X+K;t7j`{P}L~DAL2E9HAs)_oE-07rMO9cT-5i(qbPz1G+hlU=*m8O28y91c!+H1b;$yW@iqpCUTbWP)URfYon>&kwEs2-eeU23`hGv|4mfgACMHwG65*?@Slr^TU^vNHIpnRjLVL<BT9F9%8s%SI3NXS4y3_w&UWGB=`|e-^8y1%|T$F5*tcH~7n84x*8z_1+{l@HytuqbDHk#GzUO-hPST?~~V4&vqbBhnsy99=nm<4Y;44%?RL@B@R&HuX|r(OjW$a3gnz<wWNOLeC^Gb^ep=noB7p}Vmlaf3uUEz5j&Hzgu-5-Ds}LC@nVm>NRT1N<G~B<pHL5jfSnD3B6H$1FDOIvFhUbc+wbMx^d4ouA3q%#Is)&ZvG20R-=G_VdE}Xa#xU57_Y3uIyHnHkO4yZUmtggTSXNFSg0ZVj>}*|bL;3nKNy+!CfPbHKYh}M}I$v%s2?nD<Ph#!cJKv#c3lt&Poi!B-Il$)dVaU6ZEL~$&&-ZeB5A<E`j2V|Bwxfz&y~0M+6<2@J1A9e(%z^#p%qCO)6wtEvv3Pb%)S?v2!jGXhGEA?@mD@bAhPJD9y_DCpj_dJtbBHB+ewkMA42C3c=<qlYT#`@kQLtgmMtxn1#5$#_X*z*wlfHXUaUB)N56(y}p*{<7EJzOP8CJ^v#Z$|o!M>-mtfpJ7bPWz-zdz*G7v3_KN3lNlO!ihQMHao2SgezU5z-_XJ#=ICEQc)h%EF#`-rgS~_hM_~Z`vh0$HF7`hU$v*zEOjO3tSo6OMrEcU8hjcy3Drw^(=oRH(^&6BmWAmE|7S(6x-Kr)P+@oJ@y%nFd?Hw#2g$37y=9Qh2Gy5@T*SVz3HMb2Ap`yNNQ$x8!DxhHXZEkz(z<siM>~I`vP;ri?kW$ApH=9OY&VMhLc|Ka;*uc1PEv8GhJq4*T;}?UO@(ojF@D_u&5MNko%@@(@WfGSflD@OaX|`Ajo5WXO#xoV+~C{$i0633#-p_MdM#gZ`i<*!sQRx)TLth%(w_WCrpyD1nlWfS5?8Mm8J=<Q?+C$81YyQ;qM$r-Qp_b(+l(_m#1MCX2*`_|7jL`*FPFWCqA>(QjOd5cOL10a#+!nbjWsLk^)ircz4o0Ad9_3m+EhzypQfJh|e%LI~6ozOu3bAL`YDiT`KRVL}e&gcJ@dsM*sIz9i0sfJHoxnIAILr(`O;*Dtux-JWEt9&Pq3pKRxVlj%Vm$OlVf!OSBSDcGWUwNQBCe9)7`%YKgSi!HU?N1*hqz4O6td3Jp{G*|&h?p1>^N)u&*%ksmUrSauS~w2u53K_>^)2QEx&M{$X2c-Dql+Pj)xtGTrMs|_UCwCP}}z0Rjepz1n?7e%9d@{zj_$1>D2G)hl1xXhboQ94S%PdCN9)~f7@s8lJh$!y7~ai=2_ElU#HGjO_775pBF932{J8s%DdIw=&NX`5T_JxfL+@oyaHxdr)aBjg9G*geV}w29(^;iM=<F-B86ymp4L9M+7cKNxh=s|S9ypRW-~v_qE?7JXLokhaF>pmxNN#NSMcH0Y7i>+Soqe*DMw4cLk+G#qpyb(ihaq;~-NyA#Jty)b~%i0;uJ^r^GazL7wGpwyMVI}DoX9A`?6J?*Vd2KJUzuSEIT0=JGmGRDA?4@4vf1j(Uai<r_G`~uhxjX9j8LJ|%?RjLB4DY0m^o}MUki~ebDLAIy%8gEDoCFPG>sXTbq=k-4*qBo}dS4*AahHnkzyQ~RqAejnE7Wy0N$|l$&U8%T1=}LA0dtxz}yN-;B0p7mVu3HS1Cu`bC*n#ApKbgX=_NETrn`#S5|Lkv;pqSs?nfvmF&`Y4f5Pry)A6vA*7o3q7gvxBMQSpCVqN%A$HvU91M#lu(D^i@;J^?y*v92ikl!ztIMjU02wcVr$g)2Fe)=<+ZOcSXHjSghoa24z{hS}hdwLqwSsWLxkP(#6#2ZL2;%(Q5jO&X27%)3re-)Z795EP1yi*dQ;I6<Y4jw$Ni8r$v>!Z{0BgQU<g`PQP78y(Y`P=(zOLYb;T*h)Kn&7Zb8;*))Hy&q#3yFrETe71kS^N|4Va(D}iZ(sGm*UNX1Uyzs}Q>(!G1(&lUWw~<@RUE6NQf7!o$1s-y)0Hk(lGJ~C+=#74WErH5kv>zyz_OYgreb|W8%oghOEEd20*=keQ<}3kgg0@z?$KPsbS`{j?*usA9CDjPYuaO$Rng<)tiDzFoz!S2?U@uQ<9a6POD#EX(=-^&MeatXay`pz`xlMMeAwEyAhvwwWiRsgaU6pF&YBwt_pIOe6c(RfhdR!k(hB4#&uEUzlxW9=pa?~~d*5_da)PBVEBE{Z5X#90HCgGg%BF@ftF#?K_52S&KpNg7;HKZ+#>pyAPnzaOD*9EIgF?=`v|Hu^STNoJK+db8j4j80Vl+;T>33(X#DD<RZ-9pRXx+;=u8Q{L=B;TSs+mZ2*L403-s7ka0VML=j4zGMEcMRyEwCAxpXVMcNzq2>P&75dAXh0K5Z~orbK}aCA}A0-9;fuei?C@-(DQGL70(;Z?idsa8NU3E^l||T`J5$=a1=qTtwsZ)e~Z(wM4Zv23HsCVRRJcpK5L8c0pmOHe94yxrcW=qev7p#1%HJLMXF?mSTz$wIC_Ax#F9=!A|%=_LCxT6V45KqFQA5eEYph<<8(5I|4Hya>g`q{w)1VkBikznm?jko#Vn-=X+JJ~&%l!G(AtD(H|EjOv6nnadAuM_lRnbGvENxU^eo+gGLJRwzEeXJiN=WtV0icS6KsOym57JDM~CY;@(3iRikBZh1^CBBqBo>n#w2O9JBwCs_qnClSO~=Jff&>X@Ay3oGEWlj;i!t5A4QgxK5x!JAkQ_Qd9L{%e25UB@;tYstjy=KtcXT8Td(oT-fRsx14*986D%NCY5`FI74uy0<)RgU>~Z`G#HAH)9jFi|G<jYeS1SmM-e;)Jx~#YI&1?Rr&V&9)AVCo~+90WOELX{45N!8O<W|d!sq&5pJ|^MV^V$$t;!P9C^Dn${K~8K6yKD(biEW65A&^=XXVBRl@GxryY>F6PGhbYXDz4ALJV78Kn4u-Rg5^ypI9$PmY5}5^CF_VI4WUtkHsZ^HO?sw<D!NL+8_#+w)V<2r!mX2Mux%Tw11^YOQX%q3%ZPVw+P8>e+Vd(p)+PdtcPS&2S<^5I>D`DIm5GfaaNG(^#kuK`9h+dVPp=9-&tP6x9;^-xIKy~kU=36wI@lV6WPUIp;{~?z7xAF(yda*3I%UtWf{eU8yT)@ZWxj!HsCoC)ErWz5Y`sUOSZ^*O@>(y~BMLOcR`2F5GDl~VnAdz9{~d15s`PKf#}@Qgqcm-|?3>?^TSaPSM{^uy8gHfqfRCkiua>s%@XtMrLTcR<HVe)VtUJy9GDlMgXcdFdqj}Z27a7Cg(Z52eBn7`6vLbu5o0L>x^2c-pq(_ju0Zg}YlaPy^?JQ^U_GxaAv;H>7-RH_EG0z}(T>>O2kumCm+)7|hVpd};$YbM3rmRc;738oe;2}?~@gKQ`7bYM+eL6=;xcvrl(5o^B$6uR+lS8R_u+tmJh5rK67u--|F80r*uglSZf+FnYkU8+V#2(j?NWv`Ea5TLpVBvYiUY9im&_XF|-D{I?ucVmHT3cg|wfARwswRsa4Dae+u@gIY*bQ<a?a+_0<2&nE$t?8%oVp%5gU+E9u<3<Clfw(?(LEg@j%=jj0R+R<#6%{F8@lSbqaxlYZhT`qWGH3<2g|oMDS?PFzEYf4FTS$vMr$JqfW;S`#N3&Fb(PEC5vAHKB#N)1U2~pYarlD3o=VYQ1`<AX5M=pSm;$WEZ@$dBXYxdFU=pmZsqi51Fzoon8!8Z|WQryb<oaD*`o{Jf;i+M)mc`oPI0`?YpauR0J3KPGMGu_;0w@sydi9@Tjd;9>l4$Ksn8dT|BU&bubG5>TsFbO6Eup#q#6->*xY#jxvNHcp(sh{SG4zF>napHilA`=7N^DPXvd{nsQgX|&L@F&}YTe=uEgVirZu8OsTo099Qzayxy0MJxRzGs-ze@Ax-oT<E>Tl@l;q`m5sPRa%kYk{qRpT1Cw(F2KYh#3hdSV}e{&Ary;Cbn87&X;v{7b^~&#*n<8IHcqa^O9Rj{QGhor<77s*b!xZ;G-Q=<G8KNOp~{?&x{36YNwe90gO&veKMRdmuy(CJE-@NhPcQ=yYx&OxUjh?11e$c@^E>+NcE)4zM?C)QBZbw(o|xi~;s4Vxx@|Apve6TS}apVH&RczwT%YLngoBsvweXzQ*NCwr;fM=x}^Bzebiw4ZFX*A2QsAs<=N))&=IzP$Est18_jxQyMT^$XXImf}%^;#>IFh4+~0yxbD)Gkwx#2bw=0l!y-1AfEIelhD=6SQIyc~jfRQ>Axi3*klRY6p;YvtR7kLfw|9$yjP|E}R>H~@g|?j4ejbIu9vru-JET!C)+K@WW|0vs3gG8o1fbmB?%dW_FfNo!Av(00CXU4D|Ldp;1)<;LMo5>a2#~P+%@a8gRX#Q}?cWfW=>o);leYC(wIQXE3Y#_r1_aS5H)wq4`jlV%t#>ZlqNd)6GcVXcH=$hbXpg1VUR6WW07E|85S=;pqo~)hJQ@M8SUQl9T4d}3<QQ$&Llt)kO~q`aLlv8bwzlw?iTPk}vqz{10ZRNOD;nbdlFX7)e!&F?5e<LBThV_3Ln^TJ*nvFAa(@}uzbUbA2JEGAC77!w@yZwo$H;v(RNFi?RE+Ymg!mGI8n^CL4I90~G1`Rddq~5%wS+!qmLfjkai*$vykyA0o=bkY*SZ=*y8uv<1Se!Mh=4RclUA9-w2Tm+1H-fdDwerL=tVJI<dB)7k$D1V)@kufQ*``rRM|1S>SZEl-dq!Mp2c#OKgvsL&;a#gg=^P`(!J*JryB*F!2)yPG%oGQx2Mx7h&iu^d5{0jH_QT^=?_;p*E^sonpHj^XYY8Z$r|@(0%6*W%#6SliK0p3v=D~5O!{l2jzaT=;G`?%FRK0L?~4|hg^f&#sAo*o$9zddO@by+x-omAYClv=BpgG7)#5)ftzwCFV?~4<SdjZ;s-Jdoxdpj^n^Iff7EO@*B*ISB?akBzSmjI&aidQeXli9$LL>T=NyZi;*b%t%^!%^Izj@Pk{ntx45q2C}@OZlhfOLyW(RTmqu&PTLH)L$bJ9IThRnQ$Er=^0J581)Y^CwAWwqA)y*<&|-9zzVDyD2VYWAoM&SQZtcOL5jrrAM{q%oP|!7wo~!?mnik>T~f@TcK3sRdX``g#M&#_?Fm^*`kwxUq=}>_gbp37ePhqqoN!7rX3@Y77!W{GtOw0r@ycO5G_=4D2j^}pO;ri^j&sZ1n;V}hsG0*FZ)t497yP?qRysNK#niNEcO4Wdb~>C`FN(qFz4?rtMkKYVoX|8ra&P8r+~Cz){C^iq)JtBF9!)`l`sGltbz-CO%r#~Gcum)NmKgs`x>qIJ4bUv2o-r5bZ;t}of^hDoU%AliC|#M{QOx_c9klsevO_qsV+kKIPlYEY12x25?;b&^K+iq&s|G8n<#QZ*?-x%|DvK6o{7R5T6%wHrgK|p<-t47MsHL~=Z)~cyWN3QmhJWz!tTV?7XXz)0VKyz>lvV%7c?`<2;9w-0rVj+Ia^dQNKI}}TnkSBy(VEiEbW~oqk))=VDT>jSX3Mv4O<F}kOdDHns$O?J=j!2P{Z!I_kaktrRMHS%J9G<AYXhUZz{$wU@%)bINL4-_Lg-M;tjL+h(o4eDjII^970}NUghtt1_)foK>D@;Yy$^58#M)CtNn{8$I0W7yvXP#!VDDSXNr7T?A`OBG{K8B`4{Mn()8Kf{z6!|TP&Y+zbuzVS#Cfvru;01y@Jx@AzXDD?DR<p*lC$^q~YQ4m)4dQZ+u4ef(p}MoiHWno(sht8#G;3a-%37L#1nyx++LU6AJFEh+!r^3N~@wsAlFLJkJAIZt(@8zKs4{=g{qn(9u|m@KY6kg(6S|I+~QUo9R7&Noj7PC`+DYjfSful}SrvGttF>#e--tU2=UKC~(?u!k8NxBc%*NPl^{E_oTGHY5!sjNB0}^6nLO^#EU;{J`B@*SZgo0!(P(3aGV3&tS!}PY3&{Wl`lNQUA-nVD%V`H<IHQkLk2A)cHnAbvn4z`Vx+BU|2^KpIDL^^a5vnvAz~Sh3c=IEiaH>R{Ozwuvd?wJOUH!w(HqfN!dzOENbX_$rYr4INHq7Uz=&7~E9}i@<3{AQckA*5@W2Dff7$B*tD%;DCnf7}(H*PC1$fF<;)V*J&kK-h8WfmNFD}Utb>=mpWX>nuLJ;Pntf#?<rxQ6fBTmvNAYg}Kd_`N)!p}iit2QHa0kG&n`;*-ODz{&;cwG)m1R50?rLj&@O{82A_k95_C78Nohy0})gau4J;88>^D+j4EaAkS&+5Dj>QyK^j?YvkBeEk7x$qXVnFo`%F01`$pq?!?hbtNP#2J}SuR#v=E{RD7+u1C3zU3}l0wwQ5tDP>A2rO2OT_B+x}7^tg)10Mnv0u%xcCY54A7zc|cO!`Nu3aV;FBZC?U(qJ&InkD;OWx`QJ$21#605bO+zt&Z_XT8VrL&wir&#$B2y?hMCiB7tq$<&;S_`X*viaHl6jRjgb2RPJSS*quw5MP5A3dj9xoCQ*)+JYe==6HBO7!6W1ya_abDj+Zj$PREMn}8-DHla}8DL*@2e<Zy{=A@up3}B&EIY9n&o&L{^H#Hq0{wegM^JZT>WxiS5O;yplcV@A9*nkZ=p&)o*0+pNCB<Y7f!XnKbH6c6gU)y!RA((alMl5o|q1y1&iO$8%vvQA<-R4sl4_wNcS0*0`ht1`1;ix|F?t|w(uqxN@ayi}VU#@k}JrEBDhe5fM+ZA`}Yh&-<)Bb17%(v-#%bJU!m7msrG{2?0XnWn8w(sd5x0!w}^@#)+(CW)Mls%2m?EYNYs=Duc_?xEL^zCy@-@Cah|F(_d_0S2f*&3_srzYU0DMIJ~YV(u(ceU{hDD6MS&#-wcn8&j01o9^Xk<u9tm61^aGakzV%VHauXX1bsg@Y=?fJOfrbw6)5v&gVmm<OtUuy`6{Q9;8kJYZHnpHRza;#JWg27{@nO-rmW3ac!oR3OR$6=W5B;006<L}ghMKEMbGlyKNs5)PS4=0r|l3V<O6c;-^`RR(D(GA#rL5duUJ7{SRw#555AL{l`Bh|s&C(P%n%qb&no3o0l9RRU8-^phFFO?B;Kdut`Htc@XNy1?s4vjDCIcEXxDv>J4*t?GLT@*)X4WR~k6wzo+Gtbu&D5R9BP*Q=S^fmJV1JwFsEcC0B-k9(_+^Mzv<MFVLb2c?!$6wR(*5C16TFvCsOy^4z8ii&p2So$_m&Y_88HJFCCW6s{@ZV?jB7{14~pSS-;NVKO)x%E+x(kqjAa!89LzH7oo?><}>rXdU`#Rc8j{`NQ-z1!4IselbE(*QvVX$G9IP+C8|@cAW>B7@*iCSf9>cfCCeH}8@3J6{0(`H6CY?Ns;m`u;|{Op-p|a{jn-5|_43?i=OtFpa|m1`tNGH*1!HN<j${CiGUQpj7d~i3n4)dwmY4n1W*Mc6#4gdB+u1j@m(3qi(bQibH+twn|-%9USgm)Q+mlx;e{ii>=%Ec)9c-4r!8K$8Q(Z^svys`s}YgcY>loL?THVYl}r9kyiCEDjw`*Va`=kfts=4Q@{=sEDzg<?elKRy7jYTyYAfe^SvGIx{IQ}c&9^`=tb_*_aDl5o;Y$+zr%&vFu3rDYw8*f7Y^78C_Ekt$Up@RGKzCF!;~HLrBiP?7-W7|Ljy9MIMoUPGBcqI>o2|GIel$!0z@0`Lm&L*T77R*^$*5kC(2P13<f6_io!zEOM`(X7_?X#3#72nm4W(L9&q<T!i;%L>B6jHxH&%zqoSdq!U6_jSkeMbKoLw9FbL9cD5s9Y7J|Ti+X|r$kM?pd6o|nP1HxcHSr8t|a?s(iEX|`<#==6WeH8F;z1l{g2N@g>MbPnJ)7~4KS2I94Z8R8tdSlY;AcP2E6rH&#cIIV2Jzei^#w6G8j#cTmDz|^zM(*WxF1ewDY;~~dyJxL-5exL2KX`t#(;ZJ${K+M{wgdO(?t-NP28tqU?c!xxUCRiD?SB|Uo}SgG(~av+J7%elYVI5)(vC`fUjCEzxmhn36d-^>B=4)1SE18M+PdBD)EJW_{+;-bdv9i&UtJw--+UB|a(vFxwZ^&zGd4tc=T-`=*o4CAxzuosSsu6vpKq0_<C2k~{8F(k^-`fKVH0zxtITnWD%JFjUVRPN^-(=w4P0=vBkY>*Q?Uh(wU>{b^Q+JFu~ZL`B>><%>*|j!9mm>Oa=Pa1P?yIj-IvR&V(hz9RFJ*%CEL!2N^8S32?@`}S{o0f8J3X%;GRTsOu+_xXAS<iLwo7UxxAQ0XUVR6)|(T5o#0+unkz+WW&CM!s}C`-*_+QU#uX-mD+M+z28*JA7Zk8uD4q)RSlRJmov!(h%g4FSr~lon9}U-2_a(Rc<itizH+4^@A4mcM5U>}cXw*_%u5#wADh2bDnru*H)<k6}HXg)~c_tai0g4PX*}zE#DPCQ<%!UP*3yx_JA)>otWY;!v25E{CDwMBPZb3X4Hyx6|R3dQ@b_M;kIXicUNSo=al9T+zG+FWXE+uMF^9-vmi!=yiRj0_4o;q)A<(zF741(1)&F@<_Q)c~;+i6@Pk0OzFsqD>)mq#O?_U*5$W=rn0dS(l8tms;8{x!x^6nP0^yBc+cck8OfTi|KW<GZUf#I1eV9r1fh+MF#Jvd?U}H=lRJ4*YiRWzFqI+tcpi=Y<=OzI>0SUv!ac?vcHF?0GxiUJtaHa?>b!84KbesXl~%qg}xItARs#Hr=A5FlG)JPCMJz>0({Ht<ymYEI#y&w&1+y?9M*IkgdC<wc7~WURH10k{RkYKo(vxCAJwg7Z;$uVW6ZzH%upx05P6*=VOH=(v#S|Jp+mwx9K_Z*M;AzrLIIhT%Bu&>FV!8oOQQ|^VP=88qr37+JHf%fg*(R+-IK$LTw^&gq6St`|yAp1VN-kgajliB<vuXq=*(tmhDQk`D?4&lS<rAke{M{Wo<U;N7B^bBkZP0(>qtv8(m(Gtcys?QCpr?+UD=bHEx<sZd;mKq)Bb_-s@+d0n$iUCKsc<->EHE+FT6>b)frhyPV+9M^Q`cO~%f}&GV9B;lZir($ve#Uk8FB4I-R~kC=#14Vy29#d)+ShANgptQ55kjmJR&<4^z?5)jWM0+C20s8NuCA7T&=3UPDymWR^;-8z!4Gc=+SW#GNb5sdo@amhtg%xgmC`UYq4;{xIiB{mXFa2nGBod)h(Op~u77&4W?!SA~JSVaQ;-D9)O@V{oT%R~U2C}}k}g__gVbgWBI70FSB^-puqn|jjr{9~NyCXFS6_A|xl0}Ps`*5G-9*`XVCLr)oNi}tY=t9{vzb_E;NqIPDXZTKPsYeN1}9knuCue7k<bas3Wlo#}t7mdIe$$H6(DjfwL%rerFCXLJgX$(NW0W<((oi;-vY0KbcWOmoR(I^e=y$MMz#l0RDPh)kSZhgcBrgh-uSa5F+o#Ml0-AiTbThByP(w<<aH?>OSus0vnZncE4E*0fU7}$13LxF+#J)aA099*`+D}zTAY1I`wKC)VHQP~=td3KfzqLr5TB8VVG93@=UcaSsu4JlBYPZbZner^^iOYGc=aBTY!s9g>XxFM<5js$crj_iVtOLoNxA)yMm+&w!P^k_!<Fh%E5HUvIbh4w`zbu_|l3MIg06xm8Wc6eIRA|nrSlcEte@4)1=+MlyO*sjpz&k00F(DTy(`b-eKAVASN3IwSSV&$K)vnJ@P9GM+6>DEL}bf`UMs!;&qE-~$VE!87SY~%}r4k$(lNGSP+k$9>nf#`0nqkKlefzLE5yb+*4K__nyv>Q9cD66x->wvBR55<Z6`23>Z;$LIm)}#)|tX6>rwS+-bGbX*OtFlz>A#HWUzQM84q%TBmPl1ByD>~<(CuT)rK)E21Sn*4BL1R;}Kjbp*IFuqmNaX@Rmho)?wn2c2q0P-ulX(0avZe}p*-kQ^2sec|IIMU`!)}OIzNPvQEB}ImHxC=?puHT3(WDpM=tmf~dr<x>p~qRplrh^j4G>l{1?7NMkWZ^HJgj5^3O&0DhR}{=K*o8Gx0i&F0Jq@wCceOTFvvQkt~)qRfc_maiSS$*|0!GyW&5m7c<yiU0+xE$5yRKzaI&&O>#Kdz_V>V{wbE-utMTX*-TZf!N1?a4(;{6robx02so?xcm`boO`8Qt-aT0sno3iVYmINEMaa0cQB4NaxIyJEE`$VlLQnff`z!Y_){faFQZspB}&=9RxvpEi;a7Xlu>Ea5uigv~Em*eZ$d#ksfXLe+;59?Uw2Y@wTs<<9q_(uOqz?0ctJV_whJ?Sf2n6D48$8RtGX2-ND@R{KJltkiE*wE@W8Scm3IeZPp5_(Je;g$vBf>;+rm{rS^$wL=fHaIl0c&}v6<5J^_S75|L$+eCK$<Ey3J4^AOc;~dR>KeNxdHJydEqhGVX|l-?aI6XDQjlTzV(p@~ii@91>27;MbU4wh3_rS+eACj>$P8k_PzHb2BB~G&Fxg}M{jG-dwOwG!reWJhn(MHJe(pMX;!Zr5qCix?LP@gvwRF4LNK%~Y<V#miQScWt1j`he&|}oeV_b5#HJZ^<b-cp6<8^)vK%RmY{Gi-(RZmWTwbpo01lc+nxQDEPHeS14ahtO^X(B-U@HTy2PvPN(9Zsl8;A(kM-SO7Ew75ZCE~qlJb~XEmJk`FSw9cHab>j26Qz3vBcCq3E$wK08Vjj?s%c?0FZ*nMzWN&H!a1K7hz}(kr%5K$L3`aq5{l4lmHYgAe-{lq>9dZ9>45>C#M3r){^P@}C9`g?Y_hqXq>mlNb+PniB6B&I>lT64x)U7WP5E+U3-=OkRl>s5)_irx^Y#<~q9W5U5@ZHf--tkzFfYd`v^C%@6mHVCx>A@lVw;4WNO->I@f&%9IC(PdXRGOTBjNd1i=FvMDps2fEfxDF)1`;Lh4-;)Zl1w&@gFt@k0=*+ejVC?K+C#9o*5Vf}4;f@Ln^@4!g&y5UKi6i{w+au6@uj8_-Q#x0>u=|A_RRp4xvpfI#x{clPB+lfihX;yuV=R4OCK5I@g-y}L#?11*jcwW;OlnDhDW$R=F4h5!Qsn8*zBKuS`Q6z%8w~(#}MbrJZN9yH0;x6vxreOzBgXM156Ji!WnuGOX+K29Dj>gDPwTbTU?1er>Knr8oeGfKu5Cmt)|cu)JJ#L@}u*dpbw}&m=d4`*g(y#5{&1tow-u*w@)*^P@ND?6{~nO=;ueQwy%D?!t~0)6Go8l^|XW;$pQ_XCL$kgy20)@5QFO{+S=zE4#4<=KnrBe`q(Ovk7M-;uKs~l5K@!84+E*RaX@v+bQBB$;GtZR$tIhfK2N;~kD_M#q+-yl{u4b?_#c%()>#f8BK+eqr_ph9C2X1=%;SdeRGML9ScX7U@+l-VsG$kV2!gvM0uHPby(*Qbq{tT9V46k}Dreu3B^?TZsIeA!&^Qy{c`lNqmPAYpqbF5aDlg)vQQ>bS;KRrl8AR~qd)i~NV{E*?X)q$?&UvI9?SleOCzmFbZhlDmW@`)wTO}Zs)^>mcguanz0p`c;>j}y2Rn%$p;F)BwUmM>liLn*Ncay3JQ&Br@u=G4JI)Xp?Tt{hm{AvT(ublx$Y+#6HfU9S#A2Gb|*UbYUJ)6C(54#iqb$wnZ%g!%@p~l!XCE-!tG%5)?-PP${^OYW8wYUXBeSrX^wGwUZ1Uu)OQlNNBg(JZ(e}vgdJnnv3zrR8jC!^RCM1yF4nL79RQ@UF3lpi@Qgz8og&o2_l1-Cxeeaxg}P(Uk5cg_!oIl7=|9T6|V3t05|C~@GG{>EMCrEdZ>QXH*14dqU<ce&RIpYqGL^8zmpVK%#HU549nh%77xP-6p)k`e#{+}b!{+%|1zToC;KdN^ExgxFtAtY$fxE|#_tW^{{d9Iy7<B?DUgX@B_rBgANmtDXahI);vUQl0NAAh{Kkk-+;GA}YA*QznPCw31F++>ZkgsP$EAJ`?jP@wePqKU;iW4uJ&bu77d4c0&k6X8>a_bqEVdnUs)5s9UQW`XGg4?HGn0crk!yw2WvsJkJIE$Y4X%BZrE8M7pp>pQi<bHB>)2VQXe7FF&;T7e20poImBA#^G4Ohwg%DWEb-@F9J7VKf%m<^l=s?1a#IYF{04}#p_7%19Rj-{6BeQi-icFlss%yAJkH*M!vHz`djAD-zU<|o6>TM$m!Z%khC@qyXS4YnX0hl;mTDaSIAWxDNx8VU#@E0DLg1b-BxTe=G|MXz9dzssN?7G?h*S%C48JAhE;D6kV9gn<%aQKG9v6x=TPNMy#Kft#tKYx<6+J9HfVHdAM_A3^Q`MGuHtN6@WiC}XK%94Kn&|>fG20lh*0r{<Jm2b65v@)zqYvE*T=h`*j>nV5U@H;bip`Mkc!lj`psKKP;iP76n0#wb+Ylp2U1KS8nuacd8$o@43vo{wo&Y%gBz~DggZ8(4qD>z*Nt`7nmowLFaUeqK8_pMDBWf_6pu0O8@n7CBYWLIk*=}s0VoyBu{($xuX9WvGE8RFjEN}Lc}y5qrR$eTiQKkysAJ8Kqzeh{?K-$aoDi7$JBm1eP*o&n5N$Q45lKEMiH798>?qW*b>c(%Cf&N_?oyQLjtlMK6+W;F^K0Ia?{Fj?syC!;h-Srxi=2u`AP6#d2Fc$mImgehJ%?Mygz-Ndou%;M^iV<>0dh-;&6L5VUi(vm5`(!Ug^m~LDJOX;88%$E6!HvTI*-ui?Z8C~Om|j{o@C*19R+N>dB9qkDPTe6)_ufyZs6g8WKpE*AA#G*{c2#rIi%SXV3lw391kw)aH4p)YQ5#K?sh!NI5qV}?ESIL!Xpbuk)r_Bk~TFOlxGV!ziGi<M-^Tb0C+7AjP%*5F8~wi<$PYD*k+`1XU}V&W0(LB&`1Y=Q3MF;b4S78#nlI}?bHr`rAj<r)Fi;?g;xC2SckJ8w#X$$Ax#T@KLBLl+YrXkj^j$m(SIBif&N#($Hl6^<O<-K$XH*ZV-GELP0Rwi_YP}G{AypR`_L+8dcLu3lpDdUNhk-%ou;Y>4iQ2_V&L}`C2HzNVM!8DG>RmV;eOx06|(RJ*6U)wlmZq~UYhzZJ$cAg3-H+|6m^k8A(EjQWDOLUWh(FJSu|o)GWz@)Tk;BA2Z2rGyy^~Rw!^m9@tse<r(<?K3b~R6yQ&|I%4{TyfI-rWA_K&Dx#QC3)(-QJS|G+@e;%65;UAzOvcchd_amW`EK&C34~b$xNDLlXoYaSgsL{hz(S~9x{3#_$7nM{1+uyPY<#CC8<B}h=6xyf?o?hTtYKA-((s^j5jL|09S5pi2G?8xy)n6(;<uH(Kb}q#VFY`y1X<TLkvZc3>mg|2qwN;8yt5i3JbYE&Ik2aMW4iPSZu_JZ`WT|HeX4_7BD1V;Kn88TKkbo4;(-q<OGDBfvZC#NyaYGSx8iUs;&ruKIUsFEpo+d$N=L9hCo*i<Oe@&kF>heL2cz7KWN!i+v_~V~=-4pgtywT=}_@>Q$;@!q9fLf1@CkK?y+Qss#E9ZD`Zz-+f)%sji)6}am#5~55l3S{EG1k6nM<GIZ+eMl0_4AwWFH224t_7sq%ir|w3rrHL8TI0;geoYUDrSswYm?m!X*@x>A=Q`tk+v-|`V`=vgsnXpJmwOKBvFol#~i?uqwjcfvt0Cg*jGo#^*rT7U|oB(PhY!sdOjwYZ4AplG*4xZE{TxJJXv~7dg8ULaNY2mmbKZ2^wk1H<S)4<ItYBG*j}wQ#*ZXp?|ZBBMq2$hz)OPS&?IX5Pd;Z6Rx6<RsK>)-gw0!1|Ks4~ge6@7?bkL4QqAn^0-=iqZlo6K${TtW(il*5S=DwFucA;@mQeY^R0kH|5>PjTlFI)J|B^IN?~q)6=E_?zc=O7N8FQ7xDgt!RH)W~{MWJczO;OkFgpyO|xL7D_xRxGjLx!$p)&U>vd)wOmhKeT$CL6J5xLA=>Ny7R4U@=cOgc(n4j2ZU7;2LT$7a^AL+FBVe*a^_A%?WxM5MNun!fUgI5tCS;eU@(W;f!LrK1F4?-7ns9O}Fo}9aBt%kmjKEtFmpZQJqnq;^iVwb-rc26T5~f&<FY-Cz2~D8AWXriFx|j+Y+Tcp&Ypm1ASwd+>Hd(bN`KF%o+MW?)ZGNzB~%E4C(GP;e&gW<yK#3UmWl}$z!Kg@I&hQxo)R|sHSwSl)8+&w*%+$)DuiLtR8x$b6dcj%m1bl8|-6yQiEn-K}JTVp?hT%QT;b=CA;6{Ew`AGU-G!~8|s-lHA}&y^^%R3=9r|glUP=b`gvzr!K^OWt9etnv0Ia`vQ2X7aAn^ZFLlD-Nwa@Q$43%|dw))9OzjKRT_8OE=v#JyBKm0%cNuCdzZAa?-0>lv6mB6iM~6-k(d*AKq3LngnX)p6>urThRa3H6tc)fm0tOx<StN+{`bcWv<Iyb!-e}W(E^Q9NP;%ww*f8)`cJ3#Hh9LLrxmir!4XR89k7#!9hfXZwk5&%?g{qoWAWGf%Z6k-a3VJOb7BmcWMfVo&<lTif*Mm)1WQje^;vg`Iayt7|=;xC5Np5<k-vUrjCE(MBh|xaqRT^z9@hS*<sU^E4kK-p)c)aUbQ(I~koIg4+@64kxN6`*f%;9W?WFa91q$x$s92U>+4#9u`@-elnLulD5hnCU09CC6*SyoR#WU5v<_KN!%R0+V>S<3jj%berp>$0@^I%ReHI^zz%?xE+`9c;gTj`bGCV9TJI2q?d-6O~xB$Y!r2vtH%@j#g!hc8zt3<&&hkCuvtaRnJ>1bHf^MkllPUyCv1j?YHk!Tj#Bp$fR<5yTe>bQN0#y?KR#^*|{jvTyf&uN5d@kJc<(Eqm|N}Y=#lO=$^(L)b&kfa-MOa06Rio(zro=bZVC2QH+)f1DRG6op&-W=7p_o+d<C9e!BT{!x9H-a2G`U*#e_ALEu)&6GD`piRdV2pS)t$Avg2lwLxH2$q{O>ZOM>Li0pc(MbN~d>D<fBxJ{`U_?+p$w7#qa3n<R}c{LV;)y~%@YyiQn)b8|SoxE`Jp2XRZ!wpe3s^2zMF5a8_G2boF*BR$HEZy!85bhpGD)Th;{8mcGS5^g^je6SO#S0gJuJK=tRjAi*%dF$f2y1ap;sXMp8;JBtD?A)=(1MZ*`SLMysH5&C6r@`Fs9mwR%?J^%@P4@%SiuRjaI7yx#(ebF+7l%}hOW6gq_DWObN*(9b#wP6^#tN}15ba<B#}^+2XVdvW<NOWvRt_;(@gRlx*+v&wk#n+RlO}RG|ODpMp$eJ4rgf-ye+LKrE#BW4`wYz(oT!of(2SPauOtM5kJ9(GXiOq^KY3c9eD8Jq*fyid3r&J>l0qFNmJqKAc+E6y>l8himsb_y_Ya?$*~_-g`d!0HWKmvR8V-VC;WcIMxNyX^ZH+Iw@F67=4y+5F~wVo5FZ4qMl~p_9^hzpBAB#6cNl0qTbq-fNL@L|vf|zCO;W<8AlcDUW0Z4mKcmoI1fXP$cK>vE*M;c%)X&BL9D^ph?BFeIkJ)@vz-V!O7l8l*O+^0@0DzeJD{<LWjzRD6?BY03*LfJYz?F<5!3dzri9sbg4hEcLO$pdZ<tR@dCBV`@s)VPo8vTizpR`LqX=^8sW_o(rkn>Ms70p`xe8wcnY({CkPm<!W!Oc6tv+v(w>V}ztc#Wp^A0BX9o6blUCYdfFQa1=tPEr{3I6wv2`zw}&U@Y`{<3jF*Y&F|&Nj8y7WK7R0Z=9m=_whYtyQE6XQ|-O!O{KV6Qk(<CN5;Jm#M2^VBmhlJF>Ys26R*6O4g}Iv<cf)dhptiDY}7lV<Q}5wlN7DT<vFR>SQ=68_n^(PG7wkvAt{^+B#0|eI@@xN<)l1O7Ajkg3bk|4-HRBoXE8II@h*bDR9XNAGQ#=_?48X+!cdeBV<7*L<`SicH_$?YjOfJS(L)ZI5zy0Oqlw<1T0ouVWDQW*SIw1RX;@MXgzbcb2ARV*HbFX2x!HlV&${H?8l;A5*>m|u5(Bjrr0_fV-k=!7y6O~I#`sm3&^0hr)(Hnu2Rb1iQJm!Z(_4zfVNA$BxWyt~rLD@XO;m;FfC^bUz-vE^b?88AIpO)m3q)^_!|3zT`C+4VfFI=_8i35eZ|ra=jNlL+3C@s$-g&b%M57^>Y!E7e2s)e=OV$*XrKgmDgIaq^_mH-s;p%RVB<wsSEng!S@?~<MM8gQzgN&D`e+z>n+{X8?M*ToEU}3qH8Z$04UrFbT`iP39q`-HKw`I*^OQiP#L_mp1ldjy27ZH4o0>uj{(`D?_U9DuS)H=^f{Qn-{32E-ZJ&p$-UWt=5M6walBlOgHxjsweM*BaT3Qk5j?kMx9cwIhlxU(9LojEQ=bx{hm48V*%Jfaq`gJA0DI_Q<E|2F(i#uj_On42Mp#_AGjP&Kkv{g~E2EF@r#G_D~DFEbv)En_^9ol{h^PmC&AP6u?xyI3RlfRKVofqY4!+`+L#2|%c%Ahq=TRTwHMu9!k##~FbRNW<qWMBWr9^)-L{*TI-Sga7~?8D^59FOuN0j~RVtrLefHsC|$V3Fai(WH$gR86ylBA!=m1Z#y*w5Q8B51zCYN1G2zK)U}45Dwaulb7@V@BmrGgCaGvgmMV&mk3MebMs1JFlNBple!iSB;{V=6!Ad``-Hb^oLb1c_LI!#6u&0?{WZu}UTP27Q$XM(1G%1EWzY?fy0Lyq-7*q}EL3D0L21y6y9yoSRtob;1k1ts_ZeM6?&4B%^k@ABOi$e;2u@Q@{r{x0_nhoV2G~i2pL>w<2y;TG!zNVJv;x>U{Q2C(cdd~f=qI3+ShLA6T90nXXjqrD26EFRXskIOx1(ly_$+?iV2qrCW+96*>f0*qdV6|Kuk8j4;q9;3DMJ-|jdTORZDsdRZ-sXf5Lztq^+z^yLk<S-`uvz9dv@aCw<m%OluN=$(K75@#blHR{StMl!Q$B4JZrGZoUig8E8aK*0pkT4@;w!{@Kx7{5`A|vH$zm=TtipBTfiq$nw5O`l4I~Ev;YLv8ULP`61*PFnp}GfD52-!(r<iFC%2jgMf^1U_w`M04mqVcEIlc^4S;4ROeYzD7p+CwDJ1e49oJ{&e1;xZQv>jD@6(apZWymcUNo>YCLnCrrQib`q`*WM9uj#|+v)O>b0IsDkLq^48bH@t<y24;(bqkSK-;#^X?}!}rOD}MVsc?TBRcJcOV6DYQ_q`8XkLTU(%Wib<mnz$V=XmUK6;kDNfRqlSu~}`;4)Nw5xiLyp92G57AVZB5f*E3DgSpK1GBlHV9Shgu>)`Y{Os`2!G`d|vBnJ7Bfg-O^&mPz`%_MxFLtXHui6p^<N)3|%@-8me;c9_m)UB+_fuC{~CIF#<?5by#yU+sK1c|6}F04&shWgGCYDwJvA6vxl)G#;FcA+_%oivOKn9lkJyU3;X%@Qfv{*M>N-P4wIC+b5IeCNgu<;0quAGE$~0i2#JosXQaGBExy66)Z8E3m!+Ynq0}b-=%MqMugt%WwsQeXgxl4aN*p<b@LmfZxQrvI+dhJN|f)pv$~sXzkjAm|PrHDy0jk>9#TKMR;qPZ9fV)HdTQq@-9XwRf58dP%-y3+GH0#_y7%?>l}524i>|ss6GS6YW|v{2|%#NMNGibLGrN4hD{3KueB%pqUM?^@VDb`hwXIzYO*HtZ(1UWL!h<ULe#046#~R^c}?$a5bN_9X_0V!hb|Cv|H}bDJ#K;2Kv2Q&BzNj_Co5iFJ-L#f1>1ZtI%WW}o^{Wm!@O(7W3eNMP0hO*;9Kq?%h#%2vbDjR1em&X`2EZ1EHi)?iWR$sN)q4eD86wYn3@^<=&${#g~|2r2Su5HLW%+Y0^0%2=7+5&l6UKJnh#ZI_@V^t>VYXM`tQk`?m8BE9L0TVD;*guCMx+*_RoS={fqgrs#SyZPNIMA1<Q^tnI2L^5~{VAB-;5jg|hq@;d+yujRc&kM~vW5Q1TspwFU%^W$?%yE!%%efiTA}9-6m7v;eJu2xO1bogx?oH|CbClvq^<#Vq&h3Yk|kFwoSzaZRW&#(vQwsr^Bm7iRX!A-b+okl=D#Mg0g3D7hKovn~(n3jmpT^lp}Dt^HI)r6%3pXmK>ZM$J?RzQ2b{l+G>x5MRUwx_hTB^74S+qs2x)L`0y3T-~*|34l$45;~S|QPPLO7w`&Xg0kC^iI&!tS|nNKIXYjZ`4D)pw*lsbjycsw+TIW)wKz1pC^e2TMP5mM26wC?ZUJ~MVw76MngqBx3GLMQ+C1Xa1=dt`{J$iI9)|KBIKIr{E`#fQ97>c^bH|=H5N!vDw{%?sts*?cGL*4507-l<f;cEB+{SbyrjU41ZBUASgeK#%eil*WN^LP=$bWfnuabBw`j1lekhcDCOB3^70_o!reJI9aO=Ka`9o9nCD=Nrl+9bYIt1n~3ppsy)Nz~f;3h<(4oZcbY@>F6jP<++T9aj3RZu-KeVgd)4HB-AgP0K(pmxU3jAJXk<lq(jH0$--;q=VYafPTS`(uz{PVz-DDhYD@oV$&%}x8u|*2Mkz|TM?#;LJ|`IIXoj_IqnMMPI>rD(Brs0eXt2+XS{d_j=D`rYtto3I8$U3h3*NLVh==qpZY-Nf9c*LvNjLMh9VPwv}(Ect2i_sM*Q2k7wfgF+=Yo$@<gqL0Q%&v6aAF@y<~e*V%mSz$O$N6`UtybXcZQwbz#PpYQ+ZdT>1Hg>%jBK+``7%drb4Dbpaqn$Tg6-W>MlNZu?2>m%v#A+ZtmxTHP{p_^CFH{fw@HnekB!D(xA^(!hXf5k@@U$#BmO;>rUJTlm!i=WI~%cojOrevWZM0Y5Ali$zg+Fz7A!XD0%x++Y)WQ!zXrtn7;jV)Hu@<$VGn%;Zv-W~lzpJ>1o71rp!^zU@CA(P(2gP?9zEC<aZ0eS+C9%m4sS6rK^PiD4f%V3ncl#rmSLP@tjbjL!9pz*C?C0vB}W{;{SnSA<OB@x@9QkdcotE7HZD5}rQ@|GU}-FFxNhs@?Aqn_@Z(rQ+A0PD2XH1Thc6@IXY9vE)rW1;_+6PS|Ex)&T1KB1koO3nFoT;&!&CVWN!+IGx%R4crLCUWj<NWrcF|pJE^fs*R0HC>oR6M;E~zsXx@46DxJdU~tUG&H)$efTkmxVx8@8Pc=hNRC{t;<mV`2u)^8xwSx69PMWJ7lOmHbfi2u^Bz;!>9hV`0?~R7r)j7sOKC*|ZHJ`Lv^@aQ*CikgQmoYdh<Nc7B={Eicjs>e^haXPt=Q=TV!?Z$Ru{^8vInCUM>!Bc9@0efE;JtSE5J<O^pDid(WyYSHD>XTlox1Z&RvWpv8~2|+wmZE8m}~ePC3YBcN1zWRU8}W5(rx<|`^Iso1-nOrLZoVKV~r(}wComLj>h?Km$;OJ`iEZ3fI_(ZpMG;o|EO35q8P<zBN)@T9R*Pb;lJigCwAsK`k~#RSO=y0S!g{SBjBVabr;U1W-2~ZA%`8<B1UR~<ZMu37I6$nckC-C_!)6iHD~W2pvJ3rH6Fh}&ifwFQ=$H(0xzd436&rlkGBmpzv?y@^vS)qF^s+aq5c2H&%*kNA}Wq(AaQU3bY$q5l)?8|avM7<eRxbl&+aKPIt0|Yxz35_OE~Q#oIbvL!u+lT;2gp6cn&iz{Xf1tW^38q!4B&-Ay<==4-S!-(a-0?bsw(QP=`5Z+y$1-b2uPIm5E~5&?)el5W_gGF_aWm%0n<-H8QDfe}0ycat(+fn9z{rEn&~yL29<Sm&_`@1KWgH$oD1ko)J`jDWj9Lwgfjh%>*xdV#+jKiI>0wi@VIcegzz0*7)2#Fl}RVn$-ak<<)}!R`v*BptsVh?4?bkd9P26y~S{m8(lsa6g5}zZ^s8dAejQRZR9WkrF#NU&KtU?Q_q<6^>v7ho_Is34&nFx>c^W<uesE4Py}xCal&k0_}WWJ9NH|C)vNT-zJCe~xTmJ)<6{+;E05IzV@zAhUMs<AMAF01^f3Z12VtP66L8*BCdx+7QtaXm@+O6fSSwuayu4I@wKKahwubK0iq-qcgkn%O3#PA3DE;A2j9GJLvK?T1KOY5#af0<$1<AM`KOPHK&r(<ImiO#{uQ!`iYd%SBsLIpHJ^7#EQ_Rp(!?e8{vKbC9a6ou-;Cg$NkifSMyZCS=!>uZBX#AuILrXf@+p9Y&N?;^?K;Lf~0uSzp8O$b!aYztQyDHgif<wnZENYdkp!~;U1;-b+&uX!a=2A>d(gG!epJ{<Z>JUmrMS{<5MxYt;*C)4nYcA@;0M6>_Q{^oRfQ$f_4H%z`hMhzp4T>&@y_o_QXniERk0ONfA6f#^5JU{}z{=r8s{T|}^bl2o5pbyVH-Du%0B%P4kOaZdMrWwYsJFlh;F-E{62|XPhsU^>`O}%H@q9@A|3SiY$VBDcOHY$h<e;ZVI+1%InzEfk<+c@nn4)$ZDWUL|@D|y87)x6|Qxy_X`}(hZUQ9;LIRx;38XW(x4TnI$FJ?&Vm;R2Bd^0=`YDMUgn#}G$>(!yYblG3foB>!ZauiFL?)DjMyu^&4VyXr|@0K3vAK%6UlBGdr<dJ1lCb}_@9Zx(4TYF|zR~*FKv<jJjehK5IE_vM@XActB=s8via5VxST@AfdMNknShKg_yrF}?83<FVME_*ZR9*K82yI7IPnYVd+4=W6a6&+scAfmPfzXl^%dt~OQMz}2O<=7-o67<XTmD^PgVQhn%h9`8Q!4uRLf`20?%@b%sWyecfa;}CiJT=Zm`aJL3Goa>f4IWDmN-PgboS7j{Si<%btbnLh{bdWTl>yO+ecOUQ%*Uki&+viZ@@*AZcIA!`V_5`)9&PGiDcv-Zm}@1{4Y^(S#7_9b;{BqTB3gla^~YDOm|2ZQWM{pvkrE$EuAhZJ<xER93bZ4~wpYAlqkhg~+a@0FjS@)n!f~ET#p7Q?0lAE)X|p$_NpGfD=}^LjDSBQ*JnE1uktK4@z^k%w&9Lmbg>@%1aGDVsLA1k`JPJx(O#OeMAsC504nebfnjNu_h`-wm&4&VryDOZBTmWF0-r&c*T1B?yG8KC=xs|z()&VT!P!wp?jW?;lj5eWelAO(3z6$<wi%G@qb~AyuZiEE_-u!Y$JMd*fMMlRT!)Z#BJhI3+kAl{YRx`gh612cW!S8OU?c)hfJ(0Sl+%xUTuKuRdT>L=$A!-`U;~CA{7%Yey&d1z6QJwbopGQoQyVHDmDex0T$%)J6wO9>@J)rQSjEK#QszT&*9y-Isc_03q5=)w^Z9tdA?^R#^gSY|Q26pWY_e>=b=Ak(g+2B*LBHr*(L{@TVtiYsdOo5uUbQoURi6F_}Lo=E-=U{7u49_j?eTbQy#A>G}cX99h9#*`->?l;M;RKshoOW!brO+$*g0-A>WK+v|ny$GEX}HIRQ1#o<PDjV6O>kCApYDMhq7uDVuIW3WWkfUfOsMtKZ3pP?tFJ^#u&%<Cna1l!T~)u5{>&oQ`<UNFj}qWyu3J|a6LNrXDZ&v&SV4eECV=zs`z(o>gH`aNqgr^esp`=R+Ts6i4DJE&Hk?^nWMr($DMR!gt54RRa35$2I2LrBQWiOwbFm8a(sZK#-Ms!(gY4hrx+)#rEj@rydhpW&>d7&gP6L_N{6Grp;ACD*w3Ryl=lI&p>90(o2b{-}PLqnQ5@%y3H<(h5#()wYh*?9=;%Abr9J>>5DeA-(CwhpCB3AjE!+m)o$wU)Cs`U@DEqw;g<>{HRp9~*n@F&-3;nQ*OEC9r#{{rH*N=mD%pVWBhSHf+lv*<Ijlce<g#ZEjM?m_Tj1ew2skYB|bgoV->*uO$gbD%M+3;=3GSue`L?WxsxqkLcV@avKF>idfi9U8+w*q<~FkVoH53t|ry{i2SuemCxE8!fnLBHrPDpbPRA3@;|VI%9&?t?E|ze?wnJ{;4!QA(S3%_q6K^4A^*uYZaPgCmQgF(z}W-KUc;Xyi5D=F0--A;8p1}Qfb~rQ-!ttKmr#*VeU`7Qx(O0kQ)d^NK@+TV)zfq#D|3zmFd9-%rUGH!*EyS6RR#g#dL^bfI!=NtB_UPpM#mom6U1#Odk4~{wP>0ZU0`4$ST9v8>pvT9LL=u3nuD%h;#k>QML*551nOQHx^FU+n<k~?Q2ZkqJmdd<2xz@@l(6EEIHQr<}1?=;GeCn9T~zm+Xhl*#!WeU>6&g4=;a9DL<P0j!C96BU6`k<*N|b6y+HZq5Rd=CaVqM2caKk%ijgH4kRjQCSv=O9n07tv8&J30HaW#**yRCK7w^L9faqbPkw%|=^+ZYRA|Id1;2Yho#LG8~5={h2C!nWhpAi3Hb@t5%(Gv<7?zgR0x`RV98>Lh1%h-ohRD1L`poU4t^kJ7*>^3U#&rJ~B?hsaqpOOd8ju(ABDP?8i$$p~4m!?H%^}V5(+8p^v0VBVdPSpjASjaUyXqP_GfVA0P%UB-npYFc~NOV}RI1OE~)7O{%LYgfq{uCLs4pNey#Av8ugyyH2dkyHPa0Le`4AEcNZVKvW#zmI`4OlH^Z8H76Q>aI;TI394+)k1lSwY_2fbhk-=xdk7mJ{SK43aIB!o8LU3PxV4L;kuk7$Jnx@vdK>U=+5T<LhmjH;x9@&VR0q1~ZfJ3pYemIS`i%mkgQhc(({Ra`M+K)|#-)gV>o%G!dOZ9`Y5k@y|wr&sT_WTE60f@%bsP#zUF+NRu)iu5;4LigQA2JlQ4cQ653d3`!PIa<ma)4ZeIQvDznl7{3FEk1hXUhKc_hrr$faf;0$uoqQt=+}{S?F*gneY~o4A;CLC>mSH-)BAU%oJE}vDsV3%P2@E9Jjg(#*+)fPcW(?BKq$)NEa>6Q#5lzt9Rx1r`TC!?ZWd~`nRWwEVZtEOzsrKlMPRQkD<XPblKQ{X#(N(zhJJE9Xs)d9}E{Z(+{IhszxtJ@DQqDNKM2P;<YJm*_o3%qiry^VdwO#K{XJS%@`3i6~84<69_KuO4Lb*{BJMPLspcAzOK#ZlVb`s>^AxHg+Qs4iI>sTJ2LMLHYvP9#4gbw{JT-F9?Qq1MCfHsm)_MfSC7YKl-&b^Uar0s*(9L?MS^N3BC+HgH439ZNbn1q$K48vj-BaR!x_YN`8QZlfX%5Wq_Mx%-;M<a~gq#~g5SFSF8{Ygin;4!&W%!?8W!_Sye*X#cVnR9_&-<@1Z3gRh;hv<lXzv1ek@V6V^LM+g{6t@?a4(N@D*EamH4v4CV$Qna5QOiIWMC92A5T9RkheJ@Hq)M~fL(4+GauB9g*ExPPfj;1EohCt%oyS;w+E5d04m`PE^`OJ@a<=D?qS4b+05=vj*Ck<xTV<HRf1<ocxYorE_L9N7xz8|qttmz%MHV}@y)dW$roi8EOK~iSB4CHqe@<;YQm#I$Ryru7`C6>VMJ2Lg04a9=^Y&2K(2Y6TsPDawWd=x#WVb8)1XlMl)c;GlwFN&g`2qngJDTtlTy!feTpO8&M=5}Sv5XyS$IN0L2XLtgYB2V)S9@02PH*VSteP2x(rMDg2(*x>{0Qk%)Ru0D7c$!;0X1Klp)Yqgi-7X?($p5;n<3VMMW8*PRC=KJ)b;<orSw`T=B_LrdPtNx`dLG6K@F@M8B>hR^?PP6xCBDHO*vTKCX+@eCxaKa-P=-rH!Z;%of36-A)4(t22Dp{@J4`URx>{XHh8gvy)Tm%i}v;rjeRJoS_9ZvnHamDj!^qq%wqaNf?FSE2ay0TDAjd8AG7R%1n4~wwjPCLL`34GMl5z|EaI;|QX1q}aLh3Wb2`Tb$qthNBSjcxlf_ZR$i)Rf8xUa++_N-mdHlFA#p?YE2B(KVxr6EQgj{C%E;H<sgnF>jd_$7PCoFF5DLX4B6?G?aPWqKKDgK*cJBfh7=9UtxQu0@P1L!qEE%%tDecKfLmE<|Mp^s&#sn2lbY7RDNtT;Sf)F5iMSy~@!d;Q{HKn_W;WG@b?FFjo`L%M)Pc-9x=9#<kq%p+kk-Ab2!4YPLO&I}V?<XfBxX>W18Xb@Wc<9(Nfc_isqcNx8*X(9J)WQu{@x%z)kh^?R*vSdX}h!wA~lA5Juqcw&>GZ($-Us4XX7Ier%Na&6j*t-B@%%c#^9~4zWC$|k0KAU<>9^99Z2<1?kxA#H&0Im_jQ7n4!ggH6VcpD*0H;!}-P_vw?NnnDLg}9HQml;g2jyHQf2us`R>DJpi<q5gY_WH&?^A=y40PkN{-Ya$JQ~&*RC+g)^PbkN&&BAtR1>vpWGJMC|fAeIAEmMkPT-qCT+R38OS)0#4%1BbGj69Qpq8jnv8e|wFo67eT-nfN1VsiU=9!PFp1m*X$CdLgXO)5m5CkE57<D>!XZPY>9cP|+CP+R(9PNRv?L>H@zRMm>qag-TgbZ#=?&qByK6Xohms;HHEl<%+78D~M56sw-bVk&?S7mc~1E+J6oP3h|OA~Hm{eob)+12{{vC^~K=0BTi-XG(&AV+#O)0YxGHdd*A8f32A+oILi0?736(G^uNw^z1V6;tnlxw?>^#cznPp1Kvw<m-(v;#P8#~)@wDzE$>o$U~@~T5#t3V{{xbm;gz5Kh-A_yMQ?l)tQypn=tbETuw{&7kB&bxOy2GEI_hx(8ERfd0wpa)tHI{m?V;pi4?`jk3g+60YY%vyan3+4j?|gB33IzmKLqrDNU(9K=Lxt4%Z)HqvW^L=fY>%F;!1mnCLU1{I(BKGL^n4x^?)>N7-p`5p+KSOM1=kpqWsCtqDW(s=7pnM+o>=H#elX0s*L*xs0Y)I0c`K1cB(#}P!pg#KB7Y+VC@)x;=*dQT6b?oRUzX@Y~L0mW?hshT!1Frj=n07;3}4h{}akpU>vK<!$C|^cf{3R>E6&1iD@><$+kbnUs*=;Yp&p2B{Qs5MrhNCV-b^>k69J#$4vJ<)<$RM3r3f?uE8=|gUrv(zWhk&FxKQmYHDc=I+KMQqG-&v-8GFt@h{)W?)#Vy=fxT_@V>{?*@eChv!Ma=Xhu3;5dsoIms$p?&p2STJ8_;DMn_sBBw|D8Xe3PdjM=X?9@-!@>p*7Jrce#76as^q8C;&r(luB9ukV47?ov)Svj|A!Lpu9m_SOLTuo~*!l{{N}X^C&e;H&?KK+k>*Mn~(Di2oEp+hU;d2o1W#X<t)ttO5+x)Gq}DGA)1!`@+<iGeDlXE}%dV=(g%lHr>jJAs*s3KwD0W)t}$g0k&=p@Q(MyCX}B-?ENAY-KKC8Ob9yj^?i;30Q|qpm59f)H3A*Ua7b*ge$3KBz|%H#;7)4*$@|q8r0H`x@v0$U9qg`W$tO8rMYruzJ206i7hyEN>tQ{qV_9bR(7tzkceim7)yX9n(p-(rI_RkVZ(Kx_kAdN$Q3u$qOGukF<Fn}|ov}rxB>SfTW*X61Z*d`6WTrBvhRzZ{GhAhRPEU=NVi)UrIko?SYZ_wq@maHUb_+da8$Kl+*wv0o3Ykp45IE*_XQdq@Z&0_@AU;5U`i7v?l>3G)t`#Q*>TuGuIqbe}n|sdCqkGLCIe&(sUAfVc0VLI;M=p;MOck-mW6i5ujYe)h7j>NVqAB8Wp@`t*8Zpb5`S@Gf?BLcF@s60Y4J>7}I4C^O@p?rywTvt}*IL?B&OyixVmr`7eiK(6J}7@ED?X&QJLKkq%H^ba5w|fdZnrn63p0_W(qjS4%#@4=ZgVjz3$OLW_1E7Ug0gS>O+XVYriy=_-P1?Yn&j`9Lzo|=3J8kpqz7SS4SpPFVJEdB=*G}-v4|Q4zYItPHhE$)_vYMm1iRl=JyXw(!TZ{YgH|&hMbg#;Cof^<2=#XH{$%kxWjA(Qp1A#}qF|DCj~>2UCpyp6^Ac2-Go!<6lv9q!r__%*kiWheJU@QO`$&H9j)%iF3vN6BZjm2fosr9=<w$RPRKo!%=Z5Uu%obkV^t@Ho(+UB3G2ts7ak%LqS7@;r$`(Be{EH@&VfP#4U{8LMeR)yp4dD|>bO~TO4iK-CY-29eFgrAl$htVqv@AqYK^PQU%Cwx25($xf<O%Y!%QXU&-UGE3n*pwnSGCAW3XMz+tS$Dx`R0KXh`~k(T?9lP3bM?n%t}4n*&B(_r*GM<7m0xtW_}3J6v1L_zyNoTnSt9pCZy3oiwt3t^YFDyHKs@+35NpEZ)?F8Sa&AbD$TZ}js?hCtureWm+doZC2LgnPFOWa6j=LtXp$83rSca>T2lDhn4BFa<OSF3>yXxJ>pJClV|v{>-$I7SxYG1ib0&_dBa`$i@@x=KB8&9T*a!$OXD)3bzzbk^xp!sB=2yR)!n0gfJ)7apCuMd&*-DEhNKc_U&N^H?9|?P#+9~l&!_YKu9Y<?~*yvL{9}gosGy*PEUJpNd3b3}Ri9XOq3v5d)^jL1juSYN$^DEg^%JmerLFm?Tuz<b1)T^1}u=auX7@NN;6*x`?7P7QV64PV&Zq5v2#iaE_bX7jeQD(z^Uvbr61{d0|KE6~m3M}9IoOc}Xb`BDr@bplYF!M6!r@PyBG}#G&8=7-j1X~d?ZJ(uf8f$#QY>6W1!fVmNmvhG!wCp1esi}%kGH$5n#Hi?u-tcH>x4Duu1+wa<q!wkt@2;@Q%H|CH1~H!WZhq=g^!Cu2RR}b{Q0(qga+Kk3ej;JOOH7!;l^J_6S1**O1{WPzz1D{d88T-RUeDmcH`8HXOy_eog&uX^c%q%7E1%@)?T!=ib<}=F`DvqfSAS@T^3pSv6Xz8360NV^*DYw5D%Ak>c|CL4FHZM@vvVUE^NgzDc+bi>H~6oC#;6@|Ef}TyTqr+D1XKtmG=B0iDg?TDoLz5c@r$S;os_x}FC$YQ^Hr7?2=onX4+zrVju43<AMOZ_$bC|G<muXeyv0f_6M#KVVmhhu(0{(@ofQL@+f#)Ul6kg0pqYHVJj)q65(ImuSGNu4jBZiSo{EdOHhPG1&&o$5I433!b^{ND@f{WWbUfb!LCPJw^U(!MjGOBe$`S7-#9Ek>nTJdY^lGoN7~P0~z)PST5*wm#<n5-MIufgS%L5)DHyeK;aHj*xFcHD(T?$spTyh;|oNPs5VjtxYze{X{<sMLURF0v=re$|~<+B4xw+;6%e0;TW$1&8<ms(85rBPpYv&(rF)aD3V*?ACt>v$t3_yYKxD*?7PB>1|O=Mc0zK_*)qKxiyw4La$i=p*t_Y`kX4$(#N=gC{vePe!I^$jbM1;9!_Cj4u}oTiY-9j}hSymWZnfWOt0d1W~zbgRk!`<U!t+d*K_K5XWMN^Sq==0Sa{d6Eq-`(g6U>)B?F2Ccq)Oy%u@`AQ^dh(#i_*rYza?-h12q3#61OrIeB=No8a@q81PmfIK?^9swu;QoAodFhcGj2rUqT{QuVFwo1N?BXmYUmgmodA_+5IDubdyg9Z&Mga-(7v3z)Ve0a3g0!qMr`snC^d2lpqEe!4B!^0zkeRzmC=wNR_Exa-e)G!!FVFZ|9)G7&30hur$nG6D4V;qd4U@~AFMPh-{fCEH<073QV`%m5WvpO8o#>NBkG)$YZX&MGlTPN@5_2cViKhLjDNJaNugpq1w@qb}xx(0}7Z((pmG?b|E@QspkE7`Wwd+O%%b%p#b@;KWO*-d8c=Pl%CBV{S3ddLYCug6>yc6~S31?J@fQ~4DuE9q|$EV9X3_7dFPY~4md-uZ2D%V+f6`1A?;vO8cH@sN2PsXEEAzLg-|m-=5}|2{v>pi7p29{OFLU<CaHLD1p$Hhi2P$W8m$Sw?y~1KAVKX)~#?(DIfEK6TsL-F_Kw`)*x-|B@TYDSJ<?dk})VyD{M_*Hw^t-xEfi5JB5oTr=k8JE5{mbx(d1<Xo!ynDTuHGTZksBYxYQF`4Sv$<Q^nGHx6W4>+`8N}Tf7xpA_L;kMq!Je(Kym&}ORh(M1RxbI+~*WDZbxi{>Gsd#Z}m{cD859~L;fP!pu@e+}t>X-TkKawoVttTwMa;k+E?!SHfyZ*0Fpyxtu^kq!dWDYWWP+#M94$5-}EDe=W#!F3BO<b94*6(OAk%+mx;Mmb!?uVTb`cntv&ol26q`~tL^wD#0nw;y4&dd|9uD7@QqfmEiL*9KX76^I>@&ujpv+M*#E<Mt}X^Im=Zie3T`|sGo0lOe<8DL8teYS2019UC>)s3kqON>c~4H^-HkQy<CpcreQ;r=a?^dfgjl6ZP}o$e;P@NeJr(mE*9liSFsUS>jnBe%M$cR$B(buM)17f#RhT5jb`J<q%8FIl&}eUXz2t!>0{QJl;vgq+io<hCR3eYlSlB`D(Pr-(Dy>j{ZB_tCbwj<$TckG0!cTdUf!Tt}sOs!Z8(^n<w%rXB0#q#aeNok>abUIywX;%Jvo-R4A(W4--gfB)xuY;Apg9`Az>_WyJ4>$Nsj8JbrlcCr{}UUE*%CSjhv%K=e6Stb=g+zIm#@kCI>{T>psQg6QZZok5I6~c_~JzstL|Nb`Db&K!wm$`&FhMwO}_x)Al8nT-3KRshiWdb1|UT((H4a`7=3kd)b91#{GEifh6Lupus3kHh<LWJTtB$Q$m-w>1-BaXvV<-%Z~P|-LAC@d2vMpT7B01_b@6)#d;90MdH9zs;ciSUec7*QG*$5A5{1PfHg(a50S<j4pG)<FS9<%J}(VV#aAfjSBxELZ?J#|{UB2MP{=aBN5p3~ciDGeHQt^2bP$EKxrZ_Oou;(%Y2nem~NKaVw9r#94{!gv@pF?(VPlduH*Yd+DDC?c09Tt-oKm?EIga{B$#0{p_Z1@ptBEpM9<BuG-tXvH5zMz3VW$yQRoQcM@H$tEzuhdwq4M$hn5yzn#;jku%=#@SSoSbOd9RY*ut|=j8v!fl(ZQ2&}s>!(9f)fz-V>#@X)9J$xM`G%uy0FcvKxV?IfzS8;hcW(tD;+nOswENI@dziE832-Belj#;eamO4Hw5_BXJVE_;i4UgpEa6A^Nsu*eyDg$|d>fahdpNCE7e48Gcg(}iA66hd;VxXq~=!mx!i#_mB)oKKl^m4%Th1gox+;#jy?!@I(e#s3rgUzP5(`B?CUp&!UI>cidp(YTxbrz`Ip29=Im#eZOdD#QE5SUJ$uogA&G)R9oWd)8JiGU!bHd69<<XPoCK*JZ=&_*quSNUYX#ngUm2Jol^1HW@ahNfqP##1yoE?)B7`ra<ox}%iGSoV6Rtu>!+IVF5*QXPd`nEFMtRvntE&E5fx&(h5Qmhe_Y-HEycRT{TXL{<?*sBK3@clB%p81Uf?NrEd_$cnMAbo15v(sJ3B`UyFR?!yLlayloXFLmt2^UG9&(ckH^Dj=*(fjRNl@0PN<TdWxq#4K}ha7K#kS_{(o*NyP3^T69rO=N*2d52XiQkFn0Sc~`WI%I=`u{@WL!#X8Uc9RP^S;gq>5znu7Bt$nH*|8CWibi~(=*g9R&RP=$Hln2F`S4`x_D*Lh7t#$@__vy0jK>#1#pH^ZMjJDubd)*n>j_r>P!+~+vgkBxaR0v_kX8nM{1=G969XX!1PIg)NsmB1YLHa<{{BM7aBzV*W35OFyCj^4>*A>mI^eLtgbnrywNA3_`vB+9X5d_9--+%e2;3J?Ypzx>oro_K5y`Y+!iI|myyi_1n~oIPH+EZxh<e+oiBS-<1!jGA`?HerY1U=5E04*}G!i-dBO>TZGdSlezeW26mA4#IWFo-cEj!VRMVFx&?%L?8jpD8WI<je=KvX#E81w<B=YRqFJL@IXA_l=DMML&R+~0NrXG0H*_OW|R45_f(*emOOQ#>A>S3rX|IEn@>3MST@9b=mB1rBkhJ8&5IXLzgNbO)Bsuy;)3XJji52r@-q>7Gy2IM6nHm!9RrLJ4-5o+XLhiwogs>_BNqZZ`{cc`y6=;II2HyD8Vtq78WZoo@mc0dTc+>_;xtirZ$l2f@*-t)&VoE2*CF>+RDq8r7@~1v?Vm$l$Mxxa;}JpL44NYt5BK|BClC9pr@Sz8Sn(9NHo9B1-pE_2~kSv4xzy`=Q;MuYF(pffl4#x%&cY0k~aE3HuGD&-};;0}+WfBA5DD$UT6t!a|qsrR<PF;PkWrTyq9L$4@@miAC&}?J~N7Yyz?M%-sL<nz{H~^Gf7Q^%=cGIDHm|3Js8lmB>hIW*5_6*;a9|^h$xn&j4bpMf%5b90Hk=y$y*(Ctal$@h61j1V2}`!Xh?-$_w~)XF+N~lE(=Cd9K(Y;h5q))SBMm6g2KI1;!+x86MOHsF*s@aQS3)Z`bHq7CT%Hg@`26XsRU>`0$raVp0cOary<KLS3gk8DR;=?_$;7uL%I<{y$6eeI(!N%W`=E8|&hM#VVYsNzgaXcoT^wpmPD<qHEE=wCpz5>a1!M7t7Mo?3<8w$jm!Hq7aW3ZtoL;2D-J5Y=xUwygO`PBPV@E3<EeaY!`?(8{rpgB+!x?Ih$i_ZLhoc%o2DxN(obpJq09e!F<I{>?>7V+SRuCk|)tg%}N)dqCox#-Se02a>YO|N+L8GnN#6FdF>qTjxxPI_}P8mWslsnFu~2i&cWoxb(g!^iqIHgEX`1R*XNifcFM1)*j4joxj@vrUW0%|9fQD%?Yo_}oj%nA{*ob-n9#w@PH}($IyL(1Xy&tld*5Z=j0`ZVK+6*V%?#WEIU(6mW83rbOk@Dl*3s|8j&x(3PaVgw0+2l{ylsCXGaLv|3^dXwD-^M8y_m9i#O}6K0uOjXNdI<dftNozFIrVngKmr(%)%OcR_$O)M1)zpcO22!y$<fKhWW<^!1|yog|eR7r<zDAzEKntw?p`6ZiJi_7&dUWgZHjP(1fi?;lqE_adNOY**We@eit4LMu`0vsKLt!0bBD{w6n#;SoHevrIM*8EbtL04EL7W#ZBJtGwUZZjRMFg5gUvkkW$7LZ2#*H`sLL^(r}iu00tI$>g6&@K__dJFeI4jrXGpcHJQ@e#+7M?E@a4hL<S6xfg?nE#zkpCJ4<gbl_TBt)<zDUZ>QMw>l`?BH)_E#@N{rE;CUiyd(U*c_Nfjg7!@{s)O>SudMFRP#v$X)`g(BnOSXkd?IWq;QVXydF9bb@gbv<|t@!gPB2R`3LXte^V_BvC9iSL!zU`oh?KRt|rCHvL#u-T9)ey`X-<oj0D=;1X_dnj!O$_k}ikAh|;kDk_s@%RRi~f}le6{w)H|qaMVehQ9=XO0CeC5{bzI7A|b|GF2hj4H2Nj*^-`^IDAHDfF>M*M5_jFPp1R`=WPH4M|Zo%}M1Oxa@Bd><v4_F9&d0=<(54D7rb_8+ZCXscoB`PMOxuZ`&IHgMI<C+zXX$-B|4Xjmpj9qmLqYwZ*u@B(wv+H80I@v1*VF~%EOXtKClH>Us9Fnno&f=g)&OYUGx(}Ii=qV$aa_kppjQ}|=bJ0i!LvsGVC$RVWPL;W~hP=1_<`8p#oKE_tp8u_G~uDoAH{{l*|@b%(s!t0CkmeW311-U9}N{bBo!2$~-qYoq(8s>rUJnvVO9Uofzq!}b>J(*~5x7qku2YPbyGR!A}uQShK?^t3QvFTziQl(;5@0fP?prGBSFU}q4_t0_Lk>&0dtBys@h21j6M4sMk|1#Ou@Ws4k>L3~?XXBt2M&Ju24H|f8?k7A#C8T+6Vh(rjOp5kedv^Ac*;s5a2j*C*eZG3E02trP*rT?FRs*6z)^f)Zvka*3RX&yEs(YI5X=RQ=JfC5<ux7?YrAGV)6&~SyP)&KVogHPBI-dT5Ec$BbO3@RKsG0xD9XkX6TNCRQQCN86{P$6xq!ibeeKFRPI$EsX4Jm;VOLLpaP#02yvy?%ouNi;egKgO$^d0xy4}R>Z{^qoh|BbKEAeH@Vii_AVCM>Uwaw1$V_jd%*?Qc=MBqxqI2eB%da@R}<5J*NAwxt4W58L}b+VO)RuY=mYD%V;MF`NW$$zACVecr<^vj9Ryk9bFgK}tE)_ozBAyULcLDm8X;_;jinhP!<kyYc!%Q{ZW=0B}O@!q{0zWM3FB&V(};b)arpwWJJ+(7=WaBQ1{=QpvnHy$3_RAgb(S7A`H5<A{6|JhL-`)+&)jzMEbHPGw?izhZ4h%gg-cb-se=+a*-7PgBp=BUs=GiekvmgR9$jWiLj<ijp}$gZyp8J&tbU{mSwbQr5B}+2?LWy#_?!P#D)tJGFn+mTUA_svy~pXJ~fpsE{>mdH19fm5K(lop1wdFNZDK<jY+m@EDh&YyHGl8bO`U_2#CiXZ7$pu-8q;LhQg6v%)Tmz@?gQhA@aS3H`uFKIuBO3>>E^cPYrm_#t$?Z2_<t+;CU|F!_g%Szs#sxdsrx5s0365McSIxJ(ic(Fz7@oS^2ds2-!IXw%H2b{!To&`rY<ZBJNW#(3|e8SbKfqMA$4y`CU|pJje2u}zJw?wm>g6jdl=8(I|MCuA6v?|v1ti=jwrx^*>)RwxbZ$Vh9IDNtJja8~87G4K@lS-LL4BR4PAZB~IwIbJz-3`i>p9Td%zUoqY7G`J>a@~?E#2|#@Ru_6Kv;|7FLr+L<L)I2Q$T#N65=&0NEvh|ao!thZgvj+r8A@&WgFIQg(MtO-L#6UmYj(7AKGnA9~*aC#gE(E}s!Zw|-g?wZR04rn!H3yO#UP2@aLrEkye*6l^3M+8I24$^K0SeswvyTZQmJAED^@Ivqr*9Ch=^4G5dm-&fWe{P&u1f~s0UM2M{&a6mz}`l|XXocT&cL2>tnT~|^z3T6p#lW-Fs&=~Wkst|mPw#rEG%{3rL722Y(q4HK8iS{(M0ls7U5DLy><79fdFqvtXo6@*irWyupiitcG(#qMG-(R;MUn`<IOEeTxhkzn(r0g{)-jzEerpmr%-Ew5eYqTBo|>*x+O;1xcp4(Zl5w+8wcrK;%D1wPohP<ClmG2IzoVOBSn<{pqm5S4yz`g;<}P62hPgDU)wgCVvT<*Zu?PO$RT{^U##`VP&Vv;kMKNPZ#Q~bf#ffJr$ZL>q2#5aSC#+iIRG1Of+gYnHyM@0c&U3WyG;DdKP>}nh94ES-SCY)|JR8X>gPYa?yud#FEu|F5jCFJ!yMxMwCB<{!z<6wsr6Sa-Wr!1`>i<4Ay6(q<j_u4(LF9mZJeZWP0YB(?IC9v+z8aiU`0JRa^}Ehq=)+y;1U^P9Y**};zNRKk;}}VybU^FaNHu_o=UK-<8;w?LX*l1GBJE@R$ub}0d!_VzR!vo*QO%GG<F<ziL7YKCqmgFXh8W#uc*`|QEc-1D_0)mXgS|QYB*fB>1RDUg|{(lI|XcgUCGl=k;?)~%$TC`MRS6dRqjrxZLeh=gMQ2I7H0j_%K}Gz_seh^S_t3#VQAl^#X(JGtm2)WHln>6^x5#*4rUhUO-iQM#6O{{%m@pXLnd6kXI81nM#fREgipTP7i=QSq&Wx!ZYMD6cLPbJ5O@B3N6V~u2?z>VlPiVBQ@|~BdRoBoZts^jOLnLN8d4WeAxA}?yX5&zHf}9a_G@iM-HWj&E@pAQB{8sbUY$jFtTU_eqZi^bz3gJIfxlei&<XycGj5R=+a2l%{qpBG0R71Nxz{8B6k_B$%B-+8V?_~{+Z~499g!?@vuaq&)24$bDq=m4aGKDPw@M2>N%@1xfD>+hvaD+hq+cqGK%rTqB1M*vm_F&Zp__l6KlIMie(evH3V0<J24`){UXfD*4U06}vaJ;Fcf$~1vG(q@FB`G+wuO%3g5bAgd65=4pRpr@`u9`1<8tF}t9_-c!!zM^<jm5Ik7L4oqS%6u(1Z|@7Q~^e7S^ARxZ#aT7Smhwky$OZiiG1wvJJkWq%-@U8~7onh3+~a7d30D0=2_}rn(-T_#k^UCW6sPBXZ@*>5@Q~dhS3gjf9}!K04RavG3N@YxV{fb_5a`^XlO77|b0vMum|z@#t19rs0N+$7jf{+2!&ppQDj553l_L(b1Y`lZ|4HU0}(bp`-_lF&00P2NsvLmZpw~Q5R6>FUQ}s>Es?PPG7t$+Rv}>U{`kyjL(8h0igm_*cu=BNYYPn@_wTGp|+!Yn4mM$5O<zNHob}&b~BhjjiV%|9&IK`0En0pXAFQ#mOxTw3Pm~-uGIT)<{{&5pvdke8_WuT;(%#b5}tTVejU3Yk1mdyC+?LJ)r=?M6LfD%xg;(2K?6nYv1i6!B8#{kYZ{`-k8Rs9{s*hj3~|v#jLip}dt&i&4PKm&y_VJ526nO?oR5@=z7T8)A;3(&<LH6diQ*$=?2>u2bH4Y0#8^RJ73m~{yJH}Xex;<HK4WH&#Qg{Jl&7cXV6^LIXlq1R-MP&Gs^_TYOyD_JGGT1IlWUAC7FqHZEsMjtuTzU>BQH4=FgHcSW4O?po;{`4LL9$;_FMFG@bp>57_cvOn`|d1;UNy-b5IYb)dAzW$QaA2z>G`iF}G+vj+)E-L13=TszHImzY;67<1AOE?tvv--xF#b%a|XOX>D-6LodelKbtCwXhCfe{fvsKC=AAh%?-CCt&c{h!~IlFXT2){>+2E7LTNvJ^1+?s1je53+Fe|cmaxujL3+J3LtC?rc2K*KZnH3#y=Pez1WvnVz#$b7)CMQBj_V$(@rNmwmhdyPeC=x7ym5`3xiA@>|HZ`E78{l(pL?(5Ol;piO=Lw6Y@kN(DArKI(;y{4G8NM1lE~x{Fv4qerlLO>0ETybs1(pY0UPNnKrr%Pu7L-iYSqNMY%lr%yG!@jb#SYbwx&`{c1XUA*8O_DT__3h%9e`IyMQ+`iCO&hd+?=!Kxd-PfZ+0t7-&QpU+y^sI)(qxEB?GC$~D2L6gOdxOG|W8O>;T&kaO9ETqaw}LF;H0`KVA-I|?c8Yq%>(WQF<jvsLcfyFTafkKlzz`gJ}JNab7`J{H|>_8wImbiK9;=4wD!uG4m$VwSe@<x%Nk?8fad%P+h9lP~hWsmb>l?w>A{$Aw@W@s`a()>IkTqOJMi4leOjt!Xb2{9l2PTxQ+_{+>V2*~yCEdKG-Ngk`5~r=&<DP!Nbc1A5NyB0Tb4Rq4^*dv4tmKo8H=3ze=Y8Q8bNg3Rxx+>`Ou51;hZ{zcu~KSuYCBlp&X#$=aL3xarFfg5300q(k5u^rJ67`nL$-C0c3>jr1tlQb6?;A_N7+jFjZPGNY^{`L>sHgXm?i6@T3cgrv&L33nU%8_=xb)!9>%_0f8Wm9ZmI#=AFF_b5Jz3ETzrDip&1J?Fx0>fd9JdiTG8x$48Db-wXiz3@|>{()C+dHB#->={dw=*aZ7F{vtDiBQVWBbQ;^oF!q<vHwMT&L^m#{AWDs;7?S?GKll(S<^Wp2y?jMSUabadJZIAy{86_YA`0*BH?lP~EceTPJom)f)9x*aw%0ZmP^A2vB#LM6M+z%vWH5HB2^<m_<BDj?PO(H-)t$sOOLPjaKHjBjyb^j|3lo?G)tCtX@jnBdP2VvHKI|<Z$v?tPIj1@>Y=MW2)a4!3knF?J2p)pq`wQm+s(13|m?v$xNY~vTSGOCQ=p8oikVs)?4)8sziL}O-h6I_&-uZ8|0qN1uVRd3D#<gTFz8MvusIpZ980YfJzrU;AtC?K4Xob=|t0lS8}uGunlo&dTvLqBi|-#ocfBfO5!B{H~kco@1HN9tXG;$aVY{eV47)Y#6ck6^xm_!SpIij{RH!puU@ekJGp&qP(Sk{7PSPcgYuTG)(AvnzP#Y4oTmP|M3rzx_a@!qspZ2h-n%aW`ok5UB^O5YKZu!TbIv%j_wuDh_`(fHFWkrK&~AWa<^LbS7a$3_kuX3~D`8PHB=7ocPDlD-f`ODEl)6}o(S>^i;-gx<O*(&yGEi*~bS1oRC0sUPk5u2!kZZDnkV!PF-P9L-L<Wkf(2&x>Cm8kk$A<A2a`t+}N9pZC9kl3OeoK)UEQoTR>n2nPx|eH>#fu)1SS(u1V<j^TY9^B6lcT5Fq-ip>6?&b_rNR~|^*<%g$0oy(j{{k#Kp02AGW}<;V1iNF7jFw=EVQE8%uxr>V$SFx#@nYMa-XX~xgP$kE@#KpBmkU~3x(iHX^1(C*gzE^C&&ksZdBF_i4T=gIKXq%?_?HGCcgu9pHpiJ={O{EYih)l)9+>tAt7`w9q7cY0<cOSRVMz(N?MecSQ-@JPC1!78%Ul4D`^XTSB-zWW!dCuUJB*4E-Y`!=47dFZjY0_85_tqqt*-=yk<nR8Jki((?ET53=E{OJ>bP60d~K=yNd~XoX38*nzSLc2Lmc@T=1FhmuSqvFR4~6PjGC<l(Y#$PSsGDb>AFF1nU|KQ@W`rLKl4aZ}UT&H74vyw9t<$mP}Azv7+&kouI3O5LPp%4c7+Yn+w$Wjm3+>arLsJq{7|<H^!+4!lJ@ipa|j|kcEaV8qO6&ycQ?ijC(cSP=KCWkCwA4tSg!lu3SUe9RLUfNFLI8YBeWaS^&iKRi#5w4kuC{|4<!wbnNr3qzdE7e3gEV2qke`jL{|WYqHLIL%%!0>I7|u{lgRa2H7WkC2)pU60aj{4X=3;DqaqE<rUCH?DS27+=Q62CmS3pA?lErN2n5XEdH$v(8T5<tG7|v{X<Y~A-bxDy=E1RzzgU@8S=XWzjlElJYh&vfl-SR1y`Naeef_1TYNoT8o~31#IX}qBGh1s;Tdq12#d*sVb@l=L(edB$<%xy7XhU&iQ5dd=E-?^dqF_}wbK4Bak6L5Q8|w@HRSSb#o^4|Wf?s0TiAVy{5+=vlq^YTH=po%ibbxJtDt+Kk|R3t(oYrkKyH;nU^o}P=R*;rZg0Y?E(W5~HTcy|f5i+9KR-p+0=w0yqyznv-DOo50`WBzX0)s_!PwV)*s`QIC&d>rND3o8;zb>VeUhugckJkA1u%o~HX?<&FTVd9JC5nJ2~{aREj5kW6!x&=<B^>V*t*odPaiIzuRkWNG+il|U^sG!>^nf9qdvA0ISzMb^Qn2L>X3Pgwr9&~o1hy}>L4Y?Q5geiHfAG;Gb#$}-j>cj1(<?h+US_2bB3==3`vR!h!&qY>E{?t?9+tGI*WA!t}{IDnEKw_UcWr6$t*iYFcHdo_$)pib0rL@<clD9g*0y2HvCbD90^?&PT{2c^#|5fr7a~OkfHJTd7BFh@tNpLy%iXdRJN_mi2VW^94xNJJa2y@q-fmoNKD#gwpP;87d;)lFgrUfsI=B{c_=u3D_+b`Y{R6vAnaYFy~%Ha(47pXOezAw+Ig|g>IM4PiG$|TX-eHi0}bX0w`j0qqwOHZPB2O~I)Fjo@pQ?y!p?}R5ak_nlmJ@-QTHbkyRGU!1?FzqoDVw-{iynq(V|jmW&tTMnzP@(s!tsV!&|jlnydc-Xmm!9=<l>psl)A^V%QECLrshaa^%yoGN%u2sv`LoQat1%oaI81zVatQK@rZ1b$CBLLXUyVL&E<e8Xd2Ghqztmz`b8`chQL;fx<kZei<`%-aujFjEVvl_AO}g+W|{X1B}|)6PY$F(9Tt{x(XxW@0@q^Mku(y&550YF_}0{>D@F2?`TvRY3ZN}-^}$-hon5S$^kFmgBN2TGJRfOEOY|ly%v#xQxIyOqV~YqJUCkEGWDrMpVcDFgvaUPvHETL?qmiM8eHdUf~mEng(N3r07-~h3;~T=4SUuwV6Z_V;kZxjeuh)XB+HuI5FK&kp5gWq9_et|IQZ=`bwHir$<iOmr8E~<8h7caP!~jL@P7XGV3RLrp>9`bo1&`xqFvBMM6RmCP9OLKM%X<o$08JOPS|!`rOu1WwZ&CxiKg*ZiJ^I&!)c>XdbbTiSKze|NmqLK(OS?ue=5H3l?0|D!BnKz^9^?I{g;`_UFf>dS5=)G()-9_aKxfZB`mF^qFQ!>p=yYzq3AXDI9O==E~~%<rIsuP1Wy_yrST?H%T?=3WSrc8GUBSkod43Xt}}RuA%7pZhF4J~kI)oGkbPx|zjuiX#m(`2NMSgBi}=vSZqxOPTpbKJ*h@V?H3aS@ELg#x%t#fxnCvU$IT+W#OWW})kI<aT$j?<2r&(`niNXhys=8Q&`@F_(FNB65!KqlN^Hhz@FusU%;YbgV!KodaLn~)Bnk=wpKT_O-7!}&!Fin>*5LtKV&2<6vOxvEbD+kfg%0pQUIooHiZ*HGIqja~fm4xJ+k7T%0sY==zn%1Zou&~D&s#NKAoND2>)iR1bljyg_tRHddiW&0VI5)m-kTNhZZ%Y%3(eKERMg{W7u+3W4NC+wtj8xTo??MML*D)<Vq2we5n`E+x5=jv>YnxNP8UorwwRw{=G?*Az2K#{o4!gY5Os)rJ3wK!{R!>#d8OZH23@cp@cy5bjD^~+LTxmU~>9NbFFK8TTV8_R+s>Wbbpp3<@AHT$=EFXds+vmP0{kiHlN5B+*|KUpD<tKX=a2piK{pedeCCzU0p#5M>Uh5fSrg*`O><J_>Q*m2mKe`HtxxO5avUYGQg&xvh{0|}O-hsO}BJc`7<J(u=ns2u$+`RdIP06ThHfiqXRa$3WyCSH}3a@C+M@%w*L`LGh1t=TZJF!ha%GHaI^>0bdM|78()T=S^yII`M-w4M;_w^N$twX5AMaQPR3`ff^a84k`Ql7`IG?uV*#>N#cYAcZ`tcldljRn~agNHY3<hr7`838k48u~V^_u~2sTBrtd+#i}hr6f=W0JYIpc-D~dm}K%_K!BnoMB=rqn|_IvNJhMdGM`)H=@=VQN#?xG%KkyHWtMb-CpFC;#zt3OrP$o}$&V4D_X$gXoGcKpHBD{T#*X6bQDWYN>?mudsaYc5r*c(&!)I6SuFO=a+3DziAxYreE&g61U?698u!|#!(MoD?<LezEvJBIgA>Yx%;0c*y5mnSIr0DoAt0`EbcHs`qV{=2(TSRlil<G;z+>jSAH=v7pGKc7UDwa}VaL61oLjj#I5i-}5vtT?#B%lNX)i6!Wz~@>>+QSSWeISgFp>L*Tf1``A3w(`5v+re~1;PI#PxZXw-@uk5IA90x66%{%`P*M&fp-QuXYEtW-?&|dQ<v#`EP`DG4iRTXdSGyp1&+j<xFE&*)%Gvy;{A)65)pZBUo@OssUnzbi8=WheIhZ=Dw<pdG$7(D&G_n?H{3S+f6ci=`e8P`-7YnrbmcqiF-XVZq$^eA%@;L8%*WV+x)FNZp2!y#5|f4j)a|s0>;ew<J>IX%O+m6~FM**?R4L|=W=b8e|F4(GI~O`t+fS%w-zOZEYWmI2)TY(AU3)^^?9$J0z<1$D!=@UjL>A;0x(MIN^NXH~4J5&z#&%(W(4wr@+Kio$q>+ieNPNlr(Q{8E;*v~4)j_?l$hnX&P9m<rVuupbw1>07Nf%$M9`)YqVVa?qrCt4(GbnRSUj?(ht)qQ|r?)b7FAVL`1nRY_V{ef)l!lU2sW-c9-Z>_r9^bv@T(y?)VLj4B#+CpUcmPb-P)wT@iy7`)(b<FeN-3UUbO=8Ny?1gR!tY(D<N8yX@vhGY=EwW*OL=MS5lB`uG@ke;X>oGKs`ScO|Kf*H!v?^^US=1QjEAPDU@daQW@e^zsFM3=@Kv3mX|II*%6(-Q<B46l%Mul`$!M-Tiou#Py!n8Z-uaMJtwBHFA;6?S)yAbMoI|s>Go$QBpYUlJ#yMkHD69Z|X95XeJvlmCOX^@f1G#ni$8A+#;Nx9d(l=!zs3Pijy~RaExGL5HYaiv(W@n@Jw!LH2U_y6S)UF$LBx;e@WF=S1ODP~~a3L;enLkj&sN5)2fZEia2%&XL-J80&?x%66#W1_OwCI|;)%SWevDa-1nob}c(w|ewvtG;uEQXL(D|37rDp#EwXa-nRhnYp0)X8bJpfI&Fo}diGSsQ6~E7n>Tx?-9Uk?H{WiUxJqn-G44=1_z@-|H(@C-M?`>>=zNEPT$~wFLQ5I@9c+CZ<(!&4vr&!NB=A1}lnPRs15Bgzjg$keJP{2*mle084UcDpWvl%$j-RrR1R)X*(~kI)==soQ$TrV*f`H#y=uo-)B4nw-T=s*8+vrt@sHxgee;!jjBCn1G=+rNMJh|r|4TEy^EH5#0?VE(Iz~g%tB_Q?l;9(GpNg^Yk#CQWCw&IFf>bCkF1NR9VyAobsEd_AM($~Mi+}dzLZ#z(L~6y+Lh`Pm8QuVnF$`WnUFo|?@ad1p=YRy=jL}4Z#zl7OKQ@VP%|bOT3m!~>uAZBe2vksEg4?k?R~u1Zhm~-`ifG_Qk#noDq^SZ16DBOyrI+=ESmlI4E3n91jAy@7fdzwR_sYO<ESkzl5Gd{GSeu+`M6^!XJ6D@3a?u`zYa^8hMWpN5;nE3BJEaM*%W$&-1?=L6E!iR6i$__XalkQ1!iQ%#&cJQ<Qv6z8{LDAW;1U{AwR;P;*E)@6|qMfq17Ha+Zy{a>v-^D5i4v|i!}QOS}if!hvp<w2w~<2f4xh!^gtiJ*}A||!oNBH`b~425%~Uz?@_fc)=J_e3~gMXNP}(9j)Qxv%5<aF{q1EO60_vkyN+nI36%8tu}<>2qosfz%pW6W%1rrvFTf9<%KYxw9RzM~<jfH5wxjgip9S2bb~;L`x4J>w;_7)B{Q4GBpl7Pm<~<elX<@J$n#s7GeJQ5A=EzHV-nM;+AO9v`(u}X*kjq76r>0az^A#8+dTUx&ZDiHbTx0_8d~A4Qp^)7U{ATucsuQNV{gnw~@_o&BMKM3ycgyOTr=AUM!Gk*WWNhEX?!unm$xriaFB8oh>W66S@*ZiP#Nf-b$tZe;!|-&zqnm9n!Iy=f)<vbE^kmyWzN+={)Aq&_374%~5Btq#=Q0i9pkWVVM>F}gWFK0JaefXA+`Ex;5@&p09YRfDgDrz`U}J#emk(<3y0OqACW38Ei3_FH`^MP`S_4K8#L3t;BZGP6i=1k4DR~z#l0$QWR+e^9H~Z!Wme>vXwBws(;gacCpQ^aqYcy7jrz)M<`dxxzSA^99D#IWoM!?h*bu5aa_8y4>5*jl(knGhr`RE<qim0XVMiw?%rj}vtFal;^WcZpKXX*!=@&l7n%9Lb^49TGAYs$84o1!?!br1qj0ucff0`=2Ama2-qh|$4bHr1r#@(Ht2l(fUfPOjAEVkJk>IzEX2DCN;%4uwiN_X*9`a$-G@R2_}R@$XWra=CtNVH%IFm2#;o-=KA>QdR3Ufoj$1yv}!tuf#zI40a%)wFyTe&_WOkNb781O=LBZRf+0$m`thNYFl$8FQ+w`unv<GN$pk)L!lZ9JAs&lJ|9mg)X79`#RJI+8;yvZP@da366+cvW%AaknOHeY5KXX_S(eKz(tZ%}Y4uZGj)t{?gBI1Q;mYbp2G^x_w}7^nN^9-98s@$>%tK0lNSpt<wpyL({w`?)9g_xr^Bdu|4F^4GAb0|wI|n~U=l*`Ln=Px>m#sJrJ_-qjr8s3?y{>(`1uV*S)$e}Qqiw{>qn6uvSng#}O-Z?YY&IpH794A&VV*itwU-B$*MkKM_HiXv^Hi<2&!*O;ruI`&%h?*Ls*G#Z>0~QT&_RRI=iAj$9c{+N02P!)vFXUJm#eMG<ncG8r({VfYN(`?f!aRMLX~Q;d819P>PaZ{DdBTn-yYAt$BTigwL*n!q;5vGzGfGVht5>nGm}t47)8MwtWiR7+E~)jXmv-fmTYQM6-ir>D?vg+5i#OQj8I&uWSz8%iJA(AF@doMIBra+inhM|OI3A9GL;jGbt$pyHmz>mT5U%N5+FdVOMMciVWg7E;;tGsa;*(Qo)tn&#c;P&3v0Vl85H6g)~wfLwP~bJ#dzrAbqZNqx9(P#)~>3RXxQhvYRE&>KB~6)*lJmr^PG0`5pV;2owl`}=@%aMVIDO(kZXnxScH&ycyxz{cd~W>iOgCTw84tNP0NwHwVj%7-`cTErPp|6zfe}g)<PCPYg?#OC81Np>eUrUm4aO^HT522`gH9Ih)=4ObTSQ5Xho4xutt`xWS<NGj8gzv&8n&ZN#hh#W?fR;!#jxUs8pp)^9|`RF!jWT($y{nJOPlLL{;QE9v>5|24p<wjF7)0b?Ef5!+%fTO3KcY5kMd_Kub%;0Og)P<CAdGmmR$$!}pdHzBeO{@Z)pp&5>hnVh9gRh=>#BpYT1|GD<p~F0;2&ezSdY2M*7V;f(#$Wu)u!LGN$s(dR!%rF>D&$lmbD_e^w-ha)2yjU|8uLW0xL8I?fj?JvT~%aWyxaZ>4TQjU<)IiE%dDbsx_-@j8B=YPYW-n4sWH2p%0xbV^EF#bxP@%zEKv-!z?P`*RRay6Zym<vQgJ}@F7K1d-@yHjT>qx^o4o!jG!522LrIpzN+cS4_&-+Z&VyPeYc{x42{&Tpe}=YT+ljRBbwA)FB#&h+<gX7)$n^hs%Cp7hNLx!E1ML*Dq!^vOu!>?jvHg)mYIV{8g}`(sakD1T=B!ME8MD!5!K7ur;;Ih2i#(Q#!r%8U|@KHMgh-?%-cSu<k%V?^0JS7o(|akB33i->7-<5YPY2Z#z&wYX7V_VvF1u*cpWTZKr)M7;!dhhc;1IniYd%E>|gJ_(5$S~0%v=q*qHVS*AV0C`Z12-!#gdMUJ+?r=jmAYXDl4hY9GiA+CZyI`@{AVo?^l<z6%Gbh{@EJoyu&nzJ#5W3F^T*awFin1w_py7S$=5(*cUJtyGIZ4HET{T=IHeeyLR-kZCkI*N5^WS5JG}6fMJ4WgJBGaBM<Fixlci7$Ea6b9%F@E$EnWWuMC!OvtVN(g?d+@#3FPSNOx9s@dH|#6Yj}x+#{5rD3*_7KmN}hYs`0aH5`_t(D_ym2ER6iQ~Tl&MEAE!5cXQy-D8%{apMoQTkX7s%|V@swmLI}CJO+rgwd~PW_&gijIWIH>?{-!J`Q~6Xv{wMj{X+wUQO{U)b-IQHQZ-4m@Iw?}8(f|8#H@|yF6Op%Mey81UPDyDqQ)c&`j*-u)5RU>vIFRZ<w3L*G-CFs85D}UXj>W=4p*5$B(Qr()AkfL88gv)!1JfliD6G3NS_7GIAXfGV`h*n*hI{LWE5rw*|5wJakimo7+}#-M(b_!xIY$gjHKqUitShVxYpdq}UVoUNq_`Vw*yken@G&AJWW<Jq2+b&gQ3B4|_v_S^W|u}G^=cg<FstNTD($-(P{}4g*o{Fo`0X`Tt6LpY2+zaSYBiPC<Uks4$_0RnQmK|$R^5@u`C>+f!<F34+W{$_Ol&%LifBDC)8kxHb-gAjY>!G1YGnhoV#35esh&u!s*E&^X2o72To#JcTpp8Cb()eBB3q?kh6eAivFjyP!h8HW1H&0FO2`@9p7V2;a|^U5Ipg9D6!wlQO60bJG){v7Vlja+al+EJZ3~EHPgpL^i`A|Z+b{<(%Vbel*2jvjVVr6?5#Ee!j_78Sv)hZb*E(r!%2zWGwxe-1{M`)~va@7oj($krr4flPK2f%SRu;9gDVfv$XQGG9_~Uq*y0JS}Q#Fo+%1$E{DOu;bRA4R<kw^g&Yq52v^_Wyd9#2cgaSe$0__#PH0<M>xUg~Yh`kE<#!9rd%AhvxjI2RaGy3cAz9Lc`T5O5f#3dvlxxVh3*+SDjp6!kIay9<m_=37o!IbA_Ua9q?%B4x|9y3tw{!*DZ3m%1^rA;I*E?&^rhbQ<Xvx@lFE#;Lg0j3l%zu!W^rYADo6Q7E5ZI($FhZ3>8w9R|Mb_Z+)+l3hkK5{YVx>eFRh)C<&=qLJb|l;u#>qN=Knt`8`mkoswiU64eoL&xlxdAd!Bl4#_;-qgoB>AGxcNpP;X*Ol24=#$Z;uIsw4YeWc->vE|iIBOEIOeT^Phd1=bkkIYTF-aU9npfd5g*uZny@@e&gqk_Z%&3_#^O4(wgtyxa^q`^Z6DAAMW4D{wE}OZA4(!M=DGe<n(|gCqM}g5N2aWHf^Z&k=1RPIVAmStw7Jg8g{^5ZV6jG@39u6Rwe5ibHS6*;VpWmqT7<wfd0RSKo5G0d802~?*$Yk<xI2_KBC?M<u6rzX|3XmkkU?CKjf+>haSO_^pj3PiF1_A;!0golvoCIvWCg&vo5#g(@1L$FG&sZSYBypRf{eW$wnuRj*$U=Kz>;d3FOiw*YdXt8L?N9yhVW5u6GK2WZ>zPitbEitG0#%Q(&~0^VfIoNmxcHPU!1pn-lv$Vq(?yrZ9PSW$J^QCVFYcfAkuSYLFXMnPBAX~TXs)q3?*&*0*eEAj_!(A$fXoy6VA3m`!gHyBybx|hJBtPbVTb8pfSYoCFkBEw^%g|B-J0Cq=jcvF^0Ex^e-e4!Qq<rYXC=|P6Ww0GPdP{Av{cJ#%+zQ|3RvATo{@YQ%d8MV_~I2sz-B1h`iond(V?xVsS7yQB2^BT;0%MQEPAqOREr6-e<8yd*%Pp1I#T2>im~wHT1~_w@UMF6$P?P;ZkyXvv}&O80I9gsFg1Sm$B)2RSB055&h3@s`rSa8Ug@C%MQPfAEDCa$6T#6iRf<B>i2Yds`s4Dg<(ag$8OeFS^?kBa;0>UW4W`~c9QA9J6L5KZBw-z(r@V8CQb?o@hLX7q_<<+-Rb&-q@UW8GdaNawKX!H3P2f23QHu>rMv{p7NsBXp=7-m1Q&p4q9O};B<~<uU(&=O?AtidI3ixKFKMDK)XrTn|oK(cPfSY_^VJ7uhzt+{wHU2q-5{>*DIv5N7S<s%|sM0y=xmsCEZ6)0acC54<&!e`oPerbK2XC+h%l6OR0atf10rlw;k55$rch=(@U8I+HjDL6;Y=TkTiI+}mJXE2?7P<-kW{r8jUFjIygw(32YML6&`PG)(bB`$YkDgfK#9#g4IFLbeejkr62NGU7Mj*tXMlvo_<}<i~&dFAp!yvu@1`ZLbYGSQqs{;~3u;huXf!~k6l9A*#?NGRiFaQLoXJDnOJvYjvT)6X<x`k<|70`ie)N*pXcIh%%Su=1SF3wA+Rl-O`q4M1YQYrNsE^oE+5Mv<*6nJwNGAO{V0~E8PDWYE{rxMeohJJzaAI66CV^m0xysX8JVsywLoR8#(uhg?M?Y(la712imh2JAk4^5{DVygE=X+d}$Fpe6eR+Vdbsq@r(gXPp$W<$`3yw;e$rCe?(5n4&p;cp-d3_6j<Jnw_{s$ndF%FLkQQ}9b4m&${i`1k$2{2jyX-1$y!-}(4Ea}ySX?r|wX?CG<$G*N*r+3A*LnMC!VgR<V>3c`le3|j6f>YT9TLwy5USKesR^m@W-;`cu+=%8*o0EYMyN8D?q$@zAoqY+IdOEaMa=0>)Ou0^@%0WMPm%e6)?nX+cjFh>fd7l1_@m(dl%i-tO;79cNkn|$i25;1~II!?$_01RXJe4q63YirmryFnwp=nqvpDXy=eeS-tT+KA3UWVCM1j0$1t7y?InsQ6m{iFs%cw0rnggFtD6`14JS)r>8T91_XYl!x!VDo2f@bx|)Pi)%0^%yN>0Ig9J+?IcJSepl7W^JL{71DIXna3I69u_@Q;)0$$zDL$u%4VOd|>73$lQ47Ww`DyP8zEf8&8OUB;Ba+gcQ$qIwXSb4cmc+zTqlhRIm@b4Ud_|xw+@bZd{tp)Ao)&9b0sRs3*_iBy?;Mc_T;#VF;Bu)p;&ry5`t&?wX!vH{+Y97*MLn@nDhd2tDX|Ef#e%De<-*T1{9$bsuo27LnYe6aXw)Zd8J#rc-Tv0v+Ti)9T>=)0hSu$;qFI08y`PZT7HJpt!G&-2u8vEcvCfmfu{sqPeJjzG(n3~;@F=|Ww|@4S?n32J{h<);LbM|kh6Wo+V~*F>vPUC)<;9(WM$Ava<Dk_!rXf-wdbd8z09!Um=JY38dEzEMt-e^e`7~Qi_Pe+9=YRz1HNT!=S*#!}*|I57J?0+Mym?vJ$N<v|c6v1aZg~#mygQ%me4sQ#vKS#@-fyE!C+na+r}?mD9kiKnFM-Q>g|MV>Lu<LPYc(S$h~fd+bs7?>$Gf_?$R494e+HVnuD*xBKxZ*KwpBtmI`1!F2K=;-jl}Nj`S0t+1IN3^f-v(aIvQd3E=QmNQ08eZ3aQ2H5D8MsA}s1GK6P18#GCl`6k)mn1bdJWbU7e8HYE_mabd%7H)p$qMrjP&Yq0ED(6mWvdZb1_G_x3$4Jm=YX6*{C5N4F%f%8Q}!eYX^bc%mho5Vu>>PzgQ({PX104==Ux_#M19iG}kx-cNtO_LCa4su{y>ilkh9k7%d0-%{d*w)r1^2ZlAa9}H9ioTGJGLC>n1DXA>+HeAREiwBMud27jhOmS(KY_BI<SPydpe!ska^D5WpXQXi7XTaQigwclkp^2u+YSR!oD1*bnjAno(AO`Ut!h7htx|~w#}&kA#<zgKr6t`>y^L<u0#}F-ACr_vMZpy39k*I1Wg9#~-7tgSvjI5mb{2D=Z-+$UQ<8<kWaM$f0Aaz;tZDx#(;6pM|6{K)RQq1M?-JubMzLHYT4W9FENHh1V3!ULYUVU3yzdl9`EK0$V*JZe7hi{;TU*5(23nFiieR8TjG7xan$_$ReTjPU{x#WwgwZ}liD!PWv?xRztcQ*w-R4v4v@l3c%7Oor%mm2nmq$vd`MsS-N!?eQw66ahFl52Xj}H0guK;h1)dkl>+eY_ms@Pod+KN>T7cuC=j}+82a<tZp#S*|6nvpLqB!w3D?Wi=yenGz(8vn{uv9Jf0j$MXCIM@~uHp2CDf3~&aoIo}hpIodb{kpy=h6rF{BrVE_09uG+chHo_2RFcy_W`TBKFn76J%zyQj4p1|7&*JstlrXCK{ij9ODim{`%-Q<Yj!vxDAKLnc--tpD(la<EJ+M`4B-PxcRJ`d2j7e*EKBjYs2f#j>g7YylxHo#n^KVZ=`K{H)vBp`lgyHmI_}R2L6z*J$ND(tpAm=ULU?b^*HoZQR7RUn((O+(;;YyRx;K>JuMY^Dx*@~~q4fY;qsibBX!N6|^T=|CBiEYG^q>!ZB}<Ew5iIbC{Dr+g0vb}PrwuLR3CS11^-uFeT2g}4N#qkFlKN2Jx5@QQuvSq7-diR-pl6PK9gY}~rX0HO%X*bd<0DrlTxi$+(6Qz8RVnrNgXQL?AmzD@z#Pa&5-{Shp0vC!GZ}^;*oo}5MkrW~J?6~evz4pQpic}Y=wTY4It_7aYs4O#hglQfsOb|y30{kDHr)(jYbMS!n)ZBSAwW^R8TTSMeba%?yN%C0K*<Ks0*K24Y9*%ii?Ikz*dTr2o~0qjq52aA7IDqMdtQqw?HjUYU+o%W+FE^Hn=w;=&c?qlwT5jFe_uET^^!OJx^N?PU_k+rPY_d;&S+Ikv*rymuFl}5bRYu4j@5&?h8gq!kqOWls$cM5;0z{nj{z;`I|f>W1D2`WhR?Wy?opzLP=X!m=bVDzcnVwp>7IB~vpV0V0o_diy{Tg*DS7eHl__$N{JM40G+%qhJJQ~&+>dIG4A^}`{V@g?_#Cc$D#yt#cTQ16pu<iM<925`=b4FNScByBRELZ6#c@+fWeGElVRGSH0FhKQNNo-}plsv;z6Lzp%ImObxPi!(7EZrb&%7wv_razU&#9AJhXOf3z>*CFR`pV$9M2H$0~?)jFdz5>KUil;LDJMVTe$GBMPgXU?gvSTD={7mZIwod?RaR!j+)~#AsmaYEIIye+LO&vvMa}LqVn)|#?UDJ0rHQF&eg@oG&}NPh|;nngwMdhvsWlEG8;JMs>1-PlIjuKx%e-yZVc<#HCU2`URjf8NQ)rW1rXk>-<#lfQNDu#iLqeP&%s;)l4#Hh3Nbw6g*zuBZIP9Db+u*C_hK#I{%Jj^yVelN4YQNLg}@5+A;5cw;J66p(@{Qh0ymJ6v!tO#lBbI9(%{iN3UqCQ!M$+?GyU<Jq2hW7izorl-A6Z>&5er(Av0wJ3j&_?g#*DG<{#LaP!Kh)^Pa;Tb89(E`>)~t=rW&(zsJRkE0nsM;m2ZF0$>0{F=P_vE8+s~Oumkugv|BS*$#m(?wEq1;j!>r7a<?h;P^|i`O@j+OpNJu^|FT#6O@L9g*!`bQR52yvN&OgfLr8%e9~12$7hvR1WfxBYhz<XRaydNr@o!?h`z0akzdB*965Pwwte>-$tmf|_C-3&4ptHxSUp{2g`+oUo!KcPmCIJ}{H#C#@hFC8Tr+b*hn0rkEm(kGZUy|8U=wA=KfZlG*W#im^l|zI5dOcc36G1k+k}&`Ba&{cQ(Pti3-b{G*j|{Ld~ds16vMxeWX-P(ftYhl16Sua+&mQzb%sPQ`x)NChi93WC$`Q{dSW_&rBKDJ$|imni!E5ZDUV;+mZQ#wV|Lx?5s-{tnYPI{=y-!IY~ut$A-14^8yf?p$UhK+HNkUlUW#6Fwr&a1w|wwfDAc|&N@Yg@zTnK5U?{>(JjpQZ$Fo~*yQCedcpB>`siWw?J$We>^>jZ|>6AX}FekPo_2h(ou*W7IZ#rz)CRFblv&7Mw>!apnIfpaKeuk2?Q@O6Ff&t2j(8Dmh)&4pvOaf}1lLVlVLdaZFwUuyoziGC<JU2jG%ssLeO`;|s?<9xtL?;QfqhaN&Mb)BbZvCeJ4-?={)ER7K2Cc#3fV^wTcOiI=edhTKCyfJY9C(cw694U#rB{~<5TG4zAf*0hT*t>pCoWSHReBV5_!5OG;nx_-L)12Xh}A;;r#WZM<VvaG?Pe<NJy&s=nZf%DYCyUAJkfr)SD6V6iJ7Qip+OYP@Rn0%kfuN|?Z;w$MGk1_4R>fGP9@B2<2ixZ7iVZn#{Mk{V8HkGc@F(vbV8wPd1*_=m#@xa#VDM<6_)Ojd79kgn%pf<8we~a^fzu9gtEajsdSiXggE4EI#j}R0z=QE5WrgZF<u|YSL%1<StF6=n}bT3(Kus9w<o6|uzWay1-L*0M1av#g?qBb6$jkp>Y*AHYXw2}%n+4ep~T6KLW$?$1=wm=13>(;oa<JgULn1*^^eK6pSKMGHQ7?i49>mQh?v1WQiSVw#L?1j4V!9LX)u1H9><N3iUNrkzGRSKqEbqVUdPc5lgY@I#H$unDTFh!n@tfUrmzR*<_teM9OfTYwu9$48-IPUOQy~u!N^la4`;HE5Mw-Zh^!ONp#lW&BnCHNQDt_PS4;xH#&!$~3{5aJv4!EtgE1^ZjhH0@%K*_tw{sILP@p@2&c8$&Zzvqa@l&xy0DZxNTmxj=4QBLp&qkx`&^(r@%~0B~?4m5XhmsEc{3&Wsgw^Rnvpi^8Wn;BNNo58J+O`%PaMnnZz`tsey<J^sj(@Qg&-d-~mhELGc0g^(_W{H7ju}$ZWr|ue)kA`EF}4{IpKv?dMENmruK<X+)_kC42PGs-l2MCjL8zoD)@KsI1qdEo2^d%j+R+DdADr(AWUbU|v^Oc~_;f&k227$CPT?u!^X@ci^fy*ODSz1%WGatKUD1_UHq{!JHM#5OE8-09eielC<Gva#V1-rrqJl|XhIcX0P<BVrqAPYa0es<c7L7b}u7BDY1u)FSaEE{g#4;k_tB$zdfn+B`Y;pl^9bj#~YR2>Fulw`@dmp{#FMjHP8(1BFCjkUrI8HgRJPJUB;bS_)EW8G)h$^S17z02r+c1?tCb}8enLvUrEF}<2@YF!RmPSD_Hfe9$B2l)bG+}zYav5SVpkY8++;<6x(c37%?@B<jzjxT9ZIVN8=L&{@?uw3A1I&ZBnaOR49cDPaI;YkS$Vm;(sb{_Jt)FaMf`8F^mN4J3<Bmk$(eBG4Q~C`zXn9DV!Ek9GDIo4K-s4$v_<C68uJQT`Tn`e7BV0W`8VykQ>Z{8e;~%m^!^z18Er67~p^9Aa;1mCy`N*HZ)E6k6syHdy?I^I)P69`c`uBSPbeWemf+HHT(hCt^jFReUM1_AbaH?cu^gRqGrWcaxAwap+H~`{S#xB9L4y9!r#6mN6bY=yxrX?a9ni`<kM_ko4L;aOpzS*K)m=sCuP5q>U6UX#lNKkF!+Db|Y&D0tdlev`K88u!WFABcuXOOxm7x|U+UG<%Y07xL+JJL4~Uek}$VDKJx=mxWLA>8}0drwZ*DyY<*C(?EeG5O+>qxbksG9Za-K5dIE0fmyZkwjI^6KE_z#~3|%;Y%*eqb@xkWhwV%fF(UndfI11HeU=ZAanSE;2+Tdkq4^Vbj}3sGX}aM6slR?bpZ4rl0)ZW{?T|UZP`KwV)IDGd2HtjVioF@`9uKeCqLYSHDW1sy^uJdnS;H-KJ+zv_Ap=@Wld%qhe$yKfGL9<eHBSjpwE<74i!v<CnzD>&7=YJ*S$;b&<Broj?JPPw4rPb2fJa%>nehdEhgxxa76fFK_ovD;PP~DCOx&)DBZ#d4QnFp;eSVg*2M~lCBcGZXxbT5`bRZIN-gE>i>)hWjOE=9yN1STw9tBp9szl3%r?d{A`w<8gB?2%)^0`bg$V{MI#*T-o9F<+FMOBxs>eTJEVW0+;KzlVE&lc~Hc#$;7LIA=IYWH!HSP<}h%9sywGT;%&cf4a?eH4tAch0~&~8TF-g#{}Hdt%l=IYwhiWE#ur-B{f6@k28(F-mX_5_PgG0bdp)z4@p0-ggbi_mYczcC#2<!w%%euyriM>Y$XJtZ3p&c^mg^yjNYBII1DkbvQls2>_mGXK;@T%Z4nty|O46UP0rI^4s5U-s~${YVCYBVDr5VW|mV<Pb(nRwh!S+9eY^N08gbgR2W%w+rt(t<O^tx;e>6V?ywlMS0Dz$#U-kJ$e_^rJ!ArC~@dO@m7jq-uD!Sa`z2bK6hs3u=DNm0lppM2nfm(iFnj&(4hsj0I}B3x*uKe)b_&}4$xvj$*_Fs)M?tH7F4E208S-SQXI5c;KfG6KqHscc~SUZmuxvW(!D(!<xpeb%VQNRsVJ{HuBmbm!3p=9qhT|*C8!e?;ejdRvMLUmWKanQ@ouefzO0zJ+3}kUp3ZH;Mlpg%PP1y0jpa!zhnPzdQ`>V^HtNoaNN+DBo;-bBrLAUH7>z1{1Zhi*HW^Zmbo1pfMQQ`6B?I^bIiS&*Vb6cE%Oy-cAT85XC|fg&zE3bP0#vBOv}UnJ1hm4|*HYb2(S`Sw5(6b}BYTN{iboH)H182sf4Z^*WDwD(VN)&1laIxAP927vp6YKZ+X%GMQ#F<B@UZ;<r#_kZM_%?1^#7w*=xO_--TVb&_9TrVDP#~QcL`0OC)5*O{5cBaLRJSb<VPO{X(kmTthkSIVl3NuQH?anC&mCS#y}%(=7xk;JG2|Ehya-?Q_+TAW^s8l#dWZeLS(fVZRqc_hjMy0@^Zjt2nrz5i@^74PjoJo3*7u2b7Vz2hui)jPGm<xlqsiFgR(vzx6<m92)-=g9*FNh%5^8b^f1F2Oy3V9{FZKt_k@dO@zPJjPytT+8=^ht&v%M?gV`-yI{|XkdFRL-fwu%<4mKQ>$VG!uYA7V`F!CA{&$xK021TG@N<t_fD0Ja9SM@o+ik04Qsw8qy>D%O`j1t0!+LPFI%#W)exnd^@*A-q3kWl@<PEf7Ea1)MY9?wqnhF@m)2+*|prXAbi8_uyAV)6sEN@JeUTl^>7B0KHGzwjS`Q50zp==zbJX&$OcTp;+|cThQZap-p{kqQpgQ4i>`icfp(8o(+4vl+Wub$-wb?HH;7AaET>h{EU9`7MfT60LXm^^8|0)oXQ+JTV~+wTXPp0kUVMsFrxGhd3rbxI}JMn%hwsM%e>luYuwtYS-^ZUG`%<GeU7F2hDv}cI(Vm=!enUT=q2y8w36d86BzHnk#F2`+cm377K}=QG~DOg!5QJ2WEXhs2&epxFLCSl<m-rNrND{+*An~Iw0+kI;`8~w^XQ?*{+XKGKN~X(>NX^#{wo&lsEs1Q#JXzEB#X?97lo@jW3_3@tcs*VZY3Lleeaz#y~HTGju*67(y!Ad}#cF902EoIldpdcBn>~A^7t*+FW&`Zm2KoKCzUO6!2I>pnC=((bwHYK@h~p$sVw*nUK)0GeB1ey6X=rhe4-u$~D<!xD#f+r66Z9r|&p84xCrXY0U=2;e&XQ#%KJ9gq?SP?wWl0SIJPWef#<Qf2v*Bg<!IeGxN!+SVU8Ymu&j;&j!`&9g8w!5WfP#e<e_l_vXL8Hc<@O116mW>=>#;M#mjGLzNH_SH}=Z#z*HY_M#jrn1Zd8@+*w!Ec-=|<Vj~xKOvZrlLhz-LtL;5NQptfN@gv<&1dK%)Ifetz4P0wMJ7}ATB7DPF!*Xx%rCu^jcX*wacq}zZ^mf)=`d?+a#*eC(6(iJb(=Sfr;C(8h1;(uyTKuEY4QfqU!`pcQEy~IO*N6++C>szt<qi7CCn$pOeZm1nc>eDoaanacb|24B{(oHJkp@ni48~^gwf4OVf|LB&@?9F;o!#0R3}7R^A0i;Fj!sy!2Jl+BraMVyMvi(#}Ysua>#%Co#!h4<g0Jn=&|s2lkG*Aesl_3u>Or|2|Ks0@5i@0KLL7Ym%P44_V33(F~s*u-=PA#!}h(9uuwxp4mOy7UJp{%GWJ)hakh1VMX!j;8zisgAVa+XU8Y68d!!v&zTERtbcqGk@4ul~mZmf+RWmQe(1j7UYfQC&!POPNh?PXU9;`Dp%-XeLUE+H}HTzxO?b1DN!%SU7LjWC3yKB{fiJXR#uz)PV0?A6OD!E*?lfiI6ue^A4>lsq2@#}_f-J#%7Fvjd(DP<IbMc|Ra&uj#97*L|Aa0RG38lx0(;0zvu69EE#@+}Jw?9)QPh+^xd1D{N<B~B9Pf9EoNc&s0kSC|M*i7Lw0aXX<8jg?hlOJzi8J^K!z?{9T}`T?xAq=0ESlZ#eiG9=2@QF&r9xlqSt`jC{^A;Ixpm+b(SpD0R2Vw_nSH@_A~RZ6@*+c)%B%Ba9Qk7s$*++PeJU;uRe@*Po=LN?dG8h{D|8&t-DO**39S)FQu4#X65?Xi*VK=v?v7)mUg=EJ)7%yc@&I-xWA)U|6|*NOBQFLtl0StZ1-cQ;wa9KB0Z$%c@zU>$z`fi`JkdRL3~Kk!HTu6t;zBGeJO+?n|r1D~?8$)MR@U-xPRE^KLGU*865aW-2*fs$KYCu*cVDPo)?Ew!chTd$Nk_;9vG`0_pjTAaBwze@T4dfR!DIo(@L@N+oe4#T%6nnaX{BPeL_B|w!HKMNvIv;d+LkK203EYWX?!ho9cod;pn!}o4eFWhfoaH&i}6tUJar!)$b*o=7C@Y!+}9lKP>Pv8<44BPW#O^?z-U<as1_w3X?HRXxQ@hGI;$N>DCQy?VdJavP*wEKJed|V2AKwg><)9#BA)kcJwF{XZ(DPG<V%8#Fu{@7`j(JZGPUDa@i+ceO=^&h}O-2t*3>c-UtB8D8pRhGI5zhmJnH0+SruGIKhD>sr_Q$4^S1{b2qxwpmBZJy1v4MFLShZgNX0<V;?lt?eVblT}8NFWJGCzj1bL~nl*a2AKV5^tiDN0cjLtj1GR?t^~3xAO|ONH%504OQP<8=joDc!}ahImTO6&e`tA{6Mt)0rEpbCFj9zmGNhN!VdXsH|RT`{;@@7rork?7g3p|cVr=eYL;lB6fK=el(LyqQ7%v0=x%Y`oC=3-Ar8=x!tSpd69m8fQ%*4beo#qv>}l{8ws^e>^}@Q^K?>=!vpv~B-`|H4K`7U%N0mVSifp}H;Nm3a-f<)WxBdo@${L!3iPtUkMrv4wgCAg-`84Q*EKQ_Q>#M!*um@NIg}FvLs-jimj6lySSJZ%HTi3|A$h?u%m`VWGt~UVPTHhfytG2hhvcfL{h;K%sX(0%@vw7;+iP9I&KsFZ?M-jmE@|UJ&<A9A*wnH*yuK@w}5eG2?h%6|(8~HpFW+=O9S4WFo8BB2*_NKYzNaGo2JyHIqXoHP8LwN8r%cd(mpM5;>$ZGxeIV59_1+5N?IDN<4<bK<#buEmt>}0G|Tmke^#k<kbj`86z$wQl)J&{Z{Qa0>8Gb0+c3-laRc`H7VRCK!&n&96L-}3<E{|ckj=ixBC#70Br#bnzH_El%LgWO#BCq9OrbY~s$LWTH-Op-3vFd_Rk3J~-yo-~Fg3#w2~qwyst&+t04Q9DrEI5MC{1QGR}{@gF2lfsB(oL&5cyW;KZM7OR~PW%JlX;MY52TaDkq`UM?r2H-56{{v)nlm>}Gl09Z`u|ceF5DGy{Mk&U<C*GU<bWJa$+n<&7m3=o-56w&c%~QACKI-ty{4iQLb9t}rs)Ggj#zBQZnRDxjqKHA=I%k+YKg@Q$T|^=FM&#A-6^abmCM*J(7T!JsT=c-#ttz+BbaZVZ0h6w%Aezmw&s_7{T!|G?2M|q_jEp_zx1e}n8_VB*mkWm@p0OE*C%kZO;6r({)`i%duwLs22OSlgq9yUeDUt?p;-p{xN^eK;FOn)Pizc}m4kw>>=NiM(#yoWa_)P{QI;?p04p>w%76kq9*3&q-nw7Dd+6}!X8p_<;KT%dD)5fTFR<edi9O*JtZ!vildYlc)B>#O?ECkrh48p0gvUKwzd@3pDG2Nt7sI|}t}ReFHN4)G2!7}y_VCl4fi<Whlg)H0{LBCOgq(A|k4sE<mWBrhzv-WQu_GxQ@t#f=^#xhWJy4$k9pB2(5^gFPG+~!~N(JVZ`wcG=bH_{wi=;6I$GUM~aIYsJOLBGQ#+NybuZwscH2r~6p$JN;qX@YFnLW|FXVJkHYx&)ATW);<%9bG>Bu+>J#A$g*Sb`Xzkh?SoJxAh05taQKWXaF5Q~6LkBW4Tmqf|LOIKn(I+-Ji*^9*_2AR4FVuLsLUbrqC_RVBI!W0fV(y*!XqU&?Z5Rag#$L=dj-eWKdFx=mpa%>h0O1?%GJ8coAd!;GJ3*}_$wIz{v;RZg$8DXVg|&^pPZ-bV$Kh-&LCOP54*BM-#+L*NcS0pHPV04N2Vwl9*EA0eHQWl?Gsj$IqAJj0m2eP<2upNVwakFxKtYUZF9qkpZ48KhB|zlcd)AUx&(tz0jvDnwowcmOmuk7nmFD5IH#6*5>0fMP!>nKj<m4U)@K(7axt?o(7@FD-JNN$Crkv4215uLK3R8G08FhLOZ%u8L-X$xpJ!kTj%<5cb!D6nJr`c@pMg#rMa?1Q_G7^+y>wExi<J6Di}O<t>#&MdMn$cG3xKYjH;$#&eaw;fx?yuZt^RGfs3Irk~_YgP%c>4zQFq8eZ-;eQ~7*iASW9fq5@-`n@b)VtM=!kkj(|`jm?CFMs5RvBd09|HP}1G<_b%aXdy5lNSC{eDZQf+(vsvVWiODp`e<WY_PY$Q2ky%{jcsY$*$C}_b`1?XY->7lie{x_6gXQf=uHT1Z#H+c;n(;p2-_NqSI~+^^Du?=B3(hJ#E_g`6*1BmfWf5Ol9mtX94Y^<lQUMEimULS?<oFIHuODEcGU1nHbO0sY1mt#`%fhz*U_Rv>#n9$fW!)xK&Kmuv~lrQvZQ?_4bjZJ;V<corZ+#N3I+0pnVP|JO!ZYN<Ff^3^HwJ*GV;wbn?*V^Fn@va#Fuv4!>{5BEnMMXwFOkXi5Pg8rdb$6j{<txq?b}*FJnNRVt2w++L^}<ImYm4Uobv;@&#BG*YXAVTm2#(H~blEXN+C%EH837luc|nJFi&arx<^+I6M|@SC{V;^%0Eyrbm-E<h@eQ+a`27+y_JEw*y{*Hmb#LH8%~;5tD<b-vzqohD5l{IayE<oo~}M&E1%s}?Zd-qInk5LqgWdAY_ffb1;y7VaMgxR_*OGDk+1+>>6y+e{*%1_KoZI+53{o8L{MDk*nAM}=oeoeczawQU~3<<jOPQQ4v;CHa`h$~3%AePW)5CX%>wL&(Y}XQ_ScR*eZAVRnbuJ3(AU`a`4ElH;-U+TK`PLv$3E%L|{%$>0Rn5B?x&;4t9EBR9PliGo>uP|CUIGXM2q9pAZqTn8GM`L(dxIdY~CcVZ(S0Ie-%cRx(3pU_4XiYWnh&B)Nw|7FwecbD;+x}byOcs;%-%LEwCI9j`R!FoetC$$xG3N5`TL6RfDd)aamsSXhCsG-%0r|xDGor*jHDup~TES^FaO^0>oRYwXAO}qLvXoA0nMs&pO3mG1DEA&x#ao57%pQQfWkF^3QsUTTX)i!S6UjiW%Hk4VqF;vdD*UtD~Gj624U0|l6IpM=U@w`ODgGSC?Xt$PO8UIRUxX5&ambxD-AuGOiao3%vRAe5NdZeEQ<U21(NDGi)hlm)!zEk0))MkGK=2NQlPAe7rai!kHy;3tpJ#a7l8`2bakK2Z}{!ZdN86MoZ*B8Z9h3{sNXA_=-%mr5}-hd&7{qpS~aiv;C>9A~C)aFRu4C(S{VYAUF!HSG?PK{eXVDq4F{a8eaV)x^UmmHMJW;DN0a3=`GA?^3+y{YhIwmV292835=BS;al_}Oa<*KP%XC7oD+Mq#q%RG=n8zA>V1tMjh!MX-)KhtBzVjqinKk7lOK^?dD9kui%|=73;BtnNpismX+ZiX--3MJ|aRr_7jy>P58C><1PDskuBCdnLEfsHn!WNj~K6^Qd-rR37C52{;ny0^J5U$WhK!IN@=i0qW7!1TT;I8qgsxkhI9|nkEBNjmW;rxreZ>#zvF2K3Nw$_<RhM^^g85U+t|1{Ti1ZXbq64qBM+{EJY;XFnTFd^c`1^I?pBMwu)h9VC$q(fO_PwF3r%VyH-86yuWzCRi92QR+?{nH6V+5=VaPr$zHQV799huin+PPOTi89LLFlJRIWTT{>FWiK|wKt)0@I0@!6K?ceq9OBb7#Y9F;u&fXGK0F51nc(wlGlC{zdkDkW`Lz9<StU!ufPEC}2p(T0{)F;z6U*Klqk39`Gk+yhc?DaGz6Dv$NSi=f<9I2ZLZ9UxUl5nuO*zB|YZW|9eI2*jQJzU`zwY`G#jKG{S0^m)>vC*S$4eNyrJk!%%Vi!?v!6ow84?~g|_i9cl~kbqZT>`}L$hpl{2ZkerXt;SmrD{mLred;6=Wl10+?A&99Be4g<^%rfIlto2P(nQ=lFD1<)xEO;dVPIA(In{D<)(@_%Yq-<%v`JP+GY6l9pQ>va_D$5I+(b#@p%7~%w!#N4&^>55ciJYoE~N$+$fw6y5W*8|W6H_nyiYGDhBAM<q;`NHUm|7L_MOR~hLvmU46EBk)>y->U6e40mN`)k17%*rhNM>rpv7`_)$5AS9{vi*g@!PtRimtdNVDi+;18eM>&vR<7i4Uf1)C}h&rdLX#A9^a{gd@)Dh~3Yv8=CyG|-AWD-5~i;>{P*9*h4qs0!*L?ez}^>aXF*W6M(LRKxI~A-+eTo;rB@39p(CY&ru2WgUQ5O}AftdHxaSsp0oLbz1i%|4;#^7Dg~`iE2jMma5Nm)Vvgh-)v~ww7`5J)GMWutA-X(F*ov9i(vSr$NbrOr1e#8z|BI5$ZI_J8F<J!aYbDO)P7r>46Ze^=AC{tV|m=61vZWFtQZz8MqR{fHRA>l0YO@PA=-7@CLlM|ftS&FA}0_NssnldjZQ9?3>!`5%K>>2ztpu_KP@&)L{e-&azzZ;k;0`Tk7d3+Dv5aG#E+^Pe*{!g%I-Ye<`rbfqJ*tcnIvJ$76j!95TwbhZ4gPQ_Brov_{;JI5>hxpF1^}5Ar;7T79OELWbfCJuLb{8_)@^@cq!<1X+MN?I{;|nc%R<cs^G?~EnnkkDoWae+~aY9+GOC;W#U;f1%_kphm%szIbz93Q^()`A?X*HDSY3Q&=kG?%)E!II~z)&<4+t$iYD<Ql>T@51(}6_^v$d3XCQ60eaka?YDFQ)DX5;D5>%e9oj}4|?oU2EdJq;QJqe(<9j6Iwmj<RlnP@N|B0!bPNQ7n?)V->f7EKqeu2Qas8I`eG!QEJHyXhZ&6abE$jhm#SsX4;*_d2%tw5?Wp6S|uYqv5nA#Uv!H1T)LA6l9za`2XBGJDMcCqXdHUUN7@c;GZ%2Sj%7Y;pS8UY~y0cSct<AQL?*Ro+Ve6Xi{cRDO*Wla7gS>VSqmQtB>M<OwNyZZ~lHhbymx*e)N;ND7GE#Ame0LwipYaLqh1)+u9R3mDQ2zBbs{&%zGj2Zl;Q+OQEBomyet)MbeKQdjqX0#(4TDwtjjGIjLXx?WcHXzv?H4djI)VgaYNgLH+zN!v3>_3Ymew(l=Ul&-<!9;CjjKtCz5_-U}4kl!cw?;DnZb^t1<n30AT*-~`?*s^WaXU6wF0DfclhaIJD!GcYzY=v>R*WJZL%V*rc3tuM+NPY0<6e>;brjc54Sg9JRQw}O+#$!kiK{<d&s+NZIn|4tVIkAJ-!Q(E}THB88k%jwwY<DYVD+s$K)3I8^XKd8p?9On@Zwpih6g(!(Cjc_$ql(n>TC&w##G{oZQh|#qH2A}V&GZ!xJa-P4G$*BqzpbvUyG6K$^pi8kCXJu^UP2s4sBrZK9Hj89_A<8u%!E9&I-PZah8K(rh*_kQth=)5)&Nfxfy-yhxHvE42eq20}QH4bwmxUcHga-dr8>5mm4%P$z<Z$ycQzNpN{=Vl+02+Ir@#R*LsFlS~VQw)<)2r7i{d*_14aF6Y!ZNA*rGT&XFlxe1A34lnW`dmQ1<YWdwwYWrNra!n>v*aYn2DKc78#57PcxsYM(FS&3S6@dPLZStdHR@cR}$)!Z4!zKZKyoxrOjw_AQ-;z30Z=Z(Oay5-(pHKjEk||u!D=ESl6+|CH1whDVi9M6D-;p@Rn9GFt7eN1<GnLn0ySK(FTOzOi1L8K`(J*UNGy6mFYu5<=Q2G9MC>^QYc~xUBxcwjv&0C^K1TXYd9}S{=8!q_;<uQ2JSiQ3^%i-=$&et&m2M9TEsv%?D;^PsA9DX!X5sVNuLUEWmx1TomC_4MQR@Izs)r5yn4*b*<q_R8#eqVVf%TN_=&SqQMm>rAM-RMcq=bazQDyk<RkkxYd8kagFPF_B;t(mIS;V5ffD7PhEEeo7XIeF{&i#qDe$Ow9y9ue(t_^wHu6rW<}%b>6ucsO|CD_NqT#r(g}!BZWnluCOncduLbbv>yVN~jR;8a{<x&D!=i>WAQ}8NE!Bo(om0~)9S)l|N4+9g<)<G@eb+wgsdiQNK0OX9@P)z)k9sLRdODx@3c@>P1cwpN`Y}Gy!%-KOQuwO(1RU#j@zMTdYUvd=(u0!1i)_+BqT|*-h!TuQe#taUI#?H7sEAb7T#~PTl+_VhvaEudYXS{l=4mYwV*u5Yzi&fVHdKRgGU`x@X(AOkMaeSVui|AAe-amo6CWO1m^YZ-;=Erip7foLC65)qg`GGEp{O739i9{P}M+^l3@10l47RuAm-ozG;f+I*2%!WyZ#x|r)6?eicr#`4$OKK>R@h`|6x%%f!7?}uuQz2DD{n@+VkOzi0gQ^{pd`?@}Svv>glxGiGHPX_eqn3t`REsdh;<V}-H!{f%bn?e}05Z*+#SO~i9{)PHohPI2MAZMn<F(82m(o{6AQd|b4kkZuck&J*a}erykbDD+hxaO-ZSd#D<>l4w$FO~5q1*@khLchW8j%bqu!Q$wpXP2aQvm)65=1(qSg$(_Yvwd!;kiJ^j&i+}e7m!zs?n>uBu*8vLYGtd36Fj0`w^vWeKuXCfLam?4eksu5F~GxWUS|x9O)9!E}{%$Xal&cbQBg1szV0z#31}|Xhr64p7*RRaUi%LY)q>p_WwPNoXDCzf|<-XDp>UBlMMUffW$+Fqg{A>k97ux)uph7s_)^4GUc_R?PpsNcL}QpB+X)w0g0jdVB&JW<sON4>-Q%RaQ8&TCHc_;s4(X@rZr=@Wg_MX!yVRF_0X;tn7DQO2JLd@_^P|cYJ};1lBa_i=9yq#q;tS6uynKNU`<v({X>HywsOUg!NB6hu`>VE2U9!QFl}L+%Sl1?Z0wXjfkcjt3U)HH0yIVu-3yRn5O^g6GRgv8kVrPFMlt_0bqdf*02bu5<rixnAt-8m&d%R>8r!gXs{N*ngc`KZ24nGB&PZMliXdB3UW%{l(?$pyhw;~tKQ}_}jN{&a*b{9NgU=1DD{<*<;n&^1$W_0KzF_AEIYl2EheND7|JY~beo~lFZ#bDCiW-KN;!Kdnfhp3qRA^x>0(J-`$w%3W|A4Ml^ERc9T>XRKf<ehFJhS(J6fWN6UBGW3X4yB^!20jR<`{&Y_AVR>GFHcZQ~kKUca`vf0Y~q=?)$jbk{Z36QD6n6^{0rV4-mLChDtp6OtK3nT^qifk?~B`i9q)oz18gELxS+m1cL-s<<Ro`Ue<Ce@Bp?7BKa)TN$wAHY`DzzMbHq1(ZkM9R?nr6GNKcZ%Gf7N+v8IhkbR-Hiy0U6-_lCAN$2$EwwrT-K#c#n7XNs_+9qvsKzd2~C9X*JY9S#Fo+Wcs=hc^Au(N0qKGH#MBC#9UzY7!pxdik_OH|t26W~b~$RAb(C($%wOjAn?O|%6SH58aHUQWx`GfQl5j~2darW<70!43Jzi4?2S4Q9>;IY{M*Gh>5Ql{5l;Nd*_aP_OJ%)Vx(UCxZU7+wY%^!8wT6CRf-kk1e`l(sCRQg8N7P_vAY?&N(k4I34efxgAVNpLH1$s>YF_vP$Y99J2ZWa>--DW4PjNS}S;TZg!33m@Vh`$eU5Ualz`Is6&7ui*Hov0uA#+x7mMIbNRV+*OCShB_khU(pW@Y?+v->4LuxpypCi!1kXx64pFYn8vaX3)uigu5&4Yxn#tg)3Lr-Ahxt72(DmcHjx@Xb^GH5#nRxf$PiU+ot{#$iko@(QiMi)Jj?M@_LPll<k@7Z4GCuMKV|6#5qFM41Y)aS?lfm3u_9RfnAm#ZnJ0*cTup4Qzc9bdEA?leykgs8UMOD{ajs<&t+Z8MF!c1@lqU`bRex(z!mhN7H-@iWg{@0|u*IDTWHKmt%zB4@o1l!(j-<<GAIJJD63fMW{6`|xlR(;}<Wib{@b2#oo@ZhY?gj&$=_WOde>41_yK(j_8;6P$;AljM+S%`fB32D)$;Zew()XtTbTt)+OmBkc1P#Ue?GUNcM4rz6*&a!RajrK9Vq#mw)qQJ-g(2(oDZCwpd(0V^=28sx9s@KkLP%(%u<wtW!Km<dur`Kd=f9dpuH#?Gz?R!)QPRwhYC<!VS?^|q}v24yDFDE$~wedJC_)@(a852CX`{fgGOCddh#lqx+(Xmo2`1{A+vDn@q0{FV6B;4(jle(lS07l!``4cEN4=~@};kz8mPXH*y-1MsjIxgH^mra}iz>4xZt1vG-Rk@_CER<?JMvg*ddyFUAT8S>Aqu5fX5dJIy{W8cC)~L-ZEI*f)8~#EaOWKfh7sN8C1;>}O$34hKA*R-`>#h#LuVa|S(Bv>%eqPOp{Ri$Q{M8yBsF~;dH<5rj|I-K2`0gJ4x7Nb9(3{2iiNq{ba%#s)=-(?`2n#WT3;KtEu&omhUWyB`1dYo$c9_T5Jiz$_hP|Qrm+G8w*K>j<Dq%K&E<+p)KW~O0w*eX{2)K>*WSSX}|HxT;)});7zYQ&PMy@w>HJvh2QLm%1t3+rjT96H$61c>YiQH<`GqO_VlY$T8EO|R38Uf(E96Is83u*w6TGk8zLX^@&&QF4i<(X-H^I&x$ewN70*HCU7nHD2zu59>5g#9*fG(<;%6Bp3S86;}YSt3I|A+ZM$0c_up`<DPySEQo_+cANYeqFG9l8IH>Mcjx}y<-3Yvy_1FYbnfI0F$9j3#+5@2ur6V`zNGrmRCdFwlXbq`2yvO=>nUXXx#GDkRIQllOH;o)b&-M%`Cv#(7d3$F-WtMl|%udGu{jjDQ~Yu-K(CK4s>U42B@dD=<Nf5(yHD!+j)&>3fvho+<;mtsH>&IbV+)avT8e%J8-(NTV2?LZ$HdS!HhVU<ypA6%E0H57)g%@giNn9!G!3)MYIv5CLYiaT!`siDq@0nYdvBl(Qs%2;iKURfU=fWFC|;Z@-v@MHR`3B)#MdQfl{xvBS$3e*SIu^%P~k@eKqY)kx5Ao2R22ai7v3FmccB@k5$7ejr^El-*Hp}dU40C2`K7Znfoy$OLy-xB}8O@z>JIj7kuK)=v?L~PGANY4NSl&Y|hS0FUf(iU|j+nmZDv733XVYpC@pRxnkQbV>XghbdF|?+n@M(kT;h-Bci&>py815!<R&k=BqZop)4cVHCOTrE{P&oOR^5e>TveM)ar+gG0`-uj_HTuT`kzKC4qP2MWQ61csw2Wu(-xrNS;+BFI&Aby>TyetTM0<Ys;@oTb2Mgu3VXE4g&&wF!9nzNdlFJ%9A|X_XsHO5KSeHCT_<!jbw0L9d1MfrhIh#QexiH`4<hG%*>I;W@bt>1#gLPgsn#-I1HVVdZb^JNZ}KH&JjBw!NP5-l;>(7Bc;pW_!uZPVu>QE`mvAYp$9#~|DbO!E^OqS3S;~Tm*$v=yrHCmQ|}_gBV<QU?hN4~VP)&j83%=1B_nyk2Rvd@D_MHFurOu)f%45_H4)Fy=8*ue@V*rderCE*EX)zLknMzcK*W&bv1r7pA0xq1e1^pNPz(_J52b{4f5-^qPcaU)k+)LeKsnDv(AzR$LRD~%!YUN90N??@xk4QlwrH+IGKgvz?{^OwGA-c|1KzjI*rkW<Jr+S>xX>MN?P~9?A4HaE+%_VT3(0J|Y3wu16BDrw5A(+3<qMnJI3En-A`djVI25~3hT61S9_6M~$C2kAihHt0juk=~#u<^W;$-u1l3Jw?qcY}TQ#5k}VgYSqT)_L@;Z0sHM4$1nGgB}}Wj`V)kO>$@$DCn|_Y#-4a0fM&;C^T_jbAH86DE>()VU5WNDq!#GX3&nv1e8`Q8w)0wZ1aJf50#dI2!(|uSG>|fh!a)6r^l!pUKKW9>sp0PZDmQ(vH$@pLk1-p(gfnp8P3Ritf;S`jg1f$QIqrT>exM*SKO8e^-p+VKnCE^_m<On0SvXl?dOX#-)?8J<Qj@%uNE_)PH<KLZk2Psx(H&Q-+GTPSvu%*;-Zt$m?ZtBKJ@;yxfxsw+;;njUSRn^9jeHG%n>19+NU~_+ON!RH<nU%F{`TGXvIle~O!BQh@3|#GX|p$S7i#bb=lGt{w=3H{Z5zYZ@8<s)S@pFf9I~SH#G8j9ak-V7fDj6O3K8<p}s^e^E`|RK4s=E!iW}<Q-eD4Hbnq)b6T&L`2A&odStPJ(%+BSjqIQUOBV1#dh6EidQKU{!oV@30v=qY2qDVv2ejaOMNPYIaAwShqa#VkL}!)!Rrw)x{q_g1x=&e!<V=P>wuaV&bbimP=M%Q#1m!e0<Mp<#RnD|(VKcsW1#!2k&&~m?_zt-In}oZ5#c%91ONyDGux=?!W0V=WPMpdiwr5k1z;x954(_{7%-F%=2RKsXap9xv{B27c?P;A#KDR*lbMqkq%~y*by^0!xEaGOppzy!6897$YBq=O%$Mx7o(@Xc+>o(drxMZzURv+sJF=)E(F%qM8q|z;y(zh5;omi4{?JQhbWYh1-+$EmH-a143_bCShdf#A0D~ETDc?W#rpY?}zZ*es9KSYkntcUvw39sRN1mRQ1Nt{8&~HlWWv!c*$|^P?GCo2-)2deVD1=;{Ujc*D+4Cc@CM8fDDeXs)WI1dsL{(4%q<;Q3K`NrE-LRlFmzaCa+<ga6f_3@_-uX)~y4Ubg<lGa0K{$eVET*zz97dqJ-5bf{=j=l}I%GX^#E+qOkZZU7$V84XR%owO-^aDOfsfkoz2os7O$_@Gw+gEz49MEh!zsHQjAK~&HS)xH_Iqj&Q>V8v<gjt?Sc~;hU}JeEiMCnV++jLE70iQR_>MM9Qp51nbGg4RMoE6r<plN<^RMt5VUtHR>*VjViiQl`Jel>*OHrz-jSdYTgmXYOeF3RiG|uo4qeiEoqn0QAw?1wO59+KlX#TEN*5_-qW^oDss8qH^350LV`%p7f-&f{%y^g^_Io_ycN~{)??a3p;JlcHZ4D~Ks8<Q)xX9hVRpf)c+>c#}}M|A)3e|Npk73JcWCu5P<3ynn9&|gjunaVGROr)kdcKJC4jX8jKg6_gAk#~Y_c50UZMkTXB5=_AtVk{?-aRL)HvDvaf$JSv8A{ZP|s<p(xZ{MUd1f}GhU|t(hC1ab~dX?FPokCXm({7{JhD*O=9at?OaWGD2yao~x=OllorilWo5f)UAj)C}H2l=kM9I{H34&EAHr&}`3vG);ZUC6#<WvJ;1qZ>Y$64x<!a+=}_+7;sS^U)>G&T9FHaHy}b{u@<adn<!3h7BD4v*v|nG8%At?}mbiI&}p|1NG-xCa?ljSJ-(fTvV<5CU=Z|i?*NoRHb2+5r^0Y@0gA0zQxUUIEyIO_E_q7)TGu|qLJY2t=p0kJ>2HNTBC$=gpKgR1?Mx=);sE>0!~CYU~aFVQ&0a}zH56@$GV$;2-JC|8zKWh4MnyZ497OxkZoG#2c51WDNNmwmuFZW3I|@}Ah2tcoID}{9<xaEi56M+JPZxVl7Xs4TKt@{Nfn~DP;N<#B=AAqFYtm0Ht5PSd334&Y|>v(kQqeHWRsaG*%dZiBqJ0ykzm`y2TwSB>W&fg<Pcv-xk(Lo*`9Fw3KEpUfikSVS08o*%@NXMMMF9-)4BUsq1j}QK{>fBQX?TKauwH1u&|6)HljKe!!5aE+(iw((qLJ;kwK2x92;~B86$pRIG?mgAgN6;nQTB?O9C|3Rr#TxU2BRm`ez)LnYe<}hh#+b{AioqxAMn|N)nUCQRqUKU*;)nApo5h1_~T&;6i^*aPYQMH{x)H(mS@V-J!ufMb{yKq+HD=`KK*QeBI8XtA29jL;To2(x4EY6z)5|v~yul>Rizb{&<8NwPASfpCw@x90^`z#j{T23F%)c8EnK14C4y8r}AK%goM>jnCFA9wRf&?F5|jNSx)c7h=_oRJSn?H=T`#V1PSYLK!sv4ixW^YGSp0e@1l|_AB3M3_t2u8R@~nh78cPbYi|lu`P=EK^S4fG#ubbEw6V1Iy%zdOst4ks&I3|SIwY#_X@cqPb|l-i5H1?qH?7JN=>{^Gz^wm)F4D^Y)WM?In{#p}j<~-c>bIc&lZXs*{s?1=>n~Oc+|fpS>2MSDek-Ie0hZyWikU=@qJ9i*0zYj<XHltJ8LL$3nRySVqU~d0le$riu1%guZ53AJ@()x+4xcOH&resh6MO=6hfpc{yor%Lo|JHu3j@yucJEk`;7fG@W3gNjCD4GgN7_PVS@p&UogTQ}V7Z4Th$1pNegH(Xk$adzKIHVS-e;fegRrrbX%RAiqwVF_p~QDOqy<+<Rv$9yQ@wLB3ukX=X3UrE;l5w6oW5xVxg9pcb{FaL^CNc{RV(-2hr(N|PJcrq`m%uz{#-;ZVPm<H2hJ+lko=R%Z=s~fg?<!}4V_tv7-(#^dme_nZg>1-DDjATbktWMZ1eCFA<s<*I7APqq>PtoQ0Ip`le&iK-^IX9pPpu<J{$NJ9U0VWto$#`>h&A5wTET}c?O#8xSzwtz_V0+JIyehOkgCrBCzV~7j!Q0fJC#O=*~?u5Woh$)qD>;?0CvJ*$I8_s$7r)9s9(}81?^0IHF{A6h`*6%rk4f<DK^+Jbt{9PJ6VD69|2Z1S%U4gx0v#|BbJS2kU1My-E2%t|dLf)v%oP#cNN*z{Y$Cv!;EVojxN(th6n1;;$W&*hIcSOyc?c#7B!Y_+FvW^2Udi_bbHdp?p3<+62q>Yne@vxqz8;6SM{pH<=M}-7eAOMTC9i(kDtWiH+gi%XVcc9KAtGEY&5?PY&jX>{nMvR;3b6<-6rkA|FBKkR@HpOS#)d$`iBHoe@D$twGDjk&j$7$OJNN`2VRjnnBo-5gt{1(<2=h_uI?ndP-Hf=6Z`dh$g^;>*?mlbBJLp%47}WD4Qp2GA#`nN(+C}PL3Mu4L!aU3O2uVPeFLtkQOADzhTc!HR(c>jDXpj*kVq8C8Aca7do=}>g46$#?nwe-h%Pj50H+pyNOU;>%X$810?60mY%Bi{-hsx?o1QrlYx>aVFeV)(;5?SXl*Ofq#^8x=Sxr}b1;m=shQJgmxV3`M2S2Uku~Hs49sFVx{L^)>XIhVp)HKaapE?vsLdya3x~A2(M)C*q>(J9%AQt@`Xh9Pj$nr+w=mY3X=4Jv`<!rXM{4y}E@`edyh-Yv9LP9BemjrHc`vRl2ZDpkBS{qHT{l_a<U17%i^<gko-|qt8H)6wAi8IO-=l$SA%bp1=Hj<4oa_zQNzVBU#vOcRMb^3|4_^CcOtT)b?j5NY;v9&u?4O9{g)ld)NJN{(R6a&CpzVkg3D?WGsfj>&4?amQN^$^k1Fs3ji!!jYs1?5RDZy42qGj;Z#x9;pN`Ql$1CWefAWdMDI_Uy)O8$Z$3;_kt3cJ+1a|0*R{fLJUxl7P*t^8TzvpcAHbf0agh@SOs+5efr1I)sCa4Kd<aFg>bD?~J|UjyL&3B3oI&fzm9!|iJowqp0K(l()lWzUaaJDv&mMo2V^J0R-Nes;L#`zsvm5oNJgZeR4Sws#t9T04LEFqpMFq>Pfb7*OTO2#gCuY&=NQ=BS&yhnx{C#`j@ls4{OVwDXtK2(At2Y)Oy6@3p{dogh#p)-I@;H1Q5(Wr$~G9#N`Uu<_%dy6b^6yA#&_+l-T%cwEV~TyHOt4H2Y*M#rr{%9-R7)R3bMGYMQQE@4cmQ7><#Ur}vl{#Q%i&LdszHhcYlycgMZ8cRyoNzG|wUxN?A0-!!Ak@+Te)ihk1-M#}HPRJ?)kv~P5dWSQkC7D={sC<YT2juM>why#1yjf1a;v=mzi>=P@6yX6$jF}&iRzZ8e<`vdSY;*V;5{o8squ#j0e!Q^9=~!~*ieLvqF(F#iu(`d}Lp6qru4O6HWWnTMByiT?!-8fX#+zw+OUE>hpQMkjKSB>O;a<53uR$u1_Y3zlMEUhIdtry}6h#K*JHzsFqV3uMGZ|erPL<2rqov>)fy(m>-3T+jYJ3hNyQU3Pt!MJe7LU|Ef@MH@(=o$}9%)unpB&B&eKY1#5uIK)B#l~P;w{iS0WxAFBnMI>3pCaoONW{AT8T!cb@FzBxItaC+~ml;5F$>~85_yg3E_18wYN%J1vD&RX*fqe_u%(NfAGdU7?flqq-BObeNs>9{xPm+)qoqLSw#8J;RRT~x)>t(t4A?pQ&TaCr?E&8WRQjWq&<{mC{|Q)L(W?vj=0ZQV@ecYL_aHtRQ37-t!?#)bOX5F2*U@Vr9#56;l-XgO!-)zi&FB%=4gX4w(-FV`WSh~F11u>j!)}kp@PlS(G?Eq_;b?a&YW%C;swcUm>UUPYcYb>#|Qv7r&0UC9@uK%H3`jXhY6z%Hn&S#kPA_;s>4lNXk8@Voz`_O-2zdQqnJ8?&JWeEVVM=Z_Mda9#DdP_Ri7}$pV8Jw8!&OMP_oICFXcQ2Tgt~kCx2x;=q!_y4~zsp{bJ~@o`QJGMw659BSI#1dKxtf+{dO!L2>|oYS-}K&nx;*!A1-PdwnRlg<gU;fZq_jd^iaAyX6<0dB<mcN&}7C8oKbW8H2vF?E9(;9mp-^SI+i?p{Y(2YnDJKit_XM7`DbPFkA2Uj1G&`rtyXxl1eiOvxm)0pab6{_7wX2$zRa?<VL)AB7<)4_Cheude3kWu)<%waMiBKs)`1~aO~UeR$g8fOD=wH5vC^`U)?;b4#-c&Gw>hYmxvnSRh*oeeD5`s2&-}hu?h4p4xVpX(F3`)%udgsmn7=SOSd0sq>w}tZ((VoQG`a^B75G8nFzB)l)^L)jo(LmpDAa^rJNI$GrFEr_Qu~3*cX2wFyra#UZ6#11Tk5uoj$BfcG@@qlQORiR%{C%pNJ5mw(*nw!wbNW?&9kaKIN6=pVc#^f;~ai+d2b9ywq@aP)fC-p8jDg!k<+Z8?CmYfs5nya{ALtIt-!c3cjxgo;w7js8BtdF?5sxifdcnZFZaHRBe#I6!dH|*FFFpaARG}%Nx@>3*Y<J7YvebQ%DvU0gHfq!m?l1RvV87%XojGc@AZxhktf2DvzaYhamF8zQetp3TLe_c6~wte0m|zxQ=(blt(9>X2L-*4C8mwv6?>{7@15;i^-&27bt92aHAK?(#Sscxs(2SGCvRD6?hizWM=6xr0f!i$+wXv511}C8EuA_Ev2pE3Hmo<JD9Qa*_L)tLt%%IuARg!Lj_R7UsN_y9%%24M9K6#2&!XrUOl^&6v7=S9pkGcoJJ|{@nWbYIeFt}QzhSd$$*?O>#oSwzx@prR%I>F<G3-9fkh<gARJp2U^JR3w_XdcY4YVmg0+1_z<t2{XRrq4G?AZn2IVYJ1vD>t@!qxQDsyhmH2Gj@q>K@@I>VG~4X2Q3ye()`8taus`oXJPpWmFM+YbFM9vf$!8-nn#f@E6cc!;$R>YF5_OJziJ6X3_}E(krDQE~5YJpM;N5<Rz<Atb!@ImR+STbZrkW+kq_UscL<)8Zc;_W|zJjpE`vTiA7!2Ob(o4gH%74?2X4?a%meIPcZS9~>!cr8;F_*+bDkDWen~d;hZ=#tL|L!5gsT#-%>|Q+A3d6?5PuR27Lu?VH<bp>c35jqBKVwSq%5o?4T6@e4}{L+Xew3CyW<`SApLa?&dcv<>GLbrqY)uZC0l>S6zEM!PyLTMBCNGmct5C04jI)w6GuU&K?=Gt^$Bz{;S=q5)hk1`^&pa3!?R%G&mA;t8D4v*WFDckeck)(amSV$lofq8BD=A#NcfqZ}ohaetUe7xLBK^5e^hgZx(He>sB!UIWj-@J~Vbi-*tc&??c#d$gBn*UI(?Yu-)d+%5Do7nH4~BleRxph_P1mKkiA3#J1|^rrOasQIW5_VPEu(mefqZ8tq6Xs-tO)ZF6_Ffa2BQ_r&I%3}i=SX??U<1MN^o!zxS%qZ$;D%erHP%=82QOdGOZ+PKSNh3Yw8Rc!^OlcK6@-C7_Sqff$C4a_j3a%7$M<w~X$}5d_X2PRenA0|8j(c3vY}7@Gd1B5Jb8$jW$x-x((31vUTz$yV!i%=_^w*{^t&u0a53j+aMHev@`ougoKSg!YT6BN3-zV{Z9X^4sx>X?s&kUtjB=`+KyX5G<+N%H~5D@k7{y>d76LYxY7#m8fPNnW{3b48Z3}1meTT_xy3+-htpclXgvdbVFqY-;04Sj|Nqn`zD9b&k&s^HkgjjQ{}>NoGrbni$|OTf?luwWuN?>I#-_TO`v*iNfa2E$Q(z;~g9p*F~(V|OivL!Ha^?WSBf?!!dUi6cH{9>Qq!X{O<vRTA3$FXsz}9CSlpd}3%zb8Z(#w5pm5adh{H<649nra8x3<85gX;Xg}$WnT}H*cExk{qXNVCr`qmlhhPwlm|hwPt*v5i~UqJV%4rU#dpZ^o<l7<Ci~AHfSH+hG#yPVCKIzy0Q&Htm3VsMOgwU~+`Ka5pvPxlp7!yXEJg#S;`z}H+9+b&6}||OHDvI@Kw>ScOOMR_Y5rU2)8)bS{GTh!27`dAA##$}UJe66dLHS$+Ba3|*KnURNkcuGrCld4A2$1+Ktt|+&``*v(Z|nQ5FE+c<2qFQb&;x5qh5lA&%LGx8KJ6h!dqvt&$o&EY}i01^qt+7RkE;iy&w>I_5lM4oi??jC<yFp9J4akKL!jUB!ngYv-`v#)RJ^n|B<fLWO~HVMze}zNFPX1erTi6wgMdH3NAQUQ(xPS2#N}Q%EGcymy<{-c0o$JbsrcJPTA@s>`0w&dTxzOTGnfe^y3SJ59b*nbi#rvC<WA#X!5%KvJ#mDRr`Ce@elBM{OD`u3QVE|G`cy1Cx*4|VPudmTW|aP?RFSF=xnb(F>->RjMJ@%SJB7`;n!!rf``HGbRg`eCUa>T^ap5P07c}}#3ca+^#WnVSJ~hVUvR>H8%oX%bb^x=Ni)t*r5Y<bnSv1-za?=t@%EAnvPzK0Dig;9g2S$tpo!ExZl+nZTRedEcHkYFdCQ&zI>y=PRM_*UP8hX*{u^F;H<L?#-$!=WVSNfv!vu=<OO&+WeN>D1<vIH#kX!jQ))D^~UIT?M`bHNotpT_Au){@W0k<mexw6-X7=RVWuI{wi(>wH(VJe0P;zjG}fWbNISA^?PT{QI2z%yW57s;z*GS-pmrHsO$vAzaEukH!@XCP!U4X`LZn{a#d$MeoBx*WFl<xANO)s56s52sQo<M2M5Jq=?TCV&1ifaQ^Of6i|>cPt)1gUqd9>@bZVcp_3iB3AI4=Wgcr+V0clY+X%8XS%@C?3>5?`=)k9xh)St{+j0ogrs8!;%m!?u>Zv*%jTX~HI=~P*Wc8H%;(G3hcT`)vG?a7R=zwEcN0l)h-4TovhqOIyg!?MGMOk0Y9kgMkGqU@EhDQrtt}Jj=qcug+O@TIN$U7KK~|v+E+FWBrS_!YV7}VhURC{GeW}m?t#*E=1Xet!J-X8z;4YmYF#swrh2JKk*)w_3)sb_H<S8gu7IBp(NHG_Qtt2>l7zM2t=urY)MI0@GQYN{}z<Oq$59oF}`27bv<G7aIgo9)f6dVu2tJBVAEh>h1@OPltIGkVkqKKyoSBb#&Vp0A5rABUfu$Vl=S7r@M8<oQ*S!|iJ?k5-cyb08B?v!TU#`sB|A{5^LOI!2}rH%%3!Q%edHkrFCeTGD+`tF5<huwO$Ah^i>Y;Du%6N-*wEuc}!_&qKqQJdS7CtYYf2xfpX)2#6)5a>j<6B4QZz7TgX7MF!^o``{_AvPWAGb-i+`eq-eQ?wC}Mk}m|&sK=h5b$%5pkJD0CNj5OR3!5RLex8k(7}?c^~N$HOn^)n^r-?B#wekd#uo1j*aAG!YG{5N|GH1^+*q-3s7e<4t;q4{d!;AHAbq1eiABogxDs4Mp(;0bYVWvp-GaJW5DFg9ta^h_e4kb?1sh_jAMdT@C>;SNldyUxfU7Ia4^q0nSCeLx4n43o&FvgzJX8b<H3>LE;7X>r4aAMZ5D^jj7;Ml6MgWNB08ZtSjWC1$z!N;RqG^ohpQT=Q?RR-PILgwnySsa5<aZ~brq8AjV~o)w9}ZLll>>PLmxjw*v$BzH6LA>MX&r4o{k@Tn-SR9O7K`N1LLo01f5N-@Tz&CE7ap*sdv`i)c?G^Q(#4QVx)<lV;j#&NQ&c(;J+fe(?WcV4?R0M$q5Fo@d;CaalvcjSFu5>d2;*BGX>`kHWkm?PJGYjFMa502Do}ES?uh7Gkv><EsDo@*h<=RyTAfs%RE;x>_*CT4wsdc2M~Xy}|E2@hxhb!!V(P7}Z{!WItQ2F|H3?}KgA_=qRBP!j8#2WgoM}V8WEs~N`Q187>j&SbdkSV?!m+b-)`QUBbm*$PgVV(at@^YhwDQS^_CeQ?HsW{hPP6uc{XL{AiV1#>In%ZIZ#v4lEqzCQkm~6Y!%H|lS}@|sP%<kt_Qud$oU4Q?m5KKaR2yrvk*38WxeS*PiYTu6n$RZccsCmcOMb}$r8YJ<EIgr1B%Sb|lNdtiMV>B^Px1^E&aeH|vBuElY&jWHO6^bhK{{_LNrtcaE%($gb;v?<$+?+d^hC=BQ&N;Nwv1QEYm};|S~QggM`;`gi_D|JN6bctI_v6---f!B4>EfL4&C*lXI(_i1@%;<f==OSeD0SwVBON{w+n98LpoKbQ~7pnzgfOPHq5nEnRj&6Zx{M@U&27Ljq0!4`4%b^g3wy(^QZLrqIacl+BkjE=w4e+e^J&~p@r1`yQTB}E0ywVlvPd&pM4O@3OzJImlMAI>UCC38R7H??MFJFOIaryqu1&%PWfmA1B8nv6PBzcWtSy_8f!xL-pS-68Hp=<@0tgqYoT7Zw`7?(3HKv%^>tYkrKOA(cITT{B0@s<(QD@UAQdU7Nf}dD=CUjbvUIn4;AotL4GV2-NOvRpjF(ZrpM7|MGC{z!k-A1%si*ZtIAM3(%Y*Tg)|=AxxC18Wmel}tKN`S*gaK%puR?o7uGrkME$?XA=oUw-QWu2(xkdG?G`(tusa3o>Dq5^q6zBx-BvCG5cVvCxl$R&#usSd-4|_ZwDSAAzr-v)L|7*{Ft5NYU&n2ag*VBpb->>=wD-0U(A7p7|G^i=BS>ud1b2Sz~S?<j=@III<aG@kf7mCnC^H_JJLIb-R7&bux2wcr0+HmRR_s@<VlnYEi!k|bBrUVr5flz@0G>{<EG)>}5Yv+tI+9{pZX<wYt%J`n!C*L|ct-T(R$9=HDIO)S`{olR`zj}Q6qFZ#8KB=WO%CG-Wv$<$E>x0wU2_4q=D*>Zfc<?|XAp)oGt&|nYYNNFNu}W)ed@kQVS#6y4xwSn>fYWE4v|c8Xo@A~@CUZ9lW4jofn?(}yX2W8N32I9C5jqec+(`m`B>iO>p#V*AD0(owk&uFh=BuC^`eH;sd&1HQDiBoK)s=Q#X1ACvQ2g8sch<R`jLvpLoQ$K&rTS=!jv_Hacl6eLZzq&ZJw+^qtI-$|5p2<&kmGbFIvorTG*IAiLlqUw|8Y+<!w)DlGayjs;`8Zb6Z$jZvx}nB$tD)AXVVK87U;8SkL7|q3!m${Q}}=?u9N|}5obE@|5nL|8+&zq_`PYLd{OfC>8PMpSuB>>llF#?enAlY2~vhn_zHtLu&lIec`Ome>QE6tJXCe952mWDPo~0D*afmg4%9n$xR<Nq3*>O&cdHpzn+qrOPiUVo@2BHm{LkeWIstsD|A`Ogem)aC(LLKpK`@jAf@rQ(DjrPb=>`y{t_UDh^&GNsc_`3Ae-_%aa3jzM!vF)5ZUBAyf-IGY-8j&F^VZPwp}_HYF2%u~b+IYGz1j9vv2|h5R^bNWlvrb-=%$WbZU|oOilEX!*8_@~3&}JrFuRMI3wt~s_B<LzmoF?V{<^5^I?JuwfnE0<i=%NgP0BjoOmU*lgtz0qhCpyBvQSqpr(#`1(=;k#59?Hv%QAL4lqNCf{Ws0ng>61m$Lh$hI+S&>hK2O5Zhjh1LZ?9>?&W|qp=!{;+Gx;VL%JlWh^v7|IGw*!kT7%IjfR5&WGV<HIj-bRuf`gLc3kZ}(jBX>;|TR3fj|{kSAZ%ulBL2JYwT)l<EpO4?0^H;;;=aIAzc+y)`qoFv1Ua}L=_nGg9kFI`ZgpwERO4QVLDow>o6!n1PO_XBd99kZrjGyy*jXqAr|Q4DiDtl;WTbU)s~cPRJclw6j~XbS}9-EczkKFe9=~&cRdX1imO4N=BPLo7E{+%oX~R|2_r1HAc+N4#DeGea&fdc)Ww#%X`wRy{r*N+&=LzeVuAFQQ&pO&nW?;)sxVK!)tTG<=*8tuRyP0+2Ga>9Di?bvUCXbv<CG$u^4&M=az7$hl^6G1G9(Kfo2&Q;&uUW@HWjb8ii6`)*6T+>2ri3s_;WJ#7dY|m6PHVeDD<aKRyduU{x-TtXjX;=Ndslc3PmkSQ7kWnVye0q8I|s?6b1?;5DmJ)0}y(FgCv4^d)}6}<862^u>SVYhG8;#nmn$Hp3)FB3{hG4<;%ffA$?qT=|j?B>+hq9YmAm+f<p$lA5qBmjqZ)WZ3~XHPWaMUJ0*RyZq6|PB#Hr>WIjhNuhywQE{2izi`4>?(%9|qQ7j+?x-Vpk!Wu69l6c8g1&I-NeI?|n{aTPrDNo|2XJwQRAN+I?Euf*mq~RJTZ=sB@BUaIz^(TZ8&L}b90Y6cs{Mc{r)1Kaw5**fFmSvfQvuwdiEK{9f7!JfVarKdC&j#t}%C3hW!W4yLpL_RGppOSc-Al2@W#9k;!U4sE$9>=cBGeen1m=D)=C$TXx}lF|j}2oChDvZDxX8j9W1@Q~m?(Hq0D+r)+S8Nkk7uJAy7%y#r$`gp;*4BOVdBmGco<zcF=5>45lx3YTEltR&?3AF5uW2xRCm@Hd$vg*VB#r*V}X&TW{1(P^TTM`){$S~(eUfLj5>tQZO`fCd=xw1x@aq;^ktQ^LWo&3z#99dKld(r#Ns!k7t85oK30py!HU!w-by*W^;B}N(o#FQeUU?+Ai}>$t%&%3!fZgO)Gas=Q_}x;FvBSHb!L0|*u;VZS~d*vdUg7Rb02K7ZEWPbTI2hNHu}Ggv(sA7X{pA7@?ihZDBZ76eXshf^v&m@$3yHqX|w1->#{z5|Ij+{5%#~QJI*<<$3NHK|Mc5gUEF4Dm^f=K4d<lzsJGXK(76%O+gsXy6a)JxH|ncT<z}N`R(H`ejYIq@9mY5G1&>a>I#}UGV}YT0kki3`;Gny(PH$UJRAu674Ji}JKq-9-l7(lOJcJ%2q)|@z_8WfAiM0$9N}b4?p}|0r6c{Cx3y~5ZefV_2K{7Z<9(2^sgSwSXM-U-`?}vYMI@G0@Sh$xH@I_teUMDeg#=VH-aVZbVLBj+P0Iai*iJM^*hGBQXqQe0W*2yA%$smtKyP@lGU8a#qSH)DsRD%SMt1&q@q0z9Yd^pX$3ex2%^wk#LQ%9ZNkH=#nLNG`m#h0oRp#4b<EC-_@p#&0;p$QlAT}%&n$~HP`&S1Z~BM%Zd)7<@0I_k3Vv`Gv%t1E;QOY2&C%KEBX*ByC3a5k1iyVpIuo4VOjnJ~(**l0*#aA06?+v+su(`o2jsUt}&zA_C6+l@p^bPAi~^O3j;ZVT~8s5RJ&K(}mdl*fLRINwi>-)vYq+ZXO6hhO_LN$GvR*j+*HwfVKGtEMYNGTTe${^kz(q|3mBgy^~~;*g&8D)^!-mK9>ZdM@!QtSEv+M*vBDBr+c@n`!Duovpc{g>!5Z2do?%6C3r3aGdKQm&Z+b*X2^Vx3a-`E!lTnaP*IMWv-5lg*#qSv?A+GSTj+Sw}Za4{Aqr_tVegvhhMFC>u-AXt5s;BXnAgRtS%vpRI)Jj7D8{{PmG@EKlw3tiPl)6FD^bb5a{A+u*GHkv9yZ1GOblthb5yug>}wIrr9$&H%TOSVhILI=a`G}P-E3$*%%C^6+^=y;<<!$5fKD~^K<YszLpC-Vg2Wi|KbU)s#5VUC*j+DJ)9(Zlp(ZoN}v7`rtdkJ2A{9tN$7t+*dJ+>&N9|WM)(q5ui|1y8#$a<smSN=)T^Ag(;Afrfx<tbr2Lch-pX4nPh)i`?Zd8;-FE#dqov*)`^D?+S3@-H&rieC+qSd4NSCxP7webU5-yJFFFA8W+T*8Pa5!JFl$eBWv4j^ozqOhQe?NvPB6J3S^e1(;dVCnpWHK2^LP6JRM`$%odzV*PH{#BL@LaexmiK~D?4s9~b2%0%nwVk@j+Dtvi*qh!k<!0pei4S%jBC6cO^HwP3-1`Amq}-s3=@{rCoNb~F#gS=22aB~-xp1A#0GANgJa|Ck1jo0PJ1036hO3u(hv>~Cfz^*!~+fzNEplsAC=M038{Rc2p^5`$r!&*w-jbVbXu2i&KfDSRZ{70EA5~5=R2j;rF?aP0tOCXobk;`{h?cbP}a9}R{FfYbvf&NTW9pI5LOH4Px&6s3Z;clUz8pt{A&MWrP4l0tBqcr!WsWnOCz=PHw<fx`@t03MN97C-#zd~WhD1*nJr_^&7hcY+10qrMek}h-3tmBG(-b~Lln{ILRo8XgyVj^hXs;X`8;fXGC+nX<G;is?RwwM0<dzdB$%l!8UO$Q&;p}C02~|=2?X+RJQj+QJkGQqE|cm)fFIHI$_Aj9^*I_6^Ymu?FTkgn;L1PF3$20roRqgEwFLLYHUS%(f8}xBqTr%%(@qqL7F*k|zb-BZWGaKW+Zg+*h@*~3YpB;3F|d*%9gzmbYziQa{?|0RSXTwefddI+O|A#W0_%Z`+0-j^A5}iCj4h9N1A1Ho?rsC=iY}NDgko_r@0p+YIi;GBa6=7LG?r^H7wu^ECpMnYF7y=SRmvmKx(k76zIO$~{8cJ<Nq$?q3mqG2eKn2DL}-#Xq7@reSuBKb<wJboF{u^FLo)%3Lkh6Gsb>3@6#+Y!Cv7oUTjg<!xDK0~q?K8$_`;xu$|!%y9d>(h+M_EV-d&|tXYaSNEKV*ves4o&J2?2Y_HMI1!-D`wy(KvzDth@=a{lemou#vV+y6n+N#scY>Y5I!Vto(O%)(K4{v<S|>(U??<57g%ix8cK0sYYcl+^UF@|cI12(2?=O+Xm6`V%7i)ZQcu!rLc2Je-(>Q^PTyfhH_}^EoIt0;pd0Zwss&m^KeKaybz{x4ds0-wKVsMK%$jYe5b4z2h<_e(+?Gld1sT$R%$v@L6;!esZ@*=j7-$uUY|w?vej4x~T`<g^17q&noS7zu?k9hmAQ-x%ZyM(eZ;*IwQi=QTaJWSFMO;_Zw$oSKvCDH@(XPfqF_?8Ve-J_lDp5-k1e04gVUm<P%DMbZlD8VnxYSyhpPMD{-B+Y|GSI5aosxipgpvfVhkA6}B07-&aUI6$v_l53}{;_sCyU<T)-XEdsFBha)%~zVyTSxB)pL2@z#!)F;k1ZWU6kx<D1Gb$^h6@-R0g6r#dT_Wd>}IQF<FC|Oh031$veW}^=%&bBZY5O$czn==U^f>->JAT@=@(Tr{v+&=*}1r-6{`~5D7(l-*&U$d`;6rKu-7a+wzs*Vf;b801%lsL)}(90|&_6hXnr<|m_Vpc#D=hwnPd8_et6okXCz>7@5YcDIAIekse@Y6AZ`YFT!ZGJ#VBy!<;{;O#$RnWwJ0nnLCQ!S5cnQdF;#SbJ1iBA5tdL2h(oVA|LE%F4A$I_@O5~S;Z*(G?IMXWmPe~Wa1N$5a2r#o^c8Jl78Xorl%l%8-_KJ<@vbul^8PMhkLH9;4o8B1P2w3#SF#&mI3|8JI19Ux@3+Yr8w^Wg%Na4B?`#}H~f&0PgBuCv>K0zxjtAu;8IYJs7rNORLbvtZ$+$%RY>7$VkSTeZOwpW!{#3hS?NaU0>-)%6>dk?EI~Zi}rwL3^x@q$dSj=tux_7x}1@gV13WD!kziLT+4CT9`Zs(D>Mk>0_-#6mMF`;@-e(3{F|eM50x@io{hefMU^3qYYoa9K{>ZPi~Nify{Y6=gRXWqy`$yk~0087cF|jSaqiSfx;iFmScUhbWr=2qTWQ<ypSWY-J~1wyKkYFa}XRItf;mJ-l;P|qZs4IV6c9OoE4v4z;#|V)G1qfw;&hq*1ucOOBD117(BhkxJM=?6-JnxJwR`sDwg(RV2V=Tr{4Y=%f0a8+v)`PQ`akYUBZ}mQ7vE_*7LwS)g$i8U7D_SWt|<pHz<}zaW@~#$XBZliaR^SfE$275R-lI`6q2~oJmq35c>OlLLOgZVvO}w3I71_Kw1Vv8ZAc!SBXm@5wPfnR;wKTedx@{!{Yt^4gfp)#J-{Kl;8Y~s>P@hcBNr$Ztq+z0M=ccqbI~6YOwpsJ-?W}zbIhWvygVu(^kf&HN;23-3W1E!QNVeIGzv1hn&s8n|p<S6xXvz_`27o1Js?DY>|aC2GZQUm1ea9UG=F0)Q>#$<d_|<cN|7dz_TanjKz3rf9MarCs9^VZb;WnIqu1zfsX^aIAlM9On~ozv3USIYSF45(LGCdg=u4n!lTZt$kt2S!0O{O8pMW?O->2D1mrC-A;`npGCIr9f}r~%6#5Hpub*d`Dq_!5H_~cXw^cN7iHWw4vr^-OG7zGV1Wnp>^1-*nf(P|YXASfO?2y`7qbVK5`Mg)a(|tOYZa$c>`}%n{j;6Y>0n?^oW<QlN;0xF(Vo83}bD)+aHECl%=Zf^i-k+%?{%n;1ZqG*(jJbo;%>f=d$cC_~{yK#HQ()JsAD}`P$tM_eXOoy&P#s4~`O|)$i^FES!}A~tO>_(Uz}GScG$|IR|ChjK9hqY&kZlyRQ`_ut65@tb#ozRz8f<lYQ~S@)P(?U3t!8tgwo?FMfI9DWXfbY<iPtiOWp2G(9B>-&0&iNA>tir@e`TP$SIq7LI3U761rz71mnRxKHr1=H;TH=F%WgGGQUW!nDYU3g-z0;Vz)<zePT7vTkwkhX7d5#WYy$HoZ25rUo)nCHs9kYyQ^VIJ18l1i)%;9Rm*O_tAn_%AaD`fR@Sl=&UCk`}ahqzKzjow8b>-GVGX!=J5mOyAzYLrM)M5w-NC^M|K2E{bSp7wJwdL(>pq>XT>#VD(9**_)>6&5jRqG45^f2jC{q0hX@oDM_MwAjMPW&z0p|gtXvK`v7Mg#3?vh~ZQ#EdKhX-IJZQsVFd6DA>hW+2iGtpDpMs!7Hm(7tnlTN%Fzq^V|^1%ZJL>)-|G1~n{w?vO(z>Oet#7Y&3#7jrfM@|=-ZAK*{8z>0MXd+C98Nxe9}3&sJ#(U3--C7YcS6pzWU%H4(=#g3$68MeLkG5}=UTE-6KVbmh5O7Ey~%=64flMZF+9&%dZk}I)JC5c*=@r}eG`2YZB)x}QvQMG;yDS^Mq5mKrB3?<Jaj+DbGk%(}n;79PlM{o;`W2tfV2(Y1Qjj^h{zV??96kb(sje8ev8V3+yQNke5!#Fee-iVXl$fsft8k;O)C@)1TN{$iFj*o8wG2us?*$xN-<uXCB9LLLiN73Vb95LZfaE2epT%3{j_j&Ai4;}P(H2ZPcjV1oX?de2b*0o;GqRT@7>i&*9MOTE#GIa0l<iEGJC0urhuriZW2<5Q-@#oD`xsidSjPs`ur%Q6q%q@TDk!g{Hh(G}bP~O>z@Et=v3sbI5ed66zqb}O|pf$DU?y)p6C>2RqvlIN1Smxhp^6A{z4YIQq<tRG_Aq^+F$Q896N_N{U!x-2D66HaBu=Xr8mjW)(Xi;XZA>D_tI$<d!3o6802RGluhOirwJnT*tpMq1zn8<GAk=ba>UlTz=nis5c(V7^yu>3~JreHc37%m?q1g2+W<o0H)k;M~wt;q2LAilN5y}8;jrHMJDK^{y@NIM*>uR>NhbtJ3Aw)@(AjPoa@AKEs%w0A@kQP^5B2S&_P;*=7O(doEK8b3pvZ(-=kuVs@wYlSfCkA>&swQUC||0G@32<Zbm-3pM0W(QbjdK{hpA&}UNt>2P<gd3$ZA+4Xw6$T6#>yQlFt1RWD9ps5^;z(})egH`fVOL@B5@S_o>&n}4Zi#_VkFP_tpm{77o+`+v>$9-9I%!$v>0=J;9Wy2uviE1m^g=V+JGj2#J;<p~K<D)YM-;X<y76$|4;Lp`R`>htuJx0x`^t*`lY5~}=2N4G)jAQeEqp0Lfbn)!4pawsCq#fuwisk=Jr4jAb}_kbG#jID1Cr;}Qe~nv;15sKp<KpUZhu&6MLr5ChhPt&wLa9D7=I@7zo7cVXS}4ZWs%jb(<Ou*Ci@kUREODUwor+2QRA<_dib$df3|d*+VKh0DzRsR!lxW1X`^D&C!VxWuySuYoRfq;gYZ?8o&b#bL_Df2WnaykcJZ1Gz8>Xp0P*k+c|eZISg~}xPe}>fF!7FN?_KO;Feg~{`OZKRk@rKPZ#_DLmt^7hx!FZXYL8DoTDm9tD@<oY1tG~)O6TB#poGEkqD*MYFTmrt;8S6;<7`Vv&b+EEV?Dz3;f!bDEh*}Wr4tn4q3ptjAhWD>U)10WU^BxhxA_Oqs7udN8?jjo$Z9_|MPhy6`2T`4cp0~F%7yRacXIslE}1JrxoKADA|6Y25NpXvpfBK>X?SMlT*zO}5x4ps)`7H9WeiI$W1s072CRstYwQfu2s7-j0=V?2u(oG4bS+=*G!2d3<Oj$Qf;PsjXI;?k?$aIW{dq9w?qCF{UnTiaP{@O@4i1>MyO-#Zcj~9E*C~&Y%*|}S`lU*s^=?#+F+B|5l708}-faZ*SQf8h%-pUJpaCfa`X!S*9^2f!f?@PwSN|}7Hpt;*C$7x0(Qm0H(YIGBSDdaW1wc;NB(+BuJo0tK)~&B#cT>?f@^z+J9=+*V)&VglI&|jt0W8um$gOhDa~!Y>BZ7MMT)00A`WhWsOV0#YCWm%g@?ixI<TQwF4}>3l$CkExmluKFj(o?4^@a(VYcu%!=O&5dMItz&8n&jc*Rg)mY{~#JK8%%Wl9OG+v78~HgK~zVf#}J3jiN|wLSM@n0%s;C5&s|^j`}$4lx@kldT|q>z$mb}gT>Cl_ixxHq#`S*XGN$5T_4E2Ks_W5ZfSTX9MN&mxy)E7IT`@N6oYnIqOM~&vJ%Aq^zD^!s!<yTifDZNVIV{a{h~!dQPuC56QH~*U`ft1rFpNQdU7cx0t&A+<R&$k<e@NE#)Z-d+U-DwUI4z){0n+DBoY6wpLe2K$_8-Lm)YS&M3)q-)>vDF4&MITxgMbrhzDvN9K5^D%62G4N>Sf!qxL!S2(U+CVp1!$ab6=6PidrLnte4KQcAYKT<I>(1nwO&>k$uy#;xgVFIAtoKT@*(ph-q~7RB)b!mY(SvY+tf!lAp%&ImT*03+aCD(MfQ53cJ`SUSj8AbD)Ae0e(u9fD)IChw1<mFO<~)Zb_XOu>K14HY=~0m|`kr4E8G@@iw8$4|B{Lox+H0kE(tMI!0Y2)4O>Oh-CBQy1d~Ivd#0?psk}>}}UV8gaoDiT4!q`t=Y<{?~H+E}pf(o}au0>2D_Fe(Ry41xuWRg7erJ0AV2jAol+svl}1iNwY>%!^7~mbCVJ#X<l88TaLQJxdsh8KlM3Wd7Eq6`b+u;7zeGGUi@D!LmmY+WEcYYXac=NdtOvRMNLWvl!Jcl&IC2DaB5NDLnBk=52A60jsd68%|x=W%(3vl>^FsWM7J_=PH1bglllYGF^tKFSc{HjS5D#cF2UFAu%#^>Dp{TrS!+C4;zF2U%PL4SZy-opT#E))7ID05<)`+Z{FgBe`j*WVzAH7-Jy3vXh_m{+F8hONtnI5I4^4LDTGTY|fc@x6lG6cVQq!`6{Peyd3^w0ilc>dH!Bs*?h8CtV2&r%pg<ds>AgKB`l=3|dB@Ehz3r3;fB=70B#v0g}N29|v04cUd8~k7IF%%qhNOTnalD6V9Kx=+>uF=4A=t^WSLBDDqy31f{cmIn__tsFBE2Q|)*+(EGJy&N!x3$o+l1Z8t3e4N)w{=hRnU-}6294uIdM3F7_?@K4AbFaP&TbiffT9q~6bz7920yVJS!sY&%?!Eifw?d$5tc6uu3v8oEi8S3#-N0{YheZfZBXiBP6C*%38;P;BA(dkG12H5ZnyOB!@VyHkK8q8av#uBe^C_mqiNV-iPvuxFl>WTT|}|@Mspg#iXu`dWVH}4|M=C6-?}k3=1GYuQ=1ozR)V+s(2qF*=q->qAM5G`f$^?`D!~;-KZa0`BNSm(6w2(<pDT4hNc5}jY6AfaqAZG*^U0u`zoDPvY0Jm#vkItnAfczps}b63_4Au9gMj1eaE%iCpK>oiZ49X(bE!T5<ISADXqxg9>2^4E^k|%Jw}ZtI^j(O(es>)pCPEC0Mrb=F(Hd4&ATn?o5od0$ymb{CcvT>A@s7k_?q&U>*?(T(EuOfs?HTUjX4Yy-<_r^Y)8$OS$jTBG@qbzaDW|4#5%_56ds5n=dvdkD_zl%l*^~C1yxJpagbhjj{Ryl|WgajI7>xT*HA|<UWUnvh5i=AOSXvEOM8n6tMwUsqoO@RTi*xU<rmj-wpnyIIS|fQDAWWQBxvp@Q-(R|P&5~%J6cdE+)0tQpiB_r$ozCddN}ZND=bcJ!-)hUk5HiM!YJ^r6nQ<d_x^X3MgMJgwNI#{+D>0{!02g<Plq#c_cB$Rj`6ziLa_l_Dt#J`p85rM&6=8zs(Ws_d!5v;p!d72nNn2lzYdG^wTlHfPbhMF#<*C(k9kQY{N6AC9H1vRm-|#*BbSZ6&{@OHQ<%y2A<p_}Rtubq3L^(6-L)H~olF`$!H#bV{Y4^JNE$$%U9B)>?2+{{3z8eV8Kh!yPL4rYvtCZ%_jFm!h<l2EDEP!%b0wG0m@(&@CKT~KUP6HDyEC=BlTXfK)_N7W!D10HZx$k{qhgha&2~YSU2p8JoO@}3VzXX98Rbm-@+*zEye!WPpPu{LfB41FDBKqcOL+KXMSZ(nTTcKvE^(PO~pqB(ytp!#esj0z(_XIuDF><De;ppCnEyQ{4h?g#G;;ZfpLY!2=hdR3eg1?heIlkamk};;Zl_+0QkUZDIz^ly-9&IZgQyGBx`;CU^yJ1bv1ZRMvZU?8vk3g<QKNJhInq0|BOg#(dBeA5K@mbO_w6rh}N!RY<0#UNmZ>bO*1M5r1fb2RXIqf~;Sv9ehn=8F)EA0kS?9S3Dzby#m&R`z=t{K8-w>-foy<^iLf~t5{%7&=up!=Y<w`d)ajQK_~Atf`@v%_O#p#mBhKci<@lFsW3(;Dn9qQ(!JpRM><VL=}BK{CxIe?ordCofeyu6nTr$i+n=cYF)w@UoPJBF(6jY-pplK*Ncm1*xzMx3bwWW7Z@7dku|deP6~P9%HXn3+Adld8Cg>$pq;5!GkHwGI_~9#6<hUC}63aR%|UDRulaTw2-BX2+!rqv3bXS<(O^krUK(NCZhA2Kq^Y!>AzGCwqsA^f^#L|!Kit8I%4f#fXw$}yQ^m+qlA|J=`x}#*0s?yQ33tMjVuS#GpTq++aR*P?^)j)8@)`b1JjOh1%v=g6Cp;Zvx#nz@b(5k?6YA{HRa6)$jl><NrjS(_squdn5cd;;>V7x^#wP&3f}(b;VzT_f=eNm%U?kz`pA`kxggi(7z+-vY7!b1Ax#HB2>i7VTo=^%RlhV#jKegPJpyTe$S8Bu{1f#fh+s{6&VR2mKj!ZDJeJW^GmN%Wa%Puwz}AQriNxaErm0$M_lEU_Sc^Jf)v_WtFp@xoSNeg>J`pVOqI-tx2ZkvT1eiAKW<AK`GMT-YD_^H<-`fa${4TK7aB`&7>dMa*dk)ar45~J3p+J8$@dCTRNXLsEq91(Ep|m7{h7hCp(w8X5P$YOWq9fN#6HPH(_WIP{Njvx3wa~j&Uz$Hi7DLBlB=l41*;q!*@$1!s84rt7(GCQarI59!-;kE@!cFw~SN{kVlXEw#zrOeP*M5=Y0n*#7qNV*|WTmIH1w9n`_P@%0kX@-H8}VHEkRhFE`oOHFR24qydoC(DX2b1GSW!g0dTHVjDaZGuYM!{nrk9W*^7KoycvO-`u}BqX5Kd7(WrgS47$1F)t$xd5hem!8z-d)AeF9BwFq9Jxkn|0GTDk56>T2HAoTcRO?l%t2Rhhx+XV(9esj-Q{iyR4yBnPb8r<eLnM3(*q3nf%7au55!#EST|+5w<fsm+L7ty}Fqg9&O%AE($i8{$1ptR2e}qm`VngZmp2?5-%@TwpE18|v%>(JRr_wRJlqN>}LcgB$8;R;va_GM`2x!rXAx;OQQJE%ae|3mhKDVF?Zp`xCtk!BrT^KQI?|NTg)Efz}eRgJr}XjEM$t)os1lB(T_v$b(i*w8X3{ObX?}h61gzo|RJ7O6s%A!YKW~Fu8Rya!~ZYc0|wK_UQ+riwjRD$UVz0&25z2<CVP_Q=j{M`qvLnhV=bP7KwUalns)7AQ2-0=lqk*f=YJ;;)<u7#6qJzL;z?uAH6FMR}v=D-zGnR7<|TMP_%v@*tv5AlQy3Q@|Wjk9r>C2<#Na&VQVoS5)xPHx@wWky^1si#X9f?w!CCIEzZqPLj{HhF;OUI^RsAWi!KT*m*Sj#(JDkcT7Ysci4Q;&DwPRyo0h)sYjpi~o-~Xtm2Wr$gCA3-BdMpXy}HH6)ynhCz^nsX)u@0)z!gi_zk(omZ>HKu3Lfc5o8-@+CT&qn&gPFqY5PphMUysGS77tmaF?hG0r*T1;LJ@^H1j}9(aOrFXli?y%g=}eVkeP=DBPv>&Nr6MQZlMZg7%jHw>cS^tk4pNSP-#v$8+iX^6||uEpXbqzO}=b0DAcX(NOg_s-Rkno1psa*3MxUQ3z%2+U>Q;jClt?t$jxnG89qOxS><NnB69RPaI<0J=9>5$xEeet)7YKKAL01Uv?sxsn9AKi%|T!K5g^pPkoSNE+z3(XgT6aEdKW|P3^F?NW__>HZfhX6#3D|mcC$0Aj4&w%(KsWJ#_AC_q|FgFgaLZVA)UAN=|US{+}}ndB2YPhG7(YnrbCQJ%2r0!DMlNR6#r@FO0kc^!@(uHw{;v=;sosvKvJcZZRh9QfJ6c-IfLA3s2Er&|@9ndAS$gC_gBSR_BhlMInseMkb?y%i0W`*dy4u)YJK{YHVSr8@{J8?b+#|u#ACT`{B#6vGH}O*D&JUeAinO3)Uwz|BrjpNE<hnbA&`qfTeKl!gT{aQLQr@g+~(|2ja{9+&X_EJ_2t$qAtYBMA%`61a-{}Z=O!g&9g^hU!qs{X;~oX=*OUbZt_wO-qUfPAFMtq3R2{g4!06<fdi8;80DdAQQ3VWOIW-|0cmxC<w2Zyt;XvFfLN+mlA?fRZJ<Op=RHC~?0T}A5Y!RkDv(vktOp+^oLZS0sNWhb(+FV>G))~sI}y?#QH#OvmZ-szhCE13m!5w0<xaQE5P{MTw%BSich8&u|Mj0^MlBvNs@k=Hd<TG;Q=}%Bonfu8$DawDx@@ZOo!0*ireKb4stW*V)gksPd>u-Db<7#1<h~Fs{Q`le)v78<Ib?Yifl<-<{9g$kDbJX%P=KIH%!(bRJu-NR$lM)2_b%BbqrN~mqV{AiK<eL*u_I<~imUu#IxnXTP0-S5zB!)p7EYvuqyd{N>)M@fgus-Q1bIa?)iXFV5V?9ZvQ>v0^IauKnrijmV-SV@W{*>rGFUc^t#B8(Jj_O_Q@V0XgO~r*W|h|MNMn>?i{_-a@4I;>`yu*D3!r%kEgTeF>&Ic!RCan096#RXmPM5W61Ur@P5@p^lZ?_JUR@8a3QG8518LywMj%KAl98C5DD4&PQfV?D9Rm~6hIcZj8xSq}`((zkoEQ~^VfA|Ui8CBPeTtvs@<9)8fr#T%uIMn!PA8@FneUv>i;QRVa6U;tu-OSF=#BIg(m5ZG&e^ybHp{H$0O@LCR=Tg0CEO$;pQYDxl3(y7`N9s(K7_L1|BHnB=S&O7)quun_&u@J^}>5n8kcc6$nObSduzgFGQp;v)5r$_t&B-7)J%X@nbTeElB(EzitMhY#n^H1w6%Fiti*S;R~7Q0p!A+$lTx#gpawGV(G-XShcg`73CI+;t1X1f;zW;^Cq71KKZzOD3*&8dLo)0@8@U3cRZ3!3#uTTm*`ZSqf}I$h$Le1wDOp9c9;E0Yt-%L$Ze%h?ZzCh0q8bd2{Fy^%UGFIhxf^*y+<>ho-v_zuATuISA<+pu-4UpX9GdzEa6yX2(b_2(Q>G2NVX4inL>y~lP@Nk|?h(UuuF^_4j>ya3sj^wbC~i&ua|28s<o&3#A?-CNQWXDklN{6->AQ1=6=merws!A3R&0xcE6k>kmI+e=P@E_Lu=xgi9K(okXF9Y=ybG%s%Pz?#hG;fCPbl{E30<b<ho=LkN<F)G@>(pO%1_c=Or`y%erz9{^T8JWO)_r8@jOnkMNY-m2<mB<X_s4}`MMz(RXb>hK^<ZG2rp-EzXA}HIIM9&c<8s|{>n!Mse6E4-h-X8nL6u6DW#%1w!I2av*&gcZn<)jtQfiBIk_G!NrAwaN=IGh7jI((W)YfM-P}5Bpw7pt$u})@K7@M~-r?5*#uzOmhW8Gl$H|)B87(Aj{<Y#4GD*UrgfZ@DNc7;l8-b7{eALY^oLmq?@~Ce3Bfwp!37*B=k>{scASlzBIMPW6(ibgrrp5HYwHr{8_d=b}a3~UMmZze3w`=7Ep`Y78RWJX;Jm2rM&sGYj>Ro*vVPg(QsFzc8mo_!U61^<~=z(5RA%a!nUebOD!GM~XIx+IS&@;dKc{T`!{<pQuG*U<WTNV&D$)>ku!f3HTNJt1SQK?;(S5Iznre_vkr3t|*EQAzoaqgNBiwr$53V#uMsm22n*5I8ZLp7^)2expO)9tNi)T(6qqg+<zlc`?R-S<k6d<Rq_I&m*J0da7$)5B>K@;q$mc7RHv%kKGHtj7_#o0{OUN=0OxOc4}l>H<-Z9IJoHGA5-Q!Y*&x)SJT3e_YQ=OGrt390M2MaZ1P0Jjzsa&9zftC^ShXOqNVjq%DY50ne%Romm0EhaDiB5J~T4<<8|X=2ft4;WNc<7R@l<%jTW(l4Fp|0j~hMsrg9|eIh*^1qLww^h%}av2{R`MOgJ2j=pXB0}dOqLNfWl^NybFKJwTq>y;5B!vNs`lV+1KR<$$2;7KZD@BoCH??*EO!Z7jFSHbaJBmmViZ8MAuhbr#IO%fuMZY=D_6G6_J!8n-Y8UyWd{?>m)_Jb8Qc74*MDYLlawXHO%(nOl%5L1DZU(Z0uC2$nH4O(|u<zO#{6E<GY=G$RgU<Xg^(sTmRDNQJ!n{V7PbUMgB?-mx=@{Ox+8hjbjTX|<J#_h^PN1<a&ofao(#%fQz#z+HD8tk!mTw@5}lPs<vpAOnyDwO}*$cNd;vaLk<9bkkS?asB7?IQx0r6&SN6BKf$EKmFUhJ|IHAyk&CD5mpc5(YzM<&w-8C9Bv*$v24^i{Weeh3v?#vWwg|1Li;9A{z0Z2B^0J7dPgFj97(Z6ycoI%4yix<X;kxlR{6aFcLAdK&8R8hEV|OL-3IUH|2k}<k^I8zMP(NQczbmqGwcif}(@r@5EV8M8aqy#eUKeJtBgxFh^>6LbJNi-)^O;6r68A;=xa<lM2^}*tQZty`LmJ$|!DIc^=$>w7F#up%Zuxnn8i=v=GzER4L*{BUnb!=#deawnN%&M2!_2BIUGJiUc5dHK#8Tz^4V%3GE-0k%@YxQ%EWfsbfzf(U7;O!>bVU`|a3qs&91@5<3P#LdU4l{M6u0skxz4wDMJ~E@;qbH*Ks*JfFSz@=F<dEZZ}l-qc7U03M`_h>a9aG>u`J#C)lV##xi;6nXkYBauEqEubstW%pzvbdQsfnG9vz3kdRJg%v7RAnA|fDg8A~$ScQi@HqT~*_`U&RPyvyw%C`-o?CJ;GSNlIsvWf7{7HHu`i&y2{N_0Qsnk0JOiSNc#dE#>mrf1GF~2w#3pkN#ws9310!+^w1)G|Ru+hQs5(j4}s3;@h46hBm{E`mUa}k@;<$AV2Pgw@I=2}+s8vR0H{_9+0`bMi4<y1JR_j%{nx;Yi1uO(^4`|cPihXJ4w=!!%?emSMVC`--j6*Cod{D#hcDn_w^wzHQ8j{KB-_mmX~G0j_aBv3ad)AR?ae){-(QKZE2bZV6>A2}Ge3CksRBvgQ4sRUJarPA{_OfB4H>pqSm@;#;{$AWhZot(Pc?uL_A?8;mx4!@RG2RKs%;edLR0LEz|>z!9E8O@<bZ>x~BTD+QdcE8P9By_8~ZJ?+@%3c)!RjVu6N7W@QCo4f#s@x{o?vmE5y1~&*Bl?TV<je)#59~=Y2zfpMY5qr-9}0;vc#+`kJd(jnV)xF<%6J^jIbJwincm*SBGb~>Gwf;_BJICrh(?Q)6`1~(pZEeg*xu^aIoS0P?bPp+NDh3WjWMy<BsR3(GhbF($Ah2%b?8&_#xQO*%JD=fU<r;pOTll@B))Dh;<}_U>U*yvWdp1kv*cfuD}KI8oOZ1Z$!OcVW+a+m>KdAbXrF+DXc*6U%FPrGj&{3H#cY~jOuqqxHL0<(-XVHyl|IKi+=ZOcwHu<85&z$^MQ}hp!E@r0{W13fusCpKwC?^KVo6hiimKTO%k<j|D>#E_CPejaey*XJG}v)<FgLCCHyGM}X4>rqj1!mM%u7oMiuC8BAVXy#iPSyq1uOq$8kk)iwwJ=tUf_Z-`ul2Rs0{N=e@^%yIy19MFOzWGjD#kDeDKlrkru5HyWBzG?@E2=Cgy=~uwY-hjlJ2Tv`v1a6(5Nmnmf+qD|3K(LjX3Djf%`gVLb|VBrS`z@%4S=Ztph9B5K((xq;e!A$s5(fY~F1^I3eol%m8IP>*tgDX&hNJ%K;MWd0D<Es$H4@5d%WH?aV63zu3eHo6$9EyxF%n@Gd3m=l3>f`&*U>03moEdQSA>Vg$MKbhF;ogLybA5q_yO%^UQqza?YK|3bby~r$Ej6NJlOxYwLap3m<$YSi80C#KHpyIvTTZdVN0pb9kdoa*M|1^pN!6x{{qw-_iC|Az*`c`M>$|S?FXB4u=E}{_)OXFh#sIqpk{iryRVuUyV9N}@#s@=hp19AkKOgn?hLBTol6L!&|Q9bC&SK9trE2BMZAGl=7)6gB4z>$5rdoRo^X<_vuRP&sPCC3sP55vEG$45HRN1z`Z50=wJXIo=rixHF&@woI}!jJmS0F<2d9<|@w>6EZ1rf%4sH2AZm^HxyVk~jMwO2@U@_Y;*5c=~Ui++hxe%^@%O<<E4(rm0P%AAZZz2<#gJ>|{1cERaTia^e%b|2IUiLEL&|x`RY~Qg3-(;^-tIX`7XkRTN4ygeQWy^WsyrQeWRV;f6G0C?TmLdh(}gRhrQSoq&aI=5!`O!3Ys**e!_XwzjQgu1i*yRzPqil04uui22oH@dhK3)K3#9O~i<#Uu%~kWt|!GN<=_@$piq{GBa*={|B02SLI*$6<_pK04OLC8`NVa6FU`N=c7jfZ|<**)>6f%)k}UXH$*cKq~K%$aVY`|Cs^JzpU>es41CG?zSKQTZt@Jp@)}7&xY}OAfk^|glOu|1lKtasvznSPd?CP|`F)@bN=r7BZn($-S>e2jzdRM6ErUowZpH5kuCk+a1t&Lk;Da7o!g1-$_1Cy#C*O;fa$p1<3xo%&$Fk#S;peZwi)5Lt0bobe$G#bTZ5m#zV?EKnMv@hGUT5Z(V4f3XR8>-4Q_u98a!tgvbcHJA%exwN@=BF`d0?0X{Dcg?2YP5T@8>ixv(+1!ngRo_d)pf*;w+9x)!~Nv?;!CB(^Amk>OBMk{SFw!t3UfE9~f`l3q)~oHZII8nkX4|xjBNHK33wqwIS<-eUV3ug8&g>IqMDBSEYM99pD*~*jEeHrZX!a9a3UmHPO;4ElcmxGU7vbM)sen^Z^RBN#KES)7GiKkC4&TTL*HnIMK5nua0yS$m4xNG#jN2Z3m1%8z;^lH?8eRX%|%i2TTrqYl*ZCW;G;-EHV#BTRzhTWQ|&~q&b3(&O}0N0Cvf*-7A8+F$^hQ3%hTkJK_6Vk_HQ|u#GYz<!M^kRA#P{rz=ZlKDetYE1E<{Rp!1ZP&f%d(@tkg(rQwmAA$Z2DR6E>vp7=V0Or^&(<EUMKP=J^@n)CISH{~)5eH6Zn<EI+yCGHI<mSuWl4PfIs1mVBD<10MIh__b>>r}WDdVL)6#nyzrWxhsYoU2bk@{6@27M9Zft<G-$bV+Gg5_x+4F9Zii3IMHYWwjD0#!<YYR)hOo!Ra?YHUG<@C~LWYTLjcY>y?r4i1`@g0!EX;X;4E46kZ{xTWL#qQO}wdt|i|;6yt#yum-F&&j{6O1zaM|10fKv6mX8J@^V*!v}$csb>eOP7loQsBZ9)r8gwn{yL4V40v*2<Dhg}d6L+%y-pT8*h92qIO^Sh?K@aT{EDQ$8A@6{oBzswvoJxABg4cv9*4CKi3@ca5bQ80SPaQs*Q@dus9<_y{Iv>O4NBW6Yl|J2O{4Tqe1{`m<0G#EU^K}SU8&K%qT7wS0u^D;Np&?Hrg6CeY~cyH$<#03=FR9by|n1fmaQb`i*_rsF7JTYI(3#U8EHd~YsB^lKmO+Uz|PbFsqxNrY`FINH$tjCwPl=&s>TN+<PcLlP%Bs-h8*BRMEjU3oYVj3&gy>-q>!$Kllv&%3zLzD8?)UUMCX1RXx#$~>9^jF{PrRQk(s1{u)%|rMJ87-9lVLoTtX<;%4!tGdDZ2X){(ASIa}_7OSp7O7juS6pW{^twa8m#xg7k));p#J_~GKLbnP<NK1?@$9}gcCNC4}*E)JE46AGV8?0T*jbQH=zU_^mNTF*{Oe4w){j#V_M%F!vDQE660Gm;QuE!KAD$(&B?etH;<0t4|}4TH}1wDxxlIL396V6q>Bw(2>E(y$CYIDxj>EanWHf#zUpacmWPog?ElLy(9x9NJjemuNmlq`qi_Txnxys~cputZ0irg!O2<6b}7X|5Rau!TDo~89#PT=6Ti&_pts8M|SIr&-}B!^5M}!<3y{Qv;&K@-wpU1Mg^P<fp(34o&5tO&{XTBI29=uw=8&xI6G)~e$z~oqpH<_JD{aaHRIFqxA&70vxZ9?g%bQ0Xs|p6U)Qs^;MN5Vko4-?wqQ*J9!mvEqA-t*X{ct$Hion(J#XaVm;m-@!8zTUnlIwYpMi=@cA_H<5mHU8g*pWjxWX2t`A|hp&ux^+Y(|Vo>Q5QlmlOW0;(_5)2k1DFtzJ}`J!jKB=$8{j&Y7NOpxK|!@=IvCz__aV_=p^HU<>YXtu9Tcak#=oNSei&WxiPT+|R3p)jvKetG0e-h=GyX-_&b!O)<YWImSj@uk#nPQ*ZH@f7}4T&oxP&{F|mb8I_sf6!RLu6OeaxcV0koXkPN_6|iw#jIrK{53kRT5xZX)@4*rR3t-!46N#`!xCRv<koRIK$d$)XF(FUZXUE7hfn&x(Ik8{hP7N+bAeKCL4KFX)56y~K*H0rW#Au@my6rhy*dHQ3(;ZY`(BtyEq$tqXx_Hpg;(KsM>9kCG7F2#Zb{RF2KWR5R1Y65Jt9b`USINuh$0}Q0rz*N{{l61&rP+6tNV65<Vg&}N=RGaAvm!GVXNuj-r${KtcY2sBn*}UoG)tVbfa7A%Z5Vqli+-_M-0eg-TKTl6YxG8l9KFwj!1<P)eeLH`p{f;>{9f(D5yRm+N9josG|-4bZZD%s3vm%bq=dx|Y<5YmRk1H&GSnjnmyN2>g(}bt(gJrv@n~Zi$sllY;PSf_n_)R?R7K2w{-B&vr%^s|0yyJc+E&6&d}JTK2dJv(5*fkr1KQ~C>@C@Uu#!fO{OZprOh+xn2eQYA{eZ~qmE;^~<|#6Rier-5pgR!jhn%xit#KiPY!5v<(H^VSELDD<#p3pL@nYK#q@+y+U0>%_X*;_0gVO6B!St3g6F2%EK{Dn-h{Oy-k^ziGX;{1w|Nj?oLeXj})pS=cwliCZA@5$gMd>pG2ItlO2lCrqFw{RS1C%Gtsfm>lJTG%0tc}*S8}^iRT@Dn6o(JQhnnSDeV+=RyQx_lEK)QzxQEDGvG`^DOU!;L9Jgac9?TPJQI_HQyq%%8Z{I3T5inx|(HWTC1&HC9?a1CU93pOVvEj!lS5m=_Sv`H&dxM`FBdz%L<aOIiuj&ttYVY%RWEe>RnV1~}gjAT=btFA91_*B9vi%YT+EZ>B_@;&hjqSdq(SzIdz3^w-jT2heAnE7H7jwCA0v7V3Yl!$eikt<}iN5wiyP!Tem$Z}}2%NPAPHxBwQI(G#}IDo5;Jn8CL`{~~j-ukNjx`bW{*#rPJMFSqXd%%m&FTFFtwj7m4p|8C3hk;aZw;JovUmuNj6#xsX=h~iP3!x|PVm$a|Di_v9`33PNSh;v|Sn`@_WdE<Kbuyy}{Vd;DRHWKmc?>2*y|a+z!Mb8cGAZ?iYQiAz9WP!m>tAb^H@;9JqX{#i^{F!}s<mMia2d8!_91sY_O<K>uDRG$Mxi)%HJ9c`M#8t_uU!`bl!09^=OI66IxIxe3kjtcNn{tll@~Z!K+PRO<|4Q@me5a}W4NEj15*GG@(CdQVe+BBT@*&A9=omFSe_~Vv60{=&#=jrUS#w4o;{;}=>Vn7>?r7VNgzrSp&DXGc4omdTW#(k51waXD8aQNQu>N@r^Ok9<!V-cupf;!N2ID+a4Yk-xUZ7K^Y#H`dv@vz_1)h8wb_^yU1FpQuclpc1^8nLaj%FH#<y6HdeNs0&`=_wnfiUWZB7$+)+d~-O%RK&DY;&{tV-!aiE;lN@nN^$%VD|v#$#+22NoutOnP;O=%4H#BsK`G^FB+|O$+LPZ;LFEzm>KqH2V#9hVG$!NCP6d<fvjkiP>`V1@G5r`ed>ty%GS-UC>t<AB=?03S_}Z@7`oYKU|<e{ofD_i`CWfe0TPt1TAyrcu<s}{Br_F0UikPh-Bjo&RN!|Bo>vO9C*9lP|l#M51m~I^;UfaRpP~I<O&%No~2Ti-@yozHV=fRaGinV#xGD#8E2&;<e8#79Q*74mFfb+Nk{z9AD66PJUN_XW_4htdJg0^!!opqT}p|oKMoDH--?I#UHgWcL(_Cbq&wht4X)`s6os;V#~uiW3IjE{p~c2;li|iPclHOM(ZXA`g_vLJ>*Gfnu+qAMC<UGqbdbm3LO4-w(Jts|=p5W#T@Qsd$Rksi)6w!`B}6`+)l82jbBa4c^72S9`9_YPuV=tBIUGlh{P{c>dJ$`SXMHl5geV#|`#Tv`PuB%JqwFT;qD=eI`T;T-_@_ZlzjEx_bVE_K1>aI?0@O^eKK)?T5bzUT1MEw!MI2fmezfU{i*!-U6QB<S(Q6LmeSR#g$`6#JeU%AyE(-&0O(l}LiS8tDK38~r`e8OZAI}s3=K^fv4kun<_M<<x1qFfLzhud+eMwY&TYv_bq*=xTd=&Y*rcz~CxaVWP9)b)DM^XU)I#I6Y@Qt>-Un)tZQdis6%WJ^-N^ezx=(ee{Fm>>bVCEPADf+u9XXqNm#1jR*SA}b)-I;5;hkK>19{{zxi*vB_wU+!R_i!uQRYD*MFp~d?PX6tXJ1@y}ieA7M&y*{jXTN8(=9BS@F4y&F-X?7+1a1pafiWQ_p7l5XG)DmDz_8&9yksjl)(?JItA+<+t|lFk{>3k3=lr=M`wGqjX_z=H%Mn*i46#5G`;AZ|6w9Z}ZjL3|21<gywPAJtR?x!04uxQa4$xw$idbz0rK0W|*)DG?GQ_bMO`)1uRaYdShA`nWRUegA@pdOVMbkB2xA#j>E8dIe>P^*{x1JZF!_P%2&31mRpn{ek2UPQ@Zob4TS33$Uw1quqFM}s&b%ap;OA^=D&;wtQU6l2(D%u*X$o`ASpKgXACw5W9ipbkB`sUT?g#H)s$cPM7s>C(=Nji`{N_PIl!htmIJ*?hyDgm#-Ms%mzXuZWffduNhdD`2n!;?Klj-b&9skmq;SbYV^7Ok(4{g!;Bd}4Me=e=|+c9~KQ|JSV;#c$kAYBRS09Qb_&DMYnqOd88HWgyLLAQ#y&5U;tq_nojk?D|>Y2FZ;@8IRxyaQ(6Va`Af_X4w0HmN1WoA^-lP2uyyi=JXN<AbK<mg6&{Cv9`}?0tL-n0Y$^-fUSTe;78eF2ba#BVGITmn^A%zU0Df>TdJ8|UIF2P4Agc;#-h`GLYBXrL~`6($S}wegL>pN=bk;r6Ie-E;;MB2=V6fA82YpF8Ja1dxzzS1>Y${d)ja(+(Gv$zGqY}r`qpu~-JV2w!D6Bu;AQD`DKOHJ<#I!&Ch80ac=VRlmue;bT09~S(fpVONDBcs3lw-;2Q&vh1{_>!DVh)cH;>ev*?Z~8rpu~SK=;5c3lb^*I8CiR^UxN-UcamsmN+3d%{GOO%&eGuo$&1-G@|0tOYJ35*3k<W_X1h<q<VEHb+aIGXNTd1{ty_klAF!}Kja1o1Bp!&^eqP`d)rDyH+j@x8Wb^WCy?pS^SF)jA#q#_8@RdP1Gj6ipB4v~Kg$d=T8%j=S<I2}MepWQ^z$}M63Kv+LnYw2D((y&`0-`eri5ey=YzH7INkTMw#O93K$qazE;IlaB0@%l*4<Z}0hvwTo3j~FZ5ge>l>BA`S?b9RK1GhZ?NL+5wglv8g|b(5?1<Zpi+#SKAd*XyxX(3YEy;RDco*eB5$eXCH1c=9zJZ2Xawp(LBzJ%b19dSZZanTE2|Ryr#PI2sTI_m)5zFqtAoOeYGTl2_DW84JoTA2QMq{Q5*=IlQ-WJ}M6zZXMX$=LLc|8F|7@q`*u>Q?Yu*_SGPn(<n-xIWd^tO)#&#9n7w5*ZSs3BD<)sK0(#g$1;0kQzcviiioQl*fV<!w(V$sq`gVqm$CR}7QW!MyvR3yA_#;I#DwiW%8-NK_Un*owX1m!F8M8``HVzBJ7|orO{_<Nq#_Hb14&1C!a!^fER@Dur^84aP8s#^6h;j-IuUCCLQk=I#Md@TcK#S8pV>fS6siC2gIsj4`u7J!^X&#91lQ6XTENdoA^5$w-Sy%*BJ%ZQYiMDvt%7B@-rPssG3-7Td*d)WlOEYKuQq$Rw{pCX^d>-Pn%VSR+f=Mbnd+j~@~*-R=iLAQe-R)p{|Jf=z05BIBnn7+{e+gFC~a2!d`%`KwiiT1am91KF^q!not6F&wqCl3^5x#<KDRy^g#T$MM{gV#KhExoCA(w6F~l1KoQ1W+*+6FhxK%AQESBF^)#S0eU$4<bhU>sl{THKrykTMYSi7*IvqN8p?+im1;66)KhV=BS{i^!kH>r3YEI>OmD7(s+V(S8mr1oO=yXl2e87?{B%+cm-O}aujNglFhlMgG(FuC>RTaRkr<wnMA(nT{!V01nO>slLUlrk08HLbBU&V<1w5nSh4thd$kIRzZ|;z+)E9`a#)jk+sBV8LA*!a%P&G?Oq&qt0daCJ|wQ=UzpvZ=TlDoFVWk1W9ZBWF|#l~9c@(n8FJY}6fMT#{xV3i1WdcyXoo?0X(^=4L~Kn1IU?-!u{Hf>_<sZptHP}W<uCgs^ybBYf{6EdBYJqUPhN>?@zHSn;p7+T05+`OUQ<tx!TbUFuw3kK6<gCj2rH#X!@ID@nC*{hXths49qi<4o_c9OKNjqWQTI~-aa$~A3li@qFfFMJa|U1_Flkg7ESQBst-EDjh_JidWlcd^gqcgxiZAl%*1b+3R?RJRM2)6T+<?N7tP>+Dpb3W4j=GhRHUF*eleB`nMj`qkI+F=HwDjCEOxrVJyDvrJu_G4%);yiog1keX<mrxRCK#u-S6)PZO*w0Rz>ScR0XD{;1S*`7e)>B~gY=-itv=T0!nLFCd-?dyi=WO}??a^c$i?Hx+F-YOiw2bB*`i3@{Zar&Xcq9{38f&$HWO|b3D%G~XrTP?Mv&n>6ZA~{|uy(x_eLFvr1dg+Nbpvb5%SNK>l2n57BXF_##zASA{P*3Ho3yU8JQ6~<-wD%|LlWfX_9=;H}jMm?C?}-jDE-V8scnzM{bF_?wKu`YHMdJyWFuDBt`C`Qx4FEN^hCy$Sm?RW$ohT4z>!%>{2S_*B2{H-bf^1h>C>^J}mngQ$Fb%MIQ?R!uUT{M1L^o2MIv$q;M3L?!exsAsxD4_D6w~R#4ZHSeYX8ibeTPZ!ShbQ{lg^q=m=KsMmiQHbE3Cc$Ej72ljTQ=bDAx%~${GirPKfJ%ZHdAUxrydIAIyTzX8%l0)O<&wi?YcFM2QHv^&@Xkv9617cMh=m3Tg3+hzeB&gUt1VGF!ddG>Qs`inCUz5)mjzpV#P2#n(pT)RFTZ5Md1NFc+fXsqj$I{kX&fG}WYTLk?Y!t=hN=QPeqC@Wf-I8-oNUL0m1ueF&PTAte6yZW_ScqaarOj`k!xDcIK*_J2#IE$WlA8>+0n)S<$}NZF6H7P-7?s&#hPa^&tC%>VNLGxy*0KW3VDq2D;QM3<U!aAk->vqxWr26vE)iqG1cLu%LW%}U1@4)Xx!tE#oza4qa?BoYrw52t!Wtr==8nh95T-;@z@Z`hW)P)-Y*pd!S5VZi%L?0Z$=2+1fSYjRqdJ=L(3_A)y038h^*LGC;s<P;liD?n^5lNjQ0OCW}sp)nNZKY&^u^>PPp_8$x45c}Jw;9iFet?s2RC~^(d&ixrmtFz|ce-kpwQ_qaYbv&F7Mg?Tmz#?HviB-{4J`&1w7b@F+P5%Q9_^p>&C(!TngH~a-7m33X0bSOuQvI2jR$j`<_qUy+cWmM6x`K;D9mfDc;YpClG#XgEwG=L0fqR4s=d(6jKn_UaiypXh(D%TXGxozV`u;nigkdX@cSAE4=%qWdZfzBn2vppey6k&!AYRFm@~sI&tnT6p?*wokC^%t0iftTB)CwC7;A*w!E&?bsSld}<uG5Te9KXmTtojf`D8&7fJ)Q?tJ^5rqcqotb|89=kcVl@}4AbjB4yncszFr%5MP&RL{XVN_VMN8%JIW?lR>eFI2c=Z_ODFZ>Q-i^)CV!1V6-plT<eTmZYK+P(DUpv7*BqO1oI$rS)}!1G_+X6032{&O=(vf;{B;ZpH~t-FYB)?o8nOD0{7U&7s$NvM;Vm-ixZ(xx&bbEup<5h<6I3l#?x|8Ol!MSv{PYa51RPu32rKu~un_b3SkMsc$e*X9h|`1`%*6J=uNCEgiSF7@iQrqt%kDH)T1?szW+m(tTC(hZM+6u&sv1BS5^bxI9aHDh!(xUD0U>23MT~_8@l2m~&Ka1?)i6M4@md7HN(FWq?ABm+<Iagqh5rWbcvDq|>U;8;0STxNTfEkP+Igsz*&t0?!eecMzy>j}01el+%`h2e@uA^Z?LrQFkbt+-C1SIRe8mM(Lu|nu(&}#M2~<&8N1=p5F1qGteNfk%>{5K$=w`?7_u$In{@^kB_2Q8}C_4v3dX`32ToMIMdT35yiMpz&plw$SylNv%B<P+qg7T{?i|A!$CDvo3P{rm-L*y{WEq-SVk!0~48(vZ<PynEDC+cn5-F}$@Ec^P8g22DZz;mmU4GO<^Yc1ZqAv}8XReSHdVgXnAZJSV&+%=xSA(QA?L+hsLJ%aLxPqu7fT^s5GpF1J(@xy0s;edO0C*x&xK1pF(^A||xo;H9QV2Ke;<rQ=>R6`Hc291O-S-doQD@Xf9VF6Nr+;3NNo_J0zO-A3+FvZn))qf4V?CK^I_TGhlL<vR$xj4J1In_GoIv27y>6ePj;LW}@D+2?fE;1-h+y|24$5!K@B0|_*m`<RAl&q12Qv*=T_Y(m;RTcPp`JSzojwMJ$7Yo`-+9l<K;bD;IwU@-rNQo~?kYnh&fgmV!fFj7;AA;_qcWX3rb+-JjW@$UX=#FYOCr20ord?4$pjnQv^!Nq`Sw(yX)>fl@RAjdC5D4IvjYP=Xr1`7uV}KgU0z*UrbTe1=$3ij$;-|9Qa;YM@D@>=xQF|`nJk<|_>e*9N5&)N>hoiWjsZ^pnSIjoNFp{h=5j$t9ov?V)0jI5$wGugF<>uLAr!qJL>$e_bMI#aL2`s3=>}kKm2)0FCgvENf@)i*YFFaZKQvipl(Rn5x!0&m(_oehK$T5&aav8WEe#G(C!2+1N?shg?<XUd-W3*5Hf+S&vb{P>WtYJ8^vU#w#bAwQ^02Sxw)Q=8cDF-b?J6pHVKGw}&oKpEWUre~$pptfidzZ=i>@W-9tvH;}3jiQU{Rj;x?B0&lOT}WSwo&;{np7_)lPC6@J1qPgV$y$7yD!)TjjY0<hZPQB+#jakE|>{}_rSYGQfSom2|CO<zE|e*OCzS`{x?yxtT9w)dlGbi<*E^*2%M%dSuFuuX%`UWM<X`?Q1+{g*)N^L{DN_W+Dwn=)&dr%;`|iuWhQwjZ+ntvu?+@-rtdLyKG69gy8s{-RIeUfD{9?J!Uu^h=6RKZ=hCd<oa@jiT^>1x!_`8q<W*fBiUc)NsMdr5>oSZHm#4&-7AkY7P{Je;4&&%g+K}OuQ)lUNDaPTc=U}E70$lql-<S=AG2yhz7&P@vbcDC}_=lFmC>y-+xBqXYhzkr}m~Zz|a24#}yX{bgxV~7tIciJcftN=9>5$Q>|1H+#S?u}h^M}}-mt&@HtH_?)EG1R{VTX>Nye%V*dVgC;<9wpKApPa^7G?()a|?;d!R%SJcSzUytav3PrK$L9Z|7pb7t+YU@%d*u;iLZz7S@~>7u(COiV2rn{;6eI6lcYciq~h_lcQi-tOBU~7JHl=2OB{FnWq;$9xw=n_@2n^W}8FhCAY`FcSI)lwHUV^abbt>d!Fz@W!(B|7^_K1P+lq(cpM{neL`P}X)`apM%J4SqYr6;tSpOxC?a^gx-OBgl186CAXnx=D*ioaTxC14YZmkEOA47gYw^K=H)}qnd`B|LO0^5%x!k{!C9`_lY#qFnw^=ImUty(%C1c{TvR>d#4ee-I^Q}RGpkb#H;AP+&c2?W-N;f<c;4uKiJl<o!;q^?&9g&AknJXs1Eqt+jTb*Qr>bNY~SFECqN+EfKan+Q_xV+z6W&>=x6Tm1(T-3<7)Ssd3p1Eo{`~*lKy`7g@bz+v_dVKO@El?nKzf;YxuB=#0{ujYjhH(=Vsv!ggs4kRwSd;oCD(q-3Y_UwrhND-{-aF7SOZzUEIV(oGBh^>mWG=)?xty2FNCWg4e&xnvx#&+-Uga!?J?Z22L}Gv^#jy#7!Tek$#-P1c1icjML)IO8W<Wh}(o8#Dc5o50fuvGtRcEM)zsK>pUgSoNlytHtzI@9Fu7s9qxk42U?Nr%S%u)lTs#G66?kjM>AR0{W>**&VN`1UNVkB0nT;5~F!RHfV=p7H5S#Hx;6fLqB3E70;uF)z&;$_%f!G+P8i|vlAzK0QduP14B<`8dFav~-hz?WwlnZYIbdhIz^mF*NLW!Q{nX)nC){Wz_XVMk<`HkXW5S6ulQ)&_Svl6&`_`GgK-85qVo$BRUT1jnS6A6$yEc_Rn+q;XFY3Wt28a0ZW5NV$A-+uN|?`fv%rru?GuT!Ec*Q&E{DvJY<?qOz>v7`Q*usv9Irf0WY+NbEd~5#kMDrXnrBgiDh8q@SBZ>ueeCS!>R5IhM6EbVl-~LidcIt432m2&ump{CN{TUk_5C-~s|Eu+?lSIjBq4!;&}^rRvYtQ;uTfMd+Dq;b;t~Q0I;4JKY4X7YZsY)J%cKEk5T-NPf{c21k@r0FqrE?7_4MVVf`$ey;@<qlb&f-&N6v7vn_8aGuG1K5}t4O8828&OqJW*%|{3Sq!#RFW645<0kl8NwLEbGZybKa5yNMbFaw+h-me7z#@KF={CS_6Iylb9n(ttX?k*;35o}!KsmhN|4A25V!8n56k|oKrcJF7<CDzr4Y-_*O6UV9>)FlBCX1ME=pD?se3bCBkgh+K^1qI_k4S53tt2jvOLrg>HJbVNrVN27i^dB7$`pgdLq`gBi;zl);km7c#BY#<Dgz-RjXHS5S$Pdljyx3kMv(LqWuEdtb=lheobrXgPpGGMQ>A7gUUmOb1o*$rH_F98k}{IF(<%VEAW!Unn%;pnN*k70J{g+F{Y%9fi+>P3p&DusL-z{9;vfCObL9y3Du<hTezxSi76UKEn}x59z>G^;rXshL$x0ObaO;b(RB-62WP+kbVDfVZMJkLe>QAup=}0Xs_M(X$P>q)_ywB90Z!`hZCFlqj#JF|@|FI!wz=10<vg*uy95$xi;h3&P4ruMW*k*@oK8s>jmANp@BL<9NwWW|X9Y~aZ5lrjxjHck)LXcmr#B#IPy*Jo|w@EbdBsLS)y#_pW2Dn*7PsYV~p76M0)6dT<Uae2`Mnu4>`0bSZK)@FEKFkb!nc>9f+x0};7UuIk{)q%?wm$OMDkzVVuU;Y#2{{b|0=+-xkYfQb&FA<2%V3ZfXX69fP~9Jpe@h6)0>o1zc7&D%90Yfm;y!SzI|K$hyv++coe<Mp>yIwxPdIGDfkG@h2VvieER^Hs@htY_kSl)#ibrDyGWWKt{9!9OsRV#-ERTL^A!MCyEn%`Ff%MXD159d@vb-h|r9Ck^G$G>l)8J{3Jc4c$T}-&MYh)yTP+LK>D$s{IMD@?cW0~M^R6?{ee?rtK4SzlmMI0+h;?E69Aqs9?AsQ4HqC%jk3G6~t{G}<yX|IJf@R{q&Y!fvA*fR;VUvB&yA1NsC<)MhYy|CS*n>5hVuKgO2dS5&ungXGgPsT|Qi&B97Zyu1*T5)HGAt<dx;520fT8!N{lQb~`m!oiQL1O&TkB*2(m?6{F@J<~MV%COuFWrLq>+%mP6Ur=}l+5RiNPmq(h@Q{+pKGC)2Ttm0t~l|DWYOJ(&fvePY=@dv7098m>Y-E?mrfEK{-we^ArP8tTBu`J_F;<_miF0KapIqC(I{o1^}Wy^(VDAI2P7JVSyaNSELEUYVRHE5H|P^OoF~;f#n5vyi^Wt0c`T8hWg`d6y%XokzN@7b@J9HOUo1{miji>(pSl@}D&#u$^Dmrs71Vq`VZ~i9;_6WFtmZ5ZI{^oJ>8+Il?{m(UjX#`d4jDIsar>&jYA*zR?`rLS$EM?3_H^*rPt3+b8IRg(Dn%I!g;V{;P#VlxkOmEucAKzx1y>>|p$C$C^LqFoblMC$rJU?S3E%DuwrcCQ_*WOOjn)oi{(S@>pg1yT@LYwv^19;8hmq;?h9Q=YIuVfx9N$Hlyn(Pi&f2^L*|?3?|A~{{IVy?7SK5A$7s?6`-W)7*)~$S1OQA%9kbqphTXGIB8@k}mcV#QFCxpMQn3NLnTPN%`;Dk)$-O(bAzVIxLSWv!tHy8oY6oBYHZJJdR=H96)-vbl19YYKj-%veA<U{DA66FNwE)1Ijc7!&CEpMKQ73m*!dibh^e8$Sk!BEq(iFDHvQK$ie(G_j_@~J}cxjQS`gM5==#W-UWdNHHD*Jd-ID0C=d&m{U^^_8HXZ;BkvSZsjM6F1Q1#qsNsln1!mro9P+KGavjaM(<>p^YE}A|}hCQvo2XAR7AI$lybA%}NoQNE9STMC-5**}>VYJvP!skET9wHoZPs2kO9Pka3ckDu&3hKFoP|fU^I`*qB}O7;cU|#iQCHT35L%^{yX!aq0N<>Uf`<ct2%Q@fMGtZOPp%z91|PC*7dRw~V@HeG-sL;GPi3f1`3rO644AN7m(X_oaF`HQXvr>3S}s{_tXT1)de@_k)1WdkTytY-P_lD7;{I@c%#Ver-mCp}r}nO_2>+1V&+S-`eG)A_Lvi6T9W!T%0r~CK#-A8?f4qDf0n#<D_M(f#nzBi+Km6g2@9ncp{b!cYl}OwJU$JKX>I6e-qnfOF;~Vl~7RHML~aDn{{?<E8^ZA)|RF$B!c{Dtk^ra0PV4v7|FoGp{s~#Q(K0qzrI_#sEC?rtZm?3cW?;rDUo1TLfFEin_V2=q%%$W0>|!TQ%U)6fPBx4uY>g>h&AeX;Pa^cw1^5Rd`l6$t2^x)4qCYl5r%zHWbAtQ%mv#Kfaf{FT`WkCIM~tS36SS=H<njyKHXG56&Pp|J%;({dkxngh<d)Ad?Y**k~FTggO8}Vi6R0lU6h@Lv;A+LKN#M*OGfi5h$j2+4Shj-U{eIl*g`NV$uUXxg3_RsnyeOvxO>ZxV1WcC8WxlR;i-aw3DiP7Ral2Qtg!;pHqq2}vEcoN!}BAD#etHX)UgFYr!7dH&01+AUf?oO@e7LpZZwr}`sRZ=uQ4>}A}*N@y+d1=j28E*Xg58X1$NiryoaZl#=D<L*A4TuGrf;IS3ZEX=?)1O>6{54(yn7Y)Q*<((2D?Fkx76RTnMRN(?i#D`^JJnH5n$}3Tp1;M~DKu5ZY`H9_-PeLn*B@2--c2_7ZD=+6Lj;9Ob$!5lqM8_7O}fcKTA<tk-u_GS56ps^S@2hL?0&DO0<rOJg^+;ZNh{E!7y2!rjZooX(cbTqr$>Qz^dlcb>+Y%enAm=4B0;mE*MiRao4B-2s?X78x-(=D|d9&?*&Bb6Jxbk`y8wF^<DN#C&F$Cb;|{<Y>?4fa{OaPrNF}_*E#CJpH2H1>A(E)SCtmRs+0hL#vaB!cG)=(JGk)&?+_(4QTcEg|0buI`VxGaFgc5P6tL5qb7#PfTm3+jP+s5k8BGG3jGk$131z9|4TH$AOJPP;o(VU=oj1^+*l7;s00|g-7)(*2xPt1Ig3Ojd<+nT?i&NpK%2-{vQVWm8{KkqdfQuO3hfYMD<`s@@XLq|6jYDN;*j?9BDRw5EhJ>$!vqVRN#z*iG`}{4*1~fMzUnLLK1rF}T2c|;@b~I}75>BmXiyzoamizfQ%}9O3tFjgsu;@n!uf(GA~CxeQ05DqB|n%ip>B`3-K7)W6j1i|lF(43HTW_X8LV?y%%CS_U{dGU1~Sn@3rckjbVbK>wKI^OAq#R^T#<=~9N=4ndiU2ldf3&bl`93ia-_D^#Dai0%pabnyueVl-efadY3QlL$^oD}4CRI((7C$W{+KvppRA13;N4x?nM5ZG`*b}5qn%RLw0TzlZ0=r^%59Qtqw)f7l8CM{x#G*0pxw5S{a_V&A2>p3a4)GQsbG5iB$3pjlWSL6ZPg{b|6fL7ef+->tJa{9qkgW;13kg#U*I~^`cC41N*f=DRV$W~65&cR6){_guQ9>pYDOIDHeBqfN`&-@-CU7sk2Ljgu;#oDUY&4LA3Jg^dqZyr;JP9=w{xaAg;ZCazMJ%CeKSCk!Y}Hyri1RlSiZYxFpEu*t0I|}G}c_!SpRjm>Tkh;B2Y;JB9*u!1y2Z$PajJVY=#DQZWREibXi2!>@m814`zl24kAOpCMg&<B*Ykps;KXh@~~d)zW=zG9}5q+g+rbEFn{QXaVrAiKmV5Udq<`nfEZJmhNZ4<B(kriba#dz4>u$6yl6SVaE7d}DBgVC@jx|@N6(KsRTL-*8ou$ozheS0_r$bKFePUNC0!RxvZZey6q)Apc55-n1ji}djvKVSp%7+_<|%07!_Aa`6yn<LU`s;wVy?FH_JqzEsDJS(A~>714;o%)VBtLyp90SKD-#PQ>J_NJ{>YQ*{(R8~@PJS3GRPRAor(#k>y*X5ffpXPy2c-}v}bN&w!0#2@~4R~7sP)wU=XswT9kjqw`Cx85GOEBA%XRuWm3%~m*Mq3m3B@qNDve_x`V!_o5m4XYA~uG^E>0j=P}nB@K~BtW^(;~mRRpqiLJ~5BDcJSURe-E5~dE{m0z7ff6+cR{_HM+4-ADf9>+f+S+!XJbgxG@#cLw@z*%Zlf%7}7`i}zvyuf4l#&6~^|FM#)1F}b3l$#|qK5^{hpYt*Q6*rAl7h5JNij?rczOK^_&Vim;hPwulZg4gfhS}!fYN@hs{wP+VgrSPo>Bj(W5lfYLcL0I^(GBvZ$K5UlCGq2ei7n^O@TCezgd1X4rZ6%jQO<^NXZYGd=&7~F1#r&PaJJ*6j0XZ?Uie?50Geg%R==Q(&|r;vQ!~s3@D4pCV1}V-BufEqMw3VN-@-z)iz~l-f(o?PYo5UjOk;We!s8fa()VC?k0WWMM>GmFVC<NaZ76+}f97Qb9+zFZJ2k_MvuSSVA;Tl#rEK1YU{`1rW#VTv`VfI;Cy$gRnPbZ@oy3|i22h`$yrwUrRHM^Afe4$nS>Z)^4(s!~BEj!)`!nr2-_>iE&|vo_OGB*Cu6ZwSSImY^{Och;cbBpyk%<K}a8!d8y2IP1kr^UmcR+h|`vA;t*baSUl@u7}`Otx{N<{-Bvp*Ub{OI`1q}j?D2i7m>_kf(27v!l(*~1p?5OcAj++m+JuZ~=zEFN=MSkaW;0u`3rMwAc|#7n2$*j_dDNj!o0jp_&P5Fse)6Sr|0I=FK-3W1<Fi)~D02w#B-&xZ7QWFX(cUSnZ{k2FG=*X!*w?KQXy7Nk2U^4yDB#rEIP2WqJq|DTO`P!ym>$}x=J>tDwDL<hF<{B8Uez;;VM+_~D+AljuyoA9%|zp1M_D%qEVJrmB;0HPwyz@Xp{LbPzbF^FJx4%d47=3OJ4w++YObOrj1*T;3kItX*LeSq6wstvCg>hVy5?tbP$^oTOI&$GCsTNg%=K&oO_5HP-RtKMYCpja;<4t*<rq8_ssIR`MHK{3MK2}lQ!>Ir?M)2O#pZdQIg(^n2rw_?ho%JYl3%cbrWL4C^OpalwjupVen8u;PgkZwwS2L%gMa_mk*lLVgN<HD<o#?G3vYtA?xjMmn{hm7R0TKz6yBk73$>Sri#cKKH^{L~zK&0CWNi}ds@)~p`HGB}N7x7YBau`gTS)rKanfBvj61hBCOy=Av)yn`uwGT5=v(<aS(Oz__p!qL%*T^XNR0r6;TBZWzHaiEtIN0#aW5!wlg7*Q;hHX&5>SMz8e-`GBt2SaeNZVwqAQD9CyNWEaS5_VmnlqL>ChdFIE4z>}x323GcVqt|EPf_ZxEjDBJQCud;TIJ9zMulxyR%JQ`zl)=?MmUN(_opVbx|r%oF2F;%PWL82TLM#3>;-S%tFQ|O=_k9FSmxJk^3+Ro<hW(4kCi_ZNX?*&o@tj2r__8;M`qCEG=udq3|QPyO_%B?RESvPltD!oE4V^jnq}U!xEUh0&M`ww989>*8{*E`zvE<LPqXD$*$TQ~d&!&*><rF7?xc^A-0?aocW4(zU9|ELg^poKL#@9NBv@1vzjY)rm0LyiXuM)=Qyd6DVobB~#m6*&>r~|qv&m@m4^re(u+<!81d$4+9*~+ymrg@EjKMJ4t(AGCiNM@*3_NNp6ZE==B_Oi^Q>4j%Hlx|nkDS&V_s##QC>+oc>K15+#C<}+T*#ix&F}$1ayKH4Anx+^JmJ!I4a^Aeg-ySp6O7iHpcrHrL8y%%gT5A;1cRkn3elRNIGZ_f%O0VAMU>VALsMZ$>J%0H_=J~U5!;6*>Q40DNn8?zi>wm7K}h3tTf7>_mpi_er@?#*B=+EI6<RG%5lRJE@9=$oM}EPT_Q01dm?<;#$iAc}$0=Vx!!Y*dnKT=>cS~|^S6y(N9_qahc?@hp;ta0$PGzFq&IMBijz|L;7!F*EKnBHguHbjI!vy<{nZ9zII4XtYOP-|TfkTE!9qAvx6+o!D0~k4UPugZJF-IxUp!r_>Dt^+c1^>L##L6max(Yd5;~d*V?b~eYjbZQ>TbjJUMliI@#wIZqa5nm-`IFM(I_N=!x&40!gG|Ekz-Lz%&!n^gP?yLQz`={r8I6I>s_y$ZjmcvoW2GW5RZbs!A>K}L@A?J923*d^_mcE(qKrPuy)n#0#&3s)&)R|9s6-`-Muol^V7KI~(So+32XlJ`d8FsGm79o-6hJJxF}3VYs<msbR`TY0BRC4-E`QC|&=&s?AhwLi4}aD4BhV}p#v57NKY56>k69f8_GZu(RLx`IY@e}}efu!q+%C#PIQ8pH)N6IF*6MaTY=F;1Pav9E=gaQaBHry4C2QpuI4E7wP14~$TD-_o?`^VSpz~ap`6bLZY%c_`@=2h{VnmN7%d|t+-Uwqom*+;wZj}5v`U*qjRGth$OwyN}273YKPyejX%B{{(u<%JS%t^>+8jVPn%5uWov{ti%=F0J3SK4<7;HXRSV(p*(kB6^x0p@(5w=8I*PS;RB9=Rqdx#M+ea`NfSZtHLq&!+^NodM#}26v7)74u}-R_lGaaDfq!sHYpvJu6;!kBsGdWI4amDns(ZqGuFMh-7EzyJrhAi+U_^J-$b##pv1ToegL&yME^EUwFEH6cHaAq3t>a&;>9*{_5iC!A$wVt^MJ7ozk&>Go~o00P%@q9Q}zp?cpTxt2P>!TcpcG|Jz?bPXJ-c`3RJ&VUj6imf(xp4^#~EYcdfz{AXai+@JQK>SuyeQs2wdV|EhQTtdFet}OHk;Foj<64C>?Y|aiI$pG(OonJU+;@+-#O{&%5Dm!voVL?m!mC?Ng^Z~Kf;Pz2XO!a*aN*GabU?S<lQ!vyg&RlaQiJE&Fd=z4L0~JU%ru*UlENgI6E@K7Pgk(H4&d$XzeF(I@2x%fE7U!D3#vFOUg_l49Qt}%m|HBlrM*39OxM<pM{%u(B<@PH!q$U!Kv*QLyj7}VoD+TbjE;A9rlDwLyo;3qNp*!IN<;@}aFNFp{`u*?NfEv*XsstE=pzD`uf}dkUNaX+3z*;y)&|g|%CCE-RtRI6(n2rUZQQ06<9%|cr7Gvj#EI%g#Hl;{{pSNcLOI=E8jhcQLKs8sEtG&DMo$!0c`FzsJ7nb4qoQB2zN%JXF6=pkIB)7|h9>+OWg#fFvtJf|@-KV)(3ktSO5{&h#ofoy$pH=B(&;=z@nhXxknK!P^$9(Nu6t@hqmbHTHewaFhKaMB*-j;Ah-e6o*T<#vx(Se)$#w2DA&>szle&1?h1~{V^;;52Hk8&vz?a2a9ZNWqn8H@;oq(7iN>c`36pB+Ru6-v(ZS&9|5()gtT%rzVeNrtT5+{F``YerLmEGXn0`~!)c(`9%@J<(-Y*$gz=dkg@r?TSkMEZR?M>9u{0Z~6_^m-wK88492Q)=T_2vSTg)9PPi@Oe0?(K%ZAVR{?GIfs%48WA@8?o*2DeMhE+=Z6O_@;vu7zB*_nKJHxokkwMXh((zQK53w$Th$&pemqr30MJ^IoG{%6OHH3e|oJ|a0JUjP#OtqKR__lvp=rjy4luq3J=>c1EP80tki02Sl4Gm7X)PsBuvLeg>JOJ3x19%-V_1J`S7O1amjAugo<tGz)3LX@Eayo(VYXWifyh3scW1%_aii0l;cQxuqhj^_QFVglQ?FfR1g@{(hL{2&XG=O#}I$IH~8h-*L(0mORcY)lg7y(&&lIpsc?ow=_-4oZwHAH6Z<Mmz=;(rz<xQ7QNRu<k6g4h<fDrYHJu+%)tUiz{<=c}^HX!+W=rKD{N#BoT1RJ;i8F9L+^;{OTWC(7oezAyX%YuEIwnqxJaTTI@fmG2~A803hfB06l4dk6;vnHwgjPQKD8*!YF+n7b_mkq59ndJ?Y&*pg)V;~=#sXF}>wS5j8EEU`Y@kUY9aGYN1V@)+01l>}kmI%`vMuun56lf-OA@e;@!_}#8TWv;+2`u(LNLgHH$QU_mM|CdA(OtuJ%I!Lm>25LMzCx`{{P6lWfNh#hMZNP-TaQ{tU;2hJO&0c%Wy@rkPE$*ULxKQ7m_BOIgpdFP8r1Ux>e5%1EGQ%B`%HGBc*vE_{lPycYV~F)+U~Y7lj0aUGzsg5xPTe`&gB%D9<=WtDSDuj%Kx+~!*7oBaw(kLV)9$I_&14eiq`+x;YanckqGC9P!X9F~=>ulBZ+g$D!D*Iqv#+csDU1wC89BeofkW#c9J0bx)_ke!33~feE%nfE1x{{0ais25*8nKDg}VSNv}ie?Zo2vkyfxt#kKy<_^37FRzl=Sb+@QPc%vwv+w%VuV238{A*yz-6b+{Udwu0Oxqi~A_WofHnVf%2xzU#1QYkfWGC7PJY%OE)A3~2-jPfC73fwgSuc33-z*3g_o($p?v&^%!5Hj2!;6V){be746XXeo)nnAD395pSy4NgZ0haId<M%Y)>j?2*-+BxHIs@XBi9mvP9YiVV$O@!WJB1}WFzjvwHnjORV5G(lEJZQF{FzUbL#II%b=)DVibN~xZnoyxL!Oq&$S?X;^?zaJ5wKL9tPdWm+Z({!X{GwwT*5T#G`VJbH*5r<5_NA*^fL<j>-cHVPp`-c(=%nwT_mXuwdPxdupv;M$=+`g5_%QsN{=n-bj$C=Zl6KBtG6}++`G~{&Fs!2SXLS#H!OSvH253cV_>7y&XMzBrr?Uc2QITH~vfr`=6=_-!}2p|AfPua_$Q&c5Y_6Keil$><-He{QnjR`1iY@>=@3&mUZVbNx+O3%Mc_(xWgmoR-Rv3Z-I2yb354cS%H_XuX>u(1cLC_}~)V@GONT^4{R*;oL_gK)M&&IDgPAg$Nzrw?5EHh{u~dfQxUmci<+F-GP}|H7nEZgkM8gN~+6N0BHyI{^pJ&QX|&TWqA-q|xCax2{o<8O|6BUmzmN*bB&&Jkf(rl8YiYzM8=4=2&5&)g(3YAa_-Y_nk!dTh<{a@O383Q6v9(z2*xtH@xTlyAI^fa`H;O?h-nf*<pNLS9qL%CTkehQ?dsP(D7E!pD1ZmkTB~%rS)WEdGHaO3hY46!?DrBA(U~?sJskX6#9IUu|q(z*+?OM#GeFkmb|xMK_S!<j4$Yc^PNtdsA4GzQHoTcDMqM#I5Ck$CH8>*%QbC!&kwN9CP{i8p;0L>-agY4P!!+2iIikDotWF*DBq^7PO$!=r1>IOv(dz@z_|}7uXeuu%^lnv$Q?HGT&p^G8w@z>?7FOmz@^*XM<M|u?-`JYJp>QHfgbAL^UcQ&$>U`R#<%@rCUf>EOI)E%4mhL~qQi7y36ZG_)4D%Urro0n_@J89)+a4WqTcj`*dvjP$+5O!=2mQrKZ=_zNSv&B>&h2FiWwd1e8dh%Gm1T@j5bcW0->pTvKlLJIJ|hE`1a<99ZTlH5?NX*JS)PprU|Ll+o5Q^kjPKig9z-y!31+1VAl;*q)is4%Jm9~_=?*wSptKA|6DFHdZB_zHgY4?|9+_@HUpA`bvNMnXJqfI5~R{asWW_3xRR9>(w0O{9q2Q#q^M&{R;`hi?*`upDf6W^JXz(V?DIqu644X$BI_f2CWZpwh0R&eTH(`l@(vwl8UCHkZdk8M@&yY`2rjoZYQpI?0_22fw3)dp8x2`A;MC!>KTBMe1?C!TO%9S-^EOA+P7EO`0bN*uB^c%XfDC+^V=$ktwj6N+aGtJg59dc+$fRpz9sIsX*T;7Ra93L&?%<JftHJT%OCES6D3GOOv=-~H^@S|F7x=hG@XA%THNi*6Dhx4K%e_^UqPylW%d<LnzgF6?9P+t<QR$MGjM<*ALC-_a;vYVTk~HK&rNtE_P44Sxne``YS!rMtvj*!8EUBzfFYmHm3wk2Kfa9{p()&fEySo3C^(R;_E7cIzu;bPaKIK^q(44TM%QAGhRwgTz2t!DR+2(<@H~bTr-N3WZIaN0FkT!1?D2n*GJ;rPg`Bjdw<0hwiuGa-9`gTK7nZ9puHxMp5jD(2$p4Bd5azyJz+!?oM3R40N&E$3Z^p#mn=z!HvCQ6A4U8$%tX=q|(smNMe&Ce_$l_|xkuD|;$Joff6g<`9b%W(~2tNxh8cZ&4yoH<ap)0?x<nC2+@-Rd#A1Q1_3R8x9QM{Z=;!oMKcig2_nYf32;OnIYU_I1m7oIKgjQC!i$YBdd2M(n^kQ7Brxt;C^fS5eOA`QQZA1iw(wmlh<lT(0@0N8xAdSw!TmDY;hVGSSm!+A}AmsJCKH^Yv4wEsr!WC!o<fAlSnV<<rG>#HQ~;g|dT!PX1tg5r)T6u+u#8hyTT6uaRlZH4e_z;QN2vq_~7d=?d;E)1*8@73EY4XU93gKZZfh{}q|d<L9qFEH^obbk(N+q{?;<y87l^-9wF^_}ecNpoN}irjYWiJs$|K+w$`WRQc9~Tg<;#td*pOwMGOye{VT>nP%h_@SgyL-GYqt6nwH7bQ)&=kn}|K+stS$p-rr*T%-AAv?6ipwXNsuR;yd2JmsEVKLAwQt0l#jUj7Smm{=rPz9qq&YNw09Xuw&1341is=k}5EbsalHFA;8nw@(vwg=)kyFlaQ$0ywv;OdJXRwFcXHU>V?lI$kBy#Inl6-0h5}1hyzIpIu2sgKZ%C*HeJ52Kih~(~54$^{#w&xLr7%ZuCP=#Jc}@<F9itf}^V5`-(zhz5R+CqBRX9`FzY-`6F&h*Xop7)eOjiEO2EL1Yp=%G3uVr#7NbH*(hn;+OOOC+)7snJTRE=Pq<h60sN+U$$BD=zfp7QbXO2ydg^oMMg;F{QgLk_`8TR)$_t;5gF>Z3n}biLul>isve+x3@|k5j2OCLY!mk*}=8y{7lL-5ls!O$_2?A!<JbFF4JdZ`LSNhsYDJ2beP$}5ip&GdIhG;;6mNi_6YXXMGli~S5LAyQ<iV}i-Z7QfJLi-pxK*+D=qNzf_p+P15-@KyaDn8|J(d!7sZ)2Xs=ro;$o<FFzeEx6mlQ*ueDG_rrUg&Y<sjqOZNW3NbP|xbn&_$hbRKJLln6QCu<V$P;(|^}d8V|1vy`0p6M@49YPutocPHLIfzV$8vERu><jtKrROT`FJKi*=fL?f*`$m6+nF7!em!3ENFu57G0a^Enmh}m?P0z{1ARrdjLgG9M^$cTh*?r74STCBx-Ow!B>lCmwNq3ie*`XoOrE{}%%|EY_^-uP+i#dnyF+n^iF^iU5!O5|<+MT>}vCYy}v-48(B;|lsBPMf<c_=N>w4-vE%7Q;mecM=5Rtrfk=>}+)G{HxC8xLtG_PSX0qJ}j#N!oMKqQP>RE(Oj}UKvx~C&><4GSLx+4N?9gbxvgS8TgzH543GAA`ia<ZZ?G`2<v4g8x^_t7o0(Bg?HD$Rx>oS%ki#S_3N#q$mkg+c!0c@jE`E%IcQ!llb4*ET$NTlw^tabJ8O8F;Ksl_%ww!OYY-||P--MWykRmf=s?;;JePO+!dsd@V<y<pW<U^K?{BDTCpe3||u<x~vEN>HMg1Pt`HxyvXX+h)Qo3Vewj9_Ne6n5|k#iBZRi&7*mV9As^ERtwNxMirxEbA8o+dQC9XtwO1tq~Ttu@Hbvi-E+f-JK^c$b$ov>!bLJNyeS2U{)hMK7@LbSJwexkHx#GuC#D>_AW1Y&PXIv?s2u9-x_Jx^GnNO+JtNay)N2)zYZZj-%*i6TX^IMJC3Q7mC4TX0COpsPdiL$J?OI6`BxL(Aevor2`%;|A?Px<I~j7@Bs_d!rSEz!{Q*fZgG77$n^y4BYJj3D$O*R{h}rt40cH#E-7}^iq1mxcu5=;^_<VjOp<#8a;><?Nfa523mN1Yq!HhCkc!Fzzy<zH#oI6h^OTADRX_6EQmC>mq9@!pPeMN+P;jy>jQzRsNb!SXI{#=@sp$cXt2rMXKNc{Nsk2}<br>dx(M>ed7W8KDZjW{DY=z;>{h$eXDVa6LVmB7c=BdM7WVfnx<Ab&IjUc*t3AC1b-BK7}ifB7S`<>@i+{3t2Y+l|hkFMc!}BT;w9^IE|X?LVn<tD6%CE&tvShO7C6yZr3o3a@VRJJLU$ayTx@onm37h@^)GQae(#@nr?%n}Cx#-+MmggbwHZ<s%3cz|rK$DF{qLNY*mspWvp1dtkSD71F}Se(gm$7G(YY2SAeFO25mhc6PQ2&i3efkEXk=Grl2T<s5=0;Oi{UoYU5`<t=iTkm^!Ust2aJllDA8O0R&QkH$UFC_%}1v_WH6Y$$co!UU1SrQ6@I`q4HV>!Ahq8cPRfsE4Dme*=yWcK`9}VpFVu$Y-G`?D60oPkTV%T*y8|fqCMBX>L=Cr_s4p&=n!n?}(h4H`WAJn8y$6DD6;=Wc`0Z!~#ZxPxOjC+)4wWGDESdVPFfn_6Tze*As1`*Ata`;sD+>Yk)RH2_M;ooVSgL6UNA7cE6}v7B1y6D4r@)ecKahv2`K9nrGQX6zVc`0&dyoK<7ANCQYSb-Wpxjj{o7Evg$evFYIpu&lc=|`jas_jMkSm<ewUhk|79Ku6E(voOdZL14218^!oYLudWTu1AuwC^P#*Ea7WW09QJ;ceZQJlyG;5N$1%Xx`e8#x918yo6=yst7oxbTjHa3ZHk31o&JuuLMt85PMj~mN6r+z+90M$dVaNf(`W7}hm#2=9GnS9gWUq-P+&lXGbsb4>lj3)LgN2G!g|Ire^{gf*^~amJR1O(hlGc9aD5lldt@FP((U0tm5utKubzml(gv)v^+8pqNZ4wdrhw{g_0A@a%pXGf&UEjM1%M6judgdPHDoQ{m;&^?s7Xt!n+Hk|F0~;*^$ElUsHxonM9;=aB7LS(o%f675*C+gk16fwS2Blmx4Rg$%1C`yD24kMdBMvFp#eKP6-V}|z|FqiIE`4lYEkeyaFYq)h1~6v><wd90XA!0?aX+kGr+E~Wxa~8-y`!^CR*LQ-bszQ_bSPZn7_1xys?qDuVD-YEoHh<CtQJa%v{ShftT%9rW(<>xMOT>UD*DQ9u{SPUs=d|Fm}uu-X2#QgBTM1=F~rs1?|;eGHBXSv;_Vqn%Q|O-Ke1JcSvSmbFwjs56kAWe@B|WwKali`9gh<COapZ0Y2V$|9uL&QIWCr&YyIHxylC^1B5uGg<(;fPpe-CW24C2p6vOvMLm!u$4@e)9YmgEPVD^9nq+v|G>3s2yj{yY8a-LoBP+U%jrj0();mw^_Hc7CR86Q+Yo5NmOnjP4JTL6?po?uA@#u~KZ!C%5&)VmtaPEnvH1`8i>`z_Vp{-PcyS*Qn6{w76HMG00kjUqnqBJr5r1UsEu5?+ywm`q(48&fe6M(axZr>}bnHG4s4EtErIV;53A92|%lhehy$XGG9IA%jTe?E^p3#x8U?<9Sp&RR-CcinQ2f`~v_O3)$`>3Tu3ir{v?<Qdna~1s~a@4h-8P<LwJ6L)>43LI{)$h$rig^*`HiP9BW4@u&D48B!&>+jz-Q2m);a#D>XaH`>b7frsd0gK9HeN<I01O?=t28>iIqGlPSvFB0Pg-d;*g115%&OkZFRXG5Nj26P#&ZIbrBVcNhhDQ7E6dOlx5bJX=l5t<2%t)OXnWb__*IR&&Cg_SvI(>bClnk4CHqqcdGSnE^1G>KexYl%~uUqg+t<tm*Bet7J26$2+7_pw-Kv&rfj*UP5Y!_mki^T!xen2cvTXQCn9!an)bVuCjaiouB=s;j*ZR4J}2aI*YFcHTgliR5KuTUP{#&Hn9bvc%}nrv2|?$^#O8P5O~$NX1(A*_D)CN{1#1N4pWdybi};Ob9ESmy|NjUH9LSAlccd4m`}3oTyw475-?i4!oB$V!WFOnJQidHyClJ6PldMY>QSr9Nk4mvgZbKM{~~LlTgDmfQfA9aPE{6IEyjtvjJ@GrABcnA^jY@=ueXaY;CYV%<4;zP<%EZU|I`?%jA%(nRRC?rG<ky#wS(e=#wxT1xDN*N9sql2L9$TK`^>i{CGs*D69`gHA7_-A%Hu05gH!pbfz_uld1d|NRYz-T!QY|Ca<82piYsn2(^u^YI`I6f#z?KndJK-%K=a+@C42qozl-LVhtv)JO_D7zqex7dq*z%m*_8+q_0H>C5<?c4+i?!R_4LrVGJ>W`~tM#Z*(%pr+(X-Gg-cP{I!(Qb)9~#t&V9vA|B3Wz`kxR$@ydzU8O_bX*Hr>X)Uzs(&`zDNd(TFhpTNOrBc;xw(X@X64d-A@LAmHlpHNn6qP94MfB_=)-lG|Lz_(45Tj&Y!=qB^!G0gWs?c}^skKo7_0eEgrcPPXz=VUPQz{kORX;9U#5XY{B{6=wx&Wm09iNFenJCqd*xI{rMIdNkws`k)5pvJE_7g5pof&NlUBsCwpR?OU^LVC)bBbC8dKk-Qk}odLg;AFPWiIRXa80rqbU!_ig{4K`#7*)_;<47Vz?Lqtvx`%g<M)&!Nf`HU2g_<S)Oj4zXQ^#cDwdwIK-D+_8zPs!LygovA}VY!kFPKIN7vA0IW>`vab!W$>g*B7F1ds~vd~?=n${HRLm_P_r8Ufp)`N~bxh{`aZ@l4^_#Cx_ebcWV9KGlcc0APu2E&5iVSY8mwmO@)M|qnRu;3L=7eh$DoZ16w5)yv$p(BV4^NED2qj@>>G^aSzL^7(W=+%@CMp1s$NgCvUmOluSC;Ag(_U|67zYcZ?-T^NzkuJ8Zyb-h-mVG~8$95r4s}M-FbeHUO1=^WPL<p(ue<2FQ^fQ=H5DG&-gV1GQi*Xb8EWBqh<(H4l@9!x%!^QK*d_3s(rT6xLz9M73ZIi(Y@JqtKv~|9ybO*x##x+`f%_S6eVf;IDlf*8Ff#iVsJxo_JAU|53pjXe#A<<UnuE64P?IfR|t^!LpumGQ??o~a;JhBz$f)EgZ7XAHU%Y9Gd9-1w^0MG!eN)`abm=O28CA^*D{*-Tm7cigiLg3mEZFym`MBbJ2OtgNAN+Pt#?|d-=FkPrLv9#VwSX(?f6>O+HS|1U&XL1wkJ9n(yT2&y0nngYpMoZ%%2%Y;rS2l93xT*X%HTRA2jr04N0yXP&UQac8mx^XThJy&?2-An^L(WuJL&pg@X@+mnxt4vQKm+Q{-t>u3aol%~SW~yH<_1x4m%CCd-pkC6fBn%-YdRur%1yLh@CC^GLwW`q1jyH4HzzlY_#n0y+_<mdjp93`L#gN_2)-c>Rgk_{3;{Qy2}$2|jr6?<s<rR7&cN=D)3uA7e~b-{#01mxDC@&W={tGwynQ+t(~)_5GZH0C+RT3X?($r}kZG$V3?C%KFKx}^aUmC7KP3Y#$f?fPkx+Ta+53E+wIt#7r>0#;>@GGoM-DHTVmN}YEH`#E-9J{$qn8ZDQ9qFdB6`b10F^J=$5jZpQ)wnrA4r&x(y8Nw^3OI(Nm=NY^c8@9`O%5CK!w&7hkaQ&;-c6}b1S}Fz~*$Bd%L@YQNg6#89X&;g%H;zYc~p-VD>p~;Gk#8pnkJ_sw>23M{IRqE36g0Kzt7D<{mG2rrZz;Rd8&CGSpUhmHBKJrl(H+#$C!C@|8*?q8RqbA(1GGGIbwnVF28*;t%fsLblkiD+M{f7*%Nz;wD~})svkhZZ|j=BE!Tx3a}S@qcw8Te-U6yc>;C}BQR^dQy<Gg1v1$2Is7v3)@W7%=jag$<R;>$az6Pt?`y7q(BrMx>p>u^@@S(*UGIi<JyAUi8SOTy96WeViC)pRV)Yr!CAWJ<OkTg{6~^*=G68Pw7SY?<WeYg?!Wy(5a?fjeW}r(LRdcX(C@afn2F~0|Hwl2$Jrqc?s|rMYX1VzbEVya6<28-R{~6k3^Ob?y@YhL5T5<LXQbfn8N?f085i^P-y6io_*YF%l%6Z<WMszdxbt#p8j+;s%S6lD@2Hb!jmN(1JyqPJF8v1;D0X@J%o#TL4DEl@$@CP2Z7i~54-!<@cd@Zv4*<&bL9OPnKZZoUzRFi|PlZfERDy-IIGvFc}W%jzrhC-c92m#rip`_#EO;3`%(d^jA@?Jr+<o)g<?DBO2M9)sez&B2}1aC5n;hKFsO6E2Pg`RHoy2n&Tnc6Fe>8=Js`#%Q$RwjPRk{)uTb-n=j$7S5eks@uDfIv2peRs#T?f}gl;MR!buvQx`#PfRd=7jAoc*^f%i)(BLc*5vViyP7XeVTOU6>EA9SBCu}|2v*X&bE@ON%5$n>ncjyZV%~az>&zj4C5Wc4DIA6OMEz>m~|nDQ$6cck@d2TS}U(;C^Nw6QX6^c=*Yb!Ug`l7l8`uI$%0Cp-DYoz*FCj~c<84|q;l*!<+Lc&sqKy07M6!lxl&J?gjUUx1wQP%e;~dH!dP(O0e6Z?Kjk#aO+{SMCggM~J<OEyQw%=LE;c?Z0rbOCX#kpM3h*L!FgUnpJsyGYWw8u2&B~_$wU(2tckTgr!RGm^Du`yYw;~GvJrS;)cYoU0D0*GQq_U1_aaF?hV>6`jj=}1(!=INvUK)ZzLN2HKl9<A6UBnSr?=^M7Pgi7H1=RNfBQQ8R?X{J|dj{`>*uo_s0|`V&xQ#hIlm2w_AVtm`r05Av96w--zQs|_W)_a5xd!X<DO4&RaB2&tV<}nh1%IIse41ky07Wf;5$G>PrR#;~T0)ZIJhfn%0*f|^@YOy}rv#*0p8wV9muG<a5E+K)?4^1ZGa&!19)GuQF*vo)`{+fN8Z=z-M!bwFG(4K1Q_;&&Q+QG2ZeyP*%Cj<>_D%R~OFcfPCxiI{ZD<U~jb9_CTuN|CRSL)b>5^hIjqex6E^W9zf<`adTE$RnEo4=u!}-(G0p@#cu=hodeA@(oHZ0=zKYrdb0EPtVokgrWnc5E}*u0brG%M(oqb1S(il~>T0>%jN>N_(q!z-+PahKup4j2KNTS^xr%mFWvd^Zu?F5+C+5+9ZxkdOEt<Fb9KNL~umB4*<xBHc$&bkTTnu|EA@4grRgeVVjLrqI+9(*Sg^o4EaX*N!_zw$CfToG2viM)MK#GDareH3G)-z8%1?0UQeauBLI>8{@;`#{y?r1ak0Tx@W9Xm*h(28suLokdW~u%*eUGbg3FsAyL<`9!015c;+O&R0RM2fqO|MoNTUq4u$4qfW)Bw>XgGQyxHbR<*d9*W3B%#fO+SIYzc}UK`~JQ^4|O2wAWcT$&E`+Ag*p+17u5p(`xENy?vKg###K>taZmvx~K*c!$N@-PQhWAoWRyr^l6~$>@9Fger|<~R>P25gp%Y$2gfIY79R#4I}S#LzrZC325yVhbO0hvc&+`=B_RL{v67-I$WppK;w&Pld#457#{99cRM|b`#0$2yxu(K!Wq{jci2IURW|`DS?ah8DOg)=Y%Q+A4&v3?r|L%Y<O2GQQoqY`(E{<(bEPH;j2sp(HC=SU~M;Z8kJ8)FSaJW0cn36HyJX4U8=mIYX8BX^6o?#tujM&5?4%ey`s)FH()5JA-O6k1Au^oNOlfuBRq_QAJ0CvNeuH(MWsIH7v=z<H=21Fe%D-{qJ(4o<&u>_`FV@2?fBtu<UfcnUxWc-JF7`D5M3<_ULjF@p!Jl+c4*8Yx8cZda)UgpjD1a{!q?NEh8!~Kc5hc;u1b5sMPQOQ&Q;0eM5GqnvG6WI2bF3f8<z|*k8nCONMl`QHiX}Ga8pv7C*Hu2d3;sbGw3PD;F19kIn_eGm}h4YC4e2bsz`soe0`e^(1_Bq$z;kwo0?dH*yDi&;`8yfVyAt+3F=n`6Bt%&@dbyJ-fmdqMPqEnJL3G))0F=QqK%>o;lvPmBga1mT~k<EajBgk%!fIC>q%{92?4`+=*X$1YlG?sA{9{JJw<-G-xegY~cK7<x=02(Hq+GAKx%JKJXi~{NzjVblZL|L<P(NrG3P3#6RENMj-QxH%!%b*2h^Gg^cy2~5;cig$r6sm8bHB-o5wp`GDx5pWtCu!j;a-{;cQD&#a73hFbH)!>%on|Wh)Rf`DB3SXb?$i7W;L^*(*2VpnXb_qjgovu5CShjgu<}EF!aX26(tZ$v?RR=}J6#YK-nK^MiGXKfSXG(HS_8x^1Zo92FGJu=Xw?Sr5Mo$CBUeOhQ8aT9p;>|}yMD*}{>Y})YUQKGyzt0;O>2Yq4^q|uitW3*yLU!<OWM@TO9EhwF(#Pz0_p<U0@ni0vC6R5G7pP~u7NrTF3Wx`J-{2-+W{W&PE4VBQ4x52DNkvSbLt4p*U!!uFXwW&sS4r<AYg&10uERC3I^OIkJ~qT<5Vb@&6TF8>bx?l+>Hf#L#Z(PILMp*p?KiAkRjB#)<uEMO`$Z9)Y6+^+pe@$+p?m@uCwA^H}M4q42*8-FVqGD)s(A0-BUP<$pF*6?Na(0fTOvi##jazeRa-&t&>*b*piEBofN66=2bmuVWiT{z^wO-agFM^t|Y(1#<en*ay7-$70oX-#;|Zim)3N<S;OE-5Dz!vD2&ByP@<jtyo<4z8-|xr+SFNZQpxb;s6-U&d_&zP<ND2DPNR^!BsLRZoHy|Gi9s$6U;=cAv<B`VfN4U620y_C2NwWd@1r@9Ad7f468ISs+OLHGRB&)G!Gi!$jHh2P;s0Ykha;Fesu~*@%j!6qt67{jZ77)$FNu34jI}Tr>T(-I5gklK#MNjZJQbpJe1|S@a|6TN)><@Ob`d>+KMo?nK^%pmk(rx$Kq0RYd!?txTiIwJA>C?PRZAi)kf0@rk#vS1WsKlP{7h5P7IX)b@=Hg1an8@Em_~Mt7;`Fb4FDkV<ke5os(q5|t>i2YM_SpOAFT6Ho-V31ZFuge<8*xdb@KL=loh^;nIcUp7o;0wN?%%op1UUJmC(8Mu28BMwW#{AbwiD@0jkj*Uri+51$Dl%Di{@v3#v4?mPA030nkk~VDI;?$;WJZS7nsm+1Jvj8`M`q;vnuoAV3HSFerZW*#h*3MR$frJ;T1|r2lrW^kJ2fK3<XOc38sy<8M;Q*~c{UE77%P=J*scIktwzq@aQZsM)g)DPPadeGiPvBJ=#Uo=sg>tv!;?TE>Qd(XpCgBwdCJ%ri;+oPP9wgOSiQb936k{JO$TKe(UErZGmM%mwE0e%AFcoGe&I){r{JL>mmO8G3Vl8w}5yNo))Ji(lI)1J{8;OC*viU-}PMU$uLZp?kNLr0u!Y3X-UlBx4djZkI8`&vdH?1L;oOq}wNwJH?0KuIsT_?|yoavSa{&=}FHgnF%eLiC2dJAH5$9#k4S(<t7wYdUH;WLV6HAikmzQeXsAm5}?cj0|zx42NfAeX2E6x7s1j1;~<e-35J>y(D*1GOfvpQ;v~reAwmYj#Ni>*tiiaQiiw%=R}L?ox{85Yn6`9fu}H4M?d<ZnG`J1cha$O?{<thkvr5Hpbqrbt|EY_Y{er1N9GbvzVL?%pP3VrGjq=U+^FbORtaXE-|G{T1oN!9%?vnWPeU0(ClpbXSR`_Cd_{cjOvC+PV8sDF+@a<2DtdS^rcK(b})@Nt@THo7QB@gmJA{7!JqI8ft>JWkdER7LT>x)+6zQ8Mek@_rzMk?piuWr5vC?85IfkY;y|F+KO^EoLckqD=>^{3l^kq4Raq0Z+};t(xlft_zY`aa{6vVQ#M@9>anA0qKdAWz1(^y^!RTp%ATbale%{@{Dhy_Bv(A`?<0Pa^GnkWU|l(LT^hA@Ze^(&xMR0IBbvd+{HIcFu@&h*%48r%%S`0I3i4y^U3Ve1Ok+gtEryVvisfRHMTOAq{~p;?NNZA=TZN?_M%sAPy2~&KtN4=+Sg3=BHls=^@B;XS!R;Kv<?X^_@1j%15Wi%<E<@M_8ZqYCqc+<Hk7BwWhy{*XzmY(W0>Yrw+F0=;~$LA!7NL+t)JLP?(;+sAm<za9HOKZW!)?ai;~{MDs%w=_q6@99#+!=32h%GH<J0i%Vn5ri$*us;ZnQOd9DiTaM<SB>}qbfdo>&*y&V^-|rPoD*Tl{-kV>PsAv@zuS5k;Hj&=Z@m&nYMZFkVouVdfS=|@S7Zr-)ML7pNm@`!ObDu16EtU#r3A)yx2dDuAYIZR9yGUHXAmwJ`oTA#}HUZVO+=?5cnqoMbu-ov7nBZJ%xEm8*k!eny0Sa_OKzJr1OwJaBr2R>5J%O;{+-j5DWUY@T<D<FK<R_Ch;f~x;)bE>=o4$=*=W!5}Q7E@kfg8)aVl(-89{R%-7e*QG)nwY`9W8!e`m4tMkF^W)>u<LfDzG<y^`q5UhUeR?5&DEwPWyAh*578F@%_=r&lX9g$5$`U!kA%c$ha2=(NY9lm!cj7p$S;1{y?ZY2n7`?jYFXonsA!G!ja#?%I_67!K=YEsT53j((#K99ZP?&#0lU0pHX_Zj1@Y+r|$IHV!Oo3@j}6>YgmqVkFqVXmWShW5EtN#MWfMZG#E@pMWczaw)KklzQW_XbPB*~A*1uBZvLY_;)gTC19}vJH(#u830We9k<xTGV7Myl6jW$P;ZmX|6o_)u>h3zWZjAqTdW(*2!REyUZP3Z;US<WI@z!u3Zb6}l8n3|`9+Ly4N+4`4bf1qKaV|$e1+O1w$UlD$&HoU7KA)));ZzK(yTMhcEBF7NWA3lIpYA+%(JJfQ#m0@K^K|>VkRZGlu^(o-s**bAV72+~Wrf8XJ+G>r&f&bdiAa5&H2!LSvEjnnx^+**{G74$Mp4aGF)z8gx#}>f>M&jzt>VT+Gvo2AYF>rjMaCFrVeH;%bi5X25?9r?>DIo>P+?dBs>LMP7?eL9&vpf>9EKZT*1Tf0b^A`9a<-|Vve?E?D+a<~K-MD3)tnC7^VS%vj}|X8Y;RT=)1z^0JTWjH%o>c@VXPLqn2$yRNNR2dS#argDxQ~8iLS(=)uDbH)7`lI8;mWHM&lenP$DcaEU>_^fPy@5@9%Ox29?ygPv>6Y-`#ESFaXWu&B`HQj|QB)mrVSMLca;F@T2>SN6tB?SXt<2d9`WQhqAuArQTyzm%;SA@zYI*T&0!nrit4pmL_SMJ|F3Fr%!_)h2|8RPgt`$9ld&CyWW`{hhH`$`zwm&yZJffwWT$GcN+Gw<+BOdM5Sp_@?;Oi*J)VCEQFdT<Y+C#`7lwtBAzsQf_{kV;8?*p=YPBKxt`ThdXl8k^hBf4JPMZSXcZAo6<pneg0&IOqo4xBbj?4_9~miwxqy(-xpW2&LQ?9g)-)71Z7>+i)Xyz1dj370PSxp59CplE8P-h}skZ`51&O-XQS{}kyTQ;wG*m|Sa%O8z1&B^>Hg_|kEU<v4G=PAn5}<$x3s`X50YY6!1a%`CqQkkDHAKLPbS`J)K3~#`^swz(>#P;76^?THeC-lwt#^9+<Xq5A?}7-BNJq~gf!N;VgF>xH6}HDHLw|p(UjWCm=62yvzb(XAvGXH^OgX-cO`}rS1PLtUlGZmRaE(#Ir#)O*&xwh7;m~{mR+_76Af2`UE>0f7S}Ti*U88-|chL0V0mCJKxqRYtmtyHc>kABP{nbTAhMPFmahkcuIUZ^@A)06xCR)_7nHlre5iZRDCNw%$6gHdYA<~$jOo%Et6Hz86`lEwm^LT7zjYY?emAB{sMFKcrC>`}^r}(hmTy*=eO;9gBhtnqNOizM3pw4Xd-&50T&7S+K)5QZg;7y;_wFc_w^f(V!>(!%!*0BSYU5Sf5CijGPRUlXC*UR!Q`?uaOAE8HIymW>|A_dX8R8^!3W2f(E6#G_cPmjkl9ejA^&&x3*V>$T%nbS&QKR_VdD@o`i3#@_NLUEK4gl3E8Dya!t3<mSz7p;hAKd1Dc#`smfbbrxBj$Q3f>29l}P(n#(gb>O~Uv{K!`D5j(vm6tvEz~{sJ9cT-c_eC;aaoAJW6Kt*p-|=8A01kch=3Cl6K>HMF@JQQ&nJyD!phX^z~q4saNq+I12`@T;-;SHi6z!Z@JJx3V{-#2Dgud#1Vt@~NMcF@6JWM5TqbwJ(=ytr`bouXV?q(HW303|x~TyGAV{M?0303@NyOo3FceASIM38QVBF5}%DSs%`jAUgR%|?Q$kHlap=G~1oB_F<Y(N<#^4r^y?(WZR^ttgZl#F!sg2KxmRFS&5WTckI4i?IMyD1~}Mk*t9UHpIBGaWccxMrp$?d^?VqLg0hyU3uV#rok$3lw<k0}JJyltBoRp84?VGpkLG-g)0P#SWs-)c{(VQpm}S%dR26vyX&yia-$owVQ$yF{5G9)@y_Z5S5ISz!0C;8G@OgN4L|0Rdd$aar<qMaVa|6t9-fjHXEe?jZXLO%}7tWU9k~G(2(|bBBoj#^rW!vONF;3I5!Hno|Xqa8w1XWl70{N6CB3TXz+i{Yp^o@zwc6O3)QQDKqk$r+}J&k(6(iqG-H;9K^Fh(a!tSbAoeNPyW4F?5AUnxfXQpTYbT^1C!$8k&_`#4l#L;?!qsm2w4s)kC_RG23bK&UvgHJ#TU7yU(}AWMUtk|zw|Pfx99@98HctmwQf)N=m4PQ+VUWg-6SS#G0h#;}N~SH9?|rUOE^?L8vDya|2h7fBk4?^)AG%7*@l<YG?s9K*mk>+(u01qcpNS4Ogz6tgoz-AO<wpW|e~(7#9b>8C8He&wD={@#=JoVs(fR0EYPIPFv>+8jwysC~spfW332r@}D~X&5F>(n}SAdjVJugvDPj3T6xzf`9+||&XG7uX{c#`jBfRJ7r9vrhzLL;NBK}x?Nq`Y$@{I?=;vhrXqvhnHI%P#N;RR<W5K+^!`!qQA>6t8@QYriZ`)WvNSxkA>O@GN%7*N!CvmB=p69n%#`Ye&a)4WGnWl`4BMxk(<XY_KH@;MHstz1K0jDISbC-d*L%!v#peo#)zYbh(6HQ{m{PuI-FZPp%qzsJq0Km{;4~TLs#xh3)){At{GAfUrOylkFm0`C-%h<|ZD?@sGJOlDg7yU%Q6PSF<Xx+Ue_Up80xEiqe?Xynl{COl=S(7W(v;Et(!spvpef0UK#ixN2q?Lu7>Ae|SR!zr$MYf{rZ$N$SG$i=hk>S(%7XCs2Ac>hvIAS!B9g3q`O!n9)7m6@X6GcuTjQw-+TP4I=g;L=#E5`BM;TY-|_C?+U%xU<o8G_XCNDb;_}>sVeGjZn{XgS_2JA(Jmmmxfie|7AT?=@#1o<<q2U>(2*Oqbg5|laxNDKU=eC1jRZpL!)8}A<BLu|WOn3)l8ih5RWBQ+K#>uU3K<L4PkIk)`%Z+BK!Bdmy+Sv{$y;<qk_*e+XKS5{<NAXXA&I>{$Bxdz1YI>)fl7sMf9LChvN0V>8~vO*o$R^y;ACnLCVlT26tITYR?uS)ZC;lk;b;D47FD<})CmI=mB8<mJvi0BMZ;!X9@4|cXk31nzzc>!0+)uUzqG!eHJIbBl>04nSJss*ikCLgwJB2ZV`~d7=*i<fr8SZ!(UOS@sZ0dh&ILU-ahnFh;==={Xq%O1Q}AA6G##E96=dO&u%UuG+&TWi*mt#dIUefUe>mp{k2GL3ATL@7e2(LVj6!EmGiL<{jY%J9ouNl}%rn|(q4BcT$t1)1Ezadii?&aROnqi?^%!z0(}u3d3FXZ`w0$nzsve`n=^^zbgVl{Wo1f8gZSE+lMC1mRK_v{OBtS~d3HsxTYUUXvT|~jPGOYxja8jdn!Y3Gmi|Qk7VgCls8-`uy(xEtPNJF8w>Bf2=1QKn}o5qgvod~Lh&t9!c@ihOY?^OYry1|({y>bwTS=Y}7P8m&bQCbCO&U98z2WR^khuRF-z}f(O=2|#+&5(Q}+60Cu2p;^wC&a~s8zApuy0r<Hd;pM72mp{e?=-Nb80o@*D_lD4#p7m)#y*fim(tqLExOe*G%>1BPV^!VOo6x!gQdAHsvZ+)AJApO6u`xicZol=2inj2z}C=~iBBXobMc@#b7S2dH!3;d5KtwQr@Zlm*3K|cVTMxUu!eDwdZ0;(*d5ld6~x@wh!;FKS_n_bgmnf>kv};?A`z6q{NZ}&Z-5veNxtazm*YFSZqz3L9^*&k1R7A^Y(fJ<5q_8(m_z0Hi+pp;($a!@(eHLTXHt-T<#}#;KqyjFLF9BkX#pJ)gGfezyy5SJ2;b-ip`ALC!e22!HEX;OT_SzNWBC@5B^rV&B()B>bW<`_QF-Km${W{&g=zLgcd@{-n~(AvePpE$ll}7Y6~Y0X4CQz7?0l}QLH>lHnm0j-0x#sMNYd__+zrT!U(skLdZT!ToG;OPi5RYe%@^^C1sz)HL~ix&iG?x+|H%X7gD1(9ehkN{%7iDJv7+0AYxq2_=1Ud;fG#a~*_*l7ApE>$egiX{K7l`CW1-K3N+)CK4V0*FSZ@5bO_D{|BA?I!X^wE!ibDN+QKcY&m&TbE3Y=$1tC24KK%RVEAq-c=RIkVl>_<nXp4Kw@LI5e_ZJ49*xiX1Y)Z#iSRPb07Y*cO7&Xs+xpNd!5BNAY^M$ZHyM1go<*pAiOvkrq4&kWib8d4FYISm%epy;;yM^l8cE3Iqu0zBt8FtNn$;0ceK^-jd*2aH6ZZtREzbUf3UQIx_BAj}ayWk<W{3<nlZ8|BE%f<NbRxP1!Fij5dDGC;3vmx2%f2FX6axdJ{<!fK4hY!e7xlYALV+*n;SO#lbYra#bF^&H6{Fd$_+K^4u3x2`5z4u87l5Cb4WhLm5>*;vjLukwf-ZSd%4ZR&zxR_C3d#FXA|A$)cq2q{Kf$7xpy`)nnmZ!<;d13;cDs70TWac?;KSl<IZX@u=NUm3@DURASLKS*}U$9=HaP8Q@*CDu(`UqjHi$Zt<Gp)hzQe4U=6MoYCz$;`YfJE<`TCaTB?zJqx6gwIYY?P$PjbTFv+nIK7h#dJ046tqq-t(0^o2z}E`QH67qhTcdz5&}2VNZ)J?^f{)mYA|(tp+_qM)NmjLFg+DVMEI;c)ad6ArsDncWjA(>DqWLI-bFx+W)*>d9NXLO1;ElZDAX>B&X8Ll8ppij<or{n{&u6wTSC5U=+=;w;eE^|b3MzJTHzdpK^dI^9lahkvtXRTyz|gS^RE)i37qRDNO7i?o=RBFBi{ZT_(k2hT8)q&CxL_`%}rFvm|vHSvzBAUq8{@9V-{D~V6`&RRE7{C4yC>*Iu_tI#qTkn@-~(Rw~%nC_MR?tO|t?k;N#PBgqWKPABTeQ@%8X~fS#60I{T*A#c=eEP0>gl`8{S|ac*7eMom4#!el$Y4-~)6r58<nueCtR(dksYnY4hry&R{)+9onW4U3Lxh=U2XuU&X{P0Z8S+Y|}8<woIhE*k)Fc&1oL)V-vN>n+7Uw3>w){FG8+X2gEfZOV(zyhH8m0_SenehIloIz-tpX#ux{34?={q={|v?K^SMEWmjYkYmSDf07K6sf?5llyJL7!Q(7dKyIQ>2fV6(e*y7KDFgwj&ZjDbUb|mrGA<BD!|Y|>sB=;b&@u4r30m_y_q8yc%G1{Pdh$n^64DfAJBEp_8t1SH$Jea0nrp=p2%GOn7oY0d{Llp%bBc0{tu+{Gs}F?~5wpv@ez15{7DJ!01z<HMWkYXUf77lCN)<z?u&q%JP(&X#6gRz$A_rxi3BgHxJ&Zf^i)AE!80a-da8w$#v-S7b&0|1cPqpT^bf`18*#Rs$`_rBo`ZQP%6>)hzT)x~tANKzinh#ZKw|u%MRNBfhgA{0DjFf5_DWa9_hXv=!w(fLUi#ia5QBmH~rXEFlkb8HNOZl$crD+5IC_T*!)m{Y}%inp&wz%hBn=RHmGcrg0=Gj%B+(NwTR#F6cnZDjm^Q5pUHbJ74<H02`8Dfj{KN#O3ZLCv>a7k=l9Q@c=q2NyR?Tr+RSip<lm^a0)>Se?N3F@Q=vco>Jv|2<QRsKAHLy!^)MNSC4E0HI!<*RtTAdgI<ZFRtLBF8lj7^MZrDd&}rJ$B{;sK^7wc&KYCZIofA<?(Nz;5v{DBq`^H=Tr#3v8ljfhqVX1;8|gVC%qqyk?BVkIB4X4OIzV?8}?jdVb9{~+LzZ*{Fz~~3$He9g&I8DzB7K$<1TEVv((q}H--Zgk?iPH)^W0`C49)yh|>E0I%%g(i*b~1d9_m*W^=<m^3gChE3LoKkm?PQI1N65AC`s5O4)6&XSZTB?S)E7WihueTt*sKlqIY&>xQa756}p=O1!!!jY+-sf~@>$IHBL4(N)B_#yQZusY(w#3&RUFsaiHAsADzkJ?j`V=r1Ua<0-+j`rvw*2*!Zn*qMRP|E#t}fMXI`x_XyQe$_T}w{)P{BLFEcnI9;HvBN_}VzYE_s5?_p*@nC`ANmaZ#EPg0J3Eq<GKGazj-(|^*ce=R=A(_*Mk2&XPPn)z*-kw&SR*vK{MFYlUQm?x-M4o(7gp?`Fv)3QqmKQ^t>e?!o{mR23BQ)*d){zpI8yA1`RM{@R<q~)r=niFd-XQuQ=;|oVx^AIkOF-o^f`ag2mpO9#$@L-wsnEQZq<}uI1`9w;`lzgiFFj&>@Rd`FL%5|d7ikJsk#Ji0Nv&~>NYq3A@3p=T>SEai*~T0KP$nrbA<RziiUFp^bglJ90pAqKCWLFvkyjO&jaYk<uXku?*=BnCiBx@7i+M2GTE$qVF0gQ1|i{?^}7Om1l4wsApAFO{PVaqRb&R~IvP+-m|M^+IRU*f^n*LkLrjV7p=~3|Btm)n^AGNRB!JL*`2dqD&+VrcTmPiVI)}?*6RE?W-Vly0qvU>v+Yl!R+`>Q>C&C(K^{;c7b*Yz*>EJoXl)i;HH2ldpAN!H!{mx{0Wl+o@D-QhS{GDkGQ)z)GR4A8lLu{%<VU`x9WA~B!soMeY@?;^3;Dfj;pj*ITnKi;>;3)QmxvG@My`ffhI$x3~&pqXxf*Yzb!GDok(+Nwq{5A=OJW0;of=^66F8K8Zb31(2z)3-A_)?9d$w);pFbq90q@Iqf*n4F?9vlBnZ&u;blt!Md*BA&UzX<cz%Yb2C+_Lfk_A$b%jHhme*BpGT+1M1g%Z@~TX2O=`|0a3Wu{(BW3D}m>w0NlN?Of=r&Ph?(ZOB!0XW-Yepe<@FFe$LxF~YS5qU&;zPY_;Xi|`a$_Kgn+z@$fLmtatvwHbuax@A^TJ3JSQCv`h%#mujgCxzhk^Q@R)HFMl0#fP;3=SKI^l?*(tJ8DCWhLY#RGuEsu?~tUMwZC>G*yc(BOcWAm);yIsK@&+%BEYZQM4>!uqjFUH>N_rx0iBR-$m-{mi1r?S9!e+I6DCW7ov1^v)!7Y`!B)?|<&gB03sU*S4wzP!qWe`i>gTT<Ip+VB;oMmm=d0}0ILh@}s~7;gQHG^2h!IS?ubh7Z$mfWL+aI37{=LsoTusKb_03=1H$FWkM)c>0opB15^H<}nPHFxv74T2=?o&cFS>S^g(q*xc_>inWID?}n^H%7ET{5#tcwJ2?Z2n}UZsp2VEI0tD<eI&MheI|zKl&6(3Tn#&wR4CY`7ik#s&xrV4{w#rteF(8BEo+et5zY`Fx$)*>s{gykTgx+>;*Y{-$9bElB=qVkD~V|D-NdG$N9mR7k*wwXpX&>C!J7?#?@S5-^z{t;>U=k0pZl)-Ko?DP<BB6%%u|&ED~fO4z9)hZ?R~9{SiiDhnkEaORa3>NYRbz{0Gm73Z<k>ybGhEX-4hB(FB+NoH54Xd!&>YUVzE(z#&7@tX8sW-En5$pk@A%++bxP54gF<w<k<d28hfs^O%rE`89`QCrvd9Lsp4f-4H3GYA6KBhdI2DSBsz{%HxiV1hvq;9tY)Ew4seRnYio(U6>9zto^cbkTc<zc(m=sKa-g;9gsIAO<~FrY0#_8g;cZ<-uFt+D0R>aH&ECHP5?QMU=)y}-}@jF2;dC>j)~?aaXA12d1;0n25`&gA>(<u<M%Gs^3D;#Gg*?u00DkM$_B;I;aEY5d-!6_oDc>4P-<nRZULp-%$=I(ySTOlr0{+zer#I9f#Q%rhNM(RZZk3tnK=d>GU8UCq}auqP0<uq^%BwCp@DFv+dlLWdVVp94)S)UDnBl$nWVQO*^E(?MDpA#{q!b`(xKolWs}+7#Szk#FFI<(g(e&ZQnLrm3S0#B|I4PM&8Dy({seE|;?zTED_WuxxDu9D+k^$v&!A};c;eutpzO}f^S-mh5QvUNV;Iy#sqJr8YZ4`^mN5&G0Pa`R@GP^4`M!?sol<g0-U>I$0z;}7U-|>BhUzPFCN|uW`r+lE!e<p5*VY61yzB5P1L71=!tsOh;@4#e0cjec25&A@wEZN*ZKq+ygVAg=D9EX7RLotE^be~tyqyFi0@#<-s-zhE-BxpGcnPOvq|lTNZs!13#pY`dGEGJ@b(^{LE4*U8PN{`ZscJO0lm(X0-^sfvuCaz=h+nPcE0Mp2tc^5=Y^fjtFv|TKp`A&of=FhBm(}8Zp7Jk_c(sv}Fy_KxHz1R2iZwgBZBRTjPDLOs#;?^lDR3zV%L8HJU0J3Hd88}c#W-?f+pvTf$-VT5pNabB+lnm`OAvUExH9~WSq@>S8;+4oCm8dFN|43wh1d)`7LT+|f%L~a3i4&O(moPo{}@5}y9Vo~p~&}1W|*hN_YnziBQZG)o^f$IwZp$887aA+E&WU@3!In_jX`RHKGjOCNGwpik4Ba_H3MIiR4=HE-I{aWMHl()NP_d>!jTA91E01h=yfT%pA<%XUq7$(z2+r$|I9r)Tw~k-s&?F|9-4R^_sqF~bho11o&O=Muh{<T%I5r;!3Vku5<rX}+?;4R7(Ohm1k3tUQ!RXBK&Upyvtbi}%Exk!(T@3A${|4Bw!s~69lSG{{7a^Gz0@{^>Ue<?lgF6&QWz0c_1=xgJ3&|D3WyqB%&D5(-3C-tNNYAMX??`#^#GsdP%xO|IHj@WKp68egA1<Vvsp4JXs@90j`xA6DAIeU=U=_BOW1MnWo(5n&WN`*?uG!njPo*p2m1A0?0KW5)uxiVUX(PolLn&P5^K=<#2WMlsX|^lYfndcaiofD)r9U30J!^x@cQWpb%7e;Zfz?Y#pTKeXGMNmuv*GoitZ$03jr?34+eoxKPdG++l{MepSOs<sWfM2CKPCu#0LLQQkG>(c?H$3IADir9`lt!v5gu-H@Zgz;zKV)5X^_&(N%Wvl!AEn<;sEZM++`hjT(%!__Y%7C7eAOBKHHh%%oNZ`5#DYWwvGm?C7Ru7g*ARAbaD$X6`TfvhHuak+Q`Ztt7g4);DF?sG_;wMZ;<^8qp6$^0E(;H@<(NH&g3B>k<FFInqi%IHVo<X**(}0-I_WraoA@bc#{_U}d!0{pu;G7U^SB`KRKNrUom1UEga+y?`CHFPxBEv4~eQ?bv0s%J|^f<$_*o2}&0`Dolcy?4?t25Nt_|exr$$AkKIEIc%o_M&8+mXw3s$EI+EtJGCh2h<ubQvfq3vv+yfjh5FlM-CE|PX%UHl58<VlMB(;?SIN+4&1m?7zhqME!Dyq4)#hUq-%0e@s?EAx%O@ciLp2FthjO4_*-jKER~b%5v~taP&X9!iu*j6)4|&!+Sk14l$TQw^Kh6MiXQCB|ZLq}%3lO2k!jJPllt@O&ep%DkP+(^<`_u{Tr`W6cf9iyQk_i)vzHmv<t2a~{b@OL9Du(m@emf^AD7*U93116LtCPjgoB&KxzEGAA#kAfZwAhezg1%{Lu0fithxw+4m-1&E4qB*j+bNdq`L|Tn&!@3xn1Swa+mv5WH3V!~mCJ)>OWG+E(pi66ne9P9P_(`sUlw-w(*|@)6cm4wx4>U}@pcXi%tH-$pb|-eQ=k)+wheSH*D@$CC%=tGk#e9Bo2Tzt4l~w^C@tJK!~H3G_3dZ@O2S#(zA*wzMYkgn^|mC@<Y2%{_uyzmh7D|A(n^-Kpt*Yayj-xfKn;4$kZ$lvk!t~z-x$mRrcm07f>59Y!5<j&dPfPMx(n@Z6D+fmbJDan{I5cr10eN<c9O>DJNR6S?ef}&Ocwn~Swf+BMi~N~q$75~CaV=Q!BzoITIs=`$?p>>DnMz-&@W&EOHk>1U}tCX4VF7*2n10jBB+(ni*9{YpgtieLuR4HR!W#L9v(!U1q~w%Hz1V&Zp0>9JfN*{61{I4`oqVWd6^|k#uN%m?-v*e;r9@3hw5x^Bl|*>MWUp0OTA;37`ZGW@C*WEOd@6L%Aku?$VdNv{gGzfLJ*LFl`q8PZFTFeA1=djk!+(M#OBdW?)>eWE|AnvBeEC#t-&6?Z)$E2bw@lb$RI8LI6NU%t$d=GB@4|rD=RGPFU)sU*O7b(q66)^L%URk%IXEUuWTMTK`On9axY*x{74xG49xS@<wDzITEk#|9Yd)2_U*I><O@$ue5epg51)vQ1KAuc1gN8a-;(}yLvST&Xf<`+X6o$W3x+bh6x%3j%DXO&Yzz%x`4~6?DZ8rFN$&tyKww&(zozwXc#6|15#p!tK_&zAQtQD1iy!;>DkMrk)Md1mZ(4z*QIe!i(wEJD`cr!>_%_pzSI)OIRBr$Xx4e{rclc}gdn?oM{kPV^6+rV*Sv<JE>DNT89KPnN(Snodp#~m&s`}(JFb--+1F+z4mA(k4QC{<I-_hOV$W0@DL<<Z)y#zkXq2tR+C9o^2L)jHalJpQCYB~$LL$U&}*n5G1X<1QkEzy+%fp_dCIPqzP+M-AFH$}IJ_rnd1PPZh)ZolX?K&8)Vu4F1*WqvZ5vidM~cREa=F*!!X$%cV;D4(+$l!OL`VD{`QHD-!~pykbIZiDiD>R#1=BG`;I=j>9-sus!KAfTxyy$x0MCKdBOVj{m|;P5v3tleN-yA-DePVQ_|3mcz2OrcCSTp_i2)1<(Bh<a@GX4dI*e*$=^FT#7f7=y<&Rna4|p7*)<)}FsMwntl}qk}B`^mR?ig9ZGA{dY>30b)cMHa}2F2vX)uXNY5h$f4D;wb-DkA9=ppm4(H{0h^{fYgG#ZnlekTM0v6#ufuqxb7}lXPzML1`@j#@Ywc)%;<KTdbC4qw$c+TC(Q`diP}Ni5L+gnC0Nv}DPUBxOU$Hx#wXLAS^N`p}3C$U}q7*~K-CAU&w7bE)#c%kevK(4)Kxn6Sr`;ceb@*IFKz1cW7fjmRV*%NFNj&`P97Ee@LV()|Abf}4-hAvDaRzrZ+$N8pq0RJ<3^NTbQ`o>nZ6|W4dhFfK$-g9;z*Qjxq;i)XiSq^43&1jRPNE08?BwH{*oxmHFt!!}U0<?6hJk5btWPUnuoT=F>v9#>%f)WJ3}tCyg94-<Ig?RKl>|a%^3rsGF20vko3UHK^anJt$48$DNkV~^qjgQj<O7PCI{Mr!ZK%#yC7wyh;n)eZzm2yfPJ&pD%_g<2f%qK9Z71M}B1(x?d(XxIGJrYRDuBeZs>#tb7yix(+|Vm7acXF->#TrJ-rKfJ@SUU8G8H@YA~O7{BQs77C*n9}OP$C=a9dMTc!}yMg?S_lGr2D%2>Is_vLc%=MaMl$&L47k^K($mzyycMaMzxo<eS#S<zzX7TGlbdhI|`jJ|F_0F1V~;15&8@m5{PTSb4$L5F&qpy?<o0i{X%|09ax+`qW#$@XjKO>$PhylWqaC<N)l8QCeB);kEIGjOs40kVb4R*lE?N%gcII8;xYFuAJg6tFb#o&kYis@)lGsWCwc)5hl=D=W8c}x7Em?usDRk|2h8i71Icq>jj<!BR7I60$_e2NCLHCJf3DQ=7X!?HGtNB`(|3!3e$(f9q)r-@3+#_+37%PD0u|*48q-)pbe4d8m8is(B}4BQk{-4LOkU0o8y}ZR(uaGc>};yS-cfSBOv<QC=Ii*HBK->g`1+oSA_H$;>U$r+h=eB0Y3%pXR?OCte%b2RzHoVjeN`2QX+rKF+lTDVLxcWs!l{y4<>i9z(di-dSWGBw-bHzf|K~^<+ULxziTL43JhTB`V;so6tdG*Icd|0H?rmRAF7*WR{G-hu9JMY;GA?`F~;W}l_~4U0Ba+d9|MO7gNBBHwWF#VSQAymhAY}!tbhvE^$w;WD5W)zLgh|+YEq5lt5KNbode*ax;h51O^4Vsm-M|q;4^UHU|{K-gBXQ=ol=zF;tOsyiXDQSpzM6aQjIwQ>DzWnHH>VN;-jpDQM4F9MIsTE-HiN=4ciRFq?TxO0`7NI=O4ayM0B@XjSO7`*DuGQ)VylMZH!*<VW&WkKs>~vHUK5!@Kpi<z6&GUp>MTs=nx>XS^rqV7g?PKM>OUHl@j^dDn{~G4`}IIR{|Erb*M88L~bnO6jdnJ^Z@x6%hL&T;aQh?p@2M0u_@K*R2i9{5sp-SJ7xs~gzMtXG&1C>n2O&nSuH(uAF4hUt4z?f0xxB9P<9R0xi#)8EaS;rHeiu<+g}~n<5feQOZq)7{m@C9M+Zdaf{W47RiF2c3J!-5iqrh>Ny!`a(+|VGY-trdz@4vn=a5AKjsKVhH`vYplfUlhXb&U;d#$AS>66NS!&?Ya-;-bSQIK)+Z&hZI6@d!%A{?5956H`SM$v>#2Rcj6fCAWsIR-x+%TS$YMxRK>Db)i?;{B8>>MEmj9@_2B2sA7w6Ie+uLExiG3sGoKsWd0N6Us-UXi`f@6G~!LQWhJJ@K;{tu2Wr`=i<fVZUZB3=G7N5ETTcnQ}DQ>_?$hKQ*UjVrk4bKd9a4TSw@O8+?bvJ1uXG6j5pH@alH}g&X}vQ!51^y!1cLx1OzO4NMPg<wgLFRK&NnHiE34n`16Gv=wML%^mwteKdVP6yL<r_Z0)W+!t1@*u_X1fq?HEws>!sJTgkVsX$mg`-Nt{>VvKQmcv{JgU*g%LKNzf~W3pNhm!NSg<b6>R7Sd3O$}p2umoMZ1%W20tgXhxH=cHV`H-&Bu&epsdsfYP;#iKRN)g7+JG0km%%K`r>oeLajCRyYw$Lw#y9s0~YRc%`PV@{~J_^A=aTT&w(PCs2ICf&T~Kx^{vNpRhfeAO;ci|LZ6VgXN_LM(A3=fQfNjOdN!1qWE^dMqX8Ue5EsWb<UwyNgrA^3igv8u;LU>j${tVI?2EGTh5o+-ONDmZ;LvVN|a%*lDTO$55rJrSmGLZzfRUkvhz7t3w1XgvRW(aarEO!J$wjBBQqQtmO5kBK?WAuFShc^)(hGWWX?s$`a^fF?R@Y>Fm?s?J%m%NjN8`D<&k8i-dfP!5@Y4@Y1D-7Xm?xCft(+T*2F=yVIKoRkZ<POtAELreulNWB}vq9LlCYMNmbiBrz^SJc<fOts&ePq2Q#8o{MYg$e3y9zZpALqyLc^0oR&BG0jL3Le3=iZVz-JwZ=rJ)kyj;yXsy}aS56p4RXq7Ep6PMPAl{d>z-EDCR`BvI)f+=%=nZcCTzq7IFM9bGWi4XP^~v4An-RbKgJ>cFtAona2#}#=jUK9vm)pNkxJLzVb@C*vX9O(O|X8GhTq0@Z_*v1rX?_PvF;cFz=O-)@rLyI=b~H<tHqcQrMXnc0vjR=z@{@=c`)LLy3C}v#yf7@bX=c&*h;tjc$(H%ucdx?SV}e>T(B#8mVY8qTL<G4pyQ}CYdJN6_1Mg}O<+2_u?dKm9o;o#EFDngA$8`pPH87{nl{|Zw{ZRdUT<a(rg+*wd=tI`NqL3J%H&60=JLCe3c79XgyA|ARwM#1>M$ws`+e$vTY!Rjm@(-q=uQ;^;VynGOvKnV?q?s^7eX%5kuoN4k+TH4A)(yYjXRgHnofr=9}~X=10oBfG+ilcPa(wgUNYBII)K%~Jl$C}s6-1N5_5#^lhEgQ9mz5Lb6KvhNmI!PgfN{1u7L#O4<aX#*07iK@4XR3$i4X0A@6c`Q`*@}XVyv`u(4bxg&NW)GcmJx9E2`4&`N$^vwq#mqCnCT+$DHyBgjul^&RWmGYCJ2cnv5Q3QJj*A*%8ML;Mu5Uj6p}zoroaKcOw8MVH+uiJ0KGOK3~eM9LT@a~wFH)>j?uTtxN(#Z8tHz$?^N^|MN@`sKy1L9|&BfVa#U^w%uc4C_)~WQ2Jc(~M0L6kM2hA_xRncg3qLwl@B1fSbe6<FsLM4g`*wII7rC7hLy(o|akT4`(_sN=@Z}3~e$msD$_mY6eNge!GfQ^rdzAVRXI|6^jkBQZ*lLh9kRcP_IdS7QYMB7mPW{>InhfET1NhYvlVN{7sPzDIV8_-Kx`;5tbf1$&A^N&%^^*Kjqd&lE)HBcR?v@5>RK^<8{phc!2i-W4tt6az$a)()pHtFLIIWOJ%80#o?)GEZYcZwl2)GH&-V91wm{voK{hhSuzoYcd-S#64J^CFQOurT5ySCRQeo|K!7Of%YIa#jUV3eu=no?pr@4=mUc>8ga%GPX=aaQ2M$=!o=JWmynhMX3ns=cZUr60fl7PS(y^?Da8Tj_YP7b@aTU=IuCS)@$B2dn54CiOIg2q-VKi0<=dINY9&s+J7BA~m0hl0G$iy#(i7mOZT&V=tNqh4eI|3<l4Qn@jF+)^CJ_O1?9D+^_nY{I{UmCV-fqd=zhy0{YqiM#2v3?3vI57@R**X*2?ct~rx~`pS)!S7{WdZlQCAS~vM(Z~pum+4{DPVl%=%>IP1A_x>m{@~VLmwGlX{$4$@PaQB?~J_v$4F%eKEBqkb}-u`VDHU!T{{5zzzvPD$Twu|=KaloIe<SS;aX)$sjdcTtxTz2b_I%g4>z{5-e+xp;c`P4szqI}E}lykV?$s1x+d6RQHyJ+42&Q1A<?&^>$FDq0t#VJEih}oTD3tOn*>uyd<!@#(6)TTBvpuY*iPM~bT|u=l{Kji%xW)(L`r#MXA2w47z{}d@v3|t2aM2Ge-|cW0qNsYjxgd&l^_SUu?4u&<?7;xWJTGgAwP^)Qa@#979|{^JG4;0mkp`&@@ejt8&>F4F}4tx-fn57CzO)YKK_uBygL+>^975)UY%0M1%-mD{ySWbF#<hvA6t-}2Ny&F^15jU-8Y0^Pl51>5j=tOqMOZ>hKncna3EPYbv~v#4TUZItvj=dmz?zuWc*RHTqIRGALoFhR$BpYiGS&~(%ra!#5*!D;ARb$^)4Qev@y<RrTpyLexFy29_oHae0YSqiVjlr<q~!Ddt=Z6%w>||?3`93QV0r*v^bi6fRNX&cFPX5y0G1jGsP4-Zf+6?cF#6Zp(B6p=zQ^G0DJ^;v&wg|(I+|+4#w4Kl+Bxz(XS0jy&C?m8K<X0M+#gTUjD=V-f)VQf=^szioHPM;qz>m_P$dD2{mzqpyd{wl>SJTCNth*kmXB#R1heeho-@kdcI|^G=qC*<;$im4U*tA+W3V~T>Sa%G0;rX*+hUQ@IKxSxdJD{I+K#M0!uo^Nn`xQmL3Cc^<x)VZjpCWUNS;<hDhbwL@cnwm3ogZf5XjRSVZ4xjB)Bh1{JR0gc$j;H>sEQ>VRP7sH?Uo)&a^-zuxi}WjhDl1PcI!r_(X$A42>bYvexI&5@ULF^F_xrt@W=<&-q-Q-Ad;28oGl=(>m`m9K5o1msjk(Mp9D-!H<2+T8r>8B69Y5tDFI@AkJaG)SkVJXa6@3C<v;@{qs%<j^{5i~DA1WbiyYyM7JfhDW(bU&c&*z!?H7x@jI849kjLaF&W)pcNegP43|7^zkXi87gF>?i9hGpWv+JUnEeDkMG`AogqK+TNT>#C-#6b7i*mEyf<FON7}|mT57k6j%nH?I^sl*%~0f!^A01`VE7Lgrqnz&l>b4yFK9&;t?1Ce)p`gBk-C2uZsssR_Rz6nJ{4>?BcDk06trLOU<`~U<D|AF_ZYb)T(EbvDF-kT`&JRbDLA?*HvQ%0w$KnlQ0wPr;UnXW6rrJzm_=??%GDI=f7@^63|9J9J~cAEk`TqQSi(oiO1wzx_4>4Nef|$0_zr`C=osuw#QyRdrzMs`^X1+}byM7B^Eu;ktI{9`qaa_+h<FJBobiOAqo(cE6dHZ^=z)sl%y@$1Xb0WfLoQ$&%C}?e5khdaClml?%|eA^{YAutB3IFZCyur~nh^(qAXDWbUY{|=S$$qAP&c}ukN8ikCa4%9^ffa+Dw0(Uq5rcI+4tILg!t+{pfoh5a*24m0b}Pb(*pqy7oViBp=KHVYq#jDi{-o>@xI;N7tIVQl=gfd-O;>RXSZa+kg;!g<U1ybVI8lELXJ7J1YKOmhssUtX)3{XbuMJ7Ct~1&LwUsZA$2^9tNFW6@TC2RA>qUX%F0y@SgUX|wHdHD?8971lbaU3tiu%MY61m9=ipJzXT~*=<1&_zgDaK29NiAyOt7+`d1eCM)+b0}muO`fMyi)ajh{bmG+RW;XHFs#4R6H@0%#cLu+Zo#Uc&d<i0(LuCv~KeU;?XZR`gv@j2=<Pnuj4Jg?LQ2cA2h9n7IbMgM9N&uY~o?D8Y969`xRjB6#bEX!^au@zu%&Nz8z&Y$AMlHB`H&AsUroIp*|^P<sobj+UEVm+KhH4(44YI0_iW8(u?(SXf7ZJw~8Bc3iK$@g`ypyv=QVlVR&d=aGhaINVA^=CwCGE`+Hxk?uW#@lCxD1bLEq;(pO}jPl`{uN!f5pF`q1*bO0lA6?iBxUE44yFqROjAY$V4Qf_dmD5^z(n1YS{y(`K#3PhYBA*_p;uOCpg%{kKAaQ^4j`>%$#plp#Spe%?vrB9%hUKZAwjvR$(N2;uW13c}D5NxJyZb7x*YMd%T{38Wz}NF^W{kvDX1T7|@GyB{{Axp0UMu<PIO2L=1%0E4iQD7Nfc8l(`@Cr&gqrsd+=M=KdICy0SH|vk=+q7iYnu9qN8S+z)Iok=B^Qy@(j!JbU$DYa%LKaf_f|x<n8OX-x)lTJ<8Kq-knv1=VYNJ}4GWKa23Tt7C%eo0hi~KVyM7H!fvA0mIm^5>H?Cs!+Q|<XW@G>pRM`jjMG~AHxo1RL42-T0?NaGx${=ivdWjsPv22B(_}u0<pz1ym6}8Y9mJ!|a_bUUVmL+Gm=i6i+ybCbGr3y)1bQyyIxlf87B}wsQsUPJKC`PVusw(hkoL|WZQ`x>+C;blpz(6UcXsX5gV?<7Nejbh!&x7cMVxYaFz1$Iy*sB>r$njjqWI0~~vFyFyg-n0|{+@OkTLdGQUM2bhIYvn|0-2Yz8=Wz^JG>V@tNZJVUPUt6q6|zI0uBH?Ru|Rt#j;Rt_GTIV_gE_t;+6Rs!DU6gjlo6#+&xWTM7SdqZ5Bzr0&|B9i1(+}W0MCdIxt_QlN3#Oet2Sst=Vx^d+NhmclRp<iUw9#o2#GfEe1EiAcq=W2}WEsHE{hruQpj#?nuijK^GBE#3ykDRbmAN&RYZL14v=pu{&bx@q$hV{CWu}iA4_NQW&H>h68BeKkJt`hNL>u;nChrBml|m08t4&DxlbRp7+0glV3ohqG1hLJt@Kb{ien4)@a6VEF(MPs?X3{B`U6Z(OcCh)&i-{<lgHw8f}_PrOd^}G6-*j#!1R)SQUfCruc@LJ|AfZW|cg|DN)(|ltY@fGCv|bGqo9dj1sg3Y7seMfh1Z>=DdHs;)Xz!7ipch8p_vTV6@pLO5mA|XqC4kxrTNvq0d%;kGcVkZ%x51GevHH^GTl})r#hSH~d4=EWfu#dMlxzo#!uvQsFB<7CoeSoM&IS1gs(`H@AP{sEJ6RMMO(#S2l$~NQzeyb`bu??%yn6He&%n3Y0{wqz@b-3_BlSRClB2OIfmL_II$do8Jylg2sVetT!H`a4R8pgNnT<>`;hy9ccsbyy=2m+qtshb%??5Y7O9E0UMRPD>8nGmi<``>!l=eMu`pC)26bZaSUH#S<;;hBESSw$2u*6Q7H`_p)NK!LI)n*N=dSU>2F)2g)s~jvS;)6oIkA3i8Tl;mG_s13D!ERishGjOv16Loy}ZVVUZ7C7|O8}GoiY}%k0CUU1H^9F>x)W30;?~d73~{k%F))r=plER9(#O@AcH{#kCawP<R|9qn({BIcSWo<;Rq@_N$ZH=mimA7x@i-o@1FrEW5}qe;{$|3iF8T#6x{*FbPb4%l|nV3LYuu*R+`!jpr8gXNx}z$DvJjNo{?V4#F{8ch42mYJpdJU&)1pw%uB0E3l*&J<U;`V|5<yt?smf3mK#3<mFFDmh~rWQR6?g#Qn_W`3unbScttzQH66ONeoP^97#_FE`zmx6^E9&0~uD>1yl`Nw4LyNeo|t`T97v86g%pLT$#SV!l?Fi!K*I*cy!T{iJxXSi#Zj<paYYWUc!~-6-XA7G%3lF!Nddoo5XrP_`}#D?s4!%?Ur&3JdJ~O?G7Eb`u><c)U53NLC|BCrD28{<Sy7S;R5$qPir7V>SdB}7s=@U8roj+BSkR?DGoPfn-@vQn!sJ0A%?9vjCF{g{6~vq$F7S384mZcu+c9;E9)hKyEoJf?B%}cX%6H`HCn2oQWEv&7=M_{VQEV=9Z7VkUv{(fK#HqOZSlhlx9x6IY10H{FF~`K4=;tbaL$8<=?XU#e+BPU?wE@aQ>^;wX~Sq)>V!nE`Y$0{mcSbxjs^A!wQFT|PouB<!xN=0T*2m#5(xC2syC|r^`3;l%;RDqiLTahR1>u}F_ohxY}<IESbTH!6uDCKY!dAgwmiO7pfLlpTTx}+8WK)^X4=%qGgNo#5L$UBbAAo57Q*A0ys_egae4rHeG}l`WhJ->f)35hN${Ys%*MB)UqsOrdYE>2879Q-Lpx$VqVx*Z*X;<DZ;*JDbQw89=X;GQ!U3V2Z(2aGM52!8Ty2!1<8Xk<Q!QdlZ<ZltSCc3}zL_c!;nm``A!zKKO^J1Vr8cn#oHEY`KFGmhsT)SApu~r(&M;O^ugsY-KSGjyym1`R5wGFheX6m|0BYIo-f*y;;s(cw?9b0pFt*%<X^AFA_71nOs0W3^VF&>9`#I0?`2U3yc7c2#btGKbXd070at9CE)CD1XRZ(^{#fhLH5PLwy*G^V?z77PdloMb3danWq4I*3V$~guHLSMyUSPp+F0@tIpBp4d#dNl`)`+$z5#7-*7%!Hi{I|s35$s2bA1`C#ZuF<ItC*<780}?olg5_{{jmZ6=oCb}MQwmH-TuTe6FLj0;iMFlYVq($i32mItx_6w`cwm8<2;yR}6fT9NEHK9Tcd5(zmHt$RDC(w1gIxR4i1{N8N7gE4fJPcpk(cX#1WddOa=PgpJAOH(4Z^w}Wh1pPJOEOwgN6z*`?C>r<*cn(n6e<htN`R<a`+g-q=(K3j)?>*Ao?-R0M?HEW5w2)^IctBKVg{kEUi2fk9r-uRZ^ILx19hj&nsiyHxpTT=#)sqR!6YCCU#AKI@g?cxON#MjPb-AG3QD}GU(1<{LSWXZJZGx#2*0;SD4<Q<3H_h7@4o--Qm}mlQ?Z<!<{kF@zKlK7diHe36T?eZYs1{q5*QK#fk|w@IEM%oYCmP(Yt6H)z^1puHf-XTvxayt?wm=7ugjYCptlD<m#)(J_Ce^pTw7m;>vpvsI}G^9Y!oa6%|3eIaUTngq!1rdstpa8ygK!mA}yvsf6t-$axd^1G&HO7c!|pq1VeCBCwYTG(d3$p_zq}1RXD>LxM}F;8xr~xxQ$%g40={Xd9jOvQm0`)^#oBkL=WndCk4IyOL1(&%^F!iv>$^%21#PQKN?{^(d+$eCGNNm4Fp*5yu7noCj~D=Y{cAZ$dLzogC5kM8lrFY6(-WR?ZJRHHp~9lGHc?s%h&jw}cvvP&o^XV*?&}nTX{x4;*|od|o0MNq>+3k3?vS0>9uM8xNa>3T4%K!cL%LD_fOm(G22dJn=`fgz33^@U7U?A^$i>@a}ws!u~Qg!H8z!qk?gyAq%UZtl=P;ID#J*Q!IL*BK{^!XIG$=<j>42WX}Iyp8;2U3ji9(_nIRd!_-x8n}{72%Vbpbv3!%MgU*nquhro=%mru+nY6N~0DhuCnZNMs%8f$qylGl`w*Z-;9q*uHQoT>bd*MaRjrYgo*T-6nHc#B)(?ny}nq5I1q@VQI$*?7a%g!Y=HP4<QL{9!I`vo{);tf#2>QURS_<TWaev>Y%iL@7@3Q+zDb*OHS_{H}O*(-$v;Gg-T0IIU2?bv(IRwst!@!k{CsYVVq7ASJZqV)td9!U0Gj#g2TO{Ck@HJzDV_(6qGIQ909olT?D!G5px0@0Eot&0=!>buD+D}0qL%H-Kg99L9~NEA33yX&;jTcbi*)&I4H6b14*LM}1SNR3k{7J5#3>E-}s!$ebSSdBre5oA*BB(I7EJ_{ch(^6MO(e|U|K@2QSZrvUj2VgiK$wovf`15X$L;(7nQ=OBF1_M&6zWdaR=OlW%C>$MvlV&ffwy7Oa!<lmT8OY%tV%xkJ?g%pN1XdIghOFI!CAM%r(yR7r^He-Qul-j5%MgHhLOiGgun?B3y?w;GiO>OZ$N_Vf;z5W`2(+*`=mf4^B5tDO+0Z|9q3b5Vj5N7j%mbS(vp}IYDG>YP;@3iZGpV=~{Q}$XXjFVQ_Lx8d26WpU<S!Y0pgjw!O3&I-cBRdtyL?XW`*_5TeH#FX8kyR4h)#XEKS*VHnAemNFr_QdnS4D-9J9q^aONj7Sq`vxD0b_bg6tU6h*rHFAxRn21rTWN)a@W@V!d|w$tTGpSAPObY8r?UVG7<@dCNs7xRoGT>gGfzCXN4zLD^*6USfJ(U_S+~G_*zYKZ&5`iQOI}#%)zdct-jA&^cZaya$_PH}^VA6eI~*H^RTW{qq<+Hx#dOAu@X|%D|iYG6%F@FuH&?%#9e=49MAX!CfD?ZBYjSd3&IgPTyz4v86x@Ys4VtUJC}~!P&-BTFLHdyF4wwq4%sIiag&?Bm}`;08Mxg6Zz8JF-=h77RPV}1y|0oI5wJCi6~BON=qEfjuNrC{5w5aKiwZoojY<JUmW1^?rR7q1C;=5h|Lco&R{?QTi8w1mJAlvVs)Yb59p&_#Gl_cf=FBQNndoAi)_t{UoZFheRx2~F&y-WXeEbIAi8w>vJ=&awJ68#hkbZlX+bA%U(=V!Wd~(}_8He9@xHF-YMMyFY}$n<f8U3gl&@u$FeC7|j?<ZCQ&E0xQVudCn6NpS_10x;8H+0R3XT*%5{0=<S5Fe)7lty;KaW-FHhUmlA#y32Wl1>lppk)R-;5}nygua)e$PWJI6YO62(GV8DIbC>QAW|(|DsD1jCZX0l4il_Lu0NEgCk8}O`+EdP=)+=4Zq)%3={!N2=X1ySVLZnID-TA&JSnFp^}&!Vq49j>lOxN4T`CBZqxs&0v%fwh*e${#4UN9C@K+}NSeB#artusgW|^xY#bgge!Vz~siN%ZfHs8k8KN-!u!R`nXM;ZkAPQk#KUQplrKDU<#&QlTYGQ%O2QsL?$^wkQun_6jSLsE(pkJqpCwVU6-NDAh@CPs*5u7**^nfQurptL4Z9pX^A%+|>Lx(&F$85F^f`Hb<@w*p-;7l;e?fyB1o+%K4GaNMF=#)hl{73wWXdq5abdkj6p`;L{4JLe1xf#R1AR2hp5D1P43zRo!^!^r0w(fyB!AcC^o8^n2b&{<G_U}%XPa{wokZNIikk2)UC%@Dcg=MkP37m5}A!=7vf3T;@Yg2c01PVr6$e#8>kZT(!YYG()p^CGD77=GmZTh!odWPBu+gi2Y*riv%Pu@ZMRbWqEMkR|R*f!6ynhr=IXbrR>I--yk``}g_ajR7&L!=98<%2!w?@t-?|FK0V6H4YwkQw;lPXg6%5h&^8Wl+GGf56uXE}_y!s)C)e9t+JNlHE)-n})fPLL@Yp3|41<7xNgFVc*6DMFG~Nek6LmJg$MPP4cK#Blm7YYTW(BQkb53sI<3!%=FkA2MxHTZ6z*eZp`+dA~9o1jUC7!Oo7sq(RUn`juXEysaT1OpWV7bOgUA-18AiQgIp;sXw#`M4FYLWop*4ZpCV+;Bovfm`$zd8oD2q}N?vka@R;C{E@M(&iI+wQkH@~}qfJ)@#ZPBcwV#5$+Y^gQMUEi^0xgfmFeZuy_$^tTcI@nZ+Pt0K25T`JR6p<=o>VMEc_pa0)7Q)LV&PEiY<o=0!9$&6)O~nuugIJO4;GCVn!-EdGU<!;V1{uBNJVFRyO&S1WzrOGP%`TxBPZY4@W5ngBHU-OBpIe>>T6<I=zL~gjR_7Fx5&iG6o=Z(r)4Eyc)V8$KxVh7Xry8X(fJ|+W+>`l2A<&FUV@Png@TE)syH?hWI{Pif_vB*;kkU6O=XEPi0ONfy%g#!!J$&z)yC6Q0kX46`k9-k1SJ+Hb52v0m`|EiR{NZ+u(DObGuL9eZ>48`F)#<#?Q0B20rEl*UlQU5MGOh%E32>TM)bt)8Q1`QEdxH8SSrA#7}?H8rkNj=hLJW%wmAgyI<?cYe&DAaMDppQA4!O$hqnZ-KX5F55j28u=YdP654c)aGLmo=!S__tKw~9KXY+aBXMIO|N~kfu1{)AU{NO4OKd#HVw+|vxFI^Q9B*+0=Vd3j}k@U)#xQ+<9q{A{R+!*4oNZrYo&~`C278eTdI{44vhw}HFzex4<D-L5RA5yu?!ryj!hn?qgP*X0^{xxOC60hAm7M2Pi%Nox!TdQ2_+N!A?6E(dzCT<5kGujWmqSJ&S(#Q#xlHB&|pBj1~7#ctArJ$GMxw5QCB;tmF7Bk2LaaB}iblM1RqK$Z3p+&Nz7AJh`Ali<=*BkNW;lcdcLY?y^F`QQ#25r|sg5_T8L=>e)&=4Mf19>VOnUe$fAhnV_KMAaTUDZS7-Fg|(mSA>sIMk<{htIUa(TI0B^}DBR^dh@WbG!Xdm^cc@Nc>@$a=DivYQBk{mC`<Mesv}asgT^$7#^^7zB+>}aNS<SwwJ0;%G5EhVofK%*}S^8Z`4-<p{_-7b!5DfMEC<%c`yot*%re|2J%Szj&a+M%oG5Y++&{jR${6`U@Ixw7&beq2A26gqag{ZJ)L>2NmH;FqKOOoCFu~Gq*0g0IkNpSJP$U^4sR4Y#u4Ed7e$0u;4fD82LaL}YB+~;k);LxpWqE0jYA*b>{IW*Za<kZN@D}M1%{#BC8~j5&6ePz6Bn6+VT#(+g&ag0y|vv~nn+01<~F8mlmjnYa~1<iVk_8_AuCH^wrFcIH+k2hG1^ipb)Jkbp-VV(1gCGzKnFRi+TL}a2!fkv?FZ!{Df&7^(mTp|lpF5{wtC_>{-BjPDq+2P?7P^!Um~yN?FSLQS1KYeQv0~z9=Xw6cxQtMeo4#!Fjeu5kFZ8M0lByy8$x$Q->DHy96mBt12H(}U^R41w<Ge90>)M0BFE9$l%#>7CwBX+1Cca_^EqvPIC);$kP$)Rc>bp@65(&DzHAWBzTRMm7B&|Aa1897&oDA$w(n_0XtzMB$Fq?GTjL+=I*rgt09AOqj9D|*ZJ4RdHfSfZLYC_Nr5fmCel4QOi30*jEuRzcC}O*Rb>hDjfKeOD^s+wQempCX!MTf9_@$Cu8C(7f=$KC$@V$c?yf<Zea^!g%v6@;0JaFK;d{THmYdpoL4v85*->sDjscF&MV4j`6@GP5ZqFL#a{Ea`0H5`bewcW=Vpyi<uH7Uk^+7s8NlmD$)fLlR_m*b%Lt$T?8(o7?Ix8U3u_SG;)(IK`$PP~&u=JYC^N{)B8f(u|w6?79^n(2L$d=s6QBxU$*Wmta0teOP_{Nqt!UYF~?UU6`ZY&ZnY$aJU30<(f+gHyIHS><nmQi-%=8P%QPVi;igYHk&skT&W8lsI``Elq;BL7F4OG8iX~2NX5C@~OEr5gO%Y_k<S|;A~Q}y_r3-#U&P?Be$d;^2OkB9SSqnSyhp#;@)F?sX2klu#VhC!IX7N%khIIybkGiMSm=16vmxLunL<SZ}wC|IMs`<3&G0_2TcY)GqEVdABTRBuzsP9dDztl3rv}{(uXCjDsq(sm-GxvXvAJY&hBn`E(%ZT(c*N<1g^k|QGm6{7c~$sX@*g;zK{v8Y>@k1N~*#Gkjhx+aE#r>Swz9FY|GYZ;Umvx?HfCIC6`Wt7&KlGOuEgIpa#R19R@plF%GlvOI(*z-x4`<A*doQSWpL?y=1&C1!jT;Jf*?<6!**z@oORako(q@h{-rN>?GcVWE=8;xrR!;&Of?##zivnEpG5{LPNma)+KeT^w)0uT9siRXNzjQ4yD$8F08dS-$p6UFB@1s3dy$Pp2nIqoSv*bR~<6C>j_pMikW&bl-g0?4tK5;0ZKB{Di-)rq#L}x-1PV|4`!n>q<S>}RhC?J_iMy}r9(U=2Ib^J8{qDKbo0xtTo)&yp#|sql&Q)n8D00(-?Zn@QuN5X!WN>f!aLm>1Ff0h<pgc{4{te?Qd=JqpuGSlDxvX#(4Yj`QGaxSvzGfyigay^<ZlMJCWc2eDA`u{%sr*D*n%GN1JqRxGfJ|MVFtk^6H4_k$Reda2Z|MeFi**;AHVon=NYF4mf8+%a%;F+bKri=wVC_U{@=E`VVyWa<#`Q8+|!mQ@4!6-!Tj0vS2*We5}*bhW%Vh#+RMEsPY~{wIr>VEpk;fs3{twuJj@4t&fWd%fl<+~7d}t#-pY`F$TKxyopN{W(q~93SdH40?=DIP7Vr5hz;q|hFJm6>5c#%sR#wJs_B)-`m=1~3H&*1x0q{@rt|8&^i;XRtN9wISDKvm3Q$%=!h#bin;uNv~R+X15(eAj4!xbf{k|*{U;}Sd{5Mb(!=&xz@M>VX2HJ^}QMtx`*`{j8Iyt(JSDXq+Yx5ctvGa!3fULuHpJA0=#?a~Di)O>if=3U{O8Kqrfejh_5G#TyB;CByyUp-W4EU%4yh6O>%G+HXq3l963BZ*1DF9~a6OE537WA_I2RECD}SlIxe-#^(T*-^hE^vhM>w_B_!mThBtdntZJU&!;*8GnH*0Xov-81;f`zHP+flG?{_4PZ-&G-I^4rX{&a{~nW%kC+3`Gb--MrqCwXk*a?#=a(zih&AT3jg_t{GUVC~?Zl3D3Dvtpx=-#HF_0}_<E8o^-3yoW<gpG3427#H7*T@Z_1Ki@OcUD^&q3|i{{Q@;OP1db8|eQ@mGJhgK$fx)7v}jq0QvHQdzaieXNcK8*;yr>Pj`5$#td%<QLP(f)aBX!flpI63K<qpqX<f`W3vb;KDCG-37<ZYx>9*`@;e%FB};q23a?Tj3n^RT;K7>8!vlIY0#4eKwVb<kN1XZQjDk8Yu81V;tAiq5_vjaj-BEI20#15e@gX?w7Xfh3ls!U5alm>{WEtXL7ce1g3UyXL*F<&oQC`tis0$cqN{EU2;m|9r1Sp{>VP$2&!*9HdMUlMaQbI0FPw27k!XUKk2t`$jswJGG4d4)q=NQ-WD<e>hb@{gsE`HM(-^LE6bIEZk8WWfPSCeo&fp=k9Hyxc2lmeSV$?nL$g~aP5CVpM#i~fQK>q9}qv#<WX<FJ|?lyV^<T7{T86M{|64=e&OK%&VKPHV=#uE4Y%L}+So^nyyTia?Q2Wd1;3JiiI;!Mv($kR(^ffe!>`jzsTSR+%p_CfB+T%rCraF>4lO9i;df^gSZ)cssp3&d)=px*C=%5skPfF|F*Q5z$1XybMr~8^V?#kq|_HXY+8jMDJ{K#NKJM)NL*pjvAn8LR~DKQQBfK5rSuo1$SRNu)4YyM+FTBq1v-*aNusfym+09i=1hZvc1-@kuw|YHZyO`GGgbA{+q7lZ()O5JY%o$6ZZV<mQ20;RqWuC;Ku_#Mzq~fj}cI~Fcj4VlgTfHam~L}L=yvPwY9Et<8#DiLyX)bwY>%<$5Oko8;B(3!LNv)K}9}?1_r;z<GzDCW|3};T`La9f__GM5TNhDlwveE-x&2`HlpOnqTgvWNKl0sYcL?KOc-PwUh8j-C{*8-G(*ykgT0$Dw0MiKSj{x<S~cNS*xCSXTYna`tbXi=x&(m%RRLLig)L-9bqa~b4o%3egKZ2>@4WCsN1Rnk^a(~sjMtg%O7nOX@oQJFFlC^fBrl7GKT!ANmaD-ne#t^4SjK68%k((xdd)QCWkOW3pG&?n!MK9XK9&wyV@ncwJRxHO%wf``SL^50CvjHyjO2Yk(*;9B)HI=m$Y$df#F!$l0_cGKWb&Zh0emU*YUhNCo+B?`o*oG5aCk;8jzqGa?oQi0EDywuzO==3+f(avu$_|JbsuZbnK>nl`<xp8?(YoD?Uu`5oaaK-8W_1`geIXypU`Duy<CJd8G+F!rfR{fP4)s!-#akQhh>pWAJKMeRS9iCe(BKW=1xbbP=iF&DSdC~#FguY07$S)Xl_P&1UXqUnvPt+S_6oe5zZ83ALr_j3{jef2X6Uq34`+P2RxoI5^~6NvE{G?xswxF+)P0zeJmGpZ!&#GD#>+AuHA&w=aL;m9xOi5Sq*Q+rMyp3)4lgwdo1*#SBhamHDn-F1tpkSMSIN*@G-Yt#12QsCHukB%$K_gw9h;Y9#eida$KT4j5gEB;LGGR4n9*}5_EqNP~dnA0mm6%xOj=po^lY6ic*Aaq#S1<XLN+W6PfB#M`;o!0<D47qDnWT=W&xEFHik^YDK!rAOs+<KABfkYgR}p4yU%dI7kiAgfS8^Q8o4v9rdGM=pBgeQ8H)%v-*LwYhp($KA!QgMNvJicViTTkhzYd5R&fACmAmxT_lG0rAc|zH?oB8vk-uuIHs5@10cxgy;qXYIZoHjcb`Oelu88HA=OJDe*kGHequT@98=xuJSY$_hM|2QW!N}@1Tj|}TK(~rP=xdG$-dO>GGZbqnCY-EO|XhnhY-!;^e|Kh`obda``0hgki^6~=WBY^_I>B+YoluLN|1iu`=Y1%z62eA?2Y5TPVc#nS<BI(sIHZn?hui@tjF&f+0lk!@^pwZa)rCGy?g3am&{dQ@;~d?6zL1tLM0ocbFizM-1)>t0U%y9YV<SC2e$tr8xJZh$1=ZaSwO{6c}SSPM<YW-W>^L6Ct@`_I4+$_TC_9Ntn093=h20<>!whUP#P+qT9*hejShgN|A$pm1TXm%A^@x(4M5)33<tz<(g$?VU<EJqXGDiyMcOP?FY8Z*^7W;wpdb{MHg=Nv)pDZP2T8Xp4693`!qC93jTOgz#_IXI0aLVZzl*|2@c-}oeyV>XO<fogO~6#6|3AX=+VYVy9<U{UV!>9FC{E(CdObT&dkrSEyFL}sEgog#^`Ieig)kESA%uY#lDSgI4~Lbc^1bpda$$Nf1fM&<Hr8;BxQL0Vc=}C;p?1_Ti;a{cz|AwaGUj9jDWKv1TYX+Vm%f|448fS?cdclgxEqenl|O6v4=nosOwte48jc|73)4@|`9Yj?uyg_gTR_~?%0Eu#o}2aquLDpzHPL>Qgqwl6dn7OhzypdjG-yeH)?{8}dg!0T8a~~h&qB}qF-Bt2H_|eOJb%C+02p7V`sv5sIDw)P<yIJ|)qOVcvsZpgex+@O0|ga%&fQW!V#T5wjM5Mk;cx>n)#yfB>8;TQ=So9K7qTK$jeq3ir|g8ZbviM+{f5s~-iI-AjPft<T??gX;M!qD>W?c+?RgSfc!dJxj~o=}c$I$eUN~iymky3NYyb=Emydk6(%A^&oE`XaRb;OmR5I_hRjZOz`DYEGSbm0=t%^>Ut*Nku%!tFQy<94ZM5D=HL>+B0@sCJY$3HCNR3#ZAaowb%sr&0_;=4$DplRIaL+T`*dS2iI5JLvWXM|79*u26`scRkf(WZ5{Cv~0aZ+@VG=APyVQ_4QaRqY3AYJndBUN5u(BRVVN@duDSWU*<VjK4-Q^pE316Ps`wN;}^Pv577p0fxVWFurpkN1FkW%19rHNQzyf^n3_Ihn8iWX%74OO)48#38tCYnp)j89iwfl!yi=YND8!~$$(+N7`Pq9E{e|@$!C9t((YtS-Wz6U%mrd|Qd%Tc2t2*ri!ez9(%u&^N%Olm)vt(#92jk^^-I$g^o<+K(7E$Jg|my+_(feiu)KckQ~L>EHzQNHx}Ns2e_K4}IEaFpINxdw*nt(!GE8W4wISk#LsE0R0LU*YK3pQ@zgsev)*;Jd;n1fobG<pxcKm!A)E1_?IT7=XW92}s?kD03cn9=qqw=gqLKnwdBFU;_DqF=d)p$Xu0$pzvY1)XW>z2%ci$j*l%#aHt)A~fzn3D^m<4ewdJog0nBWu+$r>AXy2uj$42h+I5=c1-djK()Y9Rs=`);`1c$Mt6+5H;m-d$gX&2w0pEm@_sd{vu$7WOIoHQ~C)v<)e96jU3LxWW8bWS+REcXIuKX#H5p|CPn{Xp&gVLRH@;ICyWJy+t{8Q58sT>Y(1$<1j0NqGPTqyp5+5-1=>;qEI;Gz0GDHrV5HHTyd&KXYiI$C?pm!|tYp#Kthu%TA$7Rn1-D*}sIrP92}?H8jZz9ti?EpJBH<hrJ5;5sX@p@m+x=*}&gO!AdYN6JZrW6s^HwS_wj>{vl#N<$!kIsWFUzKkjE<!we3E!fwt{twi{=s*K}~N8H6_R<a7y0FP$77YDU`Rz3ezW4v%456tx*Zo1+5O|x-x`id4f2VPla3<IO!4^T&%~T1_72VqHn?2s}_m4M>ilC1hzih{#5m`<g9w(c>(IT51`EAX_kd)1r0#C<G*8@7;`-Ql1ijAfQqCj48s<U#ADDdQl*KZed~l4Z;F90e>^+w1G9XMY07wDGa+ZL%!JsCWF;vR0(-KQ$++qVDW0^YSxY=0K4%hWxKuy{4o)#t{an?oS&8an_hk`7BJS8{=74!xBS9c^HVWZczg$s^US;vqiCd8^=CB(T`$-vAm1fu*{oFLg(RqzZzy|kWli}$jQ5;#O`s%6ed)BvS%izZ%7AAP8UjXS)8{0b=ph5EtN{$BFyX}K83k)>>bZ+hIo@;$YeKvE|2H(xm#ToaJn%)0EEsZ-&<WNGIriKcjhE4g>ZY|Hl<A$r^0&hGeVYvt@REu)pkpakN8eRlXmW)_-BF7ycz?5RPF92x9%Ge%mCj?oaIN7urSo-KHS5Bk5tev1x95`RJ3-HSuugDNra1@gZ$M3iSA)7t1gI{`#^$7B_<;8yZfLPIX3h1Wv-RZB|{`6}&=>GoXYbI0^Il%;*Ik2!IhhU(*c1BL@KTgjB`UJN}>9QJ&NGn8+YY4`0V@O#m9Fa{T>kFr~)=XA9f%g4pC<SpEk*BB<ZCK3<qm7Ch4{^OsAxFK?f<l1bXi<F-NiwQnii@lHazC#P0J?BYFX=@zG7ED<&Z}z+Nbk!{N3<Jw%xYvyFx!|R0kZ1iVI1st_c8*(y~c2nxd8f{2j9$>(t!X0>Q$4GAodrPb6Jk=9%gu@eSYnQ27m<u?{IK|88I}59Vv?F2F(RjQ`HoVcQaL&QZ}GsFsM5)0dZvHnOQJzxr%g?(*Pk<)-EelP<2;(x&Ht_-2#%JS`&9K63mTmfMTpRC*`E9&qav-vBE;NmCLaVVp80l1GzW%CGKAsafnsGEp4oHx<C()9s;p5NBH8nlH(KBMN0u_>rt7)6^yZV#)bUx8Y<_2{7oTM-oQt8^3DZ94oW{?ck~ylhGelgKB}I~c#!`1;^Hr5>zE+Y?4d}q3OH93&MP(nfAaWQlA#(4ow5jRHqRB0lVJ`>L>W$cKHBRX0O~YkwEkL*-8k8SyaK73Ka+V*IrA`tnhHyY5i0y&nbU|P2lN9}#d(}b1EcNg8$tmfwzc&9nd@Cf+revH|1>{$XW)j~?@{b3x6cVt+K+O1E_@CNxG>2eNr6@??`CAlDP%F9sU4z#$nnXohzJZt1!g$F4IhH?dETK4($1SU$ppz^%~vzR`DW8QBO>)Z*f(<9H*X$%Q(z(3+EF+uF3&)+rZ;~Sk__Uor}l#@JylvwfcA5miS%dZqqpXd8r{LA;HmMxGz)>zCHG`?hCfK6URM-F0`-!1U8Y}=;1(Bp>7HvOx$rU<4Ah`8l0h5D%68uVQ<PbVK!~LXR37vh)wN+*4$;P-Qed7?h&~WBCnmP!)_F0N?E-bvfY8BKrFZNU(S7Zui-xZTpWiX$s`%&(kGlEZQB7r$r}h@r+a7t-m}7BqEjaqrcQVldUT8pjnqb_wE}d14dlyO2e2{|c(gE5IsSP`%TB)xL<crVie<mCz{P#g-<hp~Y;M`;$!Ghgxq-q^E%EO?|e=>O`9TYs>i8?WZR^N!|C%@ua$i{Ag5lXzbG6%F#X-#CBm`;tlihbx(1f^*KyeryP^@PPZ>rm!@OqeBihK_6FBvi1nh$-&qIZ&JTIA~{s4`qUZ=85+_1?}G^!Q)U<k$es2^Owdr)aIi}r9|-81QFd?jKNa&AxhUqrUQQC#9-=O>8X9Y?s}m)PhZ<)9r0||2E-%l0i6oow0#1~!+eukU7$Ivc>pia94h}(qkE8Oimq&=Abx}}ta*^8uo$gw%E|NcFZNr&Dpn_7dy&aOc0@(NQj}HN``M??IRb5@%ErFO1JEL3tG!2Iws(DHeu*^?!@E7VdHvn?1M{LkWA+iPqdub1qF@M=qE9JTH#O9=?)D$JUTGct2$OEv$)RJ(=#bnB*)FL?VGk;j(Fv)bcWZ5C@Dm068+V7^Q{Y$tE6wDYo(M5lCFltVCz9p}Nm8eV*3@Il5q__eClX$_gmqsihMS7&1~9M3|Bj00dg4!I-@_ix4#ixzq|U5VJ)=&5LHH6WhLL4IN4XBxUj;@)g_PyVz}>7iMp6K^6_Dx}ez}2G0)SgSogi+!*$^@p4>AU+fJy3HH^FwVoLouf4c3zHP_z?!9q24NRaDTX@MtisyETP1@MN1kIPhrOctj{0+q|80aEnvA;jc~s5uPX4V_|U&h_T-Ee@^cDO(;dhkYS0MHs^z-$9804mn0oMTJkz>8RBG=2SPD&QSMe@$f#o9b<QUEUPX9R3VU(x1iT0OdTZ+69ER&DFdQY}namDbbh160tcYg`I|*#qKIM5(vbBYuB{l2n&4cB!6)n`7SRGQt^|)ovq>0MLGmF<9*$|&OKNPyR{LDfS-fWtT2_M>ZTy{&xz#{{Z26DII@jtI&FYrV(<d{sdZ=DgRiV!#At*;t8UOb~qE3vN4?|QNW!P74yCCW_&_)1Ye%@sr~cw^mVQ*&N1{bx<DC;2k$L2{!|i0E82wTMPpRwMwe@UojhEMpM6KBSOEBfjOgwoZ5)UZZJQmyF5@E*9fxr>-i|$Q{ZG_6>+QoL}DE180b#f_Yp9M<17-n@R1?yH1fG^sGF%8d&^2J`Owy5?>Y&s0XfL^jl$$AFUapo&tbmXRf6mGS~J^ME@cGe33Zy=`mMI=|PhB1DH}j{}olv;l34A7V94Kb<MHD*T2OFb%D!HuK}RX3Gy0?a|z$o*f84QB$P_y>T6+Aqp`5{N325NW7F3=I#`6n23~F;WcTuIU+npJk=-5T9b&*n9QoQzGG4XU1qtv`cYN({ww9{OF<4wbDlu}o8*j001Ke=8ZC2WCPxY83tWv@zr?f90>?$J%n_jodNGA?WjR7V|MnV#{sizugSSmDXNIHi)V|i+}yk~lUjnUK;I~TH_A~B#SWMy>EJ4mH#+c+gNVbeD}YI1<WBQn!X(016xPJFVSpBVW_-)`Xd@$j8*)hmi?dW|5|2W!$IIsP!q+@D63^Q~k-eT`iKNCjw~UJDClRM8gT_{OjhfkMmC!ioeF$<+q&Avw7VYkD=s%5ZMyL(zu%l1eXTf}~V6DC{i)r{FI`%6y}ylyAgp-h3m7%xAIO&(qmfJF(+r4Io0444GvM|0@I;vVqp)+y74$dCe~1f&k=(lI$6);Uy;g0H5Dc=K6pB@0^Gh%jQD}&FOsq<>Uo(0Czs`M*w2Ax2Z6s8D~#3oBLKF55BSNS9g@NUNknAfi~|Lnd5DF^f31usbxlj*MP5feYBYzpeMw2E&bKA0z+FoAAdOY_TBaZ`o81^^)8D+qWFQQbUa_x!JUm7AA#K2;=sThx|;dl4$C#TAdeo8fO7oAdwv~*s#iZ&8IZ}cCt9;0=#Ye6GE9NM4|kQ5AAD~SH)TgTIN>h75W)w_3Qr3`P*I*?Z@9c^Hh~wuk1SCMbR_&Z!DE3;ru4vbT#G47iB**wq{g71(klq7N_*n**ej<i@bo^zXeW9hYYtBsQ{|q3M(3TG1Ih08eUfpSW^^#t^yo5?`Ef3{noK3UY^0KBAdJe?+TW`G(pxKVC6EKJKPp7AHPCO6fgcIP@o{%LH3*_UcD6+O^#^oxa3O6j&ION|feK_duE7WKiLFYUbVYEp;Q~kMq%ZnH6a%u3V4J%+c2;a7yh<=Z452<GBM5}(SYuIp$Ti{FV1(6kAM%|vK2oqfZP9oy8o4jyDo$gBb_>DYNLp#q?D5_*s5}s&v|u#L2=k2yixAgRLKbjUtJLL((LTF*kxm{t&W?E=hV!3ZsEnJ{3Mbj(%GZcdOhMsEB7hYFC7yit@1=3II)Wc(RgHz;V6i?=HsbG96y=OUmG-)`!~*Bw=`kE!__zR1EnoyEBBQ^(D}YO1b!C{xqCRrpEv&Lff{O_5u=EUC|A5SXfx+Y>eGXgKIPHFa52pZ;2y*SRGXX9V6k~+OucyyC7<49bB#;(kqxB14Lk8LB8v<QPzQC5Z&vJDkyKvb<e_<H1O=0e;8<V$!E070m!J4t6_4ux3P>m7b71Tb!NiaM>b7P7o{#|xUQDdyfMH<|^?QPjbC<oK+T=LO?r8;gdCoiARX`#`!ZBvK3v3H5#n*-a>2V{VW86}tT^m<K4q{xlDo6#l7xI6Y<QX|Vctm9%*dA(W0O*a6|3>Na1%%$q<+`60QSiHJV(_K7b5zrkTC<Jj{O31nhU0OSnVB<dG=+!u<M@WLlT-q=5JP<L<0%Bu0nh4p#%#w`SjCvTaRxVIST_U-y$cV<#TSsdnP3H6}@el8cGQvZ@fL9Nfr8j#zsSfB+e_v#Pr2w-SkORz<R_exm<r^Pw$f#RUvAh5~@yfBIEN$LejZ}jTf^3ovO~YhQeOA#6(;HnaUORK(2rD8|FKU`4A(zx6FT(~8Ry`cHvhC#P<u>D^Q_L7OiTVeZfjYRy-QLdEdcp^_u+hO3dP)41WdDFs+|^zRG!zE49T5Umb(#+W?<aMwU;_q?6h#p<&$woh7sMN}o+q_4AU7v7yA#BMj*j2$P4#4)2HMZF+f6dz64ygPx)g}?%H}FqeFbNsv7SK!Hz+KXd)sm0x+2h9+%#kC{FRxm=-0K{I>BAUn@YFRpd)UiHfgJg(f}&7yLQiVJL`ka+;fH+F{XhU7nR9ZSQsLAEs`dCoZ(po`44g3YhW6iD7{A<{_*ihGhy>5cwG0oXLAl&&m}<muv=9YS6$Ox;nD(EsIw%3XtRxCw<bI~PATJ{fRv~97sjoRfymujlpVu^G#j$xaMQkTbNe{59E*W4{7JSl&CKFN`K|CiT3wdz4Q7Z3#40~Ig@s<zQ~4qEaJ?FyONcti5`mdcannd<!~jiFKG^PBDXQxL5wc+jdQ!m)uexeRqq@36?^jASGdxi!@8c(}_H;SYG*=p3&a4VQ+Zh<;OMtTM&KrTo2M9$(w@(K{jAq&+GtWy~Y0ex?U^7RQDIziVziU~h|DHV^;Dgm$Yw-S5E+cjm%jeQR8|}l;AOL|4K4L!(sKT=nRFWl=%mG2pUA+@={$I!~;q$s+j3hf(*0=_HO-@jJ%W5rrJHtS=C5Ku=Zb&19!a&tt5HLTn7I!T_<FOmhaTTbxU2}ij6||<2xTKMrP~A<ee+}y<5!M+X>*@s&s2{C8Pd2wp%}GyT=kmA%)EI3DmXZ?+$Tpu`<IuRCuPxLadiI|@1@?&PWPEgN<70#~LxB#)xyNYwy(ir*(^>#fBReZhrHw@e{0^W(BQSzu%HhXb*N$RjWN{?Dk<tr1N5HNr{aTT$RQufB5ibrz5P9jD3G3uFVO?WZp$xbMC|pLE2?IL~2|^#D5IuWX-Os!Ay34wJ#p@<>nn=g{&<GRxCMbhVLyq-+=BTgj=N}-FCV;1u2i1fS-GKP`&2<rn%Hou??OXQePbZHD_P8voZieb2{y&86ZMVKovTvVpe)gY>XRj>+Qy>s19~%&X(eX-Qqb}pC+Yf^K518_cVcfAZ8_3FvJZdJCB`~!#^&iu}f&NSYH6kg0OJcP^@p+-i&&ve(9E6ZY&&AqHuxae%lvPch`3oYl+BLXx8NVAGvzcbo-ZOQrU2ZXq9d71Tc&SU*0dPer^U466n!B#D2Yp9xwti-+gM0G^E%2u6uMV~ZR`~3ITcv=V(53ElB$0PeAP56n|1q5z?oR;z+UqdlH1|1uO8bmV3ytz6m{dj4Qz2$B{<005u-%WOv<cXMVs21;G)V@V=qFOP4?zN9Ey=jeD4*WXtd5K2aa~(f-bUb7a~tcsm;!WJ1Sk{=(8E~GFX8P|0F7ujs9oUh8DbWapR)=kU5MLh7}G`8MGFkegpIwSn*b0VnxB=9>%cH(J+#kkgrk?W^N#@BeT{6SNL_Pxj@h;)iKsGjt<VUoy%f$7AWZ3B(SA?l27ZS?UoPn9WVna2#oJPCRdZDxiEV06wntTBI=4#1b@ib!7a_Z{qwyR3T!xWFVO738v&-0r(2ECtPK%oDZ+t8vlEr7V2hV*W(x|nwNR1x3tCDlW&(Mm`QPnoL8mguT+yvCS#;|OfKdeBn5#nJ$G+uPg<ndo&Eb@;Sq@Q;}{4f!7!MDbOl3syGgd`lTs@_Tv)4DxB{1^2t%!v;zi!0kSoYVo5^IMfvnELNf@~_(*1o_Nbjr1W25BPLBy_dz3fF)%ZhRt#tv++c6t{T#Oc-8l{r&wc6@;_Y=x17QFEWaEFI&aCLNjHTtccUa_GwT|(t4C`#IMl`#f|P6?@AQY=K>lz^cTmTLqgThj28L6GlJI>+?J+#p=7{HYsVInwo}KdGujJ?t1uGl68)VsMZIUT7QeR^L;959}sQdoYLs1E2EDtV}TG&f+5&2Rr1>qu@L>o8(;Yg979eNiT!`?{NQZc7Y0{};W3X~h0axlbzTA?d%=kX@GUVBl)`iKq(E(>aCI7vB<^5?P}%%$&m8XQnWE@bK(RkXlHkU|J_NqV}(pb6IZifCoRUyg>bO2>-m9HD$T40OVQP{JQ^8t7B;J$JWOei`IY$+7v5TubGt#G(VN(XJWMcx|Ub)PsOj*g%(7eP{3wIU<UI5OOiTv)%Me+XQ#KH1=}a!`og%2KaD>x)`+0K(v>!%e#mhv-;6M;8VY@^jm%$XKSV`EofSADOP6OM2Te)EHN}CTNku4eq+2}!UFOJTFJ{n5VCyT3zSnN4H4Yrc&d7vK+VFpQYBJBVs(mz+oZ*d%CvzetUbMWvkVCUkAK2XL~QyF<x1TkJ%iIxlKz|YueH(Z#%{@4d;f5P8-U6)GqwPM;<K*O<TC`48z-Z6%!xQQ^M0cQ@CR)55vwv8!fc;c80;&CE?mM=plQBJ#YOGI0JrvbDcBRAs`(2JlN^&Do@;BlyYyD{%;$*C$fjw?fCz|zrm<d8{x6{O@Uq!2F1FomF=$A#_IH&tOx^peZE-XO(_0|raYiguieNgsD9R90xD^R<WyWNB$)sTW>JAN=++}HG&IF{ta8SPk=Hw70REZ;j73q{@M5FK+0-`Yf!o1U!4WoFJsNJZFYb!E!Q2#+`QNGQCp8gF6e)1T@4>~?)vT+oLH+M$~!>WB{CqY^8IR1zDj{xp)FyXRsT7a%Z{&g%0aiI&XgO`aiN~4w9B_&&*gnM&E+nA9}{OrqGv0hRV?82+0LK-C&z$3^{h-t=1&UEy@nDImew|qT#br^kzV4PAWY!{~F8%ljOlrTsjFzMhuI|jEU%JU35A}#N#1FR551@tc|2u;FHB5NlDU+Yc+Dyx{9pIVDA;99MK9CH)59-G|W^wF@ebfHtA`K|+^86Y&z-{KB=t|E#PQ45ztGaDT-!Y=YaehZL8(~b<>BN6`L{yacQn&f%epcRRvfbDh)u6H|mF~jxRN=X>ZRa!a+_H1g+wiKOZ5=v^-dos1}+mNOT!62=s(+bZry33MkkiMmA^#N}gB#YA12ol&m5(b&@=&5FX>02?ZnQdacn$4MR$98dVy2WDG6!%shVsG~fz@iX@<WX>m-UDK+kxePu2ljJh$ptj9rvwe)2Rv$-@hO&$AB=*1;ymbDAf*-Uju)x~5aYKT6%S#`vUe7|k+HOiC`y=gdj{Iy^=1(V7&murLHa<;nD<klFKD9kh5CmNTVaYLwTw$I_gHf;b*~CWJ(Yp2yf%O)AVz77YjzW1uDyN>cXMQR4;XgWM!2R)Q!ROUQw#w*65R1687?Gh{Cfk?i#eY*DLJS=2tpmQ@P42Eq*rtrdXV2@$pba#>x*4<u&y3wf`HY3x*^&{>WZSGQV)Kyy+j6{3a<tHrUdmR00)z!?3ak*ug5m9EL1WN#cdyOQeGvj#D?D~WEzpu`7VQup}_d~Lx8x-DlH5p8EEm$;dZf<&!6x;gr*6Cs&ZVJ%`MI71zK>?fCTn0By=WFg<GSNJc3NS2d?VgkG{pJ!x(vaHN}a<OBJpJ(_s8(9U&Fv!zzT5S{MnJq9o8HVy5!l+FmBiC`=DU3&f^~%*H)qv{6HpL@XNM3;hMM+weu4Ndj=!{O1m*=`Oz}k!|aEwUkMm$GxtG!wNfo|BGcAB6%Ztz?K)WD^f>T{kkiz5+G0!C9W&mh%sFCBtuamUh;MI7BiL#mIgNoVd?G9m@O)g#~%Im{*4Ua2jsbXrv^E1S84r0>QPsR(YqCMrI7<Jt^Mxdr01?7@*KFb-Te0zW4d>u0GzUhaAbIc!Z9c3hrIkRu}$2CLhe=C@+Y7~AUoKD9al+0|N4px826OJV&Y5HDjx-8O*F9F7WQ;9$NClD;m@|X8ft_)@%~w1+{)nK$7^+7-W&(sF80_J@!@FFv-Zo~LY_kyu+f$+pr4a-Pme}lPozYudy-O=Gz}S_1;#%75Vkg>Ryr-aA`X;4Ln<!Ba*%IWPou({UY2^1Z8|kuK*ppzqZb6@cbE3Ob_%q8Kt^>C9EA@(k{6jpK*fUz8Jk=DUpUcMfVr_CQe_Ad45c#Vj`x^)AI^pd>_z&%9va+dp;+eaO<*PfKr2b%M3NZce{(TCie~c<PqHU?$3YMm-q<Q_@u1`U^;$%{pBOxUM+HQ=v?k5Cjq&d3apcv(jb*nOo0|-6gH4`G&Wyh#x<I(3JMwHUj&xd2kV7=kpLUBkP12cpo8jFWiZVo=bUpM;Y1?YfwlJ0-4TnF<z}YCL)Ztz(3<drBL=_Kl1uzFnH>fnl7bHpnui^7Tx3)xO3>CebTu=o}43e4To$TY2WYr)4OsojYgwGB5k2bosNpBJRfk>#qvbY+i!2h%6ZR9|VexIB3PbnAWDYIM>VimlMQ~LB*_A-?XqbSc&G(gC^e!XCL%J?JI9hWchRHKcsgEK2kG2H5?UR31Ch|MA?4g#*}3P{bREzAZe?_4n!BB8Z+h};4tp4I)`|H75FL>=X7*G1AZ?3}|>D%g*@;IE^*08O5T+u$5K%!!eZVwGgeZqK3a-3K|aOnObo+FcRGg?CYS3g&#4j7ji6ko+Cu?&kLl1NmaT+x6+K%pO$Qr}^>0eTIPXfE)3aJ)jz35_~D>pv;`^H)<6San4YRjP<ei)lYCnGT_rxyG;uCzvd<Y@CIb}9h?c=>wfIuKzeA#$ZgRdz#v&&YAN`JP=$gOQRO@>alhS9Oa^`Cfb{rwm3z7Ci|k4t)nrcztxC@>b%2^Bz-wCGHA7<r!|e;aA%?43IQ^XAZSIa)xInZcNW`XdpWB?A!Wg#jRMnS+tUAE1v|4g9`iYx<)y=>O7w97Wk){RGQKDgEd6zgT(Q_%H4=D!opB1HAIZ{tLCq)N(<YptII)`be$M2>X7{U6XlalQpvDRpD06M~*31Es$Mir<I9kb%+;1N!*up_Clt{4|M#PUQ6R<&r+APvhX+@2a_eWK!6D$?_G>?}+oJHte5an~}t_$mbs+J7e}N86yqlfa!b3%t{@jg+oc3*3cUWm*bJ-;bbwgkqfZb~6JV@1l1Ebjk=qb3k^mN?vG=G*^^kL83H>?FMeVwvvNYNYBL^jiKgM*Ivd?B%03+C!*EzId@O!9<k$XWe}Y?9$s`Gq9|<Y04C}L-iPZm$jM$9PHraZ7u=(!a>%2(ACN_aICoTV)f9J!Hj7F2WQ6^6`PNJ5cI&BKuKI(Z25=e*b6HB%N~J+R9$mfm16fEo6xi3DCIld=XrOTby}Q<KM>6_!%sw+vJu~R*o>(r!uR#b(5ZU3(P?JhCT!R(kLO{{wKV-ZrH4yx6OUgi|!yydLHf8ir10}-7lnQ*MYoY8R0!+OnGU)hfuZ_8}>wM;{D*nh<HLIk`kAFk%Y|Q)*v)w6KY+#ttFc*N#%1Dp-|87*+CZ}3QW_prSdHn7CBjT<E#)Li>PZ=escuJcNtV<3gUzgg*;{OSfoIMc!mN$@>kAPz5?&3J}XxR)U`{}2;W3fJFANJvCh~ooqN%e{*P0Gk+&#&m_&#gnUuG71ET%(xlq|vEa&pXU%+#)6JX-DAM@fRsd9$nuN5-iFrU9*Ycja(V<iJr+@fMl+jC~Cai6jc>6=Nrp;zd_f6pB$qjIBdhI?^&CoPwIX=(RA52l?Xr)fAGs8GnbtNvmm>Ikinb~%V06iDPT|OOmeeiqc?9e{T>+;bB$L=@j6p`wU^wb(*WU4KkD#f<HD}E$!(0tVkOj2h)Q%OEe}vusz*@t51prtdNiHzl&gjuDlPRel*n)^^3VdGj>k?+5k8f6ezXX}f#sjb$c^xE<WN9}FyJSoFoX@;EjgnQj^Jtu3RworRgxzw-?5Ri=~ZoNtq`aX1aveenCSL*!;3kFEmCKvJ0>v=G=TQDOxT=BeT9}T`$A*h%jwCpt=hB(W%+4P(>(6733!DG<#gGi*MK4eNU~fX`co6_>Co@vqP0URNLc$DmJ-inrhQ~HY&4A11OiPglYth4X@^5SH@^Q}!@$$$f;m`lq{2kZs@*JE=r<KZQzdYbiU$Ten2$I4TbdZW5r(2SkmVN#)Mp&&v_#5hr||11XGOsciv3XFLC8x~oxDmj$vBqPtikt^$}m)Egi>Bps*2wGI~KptFD(Ffy1WiCU=B_vZ{5Uijx?)F@=uKmK6;w#e)mk{gKuveV8;#{-<{ilZF!rw2yNUU$(yxRITkmSSNn!YAgF!a{q7zb^yv?q1#k%Q%U-`io8TZ%bBl#Z^9f~XF8Q8%NFE$`d4}}j4HrR$lFAWKxenvxYX(L8eTr-{tKG3MAWTi!S7VO%ORo=?oztmqr=LOFEg0e<GQiX}A?#QNem|7#gB|N<E4Q<H<7EtoyM_DhBxpyyys+3ygTUcBX75F&oA^tbYf|l;{Par%YiD|EF6oq;CLojv2I1~(;S&^%rbgNKWn8`(2eS?f1gMj&TDAviD3%1eOP2zdupmF+Q|pArlql-OHI5Lcr#t}eaou?`s-cJE>CQ5u9gQTFcF59w^#|2S^`qGU#96*uxvy1GL%|Bi)HL^Qs(atrso{wBqeD+)@yJmhd5k~dM*bVkQEF)>zT=o7I2(L7HXk_nCzB>apy%5Jm^BeCy|3Qjvd#nu`|saM7LlmT;w#t19`Qbk+h1$J6$6(Ufv7WH^I|-EB!MB={6G#rek3tV;_@3fD_gUx5!FI$4M1;AP$BXY#2Is%8e<)ey~LJ-BC8pc443-L2VNc750M5CY)O^65Xt3@{T}XVavocdqCQWj<XoH+jC|g{TIF%#Dcpb=)?mM`l6@pyx+W;HpugjDF6Vi^W)7yCmqfz2J>fNKz{rnJjY@kyb{@h>jMv%M%9{B<&}gljIyY;YJjgPUgPxDjKDHie2x_Yod9KTwDnf_boAdw*=ba=SH6_Fx1}E4hd_0>zAlsbYuMuqz6ewPmKMfyFYt`-NS@(t1%T=ntEup889)Y-J#I~-~-}Ddd#QoEP0ODB7g1i?tkRn*wf%i4d=E7e@`%?jvi6D16mgmB-p2-^rytSe;8YzHR@ys){<+3FqfD9Fky^4TI6%n{SLw$QPtb7llEWqbI6H8Gy?fWu_zP}Z+w?#XG($;FmjoG!sQ4=E~S7zme4u!XC4H-mlJublZ`7Y|=U#<RG_x+04q*|jT^@_`(IkJX&6jco&EIo5_;;sbTsBu!D1qcOB+2#i!tHDmSDj&(rPWu-!^UVdT#xE%u=qpCbYoS}L%ndQDO@ro=bsQ^BFMApJ$mLf0#I4!jZlquIivK)pxG}HVhc=}2iAMrhBoqAOH1M64xckUf55#E?fr8^Kje?|kCP(i~=sh#9RcXvL;zy(Po!W;0^4r>iqd!E<@I7EdWIxGm^+jnylf2P4&HnD<7BjdO0U(JJiz!VC<7R$4@lRU%ud!)Qfc#+Bbu#hQ3`AqI50b&QcFdAuAR4bti#Lvj2s<h7XD#;EIGaRfHn=+HAm|>67wzN5_ZW?<+Z)z-0!0>6!V;>-%3ji6oPQET;~cX<ag?<TzoFq{V!*H`qbU%`4>mmfrguE_NA#|8jf#RFF}8E-U|~Dk`-a1kJjxBOWD_TJAM}TXUTH^Txr{)C(1UOQk^-e`#yL_I`OGrF$lc>+KzP)k2B|v#EAfsuB8d;f<bS4rCFIjHNkduyu9;z_DLfQ;G^kHRh|}E{iXLaAc;OMF!08VE)^hZH^Rs3v4UqH~7xPl>26F1R1$JN*Gzdjr*mraj)jz1v1&>RDbA+D<@GjnE(FA%{eH1lkJrd+BZ`XVkN#gs#iW9+zLm?j8J~Das6yYK0A~Co1c!X|14K5yB2Z9|!HcOQ-+=F7gWQ^(zW}J!=;||UOD#)rD5yPF2&q2y#Q}p+1&mu15XjGu1&V5W+r%rf_%gzqc&c2ptisX4(1==97Dx(4A-ikp|_f(+zV=qdddts2t^qNcE%opbv{HQP-US@)7=PMqK-=b$!-CRoW!^|4dAFK3EO6yf_izE|LB;+y%ZXkF=ai0G}yYGQjig~AswwN^iIN!4#>l&=Y7ho8vV#Pv_Iel$Ta(j5OZVDkEq?Wl<{%w++=&Y~q<G-6?xaRi=s)8D7*bR6I(F~s1w7Ao8WHixuXZ}QWxgqw)YkciGDs2y48EQhQLzT+}ImIZOhaHZvM4&3M7`$BSD70X?;V}fLWUm_p#GCV5xSO3ZMBJLtj0QDV=HW%KIHc%6!o7~5Ra2v5w8u>>=X|ZS@hIA&YTLp+sDs?^X->ruYaQ;IJGSAap+>N!lSMx4IgxLhS!&bQaVxp_N`JydILvVvdvfN{vK(AU&bOy^SStpl_zVmDdk4k0$$J7I?0sNR)#q7vfKcZW5RQ_{5(P|eVZv`N!zElBJ>JnEsLt<joN9Dz_?sh-^HdmTcS&@)q83AlWKcQRT3haG^a2<&FJJqhX}k5}AlN$ZG}V0L-3p!>0lBF|KC9AV!TUWca=qyv^L{w2_=+(+5AnH?;5m!Z!5E@z`z{7Fsa&5dVKF155PJ%VhVHGoS_Z{cX`90}0X#7P=GPun{D{0$o;=Z#%;#Zsim&w1qbTNq7Sn_ToPLJ;1;py;=&|@A)8|i!REW|(m6X<n=RNZ4wt2a~sTkOSh!qu_8+2E2A5t6ijPohryI7?G1FJ}x4{eyHKIS*zI2?qQur+7)fJS7o5FpWPwMqjzSlw;wV$pZk&EeZU=<O|CZW==xr)FWx*L~bWQM8p^ON-*WNTF@Z7xF9`VD24Fckm)1%+G9Ml)?G?1AJ*-db&;V`9<V_6i;W{s;NmfC1GO8MnAj<83kDkPIL*sRIaFzC}$)?lIzw@dcipWaeqH|>UxcI^B#~pOjD`Dcv>WMfHg@c{Zts<2fDieUCzcZm{4Lp`vV!xBz(zK))tF#z6ERAYwC?ItABCV3B%mNoe*HzB@X50{?A4QpnL7A3+Y2269ig!D=R9v1#PuS{yqrE%?>}X<VleQs$Wn&3w2%$9a}2vz27o)_b<f_DQde3PE<SI*f@qwAIweh&M*xmI?|*E*g<>GTt~MITtN5SDdiX}ciDan!b!)pxhu6iH!OOzbPJ`y%qBeg<{urev^`H*+aYp;WNN~%%usIlX~k)M)TkT%mo9xUeFe5bWpgL+zqX@8OY6-*@uujGizO+&qM(XCHRJRVm`W196d;1|-4Kw3e%qY@xszt~Xs3r_kXLh`KMChMG`^rB8m%n|7r&pC)M=Fl75A&KF2a)#0^}tCv&|*U;q(MYVS<B>@TGIZrx8hcQ#hSI%bxMM*D2qRV01EOaA3=H9zW9ierU@C->*YU=uU)M8`>KY=?RhAq6Ls=A&Uio|9S#YJwrL;d>JEj$$S<j>p1^$Es$XhK;dfiGXQgh*5p#kZ%Fm}D6DnP7Z+F<BlKgHL|A#oHVo&4$OwFJ!i{NSC>i5_VDAO+Vf`pk>;ZwB{5ngQk2i|r(`Z?I!%{i+xh&Ko!E0-bWFNmrG9m4PgSH}dD&XiMP~N1Kk@}Ze68;!-02?k-kmxc_&&x?fJe<q~yuf8eVtaZmP?e@1(-(ka`sFP&Jl1*hAt(3?s?D8l%PJv@jd%?TYp#vNu|^FgJyEfVs1md&7NgWGdZez6arq-}OFwHe(NfTi`O=X4<fTHNMu-%IFVigr!p^<L36No5kvff)Bd9+lE4r>waf&h>ucEszWDX3}%8)e_@b^<zvbW|q4kLi+SuK$E@>hJx(TD7ho0eRxv8eMAh}*$mQEtmippBNq`*UJIVnF2(P+9#=k**V3{KN{}{^WWh>6chxB2zGpVHGH0mth__lb0bNrGQZgn6BzPFkos+Vwc*DCuH%ge(9{mqJjLK0=9AfHF2a-#v)}RQGzMeM`n>PsXENU@ZS-tiUw#0%sS}y_(AwEpg7KJ1y22Rjk~bFgv7jnk|ES7KKGDwz<fQau_rIc7^iCj4F@ZYggoWouk<}|&edqx-zJp+a*N-h=A(>3P{u)1>Z>avtBbVY5l;6yB)a0JYHg$e@*henm_*VxxuIk_W3(FQ;AftN0RZ8%WJwzLf1NBQ7prQO04YiG%s~otq8Lqu$qf{$_6o5qG^+vM)y9$}7ra!Zm*i)m;b3t`1xG^17PMKa<;GrlKXvO$v0rM~B|w!SN=*HJT(DgztPIx9xw&3jjII=q;ECPIzDgkMQ8=3Q)T!nV#ns7LisBFocB+E0Jbxcomk1Tp`tTNtoHs~`NE?)LHAhV1oXx)h1QIm$V_t3@s{aEaw(XCZf+gk+GgDkg@a5Ffodom5afPMhDmKJCC)=zj4TBtnzOBawn~J|K#}%fT<7%6BMXW9iQJY|!Teu2OdZBPb%&`PoPC8OA!Ic;zrsA&i#2k{6d!@Dn3elBRp)M7R-r*$}Vju*?a9=tj0koY_=UU>d8K;e?#wKFVb%$DE<E|p#0v^S+OqwR&X5d(eex{8HoKP&XcHaR$Mc7ahPG54Koy5$ya9e+gdIh{k=Ue%wwRIQ`jt>r|;@HFW>U3J8si|<~pgFdK20dY$rFfkL0Hwz&GFJy@X5~o6Z=oPEYy=rd!XVt9BIGQOx_Ae8pFlS^4wJwl><^E?zc(6yOkn^7vH++2wzjKEP_TVuaA9A}?exaDPmi;ouFuzg*$NXsNBR62pjSPWtK~lw>hn^#%+!FoP_)py6kQrD18@h@`JO7w<gQ8n-6v|%kh;ICg1M?;2yu~1dvzH3bj_R_sjD95)R<g=Hz1SWVe`xLy&JmzDK}237<8xBc|Kjajy3}CO@NqkPRD}LaGG9f;4fT_<W{I(-&#WH9QSqzq$dF54JkdMvDS9_?(S{h&gdT9yO)eQMIk#Ul>cf3=%fECZ3RP&?_Pzeq%Q}DM?|DakkHVH(24MH@PtTfu$tn+<;>mKIH#e$9yWS|h(1CVQp{+`XwFEZ)3E8MJvV4m_$a90K9=P`fhA&SIJgiaByxuFg$t((7Z~>ITIH;diB)l^EeK79G7X1(?mo=Ym0E}^t)et;(@B&3#*ohF3|3i{b|HbAyzypj)?|k1PJ6wb8+kW-EH4eF49Nn`2~hxSnK=rwq^(3P8Nbe~c9@-Hr`!8Bg^ta?3Dl5^7Xbum9uON{q5F2qtAk_i^sPK|>$^J63sT^)hiOU#fn*1_I*yF(O1G!+i?w<IrN~*Tg`Dn{czh~C60EW`RCavn!a15?RNcusFK!>mO)I{z)pc+{UH+suAIz*vF&hL+QO4_;1XC#kAyw8TF)bYo5nghLIx*X1RT1+1ZGxDoi6l(aYnz(P5~wTZg)C6!*78{OaaR^ZHzBkjG6ALgVHqhkgl+<8TxO&UXY7ovZZhvwHNCy9Nc98?r;L1j=UE3`FP4kGJ>4(M)h81epmj*aVsTqcIeMY0b1L*Se0zwSE4Rj7n7I7PfBsBZ)FeoeYbsLzSbqWAInp8rC9%@LhjHX1;emNzT}XNWi|QR8hj?Q-61Fe1^6FgvU@wh&?SA;l$idrqnUbz2Zy6ZH&}+)^5`qP~+Tggzx4pMF&EI@l8f2>PK6*p+r)li!4YBhO%ax}I@7yFAJ6+5fzPH^&Xkc^mUV`IaYs_+!S0Gp*Wokz&Q<Rjf*y>K#M&D{6Dv0R3pLO^?Ld(jSS;_aAIi!1}6h3V&=Emf}+B&PWhggj&z<q`&h;~N^BfCj33h@JNFjtw38`||GKNMweY{z0@ns|Id@k!Q<gkjK#`(}K!)sHcAa}sX%irTt#Ltj3G|D!53@(_b}sgcqBA!#9B9u&2En)3v}qb=buJo=2Z5UN;})iT6EXdGvW<g#BQPYtnk&jm#ERv_)U-&*k(frh9I(@%{es6cwCG+`f*Ty#ytZ|Vd6yqqZU=bO|W{z2hXxz}P!5NGX8M{R4+HzjbnHtyTCPp$>abg6Wj^&aE2@y3_NTo-&>MOwnr-l^u5KJ1{ye$#yE8Bq&V59s1Stt;^+8@eF)+zu)w0lfv$O466CF4vt{Z04H$0yjSOV(gTPspFf^XXZQWt{evsh6e)$x7@}CKj1uzEMf6UA?~uBJ*H^dN;Kgy3utM`ukFus&+XwbK02IJJv+oQoy(LC?Qo4`tU>|Q2jSskpyn7mQvmZfDAsTHAtm(@ZIdW*)CbDm472)_u*sgz7-vTewvKg4Zl|O{3?@+wIxD-@6rmOVlmV@$M1$Ffl5TNPjDxT@pIQ68j#gd-(EtixE0UN%1^-Vl61r*@d%i>zg-v);fXO(i<##1NWP-))Ml)_!ggEA5pTZDn3O%P3Y}@pOEa-V*cMSu<dP^dcW~?28lrapE)Eab-Mw>?*W2B*9i3x5yGT=z1Pg(J{L?34Ehuw!S%*M>5gHb}G8i52`tL4vBOV!&(u$96)MpY9;sVbYLT>z_c*75Zi{INv=$I$MQMWN11#j7l1AuaM1Gpp10hj0^0vd|_deF}_KMT3%&oK6GW-vAoh_!u5wO9~1(ux=fg==k`;jrt9Obnl9YNW@r`UBfVd0ha-V0f7Ohwhb(X&4dS&3Q%CtP(%b<1rH+jATl0bWJRSIsCuC2`GlF^hh3?JEZQIwLWyo1#t;e`uv)F|y+gf5x5!kVDa0;(EKOX3IU32Z;)4tX2@F63eiu2wS#T#)GkAT`e<+h$MCxV|!bkNQEHUP1B{_!|y^Qh`VM-tX0>woTfd{)efEyz_9>sSEuae3v%?y3v;us#bb&*Fp5ruf*2pZJ2&|vS6P$nE<_}|hD#zJ4bnbYiNiV!8o?meVdfnYpgL>QC#B`hcBRVq)kmn~4|G-6pWr;hYMHpKEl7Pp|dXiEqQ-syk_FhDiwdUogoAF_7oo>P|SIy2|`^|`b{N9~92Go6k+n4mGv0SkyM43Uc`4nli7kY$$$`&?ms^;YK2CS0TwM%>}itU%4i87)|W(I22-C?dUe{$}$To`|zC5w0L}$b^PvWJ)Ab3ms6n9Gc;6BM-q7HeE<&L>*K>fDPku4Fm@0W$KUYKp7B$3NM2Qj>7PJFEb4bfH8k3!o$ZQ1Cw-ug8&G$gaHnbLgxwN9FWE$Eexa6g#<pNj_2n)p0whiO-tAub9z`KM9u)GwHR|bIx{tFjWk4sknW&2W`fECA7NZa=vkU)r+Oi&BgV0aaD;A{Y$Awbppj6apD?!^;1oC`|KdpyO|ReLOUikW&ebI1A?K*Ii`lr=#0lwX{ds~o<cO&|?4l8sj|VcKQrPVmJ>uh!#?nz5>SBff0{D^F$zD|!6+>cedyyLgMNH4aUC5S|GFGj<x0h@Z7z5576d^H+O}xM)h#Hnq;?Vgao+7EfY^798%tJ1%UmMdjDLu0E)bJw?B)A1N><jEb@UVi8h*k68OpM+ZY<Jh~#DD8E5{Ky%PlynLK@1LFfPnoS9~@zCuv#i#DxWYH%}9(6Wd=uBvwYK$Kxy#mak?2@9vNxE&}1(xUgH_mfYf6Mt0ju?i0(PCfhKGijWyGCfs8pFrrJ70@Gb5_fdpukrF5_##+A?h#<~M1G{&kIJR^$sVPPbaku<c=04w6~8R<+6v(9rWgg-aq_B{zrI$?HSMnoo7Bjt=t$dPJ1!46tL1A;@|^N5joNFwfMdt@Y<P)dY2(<q;54-j{v_i{vB?ucw2D@?jkBq%9jR@p&e!pa+s!a#2rGgdc(1^w;xoe1Z3DC}|UbnLHMt)IEYb}bzAI>E+_kkPJ40$ph(C@ArdSkB5lkzjR~PekfY$5g=#B9ef6KcY7t<9eKgaIYl<VdHB<Uo84iHUAle^7%M;#EeilMgD0Wa2Y<Z1@XrG3TbQ-5w0z>7br6_tcXu7($J}xhIBZ(9<z5U4gNp~J;)$D2RH(eN<+t;n8WIO`&;&f#CEwU%KY!<NI&!3`>nx+ph$shMnoMr@`k^TxJIKpsupY)=*u=S$NP*g@rY2tkA+}&l?g-8T772T>{3g3M398%^(Q_K9k~b_$h4loX&i1~;wGpQDxc`KV1<e>#up-Hbt07C%@*>e-!1-3Jtz;8|FV5RO~sK3(juzJ-oQEH<2!)?!Lr0cZtU3Ag3MTqTMW*OZGz&Y@sN(L45QOl51}au(GXmRAYvT}>T5idQ&A<PR=BVu%1@jR+9PO7R)=^HiDEY14{Ag;aTI%D7R@W)HD{<@&*cTZm!>8nQ_&Heu_cu!Bq;U}RO=$ne=Z|2zSs`Vw9P~Eho-PgE<*iAlD)<xe7dHp$X|qc5IB4hf}F_bRjj@xOdU9CMpc+{7R)rFBb8k4PUhdX4AkgQ;~1!x2R4kukk&`dHNh-Q)!Aha($PHYxsl{Y<nke|AxY3Km>4}|(vlX68n19jY(mDtn!}vO5g{lU`^tmE;ioE!2^a!HW6~|NAZJgL6FtgTP6a(1IkUh;wTAj$%<(;Aku3A4is40dZzWjj$~6NLO@#~UMZ&^i4I=kq)VTC&{n>q0>?_9VSQEk+neZ3}%K>$yT4}*4Nc12)z&e8VdDKr3hf&5^EkrDKEGhn*+|QWcBFr?Bu329>1V-rG1B_WXU`qkKih`(w?2OFo0RYp)0SFX@%3*9AC~^q^#2y4;NEM(N2*-gjC^m%yDUd=Li0BNF004jhKmcSz9%VNX0uP3?!6&C7b{c<+x2Go(!onS}SPgKl9#{xQdr5xPc(=O2`Bj3AMs~x$=FMsXD+LWx@nnsAIUW-RCMh|VR_NZ4X27~O@bbeXd(X2vaYIh<)b$ENrO{saWkzCBePLvQ2GrF5iZ59GBLdy6oFGkqayHGm=>GMwx!~7#7V524McQ!2P~>j|AhcMzw>1mSLcu?R$PV}6BooGN>PBw8L?BBn+rGu*cM04*-%}dG@_Qy?1wby!N!A)9$`7ZGt+-6zyT2H<!H=f|fw_>qA=_Vs2=zz$iXgn8PlAGn0}?!u)z^U>)~XHl=F2KZA3M8|q99>_O(ly!J=99|z=1iZdGHw0gyb?t#wgk8?on)Ji6$hM{ocF9D3DM>DhR%8F=&FL)~g@}t#^dGK)~gnd{Q$M-*pYfmLUJJhmz2N3QR9V5bba_iemh`!DqH_OiO2LHPgZAWzauuOAi53q6=JLG%f*OXt~2d>}%eU^}GAmD03tw7O)tl@%}eaFg>J1%YLNj7sa^6>Tf?oP;Jy(u6pn>Y7gF0z#GscghSo@@%v0FBr3Slr1mObC@!E8^$&x}tQ`{W*HC{|4c^{o*YX`6sakhYP;=(3e0%-wp7em4he$Y?Ev*$Q#RQ{3E;D*qpbtt5w_;!FW7YGI6)27Jc+U^oicG<<FO_!_5d{zksaX-s+}?S~4zzA-({Y5VuF$v^1(7^8g7am4El%DYZCVOcA|3T7^fRhk<5jh468S3uI4if-vw~hetlxB<^daaTpr!Z$>XpPwHgEfL92qA>?X7<&7w{hV5??(8LhuIr2{8ilHxW~%$3|5ziC+O4LuINK6uo1gjq)dOCV+rI?tNBm02Kucj3&HK6$g1BF(}<bglkN;pdI^HKI)HFT=3(sa*)NXIsbj`h+Z1ULTMRmWfRvANBpC4Xv4Q*-*Qs!yXPt>S-Os6M-p$n9s&ayX{*E#0crHEKT0&3-=0;;$(-QZ5Fl-z)(`aj1jVTVbA7F5ubG|B6lQ0#hb59A+pQUJAY*w01W5MD+~F~dusz)qsXUUPa4BzN(6P{d99yFBvyl4BXmyh*ucBL)x#CH%b~6gLWNwb7cSW!(x1gNYOpx1S?yw%N9VZ}insPoao!f)o9$E-c^n81Y)I=ZT&aBi-lCCK@)c7G0LjZqtfNOmlI%IF6yYPVH{hH_;ugnN=>N{qkex)wpqUR%lcU*}z{wib-dS%hEKn{~O5#JU#(h_I@`9Ureef%D}y-X*DTW~x}2_vj64Sbn%;wterGM7S)ENkCMEttgaWq3aJ=rFDHD$>%UMgv;Y%DoC-26DVFrh!K3u~H)J5SSgc7Oj*=;fVnf5kzJ|?MsHSZVXiXVi-FD!kjq-+eY3XX<$D59+U*zql0N@+ANY<M~jyZbOO8vTvMa@Hu&`U;5MILx^=WXemY~du!l8@dk!?X^PnZ>?w3>Z@K5=o)MX}^>)lGNij>S;H<_b4^%~@%x*17j>te7SIeBvSelgecxNeWB`KKG?XBtzdAV(Mu9it*h{6|Hn%C+8k&h$@~+~cKo1qw4L##&D`iX+xbryh~PbOjJTzdG%Y4P@zNBfi_H6+P!FOW1W}&nsV-6ZKiCWe!2}<3dOg!&b8Hu&iK}r6QNvhVqtclzvd5_>C6lj_&}9rB!Le?aBR#Bv}zpLbp@0cBy4p9Ki}(M>6n%9c>9x$VqRcU6lwpdaYn{RYEX?z-jqvL13t-&7t$ybV1dF<gp|~bS?Ff*Qox#ydp=H<4>pMelmBtwEp#r*XuquE@EWTSU+3akL}k4?H{S!Y~v$)pCt7{b1Y%8>`lq3&?bkP$mQT_UXw*}PKgXK23_@v%MO=mgyt$_4Z_AW)=>@qr^@@P#w1%$V<|@<=*59eyta&zxZ-DxhGPt#hsvIEt7$?FJS+YFUgLdfFv<FmXE#=SfO=%#ivuk|F!-!-ax(4;2X!jfQUloj!Jt#mN^7qi&|?>8vao1wgF=M#x?#|R>F`FRi&N-}92%5jZ9=Ct265_Bj-DI=YxGHA(3n<0N}(HM1`GPEQY^!w1nOh&{I9$=)|kY)T~8oroct&>p_x9=k)es0zkyLhOC%~t;J62%hr0W>7(U-b0Xh=%enA`_6w6<SxSmNE)E_53r@pQF4iQF(0Wo!0s6D_63;$@XvG5gpk!&DFB7^ih<5=Os+dq}PH$@zps#lc)6+%QBiGXp(2S6)9Sj=cu5ECqdn|P8(qHs7h9e3z&G6)2e3Qj=_$3WmD5~Br2WQ-6XdrfZO2?JID4mh?}&XojO&P$t203wa;V|{|I5@Z@q`MzpbIj{QbDfXGLr~l6J59cV*e+H75H_qjU!3`OJE}^Djb^b+#2aAff0NOcH>H`UA0(GRoV*sT{9s>>AAyQOn*|T9LQwEcKM!^`=sPuY~K<+Brc!*HLu|~W@=^`o7#lz8AOjBIu!<FYc6fDP%GEO6S>i`bZl-{YQtKS1ixC;SxU5G7`Fs8b_ke=F#ipHkyOper;{czQB&yMQkG*xB<B<luAcd5>!)Nd4AF7jAH>?8&{yxr=vE<=dr1l=)cel?mq2*e94#Sb5PbZAAqVNYsfJLYdHv%9OkxaMlQQq{@@u<To)U1~=~fS{@V5Ctt5qw0p8{&nJB`%?IA6BVi0CqP!1;AkNSCB${OS3`O+zesyxDjGw_l#Oygz(v6g@F57G6E@lLg26@N&gQx+as!t$;f^j8G4QfVo?da>(1i+ct6X)Eia~$`Yu(J~7Qd6$^mh#sLfryf0JaqAy7C+QOV+?O39%97GgMb%)3Jv|6qQ~yCAB2_(YZcf8N-J?TIWDcY$wH8nuhL-9oigt^<JWcKkK9A3v}y?Ln(ixIbSFf43sDTk;|@eod;}`@i^2Uo~Wa=MIIf7T1!h+zeA3)j^RG{N)a9vchuM~L45e%W6YDKTts8#bD;~UCet{@&p4rlOqAi_gP#HO6lM`}3lkIVdUH}90_k%}2gIt~AYr<Qp;u75c|f2k+Y5q!Zy&M8dAo2DvmF-&%VdlPkGw@mJ(h)kfr@35yIymkGObWy1HKy}NdtLpd8!N$m!Ngoc@}3d%>snzf5xOAhFn6oJzd@a_@eE;K=MnbVFQ5N;9wLvNyGbV512Tr2*B8U|3>!#z`Fd*0(y~ME+!XKdL|^pQpu|UMb#dusNX@JSjls@FLw(dv*gLNTsP!Pfu&YbbJtiZTj4idlnw)jpli!76CZWF7gEq2RO)dLT7gZ)E6tcLfQfcN>v&Y5EH)JBENcITwJgvhJqDSq7Wvp#v;w8>j5X){Gh6FkK|nE|AJ%G`@IzM8k{TQM0Zi$0{~0nQ?iChL0h}yucFwb{(gNa5o0tf`^3S3Zw~7@s1(8uj{yb8^41Z`6{=hn&C6j79$XM>6a&SdK`qeF8N_1p5L`p&Y!4i}I%BOy%0YiRm;2FI~d225GrrAQ?LOC#Ed2=nu?C1|Y7GlnUhNQ4PNY&wSz9k-_v<{BhpI7=8Kg6Su2}4QWfjr76NnWKkxdEqc<O63zbX(y5dR8SI(+u6O;1po%>u1{uxcAqs?bbIY-AGe_XReE<#j@D&su(Qd3VXpSWfPojY^;W22K`bGaNobhn?JsHnjdf=8gz~r6qo&y?muXNoM8{jR?$1Du2KdZEc2S~syXz4f`-?+1)9612zv%{b&xx*c0$9Ih^sqzWMy3fHMAw(e&gMlQwY%0;uqRzwkMOn`i+KFlhM%D!v;Eu)PyFtovCx;>(cdFSobzUF7W8lZFUxVl<i-8%4rK?HwuN>CtDIx@aIj?)mJyb6`!Z>E?BZB5`t(TP^ZZP5yg#2#7zTqqA}rlW#7}F&{$XTkkou{3Y6XJsoUHaY(w3|S2C2$uHd{71ps}x_FJ4of2J-0-=&Q|*oPj%J5~_3ifjPJ^>>2e@kv&qo>wE{S4vqB#0!K@OaNwSfF(YGxH;jj^JuV6fk|%MPB!v5%|g)Qll@t^C!79I*1(xaVkR7kdXBPs?vIqNZ8;O7OW<;$AwX)j&a@>T7H9wUw;Zi?99Ylj_>2>ZLj5h;b99`aA$uYdpKu2y`2Omkzng+`1Vr=rOpvL0YX=R@X!P<QFnH7+I7uLCk`~R(p+b5eeG1O;8NM4%ibiGBFgGpPo}*uS<;aXYP0i60{bZnaxV8*4goy8OF+io%sBZq`yyMCn=1sJbd(O--hFFXsFrA@95TL;wfz-cQP`DE7d3YhAdTX^J=Nth-JquQv3HvNIntZ$XK+#sEqNvI`-`D*ZLqdvY(r(4@2wo7a|3x13(S2sGCrUqVL~naHk=>$o61BCXmol~T2;0T7Bwmty-v;>D!zyW7$0=Gk9uZO>94b5B$W*rDL4+)Zfk#I{y3*tW9?o^-14uEKo(gaw51=2F-9}(Oq_5?woBKd1sI%K?_=5*u+t6{j8Ed<_k#vJ-r$~_J80O>9{l%>}Y58wB^@_KbUXpEQuDgz0!poJU+_KoIyx&x6?X@E8f#C7K42ft><09@Fd3s+R;J13zE=F`Pmv*!yVhlk1HQ@&=!RMNh-pGiJ8%H2XsrtfS5_p%&OljRR6|<oK?O_u^RDz~~u5}I#w($a`?>8}#p6_0i8+IVl{spwbA26Tf;&!7(eY;n{UdKH@ckD69VB=i{IWBp<#S@=}n}kcgSR5JE(QIFE+q%1?Vfr1&Z#goPKr773f?-?Cq#43;u#Q?}v4uv43vL)wt%NTB&9LSr@J0RMj|y5><_0p4kp$x-bpwfqVkymub+78?wb4|7x3%*)=IYDG%Vd<unHib%LaNGIFQ8lGP8i{h3f7B64hiyxvN{pKYkaY@@!eU?KPLB{b*j_F5$P|P9N1zyZizf((AL#M`1EDR0HXZG9BT`(4-ZgO2f&6it1L#q05e@NNf{#e^#OYpE0?}TW}*Su%*AM$p=2S8GU?JLXhaaQm3`tQUEr$*F3N*Oz1$~u`oPsEw@rSbOMA|YBw8qZ0MP0PwFJGp=f{e<5GaZY_C8T9731wthfq99y|;-?V|u3yufN#qAH;&WR{9+YgFrr}qn1)NIvY=y)NlOtSu*6x96n#l0mEV_?WFGG2VWgw)%*-6fo@r-S2Ma)!`!Edhr31`rXx1LPlJ*y8mO^@&o@eOk?zX&<qQGdLZpm;pB!%8Ho$9CzJQk8+K2oYWqxB||0e@h2+2vo?2ZyN5D34ZJ`H6-kXA^-|D=Q2HD4B@rAgh^$ni%nqmoEHZRaV;G2mO;G6nLx$r=5=q$am5DhBA)Qt~2YduAx(s!sI6(r6`C8i>ii-XR*;fg3(5pUN(Gx7o(BYBEaZbheUmM<r<e9+~iOPy)%$A5)0W9cvwqJF*9Fu*nT4!<Pq)0iy$wjN2s1wd_v$cfsdD<bDQWtmTHo2T-*lcAB(1x1>zB-d5ky8UE(_eVYVLL?)QrgFnmxa;l7~KM)AX^wr&pL`+Zh`+@!d{wp_sz`xt2i@S{6cp~9{hJ7iU`xbTQ(m)H7au3z29%8L|l~FPpd@w<3;VDAHvGV>T+K$*~+y`-c6;vTuzH0&xfNIQ4@MHI%`O43zR+U?Hz9HCovU^V3fql3lNU}n15Nqjx_ylxq;3xnRd`PZL6hKlZ2E76@H4tW{ViMOHz~M9&07hAf8bY@T4`43MH`sW6NVy4n1ofldAw)u!w#7YDzUZ~q&iUH0q(m-+32*y=Hj5~a8xRT0v`s=&qO7VI=Zo)-fH1Zb<F*<)5~h9;i0sz_u)&JNJ4lQMjK3e8@PUq!f3g9g&z{k4dU!>~voCi_VoB);a`hSpE#H1SJA5|i4&4#iMEmxu&k%_S1T6r_Tct}B3CV8S*rQEifgxNa=@JlU8t*@y+BeI&fZto|)a%2);HC+tBb-QlS^s~T)(&nuZZ+-g*AogEmA<Cb)<%g_89?K{ea5{ky@g9Y6-EmJ5XJ1faa*x*&GXlmk8V#Z0SEWHMsF7wiZa)9U>9i02gBgQvIW*C(9}eu)~9CaYUvsN6j;ps32vYJl0=}<8$F22mlji4>Aw*!A<?-(xt|^L=_1bpF(sm6pKHh8AZFI;8L}lTVFSOMvg+U4K+P~t8Ml$qGHA+ju3rI|<yiG>QlxWFBEOX{qpv-rV+9xKwC-n*He)x(2Pr!wznd5A8p3*_QOSCRUDjgRO+Nq6PcwV9u1qIl8zxO^ii>JPvZ#i+bi$FLThXm$bb|O<u=crt!?M)wSOQGUCbK%V8EIu0{1Cw8wayJZIx5z+ZtW|64MlffV^Ba+-MF5)^Fjm8utUqJ4-iV=WZ)(5ws+U>8~{%E|D^q<I;Fcy{qMc0YxC`*ebr|`W#Wb;wiA|r25DdPzJk(PZ+eV0RR_Y0Q$f+<IO%?n($i9l;KGJfZ@&)IDv7yubv?S2c)whz<?qA*P%5xt08CjMmUJ?*=Sb}z6&ZlO*vM~RZLocP8;7>R;fD~cSpStB0F#tse=$t>Lwl_|99yPb$`HPjF%Lz9gll3;&F<HQ`HiIoTULnyU28X`$-7$4{5dJ_1I$F6YEO6ePsrs{>WDK}4NsbruG8!>(t1Daa2m8&{36-Apk|fS{cY8pe_S44cH*!BvW%icO;?t8VRL<IwvXBhpqNGoygE|M%CF&;NNM1ofVNS->H<-PW(3d8KT@#It6g8dpCH55irav?LJMCMmn|0hDgHZF;e%}6Z}4z{gK2!}lq{Yu_jZa{)c<%!eX91;&+VtwL{Bm{B&x07n=kfMrpdjSUa2)OME@t^-5TX8H#&+Wbxm7h;JtxCM*H%7SB3+l4mnSbT*c-~HS*(YrbSR8{^7bz09j`L7!IN?xkr<??8mG8u(L9tTFaxi+W=xRH~k|N!ua=zayxW~$&_N_lfGc%2_dZeH2z|_eVv7UrwL`O4=HM^);~etYP((!_nyG;n@8gt$t33lrS<8o`uGw(J?-)-$dCn4jYN1{UffyV_;`Vm!m@y^R$1d;mvFCRCM9c1uzF0?yN#Xoa2)K}CJ3{FFKQL0(Ax#*)Oxk&gt-V+HY`ymz-s_w_E>DjWeM?TMP{!x)vxE@(tMb*O`eE|jg&b6=euib0Bitg0JRpCi}3G7B4JxXR;ZA7)Ur@bL2wDLEt-dv0~YZkOGtPk;d4SL$nLx$vV2A&7?w~{jB&81GVd;quo%NvdD_)H@WF$~UPP8d6(dIF4tF8~#pj441S#0pWpo;k*k&p{ugZv2Hkm{NUQC2dZdQiR9H2lHbM1t8kwqnOUco$b@uhW)LiiPhFc$AT8Z(M$gkfsvGncU%s(4I1hV^V546#e}3N{xe;Sevx{4%YC_%0EdcfyUZh+{(0Lgzp=f|%L1HPG!Nq@N|5V><nupI<lu!JP1LUq!7+Xr-hhP@}Z~p^W2GKS*Rm`o}YslIBIcpj*7Q(6G=`&_Z44hMfq8RvO2P35M^Q&l7(gr9;U}GWTPZ2yRu?Gp9z#6;vU7>v;^x{+bKlbEdqI*MyiF7$!&5aTqNEn|`P^2t5fDS%+aZLCN?tnrz7(;W$2_t0h#1UkQ4tGX2ArPt%1@NBhY3T;!^<&m7@U<+nUb^dhGw;l>DGW1HZXp-6?ZZ;&^l6AjV_NyvgG1pncHIuH!Y$wMrBZ5#`ei>BP84}zem^5QV+F#>A>ghEKfXvjG!E9z2!M53iIMiC?lA_Ngb$Pp0<L?Q_!h&IUsHj%=AEL}>LZ_;*FO+!oi%>?rm{cRwRmveTCXz3QXq8`Vr6D)K4By6-gPDv3Mw}iZEQqWu^WNoy}$&n}t3Xr|*^6*5Ewa)cbMA1<M?FPLg(oJ-)F_fIc$h-w?17!)~euaM=@_7?`lEcKekp5;7cQFP9g<F~n8+oq}91=Eyy%b!8l_w-w?dIga)mx9e$hno4PY)GOUUJ#RGCJ!oi$LgWr+Ng9nWMW499)WbaCu1R=O#_%Nr8wb!sUmtq7c8vL!%aDZH7WPiPFWl3_8<MK?^4==UHvMJwI77BD8Q9wRBwEl1DyD=O|=iV16@~z4R-B2Z5kzzK8)FA`J-JqwaQuBEO}S1}I}SZ?)J(thj5P;z0xcd-x}RE=ocW$>l2G^`vyiJJCQvGEn?U;Ee&Ei~j$t>9lM!OJWEJTlla!N|>K-9%d+moWrv=F&ZERRs$bTQG$CC*=jV)G(en7=++}>U|0AXVO~+lRvDl+f2lTTr!N|jeu1@GAI3Kl1g@AumqKs|kqs!_9+JzeJH_p#F}uMqVEr!?0?;m#ugNfZwMB(q4sV$H1*@n8@8dW`l_{q)S87FV{~ildC5>gOVg{&S-=;P;s|7s)>9}Z7Mqp=77Nt~!ryAurMa7y{Odz?yF|qRE$P}Rkpxl|%RWDk5Ye8@&MQADj16IMqZz}Y6{<=|8owcF0Z=E4LLlhj6L-b?P97*%>bWnbmcnJ=ODqK_~z=CS%+=ED*oYyXQOSmk0ont4E=(Zt`>uW*=6isjuZegy+L|o7$WE+j}3b~??Jy5ld1z#BR{~wOP<)FZTTZ4cBLr{;P4hZ#UoUM3?`I4EP0iZqyalj=$l!LnQk!VdQnG~jDG{&mzd8<x<58u28JO}f6WwON-AMh0-r^BdO7Lu)Z$_FJqj)q)XPcXTH4^&inBHYxYTLF0S8R`gJgf|(b?$XKqd5qNt)>GnFQIzhXe^j*3y-%*urlDQMxfzxauZBB%ql~J%Ac<<nO<Mqf5{dR=IZ0wN<4@*fhCtJS`cp@5)JoJucz(9_Cm?)s-@YZQ&~$ALqB?WPNUVQWTfrhMY7YJvU5LvHH}TYgEBIM6iHb`+gmi{j;ibnX-~(_}+!aHOk?+8m`yacH{gF>X_Vqq|CTSON{<$k%3|MZIyuns}*i~q-0w)2f3SK=b)Z*7J6nU(M6e$M^B@0!<Sk_qg(IKzGPvkM6vE=Gda#n(7fJ=W}P)F5lp;;p%)(b$b#D`=9NdX|X%Nhcai3JZs>kcsqRe)Wpe9Woo+HIw*p^`MDx^gu*a!CtLWcB3P_dTeTj(@7Dy9IPOp+8vb5VQ<Lj`W0}R*&vEGT~tu4-^6v6zMNKfT4q?C1M55<pxbY73JddnJw%?SV)`?KcW6DK!)uC!0{qB=tOW?t&)t;tk`7ey$2mtHWp~IlQSzfJS>nF=*Ed+*QPH3_t$Ia2=R<V!)3!v*EfUA^TJsh!>KoDehtQk^(_DpPx0<^@Hj1q^uU(zA2GGP00VH9UN0O*o|kQOH$|lpLDO)(d4dFZ737+343H{dSHKi2_|ss*n$4`Lc*X*fi)DTaUdSU!>k8WW?`jaX1!8hw-m3`>Xz`1*lzWYH`eQT`SwHcB4{of(UuBluQCT)xhWe?>Y{j5GEj#8ry_ZW8Bt;QiADb-UbXKygl5`p*gy}~9e0aAvn%oHSQoFb;m~$?-d>cT<UK->Qfk&|7$903e_*tBTEFCBB^;hv$;N6)CDF!@00A|=qARv_+p;kfa<JT$}3^p+eG%L&Q-n27$FKyg100RWp3PS)w06+kLL8d7ywXwc+$KwD2qzYvs$r^^gm1-$>QYAE-7>2u$JLD6~ZuFC-HNvi|OpyfFpI2U5X}mH{ua)}KTK#Wz`T-WRoDoC4DI@=*+yDTZ!Ui2N`UQ@Yp{jVN&6=lUkkg^8jneOAI{B&7epWCa5DkQ3p(Qj;(<;r)RnEOCdN>eiQ9gG_+4i3uTeum|!kq=f;O=QCO<QkMJ<Z!ked6Sb@cE?=tAEaOhnM)K3_bKXo2lQ|)1icIaZH)ru&W;h^t;0WOz0h6-JdaYL;=DCy>6RarE7clg4=d&2Ldx&gpUqi`m45Q+m5yClr8^nl(GAzJC%t^Fi|<(4sHyBp{OF=m`!uC7=$8G5@bmZBZN3hr5@6NKuuE^CXHdl5Mx9F84(!~1xX4DlE$(J8V;TCl0YJ>Qi`2)4u*x1{w^cwagllPHGo)VC8B;0nN4<$b-|`LI5bd$JWGPIF#HB5*n|h*;bSqczCEy2dm3fHppld^|2;nV7^(PPwqrkp8a!Y`+Kb)xlx$Ihl>i>~&lVQw$U#}2;nao+2l(kVNrdRK1ZR=33<G%!A-=_<Iy_+6aHu!&=@vnszK68iHPLh?Gv<f?j@ZIo*gA|8yqEgg{a&bR{kaFMNTo45p8h(bk)nWUcvMP&c%P3TCngpz(RF%;tn~`2HYfVnZ1hZ~t%0YT-A-}Z2SYfp&$WU|4V}1wSwS$gMDrl9OXl4!!qN}#a<|#^3JL@S?Ev$?Ff9R;l)M?}Y;gQb4*XI<zp$#&*9YCiV%X_2DXJvjR>(705BmB~I4sQFQX8KqQg6$HYXv9g$(J{&ZWtM{7kvQTNRJoMs)!mhZ6j3%)<6aO<Jjuyn&gqKfvcTHQUDUzTG_0tg&z<gA+$_+xfT!4t#nKSM#ZmYz0x%49`O@6yiI9{uE#pQ20p>8T@6HNN_9ZKU7ie$7C71S`8CrruY3@PxABRXgR><9;38w^T7cg^hI+&~LEgtwBDoJ;sm=S7^sDeuHT^g!Hx?u^XEtQi6$LCaH4C0Vg%~S!dx`53FX)^rl;OunO=s4BWR0LP(mPG=yn>rBtTeoWB}rof;Z^qVJ)AyZkP_=mZ81#2&(KswU6AI#G%5XUMT-51*jz#Ak^@X6+$!oyx-iQ_-~NpwOkr`L$Rw-yBr=c}E0&O-T{St_Yg(OrR^m}`ffWe>R=WHFkWPt`DTLQCR58DSDhK%KX<Lh6$U!YStP0WKcIwI*{TkGi;AOF_a7Xb)=B45vsK{vxM}m#5DQ*Prg-a>bhaVImlO`-73a!j@Fysi0JJT89y@$b$m#PP7s{H^8;(_NG*cxBP1sy?P#XDh(J`kK`jeUoYoPwOg3;=tP@CU25(qQ_1Bk^hmp%jv%K82eDOj$8_w)-=p0Zo#|GN&P<(SA1%Mz!LT8Lg3wBgldS7Et<*++G{a3*#d3>B3V_1fqj4*V4hylp{VwzBm?OhI0b76@&$3gkak>)-au4RS_FU56(CD2>FUgJJBF2d;w+A3c~c7y^kggNqn3B?Ev(aJpa;PgM7qT0hkel+&cSPpk!?M)M^w0`o43JA!G3XbqJNFFzEqb5dj11F6`S%0aOamPEL9wvZ{;3p_SIc!Bgpyux9HW!;xkSNl{0k7SsHIJt>u>3N`~d!|v%BR0$YQwa;+iUP}}+rsBcxRrd^Ki|~C+kld^EHQmeA4O3kS8)2Ur@-!ieO0>z@Z65o2ig7v^jZB_zd1$Iie%+I4k}aFyWMm;deCCE&lJ4L{2+xOE1+tzT@7O}@qh|y1A>zMmF1j7tVby;1RznBJi#j41wRB;TpoU14bUXcF254*5A3<Zkw=C~?v<qq!%8IPNHh5lHW_TlE$xLw+=Q!h|?udFco&0VRp<e<>;7ezId_4s#x<pd1Gt&M;V}s)l$g7StxKPMvADrqZohQFzvI?;<>#}i^TZRq+LV*qoXx%yun;!uSF^w;|&PN-R@CG!mGzPVGY*AM3t3Vyt6v?B=^XVOB{gPfbRwK;HW@oxUF>CrXI3{sGx3yio@ulTXa{S-8q<M7zB=nv9$k*aI<=mvWkR6i=XI7g`aT4gV4``FwHs+ac>a~=7#LVGsE$Z6NWi{H1{rBY&7$~>zLDu%iM#^uTwwlIdZir$sC-%~{Mxo7Pg0_M~H_CK-Wh8;GS%?~<HQ=%;`BK&9uW0xUop%jQ!gXFLY0E&(WK)ZKCR+rZlZO%+eLU()ZmPz@gl0#yspDXCmV7|q`0Ms$;Eq6A2B5>9Dh?cjfQPdV8MFs-LcD;!WeL5s?lv*!IRHhg2-)8i){X+SnUVD6VeviNtfj^0iJpm6wq;DM<z8M*<*f5+0NL^H+n^9lzVr=K7#i<^n3?^>U45a8U+woJpiL_*!^Z^D5NQBRp1z7!?M_HK{RVZmCcANRboO0A6m^yKk(~@RMi%?Drxu%Z>+Zvi8UVHa`E-fn3dMl+kp8`nJnwR`A)P1JAoE)K<3_`s4Y`{IaPNWH=P|CNM&GGv{}N9TiL2u(2m4{rFV7!CZ3oGrp=SVB&OJ=N`bZH%BzXY#GK?eum2)`aB;gSa;}M7C;m(0)8X5<*DJdz*TZ*mp5BUF6=@0^i0C@m`0J!O#yQXPC77i5ZtV&iaG`$s+R#4Hz12lCGfMGC)Nl9|nuv>fn_C!Z*jd3c_)|50-+>vYmYON(hE5t+bT$a-LUAf|+5#ni#@6W2Z8J({J26Gh?bMDN#6#R3qt>;ecl3DB$P;sFwM$Ocy9sN5SJ9;SIPegK!md>Z?g?t`P(-iFpm4}`-o~5g@)<K6Mt!gt|y4jqb`M@vrBevx3y4ak%A+%=J;26<Z3mLMs_r^||5qvv0WNqq-y4c;Ht!o+=#4RJu+c+}kBl4>@<!$)*`Dyw6`j{!Dr}sHJ_93GlE??ce?!|kb<I|rm1{@COTB<G^=8XdB+D)mGyeSJ-5l+}9>;<`IGy2j%4O>&Yky+O}F~VlijJ9Q8^;HFggq9HE(KSt-MqP<NlO+m<pVY^!jflVBB>a+l*Ja5j*sRT$pSk^)ogPZAde<T+we8KVyt)WT1E%C*I7nDHNPwWgaFB?o@H9{`O>1#x0w@u*XVXFstKGAzYI!^xEFvkWpo(p(l`JuAL(uG@&9upIR?fD({+!XZgEf=V2q+5Gpo}P=U2Hw(^VdC>{!rE5S$C}nv%*v(Q36yW41d{(D@IfTaRMsVV$NoiInt6!GSSKmu&Vxt<>K;HeU(igAD77-1$jg(sl$adpU)B+Sj}rKh$K@LRXc@3sADSA(xd|eau6I8k4nUGp-hl61jE*Q;}G(q*(eSo5r#7e5k(Lo3XPD6h$czW0p&l-zGGEVC&fWXF#sjFDt=0D<H(p<{g3bsPS?1G?!T6=tn@Av1ckB|+2TMXO8R@6@S_v}6-(5CAaDkC36mVA*ujG4@!xe3x-8l|`qn*@`&P8J@BJ1FeXql%L-%%)-3-H`NKu+n7<mY56F^LLZdd#&t>*E(v`l6>LGZ4C!9tG;$tImt6#7A7y+Hn9l&!rdGdNw_)s$)H5#bEy(D0A}Z2v%A;M8zACk8_1?MORrZWe_l?SGa4b2H9g+pwo2-91r!dE_9WBnI?hk}6ut56#qfWYMl5`zIa3g@-B`DtNBBWS*kfEPC)m*1g<d4s%3|jId{)GcgsNW3Q@ikU7*gu=%ZCryc}xczfqqU}k8@kN}HAPX*Ml1Nf(S9<n?+f55n$=kz>a5TWwQ!<MKhtD4v^j*LSCLGqE=Q2a9Kxb<BpTT15qV<z%%v{6YPy60k&GGIn`Y!Rs{iN{LKbtLtK%7PWB;#W_lLP!CaE~OGC7|TQ_I8ghVeH?kKqTN-DK%$)i_QW<#mQXb-^|MZqzgE*siz*IqoQ<5h@j$Cf_WE&#gUvkk>p6hT;tR{YY=AA&2VowANgrq`*|7qAH8&@$bf=08y!3&eQ|qHDn$2L-PTmbvYO3LdFh}ST3w8E~ns{kZG4>a@b*v2sG`wJMJr!&s?#&Y|tJXM%<N(isv8;GBjy-YBry={|HFJ;}-?9W((_-xqzRm&Rzs)pgK$`R|PItfu*&zO*CvNux_}D#zkoO$@!=^p(tETFos^iMEkCcM?VPiBbbC<Uu=DWlI-)<R%TeG0zJkkHwzlOL?rE9=x4X`-u+d`LkN>)o=!WbQpBDH^C#D-Ux;1uPpU5}xvb){^J54XId6O7`e#fEr#&)rjzjb5E0^w5U78Kor#HC!3q*phE&I<9wuMU&e+<qmjxOz#L)^~;~Z7rG|6_rOD%f}#J{c>`Rahe2j=`2S@wlc1X_A6)P}JTQq7A`!d$aVzsScmYFyXF$Rd6V#zl0iSh6R4`yjLhN$jS<J2BpZ_A#l$ih7RP4B`aZh0y1*P0SwzIxVc5XqjK)YS>O`;ogZL$~TLM@3|PCyTYW&A01#*QPB?K#Pni}mA$ylE5SEIG3=0j!t^#AQ6uoq!-K7cu|A+Zn0vIKejV;Z0!9@6IEIJGQa~zDDsrYzT1rEkwQ{%Xz{D9WtOpm5Q-g;8>!ew!IG0CBwnxK5u)9@by>RQVCETJ%X2^&yd-|PYc<^yJtRLme~IdMU+Ol&WM4mEcfPK|02J+?GpCaXUB05dQ>9zD{FrjraW=#PWaW_T+L)tQi=_|P$_&(%w^g4KLfCIZB0Q;;qv*x*=0qVIPF831%<Wjy$}n?qa!1)Wv|?%4d;3)0>_`3sBn#re?pL`3=@|ZpIp*#t^9*?+dIZxGjeMVH7^G}hqT44RhHn!0wIGib?$Zp*AepSn#P?(3@X}N>-06UptgW_*VNDv%mWw7SwmU;H&UrEgQfTo)vTiy_<1a=Kp#H|s<z3e>~9jsw7c<G)=q*ruB-kt;(2k;KCuV_;`E+oHZ(#cB~86Fy(@}r3~F9UxZo_eoT1~%E&~eb&GyAM4wS9<`)8eRzi*hGSRDFHbiRmT%|{icZ|KzK{FLycKS3LXIk1&g!y&Xvi$8-ROSlnWQg}scz*HH1mX#)}&YwgmaMax4pogO1{adWk+K<M!t1GT*>Wy;;RtNwMS^>#<gq=kM9ztN?VOB8<N~`v+XV4T5tE(42I!M>R`AnL>Se^@*QP5qUdH83to*2S*bvNe72=oaO0iKBht1!fPx*FR;W9VPdR=FaUR6cx)I-4+`l5)zk%vg5v+V6=uzxa=2+eDESXy4y7fUWB^oKX#T6UW4cycBb#GE#eM(#b&_nBd~?E_%=-kDuJsjbQAg8Xz8^6PXu$ZEAeM!qo@$x9;Kx{K`hAq)l7@23(p!(3}-(*WLy4(hUxH&2@VubdZeyWU=+%oBAA7C!(ZJH??Jj1-^$EcXLgeGubum{6z`PkXLQo_0QA+>$Lg@c$4yDsa_^+cO)8w_E5NformNwC8!mq1d+|)JpaM^EFker;ZFw-cBoL20nq%&p?n-X4NfJI<$XI(@Gzigvl^p(CzV4CpEYb4Ob<GcBu58pSqM;cw+Le=we^7XT&LIdr$^?MV3Go`8P-gS6{G~oX(&)neVQ^a)}qn5J6AkO2Wciy%LG$LO%~)UfI!|O@#<}Oo;d@|0dEVyf*7;B|5diuLO#l7O7Dx;z#fh=T=bpzIO2wry&sWfg6DLZVpHSfVR<1Pf-BGTytb{do`0gtkV=59LCq9NG}xY`e$D9y!hwY;^k}|>FS3)vI$VZ}cLr4gdxt0rLD%}t#Pz<1D$IZYBP6LAJJUr!yIOx8WyHCn;{-Wa_X=?V8!By%n{)}u39@}_`k_q_I<le%QC5y!RHYr?H-qspN+{)&Ne_;|k?6Dpt1t|@*Hzxp2eK#dwt>=&nv<Xg8=5=11J8XHc-m?f{t-96;n}c%Q&d|`ZG(_*S8QDg6fNMps~T?}gT#k}bB}ea1h%jp;Z-?F8-PY)E^g<&H3J6J@u7SUIn_;+0NExT(z$n6v~GU^_(QYlr3as0Jc7B8Bs}~W50PRr<2*q*g}Z8v9Qieb9=Eh1uv;}gjr?IM5k{nfRw~+t*qNcJm2_bc((Iomz7WQGuIQQ<;f~@TY4wn2c0;<_>^?pazs4GbWW(@%s~?+oTwuKpLky4Fe{<-e$l{?Ub*MDiFy#s0l#!YsFhjtDT?Y4IS_MiTKbJRVXoD3p7eh9hzKfK%B;P|DdddRhU=+?MG|i=K5Em1nTs~Yz7&}%HH&{bYuL(CVn7M@2kwcJq+{+M5!%YG<J%Cs7@D##!UUFsi%3#|rLhu%(C;(CgY^fCXnZ!cFsK6{ZP*?<H(x;i68)aBa)I8-svx@WuL<rg0T-s?%=FZt03C<Z(?*s5vd!CgCzIi7=UjO_8SR-M7yaJH$mx$Cj-`zTIEq9Zd|G<UWijySc^<UKSpH$f?y9n?ftp9r)TA;6IQ%q$#v>_DIEl`a<b+LiV>n;QwjYAF=#By5k@u!2#Me~hzJwTI*5Y)Y;z0ANUDu}Gz*y_72DzM`%`lX-tNYzjb^@Xu&Z*75xxy51SJ#q*RiHW_bIT;*-rAx}PROUaGY*g|zC9W+<KG7Hi6u4$yb_%W%0UbFa<XpJ|JIRMxH2N!6A2>`eR+PBP<E;!RL+VSAuFN->%#>cZ@CCFR+U7%#YWxtRLSv?>Ezla&<+cqX(S$PpU&E88tPZCu9ZfWfNF5KWPq{6`z2ef5_M`)7W|Ue@#$Ica2XukT8@Ehzm9fxStYlVUwR942GnC!5$V@2Wt$#hXDRb{bPK9#E86j@LCcQtS&zW||r5D>Vr$v#E5G?bm6Mc<V34!u!`;gH177q(gy&>6mM|DF^MFWV=2w3b-+g`eKeL*Axb~PygRFK1&Zpox3*b1%X^n)+j-^n-mSXkB>v5cLUVzvD_;^Edk7INu=t~Ny@_8yGP{#!g$ivWu;q2sl%>1EPl+KuxSWt3woi~`NL0rr_yl$_2p>Zl2rd~hj6s9+SDfTTTIwsF;hKLQzu(uqA)o(rI2w_x=HGra~T)SfC~=Ue|q0(46jnPCBDu6`*81gkHLYK_qk<?*o<5!eFGvfF~O?=bTuZ5qT;{|I{Lx76%CjfZF{utX5UQ_71J0p1Ut0{b|q`Yd)iTM!rhc@BUT@duHTS~;m#i1o@}kI4g6aR>q3G9hrAW<XN7KnfTg2$1e{sH&>nWCrRKZ525YV9=y0=rf`Su9sgK*(vJ?oVI6fK!tGGw#u<C_Tly9q@}2!vXLH!2tHL|BO;Zy>}|eJ!rJ@pI|8=GFu%{*&cli^rGJY9rg-`rk(i$3t3&KCnc*VD<0#93B~}`ub56`oda{inj#7Ph33X|uytrfT(G?Y$@$F1D55o{tY`bnsaEZD|2%fxqZNBP4rZmb;7dUA}$nEBvI=f+@ob{0oWk1^NTobi6!M3@@6_`rfMF1qul^v`GIE9v@NTk9By~`7hI|SlY7DM2rAYmS;;uqW;;RW#&vf`BERRFUWiGI6@q;outUA3O}@f7s<v_?z}7tGmu6MoBu?HG_8%8J#pDp*I08vx}57f{0k?E)dl2ei1a@hpy#nzJmZk^PmMM_4v2+yN?yoER;@u!<W1ODH|R%w0Rrn|+;g7iT~29uo5!5-UP0d#5Bz39+!bWw%XHAh>P@ZUK`4h5?j}4Bp+17H4r1c9IEesH#P0!djfM7Dx9)5U7}Vkib9$SA3vmVr!r%00AQm(5f3EWiP!{mCSRopFPKOc21B;Lx2ep6;EXg($4FK^~Vm&+#L*6QP-dUxr@*_4A@7;_@s9F-X}Q6=o0+r59PtApuE&CK@jV;g*`C30(efw!KvAEtix#bwRo<o^+2r&+}pUS0>V}pCFpZ5b@-&cWZvH=giyxFbn=9eHphRSvZW{AdjL`3fWsH1B>%zbK4*OTkxqZwk4i3oK8@0g^2wI^d%_u~lu)*}+7cS$KTG(&e_w(x!3q0clo{wApHl=66AIk9<;(d0=A-Y>;h)EL@%?+85=+>#8x$K+df2kRrFM>w`nM!K^am7Z{Q2MhW<QlYO6vU{?Vge(J<3TXjc`Kf5c<9I?*F2c9F<af@h7B`I~#}6dyl@Skl^4D<4d!<XGbb00SFgg52xg=L%EB0@S!Am%`<wQ2!>_US}co-uv&JhOd@$s%P0;7wTv6*d1DLS;8T>DTo+&UvaAOsp(cyE6{8{-lSwvd?LTUazhRSQI;k?%Qx^t!s)qRy6jhpug+{{_&7@(bAQDHR6R&knq^DohP2pflhc`2=rfJx!mZmdN&9c3wW0-|!8g|K`p;0xk%8^GC6PRfNKnHuv$i&2i1%frk6juqeNAHufWG=o$Se7wnUD1`{y{4;0GS*}@4BWC}7h{&i536C0)d1A$kt71aKuLN|i(xRvJQW>}Aec@wce*3$@TB6=skj2D;C8SYpj84wV#ZoP0mK7}@zp&iTt%u4iw)_Zta0Q|7>$z=-F4mI;&UAb%mFVOq6xr$%UW87hmKSmSOjsnP%sYj2-w(_9UQO&5bE`bI78mpkZVth4@FOvu|YAqmha$(D`@K@V%J@@ZaRar;D;El8;yNeVJ`NltH9!%6@zu~Kq3@4umGY#N38%LKHkY)2QY+0vKA^hPIEXA4(CB#$zD+^<ylu%JP%4(te8eqD~qLWz<{A&bxS=?VtFiyCLysK>|ASe=jIoAKVZuwpJXJnSfFDtPviD94eMTyPQNEbYE!S=vZHP`7j?t&z>kv4?|#{-oCj^#r2-)(R9`@dvTiCD)uGmH{B~;UJ8g($C>h>u?ksDW{;2&K!x9Q(5vOJr<~(HSFc4-jbs-BcBXy#}Td8<#*QT^$Fvx67CXno+JC(Pk{x(UmMf-SB20rNC1RvhXw$;?Hy~uR6jB^)CAD)f7v<n5@zcxh+U%Q}(N_0hZ;+Di6GUm>G;h1ps=-O%Qx@uKb*Y-yUR7q;&n0rXzbFG~YR$W3^?e}dT*=nX`s^>ysN{ylj@-(brtT$s|9A#`#k*F1ZB3}N+F2Va?SxQ3j{OCQ)JQFp?Q5;I*QLk$sEE1m8tk&jm?Vwl+3g(UGQ?v`LMeVAH*r&COqN1%eqGG`U1q#zr@Ld;#?-2o@B7)=AGej_V6+u8?fkHDwU<4iRbi8L;Hpw*3<hib%0UN7BQ6TNPSWt^>^{`K7d2C$RKnf+oc~N3azgIDjyFi|XEZelkSmkI$^?$NxK$!-_snTzNF!%h3jBM5>&PH8+Ko6gKVMx%V?x6a}$arMbj=J+<;lo}oHlt{FL+aVav5`+LRqI6k@;sB1Y`WvcGH*+5AG?k4O^`<RY2F|-P7h6be|^~+^axMK&|^;}lUe3RnR+ClbK@30d{5-+fpk;eey>r<*o?}#%caW5RxyH2Sgl;RlDv}ajILF7Hh<n_`1pM)P4A_QG;9wPJ>awuLSWs<<Fq4emDS?3ZMqqqdt~|3gLuAswKLh8DhuKd9c`~c>QJ=tpJ_43{kWy*Jl}hp+9Pk(l(O|hZ`g&5`cVj%ddsOP)*ytwo3{73JC++)R&T#Qu$IAUn01LPotv{yk073s+rxG;SMTce(dCh|?Vd8?M@ND(JVY8a4^<7u5$L%l8>|u59eMJw7jeg?9F+#BG&q?$69Cgd030F^iX#$nJRVL$AdS;K)Io?7&I|^M<g{QkVkt;M&H!f&6o3E>gaHBo-qfWL)+W@rZF@sZ;RT!fyXC;pbM_vo-g~p@0b>rx!AE-r#f^f}@`V^bjaoHm6gOV<zT0Q$lESQb*{nn%a+32U#Y5sA;<8jO%LppPWZ=w_`-TNq(x*>CQ?xvson%*42Kkp$&+3a9&@No%xD1otn<)|l(dVy5P>O!+x=WMdo1$c-!7-tzdL<&JW&e@lExfXT`C9{Fux+@OiI8BS<NYRXDT2j1nz6kHo#Sz6L*s~Qt0OA5;r(VtXe!b1H4-!1C=tQI(Zo9v73><3E>#D>F~(1pt7uO<3@zMkoYm0qGtYF4oQuF#yIfoLb3Rm#R}i2sl4uu=y>|puX~i@8GM*)}UI5BapgIXu51vZ@xCt?yu>jj+mzH(@D6}~2CWZtBFXx`9>f+D%5K#u>xc^8WE>&+)a)youJHy!Cfj0KROIFCLF!sH9d)M)nCkL?NY%2R<M1RTCJ%EDY82!XJ{NACEQa5XS_}6gVZTySceYSJ?iLrdL*Hi+>QCg%7C4Vy~AY;;InvS414<%b3oe(6CCL0nWU4I|q8PXg-h^1u6E7u`nJH0(TUD*$E?tPM}gqUf57{$m5dY-8AzJO}^bsg~xnJ`O80Ynu7-@rEXuOe{PhnZn|@`fxfbnFTj;hh|f{MF}0EG*3C@f<cS?SPM!8mfe;;ad)3WS(hNDuWzVYk7qX%<J|7g77a4<8Pstw|$W($66g0CONGR;k0Z&tHXjgVqZC6oI!Q778ze4hcZSzMs-+KhP*oLgqW@lsl;PqlGNdspu#E$SXZmVz`8noI>2d>W}qi}%cV$Q#`vFVc6gUWxdU5|J7k9^^r^!=uj_FA#tuJKR&;u+u-mtx5S#vd^&sZZxD5HAwxm=e2I%`XtVDAT1Y!k}y063?5Qn2(y(Q*JqA}r<-~u#&NmZN47!87}1X7AyiMUMp?HeG-bXQh_E~!(1$$_I;QQRKH4w93ylro8?i9_K;!W%D7d7M~GD!{dD!u9WzmVnSc($hb_Ei1N8BV_|sHtH(J1!oll!lE@Q(@qd3fZc|<uajxOfpxo3SQ&`{76y^05)>2rG8$Avd`MESJE3x>xQah#|48LVciC$Co1n|B7i`5Lj3YX>^;!X#8{ENMC%Q&TFJQ|hwz%_4bZ#iTZAYM2?ma1+k*#uk0;=FnP5>n1+aG#xLOEDh*h`~<ns7CKAUoF=pLkO@Jlx24GpeyNGLsNb$7+o6lY6Hzy#^^wkV?dYpp)wVdCJ0JRBNxlohh7q&1yT}w-ksKIdw(R9Wb{@*h<zk4oXNLHAbHN?@IiaLhXANnOi(mL>U*P)z{V_%?;xm6BXjO@Mx#ujMfipD#xrqNt&do`!fgw?zoMVDls3*ANue&mwulR;Po*?R!3x8Liq(%^!hB{$<x5ps(;FLavkSuAtd;}We-zjY6p1PC9K+>Hez}y;KQlCS6UksHb(d)>A4L8J1hhh*;nXPw#C{E#OdbUt`_W>_IJ!1ezZ0FIESdX$jtJ4#xN!@%Bf$d9Hu7u-Ut_L$t&2)h&v`I%kcD<R@|m0q(s^*KrpdJ+JhWQ?Pry?<N@pl)d9UW!n*!bVM9G4Y`I53xMFik(tr-zP_r7*S1<LW?2z9XGbLlV)J2Igaq?{4l3|PuDVYEhuniO<x6r)d7M8aKO;0c_PBw=ltGHlGSNJ&a@_EAD>dNcz!U8h?HmX4g1NWF6zU*04g9+H85==8JlNe6;ef1BS3X1!8Spq-0ASz*h2?4NKCO#^y;N_bfv)`!r6v5Ec5JX8j+S(_ntaW;y3@li3ekt8JQ1TsnCViT<l=vxr<uo4CD+$_m1gt3vxuv5)*3^3Omjkskn+OD08b-iJicA$xVIeP@WX;UYVDU~zeE+<V*7?qwE{mcu-ePd@Fd<E*hpb^ZX&1^CJV_?r8D^s@NroO{;IF(yx#bNNBK0n7bjMXAtQx)9BCU5{^osmy?%<gqr(K~b0l~hodsnYuY`(lrsI6nkxfF@+F)-Q1OJ<6&QL#9vyfLSv<moX+0GTevFdq?27)6hwuRcJo4*3x~!<!cmlCm7y^V-le+-v__JS<i{XIjBy<4mo9@XZ}mDu@n%+Ks@cdHt>INou_!9w$!&{1Q<{q-R}cX+UjJOYu1`gj)u7LcV>iR?`QP)q9k1N9zGL<QDWL<0`S!)`ig{03FT!kzg`{&LJ~mlg4BS1VBb9M*2`oRErlM54SO+l6$2pWSBtH0Hk0(c&q+&ClD#QBQdqlKf51Py)u?$KWFZfghJC{xKH0?7z>VPq4X36vEy+$lip+B8U1r({X3qhYD~VesM(GjrswLQlybNg63!mq+=Sa720I1?ZB1L5q5bBmuoUi~fpl%Sp~$c|Uz`Z_UaMUr#jj49yfMW5vw!Dj=EJclRXR2+dX2+sV|2NmuY@zpWJMwY#_1)O<1wIQ#nW6W>TgX=b0O$3WWkpLB0u6h4UJqs$_osO_`8`7aEuft_c}L)SG%pv{{_Q|FV>rnpDP$!(bx!I4F0a`6|fy`M?E&(=)=aQwU4h;KU?)~fWS_Fiq`5=E-zO=t{3XO66N=1W<fdj{7v`YBE3yHZjk+$?l8fJZYe)NNtW9H*=Zx{Neyx12<ECF{1eZ1z)8l!W^X0fg*glq_wwKpG9!uL@aGeZpv(roEAo26*JbPvdoPA*ImvFtY_4}@k7tQ_go3F8i^2V+-)a4S!RE7ACdY;$w+ZjW1v#1?B6`}~+>AwJDZ+Q;s-`V}&*HG&_&x+-s)_)bzdW=CHMVqCC$*%qLGwiO|4mhR!}8KrY5f0F#DI&+jPKGLQLEiaU$ZGvH~bG^Z&2%w+MOrdI|d&_O<KntK+q*i0(Q2Sh*VhihCp{Bke_yL_?mI6A)%!RBz6NVXMa!;;vOt_UFeaN0P(IyP7z9@OF12gtXGJ${0!H4xsap27S#fE*%3;c9Ze<4$~-ktol|pB*ENUZt-Ih{ui*j+^+9W|o`2LN4%Irb7K5&~`Jc}uw+!+P<04<wEjt}AL|qW3y^B$cvkyP_w=3M*8ox|H6JJNO`m<SbY_+@4Ch=1;&<9J!%+nC|iqBLqN$G{_Wkelu2F$645hkF=87i16VuJt)L$CN#N#ZjamF?@MVfWZMB><M1w*`4=jameHmrEj8Qle1n+_uBw+8C9RZ?RSF8O~UV#+!@&xr}Te6s)|%6rjb=iO8}$bsV5(nb?}dunysGyvxKEqiG;4L|zJ2ef{M`v8=vJ_<2Y60wNgCvSreeZR}(39J<thZ{lV3Oh1|geFLq<K4`ajsB7SwrpcS^CNK*L<dI2&B77V_ri=u2A5}f)u+=GxT`x*?Nj4B|LFe=(E02T2kj&(BJ<|FvkIFPamUVGg?NzEk57`HI^!zcB&=Ol!YoS0-U;H$nQIv+Ii7*|#8Bp1VcYr>VaOjC|W3SGK`G#d)`#kY(eHJ6@K_qLNni{p<s$vz7)F)+(A~h9iz$ePp!ZZxeXVk}SHKo-Z<8fPjRXsU%?lX9BQ(m1MLVm<!I(H#3DL!jU+A*yBN~I%ByYpz`<gO;TB@bG_45mWvBS$Jb)&(@}I)feOmjGU#oIm(PW{MtJqCv;G7cpW?RycoJ?cN_L5S^+gx3l3oRgQXMP}|`!w+WK@6*&*zWx8+vC44kgQR779yaMHsv0aoX^`?1}cvA3_N`)eqx?uHB8tIQjKJB@yPKV{q$@L5;sFCa#RO9h%%(5bS3<K>@hv;8oGvC>0PN^aL`9CW5N62Oh`zMAyy+nZ%OUB~El0ahc8Mk|OAu?3bS@<Wk{srts#w9Djg4PaGpRMHbdO%)}l)Qd+<@feHaS31H&7pqPmdhmSzrwsia&SN)R`aflNV2MZCr(dBWC5pRGBhv@bLl>Uipv7@;H195t^{e*cj#W?v95Y;QhY@xGpu5Tgm`+U62?T8oATtmq1H*3ru~#w`zVikK7~D5L~)B<;Zh@NM3!wD3uKG3M$^Nf%4F)k>MnGTp+lu`G_zk>a<f$@xJS5V59T7RM{p>yw*irCQ^sfJdM;)APQ9ZYgR7Lsg)L98M3%8Hn=W4E^u5RgijN{dQf-1-t9(T<GWy0}5UGir0_Zzl(!+K{Z?23%%z|t{=}PWXP0sQZSJ%V0pf4Mx*yroPFutL2&gDrHNXbsUte-DG5XivAt<$p9)Sc~%60DkOcRcd$WewBE>D3at_~G(8`u!E_nc*?fWsN&j9#8~*D{J_Rq%ocsoBzXtbVx1#0U|v+XsYd*(mG}HELI<9BdapwKZClETmp1>@7l`mc1Z#V$;_3zpX|bTMH<niyBIxh3GHRL?{GeYvf(rcNu^OZQ&RvcaKu3;B<$Ew-bPQzX}<@^E^#2J0bO|NV(`pM>d-FIB?BRNZJTDjk^fz<4rfcCfoBP6%=%hV7>8m>CO%ti=W;(N5U-!FO`uaXs{~My#u!vJXFAbh@RSE8NNlOaWk|a%I9bIlElQX(ZjIEqI#=jHHMIZla&UGuNsp{;;!nD3Gs%5P<!tX3kar`QJciayAW6(@+J$FvFIv3zBn)5%!$Z&qeJ0kGv@#s@)C9njo^KEe0Y*?r+YY<QRjSe#SLFZJ{2jJUAb*6hhA|Hg_boTeLe>;1aB^|<VP@X0`q37ZQ>-Zr&P9V7*as&S^{m&|XOq&_HmziRWr|a;{KoSV$t2A~BynRFQ^V2M5oqJAs%Qhr(9DU=(qu2i#q5^NMaSrDmk6!o6p$DX87~&CVNmFFw*;&ux|`}MB70F9ue(GEK_47;g@U%0cgb~+M^H%&-1r?<#5G0=WLKMZF!nlRF{usq+6q@fZD@qqk@jEfJ!@bMj<`@BiBV)WaCCU{|1V-ik>5#;yacgpMtvFqA_-)v|8;Yti_!<LG<5v_teQ@l!g~<)vVuHoM^}BF$c#*j)g`hP6~<DI96T5g{9a29C1nO#h!3B-f+PV1=eh;k{3l^6wN_b&BXKRQtVRk>JuTTAV|X1<nCYZG^5Yqqrli!|>g$~^<=rkBK+BItl^iiVq*RgeZliA&EcH10Z*J9xj)|n-{uDcb0)QYs@U`O=ErjxsvqB}QEpdoLo#g#!vWCF)mMnpWDZz+G`v<Wr>C_s1C#VKUF-6SNjY!HWGJ)Wr;kDA2;gylPu+PIytRZd_xM$j|6UIDZkwB!44_SJ(-+Ub?LLNK+b>^oWSTla*RoF+w@9=#IvRlx`l75`m((&x<Fdk@5LmdKS&2CxLdgW*A<CK0l5|4nh%@AV(H&!pGHV7H0L1E<Se$qw|qqNm19uF#xL3kw?GdsUR=G{uYuI%VlSO`JqM>ALS3N&KItc>Z_maAPdzL{?W|8vxaIvX%2&ceYxh=1H^+vqnKD^Ri{wvUSfbX%;X2mx%@($2#X*C4LE#JOAvVn<UY+z&Y}f91H!M;CO)ilbYWGU@WgZo3{~iRX|tUo5Smg3U`Nki+ta97=XKp0wd)(kY9yu(sh7?3qZeEme+E+7`rE<u2^20TI;wMe4lef*TLkm)IFM61t3iqg}4JMDcmOp<y}KGooJzay@U|Yt%J#&X#gr-VMGJL^7J--Z6%&*m%-1#rXR5Gfm{nsIajgYCOXU7wpxN<Q6y&Z<XOocn8@{t)4%)wGb82hucjbG+>EF-E=7qsM3!BGfwzz;O5pgOvzyzM_6;%-~Y@#dqFNs|C=PRwX|Up`cIgMjlt`oaA3g8aVpQ0;d`6_eP+^^9(S-%?=vD6JT52+c#l>g2zjP%BWoY$N0Ks-Wl%K@VBMyL_sC0tz-V61>J9JSTA~a5J7GXs4liE@Q`THEg2O*ocJ6F|jt5_bW8NA?;WVUfxuq*(y0V{8Go8o$qNQS^gyXkkRJz(nk}X^!9ci_wEW7VsfY#NeNIKl#XH}6$AqFg>&+&nC|1!{|KknGFeb?=K^84z~8^jbq!sI9Tsu(L68?$TYjM{TM`m9bltmuw<G9=jaM;XJ4#^+Qw(x_r_DGjj}j_|Arsd)G6L>7j1rackmS)OZl$SAorvpd1i!{G6vHc$wm#}d+|R2{uA>USMGBbd|@gyYPW{&hSJ7|zXPo+TgJm#m&#m#1M+tN{$IG0xrvX*;b<6o%d;&Reig$@@ffwFp7pbG@r;;x?%Cnvnb!O=Cz>*4zbE;xNAzC-qwPEP34mi1E7vHK0sxC($)RA3_cJ7_fb|v2#;PX97B_t42EWj4J+W+Bzs}GkzXI1iFBPFJT-JqoWmF7sSE`Ug**R^drdn@B+79L9#>qyLjl(upX|e528JVPJR6Bt05Olxgy>1h2uEONi<F4<MmZ<g6Vn_)0fi4K)P|$GD)Y9Q)Wzxery6%s%qJ+fNOh@nsm06Hp`XRf!aSxeo>xls)K%POSIV>Vgo{Z@wY7Lwe+sZ25^qk&&Wg?qWhy#L}Dajhl0u3!!bS0;0)aEQR<;&I!_?a^p&JqqWMaXCxOc5UjlC&VN0KQcrpQ;Zd&0rvK`WyG5$PO=?OliDA<~OA+*h;n5B1zY0_7hPCHiwglRO>9@IQrWXc}oBF<7iMp2YgXKc`E@E>F0y*(6WeM5N9^VXfj@^cPgCI$|2AV9HldhTzf<kE^ynx9L<(TP=6mtyZjq<UeSQ8QJQUc@##SXE^J5P}?(Bhu{Yr-VzZ#%z#CNcXMTvuPQ-1cv1yQ;}7umbs8iY|LEQiySwZZ16@fz5@3!F=eR+g#$m-*dY_s{^h$G8)f8DM~X`(aZ>1~3kEwhl@ZLScaToJiJ69!VD5`8o+er3{vGrVLrWiSCD(8l_2_QHzexEy=Yqcw@ski}ks8ac{>~+XDF4c4#RI5%GrMR~mHFDizZt$eYV=j$hyQms6bFEjZ8MKmk+!fgE$q%b$F15}22q$g#`qP;lG3W`z6#ZeO|b}=YA9~<6yYk{TAP&i!%~;UTrihDuijayt*9dZ;k?$SfaDhxlTTZaQKo3L`iUEnr*~Tv%2-~}=yK#x3IF02NYe^#^vp&KJBI6nFNVlb!oMt+Ei}1bjs1I0?&q)xh_0X^D2q_d{Kl!xmT8@kW=9D}P31I;gABGM_E4LNmc2F5|9i-O(fk;7=^+$#ceIITY7-8oNi;?iPwT!k)!C;&y>&&xPrD!<hel;JKt8Q_#s2j1_v58ZKwFine=9e#?{qIc-R_eZ@3IU*=N|r+&fC>PHb)%Jqs&DcVUMw>-P1lKxu4y9dRxYo-Rt!_#hUw~m#JZD8s+yL0pXd?5!|dJI?*O`&&u15>BbVOWXr8C>8RGRCI8JE-|_%7NmQ=w1)Vl-cs=VbLj8XjZ|I^U(AiIAAUQ+Qkt~8quuk2l&<(3FC$o+zzQV5A^AX?--2k5~k2KxRo%Mr{=n(hiX{ySr9~7g1Ku{Gu28jf))c>Uq`4cBxbYyCKdX;ytD9J?k_(5>clcJK@0+@xM%KNsf*9H8FhF9V%*!*oWuCJ$y_}40vURzE;BkhZi3>f7)2j7hytKdTnku*59Mm}?%m=Ja5CH(Qy7PcfDoDMaSb>BnJp%tryL~1Q-?XD!L{A6zAPEg#$>|Va|A0~5s{g3g8n7WGC!q+iQ??u+kP}v4^U-)_oJtWurn*{xQlg6P?WJ-<X@|q`S&ipY>THOuzrS||lW|^IbQ~u)vU>}4+#(P=XMqg*-DW(uRuR+r*xlQvE%#@}QQNWubTkMFfnZwuJaHL$D)g31hQ*&Ayf)kA#BTE)+uK(voZ9D~h*^m%}d6ZqYM!InAtwzpqidd=$WO@=1>5F>Sg5+qV9l;lrRZ4E|8iydX2MfETU!~7X7M_ApPadfSxT(Nhu7-K_s7I-~w0`>XCo$2>VLQA<+_G4-r1tWOg7eb&Hru^pst%^5hxR|>sue`+CLO~5Vr9+xYWqC}LHK9`DNnjKI%%#KOThSNU<yG%8(Z$%2p?U}7`D-wIRlB1(|C8TZnBc>$x3Xz?a*V;%05HZ-U9>%QM6FjXSR=tBw;m^LQ(c2+_`4}?$NZxl8DXklt-0_S3PsN>ke9U*+*oqe&V71G2)p{WTG>|X*0PBYRDh~-LY*+iNF<HkbEbl28iiBa5~=tP4!c=VDMeS);P-EVwQCsY6FtgV)t@V#2^V0B#p@ojK`>x&Dl(QDu!GF?r@!wMRf=wy-L8&81t-1o7ImAnC??f8IfotwFr}dct{$9HqEVhd}!C9N6iTfC=3NFdS%M+M1~{Ku)}3@B!g9!4PIn*ZIhnP?oSL>O6v@INad}Mk!zLx+Y3lC-O5+VA#pHYPrRE7x2%e5o?#iTXuWPL!F>2Usix3JVpNaMLcT&^ygapYGQ?t~Hsu|^bsnR0VNPuClEwg=_j+hn+-`@8m`bH5)#nJJdKzr)TfUAOS8R?5F3Q^(uL2q9V><}`r8u&dqrLQ#x`)_BR8x2JK)ClC7U(`UINdoKQOXfJM(Ja?P+K;Q$%cem@)3E;mQhkg`HlwWMec|XE{}uptbVk_n0*meXd`LEO1BIt@aBcey$qFN|3~ECFhz$oxlkx;laLoBHhNf6p%(EvI74=KjOLygQ9=tdtGf^%&0Tpd7K-B5CPa60T;uBO?1rBeMT^?HeFLyA&velrJyxcGGs7YTG@Jv1YU6CYA&26L+}-0hB||FAA0Ym4h=p93djI`^{cDsQErU?RHL%;6>2)SEH45Hz^?;izCi#zHfTaVzO2ms`(n`RLN89K6a8PK)$u2Fp0?(xM%2_gMCU6yGWU$K=7XB-eJGox$b4RS!1YU&?{oMzdHe{aZO71`}>Acp0B0ESoEG~iIp&)dk3n?_pl<|*|8QdZ8r{b0e!+=0<<FyJq*ioxzosa0k@Fqon63TsWkm(M04aio5S6wULh_gwAKnFl!wX}~5WBrU-iLU9<laeA2O6DAgOr|H6?{RSAcMkk792Uk-Bj7qo;W0T+lFV^^!XraRTBbnzUP|53C#JC6A=gkTFK9tW7*7k@*F49;7F*f+jlk1PtoqW-+CBEGUqs#)fVrDw_-=cbQSs3%Y|7bd1RkR*1!4A#D0f3a&72%g!H_TaHn|HmC9BIXL6Y9&p;Te;ev<~|U1@)H#+1pSh029Cv&(wn)n!vXkSOd>zS5reJYjtODKrltIn%$U=|KgH=#piQIbK02|CGruT_VrXVJti_5Ciw;3uolIH{hJfB10ej<@cV+Q(&?EHH-hF9CzTu4XaxKf_-<&^3FhOZV8B(yhJrX!;t!t!|8*b4r8|~8-?SiY;w`Y!jdFndl^p$KO!4uS^v%dIQfvFXX2U*xTz}HP6M{)t-|S*^ed~nh~$!5!2#NV;(i1I7pKOYR+uX8qoK5vg=CUECD)lxA)|U~^yQg3UNaO4<5*e9Nt$74AtL}8u1!;lRZ5R2z^Ko?txc=^D&w$3K1!(S0+xn8h@V4lHKn7m_5FqC|2=w0hy{|MU<Y-C0*Nxs8Rr2}Wq=|O5=nl7*Vd-vzAGF8J@Ga(_;F&0P)AH=I8@sOM6Ja}yG*Cir{!>5L0tS8@8w-W5SYw!I$bGF8T1nML2xBTKtj!j2&{zvmk1~lt0yKGwgMm<!$RDwuNb(Vg4Iv!9%AY(yfT`>->WWQE1K+&Nm7kYvGAR*B0{7Vf7e7qhK8QVlu6}v{7g%2ldgDNrm8)-(GnF7#FJUIpO^<FrK8i8_RmT#bVVk(JOR!?<6DqSzdQL!Pwe#VlKpJsdt1lHkZB8}?ak~G9u%*^LK?mj<a~TJ+yWbEkNl*LHuAFbNqzb4kwHNV7bIA(H15~3pdo>KI0oP&ct1_Ki=)71gVDoG%1sRGPQ(YywJ`A*2nqH#JSf3xY#*zj9rp90VZr2JPJh+g8x@NxFk*cxY<0H-3r2MPbL8DKs)h%-OmgZ^$dr1qq$CXfpYb252W7AiVT)>|N`pVt?*g&biGx_Rs_a&e#PL>75PX;)ufDi?PIN;v^jXW*GmbATuGW`zc{W@!^#n)|#62D79ayFOO2sNW7F04HR(Zs18JQ-MJQ<z(oq7KE;HFZJEsgx)i!F=~OZ+un|7<HqdL>$D<-;31wAUpvEW1Yr^YMbLH385k66$sU?h4`Vqf}YwOh@q(6{4skmb#k+l50i`Au6H$qW1>+!$cKOLS^rD)w<j(po3bVA!MI?+z`xCM4uKA1?$a&o+>r_Py(7NF)fe8>Fu=E`0}*Q^P^SnlM!U8(Kuhr<+=N~tv1Pt^p>aQ1#4~30@wB=sWn*jP1X#897nK`ALT^>z!(_)AYx~_M-A0LEIMJRZ||`xJU9PJ!=c37T#1_iW5o1$u3M6@>6Ny-q&^jjj~t<h?`o&KUw9PI*i3z^v~7Ri+mvZ@+`5sHaV+fU*<Uhq-a#an7-&ic$yxgvpcs#8Z5sOA7<AeN{A|bKp|Z*#0y+(JSR$ed`Gg{COyc-4_DYfBBK8Uh#3AF2W)B#dvE&Dd^E*)>6Pa9cHYbzV7k29oS8AGdZUA6#<`$-ejjdPG#X<+JT9+O|zww=A66m8Mton<_S%qb}m+P>C@O&lnBdcn|`<=p@*D%4B+-q6Pv1p=X5LT8a7c9`GHI0w3yef4;ndn^AG2SUpG$i`ZEE`uk^&t9zk;tOb$h_q(Q#>TScK4;c-^h4U+(6g4+im&UdF{_nE>p25<pd+J_=uBTRZ6xQp=_o%cq<$^CgBHBkttigQVltwy8;%3M+vIi1F_5kWrzgK84?d={unf~auWDFKIf2Jc)-VcRs<9l8b@h+j364(`Z;948H2oPHY`Y#4V@Penp}g=$tju}^JhVg6yALU7{Kj0(;7gCvLFOkEocvMN*)V^cHuz~MNX?2o;S+0IbgQg3V#KelP=bLJB-{klYTG_J8b~V-bp`(fRhJTYCZ;#7>~v!T-mw&CeAx9?MU1rPCWW|{)&*+`59%!!h}1j5}rhv2jLsIB>;~XviPrBmsF?ghI|koWBnqmTK9G9$&4&R`9`tL1D3RM!C2jiBy8_Xzc7ph7fkQF62F21afEAtND>Kc-_1gKkTa6Bp9<PFU$V~ij{m-ip5by1E}@uZ=n8Gx)JyV&H?4*aKgY+EIp33ZE){P+kjB}?6jp}8B|7Kim13*iy9@~$S~@A7dnbEG)0l^l>I(%>Gs6~O#A86C0VGyAWQ!VTv(n1a(x{H^Hhm-t{7>JRsMBm(YwZ3IJ8H|K;23TI7lOvpZIw(MmPxN%ev>D&-F9aZ-C0p$Ko5yL2*3t&;EO%83tgjDThe|@WWWHMn;yM~od>l{lD6EBTg|JV<cCM7U0=s8zRHnJ`MM^luHI|1VIo+@Lmx$H<R?HAp`J)$@BN`z@II%JaD}380(DA#fI$lDiW7wMWv3E*v>M_@?ev8lvLYPP)-kAZ5BF3abeG*zP7s&JbQ>BDS$U7&-ZQ8~kb3W;St^@$Nr^*}Qh<Bp83Dc}jJC}>t7ERpDL9&&O|`dyz=#)UZ~ckmiJ@f-V=!CZzVc5#?@_3~8?+6XX*$8R)BMR^oe_HEebHz_eE?0<J&q&mNEXTufC46W&=}r5C@28(IC5niKyigy6(%=^*ubIY8lNikx{J^?-cxnlE|1jXT*Ah}OVaqTPe;bX-N|~tqI1#9<e0cH6Vd5L4Q^_YGBD!HU;?#*(}-E~kX?`A^Z(sA(`wWyUQ42pNG<Ho6Y`ksIH$j25e0&8l-4q{|EhFp<Gd@y<GO9qR@21|6tMXrraM|e=lMg`)>=DFQbHwR*-$^M=?M{qp9)a;`6(YP_b$j&KrHAwEza^t5lW}h$l?bUV-J$lZ@Lv(2T|$sefWe>*iK|(1q1ZKgA8_JM$0lr6-0Y*Td)C&T&g0hCkfTVtwO3Riwq7ed7zGspjhkIH3pLID$`nlRjT~p)wAGh3RG$^bWLuT(c72C;6RsAs2|}LG=#<}(1v&G@MB#(Yl6yk?VE+OY~Ih&>wkFjJbYe@BO|};#zuqC8H37=xYc--UQ={wn+JsF-yqG^U1J|Hm-*SPM<s5uKM#YC5to0mBrXp~=mEz1V_gVzV5-~-Ju3s&M(L?>%GqHWg|PbC4P~rUgqEx_h=JTZk9Pi{V3<08Wrl}NO-?N@ghzewDwbbjQgF(|4)wO%Ju0ynh>B>1K&IGx1yzGY%J(caM^qaQRPkwT3`;os8^|>9KHNFu8YsOO;nl6_VnJRaEF6|XFae-W$B%rv>lC!Ek3Q->8kaO@c&x&^{tL8XG625O#oj6KfgYqwf&*Grd@CO0^4}{8khp|F*M2SR!sx8u^EX~&-lm2-!zJN=WRyhqT=V32YG@+1MtK{fdn*n_=?uc0voYj9ClVV`mF{%_jA--H==7xI`1(e#?mK17O34;#2VkXuhjc%$Bd2r3>v872L(E=AHR$|4zG(q34f$|Jv6Pra919eTcX6tbl>!aOjK(?1Gd)jxP}X{L0Ed+zUm<mXj=C0ddpba7uC_bV0S*e@WYl?(ny0L#<1(f1%wSMl&=E!G`^b>%%rF(?2#YfUY)~w|0rY;2e8Kp<!Eu&NX=4t@sWI7Pw-#VlbDoUa^#$IW0AMVRjS@zG6ge5{{!1JgTmMDLGk_!xgL_~aAe?{dL%n>r1aUk3LOfqjmQy_$A%g3|!Utb6>faVIPU?&7o^WaCfS!L>6JktOGeYmK$^dhrVriHYaWiOM!s(}d=eZuYEV%S2sJp14J0ZK<;X(fEb?XIHK{@&(DEnug=zNHvEiMvX;PM4cD(WwfaP{30$;={8PQXumw;fz>dxD4mtJ_bKB!zwg>p(&|Wg>wi`ctv&LV<nZGx!9S4$APU%MkcU?4(K|IR9&aB-kz_WR{}(Ah`51P1zrs0=C6U^~Oo1_8vrWP&Y<hM1_G*QSjh*=7LWegxYeToAdA$7Eg?!Tjw3d8tr}gS;}bpOq`(H%J#iBO@v?#=s6w7`804jMq;oT(<LsX8?h}Q7J`JsY?ED)FqNg+5L#VVL(~+<TEL<<<5|fI(51#)XrBI$5ZtUE)05>BV-}#~z|FN;h6Yh5G95%~8Jef#>px&hT5zF)<x-e*hT!&?WZA%1o<*oOi)DW>-F|Pb9>6%*k6C*e@CEIhUW=XBQpoy0{KhE>yRd`-^w(1}4pP<WK&QYJ%hx7ml#&H-qgm6SiG+6Y=W1(k?Xm_R4Hid<JaTWY;dDYl#hN(bh%C*Hy#4PAY~YlTxYn)&(=_fTmL$63{qZO;BZi7EVwk;?lSuQa!pQ1=&!z1apFb=yISqzUT2?+r3=sr$F-EK+O%fJmCSxi1FtLUaSmqymTENIb;qh;6y6~<gAX43qGW`vt!de6=<es;jMB!fJv3o#@gt3q+H`G5x*WH#@nK-b^M>JXscp0Zo^Lw2Ml58t=K}I3!bop_ZamBVZa11ex^laqPCV@x#5JW-@lNI2QhJZ#L^nBiymPxRpQ(E=?tTAgNF19q>u@41P2awXfU%~_jF|VaEn8i7S70MRhhO5gm<EE;rg2#k-;~lG@l;36{VDOkq-FzG0X?@=eK5|H{ue)kQdpG*25fm*5z)>((Y;->OR8TVrV{mb%*#hQpzej>(Fkl9*J}23d)v)ZfL_b!&SJzrz?Wtqel2#01U%{UrzW75TZ%L(Fb2+$kud6G7t)ph~Ws;z$4eER)Xlh+bdX7Nd7mSg0@jzc}F)Zp?qgb=iyd|>G$3c{qLbfk)t53Zs-!tZ)qRWQH%WVHPy6shJo;#5Kqy~qes`QiG@_o!T{k$A3iRzXP{yV=%(tMXFfa9_mnLG*@YOCaC!!EM3jrH$t=#XMF=A2M#GixBp;o%)Rn#F;mcQIQc@b<|x6&(SM9T1XKR^bAbTLYe<y|T=*WT!F^3{&&}xx8P5BnYzmN|SXVvZ<mfB?ST4-BjK%ttXoj4Fhr6zkh1e`E`gy?(<qECS~_1ZxM3c?41E6hKPoQko4Fibqos946-<s`jO~nan9^)tkmdL8bmEk1-JqO0Gn3D6!0&0koRgwH%9$c=TsZmjxG*{9#QLRGV;CH4O2C;*h?T>FE=8ecspz~OXw8NaaI|b&;NBK97y|#EQAx;ITC_<VYmrmgb?vapo3RduF#rhc}oz$#6^V*dzFZd!UgQ`C2NJQuw%drJ3p#0EvON{=lfBz5F>u8BsAB;1U%eF$K3WAFN6Id@br3=%waIZ(8>gY{#N(1Hctw)iqmJC&ygO&xFM-JvR8CV3YEPU?INmg1GG_4tRF%WOwwD<vohT-YMz;Qkm7a%uqjU?SD#Cxnw|~^ZRIM5%Er_Ty6TTCfM<f5Op$TlW6aIuIF9aF4k(d~bqe05=9aE154iQ#vaz5L37pI^7ro#PlWXArYVBEoWF%Il4q6IO7<<>j=7Q^LT)Z|xDDnqm+6)MX7fFFHz0b}T+l`CGxl1Jy5I0)U@Y3(7d1!`C&KOH1b#b>qcA=h~vYtc^=!~JBeKV_SxC+4FcMV|RM+;=*(Na<V-jcLdx6JgHOHblEIsx;dSIBSeu#uM)mW?SeuG>-^ic|y@0-39n?Px=adkyE634T=)2D=-P7@*1KpkvnfaWPwLf=Rlv7e6<q3?4I4G#|vt1*S@gCUS*pa=)ztTG;EZzdx2^UIk*kjQj^Vp1tVglKX=>7--FWrdWSo$l3<!Z`q&^Euvw&g7JV!XY~v5h||VZ=@rut@C%d5DZ)YynH<^-VVNe{gZL0;l8Xj@{EHA=31>%f%qYT57QBBq%Q~LJUN<hZ6Rk8q_`%YX5!j-L93`?{J`24%?7i$({>Fk!VPYdio&8Hvp6pl4&sIsvA8V5ST`;9THJTN6r(-`&R+SRb$DVAGH@B7LoWbrUew;xlm{Q;Js@%%>A2PBeEjDTpTyTK`NoUxkZV+#2j(OO#n}TnxgI?hpsijlwU&74`Zh}LpT^;C#DdV32!4XM*K^X4@VR0z@I}F0Z)F4ap-$AxA#>^xHcr4JY((_h0W7frEM9&+JADAPr*LFO~!Xi!IL{K_U9d4z;-atEN4lk?A8IJ#RhUscA(BZ$)8$|wHz9Dw}GW$w*0LyfY5ke|Qf`3L17!Fz-s7vhUNgklTWv<F=a3mLzgpqyGLd*-+Us4{aj72?igiKA9F3r}c5)nnwDH{vcBnSKWi-tNY>6|?m3X_rmaMe_oV!OS_@|;|-AbZPolAKmBD@;fYZ<eE#g4X94-HjqGyKXi~FfO!6^}Ar-FP29BMLir~XxIVfv@XVS)?}mcEBz_39@~vBk=s|Afm4IzW*(b~F1Z^@=;<Aj($)1rQ)sT&%bZeUpjMAmhsLR8Enb61r`?vW={}5Y_HQL$hOi!Mt(zt(5xb7>OdiwV(R2@x;Oy4HHf)G!tZKfVwMm2LV{-0+?*kj?dC}nY4uO&K!(n5gEjeVC<g<Y!L3Llld9@~0pFsN2aq2K{W;)~HekxYv|2U*NtM~+`@#H7XGF8e10b}0rrMSyuD7yQhuFv-Sf2<a^>(X63{$xM5OsAZ1;3zb%E#4z9@77o|g2E6cd1f&!tW~7}n~?5c3O@v54tuMz<jPft=h4R4(U?O|qb>q26eBGLj_hV6Vr9+Eg5odPjb}~<gRuEpJ;a6$r2V#>JTj(v&q^n@RB7Eu+INK|TDNmC2U^c1OgIid5i0H$HzIe>jk2aVz%|Wx4K58hTG~UEMN;p`Rd_K)o=lk_MiD{QKzPv5S*zRUz6)=6L(x6=Fj&op|M|*kj53R`g|Fo<MR+l)`oMJd3mtHeWh@kU5h#D?hi^*?j-zJO@Mo~fW3s-W)*znb?jrkf@T<9n)248rTSdLZD2@9sV3@xu6Mw=A3?vjV0f;zC;NUVU`iaE*rB5Zi5lk>5g~N)yoz|gi7U~Na4baNRuQ96DV*NEddggVow+3#pBfh|IMH<KfG0)Gt6^pMIr>R7ZOa*F){523lM3tk}yDtAOB`+>s9|jjcJsdE{t!msga5l1Hk8`EOWysiRc$eFrQRn+0RlWp?5$vPy^N~)#HBp;lVMT0%tfW0`i;p!SL+nfpYcAW@fbJyn5Q2QZStc{am0hG~;V!tPp)wDtH^+hj-|?k5NjC`UZI}iRz+qt-tYKmImD!l`Fml{jYJ!y?3vN7h*=WavMSaG<hz(Qd8Ft|MPy68-PTl&)D+{(EvxuCi)F$=)#OO$DYk#z$X+J`S0qDiC=lrQgCI#3}l&VUK+?YLbOPoXCbjJ@$cH0`^98~P}d$i)xHEKR}MHB(xQ8w2d=apDII*+YVHC-6ww6L=f8aN(zoZB(p96G~vv*t8X$yka74FniSIlvINR(^5hZd#0xIl8p5+y%g{9Nz?99PX+hM=h)QD~ln7WN~9zg}j$S&6H&s9V*y72@n;nUrY6^3)LZ}1MD<ygGaf;gWELz7-DNI9T%(LAQjmvY-)twW*~iAe^hk0uT~yQnxqSaLh=2vl1c?TmrZZjVX($!iP25~lTq^gy}vBI!66_73uhTC?u_>*4xb^n*lOq_Vp0FK2(&g~FO!S=qx$}EMA-FKp5snU|5|tDz1|^yN9*pjY8W9ZuA3oJ%?g#)mG}n<_J%mc3&D;D5ZeP2OrW9N#@*;6zH}h)v6zWs<C2LnXJt1}STmqO(GdY<K1pN&N-P>ih;iaVu#gr)roqOVr3MIn0I&rme_BZcDdPwNld`E;Sl#T$ZdVu^dN-cF2?a`O@$-+b--E7>ys!=gNLzi)4SRg&Z;asGLO9ZOry$gBf!jIqXd_hhtO%Gvv}ImmgbCu;lo5wGHq#gleiRvBU5lw@@wlwC%=WNorHbxx^XR08MM1N418g(PWx2hcKRd9u&p|N=LMuicbe*aw1<|*6%V{66A~!eF0VjKW@KcD1!I4MrGNWD553l%lg!LQ5M)~Yqg@ZD+#lZhao5JDElXSzWPX`8aVF`e>Q4XbU&prH)MhGh#2{9q76!`Q64rgd0F-{F|O(qEnKPCn<cI@&7DEJ#-7><yxQNitpx-V!_Zew`Rmu_nfKe)2W*oip^K}#Vhm54T}FW4J}%&*aXZ0X<N&}dHSQcjqEl()NOhi-y(5jwk&_1}2SYuhqvkIb`&bhaq72;(QwBo;K82|igy;}T085z!#$?ND$l|9h3a3*sYp{s*S&#06vlDs#IO?WX@9HA(f-C~>y3w})~7H3`i*QLk%)ar8e6Z<F091GB1O_IkXa2J(dQZ>zzG8`kIbw%<J_bPF|2xL@vrS@YT**DpCwb)-H}mAggj+IHDHq63st&jRw6dX|1?w=fc-RUi<FwCbCW&B;%URzaGr#a&m=o1YzUsOvnI_`PitedKilX&nB(5$}UB^~4}yb<LI;EwDk(L_Lm%cB^lc2R=wdivOuZLP-=nF-(<C9Vl8ks49M1a&lYo$3w$hA6Uxg?#U2aLIf*0jW9g#<F@nsA^}_=o>eb#(u0_N`0+7J_a5LXOUYu!TpDx|J}1XUE7~$fbLicm7tmi!qYt?1wfq@&as-I+dW%kEdnKF7RBB~es;Q+TK;}z9?TB_uP2+$$`>Ci+-d4B?85YQyNQJ(mr56c2;Q&^C!#V(S+Xird`gCaZzpwfaXz3!%;Kw+AeihV_9QZa-R~2OrWzYV5gRpygWq0qCX|j_{^eF!Sul_>`tN^e8wE!ItZ)i=IZ$0a>df-Oo#>wd3sUPgFJehKp(PxAf`nz4DG~1n0t_nQ>s`+JR_XH#@rQC{}<6iZ;`k2!VX^(bNB){{{4*)w8DhD#kcx~K>dsYpL5TRP0YgTI;Tel~SZgR1d6a6&y!7d*PKNNctI_=ugUfwe+j^jQTR`*4g7lnyMBnJ6|LdPfcYs9sU5zV=y6|cT}qmuDcy$T|Uw{4SuFW2j?+YRg)dAL{cO{w@*5=Or~_mYrYj>@-J(j?9KgqeF9C=ZU25@{d8q63mnY<|n9Kc!1-oB1+j4FQzvA)Ux7TYl$hc6eD0x*q7MGD=EOG~p-dNv~zwmeOKUt;aO}tq5qSEA2&rgai_#clBb$Dwo*X>Hq#`fULq`!G-zY5Wq2jW3ut9exFyQr#C_osU*)Cnf_Dx6|UeBg$5u7B7g<BzQ>XhX`-t4%f$FO^eSHI`BwLQz$7PE=eZY>4X?}!(o^ER#+WtkSi)NYnUuiK^!b1uTPjU@4lD6Dth?oP$M>$Yo%pIx6@wP+Tq@Us)53XmED0~am*rJFYi9vL?KxzPA6_8HVG!hiri54avtWnBFvQ?J0L+OWozDm_i9v^;M^Pvi?C5Av_i;PA?tX(3>xz|Dip>u4t-t(d8aYTPBM~4<bnp-Y-qE&gaD!V(2*)wA$fUw8P%GA(EGq$Y*2zi-VGI+LJzp?ypwR*boVe$=nApWVp*&yTW=Pl<Gs|oyGb=L_+gOe~L4Q8YSS-^#&}?*!CPSnAOma3eQ&WgG2%wP7S2;7yp_-={?1D#R6Jw>+ZZNUL2z9&pr!2OO^z1nis~T!EjPoQS#e_5r!!lblo%9KXL^|GYV`6V;%S=ZL&9QGg>-In`W}=kfKtN1nWSG&#s4;@-57T6qDQa9nG4_=IiV1~^DowZt5SC{LiUWzFyhK>aX=y<Ne*I`fY9Nj70kICI6E*Te*{#y6jz^6<D36qI1Ez7#`8X1+k28dX79@RNKIkgGX-CGZOSZR)s65<-C4_JPbFh_pSOW$D5)2U#@S300ZA^+Z^3!DIeNQRyu6d8Tc+9#$TBD#>OLF<dT-cmzN!{9k7MuWWLX@+}QMM!$9(EiLh9s3Fuz6svyvyq8p{=|P54DcY$hSS`!P?*^ML6)0^~pu-KYNnBwa3J;v)<Ka5aTg0S;VMxuHL8)2!M*>6Z8`!<3l!$#!&4(xI&K?7|@_iUlo%T!XuTDuS7-EPYA_WrxIY#i0xo+S|FbiJiMA|Bqr96P+jHnH*r#e=B;iJI^0VnD+_?@rF=0^3jkrG;Yyf~C{p?q(#bQ)e$YdbjQtx8X8_CwS8W9FJj_=NCPQ&Q!eHctE*P<7x&rnFfImk$ZebgmkXPj$g;T<yki!9jAA78H!WFcZb}}&A6eJkZnVB*F8sYNHg@CrS>cyOvHMqfOD?p?u2?)l*l-N3qfD%mE)UQ7lCffOzV0nm<%t(4aCu?=Ysp@H5xU07TIg(|b-r9VpV&2(NL|Z-SJG=9+xJVQoYF|_VfGAaTWU_UFX`r>ePCsy=PVn1%uQ_GF2)&OImnC%1xS_Z@2sweFHq})sqBVs9ya3Uvg#-2a_Vn@~9`pr!kYBPk<=`tRd(vX5RBL-suQu0;Xa$!7gINz~4247QCn%#h6w7C#Q$8xY<JHZ8P8pEFgO^z%l}=yhm7LBGN7#S=kSm8_qUv4TLHxJbUx3Q19B5L8>g}x~=U4ddQd|Ty`hnFGmH*@B3-sA=U0SR1l7$|O{=`G_;y!e}1~Ed3ACHt|j5x|W-?<I3Ug+4~405(oq^`&*?PRZj$<*#>^+(<D;qXYmZtYgXs;0U(b--l)r>P4i$iOwlLp<+8K8R5qe3oAel7F^$1dg5EaPqRra()HMGLqmEO7maS7lmW208nRcgO24WmI)AFwyJ{|)QEA}Au0lbY-tsoq+%pweqc0~EGV32X2Ft~1*CpY8v`<OO%d#5OVZlgA!rO%BQIR1m%Du}uA&d)1-W^{H=vw0&H9k7jf{wUn+|kO_cvc8RQcdWjAyq~3__EHC+jt8-`C!GmDXHIjkLvuxsFE@J8BZU*A>yM4`*6wtIY#zfGHH)#T}@bAqlSBQjQ@r;5~fCN}SZ71AJ;|?tqYKOB0w-+>IyYktB^(h0(UXmc~E8V}$My%cf1P=={;|H2kb2WMiFx6;j)49dzpyyF)DNfd<X!&)D3x%!HvPE)bYG<4&nR$1XUqtolcf$JaQW4=8hgRNMDM@wW`uX9Pid%UcRtOXR@<WR`{FaDi_z4Zx??Sc*%!r6;`aWmkxeZIFr0T=t{~(WLH$-xaLyKN^iPwd#VVSdYUs^{X4NU$`nDZcIdu0_egT?)f)nEc+?VlIrJe+0@HDutMT-h88;KS{JF@cfBBg2Hvu+t~W&*{;E+7Lup~~-~;KZwyH_%e#+YC6*+B-oMHFqB@@bURj8?QokZFuwaEf22sf>?=7#~0_6(TDd$RE!qxxQEzHHe4Tmy(+l+{|CFty{z&E-3@ty{qe9T#>xC^rT#fmG`koxR`JZl5e;>icQ4<p}Ez9dzn5geW-YnD|S4j3_01U9fw+$^#)>PjNu1gQ>DfuSubzw0&}>wQ+7$FGEeFPZi7^g^7qrpWVT+Dui$1r^)D>d?4rgd(LIZnrQb4Z+`2j86ady^T+iH*>{r#EcZj{!@a(&K{f`SkYEqoK#eS8ohygn!gjE>MyM1qQBc4z*^{Utn~v6N+(ZSs=S_qH-b}CZ!1c;~ya$+gl8nLm>pWU-f#G=~>OW<EkMlypAj3D#5(^>+&H^+6V2N0sf{jMY2>Vl4l$W;Su38GxWUQrZ<?s9c--;bsXiZ*AY81`|jgB5ZAm<*_<Nq}ZAvZ4;G&~M6P4fst^MWz)#-X9MP*$NwAJS0^RiTJ+#HL|2`?NNR(8-Ic7V}2}^f>@4i<Nq7nxZeAkV+a%HNuMo3s6#>R2o>qp^f#GT`<ABRLGPyR%b;{(DL4Np3)|^iFlO^V`;3zsbg^hN>5@-q-c0xoIy`dR0JKHY3oY9%2j^b8=@}V1%Hk#k*=?0s`twc8gdJV>ISSJ%osU_xuFO)ui}3RQ9y&;yQ{(IcJ1zT>Y|x-UE&Tnp`_H;0u|DwIW`9hY;rnkG%#}c@DR&6n2|w<07~kKz5O2vJ`UgX4Ud7tb0~U$=CWvf26iS$6EFv&sCYjLvoczk`+!BkJS6heTBMqGMTApUHi-WYnAcsOQh$0_l2Cu`Nr;0T9PW#dxq%YeA7a4qfxvq+vQA5_yrxn`2IK*pl^069(+6h2My6tr7y?j-2_KuqI$!AulyYImI{IyXQDNf)^i`Q7_P_aKMLxL9QqfVS5TI+ZQDH-WS}A{*@EF{9d7po~UKR;;+4D#28qGRPuR8A<fRh`=gQBteX*&4(8JfH1vXUK$x}ySb*(6cYOW-v6{+zrEEMpWL>Qutg)eY9QrS-9~KHqwUmh~X!9j7e%9(oVo{SDG7qd_nEpI^*(2mCe1+-*>yJhd8~g7a9Kb5z>|qy;WMqAlzLCT(0cM!2WH=h54rQFxjIDjB!|Om1Kl@Y_6^0i$a(-FBz*;zK_k0n48ytp^-Hn}5ci?dk^a#3D5c?#Nm>ZKq&v1B{WyUBKGfr1PZ*rrxW6iy5U7ZiTQ0?fyt^(5VZ?1fiJvrxTidF$3@^h`k6QZZ1oO<tRQn2zqBLd?cLmPGb<H&_<XW1OKB_CP|FXTbE*>VzZ5Ul=gSt&L=ck8R<s_7z8U}GnreNYFB~hYT}HAgxlJ{TwEi3EiQ9&+W9A6QsBu-q-2LGr0Zjmuwtq~rxp^G`Wc_7rzmr){AgQ{-A)dyotNwBRvbpuyW~Tc(l01DheEr;Z1R+1Yj|6E>Sjf9@5c=LMKPa=Vn*tO<ax>($p1(kLzl~&PE9QF<@=J@DQ}8%#9<vC)42C#pQ=Uk4=)1J{xDjUVu!-$VHt>JSv)VWG-erzh=d9pqDmzn;@>Cla`JemItLADhIBKqjxJ9@!D5N!$cfm~|Au}4Vpu<7ovkhh9v-`Flj0hfBkVmP%8pqrjv(?B1c^o|YmD>w2`u<c$OHYI5t64jD|Sy|!?q;5_HH87BBPij&#o0}c1^GtEsw8z@hMF7GA1YRhut0$vbSzANknvIW^rhZ3k5l6nM&d@xAio~UV_-Op}hte9QG=<Gyks4f|ZXab0h-agl}ioNaH{FD2e})we3^t&G9Iytf#ZHOl$Rks9WpMlB(U8H0C>9`V>n6=l)@UgtUTaP(bMSU~vZJRX&z*5Z-JxBB0H8Fj1g+6#5uCV#vV$I7Celnchxqi8r?^cIb)`$x2zUElF~xNJPJ&4UBn@nM6X%XuSEg#2Da98h~l{n|OW}r)D++L4}9Wf=X%#JSs1XXhP;?rqpS=ZoozFm@^SdLSmx@ierh?22AWq>2Yt)Q{u2hA@e`j#m$HhjY{rDVm5&A)r?8%rp;50bQDrpR?rhf#`VgSEArOUsffa@5J=}!<gnND3)m~G8D18`ROeu|&-3}WzSC%?L5oTRVM?|S3FNg91F&@7bc1<9?6PHq5{i4uMFT30NaCtX@`G9fQZR1?m{|TNhu6F`wPw;ai^OW><=zT<4Pzw5S|>ILbTCSt`J0XJe|wkI5uhMr6bHHSM{EW{w6$(chnm=au>89RG*s#=-Xsx^RGhR<_nL7lGSGy{G~IAL4wGI{su!*&WRj7EI80T3mz|`lTcnw>g`>1`A#JznETa?Be2ouU%#UnXzo#1n!Lk)7x(SMHgf?6D*eu`Z<$-k8O6O)3beqBFgF+m28lh9206r@_6EITIq~YTZVr{r-i7Ol(N|lCJ9wW&ixNWBRYMC1-+JrcNid#b%lZ58^3m6Q#>ygPbCO52XmHD4>;&i}yy1W{VAJ{1TfV|QmUt8s}5+V$Zwmt(3jV|NGQfM^%VGk5i<)(V21i~xbZ39WSwfTQVezLyPS)2NXI3}NwF@Yc{n!${sMF#pN6Ct6ap9jaPxh0vrOMv2<;Q$tE_P_98_^5D6QT&-bD6a|1(M9;|FsmM2ffg850$LZNk_=T3@}<4IQs+9|bxuKd*${C<iN>B}F8pAyK-f3S%%rE5OQfmT;dD;?nbd(+%{@~qRxu8pG5O?o?CtF9yEM`E>vS1zSRJNnhMaSEAVw7vv~pr#uC_BOGEIXN>2Jx*=rKx(<6dQfM3^f2R}U>I9qPhJJXQCenM4`-W3rcJLaL74e9iM~z19QBfSxBQ$txTo?-kvx7WT?XtGAv<^Hs6n1jiyBd=Mv-B%)04Y^5kVG4ZOV?~&iinau%<-<{QGO;ROhruAkKX#j?JqT!y~#9sv9tca`h@;cNs3QqxJIeF`TSg1K>jLaruTz)7I(GP4Wh<t)@MmXlvU)wTO!G+518|YaxaB&Tz<t~H&93bwvD_9HA6X1LY-z)BUuw&dx#C$>;Fv0oX`Jc{QKOAhZ&IHx-B*gcgeSA%{mhbQ&s~<UT!0<{^UF)T8Kq|pm$kZZCF;c@#0aqeiy)HMYW8{ofONyihh@EM=oE8rm`KQcQnL-|RSI8+*?d%ERYM^lGd6l)dU?9ui(d~A$dgYUut2>myL$yRD^FOb`O=j6ww6q0>K%0Y6nK!A7R{poPWAFgcY#WA1v})~j*l+k^)uP%;55+=vYK^BD-mHxlu`MRCd11s?xR|8bPT`-EAXI?oahNLV$U<v{)9L@iZX(w^5X4ptdZqx86Wo0ft!j+Ay6M6Z+0glGxB}CsuAWHp<<MfE0*KR!dnk|>?8A*+b&bs>9cMwpl3Mj<xzY#7ftzHFc4!%hZCp>VecDM1ZDgbM7CnYF3v*i1YgygCAn+%bn+KhJ`jJ{5#~D44RYgPp9Yb`1g|QJGq74iG<VZLfXf<=V4S#T_<f;aQJ*1bfu)7I4WPD>CGHwJp<gL7D$!8F)c}Hnl@A(ebT2ji1PFj?KDU{}aY+W{?(Ar9B$aaM~nuqPl33T}usL=uEPb*>^f<DJRaef8totBY#GcDndHJpT!&_S~zXgs`p=L<S!KJgZW?8fit6-;xfRFmw2AYn{s2MlNDL)tQ7)QFIS&9oq2jqCq9#qjG4XTSyU<jj-`1zvf~obv%(tnOqc?aTp@r(<)pvb7JQGh&s6|IDIERt-!H4xbpyt=FrO$?6lNLt>t+C#oT+UQ1SIi5Cq&v5Nz7q2<jrTG9F@9pM9Vta@KGbkD6tLirgp+uMYA!mJ6({uq<Xj}sECtToZrt`(^GDW6%ZhMwMs^H#wESn$-u@HDI5PS{+wDE0t+Lz5vYSZw^1#098QFq#e2m@4)R%piSqA4dNX@GWwmQ<;?<E(483e<mTZ4FBhY;4@%jSpX+0<a0t%rVB``XYJc#H()(i6}}9?Z3x&*4Q?BEwK7sH#g=gsE?gw$gTrmJPT2Y)U90s&umZUC^hn)ym8Whihqg*}oZsnZ$Im!WCBQ>vXN*`H69A=Pbp^^=E7L#t<*VbxKCgVo!}(CekTy7-gN;_1f^h#x>olBk6foOy^im#(R(x}=wi%PJ;kdDUaI#OLW6`y@-woM2Z})hg+VF+k!38;+D>zds6Vw^llVwtB4=R3@$en8b5ooae*YU-S&6VcRBJ#nvc%kLIWX~+8Ad*}}CbO*bB$BTG$T7dT-dU~>feZ5HFv)!wX!pgN0m2%TYz{U3>>qw;ID+BA+GGXr&fzoWh`wOWH8;4emL@|uL9=>jV~+<N(^HLC;Pj9>lmHZ2$pYLqzEpGBHiFw&PfO>dM$$u1te~y*69Gm`fiM_L-i-2O@3(@@2(+^mINsS^_K*3mfW1mNi7Zr1`L3v8TY|b6<X|(X>K*XZkJ3OC@PyOBs(>Wu)7gl+*-yZPQlkzuvOGzjPW)q|FD(Xv*3v9|W$hy86^6DK1LR4+8tU$O3r+^#DQ*F-)lO@&BL2+h3O*q%zg%aQBgEo^8Ud#AT<8ze$ag96uyzABP>QJP*+-ar#cCko{U*`NMS1f6K^siiklR5<BlVnfBUDnlkFYx)DWX~(Tezo<$0!MoQA0U>c=g~1V(r=WG#hIt6ou|}+NZ6`&;liC7ym?=N$%g{EkQ48aQg?HS%!57bY>1DsCO&`wN(ESAh~MqFE>*^e#x|Fh6iL{jO&>Y1+JqtT(|~y7&$<$4WI((qHUBPs!ZntfGO=_a*P)w%Sh;SXArDb&!ahLXVG9eJ}BTa!HM+@2ne_Uta}@NQD!s&vX`Z^HA5VQkmC>p2kVjvBtdM9n6|lidm;b!WWF|~JJHav_?lt>O)({nO-gIxIzyKZIGXxUjCvlY>c8sG@AGuMd4^;<pn9;Ofn&c9rB7xIWWK)ZJvIv>hgQOE6arXO$RVjtWGM)yKh_zNo{g~v5`NPwPZMP0tQrsAq5q3#a{B-P?}%yvUsI7%c!$Ca{3GKh@ye6M88h}ZVrBGeILmRv^HWw*3}3@?vdVO0^rpg=gpbt3EdUW^2;p?ANfy|0&tOa9l>*#z0Kj`nLoM^Hh%IexpCGHt2Bq*!2O}#GQLJ_1e0$2{=+eu8R^`w?=KB(%9%gz4mS3_36Hb-xayieZs7z9#mGNKb022pe|NLAlW8N{oCWkcdcEwA44X|;A4q*yo-MDXwtutA<JI8RXm(f=BI&`6oJ76>k@&*O{hQy!MSvIW6P|Xn`@bL5I=gzw+%?fx-<*<zI!4Saa>X)018gPbnm!Seb&d=OEj)>lU63TM%{KSIub(w-|cfczefEDS_ns^~2f}{!|PWFEi0>HthOffa83E)2+aEfu6BV*-53(Y)rq*$<|aoPyuMl$}Gk3m;$qY?dSgjv5XsOsH0u{S45DXY{-Z?_{|R#o<cIJT^iG<e)zVv}W7)S|BaXN;_9qX>EU&P)g9%$ZTU%hRaAcGJ28g4R~OU&%F`96?xO1{nig2eQFc;NM$<<V`z+!!=z3qZ%Vbt51#S|06XbPD8@(-kNcs!Ph=hYw;JZ|0ejvXm&`ox0>i$DD)$AHTWOQk0$xKh|-%`x?Ezk=y`PxSIX%g;+eIJR1(H)<7;%#8@~8Pq`ONAoU&7D;wQ@OBVf2mUhfJmj1_+@6+XLy%VEANp?i&c!8M>`Paicj+yBb+MZ_ty?tG;w1`)Vt;UXT~*}^*{{t%$47d^(Xg7k{$<LEmUKDO8kjCrWNRFEuZ7jeGH4GB?2w2gzIte;unOEW+MDQIgq@$A4iaKz#SXuy~~S@y%B2}wwfreyzz41ZAZv1v$quAo_W1Lu)^rh5%opn^G2H6?LrD@W%RSpAnIv|5nSGPc*v;qeZGZb&Ea0Ny~vY9PmXtEujdM;IBHmC^(Kau@g<H0hEV4TYz3+AW%(dgQ;m0z8dv!wdkJmMSK#sO}wvh95}d9DNj$3yxA;K3Pg;=xru4v|$`LmP9LZ&HOa&qeNuzon0US;*j*K7|IC#ze*440F}u|EMJifuqvH@R~{>LWev<~1p=eigD;=?hK585SonkwBUmFJ{)i|aZr^ikx!@s@9!MHl26}6fhpI+I$V5?gXU;51jdkZE7>nGvIc#gEdgjsa&Aj6V=E`tJ;+eMfoV6Btv#wYnNI%ddql%b^W<s1^D8AvFOY!Cq6CH3k6Xlq9P?$u7UO^8hZ`6<HYnWH<uEp;FlbXc_eST^N;B+sTllru4^Ha2mdQWWLP#&zq&0DdCu9{DROmOwbZHn&9Ia4G*uO}1ldUa*Uv2MNnI^<@4lv3=%H<C;x!l*-W1c;bsOu=t!mNmP+bFmSS5R4bVUyBXB(hTY;-8gre&iam9ha3!xjj<j}4HlaTnu&_(z+bVM<eR{Am9aU{9Hxv7okx}Q6nw22=C>dZqL9z@{o(b=F|8RJx1MHft?iyk?Fm`bGv)R|f#VbF1gXgxDOZ79*kd!+^S(q<B>vhvZx45ft|~XhdkZeln3Pms<t=JNM%!8_G1Li+=#-#xq?Qo0!(8~;A4WRTD9WvB@M0s)*ZaT8V#|8O4rN#rgwU%?#yI5)SqTLhFeEb09R}afUzqgsz?I0C<#;Gf+=}EU-DCs?3zs4gAiW9hkQ4VD>*jB2)h|x)1ySI&%-gbLlNbKYBOVs$+m!t!cK31(Ea1A*v!*Nv4K)Bbh4vu2Z-CT*aJ;t61%uf>*=5?T5L~O<G(oI+9~nturUEfF1Vp(3YD3fwG|*gi0AG+ELS*?yrVnmS28@R7g`{sIXP9eOOi)`I8O(uA_Lfr0M0)>Zr`jaA!V3;qUe^H40LlOvD8H`SF$ehcntVU=rs*Y!0s}mBGh?CN&WBc*Xo6F`GwR`+?=1vr{BidmP*)#o9<P^CYe@*w1S9}G@O7;|G(O#wzxX(m5Hq^YnYdh@T}={?ij$i}!5rWp{Y?9$rDe|9FZI{^v<S(_d2T+@^wfG~bjB%5L_Qr|>!;{WlTMAEvw2#{rc02DM-zVZ?}i4QuJHIykrnDTjxsZ$AuRVDYxe|G#mm-Na%Jl+)5sfJQcNkgdHWvT?1nrHaG-ID`et%`ifE;3=VF%CRuYPiPRI5-xd!slOI)uF@F?S!$Vl)>lVr8`snxRjn&s;t4PsKWY9Svb6@N<<P9=3XMrPKR{2xt-Z%nngm2)kzrEw6INGI>h*X;nW)=eh%Sy=3xHj8okB;Ii{Q)-Cc^jdnxct`R<^`wTrEo+0AO7dGjl;U=0<~dtyOWVT!Ww{bMWfE%^E92}q8g*Jp-TIZ-TlegtxVEh4mVZtxz<7}ixK<|A^%yhP8N+b>HbeIrq6xiSIF3Mb1df>Aw=TRJzmW=3mfxMTo=*)f9>`!B1>5BU5OKaGxk9iqT5=PiA^U`O#w0Rkwgv`>l7-VLaJ{+qy?V>A%z(hP1qLu&r-`d%q1x;@`j(f=(nXi8?~)`9-wM6$s6{k1JXCbFux080$K#i!wXB@=@;<H(;yO>i!8&pYX<JpV#9FZ~4OSK-Eh|*VofH7HURv{gQ8?UsPhhR2E@AFtqw(!qAP-sATtAPm|E0;&dP)8&sY^4H7xU`n;bFVewzO}_tg~jR;D2nNHIr}4)0+LUlhW1I1~>Ww5D_XuEVmiNgPDcV=ss}$Tihq3Z1yXRF_eWaryw9WQ9Qw&h_;}%9ar;k7o6fa(mFtP%}+|V?*oiejKyFGVm640we1-e^O##3E>-}u;cU2&(C%>K><B~u`1rVuLZio~wHi%i)3zwCRvzwqi-hDeci**1#Z<JTi((8WJ1u!`*GY4(!BBCy8P0}lwZA?8gvBni{;xHA#kT7F7IY=^5};m;H2-Z=yFd1Jx9zV7bf3^oMH@Bh<<OxJK*YJp_<F_s6_nPfbi3wi1O;Ot2tbgaXh<d@jO9`#gcOKA<RA*v3RJ|Es1-{_AZDCl1{4_}01*HI0006v6{O>hTU5Kp%@Qdr<&?*0|475hWDtpGO777qOB_@;d@3g(Suv`m`3t<MUdpywd$&560eSyEzG<rm_zr+9Uu$}1>q>d&itlHgMFULSF^J)N2_W;<JnUf_01{nAaF8}7!TCjF-v@bF<a03k39lmBuK3=oFsVbD<~WeB(vrq4`D};Yn8_5H$#jv3DN=7-e5JY9hd+;O*CR|Z<6uPx@hx$95e-6El8SYJ<=0bX2?7k;Vntp>5JqaA&>n{H<>cT0VZf*Ev{vK)O==SCxS`GSHv;`gkpo(H%b$ml6DWZH`@sbiADMNhS3;YCbCncw$VH8slol?9!O*uL^L4BA&L`aebp$rSFWPG8BHwpxa)?(Wk^A=#N)7FD9%>k-%vNf?G0WbGty@}{X}T}^0V?97ueNy=5bkE+5m@xmUN%DT6cNa119P|wb~)u!9bI<`1)^K?yqkF>LGdp>p7jn;YeSdq*~DNB5J)9{JrIzwiQ93@!{~3TYKUu<2+Z41;K1>{;8mY&1GB9`V>IIk8wp5He|qDxkJh&Bwjii|u2^nui-Kb%@4;c~VK|3~U8f<HW`wCI1HiCT;FVX&Nm?Dlq$C-s@z`U_8z_v3URf8c5S+zWgxK`nBE6IAt5*4O>^r+dr>Q@=<qpxAx+W*!+bdPA*G7x`Yk-yPpsDKK_h1hxYG2E_EcZj~-=fAF9wK0`2k$(u<cbzb9bXgHT?YDjk~FWCR_9klKphwBpzpZ#Gyo&GW(ycZCJ|m_t~tn)^tJ@V6+c+*(n=oWc{1`z(U((8IfCCI{n>A>7ZiuAmi9PBqw~?SjvXNY!m}U~MNKP80~LrS<b!Od8Ox^5BH<i=Q>;VR6e32)Tmj)Ci^O|QT}G+UH+6El50`|Kcv>Si>l*m}d_vU6Ch)PYlyF4GmJ16PpEsfZDaE&KaMGm+(fV)a59jmo=7(<N&dS4q;fhiF-uUe2JoZiPU8iU+<pe6?G`|FK-PL;8+})>uD)=xCmLR3p4}*isoR(QH^)DV>VLP(~Wx`Be6_ON;Vrau{w2*7c!n_i>AV$eze#ywRj8Ot5qYK_`Ll%@)59S^}qa}GppjUo57F@8$MVAv$>%?uegK!!NYp`pz4up3G*`<3$=i!)GWiOOr7Gwcf9@3IQvf`sUPbs$uQE%)*^F+sW=QSQ%k40|y+x$#A2b6)A{TO4b?A4*IkE0xV_0>GP*gCozZg?9(t+Ub5jliJbQIFeGp3zV~g#sNK$kk7GQl8Oa^|V+KA}3zJ?QMj22#_I&SY)X=0TD!7j{!*(zuGvy4LQKdEYE8)pz0P}Md&*xmy$#h8i)i?p+${(u4&BbbjZ`V093%4O$NIakr|1AY0rMUq}w<2*W;8=t<{qjIL&U?Sj%dtHu$>Ji-yT3l?g%;y|D5yB~gPlP*~Gd2a0bUXu{R5+muz*l|~88F#t-On#41PDJu!UU(`OlIQCmK2mx@3o0dIypnhRkbw~!iw%>^epM5$f22xe$M-n{_@==#9kn9|_<cb$X?P3c&q-V~WtZQddIF{DC7||tCf7sQtJ|z{qDrb{828O|M6_*D&Blf{*8&DWKgAo95g5hl}Z+s@ODSfhindN0FC;(xDY`@VMMjAr4YXZgIeDZ|Qn@o2WvM(i^pZ$8dAp5b3)e)-`i+_Loly$4)_lnW9TpTiZn!91Zk$c2m<_8}&pCaIZhprLJnh82{{)NE4uw_xkUDDE!FtMV;rRe@FAsrT&1<am-+t9mUaw}d#NEds8xzwnsEcZ#mx$NKj>VitBs>a$PPO$F~Q3$SXm!Fq{><NMmgUo~lHtnnjQavQ1TcG*11H1}SeNUVGxI5*5;mE9WM$n}_BS#eD5!vy>PluE2U}7jrJHPBnIaDd2y#h-D#wR*fvtbi)pKqR<)lnHK5>s3glbs~8`a}b$D2jv+S#oT|Dh2I@tkZ3Ve~7ans}=9ao-<>nja)Eo9n^s6tFIdf1Gx-!GL*gHk_VbIP{1>Y1ki<8H5>DOzXtTHrULkD1g;k6krEjXdPSazW}*i=7ox~A5;*x11~sK&*%pMIAys_<1={Kw#7-d>A=QG809y$}_IciV@=kz6a@gz$DF$$=?UME_Lx)7s);^G&Fc-dHK4#r4SwZwat&aD1c~UuewCr{{Q0f9w@V^w71;suz3;B*bt22+BCxB^GO~-15IVoSp`d#xG#xUy?2e)Id2m07a-qKRNora+_Cb+xkt%-0;mF^#-lJJDry}jDqj0ol@crnbs8Ah==gxJ4p9@#;vSPT1c{a#^?AS5jqOx31kRA`tu=vw7!?X3K+F0nb+i5V85^^*umx8-|LCRb@0f$p<H?01PVY&b^>btLGj5CQ@&|0BV76_(z7<c>kmcbKaG%(&vd=#$8LwTa6=8t~!AdMEfLaTvi}vz&oTVCw<l!fmoTcc0+|xfFp7^eLEEq4AJ7(}75@ns%$6B5@-IcFu@hbbSQ_06NT;G)<j7J+wn2!bD8mRJ02+NE|A5F88n+;LV;~=9(ZTgOI2PUm*r}0r$zQ0})RZ#ubs~pAU5zOj-}<wYhdRx$?u{{QxSmKLM}m7NSn6AtOSUte;Z1pbFIewa*v(sjGMk9&$yB#CQvWPXkHt7Tm97XWd6kBi}EfWlG@28A@VKf@4@CZB#RTgo5mQ!i4z+xckxdI)W&V%=3<<h2~>}%O|*DtD@A#0i!H~oe!5%5EgdOhdR9-L#JDzWVl-%Qdt~&$0M{r#rvVYz*YA2ts&?Zn_KjU1FXSC>98(i_CQ2?Y#S4Oz4w1-f_0i1Bv(C!V<FGosjI@G!TD9mys3(%Lwt~XvgYs8x*KxeVB<T^*@-=ghqdWbg-Z%Fl6!lhgC}!RBTk9~5zgYNx>Pybb|8BL-Nx|KRupMEdiiUg>rd3kVX09K;oxc1UN;&7rknKnh=?GT!hxU9(1g$95aR`Ly}BEoESrj>;Q;n*5eAftH2T4z)i1VxXZ6k!%uSFmWw$+ha6a051_b>asKWAw7~!OtyL<T8LHGR)$h1SQAU4P}0RGL5$sRlcCa@XFMIniLLfyCk0rv|I`R^or7MnGq@fLH-kjcAxmlW3ogoIj!ttpHw&i}sGL9+hrWzc(}W}4TpL;@7~?*%4moUF1zDIdfqE1f_A`gq1X8fdmU;Xr7@YsgpS;c>>b@o9&xG<X||)kfy5t|m?Nc{!|5VuN`E63BZP2u)a&B6N8&Ff>Ldx8T|G&Ba_b4fwuXP@$h1;py8a?Zl{nXBtLmFhN9jI4_sqQK40U*h_*m5ABv~+z^KWj0t##r+0JPzdibn6<b|~E(ns469oJs<URup3fwrPTsU|f&{8}bHv5z$VJ|dPonXxpGS}VvQxcF?Fhp?Id^4k-&liu-oT>$&^qhXR4CMJ2dBoz#Qb1U&dfTkd($GrNInihp7O*^(1-%e(_C<$fMb&=l8Tjuv1CVzrG?vg<hWd?_MpGv~#fCbv$6uQV!p%8SOq>l@FoO@OVThYGnp=xCEDYf#RYgLnT|OTl#?AuO-IXce$C8e~r5Bf7=Ng)TfOkFQL@4xcAB^@~q2FW)o+;gej*AR{Ug5qVEi>)uj}*<z==;T9mBEqGHb54+0W{_Ko4{srAuD=5<OAG^LckhSgIKh5q+kyrJ={Yhl1KmVXS5@;^Y<1rnVTGS{uLHepX7#~gSpWwW%ccWJHRGT38a9*3qKCK=}64MeT6O#tie@frr7gKhsc2HF~?_(=CC1_kQzU+>?_&s0tFG_{Je-#YyO4x3X}@~fdvR>q+!1*Repg11}vm~bgJwbi#{5YPeJla$qcRD6ve<Uoy*BJ7H%4R>PDgK-8~lxt;qruQCkSVRU#smL6lq@Ca=B;+PG}}a;iSDcxZa~a<&?2IlQ+=YWTVbZ!QM0b&Tp2q-cIS^S*?%a~Y>1(!XBNeDnJ(k!>U^B!rq_HaQCml1+Mw=Sz29utEIC<k}YbAIK^6o6##)KnnsdHA<ITHZc9IZa*n!v%MJFLE%@79U49?sY8HzwVoJjQ_5v(ud@C@B_4af$QVjS{}v*NU3YU2@u}|h=EOkaArD57MHGo92KEJ0Y#f843ct8g<QB4ID6|fe(3HA*d&XSOT<UO&vE+lD$|XqJU=_6)$&69AWCS;V=XE*x2T~cI`I=RR_A{9nq!sRZieo|fxibjxv3AW8jFI5%uNU2JC}v;Y873hM;sWe?C8db<5KB6B>+_k>Y#t7FED?qNk`dnw%|laIFTsLpJTu}$@7=*ZFjp9w>2G)c+&$-kcy0rv4^0;>zd#!Vu3w}Sv+@%HnIzv{k8?hq3wodRT;S#3eA{9DW)=d#eGp2<t%Yb*&M0ovPZEHIxp9Q7>3{Qbp?<QbU?G8oR|X@Cg_ggJ?(8uDbp+GS?_c^0^oQ~XG~Ur~JN5a_9geU~ieO+P{_r7okt{-MDa(CzC^)dq`<G6YlPVz811RemIJgTqQt|o6pdXV<nO{^1M~-=Q%gw3T8m#?6+HBBh3SK2Ss5J*}!ImYsY9`IGX&7M$LY8;cAwg~M+~WtD_?m!6TO@`@fy!wIlnnl)q5+4gd*3K85hHjKk0N_WvLwfC|7qw6Z2N3jBMRFAHf2wDYaI{I&(j}~NMm-V)l=l*NjU-+$^E@PP&scz)?Gvs;Pb^*c_Ug6zU={v1ra5zB`H5!@Tw3zkc-w?tJ26qO^%wYRJF6xO#K8ZY7J~WYHsJbVZ>~3?T~KZnEhtIb9Op1%N*yUQekS{eR{1o-5WHkoueb)Tt_SmKSoMgJ@Z9Gg`gqER=pT^<PuWZrmqn1d39w;uw%OC>eyz%$sSu<X{-JK?WS;opu`8<@s6S%@C&aarpxWphkQg`sRi!JEKYL+yl_=suEQr<D}a84FF$r$fMQA1ubx})`mkW5Wj5^Qq<k6!O|ry7!q{S|sj&kdOsej)iZ8``v>Jz*LJgUr7a)*^HO+rM0@YGdmRuy>@D7$Jhn%Hpw4B@fE$`tdu{G}Adw(mK0@AZY+x5D5_FVm--W5uzk}wD03vlHWDE6&?XQJv30t+N$Lf{RYp*)Sf#P!pqaQFR2p)0j|&>!42i~&0-fk)S#B)zUl38!Pn-}+eRhn)?WcvHsR))5M&AlIKMC!@!Ly`z3oG{Vu?UMDqyxU{g=)C^%wP;d<hWa*h!PelO`zBDdYB}PZL#*jJtMSPxfcMrSaS^VV!wcS5LSlI`@lU#X}Kyc}Tm0G!(D8Z#|of!=l*n{p=h~N0-cW|q%@|f{Pg^%bPde<AkIUtpD8OwA_4!8SfEa6I%RLdIK#MZ=dIY*uGAUh$Rl}(3uD&#%*?TSh7F&v1)G}I)SIG0-8>#sfqgv}^Y3oa~S1_64hfCGdh8z(p|mL5PiS^TW|C6WHR{YI8r!y%sd$}uB<%yL00h957tO6vZS8kWE=6H3aAQw=!FF!OQXG+*{m)F`P^gEJ}%F|o4Stw3xD!44)zWv?74%R<Saiarto>(wZ^$)*hVo>2*<jNc7cJmhIu5E3PTvNJfTw;n^0;n4+^%O($*_N$T#OTC6H3{5~J!^3F$;a<IZ-rAy9%JknIWt7}VnNes`2CbLju&G*>;{hv2>(_kM#o^}}zNQf{#@xv6Iljx(0T$DV+bKedMD1o}HklNGeq!>8wvGmfyFaz5dE@Y;Lxj!eNIcphF!ji}BauwwEixcl1&$|zy|P0*+s43^ED>SBvX4FsKpf9Gw7et_M~BQ*>xB{vaH@H^jtF_?91de4jAlzn3;0U*4ba}%ttM6R9D5!Q>u2w5{ds)1jtbR3?TUxR5=^i9ebOlz-r6YnLs|-nP8-*)8^RlVk*<VuiLN}cWY6rWNU-!GFNRhiaqy5q*-~+isK2&%IPu%tDvvOkW`2Ti)IF0}aVzy1a#6QW-glXB+9D)oL6R9M5DR{*7B0Kg|1UX!c6-5*d}3)rm-~%MACzlo_zIDdLL((pIqM(BD`8i<u`M+lz<4OHx_E^KnpQjrgs9zNavpvol6*lCU%<veq$0ift~TBBV7_$dIX65mZ0PVUw)<(jQXV3Cq6T?0lR|4`?$|=g8%0PpIfPPN2Q#}K!68;Z`tn+7FXfkH_{7;vEGX@BYdfwG<AA~jbFMPAmS_kLPBPg<H^EFDi%NlXkMB9#yGfC+=dS$IrFQY+wbgMWf40^-FX28kizzYE8-c_hjOh<ZE80RBmU~V`ElJoTS{%`!<@Tlvj%e>MulomKWp)~Z6SGEgI9>-!lRX`QbpLF{Cr9&Um!PO*!Y1#YKB$moT+5xDS+GAZF4X%36IdSa>?NgXsZ3RC=Yanaqy44YSnEMpV81xNHI!&O+*b`l7LzNSaB}DIX>Z!$j>>(3ukoMhV1u-^C0BG5-&;)#)bofrK<XuKn##Zb%3)sISF`tlf)WeS!>|?vGSJfA^N=f~^^N-xC)~vM;uJ?yTt{qm{83w4k|-<q!p>+R$Ei&wpqU)A;xqHc**5vB+_lu09EXzJb9*o>DmDS}D-Y^$&4sj@j9r~68|;H5*RB17BS3wzm>nRyY1sOICU@DuHDh$@o*gDu^x!IZeDZe_Uq^K<qz{8cksIB#_lmn!1Hg7U*g$$@*<`9j%jrlVulI^Tf#3wHQVF>MwkbA1cOETey28xJpvI=QT4A}Nu(0PEvfZ>QmpvULL6fpvw)T<dUeieD(&#83;Vq1t`Cbw)z7Q(p%Ts#r^rCV#ENy=i@_M83hpWlDj7l8587_a%_}DSFrFTj~HbaKhVxB58GO)LeN>}oA)D?3QPorQ|A1KqaO|KSu7$kGgzYCrr$G<1WYE7<D(B9Dm%_VfOf$~T5=G6|r_U)d(aK1(_P!?#bw{@qdPry9tv%Q+=GH9>x9H;gy@9-tfM-CjRFJN8e89bsAxwwJs$f$!j7B)`o2^ptm-c`&~mNHjh^($+U=#HH#60!Vb>Iqzf8QD-3{EwQTJa_-%Em}%)48_71R*S@{qgZk|Ch6=>AW42hG8VUk->UP?suj!dgJ|#`!QHf0U~RK~g=9lEX~4kD0&dV2U(7f&2B2OJni2vqwzfgQQDLUS7hqAvdQ|#^LjStqaU5Am$;J1bU(R;2%Tk_h+c<GXk(Jkl885DoUXi9JJdKC4|DwL6o60b`s8gsGr3}(`nbHJecaZzkdOUtxd=8LFsvgQhYZFYandBMxG|&&Fwx!y(&Utj!+{i=}&LZTRQDZWkUdDyIR+2={lR0plV^UZ5=4c^x-=c_$D;3i!zk#T>(Q9x*PAJU7x^w(%as5I@dlIVLA$&yn(-QBhElo_l#<23Y-S{9Q&fqz3@pCs6#4=y@Q3wzl*}G(Q`=VO=<b$Q;sl=*K0AOWJ?n#R`XIMb_L-)qgLfU_G>8L8)q)Nyr#BK|jF{mWTmH)K=|6uSlk*_^ESC5DT>@*>2%#N@K(W@65l*#|H!j$OKk?Gh0ezI=<3Lm7>{_TARyiY=&3UMJGp34st%3lt$l0EJv=)`N|nUr~oLIm4P*MLllo3O;`fK-azICzLcJM*MowK+2|G}$|AJXiqE`EP@ugYOeGk0NTg|27XZS+(%vWyul9eQgYkx?ocHqpi?6SA#u@pZDx2mdfoLf$QaomweLLoWPMdo>Bl9F0TV2OwV;%pf=H#+8*$lOcF&MSzpCUs~p=p{+P+cThvBiSpu})ndzHH81>~!3?L{sPT94kV0w#2T#z|)S(p;xTo13bAjsIFRL!G7H<JM~;X|@ClcjY^V(0d|M*JiOjkobvYs(q3n)Qwxsfq$D+||^P$%icr1cB5-eW0S4VNt*v4h4mSzMdK^;><U8`46$o`7j)BN3oq+6M@&iV_SQeZ#(Vzh0N<LwMUctac=Y-(~iM(?Iy%3#D3wKXxzN0lM8(!hWUdg9uF4k*b~^%tjK_ACxRWeKTlD{VIjN!yX9b~F5PJ#2qg&`m&!LvwO<m}7dngCPPMM{N{9N(f%h9sTCdu=OGKDH<<V|G^yt%X(RV5{a7FEYm;j|_Bi<w~_Lo_fD~<p#%hJjDC&hUkD>5P}nV&}~QU$jYY<r}h%w$gMiPsq|U5y%V7=aGfey<U4On|0mZ_GuYqHfvqF+ptEMFefcU#k%>?;`Cjd*&K3;7oEzb;uPtD%2(b%dZya&t}>Qvu9TB_SiDvzrvNV0q|dhGDeL|4sX>>YpLX78c=V{Z8fO~?^pE8-me=phA|}09b%@DO%ns_{ZxB=<l`;ljnuSseXTO{`Fm^IU66YbULh6l@#9290vj9fLm;!+%nDjaW;|GxB*KN=Ettj*0<%IWToGZE)G!cuLmPlg5C0-3tl9yg4eTiFC}sZM5Qs2DK`1LwTnN~O94s=8z8bJ5FgeW!=8|yNE?vpfmWdnPFfng5pElv&l#$q}1vl_B=uT(K6P1X#P8B(bSSxv!k6%_aXLT?mjXuO(GWyt0rrrs_3Zn7_@75FUdH-|9_}Jr~1OFHiwx|UZtYSBPa+yjcyGo|gxM8fQcco=DAJxu0Q#A$bnY|0&(?}S&Ofs^;jXT{hbm^JWN*B51RHj8Ly7;M?yTC^%snaCA39$(*I7zo%;61;r#-Zx@uK#@LtRXtA)3#s0D%JcqIe(X{H9fy3pn(v+!1~Lvvwwo31CAr(+q@_8sGEueS1IM(s<_`_E^c~@u4C0=iru~nwS^mRy+Bs$Fx8@(htKwjr$pj+wtzRhw{NrY2w+O#SA#|qJ7On4ze_|UKtUr{Xd>LHi(uSSvK9O)0DMoh+6PWPAKNweI?n=I@v9Rw>7#lRTBwZ>IW!6n3v%{l({CM8RJxV4QGl6iEL~3Xi=9D?q!sx`d60D_Rf#2PjYo($B8`w;a!UgM+4SW6CY)U|ySOqWSpthfdpw1xb4>QT)UfbLNk~4fS;8@#{H5N}Yy!i#?wh30n(<nD$AT&&sMf=!K1Y3|>iTxO4Iq#a`b(M1J7F`{Wg}|3iY3RDWfeRaxOFygP&hi0-~dt<;qlXk;Rp1m$Ks@B<=kt$Ub!j7NBr6P?3?T%hikins!HL%xONPfQX)qzdA7K|-r=@YJD6h-2~L1N-dk)$J(Q6L=b9B65R8rP3*#AOZ0K>V9sn*+qRA@HUA314B~EUbOmo;j<epU{2gC3?_2m$&`G~u?E^8JL@7@@ZtTD7|K6e8{$N{Ny%7kgBsFGIf1_DWKsOKG@Yz~VIQuqaYIpmm!6{3pWCm?POtP2sR=HStk1jFzMLEvs`_apMFxDDiMhP{hMy5ocZ2mp0TL|lH3YFA5(wp~HOUnI}1$NGa<IjN^da~oJO3k5?s6TpfZ@-Wf#?z`Dd@ZB-(RQr-AAAF9v$HfRJnzl{ih;VF_B1keSa>uc3gA+W6DB0Y9&`}roM{@OE!hE~3#LwGqDQI2SB(GZG@L9jrat6Qy9k{8U+MFX6908P{t1qGpBY)KILdj3)r#|>uWWak5x>`De1^PTQbHASlH2+}I%uato*RejbVGz8s(h^$2JZW1Brg*w5ck}yR)<^0whnZJYVMNY9X$cP?-<=CYunyPCvYtpf6XmM1NaarrH`T#i+3DzCTq9jOm;0%;+ZJrSm>;sn<2*GiivgB(+fXvp6kqJuy-1T!7<I@OvAo>~i*}L~{AC5A$xG?)k3!NTf5p@Gmy+slJkWkbVNjh+n$+eAYrYVhZ#Nim`ERXgbRR>Vv(>yIa-j~XR6wXo4e_9Et_5Tgm+1MyLSt>mZ^wmhq3jc*ny4g;vN7nP1Y~9xZb&4PS^&7#Tv$2=5}FL{#HSu7F@qNe6`8S6#I-Sl#KGg$9Bf;>(%N^FMTQWo9mFhH=lIXzBPxWl&tmUK%JqDq);@4Pk_nQswF|+>N0e~}zz$gD+_wd%$E8zE&p3=_8_$MQrJDSy*p9TN<dtVrn<`*4Re)T{t5tj;M-w}Bx_LuQ{K}%%IcY90DW4$)Jrko`7CD=Jke(EjMTbjJx6{b%hN^BdD~8-DeNzvI%P6mjOzJCWh9Us8(rnE`%&8tc7d#_20MsBaxwUlN5vB&z2&M+6$}+XKw1$vPg^aX<b99y+n^lF2YKh^-SJ0&)%g9HELXAZ~4Ok*x%jO&E)!na$KVH3CBM4YxDkUw}QXF*9C-N3}9?ykwx<f9Bb&CU1lw-{rTPc<TC6LVQ^b6J5OWNbjrCr<Rf&-ho<u73UXd_FYEoC*blljp6IM}w8J62j@1fx&(vL8>ci2tTcDPTDHJS+gkn@c^m>pD3j2od56^fu@F7n3}5h!H~qnXFVlZB-vOlK=!vC7(2^kEr?CEe?~kT!T#tAkroF&;u$8f^r^sT2kr(`c+k0`#7HNnd#nK_G6{i8fG(wB_Xjqfb-4Oq?cxs9kbEjm$ESG*rEXUpI=C-LOR0!<@7RRtPAqAr?UY$3_el6_xB~0Oo+O9-<tqHLu{Dl+sxRW*byHpz1i<!*KI{8pfPoTGNsMP1|Ur+<Q7ZxraW)(6fDKfH3claxOLLh5MoIoum#qNXa9l#tEGrksQ9tjWwh?&{eLDmY$b4eGj__tYm4|&Nf48hu@eE(ej=}!?}Fg%I~N|C5BawJ&1Xn*%Ai+JorI62*GLZYf?|wY3GW8myuI)<r*`>#5^L8bK7j_yC~k3)kP-y9>%B=iCQBcp*k>3JdDW!#*g;Ii7s^0?(&@WTHC?~k+QsUmjDT87iQ%rhT@0h@m%EFubY2;tZ4%)yE;ezpO>M9P{rhS?Q*Bqsu%Qy;%FS;AD6IQN@lTu-Rw$s92)<E-Bqd^_wtA+_{`)J`D`U5fpS^H`CttvFZGG(G4twYL+Iz2Fc4AZkQ}z<!I8TyrvHR07MS>;1&F%N!b?LlgMJ=b^Pi*nm!*a@pj2QLL&^U@lS`|g4Ueo-_ASBA%K$vrw=|fg~j1a75^gk2qN*1+#Ljf)a4}f@^Oei*&vTU)L$R!1!wBi<S&{_s`UKurAI7$jXptp1p2en2)c`p3^6xOqP;EY4@WD`Vi7q}C?cn8m88v@P(1Au}X7VS<)u&AxR2(dgiO2wz##IXodZ$X2$rIh)c+SSR_X0`=TWco@NDMQpoV1ll<)S3%A6V}WnzUv$nUo}8wPFz<Rxnecs)}FU8tC6am<3vNyPqn6raGPXke=c-1LI`|LnqEq_aI&vKz^5Ez2Gk?~K@C@re9i2A3UH6wh&Trp`=Yni&nVC^<1?wAFLY$Xdijjt4j)Coc~Eb~qagE%zpF}feOK#tSsvw?Fla_YTsL#ou)YU7fnjdVDk2B_`(fAzB~1v=e4nC<BM*qvwXWW;;fa$?qp9F^FbHp=?;v3@`<@)g)AmqC)A#L!p(rOajO|~W`9uV|9Ssm<m)~9OX;Ir$Op_WPVHF%gL~P{8D;w%e(s?FX8;6O>c(SLK{K$_oFZLbS%c(5ScixlmAS~l0!jF-qKJ-i7UM3HJgV>t<(WLn8o9wQeZK+XD1e2f;1)z_bN($Q$5X6DnUa6l&_C5u2ERaukWE+kMKdsJ`gp}Um6S3iHRB#UIP^ddfj%Ni=-<M(Mb@o*@)G(U_hn6-ox7=^$lXC~<Tr|#JlKjOVdTmEjec?~wAaxj+dk8=(GWA-C?h(vI!f_bxes$k&Zp0WBU+T*qXq{6TGF~x0tl;wDgfucp(Mzw|F*D&l?@(XH!7T>Aes$riJvG;U8WphT6xefJXlkkW8t4`N3|ZmD+WD#>uDg5HRLb^oAt}%7PwYiWe*4w$f@3<EfWnBtw{+UrtU+`n33Kn4Hc0t0e1`-Zk>&>vul5gNIDi0hEu;ksB2A@z+2-KD2;W(nzq6Nc=Cb)~UzVcJBTy7lTlvNBo%&KNQm}|puiJTSpClocun%J*!y;3rqNHp`7laqoiEjIm>iS7U38s9sr)-+rvIbFNN*#@-vI@w778W7VzyV@6g;d#*G^_^86lXR!2ilGu*nAfvG|u-okRH`pk+9>^fH?2$1dtm@u-L@fcc2UFDg9<UDXvYl1IW0RhhkmfZl6GYZMV~@r(v`*UXEN75xKVvl*j~AN<ny>n!^^CV_mjj^Z=H#Hl-8nNON?$;p|eSdnpSEGi8k@9|Ff{*IwyLWo*JVt`Q)<pqNq@Z8PFE8-1`O`e;e+Cb1%O)v&sC$X6gj2S`<R4sZSm{K@JWO7%MvfY&$<9k%(1*tbAEwJ`HfNrG-tOsJ&(Zu2d;WoX{l`#K0zkn64o9AMU%3vcpewe}tbX&984Jg*tRb7C3LL4au$c6bU_Noukd6GO>GVohsvdwnm8`a#_}d44e5e9d4d7+Sc;cro*V4GxZ+L_;1li-?-4;pN$B4gwN2?9&6FisKSPuu+Y@Qk{TaGBjeSL@7Eh<}8pHHf^?ifP!^J9ZpDP&x<XH@<*v!_w(Go{E0FCu}<hz+1N(d^f^-)h94_EIVW+P<xYn{P&xT~3W>0f(f{O7{%+K(%J1SDW_V$?i=@u`ZubRV4`Nw}qC9`0NI8<_$<4Sb5k+}io-3gsI3?7pV@PBhF^H)Zg|N;RoY`r-M0;HazAotq$$#BIk;}p~Y(7<dvj-0i#Mu}@RTNS_K)KrP*t$Br;>`|LS-kny#?(J0XcF%@)1c-Nd1uTG+j1;0M@bxd0#??6?nnrCR`E0|$b7q_aldXpK#=%2iQk(33eHl7yBx!xqtyirLJS?>bE=#;e&BftxPGb`Jk`@M&2l^ZVXwm<z|0gp+TYZnO(Mld48Gt_n*}{H<NIL-jYNi6O)t(OJEXQou9%&Jbt7P&oQgvaWzpDkld|eY!n8s5WD#ODeN|E#Fjn5A*0DLXQIN`@(A!X4?)#A8{SZf;Gam6s%Y;#Bj3T7+7T&6P>TUGKe#<-=Q;2Zl2pzh8-QF>EG%ouydxa_VA#xNs0y@Q<;p;?~UkoflAq~=0tAFQNoX%6xu>W9?=J*7GNA5ELL;+JSa&S2i{0rHzu+`-;j$!qJUsxWhe04iKjC6<voQruWPhq~UYvTI^+=D<v3L4kujKlRbD22RohOD&3iYKWYzz<BrSsz3x#|)}Um?-hG3lq!|pOkm#tFgoUfr1g?R*(Z@BKF~DvY5yP!&`-cB(W5$V^KKG(|A%~;-QM_TDasgJr4k4=H?RJN=MVjb%>Kx2^he0bcl!$$#~f`;^_sPBRQgV^=+xf@PZ&#7SuxS0W<nN+!i&#u7Va4<tKt5*|R<@1sd*xblD<JPi0WyQh02LM!_}gP~=kt-=9LY9Da;cQZ`t>5+F^%%1eu@5lR)W=r@Pql4=fWCcQA85nIaU)!zmy@ep&`Zvv|<t$zaCNRL-7{P~HC*|aFGN1<UcVlD?yF}b)%nhuDvRtBglS_U;m5^+5;yI!lRrPEiuqLMcN7I}1OWim_zp5*^dY6;+tAsSWPByX;<Pd8`xvNHbrI`=*Jr*mF99!Pn1H5&2%l6?_nVep$80bc=n&_FH2o^BInmdPzbukEVPhToW!y?`{tFp0B+Cdf#-MJsxWSAUXu)SKn|61a2fx~ojs6^}88?Ql<j)ij)@F)F50bz5Z8aJ*BP=7&vMD%iLvcHS<8SLRX|bjhd};*Ex3ud>9Z8&V6R!p-A`p*WB0`V^PIQKg1|JNk+g)(jaC+m2oW={D`G+Pq3~^<Dk%q4T4jjYcpoXFcagtK27ywtU*XN(DKA4NZ?cvvOFF5Y3`!8{rY1+Gm|enjX_0oj-`RM}{D4K3d;VxeY0#eBns|F_ULtz|mMjD7Z*M*t0L~K`~6R(g4rLpJ{Hdvs}Q^A?1Spmug6|d!pN>X{vJOon56-{oD*WC+<lpMdq?sxb&%9jcc{n#UiAN>!R0jwUa$=Z^sonkex3&HdvUi557<vh_UYrEBIY!Q%nzrwpeiRBGnrF;w-|uau)$!*o=N+g6VrX)nYpt{~%3h#U!`g<VTdcYBLHFyJ$;BZ2RA`%ubB{o{`7fK*2?GA?|a@;+#NfN_%6&%3eRh{icG&)&2dFgIw}gn>1?2X2ooB-JGc9PWm+u_FqaiJj75aN}vg_91E<dq3UGzmJ6WV1HZgTO(@zqVW-A4be`2d$_d5o9?0*dgS>_TAc+rcJEx#X11_<)jqWCoZQ4K`wKi;_?6P_>FDj_EVw{Cggq&yICzjBn=N{cOvdPygYvV3)c#6#6PJJNCJn)sd;ch0Lz+Ru^AS|Ak)2zI>k>Q7AbfTb#@FP<riVgJ@qyva>kRM8bms?Lrq9_gx^_#kYISow>@sfno_7hnhB_X!@GKYdSHVX->D%6$HSXEPT;v-oG+gOCp^1W)&I#T<tod!Km6%iT{dKjvME0Mz)#~7CKXUFW%XE7@Aft`zV2|J{lyhz8XZSrdr)<6O8kETk^P4eaNG-L7!YY!5XXYD9&f*o0PHLWLhW|T<RRm<jMLU|jL2lT7=m`e^8%1zP7OqHGcX<_O{UX0X3xGvgYPGMwRKTOHz(Ay~`b&apoM=R_bb4$X#XJ|I3E&PWzgsJfshkv}L-a$iY5*Q1#Ybig95IMG+m>o%f+|E<SO!^76MwBh;?5!u5V%`$2gxHx$TbSmYU+(;FBS270hyLc&BDa+l05xVz5?eXfy%dVa?wg2+K3o_UdZ&us6_|^6v(@N^h{Ca3E;Q~LOR(40x0m@<Z>b0Z?8S)(t0SbA-@C9%c6p{>=|r6C?Y=r?5X|2hU?4!Hysxp+2V@@gSadVzy%2)0g|H=`IaQ2M{(@Ud0tQKs|Ak3@W(2{n3N)L1iK-gm=OMaaC;tR*=cg<pEN~!-UEW2iIE+C>KRxN>V@?R)rDm4lfbA&oyn{rqu|APtrT!>6yx%R`Ty)%INdYGW#F+r*5N6UFK(wP2Df&Ak%F+gs-O4VKc7#|&W<bd+tn$qn0<_!%o#K!`pN$b_%XvKt4=@>5Njh6VXF#n&vgpz4mO2-R>>+(O9NxoYOCo6A(i2--<!;-F$cP2ZT4PS}t7PtboXZ@Hz9E^ZAq@0a|Nq$oxTp=LCMU$f!&TX83=wh2PH)7h{I)D8_dbuI504nk3C4q6mp3_wTJvfkHuzmoG4BrubuDVVQwCv=$2<^X8y4`=C<9#xLb=#SWZP|1?`b1PBv)UNiGDs6`C8n$NTO^n>RYEvo#YgOHKY^fWqT1|hZyK=`&(1j${CYHF+YluQ#gcx%%H%am1f)UilDeg>6#Ff_uvODJLvzV{Oo0{7V4a79GPGIW}>8FB(BPsb4#oJn6Kx(+rJUS0IxTe%S9#itWN9}5bFIxzW`gL2%6L7TrE}C+kxJ@#9H$ZuT`P0?<OJzp<p(A)@#g`03d$nOH-*&M?kKLnZ;A?HHM%Cd7s+?BIhx%?W-X!r#ms4?a0<36n64<0iC!BjIz^SS_(9Za2XnPI%eUFCk_m;T!D2$aH3kr>_JML*8}1s*~r`vwilTc$fTU=jylVT$mYM^r~A>luN|sVPB@s<0#ep`_>q%8mNv~NMOaB6kT0C(muRB73pvnLfLcWYN6{TS{F*2gh^_#Z3pH_^`e`BxL`jQfh52C8SeJW_H0G6KO6p2q_@BPg5-j@zmI`j#qJk+#$}VGC@ENNv@X^}t$Yan7MrmdK&+~odm#j)ntg<K)Y5t8WA_H!2sj8F#zhj(ual)=A7o{Wj9tHGajbnRwftjII)oq%=>ONUY?0r@e4GRNue;U7Cc1V8H8TAby<x=Cf4Z2j7;}RDy{Q<dqiL4T|3@3JDAA>R?P^iu>0#YUDOgYqRO}K<#J%3$O5qwCb(%eD5Pxy08Ug|Sbkz_WN`FzL9NglKFzuhPfX_4WzsQ_#4;K!xeO4#_jexy=mJY())Vy1I8#9fX@dJ-+AMC4WT0#=nrq&CU1gxv_q&|HNUh?W3HpyoV_VB?(GlSVQ)NzqeKoOHs_{Ds7PtGNe&h)K|>FRSP0ZRO7`?>~%t+#t=<%B*M#lFj+KbW<N_nAztw#V00Y2v_ix_S#A^z1KXGh-^Ma<>guDV+Y`k;Uz{GiP7}Y+Vr%m^})X7t(3AdO)+<h_n^B5Fl#$D*{c^jcGR%!zTEGMf7>^o@PutXTc)2_$<}1M`dI9wo-%w+f(c;Wr(+P~`XPl%vkNd&1M_l1F5-<$iJXAd{l=AHGF9;ZtmxVR&;zB~03f2YytbT}!Sk|}bx(UZm`<%_uaw=@l9gj4&yx-1=hdT#YcDFw7T~7g%Uf0bodDphFpjKR#--xFL1T|FTyc)H<%c-S4D&zr(2P$@3_^3C?<uQq6#j|`#9txrVe&yuUQ*&0KK$I;_o(#MO!uZ<CrGpI59Ivx;<j%}*pBi~o%zUF@kx+Ko#Z?*;qip+k$MMdDWIrYt(B*eU#QF75iPHCf|pk%v-^t-yN6;9S+!59l4}<d=TNHE+FCxy-iO|*@EKgZ@=r5ZmeinPq?>%m`SSOdhT`x_yvh~65Wqyz9a0SSl1tIHh5;vnVVPV9z^aFu*0yu0{uvUyZK~S7m06e=-QwA1!eAJuRLiyF&8+mch`)R-Ju)V8xuhRhq9K(~qbj8$mDZh)T4<9dvstsCXZ8soQh0E+VILwtTtKVW7Vv(ZviJ6E_ACj|%cJ7>8W))IS<<jLOZd`Tj9*Iq#;@98g7B4m6-zf?Wn`nQ3+pjd=Ol%4?CACfn7m#>PcDvq9vJ@-^7i(YBK2kr4IQ-B9qI`=Gu3@lubk&tuV*Q#3(!wZ<WT!qpjeFzFZ@E84ff2wzhR4v*0P>d-hi9a;+j8Izvw4ngGDE=7ERItxyMw7R~l8kKaJB_=ShVFzA&^FP$&C}x#U|9yWJ?x4(Sae`mBP(<Vgl1;`EZ_q;Vy5d2ItP13kSd1$kY&G)%0pqjse?=k%ZklWHLo0wzn(C?t~V-De=_n`Nni36N|0!yCpOv?{V6&L)vFM%t!iZWsF!RPx(VJK#5u6bB`C$AlMJpgs{@aF_k}no~-NRBWMI?Yt=*$^=k|vNEPuUHV_hCtzA4T+{*DUt|$H5ObRY00000W&Zh5in}cMbLqMsK#SL~BZ9a?FdEN-{r?qHsVY@vdvp5Aon(?Jr8gz%bb&Yl08{|r5djAQ0RgQ=U$P;S0kf9oE#Jmpf6JHZOtL1H^lptE35yJ2)c7E8uH0O0mNc?ixUQ@M(QQpK-Yl=94T7A(Gm$TEC8?xjt;gYLN429U2|5teA5Td4J<n=+QGTCgTcXgEHdC|lh}>y7xlsH5#poIaQ{z?76p;`N7NV4DHJgdzq3T$EH8*oJqpt*H91o7Z$B<_8v6;-2=7bh|pv{vL&9GJAmO@5Bb9WtJJ`W>cU#q$pIV2?41TR*_YF&+_qtkJ_f$Zu&rrvwfEFqawN7I2mDdl;Qu=kKfGb`+2Y~e`W6WXjaIn0ZhbE*`5H&fBfCB$hO3D}vDHdYNLIBQ-ul2ZumDTFoMtaHorGC={%&^>l<OZQ#xx)L_YUa&X~8yw933$m48w8(u4y`M)+0m|d#*%~--R5oVDle28yQ&%R>s<gKGf)T!K>RKmYB289g<MP|xA-9R>!QL{{mf=`5QW5X>7TKhY0%st@2BVo73<L>TNhE!;xz0^DQ8u$-*MI>Rzd@#9RDpzzFp)G>Np?@PXf<s=P}|m)wRs}>A@tU!2j>!-^PvCg<F=mU@YgDYl0OT!TXZtW<>PxzzdrRlc~M)0%3I$jTGZMsEm)xB)Fac@BCW5bNy1o75vDWbj&o|CB$YhREZ<Vmmsgyg2$dH*3*f(fu-@EOe7UTlLW~r5T#oS3eVuBS(E~STgb4ZQ@wIk=fA=RFn%P<$yI+KnU1l?&<<w-_Bbw={{$t3R%Az8wqNJoH+v9Z3Rg~c$(CF`oCPsJ3zMl`~7K3enH-<?}9Rpdn(J!~!1^mb)t#tQ}kU!(ldy+k68+2%D{V1#*;okEowUhww$>&l+E3W_5mnj#VI!XH*!z{J@kmuHW2MQFF_2!Lkv3Ez6{Jz~0i`$!ZtUS+3N<QmQ-J7ZsRVh%P_$>e)T2wAiQB+CW)PoNj05vD(ZOcZ<+Ed6YUvC$$EUkhE`0B{}l*hvg>2CdzgHS-<v>?@P0(mHWW^6@93s+TQd|1y*laCY#?%IpC+=&kwW?n9D*iypJIua~IGKV6<aqo^on=*NF)tf0NJs4ldcj=}nNJwDr_kVQEkN(O>2eU@iYs<f@QuE^d(Ge$*j|&be&06jDlB<~2dhx!eFc7#BTaWKizT!}wTbGd<xEZ}x$+Fw4wjdB9V6;E%=Yqz^{UzbLw^>pXB7X=azmFVZvU@wq2;a+CkqteP8IK6VFbrGx76c+f@UAV@zTPs-t>J6m6wLdNVLL<p{@-oK|F3X&o9Oe&y~fJT3baoiEB`*q2Yb5Wwv7(btz~Wj;h$tOkvBK9fsd0KiT`4W_ZQhEbl;q~zkj=miW-NJ2@g3MD)fE<l-8&enz!8`0fRsQ6cmvMqyceEB9bRzj>vxWpa>8O(1Qv?2hs2l4pKBjA>#}I48Q;k3<etj)E&qGVmYsfZ$#5G)T`)NEIom}iv4`sDFvQ|?4UgtE>z57--~K{c7LCW8Np&$lK}Y29d#vLtU#wCSn}R3Pgn&T?o|U;C4K#exohiziX;ymCO<98k5YuSDpgf>@7T$nc1xh>zOHarCs~iw))g!4JsqMG?8kxZC=p%)s_SlIYz;&FMpK3i*}8@t^V{taRZ)r4LG`vFX2a?qN0vk*v$EbZBlO0iFt4FYkf@2tOGK>}lYjLyy&-z6z<Qdlx<vGntU<C3FBrF1PqvBI`f;|f!&8_2S-4$=NUt#Uf^fDovTo)7gNu&<h(rhEz=;H8#M|(isBQSLQ}cQ29$EpMyf;>n!V5DE_fr|DsiBZSFsA<04{xq;eo5-m#NY^jMpd1#pOyPJp7Bu7LN*fEtV89qdFEhXD&gltpfdKMQpmf`7;k$Ygtjqh4MDs|_+LcBW^s|&LDDF-LP}pta=(@IBcS<K)f|yit&0E7x}#Ht?jaE29rI0GDpf5w{iX6xl+5^3UwAZq^|vQ+90WOmk|PLygN(iKq%<2AII9hb2?`i*CJ~+Y{+>ciN`k)6rvdbDXiiLS?3QG~epXb0`_UlMK#QTuH=DDBO^I`~;4+!o!ZE(kzkf&pEbnsbJJoA23YmljcrY0JdT;}eU&y^w3~a3d{A3|~#CpLZaW%QT)l_{5)JY^X9z|^?SeaYdl)FX4_sJR|0h{Rthf3r~HyAVsVdU^H%&NcpQhINq4vzpz8|3{R(RDNB)NVxrCrp~)d_K^+pIvjqSe{8ohK%YU@a%ILv5?@pLQ6KJb>5-4QbrHbM8(iE8lrLQXBcL6K6kF!b0a#uE~eFP*W&B3&EuRaM4X3eyey(Hw@T=@Z4+Rn-<(1h)(OQ!nsr2cPH@exS4LulbY@v*gO9E9-5b~zNG|6(FxCTc6c6+MxLW;=R+-x_kmzx*Q+TcH8RIRYye^t1{w$-{f`?3P4fLh6iNAT=Tq>_rs@Z}ANU29hZ$OL+tl06UgtzXwWUdlsE+iki4rGqWO6{`hHhf|J)19Z3Ex-A*CG{7=l;HBAVQw^Lb5%CpSMZ7B5e%;iBDcBL)^!9K@Ik`%DPJZ9F3On@lm1HBQ&7&H0#E6wvoIZ5k+P7Qje4lEwm6f-&lv!?i-a7nA82zB*TNj$QdKhgT&Bt&6{ETbEUM<r51^lh%pgfYz}6?5%A5M0SkjVtdvK8%+S%`Hauqp)g8kv+uYcQZO};*bu*$e@rw5!&&L<>ARULBO=9V;GUp}uf7sh6uw$Rj`o~DcW0fQ=sH#$jvT5u$CIwiRMI0+k(t(qE#(23-0?+?3jVK1?|P5LhMcL#XK1f30NFI#(u*mMev(YJa^O|2)-hbGBMA_KFq0on?h#SIl(ck84iC%?_YOImiyB?Rhx=o?e#eBo?h=(Z-avJZt{)T`>3h-~^48ma&9Mz9qcZIHGZ981>M*Rdvy7?^BWqhva|JgC(J`<G}-^2778PQ+eVWfIPS%z16#R=Y?yt4XoY(M8Y77MoP`>-oaL_b{Ca(MBK2!Pk<ffbSXY@dZefgglN1*l`S<3UJ}D075TPU}{RT%?!sVXjKKM1gs!|i``b)i*+l5dwHlXJHQq=oFfo`XFv5T2c+i8>P;>L3M-i8PN+)T=EN(cWs6!?eeZ#f!2Im#f@JIPQ-GfY3e*W8#a;ixoi=*=CHJ6)i2J~EV{!)D9B$kbv5$&xH>;R{cZXco+8@-f3BVqMiV|}*<dAM8TY6pjmi~Z{LN2uV`n?EpRY4{U2LG3&o(K$*SpVk^wW!-&8nR7W?m@GNzG3L_Y&&q-$e73)%lY)O2Hh~-JrBj~S1wQ$DkTB_pTkBT@Yk6AyE+e=%mRV8(#$UqaUl5a+ztNXKshyNRFpCoty|{_k$vGRM0_1f^yPImKyZ1EcUg43N&cm&k9$B*G-$;6)olBUQ$%zYc$XrpcgYF&s0|gPdL3~{$SQ@;Mmx#&l}AJGRt6?V;5yaQwnhyV@emY@g&!Y-ZOxjzYuVCfx%a@{zC$#Y{WwMQm0Z?W_^}?VgZ!9T7Er^w5kIbfMweKwo;9s~*rct9CgJQ+`=qHo9Zh&=&_xwzOHR(1u0FUlSG==_$V!+27<=pxY5+n=0aNZCNIW}w+K2MF+Zo&%-+n;HPSHfF{5auMn0DN+Y8o&a4T+C?4kpe2!waHEkgWyxX77!)$ITdg`{8);w~&Kxa2gG*HQ$-|1bo$bi^hu=N)mKqMawjsNj!otQ-uFS$lVpkJM+2VD>IyT>r&C7aYZPweF}cc#2A%CQlN`r())=Dl8t&k>_ZSfgn9X0nA}#;2O~PAtW7{L_Oe1RJ_b+%9gHnj+9w?|W8?DUV_;MlQ|j&2h@_!F*(qVm#&_!ni9EVXAh7X!PlwT6y<?GbrCv@dON+}e-WlfFJHw1<5{{l33FLNM1U`!EX2p0V2`f_qzN}qo)Hq0oaVFTatL0@f>_9ZbLN3Pt3Mi@!`vZ;^@QOe3nH8)NRyi)z6341FtYsE==7ea(wCM12dE&jkb+}V6_aXb$pz_N7whS341F|XL-Zz?#KBq)Pasad07n~(Lj$GcRiiwY0m8S)V;&okM4}V6h=kJ?;E*?lzYuPbaO}$t8uV!y>3SLrFoCy@k3KX2rbd1x_f^rnbY*q<OeQx+>$0PCGwri(*7BJYPqASX5D<Y317(WsXN$%Y65Z)wxqvo^@nKM@qOsG+A8<Hp&{nt36d-U))5AaK-+{}(w{FX>ZlZnt;6xeyas|SsGHr;QgWD$3i2%_G6w@Ct|k&NSoos{N`()pO|J+f^!;K$8F9W}XxR{~cBWpx2zk-_~PGnt}FdQl~t;TcI$G)tvNQ1}+r^nyuY=(xl)k`ge;sS3hpmQXO*8!>3vKz*IpJD&IAt@Re%u8P%zAsYchOU4LM>c|od1>Pe_;q+aU^g}l6M@!_`UE)AE$Mb{R7JFp8hy8JHXr)tkSl}WR8xk)>ZUrvbFmR1grDiCXV<2NiRvRVlQpZ}1)Uk>cAz9OJjxVl5&%zzFd083mJ&z%l(fx%=#Hp<tY$84y(64wQzzJ$&&lnK$$O#JhjTO1Q-PE;_z&00Bz{mEJJ=@D3(K`fyg}9I~%#-xG1B{=xIivC(J8bxf95MmRrAQ^;ShRze)X<%E9~*ahie4Y&f_Vy6#9$6vCad2e35gbpMI1RpN9p9raEMS82qLJ7I^17qqKq?CIgzM1EtKD4i=A=e>@VsZ&hhjCF?Y_#NSphf@G_9f><wXOvu>WMd0p~UuC2^jEz)YboCFvNBKpLGM*>7;qj@K*ajfeWqJhlQgvHru#k{E>cD>R`w3ShzaPD6^Kds~fpkJt7GyFxVJXz$;8vP~b7hsm*<jHPir)SKvIq5=gLe)_>nC5GeL7EWW8M7IQ?$W#U$Be!$B3(`w#|qzT#&SpiSR_LuNtRrP)gFOwMJb<q#cH(bfk`6*FbEs1$E<5jGGKJR2R9jcToI7CiW%BE4+>_e=nJVC{_a_X5Guk${)Yd?1(_8U$cpV9yv)}xOE=-)B;<J&WVlWik0gs`jDOJ9`Xww}F&g0_&{5JWwa(fWLH6zz(>_506H&F!G>Lb_yz>sqf?71zg;M?;#$pLLSjvU0)G*w+8!DF2HAU{reuvByf-opp|M&nf0sC=+z2rG~%_X|>T$Fy9`DyT>RpN;{MJ#HN(<GbZJf_s8aM`t|9Vt^3{@vKKanYriS+7(yjRmnuY|bI~0Gx~EDEnyB3;Bz|$I|zOLuS=Sk)eq|$h)*q$=I__sm(x?R+<N{ZU129jmVwMB}voU6zsKi`wWjb<|3of>qR@%s#Fn@5bwj&%Yfoo5@C>v88Q|TX_l&~M5^Sdb!Ko>6o6<F^3HT17!;hoKSDchbh8+A+`9N>O%H+?^{Y!Rz}gcsG;w8-?(XNK;A?5Wn$>s6fpH*=;v&=$Z1R&0#4|+dm~ji~{4}e-F=V$b-<y%a2Su<eW4KYLlJoO_{8;P~07z>Rp}(vLyk4bs5p;^adw|I2E4Eq;09bd_mdu#h#v09oA->lvKKrozylap>1#Adq|NORM_TxwY7FkGd<;y6z>yZh;E)h8HJ5U;_)Ao2<t8LMW`OD-;Wm{bQ(6e8~8P#}%TaE|yU)}7I#_&f!(QaOk`+&sINf-gY>y9Co4HM!-^5?y-V}nKdj`N$33IdB)i>mr+9w$W2i?cg{$iOd+es)(}XRQP==wP&^f9!!R;@OnoYW1QwMa9{DE(`v<=_30tdi_@i*wT3o5N`%-Wiar86+OVWs4pR!&N1TI{PYWk*!dEq3Wnmbo8p%<ho$fNG<tBc=tl^p1M{*aOCHHA(o37AyrCx0s!XwYM6%qy-#_>21LAf&&WiD{D$b;zehts^1V%~O2iwB<7{e4Y3%r&R15*TtR*VG{Qj~^4s{g3%6P1oyuh_mp3<%}rs1I6^_|t@#mmy;$u*b5xSZ5YtBK3d*2%UllFnpB@wauw?0dO=5wWqYrQL-zuUq74EtOi7Y&0#@t$E)!{Z*uT#lxbS<N~#s0*&<0!Spte&A4o+-qWiK-Zie>mk7EsKf-Y)+KU2gUyszOnno;Zn5=Gt-5Juwx7+ZXlFbfk3k^%q-YxmXYOPh=`I*zR=z%Q{>b-=^)B0%bjf%jf`8flE-SmdQXuUIjB^j2S@)MEw81^bY@U1_Fh`=h(p8VDn3qDfb19yJBi#xU4CRY=e&MufqjACwQAH3GyP?hFgi2IE)Z-Umnfe|n=Y_+)NZqg1)b`v7)9gN#wAvg0r1_f)c%q8$9S=CP2Szd`wL!%vgF>{}5F_zhO5G=YcQ(j%f{HW>BpBXSZ327bJxnv`K~78F!U<SeP+B$$Q=m|$cn5V*nOU@ic8AmRXx#V)RigQu|`3DP<uk;7Us>F4InFH$oHepF|0AGX#RwSnA%NdzeY$GEjsg*Mzrhs;UPRsZgJfJTfH65#1@(PD?zdV2A2=7%NvCn>3fwi~@tJsC(FdM?<v6*WA#34$Uf#6XZCn=AMQ0k970WtTUFF&_uVg*hQLI*>3=s!QG2w|YonHwHT^D5?JEUy!2Wz6`(U@ox`-yonh>g?*6d$%d%VFYXn*YtRPr6?^2M+$n9GKi|`@!-n3uS8tCZlGRkd53{3fZ0};X{LIA_W1!&|G5{uw(FOu4K2$09Xv7-b<gGq1&_ImtukDiQR3=*|8McDCi3tsQ?$PvfD2*VzVyw^H@e~*eVmp8@_9gwri{hVwQO`<f5R=`5q)c!T)9H}CNy`{4nyG6KWiq@`*>N?GOo4A4BD)UDHy%onDNON(Q5NIB^8{QD3U)j`S^$HxEp1s1RzoUA2VB9Ob7sWJ*x!n;cVEp^J#&HqbIgW320p+fe=m5;moC$Fp272X!QhwLDF}Kc2A~hjb}I|WF*pQC7MHN>SAiZZ`E-KQx&&MgKHJ#5RT#!Xf@Meud7`%k&aFaA0q%v5Lun-a!~$>Ord)OfH5#NFYZ1<@XEmV4S2{lO<C`@SHI;)aGKP9y4e(CI#~t|@5_k+jiXYbtIFkgbF@xuBp5FGDju@z2S=6=D3U0BaLa`AW0TmbNqI`(g^;}x25L%qpkaElZ>(3Heo8P^vgC5{FOsG1S9eeiy%w7OcB2YBnIB2`%NszNCtpN$zBbsmSH1j1yoTlytf{6i33NOCdGaJ|}pg&rXLPLla02>xtV!~re9c~5}&i{WMSQ21@(Elv}Y@b1^v-y>Vy7F*o46d-smEbAh-HkgfUpHI!d*zmuCI!%p`Jk8|e<1{3C5E{kz!)c^ls*Xlc%?F0sA~n9;hI@^hVZD)MUvwfoK<y*jL}T~$D93KIO^o@2yzwJ10DW}XT~b~c$mGWMIv*<a9m}<7<%<-WToQmgi`Uasly$OB<;GS#>|ONT&yk^sU*q(TwPx1vpXc@&O@nO_AoG=>O()dZZ(5)0%1kM*I>Mz7<J_kN;?|R7tWz-QIiCrF|<ovPhL=nMsmsxidyhRC0kfi<E#Y5g-G*69Z1j`HsKS?Xy-m@N!!er{7_;n{*AacLmP*{wkf;L#5aUow7V*Ricmg5Zb%ob(WSpHWaTMwj9sT#k@A*Z^UA&=W3^w-BJa0GYmn!m{)X$CEn#r$Rp#dmvFZO=P`s<Gv(k?Ex`}x&Zlv^`H*6fhERUBD;DG&lDZaXV?BNcE^imj%$2iduj+?ghWL))R37A#e!pvu1P#}g#6Ogd?1;X54Cabg&@|-$_<9G$t%pPg##;`<~S}z+BR((D@aZunG<byn&DY$L*%((gk#m0&p87>n>r9<YwARkGDTVdSh9HLMT#%p~rqtmVVlur05DN{?25$LlNjZ4e(AmXjixJd%23Zsj-wtu)Z|5pqmWBJU<mH}n=aAlxNPeuScQ@-gyAp+JZENVvy1KwzZKc-fEIcG>zYaLE6!$Bq+i0^d%zz)etHuVtmY3{OnlY_O7!~Q%Sj0pehM_e_NSIFpj@G$dtJ{L_qu&vG9!-ZU<9N;z<j>M4PQK>4xZSPqx*b{szB!%n|n8Ae(QIagGPe!K#;cNj=VXHecA2daBI(p>_y9)k0W>^ViU<2i{BnIsJ2oNM81<6sx`(E_(gvt-G*A!w1sZ@J9t-*)6!B?gem2zT5uwFZTPD#EYfa<<4isniInO`atfyB=tGHcJ{2BT4JijgyS#Ar&;50|X??p*hOj%}IuoO5OdWkk70Cmx(xqR>x{5IXm>c}1b$!rUwf<u%MQ@12l{&g<;#O3dYGs-TNwOW>kU<@U+%H99zGBI=)VlqXRISb`SCS}xivmo-!sHQd)cr2YPZ5#EB>;KDIb)al$}J*F*k980)caV*=6$2}vI?cKhDW;84Emit4q2)2LWtC{3N)~YG7Y2vmg)+?)GAx^lvHj)3yPQhh>G;srNrqz^vT_d%s4c_jQh8lj$+)yj{L%H>Z_6HM?qm#MX*7$Q1;uLqYXF}LtuW7Hvwv^k&2uw%p#0U)`Jhu5CpzmELUT=W2+#5-GNAdfFU>6&aU!PX^C@k=bQZ{3@<WP%}@)+(X1Lk=hRaO~wd;gldvaL>^#4o}mNl_45Vi>CD?!0j!%u3dao<Lq|g&2&jra$-uF^@e5%9-IgHh3KRuSYLqnxV(18E4EtJy86?dJOF2{a|>+w<T%iP-IAFCrDQ#Z6ZF_5rx)DkJ@~W3aZRiBm=y<Sx$?aMB1^Z=HY8LbPo(Zbu?`^NOy@lOo)e0G+xob3J0*od0pR~6xc`00kO~c!G-NlK}fkt$BjqGUTCyDvlYvLS!(-b3~a1{XW_Q!Ow2tPj?cJ0<0XI`?LwDpb{;Ce=Rx3xVbt;(fOrJ|nBg;_?{@ABJnW7|Shj)zXuPW-{L)k_^4lHk1a`Y!GXiNiClzj$s*$8~(xu^88B-Mk(Zfl$SaE-nVUPGa)P{2+^a_>3FHk!V@mmpDXtfK<1GL%e53U3U%@>St;o=CJY7E83DgloQ%+Q#Zn3b!T1gAbmsAu~GW5eifirQuO6wte}<gk94Sg7D+$@ENDRd6Q~LFJsEQhR#!4$cx3LC-bJ1(c!&8#Ge(AZ^mT)fQ(%UGJi4V+FUl9Dj~SO8<ic93C8Cno;c%NKP4CYD}OBejysWN<_XO64W=n3lQH~uO=D$ds~ZoB9_MoQM+V#Z46`{^zBA2T4e9E7nBVRK+qF7afnn&*}Ap7iAu0xt+a7!-Dq<-?#vCG{i55<hAe}TERzcw>rZ2Dn+3w?(xW8V5IW{uE(`266Z>fm8o+h{m(hX|10{o15}-4)@JP?PJ^3I|=w=pS&h+5p9}~ezz$m_^JqDv+2I*6|f-&Y>p!^u=HMyZ(+32+9S`F+__;7j%?<{9gs#b^y&d(D9br8UJuVWk{T$TJ39Oo-PQx_p<K`<_s*jVUEbId!0@4Rn;M^J8mUEyl<7i4a=twGt#dgZB-xT0|ln5ERALDG20kQ_zyB_eGP$Hr&+0oc)$S$my<t!SeDM5%;6t=dQz8c^V<JW#ltc~77-S~$LrEpCZ(2qF|!-);u$mPnA{8{;gO{&t8ZR2dM6z3-ti4?_?wxhQfRDH0)&zzeLZLF9T>4}mrWW5AfT8eHU<6)5CQIo9GncQF)0@Im|qs^b2qk&zcqst5JVuTA5&2V!NF`FVNtn^aN_P-!H1I#viZEC@DWyUkHDtiPp>Qa1+h75aaNXtezbH)U?3%y5S$UUo<t-e5SY9N;(*hT`sv)9j`iDTWmXmxS{qAhYs&(4tW82W7S3ywn^Q2n^QcZN<8O7<VYofgkIF3PK5?`6_)v?=3q>&^*7H{_#smOLHE+I&3&S9qCLD+Dd$Nh&oPuR#v<ciW@8?V`W}?$QEcmJVVMdfE9cDtxGB#YLq?BHa<KKIz5tqg2z_K+6{G`1Sa!u$u|$-xMDJp@m*XCKH1<=8)cnYcKil-Xw@k?qKk6J=fj-I)v2S-M5bh<0LC8g#6uB>j$=;)nvT8m?d?xi{7@Y-4BrkY;2hvJtv1xfD-Yf(8FnR@dd`&G+`#@c<&E%KI}*}G{*wcrjoQw&nfrk&kVG>c0K2WpNJ4!)4M>HW<V{He@75%7<TD6I6An&#=oJ7UYCZ+aU<_8nP{3jDy*8;bD3^GKX|5H#R~z2|w!bvE59qcr4p&bGmyEK6qQpbGv7zO>n*Z0jY353fvB@cd0Ru&)WZXoA*IIJ=sm2cz7EpTs=Z`07k92Ym_K~+@75diF@abzX!6#VK0>1?ln^M<HdbXSw)ONFgBK{zb!RuBqT-}R(6$BNN<T1q6$u0GcO%_ull@J<iwcM=W$5KUpnsZI?AO7SpAx}HZoI1w4*0R;|$deaO+|s+uC(Z%qHs&V`T1Y_iqHnx`jP-k&{*wCt8v(-81#bRCaF~Gx0{!u(<m~Gf)OH$!jr5*(g#QDV=XJ<)?S>6T6=)z5pg*bPpm;LP#~pq#?Cx>7Bl#jik||p=cmcVFp%;yL{G6R_u4|9ee{fQ1l+_)A%5$7HQAb2L8X7DSIlJSW0F<V8;ZhkLFtxLA<Jm)loTBjGHrq5}%BrC_(CL&v{+P;(zAOk8gSe_wSD0S^Y8YcvYGc(Hx6^32q<JkiddsVQNvAWSuqZr!?S`&O1k#6gS1!Qqk)QcWdfn+WXhY@f*A1YEA{Hu$PdSGzt<eX2@(8z?+67fbToV^Jn0FvY94Y~wF?oC!x2Dp<O|Rvs_LJxU55>|5G*;%Qnq3IVDy{Y*v<dR!RLg#Dl41O2{ccnRwE8y3f(l^!@~2ktr(w`ewukwY8wMZVyJqX-%ECl*MtDT-1QqXl?RMDK$4}2<fkBlckAowDp7EP^!J}mZ_=dsGw>+r{mOLceNH<2mBZOme&N2#s3E@yG27!575q=f&ZKlAafuIbZEaaN|rJZrTtNMi(*28+oE(aKY2e8E+%ikCDSfBN4MuZ#`RM{(a%dKQNB@T+4klp3yg)PGWg|_4xM*TeWhmN6=1-C{f#%(}iB?8k}&k%=dv`!Lyqk;RJz3b^W@MQqz=^Z%%%Atx$k!sL?`5%A6G;)064gWJ_l|QF<9NoE>CA0-a=JNiG2$9`V>laRR8CK`RFX|f>7aS~t6-ZOi$XhfDi7NuD{_tvjF=<+$G`C!kngFscl*_oJf#Krxfd3cTNQt1`LLPam8vY2%5of@LHN9KWfxFb$b&N{0&q^^stzvp&tA(F-$okKYxkfVdoiZ95#Ch>UN4A!-qQyp`Q6_II6988`m^~N*yQ_)gQY=xMY|r4=d0;EQ<H87v_J_beW%J$@mZsno7H`)4Nnq@=tule*>n&=Rt8EV<6voIi8NlD7FgU?yti^Z01jKp#-+$R?=Dxa!stN3?673Z%F;#<UezWCphk3*xf@oPj2@wgCUO=2~ozuRU0{%M-evcIVK=cFH1=@Yoi;zI?hf=neJ{pjNv6Zb+G~IWK{CMPITIT9Kz|9_-v(77S94JORQf98V6QfQqq2tyt4#=ZZC=Lwew4Hjhs2GQN#)*uB@TmQHiKR7Oz@WW2<T#Kmcuuh7@52%eftYR{WjvNki$OgdgNSxBhv0x4TnVE_Brcnjo9mg2HFbUWlH5i<)&!!6a@S@c|JtC7YZIiEUqMLYu(?}wUFMZN4Ms~3GTG4|vDO~QwDFjBhhW4b$bKZX<ID}6lS!o}?N}%ewh|B?sZ>m4Yr6yKet)P!6zzm+Dd%;IKl;kKWRNi1XOgEs_q4SVL+Gr%0p9!UwkEbW=l?FwAXXEZ_zNc|Wofe!<x<6^&Zdsjv`(9hpDec3o?sw!Z~`ni5%g8_dOk#a%Yw>bN4Bh>e}#fC<dx^i(C77NBf3c&&Oa!}y+P^D`mc@gJYyqz&S`D-91|BHx2P^1(bv<d>XMkO!{&3ecuW&RuGKE^@g3?a9bw`(L|`Ze5qPdvy8dV;!emL_$r5yih5SbbcQ+U_mSD--?k9(OljyS`ecG=~g5ngI#_nkKjcR%@G-|M~IU1T?L@h|<Vq?<|K})PWXGDPRiZeh&aSNqN8;TZ)*=K4P2haKJ&jM#l%z#t`7tpWSrI;~BIS+LygNG)2R4fegrGws=F{#5*zGhpLsa4r;8ax9N;lYNCtm$cC0@*-gL@Mex3FL6rrRc>8FikvWO^yVMqKgQ&ws2+J%`kJV-&OSy%-$swjPKM|Q~%DIzG0!3;`fjoR6&!;E8h5~ko^~Hz+{fo490`zP4lYv;8N*(@V<5r-n7a!?@SRj(>t1Gnq>+LFj+2`3ymG&VjX1M(vj*p_|d9}{c3k|_9Y}!*mHr3)9B>c1m=OGm*mP&5y55&67{_ZpI>ZKq&3Iep=S9YZO}xF%eG!a)991SnoYC$<>^EO(k%z$UtD?4jFLXt0!_a~TnRE9B)GN&uFL_}0N3RZK_JV*ZVSe1<p=eBJ?s`Zp)BsWSDDqC@_>wlVsFp-ezeO7fr7nEm7Bl()3BBrZ>uUe4Kn5NJR3Q0aH@GyRIw5d07W#O440iti_Cs~;ic$r0fH?GOp1Y0%E3=E;xI$EzLGu$_WGdk$B8T}r!WPCR!$(jiP7q9I3188)J&30LCb+k+M-)WbMZ$Gl^)b8tg`WBdI}0v;ZBAE2z7F(HUKSVcWF8J#o7JVbPnh`17aMSi7Df<A%|{We4Tnt4b_E6G6tHG%1YCW#mK`PKsui%VFSYWlf!Do-(2lxF{Un|>ZEtN&FKMmg0_59&n|obAOJ8F_CHv^bBz~OPce})>d7YSy9}2-JNtpo5uT4wHS`!WJIFKpOYcl{uO(}%Qp0Bb_q_<>@oRh3Q*GhOxB9y^-?OY0GF{+w3yDkdkl&0?`K{g8+Hb$8F0r&XXuP4NBbG;+vDL~$7zlU9P4}%F>K;wyH$`ep{)XRxMe{xD3dpb;2AQ0;*b(Vouig}|MmM-H((yB?7;>iTJn;nsoAVGlJoN1=>h6Hy<S?x$S;Iij227^>e0d;xQjIZOqqkX(PH4IUxAB;c%^vn{@&CadNt3u_g*b@u8)3xdUNyxh!Q|TxfvutOg<x_kI$loVK8Gfk{YSS8&>lfTHsNwih1i|6NV7Vg8RV~~3xl;4-r#(aN3Vypvi$v>*e0KMXWSo<xjG(=nR5s$l?R#t^xU?vbbYcV8$&z41x9|9j8OtfVHAxjF=i-A3{3R-#uDTa&A!3RJvi!Dfa%mX^PFL+2tz2J16)l<R)VMvmaA;M)SFLr0Mgwy0vnNZ@u=JcEfM~m5X%3yenKByb&%lKQRBmzh#YEZG6_44j7!cvw=WtgQ-Rm(7l3vC4wEMxFePwMHo_&CeOh;rv-sI=+<~Z|AHB4a+%FN5O&}vFy5)puAa3i_1+E8i#P)D;;N$CDjPl>ss`c+xvXwh#8lzq$GWMd88yKPEr@rqhC-&!{EguA*?(JBiy{v9A#Mgp@a7BIn*brCaedN>)6VANWUp+LEDm`m;>0nmd@8G+&KgdLv$(D}UTIS;@?Hcd|1&;_OPDBbTb3Y+Gt!f~;Ln(%zOUYRyd~D0aJe4o3lS8ZU@$GN$vB5rVEpd*@C`BM&03o)k<B;2f!;uG;SCrg7*wve2$1G7&khJ2#pae!cau~h~3Y%mQ@PS4@lx8gy3TLOwB*JE7x)A4Ymq(iY)~0l<0dB)d+DNeA?XT3Bst?c0AJ!U@GiW++t>z9+;rvkAr=wd*cAOxw%sYkIKtJ<UtqA)yl_sx#?9pF;0F)RI6}cbR!f|?Bj?<qc>FSZ6BavtZG6HUPSupbUcZ_=aB=9)Vz{n!|L5$5$#r>I9J3@oEL9_7lXxvKP+7AiS0EOZD%14~MKSI)+`i8?0Hn>X(c|kaTg&Gf=c<0D7P~Uz`cDa0nd&9#p!7|RD22<jq*Q6h?N*xb`w9qZzClpb~FE2ZEJ^Vv7-{|?Vkw+T)L7at)DD@76pvSQsE{`b8m$c4;rbRO6NZLTsV$3}R^nz;DfUDg|(>|TZ962keyI>Mwp0a!#9vqpn7<S7d{o6aQ>AUGPF}T?>?0;%|ZJWOpp+Pj1x|acynL>9om#L@)jl!|CD|s<Iem_NOIF?e3zkt`su|m-ctXt7*Y+*F0HW<P<GmimFqK|bPS1;)m%HsCPtyg)D`V_y53njcWfSmrx(w|G3&U?_wws0YFXm5(SDW{1CVmkVPhz}W4I+@6Jl{uaMS#my!l_KuQAYcxlaR8A65M(>VX&HcvFK3t6B&^T-Ex<&E5Hkt=-?aY<-UGlj-WmSR?Ly8HvMUd2#L|Vr<u<Fi?Se*_X*AzPPO(7k+-WGt(6_>;vG5sB9`9pL33PbQVEF!kE4nCak=Q`4aEoI8V6wyJJ!N=4f}mLUE@wH$&D^Zw+K0Q>zPGbcyZ1EoTz+r!Pxm0Y*=b3~o|q~rD%Bh_CKLEHIUvkdOCF9n>#a1Gzu&c`qi}Au=<vDED9Nr4(0B%j*<Z{yGEVu|V`3|2Jtr0~ggq>8G?}EbJ~2jYSC`r`T`h4T`<c1$8+vMV%mM53JK<OCKPAq#VQ_LiyoFv%OD6L&5%TnEsrPIcnwkh9&Z<>Rt7O0_%82RTc3<YlG;7{5!Y}Fz($C)`^ujdTDAJ=~Obu_9AFj}WOT`Y+dVoO@U`4VwP2E*<g2(YpRvuz<*)HNje@xh!nKlgl-L#{at(;K!bC10tpf*#EVd`EWeLRA-yB2_;GriJTS#PX#-w$j$tG@E-ta_l%T4S!CueFXbuA)_Ucw?*1y=d@s7V`=D{3;Bvmzp`TM3;Uk)S#QYj1^fQ9Mn6tz6Q2+Z#%(o6=-y!br0IwQwW?SBD3qpqt6t859w$z^bk`IIpYJu`;XH7>fYa;k$q}Bll+gPu5McNV#liRzBFaV^)1%u1K4xk<fXK>nj6f@4@(OM@AkTx5f&WvEU{G#pGm#tJ*e3<bi-#$gsSP?2Y?QxZtf(CXmumiX(?VqGm0?NnfoL5vD~>mm~zg~P<;MYLuJDXlWLggE}y(XU3I!aWm%saD<y~koWd?2Tf|)aAh&562oc#A(Y=cSZcOaoIGeM`;S`i-0ru~~Zdu7(rB29WXQ5Gv#x`5A`K2@%D(8;XeVsKg8w|O|m7`+Q`Omz$D(F^ALVyr_G=!iMgefBmH`9E;(Q+tmZn_*$Ya9$5`~3nu)0BnyC46dsu$;M+rKe#^3r7;jsfPy(fdNCn5zy%f&<o3#_E5Mb&HlF;r0{CteN&Sbbslbydmfe~NvZ|X_lk3gLw>rr$P2_;vi$n9vAUL|A8QN7ik3EQ5?~7i8!l^2`zvZDtIvZD`fMOgmA>{+ONErT3K+bnRWtInZ46>u@20RJ&(>n)OT?TTLVu$<mqC8#J{7x7&@@Ke1LfQQSOrzA`BdXR-*~>v^E_W*<?6V{bu?n4Kkm_}$PGboY;*G}jT`Bdo<G#oscr~}ntex#cDw*6%hCai+G5K};Z`)`pUj*d?55Ccgu>F@QCj~ozNU}??%J43<R1qp(pL-(%nf4l1?gqVH9cZ~%!I%p4u>o8W6-*W!>jm*DI7~70zj5#4;YXoiB$w%$wR_IncR8Y69^ov5c(w-XJuJKRe9c9It)iD4q{nD#70$}ey{m6GH>FQaKgJWN9CEPXdqgKDEW^hf|?fK@mv=@CG&B3v&d74v|Q&*hNH*@MlhGIukqRU+X?h&G|L?E!j3Ql>5NuIqmLnp-&t5KGWTFP9umL$n5bY3jFx|W)2WNGEtxDz<kwo@<;-d563{Q#_~e%E;BJ5#BZgIm#d=6FgXnyveNtaNrf5)j@TF8LAgoPX7jT)0C(W)LIOdlbE_9=dUEF}HYX^~sN8NrglFK0$f=l@4G<K(?>t`yEiB8pzhlAer`>sOT+lI2QBJY9_clN*muSg`(UH~e32{HRQ@0?D2vL(b7yepN_buv#7=?6R~_|N8F;|)O7zSz4Mj1ZQT16GQ(JLiV5N>3O|*rd>TSboS$6X_3Y=oBQXp-;M@cO>zK21IV@2&w0ZPv!5f1E_;$(-5hz|0<0)pVA;ieaMMl3xe$Q$ZB_&%VP8qOpS>V^rOPs6te5vrBIz!2R;zd$x7T>@px>~oFrDg&rXmOa9ob==O>C}lm<CQ>bzv7s?}H4kzUq&h(o!_RzV>f2C(Gg_?K`wR7OT{%N{%kgUaqCgv5fgw9<aVtIb~wVTD}*L5Yj_l&zE9jgmH~4aWaG#Tt~+Wjz+1g^M|3GCRke8_tnlW8_fnsW0kTdw8VrKPI#K_e6G9Lw-3md9b`kNwq~6yY=K(>UDl4vsr^Vc_$lZIwTTVlx-NaqgHQLT4kgiMD=D-8pze@BQtM^AYcfqC-|vK2j2CG4J{pn48*47J2-XdYyx?$g3O1eW~U{CGY(JiE2E0i{X{fi&}q0Olw*vc0hOktCl=Ml;(|@XyB-Dv<v;2$dv-$DycU}Z*d00d%tXyIHam^EWb(~by5Vo(L{M$OiY*rDRKzZ5SP2Aq*MhnUO#!qdSCe3q*)~e|l6(r}DeKtzcIh<fMgLM*1HNi}xe6Z`^D%rZNqL&Pdf&Gj@8E*hX4FeSpR{dA+}6wv&Z9dApanfriD|%snU#S0fIoZvKAF05)_0QJ*S+Z%s(pJg+V$bw35E{TWiD&$jsaK`fS!Gd58}FRE;B$ITADfE!}T<60A|hn3r@dhFHV3-2F`9~VST57dJ>8_7B-t9h*s&=Ufj$U4Kd8CzHt+^O#ApKYx$LDqoTBu;(=iCJL|EwkrUTtnC{j$w)g$nU8586h0cWtL>`&)xr6i+IfsYbBaIr=%#>fBk+}YkM<42A>Cb!1ST-`SFjIar(uj?-LLVkJMCv!69*(1SD3PNhxC#|)S`!d+fJgS=LtNf9QRM)!&P~u)0+QHKoCgngoG;>RNADIM(3u<+Re&i<iDCi#HJ9}&>Z(i?iP-iEgMKOlPgF@4ZN4%jBFgp7gl~Mq;2d#Kq9&FTYNfxPGE&CWB~LP^w6A?&vdaeiOuA51cBW`jU3;KOl0(@)!yh<Nv>d!Z2}6=ZmA>e7L2lw~A=ItS?`vDx7SEKJ(NORr%M2YTm{Q`r+R8foVQ{M&$+7l2KLa_SNmI9IG`lVjQ(6eSXN?kMG*O8ke=t!piu@CNBoLd0Iovo67Ag79SjjRd^8H|k&9FCd8YQHI08=vIRR5Ii@`3~;r>d%fU0NpUSAJIL@V(!s@c2MBc8e7N0r?TZ-||v&hwZNY8mGLdEYm{BmO(*6uYM&q&GOAWd46)xr9hAXyGta}Y17!qDT!?I3QOkcg|_S_9>YVxYJ8-CDD)dIW3h%pl<2s!-9?Lq2>}rGXGd{bEV>EFE*Pb`uGiInPNyP*Pb&d?<O+*2D(g{&|70{FUv81Q8O_mx(#BWX^!^ixNHc@qWT$atWEq6&wEUn-oS`TkXR_B1GR^EE!=yc^`mJ-Hp6D2y(&xm&fR#VlOp@d_X0*t!KZWXwx4#xCCd8#>9Ur;zmxL1qOB9hqwvHR~Y>;aJ%5FU#h}~ID7a0oP4%4>3_#l-2LR3uuPZkNy%&d1V79*VJnv5Q7{3hwIWXS#EFmxqPtQH+}l?6DJJFtM2@gb-`(}_Vrg%#2H=&ON4mN?Ve90GU1mS4Mzn)$oM^%EHqd~AMmzlWMQKjFpSTVZa3qpkNgSUb+n9qu)yAkTTVel-fsof>sXKG^#z3lp`dY4k1tqE$ZjbkYbMNM85!GF?scP1ZT_`M(*sY$cm8oEY0iK3$Sp-0CrzH;XF1LW{RLHLo?1rEFUng}Vn;&V_v3cX}KZdX}y(aqDVZrZE3xFJ%7vCCNY#V^g02l^8m?p%A}69+S9c^jz?-#{|KbPBL<OWr~(O-;|0A+)3qucppp?lb<CuetVw#LeuXq7>O49tKaH@|E@gtsYaIA-Z~r$mB>*vR0?sn!F`!m@cR7WNB5!NTxtZ1D2ww?X_ReC`L-YuqbWtECrk1IW0On@s(}329n=Cnwq`DQM{8=^*cIEOc`b&#Wl{}6gndH6yE3OitBT2nDhQJWn$=AMLR&3py;*X|_(9VD)T!WzY__3fL0IX5zDr$>BD`xE44gGTV4Qs2uUx*7Lj+Es6Atm()Rg4EMAmJOB~2@t3MDWMZuW0!q_i!%fbBzjZZaNEL0n(}AyCGry`UX%6YO=>{g<*<y(lo~KKGbMTf^8k#rlx*chit1iLfHf*av@psjjB-qtnMt!Mx_lJFT2ib3PU$S=!=R{8sS$el{HS`h?Mu*x2)Kn&ih%1x;Bi^-LUc1?z0M8K6X=U#o#o*^Aad4B`1WrJ55+$!kdr4+4oe_;Cr8EZc$&z8W^q5g`T;b|aTX9cW5_*6B@Davtt>-?+0*{)tK-%Sf+!$t5Nm!XBxlpah?aRwsFCAu0-U5*3AX%s#iY>|>zknq{&c@{FMw2sC*h(l3@v(6@^>(?-Zx$<+h59k7MX;KUVdB=Q%&Vikx?!em&zi6a5UxEH&LLSK%xS`Q>d`wClQHMSv&jPG+ppcgM^jv$kG42T0nI{Tkiy*Df~*<9|(m&}yL0PrTbI5<me4vha&yG#ox+2^txjC)=!n<Efnh@^jT0XK~Kg}$*;S5p@yRS*KxfKf0T4VVRcp8<_dfJWe6)_jfu(hF&n+>QkqrfO9+cE+K#0w`!2j^E&$8@9nuAD&#eI}_1I5zR$GUQl6ybU!F5!!T1%t>|3838tvdteMvr3N$se*l+lC!DX00qTy58boQ~&mCg?EQ{I}q;J~7I3I))Tg!uo&r%CwyRGqF~iFDCQqE|tDzSAF;I+6x&;#8mSdh57DiM06yg0zuSA4(P^9r9f)9;nfYC&$2G_>5*Dw}&K-mR<g%Vs|124Hl9rA__Mgq0$(ai)O3!Nzbdpe2<1soHCDTWX{=X-#Ns$WYc65V0L`x)B|LbISI6vuP|IIlFL*}%k{gQLaVhwx!1IKrO0fQqO&vS{hzYJjLxR-B(L{9?IR_9-8ZAu0?bn=Dc9Q*FaW7Mu!gy0XN{DmaW6^j0{-imwd*;}kwxZ<z|i8c(ihzGcqOzu6zY7y$>9L%D=F^Yh{n{Ii1j8>^<6e%dKA738w}ly`jD#Fvv*NLEPI#Dt}p$sMsLw}>ukv_qm5@8k!LKGsb@UEpMvyn0o_mLaS*V2KFa1JMqb_|pE|HJKpw$%HP9(lP|QO4`|~QDDsg53)77E*WI0MpW@1CdhmM2MjDM=!)f26yVJM}6yn<miSTD4IRekNIj8#ipYUnk$uji$2DRIBQDOtq?Qjcbd8rx(z03f}#0&06;7d+syI0xtx2Q_4OH*DqB8I4BEhxUlJP2FI3{d}tz49sGR9OdcPt3Y6_+)_%Jk|3Y`F4Og4jIkk%@B&`}XaQvb%xs}9$Q4D9OEacbRrE_2ntj(fv+lM3bM!h4R%v8hlCfmcK`g;w8@Hr#w~AOv!=vk>jWV;;ZjM2T@h8-5C9F?<+K~knr|y+-ePGdHmIex{x=<I6yzT}7#b%ZkhQe|R06JMI1J~+Q$n(6gvMS57GzR&S&ev60*X_-#$BJO6`ET;%G0w9!^}v>~(`x)XI5yS#E|b!K2oxnZ)_yTv{)}Eue0zILV|1(8wQ8IE$^_uL{U(#i#5$cTTu~^eNlQ^Q6cjBaO(_n+PRqb}y&D=mF<QNQUiiYA(i2y8Rjd%%m61K;V#N&`0U~5fMe}|>M4_9kSjAA&HpUf>R)Y|zHjULS$B|nwUD9vPO54BxBCU05b!)%h7oUEd(tb}Xy(K?=ZjWy<jAM9v>#KJ^^YDy#UUD8-&z>G0@mw64Ps{55A?ek6(mCHsx^|th&i@aD^1>SoMCN39<^MmsJE=7bvEvt6*wR6;lDZsa>PHh65D4;k2m;9ST}&!I`QQ2C0X-H7?AK$Wv;A!|*D|;Fxyfg5xt>t6M~fJ>!q^bPcFj=11fAV-qbnyRB*ow^I?&%}GYJ$Yf>vs`t{kQ80fY#zRePskaaB<*%h|zVD5Z{qF?^W6X@26u&$hDucU!lnhDmYF%GqkGbDQP1uToA+W!tWH<a4!jj&|+M+O1=QAf$63<PG{6>54$0f8G@W9{~_0fddS2Doltjeypuzd_%fPS~2i;-`aoQ&+q#_&9v4d{dSSb(>R?@8{Ua;>84Bosh9JV&goUU?5Rn|tnZplaQ4fD;}X6XBe-{|mSJkeGEk@oFNy?CiDNxbu;Fwdol;s_xi{^K_*QjuuPBK@UEZ?w!%SfLUE-E)-*@@$mr+tV%hd8cM$~1>>?fvX9IAv#R*1PRARm!Hk3@n3xhM{s3_}r@?~}gWcx7|1KP@+--Z}a6-{bsyvkqgE@+6&dSFYYy=L<sc;>C6SdAsVyDQ}8z7Q0Sx#1Se`72l#VT8`=4rYejmf0bCDr9C)ZAb3|SOf+$fR*IIAf?+9@ds7^0K14d26w<ww3CFNQRebNgm*n|^;OF+Ve`+|e`BuBAM5x@fMk!~s{gMRoiM2yOs1#V4a1wwp{b)232L}QKmk{ki1TWZO8VSiqBrl~cosdmtwom@%Xm8)MGDw~0XOn<_m33O4Y&kzG+pYTM5ruAY<+5_wy0_Qpc2BcT4HGZlT9sM`1_jHgbJIYknzKmQ(Mb@$<l-59B2y+QP|LkUqRmHy)A8^u5H-+b!s*?;96cC$oY(TfchlBsdHQtO^y!b@o7<$8Bu8~Lo%*PwoyXPLqk35;oKn})ausMsA63+tdBh?eA1w0mbY!JeQrQxQbT}PNNJSw5r_PO>`og=xR*YB`OI`(P5id={g=tW6W!SKDx}?(1w(he^`Tfpsy)C7blbhwHjCNWYUvgJ3rAC96mde=npLQJ(PdM`9;kg7@8btcuZxb)eMsC00Ces_vZkV@g>n2i7;{q463CK5ITx}wQd;)n>@;KGC?u{JW)`haM(W<CzB1z`r6)UXE7hfpX)xZJ86~?+J37iZ4dqq_NkWQyE`ZzH$#+tw&9SPwDS#yzWoLD~bhOWwOSgvu6N;lIon9Dbn;tcgMUnq`eEGjG^6_82?spCV-XelbA5EO})84xiVTIR2ah=}d&P_X$h$b>BD==ST$XlTbr%jFR&V#KUgMX%#qafvNb2~|ZB=|;YxDMO(c>+pM4s<3!znx^4zXZ$|7G7@9T$w>-ZA|lq|+@W~v!Xks<t*R@jH<j-7>4;b9%x#;yq%19m+_t5EdN^emqEm)G^q1k3^C{0+1D`akl=?Pr00;;GgD?OT7$lKN#PMJ(6pYg>Py9d{Ylqa_-Wm$KK#{fhJPw^xy2coc<x7W@*6EeEKEX&DcOK|x&dDy?-NHyaIzK~}F!l8+A@FA4llNhRBcfoIcxxVWWM`Mh!32xH{C5s+dMfyhRijHUpsBQs$GSW&UK~toa-(8Yztf}iUYgJoSV6H+8h?0+;e{{0kQSj7_2GXAqkjla1#dT|vNa^}D#yH$x3lP0+=6&xD%c*0bwp!W45sobau5^{!^uj*gt=%J%o)ASKbn&q1P<Zc5$m;Iv3O9{)M2r@SI7t}oy~L$6f~C2dj>n<X#0Qb^RUVE#+o>`Kv1XAjlhDoj65PC{ibBU#*Qs-F$?r58UGj{?m#HHAdPfP-!(e(LkI$uXbx^N!i)CLc`~3`uS!RFi8@{4g?{Ew2gI|D$7<gfQqzKT^`t{EO1*F{);Qgoubiu=XQDY7p?wUbC^sfv_ema&pJW*lrX$jFW~tg${sbJSx}^Hpq_iD|vsSJ#MCr6F9+48aMgi2bN}ee5F}f+JxMe|+wJb)1eCi)xx!122MeS3FYrC7I#u{;!A%rJQ4X5STIR;o5-JM?F&Qq3%jV8t6RSM#6@DIt*ox{f2@{FZ53rmKPvTGDq8NRMjdlT*Id+PGH(zsfjHe-%_dgfr@M->VYxB&T943J2=@`AhA;b==sGdY~915SD=_H{s4L^5G<!F~rRgb6a|C8s^JQM6W=1YBdi`#MR~sy(lUHK6J%Q2r_1vjZfJrAgiE#lYyn3Xr;1gkvj#igcE_q_N3+=T>oMnSO|(ZwJL>szc5VOp|)Uo&G?zBIDbR$Zfz7d1ei-+6*<$vtm#`1Irrdksi3RXnF}$m+Ok^nvAW3Qh)x2>#2i!rXjBEgpW!@ePAF)`NR;voUVpQu95Ar!tmqalwmw!no>}p73Qkv?O!<<*C5wOdKbug)v%vF#m<q$AUr2q_$%3-Gx%Lzk-Jb}j~!1Dv?eNRfAS*vesK+>#xw{;FZ#aNG~k6Oz7bIJ;-fc4aT3K*Kvm%tLsk!!mMT6+ZJ5;^vqqUvR_4w#)Uu^^&Kysy&qk4FTP5z^ler4CMhc=dr7nt)Md`hG!C6FQU(AD-vMt3YqQO&@`N&uT?sQpBu^^>dmX7p>sIUyOWeoNU1uN1F5(#Xje28t>bETWn;wyy+n@OA%tZO}hAG|aB-@OCq5fRn8b|=O9G*Gi!jf-YA;EkwOa}hiN^ClU_b|VjmXfk(9?deZ}Vo{0Z`T$G>w=e2PN5c4W5otLWD9AfUJ4h=@Eu;qgZtp3hm4^9Goy>d@Eag#z1sU}lXw+#)9xsbkK}Q(*UJ%IM!*}?6%xO8S2ej7sxvz_i<D7izX6uvnI+Z#THqi0Hf?_^FHZl7@d}=|h0~CX{s~;R0{~I>n^o=T*+(1`Za1|z`W8SZ&U^X|hxU9C6{g-Cr6UG={PF1baS&Y7)7x+JsXiQHnBjVJevGu~uDx_bYdMzM0|Lb$=SwXXskhlXOcf%C*%{tmJ)EL1cr>vjt`5a>d2zS##-O(qPjx|b9gA95vu1cZg5;vCklngHgk7=iB1E=oU^mt+7o}>c=X|w6v?}8H=?e$|-|5G7gdjr<yrYa&BU?Y5F+}C_%;>HxNe6Ivu@V9GZ<^oX*gwtaTzl9vYf0>MoK}u|jSVq3#WNRyy*q!{(PVo=KYzZ>P*OUc#j3#t8bfGe6!lr!1h8H-%Cklb-Jv^|NxH@w#5;@aq1OWh7xgZU3gHrtTh`oZ&GYAxFbaBAuZ<Al8V&Wpcz~;vm83G*GXmzVU2kK9m1)~nmAa^K9ox&Qm1j7`j?O@ClQ4onL_<tt<*%1>*r+|t*Raz4VZIAsym6-}s)Wpn@8A1-pgZe!n=Z*^6i9(#-Bs&qW22pxK75(Yj@~@;7T^U}z7Xr^{DqPpXtLNxp!Mx<GU$TJaPzBFQNF4~7mgf5@`FR$5;=U|c2qiGi)b#>3_HYpJL+U2`$Z!B;Oe89mTkma9pL7Y+9=;|N!#aDqLu1|+D083y8*QAFT|=f~E7kRaZ>>7eVX#!#I<=Xw9#WgZz_b&DKU(G~<TLuR$_*Ly!%TVUM}E8P*7`a1e}qYUWw&j=;zB9lRo$wW&HlK6ZnwDH?RdE>?VycFeKbRu)YdK9F^x}HCG3V$VC^q4)BR(D<9>^l++XfO=VRL1516kS{>gcN8-Fv}aw?e#jC$@U&k;aMogas?ZqWEcPri2M`~C<Q*E<v-+Bsb+qv*x|&3zia?B(|4cwxSV{^pd5NMWu<ZAmo2!n7+#3uUDsqRu_WyoY{~78?CN`QuMrwj>R6_u^wT!UuJefBJ#b_t+M*_!zvxh#XsxUYr<})WAEKnGj`9%jWUpvMtC&hhC=e=&TF}g`A`^D-hlCQdpA35Htj_nyI+v3>WB21JgS1k29I9O96G};zc#Oap}EUAgqSjnLaGE!QLcLiiBT8`NXVX`-G(;Y_R77s903sIqM`BRqc`%HN+K2Uw5hpmzBvI-t)Pv8u`j%g<h%(@(VgzZECcj#1wrq8ml+$16Had8{U;bKJ=4FD$*`&@DpX~9|wj>cQ3K@+@=eBDo~}@ViwvHGZZ_UoF49KfxsYZQ<E%J&4I4^9YRli<<Jx`t|Gp+uvsDJLR8T$54Lytwuxqlz2yG75jzE@dk1Ln%p)?09`>UnVeNW|-p3;UBRPZ2c833wYwc^8(~v_%=;ZsOXr2pfR$`Q#@~s5==lZ^<JYaWVRh**Lgq{a1*1;y2PzFU@^jj73|5o)Pw^A6%OpR~e&TWRJDB+X|pYZzP7zT|Ke%;lmv7l2sYFED#vSn+6MD>kLlhY9qWAYPk&1hez#%xGmqT<UFuxZp%$tH>xff&$x?YAOW<2wP^^SiK&=;6RWS4@SZ&mjSk!Ub>=Bn$pq<6<l8p7$i^AI{%PK!m^|6mlb~I0mHXK~eyqE6`~ZJim<GaEiF>5pL%A=tqYcDCWiy6d-bTWql^Qe4#GK_`QJ57_mr5l1P0upfz8}K-!mev@|L8k51ZWe~a$rvF4UZCd7oZp^F&NC_U*8LUo0?t&#+S)&;{^l({!@mnWVaD}d<B7u3FC(rUW<xHn+cek2@Uz$T+3jVV9Kpml&P=$ipVv;@RYX|<N4sJa*;ccZB%Tz&>cgHHBOky{sWHhZJ~cK~?H9c}wSfKgmMt{p1^m+;J2lzv&S-QX!Eo4QwXt28@Ol6P@N86Ot?dJ0xM1l8kJ;P?R7m?AU5543a^>y$6V$wSM;^1aAp&8gpsxshQs<&9;0?a5(IJwj?mtua<nFD(RDvM44&qhs>p1l$|*;%>*xl0W$yg$b7eBVq_<8hGd;y_k%RL|&9N#(P14anK4)vAFVo^N)(C4C|@Y?N}!|c{*_nyHFbPO=*Up_il3Bs=dgx2oR4=jNPGi@%D}B{wbg!o1zz*y}=~yaVa1u(cR~yQv<z*o({^b+OYqS_geXKT}$S6wnrny@7rw7SKrwXAMK`=NX!#PsM_0Th-46fS9>f94)FWU@!@Prj9K()^jqL`oKTAXuQi)c%IU7BE6McblzTdl**aYqWnpaj?(Y!jgp4tPHtbl2(NWRvD`N4!@m)HPcfRH^()JQfnV?VXjuCVq``-Fq0W)9v4BH?H`R0fj0vp54Z0}|zHbV{RW<&Nk9qsvinYIeg!Js6^0hlathIurWcDpNiW{!)vR?G4ZEf9>ltSmb{SACTJ7cCg8Hn8;u!m2Yew%-jWq*Y+_#_lENPO}h?CyS+|K_T=omF<C6Rv#9q5~Qvndz!Z!JpI8INmg-$TUS%ItEr+?6#1hAKjLE(tYVxsPrT<>+M+>7vt^gZf5vYed@V<%R(wuR8VV4rm7eldJw|kO2ewMn?S!IwSe@d#bhfXOpxZj;t&M10Cz?sJ0plK}_MZ(S)G)=HBvF06$~sF@?F8aztEn%-uL9x$Y)}*3C@ovg*BEnDj9=el;9JBKudj#FIVw&KsfBdOE4fDfzwbYFqddBw_k+d5#>>oCNOM0L+@fsL`}9x<V!O#wDVY59*dBoI&p0sc_a@kKssIAUfnhHRq$&~KCV1o%rnE+uRebn}Wo`d<0qKxx?@U4R7+NDxmeEkX_&$0>N*Vyzlx-k~QczA2jur*jV2q_0g=qS+Xl9N?NlRKn@`u6o|G$ZduFWF#Yyr(NWi`-pb*(h0RkJRxy2`U%<3VXuuLcwb$3jj#^HZ3J)MZN#)k~lBXE-Y65SX`<<OIOevD6i3tl{GeYUjxFbkqPYj#{iaW>Ph;Q}q-|ohL^5&Hl>7SQ7~5c6>h*Y7`I<8XRP!XSRCSl6TQ-Ap$5?d_`qnrgJePrz@a66COs`!h#`9RI=&w+^`X<d7!6GtYicb>ZcC&@GbtB6aWFnRp~=z+m~-MS$_sCFP}r&4&Zx;meP~7(l}{PdQ3W9Z!=pVBQ<=1UU!;rDVV2yEvdOOB%*kuR<P?O(X(|TevqqS<zCGD=4YhZd4IzUsURPfH~FSk{mg$xsDiP7KERNlH^4t=h<~Dv$<?Bc>0t~uWwz~flq(FWns$`eTPd%5*%rv*qB4YBq&l8d?{n?m!N89W%yj_P;(mxbako3Yhm$2)FHlQ2)-WsW;Wx_qO2*nRvF{>TuE<v;{P*1p!oH`^ZN`Mb)945&NSfAF*JFmV_!q3RxZ<`<;-(HlF0wir2Ig?#Fv7xJ3)LHTW9=7Uj{*%=QSioU|HcAKmiK9DL#6Y^N)eHP-$%BBwrj<4<^PhWk@ZMH58qtL$^#kL(T#1hFJ_EE;a}h%${vy#;+OGN;ISIzO`lh&$6@s55s1kq4_9QK(x$k?ID1o`K_)?QCip#l4mBY%5Cvd@vN9Acf>wTAQRRmifUv=A<#jFR{aFn0mCC6Z93C1>$$d(D7`Nk3X&x^B;nFYF5t&TiIk(!1ZF$-f7plwr8EZ-evr*#7%*F_2^AuZq6OLCA+LUaWe)18AZDr??b^X#}wbvC>!-_c_Rm!t%W00vXFHBo5no5Dt^W;*RUP-ly>EVTE0=HO*Z1|2?)?Q}<h2Zj1$hd1Crsvt=-ZGhngtw0zF2?feC3~BHQ!oYzt-itEAW*f2e2jVQFApK`ywT0S;^=1(?;y*;(^W5~_e!*)01XhaGd518UOZMZkF=S!>e$NZBCGU>hClOWkyL+`7!QM$`!A&!_E8k~?g5qj+kuF9%LTDR41xs_#<QFpW6XH%O|riUM<(i{+T$pNI@#taVSR|XM<M?MQIRik$C}gjM%n+ZelUeqkcRC-yCtS<&{@K`jC!cPH|~{EH7ngo9~`(s`do0L&#Id<^AmI(g;xSCS@Flm^jB9eQ<Q8BcY5hU3RfdNq3xgqni3)cxyi`SiIUJ$Heg9mb##E*!@QDfVPT4RiAm5*ovf^SN}PF{t7{Mg#4%Av_Q*BOG2;$O70U6(1Y!c2H8D^iOMvrrp8?dLQnQX-odhTwC6nMeJGQY^PbMY`!A-r+rq-<%5Dg);gTh=7S!hIZcs7@46N4yGia<qE0HrzK;FmlJbmofa3s`j<udK&zp&zM=<(@=d)orju733War0(ulsgjJm3@2ELmDBwAubY#dE2qG;=tkA<;H@1Or+VBDD0u(HvNR0)!l@Nwp&0x5>G4N2R@bf0+8@lQiL%f&^*f%?^<RjNV8&vR(~{vJ&cpb}d8tJvIB8d-UoG+C9>r&xpFNQ`W?LzBs;GK3kkeM%6b`c;e9;pd+XMPDiut%!Dba-uP?MMYCr=0Zr%E*`@npG!d;H*L*I2ACwV;uZ3>={Gl2UXWMJ%T^&V41zf$c7j)tf98%8YK%Pcog%mxsn-^Dfkq(zt`cyPDO@K{s^Di)1Y$mr?XKoLk++oXoi}x>5lmb%G^tWfk)*r^Ug~tiVQs3Q#$m5CIt|`;Yx_*8NUsKxrRoKK{mzoff*rYWfUYlmB*#aqs4X)uzF@{xhnxxFsimhg$38FvmnmTkILLsUsot38hi=Ww&PaUv2?q>df2*&#~axGyimi;V&kQv-ci9Aj&Vzrfr#!BCE+HPSW}RE5jsmpaI?Zy%~D(dHrxKX$C*eMb?5%fi+RyaR6qWZ=W>6&~<Y0wz1W}B%LH!<8LF2FAt9GKwM%al<8PE6o)CvD}F1E+V=L3))I#?+olh)sjGHNdp)Mji@JQLEl1bM@Y_JDEyN6e%!AQmY{pmVCQ9iyPMkdTu|rSi)`^F^JS~z|BVDt$f0&Rr7|`>bA+{yCUU8*V>m<BDm0V4k`&`QiCYwlF)A*53j3uO2_@Qb)A(FSpoC0$eS{0R~*p?%ZDMnp@rt14BdF|QTI%lmeiKju@9DHy>^fp9?6M(*v{co+@$eqHV0LPMT&nJ?5pz$1Vk_i=|gA)zB!dgsl{j|bZTU`k%B>GT&tq*)X5aCyxV37||(Zj08W`l}!0?qw18b4sp8|aokYd;PepS&T0?c_+`B}Bs6fpxE|5`3<($&W%l_p`Cd(NHrHW8KZ*5C_*zl||B)+`z^Y8d48#*a5hA=+25J3{@BY^{8X${rma8Yms7xBvjmfl6A)i1&VjfPXtgg?OtQRQQm9fb`Ry2%TIjI!}X(YKMJf&r}ku7R?9!nSHk^5IAu_%t<-U&0D|d%x6IPQFha@a1>y!kg2@P=)iNyRYFVq-Y8q;CLCQyD5O_O;mcSd5T0mb4!wQ7xZ$Q(HVISBNb&Li3V_`}IF6F3FU~FQv>SORdR8~|_N<K^udTxmy5GhH{V)pKJ5BT1q>j-aIX`S^KYuC9jSGsUc<41CxB3lRL5R+_U__dfy+DL!T>53~X47P?6IRigPGv+vW(p7BhtEUHstRh}FhafBX^+_FMxm@9p117>%-S7Um#0>(nES__5j3K2JMh7ZSueGR>Jdx~2o;6rD1LI4$Qc$$!Wk1){Jc<1eHR^Z;R#UR)Jo>*9l~X$5VPp;OEU0lhK=ZH%pZpHwtwK3=4cIvq_$2mY^7=g$P{;5fqcaSmApvcqpI%WXp{}QV1nSh4@ii@iN-|gNpd+vYk{2a;OH9OoKI>1XrJs#6;wmC6k&J79&kXo~Paf;=M&+1mQ1tSJ4M~lVUU4Tge7pH^8OR@uF=KL>iLh8zb*KfEf|XMygZDj>(yJk>1zyJIn>l{{*be~<rp#~+4zInDGlUkTJ|$<lIe~+8*I*tupn1YUj?g&6?7R*>8+1ZHpgX{6-7JfGcZd>}R5x3zbiSn6g>Bqe!moqc%y0mrF<=~i^FR_QKjhKIb)*^tdReV84~OJ$G!Upo2FE+vxuvwKMCknWXG);GYxd>{cpj`hJuL~ZYSXN_hNp76uNpT9bj3@+<rZ<U$dAHhuKeJUNc2nbmdxAXnVTjjG}02A?J1PN))7WV@<7yoguQX(sq-k!)>wN4T<`=TEdYE;plxMNxA^%0E=27|`-s*r^Z56M`dF}+<f0IoXB;i{X!}or89IZU=+5d4pS0EdZrQH?+ePsFtvAHbkxxiLfdSWpv%hN!&J3J&8(daZgtZu1^G_7R65{y5QC#E79uYWxB!88T2}xZwNT*7^)yA7TCFBB+US$msZt*%_1_4Dpqg+Ywg<w!{6hhHsi%jk{)?M<(07l%SYXT(viZIp{X2|YoCjLm@;JKFLRy=a+ySVGu9h|5<JQp=Q8PDslbdNY1Dm<xn@`5yBbumk;VnxAdiFp-(NAi9ol3}pHd27sPfhq@LK8?}V`iJAhrIYG$DX+dbd)$>n6-NLeZ}ovJqik`}<0E}uSFEB9lE5RV841KzkZ#;u^27nH1i6ocv-71+gO_L=6hcq4C!H>lf6R%Ucr0yZuxzm~N92XcJt3aXOE3dkT28EOjR8Mt9Q9JNKR2u@6PV<&=<6@<cu$7}7Ara*0|(~#qZm&$15$t^k8W<2I8oi?P=$aeN+%qpwV>>?bsAz#OY?KG*|OEs@Rv(<UcskI%#3BHrAI##M2EGUBoE^vh2|WJrs;hGIhr@;=ZtC%lR{~rh&cqAMDZPXewYBwUmdQ-$Za}^9C<;Qbu1FRG+1ThFdgOiCdYagLfY=hVU$Bq3FHl^JygDBVYXG@U0GS)Q`}BCN5I?=dSLEKs_v(Cx1Yx-;Tyey@x$UCSG#I_W81TxZ?%;40ajS&U`udvoJDWGL|l0cs8UjFZ8Zp^VyAO@00It0oMGL>jjCYorHknhm=3uHuMeD{qUM36g4y3kJKo@+E$yM}*%(<E3gn>&CFij2g4nbl2QSV$8cvbaN)wTlb)R?TFgy_zTXC{uC5n-#R%!rxB|zfdycq<Q0cX|Ab_1h;FyP%=%#1+BL*EtRq3pZgpYU0jK^nBv*hhg0gdLK+n@y-kBX^bA843v<OH`cP*Ck76w*VcHiDBDcxFit%<Cj}|@v92?i50i{LLFIynZ9*>N!%af^06j)rlu{bxM52*0<{(&R3x)s0YanDo&u@AkG^N!*}sFoEUs;>u#?l$35js#4#E@&o-R_ti5t!N;|CkZbbnq6^xK}*i0`1|{U0fACt**L>23!h$t}c<!9S3cD~nPk=a)nEnP;@IS9`RM{>kIVt+675SQ5bFHW}t8cI2odHbLE2)rf9?L*O|fq=6rDAMK$1(HNJ=KVdF*3#2O;oQAfvX5?=>a&&{C@oC8xc_<#UW_xumXF|?oW0$BFYl~oX-dLi<W+U032I9Mbi0vR(p1)^tM6OIsGZH_o1p;$S-rI=h)<$#A(Yv6=oolJOcSSAfSvCNkf!fH_Z;Hg0->RP{i~R}~^rHgH*5mHacKM3R?eN9x%z>bi`?NETWzs26yKW%W4SSv?X*co|>tz!;uB<Fif@Bj(ogvO<5=AEST)J)~H{@TaS};X|G6N~<-Iin!DoOH$B$xS_>LnooYHn~U=ryeovw!e^SS*)p2#q$!8}RDWRfUM5|A#Ws)eaC8mM3kPy9ZIQ8s!upGe}fG3@X3Ty$#oxe3$%)v~r*vlxudYz|g=P0a<P2E3<$cK(Flk0~cEwi(~g4>1*w=7)I43+L#0xc3uSRzYA%#i@!42J9JAE$Pj@h5VKMmC=XLm7OvT0HpSL7bxViLa%rSQvhQjB$Zt$CL|k;1j89`Spw831x5KYII;dJ8OUe1g(T$R()7@iI8GOcd=_qhFBqGr2O~JlKT}hdd07grp)X?G5iNutS(I6_+Gd*%U<mcWg<w9a`eFO;FGwTrnZ+&8sU00)_eFjk?EBQnyKfRnjv5bg)cF*elJ^l*6cWCkhwZZ|Xn5mcE1D)Ibu=+ybkDA|lF4XHc$l!2?mvVZmP|bjOz1;+Kz}xB4!2%$hxMs?~o)#ob@v;40S8Oz0kU|WYjRwD&wCZS^8BZjiJ)eorvxagA&=e4bvX${ojECVSzLhyImNJ!<Nu>_HRw+(xrB<mRQ|Hg8=l`;e?{|BPtL4}A!3Nnn+gX4&j$`qR3t6$~8`%2+q^MqTG5YbsT*BeqUzz;!9zs*(qF|1icHAznjep<V*(4ds2`ZEzM$6NdRyM^1@x-~Om6y6jb_XdjwLI=8TRXO7%hrNQ+-0`*B;v~T^K_QlWHgu+lPM+zj$WD2lxAf7k2{kH<+Wda5_Yj6aM5{s?#?77MjW4L`IP33YMDj-TVD3-hvojCs>*SGHqW&y59W?mXx%9SNHWZ<o)^&6pij=1!=?894g4A@jm$)n<NO{7t|9NIbArA6qtW_UsklV8&F|@g4zt-jwTz8L6c<Y{P(qrUr^R@$iRKFXXf3r&Vo)nNTYDku5IEXxAgm0XDBE<8O=WCDbcd=IE>^nd)3nVk!KEe}6pR}GCP(R6swcxRtc6zjPZ8?^4qkOYh&uCqM-rp8H@qawMA97%FUHq3CT&#YPOuZZ`rCQ1M(42DGzZV_v?Q0CPL7Br1o2mtO*W8z{h2~>)Y+EgRxAN~(x<8}&^0hZVm6y2@Bf|`&>rb{BKV~?*(W?Jff6jzpwYS;o+_JsObD(y|3GA5v$7mP4jVI<Tr%?w<S|A)R<sSkmJR}`P+&|T-U)U8=i&>Wf?czzTwWzp7b**G$H&nKJ<ZM&$Z8G048u%k-1qKjJa+22)<dd^P)BBQV?{LCTAXv&3|CEkY#wBzoL6|@M!Yj8PT>VX#N*Dffl1-hnyC7e>=r5S^HDSCBjn$~14mDVcd`jyuYe=<2V1n>cBkei?LO$|jL5i;{3;5H!N||LsJBlEU4XQ~*YzCd=fhM(iLtG?iVF}WUj0bB5Mvf>N+~+f@Lbrfs0mgUz!t&_&76GF>Q*Rp*m)tUtqX#Vv)F$QNHLI7C{qJfhd}YO-_1L~D`OPnk*O6%OK5aVjC<VyUDQj*qgw<oIK<Tv&5RBn{oAdCjZ%G0e{vidUhIUxsv!V-s^xth1#k-1%n6Vul4OnSOC`W#7$Z*-kSr}tNO)$#h996&3aW)SLM^8CHLUl+bmh*<+TLRXLiqj@nYD&e>}6A(W>PXfH-19Kfwr+OwzPEaSrxM|pH~Th%qbYqf?>HvY&*lT_Bc@Hl@5^`<0*6Dwj|#4@fLaIis-H4Be?lI4<9jPxtcK^BR!#Kk0~&3)H~=Rzsy5QNQW`WA!qQY-FP|n-kl-*Z(tSJU7ZD0()ziwJ+TzqA9b3>>+sSkSNUgsxf}UFNt4NwT$JE3T%3C=YHXG$@E%DKFTa%N%MItA<vX&@!pBCJkc{$eF88w=aA3!vjWSC&V9S2hQ#C_94gYb1*<XVhA!~u;E4~fbv7x*EA;Mi7)VLhaD+2N_v3ins$sp-N8TzbeqM@z=6kZJy2&zYf(VtgIqOSZUcu8<)uz0HcR&lCm!Ow{mm|Ai+IHU*6`fCG_LEbcTt0@bi8s)o$_?!vCCh^W*FeQ@%(jGDykjl_3IftToyut5t0mt9~E9~<6Qa)r>!%Vs16O|qt=IaUsI1aier{_qR3T;DqZ9#>^kCibeGG9Oig0i+%D`l#k65tal_91M{_dzKG40z7feNy9qHCGj*Td`N*%@k@aFPKwocDb#h4|foMQQ78WhsT?#&xU-Hmx8W%2#(<h6R3FHIVqP~E>OZ2gvV71%USg<2L!1_lv~I9Q%+8)JVI|W_tI;Wgpg^`XfEUwr=7!gHZ8sDG0VwIhgC}Dq$uj9gXb#2p~z6vq}a6u-9%&vo^L17M0eDJxrj-LSTG?A)rAxozowEck5tQ3BJelKD-#t%(wkaoAGtK6Wg3ds_U{g=XvZnkC)!x_qWe-W!@rAS5;>sSLUKGK6i#|PW-?1lY*`BoF03qt9;t`w?!uTTYKW?XRlr{4SV2JMFI`_@c`5;r&Rk^iOhl%iY-cxQN?C{2a5Un?mhg$cu31iC4WLQ$8DsO@aU!ipt6f)8@=h!%jWFq+H`N2DjOfJ|g9FGp9TGmCs#7*>!Ba^e;aUMjxd8{jT4huq;ZUr)Du`mFVESlK4EnJpRZKl&pT=_-lb95Qb*L~tSpdDw9T9kOdV{368LjI%B-WCpe~DM8snI~;R3Z{xOg1aUXHpqRF@IT^xyM#)h9UK*OrZ-HhLWU#N0yUip%?DYghRq`o~{DHs~<ysz^Y}5GL#j{G@lov06EDUHqOv*<*}Z2Dzx#tqPl7Sh?Ag5x;c^g;g~||Jl7z=BJJ2!u>t-BYMp(w=*Ho}2hgBCKNZ7|X5i|KV|_iJcc?=+oGAKclsz0})mqMkCUjDA?dZT)ftX9yBLJmd)F)F%jBv8a5B6;esRIesuc<tjHDr3*2ACz+%ItPG)L+a_>}k?!{)OLO*&;D1d%Y%OpCt3&jfeg1JDm6+V!W8<501#Lc7g4M9{)C@aHRE+9umd(=ar-Uc(*d)02<Q)k5=78cYnGjD(iV$F~eS>)%Co<*-NG=z_y-4z&<PdkNZUy`@!7h)p+<SDgcpCDc52&nuKTT9ug3G?E@g3^o6LN0aS+2#S$n71%ZE39w_=6im0f&*YNGEyy<N$uHw8uzrIF*DYppyq$wzMe>N#SEajHf3w6>~hi7iAs)b`tBC&vjJDEFwc4k-!L{lTVsnBTj6H$G&sf?uCV`r(daOVcM&Za}KUD?vJyzF_9j<ErHtO61QdXNM^PCgV48g3}S=e{vC_H>MHbphnsZzEi1VYscjkY5P4A~GW3Oq}~ox;#n#C~p+^t$(mUg71AON;M=<+8A5k*jQGsvl+<MA5I?q&4i@=i+3+pN4=Mm$;ts;(qgY68mNE<fq7`GtBt@k5NZ4(ky+cvv{jiql>4X@K_^k6w%ztu6KhslFmWYIEuc~*>6Aof+YAxm5r9G72tQp|^qrn)%0qfq+OJhLi6!8%SV6h(czelWd7KKMCQ}qnd4+3x@LR(HSEy|Ti7_M(swgZkt`0XT!?U{n8n>8N!N)20NG%2<gQA^&8h!F?)j;P%GoHJCS%?ja1s3@QS9X|j?OwIjXPo1DZNb`*p_%tx@AcwUeTWdE??_Y26pO%q6;;9aVBWf}b^-*B%B3R{u0!}M?hsF17ZovJ;4z+`pqqhsemp;jvDGMBYCOgwbvK^*jK2*ZE4YWrGJW6vhH~hB;51a8&$V>{)vFh&W4FHfVi2NG;eX3VAZVBES+Wd2>pTFD!a`QEB`k`=ZX<D*ytW1`Lza<n5qE|aLc7m$aL~2u7n#&r?OH>^DTLE3guzQ9u5q|vRnb><SLnc8TnkTg^Ny)x=5Gnt5Tg95R(?u(H^MBMmM>P=SPqU##5Xq-(XFr$pH6-sxhPc+$;+bz%^H-)96n(@Fn}=MfZaaOOs73zpDs2m&WcgPk>16|*GY;U>l}|;6%o(B#t4A*w8Q%I-@bEI1#x$imL^oTcv*(&Uue-X6{tMW4q-3X7|}%{5G>db2Mt!8q>hg_vVtC8YQlOXPK^lqaurThiccKm9PJ$2)A>eS%<n!&IPxY};od6K9fxG^4Vv=~7#V0os$R~m`T%XB;5<I`B+|&89Ahn1-55nx`=MGRF?2X9N^V1Pj}AdK6XLH5CPfW3z8<wPr?fw^K--ZKUM$BW@I^k$81N6^A!n3b_|9yM)`eu#Rdy65<(EuEX(i1Gip(~*ye&N`d?k2=shJlAyX)@<RJzNsL0_9gY@caxP&P&VUTmuBx=vAN#Nt7(F8o=me%z5ab48b=9>_ApZD8q`)z&LEhC~PFsbW<7@9`7!*$kZd(fTmG>dWwOsESuN;G3Rt(^~Y;D!C1<UV*u3@3&biNTGnY%n68B!-nBWX$O!p;AMp1d+9zK3{1grXB0jB=)>6+2y8_ztk6|SO4niz!{cD$bRa!RX@~Xo-7k&N&EE~w&;ls!Qw|?1Mf1ye>3bB{0K;??+XT@GeUw8b=A|#Oh=L@!#r1w%PlofC=gb4rgDt6W45&^Jv;MR1*18&1NmQaS3(}c91eQIpTEh^*OgnI<ChMz&`A{E1uy%NaOTZ6_2S?N)cu6&DIhBoPq!+RgOcq*d)HPyw=|F0f3;HxAT6J|leczHrKI>c9!65zs5|FVuy~(w7sC}V+Tv9^brhV~0AK<$Y#MFuPruN<4WM@YkMPOZM50C|1u~>aanGM|&4~SpC`zLI$Q*gYPmvXE;u6}d8x0rS*@yw+ScDkwBzy3G5g>eldvF5c~L7?^&(_o<d4zaST{{)~B^XbgOS`0xCTGY~ZrY(;ZeQJ=qTu!eZg4l0@P=r^z8K&ZFk=JYnRlmEf`=kk{={o)%{!=ZeuO7yfq+_5-IB!S^-$5yWCL6PH)K)5<^?-Q?ins^&n1l^ELVZ%e4Txb*vDP#!@X_VsEC%FNBXGO-8aY3HEy^<sHi0S+ELz$d#Ix2>;idmH7`=!>l&hT^@Fr9Ae32T`?kc=!RE8+cp*SZNvr<~$3uTSZzOY9Ux;(VH2bk}o2W`oyv#KIzqrMScCoAx;Lp0TA<F&d{=!w8eaa33LCMMcmV5L={tJ_~M()*hHgX|w?!TIQ*PXRMc5O9$!Nv>CK`>oH<gj)GfV<z=tN?eci5VJ|}$`y9<Gu!cq_}~#W$kZfX@EmLgr#m(nnjqJ~5s*F~I-AeqjtVE`1p^^Z)>aX!$nIaJZ!)6Tl`3Tqn|SojlZqf7X^zFNcnE=t&nj=${&Q9p52=vORE+2)(-5`|3|I{WsX#j8%mxzvRX(APe7+6<PlV~$OnscoUZ|@&l0vhAeFu;)s_oawHH<w;Sf_4G_>?NeyVG;Zs){Lg$rS+!v$Nmv%E%uM@tseFn)MXyCxjj_pK;9!RAoo%^&ap?W>rqkJ@OX}k*qw6jd#;ULbGNoU*gzkc=BW`SJ7swBA`Rmkqp@H$Vr@ylbKN=fALU4jOBn;lyg;P23MkhCW)_yUpC;R{vlwRz%cw)Nk$u12Vv59{^p0!!6#C2Hj1>$W_ToSQZ#^Lk5p-GtgL;3?R^3pF*>g!X{B5C7j!x+dx5&4m9wsv39X8oVRumK;!^@uNqP}U95iw(t2n7_EiF}6g+SsdO1<6~)%jz^#UdL>ksz#Q9I;}hrCW|((v}bg#h>fpkkuKJrWh1^d=B3j2tk=y)de0=S2M`=cF+(cMo;<`j{7Q&^zic?N)0hAjYC7OQoy(QNLurwUlm$8B1eeTkMh_i0o|aUU#roWwKk`W$S;LFJxPPxOHP73lLPo$aYuKySq@F`HdZPpAL}}shK6HF6q$SwxF*NoT>C80<P>RiZB2T4f8C&V87zn=3|`}1Mgwoe0paUE5;w`HA3g4`8tmS4R@RLpR%^DdJP|u``fe5NDjXUu+nsx_p}JrG(X{Zos@6nX<xYbIr#$aPKU+jI$cXoPi7Di^T}gC3NneXL&kQaNI2)al^~eq&5`5GH*d$=556xT=lRwxRcg;blFLnH=b4bq;5O@+6D?{|pQ)tv4Dq1ehPBFsT$vj<7LKc)9{LTUoHY7cM1@nc$exHc9-Xpc4A%-4k3(49zyCCau>^CphU4xi}WkMwS*5hJ8zE*O{OSqYozdz2^>Xj%><U8q)?~2J|8go!BY56uxpEe}<rMO70kMw@+LAs;SkjogK?6C{*vSJ9rnDU6+X~^kRtRr{oi{wthD7jPSEQV4?D4a*g^+GwhNldWHW-;g_(Di$(3&cM;Qd}@#ju&l{2;@JIZ_;;Cz<OZ|ceaQAg$xTst|up);a7CFkC;XfgyVq=6e7=%JJ$`09#|_;C(~DW9$a$Wt1|k}10@L%$?C4YUNW_ZFO7kJqydl4;Sy`o0Z!k?AQeOB-I^>shF-*|J1BPYolaumd+exuOK(Pk4!D9%;ZP3GXCTHrv~v*1Wb=cTyP%+JmPHJ^p?DzrC@o5R6FjavYCZMFLXH9&xRLk*3n|M~^Dwx>c=fnWz68Ms%uwJs)@<|^43}?dp3YrHi5Uo^jRKiUHgv0NjKrwA{3|~m^aW1Fim!OCuqC{=AzIKc;zBBVvrn5B;?r5PB*lM8p5o-(M~WhKP$W)WQ2!eGGti7HIgy+3wA)G}ZOm@|OZx`W69r1KONuM<a59R(&z~=}fOIj9o&at!H$~rEIixE?Y|)i=!2VZ`5v%u{-3`H*JP>8uYM^;Ca7zTr1`S^G2Dlv;Nv1>S9W?@BPL>e}%y~(KH<RLlZX`zGHs%pOLt!a|4EW=MICChvg%)T4HJ&8Gj)bsqh=C--9*pX1LyQsXl!^gvChQGu;zkVm4kHF2{Lq$miURauoz4BbzC$`MEWGb{DqHzI<>CFeIpoaXjLlHn8GMl8TqXJ9>bn1UaNeJYc<+yG7r_#h2u(V$+t`Q`5>T7UeaQ4^h5==Z=>LN8IFt&fH^h<T`tU3?J<9e^?z!}{6V72kXO40?E&zf3YxWm$BbZP;h^EkS%B$=#HO2s*1Kf{#*`H^zdUafB?Y!z<MN?x;6AuBXod>m{&Bz5S=yd=uc0)%r74}^>Y^2j$4h5K1dPZZqkk8E63&=jf$&fWJ#0>Pbl4nNWJZ&|76cf*ZvM+e_rbWE{`#Q9#F5StmtI8Dn)$>zOvXR;|aZN!NmUQ_#6<`dd*r5aIOl+`jr<)Teq;Qn<QiC9PLpj;t-8CYOu}cQBn7bh6A_@!GnKF3P?VirX9Qj5=PiL&dcS)eByQxWxd!BV-uVQ-*uV8s8S~KXj0YsCFcj{AF6GJuZl>4*t{rp{(d?>L!lx1_T!q;uTQQ`BjLQV-s*Ned4+%Z2X>@W#(sP1yEkfp^Yf`!)6nJE?&XBW{?;e>}SCG8G82b&lbJL<67@ke7a+#CUKSaY8b({FarV*)al$*KnGA*LW&Q9i^5Q;be&*T&V*Q<-L_l~MPNJ{X>S{GENEolZ;Cg)5~GL*!+FQBd{?b?+B^+;-Qzsk0)u2}8>|(bxA+zM4_QzDQ!wd4!+bEikEX6o*_JA~F155=_|ClkrCM^HpxyKo;mPa)%_|y&$2m8<xmO%~?t&d9SW(2U3|`<FdQa^Tna7Bb5mXYyU2lrq+S030~DcL~X|jwi9N>kD!~E|08buI6*;S5uNNA5j^}z7`xsjelUfOcA0>1P}$QihxC#p6#^><efu{&zd+J<4Ur>e!w8jthH6=xHySy_R6$<`rZKurV>t$HN+hHVcu7}yqOIL6br?HcIstIWU{TQX!mJ=|VSwg4$0%IDDKVFK_KhtCJ_`6R^Rkeyg+ApQ)pFQ^#7CNNlfs!%PIE9?w3%#on0<}4`sP1G&QFt<Q$xo5VAXiCOdxbzvHV^$d(QV-E;hTHV#`6yI-+kZ#5sNyrTjaeAzM8R0D&nH<N!XgA!wLEn@fGc*`Uva222EBi<*%dNm#jjkmWUA`eJCgk#f&pIhw3!!`ZsITJPtV_Gr$*92Lnjq$%m3>Ne$A(pS&1QlknSSl1oCLwFM*w;M><OIiesRgJOXHP@q7<DviMSHQ;fp`-9d3Ao;XAemkj9_~iy)pe#X06LAZK04?<T_t^Wfep#-F;4-)d7rD~6(H8=zzopq(NbZ5EA;<v<M{aHL}^RS#6wFB0gzH8A=TZTHMG@n&l_Q4TteD+!CC{0Fqp*VTt%4o{^-vAftt%Ok#Z;i*zdQE;mF@_W*8!Frw5%nw+n|Q4o3}1nT6cF*aEasN(Eb-RaTLH@r%(9$^pS-VCw>hDU*iclt2)z!4`zu7#DV1kFO=iXQfm`=at#+TcI-Ab(S%Mduq^^kQAn@W_XaILFn4$Rc1Ocz!kHQ(8LK^Pm`-x+Ridu6sFAjQVnO_3x#m`;z|4%zaFzK8WRvqx!qDDktL+0C}`TY6dc&%f2ufGkpHfzptp34dZ@W8_MuIkzq=$nfJqLA*XO5S0X2ft!<@oz#~%xcEKfa(na4hD8z6Kf`vO`F*@DpWWsGH%iHtYE>}urld{_@v3iq*HCKvsP3LY5VW`JM0U1;NMLa7rq#t5yaaZ`?Kvo4M~&H3hgn}=tz01Czx36o%p(p&u$Yo3KG1$^yjojlkg0&gt)!*~ckrLBtA5#S_eL=!)nB_zlXpVE2No4C`BVsgVyW+gL-4zUTd@%4nK50m<1d+!0-VKs?`H|KLk`6m*78lCbPMuRa}_!$Q6w-Wi2qZg@;X~(wDe&GA6OCus`Kue7GqroXihgc-wY#RQ`k0y*T^Zhx(@I#1+`>Cf;ZB<lWH?S72Rbdocc0$yALO0mZLZUSP-+50;C;`Q{*wfIBdn$}}3J>gG)t#jd02=6`OCzJa%ikOp;H!H1DB|27>VrUCQ9LzlKM8noLuXnAVim+LxNME;xTV3=z?Dir2YZv*V*Uko6l_^LRA#WG&v|~aL*w~kZxf>iCR7)1Sn25`Do`TsFi=H%x8>GHD+ssK481TSvSa-?;W&EmNK6VKn%76D1gGby#rB#SWpG}~2#Bem!Br2)Hk`G>1PP^~g>3yw5uFF9b0YOK0*n1Ok>LPPYOlnG{)sm<b+XCsR?pV|%8KU;Hr@02;HOa_Ak`k(oQeL5_D5V<?h_3<?ut~Hf;nNx_qyK$Po@%Q@*DOU_eY0fw+V*^!|POolB0Fnv7|Wo;1SM{=%$di%{dG@)B&T8O}NZ?u=x<(l-ir|_(z+Kwx;V0887v$Io<8zN5lxyvi=7e7@liuCRZY&L3{!-Qcpndchp7EXB(xm9|5xwD!CkN!uZ5&T9AyAI6urDHK?%Ai(}#%=upuCaGs$_H!Vtot`e^q-pw}y8v0_UKGhx~%G@+@_Hr}0><(uM_oivjmXv0AuHBS$WxF(R$H<ftElZ)=ae+M)wHlYu;v}lBiT8}&au2lWhUGX0!1~(_d|)Y)#}W;vaz%+fnpM>y>skFx-P+$o|D@F~`&Qs(^$?1MfPCu2uPk02vtwgvxX=@{GP-h`QlCYA0H3w;@b^K-`AgGcXxCO|w=GdT=k^rH1S+FmgT4P>t1W$!F>gfTtTcqK<nPOSKw~5__B57t(#AeyEWHcBYS;trHDv$&rr?WBq&Iq7u5vl0^@)~+JB?mxnkL|?9WDS!b)ojol3Ioym``D#d$R++p6`Iw9ACiE%m^h(^t_zqKRx%?6Nh_Q{zBbvRV#DSe2k3Yp@66hu_g%vA)*k<_Nex(wZ6-xoIG#<k4Xv?IT2YycJgv@=F&V^nvQnq1nCCXjm576fNe4pRw*qnYD0RK1e3*tWk4hL4z)c?x!e_2hPw{}R8-Q0?))&j=4gP}L^Gt2$CjrER~pvYP=ik~6|Tn@s>1;c4rF<!b)^N@9>niSrBk<gyTC4^MUYcNzOPh*h9}HDESK5g!1k;Vi6-vcEj8>@$v>6-<n%83zZC^4nooG0Y<ClWW*BOiS~8obWe<=f$X+t4Ivup>^y<x-lTCeGHlQM>#QluYVGd@9ukhm${vD`L2lde-h@qrxBYbS3-Vp$*6#iMsH-0xEDH;~1UKb*<Z634#o!=-5Snx=kbNj2H4A@GpGi1cbCTRD?Hp^+0LXqqpL3q<Xap<xmutJw$3~!-AY*<U7peBD=rD>D>LaiZ-vtC_-MHW7|%(^oCl?A`DX+rV2U-j=ScvkBSBic;UfFLoUL9*tkT8mm_n_2H7i2gq|jlwG`EGXJLlaxaE@5%EH;qdvRWX3~jo^$qAsY^p>0#Y!iiKFw^T8-jQY~m)Tlf<dFwWfy5u?tvi1?;Uv@xy4pIMydTDIW*w+UN@~j>Sq~90BhP1lkx$HmC|1hpa9qjJsaW7seI+xfwS;0xp&YL@w_R#M(TaZ+)L)MO{`9rdVXHQ51yni({<~6Fz@nn4#dgo8i|LJjWh@nYjJV#Z*P2<9E*J5Aa;MV(b_r7hA0m)+zdPypaePp+mzLp4*xW<wsIk+C>O0Q6rI89k|B%+%3WRT!+5)L5vhkix&0KX>dLli8e$A!fQT9wwlk$X29)S{6K>{XGZ*}ARNO-$VUVJaD@E!DF<t6$rzd6ohvv*%n9>cV#;fy?+XuWQi<CtZhli5=fB}A{<vR<$sE6PNH-F+mdHJwQLRA*f1YErl|L*UWqgZP;!03DY^W>GMSolqLoLs3u^rF&!26m&=&0K3;Ad}5X69@*1_4t!+g(F&E;`ogL8hg@axu6-xE4#L%FZEYf{KJhgV!KxdFFLeKCu-k6prmMQGnI~#aA^$)OZsYzf(A9LM@BKJP|t5(0Znh=4p0$Ms#djJGxA9;Tw!fZ!s;C&emPPE(%9gzb(BXucfdUwh@^2RC%X4#&6A<2v{a21hg*hkoZ^Tu6Rg<6zgavqvo@ZZ>D!#x8JFDMGs}jG>h7z0$7ocJqZg{uw1XtF@z2iQF@nBZdvD$ud(MTJ-s)klhMHH$$f9BYXZe}iR+_oyjVUu$wZpZ0#r5Q;!kQ|xsoj=mf#XlPq&z7m1EV&nDjhuPhkxyfsP1yewywnZbWCs+j$>hvE(gB(8<3{TEjjPCrP43?^LZI>UERg^TDqBgGZ@3!j=%lsiBDqAssB>VN<9`(!k&IA~U{(Co)i-pGSCf`50y+rVZbg19Q+``GN0}S6O%mQ&}K_Kc}}YUv{@pdyHS%*8qIIqS~)Rdvv=pBk$2=`#$Kx5etAc_yY%76Vq)ia0WT&19fr9ou2>#im+rvo8FGH>}dqs0jWmI5GzPl&b&8bGEA}(^ob+}Jc^yc9eZY_#8K)>9<>gnFguwCy4p&bcp>6%>RiYbC#a`LBy9Scf${<Ul3Zp4fv+LDT9Oeu&AL(W*dddJW^|?>&>K<%LoTHq0o*7CSv6eMnReQ7M{hF0J)Ym98;3w{=IVpGKuYv@PJ7VOFiDldp`@<!1vPLFI|v`u`mapFoqrSC*3*Fu+QaGdJ7jmX;fj{+3cUm}(@qu4c#@fYkYC%;SO=ch@=aN_2zlmc3C2#m=h<2}SSO?=RiUvamlq`B4B-0-0*%@@xz4yEaq*Agy{$OJv9?6MuS4&)<Ej#qnyYG=cGA;^L<K6ttKx61XKRzdH;OY@tWe)Xw|7&!sajwN_RU!l(Pgd01We!{1?DcSQtSjPuX+L5;58W$>^o4^@}i~Z6j1IvFfy&!f4(5NbrOR}Ojg|&HC=)T{yCnXE@Wrbo#H{+B$8D>x?RHf?i9leKWs9o-)hU8k6QVtpFUYI<%`li9MH-khE5S9aB(hajUfu?lyuIVPx7&SK|WN>=!fr+%z6EntUG+!kiDHVtCXAD)5C8G@jX{V=ZW-z>YOITT^)8ZC)3wfXR+K@4F7T?B#A_3>0ENEg?keZx`4Fz0fh_jzC@kpT-sixIn;T*b~i|~f0i!lhF#wOa;0mqd}if}0sT_A`AgY3D#8IDp`}`+8z6Rt(gL+*xqs8hdw{anLaM^E%6WoAu#iEj6ilIVX^Oaq6U4`{dq0S6#A+{Hf$V&b%&g**@a<49-$Rf=+@c8)$|llt>(s47(BT!2dnZqR;bi#NT_2t@(WXFd@Tb0I*?fVS%_54Az<yvp#cM(1#XfH-LXjZPdEVV*VGc>#ufg<#3AQ(*(ZH=u3A{-Z0mk{;)e1O~+C8Zz$gn5%8}SO|P|{(Kz$Asuk}h0zStQ>2@D@bP{3f<*I4@~o_=ZxmSumLcoP<UUfL~kyXdJ->aRwyg3@4}omDNR&Aw`}{$^0Yy9bR<kuu2Y4;2XccDB9{V6Y~4?;Z#X7qw1jsNJDEb-fbx@t$e&07JQW60iA9cw7bcvoZ?3vGcwSsi}tSl;!5*eWjR1HXO`0u+82+Z%y(Xrsn#=pZG|AuY|@ao&q5$JOPNyIO-ek21nhUc41;%a<AyG;FlUt^qsPpN$a6Q)(mR|%H+T?d+i+TyYx(s`V(*Sk?d%;}yQOWScf9Q%Sw?Qe`*9;YM(liA8lp&V<Qwwsv0KX~FOGtY{z76fW^GcQ2-;XI6=P&iy?hHaPa<L@d^SiUvuh@}MsR&zIaC7@@fx6jMr1Fl0Do)=`Mz=|nHAHMJ>i-{QHXs<P5X}guPu7x?Z2tR)^2V=;`?X~RMH;p(~g&={33U>3`5!Jv(NG$x6C8Vh);FMYIf-Lj6{z@>XhPuhXq)WoxY1i%5<MaOFZuP7TdjHZd6!EtX((TPMu*hEV$5`vL@!p7&G}Gq$H_N<w&j>BbYy)T~P<BXJ~Gd(LypTAImAA{PZ@O`;x|ba7%NAO^{}G=FQje*U%E7+X9Fei;i!-vtc3FsD8HRN2{0!LVBj<i#6}Afi)nOK|pmouJUAUuG|yCT39_&tr;K2(P(1tUcWgh1tES3JW)A?M{@9r15twr!XR!6(rq!#@-B133wnc(%Tr}uae8un&58{(Stiv;Aq(+og^o8dHaW>B6OIo~u^-|4#5!l_4yzql%p+MOp1CuNKa!*viY>QK*Z@T9Gdvt#T@k0qC_-<F68V`42%i`Koav!QbrXoc{BR6FJ?Vpj4!SP%e=orLVg0i>0xAD!$EZCvkjXkoD*N&t6Oks?4!-x8-r0%M6l=MJD2^?Z{C~%WhEs)gW0+@DvP8YVEvmjoPcqr@kD#fNVZ*r<RT<0cIv9Z!?p_e22N!V8fFS>>@485J(*{aUT7rs){s9Gl`V*g5fS$L5n`bcTG|V;hMS}@Z8>9^6S!3Wj(Hd_Y?(i!%kW@N7Vv<vrDo}`ZSju8kFkwL~A-5~d_|{nTpqsrg2*1B;25mKCQQ|UI5QNvE|4do=9l>X5m%W`)Fno+lzFT1Q8{G!^M7g%m!=7EUPV@AZL-ICy+M*_IQK(Bnn-lb)>Rb;$X@DS=%S|H%;crEB?<%`0bW$c6ot6Ph##vuLE=l5r3*o1WQv^7I(4~1NTb7>sUvv`cC}UeAI|DaEI45DYc9inIaX=NO?IrpcgLIj$h-8}x>TK=Yc4R2H3xqEvI}t<AqY>08F&@zWhpX}(2-?CR$Vs!`S4t3NTjJ=fz>zbzeMm(1^#()&@xc7p+YVM1Pw;y_HhjXYr|D;7he7#i{;SYC7W4U7ouBx~nx|FUQso|{cWy>)&f@AH5zrh_zLvSZtjoBoK6Y$1+V&06@CeYIRgY36@>reieN6#1%*&5mow1O;zfB4T?Z>D^(ufZa;UR{kSt3j-i6T)-<R#BKtdB9iQ25B!e7<<8VkTz7ZDgHiZ!;HJqihg_bxH=*>-`j!%w(ux`e}zo4EM;~=Zgv|4SQ?E#8a3k>!w0oB>OocyWxk*oIluX>Zv2%ZUNwb>M&SjxL`FF^l$4#GPD9pP%Jc1<OabNC<Xx=pBsrY={PuIK5$;uCV;}o!)p~>mcwM3mH6n^y_uh6x;xZ~*w(wFKsu~-xN*uj<gc?ZE*^zwBSe3&#&uG~tcV<NX|_MdK0R%(?T@cG98EKI-dOq;=vT71-NBBLQ>zWU5nmafhLmk|KJW5@G7|%#pHHo{6l!I5yQ~hU5y$Z`E9>lQuigw%_a`;hRW`Lu+{Bb?33@+FAblOIG~v4b%1E8*_~9fnEYWcgQdG>}@k=8vr6Hdo3%+5EmR7<qW+Va#u7kX6(7QxzM45Pw;}zs}iKB7~YlKp@^cMCDD6kXNdTLd;as2?*MWhh=kX#l8W=1d?=K;sTtrYh)8M>Yp!9dw^UOJ>padMy1><<|V&jm(_w3~$MIPCH`jFf$M0cG)FH)dBqhU`LEF?_{fJ66%(u?N%v+np>N?m#I&Src&wkD)y%e6Wt5Ex8n$D?70YiBe#o@!XM3Ec693-yniPcm%N!l8gGyxSxBE$}?*DV($ey+7Ac9V}^P&5P>cSmgt2OL+4q?JP}GX#+rzOS<b&}&5HJXTS6(<%Yv1VR`AiZjv4rIb%o3X-&pL~)KsLw_dHmnWH+}A+(Y4Puu02#_=1g?yW5%Rf?_3RN<`pETM_XOqkZJ5?f^GaR|2vH>P~vM&bm%tCtu~^1`^D*0dR}?_`UGn(50s*n(9>}lQefq5;?%O2;_20CZIf5R!{=t|20&EPw9%y3hh*cf%AK%qWPhBq#u>^ZvD}r=*(6RMzcav&d-8+f~&yvTy_NaD2|z7Up%9bzbBzBNQUA+eqBIG_5}$N)6n2x$A9@B6qHj<3=iS9G*2=ygO?1?t3X1D6(Zs%hR3JNzz96R@Ja=3Bn2=7V}O}~E{^j@xe?@rXN?HvAeA6PIxGp0$<{UBPjytS_V$mgC=xZ*q{8WvA)J*Tq+nITl}4WZ?hGk$?d+XSF8Z#sb}rVvO!BS0zJvMn-#Jsj*B;SBC;DoCq+t8`R2JSC^0Q-Km3HK`ibm;};>W`0bsD~W)^n&V(~d};-En!J%bh2*tP6lw!|#k@kK?yyJnI+l$mgU1M<6@8Ex_spbOk9w>^_;R00#G90dBs=KCXshqh1Y{9u}amt?O|)j;z=EFGe?BA`-wyDC(r)2kWLu9H8{I9C<qdc`?!2bgPu7G6I148=03P44$l)(!HA<!WK#HpJVz2FxQ7fF1nvbz1p)?CeY{S(4!U50h(X*t(k2#OB%zfKaf|6#uuGSN}$WokE|K1n6!G6eCR1^PrnS|Dyo~69+Ga{Fjs0(5P$>R33UTr8R*2Fh!4aMMU4$9Q@t@@BM?}Nos=g;ku<D^TxxXY!xKx(+Lheqk0a?kvTPoFQ>Ni9@Wud0+iV;&M)JLApf{D@0%F~zT;DAMS&)=dZgCu0n)m7q3CK9>WJ`-=%NBF_z+~=1E+m#!QeiV>Vu*UE8Rpf8Yn&Wfl;a#-RXSf&gix())EnY7&jm2!nK7|gDS~cMV(M>w!eiW$@FZ;Wy%o(0Gw^(%A?w|;WW8B8Y{X{{g|jztlgUKblOBy^7WNE_3u^#Dk@$en_y=58R#TE`vYucZMeeqbB5e@Bvz$V+bvbPiugJCJ|If2o^&LK{N<3ir66ublJ(sR-x3y&{280)I#k`#KP~bV64sEqL(8^<u7qAPl;$0PwQxS|avsUV=ja$e#yvus4#dZwhlkDw_9Py#Nf1a`wU_zjckA;RH(W^u~X)&w@=m^ylSdu6jZ9H0TKYr6?x8+ip-$EcM>**zMVl8ZUxhM?|{@?XZ#~BYn(ziZ~p<xkX^{_WPi{N#HpwHavmf!3%90J<0OkR9pIA*brNeU=f8t>LA_plY_=wB02s00NYCWGTt{fLrX;SdPrytg6sD!;!#)e2JbSRy-tO+@%bf6=_Ax@G|IDU)jn92LxFqsQ3hG*N})&YXL9EY`C#fJHZ4t;wTvu~)@FxC;ok8aipO5S9#<xyOmzi^$oOL&kmBUV%v84wmB-pO@<300Ad_k%sHG_vBwcCP8V~vcCulQ%7cPt0Uj;OuGKC|2&!7f;=7zRV$PZ+rO4SxPhyP-H!~7M(&n|$q3_ZF1qKKS2WoO_>JEzY4VgZ?>RzFdD7bO9~c_J&6%i~0G&&cpv-?s@N~7P{5ElIE=0x1d>)?$f<!a~DJ`wyvP<SgD01L)skgXqpOobMj|TfED^HEi5QDpknwqW@mr}|yygXX;bOmoTuSaelA8FWcQhusvKXq%r>sow!=G5vreRw4QO+ia3?KUmgiQvu86isT<i2Nb-tqyMWpgFs8S_&>c23hAN;EiMNET`>46$}8@!i#25$f`p5*3Hx>)8q?1sO?gO+1hX_VwiR4loaQLv5UZ;bRs#EJIbE#^w}kjf+?iU9yQwKG`8n`N<GD8l?t_Nc%}D2AerFj0T9McT>=9VA)O?@2;h?@o#r(J$<28r39Vsk%SNQ3FJI&Y1wOH>x>245Se6hzlVU&}$<j2)0@R`THe>2i73GiOU2m$KKqYf5IGx;sNA3ZcG1+Sbxm5i>g^o9S#*-!IJrl5?!?dzOLSLJM$)errTQA0~^N*D66&QH<9Q-eB?wDOGQ9Q+K_k!*dfN`0v>j0gI3*b$F*L7}gG$&^))%g7;NZjHW-6Jl<Bo@LvC#H0Scp=^wt)O`ixiUf;c}di!U3c*)lNwOtE5nTKpP(7mt2(S<KMBSk{P@UX^uOAX?+0I$tAJihUz-71p?gG$!=3VCDDvmrDC1oCQBn)R^l%fQVfGDS-t7NoLsJ$9+#o099vVw*;WUI%tho*RA<ve07`2@Bd8rVzb58AQ_fn>SW`e2O>Pkuol{f)-KE{Jg#hu|K&i>3N%7sjmwrXD!y9a@sP#S<+EZF&AG8;p&Y91m>@GKcnn`1!;{5cD6QJDzwReSyz11&^?=s)Ge-*JVLnS$Q-0CAla2D0I9+SxGDhtFfh`V$3<_meFgVp)|ON*Jp@mgMl>z~Wxa&csP_?NLJ(eiEL@rQ#_(1?)tv<Xo|?8)CufPvve1!9pM&JmaBJHufGH2%W9EoL7l)37MAfLqA<1mY<kJH&g9voVA!a%45Q#ShzTA3`m|x{Ni7qQ*alKZfPtOitx4Rz8~<X$hGKsCYnHVtSyRDBv0=orDvl5)(v%)4!XG?rx16)>YtzIT0}{ZF7@bRWiCK)oFw72IiH(|B-J~1c#mKTx_JQFTH>pl0Y5zaQuC#eyO&wV;L24&3Ya6qWA>4J?{A9cI43zkUh@TCnKzAwH&pM;81M$tVIlW`0{`MY`5j0IIO&HL=_0U#2Bidwk6;r^J!FcgLgQ3@fnexKOPld-b+6f`hO6u1PO01CyUd6kY!bePw+M~Mnt3ZrxII}$&~Msk;+nb1on}pLzQk@0Ta(IBvWI6iFg2A5ff&(LpD_)|V;$hhN2d9l7NTzl<c{!mU@W{(8$u4IHb@&AN@^MPoLNDT3}38)DBk~cBmwxe@jvNn=-SVb|BTNN95nO0f(5?^lI02mH^kEVE*H~^qbT8cLXZcT&Pq?BmxMUW{J@j>)q=1NU8l)o^5+ejk|_&~u#T`?B9>ePg(H(s4*Jr~QLBbtYK@Kdf06z|7jDf}4G9(XrXbOnr!6y`3*MT5nKZ!yllO+PATm^&tLyb|A{ry92icne##CG-PM6{t6#8EBwp2lsbbgh(ihPsxR=ofFd<lCPwPWh{!uHUZrZc8=2@f6s;NoCTelc_FKk!d(YphGJA{a?$;p`iJpO%XpGvBoFgK4%7jGH2MAv3t&ud^L1bZ8qdq0j=o2yGyo&~hC*cP4>~_K&OsS_jC4k)Ck`s6TwxD#r!yW&~R@=)0gd;L1~RnnE^lzDn3hl0uVlXOdpNW4L*o297};j@vuO-vV^+$>U+g>u=<K89#W-AYNZOu8hCbKg|B%<VTP-9>~r9K>xO2xx3}7mE)#zN0y+XvZ1Z=&HeiZLU|$R6{6I{5Xyq2z)a~;{%l#Mb^zFrlVXbCcpQHQgNVRAXl9?=M$lJP;Iozk",497264),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19811},{"Region",55303},{"Dynamics",27011},{"Geometry",137862},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48111},{"Cabin",43813},{"Chase",48422},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",103850460551305},{"cab_ironvale",79036197554146},
{"cab_braunhof",129308342037862},{"cab_rampart",97940936982834},{"cab_miravo",122681223585082},{"cab_zuffen",75717786333989},{"cab_gelande",93786606153640},{"cab_sovereign",81933101571267},{"cab_vantor",126750034288441},
{"cab_regent",129802658257154},{"cab_serafina",129866782473645},{"cab_valor",81677122544853},{"cab_torvane",86340743794456},{"cab_kaveria",119121786830178},{"cab_aervelto",91034928836118},{"cab_spectra",131259769177797},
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
guard("inside82",function() 
VIEW=Vector2.new(1180,820)local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t=os.clock()local function got()local n=0 for _,c in ipairs(shelf:GetChildren())do if c.Name:sub(1,4)=="cab_"then n+=1 end end return n end
repeat task.wait(1)until got()>=55 or os.clock()-t>50 report("INSIDE82 cabins on the shelf",got(),string.format("after %.0f s",os.clock()-t))
local function seen(p)return p:IsDescendantOf(workspace)and p.Transparency<1 and p.LocalTransparencyModifier<1 end
local bad,rows,slow,most,lone=0,0,0,0,{}local shared={}
for i,m in ipairs(Motors)do if(m.street or not m.hidden)and m.asset and not m.sourceCabin and G.sourceReady(m)then
index=i cameraMode=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 flow.protect=flow.time+3 frames(4)task.wait()
local why=""local kit=rig.kit if not kit or not kit.v3 then report("INSIDE82 no kit",m.id)continue end rows+=1
local have,plain_={},0 for _,k in ipairs(rig.skin.parts)do local n=k.e.part.Name local q=n:match("^(SI)6%d_")or n:match("^(HI)%d_")or n:match("^(OLI)%d_")or n:match("^(ORI)%d_")if q and seen(k.part)then local pic=""pcall(function()pic=k.part.TextureID end)if pic~=""then have[q]=(have[q]or 0)+1 else plain_+=1 end end end
for _,q in ipairs({"SI","HI"})do if not have[q]then why..=" no "..q end end if m.asset~="lct"and not(have.OLI and have.ORI)and not(kit.meta.doors==nil)then why..=" door cards "..(have.OLI and 1 or 0).."+"..(have.ORI and 1 or 0)end
local st=kit.meta.steer if not st then why..=" no wheel place"end
local h=rig.skin.helm and rig.skin.helm[1]if h and st then local at=rig.body.PrimaryPart.CFrame:PointToObjectSpace(h.part.Position)local off=(at-Vector3.new(st.c[1],st.c[2],st.c[3])).Magnitude if off>.35 then why..=string.format(" wheel %.2f off",off)end else why..=" wheel does not turn"end
cameraMode=3 t=os.clock()setMode()local build=(os.clock()-t)*1000 frames(4)local c=rig.cabin
if not c or not c.model or not c.inside then why..=" no cabin"else
local want="cab_"..(m.street and m.asset or m.id)if not c.d.kit or(m.street and c.d.kit~=want)then why..=" cabin of "..tostring(c.d.kit)end if m.street then shared[c.d.kit]=(shared[c.d.kit]or 0)+1 end
local wheel,parts,own=0,0,0 for _,q in ipairs(c.turning)do if seen(q.p)then wheel+=1 end end for _,q in ipairs(c.model:GetDescendants())do if q:IsA("BasePart")then parts+=1 end end
for _,k in ipairs(rig.skin.parts)do if seen(k.part)and(k.e.cat=="I"or k.e.cat=="N"or k.e.kind=="helm")then own+=1 end end
if wheel==0 then why..=" no wheel inside"end if own>0 then why..=" "..own.." pieces of the light inside in the eye"end if parts<18 then why..=" only "..parts.." parts"end if st and(c.hub-Vector3.new(st.c[1],st.c[2],st.c[3])).Magnitude>.05 then why..=" two places of the wheel"end
local eye=rig.body.PrimaryPart.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)if(eye-c.eyeAt).Magnitude>.45 then why..=string.format(" eye %.2f off",(eye-c.eyeAt).Magnitude)end most=math.max(most,parts)
end
slow=math.max(slow,build)cameraMode=1 setMode()frames(2)local lost=0 for _,k in ipairs(rig.skin.parts)do if k.e.part.Name:find("^SI6")and not seen(k.part)then lost+=1 end end if lost>0 then why..=" inside does not come back"end
if why~=""then bad+=1 report("INSIDE82",m.id,why)end
end end
for k,n in pairs(shared)do if n>1 then lone[#lone+1]=k end end report("INSIDE82 cars",rows,"with a fault",bad,"cabins used twice",table.concat(lone," "),"parts at most",most,string.format("built in %.1f ms at most",slow))
local kits,noin,off,pieces=0,{},0,{}for name,kit in pairs(G.kits or{})do if name:find("_t3$")or name:find("_v3$")then kits+=1 local n=0 for _,e in ipairs(kit.body or{})do if e.part and e.part.Name:find("^SI6")then n+=1 end end if n==0 then noin[#noin+1]=name end end end
report("INSIDE82 kits",kits,"without an inside",#noin,table.concat(noin," "))
assert(rows>40 and bad==0,"inside")report("INSIDE82 PASS")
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
