local PART={start=true,home=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpbTjn0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCL7`0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-V&QRSb<-grEWQPyiqtk;y}1iAW%a`Q!tYp$yyD6^v|xqQ+CAH3N(QC$K<T_6~M5{MZtGAD#<ip6Ogr048r9#C<`X5xkqC(;ab1l~6i`V4Gw&jiIe$-w!}MN&KR^c&Gf|?Iz%@y|Bl%WGm36DWi;Wvrv*Fxx3}V4%`l)?2Zp;Ul_aI<NVfGu9E6sQ?UrXro?+Gw17*}O38Z}w5UB$k*buRuy}c9cIi;>To?-1tG~?P1rS-40^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX{Lug^hyWQt5NoJ906-A{z}-0Xl)rigg%hSl5N4VUW86+LP>H-zII|@zZs+6lLU(t!iOp3enNmtA<u(=Lu*d=cKm?o$WC3OYb^)jNv;l}qM1|yv<zJ?2^K<TN`_A3JoDZP~_oE~<oCyjFnRsbN=(1veultal*}3w+_sa;0_Eo)<1Wm@*_p1N*!pwg4e5?u*fiPIKqLIk53j|kD47xww?e2H{&AC_IXJrnZP9c&zq$0+_L`{VX8jfGE@(tgebLjp(Uv-sQBB;v5g)<SAEy)%4r!Teb%a)rBe$#&6tgian)UAo2y7`j9G!dJaO3`-P^r?HQ+k~&*>0CP)oe_I<4Izk>$Qz&czkbj2`T0}c%J&zv{Gh|cFtOrN?#G&yoxkUU-R>6lS5W^;aWoY%yKE>lmtq)vE?q+if1A5|yH==s0rUxto@Pain4mD1iHm}!GMTt!Sq9>QWmtt~A`<z~O6B^?8*J*}>TBobR=-<6J8sbL^SSU~T&EVmAcIxFDi}oDCSg^i4HzsoNRS%nqrrzu-^_hy?bO^&Z~Oey-v_<Wz5c-12z^MTQHE0c(17s1B6Ht)`Uv=Vh6Qa9^{9tE7SdrXln9Vb^J56N_1|@0qAGhlBMa*;JDt*8SL)@GeZ4o|J-MI#J4&uvDpH6NShk_iy($z)N%&m5K4<mMd<>m|fU$G+hcFp_{5o~tZO!d$Tw=t(kFdhk#QCXn?9aK@&?rjqfKwUvaVrq(YVsKJ^JCZQ`0ZoY{m-MrQ2~X4pemRsfkKpk6IO-k>D-;&X@^S(E?K;=P3#CQsp_k`%L`xg{Xz{Ojn3tnizQ~*Ki_?Ie(wt(5p+%lgTN?B$)%(&tLLw#EBA{P=kcF1e7(*N{r$nz32K5O(?~>2`{jg=VQa2~&vW%%k}`BO0;-xIgUTtysOMm?iVTZ<X{G%kD_nPH=UrA0kuo_G6&OUO;bdaPS14~`*LMBf+qL`3z3<m&1~8y9F}uX5x=(p-;q%q!4X!G$y9=O=80P;$tsogn7#uDFLqU<yT+fW^)D@w!Yo{wm$D=TbO^o1e@0}F7@X-((OH2ld7mfx3%e3ojUM7JqNWtQ|Nd@PUc?Th^oGR#2w@rD+#7is8cHfq^B==)~Poc*~hp5B>X_%+4LMmdDQAp@Ih1(-g2=wt`J^^#lU@ouS>(4D47g8MOoBAB;D67+d6h;#py62$3K7c7qZ74PniU=7E{0P^3t||0>jBDL$KgAQ6LPbO2^iv>oo$P<PN;#|uH1ks#4Mdb6!Jl2aCuM*%)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)Y7gO1T-XHcA`u}p?K#7RAyMh$5k3l6N>QkADi}?~1Pw*`b=57s6Veq##sB(xhXVO3sSGATfq_)G!I#d|Md7F{R;xLNX*CBmt+X&etcbN%NVIIF<v~>vA8WO>MpyicwG%G8><N{Kbj|!vhP^N9bYC_T6h$4SD>rfO(z)tG*d3q^0XCXtjWVnUPzQ`mGAF(cmUU_-4Tp)<T3VyZ<78Q;Y5=P_j}ypRj~3CBgN9{_OdKSeAz?{RB-)ucNJx^d9v(PVO8}6=gNQ1|#KF>hurivbQLCj56P1)E0D#uAFpM%Hjl^*ZNlu{$Q%GXk&`6U~<g=mrNJ<mar}L914b7yXH3Lo$rcR6en?y_w9{?<>41<M0#KYrcoif@3lV!^INKOwXiRpBzFeau8rw2*Ic|I@&FliW~&<G>ugMZQi#6l94+yHH(Wn>N&(I-Pkg96Q=gCZM^GGTTwj4bMc3n+kK0*D2Z1gtD#4S>lq43$|bADKQP4OT}-?65iwHk*qKW1%TU5QQEx9F!bPSXd}Ih+JSYi;K)+;UJ*^%X3NVp@BwbDyv;saBy&Bd_Fibk%ktrJRlK8<#7OsMx9Pahqw3JVe{U0>hIfb0AVsTOq>bKgioo1aX8h-0(&-iNTj@Y7k=^WE?m24k4xrWx9j_x4H9N^&uKO1FRk`zrPZvKfWyUlJQ|V?es=>dpoPcNur;^m>w_1JX4Cmdp1&Ym6clFRLRGhye#`=h-mFCNPRB8X0{{d7<B|X<7z+pEGO17%VoN;)xL`CGVlXf{)Jz!nSEy<F={d~35>dzU<W0+dmwa=$A}JR(L7r<>(B}Ecvz9*qEB{J?f{X97rc2OF5fG+on6+{%F&UWu2BiO{PkWtbWY~KK0e@)l2#T44ajRdr1LOA`^I#U3E$k=xJYGPrdUYlO(u*$d^kVTm+T3hoCPaa<htk!MJDyi`w~3rSTiRX;=zV#-0|=N((@jmu&c%5`h6vl;iu{6}7w8!0$d7E}-c)&|j^HzSw>_C@%Lkb@VzZL#|5dii6Zvx}hzgJ>5j1lIT^wAhYgJb~$2X)Po7>4IZ-I)MEIj2ZJKPIfjTgWo-&>)w^37f>_Sd*oDg!fn_$_~4q0^!!(o_%yoXOj2LjEys;m(lToD^dO$4NDT0{lf(Y+PtLLg^p7q%oB*)s62+nvo%exQ{SHXF>?uP1_jJ`p<6SDeK?_Wernca}m@UxJz5xRVDE$VG4neTD8v`uZ-l|Zn26hL2fDqkPr}H>Jx;Oe0(Mvq<c%pfdD$DhV1qA1*hdmThjmK6fjH~)5kraYPpKFGhnmu+w|h+3H0oFr!UyW*czrd12Y=RF#_lRRB@GCrEWRrG(sNFIIeCk#LpE=XoS|h;`x&j5rE2G){Lb~1NK-X5fIG9Lp-KVhR-pVeqNc7;#h~9A3pObyr;?bz5~n~$mO*`#8s^%V%??dcvT@6Q&djlU4SbHb@vxEMi!KH_`d2mfrpKe`X0AupjiC1$}2{!HYrG753_Vw?8ykC8v%o+GJOYdo<ILfr1Q@EI`%-%P<R=uqstW}@xP!|YXk+TwaiKS-!zh?h-$3&%~!8<yA(gd7AhpyzDOA~t3(cRtqdTXV=VX$sv=<_R)Rq5iDS2kj=r^l!r^2OPDRPgu%Mf**F2Zfk`jrLamjL;m{Z1rr`q&|H~6W5nyVNWMcBii@PYwK-m-j^%S3S%##Bn0<{9+|`j=4&HGxd5mn#)OQ1=(F0<>YZ`3|~O0v6Wu1=knaeF;+8`(VOugvD1tnKfNX(g9O$*xP70*F3vvCAyR6>C1_EcK*Cb4nW-~t_wzzuV0Q(B?8rOKr$lrdNaiF?=}9(yHAEYtf(|BzCxNKxET73$(3vfR$yDnePMrmo!&5@TAM2+dU{k9Z(>?f!D7PzqlB(B)fu~Nd#3ym@IyBJYF%WJQYpcs%pacLiB?O(gnap~64v^-S<JR&>c8+Tt_06d1YwfY-o;8-9}GX_8>NgDPsFHNDD&@J532JXF!e@#eMA<5=vJtPPpv#wX}RcV%G-Xw9i(9vX=<MYd3tz`K)yFy93JLzxX25OHcJP@Sw}deO^s|~92o`K+nhw|DEF{eRD*F`pSBtzF!9DbZ5;s3!z6MuGY10!t*ctt#GtKL+pOudyA+n5s9PoxRkSjRD`5ZCyH)EAI>kl`SIU68{BB1ti?aB%TMQ}#nTIFSc`C*~bygY~kVUj?0m=a@{Fsp;8RRxtC_iE^uCx6l4T!6H=bY$PU$ki(j^i=qvfd_PT#LoY=VhI&8SpJ$=MVQrh_;IZq@EhL6BuQS9kFzj^0@-wre~+jTw5!*-6Lc{lF=TeAlVU0zQyoosY9k4DC=H`<-hnZhKHe@mpo(v0M6&-lg*GrWaqW>DF!JtF>&;QT-h^rR>#)c_87=;mP<*+)du=^-T%|?l3=?s6?Qr0D_1uj(c~)Fw1yqa9~QeUWR4&wdy@0Hv<VdA50;Ea{pS0cXlgGd-ZLbxWtHXm@me+}O!%pmYN1M)^z<l}OUyl7mvkx-fr`%rjBaEbg48aRiOscIQFf!Zl-iRkyaSE;uq=6lm3V@qRSDRe(OFwXiEEfzwGeR1Ozp-L`MRYp*!)3?GT)p}B+rpr*Fh9-QIoM%US=U#j$9;LFo|oAC~lZ4{5&G;y*N40Ps;wwB{D{`*RXpmu!qUQ8HhZ<04Bi1V3nmFE;&tUR@zGT=H2OnQ;Et4Fz2&NhM9&EFDr`tdT<=PvuUN4)>&U8|Ji{{uD3=Vj(%3znp*ULpa9uyemq>=3c9b_;pvBYi?k9Fdz~fcL~*^XYdpNsLEKdXNT4uRtAtxLST!oS#5s`YONMuOEZ(75c(ZU=WF!XpzygL5-sH#Jq(lht?TYY=bNO@eWQn<|58acg?Slk_kr)ip{-2}ZD`(Ry9L(#?${;Zu>T{%ixiFfyFqJgW^Z}NFy!CZxcgjYK5T{TQ>1U(3A85#^!-rKEqFp#QKE$K~Z83nP8D&GRnYLY<?MzT;C-yyu-LE7da?xN$v_Z9RlX}M#C`v?QxDbR@N{ZELkp^GDHIpvM-Ih<7WaU7OU1aDWwfl&_)O<7%P{v~XDK)$Z(=3p+>rfx8`UnDezna?vMIx|6kQPRS#<xOgVJW^rt<@vuse&%mn|oraI#1M8U#SM%U8I)2VGCZ3@{iZ+f}3pu<jt0(T-M%e7$58SH=m|Rpfo`cbHbHf@W4HcjF6kH3-hgi(J{5xw^on9<F9XoUBee=OXgd9J*q7&ohqN3g7vbDdJQ-H?f`uPq8s5pELu9RcSHe|ttb;ds(EJxr`_UBy+u9)*uZ{RR~MU-8Fi;=DXZW|cmaz@<yi|R_ea$@c(_hT%r6${B40YG;CKWrfw%V@jrJd8FY(phakE~TZ3??K?81VK_=mOW2Q$+g0sHG<3Wo4wc9nB5;$YE10j2GZlG6=s{!^sX`u7EtJxLpQ?F(t)^NB7deN>idBgZeEAY>CO`#61rHY7BvMoTcNH?DG{lVN243uXZ~qu*~%c_;;4s~f3h0_(aUgoX+i$U@mFLHL~9B@Zs@|0#~2>frOnboX4N3<n{-kqZ8#aUer5BZc=fD}+B<-k0DnSyGvN6wqX0D<-Zpu-_!M#K3E}<D1t$1(=0oJ;fL_tJgg`A5yVGXQ1{6tK{rvqk?cc(MwRsWk;gOI>}5g>1xiqYyZv6pxgpFH|SfcyF%{&tJb~0PsjOdhfC!@$iw0~I13L|AKk2N#IJ!C-vht6fi>XV!TqUZrv*mUT%LAI7nCUA79EA#Md;;kKqNuh<r*50LWTI^t$QgeQ3`9K{iuBNh`Ef2*lI<T8jAAW)m(HsfPQ>^g*1?!<FH2+V$Xe~06<Nvg`h9(5d8DOZ<T>5Ou3}1p3wx%lhqxPz1Vu$fPRNjN?lozGGYNezVQN+eIQ|o7jFhxu6r$>&nO)pbKK+DB~eQHtd{bQv`QK#CRbcbSb_Twy`xy4B)XF&O&Lj{jR3`db*mfaCwxE9V%c^hwwNz6;vStK82_9Mx5a?dWh%)4x}DnI<Z)X;BD8@edmig=2_8flHq+ZY|GSF*8%m)kSEyS?J3Kr;+s_9xi<#Wb?LlBv^V7hK%_t*H8RmcK?_<yxcrk=Oo~@U@l-mMAb>a=$bD&bLqYRnIY{|=f^U0r9rLN-GZGS<T6Psd6Bs1a!EGjV(d*q}C%yR0HdkkVd$yrE%J5ah75SIfaPN5NRk0wL)ntwq-D7JhcLdx(arKVaLcZ}Q7?)kmXc`gviF(vC=6@j4Dozg_!shX<oy9<&8fixim_-3zdhN}wZbRqhY5yM0U&!Jron1Z(Q?3y}{WHMM?0#dW1kkeXWaOj_)B-P7|p%<Sl3Od9oGniCK<<^tA$>D;ezJ_t;ll_<-E%x}Qky8N^N<f`k6~7XP5NPlu{HQ9?Zq<a{!Vik;ernukQ%i4v0}<SD{`>6Tx$^hRD?1HohC6CJMzGuWOHX7%w*!yqVR&bA_JT>D>&jtBel4uG9{F_~4L-oZT&0fEi^wp<S3|P>0&csrW>|5lgApZLD}{9@HN5qM1FF5&Eh;chdM=$J)rjr|BJ*{5u1(sVo!}y3QacNd9*nI0VWP4%+~a5OqT_ky3x3?_TSeoDmT6O=9F%X^65%oq`JOJmf)dVv`tV7p5|WNNk?=Z*x+B}}mHFd~&=G|EVxes&7bR2QIy@oNB$rd9f_H9uv2f-Ug8o5j>*v>rMV$kp+Lb<9R+p}aBCApTJ_~l%kg6h^28<Giaz%R#@ze>nh2Q&^^08&IQWPkDJ@UqqFXvd=VF*Fak-6}EeeO?$D;$B3v`!^MyiG9<2OQPzX9Ff|A9Dx&=e;T=HUON$gi`OF1VQet;jX`b8V|rdQ%b>%@mo^N^WP!q+wQc!H>USmV74V$EuCJ0MLu(~pgVx4Am^c(=+4x_p8zAm+g5DHX}?C9a0-hutJD+BDyK80M-a(PvSYSf`VML?qb^`qY`)6FK+%t}?~KEiMVheis4x3OWyH8`xY~Poo&ss5EiU*8f^MdRnEofiwhq=+_Y!QAF34;~k=W=zKk@HRqu|e}OVU$fumbqIhB8kZZLE)&(JXJkTd<OF;^ac10SN=syfo@uAWo&0{WUaf&-VZP6~G?l%r}lYk)f~He(JYS*m&TS{tFK%Xr`tn<?p^2g%C&c@b0J}VV2h-GSfOqX>Je7DP9z;xirJi277VV%F5pXM29#T(wyTDkHVaXdzm7FW(gs!66O!}-(_UnLB?K52V(JdX#aORPCFtufY;@4#n38#9Q*3GQ+Z{K+`!*x5Wyqm`Bg*M=$jc&(@9Wc;I>PSr+M7VrIj$2x4^hi${**Xw@gwqEI4XNePv2{H7V9MtdBiK4NBTce1Qxh)Wf!;6F|55yIOv|JQR2*zgSORWr(5Q8(yOyVk2$&L<#k>R!m_pT{N7*gkyT-tm30Pf7$A4UWT@bdL0$Sr)A9>2C)pGVXr0!hHYm(mfq-QlW9E}_LXB}7?|*`fUss1uRp*N#WP%t7hx1`R1MAbZBl3;FT!g=v$23zH$Ajf1l~6?QT%I2+2jn8bi1u0dDLrO%!5zP>5PCU=*2Ho<3DWVWVZYTcAK5jI=i%rS;uXM{%Eg6?4l%gERYeox))w&8*3bYAyu@l@sh2PNk8BOl25q8Gd=5J2t{U~4hY>nLiIMzV!1HABf>(%%iKXNYDH=`UXuQUxWPkiK2D?pQa55m1`A=itZPh{P-KBYKsQ`XEroT~^_E&VNu3j&d<#^%!SM|#TZYruOmu%l9ymNiw=S~{@_0b&LNa%=R0ABtOkx;?_e8VM^RI7ylip#PQ!eY*eC!dRj0=aLSP6ZBOL9NMo7&1m3T@LgL1%V0L2@6di|8%=hZc4hMf~K2x+Q}k<|Nq?{b&IuZtL{5p$rrE`sYe!%M*^ne<I`V=_H@ws8=^2GM88!2*{X^>_0#GtKnO)qscB+#=gY4_@~V+2ml96bx97oX=cdGR5mz+4z`BF;;CHwQM!Is*bfDO!c~ZYg*1Eds=Njs(#7Uj<+}{B23~sm{;m~FJ5QxlT7rBj#X+%*T>jCnFPu`pQ2+`26;y!vpW$5UGQCoL)AQ!xw6uNJOL>*?*4C94o5Vm`$9{#f5nBywS=i*_p?6$ry^7W{?W?phz#2l-S4|S^u!bwvs#YX~sDh$(S{C@Tp~KPyU|=sRF7#R(+9Sl{s`**M4vru(akURUPJPf;*SQGTI)$lVW48QJx^iFV+xdWu{Gd^xggSk-B3ycl3@{btbOd+>K|L-d>N&XlU$&MT)oQ}F!s9luiY&2U6~vOV;}t6hAGAfz9&YdEx((n#NcOuey_v$qy0e1TrKoJJ0R3uZ*3Cl!YyzNKh@9W~;;)W`P;OUPS*s8N=*E3Gff3~(QBL|+a^1w*AKX0IsWf7JdyuLj?Q&tP!$@rA=mASzMdkz0ZG7-u0dz^Ys9r^B>e+|Ss*T_m5Rlfy)<ol~DZC^{Lf(}EB3JwBR;F#XOtzx#sM>$44p|xU6DPeOLAT8YE{XgmZu7zr2OuX`m0P^%@T+GtEBPXlc!Bs2(OJ)xS3p89IsgN$BXd%uQvsDOLO3h2{Ss7}=1R*zdy)zPyx?cjJD`M9)jVh!@~;jo1Ay*=(q!=%7dG~2Z9J*>(mo0Tr%x-~f2U}!ZvPi6!h7|r51r_##53BtozT;XaoF{l|2rEaG%9K<w-dTWLpLh$n0b!6IW+$))6ZKy07_mlksh?E+{vFKO{oH5FHN*iWKmrpK>IR}qRsVmhjUGaQE&q)RxR*AUh#M=Vh-XL#Jwx&g$HYl<`N`tyvAl<#{^wk(6Y4>9;B{`t|$hXx*aSuTFIhacuc_QI$U-lWcj=lfGyq>4g$lWcObWJ7C7zttCo%(;suteQyZqhSEqvGDEG7ol!`#)KXcljD0QtvG#az5n*Jg-OD2)X$#<J~sYPG>h^eaReZx1dWw)}=O|%v6-2VQREFLw>whx_zM<*bxNh0OkqH3G3TZ7xrXB3sXVgu^LZ}|8ABKb!{M|!UdvqRfswzam5&mk6?FMgOBLcOF&#h(7Er`@RPa6svdClPxhx3%*r^6{`J3Szjk?spf)!G80Nx}Re2pm@x(3c5+qpq0aG(jKEwBKqqarj@`Re~vC560UL+x6VT|r@l_4NTEB$2~iJrEV~-2Ij#oc<4`1P_bD>S2?%1lAKUSDp{O0t){1E{g{(emQ@NZf_ePsAGD=A$iCy@DN*3_MHR&)Oq7X1`P|;i1-JY|kAVEsNhD_5{ab#z>0bHyw0H&N*Bv4rgXk-#m2~1&yk|YM`Nq`_&UK}B%lrp7MgnX>mc2vok8c6_C09F9-B{TiF@TsqC%Dex}lTwG29YzUg=1JLOdwbBGy<5&np+_l~A>{6k93lMH?o+S6YR3&+E<qRa1Ot~V_2E(l&a2gcB9KOdQ?pgszfy6lPQ~qR8R;0UabY;tE!w1#nA;}P(6o#<V7pkf{)@r^i3+WvU@&WzFCsy-Yu?h?xh|CgbtM8-_}fVc*|UMo%Dax&mdW3zgv|k7OZ9Ma!zr*+8bW~%O7GOtI}PA^cj7``7dmy@td0jV*evE7pOek8ciZO6C_YIAF#?HZ&yBTSz6oUUzEwU9WdU)(kHc6z5|Xb~QE@abb8{#@NDN#4LmEG_FYO7N?u@>3#{bBYy?MszlX+Ku^EXFG=m|Sg@7^h&o9^5hcR#Loj1RvhZJzy8E`>kg!jA?Ck^_P_?BXy4gJKv3Ij9&@M-Q0>tpl{{W}tB`sUvNnZu2F%f|KP7Pjur71Rqk05p~N2FDHnWn?Wg+$n)$kNFZ`kgL^!8QhJ4%b8UM_ftIv;8WI4yh0utB!wJ`Ep(wp(jXj03<QEx+AN(%_`ZsUv%{nC5_cFa&O+h@tBI_0vrY;ml-xo07ryI_3X~XqBb_wWdrB9p<6*ktTeSHv-OO>9UFCRa##bK-Fkh0_9jHfzDWiy+02$&X?wCP?mjhNrg=UTOW2WZ~{#Mv!lShrYaP?vqvF2$aKo^IQd=X!8@oV;)|gW6ye=>zgkZqnqkRC~7_Z+DkQBt<H1jxz@tu%qMx`cMk0stby|6b|oPdb1fmP*{m4!K6Nv%Dc5~)RRCE4O?o3JqWz(tlW)jl&ggniS-D68`zO@&AX$)>PuK*4Cpv~^}2Ib372%Aml77kqF)?A0TPYhhLX{uazN3igiN2fk2F9{F;)ILrNu9sbmdRjn=U(06H|(U+_|o<Th})W-o2abIDU-%JwMgi+6E~wjRsy!Hvu8hv=%*(4UNru=F_JQIz%H1Sr+SQB)^aqJC^V;(L&WSOb}=3oTyAJUd4*fJzQk6_*4@9CovWqZt2C9kis$_zd=Kf?Sdh~+e*7h>QV$4SE}$GxHl%M(`hNdx7vC~irK4=|Av<1qcsgkg|aR_s6$-Vhj+SrQunHX=Iw$Kw^xGv<;30gUODMRNdkGc_kpD1|Eyk}T@3NJLslQiW4K4G*QC*IHc7SI@41f96M!jl1`pP`Qq*OCI)rPHipWEoA;?Kj9$&k(;!NFt3u=whMQLZ6WslWbG7vLDVKzte)BO!IT4W0|nI6ZQ1mA7$N$zw9c6)>Np7n;}=PK0ggf&>S0l+FE<W&~^)IqtM>(VA6t+gOUM8>_SfNodPAp2W@998)XO4npX9>QG!jd6;R2Vw_mh*ONX_<MhQU<k4<7*_ZFKKm`ICAnWL;EaRUsQZcz-9~7uyKMo<+MDI|-0CQq3{+sy)5Fp8J;YgYA{0*t*0f2Ua>6jy27|CccfA!+MQ=uy{&HNB0id;T%^QL&N%L0~pf7qN7c48AJb;&5B%Qk8^}zU1jj9UXJL?29Zw>9HcluD4zOg2ZX|W2U2H11xKwC`5IRxL4eAgztP~-LlWW$x1xK-*3N}S4w0KGZFpj>R&`u@J)Isgf+i1`B&=n=CEs^A3`pNBW3kxg{HdMCFXBVd&7cDGT|$g~ii81kk{WOI+759%d&<HQi&mYI28k+J5oqtrk_oV}$&0hP7T=yt4mm(5NFA_3KC#9UUN2hy?QM4>8(Q^+V|6cSxF5x7&l+V&tX(vxC5!YpkNK=2x<{^K@5i3317As7ND%wJN2Pbm!(Mt3lBpVDTn3+a!k9Xc7o>8`<ISD_{zlELg-@j<xWaS{BHF{n1c*3!wUqTbRms;HSImby2FVF~vP-VLSXFPGzeiW87+Oc_?gJ7KJEYU-`SnPsRCagBIPo*|VEZcM4Hlpga+b|jt9FHRIMMD>H~0`Pa|K%=S$F5%(sJV6vA0A|r43$PV-p=D&7%}Lw|9snHx9RQZQmW6dA<#jK4IkXX;y)RTS6{s|rp2jKY5dLohfng?X$=lL4&go-fPA)9BhqO|(?efjtXPjz0@uRQ09P*?px)9{WHMjOz=`o~fo+V?gD5DC&_%q_ReGEN8cbqV*Vf5Ybgj@@Yx(rX=@PuD3HWr<NIH<Cnj~mi30t8W_DWtSC9fJ5k1y!n&8xH6&fj#n5UfsxIQ3-aISU$)DHDO6J?eq@XA@2GbP+MxRax3TlrdtUzq`f%XoJc1^ZZ)_zI*#d*@yr!xFLOONIiNH*2A=AsvTfRC$j!#|v5hn+SdAJC6ZO$}H-h;0#9$e*>Z(Y7g_=oeoc)P0nnX-$nPG6elZ_J!GBNX=z_10UpS?sWi$G0GiU+XX;{vo<;RiZAY{uKZ+$16!gK#+2%zi!YDxB&nlHlPS&;VLCB$HQs(^E}V*9tU6hX7K+e`@yj*y38fSO6-#krnfF-1j(L>7c<=4jP2ZL}mshY%Bb^B_2HU#9q4P##Fw%^at9i8t*xia<LT5QJY%%V0Sb0;9QQ!TB}i2@Hpl}{?11vo%uUBKzDdqEgbUARJ~Y9m})#5MK~V(#mo{yR&gie^=Y-|(K;k-alfmO>4~q#VPx3cb&h~^J7#QBXt|#bfyzXb<z+_D``^j?27~ajiV*e;njJ(SEw-E+;Z8QJuDE;z>AgoHf+odXJ{!eS@+z7?`&=xNvVo3E`)btv<_RC)D>|LnuuMd-&o!7oV6cJv0YcU64J}TmcXxS9NTI83Dt1dogZ4UG-TF#%42OVQ3IQL1sTc~|YHCNxMM+P3F3EEKbT<tLv`~5nN6_duEKps6@Y=tcBHTj|FDt=M@1arPUCx}+0W4G^3{}<Tu0YNr0$LDnxqY_yO`IF|Z%Vlmw=m<4w1BaMq+^AO0<narPTy$l@TqQKo!$oai(&0l!#2<OFV^A~KLiL%V?esM%-k71{i4@#$YNW)%A<Ov!(W>PTJ~nlmax}*lL2932IV@mtT7vbOtQ~LYrT!Xw;B~^*8Pj0;ejP2R-mcMG#7Z5vw^4ptCkR5oOSGtR>f;L{7E60@)=-YX_3w+<WJGGnpKC(mN@z<^7TH_RhWf9-TO1zqG4FBpRFD>4cyJ38(je~Rwi`dnDz76t$UMJt3a2cpr2j_%FvcwPG#!`<1G<7P|dlycH1=5M4-H{HEeKzFh|hDJlJ~Q3(ip&i3bNs=Cu$)>S}b-9+wR)+=LGZD?JBbZpjEPaK~nXGJ#b0(Oc%;@i@-!bXWRDju^^A4x=&C2G6GmwinwG2o0E24qI$kv<OK_pIC&)c|!u^?+fhMCq3&_-v;U-2(+jy*q1vNP{@G&UNbL18=JxO(T7K?u6Z}85Jp-Bf09AKv14>FnvL1&`@ZF7f(AX}B@{{-X|Mv00rHf7nh2cjq_6=zMF8gDItsA01K~<~nND(CHvl&PH2^!qaDJhDjagyjLrB5e3_t5lT?~tOlr&}b8#p}0`4vufjzeCE5N}f3Eu!rq>ZOfYS@{N<b@f!?Nh$5iM$`6K(9D<u#a2TmbG^&Go#C`OG1FHddD-_<!fnEkD51|k#t#MqTA)JugvW!Zn~O%I+}q^dIm>p;E|C_0beLPq!V9mcNh9-f%~q(J@22M&+giD0SC(QqVP|PqwYiEm5qs2pJyQftnU^Gj3!24enw<#ET_anNf-jLXgoIc&fikxoXT!57SRBItw(g^k>G9uj%iX3Lgm9?C8+Jak!U$lPeK1hNL<?6sgWy71C>f4OLyCxqNCrt-45Q8j%?|8ZeFZ7VBP_(FkPs-gz+vmXw?rz4I?W!0H%i01I#fLX3%$QH0E@&`)Q@a*_T;bf5N*%T{;14ie6pYq;0f&{AUW+1WXO~Ti=FpSy_GF_cp(Q&3!;>pke&&{^9hhh$)TF^j&8Y{-N@~g%G((W$Uhuf4NeJX>Ah(N!n>Wz(18`8J%;V7EfQj%RX^+ls&p8!TQ^K{jTJ$%d*KSXi99%jUN~<CgS~*jpQ6t5<tZab;g<l?-#2&>OHe4HeJc^$Sw_S-Eszee!nbP|**^u5|K!&Gb05P0utWa;2w-yp^`q{t$ek~UXB4bT5ytZ$Jbr+&OOlTSKYu!M6puhR5l_C)OTZoUykkQzCW~H`mKCjxbEc~3xdj7Z9ci(;^_w^W{3as=_l-L;eIxcN--J`h4x%%1{BG|!sKbRfXdMf)!9XlxX-ZX=nfu?A^_H^r{sVD6K!N>w8!lJIxi1dcJ^+4epJHm^Wb;!GrCo#t8W9Q`eio%Pn`eZ#KBO9N{sg+7YS;&B{Q*yFi$HSLxjmt*0r%Dg<dVRYZ!?({x~0{DuBo6cP5lDQ)<VtM;v;3dF!h!`E*+Df>R1rRQqFb3FNW%*ZQW*hlqUWA*(;fU-AaTpT|^ea=F2@K>9Cg#@_IcPammxyv}Xpty|XA?0hD>`p`|lp$M9ZIv=9kQ4db4$^3!=<J?nqPf^OX~s*=AhZvm1i)-Wo3g@n_^Ml3o~xAopaVHOV8kIG(RVV6t7xn(bAw*!8(LgUcEcG@3Kxzo=)bAWFDSe!5}b`;a|EWra0VZc6GCvzZJ-)p4sf{deMKA&eM|KhZ=#H<2pQ-LkSYH`Wek<hvzl%v;dyB)6UurQR!MG-hraYB*Y3!aP?%76ribfZB8`#+_Db#Kfnr{XbVcX6I{34rmvNEYG9Mp_pL|CmE?1^FeV80D~ugpS)RvEmQpGB2@*HRZQHVUYPq(g_fH2fs#T&S8_ucSqXUikrb5z_H2}@I_@hBS9?aUrqB<(ESh)>V8gx%?p^yhpS*siQzV3*~^EJPhZ?sGvy#egPKF@9O+`o4D7Zf$*^_AmI~!K6wW95GYl^qla%#>-FNFD?KdSpDq|Mqw=j{>F`1nA;iXv66(;*m%))O*>S5Ma(JK{X;*#7sNA$H?)SN<=EanZ$?RV9f6_W{YX0p{m);dHKrXhB=wi6@?Bt7H=gnYO3kSaUa{Hm&5j#p78D1Fw@o0fog9SHwT;J>$S3N>gI<$4A%xC9Y>2M;>LkB^#>9BSWQl5~eal5=!ZnRlGytKcet@#!&w7mrR)rF14>SkfAQDbyH6XP&Xxs^olKJH;vBx5uyl`F^Kq57BV7-~KRi`&Gf$Dwkkm3pntXP`g!F_)@BS=4fCCxe78%-Le^w9*gIbR*0u>h$DygZ>+n*?D-xfB?Fq&=fIw<HGG7UKC+u2G6R*!*XmK)BfF4wuraEP(3;0HGLpUUT~al*O{gUxqlEE<AM5+W60+#a{RY%38gOk0e;A)1QPAO1x+jx@qJ09qT9nafUy*`m^>P^E3j~_ky0zWziV({1;wG^>4KbT}<>UBUjYqZ~hGM^We%lHNzK!gax(n3i`>deS)IW(A>lJi^6{j9=>M`0XJRt8pp|Es6+~m|(Z?`(;xlFzwZ(rN1v8PAm6aX{s&InZ+7OUiq<zkgbD9;74)-8DjLhr2*J(Z%4ALohrubfNFd(B>y)%rMJ5O3X=Iok`$4G0aQn@R5opL($cf!;E9vH!l@v6}5GHD1myby&+)mQ(mQVbEa{#;Qx5>YhPAsdGr&MFM>=IRsj`Qy1(kY^9r#C#IidgDB_X-0L7``nHv|tY+z-rp<0Su!L<MESLUGe2q^_ccnPQqW!RJ*L1m6<14i!ErM40U%fym_cedazGs=|S@$$(z*9Tnh<2{XGiUz`g)AxaR`uo9A${Oi4{F;AM24HCYY0l;B&8>MS=Pgky<Up?IHKts;8s2XyJV*X?NcyV$DCp>RrA~vm;r2i<u37`|2Zcm#LaspO?8+>{9bKxYLPTsaC%n}=Nd#4-PifrPI}jPzm&?`X$K~H;rRk*t<NxITy$=7)%~W+P{RJ`&GA+S!1QTo=$T=4+fx#cwQs=?&s6VE3y`z%3#?Dh7^*RkkQjZEAFECr1cuj}#t=t8uDTOytgL^b44Bpxd-cpmpQ9NX4vjeUD)*)Hb1aOAcaVhi*MJ0rqhMR_^hn|MD+nnqq@h6WI=OTKw$dF3c+<kqz53$|^Uq5J8mbAFtk{$8qY&P-EXnmTaFC|gt;@u$Hq_0KiIvB7P3!wP^B=`G;g11wEs8Q5D#GU{9xZF`U+f}kh;r%QIc90yA1XD+C=!pUTK<*znx#%{Bs{i`nLs-p(T0n@jnXAda@;Ic<M&DhSjSn7zPPjB6jjRPrt}T-+=XlEurKQf>G{YkTMB<+n)Bux^CY23HP{#dFY`ehI^NpSASSvFE}~rcxA+xcuNuyf0eqDJ`f<<<44|bQBw=J5wF3a>1k3=)0LK7y)F$6WHmTkup_PgteHlqTa>sreUgia=dLU_pBFZ59G8NKGo1qJsh<l9$qD@AEGLkSfVx~zvRZ7x^kHz!*Gg)d30k%VE6w0K^h4O<$BASt3gcRBcItY+pC`pHypz<5!Riq#_lFck>Ej%IitbLrudLs)tM&i%%#=!ANA9id4zv~+vqljuOisk00=m-jZsuFJhfzqfcOll%iQfY#a0$>w@W`1x(u~ya9iejOoj=ySX8>YH(0?EVv@E3U`h5GdDfKo}64L6}O6FNzGJS;yoTPO0`gjKzw2&+_{MP9<16XfG=Tpu$fLxLts%7{|cGo3jP@^%>8C!4$ENC-OlLP4sR=|uk6<{%7943&_3yd2po8dl@O2q)%eQ>|KgbwYAbnP#&U{OjjvmBi%0F`GPMavL)PJc4Mrp?h2#qf<m9V++?X?KO_90P{485(&@bf~Tg6Lz2e+XRo6IOp$r5e>~4;Q?XwrGim2MYeL~>biUI(p`&24W)Md+EY&Qh;Xk)iGWKwlZ)PDZO-l&Xi%v3=sq=8D5i!a<Z%7#}cL@=ykS3=|XijxW9)2aEj*6)Cm~uWWaYbBESbJ;48_yVq)a{jrcmj6I_J8$!K?fzLDjGLChkbD-$|u)Q4P|$bMug^<meeB)R_jGYqwN1QjOg2x6eV{?$RuZU1(`t@mtFz|I~R*MtHy+;93hQGGR54ZJ5HBP!()+@o-{-abKIzQ6Nlk;Xj4#OvX|;dUWd_6N}E}N$mxha<Y+2K#f&Ati6JJpNd-j1cNQNKs&!mU*nXy>-Ae?~%ql5J8m~@bRB1!L0`Hqp)lkNV(8^+tJE>q<a-_OHC2J(dpmS1^YlbDim^z^sUG9ibx=ob4DPlPm9oJjVSJCCM`;2cgC{guT9lCUg<J$l?v;t@W;uS{Y;ury?ZawKzYM4y1UPyY+vWHgSB3`^^5iDzZ+Ke(CujTi{nMsi`;5`UDOTw(P*JBifNH4CN%IXqkW=ksed;yN*<XK#4{&N|jxkgI#$o%1VLcj`Whm)w|$3ye!bAk{IDhrCGGuo<`ode?#1CziKsbEY=<D85r$*>t9f1~fv3+#tJtYMRp#AwR!udH5>2!iHI`)N`r!2~o!f^)Cl&BOme7%((%+iTxpa;}r%meDKLZ?ni{9rkY9Y@oN;C0q_%Ghh?MZ{&!G%73CS%B-U@^&(BDJc=z4V(<Z2-*!oJ#52ZYwcqq#iC@H!+D<-r)5=LSzpLmH+f*!OycFhP5`OW-D^{C)3-lnsUn(mSSemK<2Vp8*E-JoDUi8uCO2FQM?z8IJ6mHnX0?X^xkzs@SVOE|b8)X`DEbO5W0S|cAzYdI(T<A?IT}86diN5Q{^N&CqTHv1rj!4xz&Ln=`8Gr;W5yr3gf5_HU?iil?`DrvqLlq?RLjU-<3DvxU8jzE%cRj;N>AM&S+*EGDTP3#U3>N}bBG_h$`yg@1<pM>o3lKcE`vcQJs#AOPixiuJFtmoQ(i}06F*jy0-#JuQt7SyFH_0@8|G>WBHsoWyt)(X-Xc9=y=el|)UEd#~A=}~}nvOjb(8@rjBmzA$9e4MM1+_&$%vJ>@J+;@%VmRY_$o%7gW{>-gY7^Wrsug>2Xl{6#L$h{o%IjpxvwVp&P#=#U<>Etnqme-)36l1)h>5wpn+UY?0((myf-wnrb36`P><3uC0#Klptz*?6<x&?G3AIcqWgQ2l-BXU~s#vii8twWN|8;}N0$iL$qFlF9KMVfZYIV@eksO4eY1fBBoX&*cTpw@n+L`jq#lNf59L;f-{hotc*~$Rw`datj)&tRC>jgJB(A25q1>SRL{Tmnw|BGIaS>;IN?nZNK^Uw-&zKar2y<I~zqhdK>gkKey(0Kb0g(}NebwiS%`IbABX(|ngMZlQaA;H+kN0Ky<%_7Q=x@It9%C07Vt#Nv^6+9UF%DaRVMoJSqATjdb7gnU2Nu|Q3U)KsO2FTZBeWt}mE@O|eZ6xvDd0G$RNt{-{4<eV1PlvlL5CIc!JWS&eNDBli&cO_=ybxHgYpJ^>7M=_gu6-Yxi}gmibTxs4+HCy>zckGAg_QHDhXryl3NVt+CX($g!1g9sjLmulte^h?ohY=uEDfH0IZ6hu9oigC87nrT%}0bbrgK+KYz9p^PpZn9Ni_~5&1Wf*5I8|n47M7BJqiZN<)^T13pJ92;1hT_AZdMbwuT(6fVD=5eXyJoQ~TwOUjWSrg445H*5(86ToL7baV`%e^b@g=#`6nOm}E5~UPA9u-_gEtk={RZXg@%)2MS*tS7@qz`A^|FDe#O)GpMUin=jtKT}emLk_cASV}Vus%_vAGS-o3IBS)b$HTk^F*-dscglwDJx*yVT8`8H*%>VSkMPGk=6kF7vY!yY*R{h*5))3l?-n&Gs>EY3PU8kpZ1ZF+wI$f4-To+3e`lthkCeav#hvw3Pny3@5vD=aRltcN-s+;>(5SkZ-0uq7#l!4bLi)R&NG6OAHU`7DWgM5}k3t()6Qx$QjTCj%;)8Ikn9z4snav=o*d!9{;IG45iVwo*_aCOzx%v5c=9X&Mz1!V9WGv7|c@<pAMt1S4SxEZFB`W^|!6e}W=hUv_kadGem8K3L;d6HoMjpZTHrT}Xj%1xq-L%MkH2y+?z5JnpEd&PgiRsLMx)MSd2N8p+(?rAEY-hpTp_kChT+v5gUd-a)X@JcG{f}9OLSWU9B-(8+<&$Vv<&RPY>Iay1=mttMc?OZQ1p29{JF+xZy{bm#P*!{JY;2&wOlGC>J*7bETcH^hcozf=)I(-LBUP%o7+42yx%;P9MkA~k1Ro?Ix#?{2&<i-`Lrm3H~z2dB;03pIpZ>`qzHj0FNO@j`2OKDaj=SOcFIrU2=G?ZRvu)<<j83vPwj@aq`h?e|!GE#@h(bd+@86{ez_g)-H5h(MXVH&M+v+(1}X67YdNHUsg!v3nCLTBQ71nh}|%?*ATU3lJx>Q{92`V)HG&huXtIrQImm`98Kk8u-D%hN4G9s}aH@DDtHv$#mbu)rcJPe9L^qpZXCLTR}`KJB=fk<Q)3wDSJdV-3;LEfi}~O3Ae>eN%DC28av(z5mTyjTgUc`yLMah)C%Ogvq$cri(-f^Q0RC-^7h1V4^XlOH%tyVPu1fz{zj)tHvX@l~_oBS+md?Sa^@5Y<>R?>EVthD8VZXP?5CXeeBq($ver1V^NVAE`-hJw=M|8-|L$VZa2nI!_pm<m=Lqftqms@`$T2Xl7CdDA%<^W$IEP<LBHW#LMt)gSD6p!JCh|i9cr)Jz2gST0B13td3j7S|INl4D%x;3ko{)U358;{YrviZ`4)6+2+kf{9KVfrH>yd^!bPQXl>s-qZCy=o|JxZMp%zhJ2YAsr=p6a+VZsL(E>8R%IVC=WgqluBxvCz+eW?1U08L*kb7?qw{XCLkSQst00q`2b{MQWk2LdhHtG`vy0hl0>c@aQ+l92Tma~RjE95&!~^V8FK!3(zsk5_Xh|Ff?+b9^c&7xklF&@jbon&wxEVcT}vmW?J=(-rtn3Ya&@3=d0k!gFV<E4bqET;R$CkZ_Pj6be~9c`;4Z3$d(I&LKxq8;7bnAmXxOjqEizVWuGs*n3MN0kPjE%~vuZ-#Htu6$JKWJvu=YEb~PzjC0T(MbYiFzO2(~S?V$>{+`;wzzlcSXeJ2DOy$;90${}mg~7vpUWKM0tK>$EBu8>K2iR2vG3B6cKvoQ?#O>Ts*ioucs7NgvdNtgX7yTPo0_ylALj-x@iBT2MLslT%tARTrcq4iEm$EIe=1??BNTUabER8Lr=hF|uFPdjk8m6oQNfhk4lgkXm(s1231%5x#rGmNM=J%_`5XnH<<sgSzyNMf798^O&7_SnY17L#=5BYnK>ML`0Y?RM~R`OR({g|J<oeeQlbs!=|P+_Ep$W9H2R||pa?@tZn-pYp|X676B20aR{{RH+b!H$o)knVoKTi=AO#5Z33NvgN5l=M3A<O1p^Ff!d_gu#8mvvXD!`VhP;l&+CoFXiZZqf~BR`#@%=$VaIT=r;je;voA~!LYWlV7}?N3wZJ`CWgYj8{=Z!+Xw(*qsJC$C_1jo865Va+#8CA6eYyW)2yH|7Jbl&qed`rJm3)LP~s}XZk?TIn@wsNDVUW=gXr*HPq9Ex9{_xS0c(+mhYeIj#JhgCQAHK-=vi)BtRjr!1TE_p7HxX7VYn@)0Ri0N{U5Hz3HFFv{`Q^<3aNT~-TxR+(gOI}HaZ+H(#9N6_#-^)@el7iQEVQUfUB?+faZ8*B9v;H`~s(9JdgmJNvOa3LyL83e&JUfJE;!@JY+y^C2+enTpH3}aQ4fMeFpqPTcz?=ETX(^d{6vO`^;;gH!oYjgLRQ|Lp;_)i>+VUqn(u>f(~CEMRr_G+XPsG4I3mMy1!dEMGziG9}tcMgX2wG)<k3}e#9!kDQ=$PA^bvMaHyVKI{Cf_(@1*ti;fT2zaFJ}36&YShL%jOcSQ^^G|<(v7yp3Ze8c6;=H)9Jea3QF995TbBFVrVD|={>;yG0)v(!;y%I;K_WR;2`?>I|{WV}ZCa<@@FmP+7Qf}ioSN~HTFitk6BPQTWSq+L^=5LaZtvKyIdIriQCB}G>l#JAl(SuKPpQWIfq(1<eVg1TgBZhgUxRWs%%QD%F-D)MRebB!a~lX7rEu*pO*SWx~B{wp69HRY1W$<TpUpgGz$?^hjH_$G~-ynaI#Y|lC~jKP`^SS}I<SxUxQ-|)*y?~F##{`&r?3TSb;`$E~4IBj$DFlN=yV9Rzk@(ja4PpU}#9T7ww;1qDQP=I$Le06Jl1i%|V1(UMSQ~D#`rb0-KGw82-0*OU-f*gKQoDoSx?dCe7E-x_ilMRmPHjb4Mho8$Mx$CA@NwbewTlXvU20?$;f^m~1jUp7;))U%S+FYR({>_zrf5B`3^=|<p@zH5wAsKZF%ZU7d%vr9nF!`VW>-C#U>dVa5c;trT=7Xts@U>?(*zio@f0MQ4O+Yl=^=^@%@P2j~AH|U6JvhTCr5@gxZa-A5!~_fP_2*aglNYAoXW-Y46bg|!v5)dveiZwWMV`3jc?bo*{?`4uc;t(!HD0oj=`;ZM`l5~`8AR7J1W8FHO$K%F*2F|s?4P~$X=hNS*x*1E7IjJt>g<ovD1mU^UUC&M`Ue3!K3%~U@+iH&Pr_l2bzhiA(A?(l&I*6UCoWeN=y1xn_-+)>%^E(cI|b^4e7Lye!EsH0Ad4S0c8rZ?d=y+{>1vrO7Ece&!MX^)@nz<ThwR+EgjQov=ZKO7!N>AiRLkH+x0mk+8GulMeZSFJ7%r{ZCA9|Wn^{>bbHPD1yk+j9xN!P1C!Y9=lG#6OAUX|O*997|D|02_obp~Ts|TLWYyBrSHduiSHY2ndwf8z3q{wsdWx!NG&4UANT!)%V0o1OBw2C;C`F2F2D~bo?ciQ|ty37}mJgB*4L2QuJk}g&7?b{po_gEoNAmMKc608TE(i^)uo_Y1}2FzgtGuMN+p*TnsAvZj1Xe6iX$yJ7ksf}lH77%|pmnZ*9pa#V|cmZf6WH;8u9||2IL-(NvK#e2|w5b>qA}A`l7@Zxlz}jG)D2GGlRd4HdISN}!dJO0ByUbR*xv{rsd^;+l)Tp8yp<mroP)dOPhKa$~@!=G&-BMZ$QBP2(y9vMdeR;~nfL#<Q#T(RcyQ@x<<oU!8f>JFs_;9%nCVwJAe}WtfBZGq2J5h}$pV+c@s(i(F2{O0`Isq_i<PT~dfP>un&k#LX0wrYzV&;B3OqEkZDJgrI#gVE5KK2<mq*hQn%KuBe4EUJu{3%fe)gTAX9V1KgzznbLs^z*pHwP3k!$Cs(OO&EZ2Ze$A|NbVlGW?M%*5s>Nw?Y7C^p>d8L@{^gSbIRedmBqn{PxI|@i4eS%Cb@eE~aFASA9P%geL1mKbQT2S2fQ1^pFK7mrIbw_$FN$<1DF;{S6mOb@<G_%?dnzvt7wb&|H-=`!&1S<NB7Ky5j)m;dh;J9FW2?UI^SUr>BJ#5=Z`&7a=w#PZPbK4ALH)%y`@k`SszU+?lY3Cy9>GF6$P0YI3q=%Cb%ygoLZV8op>?c=ODJHRj-S6&?X}8v<(dTrEK0j>c_t;Ze*G7nue*fC9YUTcregqJcoPKn+AZ@WsK1*vJ*q54r)I3Y`XEk2I0U?(X)MT>0919K#p`VT2d=0<r?60`s|y$ltgB_=Q_5u?RPLMfevVDBkpwad3){osnuuj_Wv+<6JxvfN)<Mv99dmOX+-VX{~C7=cALU*oq8jAC@hMwcw?1{eymjkQc69C?1}pC=Z*+Vv$suLIsIRA|X)$Kr6nhou8ExxTh=u0mVdxNwO(mu(yVg3R_ncH7iU=B&^pFTmS_Y_&|b5#<%0n>P9|oEVaErK{5gD15foc$7G>QQptJcE~YCha$6}ulA}~+Xo4n3@yeAz*hNP#7b~@vGgH_nN^{-TT4jn>+ACf61ce3S$<|$6J<)qJ1;qsln_8PIzBmx;>f&1St`7<c4i_*Ld@sJYYP(_DRlOD!G+@XSNXK-&LNp8@!NEcvj}U*c7`c1s|Np=44GM8Q<RHvnC_++oML`S6W5QwpiVq+%XrMr{rKW6Ui1*6}fs6-osRsyjVy#oS5m=%trb<s_3Yx;T7(ilzg2Ke)l1Y*!6&)lL5(`z<nyQ!}KoapNpl0e?3R9X20fc0OZ(Y5@t+E6G6eJcDw$>wdHBI(`50VN?;az!kB{Gh{Fu|e11BBa4RlYZsE$)DVgJfRExaz8MKm)a>O5sV$7lOfqh77)M<|q0}5Fi+j|9>kdM9+I*2t|nZo)^y@UrnA+C!$^tDC`ImOgt`78^XXQxnwHrn>Bb$Ox2whM9{HtZv&Q!hlR}~Tqqne!ovd#DjppOnUl^Sxp4h|hf@rDATmUmfvJ@evIEUW&HHYBCmBXI9}vBrd=9y2NbiiTy&baW3WS7$suo}E*JjXQVX+730P(C|o$I7GASorHi;ixO50vwfgl|w&w_;DVz>ICB_th0&y(z!2Vy{FPGf-DosvN}A**pL5tWIyiJGnXIE1r3(aln{_5k#Os0tznZV4~t-kwHTN80x*(gAy{>-~tT=JU&cpkX-A5JZP-|JOr44g9{?yAbC)qt5VnANn4DsuIkMdZz|tQ)x2}AaHaINdz$hMaDwsLj5^ckb+Zr%oa)qjT9+xa%X+EQyUI)9i7}O_cQo-%AEziYo%<cl&AH}KhUH=CNV(cd5L@dKT^>_T1X5E^A*v<=sva#w$Hr6f`rg?rmOe*@aU!pt;b0N8R9cFoXA9%TRjpLoiQ-CM+Lut{7`-?I%oN@>0PV_PUY%y1@>C)ex{=IrHAm#8Xh>7;b<bYViIzF)h*Kougd>QNVD=;%r8OV1@+6J);>S*ng!V;AF$+qX_aC1bt@r~IWo9Le<AoFce^MuQK-YyjtS)_!ikHY$nnvKIQdY8&<>DMA{)1xAQprv<R!?Tpt+Zc^A3A)rBM|0ny{mJjJ7M0K8{cSH3AL5+itDuL#d<r;IwC74{AN=)JG9lM_eE`KSjsEyJd?M?b>361*M=&1|AuS)g3UM4a7xkej7D=xhmRNtArcfGK4S|nj``U+$rDU*eWza>r_MOS_v8a&xaq5&??f|2XO3Xvhpx483t`jJIp2~|=+00Akv8+cRzsLKJ^n{1ZECw3{m;z@Lfm1@n99AWjgi8Y%DjPsap;yWeY&b>L^|~86O(cK+z56())WVt9Y~{m2a=Hk$&a7}C#kb;C604=v#k7X=g3^DXD2mEq&TFiwf)d`!43rKxD6R0+-!V1l#e~{EFa-4v$Hs-Ij#}?HmQauq^RK8OpV8psZ?9-wo$ri7`JR1PRCi@7P~FN5EjBDw=`2zOH;ux40E4;$<Lb}jk3{Rlp4KrMP&%<K+b_2Y81z4pRB?I%&tx3+W0p}GE`6x7}jYjC57pH5PtzLe%ve*ImW_lxDnxuFzijrk*@AZE(1Oci$JO^c5?IMTPHuXqnyb(=YjYznOqEw^Ej9VayZ`M6Ani7l#fP6b`|L%F1ifQJ^_2bpM1Kfo6llp9?xpc(gtQja!YsKkTG%<h^>v&1Z&ABk33EoU&MR_6Q!;CW^8em6Q(g@TFJ>uxG}8Lwemq*y*Ry`->U9YJQX$VM~kgk)u~M{TMbWkMyzG!o@8KX+Js2P&nU_}W*FX0-;-JcCt5A^>6~R+jWaJ7Oq5Sj(r<KKY3;>WEwr@{vz@5F7$fLAlF`=q;dqF*V=3X2^!@!i-hc9)PF*}vQ`WDp?4;?78KkcCWM#9=#t7m{BeARegf~LpQ^aWhfSzp!vBUS7fSo4*tOvaM6SY=`4-A^35fBJd%Y%PY)XF}SSLmIl&c%yKGp5$I^SOqE$S@P?31_yJloNUfi4OsRnBvKSwzW7Do&41;+4r7{OJ{^24v4xbyH9|Fa03K3A?!K{A?Dl0gE)`;0(*a-(L5-6GcZVL?y&NFE%hBSe<5bRN82`;5Sxt)?78nakG^7%gE^er)<v8xTI8kI<K1&x$D39};^)(xqO>B*cwjf9%VS+Ly>v!EFENp#)lZ1oG;dsgb^L|}x^R3vx7xOfhNCgr3Izi*F%t8zEMIK1TgyGmcue^>Jo5CGsuM!$#8#^Ip+9R%Nvp$Eo_`@xITR-OIh)DlrZ9Z72$3zWECdj@_Eyw01*zacr$aRMdhgYA@KV*r(4`(%kvVD#=W{oPx=2|#Uj-{o<)!F{V2t}xi7Bb0r?b|hg}8{RtI0H-o9bSiU`=ILR7YJS9Vl}ej7m&)%X{ra?~GGK(H!NCFyoi&%~D@$arKt2^z=`0ij|?>)V_a6-D}^H7Sk6cb(xpSQi})8Urm4VBt}KTtH!m65HRwKU;ba)ODk<9)!I@`!D_;^%GBz>RgKf77$`Z>n6Xc`o;a{$LMg-of>E&=esD4_QG_c+(ab+%0)|IddSU6VRH%?~@vBmy%t^TrI&?16vCyOV7uPpZ9|dBYr~Kx#{bo@xNP*b(Ajc?9!QA5%c(afFYhoDZ$RbE}=$3MP_8jnCqR6wKfbq|vfI-XDveMGmq69J=@hFNQ7XCLJO2=JlGkX^o*=v6C*k@QY!6sl}|Im=TsySx<Av*|ERko1`h{%Pc7BW$!fmQt3W#ql(w$hJSuv%(WH}Wcy^sZ$)Qh7Y>KLK2MI06+0Y+Ra_VG9xFX*%A5gxlJ2n+*%m{RZNjBO*wxgqix@Y_cw!V!jfLH$rGB`Z9{O*-)k?L5;FKhQTLUKBD6#(etnIGY$fIM=#fPT~KFC<0arl4vu$a9E*?<5fKsOE}-r*xyyX_?jkjyYeX$#nl?Y5&qwp?^Vp|@c_QYKnadL|PlRM82bD<nMJVli4eWaCUg=V~KeCbBW^$bDx=SLl2-;}GcM+3HW`s)~=AH}pKncSIX(Lr@+qUR-nY^5o93=uNQ<ITS=XSH>+=U~M$q$df#{FS^<l`PYW35;<+RCgI3D(Mt&sL_beEq!Lwr$(C%V7uQwkpxZ{4g)qT~WIz8^;#4+xg|(uWQ@fFW>yFN(FWr$!Q{pVHif4n&y&FyJGi|lq+%(bV*#rD^gdPSjI5rnyy{#`j2y;ie`4NyXG}H47)JbFsEFuSuo6UNz3J+k1)%Hy$<IRDYEkmoPVLX_PADp7%trC;lg`=3Bab7m**3$Tou16^E>YPNxw41kKuxQxPYm~-ysr_pRW6WqBbFySyGopq%J}`vqMQy{NknUYet~?@ec@exwhct@f%+NP-2Xcm;A`yOwIQfweeOo!oA<EvXt-AS}RPg#Ma(QpGzsLjdM>CI#o@bO1_Pgq9U9y>zDti^fZh`vnGH7(?9?yA`?zUBB4A^lQ5GX<f97}$`J*m&@@Ryk{M+f7yu9u00BTi0022&6hdl>Sca!R-A#h>uT)`vw6f8mGF6IrfP5T2i|(9>U4gz%k64RJV`1QRK9Xu2nZ5SwjKQkQSWBRLJU*b`<}KtS2u%~-#u{npI7ZDWAEcV3DFEzj?t7;zN4YM6CHaxao@s+Uu6%p_BsChxlR0|Ik1*=I`D7liLWH&sS*VtWq1z}qn}vJpjJC;iz2YXLP47UEv5Orj5--@d&qM_5{HXPi>plIb(!FR!e@CLSUGpd;yo&=A%)=}u;tUyU^*-!5$b^wfMrX00NKJa?RUj{9yk@6_w0~Il&&N|`l}Uj#>X@6MJgs&ixDaa<&uz+nZp@^M=UDTxK;5ja>c@YHGo$y5WC=F5nW_vS_*x1ncNa%zuQ!4@M^!HdPO||Bh28KtwDEr_7S<Spws4-|=?%%2z-Ze+rX|!Ib3+~ousUG*Th!MEYfYjf)<(i)X2J%TV|48nw?YM84#1r95C<$>L-SgsTxj5?w|R7zr-rEEr8zTpwjG*%$Zv#+2H!YQ(Uj);;fzV3v<EmjY-vP2LU=aDlXMvcL};!JC5^&o@Og<PO$dMynw`h!-S{t@@Q(&5p(tQy7QFX!s+<_s<<lZQj<NIV4&8x((jI1Z*%m~dCGxF!V3EvVC|CqeztZ9hC=Ls4vD70JFgg&skg|9}3~X?TX1Wz+B#;#T^ZPNow+1W;EwsA$W;Qqz9)>bb4q8M$<9cDs%6JOHEyMS0WxQTkfwS~n9S}L8#f?y%HmD3adZk_T90j?Kuea@sOR=vmE@5PCeX(#dV!J?TA%Luy4{!D!*a{tK5x$1tWvr}$+5;`S_K)N4))xDTuyF7cTkV3R8Cg@~u4Kc#Z1NTl|4zJ>j~qg#sEOCpht@kLtqxjZe?xYxv8SGUK@Rw^1D*hiu&U9T+@o--QIPNK%>x_typxEb+Fk^YDxkqG7DFH3L=|l%W!R~J)xcNwBUWfLphW3XMUFQNgia!d0!6<jgN{+=7NYz)-FhHb)n5?AEH_VVyDMUG?E}L+!#e|JuZ6V2+>=$u74$iVIdP82o^?<Nl>)a}+L;e&5%leb?Nd~XWEz=Xdv$+LD(JkA)@tAt%vmA2<*PO#F&aW*gkc&)TX4kUi(4aqYH}bR77pu0My8+P*^K`g4YFNh{GhReFnyNr{q$&cfW*65t0S1sp@wk*{t)y-B}pz5-4R<ROH+PT8pG6xj5xRA(tQat>;Msoi*2-%gu&LDOke5BMPu4EX`%5+ChzhHW5mGPk*L+P!PIOg0e(EM`Mxsq#?)n9CJzjb;34%gBI%+|yp>^NTP3AePjnt0LW9Ew2)9NdT&sf!_j&^H<RZo;9JGc6YcFIY)q}YZvSW!&dw19Z@v4~GNb&h*sr&<3Cr&CnL6o}!u|J6Crnz|+6z9ttpmDRK@n4P-sJ@6-j!4Hjo*}7wR;s};*_5B^iQu<}tz}gAN389Pg9Ij5K?SA)4sN-J-WF%dTd1qO5YvRvg9C97!29GndP-{sL{{h`!63gg$u`JiVl=*=9-SUX1e1Iv>Perrl(VHei#q^9coE+JU*6n_$^}pQ2T$!Y!=zgO%U}=C$SGgJ*tX(4RAWn;3QOUHX`7k2D_?hI0hXn|llj)06$krwd<Pzs`)g9quutgi32duc?3^p1>oI@?x`gBKP2Ng*8xe+aZ8rK(%kAhk3XIExk`=oGlJCEAthV@4K<3_-B&s+K13=Wzp4cT2VdA<lCkm(@P<}K&Rrat-eln8v%VP3(>Pe(RH7#`7<ng6t$e-@oKbw5q3~2{za;@u3DA)DrxvY1Om@_P*$c}_H|AY_M_RSKeo6kj~6ES}ztDbp;m{~ead|-M_fTCCzpAcEY2aKP}7Ea4oiASfDCS&n|TFSj|V^v({lX1T{XTAI&V}%AZi%JD2Z0u@!#7xR85ey?TEn*%s+NW&pfG6|WZQAu_(=C*}HFg?aj}MV_p|#9`#8bmgp+*G)7%Eg(6xBh!V%vMjwrP0VCNU{PYM54+DKJT4lNX=Zg8W6)bg;T;m@+z)fFjVBAN1CVzzxjuhDH+`^+ed>5scjSfkH+6e~G#rpt6EZ;|22~hcj1bN0gWc#81DO!s{sQUZb`=U`4#(({~0TH+mex*%}(UX0H;2t(3Ck-RZ6y?dU2^s(h1?Dorp>eyzqb<1=iv7@<05{1aoz;H1V|*epBr^CCz<xW{#TI8YuJi;~6$0v8uo)El@sNIpL2_P$ReWPCV;jN1tr4a*|q{@&`Y=l)h=C^XY`8zG7`DyTR$agqr>SOJ1N8I=-gz+2<Y?VG_qU7OEJ4Z{sBuoPw=$|eI&qW;4bd2V_#-zMP``tC_aNw=y~(EB*>;ObIlnfeU*b6=J7l_7{)x*m$qHHj|RA6(uCDg1LY;g4jYEZyncV#x?x52o0(i(4->;)POmQxrOFBIpNHp1yOFl2r(K>d8J3IU%*1ktscEa?rZpHmGBAPVwEP>s@i$*H3P2C{g#YJHF*p60JTM)axB@2tf7i@tRx#Bkuj0iFP6qw}`$ll~fp$J0tWNz_j6KdPPX8zAnS9B1DEA8xy7#ll2vIEm1X*A$n4s+r9+jhKS90u`tymP}*D2FU~cN@$i*CO_xFrXeaI$+@TtR;jl{p)hSCESEg;BGLf$*{L${vzgOcsjn;?Cf8=h?>(wu5_Lr=_6tV2jWxgWtFoo4?ez$901ZOb|hEQ&ys9w;+sPE?hqS1q>opr_rZ@BYJLno5KS47eNFooWX0GtltdQ(2JUm6+&6cP&Cohkc_Y*&7@K-ZY(?2Q|}T(z-|r#S}>==u1Mv7+_g73tRFCt!Y#qn5$T>QoHgefzKyU5|%WC;i-enG8wzw=L-_<IyBreyF@4jPU>5RS)u>5Eti^KvP@I6M!&q1c`YlwR$QpnF8`NOo=h_`9Sy!zb1SpZrK``_>x+A*amrd|3nLvS|krSCzB)9Nf_tP+Tb$L4Xe0!Dtk)G|7SJaKwR4eouK#6`RS)^sw;(Tt~{gAJ&{g)8pR*4VH<NpKth_RAnOTNr+o9Est#zR1IMi=2$)Y*d3$dH!)0h_1g0?8Y&h(9w6qZ2o8~s=(;s+`D}~VuS_$;FofsqEVP10&S<2^;bp>L|aeX%6sC~6mM6QU+OB}t%7LT1*t}PZ6`g$2?^^zZoryFa7<>@3H=-hzzE+VWiT~>@4CEHHxzL@QX!Rx-=wfKCD=EOxT1rk^3EcqHa%Gz&e42Dw+a_P6RH?e%JPR)iA{cPm}`%EP>206Hq)Zv=%rQzUXsd!NTdH-|uJ*snI+vi7rBv4r6NSRYALuw*Ntxwl&6`CoK_BlQEd`~LU$fX+PjRvYm-SH#LnD$DUIB7OeS@I(Fiae`swKTZ@dGX}{3~eTaM{GpP^on*R1=DSq-Y&{6u@lwWuX17G5|xq~?7Y$W`}q-YcH$?86!Os%(1SZI?RwQpZ?M&V@%RSJ89Gkda2Z=Y2MfaOK4sgwW0J?w58ueKRq=(wVy9*IM<m~0zrI^J+thm9p9ON|&ZL>sg&iDgKKyyu7r{3YfQQmlBjEg2`OEDkaPhCgMfZ&y%<+6xA)C`zPmFo*IaqW~JUJ5<PDvc_2s4AjGB#7iBAS(J-V&_{-#9`*QG$3dZ8T+g`MsM)R2>C~PFj_en$nICo_(WOT2AQ;@?nB;8ndCYYeN?D@RS}ZgxMk}%*TR74<2HCaE=5~$XL!zal50Hvu>gJvk(K`wa8HsEtwvR#YN<+&S^Kt%KR2oY}Sn1BFmrK%08`R10ZHa*q`D8k+4(YPzY+D;ys|N^X04rxySRs3%(#@?<xGZomlrrY07Va4&opz$hDRBmo{|$ptuY{SXfO18q-MNECZV`ZP6hiBK3pwQuNgGVjKgv^~FNR4spp>KnGWdNWtYCL4He_e>Zyr+eL;@i_eli&&cd0f%0)IsoJ9*Di}eMBJilcsEFkbXg^Dyk(u^?Qfiye_?6e+PFZZw)9`gZ{@4>2nWiOoG>Ct=Z7{ZUq*;-}6T_X%zc)D_YJRVcnNJ&7Oy^A9r%*x5KcxEpRVja1$ye20Q_lF@QxwTg#p=5|9`*|jkuz&)(F<q@2@`^$Vwm>n-3tQVPp}1FP@)c-7%u(?Tj{i?s35MaL@X;sPkZWRA=c3qmmq04o-}M}T+k<!f6CZqN*wjqzuwp#toED#8je<cqanCrL*nJcrf-e)`xfGuE`xo%(m|ibsGbDshFrOkg~qltUc4DJRMn}@`#+!e7-7yxc6QEdE_0DeWSc@oEn~bHsBu<A_%vW|Hn6hy!JZ?lb+L2f1SyY6M1hDdq#B4`hsC0kz>>ZjvX%z)CNi)1L0M3*K#&a4%@#Z>Tk-Ba$fH2oe77d&?ykBGCNNK}oC%f}l<%+6chsx+%}r;~RLenEU(V06#d5CUIV`1CU>XpQxNFt{N*f6pf#)-h7FilJ1gy#ep14v^ICD_%k3mM`+b4zGz$9Ye0F_t+F139=>{3us6>{Trj29_C7@RKV7iH2m{`r3t4-O+lO70?k?q1$86wc*fwkjYTnsr;hEx_>3EKQ{5GaU!bGiG4IS%(B}m3?9e_)IuJyU0&#sMQ#(xBVziM;PhL%bG$FyPwh|v$}+tk>Ze+y~xXY6|~J*3<sQ&xdtWxQ6CtbkaS~%COgh-wZON8T!HAYM?pdBa4wsGPK^3nB<v=Aw$nXL@%pX@|4)C_vaZGhx`nxhR%pr4RhO`#n3%+WSJHGLat;0}$Mc^$^$P$~q-m~vA?4jh%1;Z$`~cweNrorKrbtsOESR0z*^2c<tgr*wkpe2s)fn@ksHLDiZE}A0$;xg6h(x~OmKqhkli3<jybF&QsMf>uo;q$W`7UYeAl)IE6FwR?9B9w+3lv}WiSs+0PjuNmSH<8r&FL|S+pU(l+suHj&Lns-d3_R*_f*6!)<RBFOnE>`Y=yB1#vS!;lS3;AlR&*&07&s6=$kyg@z8w}S6kl%sY32BL+YpCeo?V(7f?&O5pD%4`j#!Yb#-Hp6)eSaC~9<dSCr%+1XEQf0f~Co>;=vaDOs!0F6xQ*af~%BsXngBFL_&)%;|B!PL*n`qLs*7RA4Zq5+ey5HE;~thrbqn+NdVf@K}{?SN{24(>@&r9&a#D&&x_g?U^KdlUF9NlH-k7Sf(hgp@f;fRYEg<vGmSu0hh|k3&z2JXxKv<Z|=ESabKDu3yS>?_$=Kf48+8#j)aioh6=|Uvve(R)E*pp>}}Akm(K*wN_f?Nxm#8gQ!fBC=gC64N{|QuH|sQdA!A-IkC2|dW~9?=QD8!BWa<NF2{%13Q*yYA`ec<87-lZoj~0lPdsvO>v2|B!M&2pF?E$?>9Gu+61=gwn(E6Zej@3;^!#GZ~3rhSzj~iBjfu^Ttg=EQCLJJ6XcVj2q_Bo|eAc(c14z4!MU=z;aVWS=b9N%^+jEjT<_#iU^Twke~Xr+fu5Vu1J+1IefBkl>Q@q;?uTdYh_)FzS@9^P`x(M>nR0<$STw0W65d9r$!9!Q(i-nzL>J_NYNok2K`4n#Lu&lY{K;1ec6S^)$6No(<9<l9y{>Vq*RND4q<3*$JPbgKf9pm``!_1#t-Of5dqs01C&0g&dUuMHyp=gU(C04N-`AcX94-VvODX5EBTlAvkHU!rzuY~|Xgmd$=&UKql7W&`eTMhCJIK`;QL%pMEi)j$hWg9<iPj=oLk_yG!uPxD}&HuCBp9C*1PWu%YbYOsXW&k*arlC?ZtmsZceUZEte$N7^T`M70^j*lS0RW75gj`o>x^TB8%<xHtubhSa+4#qA%AyQZlW!sp+uxUUAsdUu8)q7e26@RN31OFi9{eq%#6>Xw?&&=SXM<j!uz#%JNo0_FZu)q>f@OWyA6;d9E>C{*XE_QEqTogTmaXqy>_<-j-jzIFq`wJNn!6~W9hQ!bC2y=m8FfbJ2EqZw4l|nSE9Xl7V@T%&}Hbj-d0}gHht-59|u{f$56tV!cv&S#SK-E6D@bzonW{0|yNNRK;vxu32aj`T(JROeT&cEo~GvKV;W3=M{o;}zQHEI3W(m^`o81YYP!wFW85Lzgj72Swp^FG@R0U(ZfX?;*iyi9Upz!%YHV7x9q1Qv2&7nYnpolb0StKl_fnl(Y_*V9Yp#F+Lf^GuCqVVO#D3>^T03g>)l?z!S)zr}PNHxw2Z+|pVgOt1_+#@wG#!U-M_)2hfGjU&CMRjQCGRp5OeZ|WmKNBrttb)hF{4enM$$9>bYcs(ZXME>q4t3Cic)fDn_EM9HV1;{;x1FC_*{JaEj$XQWqH&rxfyn&tS5?v_1q%7=sJ;bnJ3zQ=wva?ojK31A3gaDfDO2jSVdcmU~xf2&r0_%6@@GGY<2%}RFaIK13vPd>HjfCI(E63#xk`by(;AVAagE}TuDSq}iFsTz}`y;m{aI+j?dkwkrJjuQch;=mhVKBD0GMl{Me7zZKdTA}7D6oTPAYDob-B=xxRnoIFQ9&8E(R4u(TfooLWY)RTSv>jWa{-WXnm6sJ-%NzE&-o18mK5m~dikJL^`Pch_ZTe;L3?4{ft(PVJ{IA7gBEw0Cl%z5>1WkdX)%ynN5U%*Vspv;IrX{HE6@Hx+O;ij%|u~P#cG40p;U*4J}P{eus9ZScJyI)|6EY>u#0DRW(BG<IG_Cl`%{Xymv-_}`ncLiFs^LK?I?KGRGsj0!I-e4eTmGyplZ+0&j1J8z;Lr5HY~EWGA^NkdvI$09#;(B(AbcQY`Z0F>>`eiV|nRaI=6;#jwGr~Px3II1C}4XcPsccCBAy#TBP(DwcKjTiSBj~ybT7ANu`J<8_X`&f+rad#>(e5TwOTv$d9<JV=<B1<3I0tzF0D!DlC~NA*P{>?+Hygj!)C2Rd6XpC|`v+mlm$Db$rnqR9e|MPO7t>O-1mqSzyk!i;59KOkppM6Z<(+i@Pz~%!~6hHTyNQiCwKQgG{LcXrgdZe|6sN$%FW>69|VP#iXgBro?k_+4*V1m#5oJYvCgvDlM;d@EN`gQCd?2dv88t8O%8#<^(H;7Xfy#Lz#ZK{ztE|r87-00*4C|<owwg1gaJxX)jB4!FdCigzUOIk~fUi(tJU&BE7CRTy1c-7<-nvM)XF*f1fJv`Szw6eI~CF1`ccE(r4U}10lZNZP*-^;#0kP%Ma*V5pT(~!0>=!loD-0t#RJzP{%)@P#w_&0xaO>%D+m`>M<MZYGMfnx!rg+7eKA<t7SNoEOF%ZvO1zSAkSro`hsT`N{keXizdKcKr2TqQ|u$DiKoya5)=A#s5SiEY1@MG3&(A_PS*PmF<>zVO+8~lT5{{dQxX<&*Qy%aS(Cnz5B>E;04|M*9iwFv@ax}GrNHOeawC$F@N~=%s!>24#VEr9?t!@NOFma~zFci|H>RE*yO>pXD_34^T$4;PtK9?*{Q)sFin@V0)r~paQf88=maQ+r_htY_DFagbkeh*r7gvPrP}*>N&zE9U(f;W+$CRHA$dSIpc!A*NI3sAk!(`BDHp>5Qj)*H7x4Af7HQLQO6T*CbikdRpd*I<oH<6XHU}YFyDk(_@DD;76cU=W35C~f+bL9-q*hgOX%=#LK3X6lu1>UEKABy2XS8QzNz*j@$dAyZ0w`{M5;^HrI{<!TBVKH7G`i2phC$G5T{a2jfW`q;D%MoSaC4~3+;4wC24E9)Dc{q4KFg-gUcCZ|A>$^i$&6<Q%IGk}nzc|D->KnHEwT&=T-3%dt{2?kPQ|-QcUwVVM9)#6VFvN-h4@kx@flDVGfLdlzg_1GqYD}($8N1#L78rYVr|gNa=b3M~;l43Ul6qB81%md$L1piZ6?s&FY~qHKOwY~6@O6K_cu#7Qqd6^tsgOlD94!b%1z*N1ty3-l?3e1YX*gZ$g0&{aDZLyBz%X@gh{dT_KZ{woTNWY9ih|R(z^$Pg8k3>okcph{Tr9h}^if8)AO^Z&>;ms&b|lROB+T%6cD=<6iN)u}W8)<j$eh<v>k>WH*G~X~AunDt@}%^G+I>dF?wZb-c17)XP9|Q@JwU;gUhLgEDSowlMLq2Mk$?+<Y<8CXZ;*kjdz=Uw9K=lJyJ%?(``<EEZPYO9O}KRVI>TX=hjU#s*#r`mm8y@a9;x`ia+TP!s{cY;9C8i-;|;OuyDSrK$2o4==-JcEFjXoR)A+81ZHB}6Z@-0rl6uVt<_V^K@tNWH#hvjwXme=J)5?LwvYO+;Z*KcC`krXrz_DtNx3p5)3(2>h)bO;ETPOo36E%Q$A})y4u_%s^VtTV!wxq-X98Z3ho227dDu-oIlP)<Os`6~oHNB2&c1)_f_rSWR7Ckp3+_OMhZzEPf5Uhe2nWNtt2#?mk!WrMT))ZFc86CN`lHe@O&ya<EKGHFy7CiaBr>@n-;qV+$qDAf;?G#X1*h1Pfxei2K6JPEB{3i{yjoT{{1TDC4kaTdB3VvQYpKBSzM9||5?hCX*)6Slz>bD+UJAYwb=qXC|Kbcg$Jj&vuRy;dnrs%2G<rqISQBIh<9TXqHnr~}a=Tb7GG_l06-_1QHf|%8Q{2`mY(x?bhi}=YyNPt3whr6Xb&&3C+W?$ezJruPRqA}N44(50VZMl(G%Mkgu5dctMi?(TVlv{2j#T8SK*5mHWG*9plwjM;SeQP5G3n~kKSX_-+XQH7L6Qsj}S~u_|<(~cFdjRn2IY{&?T3@6$>V~o`bCQ-M^eXPVanDtTbSbT2cFry}l99WYvB}9gErKx7dg7kO{vp8YsF7*yvtd5tF1k4Pr?u)nytcdSDfj^wEj6uG$<(AWqrt2%Q1j4`$bDdIEW`zQcudwwD<n#4K>`&;tZcfO1pm(heFJJ;do}R!X%+YU644qov+WKWy@PYcip75zuGznF?r8pZP^?()<|+UwCBr0v`*RAp27{5-1fa%iTVsQ=g{tSLhowY>HJ{+emyMIBVH6zJ7hE6aL}5QHP&6v1RVA|d*`MTe-p<$;Eofn`Xs6Xu0*N?Q+MpU@_l@E_<qW%PT`82BZ%kz!o=hY`@h{;S<@dqQZ|W=ze@QI=<^st`w4t~4>$+6d?Pld9?kWxN@i1acS`t{q>vrU%W{(drjM51F&MpBesd1oRBj6!uk1HXfsZ3`P4PnM%imByi5jDfxx`Q2|SFw#RX9zD%1&&H0sNIOKvjGd?mt4542Kr=>)s$>jvPi?sjUELBarVGJ_yODw0R(whyU1!K-N$IRA3-A`Tttg5)oY?VaTJAS=A&RreD#A&z5OUSj6BA6@^oGB28C6DQ}y}gA^W6$`#o$qB&AyP&x2Y?z{=rzKp{FE%Y%PE1%oMdfDh~TGEu_lU~EdxKCyZa@Icr!w~nnQ{4`rf-ntnt6}c0G&t?4~j~b(z)`^SJ%-;5NN6}&;yxMfE)Zr@QsgH70*)sc+JBs}%q=%D~5Znmm%^tWK?JTlB2ow|wGjH84l{SKY#png?p}nxtLY8Bahe9n;^BsCXV|v!OIQK6!FtJ1C_iYx3VdFxP8W<#8mexdo<k~gB2aI!1G73SAO0iDD68+k&bSkP)S95~>EZKcUaD-lR^CTSBrmF#7>2sZN%aMzy(^Un9#y)c_<mR%PSRxM!GBplHZf0elTAF$bM;E=e8&fpmg^g=}Jw)#;le?EKt|%^_GdFMvh1ZrTh3_*oa|v>7n4X~XX(AuG+t|(l*~FvRu=JgZ7E<FYXQ0s;$H5P@CiM0y3{+GWU^||nNC3XH_bSh07>J|%uZq@4mk`ZxGr#PgiCKO}?!m&A`K7{{<U=X!tV-i(cp`@o1`{s#G8J8cEALW;OD*ow)<(WU(ah4~b`kA8vQqVaE!v_qxG>wJUIaDBF^=XdexNv^dDub7?DX?_Nsvl3N+O?LAKL>RZer`mFq`_!2`^6N7R@EDCcLD~9h;{Ru|C9RzB1yaWO)TSDCoYW?w`f=UAHWB*ApI$v>TyLlR}nVTj<F~7wZEs-+7)tDht<}LjK=n0`%ZTyt+e`v_rp?GdwUt^cvqk-&(+mKtRGOqYy)e${-cRzBQN`GPh15e7hU;rTA;K!oU36NmmT|A%;}U=`}DwLsbfjg9iYU^54PeR(TSY-t_24(N+33+vc%DJalc?xxEYd1cmOP)6g@{jdBw(0-lIdd2Xzccl@MSu-TaHP1cyyUy%V*3Ac2wl9?4UTuyK@fC<lGQ)y<=aUkQZ-P>5f$EAf9uUn?Cc&u;n2c@tSg;GJ68=-WMzovDHyQ&tqC*B;9z64KAr@$YJ7#7(3E(^&Kic^TZ-o&jIbuop=T!eObe)C4`Y|z=YFY!G;_itdwCU#s;KG%IVE6<Rz->zLz+_!)k+<4aa=T|R?31Vtw^ne<^!fF}m_zw;#DK=M?71a%k^8n5}7pwyt4{pI&Lok2jhm9jDET~o+jg!RBP9f`3mJx_57>fweADv(<yu(x>pkp6<|4zY3Gb3?3lV~4)5FI_ZxcpIRN_4jM)7caolF%uEm7asK;DnD8^t&j1#k&u)iALNC^@AnRwS-DR3xE;Pg)JRPUJf2~+za^2CO%6zSpcy{6#p`bjN!QwmpHvd=K;c4ayvgyv_lK<tgHD97Rr>giG*Ckj4*dx;|}PYl?nP{_tnQn+jZ7lrgK3NHWou`=#fKLbaPZmwH-EW-y;69c-pVgeLhZKB0P%O2&U|=AZN+opG0o}){Zxu?){*b{7rQ{dl-}%DQ8p=#BmV4;RPJFoNEU6RYtyY&AR*YOK2i+`Un&qVzBsHAoz(@XjsV+25=}KdN>zsH;fZzfl@plW9~}9o%V15ZSVeZ$nR<y6VfPlGaZ`t5H`Kdi(>;J$OT}P3@UGXJ?1$%>I?YcrHqRMUxNGAW$rqH!5qbL#GC_Mv-8a{g1UXu2BhhK^*K<;=0HSPOyMX9%qs&bNZ#c+$rnCcd!%fpR|y>2Zh;SqVmrIi&`EF;DnH_x9hkh(5JVvhg7tc(1V1j_el`Dz0QmcG@`RV(9zb27F4!snZ*Nk1r1Uhlp6a<4xsP}@%T@^_){bl>+Qs2X!*7LB7*@Y_h%($aiN+|xxpO>9fA+WOfcuzlqVIGW{1525xFKN6G`ED?y5?WQL=QP)r*{N$s@73CG0k_|Me)wU3eR5Q25zjq3}?jmlwgqiHHEL8bV<M4g@~E<lLQ}P5k+;M=CBJn)k4ntlE+I#eX#|{Xxk&1(bmSmPGpQx7w(TA6r#Ph^AM^9S<^{2o=^~?JJ`a;ntog1sD-1zWqkq&X!Fheb&>tuOO|T}6{-(4NV2Agfs{z+iMXlr<H!e<uVE+yc!6Tv#&!T18uV)=W?8@Z12F)R!Dz))S@m*+{q1&>J3XG1K(X6Msq9J9ZMYXqGJyh(Xx)(pp0qU%;=LcslCS)%op!~Mf54uN0`XusfN_{C#y>m>CX2_(5`Yy@91NtF`)C;Y4l_NfSd)&fgx`<Ks6{M*LUI$sH_s7+C|#aM%xXw=6HSiYlHfo-p}k2k+oTOuJ6=O39}4G=bE!G1?~7Wti8->Q`$A1?1W7u0rE<D}>0c0SwXIucE;<o)OlE3|l}rslT79MBlC)_K{sIX(($z;d07HV&<TVEPGp0P=!=JPuxS-#h<0oPg<wm|QG0QVBdzR^-d)W|bnC@vAbht~E0ik9JkoC;C-?yd4;17H0IJhurz>ztG^D?~{c(^}~cpFn}I+_hi0XS7*e{2Borz$4a?3pk1Ppdir;LMn6Rc959-UTJ0I>P98Z&o4bTJ#F+zQ=G9WDl%v?xE`bi~-Tej3l6mSU658Kv0lGr<|pIm0qGmQ_&u0jCw1_P9nxdZfuaQM<Vm##HK~AfE@=VIKA#{d5AJtd%mVj!0k80*hs?l>`-R51;BYi`S@RLLlsbs**nS+A%N7OW7nBL4y0}r(6;iBlm7i^XdBd-gwRjI^q(CkcEy)kC?9Yjo2);)-EF*!Tk_E-iCat+(JTJArb$x`1*@57CintjKfI`YVk#qFI^AHIrAyH6fKGdp5iv#0Xn4tTX?@I6LkT&c%8aXLnA6?o`il_bT)-JNKb9QB`+PN4HV%=Ctw;ZA;wS5s2+%Xzqq#JIMw&sk=%nd(i4);%l*xIYrMNP{YFAQ%wnt-1V1Y+fno%ca9aq@mLKinEZEuOO6t8zZy*>f&zgDLt0KjKVvT#4vN0-YMj#R^V-&jd&K~qEteY?30yt!`Uz=cgq4#f!$nJr45Iu9woX{P$J+TekVBO{Ay4u%|bSXQ(o6BELO4a4)m7L6#gY^@cxSxaZOIl38N<6Zd8K-`IO_X+4L>;pf%3xQRE%`~uZH0_7a3(aLSIj;JT!0%jS@gxfw@F+`>k`k2-eG7_>hrttp!mBb4P$;22rXG(PluXY7Dana>Vw!Q48GrR6`W@s26UT28PlE&q>Dx2$Pvj!KMxEo<`#TmO<oCuu->iRJ$np7+;`7U|qyzuCAf*|>?fD%DO2+zJQ7K1D#mj9lPIj!+-SEI>m^UK$xQr|Wn<YUZ%!GBOiQZ%qXTy+vD2(flgUd>$-!m|mo~|ckr@;Gkzvi3{!@wl@;~D`CpQqMLMF2MtD|;N?sO=3@7_RjVMC@~3CW1*9QFY`o>v*$Ff+3n!Z&QGm^>#%*%6Qh+tX1%DR`Wn*P%bbw_Z0(k%uYb|RNm<uMoVb?DmwOTi5v@#@<62S*y-_Ry3Aw70JB35S2Di{;W%cf0-el+%Bi0!5CBgR0}i3oc9XLPyKD7vd6=A*UE@x?el5`fZnCc$Vp2*7R=bY6R#7xwXHg9Bq0p5u<*#M;_;rjdmyl+z0RaZc$vhJ0373R&)#KmMURm+ZdnlJhFjAbZSGF>OWP%eB0M4J&N`=Xqdr=6zG~)ZoqjQXSjZdL%I)FlirmELx9U12UIYwAqEn>fR*@je9H*R&fgK+2>4VqB;cXAlMa^Hi+<C%vmX-~2t+qe{a@q=LG{&|DPhbJ5kQILxa(jhABM9_tuoj)=AW#WQ(*?gpJ@lUT`=OgkGGv%q=l4+#v5U`cbf6TuoOMYKoY(>D8eu3?FSUj_sTtj!xaA))e1kMmk(5M<Y(D*jGVFC8Gl*l(a3M3=i!ICv(h!V!3Gyr}(M!-jf5I~TXFGs;TLd*eN$RnHdg@Ra?dUjN@kFx1c8KaibzLuj(=paIhK?ubNv<x{_3qI==Q>W%4?3!K}pR<mwmx<@wttmm85aia~)WAx{NKk6mNy4jzV`<G+>p-Z2oo}Y(Ye8B->E(&a55W?+ruO_a*Gw;9Do2E9E55*<a&O=qyM1sG37>z<?6;NeZv|cU{BNKqSnLEN|E9<2x!O2VuJ<uFPA(gg$$kZ{K#l>0{hoZh6H=@O$wp~XFmvU05nv-$R$t^hFK-bk6ff8-ArPAKs#=`iYVY~>(TE$s0*>hf3&%oJmxm;=C8l1J8vk(Tc3;ODwKrpRynD779{BFih_{P{cRI)OR1LT^V}OcDsj5#-($H6eG;uZRZaw7MS3FyRehklS_FOg;7j+SX$8rPIgcI|c6}7rrl$f(e7`P{pcIXpH^H_A3H4G|8__T`bsa=;uew+yL84Ma|NiJ4%p##zy6WV9Fbp?Sm{=X$pp(~uh>`#oq_1VA|9D`q{h2aoHP<6xhNY%q0S-jIzA;<?1QOZlqONl+<OolumUd4$dlC7mC85k&N9^ft!yK4N}yU+C)BLIpU*g#&!9>Dol8ngR5$-rg-T?b2(1gacfGTwL%TvTK}s6+#MHh_abq{0KvsHOUxU^>l=r&}zBdU)K+t;S#?k0!%#yd)EaalV5ya2>Dbk6MEcIZ#ZjeIJsWx@BGrgR*N-?&8y_RmoJq30^m&k3XfE+{K-BgCVjuwl2dEKMzFMeX$)e;7FS@bf8iZrXJN%)on*Y?G6-1h77@^SvfRE<&O`~Gf-1Z%Xf@cV)#kl2EPTj8m!IR6(k6~OvowbAS?-(4mATwBu`j{V}S`d$P-WyXZ7nL;$yu`%8nag2EY<AEybChz6?S*I7XE@xW~D6lcN{V&{7Q=3??ea1Dj7u&)$cN>lO+h!F|~A8gygkW;6hcbi1s@@6Oj8qWMjiqZAgEF$W#@vYhUp1hNMO*|OFT1qb$DDL1y}c8Mf4NvdJ@DL;kP$WQY-#=2Z@ZEXvBaGhpM3aVQ#Gud`(umy}7DNa#)8psS@iA3*MrMrRjL)~j2>p>>?FNS9JdB*JIr#84<6QM$mH>k;OSL4encP*qxSZ}lZ6FCJbcx}GBm&$;_xY|v~Zh2rt9zY6dDdE#c!l^gmviy}7S15OkH^?14^l+)h%RgP<0J;NQ_C6vo;4e)<Qml4(@s~oyO8z>`ne4B%gum=8&WDMu8z;^L_*Fp-rsH#)V5<V9f~BrvO(+_O@_2G~G-#PMq<8GOLDCvprOTcd9W>BS2yTI0@=1*=5#K-6lpDf2Ljxey7+Q%q)O{u_i^zCHvnAsUMXFIaj8>JlxKld53=iPEf(q!TXy6q-bXbb$Ziu~G-hlC4y@3wifOiVG_LGiT>Wx?I@5qN=1P#PVBHE;7^py*l2uP|7PL<)9<pwuHL;)j{=uL=KpaC%-0N*l1py5{}kj=yfWQhV?W~xw1eOz``Sy?N?pYr^U6V>e8(vCkBn8IG#^$~fjN`t_$mUMM{<MRGMU8AY9e3dnrJV`{>)kTx;=w=tRaMV=B$OJ^64v%!&ArSk@EkM_t(zl7I!AHA7WqJ;MNlU(<jV9=FzKXbKB<hxKOc>EQXb|D>3(ahzpKD?DJQ+$;2Eoe67`DQ|nmsvYgrhQXMJlT*2Ru;Ptf}5xc}6|gIN&(`k+D1LU?GPPjSd_A$zgC2v^s$%MM=Lt#{HFYfoFjLckAyle6fB>G`Dga`9L^xlDz&$IDbDEyTbgOa<*nujyGF`pDdPscGrHU=_Vh7w%}gwnVe0YVWEY1xgYGc@FGK>P6f=#4(sD0aLH$~$`D;Jlx>I`W=o7+vuKHARXy>Y6xnvjrW@a(@Mme6>nTh-<3nKrF}92^&B<hW!7g*uAq}c<<Sq>@%Z5iQsB9_x_mLb=)ZFwrC&2cE^3S6Zs!?Qih(zntBSwS}Cdy-CXeBmMcu=JSwD%3eFPF0t(Zf`<Sq=%ZEhXW^t<vMm1z{3iMPsg)1#6jsX(kpe5m#O32hUC*D88SQ6^)8#d16LBd5LaCHj$p9y%@?`s8M@e4TIL)4yJF!fUOV9pdoqF&hU`w>X5gsO)Z0Ibb#hxAMn+1X&alXXo+i79y~zb4g{c=dntp)IcS3^Of8#Ollz!+1^VTO#~yr~K$7SJDNSopz*n1|-usR@wM;INUxF(HNwNiG9iYHK!D0G4mm_dxKx2Li5cJ~Z;D>?s{9F|EeCc9wfE@SpTO{eeU^?zENvwFlpO(bP6Jg(9wMXkQ)k3IYTNtm!8X}HR=>LckU`Z=3nW$5WRcI^?FVjyt38}WCFX|c4^BsF~9c<S0n~5QB24#Ppi```onN}jEUd<!_`W;sJHQpMv8YV9qCJsk{u-rC$FLV152<ck3)L%(psCpxe0+2?&<D}?3nM-69x*&iH<VLxJ$(I@D`&FXqe6yl42I}VYeGQ>xUU(TaL}BNekPE4%<TJkOTn34=vtrFwKMny^kYf#NkwNg?f-(I4zJJ27KcO8UZ|U3-tZnMfAK-Qg|0Wh9a3N|&cIf(j|BvXv-a3)Ds<tmBp?n6XRhe%>(-cxKd6?pvJ*7^h!$ehjWMlQZTiL}Co2nj+)JtSZ?4Q?(G(GKkMu7%sx*E$y3tXvF!9S*9AG_o7WCV19kwy#yw7$bMEYB|430&JCqglxU7x`_nyk>Q4S#k3NtuQO{Pk_Cj^(}A^zq)uwxR#k?N!+Y`s&-vYJ>Z2TF3_|$pnTbOrAIr&S{3F%{iQC~J}CvSa)hK=!IWk;etb1fmMjcmEL;~wD{)m?ye*5)R`Jia^mvFOySp-PR~*Bp_ARMsbgzS+8ra)~{`SVW(2s#Eu!@%s@{I`gtZE_KDvVocG*b;SV>8|Evh<<|YID}}IyM;4z5~+cyEz}U2sCFds<@;(auHHrRStIgFcoN!0mfr6o4~1f_N)8z-k)1+phljy?e;bpPlAYS(;-a^B9>j={P?3#C;iVYaFRt-B(fncqdeWRnY3<=A~<A{g{9l|paSs#3eJspR8f`u@2x0GxK#hT(IL|r|LH|Ud35DMUJOIdX_Kr2*a4~5F)(CzPD6NraD_lfKqSMH`kfjP-_6tNo_r@7EU497NFo`)3`dpRDKwX<rPsd%0UOiEADs57O5m_~nLW4!xjV;s2lMC3Y8${&Y~R``f*WSJ?~03LYGSL#p;|U5pmwT^V=3V!vk({(yii&T%hM&^F17i|#2;~1wx2j?n(kd>$1$#ixWMx_LMro#-`epv0QP?(aBz6&YH5GCC^QW!n%tV<Xtz7q-A2IZ8FUs*XC9m}0)eGQs?^*AV<Z&Mu5_rHSV}TP2o97XFlRDx;-8|=YM0myVs@d9s^7m)bDz5Zip~B2XlzC+1P1*~t1p2eBKBT<rKhQKW|B5oAm*!?l%?&w=AqZCl7TX3!j;uYUWqo!v?%8z*rz3--m2f=fP_Z5jP(!!kdlDY(B@=Lg+6+M6)fy=fmq11ovc$TrY_Zl=H^a3&=M7a(j#$P=^=&4PzD_=odgulHFOo!j}ZUy*e|dzOaI%|gm$I;-vX}GSiMfNb)s_XB`7O2wQIjpykoa(tVLX5y@m|S>_&WNPhvPf2nKZQK0%bM5A#`)XWdM@wm`GMQp(6t%JMATk}!t`U;Iw<xY;vwxWpufCy>;16*~YSvCxOz6HqrrccXwvc^Zrj+sj!|gjsNAsE@%aJ2<cP5AFmtGiBF<7CEG&DT(|OGx##2){HRx=rowDE7!zwIF@I4)MU)`9Pd9*0aC)Sy-(8y)qi-ZW10>`DKb@t?g;w>ttWm7al%d|W#PF)L<GhlHAHE=p89J)$(C7NUkhh_#bBFs-*1YDX<vSn{}9gj%s#4e&?winlj_I+q5-GE8VXO65quo7O?iQ1MpAC$*s5>!id%{*$+`P2!baIxnULRtV~`n&gKL^-b{a9dfCsSs6=tSun@y1hl$sRZ!qg~@;$%C949U5hqOZ@zV|^SlKQE@=m+yakFd@aSll%s$;0gj$sYPk$Q;7@JaYv1C<|IaR#Kw9n(tpVA&QDab@G1V7#e_{@<c=hZM**A1>^*5rWb-S-;O4A#)&+M6)VSXxbdD9K#py3xo@(Nt2{O!oXjdA+oe5gBRe3LFTO&`#RD;efo_tBugJQ`&qxEbJFad1pVH!V*Zw?+15b*~~RXy<ay_3M>#R_?8f*(UE3#u^kVF7db4T=&7^Uu^~3gOHQf4T^rIq;Ph2iOq2?BcaJmMIG81dPieKA@1rzSI$>gn-CJi=>X3Lz)BuCV}IL{gy243oHTjbUzItR5Fb+FWv{jI$P*CtylD-cj{-F#x~C*D?IBr5diyFi%(#oo*0M7n`4}fRz7E3$qlx#t7TtD<svCo-ur(?*GpwMdx@oO$g?GtOm{}|hs!MmtivtBfFr(BU}&@;^(j=TVRnDjkwcknS0E&%T@i7dz^fs{{~3zgwV{_}>Ex>^_frV@to>Xqo^G#r2+wJUQ=^DKZ%T<{m&6B_K)C2w9vPL(UzKGidI^||Irj`uRnn9=bZrt>-Fu9gjeQhn0CMtlgW$8z+BQp@5h%#s4&Ce45zlFHnDa)lh7N&RX)^mhgk}Kd*J(ond-qyZlpP5+gZysIOolkq7{o#5aGpMQBr{yug3lYHdq21xN{Ah+VXTPBZ;%Fh)FRzP%7~+29PXv~hL;j1T0@U&R|7@{{JlPkUQv}t)^l(eVmk2&fS@l42V25U$OjW8_1wLvbT>Y~%Lzx~58A8}D*mOTdBd_e{Lu@v^;e7IetG=WO;q=tbLDx=b~h{o+WP;=i1ZHlnrO=u*7+I1W8!!^6ytgKW2EN>DqgBv>jZwZOt@FH)N(YfpWHt!EyvfX(3|WF;;wV}Ni&AmC~Rmn`9!BDjy^qQ{jj@YYNlAn!*{O8scnkyxA4y-Y*@>o_{h0<7yBZDVd?rtKYLzpW2odSW{7Af{Wi3UA6Lo?ciN&d1dbH;j*5Yia;H3CnSO(q1|u$Nt`)A<ES^&w{=CTf6Y&)o?8qU$rc9jn;NQEHP>q1?OWEEfO^ru=otB9H%1pctR4skNW<%skGtqO^I`~9~?3di|I2&`-#EsLbtFS%dv7p}y_684hS)MPO6j&~8THxW3>#2T?CUq<s=t9y9m5o~%7u4o|pHowM4ohrHz(VuYiMHSk3(AP(^PHYD5If<|O$;wAE%~kc%40Ik%DMsX4nRmA?_y+_8uPz%{E`H13X1s7Kts;Aj?R96oEOg#lzVjn<QM|l?Mx{vz$~c^^M6y*h}pLnJxX<3Dzb8kS_6?~Xm>?KM2UqwI@NrW>naKuiUJUN0=WXt0^J%SbT}Awo6eg%cF*acfWpBsB$^`7<c8Gd(1Cz(X(E~BakL*A1L@)maX@O@pd4}0fcU|Pc>@4oFhq!{z^nqJ2<jxjge_`>B`?#`=}<s)ARb1@lr052R7!v;f=D!_w7AA>+dtj5H+PL75s+`sn7+0?|FYIxV~#yro1JYl_nl7JvDVE}zd3E@p8b(|+mZ1uS9Ptc+~1A+^)*E#D7VGh+}^Uk_4%FZYyQ46vc{OXW8chrSL(JqTg|QZyHnQKuf~h9dt=INdnGf6%d&T~C3B{>rq3ZwcQMp#$`X}%<pv$=UcSNIU(Z&)*Hh895*xGSBZ*Fg#6*N@G6ViGJO<Atb2Ssg8;LY*jlIjJN1~J$s;0S$3UfmZP&Jt0VbU=Pp$y2lrRiL6w>8r;8T}YM+khRQ_(GBZGC=vtP>m>n^cY1uZAK!Id@D~zMn)zn!7jVp-e=y=+*A=*L`b0EAwfih{nlEa+c)<*w)@N+^1e4iZ@<p<zp>UJK_?(68_1Gzws3-GH=*el6bqm{;~eisv>Np#n5jS?8eYnlLe;BAxFs3onLf>6!Y%`el05RdZ(Q-`Gn`M<IMeYOyFb{iBclru75*!Qs95&M$<xT_$VlkOXtW0JW=Ou{wQ6zx-_DG`|3fK|N5<(i%CL+EfB+y5jb=P-Ai<FLcdkLK^K`wixyBkA!dqtnZnp25t7|@UuDiW@xA%3;T65ri&N6rGSv$Bl_I8f>!M)k)0<67bcE`;bhu!xtkdx8nfoSN<P#zr`5fDU4h2ujsO`qw4HTWDV1}iBm4pdS!Ry8jLcN0S30eT2cb;DGnQTQ4Y&#sl)s#1=tsmtRj)-Y@w446C_WkB>Pqv=Uy8iADe=kv+UE^HRF)dMG8GC6HLrqAbdQHnDfi>Q?Alv%)Dn2OJbHTaFPg+)>eg&2joIO*W15dz4lpwce9%ab&4l}U-{qy=}ufus;c^C+-n+w|x2;lLn^B$8Ot$Q!|o`uIrv_;~7pZZ>bgXf)D13LYR&6VO9kiEyx4A1Gbc2o;W|krNB`z}Mseg0ns{>!YQ!qdi4|mWhi323Q`1Lql>*yDBJ<C@vxqPKb0u;<50UkWdOSnNqV`D&fSl8dizPY8+8=F>#S09vuYEB^{iPT80gc1dT7q21-DQ35@kVdQsDeg4PSX8?>TfV6Y6Ot2Tu{2$Uc4kTXATx3-$Rpu+8{cQV$i6W!jw%2qjyJ#T<KPF+LIlUuWY+~>V{89#7%RkeMcgMsl)krSG2*&7-_pO5=!bLdAm6qKLcT)k8EIlO7|*@~vVz2KcXP~&Xvnu4|CG&EDj@yy|Dv-ef~hYfaCw#pa{m`@Ilb-wA%I^o@)eplx>Ru0EEO(JXyIrS{#=;n3T&G`=bx@Jwm_8%HrayT5sfc(R&+Bh3yU|>98JY-@lQ&?P_xtk|FA@}*46^+?8G)SFJXQFfA(d-8`4#uph>nl@L5a*_51OyWl5DhNR7#0`h1>V^Tb@?e_acO@@j>W{pMF9hyiVBJePQ`=-r?a49f<vL;k`fmT4n(k2RPcnv=Wd*IFkK<JaniYH)+mMu50*ek2sjgF1oH|=jO4C&357DANQLq(z<v^#?*aoSun{~C%S-U^V88<7;X)+}M6j@Epojo5__yFmpb^l>193!w1C<reV@Pp;Z^gs$xzMJK?RPWhY=CoNk^ia8^V79u7~S;Tes{(K8MT?7Mp{70lsH&#Q5H~kBVABL(<nXiU8biYlAZ_z#52+@lJqnHfQ&el2fhd5c_kwr6bmIGF@eYhqJ)fWG9>SDNFf}flZs0y1eKcLQ8EHT_Jk0yrJ4upfkgwgE;0;sfrPYGGHU}-)&^!n0m!(7P(XAbI*6g@Kp>_=0l_k@iw=f_WMyOsM1UZ2X;~K`A^1WrMvtLn@>u`b>Db)rwpu=~_DY698LfUR_{*OP%VTZnqBC8p*u0Bz)h);J5c3V$u;1E)gY?jv^Wfkda$j^3;mW%25OU%mvAh=5xIqkAPzrJLz`=v}Fc1pjc}TK4qz;lrlJQ7JuVbWCre*;xBoY#mjM_{YX@NrO!2<^l5MzDdE<8yjz@tMU5I~~v;}LqJ(5{5HA%YNzM4~q$`dBC^Ei5=%_<tYz*@&1Z$=4=1u&u>ioaqOSkG$~n(Wp&{VN;b7Lp~6VjJEXi`Fwt1f1FJW8X3Hwi5WJZ_3_c3Tne<2*;TU1k$?meifXjdHmYTW*jb@WsKTRTW8`^87y}+AqZ4Kd%4FoBFd!$FQA<dOB_y=qL9i};7ll#_ZakI^-K?mjfHnghSXsdp6%|xTSt%AKAKs~4OFT5a-X+y$=hCRo_Bcjl+J@QC6+=w-N-||O%Zq_SO%!m!rFls$8?2Eq50Zm=pUjtt7*Zn^4j>Ve5DY3Vw#kc35g_dicnNT%<<d6mCLMsmU73yg>5X(e6VFiGZ3Cvq;BGyJNqXyz+S;Wq6oHv)6NaboqfkO0O2e*2&#I^0@~dOI%k8*1Z6&JY#6g6j%tm*>$J3Osnx1B)1V>QmgY1|(*2jAbMI$4kM8%{nZb;u0CMC^c3n~kKM4pJqr71^h!=Oh=s=>%3r9lN*qZP~K0pZ0*D8FI5rMr~17b+&pBQw6_lDEZ7Ns>(XQK`<|zB=2?^k(YqJYT;<?X;PD|7C6NPF|+Tv>PhtvRr5By4=~_mZP$EyXpAZ_N&W&cKysPm0g?qt2cG5z0Z2tw)5<Fj<sve>b=?0ozou~b-P=yTh^4@*)y}$-*3L$w7t{YGiR+iWiGd=yGv%zpUKbmTe+2OTi3QV#@ei&zw3}OW8S>i-8xRT?%9~LrS|&dcFzCYn#<<7>DYB^Yn%VhZJFIVGq*p}{cT=;ZqAv%J*WP%{7=Vh<K9`>XD+AeYRkP%wOK#=Z=B2CvVFQ^x}Gc>XR347_^X`>?9}W`NefOWm%A}`$<N(9pPSRM=2q9=`KxZZThn*Xj9uR`fB(jqx%KneyKHao?2I{U?O1g+opa9VH|JPtJO0nc(j{ZPOjVoaI?Z<r8-D(?b<Ny79_QiUaE|5Z_iVV9%z~{h$42Nw-Wg$$-rwBZdDFeQw%U)*{eN3;UhZG_?rqjqWyae5vh%iQ<@N1m|NfTF^4s#dZQ7ETb+hL0ch;DFs%~ee<M3!|+vtF_hBDM5XbHOS0^2oVTr?S-csf!-&eG|pC|NSg`>;6s#@?AQ_SSaSwf4`fvt8@B#ZOgGRolv!D!7?XSJ3V23Myk1uKk%hUCB)u)8}`&{J$+@uFjM~1ZFTo1R0FQv=(NBPvNxj`X#nrnOm$dN7x`zfGDb=L!l6Z!N{l)so6s&kw{Gs#08iDs6=%Oy^II|03ZM(au^^QkcUJ<i8v0UJPkiY;|meU&x5o0Fcisf6v80Q7=wrb1ZIF_G(iFa(tQ3b@G{MtD%!*o{5OV98i%2}A`uLi_QyeA^bm}u-sdTR54TC#eWK{sgarvVxZ<4g2l0nDq7$>O#vS)Z<P-rpHhj|iU5QNPSmwIi%UT?sFf|l?YvvUmAnY)Ji;xcBZdDOr7{z^@(i3IoR>BkcAuYF$Xac@kN54ZC@R*kx%()=HVHju&(Wov0SV8@gJq(}VtbX{d+J|A2%YHI4;tK+&sv%9o0QOuoD^>z04g5hA-uOnhesky!=^1dz^-V-JzL9M9#FFHWeFYq~Is;rfS%MO%n6HJ#4bVtaTgXI9G-mkI_*O5GKn)^5cLmHMSOeznasiT2<fo=__cs6Kt#n`=H{loMiCJ`ivIfXFBH;b4HQ(9*oDUugtgz&~jfH@HPl{3*Zx+FK(}S2JQ1!F2Nvbs=XTIjoJ|=8Y8!dUy5ute)bIFd%gkXW{(o6@i#v^zmU{U7NT_BW7P<3iN2LS2bdN%-o=K4>*RKT`~F2$YaBw*0ze}L&XUdq0~Q7rx6GFoociZ*M3XVks?0N{Y9l#X)1h<bFVox1l+cFVm&i#b6yeUt7?5+|EOxhbZYR($(+B|ERgV*Mm}tpX1)^#5o(QfFa*6R3s65+}KlT1Nnc*p3wYuO2w`8Hw4b2~M=mzpA4DOm1unwu#Mwfs}&&|B?R{`eCrokiWd;VMB4I%*vBFQoxe3I5P&ZSfM2HZ3n*(!=YR%LKee0jt)Ef&z%;3w?vZ>PKBhu>3$@MlGVRT%Yc>BotDp(@9qyfS3{eZ?H%5Bw!&48Qrfvu`9&b!?A1Wf2J*1iw>niks6;Miqc*Em(x$Uy9^EerAJ}V~U(R}FPMQk>F&F4oG)}6#mjXyl*(Q^mIDG^8`jn6_VxGl}Egiy<MjCI%wq_0z(4<%NVE1h;q5A1KT9QS=ex+)KYRe>Y1WiRwI9HYC6~4078;a|t7~t30$%z27`4G*A1?v)Sc=9*cThgKFWc?frjDQeuwWiENGQ>&tFzYl3U}{ki1uVR71*yeb8<u7ZHkD8Tl#xwvu77`4daHo+4G6WF<he%>L=l8RECkqULZkWw{ud_VED-7j{ki8s3L(!T0o=x7u%K3UR>fZgiEI}i!Qr+lotTb&evLuPqplDC(gDBU4i=$OS{?3tINXsN?)_?9h=Xo|vC`aRI`WF|y55W$&|khg@^n~yuK|%!5(`><di^Zbds@R(gP|{2KMQeCMdSw!w$iIo#mP7q(+%+z`~CR<+XeiTu<U?hl{DIyl1G%LL|(k`@bVN%P72oQG)0DR9`Mne2Du3`=wK64?OQUcCc$w*5n$7JA2zQRM|QNz;2_k#T^b0plj{^dl<Ns40LwN>R`d^KRJrTqaD(vhFI!7d=8gpW1>VEwzHun1hzew;z^rU3$E^~TMF#6M6g5h|1?Z`o(P)#GS*X@QX!JhBO-cPa#s8v{IoXNzw#YE|OG_ruwjXv6Wx`<3OYW7xL;Hj^)(Q&s!Cm8I-w38ihPayfpX($VbS2iC;GgU*{LWY<rOz`0*FsWTzt-6Fbmf*l9EE8AO>K$zDQR!j{9RnG(M80-jMGAp?alHFV1{bOdM-F8#9zA<XXcXAMu_{WQ7$DAnAG^twt4ml{^>4@*Z~0~wAD35<VXyY$?fS;4DIBR04_Bq1P)nn4xb>xy@P6$^mq~EQmRr8Lo2+(tt>*{P@>f-kJS9_<3=mw%aGvvkJjro@6AZ7dqc}oRkoMMb%W`*#6i@PPMwM0{21G-kyr|$gvbI9{dgzsWHUQT6MG13#<P6jQ8kz%;4H(2ldvdGDL*I+g1&%P5c*SY)e;0@*Sw4TVwS^%u$5jPvH4f)OJ}7t&&DM){LnK#2O0^ch*wijIn<ML9EgMpNsLKFu<ajcQWzFWHjsD9DZ(;}IoiOEfHF#jV<7{{n3*(j7kSwgOc>&<uJb<**ngBci$WkjXkj^nQSAS_@wYi^W0g_O=95+WHH!jduTDS5!kU7HJ&r4Asi~~$vR6qG0bOq}snSsK<sXQF3o1uZjWofAf-}*|V@G5YLT##sl1Ol^H@0QgRwRTl#q*A?NAsCLln;X4l@ga7kk`XUqJ$-Va}FM>Z_z|gknW=$9irz9hZd2$zAUM>H`LGzP^tLPKeYbW*-+XfF%l`mLUB^CxMx-?$@rG*;=?P=8P`l0FiO;r<J6Zzw8B);$4jn}%5VfTk5QuZI~7q62W%N?BJnJy7=gJWD6ynry4Z0zcsHD~EUC}N__QTGSg-46^3|v%&#-CfuiXw2L%hu2NhUxOSpK9(Oqw`HRz=N8ho2$BceWyt3nVdb8XX*iJ4Uo2=eb4I3~1g4Vv-(Zm3@ICybZf_L7`<;$U<H<yfW!>x<mx<f~>qW`_USx4SFULRW-s`GtR;U&W_~$Fd}5EdQj0}!AFuWaLUAtT|m>}2q~*CW4x6zFAE{?$iEtIU_{8<sh$_v($+T5GK;OrXf)!jh5%7@|KT;2NT78-8nB)^jg$1k(I(1#3wG_40FMg9wMG01kDj1WmTaY#s)e#)q2XA<T=!QY?&t(@LD2ic867aSqL6*o@XtP;oPvJpw7EKI;%k_<SvL(O9P!huZW}4P9NT-@v84bTh}_3T`ZIYQYMZS9C`OuFu5jTOQridx6qe!UqHhxH#a_znK_QuE^m@HEso=};&>>(nRf`e(IoMxB%CZ4Yc<lx#-C)NE56!jwl8I0mYom;Y?f`4n^}By+X`_*Ij$-u|@T-(Ut{>#gaY@>ecah&?gIzNE7-ms7g1J+*f;fWa;zi7!oy^BsR6zq$WhNXIqw<$-`w-GT`B*vd2rNGXH>kX}&-ak1wc)isCog9bv{-5?WK;0}_(qBz-c_}>Jxd5f>}-*?ZEeOwd<(rAQ1@&n^<&QBPZIjRbDVrl8w?*)30A{Sokzk#<D6k=$fLA^wGXh-Fe2m5ImND+aK1xVp{`<-^1g^}h*AsXg)dqK@k5=s|MMR6K~69WBnwkY++F-h3@51q)Lp?M+C`aLhcR=y6}mg6X5KHw=YJGHs6msd+He-gMvxZZ4ljqJX!&aPtJIXF_C8kapA^$SuJ`>@G^HhR+dr*cTO5N}kcD&tW5wOGo%*a3_Kf!Xq4Jg7sefBL%X~Qwi&fGw(rWVF82d88<0><rV};qYf2BmVbR*SyXa<E-#YA6I*ELUPpMix;=83l|K_}jL1|}|_xpk_5?ky1*8hVC=Y$TfUf{J<?)>uK9s{dE_!t#7?f5eEE!R>-oEyFl8K8|ZO_=1Py;~GbiB&W0iW)AezhtW3BUUar)-`7b;N{Yg}-%~G5cKZwNPcdAwmrk_xmpg~QCZmLa9<dhz#u)V@`0T2c;sssKCL&YNzh6T0`ysrYn^bY2yJ;X)7HO)IU{uhJ1#5@8hh+L8-c;yXbIB7#9#gwc<Y9=3)!YG+&i~;tlBxTkxM<^ul)b?dUZpj$@ex*Lh<rCt#+R6?s9>SaNXah?&_0@p-7lQR?@@+yl6tm1qIOt>(eb40g-sFWN;QwZbpBLC4`VKKi>yhBCE+?6!>dWo8Ck3-mT7Y_msg<6Xkw-xSHNS;ur2B#(u=<wdcszw>pn7%7+L_b5En~j+U(~!qx@>_4@#Q_TLui)c?6K{S8$5Y)D>jcsSHg!ZZPq|=F(oQ>0;qH)pp1?ZC(a`$u`L3d;V0~7#Jv-5d0A*MKy|7WGWdD$o*R~XuY?GCm_5`2GXJ|9ElPnt{yn45wN(Djpz|712I}BhI}+cWj*pd2-lvn0p!daAcyLHeNOU%koGe$3WGyM`-`b8F`T=|ooP51I9G+vt<{Zvs8walg3P~k$}{wp4tBvSFR#xow{HXSI&5&}sWPOdsA|84{#JF68OZ^pm{+73S>1f{WnWY*6>e(iN9NZFf~1TJ(fuzzy|k(dJH7_jolFNpoGI;O%ia~9n-Y+jZbyUsXDG#7Qb#-u0U|uxyCG?V4VM0zin_p;k<p$rO!eSVqe8o>0N6x-=7~-vAQ=bH%uF{qA?-3-PXfXVkw2ZXR~;8G<7B0IaQkaX{i428xLZ7=1Th}Ya7(2N|AHFp+Os(jcH=CaG0>4nR55?nKAk>%2QCrpT1#%xPzJm~BQR>C)wS=Lv6j~>q7=a5>_8vJMc5tMe#|zpj_CYJTlngySIGk*wf1ySSwMoC&r5B8V*Nz<<khg9?z;j%$MUS4KXYj#*wCtmx>zoXG#UsQN;fXiE5J{es*P?>L!zQOtL&okM1hvq(FY);6=>p$y6Gg;*<o8_7$eY04G>8v-_<sl7$~t_wfdSLV9->fl&?=6EoE6W*r(2?-t_(ES+YAdrewF`Xqw#1Su3tMPtDjKbeO(tyF6c{$6MwBuP0~CMgw4VJNjsTT<QZbW9v!j)jScORC0l%9P0@exQeN@yX?-K`p%_cg_0_GpAQ-{=QGtbylJS05Rka)=t09AN>)$KTWr$|OV`nCjMp!`BmuFNlu<wx<Vi2P6{NCydxoxM6pR-4Abj83?%N*mUoNW17Hc$CmC84gjZBc1IiLUP`Tcv5UgYlt)eU$H8q2B5#v~yQ6LRo(-XITYi|uhcWWJ5nzc>Xt#Au8_F$o9}Lku?A-mz;_wZzj6k=;Ynn9)}g=|g)$FRIYq9Vqyr&W8A~6O9p9d}3bwKke=m*U1L;tnsgm%KI8-$H<*lj4+LJM_A5IUQ)-p<fp<;G)AD)j=0uV4-AUrLpm@GPSF;{fhU>{6T_#V^t4(AMYzSC;B~~iu|;hw<Rz|$0hpOxl$evM+WgHmc;L|A+SzpYITelw8RW&D<-?g=CyD(0(OpSYawY9c0xd8b4oJ~Q?57dxxD+*yX%|ABpt*|dR-N024nYYhm;^Vm+<R-)22kDmOG^rr%U8Ec@B;W2a}uH3;I!fg=}P&D@hP^!d!TyR=qoCvL@7VAB0}nS3Vz#|d3@AF7~dvXII7hM*u_DB0xT&s8-IOTz7Gy_mGkB_*&cEKgjG{q>@EVHB`WO=lL8k?@N#%re!E!?M%?onMJcQ1clY>;6h30cREB3d+L0<lRQGd|!FBy==^;~Y?g8cG0RFmk?%?=_Bs$POE}pXgoU*E>kSe79AyO$R{Or1HyNYI=58oA`LO|zk5+s6bwU^`>cB8nZ8Op{0eqM02qLp6IVY8y~h=c|kJ}BhmujxUn>s?Mbx}A{!uc0WBkQ?l|15H+(&U>Mg(6P|Qz0LMVfz6L1bzuhkebxvJgi#+*$ugWt5(fL#2#kEk`Azrx!9#P|1tEXD5p{HQ+`5|5tl`WL(3uDjFUq>!vO8dpi^R1pTHLa18iJ)&x=l~Fz5)^JGhFVTSsJi7lE0Gd9a1AL?U(a8_=ziwUu=M)_qoZ>svQVG0XiW!SblHVV#MYM!vIHDa>3as(wQ{<s~w8@WJr6O>fUfMJYsP;<U66otmggJ{SDMU+wuJjdLn$rIaa^T=Q^Mvo6NQmeZMn-FyE_xl(2m>4&zs3@TR6H1*qs=i<*i9;DA*6njBLVS0PIb-?Mh+`0Ik?wV9H#m)IQM>qpzCY`iH7<V~VWfln2&t|(tg7C=&9ARrI_B2TGuFiI51LI}O%k<A3kTuj8Z`F^P$^ONMo2jSDZBhPRW@4Orna&oQX&J~jf6QA~_6w;eVf}#bWsB01JQ5(HZDa0<OsJ8&N(}}<qAlMXqy_|YUTj`F&C7{8VVk}UsxW51Wpg5z(vFW~t&>T^w2W;@1Ro-R7SZKhG7($HL*?KPlA!nJ$(26^mr(j50MyPqdKe$$(8B}<IaGP77&h5C$FwmbPdN;ROK39<N7^qHGJfuSBd4QAh%U)c&VP0+cok%g?Ir)#8uphsE(jZ<Gy%RjB#xy3bV6FIk$~T$YBN>%G*u|6Lgn0~#sQ9W|nvt-zo@!c-@Mopk;6de*F@g|g;a14xW%^Z=BZsHcF{^s|^SRAPtt<C|S(yqS3={}vAyMxj^dTBeOzkt?XFK$$Wy>-S%3vm?5<bGEFf0rOyYz(p>s?M*U1jj_`MVsmrJ`FUraXdef^;IQ{C4;V8FSb?JRfk}N&-qOol%;-I@g;m4g5VFItE;EhM}q(+gB_WjRwYNfqK60YV@B7<VnJ%p})L;*T<q{lL=%nkN!Yq2hNg4ul&Hcp9SRR+WV=1>!$*1H|qZ*0FWM-c&b~J@pxDtaw;at?o@NpZ2P#aFjDMEqRfbM9T~Y+1sM)G7H`PP+gH0pSh9QzO!JgMvM%Z@ME>s59~L#I#O~a#3fJ<9iaLbc(E;~CiGwS&76sOH#F+Gm7JK9wX_?+ZB?CU*3xQajDNVQpVFUR;C5lSRbWBgm2?+7fz$M=Nge+a=LCcWP<AsLB57(9LqAV_s2L5G*YEE?%r4cgrOBx6gbG{p#GSbHZSHqemQ~thVuVYP>jD8Kq;QbMd7Av-gAvL;_3H^8)toKxM4CDvu^3#5?ou8H2yh|(4nG=>BYMBx*NMI2qdN!uHgvtilW&s$CGrLcRhNhoA)_9(J2DA}9<xtA293aiXqHeP?4r(_{Nn)4a9lofifXm<RkVG{)(t!S($iG4fd~D({ilYczd4@iCgo_o3QQ+F009?d1Z2$1uNFMcMOC&eolI>)3^hf()QF^;Ys)X5uwvsZ3Y#}Wy>1Ot{vS$S-nd}_!l~Vvd>B(8}Hi-q18MpkwiUqSAxaXD%7=8f_0D$~Y^+S*LqYSJ>SN=cP#m$_sH2}e>2K(qlV4gEPLhJpt;(=yNPq&E&6&JX(R;MH=R9Qm}vTB&2#HgqbAboM=Mj)0LNSfS=OE>zm;Cb&U*5R&3^Z+#e!%D&d$*q&N+%7eMzu49S3Rlzf=UJ@%rOOk`gqr`AhBaC0`Z`iE6n~h#RSExP{lTixN`H4kJ<uBwK(3<zD7yZ&MwsxM18QFJp;4!wx1H2fChB|?Kp!(vZ-qU*&K9uhvl&|z!fuS521)qvCqjJvhGLw^5jy1PLPWd(5S5o=^%kJVCo7=@U4d|29#{Zs&lzzgmHDm!l*vabVRa;X*FrsJdpH2^9K*HMzv!ohEAloc=weeCFnF^FDntHS)e+Lc&9@l?3r0?=MJOUoWa0d8&4UhWNoqc_LtDjYbReb`e`zCN%{=NBm;L{2bgiDJcib_}e`PY%o?7w~9%rB?40r?8uqDj6kcJ1VKm@8>sm61XH;*yU!U3Vb<i;UMfIIN>(zc+rsDn+sPjS#Y?&BzjKS~HzHSWz}a-?KFHAf3gz2)m%+<Hu!0+|UpdBjnT*Ac^WR5LwA-}5s4Wk|0E=p|<`0zwkA+ZVqUZ<1*curn@Q5Y~0<&yLwq8J&8Tz-Vtl%}?<fqCx2DFHXW}qB>(4nrM0~gyMD5;cg8%X=S<$Cy&Fq3JLWmZyG<wY1ba>M<QOYf(z%P&_#~&%oe)BGYyQbPB;q2#g`Y#V5{H#0y_dpTQv^Y+#SLmJLObGMOTsH8oK&jm*s$N;JwNyw{SPnBt*|$$a<3Q*P%`jlOm2I5E&7tBVi!n#B}@@zm-LTet!yut!hF~7*8SuOULM_f+$K0`M8jsZICzvCqk1fzL`Z~Z!)_O881h9;$%Wiy#bo>FLDuTjNbxKDMxG3FWc;+m;GnePu2kTWdwlGaF_ZyfW3h*&+pFI?1LUqUQ4xokZT$=>L+X4;LFyKNk5e(d2llH&rdamoh??I8*_9=a8S>_48G6$sdsojo-lKMb?$l)xF<-u4m&BZrmnl0uJ_Wq&L9Z`BNqj2Uv%rT(V1JpTCd9WXY(YTR<yp-=8ij_9d`-9h;@1e8`~x(dWFc1F3z}Y>8PqQlN#~(F;&j+>x)f#GX{^}OF2=P1^6zJ8q4Hl1B%V$wm|yo{diMMmIx4Mtk<hX9}o(EQ+AZ%w27E>C{Jk@K9bq)a)l#156<wV5<}1pw2)rnFYn0yFwo(;7E~{1p=6vGHh!VA+m7=yr?m9J)Y1S@lbERFTq4aId=>t0(P=a1-`|tU%95r1CCL4$NfihV%vsoDh1Z~Ii4P#uU(}dtzQa#C{{)EC>f%^D_w0OH_E)TP-H5ZG+f7E7n_W-GhZrdFJS`1!8iJF(EN-!H2|b@ZzIsy41AcWw20&FW$nuCr8%0qn3%qhLwxJJdjeIzQNyXQJ@XEF46iWPB8zkxAOa9_do94C@G87Qo0`)IxpoFCqJnCy}k)R*mfXBfuiV!*|5iJF%i82R>ZS%}1;AEbqVr4Ar<S^*|#Z|6eQDe`_cT=8!^!TSimFwf2Em@~S3#x^fqbFuTdhECy2e#GYX-D{7{1NOZa(jJsEtm-w$d(lm5n{jHH9vJi?V*Cn#|l)jwiEzEBvXEoT{qyY&Y&iEP!hakM8k$jc|?=QTjf$;m#lTX(DqqIGaBsJJuK)oa`9hZ8z2BmL2ksdD5NNQJLZE;)D^XYoA|lX=MpC(ADTa#%u6X64nJ`f9;==ea!fW;fX3luq1wEVT?z~?-J`I)HjE`L6UCBsxhVM6?UOC^&G>wCfk`(eim?U9{O}J48p%w<@6L6Sm6gWa?Ug}K8vv95--G9UC$&20#*u=L0z5NXMlCLxaYoXpI}T}ZYP*#>e-4Upg1LET`y`o@5T|{HcM(oEr!ycO$T)YjHzNoZh3Aqm<kTW`Px;)i*6nsaf_OsiuC5LYup;!3P?o-V@-03)tKRDLNx7cgTC#)S|AI<))W<a`lu9Lm&NN1$xcI#gjC1H0V$-}p6Lax2(*NZJaO3jhh`cG;_0#2A^#;@2jUIrut(RO&`fH(Mf)vZ)z-!uW%|WCq<$oJDPX4|yY04VMvLgk$d9395kN(7=Q9Dk>fQw@EL3<w}o@C>r8fB00vWUzY9VyOJA%1D3$>OG6zh5>{>wUi3>-Vcy8rl%0hgGqW6%wby*$A~)>@WKO5|?S8rCvXM3#Td*Z%yfqhLDz|(-9Ow_Ow*os=wW6$Eh}Irs__U^r|gJOOvjq@tchG4>a$ZrIz^}+7nh9Z&v2=Ir5M$Z+}%Z0&)$8TuTBq52v>%Hb_i&<!wq+p+B`%Dpeikvak(36Oa-Yc*5l&#wLl@N=ei27<(9h$q-Cq(QFmrz;vYRYR#w+9E0m~L*o_>O%97S9uNR&p2)S>63zI_HnPaw5;?%ydAQmEV(0;=>`b9i&w&KE-G#5fm)u49Ey~1#=>|znCXBVK96I;9E@F!Id*lNB!D=q*Xwdeow@1x}ht=w~+HK+P!BP{I3ra%9w*6xGSQh1@AByT`pL^vaMiY~qZ=lm*kQms(RcbuE>ZK1-nv*o+p{oiD=_(rNHOSh4bs|sc6aZ9$)J8P#{ip;e82-)wghK2`?oUkPRtcm9@<gQ2Hq-a`5IH{i&Bhf+$J6-+1us8h06Bm!f?%FH-54>`6KFsjgc!@qfvYulfB>-Lr8&N*1LFS*#(5H_GmY9RL7!zRI=ToAv@zHQ;^V6WjRMc4_+K+KHz*I_X*<Vc2irq|KElMZQ#x_DEu4S^tqSU^pDfv+U)fvdfZg#QVjaLDftVoBEQ{)kAtG>_=VV<ITUj7fc-RX);PUZ+@r9f>5R83a1qyOZZ8n_LWQ`OW;R6W0e~b^Uy7OkHdOHU93cTbgj1@6y@*!O4thb_WazfSYP(`37E1J9<Uv};6T6CGxi%|<d$5zFdzHwu;N<fGdepJ&}%3YZR^-~m2BR_toUEWFrhvt&_0`c;&Qd0hxDgL|ly$yx`Q`SjW9U$t366p6cB)kSN{fD|^q(5p2+wa)Rk<GG^-Ntj5oZ;zA43S6XJ0RHX!{6H_DJJ>wH9Hl%yjRLi#$FuPzbk|V6Dbc<Oo`%mT;&jAW92B^Xyxz$rj(tPBaOB$k3*n8kE58|!#AQ@#9}vA3ndq$rvY+QZ1*3BwOQmK8BF{p9rhoYwL+6@$5EodihEb2k2n~zF;j68V>TvEh45Qv)en?Aavry_Xd^zXc;E!H>ZMx^+Ynr`a<RE_tNc9LCDSuWq}Ykqf5U+=i1YUyIqd!RrXcWr=%ujnxnCQsx8a!NxXVxu^U?hD@o`t2o}D`xF5*8B_I)FMjVh*devb3B%Mv9DY&+j7e14WutRnAgyV+~509nhS8KUfYowXPpw#C7B5tmb+jcEb|fD%lpe|gcY;i;M!)qs3aJW(v&?e|!dK5xr3hp*cg43>v=XRu~+cEz|Js5X)2)WjmrIKv+6ABV=^8QEy478$@kl1a^m)<m+Ol*GFm2iPkw(Tt8H&*9s(hZbTHcuAXf=}&Zl7bw#!fG+B+o}p`>7E^=87L?pI%^4%uEt)A#EPD^)#m12shmXYzQI$V?U@EUi1r1f$GAeHF5`pGXh|-du+Br~@T_31TQTMaiAW_#dZOJQhGV?`6JsEAcO?pPU_&M3>tc_t;6bl-pt1e2ba=415)m#qZy^kihu;3ycj}#ALM#8Jf=@M@r$=isbX-4w+LVgq^YO*?luZEtJlHvh#!JKY7328gCWSx~__QwQgd+v>AlNDpvCLQ1$TYe5*>-QW&q>~0rQYH{dY$=v1(sKbFDl(l&`4xFv5z3$=hmhv(b7|-5&9KsRcLl|Py%+~d>fu#-;AuTG4{_Cx*sMn<4u|2bBhlty67&I^lR-mcloJ4>O8Tf<&EHRce!gw9`V7&Wo%ecV-f)V35uuD5MNY1g^6f%mT_pfC6rwn?9c=AjCg&0|8{c1zaWjfc#vFr6zD&J>uL9Rz;n4ta^Di2aEXJ2f-5_!A-az%=N&E&%_XulxD+qgL(aaRyKZOv@G><0Kn1u=F1>VMEPEf`hjvZw-$6$H@_8Xop;<&$RFC7T|(W(@%2m`SBtRhVl3MwZU$yAII`DMYOYiWh~U%@<dO;BNZb6?lsp=spOZ%A~#>6$6UDmkpzISL9*ivn}@HX3WuD*=ir_Ae34uGUB&G3RlSjAQ?cJWPES(Uh@ou<igvsF|Uay$sj{6*xb#H5nk4Lms=lLj7)fLAs&*oN2j>%Y&EX|KZuv4Q=pAsw?<?EG|5WJrXpC*@8p*K=0_DB`oaJ`J12Oz4rK+SP$;90ffuwMM3%Xj*xy1`MiYdrAzfoH2Xw(DZkCeAVUpv$7+Foi-dtp)16m-rrHJlkZ2sbkP(*LSZj+Oa1>{{_AhF@0M@i=K~zN0hy}F7wG&G1tgFO@p1am6vA9zu^cPh59H0MhZASd&{7?tgx8T!ejNDbrvG^K$Nh@lq-duqpFLa!U<@X39)m^b=C|8SqZEA2btG}cHPNjC%gxTgyZiz!SVws;bY<8qJzm)9UyrTy!iC(&JGAUnxD*lC#<3DAt*y=OCaW*Xt@QU+cyHeS|=#||fRm{T{PMmHvqsrJBPIdU%!BAlkhUpu1=~SxSWV&h5u>&w?A^Hhs{4K7Y1#&;5a_!I$FrvceIA_2VDM?X0om#{=(94cO?1D!s&vgrHNGLnQ$WA8=56j?KFrkS4MXG`lEI`V-KuAQ_l&5e#e4m_Pj<m9ohhTeU9^wj8F&Yw1=F2~%Cpdsi4klCCZEKPQTvB%dTPjM!C(3QE9rz`u$?$={vCHg4DS#ncYg^z6ZI-E{RKFJ?iZT<9^|r2#Lq4WG^48dVM{OHgmN=suXW1uG_m1Tj9=(}c93b#bSpr5GyG9dtB$F9D4zbAFIHIHumqh;W5+SRim_BkCxj>1N^rmLR8X0=oHQyFHH=gGn9Z-CWwWs}OMoQ#M6xk$z)GLv6T-X8R5ZRTAq#?wD3vvR_R2hyToj?+*Mg|8H_qD0dFYsbgy)kT*f0yZH{U-9X-+qWA|LBeg*A5&-h^}o4jEnt@;M&pTK8Uu~{4Uo;bHYap)1~zADF`tR)F$PQ;8x#MDWh|uKmc~0Ng76appN8b>T^5A4*Nx*Zq*@Mou+SVv;O`S)bL%uV?igIiMV-sJG!puJq#N3xWvzPN}~wz{h&>e@WWFo!%k^Zx=RK%&B36hB?^Vs#t+A8rpqNaYl;@dX(^tF9qNB~)U^Y)NT$=?H5b9SzLkeQTF8Kl-NS@>_$%+gw}!xS(_v!Pd}P!*(Pi2qa}a~_e|!1dbcIR71*x@%?uECk!eL4$A}SV-tVsVwc;{_e!Ci<-!+wqmyfwo^X!Yb0Oy=>=m<6YF`8%T<Y-)it7@YCVjO_K`u>;A6*g3dd;>sGPHKm`>RY{cVXF$Ut1=+VkY+hH{e(}uT{GT09^bk`CN)b&VER-i;8(Brgb$IlSfB|Jf?-B-iyYe;t?~5hvh(^#zgBn5}sms2B<(L!LNQR|?Uk&bHOSM9ket4pTu*sq$AHbkBl#a0LBeb2XoqfR6$8GrC>JDb*Uo0PUaj1Ywv&?-sKpkEcg01QfL~i}@k@1|ne7X?K(J~F0XPm$yS+L>M^sv|@OS>by3q;Cvi6S>o6rB&OtC5*gDU{ZAfmqw!Ji2iC`HCdC;!z^`0#GV~3hvH&Ok{4%n#3_vjpDiIw4)##??5wJ7jauM+%D)n-#C&kwa8=m7nGRSPTpLscH(_FZm~e6{!?g78Je<Yc7|haZ_6cb)AFRqCgt9hbIXMI<=o{Qh)rL0i&b;j(4=2849?||BLO+rs-BLZr`+IdD3>iU8#*r$%HPEs14>b#Z5bx+Q38v5vM(78=H_Ed=uQd;pCz-r1+wN~GAC(@0a3=EqMqYhYGXo`10^^J4Bv|;am{&z83wJy>D8j=8xtue1gty24iRq;Ivg#F_r_bVIKF4FnSC`bpj0yPh_*p(e`oM0iH$tP^tSQ<I&$S9Fm;@eJXAT##Czrq;zTNS@v{5NLRDH_o_=j8MEr5rpkrRy#4)jAJt?zJ5u5?bANjhDk<mbtGC_Hqq6Fp0TZ-C<sndZFLd}Hv_u3|*D42qVXpCO${TJS!6!nfBbp)~cVn(+y^%NQ`W_4_e6z1vE5{<sY$pbRosvUy40Q%@<)**(dCH5KltMKifyTtzk6`(e_z86rK@SN`eWdo`KedyUcZ;;cH@a7$N?01IOv7Gt7zXmp1p0;P@SMP|_GwDaMBV^B=doB{znF}C+;KS&PF|j|hO|Xw`Tf9)Y63$PW$Tc#T9i`wvhZ;gmZtQ|QOxez|V2sopg{D0dEJznnc7^HiHV4*CF#gaKs}j&O8o&a~JS!07N*@+h>G*G8usceHJ|VOHM*Tj(1)F1Q=I8jrVQ$IOOYVy3$}iMPG82=QMlAJ_=g6p9C<aftZ@dYr*MENM`(L_7_{F3!YvAMsjVqg{A1rtJ5r^1p?=LVDOnlYe&K}ndNL^(fjqh-o^G<L9STLK=-{^|StbU6vZc{aTfs`vOl9Tc~tEqC~4_r<&w#UM<c7U(nqGgAuz-)5CAQDB20z9pj3eKRFv1zz0@t^Hst0`03?(d5YL1t@Z&N;YcLW<Cyn8&NyvR=kCK<(dF2y)VZwQk#asgEj-q7jto;F)8UUhb{+7+gK4N;(KyJvu81bJsF73oh}qQgO6tdt<eo^@}awf!q<s9Q-C@kcm$~J~e7T+qr=@TJuJ!SY_d1=q}`}6!x#T+!~=Clf&}qrjNHcQJ8D*V{nO?2rq!Hs3zMKC)wvtc(LLXZ6!{5>BKnMg$1_G%BIurc*-$_rwj#M5bubzR76R+<`HFQBdncl7I%^_<n@hTqx^yR6-f6@0NRtzL*l>qra`Loz8l}ujvYBxPlSFm18K`fd>^kGT`PJ}#8S3jhkn^oF;0Y}O1UqHOFNj#f>U+D{Pcf-2Mil*=V-+aFaE&V$>`W$q8b|0GbzJ-we6p4KO{W&)V<^9IsoBhp@M@CfMLMyg<K-YZcs#}+2wcM{cXY4x*$O%`i@IWsahGVeYXx|oO~#pk~7kW3eobWDd+d0e^4QkF~4B)+dfl?Twy~x0So7fhXH?KsP!VGr!)ySS6x(<f$G#qpDwo`#rN<7MqLq<>wCwS?vY@gQvkTDZ>WwxsQ&^@6a)gGze+I!0xqG73DyQ&M>yW%BD24eU8H?7Am-}#_c%HY4DC<4G<%+q*}T2qx&oMPkUN<-%$CT3(wj~%c<daiB2#`KKQ4eR3M|XVBco!SyB!g@HM%Mf*5y4*oLMrK(v}WPt;MfPk8!Jvk?_{6aXSy%^qv!64f?F5DEfc-(q!Y^O6b;{NU!HjoHZ+hxR>0)TZ@S?nFlSTm^Yr73g9<Sw1a5@w3GsF2Oc<KfHQ!g9?(W0P6pCO;*Ypg`6l5(BBTYXPOg=+Y8WpzQJKz$>({xo6;fX}SkD2lOW+4aZZTc;C3?JB1=d5+X(ZdTkqlb#yibk@4GhWpP})QX{I*$+!*nfFza3|=`<`q{-FcLrc&orB;OP}3s9T=^tb~FL?cLl@bz;YSTXnc4{F>FU{92Rd7*~B7<rAM%c#ks-jXBDIrgqlxh;=O<O%NPbtUlpL8I;_Jx)6zD<u|*hHug#VPsxUf;h`^cLMaw`J=!}dO4GtfRt|HVmnaT--R=FKz@k%QyqPK?Y6;my;=7B$77}Z6@*{Cow+SwwoSXG#0aKsUZ_auL0opp89QFeO??rwZ$vUnQ(MdJQ`$rBM;XYMeU>778mUNHtE*l-;<Dt>HW%E5UoKFtmv9fJOP<bN<*HD&(iI^aYL@DuK!sL&+g#AN0nNb8r5@@mb^m|=#q~M7+=I=5F?BuFUn1~K)_+Y*p;#TDA083X>JTh7}$j(YG?c`}xb{t<cRVw5}2sgVzB0?vK<Xwv+&xL}6M9n-foy0Dq1N?}kk%N|a?7Ou(l^xN%^?d;1VzVQz!!!ct4Ur*~O!E>Kx~w>WMC}!Z5xdw*8rmu8eLmpXI8<zT#-%u_Z>1Q{4VM00`&d3p^nyb^fcZ<1dz!AAJv~63hjuERE>px^RRcRDU}7=}xDK-BKtDj@TqSFEvdVQ73|ou{*HY*x-ik*b7qLV7_z4pLBnc=($q1SBu6OOJ(>T37O@>GTj!jXY2~Ai=wzxN0HwHUI7MB2WS$~Te#@0Bo@=63OPB6>h-=q|!Rzm?c;sXlwA7Yo3`n4!cz98r8@plLK;?0@Ep|njY2)xXi6VI|<$BH2HZP{lh_&J?L+YnMFlmz5}z4cLak`5n>rE<i29m0-qj51F&S-EXMVJMV#?VjYNc{E`{$y<}tBW6|+meAvLpYwA;GqjFDPA*w7O;Lp(BzMJ-T`H~arDYJG38c0c`up*3>hf&qnKb+(9d=kPekQR*Em%Y1c}63)*1e0V1O*;V;9%*tqrGrGIS^VREm*)gNS_@oZKT8s@feT98a~7m550B$6u#bu%KekfPe1~yB7I9M*LJy&wTg0otoH<H=U;pC3ZE<Ue3~j{6Cd@`6xQFq?jTpPMuEi$_;iDe27U^ok@Ey3`g9kCSW1<Ls$x+L)pznnZLc5Z;86T!$?p2GYz2Odg%rceS}SyFQ*cNY?M^vC#DEed)|_YK+UU>3@Yx32`>0W<qluqL9j|#F>liF?!Z-7A{WOchu#8PHSFLc8S>8<rg{#2q&Q3hJ3G^epAQ{RqFCd3LfO}AB^6AO=)4<D0gLhIzZeW$LZ9KgmXiiy^togICty<%l`lf+E1_T<xPSEG5uW7I)qPSsf?t}pEGg&6&`Xjl(#t*C5k0x}=-C}Lf6bPKF2zqu>jSs6VnpeO5ZFw40HWbFMK!#5*UgO|}wj?*I(TQ(W-~m=s8Rc9kjCE~aB;K0O)25%{lOH9iPS%p&;IpolI_6QeSW~CZ4*b)ZFwCU4Cqui@Y|lN+uN}Z@YJ<8)&ijw!H64T#7xqZh=?<09W+T);Xm9)(+{gK4eoEwN`Ep8S?}^B4*&ST?Vk_!uJY^nGF#gcHFfd$vn{?}EH=7@tGHBD6Dt`+2bpbX2;1f`w?}3<zzS&>V=XkWfu|WzU88uCi?aj>LUX#=Nh7E=P0Q8d}viT!6QC;IzoXDdl^XW_?<gY(~!t@V2xuBS6xUDz(-zGZ#O(B4FUUwu^3#X6qKF*U=LB2!OYFb)?33VpO&AjdhEzm&e^9J5bIDLR?k&}+VAsHI>{9x&tl=%Rn;n~a}YCev?#^owd&02ZEU8|0y#xd@Zrys$Sgjh3<g5AX?N*6rN(nYTgQ(uHc(n15k=Q37Z;KC3cz?6y8Th~0@TqA`l7B*%AftlUpP=Foh2C%W^n14u|=fO$eE`-$XJ2D|DeIGA~YY3U&RF$hMIjZhx8aKGI(@vY`c+f@6av?)3JFaQocH9OdyZ)VO%LEg^@Wy*K<U=faGw%2wfP9D269Qe<>L58QN(+G{1nDyN*=-nqeA_pjQj6T_oS<1@pm5@1COsylImduckr$`pK#Y*H6`NK893^Q)AG(7!2U+ih{tCGgJyk`O?fh8z+$H0k22Kx%IL}Zk5>7KBnZ?bxlR1mAMn{989i`xUvI`+7($q4UG-`MDe1IoYefd1&skX8{fPL8B#;TdFT>wku&Q$aDR>_UDk0K+2qdWi3z|fKuvsb$zj8y56fS0ZMBY=cdzei)A&nxsS0_rBwM7#i&lKeopqU7YES%}HKlZ{&ASR_GQfW~_t^AsAmW2kJw6915f0Vlw4$q8U#84G$C2H(~$`msZqv}OD1uOZ=d$F-@#Df=2A)6{_26nHJ}jW3XeJ#)EILz)d^gy}B{RT$G(ibL-|D)P89H^cUPvFKq<J|EFSOJyi@vKPDVW196VUP%7<UK?qJ+8V7y&;)R&cc~!*hPhFjBvXwM_nM`EGf*)bOml}%C7w|bWWSj0wfb?$X?Z3F`$8VcHhw(gyMAJ&3&a}^Z1hcO9323kYOM<&Df{>YQY!q4HkN?b45)hrqVNWUf?g|VSXG+5*jehO<!P`KBTk<Q_`<!)H3IeNk9s~au4xGfD8sxV%18s&C{qtG_)^u<S4lRit-UGrEtf&#X}>9}Mf;^G^@iW-r;@>VJe;)Pvc{AP?GI}vN3X?E!)pUFhmQ6$MdBopy#lQOPA(w3%#hFOMi5zlJFD8~svD2(BSCyp@Q&cUO~(w*0(L&m&uc^zBAS<r`Uo7LA7#9h4&AJPB$Rr<J_Z$>?|-1*p!SV%wR@1tQ3pe(h7a}jMZYomHYJF<U;F`45sNqr%74Yd=F>zX;vUX`V#^sVL=#lQf6HGhrJE6}%VKIld%m-crZF6+jb7xCP}S@z2DGoErvTks5LfAhwWV+*N{6rzDzAo`#Qy!!`EZA2XRCJrHb@-SieX4~HATc=t!_b?!e@3~1YI3kuI6YYP``|WNHyj@ZH`e)MWmYeoIy8yo-M7m+pP1F*d$(h75wRa4Q`g-<1y1Y;^b&eZa`KA0%O&N1j-E-#Rf^buy0doZzOigRZyKbS-_Z;^ShMwLXft$$Hj;SfJcW8zFpF?-I-*-E!0(>WoBivs2yv&)VM6z=)5yL?0g9WXZc(`!MG{ne-gc^%7R~XYpWS&yhlPZmWO1e0C~0+Tye+{p!i51h$0vdf_w+Szs4T?7RY?fxtS(E3`QQPtulGl#D)0Xf@stdYPUAbF3RPo@j*ybD*i*k6K}>^op|&EXcq=NizG5T<tgevslqRc^4YjHT(Q=nEtswV;>vSd$*+s1Rz30>0NO%6210oV(yNL6y6^heXvw78fJ{VmV6gLZ(JJc=gA!*96>e2Bke){y9r+^CFKKnfsoU6a2j}v0t2!~(_`AAGrHl)cj&&<8h}!{!z?$4C1)m7QVpv~DbmhU^rg0QJ77@Z7d_VM}WuMIXA-5r%T#B(5neKE!2IabDN-d>H`&j(5LUV9{CrkMnl@6ZJ*kuJp{}8IfJ09-7x578znCW{stLN51oq9*hB@KZK?&<VuZqncZ5ssO5J@=j(NO^ZJ4sAt)<jD7z%1gh~1(n~SJUjDB;kP_TU}i%7be)0bipr|{aSy_H&*xUpJ)&2xG4Ce*86aPxaH@Kavs;4%Q}$CQeNtwkbCcf2(dk7HL_Iy3mgL}g$+>Y#VtIR&aM}Qm+lV4b;jv}Z3k~q<o=%O&Zov0L5=<%xnhTM*O5eNGRgdyVyR0qYz-o|8L;v#@HHhzp1g5R*(|e{(qnAf})|KAMRRh#X6@1=RrfL`<{=&&JnTmPI&4nSVFvlPuUDePU6i^0Nl;{NvtrtKu)TP8tfbwyKk{X)YEgS7UqZVabwqbYmubjzzF2Han<co|DtLntH*a>SAWN8U-_f(_Uo?e0tn<_T)i)NF1kpi75vt#r=7ce7#qA2_@5`*LyXi=x)^E3xqMvU34NnoY2ugBzOv(z<Ah0fJ)n~OYMWWX)EE;NMh{GnyiSZZ$uQ(`T|$xB3p#1I?)D_N|7BIulZz$zkUR*-R6Y|9r3T?=&6j2@XJP4giyVJY`}V<tV<_rG#CJ;nfR8qF9;=^k-8=5ZsyAlOujYT8}fm7T_QQ5FQUH_%cIlwuWp<8C9BH#f3#ZM;x@nsH_F3+yp2qQcV%Tn!k0co4RW#);-BugZhF4U*TNl|0_tQo?xY=RS$Q{nt~N;Fx;PGHLFqCR*_8TM#?)7B}gOtIOZohEXbBBhwA&G^=Sk32lh;k#;1yyD9<-=LYI~di&O_FYtt#USX~%)QvF))1Dd03h3de-=kcqc0MU$aNmm(%<CpO8iW6hY_vlzb~0k1WN?Rciwt4Zt#hwd4r$4weSFc+?1Ds^Q}IQO>Djm>EX+)E$G%T+n098bun=Pt^uhPzrHH2$tN;S!umHNOU=tXCsU$hrNhv-b&^pL)!QK@Sk%%n@W=aDz0W1M40f7Sh;3Di$D#BdZS1u;S30cVW(D~(I<2(c8T%cU+tFywk9*U$v4QCL)iBJh6A60H1%7V2RODNTL5faX8DB&7WG&|S6CUV6e{PH36Dp^@K?h>x{2tyggDPb+9e~3!W&CI9V3O1{56aUx`^DI%oa8w~-v^MBKt1#uOd;GT0#X>HW<Y6>HSHQ`(E-}x@BJ2(o(?C`NumBJ+z%?o$6hIT`0n{W6mL*hpJ#;?kQ)tuIV>`y?0^;^huw(BO4R0>@R>{L;WVA=4A@M2nbCD5+zFnB{9Tz+FGaPu}527FmB7_kw`C^aRxI*`y=KfS{H`h+FgZLu7c{CgtCHN5B{6H-@RMtmW7V&+?n_L2k&^8o2!&%`MgA5;Gib;E!MwlVypme573Bhe10inSuMg8oDcQ>0V$24Mst!IkLbZyZZp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xoE*82$hU5(k8t7OiMU=l+tOGpX^{OR48J1L_)aN$lnN@bVA5thtn?l%=u=HJ2=d?;53nk(0E6}*wEA?ZSF5jOnf6Mb4IRL!y8UFyUqGxwhdO7S)q;+mQ|LsRY8!(=&>+os7I7F5>XD(*!UvInh~0I3PEug7RHHPzxZn(8_hM6P@E(LEg_U%K~NGXhWQ^97S3EGc2IEJ#~lQ6rcR;;Mrm7Qz0ZIGo_B;Y2VS8v8_ollwZAP5Hz-pdPG~M8h6TGQ8zN!)4hSu>_4=ndDhtizWrd><#^UZS-f&<DN16|WJQnu&;kOWv7>5jLZH0&*MEbEUPMii#5|yFykERbDi#b$=<MF`pE8*Fb2caILtk2|d*tk*%ff1pFvm^T-A`G_>97;U|tq(m;a9~XgVW)D4OTHs0v-@1>j3V(LNX6X8M1rMK&V&#Z+8`0f1euYTG^re$D8}{}F(JZe@tPNDk`Q8HO~}XzVdaIgQ0M3wUWQx2_edWXA^s9nThmzZ)6hZP3@ta5K~CW}A#Og+Vvb?Li-+n#geF7MD-^+H9g2vCdwn>{>Jmz8!jz+s7L?&boC;Iej=`V?%U{GxSEO;%)1W+P^tTB!3pdD(phy#e%!T8-97Ry(y!ba3W-FI47abQ@Uc^NrdQ!{~5e?Hk>ZQG@JOu^Y!7WDeCFnO7(&Zz)F!29mirkxs1QOFYx~s9Z2VyqT;}0_;lx@MQ5sL7z2N@kB+=NU-R&EW7@w9GC)>?xxRAz73MB{+`aLE~>q%9Lc#KnZru2~H+p4li&!<u(k3WkZ$0!K%LMc_RNck%WhOz1aA<wR^ezTyJO=R)%oN%$?_2t?%y<#`TzxtIpz;oXD@|HGNsY!jME8^y@=X5I9JVHfyaBpUM(!<UFc4G(-!(Li$c;jOuHLsZO;%rrD41cN5u%pGGj5uy!p_WAzv?MNg-n2Ec27=a<eT9AGIsXt*S9SWud#VMoImbcqxJ1hic;Y;|O=@1K1&m4CVP5sA@1);5xu--u`>;#7oABA|Zq4!PMguRUDb7m^xilw=enEmY|4$g%^mLr$#{{)FOsI+VjE^jl22{2F~h~jCY%5qgYG{cS3$O~oDh!hMC0wW~}K?DFW1V8`=hzJY>1OcwL=i|3^!fb-e9|F-+oRyM|!MI9!-BacAlem0UN{JJ4YOyGDYkcX(C)j(yRWf3huHX}eoSwNHS`xTr<rF*|BppH$WpdR4)Nn<~8E1eF3<j0u)J*GWkUeJKh(p5yEn9RZnX+oSfLP6t)_crrROILKyJwppQH9E#aBt`<@5`bw!$p7F8eckiqG?Tmb?2W`KA!^?=y~ovUMkyie#6no8z-SFX8c%85o?L;wge=Eu?3xfW}d>?+C_-HSvpNV9b_?2k|*bHUJ<$Y9Aq@25OFi&i#Dc+&}n#zgzz9o)YRqE&G8~h=7C@zMXWm(KzXb^g-1uFo$q7eSV!IScX}*82Y?ZB5mh7f)lBC>JR|`5k5XxCCtD_x$UApbbnE8n;y=-yv4NkvS|J>ks2S^zO_;97OJu8_${ec8Z?kYseyW;YYO_2<qsrUW?ZA{wW6cg<5;}NP3oAA^t^f-dXH>2t*Ep6sI-HGSoWoiYO!31y%~(jh%dqWoH={Kql=9&DibkMtH$fiW$*ENU7MWnGc4EwA7-ov{UTT+i!@=?qVEG=HpE)^NjbSv*9GI)-SqKKK-3;l$JW|5Y`$%(cn3qzst?b<Sc7kFb&e6dy_IgCbYhWZj)8p{k1lY3Y-gUO7w|@!FSz%5M9z4CkOOe8L1uQkMvhr$1^P!E*{Y-T&U^|^wouI>ayT2WT^*Nrcj~}PzgGib~^DEbvFIORensbsaos=Hr>6kuUC^gu%>En55a%R7}weyOGSXNmcuGMaqo4g&=GbPQV{c)JyWWk4G#4aauIVnK7%mJ?W5|9kKC^&(xH6WOyBn*ouyyY+B1~;YNOD|b`fAlF!TMyGQIMF4vlpM`XUFn8GBq=-D6kvp&D&?pif82Jd(EYS5M@w5>gOefQbFb4ykN27!OCZ?lA)4(E;@rU0azIH9shu9ogai=GnuTCSggSYpEWYV^ffV4#D9BM0NGq|t^qdrLZT9qgEZq%cyXs`WVsc4GY9;@+s0V3L2_ytNF2*kGa4<|Acgt&Vke-d)Cf!UU!s^0K3ux0}Eh7qcxs_TdDhVSgXkv#0A|xoo8mHo81yIJa8j7Z%@BTZW%|R!B0b_L{XRJMcMWqQlPR1O};;eVbqGELpB?gqfQ=~sB{c7^JS>O#^0g&+EM>*!RlK{bGXA$JLHUCN1jjSko8AK2(@(o%4Ry$=HIxCb5n7XR8ag1wH_%Gyd2o^$~jXrf>1$GhqakI{*8N9GFCbz?$FRwE{n(kflgpdx1UbZ=4SoBojcE}!Fo!oMwlHHj+n`o85<p)b`oRU@n#`}jg&keW)yR<@eMg&p3`*^ZcI%lAl+NQAq2=c2CT<dJE5rEv7P{vy<pF5Xx>Gl415GzTjg!;^Mf%ce{arB8zp>g%4{S86mUt30;PU|-c*RQ5`HTt#vdFI=B&(rTm@rWM@v|Y!kTZ@rXmy^igse8JbT;Wr~oNjd?X}pvEWdk_%FrS4=d3F*%urFe9LAD%oWAR~aeZiE`{+)9f@MShU4Y<Cnd<RMVSaM|e@b1${EZd_Egg{#X27nQWgj8Lcf`no8x9onHX}GTNm21fWIKpn@3?8{t<C{r8e8EugW|!2yO)lagK;+|UC-sN2Ysx>Fs-k~t>-n#7OH0m%3Ye~*D%?&n=8Ly;ySW<AKD5pL3gkB-w>DwCH$=H@A0LHKUCRAaE8;dp1Pif0g1GnJkhPHk+^<47COETy<Ig)zg;AmHZ@LJ)yf_E~4xV~bq1XvEmT_h{nml7DxfHlQh1hBT4|?;WKE#wnTkUyuQ$|v8O_5dq)&mN8jO&ojy-i^2S)eTLVX&U9(kzRa6N{IWl44W9Q){-A$UBw}iT5S6`=(T>e;1{?EvNrs1sh_>qcpPS&|n1cDKDlD(yqLpgcQ0mOU)TVzHePIoKN(f%D<z7vXr)z@+LgaXU;minYTe4#y&5(>5Dp;0NeTq11EO`q?I)W)zs+~WOZ>S;Furrx3kxc{uiLk|6O8@vmT4tPb(@B9e(7aJ02{wmGEa$4P98o4oN^7!^7Wa;jD7ltdmNWsW+fdG!lMo__BrWQC_v~cK-gFhwCv3qThOWtk7WNlg=~im)gvK0X{WMKhxTx2N@}1bZ>2hBJAi@{cR4Z__y1tm<sy+0T4&>s6HlD;iC$YVHJr<Q35I2zO(=h<czzk0b+sl=Ut(hab9bs_sWj*H4t`WAA?n2*5`S}Xu7U9P~fQkRIq>HjMAMkjGt3Yw-%Aial!1{iW47UU@-Xa0_#%KrozYPj&)NI{h-bNW>ZDZ_;r;CeMprY&)^HJ{)c-X>3fbZC5y5$lU-`?PqY!={#jkzl}njS6dCKON#I`@w(zYs{=WC3cMfKosg|PWUv<Cp@U!=%Fkr|5?N=}fIaNg1Br(&UL?{`!Coo_bAXk-1x(BXnzp?`Aehbgufo4bAtus*BLy+F3#J^Q2nP!PbYHdLOZ-;O-NyZdV_P09P87AONP&CG^!}@*aiKn*`!n`Ip)N12T2gB0@yxh;LT@<6>XXJv%xA+vB|GB*Ccv}F!D~=Za4QzbnrGCuU{0-qRWG#6xa7Y))B?kdWL#7rw)>%J+2wD)zkdj^*vbe6?k?*hKWV|g)of%hXs<iGL?L>F<x=!2f#2DZSFx&fhUx+Fc*OlA9ELO3B`6E3bG77DxP}(P$F$b3zo$qU$8325><~G<9dc!~s?YkKuU+w^Z;XteK4seZc={E<`s(~zyU5kX&ffq`|`iU#+lL#)lT3rKt>TauzA)qrHxA2h_#eu=enrQ<3iBF21(H}gcPyXPufGy=@mh?PL?rVtw%k1?xVRm8mJc!xG60^5qs7l0!T{PgcE8<;=@p}C_b*>J^KQCCMc7PgzRIC^r1U1n2d<WZjl_Bxq^b=}No2G$OeTkqTw@wM-(*-Pfn(gSM!4Uqd#S(}8zZ(3P|2BA8F2WjJs0s7GPMfnUAfBS-vr~6Q!!w|}P5L%Cev-7nn3moJWjBE_y#y4OGx<X05Pp~VQ!~0Me0S|Bz+X5yE9^$bFt!%zpg^_ED(gt~1s1I<m`ycl!vxgh!E6Uy_)4eEJ1tG$lHk0zXyQ{Y6ZZfgQ6ciOOwqkl8)<pS4*!59*+LxPJ1_laC&?{oiE~SHJUIVNK2+3T4WZJ~6+NDrtxUHF9$h1+*Tt9%jr&DRM5?yN8;iGvL|CUkM*%)X@3H>Y6N^D-td5jos~Sbgaa%~16CK|(9ObQ!x<KNI-$pslW!gJS>gIFr#{Dp(Zx5GO0eBZZ@Fb<Fl-4btsMNh!O`r0}A(w<zWm(vhF}X_IQHRZ$vUDnQ4%0@KzHBW1_}~fNezpn$yd6HtnJmrj1sD`Y@W|fpBwI&v;#tq>y>a?xF{Ll7n1}_*&_yN$9J4HdY-9sC9Z!=T?O0i2x^^v_{(7m)R4sgsS=z&$OVq<+t_XbTD{Muid{5PxjO>A(b0%`y$no;=mKRQDD741PfC$M4H#de^h%>{{9tSC6CXk^+ZoK*hg^TCG=W3k(L{?Q0o-MN%jh0<zq`t?A2XqV^&7191@^pmS5ubN^Sd2Us$1D~uOEcGNx<)@*3dKQ|-K%CEGu|~KCOX0pzF;0qK2<Z<|8UFU;pFtlG5;SMbGp0sFS19#yl8bmk<lN<HJHhO1(OAMowjbUist;RA~qt=S?DXzvOf91N8V#G<YWY5<rj6pDxPg}CR1i+aj%C-Jb+<j%-n=+caI;~1~ltB+yr+<K})7*ayH<jre}A>iEOd|TW?Lrvd8^O$(wOT{&UjF1~c_|(nPI&utb7pGgRtnCT1x@Q?q(GrJDfAY|<j9sXf?e0FHU1_QBk_9v>D!fn4?n8OXcSM?!tAPf1L7{F5O;P3oZZ2vQ`vo_5PFqZqO&96qkzY31MRtjT(Ud)U^24PBZLJVa#d8>u~6RO9V}Y3wJU%VFVHRuSvS%B4ANU%ai0zY*p&crr_~Q@Pao)8tqYf^IqGv*|mLC+3GuZay6G18`(PdS)4TMct|k<=YzArgBvgS_EBM{P!b@i3aR);No_n1#*-H?KnPX^P*_>!(VmZU9Zx_X37$%m7JVf&XSsJscV@jj_8|EPyAjckCLnyS-nNY`2$iU*o)K{jWl?Y*WrAl>wM`4|B{o<Rm3G+!o`Yn68f^$<~;!UCYJv1I`Kp<&Ez9CP13aO6qk@-i<3gJTP!Ww`Zy^tsyE&0%GhN&4l~VtiFn^Z=hy0fP7VOA-PoYeoaBj$@YNVfF}Qqduat|P;XDbrX0fJs=w)+M^q*aMLQ*SFR=WI<p3u?GC$RiOk~9txfmWUq4RUWwtKz-0_(g{k<P{2IX3%&zrESdg%`=CAIQy1P!OdvY945A2L!7BuD`uM;HUhUu^0Vy#wcHnArT9!QtT;<T1)^nb>1NdKy)4iYDBd@!bmc7?DPrECDN;A>$_%(51zjf{;H`^hc87?IIb&zn*bID~&D|%PDN7Qz=VUrXxy$*K|NJ>)Y~PH90~g#$|N7w6muT6I65Z@2X87bf1FZ#U3OAh2fWw8{D$(ttT84Ma0|qmA)->M&+Jf;+NGn-`|Aso8L+wVD$PE!XO?up-T^d=@_ONnDTiXyeS2PevrI8?w`R_WgSkq2aeZo7Hswmf1{){J4;i6=r^)^X67;Nc3<mp>df(U@7OJT>TE_LWbmzQqEZ5JO`qY@)ml*c3wr4f@Rqg_?{17*4(bVQ^zzl#(}pVR04ZMv6u_q&(L`nn;tb9+z!ydOZG#M<6jJW^{u-OW*xk?+J3_2~#=rEj&r_v=(Fp=04Qojv^K3wf^HU>dYYaK`<abY}BUWatcIAuG*?1rLBEj>={(&+=M)Hz!}>)?s_}w-S6YBjlQ0q<`Xg-a9ynZ%<XeT;+E|7i{d1y$@`4R}Xwfmc(B91Df`ivh@>&){&GgMMiUS%(hTncMWf^mUthsIy*B0VMV}9_W(i2GQeb|b`DDx`q>+Rs}t6}JGS~6b+-g6FeC#3HqA}fRNf{PNB8Ov+qMmGyYw3Xs+T8~0(g;Ro(<0mzasK97`xi4mtTbr1A@(qk|A8KvBT3C3udb#tXC83y7z3062xqXN>_5=lLHXOzuji2yo0?@m4eAuYNZU43;f?o{uIyww0?A32JYRocOI&0On>f#q%9V($<~58F_?KMaPGYb#LD)56si*<$m+CejTtq!ck;v{hyV8~%*@9y99z=F(34It5`r~t5a3J_@@T);Gww2EqN`*w9~iI}ae;cxlI1&F626ch`TBF2NI?E!M_D#c!v4I=E-iKvK*EN2bPhibgQc}t14fmp;K7Hl{Sj(o4lEX~QR(qb)bd6<^`kWHpSughQvBT9zAuMJEjyR8(39(t31uan5uL|BVEPAd+F%HO4SYhD{mv%uxFRuslBZ9ketI2Cp1y124ax)iUTUa6itz-8|5*GK1K9-YZ_r>hh|yv<Or&zO26a}`oX;IU)bFO(d1%Hjple^kv>_xnB3>m4S@QTk@%F$&6v3_I$q_%8p%`uJkF)gAxr?l5C7xrs7$nhqzl54g{E91D)Ls2ytH6W1SCxa@Z=K|N7f(J`QGZ@F=<|^V?bB(}9H))=KekN5pdd_n1L`?VH#ZPxjM@Mc0RR9^=-&)BH<vF4#<QU-{fDa@M&4Wx@2&;@zl(w0-8-d>j7<^|GX^aL000ma2%!Tu133ek4y*OD!TGqTYCQrJI1KhG7D*qS0%KH+<xmzC6`{?bFc}r5ZpKQyks4hj3)j^|t0G*6izEmV2nm(ldPyLFJ5YClr9xdc5`us3^&)v}=)GtHfhSZRD3;=C5e^EVcx^2Sf%qUfixM>O=o)4D*K&S;%MH0~*V2)ZdQ}CjO>}1>Lcv7DVz}wL9n~Mr#jPyfE@FbPRwUv1XnQlA?#(Po*Q8&HBoUg31Map_ZGqD@f7JQy<j69Ct5>E{cDvhgMQ|I@vxUb478^vCoEBk&?o*#A=8aPokpZpqh!QGNrPO7nZE<ded`I~^INO5~HV7XdWnc_fr9A3IJ(j*ki2d>L5!;t9zOGAp?dP^%(RFntQ4m2VKSDIaBh_-TGEBG-VME-zpED8>Q?U(fr$V?cr|F3jf%Cab={zr=H|_ZJr87&IBlJk8WXRM21e2YJXzzIfyL<A3yr3<d%-F<7pYHl+ORx6+OWwG!CFz~~j{F9g&5i@UkM(Ah)AwC!-M!4Bh64-}?xTQ@Dv|7REI0^MZ2PdNs8}YWZpAi>ib&#qmylr9!lJ4b)xtT@d%1Ezb-)3P;v67x0B-|jNK}k^pieI(d>CY@WN09&2NM!<0RgcXn=WU;P#YD?h0>^4EQm^75$0lnJiAfx30aK_QY}}T1r3LA7GkSAu+j#kF_=6T1I8focs!oUpss>vYF}lTc`%#@^l_I81cZXd+5kxN(THd+tyw^t3h1*H5a{y}(MYvpVF9YB_-yTfw)5GJh$f-ZLNFB*c^Vc1fi6_DG<#ha8{n!S3yX@1x`3%X+CplgFxM5e-PrxCRWXB=(DpK*a2d!<NSv$7iWVj!Sf$|LSPTq0WvrJ>txzZ!Mf2cKXc90*NfycCAc0B(wMw4KdZNZYKxzcQL`0J;7=TI3>Q+=V7p`7!JL@6N7x;rrsr1*9EwP^?g;Pe_Z>iAt7*c)_&KVz!F}?@sbQopDGUt=;z1h#bA6G2U`I{%Vl>N<>iG%^$5ruX$5p6<+I%l9}1p^fwFIZ3<siH<852OYbRYHxxl}g|;9TE<405|MmDMFfyDI@fF@AQQqC=y7KP6=gCrte7y0UR7i@ZcbVV#3$g8>tQ+A}B(bX-(-D_WsLWX0s+@VnR+|_I?7u_Y7YSC>)J~Nd$z02TBHljQw?HfNvkrE1@<U=9x}K2-5$_ks-6ku^syaK&IvgGD!uETsb=+A6JCz{`u>74ffg1Jm*zW)<lv2)yw($*?Ak~!J8}0Zujik9VIyvk9I9tPBd<gQd0MauMs1Cc4uz-_+ec5+#0!0#@O4ioxV5Z_u4-;kBupnkaC36<ujD+9iPJ&-6gD;#`#S}Abj}va`L2-db6|S7<qfy;puzr)>Rr46({93HW2?e=@q}fNng~mv1$?3Wfu?ynf8y6y@jeBnOxf27B!|c*v=YjlTb{_Fm`13*dp}?hlz6%?|zOx`^DJMC4Fz$AiKNDDV?!7vitnWKI#99@o}5dDSWRD8imxSM~p1pZJazC`dleLaQ-HEPqOd*p>vJW@$BXk&N&y-_x3Gy=^~5zi5;h=?OMavGe-Enza@kVFi=6`^KuBC<#bzjV;RT0>Be)ttOJdSqSGVO{v9TeHviM-@f%O*{B-(l9iZ(fKmvk)$84`1aZ=~j{%@gUSv`?{m;qXT-}QYmK<|~mRq-dqn!~v88MO341<lkbbj!@$;`BE4dbbH(#i9^|x}n_&sX%xOpoOrtHc9*FFlUUpgi8I`PEBYW`qtGbRBQWiE#x)ou(pb9J{)_wmLl?F%KIswhWnc|nm-Th*0726-DZTdC6(>?Y2;?gq@i&){rRN7vrpO=+o+TiItbH+G;wf;3B?<}XTt;nz8NWGNRgCB$uy{-F*SR2oyicq?Yq6n*#DH})9KP7&iFGf-Jt(0U3z41r!<{YZftDWP*RhQ-7VsLae)#(_Q~9hzIN5VHuZ{N>c#9AU8lZFhInvr;K<HY()kp3kNv>(+2PU4a(pnKm0FW{SO@Aq*CIQn+O3A~7@>Q3RF8~|<=6vkqxP27$ZB%gKe`pkwET~B{3>P?2sBybiY!t`M<}6gXTPexUfEK9PVe|*WZPvuJh<2hu#7@M{qQKDP#|4kTDIpcnM9b%qBj+0qfJwgi*RgVLr~m(T&PTKdQ5qgsnR)2$KBge#5>#hd?y=>yc9~Ol$omBRR+mKR9Qv@!rj6~1R<=w$CUvDq=JA<AoW9`J;3mEqWZ6L8rHF@bqF4R-?h7L@0z_M+9v5>%W>Ht@?axCgrJ)Tn@od^4;qJ^@NZ=LqObR4W|3#PB+(1)NQ>IC1_lB2`or$cFH_B0&GgGAh$j+p4~!KRG@ANZNFTe5u#VMP#*CWHTS2bmM?-cQr^E)R|K^^k*b^n0olYO=%<>Jq0g*P)K2&>;1{LCwbr|2ZGRl>iV3G+|HC%zJz-FrAFcL6o6zbH80}~AlBtDkI2Zc9doU1sutb>_w{Z-R7weJ;GRiir10J^TuekRI)U9eqa-WW&f^h!l{mGVgIkseQLF<R_fPgFJM@kC6u85yW!VBpC@6Fu=f5ntDcecg568$pEiLitiMod;9ax~X-;{%x7tXl@6mXUFkVMT>GmH&Jbxj7=GesqI9)>x))_t~Z&XS&XWzZq5a(jT5pf)kvxvQKRNIkBS4*AbZt-n%ckm>FB7}OUWqdYi7D!tw1%5s5uOVp;?e2F>NGT^QoGoW!44#_vYD;skZ$rzTIh4S8RgN*?U`<+5k9>!*yc-*M-dkN$;bW<3icpk#*j@Vwns_L(7ic-_cbYDnn5i2-V8i&4vTg!GY0K8y&S!A=Sp&Cbf09T8-d1{r&VER@@xB`88)6d%{Qkqb_6IIo;o%eBM2ur<9ZaTsful=a$~Gb!@nlI^~QA`6FW+jsB)*CT{W94rMoRGe5*gDV!YL-HfhUc8`?jgfPnQrjcQMO+C(b_%hCp9Un$2A$80i(0a^mFgiuP{qLX9<NuU%%8t$yN`F1ur}K=k!Pm2O7B+18QIeAWliOUf<BI26Gh#0A;p8Zv%8qr)=Z^-{Nuy5+qipym>A&WO@pX%DLjI@GoYb}0KHRw_b;=aGn=TZMZeqy|+l5h(g3>D-j)kfH?QPi-0>U9e`7hG;$PVA1NBAP>EqYai%K09Z{2X;*E>`OaJ5rxA#^}^}(r^0jv89xfJ#wT?ogK#M)TyNH-Be?8$UGUo_L07PraxhKd&lm5>Vkex9v&V)P8p+o{ml;>zJi8P{%?x@n)z8FZrtCN4Chw{k$P7!bc`S)<#MX#LgRz{+CgsV&{ZC-wXNcdvS&rjX|Yz5k<kItp~0veTQOkNgVSi8X**L>7;DASX7SNYH13|{oT%#YE=9eastSV9OjJ)5wOno03RvyRjZMt57Kw8ejp|vaA+?FM$MZ2*^})ret7#UF<xMZDo@RL*r%^R5jT<w&+No716XKObQD`~Qdy=P07T)IZFvEw{+1TJ<I@sfd3udkQtmVrk>L8#az=bc*s(jgZ*~->FOA0Y#Fw4x@`YNwdS$YXV(yI|%2Gf`x#%V+vEEGvLw2}}db2-4Q3KCitsu|T%I~SD&U_}vXgAE~5o{(EVn^?R)t2zdvaZLh%U9}p)S+!a!?g57b8@_ba>t~L?*HOoQhTTnq9Z%_;yU;#MxdHK5f0Ad%2fN0eQhGMJ3$dgC8pY8da2cA2Q$HRuqUcF4YBWL_n$V+s|Gdr9Jx)3u_Vntm)<XOue|Oy75jSUpk41;*c8C7Y6AVO6BI!sRiNoPU2$IG3-+MHAlq`f#IC*fNbc5t+zx?@<hq#paBm{(wq(PpL%sHb=82EGT!HH8EBNNf#am5LxSQ;5=G0m!6WUktrMB{jba99)~E(1e>@qof}RR%U})6s-<GCq@xjOKD7=yXCeHqbaF1u~>GK#D(q!-Eq_e+MWTcE}w*oY5zf31uJrA)PZiOovGuFrrRI!kLO%rV}m3CNLFQ)oPf_0tBQMx{NIAU@mL1G#bqU1VTVUSjDl}wy#Mf$u7oTIB1uJh08W8Vh0@_4>V1pfYg}Ujod{71FIO%sVI`VL4Hsl6GgSuREyKGFl1=|4Wp#&?x;rNU(9w3&D){<Cv(yVx>*hS=7xeVVoj_7`YJw3mu{G<tr>%50V%p*BbBd_#+oThW%Z&0xeIGC&5@|uD#mEFSe4}hf*`3Y(6sHJ6IH%YVYL>)a{26G6;oVjHUu=<juMF%d+F&Pe&xB^Cl7_DJWVnVkL8;ZnWV2}(KPj`))}_`1vQs0x(HX!B9p&QpMUDC>EmQ^RIZ<-I}4*4Yh1Ot(Voc@9WxfANaex7YUP3+3pgtWV=vmaeGRHs;TnK!2uMi1T&#v%6^7ze7mIiNi+a!dDNi?j1y>BB?29lOs;8=2Ac~@%2!kv@5q~N^kwx)mpT&JtE-o%uznl)TYj-iuUI;0CDd$7D0O>T@q=U}|r=qCDb}GV}0RR91<1hdm9uo;f0(n3lhjBjnRKm*92@Yh$I5irT;!y~LutCNEA_Fo&5C{?k03B*lSb+)p-Q%ev-E?8&t3ROl@5VQ}laa+>e7tbxNQl{4xjD}4;mJ=GL~hJ>Hc7XBFm!B<az(rXqeRB^dDczUn^ni^Z_NS5oHHnHT=ndWJnFv3yio4E+!vDn0KVLR(sr<lv|MeIfC-9WBf(bQ6yrtr<k1<t{aCn7g%=@3hf>|AfI7txm@C$Rw@*!4?#@^6t-j7GN}`AX1M-cYZ6~5D0hH~RraLX6cN^3y&4AsdbSHvv%aFNfy_m*w5iG$UhcOCe|Bd1Msm}>bnbEO>ox&HRX1s7LN*9O$Gz9pq{<>OlM)7)Pn8=vEU+Mh_Z1{F0l~Bj_A;=fj+atY{4Z5bcR?x)tuJ9wnTTvE#peN7$iAK>F(8pE78KRQr_08i&I+xcjv8BClk=<~a6x{@y9noV-Mm#YVupR+!EjEM4W^ua4OOuNF6t0pxCUw@#t~jViz+p|lmZ}6fE5e#WxOC#UE~mHy7=^mA0J@u_J=bx_#9_=Xd9*V@Es|(dsbB+$3N~D|G45oe7-{zMALo&4bWzW?;P`_FV$=}^Li&fr<y`%`#Xth0y^{ximn0S_#?*%ptVVZN;_Hs8%9>n2w8Vn{BMTr@X70EajOInA01*%0!Znv(3B_RZ0yY~zC)Xbp(tl`c@*)ecC(!@{lfDd;eZ*s`>DperRuJ+Jhq9;QZDNV+F0PnTCKJWySByfgpDEkk)J?xi^H0ta0@;En&~H8J&LtzM<^LFUeVPdd%QvounM$+gnGpd0gkaT$*LL_==Sst&x5X*jl4BQTx6s%12?XA7{FVyj+#q_fd;zpDg^^hd;9{!eaT7xM+*_{ry{>sM{F9lZgy82E$4DS>H;JnPm4c9>VXf$(zZ!<qTwI`OAZ1psENf8H9d45>tC2#fN3QvS;UIE1fDH<8LbfT>{1?KWV+*8>2=vakq}g2Zk3w>w{e2*nL}vUNyNh;Pc9a|;n-48$IvWn&c!%dw=1OZSu^^mG5^2dt2lX@tK59amH~;v|UBGTbw)*?+fCEiF;VM1OF|I?C71(1I;F;H{jW?S%_*luzt);aM*e*yg+R?a~7gfIHy+ENzG-IOE94J>d6rpE}q7YX$L+*f}WvI*S?xq5$X8FEp=qiFrbSvto`JnT39BZ^r*k<32)+?Bj++8NbBb~P^frk$L4ytXE$;cCOmSEoba`}=<jGBW2TGZv8;FFaSY0XsSe{fhN9gcP_8dy#wfSG$?CDvRN{h0`2-Vt*QRDmfd`%bcPCsYciN(fesV62=YDhlZea77P~I7^_ASWA8*TAy}NV~f~ocmuq;V{U7>7Z7Tj60wR^ZC;FGF>}AZc%H;XBRqj(h2jfKvFBa=m0G$8eT)>gPTvtwz~zzK5C1}eLCnQipRzudUXzOcZJNbXs@;7q=%}^CSK2DI3Y)e0w|bjx1fi!_p}{%<`SQ_Jgs+%ATQN92-nqVZyOnL|Y7a?L+k*iMX&UUMc)TUsAsxgQ8JA9JNw2=!h}X0$S^TYmrO;H8!zSfBMDKlXdnD;7VES{ucKnUthPe?5rei(>>;rjERgT;Po#x~|n$MqNMc-3ndG6AED#}Mv0Gdq;fmK)8oZo9?j3G?qzqMp3b83`L(n;_*Ma6q=pn){z+zyHX_`N`q^*Pybt`O)6gwIyw7#X6320|LjUoNjrx*y@q<>2_02}kIT)e;;PXgv_o1taFuP2GTXseErbZMRqkd+xhRy#iEj=fg!@Q~ArqH4jj6!kiNUb3@zlD7X-_by)6hgOF|dX|xfKY{i0H%gd2tWBT4ehr@TGg6hy%!UA}cR_Ye{SiDB)D26&R^FK|QU{!$XhLBHo59~OWI~2LqAdEOf>R8Y4G!bgrx@z-`SNvV~vD7qrOp)7K7CM`nIFsGg8<f4{cw|k|-8JC>$yVFki`DPpkhw4Ie&vumRPMSw`?F0}z>=sKu>o2SI7YHr=>YN!`c>YXRCD)H67l{Emx{(HF$mfrUeeKtD^Y3#Ij#ReI*2JKqA<%XQIqF6pLUEDHku_W4<lT7hTA+^Uq0uh&+Sj*5)|sBdG`lPU?VXG3tkUgZPM){nxJ2;RhnhGn6tMIJ}!Eo-yz%=0^#ouG8*GHT&q%n?ZuOBz$N670J%6KLxLJbFp%)}uT0TMK6(LO=44kpGF<qTOB3to8-(E0&j-a^&E0Mhj|rkKn}uCqE0jiQJ1?y<9>5`Und}ILn>OCWdMwmBhO(x>uhPR6E*s&nO6*lpt3}h?BabT?B=i{|v=gA&=DVmybIjV<5`k)KewS9|KV2B6454GVws<qoX!S0@?93OXCA4K=6@rrOm4TFcE=|5-BOOlYY_ny@vu!ui8pZ1Ka4pZ&7xqhBSkK)s2W!d}2(xvw1)5SRFLEa#T!##%3BR7G9z|rID=Ajy-)be{`u=BftGSh9661L}fmAS5rmL7>SJ-&3-RuEBr6aQ}a5c$$53i3~z+pEqA~d?S5xr2i;?f=>F+WQ!^qCI}GVDg#U}5XV;!J*#dpx<6Jx$ls!@+)O+v-`Rlkd)x5*E)Y$lHchr$OR-&pb0$*lI7mx^0EwRm`hmt4avi)XV4{SFWQ9DxZ%10Qas+9WVX(6*=xotywohLI>8O0E>`-GFWe=IZx$o%4ks6sFW_MXG`s7obK&5IQFgUc8w7&zh7cYPOQZ8WCA76`lZl1?W?x>tK`*dPgEX`%7?8PdGW0mV4Vs=b-0INS&-P{x`Pf75kcLt8(vu2EM5~rQ@*QMO+u3VB9SD?SIt}-+8zU{pW@+cb=P92!@|8qL4=EoXGuBcG@X!wTE4Q$SRcBj=>mYDg>Tqg?_il9pG%svxZOp6ZIKoei@z9LbtZV%HG>lViwQ7i&ekR|HXQFdKcql)q@8Ukc|{Ita#=z*ws-RV(`#x2t&F1h?x#b&f4-c+*WK(tprzf98(-DzA0P#^uS!eXp_KII?0xi;+IDG{Yh_%)>4~gc)5a$2v22lY9VT`jCh4EQ!dWAcNN{Bcu{aU|ZBet{vWJqJyQ{L|8Z6C=+9WSgsZ8~2EI|cC>NB(uKo_|Y2@#GCt^9s$3S2F3^`>*{MyvupmAZ-6F@<7~I$gwp{AZ-*`VoC~Hs+k?>z8=A0m6^V_wgOcd#SUi&EfWXCjLbuMo#$q)!DhWmAoE^q)E4HmX?D)a2bP%b%F@|R$`sLNLp~H^LeQ_`-&oj8AAw{E^96acrvisDM{@g(v3^vN7Xwk9jboVeDc$LV>#B{XFHsgfuC`4bi1m=qAk(^4Wvk?-U<h%@($H$CWehkd-gIe%@~31K^elc$lyA+qHQe{55siaD&0G_)BF!ejou5pAR4lqWwUEmlGGXE$zXX>-9eB)cg(2D6wHGdVw?{k8cWA!kQthvPay8nLK9G@wi(Cjh3$}ZM&2FRkwtm~lb2}s0uTs_g7o(a4G_fF>2P=HNop@oR();HGhVRKq>o$4mw^iJ#KzaKWUp)*w@;6OFP4QZ*%H<l7t!{Os=TAFTwp|FH$tMY@9pzab&9pPLT>r}FC{F=3Sw!uvTILB^0@2J+L<e=ZXr&BLF@-2$ffsqr3rUG`AE+8`<wEU&(Bc5CN$X2BgDlXurBJ5a5A?-21*BeATTG5EdG{3sZy-Cypwy|PhVG&$j@aLT9<<2PlmGm+0aM+It9Qw&gMOr;rn=;2v5z2sa_5Vowu#(zhJpN@I-bRAv5*>=mX72-9v44BZE#2|DK3l1&5dmcoI(pFsu(jm^T^XRNC7}oggnC0IP+mv~{9-ctLnF8X2c}0hI1mRB64cnq3bfBLdQfdqE5`+0scD37c3!L1#;2UAgbJDb!LnCDF=;YZU-*7)9~<^uBjE>+}F?tjJ6b&dr<)0~;B>Mr<<8k+y0jj<*%4Q<-v}pNQI6M?2~UA*f@%e9xtw-KSWUIK~rIJQSvBm3YOm*H!G(?vWc)^uk!QD6D#<667(}06{?kxF~<~P3^Wu*5`}r?)fhSzeUxEQpX7jKalGL46<=e*U1efP+ncKS}uq&8qKh#;9uRt@rDoxmh)m_MoAT~3u0DqgZi?Tzb8AG&%(qd8?l#udP9O+-gMdg`mKl;j63Z%ZJ6A+6JRxQYhb0#l((I326;M^#scqvreX9_)OiV^>{SAVIqoB@G}K|aKm2_2`j2GD*8d=G7xnzjZ%8VhtF&gz$>ReYw7=pA)o2B)Ej-mynHql7^d-$VQ6TNb0qTU@R0kMqr?`DMB$u*JSiaXY=TAaq4hQV+hr(X(u^(t2MFlF1%+jb|ERb8s-Frt=Z!oxzF`)!a94PEl`Cfi~PrKJy2MLkRJX`;FCxU5S8MG6&B>|RMa`ft*=W>PiOXA0uVX^ud&91}+q1;}V#zCm+TQu5bKXA2umUT)YkAKcC0mDBlugb=-8ufY+nPytq$cnNVHd~qI>n$io6VVLX-djh3rRC5zx_os@i^9v(e2z|Pt8cktwN=$=lJA+#OvUn<**3Z%-MaarNDE~-OYLHQqt6USa)FZ>bcDEUv@_}=Zdj8@_u{p1=oVI36ZYilyW)7?SrS7$2JC8XdZ<;U=&OBdS0|a<u`*~PlSF-sFM?`T!K5V2g1k?fbX_Z$$5X+J4*jtY{0gpHv)H&?4T0vAs=^8AXb;+haH5{*ekoovB;p%cljhtvpP4(VB-taM7~qmNnlH*2(A6c)#(vlfyRNvTZtJGS_)21rXt+4OA(VnHh6jG0y3XXvEy$KGSx*i09YOX!NLs|oUQ)s5pH0?A_e{Juf9a9&0E4AToe-tiUkSU-KZiU8<n{Ctb?`QdzCuTGL>A5T9+(+vh-@zwj9J=MK&h1nGm1Z-+=?`6p@{V&BwZB`C=^|@fWkxcLF8msJLGF_AOOz(K^hw&h%uYaOUu+$@0H;5xECz#?T@oY?EWoH%#biK;wcRCW}x>8{X2re_KK(^w&#(P5uuPV7$BHS6Oi@k`C*7CvVN+9vs^0iXbJcNzi#7V|BLiZXax@Ng1pFnE@1=Hw2uuCSuzr`b)gy1ldJxzP*zYjFb{wch^&cPUG=)!WtA})b%lsKrPFAf($kLp#@C?w&JWvUZj&Vd#1M)x__dqBlC*V*^|S+p3TvMg1y+~0DLFCb;I>RE|D(EoADR@b&z}1Ph0daDR4hZUtpduJ&e}_rf{dw=d2AUVBTbbZ$^=4$Xbb!VH*zL5Eij^YlT7pG^<3RsGa41ROmbVcmgoRm@%+n2AAEG@CTz(70Gb}rTWx=ya9l%WE<pkSQ=1vc5>Kn>Xr35z!n1Ey{m?gDXnSUYo3`v^Y9Fn8y}_n7-p|QQ;UfpPWy%|mQ-mzE7;Zg%Y@0Dn<K%;y>cv7zg49?;r3n5|P>_52m52ZHCXCx&E3p$y<OboDyYVgZq~>{4XL;v|T9zJF)5Hy3wznR0&$U8URz$z*Mff6kBW4v*&0{<~(Wrj76?7~ax-0&z=y7D0x`m95JldHL62`<uYT%7b!j%89E;Wctt#AcOrQ0psks!ZK>xHQgE4;O~l!5paVuwUuVDZ{_9}*>i2`|3<ZiDo}E9J*WJ-DwCQ!Xb!4WWi(EQYm^_DWxhZ48J(x#`j7u%aMJ{20p~Q|%g;+AiEwx7b%gV+lNq=XZu+e3c^X7g^z{IA#=~o-PAY@TK+dg#E2@v1P#0rdFUG9A9q=gA7T`ivr~Mn_S|l{4ARrv#P;Z%K5aSRx@JIT8RCMD=)R=(|#pkJbF$=ud-NHA>SAk#UM(giAEPdGEhjIepR<8N)X3!AGq_M0wBI;Tsm?N?ehLa^yQ!s*(qoiGHA8iCKF&j>^!{iZtI``3ZZ>h@dRLJ;Y+Y_Grr;Aq6t@7Qbt+H+QYj_i{vX$4w(cOFc9>=HH5&!pPXqZ6~O$hnVX*3O)^@wZ!NDSrQntd%M=FGrQn&Vwqr(_X9-gVd*{Pfvq0yi6GKH1=3qOo4C@`frflpWNyQmuL}K+#Ul<RpV6X6A#~@b{M0b$(OFpQ<&`140<qYZUwpv!iAxUI+mjs-hG|k*9Ebz-P^ywQaxg3GiNaC>hA6N{<Q;-SU8Ot}RyU|4}w#=n!iwc$q38F@5zdTt)1kjM_R61SD@F{Q2u;2S2=4`%vwkUMIEJ0DrsHZ>^1t{BJIWW!<NNDpUYHXR>5R8NKLS3qzqIZ81g*hy*6Ib!|hP>D@B!i_Ye2D+%G-brX3o)ESaq8?5t@nj>unuzJ!w?sD=_tM{8z=X_LbROP(*68ZPSqcZQ`;Myms6sIIRP^$k)Nkd-iX3~3@Kv6h^kmJ)5n9Mm`Cwk-5($=DkD}ORKnw>qaP1c%}?1|P)dPhspr0GgPcex8KJg?u|StTq>&$C-jEpIc!Fft?U9WA+xGN<XiH8<k*LB*Wb#^V+WpKuiig3;EL|+A+$3~=Ek84vqmg<u%rQ(s6i-CiaOX)QREf~<7ojaBDVMKwU>UayJHK>>LfIsK^kLc}Xp}U_<SW6J?SCvrT|stOdbR0NjT;5gYBO}URf7gSz+khbDb>fGYCkWQ&9K?77s&=`kva1VGnsKhZ@C#2iJ4iDV!9=YGZHP30SN4C6dZ(i!+PU$_zuTTx061P%KiDE;#(>^ze$Xl@H_<h6M-(Rb+Bf<TBA5C)gFB7o_DL?IUGExP^)d+J>cMOwTJ{6^2Rl|U}<!iAf3=!f2rg!Nm0}+0ApBl-*`ZhXBBq{;+7D9YP5juQv*uu|HcqT9b&md4fQiduC0pq*|t$2E*KzO(MD{;BDnKuU!c5Uycz*oK0o?=-S{n0(E7ZI_zM9_kS9De>ns_DN7~ODAt&aMK=lOueZ)fj4rqzR|0zwAB;TUqx0c+okRhzlg(Dk}`rlx^7G=y^h#e)haMu%}XI3s>OkZuk|ErajDf&?UM+&a~W|7V#qyR407{?A3u``S-c2>Qs|L%l<{V0#(cChp`=Nw=E{h|Gqp&j~Vnc5a~9O@{=iMnP}u0$p*lAJWP=9T*lpZ3yFl?!E3+2-h*?EQbqnJ?gj^VJOzbS5@-JBLizDpf|F6I{rJLaX1r2b-scTa;ZlLoDS0&X5>zpp)HFkODGV&&BZ4SnjyQZE0VvH^m#&J)hQtEq9ais2gCmPFnf0oFl2+xW_hp*Ogem{`w2w3NHp5LnYmWwnbW5VjsAnN_{EoYwhey6RceJ!Q}tC=R8O)Bh^aOmp46|*kY!z7y2Ey!~)WruR|Pb@=eXRmX2y(OooTLA9r0*+V~u=iv=Knm4`14g0!HPK57t(5To@E7sj9jftYo!qZ6V*`>Vok85muQjW}Nx4mXzVZT#?V5!6kyf4-!H98!`K4*j2%)4P&-#Ul2xbPY~=^h1Huifq*yz{w{@1?cdS0pWA-)x3Am(u}BZyQdtQ4$gY?Bz22?PzsUAD9oSu&q7>cFd7PX#gHrmCnu+EkX4qKO4VqsrjjCwb<Pdi3af$c!Grk(UJ>gXAxKOn^eD#n?K)XNTloM~j*?>XA>cMbC&=$&tY9p|aPHo>yqI&8vroIkrk|6eKunR~|5XrV(*IbfbA(Ajo)j>uD0j>A?${DDNcx}@h;52BFh_auQi=e|9PYeaKZ6)1LZrNi7$o+rqqzfnmmR@JHmZlfSlh9YGdaneB99C?G$Bu?<g4U0GV2;nyTGzG3sE(RRIIKxtvc9$m8$)6G!3igCnW{#5jWWHnF<GFlo-E(u`%)N2e+P%#WmQ^fFiBAemjuxQ`r)(a<61a);HW>UeTbEDJ_HjWvqeyv>)45_3&mDP{Z|wowmSWG)k!aikU@+c#ZWhMmdYCNHDuVr&2xyD=JbUzr&tD!eZIeS|Wt{`NZ4dJXEh)94vuH8Th8z2db++8FsmX)dU3ATwx?v(s<3|+=Ssi`A8QKN7CV3Z2|O5-9ftx%^wrvL%!zn7c24dor^?1K6OCVcpj)}diexZE1%K>W^G~9C+XuT`~xlWr8y_xv)>Cu+5F)oE%1_<y(y5+{9;=J2D=O0jOukMlUN;=GT0vZG3^#lDG1^uGYG613p(g`N{x`ZK`tr1ZB_kt)mD_{$;`nJJ<Cu$vkt<gnPn>XKgHAp&s6B2)j{tg4s$E?|Ki{zpp$XWFgg$WbTj?GVWbZ=jS?@U)>$%hvS1AIn$`wpp7?Aq1k947l;B56?}U4E(m+?pL*tMHG{7nZJwVF?&H4}t&cX|PEGR|sT{)O^JkACLW>21@OEF~L90MEkP)N9tQ5I>`8?n}B3p#qNq0ngKz|m6d8Dm3J+}xmDBNMcWCGc~V#UGqobAbRb=ewS<`B2frKxr%-txwK<^0M#9sipDzgSOsANi_O`_;?(E>co4=;Z%-~I`U77eX8_P=v9mj-{M8(w55U5#*`Pn-a(dx7BTaRBH_#x&p<%5ACOnRws|y!S5Hv1GR{QG5Xm6Uq;P4103!hgB3Z$k2{2?#c3pB<)lEOIv+U?^dADgjz?-3EBdxrp%7BwN;fSQ4CC@4Y1mt(fWu&Le&6I8D(*irm-fj+yoxADKh*TK~<77x>pTjRMC=fu%@@vI6&2@c(#$3^i>2Q6<@^q(S{gwL$5m`bWr5m@9E^h}R5vX=vCRc3fgR$%TVg2XX7(US3l^~bL(cLyw^9@A7ZOK^XhA<4desY?y`%}FvTqTgrZFl~Y*-@{(kBj&^^HQ>`q*!)@ai(0^AL~;a_V{z`ZOFcb-;o4dr=7;V656zr(pO!Gq+dC4OUCQM6kTNlqFa}|rgkt5U3N0%l<MQG0s2zVDQMI#HwXdI4#f$`HRS&M%#Sp&t<C?vLc4YksSAxn#mqe<vKOi(8dRCsSDC&E`Nk;4U;A2Ru)J42SwvB%_xH&_eM+*<^-L`D$B)4@bsi)vMQ|hs`t@oqqa-!xJoI*Pi~EvKSF}Ire?%QSxc-PT_-$*4iI<)R#nin4msX|a#<l`3ue{Q2@j!sXFBMyQBY1q>jzqXm(DNohL>koq)317k%J%lMIG)`)49(4SP89xRzBT3m-I9Cz9?OFRc;MqGIIx4&rY=G^wOW-|G$Sr@FwHcdE!M5yf-mW)wQ~qQi<`s+w5w669Y<L*eKK}O1x{umTaZ)QNmL3m${DzJ65wI!?f=~Y_c=h~5gF3UN1H)oAiFK>H5Jqh$40w+{fVY@LbwQLQWybT%mzovB=200`bM{WTof<*qK<i`v!p&aKZ!;(L(x^n*`Tfsp=BahwRQG8#k5(7C1*=skuICC-=0hdb*1yn9@5S_P=o6Qvj4US;SuUv^KSO$XJ%~KBtX*fK~*BZna(je#eXcn4rdtdU!vrcZ+2Lfl%L^R=cb0HYq&&-P9C468L@^E5p=7SAvC+^^cylA;R*h(`pPPyAcu&Mt_m7e3+_}j#6-+^wSc&?;S?Ny|5apz%OO&Hv}yVU8YtFfctMxIpPwue^Uea{rNaTLe6_0GOL!MFDv7a9xnTF9WKB;iKzS%E>jID=&{}4#>!9HSy$`aKnVI0aAa5#4BpiUl*LW2I?gCjD#6<ol=nmf*1j`IdyfBAF{?`LnAxIeOn(g!A{}%=a&<w;<B3Ur;hNRX4O*iLUj$7vzak-H-<cYZl(#oZ0ynoys&U|FX-%R*|6+B(WKZ^z~%J|HKha}@K_aSgfhpNX1+{VAY%94Y^=F%v-tLl2hsy!Scgk+ks>rlX%&@c6?u5sYMkp-3JdiQO>n(jL*9GSPg7P`fw&buvrM6bLJYKUR(|6EZ*1r<cru1P#0hQ0uM+Duy-$?JJHssM_@j46(<Ky@R``uw#3st+&vPp*}Pmy&F#cULU=ko*=r?EJZhE>bF4PW!;Ydu46qp=hd>CUW3bS*l(1TM&3lW0|W89l?)XPZn(k)(Mw;Bd_F(!FPr?2)J1bx5uo{>2Dx~8d~SoQFprs5nLg!h`nI<Bgu9<Yxg1@z|doxjnpv6duFU&8Dpq8dC2yG3PVJzmM-hoKxG<#_97z6tQHa}rE|TW&}MAq^C;XxJ%>&v#P>Sy07aF$YS7HeQ8cryF%r|+AEwt%7kc`LT}k8wk(S!R1}8KF9CpM0GOn=8^F(vu_@!py+f8?AwN^4?DoK`DNGcyB%j7wXx%g3T9{wk{@O#>;MBXrpT-NfwiU+j1P%sVi)QgvrYdSWQ?->xPh%vN0j@tLo+!1jI>UkfOdp<dbv=$0~A2?Ql0$bWK14k!Wxnp9VOC<9<;Nx@HE&Ujxv|;L0dSi+(pt7`##U@>sazSrem|N{271A*V6ecDHfuG7bU}}VZ1Zjjf&O4v9;T4J=JFVZ7)8eb1!n8$YWf4t4ZMzTu@Qbx+;SmBt$n?&a&cvMT0u6ebFF}TYwshlmZHK<jb<t8%v=q9{Nk|SGcdE)(`EVeSNdd#+1w%D)0k!AbXRPOKL{{usaLrWN_?@jQ+h9(!DKRn!gz1e?H|^Gx6=!l;57an!7bdC$f|OH0g<GQ;{hWu>-Yk2ufnuH_JtyB6NM#>651H}a0Spd$L!_{>BgsC7xtvo0HJ<3z_gn>P)Kngdr1v>h-f2SF!<rA)2hJyZ*O}o|mz&2tDAT5sN8HKC0jy6}<F9sWfMUL=*l1M)2ZYXQ#sC8qwwPdKNp^kW=~Swwt75eWF0O}!a^(YHV}1KfZ8F@7$nohNhQ2Q&mE3(g3A9C`;^r%9O;XgFYOr^jMwr0z0r0<XT+=LXt$?f+DI5mv!)4527M6(~zn`A1XDT67rMt3&e|J7(sBNTf>KUrI15PxD9nkG_+4_{igD%h`;s$sCfIB$E2N)?mr^?}+=E6B-VL}#&LfI#lNeC^X&A=g;52z5qA4jh7*^-!D+X822G|QOyDa$b0nF}%aXRaVIv{!|B;Y~{p>FVgYmUc4emwbXCN$U-g%pvJPB6YqcWM0w`NN7*U0zmCu?IG$n7}{GpA2acmFgY^bMIo0~Z5@tPRtn|}4`!KM9Qu^!hIg2K7t42fc$hxMU+j6Qjr+eg#}MHV)pgx<ESlppax)l0uowf;XM9F0>Ppg-jretdIaXVLBrR$hkGW<RT95L3YbFeKYQSR<-w~BTnLZ^mQ(=T>(RZ+iu^(lj1;EUpJuByucx0l!ywg(91queSBa-{i0M-V67mq+LIysijBM_8_wvaj~308-VDBdTc1<77$_#TBizmx)a@1^2%@$KpXG^G~o`rRhVgNsp_jdU((6G7m*t|D=Kd3=bmt&t4+SJ*PUDf1pn%i@iAu}_y`rV6U){vVJ>#DebXYFC*Q@|{==KnQfB`v>9dE2lSYzun*wRy3q4$De%LL8hxHN~$awtQf;MV5lie;*RHq4qe3)F`OjP2$LZ6r_VsLj5<ZofTb@E3fP^eQ*F}_k}de*OY8v#D~<S%ZNyZRCN*gdL|n#U4V$RXWuk_bTi9<lMyAmo0U0n&5q0~+?*qUu%iMpy*_6MGvFc;S%WCN|q8KcrDHE=4E^ak>Jx!1Qj5k4(wA2R01GiIpwL8E-NcZ9WI!V+0Ha>RdNJ^EqnAQJ}@TqxeZn*KTEt#0If$HSOt}wP^Fp4Y`j+hyoQy1yR*#tXK-J2Rc27HOrJ~X<7lQe~;k4K<*UFOo*Bpu&zi4Cx?jy^dPACB##Tjz}>^ae3weq=5Mz=3n!(H=M49BivAPNzpU%_4&^+SdYGBC3_pJ8i}WKu8uH1IHnrvlT9(O^oOc#AfNde0>-M#rNYRU4eX-s3)!<9II;&3INUdl4go+O>PL`Egm4_Nr?Be5Pbr<0L8uDI1`)06+LyU)Ttc_N6>OZHr!Ul+Gat|2cqS^X_jXpIMAnH;x82+C$;Azw~QCUy39bY$uho7Moa-hrl?cP#Kl!#l~g2#N}b7Wil);ikw;`J1SOJ2Q%$o+Yq4djYhBR+zoS}XdiXTT_2jAq6PH}5gFFoJW8^viIaY*U+iU}Z>ftjP5NccIm7da|Vnzn(kPGA<aHKiU+O}!1U?IoOqoZL8$2XQ2`60A=UT(m`J{7k@2GuiJeCt<p<()q0rxqJ3FuvxD5M`+gYXxX+Y40_{?@zaw3U_5H#YgHCY5mA05rZkD9}AN7IBb@LjL)woRuLLKX;6CUVQdm&<$wdeAUX_aedo_Vro_&;V?(Dga>ZBP+)jqnFAGH6x+0^6>!jyKI6C*8V7#gRGD9J&!<t9$vn_Y7tJwHFcX;9K*z^vrHz#R>KO<dD91PR6!V4@FVag=10Q_WwjItt=!Vi=O$AVyl<!`mzeWnuuj@^bWE5rHn7Go6)HqUXwU~;0laSso?dmi|+(VU2HJHvd_;A>Ypm2aAOFg&KPh~JH%ol&0H<k!e3S6)-N!w{DL^|Z31nue;&l2gN#ZwiK1qaoa~KGV6aZCfi|OAOTU>i_7Z>UE@Fdc;oBUcWz`v@xuaMW@&FO8A}aXa(e<*f_<Z@1~pr>!xQJyh6Hfp&^!PCK|o;FR9Z(o!12A%1VX;f$TT619V7QI@(@3c``k=PIKU&bbittzI-YPvoy@_<0uS_I*)dnF1R8V!{B1hRUQ7cB8_6OQAV+pC7WbMiT8t8M$!#na?f=9`ZHz(v26rI(LA~+A1Imw)K^SzdcOf^;!QFI7CP+j{n9H=UWWK&U}sqniJ3%DUghOftemaGM-co72x}RiQ`O0T42}uUP$R$a!w_J;oERiri+dJ!b`;5)1M5&@O|KAiSXUSTR8aU@VEYUN^Gu(k1D+8h2}lLGBFZ{zfuKgKUEUrOZifVWo$Tah?yWCbN!v2NV9T0O6F$jVx}o?p;Md_eGIj#mL9n6=XJ)JkW|8+|N5Xq<tNv-2Pskt@3l%MH@u;;k<x18!J>Y%)@?x|O$=ZN$3VL03jY;xz9iLh<SR>Ko81L{fV;IrMN6N<AAwQPTkab0NKU=eK0wsO7%eJ(OUB(O~0%ppLXH_~XQ#389kmdQe6`%QBwL|e;WiI(P{Jt?tO^ooVrU%<j-@G?%?=zbyTQIoSYcvTX4f|w;u`N2g<kgJ6d(u?i+R^6SvFTDRusj?*&iI1OZPQcjGqR?dgCtJl8k0*u*7)ym^f+ASY|{0O(0$3*;mB1HcgP6i14rs^&0;yDmCk*-Zr(^qBwpXxs&JG${^Hp#l^ItHLjYeZ1~H?LLR|Ir4$qb$SPH${fW#$B51wl}a5#ZWD;C@OH%!0K!7|E5lr5}a0Ue*6Y^I1(r+mM?&w;Nef1j4-4_+vpkD-6zpM)2x1+wF^h((^Lp_f{IrTP6GliV2e=MPcd_E)?G{*1YMNzjYhN`s$uCW1O0u$OfN)rm}$V_@tM1u%HD5dtFHijqe?I=L{=NC^R%jhYoG2;qX?ncV(|uYujlQ7$IcOG~MSkIj6AtT-S&5<RH-b~|NLV++J-Xif%Z;gst{KVh}7vLjwe`@vDGX|A;*bj?;#zHL?H5LCf+t}G5Px39KSw^Sz5hjGaY_Y=DUrXSx-=u?jkX158jyzEZYKPXm3tq7du{q7Y}UyGgbdiS4y6?d6z?0l^wGg8hU%SoX*vh{U0UqL#hsvPA*k4)$z*YEc7297|)iB+0_DmgohSjuNIq1z7`O|NwPtg6&T+m*FZiF-+UtvD#`Id>DuoHhiKt}0~3$#Nn7K5paL$;jHs7B$E+vr$(#kX`u%yz5DO7JTQL$BZ>u#Rl<baz5bYA*|!4-gj7c=7m6Pv&1E%fET)}3M-5{=qWhR7?wxhufhjqTqhnBMA^eagi0Kq1&{VpYZ*?{#l!B5uRd@kLZ~_5{qyx3P7lI=$z1$bmT+WHfzDAo8qj<!<*?7P-b0K499~!OE7fKXL28L~T;86n)W72a;N*;-1i6MuXj?&15V`uTzQJM7qX#RlL(f>BpSnfM$t>;N7SIdf>j|!nB7mxC03b}jZ9U(vW72^1>eZ1sqZQ(Vs?^N(!yt^p6AS+qbqC{SJFh&_u-O1ol=-1pp!w&c0p1QpgF?em{QE+9z)62ao(Z&I&&Ba<n+4lJ5iQSBYjJvhev}3Cv9pe0;8~HTNy~;izjvOX&U2>jQa07IBPjYUU}!22k5Vrf{1?@M^grG!Ca8jGl1xR>JCL%qMJE;O-am*#Fm-6ealcOM5yz<?>VQK0^=AST9(5OaXQNhHb`6L$K0zT!aH<dYQ=7Crqrqm>D6)3GHCa6uvpD%y6n<sS0yGS%Cj;Rs>&8nZf@sA#KDX$qQ#Em7j{>$l@ZnDYO7zN2Si>e6ua<TLQP^i^A5R7b@+>@gzKuO5r~w(t()eK1L(2Np;-~9Vy)3YhA^e6wbF0~!d9`hG$b<5(!ooANZD3F)+vEctB%elMkl(;eSu9Yk2;CgveM6%=!w@=RC7a>F52T3&dd(rZ%nRnc(lAI~0)Xk03NYgkFIUG%B*!wDG+SS#BNrZ()+$SpvUT3?M(zbRk0sEG6d43JG6z$Am0?+wYDF)qsMu%Ag_14K43W~)WgY=~FPEV}9=9GfIR7f_UKyXA%EJoakQ@>Z$fPa;6NPjTX7Pi88yIE1IQVr@20H8oR+NYO7`Cu#{iCb0=bki<%2O5<8ke5^;+O%iz4t)&L^PupN1<MbM=HD$B?1}!b>7<=N_I3YjWtT7@HGpijBf^X$T)Nxh-Se6eeSlXN*#Gr%{~FSk*U4^V&$xX*V@>(KrGt@kCxxxu)pm*;LOD1&HYnvh*1SRTh#&9H)KHlQ~LuW%nS6}c=162JQMi7oJoV!1@#|HZIj-UgKrNn==INNW+rLc1-9tz)klG*6tbOrNK4d#xZgSRLC~@yYiw*%iHDo_EiU!;g;@u`f{@MDQL@ugo{85}JDcQS9~Y9A0!N0^IJ=%~3>Ef%elo>+ysgJVO~ySjqb4I)a7s9NCgj9w<|=Dh1qX|!tnJD)^|i>M)-2yCeXyU~)?y|DtYc4N!$SHhY-U3_HOnK<VguM`dLzdAFb@lxgn`TX0r?uKDZ3utD!GK!X<D&&tCfH*+S8WAnOHn+1opO2tiJ@B@3RuPK!OR#H}I|*i}AGZTNg@_PaE&DflDSp%%|6Cd|}=dQMV`==c3_JmA9e3b^_Zcpsw0h(%m5cUI>W48Lzkzn?;R%H}^usK+_0-uVniqj<#3HCb-cR?b|gXKG@U_J^j}uNALV0=OIT&in0O8AA-&kFFj~>I<iY%#VwulG~5eA!lsPv`MYO~j@n|0*hQK9V5B*T^9AV|7{pf*<8y~E;MWJ8Du%kOfT~W^uk%4Kdk45!lLBx`CY^05u|cdI<%M7T5|wr^l9;FiW2a7UU&kO9Zd4uqy2a-{X9r^{s<60Q8!cRxsBtdNoj)3hOya=h%h!Hxbucf-$)%c5b0oSWi;`tlMN>ici?=K72+Ces21@PG&(C!R0&@*Sh!*WYi3Dg-;O#*jjUem2cP}Z}@!79(WW3|cOjWcSE~%=3YHEdK#j*D?vJdtQUmz;0E`xUIy!GQ;W#2|5Co(S;*SV(OZj@>v`dmK%UPcSs_I{nz&gS#MwY#?TJ-<@=<&3A;%vaRAtwg-LGPr<?5S1(m^?x7B2gi2V*bce|s0<0Qd8NXU#Y{if{2{h6VM&Gd9JPu1dX?f)tGO44R>h6Dld3MGD(5J>Q=2#hso7LE<EH(5Z$nh!ZMX}jV>a;B7^Vi&h`Bv!WF1+~^2EtW2C%B&2FOChH*GB)=V-XpQ8bn#qDux4Gg@+eQ(G6OwCd{jMyhh*Zl-NT{K@N*>Zom+bYx-*mB<^9q_0*e93GH-%Ii?ds#CF5ZD1LFjcX1O_UouS`?T$dq>)AT!eaRVN07|&uGCo`xR{87B!=4ri2EKxM@>PX(^XDab#cgKM!tOu#Aclc{K9BI+PD4d8ir`nfxj*_m&eJ!+d|pE44qiSZ$5wg&z>A-KILJI3?~G<q;}m<5dW7xP_{$(JwJuQ^3hIHTijapbP4=c9mdMl2Cv$3KI!iOn8!5^Ld)na5;^P66li8Bd4E!o;g&&F%Zkim1+_MKX^Mts$^9$}t>ld5QtWXi?duU1tfel>QOR8DPIe#|WGkb@%-Sn1$)m=PZ_+JAwLX*mm>469EjgI<-@z;2B&lDr1S6V2Frb7ipW@&{3u2N1qcGrWnTfW<1NH2}x?AG=YwOZf&XEIX=}9M^eS~<A!(bm&dyrbc{8Bo+D4gY2?&JIa6s!C&Itf{DxX|3Fo`T};<nVq&*X63pN@c{Rk0z1?zDFP&<CdW4%OBAL2%xbnC&-eeQvu<@2$KTiJbbZjKW>VK!T$abVv`ibX^l;ZyzZ3@^PVenfJZVt<-J-U*T*n#N^^fmv<IG?psxj?TTjE{_<EL>W+(m%SB!V@e4n~)kp!6oxLK(4;xQf%$u#teFVnR}HWD+=;pB~eRq+_je(hWWM5|5XOpj<qkX{ir4g|_}(rf;6z6q@co1I(^$!9u6I6(JDu+0l?B{ao}smMi?KQ-6QH?;tW=59aVn2t~Xu0_4m<YyB}&FMS|s<}C*QdyhA<Kia63w&9~yK`n_Npyhhu^aB>Srd_Rf`fD7UV`d3#2tiSK>&;*k9`Ff3ILYVQ62lP-`<(wKsI7iJ{LJWRf`fAO8BoJH<)mGd0s*mS(bp2I$cTCPPf{X?%t07UPejSfQ>3AN?j6*)!N$zojnM0v1+GL>-8o8=sDUpB4&Q`rEKC$EVanz2$n*1a?2vFyfZYt^eOAp_sSaT*z{z4{cv^&)MtlVyXP~tmzQ~$dE+rPeY3p5^N<0K<N8}};;=STPy&KFzFv52&cQxVqBgBpCW98@XxDhAji_B*Oj1&+A_GL;m&8CENeEi1<E&dZvINw0Hl7Lw(PpH=ZRYf^>s)Le)dRK;2_a?EmE+{!-Txo}*&E+=V&AXcLE5zk^+P1z)>}eIjw$KJv8a5m&H*C{8?o(CmkU#L2E-8Ou+Yn)DApBxZY=8eU?tA64>y;AT=uopCoTd{Ds;ItBAw~bAaI&zIIO`7{3Sm&7s|C(=zmFwSLY8Hp_I!2Z<`^M&pz-I9Uv#>DBh;MpA|DCRy4(+11%sEUok0BQ7{(5@s-wcQo18x*!^7cRc3V)xq^$?Rr@NB4BupBx||36Z`)-Z)OEdZyzM5Dy=(V|q;N?p5bJd|mtg%riMPEq6*Zg+4~L=OvgVVfDd};TG#(UIrtPl*Nvs|UR!ax^-$yySQBu5yaB0ijTav#gQ8!1r>E<h<eOyyL7H3ur+^K8Yk82DfhDgp@0DmyYPby-0%2@~apUv9~6@+?%nXa)isTb@d4Fn00`!BDl*Sn<kyIL>8XT;#ltw*xxeKEjIHiH>RG0v=&pk78yqqQZGi7Y}Fmt~}RjLt2$n$DG=1+LOq(MV;McuWvsX?2M%Vs?w=y(YX)khgWn3H|++Q43p`7>yMfWp(N0_2q3;KM8M!Mn0b~ajRW?qwBSzM?7pR;?aY##Cnb4H80}YDbh=jTV0QKU8&K8Zh`z@MxZNKa$<2yt$T`s>H8%E&sGKag{Yr;@oOn4KVts+PIYY`E_}YUdsr&eg|*MB$PFQYkwu(=@B1#b$CO?9_c>*wHNG!xPy|DIlZBT#u|xpOn`#MQ3KX1tMEX?SdNz2>cEluL?$SM^JfqjE6GMuapIg9IR@=y9_|`lxf=1X5xugP`x=#e!@WC$#i}bthE-W?+2x3A<0#ZXNTc9`M#zJLmQN?dm0=gZ_Gr=6EwAgUAGwIVo@|+;zL_}neuQrBGRE}>0UMBYEM^k~P`-PD(U0B}XDZEDzK|6b7FncZ7Rl-Yn^l{*NqvLQKi^-iruGG%*{HxfdU&*(>)i7Nv#JTF|w^{aNt$@nXRL*vp%xTq|soo|45s@x-Yf`Z_UOHoMZQ0ghys@B~c-uaW<Lu%l%RzC3(|~KNb?l(ALpLb??#k%{P6!Q_^c#=0Y<z5F<d3C2(2Zz!pdsS7Y5-0Bygis{c~93?V_^J$o0g~h=>_(Y_Y2S!@@UB4VoDj6U?yc_HVuLzHb6w}d`a|-L>Q%>vUpYVRCW7wh&T+REf^;Gqe;Z$_=fhOT(tg9Cznd<6v#W?g1jq|_+B_~LqnPJjG)wPpI<D_(!l`aX;h(y#e2>6uwu6rn4Q)KljaEMF=PjJ{K>GNnakVIL$z#xYL}#A9G3~yeSk431I;>JLQ_f64hM$a(8j!&)=cc83sxp2lDPC#u;;Bf|FuCmCXnwC2$hD5;WYyGaa;ggQLKH@0cHYz^eOQ`QKULUQ3$#|8cPD5yBVxFrH9HKJnuGsR!}OT;1QYw%(~seA?2h`W&7g1C+EI%_@LSNOm?Q`;{Kigb++|s1DOru<87|PEe8N_Q(SX7icm%w4hL|tcYgM|0I}zS`OT5K_-0UO74SR%#}yN}G#Tz7wE@8V(=_g;*=F>Nu=;3kTJDB7U~$%k_R+_CR0V!+%0;Vk_QGJjbyQn_YC^}mU;wX8deAk<FDim-#JOpXDu1*nXyeW1QQX*u?dp@L4c14n4V3|(M69lWkfDYlkbZ&bM1QyFN@@H4d^3EcrX6`NoG1&hKd+^RFaR>B|NdH`D%*!+n}VxLz_L77bB=cj$T;N37U@&v5Axm<wC{pUGeZ1}s;<6-h2iWkO&});LKR`bxBbPlU>|;h?Hhd}l9~UZu)dI4(qea=fYwp<$zi9MyH;YNf|l?`M?zW%&p&_)znb8VbyG@GaCLehUc||R%j_l&!2!xzgDpCcFMf_X5)&S9ZOfoFDX)w{^(TNHbC33CVekV;G+nM(GOs&H)4)lwe3j&W;(E5j(}23^VL-L83MI1Tz#=S6H~S|N(n{f^jnt?I3HNr58Y<n$4dbP32|lxPRy(L3Sc;B6F7CUo0{Iq4Qg>8i?<|V6m^3=_CDkc1P=8k7L`$x7@rqAR^`QFE7+E!FZsApduUY57Mttku(N3mPl7V2GbI6EHGQR>Y=^>T{O{K_Ub+vP;Re@|HIc_T|4aA2jL5OYY*=WV<BRbH@;5wB;dT`EJW2|=BPFWZkE1CQpjbHrry)@GTpV`aiH~}Z#p9oY;mR#V{Cr}IbD|R$%Gc=siQ_miT8RXprTY0C+UYz=BJZ-tqFt{Q^7XH)ioU6FfX0Jx&I^6zgwKqLmHt$M3Y{TL6=u}@1d&;5bjwES7I|#)kwFdul7e$GpWv2!9MjwMFN+}dQ^H-CEpXUn6x0nfopIHj>;$Nv(eL8)t$T1bWFSD6mMJRRw+m@DaQdR-l-Jlr#Ft8(d*u*e>;HCziNuFSZrx7S=4ARlDd}8)$RniHFINw2Dq+hB@H5P3do-5QFye-UV3XMcwPAVg2#0E#qhVagINQkWrG0%nS49R5?GAtF*SUyag_#EPv9HyfsfL!T69yp}X+8_`jN7RHp5!_8ERh{YkZ7XRja;t{XZi1tU#>yU%i}O_3h}G<q{vpP~fP_wP2~738+bZbrGR<7eEYKwhAp#mMhf*_J=|-V0{Fg8j<(^TNDdF!qbjr+$kfD%~3Kw)m0L65BgQ`7&HW0cI|KnAu*ecV19Dd;IuDkxM(u7V@JcCjk{7@)VM6GS#kl=#?jUq#`L`Mb1t*C?{2^R~)e|$E9##{`FW>CJT(cJ-B%(T}TbRl--h5$y)Z3ZeGd<qJs+M_ne?}x&HCX+jjT#^uHcfEIi@n7JyD<}NUPJeS?)^MSne~3`UE?CYjA~qJ1j`6sDkCcpm?v5v1ZhV3{rnr4yU#TTc+jx4@#0S^eA<I}zwd%g~(3FXy@u0uMS7hxG8W0o=|DJ24p%Hw$d<d8gplZuo2wj?;W>cP7F;00c^KM8kzWS0x$~@A;{)J(J4=sYy?BR*FIQj-4QpVpjy}~dM)Q?nZ=sizlSrws?MfIT_5>j$7d3cY#e;VO{jOrLXl$=%8i-WV23zAg*6tbb4Za{^=5=w60>jeA#^&IqY!qt}ET)_8<<0#X?wako0FzV#m|FmI{$N4m!*<$D0XI<5qn#<{9^f8jl#?b7GKZ5f+|5v<I<&#OIhXYlNwwH>RT-id>H+`@dBzCuF(#VQb2|E+Y%noFzkjpeWS{MKSB9}}4NpP#o2VlT$ZP8_WTn70k_L&EeA$*cjryemlNQdZj@b!>fo<{5pnn<D`$G#Z&6i4^<AY_#e{InkSPi~hwT%IVJrP^RNfq|L2VllFp7l3%`N<DVXL;6>xM-(EWgnyd4O4p$ICb{O`vBg@wFU`k!IWq1c!=DbQqCo+lMtgh<tZ7C77{qVF(W*=h84QEXsn4gy%t7oDxZ1*UmVXSKe4zly!WHDvz6F6(!FUAYlYb_NS`K&`7H7{LXZ+r4J*cioXeH^Fkve?+yG|~wxNuzMlQ0eKJ5exlSgpmJRQ=S-j+N9H2=jeudV5T2#?z!!+$6>|kAgop6ykm~Y$nyV1Rr}vl;w*;`~ylte%#=SbqtEq{;W$x)_89wM$jt<`C-Q}OZ7wK(!mq?(cF0?gyU;|`?NRyhnMedPW0k$S#5hT&}5RtZ`AF)4MY%|wO9(UaW*c#cSl2&<N!T8&xOLMy#HNA1j>2__6yBKKq4c(S%9{yGlFhoa7LPNq}oO%Y0>kfd4c%x?XlUXp_Za_hZ@+4hxY<EkG2cyA33GyAH<s}Ae<PY;vkA#eKO5e{H#stDFqG9-vZPmIBn4SON8t^skx}YdPIm;ZK()c6KKeOjT@zUP4-DdW0aC^>Bk!($q)n63XyW~^4q<)<9pklnINE?w|Uy3;5xIFh#BPEtK7~rM3S8u7^p~^BP1zwVkt=~z$OW<KxVjChVq3RCm@z-v~Ie>5b%XPk<yxSI8umzg(MV<T%42nLg`oHoVk8|)yVedWW(=Ev2!!6wK*Au@ZLmm<P$zWEni^%VfqG=%t;a>cWN5I!ema`x(4YCq`8>@8=V>w<HM2v4L*G658>-x@9DvSWzesOE{+&rAIPaVA74Jo?lYkHs5J?RH`>7SpdPBXk@H;&ak8)I!KZ1_F>=n*A~Pmv5H<z=*~HrOvPKjTDYQc3&qS=8^H6|GVGrKbA+#MA&@zUwSjD!e9%Y!H7<gtR#izYj>eHj7MA)yn+K_|Yj7>aQj7$_Y<*dNg9xhz5g0RfexT*oUIH?3TRjS9$V@xE*MkAC6&R_I))K8XS^weGhjwhIOf&dDt#>2#)eozc4{zwH>E;AY)f6-e38d1pBTAjx<i9`(>JsE*D0v!MUm*~l#Zr}m@lyDY0(|80hWoD=^ptJPH{~FWG<Y73KSFgCRLVsCLb?ZG&3}VpA62i!m(heoiBIDn=N6*DLI-ug5|02q#XPVSPmh>fXc8dT=`LLu2&oBhme#H;89Pz>^P60Cyqq{BbWv9g<G~9i>kb~6HFjQYWe9}r*zE&XRT1lB46hp@F7nXc1h=EGxV<@$o1>(g)7lF7;N<gV5qyJN}kUt7!j*Vk%38o;~E8}1rsfmJT%7Opzts1>!6HPY@3_`;+C!3=@YZUqcno7_Ejxx~_Ux6sc0fAyC#Ru^n)6Wbx?Wwhq@!rKc&(hAtMr0%f7p+kP-F1}N#dA@lB4v#RO9J0c^m<+bZ?Mt2S@2Pg(z;oY-i-R2LQoEYFu{@r{@&z3lTT9V0<^)vr0t$iVyHb)5;T-jc1f)nL=%Y*jar(6O>CA^WPlTdJ~lNK$}g5NZJ81Xk6}zZ`k7d}GsVoxmYN7~8*YA*2C*RRCm&=?!WG^~4yU=nqe?yn?tf6x?qb*g2gX>zC0t0xuwHz!%surgZ`r4ClZLdKpRlC;*fw=k@Ou?M5in1yh^@4^jHQBoWs|DCWiekepd#+XBTH0_o^58d=Vm~_=F|JH$gNWPe@;Ogb(arLpoF*|G%uRTNi!a)z5>o9@)#LlU8b6t;3MI*50McKi9BS#45Ol6GRz36eVAxT*m3EAjJ^o;d=U*~9$Q)(=b-Kt2~r<Zt9eu*G}0WlF%di;CSrj~3+o`b<sO&oF@rixGgA#@&6Hl1{-7(e&wWGoUxmmL3o35?yc9Z&`3+~d6w>U*42^=#)JFP@oyG6EW7eVDCRPLevHhi(Ct|XM#hp)snoik@t($3QHn#Fl#r{oVZZp*4lHyAM*oNZK#ZwTM5o=f`4#+7b9<D#~_(9rOPHb}qbPu>gNb8G#rWlCvqUU)Rv>{_8BvJ**3s3>NzYI?#l2=jzknyw@WHS!SFN<p*;uFW+jbYxBQ`*qHU&cdf<{gYFzp9ino}I7WBGf32el45z8HX=Bd<UB19?W37@ld9zIwc~HcQeztTk_7BfeEx(RFvS&6+bW2c(dSWyy=%kwXNBUf=|;s5SXI_ESnyavuKV264ID2^4H%y(QNf5TwQXDDTXm8A3DcQ5bzofvtmfGkVS1$xA@G)q^TQ7bUX>l>N3M0R|tN5vUL8GSh%9uHH*R`RByVQuONZxLbWZJFEqopoWhM>0yp?(QLjPOXbqiV=UtGa2Jg3oBB`vrM?S6{$qF{LpM`+3yo1vk53-U5hd+cW7LOz%V1IO=gycTt%X-<d+GuvV(~$9hZ#97v%IvRIdAld^+L9e?6%K~{2)zIDtuPOvUL`APr!M?Mr<B+k5=Do-BRs1>{Dwv)(<D3}gPSG*(H|d+y*y<Rs*+86Dbd1qxRU&7RN4Xy8v>c%B`uP<3_-4+*$;nF=t&(Cym^X1d~Nq<UFx1fat#mx!?fTjB3@6f9hiL^<z-I=?J;IDofUW+C%o5u?oBXD%xeF;h^C^u*p>=5={wb_+ZqgTP$PY0@mNjq%*rdU<F4e$NLQ<EPGmqXP!7tG<R|v6F_BhV66A2))@{Hsnlrrww0F*>exi8y&|)Xsdt!?cn&jb}lt``_-jE4=^p)!-ptYCpp*RMfJ6nLrNbuCN);s`;pWktzU+d=7W*ccHoLd|9;EVpFLKK!e%hDWa&gfjFZHLKa;oBJ2P4p!&ew?eY76N@z!(hEQ%Kkv#FF+*4VWk{fHlVOqfbdmO2243ZO?yzajJJHHL3$%9NS-G_8dQeefkIQtn_knjEmWL&wokw@zI-JJ;!}pcKKvJVR0*H3K4rUQm5m2fS_v}vWmv)lOH!h7BsLbsXQ4Q2|E3_sgGb0Pp-z|*hJYb2QJ(J*#w1{;k@_*_OeOJ^mpx&8{wu(elG;jnFfg(hV2~D|8`750*M>JwE<qm$V}2^o)jw7vo$yCEL)gq)ur%vtfe04r1yfGiqz6F6C@BCoM<*-x3OWRFz$sK~IPLZw6Rv4M@6^533$}w=hrSHFkY*?pA`$5!+FiD7daJV9QEfR2YTX$uRI->Pd0CCCF`W2F^}ElEVNKJ%w=3{O2ynm;mUW%~(CaVZ1Lr6KVCe()N)IH1N#T<zP>7PB#AMT~$cJt`NW@GSpEo{CMVT(Ncf)~22YChz@8l|@Aqs$omsn7lNm!)Ij}w6|xFzAVZVg`0k^#6xD9u<!JkBR?kfvO6cmHX5G<$J>6N$+^!Xbcc9sdk68>iB0kHiLNaV@Jr@Hu-fxM(ol`Ol)JJ@78>v>YRJwhg4HKoNt&M2@gf0ofy;{CdEFHc#<KZRQY9z`29qq5?!$_L(=ZsMeVOT+WrZW?0~X{u1F$a4R)-?N840c+_!+pcItf`XIgm4zTo^cKi(#f#xFaj0SxdZyW`iS0Wv>sJbH4$nHT&(H;8XY#7+X4d2~OiXO1TcrOM)1vMo#4Y9A4qZ$rIF)6tST(pbF{p7SFl0{C~OR2ZeB2er0M{VfPd47Dl1JG=Z6M!6ij<;aurSFo0+g%&KjLCxcR&vd6Xk*<NC!n?+>q0(ipf##Kl)zJ2G|xnKwS($u`KYJH+;IJKX2iy)-*TQ*_9y8$wRH*@>4lX|WQ1ELmk@G|=8=zkA{^ia&MTQ$x%wJ1eh{7KmSF-;Of(1?!W=G=SKv(QNmP#iuFEkLFHpq8v>xx5Z)p_JO?E(DW#ilA-!}_8{ri&S7Xtg`I&BGS+xu@|zBGGkn6KS)5qp&S^`G)0V}rTM2;=0Ev`2#rz7pzP=m2L{$^B8rJ=!IW@HiK;7Y{{JIZqaTLISz!;N#nLBjQi@_E#JQ_&5<uNEW(0(8CJs1W{{ZCqgIw&0mEhY``%rj92D$(>uGjlJ(UK4>+`0&K=31$-4QO>YJ;7JnD{H?IPAtk$Q-Tv}&`g3s)6|l*0%}p_BezRgt(JPbY8|*4!HDwT^2a@fse-zK2nQA<7?=EouR&O)*l;##i2h-(A47^Y{^$mw<>9TINzM(-4;1Jpk8v(Q&1r)(l7Y2?=NJv!GA%n&w0?@{TQW$~2q~KQHaa^Dl)EVtZzILA?H6a~stYe3<LE9u%hlB#E7gT+rV=<R%wOh8sZD-f9#D28&?l7Hv|Ox<-QWVt1t59NDJ*VE!R~1)bc@j3!`m>E@Xz$JXQU9xAoj6Q2?#6l0i3Nz9~q0Fzr}Jt~T*MM_+SO^?cHKO`-Tqa-<;q{zA{tF#pKK@fBTo7f%VQm+{$ti&dfJ?E%d^1Vq047?DknMUT!MGq=xSUG~U5xfes01efGDUNV+2&TuhQhDs8T=WSyTkX9wM%i6s+vgDT;K~?<;3A*@NP2LG`+(`D$U-O=`AFe1-3V@|9tB&j3@<wflbU^PG(oVM33hSDTV&WmQwz7ia!QcWNZ9}v*=!Ep>@Q6w9H~GYA<x(qw-g62zBqMV3Vj<HCVxzE5ss{T7}XuC9i;X}su7C~MC0TxI8+?E3^)t8m1{zzz=8`|&Nh^cN6hQd*>!jjC?bj^^AKg$lqgRC6LdJSfX;d&NmoEie<}=Tq68oU(wp_JO<aS85yzo#iKwmVGJUY$%4{M_xQ0|-@!TfmyQJG8qW2D&Vw{PPkk9@P5A!;0H9q;igXD=(QXuURb#J!*O$|hAxitRih#%rZ_ZuK$ViJOHV|${o-Kd~B!uFONB2h3R>KgJ;Hp_$o4*+Ww&v`b(!q$Q2=HF+-vV165Y5c(`lG_aaRufjUrq?uJE48=6xwn1Od@lt%t7txApQnL-y#S*;A69G<6;=Sg?xqsUPiCf@3vc_L8bME;+X&^aE(Tt9&8&iZ6@8cRWzj}^?>sgcPFs#Ntc0KdAvKET8d)HU4@;3H6~{f=QB46mUIA~~c_T~I;es<8E)W~eU!%lRgALsXkFLr_n6j?FeOveNo#>^k%)u%Zz!EY1q#6-Dai=J1-QyZpWA41RIUC)bcxxBV1m$3XQ*vK_Y4s1SOG%a=jox)J==y5tO_?bmfo*+r?@L%#N%aGgc!(ntg*_uHpf%-S{$1O)OTWg-Q<j$x4H>fiVUcjB9k`$My)}ETqm8A?7M?6N$bemwDk0PX?93K)Fov%2W9sYBfhs%3o-^ml&DWR_p=?ZQ2X11ZdQ1||32wn^h4A|9(RtK?wOrU-Mm{CSpRJH3dZ)Q2r+*MT&|-9Kb`gD?hQ%8Q=Ufa+F;;vnc^de&+k_Yjt(jNsE+`n7Z+LoarQ#xQ&x*_2O5*<C`9F2MAOO&k+`ZK*RK0^j5-%5`6r)OE^@vYyo=dgKUWhRCsN_etZXD9DI9Bt2>)*@_LSP;3C#!C5R3dqGCnu~FfZPX>by-lMQ<V%y?u^0g!IV2liJU}*QCa1?WO*CU$Xd;;DLhx%4x(KVgSrVvJ`LtzY(8!b7NrgC4BB-K3LIs-)bevKV}Qgz?Xjdpndeq^9+WxXMw{4mcCnKfk_}9*`QH44d@Oxrn2VPqA8ubCuv?s?`h9(Ll*>f!@gy^Erg(%Zd7e8))R=O-VyFYj^oE4?!3U*`^bGWM`!Ro!aeid@&KzpRon>F(0@jJapS@Q$!&I^1bVl2H1!!LC6gd(X3RHIkE1oP*@+Oae@Ceo?HN4(|_ZQwLK*&XOFd!*i!SW#-4D#Xmn}WemNki8f2+D+o5}B$pMjSSQfaF_@B}uYrw1~44s9inS1q!>{YU>8uh^1|cAR|RAXoV=i*(H^MD6ksG0hL9+usElys0%O#|8r_jaqn|1(z-TUQpf%mf6+p*DTq@qf<O!sL$i5-7O;ZAF1(dFDkkfeB6U^-FJ20#YiKm$ej5UzKX5p@6eG|bhksO5Dl%XP0+YfF*{qiyr1B!*Ln5iOkS6<TUq3UH)%Aid;kA3(+p;5D3qzXXZqL<-;(SW^?GXGG5SQ^-j>}~j$>T1R;s%CM<&dh=1BjIcamdmVS{40AwFd;PR>@mRN(RFav{IVZPsGXO0+AfAlHE|_rR{Yf4SvNgi2&p~gbZlcEeGEt1u7W{#kFh|id9~jf-v2dt6#6b?|FbOkucw2kF~>kb~$$`NzAEJgOWSOtPsm!PYMm3IHZpfR5JL%Qz&|)cx0NJ1-1<?zlcJg9RnXnq>GMkoI-YNHErv|)|({y=C&>Cwwf6v<MrBLe%F3m0Dki5C}4TbvDX?zwYxRvcxRLaXjFnsQFgc_W|-{skeLd<m{$ixI{dDCA2hPZn5E6CI?|h^n{!R%u?&QiB0aucI{+LIhK2mZMfd^9i0;1YO*e9W(n0+8>!WGkU`Aur{Ts4Tg$kpiPOuJDqX%kOEb9(F<zDUvbws;QJPWL6NxNnU2_fp@8o>oEu@6f$L+D^=?lGIH6arcBo_`bP5aAe>uDA}yQ6#o1jAe#cn_qDeBu=u}PFO^?Dju<Fy;EQ2f6FgbO$82tO@RY5!ya=4@~p2OAap5Wzz(XCV0xqVWRmTW$%3MJ>*<jD_}`l<*hxMBU^Xtilu2{YGC*bw1Q9UePyVGIiOxQp$>J?~LzV>%yn7lf>`o%;Av3zJL0^PJ5ODa+R4R#Dpz@ufJxJM9YZk`0P-L=1Lg7CX*cL&CoVXIAfFvjO=uu8=A9G?QXI&@g`*bA|7<m)%Yjii!OheXsprI>{bf08IMo6~W6vQUq>YRY^Ej~;neaOhKc2q(Hmm-3Sy<2f5DY{X|x`Z@cNVIZ(rlk*|hU83X;4D*0CzN8ko=8!0MQ?=}NK{cuZr;rRiAU@|sQ;*n*F|2+BMz!PXXpzo>bfbHMX7^Nfao}eJ=A2x*qE>J*ntr^Kn(%qR(xPB9?jIPZcKk+7J&44G<PdnM%45YWZei6{FK%Q*DZ-;uz-@>fl8bAG#Lv4>a#SdPt@n`pRXAXHw_ll`6P2Sbq^#Bw=*>QUFfg{G(yK(USLODAWK-N%qm~xe}E!qwh`o~NA=tJ$MKdKS$Zc0x$6*Z2Y#GnB`Gp8=C!@;WHV{Py5b8<CA{`$QHi=+CLEQi1bUA+RKZTK;(uSIRpEYZo_lZf+4w~Wi+lEV7iD`(YjA*7YhFlC<(AOg**(f6Expcx5MW@E9bj=XPuOWu-;oDA8-`d1cz#W>FvS?9%+((MlfNr0Gj3XDO5Ql>cL(+EvG|T;J54y$6jvEG=T00rEv>MJtPZvdg`&EvgJQiXo;KHuozk^ykPtYvu1twr!csw1S~Qk=a-&}0zG&~MVAaoEX*nebUCPfDb;d)%fiPY1SQe>fZ<2W9+gI^e&?dwaE9;>%#44n_tkYu^evXsv1?=beG0%MpF1+3B;jpBp=EK}7pyjr<rrc%|(Q<#`Xi*u)yGZI1s<$LIsCX(_PLW(tQqc5BT0n0%cY4ABW$?MdiAZ+@N7j%;n)gu==|V*d)TSb3|38XHvoVaD`8XGiXw|go1v@x!YX;dMczNFV(u5T2iKdULs+iQJ^wO6^07cYbz)Zv(RhqDNFu(r$|Fo4Kvp$xIpDH^wtrKTIQ9<Z}n{?<^8B`;p#?VhdvY`Y(dl{ix#ta;?;eoD(HL^SQ4wjFFirvnPp!8>CPRHj4s0}yW#Gc6)lVqD(khySGB4F>jnlMlo-hb$akhrDio6ufV>BKyhPPg&sL7(|mfGyeoyl<_eq@B6F1t?Wx;;8qD*}ksrdA^I|I`{#9nSF>9S!kq0i!xxxH8rw!fe-U-Lgs6l+dRL5_NolLA_FXSw~=5<XMu&CLL~PZQ|n+KSQW}oK35sOjeyX3@g6%Y8qCg@mcmTG9p=x+FvEsTMEQXa3^7vUsyx`zsOZl6=r~#Vc-?QdptlmsSCSUd_Ba{1Z6(D;8)SatRQ(=8_~SqC9$b98`$l|)Z=0EUHE_Yw!QRY;dTwYyKl8kg>Te~m6kcIFJ^*xkx)u!v8vAQ=%mk8O(9=;k?lh>xKMHnTPjObnsDFaLR=QsDP*Efc_7|<KWGKasx=4Crw+)Wn1>vw|Wb$}$6d6AB-v9uYEsf*Rn)6e25zhmnhEAjG3O|50p4FbuiZ8}G9ExZ7XH5(btakKYK=;Xc&`4X>t@L=y92^LTB4tLRGFumz1+s%OJ!P8Yc5;NnOdRZ{%bqu%+dJ(FLh#2jhX^;s_b%(V{F@QNrhQK8ghLFno;)W%{M`aJ1J*}GUY9b3=b(=iw*UndMv&?*$o_tfeC*B(Kam`^9Ah+{-`!HI4iP32#?jQr#3K?-rpUFojm#XP21c-zCmob}9O1=N;ZbL**D3HXgn9iNAtLvB7?eYcK)NG9%OA62rNkag)$IV5kx9g;9t7;OG7f%040+x&BzEB6Rsn6e@M)C;CF0vH_8k;JHAH5drmtM3vJf;-|IP@?``0=qF6G@lL25<geSC*w$$QqgO()CNn9KRsXt$05MK=|eiNiphbjLySsHF|l%Q2aFjz#~-m$U0DWDa8vukQK8y4Elg?K;n4y9Nrk?vP;AT3J#{ss_amGC^w#;JL9NAi0Vh>KofCRo+(3e%oGxLtuEy?NK_~#{M0UEdb>8Ap&Uuv^}+>7gBt@n3cEs%3U33Z+o|TkM65;rIpF`3Yq&kH|1Z?L`DT0Xz8h6INXd<E5Uuz5R`Q$Bb+6Zk0Al1n+bIovyFs#c$}Y0nDbI-r{;W9<H3_#d(TOKEYlCliABX>#p8hhPPOeQ$}K$$t7jt1#I%^XClY=zy5yu!)$Q`tOwrs4`YS-%o8sIrb~q6usHMz%3Q&zY0?Cf?&IRq9YeX47fl0{uWb0^<h;8lQSB^=EiggL)PGQpq0%LFzq;sSVVD_(GIYcXIu^xLn>GLAtH)Oss`1kGpUyo*vXh7~f8sh=6h}GO0<YOnv@+#&o9TO_dx9ys%q{*x7k-xiL!>`#I<^vQ1TbZI;@vjGCXpzCm%^*<=B=>gX*iE;N{NW2>@H{ItM%s+piG9bnP)PG(AV=N2#8~pe8_A-CLS}8;OR6eZ+uO@V-cr>0)LA1Rn`fub>5wLY7Si~pHBjTL4ik#!h>Uj@%b?vot(T6yggVu_f8(^x^l&c98ATkoHjLvxcs<7SFu0YY*YAwkGs7J_9O}!!|N2xM6IMP48RCtU6=X%OL2~tHEn0i1-Yrg)zq)Fc5yaaUO-~dDbAH9I2T=U7f&CIPGmVL8T)B(;ELe_@ukdn1MWP-ZEAk_$!-WWNcuJzJZE~y?5-fQ2&;geV0Rx5Q)t&0j|GY*sX<L-S>+wHb8kOjE?2I>sU2LB=)7yKD7|?a8pFYVU8gLHh5{eptRoL1G+USlMq3oaryIHTJE+@MQt1Jpb<O5LxfmPm8T^8ihcB;Z*n+B9|zjO+3oi+p;Ej5PyOuew6kN+;<=ghZt(0qVl{$pJO2`MkQ2ay7B&vhfJjG_)}29`R1>QWrsnuw|Zq{jO9e|zi59CH4@atv)pprdldHVi!kESw3S@e#GVi!ek0(I+pEbmK%rlklG@cSr6LhNJ0z<jnzen7j32gpnyq;O@xOT6w{>d*Qb@4|NW@cTbi1Ae56q(b<2&{WmbxEzCC@Yc7zy+o5DYb(*m5mh`z>T4mOxS#eqK=qVt;JGlX}GV3&%7Y5{L%9J@x8`RWyhxMS7N@+)PYbS1xh4M;<-L;9#sWLtCVBKx`svg_v?U`O)QO8z5`lV&6y^Y=aCTgE%@!kfOApCC8Mn0GXv75y1o7$;jY1LZcG}NnMV0-Xh)3j}S@?1bBnh$2_u~B<n@c2Zi5;dyq;-(sP0(ARCC&zsZ8Qj9aZ*s35^-a6^ZNpGG3Nzj%9)Z`jbi*OooLs4<2z>0|Rx!UZ=%96|)1bqtC=V@&(6`?ZLc$KcJm2jY6&9E_>rDPB6Z2nTux_5l1Zgc<rHf)T^t2y|yo5*(jnKrN@XB{IhZO?{$xX2n^9?YI40o6HpL(Hax>uI1`Mb_~nj^X|R?1`6<!n)A$_SgUMT~q=PE*n5R+&LYAwc5Z%^=)YK`A7nM{clMw9?frl;I?69{u*|<~g24fAdteovc7{6>M;`gGgZJXdAiCNj@Z<-HkL4yKC@babF91%Y5GUru*>`PB0e>XVkdLFnU7-uLR_;+!?k+#+5$dbIbx%(z=6^+-M8KI<U8QwV5Jr)aCC{Ju@&A$+&-P0ZAo^BmEUFM`0~ToG8w#Iv%hah4{b@t@`k$F~`1A{;`dmB`L^kM((t0!~qM3&_U#hYX!k@jOrnfFyOJxVQWMV8SOljMsxlo+K}u{WiPZu_GTlPK|E9%UcCshL2#so8#^IRh9ekAvMDQVx}py+zy#k=&&_<7DU<P(A=C1}HhQFoRie}?iTF~kM9FFZh0yg%s0Wm+5Cd}ciz`Fl(99rMd#U#yP|^(h!A6gTir+q_d#`eNN<~<@x>t91D-NQlko75ttfYN~aEy%g#L;xL$yjb`p!$%zArx>1Lp=fhFO}-VovDtVt4UxXPXF`dnUuG19|?)>iqx1GG^p_SdX?4)D`ELpqkY0g{F>AXJJ;WPV2S<E#iEn5^_q+??72S8hxFrYVsv_87)Qill`(Z9#?~Qxex2=KTLnA*oep}^k)jSl>#PcuDIMF3caQ7TFi4ICCrHV2vYfcUp3=Xbf@18+-Ux9akoSL_hrNJA|M|2aGEXKtgv;h`_HimU^LcOPQ4^F{#04^lFFq3MN%RYEGUs)*W=y1%JCH+o8r|O6WHMJp{HVnG>JlN{nCyU9q-$Va<9p|o2t+y=Cp8sA9S#i)O1c~SQt4-$y$PJsbQ4HO<-s5qv5R5eZPSOv?xw4Y269SXvMXj58^n@$P-IY>O!<UMRuhm`v3O~B5=XUl%l>*9IQ|54KsXK%K|9`mFYO5<mM#2AlWN|CM|mi1Xgey3NCdi}ikO>%h&?=}#hT26Kjz{5o6!9%>9e2Z6<NsBM2$@58)fYVoT{7|M$Ct_pPIUn@^k=lw1LDZeZUM<mu7@7Y5gDy?1yjsR9PFm1k<D1;Ok$5gg@MbXfrZ=BfHlSq*wOp)6<}2?zu<hIiXveg-zYKn#=K@Mbi*Mbpi*p8A4}dV^ko9QBABJPShQtwVdnQ5tiFgXyPNjqbFm@40(>b2-NMi;opOQZrE8<cm1~$W4BXS<DIafKJV7?H&)dI{9jESk=R6#lInL?)wc_Mde~mB%udun_3?TE907$GiLF>bp=kSTMr)W58Rh29hP9p$BLfI)q){?PlrO7*kI|{+QKe64EA^wJqK~VGg5p{}46?xO<iltgoRbyEsm(GqGld_7a{aR(yV!Ufu*_gMP{E6TcDbj186pe>UghC%<j=_=$y)62R*Nd-JLw+MjA88w3S!g|pzZwICC5<F&EMoHJ=Dg4g5FVF<US!;z_g*3t$RaJhXg&-d<U>2Y{+pY!5W=IvRdaX-y<<L@}dX(?P5h$)(9MuIts{V_93zL&A)E|whtEe9-%B;WNilRdN8@eAY_y{*>i^h2L#Y;GL=S5VsNGFt8t!*tN+}Fi{W{*jbil~g)fy(kjPd~Gu>J_f9`T4Ma?|9fll6OlM|1GxdE9S`Lzqs57)^|BOjA5l8agWO~}0t0)m&yxR0J>`xUc$n}TYB_I;;u2p~RuHS1^-2N+pbQ}fCN!-8yAf|B(hbNVIzV>ZhF4J&^Glo-iuBR*5KD4ugL-@TOs->61vlt;U$xXlWCa+_mXT?^(rX{p3iBPXWS2;A@m_3FNt<3kW)4(YDNLn`ZWO0a3f(n3B{WzK!!AV}5`SY#+_q}l84EZegD?vUHSVJT*%3nU7Aowc~&Csoe4-pkzM>_h*H$fOEFKNu7-Rosh`LXhQZ@1m+6i$UX{2KwOXJSS8KLuJ~fTJc!~=Xi&g!ywaeWplei4yQOrMu!?LhyKJmYVRf|XKtil1j*=AQ#3y)YZ)Z90g8uE7&|a;(+0r6z`*Ppr3FQm%Rmd_@%m>Q-v7a$Jxpsm(SgQ}7P#+W#&1aLvb#6!Olg~vr0B0V2m>`zRE7b80b&6bktkdGbWid<IGdYst+gV7rqG3n!3L^`h%lhPvty;Y7-3s(-z$~%p58GSr9x3<(-LC)y-*5G?z!WFyKEl4QPMVTQU-@@k>J!4e+<3KPVTXL82gfkc|I!k*p|dPf*2VrfH-h4Wvjwk<4=r^T_hzf3Vmp>;ECX;Ie2hTAYJ<OfPRJGL+vOu+4P4{)E_>f34cDHk82g4Ii)}cLqsc8X$W!b+IV)GWP~InV?qlFi9G5^w4UgKg>}5WRpkzx+JO1=FPju$*u^Hc(zy!SSe|=B*s7yl@}z08$g`E&4cB#Ni|U}^piT6tZoN7D*0CMD>v=EZLx@);!RF0hHV_p=Gv+36Fh_OS+7hZ!H6ejNn>XaibL-u@ZcB>m$Yxz=M3rOqX3CL&CQv{Ep`@0SaFupZD2^$e16^6yX)m5hiN&te*6q!jaQLVNB3wQyx>*|m%duQ&)abznUubM#k`Z<=P8?`3&~;-$LyeYMLZ(*J#3rmEyGlJe4(yywGAg?&2dg2D%|p$L*HIL9QQR`7NmRAt5J&@8zR;-DZibtt%1(<bTtk*=K_~?r8z2qlTxdZ52cv9~Q}|f^@S@b2I$xW*lKgSQ5$D}KRqx7TtE`B~WIxpDYhD0_*xb;l9hEY>EfDH~@;;i6HC&wJr%1}$aFC2>Fkr<A6aW}NBqCCwVt@w=lujG14Z9O#Y}d0ltW?gXW;E{9g#q&<THI^2SZ75tnxjZELPj!ma^Yku*O6NB@cKyF2?TPrLB~@|7-;xUEMWu0#3kU#G6#e|p-l~OKDB;4wR%{HNXX=P@Zs=h!=1^6M*V114}02$M%{I`R`jTBPs>$Le6JnGTUqyRfsF#K$Ds(CX7i8w-<nxgLY+dErK;ZFnR7T3h<{^i!>7OJ?cW~V`}$g|93t+ErDYu}6WOj;U2>0QnRAp9X$CgZjb`%s&-t7>gY<nB>FJ)Iri9yGL%M582z39TbNVyN_kQo~{QcD`vTBJ4?G8>cn#^>D4hckVxv%{`XV53SQ0ZA395eLfk@{h*XRVj8+h;W1ja^O`+x0T5m~&p)roRu8cZqYtn7OokiTQ^G+`AYlCgVTn1Y!!%##}IOj*w7I%+RU9j8waEPG{)uCC`dYzVzVlHtFR;F&a9fCO-KdM%t-1aBQg9Gc!#)iXf%%%h=Ab&G}3}#LN`>;#An;`+u_CCC$*+62h0wO$hnL_xc-^KchQ*Z@%dhoDJQbsXqs$OBf&XbB0Y?iUI-*7F43g^#3w7{f$0Lmfo*lbaoFnUR*wm&py39Hb>{gG}p8F1kzvG`3!^u-vl4yR2w&==o2cEf5(faGY&&X6@l84IIYUQ8Pjc?D4po8#eBcBD}jAQu+5#%Oy5Eop-!fCm2#c2B23rQhihtC{-^&&r_S={4f%GZ17q8WxGt{<bs>ga48m>;rQB+Zg{!ntx2ILPmN@DX`=Wi*xkycDwL-K8YJiFofJ-dJT~8MuyXpEt3KQ@tEPhTA<*FsaA@g+M!dCnoL@}6_tINY=U9F(byXL_yXR-~dV+<S`*poNwa`p*4Cu+|2dmde^ChG}to!xx*CFYyOW?S}wix>hrRK-wzi@2KGnPzYFwsd4qpk+|qEE2A~(p=S52N=|GGeSth7qnr6JE4S|k?%s_dDHgs7y=r|>#x1|R4zB<eiu?Z1j6=QH|gYyF5BJvtP)^P+QB@YKlj*+9{pr<k2|C|r9*F&x;uQdw|%}p!}u9ZCgU;gFMDNrikWa~<imOK3+6Imq_RQxb<CVF_WQ+PE(E@Hzt?#5Zi+jJ5G|s+Xci#29Ed3Xq{nY+O1b~d*gg_v@qL4`SISF9V!B2Ak>-DYvq$B<&u1|RDdx3H_q5UH>^z}tue-ZJ*-<v{*8a^s48G}d_QZgAo-3>3UO`^1JbHU?G?Rp=1bBHqn*eh#02mx7lSyO}c{ohNFpv+#!3kALk3_^sH6B*+AOi^o#uzCO5C9ng01yDlm;W%)^p0YMugqV}s&{F9JF;CCJf?2oxyA=tUkjPX!^xZ^qe|lO2?*Ch1CUwDkXl6}yl_ixf@!5Ml5--cQul`E#5Yl89^R{?vp3;Heif~Jxy>6v3*Jlx@2K%Ng94I^8;$ZhWWqY`^!Fe?`fMvHkWB%Bv#@(f^tZ*r-j_bjAt-LQj<z}Tbdd2v=N*XL0q{O--bekJ0~m-YAcAQw@YRixo`xM|1^wt7nm3RrXV(!;{0=ge#&**ZDxL+z_J+u#xvyrvSGX1=gTt`zO(Y`_a=%j_jDuyobLSLOJEXlfp5P~?l2xe4aDofEP1)$a<d39>lVOl_z5X%`Xi7k*g}@?e44LI>XRbS=c@<=UitL(!#7*N6jd+_KRh`f{rqA3WA>?`@UnY#?PNJ>TQz++c-uxNn`)qFwntp*=(%6i@6_tMqf?%aWP?mtM4=rqUn}Jp<JBu3ZraufN=x>3S!TFhva7ZbGa1=5NR7o_M{TU6MhwpcSIR<!8o`H^}BHA%Ag(VePP+0sQjE`pycc|N6-7se_QOw>V)@lgt;4o184tNG{$CPM)-ZEOr%i}dMlg&i@X;&&_4al>l-v|=6l$Z|Ej*OfWt{3lySbYo3{s2v`GKYcnMa`?nO3(@l_f8?s;j)*!P&AYUk-H^@uL`0JtRLqyjaKK?40?RlO2dnrh7-kAcPT)%75~~U#<3lD1pJyR?9R3miAncK#X17W@y2_wAWWWFy2#JuPccbT5gs=Q?<!Wt9_TKjuLs?T!%`ptegL`I>nG1{dmLm}-X=UqaQeX!UcHy6vrNIdR99wNMw_p>KKSOU!~~hS4Q(Q1xL&PQ#^QltutY{lY#Z`k`Qnc?1K>Iwl3VYz*6S^p;#B-b&F-dQ$jSE#B*s~xVy(23G6l<oCNA65fP8z54^uZB@;M$iXAzujGj3g2#vG;tgZzhB*EB#*r%dx@=;K90ex&Fb)`r><UtWhvr9XcZ^b0t0eIRx@8H6bsq#)@M3?e&&2H>Z=PN9{lO<kYlcWs|V_j~@-wJW)4>POlynd5G^2Xuh;qdmn!)NaMTdc`vHS2Qb8e1)YN3QQfLqyKf!FF;pFvN}nAau`lEuYs@=6@;3es|r@nc7?R)K}p<%9Cn%b0<(YMq>;NkC{?X`R{|XU6jczZhaMA<pG-3WAuz~*&yL0zMP1T(3sm!KY^>*A0<A_`LkgcxUU@}ZD~T|YJq!Rbb=sWVE)GO@-_EopRk@3*roWK86(R`Cji>Jd-gM@h<n!m~fGt<<7e81xM;Ei2{N)*JQngU>!bb@#&)SWY_z*GJ_xd&0kb>3ulo&EDxK#SozL+Q3=E%3KMbe+Qv@t)1uX|_>z_EfV>{koHy<R^7RQXV{WPcw<J3LTIqYf5td6>QohJVI^7Lx;IMn8K?=ht3}&C+Q*zp@D6-~bJc?vIp07za{<vK7R<DIX|1|6_9(b`50I2nO_$EW@MuhR+XFsdVZh_~>wU#lu!a(Zfg&wQB~{+a@Gp=V84ArzRiP_guAUPyew+JF%05VQ1O!*fI(TgVqHVUt8FYydIX3z|e1z8pFZeO50n|%%fOaj~aU%i0L!?U=B95c_I7a(~oTsKk#iksWE#Sa6dfyHh5ZHcTh&DHcB8^;3g!KgapZg`x@I*wlD_D%pKMW3<16@TYH+?0vh?JdP)JEzd<?ORj7Td<={P2f#aZfx-jZk`=>ADarJW{k(>oSb`R?Zo+b+RS7l8_1tA{Hlz9>7-_Q*X$K2+htik%$$sd?gyTT0FF7>Tu3;yrG5IkSC*%cPdXL|s;P7r7@hPr^<ZoRx0XhJatbFKt)T|f73xNzjPMocwBRRE&FIB9n0r<1R^N^R0;TtjuuZLu{L&Il_xcy{=(PxQaD-1YONZI|x134cOI@2wO>A@q$I)?WkwG;_q6wqct9k4iDyq`kPubt?$A!Ab(%fkvCKy67iIvo0L`R_fYR^cvbZ0%Zj!@J~rgi?iTp5>F4@9hkIn!M^6OBgM_BaNT>3FGQ#}&s8jyT;HcB^h`_+PBe+@-jj3y0U04)PmAxZQdC{4J{W9M_?B*XeKPDO+uQ`Xk<_D@GCpug7W(8(J7w=jfjR2i7RZYSJgrS#woJW^4;g7F9qhNPGeTBfoDyW2g&Zi$Q(+3OySaeV04A~xM=&X{ZH8m28{$)vUhXfrEYozu@%`&x6lZX*SkuFGi{lz;THKo83Mqsqrj_I~CH>3LE)s$Za;7UGZ5&qSv?r?|MB|F{ViFbR*y`xHtW)I`msc{Tkh@*lc905#AJp^nAE(K|Ze=D4B8vV<BEt7PeWt?Bdk)Gjfl68aq}AsHY8zLKYke<CjWKpD1$Upygu~Jw+{VSbxIOh{fn6o)j<a!&bIUFgl~q$71GS5+bt4@0@7QG}4cI^3fwtnQZe<C@^0g^oIvv!zx1~5v!*bc+l29uGA498Jsst42R)tZqaNnF&PcGWt*+;_jzS?hkBqsgUm~a+gH!Sr{3zAJ4CUn$69s<!snt~^_REq;YI*5PW5%ud3Om@FnzQ)U<^x*{bv8dGw=YQU0H*WA@*m{O5rHrX57)iQ9wi1$hyTUHgPxnct#O1L&gB>~w9^m6!p%gOpTMKzue-qMOvEKRnio4p9EkX_ZVxk3wDK-kJ8aK-sbtDn}iODqW83tgs2@9}k4WO&$Q*x^fPryanX(Gmc;KvBUsKsPCU&p0}mFqo_x04JA<St~A?g?ewqc@Br1{h59QbD`nEn)S7PM<&~4Iw48XC@|tLC9Z3=9Km!0tVBziF`NV{zj1hqZ?&{dr)yl3wOf@u9eybUy{onp3FcSf#?o0ivR~wPJ!V{L}I#V0Z@%JdcnkC{8gi>nHJU6G<Z24TzhL*MV&V8`^+6gX@tbxI-;-Ok$RM+-w1nv1=!DzV!JFw;11TxfXjMZOwW^&JK46g9x>rhvV%b&VaiMsw~e{H2b_!{u})y|NW8`V8ctuMOYi;+q5hg~glw;$`KOyS;1QXo4=!QeodG}Qfc?Lv#1<k!^>a@LLpPA924?~3jDXxRxI&=aI3jb5{vyIk@*pT7V~@qRZL+T4+LG_j(0Npsh-;Zcz2Az?<nD0YO+<Q>Sk`2agv)8ioa(Z{4FlG&5apG?X|2pJ?lq$YPE9h|M~AJbmE=be<G0CNgjUMnmqYr7*yB4cq<G1ybCU`p2xMU+OXw<jBptEaF@1r(woejrjm!quN%#@&x`oRVfs&>zA)LaFXlGa!J=OGOZf5pq9bHJ|kn*+fTy@84DLg?b&w6j@)#bDmD8ED_0Ze{wp9a@P@D_>uy1DJBaXc@)KM2G#vS{}`VuZR;r<ISygkc%`36Hp4&AOu62=VVsIC*(6JIk!^Hv|1&T1z${5-_BkxSq<tE2V1B9FCr%%qrg;bb{Tn$towo<V_hmosCMo_9UVBHo3#RP<Ld70YPXjx@G)?D*plff#9nFe94mB-c2-KKP*OkmQ&oyl4Y=i(JDrUyEb~%f}mfpV#+4`!*~7v_G`UVCaSM`Hg}<Yq$Hlu(|zj6Wg5JMw98~`m1svWa{@x!R~8B*IdzR;e6|(PRdAM!V+N+J<u6STFRn#HrhyHy(Y{)Plc*(i4USwsVtEuDQ!WZc5h`hx1G5gqkQjk7)WWv<6b|471#()<PP{k5P||qloZKK>055O$;#{I%v@Ua5hj)xQ2S*vPcn}7fNm4)vlgA>FN=~sd1u6Z9;Um0hho_~U5x91<yu>oPO|^|R4I*z{gV?BjmcjIO>m59()p|%$M3Dluh?cgr2^2fCtXL0$6r<BBv563XGe|6ZNv&!a*cwgp*~@^^Ua?ueh*jJ~b;FC}AqF4g_WVN#CX1W)If^J=2m`lV(qJ&}@TkilW}K{4?w8TBATx`~U6dvK7xj)rcRJpJWAkQjT3RFdfQvGGlc7y4II#3@<@&j<N?*`c3}-WV6n}x5D2KR|a)c6aKFN@K9kHu>Uwb1IYq4{!zX0Z<PJlKC-_b<>Q}#-o9zLBuD10i~ZkYW%rBUBe!5R>~K(y1LzduY?BJi_c)={R<?ZEj`kOE2eEDrb>&Uy$ffxfNpDm|-{YoJbkh`Nq>skGl%0;DsPU_Cm&N-&ishd3lC1kNU{{paqjgAb~t3~(NjW@qn`iK7fV#-tV$`T4jC*MvG`uipN+oE^>f@eJ{Hy_GC#!!`7p@o59mh_AZ+)*w5z3dG8Dw|phF$4t?N91oY#h1L(8uT~@<ZAQRX-?w!^WKr49_`i9s;FnL?))2KGdZspohi5F8>hQ=&htCgm-ss+#e=^e~by7x&AH2Ol1!ZEDFln074M>oKzffkxAP|VlFT0l^>(j>GNhK$?(|n|0DHZJr+%B4W*w?MEhqhH;EoGmKWPvnjiBr!Go#eHgOKmX*wQb)NwY{PM0f-4K@d~T@D)<&@z%{2O1BeC(e#viD(1vFEWNx`3wuLd<^l1-%>Q$hcRcsGIZ^50+vNCUUedQB8lIeBoSL^!sm2|H;xAtktzHkJ8Xr_Lo^%4nP;G<fs!Q0DEbE?NSKF^tn$JT75i;rs^8Qg+RK_PSAS59c;3x5qDk<KCSo(0$KA$L|5u%G>+zWZ=InMv*fRWOnkRR_b>m&J{9KY;>!urrKH-TP~jMqjvT^wk$c0&&Ve<)?WXQtd&X=9>^lkdij<ruoh?8pK}*KnxM!5UIzg7cNK_B8oFfu>8f#L)>9KL3y=KxHvP-8LcQgI7wqLTgC~iXh;R$)A$K=>D920{VhE+S_=_`QXLd4O>!Fo1!<6>l|K6qgNq#kkFwn)c@OIDKa`;WACJR;2X_+aX@E97)AQ^FD3m65pu+ww&>BA}!0xmC;$~#?5+ko!@-dpMI~KUxp=KUZtUBYKv6!+0NGP7!JbZMCk2LWYS7{ItXkaEcAT&@)z|qLo5B{+Gq*7eN?hKb{mMZP{HajX9E6GiZhM)825!Gl^_@C8D#df7Y13AVVu}*qQB?QxyAIj#O8+%Nt3bWiq(dodJu<RV_ZO8*`KwF+Y%n7)2iG$EFH)J$gzzNgxu5bNmay<h@d#CBmO-7s3CqvkywUDztjyE%*Lthpw1l=t$$DyUmNa#tUYPFIrfRwM9C!5>OF$~$7dEcRZ6P&E8D>3poF5<z=t<}$OxqM3Ta~-xLJEx4;HW}*2Jb?v#qxxKn{4**+bVn(bW>R?Zm>O!qbI&ye2%H1579$f6xC*}T9(j3!{xf67L^tmE!z*UJ_#i`xV=@%S<6KvMD~^ZeP{KQG9`@Vq0T?nw5e<gb2A5Vr(ne*;Ouq2h$_(fV8rvNfI>U_*`)LnYhS~V%?10bO;;Zf6e!26RB_DEW>plxcU$ve8SWnISS}LaTuR5F;1`z3$5j+s#A{ix323UIV@iMa@;&@EzU=+Hl8kbw+G)B(%0C!>ooQ&R2`)^I4DY7yE>xTZ|V(Is{=$r=s4#k7-hS9~uGhiF4N2b+oT}i<lILMG${WzE~c&H5aut2FO-`}}?V~p{44;!VRRK9=D1Q?{U6p??m+Ug&fgDeF0#Ahl%QSFK_Js86W%I>Ihq#j^cZG(abt9GImL!5==IvxD|ks{e_3>)d~4ni3?qq4;w!mjvDyQ9R2VU13G@CF{6C?lB`l#KTZDMOtF<s*oJWF@=w+AQ-|aIXJqsEw|C=@bw4Kz9>Y_0V^*o#o26euHs*`pT^PI}1x<Okwg4JBE)>p`n-^>P=(F^a`8EmtIaSf&*G3sb~D+!%r*PZkZiF;o{?qfnOE^jDM)^<CKUv0ayQGh}b{L9ZR3gOX!>65}6M$uZ9~Mw8HLNVVt=@{&k&RyPl}VQ(s!{4=;U-hPE%zn@7_u;r+#bE{B_-{kR(Sp#m6~#kHd{)zk<$l8d7U)LM5WDIIJnsm~P&yjNNKBF~MH#=bI)?Q08w8Eogkmddlo<e1UU4YFA$H4$|U7d3Mp*>6!;B0NRm(oML1xfpI6VtJ2Es?arXBxah27ndLI<~~GOoe~x4Tc0$Zlx6FE{lTs|Xhr)9K}k>`n2-U4j3AACE97`zp@SjuVuFW2J$((UlIYk<ZLB=R&u|`qa7=p2)3+$A1Zw_k8Eu^@Jt6;a$IAjHF(g-*dxR6TFYyCXN0*-J@|X1RCcLOswnanY*Pw=p4lh=W3;F|M_biJ!%7rN`H@;2MUK{S*KEYD1m^R0r!Y>(VBBXo{ctu!qfJ)8@T$lndgfk6U1L9`&b5hQ#&>E4<9%zWA(?J*L55CR)_FvLo7-H{`PGcbYLzE2=aTcy+L@Dv>4r;%MpK_)u)LTqNP(vy(R}jrRYLFTp{E3t&D~V6{n_Uq@3*E4oLmBS82DMbA5JQ8G94@=!Pm$(Qbguw>na$rqU%CJlI)n+uP;L}T<7q=DoHdOWIj0Ix{zY|W;p>o+J@lx%OJ!8vu%iU+eln&LT<|dAS2L*iD3<caKYjsiHJ)S_0h6-6uxN1Be2R{K&DYK|5~X4>Xg>-=0N|wZoSt1Zo%zQZ;`hwCcu2-22*a;LQbY>u47=<F7ew8REiP5b;3D7x9hO-N$?dQ~-_mHB8*w+{``D9`{cx0|TB^ZDl7dSO6Y^h=#A8ar`VXh2Bn>O<{RZYNDXRW`4tCzogWKPErlkOplBO>*cNqc<#*F)$En0&5HsOpJRuc0GG(R}64~h>dinT7cEnl(+VG}~$sQR`#WXp5^I&`e@LBb59mgmW!;lN1R<MnQvi-oZ~Q+p(z+$+^Zg@cZSTXnrFj=c3qsMhZb%;Mtk%?P;(Z?%t_y&)VJSN(v&S`YSeuNLNAOc0Fd?NX>t(Pz%pE%Olp#i#-$i*Sqgcz@?Es0pu!1p<nW^D`gu%L(c!MiRfggLxCjK6I3>i8HyB6$$FTo!-!r-yTCvzq@KWMVre>u$Zr<p5Do}y{*^19l|o@2!z-Mis*}si=`JI2SK!)S||z_=0YuzSv$}gzNalwQjvYi#_mV`2qQqrYNo~s+SMCNM4n~X1GG-??wUDc6C_O_X9-5H0#kP(e`>|R?;U1$?)5pz6>3==dfS+I)c0|wMK4+dZ0+tAcRP0}j&$=Jg(?IUQ=kj}$fML^RWZ++=;#sH5d<)C*!}X|=-+TkL6ibI8&#W#DXpz3x22l5+u^CXHu1VVC17tzHM#*UaSZs3NnyF(<<iP=;DW6H9%%>Vn-<vNOF9z5(Rg^8b@qV_+Pw53N?W@?sY!pnetwSn;gJn1n-}!ZlEsWl0|s+7cBH#CSYmA#e;0i5>-Ir3vEUGG+GXjXYC8dpBuiqsZrrr*optK%Z5BkbCdbn;_VC?V8Md5N$w!6STW(_IGEQ?B07|SoWE3#d7iij(;8CX-B?J;`rz-n<aw!DsdfaOL^8=BIcL-+21!}c;92pEaz1|yk)Zjrd(m)xMUJ;0y`GukF4(&8lD<!yG(~JHiT5*oKb2TZDeia6qbL^WPWNJ<w-wun-<UaTgn>qvMXxUQRWv+t3vH<YPad~3Bd!lCJzEpm=3D<dwN^yCrIHpN5L#O=j7r4?Ot@M$eY>2A>jmT)3@J?$nqLAWQ5Fl~RL9ow5In2n+7@vSo0o-xi|HfT(Sv*+XKRtz1WXGl8QY@div0{5MS|WpftF|@-Nem?zl@AGVv9!S}x5pmo9Mh=4xZ#SmAiEc&7$B-KUVHQBnmjdwS=BCo<Tw}QIeA3fS5<J`&S0V$rp_6Bz;G#UkJ6bo8>Nx=je7oAzS89R>AoaUJm!0X;2rk%yf87cP?*TnIe+_I-?fTLJE*1l(kE17mW;;C9FBf?P8<zEofridk)`JXUi1v}wLMcsy7$BIR~wd~j}F{$7NGMxVR>T7sg@-2X_+c$2>M4c+zv^k9k<Ez@@0w>uRv}E<n`cdJKm78ZlM&rY9dRrewrc~P<}Wu3wy&FiY8pJ3WM?gmS69y`*+-}#-H|vmR{?ga)aztLe{*y7HnIMx2@k6iK!raE_he~UqUXlg9OgAaJ$og5=iT*3auy8UsL^#3bt0sSGGYB0Gu^fnhXVnm)y(0S>3SkyVR)MieV@AlKNAIs;P3MG@yEdiRAeeTV4j5JwnOvJ;15hMH7DUM&2{F89IYvgi7~p9s=dUNj3h$(D)fD*MlC~h2zq^JJ*OJPi7{UXsJc4sv6a_=Eh``5tv5N=!V~Lk(RXKl!lSgJvPqJut4x6;nT7Y=VE64m^x!nB!zX$`nI#e43cq>XH+2HKPQz-E1JJPp#QGGtO_QyQk=+iiY{;X0#~WX#IpZ?1l})7>!8cq9sgfu^?I95$Sox)R`ARY5MF;Znn&4>;bv(}48!*X&moOCyG+zO)AkZu#X_-zoMVIDbf+;MLq}o^WJh+P1t`3Wit@`K2spw}>-eJ|i2ZE<!3r^>63zj@S-_1mR=e;|X@?%vC|WywI#ISC(8G_*9wa^*N%7OTS@O8H{&Ws^QkUr4i$Jl)w<n_h^F%SlLwlGHBg8`l{3M{@4;&TL2Q){?S9VOLd>uDXU8N-vBfMm@b@`N*nXZr2w?O!hF22|MbPlV<r?5sRtg*1(z=}Pn`8wD!D9ccfBMPYxp-dD;9DzC@{*s+sXuyK7;9vk_5SO<W=HB@>%x>d@^gU=)1_mZ*K)?k$0g%u=J?p-AuypzR*Md~vy++^#JCS%Kb2Mz@23|t({b!xtoIJjUEG(cZ+Ir{c@8V<_nsf5l;SgGn@|F6a7HPNfYs(IGrc@{uiblty{W8s!O3y|lNHf&YxkrAdv)W5feRK6HNCPc?Id!^do`Y<$K0SWZHYg?tQ<a+EVvgk^132-VVOd5~cBXSMQ!G1d+y<>DVLL*S(x+=2AGA_6{C%>+dQgU7fkETW^&2qmCjda(HEWn9=gA-2hmW7S(RtG04uE=(baeqmo{i`R#qnK9Yjm~0fkpnt%Ka|D)uVYZe!U3;`C^hQ=)D7m3d<E_Ls5)ziXMdrge=U1!a74e!A6r$_(0PcrCmh2SP6{za#-c?N`p_cQ4vWbJN%ZQbtxIxgF@F5@#M2P8<^fr<$S9k_}<vAH-cu}#mv8G^<NanBMS3Wtf(#rh}z29sBwZ?{HP&>V-&BNB~eaF)d!-r$y{-Y0J?G*%jhw<j#Y^5YScGR<al#2qt8gBM4g@YRS`g}Va<r|&;wM!R)w|F)lP)B%^YctPyx1clHE6<U9&vF#wmDHp`6aB^pKw9SFygGKtEHQ@w?*IEHQYZ4`AOWqKN3dOPJD~>vhZOhHI+f?h9f2Sr$P_7su^|i{Fzeg1-H&PJL1nGQ*v81Gr*v$}JCyjWYOmKG}0y{;(A2DJA=etY(ruZLc;21zSJa72hgGiLN0GJ|cQ8h1&KL3vmjADQ-iThFuXXku-_Boz7i&rjF<PQ3ND=l@8O&O;As|BG3wdwgcrp3>>$~(L6z_QiHRaKg){|;bdkn{H5L#^}N7cNa^yFMX+yKzt6nEW%H1NB=;|O5{dd>jl}R*?<JzI6nn;j0y#D_Vr@MEH2JaFF9Rn3=BT5#vtdjxhUuOjPy9n8eyA=b%4U&G%*si4s3M50>|;w0RHWf@F<og`HA5!sGqXwy;>F?NaR1|-+A`tX<)i_Aa>S!zIgW;a%&euQ=3#{$nGfK(6fKjec_RcmA=x0$b_y1e8;LR>*A*KAyimo}iZFORf%q=Y{2$9r*SByb&)<(xJHNwDT|NX=!_DBJ&-+*aarjL^Z7poME0Rw<cPzH`n**^_WVj_ATreIgMO`73kn$(+$yzV_ESU8+9*+FTVB#koiPmuH`M_tXS<`kz#T1W%Xoijw%>Iyw;3^FN2ql#Kgz_6(%aAf=v~~GX=nc*(Z{5>9ZOAD)s!K{`Wdck{OG~7ptbq%^lC9)=0ahmc9|sI$8-x+dYjHq5b?x0r`P3`KAoiE`BKrnnJE*o-8U4{=9Z}y0rDZD{;@twCFT$;glR6!`m>#iS`^)jzU469HQr*5vdSTK5K(4Cd;P3>jgV0WP6X|&c8f3gU=V>XZUV_e@tv1qufxyD;jUZJ21m0G&sG<h#e38(Dk*Q<Ts*>*lBNoI=vA_y(SH2gA_>2VdczM7Q(_=&{TnYt$pYf&0<ejRXDkNY-TmWHr!EB`7I9+*^OE)HjqnniNd4qMXbXXFC=~}G!{1tC?<yIhX4h!+d?Iu7PO$6t$zX3oTGItD$NG2>2(5r%CFks@*ZtPewSqB@RYc)7|bO$(Xnlr41R6?_j*3GV`b947AA2J^&q|<_wry|}?9oKs~3^ztnu9Gpoi8ScPI+N$_##RgjT`P+Uty?13dYY6)HjbFRJ6BWj6L~b4?xcqLk5_-*xg{qffT2a9;r`*(<Omyeny5t*ORg5$IjBtZfwE=dSmjoB_oR{lOgq-TvkXAssJ2t=bd7KhipNintu^u2Dy3B+Jk`GiyGhhT!fW#AEL?R}@HBAH^r%0GJO@yxiV;6<;6bhJ2*YVaP_fJ$Lo*%`d&N|sezaJLniK=cQ@cJJ?CnAtZVjf^ez>dJeS{&W$=l(Qa@O`@`^RAts1Y~HSNy_y>V02iH}-Txw(d)+-#WCCMdij{*#tbSSOAX?{TO8MVJWCjShtHT8XOH~0T-y?pUeXL|3#>Uz!c~acrQIjSWZ4Lpa`tR!#}t&bULh@XY&dUsAXr>TP!o1CFYE_A%!hnHslTrK!1}A_<j->5rs&jI~44;oeDpk#RkE`!G$y__f-IKgUMrq#uKx4j-wII(T25n(TM0pdPI8oj10Q9E%!r3^B8Bx@>~+R)(xV=<XgD4*%+L6qNiR3JT$Ux54QJY<^k9agM?)>-X^eMEL&+0@3MN6L{3;(N)8?6uqAeSp8eYnovtDk(A!SO(fxne8Avy6e}(3$cp~_?x9!K?U%G*?Bin=mp1|ivQL(4_fuKM7Y3L0B6TynO=X6U|rHJ}$#&>V3%Y@0wp*gVnjC}M7r5HSi8Vky<t;9Sb6j9*hn{OSW+2*O+uq;JtDr#gEO=mD1o+0$#HT;*gZRj;CLJYj@jta&hf8LYnhOtt>ZGFZJz`{V1^ehxCfc#mz5&)=EH#lsfK%ml2!V6-q5jW^?p|N;iuz>L47DT`PWb{<#X0Hy7rdtZd>pJqk^qt-0Sgol*_<r|92vkFloBlmf)$EWyGp0X;<eWh@I_I5^UEjH>E(o;8<`IOQDcONVU4!E6)9x_re><b^&yn^|${U1$i9E@h;#?~@?N!#k2xF586Th>8ONQm0gz!3-Xu3Lq^csX*rEm?G5HxD&D6#NE4(pm2NG^RkJMr0>p>w>9v`<iZFkTXJrAdgY-KZ?{XR3D(KLpc^N2NZcC4mxO)ZtWSbf<kj#g2(VdN<$<2p72_Ao3v|z~2YyB;7nK{3$BD;%1YV$~~uad#D!$B?mKd7j!OBUSQP2u$m=bQD#jq5^yJ-0y`@>Y&a#+z=>jz;@U4CzbgkCHazJCF_m|IK!`+4rc6T&S|l%@GKsik`9V71P(Y_5@C391$K&2Eb<8i$MPy)_MM$E`h0A|%Ed@O3k?~Kx>5^E8JqyjslZ(tCf&=*c2HG$6;JbF<c$zt|bPyl~P)g(4scD%Udr5uYJJ&UCE7NgV2=_AZ${m_L$8Jad*U7SFtR;>=(JLcfSSTO_Tp?+zDn;b$l+==Au&;42_T<QrcpQmG;6Yo8vW&G?<+0<pO0C2d^T!1mOL|~v6b|_7fcvN<z=5LG`mLXekPWnW{RAu>@8so5^+$ZXhx*cU9#<$FF}qxXGU%1WoCxsGZR^8??3(QvLc9p;GKZiluk|6T;&>1}p0_I38)<@wBF`)d1P?eN8;|;|<?GebcqaTNi#F+Ge~QJ;18^S00n)1o=oBP00?ct;oYA8@U9AgkD;j>$;*1e(7S7LM8cUN{S-p!GWJehMl~41rSa0|bN{50(y+HDOHFVGtPM#B4chnhW8c!Wt%TYV+-n`Cg^QsLPtO}qT?R-j@@w3@6fFzlt{NqU6UwQBGVA@taj||5DOX~GU@9&-IRpg$^)dxkQeW@ln;<BCs5&J@(##_X=p84-UYvC^382JKDfIBS0PeY%v@3C=8!IbowD{Enfad1JN1@PLmBg2z0kYsdhZK^Tq0kL4^x7gZ?mWMa!!=x8>;TYoU0y9EQegMq3qb1Sk*ZdUil<Whxz$!O&U1I_Rc*b?^N1%3^ICeGvwE!Y%&U(>}dQJ&NR)cOHc)=$0s8QrHPm?^&m#%navcQDr!Y8zQCx2|iksqc0w=*5fM0nBUG!WJYreJTBP1mEtvNO}x06YXw`c;gzq!KuTy@WBP6Sn~PAM?&Qh<xYgf4ZwgK_@7Ay>(x+ik;IDS?(NH+>`D14#C7_t*`;nH=WYu3j8UAVmO(CrPc&VeIpJ0u9-%^#{^t`yvPx@qjIa$Vg7L1v_5;w8mEp9Q<lK_PVhWkT;k&dpdCJ(Fx3z4;`Lo}WmxeD_ku{i)`avTy{HzNW8;i;YtVbVGkai<FELCaY{eo-9!BzOUJ>_ck01B6=8Tfjh@^f8RTVni=c>-Rkb>{JQQD^2vZj8#HOsdO<khwUF#8}dA7Lv5;B5CJ0)A%jR!fCGy;P#2pthSFrrSOxZIxxwt^KObW|js|B4&ZHd7Ess_@|FxMmGEoGiH-Pcn1yaw!E-V)AJKwunE1};IaAa=gev$gMA41gX&HZtlBhYXt@?<PCI&z(rfEIJuI29Q-&ud->9xa(|}T9<7x9Z1`PzLFgM#xE2I;^qyeIAnw@JJ42wsYs|HBfX&)A@ndg$lkL_IakHEK$E*aR|r>&ED9pg7Vzika`b?Ku5Yr+V4&^IY9sWEBv$FeUR6A$TS;_U;DNZtwXsKmbc!6|G2E+WQ0xW6!3BQ83jUeSFB<>`ugWuRE)+_X9N8A46#i8h6WV_T`$e!#{y_$CdfYG<V2--wVaF}S6?oB0rWC#q~S`SSmrd2db52=hVVvO47Pb@P8#VF;Npv}W=3L1t7zPv<=(U-$k+Jml(la4rqm*c(Bb`L2P*J(MnJuEzCf?NVu8?rZf``kl_4rcYwOG`2|N7C8XZJyYa3-fu1>Q_d4oqOg?RzrHHR7Odihj`ZZdE7X0hnIvfSm|0;J(e1A`do%Z4ke5m1tGBDa9{QeDEmM-5PO7%NCHZjmS)r%CAIo1!4*OXx;)V@m+Q6nr>k!?YC0q}49q(J>^*#=3*D}p5xc$p8=6jGgpma_{oGDR+uh70$f<47&%6eGd%SzG9C9-wy%A8gIcQUZm$js|6n*ThQW2E^{8d8xAdcpzN{Jv(0{MKhY)n0Q~0DvE7cTr){bP6%_dwvn#=O2ZZI?TMOqYG%IsUAYP&xNaE%vc4aGbp4s@R=(hO+B9B?<FTv$;dL<P5l08$P5>Du(+Y6t0d^g6dcS<7h3Vw9`XHRiO5u`{x7Xp|2|=Nk2{tFMRur?G4!D2S{oJ*V(1XwAuQR#ZL#saC}Op69+p_0LB2Trc0|F~Xez|*ooLC7#k^TM2h17a&2*4*VdUL~kp4xzjvgl?W+~5S5s;B%Nia2~UJAk0Ur4b4o2LBgIzRa&#8F}VgP#B+a7pe@SYbr|!RV)VdQsKI@BmZixi0vkG%hz)lz!vQsyhRKA@>9}t@Cq=9dc#<DoL);^r5GAUyh9IvsB@bFHEqCdcuS73>qHHJ2>FS*7?3;c^y3p=C_eVK06}~YSZ*%0^EivvT+Cc>RS`cvx-1)&YUp}5%TC(=;+H1?aXm0NRK$cW-v#Pg{vDRNmG25`68;HG^S8v<zfWEH)qAQRk-j0Nu9&T_M#Tk443jcKuLgsS%e3PK;4!}QFZU~pbuFNW$pC>NpapshMtOMJ|v2|7@d(0ATnhU6fln_dsdF%f#`ta33i5dyVnrNJ$jegSMD98jQ8;6QtvwyGCy5-AbN$u+hw+<Lg<zL`$auenE8M|%c2Lsg9~Cpe}r(!?iXPqJ&8caV>hB88$*yNFKD|c%;hNuFDgH#iKk_Z8bO>cYFh;r;870QppCP*cd97ZyNZWO&+TABoX=jK*riG^U~Gsvj*1{I6d*?yh+HPP^^LZWLmFh9o=bxL01rrw*?o#t)3HNNqaq3Jz`87wSh@j{cNpMSL<dIJ8&YyIyg-k0tA;#}qp@8*0h@%JSq8T1)Etl;esdn?{vzGPg8Thyc#Gl89vIy9-LWx=+Uue4eu_rVOh9U4!hbagcq0SC_%rMMCp%yWnt~PMq<rWYsbS27XA)c-CKDME#6=55e8N-yRlnNsDxd5W#aD<HVm@VT!K|lmWJZw^3`$=&M$_Ch?D_hBVNAzLab;5x5((h$hmg@uch9FN82HFTC9y>C*<@w=d|p81rUVVVK|;Ce70$a6-1nv$_h4uPIep_@l0t{Gwyw_IxyVcdeQmw@{p@~X_E+g66JGCTo@W_cVqjL^%O%L?m%C=UeNrxa`ynyQfW!qC|7%oDuM4`>c#<$QkI-1RK?>Jv03K$$&Wkj;Mh9YDRt-S)@>Lj8&nUf?kL!A2aG={TDmwm}ME#zrhd$@B`~dN>v0rB!#exy^QcO2wy+zg1#JkJ@=dZ~muxEp6jm!t`JY9Ma@Shi}j3NxdIJHJ|P)P;AmXL%OV0GQGPe5~0lAvs+kTShy;a@gMwhg6Ma(qs1@+WRH=yU&tV{K#D#t_rfZqdUWa;vv$ZJe~+l>ZdBYJ3xqxmoC#`(Z4o)hd_LWS*=zN7ZI}Rt96Xto%D0)S9-Uh)C#FEwQDQ=&oAIXcOV9i#0z@;#^HtZma8~Vhg!Q-$&7-l;3R8<OorWtLMC=gwB)(gy)A|vrMfsXG}&0A2Mg{AGU7;3^;{z(gjdqds;l{3l=b{6XxRz10P6}14`@tv>DaJS%(j{E@@mh{)A@?0#JqqCEo<Xn*j5$E8Yt_f2)4|LD`3pajeu>%L8V%uOb+mnkE(XbDJf2>Qv#c9pwq-tYGk8xm`qx5{k^^WECi!4g2Iu<)<F(O`6UN46%*JT8*C&D9(opwHK$}VyrTKJc*5IG!|u=u4S5A2_QZ=n?({(ObNf!2tBM>q!aEk7-a?fk!G<5`O>A10{e;=(Bh!s0l~;GU<wxdzO>07QGL9U-e;vLnn6N?)2~{0UF}-YOtaj?#&x2T=5{_H71a<NX(fD!><(=R0pF}HqNw^<>Rx)<;mqw7P#S-F_4L_UeV<n)qa!xSAToUxi$lSC<dDSuCV2JuMuTw$W681(_)BR-s%(Rl7!)Gek2CY{4j+A=Ad7CwT>Fmh?mcE{a=(knbJ8=4gU`V%`7fgz2z4Y<X|3*l6y-1>lH1wE<4~&8sdO#a2x}@#mhZ~%7LOhQcq5*EZ>dj<z7kBI=C9Ksj?LTj(ATh#iq%aJLA4+P2N<+WOLPd9G>O~zwu7aKqpnF2TX6d|s@UeQ1;n$dtdk&FD~=i+_SBxC$e1_++W9(1(r!3$4FLTv(DdH-akQQ&*3P%tr@=32PN?5!3I#k&FCz6IoS|fD;1P(h!);*SLya}VU;H-+<m+<4$1U{LcDnqg=%MAuUG`a?&HF>$#^Ov~iv>WCq!Z=QaSa&-W&%Jz-IgedfvAXMn}KU}F-bu=H@3)km^pJ@kS)}KmsW<aN<+DO$%)rVMLt*c7*hM)BT3O5Mkxpmt#g=4T2#y1;k#E&I}$~?AY`^FvhW2$qJ$S@8LKVsr_wvumLlS`84G4cA9+x~F!>NLeHR(7uG3c;s=|rV(1*nxm=n>Q^ZBqB9}pr>p!Tm6Af(X7uLAr@b9=(|eH=z<@~!=e4dbbr31VpUfCo-jK}~ZgWAj({wr%8G6DWyM9-tZ=gX!s@vu*pd&&z=3fWwElywWc(?sb(|9v9Ll*aAU&R~53^rb=rhqyhP<<L4VS9xtXdyy78TSxFF0gl=?#^#j7DH99-ll7O3?PL7n!PPm0&2J|5VdXJ$%Js@Xlk^{j=2tWux2m-```0KTP)vA~NemABg#;$#+OI2B@{Fr!JYmEqIWJ*d(%G`E|BxHYd7yxjwP!Svi6a>Zt6pg>~)FDZv5^QcMkxq1SYw_}7vZcn6K8X%%k5&o~SBvd3zk0AMUU8DyxHO$=BORl@+$!R!*7EN6T_xWh_x?2{(zCdTmV_mkk%4OIGBWfjZ&8Pmn%Me{ZEGbEmfn5*PoH)+>ytB0`pVCVwel!17+lya*2m*L?`?HV)hB+L2pyX<7|x?1qg8j)_}MV=egC!I(HGh`Wo1!f^5tPK&j&CdW>&`*|1lU5s}L8}aW~HgTZg6NVH+UH!YueqJRv~vF0XS%Fu_5vHk8`n;6TJvQ9+UH@;DS0&beHg=Q1(Dt}LL1$2Kk?h7b@%#O2B&ow{e~s*MPc6_HRi4u!izkYO#zPApzlT$myFKHbIa+kPAr04*>Hm6Yr9EX-b5a@;YRZxAhXMS6%lxCAvPRH+t=0}X_*CqsgYXJhyA`ZP*hpO<#ou7b-0ZEi{5af;iu#H?;%L}K2aNO+bsjEty31A{zxcqSwV7<~@#;Nh77aR9;fa_z)zS62}!!3Lvy@UYC~YodEts=0`0;-ekRHWYZ}g<ruoEk;_aINR`=H@sU^g-O?zs>QLkj!dXjMbwiG*?iHGYb%B7*5#>F^{70UMN}rycs8qeVFd<bbxns{CQ%z*Y-{{bw7oO^%yp=c9k4@0bAmzzOxeM(gIx!+u&}U58lf6auCDU!R3`nk>SQvSOjO>?N8^7LC|CoxfQE+WsgNKdK?Ds3Ktxiykmz96CWOhTI6iQMi1eCi^dvSyTw?)2SS;lR!@;a^mItb1=};P+$ay&FqB)Pq@<8Wep>si@&4kCZ;gK|+r$dJa&jV%_LR?rfAVEb$2oTA`1@hj62n(Kz<Z(g60p_bz95jHT5Lf`&*htv>Bn2Q;n4=}b1ct>E;_2wHw3Hh$n}v5P-}w-+j}HvXhl}Pdz~cdoi^b0el_DDjgy6j1LtpgMc2_^W{6)Nl>b~sxR^syY&vQpy>#+ZNap@nQrr)mrYF%^Q^k?^#ikWz+-n_IK{|>*?ePKQ>d*0gRzxesw8P~31E_SLezpG>CFYRBQsENG}m7iB*raNALy8k+6bMv*QE?(-ViFt^QoQJD_@h&62FDBw&-sPohJ9Fwv_4GqVJaq3@WL(>v$GdhVzvs$!G+gM3zI&<P|E!ML$(Y=ym#qKFp4iBqcz1_>>WGZV=xez*bz#tWV1ok|1|pycMc3rjcM+Bl<Z7$l>PEgN0>n8^g6BzKp;7}DwqeNR#IpNZblqFp8wfTYR5&s=7{JibK|;ZZ0ub?h^b(z%e){u7Sn8<2z=LQbBGILoMkNoC3mQ<}^Hgxf_fXKlFknFh1`QZg3P71a5~!jmG>Cxuj#8oQu3rlVFi>a^*RQ@V^>Rb$dTS?o#>;C@>#5$vW3h(=@>nn*7LnDnRE{O$qXP5mCQu?RyKDB)_Skt@?l{xJ!q;^(&oZfBre<kaZXvn)Ix-0=5Hx@w0C513U;qU&k$}J~H1A_U^(sI_lA0>M5RQtdSUF87DOkZ|?8Dr2MhI0oP`u(wNlt5Q98V8Hh7Ty+?w+M%o+8EJoH+u!h|^p|9$Xe%5AI_Z5qA}5p+dofC&BYjSn?8Q_Jvfv!pplCdsLA~6k3r(-xNpa{-VWMNeV-~&r6b#LQYZ2?kA{NofAv(v2X$s(f;kvPl{}$$7lkj-ya2XiS0sD^KWt$lV{Vmq36togBP5zT(yTP6A^9IcJ)$RcqW7p0Kun3!as@hP`1o$?D&trx=|(Fd`lIQ=-if$m`ZhZeOh*5G+E{SMJqj%Z^Fsg0Do><$kb>TRWZudC{c<^FjC`LVaYHlMU+Vfn~X#fDqA>(njlC4$?2<PeH2KAAfzO;uWA+b8di{U7fMVt7|M6*B->nJ#b{XCR;&_|>;qbDjv&^^U$PUYEVMb{5FsFcXd?*}Q5Lg5e&t)z3;HM_2~!|u=u<1bD*LX{zc&O$8R;sWJk92!iP*1Pc1+i6c+);nFTTHZ)m&4f?_zVodhX;i{yC26u8iF47iO`gx99vHBD=Z<gmL^SOYf8K>=1o?uwbM_TSw2ic<$Mluuyz6$$8mDQYu8c{zUh6mA}1v5!Dw+8Zf9(B1jk%z#sxdp+JZL0Rkn0gn<MI5EeXGATdA!0sw(PlnD$LNFYE0aNr<nKnVZ@0SW*D1`8qxpaBC25QxD92!#m@BtU>DNT3A|ARs`IFn}hI0T7A=I{*S2FlYe5frH2Z38Vmuav*^K009JH5CH-~C=wbh&|jt9%D>%_S<RxRs!%C&S)8o+ZI>(D`kea=#+}<`yPi4Ux^A;dq{W<i9ldMNfovl`AM`<YR^RPe;&rz-=H^2`L1gDFIZ57ijpu1EW-7OYiyk~Ywp{Xi=E3?J*g#LN%DW@S)!)k)!?{D|B`_k6;^U!owOJ{dEZ7X6V+)d!ZczMajhxuMAxdZGcdls#>0(5Q`Xb+AF3<A1)4S!3sJD7e18Rlc6zYf)y<WuUn*JTXpXQ_SA|jGw$+Y(aIxcmAS&PgG4hsPe%ry|R#i$fsZY*TmJJq(7a#a(NJ^fkZ*e56JuQM5&5=I^k6%8b%GPz4S;c)}kCa2O?tuj?(s%77fTgiMxPJ}2C>UAm$8EO_bDnf8~Bo7{HcX=S}7Y2(98e+Hk*(a3=O4fCf7zIEWSO8O6dK=FXb6&Hb=A}VCyHjv!4lUuebAL(tYMSw!u>i-q=A6V0r;2^wY`3HPbJUxX$vCyD$B`5lo8(oCB7zex)y~Od#~OK^G3Gf45E0L+S@XT)WK&ah%no_sccaQN08yp~$yN7+DiO5oXkK6}AkO-l-tc10SD>@S=KjJ3<6smU4koe0pK?6HXmcDak-<GdJ74#0HS6{s#ry?%TY1OH6(}VxVf|&u4e!#J{kRh)p01`5W2fydXjxhxf99TJyEmk#oXJS*U!u`Tju8Un00;$w7=Xau?zx@C&TS%w^GSUd26Njuy87SYqCa#>*Sq}#Gb*O9HdZ~}RjV{H!e@nWof*1?D=!xF61g<2k_xWGT${N077Yi?EsVU$**l^mqVae<Jh}-t7F&$3Ko(;zmL?>bOc<4(L?M+V=W{;vcI><gJeml0zOKi=yH6x-$V>5b*bgI?V7f|_a8@<vXry*FBAz-gY;_Gyq9zrS?muWa7Y<E^sYECFXz6q}N#QsbnbLBIaNuB<^b6fzQjbi~CcWE_^&0bYVWN}m&{i}%oYUdLD3L^*kInf)_?ZmH9pbBemJJ6l2T#*!GJ=tsUDu#QvZWNx;c#3~Ohh<zFOr0FM#se?gvrbSeffEsD_!QYdmK4SQ=f$S%EQH}AB_eK*vH5md6fOTY8j6U)9*8fCgPe@T#Ed8nd$$|Ijfpdv-7cc6Cd*SyzhCbFFXhH7NRF}lX-i#t25Uczrs|>Bb2O}?9mSSJ|nSd(%v1mr=2)Uwaz+)d4CdJu00f_OU>nd554AM%kj`I-Pm99E~;~37ip57Dbvk0j>>Sb^*7JUSPi+gF>j+QAJuIS(;_O>q{m4SCj(A66dxAzkm&Ho0SQT0<!(+?=!L5vUDuW0;&!u8GA6oXt=vkTT_1fhC3iCKVD^%6F)`A6K3MpYBVMhxm^S&oy(Q_)!^7FV#v{^>s>SU1s@E&#>t)zI<EiY7h@CZSpZymhCSJ&#b`t$WDatSLQD7O`)jj=QS;1^nkE&j`F*Q>+ok~q~#&X$7rY<JLQ!mc1vpv`37K~}A_v}7zOZdXL^{#WJcfHn07p9Ld9~;QMeYkwsW^Puk++R~_t7kB`ed^q)YZs)G-cHwbJS}A1Ro-@wbi#fZX|MGc_xtdoKhG|WjlKBYTsx9+jf#j#BN(*RA!6_|O}CHF1E0|QDa^Z*ctbxl!(e)?xvZzXxVze^4QgzJ#r*w&#OJ3rY&&ae$eg-#4b^>SV5-HQ48Dk6+IBmsHZ-R;s13*@Xzt+vahwGfND$hKeSC-Ouz*&8vCGV+&X=gFx4C=EZk{mKTBS&r8g>yvv8aj@w~cmFfg3;t7N+^oAu+VA2YdpOpCC6h$inrgC6PoKI$fzyA`-dW(>xPT25XbJU@j>yLF;PK`c^G=wYqC}*HN35uRJLt7L}`87tW`|y4`0RQ-&u)0*MQgdYKV+^5JFU;^8?a+27sNrTz%1V#w=XHX5a-ga+oqH6TU8#Zh#XROKYb^>yc9K2OKvr3=cUIfcwF#{nS4MAO0HeE48Kd|Xh9Pu@nJ3yTX8=0o%0(ReT()<i5;hb^y(OFFsJNw=(;w(~=!=%M2y>**w&S05~1x~AS4-onkvzJg2R7ic4jL%*O5YuDFvEE42guCCA}*Z669!G}=e?jn#lIKc3Db#EX2&|Z}yuCvWbVzXk`M%xAHV$5?Vbv_R?9c#D4F2<o6BN`g%A`D*R`F*L1`y9zao9p+vuZxXwqe&wo!DyI<^JGv7S(jmEkV~paUKx!4#YB)-G{e%V#A_bYp}U9lSR+7sAqXJY3yF%xm<|_H(7lo>Q)E3K6%mRFlDGF8rkgLLciOIGA!3S}04=0M{kh|$w$NQ2`C4zSSGOP&6nD#=K3bo+=IZczZo>YS%s6SvKR+wH$m650JNLQUoM);!%{w#PTPgh$YO^LYsw<{Tv(mHoTSoJ1#N^D*2$zOmwqw@z8k&6^n6CQl(9lxiU>XlTsX)W*BE4!X|Hf-R8VqH2Am4|*>zDM}*FQTH4!OLP*P+QiO$E7joKi<HBDvn#yP7vAcYYp5VCUy6XVQJirB;AI4;DZqTw8jDB>!uyPB+ar9l918B#^|{d225(jHe@F?dKx{$J!@GJWp)x!^5?BYQ5&SfpKkCZ-cWTigGf!v;6LBWqoz-d<%2TXURp~?8dNQZw~b~?1nx<i6tXc<m1)W3Ro!XIKnj&kf4zOMI(U;8VNAaNFd|cP)hb`F6tSxt0kVJ5;Fj|<xIL{Hi9of#U*7ZVBs{M<^=N$*Mv{Pl!^ay^h;4)&db);T{=N#1ujft^Ej^9Nlw#F-YqDCTA6DqW_QH%<Eu#4sdkHO*qYKq#_2I-oAo|*EzF-K@imrokyTkb9xkRKUq1{iat4#voZ>UHG(Qq5udC+)mPi^=7zs9#6DO$PMG3>(1`{rVX8guRPu{g0j((3wC{zq^-~a+?;J^U{3JV@kDip9lLUcd@5(q>95e}G0hyX!=Kp@F24Az(sCsZbl#(p}{1`G^<Od2Im`E?E(?v;v40(n~|8nZgSdf9fH!N7P&2)z*<Svy*cp>e2$l!~=AEC2`yK#%~_KmZsRlS#z!cr+kVBsr}Q<N?Z-OV8t@KqZ=scobrW5@V2z3;+NC0005*)>U8)lSmhDBIPWecnQh}QuSqI0c2{O$niJ6)uoD6<Tl;}TQzgor-xtrb=lMwc~4Zqy6QpHg*U?&yN{TL4=j})q6p(;D|)gbW(;u1H0DuZv0;QS$gf4rN&&W7p%DN|V}v+J;I3k)u~tww&ZH$1N?2MRQt_8OaSN;Fuv!`h#A84e{Ku#-nE+jx{bcSLmsAJ`pt&v_pY+XHvEFO5&hmTrdUO2&fyy3Oz^zxdh}9c<9YGY`@jjRrwp)~G&}LGQ59wuKD$GDXo}1bB&YnzhwOkd?Ony{MW8t_)*>><lSt6i)_w}!bnjBQobeCqyRY3t=E>0{^RwA9GhBYgprtDID`T&U8hyk)G24mnn*xM0GHM7@e33eGfscu6EEy8zN2XPB#Sh1ai-PwbyrzAoACtDwFh`qbXqimK=u%P#_PsIZh3zCvjR=sGJAhbF_f0+1G9D9TGl&Vf^etZbbl$t`0G@Ru;QECm4{oXH;@3!+RJM4jn>iiirA-qN9grihor`xjP8CECQ091}hfOT<Lssrh3s;2Ttjzzxs7%4kONv337|B4!5vCtGTfc}rUg0x@E<-WImM*bfT5upsu_WfpK>t(Mc6xU#pi>SQy0Aj!3>`<bwdpHbr^)1?IeW#fU6(r<|<;Y!uMf2gchvB*vO1osb=l!zcBtEgLz{BT9kos?D;C49>s&<(IGh9=YHr+8x*ln6JDWRp3Q_0;scd0x%xV0e#?hzoG9&$q?wIoC(c01HjqFmRr4G6hFf;Wc!&Y&PK6g&Wei2wGglnuoMQHd^U{O{5#$TJr&)X&|@XAX)krlJe(<d}=e>t+TAF(7F@hO<-ZSIM$lY3QKzA@kvD^pkML*p8eFWpHp@G)7u39KJCQez9g<Sp>~T4WU>j6%)2_nj?gTbo@I;MuZ`ul?57K45l8Ad=HC3!?y3BgGr$~K2|Ml5#cyWAO&T0*LS~5&G#&fT;+b{WB-wk%!?-%1&mfy+(->q2MoLV6E1;X(zdr1<1(=cCoABG68c+}2GwiSG@VmmgNEiKWnu5Ul1ZwxY<<UM{E3rVU3NkI7#vDhAGO$ZzN&ab{F-5?ye#R7JqyG_qqKTK8*s<0!mO5U1K?9eW*1^6Vuzl8Q&)7I(9c&>rRc0_=ZA?Smc!&18V4iv`4!Qr)-bQ?!!JH_upiZ&0zjG@f*&Z==AJf*rMKi!Mbp%dl~YH>98hMb9dqXxy>K6G@X7~i)*Lyy2f9-LzYxR@OU<rjVkiYd@0nA~S?2c!%($jTrbi?22@M5L6C@EgRL9V29pU`u>DIwrmuyY~7|*m5YbPM9oK8Smx+r@~{l>&tZWDBic^Y(XLU93j50RF5uz(2P5~*h_S^Pt%txo756e7JRIuzOU3xz{1s;%wZ{pAqZ1lUOJ5+(7^6gb8h`3R0hAf~}o*KBYfbpQXm*q{flSPCy!W~>Bk2A4e|csD8Y6v!G8lG1X!L)2d@g$NKyfd~QU)G;E5U|d|mGIgn`L7=9c1`wFw9|Ige#dv8^REdQUGL2>>GZFbE0^(N%4s7M)aiunCjK7C}|5A3!o4o&M0X!Wg9=3kId-9m}``Y5r@<!R9lz95Y8TqBEckx&Xy`#uC(-~z0{oxra%F#hP0!y~7o-i@*0UWpiv8^qxdq-^s2tYOsrA>5!Rn5l7^^k3*tDTUO#>Dwa3=SR+N2ZKxK`xcW>~D0NfbhiG70mi?M+K(5uFOB>n5l@k%i7cSbVu-akbMG5X(Yc|HC>X*-q0_|>W?35k%upBT93h!E}}{nMIv&JQ_(Y^m9cgQDP@!3b>{(irqhiNm1}gZLM|YC@e$Vg9-GW7YeZ7zrQO&v&kf$U^|~eKNdb{7468OV)~+b7M{9XDE1&Ak4KA?aN=+_&_=8`AMJVIgG$`&SL*23_zr`G5sseY4nyy34X#9m*XCbz;jkuFIxe*qf5ooOZ;dSKy65`iO(5kj@^}M&I8~4VoJiEWMXoUmaC4MXA_pESu9h1((%nHX}yy7MP>ny!j`DKK}5aDm715vk@%yX~Da{M;^dpTseAg~Z`T^20lHYS1od=bp0QbKdK2pnM906u#y6zhSVeCAZcb^K6Jm)~@FFKKk$d?xIhjl|C`HmE&IpxN{(RvaaO;Zi+-urXgc;-v_dGUd~8I-UY<$*N;1t&*!B$|YXgjq~2l;m4!){KGUU?p~^KO|<k=`AK$8$Il{oJ`Ek4N=zR?clo7^@V^%W6E5HtMJ!aQiK_RDi${V5(xFj$t0e|SG(~6?GwEUP8rf#vLB0&MQ%733oKjHW4qoQvf4VJ;Dbkx*EU5Uy`9x4Ps%1qHfu_3PK-&;@<Tm8igXprdA-obq4zq*EefL(zcCknko0R(!PPWajsv|2~fD^S?HvE*hoIeIV#ZKk+a7;z$S=RJcS#5UQzta^nRAIT4i|{j~kunKuXQ=lO(mQxri~@?{ZzRsZyONp>gAQp_2Dfhy#M)X#V^OQC1%d`>i-7n1OS}551&}gW8BnjG319pj@4d|mL75M7a?-SmFdfjRnsC0{bnD|Y3SNALJ|Qe^VYA_bKr$;0V#MCU-99yyHfnw0@EVNl?(a(F99<CxPn6i}s=tx!$3k2(rqHc1C2gMzGBqZ(I+4hSt$3>DXxz_|g>_8DEi6MV86IWIqXRV<ndw6c*62ZEw<GGNi{vD%Tjb_Xs5!U(RYC2`sSLO$eZO0}oUxx&7vpiSSPLCsy@eE60KS^gRUnR77m_47=0Z0ROb7kNg98Ar8h}l0v-any{&RQT>0VH+_Sf60y_v_s5NZHteOZB%B)@KSp#>Wcx@1jB{AQ$_+B`pw4wu4Tsfn#()&{|H&00m`HR);GReCvkWh#9^X>(jCYj2H_S3kcfo{gp#fHsZ%q$wJz`99*>{QS@@{S5j0e`^Qjf2b1vp$-*3z6A@4EC&v!@PPLH$!zBdnb7gpl&9>q$@;MO5koW1EAZj3IFlM9DpxVi@rc&MTl_B#WD@-&Zu@`!^cze8gG}k}mW{-CzP~9_Si}sHk|XvlrmD*Kz9Wzx(lVVsKdgcQhvAdxRyuG(;I`qpSa-D+-+MQG0+R+at@V+fRtdn|Z}TmRE3p{M41=3t{X(^rAd|3S3}a3KSe?uvV?Izmetw-$)pcz2U4`jBsuJbq`dHwhBb#CEZ6L}83J!CHWvXbpF5;jL!UQ`CXFx3v1g3FXMFIuRU(U*NMKfrG^2DARE#RRxDhiGAR=F(nPYtW+hEq%aDk6#;ij6?UJy`caCxy2YPOrN9u+Y_F{B2-=Nv?*La}zz){O5&LlZPx-nmVB-jPy{_ieib)aX=={OEy1|fi6WgSQZ6ZnPLGxlnqH3H<zm329c(?ZAYt+j^~>m2>VwwUiV~V9}J2jK6nu<Z6s<4R0GJ#XzfxZP`V;)z8Lh2MK0TcwEAPYAzX{OJueyHjJVu~I_!<-DC~HuvTS<3s(*SX)1y0apIvnR&Q%(vp}?0yYJuX41j8D7`nt~aCM}vB-L|M85v0XG4221~($4$Qkb*3~oZ4-9hwKQI&#Ov3ljntWRfKCpLKEk#4n0rKQAGo%XDxdzO5*YSUzjx@^jVi%ux|B<g63O%o-#HG)nhfTvea;vuF4d<S`*H=?=ad+OG$|VuZqzXCF<r(fhQ1b(FAKlZZWNjmhhb8VET>u(QsVEML2A+w8I93hTpv-A6f#ozo70$v&&p>ak$eL;tqzzsu8V!dpVrm>i4XjJ@y$UKS+l+J5}SVXmCnl<k@RbmOr1rpKYhExG~T@m!LM;f=}lKITsjV?~&LPEt|2qLQ#-tjlNYU_6J9LRPD3pg^&*QFTB11e71B%bpF;U0#Jqk0{ToBdIH2)3e0LFWR^Uzyc~7ho(Hw0L2c6H!j+7K1C4X3bH}WqA@_DopnsbutZYj6)mNW^XT*{2jz3K65=mQzN2$J#3z`^-00H_Ck&R7mh5I}67;GufU@1nX&bxrWK2sC_N5PdVi3NcD@hU=&o+~?l4AeN%KwyH~TIL~K<|drMvFQ8s+I^-T5tnoM%1Ht%=cS~qnO>-DXzmiKv^IXrZJr-fr1I_03JCll2UtjTv1Gp|U^*xFAXx?9s()Rc7o6skVD_=8e%)7J92&$(P8s)>b)KPKTu>Gvd55929E>W6FajgylslSrpauaq6RC<T5R6g8%Tdl0)sx(5*e8$XYs~=<Q%>!&tER^kSY?$AH2@28+-EClhg`YF+Og)+w5{E#5u7NAYY%9p>V$Dq{vpGq`J(L7G|ZfH-IYjF-S{v^al5nI2zg;QogkMmj?m2%@j9xjtg#D#6ELieW>`bO*gNB;$p*z;``b#dT!``ow9n;iR+9P{_`-;TC?OFq3<*D9*}Bt$428G7>42962-itaq531V@T$B;+qr&f27m`mHfy3L^aZAh7@gp?B`?z+=|0WpiwC5ImhUi?(pY|@61@i8h;0a6c1{BJ`kiJ<!&MHxV!liE*IqrER%FZ+BZXwK>k!XFcc-qad_V>W^kAI2WT?<B+f3Rugh1a@2x>Meb%_!Oy>9qSS;wmf`C3jLS`9X<zzbPyhqB!9o1%nq#d$^a7TRAGge1cntb^uoO)aUN-3PjS^Ox3-M4_L!=B?0Lt|y=4#$AS+kPrkxb^jWLcpV`dYmoHokmAo)z4wlgLa-j;TZni;XsfdFQAM_uo-W{OV*NEspb^H1U!YhZQh4wwL*m>E-W{@vz<!wvF9aC)mQKU~j0g-eJt2u?f_7p4M`2?a0;L97JN$dFOwQ1~4`Aa<i~ln73+u$30U>(_=4t#J7_iQUx66LqhA)$Cx&VK-Ore7q*h@4iLtyzvmEMa;$RiJW<<M0T_&ykudjL=|iB)hnko6v<sBwa>Doz3mN!GlPw2}r0lw#=jTeY#tu38P!EVGS7#Be~f7s`ZV457~H{h^2i-j{kU4s&Z9ILEwQ<^eM*L>AFZH{&n>4l4uTnxB4S&)~lX)Ajx@KelaIUpo01zK3LSi_ie5D)j#o@xU(d6v6j3BG9BQgo7FrVwC3eqVda?{7X9kE$8?XZ3rWy>Y>K%5;cf?`T!NN;xDpa_%!7hvJRw$R4j`7uaTSEI0JIaR|6>5Q=X;lPgQjRxlnL)w9DC4n{RJL3H*Ww%I{a<$Gi~c<ccw{bGf4RKCHZJm5jJ7TZ@sE4+cK`a3x_DqEbRWRxBuz7D(}jZNwjisvz*>+9Uud&+yd7Qnz-bKi@3|EF(>~4_oX(z2XBH;k_053?9I5pW<E)P@61--pXcB#l+X5HB~&qF*?lZ;0a(Kbs!_az0Hh}2jRzgweE#TrCqS*Jket}(+N%VT|iRmF+D|u<1stSuYAn3Uv4Ksx~1SikW^>7p%K?PPY#%*l|zT`#Y^U4`AL+Eo2vn+KRt9sWwHOQAy%>4GBBs7di^Sdg+U30O}!v?^ZVj<sqz5+FWxnBPRoz)DZn(}CvWjJKkz`c@|$C}%JuaGcYvCLuG__&rA2?Ae(c=v+0exoPK2ImK(&e}*W9qJif^3LOrb$AZs_q+Y6SmyadLdIgA8yz268;%=`q}~9YKG1)O<vh4V6PaR?$f|Mhlt&9qwVx(A8;CNPQlv_P*B(xZExut1eOJI|V4tgTyRk+w$N_)R_6_ntRI(Co=wW0uTCo!IS4r>MxGw70=O2D<!Xk8$ZjM&&Gq>f{Cd2*B7IAktN~KFsI`9bjAlM4A}5Q;Ew}V&0%(4Z?0G&-eCiUIPY|wfn0dI5n74^|FRW-j)cYGhP?|N<Pw>?mb{givRF{tIDfjIn<}&{rEP!=l0)-%qW%OJ*Ua%eWCA7yu|0lk6<UJTpq>c!8y3HYar!z2DzFT}mS7{uQtwL?rVcssdsY*}#Y3~c?O@F89s32XvOWmyfP2UBnYnrwRa-1fcG*oefJnm;=$d&%(F;He<mCth06puF;$-r|o}F3~B59ryn6AMO`{b3C+SVjZ^0Bla8M*JeLlxmtxz15$kqTzl<Vj+a1F0m5lucjr5p1wucG+^X9G&>FTojan9n2u5wkanSC;BHMypz<)$%m{!a|PY}eRHXUIbrma+fuyKGI#?;S?cRAwEp2D<S`05rtI?3_-?Sr0QW~5{0zEABB7R5u>CFt98}}NFY%()Z>#h`ltTZx0BM<GcLK%?ty;oI%%H!g<-{hammEYZ3{Q_CgxA4ZYN!n~Z%J1?ioAW#NkDG3$M0yX9jYy#3k69anjLtSqie8nbtV?<bj59kZ#T9IGQ4X8qC+gA|CaOSv(|pJM$iUM*sBT>BV{!fk>qZJEH>19X`L(q;U}6FM&2fHkhDg+|4fYF6Pzs((SJVBW{!P|T+?O^Hg)5TTAIs2YvTI!p4hUwy5h)}%<+-VXH07)O-*uB+s+$%IWZ4%9EJ!1?E&d@0%o<uMc^~ylvyJd4U!0qz$m0wi5ygyZ!-!?=7p!4P(%JAB=i?T?J(nTO`UzZ(+*vmv$Xt4DEqu}y;3y9Me}xyqcz&{u`f6`qYm!<1HLrof|90Y`o1DmV$SH&N*okDAHE)rL<oLJ)!Zv5av74$udPq1Xp-G}t_HHDQlVbeJRC!%+BrPeq_EJ8=J9Nt?nqInK9gnzF~L46!%jAHZPktL{mBl<%~@&?9%wo|o$X`jsy(qW>|fj1|8H_B$EANUL~XeP!%oyN*lmsD5;0<dMcyt<?N?xyBd@hvi85glA=dQrI}NUEJZJ`GXaSTt46{ZgcgRR!xemnX1P&VhQAbRy8%L(j64Zdz12a=O_wsp2#<Jw)mfu8M7oFd9`HT(Z)d>8EC_Hn7w~=9f(N+s!+klu0NrQ<z=5QWYI-r!tC{ds3?d<C?Q>9!uyL2H{HHDcEBy;D#1`X5I3TPSY!US<+x>o)Bf21)~_XkC`zv_+vjZijEv5&g|68CAzr(PyI({QmE+~^bG;$5JU;{*U9D`$Jr@_7JtNb;J-c8K!-`v<uLIw>>TCX+Dgi&9j1E0JL`cdNX0<r#et5g;Kv!x>cCkaJlxshj|irm{b=p6~*?!#6A&{|kWVW)g1vFrD`jpb{fsHM%+Y<{YQXdsOll>2MK~XIVJ@2Tg|x3oR<4yQ+2cKQ4LMCj*bD>L!lOmVz#fitZ-RqfErL)f^26ms2JA5D^q}Quzxr-k52=yn1VX9CLuGQHSb?&<(y6fwS~@@%%vHY$&3^Y!v`<vL`-S=X)~A-|Y{F+$T5<+6F*DYm~xmwB40&Q#*fi)c%_8ucL$H;>IYH>5LRZ>j_$894PpwyW&thVVSqjj{~TBl_ER%JZ^w2pqO_IH*&bF$KC;&#gAwm!b2e$)8+S;_USX40dA1U2~=^u7bk~43yQZoZk2)4FtqSTp3pq`#2PuU$<F|C`&11()b3Jz0z(Sg^+zrs>^NcBl{*>jEwW;6m~J0nM3NGC()k)>r{hM$);C8<oQE)iIIqNw(_X}K6Cmp81UOw95&Qt7_<+rb(g~x8WuQOz!FM=QXm-$yc$P>C#7ImiwKijeQmmI<A?9Bp%;3ZLBX(^=j7dE45vp_KCIT7i?(q$DhGz*y6_1Wa;v<Zuu?d}a{LLHAvSxg77<S4;V3+5a5b~#dCR7na1ff~oj)>Cp=oZbW5T=>q90ZT=D05UN$IJ~kEv)(nka=Hl))3nyHJHO#$2}6k&llz9uB&}uHoB?>TU76Z;?LNMpS}=*D9da5N=5NqAoKo)9DJ~NV;g~Gy@71o`f6wk<XR{PSC!&?&~6ZDhmjL}tl+LZG@~r9>kvVD#sC{+d=NB1{+<t5ezeAr$A8Mq0h{{~V~xKBOOu@uDaa4a90`RRN!si<MZaj_x<F|fxHU@>EX*ma-={9x6IH)MN)orC{X$5%4f7HQEmCw|pH!*Tfu<+x`PO!g=?)(8k2zfaDU}SzS;C9t(UCPw5=$GeWb!ZD5rym(CL%lu$OFBqCmEZ#baR2D5pFBnOtcHNeY_~x&q+1P=r_JwzfjX%f)RoPY6In<M4KK5r^*wSFh=&l#}C+!p;pg?TGA9CaLB<KVI!M<b_Guyg!t;zWfyA<eaS5ES1vT`14c`xieQ1|M{9#P2^VQGyFm8!QFj3uJ*r2FO(nO}`v45rOl$Sjabd~Lqw-vQa-tw+$DMjC`<*+|anbA|DBu(85wEZ8J`QLb=M6x{?~*(K3NxfSrsLCZ-B6~+;#RDM5wyq`MZ#F_sh&f`4Pqa!$$JSZK(^PaqjlbpO>|e{_bBkaGF@)em;#t|@PBg4q&SnYaNsQ`)A+nk(V><aGV`(x8rf(rso6B8WK6k|8IXLA8Hx`f74Q@&M{+i_hhpwRwSLJvr$9CMBy-XFWnoJuDCK*pGj~eTmwsS?*d|CG1l9TR?>euB8nSHF&Gt|CR5<g8P?<U?kOW}FNk?;Tb&NQp7OeGqJ!+;2wsjx^O~$Gq@z_j`>!)plS4fvVDmKkUNfA`D{FA{c3&UD)LlTb@(AbWn2Ln0a>gO3i6bWfPc3UJJ;SB=-F)-V=KYcGY=KSuBOH%8hAuO&i_Uk4<kF{0cp){OIb!NhzHb+^{fv7tnO_teqs7rfh8WP=xK%<n?*stio8A6DX502a1#*2BrJz+#X08nZQsijh*AL}Xr%rZ<(xMOBT6<U?4SYk0&Xa4V<@W3$6(7!+MVB=0BNWas0GejAq6G?_zPagv-E#lDJIo-1u88_yHfhd7&Q8;x>D6OritpBZc^b(ZeYORN9XzH6ZI61wu;;ho3a0pjuQ<E~39qXc-fzleMokA+*A43agSuNRPwqnzs4Yp%>MM~wBuN=m-;@3DTZ&RALOit4kNPA{_=+No&l&}79$k<}RH%=9@`jdN;@QC&v;(LOY!}ox0AxK^cx9L1k_(Xb=K5r&w;Yb~Tzdst<>jk@%d~)CY<lPKw*#KA$vrCY{mIOpHd}2tPhFrZ3HFa5J2WR@=A3>ic-SNQ%ZfsqPpx4x&4H&(*ayBblG;NK5Ce_ba(f<Vq2J0nnn#d2`oih8r4#Nom9!0p?ji|QoF~ctja`sDCXE8MBgE41b!RvZc4J}UK%Phh9Jz~tWj0D~VCbUC}0oYcVVOBP~=$=O5lX6`EOwIALrOStNR6X>}i`myJ;cZMeD~$7#bHfk8&qF=v>$mEcz3)GPNP~bp|4$%AHUs*UTu{*?oA>S8$?>vV0^)otL$aWm>Enic5(Jerm=t>M{vx=k2~`SNwgKUU;`N}6p1(uwV-h=9Sef%EP@Fu>M9aTJ3bS@lX$H4`zXq+=Bx>faQg6p`$4QpLc@{R<h*@qRm>x|2xDyF(`k?%3ETI3-y+1YCa{2t5G$eK+*sUO>&jhTx9FCM^G}8-UDlQfAsLiE!bWv*5WBjKm|4BA?tWWV@o)ussN_)El4b%j9uJKB-a`({m?8<!+XC77w3-Kc^UQIsk!P8ICN$h}QJYB!0Cp@yAen?m?Bo@Q#X4+r=BS9D;GwtjNImxbXqj6Z|GOeA4tBG8Ez)VjF*u83wrF-}Q$v~u)3$qVe+H+TTPoso&J_S~aKx&LLO@?ItXKNt>`hddshUFlaek+>v`c0n`E=FP_4y|V=AB~E2#-1QBMkvaMP1s5gfxNg7hpVyRj^&bF1)X21Y-Xwp{1XLEwgukNtG-x`2pS=m`Y-d%MyM;fcrIaPzCJROl}mp~%1y3ahK>_T(e`P$a7grTgjdX$DA@6oQla28;I$!Kvhl^-W~M^^P9iC2n9$~gL-A-w)?Ok7lI4j#Aq8XoLWT~{9%y*=J}&Ogf>LQw8(2C73gfhqa6qDipt5~b%n^m!YCFIOxsJ}IzL#GycZ-orExWI87&WUx7BP4M3djRIUkG?A3%&j{V*TCNNA66TP5D1j5t^$|MIqVZ75{KjO_Mq_2;jNgk{@D?0jJ)f{!5agWZ$UQbI@lM5HdzBJqS#u^TluI1CD&O!~$gf$iG0GRT}7qaKj23ewX;0FTnw0r|U0m;*A|^yG?u_LXl^bFl%hQ=)cf{lS0CY^Ga~VGz^S&Q8_T1F{H%et5u~s9jIjr6?>JQn&iE7Lz=upk?6e2I4&B7^WV~-6IKID7aXl3B{kfIkz6&9E_kxKkz34~A(c9oP^<G1Q&gM`GC?u4g>`PokOj*uEM}k5A<|oO+rXR8Z+xiSs@iPFz((Q!{5Pss^n?=nl18e>fscF<jSOw{JkE=t5|GFFh!}KB-y+QKY0P8z|4TlXlb1v|$!#@l)g(RDe7WhvbS(#1@d)3f2xpz%oFruBPWu(q91brvzAs*`QMPjmyw<1z^&EudGA5qd-;q5>{J?#^+b~K5#@pi)eb&fqt4yvAD9ZiQW$K-$OxJ<uWL+UGT&Wc{!YSKbD32C6RA!Wp7B%Z+rZNEuny<taDr?4O_~9P7W%4J^gAKr39e4tef^o81^AjcS4o!Yf%pe764|kBm1#UKO8&@@g2^t2m<|&GT@cc{9CYnRZwroykP6@GWnx0k~8uy#DUo>OK9M)|z8>|(yOJi+PuJfz3eS!pG1bOZG+R(pJf@D_={gB)dK50ag+LlL6)$8*(ImAVS0fJtY=a<ra6FB(bAFaCO85?@RkS*6z)_Gh?oHUM%B#G%|rzZ6~+yO_&?!bw(m)+l>T2BF;tJ-;WAEHT)7RQ<$Km;!hLXyB&AgO{D!W3=HHpQgnkYTm^=oSlXif#r*4r+Gi<-Y(5>p9RS#|o1^ltNDtM710Uj?^Q%N;S1>;ehCHB1$u%c|>l5dk!tLfV+DKBaHrN%D_L>4SayK70DL4D_nwkO5eM?EA+@^Dw3nKn#L_T4EnpTT~2Ij@G<l^f{;7VSf}a||3Y7jz3$*Gf9?hrZdlrYT!#HoIwjN-Q1}5rTN9J05!?tio3L^PEBKNymff5Xf#r~Frf;chIqYY$Bh8u(F36PUgyVfHG`|RP7l@+69!N`-XsPRD@mx5V+@{yfq|$E_Q;3#>7ptMNS$Nd|_xdlLg+^IW`DV_V%6yS%(GFPM%}B5ZoK1r%%YcaBy9ekCVzvMo3_lUtHFP&Z#KV~Z+7=w_*)yv}!>O}2E;X;q4fn}1t|W^A>Js>xAY`NvC`T~DUP+m?MxYW+0zUngoornU#;Q^@dpNFFW5Y(^jfVp&n~57x`;7_5AFs|xvz74ne3O(+3Q?6B1*~RsrA!U$+g;9kj()<+?+KrXR!#_1ibCF##)0@Mr&fm7>#A{IMj=ZiB{#*7Mm}!lj4Y9ElSRW{Sv(>Mhqq<nB2YMSIu(}65A0UqCijD7wbUT|M#GKwx0_ICkw%R7jg$jGv|RLYC2-D>Da15CFrBtRZ6WQ}#!+1UaVsKi-|>vY;aw#Em_E_rv)c+Ql;7EzOp&bh3TcNUZ9J#~;LvH4To#LIsgxG&{|kji>saNv--k}Z%*v*?n9-k}Sd`m*<s88+5=G)>EO1JT6;g5B@)4+&<wR$qKZSxGc}^%vg9iWN7J@ZP@u80wsy~3>Ai+1}7(k@@)Zo&ce-j3M{e<oK?g|p`()hHzxLEb7dW6jAE>2e=oW!*iifAZ(aS25us&nxd>(pQ?<t)anl9N9;PQoiiEB}khSo3!&-n$Y61nw^204Kh}?IXfbRq}$dgA4EvUO*MNuy$6HF&|^;+h61e<@Ar?eon=P1NUX=h58VADQ_*vjNHM`u9Qvi{V4M2qA?iR^m|Mwwe_9k3a=-}O~;+1sL{ocd8#Dg&%ZDV>%P&wm88Hl{nM+)pwRYmX_`{_E(3>M^WN9*Hf=GYA)ry$*TFGzmyQ5?Pv~(+)>M*?>EhE3k1e#v9Vs)K8`*1^SdTw3ZR34ta~di{YRN(=%l0J2>*^I-tWslR>^|<%A=dGLCRC6m))(-+G@)aw(@<APaMqcDz$jmJfj`7?ZUm7YTvW|bSsGGQKQNkdF{Eivz|7?l8FgPB6t2FW8wJn>{p30tU<k%t3RW%Ttwi1a6%Y)V;>0QxO#q1*U~Yh}Q#fj^RMdqB>*#;CLk>z41!@(5i84Y<tsD0u$%btL4teV1N1n&zCwb~cWABG(rAAg^_4{VwuF>h9sN&%%hoi$Iit<gx3{e^0;0_%J@5iKl+a%Ii>+kR9aon>=jamC-CK)0A07Vm}Zyf~&q<w#b)Pq8|V5A~a3mrj&d>l@PB(I1i{1UQ>L-SV^8O}ln`A6D&L%SKkA+uhfVed)=bKp5sgJUKqEtB0UqkajJc>nTdSSJ@Twv69ma~hV9(TZaTHMPdxClrt?K*zkh#qcV4qSaRGcZJvNF5K@UkzpGdMN7(xeFfVS@pi31DT40{HG%5T6NN{U#t*v;jhX~|w#qVWUV6`7%*Z#%jW>}ZlFvl>+*`L#+{l<{^7O8b6SgaeKj@z9`Zus_L8>LD0+K#f*Dio2#Hxs2G%gZ{NI}${Dddbbwc+7tpXZ;G;_mLNqs|8-987BltC3eUGfvI2ridbB$Hz0CFbtuZo{wU&-gB`)C|z{v%b}F<+g4;ckC%bEopMDRGxz+xNj=EPOWRnVr04jK9++8ZfW7HI28UJrQ?E2=1QjrZl0(_HR1Xi=YT0NX%5;Z26iKcS86a;^ZG2|XmHX5miBM1=$}%89stv1qiArR4#2SMTrL%B<_q`?5LTbLK9ntL}RM{R{0IyB8a(13NDVCFe#OqB}dyaMkq(2AA204nihiEUt(AXrgw44NIXj{)}<I>|R?EFGqO~*OwD>I8G)VSnej9A84_5tI^ZYq3C(?=mNcsqPBxR+C)6q>MkP~um553`|3o5d<MNpN2%fjy)qc|H~Z7071&UAK9bFGk1sCD@m+CT4{#Xjk&mhi^4_uU1{^Y(I~tFZsWN*^T*M74ZV%CKC&NPmNA7fP%d$aOtBh%Hw7<3ou?Nf@OI5waEXCJMX$$C<WwjulnAuj|RNcJQ56e%zCd?bwZN80dZ;VSqFz)M@iv5nqE#cln3;cKOu7EB4|uQ!=zh@PR`fJcrLOZJctn#)c9to3JPb{ybsu=Q8e+RUYw%MZ#9RyCIHfI?^F-+X>f4cKab{rm0U|*kAfT)k$po(5afx}%J*f6CP+Zsgf<koU}$JFR^>u$IzoG2Xkskh?2*_DtDtq&`MaYrv)2tuyl0^6(*IPY6~*bDW2Dp;gTH-2S?w44CY$JV5J~D$nK}1TT#I$5q@P?&0n*h{A63NarF7LsuymEl2$cF@ifQq<i1c56P4t;)hbY5?34k4hD2$F8bxIESXkKcQjbATcaeZuZY-6<^28s-Fmn5L%spM61ypm{8^_CYEaK^^koP4+u^c>W)C;!>pNpYQPf^j)7T9wu|#m+MCFs2UkduU6LiJ=Tm%Km@w%bnkIH<P;GHnRpeqJwL+NBlPT$FBAQyA3Gazx0x2{<ISGe##jDU6v3B#hFMqA)JbpG(HbB&c4_YF}O4f%AQ1VsAN)<k^AUgWTSb?1fm-Fa%|$^V2>q5)o*bJ4|PHS42#up`dG~|n7???NtX0sD06PR61kT!s2cFZ@dT<<mo*Nm1R@O{I(vXo4N12}1+NebuswjOtN&xGsjiFCY%2X~;c#eU9x?dFE<+x8taS)QdtIXY4@i|6Y}9<+k?uMf8Xo!FuyfB5o<IP<TU09^EsG&?kcOCv_3=A!Ccf>Up?<M!qQ<Oqj!24!YU0p3rzp+5|L^IWpfRFu4KKo`VClOgXL*l%a9E34_)wj5HdDSb1%KL7=)F^QcB~`MUKBwSL`grdZ_@F%joWu&g?K!nzV9M?p*UL~%JdDuffZ`HBjkx4OSW;v0m+{ECHip~>u!`nft<Gr5c8af&N|qQFLiMDp{hI??f!zJ%N5~81JKn-Jq8g_qP@lq3XgESa`}_%v31G%mO)u*eOn#YpI$Iig0R72NtCMKTC!L9S=?w$&OZ3}^A3FOdJie2>5LQ@OE>2HY;ES-GPWHQnB(=6)0{1FRdv<Q`HU+w>syWn1#U6TUk_6QqJz^pccOqt*@i`{UH!#8u7p|(Q%*`2t27ZJ7~7aB_4`=0dyj1urZ@ThW2nX?HZAPc8yxyIg8!$Rv!nAM+LVij3Dyqkb}H#USovK5a{#cAr>h)(SNX#R@1^A1ub*6jjbsIjxZcibdYfjx?gWm4k}XetCu4N-D#V0x4C&58X{aH-g!k7i`eLOrDb?0TF%iP}($+JM#A(LeG+~1<3{8cw`2T@)T!E1cEM3G$4I$u%k_e8WjVJoYv`KPNy-#~qRHZtdIsw1CS$y8cGt+<pO(P5hfs@${H$xyeY)ro#DEUS0c5j~{wP%3F9W0{16blb`F!SRxRqF)^2nYZiDGq@yhb8&~+qPORn#|roaw6z9jpq0X<#}i-RdKh#^cM13;PM;0QJ!J*L<A4z=J|c8bPDdL#K@!%{2v5ixk`_t2Q7RIODO;MP(}<Dm-Cji&+raKOaOfGYCzYB*<>a6;Dn9r?(GO>Zd4eEmTI6Z8JF{_Gh$tHJhL1T=C?z2RTn|(c*LXONpNPZ4ekD|^b`>S2_RUaN8JzRD2$}}rX-Akf%M)mp?W$vCi8v8u4K*}x1TgR(mrl)6yfg8TH^mea`C7|rmukK$TaTx&itdpsK&9TBwdQ~Ty`TbI#xG}+F8Eb4S^;Uhjc^7v1A3@yGR;Z+B0l8+sqzjz~LQ2FI64Mxsd1^DBloOnL}sd1m_OMISDEzmfP-+S6Wb=kqi<91La0&_i#@JrArYC4H|dQqt!5hLytJ@JtiC(yi`dC+J-tKWF3R*sI&+UWWo>=>!PWTN~fg#8>M1EwbwciSM^9u1(_vb0gCDm!H_m1rQ%<k(=2lujd$N~z`;?d)ysxL&<|r%RGBU$UczTBE$4b*B##atPcW3#o+nnX((tC}lyn7IRyn|j^=FWRw1Y+wgjcmpCe%||z4F#d9cU0WWMEPe#?LOLy-OMK`=O?yplkYvTMYE_*M=dXzBbUuVSYUPA*BBgq1-WZQc@!cD_bYi(_9|q!)O-l^>RXjjAflmBJF_ibyK;S7ybQuoLZ?{98aq?Vyu&eb|uaOOpQf+<R3C8euw}@F^?2>VNl$#(CUC=i<UHdPO!~}UY&lega2_b9bXdwNrYo02VC<9Y<Ej7Qcac)5U<hC6pj}WFSvzgKrJv$8c4C<(vTbb-UouEp&r{bp2SYcUicDVF$Th^W;eob9IuE+w#k2=QSPpn5(O_`uyY<^B2cOGg9b<ji&~bugg{4O9rPz`9C9N$5vyf=zYs<IlXrqSu0|+Q6i3jOqwCs)^`Qcm$;arN1}-yPas{$GV1fJnaP8MPBtq<wK0|5I0`@x`F={6jA%-bSz(|UccKXN}WUELBe{vw0+;6DS<tN?(upfk8vW&sa(8fULjV`qRP>79nM)NDOSN3AsG_Wk9Ll}#XvqU%=y9VL99q$Xm6kqZ`)INlsrjJ`bP8+*m()ca<HkU?%xM~^^1hzZGFi1Q?fK<hkvO*!z^wu*MU9k>je-T+6NqcuR2`dZ6Egc<E?z6m$dWRm!1HLth^W;e>=4ByU{@KqEP?iuE(e##MMi9(`I%?88ixHK6l)HgbqsC5>sHsGo{>AZcl#kxy=otyioh{*GBIJy>04lu42j8ZCd6FJWtz~i1+id|h8;XCt>O1x+lrvz5W9PE)nf5_J=n-78T^I6sXc&lWepjG`*t$Jbbn>FBDM*ln{Q5pm9;xKQ_r9)^WZD9VIU)74f_S3)bb@*aWTNWRB%|d>Q7XSp4&Ueqb{8*F9UBS+<DMTLxO;}TsdJp5E+AZfYzMUnyM)0%ndt-%_n>HAP0x0hH(~#kayl^V^~r>3W$~%R4boGA3t=}x-yBN{E!i1^O(njXM8X}&MmDYqX93f;%2sL;bk}^wirqZ=0urBNO=-8D`a=;P$NwJs*8rOY=^TrK7nBhMO~?guxDtV;SVyC7VS|r{N|ot}7qGKvncy3jOSwn70|dr?p#J_1E1=FtTuDM%p|N39gR?oq<hM$3zN==<)o(`cON@_VwhgrT_0Vi{6sNly_+``JJddOXoouG|w!OXTG|)EaP9H~kpDk90AUC(=;o~Y#ty*zLo&9TMGs0oB6nPJ)EYqt=iFFck@nZ2k%kcWBqExIVak`{W;}n5TVYUiGhdAN~r-EkSd?S`MWUGSNCK-TglgSnZW%-tKeb*CU56t=2z8g>L>6`F(3*sA=C?*b_bbwfw=4Mcv@cs)>V-3)&BZsUp7>X-Qq<I4oK9^)_F$cnR55(Zv{ewz9HgW-8o1*g%@;>I}o;aF@2D)&8WQua5(oT%==e2qCHAW-ir6;?nUvN<+vYiP(B@5|x?na5aP>%l;@o^xk(w)bn^L)Dv+M^#tM3T|_DnG;O(Mf70=_5ZA=+*V-+w5#@-j9UkmzV}6lkJTTax^pf=uXlLC<=DQ&m{3NhAfOIA?Aj7Jhelit<%6FY(DK1aONP5!sY{yprDZ?mWf_Wpx#h^=wT?t#D$1G5b3Uk-9pmF$#J%*tdssNAN*ce$PNa;L*Va`THEa}H-(+MJH{{^BcqQQc_RtMa0P0m!Aooe%>`oCXYY-)@YS7fsEWzEY0@2GG9{p<lDCVzb4UU@^dChX$E>RY=K7r~hO;9hAd!R5F-CP`RBnFP^Z<HMw4<Jh2@^i_BEmuL^a%iN(ica>pRj=m7$h*(HYf*j&7uL#5swXR-bGkxQJz9?hAS?~eaI)AZ$$Ac8l)?IcDvqqN^Ls-joJ>=5S`JF^0$i+Sh^cEo37p$yB>QC^u@Aw^TL++iCvadqXFH$S<Kj1gEq?^-klxItZexzxDoQNk<+o=ZG5hie#}H)ZFvGmQk7Uw<pJp@&|NLo2S<`<O|5ISPU18<(LK(H>Z`9F(xSf)O#kc}%&Nm`>dLe^=L5y5rK2cQuPdb191KkGy!!-y0qOH9mP>3AxPNgBlc#!<$piW)W-3FWNU%PCa~v{!&B9o7wS?~FY}F%KCZhr318gnexh-P5&TkHME4{sTpq>~~9>~DYD&<@9=g>)2TUGAlp#VvPDHS>hX7mA2Zi&~J#z;&WQBxUaHv(DCl9JGP+T{>8<zLZ8_{#DtrNo>`f)i1?{}jXP9nFv-D=KK%?%;gak-4DJEr}i8#F3IZ+^@`0OTvLX<wSp;GSCB&5eFc^EtaFm(P40XfC7qxA08(#Kw<PU4#!RW{4&rsZG9wa_bmqS<-OXYfI{#|c&b5SS3aJ2<>ywu7F>AMmDiOs3Qi>617au?f!4-4M8JDjwcQnt3@>h^HS`IZrP?mb=55^|c&~nrk<PuYKwMH)^^NHpI*Sb#Piik=qk-Kb1YX;+ZKtRXqo_z_;z+{q8p|V9dM2mmk~^Y9zS(%K;c#XADo0c?k<Yt=YeB=~VcOw^f5{&}^0Lyd8}pK_SYcX_``#66eTXLHu^9lJ#sN6Dsyi7TJX~J^#YId!jE8a>6P@!}ZD|lbl~D;mXc=SdKN@!bW#azl2ti8QOl152K!s{|88BU5s00*v0jAq=f@}3`Yj`Fa18~08A%?2OTQ_53cdSY`f3PJl?D(q!ja#4NTJ%auC17T59CR*VOPDI5Z2r+H!e_$iR-l3JNlBVU{%^wWFW>Pi-|(YT&oz-DkUH}eD7F>t4QcyfP^Pb=uZ5M|P<m4TmbnpIDomOddz}_wLiemNX}mK=+)>ZdLRj<OwEbP($H=^Z^@0dnl9D+kmw-T+WhJY8g(aVjvzC&ki^V0w$p9D{ldOrFlSb2%hAu?m3@~G^3_0WWoS=TeMofHP<e)(;#we}#G^K4eu&^vpshZA-j*WMJT#&7;<aDfr;Bha&n8E1?fu~==qPLKMY-OD|Yx-IrpzE*tRddCx7BY1?Dmmc6Kqv_KI<XPGV+l67{IxBA{_MD#kAa-mA?EE3YqWMv5+N+F^rZq;eRsDT7zsRr8;l|>wBy4rSpJ0C<1@$}1MF2o!1EHQ27fK@jhc)hInNbxWJ2cohr1-2!tx6@aSEd(!vn3Vl+}Z*RArd^M-7uYi)!#^{|qGQSZ&KaG={A`W{IvMES_nroZF;TMt`lXX)}X^BnO9x9CuWKl5K!wW?<mP72&kx`*I)|axm^ma0$j<A*@jZ`c#&JUa$rhhjYa`$)Sxwth(AcDsj|Xe4H}Xd=y^)i`?-2q;E78(aWJAzh}lJo*Ak#^&n?8Ysn5HQeIaUm@dWP6$=y7qv`lITf|*{dPyyoPIH3#{$UL%P`y|?U;|VeA4o88n>FhKs?a5}n5XAd_CV+`3^-7PsG5k^@A9-nbd9W%M?Ep(w?lNQ2&c9)Sd&hFMUj%H0(}Y{Re+b#oM5$qI^N#hyfR2`>{i+RlSRigw3=G4ZCCZ5190Pe_~64(eb5V<<>k;IEZ$`v2WYK;tF2MZ@=j6cKclR+fd08a-h>9(e6-7?pQB6MO$5AB;H^LR8+5-BTgzEl7Z5=25zbQm1W=OT4>k*5n}=8$sH$G2^ALHsN0o*Qh=Sz(quP+uC-@0X=sdXsA>mQuF<vK!@Q7vyX%!-WT%0BC>hfc{#9x|MKnBu{YjaKpS%%R@aHlMNUq*e7ZGb+D5$n-2D!?1nU=o$Z&8kE1*8(JaGe0E1KL@YTZQ+3u<YIF~jLL1!2H9Uw(-5<DnX;B_n?T1S)mRu%aPjTtzm+o{d~pi?-ocv}hb~Kyw)}d41$k(<E<Lp3UikzZ@0f+(=VGgiO&?wn+}8n5;yT86#;ANB%-~y;00Gg*ScA#phv<DU<u@s(x`tNto3-bXWC+CA&=*a?ei;4IPq>pH@SX6(Gc&|BYa3KLWM1G(QzqSWwHBO%w=XqolpOdGme(DT)E}UC5;F20FwIXRmfa;;Sw)}|AACl$nvH;nQusr{l6=wS_1M1S5By9c5?r~2OANq)1uM1Rc5T2Hc7-K&CPR?g4&CF+nV@$)aBYJh@6OAJgz`qo0-aSVb7Os^DP+2>ox7Mu{$D3TbD_G*_*am(638ZK2$Bk$p&~Ye0+uqJ{KIoS3A(h|s#%qLwH?qhYa%5`f}@Was<TK%GMf6mtyPtzM5#7Suf3g2?LYxTa|W%2Ef*hcn>*<#dZ-7vdLE5q6d4V6HV+gO;*tG#U?@1PEkAf`71Sf3NliID!3CAK7E~tHP9!+eh;GM0OHHg}{UH6#0V4%W=#um+4u!P{WlxhDw^=qW`jD!&TZ)nxO<*VNSWQIZxOl85?@Pz*cij*C)9!u$weYpN*Q}s4{x8{BZxwoJ-CxvQ7bYI_xaCqnuCp?BTBIOJaiW|2xl9%lteqh)fVtSK2f;O`Tm<mIhHopXltO3nmiwoSB^wD5@R%XJyMWjyVC9bC<xx9phyRc@#_<z}peXgWdUGulWc|Ki8MzlravS>lAL6oky^7P#$V^^>ICcllB&rlNANP4aSK$u#E1TZK>BTTLf#c2pPTd4(bbMbJe!n!u0DwD!W2IbN4$kclMS<<=dO}aHFI8ClXeX2GB1D43s9pAh-x5psA<DO}mL@A)caF3e<{<()tg&X3^EaC~tC{7WStxE3##;oGtVDSBZL{GXC^ni?+cp5Xq+w$InWrV72M#wCIIa%w^9-W`fhUh!3UBK}pGBEpO7dAZCN)HJ@<*Y({ky_3k8qZ3NcVi4Z97lB00Ell@&ul`3r1?kul}Ra5BgzyfV4oK$pb?wXw9ir(k~-}K;}&?KK`m!n#Nm{5-xM`rU2Sl@J>1;6ebm5`pgB!ei{TDFgVdY;o&>;0QzBlv9HX1WW|sEl>lY^92ydfIS`XI#60{|?|hrB{c}7Ex}>lCW@=e3D%2sp7?Ugg(@=ad4GA-w%p=u1IFut6x6|rc(^Fiz5SnHU7<23W-jxU{;M1W(L4_dv0wTc!voBQo@W$S8np9Yh<zmJfTZMFNK7yo~>|f)uCYBjGAzHeyFY!?HO|nEX2BQ4gn<P@BFg@=hX0B1C5|t%l=gkB07B<z$%_){8lnev2*|~fPw0i~^kg^FR_!})R_S1NfG&N~z&L5V=DGOyPQ3nf!@!n?w(Xme*jKS+}B-W<}b|55=weRA^r=sPLvgJuVx6J(u%IJ(Ij0RR#4q-Yd2DC6ir`1TgWHP(MXAlIt7rH8{ZY38;LJ+sq0oKY-xy%eeSOSFd(Gu79Cm*&B-ThQTmsdFYnXg3JgXV=S9+H<hb(8_31X~lcX&?~N)?DK)isc#56qT=Pz_u#EAJ1Y$Kb>2Yka(PQlU8KqtIZ~6q-`2^^mi_1$9b}7zHhdkcRYoQg0>a$PNqS!=ppJ(7s<904-Tyc<WrdwK?^~VqCmKgnWwKH#aZ*W2e3WS*iH=Tl2d*NSi933uqR>1&V<xZ<CJ%2ne8@t!J^jNy))a9Lbu(=OM=1(F+_tHugXnc(P|fh@LSN65K0G)d!alW2&fq7@@zrFRoed^6DdHi=?$R7&`5fMq(-V^A;wVk$bXeG=#2URcvZh4?MWVhCTayqC<o{2*8_L`k5ey*sG$4x&Ul4z(?cEYnTwl85<xgmz9|VDdEj=BD}xjvM}KObm^pEqAn&xOnQ%a0OLlG)zTbn0j?eiFkV_wO&I|+mi6C|JKh{*&y=_!<#w&tf<K=TqC|*<vcfJH2YoY_L{!&uQ8<0)a=0;#vAR<X2g!kWpuy>UbH|WF6`(d(P$iZX;2W1u(-7oLc8k)Z$_Cx(^h7Bgqn3&{SBTB;|@)36SC41XH?V>X{A{y|UQoQ{yoRg~%c&yv|ikJUiuoI0tRbaCCQ=$=E3WbNp|Ei=b$W3oNitYACvoSM)rT7^$d33?`7*A$k=z|t(CVQ2RJEcyA4;8waW`meH^lTEx#J$e^2-E$H(<9{=>Xz5a<kYsA9z+wZSp<$7U8?mU8dH_=XrQ2p;ymwysp<L@`qw3Im;of+0aIEjp0W~cC;)lvJ<=tWtOFyo+nMv1W?F4(f0*5xX3Jb==qwDS8C&o+zf3%nE5mW^)8S@4>B=kn%7_o|c1p(Z2Fv?wXG%KZIwjK==%_Tt2`M4;1r$W@mG*Xuu8uTpDcPX?a9aA7Q7)yU#ts9q2p#(9Ci~byLBrbDA9vLc&=C*oX(OqAItWI}S3q>=I>8_dA%$_KR21A8dtKDxIq7av0~ba)M3ArHQ{Qyr>gV!7PqOrzn*;!*1!!BvMOI~oZqSkxGN4E|?HRp#rX!nA1)djMV(k1`h1Ha$n9cdPX!1;FsY2dc)hA<GY<uBqTL-<+QbCdHEK+IS@#^GDgq!#rS0}lN4lqWfBr(sDyIQTa+8EM>BD!EZB%M+CBdZlxf}82J8o}6!w>i2xv{b7&9x6XZ$l}Tj83@J>6+u?jPFU$5o<?M?Z!#uW)FIB}kL!GvVMVj~1a<P*RmQ~jh}EN3Rv~TMhuFYmthpZN!*6A^{acXbDDylmVpCiASM+>oBJxIUh;ny!XltkaVUAi+^;X3P%ub=NQG%0=3e>B4$@(iB(_og;ZB0ee=b)4!1i7K3&p-E$hmJOsOU|rujvPj42;`!FG%Xe$%3uA#d6v;eCqF|aQuvf)DxFPKUz6S@cZKgmFU?tzt$_7FIV&&!L<e<uKw+_A!PfSr^qQ8g`@qtyf~mORmS6_pA!^H{VQz#0RZ35iTO#P2et#3}6C!j=l!*Eir*TO~C>Zn<nnhJ5QQ`=@r03~rXqR20vxPSkq^QP3-Ua5C-2K$f(&fKTTDS2kn_xsZL;xx|n_h545E*q`%tt<QTp%|;1z{}}PPl<b2~rZR$N}wotDCsGJ+XvI=S~6T37@m2%B@Yru{T(bZ8wLaj^q)yeiIC!<qjDO0LQ5L)+?1tP#5KATEZ)>H(MJc;TeNnIGttDjm)_)Q06OD;VhdbXg?glDa3DoBZ_`HLS?Tf<z@uXS2oAW@kgvxu{Y+?YQHOt#3bZde5tZl$4KhAN>aZn%|_oiZ6h<hI8e5qT3XHMzNnGnc6Yzt*Z>%*^su|wbUpZvd09((KQ+!sMTysEc7PDh2>tpmyMre)dN+k;lb^)RDVoCGv)$Odtg#zCFV=CxT%aGeDs{-f$i71R3L@lY>VB!clB3T20}ZOtkv;nkAIX7;EfiT}mX49Eb4l}$MnhQi&yqO5Ybr*DQ>|bsoK@WQ(R@qF9|sGym+mk6;}k{UrT;Dzjt6I)a&(Az&f8RrNkQ!6t5_Dw|Hwcwab#dLN|0y29A_NNc`Ex(`Vq~|oki$(kT+y3DS7C9XvE*?_MnJmYQ@|{yK!<99gVk@fT`%x8oliRweDdw*^U(bf~f-E`}&#a`ya&el`);mO=`IRky68sS`!cG2UB=hTIm+A$2S8$W&a*q>7zx=PDKel!0>HD9s~Wthrlmpjl#GAU$;Vl!0HCrBVL#R_$E^{1SdTytH|Aj4GWrrcSUs27czM45P@OeAb`SmS#%vD`>|9FlY8>~o~lJ?XeLDSK_qAYCNcy=oNvxP_mZJ<Kf!tH)22DPU<D_-cSUd?$qg+_`DYa5uUc~8%M`hu2OgCre0A2#CZ!4Uwj$Nz;dE44e%;^4g8)rFShKvK@Az$Yd)~vL1jSAO^gCl|kHpJe7~1};1>}*13ua^_V4*i;>AXd+EkA0IGssjhG>u*oyYKPauc3-J4w&Oq(<aco1eN@yye2~guuYTO&cKIFe-+6v&z=Jsi|8pF%-x+UUT|IGEAQo!;CU_n1ag5CLSw9kXFoTVYI-k4r*r{4vLl3GrqHCaS_*VQhyd4)D(aefAqfE_`*rpJvlv^Kef{1}3$VXuxyh7F5OOPBSXaVw^#GnL3(sLDsTC;&IX!P+XhZE=NJ(Qc9;(S7VDr3YN1gEmqvn0`8P(iT=^%pp3Kil6z)osjDbCNfwn0rB-UWx<YoSS2b`z~aV69c&M=PI&9`!52zYCkrg_~J6sh99idC0P;3LHvUN*jrq2%&_j!&WvNK0~SyF$f+FC;OpM<V{EL!A0H?rm+4U44H&~R5b{ogFE2Pa3Rh4OINMkre01`>wi=jvg22gLVP-zZ!?~Q{(dn0{^9wJ&1m(!7`oOy&|dYHgwvz{(T-6tWsh7mVJX|q&@cjt)>cBfgh}jf;Q3_=SkL=V^=kIA5wmF2uQ&9!PJaHc2CPoNx&Qh$FWywveM4@`!->ht=;?fGG%{Q?nE69jfRxn>7v1728z1AV+7~b4-BsUg0z4VA4LzIw7pQyS*0a)LPEF=^BDWN!W8yo_f#SY+(!}LiQDqgQ^=wV%<{;Nqj+eW(Za~gMq&U~zb;P?DY3IIubdqXjmTf)7&=l0S9ZttoN7gt3ChO1{$3)%OYD|9QExqv~i&(`+tq<;%%jfj|x#W3#KhoIFW0F>^zP?3B9RrWE^fw-GL4koKA~KpF{NGujpKvGc_>;^0XNLx^l~dnYaH9aw3oB^=h$E9Ayy!b|js-###YI%o#6?W5u8>>@W@ehRWt+TYL#IJJx0p*GtrdvQ8Xc*YzNnIED4JYsH8y6D*1cu2TAdfC!a&b4Vr7Dmp$}9(5*4$1f3H2G*3IyirK1`dH)-Qm>}e>7ln5PItT=_wp*BGjJ*HdgcwAD*EjjP$d^^1j14cz+iB~gJqC;duI}*=g$pbk=GI^}6V%8D!`Ssck^>wVMe}nw|sd8Ls5`#N7xRMCJek!Dpm*}F{vH3D<8$BKz{oi)wh*QUiFcOIQYkkM%if|=t2j_#Vs>y5Z9`X(Q>HxFRUI?gpqKX>NGkWV>3f(3n+5_1mG~!mnLjXBj$7(||mgdK~+y}Jo>=2{d{4YYuAb~iYZnyR3mxT(h_rR$%7WUnX*cC_oLJ!(k9v8ggpXuG`d|aRJukofwN8R_ezFzco9czhgVZdHD3_$W>0G(Q7KxAdc$j;{b(SN{5dhha-ctnBkav5OP!r)F;Apru{8+0Q`E>4a@pohyN>!fs{kDb9j2O{cT8JG<Iq}E<b4!Em$K#JM@xg)fbl3XO$g*RF#qGBvML)EF?2)_9wl`_I^&8E<IJGrbUJ{Ht(kT)6IkyH%YPVdZmGV3*_n>B&$5a@;bJb3fcjP~xfGoLqwS-xsCV}HO=ZbimuSMm%Y+E)il8%RoJa{g_uLjh797+^)J^dv%E*4H+{I+SmSjJ~_NIY?@{kD3bYD3dij4T-ElWS`t>Z);rGHl-g9ueYN!IQ)6CU)#sL%dhRDCe$QBVsf~BS_sEPHZ=4IS~y1w0K8(bp3x5{@n!T(<ygYrWxcEb;4;YK(4W52Z#vM;U9Ur5YC6IZMhMJ#Nog!RNIWavvh3@xF+KW*=Pw(C8mr#rG3DDgPpQ~x&1i-$I;<<Ra+@LKW(4|}y7(O>VCIUPNIRn#US0n>x>VyVV{IWql@%xk`exqpNSdF4xSoy!7niW4+B-U3uEwD)&cAnCbh@xmoeOvfP2m-G6>|15F~iz$i-hG)G6iu<#G5!XV2uyJ^s3eGhIDk!DvSNa<-ck`Lxebv5ifv>#IlhH$2t~W#L@jBY_7jl-3P^jUNovWbGq6n1tCj|Ox>y0N@0g3Vv;XfG$CvENE<G9BzbjRhNTqA76hDYfgw2q|K3uk#@}RR{jH1Sgx(1&_iD09O2xlMrVOrtz9G&++?*YO?g-=>B{#piD5-bjWyMVaRhB$<N&5{k$4?#KLC!FzFlCvxz|WscOQL$-Q33<AIGbBKZ~wZNq5D>^Qv=q9MsrG9biR5!CPrm${G8bVL1IZQ_1jHyL)BhTqPg2DC&6l_H4yG3(Y9OIGk?y2H)*A_BR$z9K}GWz%>`bSsTUT)`(Ach{z+LeqJxQ9VN^~AuqhtABBX}cgH+G){-6BK$mS4s3=|&Yb7v+A*urw0&qyKhc6Owsm!c>TV`cZW(8@q=HVQtEGL1;1?dbVs(bu0G9lyw58KwJ3*iolslcoVKDL{G$JrCBugfAj$Sl0-yOPA^;ws5@LN&=p2%ESL`lQiVA!Jut?*PI;fV%%Pe-D)O6aN-o|&`3G7KzFkdas@Bk1r_v0SR|PGp0b0;9CZ$2D5`zN-~cz_&7%&HM8EUF0zw{bSo<?4BAY<rxvQ#DNu}k1#|QO*O#wiHQ;c5cf~KwM0dfn#O|pogff}*kFAqnA23p_OYau&k9L-dnbRO(~9Dl3xuMpw;CHSFFUAUSqK<!uaOG8QuyL2aW+Hqp04sTe!u>~y5>jCu<KRXNPKbMDaQ9cV;Oka}QuI-<)Nu{ftAhz{V<6l8mYd1jVsW)}j+YDU>CA5vmtj56%^RGJs_+?P9X$KoEGBQsM4`rN0t=iHiNSR02!Q}qv4N;t~0#N7O(X}HBtTqVJSy`kHH$uz$4@os{!sFF-<6+Ze{O$q6%#fh)5FgUtLyHp|IS3l%q{Ge;TAK(`Wl4NetMHBTho$)d>I#QYc;HkeoRQ4od4<)mK`~3au7s4YP|j>vV`-76&k-a#X}ODgGA=XHvrWuWiEqj@mB`AZ5{a!>G3~B#DW<JdjSnH?;`drvj0M07!?HFARK&X88dPPcT6%7x+Kml-wCGbVc%q2s*!;m%#UoP&CN=u;3hom$e#ux%|2MbXvw_B2EmSRx7op+=!Dqu4FGcXqv2tYZ7laNuy|_*N)d~g9@LG!>(kej+5ybkxr65j8JDuqCjGm$w4d_Ivv01d|9~7_!+o9x4{Iaz$DQO{&TMmKVk3xlDa@L0sCMn^eANd0hA1%xeOgU7ZW3jq%$FNAO7ksidJ<4GNgVowId8BwZm%w|H(S5uY2S}>)u!JMfKMQsX9v%&Xm=TX&7^&ugGh?^u_~)XNpgqOJ86;x-4%j%v`DYx9AZ3iSTzSQlIcT4V%n7ujIy7<7hi;d+B`gjp?$bGY_5rM`+f~q?fSEM_9x7JoZA1}H6V&?-rb$o|${RGl9gb0&R38x`=0%cB5J+}v-+`4F8Eh$mVF$7{WV=Jig(}d~9EU=YxEAr^hd%Q(X_6cUc+sg$+z2;M1?FTGP)86TiQ~6x@ZU&zsou>uxch=2)sm63pSnCMao7~}zDR*eqW_h3C|AI(w_RtDS38V~;Qjp_3Y`DZ@cle2XX|2Ycj02ZTr?*bB<Rk6@__BRY)BC!JQy(Q3@244HibPMs9pKLMsWyax#s5O?0rUc(65dd?73pkgo(yYt0ugz@RBNjb(0LR8HnQ{-Er2enMkMJ4~yRMy4+dh8GDgpkDe8`P~54ZMg{y%Ftjtk4kS{2#b2FCLI%+m?nj3ZW;qLiS$qv)!FlrsVxY!N2?7?REt12f%0Vy3va8Cr-#eF<QOc+583M_dPVAgz)AZoXvU|=&><=q;F3cQ|UNvNs3H|GF9<B-58Anea(~1Mk5*-uVAA}aHdcOuRtA)Rtk4MNco*7W|u^!8DYD4<tSu&ZM{(TjN0!T-2ST!+w9a+l}dK1#E|IJ$kNWB(9Y)KUyWdn;T;g?}ajJD<t=C-@pWj)B8e%v>3rcA-Q62m<?Ke+xM<ps&^u;4eq#wg|k9h96>U!YA4R!ihD<SvUi1%pRDnZ3CaLy^Gp?6#EnHnE(+unzB3L0k*4AO|loHmqKZE`u2Gb$rIc4s77NR62_2Z3XPmplH)52D{xIWB-_^M<^vcdK)BL#oada@SJ+6kV7tm{FMgwC7_ITvv+Slc!jR-9Mb1b*7>1KW}efd#UAT#**x?EZfn&KHj`3TyTX_mdachTitf+y0`K^<d=l!g$^HET684H-ig#ohJPBLoaRF`h&{WODeTaw)2r9+bOq*GUpaSb4?XDwNz+>+vhug$gM3I*&_rSuKWRdU+1Nck_5E#shg-8(xg7q}*z2GT?Wq#vc8023f86(B$y$sm>B1Gd^hShtNt4cpnOlE*L1cNBh+jNRtaMNwm)va=a)^_n_s23MsQdb+AxU!q^49K}5i5U)z&ds2L5!^?h+!xQ#hfa+dUaDvo#>A)gjJ`-V;~A81Obv!~TtsqgB9MPOjg1DtkMnC1kbeHe$OEN6iMt_WOyL)ib#jN|o8I{G;ulS$j{~k85UJ1IwIX16Mz8+n_QYFo85Q99y6>zbGm)LfT^w#uI{Z+u;iM<ir2&sK6?v!?M2vVC%tI=3DA0P=i-4FD(yiT&0H-CQU0<V@bt)1CY`dO*>|Y=^)heQ~`%U%{QJpNemaeFi84Q9pyk+XJ6H=C5!NB7!=RC;+?+ADzz!ilnKfe5f4pcx=QHzSkTCZTus!TKxQSw(y;MU=f?OjQ<PLzYiLVY9k7J6h21>#B{64zmMSr5N|g;R3d<u?4;sFMPAg8<jX2ZT90z8*(&fJ@!z^@VDX$1Sq&-eVZQ#MR9S9_bSdc1jX9)rQ?xCFKgulA)-ql=*?2qn4dn4Bp^@4Sj%>%{(=eXCXCv7y+AbSz5@}+X!!X9jp?1tYeD_``ly1y<JglfO%oGfYk}hLv}O#n<3%TLd4~Qp%JTciSac1Q4)c{n5X|rl@NkcQ%KkDL^xiWda@%{q@@*rA)1z#wg8SWZYzU%dbf%nEDrR#8iloxzN6C#S~@_L177<xQ8v*$Qo(vjYzXwcv-;Db@TEhm5Z*C`1%@-Tqu9R43J9r4A+h}1f;3$SBIY$v^3Rdi0{NzYcgC)Pe*p!upltJ}$L*VO>Eq6cS_|!V&$E{9OW?P;9(PB0e_-m{x$|6*)V^{lU^@Tf(_r<pp>CP-Jqoz@MFvb?1gc!cJU1XqL~Q^J5D*MNfb9#Y2Iv=wZoq3n{njvV0^^l<o@a_@D0)uz)$Z=@osr+0Hr1ci0DudD!o35S1L6aXZ8mZ8q}Jm?Ma)q*YRb@m#ly8St*=(<+z&4Nge*Qrt{I(O%5u>o?dETPhFE|&&c)VI$gg}FR*Z(2#mBJ)n?oxjCd6LEvS653-bEUZ7z0rT7v%0vuF!2oRw|VQ&1<M;_Rk1AYPz~cL-9ex<69e{ui*57UCGyf`4sZdE5j*~e1de|<cu720$2CWeV`#NiC}>-7|e>kJv>}42IancOLv~~ds5!?ruJtdL6NRkd0$U35wO2~66Nhk7*fyp^8KS^9^56f8Nr7|_384P^T6w7T7%FYX#$u4e*#*wjyzBUHvv6d7LF?s(2*-$m+q$b9wB|uCuuSn7KE})EnV=mnAO(BEWG-Amx2h6tZjSzYW_Yd>b7I8OxkHBeIkVXC#}md-3lLJLLye7N*sCw{=~Z<zK@av2!(@-LqE^MYntFcl!lI_!kq?;z72irbIxQM28vjWiZ}w&A~&L+2!q^?G^EnjQkMd_m)kV_zDy?YH_sz+-;-!gHHoG;p{2%X%mcd<%G4}j+Voft+~+}P&<Bo&crOAx+_`sv72$+qWRM^T2gbbFY^I56Vs%7BJ49O-Vp<Namcvhzc0fNt6ci1YWkf^DjU^fqZT&ALNi0|TgtVY>(`0h_#hxq+&6^KP^LrLwjP-q<=!qWi?|np*%VT<_P4cId^y!1Z@U*)?1BhSs$Gy>&cs0%jnytJQF+u*-w8hpce3V4s%liQF{%~yBXXkr#BZQ}t?)~OzYHo1zeb&9~Q9WV`iXpHA0s3-V&`<N!X#|GLJ>7_>8$))vJSs`5qzuNY#mq}`F-;5&1O_NViXN3mkA}YnFM{T@SM8iNT~5{PsQS4?Ocl$Ne=}}|(?CqC0m^{`7|?LE^54sc|Nda=>h{%0<mda(gr87G39OMiKYX_D)z?50yvph3bNSXjl#n`=7|6r;=zQw%$qH$F7cbBqvH;<f{qsdjgTx*pY&3y>efyj(U8uG3LL^eXT1e+pSZC!39mOaYopmPr0EqKH?R2m8%NgBKe~*qKre6Zzgpt;sM&@Mf0G_fr+OCbeHhgbI34~xlavtyp^sPY9H?o)&QYAG`2t+~>-eZJ7WQ{Vy)6H1hTay(=467I>D-Icj6V3^V(5bX6Q0aV?3HgZS=oa9kcluBJ@#mD*b>&#yzq<EGgi72>=-$E0FO^n0TctTX9*4-GM%SJTyI2<!Ss~OXv`!@yRw#W|`M%Qn@oRPI^rJ`r^~DIkVVu-C?eDhk99aW?g2!0h-$N3jL;S0D&K^ej5C!-W%1EJGX&UnW5bI7Q^@V?E-`kG=)Yr!{Mh7kRM*@QG8e6k#i>+TeIVYU9x_4{iqueKSZ;c83$z!lX*CdQ}$7YPv&G+!%ZR>`?(INaOYm8A=@Rhsbr*xD)S2q*0a=Gt)#0!YvzyXK?bbC8+&3Gf0tvBP|0oIHMk^~?N(|w%I2S`AHig6{4-ydO9TP2{>e_QFa6X^_3ly!n{p>bz8IJlF?pr8;Vz5o~AN+<-*NMVeU1eu@!c`u=j)hT>Y);FI&URiQYl0<Wv-hGVKr+p4u_~h5>d`kM9!==Un{2<}rr@O6mzJ;?sKez-yxXC3(_Wbv-XZ;!>^#0foPTTWRa6T!$fxv4%qx?5O0SXC?0~C;4U>(xwPVLhw8?aXR)n}7YS}LPUi9+N__|B*6NMA0<zjmF}u}fED_1IcQDJOJ`S!pRV+lS^3op4SoAtXX1j8xX<hmTM`=-vFPl<_5{b!%*5;#u2sf**|T(A>)oNGRL>WGmZtto=|f#7AYF^B=y9&$`O!oRrf_1wUwH(CFB;B^G08pNr;;B-;L@OCr%$Iw(yOwoel+RRsm6uwp^;Ibd`^OBZ~;w+Rv|f%5OeoGu}e+Ho@WlOKeBms9Pj1zE8A?mj=ooSLNjR6F(D|IuLTr>SY3^KFFD8<mxHbVjvC3t_W#Hik^Coi3$m+msR#&_`C|SL!X@qr!r<Fv^Fo0OykuETQcRdU#+F)`(qL@V0Md+X`E>4l9IN@L|tPlLXc0%s#gdM#k~K;biY-obsG(WrSJ?9ejxXs8734>*Kum?BUf2UH-W{x8Bj+;h}@$AwnSztG{&aK;BvjjlhUQ_|?ZC)*K?OFiQC`KCQ4JeGff4Y8{&qx<m}X8T?L-Oe$kku+hfaNl5So31^K!o&rRoP^q+2di-f8ghbl0K1w?W?+zR&5RtFpvc74fL)mX7?P{regzu5|PY5e)70Oztge)s<NulHyJy^-l-;~e;bl@kLPM~l~r!!6~r!(r4dbB-MdYI^c&LzX|9btRu_^mI{gb@e`3*SY`l3EGn{N{(|usZ+$?+HmX3%xav!`5^~oDjFsO%@p%qt@wLxt;J=qmecY(n8JiQ2Fvn?7~~HZ)dd;S~BjvZVf)N1nU82IbC}*)l^%zsiI7piJ2`nA=5NOp|sZAmraRYr@~PvshgrM<)J8wYF$-0mFXbvOq{BMVGrzDHbn<70z-5!CBLI+uX-H5t8vENTTQSAi-()Jp<Na<9UP!{FU4x6Xnr4xqNvBB`~5LF;2tpDbd!u4mYebMv57u`6Qqjtbn0aqR@rQzYZ=+P*07xPQE42VV>+wR(G_yLZ^%aEq={Gkz%kbdJ;-`dGCp`kH^cSRU=hv<y;T=E)GJOE;iDoUZciQO`%&I|PhM9a6$QoS0cGNJ-L1x1jJ>A~vY_Y*Y{pZ|Ow`nBqnIp?dK&L`I=e1)5wrV_KB|YP;-;0cVDd*EVDK~=4jB!Ge(}XePuLw}`<zMtb)S|F1n|Zp)csh`^TbG<UCgJW^4;t>VR#mJ?sIPjZ3uEHL}Fw@tX1#@ua*HQT(Gv`w>i5FIsym@_19fNM$3;D6{o`ajp8#4%W8lRo(9C`GNDN4H9jWmYp$rmVp~7@o_+j;5g2Z48NlUc?&r4BE#8U)hC{uPJF8HWAK4MXPY@p>aTKa^h%p>b)wz%AsM>9KI2??Ya9C_U9hhcJU!bGv_YPH*6Y-T^QPEJw>R?#-;5zX1rZ=q_^lD_0*TqFf$_Ia9_U2ZbORMJC3hsm+V~scxEzz&4AkJc(c5s8@p>Y(1hEq^n?hSw<fC&P_g<04W)=eL!4z1tkQa&J_4a)<AvaQdH%thw$KNkp!&1x|FbF00`HOg&_(iTeF+=zl###t~yfK^ph4LJ~;*mIztm~$YXpf^2VwXZ6E#?EQ~3^oND2sQ<r`lsgA9hgf&^>@J_WRFud_&5#1bsgYlvw;^4tA>}o_AVZaadXQ!Fi=C^>0l7eCKzV{0(Wj}D%Nn>@Z=d<5JPBMD4_`DdZ>l(LvbzFZ<|n9A|hT#G%RQVFpXwSzB3kVq?RNa2ja`I=vZ_|NbB4&VR+~6GIai}J*tZu%weltO+>rbf{Ftqw`q-~iW7jQ8_e|0PW-oMtaqh2END)%0HQQ1hLDS3ZR+@I1crMhizVaUz4xu#&ve75?Tyi};f$kg&B4703>QA2s5qhv)l^FwO<h_uOA}AhV()Aczd4*o(#qiM#BaP9I`4-8;bvTxp_=OIps3-os)`$RC(LCP&xP}J->(|{JLle8RaLv=IqjUj@bl<BZbnrt9$l6<`1T0iy&yoqn=a`EA`=N@-g_+WT7S5KxHU;e-AlLXd9RezJsJW-M*sjP6&nT$4tiaNhzQL9S5oN+h{n=Q1E@7hNKlkSQS>{vodI3RTrhpWeZYO-Hf*sf4HpxaqJSP9l?HUo^>|)H!JA$ah6`^7<Q(6OMMZVN@FtC_^U8&yUsnw-B!J$P-aIiuv2@XJ(U3HB_hVskaZy!_8z%sYT?^`h*_~9@_<XI}^ZWI^8NY7kfxMXIBl7z^52I(jR}`zNiek+9YCrnAjS4U1&09Ybb#^(`LDD%C-SdBas5$g#W0v<lAlsUo`gC$Vp6H3zjfU_2>oWAS);U`<hTg*&Xg2yc6Sb&{Xq@`2eal)ePLHUjCPlf=yVYA@!f@N+Ly~Silp84s&uzSfmMZ8xKP4n2qzeAn@9ERQxDqX0iTCV-u-$$trhByX9tD#0Xjf1u(j8L8!|t4E#M4FVd7jFK#dzIj8gF+JyK70RQ0nPxbUsDzR2>^n-H>Lzq2ZCw`&q3Ix+BJi#Mb)#@*brVABwn;DzhT0%7Jm(0lFMvgx<5|4~o)I7-CSwsg55BT0gBp>xU1z)4<XGq-VlM-;&aG#()erxD9Tm-KF*3t={FZ#EdVyXcu!%OiWa0V&WMEwMU`0F6)GbzTB9pC(NBLx`Sz{@mzbGhVI?@=0<KoWO1+s7l+6Kh(~M|O5$3)-}Ozujbm+r(H#hjhA~YYN|Qj6s@9w~*R<}tI?a!`%@{S{tVu&L#Sn|}KltJT0)v6M8JG^Hfx%#&UysgosBXSg6vf;i80^m*OK#{*p$=E-phSZyht8saC2QJxK1$OxigMl)RK;EIX%5Ca91DuHF=Iz@gSKGl8g6wTi@p~9a8)&|%gIbK6#e}3e06HPw;!Llrmghn455R;G@cg^4thcB`U5&|8cXO}^8-)6>6dbN_`AUjJwDar^T$Wes}JS(96sz^4|nGtSBlo_NB_~a=xG%`F*^F-pYQSBy8o+t<}772uLT5DNh8~MkQ;DZJB-u$w@2f-{3yf^z6Zo@LDcK?`JjwmPIu8$no@yj`fWkeu~{F|X=7&D&mFVXVs${RtIAB^X-yf=!*(?kt3PxHv&_yXIvHbR-&wbNJXI(<IBV>O^ue+|xYgJedsHwru1@;%)hZXFfb#QZNEs8NQ0_CGulI=Ix^*pgC)=X4NgvQxgzS-Fo|0v5L&JY?qiSFtUJhOp&GJxwMJU}#*KhQwVQE-=;Ud#--78~-B(e8MS}(&M6=hf&6)>V|e?%+^#Pri)^GF=20D5k#q5`_#HR9+=XU>=<B=KJLhlZnzxMvjI<anCcf>^Q5sPtF)J==gDqc8v<9+HXV;czq@jT1eRca&ks(n=7;hvTJiWC}+an6btn1j+~q009sH0Qq1E-bR>?qej+f=e<x+djW$oxWxqsx{X=z#c|X$!m7a?F}BG*qDq6aiA;-jqH1#$FZHTtvrN_t(I2Qfv@DNO%nW=;l1qE%ATi-JiI@s!e|yAKhRvRX^%a%4<~4nqTQVwD&?Q7fo6yM2RuW44LPS4kF-us#sZ)2Ebp&pl;QrEPUo<vsAGrj6sft96xnRlyGGXx409te_58Se`ky=G@@y}U+P;dtf-dC`P4Us&9>15C9e%<Dqd}pkxSTA=32vn>UeBT>;I*>5Kb`E-t&qRO0w?c<FtkTA;WSOHfUGW#^P<w|0ql1C954qeSSi-Uv2;#3K9+cKwGgI+b*F+{9g5CG%Vx<*^O=t^ADr=gv-%5@bxi9M8Y;R$i0ob0wg;`b=^*1QMJUG?yJF-vXv%=GR9eQz)TVSFQr2&+aK|qOD+MmHeREu-a?m4972o7GZki%BIH1!|ku<$Cjf$8OhpV^@_D>3&I8F-CI(!A#xB=ku>@C(hg%v7D{<WaF3la$gzSj*QM(x!&Z1d_j)1ube_X@V_9Wdo5zsR*onoD|=g23S?Iwa&AB?$P`|E}E$ruJ})ROCh(s;r+WaNa-Va_LjU$fdkT~c@(oOI&)$w`m?O4w`SEIbP4qoVf%#Z-BWJqdIQu`ZwLWE2t5eS{lSaC_R;NNdSnBTgRD%s{a;jE!m;$4ZL=<4okG+NTXaQs0PqWneND#TfmZl&eqn(4D5>bL7CtpJY3}^8rtBQ5vS-%2>dXBZ5hWC5WyMC&SdeN=rN@FN#dH=^_NzrmT2&*EL_%rCBuXrak(}r@y3=0|>w!p5IzLFFGKncc6!np`Q3<m`;+$6p-#ausL()+1o(>GZhlV#Kb&v@i?xK;QTlp@MpvcWx$CKgVIX}$KCS{QYs#Zjs@5MMCW(oh52*&w5#2TrJV@@{!Q?+`b#Z=Xt!t2~5aaTly(>SS5x47Oad4yU3{G2EvvxCwj<?)EbD=pZUxckw{<8;tnn=1bvI0!-O6VeD~O51jv?J?8f0k0Xz9TYrpmUXUE$Su&(j37<0x%@bB^MQhr9JH1A9t$scobEigaw&={#VQA(mvR!f;0x_HD?;&Ckh*8hv_E<*Q{jVarm)gf^^^paTBwy;M(i0H(1zq9h5(`tT^E!?BdqMV4hEhPH?J`9k(Gl2trjc}a_H|-c`ui-+%lVDM#@~clS^&q{nj2QjMzy>B+O{PZ-4$-$9hsMQRi-aAS4O~9<vUii3-pY<_vhE?1*PS6CVj`yYl78W7FAcV&L)JM^Uv?w34@OB?it&>4WS<I#C?QWlBKtr6f>pA9pPv21pB_Ws*Qj${Eul0*9zJ%&vR8EiwVyHCU>3Uc~RkYqlY5f;G!g`vt^f<L!X^{F_Z1^?<ye0j{aw4NA%AQz{5g?)vQH%DJgn2T>Jg<Q|~9?fgBVOt?UKLh`@)XG>anxjIFOLYZMj&B4d{P~(^fMJS-d-GG`uKO){z@Z<ANMTvH<=}sI<c{sc%k~-NtvmmjhANu1eamw?yK^XRk@i0cV0OJElKE%o^dQ>JBl09FzNiMd_p#Y~o+qbwXjhR`AzIo7?R$$T7F=6+tZb`Q60;dJ~ZLRjR0A_vq7B^lC$$-?adz79@+Q1>=UuD8>10%)SaqFmMJ%?h8TW!xIPg*h;HO(9B0{SKUz`l<RZ={F>f4!t8G?1y3&{PK7aR-LwGm!>>*rPq$zG|;Cek2x28EEx8o*+O1(;8w_z>__J4x~L8;S@Q3k5NtQRbzl{wdpI4ad+81Z+94dy@@Bx452*z;xP0I{%6Lh`u6K1!-MoC!>mU-kK#AVf+04$l{=B}CpRo3<bvW!_$V@14ht^477E+jHl)QO@SdawLV}1mV1Q~!?Z9W2<dI#2zE9AQw-f%%_4oz)`ir&oMXgR3I--gM5k_may^f1Yuv*Z)rqBeh@%g-_`3UtKU|^geaMv2awBQ;sg;V$;kX}k>)w^T6D-S)(MA}T|2C!op0ziP(-)!}D>Vppw8HyfzoGTQt=7YOV^tprVzdiE<rrY3&UVJ7t@uz<xCX0ZcboWSV-FNfF9gz!dv^Me4%<(5UL@;7`&S)8)EBLd%s+O9IO0TtC1Vmr9g?zaIdz7G63~#dM0`3S={>K|M*dBRmam?^FYC6JRI^6l8I<K_+w?>#UqsK_)pl35=mt&!aeN|!A8wND;=*sN65P^?pc0dw=0pJK2uzlH$8rEW<q(z;tqZqi6%Mm53<=k4lKlz49!Ea2jS>_Dj(iI|mD5iIW{HiTW{ZyQC20C<FRIe$+wk9h=WH{8G_H%|5M5ZG%m{ReDA&koFO6|~dY3IUS%Bwo@+;hbX!leyFRGt~IN<e3^HYa4jM>O5S0d2}P308Mo(^G9x3m!5#YkK5uSelHha*`s(!3r`&Ij}ndZFm4eaPq5SK!>ekWxcpdEiX8W0Z9xvzZq%K59Vpb4QxW9?)t#E?Znrm>txgi#$q#dk&tAsuJ|uP7>faS-D%nWRAIFIZU5%W(;q@$KFu8hD{(XWwz^F(=Lm-{3vh#0qR^u$&c_cz0O-(#`)Su4G}OgnAXXrt6SlzjC@sxa8bq+3^5v==kOKphWNudo4}93ujz8T)?FX78l3EI&(r=>#%QKyA4(I{U?=|drS6obrsMiShA=83-SaKkd2KVG@by_5MT%>M$y^k?qjE1kFOfCV{sxJ;XKRi?bYGMA86OOqa$V>g@=rii%@pyOQy6HnSTH><-FF*IoT24ORznMh!*yez^kL&P%-neO}SLY2E^0h)hw*%@hP{T#uwJq(}N#G9FE=kR&b|^xDg=(dHRoPp^@~*LQz7)Ta)FCYlFq86h;2<SRC}raHn*cUuMO_u+!2zM)o8TSVMC>-^9`42p-fneko6k)0E!q>)_$C@R8%O}OE@Oz`tT-XO5qd<=>;bY8xUXP~?y)bK#%4ZEcuT#wtE}{N-Yqg4_dP4#Bd?Gj7g3i{egfw-tIjfflMc^C$F0FUnh&8Pc><E(rq6`Jn4BD0&-B>|j!nC=_MrC0QPY7*F%rCDcrkp0cQ6O)(Ao>Ao}N|!=mmdHF*##6b<GV9D&rj8>GzEC9sk_~GV0#YpH7GSB6K7^tK;cz$ZdU%E)PvCT|qYJ0|<AuF7Ie<h<s({F7y8C4OP1^3YK95re!f?eT(xt%^o1+I^foQ(2<@k@S;y0IHyn&CSR^{w>@$3DFBIiV4(E)!(NX?-8G^|Y1l4sg-bY$u&E#00a^JyHZJK35_ao2QX%gntum{wVB*_6h*fjw`W?ZmQyarY_^g!Uj%Yz*)p}KiB^A-!d74%>dfPk6S5)NooDW*Ybnvnij^ur@DnI4jP*+GMin)T|dKL^VrR%B|#_;gmoZ|-umCLnVLF2x(D>W1hgS4FXEQkU4r2YCvcZ-CWW`LMS6IXNzoSFQ6dgKNA(?i*f&Kwzap}M)cHxWUw0!}>SdoLqI^-X<jOtk~O=NXj&2`jl65ownu5A>PX14RZcg2A!C%e3<Y-Vb;~H^Carp?-`$sTzE)aQI7wd{Ds_zp`FJp4Ze#m&2Htv;bd%JS58h7zPx(9U3y3F4#V}BtAC(`0Jcc62=k8WXgqp$kHuf4hpYhEkwo|9Bbe@;f}T*rt+(Q1xMpOY8>*|#mHrZF5+z`*Q8ahoi1(51NQlG2Y@-_cj<2uX4t;mUv#$AHBzMTq(fXkqM)dvRGvs9q_)c!apbuj9ShBbSNE|<*5>#u+*92|m+GvZDkLH^$B>J1w&EOz&#;KHlv>Ycw?QfFmWxXjpK4AGbo(B;M_5-K24xKmBTvu*$1>zePHyU2zoSmwkbtyl?0KVmhy{uwkU+;Y);(~bt#1I=gTUv(>64CrG}fs1iC}iIv&~kcR9~VJ;F`<6U<~wad9)4FxRAHIYlytI8yRJ*aq|NMNg;X(Yi%5N_gl5+8^{}mYQcu4Hoc<euLefZf$KGKI-*iy78{b6ScSyD!^qoMOh@5c??j)Hn%FztmMM}pMi?jhFe)9~n+{cp@H0NqJ|pKgpy<XQ=}pd##u$;1NFyVV2S_MDelC)INLpLQ=9Av-EB(zE5QiSIg1Ag9D3pMKMOQ9GQ^u-nxS%(Fs3<B$E09qw_?<aQv$9L9WR8;3w9W}-CRYARF6cUMOy6@q@91FX)t(eJy#&{)0J@DIzleDe^XXPjY;`Ym0ml?sFVOK!fkp;zESi3G7IkDOo2$OAmX^PoZrdU{KSgXuU#})cXva|cS?k!=jy))TBF?}>((g$2jFMTAF(Ez|YhY=BEsMlECl~=P$qtSeu>k9?djFL~KNI0-63KjHj&gs2+@C+BN4nSV1hbmoDAF^!Rub*fIc;FWAw(%}bQq3^qO3cR-HI>(Hbdooj&j%;K=b^fuI0n+WN!Gh#eNMH0OXuhFEjufV*P&smO1ZdXE)LSss}3+Vw}1I!JMf2#j66`aA~TeV@|R)pDjifjqA8*szB9AARekfE$I9di2Y}XAj!@M4uch$|2OE+_=J!9DBkO?>xuip@TdAfTa=hCzfpUtGHU9|&e_<DQ~a!sO_3VD$SsbiZ{sUQuay6u$R0j;i)X_j$AGY+mloUwJ0%^<lypZPkmlv5I#Eg|Vo+Cx(Q^lt0(P|~34_MSEMIL?FQ&cPBI<2%CzRpwaZlKaPiW7tyznEgOxFD4js@GwHqDP^<_ufNfS*(dZAmp$^AYG+Vu6~fvSrtGS}EI4=_;#>(+;}qM@%_CgQsoE!IH&vdMkQq&lJ!T*zVsphZlzTJ}i*$ZtOky%^fv*bJbw6Zv{<T!N6u(oh{u#21?$7`2@oL3v5?@T>nt?FH6fwZef$HfZsw{PmHlJ3={?%S@3fS?uJ3GYMY~y(yB_Nu}QI`xYkch->i*$vYvW8i}JIqYtKWGb-~vg?ppT4AtC)dz}G1lWwqd@@m%gC1jj>yet9o;!uDJGG}x^8!qKxjO^>Ooa}ZY|j#2j8e&dJ?L#P`A6kxtfb%Vv#Q8idZM^}(7wZ|*)j)Ggtr!nLn#oYbW&R#Iy=G3uUPfdIyI6|3#1nmo&?zd9!F0M;pliM|Y5-vuTPA7QhYU^kcZ0xxR*J;fSPL&NEH9TQ@2H;^^crI3ELc4?%HvgG;g=W{R^bi6)A)WS|#Fywjcj_T8u(PZL6OFE$h@9=Lpy(@!VQ6t=Y;n|QV$<{&)k2s45`@u|{zg2J0IX^ALRmeZ88yvdZO>u&h#hMXbmv0c8Zwn>xko<HWEYrvY1k>_a;ui4{`Ij|LG?T%A+cbuKzC3ssj7VK2Fuvd8KTm-R2s9WiW0p`D2;npxv?l$v6@Om)&hKODs={yl^qF>J8G4s^l7OQ{z{bN1ego@La_=+pK(~d{U)GG2K-$|@;7>Z##%r4N2-g)Ve#5*)UbiTT^)zTM|b{ram=p$uQ+wvA3VEZP@iv%ldTc|D+6z!D|ybGo!svrgYsWE$4<emI6VgBxFX*g9O5f<e}~5^fQ^&w0rY+X*kU<vV6Xc`R~)L<`HjC2*r$9pt`HcvM%a@O*rdJsiu@Q47+x5Htb3cs;=cc2|Ej<(_@O_g0gq5<V*lf9{&0_MP@IyrY{um>-84yv7yN)B3N?Xi8i;|ayKCv7exE&a$q{ts7h+pd3DJo_p;C#Aw7v95v;fk$LIO|CWnXKi05bX>O$2-dCwAjHG;ZRP3B@S%wKmlY`L%aB&Hy8!p281ZN}%9NqP3&r<V1#j{$sZ8)|5*w7YQk?`8AK@ii)R`iWIF-tojU;Qi&mCkOf~~MloUL@8K9yAS0~CJ`592h%Buk^iL2NqGoz+yS_F8<;}~=@<gVM(ddH5#XB(n3A$aevdtwL4dI!D_=x3|3Cuv|*5`w4NxwND9HL4l+T(I~C4(oEKn>{3cQBGhitt_bj-|T%t!AA?-SNd>kQ+&NQ6Uy7J!y?Pqe2$mt1cU*jzyb!H0G*_q7Y-gMMm{#WqzaeE{I$Gwg(`N%=Kc}%VO&OE6PrIt^dKqqS=tQ!?^I8Q5~f@#JzaHJ(4iNCm;)g(6u!t;a<N?vrOj5MK8wl0CVn-ElEw#fsAQAOX`FXA7+Xz-n0iQZK;lEb+Nf|F={W2AF3pe3~G6FAO`0tnTPgydbYz^s|wpEZ>geKV;rk$fH@3~r8HS<^B#kW7tum4n-|L|R;I+*?t2*i>OuHi<(6oqAoUU3k)>;Jy7oJYA7?1eI*SzOC2`{MZQ76S^ZXi0;!bNivcxVAgnr?)^4D85joo~1?B@YaOqO;c%Ca+NHqftCECPyo_pGgWG~Bq+NEw!s3X+Y3A3Gqll7!G35LIYPwsUIwRQ)}Mv0^sKO<yrZq@?1!{h-tZS>lNW?fW!KpNWgWnmEM0j4MHe<pxXsv)Dgam^5TFp!<Wh&^9LcAP?m7pUoM$D*Si1j}Ro>M?m`Jxf~=QCi_TsmR%pkofx$R3RizG*hdRnR{<9lHR`@BIhPcL_9-LzO7HgPW>K*A=_VUWN-X5(_-@bn@AARaY^4I4aX6&;5{o93179qC;?3l4jn2YLh%F$WztOjN=2%4&?ph=P?58z?HzG|JrPJ}LE43)1DsUvzZJ-~TW2b=xU^Ha`EQeRxJ%!4<zK@(tpz;L1IGGYyvOpjbmYbVbCD>BpB3!Ves)C$8oscq9`LZ%7gD(rrTd$fFJ5;t7M7x=I5%P1Ut%!1t*nOD?65E$!B6p*#^#DL+BJ;xV=PuMPujW!rL};th(Xte5J3Wk>Z$FZ|)<Xbcv|)BKFKOP>euX<F(=^Tm=tmIVPy!VIoHto0`0M3_8UBL_lHG6N$<p%>5x6g1=*6#G00{}ZfM{?ZPFb35q#F`dy)UVSs9=HH*KJtbX%$|0A=(FDjkB&8`$@>h*y4P=$5>bL9bXZ@FB7xm`06>OwVC!PRJ4B@DJZ`Gom42WdrcUk#EiFr!Wy@-+X*Aa<OqAFNUAcWF=j9<b^I<9KXz2-k04{uRiVk6PUy3Wn$FfjjPiFjAxRTKYuQvg+}Yn`l1@#wQxex+d_V~NNFoQ`;(nz0O3p!uDXMYKV>lTJYXye>k(eF8${OIIt(g`xUxIuAbDT#i!miOyU3h40@eIC02j%stwd#Im0j11CFMsPqVueTg>-h>O^N)aED9&U=&g+V_Q>`H(Z=3?~Fhf~NCefSr*=9pad$(7hB0m(Kyb<Mzq?%E4K4~y3`Uw9etf1^*004Q*Jz?@8mIIyUshW}IDtlYcJuI#Z6r?~#y=fPL0jhfqAiMo3ItX)8zO|AO;W>2d0z3CYUtcZ_SW$SE-^sg@YoUWvFFB$lEcz{tA!tHd0&-yl{SXJ+{yr<>dyW{$B0%9zO<brFUy~&BRiz){;Ns)paE41_$Q99jcTe(P`|hxr5Oax3Sy(*Z&4&7iFaF)V!#SqHtyS{LYK6<38r2vpSUck3W8adydl5@~J1!OF@$j<A!JCxVqdw%=dqyTkQQK34BdVu+&DD)6{+`5#;*+KB87rG)>6}2#i6B=%mSw98)YlsiPWq9GbEG_5tJwakjd#-K*Xg{+M(Kx<{Rk@eZ+%uCS@R2YMbzl)+H!jJC1}qQR~uFO{lc+~g(u;wJg;&0xwZq0+UFL9bROH`ThY^O+)y~DbifV}ZH-jY+)JQ&WW4|+Y!inF-%{l1Z3E^?+}8pq0ZL<F`!E{U{`$$=ijK+H%M;+*C}++9WmWoa2Dt1zAXlGISSO#8L9*d^y49atQZ4yw>>HOVVi`VqabzpgM@Oz6lf;d&&Kt!`%kL<*U2BMNltx+0nYEOI*E{~@(;PV7p5CI?g@XNdGV`2+F%Sj0`l(z|z!!E3IOYpnmg$`wQsT~o{NVG6(Huh>0D$TPonEvwMJUq5r&dl?ACoq8bHB^a+DhDS^^=_rw>)Gp-4P6GW_<hm>&njEx54rT{qTJN=;maL*(QBgNl~roBVsWM#wVT&tppffkA%?Az%F5hAs$i%`11slfC)8H#QtdDyM%Da1*gWhz)<j?mGQ3Xcj5Kvg}C9c`<Z~n2G{1i&SW<5F6&q4x&TOIQ64na1dMXrw(NNG*aJk}kUwViag{j{LwuG<EX-j}6<>g$8#h%N0Ot|6e!%8~?(`@Nq%qls=t<e7r~OAp)s?Fs%#ZY*&0G6EoAgB%Z7|44cB<XGTN`8;O!Og}k2j|u(~0jpKTof(PI!uTZxYC?S2|xTVG>GjP?b$lAS)U6ZGxP@`a>NdEV3xTFvg9JYS79W1(QnG(tFWn<MS)J{3gj|1gKzY{DC!?i*v8Szq%@BkO4M{?jN-~FKfq$-o32ayU-_HmcFXwO`?)x;<`^qxfMkqtMD**Moe<=<+X^1yO(EqMA72yv43C!K$Csb;<vo$qY&8tE&~7v$X`Mr(ds}RbPl4eds=%!S!3W4p-aG<jbP0b(V(K0M2O7nw`6|%&8KL0Yf<Yu5kd!;M#<_z9%({_|LFs#kqn3`I3QRKn@XAW3m;NF!Tb~I=@EanKHvzgoSkj1hjiI1O>}NjOey6B^{;pmPu$4q3vu*SSnr)l%I207Gcz}3>hB`uBCcL}lw2<xjlChpDFs%Mxqb=nWKAbb0KbL*4^)C##dyOUbNiZ>Tk1_6MkA!V|0RCLSF;JJk;j_WnZzmF#*3aMzG4bMG`o-Gdc!O>COG+T)0rCm7Gxyzuoix@j3v=)$G#a7gi3sWx=EEW)#z%ii67`9U6Rs{+QHO7_dH@ZerTxKm>6#>zlfJ~%T&X21m;$(p#N_;A#je+&23MmCQj-=%8~syn=iSzH;7jCBPjcCj2ciUj9+}9+?iNwnF0D9|AGY<?oa`2rOu#)yA=8C=Y5BP0hWVVuFW5dYs9`l9#pq1Os#(Gyk-WB8JCfcuI$r{vUF=U=24Ispu0o0bM8mjxp>Hr*B65AyaUY)pvBy#Yox9v>m6IeP7j2cAMLQcfC_*ikzUTJlW&~VkR;1=8r@x4dC>;S;`T}p(qkt$=G+S+@{Vv_S#trmhq|ZXW<EiK!~Du{!f?wb*-TvP4ulIf){5jNbl0NXY?&%;nE~Epn2z74pcZP8P{WA0Jw&8wdn{KI%DH2~&Hzf1gWM;aVE36npP%aLp)ryhCd)r0TX~@nZNLSkN{+0c7(`zB;O+axAlUH5d7SNtz{;L*`~%pA2P;dyh%viF9p)FU!Q!D_U8PYfoa8w?#l99wxvN(V{iQtUsuEv$`az+Di(p<W0pV6VagWmeKaKPPe<8F9cNVDICaGyQD+l$)W_0}#wZ_g~M9NAz!`RU4k9HEbt!?sM@aTb2l68Q9znZv2Wg`C11%&CsfS3K7>w9?m@ybyR6bmwf7a1iHhJXrpUiQbxyojA}5-#H8vb+n0Sd+5`UTKd_ZZ_k3x|#?EL`39N5*|QY5Fb)|vk3z?glZD30o%+_i$lD<z%?71(oVUW^|B#{N5}`0B+dmjdjfD4q!aNv+spOncrQ?lWRsA6P;(ZLm8NxlNDFYE=q<|Is)BRS?btv0&TQ^=mYU<e5ZyhkGk3lP9eiwHY%W~~E913pL^cg0tr;;Dfe$wev?(pTn!<}4Z*#l04p|D)LX0?P@AT-Q^}n(<FsDSJ%2J%ML-1Hkvg5?1Qjy=HiVopFN%cCr*)l2i4?dwfxPSXFA2gaw9|&_+GaY5xTg`pBe+mjYtV;SqMFPV@McNb6!=&>vmkmPq4|waew+C+F6Jhyd6V2LFA$zC8%Je4A0}wWrysj>(Y^Nv(m^_%s1r5-6imycQ_;@@%#q{=)D&p*Y>JROdZrR=oQ2#-qX^cl@mBGGhSCSHk2nOV2VMlDEa84{_7NGqOR5Bz8Z)3t4+v@Is<Hm9#2#*cbSCx*}4qGxdSy2(wuT%BrFe||z8w|p@17w1hgEY4F@P22RxpO^IfwA`{k}z3IH7M$CJC>6GH=9b?_NV=$`-uu(zCaSB0WGNO+Vt0`%sM5OV`Vo9nom!U_<1m2OEDhh78Bk+9~n04{K2mZ+>>U&AkiyMHH!$0YF3+Hme|9XB!v+~D0fbxHNCb>S@7BET}~(G6lOW$wq*~?&4J!=KNnILW{WX2JrlRA2E{e7AX%-7D&R^P`ZPS*J!MnCn^NMnB7Ea%f?uTz=_EAqkJ(a-PB_6L70k6}!(zoCxp!ErJXs7qA}Ti>4Gx<1$gj@l5YP!+h91f<DxkP&`1{@4L-fV#!%Ot=@xEs~sQOMb6qU2^F%9DQ(DM|Qi5u0T#4n<si^8SHfD3;LUqlG}THB&q)3DQ-_CqX~<XCr%&&^>snPf0HcR<Q|#eoyJ5={%!Yf<)Bz+{3*ZWfvOOLE|<*C*3YBEkB=1W=ggo7T~3aKoHL>r7s6cL81ei$c?&*~nRS;M^%bfnb)3G(6c~luYu#MVk%?0ml|j@qQe59;wuQEGsq`826|ovi107c){%K$+FfY@*kd>?uo_FHp08egUDk@F)RK_v828Q$`7gtuB@#|`Z&V+DVC)?T*)^U8ob#T8$4kOGB^ra#R1Lvf)BC06-#Tm*<Z-d&=fM7V<Fkf_d{#f-SL)nqewFbuxdDXc~!Az5y`=SUS!n@AKDg&t0?`GL|BGuXqVYt8N4I~b6`$Sh&C(QIWg9wBEAizG1(N%Rf07+n0Z{M-d6+T%!{2}zCrUkQBnu~sq{#A7S8LLfhKg)i};x{Uw&-!<pw#=TSJhHNvYGKIsi#~_h226a=oI2v-^3iXjR<3e)`UBfjbjLc=p^fUmg2~+%RTT+TprA$@-{~e6{x{=Kf3Fm7&YLR_dlxm9erOC>A;9f0{*$lUDaUfTS(y?zhHGde$0&f9hFv63#{#@^aq4pb)ZYoYbfurz}%^d^hoeQfj2gyJ-f>bRbe|fvA_34Eb=A1Lt;Z1}rC6QZM{O*KEI{oAv}&+Fv++fyw@g$quXqA5tj0?CMkv*?~&eTnqLrkA&gMCUZIr`Mkqj#F;&1Q93(jPqWliOnFbpA8|$=7LQ?=Mv3EJ?g6O}?T+G|<~)V*q;d_Vx?04C1su3589&z~DvwfE>V7Gu17$z@wc|P)Y1B;KOo@~mJuUZ49i1fL#GyhsPjGY~-W!d2=*{rXiqNy-gB-x0QK2>o_asy++{Tm%3I;YRpw8yj>`!e_#7eHE3e-#Nc?eV$H<^UiX~?_Zu|EB9p3oo7vp724C>yvEp;sz~+9kp5-&WqAi`KQzJpjbMfCmbfHo?S)m2|BZVt7VMjr*$n1TgWg)~FcDq)j3X=*+7l?wcrNvyJRu5Id@;R4(u$u6v8SNvN=G<g^iMa<tA){Bl+Cb7dx)h<rm3ePxH7c+QNUSI}F*HHr+L%&<XcYS>k!Gb)daeVr$fLXN7TchXCH($!8V{7ntxOhQd>!k+qRIXuDmJICZoDMEowM^A7#gI>IIAtwtyf73zN1BW@dJ!9ONyv5>5)#L^(6oiGqT3NUbwikA+#tyw7N5;i3#(Pq%ZMcMQ3fdM8fdBJ{VwSK&zS)jetV)!%q?%{RWi4RbwF0L(IH=Lc!?@_?Sesrs)m>oJBHQs5gA~ye=;$t`Z1A2zbX<r<cqz9nwQd0C|JiTJai^qHWH><6ZUVr~!RSyhYyVlO{!B*}{E_Pt4T?c|D5BQ&BT@K2`>~x6XS)ZG@iNk0>(nd@YA+oZ`xAp^RW*fhxGNo_+RBZ&mBR>eom7}T#jeM0&p{Hmx#|@j(Vf1A*ce$oJw-<{gfC~s$+fF@>QzNKeLg&N$eLiuU!hWu;rr?(J%2lDrhtHcyaMHx)WwLPy8$Fh4=sQPO7XAFC~cDf?hJ`?+~=YOMxK_$_vq*{rH%x8Rl&6reUj@n^7VoQVc9XhMHXiV`Ps=N^;Q>~(1>5DTxx16LRagw>!pthd6;tmDYAjkA0P0WYYdbahEBf53Q@Jn;a;G8WZydp2OPw2XAp+0*rYf{2<rFfBc_}zpu9j3J(*YQ7e8fScz4Q0>k(ps%c*eS#e!Hw3R=Sk|9}ji^T^yd4KVK5c_~r3_X}gOe^nSINajmWKrUCBc*PLqZVG0-7)EFhEx&0GnjPAFrv)oRj-jA{^MIfmBLcyN{y!2@J})i43#}So7oNceTMRR9+{S<g6w>}EDGB7Cf<mUcfFjIR&q;u|jMP8!<MBre^5`4}?XHR99UgbUhC2f8{w%`Nnr3p_T33lA%do<yies9&38T=|{#*76k4}T0QV4jOk@$DyoRexxLes=rjkYAaxtQQ_F+h{V<yKJ>tv&T-ov+N!Z)9tF1qMAUPJ&uNa+723iUykBV+iFAtOU%5apB$4tRL+7f2!+dn!!wsG0-T+cc!D&QUdvbzJlJB?1QSNp0cQE;aq@|Y*$gd@~K#fPt^{UoW8ugm#eQ?24=(E1U_*UvL8Ba!HGPN-<fa?=yCsueH`9;<v%l6?xoI<$w52{D?6&H+bd}uiy5?9DVe%cy$o{mL;Acin;ocQ<@hIKLoM;(Qw!Csqq^nHcvs11%*VtwiVJ2x`xm*4cC1^RKHK3U4ctgjpe&f{ReQbB>Cv!(sG8)~XlzaQAN(fswVN6^*Yw|%6HT>aEbdax-Av};z;E?}PW{k%VoYfB+LJOSWQ!;!5j}32o0|16*=<si%{Ge8jUnq5z(YF)P_}K7#y=tVnVTNXsN|j&(G>Y!dX*E%@1%TnZmeuluaQh!cg6PGmnQw<*q0tS<n?D{B#>3-9<7bdQB6`Dn9F?V<&CzYxytf9&P~{c2^1tJcJDEpBE$)pCIzxa4{CFS0zL1Q;|e4+`GkWEpPmX^*p=$eO~c+rmG26tn*kRGATN}~6k`8SGn{dVI_BH{*3_p}W86{j`=ommHYF%XKpjESVYEwaKn{HDRd2viDCo!f)jz8ZH&R<OJX>^q2tA;My-lbEHV*P0KTKo3s}6*Jv*61#u=+{Gh*<B-Bhr?_gPW^Cg0uP)6n8c>>aGp$K5q<YW#bbe=Tz}$%IG%JTqO=*xswDrc}GI9E71e0si*|5C(XK@42QIqEUlY^-y}pxQO=PW9q*E40LC8iZ#$08k+XlN*B~I<vQmK6+(?p}Yqg9(ZqiBE6M<Cp^8}3#55qL2CQQnwLfrNcV{2_!a81a>DlIWj^Fw3~8Ub`q+wiYts%QqSH_nrSO3$z9#@VBv>vz`4H&E~t0K`n)2nmtzQJbA5;rP@(&25<}U8-4q-t90nu)La)Bk0!qio!gl_1-!>c4(O`=cJ~ZG|p@KVoEfGNbL>HiTsNxB)b9ako7hQ8yZktLj&WRlwwT{P1<|4m!<8S<#cFVFNN_d6URG~eIWeL$uZ;0)7Wl1ofIG2oR&p8i+|2ufo0W$A)^PPjDtt_1pV5GPr<c!8J>fW^;wk5?Y?OB?O9^pkA*~*)4h*u2)biM`!oHrvH2AR*sC9a3LWa^>homx9Cx`i5iBd5By+>*v$exN9Rf15cA)Rwlu1wiArHQxnt$d9D~5IEdq|b#Kf%kAcOUKs2w3I4eJL9?E%lQ+8uklDgCpt^#O|h<6)%1Gg{sqmcWkM@_&6DlG0}<&xfKREy7$1(YxGV2Jp#vX=HB~(nqW<Z4lSN2Z%I^07;)BKXtN6LLFRk35GL~^$bJ%-t)JuKjo}+fo!G;|1Ahz_o9KBJwM?i`BKVM8=VK|U`5XS0SgLn3V>Zr)m`POb!{Afta><0%O(khn{y1pH>1LwAsbZ8|_!hpR<h!|qeU_3<KQQSU0c#UyvKNKsRRERC%E}>!Z+!q+Bt<`-hI&Xp7=KWFoM(^Vp}@h00UtR{oolR&Sdkp(12NKGf)h){a~i@|zee(_@9M6#5^<Yi=IaIdMezZ1EQJ~PI8yJWIzDP%6MdS<s^U#t3K9GupY*w89kyKM4#?cZ1;%~bf(lr<T0MVlR^&Bi7Rw@2)wnEA@hh6wm+f@$#U7jjV1fl<PfP1rjuWv=<(+0FG}%dw<cTSUYS73P+yj`MK;KLHX0tL|>K%AN#>w%ZK9HqArJydrwRYuzqJtr=olg4#YH=rx95lH_aw*6$D_ZN%7~(H=geSwI+kaUckUG=zI%M#fIIPf9{#H`g7r`Xb?;@=22*^*jk=WZWzt8J0cZ0(s%!LDj*=+8b)r30}Q_zb^+Xx?II;q|k-%{eE>B|SlY)2L*cZ3=!>H3LULr<6>Z(4TTGz#Z4$#6R7qM_%S4$PBY6o$&|bCLsRPF1dAy*rrJ+;>+UTcz&IfZeVze~I|vnt=F9XIFq_n3sZ3$*kY^2DX=6z7;_%(YWMJ4_w-K#ag#@ZFUws(bPH>iWo!sy>|_&$^yO=#eX&@E;PEiyw842oR#ZrU&;3@?po%SgbUQaoeHP9ct(27o@{*Vp#B$KxLq<<U4FRJe%BwYC_DfI7XsZSdp1J>pE8!iO50i4WPb~gM;+e>BkGr^{XK$wrF2CnMM3)Sj%&Q9o%4&x!?;BH4oV;+Kfh_M%kYH8CW?cJ9hymSNL?%nwLo%gaA-J?J`Gst_)o$BSyNVY=*t+o2ACmk1*ZOt&;opms&zFf0`C{_x}wTgU=t6!;|LOfA5?fJ+9%XSd5r{UJ6_J=2V(e^pdei%Z1AhT{<Y|Vj#+kMFO6b}@Ov#1EhYcKCM70S=`QJJ2Ed;KgM{hfAK&*U@Tfs;|92sPk(Bqytn7J6Z;2auos`Xqhw2FLeGij^z7Eq0<tjD6R7!k@d}gQ#Oq`cxzkf8@YmOlQfFqv-0_s#~Yp3;Dl*<zK=@#J>!HRy-dLwOw8tv3o?55s+)Pnl;IRLzND}uL&-<z}${tk8f3%~0ZIO|IT>iHDFA0Sany$CKGqLZc8KPHme*y*A-o%KHWKFREHl01#-peQ&Q_lfUlr_KyZd?NPR+Rr=1zhGp>X|4i6(Mf+T-%P1MA39-hc>FY-bH)XMxqOZU|CSik9jlR9pS;*#wilQZ&cRSq@CPb=O*hH({EviMf6R;0c%KPe7KoLuKoM5GJ%0MBcvpR#RN6Dyc@Y>Nj86GW`l3i>dF9AimQwViMRb=VQ8DY95OE33Le7-4T>LHD&It=N<yff$r)_*Yiw{2ntUWt86NCOC3HEaP6Aatend?wHKznMzvL9NyE;VVNN|S+6YD6a(Lt14S5XZqX76Kqw6XV`)NXV)(QTJFLs-8?zQdohV^tY3^RtC#T<W%`n=tYG|7-vNb!l0+B@^tv=vQrCUd`os9lP!&{HDIqoC21;Mt|6`HjC8$Tp3viu8A(mRz9--`1E2pvyIKn<mk1V48N9ru#yD8ev&lkntW=W3csh}PPQb;!BohyK0Bky0*EpnxGWAX=k!l}Bp@BvKQX4i{H8*-du5gD_K0p^tEuLk|K2RQkV?C{W={nd@cDM){3)G2IycVCIZyjfPIhCnbrUMv;-Ycfy(m+1pC%a1opdDM!eBZ|-3~$v~y*$aJs3t5dsvDu2&l{ytxZ--c`Ywpfb;$bFzjv1QX9dH2`)U4AaPONY%^JR%o3|~SF#YifHPg6FeZ}v}wSy0X*xTuwt9u{^YB6fR1W6rbSzf3_5pXL7ShY6&_i4casXvT=<i^zD^JCocZ5L|cYoFHp8M)g<SLo5YUFeYI8&mP|SMnve*U*J5ZbX%c%Hw@<O{PO4*G@x3soqo;py$_EDm(Y8g9Y)EGXfSI;Q&!(GXPWxx4pw!(*pmMT><o@TxhNRin$6F9F4VQbhQ3%%wM<?Ha5~6Q%JWAcAH8V)WRVwdI>j|*uH*W$?_v^_9xQ_Wu$TbIfZVyPF73cFDelu<`wt4)?au*U2?xa->r$ZaD_B8d^}vNu{E-w1Il4?x^19--jt3L<zJ=acJkDDG#$%Vg5+$r<5zp&!(jB~gm=W3GzcjesrdGpkweEZ%cAy9AHXsa;Zm17aGwC<-eb3K9c=*302&M-UGunOKfv!lGw$53sj_#%mnD#S_)7LRQ=KG#!gCOv{S-lWeN7Sv)yaO5?aE!A$<mL^?GE{(x9DO$0Ds|VxVuig$oUZ5mSIjc9mj5b_F)MQiga<FBgL|Sum!<(s}Nz@3D<|AdM7<|&$&G59TX2w=~^k(gna|v3gh@Z)2vCHed^W3p0P!IoH#18>=R-E)UqNUEN21~a!OGER*y7M{7P#K6tQ29q&!n`S4yUo0oT=l42T)Yg3(bQOLMef%3Jt3&i`Qyleh^YmT(wj0mZ%h-CBH(foP9V(n!I~6Z|KBmeSIE-?s7Sx@UoO%61IEPLASq-hxW>M4VbRjK(Ga>omchhVW`2eP@gN_h?D_W&TK|ULpyH|1ZOcwKFEnya5X#w%93J3&djKdL9_tZ;dRr=beb9z(aWkAtIXUD3tJ+x@`Y3n){c`SU9f(yv-0bjS-!j#tfGD>L{^KhhR+R_Tg}o0DiNewzKnp_c81y#BifrC_h3E=}mdW#l`X;h^9l-LphsMDC|$ISByIkz@_7+uNXc4kkPC=wDD<d(3JQ|xU^6%<mZlPR>3%>9n#3+=#t90UZ-5Ap2x6}b*yv#F{>Gj?_pk1o`#a!FmRRITbiw;9@Aw&-4hYmw*Ta&`X=QT@o!(I;WE5$Z}7~55VDycS-X6gLUsuH=zW5NsaD_D2Sw;f*u@+vi{VottZ_+-7UlKaMIEL1gz;wH;<qh+$(`jqbDAV06XdNVGs7(>q9e0b?!*CMge;%29i1F(Sd0Ggy-;Go;;qklazzs|OTf|=w_>^P?+La<ixQ8-#d9`akzdy`rbsS03A{*2#P_Edh7rAII`F$H^*L?wbwyd-LV1JkWQVA;>(b1AxEdImLY70bhHr^~si-D*EGsThfESB#&_huP1yUm}r%%GI!NA=fQ#mC;?)VZ_6}R3gwV|m6!f6<sTN0~5CXLsp#LA{NY|wM+a;vvsR<7=E<d`*)9P6lW#t7BD4+|_hcz$>NM37+xS}5vot}cfmcEF#qE6ib1*Ixp7ZX_C#h(Y<|$&e$NW=8m=Nyh(!*kG9X^lR)|=A<0W2K6FJycD320R3XHBXXAF-sCdgeqBK`;}jY>PnzIc#EFLziaA3nZ~`0_nIF)+=@%5=8zaB>uOnBUiBRnL1*kuwX@4AB%`v`zF{fEb=?ERM-if){Orh=>gCssP(<AfDDR{?+fM47ReKP~G=y+=b_13&@)IvOSk%LlyINW^~)sH2^XflzWCHm1eL2G3D@cY!Pij-yCeC>t=1|?K!(0d#{dW(KVZ)xJFWBIwHWn2%ZbA~Wv_RfHoMg&o3WWSCM_a1Js3Pk-3MEHT5IpyoePX}g%3NkDfDUD-$u&o9?k?}$*6k)&+ZtzqlZn2CNleI6uDol@b{Wy@*?eRTYf#b0`hf?r+T-;b_M>C_rFD(?)vVCR$)8kH&)IB@tY-zO_7esOViwj*lM6~uy>vcHYWAOJ{v`HXIuhDj*Ly|=>t(b)Mm0bH;ZOA|5g1ksHsSQPIQ>pxbLn@U&n@|r4>CumStHH~RkeUx)6UTDqmbE?KH0T<6C{AG8_T)QOz?9n2WP=JJw_5*{FjZvAcb|FNO8;VBKCy!QHeoDYiG(C&v-vG#sUW!yC$?(yh|Hk=s7Z%Xy9L$73_q<)>tu&`J;<*Bk^r%0TLkhT$0HmD+7k+vnCD<U6=A)u4C)913MJUgao`1pl`sr3b&|^IyFi53wR~d0gE`aLSu;wM=h9|g7sJLD1Yye<)<Xj|x>|DZs$?Xn{p5m9I)<z&q=pAR+SDH2HKZ=5-N}f#_E2C%lwKs73JLT-D-K9}2QFWrp>?<>?P&<I!_^1Vm^nYMJa7>VkL59ZQb*l>fj{DM`>dkDo)cqv&100`ZdQ)vFft?_a9Z9^yhvXLA0|@SArIO|16)(JBq?Phk)U`Nd)@~H@P(l-Xl%6Ti$Hh9Qzh1`>8lim%#J+&2ra5&l`nRO=qkLfw)1s`xCO@kUO$|!tNMSuxdFNzu{O|n!N{8Pm9(=F$W<UUP4=|+)o}&AF~l;OW@K#&`4qb(!vf4W`mJ0YnG8XxNMu#9>BGQH^%p(Yak#*QiWA(uhESIw)?8tvT9E|_R>fsPV>L8vMU8#Jz2rB9Op6Tj;S;UN%(VXPF;NV#Db!k(3Up@3T~RUd0K$JU(KzBs)L?jxcHu+;x-^kI6{xp;(7y~2G<5Sek-%a4>Eezs2Q{{NJ=V`gXKiAan-grWj0{IWscF7mzw(Ruavf3O7uHwJ4*L)@8wzYhLva;rG9Um&v!q#QzN`=(e-_k>%6c76D+(U)bWSKYR%~Y@YC$>&3l@eLF@nE>d_+&_r01!4MRd418A|aJO>l0@+oVM_F^JZh^~(`_CM7gxz$hG{XK<F|xS-~7O_{(X%B+M)>XYk(axC~@w_)qxyf*N+BpEM=wh>@}1@=NbHNX<W7Gg$Jc=|n(zdT=UQ2~#>v!Xc-lP-aadRnRQFV5+gMCXELY5Ki>fnls&Q2nIy_vmK<Gir34Kh~}-uz<#<SaxxULLtyp81$h!IShcaF^v?J_Hs6RP^*5>yY*Az=ONi@P~G&IK9aQ;mDx(e3^=CeN-H*kz^7vS^j2DghRr?Z!;&<kLE<5L>#1=W>FT@-8XHEKK@W8cSs=QT3%tmg3LK{Cj`82yy(2)AqZ^t^?J*X^76F9(-ht4s8*zCV5*cC<U@BS>Ym^=#YPp1Au^jpdOu)LPp_^QEM{?Evkuf@%-T?Eeh-B9K+Zi%Wj6NhVSO8<<7r{oy<>G<<B0z2_enPueR(zVZ9Fk$<H$UBKJb@1MVLUK8;0-ceMUm@LW!+8p>GEM1gp@mNY+x~@RHX-L+b+D&ymW%uU4|rY8IddO97D*e%!o5)IgFi7P=w|)1_&$?@U{!fVke`W5#1>9xG=n9?=7hWvV^t2m4tmsBU5@fhzF`x4j1Afa@5AIHDvt-oY3b57@l|`V?AyvG}%`IIc=8XH;Od1)?N{Mo(0;7J>u;D7tLu}@T%$VSp%=G{chJm!xIY9!Kz;@NeZ^V9g$fRm*_8EW(`<3ipfwS&Kbi>8Ql>{J_@;Bf#ffxQ4$I9ge3u?<&)c8){OzB25hXM3~jlB$`{;Gj_#248jqyVeVwUv4p8>1LJ2SuUC}wr1(EpUiv#+~j9AD{lzLO>s%l#^U?PQ|j00q*n!D1`rFc#aJtCrv5vldKo*Z!?p8u8-ymP`;V*YN>YkDCke?~){G{7$QiH%`#(NR!U(FYaA?K4Oyzt4Vz%|2~&J1CiX{!$J%PyH{)3?G0*D^<?0_#Cn4koDL2%Sh~g=nubcSJ8e|XP%w#Y!t8D5BDUe)k1w%jab=)fz^r1L}UewM%g$j>$`CSd>>3)R7#xk(VS49_fpIO#X}i?rHRmG;rq>g{^=9{iJu{2&;q_*kKNoP*#VjATFg6>K#xqM8+>7RkA%#5({o#op0PI%>I*$PS*R@Kf!2-mGiJwN8F>t>2B}l_kvOK!q+FxSF)3c$r<LJQys7Pz#3ZM{@dM_`%!A6C!TmY|ZNX;HjwR&6c#-VTM}^}Jkkk4`fcg9=mE4ZjD$bCC5>;5Dnm}x}L+94MMx>epWQ?+4DKJ{xTj5i|OjV&C1gpq&vpE3l(yRughgJt_d#oIQJUO7wR9F~EgOwyxi#y5fG>KEKWT2h{l7OF6$lxw(bFE<$MUsOiZ3BuW;q#Iw0k!KvbU493uTc2WPa2d<c0mUOR6kMTo+nvM9nl3~ly39xoA1yH+p$Bvmj%K|sbP8aAI>mP2ceuk&aaU|JSro5NgRm@>?QlMUN-?~Lq<%+ovl5OstXI(3Vv;31%k`DNXa^Ln3B+I+GWKnpWo5_kc8?+>iNyL&X%@GOFDblgdJk`E%JqF0+y!`bvk$$xWfHIZlRjN2WcwGN*5J#<lyQ!3Nlf_Cy|tpWL^;Z=>};iGL1QXk`6E*Vry19>f%Gl-$b|NCZ*m2o`PgGv6ZSu%pQY_{G*38Bt#D6KH!wOw<NDePx}7xpujC@Z)riTOogghC6g#?jn7$QyxC$vIlms^vZ*>mX*PkUbd8-Vt590oT^vRT6J2cG<O7X9puvFnQq1)*5nUQCT{EMV`a{ABhw9i}8$Ik?2xY}6G1v#0I5iLKL&g#{#%~8&mzTyV<#DA+RH+!jbU;wyK3T$_tV6+}vozLRN+X{!@MI72wk=@~D`kRCcnL&EPQW%a!W_X!1H%k)OStyWw7x{aY^Svwjq)&wWP{=r@RHw3Q&cz=VTn8`>$n?*7?oeZpeCQ+d73BAb-iLx#Ow3bMw%Og%cmR#A%%t%aRo3{wp{4lq{7o_qY$z8W5m=Y23#HC@WDtMP{3ZkfA4i79z{!ha9>3SkqA5arQR`P-`eySt7k9XgL+rdrTqZt0Zhi9<Z*ga>mS%J0Ha=!8Wry<L}+oF!01!;R!$qb7KCU1B<t4);-*b31YrP!X-w&Q32EO7j#RQ!`4B(oKZ(bC?P-!{B*EX=p1Fv`;gl}^CRkvV2T4fWU?kJ&4!?7wyro)F>Q8Bg*hf@dk(m&YV;pq4Sr`3X2~8q%jSjW$rT2}2#o%fWxssg1Cy{*cCH*VuLIf>QY*+dBIe&?oyxn~ilLR=!w|q_An`Z+#DK{)y|0vLyq+soMj4wkl7+4d~asXp3{4t`L5Y=Qp6p{abe@~)Ok#J55suBgK4G#&7o<Y2Of0lYo7as`YDiri1SWPj8f+hcGhW=sjd^!|pR*7zjQzpg{-J!6OWky?0pgu+W`1i8)CwdxQ;=zMjTy$$d)RXw;?x$%iVut4T*2T@MBJQcgq4nZ$ydO4o=sy8dxbQ%cc2a4fN>~`J1b$!SQ@!?tM$)hYFat>uRaIXTtl~mSztnzK5gu9XDW+t&+pVP4nhP2Zf?SSfH_ug$-;x{Qe87-D<CD1E$r~{Qn#5ouAP{edLe2<WNgGK{BzHG+AoDG}3)Vw+>-EjT+Eu}^I*G&M^#=xY^c3D2=01O^2z39+<utOhDZL%xq!WzapRCA8okog1RmC+%N_*pg^an3&0sJFO-9#1t8mqgCXI3AqY2N!VTb!;I=;3W_av8XtamOrirbLyHeg8izZdPb}kAQMYHl(tl4ORQvAi)<Y-?G6eVHszIQPlzUbJ54Oh|J`M&DAft!v?uq4A5AtL@YCWU1nJKHbXBOx^tju`4ol^HXcSL&(1v=C)k2r_G^;(3dZDgvn!`=qN1@*Q5vGtKJ@+SM+M|WTcIWmfLPE0_YORwHodF|)oBp^DCyoR2BLo6`Y}EtuZ=4F<)u?QByF9d(DjhI^Qk_`qM*)<2)!8xJ7d6P>!*d<KetSlTF7)e%#~^qdgtGK!3I6%&e+FrBtWAXl}R5MJqPfFa81QonIVXE4=m^Tf;aKc!h(yM8rox{;YS^&^+qcYl|N<z;wfx*aQ<{4fKW6V2O8xTko1d5r9s6Ogh)RlFWv+}T0wkZS@jSbogVpYK$?~>Zz#UbJ?$8Z(({ri8j&DW1<}pG3a}S8lEZEQO8#o@XnI{&C(}1~Fz7nHmsgq7Qs3swl3%m-dVmpabRZ&6jt*7VVJLsnjMV-7yIYf1e~+F4*6CPf_t;?4Q2gXscry-$c>oiT?65~<rlcq^irc=CaGFDkK3j5}r3*BL2z7H^9xf=*9~y_cv7DbX(L@6xQOd`#IWioMKtbvijVtGnUHGQ2kPL^NfeITuuKsm2rWX;E5SL1m@87Nm+TBl<R5xV=>H%@5e6A7guz2Ulm?j`jxkZlqla<Ts=18JAm|6RJf$azv@;*&-`m)l>s~Uf%`d}2`x~PFE&5cR5;H|bLQDJjc;Vs=PkTvC>gA@W4u<TLe?JnDwCR<Y2&GNZ|EIOS_oQ3`>30zIqb?UHHKe1Gi{C-K8O%e%-f|P)}=ZE*MZ7Lr8PSG!in+X^2325HG)t7pOv0}tg(-ajFT!#L-kYOjqn4@oHV%wGWwhg3up`;lWS&5IuVCk(D0DHr-b~)Y@FPp*bhW@7V5CrlRBO6KVOs&6N)`YTj@4s9go<udauQQ(L{N7|%Od$3j0Sr*cKjvMR9WO<KnmgArd1a#DLv~qQ42-(;+38Z0NEa$4A-Jsj=pTU!0<#!#$7^lrXR^GwTH`r9QifXK8G40%o_h>in++bln0W~5s7Lsop-MyldvQLGgqEAhL(9I#QBe_SOch7D_3b=sO;8cbGEQn~44D%T;v1r$CmCqwUHy^6waTElzMK|72WfSw$`7TIi%$pC8FrY0UN7obzb+R^a0ZEv50=U0PNBpm)D-s53y3cl;^Ud@gBAe`ZtIUZ5RGQS4G>)^779K&I#tsa!Qib{7fZ5E-Rv@i*9L;qO99XCNSF*lnLk5>^3mY$s)EkSQBZ&>6>e6Y6F5j*PQWLE@^{sU-;YVy(?jo@2oDJ0BYu9<mKFd{cvsDvH(Y!K<A>Jv7DX+T;VOZjVSrXDY(Yaa6e>TlM}`gJ<^}fVOprYu0&*~PDJa4kn<+()?Qr=D#LUyEe{>Iv$U+?lC#10EP(8gwP48|+=B-M8yB*_b*T{uZhBHLaL+J+T>%Oc|8fuuJYqSvb7$bagzD;bznk-1oi9J(8zfXuBwFs)4tb?->o2EM&u;#aRB+l1L^u}1Nd$SU}H@@YG<E1$zZa3m800bhh(oB4X#G*vhb2^wBB#hF{=b9Vohy}v4eLQH`ifk51;WFYZ3pFi>g`ddj$O)B0&SG2L&XxL7QQF=_GFA74&<2Q~4QyVRgWAD6;b7p6i{>IY$V(YDf$-XBiQow;JjQITzx;`@r7^SlR_$&~>aax*Bx+OkHUEjpJte9Q`YLl2n{IEXT?j&8r(%I0Pcg_rR1G;8eYUwlAsMXMnExejwuxDSn2<0k`zFL>!nk@0`NcJSO<WCffgK;neRlED310Dku5)l40Z}*2dxpEPN}LZFuAY`Lu+rai0~Gl@JW8c}PJ_qFGn)_#OC=FF)ltW>Qp*Z$=jUZekv=NDny3>89B4I@?BDIXpfZ~<512#%8cz|W0N2|G)Z)6s($VuMYS4dPpm0Ia1XapaxbkB_guNv7m|Os;@~`Qg(ZX)ehxWWY8Q@lymX^Z=C&MW6F<i5l+l}?!zOQ0vODmRjecaW90G_8tbx9kfr$@(kbxGMMY`Mk~_Ik~c5)LQv21^tx1P_oMVFc)$ee?iigE4$=7Umq>H?Fd{vdzG_Z4?UBhi8LSi?)rCwGo6us$;3??wFVo*n0>)S3;ol@DKRs&$3cfd2*wpLy$8^q*HdL3mtibTp3iZ<$fh9o#JOuSqkCYB<(q=!Z&TM9tU9E4fCIQV+QtqZ*>!Wj*ZvlvuZzOWiy;_u`?5Fe@aVZh*WmQV6pfK{8E_br&c=?yy0;~Zald=X$2wf)-cYKRAWp1Zp6b3keWUo{$)qu2xplsBiW_K82$&+2yUU)w-K`Ur)?r@TghC@2?E4SGmjlVF~Jks%|vk0OZ11CtQo}bimY@m8ej3TH4m8hYkLZ~QvebryaTE+?qT=&j1^v=Tgu;-e3QAR%e5FLaa9~BQ!`0-p)x@pnPy&j(R*^1#Ew|rm#9!~6bk48HS|%c3Dh*vTnB3C&NVDFSYZgHEyu#LXTL$F<QqW3LiC-+X*72e9e~5y#NZK0xEXF(E2_fBg|a{ig9;T0x(1(Xh%7CP>oQCwrAI@wc8=xQE|q)AU<jXz_qX*FEu-&XEe@A1m7nJ%ofI;x(#d-S>o+OcG08EvXGR04^Q5Qc5y&YTi*87$J(J?RWajp1X85uFW-!;!V*Er#2^s1kEIsUhe{o$7*XI%CG?P?_Gzx(nW2%4Pe^AiJAV4pzaf&QXMMVwKS3H%Rki%hmM7twxiZTrW%A?Q%^@44JBmE0hMIoX7D1P-Ao_c^+@{}d#2F-T6N-~L`2mR*@{Ep;C$&HX*x&l*eT&>szw!s_}_AJsOe-I}(obKPks>NPNocfbk{iVSY06lx`4U|J0CoD*YZ_J&`N>$8}-IvnY&rVffiDE<iOcTJs#m%qEYaZzjfy6Z6NDWV}PgNEm+t42r`TItyaXYh4)>V&NrTfo#Rt}8Z4^erVSmE?W0~B3`d*^>4{2!7be*N`yp?olH?&Gi7;|RbAz(IdOGZ|U!`<^&S=>EGAFH2B5N{l&b=B!?#ijF-o5vNbtM7FY2*(}Ma@5!IU&H8NC^BTXM2k(T0;6J7xIdnLs*rNb7hu&L5xU?_rmV0dy(pn0U2^(Sn+j*BnL-84xY>1|4&}~DR#oYdEEClXF65YUeWznLQaZ6evlLtj$y*=ogGQca)1A6CvNip*b@AR^?Kts0@fYG`El3}Ebg>LNz*kkN56|kay{cXbSeFIdt0eoeC2Ks)ODdU0o=#Uy5p8Kwv(U6hQw>ze*M<H=y%1X0K;7w@g>%epWBV<ijztz(Sy}OM?(1h9oUzUk=()AnNFC^YAPfb6>hh?!>mp8?3(?ktG2>OPTa|+Z{j#)f8UEuHHi2+}7RFSGG4_|g@V5~`Kna)h5CQozVUzO}i@9~WVAZ`GPvMXxJ*`{d%e$*On4c|1u9Rj9*zKX2n<5{2EpayyH^-GhqOPq!nN+uctS3|j1S+nEOzAhrH_8~A79Z`KidI+}1PBD*k?|jT)-a7NL_uoFcYu5{Ij%vu35*${G9=-4wh2*I(4e9m@sBGfTw*ZCn&+Fb3u*VE=CW$y8I*D5xu1g_L|L%Yc-S<~j091t9fAxss42dRb)TM0IR_Mn;(0WFO3H{+LN{Px8w`>h9=RpMlvZAnNeyANJs4)FHt)@JhxFeLxfbencv)7?M=ScaLv;CQ)t2wM{c)}S?5iwX!I|Qesxq?Q~$<Ng*?CbBu5kfSFooT6I;Qm*L5435H7O?H~;HqatIE&a;|Gg!r?3Q&4$52x(&FWJ0@&ne4I9|?8_9HQsQUs8-fGPmz;)(+jHBD8Nb}A@=QdHlUt{UQa-6^rdH8kNFqCNKiK;+A`Yvbh0#U?#R(_-C5n8&9EQ!aJe-IBdrqv~{7;@nZQO%Zi8bDxCC8<F@CyX0;GvzJC(^Vfqt;#e<H$H-}&Bm9|+pU$2DL&vccA<ACh$+@PC-wh6PqLL+>t4R}%AljmliJM4?_nbTIeXNN4FG!KKS+(&<H$bnpt!9{&bmx3kS{Z;;oOn5B!XUGQr+%bfI<mNgsZs_sh^SS^lCMSis!6&=ii3URC)@Z3{;-@G-tz$x7AX3Tlybn$?0^v~1Em`VvVfQYu9MHMcH<X2Dij?qZh>B2g-*rTJtExf2=JPs&2?5Qt2QbB<kpch_CM=qQrmp3q#D9p2PQhT*9t7fAE!Y!0~~u$^$B23+&eYOLXQY}(F)(=$yN~LM9d!aIUv0@4F9$VF7|r+Eiu`e1`2nJo0h#95P_VVK9SrDz}LW1zBRN}S$~{d&@)$tCC&|VMo{S?(Y1|HMu9W|Iyp%r<zvqjlVFj(cNV5nRr+wp@pH#!*7#y3trhbDoz{ALlxr}~`JZ|jJ7a3*S)zQ^KSf1S1z3QB;6V4v+h0f*O=?8;Kyp3Kj|pOJwN_80E=G}XsOB$1x2PNy?c_9dVOhevFzI#$H0OL7ncOx3m#~bPEJ976W@W@|HBPmT{Z~Biz^8I#9?pGdK-B<HqW8C%D)~VB6bLCiBGROGW+^gsTmeeE-$XgJjYVLe6Ls)VdQe?!!WsFzxXYqiZHkxVa33LHT_J2c%f0)q9iMOWChC}YNwa0-Z8p+Wc>HU!72+9m@qG#z;fTRTo`WwK?Uy(9NqY4uyI?C~3jyT+SL2=qm|vQz2?^eJ#OFIFt1FSgqMfYg2ay<8ix&BdppJ`KRs>#a4u@-L7g=wN!s>2>nlh+Vrh2lQp+T*vd5Q*9d$Q$H!)nu=q!(-u8P!74ZR`&+1y-cdY527$4&9=8aJ1<hggKU^`5;W%cpD-hODdC~hQC@G+f3lz2J9%?Oj#W)Y`h9L$QYDzYaE2_3Nq2n-&Ew!E0vS^M^L9FcOb?d$l<d0+UN9^Ay%s*j=&0h7%wOz4di`fMaVV*{y>LvCrNoPp8Y3A2PL#I=qI!HL`V2p9Vl4JK1Gzc1V-FdD<(cmy#&JtG=2G%B1*?AyQzo)J$wUl0C`|FJP+Ukiasg!h>;Sqo&Ss$a%m&q&TX6qT-c!0hJXQ7Ig5g2paktgdN>{No@Uk~_Fw8uzFqk^%gwYUW0#{%@)x@(_HeH~Pf{CRxWDn26%SLGx+QOedr%-N;v%|M8O%wXn=)rhoHS14&#<=!p53i_`te@UkpUS?&*>p=BXHIhlpHytv}dM`xPEbv7XA+z4j_aQ5>lDGe>BX;42KV5CZl@Rrbf^GocgTZyEJ-ZNOw%22R|;YDaNI?x7e1`a%clPPfb2-Y<)C`MY-TEW%)cj^ry5;NT4#Z6OuHbb$@6%%H96hAF*M0;rC>rA3RIAb3<TS1)-D^I4iG^alTp)Ks|bC7nfSy9;f9BGjwZktFgu(um4H=&xslYjjk~UB!xX+xi@Hf7ElW!BtK_csPDaG<`STqp*Yj5pR;y$AKJrt?Ay|ZAODLGZfp3X>3gV3igUI5O6s-&clYW0oE@mWRAz~8r!Nnp?v&ob12A(A**08FraJf7*#|vHZ0{M0UTLE<DSDD4K$<`r3l7g7F=F&5v}i%avc|^xkc(YV(ODdzx(uR)$dP!sQ_5JZBZ1d5Fl0gq0wNz5GA6d}ddhKCJuO9rT?nFQUKjLGw!3=86Ufc*RuXreYK?AWu6~Zx=0wLzO#`Mf5a!ZGfD63Y{hNzcyc#@<fsLH&;d!X@luzY2*%}>>Z>SI-A<6|_DL%^_X(D0!LbVw(7j&K2k3mm&!=q8zB#P|}N)iX$#e(3I7ly?BqMy`gd&Vj5$V-rVpCW=}?&;xs))^F?bU7K<xpmc3qJgWb`~%}B4T1u(YW_ag2~lGrP~M${?iw~5&6<05-0%(IXyT~cM0buIuip`{Y`_kAmg)9jnqk4^CyLI{AFG+xR+L&+#oMfOi~|g4fUuGzQ2}kFoIa^P3QhI<<5{cZQN!*t>1c!_YsRsXEe87U#iKt0y&D2=MI2*Tmob$%KGoSp!q`$cyGx7{Q2`|ndAwj8nW!qi6I18-u5$W=O84pBF*gvQ??4G`jMlMZGs^(W^T`wzOmP7L*C4Y>+h*AhR3-pCRG@N1l&lG#Mn&gg!V;~5zqBq|M%PD{CT(qGxvx>rIPZ^422&RBN+~i8iwXCgNX9mI`mb6{>fKAcY0RHbY!+BE1mUq}r~QE}UTh(X($ugSaSUIGW^sr$sb!(WW2l3z!seR?(76UphgomR0v=wL+K8UerLq#0-rE)RtS-!nD{9R#=jf(IA9Ob6Fgh@Ei@fjza-OMP+V!H_@_9sEUfr!4SK)y7Ei^w%kfIQ)fYIrklNs#3{b!^B=tfdd(fGX?YEy1_<{OG-UB|L?{@|AGKc1GJ@snbd`FY8JRMWcPH2pB5{8cq@^tl*o*aZ|J=ymh#{V#k_3{sTS3O~6&{|Mz0+y}vUFmcll6;k_$i4>x}E)TeSQv}^rYi%oE@Y?v9kv#;}wsfgizRr&(jIP-h{y|I{Vr)?7qY%xg*OT`A`9SL_R!p^s!Mj%tkodyadH-Pu<D*bMP_=f47#eVJ-0$d88(q2sLo!1&w*l(peMby*sTBMqy`YKlgqF$-^IsGnqOJQ&=1KsigtbyK>EHyGlMaipZ<k1&=&)Y&NT;qb48G(b5N#M>j?o=q@yN}r&mD*uc#N1AxSRk68#<S;G3pJ)VKj+A1$<U1uL8#P?1r3iP7_47g5xV`We_!xg~GI}GSKHm%DpFd<}HnOD>0{i@E;crBs!5(K=>n!N;X1uwDD>0zWT&?1Iyd{Dbk9*tX!a4AqOl}gAq7fY(9INnWd4PuV5Efm60`DUj8lZhFI5={uWo>Yub_HzLC4z!U`ui`^AK_Ut=6Mi2Q8ywctm-c2ImjkyTPMQ0~HQ=jceV<Y}H)5Y&PAnn8>r`L2C0xKFF`$jdH%;s;P6DK|8&W%&oauEV?4H<&^sr}{$M3{FMH6-tvqhKc%RHDQ52mQJ~11(ev#+djBd8oMJ;P@G?g%Q#h;@=$0O+sey<foB~~CLJ2=1chaNE#OR}rvk$Rx(k+r%x1*AJ;@6<DLL-n+_j2Z$jXm7Pp%5isMaoq-VQI)DsbLDi6Z+Ze!2P&+_DiM7HQK6KoZ7)jQx(u8zs;`PJJcX^Mg@BWROpyIGsEtZOVo8q3N*MrRam@U2OQ_4Y~raSt?lj=;5|Wo@^u%6*7P&agIMBCSJ;{Ilz(KM2$F}oNM2MTeYBp%-XfPn*ST!1#U$*5mrJvoZ8+{8CM{5SM~l)s8Xq-uwoYirsX^cBIWoW2JbSql3kJh5?AjEVw~{~nm_)BaOrYibg$x4IAG{~fo($B+oTdHG?S6wi*}H5>0y-@RA_@Sg~)A7e3alD2YU>{fn#O1R@yB{Z`bo3nW(}P@pb$atcO6K@k9r!<rU0-%kVGbWgBdg$6`59FEej1v<uqZ4PP3E65kgzZDh^GkF$_mvH=(kUQnXoDgG-WFK_c13RYw;;r~X>(s;VP8D_a_;*$TeM9S`-2;XM&I|7}Q5f#Q+-e&+!C)60ljSzlxTNI&gvB^_m@tZ=8jVpG;tD`zQxLB`J48i}8+i|o3BcRUNLApv>2SMT@f;q15S>zyQX1OP2bMR4aJSkf9mrt}Q^3JW4eQaNqx@azyJa?Z0nML${d`a!zeD1-W9+>OymCRXkjjfe9my6fr9vE=7Zau#>hbtZnL%QljIjNI%o9%K@>UYCu?56GaK-U`v^Aej|P~<Y|60HTy|5A<y!NTH20>8$gm%C{kzzXUA4b`*-glW4xEV0OnO75A8J7dJ=+}5t=nfZ1NLWWeANl<I;rZs+Lk5eMgXS0HM5(|E9!Z42K44L(Op2-tk=GSA3Q^E*Vu2h&p7oSzyh&Y<IjB1PXfNrj~X3O^-x-Q|)StndteoV7ykuP(cX9Wy3%!xl%v6gB)@N-72t+^PQv{npNuqZ>80;06Q*+oSb^X6Y!#2ORnAWv%O_?itzPlXMC-=lLl_^bpRY%VBOk__N+zeJVDS9Pk;CVe<=1HK@8sW!ec$HInXsD-}0sLQ2i7Ycyz^uyy5VfC&CkUL_3i|U*%+Rdv@$tVL}D6ty$k-@^y0!lp?U$6$ft_ViO7C60_QX7c=7|uyv&hZJFN*Qkm<A_Di+y9*}65y_w^~C>VE@s3v7qU!@uJBI7fR~whlHlI}$=A`0_YBJe(_jurX<~~&z3L5HV9ZDEbJckB$#no6x;K9-fpZ8u)s~5s{){>b!s7+-Z$Irro(^@6(55gt3<1A+yTuL4P)k_?bQ^i9YK-V$=n<Z_-j5o(Jh%LztQ0_jdGLG(Z0SJfF%DK}+cru!n4$d_oz3^{Zn0Srjb5c9vB9vjR`4BF<Vy2RkF>egrpBIug|)SGw*t>rqiM<wYY9FLbtZN4oe?0h-GzdD1+P2`PLVfo+ezo;fnglG`6qzR#%k2pOWt3vjBd}<(D5W}nDdmf8H-%Q`wfE($n80EA{2N+Su5!hEQb@emyzZwcwGf}9{jPVSB{Tm!KVBy7gqLYp=QnkgTmEcbmjOE&<kC*%!Ti>f0RzpJ6d26y=pSy*@$piSDVU@yO(JLy62LtgzQAv<|k1B!7XwH1}lJ?0E_*z>O?qB7f<*uppSB>ld1ztZtw2dH({SXG~NZgj>QbPl}aT4Jy=IuN`UVu;tZ~xi*@9|v!vTDZf*^R?k|`kwrjWFk9K{)Nz<0rGnpM)L*pg6n#HnF_K)<~oo6tl_#4RKir5hrH+~L0D__oZ`^{Hi4IB~|#LMqgFhr4ICQ~;r_0xL6CESq0d{_F5V+npx1`5n*a0T`wt6KI6u;7qeGH|-@O*m2-F;h57ymAnFj|+g8st40uoWOcKRHeG!wdE35tz!W1Eav*c9A#0^c_L2wF^kR4KbR%&mWQ?lGX(^7OIP4qK*$hp*0y$`Ft!pY{4*=ELmUY)H!>TrdYTVmE0!3v$fNrMf_Yd%aPmb4<{^)}1Byq>Eikc=r6##H9HquGKB}j#z~;P5QyRlFt?i3F9HqDW9X!{me7Gv&-w^!mx~`1z)-}J`7fCP9gFK>mf0}6gkAreYv2z~9;-5dKoyA9H8RwTS*cwqIiWGXFK14BQLjzN*@!t#^%puGfz@{rWBNVj)1n2wHeLAhKw7>}>A^Z`!`jj2iV>MZ~2{fz7GhNG^!p}FF+FS)VAX<tF<N3x6-Cj0C5uip828qvTLdHzFdJYtlB=MN?wE;%8G|Z$0W-nce$VMz_x5lUI5EO6+_*jV6Z;u6jC<NptSm-J4%OC%9%x>XO85M{%QPX-Eb9OC&22GU6>7}@AuMRRj13TNhC}iaM*mto=k0G)L6{Ats-eI~hdd^F<ZT+JX@{h(EGx4Y(>2ERu_Ixx-vH-YB?6+O}__x$BDAGV#Z!gdUxO4Ep(G@mY?6M+%UYtqjt@o_EmJrJkU*rO{(SjhF07&IxnwVPi87eo0u@1sLR>~Nq*iJzBr#*BA!U;|&8wAbkhc*ti{oOxl&I`N4&dQ;-hNo#&d+_43b>IV|`<|5qe?O2~)tZD4?S{CtEHQ;Rb~1SoxkxtEty#ajf+*`0Sm{+w&+CuOXyS|fLq<(CNA3j!ZWKa5zNL{EbPN%sq(Y7N;$_<!YaW5K(WQYBn`JFWFn=`Dy}<xdB>bQ9>C14!%V3V;;f}7}upvZ56n=KD$pAfzpK?Kgl%a9VZ?^<cy<9joLfmIdk()aVXzBOF0+TKIgp09R4`4ROe4ok%glNad<s_erhqG)Tw1dYOUH%a#6dO-+s_XI-Xarx?p2nf`7;gvqq*1zM6yOdVeW1JBco>g!D>;-sK~OZKr|qL!rXzRCqOvldGWen!z&^q1rn^KZHT?KD7GZ>cI^|hQLIgE&g9?6ypiYV55=g5tXZ>Fl$DQdY4H#B_*bBZ&vcH32S6c8Nz*d3kd>W>6)sah!!!8Smin^etF&fgr$qfXNAM!YW>_UJ#Y?U0sx?gEqEI?Alc<9sqA9dn$qHWucuX3m0{%o$);7$4R&2Ua^wUu9IRQ%puu)u{xqsok?ZcU>5-NujxSTl0GB3c8}-?)6!xY>5~1Uej?Y=DdIkKo+Y@-a5atZj<&GOWAc+fz5KY8{V=+5*YJ!12QD8i~e<6-6MAtjg9}Q(D8Rnxk#4)!-VSZ@>e5z(_2&0yY8Q+170~TCS0E_Y3%E+vh{3IYR(_B!GC|C%CW6M7nb=26ctr3-J*2^X|J1W2rLro;v!aPWW+wyv~p~ybhCV4*(6SiiNzqIa!v*eRDpQn?cT|rxK_#_tdiMnTz#abwxNJk&&7A<gdUD;9hvpCy<C@$0lkX755v=*97hH<U3Bk?QJn1!!eDZ^e~+hvb#wmn}tbj$m9#(C~-2l$qT1HSIGqc(0lw!z3pnA(7B~gYCzio@nUF{q?S%2D}$K2g{-M6x%zi7PM#gpQlX7PTxQ*uX1!E#RHX9F<L?;uDdm3_t_&`dUuJl;yCWADAox?7ije#SIU;_q!Z*dKCb9#u8Le4y89}OaJHXY!b~MM}A=E6D4FczrS>7?DnQeT3M~=Ir?@$?tDUlCze@rNFS)hH5FK#Og9EO|%>1L)fRzvX+tPlUR`-b*Gzb#@jj{xU1qDS;FObcBYsd_VyeVFi=0ETXEq75{Z;tw!U>M&6jhekokx3no@1}H~Qpco1R2g7<;=<G5^t*d}r3KvGU@J`d(ru`ExV$wEcMHJC2ZwtRsb^+lk$wVn@0BdI@bGQchLdb}G!$$C)+tZQ~N2ZZ@P~`TSjkW1h!J?jT!*L-u9;%4yM4IjAO&ZsdZAb*@z{O{<R%>uCixVi#1p50@?q%H3)+=-uBaA!r&(&-mw@)EY^=ziBZ_vgc%2ZA(xH1UEcTL}RUB%bE>z*2$N8Z6h7PvmHzB8|&KU{@<6<+uZpP7)@GU_mVABzYJL`E`?;Ni$Gz(P-k=Q4~F9-fB*?J@ETw5QkhqlL`R^pz@L)ouF^RcJOI1a&<Qxr<Qr2HN0wFdOBb$@+l=Q5`~Yf*Lh?1~ZHzBBHDCycPh)s4?2E+0kae$_Wde$EJ%E`-q?>%tRzr2`2Uk2I#9+4ef!(Ko*f=F-LdBi#UJg;U0U1L__%m39p>p@~MbBV6UU1zdk5Fh}RHSpnSlM1gf$B7YedFZthAF9;DL?xC%tLg4h;)*`qSBKP+ub(wA?9$K!5n#bC@ANJGP&^Xt0cL3}I=b{9hOtwr(;BMxo)$Qm1(U4l&rvwQ13Zrl>eQircKFQj)4RjU_b+VnT97g{VpXhr;U4WJ3Gu&~8jYK&A!jL73_L`;og4vQ)RZcpW@tjd&T8alBh&r$fe&9H!6gVp!Fe(?1_QnUin)>QVtz1#>OMq5VDSVIQP#8QVXYZzYjV77<|^GWJs`$n_~$N@2dgYk`ZEIwhlzT}sj?8;hf{|uDxJ<vrltyP&UGub%N$MLvOsf)CIC?zf39xS(&%`)yW2b?mLvSMx)n=v$xi;?*C9tM+L4t~g@vj7*Hgot*PzT@L!g&BTBGkBM>_F_Q4>m1WWmxfzGFMWkEsE1(;oX{`~gPYMpa>}IZ%8l7ZR<s2*VoV{QR`W>yP?`&pzu4bKzGc`o8~b|2KoX8`ah|ZXaH?K4d}xawYVw<6TbHQAZ*T;pysCPIz-n~gR5OF4(!wO#xz8U82nU^c19*tH6-zNK5FHw8bz3=WZ86_4R;^HUcPqr9t9X4)_lSeb2<W-pchw>nnFC_)=-MZzOTLrG&LTnDRRx4GOe=I<@Xf*=UcGF-ImbtIsnZq5e(^5OgUmazkAS<BtM=4Yrx$?QC}J%2P6p7Ol6C!*VA|meTTH&T+!SE3BaR*?*&_l4^(WHalp=EtD7rQ{1+R9DH_&>W@?WRwu3jtb{BH|*egt@o5^L)F9S~3ygjuYdq_>wARz^^8t)I1>EkCU~q+B*4P*cU;K+=bf?~0`nB5L3MexzIx2t^jt<uPaUrR$#=g6w2=9JdzERr7%wD<e^V(~n3`+<MgfmnxJIUbIlGQE4(x+i`i0yAv;a2f7vsvMhOm2=u+s>bkir(xIxm8w0e+I?H{2Y+H+Ji>bebDwE|deNd-kE%Nu&rhLj(jY2^N?N;;@76JbLNjg5h8*2UU&cO3n>;D8<a;zUjjY`USo==*z^N0H8#(^Bols7B7kZI>3Ep=0c<0QCt?Y$>~|DafbvGh6bIarX43egMjb%sKN{->flzs^lsx9?$)rwVz?T6d@VxvE`zxGn}qWJL{KcocWXKyGqE!aP?By%+(=8bPM`iFNi*v5&cjm6?U$-TwldNw|lq-A7BqI$an))SG++`8RSa{J!cG%rzYs32RKk!b@Hf2JL#uz@tnG8_&xK6TXKmYuE4E=wx@WXO^XEP@Wa{#>MS&_G}3{3-Ea6$YQ=gB<A1lcmOP&7lGzBinHr%ptLINky;TRDUk*}l`!-cIztt1VeE;tP}lKvP`&Sq^bn?)Pf3^30c?KJb29bE^$kFDVQpfsCaW`!#fpTT#qP?+5{6Zs_S^KfrbGpCJH<mMpA0P+7BOZ(<)X@<#*9lJ7muo}CI)CpW<-Taq>JUI{<OA*M*@FpF-cG}a~8WW?zlT89Gs4%*1N_l1{=M|N5fh01v(ACHJ0Te`yLR_dN03PqK*W1xXX300NrQcY!WQOkb)uevN_S4$aFA`0hFl0QbciM<_ayjLyqYI43Q$i)9Zdpk7PntOm>Ubfggx&Aq$AN`>Y;A6ER5^@Geja?Lm+hgvIz-)Gj$rwC`tv*BjwVm7^h<duCSdxa~=em1ldzR|4M&m*y~epV$XFgDQ2`Wqa4%<ys!%0(JFO$&Zj{zhs+22kM{sbd7`UNy6}k7$dZFLM@2XhT`WMI*+G>U$|6U@$K-3>@#t`<w7Qf(;}29j5r-!Ys%zg7|VGE$#M_7|5%jR?ZPw8SQgTeXJLH%C1%oelA>!8rQzOIB-S4$*r0`q0@a2_{Y%*HT$VW6ZSYh<S^t4NYl^~RVAhhSNLx+9qGb$$9SD}n22cG8<w%%r7ACaT@u@&ADA4IJjg9IQL_(B6f9nXF5&=rqdi-)6LgZ9Up$Mv=Idi23?lsa<ls5X%sP+EcOF5`Tjq;byKC00tLQ^)AV=%zzhfB7vC4Dm^3HYTvIIf3fxXi7V{}}~0ffPYB7W8JwNciI7tO_}r{E<{l=+Jr!1tn&QwJAoDo{?<T@|TsK#>J`o^FjGUA3dPq<IQmvpKh!jsmPUV#_qEDURdHX9VN*d+Tb&!MJbtFtHVJsDU?`BL#>}(mRZpg@h;tq7AFzJG#jQ%2p-Rf&F&O&$Q`zes2}w{M|LOey@+u-85)m79Y@8ZC8}mku!{GSkHT3)2Rex8L`ATub1=o7o>fukbFC;F))HMvLAeb`c@aCcRVv~L-|i@G3LclZqX<f$`y$f;jEfZ&M7xPi7K7w2ShTB;Fyj`<x>n9fi!gI`YphkP?<1#VZr4tZ#c1i@K@63qp-rA5G0X<TW7zlWwKzCW4<IU&>z3-S?{l5Kx6#b3S0ggnRs+~%+O$#~(pVAcB5ZSHG1s)911K#HaiW+}FrauAYD#-nz&`msp*B@5y#_WK1hK7<T2I?UFAU1t3FWHq`p6o#FO+@4jJCs2&t?pDGBQ-KWhe*=sc%>~{ERZli~hC2(sF(~h9WOI%t7P>V$*Bft~UzT<1SMd@B_(|Y98v<-eRLld+fYS4cFi9xl>KJLF$@t`0~7Gr5QI58CPCPL3o>HS1gwAwRTb&LO*<6p;QwH<Fl1P^7M9?G6=M4$_3DsEhP{hWBAXQYzU&+aGU!Mz{gx2r%(nWsAE4}(1jq26=Nn_6FzCHcZ=aZT7#4_uXN_;m7wJ|tq_WS5`P?8V!zuF6>aB@Ie92P^P)S#I5u+mWX;{nM-*9FYvBso4vnF<+TS3z<j~QL#Fbq_p)KaEmZU0C9Tchd^GoJnh#4b3xKe^M=G)W5XjIOT0l|?3%A8Wi_nxsLBlCb1lwM1?A=6`oI^bUnYDk8e&KEcpb)}{gjSPdI_&&|!;bMUj0JjvJY*}1tMYq(0BCe6g3F9ojzETz#$A68D1x>z&{*p6Sj>v<t-9&GbQC2B`h3<+&3uRf!6mKL*+4sRG%yeF4#dz@4xM+4}I>se|7dFmVUiZH@p88U^@YrQSRxoJqg?G>u3?~h`*sowR->sgG*(_lUGTa1%#-uA~da=3e*yd-#j^HwDR}7+0@tKaBdW*)#t4e~pc=JX{E008ZV!^g4@5*ZR8la@8!T^{$N;~$0RvKS373!mz>Z5qM0+JH++4+r2&0DtnHNEF(q-tL;kOpLj8EI8DEph&pI-|{m4D*~!e3fF}sUkPwAzP*RG#IYI6(xq~#|w-v#e8^ldN{Zp)T8vD0;ep$Vb?2b^tV+BfbNVxb9X0)FaTChD9o8p&<k;&Rp2N^V(9MM3LgSNL5v-fs47`V?GKfgsBDWuX9<hz|8B2!<=p?*re4C?-=J|Qr-jZc_pf%6I`20t5$#-i{B63ju}Uh=-!Y!#`=d^^<<&wXVHn?NRDqWW+_aMUQvQh<Q)u*LXnj);D1LE@64_b&qEmYkV*^J_HN{EDC8DKG(Z-Vudns;$CDuoTu1UC%?sRAJYBDiuZ=OHPDpzQDOq=;x=zQ)_-wWWO`uf4?lQz44%K_ud`=V!SGX69O&3d<GRKd^Z<`KrpreZo<29mWKge6jd8sIhsr&u7jQ)AXhc~pyNRXNSG!@AlUNdZijG-e;TJbc+c&WnRKV+1O~gti6*>CnjRtM#@G+t7$%EIWvRCYBFoZ0f{j8-=NeJ6#hp8JrA_HJ>)lz*yUruLU`5a(`ecqifz_f;vWcq5M0JR)*jDC8Ciq()WgC+;lRUwD$EdU(iKxu-W9aJ#@XnU54F27V8uaBjkKkQmp+IAt9>>ax%(e@MA1dr+&k;$2b`fDaSlgss?an#nr^ASeq4m3ttwVw&{LVbO{YhjO6Wo=bTU9H*4|6i<4ax!Kg@JKwT(Vrw?&2OMX{bL5FC^3s5`v5sRpXwuMqcAsWPaDiFJ}2{E~ti>!X4p$>v*pt|T33Ss+^pUkXrgo|hp3n#y@Iu$`WkX1knt^Sw%=6duUtiAv;WOySu5|Bxmfp55SoM+D(K;1f9P7~`Wg{}Vxs7^qaL%=-8#*1jp^p9qR`_fJWplABi4pB)Gu6t8H&$R0g+>OEH`gnq_hL<D4?*dgKbEZ)NH~S@xiEs?7apK#ThTo;>RK6DOMZNlS>@`r2Jd?Lz$ze;2Du+ILJQ#-0-vP8i#zhE+%;;rcY)--hvxcAs)$+9Wwf3<6S+X2l^T&+hRu4e+bDg>?o?4&zvQ$M{p`Q8bs0{fQF1FSq%kydi$e$=C)g*sVVMFb5%LT>%!;+TmW%X<IobCdy8UBlwixo>Uw)WM&xU<H)5?BGg6Ebkz8KFjQ>AG7eQRM0jrH!x?7HF6h9@V$Q&x+|2nYC$rEUR7GNt`9qVFLx59{*@y48H^RxPP>Eu?B}5V{jNk%ScdyfVU%lv<STp8ua7or{)oJbuSUX^t<?B*%t>NuhO*IFnrKi_ms}{L?$ZuG!R0|e_2xC`(jg*zg$T4lA_d$Z60PnA+5POPr&of08yMf$H3C#DOL`_Gz!7QHtDFQ$D8z-B6QG;a5F_l(d>Y4&v-)7ICo?&2w_iyX8M$s^*X6&lsiy#$8!5C_^hA@`wPofj3F8aAP4rpCBFeqEu)Y05Paa$v;nVZMZJ_9I;&U|#T~dx5-^0}vM|$Qs8;%}7J;0}2kXJnPyZCVb>Im=1D}pmkc5DfncyE*dd=yf5i9YFAv<_e>+C#073oP^;DhUP=yqYcLtWC5oe^njNRcDDDonTVx`?o6k8ntW!4(DmIepkKeAp{49q;M48>nO`n0|HxtDsTCXkunNIRFSABnjG|6joE(_Z4BT10jD9c<r@h*XLz=5C17rqR2(^t&qe01kfcKvJ0||1^TXjn=^4=a0$dD6M}s_a)DM13RR_IJke2G3oZs9899;{9AU)?%5VzamM80VsW=athMRB+`q$@ZNu;lQfoRL-?lLx^H5?EH^8C<=F3+HL+WdkEY7-O71Z#UTs|_7ZtiR!%T1HUh@Y-kz6I$J>w6ZYnqA{9v99Iv>tm@ClC$kmk;>WVEV`ji<w_wF&rcG)2(wr=*(RAU5DaEz>+f*z*AGi6jFY%yF<5^ym^x%G(o`=}GT&OSCkeg`J(ClY_cqT8Vo6;sY1{5Y<CE0}A-I$mMki~yoG58R!n>DIDrFc$AB(s<5AuO8L2Z_Vg`3g&OWVk};UtWW!$3R+PuhmFsSj7;W!_Fxawch8L8b=_36^u++qEQBdAZolTjVtZbE_WtlQwRbG*6AUtnwVX>;1M@!q)v|P_sSS$kRlt#vx41w-%?=C&~2&w;J&&p6X_O@|NZpFgE}x)xaS2j^TW=@i^Fk_7f@2AX}73&a*Qj)rCy{km9H|bTUNbkOoSgSyFvglRW;ToRUwcY*{92H+j-Z8%w$6}@^wQDW?s{fdM>~SD0luPaN-iu)5yg;rug1<<vJ>p55=qqJrFo+no8+D*t}aE@5Vbgm!RYkNXRD`;MYzqjBZukV`T(KE;Gas4z~EA`9F4U+9&j6kK9U-&?gbfC{%=Cu);f#j#QT6vy|>cXaKaUh^zsj$tkv$-UTy3iwB*!Iaf`btl2wx%2f&7w*fdVr`(8;4^5|nv-K|7kgLG5%A8V2LRQlJ7#9<L4Isrj18o&y*QSy_NK55Iw$nGiEIe*=VS|Hdx(`h15vWvn`AIKuvmf6Vyy+Gh?pb~2VMHlovp3adxE4&5PE@M~FA;KvZZ3YtxBROnKx&?Afh6&&j8^GGK%(FSC9#C^o=0U%8bDYlQG7u|@||n!gh5Xb|4MPCMWGYmlek8Nn~rmf?s9sO9c}J4EsW_!2Q-;_cKE4SGp!*}zv8CDU)ouD!L#p*s^7Jpmu}6qiKg2tbAD4xUK?V9M6l(SWUwx}N`h@m)j$)5k7OYB<AB~WFfEg&&F*%=>Rq<5Ifyv8@{s40u9T1sVwa&=;7e7E=cg&Ww~<qJ%4Y-fpTNU61T=Y`bbQhEM-<HBVfi>QAHg?iLSvhxHS@=|`}$^`R6;HD9NKpOiyPmRps3gNgEKPB#i;*tg<VjQs&|R7l>U$~abYF6z-k^&E<@4|RHRCXNrXo~aD)v3$D;It)Y-3ekb6zaj{dFi+ovzTg+-NxR}|8b(k@c_QD(<-(Dl;V-5~Onk$3{r7#1^>b@($54FipHf;>V|?rom^_dt&ycaV^0nNgx=I|EMU*=R7}A)21#yEe<2(*9i*3x|>>GugdF0BFaA90&_nBswD|buhMLa<5dZI!d)WRIqS#;}5ui#u0!_3xqac|A1<vw722dC|`<G%<PRfudrUe#`xeO2v@O<iLqH+dBzKwP?7H5XD(vbVOx{k=ZC|s24F=+ohZxDbjnSho+T?MlTp$9qLXREK?Qk_l*%@i5(=2^LClx5iX}Evl3<V*Eb=cuVD+&yhfgz-SqMufqQIq1HRV8`=8&@~N5x=EBw=JG&K4Xv@UFRs`X~4^JW=N*f$><VEe%1e(iv;#k@KOg7z<9O2$`bF!_^^JTZzB8P{1mlgZWO`W*3?$1Gt(oakqdRlS{yc@A9d1F=W$+s*fVEHFz?f%8Hl0)2vXnBvFHYbSIm7i2f;2p>UcjhW&;(t1cdXSWKu_5K}$@=6h}UkLgGynu>zpWRx#bBbdXG$J(MX&k)&IfPH7yJ7in-LI>tC@POYt%rofPUg8}IK4kK}l?ZrV<EE)3fOPEV%Ww4vmyvBdsN1`|3DGvS6UDJ(*+d?juA+2Zfc=0V$h6GCiiWliu0!u$jO7MN7gKM~w<%XiQUAFR``$tSMw{6*V83_&&=U&Tdhqg%4Zy=-!yia?TQbH|!2;aKQ6~~G-bT3`8WmYmq1=gkglBn$;}^f>(2i-h?DNhI4qCS!)TX_@M4o&6>Y2oI5?M~<_U0%?ShC_hgQlrNP8LR%A$I$u)b7s^Z_ja>paM|@$KA~HlD;k~+%r`V<lLK&Zu)WsJ(B=Incjvrxfe##fc-wQeT`XK1M^?6v!j#*z#;h??WJHD1rCgRDs!oISMfPQh(jGU2f<DLwY@8rOB2fWt$U66EZ!JKNSN3SeFBWdf+cPX+96(jeW@tFp5FPzSphPMU`Y1Mleb=kq6H}N?^>RxF9okdHTaw)5@yF(?iB#oL(*#dX^>1SIg~v;Z`A#_@fyrLTT%?%C&ga3J;1cj0x`-}RLaPIWqKrQ;1W^xi%s!6$romU+7IN14u>#i20CT;thK*&c{?BP=$CS~7|-xlkw;G6lRztq`(B|0CfXZamYg+kczdwR)lG7K$Yzj=OlLm`r^MLWOyEcScilY%ITQFCcpL(=l>LB8QZy$^vND_O6d5peFl^9xw_J$eBR{m?Vy<1vj+WRXMB22&$V-Ew!MdUaIZk5GIHaU#KywN1<EdO7^*th~GlX3TrHLq(x(^2(KUqb`MNssPX%a5BMQIr`*O;@nrTFSTa|ydhFUpYfbzNtgLiPf2_v^1#bs{&Y4<Kyc&glQ4D{@=WZpzM^c$-LFkeUAyQaCH#yW55DHpR~wmHlZqCl&A|Bi*vdx}LBL%#W%8&?&Mzv;Y^l$UYJ^4@<c>xx$8lIZ7b2@P3C+RTIDUTfFKrFvTrNV2&+;ZUS1P7#!$m2IUU_pB%@@<|R%pU2RSoO}~biNB{DC4clINgj%F{&FfjDWq=1pD<7-t8XC?T!@=TXD#4#}kHa~{rr>R}bzFl$Yfnn9`lPWyep(Adh+W~gEq2yB^{E80VwD@2<sZ^=1MAcv<lG4OK7tz0+M`oQO`u3jt2~5WE|ia{J*(akF5rYX&E;Ge^irFQ2#bYZv>_8&^@E)anjKo#rHKNxk494VV9g1%0A;geyEv$0tO#kMuEAavB9LG7H`RyJ@M;L;Aw94so(4dg&<{N=YUu^yND%mm+LelsRT}(XSj?~i$E0@?;p~X5)EKGYoH+tR)|$;dWip$mF0moI%@Y6c>L?CHdpR3!A<btM&5-LqnD(EyBDA$9HUSZi0gP+e5F#hTrmlRPQ1J0AHwch)Ny`RomvdF7M&$rHRoiZ%qe-zoMmXQ(m;6wmfrPIQp+$XCY8J1+7c2fB24_>^jg{u^Ut<YudEf*8E0K81#U(&w$5;@Yd+aSMeJcu$3esS52`U{5Ia};z_#kQkoP-}pwkBwxZLot-bu8rm%a9e}N`w75_Pbl?QLMlsJbcOVVWgDg=@`KPPhMvYK-mlG52r(GdS#mEMOwwDx-mHjA>=AZ8TJZ|Q|bh<juh&H7L+q33)?s59UV^Om!uW3A?%Kw9ef?zTZoOQx`Cqrufo2+OF@}3*1Fv90e72VOR!J-p7-tWlL?ek2=(yE24+E5dpMs%#)R(O0m(kmV}_>fBg6cVjw11(?1c@S49F<tqWl<j?uRAOdo1sND7zO+F5!-QLqyThVasr9i$}&@57o|3*7~I289>1-6Pwqw-eZ>~0<EplUh8T8MZPvxv-;{SZWLjC$YU&)5M4pQtX=+>__Fu-{T|%$+ROOjvYS`n<^Ntcf0vKf(I+zo<P&J$CHLX4o;l2&?~+-=eM8IjRr9Pq(8baji1BW=Cuw*Zjh7Gz9O=%4dZ1M3ir9n@dqMrlMetHTu_oGyElRXPI&a344tXR<n)TU9WA?xA%O@wHkj@x@W1PO)jQ4KjCcM*9p9zB9Bp@C+vNBYJE3x&~Ymv0M*AM5<XkR(KE!dgOF{9;m%te6jRV6<KqU-Bol+E2t1+zoy`sQSR>8l_+=IY+oWXCdlqRolQ^yQpMp?_z!Ix1Ta%`zp%dRV-kfYzaGFb_wsd~~J*z12Q1LtoJCuj_lLbka>iPin4~&TfC%uW_DWEaX3+u@w|{1X^18Jx}mXrlteTz&G#=JSVplufZ0A2CW-xA#@M8SiO-+0Et=a(X&W2HZj-s6%VAWhd09LXdD~ffONeIp{0~ErIb<<xzpZ81aEIx9NsfI4V44_1G)pPf8(}^n?A-U)qqPqYN`ehwcER!5g);nMbRJR_L7<XHLB|U>5VV2H4fJJwR);99^9(;;*-(DbYYgqBvqRTkM(F85E&EW@zeBR8ayKln;$-WnATLyNHXYDw`pN)^TVtVISL60JFCg$njb1Am}tO^IUTh@ahsxv%2?FH$oIp#!6pl>G;bRj63z(~+rDiUw05$dnktRAmc}!ts!1^p$2cN0GOR8SSBx^58vS%|_)Lxp8`2t@hvHpp9uCLGM#r-(bjCc!rY2N-t1^?sqHU0-hoo6DE@WV>92^|chFa+x$L3i^`0;Pt=Z(2+jZIyI`#r9{e#z0Z<|Wmw@(&nEFSc_KrX$Sr^JSyDWt04|7LR%P%*rQBYY-VFCK1zQdeD$+@Wi4rb^J`CTWKZ~dfYH_t3%jiNBG>}%I9P^m(1I5U$zMUwbzZe-TNk^YhQj3okyN!Yb#U3bdtn0AaqkyHRL3BN!;vsos8ZOIv3sjJIe<h>bk=y<8EY?FQIexXo2^ogYHrzd=1~*l@t~-2*GEU|GZJ3g!`WRcMq~_!+*}5H<Y-b&~R|H3l^6f0gbF^w0rAen^H=<uxwhBG%`MGeSB~{c(g3d+p>~hTxN&zIhnyV4I+3_G-zl=FJ^>^vJMXh&Bg>GL*xPk4i41|OM@dQP`D;!CK?AQ3e7o7I_A`DDo8jfvG8=LSe(oYyLhG#j!2}NS#2VALS#(!Oza(3(I@91<v!{afw?7sg>2JS5Dy?USey*DE5qYj@#AbB+rM^ijI9>$<zm&jdy@|7Izp3u=kEF2?0aVobw`rlhy2^}`2XFqaoe7pjnKZ>)MBytCYo@e|Hb#*v2*?0N^Nyx2woqd%jTc^-`XQDd*co5zc!5V!F}m(;d1jwsM{>peWQRxqJ;V^qkcd4mi_T#XX)?bdvd$qx)&j@$x3dg-qA(fcJA82_u$LO?(dz~_idQp8T#u==6@d9qr11!ImnP5><1;v=7NxU-+z1W=j6kG`<#Q%?k?l=r%^`v-EUocYp*{C*&Qp451rZLgUin4LMPc>?Cp^8b>+%!v1P~K_L$qPuR{o<E`;q?)E`FJz5O0?yg)0HqxXB<+hGq^B*Gec9x#Ns`9<&T)-O4>)ll^5F-ate3EBKCJ36;)DZvN-c{jU`3n$7ZGp9}~Wzx$$Q2|W>t1R8p>N=BMOcLdQKxCAJRxT>Z?zQ!}Vja}IyGzVPC`~R}ng*Ld2MNhS`oIPv16*E$)PXbt-i%5EA+R)n0x1~{e&F1GeBh5?W1BfQoQQ<lxF#l%vgrRsMKA(O0NNoW#$2SB#hx`?EVZ-;51d;~6>*S(nR2OCkl2RLW~@b$v3XGJqK#-C5zD|jMpUH?(@by`7bsjzkQCs0U~)OXU=0?ckU@nEDqJpV$$%lk+^wc&Lg9QQE@e4YDV>OvlnSMT(wP{P4k=UR0pf8<(Me+RXZF9{4$5`xv8DZXc8(d-maUL0K$e)4tY7!pnlg~iWnUnd*|FzRKE`0&XStgw4h}Np7v(x>IR+nIz^)^Wm`1PR+Xad55-~MmPLPv1Pd1sTMf*0inl@UwV$?}w3?f5Sd*d<?=5cX<a7xQb$xvVu6Vk$>fCY5GEF=Z6Xh=(-ADamXpg<A;a}qY18BxK&3P?O17ldF18ziq^9!`J`j+7EoI9z~1gpiRD5C{q<lesh`91STN5Fk0gGa?_HjY~seK?9;`5s-vt5~D~5=s{96Ab9Oox{V2kV<SZbq>>5QAVlQk<Jl0&ctScXWICWu2E#cy!U^$sXh10_8ITQyj?ZR;2R$C{A0#u<5yBw>Z9XX>9}b2{g$jpbgtHMr<<pj-B|#aG-)yka-Mr~IVOP-+^3hl#wKNW-CMgOO!U-G&g~U2cNE8&4<eHC2Dv(T|fM}(|OVI++=={_{u-ofcf`H_$>fYqsde5=}hR`O26IHk3%N%w4spEXGDAMT2IjhC}>Fb3X+tPtTO#$3x|0*Tt4X)Njp^cSJ$_7XDnz)`0Ztd3yBW&jNg}v~VSH5k1zRdk(w4{66>i)bVHkH&@y=$4BB|cUQD~udixA1#UBS%c4H+lz)myJ}0EayfFiu|9LjjpVEGpXoY&5sTZdlB5X-7mJ5fxRS~RdzBS_xgb3fe3UnbdJm0-ygm8;YW}Dy$4k*7VhU_$?PH;c*_Lmq6C}U^SLB1Y^NAgtRWpI4R?Jl73e5eI^U1al_W`^c_U_dyARvyK-_JB+hx`FE;;A`<b}S^Ute=O$!9_(g@B~dxpa{@U{@$pEEl+laadZtb*`&>iph&}r=(sX-M~C<M|j=1-M#9(R!a1dh2XR9_qsDwDWS5Z@7(I%+)yD6K)R4FNF5|e;$YEj^~d@wa_Ot8S26frrACL|)<wNAVjP9b)~Q@1AGQ(aqsrlMOdL)pVv&m?3wogv+Jp=qxc7jy6ckkr7A{1X@Q3~u6%-W{6A>izgQ8(<lgxw+Q2s48MNV>WgmaM>a|ON58cJqo?W&R62_lWi_TH$`C*wpGi(7Vl&CbM3J3q`1%27yp;|b+$>xh}+?eR`iCBiT@RhbE6KN+ghe$Uj~O1WEv3fn5ahDl*-sh~{F^4H!zD7l!KP5Nz)M9ef6dc>xTIY-#jRh`;MNCvl6sasLp={I83#29EkR%%+>VVV)hVi*=%tbss}Uj(yKATlfrl@vv3E`mTFCR(9NG2O<_;W|g@9e)hM=B(dLql-H4ar@UCMyK1hMW*b!uhIR<W$(44K4=-)OGEQxyM{2Xa}S|L|JoZUV#+!o>7zS+k@@3p!04Uhc#T9lz2swh%OjFr7vtB*HfC=qvqTw^$y|w<C|na0_G}XARGo98(3T3J{_8NN{}(spu<_xsD7%;_B56h!bE;lw#>GA$22#)rX=It8$&+PfH1(OW3G<mwHJ=Pi@D*y+h?$i>#U|#AP0YfG*vl$zs4A7r`AfG`(q$d~Ee7S<y{6doQ5iiOiD^wB`rV?*^+YWg(42Hy5mYrbkPh<?el#9Ro%5WT$wR%0hLhRoWJrG3n$|>_7!-Bz>Az-=VHhZ`IiP8}hZsyp#Dt=rj%uo@kufm}(i!pKL{%AO8LNTX1qzv%R)IjE#yV}HCJW;;VshF~Wmqj9-OX$jt*OaO*Xvl4dE#LqT~Uk6sfwr#mx-Z2ZNPL`nItHWf`F*iS<#LOOWCkwtdK@8-CCUpBucZhv(k`rEc%?L&s6D}mxZUOV~Sq7kZGhf89dZfMf1Z?m1n|MVcevqz5Kq_P|q9Hh)o*R$u<!KwGfS%ay%N&MPC_vp*xrVT#S+z`jhfsI!BKy)kA#n@h*SA7^Qsc`0Z9O<mQRz-n&b%gBDBCBk%|>@!JyK9(#Ynom2e#*AZO8Ws2psL!kx3?`<BnG#;&{jK)5*ebh5U9+sIQ8Lg3cGN!2{k;C^OWVkZ&uFPlwB!IxdPnO>DJ+_50YLMWNL2`YuBYe^SL2Z|hA$N4}HHN#bE%`l;+`eV_ues)V>5MeScC|<fVJ(d<k%m?x7V32jmtC?qH<3tRS9arfQC&OeE1`9~Q#aV=ZN6I!^zqz))Tw@i2?rQR5;jOuMFt5D6Osm!2FgV&vU48X7zZ@Z0|hY7jH#%6r0A1zNxzl98Nr;S*hdNtA4`Ubb&CPXHYO;%LPm*-brb9o+!Y)hHVlgU3snI_#4K#YM>`R{9zz*Mrz2y;q;e#EW;1D|W9qafp^a=d9UK|Y#H)Y}kbtX*zyStK0Qv?Vz`+L`(7^&MB1i*B-~ugp7HdI~01B{xx>%JJqAcX{fL$7eRwh4+OEfNV*EMxvtfb^YNQG^%!G(EfstaPHB6VCL6_bjw56bOD#N={Pav}n{pnw<%B+@AfIjNK{m4-whGS~{cNA-f8;)x=$s_MZe!zqNn*!%3u8{@`Z4Ta#k$IA10YKX8hD=aK9Wcb;kgTw`f3>FvaoKx_&@CXrOHq=B_^TSld{hyo8iy|U(#%@C^s&Hx?nU0xb$w`S>oK(%MNRF*&ZaOZ)_Ati&^7(UK59b~#9x3!zGyw3s&DY}V2U~Cc`$4Usu+QC={~yA(@e!)?rvI90lq+Au-XibRu;=TqdAB{*QHulycgp}I3zCF({8h;k5W<CUgNk+6KkcsyaZF`=D*7t_NjzE6PaE{;%TTV$eY_pPeoRjCNso?QWOYuxvsAg!-LCR)%*nxhZjY{bDIs4<RJ0_?q;PO-B(6zUR6Xq6SAE>KmpJ>47HAe-FVFy)405#zVf!GK+gpa7)s5QFN;Ia^Fn)`j^;tq>#3mbL(Rbe}f9r!E5)3WFheabcG2i$iWn&Z^V*>2cBIcN~j6j+|2V$gF#AM0hRx{dBWivEIl4MO4hQ^Bg%yn63>V`+l(2<TwV))HskUw&pqlpMBQ(LoSuq%>25|@Wvfl(j+N_71g;uYt5<$|D@n9E->8xvzLpO0p$Jm$m>T_HbfWlC%at;V(FD~#~P-Mv6?RqES)&vWCMAp;8+CMIZ*z(5h9MNUH};)2k)ARzRkPA|54@nb9t#w3X(h_RS7+2!)EBw{6VGU|f2(ht_Q=gKzB%5nQ`ohXtd#~>1xyi~1^s&+W++qx-9Rclc!Hm`S#NaBY^Dz84~!T)!T;Kom5#6(OzEGD;A@!LejDf-XI#bCa<<(Ro;=C_IdbD7Xa+mbx)J}%fvUkpZKFy_1>)!_O}bE25;3b~oth-#VoXEN2KGQnUNZlX{w6_hJNjSjbUrz1H{2CfFHJIQi2GNcly1yFDR0IXD8Xi1lpOjcDA@nU1^L}JXdnm7!@Sr{6MX%IQpsA^i4rYqEOy`uNe!I$mYMd)rjet*YihSL3R+}_pIUuNyBGA1ZP1AT^rVj!_HC5bT=m5GsWx4ote!!T3BWEOkYr617cnLM73Bz3AIA|2NH+O47WDCX2#0}QC0j|7Q!LK)dG%9KrNVHW0gy8K0Bs@be?Y_1d#3=kqy)C35VZ7y)W5p8Vj@<uPa`Rfm|W~e0C=(QRF0001!KmZsXC=?0A;b=ITC0U&62L!^%l*`Wq)KDoJs#p+$8E6nPgv<Z{3<QG&05Gr3C^7QURt=Ip1vxO$S#`QkmRqeeE2KeJ<*gie3Z=dkLXhUkGf)H##;D-V*F1xtKre>14kObU%pLbWf{PlIi~5nejm&IHR;*^D4=8){(=8cZ3sN=wx<`AzpR+dQmrwcu^5{vFyQf!t8GI%E!jARBv|Hq{Rv~~+oA>xs%F%|2q0VokUjMwWM;%MX==~7~$1yKab{RhRoMWF>P5Ejpy=XSuKY)fU#0BjY_6%{i`@5k`CKlZFC9T<u&fCvk3HYvO`d}u8Z!;rv1d=*6oa6v^)`LZ_zUna;Ec#CiNy`zp*9uib{}GKJ9{6pjj^Y>208)OAOP^HA_=EtT|EtnRX_6~hWR~8cZZ>XNm19$i3vqs9lD{B;jW{fih6OX!3!1X{o8RFrF#5*~;R>F_ZkH~JL=bo*>3bH0E|i+p;*s2qmK$H!wd7ISDgm+TBEe*HdPh*?+&CJE*R>Sh8=%lxIwjW%G~KEw;{M=lLt^0LM!!whDv@|$N)!+N8380qOWJ%fFwVDV|D#$k51>T|kkBprYvm(b(+j9X09yy}7r3y6(&e$i0e<NN;FN9A%ekwRzZfZnK@h@|8Xz`ZpN7L=w^`zulsDWogQPc$U{ehba#WdLTsm@NXA4Ki=_p(q(Wl#_CPpxTGQH!~huQw(pJnj2BZW6pFXAb=hhJbU*><050QqZaS?;dT)eyU$ikBdwvdO^0wDX0F97Y(|u@@6rdtuL2NSKYJAljsK$`Iw|AP9!P58l?F2wwBB5C~szc*Bfk4(&Yk#q_Ih^K%OBg|Tvw+rgKKScPH8+xDP0+%lvYw^(vq2(z-B9`4l1Lv?~_Yz2RfqPT-J{4!*1ZE$YPXDLXAz_CDif|292>w&m}3aA|S@RSwSGn;AqO7a&$5rgm{hsJ`IYe6Hcc`Mwb)<45E7+4FW)Q+n@*n&>9tSfR+Zy25-6ilS^a~%N@=|#7nQw=^V*sIt^ZT+v^G=9smC1ZkZnkO7!ocGV6o*>N>yxlw~Ns^05S^r;W&aU)oT&i!PE8^)e;kklIp=W+rWP!hZX3_caVN9`Bqes|W6lY|!b<zE2c)Q#>q*ImcluaDVY4G)|7$_GnqQo(efb_ckd+GFpdPS|%4tkx#h`P5IrQ}cw!l^iJ;bsLOXQ5k?y;go#{>Q3HrB<lR5nc{Zd<HbkO%kQ8`l=4M8XIYpJsOEAAE^$?_9Ol6kN6<q%EvsL@!9F6&8FsxC$F6pz4kY=Ma-7zW)^H={S)BIt)2*kqy)O6D#j$PW09ctD28h_xj5Ry#i>L5sHvHwrSQlE1W=Rz{z5llt|UWq3caaYn+cHH?A(E#nPjh*?i_$6gmmiA1*IL7^d!1i?B_o05lIPmj>e_Gg245}K&F!Li7O#qk%BCy5Bo?5gi;AT9c#^KcjECNlmRbUk2MhgtG-nO0FF1oykR`N=mLv;?B2s$9tLxx0O<;5Wg&r+o38b-2IYt3tnHGQ*FsO8`Mt*Jb@H0&kS2@NdZWMnLLu*+G2rDO8+WMBp$s4@GP-*elBQ@Pr81l#M${#e00qqx01SaA!x^n&$f(B8upCou<3TAiV3rMIzk5rWvM7^yNepavDi<rsDot_1f*u9F$_lzHgh89z*-|;7&WbAAIR?ZrGCCYue{fqY@|dV;9!x(#8VTSWJaX5uA%+Z+rw0o*s(|ZhT}zJ*VAM=q3ZOlSJ=K~gI9O6=sA3!aN>I5AZ0*=z4{$d~O*Hh4v=WzcC1{-!Rzv{;1YF{1UYZ7kBIC<uc?tptYbAjTt|9$-FMs(qX9)Mk1~ve*vY|Il%)g0&6T%G&BseTjb(!H6<HA|ITr^$jjI>@n^OeC^QI>rcdHV%?+_5uhGA+6|>CE+XSfQ*G|7qcSYow`maauuQ#coK#H})OpcCYYuG`+CxtO+@&o)&eDWWn|7RbYMsUd}&+PrwxS7k^En04oAd-4cw|NC({=0zukVu><$u{e;*Cl?@$=9I5*5NxkZb++tjNDx)fkB>#}WuYlc7Tw7=4c_Y*Q>VHK^0utm>N*~lIQCPfxXha#}WGcy+7=~;T@HFrDQ?Px6R8wlWjP0+bXki^p9#FF=_8SO#Zm=AlgSbO`z62}rjT<P%b)X7x9<iNP??Z<sy-2VcLLfacEOZ2_sQlE!6v>m2mv%N~fL}B57w6?BfB82+b`&4`zg1G>$+glRySB^bjF)bgys2%geu+C%U6jU7-LfrzwfDkf3paydi$hGe@utYP&ka1km`c2aC*)K#)~UET>gd_D#PaaZ3h~o%uYS34E5n##jYS97R}9DcdjIntKzKyCb~;*PrPS3S?)u3?NQJuGoH3*i>@^JX2TkJP*<7a0fYOYcszMr}7)=0N5*qs8ruaxIpvxPXlvA$;Dt9bf`P`DY(=(l=1=8f&<az<h84g(H&XX!-BR$by@r4~dxxRNH&^M4BO_<_y@L7<`%uUEXo7r$`Sa-0_S{PGx6o>CFGVF`t&}*F__)Y8m8c<CmP%v2zd4tpbFb<rCnF+|xRfMR6`fFT5hc58->>&j`v!JejE~CA2v0I8O`;A<)!NVbOP+^MgQVN{7g=S&MIuVswWoU*0=EFAPlO!j<skFC<DRimy9yhF0Ff-0^qg90LP?wA!V~jjXwT!4krNUIp+|b@BgRo(FZ3O&YRox>7gSU(&3dGE=2aL3Ct+I};OtdCW=aVwK2AyRiZKuDkx(RJVdzAPs*pG%{YDaSAqgPyy(siumqDlf1D}GSwIa=i+KD6>BC^+C@V>|188fOw7h{Cy-N=oaHnZWm=Ux1!|@(?6ZMd41^C6G{Tg}$`qh6zw4JbH5KEgH);kd*pdp?+B>P`6{;MK$02R5fJ3PC{!e<w{P`42=|EycGDum>-T-B#)-YyYYPMjnomrb9EjuB>l>Hga?Ba<>L6`+%f`b56lW{IeKlSd&Y|rtM(Ijgutm0T|>;s8ID{H2nL>dQL`dI3?^IwziEAv?*Mv%vJMUR{DX}iKn(pOVyP%}l?r^Ma+nZ!tG0$Jxg!$JSh_REsw??539&qYZWiZ>L+~%+p!nH_klipLQdx!oF8wZ-*Y`cT<=H{WRU{<rsc8{|3q;wr;J=TDz@0aYbswX!lsPwBBp*>QDd=F$Yw&CI+galK$j+3478$5hHYHk+Infz2t|mVQ0E62}hJaKp0TH7HY}JK21)ly-Vd+gunMAxb)TL4g6o#2%H?74TD`5T-mCaZX%uH>NieAsLSw)Z0QfNT?e=Pw_@T=)*lR%4+w*ra(RN|a<VcjoPc+QC8-Wb5!`7eZ8B|H-7+buc+&f%tB;vF4cuBw`M4(~JZb2Oh==n(6TE|e}awn<WTySYuc{oJO%rA7@Zdj4JKAvm|{78RMF8b-teu<pY}kTOGef8+6jW*z?SATwnGm|MO4M2XKvb~`Y3y#GrE?Z;Aj#;OF{$xo8Y*ak=f!Q}WWW8^Sq0Y;CdrIU7;fYj?^z#cYqrNV%YYKaSH)<i&l4IkS9cp3(0KMK$~SG+;!8K3b>(z|x62;26RAn84IhbcIZ^frn2VT6cs(zA>Kzk}ME^i3|A?_1BFHVT14ykDLe?Lml<Q=GzX>6cLWTIC++{{;=Gup?2r%b=ALw&(mjs!&q>*%C?}XF?u3>I+WYgMG#>W*woSeDK*mkd^76xtQ|QXVn!mlePrpJV-<~UGUNyMdfHwFh!5yJEJg&TYr_p4IxEP`NdbfV{S=+18)lJD}AV}X7jQF&ti>)p|ZL&Cs9=WWH0Ic%(vHEh6bt&nhYEJ7-q_SXNa>4l<*wtn4wo$c2iTMkN<ue`VuG+wH#R^e~y5C+O%->(i3t%0HB5}up+VDBn2%kDg`WFO(#X-@M^q7dxKZ&$Knd&)YfA~K5%LuD5Y1^0#-yKYdCd&0G1m^{hNjn)>LrX!~nvK+*%<_6~@2`R$WFT_JdZAS?gMwTcd6%3A<0uIUaY!8-|uwJ((3Uk09>+*p@;BTnbPeE%DrYt58}@n3)1U7ZEWwBLQFPHdN;6phg<S9V8;s?Hfn#sd?9WYfE{|eMb*@KCd#wm1g?enfUsk%zV3`oKDlREE;*FG$tD<JE_l~{WH0#=X9dibv5r_PUWrZLyMxtXSI1jcph(Cb4UV&{XL3OI20;34y`@v19BX?lCKZhxALDrbO~C^xGk_#jjDZ9>N^UxS-*>~F?d1hb<s%HqRwbzE*cExKW*J7K9T^##P+@DL#@pPg0fDL*20ByYv)Z)d@yptVds?Or$<dmsEUMGxRSv^VD~>k;ySekb+S#Z(`{YE5$Ju?iTZbuOszy(=!+(s4NP`FvVq-+^SrsR#-*rh#qEF0bK3nQ`56RKy~M!(5!e82>}LJUk)8()?y*7=upm}a*s7W3=PdFI6$1SW9mZS9A6c}N!QX6ngCyBN;EiwmS(0NGdk|+im2;bnR3p*43YaN?a&Q0cayOvN?4Q5O@`+O^%(%siH7~$ZqL7mi;+2+@;haChETmPt<P}<SA|tN?1!stJ%j1IE9~Wb4Nzk9nj7hc-Z35q&XRO@U2e{Q^Loxh`z~87q>GynTU9M1uJ*Jg`q*Rv@(u`~ouHvlC1HNfIc&Zjr@`ysgl?}qGBKt{{wZ&-74CPHG7{#ly=is9XV8u#;w}Va7=QSrtcmZjBG&xu|$B|UUI6{26|4e6t%%wOxvjQElK-u-YB`PdOWorWg(3>86aqZF1n}Nj8M+>(Smq-uG@)Fd3-Rg$ZSyBu;Chn#fv8TBWt&jXcCgLpb<x`4=+5j6A_@m%<5lJTVFa+DpCwtxO0q9$KfCohwwW3k5UJj$K6hrN2&YLjBd2%m9aYu#3PJC6M5_^~VK<D+?`2BzrA)D7ydRRRfHqR(ow0nC`bv!$$wXWVdh9Q`^l026f)*o6hujf|}eQw)?Mk}VidWL!+Q)wG~eZQ}@D?iYT=bX7<eGFM^R(bV|D&{jwhQIzw`3XXViu=5j^{IaSZ+I#-@@2=ioVS!ugk<Hr0B`Fp2o*lO<V%3`a@@l+Ii?%DZqQ<aXf)XvOE^Jt=or?k;6GSM|H;VdQt155xuAR`ukPw66ij7};6T)o%^1Z}0m`cRmkq>AC1YGAujeVG#*#U;Q&kQ_caAQhojn*0L5nweF`O4F(?{I|RnxDeH7>DcnOJWfl3ix58M+<KI@gy8>VjsD6Yox1!i|;>Qe)0XM#vGz*JHG0u-6@M^9k09AQ^U*o~)>aKxS3$@lz&qG7@7SV-5cU;Wd*V{$ja_fHZ-Kr0F<2QuRaH%Ejpj99&PLSLS#+>J$on>p4tC*jtwFkl~LL14?fmV~A%?M_ExHnZpQHWnt+boSE&aqp+3H7=!w9enxFg5!KC>muGEs${q<93nfK!t=`C3KGMywLGNaUy=gf0ui58Ex>6O<bqomyK>ZvatSU$e2OvR^Pz$vphhZ2rWf#1e_b6xfh9)he)gb(cxA><)_Dp*-$c9yh_!i8!@mXC{40um$c<qBB%4}i*4@GbTi7#_05=&dK)PgZ~5rervU-g|<z!wSz0xV|44MA?{JBynW-i{PB(p*>c8TL_@*up7ZvV_hA?Wj8AVWOBvJY_GML9>SC*aU%eq1Qp4rE3UQ!zWs~8j5Nse#G-TCCJ`IUfpqH!&=<TJGJzYWL|(Vj@r5~QwAP>N1x>bU#e($*~$_T*m{0F;dV^hE~AUBgNpG%J6%ovt8_Gn_4a2Y+BB8Ym_pOyh*uB68=aU71^FaEACHwB&8LF`_vIiJ63)yiWlfn}F@)6+gxy}CWC1`!1KA8GGYs)_A+Uyh4~U;86JB{Md6&zAqd?3a=ZsKEN!5Gwi_^KpBP>vocyDIQJr1R=Iz7nMDsg@!$X_ah^5O+x1^uJXZ43Qi=OU>>ID42QY6&RKH0J))BoQWzVDh)?$ovl|S3hz>@K9F3Da`SZ5TLL#@&e)NcKrCFg`=e+ns>6rY_yhw2(23`>{0+*5fToIJ;`y^W_du^Id<$Y7S<|+)KngO=E6|0Qg(RRbXLNj6fMSQ3IRKmy41CVJrA_!&@SOkD1(_%r<b~G#p_t>W3E+Gt|=3+K|0ZS9SOMV=W3|v1W$&eNQ~Wf0CM1W*|Wmf>SeKj-h{-m2U0@xx5rG?gGmHf5)I<B;`ApNhG6z|qDy{+iYt}Qb%JICW@dnStdUSo%938w1BSF*!ynwS2}6!}_Tga5$H+SLVye*_G)wQ@+3D6fLW@q)d)dw;Tj~PgObv8Zms<9gq>jXlRQ*>03F@YgO_kl8_(<~M&MZZu>W4%SkoSnmhGDSvU46P%mf<q9UX``QnoDWOo5FAWkd^Hg(eHG$0epvGlja1&%ixE7PLYrIZ9j7eqF;BroY>NnKHk(&$CxKoOQjh!%Vj48-}hD#lHOaHhh78D$K@TAoWE@9D?O>TvaW=TYv|oHnP_}LS>9(rX*#|w^<q6GcdyZg5kly6#Jz@zXD+xLQ6|lGzZ?<TFQJzV$xa=SP)LSyqa3jt^#@HSN1T7ib)%cf5kphL6C^~`afIyHCMiYrJj0TPB8<nF$ZWE-n$J!21(?yb)NsN8;8rVG%3yd<dk;=$W$pM}(pY2+M*7~eBl!b~Ici$<PnI9(mg&2F+%-=fGO>JUoP1U+E*7e_RF!lFc2~}@A&%kxVtI1}SGzQFK<s4$^i|Zci&>elqA!y$n2>b}<B_UKCT6wW+6qB$u}?UV$*WU_aKW7+hQkI1p5QokBCi4<+nPI^tcYdKHopbeq6dx%RyN~Jo;g;dvxTX9B$F-Cb7Pd7U~E)L6E8jq&os*<Z+{b4l7n@CV#~WPq^>=Wt_@l)4ot8{QRPU_PJsHUv+d>3*b@g%<VtE0+GCaE!|+-jjZ#xq!jeIYZ?-ZqdwkN?VykrK+~1YTPfcc{>8!=1RiH7S@I4_ifJUsddR*KB$6)=jGkO?BoWTtU=zzXLVWbhyQmjFni=*?GBFk*x08Bm$_=tv=?i=0%fStwGzJs+r)y37X4|Ofndfb%e$Y;|fml}M`wN=G*6Ca1gYQV##;J92;*I=9QfImXUx|fV3n^28IJEuW`nXZ1xyHwvSZR?nPa{c6As28H(^%*MA*l-a2EsIM74oPjIVTY_VvfB6xvY3X>$N4T;lh|V;tsGHNV)f1?bwcW`UtGqzYWaT>OzLqc!;d=9Ru}x<A^ORNq$MG!Mr4CJq|jniIWKLHe8yztxZk_zgPl<;L0=!GmEwi{yQsiIaX8?ma;VLXl^SwYj#FmY9oGz(Sr}Os8?vNqtomqLwT<7)(Io|QlXr1e(C=0p3p2oXJZV~>=6wN8t?zHS=mWBsz8afvuM;nIuv`=Ak93Wdb3<lbm08M|@Y~A0G$g?(V#o@8f%{RYXC@V#JF)l^ySZT_cnuj(G?!@!yr6YePPXub@PIjviN;sg6p}&vG{m6;8ZxTbQ}!z7mn!<9D*Tk>Fx~$kTth0J92I1VdyH#qKD@ixYH*6TpM5pmMRi%x3na_ep$5Z&s<D6@^4qXz=HJlSALx;aY>h}sq-O_-IILaw<7;m0suUCbK{;YRAy76&&H!si=h##t4KK3Xq=PDet&Kas|CSJs1ES}=4syma^@B$K(3v|^PE4Bl$=8!dGxeKt=@@h@Oxu~#<lYOE7>2LV9$Fsqn;;UdT>|I@rTDw(3K*)nmHT)=ddIB&@<BA?;in9Fnf0*tRnDbQ49f08pxM;XD&%ipm6T+%ab44$dHb&6^k}>@0b4ho=?#d@s;l)v`(Se>#3GH-sA&>;0e7s_LeZ4KzCWa*K>>P|?9`zmy43@7fu=l5lGz~PI_NT3SV5g@l5kB8cEJTFhX+kRNLUbWl&ufa9R;i~hJ28P<UCVWu=OadYFPukJbreGTN-Vr+Tcsisz`YiLe|FF`8*>0Rg09V%hwE)ZOWIt44{$<@2;X9e;#<K1yYMN?D(tx#?sQU^t!c+DtZu_7T^)tDB^HFVRLdjV3$v_$t%Jm3-fCzi56p1qi>^0M-M^j{Qt&XFBh%w+=B!?L08cLGE<%@S74{Oj7e6*u__b)CCC)ae<K*f(ua*nJQ2o}goY)f?#ne%sMMgPsTJ3Pp}8k=+(;d8{N==Lms{BWLR)}CeFA)8t>nY3$cPmbeX2+rLQ7@VxQ1f~bP_<kcMY|XritwV2cGR3sD~K-|6=XCo^Ff7>rFaQJPMbyh3nl5NWm|CL#?-EaY)lM|MT`!$kwSFr1h)AWfd73dG5oB2632>|7do|lk<%xSiy#(NGoJs2@SL0L=4>XFBd%0V#fx*?TU326?{OXow0rl4Tf~@!H|p}bk4_?52c-<&p~*`2%&xhrm8vU#oS6hVv_8G{|!l)UoaDq9(kykoXI&PlNJm>)*%`2i449uu#b)^mZymllXVna%PZaJ8fb~l8fm9Ezs*!%*I3|TOsm2r;|B*WvJa;OtjP@535FCfkL-k&KW`unnMxif)d}bD(WF@;gXJ!YkgY^&Y+N*dJ?{KJ)jCUtV5*X#WUy{VMCLnUl1_+NH@>n;OenIveD<h0ENYaJVkd@Y<q&EhKG)L*E$u`hMUYwZM?F;?N+l;3eXTS9q?&bv$0+4dikyjlI^1On^rqR+jUc__pCoXBDP|SSB8PE?4z2=79H!_E9;ld59AVpFVNspGN&HRa#M8|bvTsKI`V1XVnf=O;*b1$l*T+bksd=^r?!Yq1-&l>)_(u(?I;^)za(MgJ`2&wQBM$-HRS&k7SLK@hAej{ue3=IMJgE_l3q5$njUR&85kXcWLr5JB!5R1JP!+9a`o)%gJf`;m$@C8>PKZ_UIdR?TYXT=aH?Ch~?cfa{OZBW`gqL5bL*#sjKvhbE#-hy%5BOyhvR4)Gy$MKY(+@jn^2{;7myyTzCWQJ}YH2JU#rWTHF9k(X^z_;c4Il7Cc}z>zHr1RaF{DD*KJ$~=1(_2sa|S>GraD7hfnjr6c(BlD5ZiFl2_vT;73rb(-s@sL>kxi6WKV+emcqY_lri2ix6SDTy=T+Z{sMkuU=5=ypo)G<<}&Oc0i{6qiLP~WCw+&Wk&hcsaE{$~I&FmFu_<crWP^<h@XoMXQ8=Vb-!J+aTG2(U+Jaa9ntM1|RsmGl>UcGuD(3R``wWuR*>OVd7AQ~yq#So&tVp=j#jxs+87(C1;?b_xx7FV&>}8tR1hT<M)8WzK$d6<{{Ur!s?fpyc7^%JsAmnZw4O>9|{f)aAbi66E#$S`0(KFauS{DG@H>uto^IO3IdSh%x{@vyj5(MGlW1EYTgPb{JyUZ4QoXrve`1n=VV2=kOrEfZ;n~~ql!%XWnTI1H^QZyYdI1DI_dImr^jot=oD4)LZN6eR?dh*;S0QE&#K1f{`r#fHv-O|KzNfv(WiZ=`8&SRZ+n|2@336|sXfo3nUA2#XgLR3HRRT+@dq|63Rf*Y!{%SH@va6xw;twzg#l@S{ya{FjGYGz2H9C0eGQ?CC{6jwj>soYt7@=$mfzR4t>qach)w!Y~X1Hl~cr2mERHgrcNg#RVvBLM=TJLG?^e2GSyRCjrcJJL@|FY$=7=W@jk_)Zjiv&Q`;j_<S6)WK@5uXI+M#;4XlF&eDGoHW@K=ucBgfKVcdI&$>vvb#jy?u@hd=qZ*jDxxw=R6LqRe~gFO=`NWDZED+!Ff{sE)DrNl3S)>NKmZ<!UZgA91&SsCmisOH=&s0&7YAS`uhIu<^O~>sjBkuxT|7;9T^LLFJq*YXXgIwy!hqwOX$8oQeA4%Z2qDFiXHEB29SV6)n#4+MYkidukm*jc0>0D@WD`^ZMFS#8j3ID~NV<Xqyjen=fken>hTK8cA6#ma2Gf^S<&-U0nf0fB7`Fj=Y>?n;Vj9G69H0MzV}*MaW&uksIp#_>4?DD9bI7WKBYN^X2!!i2!9koZkY}V7Sb`w(;5~+xLJdA4@+P2GfE*0c5%ce6UnR(znaf%$KrVCv5}z8CZU3k$oCt>Yw#0?Zz`vEg6k^ht>+)>#>oMslIae9?OJS4z&L#k!57>tT09fbCKW6f(oY~tU)nUz{ospt@_^uWGTCs5t^J*qmG&S4EWnw0pw57qla9;MPB}6c+$?(nD5UDXliy!Gq;!axZY9j4~_AgRYyj^)2#2rWe-d}uHk8sx1EvRyWhCE%CTHg_z$i}n0YOUlOa^~MK(z!PEn_)Fvjs^qACs6fNixzo6zpy`X(U?}}Uee})KZXy9QU5M1){$mjCO=RV8~Af1>Y$x=q$Jlgm_Bav0*A^)dpwnEltVS;mH5}UGJAyg*&mUCx<>+VcWTK#B`*ELV&A}Ma6D}LX`3G!)MuU;Qz<RMpL65h6TlZV7Nb|e8cco-ac3V#Qqq7?WB$9kn7FA5pFOOL$Zmbn+>qEJn`h|)0m<Ktht}JyPzzM*lDB~}F%>gDNLG`dLvBD9D@*8X+XDgGaL<e<w0l}t1&A~bhcK1CnQ2Y~4?s4N!58ZgvCEl>8{F>dfs8_Y&NU7oxj~xdbg$qI(>6&72I>?OEOETepOW<$moAgA1y_iX&5Xbxp{#wimv&)itRuBA0ln<e2)2zux>0VER|iOOomaD30X+Tc#W8jw=h=EEIupjINxGMH{`U25=1MIp#@QI6<pE#DVdEIbx_6>qy!9D+FmN1L4cwN5UBbQdKfy)lVK$aHgNw3cMYPZyZIjm|g)4$Z&-s1Ju#)1@gPnz1cKMSJ5=FR5or*R9<-%$`lUG@o0x6rtpOc6w0bo@oL}>}9A6BTqp}bNz4rxnLxDYpN!ybS-?h~cfx;&GmgAuZ7E#aM84a-3gC}eqyBRWXbDM|FdCkjhI`+)rxsjEO(XrIh<#H>ep2eL4N{%HctBTT=(H;<@T0jU`MA_axQet;yuK~7(s5`I%UB#q{)iQt42G(VEMdEoT?;Pq=ARG*U!Tp4cfyAv8e{x(M_l~fc7oXiAh#>r4}hM2kXDIRu&C1`Qb0eK0L&p5_#P{O05aatAyV(iG;qTN4B6Vn>WBMduq>KTZk7JsYe{9`~iB+@_VVmWYxi8ftUQZIrmRujkajx_Dz<RA9~`QS+J=9753=P@4=CnteVCR$K%w0u*CC-G9{ZYWBTBRZn?Z5{b5efhrwHIigNR{?}$J!BAe<fe=lEFi|*RHRb?0}%UK5RS!B#k;MYqrA=h8}k)Kf5sA+x<_>*Xtq>lP8O^3eiLen9*K$Zy2v*s^;wtiL<$%LUWg3p`-Q;goBkjPolj@d78V>z(VCmPyT8}mIv})VdOYA}7k?dPiD4da(qV)kJ~H-U{6c@n+0w?Z*c=~WBab8v)TY*+Wm87eNFW0i1Qzei6RESeVj<<|do3I{c-5-~Zu@1;c{_4+tTm%pT=_r*(=a2DoNeFZEfEx<8#u3cLAc{ip9a$iLkJiI?jbhRK~1G<L+YX!=2rNE0>`zi`f!Z0-a={cV%}c79IC$ad)s1i1thw@WE@(eZxEgGHI7uRofQSc+ZXijEH<YOCm>>L>)`s+8CZ5Lm`o`eT3~01X|<+vh<b^`+LjyjX{5{hlY|YjmK&Z&8QznH+%f+L6mpf<+MuOq{t80bkT4b>bSb-?-=IS{{sagw#15LeFa#vw6h7tgOTcyO+UsdSbBW5mD^uq2t`c1rIy)e6G8qF<grsS(2d+g%xJ?b0&~G-tye`4~7pbY4*Ns!HMZCsLR0r+TA<gpk*|S-oKDl40M};VXc`{H^&s2Cguvoko-U_(BD?WLmR$Dv?)EYe@itEGJ{mxv|vuHRL+z^DU<{MkJfk{arL!{P`o8(2br`gPC<-E|>Df$|W4i*6!)qjzqzaelCHO|7Sx*C|kKE<TnDL$37k#7-kZUoexn}2<8?1bsp?ZRsg##1>4Z0JL>N=h}T*OnkiEMeR-z!Bm2WibyOw)!k;TnfVPG|7K3TvY?F{?oA>h!G~m*2=?D%x^6E7m$vYVlLVW&Q&*RvD2}rLfGSkaR)8{Wv9QJV9f@o<OmvXfsqasU*ja!zm8UX=h2X3^f_vB*9IxMBd8kr%Q;}Bf>Fr(Mv!6fxx>sS#B#>u%gQMh#r->A%souQh?PTW7_qkB6Ofu@%%bE%$;Q-FW{R6brqt=^FfLXdMzN{#v{nf5k7C@}SyI^Rkxl?xuTAuYH`ZlTHhte)jJLiEnXJw?9<K^{TbnyFB7pk6yl-zGF`$dRm;)Nd&25LG>$}wBO_rokZ;V_1?}ODs$-|}V)YNpF&gox5t#KXVWu3w0&<!qyw&Xd!OU7a*v;%mR%YlLi<v%(lC6Q!ENyCz%!yH=nR+k|ux|-j<l?Qf$MWPoe9`MfUeb$6gMMgG`D7fZ!r|Ye2@CxegX4rW5#Jrvb+U-2wJvcYFhD*?T23tATZb?|{oHS24C6pm5c>g*rQfe-|0gexeq*16=;2v37zzYX;=_<WYYj-Fr0=_rCC=nq;TN(ZtiU}N5_L)efFEe(N@IAr&O3089lT!Y6qU0Q6zeUCOqeI>|M;6(vsv9y6W#C@S_w6DpK?RMi!kJYxv`|HaO5ozax;wQtC{v{oPvoxPN;Q5`DMB@5iNP?XWg^67UJ%Q$H`Ip(xb-eM4e2tPY4`gM4jSece%^Fy<NMC~2mHNr&1$Ens@wYf%5+e&9ea!etV8h+LJx1vcRw7-bcrCz<T!{*4<CKO4KI@+61^RA3oFFEQu7iApE5gC4T=MHsc1;hr4YgNzm=SHAn}TbRJCknW_QrF4f%^t+3mb)PH;>C5U`KEvV&;3=AS&b(4Qv+yfy5$^9T{+eFrdHjj?MzRcC!>^pz`nX#(z<QSH6(%n!)W(Ivb$xS1(k08rr5l-@JW*Q>Nf67!DXzCn5Tyrn`zqz4wR<tUAgaA9VQ!L6eu8ndysnVuTCWOcybM%bxX5Zk7uFTj9T3n9fe69phTm|<ATNq8W9p3J>L%d~s&pEzv{)h*HZ`gso!xxJHsev>4hSrKmmW^~8?uQ>_G8eH{wo$>Uq#i%PHXB7dcc&paLwg_+k<#lZSSKx7T=7ZR8Aweub`<l~`E$k0KiiqBluXRv-b~FTT^W7!@v|@r7&I@k%hM(X=5g(*hq}?qzNL7l{rYkXtT55h=A+woGM=4q?VLW4!^x2E{mCI~uE~}9aR&LXGLjXrAlQCG57{01|sDWvL_V9r>M^t^eO3!0TNXSNJYr3MJlGt|6Kczu6h@#k(@TPRwK&3ghmT1~uOT;FKP-!KP9P^qT0ob@iy5%SlpUZnn;A`6@HVc4l`l6EHGb(MV@+;c4jIi$L-?yA1i4!m3(e?f0*Ew_o?nGG<!4lw_0C$*DGrJM7@cEc)p;$!(kPAn|^3HWMaj?CU)Lvd<tN_9&h^>`b6Q`TND^_X1bMQFr>nXYk{JZg7np&?Tvk~1N_M_7+L!!|+@tTs_?}>4jnA7uj{i09^YA4$W8Y31E61B7KTpMvLSWw_B*mFo0vW&E)1zTi5oMNa8hGq?~D*!#YZA{SW9UtguXeqc)&wSvxyWr^+p&14WcDB;(>?@90m;rN(8hDH%=l|cpeYVaDV~S>=);ieeW)M?;<q3<H93FCklASm>jb;`EJGDNo&t8IFW`)Eg8f-5Sd$4k610()<z2u;BVYam>Im|)#y!S3l_jgkMEnD6q<@h}|m2KPpY)|>Ajlx?~-?BKXR_<9?XpwsrL7+n-t2{g^W}y;K<b-(Y&m&?lf1KWo1^)*$NBCCVM<VZBQWu9iY_BfX4cN4=yOGH`I+z<8(L@(+4S*KvcBsWop*lMEhG<t)@(HEQ#I69cW(iwYUIg#_DYK^)k&Tfe(B@d_ut7$lm2*L<QP$AtLIUBC+?2!$?No_#g>;5b53(!GgMB~?rD2bvk%T9ghesU5fty^pKtKIZ@I~@%Kie&!3X+t<pS@_q+4yEh<C2wzI0CJ<C$<p?^WB}iAQF3lA8o7BZW1Pj((ky7nQKtBW3-SQsKB~>dV-w-(I0XZ(-_$19y(U!f~DAA0cU=OXvnXF<6*zpRCQzpUo#=d`WOQU;|F}ze7{tsd&^c0WakgPbE`Eh)1Lrz6Cl;_jom#5LruP@Y5vH7FLUGZwUJlV0vmri6q>a>3)5ZABI&s=H_LkG7#_gBdwDIodR4va1kKOE$e&bMqDf^0A4Z}6fYQiG?@tC<bD}}>b}h)K1X!!JrE&@7boZ1@i%7*s6*5P4`6C6V|7aT-RZ!N4k+j<$Y4d5Tu|(>m*;%lk{<*t1g?%l6?k?ndY|Et&A5*9d&%Pz?B|?{0d5N(eM}t`yUSJG`V(uPYkK6ubo1lb-Bkk1v991W=V}+(Y&oomAGRAPBlOjnCP$URyX5fve@Ar;ZBy3;lyeC_J(>_@=ta6_pLpTd569tf#M;XDE;BZ35w)AiZu7`({Ko&_8w0|sE>3P6Iek_=l;>0^6B_Az@<6`|{*w02L2pAe0qm_*z$cg*XQ5EKGxaM{A<5DEi=Wo@zmq%hH+}FR-`*rh__R&JzJVE0AQ_GOiWF!$palyqwAIjE#2v{rx$Fv<qhM)|)v7sC3A?y<ed`uO(r*5-xn@J8umky;^d%NjsvkGs<5EwM)j7gy^vTbST9-emC8W00s&Sqj~Vkh*`hd+od?^qBmBw>(5pgk-Wlo+vtM5L)$Jk=r7M%Xwt0B~>Ambh`;#J)O!((<e}@~)QHbSaVtJ_ow*T49;a$m6MZkE91gh|35tf2}3pVz*WPypS<AhhHT8B9}*ACQyNZ-$Gj)J<4|^{aUC!x8x)xQ3KHZlrzud8&3BsTJFCw%r-<NtR`afZw&e#D{EO_SaekufcefNKMHv0`#=IXenTZZ-4Iyb-`~dc05sL|W0hp@?YQ=<1gHV3Y}m?07bhVQ7(p?33Mt4<>lAE~Kl2BIWB3m~6;ylDIe<ny@48A{O4Co75XvjuGEFg*uL%<-uAwYH?7<M7H&4Ie$OhNurw+__n5lNWN9(|@2_(-AFvw3y`K$4tZWE<A9QnCY;7@Tvl6)f~*jv07ar1fp5j6$}B;)O_GniS_Da)s_cWM|?s)cJ->rfM<^A}C@>kuBvZ;as}hxCZBy@%$bK=f{*j}1i2MFpYAWI6jAz+bXiZM%Y9Jn6}8?mMBppS--xeR6SYL=0-F2HvWrW+Rl~Q17C1lZAOm-w=M2Z*bDV5|=)cP24Rid*CKWfL7{iZyf;I%x3FrWN2MMF45dGpluSJsQ1b4ZVASvQcF35g;KeExOi<klor^>FztatIXoxTWmPy{7`*bwr-IU@6xN<@@2$QfKOer~@srijAm~8l@!g7);*mby8BU?BIIDHwW=-Dcv%C~=>~@NXMoBX0SVU#bmd6m3bO0Rhu`B{ZxkX`Ro6Q`QoaIV(szZXpoqBu0qC^x6^htnj6r*X<u&UbIGl2P}WyKd#!$W2doOT!Mz+(R@loDHx9cQ99YHwuaYXJhw<*Iq8qe5y?o}xRBbhj+m>ARUIIt-MiUUj(eJ7kk#Ko+s4xJxkC6Ti-Xj&IbS)*}+@*S0#9PtDc_uI1!S^!=b^L|^vyo}(Iouo*YMIa%>Z#-$x=2HMv<QL4}!lpPGvN#T;yoB^HCiUzBahq8nDT?}EeMhjcW5~OS-m-OSGG=)etesZ;cG`@P3YnpZg#__uLC736$9^>W7Zl<l7vV{?qEkBY*SKF|DGCRc)yzmgC{{9B=LJbS!PhcOpIoKD<GZ{dDO^wKqasY_gKiDmzx!zSv{5LD|(Q{*Vo2|qXDdm`rg4ywb=!_J3wqq6*oai<BRxmt=Bw@PGAPEn6XBm^obN_T&K0>`*hIm1Cq#;DD>SsK+8cOama?Oyp|A0eH(1mQx52m7&Pz*<CyCPpJ#NJ;7O`Fwr+>i<8%5Kk8Fa;>UrX*6B>Xp*)slACZj<Yx+((crRxI0?T(=Ys&!Xyw{yDd~P^VCqXP2d+Gm(auR1yKaBqf0m^umL^EyQ^ScooxpOXSGos(#R^pp3{PkP!`*SveU1la5BV0dTHZP^JA3Pa~MHZ2!9R|?=x6CN=G@RV~9N<IZP=EpwX6bag&QNxtnCUEx#N63vRJ;^TmvnS&f`=Nk=mq@*#I0`YUXfxamnw7@Sm!e--(&-AF%~i4Z8u2>}pZ0Avd5>iP<89kW4cgyJ7K2vvq-d&HJNC$BhBx`x8Y02XT1Nf|bWeSe>KP7FD$_AO%PQkjb6Q<o*;dR1uaw4RuK$H5*jp*8uvBV{{@QPKjzFPC0vYV(#6f)ky*O&ln{7a^MpKuat&D=n_Tu_qstMqjr=F5&B+^OeeRh=lhXUs;Ps@#Ml%WU(^FFVI9QdywZ@>bh5jRsU$lSw=*#$~{CFe2lE(a~L$G5HApVnn+9;(AU!+NbLs(v(jP}@uoJ~RG5^TQ?`5}A@=F%-R#P<FS>lo$hS7^k@+2hPA@wNN!%2IV^cjwAWTAnjs%mYb%1sDq`P`Enrbjj2(H>%A<e7k(q@*a+v?K{_-iB}x37qektDq3G2FcR+Ri<bkxSWO$RJ^14TJfXf?Du;PHUc?kyG6mt6}9Q-EAB5M96@^4>9@4R?9n#?(NfY&^ChOC*xcBN#g~_KO(=KwM0hX@Rof$<sNh$mE+&%S*kVSLo`XaQaM!=sSFVmZ6=N$5YvM6#iU05e?pK1M}lGz&j@$grFM1OB1K7MQWhFd(-FOI87%Ikd+*h2h4kD;>dr^Xo&w1%TxP-G!+Eq_D}Xi?+G5PE#uqwAqg8f3AN&lRv~B1dAn&xshltcXz)wb_B@5p_OlPmb$+9vwfw+QR9Z3Sh_wi$6C(&1&3?QwP>h!igcR1DBZLJ#c*Ow-QDRekZJ^d8}<Gh(+H?cCK0raasFro?CdS|Qf0_>GO=eL4X)7sdy{BNNNbf_m^48-V32MN;%_&C$*;>`79E4@WEcRTM5u`)H3ry|obfA3k;gL!0RL3xL{f}#`=6r*o(s@Rv<{rM5DI+6G3hJcsH(0N;~M)$txmdbqTkmk(S-fo~E5<(1E`^Sb;mMuBI2Q_2rIP^mvNJmZM9M?OHs`f3DnogaP23I1T=NIUo9?0>vf=c=7PWd`I@A@0o{!Gff-L`6b1IU8}+Ns^OBHP2(*0V3C-Ykwj!NI^gj6UR$)`PHt2yRe~G29Oj0fPTvVMISOqO6e1K=sX~77CQ`#P<iBO9XU^n&cK$R;P%Fc+2>=g0IHEA+vgsl13WlSha~Fn{uY}a8IjtHQ_VNDi?p#PcV`IR4=KIcVp_2`|98goeoOCv*0J9DGmWp-hDMjaj#cEJkVN>SxDVWTDaOVQHYkz&Sl?8B-+`+JIuvpX(JVCN9HNEkDYjUjEWj?+z27{#U)Kb$S-w`02%dYQ?Z6h45@GHJ85d^L_A%d29GXEipHZ5Nb;^pIl8|TCf{F7cB!9cT4ALxNYC|X1D<6oGl}yE*mkXWTV;kIRMUb_HQe44G5IGM5U{t*)a@+-otCXKWSn_x`2_U%rEcb}YAQ6|IKx;^iEIJhOr3TPdkc}Ynp>fb{#54iXA~K>pblmfF0#U-Lny`i#-Gq?gsFk|_ByRxZL)O!T+l(Voo;Y|Oja_L9aU(jTcIFA4}LU_>CZcTIo=Qsm*|?{yggMgG71zJsiHzSR0fIu1oG+TgGwvRamsX|@xzGdLn)o+^+P*luU}fZni=U-I3p21+Y{_8y-n0tFxH|xlUxram%!!DJ@ipA5NAHh4+7)UZ7LmZa+-(Q&+<T_+*3G~;%O0pRXPa%JaV$VFRSEXVYO2`F$F0dMn16}DIC~6%+DM}XGJ7vhEFQ|Ej=RG4(a1JBwJITTG1Z^SOi^&KYCzfJ0hu6@gB-=s%I<alFoGM&tA%8$%1j3auAS2>-(XEOY1Emen}`|rT@3f@xw4O_!+U&I^QJK6CYxQcby)^>eCgD)vp}?PRuuC?5oNL`~}OvufuOL|BnWg>A_17sXN7u&EWEx!xIxp!G|d~j?S4$(Zk>GG(C2DFau}bIvh9cHbNk3jL_)WExf?^G=kuL=LKXe`Kr8N*qbG}@dGkMH22;UkAJm%1Bf@705SnyEaH2^50H}Oz(TS1jMaZi^mva&6f-a*yl+rww0`b%U?j|hJxRDa0iFbDc5QgER-$k9RlX<s9^}sSu%oZ-iHqC5ieT=GtbOq#EA?7SDyub7{>?HO0^!S(YJmnTo}VOYm!AHd8~Kti1%FBg$(d+Spt9&e@KmF)UDW7{DJigm(rp_Rl&_f~J3+}e@dQWo_qR%k^%2ZE>KWaP=huV?z_Y=G$YLr|`WR=RMBjypyENBx2SX@#yaD%eUH5WN6sIY>p;6fH<y$T}^A;tc8C0beS^7f|6rl@o5cu1(5^mz{(q?0`^hg*Bn8vksV(M8NX~tXrkEyRSW7X&XX=az<@k3TZ=3o0+rtYdiQ7f#0FdKU8PQ&y{W;RrGmZA!%GxNRMd?TMm6d19ajYDuBwbAhD0lTx2JG^W$yI=bOXDH9CL}zPukU$5W9cn-tuUnBKRz!F6rz(5|(*w;&-YjJhJyV6IKIQE@#sd8$ebYoDrSnXzQi)4kTkhi=l^ha~rx@O5pL@4q?CPB)ZlK46DQ$eek0IGrXOaX1UTdd3OLqjiW#5^YlBNcDo$oFqtOtxPu4tHP13s}hjR;c=jusjM$(4Qfd!|p5<~QF;T=4;?YQNVgUtx1D{D}73u>B_rz0Kg)2=`;q;5FzC<QM3$Z_19FM!Wo2t0c8NpEmr=ctEVNQHY*G&ZrK{x=2k@aGlFi@r&x2(W^D_^Ovj>EOj6tbJls9LDgalxOJ1k1>A8JjRhZ2+q&K%5P8uDp1!MXY%DRs|C0ozEyz=F2UklQV>%xQ^q+M{>Ytv+Scl}Bj)cbzZ@qE09!kBW+SJtbCK%VeSt4@H+Qe1X2G62L{%8eTLzb1cB(h7hgSkm)^Guhaf29^a%*Vf9?|tOsg*(s(nW&!qMn|y=k5O>FG%1JJfbAihSaFCiL;`V2KkV0HeGmJ&RRm*A+bjS2)*p)Y<3i`)?ukWy-TE3<HxT->&jMiI{}%j9^n_*Jn619xIli=EolA-t0@g7N!PUdy&tg<n*lB4oV%8Hb3Aitr0PT?>vb+EN9)Wgrij%}Rmg1h4!c)xlg`8Tg@G_m)LdauX#&()^zphiny1A5^KpAo++jH?Q+)bv1MVWIMQGzC*5obyoKX?~T1pv8oSo2TQ_lnlq+}EuLy5V)*HLaeo4ZRX#&{&aY3$?2hNs&!tp#~q%`wuPt6WRkI=~MG&Wg1k?n`ke02{#zxq^nVL1ruOAsHmRgxYZj*b+2$7SOR^z7@dSjXp5*oNzNnE6KzTzC5@mskgll(j>ZpZzy~L)uMd)#7iI)0phQzj2ihT=RHZ4W1}7A5-Krq|X|3@n(IjN7%`sF13c2Y`hySt^KEaf7CBrpAM7@KT*=A4Ta!@l|wh<BdZ(PPNNi30;5fMIupmuBI%JrqxBqShXH=45cnrdiFMVHfwG>?w#M3@ZLPFHgBQ4)&vd)3QbMTm+QbFxPX6QUFCW%~PT;`Mqbt3H5OrOu<BC3U-@NZBH1X+Tns_9fLxPfkFxPCAZ2EmQY!2+`kT8;D8d3UyonMrUk_e_Bdh(>^ni`)f*+^PInQ$OLmdRW`*5v@~zHFQ94yzkohJg+Zw;4V2rc-^k8og}858%|+-M*1|J&I2^$^F2nYWPNEKeu$QJ$F0gq77RV(TOag|N6{~3w?EcJrbWHU_T@kXqW{7Kahnv789LjI;1)y0>xCmH3n6yS@WIXC>1D%VY0hXW?Ms}E!-uU&NqvG;{E?$soHAn2?j71ziE{8G42a|W9ozrBjrjWcO#42!I;-_c*6hc|;XIg*`D3s>W8<Iw{<<d`9+uZ+*>7fX7g|$TqGD4?Bi3ENDw{CJ+l*}Z1vePO~NdlbIeA5sbvWy)$4*3iLl5F?bwb!AHvT?z4yamGMo37zkOu}gxfB;DgSaJzLIHfuPcXu)U=bn&2#A#1&c*U;=13oc%Zg1FYAq9r<U_cQF-XTOF$6>`^E^wD#&cn&tf!K~yU`adq<3Yh8&2s2<FrI;Ewxf4Rz+#MQkp;E!ETi4u$#Q#P{X<@bLf#VqmPj`ALS{doB!;CvD<xmP@Cl5_V4AW8v9M|B#Rtm6e->N0Vb$}Hof&o~qh~`fX)zGv5nK#hm_-B@kXj5>Zq`Z`xqsMvuRWHznR^CK0t^ClElI-&-?=-dC15-M0T}eR1SQ{1OfjF$%wB9Pb*`XOcccO7)A8kO&{3g?3a@51?jmRUUEq}-AlIw}t)Ye-h#NWlT3LhEPrns#Zw)6N1lxzCfr6j;=7@nksljlG7s!C$pfnw$%~5h2`z>&>(JUh#W10oAbJmOZfswvkj^jfDEkwRRL;*fo$ATtIZc-s2$M{-eQ1W=bNAj={-d_P9Esh0^>5xd<pZ?nZ4bq}(ltr79AHIQ*t)0q|+V-P-!H>S}I@SG)Wy5GkUEKhxR<7O1g0;+BJk?Epl<)vnB&RQkc-kezBaw=EZVymJz5_vs?l?`?;c)Wq!RYqIfr+@Q6nliSnm0AX3E4)WeRzg#X}HyA+GOAJOomaCUqF`cbUjx<c;KxTc$84r2=&&&;i0;&aIDif%97+7cZwpXbz-fJh={%U;MzwGbh$lyWXF_4+JbExA}kj>`@6X{uD$82J|FN;48rIa*G88rWE})NCHpW^jR95YHIa?dtfzQFw2HnH6{}&Nm1z{S=8(PO4JIp<CE`mo)B-oC{H2ov9C!_NchPC}3pS`-Pd@jmXZuwvA)UzGuBH87k-FssTq|3M-Da}D_1E5N(lwmZA!zrI&{|<qwTgz{H0PbjQaR3_P?D#x-*7cpz2PdpqH#9ur^QwgS?>7q2J6>+7m5U6u*-@10EnEO_J~rGHODr(ZVAALjnm+y=QH6S6f`T!4s4GH8!{wZ3fXI88Uw>|BKx_KN-XmrX?1apf`X!-s$rh`L#E!f839xSPmtl15j^JdVof7^dfX$9v^UvP+7HyAcRMM4d}m;0GlOv9GWYe<><}n`U>;Na)CLO8;rQn?dT2$&QBZd&knvM~y4~jX8p1#R2)Y4)NFB$Q9w(R+Nv=k-XIOcDMgc3_Q>hlB2<~|buVOJa5V$9k^p!a?$zTFmIe{r{^?#JK@uaj(jtU1rRxE6_5R0Z3n`5fuB(n6VJxw}VUg;c4&L#LqH#T4Lb`9XzNLm>@MH_|XZh&lrz!opW;?bwEOo)ix0dU!_p_UT2j(vZ<UFOGfL;T6V5<8o3UOJ5AkmN9A>FU6K>d{LOj~@&{oPWTj!F@9#ouS6Ihv8)bi7C^|?(jznqdwXge{~A^7z$oJd<nmxk(*WMpu&}Mq-_r|NuRPFN`EOu?--#ncfov?b+wFzIZfzmGSY3Z_olG{Q?qniW`~4~TpM0!F1SKbf~6#AbffS9gTF*oE_Hbho|(7Or(YqgX25E+oll`7ztWZPSD<5BwZ6pgfo-+E47fR846~HTJPe=~_IT<;z$<@Mni<Jv^wkAyU<`imrH++{k<raKc!h*_@_XEUW}3McmxStHnV={MvaUY=!mHtl%}Oy@Dq?l(Tc(VP(?td#ezbHVN;=y0w1Tk)fMi+t=8;X^!L&YNaXy)stMxH%?e~;Orbo81VLD4gEf(;XR-k%h(nFLCpu09A((*V+$NJ5-2XtN@v}FAdA+ldBVqw=W^+>R&<Hq%4z?r|0{*4H-LBkh=Juo&Tfbl2d`XkhCj(!ZWf`-&8Lx{Xck??`!qenhJPZ&vNw0{yjdMG6p!%Sr*rV`ohgXYD5KKgk4Z6H0jmW~LzVKSHHAq^Ox$*#?sl}FE6`)i;#B^^EI!P(J^l>e}EAY=kHH-TZ#3L?lC_CkxG_*kOA3z4;0M6b**6rG4x2VPWUV{w^(GfPaV%Y@b7;u|#N)3YiZ*=K-+5`S3O1wVj;FZ~}u2SFMlzu}(12)i9TX%Y!XaDcsFCOGU`fy7KGp-ZHUuK9@V6+<EG*9=nycb_z$(Lp{&X&;$=lHg;jUL|=v-2Bp-yYu#Aq?n37UY~_>rqUwJ1=6&>ZFE{LXr||7&xOFLg_<Ks7q8r8ttgT05o4`{Y3`MikGqfhIuK!I)VS;~%o9gk`JaESR$Tr?zvsTVg*A**ch^CtxeQH>e`tBcVi;DYt6~k3Zrn5-O!^)4MU@LnI{iPx4jb9pVVwb6QY)AV0E-Q83F3Yad}ok_Dg915!*jA*Is4UdzriK<92D2m6JsYx57zvz?ouaP_c&;}HKUU~<qmtBhTNz}(EBu6#uzt1Vsz7_4PbysLCOw5z_r~5i`qA|Uib%J`QsEXyQmCnX8hLXbfGoDK&eSA;T8;3Nk>nlzBVV818^0tirDQVFIgCzFf%tNBK0o=Hw?YVJCJ<u`xU$evC1I^F_TXtrkUqjy3!_Nb3F)JaKKdlv$0RKC;=p7_@pr>W3fCIA%2KRkSi3eb*E>~HDPZIE6y={Doo<@bD;M8S<-KIs8L@ZF5Qh+A><f$F17aNaV|IdUAv3!3(f%#i%zQGO^uA>2OctQs|Je3mB3bl1wi#5d??B6DR!roQWz{S1v;fbnSBwv52>uWjM9S1@9VjD)uRTLe^|pd=k^#ouV3!rk=E_8!~&lD#YPLu!k^dPfQu0Xh|H6wI3wW%ddl&jPMOnd`-U_rWraeeB^LK-AS6Q+46Fy?I!(Pa??|?gBy~6yEHefsXic%sf5pnWA-`VI^pe#}cEw3m4TGRvqti>EjXp6?*dtlQkcH4g6&Jv${2m)+Y=kp8S7M)AT*%Z2Bq^e?82tp%97TJq9$MlD*{p2}W>nv}ZanaSc9|_?Vq8%YWyKd%SyOMxprteL{vVXmy?PCXJ*#zKUh|<rWR>@nHzHnL8_2D@LFuz-7GAh$goTOxXsPauWl6b8T_G)PK+p}%Y3*GVCiF0^5}RAQ<$~s5IYV7zhdi^RF{r(iLLbxUg$t;b`~r&$*@+YLX`0U#o(w@w>^P(V)dC$Nt}@6Kd|ZfhXikS)?ujSLx8~JY>Mod}mTXvTM^LyZW`NibsCa%}*<3Oo;cK3dGe1~}1LBeY=JM#guWto3Gck1tus7Ux0})JAXwvudpBO<#3@svNsjdeNr6uzQ8b@&d5GzMlP(u(uU#F*s$$1@sQMiAwU0tD=E7Ro|$Gi{DvTsdHVnsy`PR0)icCaH|1k1}jB&4Kqr}c6$%*c-;71#CkTE8di1|!`ipI&QCow@2!VTth)uX_O8^&5NJ*4rbJ^mi$8x5rJgQ4F95|H_wd=_}4i@I6Z#4L2ZnW6^KMu=I_#vd5N17K^?b!iOmnzJTa`7gb##J3Ku=83U240j`6PAmVY;Rql@%@CJn$HZlWX@q|MiP^GI~RjWlIt3&Hr;$@m8>8_a2JC{{|z#=gvTj`OriV#FxEbf%=y;J`zNJIpDGz?-8p*J6SLySUILd?G^R%g<%)T;IL(#IePlaDBP?HRqtJSS8Vr$@!%pb0o;mNW(j0?Ejv3J!V7C;g#9Pl1c#S0mv8668NeH^uu7Vq?JY0X8|<k&kXMzJN{RiDu1NwP6$Rj-{#de<t4ePYUAO3^UFI=tA3Ii>GbgTOgWiovbQ%0P@D&qsg-Keoyysu*{pN){Mszz{3?}n+fzmlMiV9*qH%-0OaY0AReKaB`MBYn7Ht_CiyJQpF?SVL8d$xRA_Ew@+jIK(e<ABi0Fv7&38O?y_fG}^AKD*QQ{_3f2(T*pjlN_D@pk6oZ7P~2>!}zIJb^MqPOp#!MBQw1NLGe6CfC3HKm}I)gk}ojHxgMfrYZn>etSE{&83LB_&t!3J+h|RIxd$7a}Sb3Z*QJFgbueLM7%8%hrL`M~;7&H4f7Sn<$zC+0^Nc@_+0syA~Ur+=#20u??AdD!JXOC}_7a<AA5^cLe$mp?;}aR6T@<xQhT`geg)V77BO`8y|RZ2w^)NR((;Vl0>jyQ|H-iJV*Wrc^cC68n-7&<jPEiu5KmyF(W1gLFAhuwQbQ?;Px7`bZevrxI2(E2=JZJDh-wxqAIo_*9=X^Lk)Z%z8+sdnU0pnS1M69^e*v^NG(x1W$<&D<V+?)#33e0ewqmAv&p1q55*3rZx^oSD~UeLzf{Kg<Zv*M)7#)`HYEJ^UW%vxrJA4?%MZ%Bj&48>$y5tfkP)o0dki4)I-VRLSwZzlOZboHseVG7$R*?FU$0`bMhkQ)H9G0--qKBM|Ga{xZ9%E#x`z$Q@hjwt=t!SF1#H<dcLw&n*6hrcN!?>!H514}O`r*I0He6jA424d>QgIF;wPkjY*1yd8xAci_uyU6iA>`&Y-$NF)nlT|`Ofosd7$<*tf9W}?PQmU5C>$EnC!_>IftP$MX*l^V}I{vA78^&Aax$&0W-YaGB~g;0AJW?nHtQAKA<l2zG7nQ%z5Y-1gbVYqgCnlZ4+QawAnm3u6u{jhcIpM5xYcf3QHgh=yIAA=N!;q#y9;<=JmJICJ?(U@`oIK8^L*0--%84qK#4poO?vWabu>QNbQkhEh1y(ve!)#N??vXc4Ln0Q9VndM+#(3e+rT^r~O?h(|77(>Ze84#C|dspL@Ua`Lxu*E>JeS+-3-lnUvqo;cESxL-qaM)K@-o<E%b$=Wq9b<w<9FrHMzw*}{_g7K!!A(Iuhl7cwrFI#zm)PJ)F{j8daC)Sr1dwSFP@m;n;18S$M`YWn?uAxX$O09rkHN+jHd>wcrW;8L3%Yz>k(aNPelG-dKOYb^x6;hGI@0eo-#&_a_>U!%L@kdbz4t~ysW`sb*WH|l;TSX3(P?N?N#c|-$gaxGk~?TqT|1xF>C&)UZy^cTPZk=o~~Zn-Q+4&Z)Bc#>_#aS&RWp0OsdnX?Y{&I@GS=DY2ISV?8l!cj&x8~JthM~)9)$nB`m5mnU`^7?bWAE;G1r_(#4?gPN^q*joEfmi@-p#?!Gd9Rqktr%xvU4c!S7tPhzL~=Q-C2|oZAjPXw|Arrq_1^p7nZIei`E7W5Y>m>Fw}8zsP1KaRP0CR8nw?NxSj~tJM~*4KSYinCJxsb0*nk5{_>Dff=LXcwLwg}8PX|hCcX=d5Ux>Ak90Fi!aeL1bhcnDqu8#yB;_WZ8?QHlqN?>0T$sXgxMOH+J$n~fbndBrHm`IAMt1E+yzwASs(wV~Z)_VKPaljovFwLDi$}%(K-so5qrFh60;#XMI!ngK_%k{~ykPbY%C%0hB&v7o^tXWD746fR$4q*qW4*XY%0SSL?1qFXKFcb^ph62hYZ<hVCPnO9&x6FW9zSy9>gEq5nC|8qKE0QrTr!wEL|7Ask3BqN<xwgsi;(&@32q}MUM~nZuY`kN2)yW60pol{-u0`p}X**}x;v%&>kY+EH1QcV~B#VZ@p4OA=<u4u~a$00sSfbo&C8I;|uasAUp^L#ROcEr6@zTY^F%(uIm10%dTf6bds8}<7tmH}Km5}0;r7M-!MJNoTz)ZNif5#jNWG^w4$%}!BT6b$DE*97_I{zHbRU9rUgFqlQ&EIL@dL3yBgp@_al6)QzFwry1_UC}#>e2L!z$i4sx`SClP-cum^O*=k)c?Zj0PCa`$tRdtQ9}})Uwo9Kq2TO$gMqthHVnSI+kB387whaIAs~^S{S&G1EwFyI+Wcv>)uRr~LfHSej%^$3RZq5Pk|=Zgi#!HAD9>rY0<J)K$;XD?V2(?|arkMyj%^=l#W<g(a<9zc6_u`C0C2U#^$w#y9i5I`!dR{QmMaZGXFW9n=qRew4FFJ!d$v#B;2zQeA(NkSyu!cQzfO^rC-mLFyE2RbhLYHWYnh^SpIPMjeBYwT$32hBNtGyL3h^4&U}yYuC30ZS9-^#cPhQcw2+Ef;hCd|OI!gcpH=hE${`54=g*qyHeziQ10c$ZYY7^sx{66SWj2pjcIXX|TVdtTzKAT%zMhG(Q_7Q#@zG9L(I^F`IUsGU`FyNe?*Co?>vVe9;Aaw`szH8zSP(Qj?{tX_?NAapbW5*z$HmY;cyiN*&z9pBDM1b$otORQgLZIH^Hi(?^2^91~`hLTr*z8R~yvi?3+L8hMg+e*tG5?N=0=<A?P^|&>tJjW#{hv3*Zc1T1C=$BNdgx%HORR~NpkrHc#&SD6N&tbj!W^V0J8l7a<IdE>f1_AoEQO-gf*aI|5_odjX@XcWoqoC`hX%V`h#4s0K(O!EsO>i+1T6|1%+S#=h&q};hRf!G^>i^goS)R)2PFj7u|K>tgqJv9gcZc$TF!egD^~|2ETR+%4Kjg&yP|eWNbQc=$L6*|Tq<mY#}SGvvMtQ$o$e4=e&%<%$FLfXH8ycK6hED3cLIUHY3`c>8bu`@rj_G2{?MceDz&jq36%x2(g-65oYWP6Q)7bPv43DGA)WDP5?v+1W)O-ostX@OO;Jyge!Uofkl27#=xScpy|iW0TNm<vzm#LStzv=l&Y(9WZX9qfaut(_@V*}CAQvwJXNwB*Q%XGb7NN2&W-^g@rtH;l4skCL)ooby^cj`$2r@d4CnZg#0?!&Rc>`cJ&4@mO&@!WZk`oH}4Da;#NZwQt2^0!FO9UjOFn|Qm2$9;1&5%&V<-!}@+f8<7t;gcb%jZke@lTTWX<s2M^w_ruQtaO$FxuomDiJb~MCoRacBKm=cZE^XfsBHG$>Ho~4`nuN#M|WMI-``y+m+u<e$S~g^YRw9RLH$B(v+jV=gR&&w)atX3|s;{wu;5Sk3~bED3+2!UtmuWeVKvG+j|x5HCdeLkMr#ttp-WrH-orh_vnLVdO0ltqlppfL}^;=h%`TRy&luHyODpCHe4}Kt}o)$APjnp?NrB496FZKX`NxgBgHSdWxvb6Yr{ef5jsWnnZ{NISWxag*aBQ!H0mI*;hbNYNi`#GIbR#tJiaU@G#X#r3ts>uL$PEU+w|UfZ%=d?7cWa78)rJ^Fg*R9qYxGI6zDV)jt(C6kN(1x10v%G%W#T<?Gz8IzQ8eYO9ZTi_NWPR-l|=7u<6-%$GmTfvbHZ5GdCbkWrRBB`dYeFLk?N4B;xLQ3`)ObO+2r(E}?H=pef-nt)Ljc!X_J)g~{Qui?L0OPJyI7-}kovM7JgOHveiQGm(XYEQX_i82LqNOoBy{aI@UYxD~W-*CGUffx`r;PniWXhGIF@V&^;H_GUEtxh`2;{FM`4x~RCbtbl?s9gE8dwTIDf$}h<bFk~ma1;;f$(53Us-tA6(FUG7}qN=Hc*;vy<NXzE==n-Rr+X1v7@3ZbCJl~GTxSc>td-WU3d^+`m_vjtOXfDl63rNt438#(!fQhQZkImoTGj>l@hM*FUug3u<qt!#tx(5QWCxSvK>Ho2^NMT@wE)gsd-xp*(!4`hahxTS3l|UzT*H_(t7BptJSUVt2T3(FFMWKC-YSCA9D@F!H=CSjoZT3z-spfOzI0r=$oIT=)0FAWjQX7L4bHbI1e3x^~jVrq5lp*Xj@(Hn~U!?h+)HYi-bW(-WQd`UOzKAS*#e8@vb_k29-$4=rY(|Cgb{RSvW}+3DN9zm#Fr=t(?KG;ovFt*!kM+H4+vdXH29wR?q_8|Gg|hWHcn>cYb5mcY8Wa_z`Un?bLaY!>0U|)Vfp|HybI{-;;q7Jl%)$UFI_*H-Y3ChmF~Uff)!%x|?YK`ndbK|b>kr5+{u>uZ(`7P4;D`ajM4hjAO?k&q+P_7EA~oy+r1`fFs7Ry&<?U6AHl5G&>7_a709OQHYa~F&yFg=V4ucw1oj5h$crz?I1n6h^$sHe$_*S2tVpVTwYky3ld{$wpj1V--P;+*N6v!zgfgE&W-U`Ixutd!eG-<En{&7VFA#znE(;<@#7Gc6!qS$P<JwcAf8{FJ6VqoZG6Jq<CcqE?y@^#tD#VCVLHlfg{DV0s==-klA{K6^hX3&ziFi%GY{kjJw%|NJ&v$P)9VE9h!R3(|juyW#Lwn_Wj`lVB$Soh1$-0}^@yjV+;Z?AZhXwyrc{WLctaBc5FEiaB!@$itl#nI~~!H>boj(y~fm^Bx|xgB5FDCSxOUXZabpD{w<1wTJy$tHHrP~|y8_c<O=i(5e36jDp2HVqjrOTiGs%w80aclh~8{ws!7EeEv(kL}IHn}vwZvaE=iq!U*&TJaZeg_+H6akY{?V^<aNONtaR3sq{mKPY=JqN6Em%=py4IcJy9X;UyBVkhMLCNhll7VelMXbbzW8#1e?g6-jE%wOhTQ>qRF(59UwV?2yPVNW$&#eF@bvEcI+3&POnj<K@T)t+-!$PP?Wnn#I?=X7Oe5M%-H%53*j>GDP-(DONwv#=HQIV1TEGLsD8#8JRdn|5N*q^%rwl1Iv3nJQY`^pz2JV^@~!h7cJqdniAAw}i4YV@zYKc~nLOy|WD-LyDC56H8b${U!XyDH~?NZ|TT9Q+FSlAx=g#NGeB=ymTO8C1EKmzYm9i$y8j!5abn)H&HI6Ig>v*Zw@pBQQ8wxKn|roiPSD&HF_Q+eJS(`ocSW}U&RPP7DdHa?z01<+61t;d(j%3VTWwM2);}X5HHlO70-b^@Mdpqn$#hAvitYaTS2oXCxYNJ)v*gg6*zxvmay1#eoqND6=Fc~fnwcEkw(vyYV+^6whv`4i-l^p!09zvwoon2j6o+wb@9_ODm0qpkwGamKYd(2iy~E3C@kA`#)k7T^zUiMC!aa?$;vET{_^e>=)bM&&w6L!@;Bh>IBr4uTc>KCpuI+JC_?~D`xz=QutD_3g4J#l-w2-_cs>l;UdIFmvA_jLSV`{(N=!zP<o5uPxRVZOuV6178mR(KmP7BJSR%OLrWY!Zfx-`pZTJJ%AB%=K0a;-)3BifT=3k^LMkO2=P-uZK`GCBifDoSj_6P70*0cEBkC1B=UwZxJ4e0)dwj{*D&^31Xc=7nS%Eo&6liJATfE<B`D<vo;B*Brd$K}mCCy&TSAMls(9R||dBCmdrBCohIb0t~N5<F@qzuoy<&UXz~@v=7_c|Y5el5LR#Q-1Xf^<}*<!4N55>~`_Q5U&<SPEpUFNmrtiGw5$F{7|}`G$o8dMHu1K%_LrKd)YIQ_HHc)y^seH#(;|O)#%3>g>t?!H>@TX(+5sKf>fD+6jDd*d~H1n5q`X}%J~evShhY<7d=&BPMiHjC!kQVbv?>+8xBo^Nh5s&iWRMIWDiy3&75M;X8V9E7e5107mcFRXyPn%2Q52dOUYcKkK#((-PZqRup}*McTc^ceMb(Rq1}%%c}scuMZn-OV<N@1Xysy{BfTFPdb>q?>}^R{<t<W5LBM_>U|@rdDqoUyu3&1iO9Js>m*#kx747~gQ7N&u>V6qf7obp|CQvTxvcr`nW>ra%FH8fwa;yD;kkNaY#o0GRh{AVD3jH#t9NCk8u4I|gu*iXc#sLkI9HKR)p;Y-hn%xcp3q51)+$nzpRgN4R(7Kp{j*$L3<<H)-LE7Ohcjpp-L~gUUX&EQ;4r5`|{~S^&q2vvy=Y!#qGU!GCq|^c}0M*`WP7dFH*#1|s{lBo+pts`Y6>!EI*t|2`z$*TGmnM)K)Vk;JBEE%@x&awp>%-E>BQS9><eAF@#jM|n2-RO^^o^Z|uw?(i;g(|wWN8$@Syl6|3Cb>51FJy;Q?VTU`+bNKdh0ZKiOX_B)uvSFw`2z(^CiJnEUHHN(195<4xMwO;JMj+FrjD-J`%q}D4xQH1Ly)~eg+Vu3%&PMKqM8`u)%fC@a-(I&;A#2JH;Is&uCMim_mn)SdQnL-itub>thUnv6vFUh~<*<gd|Cz3~VtzAa@q%q;nKGYMhV-)X&;qL^c3=V)D(-OX{k`G-x=zXV)te6Z5c<6hrisLQZs21tD^Z(SJv8e(5>6WT;1iJ>&xp8=@afWW3JdB6d`sUD{y2Gg&|W;P~_S<$J72ZQi8i2+>8f`mJ;i7=R#U5eE4bP2%=2tR6;MdClRTJi4bShFnmkdn!Vc2ABinEDWHfc-AC$opuQ?QFSGIsL^x0bJdjEaxbJ^q<1_*X3QmU<p{}9fj*B@5*I}%B9<fZ+y0Z9f~Sct5YJtMSY(<814^3$hF*1~=c{YZv4tEZ*TC=#;_b2k0GwMbJT<uE%OiK1W3y`odd9P=r+lff!*(VXOul-bD^EvA+*zl#?vD(g;GCY^hBv2Ik8IQ>3{z_^u;B&Dc|;G4pX~$ErFQHUhbvYisP~f}(jwxLh%kj^wB&<h+r@8#KhxabWR2jINm}g3fn<((PRCs^t2Cx<zm2&sx!;F_<8u(Wad@v{J5Qv{)>V}a+vq~6S8c{50U#i(;~zp<I0p$zN4$m=i(`;<rY#$ll!HP&rD!R-n7>~N%uOckX_5>l!Rks{mK4LaR3Ea}w5>_NZ!Pd31k}X%O}uMm7vD_ZAMPF%j-v}H6`O+;CU^Upxp%u^t5AoeGBvw){j!$OrMA^}3Jx9ojJBFonT`jyXjgh9u>EjQC-^ANwSUYIk*1RUI%;}`A&`8i$29;#hM#a0=j(Q#nFDai_V3??lkt)<0|u^UaM{C8lr?>wIJm#08So9;*!-Ou_>)$WtmIZt>ed>btY8|Q?%47?5ku{E1Mg<_5?&n+BU(!f(;sr~iDs(5Fq*;t$m)PaFRJaKT!)4$ibb*0QSk5kSIz|)&YETvob-ahMR&#DOHDl^3x#s~p}vVTk+5oiq^a_JlP_`?3WW%Qh>u+Cn=vwmQ$F7x#H{hk)c*{gv5QbGwbx%!CcHx@2-W0Ry{7Y6EBl>y8IG3bc`Yz<JuOTEUfdl+FHF*1nX1lfq5r{7Hr1U65fSESz=6y-X1U*u19=D28$QO=T{QGaV}%@(;m>cFz6NoVw!B$ZDBzPCJ5_1J;RNATr$ig%z<cDB4x|fiJMj#SGfT_dJ`z`LYa(qs(BWv*?r{B3on$*71uA_BR8Z9&Tfw;m0RrM_*MN5}{C+4AG!61bt=f?Y{qpH}j)UT{b*nnbW8RvsID#4Cj*xrf13OW$Pq@rwzjBADk<<Vs)${LHrn;$#1*@PbTMjb;$2oI+!M~+&1?L<{XX6SWphKV|lzGu-WgK?q&y}*Dg!jUlLeCWVm}1R~iIvnXTpJvUk?J#gUdvp!Fn0yrPmJ=N&vgyE1=y1(oRmy}Z`KAKEk{mg5)(e57xv#q3OTk1;7xRS>4P4U>eEL7zP~OGC=PELO@MtCV5fQrQH;#-d`FVwMeCNLrAQ7mHVhCs(iY_b#&br!_H8$;RZT~nTZ1AIU2Qv8XbfwoT-TEV71=j%B_=N?wIFP9)eCmwC28t6F#r-p+gM27J8CpH#;4PG)dCobr{yU><MSeknQ+^mwa|AH;2XxShnX6++LTR%el?TO$4G-=h!e3rt(fiASO=`~tok~WiqtnE32r7&8j(DGLuaDm-$6l&B^vJ%C>`b+)=FT^)<@OXr`=PbpF6_j+8w7bt}4z-jUY4_+{KbTf)cs(%dceQo~XlPir(ueJk4QPF1S#5tc_wSN?juBo?xI*922K5e{3M(qUNM!U!$Fx7uxJJ9y>EEgMYcY_!_%dZ8a}ve%u&!Q(6=K*+bH=r-M8q(0=)pvs||8LffA1{@D;@N#xPQB(HcCqpb0&0;*@WcC<?AJpr)fvMV}RSQ30H2TRFbSl|m9Hv8t=j!Rbo96^(w8yeNlPbJ1fiZosv_!nwFe84I5d&8Wjmj$y?uPj;$?|X$R$#a#RX$PlC=HRU$pcarTO8_CnYRq+6VDnQ^D8oDEHqKCXRvtdwkx>eChf9RVEQI%03<k466ozDjz5#NTH&0E1^-k;w+TLmXo;{q+e8u;0!*wBd1}PCk)OEPIC#ql?rdy>3#j*Y7Bp{-3jAS>^v{gSd7loR=brlXVu*EuZs+Ala>f(<#ZId7{0gacJfEQx|CAKE4mFi$K@cIUB9<7oI@%70i0q<~+o^QSFOn;HarCbixRp==57vT*QK?I=}W}l||CE0zeq_!dsLr6_FI{#^+r3YN!x_zpb)L^>@>Q8kjk#Rm>Wk8%?dVE|{e-cSf6|hB<^4J)tr;4I_a02RLu1`t8SH6)hUfF}vIbzX=>lVV8JHFE_-Vt^&lv{X!N)tOzb#x>-v%3Opo#>TUQB@jM($x!AaJqqM_Eov^uOgY!c0sn?yc5+{ivkVsJI2^xo=1pD_}YXieu$PUK<NB3Nf8^gMY9ph)O$y*bA0<QWcn6UpK!QrqG~TpST+^nUJEYjONq_R)2w2W(|Vvnp(3Z*uM71Rfs!XZ;2mu=G+`v)*Ml5g-QmamZVNO&@8!xb5%i_C%h9Skv3TsxFoH1!heCGk4Rde{CCLyW7vIFzX|J?a_{A>bJ!bMb#Bj-bz^!C8srJP(j*I3xC1&RvCZD6ShUIH6<u^Kq9Gogb+K?I$!9h}el!UC=eF()8sm4k3H$)KWLubHIW?eDESZQp~YHp7E&XF^%qb+9?Gj*b6UpG{PnFr`c4r3hWscD-o<k}IQ&O{eZ37xiqAO;#erAP*=fGx^dOI}A^T^%xD{rDaQ7GeUIdoE9AU-6PoP>VGZ?2!9*(weyxgD0E)0hx>xq`K@_*tuJ+e8n9acL1~BWP%KxzPX0m;u)A~b65vnAEdfQ{(V%7b^#1|V_0r;lGbIvEf&yW2;S4MXV<_k<dLeRg$BO|inbv*e9wrZC2Fs#{X&hhv-1~+<8d!lxK<ym`1eQV_HFQ|IerVT0SiAa7>z^SPOC&hPhVFq#vb&jelp*+aCpTs#)q>7tx$o}&*<mDQ*V75slV@wJhIa=uZ&>ic4C1Wl+MfRCNTpQxA&c5YCXViG8|%7+=#jGP)z1vgaN6gN1vtI=vo%uf^IcSWDHv4g%o}Z1|RTs)))5Jf_)xz2e>34=*wP_^S~keu;y$CmOLXmrUxpB>Z6{f%t7lyW=C1au#rhbBr1`+qs`~$NI#wW=;OsD2AKF?C0V8J6D8^+59KY?vSNbgz-`3sc=2Wa%}0zkd|_LX`ig8cK;M^la==Jmipxq+HBO97X2;$wOf9a_qX9CGY4a6G_REB)-Q33AzJb?DKhvn{NAZyLlbr_svqN>!u?hQDz_P-qq}N(Ec!@lW_KPF*i|SA}c}G~1K$+<hp$Q8fO@VB1wU|j_t;n~ZSI{um)eu$7$wE!=T6NT2i4v<$dFf|GVzUK+Bt4lBE8>50k~P?_!vB0BnMj-MA=st1BWChycahG{e`#@a>yg*mH#`}cH^fK(5z|`E%GI2A*8UJd6yVj7u8u_peTV6T51TSI=}p74hWmkUOy~4>FsFSsOn!sPDt(A&0vJWG%7@nZ4M+jB^!2|7b7$(ndMg%c10C|!ua6UJW~4uMmO%3Tx?PN4e-C>{y(igb)sy2%7{D@O!mowiC=n+z4-#gP1rMR#&!k#yb!L$CFRU=IlW=}FF6#&jVK{+SWZURqH5&^`M@YECs1YQeq>gbpxM~V$vzT5y{|bMbw@9JUVRg95z(K)mTrbHM!r6MxuhO#a2-HTW4fE(IqhWQ4s#x#y5gTHsw$*^Plo|%)u#cawG8&=n4FuI$XJG7|CxUd;Cl!49M_@K}^j027$6KX?fpmHVuJ#{FzXww3(z4vK&`Cr(Od9ULERle-ID{$Wa5{8o3P@5(fc-Xbsk6at^D5wNAX&TkpKG3IeNw65vD#r_nkN%wSMB%+1@nzk?bpBE(y#XZmCCeqTC8;%LKtp+9~Ncgxrv<HLfB{y&Hv>6I^lOn_ii83Tjh`jt{{&!e2(-2U9sOcOltbTLK9;I={Ga%N;e-3@7%V^AnpwL++@e;o=8cL4n2}y#}azFLw}Gx8*h{STjvJPI!=@>mYR#PY$a9=-I?dcj*lX&X+jF0C{hkPQESrtJce4IeQx!xOMs%^TCHB;b<CoG>Rs51g#`6}>$d3Yj+l6scRXPKE&l`)Db~*o8DfeHi^v;tJU^PUruR`Y>UoC6=@lp+8zdcp&4EWo&f}Q6(RKu=C?l@-7!Lr9ot)cUtN{ix$}6`bxc)PrtdEmTd8w*>!8uzQ<~f?K;4RNBU$#=_XwfYcX@0WF&3DSZ)<&g>IWaDfNIvDA{}{^3qL!AZv@V`u_^Wj|)8{qY`8J4(SxI}5AbxtZaZet2A5143-U?mFq;r-F?(1-o`9r(rLT8N1UWA^qM;b=+A~S(BD0s0u6Wf%A!vcd*YgM+M&2}U`Yr^vj?XU_xA&dc%JRG4&1`S3u&FnZuXT4P+g&N(i90FPtn}mpL<<pB_M?gcTCaUNPDULJ_J33i1cS+F){=FY*bg}BG%*BXd7%CLfj;NBC3!f0lAY3qq%;|p%BPWVuTV2RWKo_qbsH4~}lO{q6_A$L+BmnJkt^U(gUF>3whmGJ&fe9uu!dOlc%sx}Na{+CoZ`QOS)Oub*uZ}7~%Zw~stce({7LZ1PbrMyv#7?D@q$LPE{>gHXYXd-q=SZD)gpiQHqMwkayr6#}dQ9vk!b?71Vj}?(Mw}wXBxo4y4<W)eoO1~D?uxXbPO-@RtNh}(?*fH!8h4oWolCUV3ZB#<?vr=_)I+zjoF0wPVvXpScbZWkmBN=OtV?bcIvY?6$Xl^!*YId$_Pl=IJZZXUe?d7`-KE_1whqsyXElKGm>&#6)+*)=q%iCtq96{1wBx1_!YBP6CR`GbeWq3;yM{-EK{p-F+XA930H2k~pkRb-&7Ok%O6lkraGH+}_Rvw4>u(OhH_$kPAS4}Fkq!j<oo`VID++8D==>WnjV|{Fs{Y><fB(!vXa&(?5F~SvFB6Y>UEfVAkfFFhdkuOzb~es<nJ%@+`1sBFYcZXHt}|JEwDd&6--C=sfIDr)3SJ+W={_K~ssR<3iZgXV+)@GIHEmY+=*~sR%C0g-0K0HStS-#f8^D}}`vWT&w!+~@&h~tJG9aL5$Dhdf260;Py*AvkYjtl`Yuo{%KHERG<OCHGQDc(zwD;U$3tC!m`iie%aZe8SU1yxQ*Zd-{O*V{Vs(6}Bi+0KjC-<RzsnsFqw0HSt?hENsB0tw*6^a?!)`wem9@PU~bORBL?*5rj0hLH&|0(Ajm|+X%kWS$k(Fnvh>VeClH(|?y>6;~hjNTDCxcaf5$*crxD4B_C42bcZr#>-~Xl(P)fcFud`vxBAFna>t_lYri?ipn(ftPO0dhGF-hkE3!!}~cs3ZZW4e{49JgkOIk7eG$h)BtOE7Nlv4O$mJU==8ecbQ%BJ)k2u*Da0XyPmFo_a{Q>BqwMYcB~5v&$1*7}hMxd|<6y5OZ);fQnrkZIlI1?gjCSO7)RJKfQ+G~|ciN()f_Ub=ppJyT=vdC<k?#?Ljk*m`b$H^49njOzZR_5`xe;u@Pc%a2M8~>MA)xxzy)k|L*|;bLqtF=CM9KnPNYC&baBXsFu-xZ4=aRF4sY=REG!EHkIgajGp>=Lya5ZinKz>NnIe0JbjF;;Ku@3W8!1zF6f0Mo%yuFU4_rCS>qwb&ei!Q=9+$7yAcny!AnuZ%f_z|>QdO0rt;04kg`gwEiVL`!8JKKZKfwa^bE@y4#1qF*utaNZ{L&r$f!Hy%BHtkpj;`y{_*aAhi%X$mz0wdcTJsT`IPPg`c(D5B|7?(+LZ<WE2iMMbweVvhROYD<dX<!0hEgtu1sIDU#z?qSSlWTwes=tMT7GsyEO(evb#_@&=H39m#(G*tpO!HuFNP2vW=Kc|ER%7)ObBJL$o9gb?<?#d>k4D-J(CW5pN&0b42M9Wl6IfQ*_TWE-wV5^C;bHg_k;8c0qZ-muw}v?q>sA2|ttoZ(T|76tL%F5ghT`0keMn_1YuAI%3QPc$U8+V3IB5G|jtmsV@?{e`dZ`e@X&ovAS3}zeZ!3FkQG0aND9Amo1BSprL=e<K4d=~9O4e9)uGZ}eahsMnT?1et9_Mw7F0&F!8*eNJ%+QstO4C5Y48dxIOX-LCZ1#w-YR19^@-)Bz+4irL1#}@?I#U;tRAXN5>YBa>&MM!dE$D4Y)Wr#o&xF9DzeA2?QdP=f;tbVxWa@r(h5}O{E+UZtHM29dtIQ)s^EDJokB~KI`tv~X8b;5Iy2_Kws67|ACt*wo<MlsFQLH0#?k194*BsmBX_%(POG8h+W3n1u=&cxf5AvqtLRW^KB%TF1&1TR#n8Kl+WoEn_+&9Jvqd3jUxY{Y}iD+`bHOa1G7T6z`VfsVS&q>2rt>a4?P$SmrN1fB51)Rq@AzM!l<8x+Wt08agj)GCBXztcf8VhRIP_`8Y$AYQ=dViA~IakOgNig8BdrY1f4ZsC`@wWVBi(GZj2sXmu30)mzvWTc<4eKm#ULC3vZ1SaxcX4*U0P52~W%UAXWLSp44{gh7^Xo*`3PShcqA}v)7-Z1ka%ewrvOz&Nlpq=K7-2S~otCMgm8td2hV!*WbYzCQoWHl|uoPHiW@uvM7ukNxACTE|;M@CHHsf8(!lE^Pu=NDOn76=B63co+gs)-+ohXtvPVDEv5rhihMux>KDv~W*=Hm@wk|1t3fI@lBR@9REWom1xEU3-+HTvqht_WRbdVNZ;E}09@DGS*qKzv>7Id%~_B0i0Vie@x-$<B;^d|LZ3n`J;%VvR_a4%z7bmadmlUxi9SfY6pd_qW{G?#(j4-Yf=cF9@9s_B}ZUua=A#>RUIII`N4Ee7)LTUI~@igTJyV5#gLdLubIRlJ;xOXEI~f5U+xA4LyBF7hfIOQ%P#4NTXVjkWfi4;)07ovl@b&9td{$R**9bg_;P6HE2+%Ydpji1=--G6ntsOd`RmwaK559@+1Irzi)UJ+YZ2@IglynS<dqMJXoZ3$Ycn}56=?*wMlkOb}&R?DF~kNw=>V<NOzX)jM&9+Y%)8nYWKH4Nw4Ig^R91UPj{bUZ&b~yQ?_WP;6I#FnCc!P(N&6+>mc#6&dDfezerY2ovVKdEr7%I<3kW1^X;DF53YJAi24JLQwMFbuc=|^RZ&rTZHg&M8d&g~u^L2x!zbq$NzNWvn0%rOus0)@?%GLc=qP8tvnNIw6_jK_p{7!xQofO{dUzN%XJ;!Hh7j;S4?y#JCi=)x2oB%}@`D9AG08BOcI8BdZ%eVcme{ue3Q@pCx7Hlr4D=?<DufVvka~=VMdFOdQw9kKxUIPk%Xplqq<Wb;#^kedg8=Q-Wszk;wteOEi>^Aj@|n@rw~KwuyupIK=KQ&Yp$KvqPS2Q}a3oj_=2p9}Ri*toR3hp$oN5FlaN=enaZJCRrMHeyA;i!=q3H;~PYJbSS?UC~Q>4W1Ao_(cX<s!4ePim}XG6evwdsiSv#$5u;AAAQ3{vrjsY`*bGByc{tL*ntKaar`2{qDk0Wlwe@BVC3gm(x&ixVe8w-X)^n>Z8wNy{cDcuve?G@1=ttD6dxpkkPY;D03zP$DrBLiArXLs>uLH|*Ey`wp}PRt4n=&e&j=#uQaA(mdK7OwATk2R|$qsv~h)6N{v8ib1DM8C1MdQ>HzG)L@>gc7%6fO0edu`4ux0jHCeZgBB}M&I&i-ZNQ;X_w_v7$}&23Tweo3&2R)8VzX$yp24cH{R3^EY3TSaqOxM7A>zY=<2~U$)NY8|c?;tyZ0$bv`x%}Lo0SlE6MzEQN&!T;CT>jKkgQU1Om$R?{{emhZEe9cs>5||K?{h~DI8SaL=upV1@tntUtR;90Sg?~NS?<eSNdA-$I-T|V9^ttIQ`#mY$$qu{J30qKyiZ{Lm*t|f_5M<LG3~|`yudcJ6sT$pZ8|Y;=h`TW1=d7m3pntQ{M-N>cVUPwKuY{eDg33b)B|A{|?(1S)29-EA~!U;Q=vp4#wDnryOOqnq;x6hOQz<cfzf6@jNoIyvktYkcV0?WSEKzK0-9u7ka~X$$;X~7E897>%pnKlOxQ>Ytg(lbySz~#<$F}5$|leU3K7b8iRyP&2x+}79LY8y2{j%4^O0ePunPkK2R3bxkyrh5)cL&rdNZNc9da{e*>1;uoM9u;v`aUrtGU|&hUYDo{-<sI*L_6f2PplpVRp{P`Lt=UCPIW>|W+=j$MRB)r;LI29em+_N?%~`P`o`e>|J8LJVMMVr4xfRF+>8oxg&*>>c|Fca!t88(=d#*7^4C$G3=+b~ozfKZ~E}VGrgo$|ra1b=6eIjIizOzk|t0dZokN@Iw=TnCkpb)Gvv*IRYd~g=8-1EU}GPlI+0CGhZf_tg<<kW6ph|pYyH90{b3yg;@fDa5WDC77kglu&1~?1A7dBdR+SeBijzr^dnY?a9xPv3NEWC1jASrCr=&E5Fn1A7ronpTU>F{btB_WYYGI;;iRiq)Y7K)`9tgAAKrCiqQkvu16F`~SCiRwjzpFDvgaYzsMr|T36@1{y$!VOMvd|LV(sqqGDgmr5HwmqD)f!$CM#FG1&)}VXWre2TV5Ui;~3v)lNL5^2v>%hljuh4WI0g<S;8qWegdPxh-B^a&|jQia!+*OK|pFy66vtW{rs#tU#U^d&SaP~#3ri@_fK~VFvf<NJ1pCJ-H@pncU1O+=agcQ2LhSB2wUhb&#}+UN35sTB7^*_=nO7Rv>J&xLfA}`H>>touiZ&FRvz6=VVV=d^>)=iqu;KuZ>==H-Uxjp)NwwRvCmf?GdY6=i+01Ao!QmIMyWVle_QJ$eA3yJ@dqFGkg%N&@;@*Y#&#vt-23@}5P%J(yM+c&6}=>Uy-^M@#05@VP6DZP!Ia1_zwT}A@RpL7%Y&<8%t2=fQbY_f49JwAkyipod!b+LWTM5l1I@eMBNyrX=qz(0+q&e7Ru~GB8TA7K)R6624y<E`IJa43p_24x&HA>#Wt>!f%a}MIMb#z2IiuCs3}r$>9HKvoZRQ2Oob%s(+&|w2cks7V!hLB`3aD|LkTnbh6WJU5adt%x(|QX9J#zsj!oBAlSB(bCpA>2J9zL)5635hFFhj}Fs9^25(#exhAcN`-?|z8f+*niZ3<#sXRv<w}&GK9?XDQOGOn5vXR=n}LNcsZmZkmx+2%*S|eUAN#1azST9KiB`M>&+x-9pPpVR8N9;UMm5?^aSBAvDTl#g@-)7*iIkz<wvEi^iC6m#L?ahi^$AcL|3~4X94&$k$Y7IOEi>$mvuvvfPYKl;H#ZeSDkcA^hTqma{)uM}u0MBm6+9atcPpW;%qY#+hE-`8x#be*~_PA47$<F&QT=@MMn`IB59<ykiEGXML$=TMH=|8X<a6t<2KDYmM{huI7A)t4PvKcm8xweLMy&Y89J#uZ(uS9ZAP-Xc}|&3(Sp81Tj9;?go^5PEZpcdSF#{K3K~@iyWZF4Abo6f)+WFscYBLN|Of9OIp1j**Dk#>W&2iMFn(!aHox2rp2orX@G=WMy^Z7ldGynsOh*0D}<sh22RM>6uN#IKdXb&<3uJ10Xv7InC{%d(apmSzR=jF?znykAmbX0X7rhJeWP#D7eATkCtNrJz=2gfm$ZeY%<?1T3+5}b+|{wwwc%s66Wm!TGI4wPpLJ&O)ym@3E~+_7y=yZM{4lW=52H6~SW;Wi8LdS2?OIG{>Yc8ugM;2DELZ8DmqXk?&vwg6iyXz}b-gLXI{55Ke^PpDNtKn;RI4IFKxgt1%O2_?TR!uL-E(Cyzp!_^3v5GER%gvHstWpKL|W#vp?l0?S-Dq3hb<r!U+Ur}3KonpdR5G5q@Sdo6kC!5s3Vbc7;+F;7F^Wc234Lc+;PE{xfA`a1_5pY;_r6q!<}GQBrK+LVS3qu2*^Y_A&ZIVgS4dN-Ro+&@Xm}xFU8VrRED5$n<9oFy<l7w8A2DNJ6u^dlz2?N2O>f>E?AtvJ!mV;29UW|s8!EZ#Zg8ej5ZqRj!7Uib!Aezqg2MQTs0;fvMBvL3{NM1AtkSEwJ=7ZgbwwiHJ<2Xs~N-&yVW1Xn@X82qw39`+UVA{+S>7S7exD?0Yr=X=(V??fuF8-@}vuYo~WvNVpb59p*w>fk3;Cz7=&m|i|r8tyBy9Htq0D(wDKe8Zc1&cGqt2OyX#TW9=opuod9art%NMzDZzX#MuNqKeegH&1C02JS$7}gsTX3yO>v%Tx#FgaSNb9iQVzqCNkN&%THMB2@C1WN$W0iLgM2Y$8%x6|>srv#J)F>z*Mcj;K`+GY)2q+pF&frK<&~yA2=P2Hf4}BX^LRTji;zx7p@lr&brJtL;2Whb+N<cKKgMGwy-5SeB@_2!WEaKWIxxl}2l0!7g~30#V!>b$SJ(j~*iO=jQ4vX68k|c{(fcWyI3`)(w3uoYfy6esxzNHwGfMsqorDiEf>rp6TZI0#LLb)T&#dbc9T`M)K%@D;()t-HR%-rYB?AxOX9?YC$r2d@G<wJ3Z4i}S)HI-c@MAHGg2sGylu#4+UnvjtrIdlxKeKY!EPItOC*OrfKm)i`R}M=OHJ+oM)Oiv*!^YalcSu}Yfw~>R?5CpcqYS7e6WZVaar83k-q=}>GGgnfg`Le6RpqbmQc1Uj4C%Zy@Kgkd^AXo;R0+A*fwSy#Fp&qI9o~^$hAi3~$G#-|yQ{i~t~YjMx1grt0H|$LK)^gn_zmOvoOs|wLi4$4IGc90f}Jg_;GWBRGCN~y;8zZ{D`a+`WW=rWOwM>lv)Y|V00&HY6!ozlew69bN{D0l1(nvQ2kH~<Z!5}Sy91bZ3{xxYpb|?kEdpoJv1e%t&1+39s1BEA_m?3S)_|dhCxg)`0uc9SaY}TCcpgNnGZlL@B2$Qoc||0Z(n^k5eIf;s0ekpT3g(bz7E6<STGB(QAS<9&QI_W%^KU^-lI3Aa-KRZ}P@AJom}SeOnF=sAX*=@J$Mb{MV=bcA6iqY%c~B1L8Jo>HkWD5?xGQ5D<*L5Xjl14yDebg^f=$cJIljLG_z8w@Ao7L!2EHijO6CUJLo>C5dUI?sDpS+ZZxxLZy2t(|1`vZ5;9b~!j>rH7l=XOgW!mHx=%(mSi9t-}uKv71q3S$~&|V!^-~~8Pw%X9-byo~-NQt5YPIE&hHf<1vXy=THC&p`|j)j6muD`#aS|yx$pbvWw5)qH5-ImGrZ~RmDP@HnG@dXg^B==*NB1Vx&e_`aQv;e&R{YCl1kVh*$p>$y6)F~p?Y^amUC?B@Va0w3eV5wacl&GmuV8x6%xp;t)b-1fzVdYpM%lak(o}q+Q8XW+DL-K?tm*p?6p@wIBR`FYeybM&$8X0uTqK;-7Isv0&4)Rv>7DF1f>$R_AC%osP#?F(g$>kDxv<v(2!3qnl0~7s!xf$BXqar;D-UgM(<FoG^Bc#CZ6rPNC?OIqqoXaRr2_<FaEp()_yp`VyfTK1<_kjKjO$xO3-lzeLui7H8_IN_i_J7Aki$gvS=%YY*LjP0^wMlOV>I~)i`<}ChBLO_4(?LFaf?>Abd52NzH5c$=L%v=%<rdgehz812#fhryIO7kru3xv2F`<?0>0rw^N{~wNz4<lAn1X9kuy)BclRcZZt>VSjtyRe-nd|9Tp2Xz$wEe7E26!dBuY0+5fOCTxSMY_#=j65;WPtXOYL#kbVus~VU<L|6l0KkITF@|!O?q-T;Kt8-+)*+HOaJE{f$lluebDIEPdW%oPN;n?Rf5&>AHPt{I~C2yxcKb&kHeE<dhAFMh!hPXu1Iv?Y`ra{YGQ&@vbgBw6v4JETVm%-jSOWZebf?nA%9*?06hJHD1fCtMeE%)S_7U%yDCU-+LS2gb`eAw-bt2T=F4rOLO#eRs9%k>VpB*D_AF!I4#sQIE_>|z{oNx~<4H>3?24;;gg0VA9&pCROJljjjz_}5ABNuSc|vm`y{v|#yF;tefc>fH=FzKNZkdFAHjSOC+nWxNV^Os(z>J{30ocyg&4^8EzB14cAMA3@M->V@X9D_<h#N}akT`8H%rL{8(!-=$9&E3?|F@IF{}DIEZ))iL7BSfV+S`V^tqt_uwXPD0#Q-pE@j#2}Ra7pm?9CP1I}s8b(E1o=*bvNn0ki>{0i*%mwY8=W-4!b=H?EQ!ieyToK}W!&-3J%)5Qlq}JCE}wRWf<lghC+KU@XH@4ZRKzC^eN*i$IwGqCQm|l)Gp5Ou4&<+<-er&IhDWjVciv%E<v}9TLJ@&LvQb-h{A4?kHfX!BwX0PB<VP@-lqUJ7F@NPA5J>(NDjf^;W9IOr^K2HcAs5k1Mf#$YH?y%crQss7E<v{PxH8!~NIiVCOLYo%R1osmD&E9g6aJP$*B1)MbEhv~&mwa0K`##ZyWpkV#Ha012ZLSIBeV;zW$OO#ZK=(gUI)_quX@@U@AF2rJD0$5dkc^4|w_Vx|!wDM3pNE>H}xcU914j(qbKL`VglC@Pg$USC~e(eHFE(r?yYuebjz4%L4l<<rK}{^HqLXPu8%xCVK@gaI`7D^Jx5KW|pzc&4zkxsw%(vxR%B3mSYxbQ832*TThy_GX@(I65rQk%3+5J`(8oXam%L`OyK28bA_A;NiTd7v5mE;4ni~rOXx>h(@?Z8G2IOqrGV1FF22*N}Ks2d6Y|@DNxmnjf{9VxGfjV2vDFp;F^KL0;=I6gA@Vsf^faAk)?hyI?%r-ztXFn@jV9JSA9-79jk5cZ#>48RZ>dp*Y6qM#E~=p2~gIz!l)W^YA}X@VbE`kMql&aL4MOWZ_A1mdS}N3*ADkFEQgqsS`E!cM!oa#m3ZE+5y}iqN`IH_7?jGa!tkw%VT*pg+xpqtsS2%?p`E3S>DEM9zKm9U`(6s6N*+g8#FenZOLi;^uljz)ox1UrbERUIF-O_4lTtc0RdZ$hzSW52G7<$!Zo~+MomKD!X;k1RLKN%i6(vasE5B#4l~&JJD&auL3ppv#*$MpQ5+rJeTnrO!t(m78>N)lg)Sn6v@AP*%-Ss`r4kc@Z4^NjRwSROqe#2@!b{{Vh=@ccnl!}sG>C3rG5L1#hm0O-qpj_4eErFnN8|uv}6P7r~NuoxzeWDytcIeQQQgU)Hq1r{LmoG-EyUxGFd2LD{+J7{91B9Q}UZ|jA*1$OuC66!fA=7{e2XbKY(ucCXf31x}2$%rTwyrp^5QN&i!4-66!hk}Ahv9<Opmg)6dpsU{XYQNUKI$uHFjC$WZKcW~kJ&L<zy9S?Xl1e1pH(K^AH9?mng%6Qm=gey`7-5ym{69`W=x#&lCQkdXeNhFV8KDg2Fa{Sr~hLvo4l7<Th7dx`XMz=Fck8Sj|~tIN_1i(@lXQ!2lnV*ZAD`#yJt{Jto3562P~`YrKtc}WkoUoK!Ci`w9?5Gn}=hG(>(=si(M*xdcBqfMx8ru8}YF^@%`$NhCndFR5Iak=g67kRCg^boQiRJBy+)W5N=4|h;XP0?cqZcj)^jv;Oubz`&)BwO_W8gfxv-<1(py-Sh{t%l4~Zk``}vWe?@Xq4tZ~wMp?y*6da2Se_A$dU_nvYwM_lH2oaROelA0)wKSY1rj3N!U7UV#SHXobrW;<DnZX?WvZ_op60Ix8!AeF&oe&dZhVT>omC}g)&yTjw7%k_S=y2-S#}j`#-ya+6^FV2&|FM%=w{7n~6HR5kFIF!vr}XXoOW%4f?m1_boaIpo58lAl*o#pwq!NSGWn<X$wl0j}I+}-<^rp*6GQDQa#4s$hkMi-N9)2;81uV=8baZfReB=*EHJU#<{nu!;k@?Ca5*7&(9nPIB11YfjOq`g{AM(=VAqKNbj#31)UTt-W5wo!DLSk|eP0DtR;+R{+J0cyBNasn-;j_`QENfFA=)SIHO%Rz8Z&G=wvS-;}zbx~v?<DgwpE4(<P|PPv66s^>v_K#yGa1FVGUFxL-YTK431K(RJXo?$BF!wh2uzYlQD#!7?Q@Y*@BOXy%{u>j#2kC?bXrS4K6H3|I6SSin9}&QKBn;x2h^7}SfaY5*^!BJoEx+1)8a?9eHXL$;F0HGm`dq?=XX4wcNA=59s3VGo;l*doXez@Kc$q8iqMV+PYP{)*!h1E>EO+%37gcYCyh`ZC-;hEMDj8NPx8r0i}F%!^&qpcC@3h8qAZjRDmHlXgC0+&PVXK}TPj+~mc>#!TZ%DRg%5Oy4TY%mpP80bPM_kKY?aPT_F9xPqMYf{Yzq6o_cG??7C}$TRpwC)h~CIKFPN;7OFTDPZy%`867y;K?J?Ti!T|;=VvUb6vEWT&O6?sxn+~W1`FbS{C=!z}02msN2*lBVFcuA`i5%z$q`?SPiq3=x<ArE!2<9M`u|OF_lo1#ZlEENI0C6m08>q3Gv|Sytf7lBhc8U~WXPfZAD2oSKf=>Rm6DnmS?qZW+UeSx>SK5zMdRdin*u~Szb8~iaje@AZ;SH*hO;AAR)|Dbw>lekp&8!9@-4#`ya^S4vo&J#*YL5pC(|$J+fFTJM6yv~Py`|IPk5#IX+h~Cb<}eVjZ5xx)R{Wa{&l>W=jNjiRv40B-GL72;c;fv2KKcL}MBVg0@kBJV9<5l)ae${qg{wf6L1LD2*WQ8FxwlDzKvqhUiF<Tn!xQ-^#qTzQ-ce>X_(%#5E(PLj<EJ6$c{++~hVP(RnEG=7X!YyE_y^!1(wBMi$T-H?$82O!P=SX>5|W@5ARC?NpFg3F&2b8_J4Pl}CZYa|9ei;Y^tF>ZAw)BnoWMQsgt@yVNUr0mY(=GPCtw;ryU&*_??LT*QeccZ!P+eW;Mn8gn<3Wp#b+nZWn}c}Z5Bq`Yr@d5Vdh#fb=i!Y^sn01XoFX9i4@COP}6Y*EHFnG&;`+pla%T5d<L`$fKzMF^6I`sU{bm@qEKD5cBc^XG~F?(khI+*4Qr0xq$LMFm?73Q12bZ5&h*s?)p1O&G2?>KQQU*RqAEV9Po&G=y6|1rajGYVGeUD>GV{$m6MI2-i4}k=r#fj}k&pC{mZE#&&cDI<7(5Kz5fu@ca^7(Uc)@rIo~yY|)7hwRUI)a}1-CX(U!-d;?DL+b$e!nok+~!4F~(b`*6wqr2H7DVF%Z83lYXs&e*oqV#e3R7lN9e}!76`Zn3K6aONYLED*USWfu7HK;0<YdO*Cl?!m648LF0UnPFc!`)+q9KNV1rrOg2bqP~-^LG@O_yb&7U58+u`~U~E_xs^wH;9N}6uF7R)VFB<Gs4!ycv`1*y6MuWq*oK_lUm#SjOcM*3p{J>9p6{0Dy!nHX9$N4cpzE<|+a5XR};^XC1Vb>g4^<wq(IcoWyctoIHbin2FXpFG-sad*b;xKKA!;b%4f_w}pe2%%&aup`irm2UN2R#tLy|jYT`biF?En-m%9zqY<p5{AR%wB?&&{^q>n4yI5pnt^ZM$hdE1i>i8@PIhll+Po6VBBmPq@<6{W|61N0<#4u)=qlEaQo8mYzf0N0ZE0SOp4BoS8E5{QuSVmTB;}c*|>WF5NBJl(y!m{ws@^gm?SjYKhcuau*L#0?Wp%KjemZkw)Tpdf^*OnY=d+rwpRhtFH0lu!P^!a2<?5h*mGZc5bY|zS42}ocJ9XI;bbq7dFjVuYkf~q2xVpzB-7|iv7vBrqN#&IX%ST(myX86L1==GhJYYf%!GZ7!q~2RG`ML~@(45-pcqz48pdFd1EK=}Ulo#4@riOx@R)9`w!oH#$jluRL_59&)2jM;VPWB7@!Fk2YXhdL1d01wRbg5u_R!I;9eCh+Man~*)&$8jRi8|>^UFdkEQJ9-!m{|95WLw7r_c3a_oA{1h=DFn*Q{dDf;)3csWV>HazJ2FRN-;Zt-DymvQ>ll1~l}z-927f90!pKo;P`@=&g|MNIzOmZC%)7tN!M|5jk(V^awnLZe|wtW)$^}!NULem7N*O_krk_#oy1oVs}~r0_Crxo@ef5NS2`f0h>r5LP}8B5^8n&_`<23mh=|2wB~8^NPqvN^W&Jcl6Bop8V{f^8r*UFfX+=Y-u(bT-38F$c<Wq~vHrM;k~e)O5Kbulhb@KyJm=o=`(H+&PHY-e6}jjRlAvi}d?4p7slSg6%85~ZR9wt?{PWfYg$+ED*Opqd4vix>2}Mu*fona;B%7tyKri`xfmMt47o>kMLf2EMVnQbd)?oBRa!9&GlX$QyEJJYNVPK14T97n6#HPuSYB@Y#lQOKqq?kVRTDwCqe~D(E`VHNQ6@|-PQ$;nb4E}HvrE0y^FY*Xdm^D=xEH9pLyC!Zo3GhOjJ-E4WnMsun18~dEYGNEiDiAPy-9&c@@3kmW?V9@wg`2{ZX5%DMl+@2)%8l`HTS=t(v(Y^(*4rmBsDP?mJnU-swyg*)-wtc|mJ&_5`(6|a*~EUfg+xFBwRd;(41emDVjy5dnH1%OO4ka}K$I8Ds<Tg3MM7qUb?*AqGFO4&m$d%(S@=Pi7a{>Xo2nm{|B)89i!~-j!2Ek~q$TjFx0T={g#uz&usr`qtcAv>TDiy%nUVJXeFsM^5tvd?e}Cz$Z=6CT)eK2g7C`I6e|Q!{jP=cHg(bK?y(zAYMOMZOI&LW@Pd6Pjpdz)s4fhXCy5%bqm<3aGg9jOVN0XH1!gvuqA<Qw^cky674~Fbjry4&rW&9u^r57SuZDT^dt#mZR)Da4DfPQhEwdkn(8^+h2bNhu-Iwi$y^%t3EYdbN2CJ7IYvhY2z%dyUG{^^r-4PDOY^8zO2Qi1o#kZ=%ns~;?|Y^?fdu4c(cS|J3<6cM>Y<YCfde4qQ7pa4{2)*Jv;0fMqqYgoWQFO%Ex1@Wrz?;((}`!4HUE~@mkUjknxc<$0b_=H}6JHbAQI>pBZ5EGZ!qC}m?R85sD09tF-%UHtOQ1t9rpv+h>m#c(_kC6vf#`UOn(2DyrP0_oiy5rXv*FmP0*1UO9>XEFC8m5m8(_@JeD;9DrK~@}wpqUj+iY*ZbZqUj<Yd*K9cZ%~BCu-FfnNrpM##Ttqf3y4{y`(qBhb~J6%8UA==p`KM_s|Hfobt;2F#6*_>ZZ{+p3gsM>4>the2~*f3FTDCJ_yevIN5OSd*Bl<5iX!w9b6u$ZV7KG8wW@>;!zDil4R*5-v)n8x;Kkz=@ik6%?hRZqY5q5y0L`CKulWbr1jDDIyY3l7K2D^6YPSVqC0`1CLp90)U4Z4^PX9$^>ivoo0Lu*NH@}QOSxs)sQd^|fSh&X<bz<GuT|Ts!U2SI+DYE<{JR#Pnz{JEYfi`LR$CDCCq8j0qZ9~i3zK<WTKcOkkk+19X-SsR>#d(%hp!AY&;e5dEFLjR<gAYQja+&!HPEYvRpiCEA?Wpc&}%uW(Xd#-Ebv`qnK-yA;C`i#XVpts;kkiV;G6#n$ZngF$c@Rj+$eDMY0#d}ws+=X4mwrId`npD51cq?Ch!muko<zChX`@K*v61@-G@mGDIxU{S=LB(mFU0@bm{Fk!_m+S+mt>d`^(!!LeTRO`5%+uNX)<SGv{eP=Fv94fGB_4Q1=JdKOvemW{0sUEQhqPC>lBE?%6v4#0o{!xyaB6&s`kd>CqXD-HWVpRbd^Is!2Ud&5w<OCcLP@k||i|E;@W0EgT3sHe#Im*?T@H302mdr7KFHF?MMBXP$&9IKW}Mg1Q^Q52=3sJtAjZeJFg)jiFmJX4ivlblf>gV^01*B)Fa54kSr%@&#!(!$83vUMW{wJIkXKZs9KtbvXn%3_B5l0HwafbY4NgvZHuv|2D0@o;b3&u`s=>AtVO)Tf!5OL8Dy02Pxd^ddlO(sYIj@x>Ac$X;Rt^4%RZMjw=Jp7^N=6n=yR|Jkkb%t)>mj2KsDubBoq2j1>jiaa$GOwo^o7o`mbnst@EI#u|B(>oCCrlmN6-m{f<iaV#Hot9kDY_aL9$gcK+$F@y%+r!ZHuYkl7EqR56HCR#H*y^yu=hsb#ck8;?T=AT7N(BwHNdwar?%U1I9qS2rnWOIyKuDe&V$7BYsaT)mM1FbMULW&C;vZ^=D3~=NPE@Q&2j1eqT76Lqkx3Rw>hH0r)kyH*nGsznmb|nbDB<ZarcIH>_!2af38dbJq#Qp#OB#h)GJ33hd$bR?zmt9w9imB8!B1fXR)Ac{CX}LARM(m24r}AX!2ZB`3?V*OjpGCX<2)pk&R5id$`<DA{Q-FtM&GFJEU74w*;)f$>822br_NNex0YyUCx8Lda5nFwNxlVoe_+~G~v#Y(z?U%*=1`X7E{edx+r21M-{@q=LAH+Wb&qJU7@-te9fB7JHFqco>VVKe_z2jT8zT5$v6IhpY8uzZIUr$l27`F@<sc(M_q`FmXa4*(S;73w>IK;ks#E6HWer94Ft1?g$oi=fp+c|NC;i^=x0b!dwG;iZ*P6;H8E>DobpHO5%KnKge9c2A6%;rc1F-bVkqu)USaeSmf?VCtBE`r`r_^Dh7=>m!^zq>r{r^D{BKisAA>F)7_6;9Di1P3$$$GvG$Vcn@!C&x-z;(6Ar653pmv0Eio;(7Z8(})iZIZ5#--1KZ{?-{#q8KiP>wPHdGsTiyJ4z{pH@$u#n;Bq0YVz!cdEp7E^;(>xy{!>3VZt{?-{dueU6&*dRGx=|KXP|nb?4SBs5j2k+%g@bCOGITxb4^OLrY5+YY;`}k6F}gevp~bG(?MU2GV*#o=q96d*A=4XhS?@@+3`ERLdap8L5BJE9T6ioJl!->AqX2TY+YmxxaC+mJtwB*4%CL=F4!R=^U+EHT61=!)KeOfh`4pB7l2-F#evie=k?5kF*&O-a(9CmB|j{3_DCP2c43jN8#%Hf972)JXV$>KDJM(trWzb6*0iSR@8DW8!m4fkHx=m+oSj|FqQVPy0`6|}A{+Fx%iH17Jp7FJ@Z~(0o)p?jl0)Bqg_>O4LoPsln{e#hcQ=xdwas%F@Eb1o?g95DQDGVG(zc+EYM?ZjV{u#IhX&hpox#*<)_?Uvgxx#^K9MqmW=x}u@`(BXr~N$Ap!FKM{@KMG`2IS+@IW39FFwA0C+-kG-Nzk|Fm{Ask5JU@#i#jNq09C8soQ+^JN;O!0*jX=dksL!hzg)?3K34opQWN$aac5>OI;Bsov(H)QYbBMO$fj2AU@WAIqtTtBY-tQsoD!rQDXpU2d!A7lS!WaV*hU5BLCX7V`%TCyFpT6r?=O?H#zAPM=V#Dhm6p)cNx(-BWB@{QH=CMlOq;i3~+xvyPsLc3A&>4S0T6P3KS~EIHSRIp2m#0k~s}MiF0WB>7`<=k=S~&<T2fi1@-)?2Ut@^w4G>v4GmXkU_~tyB?`w-6%`AQqn^@O2fS^3&SHh{10jNblelP~b6(a>jQjbT`k2MxYwe66vRmecw!y&%0e}1>XH{4g)kQXNIfWmnjiG;=6)jzrBaRR(b4B6<o%H8hwIlNS^Kr!8zoGjHJ~)%oI<NQ5M9%?$XsA;K6c?hy$2Ajj>GAT8+%rNR?e@s*ZQtLfX|oxK_sVM?fGb}t<b$wq^Mu`pdVqj)&cRzn?5QLM%>{@Sv#1rteM)h6z^p;tji0SV4{s(V0iY55)F)j?8<1^|Ta`o?CDqN-_W!5nIJS@*$z$@J6564%SXP}+F+wkbCHKZsRAB=UZ~{n!)E9tZ%J6Qfy&l$1$@}3>Y!4+B#`$5G|AlM`X(<(CXL?U!3&L<Uh%T+;%r|6}rK;<xKESktzNyhZi9#0g0y%~plhUjBNNTN1yyzzY#bcccW|2fxkWs1@qeZ?Uc%)we^)R+ATni645P9G>U;rrK6G5(Wi<>1QK%1W2Of^feYGb!g&<)gd_<&HO2nA*7Z~Wq4F&{|OHW)a?5G#Y<p*&m`!_HD-+P>pj-SQ=(z%l7D%pWM0>*mCQivRpt4_8;Tx3G#~qp9iFYoG|MWIcBtMOYG1@KM{f`CLLpNjeqRJP4)!fDX|b*ssQcyG04*qCIfRnD|s$!YfJX8wL|P#QQ~E<V^K=qmZ!7`dJ0jhptxiQ=2nQ!edp$?1UH1`)+iVV7x9V3t@V4H^?);31v=tbHDB$W<-3Mak;4*Wn7#`ju>Cjc^<oV^>5q7wF;>gE#4mvNh>?)K#^Ho*z4$Us+CzZdv8OY3lVNwks&&XuQ{^cPpKoJ6+jSuRDQI>&OdS%lyZyI>gOUMn5{?aPU&?=B~WH7f1&ip0nt1Xr#zkE<ER=WsSM-#P!IdZh?<zi{WWe0{9QdX@h$WlP8g)knK!bywQ}c#aa)1g9F}J$RXI@?@l1|`F8Gk;EZ`TA6yR+7n4Uj2d<h9*aUL^D9DjXzE?n3pBoZqyz{i>I$1WshTM*{lW)EVDtB?!YHAjR49USg8D?-={7n?{kAJx1Jq|YmTTKyUz*Q0GN?ep(EM<t432YgLPQRM7Su?AYaN*)SawD<Tk5(RCbxED98(U!K5A%dfx<#!O4;;^_W5pKAcNb_ODun`{4p~73A9DJt{z3+-?950h-tex&mi{s$G;tK>PT8$g=uD{S4S^E#3gny^ei8@EVezc{Bjr`c?g}eR_OoM<2yb0?zxI?8_+0Z}KIP1z$1Q{t<w{u&Y8hs&Al=*xVC*AOHE>`#69GP1iUt?4|-%luTk$r@+aA%<Ii+4!xeHtR5r!4=ai1aEDuB2x&jxQ~ZJopne-{=O2Gk+^~)@52%R?!|DcaUV01Q|F-+1V8)RM0HjHKBbJZA=yFZ_(gkCG#`z0AwcXZdjd5OBf#14XH)23$K!6@C$=OHwpBFb*b<S{M0C1qY!*+!nbDT2vNZpixjz;x|X=HP{95M3W*MZ^WbA)g;yeWz<W*h!-lBg^@2xqx0nflgz2@*1;$RbO+!E}j^l=Bj~og)fa=AMz*=E;ju}^#Unj)5>_dB&Bq*pT^0Q;n<F{xt49&I{fu)`Ow^`B++Jqf060tWE#;l2N*VJz{0DPin2G#lvN>ZgwZOkgtK${<v5i%57VN9Gxs3p>$J!0!0$au3Qz(8Ny<)7tfFTMivi91dz7p3XBa-c4UN!r*8cN1q+S2xdVc~xq|(bC%0D**UF>bYyLvQuvtW@Khwj1;Ue?8?R@EE~Q-EVA)&VMsN+iP*sDcd}u27l`IR2q6>UFqIj?Kix$o4Xsh4_fAcRlx)1XWkinLTn%+`Fbk%b2gxE@-`UtSJ5V~QNpGP0miyt0)$8)U1Zbt}S@9gCzH=y-5}4I4<5h-68g+_&2sZX)c)B8Af;Sg9>~ToTdn2r*kjtErJ2#(WM4^XD27s)HLxkWd^@7;^4n`&!dO@|t1XbV2BRrw9YfJD=LIN+2V;eeuY(=B0i#a1MvfPVl$DmIIz%hX#2oFs^lD0#CL$pi`Ff|XYY4|HvFggdk_t&Zx53dg5`p|Z!%SiuS?q+tEk5v?lPS*v2Fd?Hqcf3hF-=ttgBQ25r005B_3nUaB%Yt_Wq-nHN4|~m+Pn<uzI(+Zr(30f>gb1#0%lZpv<5$O(ez=g>_w$%U^Dm=y3e3ef;F>%t&;{vk!6<%T*>sQ%%ZvrCQTsYTrDMTtKoUcPLkh%wvcTicgdg=gK%7%izJis-?B;uowWV#tvXuR|tvIhUeC?TxFp8kcF)PuY@l;N-8((L;a)6OPEDma&>x@mqsgKXolo+%^vM@}}l5=vSb`eA$60s@8&UI$RRH5INIbixO)x;Ed7l=d?qbj^(38PgIoX8-%%fVQ3Om&fn-o~lYvURa7>|Mj&5Og17tA@?YXmzXIQ@jDp;|-lEj)+i7MkRYF&U-yV$$db&x#+6pmY)}l>nDFNpn0bPNuSX_Xtb^P!^$Mh#E_7PusRMW@Z~dH|2tM9?*=mLTZH2R)la#6FH6~wU8mjr5q?(I*oong!on0KanG*8VcIc{pLf>%QK$gBxERwQfPVLX5dwJvEr)-}xD(jQhm6>D!Tf<Hap`lp1dmWHi=Fgfe^FStB!Bi+mVl&$1ZZq4a)E`Uyh|UY)+h`{>}jzUr^Asijiv8Qyden(q>h^;nuY{Ie1T<IT>;q*e-{q33ym?Mn<(#R6N_)<-#_Jhd~>vA&q<-ij72?nDksn`ie1u3y>aPxjrY^3@AC8~zstOqJv@LZ&tu~~#ihRJJ+iIWSJ~`OcIdU@BS_Q`D~`z-`TM@}c*<cLICl}T_OVmBQ3kFW3i}caEl+abBi>@s>B4v}+>&`Oy0#pCbU@@`E#(=Ksgbw=2KDFwvgKxACW$39G6vlU$R6I^T=&Hy0fIiH$yV9Q2`~m8dYiIj1sB&}Vv-_tV#Ddg8zg9BifV)8q!ZF;xvOgC#Bq1xW3@y9$!vxB?`e>A6$FKuG$QN@J@hb6k27rVmSfFC|K0M?Bcn4?Bfpa-6aB{zxTubVy`WEgc7(xu;m8{YwBT)IVA3LbU#1xVATt1sh?)^+w4kWgOb2>e4oY0$fth(-EBRvRG6FZ)*|jvSelejEE_+qsaVKL<9)QM!MY`g<!@2H;pPMpWdxdU+BM2@==cbYRx9Z!X#qLgc11L+D-V1D<F_qAsc#MA^lyhbX4M(GqBn>BhP_nSbbI2z2XM^Vi^)F<GaMnQI2yC`#lS0Waz_UdZc{X<}t08ZKDyFfax+j3(rJ8hL-BYk}k|=>+K`-g0PvB`VAdF^iX$A<T=>;We0Q!_wwHp0!&@Ko2j5laPW%<4{1-=$EAU!z3v$4lqTp9a~`j;2zg9$J83;;V7uXL_)LzVIo^b37H?C`<Sn-GSM_2A*gq(`om!y53cwOI3bN4NEcLQs-j$M2B!*R9zn#XG;Y=3_}UD&DJ}{qG<1)*U)oOQ153LnLzJbAEb>5jw`h;Ql`_NP>d=c31X%3I*tFE;J7rbGY;LJNZkbS>EG0GUV_0>Dv4J<c%m`#qUuYn{|CI;PCd1)f9b?QI|!EE!XIHNYa}O1MFoYD>|sxm;4iHuu-C-KFP%v+xakxkd89mu#2z5Qk5vYShOkz{eouyXdXC3t?N7c8iJU@`002N9Mv*q`s~u+4RadV%OGBsn1cBq=+0$v7Ui31wqHEZU;fO$>SrHj=*s}Ixm{wh<7n!(dKwX$8ol`^wWOhGDnNska5wwa!|rI-$_Cs1q}2a}%bX{($XDOTd{zEd$-ApX8t59X-azL90z_KAxB71t9zf!@yK%4$o8%5?vFJN7?C+9Vi+iXjzl&#@_1?gbjvK!~z%q7wYA1htS8x_KKI#7h!RA5^$7c_7*^nQYoy#6Oz)<4o2_zdG4Fl8H?k9T00@HIv`0bb3G3xa)3$*HDo?3$ow<%A&!zc00vXOJ@IO6cm4r)ex5Zji-JV$1mR~m5<pm4;_Q3&4{tF+n7ES>{m4O30<D=8)+ENo2{b~B?)_{UmVRHxO5)vI{b84IyaQL#3K2|Jx5H-+MuZC9DLJ=63#3zDVD5UHBTKtn9Z_}MK6o?tEVBUKnjlT(<PLjoEAjBU~L7h3T#{od**s+4MlYEH8GEHyiPW!*L!1%nx<!qONFT&}2<zlQ-#*0>IVmk2I$*SLNOn8qvs`osrB&d@n7r#OucA{<)Yw~p48j9ibW$qACYQ92+6Jlb$x(APj>gv9*?V5b~DXmdj&s0p@$_et@JX|}3m5VTG5k?2l*s=|7j<-OZrQ~BHFoF=tzEjbCkP(opqq{^;ku9_fuP=d4Ni1rvp{^WeJ)6a?;wC(hV<>oI?^JFz@#9Yv%$@{X06@!=Ur}=uw<>m%}qKd^0Dj~Z;rc9`by4PwHfLj%6S1x23VRXTCw7wqQ7sz&k$4Y07Kd%n1P*#R>`r8fsFcAR=5aJK41q$FRXsj=WcAG$T<4}TmH+tcSwNSAyeV+@H>~>kmh?D}%W6eNzM1`(^m@%{<;TCW*>A4kak)dbzzAawCLgZUBj5zwJ4c}*F0kh!sH3l{e8^$)x3>^{Ow+J<dvGGJ@qFlHvn7H%Xabnh@EPpiK(veQGz2z^J-)O5?v@Qc9d=8wPjv_YGMfK{&A+4f0ar4>S2A21%TQm`cUo|b7@E-3{@Ma8;-jHm~uHGHpzc8;3oJi0NO^s*>%bVRuGP0UxR4GCAjN)FL$yr$cnY&mI2)`!xpLjDzfCrmD*gX5-RWx8l8PQ12%3)H6w!&-ipI3SA9l+*9&rE<NR&Dg3^V7ySzw~haT#Ybl4>aawzU#_SnpeM0d$rV$UaCO2GUCJrf{rbB+kR}TISx|0lUh-2OoNj%7%xZ!DS;uXFZ9Q`jHHUm2uAn~sRh1Fc6)0Zb&ic0?rXn`49~~bNDdzgaRYEQ`3iGCfX($Q*RhRAodk(?pbN#gK{?%;q_bOCkC&IY_vuEyb)syG=g5RpNm1MT<Pa^VUr1JfXYRC`&<8)5nF<4|{M{)mPo$WSH%CNS9F+CwDGWNq!vH7slT|-gPRXvPM;OhxJNYw%66#Mz9nLTYPk(}-Q?f*5HK!cUZlIc-ngv-&{>7{|>9xW13WwjeN2m&W^+!FlTam*4u6CbtXl2Hr2lW(jL9>i_=wi5`iEMD39+L3B_QM_BKh)426LU%GN{^&CkM|tuM4}JgUzlJvL{pnW{&P34KP)B!QD^cPcQrIQX(F#NLy_>Qzsv6IAi+!b9KzfEcSZ?@u57%;h3euLz#|7NlbZ|~;ZK3Naa-L5bhr2iV%jque<%8*@FS)>5lXvy&+bHI4>n8L5bdV_;8Gl-z+G+q(q!2<SrJT$rpnPsfJ$_T7qO3_g-W5EnxtM_tz-f?g|z1onw5R5`sL~w^3eY1LQw_<mUWw{KG6cge6I91Lm<W5g1)Kj%UuAI<RK2=N?ED-Xdt5XW@wX$R+qii1iFJp)&CN}S%;=nz1!QyHbD;jqEh9%5qq(0S8%nU8q9zyqM6|)d`p3*!hl~emMk3m+LkB2*Lnu>S_>6Z{QVUr>%^mIy&^jb$L`Qo@KOu^aeCc81llSFbtdLOX@Hdt+}r9b(Jm`ExhdX9DldC%?*b?hg%%%M{3$=AAVK=?DhzWXbMRXFtt0m@Yj=5z4&qTz!807LRW~t7yrpny%XXUV4;>4d5j}O=H4T3%3z&)taO<g7rqcOKoe-q^o0Cn_W#!7Ko<#F;!YLC1*i$Dw-#?|}3(&LdLgTfI*%if2vJ~|P(;(5L2GsxAD`ZcKjAX~PDE0fDT{w*iq8y`3uVOXEsv@eQqIQOGp<M<DLU39&`qwoI0%{^OVY4f75lL|e%D@q|uZZie32i_G`*It>??h=nmcW1OElm*wp?J3{RMkj>y?bQ9skO;Qfmqa-wyM*tU20-#6IJ7CpVtCvrMnj!c=lHa`4W;qO0+r^q0gcJq?g7ao*s)Ww9>~XU$L?Sg#}uYtk@h&VJ>4_6xI(v#O`UhC4frPndu$(wwMan`CdNfFT|P=gvJoicLg(z9~qC5%jd^2(Ww^10vqoH+=Sl1Zrc|)RLbCD9p>TZ835T;&TU?+KYV)JH9s9Ftkr2I4Oa?lvs50`qK~Ke8>}!~d&G;OV88JNjt)}_{HPekNmx}ywMZb!7+9cUk5Y<vclM086l;(wUL=&ab#1HI4`s=b6sH}EGm|tquREQ-Z~K0ejcm+kGEMz5z!&>DGarVxsA_yzh5~%*7ThN|DfHinL>OY;0)gtfoy?lNs^zg9L^>@CF-)spun!Qxc6MMI5NhfoEyd8{jg2s;p|zvvG$@KdtaRAQ&3i{f-E5m~8|2IanWaPPav{OenE|H(RTlY|GYS|C|0FmD27-4_J6#GMJSn(3H5cV}*aQlOtA6jU8xqPq!IK=NRlLS#=yOUSRP+Pkdqqs{@%mIg{bIx1Ur_)F`rR3U5|v1V#w(^$1;Hvb5asvwWBbi6l`$3hT)4?Uz~{R<mYB&!?J)ky<WKIi4L6)-)%N)*20L11E%#+<`qhD<GWYymz^P_;!^Z--oO>O_iqsp;JIF!4pLD`CzCQ=R^a1(D_ci4*G!??5D|}JBg~kwOx5u_M-r}&^g%7GMh?3Xt<`R#fGAEY($crc4GwHRGMNyQA?ota6KL_vG&p_BvvdQ?whrZZ3Sw1??q0dT1e_ZL(Yo;m2lcToofxr2eYs=01z!2czJW2V4{@;SMn4Xs#K<7`fo<fA=o>?jC&&X^YR)LUWL-XxGmoCtzR6FE$5PuQG<J#KopWq;K##H_-`8NU{FXeZju|zZc1=KQ}@h&Z-b=^g7N__zp0z2p}kBUtR6ETxvu;XD^TFj3u818QO`prvrpu5i7F2ACTcqp{@HJsXMp<G#NEZ_Fi1)2IFGo|7UWAdF~z}M%fH772Y-BONZ$g1!1Q(Q%8Yki1Kln`MVbRbdq-{51jMGAZp%wdgI8bSwc!(66vP|+uhYV#^q_*9AqvVI*vvQ2#m9V`+>Ax){@?(Jg5nFG4{J7Vg7WNE4HECSDko5P@l5X6qbe=o=MN4=N@Hfx%9x>-(&kHL*3#;e)C{fCH64D&2WqrmfF(Cj+Os`dTy*LAoXrkh}^I)`%U*9Zl{KKRoN7;!497-X0emo3Hcrnk8O$`XC7_#(8WmZgba%~xRFfUms*0X~HUda!AfXm~<EHO;ImvhmRsRFQ7+z-P&P-asHNJqv+wnvkk~bMWz8Xzb8`<+z1TX(hZ&#+254PWX@NTu2yjdBo)t`4U=0Rde{epPKf$5o>(Ip=lI5A8T=luBOwRv*G9f*SWrHtNzC*py8(jX~yd$N!$;eL8&Ujxf>I&w&n?OCr!HOSIqk($^YE)G;0t3_KD1;T=btY5Wsy6Id%Es#jn7u;A{XX&JbtT08hIQ4<eim5!>B)D>_ZK;Py)^BBdEimp(8Dh1#;C@L^7Y`u<=>W)3##7;{J*);&G=@c?W^bvV1fMQ68L##idyWuBVk6SpF4Jr<E+Uy7kBpHU>emdR~Tgg$pY;vr>iHIJAst(;v+IN(xeq`{z7`*GS<s_wX1NKLI5t>J3N_zo-oGP<o!#4tO`;!(EJOo{+cbobm8lA_#3M+NK{UVQuE8_TbuVMdGh&D;4E9Vzo9Vt{Nj%xI}yLvtxbZ(n5Xbmz(X^m)HTxCr(KKuZoqzDi61gEM1uy3*P{4OJ8aO8Seo3c3Fzk0&rc*dRd6bpWQmG<y`_G{Xv{1@S**F1P6Kp<GOc6>i7KcX8_D{GT1xbgkaQFaviJT}V311rQGZ$OlBh%wqxDEx_DXOw9mh-o;g7Ugcffn<A1teLZx&w4-e~!yGoz?rNapC^DReh7$C$A&+(MP9mZrlb*_4hpd{2NG_k}!O?NxZc~XeM7JaVheYI$jDBcpBlsTwoaZPW(eh(}Oe~P%M(M=lX$lE((V(YnBT!>I<H_D0(n}0GprhIefTYpJCAw8rR>A`r3AII!LgrS{V!`kWPADUPLm9axo+chPp!{J^N6f4^4Z^bRgy!|d)69<2T_G78I~|X~yn}O!c^=~#Is#B}<H3frBLiiRl#6l~bV4g#{uH$8(M?j8PtsFNurm{OOblh$3-ibM5VH?jrB2<%5kOpE_g8-`&&fq!O(3gWIHxfg_;&OIOYLC&i)%|!1s;!GcPG{@i8t=>jyT!uTjr`F#xVLVBymNE*eTvlR~z9^catXUqOEd_ibDo5{9nn*a@`Gh(Y8z#htHrP{3{wjVhwx%Dy=tx)dN@_Ys}y$qacFR{kg=049Mq=+`HW@4Rowa5%HcIZ-0}ySvTB)x9Su`RtPhKo+&d>HVq)R9GwNihY*1LmfGVM%6*xpMw4f8x&J}cc?LP<E%zxmpOYhdh$&i8`KH&sBDBtgOO5gtW#v|s7ajrj#yI|aA{8HS1nsSO6|ADw*9TgP$AzSbFmv=xJSx}Kp-4+okcZ|}ZBuW(*GHlh*a4ak)cp!@sQux9B9}Cdo3F5Y2mc6gd+x$AMNU0gK~4N$0b$aHP3#|ML9Kun_zHI58jQyFiLfYf8ausNnE<UWLI1thDdB$sVLc$rgPR~G+{f5NLhV_n9`!^yJ$vkl*BK~H|9<tANl~i?13uwlElu84krgQ{u5(vVon4$p5Hd~RX~`^xDv<h;sfvxEky=-W;XBe>e()Z6Dz9dM&Oxj<%nTR6G~KI8AwvxS9$U`0+EV$tZaSFC2(~8;G?xMd;X{{9Z95<y!VF3r@g8lm(K!pnOor~fKz4-MprSCfd_H_O2Ac7ZwGu?4sw9w!c=Et7`N%64{_Ga4go`fN_|h!SIomJey!EDUtH1>@8?HQxUZl;8c@z#A1(-ln>%kb!!~q4<kWRnV{&667#W(L5eJ4P7dYI3-qvTtSwD&C_w$Ybw!N`PVpnaRp50?Q|TTM@Kt(Y2?POkWH>`l$RPP(b+xa5@B#yUD>D(e;B6LrxsuIq@ep)$V`mU4j!iSESW4i2#AaU{?LN&I=S^o&k%!S|GnY~YzRMS(T4_^-%DoniB-TC)(IBZEh;0!D!EFTHOO0Fd5QxpYCfiF$L!&PZ4K`sB8P1qz^aCHm)7QTPR0$f#GfgP5ZQ3Nq=19bn{45#Xu?AZri=>42?VvtFB>Z*dz{!Jp7ed6bIvE`<K?4p~0rF}ZJz`mKR7527J*9)aIrGj_>Ay>#s*NjofDp4?6uX_)g^W1JbbagYrhCRNWG+;aAyw)5x~5NuoBTNqOXaj*L;+_W)Z7<Z${j&|}IHFc07HHGsIp_o#o+Yd{F&oc7eUniSc;}1$o_<z^n*a(ObmDWL#i>1y3xzLzZGVH-)BkOUWHv!nj^}pkLKLeGA!o=R!6laa}5Zbh!2l()Wt5_Iw^9TS9p6d)=k%F&G@$iy#EDkJQ5g+&CCPkR1yEN$U-)7ugwJi}kYj1Rj9o;jv5v=d;C*;>8xN3f<bNOVLEb8}4cl7{5n-nyX91&FF2X4n*x(o=9Bv_xAZj%_2UJIe)dpBzGC8~4Rqm8)F82{4gozHVwfTZ?7CG!QO1G=CD<8oqgMLR8>QMDz6%jK{>4UVRrzP1~;NhqZ8H`E`oJW8F%%!!={zA-$wgD%svvRU=Zl8M2ZVzPirz=l_qbWXhNVDMX`R6f-K)1L3Cpg4ORwn|Z+z8{SVVv+23Xpc&4t+sgVi$=lYlV^?Wh_+<iaqy71GkR|*D)Du8$xWSzU4T;NwD<g1w1foeP1{aZSqSQmi9R9ZQmn7jFa!Az-UL+PkxW~_zx>1UUIQ>r!%V9PG7b4hpVNNg+}qi{3feWBDOyV(x4P-Z*<7ezn=_%G7CFIA2KY3<bi7I?ZZlN=DD6AY^7z(?yb4i=e3?{;-gK;x7v4k_EBDg4e<j0`1Vaw0JLqSbo4T0sC6IkJZ!#0VbYaN3;EFl+f^<<vJ7#7T!{2!c6);3@D^OLY-_}F*;^o{%57*4G7D`u6%YN~!Q6aeCO=q8c-63F5L5hZs;+d`(aLn!ZAxv5=XL)`gCLTCvj3l-ThGE(^CI5VsR1i|AU$?=}to;A+GHz)1hcCalxKiWPKI1W7;OLp%;G!9O2q>=+;-&l1%IjU7SN|^kh>f)@@I~{VU>RwJg-RaN00&Q_kGI;y(F~}roZf7yRM{oiIO9ufN@#V;yG>Mt@~aq8=*<4hGQ%0l6S1~@qd2eFqE%F#)l4Cy9#!RY+A1CH8ZKx2q(U#KaQ?M@vDlv#qfW?l1iyw5H9Y(9^{tmc|F<l!?34OYg$OHEM`lI`kqcD{PlLULN>L780teSrS^1hBkX^5V+5lh@;1E~f!3h6VtMWbW*NEVdM~>ksbz6`X6Qa7k^1CT%cwqNz2=$!=@66Qx5lh-&3Wi9xO49H({RXz>TYy)2Hw5hzLdX(|_B?3|-M316qwVyeZ6B4aP@>ppuhW5=@gD}!uG&fB1)=~V)X4Tox?Y&F90#)&lU@JHq3Uu+?{v5<QC+bzJ}o@f!wC``tDD-G$fV(kG)eF&z6kG(IOiKhfZJjbT6;PW#nm(cd(($}RB`(`XS2FLV@37@Zcd_j#vntSYL2o87&N9XR4+7iVZ|S2=B(EOv*{KuAFW@NZjDy~SG)|0X?~Ez5(&{JH9{P+k`6&Rn&k@~-*M$nH%hL)y_C&PBO=+)H(J{jN}jBcfw(+yjaPM7Q653*)2cMn31H_h!85QhGn8F}-7`N!S3$SwBwT1cckB&TdJ|Xtf<Yhb`<MbzU}8&QU$ou2wVTJTpAJJ24;9fQD#^fv-}w-2m4<QkqG?b{2c)K`YFjR#OzbBm^<>g6`zzn?y#<<2COdRhX?yG9<!ll+;yGFySej(cJjk?9WG@g-!2Zd;OwhnzrD+gVg9X~gQyj=SwwEb@2-lh8t7nfCu}fmCNQnu4YSgn$aYchr?nO~~Hb8>T--PyAG4W!&!*hy6Cgu@zoy1tq6yV1cW70;x;!`e96Bt+8)TqYV-c!^wYpgK876L5tJL@jh*Bp6*L>~ms&9!MmO_3#_rzAaRF=Ce$#b$^dJXEvy2=rSerkB7J@khW?RMKUg&&DqP6fOWmF<UKF16TpqJbMoEF??S*qoJ<JFHf%}0(h+_y}~tZgGc7MHVuD;MT&`DFPv#9$&7>1ARDuja2qm!YY|9f{hGBDA`?Y^lmHynzDqY<PdBbn3{L$OV+t*0<zeBgn~1@KuC4hfNtgqf10mk3*)cDB=UXs&YU_+TJX(%}hWy&d%l|o(`T%j?vW%V4w~QZ&+wP`fs>nWDvniC<%sDQagRkKoEWmXJii@Zlhipbw4b>xUhjEP}voTSCWafkGQTuML*TIc3JNtN>49>KoRip{*w4--uOU6?8%2pQ;T7*NRA@C&4v62$>ltSf;w|;Kz089;j$t$l^LC#}MP-V^j?2O14&zTY`gY700B29-)<W!Irm`JeM(%~Znfs+FRy*<q0>*bSOYugY)WYo)Lf<p{xb3p;}p{1R(BZ&jx2t|P#hiLx!W<5&(<g#flSO-s1O>k&-X87vLt#YgxvND)Q7L8g9Yv?k%t|p1pyYMZ3x|hc>KW_!Jw5*cC>tnN8PCs!XokF!VC13ypU#SrKeKx8v=&@UAYE*PTfN8FJ1-EU8iec}om7@-|NuO7NC<uQ&;x}k5+Ow$ZV2(Uv%iAP=6MULRS20K|kW8Cc+=BAB3_h57Q>>o{0Znx|olIf5DNldg8^CHmZ_e=MCbIcw!D?v$4;!Eo?!bLtaXHK;ny9qbHi=6pfO%Z%iQt(yNG$=9U*hq7j_aw{7$n)@CcX&=Qe<by?I$*7l-gs*0h)^I9=$Opfw$;jWfM)H)bG8nJ;6>q%Yv3>K1x#T@+WTXsg%#KGaQsquIqnJ6Ob<6ydxj3!ohJd!V7{=Xf*~Qj16LuIRi4E4MTGk`4nyF_d`YL#b~e}$3%ukn)lG{yKL1rxEL^xeP$(Ns5dA5g2w~FsX4q7#$?$!FnGc!E7ucXEIvx?_*`y{e8mv0<hvpnego{*e!p#GzFffx2D?E)Lg(8Xvl~ncBrn)|T`EjDgpf<lkat$HUt^8UuE+KW=({Rb8J9u@h7!1XUyrCuAAgbf_9!0$2dJ7eS=jn$o@HfYQP3?Bfl{~(A5+>`nqm{Dvw7qVZHcYxPF`0%TyNFA*-A8p@>Qf5e3FDv{;@^?Fh0Fa!6aku?7B=7`zuw=Z2~=c^X^6DIzAF!nvo?!EeO$HfE3mjs+6xBq~}P3o!?~HkL#}77#yX3kJqhtx}Ua=gZ24yvd57W`A=xwI!<;o(tK?6sEX_%4cX%>Yj2+ad>u2rYVDi$Q4Zb+<etu5aZ28(jp2eUG<!W#-P_iw8(Md(wY%Q7ABipOx|8S(U8{u-&(3E1<c+#^lwkBX!^tOL_=cE;<NrcoNxl&Gw~d3MqqsMnjS0_*cVbFucGCcNTBYQ{CLEX|(j*GJFRXmw(-2uM^c=Wb6!35by4VCK8{Op=5SkVU1JP&qG<4SohH+l5400Rs!<M`#45&Q2NZ*FUxU<Njie!KU6qG?wkSXXY4bYD@=Y0BAqx%a{Z&j<dznF!>2FA;dKOj>m1@ILM5u%fDBE}rq(^)OB+L$&@Q^QU)B7<ZsZsmg0;yqHSsSwg$EShv|!EBm5b`bx^Q|#T>Q6^8&=0B5qw~6mvNEhSGMPsc?u;R}Wi1qP?O7|5V?1fxhzAXHH>9@XohB<I5*fS!tC!HFJAgnv7JbNXYM;O>aMq2slzo+TZAu!ny?z3@G#CV>F89^)Id-9<u0oS5EbkoA_(S~Cu6NV*)W}SMSD?z-Ikul?#6y0?8Ys{!fblv~eks&W=KsN`N3g%@n+}5Ad7A0Q-ON@mu1<Q#1kazlLCpo3<2#nG1<nUR*h4ge3msk5Uwc(N05pUOqmK5%219=jXJ6L94=L-`Uy^f(LRHE$a0Vf`p8^U5}Y`TWHv?6BtJ2K!+x4~Pj0_S!l&r%-BUCCR)qC+NnND@yp!0=Di#_0>~9~u<A$vx<_U?@JvReRi77Nifv-%!$XGxFEV$PdcGdOSJ?6|jxxqzEt!F{zzTPCQtmYDP0U7zhzJ5B%a|uZ3r{Gc9#3`n(y$w8k)>c3~nZOC}W>+(_&9o<FcYDU3@7Y?JRZ)VVY@UhUKHcij4$7RN%pu!FKx_9*1@3ATZ%k-(dA)|JvY4C?e~mQv+RW28>GdrLN?M6+3G>BgQhV*q1&L_`a)$zk|ObQ2al2H2uTV^2~=3l0ZWTFqB;AYnBan<z0t{~|#h+f(VrGvtPX@yDrf9lYK1x)~6)8^iwUq>fd?Hy-kxXpAV3+yrTh4NtnV7|?^RL}UzIiC2KVfta|}kq4@L_f)3q5j^EVo52#0MB3#*rsm|ksgUrdN{8f{?VI&Rx4Z8LeECr*`3Ou1cedq$m3#gc=h#z&6xG&T`#-wT)ZCKI1{E1rm0;sUu@hVHpc%WkphVxTRLRRWMp>w+n@l2YB?YQA{0@bsTJfRLfr=YWoesqC8AP-e5PUCnu~QCeK%15?*nJh54i1w`qZhBdJ0Ovr=AFtwVeq>cN7ft>dN${n*7MdB>mGRwA(J(T(i~IJ9-T4HF>4RC<~s;I9)mF2v@dHq-R9W7?c_rIP-g5t9DdK)@bg_>0yuBOTk?JT#RL73uUvk)Z-RtZ>FcAr*iV_o*1=QZk&=3yAsHQWyR1wXkXgAB_~{9UX!RV+pd&_SObxfn3UUXP)^l{_fo3^{@dqodOg4bB-rWGdiNjpI<{P$iFB^Lv!Q*Cv+ibU{;j^r>9$#bi?csNNqtC5p;-%8*nUhMi+@4K=Yp|BJ8&~9WmUW$91dZFU`(Ht%`I*Ni<WB<}LQ<MFbqVhAyYbg7{+We3juM{-$g$sOCPYefoaVMe(dpbb_nMrb;(3)l|9}_86oc9(#AD^6VR+cxj=*|Qjvp}B?vbSF(9p&i$<s4UxrZ3N&*gwB=k?mTp9PdN-ibupsxb^D0()YZ`}6r-fmQ-Wfch{%1N>;+4jiuf{^Yh@TN)~Uk?MfcGz#9|QGEgk<6Hq>g3JtK@ANIIG4daBkCCKcN9h)E9>QR_6i<_E<zG}Iz~0OW)MAp8p~8#UH%83)=g-QXgIISgiUbs29#nea=nDDl0!J!E5En9|_UPY3YnT#e9N7d4bi7=I9b3O{5m?FiUIkxrCxZUWODfu8#dVpXaPiiS%t@(c7o&~d(k#)iX-TZfwo8XI_$`ns1j7^5K#$#6aZ-Rz_WVDI|A)NYs)%;hn{Z?j!~>HeA`y_hDMI46tnV3Ek``LK5b?&`s{~7)r!0?$*J;#8iaOLgYnYm)n@YJ@^MZFOnMit15dlPQX+L2TNnRfSkS9I34wn2-5}<eqKTtsDSR_^<?UXS2G2NL8$lOPfUK168U{j``QsBeyNAW=FPS07jUq50tt1oX(WJR8n2lJftZ~fpcpxX1C?|Q4xC3+FPp4qCw6+*L>k^##<!%t93E?NQW7Zvl|>gDb0AMA1ZiqD$X(|Yk0Nu*?qIKoe866sAs74fCFb~tbP9&?PImmoQjTx*bxNsLqE20*Y;OXQx8fW0Fc5jB(b*jr!c;Nh(xkR)Fib%~v4!hj4Ca*Ev`_CmmYD(=FpJHTkW3dpXz>SK4}4{2U+;hc#;L(Gt~T*1jER6ksKLbdQQWobvmafcqMG92;c;3O^XI~A#i;d>|h73$RpYvK6FGrY8o2Ieg&Dyh=@*<}@<n}S>v0`1uu&`%SQ$GepQ(X8PxF{yn7jef*NQ#fwftXSOh6iLege$iJ|d!IIB{wh(Z`yb9Y-uhXksnHI$Zp@qC0E{tfQ~o$nr#oDT!=XOcGrXWaFSD+BuB8lYP&KeTA@wXBs|EJZvt)c4ksk7Bmm3sU8R8gp^IRW+Ws~V-KGMb=&U97E;qcL!{^cwVi^|6J8zQ{Q&2Y3FH=4JbIU1y*nB9F#$KC$9SB^%lQ-w_u_<=r8bMbFz!b@~w(AZS2I`lGC7-afas8Lb~+(98^7tf^B2`1l4N5G#0xdmjpiB|}@^iXFRzm;<a207*bf*f<MjBR8V<kks50wq$TC&=jr9?cCp#!hJ*M>tJg;U_^(PKi8gYCZqRt+6nXaPjG!LuBPCkdt0{Immuy4n{tuW>QX5AjkWWl)m^TZ@J*MlfLZHP`e}S?X_~?E~UW=N5U+a;b<gn{|YoZqcYaisD+Yf-MehQJwXZcrL9cH6zwxrb8QtnEAM)uVz<fQu)_sGn$v-?BX-swk~z(yoccC8>)_C2-}K5ulLTq>h;m+pIL<o7tL@=x_tFcB>%DXWqEc=sZkVwRa1iq`=O3+2w?F|GUx>WxS9~!%qtz}IMDbN7F{d?O9p&;DA*ptApv0G=Yp!lr+;32^r-1kWK*C8KWLiFUm;m$Rx1XKw8FC^yMS?ABE+52Y3OgN9ttJpjWQzBMibSg}p-tV5oQW38(c-=~j+zh1Y=Mr!HbiE_q9;E<w1vI^asKl}BV8`QB|6h4I${j?h$;-qp<h|DA|(X7u2=<cF~<=GF3J^8R%3oAC0@HchC!j1#a%39no&;p9<)=zSjYu})Ws4AkQI_KL^ko}5QozVr@tl#kC(|L(i@2@c9QYBsUO?;uX3@X?-<b#W*hoT-~-H8G<u}1aWsmM)s!#NU;y;P2b&}fTd)rg{GUTr{CeSU82{EW{w2ugABjD{8XcAHazJ~dKr(>);i(uFP?d07xhWEhfzUp)LbBBOG831VI_aiH;ZZQ(44&6?hzCL`A*(WcDnnTpI-4#r!h~uUz#wJUd8r65tc_blU5I-7RT`02*gk)VL-DV-k+vk6A_Q<#yG4h&$<pA1|Eon?h+}dWuBMSJFKAp=2?Iwfj*j`K)ituKAzF7&^r8MXG{5Y_WNcq{&OF0JY2pS#14;vB3*jPwQYcpG{^X16et5McC|*{&f-Hm%S@q}|a#+cR6iCg73Xy3b6J-e}-`G$T_OyVpx?1t_8rE$d%2~xhe5hNDJqo?p%_Y>kD5zGhMq4P9H{ZC)&`{!8Vj(QLR|^>tN$4^ELd!i)bLT?8BDPR=_@R^7lsgg}`@afJgoJi6?oE1_ih5M3p*#^LqL5rci~0uCGMz(w(P@&*^<b_vOv%<Sfr=42u11Nk)x7W<>f@bQSX}SVIrC-^%G$|wfkLrVu~oHI4058*4x-6bd6Y+TECWS&i^b3-Ko{Y9e;jjn*;hqDfxwur1E?Z`41_I+WICYeZOjo?>puzav0@qAGm=lDi(l~M7SZfa3@<uNU&u<T9wCtXEgx0JRh$xQ$gI3H-cIAvlwT49WjMDVtZAF8mWe?Q$nq~Ch2-Wx%|)XJWYSyZx(m|q`<KvryHdU<*np`z!wVM~nR9<3_p()EC^`UC748VxOd=3B$iZQAxLgKNdaw&q&jG;PT(d=CS=4=^7-ELBGXpq2rG^ei997bPSA9RZnNQn<pJy?e<&TOcwLXC2u|oC*i0595`02U<l)=(m3ytnQck1c11;v~f%)H08^G(q{XY0om&gBPa>dR^$2eU6TRG<v^pFo&JMrK9g%5KmkM_P8nAd{Xmp+%wD2yk+lZWh(v>HVUm0?RZeJ$o6`ADFL>O_S6d2q~DLsIr<AQwpcsV6!AnOchvS-BA%e7})e|Dpj}STWWU@;AU!d{U;N?yh5m*aXUG+ee2JuAt6yg2KrP}LPbRP7s=Q_1TzI*o*px6u@7%rn)rIrc)*Ul7sPG%%8!nk7PN(S9rp6lM?=P-@orV)`Rlyn__WIu(<*jg7=IG*GaDljmt*Yo%VV!mXEuc%Sy|qC0ZZ;fbcM;fKlG@{oLB`0+p9@%M7z(3sQQ_<6jdm7xN1&61EDo6tN0@}hHN(a^OsN=AH9kW>~*GML8a(?(X@-Kqy;2|2y@`9GV&KT07O$u4()NV)^fjYo_)vAf%qqt77siz_B~Xpfdd;o%<F6-{^O`+7<c%O26I;_yNw5KUTF8;=5#ciX0FMdN(<-|a1D?H#d<+zM5-1C_sSrPtddzi!O?KmoitG+`ZeQ@uQLS>ejomczbG_ikf1vBg6^xE*=>rOLnDhIM+ANQm|u*RNLRU{%B9iDAJsEC9(VhoEX}{9;OP=xH-3&h`Z<;~vdNWmIQ^eq`WLOW2%osq(5CleC7nBO)(_t48+sElbRN6^9ShW>5-NvUE$mKFy+x{25d=AgcyIdlUGTn7#+sp`46zT}lV$dZK?7ua5<EElzZyW}nF((t87!t`PLH7ksv2=@;n31cBo?Z9Qp*V`Y_O>-GY!+ql>tK1*1p|{mf^(}AfK=uwW*Ooz#?n0VzwnQP+aCArZhda5eG%V)WX}Ks0MlQd6o99#&tN_dh{j9*Cq}!MAQ_Lti=#f3S_a)@oK6)2o)%kFDW*pvVUYiX=)WIM|b)QrCGGOi$a*gEo(keqAZsVSx$&zq9`qtW%s1fLO6A{+v#CJfSAdY+Nd3l_0kH;3K^eSc;vt|RRyM`a;rl9#zy6X6-6kkxKQD$r64Se(KNw5B{H`Wk8&8U1J}$1%FgpNh+E`KsE=8Hj<2~LbaFH@6yQ`3S3rtXQ4f<6)~Y{mEGf-QG)KwPrO}uNr1EG9YbItM%y<w4(0Q*0O9DsMCJb#OUs1{lxTJj7PA8?W8{-$FZgfL1a|bZ;Mob^V<}_iNKecwb?Y)x5nSgW9Y;Ccd7J!|SO!*!Q?rOJ{QFY{s7H2Z~9TG4ZF(FnPUajQW(Y0(1O6>7))@g|3n7iTZhDgEz@B^=0Qq(9}WM+R=xO^^yD;=Ym<x@ms38QE+BDtY)m#%a?8qpB9iXz@mrYJO@3^(G^PNK`ffCqYO{Hw1@^QI{1jsB@gE9_VWT!24ciECO&`@9BJJEOpC+%-wM^_Qo^DWsvFg>aqeww`tnFKjK-jGUwefyYjWF)Z2~qG49Udba6P7LZ0{%%5x;aMz9-i<dOOD9}9icvN+g?~+MHbCQ`m3&Bb%4bgFIXjs7XUPo;?s0^mc7`)_3^zuVWmna530>u3R%E~|@IY4Qg4zsHo(h_^Nrwu|9M*yD?rBf@uuwSb#_&g}j#}En!ZQ2`Z5K1XiN-0JDB(q=baaraxfeRu676KOn6br&USVUpcKT26pRV^GD)Ig91gK^b7+2<@0jv_jy*&qUtx%c?B&cZ$GL6#pne%5+^9rf<zXDCvX(hX6j=A6X$y;4!sxlm~?@WMIZq3+63Js*Ym8r-08+`q<MAXTa_77}8a3(GtlAP`1_6%B6!4IqmL>;bX^9?2vi35ZE3)OX6ykJlebZ;?4EDi{M$XjKl7KV7H)GviH7$A|v~`q6o_F`hEtEbgYNXx%%z*gRxFhLlhcJRpI}O>CO<LoZ>H=8l?>o%XNoy5A4Xy7gCbkrED7ho?$(E^eNcd+f<>^C=7nE@jOtlTSp$=4!xjR2_KN!E+s0mFsu8oNo0m*ShDPhsT1mpxnvrn@n-1zBcy$J?($S%zT@^x2(AqTKQ@1NAp{{i?-LjY5Si3ahu`m=Te_YfB~((+(X$@2+i)#Rn>jp!{0Q`rf;8P`rgf5`L}HpFNjvSW^1gjpQ^x3Q+&_?)aEDm?`q>0P}+Zte_``nFpzaw3gnLlVx=`8N<(7;YCM+(m&H0V59I+Z3I|n&0gL`M>VDpAcA;^xFc4JjaPc(eVgiR#aKNm5KB1P;#LJ>V3<hISo0e!{6=qplu|SmrEXXVf!3wA#i0ZN?oIr>OjA-as5e*qjrbJ3$3Sc1xc;-^`RTgPUGVKEg5CTLHD8b1A#3T{GLsK-2fY95a(P%oiqb&no3oIA`SppLMWR7rCZEGLfTRVAWZ45C}39lcG1Y8o9!kRg>8g#6!>U$~jq6s@>mg^t3H%bGnfqb_SXU+9$=5AosXNUsDjx`19ac}i;#(3<iXdungpwv>TqS^J!;UA?OYB<WeXJPScVbN|GOW!EUIYfCZ2jlQ|%-P%A4I;uB!}sahPV>C|7b2oPRm!c8dX!$7#FIx_H1S;(7`^MTu`mr`I4L&Jo$YUrlhM0P?Uf10z%mRFq>x@fiA$yR(+i(}0x7Zw4~S)yMW96JU2o5NCjHJOpg+H<Qw0OtsqX9b{f%~+Bz?Z+{Bh+bE^V9Kw+iH8nuZDnP)4&iYqo+~!3Ys5dM8X!s(7KqOPHeF>w7rG3n<oZr}v$fcWhDRs9l6L>Ne}QJk+;ttJKxF;o;sz?Wnp;wVSidw%EFjkC#g?;*mD_b^KOAO%MwGtIz)0b0sPYNG8&xv9_2*B574G!{WhS7v@|w7O0sEJ_X#cz~y24uzlW5S+{<6Y}cK;e!jP(U3XFR8{X;AM)V?g>H809JWm`sslNe3Z5Uv<#5Hve)vy&TfDBB~Agee>GfcTbUpn>HgF)tZF)$!gic_@^ATtxHu>R5+p3~R%Dk9o&A^PCER^QuH{e!t!igFYMgF(uLqPWoX(qJG82G;>|u{0M*aiL2C^|?6UuET^G^O(|wS;cU3zJo~(85Rr-78Eit<B}Ih0*ZjLfI$$)LpgOEw$KCa+tvqdc(j+ZL4g?zGoTCxmG$7MEC(B&%hEh*WiBq1T1Wv9*Q>1rnz-<INP>@vO?z)_UcCV2w9#Pn=?+S>gAgKwQFP{}*qN98^mM(u8IxSUJ65INs@(p*Z6o*cI+xtgLAE;B^q<7JXSLN1Vu611iRU*v-SJe#pIoAAJ8*CADqJR5s3@}5FkYtBwUk)c{)aK-=~;a`-MH?wW0vZu=FUYV?Wok}<v(ekn{|VN0tB$g<bCz>CUiPUTesVt8e`JLzZ3s)@6BxUtE;2!o3DaVj?Y=T=2+)oMg|D)+`0fOCZTY8E;$@ymkC$#`BteuHZ(MpZ&++g-LO!du!%X;Rp$6bm1=rNufEOJfL$Ne1Z$vzqb*_Ae4mOfaIC$2?3`bHrjMnXK%M}A@2smowsah8W69~7^FwVsR_Wf@c-4%3cM1!#cfMrX>0oJXm=+P?=~%1dfi%N1l?eduO(e$^WWaaE;Ey-7m#&=4i)nP8>^kmEiodIHuP@EDBDFI9G`ZD>7})I1XBXoNbHSAY8P>w3f&!NfipK&yR>y~Ry5>JFALlxs{&%m2G+a;Jm)!1?6B{+%)IFJgpa=*&z+SAPQCo4j%9*pO70gqL(m|0~6qTXqc+f)Tp=2NjC^8VG11TA#cy;A68#Z+r6&N|DL4=45?uwCJ8^u|qDMqkRzE-*Q0Abv8C<4>T#6{Q@^wZ|-+&v;~rmsqF@)Of!#oN1;s71{)tiDXrB9T>{Bu{$kys?#YwqdXbR@XGYZ`n+l^+RsQu@QMBk+e%?Z&uuRH1cWR{<><m<W8$+wh_mQuGQvWV?0HYmms#QQCoPou3kI|PkSEUU7aIt?aS_n-&@k=Y{`**X3M?#yd!?#w{tIRZa3PVb{9V{?0EF$do=x`+sHNd$lg8nyq#~a32mm_G>V?adVol(AK~9<7qI?n;8dPX*RH~tHE1~PY+t8~b@8@N2Pv@l&^wxf^PaOidkI6f?vvJTC2V_Hy=_ZosLKFRc*Ts^X4G6<fcln!69(Ndoj?N2c-Ebd6`Dv-V)u3pC~DlM=g40deyf(c69sW~t{tYUzaMed-6YOe8#Aj!8~tem29gGf56W|&eVzxkfxr+p0w>mCf*S-qWCVl+A}l8CAetnI7EPAzPPF-JtJ{-K+)t68qJCv<Ht9#w)ZiuTrb*K~chVbOUY4wrNXt=Mo>toC@5nW7noVw7nwq3ZZS&siXMX|GNLMCTG1~i`+H$4M<!I1{s^GrcE-U=`C~Aql$=JELd2VP>aB%9mG<D<UuLD7n1`rO!LqJGCsD{lq<KjGC6hp-VmOrQ@wGEZGK>_1X02mUHk0b(-NFu0FkbxgGLP`~i4@HzXA&5mJ29b<J$QZzk0RkwD1_1z>Dz&9?%_0VUps+OeUAS<%^jSyEI^+E+(IVYD$HBPINL+G0i+Rd4O5ezdmJ|?9>A#V9h|>%;bXq^CjbBue8PAllirRVbv6^MiPP*9!>c3_XYl5nslC<}sP_w$)`<?_PVseyL`_rrub57b*e~hzMlLih!>`bBN0XC(nbyw8@cI!sn_D^|b<2+Rhwu0=-0tFlAq9?QPHynupWo7@UPFf$XSM67CvK_q;<b|>&LKHA&GRmi-NJhcXW<8*iP1N#wZ}g+zz!K1jjz#K_^gg|e?EU9nkw!x=!XRk|;9iM~Cqs3f<R}V(DROw32W-TlbK$Uq_fjVM7H~#M+GXwZZ&t||?9Fr9yFVeU21R)S2H(ygd0+r>&rN`q&@S7UWbkN)RDK2Bhmsa-eRv0_yq(uzauSX&1mfN;q32hX13o>!5CyXGsRN+bdyz%lhz+$O#cdw~Yk@-pG9=Y5BLU5elWeB=gI$#&<VhisJ2EGO4p5}qQ}iNb*S@*>&@GZrM+WyymyD=)gp#t@xeY}<W{8=aG(p%-405L_enS5sU7?9_PJkFe3y%gq!36Ju{D@Wz2rzuYJu3z)H9?EJk?}H7w-)1kg|0K>KtVq4q_*>QrJgL&>EAy(g7{HDddWBA=Bb|GqN`Yk@)?_1K3i0HBZ`lLK3^SZmv)L#uCvFk1Kt1@ic>sk`$g~MUsPt+q%Fs+9s&)sgpH_oAH6F`Wze-pnzigLNwLvE-`ZtQJq1lwbdJeROo#+oxgbHY;ze-b&8FFZ5HN0bD2+st$_W{9$v0Nnwh0r1&Y7X90QhHYO^E0fVv^+-ZVDTCSp6&VHbl+7rR|Fqu~d~ePb_rMRt{u1%Zv8-MkvS9u>Ku~a8}}I6mOea1l~?TYK#?xLt7ah;=cfKV%w2IXjU?y^m*UyB`ZkJ1vz`OTEJ^y5QRh61ddIBE{6=`b1Ne|pBKaSnAN<V2_k-i1>bel)9dn+=vkrl(msj(LEz8;tu-Q^@u*e({m9Fwmj|S2v1~Wo^FQ=S_52Z$3Vc`mn;)G}i9ODW)peZ)1LK)-_yTy*A?1z%8W<&fqRP{aT7ZUijZoA##Td`FGG*i0kS<oU#U8}LF5wqd#8q|`jg13Q$Jf30R)s##3}hfpw@Bu<KbmB!xEC!mL%$l}$;|7XB$(Pg>53M{*9GjLd!Bx?XW9ck8=PM$k(4PLyVxefk>kFGW1(1HPlFEIvgBN2)^X~xYBw@j!9vRr58WJZL5z79MlKiz7%z5Q$!G{O%%S}dKYlCk*dL}{kKJHi_H&>Wj}moaVzMy)YUH`pWmuG`oybOT5s@g}EzLuVC+~X6k2X;^#V8GR1{E1ft<Qp@TH*mi@p9PTETL9I3nbOd^!7!fIv1hOS|`4|BVI~1AlfJc(%1qZx*dcijXpK-Rac+u^OuE{=h!9mT6IRyN$!J2=UJeRF?n~X&OZkbq(MujB=?Nf15W>6YoIA9ZpBU?lQnJ{*RJ>2<}4&lT#O%gBd_(87%xupb(#cJ%ZuC{@7|LZ8=wm!RfgBDW);Y%8V|~QG^c5uA2)Y~0|>lMtksUZ5mq<-AJF4w)rgG>918riw>YR(fX^tH^Ou^EG1nG@QxII=cdf<-1>oU2+(OGy|DRTg>X#$RlzT=$I?3&EeF3;@S!=R>g!S*>9e^;A&oeX0G}=R9b&=psM?C)oO_K&D2uJz;vn+w7LE@_DY(kAT#{=o<$vV^EFjq=smFry=(%K<dYzuk1Qpr6unET~-+nK%PRQCLTg|{bQcF@aIKhbaKfcv3bf`py+XQB;SN~TZ8K_IwQug!s^#-;ve?IzffwmggLhnz2bCKmRm;U0at&ucs5R{DdA?NYlU^l@AFb)fT_eM$i8xK0O6qnSa#x*IrYY~MZH7cnpR(y?rG@e-ma!)>4%*h9DOz?Yy9o*yC5dN1pGg2Cs9IIw?rXg!9AvmcjGJJuQ`^T7HNw{xF18whp0dvUd2t_*q@dIsx#Slqs)bVM(z{fq%f&s9bB#877nF!gh5pb2K{Xic#vbVrw_@bB-Ov=68aObNpR)IiTbC2W#mJJU-6*glVZp*mSORj^{ypnD%t@4jlJ6-HhXP8e*y7gHq+FbhI)G~wWAukdwml+9ZoZfmo-n*-xVq9u^S?PE)_7svG#ROttEKu97fF9Asr;~tZ0Lpm4|c4=I(rzYDTy(D`hVThUzNexG{LPK<*O#G-+umi3?L^yxPoJ<bj>gWnR+~$UWqcj6~poG9U@*+rRAf*ZC$bVT&pb~f!Z&jwxN%0n1YpTY*lzMNGDIE&gk+GTaph_hk^PF%=O(PQHzAvjx5O2_DIPiBHAaLX#8fXmdds<$yw{E^KRTvS0&Ps9y?Ua|N^OLKi0~S*AX2A}F4ZC-lBqsn_Lb^z`U`fn2lnEWZ)z;AH&NGp!A<Vv27-Ja*o`9-|2U9yOu#`P9eS*ImUPn22{MUZiXN3WeyE*c~5M0l<KXL)subb*WdOCYqH87MW>r#6;E16#wL)9>KOhP@~l*S$OysPBi6_s93v=|CP9gHC6v66DZ1pA++6cR)`h31A`E-|vxFWh~^e}C;Q&WqU_fhPYRggW3kM>_Q0Sz&VE0@Xn-JP=SIz_&gZ`WTXuLO}tLFro+UJZeEh>pevTrwgIa%@G498E;%&`p6r!k>WGmp@w)Q`v|uufl__}+7mdSA<RV(t(S0Chsahbz=<}{#Z&_HVEvmhw{3W|48;Ne)d7b)DIvDd5fLmo`R=9dl3Cv3PL68*1`qlyxwAhd{S)H<;;M%Oh%&}WJgMh*mEd3n?ID2qg|Q~M`IO0kwKRjLEvCmGoYT6-noo);OZ>~+6`n0rFZY9FaMxcJQoAd{ZfB36m+}Wc5+<;m5x~}yjU`Ca`I<*VJ1_RAF<Pdy8wzj%Pvl+@B~YQFj0iZ@Xn)bdy(a4?AzjUE<t3YJ{>c-kK+chQCpJM>{>5Fez9d6D=8h6YSioSHJ>oe_v5GkhCK$u$k?zH%NP{^NVEUg7vc-Z7pi~}ust<~oR9EC|9d9@D*Jups+D+g&bu4i$7Zt4}r|#LcjY>sX@}ve?$Vs@W>J%tp&h1w<CMYfx0ksv&!FTs7R9`CiDVoDM+<jVoQRuy(iDAqe^vU5?X|cl=dW@iE-E#;`Z;Cvkg|S4Y`K^-Xv<w=;wVJ#T^rp~tS7JF^EIhdf;^T9&#~i~lH+agKvcaHu(`t6hrUZCaV^K_8nDt@V6MNwL4Y799ggvlF&d|Yn{?eW02Bnis8)Fl9TEC5-f>1|-Xl~QahNw{nD3xs|fl<Jq#NVyIfJ-<L8ZAfJ^2W|=O%h~ffC}~+*T+o*m2RzEk;mBejaM@=7V5hFj$LCz1JLZ4V}p=0taFSSWQ6CA8Ka2od3+war0Y~gi5$svC>ZPrflw3LTa|8yd@C^Z7ez?=;Cf`w;I-9Xnn;<S@C~I`-BHAG%cu{DJ-XB6LRxg(6`AZ|h5KL^Ru;J-h0{oqOW2SS9<Edj*v#pO36dauM+wNi62$!c>T<YgES&$x5n2j&oWl@;A1F-<*qD%m09}8&P`X<XNg1^w5p|OPowk~xve3@q3m^n{Z+9vB%5*>K^GpR#DWiah&C}FSnfzd;+#QS%&nKQxXB9=;`qOZ8eHsKT7#U-?1K8-B#*PPtE1ZNpcC}lAs=H=qjyN;-B9;8`P2rJcOcA*NBAqrB*2(h%HbT;Z4c{ZYasu%B4~ziMsigc83*lZ~x0TK4(yN!F&c<*b7pRjCoT3Ow>a+WWfzQ=9_UTl$zj8kwuka)~Gf68zHddh7ccaTCAdseywI2vo?#&D%-`0I);%EStiO~5o;p0x#3IPQ$TXRNVQoc_}bt$$0-3^DeN@?6OOWj9WN`vmk-k%$JyvZE|{*I<91`u(9ePZA@$|I)gN8w5mKxq^i5$1leFB~by#U<-v!$JWQ5-1=3dr4k$<mdN{Ary6J4tioMtN|Ibki(-JmTQ?xbB#-|Yk>f)5ioSgKiR8iFJ<Q(-*ES79A?3>kNYi{qI&Z)nJYvH@RAl5P9(+|JC5gE)#1Ij_F?4r$05QTg#cP5n;yP-KN7@biM1ae(2fBeHMl9_q|l<F4jjfkUMNWMr^F!L#-xJ4pDtrAkNfeBPj*zK(Ag0@?|~P<Ao>_|=h5e73;>qbDJ?x~BDnyn*RdXzLndqPTrRI>D2-K2eP_&(tu-NyZT}NwHB#JC<!=ld!cwbB+O!%DSMKJ|{<$k49s)ElTXo(;dA%}YawDOE{!wgAR|L5$GmIQFb47m7-$m3y%B~HcgG0l=P5Gp~OoEKg2|(N}I@Tyrl{_)><AbJn7@ZJFjkO{98=Cm!hVIW!g*Fkwq$mAB-9dRl>QoqyE|8eDjb&a}`truVP3Uqerk{yZ^oV(a^}@I0>?6FoYUhGNcn*uz?{yJw!atRofVdVAwS#-pdv59^*1z<@XBK{D;M7hr%28K#vz@{OWy2U>wvGmEk@K?!_oO=Q$-yx>M<fY<1l~yio+S2+C)?(tfcL&Sn%?u2inwrX`jNhNg5vpDwPZD{{?I&?Ke{AllzFmxG3kkOufp|$-?XO9m(y4a6qb9*b;BU=S;h8x-9vpOu|MBioCUYk-vEpdibo+y(|;;(M3_b*!v_hxu11)ZJe7AG919)k#@l`(L6Ba}m|aM1%)LhHZ&#daUd49<H!c$kKJe=Lt;!O|d;$7!AGieWt!C-lx$uL823j0q2+q`c+Y;Up*vBy^E7)`0>|88UUr<zYh`o{EikA325uCYpvi!BO6lyaO=XrME;|{c~i%6kjvx3Q~dWL%`c9jIX-w$H&bhE0KSfh5oeicnaLv!>PCH$31dco+)nKeJ1_W$st+UZ!p`eGG{#o1?ebN@4n+2vC_*x~<ME!RYRAN!-kBn*SsLBGmwUyV~|ud!XGMNpkvtk2TZFs;-KJ;#Y^Pszw}Ly@*kd$27DE(zs7>o9OO43qa20d;M^@d$H<=8t=Lo2*lf5-c0;?n?OJ2W7ce)Y%secrfzVX)XMay@Kc2sS#7tu1_s4tJTy2IWhGF%NyE<s)cQfx#RM`hG2so+MZO@1avneLtyA$1;tVSjT;=h-|IbYagkqgx$}FTGj%yb!}R>pO|L02`*1v=c8mHU&a%=9E~w4qO>=U#Cj4G)l1s;x{fE2Mf!0s{{2`x@{|%SqIl?Nn7f@V*I_jf89RkYeroqMJ1z{1#^g5!)hkhyCrD~2&Y>J4|KgTDe+g*+|pOM_LsS6cMNvc^1nFs~MJejkfAeJ3KQiG}%ZdttqP4}U<FPtF?W#uRr=~k}y^0N&==o)gf@-N(=J~(&8(D4r8+|_@y5(=b=Y8EynbxUjWK6ESy@pf4AH_$~hQMmJO9oSsuf59?9?D=y5fi0Es+4<By7vTflCeZq=gc2_S-!O>a`@qT4>ems^j)cjTY;<`X;>v_y=+2r~OUV`f`hlot9#uXHVz>f|gJZ()2zeweDKzD<?4GX$1M2g4UP^~%z_vXtqnL8YkchG`JOOQUTE)l}_u}YQd9U-h@O5`MAm!^q9O>(H0QPk@^1kjd$gkT+{rVa87RJYxL8S;t|JLml&{kHn*GFbOUHBcnSBrKB>k`2rNp(r)&Oe;YTPu6w4i1oI`8cg5EzY($>{D-+O+qlKjNX?zS5nBv1lz0=Z>F3oihx_BTe71i6=RPgec$7$Azn7atapj0aRGHZlNm6cDJ;NFww5(+kgc4WO*j~%rNV5{YU1We#>Es^_|taK>e%1Ee(rzaK;78|i$6+G_9h6_D(ON<+%qd3)%D5tW~Jw5CSDsERuwoxEw`-=SzjUx548rGJhYj6xfz!!H3fVy-<bBUBUr3*ZqGv{!C=9Y)`Ue#aMrZ@-?2_JoZe@lZOGa`l*g{O0RmcY<c68w1L%LsZyb|u4+A*vc3Uckno6Wrdg2nR63yl#?cCx8ssL?1uFxr2uR({7<9-l?Maaa*2!Jv$=u0^~_;TC?;mXofG2>YWtqrm$ti6e@K;CB9us8f3axp64#MNigH(o|+^wi4}Mu3*xzq<@!Ikgk-=Gm@sKb6uAM7<#R<2Y#x#bt;X6_9$?(amzqRUtabc_^0D@r+&aTONLRVNjR3$|hUOgRHYu2m?zqI2#9L8lIW3km|IXwjhg^WzMmrjpv^LT1GlsW%Ml@rLPT6(bRg!A*XK$ap@<?!}U&*LR!V<<SvS58BKRD6)}vlFQ5vadDD=%<)<pnW3u#@Si3xV1+30}b!nL7PMIqY=fxRsS&FzAtkzJ}tm=oO*%evRF5SIr@l0lh>O>~uAOrimIhovryMx@47GfOdKIDu=d&>#bSZnvzS*|d`F|J>l|5FBucc}`k@jNE-(8=iI`V#{Ia61u+2L}Lcb4kP{U^!a6;|(WsKq2Rq&BZRoi=-j2_RnaNs2v!9AbY*B)4HSnjx`0?`lC8LB~r;xJpSZO`m(K`Jm;s!!QME(BzDlm>g_W!ON$x1<Nf=~qqEJs9JBAfgXm^7)73RH?Y~dC7ShfrL>x?ZA?6hb2u{)it{lim?no5^I2dodKEF_8xveq@vSbf(FB$W5l{air82Y%cvg@Ksuc;Q(^r2E*Cn?So0tv?b=j&;NHWJt*rg+dXsGnDUivt2dF7g$^!9(3BEy3y?QF0T}yh#e2<MK?|Yb-6w?t9SgK^b%n{YVtW;|f9uRPb%dX+F_Rlta;$w?sXO+%0JgSXeD>P`tXrFI7bHK=@b>f=#p;B8*LGjSXY~WSqG4tDalPr6c+jo|}+E?gXq^OlhJ4r}ocj4&T5!_SC5pd;@3KfQg+vO^_*i;~Ja>m3bX@ebzzjmWF7kSDecjITF%Vu!a87dm9-L>-bV2GloH7C$7CwSr-#j2<wD@L@|=<cQ14Fh96J<Atj4g8(P&)nka3LCTeDBO)s_?)-fen%f8Jo#}Q4Tj<(M?<VSJq_<fY-ECA}narna#GQnZRIdD`8%HR!l$Y1y@*%6i4MmU@+mfR%Do1VPI25IH_=TJ~Xt7LDE9`EeAmS2+#g_#_MMnmBBaKcNwf2;Y5w=p}IMt!6kFe0}(MmCpuNz&0!?@{R~Irp8!u&j4%uI9a71b<;*%oX~0VTxCyGV&r+x*7Ohi<B&#rpB}R|Dph0A#Doo(eXffB~eU6bc~1?K~E-^n_ePGv|r$<IxnN1odQ1wU)PruZdIe$Q^KXp7xzKS8JIaLM;JYf5KJ_>4!lz1zm49>qGhueGx-D2wl0wxR3l@mAEWw@g9OZL$2FwzB1WXtGG-^T^Gikh#8Aoo#1b<e*cx>MgrrRhB$Qs|4%ZPSsicy^J<^k{z+YLqa)r<|&P+N$qRHV>a?705ZvLKsJTZT$2Hfb#zeyIl47z2bWF5?EYjNG99)lb$7^%rHJ4h%426(_oZV_`|pw#4**hKb=ya}{@q>e|TT5I`KT}*Pwr7<;AFz6y)l8QRAWP<p3Ja9udYI~fTtXQ=T_GJkpqU%lQJM^<!W=u*7iXrkcG9<kMdK&N(^ApWtgMt`y#&@54OL4LJ<w83H80y1vrv|<UO*qvjq&p}NeY>4F9(V40TOZwUjExKdWxzJpsPeWDi-NS&#U>cLoMsD9o^O;trM{QvM<hWya!~{+@23_46<4HULJR0w_gi}I7{Hn%pJH;Fa3I>izY|UTQClpoN<!*UYt&-GLcS0*TE^NTRu$<m^F#1lff^ov_m|(fTe_-@`2jjFzd|l{xMLCj^y5QN&6~L)l|J$35E8Hna~rrPGVEmWsS}+wm;pX~1bOJH2~z?|PZ+2C@+jWe9wlFhWGY%Q8gW1&Vc+FjXdD2Mpkt3s<*<`kcT})y>LdZ&#q4RXvq~rf2Lck@r7j{LepC@i{m(ryXP`1C#_l(o>8pY@amZ3ez8W6P`ov5ll=ECFgN(Z*R>?TPm4{#pS_mIrrWJ^Aeu2VuIz50fs)iT%{$U*&3OB?UBgpuPNQ-+z@J3ZsY1H@rCiB4y(3O*GIm=MLcw!y{Yd~iwl-_(HQp&e{V<X!l$G7wvW1%Rnjw5VLM{EjfF+j`q0U8`ge)i>Ax)({wb|5&ldt4){GTuPthf&Hz*0Y0q9-wWEP$;^%mUZ8sMhD=tGuen=rZ)vmj)9KRwpbbbZ5=u_>6;lvkkEYw`GrA|_mt-g*zn9;d>~a952opuAm>Rv%>W-hE@Z+rg<{~Y$<BdQ=j=8BM#*+na+Et}t7(EbRSy#uFqqlgDTP|{9}LHa_%Af${l4vJV&)4?`2}ojeZwxFY5VRU5pC+n6J}>)OM;eap9I}=kVZQ)WpOX9PdEU%lWp{o^Hu8B9#*3I{?`JN8*tMwXndAEdqDlPBk#z0m%@!dR)v5uQnrPoH~<EPb@h`H%&vbUk$lsBb&;FFnBR^nHG~RC?zUO^A|y4p8Gj0Rnd;(+%%mceQi4!Ni<mPu+Q0-J)lb9ibrLb5V~c?(O3wlFbN&s{1R&YNPY}RT3wbomhWqI6H=rjopk_rCWZOaCVOsfmb(m@5Xj+cMp&_v;A>36=hXcfReK7_$2=DW`w5Ys!hj|do{aXMLj}umE07mdTMR)20CqpkNL9VQmCA|6WW6ZKu&)oE(W43DrO0gp~O3h0I04EnN%lV^T)|&w~1eiWL_5Ee&DKi%@6p`!}#u+{vX|OZ;jy}y~U-W<4(87B8^`fXtPzVH&EW{UR(mobESqiW&tK_9ZgJtZ&W*#`cqL*HG(@DT0tJrm)nxTt@#dyhqGF}!SPh8AZX8K@|r1|v^ZNV<v>e!=CB$H|RPLghXEunIMn4zBKXGRF88jvA4{GNPdzl?xDxEj1*Un};jdLPVti^uoYD=kPRY!dFVGpDGdpyAx7C?$DyOEHUxpO9v2?gdR{Y+Ua=##AnPd1@ty^Xp!pY{k|USllVOo9HJ(2RS!`7OcywE^c@dkKSd8rL|W}^xeh38%-s@m#pJMGZlsJZ$k#9bHzWz3;BW$aA}JuJTUio_010%B2Yb7cZF>NV3VLUQstYFG{X1-js^Wv2FQe@rFo+kZI)M#9#?4=ez4vqsXFeBIY^8&{}9D#IW*moGLE%KUQ2%l<XA;M{@;;}Q7Vcx`80FV+Tr`AdHSbrSi@+%f8`A|1m(T)_*6?R3?}l?M54Ghck8@cbUWJK-pvE_%6MqtB^mt@kmB>|doZzZw^O!EA>o&r!R~$}9T@lVSpd+Iu85VB{{UX9qU@=NK0?+}-TH%;lFa{v(6=VKlt^whQKm?2Y(ZKtV^G5AOKPbWIgUR^O4`ASQQ`P?;6<3VghRCTQwb)Z_{g6_uJo5S$7Qa*0}d!YQ&DtUmp@*Lz9Dg{(v2m47i(O7AyX8hW95B;kM}b)Zl13o8Y3W2p|_ei{7GWRGq=!)0XN}R3RKZC?D`+tgAQwQR|<CuKRy#GT)YpAR0Z>|P3VFYwkaHKs!CEt%0qX}E#NL{Y2>%r2ZGs4mly57azZw4GaIm`<%O)`hQVPqX6GIOzjoIfBXdf&-&)AfTjaX0Oi8}=SmhG0{JTY-uY@5X>_odpSi{z(k1LfUXW4V{@Co9904C`RpS9wc!J6oT6^sMxut%3g%}!GDlfW+F_%hr!g`H>Bz|6T*l_mQ*S_OV<x)D@nH;zC9gQ!I)c|Lr@3?9U1iXtc>7H!TJEFP&ScJ{L{5ekS}!5m3c8-hVFt3MMRR9^$45SY^Td>YYTc#9oDhA7n%RA4fbE;_^I|NG%cvXya>4zT+FxalYx^8`u8)T3$|diD%61^Af*)Eb^^MiX;fZp<cz;*9l6x=<#{&as3mfKsNw&fwyd_5N2)UmF*)ljMu*VQ_+v@LZ&APLBkCw1`~*9jwpYiOS(`f0~k-70Su3Us2-@3cD~5gTc}e<-X->{WLn4Xxu=Xp<Dwb@{5~Y;LSvW;>7o34IPQLfQCFZTHd$CiT#lTZXbhkR6oCy8yHm=*K0I9^@yH@yTt!6bR(8EkTvQt&s+z@)&X)yhQ(&>&yH?}qS5l%t(u>@h`>zP8Eb{-VMJ;UFeas@UjkFf+Gu)K0hd9Rqbnc@`gRA$#MX`MO4UwIM66oUyjr^Zc-3X?r&7kFAu(cXydDnjRmso}C(d<7w1a+d<6n|s(TG*^oc->DpDO??bj%&JxKTU&5=gi3&m@^r8As3Fm0F6*65jbmszHj=jr+ZZ?b7c6rZ+%BMIW;52>A#}S8RoxbX(xXz7!3$IQ1;phxD#(SFyygma>JFqm1$GI+eVb`_S+VXt6uo>F=fV^~EB}+9*CzK#Ymoi!bVc;#Wp!y-v=fzl{cp8KYEW3%wy`1n%49=t*;tX2}mFki+I|b(Y#Jc_nz5Wq$;uBa6#P5)oIc*7O|&G=1@oFYXKcQQwOjO4FY-aC-bCK?|~3cpKs1&)rt_KACBEgz&XLn*ZO(GpRaJs-;4tlG<DVaWZt2GPr)0b5G8S5*|DBDTmq^`+)k8t#c(x6K?&8#>clv&)<~@Xh+bX6~heU{+-DkZ?q5h&%<(vkgNElB!tNN=x11%-bd@V)M4;_ySs&D4m`=IJyE9{I>R^<K8#}?SBb(v`|{%jlo7UMSI=T0*ZdfQg9x*{5%%gG9C@4b#jNP}V@!|_d3i#S88b-8X0%q1EmI{oM{}20Y?sDds$1Z~LMQ{&Ul|Ue7~^&ijOK~$_>J-@zZHC2^9XQ5@3tM@OY6o8U!NS?=5BEXy0geAO0eR;HM)Rx&9lYc85HANMq}PEy^VU-)2uUow0>e1&@zM%^@{*+$i1eQ1Y?1^O}^{0aqvr(k|1&JoGet9hv5I|qEenhJy~D(v1Hi)EEv1-QFc2C4vM5yhS0`Xc{#yAlGeXbr!)#1ZdtIaJIJNjDN0v3ErOw_fYqoz^wb&?Mk~7EC(IWE@v>ktW!C9WV=;=)sl#?b?mhd80F#jQs}7RFz0!L!IMJc5<}5ALfd;+VBdrUPW`=3dXMX;#;UkdH(m(+WH{>}SEx_UL&HwA9!cYP~A9h*zn&+(ofuRBRM+$AwvbQOaQgi@C`m&zeG-U5Bh)c{y8Y@vC0a}$p+ohocR;<9172f}m-oeI;rM_BHugOr%hP0@X>DaXB8Ffg+J;kE$dPc+zIqoNaerwj!r~$n1iX*^V3b%eEl}&E{bK!kuqOl50uZCstJd)O;2)XzN5C>@jA_h9N<zRtS;#8t~_`*dEMyK@eUsfFiHU&W@*tLvc@Yfk?UDVrN0yc<le8R*#1mR0Ama@PXHGag7{eP|f9PX%$^x$bSj(j!o$SU%^h$e%P<9zopl{k+4R@hs3H#X%^rC}2a3YXND{r5R9fCppC0+{t1T;y{`e@VdJc1O#dz9Nw9WcV2s2#}N5X16?Bcu*f|?^iTuFt`^D#dT)x`wUQCVrWk>C4;BAq{Q-or}lwlG?M!~vS7-DZY;DTt_MwP??rXf>)mFwkhSO5`E9C{*OYN>khVsULrOra5ts&Q=oM51k#IRwn{+4zKzjcbh_9RMX<$VpcI9p{og?4S=B-y(s1O?`9MeG(Y|C#GM(FyC%&CQN$-&G2lROvKFBDg9S*gLT%~u){=$r&=L0e>gZJabjpj|6dUe*$fHhd|n78;?YfjM`nxdFk1^x(yEONo=2vIR@n#=r{AR@Ebz;F=ro%j8=p=zH{7K>qm~NH3qzf+Aet2(h(AaIb%}AFO?wCLME$B-+Md4_spZ_`{!I(KsiHM|;ER8>HA&g++e0zNDNIPml|%rBB6AGaW^8$SDs(Mr6nPV6kH*IPUQYRQKX+oJy<X<%dF0=G9zn&eDc7Q*cL0GEfFRhlhB;)s-j~xrF2OUHCak^IY$`lVmsz6OF*J!w!2CZ(S_vzg#1mB#t{kGv73gULo(l;EY&@0>j;H=mARrC=hR`?VMGs+3H-%vR!f?aG$;FDC96@(8v?-6_*(;A7GNyIxoEnwtKs6#O{tWf!}UK1OlqryQ5k2B|t|c2LjB#NRw0q%sFy`o*j)fe>nrRm_otNfuXi<=hr>fRLU9JO+mk=Qor~C{SfgQ%|ndlr7{>+vEpMc631=#_&%V`fjiWIdMVg*ox6!^@wJ<eczeKheTs;kAXVYibpZoY#Q8z^>p?Wrlh^=zkFi&M{}1E_;Ct-sSlm-&B5<I&$Fo87#flj)brIQb%UD%gs&N|BaM5Xdu?<0{zei^3HxpnRh@@dz+QSm_^p9$%D|d1Bb`Ogpqgxazis1x%bWA(8m=t;ezQ9JN9jUFHC)0}TLMr5=Ayj)U+G*YKiO8G-a-@r5LzL~$lxunC9f<)MQWIK*2-YLB`zm%IC5ofM^bq6q#H^}XjsC$Rh(6ZnqQ?m^K-X<|xP)9oxM-w{BK+jPWFmkx`JIBqOaZI*grk}dv8m?KYP84tV>C7=Kp4&}I~f_v=G3)TVtUCMuEGZ@2dj}{Q`(YOMHb5%y^KyYvzr%^>NNVB{&3RqtSt)Qi%*#IGF>`u1MD2rZs&11GGOM!L{hcvKNYOa-2UnqJmv<5bdDspCpa71xH02uwgXytAh-HFi(iv$mFiBSrKl5EoQOj#irDh^ocCoFC(EEYx%)oIzVsbBmq+E*p3Z$`fclB+!lK2wr2~tH{F92;E-CG7tjxv3mK+wI&T=>--6EyezGmausvhJN5#-rB2z4uN5RubnaMcxhip#_-w}_|F%DRwbnWvQF-MD@6gEtJ;3;o+j=n!D0VBeH!5DWTl0)QV>H1j&nx}9j#Hj?5pM8v}Xk^J!%3SP{8&KZLY#+8**;f>+>((+GP?g@=wv|Z8WUUXpN6vqi2BooM?Q$`67B^~p*T<eVUkooq(yUdoB!MoWRN?qNBLKSwy!xvn(h1s6dr%Ji`J2(&}kmi5Z#giWr#|OLCo9T=Vc!pMk4RF`*iPcfYU@DX_fJxh8R7lZp?ZE(eCFK17Iu1QV^9k0v$-i4mvC5eB-sve8$9P%DFp0XJ;e7di)NO(s{3TY`(aBkI`(vT3eJNe2sL>TO`EH3N{4`WpmN+T`Z!6mY(1vJQyLIC>Tc1*P$!8sV>7s5CDDnt&N;Z}4f}~5{5X^z<wf0x!;Hac<Na+4x=M_QkD&Px0F=;U6F<>p=ErB%`#IA)!g}NNu21>Dx-Tgq*cm;tuz(Q;!)2On~L6n7Ep5p^bz7gaxUf$kFo>+BslA12(TN)1QwXgRed_Y0km9`b4Yhb9(Q7vzMNqMeBdq=<qL6_v^K6rUASA3<P-2|O{H(;^w_PkDee9)(bRssn;+b23-R4&42qZ?|t=IBHU?7hW=Q>PcjWz%e*Uea;Xr%j7I#<-zZeJ9||i947^oaUt1*Yvr)kWLGxKjjRqQ?8_UH8`4LZ1K}C9pip#XTiZIL)5a{ji9OwT$DaTQ>n$LlX-OSl=SH3!O$AxOVDxbJjeqCa2_2Ot>v;f9R;~PgJkhi*w!Ln!OjcV;Hm+V5E58AUfP@Q#FF)OGQ6^TgF;#J-FanzGD#qPfpA3~4{-r#xl_p8J-JCw78^)-E+2N<olR;dz!CXMczw2!AZ-pJ=`LRx5ng`GO5=gxFf_w5UK?rBni<aEu`%&S6hS$HMjLeAPZG21VXI%h?^_kb9*`dfw9AI+F!IvB8|QcXEm1Ou%sk(CllHg9cg(w`0i$@(DmX3!yE80Es|dir)lRgM6L%7G^D;>(I3Zn@roHn=yTya>kd*o#K}MvaQilnukJU<#L`xPDRoM_4<R+S$?zTP#Zt;v^(V;mcBY6lM@zZuj^jtvzc@MU<UqMKW?V=pAX@3@oiX?KSx@B_Fr49Mttrk)OY@p={otEQ@#6~+uo(X4V=pTUVs^wxOJT*p+H%b>xQUEKBz-4Mlvl#v(&Xml9#~PI(l={LeOkjE76FM28Qe0W{qdLI0Ah))ylS+}tDz-60g?*;8zPboJhT2AMlza{z#%MeNz8jnHwej;Y>41JY$0Vt=Z7UVa9r0irhI^QqmGs~PO2t{94Cg8)S&bs>O^O1^E45mldJ7L&!BcrjF)xO!kv~eJZ&my2Vh$%=y!J&!jZjh!pO%aA{m-j;!bxq-3*n?@xN0vx9k4GV_EGq8E)bQA=qQGNqn3duh{*c~XfmJCy}D#TX)9eqLz6+ka@0)C%Q=3O05#w(5_-WNz+<EwZO{oFV&NfGF<4kmGy@zWExKKb$%RbwD5P?~r%V#kp90zlM^cQ)psw(~_kAq7HPtssE5%FRURc%_ufX@%QoMYk2&`d~pKXom^oeH`(9+42&lNj<sK}PMECuiH-cFHiP%yC#Rw#08t|n(Oe!Gn0HK}Ij{v$Pv37%)d1d?oYG;vq)Z965TjJAiP{6f&ui=8c~Na2;EJm@f>9zU>`EvpcxFtIE9)WQ#vSUXbr`GrzM1C@*yVmCknYF(Lyw|4Ia0_*p>)E0|}A(UiAAe%m^ad7a|J?nXkZB>-YT?8rg@+%O^Ttg^;8elK>rG${><-U4uNz%Sey1D*|mqsXr!He@<7c4J6t@w=!hPqUUpLVl@G)FPv4Nx;{Uw;XkkClThDnW^&^?HHE3P4f~4s7NzG3uYr@%Hn{;(|g}G!G*Tk=z+5NVxxOOs&TVIF1$aox!qz_`}K5D|U%kY_VFTG=Q(*2q+HbxW5Hy9|mehidSW67DpqIOBt|IgJBQm$(*(GlUtZR>-{PQ2!}tpb?NekT&C+T(?cYod@!!nAju;VmYo)hJ1aJ&Xa_u*!xk<Hc%0teN5BAfQ3<)+_^Xux$Qq%)dQ5~*Y6{ST<T)PA#{eiclW;9HA8A%Xai~nxlQr9~u1}^T&G)A)=OU?Omj%^-Kwn#sZrdZgrNy8mo(vX0a)?a0(&eAQ?Hjm_Ve+c=7B4~CC$Ar_0Ieh;zRNa0lA-7>vuN4}C7q4vFc6GfN%0WsQZRt>SOp+-;~H6+($X?!Ej;LUqc`+Va$47dYV?pZej^fkV^bLO1w<JJMP%pX^ML}`rUa75heAl49NO;f|H}Tr8kJLtMNOVLCm)T^O32v8x2%DzEKfCmPl%5Yw;t9qN$S=8rq@Gh()P{$yzRzikgMBXuVJotJJN(Qnp@etQ-_4;AD`~TT5fejIZokM*uGT|CW^enJ8<;7j&#^-N&(F+UZ~S`)`q#YdDNo>CGlkho9ZYE5r5g>^pV?6y{9C`tzb4Rx7+hT7&CoAeu*^My<rtnL2;f~riOTvhG1{wEz-VF&bWQ)(WhnFb%a*1Vs&d($fOoffq<Q!lp{T#qw=${?qxc6f2JsTyd#}m2@*m<Yz`~}0CT)7%rWbd?Ye48Rj&e3ON1HJ|4je_a+7t;7EuIXtZE8IATT)A1VA0o0r9;V)l#_g!YRIteK~j4DH~czv`rr9vNgyLT7=F<oo{#qAf3VKr4x_*1qZeC@h;PAXT~i9QrpkwmeYyxHZy;Xk~-rRMt;9!#!0<2*6meI+7&h9;@#c5Rb-FbJ`EF7cAYz_{Q`NL21POn2%_&Cj)gO%7ENIdL{4F+9f!8@vkRv<WXDLIgYD2o@aKm_?dmnI;ykgu@Vh0aK1(wJ@`$aZXs=WT9)BU4+p+n^AJIE=Uk_}<M#0Q7C==$4RzSeBP?-;JPa^pfP8VWoZFa$a8N*i6r+)Xeu^rrT2N2sw?^Jz)Tuq8<e6fc=M76K?^nqDvwF}>jb0OmvY+pMRW__p~`4DYuhe+i|ur2#O{vOw5X$;#l#{>7(?srSea?h_s;+Tyx_tzggthtdydMP;egc&v~BZkj986N2ABd1{ah5WvwYr~fpf>9x^+F)JQ99YuZ7keZGjK#btP2CZ#*))-FiVohkE+z{L@t8vF{P5^ryxtIg^Sw-B7c9vzD{Yx4QnYLiAwXcd+%iZz@4<}S1$eYHvew~oAR?&2&wtE$wY8|%piP1-(_o5vY3~9UJVRs6UX~(3<zr1TBxqgA<#|gW5FK*V31tTh5P`Q+mmFl-)R$WNrX0PRdC2+<A0fJHn(+P<5PlYelvidDNKU(v%CSm0yk>(G5RB;qu<8qwVa|rGxJSUnXww$T50Q@R5krjgHGs36i?^S%xdGOGjm^%LV3U&1HTK{l_1q@#5KIV;_7QwW0oTpH%asU6ytN7)F~}jvz5GmL0rP2Vx^AZ-fcnAeXVLh-KzLISvX06=VlqMwSf~bFstTrS*hO!z@0`<YX>1Ea42Z!ysJjSV<Yj2}18H63gAa7n)7uCU<6{n)T2KLI=n~Q<*gp?$Al0?V`lRi2kWTY3OI`FygE0GxQTG|XkB6IhJJYm!yExR#sLd~h48*wr{~Dy(x#&4q()8HHkam7)x4>aXCn5{r@9eN~l=}G=#0<LTH;{Cqv>EJOpE$vt;Uviov3t``?jO-(C|*CB{EXNqxiNPDVATR3SsoRzBf?zaldZPed2Ruhq8#hhD2#D&jqF_uBTNOIIGx)M|DbO#%$4!H4dctSu!%g11G!?R)QXl!X3ci{^Hv$_ZD(kBX9B9L1@nhe{Of4DK5iqZxSpJ0!jA!AuJ09YVFFp24;mm$S;6?x<-0Lab?q0g(frSlbMlZ^Mu)J6ib{TlsE^Dw;gl^v_#gBSgF1956a>UI2svKBlA1jISD~Yepa8KmSy%TpY2)m1M{Y8L%&uC`+t2Hu$DWA?aT$+hQYwN+M407-wqKlY&ioPCZ7-KjZnIhWP12UwBO%uu`^W&Egk49Tv4R?lDN|&gQ~(S>f89*W9X}3z^gD>-N#k|}NFU_drjNHtN=VWoqqpg*p8&%%PkS`8iP!SFTUGU8LOtD)_KGYlZ7Po|T5N@~MXds}vSA`w{iF2s3Z{XtEPAm~7etbo0H#3w@S3yQm<efVr+GxwMFeJL!4j>)zHKGbl9d!v7&E*W$cpmT$Z&WM;96{ETz#!-k#IUQvLld}%Kzq)Poh9nI3JWg5ZPH+F`vqo=-~%{BQh+$W!Je#jI40+CP1eM*RTi!Uwt*tGV>TX&H}A5glW#hw|&Z(nX(leMhd@;H`{-KGpVgKn<w=y1#1<JSwV6clJOyVr^@S0)F4D)wc{;L1#EPazl0Qmys-5+@tF1k4yZ3kT7d5+kwd_gsC7OEhKOTnq*wi<VA6pdd=7aKD3S6;`tLS5!pcm!P10oovP*lcZ0x}5_bs6$m!X!;kT^!!WS&&hqLyf<aE=F)CLS8X6pD6w^`7CeG_`W0bxAze)AScYky?*H7jn#o9{~jzwyEh4*8Z7m3-<K1H>)d>n7V#lauwa4f^S^gIu07JmtL=$IT+R*c#kXdSET~S$()5O#UwEa*WS&qL#$|5vx_c2tr0&PgMlUb`zs~j%AAkGg=vBL{L8s|2lk%>%M*K;h)a;Z%uRL|+rTE<CvL;}ngy2?buG|`kf54?Jb$-DNr&Ji^uhkz&kI`CXo1wAihL9s@?m0BC<X<*HJbUZB!vqI=cd$&60hD}Gs__6%qxf$JnGKHiZ;ac5D%OX92`*c?%(IW^am=DaN-jaz7&)hhcQ=g@h3!J9XC?_S27ujz$UyrJJUA9QM;Hday8u_(U0Op*hW|Q@6+4J7D45x{Q{+M8@-D%pds8!&pb{Xr#L5C$NyKiO^unRfkr2$<l4SO-wXcQO_l2moWt?%N#UIGueF+_G$;-5i2F=6KQshXXapKRBr)m;t9k6MKi>2r(xfv=-G~><sEPSb<v|6Z>$Mj`9Nm#1LG*_^q96j7)E(t?ZC6cOrSby6o?1O8eSiGUpLS=pfD10BLK0S<Z9L9QMkvqn4;^Visn4rVR5{~4rDyXs5u4r~B3WnUl@OdWh=W}X2Ev%uh<*Cbr$CV6i|%~1MkPjAbqck^y9p~6>xj)mjsoHKs;r7O1|7x{=&nRla2r8zL{7%VTDZC64p2>ozYpB$q%llXv5Js_O+D3GhiVyH>ATp+Z^TdD7-69Xiq4s1$S2bk{WII_r2jF)0T&Qo4`pr)w{D)6;F>g^&2AQz<_Tx+6Z+1BHLc@fFjY77OD_VjbrST@t@J>Ec2=2eHv&Shuxikx^Gq3$ht3F_`;*%GJ4Zir*uRQQW2BPzmFZv#Wjt3dr24k+Wf&vw0uB)gK4fnjeF;$MY6C;wTc#s#=k?tiSGtf3Y)S$8bNCZA5R;k%0PqDX_yJ!4kg#9@`AtOb5Ltl;02l`#|Nd`jQwxYElT0b4l;lK`=u<lc0032Y13Cd50V)BOrMO!+`X@D){w**4x;t&CoK!2@_s|H*;yQBDBU!f2%Ajb_ph3e5;X%S&EFT^oA0Cfpfh5pfeem<ZJUAN1aWFg|A08eV?88IEK?idSX~C0Wqz8k67Dj*xW;rDRDj*dGB$GivV+@2@6ifyTv`8#a8gP&(5Tws`t?sfZ`zFLeZEQp!PD7>mnx<j!$yqf=p8h-)Ir8;{LMo}=-cOm2J$DDglg<DUk8?0UA{xrnc(gt$_bJgwD{o9i*V_5(EaDa!5>dt7<jCo7q*E^SaQQF(TJ49<1l3kW=kj>DJm&h^WF_n@g1t3ylsWaPik#XksTrLuZE<|98;(6e9dZW@BOWr2r_4sRO{bKU>J+=@v#W2!?3=Q9<dUmy^^@e4Bz?cK@<+Xq)GBq`EJH<{`7Ixl3i=keRPVAWC-dXVRv%|hZRZZRp;|KMmNxg&tExVHU!A&sSH1CHPKc0?S{k$6#u-1iVRqxX>KC2NbZoV{^vl%w<FrnB@gZCM8239LyG^zY#Nh!)KA4iW+A(gNDBIVEl`+xch502j;x!`Q5A*5}Msm!&!Cf~$`{P<?QNyI--ajx`^aAUdqO*>Oj9l(4f8Hm`q6PNh3A&z(OC^1Er*2)f-SNpc>SvP<A7&zJzs!BQXSF%3Mjha2tW2_X(nQmwlQm}SkOmW(Si=i#p;TS=XMEo-Axyi@I7g5MkxP<Ku6<RtPWO6utJT!z=I$sZW={T9jVu;Pa_P7F*6S=<NmEl1<*uq;wZFWQi(K8?2I~Aj8J;Pg93N%~1JY6E4nHg#8DdOAY|xk(1k8yggvD3`jplBtC^vOe6tz{f+ENwS1$XKyr?g2KuG&Usu`(0s`j)dZo7uH>4x_&0`ju<!=<;f|B41T(hnxC1b&-<_(4!N_Wi7InFExlMswq#)>aP*?C~4Zst7$VlPe}S{ACEq*<8j()ACBttJdS2|IIW}7xJ;JJf%1d350)Ly$q7Tb7B`cU$+?Wg(Zumw98(`?iW*~O_w4MB-j9>hGjgl$-Lt!E-HzjYa%FhBLa`HvZN{kvJ!BHr$m&2KnJ11(1(0^)AtIWjY1um@L@8Eu&YOCLspdaE=Ui*LboX|O+W2|S(RH_kwf#otmg?=R=?u}tcgM!}Fjtd6$Ong-;iR_AK!pnl01+S&79uS$C0ImhScVG*4h4h=1%gPd#VV~KC^1GLh^@+n!9by+feKJ?Oq>{56#@ZBglJT}NO6G-kc@Z;Ss5roG}2*YX<Q&^jZ_dUSQ$tog93yjBNSK%1(byslFSB$I-&##DS)tGfz;YU91I>PH~_-2K{+s>xXMxW(s!=EiJ~kMNAEe(rfXq+lBqgJl>4U@x5%26G{$F516NhmHQD*H=dU^Ck(1OZN7=NU>+ANqW8y~4%QPMNNw>83?xc}A&g{-)W!3kz;}Ti5ADNk{sl9HJbUHN`yJm80YBjaiY`1f3`Q+4WH~4#7Z9|S=jDpRI4&96E{%~NF1|Y(w>SuJz06|hV?}sgNcWeHxg9QFnN<(4nS@=D4R93#8uG5w+$z3_o!4L}?Z)ATo9NBy9?~YZh<hD9GD-v`h6JY=l5Dkjt;cz?_l264@djLwCwvo}D0jfyWaD6IlI>&8#Nbpk;&qx3yf}B82C;SR;mk0KMT)WgLQqnOj^wn2c7bJE3Z11FA8TD%P*9`kjZ*yGHI)Q+J-V*=EM+9*}&b=`q{_QV#n)!0QLL{$H<Anv;lONY!4*Uekou6_V-;f35TxuhQfQMIKz6~1UkOd2BacY&<P1vN6egk``1gYE>LtP6yhQ`w(92Yowl72%-LhDY9i?PsSGwm^ax^F3M*DUKum#{5Y(-R$ooXz$Cxn*gV|CT_`h%-fnKv5b3pSV`hB|#M?8r;=m3P|v|7m~)LU}0E{Z|Qa?^yTET@oE)ve7O%3*!4%w%3La`7tHr79iv?EWwq?Laz%1>uix!<>Sif3mWA2ZV&E7}*|ip&G^`uFGv>q2^EBZ7B-1;r+BO9Sf`eu4yM95IC>WYQ^2sb^0*!C7@`F{x`+diJw;KZS!x2jqahB1kK9EAs%D$~1Sb!P@ik}~!Y(H!|m%0FMu)=h!`5hitZ58q<f?sRQ4%bn(sINz+{+$>`o3iNp)!^FtJ|_Rn68zi5keh*lgFXa44;6_3$!QRI`5NQ0!=>P!onWY>6cNulXQm6d+Q0w~%NlHe3?=Dg*&bc+PHYBrhV-4Zp^6ZGp0y&ig0mU%1q?)ZY`C>`qqb{a6kF4!sC@&+>)`mWQTqxt$F^{JWo-CXbes#j{B_l6*-=BHkbgr24S@ycBJ+E^AL;VoF}@1{vt_b7wo*kI8o;g{Rc*qcHMp2Q^TIX1S;c`qfIoLXT+U-5p-yAk9w`R1RdN3?69^1FY>khp<UmN_a<fHQ7n|bg1&#9=_Gd#hTtJ!_#jFk{)lcAEXZmTw2sp#zE~h(e=?OE%G)6>-<6x8tC`tFcqQ=3%@Lf<Xe%4B$$80%Cpu9K}&Ugp>KXRE}sLOS)uWx_Ve^rE%YG~L1q~FjcG+X=@yJLOiqgL$fm6#43pUJG$mKs*7=dld?G-{QaJxjrkWH<HvRjTHCZgS_}>cHc2W$C}iJxx71kGgMWZWf1iMtTt?L>_&*)?;irO7DKnv*wGZ*M9uPA}cpopgjKuwcEjNQ0dbu8R1@RM0?4lt_yMxD6FuEOZP%{$XGjiS^#&P!O!u=@9eY^J?eB>WUw@W`FfVMf4XZfM6S76>8JWEtgAbHMpOlHlEcb>q`lfjqpR#)94xtUV0SZ!R4dc}GaLtwPL;Q5FOeLO)WY^Xlib12^;fWoO@RHvOnF#rEI{-qf`8r>I~2IR_>NlBdpN_O`%eKN3EoT!bpayg8qsh}vd3Has3xl|T+$(;71J-tCS&mM*C#P~a9nYt7KjR7-+5HQ7z^)W$Np<F0riXD1(WfwT&lmw<xRC2mz612VU6*%7n<=7St2a87ji+@LUUc;ZGNv4;VBB^ER|;81hpd*;{gh6JiTDAFNATZ!gOO4Zr<blvpE|$^cVmXfI9==!G-i9e3T<zEl49*83(`N+K|pH!O2kyWy9EWGQt+7Z{I+6rNpIOpK)JO5}hPoNmNu6_>a)N`LZBa48+9<4Mw9<DjZm$okQPI{x}c5>-%nS^rl^;bXF%0>MdOqL94}sE;EbeZNt0Hn`r`_`4!h&H4`5Tl#|UhptX1*Xj(D119{syr@A#>(zp_bdN2bB4qJmxsr@=id<ww5tIT<q0j!5~cmgPnl08CB&_8OOKU9v1EH-T&-<{~OM8&BTZj2lNp;&jfJti`YfkYfPjWmORB8D6;MkF4)I}JnNeVj=xf0Jw9MFb5!TGhQkiyC*#0+0Br_IDAAsIA=<2$7_FB)hBi@y7;@`tU1-k~g(PG?7oeQIiula`Q*-)6D8!GC{X>KX_N7#>3Vxe0cmi&LI~2$*j92_Z$y;2(hY*_~6}^fGhJBGQYaDD_jx2Ae-vW0!8$M#cu(2aV7nRiv3xJOac2Qbc3e|WW7J-)&IIoPwqOAG+5&-fc7GPt$Z-iDPfH#h6FpfM2|!YDFeQ3Br$jBB9+X%$XF)?IKrj3{|H*JbLi}iarD~V+G{EEl^vTd&H+_NiKQC@p9DV*o_wU%Vnw%Tp9(*M!C*6w3cs5}VR&E~4;g`~ug_M$+*HVEPn<-;y+Gu6p=34)9SASBdQZ*BBpE3}hu1kDwo1)q$i+a~Z6_hN9k!9*{Cj;LXS@M$L+}>972$YSU;_GU)_6mk8tx$!4^61U3%#kU+|VS8{{0X9TkXPcv^kQ(Z8JBY2kU{)EBCPOtw*8c1Mz~a2{-GW)P>U6mEM)78R^6rjJ#H#uB>xhWpBG)Fb2kL@8C*g=9k9i`@v<}8d)+j*_~`;9B|dJUuq>%R1MS4x9Q`!Q$$}6x{6tM{9aPwaCh;F0cE;O(oXztt;Gq1FJPW`n`P)b9@)=cig=$AnvC1mh^eC0>R9T5;5u(%s5{t9Er>!w1e3A*eJGc8abZj;MdXys?9<CJa}04Afc-e)n;)m#dtD9~pHa82Wq;D1ly^7(UzjJ@HN7|+;QHcxb4?$tLM|F;N{b`>U}1%k(Z|V!26ln)6z^A*fEBI%C)p%PE9z)4Rg*-lGnmrxGLi+sM`)f%cjUygvE|5I8>Pa*c8s~_ML~E#FTPQ-?_1;a9m|In&y0n$!Y(((L|i}B|1wQtIIYn#Eg(`8MI%a~CF4|fOqmJxQ|f~U1w#6|CI+}`c~X?`wP%MfNR8zO^RmQBYx30)7_=6@jAi*}Xe(+4F<(0tn}t|?AMR5rSKX6}Jq_!qn&$)N6;?DkQE3>zQNSbY6B<*KmHMCTf#T^0=%Ta;Tqz)H8#P0#-0^AP7;EBl#T^#Toqs#^$)4gu-IvLF0&<JB;*b(7XK9*hGG-KVJ1CYxz}t+6=7XwikZ#B2R$VW43T<=Z$Ui45wCK0}niDB(C|Z=)Q7aKPmirqd%Iz;uZjuvcnS)iAOuT<i2*4*JTiH_4_rv61AI<OFO4p#a4a+4EKnzZCS#n4BpwCLtWsWe&I3tEqVVcsC`d+CH&aMXCP}K#y4n7@5hM87a#uB~$Dlv9i5dxfGeGz;XbF$$XKW~+ii^d^m*%pZdMLfrbD3X?2k*S-%I6Z-Z)*`CXWK`W-2Imm@`kq<k{45%gMNpd_ET{5v*7C46OXOwp19YAcRM~~C2v29sHzip1$P9`>ng>=-4aq*BQ7bERj;7=<5jQ-ejf+ec3`psll@&erCn|Iy5{kmSW-yg~M_Z1i$C3b*$6-S=e^Q04xyidH>Y7qvneBudFse9gw*_CWIYN514E5?qYyA+Bf3BB4#R4Wc)PY;L>4vBdTzo6cN|6C+>t<X9QFy!`l(tEe<(5Gv+Hny<)}Y6M>rV>+XK>&!>F#nxA4Fi9>2s+d94rvs2qM6lW8&7%0HSdkY`&uA0aHE4Ptod_M?DOSM$ygQ5^XoNz|4T}mzm8Xrc;<Zd~aX?ye;#Q!EiLAb!RpF4pafiHuNe|Oi*Z4Zu9DfS`5X!X$2o4T1lBmMn)p5q=Z^5;${nftr4CA+CdlpJ=*iC)0QJ3*K3v2Z9p1|&|UT|`F+z}R0AV{B%e_y?FT@d6IP&yW7mKX$y%PwjGLz!h_!fK5LbR(16M!eRY(V_#D#!>dWdkto0ID;I6>Zb2qEJmw&MhSrUB_B%C_LEvV#R2rf^Cp>LG?qfn|lZpk_<o<t2olF!)8{;m7NZoLYekiWX}v3ed7msr?Czuw!`9Ru@sU+;4D`=^100J4U*dN~(ncIWF0Y2V@$#?CIVX0n$b}0m2V?*%@%84XbxiGCfm}J*hx9;-x`L4XS8<%=#bbf1H762ecKLa~t}3`lCoX8%^*OXpyW0>8-v;n*;+MDBU8+eOsO09Q(m%Z?n$;GLBgC0%kC?ZeV-U95<J%u-kiOxu5bv0;>*RKoI7*z=#qF@#P{+qEn2G8+V*7^X;Ryweo>XOZ<ck?ddP#i3ve{=|<Zl+_;dXKdATtx67(|vglWGWPq$!`g3>-nTw1+D~{WPDC87z=fjHiSELr$pEE&v(7%7tGYjv%^hQzSTslH8m7HApTg-j7fe|b)&R_FVxyCztyRyqoX8xNPU|ac7Y51-4gVz6LeM0?9((C?7P57nNV-W$34||xiD7JepCo{Z2hU&F`f#NM#*0A3(!_Y{%3|J1)+ZEk6f>&S(9M{zDK%g4G4ULTeg9NG60~S>ZY~}LTPl2D1Aw2KK*JL=%xR(2ai<5W9jw!iYWP1|{R#lQHI#gj&krQ*4lg+x4{IA=c*=X0%VltIg5rR5fg<Z2&v`~mp7At4~7o*n}b@>vT`dG}BJ2_gCd+72UE(ZD;u1?`-%o<E-pv6=2=||)eNF-)bFurItK+DGOPH2>`Wm4e1Wfcpv{pw{MfM)c|yf4fqHh;MLHfe6k$Ltx%(P^`iSDAgDuI*!H!I?=F*{iN!(9bf$;_D%kt@p&Qa5GBdNKoN>?e;TH_%de$y7Su!RQ36QByyiS6W<YhD^>zQ;jGCuukqr{@!icd#PO`y3793bMga|B7qjILtInnK`~)>_Et35rHKQ71Y!BB!oJX<~=A6e{gx7UuAwRk#QKFX>?KSW-*Ek#p|E7&wq>w!f^+H?z+8Dq;a%QeIH2^I!YJgTC4qFpei?}?`Fm$en1l-LkWi9Wg!>=_FYcj%PLRoL+UyuvRKP7%C$JWX6Qv{?hDFyvPOHmPy$nbxk?6;xMyu5NqCQtd>{8a+rO8C*9WLw6N9;9uEAKI2hr1+PH31Fw%t8KrkSJK<2CW;G%-;xJJS|~qTM;JQxryS;TnY*neQ`Ri-!K>Z5Yd5}-gpmlb?KnatA#@fbxoZzbq>fm}jiMAY`TEFWFFq9sS3feD{f6<?Y-w)bLktR?9YBuOEVT+lhxL%^Y6SV9MDzhdpi@y~>XQ?Z(Wa5CJX~K`#SvW@*K?o`Z0fz|4a_>i5pwqGko8g2B5wWzku~z6TSZL6KN*jx$gYAI{VV6AQD`1sOMuYPnr4HEVvW7P(4A<~KaVlKp2@?-Wv%s5r=n4p$@xEFHEoJ`kL~mm)+bS){5BoHbRP)ggC$dNEl?F)<DZY@RVl8PpXi!mJ7^sym_5y4XFIh4t1$B)gE2lH&Xc<EXyyeH&ZHecFSz6aUSu**Y_ij(-Z6z7lBCv>?zd7f`vRW;CQuTd_lA12aY3rUN6ohCmHxLF&k)VIKSsG^R_qfGii)v!pUEPdyLFmYYmz91Eu{Z1RREJ)bi_}c2dgo$WVzVIxyN1$<%)rWY=`&ANl^}h&mkn3Svk&BXfr9(pp3^bEO+MrUq2#N+*ie~WH5sbgnm&e+0$ps>{r@<YfnjjdX|lL(T28Q)X|-*XGQf)*PQ-5A0%_q$NOl;SjrPhZwX#htoxW+yvlfqLGgZ5L<GZC8ug4@ua$TF#@}x#pQD?|Dr~?K8f>yTB~<=#qAxDa!>8)Oc=QO*vd*83ujjG&X#J9Ua@e1mSW$n(g8e=cX|&@buARCU_RM|XDlE&c{UIjXbIOE%+ZSlYj3|2T>MDAFD%M&78kbS_d`QXz`Y{gfrHqpGu8Oe#5x|Jjro!ZdD94c-|LzK2TuV!sWwwHNPie-pHjB2u-PqkWF&EFC#3=~SI{hFc6}ZrnPAe7HJ+g6YDVM!rZf2?OYTUbVZQr#pm5$HFV`>*!24m+&SCOXW+ow$%(E}6I=y!%Sr1mt(2S{c>+*~Ruj~PZdP-nXPgJ=5PWy+)=`h?NiSAa*zgGmD-{X9s69ly8317e)+1?%9}BW-P^nCy^zx!nDGy;PKh;L4VikWj$+SrT*p^*i!3U{5?x$P5UM-DsIcGsw5F9D+N*{|yxXXo_;Z7`2X@g5$F#x?2;CjzqaHyFi)Qm6{-GL2bSo6t%37f-VhrolUH;|5#haR`#wBJRBi-;kRF=;lax1nz^yaM%lYnZHzT<6;BrfS~<Elr@bsg#E;H@=bzMk3A3Iv<v+a0KS3wk=XdyY#U2+@)J)m3`MaiS*(}-^4Ht3=#`3eh#OVJkLh|o<oAM|8JTFhynEfh<Z3&M!Z8no4wV)s@_F(j!?;<?1S4E&l^S8ORuK?`CR<Ee+Q8KpJN~p}wMLDn2)lVS%3H}!i#r=b~cQta45*qe)f?8V2^9o%TcEfYm?TDn<fDntD!|P7ziTYSL>yV^RV}Ms99+Tx<<T=9Wpq=y&n{PRLA&EsC<GW=x<e)inUCJ?X<+{<n&Sv?5(8#7(FdeA4@)$}s_RjO4>q<=|t3#&kSpu77jBX%ho*P6J!&j<lzD2+7xp1>Y(5H8gF%$XuHquTN5N5Z&<|^!-+Gp#<_M;V%vG(V%Ch;e(D~j<^#i>{w^BNp(a7PyeHFWwM7n{S4=)g&2tcOs)wcKrxrLQqcVgR0d<N2LFq*1Nat7J-|A&4$3K}@PSLS(vBz#s|(g1}^pc3i|7sSbFlM$@#NOg-1Q-%Dk#35;mCHE59eEKiYtrpK$a1;oUR&5oVqkmIdpu_O+HDA`b(4{X1!zzNoFTCl#zQqL|YaqQqp+;C}8CNG6@3S~PHpD2Yccg|up)<@BUs|WE_F)16gul(q+x^8<Gw6<{RnBWXkD05~Vn(ZZ-6}Q8UWvKk+0nafjl6=<8)09jTh>{DKYq5z#>g0B3qWL!2aO&I4v4xZ3yXm()`95&@Bt7K=6jvbF?$Asu6X`;}iPxSTb$OG#+88*6T|HHjJ8l2XLGa9zSe_E46dku@Tb~bw`9_03ISr>ZGhgbA-f`U$YWe;xzl|;dQos*AOR5pQ8pMFIIm)i;U3F>6(f$Uc2luacBsoAbUHTt^3y_34D;OY|6`>_FB-tG$r^)9bm4T!o+$CQr#fJOe;v-$Xd3S<}Qj^-MbfrPu`hGECk9@uPlW|FzkX0_Mj_em*gh(n<p`k?QN)Yq7XAGBGK<sr0ALFqLb<mo5d0vV{wIIrJu4`Sb#l5f^W4>rcVrplxH!B%cubCc-&l;YJqiJGiD`0do!3sK3)2IVsHWFw!l3|X8mCHDim3fN6A{{b8U;Np}criu8WrH1hi?%a^7&mnd5#3yE&SBzD*Yh&2)(PNXV<8>wDN!+d5gV-nh6JTRpPMN4LQ$_WItO@W_@ZRlIQjjlo0k7fo>CIC&k0LRwe3)8NbaFic|a%*0RZZKP&iSE%+i8^1R0}9Trw=R*+9C`?5fa0M_}V0<19CK%`3ICf(wge(n2qRmn)1^uVe$MIwOQ3Gldz^1#MGGav)vbgb4=NY-dn05X5fJ-hASTU7eG@=}+4B+6ZD!8}D!u_DdSiVM{8D$~zg`krPZ|xUXsmaJs=p1tD<_@33s@lF;QK{LA?Z%o^i(rdY_w<w7P%R|I6Wk~Nb#odDKM*$iq1yqycA`p(5m>?rB76R5)2ffB{k!C^7HEYMZr9Qm4x7A<iFF<1*7?!)~@YbZea!J}s`g>~^uX~BQ3004=A+a)@QaXD$C3xJfYDlfEhc!z!b8`W4x$2^NUDi%-sFO!NxP0<)Go@PmOMAlW@P=~KqU2fUlCH4l{z#KhOdd2Vp@pNQ(!%G3*idWyQyx`MfhZG~o1jJONM1!Cb+|r1dgeoCr@hi6gO^_EELmOrIKL*tn*i|)hn$^F+K!6ry$Z-c~m?DetXpm-jqat-jlR6n;+gcimeSQAY2r5H9aVCl#Y9N4NHMk}VyWzpG?<<{%HH_RV^=e4gfKqPa#uv2|Ij_}TP!F)3G|)?&-OV|#d7P7mTzl)FoVh@W!E?=p-3{W;^KSrUkc75n6FyI0#DtOvx;d&hqN^)CNSI)lQmF`vcmF*fOYG3?J-O;m5tSCek2_iUG8F&$nGF^Sv>K%x=#;dws=6<TkD~B@%StxJy3U6zC;OZf-y{Y}J?9baQbC}bT&>fwTbQN9O#iSE8Rx!W{KxD*(+Q1L3JEVY-EMT-urutDT^Y%``rl_CE^V&A46HOz6<jDda-`bltiZl~U?uWq?o7m|)}X5M{}jQ`mMJB{@lfjYml(q_F4JrT>Ez8A5Y}{V>C6;7l#7<p&q@IeU-LX9AQDh;@k#`iN7GPi6Z3VJA02?m@NmcwdqbZ4GN`t&Y+6BIm-kR(DOltxez5B=f=(4)-2U6B8O4T3{!k5tYq@tn(5xy}yO?l`2IPM)W0>SKF}&^8awBOg7B|!Uf`&gVyc+Xwe<GTi-SUY0?Xnq-+1_1*Y5G>}ELM=9!^`&r&H7P%(VEzXO7lV(bCLGKy+!xwWX~d01gw?d#fsGq=&sz%ln_nbv%zxnRJCZpkkKZUu`}V4O(Fm|cRV+BE9`<iCmX#*j}r7s;^Y32jX0~Cr$F}OHD|-l&M~T{qp;|Cnn8C0jAr2XE$35XVK`K+>gB5Z091(4GkU(bP~yY(PMK|W#!!$fhK|W6OGBssvD`(<KeRjKYh2xhf@kHof`aZ&a_iMjqX?}>3=xEX585%mdKKb|H-|v|B{vZD#*Y=2)%44ivGd)+#xg2eKkK{IG;{|XbsCVh`yjG*S)e*s1>Y5h&_6iuuU#m}dz(X$g7FzRbWuue(mVdCSZgUBiY;^PS6})(g>v#e-orJt4`H@-_ZC_hAwU<A&@0%!x+u<cl8+`<PZI(vh_fnzk@j$1SgV;mtxnZILd!LxCNNq%wQM<|CX!0TWl$J5yy#g4z=aJ$<>O8iI!-6Vm@E^z$>)g0F2f6#u%UOs#%tQ+v4lF`$&#g$OR!yF<=iD+pf1o!iGTLL2ZQl4yM6nME+|zMC~8O)0$x>$iwg5?8ezv=$*)kt>trL=Rb^d@%N|#y6UC6Xs$lb0hf~ly>5cF~CpMscTvq9^i$)C6_*0>LuO!HV1XIcT&o>Zx@2M&(E3xZhT2+-bq&H#~6H|vSUszEPXSEE)K!HyrONDAfYphir7h?QJ@U>*9+rX<qkTLQ|UU)cEB8S(ZT^%ntT*OO9Or3!;hI~UD8Qxh=9uZX-0mlIj{<36QC@sX{P)a`TinxM2oy=83u0^4y@e%-_asafU3)bkTnYM~OAe#~LrY65Jl5HHz{b-a=8+R4umfVxnL<9jvRaIP)eIDoV4DnEq@KFQQc}6*B1SDcuI1-y2aB9c>LGF+m?FiGCA8C6yM}>-TeAC4PL~8FSIcETJh;5lh$oZuyu7+`$oULzfquersxmLHDu85?c4};wWU6pj5Q)_g&w5i7|SE`}}&av=^wT!OMByY3V=Od2DVb;1fPQ%xoQii|eZD2wH{~dhLsMd`PpIIx5AgINIk<NYNE(CwMj+3SnwkD}RZYFEEk<`mrTW|8UA{aiY&B-Yvi3<Y;upj2;VR1X{&+ElC;f^hc)jVXK5pMFrkm`aBm25TGEwwebB<=S!J*INHjnX0=l6qWMH8(a9W_*0zkxOut{2^ad`xFvIV^#g$hWAVFuc~Zc=CRHIx3P%aPo}l+)7*X@^76&xwmV~di(kfw9w14Wifa{e+#Nv7Y{&t|+hG$Qdd&Oc9|%$V4s2f~V^`Qb;<D=Y6lA7=lEBQwSVq-t(sI*PX=G5llGn6J8*0mr!7~3iMy8(yNEsTGdp<b_^&(FEw~YK=RM$;PuOWG77ROFEJ`>W#bA>u{5bEZlV?XbPqvZn}Gl(#f=dmV@B|ZLP<BdzQmBtpLiE?hng4xZ=!<&6;UD0T!%M6f)zWvc#b^QemR6$eshsIAS3F82u;y4PO1z8qJCj12iM3jW2+9~S>A+Zw953iBta~C`vx*<iAIe)M0#Ds1pr2c0z_Of5teafp;o5NkiB0}_h!qSZsGQ`WSc`($lBd<OBSt1iVG7mAeByt&6F4H%!*_BI}E|u`>l>IM6i6M83SI7Vu)ENQns%S0RlbXc%>NNz*boyfPJ5?CmkRbf5!rnrT4w7%|aRC71!VxDhZrIPNEN;j`SA{5UxFv}j>P_v)K>cmS65~o{pN-3Adm1;EDbnJC^blvsY#Or-q$vXfYoVAdWdQAgF#1Tm*%A7UL;)@EVGNf0UZyI1dm-agEQ9?A$#Mh*>;Nc{nQ|&;d#bDjoI(Dq`vmtF(~;qnT=YFUVAtIty6r>{6&P4g`&Zl<u*Cbl&tDWo^cTw#v8wYcnw*tU5u&xkKmAsp$U=h?%>@7reA^t&6>C%*ZcF}&!rY;YFj?AeXF8X39lGN&wK+IxUK*+OC(Xn~z}U`i<S9^3bTEtA<g$>u9T+0J`a!10yQ&1JAjq*LVEP1AsQsf6Qpbt?DG*7(g--MH2`uERGeKNUf6|raXEnZSPmn8J`V|^gCN!k6_YEx+3vy`sj_+3dqHSXX0r~f_T@WK2Dm!rP$j$-qW8$n}N_QVi2#5qClJBJ)sAVs5?#)k=Ku}=Op~P%$vDx6Hj-XYqKJRsLkx)y`uKqjsCo{OOf}z#x=w0xXQl?VE(48SrMOBfRCbA~d&_k8#+hslHxI;ZAdd<vgE%UI>HIX7qz%h6L`fKRXW`%2p8*+5^I$tSybQl@K$4u*;*+XctYd}$d<OjTq^gvg2{|71S)*hQ>HR~J_|4N#aez9PfGS>L?;mWW9*4WGQVshjGp%e^5j<{dVl#Z})9}QfoBb)cCBVV~QyAq!KD*G%PB%9>t%AXvx*}$7qsO39wkt&DjH$41J3VBgnddF#=y|oyDk6gl?Wdv~nL%M$Dz*qez23hMQvUQ<@Ra<jwwU1j!eL)(cwJffEOwfMRFVFZE3HVgR2iDr;(x|*qd)$s<)L=u0RMdX%0VQghugN0T&r69AwcmkS&^vOV23NW91VC-qo|2~BOO~6u$nPn2s3kESU0NlY%Kz|s`S6nk1xbQHy4Rl{kq^GW0v5f<s-d{68n#@u7U%((4bBjYeyLi~YC15#a43T?5{KSM7+NtwV00Na!)DY0Fr*BsNbeASTsH@@Jl_o|)<JuTe4#_A8LTCosgcL^QMwJy0BB9iam^kagaQMF<B(TUbxreYb`&}f=^|n_y&~}D9|xi*L(}?=123nUue(bg<dEj`(yB3p0p(=G(G~lzmB9a_yo9QiXNc6=)lwc%g1Z%U!J8e~05Me~o()87`o?$Lxf4y_0{kv0(Id_!2<S=pvoZ^;bGnZl-1MN%_G=&D24)uuMVe_TUf<b^C_R*<-z$y%?jO?fhlCc3ww9DYErUidj!JN<0Vq|`PkdSE1HA*;BllxvADHzF)8g6r4%@a<uXiPda`e=U^o=Dhj4pe$oD;ql?$?VMs7vPkirDU$7`e3>b?s97i;k>gN2(7vHRCWtsfSx>7VjBXquvXoi**E<w)d9iNwGL;8y3mA1KKDwijJMzvEGwS)O5+~R_2dpDV>v3-9~<<2BZ+fN~@c4c96TiRDGhBjI|9{!H8ubhF_mUR%k58su3&|e0Tl(*T8G$E-Bz=ITXAhBS2;E(HPS@6VJNLUxp!WaPiCvW7VP?f8ZBOobstSsT7>ehRvVa=`FNm5A(8qR4E`(&Ts6*?0E=$0^)n%rCaAp;wc%bRiH?jZSTv$d0u7S_(jw7GP;Rb8t<-SH)2EO;{2E^<j9~Tg5Fz9Ma*4H>GvMQ557|TZrL3qdXLJtE!u3lXde3gBXQbkDVZ**o9m0K$z_o0sE{R}scf4Eg~CrukJS)ViCfm!Vm4lmtlZ?bUBG<MH({qQrbTLQ9K}u-sY-@bV3h0)pRUrtQcGjY{E&%6>Ba*>mN5Kwf3Z_NO7+}VW(JinuccYu6Jg(>>zQTs9Q1;><<uwXzH2)UKEJa)&DdU|H1C@qqKwPy`8@s1%cJ3FCB{VIX+*3yD}NndoOD_%`1jbr+7Q*$Q}ZV+#}mo-TDKhQG#iCWQNn?x(NCEQ;TQ4N*d(U&YiPj!rk|4-W9`NvWCNCK!*sqEp%)3SOX+q0hDXeo+~hDW%-44XWt~OJASGTWqeA2l<|Zf!d3Pz96i^_Cm4P-!v^<j4i!N+K8*<r>rvZdZUb4P=#a)WEX>y1bT-5?9!uTUaz|<6VEQ+G`9*F`H8Z$YN?A15<=pEjQsHN~mwl-O&`ayln!wifJUz6iZePdJQFr<_+C7B{aGAR0*vMt-DD9&*mgiQhx0ulnR_dSR`R#5Z!c(Q8tB8Dex+0>Gb%c<;2G13k@bE}j)wYk~JNm|Dz5eTh3y3DCmE9XF>*;Y`j2NBByqG|q}#%fV8*N?9Z#G`wySZc~Qc%`hB)f%-Z%j0>TZ(oUn4jAk}LTeL}Mxliv6_4i8$lB;?qstoA-9VvMyVkbmL|RgdLS-8$2eR6&S*B7oRhIH75rIG-k*70iDIP>p87TxLReEmYL@sQERmoqeR&wPqK`hBy=ek_yGVO;EpjJT^=4e<OIA~F?8n8~)=)iTW-7TOkhSFNYu$H;6E#r{VAJXQ>u&tM8y1z@>fTyH^-~2|nZKI(kEd)*AbJy^5bnb4xu3B5x;xzarkt|D*!n}%M`*sW15{A|9e%7NYk6v!$VY!z_^<>4;vDu7#T5ztAmVGX(wLGxA94u6_I&!s-)oKInYFX-PK~=S!ts=|naJ4+1j)xT|=%4`!^zACCk`}{a07_{|HX9wR1#62!#n+IZku{~LqLEW4)b@cEtW|@}8f~&wn@9vI0fb@SpU-BYdaY0a3#prst*@B{#6yRw?U_v_QASBvgF&1~QXv~hJRs_lTpiift}KzZBWFUyR2mWDOpr?Mbh=Dh%|;C+yPUw-1046Ij<&XZi)DF4Iw&cUWiheqHmz>mYVC%I5+On?OMTO&WhU$5t{`gUS{sBsD}<MN;a;g%);6Vb=)<+FU9U-N(@da>@z6yqCAzk5-K{LGVOBHIG7yGU5yz-?SZ&j>^|~_mN$rLta07jv_O+ks7asO~QkO?j&I6mF0~R54I5>KP!#$mLKncuV7_{Mvz){PQyS1H}Zr|#;P^Zs$Wye%k!`4I>ziXSQS0kcS%PQ8Ehjo%+EOqrBUpj?tN(j)Zjd(gBMxq@>CSeerPD%&V0RSTvK&N)Bs(?u26BK4yPTa%0hx4FVCron<=`b!8#fKBtFa<sVh@?h!<UAZ86s!hdIOvR!zaw?%^s&Q#Pv1()&XW;905ibKN{0c;J%7e0;iNA+dPj!uEh&6&MjGMA=hT~{W^SSgj?2dg6Xu`rJ=ro!I-M@Fw^M$zeewnlnvdtlaK`@WGSYSVp!YZR=<^?>Qobl>WN-N7J0`m3VMquja|v*Hl;CW5NFxw>`-^b$vScY^oK*Uolp~~c&ZiMV%5<N~_wN+O`QPxTH|?I7Oux_~E`0PkjK9)n{C;rmY<}_|l<yF-+)QKW<pPk8jthv04wER<?$nveD8Juh=l1yGLn!5YPWk`IozUmxH{WdTZl`p<|BKU~^V?+HH4w<KF#u!YgF|A&nf~6*%>F2xJ}HgNlfF42H@ic3$Q!?zJ{c*T9pyr&5JpO2j7=eLf9&ZG<xh-1_%<6u1sIFvM4Otq(niPVxU#!6ql6?7w+ZEYJdN8=+BGA_KSq@8gIQOr8K=|zeGxB>YNRS}(}b`tR*M?7WdkZkC@AVBusaMJ%uk9gUrH$l`P)P^YIw!?x}&#1Aw)?jQV{x(koee05PB)JnC@^tI37QOJ&p(GLXA*AW4my%*dWEpNR;ns2s9_$7A!*Ki_a<_AP~CG30y_WV~VmVlK?@6_o<uHy%vi-@B+qU6$6IVfRWgM#pqg5;+`I%Px|J+#|&wtk>PiY()mTEJz2(Qr`+$byT9Rl^4nwl=qWmqc0ZkTy1Rr;C5-RE_hP?frtICa<9pw*u}D8o$Wrp_$PQ;yZtp00E=J?G)A{dDqx)kN^h;L#XzXw44|{%`-t?WF&V6q<<&+yKWoOu-@68!oGKCRB$jx0MTKeL1OWAQokDa2kvt#UU%91jbPbK7klE0lc<d>bv)SJJXvP<dhFaJR|Md~#Ae?RW#ckfs-@|Mi+wEN8|DQ#xT?B3Ha@_F^aQGf{NQC*03vhuK7D<AMNBJ;tySX?Ny=9DiW{9<h=WU{IT-9_uTw26x<>u!wJLML2^l?{SEp@o6r-umGR@xkc-l`kx0@ZdIgH%5E3HV%Kz@uFf)>Hj|KiYwz<tNFjz9VMj`cY_W4Tm&CFNPK*d*pwKNAtgXcz+L-(ox0QP6X~O3Z9_zMot#gneOLo1oyiY&UsMf#d!5zlmj@NX^MJKlQKv;YkH))V0pQ|vsw3A`m*jE2n33UdC3o|7vFY47qV>E?k8@2H_L`)yJt{-06pc{Ii4*&#nliPD64El66^n_0T_u;nJ|(H@G9xHJ)>^>~4c=d8*vqVh_xN?jg)?51kTbYF=jSlz7HCg$2F4ny>>XFt$ZZW}Tm~bga^iBrM5S%pm5|Dss9>3vt6?bCf$S<-lIsFp(Y1_IF9*Vlk*$etHaWY!NP91n)~0+_<K1988aKn=-Ebj0OLo@u!-r)?7oaFtLMf|C*%M4^|1pt6V*F`drq<rrOm!xbij$59!&F=_kkLp1k!!PcsQsW&MxW10hvOO;(b0i%Rw)9o*GawA+tc;6qrfHmXvu`w2D;!}U`**in-Os$`?iCC%P!VO$JL9QJ7K3?kvdCKAA`QTz#w71<%E^f)q{lQqE?fsvs|kq?Nu`jH)CX}n-d$6OTXx@hJZ|$k#3=zS1mP;#kF=sM7si4R9dBqM4lCe^7*C1_w(JRfcV&5;M;!Bv1=#UVKSuAsHUhsUB*SdP+=+JJJsb>)~YP4lCTdY&_@L|&Mr(K)uCf{%sk!3#Ay`rUhnE-opf1twIw)MTnxkPDFnh~Rv3n17)C+_2ZpiK5}ZYWTqu;tO5+W^FC=t(Yo<xFk$Dv#l*ls~)0-GWN0^x;%#4`{F(0`(Je(5VZZXh<hOSSTEJlyrZeqJ^<{CV(qh?YXR!FG#jgMb~(Wi#SXX5#PUrYkclNNxu$%KU;oTh(xV5DRcdEUbTgc1;y?`_Hp&hhrx0iWZj^cZ?28UX+x5fCJkKmZ&X56EQla5Nmwk|-hU0|bJJQHsxmh_N~>E(KE%i@*#diZElyfEWx2&;$VQ2<Q!uB^Wsg@b#MQN&Y9oSCI}3!rI<q0j){m@P_td+vY9{Wz><2?S*jyz(JUpdQYlMngrYb|6k9*Bvh7>@RRdq`i`!|l~e$#F2+LKI;}xA?(lnQ7+b&%V`L4zZU=^oejdBHL-54<H}pLHKP^7h^9DMNquCJ|7;Z4Ru_nEDXwfK6PH6LUV_t$TPc&+#lW<DTF#?1TZkwH@1_NB5%E90}!95t7ArRR833E1!+)m=?-dG~DO!ogIIL?-0ook#oiB_KIdICJ<z>v&REh9ElTR|NFWV89rVh>|A6(U9gUQulJ@z~aj+|pA=gov7GfOD@?<+%hOb*8eaC7U)i&6NG!G5l3M2|g|(Med*&D}`JuQp0ffdR{=DP;36SxmMzDjwugN^X?K;7l(aZ2WBZ%Y>VUU3K`dr50v9d4^k-Vmj1`+kh?Ysj;2zjD8QB2w;JG`T#j0vy-&?Z2>ljJCgTEcQg;5An!4JkTdQn<%b!LF>nL2xyGoP-Aq6lgnZ>{Yc%r2uqo{*7mE62%FTs4-Mt8dfE}D;q35PI}sMJcd*Z^ozIGV>)wVl~eKSi52NTZQLO!g8B&vQB9n|A%ATK~O;60~!wh?xR6xef~x*JGWhtAA>Qa|p?R^*3l@Ea0-BrQWDl=P2Q7Ws};<@+a89F*#mEZDsZOxK46(12<Uq$lM)R9S{>}I$c60R25iTdi<q}bf{xY2N44#81>M0>Al87HJkXUn;;9;n4udf9m9)IS^24&#zO9|*7BS35taBUd?Zd}p+9^Dk|;0<;t{waX&fCD5@I2cjC{)c^KYPSvW003;st?$4MK&a$dwFnK;i|K{3$h1u>FT)gi_NEA6JnFfWYk;SXQ;4BFK~r?nR~EU>0lRaKI&5&RwG<T_%UG3b^DV+!9!hFvcmVzq>FhrAmeaEv-DnfQSKo-?YMX3)tuYNm)%4kt}0hV!~L{d?DtC@i)CRnio7PtCC}p6*B(tk@CY=-rF&(&x>e9bj3d5?+DB#)2V`ZZGP2V5S|3%s9|cSa)&2%9=#W|9D8ML2ojO^8q?d1h|NTTr8FP@#zw$kY-yh7op!If!Jc|$29i%f!^GxN;rW_=ugUUv(t(}Z6~^u4kH3qrT|snNl_DxnpSh(q0#wXSw~u5Iss~r})D2dxHjFVMa!--$dP=_M8&F<(WBt$Tm8glW|1i6r>1G+A+n1PkUgJd0w*xR5U9Dtk<w_7~M1Rk<wu=$qoEoT8YxR<;HG9T$q)`6-SM+n4=tAf-)X}wIc#&<Bd;W%q5tOClWIhFe9K+W%MxQ=gKZZpcG>Sog_?;(3#R}R%8Ty}%=Q%cvYRr*RA;KYs%t+%EpY{xa5@H4IXulOBxW5N}r!})eu{|PZM2woN;d8Ib0mRYztCyC=wd@mP+0B8Q#WiMc632ygRdu>~W^ykdR_C)ekSuL{$x8fb5woBdKM}%)Wz|GFO|kl@75Fl^w09}rsWg{VW3R3eN%PJiq3eNbTghcjVj`(gT$Bj}7eW-AMWBrgqV<AG2MckV7PeXeK^5e)G1L#A9K-|lh<GhXbEyZ!b6!D}#yn%38DfIk3lw=pII&+Pv7)=?N}@~XEFD};N-q2m|6gmX&^BVjZNz0i4UNLlKcmwv@2GFh^9D~d@4B{7c-2CT)Lhn|m#-pZ){_(;eQ+^dB~r)5Db}IN@UXgMjK-?z%BUc#M0f(e;#oiGk2}0Piu6dcTqrO?!QJ5WX^i!?B_Ym;V)EiQz!BTBbR6h;jyVx2fZeSXnZlwh$uvGpD^I<N57-x5ZRE`syv@YzoDxV7^Ne3tY=@Q9rm!&6Q)g1on(JN`S!j@YHN78(zbgd?a=~EBZ$41kkZeXknD^Z%mBKn`o6~#}u@2fMybs{=Tp^^S@b6hJEZ1gam!;r@?4m$I-qo(YE@ZDG$(wPtPgma(*ybz-$F`~k!SPu(d0`3oCnG)lcmF$j)q&&Lvmk7GtD}+7-o>0O0JeLoL?OY?ULir+X@lj);?vv<u<<7JJ;j)AAX3*6LYK9U=BES#YAv`x+wHnzL8AnR?Oo;aEY#X0r6EM4znL6Hv_nelbVvGqR;d{!M&n!+jW7?wyAZ^m)F$y(mp39d<}}>L^{9@PZQX0TL>;HFkS+=cHPa;EqC*_m<}$x#f9F|B=?Q4S5I|$rW!c9UcyeH?kXl?w#}`N4gn<AwI8?h{OMAG)tN3oQ;gc8;PoStb_=<r5GyzKu-*;K{$((Yxf{3VG5pKGm7Nc2!?=Yaj#pGSAJ_k$#ef5U1Rnx~WRVvAIK&Oysd>Qb!(86|8qj9Ac1_==&F-3V)2qrAAAgpDiY!Q!8BJ=oJwj0cDhZm1C8VOm66iF6x1jpk&0Xm}by*E$Ve`H$X#KNN40C8(yQ}kUz{U;PVL$^NGP@6@0s{meqaZppCK_Tr<0crBaHO{xckh=I9z`6Cpv0<PE8F2yw^~0#8aiba1KG987qY|zO4b&O!;Y$3-gM|)-u*Z5fFVcOOTBn6Ua_1QMQ*0MNM!$Td1hMb!6)x(&+N8xL?|>a8tNhN8pK}HH*H~Q<>7m7IYSM|?Tzz20!WTpg6yZm{p)~S(JKJJo#)T$X&czav0yp;>l_t0ufp*@`xywme*cr=7mmzo^?79g1<N7HH+Zu(SxP}EFx_C#6wM@URM=>-H6Vo736c3Mu@VwJa0lvB6D{GIuy6g08)#)i{UdiZAn~vp)NwdpGW5=cUbor;SZoMzryBRPi3PB~@T1en#8B+P|oT8E($YV$hD1W4bdb|A1h-;k|kKKHtO4ElN8cm67V!TNPnQ?c)S6a~>>6>(3QY6P6Aq4*54?RA`v+<1MSS}=ZbAOx)R7IuG2_?V%L}|K;0V#W941c{dYwDyz<VU#&tThl(dO)L<W;*YbJ0o)B{^<I5LAPXSgp44MM^wE!J1Rh<q<WgV#T7^%5iXTzo?v*2vJQ{WZbTv&H>J%e-W0ZqGUxr{vtbpfk=Is*0nL;{_j0UPnQ2Glec{*k|4#*5*}kgAe}7eOGD%9#?QrHB>mUIs4(kc*wJ?)02s3YFFH*#kt?U-Z9CKT_=rd(vFuedXRO&Rst*v=KPIQJjJVAlanp5yv%3*Yqz{Za;&*<56#+m>{=Vsi2;B-vq26t_I<`qg}ps*xd9!4v%kzcGOWx+<n0~b6EDGp^%6tReF0lf8E7ir(loP9MKV_LlWbZ*9|c+Q}IUj_}^4*tGq49X{O+O}{bgAENEPCofwj?QRSG0VaRGp@y8!q9<82w$fMdkkhw_(w>dGgNuOe}OZk%sr;GoCO(Zi5FPZ{0X0p3c5H551|A5)z7&};CM*3zR-Q-rsm|H5d%7zfc0jMm2~orM~6n_De&vEThfdxn(tVCt8mY#xf-zh0QE}|T<|emeN!1HyR$jP5P=4H^1<7kJ+uzc#SBP`0P%2vU%)k$M3XSnxF!?60T2&GL)4a_Bg!@&z>B`a8(t?x!wp5QxNthPBJ-jm+-EVJ_)eW%H5AAZ0c#r&Sdt$KWqO9X4{RiigZTg+_)arR%957ZY+=F!kHk=r-FK3ZNn)H9I#qfhhGV0VdT5Tzgb*y+vefyzX^%Ba$*%mmiAuoRnXFNY49GwJHCGcKL+vPQAxcq)5S{}Y&)(3$sBK^<HyQ?`E2f8K=i)WI?s8a{EHJqcdgW9eMOp-0muD~qnQQ{TMfn~CB-W5g&j`p0w4g!bD8#^w7w#2_w1rmc)!mjx?~ApN`S<mp{hCi~HSEtr7s3<w<AKKrLG{(kn@2h9xHoPiKc%4$l81`!qNGOiFVMAPi@h-wV>{!Tp#gaat4ROO)kinc%Z<whQ7X!al>9r(g&x71!5=I&Sr9df6P<%zRcjHW{hq<#(Mtb_zvsmZE0m;r;|FtChFAbp4jF{`ioAe3Q==nILMl9U?1R9UbY{TNP*~_qkC2b$IG$2$vUGZKCerk?dfCf|$x6e50y|62s1XHzS)4cwz%61xJm{(mXR}HR4yIv>tzcs;Ra(KaQ@>4lGT&C1$S-d3-6Xul*}j{D<P=$D`y-vh4vrAoh<fH_1*&)S%B+ba6-`_9{LD!JnHAG&Tyt?^inR{E`CNcMD+T-_u!%C`A74Q~7vdr*^l^Fv2>(^q1jj{s-)56<A(BR{Q!En!3G-0^*d>^nes4Qj6z9I6W6iS+p_p@w0hi`C)jUxRb%sPQ`x)NCXHG|%C$`*AdLnA@Na5+LN_Tz~i!J1FQyyN}7NgEs#q3&RKpz>+GHnxV&>x0Z*vJWjg6cg1H#P=HkxC#2JA(1vz7(A#kJ}QkZ~Wl12wc7~hq9x9z2Iz^U?|nZlgyMVGH18NbAi{TfE(ipse{ph3;R+uXh%O&xi7u?FsFb-7UKj6u*c2@2}^(2CI_<`KZv7}>!YA$Ik#OX`-qaFlQdlvg4LIX&{unQ)BWShU&7b=g9Jzyg>YO_S(QNLh-oyv0QXS5&z;U%G)hg_?nDmZdkG1|M?=wBlhne^+zL(quP5M~$TpzKoH)T&0|?i2-X#MhUd&T1oGcC+9C#&UNRaQFrBjy*fS?_3C)7S?T*rrrKwMrR26_}q_=*ozf~zr*LsVS!!I1}XX*bSt<U*){=o(Z?KEC2&nf?3gL_oQ+8_{mG7n=!;ikYZjp&}}Fcgs*;kmf<~@5fDj^$u(34|lThO(o2#;!S}T%Fb|368u|Fu*3IKJl20N$b+5h;L=ORH+`K4p3ye9bdw%v%~aoGO8zXPwh}DLk$Hq+gff%~Q{6H_1Zv48cL?lt8ZjOLp@KE!F%CS$SBmM#IU|imIF|r3V>F|OZqKAmSUwT40Yj`|CYF)l3im3FD^|G4^Fy@}Yo9^(I1m-rLW!&DYl%(a1+cYiGC=>b9Ca(ruaMYneQt8=r)@*PNw$_0gL}ND&BS1}6ba=!;ylrAQm5KcyM*ha9__vSi(;;LoNJI^7UW5arX%Tw(PZdNvQ<mCOu!i#&!z?>ov;T)R2ioJ40DSO*ueprjW>C)^;2gU!7YoThv8Xsi0z&^+`$PSTmeq+qy|T@s4+XkE~WrrBQ=IKh9sD{t%c#`F+D88T)Y|c%B=80mw96;5Kedaz&}_TO(-0i_z{stpmEKD+yb)gL^IfT&jsV`&_YV4&6b8Vi<T^6tHvi8{wWO$gTGdxK^&;8T5Z??qB8J=)rN@uv8?F<vH5|~-l9<)i+@{`&HIjcV@5aUbp>tG_f>~ujy*)GYZg)i6#Zm!{jeEvG--9lh$50;uYj$o)*zr|w@FAX`lFUlL8u&4EcqltLGa*9BAAEZizhPrNYoqjp7_g^B#qul%I2R=ze4Lt^sN-?hmi4$vKE!b3PpLJW@)DK9%&mr*b+)@a5*V=6(mJc!pd89Za(@Oz6DvWG9Yj;sVEvQ23?BfD6+b`Rue=J5NFZn`E32uoKdJ@CgvR)9uTV*0bX^~dIvVV48iLZ-8xDeJ*OFjr_b!u4cI&F#b4y91Mb4=a5@Q~4B<HEz*49HCx)MNtSr1%t<!2jO>q>!p=`sr1SZOBaDZ?Ijkc74LsU}(EiDbELjR<_V+)G1P10oO5z3{A#fWGD<#ivdAI4y#0Mjc05szN(0Br*fy@9I~{<l?hd<^g&yy+&_A$AzU^y-|NcEFPwoTnc5M7G{!V+H(0-&2G6VaFexy+gaNMYeStZl`6IK8r!^K3YHwVO+<H$>Hm<%zet=71%y@7f1Md40QZZ_j**9*^YnO3=Qv&4SE1+;SE)J?_dx9yZ4b}rJ!#P!&FsLv`mJ;dO3-C=GNcw0D5wLF9dT5WTgg>xtJ;)X>1pPMdvA)jZqMok3&y_DRN=&w&MVfTVu8Wk4h?%F((#4*zp!CwDmZV#?Wlxd!Hs%Z=A<hjq+uwPhky6!o$>Y39diV|E)k}>a8tNLI_ORs9@%j(oRRb9xs}HRqi0aC{FU@^iB00x&e?N-FDEo4$h?CQeyDd>`)EnaUt9Lyn9d1uT`Z|KQE;1GQ?!9Bxm0Pn<PRK&3xJ~vSbPcY2z7HoaaSeunuCh@WL&bVBTFiKKi9x_5e%TIO%CUifoG*Scc5;g781umB|s+8#w13cclaV2&Ice-UtABkmu0s;(RnRl`6I+1K2!DIFGiEf~E@eN_!&0_0t`?sTw^>T`lBzpwVFOiw~_ddw#6glCs;`#w+rmfiM@4qopDM2(-`SbtnZ>@C20{?TcwU`sW^!8~ng#9hzpT1?}>TCI<tsGj|oTjtHXi)U4Ebm@7hI4)|2MH?*1>YZNTvgpOz;Erdr$LHFV&h$X%tb2o(=Q_80DBPF-;A&9MOVvHr*4ttl;C|X^;t@ndGwZ<f48Po^?)W*Uc2yuI&Phj=~TL_Ys%_cf*aHHGhH|o$&6w~ZcGT3v$VB57V#pZV13x)5R`G1Joz3F|a7%hcvqQxON(OGsn+#XH?9mH?|9@^E&*jZi+j+ef+bJO)hD-tU;R|R{lR}ne7qA^@7UH~qg+L_tDq~C>CA~^2W8hicS;Gn-ZP`dDga)~f6S-`j{MObj2?cvtnq=sf8=YDep=1ro0h8ShuuHAt?FCtL3=6cVPd%MqYzwJKf;fFe{3;?0JWPnSh27sc2jOMOPOhu0+hjosWw~eP-mqgtdxbL;TPetbDlaYqX;5&=*Favhw-U@m&Uf`C3rlL{A&;jDD6T^JpL&TH&Dd6}#n3+SJUr7M?7RC`UFHbh&L0Ln(7Q_R@LPys9bitYJhuJtly9Onr_NC3IX`Whu$~Xm#mW;kQqGGle8+d}YLbl^Y%zrakq|!(q^*GAm!YKESwZG)7Jm$D*)u4J4DK|&IWY&~G%2b47rsh^v)M&DSRy>G!tHl|$Vxf<l-<){5x(OSj2vG8<6(FO^lO_}~%0-Odp0iriF(>rBjgYv&^u(36nO#v9s-zR79b+`D06(%cuYy)vTZdX+z$3_cN7sivEs#AUVF>{#n^vLB{fzK^*+2>~tIpP%#TXIX3W;1x<uOH%-4jX-gx_NJ&iN@VJ&)4ZM>hQFCXSOqL~RYzwFE*N7IV0?7(#j)zNtJVM25H)$fTNwQU7oE3EMxiynmejKfFR8+h6VGFHqByG#ID0gHV`GHO2N&LU^6#c#Lyd9f*(_dKTocRC1K!-sS{UHuuFf(yYmy&0gH5Mo<|ol4kAD540i$vZ+jE6ngp3<;@4zN2LzI)-IT#Z_ggPskoBM0c&v^0G?Og@0q>!T+$b)^IXh5ieV0G`-8W99R)k4+_}cX`q<o|n?fSCT7q}rga1{oIO(H@*<vvLJJh*b8aYxD5SNFguaCtGkk5~ZHkV)BRk;QW&{6HA<q+qcX&wTv6m&bdI3kgY-a{#_khr0YYp{_0a;4gd0FspZ5HYamLYa*2Ykn1byP;D_q@Ys0$$uFw3LnZRvD%pbRzdW{3l#1uTr@zSdVd|GLW9XB90z)gn&|0YrtQ(;Wi?Jaq{BC>V`+%_2MQ{USpsUIlyI5Mv=fbm{{%+SmOY^9M`osYs3v=X;Qzjd%E85{-#<huEL2C`pvQDP?euE^8~HEF*j3fxL9a%~PzHp+WgtlgKCi%UQLsrg-Qo8$vNCb5)g|)Sgfzn@@*^jm6_i4=6tf=lGa+%`xurGt<;pT;7YO?c6t8)@ehF&n#~{y0P@Wug_L<myGrvMV+}?t-uQ_dm`cugykb1wlvgGY&vHrH$C4ROLzMd1#V~HG?^8ulHK6Jr`<j+x{V>7x&aB{t=J~U#;*&%dTx6Np&&@c14J~rSOVZoKg(MPf@K#@p!bH6x6li^S4=T<^<Bq%!0t*80x00bn!E;G`J)RgKNXaaKJoeyOdkP3xQj$e>F;gH%nyFX+v7y&at?V)6Jxgtj~QD1ibS}DzxUB64y63u^JhKnLD#7Df+R#`K?h+k*St`MZPKL~|E6Xuj_pk#PKm>K3`oHVD;cW^kIH^6DF2*g1~yy(PdT>1MtXXl(Qa`#uqq5SFZ^RG>+jdmAZcOFObxvALmrYy^7v**|U)T=uNWyWrP1=N3~LOs@=|8;FkF=!5$o@CfD6ox#<9dHIKAv9ITI+Bc`&iUm<nO!i=HIx!Wi)a$;7lD&!=b^?zFzdAh_~Q%#&nmzXfrpjwQ;6C-%Oez(44!%iv3-mTO`dCs-hf~5*`ydi8c{Z8k<{nNyOe7)Mw6$*R$GJPYej>yEZfzMyjeO}qy#G5zMkw44q2<o8;HItZ7)RCNG2n$LFSDvpu=esZrv{JJ|WC>zv0SQe!dKzqBJx6tP3kIfT{2xgIXpwAYc$?H&+V7w^FU9@r;KvH(o}akZsKes8GOdc_{$wN314&(Rb_)HmV&<D0$=||LgaitN)X4zHQsbq}xrk7g_qz6SiRaH;N_f+`7ICU+?@J=&fB6`x^bfkAG{3zm>kL3UGz}dm+I>4Us<BVEDN`ELqFkf2YP_>jDG4A|`JDta63=bcS_+5BW}%<xuuATbH6DgjB!h4I#6Y(x}wTJQqWUM%b(|mHv8HPy8xY6771huGBE=*NSyX-xIRgS9xDc_r7H#by3U!WHbe@RSqU%8cN3kvV;rdDzU2Ma@bBH!@<1pV$gMGNU=t)o4j?0f=9s^vwx+OQV0lv7x+H&59VtmiKgWWRCRKUQsAH&fCLZ$LjC$f7CzOdhkzNyu1f@;Tz4f-4CsH;W$N%yKQFHk5sDI3#MVJOxetw&RUJ#g@M*pG9hlzB>P-3pT5U@K&@d+#tHNSPkXxmq#A0!w2A8SfDN#d$;7cysTP(Lxbc)1ydNOYETI^LRdfj&2=&{sLfmi;XrK`FB8*o4X`1NZ$LMDZ5s()hu3I;Z2j02l@M47TW#R7?lDd(ENPPPl#Q}{46SZ<n6>#8&9^p|ys&TL56t8-l^a%WuZN~&oA5c_A{WEyk4E=?&LMaF^!`1uRdqzUNVE!zLU59zb#p{Z|BN9A%p=5G-A+)5^cPJ4IGtKqnMONf1c8%WEu*%AawPI;ZGk;X|8b&?3FHN78st<2)Xu@>!@cN<Xg&ZS9H2IAM-$dk-5-Fkvw!2xxc-`;3)qC_5ngTa>wsz&%(_<*7X5S`e;*1Khi&PwwJ6pMe!4eJH8cU$`5ehY((WfEd+wU#-h!KXxK#Di+jmRWS{S|NX@OI$G49>fukng>ZZo*K~CCv@t*PdRW$!SzNe;@=SaAR)=ATgeoK-tF^oee)4{=|?cTFGf_O5$461_}!%JaXaWgeh&C=CtXJGxnOir!!U2to%>dOfxT}FkR7Q`uFj2^IEL#@>Zb7SfV1e?;n#1aF0;0wk-GZtAcB}J{t{9T2~QleIMc#{(h))Fh)^lK62zF0M4RFfqQgQ0VI7@>bS5IY`$+&X4hK}OiIyKx4w;1-PlKcfJ?q}?E8IeCirF`muDJ#=IkDj-j2i_DZ$$lOBMgQD(endj4-Flehr89PfA7Qy8L8di>3m+s7D1T?>pWd_WG1eWg%s5+VM7U88j~+&nx}$Go;HnL{HQq<W!-rkk0HIkTW(AXen}y@2=n`JCD|!%!8_vO5f>%}5Yi4Tr4PpTya9b#9|{DqrB)ZJcKKhk(((b$LB-tv^EKf90{~LRp*eE#`lL5fBh7ICKuO@PL3M~^Dvdh$*!zdw!6^va_0Lg_trBk!dQ!Qf7bF{9BjXC@jimT00lb#Gf$j!<huBni53;f|&j(=L^rGosuj$U_amP-?SvZH(To5OUfV<75YB&@F=4i4V>QMF?0$>|)P)9%<#D|NP&&R?{+)Wj9H2%t9B`!DYlUt5J(s9<~^lu6^UCgG0K{2z;@zV3XkEaT))<d7ef5fw(rLhyIZ*H5MO53My)hMQ&3|hsNIv-W=8+z>+A4rmH551Nrl5QhqvEDQ9bL@aX_nIop#b-T>E;gZ+|9(c_3_xB`7y>YeBjP1Cbb%@8?dv$kG|U}zVre^3F|^#BHN+bgauyOvtXTVm?As_D(6>OP5t^*2LJ1ndm(09{*MyBIflBGz12xXcrteedPL9sSM<k<j@e`p{`d=sXcBP{DzW~pYD!H~Z8QU}6-7~-L?_yUhH0iR-+&GT_F3#%DEy4J>D=PJ~sY(Sh)p3ynayR9~g5X;$YKyxu)JamAURat;jC1x@i!KI|U16Eh2ZBCgG8VfRoxTvVS1X)b9-^%!Hew#@X%=5TN|5#0uyP|V_tQV`ZL)*?m-m*KhXFl-y?M21ANNy!73c9a%Vgzq;1ywKRNB4!6(Rl2M}^DGKiHt#weF3N>(*a8fxB(`Z<F(lGKhY-W*#<EvV0)ad*t=SyRC<2LHNPTX@~mST>^7rGY~5v3chWZj;%<C7fT%^=p}IS#5{oJ5XERKt+;qxTl+MTzWkWsUZ9(uGj@PO5%lT9L6L7@$0a5<g;%h>6;{n}4Q*}9SkwFW@6(yk<B|d%_ig>sNq+Jpu!ksyC6)Q8V9M#!^{ONIF%hwcOm{}CL7zo7cTnMI{?DV}oT&v|V!5+49B}S8+uQ>kNi`9V7iP;Z$Rym|`wYd8Rt62>=8+)*wB$!rNO>84cqtfd%(}2hYNIXIO&p?sdV&a&Yd1F@FsJ)<QNkg;&klqlhy#uy0RCroM(>_c2V0L4yJKNx_6aa8j(9L9(GSF>sUcw%VtfYfG92`L$FCqN*J~stKf_Mt6Ln^rEyhPl{_x;D3Sjua#*&<V@>)SOj^eM)%aYZdDJ!c=#uCOVE1WxcAd<dR;n0%N1_*nC!QK13w0*^z!l3j6m@E{&#nbhKhS$Rkfz7h{R&~A<aV~X^UM;Gude=g$lSh4i1(WEe=j}_EM3xb(dh?&)&gK5Shs<1{R9|bqEQ_x~x+KfOe-(~K8x1wX*u}p22e^=lbnMT#Z>VbKq~D_7t(Y046PdrN*)9+Q@q2A@z>tdD-vvGl8vD)cJfzxZhHZr(n*|`o|Afr??YdC8ydKR%2cmpRFYF~mt`kM-K=<wOPa>5djJ6=##Vg>onD{u+yfW%Z4h&s|qy@q*^B}cz><mvLFjeu@v9XZFxM=<1M;4}+irR!~T*Q3K1yS9q7WbWWu2C(XF@|xb^1nMHa1`p|#n6n~jKef1In&WBD0%@Ar5(b{x~A`ntwH^9+hkz77dhlB%MWaXA7|tOy*`anar`R>`5}>*?chI=BJ_Iy!+u<jIbzbzzZ9Rm+A+7$eo+`JC3r}wCN>TBwlG+~7hd73Ura)t8g|M{Ul=g*Q6$Okl_84+Tu(th_zl4d0tLLYnwO{K4Fl0>HHLa*b#`MbQMaDc*7<o9woPB|*K?K|<DoN<c2n}<73UVz^O7p}WKkJYWmYWhCga!`kLd^o#c<;MM7!Wprv&PUNy||w|4eRGx2jk!z5tQ`Kwi~-Bxrx<hl=n+!ZVQTzBFi`n+a<JRE^M!tlb5fHrsVlogm#k)cL%SC!xg6?-#<K+i?j(lsEb*2>@*=Mu<jLNHk=YG&7D)>9)0#+e?*-Qy{mn=fwEzI#Uazz}lR*zAlZ(swh|DLwK~Im8wJ>dkAc|zB|TbXQrvNM!u&H$@Opzf;RzSi{JGXGDpj@TwtwSgNftHFuYQpT3+QedQ%~(22G!6gA4iy)oQ<;-cPyY;HT4glJmcC7*R$eJXk=PdP_ONwq)shOmrQ;K%leS#IZL9IF6E0NhKLuxodhAkC?<F2>w%~=R|Ixj(#_PRubc8jtYcDeKt_Q73Vyb%8{DYqC!<mqU2-2E7S0tx=lPyOeAqo4<XIJ*-~5Ct(X!TgxR@Zfdp|>=ntJ*OOnU<Yjb0X_AMnYf~<5Z);keg_xMWEz}LWyUs8H68U^$7Gbt~g%aqoKm3-$)aUDd+$=4XQa~hZr&&zN=0JOH4`~5JdKVd=@W~VgXH9KKTFOePIZ#UyL9fDSh)%EC6wiRICb7(Eo1uGPZ6x24%DHQsmye20J?`7gml(V<Ei-uS$hq>ENbQ<#rHk8W5vv}%W{2u0=SAn@VG;hNb;RpUpI@A$2M^<0St-wJc;;xBff0CL^AM1;tq|UN_#@D#DzXV4pj37gEi@GxI&b+Y7RT;3xppa=OQTW(bI$s*mN#WQF9k1m}!@p8#E^-Z^rHU0x$dm6|+;`_Gb(y15$MrTsnR$7VwBQ#zMES_;n@nCx75radKBZdkv{K6-S89d0S8CDB11!V85h&uW%eEoh(MdcB-obTxS5QoK@C&ARHi0#~NpPjUUKrx)U%ne8ZkVemNtI2@$(-evCjA~Q{1^>xj>yntv$%CVHgEQ=A72z4<9^I;$-$|djAogFJFzHEX}wSX=Jd%(SCPmY5LReYkm6+Vv)2Z$-3kIvI&l~+!&J?w04WIh_6Xfp<yqg0U>tRBoYVIj&<oFA%S@l^D(zDlV-~SofVB<5f*&O_k`VzXj=_7C*&=$LGHVj5712er16UlS<nmk09JxiKvNe`XDUiESquNWsY?KS+6_G#}bQ_!?w`8t@1#bxrP&Hi*zBT6OK!@xhrzQTbX`-5H#N?}t9O?r#HicsPjCD2r*<;YgpBYy^G>;rSY29?KbtMam(%t%GDP#eM`3RDtH@$k)T&_O1W(@O7TPIZu#*x1uX>LA!ycObZe*pmM_;hr!(qP-G4_VA_PTn3%<TW^C2pC|^np;&o2zKBubf&IPO4gZ|ZoHE$3c?wH!W1qqpUq9bEOyaFO{I~IUnLJJ5dTPnMJt+Adh=-?h34Q*p<Ee<FE+sFi^Q=MA7fkO+R$<)rWgkI63#s&K}^?H>0r_e1G77-z+-UmBAB}Z=b{d#AX0S{@pb>LyWzZ`Aem4vz{nXUx1G9ZYZJ=(WRF?=cS#Gad}popJ&Lb^Bwc+i#(bUAW*!*4Cmzjo|CE_N3Fdq;N!{8Xw%|g!9ks4)9&horydAYW^K2K&lA(y|a*w%p#2z60zu7K97S%neiMao~v^0wp>I<TUftjh~RLjYIKe!^l;ZEOaovd<Z4qy^~YKx`Fn>a_=jgrKJ8`elhg%5;6R6)eKo0#O9OTjLddppi65cXgjGiM!V0$e#cm-*X>+5xQjQb5D1^UMY{tW#NMSh+T`rWxM!qGmxf%!y_gDD4_H+g>5S7t6_2T_!%)`YQkojVwy5!tx)HW{|V3K77T;URI?qpxG>_+LYXRJ;6taN8<Q2Cu_@;Dagvjvi1(rTq~~PFvKd?HXllRoc*ueEZ>W?N53;ryN3UdEkD6gP0445=pKRk<lwC#t!mn_kqivf>kzGK8h!N{3nZ~8gWogOX}y#D5(JD|7{R#7sv2!u-oEp&=u$+z*#T%%2YZH*ugZz4nqoi&!N_Bu((j9n`R(#ZlXYys%_9;e%6RTG_K;)Zh`QLR{iZ*eU2A5|JN+oe^3+2MXxb=NF(@94dWy(urVZdng0%QTr1Q2(KrXxkPrvg-P9P@K67&A|om?&$Hk#&_17Z-r6p)%ZZ7B+WB$*#M4u<TcL8+0)tlu6LO1$6aM^y=bLMAC)cOGu@3O{6R2-9dnl90p(fb#4Y<jQQ3Ad(Pd0PimQQ}TTYQm9@oakYH{1dwM$9+N-R?$=GOb^E8<lG*F1Dd@?@281*`5NBd}f!?L66pfil`6)~)8bt>=)#GBY$qc6h;@K%hL&t;;zez6VeM$FL$It&E>8F?}aNm@`6y^SGyhm0S8%iDHPyCG(#o$F~e(LfIHwyvoo2%((B5iej%kz3_MIoM3te%JxG@hoN0Nz~gB_cfPM=D4fSu4pGuw5Dx)MY&30Yru>CXoWnGPZlQBrT~fT4kr&4KpHQwaUA(Y<JTK`X~?_I~+GjKvQ*uY3+6F@o8J_^d@vS9YjNIONvPfS_y`bR4HDZ3)27DI_GFwd)EgN<2_R5pTIxE=wo$%&6}H353r5nA>$%0Lqy+hZ+VssRU)LMJ=JU_TtRiQQxyUF=&$~d12Q>30>AnE`Se*WxB9hDY7epPbO#A1i?Rh;_!ts`uU=|T)Kn%%ZjWf~B{1uSZ+Dj}n(l>;hP-@4T`9Icc5nf-Rvl~DQ4IJAEo8EOA%8#BLJLtpS?G=DS9c1OYiIg-$@==&Wm3p2{FRDm)i&>|VRGyBx~~qQU%eS=u;~K=^S=q8{^)6SfPS#a&Vbf<v$QJV<+}X9L~icOQyf@@qszcvkPX%%t2ObXAg>!hL~rYh+Q!pSs=;62$iDHI9D5wX-|AI1DV4k?kJ1w?z|7$E8fd)Jm%!X#UymsVz~vevWXA<`>`?MoIX0~c71-#%O_vANpw7nm-T}5TN%lq2M!1?bl$GT<lH(OU2~=@(PSCY^EIi++qc<(@eLTj><bYK6=YhI2Uo|i&=nrhhO@I}7GdS)ZiAyhuO_$6s1vz^ppY1GEQLTS+MpU6SJ2T@Q@$inL*`~=N>r*O$sKHNRj*I^^jxgeJnRSE3-l$80m7vUzgCzlHINT(ishQpE--y*EEF2-u_%>90>L-i&fNu=)o3zwI4gC*lLw&@CSSG1n3aDET4`kPA9w!eoGviF}r5NlE_PQ67fcQCFo2MFvnMkV4A}js<(`cw_z(2fzgKM_o6v=YR)5mqYl2e^J5@l4V2Ja&;k&iZad*KU82p^oddVdA97Q>QJLyV;jJGVG$a2-M}ncmi#632K9z?YjbeX|k)X3NJ}x2!hV<WTEQZ9wMduqAgax{|%K=CNKTN*}6HuC?-yGxgxrqKI`s<?8~S6Yv5JzUGn|9_PibpBHciW<?3dz%FO~;%1(O-YLFk!V$<?%TwrX8oya1Dm!*TFbMx@-1h^nHWpW`vl65!=E=iZx0ymcuXcoTcH8Q&h7Dn4Za)v4J<`vrs9auS<GO}a+sezFqjj-Q@U*5VYSF**9xVg;o;XN8hYgBqphV`=@MxkBCA~(hUy97Y1Uz;*kC49M37}he8xgdsxh8e31^-CzA8=ZMoH(w$&<$E%BDeyR5nga9bW8CLgVc?}s-7p9(Bp!virW5k6c#T^tQ9m6N_1;rR{8*x!x#%^zEBIIuD;JYZhb2XV&n{j6;pY%qg`QGYUzZP-@)kH!@X@XR_%@g=MKt)K1HNZJ#x794Zf*(tFHor4z*coic##v8mg!WzSzifWVn7j`r`Jy#1~28Y8cjH(=yz{F)o~)<Jq1%yvUx!?giRBtF92xTqLaoTPzQgeobbI{exRwic%?%`~r84-glE>i=du30n39angHb`!yoI)kE0}V6i3BYq-n?$F?0oZuUMr~Ay32krtxspAwr_gHVoJr+c0gaj;_n%yAM3bl4ERS*cF%~H~u6OEt8VpO9Jz;J@XxmZNu>0s@fr>&uz^*Yvy3g@@!_SMp{U8)Y8zCDih9AoW`z-bynDc6)qwkXr{T;af9!*;r|YX=gFv^hW($JR6#j14o+JU7}inWAV)#F>EDr_g9I2Ek_=!ykg2}2P5s<>b}w$fl<gyhNIp<7Y=%l&Ok|kBD!iA~Y5Dguh4MEFLEAHmU%JC!X6`)}{say?JmOL^{GB(d2EDm@#7QCoOl7V-!j9dKSS0e<PK*MULnRuvGiVO{cDuZ=K77_l|E>*58D_B!2({9IGc-^Q8R&`u&EQZ_n7^6eS*_tf26@St=p=S+pJO@E$sXfv9&sElyqPCC<T8N7vyHP|*nJ0bW(liHvxQP$NDpOTTSePc+A#MCdk<*MqCf&9_IxmLa=+ysiM{ptCjfBw-tv)*hY3{?<~Qb<F<kZ@=FWqMbvHEBRu`Da?>>SCd=7cdbB(vy2Kz`)2g7EP;18rY!>uxQP3`I$UsVi410}bj^^q-X#hLMb_|%hAKC@xq!#Kx8LHaeewL=2o92-Gdm9k<RqsToLU^5ViOa^>l0dYv=n|oBuf73bz;7gzhIhFMzn@9MI+A>GwZzP!ESRM3!QzN17-Lt`+_ylLJ*Mmfme^OG-$8t&n3dT`dH{^ds=pD`R_#g5_JF3Cw4C~s1^tN;8ZvVOJ>qS@X`9W^4kMVH{YxzG@MuuA{tneDn1BkK+qw;tVuo1_UL0fKHj75O#5K7)#G-bZD%L|5Z<jCK^e^yCE;Rx&liZ7bwT`<uwo7*pQpcdT;@frNS&35<?GFHWXhrw}u=PKbH15U=gZpm?W?lig{qhJK2#-fM^N*-{ki#t5X4KNDpx;8v3k@0B8iGbQ0y{y?q8i&x_1cL<Cm9z5u7SnQvKmqLFMDn-Qr|zlIk8qhVi+-TJQJ;>VF;z%6WwbRQ7081yy&g~DW!e{-FJQa?u$Cs=;F;6YwK>lV0&UyR_50(2v6(cFLzn63$G9?&S8EArus#`ZJ*XaIJp0W_nDIz%lg9pI{~?%o#${N4NQlGao`9LOHGhiTZ?Z_EwVGNY(nMQV5kuYb;#Drbo|VA%R(|l+Y`a17<lAr=mB^baoonVXD+gVUIEyq`OQ%L)l~hp0XMAO~qUN=@Ig#5xyM5tojL$*fVseFW@>shRlVs@OAa{D&e=pEN<75Ct1gqm+BDX^v>9c$xp+AFTSXD`#JwrA<<StQ9c*;QWcJmbooo3gfWXvwc9@&@88yT?D)0Yf#&O(`|E{$P$6gB&IR(C)DAF?DL$szJCI8cXZ)gCN2W#7X~N2+L)Lywu$#}V7ymc@VhRZV)AcF$+5sR16HiUpbFek{)84!;@SRi)Wo@(vDhc<#XrlCdthL}u^~s=wY^%+0dr+8J>twl^yXE3cJgu5}xXk-ymx%@Rxari45355|?U=bF_ADbI`9kp%9x-Q>sGA=8c>N}ic-{2JIQD$|ctESzHSU9of*+E!H{`p>&N51eYXTz>*<|H9d-zUKDcw&MzlnO+8_XL^<hR=r0**ufvcJL20^5qo`Cgi`mh*%L!6t70ro@`!ss4eogn>Mh@G)cwhx1*JohW(_0rKSIBOR851#S{4E#X@N^~MA@9@o#$Gxj0O~3TB3cR-n4ov$pL~B(gs6k*&Dta*kfc+4<kNN?qdHXg6pr;uDY5a^?p<Yxf5XS*Pb@0z~f7~-W-yHU<i%$YCe^}%({UF70KFm3GJ&BXKa%$X-EK5Y_WmOoJ8{`S-#qMH!QecyTR!x0PqMrSUzO86cP<A)`Vl$Po(sc_s8BKvAvN2_(EbO+^v+8F`}iQ$9Cu26Cg%<V7@g&2^*FPm6#Ccu2C(ZcHw4w*?0v2ik8Pvk5s%cftmJO+q9zUG1e71*<)bP_9wbf9_f`j2J*9{^p`;rVS+c0YWaDT-0+w0*lR<wT~LWhEqGp5t#}aBKuq!At~-t3+ijQyg~^S){0w%5{i*II602z(sNtu_?_k(B|K$&&G0-piKReo6P%Fhb+hR6)a%wz4p#OTQ5G<?&7h0wP^85+zUW(i91WkD0*o_k#o0HNXkd~UvKfTTg<vk~amPxSzdJn|${LG%!Y6EE755O(jewrEd{E_3cm|n%YLJ#0~Mou^AYRaaQiv6LnUPNfdkR%&A@g0!EL{3oDGkPgwhme1Fwh$c=i~w*94!P%lZZ-f|D^m;rLYD$3&QHgs^5}Id^I+u+KXb{vrXeu?n08vkrEIn?qP`e#6r`iTKnY-zZxgZISvoX)A+d)?1l|52XLABflnJ2~^kV{t`*pBXk_T3$i_8(Hw_^YSSt^0h)<W<tfEYoWmQ+XI2&1MXO_PM%IIl(BoHD<1`Ev4AslbLxXfAnbm&P|7k~bgShUZn#&Ftbd)ZATLV>rI^aqbf#<@B6~S~ZSE$F`4_dEG-XL*5gT=*o+QZ&U5DZ4N^;x3)9<*?_n@sjH<cx}-vuUG;`09QcQ@4=n5<N`Dij+KlLwb1al}l@-p-&+CoXB=4<b$AnnlM`%-+npo}!U5M#W6%9eMQyvVGu2?&OQ2zLbg%T30H+EZy;}M@wHQA;3GWn{#0+lYnQJhGE*R^R9)MNNOIkmYvxsqZFhq8)7Gr0h?mI0<93I-KbTFc`{-_c$JPIO;u6Czu(GNNM}OM1M|8cec3Og{1WUr5B8ZJ+PavB0DpCttsaSmyXkuhPIw#Jc!ATy?MDLM*J2J|~fn-Kf`XM@Ar3EJsVk?SJt}8gFh?hCx`Bp>xPYhpZHea8(=R!74+iYfj)7yATDii)0-<?r`CU3EdA{HAGWYIML6wKP}|OX@U1-#lT*kd2u=n0hf$5*WI5W?*&a~dV_iB7|Os(+Lqsywk#WYkX%t{5gwv#YQv+E5{u0z&y&bm#tw)(M6)EB<pP2u!v<IF066KeQYIgJ521;-N&7{ECNqP?8fIqVm_iz;BVo(r(+xvwNj<WODpLG}pK}xhMzC<0Dh0V3KuGD%aC|(J46#fRRr%P5@Zdq@@C?v5j|&@_psF!`WJ^m-{A?&v!I3vo-VvIkC!&XNiEZTwbH*jVt@5gP!4V!Y*-Dmvy8M`a{ej+QhZ+%Yw0UHJe|X>X20wdmY82+-S9wiNJftyXeMuORpdTarMSM`PKjc0v^A9;;T|P1s@TXw(H1g@G{3qvsCP-450G%q9qxLF-EEqkshg^RSFP4)lNe-k-$9%g-hD<|vya7*NGdAggv&Ujj7+~lQsJmL4>jx3bH13Uv&BD=)XBvA7^A!_r!@&8*BjdZ~-ZTp1uE?X#`{EQ`3{M<#g=j?CxQ-*pJ(Mra9=TJ5GVa+A<JHL%#U!hs55r{4s!Wy44M>pE#<76My<Ru@rVu0Zu*00e#+LnARp1I>7<F`p8?Q=SScE&jRSEXPk!yaf)JT|2-VyO#wh=u7V9CV7k8eG5(?oNngBj~f5&Q%2V36<d|Ed-VX<S@EzStn8TKh~&@bTQ!*I81;?E}4*yM46dainkJS*^+cw^B4L%_oXP&XZeo&2U$zijN+fRfMeAQv<r@g}s{G8)$N0E}MAXQN!l|*&YnuNaiNmZ|X4dT?vhz+9jPB9XB#mgg8}5f2S+00#L7a<V3xpW_Wl{YS=o95(*w99`lJNMyVyr9Tx*^;HX~|IjI3nZ_0l}+BU<+ci$ZsElB~O7-DB$m3T){1n9UqmZ5rd3btU|9>Op(W=;uRHUR+fpF<I&<}q%UZG-8q1Sd$lYVix$#@?bPZ%4oEksQAwPx6k*=?#;?Yi)N}-v%PI%&3K=qh3x)z_BtSsvgzX+O2loJMteXll)NU#J<*jW}3(jIxGxeph2GsF<8_#8P#gtiDP?~%HZ9+7+ub};3=h1DDWko1nU|mCgWUOa3~P4EFwJ>cJb=t`11kuW<<|@P9rDuS?)&4XTJ;JnRCY6o`(ppL=(Ur1gP3Z^cS8GJhKyJ1#KBZ5iS5sq_uV-j$%ACeDH=c!if<m;L_xm6~hcPW}$s6(uTnhV~`fd40hTwz~W|VbS#~;^pUSqz*nOizC#{iuN8FQ;30zy;vAJY|GPYU0Nc@5DO{@@lyAXi0DY!(hbey72=d1*hT%BHJA4O;*1iqgKr{5uFDfM6VigQ(1g1>?(3?%xvG9&pz487cfs;-Z#37F4nG@=JRu1T=pg_M<Qm?fJS}IAgfk^QY`b_Iy^+91`b%F>CuE(yA#A=j)YNWs)K}B--ejyw|k%0P%w~3~R%7?=OXRey=5c4Ju&Ir~eANcXtg5h4sN5^pQ0`6u6{IQbC>UJ1G<#x}e&d=ec+KG_$prjc?Cz3qh_5&?$##nAD#Pv6>)d?OoaOz$9224y6!x0q%A1NTu(8CbB7mVwY!%ORlgKUUY0ai|L0}o*1`LUMMQ^&^WPFiiV9J<3Cf_g9y68{}-lca|J>1{dTx>$kyqEipv8n>^wH>xF{X;{d`%(@R*todNs&RbXNNE=-)eu9INMSMZ5Swv%)g{sOa(52-`oUIQkp<9vX44Rspm6G}VtYMslzbEmxD1iVf^6pp~)purbyd1|IWjJ0(WlBhk(>B~A!qRL$!jJ22jt#;UE&DJzpHPe!!jxgc)JJs3@qZ^b#}#Ms%S<bgce4gToairS2t?<X(<H`HL$<-A2JL-_JAq=cDU&;a9y|43fK27;1|mhl3t}v6kx?2G1svIuM90fv*kCXO6K?OS?KAc>`l<{|8MuXc?Msyo+h~hgmCc0|!pr}68-4s-$UC^fb^?-gDxEPV{((6EfHN&7@~_5MP`Nw?VlN-$qi%9YBJn&}+4#Eb!8CN=Z$axn_>%mwrI(v-=3q8l$GXlTibAySO+7#A?)1#5td9t``ikqnxAisYFzBAxfZ#tXywLoi4X5{QD2J#!m*6uXWFBP#D@=8|H_xs|t97Q~j&9#9?-ifIG$3ZQ5Kr(IQz4aaF|7_k5yd8&D|PCi$*-41L%~^!+meELP|uZGfkX%hr{Pr%&J0sS?bXH(PDHYSxn;9buli3<*QTIm=-j_Nr1MNS?hIfJShv~=w`;b6)@a%fI>1FzMBS11<8TWKhd$$ou$z>UJcI!@S#<J=W~>&(3+>JLKqX9C<T;&4l>ki|w+w?(;Dd<o$b!f}z|3RvO__Q&m9HmY8AK~4frl#DWj0*oA{3rTFje7z>l=RRj<tGnYA&R#N)7Seo;dyE32es!WB(o-5D$aGp{L1ufM#C4IoYca!(<PFT3nX;4nlCY(xRE_P+2h>x}63FFu7vfhzxwCud*&9I~lVXZrR771pb!c3~R9=sm(a~+rU|F0BHPBc>#NNxeHeP_1I`&DAQcQfx}IT=&|TVyKiGYEtLeRs8J*b7GLIBb~L}m3v(%iHE^PTO>q0R8zj_l4$(WtU%R2fWkb#o<D^^}6!MQGOXzRsZ3+G43Ls}%A33CulquXmp738-jyhKdfiUB+qZ=4c{j(&ff@6#qS@f(EIfT@Pfs@*PLH({k{1pGTbx2rom3VIMS{uh|dKn{7Ddp;&j0lOCNcd&9c>e>dn;2mYj_pt^laT>x)ym9730#zW$Ajdw;%cBM_Z9ay$(|x>?Cec#Dt`mLIe&xn%{c40PdwIrzDMC@NA=1)?oKD6NJm>0p=d9?>&_8Ut8@3W`J?TZNaNRFLT38Edce_=`R?mdd2_>V&Jp*WL#-dGB@wx$=kGJ7s86{31y1OQk2G9fdWR9|<^h)Vu!^BIk3xP7y#YVxL1%-tTe_mO=$UzlCnq>uU~}CYBOOe3R&CYZN&JJpgTudw_yZ#q?IxZ8fgx0`#%_|`9<NrO-$fE~f$};VPw=fR08q?d^qE6__D;K~RH@$7fasw74OZh&h^PsP<3~@iHVO|T&66>`|K{1JykIqmOzT*c646?{)3@ibbO^00<dzTT=@X7~8HTf~XlD3~?Zp*duvC3bDsXTZ$nBbzd!Ik;Fn(6(d4CR~T%BtUt;oyPJ@|K#T*8%Q_&gA?wNw31DsLP`B$o?RK$_cM#i8KcEbBb+xo#K#WUk_I_Gni5fUmf}7KA)^oj8adq>^$&ra{Y?0wy)QOs8%P%=JmdtRu1pZlzg4h0T-yo~)LBqX+Flsjy(6VHyWH>@%=*RNwv?hVl)J8CL|W4*O;10tJv<_7m3JG>ZV(Kw-tufzLgjIz@IuTw0Y4zX0ApnT#R)|6x&74LYiO_Ee8EU%b^j@81`Hyd6sW@jA{1^r>i|?Cylt_SIb*Ujx?F&pN$H_<&fH^q|qOV)+I4o>(gy^MJ3WX*+h>5g}sPcJrrQJG`@jd_iX6`SXd7f~A69h$_qL2MhSu8>gOpKEPW<Ew|q?TryVxDwIeSL0cehq1?)*c1hrih$@x~?<f@!Soe(kB>)DpE2qR#UFQGfj6TR7;EJ+3zt@y{x3wYi;dc(%(xtrAyNxn=f<?MBn5EGg=wTemAA|-sMyA33j9H`emMrP$QKc|Fa;f6}+1cEsJfmywwy1-k0tPtMY?gQd8BvNd7GX3b?1YCdrBOop^=}&1;c2}gxHp$zlQP|NW<2crg1q({HZXEc%ALj$FeU1>AoA}-)Z+6($I`qyd8W6~JIVmHU?BGcti|i@5LMU8uO#Yt$@!+G7yQ7VPz0XK(5(4{q2$?C0oC%f#yvQ+C?S%&!BE7;5@#lJYDPk!$urvJlMn^ai#)nzt??QL+F0(c3?l#ILL-#Wmfy%BCmR=QpA*A9k+dRdCjSf4Le@ds)45S<2%V`AK4!_SaC2tcNZ_cB6E1#4tES3j=Ze9bq`Z>@Jg&xXdpvH9b!|B<9bBd*QEcfty#gk0s$eUvKt0q!qq)maM6qP(<RIRo0hJIzyi?`^dbeEJ8#qbs`V59UTrEWwQj<qN`>R2-Zm@N4r(SC3K+LjwqM8@L->4#yA1S6XG0m(uCoV*|M=)Vd-pC$0S0p(Qz2V|S_M*&ogVoyNe8<4%6rx0U>PZ)muo2+!wgaSb6-dArC5?0eTxnNWONNw!X9*(3+_?cnsz2i4{p!;BTbO?)aPWa^INoQNB+)Z5H>RiEEC91&dQ3GOvZ87FmepB}>!Q&*wh5KJrP=a1qT%)rg)No)wo03%La*n2x$3?hCKfWG#f6MIKF<yb@`V?UdPKoQmD?Hpo$W2?b!qn<Ge%D_4Do2IO&u(FlE!giFftw#+#HcD<KYPvk1;oZ3?)Q(h5xJkGy;H8I%C&s_;p3_T22tCu(%5<p61^HtPE+d?1*a3q7vf=)y)%tP<PVcgUC3s%%|35h%@dbwjqLWp|800NI4Jr1U2Ml!|(?eWg?6RYV_#M^eZYg)BobL+j*iZyUn2gkMSacx@fu6lci#f>|*e-xd4Pu3FKWO*_uicv%7%-rW2rKr1Gy_sds+nok=EEBPu_l1_60fht&h68Qzgo9`TX;wQ{Qo`{Q|lg~lX^WfIWd{C(v+iOp?agEDF|&#yNGQ2p2whF&a_D~F&3bz(HUs3CH{)xBz%m#!sR)69Sg{z%}?<-_vLK8QBcyrhk3fH}z%pg)4?G2x!N3DZG_kk=6Rtevp_H#>Ji_aTZ5Qtk{3@kQGk<TBZ(Yy?>@*G7BJH4ZAz!gM2O{+g~iNOR#RP<@z*99y4y><BCZa^JrU{q+b^rT9dM4ShVBOOXh;>a;X&afwHPUJZZ|qnGSRjU3llGc27;%IhT>IjEBt2XYOnq$QIh=!H*kns#jDO-={{>aYG)Y!=WU1PjAC>X!$9t@**p=CQ0K8`zc^w&|1VO81X(J*$S(n9ZUqpAA5O^`eQ9k-vHrBb%lb6EyYoaReDn%X|Wa#u*M3m2PpXt=LT*HP#ps1sL6r6vR}mzIba}JR(&EUpB%(NolE&LTh+Zj}22U<L8EyJV!dXG{#aNY!r@>=kDiCOLK`-CJQ^2OsQSrRKOouG<AO&f~%(A96%fPfRo%2FfB$A-2BVh51WB)rC;+3i?5k5Enr($!V_|pf|WExa93!N5^c3>8M+0e&7V+o0D2#)d32dJn$~}?Qnd@3d#+k!l4(XqU~NF2yTZyQ*1yE%7}QFRsZO5kc!07@u0Ajl5c<XVyGoYgji66X%O4T+(`jzhNJ}3ZKnmgk_(5I6m%m)mKLwjQ6l_F<f*X4Y-Us|b@U-k8y!e(EKXZ)Fh6yGbN4GRYc`^nX%`)#>5IRg73a@zf1jMQCTC6PqSQX{l`IzXAT_Zro?->Gp)XwA$PI`FFTIx~B4Ejayxj%)Wo&H}ad)tkx_tl^~c)bufW|uOy1gwBsUg)$Da;qYQ;r!mVTQ4t)iYbJjbVK0<2Un8GZ;eVN@`J)N?T7c`f{V~)C+94EFApV>tz5z51lk@>i#KiOKn^*s%rnrOB>MQJTf8(<pwPreS(?aoLL+F%-r}}Qy38w-f)9tr_>K0=(s;<FqY;&`e?1x-%TF6v8GraN+ouOyICf`XVluQ&Gqy{9W*jh>idHr#-VMG?L~>W#n8p0z1<;TR!q+mNaskPI;xlm2oj|PH+Iii(thBo+r6#4GMF5-d#8hUD4p?1r;&`CcjMD`ilTdU3-`7{3I}ya}jh+n*?cIPzY}WS{4^5*0CXn9@8k(5v`5+FsnP0R`1x;^e-#g!z4rD}AARsP+SiqtOwqM4qHYNhgxK5<GYUJUG{A_>v)ukQL9`c-PhacVsr$b@<`qXb?PpK#WW;@lTJ>EYVcfv6I+#tqkJ=(ZeU6d+mM!T+FS5QGqFE%HNeKPNxlnogCVhlv)yEmOv**OhSS^`MeAKSEowF>|lkSS$eORE4tiGHzNfZ=|I2M-$M*Wn1Y!{k;LZ8eIolC8-Ctp?(u<P`vdff$|mn>{3r@CyZt`05u<FXeq*42hCRe)!p^k~uFsAV;2cDw_2b{e}w7s|DJe#04_AB9inIj>Q7ZMl)rbYr$}OxvI60+CCX@pAGm7XM>Wb(u2N1ijk>+)+LX<ckQ{#JeV`Q7c9+`0U_!>!%DUiPT^=Q5VYx}gvuiOz{1v#Z%$y^qJ9@0jgy1ZGdmn*GA-aAV%q|tHVElT9ErIJZpDlXLQE!5k^32s|F3_5{t9FW8NBn{W8t5zXj*VpiOSz^YE0d<c+QIZwCdGuyZFv8oOI=dM+^jp{`7?hp227PN&I-9XEkCUj&QV6UD;Q}phP=m5W@lQlXt_gA+JiX50<G|&JX{jPLXBR5;$q6BEnId<W{QCIB84xbzojC*##O;cFDXb#L~%-9KuP$@Km}yHwhY<^qLTD1Gq(f)F$$!;XS^Wuz#M@uFho?2`zrnQA@5wN_SIT_MP%YJU#t|+8CL#GKg9<faGFe>5T)Q-Pc1%)^^$^j$Q&iXZtGa<yMBYe)?*NEw_+vTbhUuS%hhgGPP>b^21Cm<g4?Ff-m?F-CL2_<&15-1_rZvJOz0R9{%^rs#Kr%Xg-tC$_5>l-A%mMt+Hp1mwD3h@RQhfBM<YI3~d-uQ@e8XJ|ZvRs6!tt>o>thJ^lPPH$4p0D+l&e-s1seZo!7>LbK)?$14nd+=@Bl7UeJ{>?-SJ6w+u)hYDUyLaofG%d*e?T_7-|p@6S5O6WRBX>m*Bk&Z@b30}@f{;o14og{RQs`|RpB#oX;eMdQ%(=2a}oLW*<)K(Dl1j7@PGZQo9Xuz05KMcH1A&;YSqHO7QA+f){kjHf&SimDGb;Q*5iFnu$1?r@orT%DHCvispds1BW=pb!6GelK(`x{Gked#lftb!&WAn4(-0yRF8=15$}SU#<WOI?FCzzzo(U<<so&QL-v)2q4oUcg@>4IP`Vj=hYgJj0|>CWBY7Vz^ONUU1RD?J2Tu&G*ezOz5Xs-~oPEb)w%oHqnbcZ*xJ6(`b}Q;89ZGFDP+S^~h*qw<xxt&im~<P_`cT$~;BJF&{He#qa*KtvSb5@-nHHYZOB$%`2*FR%9{c+~OmeZ0!-^Ew{pPNeGRh`PF-lw;Q2beg5AMT;C~FyLpz3`0s!!C*equ)S2pm2jSD7sA0p!!&S8hG1ptTcF5e%i55-$_UEI5nZ9?lJI%q9z19<2K0L@&JTo{$9l1+2Pk(Wo`K&xo6MN=?(Uz%2`Vk5JL`3ZhdLhCda=4I$<s|6R?=#PX{7rl5%J2aW;wtLa20#cU^2Te=6hV-FisVo2oA=?naDO_sOg(GTt_EJ_oXw^{Q{{fpvkaUY>BHd`1j%H5aGgAVWRoGo{SAVJf3N9-jHskI;a9ChHUK7~bpsq})^|c%HiAXmHBlh7**6VHaMQRQu6VUi%*@K%J_fuVB!s<GmH&ykED7lvI*_iU-0%Q)jApE6NX?KT{m^VK9Vsbly2y#ap9-)j2*!1vk2$Oxb-^$v#T+?l0PaI&1oN$4!VbvsP2<)&lNNP)NI$<=`S3I&iq2e6Ln&ZpL<0`kpNX_b(9qA76MrC{r$Jwbj=&@Y<E|SHEioo#=rFwF3+VMdFT6JlIf~%bhmO3!Pqy2u_*FEBLilBvOu@ro6xt5E35l&~0{?W{7xx18X&OxcuquWS?W;`54c`r6Keb9m0<kz*{b;7gsgSXvTBeUa<0B+hA)ZKbp|~=6tN_L_@mtt$B<Lbl6*p^E(k<3uy<PB5GxulDf{p@fbR70NsgtX=sDHAH>t^hdA2eil=vaT<XBaeSzp#^3_4a2GpI3pN1e&dU>~+NS!nT1TioUVMgVTU!d|2|5SwMD__iWhfTLvIev1>1F-02;@{Y~Y>fp~B|J-}$r`YQtHs4f~kY~Wd6TUYYx5E<*HdH|XzXvkiJ2(RV`RkK?%O#_lB4U;f2^~a0OD=rON70FFmu++e*Cy3)fDfi)#B|WV%@F9P`G-l<&_5S>SP<JdEKAR)55bN-*Z~8=f{}ZdRn&$(<_F7%1&9Pl!gHA#j)@+OucIu|{2j$ix4F8LO8xTXsa;vRPCk*n7+3wAKlWJ-c+P+3p6C&sHQJ-|&&&1xfK&<{c63`nYxf3DAS~TI|x_N(Sc{*s6P+TLPj7QSAy53KAIa*ux(@{F*hKkx+3s&m*AwkyQJSQONzEXST-eBI^6Gf|j$9}06{;eL|DPbhPeu3_E=W`NH5EuaJkisvB;PXsAZ8LFhNpH%(D?`uFME$BFu|N`x9u}b0C0>+3&k?dEkgp_nJFuS3^8xM72!8*cUL5Dr8$b}31Xaa@pml;})*`?V4|xZF7!HRk-(ovesFeh+2Tb+fpEQEYg9X<^d<kpz+o;qoWoxTHs~57x=Q+?0_fBceHj+<*HIm>xjI>10V01K37A)>>+azMI)C?a&b#^c0I_$P$0@QW=SqRf;j};w%S3u*O_`M-RqB6H96J6|h0M7tz)vTzIK%j|CC!|wNyAZc$DOMH=o`}oeLhL3A0uzc4eVctur`|@e7*<&0pRFiHL#r<*K_7d`m&g=$QHkY=r>J+jpob<`tHuIFnAI|2kW&mz7^8$OjVE4Gu@-<t6GQUL!&koCxq;4xqZ&Tpw<6)_dtpxyLHb5GiAA8x#Y%87g<5Xzw!P!7-GUBVF!?*6{(6I1e4h_56=7n^OZOh^Q924HlVJ5u`&?IQCQ`boM+q`YNABLgObKjM1WGf(H$vb_rnn8njl&QT5&9Tx&;~{Th~@xJ<&upsgZ{u1Jhh@}jOU-FUUuzwc{(`C(y+U`duQZ#C!wa#rVwL{(IX!YPXmtwb_27rk!}-l7|v-OZ9e_Ik&fN+EE^V!<j+DOFByNryZKyw@j@3Ku%&x<I&66bzB1CqkW0E3=epst33*dgIuSjxV4dx!eDUpcZyBNchSPieNMn>%zQ-`RFk%SfTOMh2%V%Xp2)jGCmW4&dO{pqSa)j=P=vt9JSCOcLY*&cJ*sp1IQhic2&Me|nkw@Foy`3E?5=s7>4p`@=ysnC=x3<2KH^8z|jA7R#q+JYBAf-~RrMqm%6kl+r4f&E~TwmmO>nN=se4p+qn1Kn$&eB;ALVwettL_d?7az3h(~i)}Cm-4eT}Rr8-@QA{+6(sgkg6yq_&MfG*XF<JDC@TL9rZz~r%Mbk;q++1h$BPEtkBpSLvwMi5~@@t-ZxNftj$K67K`LETt+COxaMm@o2292Y#1#0B@2|=*xa!2gffwI!hcR;2%#r=x<o$7GgLUg_E*OmLzlDVWJoEsKj8=Iys0D^zUH^wQ^V9D3(Y0xW`5BVEgMWpQOejdULmhhs-9}mR2m$maUd)*j|Lwx8y)Jbt1o^V>QX+)><u_{*NdKY5j7XoM=IzPp2p{Xc>~rhtzz`wF1T3_=~SIgb#1>{zCkw3wN;sSbk%Pc`gUK!K(dYMuiN<+DingyTI%zs^!cK9rEl6eebVS&TTXvb)>om0)c(7r^ZhH8@@te;P70rW5XuTYG(ndWzWwTTR!kY;^at%nI-g5fCmW;J>M&0EXhbxbuw*SMyDSmZSQEPUP9`78NL<-_*E|qi3-!9aCCg+Y;eJG}zAlTRw3N}p?tJq~L`dj9dd)l^q#^}1DP!u&T$V*amhM&$9F3E(VWEu;>25@y@iOZ7vkwnYCJ2}|Qr9Re^|ZbSC+v=Uc`$y`+Dz$s+yN7G%W8nS9}QqY!T>bQSD`&3S8VRsmUpylbdFY~E(rf~i|Scvdesb5t9W%(v{<ny&<Ws4qFlo6$oj%5FHhECbzoQ?_INx}^myci)58_r|Fvho)u{NF=aSOL>*>Vz?^peT6$Xv?53;l}8q}26tZ~Mhxf%<gEca#_cppp_xKI+L3q@$6d8|89p@B_T1H&dL0D-G{L>n%>{QlX|0}=*BQZOZ;fDeQU6rh0wnWkwHUs^k7l+jM<v`+itj8?|?+&=l%(P{1Vh&=9t4aP|yR_p)vP59O0TXdB^siif_um4c9xo9}+gVWjx9oF|N0i#)X@IWFV0;lh-loiTqqqP39N^5I;F5f>{ZJhPFwLM9I(`TKuUM7;BWUfXgb2kZNyBM6CMH2I7!(xgFYD)MKIuIb-NdkQ&{bd=U06B-E2g4f)DQIZE3c8^$M)b2MES;bNL8V<?Y1d_Ti`fFj&&_aWo!iOiY&XQoII3K#kEZA-5+g(%y*1z431w4H5li7}G=@Y3TXZMnIGu@32g3sm6nNZFMFsPJ+|$hP0}9Oy2-Lawd^*{L{!IAnqUdz8iG}Og^umP&`fS=`xggKN=eq6`KA?&#Wk7Dkna=yaRr2A+UR@u4Z`vnclze?UDri*}i)Hqty&<Gu5CngMl;IP;!e9<8EA3hyON6mHR0I$YRbA_YsVeJ}sW26Gfh>^&_0Apc<*N7sIb8VNYKGP3!U_Eo+9%BW>G&7_b2)}i0H5lA;)A)L&je3&&o)vJ3?+denk$ux2UB^v0feb50ti(-hiqIP3bfFlh4w7m2=u`)z`&#%K%c%KOC@4A4s_qVHS~Naa6Fz%aUk}ri%t3M&9<+KtqY5`3O5L+#2O1lH+AH4L-1->1eFH59#G6&NTy+d*<I9J*yHiA=g}y-d|_en*F{~|S#I49?7Ht*9F3!CQufUhC+bXiJML=;1eYQUb>(s@)<rapidcMDr=nbzvD2Y6i8=4TX~r&W^PxIcM}F0ztcx`)q<3}m(|8g(4FYj52c!vAg9g?{g9aPYB|$}84Lri>{GEb?nd@#e90VX!K`6;_C3ku?)*!UwYVVQmSbZHws1FGQs<^rWRI!mP6~<U&S7RGjbv0%O9Jm&T#eom$s+h7itc{8_D_SC|z?dIAkWtmQA<<!RT%QZm(aKzhK@lQINK_m_RS|dFHm>f~fn5x-Kp$6uc!UV2aU-g>q->+YRcfTr%IMTe`Krd_OM~T$w(7j=VNh3G4f-@k#i_8Ex~}4co`ew=T#&?qDq_KNe7QJU9O`0A-Ly~{|9*cXENF=Z9kD=q%c&~O)XY@gOjVdCJ9E1qy|~=T>IT5UU^>A><znxoYx%WyoKmDyzWat<?nmUxrQz~c?zv=07CJUp@e!WYrYdYIUT+l#$EB>-kAe_f7U}TkWa=+);@u}Mmkv?rPoJ!CIywDqbdS)K&{c*7Ndslc3PmkSQ7kWnVye0q8I|s?6b1?;5DmJ)0}y(FgCv4^d)}6}<862^u>SVYhG8;#nmn$Hp3)FB3{hG4<;%ff@p0Xy4@rZqzmF!aF<OcV4jJHnL?PQZx;Fy1EjZFT;Y(-jl=RKIImZByC<bhj`5d*pTBrWFBEv}g#cF{`Y3%m*C>9U`-4`-NVGWmlNxb9=5+m;VO2||DwIG>Np2SVh$|xT`_~{~AKtq8^!!=IcLK$C2tfD#VPY5HNQDVRYexgWe@6(>%lM)=(UzTMO&a!O5N-R^IVHgg?G;#HjXwL@e=*q5#AHo!cW1oBXQlO6qMBPiV$7SFE0>S~sgvWj003y^F%mn6sFy=Lmq#OEZ_Si7SV5kHag8PUptT86Khk}WM2L%wg$)`O%x&C-Is-b%izj=x@p)JnH#S|vq+>eLRg%cCTogUG2$fGr!hYhU(UWEwHaVe@h>x@0yqz^Fhl)<sUNK>=JXqO*G)3%QM3Xg{H>${9PgwAcx>EwJAJKwr!E2Q*gm9s*KSv0^J`=vkkE_%e`H>4NK>194vi^jo<)EVANIlc8%a<9@-JGp(4L!KbQzeuf!_<q7{K&aF$I1p3P|93FMDD-t^d-~YKf&*GM4Dot(`h{~JY_e@^<hxqq`-e9AzmBuhTF+^z#)9%-|IaAhuTXuj`m6NK=c30$>^y0+=t1kUK7IetI`9$pzo$FSIk3k+*Wds2+gV-QW^8cQS{lwt@lkKD4Iz4aOZ$&TxlvzzDmNPiv$~6(X&mBL=`g;bFL-q7)xiok8Vd}~gPacj0|(uOb$Z)+qAC+tYe<<$21@B$kSsjI<RSDJA&qjvx8Lw{PON2^Q0he93=IZ~q`)YlT!@tT=)<QA4wAt^@}Q%39@MRDI)Vrhd_Vl7)1fZK#KOItfG_Gw_d1E0Gwwwsk4t$_4jLwa0AQVcOxz5kFbu=)f<=b|oK6<;O9pu?+6`Tg>oSc@x+<n3rWz!8T#d=O35|wD<-=+2Rgf-Ep|7^^o;vFEemouv5rRPiDZW&l0PRm=U^y5K2_=w#3=QQ169^abT}%&n$~HP`&S1Z~BM%Zd)7<@0I!j$Po;Hc$W_5*-VrgAVPg!4e>$)TF2hPTlX!p8@cT+c8DicN-78?x-3=RwoZd;w^d^!!CD|IA^#aE^QVY`uNQP?D(kHl4QTZlhGt-)Rdx@BvlJoc-^`F?WzX2a6izHlcw{MwgEO7Hu{?h10R&97BmHC-W+*<LdDH+RS<T?Qs3MAu~zhxDvh!53w*tPuOvbBR}BMG+)A0!ZQ`k@;xZOjBoTZfN1#!~rV@$HYc`A{^&>$mMYp-gUWD?yYQaUQ6~}7aaYgU74#RW8sdM6s^d56V^-=<?Wy^Eq|KdFYD1=^Wj(P-TIqe{c06jC|aId9ji+SBb6*ny@k-V^qcn+qbK@Le#~8>wF{Q$i;E8pba6G<;xhhNT18!%)~c(+lF^>RI%g!)?3tXKB$7L^<YBOMj=2~QHC7##jlob_F*FP!o=Zp<5kW9GKL<afT;K`oKY#oePiR$@ihnr?-|p+-B+;V`p_Nnm^p`Mw&%reKd<{=R|NFuINTYO?u|_gN39naiv7?O~POMbq^LOf1&f95?%7Z}RpHNc%$$D?)EtaRTI+XTdSIKU>ewEQuZ;t)q_4cbF8usVM)7!SQy-1g|FBj{V*b**|>MuESMB3x0T}Te+E0z+I&@GnmLg%+uQ{nH&FhzvU;E(>K&Q_20VK|e?WF!d%U8^0T)imv0US-{gI|ssZ;nrB*3r4YvUSH1TSfprTiZwV=CNnM0xtK*-q<_i$A`Gh;*LXRa5})K3-Z4Tilg=<1CM>B>TCk*G{F_A$o`!e6PlI5BBQ|hD92^^8e{|{5a@y<Qpa7yJl!kC{FzE&gARcg#K*C^7_^6C_PDteoMfhlhPsaFlx}`7^qSLyBbJj?qt&&Q2TWSBaKi?N9VBi488Q+}LAG-AiWqnI$rO)eIm$S~dbw>XRVYP7nl<(oJP+Iu(Md?w(ul7GyD(#cB+UV6Oobg|^G*U}{!?4D<A55`bwB#QC-2-n_MslyTWwwktH-lorWmn@e7rm?5bT24i&=3s_4iSwml(qIoIPS-LSRi?o&%@>?17wIY{!2X4uJ_&S60mxx6qu<o8UO$Q&;p}C02~|=2?X+RJQj+QJkGQqB%+DY$`2*fP$?7?qA`eNB%%x>&KMW~g28AI00vZ`fXg9uAs3JEztRTaW&JM<iN*A0^cUc1Gr`dxM}^jo`b(O(C0l~{VoUlOTfOo)!lK|h+_Wf)K#Q$iufL{{12R=X+}#*{Rm6=Fk!h&Yix`heaX2DP#oP)Yef_Tkx>#2W<iPI<<0sdHTLJHZ3vKEubQ4v+sf^Vd@dm281`MzV=|q<xBM9x{WagQlIJu=7B;h^{R1|&HV6OjY^-(NNXqV|J$Rg#7)w&6RZ@xEzVd7P)J0ZUxy$fZHbibPNGZ83B8c}$o9*d<3S7L}K+$P5(c^D>$a7bOto8sBNB@r+I<VZ&h)~r14IM-p@Nm{_HN43-}sEiFPxvsvw2>Iv=q<0rsm$LUcDvLAf4(J=hOdP&yF+70So<S`Dg5HvxAi!F_8CL%7>(0_4ecRtb)7i)a0QH&<Rd4+crWu1HJpTwy8SByz7~?QP?!|0pfr0)u06l;D&bA&*F)r$`_N^GTz^RlzQ*VL+;bjU73<pUv#Bc=V)1=YA3mlY_016)aw>7#Om{txp0-VS{x4dzj%L?7JMVb*HYk>x;d-pOXp7LaolU@KXl1p_l@EJN)e{#1HI5~QpSKR;t_s4%1f~g0kg^0ue?<#HF&qryX6UH3B++oko(Q(Qt#S!7uQF$Jt5v_;->o;D+uE1$DZ+(}SLOrFSge;IG(;K+=-*^sOn)qwXl~2<D=-Tv|#R{%lyho=AE4XgA>}IN35aosxn#gJ+fVj)oG_@Ir)fc3m6lt9R4%7GKd+V<$3V$vtQ3GJZha-SGd?~{D$O3XigcfCKu}{u6?kbB`9dQ+^)nkx=>S1m)6jfnO%zj5uaN)5hC|Ot42{MN&ZK979XV)+mVC*oBHwT3f0I&FmAa4qf_lz_b?hgm-2l@c;{eG8(QU?i$U$YB@l1>GM7vN$Ts*W25<|-zWOB^i_(8Da`zyx~sr<@>Nq5e`hC$5FC^0xT86a?>A;0@EHwKqy;JbmrU@WU8E<WtB3ZFoRVB=YBa*sC~}DmI8u2GE&zrY?_bX>D6I;|CHFiAw&pVI5Jt{A#^dE%K}uVrg`W1nGLfO!Wg-Fq=yi-y+w4L~|gA)5V>m&t@1k+Lb9WNKQCA0`!m2x}XmlPUCrfzKt1D9m}f?jf?1mF`WggzhaiQ0w820+7O<{6>tGSyHGUJmk*r<&D|#i%CQ@R5+fH}Co$#mYT0&Aktt~)Q?MM;<oK$nk^*gDR;|AY$iS?plKj`WWRh^q>B2Qa`t%E$ZbMsugZ7LDNvATg&?)5QUdm7>C(ykmA3mB6LZj#^+Fd>9X?*O8(Z_-cibGk)X0rk9tedi_BhkKt+GK3*K(VN`MjMdsoZ=nSKyCzzfh^;E&a&spt_m6)BxM>IAX<3CU^pQ17dQW@dXA;B(m{*26m<xM(}f>tc4OU$(fSseK1adnU_}{WppH7%8s#y55`+1N$cgyuTCVddQKzgmcMC%C5s7yTx<o-VfX1WOfZ~x^>xj|Gu?Nl@A&NVnEv7vB`RPqnV;&ct#a2(pXzDs_*UiMt5yk#%>u$!VZlTm1cST6kU0<!WBfP<Bc@)|iwZy+#zE|A&`fq>$L4_3|oRNRhfbUF_7J<<J@6+=*jopUNS0(ZXfCtiOFeDM>s6bWXQbhz@x-o}Q&UznuX7aHAet!!9vwdP;t~;@B{>Ii~bd9jm@DR6m77Os|?wz9>;t-|1{p9Btv*#~tlIt0zo%D$*W5XJPqu@6}T(DrbGeI2lgyJ?i+d`Oo3u_^+=UDj0@TCJ3Ixhi{0nRd|d3q~wwF2!?qz+I5d5D)|c2=))m?!}YPt>Qyc(*_759*UBEhuNw^+-APF=#;UfQbm%kB|v)BVf!40B<c?t4DO+(p}NaSfYH?HY+m0(l$c%k?ag&KLV3e!Y=`}B_;y$uv|u-Wn56{{tJcv05|Z@v#pAu<*6HW*41ro8o1=6jpMAS@wW_wfJcHRG#&q7vBUy{nx?acds=oV?W|EK9dJI+D`4q<CYEmQFkwgiJWDs4>SF^2q+#a%ROY}gPEy3-g{J3%T7GKMjs09JQuld(rceCYMgq7EAI&A^CQUa-eCPlVVWRrukoQjkUMn_0g>EFDWYFEJGxI<qj;!+6ex5H5%w~r7Ks?%XEBb(IDF*b^6es`p!)Bch8cJl1Vp!G69ZrLIk%r=(-mgZiZZFpU^8-{74y4uSoG5e(pbSuFdJQcGKxN`JhV0d?mqP}ehQGj@ZIXNpc;4R}sBR%<mjE_IIAXxW32b?yXU8T>)pgNgp|<Q+?~;@Ra(sgp)%8s>{Sp{dzigE4xMd^}&g62Et5Fl!DPgY$3>Qhk$cM^{o1}&>x{u?pCj`weGP)FL6V3!*at9btr7Ql^Jg#5NvIp5zUHQvHu5E|6mb@UQK@c$2di~4r8X$H<fjmkUkhyc(5#Z@Bha?2gU<lN|U|C1pPxUaVX9cerZX8-)V5?%%1^e3tr{B}a6O0fpl0E$`0YWDb*ToC8!xsbE+XwF)NQpUF3eb>xRieZ@F^9zfgh>rlc@1t+sNSp4KX|%xsaqKz97uD^@(NOq4U1DX?s;lhVBH{x3dw=udY2>+2KI9n5AqzjfIa}paKQr27U~f#v`e7q_^#QG1Lq!oJU=x%=T|%?9hEx_ogoWSl{RdL=4GHOZY_@p<RQ!uGJK8-h+qnNp0U&9$PV4ZXG&c966>He!j<LHOB|{LlaR1pK+u1xeM3qB9AM%5SESj`(er$Aq&=LHMTAqf9|4wp1o%)HmO9iP0UE097;ClF*XCpdWvOy&LN45N03g7N5(YsJn`Q77BTllBsm30}HfdrguSY9N<A-N|#n+&i{v*x|2Lu6enV>KPcbO|FdZdprX8H+kgX5SRGV*?(#}4&RL4Rw=etf&J$e-9MoXFAoIoGqu@(@bh-^NbSryf~`=Dj`rmt|YRWTy#Bz$6vA94-U?ynHG(GB7FQd<BTxB{^s2Hb2zJw1`8rqyPg_-q{2Aj_IF;yw9e7^qFc@5N$=EHMOVju{0?R6-!t%41QU5=HG4d;oMLM8R&{~1RjHsf|Fd_irPuZE}Uf;0(<PCti*@ao|Vm|iwinhl(99W`$kxu916*l3h@u%=F7?u@3tgAyOYOv<P<R=GK@S#HX0LFu^>qE1goTZ5#tu^f3ajoGaW1nmjMz2)7cn!dn0aS{X(ye9IpVxL$<ibR~v7dn9myI;l)I>!@qheWKFM*WL<1^Uzv}2{(SnOf3r)EBbwL?TPr;W;B3dLsfaVWQLM!5XZqs*KLzw-;3VHx5=Q-4$bGzGZG)2Gq|1%)e4wXG0P;{OfX+<Y(dn}siH))KTgpdNqdAk+dbvDiz<_Bz$y~ikQBJjko!B;xX#4jyBr${!!k|`+MV;*{a>scR1ECgwfM`LJu_ioL3{N*_s>SUjW!a{WCSd&-uw2L<k0Fx`&1}QL_1*VCr#>W|7Xchmy51<p!}@+JPMBWZ)3dwoPcGe8{q>*p7TPeMgC2s`iFnw;R}2CE?b<j{Cho`-fil@*!?8U-03z(iWV_K|jM5Cq%d54DiBf?-Fi}V45ZAdyu$UG3sH6zN9x&JXYG>l{nat~gdJmt;QYV&0cKAw{pmvz7E2xrGhyEoxlSY2^Qt;!V{%pmTTHv#%NyVOh#6~$Fl0stAL?2*9z-nNUoRip{urQ_Rt^aEwiMT3DXJ4Hu?V6i~Wj*p`K)5Ffc_0p-OkdomwNg)*c!V8@6Ix?16D@n=zd)=7;fHe0di1Tge}U||nHETj#D`0?G#LHWrp|^t3Dt)ZQ*Jnecp>()IBTX;EtfQV^b&lePj)UHJIUEswPm#cG<^W`Al#Co2cmQ|5yFBNHoY=)TFIgzykM9a!gD+RI1_d0cxoeJ76ZE4PoqdUD;)1%C<ZShA5OV2ef)loUmhj8BJ?*+3tdoS$&O+zIS7OWTu%+p@SFnq%bD(0zr#9^KB|mi$!BagUBkW=&~(w8Vftc5;5mR_KZObXRYO<u<zmy&&?i4Yh7ho^z<LUTZii2uQ191+HFpOiK>eDLhXRB=$QN+HG%|FFE_qWwb%Ccm1~E6Y&FU9W0<F1`XN;*}_!jiJuXPt9pyyh=4vd*wfB+5ALZE+}<ngM_O(YAW19stufoFq)lO^EFEMNKqp<X4fVA@WinC^s~Q$4ywRj)(0Zp{PQ3>6($zD~7DBrrWOIw062H=W%+07e=LWh>0N7z1`8L{u*>SM;Yrf1(3x>1P6b<*;Z={<pw^I0mKdf$*d1xTWpR@^V?*k?B}wy)_|ojfQvs+$E6-kqFkRVe8QKznV{)Oc@U2!&s@vIoU}#mJP`}C@?765IvaJD5}FIRBJg0I5%=1;yTjd2p@+^p_Yt9uVzF9MrWJlEp`szcf)2W82KLcRYWbQ*MZmylpx{YPlGVwijISwD`U)ZG!TXn2BW+Z)s8V_C4pbkx1B_;Mr|?>kMZ#jlMv<MGc6Ppt-fQ9fbviQL!vlSntzr0$fZ2-C_GX_o0MRZM+x&_Tvgi9ZU-8!1>i=zzo54Ri8y`zyo;)#Y>=D2r4CMny#!$e#@au0(DM&-4TMI>cm$-Pa`4s%B-_y{(z#r{MqOt+BB-4+8Iy)7sm*H_;wjuArr98cgQ#TNpWDhso8uaCmKlp>(5R`tJ*j#>ew_5;xdFQ66NTen!-a?nvY&NVj^n+{wqR_4fg`~SH$sN%J-9+p01D)5)i^e-e0c>29lv56vhI(bD^ZL7)UP1~Os)Qq9u+u$0Lr1tqJFuj@oK}#ZJBI^L^6G#fTvlbL=e}ZKi~8|s>7V}Qy1ePoeAt{_pPX5{I<1_Ms#pRVm<x5Mm-dg`)eJ)i)Ssa=jU!g>NgXL-+w4v!3uj&P&^s~;4H)deEt7JcH;td(hQ?Xc$oio?odKQimS76%Pn`nHE7uJ)3!s)n>@wVU!i}8anM@x;=AP<@+8(u1~}k|I@e1PI7B6SsrfpPIq09=%+!R-P|L9ojks!g5DkEJhQcX*HIOVEbL{*t`$(ZJ(NUR*6ADdsoPA(=ff4XO*3r?~6(D@x!Q-19wnR&dN}%TmYj-Y|xDY0Aw;ZIIM+MU6*1`izB93%T{nTER|7FahZyCArXr+dC4;m2daaKR*GJi0QxqUUXp~(@s7UjY)fS#8mxjR6Nn$|POPwyMTzxn-_M6DtnT)BW`=rWDrd*oEJ<k>t#h)V2GYWy@FFlYr?FiIXyPl6samdFYQO@Fu^AQcz2!Tt4~LBUyvlu>S+bpM0_TJh~%qXW;-m0EjOBw9a@?UF0(GDPv|sZS_d*%BWv_7QBP=P*bNY*XV^61r)Wj=A(nFx^ul4YGT|iaWfB)+Ffwo@^91O8Doa3tBb}=1Q7OK@Af3@DJk1ngJxa<H_NLnhOnyf_zEae)*=faP$Qlf)Z+_g{kPXL3N5L4luS%fc9$;dtyzGL8IrH-TuD^_pdB`xob@2PC!rnPf^rIQ(=cCP`_1_u$@bFi(<1G%{744P^3_#rw}jy@hghoc4My0lM*RYoiCVF5^ptyk9`7gTOc_fyX^&mg|CB9#R{V*Ca6~<6j>F8GrM$=>ro#hda8PrF#!wW7fZ|TWTU9u(0}o?^<(l`Mb4Zcfz#wQ6Z%^HHJC1g=xTMih!T6I+!LTSgjA5Z!k+bbUrwKzM)`^N9Zub2G|t-XK;j7cA;jLkyY|FH=&@))MpF{4VO0ev14ScZ=H|`ItI*z8GZL2yu<)02O8-dhKd-#)CoXV%%e}FgTTSUH11UyyITJauTcV=+pVnx~u~NBIJQ}*5RPE6HOsy}Tf+|&ZOM6bN_Q*!ThK9et3ahJ33YY}&aeup-r86kmtA|^}j6)1mtAUE3@JZLm$vl^H#Wlj>-2c_7tF#<Cpbv^`B(nm<%XyW%3ujs2mpEKi5-pZu0zY~>GZ04Cy4yl$GJ0gG(_+ebN8RmPZCMyTV_Q+}5Wyl7XT(l7tK@CaN81_cr(C;&?6f#=adV`uG74!2?PBMn{6`|E^E7VlL*O4+zWo(hhESfNrf%tRxQcW^q$J!hHI!lCD&Eg3MQaZfn2~hlsgLt%S<y^K$w{^}S3tvc@jcvbDao|{xHMs5L`UyW1<3ZTF<UUAgPHXl)*V=q*3)R48+Gq#^}6aUj*xJMH>*<wod+Sf3k2L8;yHFf2(ZFcO7m*Q%A&Z+bYP1YKpB%jRFItIL&*3~c5OtCfue=wAlzq*ZuF;psqPAeDnv5(r%&vF$rvl)SziR<C~dsUute!M!6HVLAcKrMi`myVDbn=GQ!A4w+Y_Ws-zsegzlAh*>|x^mTuin8$%8cXB0&{vfz(HOYSiF8LC-QCSuA27UHUMOp>5ULG-xNj(mtf}Ce`vGHM;<VXGv*0?%-DvG^V(nC|^R54A;WIs|^fZ*j7H)GXVKN87<I%!<w84XRxF0YbV9q7+2FDf`z{te#c6zo`vfpF(8=nS>7?eG$Ri|blt}lQRvi1sSx}|*O$nFY%?Tz?L7lsHL)F<E4^zg?E_M*W$BRL7J%~3Od5QyQNka$Ji)KtvF0E`uQ*o9PSoxo`k)qCjE+>s+(t4hCA`nGLo?D)2TdD4qhgqp-s_!dIo>X!#}Ar=t@v7DT^{rWnPzLhB-c5RmwG#_y4f1!{vwb&E)V7Kg0O@lJ*t!jc%zm;!-1j&Az>MwWm99u6e9i`4UPJBUxr&e24AZd)Z|0*NM~`AA?Wyp2UC<~@*))w6Wt1<ho$ma@hu%$ZSfaqA&71iuI0<o{2lx2#{Rwztiw%2=YugS>ci>3DIeTp$;hR0C4m7(?W%Odn!Ny-?GJWWFO5+`OYhAxqBqv{(wV5h`Qon2pV6B}xY1@1*#q~i$r~F@^Hq9jH-7~{Kmhe1M%Tqex0vw00nqK)kf)l`fC6ML5Xf|)D$jdrBRnRm-0b+VTh>~kjs1eRfAP8t1%Ti;h~*<H$Ygzd<r`U$3pvKFqpX^QiHeZUfCviz^nvRHYQEGjfTeMmy4gk`?GHK5+?juxeu56xq|f~K8mh-!{9cS@G$q5@zF5udS_gZLs@g~loZFbHwRUf?zKFF}2Ua~5`2<E1Pk1Fbkn0n(5+8JkxPD=n5=Vd^cHFF)C@z!r7jxy-DGPd=1RuX4v>Hy1Iko!yTtl8CTAcwlW-U<lmnJ^23p_u(*k0{}uOEnqB+v*EhA%xM<roTrHyb)~scDiF!xdhi`k1tHSvv{6TMkR}m$EP`9>bJ<DxZyY1dg&^-OPAcEERVks4T@<d-{en4=)_i=SBS^{E?h{SpC7h<-hccBp1lI%@-}5e?}mU(iW6ZT(|Ey_Jin3(P+fW%7>iNnbQYmYf4r1(Z21Xk~bShZ%T_I;@_($9+5b{$I<V^WhlLbZ0XW3EsIB`G>R=%9G!3q`IJq1zK!|lyR!P7y>4j4ivUNfiu8#ywfUi(f;`ff=p*I&9?(?tE^{U&hj-FAG*@K?W1m^$>|8}g3|>8=QIZ_u^i?l)HiFLH7reeuwb~vw3^$AT>WU}?uNq{daaw<M)eI)ol;rql-)sW!G_l?+PrR%wS_e06NU%Sms9j(!dvCbehg7aad21W(j7VnZ@EvZb$5~Jfr&T^pMTEKOs?q6){IxKLr7e&-jteO`K;#p>jE1XFl79Hy?r_n_cx9`Iz)vhA78n!FfvXPd&*rGui?9c6n`jubE|@%x2Rr<;#tJL7jFl9Im4!L=1J>joWaOZ$e+D9YHm4uBFg|#y1@2)kG#sPkgj(4rxb#`Lr<TF+R0ZB$Nl{T>kg^XO1d@l*zZr4~vw-J0AZDPIlZuYAhg<`i%|`E1WRir5{LkbE<%Yva42r(-ft?$lVA2ZHK>qUFtUo_>zg~?oBup&kBw?TtT~{ZPxve50P^`nez;>5Rzs5PrX}rKQ5EF$>mY+o^TjNP!DVXQ%ixwlE(SpReBwhfrE;&q?BbhX?uhI4H9%&d`s@!k}iW?(LS5g0=y}A#Ks}<*&!CVKng^GZM*%eDTsDhyF-mKb3iW%uhA^9_4Jx5VY-pG$cb^A<i7dUIEPhj)e?k!Zs4}2yNaOQebG@H7mXx0ByG(|nk<zPgV*vU<Zj=Qv;^NppWluY=7-~Li^M<io2E12UD800bC=PrGVczk1p7C7OpZ=LxiK$m>6Z>Sn4Di5P?6WTqywYuaYZlNqE*RnQQ`g`EK$B?oD839@~ZWNTSoo~}>Z45E$s%da}RMooGGw|-C;b!`!2qCSiP|;Z8vajxG8;|}(gLHGL5I^OXBL-qgasSe$!`9*=&IGoJDGW=IZyH<r7E?kIF5BeReX8rpxmvsRFR9J6V08wPenKl3$MyQ3%qXP&I*1L1(HS(=Vv3sndiVj8!u?(a_n5rUxdrIE{o&ynxH{3#C0Av)nI_z#OxmT$kcYZ0Gm3L%qP?NVI=(M+tF}=dWH8#BJKjElFmW51Km(Pvp4b-EruVjIhhW2tP3IfM*qX9If<K^X&uq>L%e410d%hgW>RttU4WswXcMZ*5$~kYte-w5`y0KBt(K(x^RxsLZSLOIL8l3<NMxZYb#Ao}Kd;X+)1fJuFdXJTfpT-V1>YBCQ{JtKVXOG^#L=X3AsXJ)t$Dsah@=_J<>3E3Gbv`N_(&Upaw-Ry3f!Vkh<vDBd?Eai3Y*3^Cw7S5~AWpm%<K+rK5Y#KRDd5i&DADGjM@W)gUse;aI=rO<WrnPG@U_LKm9GJxt>H3N0dt^j>JZyAAq$CF3}UE6Esg-X!E4&|+^bV}`ejZdP}*&)QcdRO$@xEC|2byV$P-4jT?oiI`Ior?smUD~);fFq+rX(yrwU&P{a;{;<|tit0YFwAV!guHp_EscIpa$C3(-p~5NKPi+DXb0mRAwhjLwJuN$^N<#{7W-1XaRT>@e*S9ZZPK?Z~-D$u5cN1L6X;CvPFk{rz|yF*8z#${)V-hLoWhEuCfw-!qO8PNX!_u+5dVcJ~`0p_CPZxgwh83=SM3SC0<as`FvKYl5UHtNsfNqPD+{$HAT|_m50_rZx|=Xt*gosfEv5|4d|+ZYKkYL49#EClq~8&}K6C(AUdQpoq|<Ae^**YYm~Y(=%{bWW_obs-y?JU6OTz;bI!6BL?wqJroyo<`;9Z37icVg5*E403Nz7d*uSfo-$)!VA2KfPBwA_qCbBVP%)NGqJluaUPHew+b^ik#ceDfbnmTPI6j3-hgp_0rSqBXR~TvWG6I`%KCPEymJr2ha?+oW&UtrqPV3LGD`Nf)kgg_Xh4PiMgkFllXKD8A<QF^%zOd7e51}mR|Dw<SIn%mTHJ}e0er;@Zx$vHp#w7#}@_T~U{+dvkG}zeF8u{QLmodq&nhBs)W_8!Qq&&8oBD>afF?L)%{cR43#qk|2RfSBbEWI*pQfmeh6oLposs-W%Z-!Gl6EVdVr-g7)oT%~gM2ZFdCo#i#VW6#U0K*Qn*%ctoLL_G8ElyjyL#N;dJ25(+&c9Gwvx??DNYPVTgCF?Z$b_bEBcne>RURDqd56xr(o+<4H}a0S0Vhws5A*0CBj!*c(h0oV`D}?C;`#@0!N%ff-zgYFW(>N))aJfK9EV|0of|p#h{klT(c&FPq~!0Q0v*JtV@>|q0VZ$b{b&X2XnQD9d}*6WYJ!V&W}jj2jO=R3efEwT-J<x4J~P}=vXiI__Uiy-Z?z*@iwKP}9TFDrR`+5NCD|k#C6VU|Jzbv=EfYX^dcRaDmUi{J#bTPgr)0&n#BWN;P6y{qLBGFg0wopCt1h-!9A%B5n0A?PxfMZPH-b_1f}%1gA&ed2<<9mipg;-28g~E>_qN}+eN>RR2him`_%x}gvtm>|E5fnumBE<3N2732j+4}irw-4_o1-Nu5FnE1sL1@{ZXCocGBc|eRA&v$eC&AjroGM%;hv#8{MyZUvxD3)-bM5{S#5Vlk0i*yHXlJIZ8(u|#vKif9$0rHASwxux_O3^3u8zY)eY+axJ#N~u$a4heyRh4vLq8Poy@@cqGimem>#%y16nd(xDy)AqQsj06nZRsuDl==xeXNj@jsg9sh#$DNa0ketIyLm7Uc-_K0bG8t)^I?w_N~O&Py(cVCC7Dv>YKAM6**TMt(2s<`X|b2Eo|>w)UAW>xlnl4`CB(dRrun)(C`@3Bi?>lB*K_<Q4&XX7SaL5UjQ(r)Y~m*95;P=z;P0tJX{PiU%g}l6om}+=1s@z;yeb8BXN@9V=hidlJEmij>}6BHt-WMEkZE+(k^DOyzJkPP-bmZ!AFn=wP`P7w2(A&ZZ`4tfECUCtU;uwz@!6PfqHdu8gTDhhCSHHua{kJs#JC=u6Z=dpv-P@8Fb<_BzUnam`gzU??={C-$_MrkfVTnt|uEHNXr2@WTgan-H0Iu`=ZH*z+n_UHI%`Ka1v`@8xu-y!tQ*bHFPF-PFP)h%S>JF3SQKcX~x>@NFIL#UfmNhGT7;o`}PSSR#o(?7X9&Gava))q7=|N;8pgz@?dPj<p)h&?%+L82%RR=H<|!0T>3J$|y9xiw=yM&D?~c0$Rn_xJio$rJIHOcp|W}+F%PNxnZC^&ENWusQh5X#;)(0AY~SJyfz|Ds+>rZ9AYXg^6QBW0f~fyx3hJZ>m2N5J7Hts*?cQ)3vBU;1vQ-@UZV+h0P~IOhE8X_=iNG)Cf~UFK8!Cz`@=iqJ#JSzItp1^>a;gOGnQlGjSBa1lfi!I$2BB?&vohw5bL1KC8F|wpgfXIhIU`jt}G)`eRqzd3o;SVx%9Y#G$D#*iq`a~SM3Yf8G5tyxMFfVrqA%HR>hANqhvO16n(Rpxfs4KPsom3D!a&iGhp@;w1`IZX@GXCmv3W6$PicIMiI_Qt>lJ*ko-&1<D@())AlS3FW73e1~M>Q{T@Ebd8T}wEIG&d=8Ni6P8N`4BONXWPjtIP{!a9|2(4%n>BT1<>k$!jg*o^sPiU((?(Mdw^6M@#K2S){gi|4e6S4auK<+>BWt35bw_+RIfs5r9VWG?L96|*J4&O4SpQutKvPSSU8#c@c#&#ILjR?<*n2>U^7$O0*S94k*0%Tk;ofbWrDKfWIiUg+OKsokw^bAQ6b)2dvkKT^A>*bbeN9;HdBr%N&JlqDEk(yhbiaM|2yMjh!>!!NO$8*uU8Kaaz2g~Y=^Ozd;4Zwqo5#d0JClqKgO$<IYF+OWzo#Kfh(Fo~JQ0ti!^jdV8AR5Ps9Y}`aZVCtj*9oh9vOwx0B%|*ukC5MhJYbjh$NB8<tgR>TSC80%D|@a`F>lc2omDN`WBEyAqIWl-F!#;z#Z$?2s6I>Itw+ywD8F<c-t@dZ7K_+Ks%ztCG6WHyc@dipv%%&B#|x3lP+V4Kh%?+jaN{MNcn>3noGxtJ0$^or!EaMms2csO4^#1MjX5k@{f|uHxIE78uXRtWFjUo0tNgpOfE*J5jq<gref*J>)X~%-uS?5FbvcH@pNhG%fwlmp6-R#RA3bHAg_zAOx)1yXQ*ZhM_xfpEeNm*qJlkxQYzVoU+k}`Tb`L7RBB@x_u~K#N*h34IvULXA7x^60g0SGZfex;@+otn6E7WAJgM(k$RtKm^1i^`R4^h%Ik<2--sxF#OMo&c{X-vFY1?_Gs)=GCPZksq!gJgIk04m<`vXA&AylW@HajMfM5N@t&7R%`3Oe6Y+%0$cs(FaCJLI~&l17Z}9_AeGcW4uVf+j-XDy~PgCN|W(8@+w|<&N4mv#LC&y{~4Z|hRET+W#C4Gloit7@*=)~&h4$(iVSwWpdt199Ek&;X=5aIH;E0=v&^@Z*6`p}fV%q>0Wys7Mmd=XWh|B8&QS2X&BWLFVqA|lM!ohr(%%4UFiZY=x#IV$glV_60gSeNmo(9YrkbHyp7sfBM8iBAw%bg9aI~olGiK8~W7-=qP)QFf@(wX<tMq}q!#(6=T@#B^j#+<8DL(=A3;u~q_QzBSz*2!L-@5yA2q#SmQB-ZGFVp?KuwtP@GbgIAxyprRvcZnc!K7)m;m~XQnklzuFkf6c2QMu#73t4kL8hfb*wiKc1S{vuG=N<k#!I2qUbq1m{e3lCRkl2X%?Y1GC#zZI%0xJBA)$$f8+<gbk%Bf{EP~cm*4B6K3?7xkFqU^P><vIA0Qm{3nC5zDZi`GRm;>M#YFmO-2IOxPRszAUPpepwz9u1eTcm+m1P8mw4a(aOs0S^AU-pQa&k@%<6(x4qJwjHeG~6`D1(gbO#UiR(L~cXgkM)FZ9sz`MxYSW>0%fRH$k%>u&kaLsz5zdjhU<wyxQL8d{uQVigOwFtWr59|9pJJ!qCQxXE?o9W-J;LI?I_p1{w$vu{S73}vOOU2a8LipM(mp2@79o@;(hF`L+^wE@&KW=!9cfg!7BeWl11g`U}K_O{PgW&y^=}R!gv%irL?^ft(pcW0w@vfV)dz+AjOOykSYQ=n^g@5PcGyPnoP9}DzAd`=O>)e;iK}PE3T~lvj(F**dMs9DNjE+E`cBRY5QKdSkeO3i(>PfQb~>_20XyOecDILy>FU+a9ky)m6>g=BfAdC;e+_w@*dasr2RlR$9hM<?=AL}aJW-9&kjTQbG?gkPT8=K{kPN62lIYny#t<-n^#Ym18Z|aUVg1;6tZa=rKt!P=T!i;y8t^xnq&neGoPHmGT`4EB4QA8Ju>|u5t-DB#4d1j5|T9H%E@Ylau`AhK^%MWX;<oNYH(OX$}yBls)!o-QMD=^;exJ$g(h>_CP6>MjeFQRh(ENpeO#_{sQjp~aD{?Az;TcgtH+)OBZAgX&r3OokA%6_ZUh){rtgo4D0m4DRm(ExGPV4JL9i?KUN}GWx_$xOBZ!S|JCl2B!ZY&`Lco3cD?@Ina$fP$4NF4X3<O<pEMUD9!GZ|ZWtz?B@Dm15a#P=q9wyi1A;qE^@jzH@FWrF&24aU!6xE#l;|^vuWia4EfIYbTKp&J^HWb-#kx5tKlzYFtKc6jQk%HWm-&L++p>zZ%_jTZa9<>B?(wRfA@i9w&7p+=gBO41eF3V%tVQ69UR{)S?S*`(K!=#Vpj6Q7|-cVIflr2A!Rd;r0=8&*r6XZ~p#JZ;D^r~`A<g0XLiVc>x%IRdJO8fG~Fxh^B3cd$^XkUKL*_T<u8>vizfuVc*%_!<D6qf361Lv=h_~dCRIOpm-1cmwT8N{n|_D?PtZ(STjT5&oqgcMDb9e%kgf}1ibah|my3xt8lJI0Yjh%l6b4dAQtxm^eU3`p#&-D*>wmGcfM!LJ%UX<f_OyR=6<(4CR`&s6*Xg?bWr;M~?1yaCU?8Yv6ZTc<^h;snhyesz>wSR3ye(Yh2wC=D=zT3j)EJf0RKh1?hmmt1n3Sqq>!m|s*J%IrEIv+|ib$r{_ql6iyy=uFhI0eGuk4P8;yQDLB#TFrgQ-C^$MvJVzE0VRrZ$~)|%sZ7fno31RDrFvaeMA7(nRE4>V0=H8IYT5y9z0yevTr3po9|i7hAjlyF4qy&!rb(i@0Qe!3hR73kNxlLfTq)u|b+&mypxzG2{U$eM+${;8&LL8SC#`fKhv&2{aF{-P4T2RfO(<OC_f0d(k+0R})gtv)tr^5Yeg|@{<#)uxcb&aIF#PtthXgu@YP+t2Kxp>QHD`teot5r8q>MiX{tTw_bz9pTEQ7^h9gv!qvi9I-=;A+L7FRVmZpApi$Z*y{A6XUcZ=w|%F4&G~<g8zIrEMiA|0^A+$V-i+9(<Kq!v{5C>VpGS-v;IdR5!@T(i;?Qf1Acu0z5g?I4F%)o>+El@5y2xup!zVj(Y9CCJwHM3o>bM{zO_nqyNgT*)+k$k#u7mx5L_7iOV{TkaZaL91O{+>!o`as5HGX`C5ey4N4)(+7b?|(<p&V%!DHz;Unh(FdoShT~p_tqU}bl1uDXslS(xmw&3yrY}OOQWSU>Tea-0lzK`g|maW9|;<uGqDer*zI<3fd6KO-DYuun33;vD!uz#sRQsd8cY_Qtv9|#xp)Ru;ds)7&Z?GRIX5FJ<^FFE}}M2j(1*dhPV9o_#Nz>uzmSNo{B7bcX48^hLX)SP>N%(}-}NY;LH<X80sh|EZuhK(Jh>}7KG!@)vy<`P1smaDO6oQvgcX-z)W%JJtuxB{e8I;>-;^dGOP;EKGFAt}Ktw%!r60B4k#mBucswZrt*?-TDqy%NB<tG1ysb3%dfz^><eLia+^2aHJ8i1chSy$4!ggJWfb5;+>e88Xev@I?|L8rIqFoXqKh-Oq;6_`pDxt6>PUJ-L0w24`I75=ch%XR9c_C>1nA!CarMux)ZK&Oq~;P8>x=N$1Ey%_W#bo(64P>{B!!BZ`7(gIUoNv{f0Dx2$Z7U(8&z-4u>1to})1f<gLYiWyHlC*^rYhr8<g!b#lv&?ES4Z+!Ty&@j>1P5!`i?RTU7%|``JCXRM3zs{xtB+yaoq??M=i(8hyL^r!@cphn{;cBYY*d3tSrkX+O_}lZ860^+HnjN+;6(h~iAlLQUyx_7sfk1kzlCWS&i;fimB@u;3#x%5M2O0zNBRx;$;%ESSG{QM(4b2x(lAnQcD6$hL4H0Hdtc5xS6IEf0;`tDYFwbqo$!r!zZ}lG;>&qqYtD<4}bObt1<W{ejW+QHN4-(6XB8SJN89>>ey7CKp8T=SyU4Jjvm=V+89v!{KG`!(55W>h7zlY^B({t~vlEeO+RJPapO(GUjYCo!Xb4_P{X@VFVQNGS=X6L=(F?VqTfIDfDe6SQpckrlef*CfnhbKVx=x&k#;ZSGtY7`K-&cs;5#2c?wjuEt98t=q10#9J$v#nKEBV2<B5XgJJ6vWD7D438p*1u!q@q{tsr<}}Q;Hes1tU)Zf?kZkh*$)kiSDT+^v%_db75dY2RIvX%KD#@pprG>dy97}PvBh|R(9ZWDN9nLk#w_UkbmB4^l0ON*GX#s4d)E2~M>omK6l0aWu4@&uZ`I#9b){*vD2yt01iFF~_VM1}8(5JWi?fQ|%;zT{$t!!9tDQSbdCd}27TdV?xea5_dC@3Vi#wf2L<^oam5bge;vCHv;BS5Q<s+96r&dtR@4$zn6b{pQrzd65yz_+Iw2W3-h%*EtB^NvJu}dw(UI1%RG@cFIesoJ*sN5#emhpr$Mw{Gtguq${&)>+QZRLDLB{KU#1Lf4XZF1lQn6Y>1w+?pVg?+d_KvgLvGD6A^W+TJ1wq!p|LmIJkSAU)`D{7aekbM@_59sbMQ6t7?7P1$V5tBfJd?B!Yew=mW+X)#IdFVN%^;m~ysqMMX7dIXk&t$&@C2bgVeLb&B+sdsUNUwW1ruR+M+vwTMkug)_Bb|8?n=lsN;lf6|^q==CqZKTuS5tl4IJ1Qmg6{Jzx}6#5yW;jg@a^?tp#JHwL~7DXdzKS}9GMGYZG^7f(50m7l%FuvJs3Y#8Cs1GMYvIS6(2<d>7I0rlKF7Z_)UiVA_=tdEP{hwuWWzAxg+$Dn%OCne>H&D!L>%S*&Ls4*w2Q7FCgPvFkTaBSzcd9qZG9zOzx?{O_|(QZ}Y%`E6-QnalXDC(iA+eg#$Sf%)fK8k!)&Fxax~spHVnva9vh{*EgY5-V^U2O_kOn$F*WW$HqRd<pqI^neQjzm_%hCYaaulO00`BMncwm1hb9=YGQ^HD~CS2{IwtF%t8N$&Yj@=1GwIiH?H<;|Nj=?tq(n47b237t?{2GIp85(2ORNvm^%}kEk|J#`ua<MNRSF{s<E#6b?|6c;bCF*nzozRg7w6`m<NBD%7xr0$3VOStQ?vgmfR{DS@^4JRa7WKIg2+I2dRIqJl+iv?<{0tw63s=E-4LCG+~<ej;$BWdaf1A`zVyi+Ju?bJ#|VH)!JVLT&nGq;gGw&y_WroYc85fKq!t?&D8v8B;nh~Yu5z;Ws_Yn4ag5_8Ww7MAyMf?64k|Dxd0~%)LbWIE;QH1q4|j;hV!XXU_IbLivT1)OnvAE7e%AvW4A>&mQjiqHWHkXX8^g*i){V9XJXVZVL-8&9Ua|J5{OzN{0Xrm2eaUbZ8rD7L+Z0JT)_1ZDR9L?r^N%oa^Y5gutlRyW2vTE)T;F@`YIuLMjvps2Tq4WJ=j~gHX8G#OH4)K1!+O9;Cw70r7Ks$;1=ssFM5>$8fqj|r(O@Y{i(#A{e&!QA7as+l51a=|CAn3V)4%rM0T4=9G0^;R;Xt2u`qF95>;nP|NQoYO@qKX?>dR!v_Kj7w#X8(s?uUZz<$#%&?R;c>0Trk7*&kjn1Y)x_`jCvbC8(yG60~vSzq;dFcLN^5DP|{Ws?#8aG?hEe}h>RtE<bicJ`;FUgpYCNtB?Ra{^}p9+>0NM&k_6S=L}lG?lPQUQX~RX9%pjon55VQGLY}@ZyZ*K#d23sRX+3;Nl=G--J4Iox!8w7xWsav*-wUu=pNM!`CyEr)k>c0{_sDO|~`8Hck>z9XMw_8@W-i3=Ofv;^3OGm4Rh$#lwHMedXrRH1$I14j8+I+xiZHLV4e@3q(+1z^^v6w(({%Tx6Nw{s2AN@OHKkGb{D=p(BmaVO>!ub(<6P*2my7oUX5Em+>_81@5k{he8hW{nTaeX!)=bqDG$8JVqyT$~!{xdL%CSMhM<~eG7c632Sw9>;Z;m1BAw#gbXhsnrqFjq_yVhx<Y6CbQ4*@X+Ix3K!!ec8kFBqj$NleblY0+#feUU8uZ-L=LS*%esa!$-qKnWp!M`Po7TB-9WhU^ULc%a=0L*f$8x&+ph?=-YN+!bVZg|QYL;%&J_%gpaNnn&+h*t1n1VrFspY=I$*Y*c0Bu_kRnYtKEV-XA<{!2NT8haX&OE?rlCP@~<AnufK3WYgy0D-+1#pHf$~9tMqpkEyHPlt=dUU;f6@))GRTWxqn@SD^4BoZa6$9u(e^*q7uEU%dG-A3c{1@#`X{LL)T`K$maC@JagPEbVWGA_Y+rzFR0!aXnJOZ8k+#zRPk?B;wfES+4E1f^Td!sd<cr3cy=A(I?w4o5XEyM+5LezN7-+W?@0GPwWhA03nD>%|ibgH%rSuN&j!4c_P3_y0ylWVuHKps5D#9`JPan+4NEU3hOV`_xn@`bXSV~JD)B|+!fusVM$;KRU<iC~2upuJEPv28JwirzQb&fQeRs$wx(glZgRT#=X>!h~h2!KkcC=uUJon$F0k9SA`M{azNSH>G3Vdc#C@KNpc}+xcaL3bH@8Ci#vENAFm<GO@3)7H0IX4341HO%*9$f@XcqID9X6QKoOOcT^P4{-Qi|n20xGgBEewcw1ZFSDjAnf0;j6$N)<#p_!kg;<E>9XZ~132-@B$*FB($OZOa!V5`mYTk@urpbk(1dc$^|WKSaybB)l8i{1t2uh4cy>t(QCT91@l%+BPzDIJJirc}e%W-GSwjT^k#%oTtG_pKm>K&@#ek!4mHC1y6T%kCHmPp<A@r!)_{Vivd;*2bd8Ba;MNUs#7+Jf4Ob=02b~%%eq+Z~rZT$<Ng+y@UZoiH1qAg=8nj_bE+aLNi4`3E^|6Az%|wQMS~<=yP+J7Xpc6l;B9`R^s87R%Yv0fV?0BvYm~wl(|pX@;xX0j<XOMMsUQO9$C$)XM*tot0+s9l?L7{4ARY_zg9k@nVK_q+TNnB>NM<|r{5-e;>^@ckDF58I(4+$lav?a6XgIeOGB69kuEBi<7Dcf?r?yY-ZDq2Rz$v*NAwUak15Kq5WuoPJ#X>=ap0Z7!DCC&LGXXmPThBRFAdpnSqKPd9=K)4BE>7GnYA|$r$w+SFl&!xBjld24WT209p>Ii_#A{rxwzEQc}c7~dbx`;ORRdvUY#hVS;)A<!|<j*2#iq4P33?IIdsCnSaoniLUAuIUc>lD(AlPQagBCeo4%U&+ateA9W89VW`RB+tX=dp`pDARN0`lMRD;VxnF-@9HJ_rJw_%bdD;kF?fgz{3Gj!m$m%o}4mI<5%Ys<lOAImx)Q(PlZhPB<xfXj#o84F)`TX6<!HhOQ`Gm6?WI)Ew9&1P8Y$>IJ*w!7(3Q^d9qa`Z&mD>^pLZ7PeQ*H942<xQNY8?u(<Gb5fB<wy}gV+$JjyC2;^L!Ge`pd#{jfD<2eJ0yxfZUG5&{`!dNgDr*F;0el=?Snxk3%6xDaI#lk_c61J8mBNCGZeDSew?^1cwZmXiT0%x3c}3u1pIM-QbUB589%`??>UTZ;{1P4!2Z$GJ|;YeOoiC8My^pqR*K1wCAoDglUx9#S&n5jh=1iuAvKqGO`If`Ah1oqa(-L^EvM3Y_wg<yqRhbI)-x2dZR(KdMN+Upd%v&$71vm_Wmzv$GxKy5N=?S$yBKDE3bY6QX7|&}(iN!%<v=zVVUCW$m%treX(3A<CWxC;4uAwQ;GyoL5hVpgW!09?aKe(tiVF#{wweKr#ZRvm{|w)28gHIoT1>MjE}eVHw&GR6eW>qDm`qaTkO3{WTk4~U21Y;?7g~VPT?0r_j<O3uJE~ueE8#=hekMJBSics1Kl*}H&$3%<o<*85sfQE7Pn|BnM)uUj840{0^5z^_&oER@a=UDC!_O7vwpzyU`voP#_!P}_<y~TqWESpDY)_zpVQ08#!c~DoW#0~Bd73E`dKNaFfE33h&VFLEX#h8R5)8`&7>;#|t|-wku~dbzr<boKmDdC(ADUdM%CzcFO-YVKkkI$VR4r1-;X)|A*`riVIlf(}4vK4j%BUW|uIl&J5nW3Di{HP-F@@S8_ZDeNz9l?sAl`=<Ud9k%7Z3aI$DYc#MAMF42}KMRID49Rik!aWj)wQHb>}FqTSOruJH#aQ#n5WNA$+Ch?E`!!)dVW3X6uLvM<>)rHF2{xI&@`Fk3vDlL0f_Xes&X>K>;g;$VutA!Y)Ln8aN}0q%}Lns{g+Egzz{&RV?Q5=BGk|d8<Oz7mnaICBRY}qcW$U_;Ixo<ndN>iU^bxE)kW>40z2-SN1g*@Tgc@8tNY0ySY~9qlmcao(F{A4Wf))P+m}PoXxGvjI80aomIx2kM}w6Wxt$QP11-PL|33y`#d@X>)6<)eL33h_$G9^GNx>(a5VvCr6_X=4*gL)et}*8vCrjaOV|n^#NE&pp@7khUl*#U-GyC2-wijf!zqd?B#uqbYVnlD*w(I>valXBS6|D(%%|itw!Bi*WQZ`XGIgPhsbfj-Lc2AwYLa4}UO`<MXJ8>h2U^9D>UpGs6%xy>#M{ng{{*6^@0&=Y%vqt;TB-O9HQJ>%+C^i>$qF1j$pt<5s~+O-J)ESzmlF?9jV&z1^601X#Ti+%RRfyLHIBCLd$@D;xiyQ8<J|Ix)}>cN*iBH-43uuq>bXx_fp(+5Jn3VF1R!4PoTVwZ^JSoo^u+1wUJ>iUS{_2Q6Azd_{K@)}%{`%lFT^0D-S<p;qCexzWgrDVJS*4Gx3H9durw!=28YIzk}$c^`mJKce;C_OY&|pHJ~WvqW}S*7&ZZer<UdHQt`oE%;01wQY2kMKcL!0}CWAB}Gp68dkG$YTyer*E)v9@1P7My-DgLFC)wsm;K#J*f!wtKBH1+z8N&Bvn-Z5+?N|VmgnD8N(F_!o%cvragr7eAI|1m8Z>5u~vmXzZLo|F*RJ+dVdKjcQ4_k6+vOwIn8HNEPNf+@--H;9fVU@KJJp!B<1<1PrW`I^?^7m+Ho3LrAqKUTJ3w@o1`3>62hKqVqbj;^iI*@M4>#+xJO84$x5u)`mT1y4nX3hl=w3Q!Pry3J<jdd$^EP>7<0{C+1M4BeP$ED6$Tfp<gD%MBgz&v#1;<{lNXtaNl5@TAJVwut{*o^4S-d}gS!9#Mz-G2_T?q_s%lQd6zVddZP%b!h)f|Ig}w)BhN1?uFLl)e>E4%Ey%;3QZY(6%OuaFDf3q_YSFDzBg+IWB7*ym>*SZcT2Uf*(m8fD7{a0fm$nFSTq!_^u8%1<oK^GO`4n*nV=#heYAi#L9p-0z!5@GOjhNzGJUFHsp(~O<P&NP<OI2WKFBLJ+NPjbwM=5pBX&RxGegG^%>NRqJl5L|+|)l7@*!;aJOyu^F-*NJUGSi4pfFd?P|6O?8~shlr>CANkMVdw9gGr?6@f)Ul=5UmPghPT(=Alnex3er9P(QyvrZuK%?}!Y*<M6Jln5xL-74YFw6VfcPF}z59=))IuB!<yf;x^H1T9Y@b7?fy;%g~Px;oqn70$|9T0qK><QF}0=ZOCgpR@diWBmR*r(}n%MC68KEc&G*vVPE0R1(OzkGf3s;P7~puiab2h8XVR%B>UBK4VUp3*%-S52^~g25_}n=kCjs8BE(*sOvyRH_pF^5LQJHBMQO)WDd`Rsg?rS5H<=T{be`D@f}zSDwg*8k436+nXeb-uAqcJquFP53r18c^^R(SkE%kqa8QkbztppyeQGeeYP#1FRH5bF+r8<6pvFLCNy&Xe;>xk5<BW70qu$BwaE@Xmju7`mK*x4A=Er0Bx$*BhQ<GpuNMow^kz=X9A;XKqP2UdV4H7SC=<GG{8@t^p<e>6Wb#E)xraVZ7VoXPfl7QFZM$lA04HV*x=Lwo(hy3vri8!TDVkWom{Q9QcmuT1jbP*icc(OaOSr!vMf?C0yLc1(G;Sm9(Got}CLSjNK+3|BO6<Ex1AsZ<(xx^r7@SbVY&Yyufxnu)`E$&7DtQFYIU|C&vBgv_o3SS0(^afQX>bvDLUkRuUw)oJ0yYtW~vnox#gy)|iKm!?ALc`^4Gfcxge5f6pcVWUVNWkxO$!u0XUvWXykS&-{TJ6>~0T7kvC}?DKLSlZ}g1Ui{G49J)Zl(-=kAy6?SdXlKI6g8sWp`&tylT|#NTPVBhjIoi`>KknZu`hs`ZmI7gHf<X;O^VXpn{~c66<dkinqDai5%wLBHx)Nl1w}ghldn83IHf~g1t?z)GrfIWgo*Ri2GNWZ*Fz+XkmB<ti_uN;W2MQwfp^7B+s?Mwux(!TjL2OWD7m3X$_mcA}9~}vt{ewwLw?-+zBN<en4{zH{82%GG461lN4snUx0P)Zv$9jCB|tg|DlUaHT3u}Xx#adm5D~r<!E0N766{`dXav{6OWyi$#fRUrnrV%{ini<ylujv-s8=mF9ahG9=ToA+Lat#=Kv$h^`^Mde1>nC$~;EY#fj#Q`yf)B*up&<=_$Jl(U~c}<bc$FYmk_H-}f>n1vQlKWoxr|fP{O2veu~WLh#)RHi;hKi@9dx$IJQ%d{++<MC=Ywu)6I-&^>y0h-R<Omf6*;Z3h^@sD|Y9h$6tKYXk%-OA%Hcx4}V<h|ia`)sl~l%ubIT0le!_MBOHMd$lbLP)f<b5D`E(Gs*l|NQOZCRoYiBC6c?sG1E9Y$KQSQOU(-^c>l&E0TdfbaXji7hD!8^cA<uMBCHDKv2#|@4Us1u1hsDY1Y^cBuswJ4o`DKrw)L1q9f^3Hu(}$|sP;?3KrL!GEb7RZn~30kw3DSh8GMNvIezlNE}l1(x|ExO93vaZKn5;>9}&3KhX5vUS2!DHZY`?&05p4XK@y#zT^a)wRv)alVskLfxxrGR0PQ0rAB_%;0IIW)Q=YaL_!z6d^h%}Ed?|6axnt>s9WGNj>9FSFElE!36^IX{Z-izi>}p4PrQ$H;+Q|JUO{$lZ$rJnioi6;RGU=bt?iY5@Ms~zu!3qa4@{dq(4d%k&{qe3*E3|b@f<|+i?;&&f(ui@n|1Q+5(<s&1o(9cdRjLtu1Wu!vtd@YSbSoh8i;)0;E6b~l8JC8`{33CLz(tSft_7@_;`|cs1ySQr9{aAvV*3W-rteR5KG5;gx&R;tl&>yLD~h&N!lxDw=KU&#;L@()oWY?{EqN4%wX4-y$%{ig6g$viqFWOr)<rT#T(HD&EmVJ~s)T7D4ioE7nwQ~HPMy_q>5N%W&vDf-1d8@teuHBmc0$vtHz?IJ(G_nK;vYJP5p3|nyZ*l|MKodX!n)n-&{VLO@3yxJ<@Lqla(uDC1Di%phR5iT`YqPwS?s-X^M|lIFDAEct8kue_ND4qVWDGa+?GkB{@oVJF`uYjphh{ph1oTW`A1@M5W1||1SDlXD|QK~G_|v~Crb=|Ax8#|a{urVK03X@aLsvbvBlU`neb!F*IJg!I4guv@%ptrfeI#yRREqJv&W)wun{Q8JU!Fn!QW7b??i4dwmH-<xjp=QH_YVzx488b7mkA8;|XWTi(7Yxv7%5CbV~(MI*zftKEYS2yrtZ5jofR8xkFlDrerY)iV5CV*Lh^;&gj!ekt?&2imwR2RYoQnte9^f4P@@R#a9N>So4|k9fg;yR9pb}%l#>7nAM}r=-_p^=}@6-g_UL|83>P+{{>Ff(2i%#a}5%%h7py}F9Q!kXSE%_bi+RZ9uq*o@g8F_>YgF)-g#j1dG82Z<4e^y(Mcqz=4HuOs4Ci83dvzHu7wh*%iG?vHo%shKvr_ZNe#cH{~4+`$yLkq6CelD1A0lSlURZ)<C7d~0SsdCJJo!3WsJpSyhvSTI59zk8^Wak)P=HzHK{#O(T?VZ7c?o4IXXPs-?@%is=Ht&vm((Qsd@EF=0Yf?%6Yj&;z7gkD>EL;jlWdoRbnyjlRnfFi7`Bh9D6VfUdh#J4EpX6^lA_v64|ja18VZd&9tRjg6ohAB$c2wI(1EiJ&w;c$YnKh(#cZzk}V^c1X`(O3sp2TrV6W=M;MkWLjCoyFTnwWI+$Fkr%t3W^?ZB8oLHo?c(01f%O_-^cRX!oIUZjzTI9D8vds~4(JDRd%K*E2g3%d^?H;V2hY@PklWcY7j<;BHBE}8ii)R`c!X^26?Ri+0O%y0~*_5)hDZCz@otDUYM`Uc9OWtZKuKYdK27fw|J9>fngoLsT9AlmBMN&fEVbZD(E=AeAfulXCuO}#jLtZHuo<}64axUGR8g@J%E}^g~zi2$yU?=^lRwjw)!`lr}S!p;%?~gQggJjqr<#YlPv!^klc|(|@NXx~=lB8Ye=f2508}mGC>2qA}vce3V*}Q29o)I*t(bVI>*Wc^@JP04xgA}N^;DMBFC0lX~>XN0fWKo49^(W~GPBHi*a3)(|hXEJr)Df+so4}Dk!GeY66ljFvf9^u^5{(0JL>UBtvcuyZL@Oc86L`Y)8bM_Af$?~{s{8PBn+Q41Gl9_Ouwd>acB3s9<Kv9d+b5QJybx%ii1&gu=UN|v(JYGH95G|_4g`neqXqPuBtS%iuLB(M!#cMC_BoSPN4J<(%1_&~;!K!4*cHm*Nc~Sb|0Jdga89eNFmq{B>sR<7Gkgv%hfxW=0cAaqnb~g<)7!m+8HYbb`z+M!Po*rR<L@Ijnp!i7k8$Y^;Kh$-;C-eb5H-=c!oMoSAYtf8VQz6z2?;z0@FDSDB%%I5NKT^;o|IHxgVQ0eM!pdy{mgol2SJy;-j6Bc)b|NlNIq3s2;zY5zeRxg+xkYS7zimNeLIu_pic6{{@>{xi9*`&tNs?6dCXrb##sM@@QJITh5)*A7#6=4EIc1a&{sLs)bnFYuC@7iDbOrDZA3HOO__>frA%Uk;0L!}%2L6hQz`6;8i2{SJ7_A5U(|0Z<<pf~$fp-^Xh5}9zVI$n6TZ<2n3tgcToB{t5$w2zd<P`1#Au~6^I_4LmTF_V6}d^%cZI$VcYT({%vDxkm`4m4C)AcgBOR6~3Pmu1<5^8{Ys(<N8>wMrarEA*3EjptX-Vuf)V(5j>HuN0NS=%pV?W{Niv7<o;&iqC^hO?iRngliIfH<$N<Pdy!ZO3fsGIAFfGrI9E(nhVirE)=k9JNT3ZHHZd8s%JW@eu~arnrBNjLw@{l}+29_hgcKq1l}`2XV&7)pkxSL^~VRdK-Q;g&wo*BxF`J1pWIWhaDc9`$Ed%+HQ}<KS6*$bs>1MgBr~!(<k?N#jaljETp&!)Lp;XVF?K>8u1TX&j{gq!6y9TP2?C$ctXKmjHs?WGcJ@iPC%z9eJ8~{aWx+n>m7d6CEpDyQ4UVAJ<l7z$uWlu0VZqs<3A`MGql*)<}qkwV?$AQ2^EAt>Ci=ONiz}P>6C>g=i7rHKtaGj$7KX8to-|0UsCs&}*V*02U^(_LrNS<D+*4zB~(&*B3Sh=n@U=w3}Z7q+W}U&!RxU<-2=Q!$B#Ghvorsc{0u|=evB7hd^;SBCu6-pXbzw2waWAISW$oN4GK}-eE=*Tf=+Ic#v5e>%DY$^Vi`Y4ml|EcTyIgFN<_X4I%O#=WJCAHLf?QN50~OPbB;9CUgY+H(qwAsj31Y3ZouMCFar*0qnk1!~_CixTX(vd}W`H&%*wfeFY~zWm}{}7TT(n_lTCb`dNKM<IJLxJi}7ut@<>EFWL?2+~M3*bqc)S$;=kpD#(*Pde+PsEcYkQnSHLdD*)f%OMzINI4MTPENnS56u`iB^lo1`|0*c+f5OT(T*T_W;MD<H96te1^wNDtf%kOIR>nV0G(v_qqH%lFe`qg6zjtZvvSSnQEo?ge@Mo`Kq0B~YHI_OH3k5!RV-P>eSwLk5%DQcRx`K-$F|`MbZ1ehjkbl|?obpcWLdk9S1(a&nQ~b*p@K<UFcD_DB5K!DQXK~&UyYfbHriPK}2cwY|j!Q&j7LKofnA|gKk9KVyK{ob`*8K^E?;I<Uc$Bv9<6&9hIX4G$PLU~JYZ{aYF%l3}?{{Fs%gin~$akxiplE=<#xW@mr9Mtrwb+CN#obYmMqkzqomWtx`ZpK>VG2NvKFO*#69(Z_72X3Aw;eke489?rBj!VhQi+!du<se$0Xsq{g>7t}iDmNdb$<A2g?z@!yh5ny-$c3-noy_$0U(DqoqVdgjP1^HdXN(+STS4?h34<G_tb2R427-}_Iv~URi6ol^H5~189Rdr{o)3SuN1#7DS4o@ZQ3GXy`jD)?1%Xz8>#_9Aj4!?$W#2m8lqF58{vFNu2CtriNp@ck=uWL_zs-SzQ#tn=+V>@&!*Qqi^v?<k{Bn2Y19xorT}wZ1t|OZ85`r*JcjnzlX=u=HS0QeMZL#E&rBPiwvN+tpZC*7YHsoTvn}q-;tz!BaFPbK9+puj)+Z&X1nz`D{@|2T!c)#sj;zbgT~6+BYI<#)*7ZY1)#2^c6(B2Ov^NISyt!bPu$36sK;eZQ#2^2$-nAJbjQXYwZHiFAA`lPb2-YqM6&YBcp7xh}=fcvAs(`_|8%Sz5PnjpM+b1nk2`tzKUz~S9icENEgXgg9`Sy2QuU&ZS`g2K66r0#ywiNmoR)~VqF5~)x+C*o^wxT`lutsTQLG6q`?Zl3Q)zBW>&PX~~IIN18*0fb~>94P$#0_dD*KM`D?yw);c&@D-ny}@Y?sG@s=F2oGC2-xDkV*vpNbWt8J_Kuz5Spmt7M~~Wrz3Kt@LY<cUEP^zSkbcE(17ggB16|}XD(Qe2%hH}?qVT5;%rBcJHXxMZW}<cxwudLL`9%Ubll}5_8O8ukTH2X$&v6(NYVg~1s`c~6K(@o>L@!4pZ!lYf2c%rmod#NAewCOJ@gIjflZM!!wk9PlFlUA3(AmBYO;DLV)s@;f|U}OC|XfQ`c4%J6G$TPR7oA8z{Lt$+Z;99MI-MwV9yU976+v`sZ0yirY&fm&9%}3M8IV$@e7*}?nabw_Ths%SPN><HJ8l3xkFpnMT`5Y)9!iljdj;~-UF{p<2@$Ab;I0trp*P<H4myWx<lmxoHOB1+GR=)br5eJ0ui7~G6^t<3!&D_^z3@>!n`n~w#3BSv*k`|ga}}_LiIo0!Hxww)YD+|5$<8Jm)Q8HZ4TGvEC<UH!8#W2M=+_n)0bd#owyT9_RR5AfsQd}U<sy`1+`<kAa;`&{xo^sN{uNgT)t?`3AXvn<<paB72`X5=V`1tjSEjIFKcYA9HO?r8W|g~n*x?faS;t*9!!+StWt3?+nPoYOIZRDk9_Up!^^^Vg_h5T9PNb)r2fc#jDO|m|3oRv<0aI)mYa}`deeEZ8rG|JXk`)+{zIXOR>`abN$gc<Kv6I7%r*C?BcBff?j|SpTN0v}DKP{MK5d;am=0SevMn&E$Y)3s_KD*EDA6Lb0Az-R!84etzThTu^F3sFCD_ny$L#wfl66PtEE19M$s`cEOAJ7xHj%GgLY01LbW7^=cE8LJ+FZthocMOoFC!Z$tR8d4VcX9~Y-injQOLfBc^EpM$~nkmeys?tg=Z^#)lbyD^9-(KQUN~T@8N$H-id{1P#@%Q>0%00PYt&Vrc^Q&4CVUce1#^en0+58?*-1<=gXH;H%r{|QVQ=MC_{Tm2r1GUjaP>Z);X+b(vupPWIeVGnW&%zq&fjz!ZF?IB&2cRg0vS0$;5*P^l4DoeX))n_G;4#m%^?Wsj4xtP#O;Qho@8iV3=EPzL~8x^mJt904NWuyJ-lnsICToOdPUXR-U|fca<JM&&kq#x}3jgGmtf%JgeW8yBC9Vn@qM*c>#|kf~!of_VOjfw{2wqtRnRTN9zpkCDmjkOApi_l4^8x?QE;9tc0h0&8S!({~KcU8yIpl&XswpCuIH#+-F)pB+n<*Sb#9KVyS2muq00rv*qO)0WKF8*Pw1AVUa2^Xr0*oi&T50nGcIK=RFbagrWM#$f2?~bUFa#irl;Hnc);uLDlu$rRTZLfKG~dQKvf{d<RDOE~vpYHAP;DWMoMj=d#B6uehbL1qU<&tx}7rL^4uvLJ)iU2tkl@G(d6N0Z^ru#aJ^E!wvUfrZn&%GWge=f^qwVcsFQde4ms7?qc`<$0hf%dbm$GpvH&!MMsib2`c{gTgv;}xa9!UddhSjb#*V1###!yD+I~jjKuSzNdw9mGQOj@C3MH5ssR~2Kk8JXz=>%4##?*G#9;2R(>BJGI4clzottD!**<8scMKoYV$clwYj8_0825(qZH(sH&c;WID*rabZMTC-2ifB?+RmF5I=2A!Ws42LIi7t`{gr_g(UJHSaKm3kESO=gK)w2tPNw_kMIVF*dE&t!V+1f}B%B_a68o4hJZ|V3e>l>*xruvsiL~jC2*Mn}|LAvMWP-J<`-<=N9Cgr6V9P=Rt%qf_nn@D1>wUC#PFc_(usG5Nji(#N4lH#ns-O`&<9q>_Yd!GToKs$Mz56UN;8ltH%t4A*QPBP8U_|%L@UQ;Wq3tgk*2bs)5_nfoA^~yy7|GsdH=;|rguGAZ<kQdQj|x25Da#)j2+ju{gKr3C9`}!(R4pL;+G4pOq4BxKKKyfp>93e+pz31Fk>aJq0`_Aab?^^#nPoV05b5f(MqyMo4^~T+cr%YO10|eQw2mGNaEofH#QWw4{D6*-S6<xhG$^GX7w~L37lvP|aKuE24Ksz2OEPjcL~_R0ZbDBPJuZgxq=ws$&u2Uk(&6EIjRN2-vRnNN%6Nk{>`kq16~IgMmY^Ai{*gz@x*1K8&3~(fXjiWMZXYUOuh-(1GBBCt{R@w4lu5a#bRI|3z%imxpaId2IblP=tMqd&8+g3za^I;L(>R-^q6Z!x8JB8X{ej)0Rg{^K(I`U%8aa6+FUgEke(@w$oG*aFf5J6=38kM-y9J{Ev&}*+!V@^p??wrJN7|pgiv?FNSR&85Hzgfeg?3GZ^7dvgbV^(gzPP(unnZ?C%D@C|sOTR2mL^YD6+33yqg#+%cHMdCV{}kpAM>I8UEAO@@IGvyfxSx`pDUUb&-kSIf`|uX_L56>i-tC>&5ptqEAp0pStH}fh1%lLXJMaH`tVg)N~2I>#5AT#yK(05USeE;cqr8mq-}kmc$3=3#OdJURAux)A-%P+h#{;Ald5R+o!LKbD*eR5dW%THZ?2d8N!sD96)bvoV9|jtG8dayM<4i7Gp>In;=w3Dos^>r{9ZpL)+cpfvd-VkZvk8v>)}q-riRrnKbjVwrGrh4s-u!oIoQ~4o<<Y>U`7oJhCwI`*CT_7VCQjdY~RK;!YSKW1}87j2f98?x37b+qiq2E22*YF#ZZSs3CjGegX2S#X`g2?NmE@I#R8JV3PJYxcB*=l9K&F}d=2_m{6sxx@B9W}Km^5zy&Dh#pwd%-BXy$|QMpmJ;~8Huh`Nd?i&IWN;Vvh2uc(D7k25Wh>4S9ud(yzaze2hR_Z>vAK*g~;0ZnFjLUIeQjcAP5oLzG^<DXVrXFl-CW1smhup{q?|I|+?Z+7K5F+8X__K;hXwM2RZ-D*|`u@Rgh%I$Ue(V%7PJIqJ}(Adw)Ljc=72$yu5raRbWlEI3NO4=l`$JFl=!U3ir<0G5>mM^~}JJX($=;VPWpPVdy3q%YPP-8@QDs6_a=!DCoZG2-}R30S3#abS!>4-vd;z4;qrFgLGU?@#Y483z&(>QD+^a{|P62w9kDm_KRUt4TO7ExTD&sycQSzJZEu*`)x1+$A+`Hc{YdiJMQXbmp)BwYZ5a*{4X;I;&&TI_<iqpiX|7{tBmUfk)f*?iSY%aKEpRv$ZmsG^xcpPt!WHazEhPcxa3$vJ~{Z0Wz^NHtwvKjA{eTG|B_d8*(_ZObf^X>s$4*h*ClF*#zwy=#b@#(o>;iam{3ew9Dy!rn{fdSGXeA9phT-hJ&f;wg7D7RH2VWr&<PMv?lgzd1_aQ?q)XbOI!|%GdOEh2*9nCwOL+W_iW3G=MfmZHJD1n*ImXxysnm1;X_dO#Rns;x?s&beJ5&7=NtHhb98M%Q3jStW2x9J#2ye0!*!@{+Sw$ryt3!x$K)8Q&9-e(dc$-hg=<lf=juc%$VV$X5?;C8u{4ey=B6s?KChE;0Ja=K__^<G(mHa89}I(Uk81yL<k0lW+}5YL31`!am!vp{mP)F2?kMNNXS!EAn^&UL=oF(6Lp7r?*x}b=^_XcJV>K)#uHcL`f}%R%TqI-f*!r_T6I>dQv{<rRy<6TU-Q1;%JIN5TZrixdSqA9lXDwiKzJAn@Jt%7vv&)e7ga|%PCLxK4-o@fMB+^9y;Im~w==<1!BnGx9e)EC!4`+qoE!4H>#&7>V@$8yCXPyy^pZ@{@!^muQb+#dQ3a6J90(R3x+k|;Kaf$%QZx%MzKVZZwIDvPH?d(Abyp#}uW^2RX!UI_-k3ydv0alE8-b!__L#(2kh9Sf-%kn`*TIH}x$u7mgG`>`AuU%IYoxT1pDxW5z`+-z0U87ItM1Ein&IONRHedxsGO8-A>K`~X#Jv{4Y-^b-@EDEAQ?Z(z4I^=nGfU{KDz^@QHjcmMi2eOzi#<iqXum)1atcl<VVkFD-99b)qq%TW47$RA+Bo<-14S)BS;G2I)Clg&>#O0I9q(=hfmeb5okFRhK<eZpGpmBZ+ja8<XF%ZQ%!hqwj;3>diwz191-OqEXnK4>vwhT*6MmX9DtuhPjrP@=gaQhBHHa0C2QvwI5u6;CD7p@TE57V=52EBVR^2<{1V0(cFzC+`4rG(v4KXD<-eh87h$Y_kmtr`H>&;|cZDkwD#wOIOzF$Df{g<6fq&Rw<<{pkSjeOn=4|ORU8AB$Wr-zjT9R2o1LgRqx8*yeaMz_ku{O>=;^AAmz~+3=TMF8y>otiV%Ur*c+*zH{oP5^BZfhRJ`6=6Gfq!`P1b0R`Rr6$QD;K_8IDrw+(9?}`&n}zYV`910vK+3o+K|Ms=o&=@BDonl?%5z_QH>?8H|WT;c6xStW&;@1SwExoFLPNxdWeq=)wZ1igaR0jzomHkD@A^AX@7WMr+&<%j44tpK>Pw1NBx>k>pV%E&5OqU7EolO=k2?nCrX%d9{c1fnY0SYC3r;b2V%qg_Dlp1|0%{K_oq7O`dQ&b)Hiv~m`wtkmmqVpD-N9j_$BT@LP8*ym9xV}GUnZ@_Y3ElxL0c)l4^Ol%Fd8_Sb&gzS#*zp-bO5H0C*P@O<mqXR3oY#m`M8klZLtvnLlTPqDG#6A5GZZ7+jLUbVU4rW$kWCWvt+e5E;LX1Gu=S4}m-oLT03J>|FCV8YeFh@)9V8lzt=gADLR#n?BVA7p?tpzKsP}ZeO;B)RzQv)^S56MyCfPZ2!BVWhOGPBroQvp=JP}xK4P1{pOJSze59({{A~QP$ODVmB7U~=sK|`xNq1Hulm2HSqn!ST}x|Lg5(Sht25Y1(XrrJDH}A(p|*X`J=q+{+UNXXzZ6O8Y<mh=7*x_~)Wc-};kU9p@7=xc=Jz<i=aVO|undoL4T}{eeNTz1Fm|?<+-?B980S<50_@AKhFdY}8OF^T6l_^ZFxFq~ywa`y9Ho;PD=2Yk(j1(#-?%y_^R=gCY8kRx){wEgVcHkIIG)hGZNQDZfp8H4n|lOk12^*<lh7OhF&YjXztzOlZ$@8=qbefZ&83{$ljWbfBoj?UJDP}@{s4Pij^%+rJ7;C;Hbv9B6f5<J@k<YQ(r_rUhYDoe#Va(|l%|SNP(Vrd2R_oL%W#L{qRTL{8ED$$-2YiIDk|_=l%Len+4eOT`VF?b#0PC)Dxf^D=i$eO#at|LY462)i+suP`8?}Q1yt+<Rmv$8*)Q99B6_}zQtGc}g)TyshlEy=AwRIif^qjE<3$@9##5y}#QF##CY8dM1_fY>w@6$OECxAi`2T`An;E_|c24WDYi~U9ZQnq|(=ZSyTDa@b^H{E&CgLIp&jGU<x|ncj2l*FdMV9(=0H&cYc|F9eu?FWJpxROx6=eI}PbTpcJOJ3_CIR6`0^#bJLRJd9!7NF|%`ZEDRYQ-4c&&*S>GdJ)0%8-(g)7I(N;!|cfA&Fbwjx_~J_#hS1PvDSg2SndfKXbJI(1=bOKfrXbTi``vNZ4U>X!lWhlL5g!-EnlixUVz>=(C6vj|wQggnY7eWX3-qpY&GeC>NF!8VCFJ0x)`UIgQ316CXH{{;03XLC~TtAD~uYkF35tm)`a$y;gVJCF#2oI+GY@*3n0;UGHZhUTf0RN7S;zo0bcZU{l-g|0_W;MKq@Nml+iXwS)+)Mbgno`l11*+qS}!g+KLBG%tJ2{NvcD@(q<ebdGTU!Q7FCgE&F!2`(r@kd>S%Ey7*^!xu2A)#9p(g$DN|CdJ+gS?1|0!XsBZ6}_cD2OHT=mKarwi9nCe!qlux&J0j;2a}ov!lI!s9{6E7I$weT;^_0aT^^EXlF|eM0%YLpK8X5%xH(ATHbg8_c1GBvgHIkVzrM9EVj;)@kiCnoP3nTsY?yF0S+XEa((c%GtbCJphbrfYx}?*miGX-$?Q$>rZtIk#|YE%=s@@*#cMc*%35B#jf!QrXnN11!D5zDe(FyDvZQb`DCNf~icbMkfn($vQ<(szE`*?Rpjy2{A1<)Xe9)ltU#`Mw+*W=9SPN?9K+AMD3DQHzzl3n(E46RrX??ryY<+z0Za`{1pSJaqmK)*8h-33vzg6pM<c1aGv@nHJFUXP)3k#dT5B5L@40ZLjW3Sj=CfS1EnS<8|syLzjp-R#+Fkpu@2B`?mi6#lOGRFOxPi}MMSvRISnE?MeHfAj)Ll%=p5(F`a5j*xnKV{mhV{&=wA7uyJYCOpky@4NPGI2*7Z>c3izE`|_9Z-YpYYyTkzZJ%7A1aNH_D|cAN~bTXFlHv=1%>&95Ut>=C$qU}6>ro6{5iUIjp~m^<N^-Bk*Ho|59%~NDcPj=j66r_red^8P0OPp)2~qZ6(<owWRacIjoRL$gc9>p6N-{+m*<&%6>L@laG=|_CGzqCsvpgS8R6sXG|7b7GrbC4*{nx3ojI<7XS0ODvxU10!sp=novFsT(lG?vxZh6MmvLnxB_>eASvtM)SOEd#U-dJ6+oKlMlDqz6S3%h_1+PE0dTHaO!^S*Vv8hFV8)aBB###^fS3>^LBKfYS^IS4_8NK0V8B6P3MW7wUZw@m#(5fbKBVtmd*6%5(0;okof~$EXlr8*C$iUmA{wLOa5Y?Y=6EU_vpQ~<}xk_Y=g51|%voy*o4l6k*7;QTGS(&gCFy`4g^_jMogb7W;ff{n@`6+UIrl#;^2T`P1K;__x^g6jM_`mU$6;8Fnsue9so00EPtV&$ZN%GQVI>hw8W)e7R<b~I37D48Ai`~D|foxJvu4U^kk%O@v7OrcBr}<}64MX%Qd%y%8!|F8<B~K<J%=}YYziccI34&7r4X!;rHaZ+a8TO0{_Mmy88-<LWQIgG83hAS35;$G*-ob)G-$O7iDF~deJM~1BOUV_bNC{0bLS?3ji7v`w7wliQY1(`A0eZHU(DTR|;bL+6nVxXP{O(P-B&*?x%G{0i+VpgS^#}E^7rD+xYt0H=d_ZwE`R+IDpgJIT(u{Bo)Irr?#W`o!W+4QU-S$3S1sG}10VCd!Jg^*SSbvCbJ~l}nFB(F<?TwjCgGU*BMSpR?nNkQECW0jdO<n8O{n0WVk0v04YNs}zw8#_n*AwQ4M6M*q+J>Pt#kT$^ZnPkAdd;s^z6c>YI^_C@ZH@*h_PjD0IOWPkQ}x1XtRSWEVngxo%>i~a-GU{m(o*m&?arDKlC8c6(6S+spRf-i&`X1f2y%d}8>)zxEQBgo91`{0K4CIW2m<C@F2Q-hfJx5CjpY9QvPx`bAPMVUaQ&yrUaAu3(_3jYd{lBJs|sm*BBze%6Idz4+@#Az%d=i?nyy&$r5$)q<)bWnM1v90<9U&FC41&WSki^fDa2aw(R4Bl9mWjzt;}xHb0zuaXC?$Mw>3WD^q2rSF=+I`+?53l2{V{#a<e}>E`tRo7;H@ifmwB%BTgrVfERf#Yyln^<^6z+JIyg9pRN`haRLobSGI@q;~+BW8n_O^FVgkxa|H0Ht&Z;CNvhRY65&e*cmNcrmt-^+>u>ah%)A$P-y`dltHhe%r;b%{Vy?!$^(jTU=9DSV>R-QBB3KT&qJZgi$wS60ve%&d(Er3gd<3U7$bd>qFG!mHb=ETL8?0re6BV-t(i>Q*tWk2_WxXuuB*7|<%NlX_i-+!N@~^DV&3ajB4`B@$x7OfOUJApT3M={xgbp2?PeUbDI4;b5%z)ty7su>UFbiF<vTcRb?9J*o;%8MbtTyC>l8YU*IHG4o7ohpJd(R+AEaUSALcU@oWDno7<{~DYTi^c9NJTg)C3>Nm{-aN+z-q#lRlih|lz5m?HOgUF6HBgatSPGb%_pQ<$2ZkKc7K?0Ztol@wrX9DctdPW1t##Fdhea{59&7F=AMOV<-4b?-kfU+D7`~%F0X0vMur>w3$m}kUrV=UEc3vGxB0xjE;#R#Cw4hH6)dV&Pf2B@2lj|Ui*=z&9FleuWk1iGC#e4L3%$NHoyc;X*O%VO&(^R=&s$P*t;@BPr%jn>P>NAsOq}NVr%qEIX<bghpmogCg&V-9i-E|1+l9)81qHGE0r?^_KxV|w^2F8tC6B#ErZv|eaP9=(ALS;wB^RZ$w=YgNx(rp6Qz@h!=M29X29y6QBAaKuz4|t8YLM)z+y76MbsKc`&AIx88qe^z4->!%J>N_rWvo3L5MHP9^9mHMTNALDbFY|@Obt^T5itJ#a{Mxsku0D+gp|FF{OBq6WHZni%rYS9N%ULEXm5u$QCqo2*O1Xl#HmMD$XTwIx3E0rJ%N4z$go$7iIu+j7xdv^xny~?2<E??D+1OKXL)Rd!$_aLkF?iya)w^|xCzdEn(Y;;5M^M~7?K5`xn1=*(!#kK?BIcQ!vFNWN~Vitl}B^8BVH2NpuCWGB^3bMUi7a|HM$yvaWzdtxgjT1K5HDFh?8y%k(|O;|4058Gwgw-Rd;?RFtA=v#f`u<BqaGl%(?wzZc5YYq%vg#B>39zBNP4>48hDzQOaiwWJn9j)3WZ%wmwFdD@bo>_Wcoi$v%MG1T0yn&~YhcN1Yxl0)QR~?;MMGWRvP`ILmL|OjDDdG7gdzLud~8!oBtf0G1_O2~}(^;G7+jLW^J7+07wgyeI4X%j-I`V-NObCvtXu!Jh{zH0|)U`BMIe?@CgzkfB24coSepfnhbw#I<FHW^&|nEQ1zh4oYYUio=u(0VM2WMSxtj@YdAgyhDer`uy{XzpB2S*E>;1sJV@)>!njPH+X(PlkyP*QXk=Pb*)9rknutZuDtOpoR^8Wrw{S04!yakV2;I$7!ngUu&wzLTV?w18ji-p?m};oI`EDWn()&$8^k$U=CrT9OMr@mVwDTQ2WF{=!2`!h3>9n0+Ld@bhq8rUKoVTVbS-!pD~{YZ6)a+6x{?7R#__7V$=e`y+&iR3!Wnloc}|UMu^x08vx1y#3n}QDdHZ}456jCV-~T`L9qf%RO|^K2>2({gfteoYVWdPp=8tI+G0^0YQTq7-Xz*J>E8?WNyPi;3@b(ZnKVdOUlyE0tA%L}_|5eUL(+;xZT#nmCr|BfEpzXt0ClCI0F)@VAe5%YPx%lTw(+M3YVGEWmm$8jy5?R}-y0b+)%Z2fnW2c|&*7gP=5?iik$DwbB2)>ys<<v`Jlfdx>pAI=p0#TsxNWVOz5<;_wOE~(A3f`IMz{@eEh#gPHSJ}TkgJg7`U!KY#D7NK%qd;TBrN2q_C?TI_$W*FlD%XWIh3;9+%8hf4RFMxk8<F1-r9oR~1)&6Mo3!61!wKd>shb;)%p2ZnL<M8tf*FAhr72H%gj`5<Fg~TI3{uJT2a7~$5YE<!G0XcKdTj_%DCADrKW7oPyRne+Ob<XR86Mq8L<xcesMklyV#KDksbnD|NX&yejaOF#k4MH!rmnP+><oamcNUhWV(xMEH$NF^r{~vY9Bo2Y0=*vEy<dkAF5gl0p)CO9h<Dtn6D#A*@~Ceq*-x8`v>pet*U760ZxEW@xr8qEB|YdeZ+9|-+9Y=Pais5eF5m+~Fe5~JyiKck=^{Y!6y#L59VpBCrUuNG;@xAWKcLx0Cld`r5@dCL6ro;qtCGydYry!Ev63+GGr^1*EcOJ4z<w|l+JQSy1=GAx9qA>hc9qH15s7RMioPOEzAzhXcrOXjUOkP;nv5;Y15E|<76hgh@g~0dJH{R1!dF$~&I22U%CSLXw6>me9Q1<o;;1KZ<zYq`F_lKd*5jy|b;7dOEg*k12;R?8q90A$Pb2l~X@4;yqsQry-+3t+)6tF2tS^4l9wS;$@OZ7}2<$(Txs@Xm2PvQ45QdQX1WtaIbA|Pp{BGx;PGK6CR8AkVQbf)})2JPpZG3$NL@~fgitl_r<wu93{_<f66|~Xh&>9HLLuh*n^51Av<Q~}Dyb7~09l!RYoXuFj=K+umVWr<^l{kBCg6ns59aqxbMlrs@WjKd`CgAg|R-98ztmQ3smk{exaybX4x|8;vU`nsv&sR@9(43%TVsJrYS8OPH@?nC=aB22$VEt$v$Mn!<dySC;D)exKo4?)hLEWFcddO525cw=Lhpjw#hvFV!oOiMXQD8>gGYxDi@fe-EhXW*o+K$Kx?8cg41@-X5^h%Swk*xg}_*lqju+b~_!L2k5RWuZah8bJPrAL_iay`)!y`Hc1iT!yGs{y(ps_>B=a=a}fPS_$Xv-?eInL(6?uy?AI>f1Vz#TJEd);!ZLrEMdj6QIlR4w#P<c%%s$=KamG^!kxWYpbqvc!B;T@a&EKPbV4EgEB!`L++`mjJg8>?P?d48^BBHWB|%JL$5cF_^ac<f53TOuKf@(0`6|g2Zt{nW!SIgVV96TSv3qWwSHJgFoVKxhKe(hlnYc`y+>9nfMKOfCUpovBZIpQsgZD+rU&ICJ&tiLh5>RwVSN@enak5g$eYJUXtURZ3HN4w{`yj+_oQe!zQHnMbuz2YRXzLUTK!ROE|t><OH%loIUaO;-OB%a6WGZ984)sv9?oULQMj__K$`<g_$CpNhbZIt8erzb{H*UgqwA9ka+x7wS&{$2Ty+{`!i?7^X))lZru{dpI<ZSDaGYD2d^0i9^|4H-WifcHU-t`1d3?h6Dv)L6Yf#QL(=5mABT&h0%`n0~9&t#)A}+x7^0sK;{ioHwhN(DxwSi{l`M}+<Qovjiu8U5o&mx&w;vQJLPVy*faNB1@dsk<fEEL^Ejr$NYFHN|-W3X~Qu%nkggVl$3a+)}-&`c=h)Ia6wT5n)JR2U|0Mb~`jD*9u$*cca(wzkz!n`r02%#5dhBTM1kF$Bxd@Bhix^-mDb;_aiOWgRYrKmI7ilo@6j8E6m*r0+HPk_jXb2axoW9q(t{Gfn7>*uJ}~ykt-d#|JFK*1Cf8dC{Afl(+%=$~$dUfi}Ic0epdXQigA0Lu)Sg4xm0HPa&l!uzr99^Dw5$^na1#lK=^_BF`Rvs4b_Cri~VKc*~uKXfl9Ij1~65=Br-1!VY@D4T5BYJfTP(#+GR7!+%CB)^;^{oMNcy1*-?#>Xxc+OHq$gSn>l&eUqZSq6OPF4G{%skx-dcW}VIz!ee!tpZQ<MICM{hp|}R9NpY_(XWw+zLL?P7kfG7T%b|r4%t&3h88OZ)1|aC6DflDJ_JT}fe66yz$zU%PX_Fhj7af4&#CE%*oa0L_W!$l)&W#!+7?f4&z+ql6-nWq9;U0`Gq@ZL#>|`~t>dy|&&x5@74iul3A^NJjjaP}1AW#G#Hn>c7Gb@7)Jfx2es?D%t>B(_q;s?I7amvZhjO=D#Bvu9<VGd1$wnGWim(c@f6U3qc-3-@G(%u(L8#u|7e?`Hb&q!#Dn!Qm3qZnf;Xey74Mgy-IK%0rMG6y!D<Eo;qkdF3^nHM2zNm7?43&d_+HA=IE_z_#K^&0qjvc)$H9CwrtN1e@vr)yj-o8Asbqm95HV_acE9@`lc4e1*8$&VH@yg}{`PW(_^^<7cLa5aIGWhSyi2+ClPml1AVk-=#8AH^k0#11Xk?=GgyAkj}0j5J#n!(nIFlXfZHG)WlnM)b0EI0|DznBTm_F5|qc|BeY#oNepC_qODOo>h(q1Is8+yqt04-CW32K_$4s_&c4`gt#0&wBjb^F4B{GZZI9qIj2uT0M7t<GS<JjV@d$<#W42^*xX1><5EKMIY7~$CWmZowm&uMO9xYYJ{e$I3m41eu%4N<qbH@6f;fhgEOIoHFk1meTs4j;iE0V{<*`#Rx<&kWMCEAK2cvq1LKGoDJG%(|k8~Q*8p+8dehlQ1!T`Jk-D8uTpo`#3kuK6>#}>66fj@}(TXH7(zQ`H?$QyV8hm8W;XBAq5i9XK}p3v`7?E2dw7wt>)cUttd-3pRM8K?&XKep8#lxU)SBN7M$phZ4Ir%;CBxAh@3OV!F>Q_fsy3GtrlP_t~{;S~nObZf!L`;6<-p6O+l-a!l3^~YPn0OKMNYo}gZZOzn9RRi35m%<~c5uL!NXHTbe)Jl=eqHq^;hmu&wTw{+PnXpxik_CoGwb6soePC}wD;ZIX#QF4XgI%dwWJx>}4wh0Q74}#CNahgV43w0_0CjaiNb3te6YpxGL_cEb=0b>o(ZDSE?#M+*pLN|Q9H2T=a4WnBF;muO^F(ucYKHTTn&LhfOEJk8_b-e(y28^9h_S2-AJ!!JA`;ZM)m>@xH*w=}C3)0(K(MtlEbHQy&JiZ(NRqn!t>v)#5Op3E>9ZC#DJ`X^L{RNH0h`UG`%xqHM}!I+<l!6z{}^lN@=Z;o%Q3Q`T9rNGuS?FijVzSqtJ3<7S`{+0Qd--7!+OxqgX`ybb;cW`#OKoz3X)>=;Pi#=!0}WT*Z~V(5A!P)o9gVaJ<Z#sngvrhT?Qfj{M4RMnvn35&yFDSR3{Qz9qn?I)11JW7RhK#MN3mUA4U05o!lTdwEWbHJkei_r2X#k{PiYJ;2msniFC0=<o(IrK<xYRb!;AadV`Q$rMYCMYtT-XM1+E2|MMluO+Ukef)Fh9GYVY>)-Z13&mH%irTp-l-TgfaXLzCfG4BT5zVGE8(8S1?Z`<T#CH#`;FKwN#5#7OL0P9**{oW<Ybm9G-`6IDA#6a?c`7Nd+82}$GchIZ3Z%B01=_{~uTwjt;kgLFAIu_vE)E!jkm`50eIVA){5TC!7*m8Gh+*7la7XTsv=Vt)`j0vfpw*<0N=udeJVm%(t8~3hA$5#q-33=h@nP@pFDpPA*w2qY>Oyi+ae`#7vz+b#oD*9;Oa34XS_hO^!duA-8O}IewnjQZbMsCz0qQHIM9X67!a<k*#F<d<MVVwWS6bRSpBs|qPpC+1@7%5Q4u?-B>r8?kU$sZ>n(gfY2r>?byLITiqd(+VnL2lm<u?9~Ymgi3AU9P$8g_n5)czx`d)*N)sjhi67AOxKEhfM8U2mqmf_?(mn<3ZdizH#1WIK=l;hYG<dLb@UDFcN*28R9+e(4z0VRP>!8>9g+*kAZaqCu+AlAB_!7%L|}?B<lm)=sO8uzQJ^`n~`~aGZKX+ZRTS7?(AG&6Vp~8j2<L}m!_J>86l^*j!Tx-*r?94BY`}G*?ayxYf0w%6KJ`PE-N;+a~xi~U^rS=RIcYZT^}pXqmvBXsE-H)B6|AEfXWo@<5dW|Q#mD44>C+h>C`Dg`A;@Vr!2IB^c8`AIp{<?r?Tyeb8=ZZqN3QYxf5S5h;zDFz1>}9)HNyDQ&WSsCUIQ?yT72xW}lJ*2mO-_%9-U8yF#+ih^?S)g%zt8=xks&g7AWyl^cSfYR3+hd0WE^na{8=H}&Ul+zs5ZPpL#S#Sljh*@<$LsmqcUCc=&t{pkJ+-NnC-DaiTNr%E3oeeJU3PsSwvc7sbHGE2Opilx{a$efG*{QxB;0I*}Xz*_5Fcx(<T5T@gE$5!60(5%wP(W4j0P3Wg0ymxHgS6u(l<E`Y^gCVQN(Z*G}-W7E{O+AY=+FepPHh4~(ydnj@>T}Q~u-lH9Jb%qk7>jCQ0$i|Lw72!LE#UdW9%%jRUdD=<!AKa8=3vp`F3aa9$J~o=QUIwv6v(oxRz!W$Wb+qWsHV2#SQ=CNZHUR{D~Fr=uX9MT;@knNh>lW~T%X(`cZwrJ_MTU2c#e{so%it(?V0<!l%}8KO(nrpThspy&;ehTH_Ok=B~zX@^sTx5JTihh2LZ1{&uw=24?OM_ZEfb?wcFS6IWWCTZ?@M!4ldp{azUrs8OSDy_KtkQswbNS7uzT$uZsjI^x1?6RPGr~IzH|6^q4oMI$BlU3(+ijzgq~CZJi*|i&HV<jf0n9n5<*CwvSiI-QJ+k`x_nXF_lZE_6lOUtI5p%hk?K4iJyW=4=~aiFW~-h88UJ}k)9<ykPT(u-Epm1(7yw`8YwxvtAPvg%-o!F+;&`^^7Yu_Xlw^OVRWg*gXsG{EuDEqH6@38hN;NKf9HX-t)!x)J}U2e6eVp>Lz)?IBr-2!@s2}AI~iCdJ_JzAvJlTy&*D{N{n<vX+bbG=Gr&o@jJ!HJayt?){{UM_NGw>gfCOjPW=i5!PTL|L`)LrVJgiRHSrj|9btBTk@(?PORBMxv*jci`hyCj>;)~!k7VJDAO<mJZnMMJpB2=`EoQ_Nn%O(GahtIMDjYlP?d{|oSfiy`0PQ;WAUfpw#Bk(;amVl;KxfHOi<s|h^JpeD-eEw_|0BiO}L?LKTBzg1hjkXv?w=QC;tOHzJO4#^pEMmOlS6%P$=heq+MNk;X<+NWCRk+l}G2-gwsS8d>>oRY2P;2Y-x!|C**G?VY6QUE~3%_20Ou*&fcChJL_SdCBicd3N(L*E2<h_jk7R8!P<rx)Q4aW0hP%8dM);85yl*{)5ZjunT#vv2{-<q@tpqE_g;=^;TI04`ZTCn`mp^bj1r5h*ygjp@XhO0vsGrD|;=0e--**uGJ1piGAf1$h>gt-6V0dXNUZMgD-c&cSEygxFh04Kbr@Sw<UW6x8BXKA$Tn{e2c_4ulu3?2pAKn#-`zc!mfDM6H~8jky?ONu}-zMqX<-f(>dj9%SZ)uGW^G*<@0`P0w==5uYZ>x-Ov+XPlNEc*99e%0#%j)?S~i&%3qwG$+mUdkG1O3)@>+oAiPNiY8j=n?SMcjjS+?pXW61H-KyG6I@g$|Ft~L0%&GZlbtdY+cwA9F{gC$$XFZ(LP-yFA=rKv2jO_?z2%eV+^=hKkQd9jiKxfqD6UyrV35>$%CE1t>Zf;+%d-cyq@Yrh_v_QjF=ZjWMZPJF`lg2A^Z|Rpun&(jT_!JJ}hD^aKc3(XAP!%8Y+z>tW?NA{;dLkpkBg8&NWPznj{qxbq#A_bQ&H{PU1U7@aP}7mt4Z_=F0z2NGF3F1_i9{In3glO^#H~O0yK#`ey;md|t?=py(46Hx;1oy)R08opqCJn8*qA>E<Cowj8*urViBG=XqsZ<&VvZb^OGOav-r63XE_H7Q_4mwl+ea23=>}0#V6NRA{#vhEx$s3=kb0oq{xc7--Hom>2#6mmnCpFjmt7i1gsK<%b?<0a$P)MSDRO>imdML{NXH5xh<R@nNYlcu0>IuWECoa^Xq=H%Ji|lUdF(A&lC4{ZJTsQl%Dh9*)j%1_%EgfiEHf>l-`!`Zrvh+Mrl@+F}uGiVsj8l2=C=@c(w>sDL4GBf%OaW4-}XkR#E>MGi7Q>3e&IcEB647>h_<tJbIrh7_mi)Z{rO^bX5*^pz)tW9~AQK`{cb8piB8;_HkWWvD`zQy7ju)Vo!wK)`^0g+>h_FfAHe!#|Q|>dGF}dk$^!AMRv0br)F`zH}OKa#DM|g>+k+9hL4-54c`#oAU|mK-le}3dw-`6MGMh#uQgn14E;#sQ|_kj0a|H8#HFH?I>NC*KoY2VS_Qzr5F-fh^y6bLoGlHv#@LDvjf8i;uaNxvM7e-&A;z^HuVI~r(57#f2!+DZ@}w2Xt%c`UVjZ2S&Mg?M_8&jV4K0vpzjSq!OBBTlmcrnlAqK~apGGtYXpf-h1w)MmDtRXl?*f*n8K7MeLT`dFxlmr0R@gAr+y>g0&JYXE!H<{#GgjcK1}NwS7DMLy;$CxBI#G43gSaZ0|%gC;%R#<>q!azp1n07oY8|)zYEHm^%qS~@NMF62*Z*ptC&I^s^$hQAeUdvAQ8K~G5L<28_!RDTUvjE>;;w!`nx^Q+Ii9!ZbeQiU=3w&N<e{*#_0x4zv^lJ;io1tJXnK@r^qD?UjSNOUeB&iw+4V{i=kRn6=c$EW^N##d=u`->rtuu2sU}sh#Q82u)?;r7moov@8<~c$~NRI1eyd9FGAo<hN=zl5Mo$CBUeOhQ8aT9p*fMcLfg8ob;7jk;NrTzxIAJ$mwNR|6{c9%6)Up4duOD#q)pAdL?FyCV}uc2=>paQ)&kD4%COfm4~vJ6fw~AT%YH3Iz!}(E0v_>BETMT(6L@?nPic>H>Iux(&(0Sw=W@8I3St0A00Ywn9Io;e4Y*4lw{P^usZcJPD@{?=d1X|&8w~V@QepOSkT?57(ZEyTLgQK&1vWQ@(m+y6Z-Q;R(pqiHidk{5oA|;421Yma7iwdHYRc80?kOC_gn;SZb}4-kz|q`MV=M%WzB*sPwmNAgjxD*E)=817YF^co7Dg&%VAgxaxJLC{SCZdh<60R@xte0>isqLZV^}z%OKZB_tXc4+h=&_-6vkpUDACS+-o;qV4a3VQZR)Jbn^ZD<IVuswI^R&Y$+&(qnA0faE{V+q80QRpePWPH1%LpjhDd|(1_DeF96<a86&l<Cc)gG2M1m~h)kxrHJZQfZ1~8$4!2}HkKrx=)VZ#5%d=5uo>ZodDU@WWSXs%{)+O(l$M!Y2Ml`z)AV5rMw5Jl)<B3z9o!ZRUC$9Jd#H#0EIZLLMqWf!3#@W(+OIEbTAG*@PBra_~S*NDB+@m4k<B&1tSt7?e@2LZGsF_O;kql^xms50Vbnu@ldGnkZLI@*hKen!PKvSY-UQ+b03fW(tmKS`_hNwT++vp5`SWpjS8&PRE=sM3_-xucHL@$uKm+gDOn_$p?KG^t#WZj32?X$^Yrnw(cc=hnMIsb18g>ciFzHO2<0Mt6KQk$4x>`O2zbR4^{6(%f1S0Z9%(HwD4o?_HCR+4Qc;D7~|<rBOGiuY|-w+<`~{BLsj!@te;Spg%0SFFfiQ_B|*4w|k`ztCaNdicGh|68@hzsbnA1$gf1#nwjHM$mG}>8k2$v8lYy+I;4C(JNG>>DvQkX*LpT}UA6W|I%^pj{zb>?g^_d@Dlq7oBz{gm`oF<QXqve>?O=Xg;ienh&t=mXBT=RT^LRh&dKgX?EF)`39b=-61=b9`xxS5sXU!xw1^&gaZIl7iZCKC}iKNPx{=?N*?Ve=l-fbmmdv3LYBq}Azn1qkpWz6t1-RiMGx)V3)_KD<9@gunFdMwtvpB|(v7X)B>(({R%(4v`mbqV03_oJbh76!B2gyKqX&dE_o4<d@2JPm!X@4XVB%)<f)H5vvL8A!%qGl6qpfxt9KBv*o=rT}Ps6b&XB|08jdWRbu@#=@lGA=0eDxSfiLnekT*FP*w-fm@iibY-zfuEOo?^0+`;i1ndJ?xa61i_)x8@mn2(mcf7O;$^>Jst|`JEL>Pn6lD{-BWR<1^Zk5~MhI)&Sm=N7SqmqeQo6e&{(N6!d@iL&8G#kPSQ|d_&PHss@1e%`Co6pWQzC05N}ioRW0dvT8Nb%|c2>!Qe2_?m#D^#yq>eU3;6F=agw*<?mAE^2r7u#Sh0sXleEQYR_W<QXX(f=zr1am``FuVnr6dyJl(znK`!Dh!Gd|S$97-CZg*e#x=A-X3J}K+RfBp>*srDffp9Jz`d`rK+l}HEqV4<rMPWK1jd+w!l6%v_{8hH|F=YxFuD2(=jRtk|XrIbG3%?C(*|J;lJD714%WJAPSh&z2Uz6MBrsPAp0kXhx&2l$*vC~J%^_6Tx8H9C9{(h%q(4IPmXQr&%d0RwT62zTH*phwfCn4fyhr;i}ho#}2V6JeRAH}#!1xXMST$IR<yE=O3O^lCrb7URY^(zT|)ir4GO>CvLF{HG4K=;-QY+aY54m)qAe*+`gP)Uyg<IIMFAHw^c{xRXOS(fklaItdvI2A4vFxt8y`%-d?$;?kJ1siLc}swyW5lSX>XmZLdnNr0|vAOMN`#ZISU{C=-!QsJ-s@!tHRL`AE(cqJ-$vWfJLj_+bHF6za|>J&9;OZP?dMTMexQ4RtR<_y*S+$T$1i>1O@g03~_0b&4wnjOsjE)o?iNV(ZKr>OS0O%=0^2}N}+x8laArWlSU>@s{JKya=x+>HsZ$TX+kfCaiEB0LigCTA-`(*7j3o=C9a+-j5DWUY@T<D<FK<R_Ch;qJ%{Mg6`>x#`>3bsiT%8HI8y6}YjyVl(-89{R%-6-F2C)nwY`9W8!e`m4tMkF^W;w_6Gm*qgul(dsP2^KI4$eL^ay{W)Rl8E1Sn^0P%!>G9RevoK~@7&7j~MYI$Fu1irbf=~r4REHo`U4()OmByja3Qai8U*X7aVdeLVo8Sd8O)3Qto^<@8L&wtJD{;a%|7VomEn|hw@2NYzw%9JQGL9DtRvp7~ynD7K*79(CE+PY*v1l|JjRu3MsAx1Xc9mZ7-dA{hmu>-AEo5~5)Xjg?NBnSJh(M1f@aBv4Eg?&UFjAUs2!^Y&PQiqR6fPxdLV+kZt?sU4>&Ezhr?=?X7HnQz&<35X?qycc8E*{t;T9B%sPP(%;W0HpsszH;LihQ&5$AFgOz`?)hWzu_(EJbK=ku8=5l+Rhx*J@Dx^n;TIp+SV`{~YO7p=0+U2NP)I#0K+3kkw|5&L1Lt178;3|5=(URGGV=T)`SIh;2)5vi|}#$U}ZGF(_&x9+K!pEH);D5|+C<|S7*R~;r*9mXr8Ros|pW;}jX&8yJ6$QZ*cjNLnpj@P10;;Q;K-P(5-DhxY7wU{IugYu{2*{(p9!*JuvnpcdrZr{mM&NeYr7TfqK17R>AYmww?PKWJzYmC)Li<cR;H!F<k(Kt4q7#I&`4aV#+RtsIsNAmzAH8+DOxO6)e&r7L9S7OoXP`{1oZe0Ei#+FE<aSS3T5iBe?SXgkNAPwC6yPS_fC3Wu8xlj0acOf1Mpqac`c?9g?fRp!<iC;<RH^CKtbbs;4Ip-8B3jHjvHqH7_)_1qmd#vg%n0_~Yy6KRsw9?%)ar?y5Bu&%jBVBHq34a<AnoDR7Va@7v^y-D}dS^ELvKiT5Q7qrh&mpfZt@*ptu#YXDO~@uHO^cEzdnmq6!#YMG)I1?aYaz~uiP{zMq|p=fM^p#L3dTAATZPZ{PzSG;(vu{OrY9PW=1H(jN2`c%s^ID#60D8jJPIa6OxOI={E?9|n2QJ*ol9TfA|!p(Rjp|#ZrWg?W$Nda7d`(TPp9g1CJsC1tPJZWi_}{IW`acB>nQqi*4<#}A{Z*8dpWZ;XF^1$H=DZ|Q5a}IQyfr0Qwv~#g9bR<Zh%l15`nrAI-<k5moWf<6X{&e$bG(~73pEywbofHTq_*q^!eJU2ej5Zy?t^zbkpnL021lw7bp<hyL?Ef6{*7Z7+vV^Z}ku0c-Gu5{OLD^7%O&uq>w4cmo_$yN?{Nlu#ihy-+aI|#s{DFaAiFwCgw#$a|KvwAf&VQ-^IxzSZif5v1_z%`V5*rJYcxwFPBez?oupOXnlcUt-rd+$Z!*<I!-h9ILAZHCPWjh!bFQYHZx=1I>MzXz=TG}io#~oJVY83lnK!UXClhPM1OQ}Y#xt|tg-00vGNujplARF45gzU?Gzu@n~QEAwh8LR=WyCYo#{zX2h^FZ{(EYAt=V&bb-I`U2)yajy2d~qogU}mYQ1`N&^l(ovMX`1$K;;St_tKT{d&F2{;f02N9fTPFP&kLNI`TiRTZhi*y%eO#lE*vdwM*c>EMG8&-{5gW@IcUA0TsDN$dxR1oui3I*Bo`TPTh)lAzh5xk_q+7K6cj_(dz?+0QBcr!jt&FWp~skz-f;Q@YzKDU?vs86kwS(w7~nTdrJnmSbYIg}TRn$1cq}k3_99E(`H@Y}rCJ6slbNqeJTvBEX4>3AbpBm_NGD=aa@6VP)!lU;;r1JP?A(0UVbEaZ^w9#1d;BcqEY2vH1ZM1ptYO1Vt@~NMecu%$9}A<ZgIcMmtqM39n|Tq&T{%0RSLKqd)*09urB#;b<@vN#i)r)IH>Z36YA=M9E^6XjqEoAeNyFGs-Y9FaQMtk|Y3UlytlpBoYq+sB?Ikws9%EiWm=zEUl+j(C-(R88FGyWT?Re9?*_NPk&ZNpVb#JWF$J@&cj0VN-C0zL`HJ+EYd-_C1Em>v)W`Nm;V3Py{8igDQadKX>YF}m?)Ks`mPr!X|W<4X-S3M`oN*QQ?>Phq``dn`^;(=M(@1)N5l@c(A5g9m!yzWip#D6KT978T@fhqldJ<n!J(1MFlm65<3Uq}DLrY#z_bi8&fC%LBEhPC>J;35>ttMtZhO^UZn({6D?p<=d-vw2C*8gofe01S_)hp#iv~Tjtov5s-3rdl;?|||kYXdt;!x7ZU~R$STp11CuX&9j<NNzZYJDM#6cBXMWR)9x1rTjv29QQ%88JBbZ!Z`36Ae-w1$!5|dEw!$TMig=jbnsC`e7n!jQ)IdgOIW{WY%8orY9ORX^GPZBvz0Mi6UE0bl<89VEq|1)${_x@RG(mYV7Dj<Lr4#z_LZv0E7gd6oo-rJ5Fh{lVW7jM;Mv5RJ`~3N4>~Z1`*Oe;5*<DqdjnP#`KU@s*WeJZMlv6qPqlc(s$*diG3zI+EA*0h;>%85p^F)@&2A4rFXoghKD%BN39&xV2RgLAdAif&#W~~FQ5&n8nU%LE>7jPi%NM5@LXx)EQpZ{9Ca4hS=+ZoJte&j5OIa2{W(@ccg{d;C*elE%>W^bBRn{Uo`l{(S%Z{(Lr8hTjqvx1#7XRfxyZh!V^0jhBcKj&`hlhajD@YZ(kNH?2)X^TJW&U=Q6vjlkK(o1AqP8F5-P!6fIDVYDE$o`vl^a=voBRvVDckbsIu&qJOI|SQS_=~wp=_IaJ>7=lZ^}D@qpagx8zpZ-T_Npd-tE7Of?F>gotZ3uXcbNi)^PBwpU#YcMf?51P+1hQ5WGKhkfrClz7}D9CN*q)Rn}2?HjURNmXDur>{5C=IfzSbjGaa|M3i3YGaUC=+IwgWO}DSm0_rB8)=zv)h5Fj;t_W5;f4nOz*=sEjx7>N)`iEfp#&0HG?DgBpyXN9nL)m?XS(zjifwx_1ADrwCY!8XOSg7!FN#YVWb8#?CX#cLQxMYX*De^}6}^4G1d{gd2PhHclu3M2RlJOBx`<C&1C75_S0kF+3s?yY5K)SFb2-+QK^S!H$W2<hR5ZUUmy46I2sM$`rq24vva2clsnZWxj+~&Aap%A4WWy9FastvJW1-5a>!Ix1iLeqVs06xK>V`PAMN%Xwu*|Kt)|ou6KS+oq0)reoI~xhQZcq;E3LpKPj}^+rcqnf4J#{**=iU>LsX<!$-m^wu4Q+uzk3FV&U4n$0xtm#(a4%LT{7_Vas8jYtSN|4$n|XLh1skKG{4j|ZOn~Gp4MBft{XT2(#$74#OXjYumF$R@Hm7S167a{?W?Gn#$9qC+giWd?6Sbr=(QG@Hb!?(-8VJ_|0i2@QtT3B`_y3~l-pr_yg?Gb->fGTD+YiQ`)!GGlD7620&Tk%Rz-T~RG(+GsxC<GD&K_sZ3LqMl9%$7=f$n%Nw9$gbi&7_(ROhz{mn%)&blN!8%p&YDRH-Z>bOk<i75f19xv-{EUm?ztIVYLsE}XM@h!&NmNKw^2Hyjz1GGs0Rl5b9sq*GK|r6bb81YRr6KLCVN6Rp!S!5E@epBEnXFOJ#B>2jV9D+gB^s=-Y+6bc|v@;h%RdzA0uQ0++%wW<KR>Njgw1^fsFXE=K0Cya{30|U++O>oV911A)>anlOU?lTs38L%OL1MumWa4y6{@=ZMn3||ni_=69hiwQTlyTh<#6E5`tAfFTfkaYfPV2d&Gg#uT2bXZOuHw%q@Ak^VOZd0Z+E_;n_PC2nKd0^4&HpE<0aZ!6r0Qq2f3DXCzM{Y^{p%Vx{^9`k;En|F^bj-!W`sK!^EAD_b;gC}$lqGrN39Zd2P+^6g#-WCBk$Rws60!T%uVrevF^LzvI9dp2$uxB)OP4=+A(7Z$0hsMk%zTu_Rb}x-4!z{wk>`o}#LX~%ThBl<^^G?)U<Tob#ez8m&tIf#F-vO@)Qbjhr*k6(dHs`f(=>qqq6#9{%O@>q9}<H<BS6gI?_hy5bc5GU9lq_a7@#z3e26X)eZ*t@c0`tFU{CzMXAYIT{#{YNFi6ImaKhXnd(sn&1-p5+{Wb|%?l933sJtR5GAFYb9Bn(7D{CXaV<^m<2%^Aik18r@cP)1V<ZZ5Ktcl*xJwxS7+O5P4ca_Z-)rtijt#q=|>hFn#lJfq^1M(3kDJlIZ$6M98r=0O<w@GVwSghs?3%GzUEqLqAEY~0iUo*cA8%`C09<ed%^B|>@8R-qgyf2p<zuW4_BC*IT+JH1iuxg`p|6ZUHBEU;SrUd}bGt&anWjqieUstGxD;(7;0s||wQK_Z13Vk7rlzkiKD}3H0@rtlG9u?|%JP9@=8zkh)JXfUR73YBoFi<080)r?pJuq)aUu{}vK?*yAc8i8oiqaf|#WK>}cKy*5XY9V~Z5{&;h73$B><%{JQB%DW0e)bk2-HnFA^~S-x-p7U@Bu_v!d3Wa7oFi?0c#^1)mbof-iO=g;H=meLq-Ycm3>n1jQ=CqLvXI}^CawzQOp(s!RyOcVTqg8Wu^(|pxNs;qN<*i3<3fYY$sTeI`J0BWXqwi@{$~FqUqT91sxmDO!1yaxX}hb{j7~F2xd6%1l^g^yB3171K&z9VjtGJO7zQC8huF(r9S}jIiMB|N8{eO?qhw4`J@p>&t4fnc3wrYSU>#ODQA7K*yb$AQ%Lkplu<*_4ajegk`N7EiM`WP45uaHl}wsLXD4OSFGDJ7K)52WUeY_9N<SL#9c>s?XtQXkpJH82I!#&&<|rkdKZL&NQd9xhr`8)^M-9NuGtxIx1AUMwTn#oFU+C^te;Pid05+$hhzZ}p!-IbPpe~+2e|G!VsM0mb<YfeiXm%0!!m&;5&HxN@f<j%QgbcaWqv_`zXU{)n>Tfr^yd@;chH?!_Io^kEGPkpAxf9M&7!<Q5prflt?JO8Gn0y|(q~cX#eSvfR9a0?2rKb{N^N8O)2lk?3ZdW7Z+({sbNpl}nGKQ~Xw^<8$Vo?M6|GmW({#dQdkiIcQm?rf_iG>9?xA;BgP~LXY;4TSAYwzhW*E9pO0zMumM~E5Z!skap`1pGNy?~mQI^BHJ>*6>%#-?bbp!_bgb)4Ij>c6HQV==P5<p+wN=IV>KzSCN<a&Ee&ZYCw5{L677SoK3j$it>%8lstC<F)IUT@&(t_7aGsXtB|_9D)sSaQ-P47Im+!;(ST*4J~Ie3qPeM%na(6x=lgRnWs=YU7XwvQ@@0-k&aW=ptOJ^A;sXJ7im_T_HMa0XcpjrYC<~WsJ}@@V|EuQ|M%f`9fHT%A_8*%eLCQ%{rmIcnNk4)O5ROX2(5O%!em^Ij)vKheIwu`4bU;<831U_Yq_t5-Bg}-<LlX<*_4o6nC+fZbk!KgbQ~|9S<Pw1G7vV>kuJdM+LVI}vcM_I$$2pnU45W5ftW1v`myOzr-we<7GP6J%7#<h`cqaFR2+s%w5@p#$YCBfs}Wm9EeC0h3BgEwJs@}HSHwvC1mbFp$e}dqu=O{v#bZEcuhp90cBnIFvja?W_R}5`^l3036LI-{xNP^oGVFf{&4(Ilw{f~5m9_$iK?<Y^Bb9lK6c5|<!$R|9TVcAaza0p|rzjU`!=52M$h|?6OIcU$q$x^&l#b@bX|Do{<?p>?JGkOrn?2S$Q!+;l^Xw{4ZXwcjD<OgenQm`e^Q2rAdm*tpwcrwp47nox&!+E?*4JG`#R{8e2X|~NAh;8Bdn2{tFW|)^=1u9V?h&yNg3joH?y#R(+7b{)mA9JT5EMkRBqxL>N_5I+`EtBokRX$2mpb6M62~<b%xS^Lh4XsHB6j90ROE+ZJd|oGEs`+P#_?|;@;Z<__>^;F<x~i=kyK!QhlTuIaMod?C%r0-A@z3_IC$g=JzL?j4STAwyl1IQ?aPCq_{^}F3$K2*LJvIK9y9r#d>1w-lGF$J1BL?>BKdPF>zG;924CywMQMG1hqTZp#MsMsyu4EYv$J72^3X6QE3FUESoL;FoCa}74@<|zO4&BpvD;xZ_0pxJqP*G{PDC0h$`Z0MdxI+uA8pK9C0?#4jmh2QL5BP^d_=_kIuU~ex14#?Do*c=WG}p_YSnh2rq^(A*6~iDzYHYG!+K}42DdVOQ~|?(XSJX6S)?rj!Qise6-PGtg>4Rhr314^3R2Ewe&86z4i7038`wRu?M#dEIOEQ|<TLQy6+7nZ>{(XI5H_l;ik2)1MQ|a<M;q@Oi3Auq;dfCWdhy7hMrd;Rt6#6Ypitg-2Jd_$j@ZGt$Z6e19h>0R@$cTAjwhU~U(5XW-f)0$bnMN1>jGX@vvB@Xjh<R}^fu**MeE_YQb$lo9yjsynZIZ#fIhcol5%pkyx74Ox0K(G31l*HTpwK!>y9k)7dqW9XCk6Jj(Y?so7zT0Gw3!KLEWZ{Kjg3bzy(l1a1{@}W?(gV{7#*sNzu^SWd1=#Lt*Ab<3rpFV*<hGi1%eaE?pT~c{fx2n)HwUx>G~!8PUl)76XIsm4k%i<2M@c(V5r5NcnF}{=dpVsqiyMtI&X&quo5S-~tXe;0O1^28hn@iQPt#DZ=!&<)7F6ND86V@&P1Ol-ti*Y&}bpbpkGdCsKkx9U+{z4BPz<pC?Wb918$hoDOAF)EDPu)^9JPo`XjmQ@R$SX!x6PZtO>@@0|&8*r1qsr&#cp^GVVeilzlms8C+Qj<D&8QY<Y>$37$fQ*Wo><;heO(FbuCfNlYRWzY!EK&DtJaa9o>mxk)q<@`zFJqMH*1tU~CiT@$DrjwT3@_P~tNm$M$7oVVdeE9Vy<#yt%fg_@0vxgeb$&p1da2tAJTs<96@x8KMJT~A>?~_8KDUE!(_ZSGKZG(B+7lV<#xMko2>#>K|AE2%=$DHD^v#}D~f5%t;W}=o|{3dzoSU&b*3D~+c77yy0I2Ssrb5a&q8*-T3De!BF(DpSpm^0SxFyUGQ`E|KkCkV%}tMF)10*@P{_4+8<B}k~vN(pwyZFyAGj-_Jp{=6kAllc|moG`e4o&^xBUMY9Dc#|){DW!YqRtBEQfZA|kD5&_H#+oS0JKPlF+fStmY_zHYiaV2u`Myf1fC-YEAi%HoiMX5AMwO`cRa7pt20z<#k{f5nS@x=bW)+28V43BF@ll8HI<gz4!mYP|&!Ol!5Hu2q9Yn1xMdzz<)W}~svd{mk#<?>v&QIB?@nfIYx@XB$r3_2ABPObLUk&cb3ttco1sOcG_J==%aHkQ|_BKzuk9B&USnAIYL*tYx!%&TLlG1!F6>v_p?pZ=Lao~fC%4K1Z@F7`ea0*Ay=dG{{o67W(K)O0oTJ^~W-^xF#Sa1j6kZbk<4~GnResmF(RMegYb|(=xa$oW}SLzbhJ&e^5Gc_qvMZCXdoZ5uMyKG}$_IHV+nKVswvlr-We@zX(%B$)wK8jvfRvbdLGxCEkM$Ei?p(*xSo<5-%A6Ik7zLg*Pi?0()1Mc+Um59^^P)fl6%q0Q|7EdxL4$j1VzF4%6{s=p<LqSH66<4-$o9IRj|9~e%iz)f{@4_f-no+)RG@-0NXRvYj9w{Y<SAgU@aL70`D<~O;E;X}H&@w-GZmzNrFgV=f3lpX&14K%gc}z;9e4oRyS5rO1kfq{QH;a^JG89(w;q3SEV-ZHge%z6hpcc9p;@};NwzTnP#mi>Uh3S{W*)LlLITQGaN84V!naqyqfV!z_3cHU;<KAyBglr)k_?2GK(!r@LpTZU}0ctyfNkHy?vcbb4Km`CeCX$ze%K-z(BQx$Wfm;d>NzaBI&v#-Cc8*9PlMy)_2%8J?H7JA*7X;<m!`Ex(b|~PJQY*W<rIzPr>C{B*;#v@z!t0ATw`n0qibFu!l2RF_4evN)_9k@5h+lz{VvbifMMK!xOGLXu2Evs#`_Rwg`NbqXkheWmrMRHBCcU)_@R({kB-@RsPH&_sQAJo%Cdl@VGa+30qOsmAgq$BhOh3?^<|0V?zYM2tHX4eIPm0^7Cq+VK(R!Vb1GTiLP1rvD4Agpo#|baRQFq?i>76A;(Q~W?Q=q1ew!c`dNkpwWz*&$$f?pAlC)35Bw>R}>yO9IdR?v<M4DenQF(*`($5*tKcy~u0OfLtdXB8$~8wLR3&=;x<C@Y|ZU6Ar3+sY93Y8nB9Hy8c1{gmTzq+z8cP}*ia$jEP0#H~jT4prHOoiq?uQCw;TC{p}xb8{T}ge@K@gv(&Ca{wN(dG&)#XOv8t&1m42b9`H;)KjQbqmeDe4U1U7b={Optf@Z4({K4Il;1+~Mjd6gR44;j<id^c&m>hrWHmy^YV*EK`4&gKxRI|g<^r)B@Lo2{nw`3Bz*1(M$b+;P{8qP8AW{yM2gk&dvP|>xVy<u(aN~BMVFNMRyz~w~6Ls20#TKpiHh}S-ab<{%-5tWv9*(uv&NRA)$|5W8h4=`JEgtcu5Xc|zFq8ArT7NWw{WFZ({F>NJLn+@Ui6K>sKZD57O?&nUkod)|xlQ^gGE(^YQEE0VIykWq;f9o@J{68uq+?LLTO$#BYW75wG#XTr-6nJ1bwhsF<<xu_-;r46eNV*+`nXE&2V$b{+tdHDPefw3I78MB*YK5}s?0l;ycb@fEC(&{x?3@4CpCoiPu5Smvbp|7@NicF1TgV~oYO1^oBz^E@T)(MR0{_NggSFPBQ_zZe2~g9id0xjIRwbtR=NX@!8?;_pk#U1K`l_Ij?Yjxd5rllff3PE@7;SS40M%OK&IjKoT|xnw>23{Yc?p|e1y*R0MC3V82mU+Z)_<bjLDd>_tx-j7MTV5P|$ei{Ua)g^xkn~R4?o<>^N>Kwjzcz;`wRgV7rVH`+o<*`CaUHqooj~lKNeg2x=z{N0|$2(54J)(8Z|=!*te~j&f>974xbL-5-l~_YIlf=?KO5X@n6?TbWhd6(`Pm@o9;X99&x6H3b$nT-Xl|ftr3(>V2vkSAjlnkp)v}($37BXO)zO|1(Jy#FX+6sxvWQ$JIFTl@YOxx(eOsencQ1c_D&jKJ1RJvJ<Bi#NU@IO2r>7H>oD(W~9Z}O29o=dNS1V1Gtn)t&I9VkoL-KP0!cSam_B!qz5f~<AKeLU-D(_Z>@8(1sJU)x_8zuW!S8ux!*;@IWQWbhqCfAuE`sxx6qr(^`AAkf8P9Pt)LsyjtXcyVyh5FHHN7VW?VYOB7d+Rt#;@2EL4k>n-u=3yQBq!6%Xb18Y+50cho-iCAnf9tY+HL%jnAZ;IzvHHCpeGlHxlmLUNhx1*b|7Oi7IXPZPpi<2&9Q=~Dsg?`#uV^8hE7A64^C<rF6(AH@~fdp?zs_>~UE{5Ao8A9K=rL>9q^@X}1EaQnb3hR|m%Vfcb4nPizR+QeeD`xqrViN;XXW@XoMh7dGE4Fpi3tSDdEAc~u-j3?t-dF4EBNJ4*DWUTaud^HbN^FvqUo%fuNGeEU7(FBMs*<yqbP*Gz-$9bP|!YJ7->+v-d>nt8Hbwb1`?v*z&bwW(Ygb76}Tr}v_tCU9Fg&B^5dHuKF-j{;1&rF^0wZN@9*}It&KqTd>W%-1d*4~2_N0Uy_HBHS$kjr{A-_-J@{5j?zni^@log#7mi#qw|H2fKIpncq$au-yGfL&H`+1$)Y3x)C|^`|j2JqR{MgSTUxg@*ra=x&LE;xBm%T*MY{-C>&^YCuSpC<=-KC7@I>(5BqMg1j_|Z4(NVLyg=#eV4~DV^+3k@x2-HpQ1Np!%9%_&Vn|K5wuivgQTxdNP;F31IE5zqY+tXV22W9v8)5l(u?Qif>;XFNUs@EgJ+6di=W>%nbAiiQIrR$CL{<blrirwN`TtVY=7Iq`rpL$#YvNE_}|br86e?>-XssmchI>S+vVkku>1T;uY`8_j4~{`QaJ3uNmeUvf~`_ckhFvUo_{G)R4}a}Te=_(JfM>I5Y5hF9xRVk5D3g6BB&6d7kxQZfIcBAJZ7P5D?Q8@Uk_r&f`%CO8jwl=H)3B}JYd&2iTpPWo8TqMyv)gxc?*Rd?-vLO;m<X0KXkUYVfKZHi$ux2^?C=C7`YZX=@~?33`NQoz@Uq#kk5bm`XkM{g$|H`9bbt1Vs-0&m&<UaC64F^F%NW;s}B37Q=V``jR=vyH8{ZSoBHFS?${3t!WD}bhbQ)`mE(k2u<(Dg^0cxXOMF-AYLml2c+9R_y-QWVc3yyUljeaJq|)<h^#WGIZ^}64z_3@Bie-<941-yA458?og3}&QFFaXoph74;d?GatL=7zjcz=`V&KuVaA)0jfYD(hGRLCy^G|TW}xKWh_@4D#Opk9aoF|Z8w?0QsJ-x;ySfN8z!npPO$-KSN1#-Bpum<*t8+k*onFY@zM^m%}&#ptwr!vpD~B<@|MFPeY%r*>HMZMGk;;%sTCYCsVVUdjkK{ImVNvuS<*UF-G=p#7*U;OTGr4G}XAU(;>0eljmq!2?WHoL~mEK!s=k7W|}=7vTiTYX<B)x|>|OX~K^UfkCVyf&1mqabcwr=#JH)>DrK_afp|i4oY|UtRO7rUS4WiR;ou!WTi~t9qS2Bys<*R=o$S@q1(*+;Se3CS`uQlPxKm)(&wyaF_k|uKfO#@y@B1G-lou*97@G?!yq}7)vRtxj)4)HJ^PXxRpB6<ycs!dP`r=bD-I}z4YTHgT}nAui`*#$G=9?CIICV#GnXSG<abyc{^Mrt8sm~Jaq2C)&Nfrn;QC>T%5*~osm+(B6_^#wu~j!;r_Vi`ze@umyr0DwI;N?LKO+0Q|HZd9`BQ*BI&+SWS>dOv>+C$(<R?tsDQ^ZyBg)qNh>}5&GCQ3ifC(B7t<<fBjHZ6%^WCm2I4%xYnog`$Efvso_q-D6$&ySM#-q+Pj~qc7yd$~~a<I-XNBb1t4L#36&N6}AG>46D^iYAPo&vvA$Mgp%y^iU2{43Uq-RZ3F3Mzz$#9qp1&QcYnU_{)lAuE;L4F+4>;gj<61%d;Jc4{Amehm7?=OPZW<0HCYvbjeZJ=Se=>^Cnavd=ySr>Btcous{a$IZss^2ni0o_0K&iK7cMAskFGgfle<BIH6HX@{<JvLK08cWs40Rr#@FoqVrcP+LaML-c@*{c(J|v5b8LmS{AH&zEd0VI$3pZ&Py$cEOF(yhgHKE~G1sp^uIn6aekWnZ!+sJ`iS{mxcj!@mDg?4B4qnk46(aKKe%pB}8aNTG#YVKA`&4G3V6M=IVTtc$|bB?wvq`+j>jlEy(ZK?5NG!ozG+376L~YQA*l9_iPRz1EiCo0!YqPjU7$1{5ywmL)W;(r=hh<rXw|eXS8L0wBlFGRClOBWEi0%GvEy;a~!irotgu4TT?4!M75OuJQ9|f+$;s8|8ojikrbAq?EaGTn;pLSxv7RV!Qp4P7D!NXq&0CoS+_wgc1(wmkATbvA~3Lm%hGB<3N?ZfQl1DGPizgL`ghnXM>eY%jx*H&OT<Q>3hNi#SwwM>cI{=-Ent=$fSoZK?<zeaHQo?;-PJ3k5wC?lty*>Y9j|HwkPOt7Q@CX{UWdYS1A<eA1(gWdK^;PbbG7#Qe(K(BIWj0D4k508j^BL6D+1<vflGp68^IR=_{z;B!PziEh-P;10a);JFknA)GcCmm*N4L#?}H=Jw^G&F=|O5JV<>bEBJa!IhRFXK=Himo=Gk0wosI(z9`g82+f6hpz89Ai0AQ-Dp%o?(5DsmWhGp!F6C6?Dc4zA=!iNsQy>kqX&-e-fR{^cyWsT-+FB_*5e?6^fxmTa1boNwWL(RKrpUmR7`UkGQO76ms&qXooF@kt;CwHS)A?v62WCKzhsX?U_)&Ql}Cy=X9%Z^w5q-RXr-<DTC)B%=R2^TkTz4GD0<)lc(82{~28CgeWtPNKA7`Q~Z_%j5y9bMVLx~L*nUC{<&wW)wyM=&9QQrdYG3U|R%mue)x8igV690(V+t7E`zI>a(_Nt62qRt7G74VKO+h*5~IQ#$!Ap66DhwnLDEXXm4rY8*F^zR@+R;k`||9AzntqQ$@viNvY=X5?yYZF40>YKhDVfZkD^Zur_1(cRiHGPDb>pEw3mGpmu?F?z%YQ-Pj>e27Jj%9Dr-)&&GO9Y(i9tJSfgLk!4fJ;oBg^g0cWXw2OlC3418jMiTe(9*Xq30TDIP-hqrxiRAuIVggK1LVJ!(+PATQ<w3D0&19oSNh9TnVX*xlT>}Pm=y$s>%7e}s@<EIO5ZM7JUnzgsy+s*OmMXVf5_yZa?RJd{oPfd@#IZ6V9|8jATzKhs|KD+`aCX8=(^3LtV9IB#n>RP&wG;!j&caaY5n)4=neYmnZv%cGz=aP&sW?WvM8-lKW4!PcJp~cV;vpsfkfC|FDZU@Qkib}2thjc<YPVxK2H8kl`gX4P@#B{4sG!P`D#3)0O6QP&XOyjN_Sx%L+6fVXit<c%6~GwzX5`e{S*`EDnp$fzjo)2GzKSAk0dQE@Ui7091uxeZ|;2mAHdL<yk-0(OkxFSnB`0Ot5a_4BxL1Tc=4cSptW0jT}EscqQLS$Jnm$Vql(3#m$=O2OE6!Gv4#OLvx@`Q5SsZE%M<Y84fI0Hi$`wiU}c<Ifr$2pd~UshVBj7SB=QJz0A4?^a@AOhW!0}(;6nEP3n<lkEZHfQ)wYy9Xbg)@y9ee7#$D`yrC#-%k|19dUyZkwn(H#8aQM_M`WGjTu{^=0m3Hw<fo)C?$!h6pR-5q=^dN+sJxW5M3>8-au9CXIr4O)H>{zGz+<^L=pNscU?bbL?VyBH%dcI6}n#O;02k{is$oIE&^q-RJ0@!BKUVP;+i67iS^xU(uO&k80!zwQ34ABYYf22cBNY}PWUl$#`PyT%z9x##v#0A=6x=yJWe~Hs0mT1d)*sYTRd5e9)antJxc8N$X!v9NhnM}yLI3q3})sO4~A2dHdfT{~CQRFM~y?g-9O1j0cZOLJTA}ZKytLE*XQn#h^KhrlRP%X$6W<$}nz=eRz>|x1edHlhl2z-f*fX}n41WiTV579ow?vl12SkaIHK`vAZrr*cx5#n;nPlKAn5_~7&=+>;5dL>+>4vfL+94ckHEk%!z15M;KPZm^@wu|JBG*6~#1E}@DTJ~%u7Ox2poUJ#Mbv-4)mGmKjy)64EQaEZ2@y19=CtZXuT}y{iA4Grd*l|Ixo6Lx~H6_wwMp_(lrglP(S_=uJB0BkD<-dK$y__9Da6KC2fX`aOxjlug(390Y)qG28g4pXb1LuM121tl$t#AjAUA0Ree>gFU%?$}ke}gBFy~H1y?DBx)a5Hp%4xAoNRrm{Wa_zk}Te3v?=*-SU>i5|2TjG0DZw)mqKOz^afCvEIxy*tuqMv_C%hjwb#*k4Ur8*YAC$iujI-_iY5%$!9TY78r<Hnhe-;)n3e9Lo^(-&>c?<;`qC^zhWc2BeXH=?$z5uX4ZSEX6QT?E#}X7(`x)8mcJ;&Iv0y&)s_fO;O>8U7ZWXOzQWyHq-kV-4_TVO}xXClzAi@D+@*Zz#8{apYyX*kuKD+g6Cwbwm`2h?g}~N{QbT$MM@j6C@4`lEj4Wm|C#X1=)rDjNK&u)dRcdkc)qZ)c6tP>{B<y%Qe|(=MpZ{{pHIY;CI*&S+;Vrk22bY5Wn@3$EMQ#t@_7wC)3?0vha+o0e7E-EaP>+M);>=d0kDKXeoj)%>=GJ=J-R-NkUlbB}>Z<(h%+bi@(gfTq&ecSLw`$QwIzNT_>e9M4lY+(k>1XrPSa&4Ijul87qrEX$kpD@PHG@Pg3<A-mq|lpB;J)9Ek!;vz8&A*_|PN*5_V*@c-AU5keY;E#!WeT|Ze%D`^YgmTID_7=Cs%cRVe%64AK`&I2MTOCc%}>Jas_uju;~id#Y$to;D*!Wq$P&xZ_lqt;|!<7MnQ-pL`jFy#prhzj?lS6S9=e4_zw=3sdW#sm(8)^8fs<WQSj7=oTSv)Vh-dIFcC!c7TeiV+lHd@ULtsi>o?zJ*S)t}qy_b)uqeK-Q4v!yU#^yf!e<EHF3U()R`JRMl?}$Mzt%5x$OhoWf-Irs{^&6W7(*gmafswkAL6h1n5k;sI7a<vPxhM-@p2f>QPuU}f0@IL#=+0p|w{f^@y)3hSz^=UXbc$OXlh%@S0VvQv4poD+~yUEa#xY_R%S2H|oy?Pf+Miiy}}#WsB<RNe?)m+IfDg;eyQ{@2F_LU>V6;iUpme4dYoO>a+tMy)Kcv{Tw5Q0SCNZicb%zy=FyK*;Z>_f^97kcn}NJ3$9gqtd>Uabp%rm=EG4YPnjoxKE;AQ^Cz~d7Q$m54C_`?qd8RjD{THJm7VLBhDXZp|QCX4g|4aCd@TV<jR$CO9gW$?Zs-WC(_p%v~Kz$U{DPg(EA97Sksb%k-FCZ&ZQwV2;{eShsX14V>A;zxN+7vWEv2R!>J6N2~GAms)WRAr@Hm*Dh(Ebzncd2<5+0><_l`TbSwppuN-~qvSVOy5vhrBoU83?LrFsFj7UjvwC|mf>;D+(jN;>KR|W@*djxFXEZ1oVuut94Bo<VL{BB;{{Ffp4V-l_vj0DxyAXAm8>}3a`m^X0aSN46@RxboMbfsF<A?sqjWGOcE_pNJ!9Tv564b{Q;Js%QPJG!(rb?;CJBdQs*=GCf=;MgQ!mB_cypaSj7H_WKoNjLXYnv@QQAX&LdZMar7IV4iR8#`0jSQd^TJ;b5%2@aS+Tm9*mjD@6+LpgF0Un+ncxW*PhO82XaACeVGHx2Nix{}%{JF^X85c)$)`n_yO{mZAhlN_`{r;OM_^yPNzDm`(Oob*vaN^;$y^qw!+{Qc@wI4&smRIR_m-53$*nftK?xiPpPqTqG&8gzd{_;?CLO^o0J&WolpQ)cBmxt#+^;M6%V)#)j0;lsK!PrT%C?m!lgn&l>`Qt)$bI6$=>=PmIIZhN?U?jP|-1{-eGV20kqgGL+om09VZ-R<`|7T81e@7xcsP*>rD6n#^oYQHxOD!?2jS<KF94?S5>3`mRD^aG^4cJ;RGpw)#f?V~BC5aZ_NgJ2hI^9mjLb4TZgAEUfSAe&Xb7TbIxGa)dlPN=NE8J&G?HubLI@7%bZ3LQb<8WHjzuI|U_R0<}6kSTb9z~S?>Ve);a1QIIXh(ODIJSja$mZmq}Vgk!aeN-1Hbq-CFCZ!ExuXKZZXUvyP3k~wkX?XaB>0JB?vS+WEq(hGY5b!>(op}YW!<tFSWJOLo#!ch=i!B4?ZS}DWE;lGIDz6S9J7bW_nF%e>!<l;zm%s7mFA$>d>Ws0=LS~h(;6xtz$(q!w^Xe#AeCw*w7wZ7Ir(d^pM9I$4Z-PMp!qdta@I#2d#~LXgI&);^TnHkagz5CMx15p^`_x^%inr0_TDmTxr}DKqnouZ}QB0}O%J+-7P@5}%J!7ey6=F(G>Sg{G?gr_!)aUBaFToiEEf4wI4<A}bjkvQ6jod??on5~SaKoc+q)*07z2FRi2i+9n8jNA3TyU0+U7$reSCeb?bo%@z=8Ou_NZ}M^&^0*s@-MOs$H(Q~*3XcNq^;`q|A{@An8F$-INuwu@v;2(NQ>HSLNQI4L<c*OV+s^GWZZc;H3<LVvXq)i4P|>!><g^Oq7@}H@K7%Sp;7nm>So>s+yFXO@u^^`kmf{;P7%xN4yMK;GKG|1LerSDgq3nfYyP1}(zJ>zpTN>h;OPfmZif;Qg4+9h7Ct^slOnVU(Jyi<Q_iN)|4;o^PGPNY<)ablWfG$3qb2-GR$|z+Uay`uuAl$H2OeQC5EFy>iP&E<16n$z(7v3zsA7uiP@XgHw<@joU=*~gm57%hfCNt%TH~}^O{wwk9uCwDXGR#%2JN6jd&mJ;d*wA3dt}V5c0URhCg=lC%_3Br;;D$jC5{Msa*u;h5QtGOjL*p8#6B;8q#Jpo|Nqmr2`UDF|5_)GLc}VD;{TjP_Tt)TA-=jxP8!;#atYq<a<OyHbi{*)OD*YZ5VJ=A+AaF(*f?*;)wf&wqM45rN|)~=`;nJ*c7se<8B@`Ye99y-)!nKngfKTt(3<P8Nx6y4r4nqj$Yn3<S&uC^Dv!K<U=h!>n!ktpowWI35Jya)Ub$)l)++u}1e(f<!`6e(bq%Ikv6G1~ub&VIZ44eI&=#%<Wn9LNa=@jsH&v&=Hxo22)SQ{1yY*p<rzKjUgpry-Q*`ehH;yQ*`HPbXGljQeLii2FIovv3#ed<GY#ek9CtazFB3SdRnsxWo6F*1PQEn-us*teQt=+7v68;rF?>KLA-z(uNGm810J})^nM6KQWA+dh%Gkh$$0CE{YDx1VtUJY&cG;*UdJjd+b5o&MXtE1)C)rB2H*|OYK;*A1EVZ(38@a@;}Vh=?qkKM;>Z`2bphi^k0-+b7*(Q|~M0S>nmBJ+BJ$Au(cCepn>FupzS2O>@~&&C&Brzl_7^K~QAgE=HFgWV9-d~`ucz-=u%*p<jl0Fre>DUDfWSx#$_Nei_+8S&(DVPr`tsd#kCCQjjdQjp+Q2om{|cawh=BYX}O%i^%$n!R*bv9Q$DtF<L!HN#1Sc{NSA1K5hg*w$BZ`58Jpot6yx2Kf4y&Ae5($|%<r83vOVI=|Yi%4;uQ9YI{uSHa$hF>%m{8F-)6LZ7D_2m$jZf_b42mEJ&I&X=()8ag$w1Wg+r>5xZ+0UrDhtmG72Q98t&=L=M*beTZ+{N9Sl7IV0^TX$)JI{BLhI3%8FiP(dqw_(N<pTU&s{mE{5{BUgCeXU;uArQ5NF+ck*&D~Y3)^_p>L(&Ogf^z%dJ|w-fA-CN~iviNr5mYMOOqx!OQQyh&$&;-DCq9Qc8i2b`bw#aO4C#jMN&UgV)$)_G&+}h0&)x|bL8(GiXS)1gK*lFUze!R&7VbwG1WL#iVpRo3j`Lp`XDZuO>m=UcPZ&5AQ<7>~{}?Niou8iL1Op&CQykKDw4XZyihDIfgd9(OOa|vmaLe91T}TZOrr*=9u|=@vf>ojqkgY0-ERcBtyKfqk%j6yLS>0Pt=v5>S7iAE-3UD~!akQwuFN%b6J8zRwd>31Z5I>dA2)ZZgtqv|~_w8vCMuc0FXtP%86^1lqK)gTgJeoX6(V+rWI>Bhd<HOPHuo*0_YEON<#qNG3LD9fP)@wD8y~W@r2;^7eDi4LLrU5R`wYMfK$sI|c5;PI<1bq@WP$gYZm$fx;K9Jb89k?U59xv!L#;=!@l33tCVueA<V>o~Y{<Ay_V@Y*f;W2XfEPzS`0#O+;DqvmKd9?q&O->0!rSLYfdNYCf6Ecb24bY6;9_1mZR{gdTCSGdQSNYo6)&gOj$r0%_3T|G9N|}8N%AkxHjk~C?0TuU(&$SKf_mA)fW<v6yro>&lQ;xiBm1{(ZU}{qfpGm{XCx<+RMv`c`%pvT0QO%LYixii)8p_vTY_!>SO5mA|?~S(;zlL@Rq0g-VYq<dpwWgC>W?pU|_@vK#)k@}HH2gu*Tz=n1f|Xm)&gL(KUU4cv7Cod*j%S}F{i{+aJGX!0s>w*8O^A@xu4aQlNQzg|;~>DsCQ@CMhYearDwKq+<QX_1467JmSNEsqOFda-_7||ao8JkDL*oZr?4=%{uqh#GgT-Fda41A^9cdP@y=lT(-+8Y3bST4cwFY#sfuTyjE3$p5m;G7M>gB9)MwAWNTc@I+K@49)V$z);A^-%_opoB85i1Q9q0TmVLw_D!N>#FgDR^6=oiQX8GOh9V>^Q8iM0Er#h5wfl6Kq3Y$?}_YB4J3>&RSTPc##hW8Op(dnXZ!YWx$=#RI#4Bn4OmTj>eU1@IX)nv~au19VjLSRSX08d)<Lm_&bZjDa;R&am<d66*O?y^6SeQ<SSCu?j-}Th7<-rK?f;`B)!Pae<1ORg?ZT3i4T+1;2PoaF$)RuNup8AyX!GA8pRg#fgL{!Brdt#k_`Iy2f{&O&OI%r)%ITLm9!R;Z@ab49$*RjdYZ3$j#W*)w;Hg5tJkq_SL9C^vFlH`TjT%CB;}Ff%P-(!cl^CcAr$8>EC%LSr4Ymb7t>mQfkTVgfi!kT3@VY$H%@pApNYD$9;WdkmpbZaTuHyb%2UPp$*!9H@jTIzHJ@hZ6m$NMK@9r~r6Lg^Dv&G@a5Rx6gNz6IH;J8n@JFyk+}nsjtu5s^YZ?dZ^6$_Y^w7Ec(3xcKkAogVD>Tf&kKC2D1ulS;_1F%CP>?PXQjx67FQM&Dey%8nDaGOLZ1X~btO@MJnPJ$PWvl~r!hdumEA09SP~fm13*YY&v|KNd-MwlvK$n|Mn>i3C?MP`Al|WQJNBF}6534OP8XeK0ec6rD;wY#RYl~Mi9JaekrCAe>y#zhde0UTZf)gGzkgl+y_&>OWW5?W}Fva$to>ownr3obZ)ISLQu>@}Ma4fJ-sBJ5zdm3e@AD&co&DCc9C{4iMs@|y1Zz!w-W*i6$sdTlTqng;ZiA_0bg0{;O#iA>#r--$fXXR?2uov;If{Ym$C=?a9%^%_5$4pz}c!qYTG@+IEWX{hI)*4zIQ!ZBgB2JHBFM!6|yUPa`A>g2yzvd3g%j|wT%0(32PY*+fmoOpDJ`^Jz6-uwL-fl+_e8a?}?Z?O&I^T;-5e^F#zG;z2B@$&k^J=3M9fwYQp3)IxI=Boe_hUo>^38LJ2!D&$20_ifZAz^1l@`VpaKb##@j(Y2OWiU6RjLhFonfqeUKun~euU(~=;N566EB3<`!r!&0o1bFz2#s##SL;N@&V3KP`BKLX*V%43pv&5EQmR9uor=_eh>11S_5GI>Mj5iR~-p6_g!N$34FnW*6?0z>v5FT&9M<Q3&b8&*|n36&(|TrdgbJ6Sx;L4p-p5fMLA+{Am~**hvo7U5xAbMK!Tv*u2(D2ybov+OYEeR%>3BhuoH+iL%neqFc@LEr!qQqJps=}9+2R}zE=*n)`%P(#M7XWoKmoa#C2Lgyk(uyk!Tv{Ek+V8m(b>S*8Rh2jRzK(DIzWgq;M%v!vbTBf0w#^Q~HySL{T^SG{`liM$C^i9I#dZ_-CY{)q9oRBHBb-pskzEvDBASnn76CLfPmf3=cqSi3LLi#QtoguAD+E7M?7~uPXqVncN>^Lek@B1P5J$5D;^Wvw;m`$JyfJ%vrB4=x218G%T$g1dn<jyj4V)|F@a(EUzeI-7yngDd-eRv#pL`dtK~~zUqWH&vuO<MkwQnInA6apUI#-|F}1s)3tGCfDpd|I6OIe1CIZ8UtnauU3Z78#)8DDl?^70iJq@r&c4I3S0+SQ=>Db9LWu@QpcacK*g$)bD9J{n8%OV@ZB(&O#$1CREb(2zmb8|a3h%OeI8LMlrIEj{9`OvgwS5vl6U71OK_Jjt=YAL<^;C4}@a9=rjR-f68}?y&9bs&AKvDiitE3V|uOOdI;7{ewg};EL4+>pgJP-klMEU`~>j<SRN>X>chz=cGp<-Qe0?qqc)Cx>z6_joC{k%#E>>22qm_OgCRm^MVy|qq4FP{g}%@z!X=G0KQ2&qONRf<tm1^V#%9x5SLv?2}(`uPdmNXZLhGTww@@H#n7@I-?>LDdo#xmvkCcxn=P8+X$12dHYO*W5^BG(vV3G{?p~(le3EXC64@YRJDtvX}lI`5%d(6lK5Qt~MSq3pdKD!-cIt$97v4(xMZ@O^V@<aD?@_=fYcYv_pz9M{wNvF@^o*UV;(ZL@Nd3gvKwdOR|P5!*B!-ET-7_KqdT5n9i<2tL2fISKyp&ygma??Je*ykncZ7HioG=-ZmXOtd_~B>SOsrQ$LO&O|Ip@aX1}l4B51@r~v;&fr5YG<jNz340_YH6mG#YLp$+7#YB3as`k!&nwzE{lhYqVG1{EG!%UOAJvF<!I!K@N*b&2)9haSZHI<*eN{D<MSN2OnVCM!<!Rn;8z4*L?+PorNRvc+BMil`4C+bk$7V$Ul8L}sZ1Xw=vMIS|FDcG_19IZ`E%OkxvQd*51e5@#PpG7MZz&Me-yBw{e)HRW=StmC$ukcfTP`L1I9y^=P)4{%8{Q}V=Lt7u4@akprSeClVHkaw&mN-tSm`N0R61(rT(0@mTk}Jh)3q4BnIjmfIo)Okl04=nb(sXl3Wy3^MYy8Fpsu5&c?IZ=o7M}$boN4JQs)v73>_MfcBC@M~fhJ&u^C>h^QpJ~dca+HZ&pB5-DH0lxa@)I4V}wcS=rX->2#{!NQMKrFM6J%sQ^;^Ezs9!NFFX*0WshA^;_-TW4`6J<eCn^-|IITffFSzA8Q4t_jt%iR1*}ByS9=A;^c~QFhyZTqQ{xde@(`6_XVX7jy9Cjn;<WdBGXvGNVeW0pxUk7MwPrP-W)ukBL+fja^8l&1a6Vntfof!Y2J;w@fT6n00rEl_C6t~8P_6&kQWnz2a9tiP_k4WDj(rc<h#HyLb%;WJxf`Uiteo4F5`d%;c$lP~I*xh7V{q|vGf@ukdvJFBno@R;X+-zjj?h&ZkpKkhcj|WEn&{mQzxyQl$km@9lbQfAYD}#dE3dlf1j7}47C)Tm#Jur~7?f>t+e=KZ3GAoXm4>ir{&^A9Jk{D`i1DoolV>b{AA;i*)q1vRc9UOcVZkPG>qeN}+COiD=Z5eq7Xq{Aj0_|%zRUsbQ-v<z8RkaNH3M3xTyWC|Zh6K*K++E=rPcS@z_k=;L5&V%+-t#Hf#Ko8RE4m6S}sq!+|YZ#5aph45D7tG6hPD8!$h+5?U*K5ar+}&LBW;l@QsbORU*n$o6-^o)1m}IF8@YPzM=bJDZC@s<ck4#*?r9zWuOWG0I~V0hcg%mKpVP=<dVVST5L`f!~lHMi~95Xjv&%<KIwJcIWAlC@7J^cLLW8|a?}GoBKqVI3UrtLUpAr|u@>cl`{9UJk{0wD_BAbMF8eqOw9mMX2={fvR?|cZUehi-8TfsO`Ft(2fY}g^>(<IFgNl-C^W^|Tf)SgOe{Wy5ma)HLpx~g~BT=~9M0t_`uP{_K_dHgv1K0!E3hkwDmZjh*Ln8y>zKkpE{6E3Y{JwcuaDHko0o+@ek{p67P)5<$|Dpqvhj&8xl4il_17k)V1}{xVO;OhaP=)vhhTrdy3=|Pc2<jcq7((uiIKy}K&Y!d7P%)bvqFK$MQwsx94a%tmw<&#9fdN|;xXHXK2wU>*o~T4K;WS`F`{m;V24#dBSSLJG{7P*URCU?QaBYbGv$k;fWD7UM{|){Sq>v?hJz6mc7L{@^na{mcl!*f-AAq6eDhmJuhK2mQzDg1Cg4K#Ho@BX%_Y@lw!#`l@hz7$^ga<q|GF_@;v;n!8gb3u24;@ko;g|;l2m%Td$8RMFg13lKZdc5+^h|+>o8hPfKZq>4P&^_aqJcg&V;hMh4JC!7Y^dRj3Y#(f4Wa?6hQo0Lc%ZyJWB0c<VjB-k6s*L+y(wRGt&<Eau=DO@5i|nzfK<QJgHWznJo&+?C@hPO62UpQ6R5_s`UBUiM2)(mFHj!hLdLfjg4DKgT2rWC2v?jHS`~4|&^~;7rnIPyFhk`EjwL;eV)70aD2+Wi8C5fqi#E^l5=%}Y2t}lII-)F;IdUsb1nFe&KsHEb<;J^B*q^f0pL>c>W}3uRkXhB?4T9=tH;r`CF({z(HsI^TECKXAvS26k=cZ=R?{227tx~R}6cDm11E8{(%RGh)u!nK{q5uu3g)#a`9@iAwCi%V9i0B>6c5Q626bFwHDs4q2VtSm80|RcE0#hQtHD;T1u{JSVV+S%0(+cUy@(aI8$C_i<JXRv7YUplHQ_fZ}n99kBa9&D_0(GjI#z5M!<{eV%kwgkJ33KGwQc=G0rs)7okeB8QdnR}cWK6`YWZ(@#)!29MXcK#ZCJwPzZ6Dxtg%lg5`o>!VnVfMa7%QRyl4VS%og?h&%zT$VkK)*?Q@`tF*eMpYcqW24(woaFWBJKow!IvRp!1zK>e8vUlSril57fmAH%mrCKk18>e+>T6PjU5nJICMLGFcOD&``K=U7+sF>%ip2L^x%!#E#E19cp@Leb&#S#yA@)vB*jfrsQLqIVmf{!iI2_C1m79#VD05L>F;n6rtD_Gt&eO>}3(jX(X6cs}8Y|T@y~hWVr`z)Zp^uno1tajF`SB?xh@Lk(rc|M_W9jN_=P3>t`8J@vm5-PMsz_V&MU)IJS^fh85Q;DdJkd_N_SHFA#HEwu8om#a&)D;0t7KP@p3ieP#bT-iVgiMT8AFYsvP>sHNgH#o%^6W!@Bsw2rO;vZWyquDhL{^JjjVAQDL*?P!IFdss@?`+{TlivSb2J3m|^`Y@|?AtR2fRF0=!4Rls=I-9QmKkGW$(@2f+aiIYr#SdNq{pY%@lldSb5$P(B;D$utriDk$iyl`7;W`G$eI1$ExH05^Nb2ssgs_XM!MISk>)<~p&y>F>{Y5P3S1gXDJd@sC34itJJanG>GEF%|d#Wk3O89oySXwH8EW1Ci+1kt6YKy0KOxN_jOq3n;%xEw4j*b(CXrl#8C0W~JeyZ1jFm!WTOEE7+akH!-kx(CIT4#`-;cBQLbgy~rL^c9xh89ty22S`^gOr_tTyNQz<iYH<g*<0V$~3Pu4%(!FB+EU$L|>ss=+Hm@2kuljGCv16L5L-Jei9htdaNg@-Fh_=TY}lmflxW+JPdOPM<d?l)K8zX!Hev+&+Xbj!Rsg-mAu39)#X3}j`<>LR?75denBQ|sgT^JF<)S-zq*4+;Ih4lotMH-&eV~wikePZ*}PoaH~Lp4p{~Wh+GM;Ea{NK6Y*3Se*%8wugYih~jB($O$aDZKDaZWQR${I~5GpC$7`8gD1~zV=(VIl7J)L^32~xldMH6BDk_3s((WndL9NB&uo&`1lfH#UT#t^|6*F@x3=`U9H4*}9CYA}a$0kh@&Kfw_lk3$~c>{Ioxem<FGl*Yz&2Mj}#E>r`n8d-u1Pdj9KhAnF26G{+iwApsMG%=Dw&DEH)F$a0H<~#<J%vP{L29TvN%2KxM+|`{HRU(y^sWUD9NM44SBp7>R1_HTRwQ<)C6NEO=iXD{C(&#{n-aBIO0G#oDs(Rutd4pEwsDza1q3>eTeu<ncZ$Di4UZ{waNbR!%_vS`Z;hjw-_+?uDpJ|IXK7tzQ4#>r&*pRwAdP9wT;_#8F8i+wK2eYB$+>ZEw6mYHziX6v6Q~I($Pb~3S2O{Yw;B(sgaPl#<A4UWT@%)Kh$l-5!zHIQ$UcJE{?tA6H572=<_yr*{%=(^|2<jF{_n1|1U`zbty-ss=5<rBv+xu$9kSk>>w+)&^x{#&y{!<N9m|qLhtm42xT9r=*JaXRdU!DAKMPSsXWO`W(w;#V1$Y|~oE3~K-SH{Nw0XnAD27C`w1K*o^o_u*ehgece0T0|<mve*XLmN*q#33=;=U;23b~7zH8_aX3FI>h{jc7i7l3C!-Vg(1*5pDTn2XpyXh<+4v|Nlw3X~|<N7Sb)C!{j(p{B>_3h&0pq-ycXflYJe`o#@my$fNHh5jmxRG9|}Tt>6q8Q#Cplmu6DlB;UUCF-aNzSs9jMm{s>+6rVmS4C;dY*8>OF@P;2_Gjey>tTHP&jyPp&yj9hfl$1^-%c$oJ7l45)U(HR?3ByJapySDVXlWAK4Wb$Ol!2YJJ0Ms4tf%JG#9$~XyC)o=0Ee1d?aj={mIPOTj<h8Ok}n1U*JYTo?psBsjC+s!rDl=Ju#%jZfhm1!$nlFNj1K8LioPs03WJ?TFfz@JH*_i?4Am{y#p~D1f+Ay|nNSqtkE0(XQ@_wPf7sRb1*Xgr>j95ek+DjmPkM$WG-5p<XLq$cmn23#`cb>cgU{l`hGA{;rCNxWOlVOtPml?(Y>?|NrKQ4SNM)=^IL2^s)=}^)qGfPe_(-!^d&Ul5$w#L^f*J~9lWub$2*8YGzroJZkMAt}lFiAf$3)JY395)nEU1WP?;~%kfw^D-Q);jV#d-2W{24?v<a+B%L@&+(I|(?!orXL+7gL#_^NYTnaiJjJ#qIu0XbPBZUGi>~e&CE>t0Lj!YzdC4K&c&{1#7MKZC8r(U<1oU(X#=#$XJtRrzd02n|X}xJi!&nZ>C;|QgReHg*#W2040#L%8Y%K3k9ziH$AA#1F~`ZQN5ghl}%jE{TdsvbP-R9Nx8nzhVI;tHox48>!M0%X!#(YGEf;syz8D)VS5e@MUNg=*oxXJyt}P2P&or$OVF0{@X$j`qV+K$?S1e>C8R#A4SJvzb)ys{YlZ)${I0DL{Y?hf#PFyFCfkLQIa(?fTF}q`0dtkZ#FA`en31_;Lc1OYF^5#<KrtW?W;8kV<0pRBIpY+{QrneH?jlxe4%m;mHe*rRAKGU(tP@v5dA`92dfIaN9RLR{%pc=^i~oFG0@Mg2RiEywy)b*i1mUikW3KcVOQ%OmVWo)7LwvyGWZpjvQWf>{@Of}+tWNlnJgWotl)GyneWI{}`_$%rcTqWzIL}{qr8{YUC1&;xi8rmUvLcqS-}P+CR2ZDhA(A5qz&Xvfh76Bi3~kRmQa9yE`Vf^&G4!n$If4_!>5%}eE-zcr?!Jn{ttF63elW}wlkE8r0a5Q`UZ&R{*syLfd{TaC^~1;*DF0)u%@6NQX=Tp4J(l&F0VUEY6`}mo+dH*suP%tH<ISTr@tUu$C~X^i`w3yEDX~8XztQ-c_Ojukq$fj+7c<jq^i{n_0Q=eo>PX`+P}0OUK~!GH?k($S42JPou>lajf7m2hUB4hy&QRaCyeLyFJHw88FP766_uJ`A-oe#{+fu9;@WM6U7R4Nr<RiAWu&YFgG1?>3GTelIkHE(@%z@{bEAGi;Sd-a!)&7(t$c{zZMC3CdPYV|va{q;QqDPeo*1JQxAMPkIkoDuFCHf!L3zzWZu?<NM!qp~>P=dzw*p&&5gGPz&80>5PfA(P|nQMm){KKT=cso`AOZ#Q;Z|b8(>i&=M#S!y(vZqUWn%4GK!u#DuB6V+&ag}FVSA3eJC}coG8bxDz9mhrs@u^N^Z}{{Vn3Y=6$sa_-mH%yS<$RS&JXmdsQ?W1!56|Xo9G#ySYkh9(+HmIkWE8}?xMIYxFOiOTEycS~yhq9H5pd41;={ezuY^FN8hczC#o-4(A|v9zZug)pHW6ceS^d9Bw((KZqpMKYo<({V6Jv+*SGWc!{e)mqWv;@@zl?nld9S5JMl(HulK2UOj@A(wRaaGmJ&q0Feikb=uEi=NFcIsjY#-SFrXhbDmrcc!`(E4%E{R`F5P90{VtgIs>69t;vzGF=?d+CxuUVM)x=sT91zXmK{sGT;=)Z~eTF~GGp$QUlREP;Xp)_j3fJMLr)F4^%wPvjA6sUZJNqhr}m+^$a5h&7%+RrG(-i**n#;FC6N^&I|_yCtVfArp>%6vcLiPnAK*~7aKS+g$BAcd|$U$R^k+mYq|e;!oTFFsj`9G*R&v@-ck15L!uHIL%j5O$q~gg6FxJj0n^y)!Q(#<R_`ySb1@2!;d+^*ZT>mKLK0KQ<qWNO0{yq^LwVDuCaGiyl>jLk-#P#p_HZ<V<6f?frty!ffu_?DM9O5$oRQztOe)7nZoij`j+l!=5&~Lh9wOVh1P5e>~t3Mb!=Ujt9ksp{OpHjQm2FYyPhynqZTbtqm$&pCfLESa7qp_L?ne<Ul>5({AGm2lO-bWLmgr@Jl=H<Jyja(~WnvB;d}|@A3eF>>glKn1l1BvR?d;TM~bwA8QSgLLvP#7+|pz2LF20vbhm;{as*cBueHW1=E3+;_)=A3BYTrriBVi1HNYK3xk$mk9V#MSzyB};I6OSflM-;g6XlN39fbUJdZP7SNJ&u&Z;(j!qyS_dS-8>c{u?5@+&EP2Ns<q`9-4wQ1`fCHQuneSg6gG-S8W~$3cbftpqO@Qic02JW%Ga6x1EWQmJcfY$6XxGN#ZtOiyW7IA>oH5OvS4(DySlSn8&x18s<~D7GK~6mb<m4(|t(3f3JUOBqo+7pQ1*<nSfwfgl}@GIG%*671=&w#^@T5N`6NtxdNLv_2EtUy?ibvHqNyJ5$`JrSb31&ga!`x&FoToUGPBhb1GlC$u;Lx=h@Qi*THbz{W)YTKa0cSU}UC4tT-gCzt8-gx%Us&<4;;hgl6kIyVR%g`)0+SL1Zua%~cTymtv9X4py)t|d@({QcLOW4w$Aq}cm7*AB^y()2uV%m0>Ol=pw&dx9q+U8cd7izWCyO{B!lq=2GjxsAIj(=yUYp0nhlCY(N(<T0RG@rn0p_!8&xc1ldw)o(3Fp%?8bJ|<M-5>ypTn2AMu%?#=>cNdX_BkhvavNZEiU1hY-yatacvl}=r(K(FTbTaTV85+OOhL;lEUlmYb-$L+k#ur?iW3z@F#IvFle;X-_L&zN+;n0apb?PQf!ZeaKuq^87X2c9`GW_L*&Zkz=Rdyl3^6JXGG+MJl%G+>itH*h2EIt_Hl8LIYi_uZv{X&O8q+3Zt1DL!Mq+MfEwETJ2yB0-tWW5_x41(o44hx-hZa#5-Np+D}y)P!^G2h5>=!+x(I@U4hjEpTt=I^tT{N*^!H{X4dzN1tPU<*kvf!G10VfY2pk$FrNqVu3?z!*OJKC)p|0TRSSacJ;ARzeA!kAM5}w9811pu9|n#WcZqKpjGwW#nO~8jXcTy!+P=>yX97I;S+f&^CSd>1!G_xEH3M_heC0tzCj1KlaLTUuX7Qhpc(%5LVa92y}=jA}jd2MxHi!<-Q{};*1<{eQfUr_1q=16_^~Kbu2`>0=6*7#^`VCE==zHuu(w7i;Nomr^*9ceTt0-6_&>`|9~u@?WjBm%(_P-CL%Gc0@kOqo*f*P&c(mk89LH+aM&@raQ3<>7$k{?%Ezormdm39pw&OLYKq8`K_LPF@}mLgZLM%l9DUq?&JR{_p+B4G?o}klQZ-V4D&5zYjs@jVNZQy*(yx|_Vjm>ktgt~{5)cLicGFmK%u1}DrW-K5-`npfoE5+R((kA6Z+xi>BGCj`I`sV!hS&DPvi1Qf`7<TAVnlHgDofY9bFNo0t?u-xh;HvF8&4Arp({|4@Ek&T#E^WILhNuDlT?0Ocaa~{gFX0M`PEp%#o{6+Or_F~It(?OhDmHpIRfN7(~~hLEl2?+_J6CFXUL`RNM436X8BtynkMeUqp;;y?SBCa@PA3#gj&NbsC{A7$w)qky$;r$%76}tYead%$=pxVdf;^cN=3D`-zDK9LhfDy=H+)lc|*CD1gM(Si%bLklUu`0_vb6b%pVgZN%}@u#_;n7`~ipYamt^5?8yn#RH9s}fm+>n6F++;wxl3!^C=Qk%yaId`oR^8^1;}K011bCiK$38+DwN=yFXWYmGqJop=iXB6OxirNZUsz6x)ybJk0wZBger0^4+zNhz73CSEPQavecd@5y2}eP=297fsR+{2k(JXR&nXz7Q+TGWBu~WXDgl2AkNvqkGCRw)u56!r%Sae$&~-|2gQD7c-g6FciGwsQ^*)`zuL>0l1N}Q`A5`2788Gpymh?8GEP<UArjXODw=w~jwW^&%LkeUKOe$&(rL~MrvN!*b9{FAR>tO7H>D1Bm`4{a;+`byOds(BZJ2vH4yKd?$7SsYa%+K)170t*0U<gG<B1Q}9-7&-55`|R89I$)qKOS~Tcwrngw{ltw*Z{KfiS5vAxEPDk;2FniB5`LMtVMip(DvMZZwBqev|UXjReyywoa|?l#bEa>Tm~@Fp>gO(FDLSI0k4(u^+`}jU-)|p_F&B1@8^hin*ZKoTwJb5CTuXdo4@?fwXr4CQ<zEo&FWUAqNH&EC14zg1&L%6gqeQS2)|EW51|uhoshzaq2q(>}q5RSNEnp_HX-Rj-ydfv;JEx13R$gEW!{?W*b6YR!M5g3xJlQ;(<#%dA=oc(>hG@Sh)IxWnOO%6vxl!Ky6_9H($iCaf}U!Rr|TFfH#jGVYHn!C3I)J<xJ9bOeL#0rWh~CP@wCrB25pBn%v49csSrPi3Pbp$+R9snK`*~bbRCN#dFU$f3;Q};q<idhv32<XfTZtd@gdj%xHW>s53zPqd?j0<HV<mP%5?2@@UGH5m4cb0ID}x^CF;%ZF4ydQ!cLCRCq^@G;*GW$p{8HRxyt9&!Y5k{m@BCm=s-Rv>g=PRH;xOp8ExZhqG1L1+OhW**&Qd1;VUuWZl&&>f{6D113@e0Dj}Q1GHl|)MpM&+aulW^=<+5IjsgNR_3Pn%v{@vLFzD~0xG?#xU%ZI1fT7~?UzE66J#2?e>j0+0#&7Gl6Z$uMFu5&|5=isUN-U5P1J-r8>9kmmP9xug>TE@o%uuMMF*CVA$2^$@5Ey=7c{rH$Xkd=hp2L(rfj(hYz0^uT?kGag_7w=V*1o{HmH%UHOfRB$LgJ=EAg=G{1CD7X~JcTlWtmrYZh>%6JX&*z!r>c)gs~d=mCO3w(7&t8(;mFd{r+TFF@&y1L(21%<{stW&;r6`0tJ;!W<7>Qb}|csUj)lVc4RPm<`%Rs$^nVZhh6_^*gZVkG-XRAeOHqO&JB)M8UVCnGno~)`~L0vL{P~jNN~b>PcIowWRSOafm>X%K}8=;AEic^QyOIC8LksABz|y;*LKv2h7s}3ErWzQRrENy}7gfc9q@Vd03G}<FHB<bEaCUibCma{46$+(^+37j13WPlbiJ&2aAkURqb{5+3Sl8%Rmq+{t$bpUwG&+j}<KpI4Se2IgSSO-1f1Y1qP-58DWjjJv)6ld~I^oCEppL;~)1OnBCuwTKX}{J-#AMf6F=q!7U+*R6BHdtjkpqv@{M&{uX`;)i>FHfCsXyh8N6}^(w}L$Z3ZU)1`>+TLjH`1KY#-gud&0Cwn&oOCKHY%4xLA+87Fpfg3~{55KnYiV|@JUop9G{H`1jvfUFq_^QWfk04T7Ud#_4&?wrj0L7HlorG1}AAb!8-``iTW<oBJ6HKw0iG>R}#0TZIZKTou<4ioDFK~P8m(>_V(joG@hG2)AM9SX6QOYE;ZgASv8fB$owC{fg<&4v~Jd7$;!fHMk?Wm~q5I3}`a`=T7R08~&7F7WeA)^|YVsSex_p`A9KnKU1PI@7Ypu*hLd3AjQ<$bxa5v>7$S&dl<vW?ji;8R^Zilcsa<xU{FdkhyO7e+txOwD{59SBIEUS%_iVt+Amlojaip$|{m=doV107&2f4hJ2W5kq6xnWBnrkg9;{RZWrZo2hzvvH@`;rS4z}i6bM<%<}UFS8<zM1PGz|?opv4R(Ivg^#=gb?I01VwR86(&17_=6l0Y+DF<XdUWBNQ)h(c{5RO%e$>HuE$Thn!k$+*t1*`&Y;m1m63v_gJ5Qv?*hA$439D}efEk)6Wp)v&v7{=Q93-ROCRX!W?cS63rF^X*S&Jn^7(mY>x^mD3)B(pd^s-8?gNPp(V#s8G8!(>RaM?jKQ@LW-tSF9NP$>V29hF2_f;v%#;C@UU6!(5TbGMtq2(XVp=sI!sb`d%^Yc4P<Y3PfuDJjyxchle2)DlBayRLH+FClg2B(GNlur*ei3l(s8u2m*lE*7EajuE#RkfL9Cs)8yQpfh*L0qS%&dpCd$Rzq9dNm<|bSVO}6f`BW=!&B*R4WO03_cA{W0$0u14F%KmLX1KsDT?B>KyhApkoo8(%6I4c<uVyUg+fDDlBK3XPH?q+;e;#^M03q0#Q8+jkWMEp;3qJ~y41Uy8`_Gl0Dy?=v`5DhddfPdpxAI4g?%-1QG%#P9g`((^^<=HXA4E~7+KM89eo5Od7_3O}#sx3D>Au-5ywC*$1vG{-Xal3Noss_(6&4~;V<`eI4=O-)Z4{R4wDGV~fSpjBJ{U9)6I-3udC`<jfwE~}=)kMeyLC$FzV^UH8&`vu-!XCx!sv`ly70ZDn&ObBb}p)lJ@TewrsCpSkoKwXVxj?f0Rdex!T9*PXsa4~7evr}C<NErfw~<~8+JgovP~FBH=oyINH|Y?=!5LYrGu&L+~hcdJ>M>*YTY!-!l1=}GJho<V?14nI<d1>-$2n1zu{Wkw{C$5<+!)905p7Q&1IVSeie1)eh5$mm1!}&D;lio%ECPBP=t6)m?duwourME;K7PP?BR}{TATMSXlKKRFu|7c#Ctr2_7{_sb68ZQ@XCeomt`{i^MFWwL>y{<V|N8&usnT;1~m|-Fu!q*U-j<Sgmk-kz0f;PU(v9x;cRv;!y|`)-UBbAeWHR`zj+)h(6rZ@dsm=om9wITY9P^stn5Mx{796rJ|V@782OmK$Z`1B|Jz{|D_5?asL4!rlVWr!>Rj6U`BT;$K^jtJBj4jeXwkpb-m@^>yQVU~<cx>m*Ph!bZ2Xpi@uL6x`iRC#A5mjb_4<>dqm-*PHPof<_J6-#ZJqoGOSiU@j8w^pPs<7!T@poM5f#ax3rU-t9=rNsmjd*`y`dDBH5P^sP64LZC(ca?Ktzp`njc|gb*NI4daXHv>I&nD#Lbq1_J!SWb3fgH6zcH<sEAZgyr}H^6?wDcGuLg>`NhgJ-3UmB?~fu8S@v(rbxibwg%SGDS$Q&~&1$zy3eZ`>rjB_j1<*=CxY0A0xRJ<)P_T=WF-{2>i?(+Y3|hHCC7Io@mi$-Ip4#ic)kdcp8`(5dgAu=j5Uk@Q+djhwkGAgVv~4WhLZ&=gT#F2Ur3#4nT(@3$i;IE!>f!#+3HW|f+lm+_Du~AA=40v6Ko<5CmeGSvUWc|Jj<Y;oijlMXZYD#(6jKMzp2kNI!UH44zR#Uh=p0>d&F3kHvGYg+M@cO9y~DPgY)`XSpqb@{hEBH2e%_C4ZJ9@$W^=u#VR;Usty&Xvh5&IrKIxgXqLSmx;&SIY#B<IA3f%*DW+8_+o8x1`2fLojF48gZ@<6Bo?gBivfg1LKC%%RpyGhR08RS$Xa3c=->M6&I7rII%7BKo1$#$SZ`bE4%*{J|u7v*iag6J1+tY0=Y|0<^csp<7BUnV_BZWam=U5lm`*=Wm(L_iZJ>?RUR9GqXjM989rZ{e-2+dK|0(zL8k#^wYU&$zTxy-GCg4rOKi21OL!F7M!hHw2TtJo1AzPo?L`q;~UNr<x!1*cM#<O8g#s2c87kUq+ax2by8DAz_Xmtrnu5QVdcv*Al$UwG9)|e}&H%+2A@oE|pSxl;r*aQ{?A|H<feSx0*TJ<ruV3IaYG^Z%%}|t+Ugo0qC13uPJ^mF^0kn%Q-BDaxw0u7N#SbX12ads|MXMx2s6s69K=0*Ju&4+x&qq_BigY!8^(;#(;T_BDBdew!hbfN`Rw+eSbDvYpBZcp<Eu07@@lxFIBezEx6ktRN5`2y2}z4%kW_Jw-?TX$_Vi$LZ31cH-%=|08@~We8yrjs74~A3XN(do%8khoSJRMGrj5LXu=eT3)y6mSTPD&w(j`>5_N5@HqA^N_i>M!TvAX(W?Bi_j&HFOO4hR^MsCu#XZU?weCMfpMOnLDBUtsp8n;M}S<5mv7o*B$D_H<vV;2Wg0h*!L!ax~Sw8c5TF;GOHa5;dmLcv&a)d3--Cx_#hUO}-k47Vp>q7D6zCcUr;C#I@Fac>bw1-}|%^NspZz7b1#^X)`rG>hebp5C@vsT?PJ08vmf<d-e{S0~7j30hCxzC2Z^*X$B51ORL(WbalDw_?H%@o5vqXN=<WFTV*bMmHZ~FsB3Imy=%x0PbA4AMuFQZr?CSvFU(jw)O2oKEAo^SMEr&UNmg{18rV0w&QL2uwm{;Qp-#lZz@pjdT2`y&}XpgQtGQ`0b{p#e*QW2R=VRw`o81`^{$IgqSOOaIuu{khC3S_AF15g{(!)oxtjTV9hN`1Ae|nMrd0fd%)X96`>G#{lVGy!jMgj^9g+%{3<ClDaBJn{2H#uWP1z_1aPDFlA$*XmsI(9~73Cd!!-e}~6AIz`=n^$XN5aPm9uPp1DgE<|mzc7kURAlFZUXu#xq@d^X<$4apK{XTnZ9QjWTF@1=I~@=s@xLL=t!73p6qVjr!r1chz`a`k1i83f2(pUe=6ZcBbB!T!uU+*`K_v#-Vi8(97swB@T5N?qSy-gH@1-j3B>VuJ6#(DQ5X}pM2q?bN_4i6HfM7|(o9>0*o$jugZP1|66d%gxNf+>Id#&%z7UfESqGVQZjJ>jb_}l)hY&-p56Kh+LUgQXQG4i`P&aVG^;}rKhsH-nv!*?b=c19zWxC=(MrcPC?2V|EHfE3imZ8cM)T9NqSq5X@h~Nl;mZHW2uBMez{xI53H!qS~M~>rTp0{xR9}AUsvsyhPTO9bBzz|bVd6ELKLS>03<Nm#%SgoGq*I8B5!f&ut&y#66_bQ2U#wts5-B~IF=itg?n{^?#05>aOHW(r!zP&Vn17CGzo5vzNqAwga*n5JGh$64_OszjcX1|od<RdzVZE2idzrTi408a!tcG+2gi-d+TLZ8>uV;u}W6FCz|3uUAA5kW%+>GKVNt|VWy<<@7R`jcH?tfOmT7=ol&ccB|IS-};kMQOomv7+tqU1Si(2sjIBAHYd)C_r;1iY9KU?Ea$0D8@w)+`QY{vW8F&iQBpQQJRwKI9*O2H=onO+*Y8b4xzDko#8VFw(bkaloB&a`qT7!Oh+UuH}WQ|l4RW-d!*FJ;vUv<nN(iS6LHfD05f}qyw$l>6)d;z#5Wcn_Gx-7kC+7nhXxKr+@}$;ZbFwHXIk92ju`Z6EPV(`?U+kfWiro1WZ6S(4F3p1HmF#VDVtIM#jB-?bkx6++g=%gIDPAiNy9Gjs?rZ{Q+&bWQ6Qnn#rc{&A*l|OQvVUTz%o&@%;nhH$-(KCztW$Nt1xP<xEZy$PX6Rr>y$R1Q==cSsUD1ENz;JZQ!7OfYI-9>@!z=vL$e~{`U2=#rhG}2%FDdw!97CF)*(^uLb+vr)Tr58%^!cpl3@pTq}zgdv?r&c))pOPfX`C6((50U#2>9%fu1z9;fMk&fYYqbyFb(wiB%aiGBt`IXJ({DlXU`!bt6*S7P;B9*=>0x=(zv(VyYXm1vFis-Q%f3(FXF+C@uwNzOqx5q`u03W^CgifsPdx<-K-XSX~k7EpAF<?5vepQ1okbZJp+B;Z5~g>CqKmq$W$NiF_ax+PZeEay$J&r`&TU8nL7y8u!X%A*>FOvj<5Njmq$>n*4`I?lmlpQ<R<~j^=oHq?n-j6a2Y*-Lr{@tmhCQ{n@Q@i>udkS3<Oa7HTfZ$g|l~v8@T26{lo!C_pMw6ANSL*Fog2AIc7BL7J89IQ+Elx4Hcq8IHw37)B&pfoA4$qWrAzKCLcG_o_2Q1Y!=JoTH(g=}~?Py|Z48&NYNN$b&#kr?+V&Gh*T=F&}hytrpdFj1<|xf}Yg#?yIhvr;)C%5b>1?%?wC1&AS_tR&zQUDKtkKU13(SpY8fa`5K_?xbp^{2?B&(r`zY1Ar3R`shMY{?KEd*C$QWRO^OJZyWF*`>A&ZuLl6{C;WY~QRPrLWh2^vN&u05jXb@OqgD)^12lUdc1QcM&BXfu#@2=2^ApaY3$oM=i7$aHX${MA?E|U`!-LhIBeETpkZT%tDkSC>)L1CbdxAx1=Qj1+n&Uow+&+!k`)~>l3F9q#sq+LqnCRDc)>tBcUOoVj?h`PEU0QEy_=M#(VQiHjt`nWvqfTBh_f|ben0_M$Eu5mb7qiYNG4n6xPj|O|hI58kPcKO)CH&DpII7b*wPxqv|WxEytbR-+XRC+8bH17Zvx_}8Nyc|y7y8a4A2B#xMMoMq-!~k~9)@#L9spQ%24!t-KMdW2+W~>ve39H_+3QXV%pe!;%CJf{>C<uLdA$s<(ia!6=>yfynOe<jLG?9*1pb_TtO%Mlr28`K$=0IOT$UneH6TnHzgK0XZZvA}x?Yf9lZgEQ5{Vl8W7n8?>dR)e;8-wa1*uR1eWVgN-vTx^jWA>kgXRncYDUcT^#|Febq2m?9CY152yA24AC&=QL%mFlaU*#3RsF_fcz&L5@f29AI{!9RD#49f?Vl@QC>q3*`%LFJagOEzk#d0W7)7aQgR!yGy7DQxd*WlnXeo-8=jb_tMXMC+)?lg>*Z|0SFuS@p_a77{W$_SsDyH?qQEu1&QU}mb3dvoX(Xwdan0~>}Fo;%<cQos)Af_FNq=N%Lggn=#pF+CXWUjo1Fl@j7K^npI5#f?k_jq)M*RYkF>kT4iO*@msz?ti4x1f)MPH7J%eNyaAnjr801kU&6}WZXQ8r}uBJ<6?f?sE5isk=tr4V|^D>fG&%03WYLya60o#yM0R95$%StOYWXw&O(xNRsrooTyVoA5LuToU|2G3><!(7eDF~GtOPy>hGNzOaAqS+dRevq2=MJ|BqMbgXvF83ku6EAmYK`l8{y`c!UYBhyYiZ}Un#SZ-XS=i3))GBp-|6yTiSfpVuPb!P3=kVs8E;A?VsSf=0=f=LtWXF`3(*(!}yT@+}WOaO7<Zn_dvN{re?1mpCpK6AxHAyAumJ@uNHPnjpJOXCg)0%&<e>J*4l41(WVc(P1n1wK-qSGoP%BqM!bM5=E9kw+`lF)a;+Gs2=9c6pb-Pex3-6p-seb!c#cw4FG^6~y1h93pZa#li4QZ&E894n=&+V^U6uU!<?nd%@6sGh`RrCB7m<W34Z57B$zm<Q@-qy^rq0IL@r-e<GSi%S)$g^ZUgJ&jKV1+_mNP;8ar}{>C1>$41N+~N9xL?>Wl*tKsoDC5rZB_>(>yL+hnfS>;S#lQiQ!_s8sEAIfeR(E<Ez+^)x4S&cfV9WMHQ8uLMB#nydI^Mt=$cB(O_-zuc@uRaR4kWsMn}_^XXwv>0&HDv{Nr5C0S9vZjdtmA_dll2|y^M@M%Y2q5y@xO*Y)jDJi+Cd#W1dI<FjzKd>2Jw(JwUi5|`oXjo5Lhr^qo%&QA2Cy3s;RFK{r5ZvYiisBqi3XCey$L~o|yid<PUE+<x`U>IFPhQFab5<-&B|7mC9S#H5{~QJCqpS;`3hKEh+Oxlc950UIe`Hx4p2`NDeHwu>t5NrLDz19ir4EJMQj9x8K!{qR=^;Zd;JaU&Ub0O%=a&WxZVO@C`^^AA!%!DhZ?lZ{PrtkiN@Ese8fh~1>*WT$kAq}=B})rT^)6)v5;u`U7LFx=PYGKyEAufJJ6xa;+x}3dGYEpf_IrUcMbHodofM`xw+TeE@F7*=8YouBuyCVVyr|4V@C4t}CvVP>fcN-E_=$*3qEJ4u8)ScQIwtAAx&F02ox#{GrL~t2V{ik2JTn6>Kp;OWR2qMVK*Hf<q>j0Xqr&btn!ta+);?lYW<!|Gd4&yqh0}#46a|`|R|!7UzEf~(%S#-4;-)lpaF}GR{NP+$%l%95j-ELrI^%DeMhNzR2sG{W2Ic>9orL$yexYUCy^BFplBvI|*|2=?@V1rF6b!uul*ci#@K6NT*+o}|Fomm;@Rb>Z>2;=q?TdD3NN|^>kvVf9{lY>04rxv{=uk_D1bh)tlCc^Mj{)+8F$()TJvNNRuSEGqX<XaO)Iq}strq2I9(46@Vt|u}H2mE0Ig=enF~i&)D-4_LD=U%7g5&W&+&BWbuYw8J#%aOnO2n^Y(Zpq5Xl!04$|#Mk)Gm;0{T1#_DcWvEHutkHY{hy#kzf~JC6(1EQGSoWKN1rsBUz^7eX+q45#NIA!E3|lJHa?Td$8RwCEq^vtD%TN0?A4D_v~=DB}z~n>OflJsXA~1Q8=k_N#W=uOcUk05<p6Ka=ku^_I@go@CCMNMRClH+vl-q4NV{C3ndjRfMz5yAesQ78S*V|$#WHonuuC{IW)8Ah!J)o59F(q9Gd>fK!_y5|G$3@P?#opE*rE$A_-u-oxt^GPF_^FUJ_Cg&gP7k&VfCf>MmP~W|^dATjjk)?Rzq$X@ww2qo&hF%`%#B$q#tFU265Adkhk*^lAi&oE`~7O?VWlS-<*Lyfm;)j6Z4Mx$V>KwH}-9_q{bGVk^nCw;PL<C`2in6&|7YkeLW%(;W2K{T#hE0oC+WIRiKWkDB`Ul!Lnh1-DPY54z|`iQ3(9hbqEq{I)vd5QZt^ipe*+SDPqL36svx={hdgEZhL&+W{zS4yY97or{P^zdB#=`Sh?Q%(+U-zy)%Ta_*(bTNRwWvS$}-%Mk%YoyK@;H<1cs>ql@_BeS=FVFzu5^Pe=;lb1J&A+RICeP42Qp;6;M8Gv4beA+bOpgt3XKxE;~Tl-1R)p_Val*N)OYR=0pcF|y6ZO&2xRxflz{D;(4BgLs6{DympEO08ksI;4szn4zdB}dUO5jDRG+d#8W$UIcHeMm@oHL?;Lf2WXnL`rA846=oW@$oYOVw_c4BKdiKCcK;YB&_C-;5rEd13}9P%51dZL@zjj3kY1XuTPTNp9;+lWj!J?Jv4BYpuKg);qS!A>nkXmNW4DUN?4iOKe<;&#eW*ooB|-y_?w9}iR7s~q*j;xG2+uh(Fy+*kqN!0jAqx6JP=C?{5X7pE;g(XXOaNiHT&G5ZMrMfBr?o(JZi}#uH)WELtup+um34v8RB@ObHH{Mu`8k@O#Qkmt`H!wh$OC`ZNxEL73f0IM!e+r>K8Ls3zj}N33>GPD_kwAkjEJP_WzFzfCl97PE8T~oOdAr|2^taw};QWO|CRjz)S01dv<cUYsh;JoY}Dc+rXIaEl~i!tRWp4o>4fOlXHM?T6);#=Cb5_WqJ7%TnKy|?4gNEB-x|B`~kj=vm-L`qH5Ka0@x!OaNGPWoeX6?`ghoaS~`c?CY*pjYf85=IPl|5otM|glJ|<ebVdAg6!Wb8a^8aGzzo3AZVTw*<f`MNk*_Bsk>qwsDIyJkjL)L65`GA;&8U`6i(U~2RnL%$8Dc-kx9MqAfu@%wFIJmQXA@*hnrHF_!S?RjA+Mc-wo}NcPky8DLyzPma|CGcV1CAQi~9>F@~bj8wnWkzf}~2RNV$U^linxUNCI(@mam5d?lTq3dD{}02msJ(ps<+298A9%Oc_P9`G-$(61?LZg*d%iY(N+IE=*>vpPEsB*#+vRv^LD#V%&q1IuhuC#xk)O!%fDv!3xjK&Fo)Vy1=@`G4gD#40KvgAV4%kubibQzDYWf-e#<5aO9o{FklaV(+*qy+DL)^@znuABKb91Epc<Nm7$<N0#U^!u9*2i(f5>w_<{r}uxt1ybeor`ETN*t$;Fbq#E_Xu+{wNgN!I=2pQ(zlO_*-rf4tGHu@OtNAB6}t+r!mUbl*Q~rz2uu|KKw_>lFXenn24<5T`@$I8slX@`fn~46}Ixqg6rPRV9K_6ElHTcmBTGQjJT(b2)oqip$pV>ga+kBkDB|yFI|6@0AoUJz-w3h~|o^5KXDQQ@|}u@2pDReJWgO4|SBkU0fv2uyX=WMZpw|g1e5+1!(ddX@lk1F(*c*lvR=~e0vVHcM~*(GHFM`eRmZyRo>;olQZ;LG$!-^K(6l)xSQWQ4Bi)eKhURlEql;spKOi~-Wh_%18#{&^nhxBY2aHyzcS)<&#2Xbh~x}WWJDiJRR4l6k^vu0wdbUu|21ubgEz!--@!F7UH78_$E1g5S#BQv0S24(QcL+a5LKvl5mo06CHd|CZ#w8G2c>tjSGluYoycbTs3Uty*eX5i5)P<Y1YYy<uDO^;7yy3y<~H1kh3n@C@3}j+;c}u=Jt7{R`{d0D31b+6r~1DnWXBA<<f<p<(P!LLSDgb6XCNKvkzrb(4iH@%3%Z1)M8!+7KAbkpSJt6w<%l-vob<iwksFJQ@Ek_B9*>*C!5r3)UP-ohz*>Wf3or|JrhzFQ3ROToIA)=rn@2dU!j8P1b%kx;5EB!lTjipoL0T)*G<)ih^+6?Jsi!;ZShX;T?2L)9#a)Z+f~yp`u>WhC9Bo5Ovw%CX2zaMvGpT#27SM&TW||5qzaIhp0L8KCy_*m8co)qhpo5Gc)CE$GRWd?zq)$<f;fV4ewmfk4+LIhiLwXmlV9YhIy7n^uCD9Z&oDp4(&q?=$_B=b@b_UVX@$jhbLyW?v9Kb|R;C*p@1v%=4)smZu{RQ`QDG_-z?Ps!xpy`eZuQF<P=wdNNKt{NpF5kF>Zc{zA;i?A^Uiqe>^e#)8wNx4;$0O>sbdZH)34wj9(}Xah$_5%NfH&0IIl7~#<MlHG-7|wu>jC95d^QN}3(juN47IN`%Qg5gE(A`x%pv0$se#Pzwo|5MS`Ob}rzxU;nk^AHrc`(-U8Tw%2rzZ_qd>>gb8VcBQRf?Hp?D=<)mbG~9{dw>r!a_rm@Q7pLIZb3!yEu)fQ<CwzvxB<H#yZGnQ1OLmHTh!(TKY;Fec}7*~%z^#Zy{!U@;;^^2=+Z7yr-U<eY*0Tcm+5A7P4}YZu4OqqQ=W%uk)_4vO`4_ppbifjFLf%c}>6bW%jvIlmIOKUW<B>pIQq;WdJ}PD01cdcNUK<5p6Nr+5S&9Y0M*@_c=2NYGIZ=^9H2-iXS8ljvE#259Dbh$4;WrhrwDxeQ}DUmNr(_~aPvvtcuu`eL=I2}!+=2ThlqrlJ89@ln5=FmoA7Fe|bv=rULkVi}ReIg8j+x+FKZY*ftKtlT4GWv=<^C}wABckCrsE*fy0=SMUA$hfeJ`?!sYES7{CifM_?r{w{fO7#ds|Ip`b)T8wYPq{ke5cg6KqY{a)B9Bzy)2m}AQo^TxogWoJEU@q=GBhK6+#Sk=2;*Er217V%yCr25!o{yvLSbaLTqVe4oI5t6n_kOJtsMe+f`H2Mfr-xkZk#a3FoBfpbZ<#aTMQ7}mH{?rQXkRM?Y_`3@8zuJ*)|kfgEIUysCgcDp$YH`6XtZ;(Q7~_11Pp!pXE~%-E`<l;G*>>6?E1<8I}^xW9B}xc^ZwN(*%+xy2*fz!Q{jJp8M(p*D&U3x?n~ZoK=`AvuYPhW`Iq_*OUa#O2xroGUh`~s--!HH^P|c4P@ZrfKbMf&WT9y?G%Ro<*X>kpt>Il9b8^wtCOR&jK;B6M*qE+S`0%?BUQ=^r6TR#-(v9#@zMfFCzRKr0_ITr0oF|j<VfROlEu`xq>>YJU3bqk@bK+I0Cv!@@p0xh%$B!(i>!}3l)PE{$}yv<h)my*2ZHYFZg=aUp-+EUS^x)&U-tKlXcK($lv^zPG@npLbIHexha_hMFJVY8qTwP`DCr#m71m)*-DFVA-=~C4q}ua^0d21-yEW#*e(Cl3*f~Dc?f4ngaKwXnBm-1z6EZR~@H>oZAMIE_i@BXOjF&|?*)1Gy*G9YQ<%N}fG>9CoS9<R@jfrQ|B9m$-?x)`&Ks(u6)1+&;BLS>T02uCK3r9gwYH9#rU&i^xP%u$gAi$jj%VZmns9{5(yL72b2@8@NKJ}$Ari4&0uB}3h^Ba@7$DQ)zK|>EO?amm{jtpj9c1TqDeh;cf^+CM><XS%cxSv~5gK`Sv(=^v^s$1XLDdUKCKhM)x?F-ghI{f&L4k^CTz)7txiH{631OvfGqRj`Ce`qinf-`+P!M2KFl|P*gu4NOz*nbPF)|o@4Jif9iCd3O<T<2O#AQQNZ2}E7>nz!@p@fyj|I+CjdD^Nfpj)d(uP@b)Mh6bud+ZsSaO+X;B2I7og1UkkVg?$-YUWWGRX);pP=nrRdWLiiAxX+RZe<2*n8`>W3NOB6UKvMTPqbIo_6O8O?`)YBW@l-d!<Tco@GOIoc7x{4#N&R<HoR)eX(adhs%^wjXUr**6yAb*5yv@=c%bka;3ALDg9I|H2qeSbBsWZRQ<o#AH40^0X`!IW`A*8GT*14WBMe#YDG=^4GIL6%RsA&X74DQF``xqqqfZ_QAe~nN-7NDT?Y#KQ@)2i<HXNfPQembRKnS=%z^au@G9ouYVQqxP#P8^sP1Qw227Uci1ft*gy4!mbHn+yCXTAvCSPXxKuv9S+^)l6O->eh<(Xn+8=#WO$9mg|;;2r@j3yb8Zb6#;O22YsJ1kbDQBEY9aW!^=@e?e}F6MSm-2Zwq(?rLEPBTeEAYQ7=YBpv;O19fdX5S{Ov1J>J2N^WEv;EnEGwdhb^RC&d~qDOX(1m?LY|)2M1V7Ti}SJ9jNhCyC}cAXF$c+cwBRR?A?DOg@q;zuX5hv&lt9P4G@KI9ZI?*F9LQ(hD)C&4A{TpEy>$E!!gck&83w<y^BFKx44ci~ZHGX=h%F4{dVRC+-bQmF(lfX`mECA^ga;1c=k03x#bgEss!m_CZM|^w=`5^<#hq>Z2jOrj{r4d|RjLvJa6xd=Ehp*$I4)e9?%|WO_8BJiNOcF{5HdNJ`>%F{MIbWX*4o{F65KGi+J_pdW0zPOfz|BhldOgS6PzE?80+h(@<*nc`@`u#<j%iedkZGoQ%Jg{yNGlI@X5vpz1p$7pEX-mvTm6uFraN2valy=1dEe<g@UIwnJL6!!?fvG6e>VAzwQDHuo(IxYOBdps0JbgnX$ih@5d-nsi&SPS#Md06AWc7wZYLWS;w7TeD&-DoU}5m+Jipcg<=pmoiX9;u3c%`(bJUg%~(_|^ahsk-_rISnu(NejaSf31JR;L|fJLuz2Gg<<6t$SEET<`ePb^zwzG$C)Z#XvAoCx(DA{4!~i4*4fGdBxS<I_&B?PjQVYX9T*7=Qjs(5j&7y;FV%Fx(~>ke;O7CnkM~29K+nyOqU~%!f}H2=nja!bWj|PbA{Y@U#6sIgBF~)Q5P~ihbGIH(=mvDe;=#Gi>MN3p?PT~4pz#tn0<!5iElLa(XaW=~=QJW?Y(A3*DPL&O-=;l_K9Qq|ht5s!Gb-<-vJBp{D(y_ICHm1gPph6bNa#BnQ0A=^By*e!^al2F`j!+184u#O)LndWp23eQgu{a*sCK?05%n!PhwA1g0S;}}h~}}RH$+;m=T;<{lOjr&F>ryz8;Z039PQ)^tWx|tmD|Lm-7kE{dMwmnrCvy3q!DWiJIraeIZ4CvV!SDYWRUuEsrTC?DbX2U-GRRXis724BdBs}*s&Y%lBpRytZ8veSIcOkwa(ys>T*o%$Lr#?r>Nu|`ZTl=r4BWh9de3YHV>PeW{E&u;$U!a>7vlba>GLisFuBME+Af%-$LE2#t?C9Kr=(sUYUny!{U~r1I>FK0Z>gxhdjVdywCYsq2p1sMAf!Mdr%j-ucx_+A=cU4HFwP8rJ+)=rR7CFq>mKewsa|_PvcfH@s$RLi*T6Zpz+Mi_hq@dkO<kH)^V*EGsS0^<@XL6Y}@w)VA=b?psLTK?f_xWB_JH7xh3Y9-a<&<T#ZY(0X^E$;Hl1kew=D`Z1~$Bk2BmCXBR?rxuVuUXlD>T_qBH8tMn3#nU`6s(6rx*;y~LvZ%r%TczXq<MnH6Gk;heO1$e*Cid<{@6Lvq`Dh^<Po`d+^$o1Sy>HZDT#S9k%x>T=EvamBFQFwcTL}T}|ty+NMqBPIpGyxt!|K-CTEdER0DL<ZQ$>-xzoyAxBz$gllKr?JY3Qj*m+yY`{W%OA2A>Zc%h*YSgHI=s3h3h@i*KPBDzNr}MK*VyDog1L*b|3Qo^Njl`KwVg+0W+&eoeyn*rfcvUKscO*mav>NVR=TxSO|d8)@qdt9j@;7cd_`o>*iqCJ!tBdE^LA!<*8Yi8+9KiP!v7L?xscSU8JRL%l~+bHZcDkogHS;2lJsaF)DEWLI6(9TTgLQKIbAhAjQ@RwQ35<rt+v)(CCM^AW=b<!C9B^GnET966K6!XmZ_JNG~`KAnxktqPnk<p57a|#55D?Fh;8^9bgk;(oc=>UZA^6pv!CwgA66s_dk%<M8XeEWu3nm=a;Rfd#13_vidi7oiNNTxD!GxSK?4(?*A)P3KZ9_dXPToW3IsKZZ(R&ThP{;oZkn5?Ch`rgFGp6p!(J2vsmZFqhm{Dy!Xw94F6Kx21Ri<fr)BgjSXVA>Emtc?hNxm^3Iv`#s=E^)OECF;MBV3jxNV!Imz}<P$V7Gey-Fr*|4Z@>3)a7OeQ?~+8-T{v%POu+i7xxVrq#%X6P{d^x(8!Yt+^MOP4>Gz6rK#vbhuZ=iunjE%at!cQbUyVUm;{QBVbunz6nJ%q9t62Q*~xT@Oe~zwKLq+@x81*y%Ab$V=SknpF7?jW4JSjn)prMek>Y__Im{6<6T<WCSJv1CAz@R)IO3hTuFBATa0%UphB@8j+MYh12P?>=~bXo$~z%MknKi2DVJ+@gu$Ohqg@c{WkQ2?l`Emp}i3z4Ixrn#14>WA&U)w|9S>cJwrL;d>JEj$$S(h>p1^$Es$XlAmM8CLjZGx*5p#kZ%Fm}D6DnP7ac5&5&E%8BCI@P8-{a2WCT7q;l?yEl#KB|u(tzzSU*Y>dx4w$rwFTxmWk~|XNkw-X>0Cj^cLT+tQ-q23%yA28X6<zkJ2OAq+RgDtVo>=IQkJN@BL(?hGmusf2<Hl!$%Y&x{TdZ=OkjlV)<T&_I;0<UTzQ{(~r~_0PK3oTL8LsK7n&C_{&wB5#7cOLS~toj1Pua8*8J88cKC;aMQ!=XHgqg)GXqrt{>v^ZEs7B`!dm`uo!LyC-<wW-8_xfD5!qAE@hAXS&PWf|Gt(uxyliA-jfwEMWG}`_FcZ9yOhWrVAaa7Gd$*>{CQ<>E&RwK+oop$EZ*g>h)4tu+3zM=ciUz~X*<A`&VI{vTVbMAv?L9V-hlc6DoIH9`pZRIXRHtaYq564?nI(o1jA&fU>Y?Pu%esco;wr17wAnPMF_k%>Re*rfrpeV@--p!Cs_T8dB{Ztc>x8q>Bwv1$e|2JN<pFo2h~S&k*le8n99(vBUFWgY8%WtxajynI9@;@oYxE7^y!*+VIK*Pc>&cBx+y+uAm@yH6;fj-2apM;>jMn~A(@3d<=mt6J#g-7G{kS~l>oWLY*BMj#*!%Gpf>H*6~XFOTKNdKcO4RaV^g&v(g2wcwW&xVX@T6(l+GB9#yO#zXJG(9xLdL$&HG1A7VX8VR24u<4td5@0-Y~L6JZh(g{rwi#7~;pfbWVcNs<R%Ql-!Gvk-u<xTAujp?izlER}F$ue_hSb%)q5$=r=@HblvW+8q}ef<jp%5H`2*rp4r!@d&0^KoS`f2*DISu--6*=|j;XBTG>~q2LdyVE6NP<TMDOI$a;OLNW3N0qWZZB|G1U41Tl8ZsdT3sNTZw)*;D%AjCZXR<^e1o?%Xl>j)||x`s*AyEZQIa9kQgbl?P><+WjQFr|m}aJ8wVUEa8S-W!*sX_wzB%ACOowu6P=^Q8Y4Zj?hy6yc=BdDU7;&`!l)#*=7F3RxR!<EIdPIpXV5eBmlrg83IgkRJD?C;FcQ^Ew9^ux6-tRW<M<_7OTPGaIQU_%?DB-(%9~)NKZ<f;g78C*y?TJ8Sok0bz9wd6f{0^X!DpxUt$6OVTSeJUaWzKdr1IX>fdSFdau84q6ANA59VqP!58zO*F_85Glo*B<Ls%R*|hMI8!WVGJXpNmq8I^N=oS9HXI?R^614S!248>xp9~Tmg#<Z1o+<Q1kwzS7?5RP^4r*U>OlSPkwL<~o!hArdrMPeKaHE9{WAX|eva_@Gia}R>et!#5U<ZOX_@H(b>Yxr?^5(>upA%`r1RjoFOxYV`B$ERMRVK!?i5T_sUgHvE$!=C<TKkfH=?e3H0Q_U0h$5n{BE6Jp3mLT`G4Oym16Er4f%XpeI0EI-kb0-<(Q5IBj+@|*T7hu8p%0SgMZ`$Y$pKY%_u#Zkj7fu>ASnPeLJIjbnjj=>J)|SoKQyjuR4G}`mfSfEX4TkRhUZpYG`;wh_nX}7&;C*4jvAM5NQyrDJopf+>MQM8tUs|qce!;BV-}P42F#6j5In7n||7JgSLc^f(h<pSqv0dB8CQo3Nb<=XBb~NRj9zQU)L&UeN3#1Lv2N9GL&gJ<a767maf!7Txk`hahpz><Tr+NMrW|f3W1xv@n&t-W56FFU|F}c%0p1__bnIm(j<liS-{sJXW;g-5*>@sR+t{+OPNX?=7hZS$G1&6w~Rgwg7^zX09~60B(|E|-B8}u;l4V3p;JlgeyPt3{%EkLJ!D1TnXzCTflW$jNaGi%^8!j$v(ySX{VDO_RD`5hWohW@_|k=QG=fp}l679(K9Fat_#&(8a09pe$!rqXSC^t}5R63`Z!Qu{mkflISeJx_bZ!W2$stliw#ls`)cM<lFjE&vxTw)Kb(kesS5AejQRb-SxBB9)9z?fQXe}}UrOja(=`e(D0%&ArqdYSP=2kZm?=*tm&Q_dylEO)pkLbMXpyI`{(6^_{Ww|<Jf&(NDsZcC!i^)bWQ+1App4eKCV{=8-xJxQ7Kjy%n7fwyWHww2R)rq7Su(hTZDV21P1}+r`AL#)02Dy+B0furNyByPv4TNt8W#tvEOl2<v_4@qbSCw}y>}86z?%gto7bUMb<JoBhP|zmNMSFXXyJ;ZvX^oPp27PoZ(ZfJvpKA#6LoA=4CcK-GR_uhN8QyBU0Fao?;JpOrzt${EPF{hkG0GGkt&Ausxv^C{eH(qNLsS>hd4KEhePYYXHnVyJnK`9<q#QnNP3FdA!J0g)#)nu94B$Rb6hyNl4kN!!5DJk4?J!rFj2r6pBsmmiZ|uh+V4C=SNbyN)wuE6|i2FERwbhR@OLG=q_o`@JbPHcTgvC*n+Vc>DaVdz=EwX4Kj~)!Q1e@~&perlkFg$uHS_ok@%4!%Q0W^-YL~_}xp$CQ-y60*|^j4tmx!<k$h(Lo?0O_Yj9n>W~RLZaqNIH5=!*B2bX<klL`19TB4*#HVs{GbsN>F3%MMrIG_%|hRy*BRq+9y#6(-N~(y3P87aoTxfr7_nKe5XZPB5A)<p^-}CphbEVIF!dx^H2}y(1F@e;!Tsfp!T^PR!Rcb1<@J@OIAy)fjVq*nfx*-J_%s#lp|Bek?%57JL?!&NFGcR21<IljqkC(dAclN;?qRzVms7K(W8~R;V~~vX$V={-{&R~!eLHyDld8l5BfQmyGyf69LfBe0=N#s+v7m(GE|fU5N~j-ukJ&W)K{%dqW-84w7nTh*(qR?J&`faCeXDG>oQ=cq)7}@vKMqrcJ20{75$VTpQl93>_Z8fxG3I1*qG1I{a!~XuR}D%!q<u<CQ`xw6BsO8HPfCiF^a+zo*ZB*PKxrokRK$$Vs@h$H!D`0c-W_G=ro1EQwoMQeW46GUf5l-fp~qB$fQ5k20_X&h9$KIW~0&C5yu#5s#jtHZAXS3sq{Z9-j?Xx%>A<a5W;NaOgbn^XjCH@VC%&DnRKbzY$Lds+?S|ox+qm8a0wV-RR%r262PBO6x0|BRI(gupA?9cWkjn*bTPB^4u6P6prioW1h|5j{NDh|+Uyt|P)$J!Ig79omE+e$=^tQrwRc5CBy#LKbTc!v29^PZ0e}G;SPYv94<;F4fJH+Q5o{Gah}eV3czlr+m13akfuiRVW`ZAfH)%r_ZIB6}L^lp&2n7vTtycHmp<bg~WU9{;Vi!J^CN9CFkqj$7$Uv~b05srtkpa$vJDHln>x=$FnbaauH<J)Ps@GtNF+VE_hZnt!@)KcNAOHfzMKFN}yGei>BRd|&r-Q<)q%uo0LtnT!hKFrk<dIH9As#q_26Zho*!v@t2}c<Iw={#X&=+s!H2aw%M9Hyx52>{>o-iVe$@~(Qlk+N-C)&#vsB;>zESOVAdLSEO`5=p1P+YVngaq$=fCCz!nshxo^nnjqyL8VfOLU!?bN%{UTA`!%!}pm^M;=Vj8211Kh%5||izg03dpnS2mk9e@VSM#g=FTQuq!UKm;nA!>&BhrmSb+jT^aB(OMWnaR-)ug^6LB^s!WCo=nb5F|Oo>Elp#g=<p&8yb@(?^>(}iS4)IkLV*f1W~KyZLwrvAtV+JFgEco{@+6o%h>nQ2%6jQKke9zG5!Fi9sk2!KFK0uGTv=LzEsNMn%}hSBLl0v}Sx^Ya}~T5-^(C2Wp4J**KTrvRt57;`x~Gc|0DG(?4v?w~hj0(sygjOz$JOY`hhFC=xuI2I9(&<&GK1aS;B5-Ri)=9U3Yfiv<io&?eK`YpbsoCoP#O(Gt0j#|5zjcZMuke=3`Cx}Cin7TtYG@|nHKnkc7ZolXeAAdBKj?z#Ua|9H?kGxLys<NmU5^LLw+z=>YdKT_Nwycz~YVEybuSsAG=HZ}_7{w+=z$AzomQdo*`5~SnslIHbR7}i6F0Ef1(=;hPvh>vOBMv0E1vTso>_G6af{ut)^WaR3-WF_k*X_iA>oXFE=@U<g5Q0Gr4ql*u{T&}1VQ;WnDqkv}Fc%G@Lz%%5)-2z2Bv2Z>dYo=Xmq$jLFf`c<i`RGtRY2-7gw+y7ctrOMY@i7nMq|x%6Ufc!FxA!}f^Tsb23UYrSxN`{VO;s_Z>&3TLSw9Y!84+09~MR;8A(I?6ktUhJ|mquwFP0;c}|7!=Vsi#C!t9v%<jvG$i!--oRJARQjI6rp@QI$_dH@`9+HUr*&Z2*CX^B(&NRwr8U)0h=)D{fmpdYx#|o2f6bVX-m{oRAn6T0)4D^OEV|61~(BDqqiEv(r!sFQK*k83;KXZ%iS~%!+f{hs=qg{~%y3$HeP~so4oRxbb!Rjubh}4~qse&0~A_=(nBYNX8uE$9T_gX>_Hoi9W#i9>Y^PfQ|pO1q_%m{^3<e%1n%kY6Mh<9Rs#SEpfNkq7|%wC|($gm<lwMav!Vj9xn=z7fFsniTT$RIoe9Dzusq2o@>VfDTJE&D=ZyWA9I{&#bvpLy>6*5E==q`);Jq7EE+!(T^SqtP8z3$_dNWt*7eea4q~M5y4$La@8agdu3HJ~MB2sU<ujNW$~_6Ca0;T!al2nAQ_Gjl&g~xC!cn$|t%lSfL_}@r4Kp3}$sAl;6!3@}}P{{!Be650n40eLzjckqOcws>t5JIpX6xfdRp?#6oWD*wuo}Sd3c?&Wvq>;-vAAj;;)&(^ergB_SGu>kve&BSC$QhjJ>agwzTbc0~D!^FezA?N}Y+K_rUVct5BS)x=Tkg;_MOeAk?zc0HFD^j?~ph)hLCaK@HYo{*r}Lr|@YIRCkf#Q0)6IMX%{$sd}+F1ZNx8%g#Wlkn-9sv>_8=0V`_MF?^tpI5Q^mN0eTs2Pr`!j!XMrV$;f<Z^d1|F&hIMu!^5K(#!uVH}2{^-*(8Fbh+4cG-h;G|zf&B>54!e28mE60{2@Mh{J@X~|L4c!fh^6EY6g9OgWZ2tmo%R~{S=KUGmozz`T3lWv&>IeVI%=uy6MD(KnBnFTJYHPrWFj_(<ZWSKuz3@@sCC0OdpH3cM^3K!IigoVQzMDE3?ap~3iv-_&pSB%xMgfTMVF$|Ugb);Hp!6`@{gafQ2XrD*@1aTN;oYg|aV#ku=zsdcK2`<7+Bk7v;l|x{J&K+RP!hkIW@ED4NsFVzC?ArmO!~qBth04L$IFaNM0Ej&VVMvsrnFz;GF)TL4f*48h2*$yT1O@;A0e}GLhCHBN9P6^%KY<5R^5PTIvGUD-i|5B4<goDSV_OFp$OoMcBNnpG;@+*seR~y48t}W}*Su=Cz?#sgqT>A*YYljK2AHJkSWFSEj6Bf<CD*`950mIHpVjadazZE5E4T}dr1pb$#3Z(Y$O1*EReoJxu=xJP=dw6$|H{eAi*r%=XLEC*W!Kx-pz(>c35=nG9@jj0R|~i0jejrE?)Sjm6+o9KVeCpz<aWCVeiHGTY)+CPdhY(omxh4&vuaqu%GD|%s{~W>lLcdCveWnCCq`lH{V_p*E>ynAF2n{;zEZy;$TC8ipbw9L#C%hAav(oWYN6g3W)+^ta#o}$Rv4H?Nh45C^{75@Ak={#JO<JPoInhCSGb;7+t)BGnrva}_jYTHg0lFiK#jVWf+iF_UIkCI<OA+jaEyP@PZ0FtbDGH5L&W~;zyoxEJZACmqC4zH&x<!;4E+D@(h|U04cTx?S@>T<)<Zc@Zh<c$lqe$Yn`t<Rw1s!nruP0CW!_1FTS|=T3VMb_#fUc<F&$aSMeS~F{o98e>f5!3SJi5a&R}aPPzvZD;mkHaa6X+P5EcA1NuHH2UKgk=_4}Z|wR^TMH56afntJe8D13*<R`hpKO`dt_T2}wQtbRZ%c10@Ge9RF#Sp=g!E?+(@+rXrS=Cdy_VfE0DgOor~yr+%z81vlegNdjV2q4<5pfWedy<`;tC9&zIhN|n#$D#nQPuXz3zOMzFciAjUK@HMc_%8iC?5DuDp(Zz8LjYE}O8VjH<p<Y%kV@BD?qU2apHaP%T*>CGe!QgWa>?E*f>pTh!7SygM}rC8P&q0iAl#Rds(aok60H^WW-?SQmU`qKK)avdcmT<d3<<2l94QJeG)gH>bq@LZQ&5WW;hI^LzW2_ikK(#kE--Sd9BAWKwm;aw2sw>odMUvAJc;Xv!T$&Z&F?qkZ#hD6-sft97R5$MR}xQO50MPJc&qRu*;H1_eiS~Me>|(QaXCR6G$3^wtyw*O0@SHg<~pcmFT`q{F`S)rFH4Y>LTw1L$S~6H=W{B7Ry8e@E=?KV=L?X^+nVz!x{6@S9k`36-axy$=S%a@U8k&fB5sKJl;qdkN@lA>SGnLKWS*G-nm4aueXcW3@HnMsKJM>l)%zNY$JQsCcuN0*|8JaGVRXNuEcoz#LL%Zs|BC^e2-|S4%T9LjuG0KE^c;81Xw~bB@&W}9Nx+?-k1&K|))I}&5iv-&q~v%(v82DRZ_fm@1b#ziL2jv!r@yv6lc!-}9YcqNQPWyly38ZFimSUerO@<#)E9^r^t^l5)-Uz|vX8w=n)Il+wAEBypD@q!`SHbkgR06$Cy4Mm9DG!X-=;hht51-K2p9xvM^B7}E>I&B!_N>945qW(HbRLokNM_zRwh#z9pX9&v-U0Hh+aC#33d(8U5%312>j>s672N)<k7<T>5|ono|_C_6{mIQ;5kxzRi@tj-`Yi~G@*!M@5XLag;VCvxpQ=!2h|U|Q`wBNOtCZAHXW^@_I@F^_$Y1<CH7B2%g+v{J`Eg^>h&0bhk*KGeplryqj_F$DH{=IOZ6v%8Mx)$O#RCdJI+#%fHPGqDz&e+=-&h_OW0WbAZq$vODZ?Ly0quIbC)x47O7~FJoYb~kbcI-2R}ZvVGUBEmdZAIl4~sPL6OSmCBA;tEc7L<VtC5z!%nPy>-Z$-IbCZzSq3%~);SrHf!^%MMUW;ucq7BAsK?QA2b&rRH3@;E)*pyRaFOnUuIlN+hYjg)kSXZ?gN;$R{v!nyIZdQ5krpwjEtE^fS0=sw0p+;3wF!0osM;=L;`zFNghD2BAKC8`dn}p_1c&q&6w)TLKsF_pa;$l&SB^P>8NL|wW;N8|yjC<rgf1y)j0|3wl4!e|M8gNXwK@E>Wn%;c2C>CCA-jr?NX+fyAY8DV7%r$ki=?7Z6>nG}e6-!4vNuVRP1%N(pY8;_Z}Ce@><sR9ncS_K$2}bYUE2U|dob$vv(nNBiKy8LO?Jw)Vo*4XgWa$g;Wv0?Q`|%P>hcLCS2tUg8iU*F^K{`y05}mjy)e^?uFcK{$u)#N#}&(9S)P5ong0Q`Q4`5tw`&Ik3E@X#5}N5lha|wT6LHfPjF6dpBuK<_kNVtGcVBq{JBb4I(4qZ;krq=7XdYs)Ji?%OT>Ra_nax{-FPa2IZeXER!Fov^mbm`s*LS9RARg^J_Mi1wn@`r1z%lJjac6onjDbM~Fr^_8jN{`2SVItEFmx@5$#TI}n70sw98L)^{O~0W!ltvqVO8H4=q&l1b8tHg5ds~r(Kf0u<O;xnW2?y|34un}p1ylPq{+Tc71LGVsNpaTz3(bbiGLw_Arqq0?-7OQ^8(f0Kple<3qGa4Ap=+|YkH~Ps{rwURq3BWTSV-CpeGbU9rQdgK(hvqft94(siJMq{;EnDjQBJoV-Q`XY>Sj&S0UZ;Mj(!*=sOIgmlC;?9M!@U4N5<K{Q_>Vl=L5MjY5S15F|}OFw>H67pbR`LSRal*o9n$sm0{#Q!OH*X{?>eL9VuAygKphfSLG$l2U<W6JC;U>RhhhMghl!ADhocVzA}dtwP^*q1Zx_9RugC@+(20J01T1XvP|CsvsNi=pO)4z*wZ}n%Ccz?Tif2>4BEBOS40@f>ywX-ZX!sE(h4wTqkl9Foj<`P<Gfpfl`GTMho4+lWr&RfhtTQ8J^!#UYLp{>lnC_F(BY|a3i(@0q(*wAT1aWL)_o4izPj9nHg?v1`z{9tHj0Yx`qZ0fNR<7;uIK!@~{^2MyD8w^titT2$d-L;sQ~{Nc(}W(BA?BXPTpi9CxXj#7@!^1_9Rl%_XTNQ%2YBeC4bjHV8T=GPcVq<Fp&v9XxPzBGo$=xqq$!OTM6IFFsd6Z<>RDkzmlA94or)qBMCxi!!c5<i8B~*{eJ0FpOFn(Bn^kc*z>BMZhS+wz!e-=mhaC{|YdVQ~sikpsWyGI{lQ!HEqTfQpmat$2VpVxYJ1M;9HoOc6~jGo*wCvo(?e8awOrBkcuiWHF-d>iS`19?-PmGi@#l(u-MK*9?NvQ!5eV?w#O#&4UoZX=Jv-CRf9`{uK_b9#0x>5tOwKs1RC(_v+m0oti6EX^M~JR07940?fd&1fKGj|E>LA9BUJ#PcOY>T1f(WoAJ9EY2~Yiyk&lK109eA$ER~q#a#<p#bPpkmAe9WSXwI1+P}<0#;Z~9Z{bgC^kXh7C;iiL4Ou-l{>6C6PfkE&kiqdd^-(~8FQCG4c1)@)+{<R>PUQ3_SOmcynd$*ujt&?7{9V-jre0Ny`x*qAY)d<rL$Ck_`hi@>xBd6`daCgx`LcXn%g>1sxTuIc1S>WsC&6>M(8=f@9Sitylazt~VH^rp|03vO&kgwn$Q73Gwl+GB$0g5DkBuF*>z9nLTRYyoB)pZc_3Pe>R1K0GU|G$)q)^CU@$qC&OlmE(#y{y4dPDl53w+BCNu1~4iHrqpbvFki@98oUni#rzLjsp)*p`TI72ge~x?C0krJV5`h;StdgutG?BpJ;hflrf7lO38DgjBD5jI6CT<51({)RXEvlx`W}QVHUcl)`__Hq+6e<V}Wd^O1b>Wbf3jC<uinvRJ;`Sf#b`z_}SPZ1jGzDP)|d*Xz^k5$MsI(F-Dow=2=Bbvvmvi_nBQTsitgWyay(dHo(foYh=HQuLG*paIITmB}HCIs>pYl+-KN1Shxh5?)U*&yA!A>3-RX}KgOK-h2|E&*hV`9nfwdh=&Vjg%dsAi=(SN*B8vP>uM+=0rq>jFZX-qqUL@U4|DZ?reeLXCTif0ENlfaqg;Lm`H}kGuwg!C8Qr6WmNcuaX=K}{y09H(*Xs`6RNmy4jR_<r*{SF)&3o3gXihtz~sU9$5#ranQLnbL>tdj9)IRW9gT<=f)zH}%Zlho^-a*x!|2k?%T$Tlk=z-9l=10H{2rOtWP+`rl_3w^#oY0d;7iwBs1Gw~(2a7iF8tkc9MAE%wH`!TT{8C{<&dQbuX@k1GbGwF#bsG*@5Wp(I3k|wxisiGgG&V?TO)C`Yly?^N2|LZw8dQKcjAfrI;PAEP>YqaNW__SO0aFYqbw=?T&>bwjvg+0+J%_*#L%=WGCPnrwRs|i*7sC~~Q;m9YoB!?G7>8<<}(D9sp_l}k?8q~1imkg65XU~pu$^dX`ZcOwTdRtrO2}z1uu%3Yecq)Ueb|n+2@0fqXzP$zXNB7`414FgoA_M`9(()+~1ROcX;`_HSh2X_L&|XL~0JYlng&ZMjJ&WS03ByHfUi?!5n&nnKcfW%q-<tbX(=H9{M{b3RJ9yX^`X4_1mIX|*=dPa0zdxXETe}6|X2f$xw?={T2*vY~J6;39AszV0k6>w8!|8W*Ttqf(57m(ZWXh70@IsbJz?0@6XX)_)nw;GD020ilM}@nbqS251-A46_1b8{O?EaLkaCRLq{Km-qg*#l9VTEXpa2vz_XaMpAN*_sd-whp29{fFH*CsB2XX1rudoCm=n{p3CT$V8^4^b-rdtCt&MmYX6BoPH*7jdSLr+)PVzg2=wG9qHUv;Y9A#Q=n_$(XMML6g2TSVn|lQ3A=KN;rS%`tBym(#ps&W<lzu1ihGiHBHG_qX-SgM*=&KfW*Wl++~&<3-OcwSF*0n2FGXo`^8<#5o|K|0%lyP{bZ@nP6lV$RX1RHJDI!!T{g*pFP054_a*4Qc%9Ym7RB_n%WpYFCc(C&m?s!;k|u31Y!22A$*vhbcP?TuwucqE{E)+%8AwUMuO6>dE6j}&J?1^eW6@I}UZHhf2co>HJ7-u^vA4DCF#{7diNB(P%QFi|fCYVcXg$2wk+m^)8fsbpkDTPl!)@pUhK+OuP6jY|v}~Qc8FNO;qM<kz(+L1um5^WwJ2HrPfDmT+<+1?WfXf`%1zc=z!x9~U9_OeYi~!}H`&*L2B8b5O!(GN#+GyrU4hhX=3KoSpp(MY)(wbr-$eQ6k)sX)7yQ6mi+-sfHr_y_<&+~j6sj<@5%nW<J88-w7NrVyuT{O~P*aO|)p=^{O4qPgu?C=>RM__&V)5t3Iq?lcQ#@aUqjajtJjl`O$2klX}QnfTTMwyyllmeAl@QOMSy@<oaVrKF;?o$Q6Gk|Iil}!T9q)=!wj>3jIPgA{kjjW~#H}8K?T|%oE%MkVzqWJ7|k-fZ1fb|=xCH5x=z_Bv;uxtmBBW{a|d{SC|i&p;!!0}!>0<Wc`UiMPbpVyl_WpNcjlg@cyf_d&!7V-DGZ|md`sW)4YNOj$AH*O4YgKbIlIRX1dUCrhe&<X^4O`If;?WCb#Ry83J76>ko(tvZn?A2jk2Yme~Bq|d`&}N%+hLe#bfU}k4zNG>B1$x3T!4;D2eQc2>-mHax+$Ko8IVhKgr+y9~$mMhoK5nTb&n|=dk0rYM@rgkYkR-SMKAUP?O_XZf*~AfaWp5=NjR!Xu?XO7?DWqU}-A;KKK#<2Mhk;O*Tx;E}h|KA+G?<Y;Ak(+_1Mrz$_P8U+4eSd3H-ebv?{AUBTr1i^kh?in!2+w^5{$a(>YoFb7J&?X%*OlkwjDE{K0s)}Y^WmP>ZI`h0PZnk1%5oo3ckV^X~uQui-bZTPt={qwhKR@6Ou?pmx$wZu$VkdZHE+h>?i&Ng((V1#J&VbMrO!)Rw@c{tN~D-#{XRcFOdjQ5byvIrOgj}xd&0KP)FMaEZh_2`O@v&VWEuPIc><Vo!}(|=S*1oE@)vS{pY|vetO%-nm}b$7y^GFc7y`Aos3OT=Qh37{s92`c+f@%CEuAX8Y&FkTSue)w6U4b=Fk#7{P*J7MV;ylhS3Nhd})hzlKm|JJ{y0B4v2)&zTMWBHA&72+SKHiWr|S|(jhI?xJ@!AhRsaq(h$+~-M?qGw5R3*jaxgfca*2WjgsH!a3ZO)?rodal&&jopZXTr*NT_CzS84qqZpVB;5fupNdJl90z&)J(XwWMdVT7+C)m*74R_m!eis~y2k!OcaLb-FGxrr-7r4j=TJFH|xRxW(9YLd3cVQ`dsPeBVxZ-JSaJ?*+WIm1H1Hxc?wKC|Wf1&M&mQQbxHbRz&JUy;*H{5Jy!}X61Cp?=snv@mvWJEPt<WwLbZ7xGq79an1fSBU~LZl-Mtr7s(T`T#EZ#tGKC{1=}e{O(ChOCmZAOBm5dA}l9<hV%I$?dY$%7StEf3CyqoB5+%NKHHonW7Y+Cj7LonP_c%WH`q<Y!OJ_eb&isF5s{%-3&{hg4vi<H#Q@!{D~h5a=q4dK}fsSMZwl8VA#-Q%Lk2yJ5-rYDO6qrfTO=?H|zoL{KMWOUa#`#9UMeJ9RE0Jhpvw6?$QiiNZgFjyme|7o8V6$BFX&e%HM-&IrDA=9b@lpkwCQ`LWxu4Xb~_m`sfNfXlvrKfE3IhQ*A}Zls>v1op*TOc+<A+fdRm~Hp%z}KqR(3FMU|tZ)r<*8UwI{)@I$#Axt3|G@Vok_*KM>?EVM{z+r0ar^*n%zIR(fKbSpAaE~|borqXvN?BA@oBFkOFb4$=PvR@Sy2VL9;3FP0f9qEFfv+5s?QFIE?GO{oUb~$8ou_f83OW<*wCojmopk6GKV5#rv@>M6*EN~pACJf9If0D{b`T25ty0Q68xtjVR_WFXh)W^_0)tq@%CFMR+7kHho|`eMH0+|SRd>1o>e2iytNG6W*gLgzm+$X@v$ZTEo>FMxi=u3cqj);573(knKp!pwo^xY2uQ=_TryptiJOx&fZldxB`t%!wSL)aEn-~+d_;18-&%-498el-F5z#OI6B%qR!77Uah55Rs?VB^&0?_*cCx0{H@u=U4CpV0*`FR_)7nV`bE4v`!u5MP6>_6*CLM7Fwl*;~`l|O1J1Ae!h%FhN+!8{Hep-}JNS-kDA6ed#&m6!DHg(p;E-KXgn$=7ujvp7x2s6N!It#|wc{jIfs5_a-+#o;VOUksB6w9nkWX4Tz3^&M%aWIcc&gsL{el1buw!PvK(j)x=xNMlt2-^HY(j-yFpOA;bS43KTn*#gH~kE(PlJ5Zn!;TE7>fC6o;2PX`AiuGWL+6h{Q^V!<Ekthj-#jMB{)D(dZ=$3^H8w3P805-gC55N_2|9>YUBIVvm)1l%UXaH#dX#gRWX%8tn>~3>o5#$-Jnk6VC0)P(G=8%2Hf;ondx$ea7I1h~wn@-g+^LIO)gJxp-h3)bwq1Pal2^7UHi8cZT7-B>_g64TaQOTz=*Xiwiytx}16K103Fx6Fx{IWO<`L--#aTOt*^zAky7fs+V7(k3SBE6G9OBE4w3LyLG(bD<|9p$K}QtGUF89VL?5^C_Lzfe$=ec6w8`8uIOSB$WY1kvhA=t*C4D1~AB)H}7aSMfL`=mNz7{Y6AXVb*{}Sy*JfE}p}ao@)UW!{&jVsHhg=AXzhOn2=cv=<!!xV+i|>AirPM%!c+P1Q){)3F<tP2q6tgkbLxZf)pY1N#6++#wmMAt(pZ5BYch(xnWW$w1<s^+L!=}dMNGeXGUb49*Xm8=o!XCB^0KcxkF!guTXOF6H@R@9L5%X!sVUt$3G;ti0PiMe2{2vXgVqYVuXB=-Asu~0<VYgvF&tBAqy{S*O1A@WUgp)Lc$|54HQ*G0GvND6M-Wtm}>PZSPbD>LOg_#K@bW6J{mDYrDMof31T{~5e9;wsPgKr>M;^y0)#?H#9+udDl6(zctoP6Fh&t02_nQ0Mnp;`5D6uaAlf7k8eeR|Cf){r(q-DW(X*~<YJKZ(Ccgr|uTFcs%+I%omKKgHf?mu4k<6`-utyzExkwBw;E-xkCj@81YYS$+fq{~s1G!h1)2aw%K#4uZeU2h%H6R@k@?d!_Lv7qa=AgYkP!=q%RehUd&LOj>dBq)q)1SHGv4bU}a3_Tnl=n<)vqHmlmJ+p?c|(%DjGg2ny>$;4`L<FcsimmIJi#uO4JH39f~p^s=@Ha2M==&y3o72h)FGjtn>)!T1)`n^G@nF^+WO4}MOrx7YzyJcq~>oKhl63z0<Ft==r&$bovc$4TKI!;=?1r(AqF9OOerx0-%MmLos8fEAShW=X#<CVX2P~8s~v&ne|wPzRikikk3UANm}}&jK?C*mu*u(2kW7b3=+tWTrRr{6MFVRfpztT5MG6Sq`yW=*X@zDcrzGI8@ca`$Fh5^B%%Tj!gZKW#XuweerD(tMBKuWis}YuIQgINWn@7;VF6kTLyqf>5IiNO#QXkUJ(u)zLCTo3BzQrK2Vm4ihs&qvFp`>dNU>71;G2v{?1b_lqr4|YcsyxuvBTSgHPa!Wyj7_7=Dw^P{Fb+}qOPc0N6{@zO#zKjK&nQsQeCorPhb(z*jT<mXN8B_SVM^Culp+|RYP7%<(;}_tfmHrS=Y6h6wuhF6a%ZyFz0m4Z1}#eR<J`OoSWyVUPqySotPGO?YjbH&PFr}AB^;s(iSD12M$!&Ee^6EuiWJW(6%IHOVD&Y0wmv3K0w6C_XfkWs$I9M|ZsPK2R85Y+P<o3{6Z1VM{E{XoO*BG3<jY<506IGs5NAw~{fQ_oH8=zQrUC{;U>!jj(bY{jTk$C7d(Y_%P<&eApkiT64(@T}<dar<QYg;R7~9!1!FU2VeDfagB$&^W$(E(~fFEQz?MiaNDv=BY;)6JGqb0Ih8{|O22hhGd5j5>lqd<E38S2bigqMs7cWF4UJjR~DdSdxC2TJ!Se>_^zy>r)S+t98X-5eL<y=6yltfy+F2+Ao_BS20`AJs@HC)t?H_>(!AA*&Tof2z?NwSXqVr)LL!vYJmGLBnJfO;>7LRL4#kiQAuJEBJYM>YM*$nsixVlTTgcneX3x4j}gMQDnjj--1D2#MHy;Jq$HQcn8OX@N^%rAlVrlX5Z&;l9r0|4?%~E!Hq2CO}EPrxP%5N<210U!mIH@-+rw^8^>ydx#evklcH*j%o>w*F7nE;i30_0j<5{nZzVv;(N6qVbd*z`A{Vvyn-{kFAdlt(NkJiY1qKF5h}8%~M~;LNL$ph{f<&R{y1G&}h=3J@*K;*Ea!3o#kX2U(-1j&s^!<cOb_<l@EPHs-p@$lz1_f1eb4luZXLMgkP#%Wg8g!zd4u8%9%v#V}Bv#<D9;E%De!2Jz#m7GA0acfUpMQSq+OS0d6lIA*?j*lgtK>|`|K#C9kb<fz8Vd}?Dn}_dSTc?lDC0~e>z)^Yo7WafLOi3dL9$^eSsHS~OWc<6?9_9i*{Z>_s0EPZ6H$C3V5+#q8JNDOOMFlSU;xX=^@5TJ3RtR)M#1?21b9QnO#}VdRS+q!F@P1Yu0TJm%}?fq^`Emo{1^)kFP7Xbco7##EN<Kg_Paj)O{Y%P4}jqG<H@^9SvQ>5|5HdQDZ<wF;DSi*VCW$t8#qJ#BRCdUcHXq0@AQH$NvD3v&Pd0PhfG>zD<)4#hk>+ix`mYw^XN?+wjo}4o0bI=Wpeup0Awt_AfFnTQJJJy8*8kYsuz^(ws5a)#Um0R0bC&ff($4bP<aDr4IK|ZXU<q5220yq+5M3KLQ!RdAzQ8$sRcF-_nT=q5cyKa#ES=j)ZscRy&f+j=nVzkIl-!Ddm&&rBniECXaDT@?N{uOd*etB6MfJ3eIHl7iiH)4f|4H4$4VvSt3RO{Cw8J51UR`(%P@(-o72g*HJv?{uTI>E*U}1pM-vOlYl@5`Cs>bbocG<YpYBVu)%q=dtt}3LP^h6cqhStl2r)__q!=NDkaAWx!hk$YQyd5y<OGID5eY^_C`byD6e`0Qu0v4QZuMjk4YhME6n?%m@!|j1@B$m0RaT(@=YWv~*H+sf>NBS*B}Vb|)Vb$xzyR8bLQ%>HAPWsQ<iA-|YQhwVf9QXjnBVqi#{7jjA2B1q%Lv-$SV9?)XNP)f)h?=oUunq<UOf0)MJ1k18fh^ipTqhK@pGlWl`4MsPP{QmxuMd~s(o=V6}#m7%y9FIq{SiL;8C=1n)tmZ?KWvt&Ol@ksd~m2gT1HP8v(e}>SD%;<5}R#JX5*~zHC=W&d>KXk(8BW#-NDUX#3>SqY3H8Xp^h^)86YRMJbCj^0#fvqqdclrB8OmY_TvWV+&cs&&<$=>5gxQFh+nYka2Mu#g>X5T@_$p5pQRstBKKpmGb9WrOX`fixSz_7SAFz3^-KM2b47&5Kyc?zQVu9Sns&y4r=<7m3@9^_Pq9E85u&JnTSM8`01nSuRZ$s;chCZzht4{TVp>?@`4q55NVcTNUQ!Q8*FeRuY6^d3w`J>sNbK=bb5A^b;-r7CXG+`GEi&~YBQ`vymg(zegrCrQOT9-^tzm(0*I=>w6=A<rL2Z;f%<H!{G&LM8=JBMrk4mJ6tiyZhC)GRH9DK(?gQRir*0X~FGu&|??jVsk_1XMrt<SxBF|amXe0f1%pIax4K>S2uFL+`CgBX3=W?{yLh&)i53h#eKQ}MyYIW>!mjQdA45<&w;Xf8@2*>lWY2s&d7n7?&SJ&#1I>ZDO3ywu}*6sU$63hSHHdJ4)HY!=tV&_uV@DH)>8rARTylVHAq1M+zg3f4Gp^aTbRVLRTpO~A<!w#x<C|XADfKj$VAh!AIYslt~NGabBh~1$B=bwOua)AWxZv>7P_GIy|FRfHh%sk2BtBTM3Jsdz3P_!ROfd$?2+3u3|xaas2DO~5vT8kKrD*Ra&ZVa-6>w2aTou1PhTUnF$+%Px)g)@B>h1B)?osvx{;P7!YY>1EpHt@cR?94lHLiL+zc}+fV%aLJUL3tc2@uPOK@a!xW4y`Q~4zs%-wsiv{4A9s1j*E<t5<U9FJ@UBw(1tV+4nh{&#^XQ3l0YtIa9t<}wrYPRvHwoBJxLIXNVM&%{74jke_GF>mYH(sLnhAm+cgjL9sr_CBN=dc15AeGLB&AP>Tpcay=iCCRwQcj|H})tR{1?K@MQ0<cE6+nN5s~mn7UPJX>}A;spMeh;`rz8p)WE!_Uwl=5@ExC`rzw+=q{lm1cHRor$OI?>+Xix{?X!w8(6kst9cf-78;-~HX;`Kxx@9C`rJB|?}&eC-JSC`!t9;D*esoHM|aS5QE`D$xRJh_1Ja0OPg4w0L`X(RM3RgaB(;VEHMc-;lAU*V6xmNf90=?stzK3Yqn#K(hAm=$kHYi_mHEY*8d%1fqJtlhG?@+SY^UBpwCLt-G6`Z}kvmSXUmhgH$K3n@?i;SQNXy_#6PHrkdu%{t#H7G%PkjI~JmAKQIlCF?xu^!C0<)+$UoObV0sg;Xsr;T`HHqe@)kET37r~rGIx`F}EhwPGqv}Fn`Rp(>F{hSUzh3n6Z?Fb+mfQ?-hwq+xaTf^;WAxlo|GvK#b?rL$Mn$wQ^JT5S3Lq)+DjgnC3qb77hlLY>#ocwC{tXAL>Tq*%9{7#!BHJ3ty0OtOWpRLli}+lowbW?)9+<lvV@zotG&UZ1XF-hDZ>hO62=(Fy2)5t>c>W$JnkGwmsTlLX{lzr+<u|*q>d~){*TCdqCt|K|&c9`m-v}6xQ=rhgn7dh$K9{6^4#D-C_qeal8+$s84E7?Xfo=#QleOB9Qt@cF$|m<J!MbHmJ>8i+;5hJvY$WC;fs@T<c`km?HzA^#@`>7PzQ^hHfZhJhyp}DSbO{L043CdV8@e_-ki1>UP+W~Hhdxh<KhMLN(ZVFC*;<;n%zD1#5UF7k=AGDZ7+gHDy4Ca+L<o$)OK|saj7V&&D8+m)!b^o<!0FMTfTduP8A~G*SQNdt)U!eYeUz*e<x5zB-UsdsRWfWD+@fX;h6G6o_RhsVulhU;)*9=AR%uj!_zcRd4;K;)qDO$HJZMvpF?7C5UG&-irKGg{D6(80+05b&x(x+)3U?Xm4r!Qiy}sei6ztk?T{V+E{7Izy7pu8Q<lQt<3v5<HeO8(%-a*ES0Qy|UjDikCsT$;A3|(w;aBygmo}wONFqV*7hPevqlY0P`Q{ozS=!wzdc}S1qmYSEsi=Z;q76^hrUX#HD&P?tx=ff0zKIY`G#47C!&(6q^j6TyL<GpW{$8!(?T6I64j(9+LRy2(p>4lDPUh(<ZU?l`QvSVNDT~2w&;S|77F5#=TwnD-jA|LUpA*Ym*^?&hOTPF5mR!sUiF(XW(j|G22HjKZ-LnKY{>7;7}IwM%@+ut@l-xt`1=zVHJ6nOx)vWp}DcXJg$r%4%e-x!PK;h;f)8oHyqA|fJ6+_bin!TSG4rB?`r0C@m^02|?^!`wAa6S8oiP-i{)TxfbND7By>3J6H*Fo1@^<a^#6wtN2eL`QXwQ7X{Zm^4!Ck!=8S&Lu-jWU6>BzjS_Aem*utCdc^xtcsfv^HsoLu3}=CJF_kY|6JzQbES64tab^oxKtLSW@^-q{+*5;CyMuRcu=Ae)@bRVIAtQA3<JpR2oFR{n`!BK)?yILc&pkCmu@zvXF~A5e#Cz6u8YpO9fE7-jSiBHwU8l;dv`6R8^O1;LsqA*sEghG+q$N4LF_WpWE)53d_;a#r@RgyAI0VO>tp6iPjBYv*bEt!;qui@*1dQc3S*`(T?{xJ4(nH4Hp~Hvs-3Rwlw!}DvS1aVgigX<kZU%hFAe0dHMNmh*E=ynXVHwhWncAG1q6{vmn3x>bsv8wze<L)*Nj;k5r5x3d=vJr+mcVPS)DIGbNg>&%J8`=V?Dy2+uq#g)ki`aFyF**kg#x&5K)owFd^}<G*BQ(YjJJ@_z2uLX$7CFeOgturir6PB?T2!wN16MC8li%x;?a!HX6>#>6X_sXLR*o&8#>AszNy^qYBC{wlZesugm;BLsfrg-L)dj3R96p2~d$V{B0zz8IcLZ39wj;Ih#@Dy!A{n(aH?4sy>JXgXOFGYLh@fSSG_L=p$N5F<eOVxz@LY23GT03o6Ofg+i!f8r#yO0~2x(925^q#BrfakTL|rn0w<Ovf^x%CW(ln8HETkiXc*?L_|cBB<aDGfh;t!NVz;SaE`BJHO1ISS&R~lQa7({>oNu)Z5IBA(?MMGBVfBlR@e~=f>T*nw*U~S4*)(L@S_4afR-pzAaG4pS$G_}>HvxJ@!z#JbXioY`__Ll_f>RlNBW%#)v!Z@heqs^-KKa^1iErjXv0wQBi5E`$<E<eS^=@Wv{hy{K_J@=+d>}#Y4=VlAi5-E0HL(cD32zeRCfOEjHwIvB0@~g1Hyw8utnjz;Fg8u9G#Q1w=?!`j$SlH-GAi_%wI^p)_+S!id98X5y(Lw#~5%MODci!eK5M;5uA1f8<}(wHV;(EQp9t`CG#7FmeHdguomPF<^UsN)ChYMorzuU95buBn9HFyhM9Wx)_aiM)$M&P1GA<9cpO;R04ktP59E?U=8$5f{s3n=+V6SrDdO+m!fL8zHZ}=UaWQoR0m~6<toR*s<W`$b5=<B8x7q67n7)#hM4t;o%Df}%SVg3&w~Unlu6sEYs(P#X8^0Ex>f!?Mb?GWhjO|uhkh%8V9~t>eMN1+Y0dX7y{=^QA7^Bq;{cW9g|N7rgi;{Xa&YmOPt$}Vi?)7*E3!1rs&N)!uf|bjqXJ{x=nJ{k}OCO~wcCdoF(Da;yo}C^V_{V|YIs16(noYmyrFWw$G%b0dnM7&9C~bd4-7XDq1Nt)O4{OOX4POkop1_Uqhx5<|l{1b}ap0LZ_PQqH*s{<p4&R)uY`D}AK_}i$i$6j*OwJsIn=w$PH9t^V*NzX$A_}Lk=<d@9vd02D?`ibIvU^~m;nYt`2P)HwoD|e<*5@RDB5%#i>=HYm-AW5F6{6xhqVH}0k~j^NF1eGCfOWA0L)S}EGO|3LJUUn!DT(<a7QDg|rzo{{R}59H`?D?31u|T%*p>#E#M2;kPxbtIb>g6hDe8WjmL{bUVk$X%azjlAduRK7xXe>@;W75~E=W~p=o!AC&){y4Poz2K{@=rwla+bs;^TwAUMy}5`dsLPWS)tEzw&A%9CxQf*=V0QFl5oROjQ6P7=V-;vhF_!28T(tyB0j?+!+P^oiELZ1)y1F$6P+%O4~7L%E6Cx?)!z$GbrPHHx|4{b?c0qj8D1aQDTDx;Fz#vx~9&f;BEvzr-)#YApJt#4E6h}XTk^oR%izpGFeo?mT~2l^NYM!5^QJe{Px`MO#sgC#zqS3x3UGnM)5uDvO4<as1qXV6U7Cuu-dywcnniu>NPaHUQcwHc3j-&V^5iUy-x1w1ni5RnU$$FWKrM;N%-+yjxV(=$^IK>nnpR@=YibX5hWnoBJFhBRr>4M$Z;2XJP})0)^r!Xoj7kJ{Ay{g#<H)JZ$men!YO%k+48g%0H@Kt8LBN4iU~JUf$(5fbQ7mfl&mOh$lkAHD>&L!vn^@YO%$@$Q+`waY)XZ~Q2uFvL`pnyGxOk*2dnB|pJ1S4h;N3r%AveO-*b*z{Mk;4KUttM;8C6D?u9zsU-)d?b1Q?&y=9fwl`OO^rd_i!Iu4s~AwD%!>JKE9?>Shigy?HG>blxvF$K;nO3>3LC<^!{I&HL@Hf4c{isKK}IisEzx49=4Wk5XKQ*}dwM02L8C$D!MoyH);D+%G79fC8|IJtp9kziZBxSsQhD?V+mv#sY0gAzxspJ^*GVz~KHh2R_d+ME$m{it@(#x@59v8t$rR_Ul`P<aVA0!^~7Xc$aY*Jq~($|_5fh`@~+&nWaT8^3?+fm(azb-T+uRxMk_a-gH||DcnRWZr|HMc@+zZAxZUxuC3IQ*)MTmDp>Y@KF%DCeALUlZzS7jTsf#C2CLpnbZ?y7>n*k8g2svltlP_qQK(}u`;yAULqIzJG9lth-DQKpM*{#%_lG}c~&R(VUz7wLanj*O|$Lof97QAZ`eZAwRxOLhWjODVrh$tnNrz$zBLI01}6t`@vkmgNG7d5Zpr~+cGBz*qf=;18a_5P+aO)nNAS0YzX<#X%O^Xh?ehi`HiL@JVXGXl3p7O;PW6U$U{vTV_WcvT0pP>_EL0Q5f)Q{UkX1~|hw#+onxM>t&3Nzw2+?<51-cWOsl66%HKOKC62?+%m$V&CqzP?Gz4<j1m%)@=6PS|g8qHh8hT~B{a<q^?{U3}^p(L+o`H{o=IFOA+Vj|1tbe?=+xH4y@X#Y+cXMr|p*vM@jM*~R?3arc)pq82on4QGn@zLu$t<;}cc{B!-e!yVP%_Lh8icU_ML51|;fY(?{r*k~p@Fc63OrSldOMQP5o67=3{yh$EZ~Jk+45$siEifL$`1F2%Fq5~5R5pQn*<XV(;3!g{@8!oF_gmTbh!&xFPT|F75%N#VYr$=~V$w%$JMG`7EMJCi0kVeslmgrkgQ{PsoGWF+&M0;C^5NIw<FGnA!}Xp44v@ctokH5;ew*j|)VBjOexJwrSjIMZk(=Juf0{C?iP7-_IhcCI7J;42uM|9ZAuT~dKbsyR149Sfs)1&ecSO}xN3>E@e4!9ZGi5iE25^L6TC%+`qGi`*!KM$&B=BAVO^Z5~;1oGD>gn1C{p@zy!z|P<ZivFOlfF<aZJVYIa=Klyb}LY5fa|V0gg*vDwu2Ljm2U`Jq#VhVkkSVFl$d4PSvSof_5I_`lMvdv={~^yq#Hd)RtqiMuVnn;)b#F=VK3%Jt_s5$kB=91F==O8ik#-xzL#Jz#zF6gWP`O{wPP9r!u$}Dr~-IIv~9_mc~OFNYp+E0KfS0S%!IiDiWjdI`F2EsLOwP@x*)MTWI#N=I|ydS@MG66Q}eiYvyMP9EXsdx|3kr|q2@NJ6b4zc5Wwm4)ub=Wi^E;e?Sy6piqD^$20NU)5O|6q&C=J4d<%knH#Rio3yj#PI+NK%JG4Q`%!YHxb{R|9@!s8Fx2F%l)$DOx63#4#6p*+pLs*251laYkvf^RjgvAcx%FW7PJ1=sbCB`VPl$T%fOnzn!2oR;#mXbb;P(|V#ro|yLY%I#v>z{?9T8#)Z<k@1|y*_g%$~#c+4Ak_y;42`!ql3(p5)7(;!~(oE@L}H2diZNoI-a@Rdb5_*<i>we!dT)AkV*bB>ZF=fvBPc+_!4vdeGXcJtmjXr`bV^(#L`XgNuLne9p<$>v<~w{vKJ(8y5hIqK@6j84b>iS_Y+}4dP_UXz?T$6hTYigpDi0i<DJ2%pGN$up}6ZyV-?(50}lg>!{@y^5S#!L>riw4Idm{rQeM(x^GWbV4OtVxF$akOkU`!V*R0D<Ut}VzTbc;R6ILW8X#$Hzcg5-fhsm|sz+PFHngJb1*$||I`HChp$_t0SKoLOO_|U6*7GltPO#EUCREqlCwtXO)P-g$v@TA3Mhg`u%6HbUk#|QTja@*w|bm^2s=@>gRa<G#T-KI|iU4z)`mKk1UFGh>4zy+-q7>1i$4WUjGgfn65-ug*tn+o1R<hZ3fZqT@e52?~KWSlEtT;yUqW~#_+M6YF7p~K!$u7v7yI(evPJnl7Bf_g(lZ!i#0r%X49P8o#q2M#M;Qob$5f_F6#0Pc_@3b@2kbFvj^=d{a*;luQsLULH%jT{TFH%GPcN8|nHq5O0yMqRf>0rvW<%=}y2Sc`tYF_~c%u*uqVF(E?EtCvx4%5Vz7aHEMit4KTfGm4xEcJN_b3WWD4@KHj0+M~ujKK=+nDy6INgfbUgquo-$4$KY)Y~4K-;j_1fj08msqd3EkVb1<-R|ZrsC#q%8zn_OXRHQHmoMYzz?6`ZF0j*yYwJw+GopqAROEM3lC@@Nh(Ll<(6#?Xj4iCitX8o6aLRuh?^j8)@mE~W09<@BHFS1oCU8N+762&3SY|Es5yVJ!}*juVAx^RJf(V;V`zRB&rsctHwBj72Us?Hk;E4VU>Wz>qYuA;R4zX1gVi)|fam3M?!Ybcsx!OJE(>{4~AzeYqoZP#0VpZ>x3mEQzx`DA|gwVgyEW6FPv2}}v{H`2V>#n&6QLlg`b6py1?A1o2jG&JEf(w&pwIO9+nyz9pcGZh0hb9a<7ky%&*WEW2{9>zB7Cbloh7D@BTFW01~x}HQ)=IJm7tq93(?zFQT&rukTq|gk6`q4F2>j<_$w(Q^!YP+>EnE^W9k^;vhJc`T&Y!tgbAaRR8e95u}YzpXCMC$zlFB0ApPi0nMIi3tGt6BQ>sT09heL4g3R3iAn5f_IW==`~fRdNyLjOfE<1z?#3)*{7?hcF8l^0Nl*%Llo<AMUx57N<=#CIs988i|}3Ezq#Y4FJUqeWHG9=!d;3p-As@Fjt)oy9p?`EUoOFk}M^}x=U#Xxf%}O_X2MLk^zPR6iP-0@9xIS;w(<WPBP&QRJGVp*orf@VoY?71c3^Q2MG*FFvSOICiaF11tOq?0ZMg4r0k^!s7l7U*w3EBV>=}Xv>^Zmi3+E31!?EC!}{ZgW$q2eR8cE`{^u@2_b^}`8RLuE>3gT(9HU3@pF0!>qk{5LfAm1A*VXmF=nCMmj00A)=dcc=+1KJZs@4OwCU8&Vs0s*MVT_>9xzyo{_VWHdA%rqUrjsX(v^oCslpQ_!-h+q&2OPdABl!<b_c`O!k97Leel&9V^J$D;luvfl-xJO_rG&D*)t1m0|5?KK{reI82u|4ZUz8c>9-mVL5EKgBx#i3F|K_9b@Zq1wcJcjtoDoNtvl}sb*s{N)c8-tw{EniB{-6SlKmXg`?5B}ONxk2r-7|`$M>(ma5l#plLced`{a=)kqf$mM{)ANWM&mGg@6q=WCOkaE_|fd{*^$ag0D{HV!x_2TOzz?xd>93@c|wj8xvp$lOI1w~R?F^`NhFW8Y{I6eW!$jmjV-u?OHgKFS!`9SsveVMk}T@hYl>V<CfTI5f2c41c1@P)gvwA(T^PWr8|Fg~L~%?wIJm+gaWGF1iKEbo*E%PW(+}#VaA3-YHzO@a<KU`R9G!t`maR4Yx-2}?u8Rf@jjC}~h8&`xz(^DTI@nuAC@3f_kgG4AxJsBEdY7CfWAO#LvW&0Ff~*X$C0Q+!sidl9;Fk5W_^K*~SPsUj2B21lBoRo4sbWb_X)nyh7^h<65CpSn=1q4%8=h1=HWXI?72FP11GG*=Ow3pdD2RAKFSfcT<|dN}wPCR#-IFy;zJ$@RjOeaw2N$2~IA9KV*%3_u_FLA{G(dEO+PEOd!-axz7)QXyuKe(D9e_Ob>O`C&Z|ujl7sY=dr^?u#7+uSEP{Y)-^|8*XRnwLRXTc9KTs0c|&cfX5QCD%rIT@@2M?!%E3nChHR0{y&<DJ}f07pn9d%=Rk8p9wM_Mon0rzn-;tfMNNN3mWU9F?+IYKIIN`c-V=c5<A=;#3oDVq!Pgxz^^+%@6W^z?MZW$w+3gK*wO5#_e%5tZO|s{azHQO}%o<j;hgIR1F6QevDjx_sdPi9<*JTN`#b5eE}iLs;OMmhg!GsTdAq9)FG0gWO%o^v#e$Mq4sACODKFnSj{YqJ!I)H4`wlSp9?P|m7>C1sd#j4N-G9~%*JE_$u4?Rc{}QFQWP7sj|XMogYHQX;+<?uN&VW3NLI@@ccB!*(YQ;yOwj#n614C&>w&017DOjrN!%e{?%Wp+6Q&+rH+@-Fr6|hU{s?&}Nrn7!4+(s(b+fsu%jc^7zO5r$&9n^VTqsPb5ClP-b~TLkW{iuWj4dh?wZaa>%iq{1cp)r1NhY2Ty=R$cpvK&UO%so5Sqo8FCOoTIt&MT*h_DeNFfTMeLc6#c)T|1Lby~}&3EEmEDi<zPs37eGpJhS#9ufd5BrvzGL4vs{2m*o&6`C0WBiQh!<2}=|Nv2^F$Fe#XnrbsqAkDc{Pm3%Cu})@rY+%qp3MGQQ7%`^bs~E>!Aa6sKX<Fl}Vj58Wmn<4jrtx4k`VJ80o*$8s&6<R5)aA$X(5V(i^i1mRsgI0|M@H?aJ0TWA?B!y!iFP-foNXL58u`;swMx`4jw3mVrsKsjZ%1t(yN&QkkVe*N-XJte5KVf2ec2lH$aMVdUrr^HS>{KXIwYZU;|4u^PGrh~bW`4buTja^j7yb~rDEigu3EV;6*(o@8C|RFZ2r8<@bUXJlHN-hY1o_xdO&F*guuEH$7x5{sH#P2+jKKJ_sH_4_wao8>Sl5!Q5D1=I@(@?)E{W$JJMc|`*BCndA|21wL{*hDP`-2-mVJ?^`j6j^_Ei8t3mkuqnoz(xI2~`Q&n%jKdz>sYFBlMES;OPPlq0!lH0p>GE?uW^^oO}v+bS|;>RX>G(bQbIR2>|7e}7wnryH_S9j#eyB@?HoAMQv2dFeSnK}~y(?9?mA`prr5^+2rPBI`(^F7o-h!oDu#YtjfG#Q~3BpFJKVT3?H1O~zY0RZ8^1-k_Z9_4*iuRcv#3=^BI8K6c><Bi^Z7MQa?0S+z2*@0N<y<3nTMnHf(`_ayzfGKDRU;H(tQ79fpVYx+bdHXC<C`^Kv>nu?}CpliydWak^Tt?**_nmS?0-X3D-*Dr4jPyx0N0A@dX+Nq81wY?<_?6IY*u@==FEEMN{E?c^`2eY@fzY2?ms_FuT1qO!Z|o>6ucSaD>>nF$dsnCclQ2NA><tGu%llW(y>~{h=U+((m9eu(H@+Z&=mk;DJEBM$-lxh4{Uq9L<#w@64;?rX1YbvTucQ%&Sap~;Mz64PRhwz|x`o4ov)USI=6R2iGjG>wmSfA_&xfk!0s&+(5*=Tw_u@bWusfq3-dR4%(3K1|suLIWsGaYRo$%dR2iXuw(mGB-LCbJAu1ip4IrrhJt_eU6@lz{~I*c3P@+B5ZzF^K^-WU@fkotU%feAU6jCHQCv|{4qNgdV$dm{QU7Qdlt4_J*GbC0uz5B5+z>?S5Y|JtQu8`PxMosAdYJt}3E&X*uBYZjUO$6w&QW=x2(rfNUJ!!nddp0db4*FeGnSM5UwKAJ_iVN!-@;+jHiMP!FlR`w4zAto7pBTkkN(+F*Xv5D}lFL8}x*D2085+*(ups3>L8=E!$wMwS~IP-=8I%8ZxN9v-FJnz@Y4t)fh!h&rcMq^Xf4hImZVfcd@-sfny<C$8uFz~3JmQdhQye=auh=;#0{1$R}=Zf((&Zxs``dic?r7eS^4procsPf)8Ly?=Qq)UO!kQuVj)1hJsPU=t)5Rp1e6Q>JFnhraH#-bo#Iin8sN9ypSWYQ}b0BPzidhxX7;y+{9;aU>G4xV~Rd>u~6PKRL@*5Mg>9XiUT=<ce3ByB^*u=z6_f*4QZviHf_lv2$Y81(IG5e<~M9aem)`%2saak$ylUt*@)GsZ5#-9K}f3)z^A(;&Y}AfYJKddslgb|!($a(&b1@;W`3_&eqm1?@q1kW7@pFGe&H9Lgn<rDac^Gl+$e4!M?f3V-LZ1lw+pUPj$*9HCc5icrMS(Uom3tV;ldV6CxBy9i<Dbr<8l&I17_<Mt(Cr58?Cm`t9^ASQ~UXebLwB8gZ#%*Yw{lKq^oA{7)JSc2&RVO(yv(4~VgCEzEkmmUCWIR``O#&uy50UIJQx>H`pIThFKP}#hqj-hNjZ584Z_y;3$0uCA9Vdwz?p}}MdT^csP!>stVu%o~DoLzYE5C^_Ha9zvDf`l{H)0nLX5J+PX8)O$j5)%tLPg?xv91BOWTCDj6Pl3>js1EM$ttjOa6C?t2+=!shX5#>XvZHpP6XadVge9uJ$6+uQcz`Gwg0w2F6{O~2+`_~w<`zg=(>w$6@h-<PEb&Mq);ahyZfrZYB&9OPhf^;fKFqb{Pi$Nt%#+m)wC*^+;Q3qs**kFzd}!^TtWLP%D0`&j_-|Wb5F_mv9kzssWT#!S4GP#T+bc)2WLjfb9Z5#kAOHc22^RZf;&XW0CIjZ^rfEksN2VwpGhShAlRl9G_3vY*w)>QS2~gxz(vuu&CwZrYFKbCO<z)mrCWXon!bMg<)%Q_a+bqB^fkE1H2c@#OhqhRV>S0xQR2$Dr`%}K78j+RUp+InBb6?Zo2iuOa2+`LpWkz{J)fp)zyKt$Ol3ikOI^FVO{0u3X0F%EBRAQ?zL&M!G@0pq&Yf6@Ewj=9w!J)3qT=3X>vfXOQb%xpkivPi?2?@`xq9%L?^Q{JB+M+YU_*bSdH2CR#95N;(_-}wJKAl*qV}IcRnps+WB(31zHxaXcP>~eD(Ubs#l304uPrEGKdixCIvgF8=#5jub5ioE%06Ug!DE{^PJH}XsbP5SvQxr!_yvwSo*4;1RYG;fQDzMat5P}pL6_1NJURuf8AArFsUg>-5St%`pleIYe*tu+iT77<Yt;xvvY6MO?gr@m3k|8w1(x?~7+;kY&%1Z`E-Yg*;?~>)=xI<xV&{HoGefNcp!>>jM&ku6=3guPurG+JM_39_h-_oRS4%W;)k>no(^ANj4r3ex<gVC+xp3x-qXc0gOqQ)>rc_u6jkK(pI5U;NE5&z}QJ86+}3o&_F(Y@|q*IB#|Rx4y$kFozIVps6#JSr7L2Y~HH>hrk%e%MJ4SqYCMPt?;A*(LaA&9i?%0jZ_K9LjH7a?(K#zm~u0!=?9o;7dg7jty;!-jd1i*GcFSCn7;dSO2I%ErKke7UA4qGH6<ejQT+OTqVjiiI48v7*@%fO_jz>z-R#CV?Huge_j*FN$$8$?K3;>2Z3H1OWiwXZk$AAzF;_#Z(555@v_j+%M}F1<67Ojuf34-=f?VXJW<rxe66U_jx0=HkvA#lIV-fz9>F;XcRtL12Dyov0x?e;%u}i;zDNUU<$yxbA7y@-h~B-{l>UhSm?|b?xcX;j&OXeCP$6`L*wppf)}RgH;&O6nX40sKL;{Y(A}+^cK*@@yxs*iRnvmvXzc2)Yk&;4w)leE9vwoNtU1In{^$qY{3MQGl2!&VOtzds}zzKEB&qv*rF1cv51t}wWSKo?}oz>B0LvGB!VxxF`-^o5?qkvs{H+EoWm_(}%_m(><e8~$@wGxvtQs(^fcYb60k5JU6l;#ZCO9weU`)ldA87Ir7YwQeR_>$UXbqI!`AiERC<$y6Ch0W1Q@LW067xw}RxWybHf|brE7|mx1_!%VYX<A3se%<?0n8_*mmt^xMoAvT7F^AR;wPG2$534$T1tget7US`TFkEcHyT1pHULaLG8EzfCB0v=354mB}7Mo{{I%+%wLdqH-K*C?xwt@;@I)O`B5_ix%w)r1Z5Z+{YDOE22zbazF<ul`}^i0(HWfs@+*HMRC2M`z3)ThM`aQ8xk6`~))ag7qRz9lu>;AIaLW_yFt9RR}Cwivo*#5~?;0Yi$7f>mA(D!I5C%e_NxByRv*QX>$AOLwUo2lUlz(kDOBnZG2;HC&6kK=Dch*Jg)Zl2mD)I;hZTxv0P9P?YP&FxM+wphBJ78q&p^n&zQuDYjzJHJks^Oxw%ADh?OH^W0*L-i3r`!316Gtr+&OXdk*FNL%C11Y~v~npIE+MP65L791o-B?HM|ILv$+(q74I3MMIoD7<XHgCPELrWjx;R3?0iEIaJZ_`q-=UL5y(lBG?3Ei2Bwi&X?LQ?s=tUUI7z4BjP30ZTGDx4EG0kX{><O3d4M8hQpAR$^u3;(0D>n*;?X@0SA9@pD4K%$*Ylcv&W`CcM_+{S7+t*fOCDgesAdq3BOvnVbpKcWE*2TwXxS_bgGCFXTsbZ0lj8{z~&otB3o!B$gX?TBJaG!$Vzq*N_k1oVRc@ARCW;5)k2Y^)XBYrTeha^M|cwIp=yhI+C>9XDcE14YINyoM9X#pQDkMk@Ci)0cC@WcOb43zx9}Y@JA0~;{kiv;<pL~Hu>UpgN7nUB~9|^=%oSOhI5DJa~4BS)3(Oyc9?G~|FzE*@7ZV7vL0OY+MESZ3q4jW6mB*PywDU;;RJkiKo+J~^IQi$j*gSozA^c?C70^$sspIOTQPYjXo#94-aF^CPvp0#9LT!GFXMVEb)D}dV(;jKTks(96);Wb*mA<Ku{!4N!WjhROaZ;}<jRyx%%_MZO9XUC@Zyvh)Vg+ZJ-f-q3>K%7<+e)*P8CNF6t%enbDQp>y7SH9_e^c%AFPl574>07&gf7cb=qZedUy9H5s(5{iBBku6c1T{a!P+O^7AQOg>_gyFs?U3eLBj@LmiLz#!xGwgfKw*bZq=3FLRDY`<ME&zvM@-KRw-}5PV|9Cvg;Lzhw3u@&iH!pRqex7vg0fJ%N8h>tE1bgdw#69{A}n{uvv|uFw4N0(L!`Y~M5FiMQ;6H=g<xLoO%H{z~?$_Q5egEUud=;@FB}Ok9fK$l6Ya^fb`)!KESci$?<V+N8cTZU$*f?&Ti9W7T^trucf6%<Mvdgsb#SGmOcHZ%UH$#_>s3Ok<E%t1OTGDTQOQ*n47K|0yFz{*(<97N-{7RM4NGPK49_>@G9FLTiO?G?P_X;%Zcvyhm7O6TKpB*>5Pmcf*m$QvS}`_1uH-{k;<)2E`JL3q5>-ZY1zumLQa&>64NPB6}k25@Q1B7W;~#W;~@O2-Y{8is}2LbU^?*-MAQ|jb+@S(lF#xx6aBsF1Lp;3SZVt@l4zk>bx=XoU4~6Qj(pjtiNA=JLv*vHl$_KL^s=|O7~-FSM=o7%PFRQ()*auTf-$;=C>i%qce_)r4_eD*}e!;R0h&72FK`3Y-Yp>5|>K<15)+OU8%OyHS2K6v(%c+hP5*EpAlVH8T`4pcNIl<y9&X8ERBmhcJ_NbFOB5ViH~GiggiE!(&2PNw&8e$B;P0;o~djRI1`|=J?w}iZ)QzMbJtwFj`Luk16_C!Ie4srbcl%50W~;ZTSct57HjL_aE_D~c$p#XDS;(XaEMoW@i9zLE(7BZvCnfS_?$pkC36>PpP(>vrmYv_Px)Yibe9^eA!TU6<tlC{N5ZP{+6d8uxjqc4f&JDlrL&{lc4Si1a}H3OW$p_MX9~9<U5!Kt0`0m$Vr&7^uAjv#YH@CVFuW`nK6W4UO{_gub2vy%3jmUykFiip9YJD^7Z#QK&!VrQQ2u-WyOf<q{=#ET;%aa8TNKMc7Emcskc-U^%X){^FSdA@VpgF|T>Lb?pXF3ETDU&M4oZ0gYxU?WK&Qs=Tc}1P9D!(%L@+aB4TlIvTN}A5(ng4e#vUwTO^&~~Y~Io*=U9uad&^4Qf;&b9<Csu2yo8SQEw_<PE2l0Ui5ImBZ<nqh?ZL}lTM%y>XdDdl=qMe5Th@{LTH{?UNNR)A!p=e#iaO4_HfwrN<0bEaO5i=e-TDTnZ-CN>$aHg9KTJM*R7EW#k=mSuxVwk?vFsrk)2E+%a}%4gkXmV;_`Yz7C7Cw*_vxVoog+q<0uhmUM2n9J#u|*n(u5rFKi<lF;hem#4BCmWL+UB9B_N*aMr~7Y5;18=WdM!@(YmpkOAz#F_*0CDqJIKPCu9(==c;KWpk_Xy6;g`#;*%9G|2<VIis6}3H_C5cd^uuC#f$>St^9z;g#X)RNh(|iAn8B+TJoanGCtCxsMK&vctE3*`_Eg@@Bp~wpr9E_pz9C+*uT&@O}4-h)IJ4F(X@2iMOo$F95|-9RcRi)Y;qj-5x9xF!EG__S7<s>oyQ9#P$5$=yP@_Q>jyzNBHh2bdzAwz9<N;X`u6-zl`oxg3n&a+k8_4}*qj~G1Jr3UL~x`DJ`pu?`R#qy(N89R5iGXJFjjCQ>wId6kOHMDT%Mw5Y*aDIB#lzwpvo9vQ^GB?uPbD-Tk-zN`m>6Vy_=uHTs0~Xb~83$#%?7+c8NTCeCz$7(d^d|$INptMD9W4<E|R$eKWBVEIV8~s3<14WiL1opk}bNLm%-4K;M<PgqvyQXl!u%HOJ){9=ELM%Fh_?=;_iD61_OXuHRj9Iu^Z)E09yj_L2-a5&jrCkqzt|8#rZkN-FWoHpB!B4#|LJ)tn{pf|OL$3ri;8fkgkAIv=^@#)Eh#BAtz7A+wcdmmVomNL~*d4B|Tc<(E@#TR`{HzP8L>0Ir30)80}(MsT<8nBf3oJdsQqd;R!?Cj2rYY-|o4&s2r)X0_;YoNw=|iu)Yi&_@$drymS%I~Fvt?cCesSNc&0zZ4Vd_mc>a4e8`>A2f0X^XXC`csbJVg0_cUp!!k_8yRX%Xc$t}ZzTfx?0Q-bRCzgq*ICN=elCJ`nYfDg4*Kf$tO^Kz4OoG|!;c_A!*uu<?C*?4Qo3?AY<%f8%(S{*&J7^K=2=-YWb7^cX~4xMtkJgNr_0C_&7~%<=X1Tr%?6-*a960&t?3;lL->{nx-wMFdi5aFaOd}x%%lnVF9M^=);>>m;Zm(q)v{mIeSrbu#grnqaL+&Ml;{e9mJqGr1K8Bdl7jq^o0Dz7?&~SuSF*6-FJ`8a48gyIPr=L>rb0}VJzb-lbjm9gm81VchfRMZGa{aQ4%i|!E*8_$h_PS+&##f{2TLbF0kJl<$IzeU`OWr*l4~=&3k*GMk`&Dag&Fi{R$MwZ#jnO-catuHRxJ?%23*-+vC(jm)=cSHa;kmF>!5YnT>2z8fYHIM+4oP|5Xh7z^hR{v*3FQ-<06{n9k4xjsX9Hk5wk~vWc<7|l9PhWU5OHTb8*h3G7e`cxVay8O&che(({=V9}l_=$y;GSAnr?Nioi7lbOB9`xaaUxtktB^Pk!dfd22Mk7)`K*UDu0_{h%(0htGK-rUOVukWt|UZM}wMh4^Q2(J|0ETq-JvW@>-+xZbY@+Ysd{I)4^kLMKj^7T9^5J?kcFTsJ{;Db@8tw^{a*#Ex%@#U#5bP2i%65YJk>wq?SQj$S8br4kd+yo%&C?vSQ<*n_M@>YKxPK>QrzEoDb5pzD;u&N0mt8K>dA#i^bsX+LZ*D>-D*(Nhj?ZQK1oeL_rU4CF6b$&KbSFKXE&aBi2Dz%<5TX;{YR3YGkzYN#$Uwx%Oy96fiQ$cm@5ceAD|Xrz-fkmcRSnmEDIZPBM_b{FMsP}xxxd!7fW3M!J1FY4yh%Nz7A_hZn}s~0?2AMwfaphP0E=1T({YJ3B8=bw=|&!&7Lxq=`kt-GLM%$urMN->Ke!q}<J@&`~=R#clc1XVF`1p!dXuPOHOC}FaSLNQ1Zq;qQI+477%5yR1NRbqRpZLS0o)-vbzV#ggPTf7;J_m@2sOc=(XaUi`kc46YQ<M=N9MXAztEK-xvb`d(pm|*L9FM?)J8zkgE&8m=esUfiHndo-habJIID2j$l{o>mN9`zddr!QFM?9CFQy=8!gYl!Sv(q+jU@Za8y?R?cnX7x?!W!(L#n;G$@+AIKm0RP=j&Hxm!ZHf^Tsbx0C#O{0qal4GEw-Kgh7=OaQD2+$mH=$anFBRRW2I7WIQB2aTm7UT;F}h^UMF%NU(>tA-Nu<bM0K?i0o&118o6;79VhYO|oj5WkdWW=dGCmbh$wsa&wZyhmBUwR(YAz20?1K6xRfuF7{_=9O(CPbH?2~<R!W72AUX3+`L(yjD4Nif!Y}tflla2_jRGwymKVaMVo?5f^dQ$@+|K{08mETY!4#%;xqpI<odjh^{Rf7%j<n9Y9n0=L~Usg<S>Ih8WfU>~@{?IyD!KbHxG>#Ghg{i7;weo4I-Fhizc2|D!j%&zj?zc~kZ+}N%bC=gVJh;TT=rK-hysiOx{Zn+Nm$}*5eOXkec5`0Td<wlm1JJpn70&yS;$|_TlOz&vUwOco3S8={socquHWMwj9J#k~NFM5Hh*!p5ooU{NlOyb6*KeQkZtgFFU-MMvk)uc|B^H<h>->GnyAKr(F{jvZL)a-Ld}*Aa59?{(jHa2no4&~r5piGHrrP}XL2ddk169_)k2nmg{bKs8KXE*Yj@V?U&wlqtlMFty5BUQc0F`LQ{*nk)#Wza5CgE2iyn?VW&DSKj?l@gAzcx#HEIJj|vaeiZeN@ni&u+}^t&bN(jC!aAJ)A>l2h?0IX^-_N*aG8#c;H8V|K4d1pjZ_pDrzYsx-v=S3MWR60fk7M;PRFuFq!6Sy%@i!qYH~Ik51n79$WlEB^@LZy(1`$ARM;b<o1G_Bm%`XJCPojvjsWh%>R3y>dwAU`YHr5OXk#_4n95xTW=^NZ^QGoaqWCXSPBsHQfqqCHZ(iHJZnk$32aitB|Cg;7V+ITMF7{J6^YZ2sYk6n#=+6XIF{vo=HIu`_DccwF(iWacGN6ej4rUGR-<t60+eb7>z)J~`of-dRye9_9`GKenG)=;mL>>C@QWnrbdfS+hUa4T(@Oq;JSt?bsKHd<Rh>hZzNKgW784yFP=>csDHgj7O)4J{IQfeoV>=ewnPBSnwEj1*PnktY(g&O_VwR)tyAM=wi>Ed)=VW(!lVxVH#3%pUrhtjGLI1vu@X_spp&FQ3bw@-jjYmhS4J(B?tc=H_3|pbBTo}6T#T77EMG&t(>xz{~k?1n%8YLuzs8R+99!>u&o!I34c~dL+Fi$Qw(}9h4`G~=FCpokx`klUdC8{NyJrnYs41p8SX&XLm5IA-e<ap9;{V>Z14Cl*a<wS-*9OJU}7GSr?B9jX>wPY^Vjlh&wkP@;;Au{vML*hhzF47(*g?qr|A5pTgj!)WFnctxk%8FoX`B4L-e72O)6R4z4{1HG1Np{e_y3LQ9cPaF*O`!&btDs{jQ#%iI2zCm)+U#}&pi1Jv_D@&A)af9$h#{qb4L?s<-WRfat+p2<_sG|+@_-y32UF^adzs&sTG7ll#G!!JW}*@l4=*>>Ao|m?^H^-VE9~)<=LU1MDVBcK-Vt60%P?n##Hu7|KG1lZ`?2CzJGy996(~|e57~jIQP#exYt%wrw1_Ysx*hO76F;B0gUDYBj1{2O<&r}@L?fbx-YvVrj=xTUn`0a3R4@Rggm7k*iw1{m6Vs@C<2;NT@+oIUNfc!@8gLi6Ge5+9Oq^r^<QK*;h&Vz!NqbbfFU$lsZ*=EndK5c8A|a(BI;_csLRp&xz38w}!XkUJh|obE4!a{Yo6-*@<40LphL*|cN^y}rih7%*x~CvD2C%cstE@Q9zt$}WfE5MPML|?dnJf8)MO0ikY6q&sS29A5+Y`&W)6YuAsZfZx?`M_vxOD3M{{jF1|2Vc_LxFAJnj_NdJY`A~TIu=#XRLVLKN1i}^ztefx5o68s2LM&U-#jm(21E{wcw&BlaeTBE2x=(R*;dwE>l>zuMp~7im}f%4O)|U6+ZNDA7t8+v6^$blg*yHT2mV7Al$Gh1cHZx&^InL*P*7Ybc{^2h7e7P+aFAW5xs@iFKl3kf6oFQ(YKRK(n)*}Z@)oz)3*ZwtQr<tSUG`!P3i?5OA14-eIvu-;bp~lO@paP{yP*x9A_WdiCBE%_r$LT&p)35#+=6EEns)Y7*``{%77_RPma{iZ1x5D+}R|?vfQ4nfun$af(|p@a<gxDj@+%Tv$YP1ewktZe3?Fbg%7@n{4W4XH%Y$T7Vds>M?+1L(_$DrbyW(&?3t|W{HZ1s2u{I}FZVX#3q2+6<(*^<I>_!T)eNBDf&6$s+JBot%Oq)Oa_W}sLSC34xeNs)T00c1yytyM7@vQN!4Qy~(O=W_pn^sC$1@`wFF?xg$>irQ5#k6xJ474Ef&27@++E$>J!f>0A&pk^cFsf;d<^*-e_u|H2k-%g$piq=Y&#WnGSJ@?;EJHkK><KpNd4zM^Z`#;@$3s01%*>HSt4SgOnR}M<}<aAZVVICU-uu>ZpcJBI6Vw*5)cBXBwG`!J}4zw&5AERdYV=~5yU{LJwl9KQ>$GlP!-waP(z_Yl4?06<%p6WBM!#%<<A@s8H%QAtd7WOr>!)HH6sj=jVXJ)q^D6}F3;DQQa^sBa76kW<(##ED5Fo;0U?*12GYn+c!AG<sU9q`5Jlpz!#GZXL~gT{GGL{QYIQ#%9G)bqE$H-DfI~3U-GT>?ofr`6Xn+ETF1v-OZL!aa=@R;+^Ns6>OC7_#%($W`Ci@KE{Z_Km2K^)@5aEnrD1lu!1bhd7CIEs&t>?(KRKf6uu)sHq2nHUb=IZ|hL7B4Ru4E=>cXSsB3M9K}l8#?ejAqQ&@(rn^#x>uPt)>kLWiFX?bkknqp{w_k>5SfwpNM)iPckbtL(H^l%@JK8``ea<dVvY?H-Na-@ZBSme5dgBWWjC)5<i1Rp2?--`n1^n{+M-{22{piwZmQc1Rfs+W@br(M?Nzrjf~oPQQx8PNG*zhi>8k%4fD(7W{A2T@JZt%YEKtM!%<+<;E*AX<z_Xw6W*e^SVngY%z_1dIw%n}w%t-tHT}HTuyEvHjb8OKGR4ve3^>&a3ySSPEt9v7h<5jj>gGXudyk9>fu)X#lmdX~^ZiHn+!<^`*uPp4(BNduyMR{zND%8&^@P=<Err!%37&iszvfsy>$K3MoFHZOSfUsf=+?`Re8H6rSO91RyHE2i^rlkcQ=ymJ3Ari5`4g8YM!v2i4;rRk#gu;s(y4-_Nn?Nb($wP9hI|c_58u3`nTQ^>^mK!Xc9(=kEU%ErG`yfHnhX#O5~3aOOE`G338`FmMqciTXSvbgnD8d|rH;vk0FyxKVx#=IYeZe43pUS$&bqoQK!I8=s)>Ef_#jxN>USEL{naGiohrrkp(L7$Ia>O}P`k9Y(tv4gnjgX3P?R0xrbaWrmIvvvRU6dv8(N;5Cv0SU=q1~uMy;KJZ?YH={<ttkTtXLx2hKP2ORh3<&sZD_F?GVUKC50;YK{#84Nc5(BNT2H$4G8uV_cc#CMEs7)Cx&>9U&4KVm4U`dMQObEh+Vl)9(IsZ!Obau<lLD;+R9DC;xKi>=<!e4y9R{J!iG9zsHDbzFZR1({h?9Ki33gs}kKH2Au>X3=B~TeQNDA#?|vNJpf3tFM9<A{*duTvjt3<agBonYnv#}iHt6}Q<91P>$P>*6>LqNQNVooxE&}&I_s#ULYxDF)_ZQy^=vI`0ft=#X90;PVi)XlurieEqAlB19RAM$r@WSOS+c7xG3OtLvPql=N=~Feqt<>?gyqzc3lyx)6(2)Y@r3*Y`HZz~KvU1^9hhhnDx1k08BY4s&TIA2HD(zZ9l#Cgt8}~nO1p*aD!#P>^JEEQNLPPkvKva(Ek}lh^Y%i8L5oS(K@u{?QC6ejg5suxlm&W0o}Jx~S$zinK<lB`fb)k*vsr(@^`7ShMinO?SWo%rMWHczx91HiH65M9!7XD5S6RW1=pLXm&YH<flbkFEX=7;OX$;5i3pM^N>?W;b(NM<uv?`+Zy7S~%C0u6?j{k9D#E5yRQY{0fnyo=YkV)xUPou+-O*3ip(vpD&Xb?`)$01Xx-zvi~9oyoeH~&^j(7q!~jz2j{x5H_T($yCblF)w6S8*|6M|J*<rh6Z(f$9jbdLgOj#rwYN<ff1h`T}Ms%z<@JZH38&E%R<1_j%AILt8LHch3IWlcT?4hhXuR9#rdp3k%06X%A^HF(i^%fDNsAA1&JL43w`;hkAF2Z=w-pIsZr~-a>JO=Voe(4I!8wK^MU>AmRG%xis12HjlDy_8$o=U~t`%a|)9>UK=O>(05O&bVz8EGvgS~j0$S$`IAxwg)pX+UI4*WRu@nPBB@-Sv@G47yGI{H-DRP7%6k%<m@3;p<cHb>D3q%Wpn#y2gRK&!d6h-ME5CNQV>_}G63u~t5*2EQJPLqz%YpwovpF<bRg<jSdyIz!lh7T#i=AI;`I26_N0u($D#?G3Flkwt*<_s~jLKR~@}eVasd3#_20tgt*609W`a*tE<aKYZ;$!VOP{QSku^!k=`Ji1!=vzoe&i7uSQ)o?!&#~#x6=+|9qOD|{eqzw`AHMPHPA7?5fzpMe8M4@}KJRBX6BcTB@m)G0*<~1DQI(Y2qse^jjeEMt>dYo{*CM<Tx6#xtC<64Ui@o=gy$M78Fri!a8?y@Nai~Xsve3<TV5jb6SEniFTI9Ork);iz>1zKoi{HqG^gH_}NRAS4-65~=@IFC0KgY4nBEv09)F7Ht3_%80lh(K-m)FgNrtyAE<0kP)8O0?$7FPR=Z+{wPymlAX`xpl#da!PQTNoMOZN!*OO$r63Sq6ltb)3eXn)Tpn#hrIF#hF~AoQgww0>G$6`)SsQNdf2UTTZnL_z*}~W{bZ^7Y&p*tL({WgIS44+;pV13B<m~FXmVIPy$A4&)Z2T-YQ%7Rx7=u#qX0~s(k*yO$)vIcoriCb*6T+vH*k<AQf33F%eyC^zZ{CL>4QmAGU|}5vn(d3{hqQ33JeholN^HKKP4Jh&5!a7dMoGae9KNqFx?IMSYI7a4rJ6+(Ilh9$wwd&@&qikvEkhF1hNKzjr_{?~0TKas5qtX_b!n1cf6ICP0I>klN@R6Aq&e;#v7NscQ%o81}e*JYL@&$k!@f&%-h|dcBM~EE&t;H6m%<tMa8doo(}M4@N-k3ns)q_${-!2L2V;7>7rAg%R<6rp%QmrP~3xJ6-{laxqLCa))OGzoM~=Ls^WoPdi#Lcg10@B+f}3-9g6A5F@>RC|{*60htmw%c69ahaRJjX!XjH80<MKvFVEK?xB+$NT4FIBAe-4WCe*lA|7}@dJ)yfF>C8Jcfz86s2flkJU(2a(PFg5Z6I=)X;%;s3>MOhLc#~|g~p#i*9Nx3y)GYFxip`8X5g%sCn4%tK^wwQ(FIA9^1-mZC9?rr<&)_QGU)e%f<RpJz+$5ay$^I6$Q+oOF;^4c&R}WquP`bi>x<sxr!uq^TQ}K81+q1ZV*A}-@<R;Uo|EN)Nb=4)WTL`cezEi<^mT6?ub{hWC`yr+RR@4we`lMT*Kw2Ph_2%(*M@kIOjg|7Y)#X`QyMbXun;M6o;3km%M;h!*eL}S@aPx^AV&b5%gRnvZ~(Urf&B5u0Z5HHX`SN$h_`fW8V4vqL6fnULmOqvreCYBP%}enYrfnZqWD1!Kr^E}8X_8<0I;`aY=C2X10sXH;X@I`Ukl^I!<@3i^hvN+fMw5^@rKL0+}m(K;u<RU8~IGOxt93Lq^4Owb7aE*s1)7j{V1Am$_ugf6*&|UkPNJTKqMo0i<@-PJ!z8ilpq)w7hb&)n5=q%#&K0<iHrBr98QEiLv{(>Pt`Tg^xd*}=sEE0B7pD2Q)~yH|Ig}HI;w)==vhG7|AdL|g9t<BB7p^5UC<<V{sjtG&=Qf}<{kqE%)y)L08HnenCW1%f38zV>n9u=XU;|ETi(<(E2mVfDdaQagrzQIcxB=c==D=RqyV@B<8mady+}x!BA`O>i!<$HQ<MUbluPxnQi(oRh)Jl+RF^2m;4{BAcu|Y+$qS*j9_Ho@<Auc)GnBV^$F+vTFJG)OO70WqrMI%(uMLSEtlfGlr(Qn&UH<eNY{nFZ3(?)t7Ooi}fs<A5NhFvzR2z&dbuuKJzF6zphRyUSt%m(AW-j8>Uyrn|5yzykh)HJEp&S@hn=vH=QEtpS2);73O4sQ>`AP!&LWRwxlr;*>?U}o>lgB)-Xl)j0e=xdjZm!l!agZLb@G|dRz<pjzv3W~53lQu1i3o9a-iHAI(^Kir($dnwNr6~IuuWo=>I4vmZ07kx!sVJf%z5e%vsA!`mBnGDZ|;LN+?pon5rzh&$dYZFcf=b5c9asb9MVciW#g`klSJIS4+kPJ#88n!3=8w-BvSuWsdVob=&jwf6Z@rF)L==JxW>oOCx(p=#@IK=zim;ne=HR(<}~BjUj7oO3z!W!5$~-n5$}FQC92yo)8Cp=VfiRiG_Eiw#tXIah@GI8FfgTryWI_W7h}Iw8M9!EFV?yi;j*>-&2N1sV92eMf(+Uz(elxqaf@YZ$oNUG=t+@cn`AfAe<M=BpsD}|8Ui-z<T>VBTD~BQ&S~ZKS>vjW)E1@B%{~-D9g<3WlM@=ih#Z%SR-SPnR#i4U8}66+<(qm{<(mn?#w%8lQn;aoz`!vjb+b3_r?oyT_{c4Fziz7$<x})?G$>kOfTJO-80&oSt)PbYj6vE=5;B*AYmeZO!N3gQ`rL9zRwc6++J3BludelGkC%uAOIoqRK7c=0f3Zl3{KS-QW#=~IUe{Cr8%E95%_L1vN3`=**QpgaX%B#QUnNEicMo*b7KwtMU5a&#=5jg<t=dHC6|#esTQTNf=^TZM&N~~grTy3HwpY|VbRegcntXx+(64e^`7yrw@XWC!$Xm_)Z<I-rj+&bQR-?@r6;fbOL&uw4Kaw2|ssFG7AeYS`;Dnm_S%Z0wj)Um1C63s<i{&ztw;@wK=!jA*fe0G7Ff?PSwT-j)WihMtok}8@TjmAkTDg33Ac)CVZq`ASQ{_@h+5ywOqj=W3o`6Xo2D-9;byLgz*MSwy&&!yYfL-ySMc}c#JHxzqBAOGz`*Dc5F}RRsz{hdw(_A+@TTW-g^|e-XqBl!0t$?dsQ$;WZnJhbqw_4Df1OF-^)CMd@cMgN3t91{I?3L{1ry2~@5=g4oiU?15qlb(oASj%YtH7A$|EncrWci8k51HRN+Jd`a;DoP)R{qE!O;={rnGc+~Crn|6(gPQ2l_0T!3)1k}EQT(nW8elhR;q4VpAmoN`yph#AO0^%H`j9pJlh`~i|y0j2m5#F^aD{c>-xhWo>hS6r;f;N9v~E6eLfr3NO=lzL(V&*Z*-%Ep}l-=5p~Z6(8h3I&MguI;JTax9c~x9-ugaBjkf{VJj+Iop0PwVup0-3$<=q&4bBXTlrQ#wuYg&Z24W_}$hXLGGP)-bD6ttUi+G#j);+8|qDR&8Ex{Q{sLTn8z6*y@Hax$o@v@*RB<9u*dOJ|qc<f-vAg&XQc+rJWgbl>BQB=f>B>^3KU!E7+6L+Z#jvf*+Hd=%5O`z0VJ*NXVW6)Q1aRUh1VLc}0&=@(K7}rznTPE4QQQfN_k^C1(&~n<?!Bmuhx2;;MooCh+(^I(~ox_sRlie$pZ26WI5N--Gl$I7(pHu`ffi_jjGpr#Mm?qMd$-;0PkKJud^ry*Ypi|cPXk@mznn}9dUVNVTGWg)5Xt0ixrKL()B+6Bc$sL{$XrXFd|M{Tayh?!3Fmf3rgT2VeoB9J`FxVOPVq^V7%??KIZ^s}bT6Dv31;f`zC%X~xzti4T=}ziLUJaARDI!J;nONG4c$r4cgMbjo!(z_YG_SG}@{XEflv7Huyje60$~}ki9x8N)R)lEy+3AV>>7w*IibJ~`3VIdNJMpbJ#)7sme~Lxj&X=dW;NkMqS5wM^^{KztOzxLz%?PzKqo1a%N{Q=ZPd3b(3Hm(F;P&<eX9x)GSl^<uZY9Y78t{o0H#NX6xP;-P^Wj7{L@sKMVAxX{f^Wi`ULj#p3t{hH>^PBcg3zh>Ni#Rx9|8pc4sCe{VV)U;&7tV;z)f$Y23e9v4zkr5GZP=+w?DIZ=UdUpv#tmeB5zoJ!W>h*HV8@*7UBDDS?R1Ys!<ocLAhBD4e00$@uND!R$VU~?ElIexc>3IK{|dt`^t9!(=?2cj#NN`M@$at23j1id+jGlo{GOEughz5B^QuHmwf?Y&5Pn+(n6`uL`||0`dcf#gk7WhBQmcOW-K`q9^3IJ4t0>yIioHptCGO6c=2(As%;<GIYq?c`j*FeavG;tVJg*lvluNtvtHV0E+1*xb+bvDaiK+0zXE%Hu{4rja-IVWM;>60>%>OR!mNr@(ytu3#}*^Y1s#eR@G>OtS=mfN!QH?=PhFREOKl7E5;Oynd4W)ZTIE<BqCd;Jc#Rk#cv}{x)EL{Kzd?POT|L&bZemhL>@eQ3>zH4jEtvfX=iEZ@hE3qos&@4}r8EdUCaWJ5BG`Z}FFs$$SQ}{>UNWz9$;)O*D>lFh9qsEH=QXL61nioQ%MJ73&>2N8dsvZ$a>(|{_9ve6`<C=5tJF}C#2Lqz6_iK6a3Dlo|LynjSoN?&r~4ZHNgLi$5-Z{1Q3|;>d4!jFEZVRfVj(V@%%UyQRAmA}A`M`Qxd^C5^>)%p^XeSFrH!00G>3WZSp-46;S>Yyvzyn86}+3@V$<7Q&rb%=-&{*QiHJR<ExDW|GHc$Z%5+<*{s>5lcY|?Q_jc)lwz5Pf{DvR<(cN<3pKYy|tf>WfVEL}~r2%!OJ)p5jn031eF9fP5%O?0xWJVK&Cmr%Sc>C2s;jLQoxu+c_Jp1tXUpYNPX7RSrX<kYXUTmp85TN~V1MG1e3&~!L5*hkxF_Qw!P%AIpGuY&@RG(8@5U+BFoc-{-Bh!Tw&2PW6o?fam!+ivBK0jZIKeB>Tm{TetryOOb>@u?d2mv=WOZVF`M2z?bvZ8%j>yp<8^)?I@Xhopdm^py4qA?!5`Z{>d2ClFpy5M&V9mqY~%g^Ezi`|Penp}-6EMSOSV<6<Hm7`{{HvKNe7e`zBiHj{glpu%YH7v~FOemAwLaKFHBtGYNIkSgRJ}nT5-|k)nEY`VRw6n7&cDE!fI)#v>+6Lp}!=p&^%ETa=!tEOP7(^art>@#;7EyA=ZTSm2!Nm_1yHE`!Vc?}azFB6x2f<H^r+^$J`&0%r5$t})Hs(%0j_r&TSRrCb3~l`w5STDJ!uSK&fB<^JEUkao5?8x^)~}YXV2e#fkwhIyNzac5BYiDwi-JbgBiI^1QydT2A84eiK>Gw!m8NLD*<Ee1T?lNh_~G8$mc?8fz#e_26%=WsMxv|0tC2@WRck0$eDQN)ZDo4u0+dIDor2M*sknn0$7pq87+RTZr!OSqlnYD~V7T@GLtSC^uFlKd+WwXKUu~QiklYs>I}5yz-BrMhE#vbmi*bTv@ncz+ymv&+l=pufy4pNZx{4OwrTXc@QHZ+$OS5qBu+{K*O#_dbY|S-u!Fn6CCwl|b8llJ#NZ8gB6&;|fg~yVKq&q?(eScg@wZenTraBBTtbsDZ@SNZhdGh?#zbw_kp(q3kZ5bi%j5j7NpCK0*YV0FoQBbys%{GBHlk4-N?Ebh%*fp`9<4#2%TA%XHzC*l@($Sl0QiG^yj}R2*gq0qVfCUNmhB$=^0SFK9*#jI*u+-j0-R2{nP!RZA%s{cR(^QqSvYRKY8StRki-7n~5|#iZI0z$@I&onpq=ngO@W*E92ZT-m*h2SJD-nj2v5A05^i?eMzVxHs6-FSP8;=Wv0-0JobjeqsK|e?SUxyyZlW@&VdVJe&jNsowWYKlKAmpW31K9F`En?m}Yk;||S}rOE0uVno3;|#Jy=Fe}i^}HeTJkMNk4~jk*n>!8D!S0krIR`qp=RkDd}puA^6^6c<iOt02k9{hAE=!2I`vR0p>JT969Zz^X*Q;<PWJi%#sCv*EKuIXr(J`CSG;nBksD`5dB3^JhcW@g`29#rhO?XJ>eH-G69#xmi<h;DCZ%Sdd;VV|WF{L8F(CmJxZVT`b7(RdPEC4EBMB-$M&lW~<I)2Zh7A+|M`&go<~APuf=Cq+k~ly<6NqjtQp&9?cRsN%!mcQUMoJ3c<_j64H6!|vYFb({Oz4v<bz~>ZNXh_iM5CL;I>XN{#7l0x^AU@~Xhe2~&OMYjxABWLfCZwna!+8Jxb*k*MKt$#^AX(Q@VzR<g9P}U=fPPervaItDjJ(d8}I)|4F!8?l=4~G=R-Mz$_UL_W3Ouh+w(t*Zj+f&2Bwv~><)K94E+hqzgB|{H|o#pbH58r{1%Fu0KXgqv*xv1x_-$y)sgl<eeD)f*NDU3fuEt22o~_S)XV)l2g?Vc*9HQGNH@Rvuug4al%vyZT%5Ie-pblpN9vuwFb&++?&G8rD8ym)T?s#cR?h`V64!jC(XtC7ChCbbl&$(kdEkRYqWhmpB(Oxm6Z=%f#DRj61B#-kCH`(M{$Moc^^v`NZa5jUg+ws7(+HLMKA!cRUrvAv!&9^qC%Sss-~S#1s@~IFC0i|K<AqKq8H#djw4x=3XpX!4^8)|HH+qMwUf4gtjzt(TZZzmbJ61ANnTo42OJ#66BEY^Bp54(dFl!v6v-Q;5WETpUK=;~ygy8^&{=_^GbDIMIKzjf6<6-H4-}FCV#l;S%5n2sBo+PrPb=rl<l?{H(X146UIekkhrIaaCOG?tLNFe|KKyV<e0I>kH096OX8(P!lThF?z9=K82fik*x>Ib_kPo`XD^ckUr{%+SO&331ht3nTeYJQp79YIM;7jDJPaj$w^iOlJSv`0G^B){{{4*)w9ss=L3cx~K>dsYpL5TRP0YgTI;Tel~SezBAj{WSK$E*}a%6r0fL>)O#?-ZLwX<31Nw_eGXhg^5Wd23e#+$0zhlf@>WTH0O?1y!z^nO2$w1EQloDwoU%MT(7%sH!Lgc8F{!@@x4&-t0atmdG0MKxg3>mucS$ua|jAE_c%}>93v&t-T{jYNIJ3kEua3BF0pOq%ak=CDHlXSkyW<*&eQDhvKn+f&{JiUl%j~jPtudxwv?8WYCWd$Zxy1UuC$i~6A(<0-qnj0t6XAlr~mt(0kX;h1s6udLx9HskIBZb`h8xKp57>hq>?;mWcp9#SJ;9_6c&IOcmNXM`W{V8q=~BDFB9YE&;vX_Q0$eSZ*|WHT!M0So_i_j@XD+sJtfX-j9KH3CA<~Ti3$8npAYD<rP8G5uoAz+x?5g%eD6BjiLd%pF=)ZgrE)DeEu2@!lJN3-Szg7nb`}uSo<r97;RS*m20;#JN_b^I3w}rpLkr#mz?>-3`Hb+A7<34F6qRDZkB<g*BKM=~?lUm4u2^ZM*!&>h`pbW&(SwvSB5~pah!OCPwrztO+)NyB95ahfEL;NBdNVh2OfYzYG3cz5l|I56CMbK#VD50^#SA!c&wnv7jEh2fzP`<vurg+r*-U0uW+t|=9GQate44RXrg@;*=on3gM){fKY-Xme5N!}Z4mMxq%ru8;o?@^J9+FLrl~TLG#1j&z+s!|9v2CPh&xu&oP@7?#HxVf&q+uAA*_!F3Pbft4@qQZ<dqZ1hI$~&!ecM?#2x>7i<peh}a#CZ1jgAJ65>$tnCc9iwV+)G0r~F$?Dp*vB!a<0z0g0o$L|DpcX+Z<gR5t2xReBYp|4H+`{~^)>(x?H5(PG+Gkx$5$ZtAM&I~$D@6ONEC$Fs^2Y=>_T1q&`JU#8L}zKIGM!zKUbK~&m_21|u+ymRmv?y$QIr2Pv4ZSSfY+55hSbofVM=4Cr2-KlvGCOn3cfKKB|sU=^@iJ`FhXUVO#JlcwY<Al{&*#BB`nnkHIk8v861Q?cBxkkuF()XW|EIfD}uaU2m)5rIiO*%3bBWcNfuYYbQN?RF*VGOm^w)u)DWb)-uNujS%i4d`h!prh=QYK3_>f=Jy5N3t2)C(BHD1Cj@D%4L(Mu>@JTQ>nJu_Yy7I*qNd)U<|*5|n#sUXVC8f>5o=jK8y_?Dw|nCpYLUu`Ck+J7Ds~{7nD^^9NT2<wSX-DFl%;C2yV%8CK_Ci*5qIU?xE$*bG~~TA2*pR}rS5O^9N|_31W;6#(eD(ySIn2NJLW@5J*X%q}^5nSs?~%Q^{3tF&N&d65F&E;>Nx@&^$9XU-pJtFm6W#aR0ZMly*aMJs(^Ev5vm!_bLf!KThdurTxn*$Cz$Mwo5VDmgjMBkUqiL!~3Q4bc&-{zcbzAQdZ@{himUSs(eGi*}1-A5eQO36Qp(;=_2*2~h(+;yQt*baR5^y*JIN1)P_CBq=H(JR=*$-9yUK3q`5UPZ2Gz4fvpk#*Hvm-#4=|4`80}t-rL9bteSA2+xyHL`q$=!Fob-O+!0#sV<oHJ4z_@Z+?Og1%X&HE*j-SxESx(+>*n9_&mGJ_@i{%`i|suN;);_`*Ak97AB+KB^U&K%lz*JylVd=rBwfHH*#Ku-!4@{I1e6JI++wYo?CqWZKo7#Wj1Qh0~(wYNZv0)SIi(zD6yE3(x{Ptc|V+k+tf=LTa-cGafB2JIpszT1ei41gIeCBJ8>M+Xqg<_>L}1u$W11gW&b4eLJ8VipWz(kJ-NprkcXd%>R$3G*&U5ye;SHVHu;=^3bBlSdIEbV%Jf-#{1O0^poyR}9L3MP!WS6mAS58fMmqrDN{}ang2S(fH$4rEfIJHdiJ4dMbFl()-Y>?0c6pTp_LL<E?QJXlzG~~wtTWKXPZL);ns^iJx$#gYCz|GH$X4`4R5_*t-_v8u*Ctgyhz#SY=oHgKNy4Fb4es}YH&o>?+ov7cX2Xo*8O089#BOzEN7p&)tJI>T11qH{RO8|wsL3o(Sh=OiA;N&m!5LVb9)pzl)T7pbXR4O^o)CA97t_Psi#3GNRJ<FFe|U8WjU>)EO%6x*BjPmoES8C}f`H{)x-&Y6>=d{|WTSuv&?u|8(zSQOj{X*e^f=?9)H%m0IIs}&qwnKKO3s&_$sXPH{cwLNhL^4aLEh!Pg{L;;DF6(XA<uBJZea#sHfAgX5#1IORNS&Nj&&xF$;5W{xC0`9d%>a!mh<O$MyXoL(^AaBkxbvg#xvwv75!sO?GOQUPY8FQ5i{+^l;%!R^X`40m)k=jwJC-60H(DT37>7f`{@i6A6#9jLK@m3qlTe3SMba^a~03hB&1c!j-ZN!$%?#T_tAy+#BfPeM!Eh>+Wxh%!z%#3RT|nE0npzESg&!iQ|d(pmC5{H<$o{%NE;}7IhQcAXXMVwopD{a<_LK1b=yiX28F<_D~FnW(AQg^;9{PK&}NJXp$#2i>iY_rSj921lH}ATCC&P<*SksqNv|MCKq@h*(m+p7DMYDO<V+KBj;1w+ETlh`w;hRTgGi6$;LO9p$3vUR<(nRhb297Z^2bPMA7npmb%YG0vZU9?b$|xlOm>rdR3rm;CF|N2fSoh2f!qiqYr1Zo!*xk?uzoVAa7+`7)|HG#f{<lK+Uqu0fr`}<;V(DCr#x_dhd$l`CY}`ITmBl2R$pLvjELl)q+US15bM40*0YV4!GW>>O&3)nmZxB&nkd5d1S_i4*Ks{5u`~u7BU|wMe*PWB=9eK&%S!SJzJjt*hd=DNNA&P(8O7Dj7z>v~f(*udjiI(+JgvncT3dKkK%gwr`I5T+!%)EHJjgx>QbXwDMHvdyi~!F$m@3~&;Wc^CmtK*145mlne}Y_4@+4ghEKyU%`sr?mz*MRNr5r2bBE%MXk2wEpyW0d5oJ@GZ=<va@_yr}7TO`tnCoopFOix+_2uWY-BzzsKF55eRK3IqT9tR>_cgs}c1~-`6S-2Z*JUo~ma?H_&;%#32{}P~phT?Zu!-3~ois{{j73R9c9q{l-IjQ|Fq}zTJ4;R>MI*4bW_JZ}V58~jBffE73s%3i8KfoRw-1ZGyfWsyzdf#-fXqnB@Ojt=EnN^~W|0vjG<WliL1b;I_<SFMO)vOh<oLPbQ{X=K2+vl|M)BH(7_v)4)D{pX|FM{W$N%(AtfiVSw8Qa4;6%%+3ZWVdPRyb~7D7{VuIDpMU#ZYD_l;HaJ@QU!hQV`<F#m(ess=*|HjdB2{GLG=_=8yZKZ&|K&V=sjr9elfl4ff<e^gES*-v;#~it2jnBve8xA2FCT>zTc-ye|OqH$D$VPhirt&gy4m?%GZudrj(U1+}t)iJuqT>GO5uKwU7-q$AXigr%m-J5WoLakBc@GAoqoOqj=<vd(+xqx|@{hLVileC>bkFjs-?w+v%q!Eo{j3wPqqWBunyw+Tqrqxb}NsU0wDBe{W^I{hGzQR<8?#0_|5;6OF7fziV+u}=mhuU9IoJD(SU_wkrR{u;A&zyP|aEq*LluZbiUwGnVfw#s881&bSCjO=v5*4C;7m#&tYA^6)6l#>!GRvNS|+qcojNH8V{jfJ0<ck;z}z-Nr@HN?2NTUsoq_$Wabn62zTa7sCiVUS|(z}#f^AM^&20@-fuizyYGIO_Sdzu0j;D#;32Kg`e>tjywGo<2ysm2NJub1C{{mS%D>o#3&S%srLhpXd<`PhIjMJ9qe8YmGA%v*0wf`<v8(_(U>AsaoYv+d?Hf*=y}g%1k!}?@%RW;#bO)pzIwj+O<UDsS{g<+nTUxR)mYOG7PD8`4G-AVju+1OV&XCN9vgIoxCC1Ux|OVmxM3!hK2eK89p%udmhcH+M0jxBEa{Dj72G?C~O{_;TVv`ssYO$R+or|P~9PX$?~zZd@|!D4|2MC7;4LqlK9mv=!_{?*zpcIq3-D)VqbER-{p+1RhwvsotHHdSm}nJcTa4nW4<R%o`ca-@W70+V>Zh8vDvko&?3Z|-XhOEnAj<W549wvHuVkEh+bVu9-kJ}rcHoGv^*+E#m6zxd6+=KuNei2aSsDx66s%Mc92bhHx87OWr~MqGT~{2dJ1B7Mf<AAbl9G1XO3Q(5D7gVFK7sCQSMITJZGL$lr(;6wV{<dvQLzZ!IRc80JW<3rJGJ;$%C9qGp00>KAWY0IsL=)gaiUUA|R-)u}eQSfe%;+2>GR&`_+b0nP}%cfPD-wB4l*^7|0OB1uqR+qLEt_JBh?X5mGJ6N>ZvH5`SMbX&CQ8LW9{jjk9c)sIB=D3lQJ^H{Q?U1%-`(DD5?RP??MaA>d^-nn-w=mL`qX4RH}V<{+XVNbIu^&GCZT;xq74dYm=&lqpvti@OEezZvqRCo6fT;Q<yvT81$!Ytt+V*K!nZT2@{WTH|t9kt;PG(y1k$RVe+|T;+Q0Uf6mesRysF=<1wtJ>)$9<L?^LG_y!xAe5C6F#R|!!~k;5o1q;%IlH(&as+2jiqNn{BfP)5Rlc_dYaN*3>?JzW<DqKamYSIqC?e6n^0wQ7US*gcnAR5$CL@XRXCr`__1~x^MG7dGum1+|^%1uMA?U5oPcJ6+Kr8>P`v;ZE7OM8cn_DF<9!bbJN4DK`=b0PWkYS>Wkb1p8{Ft1>Aa=mxH=s*yb&FJHe&DE9uD#eTA9Xp!H(w>YJM@K$^+RNPAXtp@Gc7@%I?w{@9@AGedMJ^uQ|TNGK}T&c&^w3>01*P4lkcNuW95ugnpE?+v#E_RGv5kF|EE%Y^~#VLp#IC0LPfbTK%0N$opDFsVw%>xd_jOgalH}p43h&Z<2tb#P82!z{Fcud;0G}U9UNC_klj{40B8P*G=61lMyXh5uNl?YtA}2x3<I~)>#mg&wm~&d!2D@wpPcOUIGVn^M(}6cs2^y6X6d6C%fRnsgvz<U=h0eNwxrYr22fWs62QWJ^Do|=9Ti_G5<ENJ<XN^hy1e=vhA<yg=mKL+z@=f7hz#^l5q)=OUs@-yPA3Q|qvvBNbJ#qZg@bl0Ab$IwDgP9)STv<Mot+F8lY-aEOEEQkEo3SRCP!F~Z7F(v7AD$$oh_6Nt4To3z;mt&#K#bVR!<Df&~|3L&om}cd<&53cuYVK?xWUAgejt5t<RD|pYD;w!*Ir#31XZ-4>MRM>fG2ZrZm6yBRs$u^vpR#UUN}*Fa6#60dF~jHyuyf{FTfvM-z}*;Fy!WGjy47)=JBFmhq~#I3wSRkIlhUvzuRFETKx30MxrOpFuJ;qv3##hCeM}UlG6S<vq!cD12|mqE5p7lq48zxbue3xcqY-qJJKZAXEe~7y-=ZytdQ80~b8uZxUwln8I~RD?j-CgMi%Q^$r$bE#SNd-!JZYwc{{8!~!@P0&n@>`k#PX9}T9tuCdPZY{d7T{bx-qrtI)IvOeOu9jI24VXc>vfS=aQvQ!q)IH87S%3CRTX`H>Ej$Sjsm(=bVKt87FC^0;=ayyxEbm4feo%@_btKYk9D@UEI=T*Mmf^k{;jz%|F)GL|H1>M0IK1hKn8MAm*XhI`Z(bN_mf?*CuWu6ret(4W;?m+^?vu{X#(5j)=k#7SORf#GEJ=90V)S6B)daR8^-B>JFc;VMmm}|@~I{_c$y!v?x5Ff`<g?$z3Z$AJ2Km6vi-W`Fw;)tgrAj6ODkL9bz+N)75+#(I#L58bOomA)vjiL?ts1%^{B<?!_xiDrpM_H~J6wwhZNDNXmB$aDKfKbbkMNER$nb?7T1LxCmq?rB5S+DnbRpY|ao>I&9?Zwf*vUz&IyWd9yGbzsaXr!u8;D@CZ7ojCv)AMG-TAu)lzd${Q8-6NO>=c=`ShI)ppcRH&hC{jqM29pJhC_NH11%38pUsj`TFHA~WUZ3R$4w`#jJ6bdw+36gO@V>7$`UfWpq}sHdy-Nv?*r;K!Fiww7&AN1vOkz#%`v8x#D$sG(T9^+QT94?^adKN7tMSt(aa#;g35k{ciDENxrC}kU2G$48lwTT-)EO@OPDkw#Jw^N_l@HEx!%To)xwFr0KVrkHKpKEo{<A#05`~-Y}|2jAk%MbMohM7!CywKVDQ&jG|y`Ne8KV)<CyUJVDg0e1nH3Y*YredKxC|CXPU&_GVQR71F@6kEg`ca<R&!I1mtATeL>YNS!!_dtto7;9JvXb!;O8X^Oo~`i(nnLKU-Zppz6$g-Iy90oF0xt^;=tlCjx<|+2D4<%(0DSSH3rg3}7K<=TiX0pXMBB?loSjwk|MT=_~!<@Q=PXkw#8sR1zf%RC)Q#_QX<Eiw{E1!3GWhPN|U(2}L=^iPo_7#CqN7dh+mb88+6<=jicmD~N#mZJZBV*G-gb5w%YMw>6hw3-NKS%Rkhx+1BhMx-Hf)y6uX^DyDFLsm>0N=g=$S1eK09a@a{A=P=bZD6^~_|0tKQt{3~f@-@%AI)$;#+^+mmiy%{+&W`{}h7-O1^7;q8)G1WOMm*U=W8!XzHrocL${{)&y4JkA5xrxMJ^WJ}Z6$Yb0nOAEoRrF9bawxV#T4s<@~?7oM?Iee8a4h4S}kL9MRT%<3gDZ&(DGlhpDf4kl6;=&wCraRiR9lQ=I1SU79};n4GZRmbRURlbn#q(b`RP#hjxAHA1U#TM&Lqove3)V_skS@zEJ0y(zUHanY>_vwDpi-kEL<UnhH-~>xfYK054gk0J%0kpysM=^xIgUc6g*leGh$D5nJg?1ei;KWH8=(r-JXjrw(Y1K!mNp-JQTS8qB}f*e}%YWHDS~?=pEC3HFacrp(Zjy8%rtI|xMCPdG{m3aA+6om5aa4+#sDkm`6y7Vc9|kL<X$(IOh9T^bg?zPprpg@^WHfOy!ibZm8A=Ul;e<`yWB%4sL7?sxQD!zZqw%LQ^gP(FP0Mv%Wem%uBHB^XNFPHcb&GDV<K_9=*yvl{OFe${We2Jf4H0BFJ{*p_7yRm#k_93}bqh}!*0byU-AfBUf+WuZBy60h{#6b2s(1<x){ldL_8qN#D6@wHt&mZ2n7&OaFd$xin8Cx}K>Y#&1Bx#4|4PmF5%^vH))mu^l1F|Hb5aI;Q~Uu=7({{e}0(|V>Ma0R)^yY;}d$YI9XU|KM^w2ZQ&meF~;mJ*sijzvJSy@rT%2DNYX8WdyftQr<W4+XjvoFp}41_8~46&!|NXo7~md>0X0nc7hhaGwy|1Y0tv6SRU6=r$KsFEG4SkEl%vAR<&*{Ixh0I!u9LL&6%m&M?FVoDO{Gpq@>Q^g{dd5rD>EqCkQKdU&GHP;TDG^fL_u;hyUH4I7}yE#qd5PQqeES&mc!!VH4-o!nkpW@8tHL}fbRGXxfAYK-7T`@fJOw@C)zk&G5VRf$x5cZkfuKc%ZAP7R4T3$I-xowO{3v$yHhvnNVw&^0Vps7zM;E!k_?Hlt>LnfoO}ooB9i=B{OG!8XNvdAa9o2JhG8v^13YwPZADg4Fd{7LJ+LiM)tHvBDYR8}<XLOYarEkwZ_*_jU-P%tQ$6?THE2C?y@s{dG?{G)svdL4Bcj2OJFVolL5XsIK2@N2G1E3v{__EIKRH3?;@Y&M^UNZN;bBxjeIVnGhv7Y70f(fyJ~eZ_Uxydi+()-(bxrbs%nrZ9O`4?)IQGj(~bv6HAu0LcI4ROK!qJzzMH2u}Wof7SHwZE&9|`QI=`v7ZBLB%hV~m<7m;qwWL4SgBK(snyWBR@(D-?04FbHn5kF|R`ThB^Nb5Aj3tI|X6A>Z_yS9j(-`y^$+5>?48v|4t?8#BW_=?dpIhhT%N(^SR?U*$fQ~I$9oQc$YnfVU09_5sCak=z#bt}mm=O^_Asg14ZwZXFQbyr63z-HOP2UR|RxMZ`Rj#|@2!4s_FfwwPKn||yVsC+R-fRpGmvjk)YSo}heU@SFvDM=`HN@w=!Tms++00B0PPK5rn`sh5XyH@S33aYD(8*m_gY{tQXu=mxn!1^#lqJ?~nOFEYpxh~ttXSQDB!T_5p3(t2C`^setQ94Ayrb4cQF!f_)^ME3;N?Qj&+}Ly!C<DL4Y|laSBmrktb2|>KGLdUe=60Bw3iOp`Gurdlx@#}J3PYKVi|q(=guZj^?bwf^@=28_zpmdt(OJzcqrZ^uqMY5u{q>MeNM$snuDQKKf}P6@EU=<5o`zJ{vgxf$iyLRz{p0jw{f94OokjOcK){|?t{d~*D%Lff)3OTJXi8L_K9JE2j{>Gl%CMm&2(Eh{TF`F+5?_tOs|{6<7I?ynpbH&c%vSx(HskSc-$NKU<8I$N^kVbDtmJvW{}KmC_DgJ+yXYwqq>R@;2{1Q#@e;Cz+z4ub+r&0;UJBW0HPq?J(LbuYf2*MYvwenU<){EMKBVW4K(dsA}jc_E|5T|{x1&=#az_Zv<X(%1Jp)UET6t<zsdvqT~1A1mNjjB6~&HP3BDZE8xB+XE#ZF%2V+LQJ<+0kyT0ev!)2TeJti~)qs^NtJ=6!~k7>QuolriKQsvHKusL+&0%qGL_3#hF3wKA-u$AGB<TH`c1F;rMueD+-A$<~)7!om+nh?sNVgoYs%~jmMTz?K2XF@t=8x&>{pqJ?3b~5U(`5NJseAnXofJs<v4)c>{z<kR>g48{_HtkNEY$#$w@Y=zUIlML45c;1)zk{nhZc}9E0Wn1(ydH=+>(%wehIQ-h>x}8~<0hvIUmMBjw*z$)M2Lvc%mujBz_OqAT_laUB&_g4B~Y;`;mGArf*W^18(0In?~pH}*xc#1G>T%gP|0DJZjLB6k$saTZC-4;`(1glv6)9DL(Nr7K@I!IODp7EBs6!OI2QVgjaQ_}64vIzp;&~h^-O$=Q0QuMH5(~YMkK3ZF9cvyMDf0b6kWfJzgLeqMCX+8`+CbfF{VMP)^fa>8a!Lz;x?-Z5_HRVatuo-qMBUFP>0bKQVR{Na`4h4p|7idjRlw8h#ks^B?x6rmuzv$6@n5NWWbZiJa<@qLv>-^;sINBm*sLO&E8?;@6u#efW=w$pGQA9IwS-3gmouuG}Vfm@mPWUYhT+wvWYmX&EpmpFt&;Qg{{}PW?z6<eOY-g2;DxQZwf^rdUSy7S#7+&%o&AXJ{@K9KY21NxdAFezzsCu9Ca|vvJu3zL9|NKiH@SG80zG5y-MX{+mJb+I2RESy@}jXN}0&tvRLq~i5O#uK?niY0LuW!02Bk^$Dvik0X|AjJs)Y~^b$0G0S-FZ!&gXY=R+$^Gr_$#@6Jf+T5NG4NaByX`+hj|Z|3ooGHfjgQ8WPwK>zzpDNPTj%3oX@N{A6X>r7lM&n}5a<;h8+sGQ#)`N;ZXof_-v>-^OIEJ8AJo|8~CJ(OCRjBg4PQBNmR`YAXiIjcn1)j+La(k04@Hxquc&t^vXT;X}@l_D$CYaE4UGDBMKyVed0=8A`_v*@(zYm>+mTT)0Wulf28+U$lL3~(T^YW8MwylUlY=R#^)=_obD)joNCYJpsIeW|Va9pUQ|8Hs|*<4CK8a=B`@r2ZUr$K0}oe3a1pEmJpi#JMpdakk_8XuxY@XuU3sslK(wL8Os*uODaUXLEKUZ_mPF=QUc4&mZs36PZH6`=nFt_}(4Kht-c7*}7^CYSQDoekjH34$U#Hwd(4+{#vhqPk6k!)xsBht~PzrF}r;Fy33Y5^HNuJ?DE%z1sE`rffvhUz8-`2DrFe2-z4ZhLo-2XCyGB({E2tkuP!_r8MmQ|nk>I7X+57F9?W7H1^e{^2rssJWFgeqEWwG)kbP1sWfB>*TLS|`$wKKAm*QUA+Pr6XW<c=T0s|PY(&SaLKr43L{K~^xyWrZh<2b>uLSH*<5e*Fw6&*I$t*!k3SA4B&ZRx6O`<FV%t1KNC!zE*N(aZ`dy;&QuEW{dCpq?u!04BAQVhf{iu+)}6O2@2W>|Z1C>(?L8s41q8#m^7Rqpq$;A04wM@n|oPS{~l5yIghsI^v9TOXdFG`mGskTYggPf1j3YrZoV#2?GcbD1uBZb(<kPpw(Dy?gP)i!+j#oXe<m7oPjT&ARxIgJjtDewZOJLXLE2Dl%XirIzYC~%Q?621B^11$zlj0Hjst3?KmcLnb%uRRuH@8Zn+S!Zg8XQ`1rtyLZZi>Hd{?(*LE1PSRU?si-h1(XWz34y)&$$hoLMsE9+S9S2=ZFYB11Tj+VP!O6zaOKVh*o&i|BRr?=9K-(s?6t^w$UIPv55tovhc_uGDYF!#yaGrR#!qntSe0)#m?5n(Wy!vd7nsC2vLY6JyiAP7K^plD1cAB+W4C4>}+KGYye6blsOm7p2SMIdGvk%WLE1OPAq0ssI6A>6Nx6;(_e;L%ub>o>7(C~S*&Rp|MiIU7n?iYR{}=_5&9k|7p{P3|qrIXJ*N@cAZiVPYhgMqzTKdhu^H^t$Ts;Kcj4@ujRDPb2_T(zRYvw&n^2S0wQ1%vONOAIJhR<iOp!!Jf1MG|_2<0k$b|&DU=1Simj~pPQi{cNNd#iVd%#bU0*%InE2Kr)b<yo~_<5X1ImMN*C#2iu{d>2M+hU=I3GWdUOm=I@sMo{6-uGibm&^<gw1H@@o<*LC|4uR^-(YP^8Y2?9m8KYi{)h20-f$Wwp(}p;p0;IK(|qBhZel=CryKvUr#zf#SuwA8bJJBvyC2BeaP%SGOLAY--eWX(<*iSa6GB2U}u{`Gn(NM<6Enz0Lcb@*PkkhcRl%+?QsaRMGOOpoSg?uu9$E8M8NQU6i)jH{CJ*l#2J!@dl|<#G)DIw<}6%fAbx9NrYFnfhFaFV*L0Ng4!;jEbA8igo7Lw3D&=Uo~)Ok=C@s7T@x=HGdCuk`GLSYPSDP}Hw<W7$ueK7kbag8g+ZL?g+=x78&l41$fHajOp_h`URjHaJW95<mtaZzc*40x6-CEt-jTzWmEoMsuujh@%?LtK2Dl-uz$>SdlQcSpNm(*d;a|s=w}~1MJ)SN&MGwti2$9fxD`0r*lPuojh)8pX^ixO5gAOS{IyHfSZ=qCdJr6DHssUECLnc!9;DaQj#J*PQ!QG#ne+wIrK19G=58kIx$yHdmJ1$IkrwnxSKtjI+vaw$$fR`;+OW)z9MsRX)a|YM|Ch=aRr<uu9__hP27u#9v(gHik^Q7~+(mtm$IfB|DY}k*<7c$9gB8@yno0FoY7&{)|&l4k$q9zwgF$GCe|3OLu85_BXMGl;~>CvG(K!~I<7l2^N#HyWB$0-?KAb3N6;c9WhOeq4fuCeL*r;`dMfxpM%i6%0ZuW<JGvJ$GE9xT-c^`#V<pZ>e^gLrGax|bUsSh>4k_`wj}8|L<NnSE1r2UEnmHi08?0J%L}8D+b2yJ0Gz1i?OiC0fS(P&}vyr!34%7}e3C;Zl~}Oi1UgLz3)KK-zFw<l<VXw<`hZD@uyl_k?7PMG3;YBsh>Vf;VbqaQ*mpO~<=~qw>qLnSu{obUR>Hr(~lZgp-dL{9S7}kgHOVrO_*7USkT&UMg1+<OysH8O>T-38;kAvbUJkTX#u$BF71MMa0&tgPZ*}Uj)p7VBpp8#P}$CbVT6kC`VC!FwgF{My-?^z(#D#XY^x(vJ7|(rQMX3Fl$fGp!)!s`rS@)Gs;ra+Et|G47s;Ofbb3*)CD5eEHwweK(yf)kc#50jmNhk1T>fB*-eIaA;I-Ny|cfAYDnS(qwG`O=p)a)8ou>(C_35zC3mip(i}yEOCsLv+1w87_6_~@G2W?lQPP4X#qIiQ=?Ss~pJRJbE%{_Jfll%l)*Q1W3dju>)&SMP!&V0bx>{npWfk9zQ9o%6cEF}aC&u7*l7N2&ps!XtM9SXa2oCCGOT;drxC8Xhgw=%<uh+~th(I7s=co5nFD)eT;*3CanX8)4UV#fQCpN`a4<FBjC$X;V7;p@*(_$=(=*YxZc>V6E7(R$i#7D-%wX4A9-V8wo0Bt}W%hQSgJO_ruSf*4=U~BZrcFl}vD#%0e4Kl1oV|#-TGAz#>cG%<zq%Ws*r!AF~ApI||XMri-Duzawrbs-Bqnp&NF25QW#G2tywF>n5Kp^+X9)Ir&PlGzU0bJL%@HBHM<-CyHd;!EuT=x<y!7#CXhX>O$wIC5JXb*H005^?invYwDhF%B#go>+COIbR2gex%1`*0Crs9LMqTAAR|0HO{EZWocR1s;ip4J2mv#Dwj#fkO2Wd63OKpVM~<5`a^a{2DtYfHmY(4n}ZOdlruH^bxj^+B`QWieREp6hAoU$(afg&;;3u1WaJu)evIk&7MCjGOOe16Nyo5AZD2)^7$kKgw~0KDhF~b6MF>xMRwAYhc|{tkgXN(WwXz`urrgISse&a(ZSb|kAZPv?_|rKdPxnMY9J#s8~{W|PBk|pwEP-bRZZ{mYaw4P0wYafylNGlxnd|Gbory8vLkTEC0HQhLe_RrJ9VmR00r9W3dFoa1|b2BjRH54Pxe*c_6a0F@!u%zRw;Ju0&PkvEkmK?3e~=goG=zbVcN4UJ8?nl_mju<H}R=V@M(=CIk4z5Q-3okE*|AROcqKRd2R}i3=zZAqsqu?RlCA|fk$^OIH_SO6%O)_J@DOQ+Bwn^z1;|dAkJ{H2$PAhrV`y^QAwLYEvdZ%UJ?=9)ptSG+6-PhaEO9zYr-r$LTnXw{VGUd&L=ursyEeKa=*x$I1p&bRRB|dqNA`0*9m7V!ugU2eF^(&=|kEyMlAP%OxSNcW0^P$3a`@Vw$mO0uI*)lIQ>rD+{cMQSvt%E|He4Tef^P0oN8N3r1<yvF0&J$IN}!pyJk7ZC06DEQQjn^(>cQtxmGJR&|h$`LW}BfrW?IjHSSh@#BgIFG-t#XbA5II06Jz%8sp8J>$5{5R76a;sh|ri-ft))T<)-1Fx$qY%(XBkgNT_8z7h!Tg4Bmu2S1*Q(}hUPpD%S8jA{MzntZjIobtg_`v4M1Prw_vg)l#A$cUgzUoOBci~>#h+A?DOROH-(ucRUc)42ulr@`Jr<{CTM(b9-X2JM&4(u}IXI+oHWK|tAJBC6>>!tZ=fHPB247(TZ-LXet~WAkoqp~D+$d4Duat0=WNca#@%`SA6mKC2GhTS)IDis%+m^lVG09TpeuID{6cWcSh+h>C^2wYRxN;1)#;Ijg~!lGb%bdWWcu^$?=B_u}ttqD}-c<jScYEaXWzb=5;OxY(*s-c;GrabMCDSrhlEObhvLF!~+J?9?OOVMqI^M1BIXDtLR8O<|mvg%j98G^Dtyt{%fD<zx4v3mq=sii*CC9=#EB*F+67ZLO!F*)c{fj)R8Obn~+c5fx(bJTUYb{_p`9TD%~xS9epBsHqVeMzLpvUO;K2(Ev_b{bH0Ns|l8<BY|X9cGI(m;e*v@=<Mg<370p-@JH?3J(pPrjBjf|ObodWvEQ>wU<bGX++&4df(nludP!C%-pv!BM!Mk8zvIJa70vzecuLFkMVI$3k(mjsfto2BEEu{E|9=1n&5E?Qu<V7J=~}-N33TnhUC(IuS7rGppMN`6=1KwT@EIx!Yc`nh9%%4uJgckVrv|pMYll%9a2pG&JI<%Bh)o>4I4kB~{X76<<2@@v9~b3<Rw)A&LvM1OXZzAz>8c6b7j*Ft{r8B#S$*P2kPLvvK=}rRguDang8L3TT?H_dBxv^lTRE79HR!?^jt30A8>#)1kiOGm=F2b!f}A<QU0ej6vROcZfy18*^2C8$3i5&-oZg=4g$<SD1GGXRigy1yVWWMSNX0crUZ{tVtRqBARUHt%d0!O+*`hlhysNLY3yTxK?W+$oFu)>Cq^(-wZke)(E(y+2(XFc}^^+t6@$M3kcn?GSyjB^|(1iYegUVD+sGITps@5i(O{Cno<z3MyALNE9IIQt+E!(ijgcpShcuMUGbObQ|<xV%A%()-m)d6R|TzWmFpC#6r9)%Ny6RUmN+D3(>UkQ)AePjC=uuy7TjFxSr=uZ=sm)Q5Ct;$q&hBCAhxxuC!<bfGb-ftnfdS=1^w@guP4cec8wy_7(LokQyAwhdW|4$n1$ZXzri;>JhN7cH5YCVLhqHkakl|Wg%y(xQN`&HIdTQKw-2eAVZ)84J3;lNDeN_`*p#7l_mR2XyLEG$zsgc(vMu~r>7th-DYM692zQNnt^@Kr%lXc1@*5dn;822|Mt<ZM{++4mdIGkhg3CXIsU*ONt|>JkOxoo}v*AuFsV6@VCpsG07$g4|#Q5D~QS$X0ELhzz0t{j(SQR$$v_-%DGy%vPW-!_|RkKFWcKJyv5zd7N{w23vbbuHe6vw=?wT68OqE7lHmAPs=ygu0)=V5CJE|15tNb5Fp9XQ*TqcE4d8f-#4xehW<c`f->3a#fsMe(SI;X?*tnN&`~$%nq;&5tiDE5Rg4MRR9f$ceRxq$66?W=$=3wPB-|vnFH2-VAtOr*y~L|sy2r;-XLPj0D71zL8YZbI?k5Dp3O6>ucAX0FT#3mMGJPR5`iIaGxx781xfV*P!ztF18#|RRL2`psf6d5sqHd8OxX}==jLAO`XY4_1R^hb=%T#ApIISrL>t)ZKeZR-bwM$@(Hbz~qiXABCMVZww^eM<;ul1T`Yt+LaX*4pQucC)4c+#;%fBGpweDaTnM%cOpE2`+s#0TDYL+!v^7-yzSwEc58S_q;b8z5pcT{OH_EC@U|kWxsCMF>PdeES~t{3REReI4Zji#PIZ59^^P1UP9wsOb_4(Wu<lZPTj}fCZCz<Qw3>YjQzihEu@g>EK0R*dh_*FPLjM2C@%D+6nt^{?hyr`T+tb`n9TjhV$h{ypwbZ*tiS#aIQ%1AuBzHFANG<Y}>7+lZHqY#oqy}l8k=S1yiqVe<mmzajEfhE+Ly^9;WdeFk1%Le9)i`R|mk`k%P577ZyB!26yBYaqJ+LG$4e<H3R#nJ<#?DS*g7C;9(6~;W3tST3sZAo2Y2cVWRIF<wOht2a==63_&KGw+(xm@^)<+hBXMVy~-x$bPp-z@F2YO_lWee?lgSrHf~Z%fR(oY9<?bKj4+N6(XL6pXsc61%Rbv)#Bxv@3BzLroh`R24<1PT=`6l%)ZHRh%>)(d*)#*90Tl`ZyN;Tt%h_;a)?53G8<-S*v+``DWy}(eBdJuhTG2iY@9k>x%m=5|kt5fLfx{2qk}l620a3vbHnBa6#a+0ZF1FcL=pk5LJfQ&suID7SQF3f}Tl;RSXt9V*v4WtvYqujEO&)v`wni9@+j<YPQA7#~oX+e|^NFW$ZCIAxE!w4neuS9^yCt4t0dKFKYi)hFV58ME?B*~JjX@{BL?GdAvDBoo0|ty#2VKQI@b#=BRH0CW%s>MO(#HDcKaapdDG9tQ5`(<^NR)fd$~9W`ZhlMW;aqGju&cbE5KMveRHMbc9yEJ8e(=DdQnpJN0`UDhd<vv}i<>i1O$Q+f2`LbG{XQroz+OM~yQFXnzN^sHr5<nxHxy=!ozydrTREXpG?OY%$F8i6q%}X)+3?4kWUg%%p<oJf&zU-B{@C4jxK4_PbhKoTlbR4*T6}71#;_(BxCR9BE*z=rqA(O+G8e0d(IHvmWzJuX&spBHhfVS3bh%{l^(PN|ZoapBNgkOBE&}+ZA8vMG_`|3VZa*v5dTgLtD49Hd$9T0|#!O?3OT>b}`;}!-j8c;sV@U*waeIP{g{ideYFW%CqAWPBJenF0eF$-hY>L5ChH>!WSDd{^V<5Jxp|oWjy40|@{sJ5z3`mhebRjAB3((I6oE&G@I4Z?rdFTO?<<7c22<Z>Ec_R}B8*ZzpKlyu>8>C{`dvdF!y_edsgm;-Ji7}gMfGmTh#DQOwvIqa7q>LKQs4UE6&klbDGAHaBlN_kM=AkS&N}?({kr1TUqU24s6S#LrCFNuM6kM^8r$K{|_<)LC7wO%4oI!@KE-2cNtU=YUIw~yn8n86PU62eDqoIa-^(uM$i!~{m{$i9(P#$G|Sx6a_0EPpSYFUU3SR2uU@)eWACS~MGBg`0QKHcm7YO0^_n-k7MgcJ$C&5GE}<@fxw<fCkzjl^&J*=%JKjX#H~Z|6L%*P#`i<6KUnr{U#)A&{oZ{7D2ATZaI`#u(^#5<w7h_E8bQ+E30~wflMsaHyxWQj}N>ry6;6L|7l^aNZR{XfANH09vx|dE(A)aa6_T&2&7RpS`p9&-LB9(a8RTq<GkuH+qHNCom=3gpHC9X(?n0Xk0672rq0gx)RP!v+_if&9i<Y;Twv)INCs>zypJ_<#&!q?`rRA$lKd6kH0a^ECsNmdq#TVR_imZMRgCl?^>#~MUj||BsEeX5xi6OTXsSJzhZ#nVT5wz<E9CKE?rOhA=gCkWhH@xRvIJaOqh#Tz;fcoHgh(By`j8S><aB^G4a3%QGbVNJoJ=E@{1xq0UH1jfb^#2v}xN8W=e<5x#{9&LC2t?vir3I<uQ?`ZjhQ8DYP)i-E)w4Bf(U&n^50%uz%N^93uULlf0DnGO>|-L?fHwf+>C8w!0J}3MkxW&S9oj32JS(B&$r^CYaO#VIq(!;(L@|H`(zGgs$}ID!b_8m8s*TKND)5pRhcd#grI-azN@1_&Wxq9<>la%AM1VmSpHrlo53;!QQm$$ao+0I%W`DW@kKjm^B*1n00Ur0yYPv-Jku&aJ2R8`b7mL-T?RXM@5k1n(m~`g5im9A=ew3(0RPDMU*Zp%hb8{k<>rp+h0x_>mOu`;EUsjff6k=`zkYJF*!XFPQW)l9ZfsZ5#1N~HvUr`l!>+$LW+*_d#i~Fe;zppNVtSdQ~h^udESf5H~S?}xUvwx81^BMLG3Ya9v)$#&UQbdLaX?6oZ@N9!pK%fITod59OVt4*eNU|o7&n00*+%pK6~E+vL@%2yC4}8>`>%;?ze{J1vVpo>Op$f+>BOZ*mX`B);<C-R-u2YmZy&z8vwT8ge{>n;V$dDX3|03OTY+453A+zo!(6(AJs#IKKv0OZ}h0W_t{oS0OsYu18FJCT2q{sp_D@Q-dO?>g7d2i733n=WwBA}S+o@3RRtb{#qP6pF>r&J!}hwZ-7Hit2^|xLrhQ9n?K4kY(`e_?>X<&lEsUReHzi)o5NZ;Zr-jz(rlcB*+Cm`IdSCO$rCYkJPaH%uTxZYLtYfvsbqavY0Qjm6PGvkYnn#LCTDx_0<v0mSqoGs*Xw9<`trko%iqW3+7giU?OHX3;fn0mhUeiR}C5+hs{Ez$Qm1lmfL|%U3WQ{XW;Kf!b>(WoJ&8+9M3M<hOXuEScj`A$%@X^S34;=L`oUXMoc+`Bi_<`&osRJB-HJo@2u})38tN5oZW|qK&D_fPg9-}H!viz~s^REUwvY|lwkFt4k?&!#Sw3KulN{gSN7O7Q7f#jA<(%qd9N#lmx7FXuERb!hS6ie{K(xe_?xXG=+Q)9c;hYi!D0nIWGxJ50#G~>(|KzlhjwGX6h?Fa$6g}Vx0f*cj^QT@pe{Y-|txniYiix1>tIqPH>0(#H3xnYr_uh-2o9$P`<BFz<^Sf^q?sMe<2oMDPtC#n{P$(`*!q6wt#n!u?ge_UF80+7j2J*<V+BbY8T2{0GaKpaYUOBGq2lPI;h$B8KRMa*l4%48aP*@WDtBsrYNa-e|4Bu?bbK|$(#Y7iA~D)?2v25POn*VzeWP&mRm-FUF#%7BdiNknr`dsgyGOWtKIHB3W|fxmCN89{cPfiiD>=B_9RH(&RI5v<zHyLIZ0MD_j2r>3k5!>V?0Vx>~slRaq8dV%^wH^<VLv_rV`kjk;7O0<;Ft$-{#2qGyv|7raHdhq$8nf+Q&k0=KiH9^Oi3t^ekOD`Cd)&J58lIU|Ildu!`WJmrY9R$+8P5TUJpM;VM$3g@*msd@Ayu4&xdz6u&hS$<F$@P?n2=tjt0|F7(!;+Ers7||4=OK@F)}*{DbY{zNb}x*PUIEa`-=2dG-@k4iMO(u?+B`zC-a^J}Z%5$n|1t0D0=)1swvyvq1?;(g)!B|N+-Qis5b@$DjhzZiAF3&3kYVg~DTH}k#|X+L$WrP7jL4){bO|4-7;Kdz)o~3>BJegT1pJneRy+4_GY>|sTp<Gp+Kf|ITQHag&`26&zYK&~NF?j&m6kGsEf%Y}OVBMbcoM#JmS$XOCZy}^_%0Gp#SrIh@O5lChIC}TAV)k<(uH*Xbaec%eOy2=u~3_+C?j+f@Ry@fxT&vz20kS7`Ch(8tU5ml$I{Vkr{+ZP`!~Z@3-fj-Vt%Ugx@YYba-W!+dB+$UFMY+7v<liUfG0aQcXgUWpPJ#^po!4DLXJoR$2Y}6n65<9VRZ&0%9Jbt?tf+JcDJRo?fZ`;S;j^AP^rpG_Vu-AvA9$1ci!(&e?4%1!zkueA?^~zr)xZV+RrZfq*!Xs+6;jBxgT<%q;$l$h}-!~%TmA*Fwc^5a`i-eUb7YBNlNPTXhg#CcCyKil#`jdQJxY9M(bDO<K0H+!Rp=X<r^EI5!f4V5j1F?cs@Lct>+?b8`0Ei*uBdOW{$o7&)k;-CpiSE0ze-}7j1&9eE*{I*$+EuaAxJg$3gG=ce%1WVEJWO#<0k^pH}s?mP;;A18T<XuqL_iW<}rG%erYXOj_chArg&DHT9zJXWC;!72X<cWTAZP3mF=oTa~e$VyhR?7jp2PUz~N3;AfT?1mex+ft!W;v4f2y(WCIJf|=M6X;z*>5D~CRjbVWyC_iv%iC?5Js2vD!9FBsFuI3*bf(b(u^s)lNg@)zQ!6MV>ivx=RlkI#VmuPkEtSdHceYkBICb&l9X%jv`8A(f8a5{GeU38`}QHhpSQjw#GVI>aa<72buEGA|o<3qTY%nA3a&pRQoLR9|XrS*g~@8cXC9~#_C;NM5oDr$*=b-vN3A6ThbH^fw3H%=A3zObySNA-(mjOLO(1Mb2C5DB@<=!~q<xKq>xKzJro>20?tT(pRni+zeF3fu?fw=tbJUp5(nGyZlCoablJ8LF_a@E;$FH^hoH!1jMHrJDOq&Wq(`O-I%Q@<4_!i2nNQOt_$Vz*S<rI|qwA45s4Y14>D^YUyX43!rbo>MFHdVz*QwFUZE*#mDNbqFOZO;gfyhl}LOa1iYNFtCBVKUH}spehX-(u_bo&`Bg;R0CG1X`4QnoU6jQ?B^%+F1fcjt#Xbn+GsmvK?mR2hid!wB$sW}Q(86eh$V20K_%7#)Xnwzt$<m!k+X|RSBl~iie(el!B)lTOm}gqob(NYtYkY+W5m|=JoLiOx+-4<5HZj-*vWpubjkm9;pl3r8orAM8Nr#0)DcSSU!Du*!=U*~AdL{t+;=Y*_niwx;zbdFt^r<&o$IMX-X;t6Ow}BAkLw_ps6Yy(BblFBtU$JCOWmyFd0}Y*N$`i&%lDBJ=BRm4wFoOf%>G3$stkn3Lrn7D8-68(i9`+_q4TqPmK(SKjD(+?s0F+2h>^fVBuV-)zR67tD_yu>s_xCn7qn<k2!Kr421O(Ye^TIKVF<THrtNW+Q6HTMzxtR76qm+~zCTI@t_t~>)WPcd{qJB99ZaxApw&l+PmJ^K;vNfPqlh4AyKs!pooSJZbQzT9ccH@F%G}PaY?=i<iW+&hRtQ_W;MfOmA?#q#{mePedrzV}yl$0Uf5dz2EwC-2(E4|go_X>*_opmP?f)&Z>#AUTS74@yQ5v{!f)4%A>4V(1`tg=pz3+6VcVisnFkV=4wb!ezW+Y!4NB0;e0#?<DL3qF7xa{zY{6q?4HL>J+jC|Q&(RP@f#v2iD0lS{G*{H>!_@sHQl%Ys3>n#5{sHyRc!U6ZzI9EVr<jgd1F58c4=JvACf(1ZXeUqHTyBpiP<+BM2gu%61|Ly#fjy>V9QA{OZOoXHh85BUFs5;G_L8C>c5D4iYnZ%w10gddKz)Vl6;Xzs>8yezWR!vJHhfWo-Ce*zGuAYU>U;A5TEYOtO#<1mstnS9DoHGQhXy3*0nN0Ux>4+ZxVX{Tt)dU5PyjYsm-SQY~U=(ejgsY!dW|9hb&$6+>*FF4nBYZ`wfE5(<QqUj{1)*q!K9{%p9ZFx#M-Z)|O5&J=FJ2V}eC(wK`Ho#qO#O0#a{OBMCFsH-3t>r=&(p~|sF%#eZ`CW_IBq-5~gXLh&5Wk&_ZbPz<L^XbQETS<8UJ00Q7oJZfYoh+QkGX^q2HKk-?F3CdT49mb4XOhsp%6b=2AQ+RoH?SlsEOJ4DvOCz7&>6G<2r|!!}_S;k=4XLm=w>kK@AbQ`9c%a%7P>W#Ao@KyMLWwwQO4pF4mPUoF0J@%NCxBtCULmQ&Bq_OSvoWB5116W><M~<)T&4fE*`wPI7p|fryetrI*p1Fik#^6jUbeoh))~x*$DYA&XuvL1U+c**&QmkXfO){q+q^I4C2(=9A1_K@iH1v`T9<j|ifApj@boxCBs5c>$v(c^;TTnf|4whQ+eqwrU#4ehax|<vEI%jTfmx{Yt}dt84nDA!o#M2SUZ7e*st_K1A&ss@L742hUTz8rudqq>|DX(Ne2l=TqX?JI~LDacV%W*}5qJDTQM#N30Zp0$mYiw($#p_Db5rNo3dNa{-Ud`ttWyKNus+-Dce~GQD@`RUV0L%^NFFKUvYo)!1*MSFnGhpv+*X{xKGW;$?~+TXvnz$c~6ig{3|49fHA~IfRKJiA=|;r@E?<&Ab31wUSTXn;q&adyd1@^J;Kg{tvG(9U6v;5}r7ZqADq4fT~rMdn%5R_atxym;YEfwkFt&e@XHzze?ri^64eE`Nj<RJD5utdA2BU{Le35RUwz=_vOgFFjf%q{OLG=PzIlE)%%u`AmlmSXJ3Z^%tCBl=ab6_4%X2Jw!I(5VMp3RsI4)fK$)0oN(S1RP&^iUmZm&=?G&=G&9w;tDRC<lDnke-g}@)M1)j|d0u0L`Qjz1|W<P0#iub>n+>k)v_RYj853h0K`$``s`&cJ}wfaO>alXsJW93}f9v_lK`&;@T$)k3zpsEHRORtf)<ps$Yw-O%0w0SGrXHM;cz#mq2L41OZfl=IXX(3($w@Z7I%7T?X{jbmT3VCHU>#<Et#VeFypQRIGA2%I;)3tYklk$OD)DnqZeY*fgRfM}LztV<sZQI(yJ6sHRvJ%^1Wz_pxdS<*`VX~PghSALn0v4=V6!EJ#S!$s`D!IS;3rTXcqDFgEncMgEsHbA%H~!Udnob^q<=y(1r3dMK@pWr>UgpH;3R5-`*>#@e;j|m4VMc-?E}Gj$%XM@4j#Dic+Xk^qyu)Iaj|ef(U!f5xYFllHD86Q>vyO=jDy=7M4pu(WXhR|d35;GLk*kuT7B>{|%0cHfycr10<{*|+Y(lvd0gP81#7)2X0`*tArW1|Q;79b9zeJ+ezcikc-!FN27K=D+DDc#E2z~{?%!|2$BMydugTMe_5shcNXY>^@;V(imkC##nB)2nK!&F+(`L=dtPN&K`Dz&n0g%+6+B@D_CwIi8e>sxBg1;s=(bBXVvkBSEk?3fd2svJ<18q(bJ>d|TutLkII5ZzBTrHLFSv9wDU3db4*IGhAiYCuS7N<m;&j)K8iQb*7!R?oa<Vb8C-x;E~W1G_@yZQ2wRIG7=y6p^n6S=@$vrgR6kqPO|XxBR0Zdcxx7(i)$sb!wKXypaqVXG5u*w)$3IqD{akmp&DNko<nk?*o=5+%uP_Xv5JK7SXKh?iYOGYSXAb6BiiqfgdEB=B9}Q3EC720)C%}FpMKIqow_8VoyY%Bgp{sc7nSrotB_YRd3Sgj8{PlM3_bfd}Bke64hCfIdS|kr6)VV5`?@1^E!A3Sx#y4%;xP1PvOG9M7S9J(TBIx<;aBQZ?CN>e>9@Iea!A{v#lECKro{UxdOUeQ_rxeUO<ei&6M`dBA{R3$Kv>OC2UNI0Mmv{NsH1uH4y@?L4}zi7=>z~<apN4^!qZ5yjfo%R5cfqz-mLx%uDgjB63Lmo6D1mImEwMfL``!5-tD{IFk&N;bsD$ig3L+qBP`j;r0~9)lb{Eq?_?O#aMl-2bzYYp^SINhb>$_^pF+@f;;-E8Rj$`(L3SGPUOXW*Hia<MN%`!Pp*Q3k^)a(7rk0_y#|wMKg&$J*n7U0uXVj$HM_FCC!~hS{1Z%3U#Na1yWl<t7od;^P%WJzo4pX-BjMJY*G4CgiBC+*BQo;A<g3*wj1Lf?sU@_)Tcm@xE880!*yTID@OK)UW-h0{W@PL1!2!2IYL;X9J<ykWBh@%4rN5~{?2{Eb6Lw2X2rOb{0!wu^x@7SJjUKj7Rb6q3e8EIOXUYz^0c&zgz0{X@ZB|7N=u8pX20$RrOr6R$NTW44FKlME8QNCrz|FgVp>cSBbr_<~N(ecZ&Eveg347dFg2nmLz6)K7PiZ`x7jbQ)Jw?V@zLfPQ_an0LYda=RJq~M;@pQzOi18+7ARxDxk^s`+v>&!y9DP{|qg}Af8Y$IEN1D4+p0ky%fu$@4n6Wk9ekeMI7xpSsDzb^xxVnJ)MTUyHG|U{Yf$6s-Y4l2xH~ETusV2s)6XF3;BS2Kyv3STQ)u))xkkxM!FudY8B(=@Wuf8>P<HBebCE*1~F{F}OaC^2Om%(^n@9Q8?fn0YO@Pt_jE=<VVYBhKiyrEWtf1Z7i=R_Mo2N%=R?D*HAl4N}LB^Hs5#F$p*cH&;A@q?0cGW1|`lbP{Oupr@{@LJEObQ>I>gaLUF#1O@)A%<t0^8+kum=Fa(>X0QS!bS;u1Udm#$<W54L`~3JJXzpP*gS023kuy8ML9v?p7&b}${$g++RvPQd2j~&(=*vv<&TX((r2acjvo%%Ry=VG%3U9UYB>}4REe-A(V@Sge6!N4!f)CdZh3LHi@)>!vMU0wkWE?8QLeubHyug!WMdpeL>GD7Ka<dI&hOyrP!rZh{AKFb&a0yUP1YGNpK7ktuS+c==btew<T7I#=cm%%EOI>q>1?c16$oh~Nv^6p#@Pq2{Ac-9dESJzyy}+;n#?<%X^?r-yesC0S`G%7;}Zvi2aJMq<_H-<JoO6ld`oCN#hbq%C^t^5Tay;PEE)7JlJFO3Ex;gp!+}pu)f(>~JTF?-Po;pT77hPeFoyx>b${BIiI+!>H#KcYr2crrSJg>u0b|yEKY~H?&Jb1Pi^0hbv#t3)W*_!)BUUHh;xLI4G4{x&ymo_O<a<4#2ytVNmedNEFmI)e*c@&Y#6~FjHZ(4`X2{rnNT%*<>UXqdVo;g<2k8xJw{rFKR=Kee_npioL^~uxPu&7(uR9&}_xH?JAqe_pc9e;LIEtC|b#a$-2H`@1;!28kzC<-oj}1#`1*yg-8az@D=`|Eo<f6-kCMZ_OSTe1?53z=-clgNTA<Xw+hs5AQEVFYN6Uh_Lce6lzjev!0XDG4ZSkBmIy$ecjhMXyt9v;NgngnnhQ!(oqltMHkdkH_KEITs6^0||q9|{;dr9UKMM3@y^z>viD{Mf7+@~L(!G>`yV%I#RRoW>dN0Zi_s!gFtzq0<u^Adb0vDYshE260MaODN$2yz2u*R7Wxbo<^Mc0{#&((7L)UyRo$(HkZj0kbB0=aL=MeRc2Smg+%#@LXd1CAC{iNUFOTmp`r~SDqQ2nhC)4XO*@?Z6iNG2R1JX5A{CYd>qXl~3u*PbMRi81NL4i8RBcH`c-lxO8goRxvX$!VgY`RvZu-r|%8FKo0N2vv7z^8eV%lu7idj+UU2KcX!BEUAPDs<O^H}2n8r76Rgi!{h9vMK_s?}2IqF0c}^#JR9Pg-#tCLvj3G$yqRcw&fV)jEka*N4*uwkKJ$)%%itfB(s1PLGFyJV1@4{!h(5nLQZ1OpV4Df*xg{7GQsEUYI9xOQ8$9>NW5iAY}j`Q83KlY{CR#C1KG@p?Jcd5s%wuX>0^W$ky%>8d${#l&~$-Q$VW<CuWROe`?;AmvkTR9@7l)gVqQ(n<De=-r$v8>Wv1KdNBgfu*9qIYH>r`pgJ6V+_)EsC#+9Zc{l=W?YE~F0KggrvbXKYAP~T&-4x5KORo3oR~{06jM?Z3qdaRl4sw-y4zwkveW(=N6P9aw6n>S%EeXIZO2h~*sHr{H$*$=-?cx2gRC{&^ujcdr&dTkrqUH;u1kjvF2Np*^C7i>#gjk(TZRd&s$Q}#8ee6o}X`OuomJeyy>A$QYKiY|WHjPsyHt%e;zMAKw%NemdjyMdL-P+Q|a;;f2y}pdl6*oM+z}0m2lf4sFsJ|S472jZIzkc0-T1L!)7s8V7%AD%2IohPoQ6#C_;3u+JzL2{D@Y`lAstKkO$SK9z$r^-PpcOH=<y}8QsYaXmBkH!kGIH2Iq^0S^xqHUYj}@O3)GhaAU%L~hiqZt`&1ov@{1E%C1Ugsfw?z)2<Yz9atsTpXA>>M$sI8rJ9rf$Al-FXz&^k)^6DT-#e$?>l#P^mAplR>EETdK_X7gXy7-k}#9X{3)iq*Zv@1=EE!$}|+9@?E#X1D~Lv9?41nKx<DYaO{Zg;2M!x^iAHRh#0tb5U4q%`_%5Xp84!v@}YVmz9OaU21rm%*Zi)LU?RoCWGUyig>a;n`BNHRhN^P@)~@F|H0@fL7PG*p+;af=oRc9kmI2G&<M|1Pc;ca9RAe5y5ONSC^f7|g3YEqUv;`IY%O^lD%Y~#5hj7qKA>Zj2t<gFjtI6`Q2~ALo5koD^j(x@J5N_DH24M#^?@tgoYr7WN%<>c>}Rt$E%BP2HT}Vkxk%m)$Em#gT7pBMDD4l*Qo}uT+FcHHebD)Y--CeiRd$s3_Cr=ZObfxzR0!$n)w+L7>bH6MnEw7fILXbSEGQcGR7vFG76!z~ev-P+%c7OYu^9R5$B}$Iy~R;drSYncTVYFMrX=)xCP;4D`TdYg7#?r!_$O=H-C-y#fpegHt>J?{8^_kf{JZps+-`Lgl06}x5vPi}-tGh!&s)5e5Dwvqg-z#x<@WC=0%XNB^v6f7R#sWcH!fqnSlhWacI9~TZPQ=q)90@ccB&Ly;k$TDn}n{7NXD)k(4em>!N0alEcR7`QYi?14JUM1-A66@Uc{>F8c(OB-(Fg8)W&(@8-F9iz#6LU%EpQgNEfv&(oKob3lRcV2)6kQv0}8Z7L21b@|X026egQi6$qlMfD(;MbS8rz4bg&~*b^w^owAZ}f^R4ma2Mp_FhMIi<0N;poaf_|8bS>RoF?PB4J50^n$`lVB%{Ra{kII}`W}<r3K*9`!wDb`QE1x$`W?lP;=6-VmUbY^gzUy>w~K{l18$v!)s{JfOzS)F8ppIMvaxDy%j?JEVUe*(I@zK+Q(+$@<3^9N6wyG0%+bfEckeb96hYP$L-E>T?siH<q~u<<U~|I0O5Z(AE`MV59n7%yZGgI>{-6E2Ma7MpTqTYQuE<uWL<AsBdLN^@wUwYO^tqpTc${Do81X#1+?Y9(*~>t@*H?^+Ykxq<Q&#aJG6+jN_8<}4w&0gq8MPA#Eyoukqhy<kxywExmGp`v8vEPik8}rGiNd`AY)zMyB#;QS;crKmwHApytTtzhUw^vao^b-2e0)m6!bJjv1{IYS%_^EJ0&VC>S0X3?OdnLN2EI$#VU{sWDAKz)Z&mSch*}JTr;{;#OOW;lUwbWXFX_O5U~hzx3z-zMI>{E`Gy5g{2W+DV0@FpMDpZ$S0(upxT5HO!HJG~0CSC=>eK!2l)|i*@BX0D&7gE8FfG!TRn<;1b2tgCM$~z0V^W&E7N5hd!ykN9;B!@w;cJk@6PFh!rvg2NC6KIIo3{`bXzrv}w4J_YIfgOc>p(u>mPfCjGS;Z&YNFg2U2ze1KN$Jr^J-3mh&F{vi{pj4M9sC+ZIHi>3BWqgzm6O4NHtmyxS-BjL3!KuI2%`9$IFJ`fT9pDv*ati8njRHls{oFBnpjTuX+R2mNfKeg<if;lEtkzSCd(P7>58TBpL-<>mQW73fZ4Q^x+&gJt&Eiy6RSk!(|U4*ceoWyXa)b*W#`IZr^<6qWhIhJ)s0q11`+|OD#(z$gPkmpgms)(moCBs7j$P0C=}HKyM|UY9}NT`$r(}ZPlF_))b4Q=8_z7GNXpeYd<77urOwG3bX0}lmM+eN_qZ*IR;7?;CrH444rLRJ3Y}ofQAO98O6#HbZ%GmB{I2F06(mZEISg`ULg<*O)YV%cxo@iR=}0TZJciDFj8Ri$O9HQ}g40~cPi<{0;oz?aGb+uPTk9`Vw0yY!;}M=jj8e+-Dht7C<D;m}vrfXIiZC=GEG*DxzSjWzqIO_e&i;@FS~^M4DM(Lz!Y(a&VlC0!!H|d{(5RO+^7Csc&rQTX+&%Ch(TjkqXa+5^r@6FJqcl8{=2hTRy>-Fu^_4W*-S*wfG$JCnPoYB1EV7sbJbCX@hzf~)`Z(KEHPuQmyycpYGEtnE8i4osfC3l^I|{nhza5)1Ty|64*W`YyQcgI`cC1*Yjo3bF(k}Q|>!e88DoTPilsDaCq*VAJ6Q$h+fTkV`--NV?V*?PmvX=WnY+=%%g70rd+y<Q<RVwt*5@pEiK!_=vH%(b_+WiBzt6F|bo1~Vo%o+)uoL2s<9)@0XQ5m)ZH+eSRQt}@J_Osd?vL&mQD*lF^eTTW?)U?6Fc9!w^IrShIx-Sgsa^HArw0g~IMJVGx%kz2nphk_9xC`IqNZGgSay5%mQwzh;jPo~f9&ygLMI|yvnWWBh<c9bjNLnWre3n=}n|Y3Uh4fSLsU|LZr@AgQa>tq0!k1w0D<RST`kNh;lS2=Glgi8W7MYYM75TQ9y|Jf6?-f4e46nVXi7p#z(KfRE9&&%_{H0Euv68QHg)atBTxy3BL&3Bcs;z|}iD0oznuE4lOHEH|wp8>CGXR@PYhTRFC8n?_w@G2Z(@`pZE%QBA(skf3TuTNSQIK5fC?(OTN{msN<dACYu0So8Nz~blRM0Yu1Q78&`rL3HlOK<5)lV0=zm~7FJ&b#X99ZK~FMEv(7|=7<FtAHik+;mh9?;FIE@AHQEh-gzqg>@_Bd*K&5yRvpW8v9>?yoU<fP_T_jxisG|48NS`xb_J%I_I!YUGZtqHbp1eNV5fL0C_)lsVU=KZ0@S|5)%W?-O2wf;GwO8FK&kh8FEen^fol2l{Xgxtx9#0Ko=DCta=EmIJmusSNNks(?k~w5ys#0_+B8I-qr=b}g;g#<w?&bc@@qN8ixqGrDWZ3m*vHX)%bCQp>kX#SIk4=V7M)l6BpTml)YcB}#8(r-K@0VuVaX%qP9QY$Fw?&uo&+a;?eWkCXkC9T+EXm3lw9OzL5b=qaWBzOOH?9srJ-7;p68K$DnEmbs7{nh?<!m)gIfS*4^&#TTw%b>66({D^)`)B##wI1xP%k(&bm00005>U*oOJRH!U)3w9qR$S+q6ls0qTCI)#___znesTxE!#aKCPBO`q(wmZWVkip$08!;P4gmuJ{s0p+YiZu{b^P_We5uYRi(*Od*7%XI$Ph-25Ax>9&DCZ}C0m5+%Bm3E7A4~i^E%orkSF*ia^|fhot&(-&*RaL>PJ-!d_dG6PmAvJ13l|GiOeX!&$2yH%al5k)7gmJQAo*9`~JoFoReU3yz03!A|fF|v{LO<*-&*XznY!dnbB7qnP<bJ@3Do``Pj{7N^@EkW1!8H6wR<b;1)tgS?2C8(1f0bV_&Pf7(FH?*90@x#cH0qnu*5e<8}+#)qPC8_oR7ZGN%vc1AS7;Gb3T|Ef~(Mu!k|mBY96tXQk<3Ud^0SrRckxi*7O^PSc2E=SJFCDR|(lnb}BABCsbB*0i(EEzisp?y-AYy6<||m9R~g1mh@FSTOrZWGlajk^2&QKaZLY%Hssu7cyj2FlNS+!))DCUnbD1w6^(z5x#8dS|5NSQFf%`^4r}ZH;CxL-Zs;=@nAI4k<9zOM>eT*z<F@yMg!s?JBg%FHrKi7rpj(A?0R^(_?f2B&A~>RNSdl9yIQoGwjro(Ys=b9k^B&PYjeYsiS2pNfAw)&Pg?kE6++3M1=}$?IV2PEy{2EE`klO}t-<B3?-VU+ZI%%tP;%;$Y3q^J*U}_mtfmIj8FI%twNH{tpl6nkx#-I)PEdo(iys8=-!fQlZY#cAj*;Sy%MCuduT#x3dTY_2RM-SBMvDz1A3eU-?)Z0qvMn=Pi(~hTFtXcp1hkx-OuIz&A4BF;7!pwxB_%D{9;b8eq70t^M}JE=F}h3k4TUhb8mzw?!z8ATg{<4?ms{-|UouH6-Mu5^-#GN1WKY=!-7>X)5!QBa?|GEkN`Uv|b15w)uK(4SD<n>xr2Va7mRi2ZbL(A0go?^~^G3JWyQ4~e-|mRT?aew~o@X0chw9!`m8j}~`oxa`@DQVNd5WS++NK_S*Z`<GF>hlwO4go2Uio^<cx7o7B*0fk-lsqyR*UY|A32Z?eba*NC>9WeP>a2=IN_?xiVO>SiSn@m;;yA=%Y}Gm7&CKu!<G_;)_E{7lBtY%+`Eg=rcj<-^=8UR560K=UD{~~5)PRA{T~|hqyO@u!K_jB8uRa})XaE)Xv8VxgJeO)S*zV%auu^$FW&bQ76Mmd>+!wHUmU7)>o$@CH>1}oS$2EXmPG>x73~lEp>XkWe<QC4*S*b>dJy?T7)gE~ImBf5c9apmm+>MSdL%a+7=~dB-?C_k3cPDfwXe4cb8Gn8cLekPW7y7?e*f>b<Nsf{yHWJ{<o;siW*zO5$IHKu^1+_2xDDfibZePUK=>(}P2|nZ?D26@CGlVU@ctsZgzlXb_xEpCQIX>?0)b&hLxtV}l-8&enz!8`0fR6A6cmvMqyceAB9bRzj>vxW00|HZkb_DChiG(&Mk$oxi~@`>AOHgcgMkJBsuOoTvyWxF>QxopMSrz}=}Rof@ZlRl6bAJ=3X9VxVy|Km`{<;|G;nsr&#l$O3?*(+X)5k-*_jbTyJ`{&zQm*Mq>EM1qX<;*?Gm=CK#P0DQ&3X>fA_mqdZ1#sp~K|T;;JZh54*Z9W`__v>1o$#VeZQo?))Ze+S0mu!`}2E>QES6j~yZc_dpfiO<Y&Quy8b`yChpzcd<jeJ?|?jSr)Y32Es;I<@CssGm<UqZDfGn7!>C1bO0o30ii@h+G66&ex|MIv3&#KYt*Vsq8iCs``Y-=xB+|8ws@^bXA5f(b=ktAF&#uY3UdR(*&UE=InN(dKLSW3W<Z)w<dqTo4ZCq|h!6dm&$D~j3K-<Qu(}#vm~6P8$iQR_#XiBf{ZoU0+35~SQuitbN$nXewc7q9@o#{@Lj@GVwX9hYmCtCHgJ-D(4!)4eh@nFvwL4?5xk>NK1{f(_<2}<)HyX3Wh0{JtMd=GEEt_Qftshqbn#8MS?oJI4eks;xoyXe)=Lj$EPvcU4wLJ6}S*KDmhff^^V)|CTJ)z_vI0br+IMW8%^n&?KHY9NNJ0u<yaMw)YHE+c|@h}MkU6bPh=r_=Cb#fzQlGXS5Nd+84gGduChAQ8T%OW-<GHAiEWNHY<h@gM}AqDWf%kAsbufb?!5+3{zGT8SV51ex$*HneDwW;uxg@6d_g^R=mb9sqi`4DI)k!akC+8(gdwz448ipDyVH9}rCn*$D~$RXG*s9M78;eQmVKlFC=V4@Be4U{$r;PayEMyaWl`N9(xO&-P_IBGw5ao#M?7&M7SbtAahv<%WnKv<!98fiUu)~#fsi8S$H=-J_D+{!)-<MN+7vDtHT93~m#Z?|C)&%?-%bDa<Y9;)%OXu{mOq2Fdra2oyNR8aV9a6?<x_3$}8Fza49k`dA)%VGq4jFj(M#I`_kIgbOQ9%!O?#P`Q>>USHJ6?eHqk2B!H6J^f;-j>Phx@oe(EN~0hGL<&aEN7F|=D~8Q7MoHj3$BvV4IP~br4$rn$GZ>)-*cv1g;;VS=g@UFb9gOk6R2*p7iO;>JbY|5&b!SWz0germy!%~u`yezvgy7;f*cR4cvU>PBDJ!vqsf4e5{*wWGARvFu>?x=Q*fTL>hlyunwvV+!Dtnsh16!$Lo#bY;7C;50B{0H$oKk*G^cnAb4DXp`RQ}{pwFlv)qRPmZe)Hv{50GLxj(>Clg;#vDo;G#k_&sdm&w!YD{FF<oPoeT@G-i7+jmX2B89MITqmi8Kqf~Jl71fyd1P}-QLisuUSkGhGx@d9M46r@t<nAh3U_KE&(vCQ*m!gj+&G^eM`SBsT|nrx@pat2x?*E5{kk381%>XwkC>n@fiz_6q4=IoF`JauvJ~EWvU@;Ia>9tVEY<;iFlNz9g~hvdX_Eg&v*_Bg5^{lo*baR{VlBVLi~DiQlUeD9`9JDa!Am46?FS9j|93k`2o3i=+wdPt*w7ayB#ibjHoRCeb-bcz^_@M5Xe}9*^D;xD7y4!D=Sk-58Mw8DbYn2lv7mGzt!z<2g;Y3Sl~WJ<G9d!#13I`J<|*U%j9`2*5Ctg*;sL=prcM=ta8L?CMhXZumH6I53<^qBIVu5yke~|5Rt0Oam7%0O6oDNF3%t$|1*o#0^OZGHbI124c?y*jO!6mGwQO^891^k(RhBdEfnaX@gzB1R>%dStPC^Q70nkp@zcx-=H~qTRPXh*U;H@zsfDI9D@QIj8#lD-!Fu+@nT!z{om9Gir9y23}xrLidcL6KCg!z_8K<Fk2ZSnnH*Kk!4mk9>Vm%K|v!jPE6bE_Jy+dw+MjZy9~vxv4~c=K!<aoN_GNESQ!RAPe;?(Px~1^25NRtkj`pPtWQyDIoA)BYX$2JKmaz(oY+M~^rY_yXLm_r)Qisx^uPGS}0sc?l7#a1{@^j@j?>z8WCxcn*TH$hk@OPahTcw4TUl#97v?;T7kN=#Y4qXi(vj6V6c^DQ4sK_mFU43V#XhM4CnZKWSS<nb6+qBu(3bHdORuJ3ttIGDgmt5xxtzRhH!f29tfa)>wMtHpy4WtWn_y&@ou@18%JbHEt0<X#R|wShhZ|EbY@Id5Ff$?D_Qlr1t1}%|=$m0b<pRxz-2phKl##sSH-rI>nw$p$6GVL6`;H1EvS+p9YL`l8GJnKea#E6^iBuTB{2%>!9sdDL2@R#{EF&9ZcHhhu74@bG!xr-FtuS#jXlI|IkBxgOS14(k~kFG@r1?0KVJ2RmF=pl>h{BMO#^$$!N}(aWbC>LkHIJ;FKr$+z)3BJXLgP92WvtkHBv)hf(1U(?kq+-%pLCH5zl+Cyp>0=Balf<~D*p7_lg2TjGGxn^k!6HDDUhm2Z*P_M0Iy5^g_s1EZ{%YTQ0plJ1dEr}#)V_OO0`@~9~B<__C?I+||vPKrb=uo?y*fV9w$><sB>)$EKH<UztQ-SkgD`!8U}P>N3_$?mf1xGaLwsKMigaZxa{t06Km%b93~lnw>|l`l^jwg4P0I23=NGcU9vtSVb5A&wPeSj#N#niJB1Y02RW#NfSF>oBKYt^kU;vGB@aZ5d+!0(vOmeH%>|KCwh1IRs`iFF5Nwj$Ga34HGN6D*pwCBI~-q0sf4#=kM?1Ts)tqHay3$O?}Vle@#|!2u!1Buq9F?<5OT`<QU-2{^szF*|6YCRbtnh*Ji|@Y%%@+>}IgZ3oZKCR$LfK7=DC=B-*(_eY^Q~qZXPv#DiNwsh-B2H6%4ICaw{y;^-N3vycXqa+Mw5@hwr1CP!&)?$UV{SC1q0Qr$D4<OiRdsLiK*S4m<NkBnhEkWeU~-1&IF9@%y_UXP0pwQ8ve-L_jDoz)Q^BICw)(3k@7^P)^PbPY?9H!`JR$hbwvdkr;VNEG4O6#@(`D+OI8b213=#<rhqYJ5%qj<fgutqm5uS7yP%xI2Jx-C+bSSse(*ZSn}JaC#F(_K+R$s4_X<FHw8WO-A1~{fe3HA#vRMT(RyQ@?C_)h987DFTnvD+M_YNsBK$0Ms%!5B%*{>DucxkKP9Iko@*Kj;R}V(J98J*ykr@Mf8M$*fBal5(WHbI)*d+;z_0MU!U@6z&(;v)m=nbMZ5!ZuE3Xofc;yyS!pHiP*tVDT(L39<LdqfWx0CeV!C*!|`m5V@YgPd1Q9ERnE*F=Q{1<BnTd7HOhIwqj<tg+&`3CdcRm9{jY$02Ik0o?l=#4lc4jtvhlMxc3i1Rs6&UCotp$SAkNPogmaaNY!S_K|EanncWT%PCjlCYgaX0#^fo(ABLO6`q#W}j@Hq`gk>RPMM~ts+u<I==*101+kOO<4d!xlO!N-Z(0E3vo*3p_Ah5bYb2O8C`FAic*%LLjT;K==>DS1$)1+K!fm$N_bMqx)A+6r7yrI!|zFkNRCI0pgHY@-W$tNsWk0ul7SHX-F>sciEiZGdWDQWWJF4*yQvixZN|b%U@DR!3t=ib4=WmhW(6Og5XA*r^)qB40$|EC8iiR)p(S8kJ_M(L6Ru!LT*TaM9ryY&GX8~>8h@xO!WI>|A)k1DqmfLr2)tqw2M5vY%R-wDHziPBy)M_O;<04W4E+!OTHlL>oknwABojq?am-n%(Xof*V%{eZV1`v|PLueLD01FlS>TAqI<3i{#ab)@3ER2Yl^PZ^cf-^Y`Vx_SS<C?=g&+bo);}HqBS1eswwE*qr@Q3i%|*{I1wRc3Xq5#~=blB;aGG|LBxO%sN}gR`+g@dg=f56%Ho|ffbH*zbrm;XOiB05xEnViqHX8TXG(`Sn&se6E7@eZ}Zj<g0$YU2+C&_@+Dd!uAwUx#JdD0&YxaqkwYRT|rn^t)}X`g{5XIwP+@Ootja}iaPB=~)J3R<9Ax4$spz9+`QA<d5<l^m69v<@oHhXTNvEO2LHgCWUjGY4+jM#tgt*k&wS*1$nTQ+V~<1-Ly$hJvmvc**@36m%@@1`hh}DPbJ=;aG&RW0QAhAPz&M+K$`c&M!krjq#9bIg%6^Us1eViNTqSadZAIj~`qw0UH`R5&GXh;3Y4uM1$_;-HVC*mR+kr0KjdtZ-yC58myr>+~a$t!)GeX&x-}wW5Whd_QBnU%zk$C&ngQU0{IR-)%A9SSeFQ_^$swN)M%5ss&%qei@Emnq%xKLGsUxU#nEcuh)IqQIlnsCrH<jhzAbKEuls;Ru1WCn+;xh5l}!L~HTh#k*X00M`Y-sKmjsazuNoTosw$^My=bmG0!U38ji7cPp|hR~G3aBowRl~DZT8!g0B`j|D@EnoeGdyl-E?^iAe!)3huqT52INx!o7)U!VExeE+sK!YU+0*bm`huN;m>?e-+>{TsHD8*%!6<2i5)$-Cgw*tVX^YUnk7%e?83{kNZt}Bf>jC_cSO40J-|O3(FergcH|dh!d9G#)_#ru@&rOD)CaZ#lX!`RW0rCA5!q8j<5uhi6e=i9j|BCouoK0K8n0ORAZB0X6^)x)5h62<7`Y*1T(4v46RUIY;X3sO0zLa3V;H#S;%GxDU5FjGLY<syGh5k}$6gVeBUi%)rsv?LtOUG#;F=u%&0-=LJbzUVX#Pu*f0mE{(g(z<B4MfQvN!YC?w?}~N`ew-X;!8nfw`~cxSLV+BMwCllA-_bAb^cGVuFQ61W5sUgaN!jcX+D2F*=&9DJCz;RT041^a?;KpMlg_cpSxxp<A@2*jHR0{`|I+D1T%{(FGTpySw?KXs4swAsPtLDbYMCJ8zqUw8rSeJWWVYC`NE&$li$$xHZCk3GRdoaEkE-;ok4k_kY)pFF0gwZ=+O}$YTJapgF)O$Qb#TA9@$w%l~%%wQOmRJ(@u&l7(NhX4y5efDSskj1q4P?jLfcM_#koV1;q-<)kVYIOUPLTUG%=P>m^Z71raEkd169y^--+wn5dx+&0Jq2G?g6J0cDTB#m_(q(wm@^J>N3&rO$KlspGeotwd3*wUb910DdA$SwVib!!Vf+5iU~vIl{J1G^Xjf@&O6Kc?D8YYT0lr#goxRq6EnAW5CtZiu0J21ZuAb5-BAHar9qM6y`JfOm#MrQm;Xz<No^u67FJRSr40a`Kbt6T&<|4sc_nDmxx-tX5l~ociA!AhIH=Wn`t|y**1LPE1}I_8d_%8$wCHn)G*f?+vJz^hmVf(poux&PZPv8~Tf{{yEA|;#u^4@s37h`vJR6GB>Xn+klTYB`+b>2h!&}v?cb=!y1?5x!IuBKz6&wWlLr}b+%43ZGt&^{|r0aqkYcdnk;xxTc6d()8#gZH-LfIhx7s##kT>nuJX@N$ZmrYEfI@Np&<hkErY&jx7QxT%kV^H*VR0jO1p6Z)jB=jcn~8~WyM2AGRA|=9DoYkcV6*m5r);en2KRqtsJ8ZU%|(7ZrjN`+{%&JeZWZd9>D-mVGXGmxQ$7!t>92!I<D%>l;^)qP_WcCN6-{*fI9E8$zOo(;CM@8F^t8$3NBNUkEnExO9b`kys<gK&(l~|Rv8<FT${25Hmg9OKv|{PjWp6Vu^>U=R$X>E8smYDwPVh>=Wn3$tC&Bs<IPewno53GR5I%K4e+YrqdRg9iRXvpoR2FF7D?iYm%;TmoM(E>LX5v%`6a2-!@F3bP?Zr2imHrsKzWGIeKsx46k1+u3f{8+`m<!#=C`=2UXQ$e5UNtkj*YwWtry9O2oN3t4tgwkMqF%4#exKt5#2Vo;pip&ho(Zgzl3lgh305v&)|tod--U6g@&ZGfL7|O#A=PnJlt_y`u`tDU`eJ4g4<g_fOrN}&gK9O#ma-#7_?!PE5Osa_b+!@KGJMC5S3esg%o5W*#{*3__+l<rx;540Os-+C8<#A<N3=-NnLS~CfCHmM+ml<Tr_FA;F`uE5}-_Ng*US9H_FA|Rj3x2VLI%p%Zvo}@zArT3?fHiIA~-+{<nHRvJm1Ol~PrZ(;=98q}er=$IMAW44{q^y$xlIx{4Q;vODQ`L!lJ%dl+<P>a!;CZMBecMt()YZxGu~%(|%{%m<B=!{tzUafXA^817R0AP=mfxdXUC2NuMkl0D7^ah46aLfqD&F5YI%UidU+w4|DZq-}TzBT!<r|BX1CAsQNBYk^&_HZ=tH=dMygg^)ghR-|jq=$gE*1mrn3R<2VtkrK+zdG)hoh5eGHdA~`t++H5e09;qf2t%M=<q`%HJMu3D#W>13$Zru}<Uj8X7(Mr0t~S1FmQwnFeb}!kh_6N;ySlfKK?#Go?MyVC;})FskgA(4j<ag`_V{cy&wYsG1KcTJu+{idvWgl{UPo?o&lQMerZ3dp#ahGUQQ2^nYU%7`N%cp6r4GPYhOrjI>*4{$CKR}0xVRIgCn<knJ(79<z_`vaL`lmRul|GLOt;!3olp>zEyH_CqmLjOWi7uIA`(F3RS7`1vRuS?{&1NOub5HBa0Dki4T5)=@qiwZjIei>$Y!lVgw>^4)G87^ys?XZ3>W9+!jPC~-ErPfc}$il-(~#a8z(1;@1Y#O+~1r{PJ?(Hyy6TP-TFTr@w5G|aNhk=!;Gx+(VBQnT$?lx+#4FDIIyuin}fV!N~IodBbhX7n1augq-q{f5qRORS!4{{$=qBZ1j*M^Om=5rK~tEVj@n#-`rto(hU>c*n6q5g)qqnU8M;S^trb;(zZY1ZfWSk5YKl)n{<ZpRjW^hce8o3W`AX~s;;)~>kK|hmFz3E-Zw}4L{4}9ZPr?);n0t~|2$;#HV29h0KPgdvxU~cyBJupk;_&7@;m=G_Ml?^<=LRQoBXsB?gd+W{m?QMdYnBC^yapS+y@&D3d3w)Ifw{fh5p?U{5<t14atmSF#|{pZiu%uo@^)2ZMTntz&s7kGYYi+}4URN@7Qb7=$UfOLxIMl{K03Epbxc$9k@E%bTVw+gtN{(wNk8H3D{DnFKHdfZXy)RH7d~Y_E|9HSHk;nI9TL7WE*9czyW0Z!`|nh^%u5pjM>F-K-EfUkRYmY^_{*X0x12T9HU6k?y@vNkC&=-EUKwlo6bTW9W5h=YaC-;vwG>OVT`<RVjA@+LAi2)we?A3tVPw59Jj-RHv^I(&pAhr0k@WlYeviTduPCw^lO=bzDBzD_G8p&B{Xu+@yW4Y6V+*xa<w>UUmsF>Kp-k&gHh1xk3!z9!py&yTORc;@q}3FHPe2o^=a>*PjBw9l#ed24f=M&r+?25!)#=CM58(#bq23SBM>boM6B<K?)MkRz(V<Q9V=qw<R+`f06JMxyt}a>N)emwi+yPRHeKXHFX5;l(^Le9*u!Ho6xYLbzI7f>Yt+F?uWX^l2+{vka038rvU_CfO=_$aKr*tgYckIK4&a=t54X|Wwm5edZ8vQKj7Ke%t2ITRf*C(YU_|Y3g7iNdS?tK&lusT02qXLLm>qi*gnDL#L*?>=!ut<4J0utk0jme)%HIIMmprgRz+BM7|4Ny`Z2UHDKN}ewbpioSQ2*e>L*;d6pG)8)SZr_W`N!Djnj)6ekJRIbQ2tcceC~wtD=X-ERICH*WC~@447#hS-y7K}&6kxCmM~OLI#dtcUJ>s3U6C@mPcN5bt&r?8U%R-bvG=ch8j+5E+ELBy&+Yo{BoM}yau7(b7%n||CH5LUuMh$2*ntCwEUfw2)lX_O~-21TVH(YK+&yh-FzX90#4Is=|yM%X6`DHZbjRT)9`l`w!9}o#zJKhDC@2pmnnEk!8O+E3qzz45fGPpJt;122}BNr^PFWLvn_6FeT35+;Is<e!DEeBBvD2zdEOtpr(dF5>8WMF==Z2a++Iro)004dC;p@YZ*fpqCvl57Ya(=Xo?_S$Ftv|cyfeuIK&QHiCJ2`Fjm%o#jVAZ*X~{S&O2)t58X`@o?;aAhzOu4xqk#4khTR7b!V6E#o{M{23n&<<F1Qn*&bmlHnrI|N~trvFsy@&jjn27zi2@N%#AI8t17{4jdv3pi6t2DET>7V9n|^z<Ba1HzZWw@4&t>2IiTp5+T}U2SIm_2O7ORU%+#oC&kE<5Q5@44Iyz$f4v&8{^pQ0zU*h*RnCMi?L}<6yhnBa2HdXcclRZXT<~V%W3xnFM5S@>c-;iIfv-NUmfk{e%%rZGIRuIwYk5oVu=U;09WT8*7K+Y(E^JiR*~Wo0+6^st{P9SN39U#hA9kqvX+92`>g^s-f&|Xw{wS(A`&0-U!Xzne-Ri-_=9{1!@RREZgU}&EtwaV2ett;<pz}xf_G^_sD3eEr(&@jCDoEyD&;yPz&GU6U7%66A>2+mxH7;yG;6U#&EUpxUUJ~)SPY}Oi%ye`Y6SmbOuG?2?thGw<w3(jxlL?p*?1v4E+`lbmxmQw6)Nt~KYt&m02MNcjrmIUgx2Iah}t|~ED7V6pCC0h_o{i<bV#JL2*{M~l_lypA6Xgm0w8W^6quD6{NcGkC-J~gmJO^}*Ka$iLP1T#<HQ@`@wdZ~d=@-5N!D&#*GWt=^_IL&5Y8gzfHB_%yx<QE9`z{J$8yPU0H0PfP$OcgF7%G$%s_oV>f|$%Mj|nG_f9+<aq2kUG=O*`okc)@0OW`0P-pmdz#p6gT+`M-U08V(na8kO!Blsq#9E*0PbY8i)EbD8lJhSMcudcB7R=mJTmd9D@etcBUq+JY;|W13R7l>Gx9@JN5=Yh`v_?1&`aQ2e5K;3fNOoW_8^$1x*R^Xal7YR%7$%2Sh`ky%8jun_c<gDaImQz)lOdP+L{PLkJ-M-QbzV*6Vh};fmAbJBV;7Y|$x~3=G=|si<oYU&PcaaXDgEb3CuoT}xup9@;$ju3%+glrtM|dDE@^?d1qd>!izPiP8y3{(uz(SN5JAD~U@%-fN^=$7K}eFp*J_9<QO6donNLXw>Si@))~m-Z#VO5@cGwTz<RF))`DRN0-CcvCYU$@mryp)rx*US!fZo&blabn5K+~r0XCT}0y?Zc9?QDyH`Dxe99{~<?XafP4c++Cdb>nN;#^7msALzjkfy>)tk8QhQlT(EXh|TFI*`+4lP?-#emkbkJS8kTR+>oTtR!s3fPUq0e|2+Q5&i3ls!>t}%U>fB{f}r6Xr&H7spLvD?r$bKeh$jG~={Q{2Mm$XFSp+}(jFN*MBHPAMyQX#wDhE2Jk|Q5;WYO0MAx8^W03(I@$PWi&1WIjA)^EE$X_i#^;*1wtt<rQaBWz2!<CAW<4Tu2upn~FJ*nZ_R_sG^=F@ad9Ac47&nkb@Be0YLG*^)!V)-z3J%_J_UgjF(ed&KAtM+KIWlvO3qG0xV8F}O{%++;tsdEb%ci-07y9C3kNNIpSYw?b&4<i+roeYpN$IE%fTQWZq>Z6e$hp!4NJUcrZ%K?`pW!>`K?K8h#L*8M9BN6qcwkv|jk1?t)%A*&AoJ);E%p^iKTk34%u0`G$AWCIus14}@8x(OCzh{8T@tbX+ew`7}T2!Q^<shk4=#I+D^6XZ*#K#YOd4j&}s(ymJT{pdZfA7&wEte2Z|koxxpMzv#G`$S&*G`@yH=<Pw-7^NP(l{l>7@Xq(KtNgsMwDrG|j9l8OSB65+nX|D#)5yM$4Y;p_VH)6d;joSDkpy4U%RaT*dM-_HnNA6JM;%vkWV}(7aY!v4Z^E>Ad@%X`&q3uoB=s8I`IjrS2Q_uo{e@j1yDn|ehv)*j%V%EHv@9-ku*eryOd-m53BwV`46L%?Rqf4XvZgs46ptEbWNtu~(WZg-#eFXShszvEM96`heH)MaNY4>m@Xj+m3eoepl)xnp#p{SAZJ>>r^iZpUpYf1-gdK~mB=jvXj!ME!@IySdz-7gU6|PZ7{zRrEE<tHMnt>rw8{^_CS!c3<U#I=qOzJh|M}FA%%6>Sonu&P_1mMn^g6PeAzsnYz+*WCJ^?E0_%ciV{GKEpwnfKLi3mKe=Ggj9&U`V<k{;#NP$hluqL@NOHt%~;0EHS-6Q5xA2TuL7MeIOnzzeBo&$&nq-UFS4iOac1|1fNF=cqaM;?1KBg^ddaaqy3ZJq>l#R7;B|C5DoV`J^bP4+5=7O^&o%5IF$57ALGC^sz^O^;hY#Ty#^iMU2%|-ju~+fCS&YWn%l5AMDPJx9K_k|&r59g@dAF3io=jYtL^1P%jrIdK@JFM^ChD)xwsnWsxc_VHZw8~9D*x8H==P_%9OdxxfoT~4G%{3yeeL@wXH*W&KXqyuGi%u2|7%;7)WEXx!>x#;oW@+bDRR1Y1EHM?)Arf7DBsTRfR{z=^-_Z%?*<??@7(H2Png}QtE_M-XPN2x{toSKUX2@djgS!65aS1yK;rqM+{P#MBWc`PqpGBGKJny@;>9Q-|bEPzt;h<jXtiNSIqFW(kUQHU&Xc9rXql}<}<nG9=6SOV8B{yf<r+z=zH_--dTJIK@ee)McE&N31wW!i@qmwt*nQbt%5de0w<0$LkBAQ9~Wa$M@aO96XER1x>*1srY;?$7v?L$k`P$v=JoY@94A#oi=coYF4VPpV&X;iy-*G&@VKIK;nB>qekFI41>+1A%8v~1QZTM8!6mP5PY(GePi8@iv`d)`#Y$jaw9)d8jx+_jXaH0F4^7EL1rYfgPtFbuOKde~RCU^wGeBs#ct~xf5iJHwebi6|PWZwr0tbw50Tr_ru&MD-F2i8i`gHv<ho)>)ECurAhVo^;tKn=;vo&XGm5E@6c&tR~*bwH{r3KOd*gz|iiVF1uGA!%z&x+YgJ2{`pDPd^TB3@n_T-io5e7V-|Rv-DCSqao#IW?BlzjLQ=Sg572@gnEN&E#W<H@;437<V-+nPb%lZ#d-*9M(NNGw>d?XWRqe3UUpZ2}sQVMAMd@OqC#ymkW0J6Fs<E1=_ZBMtV+8^b~QpmO44dgk;@M3IfuEQ74}d%o}B1a!`f<<W?le`|kzt`88Kj?$T{XrprhA=9Cy0-NqU)`?Y2m*R)**&mnf3mYiqd;)-)-Xzi&MURycD)xaR2;0nUP)i#s@;Oaa?kPDVIH?vh%=%A|8hFyaYltKyjKC_xBkCtLk;O!~j-*(v(DBa6kkogxr6V~J3ZB+%Q37kB~6(gq&PGwJum^A$X44%dozGV{WrrGaJxWM^SK*bhxATd~zGRG4c@m-+n4N0E^dtFfcBTJSCV;s;yM;VY_!9VrdpH6NOa@0u1Y2`pIwkXQ+T0AZ<r8jDMRt<OxJO!0^Stp%<<x3pOCl`wWTrkFSad^KCngdsb0SFGQ#FTE?_@a16yl!4o+jSxKbU^Dip3>N2f%2LMD9-0GYycT@oUgj5HW#umjG4uRPI_^-Il<r-29__y)P>Olqy~nw`A?$dTq7LS(@ZNv{mEp#3&U?u$o_zHT;=z~3O(&i1^H5cY03%HwaeP7<gjV~Z6N~8CqxL$RI|DAwP$S2{{(1-42(5hEpf|5`0d;zKcu@?`>kkuOQ7wQ={7VYV$8^0Y_-SGo>R>%Y1b-;JWSKsrVyIKuh|G#$G$gQ(HJ(upd?d5HXt3{>lliXXbcx@`qHMaA?Lh0&nI4B9~`_RLBFe_S``ycJf?hrYKZ&RU}(zEE`LGKt1*CUgEqO*UrkWpGal0o+2i3_tUs_LX_AsGE5fmOV}rPCs#5bwaPsNTuT?P~qDXFm<9#H==Kwilzk<{P+|WmuB%EUL4!dL#X_@1(1N3UFU;t@_x22E3=)Vw$M8BUAGw(yw#rp#YjK<?Q2M&QR<uWG#Q_&U-T|a2aJYvqT&`^#tI$9(tiSj5ViWv$s6OTqFE1~I^SrC{xPJsG#VQ}=VuVh$Ka1cu7Kt<EQO31gtfLUyW*PG*Xz|p1d06UU&@u*4yZ6kleY{|E_?mypM<&oguQNzSpau@13C<zl9QFWJl$srmcqpH{ImSmkTgvk?*gA&wf`k5uneA;pdO#J-!<3I?~j{~hFw@4bq)Q`Co-O8Oaz-C+01&so6Fmbp9ZSQq0T2*f=uJ{@x*^qfMO*|zMB)Zhd;m6bX(C>S257s~bwk+&;dbJUSwzF!hhA$LO#fkb-Fleq&=g7ek7LazWb@ix3g3GK0aXDD+xZ~=r{>Tztno`QPHK(UuZP$b+=r#hFI1njg%WVU_7gf9Cyh?HWRI<xj+p%5~Go$>YPFF3!g|{EZwFb`9>Jo<$MkvCD;s&u@9f#NU|8PKobrl6C4Ys$6f5PG)mdaJ}Me!m~BHJz#hCpJ3O%d|XKr0XTUkmTF*)5RiVDp(G#6P3UI+`(RlMq`>w|H{Gfmh&FD^*1~!*ln~wFa3B8gW@GfrAuoe(1mH=wA7!H(^AzRly9Pkl@Sn`udeX(}j4`@t}Tym&is`l)KhKU3$12)?Xy;QOMsX7}2l^0$NyFGlEq+rq_Gb<v2(G!6IGmi`4*j`<1n}>82`JCkSFEZ(TduPkIIgq}tU~A0fH?H`4t2#Vf}Xwp$9#J#P*)wGtZl&O39f-Xp$q5ff5*13a+)<@L`$BXNjojz7Tu77u4M#*L?sLF~roirrB>Y(aF|==gDk$4UB4yx_%Hbq~a$mrfn7j414u%?_KUnKBJD+Hg|^!aXXocxvN-Yr`TrKM{;Zw##lwFySx{DIa$a{zh30GEtH2?RnSS-E^85+-w>4zqGy9jmC=5Aeu?tw|mJ<#X6dc!KsCw!qKzaaj_?US5IpAN>SYW0x?9s^`Ey@chhTJs4^%`dS6`5+pCiNlN?H`h4czbxjS>?1D^9dMeH&{3BMR1mH(r3xOt|pJ>+IvxI>iN<NhpV9fW}ZM?d7V7h}}b68T<bexs(6XUH-s>^uxIVgMn<1v!)sw#SmnP*{A?dv8s`b3EQcOJvCIv(SG}{8#WR09@mJ-0xf(<SWm*^0G!NT_{~%ikjQJ!f%;?VrwKA3r^=ALKcC(6{;Jt|9bLxMpBc2uD2OUpAi_M78SsP4Xz5>*5#X%;T-RiH{l~~i%c(mL}SFS$SM++aM$lSJBzk^<u1=(_XgtW84fm`&g(d{sgeq-ytfnrMO35UTeb(}`Z1@qMRxhy7h0MjLsrY@nR_-RBryVHm;oYb>(xeSCjUWe!5Jw{ysi+UVvA~+1Yv!o8CX)6ylFbjHiK+j;X)jgguj^Aqvt=v7q(9eHe0QOJLYwZDs3jYi^~e+Y0siXvEdDC2N|4YR5314z->Yi^Obeq={;$tz+FVvzZa~Y7a`p<X_gd$h)96_cPl!>YY!65*CCzJz@HGHcFZlN4wX6knRss6AY989<}>KG;5x&};h^tcn<y4;mJxov$I=MU&NRj_RnJC0?7-Sx3LxNBU3BKudsX`Fry-qPzf(Gs4ohd~AcfDrT01aS{Zt2F8>$YyG*3E<`RMa}D2)0&9aGtZM!!F5(8yg@f~?Ql)H^$yf%(4Mod81x+P~1w6>ZfzQ2vP2>T)APWs0s354YI922<&e@uI5z=f+(Qytba1eL*~v{70e=@7j6EVO2<98U)F*6$|vi&2!k~nX<M&yJfBEQw1m7X5F0%D|;Q5fXczAeAM!IaZUF{_<WYE+IKhn@bIXcUx*@_Y(;hI#%q|2>U(r{al|6Y9lWpY9>yNWc9{Oh#=?=RIZZ}Bpa)ZRi2Y-kiW@FunG|_i<{jIgdCUeOBGy2_m%fOmx)_)+!oIg+&cY8LgEtGge;;>bWmk~8f&VoN=88Lw*;<~TqJdG_c0cY*9e0^w$Ym2HDi-_xe96T_7vm%}3yER~&0x_|<{)TIBYQ-PI?~*RIDl#ddKp{yU4NzparpUb>a|umYbk}E@MtWKq@UAB2R(rcLtp{uYzAmV%9m|Xh=w-iZ<~+86XoVNmCSVJq5ml4!CV3pSm1Mmha|4c)5uIH5TnTgxX<p_HMf303oHOxee*kj)ex+JtP*Wt&WwJahZ_;pfNCZE#roS6+AZ%F)B>u;RB4+vL}THm7>u~4#jf$5#G99z<0Z)VHd3+6#P&r8_i(57hjB^83Nb<4;|rPZcvj{MGLMOST%Q#tI;J=p<-nY&*yh|-_f~rpqg>sqQZtDc)WnSxt<(VU;n4*E-;nAcg{bHNzjYuzu==1G>C;MAs!*Y0OaMRzxob&EihmZecHcQ@NU?}X7X%kmdg~PXBQqos;<jA5Q+3we3A_$DH0)}q)o_g^;tAMTf>_0Y>oX*nE0eVl=?UrtR_0B~h3gEg!Ac(Umg9vZSZ;2s0ea)hP96#QgOoSXQ#b*316N6c?`*)cK`fw*%59qYK>u93Jca)Fz-Fmb;jdg$Lx%U4+(jU!muV>VeKH3s7zi>)wqQp9gA`38(TETr-M5)mC(O}a4x1#c(i6iNECcPY7wvRyY-}bPMd7s`yaaO^`Y_RBtNC&Z-r$z*jA6wpZB9K(2!lYsg61TsdS_^`eem@t<p}>KP6wQ)iN|wSKsiP`3l)%Yo?Rfob;VKj>qkAio|5Z03(HGbWFEUy^!gja$CRPw$0NGv_3!?EI1i)smGCYqe}@em;uHyu?RTeym7!`sZ|8*LBoaZqflj4Dp-!xctMr4{No?1Aba{jEpfAoBLmt9*&jH`7Z|5Q-6zb;!2gyhH8-h3l(8OYZ)i}kCYB-Q?_?hW=!;Q%KG{Qb*!l&ciwE;b7em+Dx_FwJsh8h-xbQki^pMW5DJhCUdZpvbFgbBv*2$4}iFm>qq@>3|FDg#duk*vyot@u4QL6`ul-gT#Iia0J$_wySiCzR$Z<7I9tKGkY$>PTDGKh~$*Wmd9~y#P4!s~B>P8Y-m|aN7>n{y;RHL<ET7K#kcS_jmmWA?m{wYVfxxxXU_mXi*Y^dZ*&&(f9@jnazvN%mo;8LW$$hjbxGDAlgvp<nPQgoeb&Vf9xFeUn?(FgMK+=A~!qdm|n{XyD@jKMAY|6lDC41dJj&QDOjXKl${MUH8H(&wZurTh0;64(kH7E$x+_@K>&DHPkgC>92mRz3`ICq8E~Z(J2(b@*;Mu}#efeS0wgho^AAt>l~G0Mog@`7aFE*)u`$MwA(jr&i_H*NTqdOfV=oAT`Hwt|rk(iZu4S12It=Hg4p#FF&o<FMIlgo%o%t<X?9&EYwWXGtimu{z!h$+QEr>A@AmD*yKZ&+GwjtBel8=(4+8TQx-BO#pC~ryAz+a7s3x$uvJo+EmU0Ow4tH0gw`;QS^NViG$iZYTm_4u|0av4nM&IU+yk6U7zyI`^sFnmCSuHQEk6@v9$r9bQ5#Dz+}ofPeEIClvZ0d<|r8h^)N!3jX@n8Z(aw{90RFd15%IZs<SO`H)=N#Tp)Y-ekby(FW~KEPo0%dYe^7jY<Tijiqd>DXG_EEWy1r%T_u6V(Lx_%>_#ndg2`S^+^I*ws1lSZR?HgC#t7{Ts{s|IDd*7cptcg-1fRhO&NCekVDHD&&!}ykqA7*Iz>1pdZ5?B=g6gzcmqCD6sAUerMBogJcD^jtC;Pkk2}fUG7bgBN?*_05+91pj?1bd)kok<eJ7kpfYpQ>vft%%$7cZhdR!;KiknNgNGIzM?b%oB0{1VE_%&ny^6XjQzavoxWcbY%D|0S(j|MU3|jnKf4TL>G2j@Q1SKlVG%2n0v1c_>M!WP$tR$^9d;VmXB<PxS$w}^}Xs{iBpuvIz|DPFnH*shj{BH?6l0=oh=+r1TL2V%<e$9Vs8<_;2DM!&z@S?u?2q-jD;)vSjI=o}xR27#KZ8<;VJCsS2wrEf{Ue2hr5q8%xO2pB`7XNH8Au~#^)c5EhHurP5Kp8An^549M<-W+FgT*q#)dV$)kS4CBq~M7EGkXbr#6V7<s^_|`Oy)0uSpmrRlb-_cf!*lkQ~(|nM+AJ!K|C8ap8PJDUJ@-+M98ifL2~JEB`#<A^sRROBj_a?NH+i_5;dH{E83LCo4m!64OyJ+bZ?H~4X_YCLPK=*#?n}vq7YNqucYr{$--*^?daJtodRnCAyo&XH2&Rnk)G4RiM*;xKpVLPj*JqUyYRm`M+lT#EN(`cF;H?=O1s&A#RX|*@k#7-iHx}hL7bM4regdgN>ojz`-A)nd$1E^4<>%=@uy9hJWT0pTNt`<Bb%p^n8u9a^-D})wc_2@B6tLG7+Jp9HE!BvDA=Wl9FaNR$g@Q*ASjpcc=%ywtwAj)cpfI&e)^+P`dcM={U1~$H8V%=Y)7m(&p(+xxbscWUm1Au#ddXNO04iYhBCz8M0WrID<de_AwDGxwwbAjutHxyIpoEee&Z0A-fI)IYZSlVq3)QUkPu<>5Bohxgs1;5RJ|2p6C9*^Z^_zmbM7ojk^(j7^XIEkHh0u62Kk`*D%%r<MAO)}03cC5Ms|h>WFxOldYPA|S@Xd;VfpVHxP&FMIjk7l{XAVl6&tG)N@12o%#4<?I!RvZKt{1`H5AJYs)P&Kyyf(`FEspIY2wV(Hj<(Kx44j*_hTeLLCj5khE-zf)Ph3!{xH_!8trq%UXMYuFEwW5@ye7}^5{}3{BQ?!2BJKe23>wPYDC`VpYC)k8p#*?U%Yh;&ru%ZyF!-my>;FgD#2Z6s88Z-2u7Kw?)9@(kFJ%1c`6iH1XEC-a$6=SWvL+AP*c`kXDta`jE$v}TmJMDUZ}G?Hltkgj<ixTW3!fqdEJ$WOS2k!gzeU{<4{hatBQ&Z6GE88KUUBAIkj5ddID(3I)k+6)agEmtiK_(eK6;P1xsDNzTMRghJ(y+M@~-W0g`WrkZRN9L_oZ1G@1B+?P1$(xqU-Sg_0Wux7@chT-p|0!0NFrGZ~Awkew~SR8>CHTA_w<6ZX2I`O6vWd=(gUpL@)stzm4N;(aLBxFN`rqO<%aty(`vsIJg*sws6%>Ai;I?U2Bz(LG}$d9lUw|0$sOeR(*hReYc$=E;=ZRL>_*#k#Uq>l_!k0)CF7Nm5`!;|76nEfuYu7#4GjNuSC+@{T1&Ap0PmF<ZhS%XD<N*DmKJA|lv><<2Ok13<Kzb$C-MISqHa!(!I4%{=;?jD)C{yiKwR<dKq_NUT=T<dnwfIYmL2PSK23>2tJ_9R+%iS*q7BocWxAzD<{netRv!(Jml38<B-1mt~4}uoE_(dHP*iVt(m4Rq&4p^QGlYI0<NmJGk2keL}1qW+3(2S9M<19u0wJIn^4Xu%Nq01nJMCD-KYW;(wUzz05KP&1Fxfvqc(1iudc{c&uIK!09iQ=(Lnde2$fabx-;&=K*mJ5i}15aG$cixHnSjYUiS)XA@)^00~2*0WeVK84&2SXoOTQ&9@RDC7%|}y;91cxxQC7XQW!&j7Cip?E88XV_^Jr>=A^!J`p{!yj&jqu?l5G@gOtw0O&pWqVo?4Ocgp~(pw*^&?+%?zwLzuXJLYe21RMVta_hIE1T;_d24bRZAA?hFBeNXnf{ZCy5hekWIAFc!byvRI)aG#UAkOIe$u={oa*yUZz=B3mqwc~kT&b}w>f~M#g&Uy05u#u$qGuvWHbvoDI^tW;r1UTq7y-GuvAd2hqpl^s`qZWQX91%_gp!n_W&s2ROm^gcuo!5oh!mgHa|8&<*YmBGC*n>>JWcX3uCDYwoGkXZr9~RUiB@?ji!YzQ_OY{O<g+g5-FE_lZ^dNN^^CpKB}pjeN{?%H=g23xkk+Hu%)-a)P~k}7O*r8Dv5O$kh+d}xSj<UFfSh_fR@!t57<4L1wxbhpKb_Fjtx)`wqnit8MTk&mpAcJA8R8VP~i(=!@D%2RCPbW_Aaz2ckj~La;5(j?DgB*4uY&U2Rw&}<i-b?L&k&VQ(*dPpu7Ja?*xYDwro;k#9B*ow8K8z<Plh`hL%#P#9WuZpID7i_0MwfX)Tp`%26aT-DXmJ2t61#@>994USaJ`hQ%5nBSck$0YYnI&exWTmueqB4(aABdZTv$V4ea!wgO6eAQwT<j)>ccFrp9#4M?qu&hbNnQssgiqUw+zg+Hp{j(r6`epr!E3v<%jHR$KleM>?sd#9wz4!y-YQwR9sQMlTGSpj7MUIC;FaxVvBTpBUoG|>l1sI^^Z%X<4iL#=aFlZ3?`mWU+}fE`ygaXV^uCs=_bEIOV33tA{GOD*Qt2*USJt&pxh^=UUQOkBFR12usMo$7s{nyIttbRMm9C1_wX%U6v=L=rTjS0doPE^RbT>!vq7?M3F8lFk%0J?b{*74sn1MSo0k_{(`Vr51oq?6egB3W`d7ln3a4qk)pUYL|pAzeOb?zKwk);hARF8Zr4(2mtE#he9p+<6)i75UwMdMQQ0Mjz)1KLnZFGPK>zfosj5R(dyk(!c^6iW<X6B<bklRgdQPz@PP>l8!V=rc{3NB&O>j49i=UVAq=aBVWVjZtJ{oWc44}t+nklQZ@)oW>x>m^zuN|%KAh5iPb<A8KYeb8Z>!5M#{PZP?pqd^4b02TqUzZb!y6ciVv=cD-G3v!T1|T9Sl6x-*7?6_NLm*fbF#eh|DWCc(@_D~;Sj8Dq@%$~>Y3Ds9wHh}gYk_94Q7*sKz#DQvjoFwA{y8)CPZiZ+vaR!V($}^&pvW7on(s-MyOSU2SC`a4kUm9ofr+_aDk)^I0zBY$7r(!q$~uj)M8yTN?8I5LU^t5{V{;R<H|v`EN2AvqLjJ@+`t6$vFI5r@UyL~|J~N#jMoO#teLI0dWP8y`zqzMRJQGEH!@U9&uG`iti>uS6f!OabUZ=d`cNAt^v@eIVVl5_I#6&M%XES0z>Q;w#ka#Gtrd4W-|@HY=eBJdWm@Zyemf_mNr*(E2~ETobU!>`)N6T4=kzLF_Kec2_gyUy&Q5tyNV<3J(r8_^RuLr9b9dCi0<t`q!9vACr<9gfZY*97->G8ml_W2c<e#nE<$>iUftZDDn`FCNL`ThDsO39^B*~Q4&#PJ)se?bSyY7g_Js(c{aF8%AiJAEY^C{0+G1+w*F5f48i*X3%UVmC{CcS6!=f9TuH)dS~OiGb-%2oU7d^rsoq_VC*Z)du2%3I=V!LF0@@P<h<!GBc3=U3kjO&uIP)$z6$Gl)3uhP(@g7{d1vKR&9e1afbQJIaN|g>ol`U57OBz4u;@X9<O$*wg+=p{VBDC;{0}xoL$`PH6k(2O|S(XJ|+zZt}2HV49)C5CsJV3X+VN0dkkCA_qr?BQK>RmyF6}wom@fXk*{AGIgGrN(K5=)@gaNwfwAXvFez^5yfPPBt(LBV;?DYMYGO$LCJTlGDcjZDxyv-a!jMMMptpE0KY@x5iLs|CC$jCIGjpG!*a2}T;O1!OuFgadFjdE(K4-NhVM*Ur{(F>Wz(ncd2M2o+K=>9&vfdZ4((`Jo$aaA^RR$ABO})W#d9&i$jlzrsJLK_4CW#$rIN~#F5_akP&!VA0Rf`Rg<RUYJHZdaYJwnb(tH4^_<^cEa6maQVdr#7rJZfvXO;5%o!@#}N@*rBn@tJrv=qMNo?c1`3@t5{u<bwXDu74?Iap-I0z(DxK4|p4TLn^2vyj^>ldfd8!i-&8Cy>U-15nH!9A8NB1es$I#}$xfneMw6QgA<NG!Ze>Cm1V`WAZ5O;9aJe8d3KH1SFoWcSRj668iUYrU5W69T3k2hY(-S17ln|beCfa#W5ig$-ujzYBup)g7Sc_6(`r_TPm?d+L$Sl#VrvKkqwCEQ*jX|@xzlr;^-SE0>DcmPX20WaM<1o3zduklZ*=$-F`6>3az*pxm*DU5LPx$Q0wrW7{u=bB2Dn~xfk;7LKca{)rH?J&{RPx#wbz!?S$JVLr5DCesJLM!7l`?Dx5nSd_`4|Iqpu=mDHO`_xg0ht8~sV%w1BJmOE}c(m%bMvfI!pH{bcoZpxoFtfbmDZvY4g0D~|96c{9tNyPDBEEJ5>EKmFi8f%Bt+`Ki^y1<gP5;hLKQ@YL=%=9JbHS6^9_WB2s#tk0me;8gDt+z0eMsI%RCrmxPN(fvE@X5ch!4*+VOLR1k0kX5p<6r_yzkGKNCp{7RHmlLDr_fYdMzJm_E-TKa_1vg>RKJNwdhaIg6G%X@P@O;2FL>daFC;Y-%6<4B!j>Omsi36ARE~zEU**^xN$xB{0k@#Sm<qB-Vh7O(ECw@p6*)Eq!Pv5rh%ooHYvyEc^F?#=1i^(c?zsBtS1%qkYwECA-77SNU1u}Rg$mlt=AMzAaJ2ou_dL^NdS^}i?HSbB=!RlJTPhy$OTQ@DO#{cqTTB9NCF6GtP<H@IazWnEF@J>U%(DRidZL-%WQ6YQpPR?O`^c3P;l=B`jTe&4sSXG*yBp7(WQalw64z&kU|{FMIT-2a)@<^vo_d7lgm3ooAw{<_(a0w`?R=7zNSH22^EOM>xbjEDajGWOM<$haJe+Ig+Afq%Wbp_pZ7T|3&+6rgavn1{1r<LFitox|Ajs<e@zuTbYEgWjLR?QbnHqn@S%eTvYBijeU9%WqRdjcFy?dVG=o-x&hj%H4yVXA=fbLv1e#`SqYX<5rjC709r~-UfoHilaiS*9ps)~WGI6DUF`NVR&$BzjLJ-KtwR>(h*5c2|B?9XFMqB9kriULmRP^{sgQpjb(?!JB(DFhSbz-2~zHlvVMCh%M1zxz5#)GD8ofi+<2E2!it-J=5}-K9yL>%~CUgB6szR)JGj0u|^i^GjnB_RcLivkZQSA~6TWVX9NkO`Rsqh70|Ht|H^H9UafeA%osJXtfz?S7yZ!d<G6R&?7wnWzq0uQ<wJ@*EJbihf;s`4VSEg`qKzkc6&x8l0Gm<qfTOoUv5<cNUqWL*uVGjaLO>AFnuZLq1EQ9bNjKJk82QXBnb<Iy=u-+pJM08Vi1dyE&P@2o->$T-p^esu;<lN3tAKXweP$#-{ZK(QDYc1(Tgr$Y=U@26yF3WMeNZ#qd2o}6ey~AB|g<d(o)@;qjt#ZBW8^hlreMR8P2j>JNFz<^k<vNvn>#B?+LhStj+pRdQ|sC$f9g7-gg#K*>Cgo(xXy15sfKT_Q)6txWlrXXQ8B8QTpk3p0KQC%h;M13am&QBwE<Y`;geMhe|U?+plC1ib={VIM;f>KX_;Pzk33pM@6)C=}zkF)4*o88WPQFiZ`NEZS(I0;7xKE+r2#Gh{+t7+NXba*A*2#OGNQM9{Uo%AqiuT%S4Mmu-NDv^F^$rxIzhlL|acbt*FwU_GI)+=Tg4-SU$R6hY{WoV|~Gn%7o#G?@NIk7zSXn#&Pq)t6=8h=TfeE9GdmPVn{dB1Gb}+H~_9JEJ)!KED=Nc;Jgb89ON<FT`j|z@dvRPM%Yrpa1C^o1*}jY9rOD#1+=*l#mf>)*}rK@KdHv~a=vW!&SLccd4d0PiN=)DGGeMMnj$LPEJ^=Xx;H#*LyGSjlYM5F_;Bxx+zmGBo26*O@OuIl9h-h`=Q9Z#8ljsG?IwP5E&UejtZK3<r6m{KZ>y)|y%ap9ouZ8;RLZ8ug^6jB4iJRMrgQ(#n$YO0AB$N}g$3IWur?=EL_ff;@R1K+Q<c+=wWIPq5p+S`uASM&LM<Rpk8}K%a)8IiWUNAJ$Lu4(ef;Ec`zF{OTk1q1$?P^^mPt)%KpvS1onJVPq?{1abA`h<0N|@E!R979eHGzx=33+hrqu}I^;_je8sY|}_~~MM1)XP*htud<e$7uNzd^;sLwtdK8e237U|`bf7BvmjkunEH9ng5(k&{+jHEIkD3rySFSWclJvOMemO#ZVYCXP-4lRZ_ciDS2i|G?U>Rx4s+rXe#FhXjS<bc{(|4vHE-oEjw4is|^FgpI)c*){Ut5G%SjR=rmXo&oL5wE)36ikOvG@$)57(<4=k2@$5lmu9GmKP4BI|DOJr1z16AjWhb=vqsq$$3wC`h)6|LGOe@;ms>B#;67;+rhOz$sKP4tbdPnsEh%$D0W?}mlwFC8u$Ah6kz3Oq=&%PWY*X1x;tQ#DH(*-ITR++X*W)uCPvu5~5>2K&?Z+Tnb{qPEqkn`-d&ReHzv4nE_*LDiSHu43f^HXF?zVcltL&gHSA8^3m~gk8LdyI~LxDNqQrqpz{vO-6e-q(2n)0;$&%Kb?lQx8s30A`^@}qC#=Z&_n^j`w*>UKmT^dE72i9-w*G+xo;TRYo*e}tFood_V>nJtyMT*JSv`;=Ao(mD*eFjqqUS4y2sVLGDPlH8wRl9e791QjHr&yErAp>v&u#=TFD`o1nJl6F!L@sSd-Pkr~NU?A{4@0pn%3_xLojICr(F^5W$#2pkdMA_@I`Tn>>3o^aAm-%Sstek^JPEySZpKfw#E6HLA9)euWWL<OE1$v}`Ii36CPA1`{IyrOsq8i$`G+r%GNW;jP{ug>+ZxSdY;U7_=F)P?UVW}}1?3n|V5w$#L9m+*mySN2}&`8nOnhI}aWljxG(pOd`Xk{^>m+A!h1&`J{HJT_f<-M84>LPu>O7&#fyAtF>+>#&_TNjr3i3;i;(Zi&v6R~ubru(X>Kz+X!i_o%|A=%mJG#*zA1_qr-P2yB_dAjO1gx<kd&QAg3UIf<`9v5;TL>2w=AWxT1nrOwZm$<JRty5qccYugzK9@nzu#X4{tJFiJu-6ec$mz^>7VUCG8)RO~T%~*@e@>?#&7Qcxagx-<DStoE@9X=S<r#BFZ{yfi6A}QhD+gg=LT2cIbJePrZ?!5#aon^>P8oa?b#5o9>+PnbU<a>Y$D(PRz-3n$4Iet~5M4bpB(ANxG}WITNKWBIEYT-sm~4H;A4NXCRFkhXpsmq>v?j_gqZkn3-n3I-5pp7@Cv;&mqJslJUm+FR{Cos<s|p|s)D`?&;es~Sy<U@`E1bW(fV^%Z6z@jbkQk7qd88mhXHU~6cYYB$<@9rz#k-N?qqhz#P)v^_mO|uqk@cAD`eI*>(RKk_I>e&0lSq3t()ur?A+2N`?VA+b%t^cKkI`)t*4&(AN=<kgy2ueNrKj3KD5!9^Rg*yex^Tqa2&F**1<5Up2ZMNl78L0)duRfAI^<tfK_skG63kLZzPf+NAnIUS5H|z3XrF|iQffs&QO7alccUpLTz(3g21Qm*akml)Hff{I?*l-~18whUK%gK!t{E#5mwe_cl)j)|yT?<k&A(SOt28%~C9iQt6E7CIm;|fA=+xs?U_k%Yn30*m54ALl^_DNh$wSM;@?K<m&8Odp*^ps0<c(!i?MXGhpjTOlS_xJmuvU4l5Kvq|&yo5gJGkHJY<JI0aXR@}4ine_V@22y9;X*Iy53wV54MMdYAp1E2-C?I+IDfE{LRBIA`>)G%aQAqDDq%pGyIa?mTww1>|^gt$gSF6O^fJ&*n~~pp`crfgji*<iDm(2r<J5tklBGEx^@*Aat6T0)4}+&8rC(OkE%RMqwMFni+YhVk6Tgl)n#h%(K5ARzdRueRe2jlMBNa0C5}b;!KL5acVtrl+0Lg?Z-MjcKPh^?<la9izjn!45iO^ir<1N&C&8fRNR_Yi+W=FT?-EEpf@LxeoW#Bg70(yn(0{y>)<7d|!)wZlKH+^_q+_!3)&x!FDeC}z8xbTI-%KC_u?gIM*t@ytWhjX@YxDP^qm$2-79aQ@7)f#*g#U<xnn$FmZQZf3;^NG-S_AL&C&F>p@$b%ag+zJ(#X^Q^!%wdye7Z!&tG{bPr0_)pnVev5#Q^cC_OO&?;1WHM-X6Nw;9(UOLGm_z4}SZ=vwCaMYZXWTbzS8^HB*$4lRr}YgC65R0LG|!f&qJ_*B=N`x9kOs4_vB8*0Ne^)#LO;`v2j(A{4Q?V_drKC|NXhClui{)yZ)e+)5?E)z$&rrWB34q?xb@7$;Vm|GzOpPa1ZUVQjlz1;~=5uQ?pEVQOXZt8jY&Rj4@uik7&1jYN*>;p<=+xF7Mf>g%pV>522$vygrA>c3I%<NLL4losyC^I*}k@nyma>Cul~w<v>qpB@cCoNlrO3a%d?+e_g46A4Uv-nd3i6-&S%GVD!1suJO?2#+e^No&zEg71$!tS!GyKsu$`Iny2w39Zp6i!{_DK94?<atfeM*(T&<;mN7PX+;4!7-Js;5q+>Mn}LuhYLS*?{%~gg|2Gk#%d(K36`<LqtOl@TU6cm5YNCrPuBvQTJSZHMs=>nGC*+Fff9i+`x!lrSz4r<GjE#yPg3H+K<OJ~PSOUZuZTPr^+B<umpqi13Q;VFsOiEGKsggoa=bcgWX1+3HECP+W{NiUKjbZ~L2FGt?m@NUe+Ff*7h+xGkUXhy1bVkfb{R;S=QHNo+V8N&+7TN51C~Og|JkYKaIT_&*%2Nl+-eQJH;T6DGl|EFqfB9`D^=HuX@~KGM1OA5SDm|Gk4U#s}1ESNVk+KywQj;&xi_?D#!CcyJN!^vrB0x7pf}LK5p4}&+2e}$6_cPwtJu}tLgAry3XYo<F$+!8yM9^o%9*oWZ0}Q})0|N`T%z0=`@{u}u2+8qJW*$06F=gO_w9{|cO3cX1&O=Vjli?=w)Q3o&Kd1370fyz^j`?4;#s}6D_si++Nmhwbfx>-yeUyR$zFGFH_BZ9K`!0NDNPdFwU#nCQKs+tGnKTTJpo6M_YDQKOkIBgTpS8|npj%xM5$oXYg3i$}+u{nx8WvhDEG(`yR#O3ksGMLy&o$QkhaXtQyuqM0*u-nBY>EtSi)1UhT`OR_W*d1vkVgs}sOB!N+{54<Yixs5VpjV9{kPXk_PkUQXB%HHkDnfII=!ME2ctBP37O1fxB|SCHp3-mD>da2GIfVDiSOyN4-z7OQ9vdLD?_J6P~^*%R(>-6gSE|GUby1Czvbs%DV>`6@Zewy?_MSj<J$9-2IB?`E`3)WgUN=(xph{&qSMxQ;keAdvE~3UTO^*VVvL~MJdu42?0BG9IXp$_SFt$kLhU3Bt{*2>n!4UdSl67RdU|d@%8%6L)#T-%sR$vIJ&BZpQc_*Se0b)WfLJU?7JP3kd#^K9A)vfzWIWo})$`<U@0v^lIqxH+gt1)p<{rAg6%0Uvt8eNL4^&)3R$?Cd%YO(gZ*=RgH2N9GGssTx^wjI2yb{S#K%+$PjMJr3M;9x(BW-32I<`!@@?3hbA<weeCDl(Q#*u-tT1zReJrvu$dwxa!O(jG;_<~pvgJ2<q;8{(MF><_i6YOuoMJ6g#yBy_E*MoFQh(0*lqX_@~z~W0hOLLmMN%mi>1BS2)lD=JN7sQ+mI_nsjQ4W=0<F-<&X01DUf(KVfo(E2JS-UxtKfyCmcn_fU7XJ8e{_0+1ijs}tjxSwEVKtH`v>lv4Q$j`{HyPP9QG$BP22>JMg$^)rm{)SYEKD&5E(uznleMa+g)?t-b=zWqI40^m9JzutW}J&sL>b&zXiOlACIJcr3GliOGl2e6GwZ6WlZLVxC<)$Y#|9SG$pl1kxT*ir)H>7xau8bX_)bpcAyFGqfSb+SDdbV*5rqg;GzCza^BsQAlYq`l5i|g+zT#c=SQGk@s#tC{<W=1UOH@J1(Sp>`ew8B0#>;$ykyv?pkAK0O^!YdyriiXo?I_-AySRqOpnrmg4J^yUurC%`F&2ukpPwFoWLeP1R5xAZZD-VjRPdU*iAQjqUc@0LV;&GK`TcrT!T6KZ)ASO*(yjr&19)-y>H{+;$ee4CMk#sKzj~F-1wz{Z9_HX@(K(1MY#DV%f|b&}iz+~PUhZlh#>5t-VS3Oe%Wah6N1Cg#&#?dtqI5BERCG%UjBr#`IW6eTCRr@DyGG*O<RmB?x`cj`@2<Q&!nNjUe<cN0FaPdh$j%G8PzuhJwcxIdPO}kpOd96!>V-Kim7Y&0Q6?+1&9mh4fS=+AHd;}D<grQww1C8a9RANb-b9Vp?9+<JH$A>(p$M!-_{AFX-vc@A?R~Hdc|Z65N6i(t@JaMgd-)so04Ax2Jq0A`$RsqOxQarnt|9%a<ep5~nd6Y>_($wnEjq&Y7f6kB_l6%1<)&uOw#<{_tI6aiY5dnFVG=E+p*DWod0w2qemIgeBNWL+rh*}SH4)x%hOy2|I~rl_I{87{*r#5SQW7kxwvqSp2FIo#TVhR=<ybeA&h+GkzAcUl_MVT{9*41L(+Azum93?{j%nXT1HRLKqsU}9Hju{(F_}M>!Kh$tCK%l$EB(fYlLJ)jQ0dG%zi^kJMb>JhJJ$9O67r(jc|L21ttHn(Tt{G?gcj(Lt0{AzYnj+&(@1MLKk^u3+0=sMrP^1B*zGaiz>I~Gib_tg)ey*(VO@Zt!TTtG?a|wbXN@lDr$KoLe6aT0Z72>Wfci#uBeQaAcZvg*981<cpV~MBjcve5GE@Y~i3aO=6htIaQ>nG0GDr-XK2)i7{AWE7xi9!%kuOp4hjow528wV3JNswQbHLm;&`kQQsd3Qe?}qS7B1ifzAxfP2rh8SD;B$qy{3!BKf@!D(7S2RGJLBjO<F7f&;(S%PAr|k{P)|kQ0ibn=Fe?{^M;2b8=NOFsJHE!rOEGs0g|?}8y0ZeM#Rt77>Z6#(!<OVx>ovW&CvZf|KYY&%%%kHWN(V~k=_D*G=s&Sn!hS%w9#SZ}t>YQsDE7aTTWM_wLkXJ&%-uiI>JefI+*#1o@;j<kV$@`Vq>OPQ@N@|9zZ(LzfNl!I7hd8wz`l(k9{3Zb#lrlt8A}6r%2B4k+Qe5@eazp(LQz2x`7j63(<OR9&?GsA*=yHT;QNTKL%(I^I_v+|uCrjSfD2CJd~$6LTZb|qCOKmGHQ7qqNPo}C6?ZHQxP}5bLw}GW=ID9SQEaoJrzZ+o#dwiJunzqCq>hntx$2MuBEt3E@BDE|1_2o?o_{eJ<B%1G1}dc2UQ}V8$n_(aHE5B6@g-a-sMzIYKWl29#Qql>b#Z}7DZFkToxc*blun4UtKpFa+9=?~JZ!@!eYY{HP?DVjmWm48iN#1>_nr!{Cp<`YhE+6NOB?CuE9xXv^b{XKow_pqOpBP3<EqPT1ZG#{#S(9cISlAk{psBD#?a6CVAy3QkN;i;X#1Y@d{B%UFc%<tX<-9XLwi@;#0(EEKiKZ^w=-r+E;A7-_NopgpiZ!I#$@nlZ>}^oq-uc&`FtzKXFvAq01K9EyF=R#Qe9~I?jv)S2PZQ~bItiN2Q)7n<OpqM(9YZ7uK`c!=eYBn)-%hZyf<ljC3Vf#Dx9xU%)>S+miOyKZ8F?|pct@*zdR6nj~~)8<2tCufLvB9%tHbBdkw^i&}rTsA?`q0^(N@}>$gJkz3Yz85fU3DKl_!0qdI9;Tb-x!l&l&b0^QY1z{!@0V3C31&0HbDBO%eB;_c41!+&l`PUzZFn~hVFz~bmd#`Exh{|Kvb1S!BH%{H-?3Ao@2f-3-c??2nboO<!g2e=U4Li=RVFXQ<40re4JFTp_}n`c~H>T%LffgU=8IZ-?-8J=RR|88-+{<GuY`HS8Vj~<`ULBRpnO=o{=D$WcHwhgXO)o3k7uKX9punBR0a1_(HvO`1*KgC|9V?rBA8l+Vvzq9dNO$kwf`>(PN2)7EIFM|O^JUy<Y`9d=&I1ZsG*dmjEjV_kFJ%AB!bWJQ0eld)-43j(eG&cT7Z}42raVr?P6`;85@eWQr@|uh4pAgTnC%Oj%4V6EsHhKJ*u%?)RRb5dvS|W871{iq@4ard0bdxov%ALy1CZ9&IwSI@=#LY?d=~5nju|Do<p_(IrP;at#EaSJh;rP6(cwM>5H%M|lP_rcvw;-K!ljMmE=oI8V0?y8tIvZZ0(V!4+n!I#WBFix+9OAL;nW?fje>tKTCTBuCnAd|DFvd8s%4}@^WIF0a$>!X!S0>ONOwkuto*Pex5m>BnKBf-L@ta~CdIlsUMjq8{s>D-uGoT8ACsDfhC{;n(bL$j9NK4b4Y_M$gG5qD%>b$Dp95at-($ca%)`r7!NET##zCzYjps6JUg%AgjbDBob4GU1O489!qBvGp6JGZKTCRUwpW3*yAm`6ltxcX63NdzIpJWRgAy2+{I5K5Qv<h;t)Dm^EowO5w!Du}k)7a%K#_Y|iS&H<PkLeH4H5>5GO-EHGBcKAklsrbQFkE^X3uh{c!vs)b{HGtLD0oW3p7-!LYB@x#h1FV!3TWbx<D6xZ_9wNY@f;0GyxKR`wzO*nIQqm^Zkm}nosHl5T=}@-j(T<fIXv;h_dNy7l3<Yu^G|Bm`%ON)P$H9w}j=WPOiqb^1P2GoGDJD-uYgT;hSV?0f3Y7wYUImc2IDZB~^}%TwvfT(M2nTq_7F!{Z!O(YI{FHrH@h1!xW{?fq+3QiDBw?qTOJ)=5FUVbGb_POT#}Zv9H|WU{+ATmwWMbI%7cvQC|M=<FCi1Eheq!0JzD7sZdZw$jzU24Evh_k!ijmhAC2kmUj6k!+3l+%>t3miE%u|^9%c4KboxMKz%lNdd#lz$@rXLa7+}S~a;L$}&IDDf~Kl_1sO!xDZKyvI^`0E`ctkxsN?Ii4xB;C#TBRPe*vCZZq<;ogWauIk@A6N#F^=eD&{+~~G+?rGzh=m$>$R?J3VgrOaVp&jkQ8l8?Z|FEDLmI{a<)g!De>C|-W?Q+~HIOa{&l%d%W~3EA<mg&salYgnc_<QEOQ|~dRF5-dm`hZbwVz;g;!IYx89w{70aq>{zMa&{^Ou{4T)zqd`MA{Z%>kp!(bsN6o7=nQoILLW`_f#a`@E}2nr9@s?ktT(CTCj{TL*%E#xC~1_2=gVg`pk;e75|?%(jc?)|q~PN*<G)Q<kyQtah3}D(u5~CL=a7)yvBva-2q4&V*z;k)ENsW_m>?@?5$&L2hWZQ0ZU_Mlyp}^mYbf5MPqy3imA|nd>Dd0dQiV3gb26$!zZ5pWv5EK7?jP+LHV+(p9~P72Sd|p{5QHmMKr}q;wCulp5u@)G<gDAO^VJ=u-LC81gRpi8PY~#el!;CU>F181%=g-&bZba)VyM_optQG#0?_OGwq)OFl)_lGm8L%6DD_kiQETwTp)`*@tvX56G~g9}u%r8YmA@P}W`9VGhOCn7SZ>%<`V2M6&PcXXN)xGQ?bTmJDlRGN8`Wy=R9Xhv;yaK$lX~#i3yXECIXcTns)eb&26__Zt!E<xSD_MqPH2F^od*c+}Xu&j~7&_R!jy)pH2B-2`))DJeiQxN`&mS_#%80JR=$k-Dx<L;D6%5-Ryc0)CR5K7JV)X?D*@`FrdNKkw7zgIdV}r<f_09)r$p^)UKEp&lK{JQt1EZ_41jh4(p4S*RGlyn@|i=z!Siwu22oSaH#%yq+FNnDDWEpewKwSdaqDm_-A8gS6&o%Zx`PpEs|G<XM$6X3rFl64}bQ&BQ~viE}GcUMw}$%4DaGy|xri?Ru-OAXC(zPn!O+t@67)VyorV^+AB_p6x%t<-xI_jQ>-yz#G`BNk&oaiYxkkVJ=zW-H)aA<yAsc{GwnUadupZu8rf|+&%Ib$vY}^A@=2IE5@2)8Svb>r^8Dmi>wAIAxJz9)ml5YRBf%rlu*F6_F4p9>*sbBmt!;<CMIJ{N)Aeykd&g4@%wQm0p+zHjwI~RF5sf`^pu=QVi|mVqopa0lBs2K^|!pJ^}|AcoZ3-tepb)5>o9Xi=d$h|>yKofS-lj{(4bY0oWrI2zH9p$T^gCWkmEd`5L|@r@9}ND{6~ZEks!2{!Eb#g7c3@H^UyN2EN3oOV&J^lYaZgFTnEh+%AU2vGKod4akh4ZsC(eJ+hABHbXtw+9!<5OhUfyS+S5zA=hL*!EzL<yHWZ8!|0X}AX9-URXRC!S^Pl32{~OHefXwjmeMb_bK^WmBX(m$a4_@romE*Ee;ZCq~c9qP|gJnw&%SuD=?1q*@x#<juSOx}vWwPyI(XYn@1V`c9lHQ7wu_t`Na)FM(2oJLvIr0wQv)}bdfhS^LYAgCg2MLsKkpLQ*yY*Cb@*zTSwbCER;u0`)#4OkdBe^u&H|Jt(VXP=+1>4aNC}e>t|0gHJ`0HFHd?>qSPhffVsa$9(xtX4%5wLW^Cdz7!959l$ki_qI8@>WNUAvMY)j6myw7B8S+N?azSz_8%O$p6|RFQKW9*>B3&P8?n>qErUzSzK1x%8f>u8Qowwfg|83<_-VFRZ^&MjbQR3|<Srk@kZNS|8a?odM`R$a7x8+eh313JPQ7XS=AkPYE4h8sNL>IS%td^`XQFulOJZhz?#CnqBB)8aAaSI?xC$?55HLMHWB>;e}=@KIu~e6goODNEPcELB~Dz&;e<<Jql&kKt&KJV0IUI2iVG(Vm&f7$>`*QjtSzPJD^MTQg?KS;Khb`bVT#f!J>Z)E8V75FVmKsh%`i;5FQu;ASYkmw^0Zumo;<0NbU(3k%7^axeVjwi3B7|kqL>)Oc*`~Xpn+x31m<Uhh0R>__XQmOjFzYSYjehZ`8MH7>d0p)--Xu;xk1XWO&*(MomjQ=crXN>&OMl|Hof;02)55FT^5UI5r*!N_p8Kb7S0PE}reh^FH1qucRW1CO+<)PvYSN%`8td!efjQiI=f)<jo#V7P8hxj^Ab*lRt8Xu-fexW3TTdvVX%?fxT1<sPfj%<=YcOapF<uNOm0_owAYt*B5k=uR=7LDoTeE9K*-?HFg>sCn~%kVZ`1qD*E!o*|mJ4N3-xWqr;Jm@GUM!XA9`p#GuVGOCVr-zqU>_15cppaf0DrV-z8;o$(cM^6MB$cl|5ET^G=}EgmWI@-J|8jCTb=Qa&;CXV0ghrUDdJ%`FfY?+AkjS3{zX{3TdPd}oJvs_52~sc6a0i4~F>Nj5m72TcBJ0}v+Ov~sIq7eaBNyR`UHvS5>rVJ~2N$swh!d@U@t(2UQ6qB)JhFBJjDaex)mczsSjL{-CFxd9WEfDIE|{sR~eswbi6@q-F&LHRW|g~TsjF()!#Km~%b#5F6^r=1eu4N}}gK<syg@&h>VoasJL<A^mO?Qf5)*c=QuMKRz3e?>35QubjVWT0lEvt^1MhBv6sMIMtEfUa~1uHh&XXn555vRpbZ(BLcx%T-F2v-*DJ2U0>5wvP8xPJTSXaWd^D2TyOKG>3#1A!j5`5$GHas-`8TrdUo>?y%~k#6Y1g@mkAGBve#GnjD+4AS^@%G39nPO*A9|%!m3(#FI<%td7iK1UD5Of299T;rqQw*-UH+lC~ow4|3PiqKBgS<nNBDXwNBhCmLA9qI*>@!@or_BnJe#mX%{fm=n^+DCo3=RBO4xMVF<_5w=jZ-H#I`h+tx{dhA8IE9fQsrRyuqIwioR%S8sBnV|H0=<K#kA?xsIILgF{Cw$9aS1c!F4X{aj9O*rGn<zY5K+`0vQu11{r1&xE=1ollvyJG{i<^THIb9Hjr;1QE;)0>lHp1lqg}Ctvz=|>|BjIqYx)O*2Q!ug7AV2!CB}Gg<W1q%zG?SPVgmqLHA5H+h%^eY_;q;iK$dE<XlMri@r3w444pRgC-&ArE$e5m1Vqg*oB-Z<~W{`-jSolKfr%X{7FbpN7fi{0FGU2jtnGc7Pp?}&ARKk9S_hG;)%Q?d;RA{~?Cjz8-Zy0|w-zw92TCeCNcU{z`BNKFkawEd1TyP2jJ26+BV1IVZqFDHTa+^;2v#2!TfeoN~n4d}>k4AIq%;WkxAAG38H(X2f4JdoK`J=U*%#3rQb1k{Rmr%^5?6EFVul$oaBStvc<_GIGWvBy%>a(dllhtG@+YT5f*ZS^uD%23n&h2T^J>U6muka$VE_*$YvF{}Fe~k?*?K_4sh!}k_l@5;6uAVd7iyr@0mvEGrAw4|Bnxk?QIFDB5Q$J%0+tI4a=<ZK9EoD7_>+jeHs=A&F@R}u464>j53K(~(|F~WtvESdJU5%%&qSN*Wl}ji_%SpJQ?x8-<Yga&E>K9QxB#0t}Ppm~bS`fG=Wrd<ALqx^Bdv$Tn%1^__;wB3H^Xnr6n2OaqKcV$W-JH!%56g;WH9Ntx)#0yftojR|IfGch#+@KL5A7_h1WL0Z>8a3a^cGQJwW)@r-eX}oF5I)ht+Vb>w%hvhEE{$nWMh7S-nD>4fj*Gnr}>A<LGcX*_}q7f)Sr&Ato|Ev@3#=HzYMpc2Uv@L?bjG#H4~fCO$wM_{3&*i@$M8=pn8%%G`||=Da{EO!tgL_!`U#f)f3!B`jiQg{!?YTSlxOjCl8YYa!HF`Lo84Y4gUSDU_p}slZ@7^2AA!p`h%IKYWTI>P8CjcO=?tjmrIvec4&d&yIS@Eo0Sw&a-9_zPKXBqW`BGB(}F^Q^j^~gZD&=zob*Sm>bYXg3Q!WZ-4%<TQ-A`LqEk>_{BJY(so}%*(zepx*q&#m!;cp&2Tkhfth!%=YJ65ecQPJ%h^fz@TIV?p6)0PuyZJzjXWuWc(?(*UCO^<tNahP)uP5e=@BDIGm@(x4;{6@G{#O+@^1I^u*{H*bm9%<wXzd*&psvv!1Yb6}<n#U3;Npra0!Y``BHj%q$J;(=We|_6XEFf=5jB5G7-;{#5k8+uYY%t{u43LyX2w6K9C`rwVmQz9+EPIE)r+LWjeaf{ga|_Tcjp5$*r)B0g$F;<JopqvlaXWtSrmueM&gcnZG~BeEF-}p?#v*BcAw?oplc9*Op4GU-K&0w^8=?j<9(OpT!C|cRdu22tI&Ztv=%nb&E8MZ%-`Zs8$^j!?fR5jl7m?=EfuS<i5wh_h-VxqqPAcmHlFN#<e^kOBrlI7Fl$gAbNGbuV2~Yr19%$;n%Q7|@2sO?@n0Sqj`Zd<zD`o?X5@G{tB8R3HTD4H10B}?{CSZpE5N&*^fV#Nh08LfFG3qFOQ1$HJ0wuKdLu3p$smIDoF-V!)Hy!gD0Z|4ad2ay_|(XjmrJ9kbP#cneam|ba6nxFQ_QV>4zIqOHpM7YrkYq}_Z%F89e^^>ZWw!&`vv>ij^{iUT$99|<Hf>SO}z0FLByfD3L+=rY#+#mw2S68H9^JS2)vOJs`0~UMWl3{UIB?CBT(2}FyKfoD_}t$)CI&S^8}aKvKlIh@d9>?gXDL-fzoE06NK`XNxUuM(dm`!aH$a}0(;Hh&#!c)N`ihKHPSv(%un_N^IrRy)a_GIHw0hCU0pmvt4{6+J-K2yNu7}8EMQ=1`pMQ)Z0v~+ez{*%bEWu+jHwy8(c<dEcU6_)^_wb^ZtynsAWdsUlU4FuS-nCU^1g9SR*?GtZkZ;aUJVb!7^#HDWtzwck?-;QOnOSeh{&j!`{>iw6<}G67^l!hrj)L=9EO)i;xs-zNofb`W4hlNqVuvFh@o{TZB))pR+{4^<I;C2&H<*)Xd)6s@AVsp&gZ3<av};;;uh%r;GS0HFHb2ChymMR-WVw+K@7KM-^S=_#3fOY#w<E8c_;vTV08^cRA+YJmYPgF33Ey+2*I=75iS8o1P_knLo}1fti@F_nvpFeOt9D?s8Rpw@6r{hQLgRN<Y?79{PZcAEE2hI;SA>Z0^~r(<Mfm3^H6(=`gcjmyiL%>hk$zTN)X#ltm(7wdXv4(*(hea&|ZZs;Ecrz9c4arpTmY<L;Dl{&<Tzt=B1)j9+x*q2?kr-vy|z`rIB{Jz1qkAn;i0P4ReU*wNHUl8;WV9nEW!ZvT8s((C%O8jIXs`g5HEEZ+6xX9xHt+Rhzh6L*W4VZ^ED`zTz@$>3jh1^#&?gH*yQl37hE(`G)+bFNj|~jCo1JK$FDYPzi5?vH(RkW_#2YC?4|#^Dc^958yGg8!7_(lz<ZutDHDb)2Q;9a&ZU)GVUL6OYU_!Kl!z2Hw(7Lr~`wR#>m67AW`9@f4z$y7Il@YWfAb6KJ@&Z8q)5rH8e^!D9!0MCt?OEt#6^XCbOq%BMC_etqu{%cU>l1GW%Fnso_Q6(4dpm8r~31>9g@#9T$3{V5Nqrt8)|cuvf5BPS4fxuQ&9*ME*hckF(%hI%sskOfv*rwu&UztJi+lr+Y#Vd??;XJ-rfd$NI$VH(t4iPJUoG9yva}Lk*jn-hwB<gWq&tgP{^?BRIm)=O~@c=W#>@NGU52y2;imm}t!X+o_R^NXb$q)59hnyz|x^h)0-nu`3=zFm<!aowbIURn<c%q=O^Idr35eVVnO|13?Ot?l`l+tA3S3sKlOc4)DvCe!;uN8SF(a)zJ|O_Ul`MJT2LN9fraflLU0?4hWZ0>34TI-c?m`WAjfDP-J$59Ir|H!vf!JQK(f9!9Gyvaq$sXG(A<;NVVQ8zgAWy;@lJefJBj%Td{p@x<E*uY~>al`-azNY~?Ka9aRJ~L|v0n?H##+GjcNSDC7kmO1_~0SVe<Xv}a%?3TTq}_IYIkHtG$5(u9WXZ^fj2VRapb8_&Qz2)*1yDrfCRtMm-F)Fwp%sP|5FX~xPDFUVde@DRflI+A8OR)1&#v$7}b4O+SF`YO<>x|zBKr5=v%PnD-9k<>t=o3e^pz}Di8vML24XQI^ojnOYWR$MW<fu!xhYR3^Pds>PmmnCfiVOcy%9u8HUG3i1;vH8#AH(DhqGpiQBBk*SidEO2hLPgX`zrwLcrI8*6y+f&?Zl!T(P*e)|whBpWR=TJ{t7_f|>GDwq5hS1y)X!@X8nTx3l=t~H^8}Ix*DuKg$xN2qZ$<0e8Cf(mQERNIocx#TEI2gGCB4Y*L*Y6WgJ|twfo7)YdTZ<3%lh+!I>=x_J!$YBuNj@bB94hK{m8w^qdxSgzv{4W&kavEPFd{@b>->UmeY5kXqS%AXjAIkd-CXh+mC*G*HyJ9i7Iy<t~TXSFFM?!o8brE>ktef-F6#M!XJHYq%m{UE#S=O9IQw7G?C+@(7q-mn)%R}ikSQi)wshPOb)5bN1Z|%SwaCp!eVQP%6S}(@Iy(<#o8&Xz_*lnqD3|r6bAgBb{>RDW!x?E(<8Xg61R>+Y7-^KRnW@G+6=WIuvhGXuQeuq7?aC{5~`pFV^%(Wf{`m9Gg*IsOxtdiG@3{O^v6nX5~_!Bkl|$Vts>EEXn;s@f?SUTdwqPWqtVF0F@D%%_2sf+V_?igU)<?;=~PM?cS?`Oo!-~DQxq(QSw|S0canM`@wZ7-u*v2hbY!6GdpiT-I5<*VFkp@oZBq!OKb~*g_j$k~VGB3gL-mE>3q-CbC(o=+be50UMi80tz~KauzjvMM2E`Aog{YP3tCR;9xGtoOhLwR542Wa(2CtX8+QV1Iz`s6!N9S;f=-vQF^<$7Yq4RD{ay*8_SJZurxu;GisPJue)IrdjNkE5N!9wBCAG=~8rX9w)#$vK@&@6Y)plcT93%jCtAozJ&mUeABt^?GXZ!F~aQg*NWMUpeLHQ(YxOS=EA>9GQO30(!4R|Gg#-sml77Z;f;eOc~@r4U9)0F0N^4OUmoeo?~lBYwR0xkd^yUyl78O88JGS|k+WVpphU&(2%ZNN3H1)Dw(6OUcwn)=@Ah&hDQw{`a&vARbq;EjRO7ZRJ>=GCL-g_EAaz6e#X4DL~{Q`>?{#=OhGH-D20cH{4<(IKGLZp{teI7%?M~ssM%=xq4sNZU~I215-9sBbp~;x0Iu##Nf3z!|k|@F&$0ssC5t~MMfZa&VdxXStAT|P8Ws87-sVs3fhn~$dAiX%AsTnt)TtRcw+QA@-o072BhQgU?ic9FwTrqDq46+syCF08xiR{jGq96Z(HOk2&e~PHuvir9n!I|-oE3dY~|;ahws<sa4CZmH^U@m@Uek&SjiVu*L}o;^Y%o<cYkcWD1fL$Xwre5yhfamfNWImB&NqR45(RTtQU;Pp-?!zA&w;1hijqeQM7+@$fb{+aBc${auk;14i5Hj8}*8-@5tg2F@ergUIiFaYXEp?=lrO_{$R!G-s4*Q<5lJr&5<#QJVc;=9(+RsBNz0+*8y4V287O3z`yR3k)Ee=DEzF_qlW3bduGVqD0+f(O4j%xW}wkZo{XOJv@!HiOgslcUohzv0`WHP>tIuzbjPEvDqrk{zXiozE^KTxm^hOl9!u(awYU_+D!(B?8h{Pfg>-XZLW)KuJ)9s2{m?NicvY0hY;-2`Ean!7xro9db{6p+_1@EYJ4XuE(9@Z9_-+zt>TU`W<ECeo*kjjT!z-9xg4PVGZ4l8E<6Zhx+QbltedV64oHYHeq7Ef!59RaU3-MKr->C9=Se{eDz4ancF&COY0Ct!Kxlp$`S4h&riQq%)=*=t(?kuh6s6av|cZhaJjGxV;#E#mpcKp$p3^qr=8`j+C!}`r0^q7DQWU|^oJ)kLwW)uy<!IXnj>a}q`{8Xl!X=PM?(+9%SB!4G9(4^BQ>Q$xm?GSlMU=-$k0@nKjza6`4hSkAnX2ROCPWSbFldtA4Vk;6GY|Y>&Zx&4IGr=KoLnwy-eR~PJd$Qh$p1#UG8|VW4MKX`XyB91JcH<K1qdD7yB=6Pjv4K=t*El~ndVFyxSfsLC!S(O>()48DlHft@LxAl#@$D+C_~Bpk@_fW?Lmnt7G%d-V8-h<iWMbF5#N(=<qmvL20xDbb%OM>_VjQqCq;G%w^9z*!ts$DPY?xCCXsMRCd84O1Of~d<U>Zud;+116rUZo)2QR-0&#*O`66r8502yD_Wa*c~tRGp3p!q(~C>(xD!sUJX#ulI-1^O5BGRW7$`s9roIbh$zr<u^DC>4~mJz-g}A=^#C4#Qe)@gMH9pt*UeajHDnE}kPM&VTY0zqHIo<^Uru=It!Ra@c0mqi@`Cj+GRJ;A_tiRu6;zz?A6p06t&{n$VyZr@o-spzlCC-GDEYijkcpETUM#QZhz;F*Uf6Oqp05Rd;^?p>=ap?`MVbX#U9TDU#Jm$<&~BZfapk_dJ_Yh75==*X@I=a54YvhIsAWE&>3mp4;&9*P{mU(36Y8ukrQ}DzYd7Ry6SJOJ8~qI~nu>OX(wsPNQ9afbm|V5@5YlscU<5D6f0(#VUEZ2rwOa19V%ol*Dg^<L|cU8NbFn+PWk0pj1N;zKbO6@E&UoRU_O(MsPot&@8H;pal_EB{_F<5eA`-Zs{<f<~Hs|JX8$!`(hRG=<jy}hM3OjfkV%2x5JX(s9|(wth*Nofayvp-<HwDs^%}gadhmsoOOn-x{{id*-)IUQQf+ifv^$ArMLCqTVGG673Ir$Pk;Mn;b(4XWXx4h4MJZ?szA>S<VQ4Ox^`1}Oh>r3A{`$z%<|Jy4)qG&tPGL3QqB#k!Mbsw5a_;mKOf_*W46MB320f{u6!i&nUT~PnpWonN8Q@*^8*$h5m(e^+bgCLLGFe=G*R;7l|+X~l2LR$KQskI!ZHtIF1{T_LnI>RbQER|`y>bep~eXUGy-1>$VD_7mKVoaZ_qW!$esUyCsjK4u}vn`y^sp(`Tu5cUo~8IQ!O~DZ)i*ft%v?*h*`4^|2B>P=CRF_XYv3F))fh}cZ+gc{}gM;!mS4!ZM9D1W)VqmE&D@x2<N4(lGYIs31>u;k7hN=@<XL`l6pDj^rN_0*hyW96{16YR+he=-RWaecWiG=Ks#~`u`tc~p9l1bM4v{ae1?@^3@(4NpuMkD{^Ws0s%P4<?ep#LeQ?i+$QsZh<NdH=3Q|NC3Ba4izxJa!Bg_PUjxhcZuGD^N)>B&*mDdeynQK)T#eO*iefX9eOlTnpl>fi7Cl!PM#lzUg(2Z*qMxlZSE`C*)rH%j%<|2i@C=cXsehBbYyucK3?ho}rAigM`)3l!eyttt=tpc&msxJ70hw8}EU~1r2rGE|VjcH=P{t7$F`m5F3J+R~%=lL_V$NO#*K{ei|?o6&yvM^K>Z``rn;@DfGR3CXkpsxW3LT@CSaO;E{--C{XBml=WHG<B3($O+)HfoO_NyHh*m^vxU)FZqN<)#oKA!fC353>=X;lUJdP(Q~dwzP@!fKTa+G8-}$Z)A185vi!2Eh3c_FE4m>&j(SYjr~5V9jUoQpLpy?98!)ZnmU0MNf_Bd7_yrCy*YoW<Z%233P%28C9K<ozrkQ$szJ#uS9L6#0X_)fTu5|LxJYgevl{9EQKunX*3efzL~csmO(gzN9ipw-b&`#jde%#KJNywb0BKq22O1C0r8K{gh#2=h0q?0Kf%I^+McuPQA=wWDA%jZp-kPwSVmAFD8TmQ?)*dz5R_MYpeT{F%>0xwF5~MpI`a@Syi{TybwgU%!wF!a>3K=msal=@$ibmKsOY57F_G}L{+a9^~QY)LGG3$_NMzpjMrN;&9D0pC%P$@N3X*c&=u;t#F&~=4yOoJ)x21Vf1C$*+vNx9z;I-2XNLjs`t%@e=hEVEqH&-7LZ!}PG!g#cUB$u$;FxY;pCwYJa!TFqFwF^*=DT>#%&dBpml_~O#cx%wwB*=)z8h<lqI89T~IF<@`>w{Pjk8$enRoc%*|m;3|0M>$4FBZ9^<S=!PwW0_U}rhq+zl!iQ}HU)0;d+J8x%T>3AtZ(HNw-e1Krl|y6MKr$ly9LzZ+o(OR@(~9Hx*T@EKi?e?aO(xd{ft<W(BS2)Si$q(FmYJ#<uBA-rdpXM&Buri9tuSL5bKgK5S0g^?0Ra?oe#TQs>B0#@CbWAvFecZ*Ca2OGnW!<rLnN{O^|MI-B{lc0PNhCumY0kqGr6VB=~$wSdOf%cjzDThRa=HWw`qwK-3{k=*|zXYmQEaO{5G8`OA2UaHV0L3^n*VQsH`hq5AY+@JZyIx~nZX_b9(fIy&8EU;=g-ErOgH^L=IcGdyAL4!KO;1KZaj5=Y#*4Qq~@;mhi7<lmo6YJvWeh=)p;5?(VRx(VAEo;6IZhUIDJ14t4GH8P4$cWpY2_r_4jramr%G?CNb{yWlP2<F6B@$n1)8dRu3o&5-+P*RQ#KDJly-~UvE{}kdIzZ+#rhJ{&g36Y<F$LzxAH;M${3nb2Oe-)IOR(|V@ju_e06;!cJ^fXF|-g!qXykVa#T{ak2$P$d9EmXjUwG#?z?k}r2Z4xhFH6(D>D@CwG+=H8}D{Z>6pjVD2V?Otp`#Y;=wcaprn`s&W5>qf();w9Ys7AKg>Ro)%&tualydrxAMSEvbDTK2<dD<aVo<B-qJe19I&fY4uG?*q(26i!VbpBeaDE?L^Zc=iRXw0_OYe+D=Ko?tqx)mkYOO)myiN(N9Z$hB1hu-<(QcT#sI24N>^Cj7sO<x?Eur4s}^d1z9EBY18xZMnJanKIA6!Z>j<8;2e`xMA?S%PpyjJ2j2gfStp)=I*s?13#yFgqJ~Iwaz~a~1-&K!0~`r^+$c-8s?2ymK-3J{kU{^^!t(MXN#!Kq8>YoiX@3m%PX(|Mkg&D}s-L8e_fchSBjkW-Z6($icM-KT?oX1g_h#mg93r+K?J(rtvwo&-ff7E@$WN05R=c8RF-KP(GC;KAM$%BORkpIh!aEV`L!iT-_mJPMGHg0j!O_PYPI*N?gL?=J(a*^bKG7NB?!0%(^>=w2>gRM7Glz*&5i7d5&eRe1xR~cyDn<TnTy&J9Ec#k&kPV`0?DLY)2ShdbczO9o6<asM%YC%)HG;BVa4Xx@#29NXJ;cgO=vXB}0Jl11zN~HwT&<R1zdQb_G$KfY-_UM5u_WaBjjx1KKDPU!ez4`%PRtowh&|YFHdLe9+NC>zP8gr>T<}(b;V6uw})SZ%`w>#kATsTldboC=6BoC-R1%mcjzq{$AQ6;GNbOv07OZ|G>nA?$pH{62GzB6+9#YVx7ih6Zh=D!}R{^s5;fI2!#ikCQ(~7t}61qCq0)6HZ$}&hS*^drC(8sjCF4Les>C`XZD?RGW$|J$>A;a`=7X&Z+%+CiwO`XnW5%c0Bc-a{2&diOR~*;5nKf7X~gpE-j^Er+&ho+DWoAKj1fK0O*1{68_`km3dSQWYPaPGI{A<ZYuLczByC#sF4PI4E^fkkKG?fIco;Qch7uwM7@9~Sq)!1J_CqD@1^yu~h(|#U-T~ETcZ9#n$FN*t+SofnKm+ZS8TdANGzjlxY8Qy)=k)LLFzgn3kMXnc8i22}Q~SjFj&9w2EIhhw{|8+-8aAK|{=iSBzjQ*loAD|608!$S>XBf$Ls%_>n%;g{_B?{^U{9kJh~?W=&d3`v2`^a*s>Blm9>o6O4n1>H5-5$8yjTZ%FguC)TrEnPeIeq8U@l~e6Vy;75GMWPK=FWnNt(%oz}Ep?EyD<1vu;)J*vVu~Xf}pcZ)hY#(#&>5cH;`NI_0XeTV}?csR<PKn7oZ_9D=vms1FQ*lrWw+4WT9Cw35Q}i9Pu)D1j;1iG9K8zru)H@*iQFp$>?r%@#br!?x?4mT1`k&?%4^?Nq~z2Tjul+1e6~b-+|8-wbm_$Y72ZR<LkZo-Hn7=Yz~W6?ST%yZ{N~27KMqQ)=VHI>yz8!+!|sZM74Ql?9Zr4%oL*RxyZc!c^PcPLR`(bWj;GRnFUbUW0Cxq1?fySm|r%;1d;xs%I9W)4&!noToK?dkGX$lJLSh5Ia#gu3iZH_j*Y%eRmX2UcRE7Lfw7aA=421rx#qMES`phLePCsbW4aaKBv#33sri$vp=XlBAEj)1lkzi72eBW(+4E=JCKjmqxJyJT#-dOpVjtow6AI~L>VyxkXtA1UZNC-qwwV%NI>HY`a|6u{Y^yjHG`w1hQp79WRsjxrQD|KJmf=g6_6TkJR&~u=mekZ>iLsam<~^H7Ri0Zst+1lB)vly93#)9Oz%~HH1}xA0gUe7sVd?*?3P{SZZx$ZM+?%uKQR*ZcQc}ged7#RKCpCQK#x#3)1~Yk?H>Ujpr!Wm3=m<3(u3Oa+`mcko-5C5L9yUj<vhXR5@e8g38qlFJVo>|rNhUAw;zNoVzoh6AiBIq7O40azBQ;9mG@)Nw`dTd$Aa|SJ9ldfy8RW8qi@d-o=j-n;KNfU+GOO0aOyYOny)XjFQRw|7?|Z#TrA*SZ09XSL{5;WyX-!DFb4ze*I4zzWU+!#(B0OC3B0Kk4L0cQ>IP6W?cPljs;eiJjeCV+D9N+O>Lex2hAv#aEK=UO@WwCAT-CK}J%64nd_&4?CYa0-PRbYqU>q+1G)HiJ&44#H!)Z03q_`-uL6PTCGHZn2!`~7*?8$)^_@3o2y0$uJLf$@oPO79iR6XMW*(1!wDFp&8OB3G=X0s!Xrql2-c4s>wr})v|j11`NqHk&+Bx$aqEGM4P%sO#|S}h)nwasfgs`a*2Tl2e_)feRPSO~cel*vR-OR2aD-2Cp**6ogXEYdV9%zds*dff8d071~ZVuNmv5NC&jw8B;)f&zJ^Oi9|Y9b1E+wn_7Ni+^Nk5v=YPvhi%P`)dw<BHur65baa9w%$EebaMKIc5}?yiI50psfcC#$KK4)HF_oy+z~zl>LNo*A-EGCeYPW90?XnxMBYV|5mUifX9<Hd<j!20qo-}mOhEygzOz()=lriTzVRZ?1Zi_`mV*j>v<Y;4k9M;r7jJ%qceDmU+4erjHW#PNsfUM8Rmf^K=~0YCpF*XR;&{RW+Lv^`izH>bbDSj}_j`(s-Y~xvEF{*hi*2XIu#FR3U`;m;b0n;pW)NbM)T^>0*9;?=Kgh1gf$CY~wn^O{8F+=|)KUI<8_jb`V|%?NyTXP~v!AWzYuGikMCi5v;>CjATjy+a5o|)A?K#mhCV~V#({{1`?v`sHEra0dc3kC&&|JAEgtfDJWLh)c44~1(-o1WvQi^Z*<#?hh3XkOA^$J7{A_zmcDQIf(&hjpE!w7nfk4vq}UR8B+4Vx8#W3n98NG1z$)5?oCF+yp{C%eW6P_a+p+r=7Z=<cf>xVIzOCYiajK0K177>Yl)NZ0`4&oewgU0o5c$ZLk4iW2!5@d`dy|Fr4hM->z7vi#5tz&+`Wg1S9j=sR8j`(g2CaSu~I(T-8@G?39clv6gHJSGHAtR5WiG0n0QrzyvB3(<gDDAD|mg$$<(?8Y$8sH7D2{<Ww&8ZF6W!w*AKrNoAFEUI!u*YynoE8M*xNDtoP+)Wn$+VA2Yb(0U&o`eJyoBabe{`8$b?+bcu2N%yk(P`Lg=!yp8rZxz=<JpdZ?nG<9@!jFCh(NM-8h}Y|U8-6S>j0F+wqOE`9E03in(?8=q8HsD!Xi9bt{J@53`U83SV0qB=l-*0<#7ZErCpZojDo>lT=KoZ=o#H+@`(g$p(j1NZk=lKmUHB7bhSlQ+@hFELF*^zNmafc{?-6N1DBgd3c}x#=-yX9Rp=B-GBzzcED5u|xP&B$M=tdI7N-C>0-;Ou4y-Ia^}Xm_s9(m;jO+~M4E>xWZ|x||^Tt0_Rom&v#sHFQx<M4%LQuc8bDkqZ$z33DDcFg)J&$;SPGTfL>mN?acc`>2gCJ*SzjKNp>TZFfxdL;?+;$-m?CXsX38oa7|MoV)%Hlo0cff{^nzelWZ0Habf11x#=pT#ue5}q-WMs|Ls%@!qm(rs*r8Z}B^^XW>MwE8TTuatx+|?a>DUG(pLo~d=bZ6DCiA0Lk*^aL%fPi`V^r$lyviG-1#Gt*xs71aJ8xQ3nLIPPjOpinnB_-PASqs+3IKET($aMZ+yi_43W}-H-{$_7OuB%bL3BtN211h6_iYN0k)NuWDK_iCsWR~+q8!8P?X2c{@m;mc0tBYh1$D*5jsD^Vgn|)Dr#F-EP{+&7`i_8?D#)9~5J@$pxLkZXy8t9!NuE4R##I11cIAbHh@$!(Bt8@bB7&*A6AXzy|7Fh|>qVAjgw~@OonTQ459m}S}CWRY>j6?T2%W;u7#Gw#<<Ta2=!Md+GJf{`^_~!KNzBW6)z;LwagLzZv7N{@DV!ne_CZ`rBc_a3rJB>8ks5<ZR<7K7+La&fohZJgR?KW8*P6@+`hX&SJk+^y(MA6Pa)+PCYLbkT<X+4tvuQ~d16ZIcmzjTK>ZQaB92`sUnK}a_-zu=yVIBWZR@(g|xnxGX2Eno;*2(g1a&EV+Cf1ERkitFi;*UhTj!Mc4^)xL%01qxKQvYtm}HLmMGbp>{UzM{)^ftj=z%}Bd(%NE6PocuwZMQTvCtVf5j6ztze?aYr1AIyMJ4Q<ZWI<;5uIAej}-St&`=#kmg7DM(StQcRBZO0PhVYXd#fZ0z#9PS2?pG2{^1IML3z_PDy!Aj1V-Y?rv6%vGC7dChQTA1?1nQtC(=N(b(dF0YdN0mO*JZF^T#m*FTOdk&JVur=dfOoqbB)^42xX$k!Lq%BeyP6bbmdl)41Ft^c2`lBwl7i_;tLV{Lvg7;6nu6ceHr936H3bA(DG!FY?B)Uk?qNS}U6a%wwSgF7F8fwZr$Ch0Ya$d3G>WJUO|<bM)t%5ac|#ak0J5Ys=&arJwUwbfb|Bl4GXNnm4Z*#8as&A1pDBL4BPr+sBvA*HEI@{reSoSJvSLUW`U9ale#$U5OCqKsP)pydwagd29Q~-Rw|$Qe6=$}ZF=`N!N`5HO6F>!~C!Ql1qj1cweYzHf)V;%NL4FheF_{92U@u7Smxg}?JKoDHS5VGob>ZQobOw+NONNdgGrq*y<O)SAdVkEwIFFlgz80Q~wGZ3}GvJJw8NlLdHOd*4EW8m!Fd0<0Fg&m%s3sv%^X;nd8MTLDWW}kdWgHcR=7pfKeGtAL2^Wj->}^5F{(iG3{N&;TleLF&Rl$+3XxbfQoX7h)1>aG%44uUV`#bm%<x|=4hLE+L`--$Pr%5zQ#uUG(J+F1B<g)@nWocqW>g|q;`dsh4qh(nDx0-lofIW`yHIrGtct<{$3OK^-=&*nyDxfPL5#ol)TtzeZc?fVL(DiZe4I7m-oS~`!m0?|v?{H+naepyKc8M?~9-)X6h@V++5^;dt*I~rz1i-~KYs#%ro=OaW`EO)hiZF6xy_6>JVF()}xzA<k6TqAi5_zP39t~<wxH5qjKZkDHJ_mY!(Y9u`)s!p@tHwZHAR2#kE-`^FML#-^RWW(>Cizf5)ZTs>!c|n_AUy=s`2~AL4Sj=Smz_uvY*)sAvlD3|_yLlShl}cE3vB$)S~OEUA%z5CHT1-zmiC>PK&`IiHvb>j<B?_a;6-J+MGKr80Io5BU=JkUiw1gA`7Hp}9qjbo8j$5lIW=O9Be{7|ooN9XSAza%k!;yw+y$6SUI>KTvQ8@OhRmN(4;jO}=y1&+T9nIyl<1a^_y(mAuuA>iK&BsDu+tHSMj=X3aloxoZ|_1pCRPGF8jeB8&)CEV;0N!<P3uj$VUvBd6wZw)Nydb#o=7zEX4TUtE=&Lj+J)Yt;k>t008{d2vhpGlMG}jOB7$$fQ`OUKy#g8}DRK?^ucX_o%!Ut?5DzR{BI6Zl@85;zYRy%u$M4d^0y*wU)MlK`wYu8GZsaj{W!EKD@s@(ed8V<M&FC{~WArSJ?Xt#dI2?m=Bpa{Bq&Qyg-%VNS>k#Pt%ONNjcr;|5G#{&hodWa;TuRjK8;|+zho$KfZhT3`86c2IHUAPw!Z*pgT>S?JgMoUd;0$+s=v({5(14h&dRUvCMesX9&}Z&-%Ww7><9~K?rsupc5VQKnEQJHhd$??8<({WX{QX*=3h<wxJ{f2x+#_wem6kva=a3rG*!i9Z^$^HvV%h3M^~ly2Bc-B{>fiy50F&1s*o~OYiDt27Gl9#kJ6@;uB{r=l;W#%!tq4emVJF25;1rM~G_Iu`55(dob7EU0DyBYD-ZKQedWD^OyYY@Gc!<EkRRK2DAB_blp^kqbOgIWIvA^KpN}W%LR_7;nrd3n4kEfPfn7j}R)hCqJ+P@k-xT#l>OgJ(GmmGS0$%f*^c=UZh0ZsY_z#8E!G53r-@A*PbQPSS<5f~W3&79bf0G)Yh1SS1q*6FIELdV1vU5M()d}l-&0jU-U(ng(%3x3RtSme;;QqSVP10>1$A1(F|tbiJwAqMv*YGb-m<)f6PTzRz6(-pkYfR5ar71FS~Nx4eV{?*nVuC@5?nN!nqdhJO5mx4}Y?Cl9wa`T{*&&H%C+I2rPzf}{j9^}m~B1^)>uLA45Ka+9%W;q$ote^o<U%1{3Y8fb$@w7}OW<tKuw{B-TY?>uso#!ld>!P@L7>59Gi2jiqUVhliVQiP)FC2u~1XCjhwUK+?2kI&As{p8F^H+W!^nr;#4~FpV*d-Z&{Lu;eix0L`(&?xnNZOn?NoWn5NH!u}HTWW54Brz|)s0FKz;fg7nUL|*5tpXHaGwruYBT1SYAJu8PQ9rW{wet=51pLDawVF_IAiiH2r8)h+k_5(_6#e#yMLx@AcSdQg@k5pZe-DpxKS@AmhO+B#1$Co8Ls;;LFt%{4^h0MkL?BBCjjFzYt#X{BrZTV1+Qz}+}50ov8eGIPLQ~Z+qp+vh(j!dRcVmz2=GEU{GydN?~o`XNFy(aepBKUkD?R{YJ3UI*nYQ}VO`Z>5>_+b{ouDp7F&?jjw@>LMMwp7T6(sLp%vOAN*wMeFNPvt=SBhL!jB}i52ojs2n~bW5Z)$PHyfFvarg!~AXjUw)r8XkqX3mQ@EUm*#AnpP!RIB3pvpP*)b6EB3Yy8fs;ELz0#oAj!1J*M5*2q2CsBaUe4@0FS<>F_%nBzAcuE6viyg-w{A~<CmU$E`de0Jr+Q9Zfq{&&36P0lj-v;^P;jR#P5&g^@{zU9eS{cN+K@iulF!QDG9(;y5P|7z}&zl{vkU!bzL#9j4h4hepA%Aj+gd+J~sx$GKTwC0b<(q_#$UX5CO@TU5D^9Ig*M(Sc`W$dKj9?Rp2G8`+DI0UgCPD{RUFQ`+x`a&S`_NC9n&l^w=)hFt8fQ0Vj_a84QA{rG8bisG5Wk4m&)wUFC~ol&P$-6K(|teS4?b(r^Gs+0%`saPzev8kBbB^~{)-#tRXTR#ejFk0K5#$3-pnG(QM%O7$CzD!_(~+<8abczi6reicF2xk1G;$tzAEvRz5zcEzhv{J&E3nddvN)xAaTr*jVJq<dhZWKGlP>{Lte8SzLGZ+4L_*fjWOT=dbvVwfC8_?dy*YU8gP<JEz%^+1r2Hp6raKtTX#t1r$XdZ{Q}AG?;@M=-s)bTNDWuv6L(@LE53U|>|i3XEW8CYBE!sEf5N=T@;1NeMibXePwq5py7|&@bJ$W-j<o7KtAnYjObEn)rdq)?Bp&MsOg=Kr>$LK_9Z+|~w?ky%eH{onn6g3Il2200sCQ<Ch2*hV4FvxFr;!H0gU0_PU8B!_j{MIU#J@rNv@6)-J&;(gFmOX`*LU5USe!Wt$9DvMfa$F?IeJM!vdsUU9t|xBQ0Q8dJRpBw%an|y&<JaU<sxDU`V$;k0wK^BDIB%>kOJ1&aGxO3-$2~fv}%}8(cBb7jd{j0Q@HR|6R=4WJTM5~Fcw6Hy1BYu|5QZdOHq(LFknoLtHkS4+(Du1CC`?cFiF=}8CMZDS#GuVKZ`G957RnE`@Jw38q+ajq)S-gqW`TQ%qbT)w;u2Q1hmFndKYPvbmC{<$M?Z<k!R-Wp#_+r>ENd+vJK6{k$vjTu|iHZX9^U$(lgP<#syk>Lw|m%9PK}*gFv42B7~8VmL5=F_}D7t4<CL6PhrrHEN>i?cj^fa@m_kB)-W5zCF7=23VnyC^SBUPOdST;r^gq)bZ=+yZpBMR-+qP%Tc1O`qCyVEe;0okeADTVkk!f}+uPdwe_;uBNmeWGrgB%7w2E4Tw#t|L_uUBPg<wtiPZL9wJ(2=vs*l>UCNi}S06~s9DS{O^>H~vlUAU)C0{{R3",497325),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19811},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86449},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43766},{"Chase",48422},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R82"versionTag.Parent=hud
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
