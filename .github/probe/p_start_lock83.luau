local PART={start=true,lock83=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BppCE_0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCOg60othG9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtpU#g=>eKV5)5<eINiIq?I$WOPO>-tUThyWr{tcanC`nT<)*%wy$*NGx7>|pnlmo*sI01Gjs%s<V<FMJoK9xFP>j>1i*-ELkyXc9b<G7bTdr+^OshntQ`uN3Sc%X&bdI-It*XXqLB#p`=eO#`1<Tb`r@S^X+xn-UjB@t$wLNd+HoGgtw^y}p8ZL$}a+UQl`}#&|vX&f1@k3a+X<N|A;+YUwCA-n+u4h^`)0-4i#rn*i%splL&8sTYcwy3IJLGoU#VCgp_0_d$CYPyZu?6R^5K-}npq%s<7thQ$y2&slg0a<kw%)J0#)RK#XLGq0M#AzrHN}>%iro30C$$_~nH!FB<F-rx!_h-4JS@5r)h<h<Im%q+xxQG9JEs373bt5@B+1{q=J#Jfq5NWWiEYUg`6u$)r0Ug7&tJU0R=)Mt;JkZ{TU<}G*w4rn9~EdV&rZJPm&hE|F{iCL9L>vKWVssW_bjoZ78VK1$D}y*Lu3}vnFK}RLbK7l;=c`bsOy|{@p1cg@R%cO8k;uD<*jrqie1@wiVpv&bIr>*Y@7iOAF?%(kdTZj5GE||BBJZENI)JED+L${h>7r8G+sO&%FCKIQY%VZ{glPKOhiW1MB2QpsS*-`frO1ONnJ=r%ABW*2$B&cGFp>GWmJ)vkVZ`8<3w|5LDC+@fsAMs1(b<R9v5?L8Rz6!jab#$7*(TewqU40I@0Qx2#G#A%9s_ZgCNjSs^Y;;CnSXsLuireid!WkiDB&up;m>kj*gBL6);RJDkYf964(K$_{ZOstHMzohBOvZg``-N&{_;T*y&6q)-sT~HqizMBsJG$A?&S?5K?osm-VQ&Y0<I3=cDRaB@_>(Qb2*pL@yK+E5+L4)Sr@Ivs`!S-CXx~>weQ_tu9}4X74e+YqoU4x|>y|D+M=fsMZoCiD<RU{oUN<$}~4EY~kZ#w>!g4vz%n>*i}Gb^={m3o0^P09)3=}Ze#vsmxGDvZ<i-r_H&pSsHQTiGZ(JWejL}#b?U~KWpf-RUu-nLtkj2Frq)Q~=X{9-<K1=U8%~Df`x;laoa=gKd(6?-=)N~?<CU(3k+*DwN&3~uW7|<)=hw>z(<gDOr#oHy$Si$h0=t~*n1+;4TK+!OY<s3DiJ>rePNDfub2U6&$dzI>Wt<>9FrIiO#<7-&nkI@FT5Xax_ClSwSa@I|o(J9H6U9nQBqYzm;ROS53&torQh<Vp9}<ua4~9_e&*{TJV^cN3Ag#~@ITrg^pUHWEP&|}n;@PYgtSXLa(moyR)4>6nd^$S$>0p2ZgmJLX#KAc5!|)@SP}Z(vt?F}P#AE~-Rih6L_Ke9>&u%O!OmV8)?miwJR4E$Q1o<$rJrQ|~ka(~WNy3%SnYPxFZ>AXH-G=^>sfVe{nENW0wxr10jo--5_>!M1DABZ!`d*u@XZci!*m|7~+q*3v{w(&2i7ib@{O334XLnx99yBqwwwtwzXGLV`iilFzi!p(gg^gIW%A`aHLlvURlTlI8kgPlz6`~N&M}$$q0S_J^0Rj!ym%W>*5hRpE2%+({-BGQM5=iU;X1XnzYWz=~**{<*Pz|I|f^<SjJGXPPZrb@F6qqE!1rGeg=fsH*6P)k8)|j*TWBPiNdUV;`HeLtvF@XdU03VnTfe7hrspeF(_wLiU%AITi2o^jbQJ~n~x=Cq#!P`^Rl9u98xYcPo)nEuPz$*+6o>4`qojlVAh=A5We5fo?1qF!pVO1Y2A&n_D3aL<Z2vMzU#?G<#|EoQZ6{=Y*CX(y!Ue~$ISLNs5?$Nz#->0hXznx}tRZfr*92^UfWWJDVHj>kj!QdeIh16EU;AGHXK!(Rn`Pa4m_RhV1>*s#c)qVA~f6rB0|3AiXeABKKTm3EXsyBze+ufEi(rY#-x;lr8jfRbf3?B&ar|Yj>)jOG;<9v@_ecxw)uY2YvwW_VzJ?p;KUjEH+()ByXde!lBd^|uF*x(U*0B3{b7_T8UWQ>de3ebRo(ZFOf2FPG&s6e5rJrkREwe_{WHeAlv*Ur7m=KS$%w)dJb*M09lUgyZ&@5<=j@;QfYbMZIR8mrEPMK%~aDr=b~uiqmSr14MKH_Q-oTd_~AJ{W~{#-_tXhK7d314xcZ@suzb1867}hzuG8z+hx>GzzFhA+oYG{FG>^7Wi2Su*%{?ViKz;ixQfYR3{dYs)^L3Pf3-Zg%e2Hm{2Ait*R#O3Zumx*-8!=l7<Y@1q>J(K1dxn877nsDj-lXz!gSBCX>Z6@qq1x*z`=<-u4@MQZRV9(MrdD$gQ=u=&FyeY&lcSgSB1nO%5$=<T3L2OUuT#u$XXM5d(olA|}EDVjwn=I-4&Llg3hf?uPMTB8>O<3X#IBbX5$EScISf^H2aF9FfUGVu?r~hxz0K1Ze^eS=S>kh8?tiks-U;Wp;mRt^O%g1_7Y}F)|08`(C;*xX{v`@6NSx&j7y3g+|^V=zS4ID#)Dj>n`9DA%Sv=vdwe1pP_7Ke~07zNq(VSdk6gQZd>rsuCNDX(W;OOFe4QrvuF}yx!dOR4NUXV=}ykFDG4UuJH2lxS5@~fDZ4a2pwRbJpMWHJs>?eaw3xk6k?NG6uy{FVcIjO2To?-1tG~?Q1sqwG0^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX?9l+qhx8ag5NnD$06-A{z}-0Xl)rigg%hHv%t<Q)3^0I1Oxztbu4IJhlCGMyYVK}6ySd6FQ%WhN+^#~(@!tRdhyYLlV*zCWbpaJl?`Z=NmxuzAE0%wmuFcQ6ukAZ`|8hQrBHWLX&~PRwEHd%ZjL>Dp{$BSXJF|1;fA6Oe678#cDG8d4ukTg=?}eHD>iJj|Bm#9<w4#y7vI_)PQ4G32-tF#p{LQ&n-DhPEolYT=JES7U!9+~~1!y>a!OAy$cg~^v_k7h=YKfpK6Bo`zRJJ5n+@HSGwl7<5Huz2ZeY3jiYg4x-g6if=2Gc}rVk$-3ZPTajscsX#ey4NoWOPRC(KUo1QX+4B-v9bN&*$e)c`M&v(DH*06T`%cOSvCwR(AfL4|cm-*k3{YFU8SR#O$)6&|HdP@VRsiA^dIb?(JHkE(hon8a>U57%@R%E)$o9rZSnhWLXB{f@N5RW<nwv(Msj|%NuO!;OcAV=2pL3KRa&F@AKh!Fs@SzV35HIz$zF-+a_UEqzfGv7bHjxG}2(irEliGvvz9krni0m84KO(k&FtV4~aCgP--I^5Z+g0?mJH(0Uy_(pp8L2>R}IsbQlXI0>h^HF@)Rt@47Ehl|7yjg>{#mPHC<y^>WF+-ka~9+|T|XC08vKEusXLZ76iF3I$RUKG&|#S^YD=qcadNcCP*qCc}|mr|!G0xt$7^81e5TtZ+4Pe(D_ibFMWsiV{5FREB-r3dFjaJcj)I*tI%-``C5=6X|$VKw%)L3MNXhh!SwZsxUpByR$n5ap}M%ix;+u9ib&veN}gP;cLEM_yOAJT%NgDVut<m-B;)L=J<%9b21nNMoCI8C3RUne>GjXU#vKf|CHhDb$00Q52j8~6BL<7B4XMvCv*&3a~*u1tM8Izp`#H{)dU$-P9a7;2ZL2)SmaA9?GIVux;s1XvU-S=$(g9YATkXn6Dz(#c?-L?>*wCC-B<2?zdkd70hNi_B}UbK%5w{!uRd>ZRe9ZUfCB%ZRty$O86GYILqU<yT+fW^)D@w!Yp1IR$fGccO^o1e@0}Fl_<Y315|c5+3r7QiW!m*MFOxtQq+oH~q=IwFyn_%{P8D>i+orr@;-wX4yKhTdlKZj0r%<E<h^XYj&@fM5g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M59l{i*HWV8MiU=7E{0P^3t||2XjBDL$KgAQ+qN1U2`Y8~)PWHcCr5siSn)#`W1|mw3;Lk4IlPoYa)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)YR|x-xUdP>MIu6I+H-~rL!#2hBYYIDl(MLBDi}?~1Pw*`b=57slc6h!ivRWX4u#>Xq%xQU1%{!*4Zd`yE{aEGv0BYBOshGlX{FV{U`edCLZW3WEfK1c7+I^WHM-(otetS#WlyL?q-*AXGVFa(r~9&*peX7nUAc*Km(Eom!tM^%shKt!CRS@{jVh6oWtpl0tmZ^cAZtaML{AMHmPs;ca99locIb(Nb|wuDB!{jZ9ynD?08qmNiE75A!P0!NG@6H6EnS$XLump4Xf3N_q#<b}k5kCu6nZd)984D)X;PAWE>s_f(!})X{N(AQnLb)O;PhbXG|9h-#MJNs;G)VpECeJXA}8yl(H@vAlg7v4^k8x@olaH8#KduWaF9692c`fjOj?F0G|Gti;GcBBU?GW0Zh%&yX=Du*(Z@pPLxI)+LXnL|nJ_yYBa6D=0tz6QfWd-E0#+um2Eb$)hRQ6Jk4zuYhXn!>L99-L%?2aGTxd!WM4<-_2PFp+7ZgekBp8_N0wc3rG)OSO@?6q-Xt0r)%4!%F9v&Ve9+~K)Nh}XYL{WJfK%!Bn1JVfz@dyd2LaLBoZ3<h6j4b&ayuIHJoA<U;f8X{32&1uK;!I#Bd`caR!>K+L*mJ={A|=MdaExz<;TlGJTr&5%UEkkqkT9EjPOCY8X|+!)t!A|Z8Zg%5*>C{icRv6FUU)nWTXTE9K6t@sHl2^;`3u5DL17jyRCRml#|*=Kh~cbMu};S|gaZHs00WZ%C>RUJ;xegFRaz?_=0dp9GwG7Z{p01;ZAMO)EzMs7^m-co0_3d9==P>0%=UVxL#FLmiqe9@1tx?u=tq`uZ>XwTNAa_`44}(2?Nj9@XSWw;{~6m2ivBweq8$h)aoU{6kPuKXwW+Iq=NCG3=cDbMt_Fs$7_{Yx8S00k#t@Ps>*+x`^1D6Qch_WYSr#%Q_^mx2#Y1IRFsK+2ubB@eA-XZM(z%H}&0sT*_@daH2IN9)YAtL#=2s|sluXnwWGH$eRni=Zqf<3!*Ax(z+X8aHy071QYODGLWNlHb`BW;tbY5GFHCFO2a~-jeV7<lKe{7QawakTt0tSl`i=n}(u74<-n6JT{j@0@xZy+AWLJ_Oq@W8d)vP}<DvjvC&XI^<Qbdh`e!Ztx71f?-tl%T?iPsIm)7~8>gHDHDfe2m=rF@tURhM<orA{xOm08K-ev0PA?WpHzBhxiI<NswfVM@=@SI{-5vf^tD^MKv+AM+Prg>(?(tl=`jF=AzHM!~FziwIGH$4C>|zM~8INq}z2ynBsb?xN&+OH+w*G2sm2?oKY#%^^iZg{DrBGA@|OzWZ<S9+#0Y(yi!kSeGgMOUHVfJ+KT|gQyZNvV9%GI=S|z`dbxDjk11?9E6`<;hV!__6f}VW-Fo(9Nidapr-(Y>_sUi%bc+-l?mS{J>WW01G^1cNQf~&IFf=mzLaVOf5v$ptwXNgx%}e6q03_sdJAVetR=QZTE%RbiS)3l3q*3XZI++tk8)%do4PpdmfgVR&x83O1vhEQUblxI;9o3O?D<f$onN~fzQ}I#p)S`2B6{^7kpPjROrPIc`hB0VTnj-)ZEO%42V;^E;aZJQ49Q|3*1!@|RqzK?qNeJ+@PH{}rlI2cbu|l8P6W&u$qXAJ+{1jM8i3LOIQjlE}4c|nc_`$8v(hGT6l1sX0Yc4Kph!wCMOHJA(h*^*!5F-Jr#tO*s{`!{`CAhq!&?8foQop9s5zfXID@FSh|IR>W8)C{2;vw?;YU>P(a|0mM#6>g~#3+O0dq}mjFCBpvC{1=i)CRV{yDgjf2h}R!0|+UTZirVP-FQ*z&a*CPPO;P6n!$&M`l%|^z7*0bHUmp{pr3a?S}sFQ4h}HH_@9aMQ;w;LL&q5cO6d<3V~35Z9def>rBTyC6D}*tKC`K#$&O2M_XCL&DOrH*tLTv(y|Jx?s2W0)Ke`k}>swj#@~p3MLGrh+y7g@Do{jt<3aZM>Pu5+gh+0&c#T7Nb>$S=oM;ziOg}tRh*m}3E_rw%~+!Z?&SEfRiNj+7<zkDN)jp|}9n*imApNGs)noDw5?1vvgFI3rlvIfjmm6LSjc7@rrT}O)9aXJ2(ZY;p!?3}MkEHCdC4E|reaihtn1?lZ_*fk7it6Ae;yWa2~Wc1nbF;~ILTqx>xsvw57@?fISa&D3NN7rHe40((GOZUC_$)(l{8(uh60)U-M<i)?9K+wUZ?}^4xXg-Ap9l72!>8!!l-o_D-Vb+(4j#m$T`LrL-Z<YR$LgM`upt&%3giFW+@SYjwmSu4r7?5g%p6tmEG}9&sq-EcfAmd*2(nPO+?RCnq;+AST&M9u!tV6)>^o0!DhN;~J%WQSxY2@XfX(hM|Rl)2Ob}Lu_bD7dS+!kkTzGbgHU*Q9lErhEDFA=McxxAMH%NvJ3-)nJ%GhYP*pv<lPz9N5b#0{H2NYQ?r^O>kVQY(jOGI}a9w#O|mBEu2OuoqhO+G7H}RSQ3zsP5SA1p29oAFl0Fa+3bHv)wM&Hp9^aS9!1zUueM%tED^K^D>jwTUw6I>r<Y$itZO+cBpC(O|O}^!wUTBYC^Qfe3_P^1CXToSwp__4;(dVdsQiL?fev>0TkT%N4P^Dq<+i^l5xp7ZK{t3)E^7~Qjx<V0LSl4!B&plIAoq!ZnjMmCs_BK5lO#6b2~tY+LhcCAbX*wJ(h45Zfh$jK$_vzOf<K(g7xxv{uoFe!;urQV_A?0rn~*1q%nO(E;&33%e70sf0P}z049+x5J|k!%BLzuK-m7tL*M>cxk1<sRY&cBrO)8Ip$j&$#rEsZ$thZF$$4R1Z`AZc{^+3RszW4Fn5mUgEE=o|o6P1O$oo>r4Ic|7Q7ppj6c$%WK{~K7^N2S28NVrU1bkZ~_=Q}4T|K$QT*U#`$+YqjfiNZxgSY<&IQ+`le1(JeIx{j%j6i>mu3Ijw<}F;y8tA%MOKsZvF50ECks`#oq=eX6DDF=lGV0{RDk#w|oEINpQh=%$uA~|CA?`!-t`O}^Dm5zmp5`uV2_U&BF(VqI+PAykF@`uw2vfKagjGuF)e1=yF2GfiF3H`NMww*5g&L#C(4*Srh#zZKz6mJC%5zhiI1#2Eps4Fu7nJ%43#{j!+e?iMutOv*oC=L@Luq9xzLBmqBW9=zFZGyv%v5#H)YRXp2Hah+_P+52(@6Ty*Xs(m)&$5Wn@PJ&okK8g((ykwO%Z`Ko#;#?Qn<*#2^cXtw^>)jH~z)q)S9YQg$s_mZX=iuL!7Od#@o@TurPM2d~a&jt1#*%o#FRP&{q)M$o8;i)mPq83@E;$uyDYcw<~zs7JrCa^cw&No5OmW*v__~JBOt(1y8_BEMjU;STNr_LXFeI^<>0nV$l}Kt&<zRC+G}&dCzgQ|4>VbZ>=3S?v&ZuI4i?0$Ku65PMdxbJI&FszYnG`gfC`SI|l;}777rM*vKd%-_VDj8fUG4UqD%#lyTR!kOn-T*kV#<)ixb)?1SlIHprq6>U*#unW1X1Y^&;|E;l)dHTsi?Y&tP&{Z_<7VYIdSlM<r0F9@MDR5*exl$MK)&&#Xi!M(<w;@HU#K5tG3&vk5?3kiFvleNte85lG2SU*`f{o&5OhJR_I%G^`1n}w~Io}ht^b}G^XzuO*eUjGzE6q5B8Th#o1b=LWi-pUPu+CEsCvzvtqAnF7wL4hwji6ZJm3@xP<BkykRZ(>G%2;gqedyVcyT)bU%@2&=V%3phY2)`l^3wOa^cu;e6S8XGH4Z3$bcF`hHg!6;;?>4;}B<dRCRF%R|u3M)%ihc`1slPE%<h5(#G{AED_=Q>bGFD<$(n6cj-&PTG*%6VI=IAu!mG9i3$Yg-=aT^Nh5k1GT2`YqMxkw2xVXgv#a<)V0`(vFIB2$=t*+<Q%85}qJA0m6P@`D|XCf1p{vO;CS3V2L!LMDBHv>{%&8R%U5TD+a9bUfy`$FXW6l=fLIXC3F16ijUHn3k{ta3A<)Q9n&~CrgwvFNLO7ih1T%H{c`sev-vHYL2!TXhh~dIzcdgIyYu(BTktip20Oc=z9|bvC;<l2832R{@>C+h8ecjzd`)h6#cg?K~Am+udJw8dw#Z`4;~mZxf|Hayr|}-fj{9<M!qu4N8{hcpf2!Y2zNYNZ+$7Z1%!&k8{B4Mjaf&XGRtiJ$9&t_pC;X}Vbs|E0zD>~VxmZX%n2xVF)2vdaXXk*j?j7p#9)%MD4cV|u>}y901eJS^WPqgt7<v_LOCk7e;{hYh{^<}nh<t8m-F^<f1e{P5Sim-*1Hyg$f-M{MCz$p>g~IVkp!4DVFvh?-!?<50_M~ad6DsLq9TUSSPwXXwu;=%x<@i{Saljwi=*JOwSwX3pHPzO#f&+NPaq2V<CGDYu4QxUfy~5mK@wj>FxxHsSo;=x?Pz2RfGHAC|63Khj%Nroz#@Ir34E7oLT=_q<*Gv!P`s(dH{g&O+;R9(^6x^}_42xvhP1$rnj9kD@B7&kS*6>A#uSjeGoQU6t<SQuJCYv@>m85$IF7~)a4<KiGxZ_{hxp!<Y>^;u?W`GAT<V|($@WTR?~xkb`sje#j&zGijFXm2bEM)*bU?&@HP1Derjrwth?rB(Vvqw9wSS~lwgz_n>|8Yb&U~St8~dtgSh*o>8lcfq8@eQ1$U(lV#fMP98PEorhP7c*n3D;ggG_&9RlTx5@DoackXSB6%;qAMsapv`2pE#`irjGLUM|+oSRv`ZNWETuH@T?wKvZ4ptJT8Ne<~6i)Z4k_UbS&6vSG$3aW_}j#}H4RWLvPcKd&EKt(!y*;?*PXEV<@f#vR7d<cu>H9uek##)Oua_(*G2c25`f5je9=Ek000!uG*$Qh&m!QhE@;DNHEy-beuC-WuNf`v>^|eLAI-%NVmIfIVNsBpq6v7I$N|r3L9*lGV}a7g)?QCkZ+Na0&vSW@gt+EldO)HoRdLMx5$rlmVrmDD$-Da8`AWDLg{aY>+jhWfJu;=5o~mdm;0^JPc(05c^~pVOh}S#iza-B2p!~>%!AsLdf_DD{XPfPZV%7AH;M#6-IS1uDX|Cn?wO-1BwJe<NL|Ie=0?PUR{!|7ULDv&$XyL-Ds#jgF~~t1PZ}QLKBA%C5CJhnAX6ObAdKhTJEFpVL96`^OpejlQZ9O)QJpzW&0`L!pO!0=KDRor=xjFl9aE1V-#W>9m_kTf`naOBodq7gwni0=%>)4AdICSKO2nQS=&{Arw|XR)R2ZOe{L0WHtx|B6a-5}X%#Vl)nAvhxj0$&8Xd&x>ku7}?KF49Zw1~~!v#YsdU439&r0PLwR;0`q0t0D%9nEuLC0?*oTiOKJ%ig8xli-BK0z&F0B@IZTPc5olinI#%dq9pOnS;>Wl&J9ZMHtJ6cv`VF7<^O#Ze901qFd_@9uK(b$AfKn|v`Hd5|%NN^N+hdWfB9+ZW}^3wk+~y?oPf2S1LHQM-zfZr-x%t7#dU6ZKkZh=*2dSs2PN1i`&p&kT#5=~y~2%}S(kWAN=9jZwe^c?86m5Vn8lC4^&mF<wI`yr>OL>$jm$;#!2S2~A=FFKT)as|b79NMifnkg&)xCCO%6f#6Y*dNB{5oX1U(oS|3VQ|*7)lasmf$sKMwVC(GCE`|WV9r;jR1=!_MCb2=L=zd;k&St3bK7du}T#HS%ib#5a4`i6@Igjb1h7}aqKphBr=LpMfki~Mz{Eh%?f-jSUnyVG0vmwd(2jvD2wEvi>2*?hKIN4aZby=^vE}@GBJ`%eA0{P&~nJX@}usn4nI{6Y{)s5u0;%pYKuRoFfqj=!tm~MrPZJfnhuB&A3e5r;uhbD;O72OlHLY_Z;>j#R58JC=|U-;NBKp7((O0gvL7e~4O4S8#0HY~7>(gYo|v$2}{s20(#>_1faj#uL+GSn?jftVLDOBCRKxVT9pH<~g^-0gQ2nRQP%&-;n2W=~bb45wDzfXG~8@gN}6F0%gl>92-w!M+B&R1^Cj=fuATw>khEI<8YP=(;uwpQ+vCj6T>Zg_Ub^@CQx$U!kYu0EVjoLl*A%#jEie5J(rx;fi-DAT7M)eY(3UIPQ5W-!u#IrMv^dviba@JKj2de?<W#`74M3^EX4d)MR?4il*P?L)X&ASu^F;hFi-jEw+z=w4?n>XCSr;*PgQJ3BvPm&2`n+B8pXLb$}s<psyYz7+@_|3`DI+m{0{p>#HpAdn16=gv7vJ5?ty%RyD7m#g(~O!U~)qJLPI0-5q?;R#*E7?Ec27d}DT;QMlq?ZQJ=^81aNrkp$oRYBgkfmn1V3#k2zO!Xv*f1u8kXluw7-8_}vlw$5Xdpeim~u{s2j5@Qp~lMk*Y+#hb|;@S=1L0k4%ls-*;Vy#O->m@|iHj93RZC1yj05JiaSct&u8DUvNLM*2%U93$p0)F2#oUn*;5U3_mtMJ@JjXYpP*`W2YydgOC6MCOvtV1LgbMSx#T}9Rb=n~%erU1G$@Tpy;Hg##l+Nz!479fDu<W_~usw=%T#X{A!0-Osy>MGlfwotU9XjJuY3$Cn0`B{%%^rX#{4wppyCU<#Z$Oa$>SG8Nbl<-AjGb6bo0^tJx4AI!&y1RfvFB&uhEXHzTxl0KZD0VapaQ%WPnc|8T5pI$ef&IW6(s$rwqtas&S#gIBEF!$@y3*wE7!x9PZ!JBA_mVz|0H;nX+OHF=9A@7aD}?dt8-|_aiL?^!T$t$6>0sF3%=3~xi`o=*Dz_6I$3r<9g3Ni3S~Qv;SLs(<J-|Yqm<T+0E8gI5kxrQcZ7vP9=w;C^Ab@TgN8ILmWRr6zgeqbKRjxY5Ft2|wRxt<h3xcmb@rMU(fV~8o2VQ5VUt&&I39xK+2@g`&?N$^EME)KYOIBu8cQs~lx+ayK60>ApL|`6n3IxIF@EgcopG6;a`G!l!hImcS)X9cX=&O^k@yYpH6iPxVfu1E5P99(Da1tgqQa5{%lV#Bx3i;TY-D<qo9|=~q^gi~DtK(Z)<`=C}e>Z)1Jc;KDM4Rgm!}BtXYd4W{K1<ciH?6^9=NqOH?6HO};ye6%ACdf{sUzK1rrEK{F|TH0#_+<&?-nCmi>Q|vQW;BsRoiYfeHf!`n$x&Fk>A>ULR?8$7>OFbQTMe9XRzPQjOr&ab5KmvR>5v$di26!GHH)-2@(A<4AV;3k3YvE8WKpkiO(k^*$`jnr5O1;MTe-b_9|Z<(HxHe;#WwLweJ;K;~WHW-2m-+x=_)MM{C8kn1WXyK1?pK+*-p;6&vLYBji?cLAwID>Do2yO`=e^>Jiag>{63F6auC7Y%u^PTU8}McMc2bcw9!%9qx~@6Y6s(30D7ypn{ZAN|{n25_A_m%OnIMN&ra!QULvOQh;|?+duu?lmGqhv{ox0Fe&AhvfX|5lrpZEqxEj<b{ofH3A&Fb;8?6vXFCx#@7{uGAPRA!P$AUaYx-PHRI;1b?adF|nad)}F7E)XLdiT<K!#(2*#uN{XO!;&IrwMq^!qm-jRH62xiWG`rECrdGO6!2e^;cBU#aw#k#^fSSw{Oz-8OTK-PPKcHteddIhZT<`nXZw`a3Q2UBC}AIfOi*>Xqlcl`rB*#GiZ?Ny5R9pGJ{rARzHxaKczrs>T36N5yEDdQ73VREOG_wF`Yqwx}o={FE#*K~ycwG<rwxDF<GqPy6m%X>7M#xlZOd`F+kPqf_f$JyyzA#wuBMGC83AcXSQm7s3EnTKEJyNxjgi7jlxn3%8HgeZnq+IP9`81f#+z2y)aZr;r|NIW)Aardsv&f=>jaUFB5bI!Cy8Kj8e{^&RUk7pLPGh0)TQ>mWBC&{&r?^|6di6l!WlhVhA!$13{b!pG}9&q}@?*IeFRL9`|$jai*NBl#7ZE;Z~sKy42o)ozJE{$j~cg>7?boi70&x(%J`i@_sdX9Wg`7ZfN`9F%kNvnCI;@7}%`)m<8uj8y0xCzi3WQ*sGfS%RwGWkp_&!!{$mS%wjwU;52rG7hEE-CkCAN&rUhNX@V^<9Q>h`s0dh?f6K6w(wn-4rN`p^Ef6~WgT?DU*a&&JI$)(PB%U&0Wm!JY7z>tXv|@V46l_2oKYoOqp}{-4mHVE;qO$a&1~|$-=Sx`?1yR`gq^wOQ0d)LFR2i4j@aw*cI*#$LNC__OxZLB@Z3NX)YS4-zypo&b=GIT0uL}gD8a=-Z6|#^ccejq#Ih73+K^g$6FhCs@#*SfEhfvAU?H2!r<ns&NjT!TelJA{9W68edv9>k)*E7<4X_))7Zm_kRg{DSZbPYRPCz2$R2%IwVwWnIxdm!x(1sMZcIYAj0Hq0u`p-@|FbaBGFwaBK96H8{k4!Haz=>CSB*|ctI~H;)R_qXV)#W6zI?eV0Ne-hj)>;7C%Vw%p=!1tj{yYGOo#5O$GLODov{slFF}eKy3@?BC6pH|7e3H}tk0?-81{#>@ncc3|m_ekGAGeeGQuJ>~l_y^zlLFH&UGQK3o{|YZ4Y$9rrw7oKRaY6&zBbG1iHSmqlwuj1+61X?YNT`tLz;v19hve)Ww>poE%b*2Nv9HeS+mTFgxy^>8p!KNPTu}7OjtGXTI|<$iwTE=R=)vAti&^LQ>j_|fi~hqO?&VZ#-OTACv6y7=@Tflhpvt??y3KeMiCx8AabcBSi>?XBvMD%8%u=AU9kzKx)Zf0RYF9vlyDO~4WOgNo(Bm9Nr>MV3~a<576Pwj&Dj=zxCO|mSDrq65Y(tM>RwrM5EI9U4na>}mTDRYwy-?2ur=VmLkrMqrRby59m$7)svAh+4+1t`i7AWmuJ91tc@t$kN1~mJErH+P2d~o*X&X7eVdLOxdqyvK!!SI3T?*Nzs;_nAw&oz1l2xx3b?`TPFeL`Lq|@5m#@6+DR(gXV0Pi>6o_}%RGP5VCl9D+4OO1oIwX`vuU-Lr2Wf?>dR5MX`S&ck89b*7w1%UY487U^0!pjmQbt>>1z9k^tie7ZYvW^N7e&Tq*7@TiZM3RVT=rn*;F<MuUVYjW5(C;bT@Mf&O&D_ypYEY><QkDqnMHv>D+Otoo>se0aAl8DwhTBT6X=r5Ztp$yOvy`Y?Xjp-8_TUZJQ#6r{?ubx97-PQ@ogNd&`u@rU`}Ryi@tEKgWikrh^*v+X%gSZU^%SOOYyWj3>m%|Xa0$D=0$SNhJ^;f*f0}^WbZEr^2DVGi<oSh}xTf<@A%)(e@@>-rTLLqlrUawYg<}Zk+Gag?es`>;A3)@{QlNOjefo4gFcSynt1rxYIh7z7xc_F*f77eIZlkbR><j`!ZQKf~nS%DKFX)uPo3!bCSBMt-)!ramrU!NPCW_k!*RAw<yhGNT$6I~{q$2<pQX>nn6?UOzWSh-N+zB869snNz!Bn8qV0s#-U~mZkH<C>&!L=A+mxZ_)zgug>={_$7A*~c`yL@x^8K)Xg+;Z2lux_Nh?j<jWHo~*_g$kv|kfwQ-jJ2YSDg@)tz%Y}x<ZWpi=kzf#Cl{9610mPKqAtUeH$35&i;YER^i`Kbo>WB_g1orq);<e@IH<CvjvL}I0tQc_t)#NFIfC#&#Z)MhYYebe1wq$>YVbpZwS}Di_4}f1W)lOhGMUw-<doppBe8{+ERvF?LHR-BXTl3@NXlj-@5Ah83sEK{zJ^5WEiC?kK-<vv6bg?m<6#qbKH{H2Drq&ZxwiBP&6S-cU^^#$fCddM<bB+T{8M$aGDlAkk}ANj${yWDhSjm7T0#X`Ay2nmh||Ir8b0ptAOIus9mvF%=nrod@bR7`S~sMaB=n&p>Mc;?oiQnwqaZ!n1epicHuZweC3&!wHVlCv#}8!jd`RAzKZ95FhgWow1;1StV^#V>LfVkRLEsuQ#T`=0PM+7gK|B*UL!XR0weEqQe>HqB2j<E%i3XR&hPXmbp2;YwG)Wnj%zgd-n%wNQ(U%WYZO`58HH2lc>D)!maA7r#3le;5AFd#%Lxj%6sDl|^Y<yvIfh17`qNweQQ+K*ef__hX+8Ym=(E?LloBBfmTdYG+ROOzq<aB!1lKli!b>*bSZp&!QUI%;KUuleaaKB}tz!o$`*!f!#(h+h^sY##yT9{AYYGZ*e;;--s8|{Pz<P`{aJ6Ks1ZVIByFW}L8Hvj+|XQR;o%Sr^jH0-zo&}N~H7Ql<E>n(kgal-}GGSoyAlDudW0B-AXAW-oUHF^8c8~X+dY*8s<LnW;f@Zg(y81fB++FG{fw*x|HdZ6tlYn`!9SEYKLWc4j#MG&(wacj2$Df=9|MQrW`+5ni&gSHAV+c`lXo9lyPTH+$!E~DM~dss<5WLOr-Ix<qR<^XrSEEG);!4m%z>mIye)w^ZGk`#*#pU-I6oOFD`ghlSQSsAi~uRT<MSJ%R?$}A3_^TpAK23=XP`Wk5*;P#BZ^cZwxFi`?G+Zp4qD7Js9D%E6xmGwU`-J<L~>w6pKY_HJ=s=4iVk8izkK#D!q06^Tv)Plxy%j&&Ua70}w9(F~)*COQkTm?3Kd^HzvIzIefSq1@|?Hw3l9aW~xM6Jq?(;6EW4|Rr4Jv7>PywIL_SfE*Etv@HM9kh)=Sdg!BT1(>vMF2{YN+Jm34Z$HLIj~)RL_U~_F6f6acqU=NvfMul>H_c8nh*@gI0EAx4crihNbg4~o5`(8kOTuz5}Ccijz+dNi|+`TjWL2)Lect;1P~@OkO5$W<^uMTY)0#YH-YhFT2y0OVxc#!n2D%E3^T&eeat3vKFh?HM$zmB1!bnyduA3W^(jK~eZM3b+#OnbZCG9x3E!Fq0J`bfNI(t3pXe*mV3t3RvKj4!z_n6-52S27Wl9g6MF6HEJ_@k41K~<~nND(CIsiKWH~=A}U~Pt<^`<U{MLbHHGW!i2p5pupCp*U>FGPqpsqGfg_7L^b#;mM-1I@Z7$!o+T@q{@TCcY_88%^6|K{I0t6k83M%=Iq!c81gD#7tj-<YnJa3AYJDqJ%#G7(W;cXn_jp6CMwuc81~nLirlA!pH~rHo14svK_Naq{SZ{=GL<C!YgXh$oyQh73$`@>3PPsR&LpqrC3hbS=v=?uA)uUQ-vp`v@ZdB)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB-CQ&xC4_OPgFAjclhO!apn)_|!$d1jI)m_HVi+5b#E}va5y>D)W0j>kz{&wX2T|fCtgVEhVgk{mNMcRWM~Owv9^^V=<*tQ=NE8l+1~-SZjJ7EQQr&)Q=%NZFKGk+5o*80kLp}@#hjiE`H#RJo8r%71w*jz5O<}-c_H?N~7?J|+xfV$n%P><wK={q@_V+2Vh!`UjvA~gt>AxYOH@{1Vc<B2Ax9wki!GES7{YQVe|Fxd(|0~4e1g1Pa?#EM!Kzg9ytHfcvtHD!6_}4uj9qHqAx4Yt<S`gy7{5%vCfnL~u=!JcvhlFJ%Ipc_VN%S_if%NpWtp4^}{#}0a@w@wWH6eXFcOm&^s*qsx&vg2~rf~2LVcp<!!p;V7;hLqLzOvNrc{tWP_q1OA3a%F_HLo|@_3BdY)9<#=!&lmOn?g0&tEGqR6`>8+i0+PxIaQju^22-n-W%@;hru+}W+kmPwLNJa$@iXhsF{^@hTfWoTry1a?N%n&VoBPlzJ}12(H<6N%NBEne&N}!+{Q~cmky{|MBo4@R!*0{9%x|ODD+UfoJT<_Pj74`j29syFOaxs5t`ilW&(nISCGpscM3~N%Emv#+N0e<*@~XBkq`aM`W>qFUg$;QV){cT$APQod=-NJi#y+dVGkqATzG3zT#jH2_(CmE$9+;vOkKh)L{SwC&koF9nPHdqm2>1bhQ1|!s)EbY0d!jS)3MJFnrTDV`bbXLDmujgWR{Zi2M^4jQTDe9mcUt(45P@4{S)TM;N`fqEG?rD;M8oZF<*qZJ49ON3ERlhEq{X}JQFq&EYtzVFHW-Zi5AGr#t)E2QTrzdx>4sC2>zg0MT`V{zf{Y)m(RD|a~eiCyr}1gpn)EQL7#f(c^b35Cvh;%x)gsJfO>5`qYb{5gNLLb$)B`R?^v4D%@3Sh&e?J&C<U$TKmdNWU>1$iKNEy||C&O^LdVlg_?tfzWE7q*pSiF%rS%K}?}Ar?fxgJDOl5)a0JWB8Afj*~iQDax1@c}IyF<l%iXTLTzy`iGrkTJ81M|@b+fR#kl=WFag2ZF`)44?7hr1YOsKxZ@7-?pvH|M8~QBn$J@{$xMkNa)fP{ChGZs0vK^})zMi*fmJ=Ddvqsv$&vq2W5ewmYAMoetq?0)}UJI4eARe)sB6*IA$wykFuL<|qh~9>PCN%D>$f3Uyk&%6SXO$+XDYkCPe#Mev#<42s)=X@19O$p|Mz=99=VE&2+=d@Abq*CFlM3Ct7>qt(Wbg``(w%qWyuyFAj#RVV}cwtl@l<M_BYdfHvP8apL1e;OLDvXqTl(dk>V_C`hH>7WLjXK}*h8jTgXWHLZKK<Sefi6_y}EzZ};R(IOG_$mxaW-V7AgVC+Ua07l1&P<dvL#5W&rikt%H_f`wu~l7ZB4H<j8Myo|lQsQBbO{)u#5lzjw|_oFCc3<vg<7k2E@<XYk?Tiza!(2%$&#U{$sJd-WI7rFNAXrk-ohDx4rGifa<_^iq%$VY0Ibz8Q;An{gmovpCum@(sCs95TbZJ_nOP~<LJ`iJ6?y*TBg$e;A8WAV)E$%_!)?X=@DKqCi}u4_UV7>6CPw+nSQqkswVk)_^qfz5C*gLDBt*)vx@;(xS03kbV?;Fi$ZM{;_Xu&blsnFxpTW0&F0rmOn_I@n<6c8me1qYTHY=AWh>V^)eI|V6VpV}Qz}Qq3_W{RVwln5%8NZ}MD64E$pW=jx<vkGDH<{EbQ@Uq#sJ)pKeoT^2t+-PU_C9cP77;*WO>8qO|CTqXAV|z{ZX6rGs4QO7PzwL7ONDl&g%bfo2M8Y(C#;#@VJ(NQwCeP}R@GvyRhjD{gyg>Vk2CGDq<NZ93bSz44)G+OJLIW!e?@OgdXN#l$2xkx%7wvhTOY~8tpprl=So50;-sAQ{hn{Cdmm$+&e$Hsce@J<mB4%|>+FPcTJ|<M4p=4+jyxNe-ShnAJ`XWG-ma#&Wzo(nzBI9H#ooBnrM@|q0!~LT|8nO%-n=1wMcaJ`Y<dqkPv^$tum`vp{&LxFrpp6B2<Ww?<_~b`wcXK4&MS4DC$O~vg0UUc*PjTGtKt`|58xOYz&xRfuF1_-(VjjSZuQLS#pJlM6Ut2wN}=~U|1tLKxkmSxH8vXvIV}|X#goLbgy`=N5LK%IjULx%TM&Ao2>tU5$sE${qGC$8bOa%#n=kS5YL2H0qNZWu{TLeH7mTHXO1*=Hfm)VueenEjWA2V*&&&gQN(4aVqYcIWf2{typiH*$Meb8AW{GrQ`T(L;%AbpFR18`){xxM*t?fgN=G;VrGNV|(lUcL&EJpKun*$U63gT=SYuchNUvk8OwECbx^3s(zEouoy$fqQ#l$x)%n9Z(33y*Xel8{mhlf5;(2AiMHYePJ_7XfBF141STfowFK-9Xgfc8yiJmT#-8%U%J$n?OGVq(FDhFVBHV)>sqb2%B!%JLRaS!y(p6Z$L&;RUfu5o`|(wtc>)hT4G#tnmQdZQ6V>%@dIv0atNTU;0pOTu*}>98q^IbR<AGQ7Y*cI5p0nFnrZ+H44|bQBw=J5wF3a>1it{g0J;E`iXeR%Nj-AMei~lp1*&==X@nxmAp0^E(o3763z&#|4bdheBMCzzW}3uPr6g_mSUkT!lcmPkAv6kQQsqLOevn8+GxCd&LK{H`0TK))=@1iCeuKP<6r@J7nI)}-C&Zq$kJDIhWFf~${8`=@I3DT4j!ocqeWPO(QH@2h+#D4hL7`7o!tFm$8a0JUO=L<cO%PH5ObD9!!41V)RaYyDg^oJ@s-bO|>c$Bq5BtMk<dGEW)3XCgbqQ6kD8ee0XOWk%<^=h;8`sB7$&jFlk}|5EG3P<v4rBXdbC(<mK__3Tm+3_Q*ybP%OAM8ed%PUkDjHVf!w4tlXH%_Od38c^P?=`475wYxXqCj|z%iRVVsaZZ13ZFgxS@Mo8>3T1BV!BKFzq#ttN`<*D3LI^;HjzNkfgEy+3TnPQ)FK2AJ6mIRP2|@OxiimnozhIo$oYH=qT8%8N|^HOEt@B_|NT>j6F<8ZSq}Ylj=<p8k5r`G^e^G55JO7M@3Y6OgSHxxFRknti3hjjb{u)>h{V*JOR69`@ed=po5ZA6^)yn!@f8Z<&$fuhO#?IBSP~_OX`sYtM#IyQTBftM)Yk;ijq4cWRf$wg3P$|5-8ZYSj1U1CN$*;X)KZ{<{sT~x@;OAi=_0VA!?Z8Mzxzb47Wp@f(nzpR6p`MjCNAm%o0RSNAw{_Q#mSTEcs0gF}Y2Oyll7$m6^~<%Hv`Aso6S_*Cs49z%rI4N2=NVk~NZJ&^al|HN%o$Or6k+E_XyI-6l%j6tNtOj_WPwtLXCBea1H#l<-&`x^#%+dqXRL79d_>G%k)2Q0mr`E~SRa6zheg_bhv81uo*nYZk$>rl-v))A3q<Kb)Bq83W#fz_TRGI(t1vL5TF?x~Z%#VP>|ZV$T=gI8L6$mF7Q}5t?hHM32lLekTO1fL6Ylg|IX&Ayh9q$xNos!=*;VDD%7_WwhKSM5savhj*xBs4K7OgMttYFbhg$BibsM)dAxW<AThPh;R%^<D86?B+0M_SV=#u$^m4f<~27lyNQVq1RU|N(~%Q}XcEf0s{q((y{qFbj(`o_@$Wj0SJeb$g8eu%Kntxtc)#%fN2}?ACOq(GswPKE6D;#;{m5VX<tYW_|EC%|FvEp@)b$d;|1vb+Tbx~Ur*Npc09%cBD}`HXj`q43D4mI_>%gR+>Tr-xk;`ll)*J3h`axwKbNtxZMgw)kY7|j!2R=>2^6<CP2EbU7HL8mg7zz?xoX+*2og_XkMEz__#PB<|QKCcx&7@7};c`&DHCC<}5L0F8l7fvqwY_FBGvniX=*JPwo^>0QKO8p-5C?PcZ+Mw=xOUm}=wvu~xy0e9{(pY7=)>ivo}p19lJ=|(6N`EUG-v|L%`JIuW0IBR7#J2ZJHVC<K;xFX?!<nS?yRs>)T*cnWgKL9PcuqaGm90`f&IVzuZD91N5)ss5_6mNEH>s-hzH<UC&GSB>ph9O^)>TOAY_>Z9mX=KW?MK7Y2M}E?*_J&`3$()!ghZmo&ybnJ|N0Lrv4)y`~ruDGJ=ut|B^S!iqA21(KKH&_e)sdcZrIp>uaZHRL2Py_;G+0jyH`cgCw=;D2xOk+7Y3=hG&RZ0i(uB1SS_RRpNbC#kvp`$uPB)oo#Mg!}@3vJT=IaFB>TxssHY%1n42zt4O7DfC^E+sub`^ZFgwBY0IBnPmdR*5tAKwLKXzc8K2a?riYGfS}tTD0`+fjizY@C1X>n_gGraH8n{T;I=W>cJik#s`}*rEHciuabq0sNNBuHB;g~yxWDKSr6y(&1Flw9))ZIQn(@i*l%@_x?p8tZ5`keNd252CTGMwvHG{;vN@fdOZhl3h02dN5a1_Zt**~%NGx=&9dpmZgq$iOIOV2znMfkBM=hvaR`8zUh20nctqZom0_rw%s2kdYUC5T_ibJ#OQ(ME`=o<&?{+`Nt$Hf^UA{<)VxJ7(>&qzW|TP?hWosU|MQ;_{UTPw$C8bA6D#}?-Wunml_$S-FS}0d-l`zhdR@yTkfaL((|`tf+V#mu#$E&hNmTqb_-{6B$Srsm|df`m2ObUDRV)0#R*p-UE6%|PhGj(^{tM=n);vzD1re6F&H}N!`1~;fwGOm$2+=CnYYNWP;tzV+)(%&OIWV3=eZ_v3Ie6)qO;n&6REMA6V;TtedS-*@vVa}{{RYD0e!o=SpQScIFd;ns04v|fiw@-SsDnSZo?0?$52Hi?-T~#NQXUGq-z9))Bt<pr|&qaH7sJ+F1r@haBB9&4&0VM_1go|`;EVBKVyYBVilLY;-D}Yo=bg)1mlPm0W-}htGYvR016qIi|Bc?U{@ULRZ*(|->G1wQR>6lc*jU{G4wzo4Ieq-KfEfnt#8z1q8S-ZG_PNIDy`o^v|jsOl0+N!hBUf-=AL;asP_(?Jv1U#vTmpy1lxr^s7;%h3h;BfmV!yex`pkm7o1O_Z;Qw~pH?(xPvHUk>jWVnX_lGWw)>W&*IDe=y2qbOIl6Yz%W)YA-kQWhDP{?GD6Qd!pGB&qz+33ixZWFZ(h(t6EA-R4VQtoafIWdhFR&pRAKxUtnykahQ<)XR`C+w93-ve>pOgkNz%a2NnWf144dv<b1xofd8Rde>vDM~o0VQ>5@E$-()F@N8i7{HJX2Dy^qUXI_NI#ox!trXDLQ`>91VBYW{2G*ut}otJs#h%O%7JUI(sK(%O!yyln1si^fY}+&veT_7kIQ1#@J&3AH~UBic3K^kXP_s{k;35V!1mxpzE!xnoYv8l^zuB{lY|)CmL0n=rGRT~d$V-O1;kx*-uY%r#C~43P78-iL`35RA`RRmyGvGt`P03QZ^=h;Z=wkjWK|oVD<%+%KuvG-t5%R(8(ioaH&194EC6&;#(w{zJjKNccHk8T8At?e7VS5ykMEKH!J?|GUPz1Q|NaO>j&~EI<vtiAVWqP!v1n$=S>q*E;Y4S^5_u|%RgouNcW#!Q5v_eLk#Y>o>$?Y(6wZPQo$Kky-l++t%`8UR*#jWi{AQP?kH$KjG5>9n=B?PT8sg{h)&i>y;n>4G^KXkZAo$d9dl7!FIp78N-3Y1cfA=HA_y~p9sZn&ubpG#u2+kmeMTxJGw1m$<$f~Ed(_@vP)_S^Wl3>`cv!n0iuMLY}wA==PwPf=Rb2#e|n7O_7)|1Y`1nK2P6ujpLIn|iMx)uqrIcxWpJj<B9;6C>8b~A|=_P}{qt;TZg|DFV)D4ty@b*&t>OQ&SnKS(wI0W*Pe^9Y*ZbVxq*TzPdBR?MD@t6UxuFVaX7UXCZsHO=_qHLKlu_mKqIVK9d;E)ZKgys{_E3#UQh-j}9c?Lia!1uJAm=fM?TVDPMSO&Ivye76O6ZY@zvx}Cb8JGGZJIwQm1&mBn^>~=E51gp$czh{yFupL1Pey`_HU<z}^VbqYyNS51ynkp@(>}7##o+G<JRgycG5H^=;mMU_TeXd3zbjsKA4J+~LRnmS0<T-;;Y4zkPdh6BI9ckWNIc$xx%CIDLG;-2Zf!{05iU9Gcdcsj7XZ8$J96%}^<91SI2G7#)C^t3PIr*lt+;+2>D+Gx!K{kFkpn!*oOC5)uW;fITV*~}bm0%k{4^O?vB|M$g+srr7Dwe7i{;JO$&J>tM99UKuREAU**^S`hg^6_gTWW)wt`Ro`6!~V7L3e`7&4j3|XP0g+Zg~IDtpdVd!&|>#l02_|mIOPLhygTSkbAl@g}lC+vGaokox>0nicv#QKi9c>xKzsD$3hvU=tL<3=uH6l<3#wS!>}%X0h*?B65!cw))>xD3y$Bow*de^MvpC%q0C&D(>UyjQf;UkDN2Nyhgrc;Eh<F=+lqMl@#I3Rzlm#yg9|$&_9M0MQJB4vW-nZ?!GeOVmIBz$KNc?!GaC{NNJjmgz*uWQ-*d8P2NY0?6F)3@SY+u{!kB8|0fckuYUJ<=PB1ZUm0BBJkW0nOci-b33CCjFw(fB2k~ZYPO+U7@9z1xc6R^T@16)N?k;se>CwfRN<d<tH29SgbGsF4Me<+6T^)D>N87lM<<wFFTRRa92+a)Od3Fo%lkfr@Tw0bHpi#H0g4fsi;X<N*ixy_L|fM&hk-sFy@XtCn26Vc}Mj+#1v0u@<PHJm9x&9E6JX?AxB^9KV60`OSF$Z^v+qG@YJ#F*kwt*ki-?g@p2L(vT0q8AFCPtz07xW4+QBla6ij}X1P%5l47lr-BLASOMO?y7l<6F`{Db%|gz*p-5Qx?C-e=;AGL%s`5zJupb|xKt?6)RP3(?gQ*(&BY4t(4>=Oa7H=g{(GL0iqKf%1LM8%M0dD&-ETRa;aZ=h-KHKGS03O_8xS>wPQLr0iWV3<!}dBkTu4~VCn7XO^Ut6R>YE3%l@@nK4Tzs$8KL1-z^BkpAbvA|%ONF%PQDWJDX7ojF8Lr(lP}0PBfarznOU}3O!aAiFCtQl*D+-a+E-^W39K1G%!TS$LT*@~Hz`@eccG)4czuglMW#48d_iSPl*Zg|fn9Y1a20zQO$_s(L+YIC8v>FsU@3I9C@oncd7Z-e3xK3QMVj*9dHzvzqKd5=Ymk?F8WKNyQtng)&K61BA<dhMS_Z`&Mm951_c+!s2Y-`C8(mkelV%+eM7#6QX@U&j$pMR`RZduKTT$p=0l7yl$m1*1{;u2nH!us-3AN55mPnu}T1J2mNeV)PwaOnAn65J}l`d;w4WMs$Oh3rH6H#NUrrpXMm^ZIm9t?<f<=>qNa^v$x`mqVQGy^$|l(d1GY2n*f>yoJaTmSq3)8rE=!t?i9F$(cyPWQpEx;{l8$Rc+xc^+DaucfoccsBh4uEsNLRGFscVfsphOHLI02}iP78BKm%blaRrKmGHgeM&OmQZP7*6xMYvUi9V%XOsw>NR+rEu=o#hJGxzi7S<DxK5pU8l_qu{zmDSDuHRU|U#jIIG)CZC(c#qp@tww!o3;3%a$iJWy|7aWa>vB}2)s)g+5j3Wt$4ysmadi-p?LIX*b^?58fP*#y<(E`5~2}%!%4<81b>#-qQW0u)D!v&$kzudyU6QC)aZrYw9{@KwO?P$l_w;h9#oZEw=U#`qc8KH#vho>$naCqmhDO>V1wa5Hw4ZqsH2jpZ2o_$%?A6^<I@Byv<ctF2CedjK8c#z+3cZYJ^i7@7X(URhBWC|m8o__{4Wd-RPFHp`*&?q#5a`Z9tC40@=7{X1*X3xIK(3y@eT>vhE1#<i2H+fLwF|R{}-6cjU{Oh{)XZN5l(Kl;ew+_Wr3;U?~G!+iCH=P`CWN!Isz;>+JPJ(KOvH1eg0GE^dEYK`Ul2%bC9Mo?GZtiilue7`J!r5bz%g#5^qmiu_aL8QnKTrKbp&bwMsX6i@~>>CAz^NkihgydWzN(F~1YSP<Ws?#gpBG&Q_>7^yLPK?%|tNTIk7c1+=*B*4l38m{c-9?AOkP4E;V_^26$n4AozsV=~64o<@)!M?Xt!+5FYM$gYkIlz}IJ@kzr+Iv*g-gIntv{4UE$2*T*#vJZ!;_`w`Vt^kOaq~^dZL-!6*f7Jf>AtgA2C4PJUWhjMf+ysMdW4u|TjOl6f!fxa@0)tp<NO1gEtmrsK_09fw-oPyq2dIjLvTdweX~4O&RnNQ2zI)}kW3Xp=8^li>ePn2V7~&x%lA#9wcG$gZ^|e_r0T|YPmi@F>70>$OkmZy568!1E2}Zoh5{N0yaIM4!&*aFg@5FB=Dmj2GQz?`0vdtVP{q5B8$LNNChkbFtLEbEck*G0(q0E55p4PWxvNX}zfe=#3C@}%0076J)A|e0_2EoGU5c4fetw$JEndh`;NVxj%^F=Kd%ri<1&A}(w*!31<WA!gV8+e2oz9S@*kjZY?mfkyu*F$NTB2rX^H{{;SsGtj`gBPprMKVwT0*MJK!p4l9_7Tm)r>^~MEIQ5NpbQ1wgY<`XB>Gy~H$cjyG&1R89;%B4L&O^bI`_0KM9@r#xDA9B!&nGHFfwz14xkK?D2!Pffp2Y2vmq4FADUKShLi4Ni1p?0S-w@^vTvJ6WcTLMmR$MD8IMuwVVIh!0{Q~G0;U4ay41s|SLajzoR=7)L}L_*h1Vp>0_LHhh)j3^1BWT%;4lGTPC8HdI*$`CN7rEi5DyHZNM103obh`w$as<@$>1U4;7u!N0T|!_8fd`8wN<0asXiTL8?ifB5P5j+uo3;MD_7@=GipsWiKxa&%pM~rYLbcUNRHGbJ*g1KlGrAN;t}I0uVg!tF14M~=}L3LJz<(3ASj-VoaU+GXx4fmARH{n)BRFgWuC=TwUpjW9S{x_98@N@R$D8@E+NVjtq}|&Jh+mFMpT<VB1GUo!5<FC##akI-QD^B|ED=~I+^Y?$7<JUh)_I9FCyZ2h=>5<0tN^XB#-M-bUki-Q#KP=G><AdHZUjLdqHim5gZXs_~9<V3u;6J4i69u9-@v!ksFy%Ap#L;FkOtL2@euP8XN<lSE?>q2}>Nn5RuRs(`Hbo>mb2`NQ7kFyCF|e<O;YDnc$MmQ%}|5+6NC57&tJrS83{;rRx?05ELS^wzU*bQv@kTRI(9t>*Ili2oO3~%TM4MH}J^d`2Y6^0n|9hgARN)XG!U+@l&MfWHiv40SK?a0S^ubQhp#Hi%={Ka=jIBJVaBK5nw<@gIW_nF~Jex*8>!YepKMdKm;Z@GTuW*7(&EB_5T_@Ez4nm0Aq!n9v$Mwkq&xu&A3k72f=JOvu@G#qnaI@ueDRHaQjXeA`lXFTX9#15FsKWM^NF>7p?fx2xB-gIy@5F%p4bH<{yX79+oP#8d`bR`h;`E)K;9Ou8-QDzy~c4PZgrtLz9v7{m&PTo_ckn-in{J<tIkLS`Spvfd@3;0TRH#!vseJga`w8Kx?fT_y7eg5Mcn03l9<^)in>tq!a)S0XX0S5?}y@h(p>`RH|Mh?ABI1(R!)P(ydjZH{Uy1D&g!oif)ypsAd~E&5?wq$*otXj;poVuQb(rZN`*JlHWSnD$!b{==zkaROw_Tk7~`6yq?{$G)+;(UNgm#PZ!@BUF&$F0rfK)-%D?&g2H9MP*Sl&&pJhUC~s#5@+66)4SKO~s0Q26z-T5-zcVrlpO0}_nWt%6GS>5aMxPe;^#`+^D4o%xY3cmvAK#^|S?$KVlFc3ftg={5ds<%d)1lL;kgI9*LSmL?2T#py&L!pqju&D`OB`TipI3q2<sgTVk`6d=&;@dE<MI-pI~b=$J?P?o)AE{=c2r=z9I_VH7ukOYWxxzhMVbAkI^B~X1!@zfP{|>GC@8H-;5(+}d_o>gIJtPib|^atFI4y^L*BcWa#co!s(klCVj5%N@nOo+)Y2%=YH{v&X*?bwcubb;?dMaS)j>>IxYTrRZMiwp_~z)+>Ya(rf6<qwSkg^c^pse%<$|@O!o$jY4+jVff33f2;dL%2?u3;zuCl9z5?>3SbJ6ka%hS=mHJVqN@<J-`JJlU#9ZUL@@~QZAs_ankVDkQBv{P}i;Xiy(p1#rNUt%`z(f#1HGv+)ULdnt@uLOyenc1z=;c1$X*so<vE5dA3Ay)MkOBzRR98B^XCqj)A|9Q}hpv~JMO^Z|4+!&TRvD_jiff5EpJ6ZKM4rkLYB76^n>D({A<$9xdh(;kdiq>$ZEk2VIv+_YO&|sv6!>~-KQ_r$FGpy1S*(I}S)Rw_5gRf(CEU2lA#FM&AEX%UGWmj?Iqz02<FbCrWckVP}$J#ipar$ABu3(#Mf`xZg7)X`vONc<2FfCZthG&eA;U!+Rj(S<1u27ZyF5r`oWjQ%BP_?<JRXk@|kT)@fOHFP%+u~+!Gb6RmI1CpiCTa#O<1!Y-%Vb)kCo&nHmuxI7aht^6kk~5v+Q`=`p8n2$(-Q3-E%>rn!S@murp<G6QD}&bO9-W+rfnIiWh5LFyqBv(sOqY=&M6=Jq!XR2bYxg2KB3}y4ptsgfzc_h*SftivJ*l(rx<yB**+RokM8;8VC3$7YN{{MOp^46ZYelXiAC-@W+Rsnr#$9~iVPSA0i@#P^V|$C`)Z!fMLbOl->sJyP3o^@YZTJ4jHFO1FuEwkuCVchF$W=y!0!L9N3$J-&+F_@gihfG<DboKV|*^o@9)=ezqwVmMA1Mjc~?Angr|eolPcum<k#i!d6rHH+$Jwyg|Bl2E7&_;U*DeX=Qa;7!wKNg0yz57bm~6G11wDlhhrzDv7e<$U7M)s>kZG=poE;)PAa=}jUO9VMMC-Hbt*>rx`M-RJf59aYMks;CYn(@njv?uk*HI`hoJz^Cgb)LXzyKMu;hE&7T>cvyLgV)PfJ+e?kyLGG;4(=Vcl=)TYYwhm9MWNUxQ^B%Le8`!g}pDt)HjX%UJznmTgZagA}pOs_E^uOv6bE;_%X8EzLRMvS{8WAIe)y@2pcoI3Fuen$ycy$@5-RUupaW#i3wqG<C|d$t7bE`9zYTA}g`ttm{_mx1H*~Djd;$362}ROH{rGmDVBZ4*VBSDN>uAu6zjxnprS$KZA)nW+_8w5gXU-<O_JTd!1%q=>Y-9l>NZAX|46Ly(&?MohmtP5--H_$=53EY*6wi-Sj3rW0mH29)!8hXr+juW^>nI9SvHkUM@UkmNo|`>}8Uti6N$tjdQh&H60?)u~v^}l`wjwd10*ZUF$BbH{$AUr>F3Qqkl<DsQYl9?*5-tt3MUpP6wkzk(9|Ng@wykJb%K)3=@Z@m&O`4-qVz({6F?OC+u-z>=R3GitL>3q%`bAVN~Y>DMk}s+Y=c}`zA6xCLz8PHqHF;coCI2ONt`n?MUm4IMY}qE3K98?2HSn(ZdKvOGXSTC|yk^5-BD1y?(7(GW_)epVGKOsFOSk^ODDGvd<`q^(4=#p3|13C01)%^6ItmucTFJjO%&Oe(e+Eug7?f@;rS#1R4G_3m#y1QXYLi_E2zHNI%c>Xz-88NHV%3CM6`Uzx>2oe_79j1wjVu9TqW9^g_!!V#Wm1bR7c00Fj8Zf#rEDENcIDgt({L>3j(Fs84FD5I2FKZ|usDiNj(46xfNQCzwEhiweUo+u*6Vi^ex_Xs4To$*hg-G0)c9@Vx2q-Psv~xwb2Uw?YqA_?}DCT@ng|kw^@Bm?V44dJdxa291wAuAjoUG>6mMq*PT^J$&tiRRRYwFkEG6t06WtG(1nEa5jq6DDt~EO0;-w0WoM{nA~hO8?39%Tbm3^11(LoR2o=m8X%7tGXlATFS>gRt9q+esLq%lf{7YNYFga3DiSTo$!5cE4RS_gLr0v|8j03C=z#+W15ql=p1NJJYB6dO$dgDcLNYSyCNo--=n1ZP;U~a!JE(_jTH_MZ2}Pk#B%MHyP9$_bkv@64dC#&e%c_3ci<z1{67qtq+EziVl4KYe#Ol^n>#nLS>#jQMrzVrPU7~h*o@H5<L}HgJKCFV<CQ2%(K~4o}lb%4^L|WIfl1esKvFbOiZ6+7Fxvi3w)GVvA8naqbHAZ1s6jh|Cn)8oEQCTh{LxGaGHRZ{tNE&lghu#AR6<ToM+*b)Ki6g~zG$+-htBL%KZtP-LciMm8pe;DC6Wgx<fyB+WZ8#8<PrE2+yCBd8pUc}XO4B-6VY!kIM{at<;Z%*OS82LJ7l0S7t;8z+<Mm3?eKj4{X~LJYtJ96q)k*1Or$_5v>2w`qqz+|{;A?4$GN$+rr6j>8-^Dq*k6N~7la7MAG<{Kep^M4|)IRgQh!AR%XWd~mVKLNEKMm!B0hke})HJMBvnGH7(?9?yB9cyJBB?x0ld#DT<iiV9$`J*mY?h=Usf;oV3;+NKfB+yM004*s<Wx6W-<k+sXtQpL)j@QX@|{F^pqWS5m;)9gJ(rztc1Mr-xYw|tjEY|E$$uK>!tD=nWes2%pFZh(Es)9Ii#=rfJAxS>w=s-PM*|2(yXQEC;lENWuNaH55SJlL8}gaJaI=H1WqK@z(_RU1U8MPI^Vx27O~P2DBQY|AVQ@?dbrKgBPK81(07dzx2f)6xStk;Kgz(t6?YaxD9MmAEKl5{z497oYBEm!n-%!Plik|h8)kz?F52V~)8bf)6BwDVC>u3d@V9{1S8lhzXREb3cn+a=8|H<?}<Mo|zsn)Tou*QxH)O+Ns+zdDA(`tPDwe#j3{$O13y}owZD%d(dy{#ZLIavN6xPzX4=fxLP8Vg-|&qauAbPyh$W?=x?7Fs5w34PQOkd#lx&tnML8qgA|`szZ=Y*@(<nNXZNR0Z?d^kNq)Ln#b*+20f0cx+(-f`wDpLJ)<Ot8}JY=`$=jmz&HJ1$i!V@7h=M$xME|K*(C!rPj$KcLC~=69Vqmyqr2BS)95>UONPbRAU>0x@bvxgs^*>wwT;bC5MM#be|;6j1ZDrBx4J9&ZF=C4I)^sI~1)>6L`N5CfQCZIcUZIfV5bn$$IYgoxiYeykIC2GTYLJqC&W%sD`t1#9<8M{;QAf_VPR`gO->1#&mpxOKAPIVy7Zi$5J+cdg*LKiS(o@IesOOAQ=oT*RM{wwa4LR6TRg$`j8$(e@uui6wlczcd8?78d&s9&KWfAP_ZcHEU_6^<K<V($q7V;{AWRw%-lvSm_HGSy!dA}9d@>~&}j63VhT`dD?RW#ilo59C>HWrsI`&C8%{(-m}?<jf#WXn1h$x@CK}?)aJU&6fqx7yFw)Fmf@FuRdK2J?QCXh8pVq6x9K4&Yf5Rvb^e-x)20;_lI(C_~4%(Dkl6keJMPE&si1Q#Wb(0Xn027Qr;;x-bI&EE5`ijTKnn+#>ubK>Ga;YbA=A<m5n{7Q9OkH*osOK4b>?<K_lv_CEQXX(Qo?f$$j4J86agTstb6Z7bxlvpyF=D`hEvjoWQeE6<s+(N`lMG45Ykszk$!}d`Bg99A(66z?nLAC}0xgrt+l}$rmQrVx3Vu(tV1nppeX>9HF;JuHuM}4}eqiBrTBD(UCu%zeFA$Nqb39$Bd%{$3V`L&1CwxtDGTX~wNR6^18V5azhJuP)g$Zs}#JnvK%v-29MjF#9p$F%24@kPsHF-j-07NecCP`0zXOmTs$6z#m&1#*NX)3dPWz>_MwuIKp8k#F0XgCo~40BG@?vKb*(g%;MWW*u70rta&hmo+37(+3|)2cHpMHUvolH9Il%2lrHx)UtRXq^bH*Z&SA-vk?Y2&z}73+t$$qUW`3M`ov_WWKit(%@K*`a8Nw6=PH|thj7yd0L0Vnod@}7^<yU2T)A^T4U|uI{<nCWm>PYX-EKq{>j7*02vdh4dE$=de-tIrBuO(FImY*on4Yw#6eBEB;4$$QG>#(7cBnUUE_Jx$6-YyyC%n7C*`>=5MHy&@kq&7est-G=J_WhxSrggWIF6@H=2M+LO&&;c!|8yDSHP7v<c7>6)9k%O}uk~<G3N6-j^t-p0!eaAISQ-cM=xGVP+b4xN{!jx0G0DNwcV)T}sJr(<6XMeME3>ZWEChWcXxd;STH~*)Ft>a5kNiDc9^yzjOO3l`gcj{gkxaaH^hGAWX`RrXGSG)SI|lk8wAXwQWIFMxci2ZZm~NQZ9C}FguWtMXU}2F8Wp14(SL7ip@cYI?>($VcsZfVj0~JgHVEyjT~rEL|B&Sy{A>C`C4uuuL?Qk3VnNt`8fD#mnk(JqupyHJ65cX4?OkCAb>^ZA)u(C0oH7)V`z}lHl83|#Aq{DX+-7Q4yp18qf4vRyfaGPR^uTG#{_>e7A+^&yoEMkhp-6DDd@fMjxS8(aWPTSxFc}U;EELk7lY)+_ik?xW`v9nK*+c?A){cqX58)G@A2(#af}4BROb}3OrskW?>>*3(F7|oyOX6U#caGc9AMuF*$3|ZEV?n=(&8&&4no<Hcx8t_T#J2!DNj)+G^Fo>2q`Vb4GVgX0Tx{ygqA^{*FW{DQg||CswIhsiW5yb3-)1@*DHlbHxt;AER>~#n_JS1;dRXvR)cmkqDBr=R5yh}uTA#-kmvcg^imcXA-A6l1iA~P>>1hEgFXlCG;cd~Ok}FB>~*Oy4)yV!A00~8%^l`XJ!v8%4#xMZ$R5$ezE#7MJ7A4_B{b1eiG(I1m*lD(#$3;6iVV<)IGL^yNS3da@VnT$lE`y~DNgdS5gkKR9CJvH_Or^>uO$+(UywnVf*B}bDj<f+OUTiDUZtjc?KIm&T?l7&!(=WfG9Wy6JVTjT73dkO>-oo?BJ#tVc;BIAsVb0;+dq5ROU(TP)FDl*@U7q<QCv<T_if+xofqO(CP5*FG4!H0T^Jb(3V^J7TyJOBKzR;2F4lD7X$XAK+8<e=%1|ArQ%{kMjhjfLih%8TP5Wq?JWF(ieJ#)c*XetspqDvq9NCoYZ1#DE7XvN&(z`d^TKx$K59Qu6z1Lus`<tn2wq5slG&bj-3w7*JDgON^eWk#g<}n<)S%ll3&jm#ycm;70-8&G)q3Hu$hT|ZO3WdYu#lb27MTS|h-TWC1f3MnvnF%P{Zx;MgqkwIemvbd(*<wS=<C0`xrMmH{%>0c_TP9?PYI+B`w4|o`<R%UD=)^Dq6+ecb>a>To5^7WI8J*$3r;(>LUX&SIlf?;yOA`;W0=79t_8&ym;d?rmx)tsNLsiOZ&P^gN07LONrM%|zVY36Hw&?^kmo}jPDd=%1j$RLzyza#karmw$w7Mfve4DI(xKm=+MuU@@Ow%A4j2K)q=yeGA_j#Ocv6!I!gFvtR{7?kl7#l3czBqvPOwmS>O|I%nWs^}-k2DjFIgY!|?(lBy!PlUUSgcwg!70wNkdZ&F{Ym3rp3=a_zb$$byNlY?Xc*}yb3PO*FULEOyDMZv&i`I`{wh|m0CT?m{}{eUS}yp$9``2-1<8+uI9)KLD6&u`9nKtPp$&}=CiK+7y-1Nlfhs@))_??Ujvisgt5(K|?^7Mdrk(1qwhQCHu7>-iPBc4$p{tH~LErSISL{|&Hq;HR>_W-<mUzT|y&^0IQ7M&?=pHV#pD6_w(EgN3!4WEfk*~|rR#j~D>XhymEYZRor(@FQl(AKPuppfuRdid|!Sj^c;rkq06kpU??83qQ`{noRUpg>{np#);vtFq<S+%XYy2t5Om;Mj85Dbm|d7k=OdY&khwcNM_uAdNJY~RQs;L}&TV{?qkA-K2Yu|(a3lV$~jSI7XCGqV@0Y-6fe^EP|U+kh1@7%wMKGzJd?gQoO7zc-*sR7dgANjH#E584sdH{U4Sp2IhS{48NkGdAK>VMrGby`{ehv$qIpvUkwXgHy!S%*i7X0+z2*3?e3()d^nAt;9g-T9{cxibD^-W08FAb85`FGQUM(Tf<S{HssH+VxO?G*-T!I_oo|INWxSVQ^>HZeUH}a{39#D-|;}e3uBN`Bo+SHPAndybW=B|B5@G@b-_yeiy68`P@IJzOzdRDk?ADv%gwf%w&;~mfBh}_RfX2PC~D6(eG&ILO{|<Nvw<jKUvSMv*xd%;hb^_C4M}79#iu*a=#agrq2`X~xCt2o*^uPU2t491s)FBh?BYu7$SlY|=ZKjv{#tbdry`c(X%L*Remui+nYU$s^eMzN9CTT_<iy8$!!RM{PtKeV+uzIA%(XH+rf;YBv#tQ~A98a4a!x+bB;?GoJ*Rw5IUX{AV#S@VhdpyZ-`KRY@&{OegsDhcX;l04?*)PO6O4i{C{o8ol#BR+tvD7+I+H6)7|ZUUr~T!!5bx0yZ;&($PZ}ncFlZy%KV@t}CE)PuSZ{s|R)mdz&4hP;#gIm^!TdQ{(?`V`u>}B3Ctx3PdC<2ps#v(XyRRc>ZDSh^1K!mF<k8f~`_Jbcfe?-=IQx7wC%wcfo~N&<mL<FyDmp6yK9<-HTiR^2<>u&loyxiO!AHg<pCF<L#6ZaS>A)%_u$bQst)&27lL~mg<}C24%#e)FX7o;ptqK7d@_0twxm#<5yKC8o;k>8tGeL5R+WR}|JDXQAAqci;)cT;Oma~uD*m53oxU7JwPEEfD*fp;)HHK&r2=R=wjXncrva6N=RKBrOybCCY$CuGe?UQmh$Ru!p%F5mqm(e``Qc>_-9oLtd*o#0q7^E%^#RqAd?eOIi58P28MZKW)-(K-C{Qq)*rV4n54si?07QpaAlK$y3G?51lE@ptk(2E3s&pweJ3tc%tTx4(4)lC`cJNVM3BS`mESdju2xSt`C8T=$_k>dRJSjXE{3y=QUUIVtnKoAmu9N!AQ9qE**kZTVTYQUFFtAcXGpzMRzo0H8Q-9Gg%q})v^w&Xo3^t!hPrC0yUtTT!T>W4!RECGX&Qgvp-@|eVa*-)(zK^*+?<DH#4bpilD(%iJyLQ3*RN@_e5(*m&2CuAnNrU-0<EP-|E?TR;v<jhVd<{5M_>L|?TqNUqC8_5aq;VAoJ&>PXh%||La!|Yc;aVT_*xqFO36dJ2~S$Z<HgG`%bGJQ0FaAZ6OL{OaTC(acpKA2@Uu6h$cI7j}_VK?dK!ZBcU6^_6o@~XQ;PF!(7q82ZbUgW_pvDnI@$UEvTW)5@^r{dpkp{~JauWu5$$A+exSdC31Ooaf!x_X_$`$YwdUG^<0#2Oe((fPKxgsZbXp0Pxg6{-Z8V)@C{2%vJ9bdt`U-&LNS2(rFrVq_3cu^6MYUipH?D~ZJ_zOz>FIQ7tU3LsH0A&f!0CB|SmI<_%@gg+4etx;B}iGi!^@k}OroxL3FKb~wJLz$IKwIkX4%5qVHOMo7+LbjrXX&y6HtHc!lV(~lC0@yh|uStW4(2$fz-o58v-CsmS<^}r~YP~c};AH&M2O+7@xr>oE%o(ORqJ<N>FrH;#uO}0vh43cKGQG$u<^}-hRLL@O0T~he)HZ2UAn?Dg62N*=%Sc0WqCirB$y66-g=t!7y5}wzHJ>V{5}27DkJb`atYK<sW2;B3X4NM5z-Sk@W)*e-)q{{Q7Mt=KMjg;5An{{+8dC)lv>$>MfOTjQE-3Br9h}Ox>6FTqAoq(V<0iEWn~B3?vW<~=K7&gEIaUsEMV3{#miDH(m3~VQ<0T=yUowoxM^C)tBXlY-fHVOQ+nrZLVKbDY?!*vxvjKab%?mbp%;jAGAnjMX;B&`*2pr8YtNu9Ph^`LYxO>3@7RiZ*qEq0{dIakV-<r{391J9ZIDnpA7+ZFds31h;=}@}j_br2AGrVodvIH6>aOH*fHwfSRC{-k0!)^<r!Y=y0;}0lJH-R*1CDQ!GX_v($bAkq#LI33lR@2mMSpU-cK`jxr0zkkWGaFplw7_;yaZsiIZo<L6Q1Igf56l2lTK%1YX%13M>Jg;nC*A%GOZz@?lvi|l_Y~+Y65>xdzk-mTe2jIV5hPpXzqJ+cH`)fE8XGBRB9)7&Hc0Pa*~K1_49j6~+YDAZ4O*khxcd8gZxnp-w@PB{4^dtppaO^FO_WT|4B{F}(o&)v$@lf7aeagsSeOf5{O4I_$pc@Xh!w&iN3V_p$s_3byoCezeq!N>Fn_H4!YU%jLTXe=vMe6q8xZgZ>O0<&4{y9OM8nqU@VXUVMI6e8*qXn<UrwNv*UTl3BV`JOH(~BQKH7*>?WC{1c+DAiC=L>}MsK4m0yi)QPm_TMulNP{7u~uHXqWF=e_Y6e2M4I5EZJH*v1d8X{;A*KW%W5B;)|@&4N;7d&vqbC#4#%^A0!L6BquWXBKby**RFxU1`g~`$t<Tcj!g$Oe5+3LFNoWDN-|fCmsc^LsY^_ksTT&|0dN)JIAYB^uXx;Byw~wu4RGqpS8;AVYR}_t{2wKp@POC_5!quxB=@pvlIo=j=KteOI#ub`U%gj3pn{&{j!x>h7(EO0$6}ZeKEKYW1As@>g(Z!}8(9Pakjf5%!{9M5EOCtkR#VlTssz?2O{cg5C-fjG4;`;ZeJpUvrich(*5;azy=Dp_09m^daUvRFuV_Da&O+E`{n#OX=1Br!f5`=#X{e1Fvvj_Zh9MrEk-7n&M?H|DqSrlW&IpCZ&jt$&^IGkfNP7u@E&c0plSf`Mt}pjcM@VoDkn&c*E-&Ecc(P9~nG2q>*m*`?Qo?4<`XM=&6mup*DH9e==c}-V<(#n0;Oh;Fr<lYZ07>J;Gail33MgB6l#6X?FTG3NK4>PlR1GT=MthP#=hscYIijkM)qVeOX7?xY!t^^0th%c$26B-~yaFON+uSE=%v!$qyTRK-D_a7Z`SKWw;((#RQ(eO_RCW<#q4V8!(aP?vDU9a!_u<{R3iM-8A@(Zv)fI0K?fsINao&({rmWm8<zQo|hVl5?8DNjPWr};@tbJ~ufdICl360@vOlE6yzzq$q0aX3vL@_u;V=-4`f==1kGdTKXi&OOE+nD29detMJBxXL*v3z{lUr=gF(Db-l9Ool~=Qe2)9rYmC9t<`yNf8_Di(UANt;zU4mNK`FTD)VOuX9;K#c<Ug_|a!>U}-!xYl$?;OwSpPu8?Z3J|#=D_N7cfwCXh=UwE*&@kOXWHKOD6t1hZwz1!nmKs%p~l95(SV{i5ef^Via(J>Y>-vf}!@pT$=c8TDgl&34u4C4%ZrE<4FgZQH-gdToRPFKn%O?2qk`E3l}$L)5k1ppqmTDI`P^MO8WnxY04Yd#cbkQP7;gEF-q3#P$Vu|4c2++MczHcd4H+T{+c{**Ha=@!Afml<_0ya7@K{JOWfH#+KR`Gx&rRoDAmZ6sSvd&W#6nvoXFU$%#OdjA-GyVo=h4$?+3_wwNNB=**AkQ`0%RNtN!3A9@g%gU`l+QO%%L^gD5%>8uO%0C8C-RA)vE#OdLj=#iGkEF9M^p?Qz=S69A5!~ud&Dt}`5UccCodXa%@&G1MUwG<AiBYk*_XPL~Xr&OdDnKc>;uI}HIiY8LtA;a-qP0kVK-^Z)kv+p9Nj~{NThFja3$H#563uGKwJHM-YtlFJM}IvCWKiRhF<`7qzeaDW6bw*X>zmXBJjEP>Y9dfyV#~Rbju5bY*~Zl%`K^0O#*~)HF4l2)xs`>DBSf97(*2?!e0&O_p>7Am^sXFEC~IUYsRx-3-`If8$$F{TaWjA7#aUSoB_F`t^ACDgC86J)F=eI$Cek6zmk@70hZPVZ5L-IXyZL`s8*z!oA1+>v2F4)EgozhXs13+{pdKEvMMEi-#4^M6dvU1`g*JG&uC_543Y0>rAji#_E%KU^eGl>gV^lD(sOc2Jq7k^c;^EB|d^+krRanUkd*RjbFG5ES#^xOe*{Su>*)XE@WIR{Q?TVXj#u$<NIie2UE9QO6h_S5A*%Z%R0SA=Fy|e@32rNe@W$qxBSsh5D4(AuvEv9&VeYy5&vl00!h9RVaKdiyt@us8PM>h!GMzv}b$F}0>0SOlu;?lwaEUYiuK?&14jY-<Vq^#$Lg<iboo?ZTXip;;6-Vq}*i76IT@~3@-t^~@k`cF_GAKhdo(|qKz0B*2v(0iEVYEFw>54#X2(UYL4?JIdD_-rx)Ln%SF3Z2(#YpvWk@-N5V3R43Ou}<;oV3LHpk)qSG%3vZ~d^Gfalrts{oXy#uJF_(?*UE7ZVtO`=+ju_x-tD>k!t6U&7B+2;B*j3!zh{DnY~HoCMW?5t{0a6jTupU4PkKIRzRyYQrs;eT`>5~d#GiG<78INGvA;Woqj9UvNW>mkN9aPZF3gc;4G*|*j1#-z;aXDp8D4I+{u|}Mj@FTV9hd&+X9$B@K(1;Ann2)fY4nsULMt**t~^gx&1rkXbIt>dfF{nqi}voaaZdF%{`YhV%!y*r8e?0Sy$4bL&C?JFG%tBz3&BJdpE=}`xI?Ui7>E2k{f0=aFFD?@&Fz*^?iPiu8WY{VGW(`Uk$ef0G^QQT#ofZ0rUbY|Q(d%UkvKx~2%8Ssl4J*PCG&$|k}``|iIzcs>*ZXpy4R<{X?&vdTD0HG1IrY)=+!d9fFEgbn)d>lqY%W$j(ML;cwqb{ntWTZ2E77@f8>5k?7K9dN*1g6G{}&qu;TtbHA-y{%{!NRSp4H???dszmhaBwt#Wq-_SF{SKPphRpI*@|K!V$X+U2br_<5^*Tgwk7oZHi?mjxhDI@Fr0iu$PfV;}=VPi<a?)6D85qXUxgi!-*#DmIGNP3{8-EDRN6OK}2FeOp6*?r47s4@<-g@nk0_XjtvSpE24CuZjRF5<e$|gr}x@6t$FBDL(vU_IZ*pk#bI<dosJwVE*rLmuLB?RJx@r3jp@Dd}Ej6o?Rk2Qn3WBJ>tJi&H~7>4InB&v^pW!P?7PI`pIOQ5gO9@!5;xcdx9r(-r1AiLyO4EfvvAt+Xa8`?%lEsPx`|HTG)4^K7S3;Wi9Qgb9$(8OHg6tUSSq%k-(h)obw+0MgWgXU7(ec4Z|KW*gd(Ems4-TwbibF#SiGWWVH>F$#!LCy*tQ=%EM<OcY&?piHqggC^;&v3_(&d3dB5QWz($^ynh9Hi%_%eh1h9AvmE%6h#t_)O7|o14q-FaG5@g!eS|eG`0la;inemMVY4XH5+=+XK&HH7u!*+jhT2=(0t{-t5hXw8SgJWJ;)IjFe7VKLP;nU6?D_yEJoqz8#*2hKCXt<v$|Og4%P~`!NxSCKKCM<D(Bt@S14D?1&r>sMO?NuG`k-{WXI^R;GZ7L+VRB^@`7Q6+R9_fGR?*7C1@t4)DBQ`{MO~THc^{puS82x25`?i{32PCml^`-T2S0h3n<MbmyH=^t1!q6-C=VAsD8si+B|U*K1Pcc#roI`12n%1|xrPfpfi|`~L%ci{anuw+cZYo)6tMJP3PV}FG0FI?=3s-uk$Plq3Mtf!-c$cz-f$yO3G+1CMG}?7H$}Ut2%iWK5$)_$hlg(9D8hQsN47aZ+Yd9f)hGHe=aH}}Pw&9f74{afs+%>Bl+Sb971gQZ57lDwc}z+&Q4UN3ih-G~yy^Qh7+Fv;d02y&m#&qjimmDFz17bF54EO)bWFlTgvmJa`jqju$Z;_sT2=r#zcG#$Q3kzdAbGDHMT{n#%uT1K##f0=ec!Q$W!RtIQMMzaJtR{?Wg|$Q4d9eKT#;oV_^9x0-coL<{8H>yrC00Iw(~~w;n$Ed*W7CD<Y<(IZCmSWzqrtdi(M=~yjt!IV<L{&poZ`jO((Z1?5+boW@XmN6XZTBxkU+rVAC>+sNaP$Pr-Rdz%D7O7fQcYop834uEuQ@o;`+FZp}m=jwnbi_aVnZ9hcpV6q#N)rEw{8Emm^X4&56PJ;F+E4BUvuY+UX!BU)sRE_m5Uc5+=@>w<9<%5RP;eEqqZJMgq$k*JQWb^FNs>^2AF6OY|O==)HX5R$LBK~HBK4}QR@<J(pNpqk-{B`!W9UvS~xD`>}LAhc?KEzu(_LnKkn{~B{9W%;eS2NZUjlbX)9pXax;&Wyw8(GxTmFmiRv*v%D(irXDBwUSG?jVx+LJ$sbSuHTN}p0@vOoW-9YXz53O;oX2^)D1u0Lh;P<h=UN|)XS$rK@AO*^;|uBHcZ{m#P^YYXZE=ho}J69{7uLaeV5D~bAv)4O;BeZ!*LRimqiA0ODOSWtUPA@oz`G?mEa*wxkffLWhmY;i_C1)+8+S(BuRXO0w;}Z$c0>{@g5wLt1HvTopx?H83O}VuQC1dtz|?J2yK4VL1M^T85^Y7Hx?0e=hUf$Yj;||)Cx^)&X=z}=eme~phH?ay(y$`XySr8@+`paJc!uQdY?qdtJV4*bgg@S+x!JLPt!(1Zh!kew*en08V-!^B61?pSQL2b&ebmIf=N6^KO4z`&W1@tSA@f05-e4-q-JG;%UGQZhlhAnsPI|T3+hwZ+Z(HKeAA}m4ZZ0W{+2HOZL&4xqEuF?O8`O9r7WTrUaMW~6>M4}AP2EqGoaQr7IHAY9fTyCg%l!4Z(<vZLQ3H<*DM`-*1QpPG3adVIRsA3EgRT%CX+@e$Ju>6l=UFmcGu<abhuu*A2_A!dBF(31ZQYOM;RMmA&QJt{)a((i}a*QDe4BB^J?^+%jrnRe{c7RM2;WffB_P94^#_}MpYDJn-}Y%*c<G&8H-rMkGF>0vo*U2J|`rz2C=NtJTtLolgJT1S&(G7xM)-+M|94v{`e}Qn{b@Tlp`})Dg~4$2RxI$^tz9eh-P&S6#`n(eL`-6w!jEc=P$h`^N-Fta)|I7CuTudgJaPx(1sHU8RI!7F6fV={sFR(qym4;4?{!Fj6(C_ww)og!Gs)-A7`??gy7T-NfR7T;<FZ)rX;DIOoxEOe}tRXTvvxKH-A#A)wbi|eq8j!zGgqE{^Z<@M4Ude5kw8D0fZ&{x{Tg<u^oP97mx&U46jNZPGrbEQpl*_i~J}8qXL|KIihLntAKp_qE_PNldwYI_z`fr^O5q*LIM*j)qax$2jHwgYB(quvt*}eC83x})YX;dJE7p9*|fpvwmwc7(_~a|100&BVKzmTH)aQ*=rUSmV=b^4J>NMDl_2obgGZx;uT%S0H+QN691f{C4$hWb>0pcKK+P>l1Atb-=r;sr=-?tOaS$p1?v>BVd)_gh<c%J_R(Ll2HP#x^x4@pF7S3)fl$LY_W<GUhPZ4A2DR;;U!P>>7<QC^<P^$Yxhy}Vh`MH<gm8mXeGjtJP4s0?R*?Jl)PkFf(=vu@u3yB1A)DA3?0SOW5!f)nKkT7XOpE7KTM6@Vso;iX_V!z<1`F;F8qVoDM{7>*h!X;wMRKk~A4==a$Rz|32$SDE6gOOvm?$(J3uWwycHVfSF(mOZ`VhzP`p__FnMDCC&v_zy!Cf@FYn5_Tl{5(BgSGH}=T$5uJ0{Oi>!bAq8Q%GFfZ<0Q@+z&t}<qo^F{y?E*+6g(UsTP-sPLd&oVvvbouQvAkRfGf9AKNZKbwZR)P462B`wLLwfw@R1b;s2zHbM-HL`O!%)m546JP5v4Yd^qo6zBH2$IR%^uPT{k?ZpRV#7MM9EynH8Coe>7)tY=9pRyBk?uwR0h33x6%w&>hJ2ghfM%Z{topF)(6@L~U<!9}*1CRV`Hc?cH$G!o&#6Y3$;ZBlUDDn6LhCwCGKso`GgYizl^)i-KFf|KzKgy?CM0g~nJ3K#o+A?aX^2{+E%d=qtE*31I5(TQvn-pr}-B8V(#+N)(ajqE-(pmA*)%HtGpC?n}HlPwj!ojb~;ROsn3v%nU{%XHb&h%pxP}87|*$~rG#1$vfMicNC_>hsV{*!@FUW}gFLI5L^XWjMudypConx;60bCt)?=E)PY`hk^kn+`$?pTNLIuc<+!yHqg<nNxs>=g0lOEo~Ejr>)7cFS&+?OhCeSQpJ!>Tyr$I!IkMKZ*(xgZ58%W0{~Ea5xUmKd?_=nu{42YV=7BKm&54aQ5A)gjRt$6n1kO%so?j800XFmP;U!VdY!=-hj(X_zm}p&=yZ|W!f;yh#C5e~M{%0>Cpt<@EV6exGMrb%g(v|RlMGG-EpP?w7ku&r?bP^*DuXP5?9SBO-i8r=Cd9~*igmk=fM-IFB{w-L9o*X5qtX|mr(DB->BZ1MYNJ4{HHIcIJjj9D@Jb79e$%E$br9PlsmyO5AsIG*U*xJj-HzQ>j@qPQ1v8R%V1d(|IMr}i;gF1y5g>4d*RU8naqPr<gO*uLv$q{}PBjaN70lGb+b6ZIXqK8rCs68+I6q@I-SMg}gs2Vx)UXw60T_OgT!m#T61iwH8f`?tNUz+0J+nQYOA|GAduGjNgKmdAG3{9?gj-n}JOj*GiypKc8bdhNc$5g)x-JX5!j4>^w6Q<OT@9G=I)o?E5;gogbvglXo9qM<|7E?7xzKQ=qbU0olw>?wMXm7J&2s1M`$~r<*w%z!T=ftXP;86y!1PS>ikEE^B8(r&SgKB7RLPJ%kCp^6VR_i<oySs3QbH@kz_1w`ALG?DBl~5-1z-*YK-iqcKs&GuE%HbOoC*xDfudICPJOwMESvOk;qV9s&cz~6vblir9FKH6^VoUx&^Uffp2;cPgjxZTGV4n9nBE`~^<+pHWXureELX!Vq>l-B!aAt27Jv9gB;u8R9^`+rUEF5t6Q{h*5&S|DZ(PUCT8x6Uo``fNziUN3a84IY&3oK_$rfp3d+Cb$@I?y9ZX!lu$J*|O4{Qu;B7!fJcp=<bI*nm2v(B98O&}46KC(|ia9ud(Ec>*d0a59ht3zD{o^5wHqw6pMOprg=_Gqv-rAjvf=)rv4<8aJ&@1U|ptwnxusd-={eLG*hzbD$QJHl8E(YlR`1)QvxEHYZggQxTUvw&2V2kL=xhw<E3{9R~90x+jir%x|juH$3URl}C%Sn8B4h;T<a579L<GNu#Xc1Uj-=|ygb1VeRway;}E44#k$fQd8k0tM2o64tP4zNh7R{qpwRJXu0%p$mGDZ8hOPQXGKq1l9HIpn*GyVt`MV!8~66IL<fJBZc2&Idc)fFd3XY69`XaN$6ZX{BG`|UpqaCGEKs?qUy9|3kZ^i+)8+s{AerHYF4y{B5t4o4F8)%VYJEA3aQg!5<)yxGJWdkIJeAk`XaX2c5~(&<U`%)<n%(qk54BwEz@5sWLV~Xvk?7v9<I~A^g|YC-8+D-9UcS)H_rP%d`aPuhyv=6!4jU}E`mJJ?3{?%FHI7>myLyQ`+uzZ_5Z6cF*{<_EjuG^hJX#|{A0kJvxHYK-{Yoj#l?5MJ3117k+B4?xo!4`Gj9!8?vWLbNQ}Aj9(TkVBOI4zK5jJ%6A`OW-Zds<;>6Jxuwgh5xWq}$BDj<cp#U|;;}{p#(oTv=nY2_Df8={dVd-;^iRIYj)cG`UDiUK5iZvpeLC{bOaPf*+tGPbx)UTV*nZ4eaA@J?8*@Gqwx9^rdCDXVOHkI0JR`q6qvHND#O+%$%@M9?Dv@@^J#XP6tqkjah;rKr7TayTI#czUv6<u_!IP~cdTLp2^jZdSP&G+GL^v-T?*|+IgEOttfdFfH~oNPHLxA};T^9CC-rwfCXD8_)xepx<J4=4r_`Jyo?n3!_g2-pi-p0D&hFPTgk79aMa5C~X#^(dO&O812O5Ra?6fYlVAh2X+qmw+_e(q+Qwym&a<cAptr#~Wt7)uF~Ud<b{&h*uQAFr9>-S9)0TVirYU!Ie+gWPU3bG)6T<V7(LVN<5pGeumF%@?2g?V|5<G41E~X)D^SZof3R4B-s5o5WNyVb{I-M_?Wv3xD2Ar0WAq}*RK08Qm%pmAQ>>|4i}P{@PP=52`gxGcY`oZB25&J0-2nl>Q9VJ^`F2Ou%m@1g!q7!z;(m+aq9FRL7dioq00wIf=j>QaS7+)42ScOUL%Nq25_n#7<5H7w{=q<yDIdFyVZKE5CEbZ*p8~ED+cW^O~w5?Y2bo@PK%|5qE#O*8E?EOR4Nl6RHA`BGvMfOsp$bf6zR-PU(RRVH84#fa^w4IRxiRNz4c@3UJ?+4`409rJU>V~aL;YExjJ~@+OQmdKyFeNGcj<;jwqiEr<Qw@X~9;KH@!EdDlxfWcE+3@Nj+?_uOUj_e!@tw6<~mrHkP=UO7u)k-B9glN6g1N_~!|?8p?|1Ya3&r8GD`$@@Nfpv8}5_%4r0C7jJtQ>AQF&7%gS)=^Kt124sgdno~%1cpdx!QaM-&s3R8n?FY%9y*gvZ&0qq+v@ymC=ALpHSU4oTD+C(K2YLf_pW9PjIT{R{D)5qzH>c;jf{Q~JmmNW#{!w<huSPNi1`B^NR{YPB-1ca`NPa0eyvu6_SE{A1Ae@5XLj}9#=LrG_BCSqB$*MaoKQy^*v6z&Zhi_(&p?_tKxaP7p6nc=YdE776k(9EMa+JE;nJsxtQ6!<!?4&#k%9x|OA?gR%Yd}pzLh{#~X1YmshWM`=o4pcYd&e7M(CQBHsg&a_NMF_)=kJa%g>6i2+2JQ5fb;3w!HBn<W<(`Gig}q}&__<GH{r61m2g*qJ7zEBHxt~k7s>5EA>aeuF)W^Lks#o&IYA{>LxA{8O=U>_LfFY2v6Y3tOa}J=5f>AzXQKB_!2q+}S)71mlv34FSIH(g8i>R^fp#>^%o@_W)*z6y%FOtM$K4K^C=LX<@h{C&iIoNqoNAaGz?h+Z5at-#jG%U(VHe5CAXUcIeo?xRY#@x5@$(!%omJ*mfpOV|_E{SSB~iqTM1=OdsBI#k)$ZIN0W4q-1>Ed)*zA16YyE1}CuBhYVl;t$N||eA-%=z>-VbkN+EE+CohrhKkyivJ7Bb*~sjm<OO*G5^`o!p_Mx#W!1S1*cE!%zx8wbNJYxw&~(#zdCKlAd?r-JokFSJ%tPpqqQ;o&D`t-W&oZJ<W_`bkn{4NRT{v2}BzVV%4{8*R9=ST>RX(0~ZGIy^uLZAApw`KvB$qSA<x-#1kxO+RdLj_4glXq+z@?pbdGQw~>+3!>gg_z<ktnV_T>vvEHr<qk(>v2F|#OUkaukxjHw83Io#(<;p!C>_?+bw)jZZrCL|ef~)8IMb7mSBmd&9owii&=Iu4=p&nwF>+-4SE>bT3>kMj&@p8JzCvVd1sa)}afY{gT}H_M-kc7Gwu#T#<D^X7>~%ZYU;pf`-MZ5)lnUB*&l_qgH^IiPufO&GU^pI_4$@Waz(IC$N<m6LeKs73pn@^nhDtCjV)vc)agydXiZSu12gpA;xeon4%Z`amLBjc)4#9%RX?O-<Q7#7-m;=OVz$0zWwNMQ<Y_@_nmI7oSDR_X*{h2dExDOZqjA!yRYerJtNS2_aR~u1Md6W%(>MU6TeH7Y4KYnf{AcrH|T#q=uX`)L9Cz|3`==d%HWCh_yJNsozT81CZvD2pXb*;l70B9AG?`IQ5<H)l-l-eghtozrdq|LNz<6A>DhF!<tpvvtxz#A<(|E=3rDShlL?lnD(@s?~;$70!zuKABJ?;9Fzv-T>Vq^$634qkMEJNAAq1+Q@$Z3=}+gC_oMNSax@e(|wJgSQz-f>Z#nX$uM^)~10`fJ;yH>*eyx@Cq(6@Bp&rP>5F$T9Qw2V&o#Ag8vi*lkgV-a7aFb@`Wadi6TKjkbnIVoD^Iz<#mLlySPZ7mO*5l!~bi@2ReS$RwyP~wjUK5VuKTaFpAj$|HCemv#AUz6vomwm7gGl#A{>{^`Ha*3nG7=;nxI_2{3OK)aA~U-Su9X2%)21i2(n;4lCKUZq>gUMh*?z$5(&>+%|S^c7vG_abq^k@0#GPd2@*Zdb7`O73eUTOV}5(<b=4%&Dp`U!Uk~nd#LJ^x!q%oeKU8y_W^b8WXtG2Ve(p$3klNvGw&SU+=$-0aCgfdO#>d1)^BaKCYXQA8Z46CKat#@_6tCE^W2=T0HohC;5G@zCI+#oA!xLA?Ax980O%6XI{CAzytghj1Bk||40l2Uzp0nGoQjz}OQ$TuWGc<FvCz6tLE~%Ind6UiP;w!*>UB6@qd?zg(E_xW(qf_`j`Ea{KNi}@o&XtLV!9&v2Dbt(+M4mpGp%<Hat(N<qVmT3ewaK^vx>j0p4mViv(h_OutWg<b$&*57e^wDB{MA}GiztQaObJ~yq)wFy*pDBO>7}c)Jic|#R2Fx9ZjWAjF7XC@-~x9dKr_C6pg*Z2HWn3n4$nC^h%p6&`R%S{QQ=Vk5k0DEBWP$E3DG~DiuYy|LiRjdyq7+XVx1Kd8Xy4{L?{BC)8emd4%&0c`J=3J&qOZx?^V+dR&@lccYiF!2*pWZkxZGZ_q0sdM1sFo7>KXFbGy~uou*+Sc3|MeJbP%%5&bP!b$?_8q*nC<e%EkRLbK?DUp&6{A3WVtjOdCH-#G2|L%bki25Q`4Y>^a=%{Audeao)xk*Qs)XN7&!p1CUGQro9s-_=<MA6|=E$jw?45&zGFQTW_l}_6;I6IG%WNcxFrCR^PRN}3UgpF`b10ms-Opnxu3W6IqPek`b`<by>{iDJ-$zUiX%L?z*bpPVs^mGR1HjRw7Cio467wRSA;9(RVTh8OmtJk?*i$<5dx0egbn&t9RTv39Ec{ROi2SUNxs-hT{lF`gU-bn~UX&o#C4H3MY%{P<&2+(nV<{+-Wcb1*eI4t5C*Kf3-xZ90>=h`saSBa3F+GMc6X5!K}%BTqFG<E#m5!`j9yBkH;4+ktD%{+KF0s&(q&8Rt3hLtk)j_fG;wTv>L5)2gHVvam{$e)^=RVFYbOx~G?DU(wYFi1#G=}%HWT!6;SkcPncpIN|{prU?9CtB#S?XF0Vg9rpIY$oI5P_KFDy(%!!{Y`kY`kU7><ES>|d=!0tB^ZS(51yCcwil&u34madd>Y7{NO;H3;YfoLeOuH81>>}vii{AeN||qf=>=V`s8J`0y32M*=L{-=snXvEK})k!@qdKSZx8wzemOeK`=)4jq!Mh+N)3DYR9&ZFTe5=b9jAXGHXexfx<;&ei^JDYW*LWwb*6u9N>w9+8V&~>$>lKRR=VM4a&rSSi=TDlB1-X-AT3FVG;mi@H(kkIX?l|;9K8gR)x|?)65>FiVn@LoEQ**FqK>CIAY93>l@Mm2SwkxZgCzp4)^h+hyWt#X^S2C>j#>@rnZO{K8BJ%$pe*MD_xhYeywh*7@xn|4v6sF7q$ak)1w(&})_?!UQ%!CXG+n__8Qt#IA1*ifT*!vqJzU*0UtS0d08<E{@p398A7ZCQwhk_o9y~)1X+6u6Cw=@aQ`tngx5@a%WR33}XD75D^1KJ~&u{cP(?<Sth??^Nj;XTmj$t7X>`}K2zc*hZs6=HJXOC#k9HHp|sOP@b?453!*LC5-hA#{#a&nM_4+6|o)(VrjG<RaR5pv1D*X!U=4^#T7$!T62a^EG)Jf@Dy%*6e(Q9&961nY}<Zl;nfg~)<@<2p*2>v*B`=hD1`y>d(`#^a*AXcU)VP@8+REY8SqDA;>GvF=u4nc1qbld~?=)U2sLwn`r&3`FyPSKc!TQxa~J-*0cz0GtU$(Ny$aOlpn1C}xeMTXp#oi-2O0_pJ8}H^3zC=R?9rRIxaCfFY`mR1x%u^x-BEl=lYm(giJs5-glR=2a<k@d1q*kPH|c4IL)f3`-3X8nWT*T5z$Ce3{mM5h~LZ3`hzWJp7!H{qI#eObY`c3KQ9}_KSoRR7_e%gFUv)<7+KZ&WVpL>QoY*S`Xku#u`!RXzJsCtltt^y~cJ#BSU!PHbIlM371bGAPn>pm#lVViA;Xxu2~E&9c<I@REec03;7UGZr2#)@clXmaDh9Oi+y+^|A!cBgSF67!}FUTS}-|U81X4Q<3o!<)n(G&7%sWI_`WPRPOxOi&{0NA_nM=Z#C7sjlpj!p{BD1y7H_v#0EA~Xz^zfqVY7H@I8_3OB@lX=EEkr7;jhTXCJlkf#e94QXe}T|_{m8LsxC>drW-4Yy9s?{GKsa`7(6-49t#U<!HkL#x4Gy!xVOVVslyI22&JSKsev*8S?KiEaBBCWb;unFQls&1U2d9q+Ze?8hVV|GyCN!C*^tkpv5rsN4t)q3qb0HA$#0MbdekCagwBYEksS^q_=evSimgqL;b#{10Th3I4B5!aR`Y*wNOn5G34j105)MPhPW%ie)N4gn>0bwZ(Jv>0^`Pa7CVEQtV*t%&b#l~MGTG_WhfnMAN8r>SJ!x6&TddBm++gdAc8h@?>nmHJJsgZQ8BWgGeT2p{euR+#T9m*uW%mUB#pK+5gk=kLwx7~{T2kL;NYGmlWP~b7^NA`EPlF`U=!%M-n_T@8%VK#~$FhC0^y%?igsGI+<9p%sNJy}jChv`w7cVuE1hw<^&9C<}NWU}4E6yyGQ>GdnD;2~e>11;|%5?lzqMa;Sy%i3NfnG+JYjPICFupAv4_t!%$t4pYhfR^!D8fmCTAdOJKnbvOFNReG0~rgocgK`{PkPg}MO2!yB86mc>R4?;MBSsg<8RxMPc*U%#oJQ2p^KT^Zq2^Yoe$3i{dN*Met@d-JQ?u-%mLKZrx%5o>d}2==T?Tc$Es+K0+X3%z4d#SHKk(M*jw-e&6-OT2$!&sh#1J*jF^Ym$De0n&agDvZ{-^gDYVAzMtJuDX{JEykx}fJO`Kyt05sJh;sZmsa-KP&xjnGNGLDWQ{Wtn1)Pl!D2VBEYB*8^l#L9Xol7peiZa*;=%3~@R?j@}EXs$E-UL}lOXw?gNdj=Ejb+$GoOU2x`Y2Y%P+4Htl%Trru5{k!O&G1POdXD^;wk0Y9y70Mrl%jSV)2SHXPSl4u0Y2F-K}UQwQ&}zU{~EnYi`2X|3U9i+jON3N{@FGKW5&bberBq6pA$p33giPs4`2A|kQG+!d)II+x+-0Gj<_~yr_U3oG%NKW|9E!2^qKWla9-vpR2u@S>mVsEuxPTh0rPJb;+&_x2V)ro2JMGn(M|hJj4g_`xw$E6mK=-cJ;v<^{Ri7WI2UvRv;w^XOnOL0c^mD8H$bYeWhg-U)hIViXb?FVEe`<z3q=Sm5te0O#6XP%Fky-sVaU6ra5xYQ9EL~XG3A$_hAIhQVh{>VB`NN?Z8J}|&7Qf&&qs&9x2CSG&c5y6eRIsRwVAc;=DgD>yY}5J)!%71=gb_Lw;49x#Z+DED!2D@ySnB_1La?=&CNdBTb<phx~8uyWBbO9x#rESccpGK*4De#cILEw^Yy$MGxkmSw^wp=xGj4(KbbT2U!6T(cQw>}ZHdafGJ~#lFP6bwU*1l<*E7*yiO+4Zkpri};h{k>7X*I^FQHS(T+Ed4Mjwyg*t>0dAWC_mdd*c-m<u`p6@wNVA{-GA3BtuKOy_#Lt(U)8^h;p*2#cV2LTb=~pxCldOeg^9F@|=^j6xszR*r~7qNxGFF1y@bZ>*j9RS!roK#*VoK?8&J|5oSs=3du!otr~mXWfv!uVd=|?GMP$NCyc9qFh*8m;h!opvezZ3qY}pbG(_*Vw8tqruuMTcxhV-Rj(T1hFnx<^0Wa7>?VLHh$Am!8K&6d7tR-YzG%G0ZV&crTy!C#LU*MQRm&EQybBABO9PF|MPKml1;jO8s}#rFn{i`r=TPdiadA40F70vwKmeZ&j9NU@fS`vnckUV1v2?xg-8W4$u<ta$-PYYRWt!fc>wZ_(?`&PSe+6FOY-6r@YX!!hSv$wPz*x7{2HLx0W{#h=4LfgN9V4U4>$uRTJ~|L3lMIf~G<l{8#^7_P3^*w{SzuCfv5I*mxEauajn9HYxme3GVX^q=sPfSuLy|cEmk3`25tge$mwy-nJ(*0Sk7DidcrvpGnZ;~X;iSqXr_9E*>hV;R;>*P%D#diV9AGa?gvY}d{6?9ABB_Kzi?U3NXl&F70kBv=r9F6+Ctctwk&w_x3hu!INg)a5DS(onX^+Q~VL=or<gg^s6X8X1a3peYJXN8Y%tIKBMwq9-#)qZI=OLanEXXVllqze43P+P@L_$@tH7#J+ERM_KNa@sghcJ-xFkyfIl*gc;$&6{&0tqCDO6X(bA&r1^BsLx#ltN3U)a;fv80jp{3K3b)4IvW`6X~(RIlwqXW8+bqfPra%VcUU$4bb6%Vm*&m)Fevqt$?*gBc6hyB`BFH^Uo(8#6XPMdHa7gSwV!`Ro2;BuRe6M_SLq!Y0Vkq({aia^ep+Cna6pYHE-jE4X>&;TehK~@P^0-&0l63&Bx<$9_<YED29I0v!5yJRP_ySig-5Sm2E3<r|$Ed->xBAyN#xswhZUZX1h6CRbRkh#@beyLSymF$XLfVS+hQ{ZcjT?wsEYR4cio9un%(D*_P4G%Ut)y8^qRiYlybKp!wWvHfZ@U53lNTK2uOoEKn?DQY=GAR2XxACp#eL>6;PHZ8aK+!{Iz|COVq!pU-IAUYWW!RsC>oYBD(R0KsrT#hF5)qO5>%HbPx`I!IKSE#yYx;bFo60i1{kh=)zYgTscSAmU*Ik)V<e69yE}fD#eG4-TG-F{06Qc_hXNXQCOS5*j)f!XO>kOcs&l8E_Egu2%tpEM7=~@+rW64w!F(0w1ssyba1ju&_XY1jWLHIv8LeA)$e2_!!_%!IM6s&u9Ztlwg6$N#`Y$EWmft$?#0*>$mmp<`@&OnUF~L)W*`&{WgnkvfOsYTI<&^;A|}FHXVEB*g2;{0tf|0;qZDulQpTYz+qqr5~@KWf{zI#@epM$An#>J9vP#Nh)M<Ifl4K?5hD5^cR&Z)QcT6FkT^iCiHiZcIzZYcmxX~O3&Vn;0I;ZdKrnC^IB0?3FrbA4!GJQY362E>WLaDWV1U3!C1p)`c;NGx7`=p$X=Ax(C&PEEe|<Wy_R3}<8LfUN=!-oQl-GXgB5S%-v3VEcs#^}_p~W?+S^r;9kQTl-3kpsl*Fz%>Oj*|zJVq2Gl$W9!Gl(7sN+D({7F4`vVbG4wLy)B*X@D#ciw81#8Y87LF$X9ifq;NqRA#zJ>jP316$=(1#p1v{cv47!4Gncb01$<q4bU5bb{jm55JM;w3O!MXW08=gpy24h{c)%#^C6-nwlbN4zZQ4#r7IXZ@<NXXqc)|6uPUX4d>t1SztrRLczj`dSep_qEO<Q=CuBT}gQGjS)Cc3TD<qQwAaGDrqm$35lo29lfi9qk4Gj#@>x?V}Y>13Tm=#bWqYY*07^#d>JU}QOAO(+sb?K`plu{7mp<pP@oS2k+HUlW&<OEMlOwgocl}LziuujD^WCPRdRZ?wsE{y8z4zqkr`${e5tA?1)6=b?(mRCZCniN0<mF6X-U@%6qEJzCKc`{!jB1nlO6h0p!9u`zwY!UyM8an<VJOn68seEQ#Pl{l{U6+jV>4`L+2(wV!eT3;HFt=X9B)#=UzjmnuG2o_JB;hIaD0I+AqS>|BS?#o2c6Cj6xgEdL4^bf_3Ly+#GP(#H4->*_dKgg%ico1qYD^l7<Gn?~abeLAVj}X37?QuTq=Z>aK}A8&$NTuGyk?}n1v^So2aGmKG$zOwtx%@U2PZf{>5uJ}?o!rXsF)~@%;*x6*e_;El0_0>N2Ojh(-ebI=opdCu9bdODTb@5YvU=#BxDvKOr47+AhPL#2@JKh+fB#bwq0GevukJmRA&0hT-mE*?e*5%wjIlM=UTgOR@R%JjBzqYM&0i3b=zLKS##!=>g&&zUz>HZ_r}`4)8=wt8FR_a*)!SOdMmfK{dK?pjkQ@>`mV#qt+8jl%&p^W%UC{herhjIZpYZ2|6M-IO~<ZV|2N$k|1!H}%-qbIu5a_Q^E<}u@0{w}(mfrwjC01?Jaai!*Dv?JYPa_0{+!F~^F5hsx-45hXR2eZ(N{SS*s0lBk`fzGF84Qf$<F;Ootx9O=2q9<>8ozJ|J9vyW2WvJbLQWexz*E~yKMH(n6<{*w`0}Sbj~@a{?4`3cI=+t(q(JCO;ulWou<2mkDl&rT{C~D<2o4`EMqg;I~eY>Nwn3?zyLXjbv8&OYj1wWc$2YrzuJz@x%)3`UT$B;y0=+dm0N4)%Z&G(m6vTdGjIQ7E&Z3*?dvCR>u$~7&f0VHRNc-_m(kJG$KZ6df)ex$Gz1yjgSIQexF|9j>1dRISWBm#p=`-0&x696e{(0&nEmgr`*-Ko+3q=R@lz92)nED21UK{P3A%MXL2V5J#WnM$PFM14YwGMS7jyq@jVWuY00TB)ga<AbiD@m%2%o|U<F!j|xi+_0VUAD}N`NFv!+}s}u~1x;NNQ#tQz)dS*WoTIGd+xSKynFLu-=j!kZeY(kc6gDZse;>?;<3<P)A2c)G3nmE&%8lWvC5&ucPxqL>-ct5vWv^>$Hpr001BW19BK39FT`ZLWwvIqde_CM59X)$j^hb2rU$;coO0u%pik+0R(1%WH3Pj0t@u<QUzmj<hLFJrD_|UfPha?ztf)O6AU3Fxaam8y~z#H8yYc_0A<xM<uyQfF)>S-41*0wA@DbmQ8I!8^*>?_co0HPxZdMPGdmQ?#Zn)w5_Jj#I$oxrgnF63Mq~Zflo>a-HcyWjUSWLY{+Iv|2yli1M+ia%1Hf{Tq+g6e(<?VQ|Jw+xAbU*V1kzNvl;0gNHik_=^wvUja{$5{jCX6==cd1D0h>t*vh2lKN-It^m;05je`2~{V~-{0n2NWoVJ|LqQ;!Xqy~LPHHr7PSlfjeED}XN2#25jaA6|HNs)Gi68sAiaQQceaA^=33f4b=cJP=%2!%a^1fRFycT_a~H3ONlcgZ?LfOJmJ)rWaR?x{wEC`8^j6C<m7uw|ct3d)uG1d}=gA6J$?A=|Vi!We*f1h0RpOSHJYiZePiKo)o6Y{{e9QAKjkq%(E;4KS->m?ws>x9RQ8CBklfI2d-R?L^mqviB`o|P5F;Lv>WPrbz_`CkNSV!^rvutd#oPvS1hgD^z4*=2b@LfGD&GgokdiloxsG%Jv#%!E?*L19K$P)4v+u0OACnifL<q@4yV69LMgEl{r|h|0hZF0mV=a=?Y}cu8;Iv!G@$NGi>m;o<hc<lM?bOIsKKO-tY@!pI{kPcjT}IzZ?^RCO>@cKbT<+{re|ngt@T_zEiMSgFVI*~fmFI)Qc|1hpKLpEzJ})ONkY|#DT@iTMDZYP8Q+0z&AUn2$zRdV>RU;I<}-G*c`E_CaMZHimPl|CG>s|YhM}5kd`naB8T*%}fMaGy6O+ycPIMp)))m|E%xJLKl7=S3D?1n%aUfu6Znmame9BH_Bxx*N)}nkXewYgdsm(VrES1#es&WD-f0>X#|9n=OPB9Gt5YA?X=N?&*L_i;b7o5~I+nNPbv`hq8K&af|bGrt?hTOae0M?z<GC<oMS^V`RqFa0fAD*u?<J#=gbrxCv&p!N@j{o9zu!c(Eb+FgN!47Y*_fW$^mJAfk&kK|xkykz#dKcV)KH+YulW?&Z2RMk5m^tzL>1W&bW&u;pg1(631S^3?2pI&kHO7lfCgZfAVS=xC0_O*9Z~9Y$uLG(s(r6->Jms50tKzG}7pBys<oi}<LK*rzxZ~zB6(}X3SDY|sZ)wcaPznJQTr>Fg#c>Nc!WWf33KMf!GX9M|=I75)GEeBSf}~1PLH{6zS{;oPo3c$_jkOfEPI%ZQ;WIpUj)y+PW+3zJ&&y`J-!h`IOm61cH*Q#8fL1j#4*8~tMfN_ZT<-~WN>()F$^~@NGI%O?7n<gNYRSyQ_MC>K#2QRh#y$JkQoiQ`x|+N{xV;ImPo9yr?xDV$R&?eIMjzJ?_<i<^e-kpORZxLY2t+impH(rQaOHLsj{0ct&D=!%l(c2!`$a|aeaXVd;1D2){KjQFU`E=+t1q6|1+lu|UA}k~Rum*b!Iz&!r3>+)*8LhAzxf?W=zsu9k_I<@qa|?D(e0@QnuX=gn3w;FJ%=nNhrJ2m-VAA!EO-%FDHSCSgBD&%t6))PEn3c0oqX`7e)DArMs)i9M}>77S!tdn@<YoAm0jqLyTRJGYu0*%oXCV_epc~n<Ohn)q+&H=)V-6xV)GS!|2<>^MO<XIf;PgE2$#ABDOd_lDYL|as9rQG$Td9oLV~QaA3lT#BX2+;Z0)X(c=>nnrR_*HYa6Lu&v<;Gu{p)CntC#2qk#A+3Z;;=l&B)xKG2fpDxu_G-6=@~mQi7}!5<!!QDM12eh{h5<b}J~{&MG<7H5s0|IuFmk;i#U#1qHmSQw0Nzw(U{nA47>5Y;$6o%+>T?^MES_mm5@)EeexSRsj~qN+nyC1C_~lYq&1L%5cIoed1Hm_?O<2{t^gMeFDt5lzUrr7@K6!B^bqm)X~mFyIsqIJ&~iX9}GUq9a%8Pj(Pz4_}Tlnatsxe5@9s890HxA9-}%&KW*0Vt0M4tdutpKrg7$^5IWtC|&0hWs_zyR)!7aB*y4VnW!ZAEi8x+BfW66nApNd1rYI9Z-w9ryF{OhS)<AH2xcXt-O?FUU_Ct3!e}B3EUubbb47g;O%r>uh&p(OpR(N8pY6P9>#?vj+h_QzX<Pnb)2v@3s>n$w=kH2NKr1lDNe{X-371t(ElEcrBf<e`MT!R!BfA|Ps4sUcVndoaG|&t>Z-dsB9(gGHA|%_5a=IX%WfgT^Up4SGhN*cu4M2dHduiO!8iWFdKLSUsRIHKc!bD>S<NIOXm9coxVr9Xlk}n#{1cF^?^5NVmtB&K-x^*x6KfK64nm3>;$V;i77iK4R&rdSN#zX-%?u~^3F?9c-E0svmPJXOly_v>or^4YvlxhpMhq4OhsfcS7|AcovK|_}8`65;8s$rpRv4qj+uR`|GnZ*SemxZGZF|~q_(ca;oJ)V37{l>Am<JrX5b8fRP4W&8aXQ@sy61Z|~RI|g9;xW*`+(ppmdL0OxEk90-u(yLE;*_TCh{G0^()&!`RNRY9%C7@Oxn?AK!P}(Gmo!5HKsQkfH~{D9e-Tl`2H4o7H^AuT5=PM2TnmwPhehm!GHyC)tXTu!Fx1kFmKr)_>dpTzfE0M+C^Rlea!cMQex;4Sq-eqLu(}b5jv#n(1Sl6$G&}2LKIx*m4M?Fk;etiwo9MQhllD^vb^t_RZv}27vuFF<jPghupZPhdN+!ewCZ_V0f(y_$jP#JK>PXuVA+EBsi!=;_aZltv=ox@IX${&)c8fpl)A#OHeQeZV_>7AD+BkKf68@Ut956#-(Ms-oga<Z*Hg_^98e&4@4nu_!YEjChBBOzic~s1~xISxYWa3MoSImbx!6Fb9%m(68@n<odfC^meM*Db&Wn3G^`qPOt@9^4tzm$ppMu1QN?Ohf9ok9jd@WEZP@E%1DxtWNi(lWJ|6Y>bvOC?^$Aff2=ES2vO>ULY=8^k~s(rhdh7teOhGk91!+w-O8KR7n_Z8<C>!ErjSLM3Ek6aB^Ry%jt!$>BM6-KL2LHN6EjQuSLi>p1mid_U!*dD_GbL}bzu!F37R|Aq+gI@#~-sXEqii6D;AIuf9!dpgu*=Tob3C}LIri<*iz=6k9m)?WsHlvHaOHqa`*sB1?H9$*03ha%ZLrOhz%5l$bBt)hLQ+kAh2kjO3t3Gc?7dPUg>Q`{d0aCrkFyNfS#AAaQ#C2lfe-2_M<yhmX5s>R?1+BloWQo%}PLUT2Tn|JO+aT<4{ZJ?Gus6fJaOoX<nnVOqqI7W1+KD1`$BdrlleVxcl8WW7ULoA((he!RXdkuC`mm{LQ<|piG^=ac{Q34Q&Hc%WoB&zbiPz1^6$OiNp%~<LeA>#KAfOJAUTWwFhGlGjj(5_QPs4L|>I>Gr-6>}Ja&MmUS<deMWAdp8VCGBmoaBNCj>s(%mF4KvbbgV{=G2^z84pRR&zo^R3a@PVfPj|x;q+}$P%W2cXa|Zs})*nP65Bm@whPe>{->)nhztI)^uY(zyI@4eZfz9nlVuNPkxDwmJeeDdc7Rqph=JWiypz$dXeIZyQIt9+ulgJumP%2jt$m)7;+p(r_G#NXK*l-wDNuE7$)kp9{CCfspDwQ3r>jx1>R~3u*DXAfVmSfPF`3$uxR*t%Mo}n)|pj47pbw1ixi33@kk%BWdGtgWWz>KUQL9JzBL4?eo50xHtD>~Sb)4aSmS={mh@h8|g;;Chlnj@-#EBagdRC&~mmSSFF)5D>GBFlbZEb9FFkVIymYlJ))52Kq^oUk;!izxov*PSsqLl%~HPt5HKNH-<s`fdj-3AZd`D2bGK#ROoZv7b`Xt_zl<tEsveQ^pP&GF0&3%SQ#nI$6V6SQ)-cC1M#nKr=_j<RrJtJdXqc9`ix1w%27Buf!?1<l&dp-bTj3p8m4&up88Jc-QllE)WH^E~{tL>vQAmJtJ;+BGGT&aDsAu)ThBL*>yv135Dz&gEnlGI%A~od9y8VQACh~#n1USjBBzRcmk1cV#Dq~C^X@#MgA@i9QXi~r)moc*rvxd{?QGplaq;odb$CG@*FB=rOM2O0ANGP-`}%b^3!M>WGLfeOn<SUE>-KgJwuA>I#1e#<`adM*Qy@CMJtVoD`cj-)TuXYEn7z*6b&#mG(=bXn3zDZT~=2(u`+0KuoXy9_?8N=bR?*_Q*MBW6UKK}Sf8@);bcs%)U7EH(N9Wj4_g>5YP%~ymNu>Gp#77JW}^n6Ry(>iKj86^ba4KOVr!nrrc?qGo{lyMCs@%t%+HpnPJZW7u|i3<N6*BvR04ZwM^hA(-7HIlBdVo*8j90X8m!cej?pWK?t+UXaY7z(n~4EI6^wZo>3628+<i<rHQ+PteZ+s?drov8k9lJiCcV+1v^vOE?rbJWgE6iD>izzONH3Omg3eaF1%}KiM`M0Ohe>|ea$eGhlt=Tp^)O!{CNT&C9Yz{JpqOR=5gQLSd*5N7khJ>L50Om_Xw2kRla^R`I$lWLK9Q(Zpw9G->#5TbxqM>4{vQh!Rb<ANesB5L`i}`D`HlIWnnoDxbAe{Fr-%u}x=fL+r(4yGr<+DL2p*Ur;?s3tY9i4V<O5H@KNLTxpeD3hK(lbm>fqJjg|kKVD?B3VlK^N#7xlvlgj$OJHpSz%Z@sGN@I18>5exDHgky+`vQCN{Ba&ZD+`E#cOJWt6wFjgQBKvV3)gZ3fhe(A$ofw9S?694<xDO519ALSO;NFX08;0uMYhJaGD_@;8f)`Bx=Om>rOsAD8c~~YVc3->)(S#h###2%KC`!q&ifHL~tMFS{5@{nK!uY8`%Td`*hIe;@HQ=SCKl}BW==)%mtDHt>z&eQgXY-nJ*xl9e?1kg;&@OOIf>+ebBG}Eio5!9P)TXRXzq`m+tazyzqt#~;Y-by7NcVRv18V#_>2#-}xd$hf!yx|0IeOw-p>-f%xOk-YH^53sXYZc+wrHMGh|_gZ?y4F(GqhWT00Hfr*_Zg*XI>v+)4jAdW+fYI{k)WE;VQk5#hDfP6sa>ds!+(uDXIq*a+A0FvG+uMh#<vDc4#o(j-%vQ8vl`|EXP8Vcbgpe3APhOYJ(ZX`>e4r5ZE7vB+I}i=ost+BQS|i)fe<v2G-0qE+7r}UC?a;e2dSN{*p5Zz>h3Iya>*MWf!15OA*)px44mK)ATB>lGNP1iwe|OAMe6EP;0<!k#R)QV#toFv|2}IT2LL5{aZr?{XES$tJorduX2to((<ffn<ltMI0kxM>B6b02r|L%UpXmep0VR;p6iCM@)5UkNR{MZ(=(H;t86&)v}3$y^a;)R#x?!+nMtsVY?(DrbpC9D$b8TLXwar-3=CNz;EgCn=~2<YE%FeDU;$}VYO)s^d+jb6C}(ZW<If0+Z!_h~`Zsfi(T^RFvSFGpkdAX+`mpW9>WX2nVsH<}1JN8ciagKCAzoaCLa0<753eV^%)$~q&EJlC;7Yz1-h{XBdOl-?*sXF5=VYNy@hWCcIPuP>rI7Ls5)^O%1)W8)j@s-sr5$)Nt-RIQjz+k*pf5|o-0M_k%1d`2mjKGXjAVhZ$o1*>+s0JdX4AVp1ZhNhI$$z60|l3P$3g}>+7)6AVRN_yjH*plnO5&fwgT4Ln-;?({=rQ?Gd<u};o@Wj)w4rTh5_XqISrBiY_4G6V~{u*bV%fz=h-WD-g*(L-)&EcJlE^TbN?S%upiO&NrNI3B`1_ft7$;z$`bo2_iXZAr`)@=1Q#TVllGYELB+9eIYyeP^`VIzVV#v*gP)B{E{=`O`ClQLmzY*j47jLL#_08Qa_KhHT94d?v}#@-d?XO)BCXNE?I9W=Y$a$o=3*tP<OV4Y`s+$U5<b#hF(?dqk`K!4SL?V2qiOEUN_L4!OZi*PxOv322}TiV^X*Cs8QW%Cem<axmBd4$c1DEuimqX{;PWpybbz5M8qTUr+XN+lG&<*Jf#c!bRo{N1f+q=rMttQlt~rX*BRiA9><?50A)F;jURkKT-&BVCig#Uske}*pH-7k!K#?9x@yMbmV|Q3L)~WakI~C7TZu{sIVWft0vdjqUJMx!SbvB&U&EKfy&6;+Jyt4fEn#P(zk}-(vCl29K85UDdX~4Nt3&v&7g8E6}S?P9-vfBzT9EHYo1W<Zp9rj3`v~J%)=>tA8ET?#*so*a`x)KEdkElxR@|90K%nS+FFqU|$Yg<I%A=Pam-^F_uKj@<XQx#W@{0qjCd-M9FG{Uw>001N!C9^CBr@;Hc&-WpQlBwBuh1a+F&_^#8#$f&!L5sHS!5~fDDP4a!4Z=H>wt;A&b_mEXUR%u9Y~Eo-f#!st4q~Q6J<^6m$&rnbD<N=$tXKepbD7<fL9O)DhzXph&IoN3M>*7gl{>D>SUkR2MTG6faFR?=Yez}-bn#H?0+Ls8M;am=J@QaYuC>k1KtYIsE65NAj{s!_!2_;+69A0($KW4)8^?Z5ZMx-^T*6&8kN#*M7Nu{uh)S3UXrfX!!iJ=Ug>`1qRrcV3@;aUa6mrDiD7}>hkWIozbmNw%uVNvi17Ex)?<3GaL-dgUdjt7E^(aF*k>dXu-K8!JWg1gZ9^sJs6PP=P=U}~GvUtoML!jrlzv6N`%lc2LM3oh_C#)JPN=z#CfvYcWZAAYP!-$hRdg;0^3n?!e;7xBtih5t;AI}XvXx&;$%imK2yq9e@KxIBX4>rq}kh?`<;j8&y*|378wx(uKhT?~LJ~ZKL)*qw`CgTsT)C1v00?73ZfJ)c@_z2UD<$zi!J~X{a`nChD%0$IS0YqXZs(y!0(%Aw;^K3S&V6dAe(;%P@Kd8mmm5Rv6IYQPMU9ijxa96RpuHFJr>w5r}xD^Q3sDT9-hMy5vQW@VBfSzcu5ipKq&&p7b1Pcy;SPt>Fniu;;aTV0_sXJ^684TW}1`PnL>uZ5@9P%w;uni;Mw5X+cC0uiEt&QY#js2L9ctGv(kKJUo(O(P^sa&<XF=T(JeO624>63d*^Q}zAwx@?|HcSE1FkpZ{2TQ%n&NN)kXC$2D_UY6oE@$N5!xI!yzPE}*vEPB~NoNzl#Y1cgmEyf`uaDsrcvL#BDyLI{IZN4m>i9>SJjmCkSU4t`0NHmwiPvPU(=lFevMwd8|Mz%`Z%Dr%Fo`oL$xW}>@+p2;Zjud(_-A5WkR$6bK*mfp-Jz=Yz-XMHX5R4{bUkzhE-bOXq&mKaCSQFl2qTB-ch0H8G@pitle;U6Ya(^Tn-U)rW7QszA{nw*(a!n2>cTYDvua#ndjroKEKFzP659)BuvMsE3>JZ2%f$mO&K-i)PSL8O;=<7MLlnO`Xwhgjz56o#A>0i#2{FblxK5(-wcEqQB&TqMC$^92GwjyTF|9|#ld%x^51E3qRquwbBT>|b%**Oy8By+0{sEXs@eoPHE}S5mWPC2mTMuNyp{MwOa*LBGP{j{413=^-iVnXvRVl#MGDzF(OE3Gws-MsRtal_sXrL;^Ie-uYKhNQowAmvM=&3*IQAqn(VK!*?cIV6f$km{pB=d8x85;Dy9v(qfgO0bXlUP*Gp$r}?0u@?#UQd`seg^KE3A`@I9TaO7zNF68OxNqu8g7t`1Cx(}5@&VGrO^qi>l#qyxsP{}dRH{Yvfzdq&y*{PhtWFy1$%2OCc0+|hndM<`e_xnn`^py;4*(_ee}hi?ir)U4_yfj$g;i~q{b&FIRFY^8d^ZDDo(yBS4#xB8^hGA3MvT2mXtlAcxn2*bQmd3qmND9@!0|eXU{ItRL&4EfK;RxkZV#jI&^jGuI1*-IYVkBN{U}-?B?P8OeiglFts#*1aYR;or_Mh3SSlcThwmG!uJLTEV5Lreu;TQZ&C%$b8>d+SRpXzF6BcC_ZKIonoaOa)jx41wHlf4&qbKmmVF+_U#D;uD!bL{a)HZu_<#T<jBBcSbVK0vmsl<NR^lYvdbv?nc`ymx00U6aO9LKJ@K6M>#lW!-HeC83bmfEdm{q>+3!gOP3POob@Qo5DeaW-KxvhFjqJV-}An0~sJd}V)!Al+-jx_MYns^)_sz9Lo6;U`)5b<Y#Xj@PiDX!|7N8Zm8k?BK2ud;HFwFVoB3Y?G8(PJhWyxWgMY5F@;+80r|I@&4=()5e!K)bD<2_Pfx;uo+PBKMigci|qwgLqcMh-UjquF)?O${!W-`g}kYIZ^<(b(I$J8!R9)XQ(uIs2IGI?~uAlIe|&Aa|@G9AEfo96Zf=HGb(h{JrKnEMX{y5n48X?kho_ZD&O|qHQK`_Di&JdN&MW%_X8`!X3U>~@&XLmhhL@2idA8SxF++RsX;oaL~USXRSOJg_b3ssyJJZo$72b+Trqx0`-BL6k-p=k!AY6X>)0Bs%DCi_JMXU%Rp<NSM5Q_UdvP<&28ff*UpP3v$!~vl4V0j=fb*0WDfE?z%J2>Kj=>FHZRb+w2f;m@K<O0;m=DZ(;A@^yScH=a=?tb6Ea#;6W`ufCc%~!_iA@Qfv?sJy<8C*KKqVC8)usXi6bvZp+R}HHuK;(r+OCQ_DNogHOFHOqU(l>XoxD_6sX`^tnPL<Y*BlGcIftwv7PLrd;x3+8{a>j7MtqA7DxDHsKN8mp?_g@6=;`UU1*l*CWG$o-Wb+*kqDGEt4i>w3|L1l!!r#Q0rffJ&pX9llhnMGBB`H(y+^Z|b_$a;)GWa1%yEHysbR3DhYovpk<R@>XiOh5oEN+uANaj-kAO6wa1^nKt@E}vVSWl8Pkhpqw->3!QB(ockW}Wu=>iy}?8Q^o`6}top8p%q4ZG+<E=S!Dj%RP`X4FjZ^4DqmhTZGknS<2OLe#4>u@v@zbCJ^bNCud3%_sT4RBd^@$ZBn&FK$akBRx?oZ@N8aUNQtqDGu3kHzF5PiSPGyStP?@c1fj$wPq;jcu}OGRDY1+lD+A*nfaGf|n(Z|-jQ3Kn-yZ6Mqx5`kP>ekYsdL1DFxfPQwS}!{#!_s<m)w=fX;){&U>zV(54xkXiYR)HC&2U<b^t~49Li7R*FqioOrkI$V87?AwpSS;s=ePM|MiEcxrn2QwpY15VVJq0PPfHj3$X`bnrPCX1TiGvFUyPND<5@S>{9y+D<7aW@jHJ5ITnNSvL4z{GQw+O$q?q8A{d@UrV~9^ky663s}0ySpNh)?s9L0UCQ0v86X+%Vd;b#_u^;}BVj9Z6LLCr!MXhazeUEIFliyAST~T)2ohxY&_#<Y?;i{1f)6dhTH#50`ro=&oafci@SM#r+0OUUEBjwT{=ciySmiQFYh^P{j-4ddsme9~WCVX7qx;oG+;9QFDH8XpI@*JL8xx_kP9860iT*yRn&JktV0uo^>C~W=unF0NP-s(#jED}QLGb*CT1OZYVS<4R{f!lDBb?t0z3Q_Ub-r|9qk1NNQw%moF==(ZQkTX8xfT||*p}3|%A-erz__VrIUY<g40^GlO$sidkM$%+H^1QPi+}&i`RCBC~nTRd)ws$P-Dz;DPBBIwZD!gf1ZT02G&~Z%wLI(KZ?!L5l<)`*j$bLL~{M>ALTVqzfpbVao7k%T&(qA?a?&f<UwDupM6M*CZvDZl;%Fp0?{nPzt^}mw!s0y}U-B-ms(sgSBf4v35>3U*5I5Ncn>1dk&UW}wT3*e*NsnBo7YHqSKFS)f{VTmxwF6?(*<UyRf1Bj-(BLc;{Lyc(Y>)jo#wpFSfo_N&`P;MjL=x86rMwnWd>Rw1JwxjgkupOZOBXJ{>fnjU{yEY$6^rsyo1XlWWMOKW1*`=9AoERdS!deJTb5?nk1*GnAy8&(Pz>1F6IU`q2>#ZBXtu(hhZ&{_aqdg(LT1m>9bp7`Z=0gO3f04ufRes(A;ecLhjMs+MO?n%VSdPo9>97xwpN2l}O2pZ@&@ChK19;!||JSHuI>*`=sXf@D1lgAJR>6>G$RhjlU)#;TNDUB&TFo5wS=N~m>ymJ6+;M`O(9k%H5dcj~o>JNu&9^oy%2)y<xMH$mG2GzBD(mwsP;*zk5y68z?Ahi5CW3v;^?^T=d`==_M31xN3jS$-426*in(DX#n^c<Y&T9K2{-pHYy>LLK@)9#ct%6o-*Iv*zi;zm%yqEs05ukv=u>!16XWk;Z_G~frSZwI*E>g}I$!^i7_F{Q@5Fc#(w>lFR?;WW8xDOMhdIZqWoShMga}x*;j~XtO`jqIWn)nM;Z5nl#QOc`6meWXPo&Wk5wfn@i-8Q2c5zM=HrwuWB356~w0awI_+5(pqidNelu*?3$eXa#uI-V1cK%H!-CRd2~swD3WCYTwSa5Z@tNL2pnAO=4qC`+USY+AqiO7PKIK3T`Z%lm1~*$(}L*<_{KwOI!s#}=AnbVX!8B0;2qiFD&-I9sw(-}F2{XBU|!_I-BmKccmS$su%l>;TlcdXK9#U8Kd7hA+=uB=ztuJziQ*{3BiU8=Ljbi35Wya#FNZm}GsxHidg=c5TLFJhVQ#RgDiFKOazAseb=FXQ!-RnHdhDUnD3azsSjjq<A~3t_uwS#)T-kYzIp_nCZMN%|_g)F>V}1lQAQt$|AEUNLGQrw|4Y4eE*BbFN=W7q#Pt_y7Ev~JBgXW;D-b%u@%fbvutDv?@s}bW>P`ZGmJRR>)}P?@k%ILB0rDt%#o~mVE7FU7HPddr6C>j^2sa(Dw%;VJ~@%K$$|>0jnprm68UAJpp|b0z%Q(vyE38odb%In;Oum>G;*YLy_n6q#VSPBn>@D)%|Xtb?KfWY^ppcd1eQ!%$XQ46j#ztq(9f~{CJ$3y?P}=RpKOZIm2A!b%HH8HK~oMtB1@EP;X~P7vZJmeJ%X-np=q@3VgcZ#SAXcdv~C-c5#35mJ{D8u1iYadrf7j2l}>NYGaU=Nu3Mhx@ivsAjPF6^*#L!duMvKCz0uRJIEit>zZL$K6MmoB#rA*BNo9^O_gagdgakchP^|mNqsfC%4^<n@)#tFZsoR$Q0Cf@vUkI+I7r=KRAf#2uk<h=ETsuOkO^zlI&ZpHy6OKt}!a1Qzk@30E*XE?RMBg8D+5+L3F%GU?jRi#PRpFzig3O98pW*#PY@SD0Xx%lXwEQ&byD9i1VUl?W2326Q_Etdmx^)5B7+`|H5OTlh53}HNlpkHNUgYP(v822Ks`L*8IsDnCBIV5V#7S5wz@uD;+m)FwN3HCxR5A9;d26~SpFN{HoWkI@4~G5{h7p*^ACs|nME<#jk`61K1@V3P7g}K7Hx@%ng&OSFK)nL4`8dELgO$Ra#4UDmIOfC)gay)7Qgr~URbe5voheQv2}>0i#iP*v8<c_~Bmhm_z~DsODWh?LzmHl&*Q>04hiD=)`|HWAbQ}qnmdmdK6MO<#*{)m(XKP{sICOU=7*}eBPx0SeBkF}GWO&-}vS{`e6l7Ggsm^!`dzQ$fx<WKo^DzpSt6bp1AwH%(@z#HPr@0L|TO=cm<Lnc`fM`J%w*AAU4AAh+YZYbzYeW+t9ZFG;gY95!9NSU{eNy$iT*j*S)hOXbF7N<LU3b`)wvpbQn(uwjYvlPt=O(^l?W_Kck!JEQMYd=HbV>{zb9BJTfehy&>1ev(27|zJBEyH5llcTMBLhA}Wo;_G1l~=mw=6+r-ZH(pf{qODA70`pA-bcez5^FY#GM<Veene(xV&g`BvKBS!OL}FobUs~^rarQ2}0$88t)AgP}R2+{peh?8DMXNZ0U&J)DbIQep{W>VQdj-8deAe*Xo<Y^uGZGKOE@qh}X%+CYrzpNVF?@gh3;`#__7I<!GS|A9P3<W>o0Sux;Z>vErbnxjF@DiO3LS;|KZ8db#BOnjIr8Eky{j!};%kx|YK>t8`k$Z7gWeYfouNp37kTKgJ6X;OPaQW(7I7045gWZKmUiZlYc@>lu``pMTCxh2$DYkorn=3B7(Q93(m<&@%CGMG6urI(g6v&;@E~n0gYtj5NrFwkz{uvW!oRS@5JY+~I60TbHBZcgALBgwT7g9a9Z4Mc|f_>xD5b4*f(cl?17u$87{DR^Pg8^BT><%$aZZb#|Y~L62(SPBdQ_okz;KWFQL^@CA2>1-K7AAQ&jyeyh0!UrfOxx@I7++1!7mgUt~FXC4TX@<uI~THv``s$i*J$`cJlzYC###8&G@H^N;V(d2~SY<W}bZrOIL(lIOP==gAlp;8!KGslku#I~WxA76JI#nul&wC6c0cE0fROMoe(@l=Xr^9={x!*rK9*d4+y5IaUgJa3-8@O)rLjJKa4ph?k+%Vu_c&>`ogC<;du4@j~EK&}K+cz41Wk?EAR{3%bhiD#bEnc`_xg9mC|>}|=Ff~xn-+>zW@yFBm;+r=Qt<ROaa=O2eE7iT*4`(h*D(iA=48GP$@m0aRBEj5bF>MrnG-Hb9{Hc1V^=6%(^i8jg&L+6^o>|A#5D3pAaH4KBEzu0HP-)wK#FS<l#{tnw1cSS3cyI66L8cO#FecfoV`zUVGI%)Bqyi9B3!^rYwNYl<P$P6JBeU9S}6UC2%5{Kn9&<{;AX6NB!OkG9at9gcRz%8QqzB{<w-`^f|n86h9bhln?Y<9zWZfRT`dO`$=a<<sM&fp)tHsXcq?XUsl0hdRM)ln(=K+93opbqqd6WMU#u0wc5S6aP1CE8FX?&z)ogI;NeGVzp|)Td6BvBb}h@;QFj=zkdlPZj1Ovsu=vVyCfH(1F8cN0g+8uLr>qm<n&{A!^twuGjl+e$9>&66>wT8O)>^Q&Xe?C95N#DC%O(G;xR)h5ja^8MTC%6Q~fq$U3Agzr+_K2o)Z{^Pc!;pn}8(m-hw=vo<tnplm=fpdmE-Y7LT9lEJ*wiuG3d_7O6_7uO&SveOo+z(xj<$VxI!td8sebID;PqV*LLXb?u09uwjk6P$fSn8FK<Xu|!Z(Oz?Od9n_74yeIDR%2A;$%n0z#SRJ0p)S|6V?uTdyc2iA+g`9HTIvr|pq7AG(Fzve;#uh+S5&Y~tjTK!)^S@>>eCbH_fqygQEY-woBwxc4BM8?-nE#+t$bdr)RdU&&+t;av9XN$HN_N_du7cqdg1e@Wd9c(2+OS}w)PZ3CpjE}kmhnshM=a2EOSEqf@C$3yD95BF!QO5#N#7to4gYhfX-%<_&1`6Jm3&y0$!@-LhQK0^m8I2&RAM5eB%XDiJNE^%M1``Sj6FI72qb9KO%XZD6-494$m3X8iy0ZQeU!N7_xRn+wWkqVXADe(Yd0lZb;Bz9dDYdErSu5_TK$l5kW!?2+?g(FLh4^Wf~4M9q@2$V#&Q@vJVcyDJlC04Vcf6Y3?Q}tz{){QvGw`K5s!O3I$+fkMBE8hBaO;@BE|dO5yd6qkFFY9Bq0dXR8uGDDVim<q8qhTf-R%4-*!x8PWHWoOm?^Ffq7<IfU!LP$bsdiF@8hCyc3BL;C<1Rp~4{$%dtAdR2YtcQVDXk7W$iF^E@t8Zjb@`Z-Hkg<)%ThQyU;18IGK`6w-2{G!;sJ^Aoti6BugzC@8KN28MIGysn5r0THW_?WOoGQMi9LMRcvU1J^PuNT3%ARZG%4wBsA#AV=_Dn-2N#1!_wiyk0*wf42b#A|sV$jM;r#ifSh^cIw%D=mCDY*I=nGB@5gu^rfZGP@|gXuvRF(1nT-BrX0#fg<HM{k^jdx2+%=TzQTwzVyfpsH(T#V4N*Bn^H5<Bq-3Tv?<2(p?~Tu;PHO21KK&E^6vzX6e`n;HV+wN!_efSW9Kmmcl1zR$%p#*NU(l5VMlx1bBw}|nAKBwEsaP58A!obR}_wfe+cQmo~YB&z{{$l!M_oDjtTS<X#`>XVrI$`BUh1$Ny3<|U)B#zez4V-?bV#sjLeX+J@FM;x}_Xv{!q4b3>1D%P0oXG>^qhM)&EKXY|&_`B(E9Y!|$7t7k9KtcUVlyv-Zr2SV=5*Kjj#Inm(p&WeP%{ur}mG98+LUgc=y;Eyc6`<=d2-_lgE@9b)RmMdAP*G05(^U;xr$xW2Q$wGWe65{m^mH51DXXaK5Uo9J8*DPn9G(3%ImBQ%zwxG~`)HWk22cs~h|fsO;;id2WWC@WRw9X;F)E-fpdPc@)(OzfN~rWi@wu2NPP&$E*D(3cvov`UiSE5!Gi6j2Dn^*=P3dcc`Bv*WlFhPWN#jC7v|=IITu!x=a9%OoAeDyO=2)@LizkeSGo{3(and2hE4lY~jL8kSvarZM2EFR*-;59gsgGx(P_N1-V+&Ejvo+#?{!C9`OpCjmf7R-N32PUsoE;4OgOH~a_A{y^-NX@HQlE{Hww{`od0k&mw2d6Opb9-i!mt|O#RQ#BaWhDZKw#SR4Ru8sAouJPo@Uf<@9UO+}}iDUsI@uK^jHGVZ|W^vML2SjUM4r(MkE|o=^m?@c$oNUzctHN`aRW3Pnk7ix)9Lb}h-g(O<iqf2&lxe#XVT@}%D0T0^mIxYHw&$d@QZHd9!dwD{O<qqu!XpV(TK>j+vtpg%TYdGxGWYimm6Dl=R``JI_YF~2<Z*yyrW-txDH`6wN-~{$psUl4fSD>wIT2O1Oppj>6NK0A#Ib~n>>$y{wiqSGqH&tO?d8ZJf@t`h+c3vT(6n_R0Cp~N5-!6uIpBs!L8xOH6AiRt94Vsy8iwP}2~5t?si*#zuyEY4ZtY4bE}`gCHitJ%i(5+%-w*VH_g`XiN@yjpW6hp9sm{ZFRj}UlSy#(~9d4L7nGCM=t+}2J$TPg96?|E}9T~$uN?dN~DQaw`#G{Vb;R1fb6fsH?%D}?IY0Uo30QBr$g3rq=()(jD)Q4LWQjsmd4dRi(evzd#fM3?#U<MvFPH0}mh?EoBGO)`iMYz=vNsZW#0voQ_J*-cuOOq$a`SjS=X}-Ei=MXSu7YYI^noYIytXE2-i(-uT!O7W8Cs8(plnEgLF+gvfi*lyJam3_bIB1VDOhUuxiEdGD+X#k^E@#gsPbsk`awNI=74{Xwp#)b9x)hXju=O%cH%KEB57XW=`m1zT9M+}#(!Cr9QEB187LmVq{7qvujC+1?ePqfG1C5>U<EZ6fNPK2AIoG;tF|44#pUDlDE@-rOlpIIHa-?-4UI)n&QA>*!@gW}Lv1!AX%z7fQHmM4W*Sy?+#;7tdrpnB>p7fd->|-Nc?$77GCXN4VCsxqBGOve;zHH(NDibVy5+q(4fn-g98YNCyknyOTs+r|=gEZSvrL;uxFH3n+3R+xIgeanQAvHou)Rzz)*4Bv^q+o+)869v*Ucw?TB5DJnWEQouq{P1SY`z`+nf!dVVSgXJqO}6?C8;A2U(h-RBgWun2G?&iQP?>%vhUiSSL&?0X{u=0oIBcywK0K?1gFSJ859)vKmibsHjSB{jB*;DS!t>cv*;$QH0;Fl=-c8HXce0%L#|gFHd7y6?8|@yDJ&NBiT`NM_L8VX0-K;Ac6#TFHLgE+5o9!dRrmp5PmEeD1kDe^f6JlDj<@mQoF)D05q=k%1_gs|C|IcGd&L19rXokeOf~DVuTpB@i7AtXSI*q8?PJ?3ef7j%2t4`OL<*Z*@}u}Hsx`(u&R(0@x!WlpIu_`g#N=e0HJZ}git`H+zxLUnP6dGkalNJ%^yC_tAv@PY>D_D$a**%M!AFg8e#%cxdRkyk@!b=5ew)(46}ET<B{ZIb2XKeq^)9G!n|CLT`jLXoR#T$e^d*y*0=`|<Ml|>}2=pbEC!&w?SM&u(>+74~A*j(2I+c8u8L~QYxV}NI@U}}oWsf=^;3oN7Ug3#6>SXRDQ+)n)5GYJu$ubutQq~Q0BeF54Sw15Hv(AH#q_<>xFkZ}Ela<W(mij|`3K;IsdEFAA?VBWO@jiTDe8T);cMHlox&z7kusaU`7DJiJ5KT~?K~ba8aeQ57fi~2d4;Oap_`IWScY82Z7M(B=MmSseY*Y=j2lT)(+1Ts7kjQ&9!B|`t(q#!i{}VQd#xd4h+70efx`?;NP!Jf(W*~C5B{zH)N6t{(Viq2&w8v7Vb$!G^N$`IAI)7=%_D!igvm~RzZb{?DK6WYxwj5&8BbRW~zqrPut8zy-Cpz^5tNuJ-02tP|XM=n>-fu*Fn-S=et3Ar=*jlv$5k;UOWabhNU?-L1wxsCN0eJ3Z+W+Gx#{fj-Xy+|OTM_302>1n1)DTc7S{aMiRv{Qjs#hQ{{mB8Acy+3B;tA{PUy)xv{vRTkSLY?e0~|+41P`-e`Ab6CM(^agF{6oHOWKZ5a6J#wFexo>DJS;woiQKaS*gCPp7DfPS)Y_XY%lPBrfZ#q7e{BRiqM_NyX|e4Lc;Bxe;G+z2a0)vZYZ(sI=%tM_4^|*8E@nl+9wybpX`FV2_?=KhNgHlkOfg-@{l|M@*ZJxu5n@_!7rHgy?0U+5Uc{I2f<Q?kR9uL=a$JWU|&iMoR~iT(Jq{^gV6qQzpR>-P^n`OsREM?CT-G>F4-&a1L?t$k|{p0+@T=@pfMEnH=QW->DSCz^Zyok!<idpmcClFY^D!fv_LI96r1d|@<$mbD!g~<KOWP~OQE-NmG~kG4(VNZ$nY^YpC(CKl*K}3fyo)53?ZiZ<;{{})bz8zi=k~{oS(F3b%lD&bJzyFXTPqul<)<`3I}Fa+@Yf?@X65Y93kZmpLre>v(RP^aESq8UI9vPB|rOxe>6Nw^H^+5u;o2sO97$zH-RrkS-BQakI_q>EUq-|j{xLop{vYj_ZsCoO@lA0S~|7PrhpUPuf8p1aD3<RvRbC!@U(G6Z~fGym<1(F>r|FkxhVILWP0OT#MVGEAmz}bU-6V&VKOEdD0z|vIEy9nOwo|=Id1=veZK7;*(4;RCq>Q(lG{9Aa0ftujSKa{w8B#6k)<Y=7F6A_uSUY4mGK1cr@8k-h3Cf(G!NACVnpp832~I<==|q%7{0)0?AoUEpcWKQ8dRJ&;j+!YC=-%3y@l+<1sd7XpKa54YAD^BYnizj4%b`QF6jIq?)5YV-7MZ0`3NJ(E@nV~oP0|D@uE=`U-&7@@L0fw?VrW9T+BE;5cJ10(9TXfH~<&KaZA*$46ch2Wm|(6&J@1Hsic7GVzDR;FcXvJB1G{x2e&Uq;SeorPUMUr@L{U#o^!jUOPrH<X7vbmzcyvFFpR`#4GHCQJpm?JjR`za4JS|!SX2rm^}&Ts&OIZr6ZwLQx5+amTdp2Q>qVus*j`vhJOMmZbr9f^8g>Fy18zLMr{ejtCJXR@b~#G25T_e(CB`fc9q{CH@`MN08UwZtPCCu~m{q0jWg&`^lR+&c%mOAAxOBocg#gY+`hYYgL2UmWO#U_O@n*7%HuQnOyd;e9U3R~mF$iw{x9c0`h4h{_Ku>pLxcCTPBTxUK;Qkwm?3#S=#kh+Cp7su8z7<IEpTNK`BJSDfZMdT3wB4?*AmreMqVn2BwpKlUDig{>KIX0bsY}?z{kptd+AIw5+p<hdbpRIfa}kyGrhpP@3?Xh6vOo{2jZSif?5A2?i`EU=5CfNOannzK*7ye9rJ@?r3Cub|FNnc_8(@v0$%)AbFvG}RWZpW|oMZzT#D)o>EaX4(qG{*A`LVZQoH&M|l9}Rkfe3}+vI<G33A(oUVuem{lqcK&s)3F^p|Hyd#qtm;hju(eT@S%09iQQQs58^nT%Ac~mjfE|3MS>$C-vKqwjmtx?RuG>ut>w)C0Hhlr)2l<U;E41C=!*Np(JoFiRzEOZJ=}=`?|UnZRwR*L8E`dVDG1G&jTu9HZpH85E>|7=5ngS#@TS`Ibc>&cgRvc(RPz~#?k7FAV57mDJ{9-_`JE<lw^4fD*=b5N6ZmL<KR(Tmed{qe9vr+_k6%dWjO302yTQ3y~^ZC#?fB?qc@sT;qWaGO>N`nA~m@4t^ote5_BXp8b<Fs-Pp-suvf(tuL=O$#%#YpAwZ%Kc+wQVlRFnf8u+MO5RIE@GYZ%VPM4T?Nm~lh8bDH#OK1m$L@~3PNsk?C9YUpI+hgm$`aPaWYA&vEC&R?xJ?nGgDD8UIyt5P!aEQH8`d47W)=d?A`Fm!Qmq@XWs-t80KH``WFH#hU2Z^c9FMwqyp?MAs+N<u{AnQ9^5vON}W&iGiL6y((Qb<0~aO4s<x`-LP)~yDRr&zD=_RDvBsq1lME(5DO^bkmF0(O45&>&evG<1`n<K5_AGT?Tnnr19n879jRl=<m_dn4y@!_Iz%OZFHek3bzB$mZWF*_ww4VEwQ`%4HfE+mAe*x%euiB<)OPTMbypDw=c~O?9&&Rn3iy`L+oMpVGdY$OJYH7g6FgzwZN&A07qYMT?-BS$XBbZ&1lA(#4POYl$;H<<m;ykuPn!tDMi?T1LhBs|h21nis^<K;>5a;&SxcM#)OKoaM$qak^@nUWK+#e4`yf>#m}L(7Dd{l}o9bW3)V>rdO9E3I$`a18HZ^l?HY=;w$4#vbi*dw0x2xPxG!x`tQS?uuX+0jnf&EDcQ0^njvc#8ooTDS`NwSQAd0c4R%44n$wG-s&5ow=rB~&GLIupG^|5*T)5rXWM>@k?9#ClBF77CVb*l93@^rXa|Fsi36g(Exnr_2GXow#Qx2cvI%lh{5L>60)*}8fHt+(%hSyt|y)x0QjI@rOm!K)0x#Aym8nc2yI6X5kvB?I^Ra~ZCH5HH)8hCbQ;Sr|3qs;8U(!i0j$MiCK?3<yjpNNAZX7qXL;(`NL#msxRiU8|ng=&=;@Lu9mKJNqW7|iHKYA~arcOc4OP9l7Xk+2`GDorNB9xM-Gfvk<MbX{7Z!8oaGr#UIPR9=FDCKT<9I0p2zdI44oh-T3)v$Eo&P(g;~4&tVZM?|pzs;-<97;q~}a*zxIp}^;dl=OtXD<UEhd;kB>7dZhj0WAR+`|7N)t%o9MP{SF-Zz5E}$VZi%>!B=Ii?M`KZ5JWoyoM645k<3eZH-*<2fus>y-HTrjk|=aJ;G2%aY|T==^vs}b2IZPw}Q>8+r&Ti!#qnAFdS7#7_AKov<g$cy2oz|T`c56NghTMbOoGj>k{*fEW++kF%4uT02TlQ7{E0uKqvrBKo3Ao!eCiKh1WypgFb~eeLc3rWPrH+6YSVKMZ=rRy;brs85!--koXk(xyXn@-!9Dfj*A`o84e8mK@=oGgfOBdU+gg(SLoi;+@Ff==GrNC5MQJ>kA}b~!H3}H2Wr8gvOdDHi0?Dr<Pu1`2yH{bGn^HEG05-{rkJ#sX@nVK4oYXbln~tJF`iwH@IXUwL+&_SuL3%1%>7Yi8@NyiRRS?A!W_XG8(Ikjp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xo8g!CPAoVgpoGk-Dg_D(W8`3qx@tCTcJV`yCV|9y+-~<;G`2m7CW4F(Pz##bKJpUwgsn&JcPzO62^w69%*xbVPfJNQJFJxy&B$dy4h{k53_Bsy37i7l(4L_oUICiG)9kwIYT|7tdWRvh{nbjLDr1Wv{ML*!>}+;?E1xD``Bo%k%ZzTA!rGq^a_HKKrzh!ps;Y}BC&&l+dl3fkTZ1>H84usBJ2GIEWq=QQ0BlZRA$2&xUBtcX}Cd|`fx&X88Ix_McEJu(-#n0Wb5@$b5s^Hd0F8ogt550i#Hq?!VxI24=%zEr6SCgedS`(;-w3nUmiBjGk}~6l$-`m5|yFykERbjGK|F>D#P)3;P{pB?8$>rk5SfVayV>UDTKg?(8Ae~{SOg_TL=!N9)i|~9w#`kCWf$6Im9L35tP||u5?C`_z$FF?qedsQYmLbhzf0xh+~4xNKBekj!hI}dyJS6VYGP7i!@0Hv9Km&<b<&Da>_!Tqi1*-ZUx^XeO!e2OHgf1W5G{D2X!;F+)xHNh2Mm@`810;h6yhoss|C83`wt01ebLvA{y@X;V7$1D6I)ojzU^ch7WNnOkq0)gBmP<5iebl#!Y)R4a$Q?f15C~aD&_kiZl_(TsXeVQ3U0@_%{}2E0-`A9T!(##6=={Qp^w$4bwd8rM;;<1qIu|Ek^Ps=r<P{oKn=!et37Ysd7vsCfItWs7%)utr3+Tf0z-WYztnEP=tp)$mkg1CS)SAlJeG|7*FfQWUVzALuK}cO*8`X!zE{klD13)5f>9eyJj`ScxIz84Qt+EDHtX~3mhF07J>I9+{N32FrnWdl@qb?_=*c8p9{@XB;mJwBOoeQD9>}y%f%cZ5AP<-&uMgGvrT9wZ4@Kdn|0F@hF#!yk!Z|E3|}G&H9YV^MFYv%hqva+4N);WGSkqI5Dc1pGk1*DM2I%X+2{Muw<D1VVJ7b8VFZQ<YeDw;r~ZVUbSRh-6sL?*Ti$M)?XVD(9pFp&oaqn?QO_KA5l#Kaj|HKvk+9xDD(nP@4<Chiu%Y)&*@V4}=yPT&;fkfXlbHSOBM#1mL6#$z?f+;Fggh4Z_~Ew@j~IsxX>EmwA4K}GElvT6J*b3?E)IVHLxu@3NF<2DaU!c~RXSwj4HC%<MbnrR3<rTlNFs;;07C!*DHtL!5D)~D9dx_*=3AHHYu&b%mm8DQw5xsHRpYd`<N!|kpIaC&1!&G(IMF4Tlh6e?`dAE#k%jEz+E@se3L4#Eo(MMVMbJnSI;r^zvT&N@LH=h6i`=cg{OEWP@o{a<^mFD0JQEo!+q>Gy5mnKG=7IPhI9L-4aC5BDAs3>@5By`vcYpe`^Y&OQ%7kg(GF2;m=bZC+e@N+{L8&5L&uyQr_PszhCWA-!Vo1uJu|!X5unZ1=MW6u5Mnc!HS#m4umVi5{shNjNCaMRn#<pzkjlI<Hj!`K22hAp60h%|eRcoF#4ul1KXV+XIOdKCY9WF;TzQbDRM(V>SXDo1imxTKZ?@&a;ZIQQpWoSo`tsqC_Wbd;HYb!NX;bQ#WNKT5?S&q%!hlzLu<Yp&v&KwK+rvwe_sE4a4Y=r?u-E7CoJS-FN{YrD<G@4RVr|R5^?Zn7FD6Z=^_5#k7$-uHRv~tPZ1n`w-E$wV`@BY=bTS1!|K*(@`nYP9c9k4E-${6~OMlI`_`)|}0-L5;M+|alEzG)Hs2SPx%AM1v2>ZqY$tfyRAY2LdsK2(`ReOC17;3rrA5uoeA&Fz@ZW0NC0+y94GM{0>^@_?SlELP=hmR?0^9-EXsS(7me#Z+D{tYpAbxvMl?Q7a%_lqRS^nYd*#(@hwDMZRS$hE_LSpi8ek1^?*!W?2uOusPASG_PdJO_yGuq4B5+8zO2WOL%rv=w97+uh5IIoG5%;RKSx#;WP9zHp+XQ$|exQ(Fx7L4&pJu)UI$zMYV?+qiMyT#F~o9T(moPMOm)adGVF&$eT9Pie4+R{B&|jZ*6|Zdh)w-$PU)Y%v&;53U5`hj@DzHsJJDRH|<F49Z<$X+udCYd((5+w(0BbI0~~)%SO||P$JfJ*(Qw$R3aoPaAC)ABtZhgIwrj(2~dD!RU-03%lvyrnm;H1amVUR&fG+WtyUAZhFuz%A-Q2CORJGrq%uH!rv^M(#6KOCS$iMY!AM`o;bHLmg|tk@&SJuXHJ3b&Oj`HkvL!KAQe?8~SGQL`bWqdMJN009mm$}J^k2aG?XfRcx6G+8_}(S;WF~vjQSicJOaOU-0Lo=f4y~W{Q7xDBxh#kxv$~Rm+pJL5^J~j%$rm!2siHMi47e=aMMqkJVl}wkMj>#q*QK?wjH9`RmyW$u**T+LB91%;VEGiNYg%^>004Qgh4Ln`JWp%R&5h09RZ>Y>C90YARocrqj6?GgG)=HD?e`DOZEXQ&a}s}sP(;nOO5>Bf&Y17Zd*$D6!VzvIIMGv19Yi9hy|^a6*hF69QxvX&6}=O^bF)eU7<wRlL*-dIiEpu2N${h2`nl2Q;qnGb%9u;Hmo9f1W}OCwtHgqXtb9n!AAYsF6>o*x!wf=H^Z-tPA#!b1oJ}pOv#)2mpGDfPE9c5l1^~XW<1K;5mizeHydN$K3cPhn>Oo~Q@#snrY(IG!$c$zM#_Vk959WH@NOGA`5{C+}?B^qgR58ZW?Np)Z9#1N;&FlubPe=(22;L7U@3z-RJ&`WAaW9y^9h*Jw+(!_1{~@<F^5A|g7RLk!_Al_f?5Z%Tw7pEFfp-L{f+Y5Xs8%TWLQU7Do}3|157q@YuCHx_&i^xS2Gw^SBRjx*;!-jdu&pU&_`h>Nkq<{3lET~c<31xP#63(Fvtg8F<rl%K`d3mwv3zQfmJ#)iKTq)<9PKVrTI%o7(|j<Cs1>lypYqczyVbgS0Cw_1(<iW@_s0l8_bRhKb93$n`lH9@ac%kDrU<EJ$s)&5?D;q_s}oUhPHgS>p_{%?jtOvHA3=CBfrqrQ9;MPmZd9g0!jZac`1!F{Z~b{vO8(`su5CSy*w3sfYYl!t=6Aeb=xy=$8@IT03uHdQnR>(DpZ)#IBL<yH3)JgXD0evj9s9D8rBS}NcU5EmhJ(S~#mdW-o^1Bq;M0w}m6tH*rwP9E*)VImMTfB|B6Uxw1IpjgqwU#zNbyadp_tS3`(qbJ|6P5IRPqBeBp?G)5J-|Kx^`(orYxtts{uOd^5>;OGcQzYXYvY_aM*%%WUYclCfBFh4E1y!exUGV{aJ#4Hnv>u%pO0=HI1fen5j%)m&%|%mgiIdUj<fqPn&~}{~ftl9{RzO{>@;AEciv;2+cB4ZfwiCzy4QopN4pj<1}ws8C&?i@$b5kS^dbGz{<7LluwaGx=A>HR^(vlX8%6DMUy;vo3$dx{jWL*&P%;X;#y(0A9NGgq=;{lBBy@@p;R=O!GPuZy6^*NeNgLuxC`jF20R;}Z1~u1mPTbQAV;Qj5lW_Hg+(pAWt9KF>cUn0NPP;d_P2t_^+~`?&@+r%f%THf85(cZkH2Pzha&Gs2g9%lb6ZEqF5aT3HWCGo|M;+)$2z=fYFhx4mn=&CJ2iaeN`Iyq{Qc!m+FB+wa1f;>ZyW$LTF<x)ty4cu%zSamU~8{bD_mC*H@Ck<LL)5;nPrq`s(|F&l8KJ~x(;#zRbqfzU`FBN>L4o0Dtg%e6>NCJ)gx;`q%N&SRT`0DCSES_D%w{EA7J8YmTfqEF%8`sI)5{O4C{cz>9SYk9U!f`rK~8VffTb?_m&E&d|fEr_0KN2vyeE_rg{hEXOmYu5EW-&`uQC?D*j7G>cKSbF8HBcLVplGm;Avs0*1iJEc!g@>}zy-Sv|yh!k`HfDU(c_@uOtJ2N2QD@-SdxmT$F^sB0-YOR1hyeBK_Xb}kfw##l`*SYe>nYX;SL?OF8Tq{?bfv(ZW0zJ;NnitYybp$o+2DR*?d*brXaj=O}tgSiiRd0EE88dYBtF@O0tXWpr&(x2p1O)~n>yK|ZJ#T|Y+uz*x%_%>!#0?WQc;h%1@LBJur!SmDB*pw}2?W+La=;SQ=N`x?mf~f;VwTMLI$QcW8TGzrpaFRFG>TBTw4q)r`#^wc)rmp}(-a8=i-IoFE03WRo84=dy-o4RY9x}y0;B&SR0OZH(F7Z+(7DvXpkz+jQ|4g0L!uE#HN$KL+#>{NTTLjBpYt)M%U7fG}qE0TUEi)a-*}}$HmmgaJE<o=d-_{csV`mH?+_F`B`<#ngZI&~y?x`#Cwji>=)bh`ya^jQet5)~T{ohUHFcFfTL8Sorumx&UYJMKAYi3+OMh7U0E^KrzY5&S{olkbGN)lWV_BUl2f$$xcE0+7oTl`eQ(`)?fG!iDb*vSj>t}WF_P$+rCrFUY{qafoc^l5Z8I>JAorK%X_`jP>S=}{c(3}=bRoH#xHU^hUll*xebQi^N6cEnUgO(Zj$hYNzp<;YxNoewM(SV{SybYy8QC4n;|y0Q`7=R-zr#>{hQoy(vOAwg_D7xN2eBA#3uQrstyFM|++>d|5@j>ebr>ig5LA4fjlMvpZ*t>saGFjYMGV_<6CY_AgLAv6HMyx$YTe5#0MQMy!-x#H8cmeX=5j;QRbYKCm%okq>11C21WwrT@hK<1{u<2jG=J%SVQ|CfW)RL*me-w)=MrU#@3{e`aKa#&4|Oy9+`IEXzWbI*aaktjH0Sa}3%F^YUKS}Z=^ZK7BgPzQ_YGaq1XoXiCMdghr2bTNZDM_9Ga+XKV)Lw|=e`DzrLWO{%m2q*x4zVC#QR+zcISK}c5hTrCAGoAB4C%V{RnFmj`-j@xQ4C-$|5C;Na7DQ8O*1#0=K!8jn&0?Cf2KxsPj4g|~%>CDls?{gRN#{=ZyLI|7)L3#Bxy0i{GDPZIUjt7NlF{{yUuGXgCz}9aLd~7F|Gv`u(i2_6J};6ertRQCLa1-;$J%r{3K<U|KXI`qk4L<s8F*Kn#pM0PXrTW8VgBtYDa{nQ(pOJjgzpSGn=4-q-<fX9GupJVm#}HGBa0Lv%ZS8}DX1x*Arjw}YdE2Q-=*DuE#)KnL6_@<+vE4hF&DIMFPtA1MRH8b)lHM*N;fuBYh$haWZGb;XtGhNJ56z;Z&gkFz?r;tO2v@(Rs-ipo+4FWq_H)U(<B3n^UY6CxEy33oVrwzT?K^rCLaSG0*DcE!bMQ5%Iu*}Xl>q%5o%)A_iqR1U9YTsOdScPjRbMYCSRNvh~02$5r>a;hkm_#R)@<jSCrf|e~^e@4Y~)bn|=7kDs+QFt87x*EyMS%8O5vm6w@%TdEEJ$8qeav+>e)ORMA%DFy|9mS&e7#=Mokn6Ifm<N$YoyF`MW8&AEI|3(UzGY0-d$;|h;57_<tVI-e|I^Yrp`&ROX|h-Q!}{D~RW5Cz!Q%A#h)Mp;{=xmB{QVsusb0y;rPUbt2HkU(;@=q>5%`@@ihA_3zFL6ug}MJFV79h&ay6kPcm7fqw<Baygt@y73nP%vi<@0x61zaev<Rb>hwVQb6HaxFKjPc_D$8~677l=ayK!=d4A?2reRwN?rUQDUw_t~}6ShDHv<DL_%U*sZ0e38`iHa(S>Ef@j+28#-SY#t*)#4P<SohxgRZIS{!YLPGz?74gx}6>SIWhqN^n8j}?wftXta!<aF;0>qQrY27EyQz;$gh~TMu63Sjw8M<{d{)35W`iDMEX-aS(<=E2N7$wj8dKmpuq`F|!-vF@0USHxd%TU_PNzFF3O39&{uEvg7(&n@xCG;8gygr*QXYVubWdlt*q^;Ml+CO$d3bC`cYhytAlTTMZ`btHQexi?EAl7<U`<DD56&uj8!b@jUzjB&$X1$a86z`Kk=PNpM1}CzG#MFKv6V8H%T}pw<tip4JTFlOquex<peG1YE{y&JSnq9}U{BPc&oRaD+ly6D-0MG>*7CT<wy1Hls*4QMyO1VnSH`xl7wyoA7NNY5sH*?%xsA6}qYp>qAZ}2&kI6E5xVnILw?+8HwzyQ>!c3zAVdet<*qAhG*(75;+NzVlOtO^6)TK-PA?sg}k0*VcJZOaW%d1)X3Q<YyUg|v|LK1-$w!x2Rg6T1qjcfKli34;4Z$tzqgw!>c-l4h$4tfi^$x?l?1kYd7^R7?JvED|Umgn{4gJk&|d-WNf^Os&*f1}TJ~+e&^C;Q)htgj?g7-1Gq)rfSxW0Tl<RKh`M+t!`6%Z7C4xy_SSc<qxQ;6FSZ+eU&Aobcm&R7P^D~_?i;tF)<t}>FM2*lu^vSnkF1zWQjtwo$Hx=DKnAlJqyzfsEyd7z2;5%u9Osat&gw%pg$nMZrHJlW<2u#g|b&iZ2|~49ju9i(Ygg8TDN!QoFRE;0CazgSiS?P;4o@C(Wfy|?3r@Y*7yJ00&)32N3}1;VNA>7q`c#IBSk{Fp4(XG@g7kB)7w0B$=`QOj=G;R<sBoZ%<u7(i`1dMj`yH+ty_bOXkRh_)Ye}l!s!kLexeUsUHT^qtN?1p3R)9AIg(B5a3VDP=#x#8cLo}N&8|rZqYI(U$j<Vd$SUFU5ifDLV-{7$R22N|LeWEGf0LynaTn$iD=~^R!XRY#w5%lz_<LNDv$Fc2R^bB|RaI=ff6P#mkf3_Oy8c|X((ei>urJ7@I!>eVe=?-^`5V=(xt*dR|MI6Gpz3h+E>;-$J#eZcm~bLPCK)yBQ}{l-qP7GuMvfb=;)mw11z&n6p*yi&k?%iUcLY>jkCD2owghI`dbtUYOTd3SA!v+IVzC1#yazxs%76e%D_)b+S38+gNsP16xi&Qf%%Y>;fknLn1bG7rJ6Sh2;E0Ud@HE2=Gh*D2oH1&^^T{DUQ38Tzq&|%ETskGDPPooU*_(Ds8JSH<MEeO5m|;eq7;u^cJ_9rZPQrvL(M98mf>jeuqd}2}#N)t3bygM#&=O2_K$%dLOr*eF_pC%8`f(1TP|yb^5fxf-v55x-R5+$qguq8cEkO(V8>1-h7)EDjsGo-HQYk^gyk-N&D0o9L(STw?Gg@rSjbaeiUMos-o0vS*f+QQA<mQ#Jn|Gt=YG98b$pmI1K{sU-Q(kPWo$PfQ_ZKc`^SVsAO;tOt35^5tz4(YAy#l{b!zOS@b=ecOt3Oo}7mv0N=)feJQnt&a?4w#hZ&Z7Gk+}yS^YC|)L1MTj^)WBXZRB&pGYAOCbL(DvU039oN9Det>*7k%0D29AeB@;%OsoB5h;LznigYvkUKl`2JtNS~^zgW@hT(}CdC_%4*f<Vdv*dT_uy-Z9|N3Qw`&JsDpg}1nnDcFT%pBLfb-?t+l_U!Pj@{TJM{csZ!`0WvQREFe|GEJpZ-ek$$8zyuZ1s*9GwVu_Ljneh22udXlt@%H7a9aCl!07WRMJIbs)e!(3n*IlX23w27Z=sEm=~>i&AO8Vssj#?D9r&34p?O#4F;7&IZuZd4s_Nt(ZEPdjzvVI5)xub(sVV7h2oe{D%8e=Vo6Nuf-Duw!%+^4j)-o|kV?18EMQhdqY^q>0*x{uEP;u0B_JgLaX1{#Okk=4XJTGmR^l{{r_(AE35f<wVgw#c2Qz}HFh=oUCZ3K?Jf2Qx1QX58#f8VhqN8);(M?A;BbWmdCSs|i5r-MEJ|0hnVircP>yiezrsv|q!eTC1st=}*nkdV4K}<PRJ8D(SU>#t3AyBvwTqq>H)n!2o6cf^{fB-==GGv55E0;NWsE{5o?l}c!!BSL2i6{>im@F`7#F;1uViHKmgaDwJU=jxdNRdiYEhZQYOPiO|jkZW@2kqWU3EMGT%Cqmw7vW2G%0xQ1Pp<nH<Gc6&&OI6XJ)BTtbkI2$*>$tq3FY-VZ(N3uop;i}zyR%lKANF`^uR>6W}u=41NCheE+|c8F`<wMkpdUhQU~UQoz#MM>5#0*gO`yawBm!oi16Qs_l7GQQL!L;8R3H*S2_nF1bC2OLBxZJiufE~PQrW;F;VfcL@UCsY_nIi5_vHb6cjMFZnG2Md0+N=@SwpoXqb?A5b>ZI3N+NUB?DUd09FZ=$w+<KSbUyzkNa}BfA{0d=pWnl|MR|%@gH-HQ6uD)4>~`uLuU5|CCeD-*WJ8&eSLeCJw!BXg~;4|8+W6irs0Dd!-W)Vc^^XA?aw#<rEm8xOSk@BpD$yeI{44Zk6U{4Tj#j_SwCAT;gkC>HuQavo8R?w-wj{2@}sjHc`w4>VcaO8Y~EhD|EsJE;nF#7+NzC-`baf>=2>?JyIOA-rGpqUX<k56rAkPH3%CE<W}iwWG*p;V2C=0!B#rYYlT<{w@A<d;*~@l-XlPB+%)Z}|-9NvE(wiT9+uf>`GCuEbcl5X&rMvrg%OY&~yr%+8KH2f(e_=QMxRGB+g|PFYt7L(55_R7GdgsHoky*zVW7H>|Q>U_FgDz(0`6rg#7(d7H|2b!8_?`pHQ^0h*`n_Hln@;6WNz=@d!*^En!Nx?%_;F$G5DicAx=YvZY~$;7Ik~b9k9HKmz@xn*a?g&BvX^nY)7KVOZiM}5cyyifbR7+k_grVyd!!`R@Adh5RJx~tnV5V{cbD16W)o{Oi?3A@^zoSbQ4W!bhg<NdhtA0)3}hp<BuVYSWP<2s9$*^jE^QO~%*j9+`}Bl5ES)2n4g{@STJh`l!FhykquWgztR3euW2A=2nZ<vRp@iJl<uC6;g9BS;>CwUV-j0$nlt~EVYaSCu)Bw>C4G-<$932`Yo{KNvz6bc=9xm)DY)rg8+a|8WDs$#$@Y!81bQv2$e0-0ul0&*LY}mie{lGFt$f3`VAEX-inR%oaqw?T$+i{nfblfU+Y+@a;OpM6x+h%&hm56|V*xz0WW%P&cevVk_3*lr%A#^MqjTn=BSP7=P#(vvU+?Ip$|Lc#B`Jthq5Hx|L5OXR`$YM~p{hN+l7<vb`b=69g#}jwtf+$f($LGM*je0d(drJD?aq_kx5|mw5L<EeC04h~9m>`@66%8T`3q$6bB@K|Jy5LM@Q7FUG(<Yjvk0l<u`7cZ+Ho2u5x=h$0Vq0cq2wIKYI(mcb{i=MhrQD^eZj(Vm0Zr*LBGGL@UxA3koZHC|5;8+VrjQAuz#?RDHqdleHH@^eDuuXgq&X`b8jy>cmLs4+%aB|pL6Lt`*o>K>8tTHr;-earMWeDz)ldcj+OV#_(tT@l+}#mJxg?PLs00Qvl^hZXfVKTGXIz(JmSQGXDTZ*Mk^Zn)uYkeKjy~z6iUet6ZB$x`io9CAtsn@$ZTK--1e7~3Pt@~7!QGZq2lg&>1dd>Y5wH%$oU=iFR)V$+=Q*W^>p~$(D5Sa33e@EBQj?Z(AY($G&7?>`;gA4>js*cy(Y%({CatNovBanCs_B}z^@6I3Q5$CPT-QcBlU%>9$Bpgkzl0fkQr~S-oJcv4!(r_ILY;D;iZu=gT8hPIkd1+1qx5096uuPicuuHep6bmC{>=*2`f%Aqh;Yu#oSAKBDm4yXZg28!5PY&=594bS#il4p)1_i!I#J#jgH@i(#bscYL{%2E21A-mBcd8jD4HA)qoT5pN)y7~cBKF{F?SvFatI|V@_Csm7b{RK17a;h%D_0#U@&DEFxFEwMJibs(!F^jyQP@2qqOpdO<YOSdo6i0Who6n!!$cH2JBqOM3AsLY8OJ~K~*JaYu1%?xj=AW$j|Kjt;$drin4f2OG7gmO-Kg>3#QU<)PhAcnMPT}wA*5HLesFbOYc`L?=!Dsz4AFeN4b*?|24*LZwFm7N8boxlpYmE*xHw2Gi3byRLYjC@ozyil*w-w`_j;qcH9rL!}4y#zmzZTcenVh((Qh^F~0ZEndR?$$Fe_iKZhUr`Tf0wPqtl-M?a#n_x%8!y0gdE?;c@{kiS<x*p4H2?2Z4}a~#=5A3uiv5ronmRMv3YRvXodZ>c<gaUZ&b{4+w|&c@0pzoUE)9o#|bj@REiX7A!#cL~KP8+!)Qy$of`rMBBtq2#w|;qqe@iF(w7J<(_=OQ|a>LxvI(5dWaNm)yVoyj}lu&}#;{IU-?nPQrDKx-1ooaeVx;BmDoCy-_+#_kM;D!tLLeEPMNXY}pb@Zf3bL_1lg69P^hBeWl08%+1fN?m=Nl=jr34-#@~C=-7Gv@pA=?M76u=+wrci!t1Lm!+p_b0xz2__O(@TflxIQQ<3l9I&N<n_G?u?H^~<WnRs2u1Qjq)Vcdj(T>rMYYscOj+mU%U#;cMW5p9EQCf!Ud-%ksb?83iMuw|ZLoT$pJDn&V+su^OzOcYNQrCVvm4W!9)nKVfhrAS(vY)p=}jfk;HVs4{jux5mcH5Ef~lY=IQQJki2%nb@#X4%~~H?!JYKC2Q4`ltqSF5=9HvdTD|WdN}@92^=;hjY77v8XkjrCX^$9RzFysBFbqb1Uj9I@eNXMW0=ZMRzqi-Na4iMsC3;a&tn{kTxb~X&can^noP$QOW1wQb{0LGvuSvXKGB!++a*801KKh+2i+CZhXtwr3Ok*XU!&sY+MZiJg(TB(5yKrlNLdvdHfu<%CWDeonwffeIGMpux%r3t=mU^A<Tq)Xgj!(-#wns5kiiBHxVlefKeKZf~J9iG!rC31A<)SASVC8PkjB*xv%oZ?vFC|<JhxZjD6PqI`gZlgcc)vPWqN$?tbmA4<LY;M6!uAkw&9=kBHLh&N=!05|!xq8X~$I*g@iw9eQ+0#Op(JP{Jc4VQ(oUF~)C60__@euc03}<1*3laeae)ur@A{T9`G#xLlJp22ArI0>P>nX&RP_j0hE+t3r^GG8>G@Mx)c9aluqB1)I$$zJvS-AKtzPhxgFF?%-a0upQ#Tef;Tu{^EB-L&Jkcv_Bc+Lqv!u9WtQJg+VU`vC9V13_Y+EWKD}%Dh?2c*ry^vrH!Sc6bpmFI6y!oL`14I7s}KzNhDFtP>ctxvd~$mK>MKMBLap=7>L+Xs!+o?z#z>G*AxUr>;OS1kcpxgVy30pQ1&q}cYY7$b~lR2cZ|qwfi**Ldqa#eLS}SBx|pG!k66<xc)WTirOM1wld;4=X&{0yBnfjb2~6UpC{vmkm8W4?YGF-8O;$;goK{7tc%CQX$}=f**FaS-SXhirup0Vuq-rZLFc|`v<VKA=hE{lTe_nAe?&(8;DGq}Y1P;ZS8ku0LMZqxDskHYocJ;7^?R#Xa-jS)jr;fX9*5p4~5GI#Tup339n8dbXk%KuC=i5rs|48)#LAp$?$GLcMax@u=!IY^}pi&@2MM6Yo<&vhzRaq!aRiQM$UzBsrE;qKxEw)<EgF489p?IpM<)J9bjjZRw18v8m16kB|bcE7CCKwnP5<86TZR2kLk@Y?K9Kz@x7$F-58EntBepheYjhQ#z?tqj@IwaLJbQp<{5#S|cCPL<-fPMr9BB!dTw00`SngIX+0OLRa93B%1L;`t09*1!}`D9`W(n(Gv)HpR5mLf`sW2`~O03ri2KoAHL1OVmkzcRm7;;hmVMNB6q-|5+|ro8~5Y_BN@-x9LFL2d2^TpFeK5kP&0i~?_r<}4RA8(191^C<hN8{Z#bW^evN7mtieE*R4A!evvs5C{Yk;8*NFYS(Zl&yK7K`}Dv{?;p*E4=Jexdu(SCxv<_Fsf*;JTY3|KrgHB(E;5UYvWx&Vbl#0<1dK~Q&M}-&Dqd4xVqc`dbA%F`iTueOh*L~qOl0f=d(6X#C%1sbis4p}X0S^Z2V%UmwXIKZmC`c_Y7M0r2L%c^bTn2{`H<5itT78WP8@;dI6J`8Qg;l%TsXq!3yyvqne6(d@eG!bq(>DjHsq*aX>XEQnemIcyw`<r++CLy3avKBANG)eg>WY%F|aJpmFq3WCYayDJYaW8qJv^AJgnEsdT%G5_$WkKxdJewnC~a5tV0F%T54HnI%KqxjPu(Z&Gbr08|*J2!y<K%`=b{BL%ybda?pE{Y=AWBD|<Ku9xw%x-DArHA(!k>w$*KOKtyqIMJHu4JRY{fDP*b{g7)OyR9~lla>c5d9f8gM%cIW6M5Q|akLcIQWP*Qu<9NkXGpo26;o`q^)=dDa!<G6>3KCimxD+ip=7P*FeO-1SV4CBz)Gy}^qL=c^4Fxc4&td>CQYDTX5w7Rb{e0bZrGueQW(p-Fom(_Upuk;7Tn(ragcLPvg%0%9usF@-1d;~MEBeZ~28HgB!DMNzAIddyFTFPr&)o{x)QXPUtAr%XZV$J8-9|EfXI@Zl#r`Lk94Og7RV6EE{JQjOJChv%M+MA>vM8OP2SU69^{V4KwED0hx6C4GNx63%JO(}vbDO(<d`PeeRtB{S_+5>QtdYP=Jx(&N^QJ27F-!8y>xhjvtqndRdeYve<%WPxPuO;SZ^4Ud%<^8YtclTLvNQ+(DYHOWA-gDQB%6UTAe&`auJE0z0$40%J}tT`OeKn*Ni|Vu@{W5MopV<d(1t`N*JMxv>by)?+jJgR1RfT;Ik4FzlPHhnn}Qke<tj0$ay19sX;J?>k3B61NSAq@kKXZsh8&@_TCn772r2iXK2~y3`7<i`ykpHVxT2(>%$;Ndok&WUIuL9sL0NM^R8*j|JQY12alN>ZpO)N3um|m~&K4_GLj~Zw7<2V-4nWFl>Znw#!uDby7dHQT<n2-}GT{#xE3`R3r7zxr8qJsK$H-tb^&JNV3?9|`j~780MDU9BWh>FqG8xgI(k#WL65MBo9yOHsK24=IVXrp-0B^H-N$BiVXuFODU#>hAu@v)iE5_90*VflQ8L};2?a|A*J&0(TT1k5;nT)fSB%OFI#sQQT8Y^!bDK)opdP-Nn6dL@A?4^9$>b*y7k1{$6#C{Gz1bG9v!ES`k>CR@rV)X8j%iDWIq&dEhhG$b?_IpCOOoMcvWcl_KVBA1MZ0ai2PX6*T1{Gg<(=G3o`6gs@_7t})JL5KGx_J{DYV*Y)<zC<^ea1UFi`ILZ%>xxry$zYrpp!H87vwdc`%$!6+M0lQz~yttUV@{%ts6$<U{d#VpBpeOaqo?wMG~3B9$i<+E5Lj0eBy{}WPW6EO?QQznn#rNJEV021s9PXjMeGeAnYA;jqs+H&8ijGGVF3JPNxp&ko!&_QyquXEkF=ye{OL%3#WuAjZlte?m_@2!#h#w5lYDp%W20rE+UN@gk2BC9qT24Cc-RFWo^l*1K)N0DYZhUTXa^-^1-Ht$7F|MLx6Xj?5xQoy3jlzFKYnyVkYpAH9Jc~PB{!3YLDY*RN40xW+l2LHc+aU#Yh?~jX<6(ziMW4)pk5eXhsQRQMO=|fCJBompFQU<w(6EN9_ZUZeYZU$loy+`s7;92Q_1bx8_$$&x8xaa2uz^4(7Z(5Bbv9Qj4!T3JD#;Mspj}E4-edY@+TX>d={6s|;gWjkA#kKPI~Q-xs+b2CVNV*p0DguFzCi>IIK()F<Tag%lf+Nki@a7)XBl6GV}R9;u;W+prrQ6D}0Sr&INl4RZ3l=ZiwA<_5Ef=c1ynnnkc+Zep#-xmSy^Lcr{}uGJhXFB_k3%{APJp?y&d(Gv0<w-n(>C6=og$)cg$BP}XXA@nAo;}cxp5_dsT6UCeLiGXS=uFE!ypq~wE#sDx})4Z8ywL}+gZ1DT#CE7_~4M9Qi%0P@gOJ82GO$PvXwwavAvu&Dbjb`=vx0WaQ4gV!Bv*#|Cg9Ux7q<Onx46Rk)KyrtuT<0I9iN2m_k2A%uloT^_XtjxOeVaGA^Jb+O3BSBCfdep9%A{DbE9|_NG*=NX>5o}Dq-x~7$IgQWaAX8V_-?m0T5r^?kThfxb6}|*m<)uM(%q&UEY{p@{>-mOPe(5OGv4(ib+C8bwwkbXzR3o~6veZ4cH1!3X@ua1nnCOUy{hV{I9m01kE&KU)m}}THQBskj$?FH%llyK&qlS<ouH4l0H<3$bv&cD=pd9Oz}yjt2%oQ0pQ(lra_Ku~m4<8i?8#}yfj`JB=iB6StK8Mn6G%9mt06JQCD6a8BduE7zCu!xR|;_CCW{A1<wG?iYy9|9$6;kxMKOJ>q$vB1?o$THm7oZAV<RlBqt}F*^>xu#lYA<_U{^`9xn>T6Hf2NUr!Fz0?l{=#7BqA*NA&ZUvt-Jg9%9DEmM=CLXr;NxZ~%Q!$TzspJESfYXd%t{VRwQ5c~YsA^@|6W{0Vz?XKV>`nhBj<xGfgY4aW&S3%}65@Nl~nv-5@Wx-4OeZAA6n^%|K$E5lxV&!X@t|HPc?>#p>_wP^Q3P_&BaMM>9rwDO?sfZ{%Qmc86aEv}hmJPTO?J=QGIn8YT8;%%v(PG37sCTqc8o3%zaLCy6q*Ek=ta<jE=WY7DWduU~Ad05IPYU8eygPOM17!ehm%6@1~gD%1$*dkmqT4BJM7Fg)q>X|pDb6ADmDs?B;O$x<JI$h2N66i=#=to?2Ho!Q~(HA@87Q*EzgW^uD_{C?}G`IA6()@_#F`0O}up@JAp!uta1c^p(79bDq;L?AH*wqp|<{@@`k+fr>)_K`M_LYJNH4V`^T^1`kdGcu$EVWu;X%Lpb52|<eJTx3w{p{1!#zOZ4XkR(Yz!GtNy6vIFG8gFx(;$#eZ-q4`<Q>gvDh_R=Avir;&KUDAR2c#WgyA}{qHS9!o<a4vRn+HdrwJWM7)=y*$u-2B<!N__B*`-b#$b7v+`)8TtQe{Ksmp_y-8-k)G*%ska%bqB&wSjaCnjK_+6(R03x}%m><Jd#kp$Ed7A;BXK^qVhge2UjO*3#w)Pa88v(#HUS(Vd>PhDL`lO}gbUj}S^-R6uB6K~;Yrf+#bo+t}N5KdSJ7Lec@f%8^f8HQAITZF`N-($o}HG;LcK)L0iU#eatY-Ca1%AzM|+xE`KwR29cy4O7kM&%EbK%)NTISSnG29)yh+~4d^Gq3D=>GEJZhl+-dfjp{vjdNHbn^n5?fy3!FLg`!NmuO+drH<UUv9z0!BK9u33|&cz&k5Y}y-+Rk=TH{w_>AwlAnw!SL|imqOofA6=q}qokBS92&ZkCcgcRKaL@_)hb#t`Ub{X{h`aN-e!#Ix&;7NQUpi>`G`n(CzqH=B{m8ra(HLR8rsI8Mw?hEG6Xk?(o7f_0{qT=-m)$B5ej5v_U^$TL%gfty<OL}Ih9$j6^b?$xj#*vn?uVhX(z$y%QcPGW`r=X(dthfQ#V#WHAxzBTU49sMzHDaNBj_RQ+b-Zm`otl~REFx-CIvQR#NUn}a@;#32%vHpO;TT1zf~GL!szkeStX@q%)ez}3MVH#5g~ZGwM?sz-4N&?J#2YnhP}Ob<vc5#AZlM1{5FS|-k~+U#_`&Xzj3GN{N;=(8LglZQU6yA|>}bXS1?TG?5F0|+c;K;#c6+OA;Ha~l8BETK{Kev7HZuk;8M0owSQ{eT^ry>r)NeqnIX2F>Nh4)rPKdA3D_yG?T%N#mVaOe$G$Hs1w3DHiqWeoiq+g{i%uyHxrNJG*`@`z<2J>$g-MYBvwq4KP9D>CAp_emTem<gtf$9{naGvH@wJB27z`68?T3<T2iT%*t9-uDhY<I9&%g5!zBfXS;F!H?~Ie#uHvpQgNKNS9Xk3T~bcPemVWEMsJ=7ro&bKE<kdV}GkjO8UL$APY&$@lW(d$N0^I*1V=p0oH*gc0oY%CMWTRS9tBk`reFJuX*vUJ`%4L5tPTXyzp@3FS7pG$m+NyGx@l`+<|~v#eX@dHiB_2|)fwd)1`|ZmHLc$TVZ?Y?dl#*o?|FpI$*aEvOP`{oXn(Jx7Pu)8&g%nqrucb$f18EBKK3s~N>Yll=6vK`R#0nQbc@!s@O<+_X^owUl8@9KD#~CNgkxhmP=~?|8;k#4W8}>0Z2sAKfyHYl6JKf47*2Ji>?-x8(+bO%El56zVRdveilcHl-P!Xp&U_<nvHX!SyY1wiMUOCehal<9OHbzGOsRDZ#_V)GX#{uGXLvQdRcFA&t@&N8HsvW;rGJWfFU6{3JW>dwW*BTT1kjPlN}OHiR#FANz`kW&>>43#U|EGUzx^dxBKbjA(N36hw}vR7MA81rCv!a2X>rFIh@W*A#-pJt*hu$}CdBi(lDnNB4BR_kXF9@jyOHGZ-OMvFn6F&6)(jqR1!dWpnT_iK9${<SrAv{ZP<52q7M?CvZowuYiF|27Pt)d@|-4gvSWYRY?M?TbwA1W>E}9&?i2zR*{siKgkJPVjMMVgNnsBZMiK|>)zAAHE>rs0FH5EjR60RfYxo{V+4Bs=FN=Ll?jH(hpiE^wA%%^QzQl^I{_e_mnO>kbjtHW6d5@c?ODcyskPjEfmydHa{r6kO=$H5I3Ur>uA8vcs@2B^<m?{_A9kSzP>|{WohU2F8a@UrCh#eMS}pR5)56IZJb{=<Hl=}VoPyGhsfyf)eP4y`ESJrK4~P(P8JgQY)=J(Q_IjE^VT)AQ>IPPqf+@5Zn{xZXDF2IHzqd^a9<%4#2L<z@GZ`@>-L{0XHD^7UN&(;0$V#??k&)S!9ZC@+Lc;=&7S}nGaugVWtI38V^BSy9sad=g*hrEqpOxr<v*HrVM+td0=0;|c0fLeq@!<u4r{&>6MUsO+08^crw<R8-=qNhz=7gkgGTp_QUPO9kLNjeai3LEUmiC6N+W3`I;dvwkZkv)fzJCeXMKN3we^4i2ni9y=HC1upl-SU@j*{5>0ji+o^eb%o^Xw-DzE({*Tr#|QmYyOn%BAK}Rl~eei`vIKYNN;v9j~`Gu&2L5RyIrz_afIK?h&&vsHP<hJW;-WxK%AyJhP|%9CXn#aej(CL>`M^L_^1nS?cpfbYh3Uu<jrUNu_XwrPA3J?sApizIEi(p%gBxfs}#c6U2#BU%34WuWOPr!Gz;3f7td4^wsm@qn__;#AVAYks_pajP-tvrv>TDvyFjoP>z4J-CPlh5{Y90cB&uX(g|%j9Uc3sK`i0lV&ZK`jIa6<C_vV6DpVOoyU}HE%6#eKJ29};IJOL;ZR!}B*)Qy)!gQ#TNpz;1hRLoxy@+M&#w?fEi-M|Yl-NcLluLkLspq9W`Ls_;7<!LX>AftL5eNsSqV9;&VWRm9AT@>b>Q~ndX9+rb+|R}NkO0WwQ<jbnhjzXHQ2KJ4L|O`}fDBsIZG{1t4|^V7yqk4UfI=v~BzQuVv+xaR+_&Ly@VOjPmd!%Bw)WhyA}RSQJ8hZ}2n+=0ZVhR5m}AZ)NX>Nq)^bJE?54Gz;aiKY3_r`ow=A&%RVh3(74<Qrh)kiB!Nz>}_fpVZ>BLoN!Z@>?t6@F2yeSeJB&jGznMmw^fft&;6{u8bXvk6z7@`vdrOCf&0K*aUr|>R0y1kH{%z%od)FolC6WTMk`M`?$hx+0Tl@LcD%`zj@zZ;98@DyZnJ7alQYCgIslI@_9v^Bv}c7iAz+R8lnivW}jbjmW;s>&%?Gf3V&#GLS7z7isozRXt?64WCJL{XOQTMs<r$Y?x+a%gN-G-6D<^FlM!PA$5xj*}=XuZbJc^@af0@k4{9_&m(><vB7^LV_5MPjTvm_!#>F^_p>V;bVwh^d%ABRvVE1?}A!RZBhJ1RZdk5ic`ZF?8_-3&YUtCD#OoHFZWGxIEGY@Ayn0<j420UXvCv2SNBYiI%UL<3QFXN=IG}QRWp?vmr@|q&%mkfFB8EO>C;cBY++;pr!O>ecbzvR&NnWQ>|1+eV-K)B6oTAJ($NW3MG|R>!1lm=#?<05NvtIrpCGrx+%u-K*%~~OECc39p5Tfnh|6%7aU+(A5E+Y5EG4pzTrzK&vkPOtbcI4~A}9KI+Tu}48iw^NSeMQ}B1Wx2_8Yz0*s{ir9uaCYs@b?fgGRu-<|QcA$ewC3FSE^|*_<wtB`GB9*oEnxaXzwK02P1E(OR+I67?C$xda4A^J^53!#iWW_c?rTVz=5`o<~Xld{Xf(qn_U+-OTvEf!K+Bm)3SJG+r%JhL>thze&$~-S6BPexOjBZOA{MvA5b=LLhm#4(?qVy%T_LXic|N(ygSZ6c#HO)^=w+;Os$xJ3`<VC_lBK@cGpII`(g62!l=V-(5mmjUczA;%l>QvZN0L2ve*P+p-DneA;&??>nz1zn0H_ecn5MlMPz$Z>Ii2pdlni53f1<x;5SX@T=`~dL%f}L_cU)s=otjviPS;)9A@JJFd=B09|FCD|BIGN25fUTGNFxCOE~8wpqCA(b2n^%TTeewkZFe#EXh3l>erJt9Zjk=Mg4=%YKaGT}8|f<BFYC(dxfDEigaIp}37KUB)?oU;h$_{>soc{jvma19bcdD}|q4b5l+T6ZTKe1zYn<e1^~I(oorjva4*f^P6m37|Ka2pr|v+78E&?AG@7JCXmyfA?gV(>O!H#U*Ch(tA<<4@+d<<b^w=14EWF~|6U*fJ*@d-xK1p0UE;RUuhu~qoa91J>!~KD2{h^tm=Pu|eVNeFx}3x@CUr+QtY2^H7u<#yzm1`8L9|T-i(0%6`{B*xRO#jY|I13EF2-Pzp5JrcNPQ#MO1zh#H5=FxSKb%;OSjnpxjo{^;kXr^n)h4UZmtD}kG~%gUHi0gCa()RV1$*Ywrqp6P+j_n5IRSM?H}wI0}ukK*16`>O@p>Ug_JWeRxI8=U+!EcmeJVw`Q0MaO|whBj0ZUbk`pL$pSAFJF5JiJ@?&`gPI~=AflT$yt2Kei*M$o9cuDHv^U-bJJ7`#osQm3InoM&*J-RUUbv~#*k;ohKD_kVN<zy==hx5e<m*FKRCm$uW<d=%jI7L|{rHN~qo6w51r}t(7^Ci4JYak&#lT5s5jqmnqe}Lxm0Vv*-6z@aMZG@!tcekwIm0@`5-uGn%w3M|-yQD?m0z_$=$>5h}kWbRZSdTfbK|wzKF{&60%&RH5CD@XrgVMY?inRwPVet|`2+Do#yjnkl8zx?)yu6qrny9nyL-+S9LcDC${GwD(vyr1X$=oZC3_tWEPgn8P-5MEoO-aAtvfV;dHHpT|-Iz`To#Q{NH-WiDAgkq*ltMp*`|S5jgmZOCjF&*z7<l%Bs;B8%8tjMQSJqg+9l-0kZV5-ZcM#I+8*gwqX;8_OmdgGz)WGiAkBO`Lc`E~`Vf}><TZCXVnpA#i%A%M+2-+}4*^8t|Fxj9}X+IPzs_~E?ZciZ1Vxev=W1{-`+`r&FoYrhSmOy|k<)%G?nX3>6yS%|_0|0BPFfuCXcunQG>3pAj*$aqQ(vMheSbL`4LB)mU*hvOM{&Q7^5b^S}i{KvrbbM<(@2+WT`&3x#Q>hqc)tXb2^x~*4X<VF2LtfHhzsIF)X23~*V5pd+T9N2{_FAh4ibcE`h3G1ZSh*@C$R7D=?e?J5C*qWN0N7d!Sm=vLDUiC(t}?BCRbO`1B$QRj%t0V}&{8}(ox@AvWhtO2#Z(eJQ?{R#ZSOzsK<DHC5^bcQlSwaqbslbX-TX^nbVF+zlwPFQS?uOmVBGWS)kc3l@fmH1frYM=h9e?V6z(;n;e^Sf#UUwmz(fcNk7ffp`(hA|!WZ#dPy^x{axmq1oD7J}_AV#VV(88}3O44Tm~a`VG}0J1qP4I2bgWoI4bcXIW1(mq8;3Tyu_2m`=x9|_;Nkk0BROZ_0>PT|-7fq3uxZL#d2=}8Ar1YR?7Md<&G@~Hd*gN{8uNfK^f-p<gzaJCd5({8;U~p>;>b}Z(Yp@c0H<=ez5(N6nG0XuQFbR5G2>g2@Lv><TtKw{P`iAfc{PMJPe8Y#W)hr)B&6qExHJ`jHt_?I2I0-37%~#Jo(yZ%Evqk4c0t(kPM98maZvN!Rz<1&ft)yT5J}&UXC(;&(tU`$($fr`Dc8@Z-9E{V;)i9EyT53}o@I$nGQZeg@{4-|2!LMsHA0)_B%g?Dt_apO@e{^UpHp%7;{J?87Nh#43@E0`+i~y$svV{&M_c-|<{D^N4;?lu0`zt%$f<O6w++>N15t2uSe9KunBoQChpZ;9UIJ7}^X9g?e=^6^YXfN_zQK6GNmkNTo<mL)SHfc*(#AUq9F7(mZsEfu0m5kOabgR<b=vh+TQ;?&7*=hfQ>7u#fLvt@UAL|pdUUun_UvT+D%I0h1DEocQ_!0)H((8-UG^75ALKrU<`KfVvG(#miq^$JtyDD94KqMUlwYXQ8KBC?I%WH2gEsE1e(h^p;O1UCWD(O&L%+j;|CMAa*DJ7}k2r?!<BagI6f1R)_miu+ScWu0=Zo#y0{3O!k|=4@|2%c<Ci*3cg0=~En6OJAN|N^mNL$a88x94WNmNZo#oG#pS5@XThTvs)vn9ey;l-N{i8P`L*uCn#DwEo6;y8p>L}+d%Mq(N#>(>}7bj$VaJ0A~t^nrilEI|pYNW0{^sm)nlF&lJ|{lDDIWig<A2=1kGdZ)owE>^3>*IpoXyQ*Z#ZgR7Z3i@m;TQE_MmZ*TuP&jaHN!Wtrl>fT}r*nXxM`Y@F+ZL1zNx}<zwIDTDu?8-`c~&Z29WH|I6h>1Qg-J>>xjNT{z7<(M7Q%~8uj8!gY`spHXle(|&`z2yHgj%6G%)$E+Q8`p71~5a$p$8ur_MI_yJ~2-u5W(C1M69TYbd=yoZl7zJVL_Pj5)gLtr`1H7?A9(TUFNj(tS+sbR3hvBN-;ZFJW;)HY==3$|<<^f>I}!HGHyUCy(9|j93MU3cA$_5t`w1`VD!G@WXglMS7JG$sy@TR|RdV1)nLpQX(k4T0pF9xCf2{|0*cwa^&P5ZJK_828wknUeHbS#UO&rx3kh&_;3PM7h2VqD!lu-cQDrd6xbV7Q|Bq&Jt9T1N}(A7k2a%qJwJR%=2I$#XC{m!$P1Jb-2$+S8Y8uU8$OPRmB=eO(d|2fSQ&PS7q+n3|LTbqf@EWXvwa@m{{rZsoq^b&NQM$`;MiJVZgY-VM(bP>m-~5XK8t%8MOu1({>Rnfbm9Jd&4eGKg1r3s9B5d#pT9gfkbZs!9|A(@P(kB>D?HSfd6-aHTpAF&*3ctj+$o1(lD(!-4qK85DJTfk!3;?-vapsp|Gw(5TF%D8lsOjGLN`y;dC;Zr=#{sL8aB)wn=1iOv5QFBQHdvx)K{?w&9u}do;{mP6~M2_5lT`p^iG6%@i-Ub@$ssEdO=y}Ldj0OyFxMuQMBM;il2MP9i@`x)E*o>+|_muMU!u6A^>NV$=XHHfxsg&=v;MCs{H(V^1^1oN&vVwIws$uh39mGz|&f|bj<pk(gsqf;bmU^XSX}f!WHt87zlR%CE0edb}y;{44t;wUm%0bl95#^9}E?L4B0lLqKIhE17`~ih|K5lUPO4B)uJM$kk)Hb+R#>jk1#LP<Nag;`CjKRR#dO6R?SizB`VuqD5*N_$@FUFVrU-fE5aNN5{X-waEw!{uv_M@ZH0YHB`%7TFE!tz-IyEeWhJxQgmlD07v<x$l$ZmX#h>s-e?Ga3?`fMr<TX)5yUY7R0MP2zf~lJiy?CwprmIQUhr&=r{-LSqsGX?{PfLfOrd^}x&nG8nks*igE5cVOJZTes;Em*+JNWxT3W{GmPR*iy-t$eAkw=}1Y(xkHRtT2)ZPM8ZE@;!jB%>Xuk~_wUV%^j+19UrQPL0r65IekaXY-n0;=<`MtM$uiT-h5dnAlxb;!+NoyEn8BpI+-H5W>EEN+*12P>kIU(131p7i5Tb%P{4v?I-Ox6)lXzUZFcql;p6uvsAOsXFJJHiZg6kFy0dvkUSrG#){KMv|`WEYe97x@6uf11asO-iIF%UPVWW%chsisb0*7rpvHN-sH3bQ*mMdiT(He(hWyO_$+9;d>Z&eUaU#Ael?Be-kQwKHz;w_XNDIS`B<Ew;`<x4?@rz!2&)uO$r`k{?eUh&7m|x09);zPm^nB8&$_}TRU3BK%x;BG6;#q7JKoW@<9oL|COh7~p8I2ooCVZ_%3^-6>&x9e%iPeWpvpbqjtaVt3xE>tkN*mxJ>$7iKlHuk=+S7ZHlD`2^cSq_D(O41{D(;up<SFX`!OCc6go)qRo&SDi=FSmpt7J8baCWB;&qA6xPC@jreRgehvxk9}ILnS4-C=>DY)RehXY7?=lW2}OKsV!Mdrk_?bb(k9Q^3<v?%*srRHXErEr)Za3Rl0Y3A*4y`#;M}w>wpvAv~dY$b`Um1T)QN#V31>37kEIEMv@5W_{5P8pPn7yX3}LuNCIyH!V>Gt)oL)S{EP||LlSFtv7QrSfq!7l)RSUdMiV0Lc6bJw<>)xg<QQEw0BcJe&Q@z4z$&ECdXH8o&Vo0#ncRsOc^B(W0}9WhcQPkYH@kEPoGlc33;hihrjkeLxj}UHRd|j$;O9u^8|#fF~*wDxE(<1N<5U^`*r9&*6jX>&T1N<2Ft9t80FX2eHpA=ipMX$2P%d#JxOV%4uoe@(qYfBmC9cW7@1*vJ`N`FVidm3FR!pzr^6K`W_;=qAdF`B7y&jqJZrBbJe3E$5cp8yO`V4*ZBM|2NL~>99*a9awhkOyN`;5`%6CXKQ5Ni7-SW!=ETb~zbY9vf;_SLEB5`_o7l<L#$d6P|*gDu%790?%(#?3iPnT>~rKJwwJRpyWl@#PFUgZ+YdodbvAkcgF4|8YVd2dSnHiAc}V2~OdPvUKtOjps+pjlh6BC_~^s-`@_ou3zaf{HiWxs%i*ZIw{1H$vhb$%-&)`-M38VRuU>-eyI(t<~q8*sB;&+Lw=Q?^4k~+Io#p9HYZJd{GsbkpmuYOy6wQ46QxVV8FyqG*AzD4**-Ny+2g55&r^2UU*2$9}g&^7$&ooJuaHdy<Y##afAQfo1jUi)CTFtyIa2+HUKB+7sVer($cOpMtbf=`b&$J)f>kB)W|+#-gx&enXsC%cXHcYxUFLXiY&Pu<rxH|c61}A!nRS}LyjJQzx-++GG63#kYVX-6DU&GxiqFAY45md46y%3AC8HSYOkYPaK{p%0|6Vem<0gHj?nHn#|PXzvDNLNry!fLcuN>rOF>2v)q(ZSjB%Zj)I}u6!H*~U3YU)(u5||%vviJ~9}a>v{&DtG$at2Vh@BG0rnP$y=yvX=8G>yMuIG4b70Wb<Ed3m$PnbFYb8k0JNOL%%Pu*lXwcsT|wA`H=->PDDT8!l#X-{t&M=S&p@jue|OL^p^R_*aD1CMOWjJbD8k1fe)3qWXTDyA}VU)5LRipp4-lmn5vF!V{%cx#2A9@1zL2;4tgaMO3K3qQaQuSrP{>*HfBUDfR%J_|3&!vuAVd@4W3hVpAGkO9F~_)LD6+P1jTW^_>T$t-^$LoQDX>C6MI=Y}?2<wSUNQA}ZLWBGlH1O%U#tM2?ywyls2_Dtz!1a?$;^9=FVVu=FdeK;djIEaC50X)AYy+&d5Qz}v+ZIRmX5t@QQKjKL;!Bp$Vo+bU4&E6s7{?){-2#sXgu^uQJN`;smaJ((ngn^*GbK?&=gk0_zs#8QR&>Jx`GGX_NP9m%>7;nK~Len>nb@vflyQ-eDBxEUX&Aj({G5548wn@$%V{vvs_YT9G{-V!6xmFYRfKQ(A0#3^hWD<Z4_%R_PL6J%42f7IQfS}IuQA56>wZvtF-7ZUMW3uxWmx{qQ&(P`MI?>d$Cv-fEAy99OB!YQ6^L{hsD_%NP0!JJf-e0)DZ%_cwz)Gz5*R3d5Ibn=E;xP?jZ(UD=!BtyPbzN?1d8JS=m^AYwFy~<;H{8axa%+i^OkPbNo#efa1ehLw(&Jn9r-U}6HL_TFO<fm$gB^{4Jk)v#I|$QHr$ybwX$Ft~_XRY>lBbC-DoX2Z&8eU@#a_Y6Q2dbnrgMM}af?TjOeg!M#nx%A{ga*_n#05&yjDxIc`A>>uxRJeqUnNYvKU5Y%%iHXPiulv3=hiaM_JOW%xK4ckjt`l17yw${jz?@AR~4>0gjkQI>m&d;DO47RhcSvfML7^VRJ#|{Rv*XT(G^NW7+LQ4Q}Ws5yGpyM31er_4x?GG6F(&jc>au93So@`KQ&eCjEiI`QQNjiHGB&2|ED=*XF>0)mVF12w<zX5MVASlrFFd2Z9B#;?eZai1h-KR>7#C@;n%{pe2`!#{suSf}2g2tCM)4d{z=@X<fK(-TfJ#<ZRvGT_5!8u*{5|f$b>#-Dn^qyTTmhb=o!Zo_kV%Kg=gCK$3+DJGc0K?M#}I^_Z@B@qhV_t#z_C!*fD4F1s{b{JF!ctBl{gno)=XcFq_kcI2bCKEltBOQ`GMV!fX&X*hx6zUyTh;HAA+!wvznV8)XS9TZ{B6Sm4S|D(2_eXb0k_{{Pfd^?tJi~}bue5%`nZQ6J5%iHIfO~_Uq+>08P&|3pHz3K#v#xI!?qb#0u*SEH^dB`?hjtlH@hm13hWS86Y_WF#(RLyG==WC78t;ak^csN=It^`~1eM59#Hg#QdmC79!VMXB3y<6w-YjmM=5AV$zK?!&3yY4xTBBB+ZaHKegBq0fiYz0im=nDa_x?5^fYX}x$?*^T?1m44BG##*);JV6UE4*OSFIccl-`w*26fC39x08((!TXfEw%2dq8_wsarR}i}s^<gj0~Jo;&FUxGap~%s*UL!hkZSSmJ0{Rs(4SnQJj!430sNVj9h2-A1(5~|*BJ_Gb-*s`XfJ1(sEL8GP!tgGXk!b2tQ2M4_2>*@ph*(cG8-*5P$7f?&zal$FTZp<!6CqERLdu&Pd*|h8L~+M+elP}rr~n@&C9M8CzhP7LhdQUL_KmKVP(M>It|!Y&BuV&-Vr9-qX4zN3EWueb?yWXXE&&}QxjF*l814^>bDcS0<Ir1M`&1&y=H9)u>9;!)SoDpMXjik_xu*6RbShl!+M93=!-jnHv4?7k$EZSndPM199i}qGhZQ{XE2U5Q12$xkn4BxGK`l%z$#Um7{;9)jFj<4nU?H_JWQ{23RYFEMq8)mQptMpYOR1O9yxap$yO@|lBX)<!O3ze{66k}+36T3$=)=`GP6-vIFw!a)VwQ(cotdbnv)r8@rn)l&*ZM)C3ZLMr`mT}|H`FvY%_T>t$-)8tFj$Naq1d4P$foB-;ly*H~uH&6~6VbTBG6*&y+`d3knmb5#wROjjxtmi6bi6QUT!THykvz0GOK>fanTGVyoI5HCk-*F@nSX?)4riBJ=S2&R@AMdx%imOGomWZKZx153v)+3?Ag_ph7pdB7?TlZ*dKUJrDL$ahX43N&IXi#rC5*X=UsAqxBHgs8j&;X#hBzz&AY~NXK*s={41nY1V49I94ysHb{|&!gFl@8+9+f*}I4zQQT}ADJm-{_FwVy!E{_vH0V-rRQCHq6>t)Fk*B*`u-o8x=A44<eTbIZ6zZIwiyvj1{n%l_K=bR=h|)aa4(2<5qw~zyU7CaH2^mEf5~iHW-lJ4ygTJRLn*ERQiU|*3ntxOASEf<<Hxo<6ec{Jo5KO%qWv;)|0>tsohq_aUhx-}D!lM_0D%+?_%l@MD@Ds-*6HZmd{b(pH8Yp9orYGytTL!3eFbh0?G=)RRSxj!|f3k26vJQKx#H~=2>$8il$VM9%yi;Jsg9`k{qy#Cu2^lsGG_?d$h{Ak!x_C00AkN{G=L`H`BDIl7maY#rI;5&kC{nsU72^VK3{hbSJh7T+GjHKGHy<?H6^?q;r6w4wvrQi0G3C=ZgX+)B)Ww2og<$m&5F4tsQ5>N|EB71n`M@qLVAC90yH01W9!+EO5)(|H>EP`{9C<qCF*(M#NW<PLW54mKJg?lvlm%h)ZbdJ#dMw>c^vEEHlsTBwR}0G;RV#u)Ma4h6ER_CyW{8!pF8d2mHq;yD^0<qk-SJCcvz)BiAsRL?4(=hBL92B^kSKiTVb%l~7GRVK@4<){<*~yayQ1)`Y_^5M2SGxX-R7}zRI0LQ(WnjV2ap-C(pv{oE}}DdaTx2xc%)(uQ6luwKk~iJMAD<luUVr?C|`32${@xdhCHBK8ZjD-m8W*=My1FjNcN#WH!9n^FIR3G$kfIn2x3t@^q8pqjp1#FaK|Q|Huq2CW|b;DyKe#s-;@S`DYbfdUfzJ;p8W^ANU6X%|4f=gF7tmNv9)|pUA+puAn-raAn>B;h1nt|@E?JhLX+(iL`qhB<Nof<gDcAdvE*|}Ego*rx7g~*7akq_QjRuXN9j&WRv=#U>1<AdEmc@n>Rt>dS>ZnDE>svp`Ed&PzpeiZT#S1XMp;BIVn{fAUci9$1fo`U1$7n;*7i4UO0h^ttl6dD`QRdMTeD8)t|N(!4JYa2*aVMq*vdmAOB-;l^+p|I$~+{rB=%MI0EiGI=|pUc#hnvI&@_VHDJs20ba7kqBx23_5fHvmYJR~r|8Hq?9ft|X#=symR^VxPBweVJ&jIgJz$MFrnDB$uILN#;qM|6d&PC5hRc{0O+NrlsK+)H&PP+lXy{H~%k2k#<n~)^?>+bE0VfZdUr{yh3h^1GwCm7MS?AvRCWe}J5s76+teEu9<&YMR`5p@~KF$AV7cRgs9HL^Qb#Vwt)IBW~2giX{n|GTdko!wH8XpS;lV`L!(=S!#!Y{^$Y;B#*gz}iQd%3O3=qpH@_qkIscy`{J$kis<IB;u`NvGGAW=EBE!iS}eL9-jyaqkz-VuicOflD{neuHbWBvtedRejMSYDhrRFlpq&&*)n}DOrp|7;%m-Y4bjVh<bbAl83{fWBdjv35ep;p;z?LL(XxjtK|rms=jX|Ruu)4QK#O)RBca|XaQL8&N06i5Gn5o4`3hP&GAiQBn^m-%OJ-9*^R*(d=2+G;p$Gf3E|6ZUt%B~*dDr92h;NZODKagJN4Yd_HyBw6I@itsFGG&+WWSlz&WriL6RO*snpacy^y5>^<tuF0R#vc^b6UWKX-Za&`?rr}mt*@jwliH5DnpD|by(RcHq(G>{tye6u%tqej@m@^y-ISWRc*v&t9~QnOBKr~$a8Gisdo%Q*lZ|u@ug+p_YhU|BCLh!QZ@Mc4F?A7w7J6?S>h~;o^z&?AzYuk?XwV&<DwS5IYM3P{OQXPLz1DO8I3Yu+TG2;MmY74BeGn$7-(DQ{NZ;=hSGe>cS<LP0LaJQ+?PNoejS4QTzB5fN}$-pdbG@Ujlpjk_CVAl=xOInWSr>4!XjP)LrDJkp6c8!a8ZteDvDPKiQ5)KM=D3^8Bq39SM`u-Men|aam)e<ykqR4+_$H?8ivfs0VZlZD<b9JwME%bhgVosA)j^r^Dm9Fks>RYf<6E*B)I0!N!?fMlwB&=z%Qz>#I_=-3vR6k9UQvT0ke6v6{xoFpX7JA)1!uiuoOKG-Ogy(3C*J=S8OUO+_FX$LP1iD2(1^8{!p-5a=yJxX_v7$6dRXk{2G;oz0|RA)EigAlHD(c2o%v_X7`F&@|NS*n{=z9I$pBjOcN8ujUFuM&+wJMlCUj91jBuSU<}bMih|!OVu=A$E#PLEA<V=Z`q|mKOZEGseYvSz=nrVArIUMogg1}F+CFeLZM90%z%;yknsG+=i58}cLw*W62@^1E)!cDQ0i1Vw`G%qE3s+^%Frr!UDAodZAsE3rm0<tnAIckJnz48k^pQ(_0igy3+l9Fpz9wcrD58<)eQJn;<VBgeR9J$pK%4}5m6e&m%bjlVIw_DgV%U^2vmg5GWB?=4mtpAc)v#=o1`&(eS*^lVT1jZgrzjn7Qa1-sEOe2@u#Y`i8V;Dt%+MW<#M}>;vU|TO0*~gf_K5&rYAG2L4~;6QT|~`XL*%{g9Xyq9BBlo0PA-T9m}VmaWB??621C1EKXGEg=OTKZn){!dS_;&;+sQK~=F`7pA@9V5*}9~jbdZZ`?!u{5zKtonxJmQk0gLnQRG?yF+7R#9%_4Z#HmDAM#C0$sffzUBIEZFIz}TG{TU0K>qL%R4kMpu`d&zLqC~;fJ{b4YuH2@dL{8x;+<Q%#@`9h{EhH9ivukvZ9Pjsa-Z^z{0QM$PJqneFUSBS;9_SQjXo&>p3wdJGr!hrzv9Bo@&Go$%ZHqj)GUL<n_E4e$lWl_1`8Jb7>wEpz{Wev%go^*F*oFoL=+R?9_d8SrImtoJm!JL}3EpN<tNGiu+`Yly)*fmkGnV`MCUa+*8a5Gs_Me8g3mlPD`Y&a8>R6#CwC>BzY8L{`}H9U?Jf`;*zmdh1cd}KOHPai>a7*XL`Zi>rw-Z$YC!CR+=khbfbaoz83eh`52#`k`*5xwpNcA-K2TM2CP7J$6Rmvo~Ol|!rZ(Mf=faQ~?JA_uw)VxT&#UF3iis|vC*Rzg0QrZ}YX=R)k|1?}0t3rmxVvz7*;n;9BI1bN1C9XJ6I5nv8OSsw{Ki-fFr{vbt_><h43bCtrwr+w)Ga*~kZp|@*UaajU?Qyf5`UGe+X5vvtz7b%2I(h8o;Wf@l6&+l0wmrepLm~&k?uW~r?Jw&EDdHz3>ouPF**U!g)-z12;{@sbBgO8-~cxR*p^YbTp+uI9Ln^s!lIQ}iKoHWgSjgOEZLp4Iseq)lT_Hb(bcaZsp2}~RgMaxj&#zbF-!G3~vbLg5}zcM<8Yl>iT*33XTb#3AS#UQ%n$cGZdhS>Ot8e@;nx<ma8-nQ@-6awZB@0WSKfGP1M^o-n@$R_7rF0G?!6B0KgDq)&1a!2n=0^HCH#+r&Zu-2B1GuAX3B8ksZEzGkl)9SHewGP!ptr#tEE{!dX)UyQ41<||yPjo@ETY%>cF4-Erj)zRr-;BCjY#G`pK@ln|ke7k4nNeL^cndVL{<Mmt$i*|ggw=cm<+dUy1dK$|>w;Hp5jWx@hyV$#dIaT_o+NY|(=TiUYN9ed7RPF(STvA+P%@xq-N0}7dioc~l7bQ=#$)eP*Z$$M+e`b8rD8!?E3O*d5JZeD+?lxV@KSudTJOHk9UDROM{46U7|5HfCQuPe0>Es)mZYaZO@K#aT$ge6hG(<ghs2w^j0~d3=mq_2NEY+M2^g0KI8vC1Rl<v48QV=R$>VDCqe2^(!G}PQe%U3N#V!OvLHI{N>RV+C<VIXXs0=O2rHzumZeV#vnA4ONd&(9j5p<B46EvKNgBf_#gymnA<Jq9gNb~v8URdIOfh2Snm{(g$>=BF{&n}tFUiTeMxDp;|007?FQC!EqD^8Frv9t95PIl>s@^){vkk<+USDis<Z-p#c;(RpKb-T<;S^#3|8;GQc5REM{i}jZ8z}V+{Hpm!bE)W5W0ceUkyW1;u95HYjLya{|JLosawG_XuoNK{(z(K~+^u#OM-3BrFFH8?A8!Z*IB7V3Vkg1=a46Xq08ELgUjQXAt|MlKoaBif20eV^<6VFFlX^Hw!No{7+r6@83hy{Q*5}1*POetDsTXoD-jbR=9^f43!!<%?65?OA)Ay1m3&C#jxsc@Szc~esGXhpPl3{=Z-D84?Ut(wv2GsFRrGl7Uk74ib5YoHkxdE3Hl#{F?3jeshR+`5jJ9QL2*$Ur5Onog<_iDJy`GO~^jR1;NMv)U!lR5I<bd)W4A%q!e%dims+8N_mw-ago)%Z{=)@`~Z$JA_ba!kc)n0tO~-!j~6TUp}CkfLZ$#5>SrU%5cnru0><z`RCq;6))*gnWO04zt2rmB}6<zIe=N)KOCB@|EcUO4$N}yR}TM(jc|?Aj9%PUf@vqbJ`E--A_zRfmAS0|fXR!3m!lU-9|tJ`T!M~`z4|UPnRR|>Q%9T(I#w}xG5-+h3&$XXqDg5048kPVU8u3iI}@Nb+Y9GvE&y`Px<tQ%ct%wqubUF`s>WVOSWFglyGl*bc;0T}{gs|d4VhL&Ig6lcu&CmRNDA7hZ_bM|)v!uU3+0ye1h%bZz)lg1GZ5vd!EmlMIxe|<%da|5@ULjZ=hcXj3&DwO0rF?G)F=j^gRJiF$EmW`I9e%ObP3w!xe4dAOWce@{GgKlRQ@0a`@#P$C^REVc~M2^J5u<|{*vN+lGjiX_K3E>3=8%zlaqa;FGRfj56<;VUqo7N*EP^aRkI$pN$YK$vxI2@Z*V*$W$|1GQ0dk3+!1;5D7me!8AwB%__*ME;xi5=SmV<|0%7Op<pVpRF(>vIzQpG-vT1)vNO-roe-Ml^Ko6k%izR!xdvB_oQ<e|A0#MsCZ~zI!kX{(8wp5`OTXI{3Q*=vyBEeJXPIs@RPA8P!wJRtdBR5YkR7*V7-mseH^^#KbEpoA{>&lbQWmINISXj}v($ep7mM<SoL5M)|a!-HcI=${fP1duluvWpUA@$FG3YE%14pPLsPZ8~;E0LS#{lWvU$j<XC$Vm_EEbNR&+E!QnPOVDtHWD~n(fvn!8WM!^Q_qZQu0G9yPB^Yp(dn7ZoGD|qNbPvT5VXmx&!~3fFTRgi4Ddoz_KYV#@xEdp`(({MJ&?lGz*qG_-zGz^Q~L1iq4OYb>ljk9IkCmjTa9Q-I6j0!8F>6hZfB~BtG32!RGGumo>p_xt!3k=lzR&){8OFk|FCCrdS3A=2hu})T!O{ge}9pKC}MV6@Ne`H-XaM>nlmFcN!WSr+<ae+aPTu_K_>rQdwHefZi<|z^5sGc)2qqFE+T2EuP3D~DCZrH(WwYKN(~zorr$YgfSg1Rme@1`UybHEx`9v3m4_yy2N6wjmPOK2KdP}VkgMrwz45*U@=YO3<dL=+F%En<VtQ!aY?~0_zz`!`*uIpm#jnItk;Zsj#f{G)>?vTnD*>zu{PBihqShROJRU@GSWw_@l~Ex~>O8Z0XoXlcl;EaiG|{E@00z5E6+-lChcs0)0fw}3f_sL?|6-n?y()R;^0UA>BqS)HF&s~uDL^-h>9TNfew}WQvJ9cWCq+{;CBhF(MrF9BD=HKdYP3|{5$!<iM*PrQwPFj*FXgX*n7a=2vtkn(Nzn!k#lau7A|s9HhV35|I6`HT4mk1~Zbgt-WQ{G*`{OqSbl~bnG=%c~<L(aGlhwxB0uG%m%cL^;Z^NVNDQ8J2IXo7^HV#Y$_)Ts4z$9S)--+)2i2RfUuzL6%kp5<}c8fc6ivI_CyWl;yXwg_`Fvhd`Jp+^gx;~zG-aHNFq;dDHx>5p~WaFs`zdo<bn6peR)oS3SRMQoT#tr>_SCP%v(14?1_*buyc}G|z%g1kR0IkMv0e*n&^q@@5s58fF)y-9M@#;&`QsziK_b)67KJ*btvkO7A#po@mND;Zo^hy>(QGo&yLGPOzZ&l((7T$-3ONf$#3Giy{eH(-WMH$TKC^?<7pbqYSTo73Gi^%S6y75;ClTgB@sT0)emv>N~6MMD{>neVSB*#p9`5y3*muY^ky@I8&JcDm_zY{x$K0n>2$y-j>vJVrkGy|-@5cRd*DXD@3E7RYR%p9n%lRe11GI0w;-#39akXO5`B#q)z(2A$f_;#}4_FTHq5ncFyPq}#cA?(&)9KZtV?E+2s82tN3*XIIg)Hw@Mp=@|{O26Cp;3FaBCcSQ$Px3^a#Xbgn8vA_zpl6j1e)=31H-3~lC0@qJrP?SoQG++eVllp#7lcUGwHy1yM*7#LS0^H`L`z`pRo5E%CQCNHGa0A7%I4U-Tub08LktJqBC8NHAMFs8g6&EGsEywyXm^>~G#GqM`>kTT$PM{Ru=$1M)c<%oI{_q+N2}UH*n+eZE<7mX8G<L6s319`7H6^@!8p{bJIJaC|0KfvNuzxIyH4`*|GeBrM<xwnYp}tsST!3q@#54<zZJn)xO3amjt)-Cj7XpaCZhv>hr@t3&HrL)bWEzX1RN`osL697)U!cCdkx|Wrx6Os>fEcd4e4E&r$DP5%*o!9EQ=2Dp$R8atl8~|DvhR*>}PL$A}@8{oG8`bLfQ6!uIU1aW2jB?Hpn10?>Zh}a0Olb?~bA<$%XZ>UJ8Q|b^rT_2$XfE_j^agWQmN(u>eFuXT-S`!5PuPNw<w?(gKFpGKTQSx8Uxm#?v^^;chT4weDr#NY#VTnfWUDe-Hx~MbKxsuY+r&_6%vRs3dJt@&Gi1Jqu7>>$HLDU=qggq&{AOH;N!vwb?0f{ZlD^BpaoGU-A3Cj!~*?EVVa6l_3V7YN3TN=eGlSXLsAq<q>Gk+aL<cU^uh)4r}CPs$9?0M8d`l(w9gwD<p|DvDB9lKvRMPA(z}MnEA?*6L7>thd1G72=b1e$Z1VE6)8-zqU{01+v_a4&{(rxr-WYv0F>@JdFA&d?c5NwxlYC*yjOD^RS95^$CsVcGry6Bb<)AGotg!)I5H=)UD&k4)ZC~K#$t6e`oQLQfDb0ULb#mQ_wb;=7-S-#C8G>5ImxrCqVI~bD-V!W)LJd#`P{(mKo6Cz5y@OtoUFclkkPa#202L5qJt=C@HS2Odxi`3wvHpfT~K!-BpED8awy29W*4B}A$*SuH82QS+-O_;oGtxAES_kR0P+Ov!4oc0ckkCoX~?WKV>3^7G!vz~a%f<Ehl@!}T%2ZU=e3rcl2m}3YJSD-A|{l>Mswpl=XZKL>SyCtdZ*XOh9^#(AhVIPW&z^wHT0_#f9C=Kvl*(#FYx&Q-89m*MrY}TC}BmTPDWyn0I&W3%}Vl%n|L5RB@~3tb`1e=nH%a}=qxSp-_JC&T^Md`-%BaX?k_7*-GWD-K@63$0x`1Orb9`!$aQzx1Lk4~3sBLm{}1vhnI?fDC;GyVO&}CAbu34qGYsFgZG($G&3R!AQ;%F8h7e$cVBX@o*+3t~<UX)8jL<hVU$qWjzJ`##t)xl@#kgU(9OXC`+@Kx*7^K_H8sXx^gg_9N5-=l^5zbWH$B)u3wfR0-!Ibk^$~@aMHSzKTZg_imE8};Zs^Mqho6u1F$>w05HFACs)HU>=N|_ADM<5CYKp?Zj=7V6zL^DcFg4Vj;i%+o519RsB9qCNL#kCew-{sltLZ&FRN!g)b#{S#sUe8PL8*Nl>78cZ1S~m+&n@QxR7?eXsPH_9pe{wr8^GWdijkcW|Z5t9w7<WdLScJ;3T{297XcF*aqZV?piTiSjGIKg>4Yj6XibWBoT|%1m7_w^yKhvr^^NehDsmUR?!NX7PArjAi;)@nZxFTJ0P@5Y8Zpo+E{SPYQE(Q%u!Wb{OF^Oah?!_mI+*hCSmR%SJg27ksr%D>ZwpEXcd#^GVVe_>L_IitBx>O7*o6z-v*4irrD#4vp@kGVx*=9z0HU=GQM7;lJ^-$&gXAHFAd>P;bN`w1>{G!>KH1n70eBsP&k5Mqz<(i3M9|@WI&==8I<e@cZ7!~)@VMdtl!wi-B9hU@1(HDWv7lDeLBBdpg8>)*`LDDg`;)g0&3ZG{*CgQMQB8;fCFeoLc+#@4AW>AM|X0CxJp`}-fXU2-Gzi))>f1pufo{ATrkA@B-xZ!*vg`}C7Aw-c2wSjKNZgEFEHFf9^)qNmhZhv#^X<;mGb-&P#=@fObbpY(lAgtUTu?1J1I~A(FGtUwL`GGxj_7r|)k{&GcC}OX4xa*G={vgG$6Dv{%-8W|l>HS2aac6;esgCibW60D<NlH-u047B9<Kha5(3DgxWGY%~fiSM?Wl@i_@rf4~x#ahwk@hmbxq}+K{AOp$rz$0j2Qv8gX{b^41~*InjDwq<mw`I!9++x3^3u}Oz9k}4u9?Ao<NKy)V91$G0O@>xi_h1~zMrD9@ADl`<<{&)bf<}62o%_9S~h72MKnj!q<zedJSb02bhdgIu1>PWgj>CnkB}!UFkt;N@ulDx<4`iG+eJD9X=+VgodkmRbQ#~r)dFvyEY5w(5w6JKX8AKnyoK&suOJt7f!P)u7n;FcPLYR*z@>B6p;x;KVTOO*D^8B1MlqY9kyJR}V-MGkJp~)2&xC-vyn}6x2Tj=*ay+C37LPp<bboZDgamEL-+EbBcN%u`(va)dX?=lf`|WV6yqzZjZ6~&D(Fa3t6yAfdR?q~YevoD7E(3l!r-aK4H${i-N78FCey5R=X*~mc#Z420=tm2Sy&!T)?vYJvsc2#AaHT9hDs93GlgOFxk_LHM%O=<79*;s%s9Ba<z+5;WzJ~j=E_6?!pbQXEJX&Z05mx}NZN<L5^0I$|HgaV$kri(nC)x^c_a>whgR>3&)9cY#Yy(p^iJp=f+xiM9DI-u{JglI2q#G)*e^+vrqRrPfA}TJI83$$IiWDnqOtjV3)c8T}Z5xn_Zfr^dexI|WpPXJZm)ObqF43aI2J+4)C8TPGKU4xA73jLjtlB#FP#6K?&UQ~^sywycH4odx&!1dK?sg|@GdCKP=hjmV_QrqIwdMcL21Qz0IQm=(-C;5V`Zh*=697oa9|tU~r8VE!aGWmE&!N&eOI*nw8_yBS28Z?vTzpkVDR~Y{Q!u!xF|rR5A-(AaR_M8)Cu)P;urTwbN)KTg2o?RG?OAc0ElVdT$+U}6-~QzWRpKKkpQYV@%L)XQLInHrl6*owaj9Oo6gJl1r%rKQzkfC&mq(O%peKw<hF}njlxK4YdeW2ANdFjPC?zSD7Z)My{Ts&OOj%@g@E(Z@Ul0mV7(&GNYI~R^mmrUWDL)nb>PJ>1{jf)LJJ`f2Sf+Wie29hif;cBzlmj3V7ZU)DgPPIx0v+5q;Nr$xT=DztIM+0&gZ)m}1-rjm#(fRCkhT&ELC^FM<01>2mo<Cs5VdRt#o){sid#&=d%3_>N=|%=_)%)cJ*Ej`Z&w7&1UP^XmAZ~_*!7ptgRqqV+Uc|Z$^s<AeE7t-6r$MD2RUX|gryr9voq_#=iNTc;%!&cyScDHfjonOJ4I=+3<ZG3^OQ;+kbG%2qlyC-Zb@j`{u>x8$skZ7lxB(%faePtr0Fm@ynjS-o4pYI)QAZW8X@3FD*yatHnc*FwL}tUeetij_c>uM2xze6eC?vuc;H>+w45SzHc6zYJP?t>WQxd6!CE6b{c*whHgEA~ZF7j%{%lZitl}0`_OY9@sn!SzaE`@WgHw!!{*Ivea4Qmat)9+$JnB%CoQjy)`fT4m9zbt2?c@y%f#&k)NDO^f-#9*-ho&5~oL-SYE#PYqs$P9R#LxFQ6jpCg>OEAu5*P5`MP?>1GdKqCRDCJuT$$VjHrxH<eiGUV$sz~rMa-Mz5wLgrV>EOOF+YynIcc^8Dc}Tr4$m+#>nnQsZP&h2#zgNuO|Ir|;N6rA7f{O?>q0I_kUFZ4D+H^okeDN*!;wL?cvKN#F6RCjWyJf_PdiVV?346PO`-xO%Y_w!GNO>le1{69S@}bIB0}&-hl%DTxW0yiAH<mF!7%Y4CRBvE!t4lZR^a)Heky0`uFEEhClxWiw7&GKv;+inlPi%|G4Zh>Pt4R@;C(6i^}qdcfVPCA?d3NvUz#;F%*F0Oh&{si^-obm25zo0f&p?#-s8aq;0^U&bn=;1aDS8`9_?z6#GH!kC5v3C&;fZrj0bsO@J`!QB;tSi#J@#xeVnvNwF~2a#KZ7p>!@ARVZ@^U$O{X1+W1<|$k&qV|95tAF6*y1HgJA3oja0Klhv1*{2NUFvZ@&$<D%mse)Y5<Qln;J9<Cb{Ql2KLLMKJMYCz&3o^I^itXBjyZoRGl!fW^)8yiLuhDe@<jH(64+NF$Um%nZg5_SQv9mwN)<`5#L(49-&jES%uwE_6xi0&)Ri{_lWPgFQFp9Ot#_cQ~9k=Ob1Fs8w981gbFw&fD!0J~Sl3!>uhFLu8A;16?SYeS(40O;&Y{sjHHM{Yu!$<PE8^8BMH9~Vz{Zh@AfS=T@qFR)e3O{i@;0R9~XufW3{#%MAn7Y#g<c5EX&++(jc1MVr|gkmrfDZ`jF8(?xN=}SeSXOWs&*nDd^m7sQE+~y>w9ZFfZ<4fy7ALK&^LlfO09<`Va!b*y%*>i?Ai+naogTM!=8l`2<-1VYzIx9yL8?mb}HSd60FtHzK4*q*gE>)jT#zhWtBgEb_$H=`kHUk`DPHv1z2(GR2ANc~hxQ~zDl*|O>l8+ExrVqh={mH`3%BUxsfMH>*O<L}(X7Dafdb<o;Xlf}C7ETG$8eSU!Qa0nmn<0)zgd^Y)N64bY;v%K~;+s&{W$AAt^yH7&D8do+52L^%)S=QuNV2sMKy;JLq63yg7YDNe*L6+E*?{K~EoaA&@nHK;p23eA0>ws=Knqb2Z;3J^F!2@64$%1!lH3C*=ug#qCcXl|DZNeIwWD=wVMH?`{X1F-T;>A%l{K4q&NXD~)rGUC{DQb0BKqDTsEji#5@O^3dOEMeR%5d7JHR|Kb^y|ckM7Oa-_$;|78K(!-QOX8=z;|#4Wc6CZA=IXn<?c(BW&9uht~>{MV%xM9P>O3%mc8lc%J7M7DgV7HvfG-mSrE*4)h13Jh{#KTWxYR<6hHFn86<D*wB5J<{tyJuZreJ{XFe-*Lx7<Ibp@7X|clb&u*3&eq?5Kv+zcBx*R&}+}3e_?qcBO)XXa0t7z%aFOD(V$6kDs3H4wo#r78%XmO>GVXOk8IJ%$(N!FOMoQc$a*wGU3c9_>vL>;bpv*8-Xh9hGXzg}z@PB?T`mboeGl-o%E7-xkp%GwNUOc@{%gG}2JH^Cj0pw^SFaT;*vDOBTV(}{P%;Y@xI7QiX@=?iwJE1e-}{_uO(_dwU_L$78{A)ajOuD<idvP`=lGUFkxnMmvzYcj6;&HT&XzAF9Ri)Sgnl(fjO`e!5pV|l<n>&s|RypA4NlWlPFaUyAWd8&k>1NNDX>R`ON266pMqJvgQ-|orK8Jo#s##Zvx=r6R1A>=WUI4t-RYu&>Cut$)nHP(V;<%kSMM?dRA`t_3UnoRyBeL)k|<|W4bU_FxMewLFMR%a}_i}NQ%=x$R$6q>;l!55%lc7NmQar!4n<~^%FZ!0YF|L6Nu_yP<-eUkdFSE!~23JFINYEz7=G;R||xOFa7C3~S@=pk|_Z?Pd+zj&(V<5(e_6GC96$Dgbd8&t9X)lHuKNG3ThA}bj{rA}4$i`+36^DtBHC?#?X&!@^o1*Y|FJiWG>U#9S+vK{VpMIY*>NsBEkg0Z>WSYMPf<uqE?^$Ixt?NUq2xs(hN|FDPA5@noAxo}XXm|oh1PG@&bLJAuc)24y(Pvv8ABLg43T<Nem`#`+lh|=%jB9UDt!o`!!J~F3NRqNv1Ga|+u?OnqiNCq@StPegYedK4LtJ^*D7a8#*qjhGYn(Zvx0v9$;48YBMMHr%qg{HF*>lJ74xbDb<d7;1>I}qdPeHw2f*=LMkX-XsM9oTb`egXtzMCSoX$rO<k!C|Nqp3j30Hkveut%1x;SOCUU&=?EY1Y9oPf-FguO`}DfodE3W!M#xU%eY-xm<cTHQG|1fgu*kTz_Cki7=wmYGmbfP^b59&Slzt9-_$>(6a^=3&^66+CgF4J5BQ5VRF)(rRS*O;n#ld>8d_o$1WfQ&I#4kUx0I#zu%_`+2(4zL5%*h2AoPL1qf6<4t|0ufBAOxtJP?=?#*hvC%%VFN0R%Ua3I?PJEc;b61F|k1&?RAZ(RlrUcZ+$5L)^+-HCCjulG+LSUxDy4z2$H@iIGlUs<`j?80H*Okvzcq(uiYET0&FNKeqOOR@5qiZApAEkU}eowSEAcOeY8e=2em#HC{?j2NK|G^^zALpH-Mf6U%atSJV)(NT_YgUZYr*AyY8YZ3Xx18-LGL+9eX`(fZ(b=%1Ezn<P4bI+cS&HOz|UGT0Q#4A%ksDVLL^CZG;QIZ8$X<7S7qaq){3-)FDlV-9K3_mRKHj@Qx#&9U`a!mzn5v~Jrz+A^3IoZ@#5-4+;5wayN#ZH`}BgGhR}iooY7yZ}E+kOImMIK&K5pB`(e5RZ9vaG_J;x_8`fE{<7BUR4LZS@tN`1QyExtSOSYcZUanN||_QPFzS9P@>vhb#?B@-%nbYzx`G;ZAS@gEQ)`_7pjIrIEoppplURE4GYMsgP+{X-KUOkTkNx4IT%^c3`-%zIb3r?s+IU5S<DbfhE^A|H!Fp>3cd&iMFk>jfTerxf^p1=;fEQUU)AQrTLg(V#kZ4($kN73RxRhLjr+-Zs;WtW^J7zxL5ShVTXArf_XB`_u(*2npd^TIVTDYRFftKSG=)7R<c|IqrV52GAE364i)LlgZ?t@p88;;Y=KhoabdLhK4@ZS~iy@E&N5jen1C_s%sD9+APS*(Y@RO<zV$B*V2{qXFTD21)LNtJd@o|dymPi!wuK@bQgdiu9hiGug3BNSTiQb1fLE&t!6N5fbi9}}J1j>2cO%O*zww7$DOa?S38IdBQ%v?n>^S3&e7x)%hCm0tp!uOpl8U9NV9Q*Ito|Os>y~nzlnl3?pPT98fA<>W=3>ln-l=97~u&yV9EUo}}ai%RdNXeMp%#?V9iD$&0TXBq-ba{j<h3Q<oz%m^y<uZ44=o28^qhE^Uofx;{BOd!O0y>OEINVAh5Y3~9-7JVH?92j?9-sB@UCT%<_kukdA&{Tb`ryhYk<b<(kULnaF`p{qA#i1uMk15h+=lQqyR$}vw;HjeVomCS^p$o7f*}q$Yr%qSgO(TC5f{i46e?xqANe1!$O-;t`z29*_LlNP%Z!}bNg?jK)7pJKPLL!;!ivF)wq@B&FOi^#+foUW{aL(3j+O}lRRjP~BMum~69Mt#qtdEyqc)FwIQne-A_VjXOCyTvbVzF>uqka`H>dK2fa9!PlzEbD=Roj4L&>c$<y0%hQ{N3K#0_`67CgTuTr}bjV&{q)hsocS;Yv6yBP9=m^qU0r&Pegy6g!x3=)SHgo3fZVpnv%=HdY4+g@QUIN(XhoG#<@4j$x+(Xpr!FYUPm<e+o<esFZvxwdF=N(2&vfQvrr1#iDXbK$s|SSlk&8h$HF4A~BX)%`O4)#-OhPXF(f`C-&%}dljn?by?SpRbXMXa|{BXR5H&!11`Lt*~RC$TIq+m;X}*qbEe!3PDH^jhfJX|1bW-mB~))oEKuQ8vYp}#p`@Ve5zm6AegV~%1H<5RBNLHs1k1vZ3N(+$BGN<2)z79Pef%+sN4v3zoB28yQD{}L>AgBOaa#zvwY>D*L>5|#wM5fL)l^LUQv&ZxGD$@3-7pgYL6sn_*T}EG{wHlY$GwiJ@h6D5Zgms(aS_Dhxv@cE^g%UZY7FfIBpXWrw3pHAMctqx8}91rKSt(Y4PkS!z}W4)4D$Xw>U3squ%mFZ1@4&?A&$0*4VeR1#R)iFM=FDS(EWpc2!R`Vwh8-1gHDVo=`0fu9`uQY<<OE1!1t{%l&UiW8xz_-7K(ZYDVpoJ{f%}RtpjfQ<?tc0`AYszh?MC$2vh^K3kEqk4CKF7XcP5Ssa8$m-?@1KxQ+0pqzf<YmruFZ@2m50U=gEy%z3`y`vC}j3qFa%qL1ukK`E)_*JG0SSThW=@s#BFZ6KB~uG)if8Y$g7&|M)bUxP!;R_QHCc}-&ev~5l%DO+-J(IuFtB{ly37XBK^yTAU~-90&8zuV@KMI@O0RIG>j-kyCL(8|0~%>H)^L>XGJy)gh(G3`YI<@f($nhQ~Bk?P$D{&ECV;Ew`d*DKB)9qKE`Ukh6=iK-}qfc=qfD``rxLr^3=;oSz;v>=?$Gjb^&+=FZ*{Wp%lWnJTV2+sN4U4;Ar@k6Jba>WVi9M3k+nnD^g7VhE1{RI-k1CgENXN=q5Tx_IW{AoHFe+Mlgw4}_+RA$`;hDuB*+eev>x1D@(m^}uLINsCXa|ce-fDkNM<`ytquwJHpP=7OisK3uy<Zyd|tjm(lx7_JtEsujFl-C8Za7sWD{O#~T%?bA1g`q;kQa*n_!@XdcE$0x*<adsA*CBut37cr@sp8Q^6ISH<w2?8E5QNcq<-~#lHcgPgR3O!v=hudCBABQCEr-aBgF%Vx)Jz8q(29u(uaqbaRl~L@pJnx6>{P`}LW+a0GHG6Ghs1RFx4c0chB>VgtVGPv0%rw94eM&gO43(EsVubc;~<#~<-Ih3f9JWoCzD#ypO0^3Qt}jQ+>*(hH0JXAHO8%DhoBqBPT_or-tMHppZ9CK;Bw3-p4J3{*!81)D>F*{;(I(_Vd4rBNvE@tczLt=ObOjXqV2p$Vvy>l%tQvgxq(JEb_OI-$RT_NScT3z-|XYIm(Xx+3CH@yLkU;OTx|jHTpv2~HGtb~B3+Og@z^Y@RhmK)E#zA=s)Euq*p0nk{!2*a|D!3N@D_7Xuz?Tn^9qL}QK}MLK21kiFJn!zWKuOG07`?W4uNbWc!lTaT=qJTFZ^@nZfX`hdEI*+;pcGDd_QrzxIjFCD#@v~Ye~7UXW{ise5II{a`#r$4}X=M@VvSm{F*19J6Usu1^Z2%D}mjUh$m_(nNOWn&#JZWvDbNGopUug*2i_SJRdsT4-&D{?RvGS!O?dup&WAd(N^^e*91Xbu3^dk^|xs>{TA!^-eLMC#Mfq+ucQ7U{q-xN*(Vw>qDLbnAS1DwTL*#INlo79sY}PCgZWaw{mNhD)r2tIaRD2Q9qB_-fnrrFQ#>lj_24?~H#k2bk2LbtoE?gOQ>Y`)`9kcM#8t^i+i)Lfdk{L{F7sjhqwc-LSn<M%WXGyPPHkLFs<ON7{bQHjQe64}tR<hmXYMiVK1QeZX!!IsFw%<-U7z|$&pSKL(7k&)i=DlM`fVwEBXj)ka1_d`qSCh>?JOXF>BfgKs*U3p@9uPv;T{YeqRR;4_2nJ6C?6mh1|h;Hbohvnc-3buI(n$zEiS#ks%l6O{@NECpV$yne&Met;5D;B{HtJQ`V{eA*)<nAjh&*;?{Y&$v_DEN@?(j^zy!DfN~*4He%A`W3SQXwGkpXwDxWtvg|>fdjfTdydW6@-hqyT|QL?df>X5|Pnl@9Q_ZSb*<&Z!9jYG5}IrD-XHGl%XwFk4&H65Y10{~m&Rgd?{=M#q43irwf@-2bs{Nr`!%*EEn`_-T(%LoSPbRCB+|1=sghTXS5X6f4gf#7Gbx0QzZpkaQ@N&|^bTyQ^4;gHUC`l*bH4haKGjWCT{99&Jr9RVa`_WM!4bzBj0-dQ<5zN4p8xnesEJroxFRO_*?3*Tj18i47OHwfx+qQOh}9hSS>=n{6)?|z(h01XH~eeJ@?qe`F@WNK`=;DTKtzc8yiop<N6=X^lK(4ffrzxDnbAA=WOi;p!Wa^Brnx}&N@T6asj+${u6(ga&^Ephbpw0NFL1zGp&6dMW#<k4lqoTd$IYQ94DpkuPf19j^b_ozkulo{HrZ2e(0b-Xv-ZH-fpt=H{$U7D(6>xBK%a@xKWZjmNxWn%Hp?WZ7ky+v1kfAX-4i`}Q)C}NS=H~2JIs{upp;l8HbY<p;3K+J1a%hFk+Mr+{t36j(_R@?PYfpr6Pd_*TFeoPsh;DCE_?H+SZyVYs?QaMJYy@B_i{xv7VVXr#*CruGa*&nx>PZ@OdcBrG>VWO6YUW(i8_t?UZ!<cB__^|}GCGGlb`IK?^e<N6b3tt7_Em@&O%^zp%N8m33kOzg(#8`Q?qs?Kpz(E=naf(g>W*;QE%K|o42AW<d%V2(2%AUq3jm(YbnRaHjC~$cQGu9$nJ8{^migK%MkWm^Uk?&>(>`O@s%mI;`fGt{ucXVnwij_&eecbt+XBpL8)50Z7R9y8qxM?F~@f>Y+zJ}5f5oVV&Ex>M%cUkc_SZ`@ivc2}-{z(`-#sZIOTs36h(7}~JaaZIM?SpZpxd<E+q3X2mIA@d;WWW(Tg<HZ>G`AcB3rWfEPm!|dU$lTsN#dx(4;Lv?%P|qf<0_8#-i^X#{6pJ5JXFk)L@7SlM$(cLSN3e)^cp=theGI(;6PisVN^!t6NC&f-{#;hA{=`|Jd#8+K1p^+O7pf?Igz2VVR||r@rG7i^RPjPODz;TktV~559B2+E3IZlMK8!A-$>8>d@_~EGn63>c?CIoq>oh+&?*7=lAVM}m5YV<dL^U>luVujk_3yZ58u$TAXYrB_TL)$F81<9rwP^HK2Y~Y<+3Rim6S~Pdv{q}uBq7cDaRtx0)%k1jP=RWcdW@+{?$N9BIP3#j)zS>q2sS6rQ|}deXpQNNXOf!_}p57XT*;LW`>>A5+4>(@?>~juMsR@)7zsb!bVqqYtWwI-#p-!{Q$$5lQTCOE+0XD$(s*N58ssO^uiIRhmb6*<M2SpA%FZjNWO*zJ2W{Ri1LS`zJt(N94f58?r!Q{@6^eXEDVFKgz4n%tiYbue?37r_5{=jaV>EF|2V>4cZovyY=dN;m~;qfn>y>`G;GB3-sqwxXjx1NWC+MUf^L)O4-kp=>w3*tcPX=hT=K(`o}fvG>%*fGP-+qh32o9o)Te7=c#WaYeMCSy8Bf<#tU4TuF(^T7ze~8E;Y$-YDbr020hR}jT*T0amA6f82D_WO?un37l9ENSu6c(z@ePteZOZ!9E*T2oM8#s%aY-EM>6WGSU*LEU%n>&^zy$Ai|C;usPfSVRCrzSx6RzbEr6BKzF(P;9Rs%)cw5IIQAT4%a9$lF?^KZKDXGxR&EEi-Uq*rS+%(s=b`wFX5a2YW#<$i<8M#{5FkRx&=M&1DPZZ$O{cFNQbLOnnH@TVT1<vBM!qF{di8bGt|CNypV>^CH{h6HP0oj$!a#p*_Q6st9L_qNg0J*dHs|Bji4FuoI*m(36k(N;!<eNk_6+95~X(Lxg@z8z_~9pNS{;X8^=R?LvcxQp<)&1U?2ke?gYL8??iJ29m?h0os!13`>$AN+$@H39t(Q%4w^2oj|so?7+o5~~J!oNwOjdlh`VSO7<mm{$xJFjD0FXrr|<#Fg?9vtfZg#mFFmHR{(HBjA@+|6`<8@~A>jq!nzVqoT>xqw|6<AEs7d0r{|V8JrUb1hp-go;3xA6<m!8WGyxj2P{c;XsED@e~p~wzYGupfkE+b@b$;ygk~*L@Dk8VdA4-jEMwTC5e2bBgaL^D83V^qk?e0020cY%VCh~C@^-(-EMU5!%GO0nQRe|YW6lSrBb4NpY7HB`gt8jW+2kh?8+oAw{6?{&>eUoRm$o}bHszR<bnxCco9?rU8o*IbJ2GT~c5P1X2+`RmCc6MS;NXM+x0=$()1bcyeDKN_;#NPm5n_05X`?ZEM&aYq38S%9?@hN>&Ywg0NKrG7Z=jQR+UUq5VJx6_BfpIo{J}G5rm6<?i||qwXAi<>&H`bn^6R5A*}l!}-lkBPBq0!M><x$yU;Vn3#05rH*3?YY!|)K>mC)rhRG5BA^oE7u|KEykfIvio*oXrjEpqoc7`C^<hWoDJ6SAZIxdyaFH{IEoR?Z@qPFh|v+Q>O-n}YUSLA|8w<*+7~c={>qG*fh;Qv#4eL=A0|lH&LoID<|dfi5#rBfX`&b3bd%?~X4CK1(@QQvO#o|Ea}AZ~ki7dT%*j`Uw5UM`DEq63FnEk+NBobV-&AiM!%9axof*E<hMhN06a9SfA4_SWnbOj>kKs90m{uA)C8206)c*GDvPz4haIW4(il==FaybAFz);b%kB++<}f-<xVg`bS)DCRW78n(n*-a)r41Hs9Y(CdCf9OoRY^a*4rPR;tMk#rz2oW5=cl6DL-8$c%pzn&-VgaUZQ24^}8D+loRspWCBow<J*w+0o@4(`9otfp>2>2jo%0y8n(2Y|A!nc$|?sUjB&-&a*3I+YUsv4z;^$L;9{}kVO$q1wgKvhoESkMi#BZl%mR>z2{sta!UKXa2rT~j_n+xj`ML?TPUCHK90AWUIH55LO;t0VYF#C}d(+O8-jX&2>%LJ40fY!1ivfZGWdX_)(a@kUT_wZFHwYg~O}!%#ZC>6G)SP^vS5op(>Z~vNtmb>6p*ymM%_foZWD$pcEQ#LYXdQlBL|1d$90c`fqc#|wZOBrj7<v#mWblBn*s0RLf9Mjzg(i*;27NF(WY|ED!yrC@m=HVmvM{}4fQV=4^T4o(55yukpT}}I98O~nxN3+5%?4=xq|@PJp$W55WsVJwj0px<Mh5iZHz3_W8Zu~GW$pYvkogL#mwRLp^juO)X>9F17>VoV_t>||9ZnzfXe9-0^e2kh*KU<24^XrR1984-vwqGl^kP*v&P|B;Z0bahHEWLyf`@>WY7AJc#dl;Z`8?Ela6Ff+`R&6sZD#z+ak9UGNfH!Lr|mZHT(~X|n82Yx$9Ht>N17mzwh&DL{EC06gsT`S$Uo6n#-s-bjF)hMg3+0ngb_e95($cjEMTkzg@@(X*!JKffer-lV={DjNOv(<zO$BkD1O_1Hf*b^yI_N{<x)~sV0OcSgNKiY&4%x=Yk{OJ0&UWOrpdC2^?*9u_T%ZWzY-KbQJrXOMRcW&?0+OnM@%MIRCp*hBSG=n-Gh-u-2jHJ2nQp!ymV}FCu+C+Hd-_D`sP=VMN~uMp(0*(k{Uc8B`YZY;vte*>M%n<oI}!W2TF_UkO)Z_3l0e?48VZ}7yz&UK#&F+3=ks2oJ*nPL3JsmH2F5a$Y(HbxpYq`6m}m_(*00U8r7I!ZNf2;v0?cKC1d&hjgM?LITY#gc-mLcY`%j6Mf+L|6%ahy0sGL+j9AVG^PddopR@Vjs0@t^X<>nrSq^434+)CrQ2b^$OoHN7Tcrd)M3h%*zk%MbQL7Pc-jc^Ap5*oemuE@V81K$lNfg7cj3nuFyuDQ>vqrQtl`2}cbItACusMIn*js3Hr;SuyBnwoU+;`L)iK^D-M1v8aa8|I2u3bvkv(=l<UxQ_{jV~FWa(@Q%cVxWg?zNsSVf1F_&8@xNzef5Fjma$0fRQ5(^NP+r$;)d0KN5M?N5cy0y_SzM<0ero<iKkav4fzSlsrCWZn-qG?I;`M#=5GbTCd7>7#xlQrF_sr;pnmA{v<SS5YCFFUCPI+NSIuqRGi%4m=|c7@>1F8s6r`wUpJ3739{(%!#XoLDU?~cObIX0MduGrO~-?Uht6)Kg(pMMn~-(45ppkNQu<E+?CyM>GXEHK?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+3QJu-MzD2d$Hq#ZrAlb7Aa&x1PTa5Ah*+<A}{Q0`o@jTjvef6{uEL=`h&hLn;Wt=rL3^VlJy$F9#QFPMCQ5moXT`CO+v64h(zrSDHpc14HumY6YYR2{kBfXrf|)<rlzD?U89O&J3)_0mA*TjzIfpuOWRKxPoxX7@xo|4NfP(v&gRmj_SH`-M>G$z3TR(9U3h&EVp8uhOXj2{mPq!aidSCg_dD8zvaQu)BBJRn)PEMT{_v*N8+dR*03ApGOMybVv24(7lZ`E8P{DIZ2QC*hX)l@Rx4SfG(9XK{Oen0>K81K_`}b(Pu@Fr&53TTRH&|RAKb(Bcs7LS&#2IDh8aCK@=;pI8nYF4%sxe7PmZ*gWAqb$E{DzJ*Xgg9hOR~adi6-*$=z5-Ge>IZnTc?2aXqtrYajeAT$DYa;pIV}$L~zZMVR$9N<*l}34*HC`{Fc3CJZHSeTw@knbg(0L^Old{v78s`gKO8Ea_|GY$eP=W2+G*6*__?|++^jJ-o6jI<zlfkgzCB-Sw1WB$xHMnDNU(R<byM^*R5TV@<Dd4l?o*SJHIq+W=Qu05qtm}<${0#lmZ|~yU49uJm<1I2^lAv3OZ*mvc^cU#0oQLIgxZ{=lu|Ij`N(P-kTN29h*-!U2m^^kvV2&_9DZ`ni;pV-l*qfN6E4>V&fZ0k?tSizSFRoH=8{x7mMtD{UX5SsE)b14wI6o6nObPn*eh#02mx7lSyO}c{ohNFpm$^0ZJ4K&ji#+H6B(0Aq0s9#u!o{Fak0H03ZOZp;9@Eqt@v$)0E7lc%i4*Gk0LP4z-F0{LBFX)EVkx3McTpMwZxOzu`(B_YHp*$R`KHQ54>V)U)iiaLGGfFc*7;NItL+ARkh=7PjY5uzyZ0Bbah9swc1mW4)i})vtD$JwD#{C&iEzf=yfl1?eU>N?f=mN#L|2NJOuxCIizD*lQuc4;sg^g4(imOBvOI3=9IhW|X*T38Hasvtz|M+GTw|Ew%xfC-M*pBV04>T9Pm&#ip5oPVdl0a7Jq-^i|EYaYj+rbF?5hLn>txQ2x;3qK0!YX!UPVgLV4FQHp*)cvhd^ZIliXdxl4lS#YwF#_Z3y|9QA)Cm2$Ixbh4*LCV%X_Y~q*WT7bWZ{R>dE8OjM|CF~nDT!h>?OKNesE)(9+IPVxyd8bh{>fu$QC^-I5lsb%<j1&@mo;FlFz}5aQlx_zs4ueaIpG6&H{I%UV1^h_=_zG6t*_2JLslZXpnz!Ja1I(?Y;8w#6h!KlEUqwsY`}c5mud8IW0Tk;U(2KR+(kYRSG7uuSKF^IY%%-oj1t(aK+!t~9hmreldD({N>Sdv6SX_X%IZaSFn@|=nhNsXR1{XR6?KK~f_yzl2OI_kNh1f)e0lu@?+(F1((?B2u7uAIj#KJAo6b@zzELrCjvwt*&DTSat5OZ5_er#VAwjLM&TSV@H-?&@^17iU@BPc<7&ZXTa7dvQr!^Jc;)_%95H^8IZMl<2R4_G;3Dud>zm+LiAv9%eQyKD+@cm4><q%c-SUn4MZNIoJ1U{}XJr(3%d0kUYa>{3#woL!>4Eb@UXV^Qn!+m+ZNu@u(7xW7^a$SvBIvFIaXb?@>5)9fogSPso!(X(OxM01HWa}CbngO_aLTrc>(6rV7;F)9Hz;2-h?MH2hm#D$2z}0hQX2gybt_dD1_Hds%rm6qco?n12DP?q!)Z{SO)p{x6*((S&JsTRFp6v=L(e;vmL2}pu@&z*d1J^+AqVb@${jLOv{V5tCtB356(a-dmU{4ujz<)<$ilVMyzARL|Ixg39ORF|VazYWGPP=|Z-yw;_j0FwAs14g=-CYhuPv6djCDjqzSzXVgn`9zT&8^Yj1@<KJO?Y^^z`&VH1U|pOMp`$fnjGgDbW*)h67Qo7EKjSAL~w{m=zBe%3rZ2LGt(8xU|g5|{JsoK*g5h|MB(X^PFkVgt)>u-0&pmz3MaQA4B*)11?9(`Ow8Yh1_uwc(%FP-;V0HHgJJffp?h<n#VGCLf&JB&l1U0N>@R_Sh!0rW7;~hQSaBc%l=U|kPoG%|`?t~uF*1;Wny}E}#v2Am9+II_U90nhAn?QA?1`nq2^32J*`_q0E=%y=|B3CErP^RgzjUol_Z<rf>71P<mcZ0TN6V<h4Yb~?_yWN;H9|2?0z>mfYVZQOm3BNq(;cJQ-q+Z(L0mZ48*>_|dk7gCpLA@4kAi=6u4dlbfd6>fw}Bw)`l&LK-zWjjf)3$L5_TjDLf6>dvMm|7WbRN|U<hLV+40kO8*y}Js<#g?{?5ti{z27RGpFyF3iN5mI|?($LOuP(9#@Y%in=TiNA-AoKsHfeQoU>{4I1JB3AjBm{S7_faOs<Wwhydxovb@^i!0oe4Q-MxyWsf_h8pN8H~ZRx`L=VQ>z;uYGph^0<hJkka;B3eHQx?3U-EP9h6<-%Yt&RTPlanf#}VjvejGTztMoKWj_p*h+$OBCG>ou(ji;~=`-J^FvvZ_}>qhT>+qx$d>%G-MWP-kN!0yEXKxB^iwIfqr%vN9JQ<*f7_c$vH5=@{<U~^ET4Xh6R<iM;82fs6Q?G?R-c8Wl);2``{vWychc(3H)3wH-bZ8+<<YV3${Ln>U`p5spun$~lLO(nPf>FJ+|r4J{1<htjHIsjls2rq%-`?kt5m#S9=+YBG*hBr(Gyh)gwKsJ(^5K~qUTxOxq-L_MP{U~*zI<$d!@vx<}O_xP&+}6oYs@B1Nqjg5OA;!*wY@H(F?($TuKzBEnIW2(cWy2A*3oV=Bc#K9FyQG=33SZ1bZ#b5Em_oZW__?kjb=||URT?bLCb%LA?-Nr?@<mC;GPn~7frFfEB_uWuj5%%6Dp(!4@p*BHN*r75c`lEsGR5^u#?0kzSKAJ;!r%|;vGK=g=3vJ$itryrKa#)j{Yamouyc}wp-W(Zw`J+^Ir-Vf1>=&wUs7YFT|2>*rZU*D^aZDJ@m+LJeVJgd5_6|*?BQHw7is0x)Q^G6B-;}sc)dGz^~rYZR(GIBJoQ>xgJQgE3Vcox2v1uqjzghbHb4t%PvE@Js+VemBF&>bDhBS8v)ai;8wD&%c-dFW*p2i^e;X6d2-yv%`f34VQ_h4r>hwcJG+|TONd?#9%8x$quj@qfI@FWBH><h?b1Z%MGJVX#3flS2ZwiYW@FZ->upTK(@1%=-q2R8B^uPDPUiWiC5-1_R^xk0SWx;OL@tG)})CRXgzSrNxYs)R~%zed4ZJ7~4hJA_18pDaLLW2gT<<vT&69`2zmiP1n8f}7wU|Q+zDnlqa&xXojr)?1tM}Oc!1L4kMw45p9Qjg2^1mx}H=?An65lCbUS@r0R%Z7n1Ofx>vZY4`K6GHqZi1S0h5>lCo7+^r+TirQieK3GQv~3dKOt_;JB!}`Qjo=<6+>P_zL;*vkw#`>CWe<;Spba3p1epbz1HGoelgb)mE+k>9BL%i#*I@Ii=xt5tWCI)g9uI!JwHu}`9`}3Z3PfOplWgtK*IuN)X6XUKeqllP^Rw8l$u3-kH9z6<i;E-j#0gHe>8y`5&L{bA5VDvu&;+W+Tuz)$kVqsESSu3KVmC<B7-@a)FC(GYnmI!3UX%aRVhwnBnbr-)m?^da-_HR-P^QEdQiAGtPY1h!<Zm0I*<B$;?X+PAUkFe)PGpX0UrJaJ9>gGI%wth)o8w%zw&eRWbRN|uVtNb_Ed--1xjU?M6R{o@m31*B33J*cUua3#<bYd8qn-$~<dt@ddo8^jQ>jep8DlHTmdGs=;WosJMvqGT_VC^iUObPBdtSEc+_-`Wp)72>3td4R39Q((NCGge?Gx(Up#o#NwN``<ZsE^FGIrCJ{HO3T+F7<$WHr5#8$di-co!m7B<-4ht}8UJ9D~5Xv+^9;rZ~;olqk^%3nm=GVuRx&7>Oi)UEFreIBs5;Gc|XIznw9Rai$yf5Pu|=hGl>yEUX=!$%Sfv{~tTygymuEtlPf-4fMHm8QFjwz>sp{`YIFE6umw396be$sGK?IR(45B(VPeqoTPS2KPsDzNt#p!b7v80-E@WDqxPC^kNqK1{O0s$!B-IYmnBboH&4DBSS;o&Me!;NmuCm5RlE$x+NfI#ZodH0r>)hG)BIoP*Se)LF;eQ`+y(aSxOhrW$EmmZYw#P=ev_?TLL9-&1XOK7Sy+tY<TWPo8C5_>!C4xP8ML-vxil%f7>k}v10}>pgK7<GN1drUI5O;rgDE=uU33sHRNg8>7!^pCWQ5I73!p09aBK?-7=D-?{NA;poa4|r^ahN=r95eiQ;L3ZQ)F2kn26tuJ!NC@NZo86sDN@zPKqRhoRG-$ri>nbLwHN3rxpeyKHB~1L(D3hY91Rji2S<-5u&zL2I=djcd$*Xg<Jgo<q%r%QQMRniis{OenN0&6e?+KqWR#&h=5)U_!<Vp8qs`KHi~4ga3a49D#X$I!;AhS4iq^>{t!Z@*bO%vs1(N-1}>AlZ!o*Ht>YS&+AfuwNmKz)W1@0RXxJv#dOMVQJ=%eTc%?USt+Vui%X|it6-8_kVdl5H9+kyT|J73r`Vl<74*~T<4)Kj6fGSrOV878QY|gGz``S}fteBi@>jW^PYyt#mLXKwpp95D~^dalWfzneMcf;)Gi;o(P3VMg)1=CIk{rzEnl9`_qvW^nHx(B|O0vAZ}XK}>G@YX|V3AAi|Q0ZBnRs(hNQs*_Am&*J`4IurX1V`EVHH4`*IY7EW4-mg;?I`&J4<1k@K!DRBX`j7@EIBH$qmf!ek<G_bI3{!<`}g)c%Gn`oe`km#>2ngdHY=gm*q%1*K74!aw?1}Q<KjoAjmuJ^J=7HK<#<jRR%rdhS!+cy(Por<@xCnyGDnuH&HkI;3PmcGo$XQUq4Shdc+kNTy2B%awD>$h{Y1CN{FAsQ!@06}Jm=dB{GTS2<9gKSG9Zd2Y@zHugP<VJzw83HtqB?%C6#=K&AEcX3NG5quw6^{VLzg9r{i|LT7>-<$r{qgQuCfNcFyZIwAC@Fp>?jP;ffLnKv-beS4dUD2Hd^@pm`4rXfGV;CBmvj2rb1W)8`xQmcMP&wQl+6TLu5D;y^e|3-ZY<`+wucSDipFxqMT<{@CAF68V*Li%yH|D<XJ#Gy752OH!u=J`S-42fzFrp?b6d_Z*pctY&+<Y;fhs5f;`IJo5d0(S$Bv9@hX;&N+nc8Mw=yy|ZEgBeMh4cM*<{nVNG~TYMdmuf`T<onHs~*b~e!o)Yh`O*B?RsiiAlwhE-|zm1>f8%VXEK4WfPj-C$RT$|=M%4nE-9e^0VfD2NO4KH4h;)uA;<goma7KZqP^~CyyVEcOJ6lavO9pZ+9!G0MRcF|S^4^M?B;F3_oIw9OyXM8Q_s7muyoHW;M2nzB-hF8w)KL!`_1Z|4^$y77w?&l!`Doim>8Xh^nn9`8h@Bk!nUz+VSMA?N=w?K$kQ^4?Nu=dUl-b*EU&5R;%Qt_DLP|`Vbl9FY{iUw}WIAJ9IJa~}#5`W8tYZ0VDG^atC++glNEzxL6+X?((hmm@@hIjK^rYluC-`hy5+-x#81P!-uI7oJ*QQ<*Xr|9iOfd*F?r81pdluB?LDZ=CrhBs<V$xUXtsiWJ0E!VO$1>J-P?SM83d$=K?=(@h*BkN#kD}YTOb5%0}BJxH7MO*dhNy*qYicW^cY9%9QziHoCp-e_I$|0t6n@lbugGQ{$$qV|5euZ4TW;PPH9Ssyx&FGQELe3spr*nwpOkBi%Twt3&za@Fk6X__nBRR7&Vm&fcYIy>`#?2tzO1XJ<!LO64AZJov@fZ%2=yQ+Xj2RdM$XYQah~X+YMb`4y2r4wU3KQMX_J{w^g7`H<`~xRUVLGW-5V#&M&!KQTls@b$3u78$rW29JYJ-keL1o`%fhS+{3d}m`3Q`=p#B@}Q4{~V_SZ>;+%h?(0+S)4%-mbeFpCt=YQssS?ioS%D|3XhK{~A%4Zmn9Au?(OrE2AmO!bR_uEEKS0^As_&aL5TU-D(s@f@+pX#%TazdH{}LVNEO@RQo@gK)c9g0G4n6MU|!JFVs0b{9}q&-<?Jm^Ui=Rs2*3Vow|~;J#a9QS+#I5UGY$?<{{Nm!N9+2yXx56?^Y5@Z>fBVoCy|4Ls2C9G;V7bGI_G+*@M(n97Jtfk)FljH_C3T<5v%GtfpSUzbQAY?<3CQc{8W}gh<|OKnip578k+2oT1;s8g!RM)6po2#85`hYPkWrO65kTg;(O5LITxU(71y*lC0=_u#cAiv`O{N4QV4DU&`@dJJvZhs=R#{4i#UiRxx0_O(QbvLZ{J53@F^_&|!|?Q}`kBLkZK9F<)&v5zJS!ML?@vA~hI4XPA1e`IcEEU@mBUvC_pvfpId`eTWhfL~tc8wjTQ}+;{ZJs6<Am?m(6l$rYqfFB5i3tJyXe_@&euw=*f-J@tiie_+#XQEKl3xrsE*4)4#}=khNTu#SIG9|Qo?R7yMENdS#N(7urAfkRKuUP=e$lE-qzTj*8WzKC%*<nFKWXZxCIU|8GH)q-K|kr{0?+(Dl1NmZhj;iB@KM(`~Plo(FYTwW8dFL#HVhFH;KlN7p6jl|sN;f>&jJGc)~t5a%)_||8QCuLc7|Bk~eZe8%cLQoPHs3v5<A|qQiztbe%SEw+Mc(K95Q_m&CsuVi5!Zsux;`y8hm^dbt@^p6=EA3MA+JdKNiB8Bf9P6?GXbj17bC19T{Y#vORO-@~x_p-&-U=_)3fiKs_@$`fp~Da>E(KkbScsOzjB@c6mIKu$rq>>K44>dxFqWMIrjSiW8VD)x1I{7o+^r&P0@tMgOyJN=){Zz>-TszeA=)F7>9-l?=yc!&TE=6s-?G<BuYqA5Qcf|oFA|BzNbH4c`=XT0y0h#TiKJ+*B9j->35o#};0eO<o*qz+2LvKL#v0=jbu$uTiliHVb2#Wb2c@=%6ylHek)35_FBWlJwucq@U#9F^!b^BSm7GwhSR#!|X#8L(mBt2(BD<^d%jr~zE&d(Mvxg94=UCaw8y1#e_fM>Z2^TU<HfjbTZ;QMC_-ihp9>zlpMG(p83%mx0nU5D>UWOfZhJz^<Bko0ET!5mgJi52H<bVG%Lr|Z2gx74`w=m^ZB2zxV4n~o^c!8)mV{4=m8##n?po2|I@zxFp>DxTbff094d>uGbqM45p%mi%5Nc3>0VM6}KBVkNQSpVVpl%!y#yr00FrG~0ApUa)w^MLB_JZUdLg2eBOz+ILAgOTIzX1|u8(q=tlW=LQ@ao`^?=!5AanNq3C?Z^xKgRp{VGtxd>4*Bt_eX%(MS|ja;A=~qe&ag7_LDAj;XATcp0;~O=PyUqWqC&_)!e>^>6$jVqOQ`qz8MC-(eQ+4ug!b*rabFFGyw(z6Y_#FMe58fgT|We)Z*b|VC-wP%b^m!pE@D(@Qbu^Tdz`iF2<ohNvIU5u2>3yqcu1Y~L&&JV$ibou$4V(muhN-B+MVIzUg_R2=I_W*){k3tfTHJe62j+eq3SypY;XU%x5;&x_!1#DI3oJ8`eOO4XDLiAr=CeUmb6eS0<Hb7mhUM`lyGF9#@KxaAK?O&9AhSOB4P2gMEMgLdw}!@ujMnRaYDqbLM*}eDj30C*iUVI{C;g)PV_#<xk9Y~p|_9_mDxTzMA4hgAWpjz!frP%rjYKmV<SP(Ckk{kA9*BDtd7lyrZR2=tApN{I1oO88+{f|DT~U0&c13BXi7^Y%WZ(>ZB~A2{x@;AzXEn#sdhNvCeDVRnH0wNF15ZgLoC<<_z-PKzbT8|L!^@%j^_{0TW1VpY?xag0;aW_l-BlV?C0;O4<6aD(s@A+t?|s}Z@}PCV?erl!C@kIrrE>Of^+|&kqHhtrHzIjI<Y^(CXFzuYt_y7PPL8|p0hxNY52n=Mt#=tjZDZ*UOq%r$>&;%T<bKU0z--XAp-$7eL`zB<3~!%DB-Y>+Em$hERh0R*F$pg8x=83qK05hoWfR1oTH$Chpr;90~tgG&kjTbrB??r*RvwDC9YkFYN-SlYkGD52qVq`*|3fWORo+=v(_E^XXg5;^*v-UIJqy=@la=N&M;f*|1qpREDLsAIUd%vHy~;P?rZ5WHyoTNsT6NbwUr40XK0YC{jz!tQYwioG3&BVp$4+&38(0HMhc~PjsYZeIj9<-=(FgQ8F4P)`#}AUTWH*CWa0-SCetH)itM*eEX4v7uq!s1H%lZ@5v#2o2!@OjUh-is-jz1k`-BVuJI5ClF*gXK76jx45def;M6b<Sb6SdKY-PxcAspwbJg1Kc`KoGgw=-;XC#Z7<4;Y@s+@m_vMoO(lfcKm~LlHN%J>B)mPuqFIpbLjRmRB@cR*tKgf#+|ns_!<%xE;)>K8^{+ne{?<Va~=Eo)SkPK`*9)iw^sl0k3<8x!RtnBHjC8_$?b&(nkevI9t&9pRlU2WUD0|`LawEZi0eQ4D&+ZrX3&jylj!mfLF-2qJ2GBu}*wUS@&rXua?L%azE{jd~lfkSR>xBo}nm6t(IZ@XyFd`)wS%nvg6OyBQ>wJ0CI!$s1IY_9VNC|zS|bV7Kuh^aW33g01vP(073}@a(TORfg~mztB_ky>{(Okg(S9C*!%3>5CF`Z8=CCT4$K7?_ln*$@cY)-+zP*zj+2yAsyA0ztTbr7x$EZ175iNVsxcuMJidFVfkzV}`9{|>)E~NrVuVWWY!V{ng7D4$&CnPJYUgYh?gin}pes3x8c${}muRg;ET$U8v}THF>ra?QTIq(@YmpXW!znT&rEhH<F)Y9NMeJ$bhskjQ7fm}cD7L~9WPR(bF@qHR%mXMFQKARSrPbnZwfzqpWk&J|tt1m^!Wox0e8H0#X`<jCW&-aYrB%i9go*!auzKxRC!muOAQe2Z3n;kK+KOA8l$pi>O?}~4g2#|Xm>s(6or(5_t)fHO0iSz<u0h?n8`A+XMg&Jhq0n~V?M0dGs02Kcsj>LcPhx+&I)ILtQN}q=I16-e#%f;pXXtnfBqjbdU*MGOH}~vtiG?&n+t~%h_n+LLtv|)#oCJsbo)J+8`UFVC|2$DfadP776Aj}KfoxSMk`tqh`hf3Q`a*8Gr!V&zidL3N`W%=)+EicAGCS*2`W8_BruO(MpY8A-ffC;+gcYmn4HP>O^{j>PLx~S5(?(VIXLYr(#o<>69F^?tLIXn(7QAROW;A}=CG%Zi^G-QB4CD)~1RevbhBth`1$Kg94xdVL$QL<&N#NIl$rWED@PZktJ}#RaR^tY6()se$bnk3L-$IrbP}MNPOV}4|G7QN%ne2ZEzFOG`eNX}`*aWp@oBvk|EET6lpQ9}@&1j_O$r9uy)aBf3Ppva|O3%5u0(b_5cC4HO-DrN7Y%#qazit~RCWxuZoUbv*dXXo>_yw`-qRBebaWGSfIZSN>CX&D%p``Rp562H}sM?tTR_-)ShLE5jekc6~n7ao6c<h=n%#!o(kL|;kPu=J|*>D#?eMh?Lfg;dG^n?ERuCukNa@VjS&sXJsHNaJ91{nWuzJaV`5(?<SfrRSI)nmg@jCu+Yg>|kh9HB5fLoLBZgNX1wkVaKr#6MKRyL{pIIJ|+Ot!zYf6Kx-^CFr}9l=k4!)jghkY{dq|cT=i@RRz8=rs2)8S$CQFS4I7o$MML(JpC)W%LStLOdH3Mpf*2h2qBH)t)?T&p;C3=Xsw$Arxrk$31S(w7cP@3#KWKZpA$JQE~bB*fz*$)pRc|eh;=#i^Boi(6$(`&t#l0+^xMoOog++uZCJ^MWN4FF3b%1E&{SAtL{$1PC(*cA2~Qx3sq6S{yEPLGp3F|$*M}%RdJl7^bm)4`vWjp`Y1sTi=suoBP}0P4vGC~kVT#Bve=Da?<b>dGce)v_AUGwK2Q8zF{*##Otu04bDtpS#z9Xx7$+ot-4Ozj~XLg-$l_C*p2!Ll1y{5uxtHcI44$HK#Axu-Y*qw;{gvBoDE)-M6^M23-<X&Z!e8m<tPjV3`3%}ce?i{v{+r(+yLE03Nv!6fp#WdlZ2`}%G?@4-IAYVuk@RWtIZxP}%*5Gnu$Z(ST1UoDV(yzW|_!<2rFs@iV<0yw5!;Dzhp8#}bO4`bRS?T8b(ev3<+KcgaPai)2P_cffNQr7A$Rx%xkUUfkAS>g)rFTX6@T@R5KCE&B42hYMwHR@5c;(<W^G;2IaAi5!7eC1XytoZ(B_NZOx}|1aVF&6DU~$Tu0SbH%hAfe6oF{auOU{j?8UA&ZjOSmNgJVSj_CC?}E)LU=Mch?hxSk;IM_RkS!<wx80lz`S;B6n0u`r;(3{GwB$a2@sC&cbpIQ2&Zf<VMpOA=gQ7b>`}A|)ZqC-8AtueB`L^36ip{8eD01j)&WAnEy&Pw1u7^27s*^@d^%ArtWaFrMJ7ApT)?;QZnI23*Tv7c;K4TWR@Sn<tOj13zu(OSHJ#tXj0xO-PeVq-xf{DZi4v6?|2qOe|j|4r6=f6YI4&pgwi??i}Q_JH$K#tM)Pb2BD=_+isE8&{3VJFBYX`l#L#h0pBmeWyMJkhb}>nSg-xb`0cK)a*?S}S4#_+bP!Qkx8h)x0(OE>AUlfmd<zXSFV6Jj6cjI^b7!ghbbui6b0Z@N65fHgg)AylgN85C_h5$9)3gHR8(_rvF)J2&h1-?0i$km<7pc2EQIfG3(H|~_VDV@CQUdT!jjakfuptA$%gw`_t2exl=gMW#2~poo`S!f1ox^ol>cu1?sd#Q6f))K%VD}fxm&HBLA`J-y=fA%J7!H}m1x=IKel;051u-IE^Eh4ZxcFZOjhkzUI9YW8JT}cRsRmV&*+%zfx2AKG_b?wuA1BjkP|7PAZ(GOpSPm~6BZ=$G*ls!v`eW6Ey*snj27<20u0jb_*L#xFl)X0Hn9~|YZ~5`^BwtsKMskkFn*{pWZ&9G3MUmnD8P4Pz8#_%@jslSA7H0n+GPZ%TK|)vMGqCgFljWF3FXZXdM{xMI%Xhk>a1J8hPr!DtE-(nCRZE{L^MW0ms9Ql4<LGQab(QeJe<1Cs6bL*g6|7njKkmX~tnDb~X++Gj%$$aDJR%*%0iyp<tXi9f0g}0KeYSktCF3L>OkMnNhqwC(NlpWue=OxB@?y(~LyVzdHW3x^C4Y+benQ>Y(2e|cnAbj3pcOB56Mwk?c+zbF635QRl#}}+ea!%NIEw}(1ZxZz9{A^p!TSHuZ=nl~g9Oq`&k~l84~!|gwfFGvH-?T5E5q5muLEkxS@lMinYD>Kqijf3lrEd~1_RRH1r*WWxgxS5Hs}u5xQ(F7I>v$lSbX+EDwWNjNqny4v1+EowXMR@$mwVUD_k@pdLlj2Jw78OZfz6xp&~4dvno7y39ohg>M%fyU2V3J^O)%ARosV0GVH<5zm6FL^<g9-+Kd-Q2fNuyD=3O4nkI?3VPR<!9VN<2>>!_)w;jZ`iUgy#{fN^5|8Ukzm$HWz9#Z+@^KrN6$9}RFg0+L{356uX=TEV9uls?WfAqhgp8_Td7jc()OO=$OPS~t`?`Ri*3A{t4U|uDC%MwZ&r5t<<>Q*bddgv}<R>?Qt;*e&WOkKl5i&SgaEX#a4gL8NW`Ae@0UaD<_+RzbVsB?5ww2W<<h)g%iO2P3Ib<DsC>L5ukE5QO#0Pa!nUcbG;fdd5sdiMcd5Fd@aK?j7!g$ITKP7b#oy*zXy4W66*b|{(PEEIRwk^jthb}}4mGZprBe<eb^44uaG3x;ZE2XIZq{?M0mm#Wn{&vfj6=ck%Mz#ldj74}lH6fAWO5@w&u!?6F`+rKeKx_>sW5#mgwB-sq-TJN+cW$gzZn>fk&bq7`$z8<QI*ZFPvl>wyJAmlcM%UnX}uAzgF!WTKLLWvN$^q>I8M`xDKzcSJeL*>zVX^|`ECn|HJvdpKc-apI`R5KoR`cz99N_>dJDSOeEc8xMU<`(>Y0~rvz=fHx<2mS#3Dd;8X=0(MKg5qo25>-`qjQiU|QhHjOkv^$&x$^=;4+FSaO3I@J?;=6C9x6JoVs_T)n>SBF1S!JRGWlzCFh+*0CPSb3%><l-h-GCOE+7Q*a%?6MC(92a9uD<?DgtFgD-bbvYOIT{y)G#Qra7<@RefE)$u2J7ksgd+Doz)~LbS6WSD#E|CN)cdk8c=$NsQUG!+6uo5lyFo6!NY#HUfUkhS^ip7NK*laXTs<2ZxYV1268-!gKJ`^8P`#peS7m{1g2g@xq+}AxIUH{-}~7U;m4i91`>zN3|yhgTy1wcmyz7Unvu$O;sK+ek*OoteF3907H^ChM~9&;BvT^N&*%rdad8)RETVZ#p^G?O?p^vXT2Xy(Hrwu#^=q278LXI64Z-cN##T!|5dY9w}PtGs+^g`7hxUX5VG@H&u2BF2gpW#Ru$bBO)pUrh$UU2Jt!p1BNA&Ueyuc~DBs|s&46*Bfpg;n9OoEXdX?uoU4+#E&bThw=!j0YUczb`eP5(4Lqr)1!{>&D<-S<$yyFHf5i<QiK>DWE%KZl+L%|eZtGvDn5j1pPt4S6Sb^e+BQ$eids8w^%yvBHbh2aZUh0(=yK0%7{*rXVsjEwgFc0>62y7xV9o~$%8Lp}V3div4Z@e1|EWf<jZr6R*t%_dj4OkR{oQ9)|sEm_)U{U=aKaF_WQ6nqol%NF6v(Bs&551dlVO4_y9Z8*v}o{;AWJj1k?hf!D`lRY*C)iU+4P@v%V9AcHWpSQy3qymmOhC6i>7$Z%70P+2#CGi>AEQ)@SkOJ0VwH|d;V*=oL#$_&Ipmxo;c{TjCxFKoIdT1>Ool@4UpKd&O!SwW~t!Xft#(J9DLGj9D!epz*cWIj^sAa=-9HstGXEMHZdHwooa$OM?(cVa&uGiGXv-#G<^D@5pRd^l|IN((GQe#?9TmtYv=ACj7@zu}&bk~VSpP(Fi>pEl=I}~2o@Ca0?C-Z_mfJx+9VW5oYblRCK+NS{6$7wITS`%dbOf_h7&CF|$xqtOB@kf|}qJY{3^QUR|`Y0`HKc;m$5(wwx+Q985iSNAmrl!YXDtd6&-RzPz!%CcRj|}-*tw=9VQLUvB8|Uu!487-N_ToM2#4uG77_%ddGh<)#xA?3F-?-J9<GGAmNj)CIR;VXDS~-gp2EHqw(l$K!H?i=hEZ;&PueQa2*#{Bx2#F8?A9N29@S7oSwT%7gfgvjTFg(SXKl=oCt85Wn>7+U<vow{6I3mo38~t~T9nA)2Smrwn(wYo_9yI8;O*w^{p`Z9DUe(isNBr|Yr`{Cl@IzP(vf&g#dFB{`R^g#()lpxRSX=LjWl3?FGFY3LG&MPt0rc@rPdlM82m+vDbnJavA&~%n$RIW7w^@fVEDRw@m0HS9h+)IcOqMJ`84jX<n7nP={?YUF_NJWMg>b{aZEM@BO9c{G^ND~5=m^hJOPu!XK)G<{I^>cEm&|ZPEKh(pOYFl8y0C%Ts_vQD*9!wQ;-W*lD?o)%5T&T+WKydndYj`NL&%`suqiiiSWEr(6K7w7Zz^%BPDaW68^Z=AX6V81vp$5e#Jh7hUta307cW>dLPMflmH~@<-F%&03?aK1j9GYnkPTJP*ExjA*S&v{0=YUKoJ&JIc14gMxoe<spVA-t7UO#Cx<oWD^ICmXey0<s$yc#oiY?N3zzTrrz!W))=cyiPxASCEqOer=FRjX<25XSVqe!FRN$LltnFMc8hE!OU==QD6vYE>+n9C&D8}E*<haR3)NtPt`lt?U325(&z7RT7XOLMQ}%6_)0Si%MZH*KOwtAroWNF9+;jRTjkdCCq;Wu@j8ssH8b^u5I0lpWDf+9b-wE3|5N!AkHszFw>LGX3@P@+`1lX?){9Oa_+PVdhwi<|hv(j0*gxqI#qbPiTOEq~BLlzylJGUyttj04NmNT2@#DokD2;roo1z=;xrd2{Ui(?E<ROV~0?Z=6b6bOI8nQYYM3${Ol4CQjcHwJJpF)U}~9YGq`^MGQ*9XE}F{g(ob|h6&YqGFs%npNTt76-jr7={x2=650S91$DNl0#W_@oK6-5P#fHV13p#{%C`z_a+mE8Jfmm%h4@*>MkS`9e9Z@hennH1VMYLpK`PnS3L_X`sGaa^^YP`FpqJLGdqnFBvoty_u1Y|7Pjz~?UmqHNs7Zz=XrYY&F(pNr#I3A0C#1mi(F5UeJYm68>7|m(1UetCmykKg1{sq1$k;@wuCEWP2YApa@%Kd;%>wk`67h9RXO4=_pedwvxmm?$l>{K}53qx(99>Rm_LHmOl1qYn56~6y157DC>yR(UBaAdRq*tYn)FSw1|{Ns2TtwYnvvx;!y1h`%@k@4sT=p=}xu+d3bSVtV$W-v8^4Raghkfykv2_dR~Wvo$CZES?jZr;$fRk-8>a*LyvEmuWd<CVZW5Qhf?w&ZV$Kt(o_B46*!pby1|G7#4bH1WKToH-Q{^C2)zi_sN2`^c1WP>|?M_A_~-hhe9S_t{8#j%<d&<mh+nVoPxExa4f_JFI%tT!h6qh30#mw<g5XD<$@enp$B71%FnP9ss8W#De}<<0Z4Jg(>wCm5vAI2sw5fVy(=gS*NgsPdVOHeozy2kU@hgv97b-61f5=I%H!dZp1gM!?kzi9%`El!sO`WYk9&;tzdAohS(kzl@L&%oUp+1Ou*J5*22r`y`evs9O+R!phaZ&0jlO%9nvio$(X|dvq(behDY9EfJr?%u&us#$w}vAKhA2^uX>us4eIHGNyvB^(4<p`Go<*<ZJ2u<=_WsT_d7!{a!%~A;8yOAu}=kHb%k4EG=7Ewq$U>rn?t}41Q5n&v)*040YkE>UopPqL+oyix=hF>!DTQR$VdS%+F3*zURJL<s0}l`X_qLzve~e?C1Z;-J)JnyLrPd=`He-bCTd~N$oGp69lM9Jn~F;yfQuM{g~r-lK1BgwAWxwrHo>Qe)yn7d1A1UeF#HXYOI1gn1dejwu@tr~fi}?6H~viuz36A_I&tS}&osEA^@djF)rlQPR1Z4gUHyCZg~7D}vqDWSK|X)b6_eX1VcFZ}>0bs>x!~{cN6qi`hPG0aOG5#Kwq_e_G{S!PFw641z`!+ftymXf@FoWZ!%zdDQiW7q*IN?y`J=<P_AfOC?wO+MBPkyrAo`3AZ$?ojW27)O|4c@~>@75Sj}7pB`I@Z%Y>cf?eBfr&Q3nCps<PAyLSqsp*tZd$PyitRo(}@pn<6_qG$*R_%Tx>LrjHi><B`VQuzG23^Y>={dN+Gs_P_Ac+mwJTnVyy-e%z1l{Zeb|Xz>lEPw`ugIV|Oy(T=%Kg@RgJxY$qTeZ~2%&`f0I8MBZN23mKmi4euGgxanpCaq-ds=*8v2v=DA<^3i0GPCNiYW?V@Z5Qu-qF9s?&Uu;+5ryxXxtC0+BWWslGtggZzjb|<%b?_|bQbat-(i4ZpwNzV$5hx^i>DR^3KBZ;>18l5LDLvO39+B{fwwsy;Uk?J8+YIz^BEUKvFIN0O`N<53{t-0oS^f>s9&$y{{b)BDpJ<+2D|O6^0BGI5^6tPqJ&QAD*WA(BB5+3nC7>-#z^5t!H>*~LO-*av9O@yspkNsL0{m4ElK=f{N}(T`OsJ|af%aGOePtVm>Az<L#FJ$<hPYz><6=%7z>Ki=7$uabE`#;u3ZMCt!6)V6Ki0$Jk{}RAq#3KUL7753|_&tTR8DcGx<u?mz4C*WScrHiTS1{slBz;&W7f=<%%&*4JDq0^Qlr%hhS4Hk|9F<wB-}BDteKi&JI%JrN<nu>fVD=^QTl#r=8W|dR0U$Vv_)o>1RDV6nr3GN!(+CQO`6Qj8!nkEbGv}lx`a3GDxn$0?F_=v;Xb@!S^ZI4riy@hjhR4WBMZZ!-$|KKd4xJjxv%_7>7Wp@w9O3>Fz`khKVAxo$WmiRh>?L*UHAQro#65u4-<v(Hnp_=;`GxoixyQ!Sw0<I-PO8yiE&z4F{=M#{>~v3vxKXK<%`IXTXO^{D^Nm=`uNunk2ggk0qn3hyGu{o(;>I1j(Y}v++^S-80;b#&M|Kuk$SJMiJK_(6h!-KYo};6ngP=exCgsT#|f3+CICG!oz&gQ!m3A>ZS%8fp}xM4fDIxSS$R7{|0xzE(_e<LbuvZO5PO37XNVBKFenFHmKWJoXTq<b`S)1qPRV-@uI*R3{Fm36h#4wifG3yc!(~3Db4{2WBH6@&IDPN3@=VAbm8kZ`n!Fe*h^BWb^3%MF<&HPFPguT-NB)6hY?FfY9(E1D6FX?d0Q^dWt#yDj{qD5c0uyPzooA$ea+QSL=2h3f?4`q3<_*3A6ia*f|k{Fx8Wh3aEdncb=`ppBzEL{j)CF>PvoJf{ZoYYl6UwufFGG|XMSBo*I!M_wasB8da62uP>yzsMUx4t6FM|(Bdd;W5_!}LC7~maixvVfQ9Af++kWkP8MZl~Cm}8m_RGspLW(ZP%Jhk^U}*1Rg{-!zvJ?sFM}BJd`Sc~odD9(UcnDQi5=2d-6P+0S(6DL$&Q65H>zkdrbLTTVS%%<Ea3c43h)9P~*!{Z4DE`3s)pt&?IvBq>q&eDR<5trySzd33QqM~BfuwCpL%)g~)1zD(uMAKkr+WIkDZM5qu=-o`%ZSdIh8t2n$0QH1^te(e_m|wa41EAl+<$6EVhOgfwoQ--YKFpLP1_V3qq{880c}43+*k4H4W~!crYX-(um0wWf1rMctEtj#Ap`1;u|PTysW>@B5C8xG004l1jpIK+Ka}^p!T__X+W(NMf7o%g!;7!GTN961W@cul?7u`3+E8h#syYxc2pt3&1jYlETZ@+ulPxut^i6nJgS1wFxMFOV`4xnH@ynA9N5<(?9O)YM<yI0;wU&3k?<)EBxc9Fu6TJ(J$)Yd?H8fByorZ?K<uUqLQWIOhv2Cps!qU5sAL`RiXMOU<NniO%u~uG1MuQ8T#rk->=e@0usd~jP6Qg5ujb=3&55z&ERd>@E>QM20|Fz!HH`+I4Ws}6@%fnutBQhdp*2fnAH5n4C5Es>PJ5UIlhvfre9U|$%FbGjVB0}&kuX9yU;Zd+44y8CeJRkvCSX3m-Ku-mRdomdZ%1}_SD-4JMGL8(WK}19mak;ukrw&@Wieo}#NhDOxW8v-;Y*;I@6pNP@7-kB-Pj@l<wjl@uL=B9>CFQz2OtTo49`_9A9YhRmksu@yE=A1=RVoJafCC~7+OWU^;@Ew>KAj}4&r7>(mqBJkn_JR<yyA8(F{@iBk(jqB5*{WkLu2ybfkhxdKo!yhjY0*000C8qJfPruxpv~Vt1F4LfP>LNfY|2pHPJyV<zPrO5z-H491Fbi!h2;O7i`mJq_v8(4bOSQyG2!)bZx0(9&7W+gi4h}J=u`W7cIHAQmAfSo;p>J3Zz*?WfP94vx*m5XfRgie8_DQ)zQVa#!yAud(+?ChYR@uKS(qwEL^~p9}GX(eXxs*i;E<2y7A=dD&J0R(qF62M#ITO<=uoh{&&HGIdBYYaDbo-3nUgy*k~YxBqfXqk7jK~n2f69qeH|*uNy~if<weP7%&9JQgSpN%$#R|pgtH6#o>`0$dfRf1CcBcd@vS17!~SJfIu7|X#;{je24&zFvB1MBN4E`LPA7{1Ofwjufl`|5XQy>%y+p!a3Dh&&>+IWk+2s^3rMgqN6ZF_j0;Ev<l$jyDK}y|3-4C`^C7X2kPOTRM)O8gZvc=H85oP950xYw1Bl?f-a}vX({@)sz5GSIh3dZS`Bvic_0MxhT<fs^dU5F=pQhig|7u-x-t=epm5P~osouP_8UGHy(|ut+E_>eE<-hp(+!@!dVJ>#6F2Ac|=P&JFov4Yu4wau*W2QS^f4cuVW^?nkr!HRVn1|@ddARx)?=s^1Vj}+KU0%92r>;~_KV-y1_kKmjwat0FYgh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mU~l|hK&&&9>6pp5lJYzCa=Deu%sYYTlH2q@<9?I?s*nK(1Ht<9JnwJ!zL+~-PfY)-qPk!z!Blnp~2BW28Rz6OU5Js3Fs$J(aPzkLy&|ej|&Y%m~coax>Vz+1VWO51FD0d3$FMe3mX{(G??JvfrE<zmP$m4F3Q3KiKy=^7t8MYy=Xv#g$F4kDSa)ju%I9XA}IhU2DP5*Q9u}jIwH_T6LKM0JxldqBtkAUzm5VY(y}{e4{eW~7v_#LFD`stH}fo$`ekw!hvgWOtFL3Tz(T=;hyf7@5efuYA{7b>3`6rm7*x+9ge0k{;uGPhh>DlfjM9P^OvXOUO=pZy)q}+^u9oDqM#u5=6l@5I((Ue9KIUnnI-WCEU?+JT3<-n_V++EC3`641;xJe+hyX2sAPZBT;>^C0s$Y0{_hO%1C=`v>#G`MEV|0I$#d%2!N4?LBk`s;GqL$rXV6i$WwjyL9MMR?g+n=E%;Yg2@N|b(omdGi#3r)@6$yH3AP8)}wHyjUUkiv4+9;!@4v{l>HTY=%3Fp_|R&xwS86A7YhIkB<hKmO`QrF8Qx)kvaqTRLJY)z$TBS*FosmG?JU>6v^LPDTg#a~ngZPIgfhC%GCaYEeo?ay%_8n<gcRHrb$)5=la345v_26fHnGeU+@x0;y4imW=jQt)ia83{vjG2?{4e`A!{Wn=h=I4NKdKRYsD9M61ma>%^b36}N1(Sz!?(BL8S7lxSjE%>MY7Z%VJ|CmB)L5-~@gdg*o9cb)uuN6|zhUFDOf>0me#`<2U%>3R-t+9xW;_qVQ^YijgebTC-YpM1u@$1&ZNk$WA(Ft+sep8rE+SLcMVjz4ATz4DzOCLte~jFf2m=sg(FK^zpAiti>lFT+SmiAdM4=)SJ<w|6h1dIQP>2N%l(ih}_hOo%KN2@@npuuPyhpdi6PL_&iI4JZ&y5I`gnSt>YaK#>p$00F|}fhB-QLKJ`k2Ms0&@W6qDNaUbG#6krJ6eL6zC{cq55)80V97L6ffQW^HMIgZg2M;7bfG{C|5*fgvAW$LzD2O5sCPbo$g~Edd`m3~C`L{bVt6|hsd$q|d&bM8@aO-pKHyP)4*{)~Kx31f)6KOH0-be2od?MS((1$|k&+5B9OT6y(#@zhqD~S9YCM(Ii&hb3$#Z2XkAV5I2obr1H!ulNGKu@m9yC;sTzn5{wbBE1OWJn%G2t?^>vsyA?up7R|RwO0up!m@mIkCILB%PiAIj2>mixDa6i+roeK+Ee+@0K^B-s&|Ds26tAs3(@m>rMDv)4$_4<b*VyghYBQnf895<5C%#y~w2Sunh3foD(ryj7s4p$3nKfQ*BErS2YpY)1NtyeR8t?dZV!^;e!wd3kTA2soW*4@W_E{lT#_%eydiQsxj5FZ^yl4J|ZVZmI>;0DhwLR0cjWp4hs?79ti}9+Ff1<`=#L`gNoQ~e)h_xf|PZwWX1rI1{lC3k(M6E^MpCC*-ta$AfMea$T)|V@cOyWBz-m2c-CN`W1VwP;#M^N%2SUh6Q!VYYnf<81B*`bs#PJu3YTj4<nd#Tyv`W&JVXeIXXUK<-f^<2sXFF|%<#LD%QX;5evw>t&*(CVmLJUw%|*mnU(*|A%=t@nw&>hv$Y33fqSMhNp7>LbOB!{qgC{h&D`@BIzAb0n9;BGRB5y12IQbGK#VM@69J%3L8nYjFBE{3ybi&wayDM6j*2kZ@=h*HY=_zkC()y?9<S54|AyPoZ5=975U~l)_&*JAcG2{89zAK}-b@ew~^p8&IdbfWtqhk7MW7XqbwMr8w_^c7GGe@^@CB|ZABpHX5a>13DYZEsgv+;mAhLJZpdrNpoI3N&+Pp-la#x~<G5yl#frHhvlrBY#3dK8V6lAO=^(c7`}G5~QT*!j93ujgK&v>~s>^I<=nFa^_9;>7c@%DHDFwX+fN)E6&obsbeEPO2u|e{4J%4~~W@MJxGe`E)y3@jMur(t411@L-wr8{J=0msC(Ez1xrV8uN2u;*;&sUNk@4^C81Xp-ea*o%4<GHyV$7#8>$&oeo|Pp627EBqKSy&cTUfODnwN>A<L<kaXx`qzPvY4~)kMli36M^7AxTx=m*Hc=9YweG}#@4;QC~I2<%!A0u=2@9KwXJT6SX&mJ6!b5<%YMgF|Z^#A9cRZXe+3E4Y}kGwtadtT}b@4>u<=*jG4-k$C1%(cd^FqQHcC2OWV+9BU-BsxyoyTkUh6lbaSS+_9nS0<Tj5C-W|b9o;`&&k+wJhV(Z_Lsbi`e4{eoTO*kv~!N5HXdyK&GR%?M{aG*>*&fyb=$+Vh)OvLdXnVXfD}(f2*yArJREv}Lef>an-mv%;p#`%b>+9X?QE2ciT+qCw^C=<M_)|Ioy<L&y<}WWoajLx7{25QuU1=3n|$Bilyn9H^6Z`iBI!rfVs?Dh>lO3$H0+-7RJMl1&YZQ+{+l2sUdWubGWm*HlwTsWz;d*!d-}cdg4w7ZRlROwYNl>Fm73@cCbN}HUCfB5W}aWCn*4$>4fUYi=WPmS8n@ncuJo?gJ}J|*qtP5+K01+m`^bE3GdHVN?yo7e)is*iK6UQYwJXv}Z>Q@%o))t1DsQ__w8DNFX|MGc_xli|KhH9ajlKBYTw9`Xjf#j#B^tEVA!_h5O}CHGh|lQ#6z1JcyrCbe$4rCiwdS&(_Tuhpr#iT?5*YLM5sA-Fb?EJ9O%0h-m#(3@PYq1P7^J}`u}j<TCshaMQ2C=es1DdHa1MGN1|S9&T)+Cd)XN>E>#eQm882^^{8+ZP?B*$Bt<{Qj$zc~G6^p7!aqDP17uW%0fN7kM52>MTjc|%ceu~`CA`90iO_@-XqtlfNCnS>0K@LO#ZLqcpj3$%vQnaoXt#8$0SF5{rcOBJvR=)DAkXTf%Zecv16YF-NZA=@W4GShRP3mP%u#*oj8y64nG0Oh#rY`lzNEJt3|I*P(YEE!yFq{KcBwRe1+$B{#iE(}1J(v*W@pvhNx^PZmv&-=Ste|i_I-ZY^<|8D7QiSqW0%2TakTf4o2#5pHfS4n>SRS^#Do*L-&L`cna@x)h)uM-vkF2MabY6|Hc<GvYXLt)YEBg#Gj%T8sSUma_X;{0y-h-ha=W=z0PPxWUOAJ1Y8h2L#1wsLa$E$n$=!f>I6mgwxUJ{!XyEfXcNEc(CKdBQM;drcF56f7GYLskjq?0swj_3EKD(-tI8*Q%N=e{mF#*U^9$waeZ8xOQWWn`U(nME?`LV0a6{#P@J{Gu9`P9>i6m>%7Iq{liT(i<^A!DdKQG{$te*n;ktRGB0T3bBw-T#&rI-!R>L8NJhXB@7Z%)CGtkDeBN2C$)v{>d4o6YrVP^p{Tf9?(~!OiEFM8FX$@lZ^?|6w*2$6!jn8c`ucO9yUuy0s?)qP!@ZT#KcO~jGNZa;$}}rId%tBgzeY^X?401*@XLP8+I~Z`uLILnpB)-nN*-(jLMRz*m|>*Xjpg5XPKcAC%unR|uy_5EUi<pzr@|wbm-0S1*{8`M*N#(a2}&f_J9}62=H$-LLkaBseC15KPr1|!ktjlg2!(4)uMy>cjrD2AdB;Qdf&(R@cxx}O49H``+EB=bj<rvWc%InWhlgwN)OyXYL*weKUWcc{WRjK2o#l65E9<Ls=VO{<K1?p^W_QK~dv~a}VR!Tsq+oJ_ihR7<dI5}O9ZUEI0u(k7uxubuVFLjN8whAX9BRov%|$(9cD2NNRB8@zTi&G0W+nI*SY(pM0vAv7X;v`La8>vyY^nG^Pkt?`%X!(_x=Sm_yg;T&bfCu-Kk0G$$-5OzqE_abirF3U{P--Ab*kMW8@8qdp>cX_*=D^@T}<<bNqmkaU1Z0@#Wdt=sDVY+X!4v>d~TLzNJ8ax1&!c|q!N{}fFn8a0t;T8FuZjz;VNjxZ*27BUF+%ScL~M9g#ZW;B9R9WAV{##AcEz>01YTi3K)PAi3l*EfC_~Pk%UMjqTJG8jR~>BrP65ZrxktRfPhG)k@A+`=g{F^si-KCw`HO+>*K4JZMU0@jCYLC8_|)qC!2Aq*!RwMJGwtldQ&zUr&jekl47B3sFajywKXgN2naxs0MkGK7#5RB#PN7EAd)0Gtq<hk$<|8`<fA|(jzvTWF+&MKMrH&60097i09_eqG8=+Rx{(80x-J|seRC1<?^sx83(&pdx&DkrWh*k^7Aw<;>J3LnC5Y~dKY)hY?ZvfFKU46GG!q0V%tSoIXZGZdE~dDvT;9(t0#vB6?iWXy2=IYgzqXLKzAsly{#4O4t!5djW&zzXBo>xeA{6s$&58%7?1?aa0L$2jUD*_7W8kyz?SNc0Yvr?at&9zgZbPRe!tZhiF|!y}lAVMe*@G*2k|6#hTOVzRjX&qne5OgTVD!+Mf`f@wB&9-;U!;-XX+=PP`0%N?yg|B^QJqp~d@L|ioI*g;kdO1_BMqqAdyk~Q+iqrdfPjm69&ykud@SVz@m64@Z&~pfsuQdy>Z?0&y*L1elJs?X-+CR#9bZwZlrd3~xv8FcMV)77Y>FUW|Hs6@&7aI}*JH&juT-v!0M`F~bR)cVLk|cQWtg0c*yMXq#C}0_%+Pl*B(1s{^W!uy(@cpH^zg*KX8>bS|L|IsWpA<KsWQ6re$6|H!~ZJSjQP=|{kJl>U4>-*UFOUT*C0xps>u?5H%)<*P(jHl=I%Oo>6{#LjUff@MH@}KIHQr`f~69>9rGyBOxLqr__IJ_IfnkOWF@aIT!A2FeS5_pn{t&aiEe<j#B)JjLM*Fa!d4!y-Lsf#r`$>8Kv{8D2@YaY(kAg|r`nH_B}b*8N$H2ohu7#kSr}uRoGb0<$8njBv}!p#O#FV)l07$MGaqJxLnbwN*aDm*q!&`!jxmRYF-#<iIA1VMJ!E_jrc~CphM~)n!fAYtTG~S6I7}eL>4GmRaPd0nER2FOXeH$T5n!1Y#V!iyU)04&rC%K$yN*bfz!1`3Z0j~M923$z;H?V%a!})q3(-u>DUE~HtEtRh?z|3(Whl0O8)5thB(<`<So$%*rppTb$Krh6cw=rM!*E>|&l4q+h;XO0HbEO4)~p=Mif!xh>76+qVnMT;&WWsxS|{nrm$s#K)|`6H<CT>@<ky;mVf*~DMXJ?O*Y@y>lsR}y9j5@kPbq@Gm}+yQnZ*1N@~D<M>1nmABWZ>wn^Pyc=3PIzUmHB%V4XEbF783=6hJNrVxFbu+Nu~z0j2l+6gw_6*aon!skPIiIS&a9AFm0*6NgA+X#FExf$^g}I#)5oN$~wl2gRlZB>3qB7%3NOG^78RSnD>iaWR8~(wdM`9a$6Um<NlC>dzQ^#FEFrw1?`1B0}ZUuSSQWT|>HX=%U)(mHQt*k_E>`@?D~a=?sJeB_r?1aRkIf#&r!X_rbM~$JItVz*VQ*<Z9naKq2_KM}(-7GC4qJBZ3;yZ+Fn=HM<ZYbsvZ@RX2_i?iS*a6)d3k4I2d77Da$S%Kov1@Kf|JEvj8C#5HN0q-2(z`4)#?+q$(@p2n4Oryl$brBN<rQ*UyZj}~y$nc-oZe0&3P(*mw7;g&b>4eG(uN4-&_R8ocUr|1VHVA5E#IM5EySiwymG^Ak37WIVT;5`5ZHz3g3`Wkl>k#GT^;bYqVo*>q2fLssJ_F)xboHXVFKfvH%;BaJ~aV>sQS<Lp0ZxaYlon4vK|94biV(ZEdryQ$+h)Y?!i<~Y)eh{+Hqm)MTtNEvkN7)-11)1^tu{-jR^X&8+Dd>V#N1#Y-PWUr=6tptZ%plco5@W755FR0v@nQNJ9pM23vaWQ5x$hIlyjG3~tGt98tMlA)_H7Th^`45<t<qt86l0MV_2Xy-!)6t}dJ`kBr~qhkDZ?KmI9OF>hK=~*4!F{NZE{$#WppQSx2ow<;xmm$Q0tknouS~Xi<3)g(fNeNIt;JV`5!`bU4rJ@3uTn|Bz<b$@{qgz-Ne^(w!7nQrBcswhWat-0<5Uu^~LR%__>O+_hwxNJcj7;R$7a?wPv21P%KBt>7OeqH3fmyVe3M+Ak>(Y@aJ1*KBpEM=OVC-vWw?)R4C>hEPN=Zdhht5qZ!%{@j$ZQWjdL#6|1C0re%Wyl?2+SPo3n<O9hwH1IXii=@i9_U`r^Uv(xbh;73+%th5TQ`ZkwXiml{%Zv;QKV9#kx6VTl=glm$Lex{#fG#w8a^7Jw2SYcw40?CrUc7zYS7;Iq{UU9%et0I{zez6w>=OCR4rFXz$P@uC2?Sm%0=G~KR{5nY1f%agLMds-hHQ?ZzJpU=%vaXWe<jqP+e>gD+o=3Hhh|XxL2@jwR!IRu-h<ZR-Rt_$9f=Hw_h{U_MO12B|nh2!cmvDz|7P>mJ?*-UUi&gPc2Fqm<=s7=?6Pm?nLyv=|H|@Y?ul}9>*HG=)Qtl9+Ax*tWSSX_2BTnCu&SSI%3bG~<f!&okZUEFxBT%^AK_KqeDyNBBs22!MpxrTw+&`}BuMof@0%c0Qh6sG~?|E-0*9*lu0@IXf&BFA;ryAFJ;isD&w^4Ax75RkFzF*Dy3n9tsG{$MY!*~1aQkoL=g|llg=G|YD$^khk3=S$W*VTC=ksk~3$(RCJV@m2e7i79cYLg?8l&pB2%+ZjZ6%T(*!>u+vE%7YMRI>y12ASzTbt?4m>9HfK*1zPy*A1Q-XpK2H@Kpf}<xC6Q<Gi1Iy2sd00Fm*MUe-zvFx@nTEdc*)*c|9mGma!N43N+bKrQ3Mg2jNI7Y=~A&W`$h(<kqa8M-%Dd;5C3G(YBRG1M6VPv0nTHp#C-*Jr_gf-V`wh2M<eQ(MW8tITQgmttafnYG<xn?kK3>w0<`hq_sgfO!>1N69%^l(n<Q>`*`diiSh`1)y~!KM4yBbiNgFtvEkjOFx$k>u*s&TR#q%W5`Q|pJPE$k!3s7DIC&1)iayygk<!1xA7^{Hd#{weI!>IXCJ;<7gIgQW0#B@JG_%M@dW;5-kB)<h$sKgw@icS;2;A*-Cg64p6`?e)0US(;*W^^L8+>mfyW4JhhR{rlS=pCwV^plx%eJ9Va08Da+c~M<EI|PK7rBTgYbr=@p1w%H_m(;<4W{knQ`JWEWTGEB}gQ67{l080QM*Ih!{<j$)6)9R818-qN^~z$1g;=K0X%pWn?piTN{Xfh=RjfVVO9ZE>R$;vxs1)<r#AGK*~4H#7H1r`3n#7T&W5gp+_}rUJIOd-ipFw-zvZh-GN~ho&MC4Penw>bFdLi99s9gplAVM0_atz8x|q8kiVVfud&Mq<=nj|!+#D{H3i$764M~4sgPbit%xK2Ie)~&QOU-E@}Nsl4cdaRc-AcbKef>j2>DV~v_YgP2knTIr{lS%2h#srh}T{E*+-KyxerbiuLFr%0MtlxGCbKl3w%$6%@>OOGQ(p#7*_JEU_?}7t_dXzoC%kE+sB`AIm(MFShj~=sOp~|%5-TF_t_kMzH?ooG=%(8V7FOZlwkO~r?2pv{-lL%XJCt7CFW%@n4!35(%)G<8YGo1mvd>G`H;O!@_C`vGi5HMyMv$(9Bbl_mHzYO-qam%=UL=lElbEA*cXNlgua5s8rCU0QIzWzr>Bfrp?a^zt1P{ou~nI(uC|0T)*nWs(=sVB!-!%8ln`};2*4Q(wkS>7(3z`MMNN6mSqlAD{AfBP;_@4qSYKd6)$m)w(H@QW(qDkQyZDQ4y*Q-wg-lw&VpYf130_W$w*oJV$X;`X?GDlv9H)Z1svn$Ej(e6H#LrJwH_vv5D{crl&n3Jz*;>(glg<Szu$f3~Hp^z?SfO|mQ=@~ziOu#%|4)7P3@D_7`dh4Tz@K9}Vw5Abi2#-%fcidD7a9UY>&5UjUNdVKtUE{HY0vAlq@gis$Z;k2_zwbIih*O+;*h&IC!na!Q&2WVPW4rK;Edw4yB7}XaN&h511YBO%b#vbB5(p{B66gaThaQ?90WHCRO!XYbYd4M>W6HC?<i<<6tRGZI9_4E(Q|gr-?92Zb_h(8u4P_=%iM%BI2Q3f{Zr7KBjS=>zAj0w<-CHGwUP^!4BcJAosNfZsl@YB0;zn08GC{z>Ie%Nzz0mRX--oo9v;-+t30gpGx(?Z9?ZUIDp>b47l*bnR8z*in9g&^iythD@Q^Q*mex@nSd75OoN^qr&dnguGm)t7B=IzOy%1zFqfVDQt?S8u|5`lQ!wdFZrK`zFfi05~as{v;gZs=$?GRC}@gHmMX4_hv8s%=1*nR;gt4_#wsvl%7O*-n4rt!>~MR#R2)w&NjirZXuDnhn&)01>T;Wv7x5wB0Wij_?_a4L$mUp8+9jJY#DmFy7pwO^E80e(vm<w8)s%XzIp_9^v+6%BhrqE6cpUPHEb$F~a#oq5xWA_<`XCqb(IXw&@ac#F33fBFy@p430<ZcUgqfK%dGgZHfQO?!fTn#Y$5kPRKtAyi81{HAX7N=PFD9a83;e(WWAnrULKf_%jgmh41(6=`Z?GL<2vlf?ufo(Y#NwN3fJQ$DELd>R>{f{Lt#_^u*C@TSDjY!v(wrDt@t;bF3l?jGd%_qw|@2vUL1vDgl<a>rj*2@{I*if7@sCTc`WhA~*b%;5oAGIMqfayh~;O&^IaPqubQp{H99Jjac?C^uySB!bHSH3H%tA)B5-qOao>Ph0)Gck~njN(3ZB$_oZtedV7jvTb@ygKJ&&Pnpt;aQbh7DuYPb$EOSsbK84&no$IZ%j|n0uzj|4GP6rZppoqf{h0}F!hE>`nPE6eZSZy&_u!dqrh6a9#;*zgrN%Gpgq%G>b~Vh?&Nqm7IvdUc`_T<wzT0%c@IK<b4&rGqaiI)l<hm-2F(HA6Jcx%w7X~;LWlZ9FYsKVIL17?^Gd5e}1YK2_1{Tt;c_8T_4G1Zeqv&qcM$WEUIovGsBodK10cBSxYsMH}pwrW#6$IWLc`dr;s$IDQzg<@2WTZqENl7=0FaQQ~gTghCe*8}3zaWF<!!18nezJgaR$=(A$l|x(kXA<4M?T`E*i0sZ?2Am`Nn1z@HAZnI&3%UP%PkqZI{?w=z+BpHht$<$%<UF7h%gQmHOWF3(pcPRY%+8J(o#MxijdbRfZII)ik15UC>N)!q~1>j=K_i^xJ)#Gm>te+Z;+||0w(46dh=tYh@O0<71%*z(aaoHw5v)+gf3f)!j_L6KBTykFcu<HLK#*JC{i0_@t1AH--N25^yu2813+iN^u1Dlf6_1P78#V0+uJcO_Oo8)0)XYcWj}*0B68E?mIKsUm)DM(WA?_~Yxy!^p1&B~W_6ebkbpV}2oRA55*>g^%XzV`g-C5?u;xC|qcqb4O%z=~Qt2^WMa<*+AyZlT$+TY%Cqb$Od)SmzN4}vwS0qnvnxsWXf6m2A9AWtZAC()W0jQo<yn?;hEu;_|6m1zW*Q)jU<HDIj36-H<5U}|@d~;TLpzc=QF?UYN%lC9$n(x+cRyPduKoR}Tu_D%G>j?se8rk~W7ACKyS3Lc2xcQ=?8yimSmC4*{MQWoV<*Z7sh-s#gAQ)ljF`jBfy?7ZoVzq-%;EHT=i1YL??bs(lmGsnn1m+FZKt8GH#0H~%A$SkxU`<hjwJQ{S9#p;B=|!#FHZ|^-Jm*XslJf{^781;3zOKGX)ByJ9E)vT;L1e1s#0mNnfG2fIs%iejYv$-BR7%$eH;2ob)r|+&f(fVhxd}$^k|p7wAyCE9cBT$ehuHAoz#mUoHC}d>*gUgBkirH=`Ml5W4Ak>><EWIDl+1_yxsz|r4ZB}|<}xsMEpRLG`WmIS@%nU~qIqb!t<8W84y*YWrv8LO*C=R%NH8X4U_E|pHClpIp`H%*4-UVYb^4kGDxeIZmtdIaQtAsWrtT^7qf+CW<3?kD3$B>4jV%toTI&dL;qs36Np|%vWfNbS?6RI}fJW0~Xuoq~(F*|u_R8r80O9)~1=8e&1a^v4h_iZ1V6z4v_EA>0+IEsOwZ{^@1?^s|3}S?j<(#7oDIJ)Olz)?yt5qQ~gEzH}G}z$JciFN;(Vci>U8<Gv4lX80Z!IQaCwfdF%BJ+n=>=Kgab<e^eXZ%;H(|t=+p)OQN&*c<<rMBOwBy-jh4?9ShfFP_@y#=hH2FuHgbKPa;#$jOv7OKx%xGIew|vnG+G<!3rC>sqfV9SAcft@1EkVOaz+p&F3&SSfmIg%22~Lk^gje-CKh$<Lv!pBcN8T6DNvOBlM0T`E9m>Jy(%(H7bsc!dkv{6nnkx<}s<@Hh+ag2*2k+Ya84>~9e@lP!StdPNP|yYnOx&G`?y?$zND{=|i1n*q)}AblP~%L4&u>!}q|P_p*K9^`0?uk);jbQOGsiwfFZ#1Sx!|#AEzPE&H7R|XFxavJA$Gh-=9Ww6Jf{7JrqFWJ_0Ah{IROrG+=zI9_HJG}T^3s6C14wI5?kwt2EWQDFgWOni_F8zD;x2zc_FAkXv)6~3Cat>H;kcNv*%COs-de;_IDqNlpwEM^fm#>(##lAU5!`ys0sd^>4f{(L0rOi5vi#e{X__rW0-aMK^zpF4{zd<B#a+YZVZ<bGX_cHFYu?d1j){ASHta6r%<nYczUN&Egha8Q&?4#=5b`4`cstbeZaDU^I-pehW(_Fw(9#~{DlD|2rPBQEi}!n;kF@kK~Dq>`$9eTC){01c<Ct$Cu6y@w-Z$yb_djPX*pJb1w#Q-VQZY_fXc_M<WHCo7VBAl8;rvn56wZpumE5VxYme(DIEDK*I{nBP6z!zY88`Jt^lmF;59sa%B)(>y{J4Auq<V%<u_65j`N%DJz@iVH3Br!3S^L=Z^SZBwAGK@Hem8X&}W*?dYs3j1dyP|=pbf#!S*%mdT9}7FIwoTW;5>xa_-!tf<<>V0WHqD$3)yvt<|6Zk8}vt9l*%8tGXjtV{rF8R%jPMJ3B2I`0-?f8XFd~I=~VxE(uf;0YDv^l(QXKR7Xo4rq7S;DpBTt|G<2J9Tba#i9u2S(ng`)7&468J=6;qe830s0wnBUoGGOZxnR~KMG*ipRN4F1tzAGw;VjE$3IPz?Ou}Son9kq=RLBJ!M>lW0`Co$bT1dV};WlzRec5iZEKUwpCbPf;-N}&AJG|s`pM+Ensw+4)p%h#g6``A)9>o!NSCbp;_)ZlFLV#1uSIVDwcw+|o@~RfiL-)g-231t|MmMxV1U}~D1MvqEwIM`<RVfIU={FH!W!GLv-hn@?>OSphP!a$|=2Gk1XuK=0Mr|+5(VA<5z19&VryZlfL}zR_S`$Q=;s682?%JW)150@yZx5jIRV8-txzPhzKrrthZ{z@84XXnjiyzK9gxAVDrp50U?bE|(KC~f=Q+Uq#?wuU^Eg0VFx>E*DW75J<#X?x*(|+W@E5ie14XGMPz@STUJ`E{|{`0HAzT<36(S~KTx5$pM!E}3t5lO@0N#x^zoz{(pdEX=;aUNzE;=GzRPP-x|MZl(~Gyin4IRF<-?*sNEN+);`KY;#h0>RK|)9lL`v2Zwe7bD3~YMo;Pq)3##P3NDio5AzrkM7!LBS<`n5U_T(Sp;I#-P0S;46lhM6^@QZ3`Ce+c9S0U_^UUZnPvQQFl@0MAt}#Oz7UY|8E4(&9)#5D3=!4FGaG0|-7wAk<RH*|`<$b8e5_=+MF7Ts?agBbXJ;_^qy|%sGVal|{d}o!?kd{{lHKllqD3`KQT+K|QN|ZmNZGEY2UBj}?LRMfn863BH6~54)LYNBt)zz1E7uyBt4baLQ++&aFsmI#Bloc^R37)_*Nbx<O-LUMU_d5BMFX&}XMnW^+c@#~&+#1j*(YMG{<>g^k~1Qr{l%F>5O4!Yn?0xKdoEn3Doszfrfq^Ja?1C6^+o%(>b1HgiB+^;goJxAZ?m9<iq8H?6_7g6^kh1prmpeY!9M<*hpP{@vfwyvd66JG!iP~{i^glc^vj;05M2F;2#}=_p%^MY<KUcb8#$Viwi47tQ@|FwKoRS66r;><<6GDYg}dwR5gZ`*Qoc%PBe6SGJ_QN4WKVJYlQS8r0VZ^+rhsXOsGM;qvUO%xfX+c~ml2m;HDjoun5CfLLa7BXfMBW~3M>t@Hq4T+kHx%WWS;_c7sS@1CZ*VibDKd8z&K=D>$uL2ESx;LBZ5yj1Tj0<v5#fPQzIQmnq7nfVqzBJ^>pduBy8iS0U`V@i3UJm=uQsvwEa;xgw|Lb5Nmn77HNXM96Nogb&9ys?qfB1Z-)wy#F}7?V8KZv&+l39d!@hJIGzHw>0r-nph+&1vxmT~3)7c*pO~R3HB{jfA2i^)T&UT6PRXJ2eKRmV*PhmgSQS_iC?9e*&Kzs%LWXzg8>dhl{3vtXhh<^QZIS1T-`RIcl9YZ@fM_O200iau@u@nWs3D)uf9>s;?xAqz527#Vpa2NKh=C5yxz%-XMjcqoXNl)bFKo-hz&;o&L*h|A^y{Z%isO(d>rqVvQtQ5EL6$)t+w)qmha^TKAj^)kgMswm>PIj(ip27IObi=CP#C}&1GCgM$$ObO^>>+F@(Z3Al5&0Dew6`w8m%H>(x6l@F%N%|om}d<D&6S-g}*JMZtEF^A>=Lr@>0H|k0%O>xxbbSaNGvz4%_n^gi*&Ki8v^vc<3mJ)m3INr(tT&jF~Q0XxS`m*+pt?^M8%R1K2pj#r_ow8(fcweh2)f!(xmfo(%9FZ4FFY#DRi2T>>#i_sl&5u>zSz;b<|T5G7Hw{#V}-KgiS78XRWw6gO#@XnMVxSw+Rd(NUo-xH8}w>l!u#g+*bz`c!JAwtDDgZnDQ&h^u87>|wc?l$~5)-Hd6qL{BUmh0-fb?nYO@5Rmzx&?)=2UwzAv;l+Z5GF3?Kk*hc15qmtuLr5)e+ynGN*1QsK)9Kvsi6A7295QCX^g7@HeKhp07vxs*iTv*0xEV%aLu)x~?c|3o2>@mIgaC0Gs(Tx%;8l<v$@IZ(f<BZ?>w^Q|%z7<XN)!FRaW2(0->kL_lLS6cKL^IFeqF#-b1&KRiPX@w`B`y$G2{htqlkp=5cT(79l!0Mr@!8n^0`?ZEPLm*T{pIB=)pA8P>8^9$VO@Vh(%oBt{tKn0YfRrjIXyV?)fWx($Efo3G@})zWkn}lA~uN%pSQCvd0v)0ye)hH>3ogFw_I3-dw+I{r+i)Bv{BZ{sdZMGtf)P1qD6&qK~niWFUAjEHrl+k_!z|A9w4MVB4mVuPWwN6d@^1fKvRv4af@=(g$Vj`5hXXm)M)a5S@pt;^YJ-T9G^CI*U1wW)L^KHfRkM5n`TPg18TugJdbCdtsN27{>+<?ZNZM$&o<#57JO$>HpuA_ogRVET55+h6G&_xfQV0C59EN!?~MmV0wKF#oQ5Zqq+1(7ln;FKz|zNpM>YmKPdjYv;s^-X>a!+12y57HE29G!96sTU3nqG>B9<PA#TLQ!_CKo+mb4D5?IiTo5`<fSdXme4^OrqiOE3wOb>AXQ5#0I)I`fc*4p(gI}S_Qrp;GpHPNyUSd0^buvdM>=^hLqd84!vdQi3WY0u5_tJ|$n!<=slKZP7MMw#v)nGf7rsADucC=K|?rOFkpkA743K^G$&5{KTi(~L&N-9k+em>Y^Zd8~D%O+a2;ij~z^pvUr3tpb{_)ZYbu0b^7q#oYOlUiZavL;xvOYP`)@9A%JX)49mc>H5h`R*C)fm&;m9w>wU(TI+9|<~!kM4^b+TytQXiO6BYz+2!?!rr8s3TS$fcr->xOFtINvjE=`sSv!Ih%q&mEgjA~Z3n3By(8};C_qbX!3+m-XcGK!G28>hT_DPA*K;?vJBM}X4Jw8kEaUIo4eK)@F-CdYVNp@eeVbnZA7H;qXG~FaKUpDYme!D)aj}?K~FWezJyZV2`7?`UFg+FDBT>Y?zh!Jnl3cz!sB|o?j2b{Z){ufD#_`Oum=a6R=U@=Cm>~NkO>5I(a0}dq0f(3}6$k{=hdJS}#aQ_Dy)|ar`FTsFjhvg4%=zWax#JxEmBC2Nuca}u(61A`%CuQ&xj!LkVX?P58LFHgHF(k?2OIKx`7pQeSi^Z0{isZ@NR+GGAZ*+f^@eB<)_umG;o2r3_cfD3wMan{iRIfykRXpL`iY;bNNRa|dYU_MhQv6Osn6L}lQVCZ>$N<Z{66Os{6Y1SeVE{5;Wqg>W$+d~izzkuI{Wn@s^Z@@TCJlneF(n}^8f2=`Bh`xlA|OvJju;dXeOu?ham;h||F0Y#otJ@dK=evURqA~h@a5KrSuKaP;!(dzDfl|Q3Z<i!H|Z!~In-Zb{2pG8;B40&u%J=%?-dYs%8)!Yt0TW0aV+%px8bG;T)D@m2Bs02t%6)tP$c`O$J7!}nF<Hq$tn|BxKb)?yl<?#ygVxN8qp}7pw+C!OhE%A7<>gQjBWjxq1W$9w#B1>Crf|;c1!}O3DC)UP&9baMM(aA27?kL9<Dcs8`o^>o?Rd46G)uJRwXV4;m-%3$!iWd-k_MtoC%54>6=A0wB2t$zi7rEHnytBYz#_{7rk(kxz1_F_Bjv2xZt(BzM<dA^p{=8`a^0Ze2S4Kad;kuLN8&0$svIo4DIxKnoQowk;7pI|9H|Z58cp9V%c&L!;QzK&`ASlB!x^botjkUa7SqTc)?DMzGXd@pmlXvxT@Vl_r*2InR@Jd0VsIYGD$ML0&^9#gQn<Qu_>UIE`~MUKU*a3rh*(86Q~(MUY19kSoVR2a#qOxxDP#rj%qO^IE6<vd8)~-MeL%+)h7LhP>h@x?m2?Yes=eU0K)jul$%df5%|C)D+*ZguIds@Eq!NqSLiKuRAfeH6^qky7*y|GyPVzBzQ5pS0Yd7ak&c@0`IWn7?{%k4{zMU2AhEO?x(v&K(&@Y>kMaXxbxll=KybUuHvP_pNx=tUtgJZ!4yYhkU(cd0rJ!GFH#ln*xnNYDQ@NKRfBd5ByMRT9;y^m891@L_MJM4dxlLy`6Qxm1OlesTimNlgW=E?5-|D}Yg^cEX<y)CmJM)RsqTRQ;9Y%sZ&1@QAPzDbL-we?D5VJ*8(E5o$qG7%`C?3uY(6+>4PfJ!C8Xw{dy40M5Zun1faHVvps7t`t1SNq4fj@#V&y|#YT3scg6mY0}PO>IWZWxv3Z6>*%XEsNHUp=HWZ2n}5Y8ey3cCNKNO`C*A_Dx}=Zis4Q6p&iM>kc(!XYVR@Luxk<23hC@TCiN8atwLJ8-MDnx?5?fUgF06D8*r-gxn-A8sWGp?pPAzEsF;A%HTvp51q@xLBI~{=|Wg45tu}Ui~C2(3aP>O+YUFdZ-1ktMVbw7kCX=jQMXFuO46Jo8;A*c;Bag>+Crq&#sL`pqk$q}jpLaahboagGJX1)rx{c%s5NJ?av%Y$S9KiPZ3sh^&MBsiz_R$;Qtw(c-WSh}*4iqklYg%ZbDd4$Gou+iu@Id3%CiKws1ZG;`=F8*YtQ1-Fd{G^gOg6SzX=6D@($6J1`Tt8B?K)?@g_cAbB6}ORKYjRF{F`dT*1YTf7b{49yOEq9UoH2(&)6j-bw47^awK4T|ifbEQu>A1h1i#!zGPJRKen})b+_$`dO4)BTFW5oJ2@!cm6k_(U-o9TPe3m7#9NFMIb=ehrWHJtnh@q*x*LO{DKz~1g_i8V&~#xID9)fIRYx};%?80%W&KMKG4uCL`%w%1rHH+P_!S-CM3VdJ-Q=KL?*jL6Pm-(^Q^<$%W;XkbCSqtU2L9QNfiB;H6+$Oy8_Ghhf$3o=h}lUbBeD!JfjZINngI(>9R5nfrGkc2gicDbhGL`fk!8;QIk~E#jkh2Y#9VkL>bxK_|-7?Y5!u{(6`yfW~iX6C67|3+mlqStJkzxNsSHIeV|8&2*(>uFhQ1RuI9Y2g|O6VdS4-#K4%(%On7kvf7r#jJ0P)K<U2=rv{Y2r4YkVhr0F!kg`bB)X?%4yqnah13bYF)y6X(UknpP%R%Kzg%D3G_AhctF4XaRUfhcBx+yGgp=nA-!h7AukqyJ@x9F!({a4T>pP#G;X>c)$>4cpo{AgPL<Fdp;g?$pc1-Y?NgjfBGLm(3!$WYa>%!^4Oi&ZWgEil!7Zgi?fqJDMH5IFoQ;)2VZ>zaPXyZ_kt&vulz;7KQB%ipE0UDi)}aR@@D8CJLRx;D|^aIRZ`cK`<RUUJ--*3s?t-&c7-qIE&ijAGLV{c!vN764`;~vn%Dm!RAa|GX^}BPIiGBH3+ofUC&!qop(gEWPAWHr)_*pSsXLISvB_VK>=%l8uP{iBd&l(O|4dA6|ut(sD9u7hLx^S6fCpqD>zxid%XfhSARRzgr%eYC_FS7W7cJqZ>s5Tm8JXkQkuOuA8#@V-b6%11Q8W-``$i-XvS=v$6L)bVY?~HrrW@4?7+x|)t49qNE&cDwg8$cqZ#o*p1M>Jl^umVY)wxe&LVUFqfsPtM>=ZVz(}WQk+u}_$^yZuDb`d>YTGe*#xo2<sqO=#SZsPO8W2h;ocPg{%KSzYnes7Z@NTE2SeeW{e>bTIIeBRemXiD=x}!iai$Ac}{^!jA)jzkC2GODdFl1^dnAK)U>S~Cs8eO^YaHmk_G9rV*1_5Fa2Fbrq0VXkI3iMb58iB71dlQx8Bw-Cv5uLVhf0=y&T0&a3h}-D4A+(_!D)?EOM&xWrB2_G#eWd@J6ni-BJ4inT!5?yzhPSoXk|Dz+*?l?r0BAQft5v4ID=azEI;ev>>(*rNCR7*X2oSN=SXPiHM+q!^q|?XzA$qR)5ZcS>w-id;{M6%D4j5*iLYwuMni9AQN;*F<Q#hZZVFB8s|E$|Q=8I`#ED{__Skr^&FX%OS-M?&Y-K&FLI`aNYPG1n=2^ZXaqpHk;L{gs?sn|!QVgQ@p6!_3b`%85*ISVk}K!W8!`F+X11ibU_fE+SbpIY=0-#e{B3W3Mshmoqz^xpFzme&Sr;R<w=4|tpOiYk;Z$-S$u{7%SK5usw*9#Xo+c5>FEO;X7d=0V(NaK$(8Q#?6E=l!OaMh9sr>U98UL!s}u0UC0*+th=c4F=wJ-?sS$A=grSqbP?(<lc}01bH@@@+}|23PXsSb{h&JxHYul9$bix&cNOm^Nhtdd!#n73cOm*{|*pS@^!<6_te5l+t91@S2(@rI2+tzl#?&0tNn()5f+^eK@mL)X3pD+>#XjSbS#W%K+4+cqe{N&l&;!#maa01K&ik8n^uU6Nc*&?iLUIOi5T1z0Puc@BF51PPN9Gr&6sAp@ug8KmXhoovstZcpvb^rNn(>c2|)GWdl8xp;VJ~C&e&_qmJcdIlLILZ+>&;cbfM;3LoNixN2Rr$I$WkQjPZkiFVPYNJ(RH_-v5vMvc_ue-lV?U9o7I<rEzWcNU!GpxYu6C?tqqynJ!r<pH>pvAvqObsukiOB!l!#$VRb}!skJX?;1M-fh#(oT$11qmFvMXazEXxZ8TSz1XYt$j!i@y<dLM9^;_@YAxcP^bFlnQU#Ur+^IH!-$&x+{jm~XJBDWI;RRf+Jo<Ke9vIanv5U|11yayP^H|e^nKo%qe4ht|Pfq(Qh)#IWxP3f-|HHVhHBUXmNnEL|{M<7C#e!VEoqo<l18{5|%GhL^j;W5eWJ@<6p3Ec5;iz@rkLNP?X(hzgG_P>Kc#J3T2)X$bp4$OK+5ute~<PJyYl-A7W|895_nqkx}$VGUaExjPgSsUP9o7SSV9D3)RDbjq>LzTAFV&7h82m0dKiySDqN|f?S`FH$DN&7CU5|8Ja-FH#FiqO_anf?**^GZ#d0C_vb%bHwq2)l>5MBd+Z-%Va9NaL-#X2KGpbH{$;ODx>|3RGUB6<pxvayY$cT)L`Uk3rNPX6Lv;ffo`RT>hZ!W6@81%b-*GxUH!6C$@|Z17k35C5S4Rl+1tpEc$H>svfNR@dKYvzPl9?5F`D+x{alMK5fQonOO$~oOpd&X+##hHFB-!e1^#XxiZg&G8*T)3BiVd==;(+Pf?h+Y?IMy_dYR0SJIt@Nsy8s%)W#OdTdOy{XPJ8lw-Tq^y+?3jKY{iqhG6f<6yt$&i_<7cGWzHk#gc;BHKa6Zt&g*O~3PCEC3eka-q@7DS!Cjt&|*d<<l$>gRJ2E;O%@RZ}Zyfoj|EkvIWq$$V4Y$LyU5c0qs0gh8jAT@Lr=qUo1v8uiE-3XhYak+IrsE1kE^<CRq@suBjs|{y#8|E7+NVpGAB$MTq<m8^Lkfc<TEY@sW!=_Gv?i60XyE2Jri)#RtkfGk*+dJi=@d#F!0FGX#Q6#_iLMlHKEOZ1x;dYX*?m!P4|`XXBv=W~)C_-Ck;ffY8X1VrA<}t7@*?w&{OiQ}3N2H_L8cF2@g7o`9xeoPbL_Z?T~T2p?t|Wh+-_YOqso!SAb0r$BMa9hsED|EWKg`*Te`wBo~<LOFW>d&EL;0dJw{4F4d(2~)7IJCuf)!B%n)OV|kR-i~MHV1<FMQw_xba5-MJ+19DVHp>WME<Wl`#Sutxj(7^51PxwmBaGilJw@WfAV@LM1N$`2AS3C-$qI9jCB08!P@GQrWbR&cD+!y|_7i4D8m{dv9^4(MCEgAgOI{$6>67PZ5aUktnfHY&_1tPI1x@{(tM7=SW3!i1FU^-+2sA0bPj}Qf7E{3a7uhAGJvF7X!J-2OT;3tHP1T{sg@l`d)`+MsITXuJ@It|OnV@RKa%&Wy<*8*n+G|13Jhsczm3u-|eknrb!j}hKwHk&vyecCbZ(bn-Bb9WxZKz;`qGPbpl@^(VOw_@|N<ixCGATK~N2wT44Xe(>RW4FXL8c@uiKF^MFr>{$src9C{KcGR%U}IlVQ>kw+S*Vq{II$gnb(EHSa?QDo0=Yg$*lu=2S%INGno}Nmc9`>8CY}pSMK+)7aJ^*mi}-CXjR+Ago;0_Q@r)41HGh%3}h?90<udo?^3k&qN>R#)|md~6$7UHwE;-2uMG$aF$2$M2zeH2D7(zumitOVQ|s*MdB{jPDVjxpJt&YE$Cc+2wsuIoZhCG?%i+P++gE&v12DBl@N)9R5(?9RsIiC@`B(144-tpa?2#fQNEa^`T0O@h(vpUs6Kt}fQK!rGOFr&P-|I9W`R6E-19qH)Lfld-P!q}n#HjQ$J>x}`7~EPtAU#Yg6r?D`X|Q6M`#^+gh@ei6Cqt82FT@g9e~)m&|3-Mn;}v2NZL)Vg`c3s<df=s%ouFaLd@7$G)SqPis70<zh?*(Z!T);W97m<Iv05hN3o7Ctpfi}Asd)zx#l^Jc2)j0MehiLfgfV5dK^hGgU4idz+2VXZTpD#?n~-%RLMZLa!DI&=hR{hl#N5oXkE952{T(@j)2fHUKMRB;=NNiih~q7A_k%E>EKBfBu`wXI(S?K`3Tb1#pQVt!|6cT(hCYit60GrumIxuWF%gumnEO&@@!|Xr!B<ez>9d26b8Oc&EjNq4!qTu27u*p(VY}-T2K`2ep6Z9BZ>YSQZdK-x#nd4#FH+N_bOlF~Z)Nq|*sCKHFUz~iI|3-U;ajG;fV`l@yb`nFKGxZTX9?jtPS_kX6v5o7;!mI|Hqz>k&Kso7Y7QoeM3=bgU!wmOyYwFG#v>s!Z5wgG4YA<ele+)0hnlM2GD+uGYb#!e?FxeBi-tdb=A9pfaw@RH?TReaqWPg9bObjRt_yh|FdUK5!xa!IigFKintaFV3=$kIuf9(kM{cp;v9IeWnYIF+PAK)PkeWC`Izci7@)PuF-O)Z&RIml-!=T&G_NAn$>lq5;3+Kn`y=)KMfgMiRC?LdsY`|KC@9!W|%yj04d*C%MGq1X`J9Ga{IUTU=-_e8#tix1d@6l618sY5gzF8&dTC(#1n@Y9Hi3AZq&bZuJX8{dZ<pk=(INaRa4jX-R1|&4FraHDB(V^&z;(v<#uR#C>Nf(O|2a*x2aLGk)$R$B1){$Aa(Bb1bNmb;;tB11)Hp?p4m9m+b7DI5^Md-4B$zjkn5Ldu)r2*PlZ&R?jKo7Rc^FCs;0;?~hw;EbzS6dD!{Bmoybqt5NTDN5Z_@_st(oVMJ_BKVo>V(@=bf*<W6__nFLXaLe|M5R}&#t=0jEeqcWy5G-v&ixuZ1$#Fk<MSzS+O#4C55qldS)7nhUC<`cSv7AHIlaC9fvoom(xRKpuQ18wU1TVC>|Mdw~@XkiO77O2(~i=KnS_Gi4P~F+8?9sdV~1SnnfgSF+DQYG2GnMOniKS;8-(zby-JO7z|>C6KLLGlMjMNZOj89x(CB~e#=1-ADcP=si-LY(SIN3xGU$Yq46PH2uxAxs5GWxRQ_@vzoy%WT-TE=X-qA0ic+r^PTYm0Ja@aIF3SBsb$<<rLi^66);!<2LHkmIi0CVHwQ9hyB<U`fby{_w2^Kov^X-#cTW&+biXo<P&m`(b2eO);d~{)HXR0bYZ(x#~$M6o|w87jESf1K}Yx6s>n5^G^LSA#2Lt%r$Be=*&^D=RS33O&C(0UjnW^(Gp9$va@Jk?^|#_5~jDGE#p<PLt*?3TX)Fk0Y;veq_~k((mVDaUcg9OL)JjINR7F<il{(jcNWZF2!s)(4hHTHsD+IQnF!-!y@aFii-^ujJ?LzPBd<hx8vTjw9Wwz-#@kwZqxP70Qx>0~@2@U{s<(YI^Zr@wfk;Nsljo@)6-6ffNY<tfWsz#P_hFJP8tL)+VzKreiSznj?e_xn9HYX(26zX@)CfqT)loh_}l!k~*E+U2nV*6Tt``sadBSxuakIZ^;no^v`NvUA-?8J@(=Btz_?yh2`@T11qJS0o`#kld-P`X+AyvJ6)SuX|UC-5&B;<*3h=vkff6S@<d;d{RGajDzR843)0VET`jtTBQgKLn#pRNhG}vVox%~-S0JCJJy%a62--22fQQxemuYhz#a&TLCwGIMW?QZ87?|*R_lf=j3g%VNli0Fw{{kr{k6e?(<W5eET}ItVz+%zULmv9t$G~${hVF@M#V5f=Mk9g)IG5(kM74NN-!`{uD{|KkZ2vw|wpb-*HK{L2q%V3izf}oio^uo+RGCuH!Gak#fC8y_lG6YNXd-G5Ywhxo<$j?=caQBjlokIHodG5;E89wm7W;wYOG)ul_W5BNH$#F<P|EI-`EFX~g4tUVa=dvYW$tj(HAi{EP3y#k{_JL;f5RcJMKG;cjvYsL_*EMfs5gGZX<)zxqnBqGHwomIA=tM3lc>YDWa6v*z(|2E#V1u(fNHxOKk>@Vtwc|7A!JwH7|tr3NS*}5V5tULC+oV!^JUidKdISh?}$$5Q!`7Cby@1yx&h^0eG5i9&AQ^rqzdmFaT}zp0WzNbUxJfQyF06|_E1lrrW|YWjDp6IAody@BLR6PvHFrhM8~_?IJD^E%IGRzR53Z(Pbt@e7RP(qF$zDPF#r-|r3p7C$rihSDCaHU-}{fX>J$^6dj_B#;{fQc3YW|V59eFJ<3tk=y@+y}`fY|*wi1LFW>mV7feZ!q|AxB%fVlrbgdielPTc<2TtSApOl4hOAOh+q0Ml`Cf~oXuQ9M(S0Y|?ZyFgXMtPi50JGX{3e`2T?X7Z~7lv^M5FM1{6N-#4w3Un@XOMu5vHVC3?=Q9QBR>Ht|q$KV{{{3e6ljr^FJNnV-aZRKUh>Lj&B(`PtmbU#j1hwiYp^lXbC_R~S%K;N&Dqzp+9(D`!Lib{s^vD@wn0!w(g>dj*)xKQaPsxM<BY?opOZIbe+JN|6YE`S^h9%041`VxNx6H-Ulc6voDZ{{<lUmDAwnoVB46wcLhS}iu%t8GsA~wCR^q|Wl#wgkLG>tZ!dSO}ZQcXvE$0l}vTs_u?ays%$@R$p5#^8jNz*C}NVV;H}7cQ@yHE^vDy!xv?syQ&LZB0G4N)E(e5ekC6PAo@Dzl2_%t+`8!em3sR*Fc8mfb!OcrK;5!iGG%kdZ~cAzI(w9U;{h?bLN%`?e$<6hS@W{cBkZhH(o9wu(Sk6j=$C}fX2^Y%5!rpnGSg}f-Y&LuyDeyo;D+-OMo_$?x_dKROP!}k~UjAYefr`aRvf!thUNMB*oSxv(6U~*15Db-fbSGjPll2O)-Nrk%MzUj&HVuevYPOVZlH-Fv5uo^yNZQsAXi7YZ8pW!gi;U{W&ZJO()GO{^p8Jl0zGVG6=Myk|2U=IDSe-C!wwSUy&foCsQI_L@zT7H$5{3Au|+u>H)>-yV8b?$O1ctpiveK|5=ono}lAf+T!Z+Qy{fiH_Zv^`iC{7K=5LH06U;s6d*weZFaAVr9#EXVvL^4`T?WEFm-_<u*@Wie7m6~hBgYT9+jO!!2O|99U#TbU;%XcuNNt)73f3JQ6G32#RRMUspIYL<~4(e#%?8!f3oP9=vY(hwGFBsa{%ss4<CFCs*ig?YjF-ogyp;K2?6aDnA#52Y}F~M|7TR!rU=8E=S|)yz=vv?G~Hb?wu$Un19ASRev=t&M4`oKmJ}CoJA^Y3KRsAUjDgLb-R1#@2CAb~={$rSuG5^c1EL^Z{+MO#`Y3;*OmQAv0aJLWdOoi+LwL%$gE|Qz8yAQ4wxRh+Tmpe61|S2QzHF2AL&nNzLx;L7{g;t<7B5hq<!4vx$pRpsYAd2>;%3QY<ZBU<eYOvk-_OQtce{C@RG`?Lo8w_OHygCSkjS|JStYJyk3kI{5naN#f-C=S_^q7u;EU7n_YcmzID}b(^ySwB5Xb{taOokQ0Lw7on8tYjK8vkBH+>ipL2MoHxTs@%W31WlgPDFp35pQC7i%(fA`u-5rv4`7RQL9ZhOzcUQXB$-2h^o0%n!$3Itk}X1s)R@d1flRuG%n6hwuwr>B)?Lu6BWQ6n(E&ijo69!s5CkN&N}DPC`cAL#F&`^0K=mtFns7GcswIirkc2gxpN>#nPv@X^xNoO-3YjInJ9aXzc>lGr1SF8!zlINsRW!lh_XR;ERAk??m9*E*qwu*F<^ZEy)5IRjG`Nqhw*oG+Fa=F@-&6PK2WfFBBk@F;62JOpyO06;VTfUcQA>Y6(OSCOyeiX|t*^l{>LH*k(qblpt>~`WQjW9;qnWUQ|g+5}M9*^aII=50NoJ$e>l^<l_Gg98@0p3-!2G4~^p(Xz#(a$^(VOcm&`MsR>SB%MX}ZMPkq;sgXg$a6$0ag2Y0#gM|wp(aUkrripdz8l*pTng<aidXk>Wp|BRA?9(FSHVeT;A6V74TBl_4RqRALxE0ZyuaC9K^U^U(UH5~3+F9R!jlPZUHFK2h|4UH(n|v>=zUs8=LcYg*!(2Mbbs~+Ot|$mFoL~t5dM2w1*3J<Zz+BzcgRq*DFB<q_1F#j<OJOm2_x>sC5=6qWrzXcCpy3yg9j9jHKbmcZTUa%Q=M%>0ltNs+*)0sRe(7u(>4_7v1a$G!bD5}Ig|V9@U0#9~b_W~~gB3K_tuG&&Fc0?|oz_(LnquI=aeDvG*u)idye$leS=z+_KoEi__FUXT?-LLuvhGTHLYLMTFDy<yok?pEVnAa0F8jrA=_Q;K<=R)1$(pe{pIZ!54`Uyev1SwUn@#+ynWZFSD6t9SEMwZDL|VqS*$_`)8_lV0c|-P5FgfGQ)A6bY4)f|9RyOxJf<b{mfCDUr_w=95qR1~N`K&vS8l*Y&qfp+yYvGuSgiE%hdpz#9oi{GH98Gk20%5uf>a}Bk|Mlz7d)V$%3_)h)$srXMb85lXV~~OG@TL|Ye^o1%@fM*37NK}k1Z+3#EAWyK(+sdh^BWnTW@H0~Tyzrg@Qru?SzceyRdyc<@*|Z>z`Lfy(!_BNmiZXskHexc+zM}B9nXSG3R6BQm0u4VRV-eNo|Tp~;9fR{gfW85SND!<%7u#CWxCdE8Vg*g!DbCKb8A@d3Q-08%6K8Df)akAMZCl8Kb3AxW8gSoDl9ErOvM`eEjreQAbVW#cet!6Wd_bH5+m$8dHnvKT_VW<Q9XMP6=^+8?={4D*MPZ1B@(fC^NA<O4FGbphNZfZ3Ch`QWlk3W|5RAW8iABMlS`yJ9xWu@keZs~4<zwyK`Z{KgUT`R?lV(%bgvH1=QV)Dtkhx+gs51<=f$|M$o<iK2`NaHS--*`Ir;S0m&*7+m|jJI7Dmxo<r|kQQ+4<Zi(qpFP({?CY=Kk=u1k%>Sp5md%%H5Tg3wA`gdHX2tLjj@pGpmRMMgh^NF)x>Ji5iCXo*v)GEkIY&#@vn0=L)*YJ?SVvCBC1R55pL5B^XQGcwkbG>fu?N0M%m3Age!GKqOPktICzo{P;jqbzFLo9+0;PvM%OZQZ_OWRNTq<?iN-WQB=`7p)NFQ*n)CiqLgYP|ArWomY^k()>{azMe?AlOMWFf**p@+X)WvPB>r>Fg4Vf@<O)E9-O>;vC8cZsCGxu`|dA0yfwmsXfW7I2~F>L)#YR@81xX!)j=mA+%pG?F9ymy)7J2T`(I!}3eaDA11K>RlHMVyk@A>1@ku>$rS2Pa;x+(Npx;1yvIjtbTICYT1qJ(Wz;z|$XvO|2=r7Y5Ng>?iut#|c<R1|^2zOi2Od=x>RNUisP*K~_XTcLgPNX5oI~Fw)=<sdHd5yw&dj!$(ou2{F=~IrGVSqnbq|W}wn(F$o%@WvnM)143e2xj;i;|!{n9xbRJ>X0(B?~TZKr(@Og9zz^5bkmZ1l(2RZ{>&iFNZB~#b<qZ9H*IEbU#j2Y-o;yp3g5X=o(_3G3k<TJv9vnIXu&OkSt}P+hAr8iD<wj<+?q#a8B1kSh`*^Fkaq&fzNc#IspyhPkBdh2^AhX-l>2kpt8QHiT)=b)yB+3l7>@|>CqL}V|p?Jp$}TRnebOS(Ft%{eYDWkdLG2=)U#qZhW$D%6DEO-!d?-_*xn>7b*F}QjUjqzO@7ke=tgl2(Uq!<d-K9k6sLI?j6>I_{QE3<`wJkc1jOQ+^huOx34qFDN0{zeRT<}_&C6Ujn(1Uv+ktjVl`X*m!{R|MWZMd~d2eEm94iiMzXLb-r0rf=C__HHYeOxzH*oDUubt_{)q|%msI&5DoDkEYFF+n5s<huG3p&zaPMZg9gtNxC%*0aO?;jX8BEHc_Hw}shT}!$z{al%T#Ev{)PvcU+>7aD$UqQpe)CsmE7AZ*D>!Q%gFn2M93rKgz4MaCYLxh@!@Asxt{??KYz>%e>+{geZ4q#-3u7WBvMnmsh$e>GlXix9qc_4;+R`hHEmV_$Ow&Ro_X1g2i8k$Mbo+v`Cl8bc~&|Yb@&G0X@v7@|w7JW6h{VM8>=JpCO*Pq<;Lx<szB<73ft~_h4tizv$qS>&WV`t?5$jaj?j>vprAQby<+uW`PGHOKdi9V0NvpCKn41&2sQIR>f6XtVK=;2Z0P3D#R!6@|j!)vaQ8QBDO0$_eP)h01>#_ExjRY*el5X>qWJ0`~YOi^{We}nH*W#^<p$Y~3|2puX-wArW~qMXqVW_Z}P%xx>G-m3V2v(x@H3U9JeYV}rLvSMXpAFQQxn^W=kIjAOlLbH(Nao4@m(XobdIf1{Nj{6A>Ah~GLrln%s`KLd))t0sW<!7iw3fq!|FTDxlYf>%AU7057`*~J+!fy3YHwnWpVuolwpm5l*w-x)+y{6^sK0q|9vQ!*rNHBNcAz*3Kpf<t)KnmsLmZ<us?bx*GqCVXcFj2g()3`(=iUr9E)~Kp6Kf%K;K{Y+_*UK(hYVq6@QdC2c_Yk=ycYiarbot+tR&KmXBN!2`&|f8|r57|2%t9S^<Gn`{7wE_5Y*=fVX*KYuZA!Nl@r7xE^%A+aH;ynl)hPhK7J4-LK);y{_6N(c?e<92ku38G-ZcbtttG|+s5$D#dZpbw+@fe6L%h=Hf6;2^$;K$um(HqW(;+kr4t%8wn$4yU?S~C;331_XL>Es-N($|%o{Rwc%H~)Z{)nh5_Le-f)C&|+F$wV;UmB`0Gm?I=lH6bMm!$8Uww!TO90)#7mHOP_R{>CQLB(G)HULgldbkxiT@R-)FOMa?yBZf$5gPURuRDV?B7gmt-SXUwuS{9D$-h2LEBwT|+FEK}&a)eo7nRpx5#Ur9slxyx2S&87b3*Q``-S$EUOMxpiFOVB+OxmMk$gjJD99wcsNBs`Q)&Jb8p6izEJ^HLqc?ITs*|bE1CG0%obOux^x(F=G;{G3oUR0({+Eoxk$Mg-odOWg#Y(mKB8dHJ)jy#8e=|@FwG51SX;XF%zQ*f4Ps()C?~vSlY?r=@@=)PQ$#2vTT?|e)ohh+QVa!c_7bje!@4T&ezV9zhy_yiP=pJ?{L2301*eh_9TnD7@lOS->yafruNe%m-lp2sKP2w?qn8Ii#b+`DNz8T;v`S-X-A2ouU>Jp>_!ylGB2KXWefo~NWg-OG=ZUvLT!wpbEyif+v5KPgqm8ND^5#0+L{5MeUitx%+WHJ83G=_b&1E(MFX?A~hWT|RGZV`@KtVQJGOh*0)k<b3k$WRV(N!EPsB|_zwn)CLoP1AJQ3QoR{7oiZzMYAk}S8S^yy0qi(8M$7DjsPUQIx9}ef6lzYBdFxz;i}AL-S@>=fB+bvEN_WV{<3zv&d*UoLe4()`*SH#IO)a>ZMv=-<&n{|8mkhp4jRfkZ>?&}M;Ou!f~l8QLtSF4d?wMa`Pdr=>vZI_*==4zWdEf?ld(6mO=-5BLBpnhMlwIeo<o!t(I%W>&ra7t16^ZPM4@ZU^F;jh$s-D(^s0vM1$b-#k6xOkOf&FEMF_o3P*W4kE9itt0_+=^>&Edyo(Cl0OU@g!STMS5(eG_0$ol(AB;A>yx!bR>#t-k+1B6!=$`8w+Rzv}0**TuEChGq{^1+MpR6W1A&9h1lw2Fa@ngh$rsOD}g?mgUBs1`;5i=^g_aDKS84Px5(kelq@)=h@4pS%yfXsv?aPkAVM`(J_iWx8}O{LWTLy_tWKNS5g;aJXbCF)W@Tgd5@vj<Vs-426Y=WqCAw;fKZvZwtZ4J$ZLJ$Mi2PBnAJf_7FfJ_P|}>#*#CRt|B*0wVtHgADb}bZm&QN@kuw|CLjlW=V15|#`EWvX!SdKyox>K{nRUovyOk$9@}KfzP@O5DXW`d-3TOI4(0Oyhu!VKtl0!(WR<qnc&upT*Bkp=E<e>&1CA2Vp#OSeEnb&*-%#E5-4qH+>gjxYG&0F(Fib;6l9bgA7un(}R3FDzeFSHb-C;g#f_O6C4gHY*BT)As*0ZGDoSFiiBJ&jfV}h+^g2YDJ%Eai|;&ez%;%pG-#uL}2O)&S{I)|KHIAMjWP((H_*qx&!6({AN8PIwPi6}^CBTdIFlX!BRO~wXnGywIGR^x;@T6!%J*)bKL(E4D|sUxR126E5ThnmLz9g{d<$N1<%vIcl8od59v8ww265dlRLWZI|-eKU08&LVmBa6D+@LX`TBb~a{<0a%<5<1kVQ!i)S9s$6_l!FrTWWm2DMMir0j@XSo}_w1AhZRixlGj)aK1G?f<Sfept+?T6l;zlDBTU8(#<hfT2tJOww?-=NtMa@}|8v4k}M<QZ!|LeDF)VdnpgmhFR>$GXyr(+E@kxHQh%N3`vITT3=p2ze_9S@Kcax$lTI<KeqV!)_RSUxH*m1Gjxu2JGyulYX?krfZwZk;t{E?%!mU(c`=^^I_mKMjNX72>nT;*~^*+)stza*i%}JvL9?w$b6i(aGO#ht*Y#9Crh+zt&?pt`1iMXyAO-eKldqt{`9Htgh?M+Vl-6UsYlAfk$tzOH$cnUiLtILc`rMZwQ+I>zsb0L2bS0%Xom+#SSsQ%>NRgbP`DDbQ?f#QaKdWjUwDiVqw9(m|U5}Z?YUeC^g2rc_XlfEe-s9|A;r~#@BtH?Ds|A=&WTo3j>N~!+>EA1Ma4a4A`v9*csV;Pd5jQ)a{*`qAU-5mpB!R>_oD_55x7igxWG`uqbSHBT&`gV|5q5&}U~br-2CHR}x47f0Amig$M46U5_Ptm)$Jwq%aqfp@cW|A)@}QB14T4!U$aRiA)*6QOzdJPi=CEAuhwi9x{S*(~;D5+D=88HNN#470l(pwi)z-;f#Fq0)trb;zgiwGP8WwX~utmleQx5NEL4f)$yx_rTq=1GLL^->(C6a4lJ-D8GI6<H}5;2;2~v<1WDg_-DZ-S%wNWYZe+<Co~0zK<hD<0wKp1<Lrp0ShgaRv4-S8yaj^9<sby#Ts7bXLkQkqc@bHLJ$0juNv{*Pn&jhSu+K;1$GuSfv1)ox34B1`~24)+?F{ssOxgeeI&RuUWRVqwGb&Sl|Iib=oJaV43-m-p8va!4R=I0F?gc_^f<nhY3Z}+RpX{~4mFS2kj^K+XaoMr?bnYuU*Y-47@h7#hV80K4lAJTf`IAhJ=)72al^ZI7hc_jIsLAss}1Q%ymQadp^eXiD__2S?ATXZ^6P~j?Kgy!%HI~;R9n0Uloc8jET+cQO)<q(=9Hq7z^Fuv-ycSFlIr!<TG;&QALpdn&B;KV5K>vOr!iJtBiU4+5A05&&V&g+9B!oC?*>~OcV0tP}$i@57lPamPSE^^^MEt=M0pQ=zT2}mb!T~10Vk`$nvYh59d0sr38QLEpCdi{n)vK+mxD`;!-Aj1TPMq?z@fbvq$;@+J7M0W)Inj<&AU-(n+N@R;P0aYkDb_wqdF~^)bl7s9pN5jnWzre+xO-rKY?I?k*vpAhwI%@xd3WNAoKW78>hem^TJ@gWKJH|$3Z2XYf0ns?Fmc80d@<Y`YAZNbQmXmyHCT$q*Bv_jraAW?~z?(GGv!keNQhr5qEX~D)$LwJiLgm(7Z2y9?zG&9hj7^nm1Gp3q-UzAT+JjW#c>k|{6QenEttzbWxLloPTO%*9LUTrn4&HzWDe0)FD3q_1K5BbqAeu+PEl`=p?$CDNzql;}Er+|`;ZsKG83`Nc=-&a|AWO_3-9^s>8eYuW71gh6UhC2edI<_X9Y!S~a_4gKKO1Qp=4>!XHr@zXp_U!D*G0cI6CtlZQH2gpaYo9~j>DV%l`DAnE{Lc%!Z5+qmXsYt<#2Bh!`<yOmIt_+$3(qC0{hMfA8hn!3*DcAf^0%(&+V>C*O!)TJU(m(wrvLq4luoz3%a7F2goe|Zjz-84Ftp{I|6AVXwo-V)*ac==*&~_dCkQ9<LJM5{|YI|-<u!$goW$#0@SORUw%_k+Ddnf)7BL;y@!U?EiGVSUJ9s>#MxOu;d6PIi}J~UCFUi0|Fzw!`V@v`3}PD(HFlE<6{tb+o&sZMT@E_TT)-hZ%IZhWFhy}kpz7E5%670HA|rY_15w7)QLB1wf(U(tmrRlodP6L;s{pZSo35L#US?;6A3j$2#tmgz$4TOhn=m7E-IfHK7=HIKH8VsueA9=N)zCs*M{R|HqFc0j5|%33L9M#QIF)}O&Bu-_*`NaIrz$Z<GN|WOj_428E^&4xjroc{vw?P`MPPl7^5~?cMBEd<Y>?b-V*A8(Q-G!tsUU76w(5y#qK!-Y-O6r!kP#PuZYv8C0A3&FzVo4|?z(c|iR|QouOz12SmL8ZpK`_%Oa0=_k4hCCnWDucm;Xg@cA=k(j2w9>bN-Gnkg(O4($KvyekV9}`w{Wd39mmkL-t-H?2u!%MDm+fU*H%}9sE$J5~K@3$p7mHDW0^yEUw6CzxSblz6cx}%zO1xSZ`o6!p?+WwhoiB7S6p@AAtLbR|supxd=gp0tMQVzZ(#u1^j3f%jVsWk}MaEhm5_~XYmYhIX(zMty+@^1$g^%yf+!`7uTi$QnjO{nc?r*V7K)5VNi%k`Qi%;WiEIXcH>=t4!s51&P`YYdB!b`5lX9iHj)T#Vl&DSi1_SoH;l-ZfHA7$E-t-5c6rEz&k&+MB4AG$sPt+rne`GQGdVCs6{FrD7SU(|)w6)M1o2GT!QQv67)FpvK|~0d8Oa_&0H^gG7zvROUYZj9A)<!pHN<?V0zKVfP$-J45e;*A0>2~;)Zu#<or=VaV9t|5PnHPf2`Z8}{&q!u>D>kud#MA1T9CG4Vm#=-mS<f|Nx^E0ERW&uMHztVPT=RW>klYyN4h2ay}xW02mczjnHTNUbRq95T<9tn^#l`%x)V%Vx4o4O9b*IlBaU7P50w(3Kt}^=SI(|c3}q}Axp_H1-%%v`MG^mc?%^3+5OGt{gwqu^B$up?!3uVc2r`aZ%32I2@5uMhqDNkxch)*1$)zZ=Wu-U+F5FO|fY%cYi3@-Maj3rH5-O7T3c=R>D-hx+hIKasy(aa>T;oCPhw<iv&<H|{VsJ_8YRXY-9quHPSV}IHqaa<^YY3ztl$e*#Q0Nq#wf&=uygV$<IX`xw)lm?;8F8t`5vVTBE~b5&RVx&b3_4f1KOQY&^nVRZtU>#pUY?WhKR=}4V?8|ADGJgbTx1+KQ}3%h2N)V*VAX^`QRj2s_NJ%a{kPT>JoQ?p+vaC*c`M8!38HU&u(17F83?z@%`ONicJARj1A65JtRXSyWW?g~F%iyfXtNHgQf#LjjfFW0SIrG=`mhBe+L9w1-B516{F$HTb~XG`7RTd~)MpUOxdt@TaR7oqfaL`zm!}bw(&!U-z@|N|Hw3m(>JrCML_I5`4Lt;<#**d6GY0s}@YCXskklKq?<-~-tbcOq5m9as8L+F=GA?$ic_iLR_)tH{;o{hh``#{wGQnYvf0l%zKENVW4K3|kMc7P~&zi7GjbJ7ndeL<gJqS1qB+DmHhfPeMD<EOg#aFxoyTKE}G7tHH(TDbIChmm@T5ne=I=Qr&H3St{2Wjs*QUNG-E;*v6f<>IqbgYvov?YrKreT4z9VEdpQ!GTYI8a#c-h1)!AsyxK_rlm{63LjMy6<HG>=&U&o@JP2tz4z_6K^sDFd-P^fIezi<fj|ZHeIbQ8bq`+meILL6eV@nMi#kvW6xon8wO&A2k6}JR4~DP%*s6CS^H3_QJfc-X4%4g>YkyAWV4+?`Nq^>hK-BJj7<dfZzoZv0rYWxuYzsnPmDfM`jb=}LWUB45g90VD8A{9pD=LIG}<`e(Nd?ipu2X+4a@S(+!RkdKj23N38(X&Rd6LT(|Q(%07{1|9D`hpWI89{aU3QOg@TtC4})<?WeNrUos|}l(*(cccjR`OI$BL;^pc}qzyc{n(vSNK6Jr;R(A9p^R3fTzQMZ*#5M?=o-~(@28}?I`rM58ex8<C6J@9=%4*+#V(Pb(o|DX)TdMfHmeZAHLtu6Hu4FpR5@)Ec|{1IDM5+W1j08zM@NIi-k=|jOl=|gWFiY@E0{9i$bESubh6n5bRm)s!WU3>s%&W^~((Z5jDN4<{r8rHZ)&uwfBOeyg}bHWjQf{EN$iA~0!#%M{rLJwgmK3ir!GG<Y0b0dN`wx32Hj^$jZ*5+Ao%O1wjCS1l4vh|_reX<9u<_YVVF=2oA0C8_hR2v{)NG-xTVL6c*%o;OWxN}nDSmAk!om^t<oBdiMFm~rD>r$mD!TLJVOt&%Io2EW&#3X4E3cxr+yQD>ho1XX0V2<eiGUt3lp08_Sx1i6>bONy*2IpYbwojD7F&9)=f+W_*LB~}u0jbE+A+z8+rjhR9!R!#WF9HHW`cl|Qj<z82E`x}9MWDcQWT8O5>HoX?*VkV_3|TP#Mbz?>XC?Z$Pa^sUF?RI(OSdWbt;5GHF1$Z6^)2u`7hSb4FbtT!|A9W3US|qk#`(P)Nd*&e?`T?lWdP%*o|m?;J55>WnmRIMiX4l+wvfl;$DGt))aEk@q^t}HAe$)zn-+KNg~n|YRGz-`%@p@5sW)IVo)$^-{Er?*Y4A>De9(f*?NS6SfLm8w05x&VAWU-ZMuofv!Z0m&(meP+n&K)c!loSwQ|yz&>5asZJVeUGMgS+BNk{-n07?L^@FtU{+;1w$Wq5n@gLyD0Brqy4T-76y;ebd$Fsw&?oPSN}^xR|Lh2D;e?zh*dcc{JC$9K362WSQvyUfj|&X=gFx48iZNSfsVZ~%ia1{hS~!5%rqm7{2*3Z7~dt?Nz_D^|CAp7m4>$2FYATsobc%#r5xZiwK`3&RmkKB>CoYKRZ{QIUCHnJ4u-3>-2z8O^6FjgG%AeP7(4beT;2{IeN5ojqwP2OI~Ksy}C&0h$j)epc%-T-H;4c&bur7*cX^PM!yQ!t6K$Bwq6;nOm+UQA!3I4P<a6{l$fgi3=56nBOm-Opx)AE6BM@N!PxFiRssJ<cKQg%Zk@6{$p<T^=d?zx|*>s*Lt?1(u}-|E}6WBymUi?_PoN4%ji7=D1()yH)b@)zd8h?m57cDU95@(0NE+|U9ga{;j+iX`V7d?5&;Vwm##<G*}0ECKJ{YjsWP7099|$y^+Mf}bi93Z=Rv*F{*h=v@ak=e9llsjH6DJTQmE;moH2>>y>a~Kbj*YPdI&Q{IfgZYV}^XxUN<YlUK$JZyK}vRbGc6FKotX!&b^}ygDmxu&`7hPIp2>&Ap5=7NhLOP?ApsuU?N;1&2|_=?@|cSz}Zm2e;hewW79iRS}wq7APA%_bMw=pF@x*w3n6w{C`p8?o#)aiquhJ{d7%65q1)MJJ}cmo@BX)mbKH7P_qGD?z?MG%lCPKQc<NZdD>)h^0g>ae^2Sx<076eE?kAq|wjsYb&Y|_<fq6ll8wX0z`=zEmLWn%e^UD*7cXyF(d3tA#a)l+|OB^(F9dbHhWM{ENCZ!<$3=#Jns0lonD>&?Do`>djdAM4tX4JX26K%Tj9a^K%LYba}Hd&zF(!~}7ala;bYf$>@^@2-j2o51{v~0yPl5MPXYMamX!{T!Sh-0_fLGa}H$-FCitRn#nAE!z^i(`k87ZZn~Pr$L*jKpm?InveF6?WwpWII1|OCWQH__bdQ$9mD07GT6r`*^;tl$Fly;CGHll^u$Cuj1Q7&Df5}vQ1|?6f7FH3jUj0E;XawlA?&8l(23SAZMQ6rk{jX*{6TKz?L=d5K$)Qrap}1Yrufo6Y(q@z9^6p)XnZdYiC|5JBiZKAJ7>j4tNXhcShbbLo1&4UJ(S|=8mc-*C!4?If!yKotz)i8FV*`i4W|gF}^hoe8~N-{D$OZ0@VwTlVApb52z*BezFwJ;k6a}Vd_H2r-8Fv)5FJO({D^`mtO~RdnBYy3`S1gD;f!gTl6FuvcM!8hbJkTUoC-tcq)>kzPppgL*j!_Dm2CR_TlnHD#z)#9Xi`Fo#SFdl@?%_tD5ZXiO6+hzLwqai;|1{sVhW(kiEaSDgKSQPUIE!UBLGCjIIn_DQ`t`DJyTHH_^=^v;HL%5LLYQ;Dzsl;+Gqh&D6QcD+rdjo54b_6<8N~KgR}866ny;0&u`ZRv)p=uvF9nN*H5c?l}k$ctr52O5?ZQj7Lxg6u8L}nByhzfB`MA8XPF>1**f3cgJ_As$zn(+Ke)qR}3-QFXsyywy!J-HJ*4aho@<lVW>qb3z6#@K93xxfpShN!K!jk@j1Y!n7P@qE*zkBg_f&2(-=}dtxpnSdj7V4XB}Ceo*Hzl+|XM7Nm_0|Ov_u&jla}KBzaao9We?FMFb|`0DZv8$8426uC6}M7Jk}vb78Kb_7tN31*d5LB1pC$Ikb`Hu)r=h3ecJwN%p~-V$e!DI}r!QRqt96;sjSmzA92+%9os)r};2#0{Kr5%;IS{NJIIgFpElifjGzr{LH$NDP;BF|Kf|8OR$pkf+Cy`BAQBE6rA}Sfd!>z^NX6yW~NJs;cj#AZ+acYu7C=(;U2R2l&A^0s=+h{b1Fg`abA(o;h566wkk(5Eo|zL#|gm4Ke|Eerb|j}K(?GKA~h=Kp+;>x$qs4?uo$7vC%@^p0}WQbz5|OCrBt;%)L-QMzZ>vqiPx6qq+g35u*KI0eo!JEmW!^2n1!*xIX}0zbo*958Wp;&$%UeHU}QM4H{u|w7LtS?RJLwOplu+u&}S^96&W(6p{84Wj=k*`UX_|t>sunimtrs=oRYj_j3AjoUV{xlMFjQE(*dn<`G)94oJCW0njFL>g_Zscd-Ck`KS69Fg`}W`=4@7BTf)2}<wSPpBnU3zO6>f>-LZ6qriiLb99(!6KKxy%*_5%b%dZ05=gJ#G>$ETDZim9Pz&}K&F`sM*5b3I=&gU^Ez`9DQ*5N%SpS683w5?2vL@Li-V5!Q0aDZzlKM0)*VUh4XuEReR%ZoK6Ves-GqF8&_6QZ^#9ec&;c7Ce$Npj2pLbGVKdA;NQdRg*li#6JFKW)Cq=a2Okef1Rd9m4w3V_7)(r2>LkJ6bQ)viA&pVBGOMlJSkpZm0r>|9igvOdhYBlbmiqzE750avziGcf;K2EGcie?~<iq)jTziPO)@C!9XEfOd4>E#@h@Cj&x^C9mlEAabZ0n_PqMG7Qx$khL~tKTSTQoI^PTwbja%r*PuQ-5hh^Y_c>$;qL8iy;5Sa+mJ!cw%t!dQrM}&OEfo;Yli9{1f;eL9_0`hY=ALXgn$bSbU$kH+){Kspr^+Y+d`~hNgFtlNSc}=*#ZVE$A$25Xg1_|XB~!-Ly^BfvW%d*{^_1zeb-qUbj>o#WY(4jZRgCpedJh0vhi~&%IC`8%^>m;obPvkV7dIQ1>w6+NAxuK=*+i7i&VG4Fjq_MBiQTPxz8pp(-D_UmA)a^%iYuk+%hXEQ)H;RdeSND-A;#2gJV_XB2EabOzp>mcQ(F=_QAs`2gQy#CuO+S}G1awPkRJO8Ys+->Xc@DnA|xNor@(Syq&3K2QOr^j+nO~3qwV$cAc37hov&QMUvVbNoKP-ndFLK)bC@rzu)|U_W($w8AMl^fJ(b)O1Uf(YH##6oHEjS4M3e+XLVyS$O>anjysbs=$K==TTg<J<UW?~>rg$Pz?vT7&+1<S}rMIL_^{429076(Wc>`Gkgagr0>)4FYEn)!9;BRWeq%uYZ8*Qwcg#~YraMpy#V~8j)R4VP19)H>iBawEjkJ8P-y8{ObB*^!0S>LqLq3pMkcD2+!!uLq~CxjKY3T3TRLY9@bq)_sUB&_7;Z^}mkI`9%pFHkt8(;26g(;4+iJ=z>9NnG^5rgGu;j<88|{MMCc!i0$l3*SY`l3EGn{AP*fusZ+$@A+6X`@Svo#yk!i(;0C_+(tKPTxg8irtib;g})e#lyQ(2VjPFcmrubqyaxMrRvRJZ;@<1l;3G${9$=Q!wKp5fWa8vWEvQ08%uzRL%Flm>!?iN4uU6{Z4>tUSEWSmq8J*q9a?vC0=5K$VXm~iz#n#csuXGw#j((U$$FT*QLn|rf!yd(=SeQS&i!dIs<)I9&$K9P=q1%UthXu@IC}#H02s>iBItFu);PI_ZpwHk`f?b8L|MF?%p;v}eLE#swbl&7#;Of4)4|JpzAZTEV#j>Jr5)zfmF}d&F(w(RLo|8AdsojxSOuWkbT4JGq{q2${??&Q~dd8RU-{d0UE}6{;LK@Yl%WsVYuX||>LVH3Jzy$ac(3*9E^E7Z5&%>nwxe@`LaHZ?g-Splgq!0QeNv6Y!P?V{q4W1ga+PavASAXwLK*5o<ZH`~eg(~W{W35cuX(e?ceEcV^3o_jbA7MrkEJIar=n3#8-u>`>R5+MmIH*Ll<2byg3BEId*iasL1HsW3qHlf9mrJue6pK+2Q$$+ArD!LCMQ$f_<e{ylDg|&amudJFi3EPeaV+k87R{+<(G)MV)EsS*U{^Aknk7q{p!L9Y9E1ja0D*|NB7no2dk0t%N;pOb>6wUN%$ZDPx|l9jQ&6-|v~?$@1>tH%{3L0}^V5TY0dZMUG^E_v;$hL&|5B0y<x0Ph8Zd5>NG`wFlBI!p6QVS~NAbm2U&o1@2!ekv6iF)3^oKUdpHkAN4uXTz?g9-Se$}CSqYGKQ8fODm-i){)|6<x=YZ*Q&B*2$fV&WZg%RW2bqZ=VOm2~enPgC=Qo3FF(Wl;5qF(`(>4g~1SUC~bSv}pu~%ROBRryE07sX$Dsqz=Za#mq}#W11Wu2o4X06hW0o(8FJY2SIDvt9H$ruBK{+RP9tKrU%NDe>-l6!%R%80m^{`7{CM?QdQOGHZD(o83pA$4Lj?7WR(kvT9pNQT9=Axn%t2G7i3@oI~9%7eZOk(@0xpWRaNbf*R*RY{5*Ql?WiinqssCI-wwgM6$A))(-nGwgo^|&?>Q8Atv}2}+?ph#?xkDxyjM!<poZYk6aYX;M#f=+gI?Exf&w$ZRd{HM2!_&41E@7xSWuKiVe~t<o%O{CzhRuzIqmPZ?i|?z{({F?-QPzRqDTCzcFrC~`4I;A63R%QTVXo#{t@d=CH01XXy4n8|J2vVGDZh2b;sg??iyROYm2R4Iyontwz_v~<D=XsbZ-v{e93dLL)RpWb;o9m)6Mtr-)-y0!O<c7C~J&SQt*{K<E3<RN=NB)HFGf^D(`)Q7XZP50}%%3_HN*s@lq^XZ^yj@tQij!5{NWR_i;KOAOQs`$CWgGe}qkKjbKv$ZKcynq&qlK)(O4_#@*rI;7XnY14B&k2H5acfkxnr6vn8qAQu=S?<KUcI)yLF`sQ=TAC_E`q=2bR?>@%r(>@0+eDZ5`J|%rFqEh1kez0)x)7@4&-@;j+A6x<^+~m?Cd;WXavwn>bdVg#Pr|o$uIG>dMK;Si>QT`jC0EUIf0SYKoU>(xwPVLhwAFx*V)n}7YS}LPU1%`wt;X9wMBYn9Z|5_(??9$a(y{X66GD<n2Tg*yJnb}G-Z|H<`S_vaDB4MPmHcNbj@<H$BSEY<EC#_*??Be2C+w+1Sj1Ixv%MM5=+x}!L+jgw|P&ULzWu5aMzKqYh%IM^@lEDui7(6<5ZHvWN+UKJAB8#>^=~A$0D;<=k3EQWOW?*0nGuAU71V#w7w87_lyP!Z7p!_Q_r^`q}?Km0x$qz!m%c=I%dNf#lcb}hPPEFE%s-1f74?URrX=+;Md>di(MrCCkol&jPLf9;=(t5M>=Zzs#Yo|+T+BT(y#q*KX_?3D~_sGy-EsXNvGr;+z1xslAk&s{!)&$$o;BDW^wiUK$9oEOPpu>KdCh4iqnSE{_jEv)d!^z&gIORFn$^>d5bWkGtqdsjztxxmfGl^H@Q~Bra+<Hg%h=&mni3A#PSpB8*Ci2!Q&;*#^5q|ZthqZ`ED~wWpj87|UNZ&&bEFX*aszVr#F5;e1bd%$0V(YmXR!y~ao2to#nV8vP6EaLclSymLl|6~xCc{lAshgti#GxpPYF#~O9;SPEGij;^3zJ~ivMD-v5gej>Dft~nd)3qMU5zj9-YVkJTrda?hnpFqRn{{jBA#~{#%jiBejSRUC`Y6F9g-Yy514McNk$LK?f3{~qF>+z=|OTf^)d{5$Yh{v8QHqVu$&ZnXdE46I;#=V6>__O$VcR)i&y=?G1vG!$a+ySLOk7yZinmX!6KX!daEvKs8^aQLg+z0+@3nk_nW-;p1iI?6$VBIdM<Ig?pAD?#n^k=9u16^z-BzP%S27BP7{T49`ANKyDoJRGk4!nsFH{t+~X0^@o?xDUxZr1?ikzWO!}|uv~(bVHx{36XgQ7(U8K$~=F?I6Zg!M7I14z}xfLC>A;`s$5EEv^S_W_MN@0Vw55LXXZO{-*C{S+-I$D0zs5BYQZxo+tP*wwc;5;%FiJeGSBQ#lGb43{x+xpS>Ec6maaJaE$0PpT{Gxu}*&@JAF2#$za;m+#Q<VS`;@DjwAGz``G!vS%s&4ntYY8S%MXgFFy!(#IZu{2w{0wGnu_ot$oh_CdFjD9-ShJ(Tf*8!(9ooUUUS0jtOHZD>=_!qM?x5`{vwZ>9#C-fL=q_Jp=epU5o7Sl9@9~cnEO%NWAfl;|P0E~<jfCRyz!YphFdz3n~exFMTJv<*22?k|bpBtBr%j0({6BwEGVD{%$dy#9C+t{Qjla{#=2Cs{&kRZUSs;Y*X2TtrY&ri%Xk5A8=oUhtf6+dIww0{PBg3JRO15W)@^Xd@GouK;LU=T)Vss^8?LAY)N%w#ffqhZzXve(`Qv=}$H3&iq3^qmmaOk!~r2%FoOia}H|EO~y`!|<6F$|pj(97^HqU|h=e+awqi3X0bhkBSxm!(f)=`%;mSTC!-Ghp$FsqtQ(vt#gRP;hnq7(D}CpRTn*2!&bW(igs^B#sQL}GOe*x1%T-XGktRt|0x*jT_=!=*0hReQt_x5K8}L5Y2&XE9PX7Ul#6@!-nVZ5(hZ-sH%G&VGmf?~2lpa4RQLen0TNZHrdr|A6{<C}H1Q-Y_Rb{nTcdF#tqjgh{MO7E3_)JdIpsJY+zzU#uI_=>iX7s0+2hF!xHyV#LH6+;6%&s1=8Fr8r45LUhXO=*I~p1r8&$=)X#$|w)u1+*bSITHK3}W${C<6J$FF;FATMSKMUdk>j0kYndquITswl?mtNrNfJ}SJAH*ei7QD;|E-6Nep(LMjyf0{p!HfDJr^w`$i)Tfi{@kL*>el&dVUzeYswa(d^@$($MJhRcim#9S*Mbp%0?Niozae72GHL1yU-mTsO5{KIkAxXOBOm3VYIQQ`uTB2a%{IsyJkTTv=XTxzVTDlhR*#}{}?PN>`y*Gg*J=z(QiFAk*9m;UnoimMix@bAhQwgycuiFgc?M`BMElCwhJ$;SNr|6riW8<ki(yT*3IP!TvtMx&L#Q2feTEAD`n{47g6gN^`7DZJ>Fil51mm`eNd$t^+D9nT(_C%WM*omOE(;BpP_@FlpAni|bCVccQDP3O-XmA_cOS@Abt@m#Au7)LMeA!0ZnDgS|qCOWF&#0$8`m}XfFF^F=woE-)?)3Wg#?sQ`x%M&*-MjP5jl7~FqCmK!5)oBQK(SFMi%ao-*E9Vxj<p6yZzePv$24swEdoiZT5H-|)4K2KG(X}tW7I&iCJe<CPb|g{@y5o4g~MXG9hQydVX;`8U(jVkbypO{+#($8&l^i_=uMvuSL&d}gQ<wknt&y1+Iqf8!!(L=-WOEHUC(I^$3r0NiL^0eM{$GJVCl|5-0C_SeKp$Qs)ATobCFyy+Ii>s+SGV&J1%id+vf~nW3f2z;GoyDu0zl{(^x{+nj?6?={NmS5e|Ppn4w3fdVCIj<h<%oe$OFf=YrgwgRT^<*N^_AYmw6`bYgTA;-3$CZ{7dZJ#&^an%5zqN*dY6gWN#l+M$1g9?s=QAAayb54ZJDuhZv)GI}}PML+3DhNbDZ^-RZRg{0HQ%(9<5W~;>td0JNwb74&#j>C5K6RSUT2(!#iCpsBpWZzl0dpy-AIyh_WhZJI2A#N15#UKi%#??uGzS_fmCYb!Z9a6`9CX?$-=kF22b?aL0PPRp7lS0r}gbcbcPsuJ9qTxgQs2&!F7lhYEqd1da5lVN`^&35UP#zR-*tqmt_sW<dN$fq6*1NDrMIDq!2BfIkA&R9iG5w6lI8p)y&vRQD8PEN$5l2rtbH)L#o~ZPf={ehg9-}Y-ARv;7<l%TY9E}4#lRlJTNYhFX1<3JIJT66a49i$!5CTI00zd)?fB@!FodC_M!}wv6T1&vsry>fp?3M=BT|Pnm#wC$&%yp_J0XN9aw&VL@^Eq$L+9yS`0g)7Jvw8R&Z5u|fjq;)n9!ehhiUTex0o=BFsehC+C=GVbKXDUlgwcpWFSL5^NHaiX&EdzCcIXIg09AYRj(eE-OCsm761{T3kW76xOiYI6q?3CbnhtI8&K}9Q;>?sASq7y!fR{b1_sDi}Hiedqq8U=pcqgXqLDydI!l9Kiyt8HAC30KFB@#u4kV-9*SN8SmW10}}`@FxI&1c~{ai7gWl<Hq^djF1VZ})R&G*U5<(9EbKb^U??DkXc94|{1%#W`q&6%n5Xr+rV0<L{fV0y41MUhm<Uf6a2DApDdIO>n8yq2GAooQd=$X@Xr&?;9^=Rd!#A)}-8k0hn~DziI0l%A*bTz#M^BG#Lr+PpeU+WcTbV;of>JHUGS3K)7bJYQ3x&W*QHiw2uZo#Hun^6Cs6_H{~9R;e$YnPGHeuSL6^*NjP)6hy)6$E!aKawq>ffhnwoPi-?X?fGzD2<hSPu+(JLKY?BaiTNb<NMoS>;^HfnRjC-U^xPcaNkBjhknasIC>^!Ji9P^d?e<%~4g1V!LDg*xfljdb$G7<x2Fp3buj`>5O*By{8pvSU-Bl`k?u$GD+&o5_6aq=xxb%cc7hzlgNMDM&{kQ#!vA>@eoX}jk?0S?Y&O*?ERl~m2b(ccEffuGRv)*_BzVTzjcidv$i$IRW!Y?Uy|gT|2p3!TmrR%dmE9?RYxFVG*VP(hZUOMjK$#ybN^7F!;AmPX?a(CdbYMj2EUYDbNmCZ4I;KwfUE@-h)~Sf~wcVAjRg;bIh?O7|rM3QW_a9)5wdl27my+<jWO5D)t+7=T6JO@(dV$<+}8@S|8f!NgwxeM1WeE<xqwlst(5ab!ki#S)bKp_`;CPc(3zh#&KUcic*1AjY4{g6Wpiu|%6PO`dx=jq>+LKMFjsFL~Em3Dh}%i58SQG40cV8%Lp#FbbEUp2yfR2Ia7Oh4(^Xz9$QL36l3jYG5V^6$j9$`n-(*{>H(2Nay<;4XIPYKN%HI-`pNzD;3Y)AB6#^*t7$I)iHbGWBBcRh(;wuq9Tf4JJWFx*c&@=I}ip<M4l`djYL!wC;h)zoOqUQ0Ct0qOJw>+_ip_7p@JRChm_T(E681i?%)a?aL;+A1*-WgSLPeHM1%}P@HTV`qOb*LLW-$>DQtYpp_gK>=q<-?cK#Yfpqxvl)Rn@xC^*m|lIQ%!g1rdY(yfVoU8K_SZ$VIXFInRK>8%=m*%n3<@zC#V?lDJ*J+z^*jBkv3076(GAR@;FC7`gsMMuN>Y6Ogu1DsXNKHpKVeY(`vjU15UQFW8~o&)oqJo~G?0caT#a1~fKYUtfSZ7_9K4aIOm?pu^tlttBIDe}Rlg8P+TPbU?i(p3T~1g3tCGCx{YRYG%NeshR{C`nTW#Rh1Eh$@5?@H_k|h(t-cXu`&`g)lv@7xp^P9c_)fpHhuxxeA2W43|m}ak^bW0RipRYOO+^7}V*OBkes$Cs?)Anp(A`oc|%>%<cupL1;4X%FUS=Cyp2(%E8_dYr_?g+7us^7WzdU?_j}Q*76u543GrCLCrdfd@$cbq;C^8ciShCTLDURvW}B(J~peSZUO0Hl+}B2Vnd8_Ma>p0pA+UMT={R7oZj#P`8mB)Y8tO2nIYGVGLvw^j|4@qmFRag_ZXd=M28NkxoLLo!IM((Jk%kCzyd*-nQGC@<|aJ-EK{z{2RKmZ#D?uTIlm8Y?N!q~i(8}t@sCp=Ftl~Fu$?F)bL826+pl@}UHNrVu&G9bkD9i7Jph&zJ8%z#_F|c|n1y@l^-9OEWHh)2Wpa6A1NY*5`AJ9tqRR729^lOMU@lu&C!VPjNIbnA*QSr?1c`GGc>Uk6b4l^j5FUu!#dZPW&OnL(f9R$^ULAP&l2?#<wXT-McmOW)&Ne+RE-*eAE{SN~rQ<SG9o2C6#iF5-<xOE*eCc5$Y5zCZ<rL?Q#zA=0M@#7H4*`@tGdcbNf&+vaY`i;k9Fa8UaulL<0?cgwHs8IUS-YRNcu+`7I_$b{uT+5G{VPfgi>v6LS$k$xai3uH-GfTfT?-A9@Fu!3?oq*X-arPWEqb=z$6mm#4X-Zxe*#>1R=iU0biKkw2g0cxVJU<T&IIIF$^U|)LB48d)HuIs)}p|%te`e<R2snp&?ssN@Zw5L?%;<y*R^s`-34s}pn@+?M7lX9#Y~_4YcTF|`a_IT4FBl~QqJC}n%0K932K;G724x^4BEO2IS3M_x*%ie06bka9q+b#f;8op&*wiHLRBOzBFoQ!y;!VHee=A=J$~=%j>)m>Q=}&dyhu~WP72wDy{i4#4NuIT3qWFr9q`(=X-{mXhK%6U#iI+;nGv=TDC!3>ATPEi+m)`Igws0pR3xRFHU**#v-s8rRZI@0<+K<}lZoL*f5zn)7gdEQHm*j&a$3}PXOX^*sqO8?Q~h*%sDq9%8+gqWPVijRg-<c>=M<8qq8lwZ`Gw}jSzc9(P^Wtw&clJ>$a1~WpgCK5FPWa`ApP5(j5C0!Q=ON;(SI0cC+|0}os@&}#P)v-jd)r4sioF>#bS&?hq8I7XDxzufg+YnX@3Z!MzS+(%+G=L@EOZMIJx{8SK4K{0{xA}PLXjE!LVlMGvxWs?g#v%gR!)7h!cZ?OM)LR+~=j9o}sZtsLU5c&)buL!)6qD2s^ER4{?C*tA!%J4oxSV7k8L;7vG()!MmUp4ag^K0VAXI(#S;~2SxirdnfZwg|-T?-o{&>KGxYl$<f^Y7(9gRV&*cS9)M@vX)%ff_PMf21M?;_XUrrF-@af_S4^y@q@>JAw;VPUz6kY(DqWsG?vm;0wC75$e%$a|m0`}W&5tZx_9B)3>TI{MCZZWgDG&KH^Eq0cRT1nKthx_=lT_sMF_?-gg*}DpK0Pd3U>!7c$(kWH_g8f<RLVHcc-HlE&Y#+Wv<WY95O{v0Z;>EaU>FbubwKwZ+n%{XzInmLhfp>h9q;5U?h~qblXv{wBbU5HeIP6rqCF5a<?}FwO;Zf`(~UA<NcmTzqH+ia1HBO4Tw=}>cZM6a=Mz*mqaiS+m^R%V%-{8aqC@sJaSNg=Vpbj`ubBvm^)3w<RCY~Qk^^-xJ)=2L-Ipn<s#QQw^pR9NJNb+0Q~?YuF@0_rWx)sHDe*z>N2S=A5UPnrKyXNf?<LorKA@}|K9{s0J>jV&t8Pdg*1`&gBeB320Ru0u+!XB@3*2yly74fis2o+GziOvDoR=)t6lWz1@+GS|CuSJ2^jD&ou9z?#qWfW?gRD$@fGC0G$E(JEaT~cyH_O-cL}|UC3pl`zC<QyWakZs<6qJ6IFY0nXIPAX8E=PVf%*o_VTr9D1zh2vHv}3pW8R3}B4!x87R51N%%y01hjFMTAtq(x*C1{8NbIOQIPOt&|H+P^Yy8ua8?c7)L(oNLSWHf_-QRUtRT7Mpn9chy%6U-cryJ&92;3lfxx$44(Cx}u?^f5o;mJDtnk(4q3tW4!WL^(oFA5GRXxq;K|*m?HTmeIt7Hi$dPeuw}j#QI}l<Kq9*7fhokiWXKFWt^Hf&xZ)*vsVHBa7+(HI=xY>eD<Bp57$B2R57iS5KO2d^eJgi@obx41Sy;mbQr8Q{$Jli0~Ef>Q3S91!4n$}hUMeKk5L-BoUe9v;ce<ju(J`0Qz#iEn*uyik;{Qc!^WvtuQ)yA%U<Ali<jZ~2!p($FA)42OO7O#+3HIOkkUPq8WXuUHK?+t(Vc>-qGY%17sI*n$=dB&&*!w;cdBx6^W@>-dmGdWPY}VY{O1T=CO7{zXa4PEFs;f?NC>z?fnWN;7L$sr=G;(sVo~0Qa53t-elYE)FQ8Eu`vqN%M-24bI@S{hpHZxOI$(PI#S~K$D3mVE0xS%BdRSb$d&k>mH{UjTLqvr@pbCy|^8<ru;kMoY41|2Us0oA{F3|3N<o=;}E7Ue2St>lZE#88@PML*fc%2)bykId1R1B;vy0wE!bFb4hcawsXv$s7kxmh&siG9o;lJ)2l-@*<d>w>el%D2!2zQXyH0N=78z_NyG#;x3;5;}*(>9XLghVQrZX>eHqgCk94ksec5TQDBQD@M=n{qzwHh|n~~G_YBlL`IA2L*}rEj#gM(>c>|A9VN_^PcvjZin;wMnZ00k)fqy!o|-sE;Egh`1??p`ZK<4JQMfJ-57x`lB)ps)KB@6W-qujebNji7t<#zt4s;EzH#TE*2Jw+w_<R20;=6<tJdc~`3T@S_i($DvVLbNS5|3$-?zD;w&&I3-XN#aX_vW_w!1XnjVSMk%%wN_CB&IU>X=I`do`}Ov1}E8L!dm->6D?CcGtw!8X`OS*5y#ia^gGeIwSw%C<?8#Sxm{-TBFoNiKi5@fI9QRj3Ipp+5wk>2i#8y$SoQ1LJ&x0Ww=QPw@)xLb|3iv}9}dDU{n$*5%j$|s*4q5q0CE5<y)hyzcT|xjC-@l51uH1W3%CM(8c|mU?!K_@3dW!k_7;2~U@+kkwsUs!95qyL)#Bw2<IRL@q1M6ZZ-@s^J2)s0eu&X#1)e1sl>Lp+vRQrySJyj8b$^Jp-nAvj;B>J0vD0#kPLIJjJp()iWqSmj?7Z>;Vd}882U!vj-uxtH*sC5<5DRt4MI=d`FGXXY6MohK)iEbr>t$s1KgR6)A9IoV-u@UE*nfl{+TdpX)Q~IO%MroU|Ktu&>_#pWr(iCd^{39A2O8*t&wTw+t%C&VPq5TvxK1W{RL^j*Mw;6~%x*0qIU-6>rXrz+CnXYELGeSt!za0{(+Yb4Ro`0@0U^Lw-?-9hTEOUsX+@(bNKF~Pipp$IByX%&!52XS(0mE?+v-Vv!f>+x=&4+N!%1TmAoQB&=3!Q{c{;d}q6pPKoB`8vm*EC+$_k7S6_W}>XqpsQg%a4uGciiozY%&m0Al^yFxEc95VKyG`KK%Z!X6my4|vSJL;jyGP^T7ZOJvm$I!Me%EW0v+hsaz*KFF5z0SAO6s?9`uT@G8a_2k~v02r7NyV3~QcbU?o4*#v|>PKDItV4>*t${N(WuYV0B?;AAXfp{74mHXbVvbmYri)gtFT36gaclGQ0K}2XTnu}unEpQnw-Z6@IUidZ81noE8Nf0seVWn+UCrVMCTIczC+hmv6LH90Pk9Ag576|Q1s6D3?HV&N^g7Vp+1o--7^*`f-QqTH^yI5L@<tcS-WLP)pM0!Ja@z((LYn|HPr(n_$EV+*XEkowersF1VnuW8BLd8S<S6jq{if|1L@%05Y1)>EuUH@mW4-TT_^Thn=PAc>&teik-4@iI4#Kw-3j{@Rk*3YFIByas4R6za*FfcwSRs>SQ<J_8HVPALtd&0sMbqxGu^Z$8@G+qt0@G$!IX9>Uu;>x!*1M(IiagNBfB@3iic7xZIOws1q7EX2UP5g{2C@NJ)5Pk`eG99<i5qCM={f~O`;LQsmx1OcFZ4*KEpSNKUCqTH?yFpZ+%toxzyNnHB-WBLsaR%0V$Iu@Q5)ow^yIVE?kP*Rx|=#=bXm+U{quYViAbd^j-6(bMR5}INWs?CoqV#$%Qns}kQ@s~!<BPLQ6g0|KIzSPE*Oe!pC)cY*~CJSm>=nR19Y^N6HPgxDYyLUw#2k3cko!_Pkti;r4qbc6Smj|AZTRKH_JMrnL3Y1x&np)@U>;+%eNtXE|yw=s0trqqdu$-8L<<Y0Diz|MDeT1zb{boT--;R&8IwpFHSlkJB2^^Co8oi)=#aKdhRhgQB|y`lnle%^mAGX9GcTw?uuI{0WyTM7Nww0`*5Ab#QxblkfLi$?Hhdq>;Eg0)egr!RHZPUn!X$eR~4N$u7D@$E+9bA(l3#|cZYc|fN0XZr~QU|N2X@Z3GfGCwnhpj0KHu_0`LpuFb_XBV3Eih&XXWKlr6h2bL(SPE+GF2tAa=(Hf=hGKB8|WSSfQONm0Q<wf{0=+kq=6snZnn(wx(;SnwO9wJhT5khQEew*mT!_30X8oa38!O7&^*$Vt&QoFJ&bCx>%rX?HD8NMpo@zuFbIu-o18XW?7~Qk_aMPPt#GP(s|$HE!UP&`Yj$LuGwq7Ej|jQY@a?{R!Xhv_J|fg441I2C_r<go9Ex)ng|PVDW=e<FJeh_oYrr*gAI~$1=kr#Y=q(3-x)GNIE}ysISGF1yWNIGqCA1G3A&ZLxv^ef70Qzh66PHK^6-CEV134uS<`?y};+)a1wVA>3IWB0Y7g6{)A}f4rE8oP0#3h=yTDZ_ntEJEP*FdMxVVuG(NjECl#krc<x4KPc&;rsdAETTc`;ez`zo-11A6wtL`1k$L|*CvkwU;8&{d{h>G1&VDXY74XSEgtA|h@W5M|LW6?q6JmIf1Mm)@=V-47ZfOxIkQPYZooWGMwIk4!CXuZJ^Pgqnxi~z(Ja&e`J&HJHr)|%KbkoO#Epp^khoVvWw5?N7-Vtz%jpMaoJAUc^}@|i<IckeLK>h0c@d3VE>QhCy1-CG^-hZ=msJqhQ+AX|VOs6|@2^fZz*R*pMv!>5x1dksXq;*~5WN`^8ElL&8us7HgrSGJ7|ACb8D28VeHwciqT7u%vD>>?>E^o-FB&@NVrW=>N+Up6^DHps6r9-RIoyK+>0w#=~*RJ$&mZomCjlgjDG7TX6c?$h`(%Pf@WcjpwdQgIzs@O@OHjZ@7%otQpSynT@9RL!pc<-4ST8_IWAZ<AJT(5;jsK8oeIUAm0%D<o3Aq(fLJZUKQjc@FcG7~d&-W8eB9k1}aF9r3t*&>G`;!{G%`L<u0}$YUVhJeMQYoxVag26B!g7h5RAH=lbY+2ADn3Qx|dmJ~KN(n1#Q4j*kxz?xlybXVU@o`M#g!m-V)LvmO48sp0%LHcuMMnRZmo~=}S<PoMGy%Kfj8@;1Lz4>4aNP)}_FXv{j(vjbh$pV{Y3M7YAoF5?nH9kQRU&h+)_dTyuf8=zAg4pj>7*)Z(FvsLk>j<jtW|~Xoz>?<@e(wjhFUG!XmUjMia8GBA4^}`wdLIQ>;B7I>fwQj3&m(=rlQhHdhu$3{jmGVQ5UAiDi#EcLM{EQCSi&SNNiiGh$MOK2W&LnK3+~2$z@+#)l<^+HWuZ`^Wvk(=u{)I^i5}v-DA+~VE^Ck8d!P$x4RBuz?y3^HZ8PxZR0rs^j}t=v(6^kJtI-mfP}~dF_|HG+VBTidg3dqk(Aupo_4P!`fq7h>L13E3z$K+^5$F1gNirp=KgDf=?QGB#x!s&KV=hqbZ7#F6(vN8GR$UI$csaXTco!O+$%~RJ+SN&*i(bL`jtfk@zHtbpgh%EZ_NS94gY}0xq7lj{$S~+<)O4vw8YSi!U*PWJ6}~8bIQ?!j9i&&lR6zsFsRe08e8)!rN1?5;iM$k8)zloN2~hW0@M#&L(<+(f6JqRpXZ}$B<Um$G(Ria7f*||u^EzU<?sMloBCTNXXIV^W+GGg_Z7dR##TRtGKL-#7O8#DOv^o&#iiam!&J*>(WuX}9+6usUktUw}Q>$olbVngHMGUQjMtHP0aHgY9n8F(xVe(t3k^FnGnSCHIycHzjSultN96PSuy$@2oi23LH^p<|M9&l7v&b~AkFkSwXV`Xj{Btr76{fm^u-?U$7gfIGv)cbOhlFE|$&n&B5?p&ngkBeg-b=6ChFz=2yb)oh5x!=Iu_udJU;g@j#LnV4ttlF3dZ{H=kB_65cG(vQDOX6qn)#NEPG^|ZH6ZOKaR53@y;WNbw&6Z=Q{>&Uo)#pY{I-_7eLMam()~`<l#3I5N;$p^`p)#;PgH~mjw&79S{0FK?x7M_y3D%l*Z*}ar4=pt_6Gm+0mxhIoa+&bZzzmm_%;%Tf2F{_X;r&!V!O5yfIjn!%;7c0ojr5gp1SBuQXwu6G+KWa`L*Hr*s&_xuFMi-cWGbM0>Lg0Ek1ynSo_7eN!E)zv@%*t-Al3_J)9__C)XHK_YGxMTvy78;1=Kru)2#%Vzd(|Ru7uUju&1Ku0+1gUUx+&MFq#=+I#8dek+_=F9oy0B8xm$e+S%0Kt!D&`Fu|!H#W;f@iDf#lw7XdH+D^-2(3>7uTibx;+{q(Sr*R!k=7MePIFZq=e6a}ku$AFI-;#~hOzy-TAtC5$tD?<mXicAO$uIFTGuX^_9lpN;t>|b2V~1?q7m=YIxvWjV;A26`YE)4<v9{U-TV`myG1WV7q{j^y4n8EJ@+xw)5f-oNL9)poiplk<-|H7ZsDlSomCe6z7dyd;4`C-B3}W&T0qHh%SduUc7C|9G(}tvQD38-AqP5WOZHeaVFV#Ua$v5HU3>qYy1Uq{wgrmw3m3fxax$qa410W_weS)c$PMxUCwa->%dynvQ@={NvwB?NJ#=gJClcLtJ$;hH!4{(tM0m9_2b4z(gOmQtBrVB$q`=LCqAlAp=M71WYWDr@T!XgX@>+ZbLk6H7gW#Po{#7RSZ7l7C-XDePQ^_nUZ=O%PJk@JWEW|6ryb%1t!$OgzcoNh=w#P1CfGQ%o|M|-gsZb+r_>}=K!L#|1f4@QzWXVep*fE9KG(syXX<kowzv=_HW+D<QD+^ogVPSLvdqy>Bl{AT1AXTkZ<ZvNSJXErypOU>(Wh<=)0A<Xv#HyYbSA(xJW?RYK<lSAv0)>uykFov51DZU!3K;*5HE4d9@$1DY&FB_g0%r*MddU2t3A*Uo=nHe|W&}j`6_&Fh0BXJR>3U1C%8AxXUwiLxeU|3ft?BCSq!$Ol)0dhFcp(C>O_MI=;oMPXhs$hME%pVC@pmSk7PdYSQu9wyIzHdF^sQ)uL5!@R$bM^of5_dXOj5i_Qm9S}MXRDD)xJCJZNy5Y|T#BZp_(=lyN6W-#Ccm>Z5g+4I7NEOy)%Glb3cd)<N<8u)`}et+F=TOwqac^^c7(hN`iVd$39Rg3DMNz4&1=poS;~5g8(5AY!b+%)s(8Kr+Ba-ijGD7%PCbLe#N$DB8%EnM#Lz6Co7sjp3r=O`L-i&C1DN-R!ZeL)Bz*amCxYqvB$2XX(e{7Z9uzVG8;+oiRzplP(@(4MeV$VibQG^mBC6>(CVs%m?(wGhB2Wlv-$#m#rho8*(dtxzCp^rRsG3pVW*sZ;FR%870nE0lBlJH)IE&8;ERg=#iM;HQ^8qv0p}Jj%QJXaHvYbl>eOk0J)V|d%8}hNNSYT?dYLvQC%-sZ@N`SI0;JwUmuGm*w9r0`WLfR2H{NGv{Q3EF|q~es;w7ghcA-9h;{Zo|eExP5Vad4299(l0x?12KpCDB7Eqasl*4y4_!JByt7d^iU^G~SK*7S)22hJH*I{-t3V!+R5jNa99Ytk?-%E8!GnGC+K%4#*d3zkXPB=rz2QiuQ@EBX#P`V7VD=Cb9G+b?=y&GqB)Xp=@jUy%sX2%DRW5%w`NhZ$=K#e!UHSq`}xen*eorzVJ9!2Jf8HG7Rakc9-bIm{IQ>9GvV$iu_1%I0zfZ%)yWMWy$0WO4>Bg6zodj^lpPZ^h-+J7g@20p=IGsd(GC5N5d-)<BveNvmogS^Doe(TLJGj4v5F7#aTg!VzYS?ls>7#T1;Cp^pV19T?ENsVx4c2yH+wU)<8nAXfUgy44X7(fS+PH7K?tl>31P}p-SYO**e*3+(2s`x<8IqNs+<?ux2?3>{YS9Ba-2NfM!**+2JyQt0~P-62A=9&@Qw4%0NlEM?$uMB9vC-Wa0#m;{MDfO}bf?t2=94FvGk~ELMZ!hLa9EpF!@JXvPkRt94ASQ|Ar832;x+JGe7VFH^eF?#}ZUTEig;Ls_a(j;MrK>c0vk-C87oTkc*hTNTr0?@?Sb$<AaG#yks6{%kGH;TD;I4#(i|tQ8LJ3-bTlr9alCtX+1AT3|YEjL>zNBB0~bTOX0UYNg=;hm0jny)_yt;96tEADieicEUHHi`Gwuu8^ps&5ZLnMZ@eJeiP@E8ux&h&Gu5JlkoBut-X|FK+3cf8f?c+-y(A5kVH~)FYR|4lcYdQySHrWtumovY6J7Zhx3JOn|(cE9!u$()51StvSFCmq<rt#reD`n#T{RkvA)@HF-mO}<MPDdRbu4#q&t44QMR(5?rj;9-J#!MLDz8AB=tb4$sDnYfZOW`Z5jD}eg($5>r07R<*}h+4P09OSeYNGhX~#1(6X4;5rG1({td!)ilbrwooLiT??SI>cx9^(PzP248Wlpgn-GJc+rn1Rps;Zibt*6M+p<CVRwFG1``WVSgK_AnVG>%WA>F=%+6ls$<9;;I#nHJ@27e_&FXyPaL8|tLnZ19L7Pikl5QSk84>)yXgWU$~v?N-?@Z{t&+J^v&8NLx%<12BEo`5vfvqBxQoT#}t3EyQU#xFfx==bwnId!tclRi3}MrXw2%$z=ct8~qmI0N4DeAB0E=PNk@&m5lk)a#OKhdxg3Wy3SYWQX>T5D}96j(3JbLshf()=O9fiiOLSmJQ`KqD`;5J>@wIpgY;25TA%@bNS|@kp*V}ch&mEfqQR?qbNDJVglSQ7k3XFjQ~TvaP_Wi7^$*WX^V$T+;~=P9|u=H7lM;}Jt=|qu!O0Cj^j$0{Ye-fKina^YzN3zr3g}E%+t=Ng&f?~0Yp?Vq(7ifQ@1&`y=D}5Cm1y<E`*JNG`eR|cqu7toVd_EmnXtDw<l8t>;0*M>{sE*Q=-NL$jP+q4e)btGZfg^8~4ku=>UTx^evIcVjvPld0oU3t@qD0xD9kR{}>53BgMJBk5r)(u&~yiFf=jM2!>N}LE%IYc7HJ^WD^%lh2$tUFoJp-Z>DJvx1i!0N^LlddBEwP7|A2NeB39O0=-wRO3ID!P1n5Npg91T<opoCtzJlPE)C=W@KAq6yqVCKoG`={Ltgbz)UcWq+Zuv;w-{kANT7v(E<9x9X}bf0V9z~86i^!cdfO7Hxt?Qx%}CHxkn(G|nAMOUn<<uY1@dQ%9G8mdoi`=)B6iUsSaYx*h$MGsO0Va$Fn&|Y0gK_T4oX-eDtEb@;nDX;7ZQVjgYBmj#xT;Ev}S~X;65N{%2V-6EC(4rszIgZd*R%ma}nW4Q>a@>TqhtPmVZR#YoDzBVbRsV8hBpiyWa{v#Q1JuNMUagqkPLO3kufdN)yjrqV`paSvPi|XadYxv0l}npKoc9Eu!awGZ&T$=suVVqGSJO5b}Aj_*E#>^16HmC0K8SXmvXqWblU<h(O9HzYv_7dB70`w#p6x>SR(MJV$FJktFNpZa`&wDYlTF%;aSH`wpVr6XxJP>G+^&yacg+4U=F-+*RHtr^{EuN}koLK!ZfcQ(5AXk&`Mh82ykhvu-eo(9wSkUs*pY^EXn9D%jc#ChbYf?0AE%S#%iGWI|B1C7DKzdp|P(6$^q{j#(wI+0FCH{YK)@$^WvBex~(gC>cX~>Av}$M@#veO>|!C@4gR>8gGQE5IQaToCP-vEsaq1N_1)#skjt{VfI{ouMhNgrX3#8B45j=yQ#pF`)&;^z*@f(`^4T|<$I@R3!Bg&U!kiMF1zYgSBBIfRy_(@Wm<}+y$qUWQ_jsGzYMJ>?sSiQXEdx+>gZ%I`E?M?IF95eO_4+$il>H#as-J33@L$j-DbyM8bJI$qAeEJsrKrV)3sqisJbnw_J(u4x%@`v85^7Pg4d~%lM!TBvv`cTy9kor6Wm|{+2rrZ%API~JAavUC|%H^Bi4PL6k#O&#lj>du|_2xG;gNz3U9wqNpW!sFyj=0g+iT<I+f%|3-4lLFaK}?#dp$+cyl6qC@)M<i8o-|;7iKw;@F3teAwe&<zyhO4pD37$WhYBm&$Bj#`589m9{ccv0~?<hLy<36ogbDom9jNnx+kHglcMkgPDevm9vjGG@EC>aD=_0fUpJpXKjXgFpTbEvMm7h4rBGmA<SuiC=9PDWS%p?e#Abel@gkmv#t1n!SWES3)n1IUA%y$FHsMCUDX$m8VclCpqi$%VS)5E!|w$;AM#GLFuMt%VB;_E&BHWSziL?XFBg1SbyYs77$d;@V`I9c;6bsakic#K-r{C}M%*L79f1krRbf^9ADL!;!k9o+oHc$4F?UjulYS*4b;BOiHB~3n_2f(aguU=@DMhKf&n1y1DM4^XL%s`n1|0U;13$><yg55}Iu63*SeArlO<E4vIjF8tzfQp<VNPDEH8t<-=i#@h7d}xnEJR%n5vEqEfY(HaSbK^2$`&K_;8~Zvczi}$rlJ|Rv~tj2P(`+)N?ow)6yd7R(5LvHX4-9v4ozhMin>cP-veLW$=v?@6KidvP{2+cz@69ni9!>4x12syo$hVIW4DlCb?(t&jgorJ&!$A;$EZ`_0D7KPM#l{z4JE&lG=X!>5;$lXd`VQ1z|pBrJ14}gBHaZJ_l!?oVA^O8^@Q~XQ6h7V492gP=S_v!I%ru!NIvImD6r?lCyjV;JngXEJ@To!B_wzHE@e67TkA!ki04IikJhg9h(|y03A_DDhx9Ne5tnKxOPa5%fG+tsT3h|ZH{uiivWdvK1&Uf=P$Z>Q`;Qy}qqYvN>~&=#(sUgtDvgn$Ia{BV9rEp`W>7AJ;kSMAT(<Fc;k}s(34-X-l_n9+_amY$Y7H`FqQ+LPHceJ!+o2oinV|T*)0Uw}c?>+zLl~NPNW`oADgufGTyAlF@E@2EBKe*IR^ii{c+N=2tG$RQhOh@CZ)@9APNmxYs#voU^N1h$H%y&Hp+Ouw^%;JVB_b<~B;TYq=qVLJ2vF5WKkg5bvHB6JJb;8ik7PebF{t;ZLo$Uy&jS9~({H#m@xUoPf_(cXc@gBtT%x@{Q&n{sZ}^Y$W;a`lLcIz=#%X2c2nRtv&@Dt!IPa$(r5}_Z5ct)&M|ddgU;@8K!fD8LHBZbR66qWJ6O^FnmpZbBECp&07DaP9-v}`i&+Gc>L3dSr>-o-=2EMn%drThRo^Omk3CVfyF)?`%@PR7ne5O8Vxz4={`q>MF=eCb-`MAK^l?DJ)1&}6|ps<W6iUz@!XapY-#~+zJdZb~3WTHxPc11b&n;;g<I62T{FEx_dfdHyuFf??Pu5P{ZD#4p^$l2D-Kr~_!N30<@?*P?8-3iykl-@;5VI#JhcBxOJMeaFdR0YX(+RiLAi5w>jS1SzbY(gUc)lPxHH}0FW|Kr~v?t?y43W-()$)u?)cl(MMZ2l3mS~Co%*3XcGl|{gey@^h?v6_~_CtkX6GlCr9d$<Kc2YoM9qA}70XnxEk78ZWyB2d<KuQx{q00C?o*4Np{$VbRG)P*4qLq+|hUMg4Y%1h@0*i^WoWs)275aqc$yku9UW}d#gx1fIM|FJb$_<j_ofyT>Q&n&Qkz`BwhN&e9#OF4ES=cL*)#gN0<EEo^dYAQPw4H^UBTh|3D>H>Dp0+^ojFXYKnHM6rOo^_3}FOUoYHv+l!SDx`$hnJlLGvX(5Z>#zC_49vuQVB=w;Az#KVy+jK^EGxRToOg&)tC{H54zeKPU$7M0AP?+W_%NrS5E-`>VEAYNs*C(14gMkyWJIU=YvtOvCiurjc{OmePdsj!lcsS2WSJj9#bPHOOzF&;{b!_KYaXTo_f$pz=r6yfe`%CDfSd&z@vGm4&g#z!hddneiM-6<q9){tQ}|AhPe%lRCub2<`n(}Qqhh8(EJqO@ko+x<fRRPZy6g_f2wCO`ckyf)AQ366Xv}L4dLzVN3)`0!n>b|xR@&F6O{IeLw@jh2L$#pqw>J3zq=Al&0Mp+yRM!9quDnpwe-j&w`VMlb6xvp4-|3h5}e#h5J-APzR|>b0`{XL0u4w6G--sw5;!kKKvdT#kaoFqs1J<t#o$~t6SUF;pR{Zzg;3_oZ4J&@>8mC1-a)%f_9k_rN#`wn@HG<JIgjhKL1aFsRUcAOz0wnxIYfh{&Oge(XvmFC!K;3~<#oC3`MjP2biHwfBCTaZ*w4-~(tc=Q#ijC2gD(hY{xruQJ<z7tEmKz-DIfgn6E;4x4vleL-%w~GaC%EYY{*n(CBkip2F({e!|ox07r4n=wtR`oJ67A!OuJ^sU-^dfq_uXJI3R@?-bQ}D;BOd~6_*}olL5pW<nuhUQ!=1n>d+EZk=sLLxCE|Ydmvk^Ck!;p)dDHMD2v**Mu{%KlO`5AkVg$ZQ!t;b``B#g$RUXQ?t0J6o%{v1@G2M{L%!C~Uuh>Ogy9pezvW7`ezZeyG^z-o@=jVEtP#uFBY9^qR!rx$Oj@bq*ldFE0i!ESI|eS<8}hZm7^QbH|I_F#!3Y^>(THJfqz5u;Nb6Lx1#*aP!FL*$$6^Gf%cP=|oJ{LgxPz`ms;ODKbMt+XuT{QX0&<#z4CaA#wNbE{a}R2zG-+v?IO$4f%4eeD0~#kmD=rQ{NB<r;GsABcq%wQ2IEbhF9qPm@>4x|fj?&EvCmLO6Umd=NX+Q{AbUiY(HEc{5swq6GN(x!>_aY8CNZmNTvmnr->npqjksrUB63l<$L<(hzFt&6{Z7`?pP~nP}EmJjD&j@aD^4lHJB`M}56(byyzO%$RsTr4-#(Tvi&H4pe3Xa|#?35peH2)}%_2Z&0FGen!3|2sTSeX$60J>(&6Nz*c7(YWJcmipd!;QCNfCj_LI~t_v_CKbT8a)XGS#{Hx*TQ1Cv93j1KitjriwI%xMWlIt#7hM?DlCI2xW<@%+H(nOl=wkbl3XwsXiioTDO$&-Pa^INX-V)4reh$z0=TaABrots?&xo_b<>t^NQZ8Z+wzZXD)l_*K$LH31A}>kbFi%aDz)2FD$Q-t*oTrQ$8-C?5(}=69WEz(z&)p*kBooBw{Mv{FwTeyRp3+l%LDG)th*BKC&=l&aa`je22~6t!;sw7#~n5t|3xuF=618Hc!z(iL#3eYX>Y#jIQ-L54ua!n5_FHDDP^e1@v}Tt0@gBPmcuORFj~}>F2n-d7f18iovLQs(2cYpcUAK<b}+Mali+Yoy!mtqngsw<IOJW06q8Q4Kg(6q=?Utb<>~K&TzHOtN-j)<19$^1&Ld|+P0ZK3>LgmnPea}ma#st(5I^9Wy?$Vx2^Y$iN`i7dI*PI&4RcTeet9D^PsPQQ@KFX1cLf;~VN6>?M*<c{(n1Qn1nN7VoiUhjOF}%tfnb5kdMD2E_e8U?r>vw1fwfS!AfK$KI``6Pk6m@t=TR&=7=@4<&z8ES;3P}9SwCnmCIzO`5G0M%YT)<Mc{_QcNHR+QNW3S~f-qUni(NEg0-bY;P~&Vf#RVTMc&+=jum^a^qv$mztlmf+JF76o%y$h+0;R$&{1}JdCAregur(<&N+vX8%wg*XuBUat%IPo^<8k|N$RVhFmUedg{aZc8VuK<|RSW?|6cDi~Z?|~hd}XL}I^7fiQFjn~^0%YWIU2k4w0KA3%xf#nSx506Nde6SFNJ5z%R+J;(M&BHYpRpj7jiI?I;QA=OR@P5yR(oG&B^E`gWT9<g;Z#|vVk#s)}^x^^%y!2+y)^w_8R>RMRg0wH`2eaL}B&3k8e<o1sT`ihR-~V4Ph%S`RE9O>$R%6H=HF%CG6{s`H%u4A+PX<X2ttChfkMjdg=(7*MQl%1=~)6{Zk4jm{tk_x9=2lc!gF}aa@bIRWiWRl8p>!`Tw~;C|1O~>Uc$-qQt%R_qvWte0Ti4=@$2>T_k^>^XwI=V=Xm_Znl%a2PrA|E&#)XSFPp<*I5iua}!RhY^g&j;}XvD&}(*`!%P^~W^tvO5AT_wiJ16~+9r_5#hnRgVv4KoA1d`9Kgdx!CXbdR@ab9HQXC|6&ylX;2AXC{nxAe$Mxw$`Bq}Sg<m%gLviNIzD0<$OoA)h&)usL6`81}g#M}2x5+UFFvwm5z=R>Zk2RskIg*X1D{^e-H4ytL>fY~K~1%`~{B@jR+1oUHt>@bqEGFhB7(*CbWkoIyQ6^+RO_Al{l00nZubL|TW2rh^{LUSoum#pCJcLJR1&EmxQtI5*hjd&`fC>2t=WqkfS2M*+yRzdj(F#^CkWVA#w5!w#m1%(N5TEMX(bI%tD#=(*Mw=a!id?IjNMiEX1Vt${=XxZ~jkKip90G#fGmYD%;Iz6ddy|UggYFR#F$pO><Dsb?N{#0o(nslVOnSQhw-8bl?;0{myPvLSLH(q<;vVnOj4StW<N7qukFgp{SUSOV8K8S15bk-k+Mt@A;YxpB%2ls1Kq4j$zYLWacp_o5FI_It)RdV3GQY6&kKczc;4>tF04ziGck1(wcmLMy{GF&-^8%BWrZNdJUZu!BTZk6}67Pw~S%%9d@kZ@>?-D8dleSK?{zD1XRa*aEA)$}_;w@b&Gb}D&;U>4_O!6CQ{Ti3%$9RqX!HL2v0`EvHul$0!EYsDl{T*>v#YDNAb2MEpD=-beWrUG~w4pB+|vW<GYp+~#7!9-kAJi5AiBQ=)i&5-p51pKUnf@A~A*WTH&=Ox#}FMgEz@vVGLnUP||tNX=owKPOW@-vYG4X!i+Y-M}@Phd%)ablip+A1c(K@CyuEi@YoPR?TjU6&@FUGw#*VuDKPV~wB%;!Un{@EYdKVPx+-n))oP^(`56YY;e?V4b?r-FVgD8YAlvR_recbY9iM#o$iYYrq~0ITxQunfu`aNZZ9|h*sBTLG2Uz^SF9HnX=1EafWIg-&Pf>A@sg2v_EwXX*X^^vSe&~Q1BR<&l)9wERvlS8e~(%uRoW7ApA&M5k&<N<b0`(4WHN$q61B<+y-P)htPi2KB%~Y30_G)ZQk{v#;DWUz?91oU5IV-dOZ%jP+xO=C{*lQMGAZGL;GF)jWKISF0gj9@_qa>%MnV$&w>%9vGWynRLZ5AzANF%{%8x2z?I4t8@201w{mxugT1rF1c6Jv>!Ue$7XLrq{DW?XR6}TdUv7zeIi+ax+#4Z^hTKH;61hK@)RDvOSLRkpkkl8J#3K-~pD(L`WAqCcdF0kK<tGl@H1O^*tL)t-)NSDNPDmz&VnY&cItt;I@TLe&T&!4@N+dl)*gGD?z0fuzdLSK|Jc`x~cwig@8)Ui_xSE(j(%w^G3_~ehU_3|sMTJFCqg9CU1YIvgP8bNP4@X!=2933C8fV@_BIzPTXd}(8TTl1%WH#}zP~aTdKTGQYP`H|}7OfE5yl|tYK&*{cGl@Gye`8?{Yi*8Z6#xty9Nx0f09>JR{+y_Xl=|w;t;M~(`ze_$b>NqcW(N9MS`Zw7Vgy7*DvmYvlL4^NhooQVCnfD*Y2I~ryk@R#2^6;0_*%ArEqMu)DLdU*4S?B@KAINKY*YTaD7hq#f}eZ^G$h}{-YQ$~=DL5sB*Dm`qAh_3_;Y_cw7fw<OEOq0O#KqlU}2_gTL}jpsAIVgf?c7-Ki#ZwRNUm34b2ZDXAY*<LR6xy4Aaw3=2OVPW!Y_9KUly9(a~<0ZQw%@2|-S=5CG-Ji8?8}Q!SDDkQb<@J?qmJMnVh?Pbyj2>UU220jtsc&W;w2_;uc_ieNVo{>azQyAlIhYVSDq)ur77V$XMrqVBapC-6d8&(N9=#;jvh0^3bOIK7-z)X-Lk7z+MP_XbXR3Y^h28H*8SVZgBLF%aCfWU9I}*<Exy*+ekJHHk9ihwE52rmO#B;@I~aEpm}=#8(3z15?)+RMAvZt1UD>W`u5b<VSSQIg=7T#D^wLixYoEhS*5>EOOPN@Z)bTqz)S={j1QRavak`Zj5M<NJcm+x)jNll9~JJyo*4EIpm<J1g(g5mdXZ1E@tAz)iMv(^!ku2wgawr<|3(5jpC8D<e2i;LIcXrFd)`XTViMCyvvNnG!$gT;>^??p0{5Ke&}j{k{dj%8Sx2+_kXT0J>0j4h7rwn<&+f|;7cD|U>q?JS@a`Qa>HFo^HfHh(Wz*s$?A;opRCfO^c+?1-*lUGhb$s@2RCHJ+IGcG2zMAF4;EvwRwrn<J=V;sSgKRJhBdHa(as_fdr}u_(x{juxgkPJ0$xApM-hd>^OQugXm8vGN5=pZ%rxWX9`yDP3od-gIKLOxSv=}IM+PR+KIG?1yTU(fQVi{bSwv!uLmVP28)N)C*IUivlGH$b03DZoMh+v3rr~oWWDShWi_k+Ozf-HNUI2y{&HgPS_~V2##e8$n_<M;P&jvj0l#2EIG}y34k&ZGvW>}Y=#;f98Hl<y8z|dPb#g2#g<uGz;C%H)X738f_6AX*_ku!&ld9^P_;%>ZtjbyuX>|rPCJWU(E=tKGN)_>X^<Lhb^ik)Dpoam@T7Z_!@wP*OB_dVzXKo92VD#f3;GETJ4=QT;eozO@|X?daR&uy*8H{$I+-_DReP=%{EwAyg!*oGkW&skn#5IJ^g{auk@#{|xK%e-zoj<%c!6NRI3te_usa;t$fXHaKBtnn;zYN<=L5i6Bu@~U|*m1OU^PnqG6yRJ=R1STQMI0G|eYeB`C!M>h<$|xgfxDs-&xKed8afRfKJZZv3fS(6k58Q6kcA7Qg^60D6g@~n45ta4OBM{8Pt&CR0I26?`#`B<Hp8AO81C_*dHgizxEGJEYhW`CrG^=o19>h~-6gXHKb2WXdkUA5oI<!eadS)L_OGM8pVsKYAJX^4-mjs`QT=T<bQ@k0=0BZiAv`2@4C{=`@qZ~ko*>4U`P(2#rel0mujVlEOGy2Y=xe!7>R%><ZnG1M=^6UIKA{=Ib0rGD8on1G7cV0y3O@t#0!ju4Sy2k{58{Xlp(zW|^tL`owDHz2GLInBdVlvarkz<<Iz9pVlW_fG&vmEw~6zm&Aoh?=~w?TF_IzjaIZB0Dc94*H-pdC~lAi$kV?$QO==VXGDS+o+eRYaorp$Bjx5unn%8FyU`*DhquaUUtjDZip(ta+;94UW@+wfT)n$KgHY2-Sp0)VDD`KJEWU23eB`i2z}=U1pmll^SJ1>c^`W)1>uDAK)<`H?eA0ZC=0|ZWDR4tAPCf31L-f192}L2|?8LJp(DAzD~QWi)wsu*`1hw>U9uA0SjfDmhV!)+-@hcCFlJoVTE?<$Xx>+ES`4qQ;~W2Bec9`PuPYQH!-Gk4(SMQjVANsxKY<h7)CPzGwJWX`l79l2@^${0r!ATSjM=L0nIz4B!0!q?06VUqOdwGYHx(z1>=y0E~m4<63-m7#0S}vs7o4!H3@uQ;2Gfsy)`K>N)#)bJPG2sbA?zcA4g@~=jzUxEV#OUJE$u4*=YvX@IkLoqSb&_p{GUxLk7tG)}ZA2P*`R>fr%XpDIF&*%ON!XIV!<$5S;(_&yU%ml)rHL>ysO#-A+!W$1I2b(jmN3FAPa};KHSUM(9V3-k0RrdsO2O9vZ<>V~;Kc;Mzfuxm;j)Q?=H(!Ck9>(|*#_>;EUd?G*}`i?O?r>*^*5x?BiUx6<;jKJ7ahPc>~U7tdgU)9*WnanWJfU5rieqiQ51xa=_^=Ou&Rlf}G~D#`25I|f@6)||*trRFhiuKT(!SW{UW5oJfmYxnm127cM7+IwV44)8azzW6%*UAil=HDR~={F{%zlp<>98_G&9n=8d%o9In=0l%e&xpJ)q;<+h!JHFw+Aq>8ZgbPR6*k*q@n#h7kW|am1|K@i%H7W_iw4f1D;?x*{2+dnS@b1rqZ_B;H=eQ4ykuGI2WXFPGY(&4h6K)Qw94MHYz%0)e3tf2F1jRy&5kUZf(>QUab%Vuped=8T-9+XJ3#T!mgj)cM@#*wTFK4X`tSYR}fDN}$z(K~==ryN=PR$1#NNAr@e9A#pc$NJf5u<9zljRYK%U&7|Kz~w^nZ=3~GF7UJN9CAsT2?3}<8G}o*Lv=*@bZ1BkX_(0aRywrIsTCa;xNN>dv<uYfN0+fKuUxZ+Ns)X3|D2Nic_+EjtE=@3c1<xg0^E0xUAQzgRApPI7I&`U<ne16U%h$=X!=t`nbd+!8NK64o@=qA|062SSlS!5j$xG1hz|C<A4>=uce?O17@&<R!JDYql$@CGqLILd?MDF+uK%JZE+lA>d9k)<>w5XR7czYL8}I<+H#Cw-6y<yU)*lhCygQXn8u|WHpx0hAZ!d7(BUlvvx=~kERN-5{j}>c+_GTK3_&-{GkSHN*<Yd=P&BURXp>&869~cDV=2MCeeGh04=~QiCJC){gs(PY<*+6}tJsW+Gdi)l&D=h(DNV?wEm8xGMFJ22h8fr<acdYjA=>g}o_0lpxXm*<?w99P=Axf}xHWuQmGfM>;!^NEnnhTiqf-%qH2+{{3M_5?r>~w(mgzj^JYj;BBGY&9Z3bRwWo|P&41pj})L)iFg464f?S!yu3(XSaWP9KR9<unRyR0s9D6HZh>z4hxi8XK3gkbk~ZWNeOD}w!<703u*qI)Q5&Vn>wol_+6sPK&RoY-<En2$3m2b-DKFjT_BZ-Z_VeF_TgN2wFQRMI%RE`&UEc&E}R8ypQVvF0+_jlaoV)jcWi*wWq1xsGUZ-8jg<<O?<26iSlp(T*4R88i+eA|lQYIv3;gx^9Ym6aDdaN?9OOi_V8$<CmP)bWTu&K<ATk7c_s+23&rG65+u|`JoO6R*`jOryiQkxi+7!&t4gH4nPN-v1YFfPIgw1K5>qQ8Z?^ZPhpi=i1hxXoi7<J?UHqvY(6yw*BWd}#7WOeK#Q6Qk<DrOruc(@YXmv{X-ip?KR%6Mcp9);t{oi(FNx{%V=7hTv5$GLTuTtCh#Q!;vp3j|a2mfLlN?-Xdg@B2&u%$DH7wV3Ff4N_sX4r#Z7C{?t}5KXqyT9<`-j>=v^z#G`US7EJz{?>dVQ_MR!Uq?auu?SuaPi-<Okb((c}Eyjx@%bm)I@cCqA8|oWZ<9_fMXJ8g)()<&aJs3*W}_1GnC_mlso-F||x0MGa+DjRlV}Nj6H3^kk*h`@D8h)FqRhS8mVuY?hAqC!W_VmSKxChSDs7m4LtNlygFq>?Km=h*C|nq39YX)#4{DAO4XnhdsmLow}vtn-~%VBb{{vgyWBUSJqBJO{k`QYU5uS;P;h*9$b<Svbb#56&liar(p~3>S*+RL&bLa9>LfJb7#I;He11G92g~Q_u#C}d(8%QG*z0{YF^O+g%ecfx|bT!S`B;ll7`fp|HNyn7sgh)hzz@lty1}bn!Gk{#8tWHxbvo*qLcC)kp@^F-0%KT$93YBR=8UbBtUdjTUU)h(#vJ19OIlsXL6_hBu@{jET&})Rz*Exwv|s!)EZOR*F=NkJ%2IAJ#rqtF%S68j%nMX{yN#zZG1k;z;ppF^0?9#ZqsS4Ds6fU&SrwzAILy7Oec(hN!G+QrCxylHU!P45cTwsI3z<wu|+t`P-_$6M7gD+^@gdSC!bGy*<KdlAZll5)v{@Kco2Lrkdsqz_Ai#HK2-Z>lnQ?~0ko1+aD)Ik8AM_{03UfU6Y+#}^9d0YmdHL~GM^#tnr)#vH-w@g-=7lQA$>MRg#N^8tz!6W>iF01{Rs`@GKaN<31i8a1B2Ef>|d>)E;e`jOG76V^Hbiet<ZWAiQ!8zsceM4ge6&nhH!8hz8aK7HcOH=CT0PiI&rl!g_)R>F4p65PR3xt5AoVc&g$MJ15C0^9|mopWot*3GnSHwkqE9?GnAr#`qW|ZoFB8+QnbAIV`n8|nGZ$0P=}yQ{utho8(&FE9GLt?ESMn=ki$!bC%s-UrkS<KjbN!Zg{Dyw$A4m>A$AI`%LkGE16*=&qC5WKHQ_2+Ox){LFJEtb%90mecK|O|_bG!;+J9~qlwsS=$99@VCYT4CTkIRVaE?L1;yu{H4@=7JDht#52_mN#IWPE(L0+rnvHSE?khW(&7n9{RK<eIne_wrkP?Ylm(D8V#ySf@WB}kv740F^32`y@sZ`V9RCR&0`EiuH_eZpk4F(?2jF-(9jLSy)e$p?sU7Qq9U@{zKn8S?4uF-(PzXh&<HIt^%>tQybkq4#n?!E0DTci()c|KEHD13bUX?!v^Sje2mzeh&Nx@<u<YA}xN=z~2j_X1Eyuw5^$lZ0vj)=+YG*n5UvM4ivN3#z|*wiZ`NzWnxZ%q6_35V@ag3p*G+=>j2(|cR1>NZ<}i11>dN*{hu)3<pQzpL|r3gu$VA?ic0gM-@f=vWZZH?fhB7h;}R<OcG-YuZ3D^+CLlap*t5pPlE!HW2rsi|Kh4tCYC$b%Z4lEch%$_qz)92n0L4-61qMn+Yy*;|Lq8!t*Hlx4oyN?n5l$P4Pp%$p2@%QxTXwfA%2!J~N$*;_J+(ON8h&|9c{pjeAJ0L|zkdFvR(sd=ODV&5qY>qG+7;*jtc&4&rXD43*zxY6q50n#Vd-q|%(3y%yLfmAowhd17hCVU?=aNl!<cw4A5&L0=ITB#bn(`fxqaOdy;<$!5pXs93IBQVpb}O1e4#kQcX)Q-kA>q5UQzY4t7aF>I754A6=}dN7X0#kgt8%Nk<h2vRsZ#Asj53mQY>4y7{4P$`$vLm=wkF)uhDO21coN;V|%l;n{kN=DT`)jhow#!*C!0WxPH^bq(Sb`@B=x{F1R?sM*kJ;$lej)J<~{Mpnx@e`%tm!_=u^M-W)P8j+$ejWrv3zM^;<2)j(LdMCGaUmtl?ARW5a2so4+dqfV%aJ@H$PR`b!n>ziEUJUhq-S0d)$QxR8y<n4oF;YL9~wD2Gt;y*u7tUu8NKHev<^}0|308G5*e*h>g{q)WXY1Q))@w^-uUbHOj&S3(Yu@m`-tubT1PRrfCC1T#ARheZxsOv$nm~nHnPXHPRcEoojJZ1B3EXEQ_@|t4=Pn%>6mPl3|4hRHcq{fUidSJ{3qjGK_%qhHmRBpYpjlf8KBonBIGlNuGw~Y;5J%j_*F+xf0_~)VQ0up*dLZIAn3;ezlNAXuldFs)5>Axd|>8t$0B^@ePwkp?>Ux}I}ClMsH9dVq9)|+JTO)FS`z%1{0{*!miKm)(;Z+@R+ty=$=+D};&29lWBnJMj0xdTLzgq<->u=r87*5~>0tep~XP&sBBU*DbXNQk>-jq{AFu_k_-_;D=cCFjGxxKM!REK`~2p*pbre;_3BF0|k_LVn+CtF~=hGS?C;00eaG*u!T4d_#A0bFh5ra+s6N@cphZuY0lo{*A5e!IDFAACa2{IH822qWs4_;{IV>;kAF4{<gR`HBGu)QC<Pu&Y?dbgmjk-6NHCR1H2cH$Gr;dh;Oii%KAp}-{Mq5kE_(FCX!|yP(x*|VV8pyvZ!}C7NL6fGcqOT0g;91ZW^`S+)Z`>2Wb<dhe+aWxI<m-2p<<}RB;SiR3Jo~FRmdNxAZS>m?oDAn#q_P%Ug_8Zs8;i&$ahAEMK%t_dQ!|*J-NaJf|riH0*oHd!p+%+1N3iuy?|Y243e0Ld%m$QW=Y$NT@xL)_KYD?X%4M*uEt&XXwd(C`Sn?X%<TluK)hZT@GK{Mj??&(t<RKhaB6ae_Z~c7&15COPha+EdHXRMCmIHmz+=wSH0Z(B%7j)4npNo_=Boyhp40b-Bm?lV}BGodJJd#;+5PB#kt{Uce|>Y;^$fW^VJeZ(ieS42$rs7tu_)XmXy&j2jO@Y&5=KV_L);$Zy_A9H!@)zDW1PH-~>dUMREi6yN!nhRlz@6=UI`839z@vbh7N+1Xfk-nV&lauw7vIRej`h{^BHzl3=WB$@QVgdRp7eg#xALO!cvq!pXF%r>jf<`D0~_8U=zz&W;t%!!~H6%gAv4AcXiK8SK|zjxItWm^OI)WA?ZOdINacUu7mEwtdYLCy79RH;B+eOFD^VN6kRzg-)4F&uDS_Dqqc}ma2;-IrSyoC-JV&=02~jvg7b<NQnJo0wm*xQ@K3~%;wPQXz^A1@@v^mN>Z$)7!6@Vrm&qSl4!4Iro@Km2@Se7lq-JPoQ+rW{?bG@&ZMYVBpP&*mYDCj3Iw(-$PL=S3-nlL!|zed+{;s=ELqY)h5|5h|A1t9QO1h6egJ#8^_Y^_iC;OJ5R-o8y*E`~agU*VKc^u)Go~I=Bc5lws%EG&iurawcgZyjC8Jtt$Pyp{S$!QyfPV$DCIxCWC_=BWu?U?~TiiEgQZvbg4N?n<#g-?YAL4fmvDW3yzuPh`FJ5`=;5|>{HTE%nnbY0*sgszg%X~dm$)x-%5DTBR1TE75t<*!*M9gP$Ug`C{v0TLs03H@snLCS`o}fi3!bv{2*tk%@@~>3QT0VU0OCp4j4PJlg70mpkA<oLgK;Z6w_KGz-IjYx1#LPatfx@A$???}!#>5n(p6<OlBbcYoyp;Z5M|Z4x!4#q<_;`ZvYSG*m9*rTH^2JHIJsWC4X#QwY{C_XqGy#jl0O#f_4s=e!5s7Fh2kG4nmVx{JY758-cl*yDp%1HQw2-=NEqNvGK#a5J<uKuYoIoj23-O(;q43nyiAGj*+B6I`eu4_(zfOTGk5&c<rFIZLyFa^HHuSpoVd>g;O}d)ORij%tV;2zvoD^9gjmZ@x#4`C=WmSmIhEyQF7qUsl95yTj57&S;(-IuchaQaT8Oe1dJD0zx<dphuZ7&$A;H6m^1wr18H6!ZRIdVTzs-+|VS=aLs^PF1hpl;JDUukE966m9P40P4_DPDJ_CR0PReW2%2|L-7Q4lZStd|5HceKd{MZGb)gAeeF}A4ree+iO&xl_jP=CEFCB4!QuUI(cIfKVpQKm6Z6KzfkRwfYK6RiQ;q#gx|>c0a~3HR6T<cQ8o;cj%$h(H-zTGK<ARpvq+Oo(3m1b#Z7<)dd}6UK9+_1@5IR3c;BcmCBQ*jq8Y|lia5Wfw2~?-PV9>_0iD@ltA1paj@Gz@DJjDYIHgr#lFvJNkP?@XPHrE@a5lyP8Z2k$_C$t+FN#VaG#nJO=`dowp>*d!m`u&Gb)8A8-Ppx<6^aIkUC>KMfj}~DL@Bm)1aDJNbDd#Vi%lpviFN#p1<d*xyluWnsb)C7fmcq`YXM6^<H2N8E+-|>{t%uM+kRWJ?Gd4yLnSr5*bX9`sO1Mu4)E7-!#~A=i>q%hASNl(bm0t9jg_2NBI@&HtjX^H01YhVWrwze1`HMk@#eHxcDZ4C5LA+p=-T;FyKuVzNY2)H{@C-(09~-Qo`s1(m8x!V{8C~wr@t6a!y-JOlTgo&LLQ8>;edk1&OF;pwkY4vkElpX#2RoSIDEYFHaY3fNsW{qh`-0V!XVbx;<rQU!u)HAa{3}f3gGAgC#Rtg%Tm1yPPZ$7Ip<4^nYIZSf@Mr@0b>s8Y;R^k>s9L@ddc$+KTIR@*xgM7Z`~3&+Gj&lX*>8&ftZY{D{WQKEX602R)Au4uqeN_u^f)roZ3Drpw+XL#75#T?!vQHZP7If*=3y8-^tu!>1jPK%r9+5rXO!8IejeoU>j+YyXUoM9el>RXvB`ZJhrouU+x8P`|@V&Si3&87i{GXfq~rl)v&Vw@lDelGr{}7M15}Uenm;xXw%dD2^HaLVIhAp)N!%mYR@Cg;b1N7TI-ELSlJCwQ-+vIR<-PA7*QvRPtllzj{sb1ylv7G(*+xhhq73@jT!f+*cGWSng)yFm^u#_>XAERgU6EWC>F~c9j5_g39|sL)MAL&HWR<vpN>qMDTjkJ6k*{K_X^c&Z4Zw_jBJMBHx<%7s-kiJF-^i{A`s&MavbEW?m2wRu>PSDloA3Tk`Brwa`QgQ4A~Yve4sr(NfNM^T=|KegNpw?G`k%?QGk@Kq6wA_S`no`QJlMKqQt^doag}|?!J717M=1!XUIZCUuqyDAdgXvt#itNVor+nFj7LZ^9`egCW*;Ea~r2A7ak~`5HJu_&M;sZX(6UPJ-87Tr)c$}`!6vi{R4utH0`!z*LbuEeX)z?JlvDwNwhT=19^5e!?SJB4&d`302Igv)^lGoaR5~IVN{zhQjU%y9fGTY=XYRT__&vJ^YK1M*y+J<A(UxJN`73(bUo8XLBBX+-~k|FZ~*X>kh&z~{*fpj(-}VCoQ!Z}ZA$Xo&!j{2-XB)Uh`VEAeEc}0PONR(-r}>ImJ=V?`D*yE(eu#&D$2!m0nT{y(3&D`Lc)}hosdKbE%~99B6owvgo#b|h3}Dt;NV%N^cw=~6@+>xxU0Nsg)`i)04nOG9kHA<dpvFP7}0y1Ta9=8A@UR1f8wYqYIFf&u!`*x3Ap)!XKAzmJlXr2#Q3To-Ygl_48u)g{G3=B`O%)7N8BcG_<^7ZWqOOR61dZ8q)b&SQc~3_xSK-XxBozG`*;?Tc2;^S%CGc>$AApyFxk>-GKqSR9aqqU=p4^bY6}3ImFg)uR?-ASS@1me7#nAP0#BnV7A7~A%@N_E+s+~c(93cyM1aJDj<TcTWfLOLk|9$-5TMdXkuf=5*Ml5I)i*CHJPJWPruvSjc)O7+o&arzcR@5Vt#!7M3Hv!_o829&rVV43p%hEY3>ffcSI696XV)O31~#wE!?V23LxH-*iH>$W_(BC=gjf|2R(w1;vISZ71!OZM;?Q;O9o+bIpJSyNY!YvF1|P>n?gC-x)4EAQAETcH+5Ux!3grC;;h#?g8SLqyX9f-maJkFL(N<5)fg7oE4ve=Af~03vkv^*vqSHm7Q*}!GFl;uT;O?$C!zjYRc2VI#_l-K<Hos~KH&5~yxC>&Mab}k<H97-AtFfuATrDh$w`FoH9>{-yux64d*3(H5e1d!mO`rYo6IF7{Bid&o*D#Sa6Hv*PWcqI`Dc0;vYgm58xsmVIn5wdzYDc0!#zIKWi^qxd05J<GxYXA}q6%gwX7BO6RQZFKZsjQG&3<A86o?xeI_7U?1Yr46n?gw`PD8-PXI2T;EH8%21jvSpB2I0TH33^xL>}gH*)si?)-`0T<486zP#L-LHESB@J(tNe3IpE>B4on?<a86{N^_0>s`bKq^NTm2`SSyt1uR1(5StKado*jKB1AMz&0E$S;frAwN3kYVR>XJ=IM^)NoC!dBmC$s)^`>0Fvuo*%=oyAp=C9H_=%S41!l-aXVmpo~I`7cIXG0K%R#e{jYtX(Llc*^jZS}&r<pZq`wk|`BD~ZP&5;~q&NfApG0Fu|IuMB4L{%;-u9!4io(Ez+I^{j4qfQVwTg0igq{>zq5GMwU`u`3Cb54~jAs#$Qs?Xxf<z*RMz^f8Gw^M%tAbZ)cq{SVS$6e*h13V&07N2RVM;e%*;Fah`L3yu3JiP+Hg$uo!hM+E&}tG>15`P%%*$QA-gTe|;iWSwLoj4o>nfBWPbPHa%<QOIi4E3DOiL7+7iD{2xktQap#rtITAKJ5FCT+AYc(pTsj2qK5TxN(W23#MsF9C$Dr>$wf0ChvRoK$jfPPl9loSn22mnT`K*Iv6_3zh_$sUNUm)3zJ@+V>#_%5$?L|)Co=NMMOGH8N>2Rt{@`EU~o*o5f*aX%%13A$G~&$d4WrrV6b6x3Ga~0At6S02ZE1RA|)y??!a#7o^!rOgd#Ye%~pnN1DRbIVNeFO$5JABa*2Q5sHSpo+Q(OF%;9f_oPr;JgoR`yZAVKz?HvxEn0w&Xdp{K}^kvmK)k>Iw;58Uo#=@@I+e}*;x%mouaaF9WvEik}(i9|ZiRo`~eY)w7{OYgV-AWc;!I@x7ILn&raNFO{23#|z<Y))w_Y)5!8w2IeeNIO}B8ckdK805uNTeC$FOpBjn``$8j>qTO)d_xp(w6!`(|%D&h~`>;a(#pQM)IMr(dPR!F)n+Kx<Js^590}o-LX`aD}6x0X5PeFNu{xy{RC5t3na!VdMOXvIrO%>wjJ;vF6HM#(@HQ~*24r2DtcOGc)(=g90P2o+uM^<xHj$Ma+`ZXam!Tv$9Zzg;EWBsFhuQe(YP+o+oe*n-Y}k1Rwb=I@_;KHMq}DzNy7&8pqlS{oc|NbM1XRuN}7|Wil#70pXooGLEY9>-o+^oZvn*cWTb*&;2v&4@?=FKp%?>BA@=bTa^gG8npREPaeKt^<pfXtIMmb~2(w-Ljrsr7U2<pbi7?~$!zq?B6mbPYe?#A8;z$+EiWIw$qA!oCK%^p<YO~!>EBO)W+Hv*BBqj>pL8as0V=leuiw*#nvlf8<YbOv+oP2&NGz<S3p?{GGQZ9E`MVSiiXiPD`Z3!MF@WwHXL6&eVhP#zE1*yOHd?y!GEJl12e+A}%?=z^~LASj2@eeb+eS5wQ_U2fO0@VAFxA)rxy>P?ll40cg;y^=0>+j?2mCMy@y}`@G7&OIQn(yUQKSObpfh8c?C{apIw>RG`SD3lvE|$pT-xK}1NqWbpb04Atc}Djc80myGgS8RFk8WoL<Sp6sMGhL%hOu#Pyg}4aY8_mt3ko5q`r}rPHlQ7JJv&HGlEfg$l89jb=o3r*WdL37iFO=(tR7DeYyNf-ZK@ZP-qYT8Ta`MROXZWhp&6c~^L>0u?T&x$wVh^~Yvq-Egm6vLN=%O_Vsf8gAX=avWHrE55d@{wb>i5mlk?5Cs8i}k!e>md0NCQ!D+UWB##m73&BP^Ioy`9vhz5!M;@>rYuc5cQ84lnP&_B4H2?c~Xxjde+NaB~=?{N5x5ecWPl;>IXDhxs`sF6u#E7VO(ugXZLfh1@H422V0^V%dc?%=E}t6=_-YTd!F2Me>p2;5b}IZZ4+w=@=TwzRCOar5VH{%==H{XKA9u1|wWI2Qa+X3<i1<|MB#48@rfm#HF>YCP}rL8z@IXvol75rN>S3}%JmX`!);)<n!(ioS@27HJMAwZ-u@BxFy8?fkyw<{bVkBo4V<P$o+J!NGnBBw=24kk}@jdE6R&L6E4HS(&es4QaH8zSB^b6T`j&pz-wU#7EvLu4bo=!u~eDIW64nS3RVi0A5&SLDCb01wb?n_h3k84NhDUU<${0^(!_vSOq}NBEd;V+_fBKpg;^b7Cl(~FJJV)y<*mTGD&pI$OJ7Ci%49dsfKX8%!o;HZ3C9zq~Y%6mj|@L6OhuFEdueXH&OkVkKIR5<BcSD0kC(q|5hT%p=woIP)W`i6%>SL3E*e`w3D7wZyxoglbu8Xzvk_S8_1xRDhzagc?w$|(aql=Jbm2nHtu;&{Q*lQpuqBceZOq!pzs)DE3|7HrRkZW{o*<Ul_cn58+znlr8>_BBeE8zI~wK6{Y`%cxz>muJrfCQ%js_O%($hw%MFVQKACm;ck<OyW&K^(f_yt(dF)=KSLe19^YY=tI4<%}P0o%{P+y~Pe|-eHJuf=sxS#5#N3tO`a*g6Qj1v$e=j>@{^MsOAl1U8tO^#khlDG0k7huNVkCvVlAHIc*{5xLo)Vo5?oIM7kt5@tXZ^io;x>VQ(zOU_QR6%I8AVc&j<%Fa8;j)%Cv_<z}rVT-fJFyb^DY2WM^aTW0<rNq?0QMSK$l1LU;qf&rgpU9=%88ws4tAJ(YtLp3H+Es07Or<JM(oxDk+g5@a#=2cCDV_C<JwiMn+DGUZM#&tH9#5uf|+l-_9}j~V`5I4tF(T|Eae&+Z_CvXCik-6r^kLdgK5IwPz8Mm9?dw~a1*oYa-`dDz6xvLiMVhtzny>~iXUdfy7_cJtxI3RJu86uyMFnWFt9Qt#f)a4z#g&+Zl7R5IgFMEPVYSlM+#>0i@}UnhP$y!0dP?D+;mqMxQN?Ts;juR-1Me&Eashc3-2nUEOfPl;-nWy-U$2$lfn-4^cOu-K#y+eT7L`Z8R9*3YZvBYD|S?BW<`7(FZ|^?v!Rch^9pR`KL&W2j$lBr=Sv7be&@hEh>>y7c;wNdBi5?aE6;|b%Q(i<wc{1oGIuF-#L!8qeXqmWc?-X*=h~9beNGc>*YL8-w=VK#=S+GbAMzmE2WCa%YYxf<7CYyt1Hbrl5?OrY({Y{Z%B?{qL88!K>qB%i8%~^bhW}>S&<0^11UFg1$%3esAUMgZ0hDXyr3;)<5@H&WOG4Rse>6{~n?TcwJk!<Hr|_kX=8&rZ+C}?N<v-_vp_}Z6C<#Oj=q_;-hGY+yt8;)t>LeahqBdq!>kcz%p(&*+TG=QxPucM8YCs^?0j>*g{q`u}hC*oF1X(;qk$BP1#OzECm5E`ohH6@JV@~~=?&gVNMi2JNcG956GqC3#i$WGGSMjflv^7MAMln9*(cg*-<N0}s$JReOLj0o{V>dneA^okk(y`C2ToC{#4Erszjej#4hW|7W>TMu2feq~+I6cQ{9$DV<=bST1j`f}uqXS|&fQy{3HYyQBI|EYDm?l?i-lgEC@Th}u#+5Qtih&Uj-fxfEK={WA6+qCo521~Dg1`G?&H13(Vb?R%*nl*xiUu!#dkrbV_}p7f{PzPlsT$dMYcGex$PyF9vGdG>NQ?wi-Nq~5vy1>Ho|T#vhW+P6jV5}532ZP_Z{%JiU_~JY;VT}Ax5f~`m2_Q#f1qqTV|9EmSc3GN*bLQT0P{y;?+p@B@Bk*2u)YkZyi9ZGp5E#9hAnSIxbSoDasxDfB9$lwQs&0_e2*5I<Uh%&QDUEM--Pa1ndR9N>%DKur&m<PdMvPpG|DP%5Mni;FxMX<9?lOT?;Y@C^v>Hnp_qY}lRjIdKpcFl_H=an9S;yhmWFhjQGj)D^wr$myf7XIXy;J206~$Ap1zAhW=^vM^%k6b%94w2ptD2=H&YWu*YE@DH3Yu?>Flt13AZ%ya25Ci0fJ(|5#Uy1j$XgWiaXjPKj@(R<JWK%A?glRSDN8Jgjz*_LmLK`HZGU8r`-=A0PBK<CTL89ld}poKjb+GG8JHFu_a0b=YFN7Sb(I8@t{xpf4GUyakXtfdF4*QQ?p5KfH!5$Z-x`4)K(5HYxei<ss#>-<|i{+xHZ}ScN;<)V40D-hG?xD=*FYW$0ys>>*#RyW&=btc#LvWYsZo$vt|*>w`1MKH#|FORZDn8N(r<K2F`M3*YF=_SJi=fvUXo<%~Bh#AWnm?5C+$Lw*l{|2O_cD9Y`pEXCZF0<+(;~x%<JdU|$&W#TlCIBM8J>p5QXiBm9nEu=*W+o#G*N&+}#`%u;2lZtA#8ed)*jc%9#Ja2-C^-~a+t6$^PWbF%D``{rIMH}V{94<S$`@Tr~Fvz9Tn>hf_wxQ>}ORIb3K$Gz~fPx&21vnFO873(k<Xh+)P!FQB?+mm9xg=5-6?qPaP$m$|JHuIj^Fu)hSJXB_|k{2$@yvwcAK<`yO^)^=Xt1n9TsR7vp#O0w<l3ET8WCk%~v|~+G<J#K6n0$6DcV!S4;!@;()%6m{dy~rFwEt$zrj$Q*-ZDidr<r$X_mHe0KtM!k)kE^razyxD-`^C+naEDVW;8u$JVNIlZiYVx*=dehh*0yOHV80JX88fx=Hhiv9XZ?`eSOM6j);61{Ch$HYQgq9ba5qN;4tJAY;P8ou{y=WZ++Na>KnojN^fN|^I#p*h&bAZe_Cf@!0OF7@L|G-4PdCyL^^0FSUiB8)ZwcvPK|=J+|m|N4Nwj}f#NI`IC$w{#Mv#zL|4IV6!_^+qDP9>hUT9T^GVyQYgt5zd0QxrvQmeuTa-#!E1(_V%*hU;&LyJ<A)AY*Z^tk=4h<vm7`NMN9&3}Qf&~J|J>cSOJk-(L6KQ#aH)+^1Px1)R*^9$tt#;{N76+s>>;5}Y?&Z_bVlF%^Mz}I6K36kr>|U3rdPbR-@N<(I;|eu4(hAN^Lh(_ix2>yq>p*xHjm;B+b14R{9+&UT6R$s<eqZ%aSi@&#CpIMNa9%j^90s}{;VF2yO@#8@$#7d(aR?9RZ$Nup_yX<e=Kgd^_9uNMI$U)#ze3U2FE~7irt9%kFG5jzZ-e7n_Nsd(>jx5y>JUm3&{g0em_bSr5xIru?G6~rj?va=M_Vjb4vFEPY`Tn@M}$hFCL&RlU~>yKaI@+@nGle-Swv>V99<MI;`$^G_mCBGjrbEJSaVj+b1m+;TSrA7eNZeAFGE<txS`x3P@$T;RLH&#c#<S6O^!I=iYZ|ZV%y<qk4l04@yevw?VyF>;%-DrUz;y{L&E{<>w3h4{8AP?UI?wVNCLUM`j`o5zem=1q1iz+A$n(J54;hTvKA5i0OkdpbC{!gA-6RO_j)0%0EE`XKi3FNaCyTPC*WhGfW-(VzQ+I54>?#16>u9Kh{~$9HPbXdTk;&nXKg41<{EC?_nRZR|Jec$V793s{`LZA05O9ZjpG_}&djGeY^j2YRp(<D!q<oYJ|;FIH6TM56Ij7F9R>M>fnLck3$iQd*pj2W9Pt2-V$@bVqR3>Dgeb)0U}-br^dTiQReLa6S6*e@cn|n%K+KB!EtbY`9T%(O`MYpdwxWIu;SL5ah73;a6@8y$Y-JsO0&H;MX6?nke%G<4iLRa3f^OalW7&gYY%{5U7_v8`QROGnb$Q0RBOzM;Gh!^8Pv?CTAB~z@#9yp%gP&#4oDFrEVjv~Qw;4~^dYo)ky&G)BpPu|yXj>QQ;WsUUcV1PmLx6U=Z%fSJcu!%X>}2+jM8ajw90TOXE5+4Ai`EWRT7YaWvlh%Zm{kKPQm_>Q|5vF6On2$5Wrx_@`T9}F739G8*L8)-9U|W;vNI}^c2!tmjB<f*A$+s3hfyz@Z^`utbM+d<?-y_BdBfZiiy*L(a@B!#iu3{mG7_(~zHKf5o;xKc^;1vU9t+!6zLs@U=wh>+ue!2iqzCHBNK4ZqEuKBPwo3&KcKSGAR-H1>t?DSfYVA~SYko3x8ZpX8D)1dpQ=AX8IEP6uVJsSqppRPK_oaLI^Ew<@CPfQV|8KbEg3kI%rws*S{QiE_UC|dk6SM9iVDz>NA0YzkWLq5fBA=_)1EeW~F+$Ui7f*zG@cfs0Jv`nc6dO{REE3>xe$IawpR0e}z6DwKd4h;`R?(Vri>q~@A>Hi-w9UHZK2g?Ji;7_ky#-s(f|Nc0)A1eo)1oQm%2iy!0)voN^wgG_f6vA<&a)d?-MWv=^BDPmf<exsAGAd!m1U1KO$w@`|K@t2QOuM_EBe*hc~q0S*1~Z$T)Xbrli1;h7S~wHh<7Y(O$LeRb$Fd5Vbb4PwS!m8O{&``8-QLEx@FLvsebnrZVw-#;ApSHk}kZZ&@n7iP6%+%z0i|{kReBqiWKX5QB$gF-opYbL~y_H0-RM$plV^DC8<sqv_AxzJjniyf(u1ng&oY`jtkcsW?C`HchXKfVKR_W#f1y}lb#8uhbZgo?b?izJ18>EQZ@9<3LSvO(?TK#6P*ygJ9DIJzMvwDwtGI{ou)w0awmoM)igG$TsEZsj)#>pgIL82eT2?n3b$lD2`}{HxE)j-dMiD|DTh<yB|8CgDS94_ehR(;IemT`@72Uzrkz+3qqA7e*@lE+angR9tl5IrBY3B{)xnbq1>-x$wWwgLvOvtG(Z^-1V%5ZmH_0$FI_dmk|J0u*v+x-ErxtV3ZD!6cE{qy?r`n^@s?-v!@w&0p7ZG_l3$s9{30mVtor>Qtz*#S<t7y~_1Y7rj{t*!I!JJKwMHosjWfpdGdSXmAOe3T?HHQ?@F_^ihOFGCg7mZ4!Ife8(n35+Il2w)6qOJEMqg%)j#&_514QK);!2;F=N|7A|NrA8!KV8}-z-j(|PVjp}t%5lwp1Egk4aSW}YM^GiBBCAegYapNllG-P&^l7&_2a^8*J%*~J@*Cbf`-b2k*B0&L7~$O#(C+QD%*n_@um_Zba(bzfYSiQ<63bZk0U<?RDA8*;r%RS;tauJGlk<(BsK`~5d1O9$;kvuItwR5A9lyFnPO^%C#+%?Quk+Je)}cgtaOrE?j*|Ny={b09VW;|iv$IVhK+$=!n$)=6tvq+QAI)h2ZGiV_YwoMl&8qsYNCslogh2>iBvXH`xSDKFl}3y=o?Dc3~o@M3SmwgwG%{uQ3Ac*5p5O$TFQE4ISxb2RLf2gl;;cQvIh1Fq@}Sw^r5--0^Lh{s72N0FI7LPQMkd!RDy<?h4~LLZC{(}&CKKTOL;=O)|cVWZnapL>$o+UT{JekX2^uE)ZVP>aWt_^Qc-h5w-hQ6vmdQZg_52n+p4wTm7YV7Q<vL8wSpTx+!V~4Oq-$`tEcq!el{s}DgG!dWnv$LdP5ulhEP*FDf8=4h$e;7meTI}S<X_L^n~hCPU3JR!klI-9gAD@8F2?aMND;g?;=98@dwN94AzTS)QKACk*MaV)>@(pTobH9KCz*o4rmYpM;(fTMcHUQCZQ)3L6y~tY72JF5JHw#fnFES2?mw+M=<V=n$h6DfICW2`rH?pzQTB^z%A_n>`@GF`xvrKKEljd<mB2JC#@!?a=^nZt*#z9wQ!~OH;cj07X~p@6Aeo;6vrS+28XciulGc7o(w?5ChsrTohxWYN^irOS*gBcmZ1i;33t;@JtSVi;flg?#4wAoodc+&35i27ov>5!tWK!*tUi9UE23&ub-2wo(g(2(BDJ1%4?P*m&J!Z7hvXwQXkRG$oDs2yp_*q5)hRO6OUqE;l|`RjxGx#zo>%_M2GWUs<`}A(|Ip#kgNx~n->!KIgZ3^{-1!wrSvA-0)gFJND)fl6Oik1`^W5qC+#m&7-1+5s5v3Vv4^1mCr3~IC&J~MBZ-h#`%*6s<S1hUt6#MLti98J>oF9bQnj(a{rPdOR3x*HXl`2NLnhhgY$Ou~u>xi;75ON(`+yz~dgss>!*$nzLxx!%#Kjm6tTKr1OeqN20+r&00=9j2(2#Wo#q^PLbVay3Cede>-QSR6XY?1Zv4nCsBd8mb}WIOyuR<*xn+>%>IH=<v5Nee9Its12&bp$9<z0NPGfZ+&CXW&f}hnUZ#Nzf{sBOZbygO+_#$6GvO)df=>sffLn@Iof)z;(<U%+v@NLN&N>o9arfOf<6Q#x@z6SH}f8N&uiqyE1-psc~(o0U=!@6J?BZyuMNrFdhFjtQNp=4egP$tvMnI#<nq?OJ4~s{Yf1<#};zAO;qG0NS&|;C(PVjX6ha5AK{|8l9k6LIat6P+cNUN-gx7sZqc&K6#EBdzZV`&-yWPa702G+#F}pPMCXAD4G6%-HfYRBLDRO)Wpe|6Cfo&=?OYKaeQGfs7r`yMj8|1rb@7rKB_WIH&T}HQ1-&bn8{9CE0*3iv3dir*k0=px&6uc<!c-qM{}u2(L7#_8xYTTT)vqysj>fw7)e31~YuKAsWv;{t)2OTeT0oUqPT{L0bR8ABxeULns?&>k4IwBrpf97qvXc3SM>mIqtf3w){3&qib?4%GMWesZmyqbr7&~w`)CxO<)l=!5ne3e-?h^wX<w*$LeYWsB5EKR2F<Vz96RG_v{xX$q0dtnH5d1&EYh6(F|BLWvaP~JtAIjmTv#PYKom%GorU=na`N!YVI5t+X#QDL_8-}0Psk*!xM<mSajm9}}6hSn|G8>9aFnVf7PsJ{7DvB~BPSGK|iEnqLPg3mYh^c0r3_>ERwBa_M{IHMWCQ#zPM(C3SOzBehGFSH#qqgt)<yEwXhD%$)&sFCTC+yzSha|3lrw_i_Gc1Qa-Q&$>YxeomBsGh)Epq_tG0;CACv>IMY#Bh-j^L3%0Wd(X5T~qwl@k$BYUNS4qK9*uV2AOwaW4hv7-`Ib;8?%Qb_wtG-Hd^$2xF)<xYD74x7pX*_OPMJo3ZRf0-9Jpm_^jd-!`gT5x2J{<Tpeb8aH17oPmDrD_=!AY)byXW1$zl!%#Fv_@eUp9j$=1)hLW2;q~|Q%K+#!n&vF-Fz=-Ia>Nn}+r9L9g<|%;ft)@747YrJXmhOnVnTw52y!x%$KX$~M3?-AS&r4IB2vyP1yoVaH<eQpr~8-{g;wHOIC&HBujmpRmYJo}i^;1_e`=m1m=|xbD8i*kfT_A57??gphf1xhEE<My#%C+6n>H4anAQuWwD`{Nc`Bh@`Ta8sFc+bIqP@rJ=u2I6B2u#H$ba@&PvOFS5KDx<u%cC1cp&RRc18b7VRQZdJ6QPu(srPuH4Y#!pMf{ya@1ze%3IwU3#Vz}VB(<vh#cS0r8BJCvGGB)X8faBEPXjy17I-y6`m+23E+EElV@uC12AJSk$XI$fF;f$;dfzLB6HrT03`dRyhOO|)wt-}mlS_N(<!nRZna?b-<35~*gWMTV99DrQ#*$QdVD&J6W=3Tf{at}sLbePK<rOL0Tc?d2Ji9)UEpeUJFYZ6facd+W2+uK^>ZqB2|ROp<{Md)w{krb+Vc<jp}9C3k1Ry0u|qQ8X;9Psam9v)<yI~zUIa@i+rQyF)zjDo2(!}{4HUUc61lXmq;O}L>=<EY`A($axHCe{O4GGi=tDtJ7p0B#W;768YDlkd7tU6PPi|}L#xbglw4XThgpOJiY;ZgyfH8Dd>}j{b9n2c+{uzVW3oU5_C0ls7;z$2c!qET<ub=!MF?D*W2Bs%$0Bv7Q)X3JR@6ZE+daY49D~W1FFkzrREoWx)#|OoVnw&ggmL)~Tukk#L<|(*Tb)G)YKl!FYxU(JNJ)ZX*g2&kr=I}~WOaEokC$*!4HkrE-nHF;ftbN8B(s8c1xga||4bRbOb=M0r(NK4wlz{c~uS~asK1COn?--;Shkd5*uVuf%O=>;TD||Z3B?FY`3?)krJ!Y|}%LVj;Bp`)JO4TI6p>k<CEdqlkA2fnPL4RW%*t-runLQg<kQjlJgWw<5xF+>916HavWVt2MJpuzBU=r!+U*I!_bLeDYx=CKr1v?{EYRGvcy2_%h=ylPMo~yzk)dp9B{_XT-9_L^d9VV93^*2!eD;VVLwvSRv4Fk@!n9%^}o}v-j9~D+p%J&so3=ScGBz+mQWiIYzN)P|hRiY@f@~t4k^#r7I8ngvjoB&N%zx|uwEVyiDk{N<N9=SfF4TbuWLC@**D}Wc9FNq4t3(BzK5Hg&O_r}TUxC_q1hv6oCf==c+S`6tYyg<Z7c6S-?&;SP{2lD)<T*zqjoi?X}393pH%UrQNnb?MoFV^4uR<$80LZvot0^zG}6{-uyU6ex;I*yscWg4*h+<c6!Koo#1iwkE4zIKZoW-M*h<V)8{xf<;-Kg=1|p4cQ!@p*~O&*M_{v1vT?HIANyVALTHv)w{{yA4r_Hoaxj^M?oae%+Kz!C?u-+}g>~amyJK1BNVUiz_A@b8)jSrl%C*2qy8=F;%c=G7e81Ug0Y?&ykHaLO=GPeK-T52Y6N^Ib#*Y;2adEh|+SCW2zm21T-?7P=|II2y)c;2{pa6k6rF;$EGR;Ab5vIUo{_JYK2D{tnoTIr}w%)7?9pKq-O;p_ZC&4-J#nd`N6!rE+P^yPXFuB8~ZviWpd92GRuzLj+ezFgnyxo7unr_@dO{&!QI@yFlBGtfm>E>#hADrRCa|RG6j6hMpYryqvD6ouJ63*LRaMl8gu<O3=)^6k=lyZ1eADA4RK1f^dMw_iRo<b>UoWtkq@O@^dESVHN{f8M~v*&(!=A=PEn9z1R~@KhU8bZh0$KsTv!=0fXgJXkJDKE@Z^u3N$nqcvP;ChNc@WkVJI5JIanb-h(9Px_*w5e5gEnawMf>$L2?R2OOb-jLE=HD<D4tUI$7sm_>?Qs?wc7Hm($jmkq?c@9^sagY`|f%W^*wmO9Ev`>jSPP@;%_Max(2F!VXp?0+5z~aoZYhe#PF%#|In^rfEJfr3Yk(;rOb*;AUUGcV5#48SYzs<~Ky%V)K2~=7bh<C~{y^87_;Iwr;M7jBiCoc_B5UuO=ihKBMUL`%sVI14{0Y;`L;CJq>_yCQ-DvG+E{~+`?ohh(SvE(4r^=5J^6L!fnSns=A%F+?CCgtrk9U!3CP=o*lMTtWj%s>UVJ4@Ry{lJa6_bsp=<Z$E9u;Z6f#<&TO!$rGv(uAkp4(OXactQpw4-B|FeW_>nk>{eaP1mY<f1Z?iKwuzE!;Z2BS&kUXprN>|#E4Kb+DEVA-h<M~n=X>`f&bIM2Fd?oN;D*~dMN336T;gJEccpyqn-jAqEni#o_n3}ms+r9gQCzW_iwQj5X&v-|JkA5K4Z|B3mG7Ori|8>GHcv@AU1*edoBh0oy0nU*%FO$t7Y3C?XrNmsqBR_CN3&BHCd!6j;H*3rFN@Yd=R*c(22B?Ka5yk5bX*QK~Qi&*YL80(^xlGU!F;P;i>U0{t8OjWXBgcVp<j^dSP@%mkZ2z6o!-caNaw-!AZ`d`wV}t?$SDuw7CwVYWa^JK+ltJMp(*BZZm$(2^OvwDh!nmK7;FFZcb~4-^nyQW(?GBYu9Q~vK7m(!$V58{}1k74bg1WfwX*SCAQiPcu&psSxmvy`vTr|fjHd|tBfh(^PcpVkj-TBOgb{%+Y@)f@*xYYuc?x-_WIk-+a57Dz!{bceB&2M&gH5^nS?~zj3{!)I6+#QJdlG(My4sSRN^@4QHod>KkmCA57BV`I<i53(%`za|LNz|NxcFd@l7ZOQ~nn~G$^99~@b$tJXx{E~AIYmG{7D^T)p3$7K*1L-L+;0T>RDC>0;7+Kf12C{)57R}tIOB~)R8~-9aHLhF4(lc{2}ErjbDI+WM=MTwY|8bj)<(p9s}Ms<DN{-*GRmFycDKdu8D^L{GdKi`1K<O=15ATwG_e^XM2LA&){G>BUUj1u#x_Gt3X!X*MA&IjBb^z-Lc)j!%$QT(x$07Jqav!ZT-C$K*TZ^YlZ8&2w~IwYLsG@IZ`%d0rLM0iOXKaO@r)~LR&2vD4akfPtqzARR*g)IdN??E<_3lR&>0%1;$3ST&Bo=z@ur2&n8(<3q-t-LWr{p#8>Gn*X;X#;46JoyV<XB`D}CF@yeWhq|HggZn9J7K)Iqr4<Lc{|96e*6W!24c4;V==w(}3BA&m3$WvjYnlkBlm$CU6)%PC505g8yxCg#ZWpdr;@ibZw&ETU_vB@}wxFmkIy*knie+~CURWH*=0+izdC2>-R$jkn$VCZlU#eh-~Po@Hw%GsAR}#55vwL8=;ZlIuv^?0B7w-VZt#-Tgbu2Oa9V!zkl!WR)+WbM{z)_oajGQX_l~-`kZH6*Pq4v&(<ps87Ou&;7dx*|p(6=gu2eE-Ek^8_mK4w{an#kQ0q|e?4qd0=0`N)0(7_;n~Z>L*v2YH8t;PCBL}L4&`$agJ0S#fWQG|(9p@{Vor=G<KSGtWJV$~KrA@e*igN=G<agdgpLFYMcep9p*bfAjyW+I3K2*^Jm7GcJRq48OoBssXh0&(Oe-_7Ga_Ruhhp#8icUEPEBA53(GCRWmH-cAqt=RO5TU^$Y@G~`d&Q3|q2wpc=CS>2_r}<I@k(5*I(I+9Azeo}vhUnI&+L0=4RuG7--rDB^7#MVvT@s<noDS3Y&uPoXCes}`d@s{9Xr?0t<+XGhG6F-blLoK|66<HWpBKp{nv&uKDaOaEnIH?2z8s~y6=(?NR&{YWz_HI-m*V_>@59#d{1uoTlXU59a+ik)H}MU+s<9P=iqzrWn}mF&g=U!%<l~SbtUsZkL=Oi+vpr*$PUVqOb0^degEyfpOX*&?Q;%3ySt3fpGFzwcfWP*t-bynWOuAEK6GY}4=y{G3!P+lv6n-}*Oe=`#g-j^+hcCGzPb(}jJgoEJ5hfaVfXfX$g%S|nH;^}<K7K>=tLl_q37X3h?`&Z-fsPpV_OYHpB+;~s!+)0XW7xYWlIS@_|Lo9bzC@0GL|`YULZ;(CW*<1(uwKBbZR7wgu--yICJyqbqS2r5|5gQ9Oc72N@--wo*}B%*c53INJdOR8SX(!Y>UZ!)Ts#us6*vuE>`Sf@1i6womzti&Mn4@FtES`byO)xY=dVrc9LXl9TmH1Ct63uFffh~Rms9I5}bvF2^SO>L<-PpFw${;!5S<yK?4O16eJ{c!f*k?+_ff#D$!Ir%964`n+XueD%q55CZ(hUh_X69IwU|!RVaUE|J&`LT*n?;+HYs)m@#eH3Yh|AiAl-&b)PRvgLE#N0=dkNJ(uz^2IIcV9aV8~kRiV)*U8H<_>cm29cjcgdJW(1M|=_!Qzz#9AeoaSV~JX{@1hoUX=RI5B$2U*3{~xo%RX3#g!_Y2S`ElDfl*M%2U7wR&;T}x6kyVjhCn?s6b>MPBmm|jWYiL3Qh^hQa5yONzzH@;Uhi}`0XQ^LMgVc3paKXVLP9<tB^ryRgAvhW0A)bH0VD>v1;j&h>0l}<U_LMn@`=z!Vg%v%{09irf!A)O%Zz9?E+CMPiRHruA3#VvoC}DB^MRv+W%JosFr1Sinh%@~%m-9r`N&M*@MJD{kkjG*KP({}A2cGLj0Xe6!bGzXqPajY@w8=l$&cmZGZ$RCn=>3F>?}AwcqR;_CMgNj!3bPMg~U2gNEH>7<eG;_CXhssfas*dOY!>9=={_>u-ofca)9Km>L};edl+B`ZK?wj7ggPfFLTuGr%vO+qDZ47=d6?a)7J|(_S67{S^~Js{#8oO7q-?#q07kzblHd=6PLrmt^FD!Z07Zaz3`P+zHNQJ%>87%q<h=y{=6qLmegmx&N90xKGum9#tf`a{NB^Z5v%k@=U`DHBb6b`c>$Hk|4GT{N~<%oiq6*b;J~mK!F}8PVrv-KOR`zz#^P~19FR8ffNqA)ae4duqqjc%=+VFTpsK~f^>kP=JIDoolHgpFU~_Xk9mxyZE5;S;2M&^kyS~!|I?9#K_v5oANf2n>h)r+zVP6`Ey9;o;toq(11{#38(D(W4Yi<|uP^hF1kTg1%BqR*j6-v-Vfs5G2)atEsUENnqN;vmQYA2){n8$4huN$|!SDp6)MITuRKI?w3J42NcDqs4}t?tbY7SaHu3(11iL6Rg6lWwa&)@P88KFfL*gYQ*pbm(ne)C(h~QMhcKNk_!PHqv-hHJS}dquE3(a#2)4FEm1vprL_#4Ojz}s0PhY!2$#df9U_fqQZiL0zySSDjLQfu}IKR@_#WZa*}%|oQu4aPV3*ejpC+{u}U@IR<EM00YvTg?&ic#FlABn2f4juW`C`+dVhLj3E0{OYy4hKSrQ%GtoP!RBveE}NwBMflB~=`$96Q0h>S_;cxrY8-)2a}Ok<%(91Wu~<_uv^SCwiZA2PTvOZ|%CQoj+aD8@eXu~zfa4%Cc37sI&tV(s(zO|T0Tk#S*|fV8B!xcQ8zg=)og8#{;V9HnpkF$kNpelv|O+Puf@Uvn6pZrc`_vg^J^_a~RV*N*z&6tW!+&5!LG!nn>ogc|*8Z=Z-M+kB*t?({K7k@@3ZVD!#$?1V%*9fSw<mO~`%bQr%rcA0%qHboiI$XtnyDBO_|_B;~lRGpKm(3T3J{@XC7{~d0~;o`xWlwD92ku;-=IaMz*I?VH7AN|abM$`OEp3E|%sn3j26wh>u@mRRRolvVr%CywKVw5vRu?r(&FRi%2vQ#qXFWpW_mv#8J7?o@Hx?+?^W#nWk^P)cVyG4{MiB6Qyq;y^rl{GDpj`9zBFq}%A^PConQ@sgBW4UZBBENghYnDt(i8}c7U$dt$j1t$H4>jFG3WZ~WDpAfxG1k<`m=yi!oOqC`EQ>PB_4$05lxBTCpT;(gs;G<NbAoc(Us+fuj_z94ir2(gsLtb9kx9bQ6P;XAR#a_}m>Bxh21<t$s#0<E<3q2_iEc(1=rUQZkVew&wTV8WG&egf4LQf6Pm1zPl{&LCF%@x8(M$J%3TX@mPDNSK4Dpo3nXp+DH!Er-e&1rM=ZtE^D2(c4nTUPb2aT9&I2z7HUm1I$JD2}ljFK1nlk#6WM~^GjLwxY@E`PrmrF`r7?KV?9_ujq24nEk5&cGpj<+m%|9($j{omc$(*ATqo5;VPXD15;1dmBeD3`Z?0qcP8H9_7pshgs%_jMhXr8Prsf$l-esGF%yXPiCY55IDf#CrfYn9^1kgGgLTWkX&Ev2w(JnP}}8W$Q>Pgjp1%<OMZ_dw{IE#Yp!{AW~4E;>m;dzof=P(hE5_D>U9j4U9vYfkVs!wcH?(ZT|4L}p>@1dFWBa7zS|1)@yvYGss6+W1{FvVHb{~Mh6)D?$pR@u<suf@xejhD1DNMQ0u*P)OiVmd<jLqrzm~r_!JMqv$BGP|2?NEttpJ5xC@S1S#)`!{3ib-O1xJUCQsQ2sqHrN%6?Vd-9f)=wLm9?qBV)v*awK_XGbx0F+O!s-g=BtLS^CtQ$u6ddYCa+|K!i>%EXnTm_1Iz^)V;e)%ta_sE>2B@MW91PdLVHC1CaqFK7!N$DFfaN>jEB_79atTMS~kSw;vn$<JVY56IB~`WF%IT{!8cwGMEC;9w9Lnp=a49`|`%PaaThjxbCs?e4ZH~oJ@-c4=!N%*`Y(_;sS;T7wVi(@P6PBBBo?2s<LJX%8L6xGn*GpMCOd$hE7!B)EF`yGslvX5}TY<wVX(fuV`jAF2d$8#{Tm8bKVZ;9VQ$p^iDJY@Vm{|;_C-nXa4&^wV1Ha-Io6!!gl!x)p^r@%{0oDk6~|-cVgJ{_1C=H9^2?tx!^txK&l{BwBxTzu0RME!V4_cUH7y<>w{w|<1^7$`LFV%ML%uOqc20bD);er1p6^b$tOKJc9GS2_0Ce|Mt8f)f0-2A=k92WmlgT4V$o8>0@~QfR63NNsCwAB&+@o$2jT2DQlMFMr9k6jGRRiu1KSs|+}<+uu5Q(a20~*x4CBApS)XM@Mr^V{7Jc`v^0z+d5xLMXcuX3xN%_VSQZ_chF(SY`En<$VDFZ128i<iz6O*OMty*-W%4Ud)B<Z3o49peznd`F6)JsRp&=3wvV)*T1kUesnBMJy7Q(K!dSSOM^m5zr!fl(j+Np$@vn@^nUla2$-q)5Dk<w7w<!sEeER>!2+p)2Hfoy^LH&}!UEzQPD!+}+Lxu1bBo&v|Y<F=(h@fkHxt%7qFDEpiz)6P*Z+PDF%y)M<yUcK9jRgfT@T2~sX5O(r4n5Jbd4%*m<?UQ0u4u5HhiZJ3th_S-g5BuS1xDwpi2ULIB5XxO)PSF*D9s#t7Z?-+?h4~$e^eaeIX?>xbcpT<aun08!DZnNSys)|(f-?7N0P`>%)n7LWz_lW*;mQY6fk~r=>F4#$53Pn;dW~3H$Jk+Errt5^<wCse(TCV<$OdYXCFc^lTs*;XLNhd;$4!8AYBRPx(t_G_+$#OL^q!1_tNN@lEoLF2ahz0?Ix-1YAFE+kNB*r`~O2aVRg@LJ<1(8>+vZ!T=>V!6~o#_2@@MXJp5xU!s-`}yBp>)3+w|8~*mt8xpjQPRPK5yZm6;w{9Br#@UGAZ)yw%3$VSVWl_CcD_XI_mj!I24D|k)%#F1Z30t+O6UBD(2MN0t~1dPenvGA&YDjWy&a>*u>mY5`WQ{VlpQinGWdVf`iCaCBeaD848?VqRVBMH+tFXufNw>L&@w+HF7&Yq!8KO8#Vf5nrNEbvg6L&ObW$zhL|B#qp<SERLR@c6BFd^@lw+yqHsl777AlMmRVWa@40$wDR-MNVQa<LC?K|%NeR_1f9-7p5FKV_lm@als3h3vwHg5c005If02m%76bZ!fXgHcBS)A$z^uY*J%+Dm$SSg&TXpDjxXpAxhXaE3406_u(?`4fNXHbBK#3b6uBf5)8BeTCDGQ&fBK8XNsCZWV&+=J9y<oe=fYwBz<OkE0<({<twg(Qp%Sv9Fuh9<Apb_pv)izHrI_yF~TTK8mVa*u{S7<Ic9a%gfg!e5hft>rdARcyO(yjBFEsYuNCr+oLPdtBuAjBXXpO;Rek^_M!Oh(5COe}qBUK8-);^|ASz+8JTbm5(7qM;eJ>oqOiS#V$M<z4kYgh?t4#W`fv)>*oVQUdIs#h6&c9KMQCVr$~T(Of|keDJ>K!cEVNz)yd3DQb=QhP^d{xztl}cp(OjcdR^KjmxrVsc0%CCOj6xTN8;+TQ6k&4?rQ}lC5bv?9C{d5h@|9?_IX`gLF4+DnksiJz!inBq|m{j#6DO6q1u&K>nxW8qVOI>HB(F0lLv16s&%W;7soSXb{N}vb)hLMv-hx*2h6KcFuFomSy<qiv4i^9y#pgBs=nm%wGhoB1<Q5%@x|^m+fJilvz`0DV8tV646`Sjr8-9EI8rgS7=3$%<brmn2o5I{9&rgEKtb;W1;gRVaYid2GOBkoEJsD#c2LR;m^F%x@7_YDc<TgRk_p=t3cr;ZN((>+VMSrDlI%DPaM0!wM5zo?-=Ino>;WHT8FdbA1>6=F`Aph0Po^K1M)sHykmPloi6P76>BQoVE@F_i>(L{ooSIaZ0?d0WMm6K@IUCg${?>lKauzQRrfGW^5!{tcW)&$DfaVHZiLG;j5m7XN|5Y8bm+YZs#3V1Rk%H*@@1*B~SD-)FWm)4}8KT$NI93Z+2lU4I{5LUfLO6p?DvsV$xy<q!o8>%Sl9;YEMp`ePiOQa?sLQ^Kz<v+D_Sn5NFB4sSb?$nWt4P+XfAH`f-Y3=iIHkz2=o^ww8f(CLg*PG{4NTZD*4{rTq{WbSVd(I2)iw5kZS(!$6A;Dym28s;z>1)(cl@#1X3+iM36f(4W@QSmPN;41+0b$1Nc9z;lq-zLEysnYI;yfH@ec;RH0*Zt+FB#eHcs~!*(*W{W;mhgXyi}%!s7Kn1I>^#Pe{hbFl0%H(V)Da5=*^OF)3j(5`Qf%3+r%lLd{~S*){06!Qvof;y%G76RZUMm!w2}k}5dzi21a79y)a9MS?jK0_us;&|y$T?WZOtO`Z(aupN>G{Q5Hw<gdeh(x(Ds^ZT(yS|zo@2`<kuV7qM2%kh%To7%SUm$)~<LTT)yTQ+r9`z$>6cQY8agylp!f(m4V3TGqAfX0glXw*~MI(3M%IL@XwpNF462tRFm^-GUiu_Y<i*luwBV>kxT`*Y&~*gPP&)3_Q@3a@^7*S{9RCDc{oJWHx%56KFk-y}-U>C)5;=x!6QmZkc|0H8LMoe&52$47zyoi${#O1&Dp`DR&iolhFh_;@1ykOr_E{x*FQIjmbyQP_yt6(xQ}#e^$LdG8Jx0YXPKU5eSkXOC1iH(^AD&9+`_-M~732VGTA3_h&r9CQvxUTd3`LWTQlXh2uE!DRUylMd)hc5_<HOlTy(qM`<g26K6E!odH=hZKY#E<5*GfA+}5W+*P~H*(Dld7Lysg($U4p;Rt78jB%eN7QGPp&14kwCe~=l3fw0(spI0{H3M`+&E8X-8kA!YZJ0V{WX4!F{CI~X-FNq6E<7spPZzb+J*~dBg%Uf&K|`E?+ocM$hvS(54l$OYB>5+(RG#rLrUu!Xv(^^&5-?yKeP?@QG#X^hk%tFaM2s}vBaKCH+C(uDjn~<P{KL7lhxw*s^~XC;DCqijf!;Cj7fN(GwZ!na;<}6V(ARhP8Eg7W1G~GLJtubPAc{Pq{4P-OjwaMt|(n^Y_X&TNv<zDdW<_Z#Z{-A74T+Lr4#oXCA4EHSLk8x0Hpx4p$tLhR(mx>avIg$!B1K5O&tS13I2(b=$jl;c#eTpmcJhA>B*piU|PW@N0qD^;K)~k5q{#}5L_COf#r;xkw}{XbkwOADJKIA!9<W5pw1_u9gq{~*dbbVQ26v=#c)b=T$;sN$<<dY*lk(?p_wI6x5M>DDM`9;4QT%=fl3@wyU?il6jCc9i-${w6y`*ymHZg;&K_YL|F~yu-T{aOtW;^QYAIq#c&h{(U_%oz4*x^tAU3d;c+R-d^D#6SgI$BaH0jG<f`!PC2D=vVbqlS_=F@7E6WEwhX+~q9W0qW5g7Q@m05l(9PQ9Qr=2>`h1%y<PBqF`hvsHjV;R?~qQ)iL9;^puC0Us6w{_}CAtmip)QYB%JiKVNSe%}b>Uh+m*^H=R=(HCSCSFHi-Lb0#8!b1<yyfF-K^b`|isqnzT9J(}boI9FwgLjg}+L|@*nA2w<_GlWq(3#a68Ip3=_jys#4a%H!Bb7PFEj2<((U7#pi++5Y1FEEb5Gg@g;VKvct#nI2+>e1+)hhP~rTmu(I*jUt5D_Csn(aWs9pPU-krGSYGf^c^VT_Yhjcu+&2<A+l#wGW$6EJ!xEuEx82((@YL-w$tD;79)R7+fVv-}3~YxvNy6_hSG|L|1pl;RD%&iH%>=-#cjir{9+*mKXTJ3O`HxhG154-q7l1C?b2_}vfJq)%~4Vn1s3M5B-^#QOooC<nqWPU#YM<0qL~t5vs@OECR_YCDpky9`k_VVO73(<`OepRLfT2qWYTN6qolr|n1WV&WroxxZ5a2KF+&C&4LC+I+k$W^$GQ{tSuopDvc^C8KIv6!Z~0WSUWMad0}N&=FF{DZlk92{uFNalKAq2|{L;WH--;;8~cN#VnmWb2ycN(DlL-q44&YLy!P<p(Vq-AA?M}=8W9z@}!n1kfz~@mKB-T6oD3@jJ^c$lbPSOkI)9NWt(<UwR=!pwpFN!#Y-fwD^fvgL~Rrxu??k|@raF0296`Pek`u2ece1Z>&L$4L82wLSgdBGxoDsN$E@0MtAlSao(4+x$ua6WBz`NzQ+;vl1BV>a@cp3eLuvzDW7TA^@{0RWG^5GOON_B`A%eJi%mW~P|4O7}flCSsJ4rmHR}f0~gm*pza99yP4K<jw^2Q@ao`OhYQ_f|SzqR2=FlxS7Z#5_nZv^Y`pXe2oB56i?6%$_;%2;j}ThsY9)~k`dN>ja&%9Hw-)kPD@<vHy)x~@k1H>!GNeP~i%@vN312nQ%U){i8t^GZOa$6kuC8-XD}MTT6Ou6pW2>aBb-AbLHm#n`Uw)J4^?DIFYz;s{sH@0S)P2{2z0Z#T2mfe_8MO{Lx#nIDoMQ)TO_74oeB0zu8DNCQ+&I-uK?F~5a$=dhE}yc3j6HJr;rEI_w-w8o!2Wyig-uh0ScEh(2_q!CbFyovY!;P<Tou9=*a&jXbuHJSJBR6N73Q3H~Jxc2R@z}o_=Cf#fde!RqRFU?>YEejL?lOrfE4c-ph<OYq+M7RYT%THif4wWBC107OZNdQ@Rl#ypPCW55UKtzv^*;x`;7JC9q)s~Z*jDx7ry6T82@ak|MJCrvd9qyk`%km+XDbBddr!-68dFu))95Uk#igiZcbr{L29RMq|pgHFkO9FR@b6QQ9OA?nFYRT`L%#0_K+dctp_%~ME=eXu-wSm~<L{QZjp!6xcv@BOvMm~O&4N<P+O9|A!h;d=rIsmC}{5%z+diGMm!lwgLv_kmF!2MmT?G5E!AsA(<vWzw)&tSzT0c)5~&r=d7XgILcZbNzCP8;8K6&fKXyFXcH3ofO2nY{xVv83^Oo)c+W;PtnT1E6A>z=hz<KToV8!%q_0U9%BN49knX$QJh!Na&KT>}YH^ODvwWH}pJC1zCo(NDm%Tv~C8Ngk=!tn}bRjMC}xaY(B~BCMiJA$^*D4g0$7>7kq~sRk|2&O>;WJ6o--<8HxwPB$!lK$tNydVjLaJV*}#{WD9PwQ!ybE65D*DWZBM>A-fywfN&9f9y5$^8<(r9#CZNXn0eh5eCTuECN%mhs^GKJ1DFce;4AtPt!?>%vW=3>#q}}ds|}jqGgWcVtZTCcEaoQ&8Y(WBW7d@V)4$=#)X3n<-SRkCViFRa?-k(CTT~{*_><Q%Y2I;@&J>$&e7FI|1R>D3G2U=O#poHVS7-lVf&Ix`s7u-KlXF2ByTJ6+j}%O-+W{d4md((_QUcPd`7fBDmoCLPtFP<9=H|$peppqmj&22B0v@|W7y_@}gkd=UDbde5WUo%Yv^6g4%`)NGWzoIzquGu<+D6w`4(jY?QJL>6hKB>nM|e}@S4&8jeB#U1HoeysabtP2MeG)K6;4*#LPut`?nyExYoa(~KVq$ay8W6-Z;7(_L_qE9#NKq49m!Nf=4J78jCjM>mX~upX*=cUHGB}Jf?6#ucW(2?paIUCUt{{2uTj>{N2a!~t94k~2^?|j(@_Z2ejC}8$$w*8|3sy-zw_A=Iz>c6@WN`+T&Fj(xsO|6SiE=ZZf{yn{e$=Ufv!|Vbj?Gn0oXg6GRs>1!oge;b|*{G<Zv=0O_3MgOluS#`&<*DcY9DSVo;oQ5b&n41+p=fp#%%&Xne3a9|X&jEj;O9m20+Nz=O{4LjTKf772L^7L;JjT*Q*I&>wv#6!4{$fe4G?nn#ewzh^b)gr_3~j8wF1@~?qbOHOf$1eS0!sdrTMfrqF{BWBp|W*Dsz(Re{C-SRq4b?HjXI`R!xe#2eu<(qkqxdd5Yk%%PUTzG_=qE2jlBUu(O#_?NMXUdE%1?f3_AeK4~x6{Q$7PcPpkvNR`^v>v_HBnJ`(m(FW+Mkbju#o-1$~gg8PN;I*$pvjZynzsNDI%XZUI$5G`+zp3*kE#`m3W#t{nt$CD+*Xi&e2N>3bX*UG?1WhQq+)B7Yl3N_lSJ5Y#ZxS(O*6<INIYRoPY?`Mo&G=Z#<n_+R@OTZF_UM%zP*ns?$S4t=d0DaeEz^tQP?Q4CrAc#9QMZ>8#|2j9J1Q(FH)c*O(ojv~*Y**-SaELnXza0zBdlLEc!G^V`P=!bK5!$q)=k-4Wr7k&R|Sbl%B!U@Tx(5qib4v7G=G;UyfddXVF%mGA&L?tldTZtVYFs`GSw0B9&;QkHpdbe7QSDHl~wAOd<Qb+2m)A0B8Ipk2b(PzKSrP>*%j2Cri+`Oa3WTx)QFgWyExKk}wpko!>O37QO-x*U7u093$P$Y+Gn)nlary(wRi52S=BZjCYR=NvM$Y#PM3;?zxWgd6fHx6}!e7gtug#DQi9YR<sWS|bmQ)JrSS3k+qm;yk!g3)RW<`h$Zl9v{-71yH?S`(6%rXN+5C4qCLHc0vMAXiGmJWX_=rU21L7Bzw3+vSADhL!&=o&ECwu17sDc3%3+Gpz5Tn0Jle?H{d}C-@%hYSzwoo>m3$D=CejdUMauqhXic5M0KZC4euRhjDQmin3fmz0gC*-uW{y}BY)i<I}u_o^^;S@9rMJiOt72KxRjl&`kb)HTjYe5c>X6>U+EZ`8}}TGv7ST)ZdtO8Yv{+!UG&RMFFOrUDcX<&(Yv30(Af<jjVNy{X}xP|M7PGHs15aI$)o5k+o3W;;LwsND}V%WE6LuD2eG)LXgJ>t2jcB0I!fASRWv0{9x3%tQgSt$);%qaq4!jgDbJer>pVve(8i&XZ1VZ^Sk|$W;^0$Wd7&D%c0$JI7!eIdBE4is^$(;c)Zoxx3_s8>(eLJQYkqZD;nFfV9AGho*u(Nt1fYsPx0tV)JLLO|v2z4<#?2HX0b`?A8&JoJT^WYW4=(nvL^~2tJ5@*qy?;G8KZfRd-&erMTT}3`SWrbq%!W9Au$$W?BL=|8XbA72h|Q605{g$^5r8RHqT!pcH)f{JsJT>AC&aNAj6F9=ET{4$0!BtW)GU+2htph1j_VhTEf1;?uY4T6QnuLK-ylDjozWhzMCR#S+dHGNXDv9HYp0ShTXlj*4<LlJ=LY!T1+#{zOeAA9k<{*;R;d#3&vD65>$$5Tt)+4`3t~P2Fim6woegsJuhjxw*8HO`KYRh5IUA5=wugnxh@;1;SOEtZN9&Ju8`{DF{Dv1$A<36oCf}2(q4oKm2VA;{JEMa-b-%<y?g7n_pQcN;GWeKmt4gjWKJJRufQL)Lv3*kCU@hSRhwa7^FBz#mp^8Iu#Z*BHUD=R#=Q%P7tYgx5{gb~?@2Bea83;Dpn3MCZiI;{N%+f@|iM$yND)K6@OfBD+o<Be$0dvRv4vhqjt9Sm3xnhU>;xc}(8!1j0tH)_)MAk*iyc6sWQJD?TmITr_B6aGJoAs-buIE9Pv$`XP-rj|`d`9Y3`qQWZ6EEQZVXc}dnGn3r4)wXQk|F2iIF$$9QJ%p(prYakREAcSl`u^!_49j?y`<D`?l;b=e#y#Fn*)4pi%%oY;LFj_V&j&38|ZsUu93=<hFYr*_B5~l5mOs;Zh&4_fu`7Q$u6juhCetHhAf;HL0^StW-@lf6Nf*4ryD(j*O2i<^X2-&)2^%LvZWgn9^{{6qWTV+g5=~r0I@=VCXp%z$pXgtrA$9mjh~VPKm2b9*RUdLM;Te-g5xrc53g>v8qCGIXJ0^PsP0hog30oAC`aKy)h*y$aJVR%!S|Kyy=tdowGDYs($oPU4$Ig5*qj@?D#ccRP==V#3zSWfWkBcf97CX_xyvj!38rLViy`$dz9kIefM_)@fVi>D_|uY4b;i<^J1EWK@b#n-P5q`sIu0F+*EVT2dC|pI3!*oaLCeqn@`!{%R~dSwR8THu4~R;(VkI7aUob02K8EHy{179rFf!J>!nqUxgW|Xf+iaS40bv`MxMV`U$CPqjUf0}&HJ(iLZ#m9x172oTjd~4;u@wnTkvORVjp}aDJ$4COHO{l=0m5jaf&LQ}>fjySGGVr&$(<z$PcdB2yG4&6kU5$p{858faB<1u5T!a2qKY?~ppJAwxm1+TbR>~vvA(JtluNr>R*#pr$1d@gM*pe$eCfR^YWUlcMRRtRM})O%-I=;bnO(F^xyfq*R9~SZt7yib=K_dp3aSY^ma3<50(C5mw#r1s41}JbGKqc^DV^_xITegI%Li?+DqG7!`d}@kCG?5vZCuUKk0?a%*!UezxD_&tAc-d^RWwj$QZhG+cnVsh+!XM!GP1wiMbCL{1g~5K0W%4)gt6v9SjW_HO#~&p4OE*-cMU(Z+eGpW)Io~B%r<;EjO|5e3p7+<fX~&LSOP0qm9c^wl_kxv6Ud6zaPx(}<df%^p>kvrZmVtJ1zt*k5TE$(qzl#ywe);l%p?l=;qown-l_ov_+@|8d><Klvk~Lpy!CI}Qgwq&V$5;b2t(tTeJ5!UjS0Cgn)x2M-$;o$Y_Hz4Q1i$Ocb1<dK+*c;w0T=>?cn!Z!4s&cubJAFg<K#E$@daN5*dh+*@otm@xjm;AUuD<55EDd>Kw%4zXCupf%Sn!xykF_#Xv|8Dk>Se3Fjtj7Cb^gH)%JKgx)mV$AD<lA4dtGI?P;Sq}y+$Y8J>yW>UkyL+E#{Es%m~IB==-P>741oKu!G8NhWgkb+slF++>M8|X^jlDB?!**PGUG;7V^O`=HcE0L#yI9n9PU0CvRLCN@@3OCfC7>*k^dG}=L<Pj^fZ;uWNTQ`(fKEht*rVAW)ihEXqq9)-ZbsA=YN?oUjYHR<f5LJiL=nT^*P3Dy=ypE8KqI#uVGGR^`-he<CbhEQF@(KQn0^cyrpx|D^Fp}rEDo|de>i)wTV+l=G+lH)ysPf;uPOie+5z7q0Gs9RP?+(_>enBLbRag0G$p~TUu(n1K_}hfCVBj<qM~$xzd6xu<YWp-hXD41-2my7fz8fqrLg)QwkQIdTW%%XOUL&>~dQ?S8Kg1p<f($J~$PF5TCra9(B3j$})t3-?Okozu(xWL(uvPJP;yUQ_s5iQ2T(HR6A-f_=HG9Q}mw$mG$SbUY+$sa`rahZt0HzZ%SC#O+2}o$=LOY0hk}){Md63La2<cd4X%4=k=HIeZzmzQP>DdgeAMkj2Op&ZN{hX#VqylL#R-1H|<r6=120#I(IzwE6u{q5-n3!mAAfxP~kQ;D)#Pz-BmU<RwezsB*!s{)ynnmJt-`cJL=&Q-ukZgZDz9D7@(NU<-M5C3nOMnWc`1u57eK5?8`w(=<)pa<x?K_<|g!UK%RXJH<0}6?=h%F2pe&*3H1PwOwB3NzN@cz0zEGn--6r$yrF_Ja)GRutyQa5eAx$X>9K?3p|w=Y&=xb%F@`fRouvg(3p*UQ_|-zs{UM%V;OFl$o=dF9CO*&oaT+ONGgmYWf^`U3OZ&7xtREW$f-w_7!2W_178Fp)lATf@@=AdgLIxnm3)eabdf|C1luN(+g#cta9+(J7EKU$!f?T*x7-3P6P4M7xFjFs^+oGr9@+1v6-By@n={h1`p#?gfW=3ZU1Q2&V}<lNCYl8$0%WHC4w*`vlj%*zAMUdT}1$bthT6SU!E>*Ou0%awH+u9gqX|LBwHET|NMPiBtBR?iZcxa*7&)VVXt1<Lw2*YAH72Ne7!@Q7Mee1F<8q-OPweucFw5Bqlqn$ieFc$3%$<XaCe4yOZ-sjFBjrbUEXwF$w%lCmNxi<3apyP`I(<e__VQ?URx&@VHa|^T{unKuNC4!+eK9q%;>#x#dHb^s?RwrR;Sq1meh;9UF&OTKY<9wGD*c`k<`AT-ZoSEpQ_$f^-f6Ns^SHUIV+E!c)gvd)5Ee(nNJHKZ;6GZuW$Bm|N%KF=I2dtze+Yo<&sX&<Qd!)&*OIC@Vs&Xz5X~4k7OMT2s3~)_8HoO1}zyK%Lk2`XT{GKl36|HKPk-AAW-a(f}F`*9ZeYhp`);50E<{Dlot$M3bdkGw<{}6#guwh?N|rhbkY?h^S-(oYalZ#@&gE62#*e1AZ5gD+LMkxe?)3k&r*kaz57|9BO|K)`wV~DLXJR>qbXn)B$-4knSq1JH-7snE!)gk9!p|2ShFz)Jk$5(s#cWWkm$<@#ICo8mqJbL0nNF4k#5kp?v<}eF(Kq2@Pe}2I>oo++EUv{F}z@&rqV78x#wRj7)(zpAtKM?^6{m2u4f33rFPOrM7z|F=?iCXR`T^F^NF2ttVAXv`IcJBLH=pE<^<Y#EZ-C%0Vlj+2D{GwAER_lSC$6xG>VKCF2^YY9>=Owb_`<WKPi2RxkHrQ32F#D4PC9lWu0_r6xz>h-9&gJ2^3O8EGf35A@OYliRyfk+kogpUN9c;j|9K_Kw;kcWr7dL|CnC%=4;1NoLHMncPSZ-PD;_%wad$E;u3c@|_n1$Rqlqe4;>G(BXZ(%7Z#E_$3s5UN~2W^SosI2`DyJ=di~?678r!uE}ZsWpHL8F1`IBRo*B^r77Rz_iW|!R2GiEL#oamRX{qlCccSa2@<Z94-4s_tsyj1{+z5ZE^Q=EjRk+;$Gxy^Sm1Lbp(Qcg?=_}=J5DuT1!#sL<Lb($Q=P~`^yebG{~cW_w#9Uw(FB4Qe>3dh+_rd8dg}8J1CcRxW+IS`c0xzeU>7S_9P)cJ0;~ikj@5SmnG;tKm=K3X^{u#*U@{Kim5~AC*U@Lf%#1U{^#TJif%quiIAyqj$qy=r!7~YNa!kV3DPZAy6wXWE|1+U(c(DbXM9*eAA=HV3!7R&3VTX78z+hxW_Be@-6N6N$9Fq@+lkYm`v)VU2{no3&VENdydj~S}VO>;euj!yMm~Dctq$-9zGw$+0rl6nOGaK?f<^KucGYZ4Nol0H!vXx)ehm`-TkCuhmj<c+fh?p930Vc9uUWW<|5EkA0{mOIoi^qwbK5DJ_6FDV?H)lKbW)zSML!G$(t{BkCq!l*S$S6%?tN$}7(`0WpRG=n_Ny}tv?^0l5_p}iofM7fdEw6Qflhp_kY{fDG<O~}U01jA^{tG8MD7mpE<>%L6OiufnP#;0B0)Ejx4@vLLMrsDfFoOI)Ev$#1$Gj9T$vjWeNc0Oxu$65ENp?d|UsyvpzeFW<%}gYMP9=OqDP7D1wE1UJ5O7?XNEskzgLSVHU^C9oiCB<S$|S(c1Oz<PQAviC@w?L!l*AGUk)i|ja*^A3vxq_TJf!q=DTQcwJhk}Txl40rTFNU6WXm=h;h{EYo8bIoBAXNGk94sVm<LFtt`?~Ug3c`{r=9*Zt$pGw?$Mz2%6)TRJgJOA&nZs+$0v&{CQu3{svi*?DN{ETU6HtQQC9=7{E+^VzXJ~TnxHcPgs)z#7LIxa#+#gKXfo0#YLe;Kp6v*iMyrP3*6t{;N&ZdY-Kt-~6HVm{yAho&UG6@{8hO8%GouH`#H=oo+aUX_GPX|Tj8H8epNx$);xni}%yk|LzVFpa4mFC+mD~-u*W|h+w57&f;7paj6lGC&p4ZZ0q%t2Fq;UyD|KQSi*Dt%TkGhd#q6X9!Xq&PriD^e5s}uxQ7yu|bt%k8G<-fcZUK@16tHopcozKl3sUcEE(>H|qAOmm0-$>2@BBVDtscSnxsl-I2OrA{|1`#GeF!&3}EE|d%sS0!CgpAg1)Y(tyWkvtR1pi)<($J{9J$@NyeOK}JqCEzrdp*cFxkQ(ho&IagRB=3O5ed*QuHIRf(@(!bjMfSR+b1fp@-3^GavlS~4hhp_O{WlLiNo5H8|%|j4+2hz5tJr3oI@GTPh7cU_XnR1FIR;K@uzVr2$>+AfHX8GZ#w_H!*OH^fL%#Xfx4{41J^4w#qdjRb?f-sZ2dVK^?Fxk=5a2Ft2in<9=ubD3{Z!pMGT(sMOVDGBA3#yGKdP=LH&!|sTpOBgQ&$AcqkNvN%Dpn6o=j$EI2<yF7-#vdx_aF(3GcB2nKjs1k~~j!4I3?fc&d5Jc;-keFqAJ25HRBT+=gaIF@!(gisCCwowBULh(X)(UH^q5UGf=&S>RHqfck_)mBaTA0AcS!lJ));7Z%x8mp=qkPzy{XYwnMD&d)LNjY-`^PVLhc+YYo+P_4sD37BKx!8z#@2UV5o?i2+rRYEeWdH+%!^Z3UZ%Fb%{Y@0h9&f_<!93IodZ@f*&(O%CiyUCDOPQrz6iyWn(u%p#)R;HGsC9XcvF!ioIp7Xp0PP3ew@2p<mWmmY(Atv5F}}uKteA~f{sxw%Wt=(c4%LQ*xP#}Gtlc^0dabeMeUF*p$=qS!5Mnm_CECh^KKJqPYMi~c*tpn&78`{y`ig~fvSeDz$o|G0^Sp~SZL0QVLpD;c$i}JeCu(>I(}~(h+M(PvSUv*_ORr7T?@ZQ1R5qR7WE=mlIpnswF+pBH<ZWl}Y(xO-_j13zO~-(@i=`f`#W`1&=@~9~7Rg`j8M15K2L3QIi1<cbRh=qLXI7_wm#LL&WS%;@Fu}76(`B30h0ta|%|w%mSafNVJSZ6?GErQm5my>^EIN#<1&)S_u35nQn8H3%THT~*Ov#;jR@daE<}Wt0i7JBYM~6pmjZ#{n8U`1*yNBTQL}0h0`0~z_vpa}_mN(eedBZP-NXM>u0+r^LT!4};_3(J}!wt|qBo#!#N-6Wm)&zbWG?h!Knp}Ycpa@VECM>Xx*^+oz)&M0iPsq;%br_8C_Jnr~rmqA?LR3p(w1*CJ2z9}1UidoXzi(mO2Br?gIFW;QNwU-z#Z))YO^D#N#3|q}rc?q;4;b!Rs;Tm|wtODAk}=iTkXkaT!C{oe*|aO_fRhOG!~Qv2(Q$GTGJmLoW1(Q)AMqZUU$CfI2cUEM9OdwzJBP=eIt<<xC;P2~`uo_Eo5${g{g^#;I^X*rdXwW*^rks$Smv$sW2_~dM$f0q5T?}>|CfN4t@%`Rp{l;n+oh<j5?yKz>i)lTl567Yd{>>YOoJ<9C)zZ@fW>L2RP!KX%D@%<;-xF<+u{1lQih0n!s*uhLpx6*TTj%1;fI-Bh*TYrd`N@=^)U_LJ8=~Tg-#rohk66klX^Gv|4M;ie_iQt#(CCPdqi!LhsY+%!ycN-uSpMx+Co<t9g&=7)(+Mv?P-RJbtZiFm0Rk7HZWtE#I^}mQDqS$S2G|0Y_4o-{bE|e)hRkLLxLXkYD=kwWO9PB6LcieV9{79At!r>4EkMtJ~p*sv565Y39)-5(o1^P?FFO$VZ8BJq?n3kmc)Tg#wMwEK}<e62eESFrWFZUliWe}=}x0(h+7C~q12;3ov_#t#Jm|KZ1dj=0D8oX8C46e%7&k4qo@a@mejHrD(+>P5h>OJn_L^7wQ!`F^ilF#`LMw;VRvrZJ!@*Vi_4k<94#as;>tLBmhsnUx_VaaTdsN3i+5Z8KqAeiy;?8vm|`rA2-Ng8$t1ij9wpPXKZ!yDnJ|+cnkCZ^u2b~=u~P(@A(LsT9>3)+53~+Gg*u#=h#!lPOlX}zg}9nZFBOz2Z-z2)NgOcRwM1BV<V{+>Nj4UJ@aVD8`b%=?voedi{*R=znhl<sx+ZRHUzm!o*BA3vaWPi|df*FZA|W7C!U1SSm0B;-q;Cy9D^09`_^nd^IS2;~CQM=ld>g4QO*aoNG$^|B_2@QiAF9z?@EVz-`F4Pn4)avFp6qJ0RHyt1nixx3Z!K2tj3j%uh}GZ+!*l2fzm2pafEQ%+okG!&Mwd-&RRpua<r&KAtsfm}=z7qhXM3P`pwP7{qcmOzs0Zk);xiqy#sd5n>pXUtZ&kAE0C&R`uye}7K<#m`7a2mP`}Z*|{@sm8r}E3<+&7xBAZQlTS}S`AVsaaa=5n#gi7Sj1%Laz<?YENuI~=pt`bn4_uwyF5F-3)1dDYqSMqnI$nLf5{EJu-oTy0w@rF%*vXBg=C#+oK_O%Vh}0J-bKb6_H4;&BDUL-Fr~4dsuqPcn~xz=RQgsM|>R&a-Oi;jTA<#y%K0q~sbfGoujXhDOw%3#SS|r^pe)?pACajZJP;)7JZtQjlh0nj4COvz4!cdEd+o-1=^V9z4is40YJ_sH4TZfQT78G?E}maL6u8V#@bg#k*oaC4q)~x962SyoD0kkis49lkwqm2O$k_PGk_gNtLi7>E9-I1oVO=)A6$}2t7M?=Ez*KFtCY`-$IklzG3@28+l3j<SNBhW!xmdol3uP7ay0>RmUhJIdFk>bwLF?1)`(mD#kFd{XKlGNJ>ljeFcU5%+QcOhmOy_v8n3M3ck5YkQM0+XwVRds*GOfvisf^GbAZ0dx@)tTfJBT7V|H)8KIk9htf3pA#;v{2ubFK#J4dHtOc#8J}fW`IcvZ1gFv9pF?>7*gG1aL`y-Aoj(S>c(kUGrLi#_cGNzNtTs{ok{lQP?Q-PlhehcN{x>)@!HwjVxy*Vi!=W$Oon!(NH3ly>?bjc-24|=p!JgGrhl&XvF5zT*FjZISP<^n<|`a|)(8P~L<=)sUBCz4_+!kywjeU>_zDNzc*mMY{NLo~=XNDQLT6mQSN!MTOGY!-zLIw&|XNHN`o9pOmt1aD5EAbABMg)G)*LA8QFpD*H$u9NYQ;^-1f?>*VXQv2R2!+uEi7~m|Vbp5Kdw5J4Xg2PEOM*PP;4}d(WD_x|F>Z5eQ+H3*=nRLNsz7r3O!usgp(IM-LVV^fL0l;j`0VUSXgPbNskxI?C4I0iPD`fH%34f~=dOAhz-DD5yhOgpJrq5$c{7I)%$*l=?mmxsn6h9XySL^sTw1C(`GA44=k#2ez$`;>JPf0!@{9|$gKdH<{woLsH-KdoOP1May&ANQkEeO*zZA^Xy61Jhxov;P5wbU4Au|M<5L^{w9?tAb!abQ8m00@H`YJWlvTau;}!dFv|^0Wr?8cpCt1|IQIIc1Wg68n+>ILmVg$Rk@>Y^JymL~037mEvq7lGStko~@pLi02Ye`I;qwoi0;3Osw1J4=0n*l{jmkHL?8`uFCZ$e9$Tah1x4iPU<8{0M|$M^NhU0DG$)%@i*StFcqzTB>dizLFBPu;`J**S6cy&?|kZug<aDT42I(^sH#^G6wCDeb({Wy=1SbQ6ODUEY`>5JHTo((r(AyeN%&^JYDQ9AnfnQlf(qo%<v;)pA2R>J22ZO42#wDdg2biW_>`+MT_D$=4$u?koO>8FM(ZT(!ARpn{hyA!Lc#edGv<q!u${`IHE7p#V7BwaIVfTNs`yW{ZYa*7gYFXWi=4_y^b!%i@<}hw*Tnf5kAXNsXWPfIZWakb`c)J=&45&EA*${=YFF{dktRlceN^%+W7y%4isMx8g)zmT#w}!L1G#bmFQ#P4#DdOF!EhQ9Xpom9rP4HIWQgP^8~3D7VsCX9soK{pTmRQ=F(ncw#N08nm=7tl1n|WJPTHIf%x$=d#1<VL+&_+xhkld36QO30utgfygIgHjiN;!qOSRJ!{oB93z{sE!Ud0uxEUbeUC=gkh0mcOklloP1bDmnRiu;=dKi}(Al+&H|sMG~}D<iJw!Z#w6&gzs12G}va%Z<87=HnV_fR!cA9<}UrIY`QvSpuN#OS2>~c>-oqt%TINcUI~Dspl{(r5q{9DK6P4Z?4i~`N9sw^HADTe<oVaA%*HwnNi%D5tt_EpqvXe6~A;@@l9&dun39A+yzls@Vp9$=gUju!oEhMFxzd^JOKAbl`eHtj#`vwG{@1M)8BUhH@OOjfikF98SZq43^X$viEL<d80UI!tL=}h4TgGm6vsMct}grdW?vJ&SaB1JpR;V)4@Te1PZtn1W0E(YDW`J25*nimo~l_C>(V)~GnPY%C^@6fz$)~t!S-2MLb)}hz(5#4p1LZtiYb>9(;925#^v=!O!kk`23v!j4WymeI9|uT4ATRe$9Q?!<+M{wec?Lw<$u!X>NeL;=B7A|H@suiryr)wP+(zpeeK8ZX#3^IcLo5ki4hr4j)9g130I3~`txKQe__B+&{MX;2wU;$OD%IoA$6R|^F4)!WNKJE*<pH(Wh93E>d#Et-;t1GuIYCaR<oqO;jqB-a0B<qE@IrIvxFCi+*iE6=!_cPl{|P+6F-nGZM`ljal9B3Q?7k%;@ta=plPrgg&TdrdG@XDTU6Y#H&#0sl>t)>@Y*Y?$&rr(N2-3(h-;_Sdb-2=QW#*NO+{E0H%1;EHF*LD?4>zOzJZCrc0k?dB(Nrx0`97rSF7oWgZ^{tj&Lv#VOuzZz7+2|N!aPVQ4R>=;k}3)Nhh~z;5mCBi?qZ?=m8t@9i_IMQfr9a*x;dQ0nmt+ae3yV-dH?&;w|;i2lPN#8TevaEVsv;S*Gv0?fB!v2l{?=F1^oqGYsN;aKL?}eGjM4WfJ*_ej*3_Y6!uHBYOO(j^2bJkO~g?4g4v?Q+PC-Kqt<`swjp!&p=0N)d?9kg<p%kH_;dpK&?W=&NrC#$wvfB#DS{NX3%;Ad}qKeU<*rm)KN>M62qp2#J-%h(p2)^5W<m9Sup`ney@GI6}&H-Y9IKrf>WO&VcLy~4cXApf9@-lhanPv%6;W89?g@_=2VPnt~^B(<?<kN|Lg0l3hVaK7-uOA%?k8b_%c$nuGKNh4nxF1_^G~_LtrkhzqVQ}sG@btHhHFE`AlI#j<sy+nY!4pw|z4(pHX!8fGZ{QvpMFc2C`m0T(gKMo-|&`@asisi4fVMB-YXD80Vn*j@#u7H6gy*r1jygk)`D(Q<s3eo6#3uz+PUdLYy?s__0hQaIEeqDR*wRGNK(}fe*;@U8Sc0yH2kY&BWLpFV=P?Rlak1CYX>Afg?duCGe0QZ~N`MK%(uDAyqO!NtNjZcSFJzpReqjAn<Y(pZ<Q(JCzfX`g37xM9m(Fccn~rJyhRD6gf<*9=_6o^v9&ezCUn9J}ZLZ#`wgT-mhU7DQzre#CFc&m}vr{2*>BxLx4T6_<ggid`b=cG;`FT-hzmS*&be-fi^f>8=2x4#XR4npqHKlonxM<BJ%{?AW9phQ;E`sA84^)#=d8n{?gr;H8wK}4ugIisUE_&`D3=4#5rOeREn<E=<P_Sy_NNg_lokLEuDw=ws2a#CK~V96c>qZeqgW|$X0(=M{6_%&Jtng17HR;k5bBZsa@%%Q8tY=tlz_8+?mGGE(Cn=%_@r|cE_}>G)Y<=*?kW!)z!bJDyfSk--S_bpvy*t>KVojiuodcMxXJi8c|~D70tNn>+Yu;dIB@WR%W^T1^`q8Ri;rRYs&oVb^}f)!C1o;91Mkq3Co~<cC1aGV;9)pd<xm(b3(vqwh!6dZj~m<arM}9zp4OUf#}IV=+&x!mQ%QOaAb0I^eJ7!z_Z*BfIlo~3bwO#zdg7Zp=s4O2WRxZ7)IY=>MSi%Jct~q491FkBjR8UL->J<PjnVHsj`jCELL7FdZfCZSUliHBR{8DCy(r>^@7`w%LFXaaA)q*B;c<r!Au>aS61pGtz3S_8Sj-t66&M%N|RJ9h#q+g3NJtYQFK2VqB<ag#)Gv(HOQ_>g*z1%*}twRPImjD2&2j)MfRMd)&)b^NKYuG_WuyI%L-=ntaG_&j*$u<S$?AKW9z3;=B4Zfp;zepg5K>Fz9g&0c*YGPEXYG8w$!)L9m@A~R^{2J^`nk3_4(*XG_?S!e1mWbmG7@Fpz5tXu6*YiWO7C1hR>SSO!_<y5cO@|u#zGOkyJNT^aB~SO1_N@$Va$vYvQkgMazX4%FdkFrU6M$TbK1-H5D3fadxiPkk<e*Q?nh#-oi*y&9%^0pA4u2G>QydKw~`%A6bD3r<CZW9H3k^lBt1{$YrfsZ8CoTTu`ODUL41PBT{vm+`W*uTcF%S5B9Vg&QJS&Ic@L}m!SXRI6PH-=M+2{8KgpF*#;$93bOAepq(?Yh(6VQ<EJg6GdZ`KD4hc?VY1x<D0oT8EHC+rSWe|n6Z}Kv1x~HvG1W*}-UIi24sxVb{5VEhE)b03GH3VB6M2rRNX7(E6C}glXIGb+?gAL`H*84rrd)-AO@_ersaX&wVQ|=(N$Ig-#OTZ|jWeRQW>^w}^wf&0@o&Y?LAT`|u2uapgZ2DG40%~2hY(MtssvHid_miNE*ZO3e@R<rxgd?l^^Jkl^vaxbytJMt<X=J=+gQpT;2(xKf~UJ8*Q1{OJ^2t*Ak^ESSHDdmg?`B|oyYD5c?B%=mi}uQ=nDk=_od?KYkJ_9L-wY)*%@CxvUy@sCipg_<EQ{5Ac*t#hNqMrkAd^7ybkA1`#=H_Dq{!PEF#in#^=w)qvmtVSdc43B{6Rv!rTkQ5XJ1h5fA^xOb<kDae`DQ9!<pPFC2st>jX=(-Z2_~>RaP2N}bG5MQZ9%$jn;2u)vr-698G^>K*(Dp4bKUg}t)EHB}wo{tn9J>FAC=uIG^(fNjQ9g-fmF2Ld5%e5rtI;>%5pBn1R9PjmzgFgV+jnD{;II*sJ3Uf~jr7Lv2mpg?8OfdI2gW&6eu8Zar~E~(owsw!Xm7I%WeW#Ry=$P@LIPVXa_I%+k#8PAsm5r5mL(OiR)#q?1#VlsUX5=SYkDF-!BF7*fU<*M}pN))dtOBc?t+taQ#dEJ$h@Gz)aE4=g>fKfs_ILP>hxRT67e^L6S6G3n}HcErPcDn09GKwQve*aX<$yhH=bi8hJmi*hfLfW<iG}G=1QK%Gd?(I!z?Ct@yl4(&qso8f`YCN+MZ9bIi5y*`wW#c@EN$q)Pc>u=Q*bL{al-+8hRWj6OwnUG<euO~>?+<CkjW=AR5KF|R`I%|~L8JpOq(D}75R6n<Qakdo9V3A@NkD0akP^5PD^Zeh)~4}sBqZnS3zo0DUGK>oNp>NVNH&me;Yui9jk-x;Rr@621MmJRFYI>zZ1<bF=wvg159?zoiCqdqhx>+E7Jw&~nvp!EhnYvin`|ENicH0H#v^=RxLk5N#eQE=UZBk;__05?S^X#7^yU{Og)9BoGGGT?0AU5X7EO6c(A7c;zMVKO73Fb%`SFAS+f|O9qJ&X#hqy3J(ifepA7WAUETvaoS_ydAVOj||?RS3f^hPzYg}FnLH2{3FN(==rQM;YYBdns;7f+9C)!09n$bXdtsV!JjqBq<N$#*=63W%SLC+mHVUU;Klp^l^^7;y5$zA%>FM9IiB0I0O^UYkO(=Gz1$gCjY(SN+Hj97gG#oQbJRV}zmIaTBLO(W{a0PR|F!g)bUix8yGG$4%sB-)=|pQf(x=r<zi_*x>C!h*)vZdu1Xzsi*<yWAteN`uka9MVl4>q1Hb?0h~bR=I-Gl!`*r_tD7EG+ouZjAqtq*5{ra|(b%uP@H-y6$!2I}AQkqXhJfkAtg;xGRid^O6YoVZ%w*j6Pk?0N5O)UziHktSpW@&&&fyENrSRA=IUy%jioASIY-{DcE}@-f&|m3Lv6wES=2M24%a&a{Y3^2NRV4Pk`IP_^Xug<|#scqPQ2`$}9BYNs>|WrtCgAHlgui$_c}Z90Z>w4HFs8=H;6hczr>V*&dZ;1C!`KtWZ<7Oo(0>-c1u%`io=rHHJI}?|rKC0eT*1NGh180kL~lihf$tT%<3qepBO|?T2|r{VpcR{B_e4?rtF%R<Bq(bjfot(Y1o-qs6N-zZufn`XXDG&$rcOJLlZI)*;o$geTQ>rf4_b5{-86}d^>+-}fC9<p?G|68;X|3Spd?B#=&1MpWz-%^h!0AVLpY8Ctwzt-Sh65$I(j8aNX4z0T<^Y6P2vcA!5S2!b5#h9$?EbHk>JtcPK1*s-BpEaJ{m?be9yYvu?SJ!V&-~;Hz6R@_ohX!CR-N_1~LN_t4KBaup|{X6fE1)EUa<v)?vxM)l&^1$skKL_AjdLIH`{Snhb188HJiE06dd4MJi$Rt~s9FOlR#H-8{mnTa<ul1Xag~VojPg-y`-#K`l_o-(f2LnyJd2lx)QRRZ;6J+-oCq5o?iHPab683C=l?NFvqo7VOQ{k}TLB0Vw1YpOYFRz$(R@2&`XWJ~w8{p{@woRx_kEIuS=;5f0T`9Nk#F1MX#fAg)_088lFKYd{xOWq=%L*7YCKBz`Y^k*E%Q%hx#MCem^Ky+#y{NSi-70ZUy(q{B1~)r?sh6WN8auK0PxCWJ7o%9+BT57^r9@P?vD1`7YwAYeg=fX7K{8OA2K1k=&sR^@>oS@63H7Ll2xTy`16DT$Ihmya7lOO~}G-9eurN7Baz-4_LaGxI2T!~-3?y=en}085+$0sJ7-fS*kWqSw}WcXvnA|KSNqL~Qo-iU)o@amW*vSDX!N7W%+2eFlQ$>YhfVYaGUVk6CzNV!S9VW{@1dMVW*le=`V1R}Fw(=fa~Zy*x2jI<cmr76(!r{<qrsoeZ}Zc0c5Wt>jr$Xvt*bg=NO5RAO9e5M6W93*Y423QAL701NY$nafMP@u%V%oLYSg8Khx>g@POf&{aVJUxHPDilt>>WwVA4s%w2^x$lSb_QGc^1kVRBCBQ7Cb(K3#_%7faH>tK$A0R`gOPsmo#ANd9XtpiUQ;ioogL8orAIXX?86BA-zc6e{0}wf;9~q`WBFWE<NE|-+k~q7QD;FCb{S3AO?eTEUP`n)^Z6^?!Q%4@+2@ZxR%ZUI>7Ov?4+B_mRMt}9D9L*TH9TQ$)0&G1iDc0-DEonfK8WN85K%@iQSUOG<eQ$ly=mu*7#kbt!(<cRW122lggVm8k&fP8j1ZA6xkw>WpbqFOQqnk4neu+w7nZhJ`{1K|as>$1^rli*5!DzRxJX2j6p`GS}mCRe5)k>~Pcw7M`kE;-&*CmwbNrmrs15{zYZV-YtPQk^EaBA2tbS807OtdR&dhARdO%3Qmpix}E30$}D&g%G<wtGe^D=JC3Ad9l#o&X@^>()U(>aS~fy_(l!XymfS(FrhOMwWv+xgzIu4z2g=)OPnk=SM&9+$ne@ck4vgf-4xpmUE9i0k|pGPVB4v50GXqu>p(8sY_9^?k}E_ZW$@BVHG1F$+mOXn_?k~MW+daRV9gK3`I)&5{W(fj+M$`f+ZSKfg8Yl)-?iPdJRIC;c0~g7}T;)J|L=#OHT`!PC&Oyr#(_lVfF+OHe1DRL$kzn+`gPwHm)NZ=zB=;TH%u0ir(ThPwL1DIL@a~lA*AGb6HxQLn^+aaW3tr&Q=1lobmOn``1StiVOL$ONjmfP}oZONTsI2w{g^M2@Dn+hrwyjufjhpFIJr$4?i9nG909?B*n%o1;cw0{*^G5wC+J_*TrRnf=sWfQRf5&yj~qM!a?KhkfE-repdKm1R-1VxTg5Yr`>OZ3^1T~6W)isWPl%U2H+_(FYvS3nH&ZA#A8^#B`JH8SGJLI)>H5h+hC@cj*TCDPIrLX#zQ#ekL5Q&5WnK&(o14a6O*M(6o(;=cx+i3yX_SslIew??bY4d2rTy`Uta;{Y#}J_2__^&TOhX5E8gNAg%g?tK4s!*%Y7lzmfp7F*Skw~8mCDw1*uLDC<6}w$Ij+U*e=2_9rEbO*P86njCPt1dE(<yUp!A*v4yCaJ0vY*pWc(?_ClAe$&>@}Zm9eDn>1wev_*%t9I`2fEP`}oc|nLo#6ztmh|v`|Yp|Znq(4BU_h{c^L49AeJScy(0>^)9m|*&hUnZxj=Q}|X#Q(FMJ<Pbej@tKd2I=IiM1foibjN@yiVOC|tQf$h0h&pzydwGymfWa=Fr94IZ@!o5Xusj9>w+s4C0t5^Cf5AcFbGdn?$Vccuy}vZxBf%Ijxel7*r{hia^HpxA6P;r6bmMl4^FLsOU;#0T+9>s@TnlQs2l$u!gBlbD|kunNx-gQ!#0lkzQR{M3>nGL!UKpRkkrR@Zl=j<@kb;mEFVgUp7rbN$Nn0(1+ZLk8;iJ#{kAEm(?MVs0GUHgXMV|UKRqDkzgm|~z^#WcJvYF9UOXUWM;Pq4e#+r#WOomf=mWAr4^myQySf5Jms#J_87h@AigV4SkwXA%JrFp(Jo6&}E(E&0a>OPF4I)S|j!EPi94s{bCU_cCq}eer-;ZMTeuc&729`$XYEE+*qS-g;Fk27-k&MHQpK{M6)E<+Q9MG0RCHGpiK{k}i;_N_V_ZS^ws(eg*ig1^E*h7(i^s{wd#(VZL{!3iN>88m&MXlgKkNl8(x{$MZBZvP4^}+Gn(^j@(d}JsJD8|>mi_XX4`kZYXzPvrIe#NUIyzlyI2}AI}JZGg1%M0^WTo<0TBZ-dBZ|HvGh|{IU+?P>fCOzm!6T1l#<RgxV9*&dw`$?9YK$1Os17E>`U=-y3gh><8GH>zo)2}3jIkG#PAOamJen4NHGJKUYFKKSdq88Yc?*+41Yf!)5!LY_Ceob8ll=Dh~pvFo=`o2+Wl1lHMm)S@H^GIuoKtecmgN5>oh%aImCTr_hRx<H_;dPQo=I=&?zxSdfnPEcBTiI~g7wrV_v#SHdG7h={GXXkjI{X8y2Q7wynf~?KICM;`c`kVvCYak<<lE7IPIj1A?#|&1so<`VDFCc*WC;m3FfCn^5nR)60i97ttsUY2G*OOXX6llcWdb#NqV!<p|Jp89vUY2NrdBgcQR}s_C4?vQlmr}kr^|om{X53elIgfFj9^mw_z02>Z!S<Xh_>d5am79yi1pi;k&D^SZ^kl+CT5X43775;vn$hS=s<1o#O^V{f_4mB4)Ut3)alk4=%V=jD{#XlH$C^re&}P^(I8eGVn{=%USX<vu1eS2XY7=KAOKD<$-iy<M2aeaw+z=bb|T)z<L~c7q?q-gRi~I59fMOz(J^_B@1{8t7q%YC{x5M+WP<=iI7FnG`2&W@$me~E^FB&)WAwF{5&3S+He)n%8SHbG3FG3;PQz8)F=25wD!>Et{*h8iri=o1zJiR9g<GxjBJ!?65qPx9RLY1J3_`WlRI8+GAp67Ax4B-AsCnISTd*W<ZzL9^D*}1(nzm_qp;LYA$dzQ6bleQuk>%rxcV2qx%Pjm#(IaD(%&MT;<I1UM6yHE**Xo7d36qu!j+(h-nhx!-rZEENt?8%p<kj!!eY@9_y<YTs+RsuQVc=^wN&gd{P*T|A_IO`I(kGlw^Rg@UR|*HyFXP%hOe;DcQxQMnPl|FZ9myn0?<OCo!%6(fUvI2#k0MQ;RDwsh3(`W1(-l*c#aie(M&;uz`kYaklu|BUDPJ5+vw*Ego1!2Dcau-tzVn3GBJTcM&!q)q5r(tj74An`_Hf5O%i)UJvSnYIK}sE2EBy)#;t+G4=-(boUT6-?8T5KP^fMogmAa)A^MM8|q=0C7)WGnNO*m<shS+SOYh&#4j{_)BBv5^WEc0D&149Idsxi&yKHQ`{Xr7JUqm3Eo>BEwC{1fpp8i*~`KhOU3<y8QQ3e9ghp~OO@5r6+nmp_e;HB^1iB3Bn+*>L|2gJ6cBNv59>22;W)co8&<b>UbmFPR7EI3+ESSWz7i4MBOnw((?>>UA(nZRr$$!9dZ$tjn~weNs4o89UjD)whp1d_N$bfls=Kr`JaaxgJNH)_gY)(*{Qx(K2=E{GRj*jDCkc#EzROHZ0MH>~AL)N`R+<x;U(E74V1{vS_L*4>CVC00W}@Kk|vSytFQhvStlMU;>zEEdNdmi?7g@bT)m-0#TfqB3ES;NT5pVGFS1&#kSKy#(;6fkL&QmlId_X9E6FK!%(qZre(wcp9W3h#Ef*5x+x^dLMe!rOIcMO?IPr)CsHL6upl?Komm;JXjBUS-yQr--~{kg5|M=+t%4XF=nYKX*g;r7BW72<1vzOiAH_nw@G*$ar6W?Wfea0qg@lRD?JPmKzXq;gNk-NK;J2Do!|7A`A6r%3wt^SpiIJoL5|~iAuGXTSwGhLE07f9{U~L^Okpo&|7R?}8HMAS>W6-HbD<`J$9}s!M8J**VVV&UMld0gmbs#>*qD=b!0Pc-jM)Us^?;7}!;ZdAKO_#VS*k^uow?6bZP$RIT>7mS$0@Ue7#x9|iC8^BX8&M`bC-i^SJBK1^L83eh*;QRCgedwQ;q`EfRFTi!jp)qiwa4FW_ldZa5cep&QC~j_kh1Ek){~{?QN!6%(Ec5CP;X6-kdQZ;!8e=U3*KW55={i}iV#*W^MyX|YpWCmk%oM!)+e8mXonZ|+oyo_BU^xpT9H3<V?<cJ8f_b}qk>PKWXH^xmzEIij~wuB1suu?GEp>tvRyeG&3|lacEuz;--yTTxg9=pp1CbSJYO+c!hrJ?PlB=^&itOX`euj_3zS$g!l0$rEfl00Bi?qX?674V*4ir)v{%^c2^8I|{}ur1Mh=Ph8o%co<)%yp`f(NbWR`vk&H|c|wr%27;P&HLdWBO1Ml(np1XTC%$lWT2s)}96HG|giUW49O-s2TerlaQZl_ScIy-O{<sYRhq1%3&W98#~4VaQ1SpOyl#pfcF(ak0<o+tq6hO?tHhFp=>LMiQIkbmraDCWNnkQjzPoh$g(p`|Yw=pc{A~nHsDLc7l4=EQW-5)8-4TD(ExG0x#fs(w-3Ea>-K!S$H$DEd%ZT@u!L1gmqiqG0&vwTTrgKAT~mFSPGd<km)n8CoL(A!g{B~<>JU?btV~9%}}(YhOn(1r_m+!=eYZoAzDlM0t;atfhZ}Q1GSy!zSTZLsis6CQXKAq6HOZR-`s92K9rY6GStP(U1(etP=I_3CO0`Z=SY;I(U~caya7R4=4<Q(n9suj;JCNmFAHu9;R|b8kOm*u4@B?tw@mC`bKW0sfhxsn6tNDvEd@4gHXEiLcP+mB_R|JD;*5H?gxh2$UEO?cYym>vKH$IU#($;TM7<;D|M=3E(%*ymPQJoWVj0PBzFw4uOy>28*dDnGBQj$yV?ie&1Lo+l8_E10?6V|zq~Hklw;%|4+TWGGzNv}~f#%836)fB0uk>l3hD5h66KBI$170m0qIlc+uUb=fC<Kd~rIIFL{og2kzKap$o}@Hho#CNrheJ`{Iw2<syWpb$vj^!?z)H(a6|oTVQEJo%dS@@MB2nZXGk!vS_P+B<O%MJr1QHGh0HG&VX(rvM)Nhn69BNat?Nag=;RC2_SDNmos_)fzcFp_(R$uwpZS76ezv=!sZl!%f?0oA62QI}Tb??h&v+62o%Vvcv2PN+2)#5NU)U@#|aRe=ybU@xj7eu@*X>Jb40!c{ZM>j_jB3a>f47uRl8#95YS^n^9!+-^G{$VLZNku6K03A+k!$j`C|M=j=X9o#s^~>fL4ItzjhFX;wOFbg$J^&0)Y{h#t5Z2IESP+bo_llX^3N}6L9Bf+Cdp;9QYzu}~m96syx!T757zpIb_kISyW3gs#3WukTYvF0VE!YgyL~R*=Qg5Qy8{*4iXRHx~<e!#|7eo5vL#7+Nu(E)@WC@8Av4G}iYk`b9>cAP`tk+c*EUruQS*WOsAyPsyfqRQ{kUM-^NEA~rY+JMi1pcz?@pY4PvTAFt!{?oNXa+hnA4!k6PIJomz}~89m`RymEZhYr2nge6o4K<{Su|#g8|%gDR2^AV{BF<(`?`a3tp^(Z3D(o4m`lw6oXcf`HN9cN@F}9|5J-^<eukA<I&frjQV>@>>A~~`D!@vXq)mK#d+CSCORJa_nhp9tXs&l$r!~7;SsZ6_N~K@}YWSF<VOIu+z}p=0hauB5fr)I}uEmu*+x;j940TmjXqh$|0+4F9wdMaeMws3|_RvH%2ux$7CKc|%goc-e%U>Nr<mfb5u%O(KGBrLhrqnMY?d`+d2PIyEF>VM%8w!K=`dCC3vT3N0plpV|*yMSWPU7O8^{wyR*(^DzVMIC}ibw#luu(DO<)74%WOv}WCqGo_o^yuvRWai;bG=gg!0f4a%8uh1L_Dz;3sgdd#$;r!pj)A=kE1|B;3E~`4>PQ+<zmOpr)i-m(XKiL?v(124=LkPgENg^e1HKe*c25Mvjk(J-(`3cwBlpzE|#-fi-4G;`mdq7#K1EDZqr@nSWh~AqXP(7!Hr95?v52ENzi`*sgE*zBY#emA8;wcO9(dfS$kZw$l*|{a;z^&C)FuZ?#5k*S7eFrBEW7@*VS?Y>V7(M31hG>TCN^jGi$;K=1{AyH&{Re_q2Vor~9TW2zf%~&QO4LpgRynJ%~S~1I^aABGO|IH8vH)<img<^8C5C&+4pPWL4rDpvtSM8FCyjpU4ey+|b?cM|vEEW!PJK%snB26Ip_m9Q*|ETIp$kBh=jRDIt0I4yxr{`&FPP_WM9XF;ift3G32?4m-w@`fOzN0Roh9fJb3s&9zBf?|2Oe^O~Yb!T{%Z-nODvmjh}t!T30ceebNnKz`A5nScl?lEiTbM|R9fa6@8}hOJWQ+Imk&Vp05Awk4pr#3<Lh^dJHsG-x7Vn1#id*tC5K#L!cV)r2;PZkjF^VfL>fQUnATgVP$Iy?W76?#I6I_DT*_6h*Gftu-AYx^bM?3xMt3BwD@3s1qT3D<nZt%ML#P9(N`X4RX!eZB$^hl5>MtFjrECG|jISbCRZ$aX4TGg&YG12kf?Tjde+ZgpEdR6cy<X?p()H4>{(1zn&D<ElE_HKnOs<jCBVBL-*3r;<<to*P8SB&gIpB?83gH(s*?YRw-oZg)Yk6_Sr-f|4-*~%TUy~RfxqX=t<^T77M^pFc*vBs6dNTj}mY`%i$p)n#g{Gr}01zH5EAC5WP>1QUx%+lC=`(pU1vGU}t5rrYZROwfdvnCS2LvCsC^;V+QFOqYQE})Cl#|^^1$~gCualLMgAa_DdscntK7nXX$CpSSu7L{tT)^@$f*=Ay*B4GEVHdaLz~*FtjL6W-4We7gCid0s9ld&(z|L%ArL4(DY{1r9J?skO*z~s1pCKtg~9(6+Lh<4JlivJ!lXv^UJq#p`M=MP6NaqT&E;Q;qQOUn*^o-JVcN{wI*eu1boX2E8{(@XGW_$LS`O0--Zr0$@IW13%t;K=gJVM|A-(OTL;x3#AG>4nI44-qy%moHUjyOI3oa}_HMXXo4$z)H~e$W87QUl$|Y1zXA84=O2B2(DRzv$-l*C+$^3#{P0|_J#D!l)r7?=lB0?yK>(b_zCazfKX9!#O%}4W~@~|5a<@RsO;*-G5K+@;?Il!`Yj<IcPhJ76+^2Xk3=gnQ;vA(G3J|(&FK*rtm*i?;aoRoF7==iB2cNi7cm6nZ^_#I3EdVzLb@ao|QXHuVStYt&%9%N)#6V9Q71wwl;N-ZkkXJ&x!Ytx&jm&IU4Q;N>%YkDL?NK9ew<};Q4c`V~Za0-0mgv8v6r=y4#s$vcSoo+HAZKTH0Lzo&6dH!uNqH|%Lw_?eGP1fy?;EV0gm8|5k&#SdxK`*1`P?&Ot^KG*E_2yIt(>_-(tm~cR{E|&7!pTP}`%4Qsdz5tv4-IBb>4<3$`S^4;M^J*y5f90}XVJ$JKsx?D5K$0!TMph<_ay0EKKN-d!WEFk=~B_mE&7Kr55aU%LBhtgAprIq=0ts}D;Tj9i4hkne*#W3qmiBm$&eJWlkg~~&mLjfK5Xb#jLV48B7R1Gai+o7d_qWY*z^HW(O(1{dRBY!TExk%_$3T<om@gJTV`2ABYTmIP<*L4^8?LecRaYL3d&5H|Fq=OxgU^^_<?D23C_X5v#uwa-uVZP=-B;K|2>#7%Ws7bDnlaws4zM6%Y5i_5Q_2}B%(x+ktIeKLp9uqsFpZc5c(F@;~Eq#KNGBkdgy4u&KTOF(W7Dy?VV)F+$QCMmYPs2zTYkq*-*ESup<-12Yj~e*V*BWbgK~bARR(0jw`Kq4Y8P0Qz|0IDLHIh{M)zKmRAnd#?C90f-GG#ZP}*sIJzw@^S=Hp91@;Lso+3925Rz}YiOe&dZ!?C+CQ3xm`6q?036a(b`7rm!o^5Uv(==r;LUep(<s`G#acksYXz~7o;eSCmAc!Asw5~j{OZ95D0QtCt<4ZfzL9%#z|(j(q>n^rJ9@>IZau}uq`!;ia$#&d#ah7aaoQ1|w)eWI8W#U(aQ^pQh$40}b1D)8g1*MH*xO3SPoU2v2jxlb(n<<gnsU)#ah`ap7NgC#=WBZd9|1+2V*_J=$9vzU>PV@YSK)z50{+ueT$I_jNS?e&Jo`k>&KGGf#YK4E(x*R0O_!#Kv6T^sct{k~3gJ*4j00T-e_1`jGsJ&Qx#MWM5=1At$P+csl}tsT`m8VvoB;zMzx*C;Bp73WA2UO-r_37CW^L_|#^oaWODMIVX@nq^gno4uciG6e)9qxs6Rku|O9yKGmy$;io=V7eDIkI<lpL=rrD0elLT`5>o?w;L2~&((aOkLu4p_Nxk|fQpW0PW_Lj48;t&Ju{^h4=E`9hZgDWwnumQCU-Bgi89C=_CLP!Mus|Dz$zKoOWDz00g=gsz35er6FXHia3Kx{S_bf8YX+MZZ#2&7N8U!nsUL#pa_vFCGf`IhL%dC|$)CTnp3XBbjG^A_UI@5*L#&{Ud6Zvc$Db8-hh*OO=edQKTfnl(bz4sp$$K`$3G3&aC|4)9~i=$i$_0Ksq=pA;UIHY@)Ym_mH41;=|6H>7sIxhdVL<&wqfa`V6QYJgLC281>IqH6)80bDL{r6e%mb5dMyN6x0>nvr`)vP*OS?w5!ccWM;B{fo7cPH%RG1Mf%W-JQcHu)EnKvfybAe4tB&*@V8AUOXv_*Kc+Dx@%}U{`W*D+NMchj%XdR~nJ_<4J#cJ~>Y0vN!`7E8qov*{5Bs2&WceW^oKJsAeq)!dS@7M4GPh9?5Sb+@D{U+l!AaiN(y#>!npNJ1L%>WbwqY=NZSkMzSBg$&dD7be4SD?bG-0trsqfLg3s4Q7%g9#>4^OAM$ck4TLI~-nGM3x&zzjJ-EWBUzwrThwD=?xjTLVM})xi`y;s-w2K%2ZcWQGj+J>f!VD3T)+w@wv=gm}VrAFD!}Tfg5`lHi7vP{asXXj3c@bVb{I`>oAJiNVZ5#jM&?CG%e>eSrp{!BHLmY#FMK=EbPF3M+%Z7uJG!RecJ<UNpGTMf_%b=;Go)hu|FEU{|BO05tw&&;p9@II)%wpq@C%AU_4FV1c0DK{6yGv;YIq6)>JP{78Z2ZlyTl9V+-T3=alnTQFNP19ryb#b+hju92MtL7xngPv}QhsCw<XY$Xes&!oTzz)SO0)zc759Tf-sY4wK^EYGg2hDnDY_Ko-3Pn*lJ54e?JK#4&>D^svve1SW$`UvY;eCI#NwUDp9{wD{7Gejd2Z(;0Ayu9vtd>k@kb@54wg~>s+Cz#tt8B?3E$<u=;(U+D7e4Ze6EA}V@ytuLleWjPTwz5=xtY^kN(*EB`0R7{;BsL&8xV?H?+mmd#W<A(G^X5Jiz?{W!$_u_dK2J>Rk{4doQ_0k`b*2XIt%@IZxBR;V3#JiDm~hXDm!k>R3DPdD<)n9~E5gC05vH0+dZR37yzmFggx8G#2ZWF&5>P>Ej$JC>V`0S)HC8$=te4<k5Czp+7Y3r?tTvJtDqz+#*ZCoRdYC8{H{g`f(itJqPhKE22Mx;+By!<5(0GP3Dnz5tp=z9&O}CWf5{-AyM1c8@HiH>yNn^j++uGZi+u5!tDT%kp>nQ?GjwvCYeOFbEh$E?e<OxGACb5cJ!U%6UQA#hnZ~;Fx>`VE`%!Z{%lkFiL-%4rjOS5Fx`thd#nvA5*X1E9!?7>xysIw-F53NWsUik$t)wlb`;l1b#`0TMgM0_WIkG;iI+27xNPIt@G{cxE>O)N>oE@TI${8V{2+TKFq4?RN^;IV&mNB*^4;JTQN?2tm8`rO{M!QVyc!*dk?32qD6WIoUD0I@jKQ5-@xq2PV02P-!ckCVr2q}25N0Nx&GPEOr_y#CjT{r{u};k1JMKDaQOq>MC8V8Q&$Wha)%>P6r{AYR5yyJcm6lfV*(aPNf~V$JF6cNXtNs(Lw7b(EI}UrIuOWAhpL;#p=5XT{0XZp^hZ21Ao(r3qrHl{2!xb5jBnpQaLVpm8WFj*2^!<PBunB(KVvFW1E}8aCr(opM|{ooxxmq?Y+3VQz%L)GAE^ux1uztjKish#xlmRF0^vh6xyBw3hiVH7zQOAf0N?bHcgd5u8j!J?z38FctEAVQN}5*lUv<tf!o$x_=i1!oZ%;2qez#SUbleMNO}1K>S%|TV$k`P+Yz{Xr)G>O#@h}X%@Cdo1o)G$zx3@Z1QPO*Im(2iDr$&c-rpbs}AWT3|feVc)UD9EE67N7sO5t9oS9G0Vc6OA-Cn91xt_{+ola~kX2`k3Rl>U#1|5z@y221n$tWfhjAK8WMo7fSWL|@b7;!G_5}KJnx=!WG{}LzE>F=PUxb=C5(VKjhh@DOpINiiI~|C$#d<M0<h?!x{l}qAIc`oqE##sFt72`krXiX1cO{)X9I-GSgij_gGSI-*Vycu%D!zTwiq&gVWewTPz-pxbTIGyt?&(-y|Hcl~8mN_Ct;apAKK_3dA9g_B$_K{luUvm<VdQY~*T#FsbK@s??rQN9ipLOw8;26&huX`Dq<!FI?Wh5TeY-oz-r?>QC)6=z7^hv5NfDO9iYS@VvF<v0aLH{hwXDbaKa%kMNZ{u&=hpERY!!mjR=%-rOock)?s#qptT*!|$H}_|4Y^D#9WO{Zxfz-vwF{Z506Ydu?a`Uz6J}Ziht<U$qjtvdjY9W9wMM2WuA>axf5eE5>-NwZ8be61=h&XT#o#T~RoQxNYay(#5<K95(}A+3tw`Ni3m3f=DAaQTC7NP!#ssC8swNxV3U8I+msAX9*Zt|Ns)tIx+Er<+tC48ufNG}3;DiQje-^e|oPi1M#<{e{Yyr_{;#|iR*zpgP47Fel_<k9Bi%MJwS75b(Pon+vV|yz4xy=6X*K96(C=z88EsFmUFNx#0neQRx1#YC*D#}mIR#K{3Lv?zfkxq`v<}`6y6K=(auUKlfTj8OA)tdcbU_G%7HC3VsI(1nASaMvoOqq4a(1Q6XR_{;-XnzG+kZ0LYQCSW+8Ja;eS^Cl&oXsjwP9(45b`mB;?GN66kF0-ImY!olE{OXhsr?^WW}6EC<AYYZ-l6(Sg_GsNev454D?Wwy5d(V(sk<Y8=6<EUJl^C{fsDkZP86uxO1wpR&A_#l8Y?!eNL=IJ0xI<m`G7`*TMeKhRmVK=%d|=VDEx+DCCh`&pf;+IgJt;l4HGa^-ozv{>k2Xas>Y{=S{zmpvvvx#K|Yu%Iqy!on6e9>LGrsbtlIz7*|rGMHWxaMM%ta!4=PI*;-Q-Y{6K9r=-8SlT#ymSPx1}u;=-pfiE~4r_h|*ygV5c(@wUD`58m6BCO_lWEZs6Rkvsn08v{5+fqoZf9c7#}w#a`xB1)yl@0cl7fO705hLkN|EP!!*j?=g36HviF-sup&CKMD-d>AwD{!|(llm8jW@Znir65jaHp1n*N${nztX@;?elwyoj3}3G=*DcPv0`-hh1Lrle4om@bLkl;Z35ctZK@aYgcbRmduiFa~eVRjM*@O8zczJ`89?zB(Br=~U#s~F`ci};lc@)7;6>8Ot%yD@~(&H)mmgZx!bmczHW>8xzn@8bgqQQa;v52bJBmS(-rn0Vhm@8oh>u1^7lL9&!J){zo4y9axV!`XZVB(=Pf2|tAB@*N@sL?$Onm$9Aa(z)@{Lg#lDf0e#`;Hk>42eyvI}|k?q3gJ&@@}=tCg?7c$*Ss1Kw`BMQAw*a^*T5eShrt&$w<=zJ#lFFV$Fn)yz=gA8uZVJf@qO6=15c;&9$wSD%IDcs)L>`O@%rJD(foonK~xb{}o<App@YQKb(Xza#@gH7-Yhwj`pJ@up@%i5m;t(p~nIqVKG#&rb}mnY0wSH+Fj+C7!l>hyd_r~pX4t4+$%1DGav(tgLSwgyrlUx|A#1U7+q7^5f%GGu8)xiL}#SE@;R_vMghn+G9CTf5X9KfBNbX+KtRT#@l?H?XJmG4O0mfiu;3DFk62a`dn#Vb%br943z{rr%vZ(5w1wQg;hh_eYO5!cMr4UJ?hpJT)}K9~APT-@PNBL9GpU;w9fi;JK*Nm03Lnbzph?o;^&1!kWJ4uL6T;o_0$4=(^C*;I5px%(A_FT_zR8i{3B<uAhhug?0Qru=7$ZtevVkxYG{&3blkj+>d)RE~34q+*W-~Lv(aGbAkcU7L6eg9|sJY><LK@EVl3mN#YV&3g8FGwbH`_>6KQTWAgS{sem?#^#UF+2jkA!z|+>_&WD3M6V%S*-!KY?Ofb5>k+5~YZ}10{`Cm<sXn=7Iu?&}a{|h<V2U&QVrM4AsLsivDca4FygFfsxrKt$x_-9xc5rmcy#0R;R5eY$EJO-xNPN)oE(1+=Kd4*_6sSJE$~f)^9w%!qhs6?4TOh?g{#R4&q5AKuBm6s%Oy;YWOS7NK8=ehw(76!o#u_;?Etbvmt(AL8HwLa)5zZoR5u_6c^0%6)G!GU%U#ja>K>zfZQSP2KTZryVF1&L5VgekJ!!W=)amQiC_wJMk<qjm(0u8R;K5dxpV;v;FnQ~Fw+)<(madh9gXqzj1QItTSR>7;0TBb&$61bOo+i+@O)poHy55}6-oZqBRC2PIbr{ZSXdfdo_xgju)5KNkv!j;f^>H`V)9p8&>Vh8EB`9!^RHbRRCfaK`=L_^SQPXM8Li*v8d?yO5rQz_=DO~&(s|*G&19yG4n2{~CFucIkflbgfo1B}q=O}~+JrcGB*>cA_ZS%<;+%TustD9B->3$*9Q^YOx6RHWPD-(EECFsPRwTuxf^F$=Zw;d^T*6r`-26L7Uz&d6>=bn0DU?;-Kn-RXpoPZB4ml63)wPie?eugc`f^IFgbg;m;2@JI8SDX;QT1BlILh^g%|M%vN7PZP4K(k$EbW3JCb+B`-q2--{9%?B9lMy43?T?$GD48bvSYA5Spdr`PRL*ae|-4~7<a}@M_%RYU~`+JI0zi!@C8tGBrV!NV742>e|?cy&mM*><`~hr{9@6r4FQ>lt0D^xCubF{f<X0=D5{pG-Rw&YIm*t?Csfa)yj0<8eY@h{ABxMh!Cw?Ru5S$ne6h7P4|RiCr2>Kb6~dW2jG+=``mW6rL8iG$4iMyo#UClh;EzrN{>`xiKndiDDW_qy83TH>#etRXboHY&m}HExkA(02W?S@-9%JFBm1<6Lm}3zsq$Mp{-ij300{j-zU9)yFAc7Z4_%#?zz^b#xu$Khv@q`^9Baxtld_d0Nhw#t#y+mB{uk45&upp|BdXn4;&9n}WY#mcZCWWG^Wbcl4jbD-O^y(vt7pM&o;(wXMNrTU~h=^>JCr~?yaXiPi(Qk*%FGoosPK<JwZ&d2TWMdFopS#nD;``GsAjq;s#K@GLjJZlexNaT|jqy^;@j#DXT>knKPp3U+Cw~HIEL9-rf-BH78b}x~dUgqipkxAQh53?Rg&IbT<g?o^0?{9;m%7PxRMuHaLzi4l_!_ATropJhObpFKBmK^Tm$~?cz%M5SYSg>xk>PEa5_QT)Kh+dFEdV9?$;4Qp|2>x82Y<B|70ybsR%9pQmh4#0q3fg*(fW?23)+w8h>PkIX?EU_8@*7CE%{2(>fBlPLk>}}*I2w-9~tyb=+8emn*K^ot-~6s2eu=E=RZZR_&S-{EtL}bXod~33qi=ggoi00qv6zYkr9R>+U<L@7IBX^<k`?baV&Tc{eWb$YGMJ*(7l=-#*ErHY0lpd#giqYX~%>Ym(Bkom8c!$sUiy<Wx)?yw+ht(AnAgz%4$&pSmHR5BRqtG2Y4KQBZAp%7$|g;V1+>)@JK-*jde`gYXGdaf31l;crX{}lDHG<h?j9xg~gC{vwfT|tCFRy@!bj0#hoaQ-1$ds?c(CCyyOD*M__M{!N!V(Avj$sJL`xujoU*6)ltt_+51FT?u1V?lpE+~i*||&{>mN2qJ=AW-V@v2Nhk*n+Ks3mBD#D_nLAoc{TEmw?PgubBg}N<cAg8qu+4zz!hkh=q?>DJAPfMzH|{@wN0IuX7SXA_#frV7@T*_-C`$$68_3?Em)tdfzPKu_ipjJB?nXkG-$FgqR@oa8nYP8h5hw1`{T?<^16k+Ugsflvv97!zFYJWRe}MvLzf79&{ijY)JBxD`JzvK0a3-#j$+$o9L#tbed6t-sRu(J?mm0B$Ci}<XwE3*=|2a4KqH)prVwrJ_Yq;jsRJEF}j-3>PVoN`86*OmzE7pdMy_Hy79X;2=;}STC4O&Ynyt)*q6UGeo?aRUXhhwXJ{f$|5%8s}F-|&xZXwB%Yo{lOxdd|eZ!}B93YI>hMsjp_pmR>=0U_;Ik#vEuga%~;wVRavZ6=X1b$9nkISk+v?#mZ(N?r`O_lkLRj6Js3Qls{HABAiF7%FpZRHri6$T7y=y9{t?no8}stw)w(|*4m{MnJ4B6y2U3>@&7|u8Pw7?mDa`UBn`4IVEepgJ>MTuF)L{+62w$bHV$Ym@9`PZ23sKu`E;y^!F(NVGk;iz6!8tsAC$h+{;0wzG$1XKpyEU>W@44na9bcSimJ*dvzeZxhZY3CyB(kN7fdmz%c&6x5upM7rhzP{aMlYwr0B%0gQG|bClk8(t*m&d>ga2jsud7*A<dEB;z%z<<}XYdz(4S_j&550<=jmePGOgb;>A~<a6vR82E^3Vq6z))GJ-+4Y9$JG65#RRHtdVBlV&28(=0L=Jq3Aeuv^=nw%IQ3>fvRa)0lX}o!GM^A?msjq(;H*{LN}NM55>A&j2A36fVsg#A*PeYZ;1kS!YrcE9BIaVhTd2-(X1wJ{bW0u!XePPJx7SIXxGn^P2oX7<92;94vwQ85{XXhHFYBi!E|+l7$Exe(#X#-MxB6J;y?bJM+`;*&Qq6KJL)#i!M<uW<01N4ks}cb)VVGEB&kwN?Vog?m?lz7e#QQV1xW16mNzt5XoXkz~h0D`SKEc^W1dNh!%wyewZRi@*V1@pJf2+QEOV{TC2$$*hJaEsDe2ZTHkJ=q(A#TOl(QO`;3rAb{c>ZhHyH3XbWgt0De}6L%|f;JDq~m^y{dkfEtYs?4f;?>)j5)Gf;)W=aZhV$O?kn&IhOj-~~1VI?D|hM4K@KMgQ-Lw|{1#w_a#51`^K5w+QgPu58%~y=Z2j%?5oP@9gB8-7TZ+|LoUe`h~hyu<G&ei5-eB2pY+CS}$u{FHxo-No^7XiZ3dnoP*d`0@6hA#OhJhE(gkvd4K@+&WaTMx2$(5bKo~4Dh64(#Y7a`^G%7t)t|VZ&Ewm~Sn(Y*#OsAcZq?6`HHM|IbyB1i2%~$-B;(NDHOeMUe&KY3FQj7i93G6R9QOJE>_eNn8HpI<$x4evyW%+UA@GG%4MJ$|?qv}W@5@C3Uq37GWuV{xXi2TRca_NBMX;@jL{aaNxQ<;b(H#hdS*-5(iarvky|v}@#f2|$V;rWd<AR7DC$w-usYmOua)d4A6FwOb={XNp`o(Da=FC7*S#}GxUNEI|g5~amz;?Z0KCqN_!J0Sv&11sA?2ya*4?X@G%ys9!b;5`bqd;;v%H>-C=I|Di-)NY`mXP%Au*d+FKmBTb<rS6rF~L-pB78Y|s2yMSbp8`I)b?|_DZs(cxWGZRSGt8mSWL|MR~2?UK4u2Q=jds2*oRYSCl_!stF8j-^X9vbW?x1uZ}o`vh<%7U4(QfALW>s&$k2^--{G7#HV_kWLB^vs%BL^@12%z}vi{6m+<z-o42lptWES_Q*pj##xn#b$v%$HfA#<vd#X|-_R#=Wk<E+a0SD;-sLLX#c4SNOt+@i+Vx?sz^yb>_>;n&xsuYPZ@Wemda{nWnupYNig5e~UpcMH0MV^XK(h7dLi?OOeDmoIpMHaGn|I`=?Ow9__qiXh>>ZO{vvUlc_DT)n~l44q^oXAQ?dD%yGCi0HIz!dZ{B>GgQl&5x;>l09P@pK|As(SbWeWS5IVTb1M?L%ZN6h|Zi{WY{;YlwJZC=RKxsh;uAk=otXDiD}mR+y#b((YeR7YYELUMSJp>P8f&D0SX&(hWvw0Ev;`$EdK~?Mq>pL6RTxNO_uZ4=J6?wlx95~Xr}EX3CcK!1_&6a6Ie)Cd*nZt<J&bMU@ke12!TA_qZ%t&Q$rOJkyk}yvUPXdES^<4Adgb$o&yC*#71%Q_WD6r0x<wKyJb5I+?I@tHdi!)kIoDubydhijU3E|dsy3sw^92?XJdu1R2!JGw}-SvM2*)#6#d<e>sFw;+R_yzv9^{Fxq7gGJ{a!??oxS@64+QiW$i1VO8-E(T*GRYOZA2spE#LkCya%}@-(yo)|G0x2nZT-qNgsjR68tpAe#6F&gAz-e$>3gK-UX+XYz+dS6Q!(q}rTM#S<HUe%57nCMTvq?<x|4gNKK1x1x89PUtO&9yNpSq*O)SHY`myyVkbP&Ydl8lI$n}DgG79x>$1OoJo@0_*9tgYHz;As)l8KY-WwzxPva@4AMZym9CsyCsGS?b$`(yn8MZk>1JO!Xg0=3Q5--M-HyOj{jwb<O@iuT7L&5iNc89M0ZJ=dclB#c6SWn#tWSu|?a5=5kS`~P@g?)W)vUL^xq;lZxc4V0ISaV!E6cfqe?e6adjCl3AS^&!Bp6`68-mmP3-~-i^d=XFYf`({z*{0)quU1@Sw&P~Fz=K%M`G2<H2J<uu)dn(z~zCavKIlXWLO6#kRs!XGwwv1f&jAWBjD;|FJ#~pwHP|^+03LH^b#J(Svj0krv+$8z-)P==6AL(V>zt4aPKXVSPCOD+4>CmHGIFE5A5}v$TstqmGX|SV9~x|Y=7d+NG+bR#Gu{);fwxK>EAGp8~eHZ6d_gNNWry>nyS;5U0i{XpvCPjkbTcd6}2S)s@$q73v4sKjlQC;7opQkPhSx@T;@YQ<*GUg7T-d_PDezCQMk#26OA4rS)0*9<=$S+Zkbn<*f*o4(?7a|r7O0iElmLnSl>kE{!KKt!?W~PG|NHl5kf78xJr%z)si8F$|ob$Nhfg#Uj?`$=Bcw`XkCs^AUG#=;v0EwQ$C{W+&89-{GITu(V%0J+HWRv6rb9uB&s+G8AA#dDY!Uic}KKpV8Bjs1#xB}R}&|(tPh2qhKK4=5GTCkh%aS}n`z@?`&U#X&lC7IQ3q(K<7JGT141PR%U^zP4_1y2K`|o&%hsd?HtAHO7#u0Ak&sIgTFf&5n9sSLLq;jO$PO=c?LusP8Q9D~^chDD3hq-(<*KN4${NiSK#o%xqw=#(bnHkeQ4{CtT#oYYi{#|gmHU^_0yu7BLPRN>->wbEz%BVPv>z-P_29D$BOwgEs!Q}nn+%OoW}5tFtOgn2@cTH7nzI)y%s<fr;?2lk_i1JyUh|pJl$2>kh2ezYqRG)P$+u$RA5V-C@cQaTDn<Ht4OmGqi57B1f&ueE|A3{^j3Vry{ZM3{KEInBi47)XA=+{=``)t(li<%@h1h}ul8YfzG(Q78^+*Dm+j7^ZjF%E&RANzInM~aJ3*c}?7P%Hf+eN;pq6-H1JQHjkbAh|}dvvhWoQq2^6^VyQ<{8<EPlCx!?eKSBwSm9DN_60cW0QciFD`*q!^YbJyUr1eEQFiS^qc|SS7Phnmb%7vO-d&nY-R|1-o+79$EVtPhATu@g*uwwGGs^6C8VDO62IiBM-)vmCd?cdW(ic)GXrNyAfh7<8Da#|emvF+*(S&?Wc!H$vP`&3BEbdfJ$ADApPXh`UQGC{dsH-o{=&RW5O?WMMQK_J^rG1);~UDDa9HCtoCp>aI{#JtcEbdvO3JFVe|d+Ux!ZCoLm|1qSmc+Rd7@*xg^$)z5Ll#^WG|Ygs$W}CjpME@xiZ_I4Qr5KqXok}w)Yy77q1g6M?2HPb>^`{wsr|m>24z`g`=JjN^>ptj=VCBNRj#&txH&px;-OR5mB@Uh6w@7VHy9@kuaWYnK|lG&r$^g?L<=Q6~t(PYTN0uw=tIGu&Tmw(U<K2&yWmswae1j4+pq;EKpUc;2^&an*cg0<Yn~ycnyAErsl9X`C=itq!*brtF5w<MHk@Wsc}CA`{B9aC((oBg?ScR!fxFSze9l(Yz46QXHQ?QO+nN{Y&TP!zuGjOi8}&V*NYUbus&>77wV-zKquRVCl9Yi?bB39^#q$H&1y>6F5j$$z@SODQYvGpzyqMxt-7!t(>2EaqIByJheRgWs|?s&1i3YBhB;r9V|GJLp+VUGfqh?{^8^nYtE>`5CyDnGT-C#(?s>(vgjaF5m(CJ6ml9@9)703!pUaSRkzmR;+U8{!>RjD9m73D4!dgU-i~d_M!}HiM-#yrJN5OiG?r0kFQmE^&kmxk5(rU|YhI##c6&A1tCFX3nGfPX1g+%rW!FKPk4I_Iw8y203V#8}zgsx#)Tp4S))|ugSb8#ubV!TB$jJSfG*y{7}*IEH*_^L;>y;yV-K0JqGzKG2?*n1n<4@fjn)ae#r|Jdz@XN|2RY~|csuk5CpT&MA<|Bq}dO<Z4&mmgaIvQ-xzReor_{RJo&mG*l=4yD|{tH2wch(U>_Uu9DqmpYC~@|;Ki0^EkID{Pe%vQ`X`Jltg?#Ein-igq#pnAo}ujdB}JLy89i!gV)=Iv6qI1z6*b(jG9jLI5~oR`ivY?PT16t53&pS|-eT4)0|?L1x$vRNz=g_=%Zjah~C^A}9#<-J)2(JL0nKnO{}8Ol{GSO0lHp;~c>%V@8Z58A}7WmoYWRM4~SQXrW<5F<D*lba2S-JV<v_l8`>i(lK`8DlJ*uP{5a*nh1{DV>$T>ricAvm;;-t68m`s;klq!a$o8~s(@gi{9SX=UVe&oeyw!S6p1va$fjE(@K3iJV8w><cbK&d9YRyf?=<y;Uns@100J4kPz%wzJkx%N-xpY}=7%Uh(7CHjQUWAW!fCW%)@}}>d&?(1o`K9af@#Jj&{<VKn0{Nre&Nay7bl}5wa1xQW<I5X_T(ft{Ot@f`}nRJ8l?#F2ph1IhLagnfDb0!&(g}3OaRGLR$C3+gS}@jWdsC*VIFzJwfiRUWJdL8XaLl;j>&5kgQ<-Dtsm^z2`m+#tRQf}u#1kY)XMm2bdD*|BliOE+Cq;Y(qxKpf_FTxM;__q7g{_KiaN9xSJ(u#8Q}*3h~)BF5G0Tecd1#(!X@Hzy&b#XZ}mx2NTWWOT#*cU53Je_P<mjgv$T`vW}V_YOTPo5{k`O2VzI@s?DY=A>z=n0pUcFsG`;x{DOt3bjIp8cnX8A9VuRlXuL<2g7-drfkhtfQ#8UYU4&*!25ImVry7d$S@nGfTI}NDeBiZU5J?+%rEhvaX5zkR~_BbsP9#*!bVQoqm!LWeXWHczZY={G0D8D}!k}#n^hH5UY*3(ydo-OvrEVscu7YcsI^GpLUN67^&WlQ@kNQosls8-J@f5$SLAGvwhL%HQH>Dksa)$KC*Omz;2PW^U0z4^xD?$};<gy033uTy7)juL4BR%MdM=T>27U&W|=3a{K}^9aM=TT-u(v3BfUmblKAHi))cGQnJINzGb}sM-@Yc8$v9{b8D2EJQPALT{iV%({JfCHwJIjqHxAPN!8IfAo|`xC<ewmEinc4R(4i4xrycE=TcQ_yb>Letc&4<%hV3<^oaPDhctulL07l1~t1g?H}%_nOHPo>{_RZYVc){Tnt4c_e+dA@6iw?hS6W1axWK*_%_S~U|`<iVW<*y!UL1yOR$u}?8}cpl^I*&vj4{SHSPkF;tE2*+`((60=IK?NahFEG`wIgk5T~A)rg=H153B{>o59pCzEvo#&Xa*s6!D(vA8KtZA5nwf7?Pczm@=({G3AvD5h#8HkZj2Dht0{somPIn&7l|KXmy=#W3bzb0bA-z2ki;R^;RsN7q#~UChHJXbE>c0z#Gb%zj!niIAdlQij0o<q%^dY_If>AjuY2jb)~mihL({hBvbOfbi~4fRNfm3Y}>HE2*OZ3yQL4*yt=C0Tm<S@lJcQ$1RqDdoy(S0SPyz827Gd!TXU(WOPIZTgtIwCIEOlEprmX#n_z!&Qfd$u+4%vQNCpQ@OO;1S5|hSyAnNgaH+pN=%>Y$E(^N-hB~O`)P)eLUc6nJjl6mX2%9gLV!+ifA#A%&VM2o_9IvuQ9|lccc4c8EGVetL2PaWn?IJgtZMg;B^&?jQgJ14xXP~m{_yMp<^m%OA$M_Faj(r))xG$vBO7l71$}5Pb>bsya6k&d)YD-xj(rIpQ5o_$0A5w4Ns#>#IC_mMJo@)i}{UPd#7uRNEEX^XWY}PTrqS3h|DT+;T&U!|^B4?ue1~6ogSfOjgb*)0s;{a}(pb-*awZ(D5N4~jfnD5rer-;~#2Ts>yj#YQUMLX)Al2oRF(>54^CViqGG!oo++?5e1wVTm+*j@2g0f{{4NL*omc(rsG37D|@ozdd}>?G-Up8X^uni(x)q=A7s6|s++Ic=-t<M!xeJeV}e*#4#S0R~Nt%0A`^0?|s`e8vst`GFl5S0tx&>m^+Gv$zx`y+g~_hyZhA@F-Il_4LIt^g9IJJBh+uxC+>LS^-U?re*w`f0|DP(xU$sgs~9K0f55SJY`)DwpJ%HQ1bS)@*TUF3(*T0d&kLr!;OG@haqKUZ3v67Wp1+-%h@l&Lz+@{@CwtZKT9RfcCfBv+JSWy>v=FMp*SN5Xj<t@(LXHq0ZVpLP$2S<@hJK<P2AU2Yo#us1_9P1zzBVY>L#fy0k5YuI5M1)oOn^)gG}U}ziupaWmD4En$i}nfYj|$$P{>*dSPSWtChpyke*vLuv0&PSZ(O);p*hi`_f5nKlqv_;;IbV+dXEn6|IkgqFOwmHy2GuD-&1;o+}g$VBnUqIcDXeRXv3z!XzqW!Ub~3g+la8w7-T*$*%z&m{xkJtqsoK8m3FLl}<gHN+P<gqlI{SD?}rfskx?@6p-<dfV3rRC$IB4Bg3tRicuh<wscJ8J)5@QJ(V?;@N8AQE*WZ6$k`pK`10;~o)3)lwj~h+t7G;+)s!mZ(YLFR&;Y{|v^ZTHUMXBNtx$$tPA46VY8}|YUQ7k&NctehcX6$qS3_&GnpsM=e;7irxd=j-EEv@A0FVE?Q+c@CgAiHWaanXxv+ODO73UqTg<NkL{EbB7$l*6vr$YeVSc<Y~Dm}EqSovsmSe~dahwBy9H3+2)AEJXmy^M}vi!GJfR)CKwXE6vCo_2v@c+q5yv^mrlgrPWt(dOn_?6&s_EyJd)^!qq#;W<6M(q2L%ykBNdTKGWBP8n4tvOI`yj&ft2JXRsu&?7rYz^oYW#;H!<)uPp%fb2m@^D%0n?~={;hz2N6S>(sJxowWXZ}dvD=mT7KV-Pn0s<7b~)zonXT<`;hta+(?C&Qp6JyjQwG@s{KM-CTmcur(|V!ZZs(63bFgM$l3q#^&C`pk|fLGgTQ4I1VD*w1wj$&}?AhX5e}uRm)sZWK%UlOu^r3y|yIpF_ao<msm;>JL1;oo)xR4fRX`^*On`mY_@2U)Xg;!5tR-R?wG|8xJs81{ZWJERGbi?A!#vTS{ML(ZSmtraoSDNq*ZJYW;hFO%pG}P_srGof4>{mWF_6&}QT3ZoT!9-t0PA$w(WRS*$VoCG>=G3B%+>WBP;$3*ehLbv);4DMJBxy-S<WavY_!c>Cp&$S42<g=79$r97OTKi?Du2?+Vb79v}@lbcxu0g{$L_ptdFQwoJr{V)(5Upqx$>+wL({{N0e3qQFY*hhhQLhm#Hwu#;hZP@5}`(AtRIRigNm4f^!(g6qDMNGPFW7d47g<fRzhU`~UD}#^)9<}XL9{m!{3vjYYWs*{%or@NAOC{IRvT~P9^k0}*8=`ASdYeg3#+M0ttDe8B*MpZnDV6g{wdq+>Py)4IGWPWV=W(pA@S>DYRxlgK@&F{wDraSC2wPAf4+Mk+b%NqyNW+XbAP5zplz#liqeKjGeZf6KZzw}!_^7=?yN^dxsEhh4B&%H*emI~7!J+B$?cOa9Pj`jzlyMdDREz~elMcX9zETKc(R!r{Pw=4>`D}GtV%;o;jD$$o)q+4FV_x+G2t1@H&{FX_b1OBN1Es~5Dx_|blmzEWu}68lhZMYk$t@)@4wxaJ{fV{WLx>!#R9-+O7`w>UdW<*how!3Izd?Y@4-YcgZ9qIc-E=FHuDFDGHiCk_<y6~KLCJ!ota_0ur&T9lQ<R)+b%|XYCgHeEE%o76wL{FgO4Tetf#4J_dv`PJyqmPhDR7Msc{!GIxaLFBr<Pc;Qp*<Y+Di<I7w0L4vPdt0wuWEteoy1xvDv0`_pQNStEq72HPawH@g1x^5GT(0>(YoOGz~8`Wc+}}!CcfpG_v%|vnwukW3f;{QP$s0W%iSEM_4#U#OB>G2^1I<3NjNSRhkvfEGvY<oIZFD%9|zfzp0I`%`*ZUCxpCX)9)?joQ_gu8q1GEFMgOquu~Yj8jy+x<)tj`HV+{fIk;RquzuWr%Xx)p_-7>vk4eelPPe?<=DAC!k6mk0fN<(s5%<O7wZm3sedmzXY^FGewUcOcf|XxZ_bo&{r8I1j7q3xM83d2cM#>+~%}$n$4yW5Jkw3ISYLY5u<btwjp{98sGFI|;RN)X8DkRgzX<NpJ%)3dDo9`_^%>N847;46sp%#L=o(EYC`bPG<y-4_G(uP};Su8r*iL?rG0f?8giuv~qmPlj|_5QiT4m+T=g)w{?^iuxE;1lxL${;;N;5W&5Sw<^Lrh>)@Tknnlb_D{-IyjI<Aw#~7=ocR=89l`wR!0a_oMaAHCULQ!#u=>JYq%wG;E-_G5r#z{D_~_N7d@5xP*#04*b7}$R8dbsHv0O640<0b%Nsi+((<726|aFar;o_|Njy5gWG2_ot>U)^gpIr!j2uzxbSKr1TQULCtGV7d18{P-7`>^W8JO+5dA-DW46gG>c{NX%TQ`0byu0OScf^b0zJ$q%hI-w%WV+g#mf=BI?5ks7h#p~Fx!<CD3r-Z>A!4N=6au#w;YZdD+L@XpFajk=14Fo=H%Tm8^giU!zZwsA=0n;}Baj4z0><PDSP~+c{rNbloh=hgq+|jT1fm!cqBpVNEcn$_zR?7_0@|w(Ax+?rMr|<6A%+=dm;*TYa2vA^M^XP%`sP}ZvgBb^pBoz8TjRUuK>wrh{iW3alnMucGVB};VJTaMlBJcsGxB>UB9af1G=mvtLJYqe0_Oq#0a^CMPNWx#Ln4hj({UTOW-4x30P3lrU}*&EP=c+j<Ld6*ov-c&kw<iQ<Xiyjde@2hP+HC5K@pOEIip6f6seRExS#>cQW;xyLZC>@@=Gx#m1?zCJ#tkM{7Wsi*PFR|!)xz!6rB(3-F?|X!1w!Kb;Y^b)2Yvg{oUPQnSc8ohG}58|7oo~J+FGMD-=SxLU~qfBLsR&DF7xwi&)J<p+>5#Vt^1#DVs=KVC&58vZ?;DR}YP<2;R1Aql{3c@&E<;|6TR2d;hqBrCiEn<PX4jfrYw)i<=#BsHr(`Nsw4nn!;A^e0$r@&Bhdav;Mmmx5e<^b|m{V+`m2-uxG?eEw%K!7Z@Bhe3t;cZtSfLg{K&F(j8TC>1)g_H|Yu(TNq|&lZinfqcIsUa4O``RjcDe0v;P2c5D;EWAg&A|Gvo}1q~q~LcFB7HKU(|GCatTWh^RVMG1t>lua_k>W?==Mz?^4E)<9UCz~>=K_W7{!Lczh1{ekf)PWMN51rjeF+tV9V1bGccZ0J)gSo+RW2|hzRS_^)VZsG1KBz#$(W%hDgBq^JH5w9dK!aw9TP$f<V(9=;eYIHmul6U71-nnGSs*-}I<!(CiDZEx(1zkLN_iuwR?3MDLXznglM|NJX=S3aps1iqWnwy&thRp3)-4kbBp~bSNw<iv+GkoRZd->DiP;?L#nb~`>tFh~{ta2WbIvLmluai<^az}}Si@pjos+g5a$IbvZJh?@$-Km;NZY9i+BRn>r*Y+dl%HGeQD?W!bZcXc5A|`YvA4Z+#_vWr+NRWLa~59w9It`hdac#IeMsl0I!>p@PZ@zA&NQrs(oDx`a2oZY#;c$C|KJa6q!`AFm5QlH)!7gDIWCjXTCXO<v0*X&4tqy&Lp!B!aPIx>ur+FRP}XU-ld$yk``XV9`?B(CSze0D7x-Q&`}@@9-*1%2h3Z*?U0S*M$fI4k+4w71x8-cFnSJKzo=a=3G-ET^=R=&CP8i692oz>AQYFkP9Uf&=q-aVM?dvw(1c{boyxnyT(ug{-fJhX{PC(E~it>pP7K&i*GOx9mub3-#*B~8PgtP~~2iosRJ(t@lV@KOhEPNBzJjd01hl%>+16N{TtnBi(HRcRa@^X?hS!<nBP`2zJpJdnui?a%qC*A3(fvwsZ<(4f|tdmyv$p!m!y~jB<2rYffq#FlC;=M=%H%KXZZw8BN<_j>a#L0J-2Z0&!>BtVwaee9b`>lN*I^a6Y`(W1MN)GJnCtuVR>Ou++-USNYlaA4+9SVgmrVZ_T5Z0F1HnYx2t&*Yq<V*8pBk%z+5RBBMj_wkJP8XH%^sYaRTpz9O%!J9rJ4UYZ>P@%UYc;@dE(!`tye<u81B(rz9Azk!uhw_ya%(BZO4csNg8A0&0<t2PL~2#<r<j*jTF+|EpRE)Fim;S1rHp|n3a_p|#+WZL!;%cWoMB?UkboSg)N;ux`6QH*^Y+`|1n3tL^oKp?%`jT5n0Edpl|uUk1shJ-&3Uj*aLbsBJ65r>l4VlQ+??CDZ^2b+plR*XET8b3BFlt#L5%D|0te4qDu29?vdfz<le#5udF541CXvu$#e+{60@7@y{m)@p72iSdc4)@fjc=NkB$0Zv;Rp%2N~@F!5U5ehh{3LBx4l`NsLtJa#G2MxZpMJ7!E1rF11P&65C;;Y&NA<zTB-RyFc*_{tEhcBT)k;qd_Ul7Ki1tnj`^IW9e&%hiZo!7La92sJ2D9CSQj13b>IjHh7KkrCxp(YQ{T&%s!r-kbyAXgI{)zB>wd44OB{G`k%Eg3MqI$>fuXQB0>nTt81+9p^(m7Ya->X|#S0TK6}C<UW5Wg&t}A0NU;kZFa&?5UV?aF^ugiXUBP7_^q-|+Tg01T=5X#L$F<l3I&oUIR#Df{uVg<v(Qh6bvB;DIuC-+Z(UQ6e^o{oL{9qmM(hoU=e1X1g(FS@kezVPCYC}4Gq<ILW-UuR#xGQy7ps@sU4&(1lOT1&mN?r!aOUEdbheTS!CTRBUe-sf77#>_$1CC5?6wS%B;ao!*t0ob}4e6NKq%W93k9qr3%ZKhQgP4CHeJ9U5RDTAkz$#&XI7gL-lP&UuYv2!&<!OYCPo~iZHmvxeyNMN;)Y!#B2plr#qigLR$b26i$QIyiF)k*|gqWPJk=pRx3EFkJB>a0@@vwqMNH9ev|HoehM#Epg`k`hFMv^+p154h86aQ1zEs2UrZ7YX5UK*pmtJTxE%fT$g=H=Oz?Qc_Z?d=%VcXuODelSPfWj|8sFB0M}gI5v4BuUGTN!=WAiW-@U+Z`o8rD^bD&!&+AXmdqYA>E-i_ysKVvGOOh2CGxhtnPpB+<3JV@sV;f$u(@t#_-W6_Gx~V`^jgL{HBHkvmH`MitZ9@4#w60}mMk|YcZ3lHYG~sM^PXFvKC$XWH2riET}!nP*#W6c^RHtX<?pqVYok&^*kPhXX{}O*qPm3h(`kA>dEkxMtXGVWt&P;u$33~`;=OeP;_<P;I(q$fwa&NpxlDr;U?b>B)CEu8HK{PHgD1!~y<NO6y^l@Mhq{sPa9w>&-xCUbqi~e-+<zGg(UA~`VIaT$)ZMZAsh&_rtGxE5=l?&B1)jpV)YzIO2ebg>0SVU0jwG~j9Ud2=DTrkxK+YgS00Te*41fSNg;~g=SHhE-yi5+C_3=0yiq@_qt$P<w^m4N4%Q-Co&CINgr~ss3%c6&Mfs@jxz8;onk4AEe^d%$z;d;uPMm>puFhQs4O~|<`SsT`*xu6htg0gAD?_OZ8{KV0tbr~e1e1`k}<?-A!(54prnuNS_43R>yZ`Zb(l-xpbVIk8!rsD!XGQ8G;FfHgpX17MlgMF{^#dSy<S(lYDrFmS3%!+2IO|pP9Yv%8tlaTP1?Kp!%PGWWZgVUkZ{#&!%H#gEzS)4>UqK`fCA?%WbGiO;MSr9O|++(QMos33zIC~DS4Q}fne>9|G68YP*eOMorX(li5kMcM1v4eqtF~|uEYV8m_gtj$I<romQN(KN^;?YzvLhIM@GiaK;$BF7abn6v-U0^+toik%GImtyOqbE)&IYP@`nQ=i+UR-dld|R^HQZ8O@r&MW4Q8SqbGgpPrG5%cgM2F2p4mF4=OJda2dj?=KNZKPDpe6c989?CS@Sj3j9z-&EAOB{O@#8|>+c#ChK+8_sb`&!^zBkl$#OwJ&dOt;7j21sgZ4MM#T#dGMn}Tl9HgSjgQYmtO=jMkO#oAyhTB2y6iL~-OMTKM-gqej-Bug%okti!l*&wW0d(5=NN#Q68^|ncw#rT`P_<fPJ$wtH#K<k#TO|+8MfOG~}co2N}BC*{rqk01o78D4~Co-s~aYAP!8TW-b@2+IaicK*RAfpJ<rV3NN5^6;T{2(HB6qPmP#TGH^HWKFZUL_B1mUyeP!6<E&oR?>(r4C@_t2Ipv4`m*WreuN2k)zW(1Of|29vd0qc=Ul;Q?7=<HgGOE#R!ho*Eg+i<(rf%!t`n^(BsX;r!+dNZb?4b!n8e#-UMrsbBRB)8=O!%6Wyk5KLB=@U#M)IO)+?wV57@8JZosV=}g8?{<Y|x2Ns3n_z?6VoG|5{QT^qL%cLpSs4a)+@K2$Sh^8)%Ocr7Q1?Wfu=&vgKeQiLF>~h=--vGG+VT$#O3s)iTDR}R#E@Y?;z6cr|jdUo6e3zgtuHwUTLX67do+id>BH+l|3ab)p0MTVLP^&weatS36`U|N-esrXTTB^Y4n=HMX1Cr-p`iXKJ=@J<+bho;n>28zlVcOwz$O57j)(QUjbuTJ&Pl*>PuX@0`Ifyxjz^J7e<B$@pNQ+(;-JzpqWnhMnfri#CN)QlZ@5-Z5E=YRGT2?t{fDSUv!|sAgC4_JfE{T?)7nF6%q<6>rq^ymQzx+B^WaeF%sk_urGQeJvlc(Gcqi^kNDzfS9V+c5lMzkh4cul!Fo90LO(~G0?BrNZy!8Kq;?2z6^Q~F8$4!PA8kvl~Lvm^H6uy}2XCWj+B)-wV^#vqW-|Ki~jj_l0`1`e+MyukWNpZ{wsUC(v|G4S;fZQ1|mLMoCvCFd}n{FkExd@r@@0i_2L`r0R0=kN$+i)Ft?@{9vjE9PTC*kb2e;$;M$wJ5*IybGqXnFF}aM76V6(j=Es^#kFzL8NvQm|-_5jK`Q-VpFs#3{#6LLdppeI$Z|_lOv>ZYF`sHj(omEh@pkuNvj3Wj13`S*p2huuecIiAOzp*rN5xzV*2kYX{35MjQ5Tm%{=t{K;j3db=t-^hRF;vOXMk|B^s6oMR&yA>u#FB(S(2UgRp5RXJU)hSt;&RqzpzRY9Gt?;~!BFzw~2-W!EL$g9lL$(>y;<Me!^X3Ydf66ot({?>rpo<6cGya<qHqEDKCzx4AmxefXW_KuaSX|A9%TP?a!YqpgFWb!6cH&hI4PY%B&uH5MO4)A}w;=3yrt+p=REh&&vX&%v>xnU2Avk=X9R1j?XrKE(0cKC#P?E;z%h2rEJM+ftZZ)Q)ZNb$Az561S7I>XDp03wBPFGBvY!9x?&4eeOJpP_T8*cn-&lCBudwP4EIJ)4+t+hS2p0K<qCs)vCBND{e82=F$ggwy8eER)2#V)I*t|=GHDOx@kN5l7mmNnmRmU8BNnwkj?}<4ln#X0_JV}F2?|){e*DQf#U6!PGz&M=0|*^O`iolg*_$-#{S|B7qbY=<!s=uUj&j1Qf1r17l|YJ{o<w?L?d_~!NY)F4^^y5*TG4Pnk$Mpfg}%ecdaALbB`;6sICe_bo@Fo;)#Bhg2%o=fJd1fyd~xNEoF4Jg{2{Q*<<B;ULZO#%>LN`Y1K#={g{ES`TO1k52G*Ijid2_ifaIo5VdAN6*)3r?1Wln=}BUCjA7=PqW&H4;I>^cs3;ADkY_M4>Mr3HxNAow{|37}tLnP#dm_F>w;)-@LC5E8;nJMo|2=_G<%eKbAy&oW@D}M|F;4VunX&slVeb_(;o+M0X9njE*zJ52fv>JH-w173Z?JO<xOD+Q<T^u^EL|R10&b4xgl@Ks`Q5CNO00$`br+xQv~r%do}*LThec9YUoa=sW#nUFu?lS6G2`+`tVS_+bGpVln2e?3%J}v1H-eE$y1CYEdCiY=PX&@A8ogxJ-vs^6f|w91(yq{SQs6=#M_yZ^`NC2EhRI_T8Y&{Hh&}gN${8>zlWLo;|J&0WzQ4f($ioHe0-%vdFF9=6J<}(9)c2K1eAF+@Jf`B=AEf3#G_Nxj(?It3_6+d42HgR?i>P{uyu=Io`P+sCsB0}cSnN}b?r%tTJ`EgiO6mQVDuoEg*JK9`?3GXVl8kGO9<`FZ3JPE(hgd@6M-bBvvnh)dZEh5t)P!?f1et0}z{Wg+Y*l7`aC0u2*;LM4rQByBfmnF*U@2#vhH^s%hQ8Zx$MZ4n*=vYq`xND7JRF|N0-?6<2^D#S4-psLQ~^BaT*VmD5!99UV&9~RN@+;})bTQ6mlJ)7LK{~qHYYy*CxUF_`Ea*c77msenVWb|o)GcTQI`o!g-?>uPFvcd+!?AF4xt7pdca5l;?P;Y(+pv8I%vMAbTBY?ErLmYW-K6bGyU^;hC#WhCsX`5;CcN1T}Bp=)W&C|8tP#i00Y#(ClDrTU`Ow3`pQlPxwv1RLQ8evLml~A0LZro>u$*KATF-4`I=?pT2w7b4R6&UGl#lgXX10!wPg^RD(Hi52}LE{F_X7uT~#)?i;I?=AlA3q;(gbtdn~=IzULbo(r9m9AyDGSf+`tYdh?0Y6tzUFVCYC-`7{(3biJA~6#pgeiS4M_VgziY+T2C|g`BX~aE11ZsRqsNN@N0s00t|k^jZp5G$2QTIVDAk6=S@_Y3`iYfd$Xfsr=xvBktl0!B&Mfu0HKrcCD-6VvE$Of{+?OR<5F{WEYP~mcEOnS0p(V)M=_c-};-0Z+;1i9P(Zeby^pkWcN{gd-_s;*%M5&0=??S!kSQ1T6-r<soa{hemMkNOU0AgL%bks=C>*<U$voy^Y9s<MQq?!*7_5r#5S9$Nk`FQ@dDyW#ra`C)a1gc>m~4f)S4Cd*eGgSChKbb^_e=K0J7E0#}7BhHh?k(8S($=WJOnp&0N6z03b-fMM~&wX}0ohyx&!LTe3hEXy;PVEB$_jqj9g=<-;XTb*zSr-fww1TyxXSb_a>VJn~(Rsvgf6Mqe;N$kWf6iWTmE#G=atk=^rv0c1X*i&-_;ZGR-fT6U;)e1PdKG8!eT1m%c7F0Nj$2i$Z)WCm6MZZp?V5|R5#3Pv}KjyrSHG=-)4Ai+nnAX|+r7BIzBK~LS(wu0wT7RGpqT*$3OWjWyKp5eH#1E&k8X-TT+9cKvA>O3p>q!Ku{Sz#P6mJUG?UdBxV`W$(6OKSRUGo5PM8I<#t8n%(GTry7I7&C=tc%C@{x-IN>vJNk87VYX1CMZ_vm|*&cc8kN%>O!;eOANPMwv~<A*Rs{m-MBz4KqDuhlkph?Ylw{n+P+%zwGj*{#_T%^1fXiy47-hc*cChFf(SN!JuF;qh(FqeK&hkkLtUT%!LE5rU7~7-c){I>#*~%3?rxatLC;Af;?O^6W!>3T*4_J)Ls})Q1;uH9Ufqx#Usy?ajSAM)5Y!ab<s?WYoCAI`OE~z+mr~&;8wIer_#Q=&q7j=PR2n7S&zz2^@9Q1JH8{zv6Rvrje-I!}re`Km`qBA!@58GXVE)msP>xFf^1ZR;c+&DB(AS@45_PM%2~|=vr>#HH)NO2HU?>=kP(C32E{5Nl0^~=@jDC&+U(ILq?1wa$mqLH0Mf+Kb*RO11ZZkx-{!8L9p@#q-N%XoXTNdh~58d^79RC0d=Un`(GLaFs>iC?P7~G7s1$<)TVp@Qt<@fb3&2RAXi=ORe1@}8kg2%WxAaiJSU1747*mMUiiByl35<z3!gYmHBWYTj4vX+f1L@jZRsy>2-yX3Ng|MH}p$&>Mxh*>6}iWfeY%^Y0lKgi6iLU<gig%}b&8+%f&LOrGHRg4Eo^t+<gVIfSt04<t%7UNjaZYeykQ((DEFgIqx6VlN0z>Gav@iaQll$z*eQ(ezri|+YOEZKDP<@Sicxhm!%D@JdV<$Ax#LbtAPvxok}Mj5tLIdFkC;!HsOrMFz1Q=Ay6@2hgH4>yKLc7lY{5$l_kV>0wVlu0jQFjdFwSZEWEh~b1W=MaY<#;K3u#+aAr>T62^OfQ7K<it!I0bj_SXC(|`h1)@Bejm7GZFl_sL-xp(r;Hg;e$Qt`2D6q)6`4BdoCG42`#nJ<<=Stv#L~r7E|QuUc3v-U-lfjE-Zn5++d<g~MWQ;VSL@{L1%}*6V%kx_U7Ni(3u9fmsDuwmi9W)#{ax=Ll3O>3pX^{mr`L#p672ipX#41U0z*P}aHa_YA;d?B!+i=i^k}NKB_RC&(?!+Meherr+k{cX{?`_w*`kQPD3h3GlghTe7O5t13Y;7BHuA`sc)+1By^rWn_Co5ByKZ~v;EG2}I`)3e@j`##oYne%fL*A36%3(i{o;kTpZr3*H-Mq*2sskB@bWfY!J!s9n&eD`(WSGaGi~|z!7l@|zm85SF2Z0b<7m|z>$%vCqsXlN$7Pq2g6&CYiD&bQizn9PH!`0y<{D4o((QMIeZYD34Vo!OKS7eU$o_oVcxwKPC2@00J@UE@)BlxiglIot)*Ln^bF79%Z4o)|vYk$yt6-?o;fJvadZ+5-Bs9T9Q*moDRUsl~sH=~j>gb0XP06rnzUE-pT?Ddi)N>$2Y~=O!G%cNQc2wOt+AB&*V}#-<(m)B4kdV{7#?>_F4($U0h>ooDtSq4-CmDj?zB@U5lb4;tG<Mwol?S-LtlJ|3OqH7k9>zS5_ht8Tt%pT&*)@F8+|M>sM}iX_1cWFkP8m!A4LC+AAC7$e>*1k|22eHHhENh<wGu}3A}T6bq+(*(bxl1E&nyzhN?U@XL{9Fu@6ifLs;s2|A4qB^qRf90_KmOs^p5q$cf*s$`qARwRt87`!MN)R#0?d|Y;QtfvcDH>mt_s|_Bx2t0IML!WOevq1CB@JE*#zO=H8V%K#c=u_n8px`(7M&&S|I1Q2L4!=L@75V(Syt&p$NNJ%l%hf{533v`&*a$+^2pOulXzKa1qS#>|l(6K~B*KT=b`&&BeOdx$OJ2r!pEL{=(l4PcKq^NqG^#dKKaOazz=X&JGSh`Cji64j|*n}iAsv67iD0r18Wo2si(Xb@NEA1R+K;*Nj75;gypWj|Zt2;We$%u-e7sTl%oMGyiH)Wv{YOlB7e>|GJoy3N~DxgX$zA(amK(Jqgon{OYU-P9Zz7{Fuu?)IBQ;NuX@<IyG*n`)WjaR=uZhl>;gsS%n6(j@F_PxpI{ZB(NVwMoszG?@OwYZnWy?M3c}Jy?7Dzz0aIk-qHT1szy_`6q{PUqwG9RC>lw3n_~{mtpWR+G^Ki$hZeS_rs+Vti(EvIBwH7%rL-^FJm1k(sv9J&2?<E7o%U~{i($$#K-L3iL@9`=NRs)v?zt=tq10=oU-s#DHSsSj-v<Y+m!B9It$z3`I(!M7}*E(dHLT3DSusT`(1h_NhjL;9VTilX98?|b}-8c_qG>B%27BMKG<jiOcVcPy1p^bH3y*ZQlEa|xtWPPfDv#Wcug1Unqzs!!IUqri3ZB@HyRO>%f#f@>pCdNPjp}94#;)A+{^~}3VO7&+Reol0RgR!0@EXGF&o8%pCgaxL{h?JOAJLzvrBU@8rIPt4<UJb?dZbLT*t2%0<Y!^(A|#_`;_jWsB$qf(j4R0=7N=o8skw-C#|{B5nV$`NH<6lkfF5#k()Nys0M+2zjZOmRE}&>Q7J>{G!AuK#jhvk*aDC^r+kCOoD<ROTB%wB4fkgskpMrl?5Ms-wxkl&jmKZqh>UcvnE*6|^Gc<D*$9YnW=_9EI^^{fI+@*AG$`igtnA4B4U)O8OU`XBz4h%HMz>NLc5Q?Zk&;hN2R=>dEDbl6^H4e7tIB=9-Vz2r2L9g^$%nt$QL+nUey|a^(|8O!XExP3{5B8KIKU4m^z=rdyTNtoZ?U6l(LE#t6>ugLu?r6)_h@gspW3;>aycfq9V1$hu}RVjDh*A_TRF%`cL>rCIUXpS-2M+}^_8?9r9eWYkg7MXKS(a89tv`QZn|rI?bhF#FbB=gp6fiY3<AQ>)t_RTkx~&D{|G(pDVPbp)02Lhhvl_(xeRzELIaLfS#~Lw=EY$L0@V>0D7y<$6LK2`5e+!pyP!+8#KARRlqg%u5w{Y=)aw33^{1RfxP%E%QCLdMFSM2giOf|qwjD&#f4@TSwYDg)X6?LMz9=2#f_B<?{gvob-gCtU>S)MtS^GKTpfmDIhw7VAG&mx)7K;HA_`{KU3*u;JbifQ{7BPTgRE~0Kno7}FjV<p%<Fulkn#R4<QEL!<PH;VTBD2)_a^oaKY#tGKT%4bs;h6G-@gPM!nqKrAW#Z;2w=~rN+?4U>LgCia#Nlt^jYj@_wTVu&{DhqR3B)Nm+gTM`>fnaEN$1l*e-e|=Dl&?a^;>A7#^bXwbj!_DwuX`epD0%HuW^cw<M=igGVuWaoNnu1|9&C@HGH`iaO6ZLTtf?vM)g%-av}C#S0JI&$9pST&4~EQ;}p0za9>WdUl6$Ead11pmB%QwQz#%OO5ei@vsz~shq;<rbm45ys}rp_&}(Y-lpwu?KQFKd+q9dD^h|gxV4Ya(H+>OzVB8q)8m5aJ5uNoW8L-xGY(X3O(Le75B28%;RX|ShxKDy}Iyi`^5<Ww~2|xzr(0BMpqi%hu=WKiANw|ORbZPQ9r5fkAM7U6FQVZDu=9dbA7_bQ2DdlAK4WYMI)cICRVCJAQD%Vev&LUpoND+cR`s%Bwirb|X`W(<*Z>Nr3FcBTms+x?)%J>Ra?YBTW47auIrRNSr$jOawfz<JdNb6~1myr=phCoM?-bLs^A^G$=Of@$iKGrGLpmZ)C=Zs$w8Bl8*8GLz=g8|x*e0RvS^MaV5Z)vTfe6LX0N=h8&UQPt&#@wc2zis6$+WXbhtiI=Hul=eAludbZ!p@TjJ494%NO^9qWK(I?uHtrip(J2nkzVuk{`k6El%!l}IZlZruWF`Z7M^(xV}BjkexqALtA5yBDY0)e^ooHGv9RjuHUpdn+p1NDQ<IA8ogx$tvn7ELrowmHY36TKnMJr4?cE!?i03knusTCFk#qDB9|3*!pWE)^ZNIqAVqHtpe&AqaMKD!VMyo4^AtO<?S4K36ZCJUG$3Ym`!IRW9G5!6-9SL56qY;R;2YFf9N6tVgut<Y`(k=v1Jpyy8STAX^%z*GkVSo-7C(>z3)EFQ~O(qE&JI-5!1j57nv@VXXaRP9M1ra0f!q;#eFgay@>f(0FwZX%$z||@&n@lh}^3s?*frc>WaDsE-4p>xj_kHXyAsp`Sq<~QQ9jSqSrq>+$rxIEbD<Awt?_2$t3G^)-xe*OoM9o!lZg@}Ea-I|Me?b-Tb)XFG<oOW^VW;c={$8!L29R888)f`PHnX!-WcUD|9aboMdS=$#um0Lo)USU_KckKChCVmmW+~cA8B-*<@m*ICL+hL(hbMB$$-KJTM@%B=;rY6G6v=T^IHVF|Ge6=hCAvnZQ8g(_0N~Ib>=&)!W;gHew?^3l`W~r(PalsuaOEnc*q8NyaJu5p4k+@VOe24io26T4*{kO0&onhUDe7I~3kKsIx8z8fOj*-ury=l)1yk7aDpKEE*!a`###?ww1rZ5#Txpkv-o7G-2VV&2BJ@P|zd{j~0)I+~RZ8*))fAPF71LO-0i)}4705Mqt5gMfV}jMpi2{(_=hQmY@a#^nXPbt1Nwj1tK>&ufjfU4SIY-Xh|9HgkPTFzsykEnXmAOEbd8U*NmJ4m55;CvCOZdi7<d8<FvI}ztY#JC2n?`8l0PWij=?xb?etjPeP!tLyqZ{C&%c{FKH##>Sny-&|n!s$P0}M{E>sTP}#4}Bq2y!V2elBz=xCF>z1XYvmjJlt<stZE|&QBgXv&1o?qXpm{(LR5r+xcLN@zlGcWnl`$_C$}l05wvS+u0Dd*P>gh9bSbGOgCNwuX1&7;-H1_P<s`>km%5_#W9^DrKak|_9JW0CBe*^4GN0CFq$$Od;vB%KjC?zGPs*auplkvo}`RD;674&cdK~bm}gLs9Fvj@o~4cNo1PGS7xW<a%IvPG7dZsG&LOnxNTCfHt`<Q4bxrQ49?08DI(z41raNc?FhuY~z3kEz5mbAjp^nNb(mcM>!;0oziW`B%eOIOaf(3?muh;@h!*vh^EkSmuN#PlM5Mg}5Hb159t9Qx5-ypa(0LQezr8W;)n=(P75TGGs7|j79vBKo*WZbOm+|=O)&l5v{2Aw=bLQ8#v?=Ks8w4?gP2r+0}%GRqg1~a>$+NKtM{YNfw3nkoI=Z}(W269T%NS`0lE1ia(+<nz-ux9v1ai$e6I#Z87H4#ocPni;xu7coFKLw<gd<Kw_OA{XxXH|MUSdrI@p=qYiI&kfy$&3Dg?}E|mwZx!|2&~Z_xP;xf*+CyPH6b;R00ajwXcSuOVtNfZReQA}9%yAgI{<+C_{{I{7@1`X(ym!E-({yoW+iX%3nz=1z>ho7f%)$CT`GTLfBJ;M7Xaopu*&m`S&!6VhhfWFZ^XJ4i(EM$i(svIq>Q+iAGT?l14ssbkar_Vm6#vlwyxUTEeaA(R<;Dj(oUSy@Y45R!V2HrfZ039bd!L2p*7~j4JE*yTPd!g^(2)I?)KV7@gJ&;YeEgC`pw&gB0L}7NUKikd{D~-d<O|sL2xOBV=xdWMcYhGfhg9V7*L~~^aS)&I%S^pYms$T-)i)3KcjY@ZN(^iEAawT&KVBPI0Vu&6i|niLuJAL_U1$_)vO$z-4_VVFUFIw{Tep%q5qr9YRe2bt?ty_|NDGo=@nFwIELgofb1K0-j5M1>?0M-YOY$xk~6Du{p`{UXnCkGKWMZcG+Hl|v5F_n;E|9>?1{sf6Flvk|DE5Kckw57X5p9|)sGhrVL81aKd15j2x_n7vJ>IM!(Qy_#q>Q1hG{dKa?R^{Dl-R`$i;a2E!xrlWjRPiv>dcc#+iYwhcYr$7jPV~i23!*L|`-3vYbi}CMZ6vljLu-s~v07^Qjht7AAD06c$z>GiwxYBNw#!!_Q%`60!<DvwlcIs{W(+B--=`ArAeU7H~mYhhG6lKJH_e?>R>yxF_JBGW?&zYcEJ`af8q)8DU|`os<MJk76V>Qb#U<NR3xMQAKm@<BDcEEmt|n;s|o<n{fjo;={!Kg4q1*|LD*w=&re}#a0~0WlsB^&hgX}h^(^%rfM&Ck~fN~Rl{{(f?71Gj2*vm{d&4cJ>x!QUTr1JTzvE|@<lK8vt0r($(<dev!-3%ShEid_B=9xnMj_+yL-8ItPr5i4{07MTl#=J)(i-%m~3`E_m?nP@SWIToA~n!+Tfzv;O3-Twpiy~F>&H}uc)sUAR{DOfsT+I5OfvrVMZ?qyQUp_M4KMNgPfV!O*=|w=B9T>XRb#6(A=<bE9&FtJBN{4pMcd7HeJKvZ5-g1SBO!QN@IN)TVW3}1MPs!KS^HaR<vd;Ku`7=5*MOkX5iOK&@tW{flYQ^-6kkFBB*G9X$^PW=~(00sM_HCR!@D1uRHDMaLmrD>K4F+;68Oe+9;ug++r5WEX}(>@ks2gZ)>S!fcCuFFM%P^IU`h#LQS^DaDO3bNsQ;vPw4-m;8U%4W$$witMr&{wreK7l7WCXB;pt=h_bT-Ksf}sn2PsQ5rza$TmJ{e7#AKTuq)_?{}@s9R^@KaMKb{UhBgJAZlzD%RjaI=g^+TPw~d9$@7Qlrra;I*3n7RiqU<ymWBL04sDCyDeUOP9piIP0{qgrA1W+ljyUt9|oz586$2f;|MH~^uCL|}gJg&jctc4zdcUDzz$OuX*=n4+`ZapLWEO_}q?95m)jf%L~1OE5XeCr}ow`EW{z)Kf7shrIw+Q<fD3w-$>G!LNgzg_%2XG#IWZ0;ft5&3ZE?4R<NCjoh<Aj6?7%!`tLZF>x#yjcop`Nh`;?7IFNoX0I;HHFkMD$gSQOLi=INU|nlJM4wim8Rj=m-HvHgHa-(8_C7H1ynZr?U2i5V3$-5%Ut4Nv8O9m{UB?9G#_3#(bYKnnw*%U`~-Oj&RI7>JzvbKVaq6jm$C7(>IHM_(d@0oS*LAaSW{!6{y%SYRll?_Q&d*TW^jNTccrN)saFLgfN3)Pq`wUhw;I@<k9Ut>ok(&s%CJH8mq`6<xy<FyE7|Nr%sNESpFQilND|KQ8=LGJdH@4LA@4f>@r4sb!&Ml^n@FcCxMW0lCw}`Ar&jbHROO1sa?QRs>EUwLFDSZ<38tA?!g!sXg~v}O=rvfm(Btu$?Of)`7qi1}?*|z9J9?GL23nhg@Y?;d9&xAXSrGipirK-(Xw5BJdqS$W21jhTFW;#rzLP1Q5aYPf615)NGp=Y1CO(flvn5tFTzpnISmceuSBX^`Ju?ed$?@<&y&gjh;t(vqbeTq(-;Xt&Qk~letH+5|XH9{1KI@h9I_yjzxfMS#f*Xx#BN%NzGh$geW0GWjE-1ulnPV<`z!NjWexwlNZyF0j!I0p=<6~<o{(@38jR#v@LSM2Zp_;XqpQXJHpWF?ZMnRKt9y(3mfp=6{(LYJWWPjlzq>2oqz7Q8|IhrJQ+$a8dWQOh0WS%s#3bC|#2IyQDNQ5K)8bXj?Rq3i$z*mFZhydRH1oAQ9fjkB1K?@mZf&^PQ1%vlVQHz;cr5Fs_nDY_;6MohBJ)TJwY(S~}S7lBMY2WTY3Aca(g(@lR2+VTT8azJ=alPvvO~@Z59}4xex(4lQ`V+T}4Ah*m92<EkP<ZuK_RfmIrF|w}Eaa}V0aSEPTtOv68#s`OIqG#SqcylyJ&RVif>BEfGvnGBj_!Z5IpH;IoMVxzySh+zD|1Kb4ZLnKaD?o{A9w}ju};u%dkoK(4Aq@goFgZ@hU3#hdwuEeg)qsGE-ML<LYjHZqhyy<7!Hs~1|MS8){=RVTgg8%>FlDh#jE(<eHsjtfIfo3FGg7qE?|0%l@AjabE}z?p-F271nGytvlC^aLdbP6(B!uVBio`R_&B%)&GTiwJ<y~k`EA0Y^#hDRofpfM6me}TBBbOH6)Tz?oL|yyGxEkH7R`V7B_5}V;>o)lUf*D#H;!7f3v@??wwc|$SlnpxCh@bvYRv8`I9b6N8UM8kkK*3Jq#>;NnbBCsi(i3@;s~0&3C5zYRL`VP%_c5W5;c;e%h1EnEhOJR*cG#VO+wV@nGUcVukG`kmD-FD6f@4>LsZ830n!Z4_n~g1c|Rm-xurfN*oCB)sUI7e?QMZ>`}|wYUyz)x)FNi%9-Nfv@kt@PzHXzf&}X@2q@$P&G{DoFHC$m@-P<eo)X|uGU+XN=T}L)ra#D6X_rc7PubK}ARIaI9=P*ay5qx6@dMl(Ggx5_Z-J*rH1!zTjpFAY0`;=|L9$Pqt5mj`bjHcxnwS)<{pq)M?bfE^z|0uBNe^X)O!ehSUIihQE==7u9XV4KJhApYn0sY(?B`ZBW;%~<5<hOB9+I=#pcqA6(>F;(rg+NSH<FxMVlB=8swIGR^YV2-#yfz?L;Uw7hP*o{L{n<b_GNjPO)m9<jf%ll(gE}NG28SrJ%-q~GA{!0|gygcXFLp<p3~Gerv_7Ss`tnlQg^?X;sn7@cFSOfmVx~<Y`#GD}`C=y8QD?Snb+<RUULvn%29EHfACTSCpg^YU&dOW*m)Q(%rkvg4dh6mI@cRXpt4$V*u%W=(x@~!@$Cdd5>Vr&}-^qOxbv)=!YNlN|4T#dEL6D_#VCpvFVE;H#MY>uqX|i%TS#C^qq)Np|0O!hy>)0gxiYh@l-lQS|t&Rj;Lj8m+R4n_d=$D5%rpNY27lJa#v8<P__=(XV%xduC%3|c?0pZWW=G=t>oF--)T&d7>8H<2uB@JCt4G}Z^qoGm)sxn?wpN+wk=y!Vs+9peaMWR%_JL+F7iWHn`v_fV96cIC=&$nPT2^mBRMwW#OwYF8K_bx)c>Vrj#i^q-DGSPUH95>I70*7XlNxW3pf8@PxA%M0W1Hln*pf<qDA?_WWC03T9556hlBNZ0P+eR!b$qOx9T6`%#s9@rK6^bePgSoYqUKfXZhqZUUMeF?YDC`W2)~Y|ABwpum=>pq{B@dkpG{eNH+u79csZ16XsfOqKEpV02(MX#hUEGq{BnvACnMg_?8z-Ka5KwvQeCPY1biAi}mK$h%BoKL*z6mcyC4|YQ`16VS>Gwt0leF=`w@pv|;9@II<2BUMo$W2G#uw`|0BO2?C8X_=r$C7JRf9HNgLpta1SD+MM7YSVxC0O5h*TGRU1vfqP-hRajjWvL@Qx*(YTdgj0xP0WS#7NOD@>$P<dkqGvQ^xV%3`@HZt$0Z7_^B4-DdJxKn)o0!2{^}D+<_zjGhuLFwHP=mOSazxbaw|jAc^#h_WQCtktiZmh^fyM~W~nATA0)k|4D7G#x^pvukelQtnNh8k6&Fch0Am%@`ST5KyuzyBa@IK1#kWA%`cO>hBQP(6f)5&~M<j(ZC_H5?qvzIknRm0GpJv37#*@z80Lv{^#AcE!RwjNpIUmH}jx`KAtKzEW$7th}XV>&G{EJHcY|#qvE2Y{IVA%Z3u2Ni-C%9Kq<y`XMfjHtY4|(VnBI04Q&<wp{#%;#g98;UCyqB-q3C^`Pg)&;3ylzJee$o8E;}m#moT{T2zr3mH~6g-Xhv_n8Y`4#9st4Ph#LGb-R{fiqxWV7|UX0h0dPBh@=&zpbE%=7u%P{B^6JpmNv5(j|fMHr+Y<mPXdZq8NQV}dvFw;{f>ICAc+<bmY4w4qldL$rcOTvCW3|ODT|lLB<LmsG4MR>t}&0AbXtva6>pROp#J8nUv`xsp=?ti$gTFLdjJf5oE7SX|Fv1wC=<wMzoqN{Wb)j<q?BX-eKvwFE0F}4Bbf#jM3FS$_1@b*$kz=391Wq*?<R-<K1R}VJC={^eg2eDL^9|g7oDC~+UJWF?C5W`+;t&MUkDiLi}YV3T!+JA(KeA_a>lV$r1H_c-!J5Q){LX^y*$)NAAWs&r`41xQz5)oMTqJRD+YlG9$U>=oil6@J_w8?%4>7<HE^(f&L}|1+LLZ3Z&klVk&wSmeGAX-9lS?ppt_;tYA6{qKi3Qier%x3Z!8skWTuPKnZ}dP97Wy3;^w(rFX+4vXn?CQ)L~o&1Y#2J_~veS8Nq_f6cPcQ)m79XmYHu@rFbR(;O&)0dZ4>jB;t0)e;u><+$#_&Wg;VXs(4%S^8%0ej(3=_M8Ew7QyCb4muB%4YzQ}Deu0eu3G|kYin-rCk&0n(&BNfdaE?qg++j)sexMmZw?_@0&!W3M6i)Xw#BHZHUzv}y{A@p69MFR-E)~=ob2EbBzCM>|4&Hd&MF%7)q5AGjkq^Rkbr(LSgo<Qv3KG>p)|Y87a&i|?fi)3nr0;S&yIqx6#a|9r=Qf&x(02@MO@0{SHl#5jzB-C5Kx2Oq1<IlcWT*^u*7Ox5c&Y3qBA|;?we&*h+9kseTn^wz^~`Ey*3d<ERh%HG8`ncH{KI4V_rgFM{#ZV+md6)^Cgdm}EWYI*IB{KPI(A!e4#m%}?-hJ2<X?{qMY>+H<=39ru98(TAqNY%0)2uZh*t}P1wcAN0|)+@x{U<_g+goez%@#fcrs!&(X3r!BV@}{c%2mmAO6g`of!bV>vdeogf60u@iRi`zoA{{_}rRqWdb{8D3X2HNof@a5|_9<!{w8ke6=N2A@wsK)9o`!tkJMT(pGi~-bx~0k)~p2Bb5UXbN!gD;!kxzgQ!)Z8QWAz;$wAYZiUD7^etYnIT8UTbw?{*n{h_Uex74yo*xMA6ZLu7=sz_OI{F%fMEJ$}41|pU<A$Utc+VK-P;c=cByYCk!gztJC_aJFw$B5T6(U<I@&mK@t4*}W|NImv#6NsL>!9s9vOwZ-g5-OxWx*P#4)<ubC<1ptdvU*e=d0YEqE|fM;~X~sW&=vOzIE}_Keas&da>)_>nTL5i48ka8Hb&Qz`>W1IfISt5!d$X&&)+dsMC5BW7idCA(H&3(5-HDj?w6yM<bm(eFHpyyC>4_ntC^Q7463`FLQ{Hpx|Dx9U)e-4hUWAmdv&h<6!4vq}d1;ZJ-3W{}Dx=>x`Dev$llO3Pf1is>kxZw&xqdslFb&R&77xuNec{2lmH`^#0+ITeUx+!22S1KJtzEc$9O3c2-cNtpjtRJqiUtT&s_5TfUQ}9rN#2#>UfnhiC@slX9B$Q9Zy-lhp6&jGD{^PqKl-Te%Vgm~#VdB{tQ&sq~mEY4%9jUzy@Dbha@#T|sk1J}#y|Jcb&_;h~T9yPHJxYNmofI$Ob<{hKz&GUKsF3va%OUGjrxc@YWvkA!|`d`7!Z7A1AYDx%@z)jyW|WM?|Z8#$eWz-h?C&5>y_IO7#LBz8!cJNQt02!Pzt#yY=MMgxW=F%ql`1BFae(Lz@YIKxm@e?wW6mv|X9v;nXm_KY6VGI?xx(7H6n9}IJ?&cB?IUIHjqfyV^rc=LSa3~dL1a05QDw>ttQKq}btwUDAc#lfn)iS-+zWuf#Iku$Stj_gkFl*aIp1~Frn)@=7ixfCD~W`CZ=+uOhLe*usc0_WN`Q{DW2i1|ynm%vfiOTaQ;?rQtpke8Sf*e6d`Bq81M{Z2zax1QWC-knU^&uYVpRQGgUMyzVy6)hVxY`^D>M+j~@4m{0fGSI;=y;n4FF(YGz6~e1=b*b#gVITW*)!kqSlrSnGq=~%4BMn?Mfe_r}gyrk$ojI9>ppomu%=Tnl<?0)C%bS5_XhRZoM6N(Ef^fLPv5~zjMW##>wx^>__Z(Z=7n-L0EpU#qXDS8E9wCiZ>{4;adSL1qS_RaAwKB@6{9ek4{a(o8w|Hs(ieJ^&D6m-LtiH;8D>B4pg~>BVyNgE^xjL|>vm(OK7Hk@VUSHoSYXv)S>7ET}2~=Rfjra5-u}%D&3Nk?)nYuj^uuNAsl1+)Xj6VP(X`@H`8guqGz?z}qF}yC8>-I_fDRE#@>0~WHNav0JHsCcRet`ojvH)lfXadLT`#01<u-T|Ol+!=|o;W-J6}sOqy3T>9d}9C;IjhwPUBy*g1mUc@!s6`08Gs;D0hlGlV^zJhWSLb)M5=044b68{xV-<q0G0bFK!;<bH(;0)FnZEef;VH0TD7g++t^e-Uhe-e6$3VshScICB;tiG>)JLWL~{n!sq+5cWOH)X>D<U+FWi5tH?9a$ttH=g8xszaB!vgbo-YXm5pNk7R$WdjTRpo8SP3Z?>|<%x>YN=);=DRka(e+6-@(4TOfQ4a(LRdAjbhmCRpEjZy`F(2(ZJJ8U<fjN*!+f8)`tgl_yo(HyE}Y~^Y*@Jyq@)eUKw>(9VEA*j)_ZF)!+2?t|TtSmT(e7KaNwM!qW!bAqQXq+nC(xO!uV3eu=s&Y_D~c9IP|i5@_!NQ%1QHd3SK_@y}5}6BZTF`-faz)g*DSw`sUcFJn0+wZUcVuiJK+Ve_e~V<8xkNzn6n80<%FuS^sGmOG`ckZW@JIisO-*Q>x>CRzjGE?w9>tdE(#h6-{zIp!d63P3Lt;;;|g5H%g#UTBO5p<M^8{(#m@9J(F1;fPWhl2_iPVm&2<&PuY3#Yb7*Z;SY?NeV9%0g*!jG=?vBCW9I=hRl<8XkOj6oq{%)OSQ(m8TjL{7dS~O8yVcAd!c^k(Yt1C7v0;z0U*pWBG{huFkq5T(59uO)Eo*aYAW@eZ)$&F0``=O5tS@0j}{jtg0n;7Y7ANuX#dIvfkbdXVy#0#F3p{{yl^5@2iQxGRREDe`E!PImo40RW(KM+I)puThZs2N;k3CwPw@x{R{=SI=3&-eSj0JzBE^fc>fxa>SGKO=%}sn{UqyJu?~>G8v7F&<b=$P|i!t%+;L88hfwI>tacDbTeMLxchmxnbX#YF{N$^eXODRD}a)eZfzZKkHgRGP<=hiQKiYd(`z5OfXZ*Ta~--XMlp4*6$oTFTOb^AQp0?XQ4pv-t6FCK{!`zwlt3_8s&lh;(WP^MjdT1C@|b!~s5lSobmIz~KVF{Mrn0x7Ghep7lCadOt8&@;1_C1``CMzR1(fWxbnk4^yXAotUvd_JWetdC?WD8U{hTTUlWGmK)=mq?VRFR}|;n=3x{H_`7nkH|=y&<0{i4hFyikLXR3zWin^+@TYNm*s%5_%<3?lD(-n^^s&@A)H7itb~-|v}q_=hN5)D>%NajP+MF-J=*PU1Gk)>h4r4CRQ@G%+8~^dIq=t>{dF_aYu2;1n!B@<p?kN@gj%&oAGW4~PajCfyUgO2Gv#BieW&QJWO<fXIqtxLNoBE^SGocNSfa|&Ju@ywDe%;QbL6;t(VoFc7i%2|nL^XbOo&Bs*rs|M%;@h|oq)$<;>;W4?+mU&(&-)5uFC9Ps#|3YkhtlIJa@VlvMV>peu1FzND1>846tN&ATToUdqbz{%s6Fm-m*XbrkbLeKAVw=0y2yd>~?8zm|}~3K0!%^D);(F4gNmL|2gvrzPKOj<(Ds4FPz$j!q2N3dh|C4Y&sDFx+-k*O8m6)^9}a;waW=H?vS?olDDN;HMjEK4SF_!2JeklpIF;th&QV1@9|qIm%5~gGjWei`L0f>v58u={OX%1h-ZJ(k39dGnyjvD6z8m+6u7FcnkjD73qa;`mZ+4}y{{3bOvf*9`TQ&J#kw~u4nH9|i~Tk0etL^R&mW&!u;cy&OrSofXs-7D=c<u%%peAGWnxybmrxb=f|r0@rK@7TmT-CJWN>v*&)<^C$vjY}l-J5%kN40c9J0mFeuat)vI0aLG(djGCm~vX=f{@pBrKkpQcgBy=sBZkJAal6Ar_2e)9(_k$-9X?$+RwlAxaTWLF?1*v^UE77k&0od7Vy5-@PvwZ_GeMDaoytlv7|4K$MP#Xfm!Bt}N#nvm<58U)i!d&ZT#X4J=VOv9g6b9<$~g(hnUswejUIz+*9Ba2{WB?~K&u8>K?<<Pm-Q1R#pfO_L6-5A{(cA6;8z&9lHx(30Ami1DQdncY+~<>){uV<xo!Lq!TJO_&{^r7b+0KH*DDOs$@`kgEU*uTjMc50YSslvpMbAP(7uQ>YvbZ{!DQJmOQwM)+@V*}P~XB<s17HQGp*Ck-itzz2$0Bh0G%5Q>~G@Q7V1#0V6KU>zT!h7D#d(X*JED9B@WF?%wzLrA{(HqZsX9VGfao}z}umYMpJ?$(KH9&@C0m@M$nAWfq7Y@k?jKKxYiB`ho{U8ZJ0$}3gv$rMlyWnbw?T<=7WBoxnWJ@aWyhWD4jZ8uiV*u|oFCfo))O|pV7H~om;pCbiHf3n*19tv~UB%lgk85-ExgZ##5Okva0^r0W3q^JZUiTyPtCfb8Xbw{P`vr<uct7@@<DbDjI2w}xSEG7ysQiMV=qtG=bz|t+iS0ZCXLbdP}FHd>6z&LB0mNnK;cs|W&W6j_fB{)k~r0!84_9M?|^ibvGW&1GHlvx7ZOA;-Mp~Pd-Ktt><eKpcYZr@g8dcEi@e_$+y&A6<Mvtb~DB@@6Z=B>r=K`6SKXV?KQhRMfg9@aI0EY<@+P-gL@H@eyl;&nWdIQ;d~-Kl;FAIBS8szDQ;%ElhZz?{HU1gnb~>{|DBR9$XW*~B%#O0`dMuxoIPi<`lDyXYu)(5!J-_$ysfNX)gl5d8!OHT7JJs(w4NWi(d?D@=>dVFK22M03bj;}!Wou8Ivn_YL2#9r{*c5w?inI8Bbs({(pw@_wFUeL0vd?)U~=Z$WY0)o~cl7!|jAw)J5ERV3Cgmyqh$xN6#`fqI<`F*s)*0(1B?E%*vXqKoaQD_X`73tx!yiq96I(%@{UCHJc&lcP?_yS5kLT<QQXA^^_?pHl_rv4}~vb+=|`ZX}^;@=_VpYcgGeK6d9_LRuk+1a^tRK7s%^$v4Zls#%=KQ%P&ZMp;L)szWo%U`pD|rJ}BBZQR-E{Qw01QRc_-&OaGgt<^uDY?{#Nz=^699J=KdU&|-9Y&Jj`hRMmIaN}hyS4J~xvZB@tpYF%6pPbI<m_v(omBhV1Skz?n6Cdd$L`xh2n`%2;g;1Ka(RMH)ot37dqk9W5O|936wx<R>9C|f))WMx1<yB_N&tGr&4N~aAq;y4ct7ilAHXU!RuWW=q2AP9a53|Yllt+H>wVC&Z`so?a$S$XPYnKnY6p(oX2;EPD8|vK5ZT`iqmTN(r4Uk%QGT%oNBEAp}Ep5D;#Q9DQAzAmm#Yb*gOW@KkVfTGLvaS~nthIGx-h@5gyt@|<h(R+7ZEnT^dN4s>S7XeOx7ea_d>SRG-#KXcx-QR`TfNTQeMzww>e)q|sQi+hsa-<ptP7F)nrC~{jr?B|x#K<HwUtt|kU@yThM~xSCf)DZsX>f<gxNqnIUs?S_7d(eBSRC}d+7FEexD{Rbub@!h9e#(HWU3qV`VG9>GDeWX4yltM+mH2qQAB5qkDG|xZHYto9Ka(@12bOF4?U%{kFyO<$fg?*w%Ft8Q)%#eVX5(X~BL*qK1XzmfVvJd25qxX{^@Viq~h2zWaefbbDjfD4VON5D|6R_|(X=-Rqk<#JV}_@vobp-pqR}_HGHxQHpK$W$7CRQ$J}5c~7gMt%!Bq=XEJ@_ynCGHq2IBPRWEpCaDgUo;L&w@aa1!&@pB*w3yv-zfu+B(jdyQiN0aDj(@^Cyd*`aqapJPHNtv<m2!0alo~YHb)ar0?8+-m2FJ7C6WuzJttfyI;rhHl_LhE1E;zLAk(1RJ(sUU;+HU%YA-i^E0XNS(GV-j3+WJjPU1tKYIo|}k;t;=4Pr`-Zk^1ll=mS-!Drj91lLLL|ex&+gR|~=#y;eu>Mia;O)i>%2Q-b-EM6LwEt?bUEhFKkM!I2Jy-_~KiPK0~Y;<K$e@jmJM&F(iKyq)qCjOD<iNH&W(@TUKTM~11nbms8#DT+bz`_2Q3d5Y+o34joYr6*~pj2^C!OXECo83-E@%J_3pqfmu*PT!WcamN-!)!AqPO(IJWlrhOF4Z0s|?)k822m9?;kG!)9e=$Mz2Y%(UQsCH8sc2YNiFGDCtHz@2>2RG>Jx-gh$xVku$j~yzyQaa3uN&DAJDk54nI@Y6f|ehTouB_xYx(ZOsOKjIv!|zm?E8Bh(wG<v(foCTs8}p5k$b#R(NzaW-@%pXJ9zJ<ek<-XjG#`XBcnIY+6|iwm3))RE3ZTh1duIg)0IH~d!jcQ0_F~Jls2v_=Klmn2m&5HmJf+Zu@>nxP_wSL6I{;>DXcj(`}bh01if8V#!O4BT2a&=VWTcFTc)gLhFb7Ty7^!l!prDEV?T(cPCg7w4EE&@6N%Efoz}xn@=WWS2x-;H;h4aMO8r%!tQL5+;k!0n3UmWY6aTP*SU=%9Sg3>3Cm;}*tk9RxVNP{$iQq6pA`Fcx=y$Fa*)B_m*#~(YxR5o^jz$I}<w+{H4A!@R$V7LNz*>Vosjl>8NT}@4NE_2`bf+si`M|buCf}$z<+qPJNYCZ}fBo8r&_K{}#({Cb6v*d_OofT<-vQ3svP*1cX#|477I~oZn_znzzKQnFQY4E$Rn~LX_`CitLnO__B)Ep1oPDo~5P-Z1g=Q4_fUPgYgXTl44KFN4-m#~@DV!_ng;T_jUgVUiP;8AangkleX|6>7Fi5O(aj0tB^m%m>C~wKX5{b=*QOWVCjp0w~5fL7^lS8vwF@rXF7_fy7%$%e`mrXpa^g;!vI@fHfA*~#H4=AS%Z+i-i$0b`AVSgNQM&_}&*M)$z#WL;h{8Y#n`|e1-!ysU{CP|R901QaE41g6Umj<q#Tp|r%pHWOfER$Y#0A9gvJL0nR!ls#o_ee`wg~}SH#A?G5tGtj*hp1`yBL(7x%uqiMdWO7&a5lmHcM+t|IJi>_X1uzl>i_sbQ`1+n$^OU$P-v{Pm~mpG2>7v!fJyUPF@btZV0>1&E>p&y21>wf4Vge;2Uo|mbVJ0=-ls}qSO^NO1*uS4wHhNwH4KaD+E|}?D+Lboq)`hQ(tDPUo#st1#KKWrjQX}Z#VNUaGz|&O#zObVG3qUAn3En&fq!(i+M{_rR8%HiVe5P=6sEmS4TjqsEJD$D=^hwncB2^n@T|x49r6QMd@e44`u2YZCM6$I`Nby*Qc@AtJ9g<^l;!5Isf71WwIp*M9izA;HC=_}6(8tN5B+Vg;l+d4V6-;aFm2WlZ>h+i#f*4u?ogOKsXVZQLm5#1AqySHvzKj}yt&mIdvD>#<u~T+wWbMX87Doi`u=Ux@9acNA+$+L%>ivv&(*q+qw>jM@)z^yVCKBpSp8yVD5%{_!Nju9yuI%LgVRg!@(3q>Y(AfE{N=^B{KuUtg|!xRu+wN}tdwZKqHu<yxBh)o-Q@(vk5c-D4`L;qYOQ`8e28n*9imY?0`+Ooz+hH0B%7umN1j8lSg)0%j}ARam&0hz8*Ue3KY%E~)5LkIN{{M40OK`BKc74bR+241<!ONSq|rJxF&x(VlUrx4IaGN?s(a+SJ$lrmU<u6k-ZtO$GP5P|0d;B1$YF{M=|svgO1C6yAq>`*;^iV@2V`ly*zrRGT|5bux5Y@J@qP1voUE8{&>%?jNZ9AgpGhylT05Vs<+!5}1PyeQ4*hdqM4=tONh;20s0rZcc-9WZU3a@husHKQ*iMw32!c+cT;&$4f+UX~FHXU1w*Q~Se;W6U(FAO+6QYsYE_2P`=fa91n5>}2-m&}^C#?FIE&ucMO$Bea^R}N<uUBq-I$@%Ugq<@%5$<0H{GMB>duWY>rj0qXQl2VKb9uabr&}K_>S&=}({FLNop~IbCEBTbA~~LV1jyba`U!9&dBrouUPX+%5O~W;D8<X4RRis8Gf_FD4Z{SrTSjxY@W1k;*9sAcGWbl25n{);LTZu~JwjD&;YV7ws`BP^-^g<XVxIf|S3bN2_j;bA<73t5@>)a-!n=ZTF$?dik^xrC|0XyhH&{Tkd5C$={qoUu0odcR3aEsZ&N^m}CQc=*IG`y|poTeC@CiV#5a&gHk9kAS7KW0D|G|-bay-rPmI!uTd~?NMg}Lf8GUYUwA6)z8p?qlqx%-9T@8!r$&B_i4X>3Zo8v>oGa!|4U!O}=T5RKfC{O&{;PQ1?fb2@>yZH62`5MGa}&}vd^f%_SzXc0#mQd8{(##ie*Ymg|*Xb)R2&xR?~6S1-oH$+Ec)i%b58baieYNNj{5oLPQvjw9qo*!6KKN9aeMHvar8l~Nn$RgM@wb=L%$Bh)a_zg<Hu?gb(4i${EU=z_&l)Aof&cH+T^;I3)!G<C5uu!{WISCLjT9x9V5QB$0sb}7Ug5F$R(bz35w$bZudw(i@<e&+?-NP)@8~8H449lg65gTH2A@;7dA-t3tze9#hBnPC@lnL2x$d>pgOj=eWyS^Y&y5gB(K4cCwjhopG>O#!!uLb6&|D0@{PFD?u&9hE}z0&3;6nUzjNsTaiNwapY-xNlO^s<GPND9?C{73dQ;VXHF$u|uo;Ja&1SenW|>ue6aE?=5>VKS@OoYSY+T#dmD*rCJb)UQyIA4xuf%|!%?Pc3_lCB%3fVMTQ@@2@#K1r~zT74}DNsfLN%=*g~_#HH@7x%D#cgu)+q!h{&AdB{_5%~gJOP_Vs!%wEhpP%t*va0V3Fi?fiy0WszV$W#($zrxWd1}8AoZxTmYQ%o(CCdPY_o9aE427+~QX$&Ij(`Nt+ykqiyX~4VTP`SJGS)6BK!#l*zdSNo#t=Xx+MQ2hD9o(B<f6ye}bVAmRG$GE}`}10u%bJG?y3d8JFomc*3O_gN*p{u8^F8@9EawJ*-Zro%Uj*5}tO)1ILdUNLW*{*)+q7NW@>ewv+jTZ+U^Ld;8)R`eL!dpK@}CBh{nVkV<zv#cFgAVzGWs6e6S@6)7zk7IAWo*>xr->CmKZ{&cnhIoE>=v&sk#wqlC?-%tWx8n_W@%pC}Hqq@n~=KWDL-Ok_ph%e}Zj<;v$PgQ+whP10f&LZT6h&l}C_v60@#MR%cOc>x6-e-t(rFc`Qofm+6`TpIEswEDb0oCFRwl)-y|kg|i{aUa{t_Fph~9lsMhdoZeh}*$Z?JGm|745|`iJ#Sye1NPNi(2yDOYMME@h=oe!a?-9l1k&YGzz)G(h(>37%$#@#k3=9TqAlUxXLRAQR8Qw6GR9z&dUe7=L_5ijVav0@6)=>oC-=XPLd{xPMgN?N*I%nWPpXnzwoPC92p_p;UTTwU)a5syH-R{<b(ENtvOpVPz);`_sE+d{WNh}QXFLz!lnz6uR0a4XuaWP6!RI7u(B;pub#dk=M{z(yvxOv@Da&ByC&?*(?p)C|O`3hIDk>pf653XULqcuW@={*RSY@m`12X5c6n>h5-z@gDDpa&-zSVZiF1te8#P2`3|UtwwFU%LTC&aoddPZDG;*iKWHScmLAx<(r2w4(vF_@OtFL}`sfLa#TbEDD_#0*(Xp45nc`H(6Pl(8Axk#mGhnrClN6#1)0kpX$4iLc9sahgKhws2Ynl=D!h<5s`t|JYoLcOBF<&^A+J23hOC5cbkACK|&R_&_s#QD&st)yGT(2FbK&L0U#>1dT6BIpqGhqh%aoKAG9RnO4E89JP0IZ!b93QzzAK<@HoodgN?-v-=t^WGI7{SUz3m@OG|>Q26#Aee|Ix_-NB=*`0>&y!lhWwC_!5QY$fQFp$m*E0GP4EOnmJZ6)@1Yz>|Ug>VH!}e7gxtMtLxD;2ugYkz{_sAjcAoc;aHwnW>OG8TEjJ+_2>vGA^l8;#nYnR%>)&m?jgvb5Od@|CQ~&!Bku|5K1BVCA7P4%2ecvd+Nj6M%No44euHWJy$8UdcsuqRlj(FAX9R#gmu8K)flb>fRqa!+H6|{0-5r;#T=5BtuPtHO?lPI%w4N5ir=Cr5ek&dFPvFh@r=FjEZ0_fS6uZzWoMpZ6Hz~lg)M)yp45Z^hmI8jF2neMxm?Pw4qyUFb0svk=$X7^cPaQbuUGS)OLxBJ7I?@XPr|w4jiyW7>0>*4-5#bGc2YKBem64HiK`V^RVvW(4S6zY0t6U^KD;$0EY(<42dCB-Eo_w$OuDS#ni?B|$rG!TR-naUj6}5pb2WV)Rt8H7Vl|c75-VV@B6eV7s;03@WyG@W=a9?j%?m|c*vzWIkL`Ee)RtD5riMyKg+I`-GCAcC#Q}O_KSZ!Vi0bJ%P>W&nroAx*SnqKGxobh&cKoU9&Ys2_V%K3W7{Jhw&5q;U)i`B?@5r4Nl`%_WhelQ^35VG-iLl^f$7UW=4H$3Q1acs~wHz#&f#{+&Ymz6WM{}kY7)0@VfbH&oTB_=Y;-xV{se#<*0I*8kXxR;NxyiQW6Ai!gGXLoH@&b&9iZ)8EOEvr*&H-A$i$r+x_F88Bh1~(sf+dI6ak2b)KZGQ{n@~VF`@gnvo`QU>FxAJwk6xJTY&=iUp^{<jr7A6Sv*k`fAL{6wN0BSi$8Z|0Cg>{9pm4wiAe|q8%^EwcW_bfP<GZfqT&EP4!Bv?1iduBS#)bB&>SL!r9n}DF(WKkN>XBQWmb3Q`P#X~+v)Dv$@O$e1u}?h9mOeF0quG+O6Bqs*26tBtgpv*;!mv(Abp)2`#>I+FpPcjT-)wrS5v0YWL{x@0zTeP3T}TDt;N2dqIMGh_Oz^)eqpGu9cHZ|?-WjC711imd8jpeL6~XBSCM9XUr#@-2`rssmeN75E$}m)AqVM0;e2wQ@I=^VHKBEy%EF+k@Z!)H~rv;So2e~c47q<Q4X40ZxY#WyY#EUHfc57FL=OzI8K-vAO%B>N@vNc=;S51Jj%#E0EvIS<2M+&A+iwS4y(gVz^OuW^cgLA3QZ@?noq(k10n({@|XU$4L(yC5ihwUT63OVsKMMq5bnMu_e(nR{`W`I{~W;QPwOsw)2@Shk4q08_=hea__FAIt@rPhQIq@5b>^qz#T0%B<%fjJ152A_2?KBMmvE!Q;Eh2<FgD>Y_*Nb{ApRJ~>?bzM>vR@!PN;4T*B&F!b|&A3~unfdz8^MrcLh&!gAPyM;JdhizW)qtd{Q%!%xf>33R_sZZc{H2+_(r)^~HFtTgMtdNYr)r62V#`2=2dNV}-fG!$<XGQ?*)}97zw&aS6{K|beC6)O^kRpIZZga(c%#fKQUd`rOmlIq1@;~St=Yx&9;Cgt_)m+x+y4B0dSHAZ`a)FEI^2>W+3g)71EQF%?Tt0-z}eA1y*7oJ^yDlE)|}(%hKtz{fr}t^d33y{=E)+E{ncWC^2&_;(d?_2Pc^_GMGG&Ioup&=yqb0nRnz;G`S7h3qQrbgyAjWAH(gfpAgDU{VX5+d4NTru)>!q6;8=Bm0Uy^&9B>i(ys%YGCInL+BSwj|RJ>uKDd8`&1el~!MOq3Wk}0P+J|L|O;_NcU2(;mY@`S^(wh5d!pvCops<a9axcx{3%~;tBPz6U63aDfi$h9J1_j;J7Siy^gFp-rZEWqWsL(zq&98+a@9w3#v;#27wyn)8}<f57v1)6{RAp@5Ub4+w5Qi>{d(pwrFVW6uoDK=O~A>NA9wG%as6*_XrkQy4krZEp|S%n~cEiBFAa^6Q~Ph4dtJ5@uUP#|KpD(6*MH)SW2vX@=Ojp1qzZmt|CqmieQ7Oh07-0O&Xah8#px3509|4K7sH)|EqbV{?QQS(DV#OUgLH~94z`+5)<T8t`)IQB5oB&5sWoI{S=X>~%Ogvq4YI{V>lG|_)(<}eOay4cIi9~njpvtnrvFLiHH?v-|3`z%Mz%(wwXCI{-(IxJox-dPMERnL0k9k((zSyGvE+7ecF<ND*mP6Xn&=U$ax8v=;p9d|a7D<dOXKAW%fK4M5NjL2@i!(nNhx~jZPH7?jWj_Lo(fL?@?M2$9#_=Rbq=I?1oY=MtOR+Ss|lz?6;s3`%6Yn8sEw#vXOR)aq~a7!HBx~`!@=U6F-p*RVSp3|dDA|E+vq`Y=hcsC1%-swcHNzimkjZgc790`X(A8t3*C{R_>3z1ON@|%)@tg75+g$}Mg$0Q{EdX55VbVy1%c~P0(m0e!&6k<k-0;%BQS5Qp&l?(7aQoyVJi!0|oZDdiRupMKBhnjHhc0{nppl{>HGnqGX(+o227R9D=JaoJ=h;4tYV;dJ0VE$1Q7ru`J)|#l`kNShBTi>(G#lMyDZ$~%0qCbdwsWtqAU(?$CeSVzT($X(xS<tL@R24oP#h%J`!*U)8W_}vs_y9MUL0AVP&qAPJlRffcGSsJt@6v1>FT1rz*2EF}t68AMz96S3W65q7PRW)3+HF~<1Lq=9`DucUU=pmtT<xWv(GBV|?F{9d91=q2TJEP+>V$PVUeU^g<CaQ9AUD4ZlPry9Tk5Rb%2UuCA(p)TaW?T>SBb3Z;{tHXfc4)B-2PP1Oi;wIg~+GL)ykDa4~y?7&QR-5elB)JNRj|Y7aDh>CtBnR*t9q7V;|Nk;{21nO%W-h+t2z5{=Dc_Y7<OQxZN0~<*Mb~bYW67W|(sC!%%O?DFhd9UU*S*AjQZo8;r668mW{VG%%0T0f3=_M7o6m(Ao&C0X<YR9$dK&gFX3Z0sjoz+&<kjGRc%uN|9g6+~nR)7^tg)1Hl2m0k;9oE*m@c{ifRA&yTZmq}m@vj%f%Jy{MnHx<ekm(?&0`OE^@B0FIu#%l?pXNRR<oKnxc)*evg)rsYafy%iClaa|G;*s}7O83h<)4AP+eSWCQ5-*j(6MLN_06ZxR8XXUIel|LB`ttdxTG8wFBC=87auT2K3WKbzG8f&A07#g`eFrNzrs!~vPGq0&!8O_Y{GIuf<Fcy@Fw5ZY~f0Ww5%-s0U;0A&=nM^BQioV~la1!xbG6yNZ_AlZ~KjWYECUoCEYdx-x@_)=b5-V9@hANZ$pZs&BqKMf-wb4Kgr$HpUv$1UUC`8{N2E%#x&0nBYiZ2@&)FKoUP-cUc%_;-~P{xDy09%6yYZj0N)GQRHf39!DBk3vbG7JmHfef4q0WPz4Wl6x@0z399V~&?EL{XLH?xc~vchd-YD1j2pLV@^Tf$FC=QP?4$w25m+O}LJ8PwrG_0^3|C8qDHRfiz1CX6mc{EnCGgfh!yD(y)htM3;oa$)s4NXr>gK>e-(yhgtb!OaJ{t;MwpSa+xi+s%4g*u04M**}d(yR+sPTCesa^`*8A;%pL2Gl(pNXbDrEW&+Mf;^Wq7I+AQ_4<#)CW88__m9}Pc{1P2e0SF>!CTAr!u=4hrR^OUN9U}#oFX)r(@+@N_X8ps2N2C9HyMS~cgtzHw-CZ43T-HLUYOC8-?O7Yxu3vJ5^kDpBiTots^xHY63{N^<Cxm58Y%06ym%O7&P3Wvsl`D+D6-Q4ryU6yR7?*ss~-y8t-{L_4TIU>3&8))-Llv+wzHoAOK_@mUL$5-@UhRVor&B)-_wvxMw`i3eI{b(Pp{JV^mmt6t|-5Nfftft?*=5|fMz`aztoR4ypJe#yrSGb7Mx+ZY2Dg|a`7|JZez+gMdzHG7CP283XDA6<$5R_1MK#PmT@xu#!odPAc2a#+NDiT;HG_>8bFyuWH_U{VV&t&01{!D$Wt*()3lce?iw0cTQ>ZW&RnRwbpGC=^;!P~qWwO~q^z<S|=O0^3uCX2!E`692@f@=IaJ!iJzzZ)CzS2V^{ZtNQo<;sfXax00vf5eTM+Sqkt%qemz<J;BJtLO?xacy*`K}{1G*fo9oaWl2BP?%68&gNE|OeUP_b!0rq>(ah+lYyzZ-~+G{3zw(q)AR)a8U%ev5%uXfO(6oPPdN#s<Vju*1_L`9c0e5hEbGBzSq@5`%i26@X*4vH(uoBV&&%lqy66ybXo8W85a-RvtJwi!Q^+Qh4}(;A9fS~}Ok(dkwY{s&r<dBy+?w?4{hKPCGnd<)GA`@tKU;?g7^j0S{h!63AV9k7i^r8QYo}Qz`t%Gt89}$}*KoP8!IIdV<9Hg*cWkmj*`L;MCtu~vVMc9-e;Z3jx&E)1u%lQ$kNK0-mp3sPC@ApOygX(vrDJ~8$+ad?+L@t0-K<Zeyq=v-aw~h5jB0${*fW1<f9#?}1n=dvu&P-ooZhpKZ|!pN6P!I&nGuYKhiXiQI+mD>OiG*DV`?_1FR3zFgRrLNGq9bG>Y{Pb;3QABlRamu1^DJ3d;5-Sddt_Cy1=CjKzFpW9UXIi(>1p2U2jBTUb8S`FrL|=-i@JQ1GkwqWk#{V=`xOiga>3TkOxW)Wxzj*^lL#0^llRUw8TBuxlC6xjJ*`q_r}U9?K$BeUtFg};#~A;dQFEgC}U-hYNl1DLnj7G=!T013KtB<vjM%$ZG0NDPUg?E=K~oisE`j#)R9gm{4BS56EROlJ?T@|&SWgL!@J72>F-PKS%vs>ZKr7B64X>P;*4faO^sLKagU>SXK%$XeT+F;Z<dmmIkpw*+jLpkYmPR8&b_S7y=tU9Nvdmo7lJ(bn0GX};z#e^vH8FDn!lCTMRLn^8AZ=y<%E>!73&&lfK6Wp9LuBZ72ndfNjyH8aqH*WT&s@RLlhK*GdS<{b~m3iY}!q6{5omMy4g-0+lHwUPzFy_UQD)jfpXV@6p0LJIYI<>c;iioB0XulxjmrBt($zK_FU+!980CBiOzp^T57s_MK@+Q`POv1o0DYhmj(n(3?vfJN1um)3W=~0lmT8S#l<>^0AmmV0)q_7B8Vm_fr}{GR4M8DNltl6%KKE|Q^cN|+@|zMnhf}4f0~jtGo^4y>grDPCz5XDbSIUR*ExE|5N^{eOOu;8$#J~**qe8Npp0^9m}Vwfomo1jk}~~}WCXia`PqbiJc=B{MP_SVGmJ+DiqB>%Sz;b@bs%VBAc2#>6Idir4qa=<#c{l-hN^XBNJv~ZNHQ{XV8?}BAPXo&C6f`XM70flwm|{&PyiSZk&Yw+kxZt@NyxkpT@@&ESjGQ`u_3-y#j9BP6O4QGuy_)k=Rka67O8}!hG*H61z|86oRy&sS8Wpr!rv(f@2i3;^i;yb8Wtb{vZaU<Z9D^dJ#V+YWP+r*2Z1_=416{Q2`XMT;;;(Pc_AA+$;y15^u_S$XVu=bK8ia~<6Y-|N-r6R(F)sq?G4&j1rB>F&_})-KaoOLwE+yg`m>DoyyE14?x&ygr@1QS{w6APSl0|xdX*t0+#Vj5zs6B@07mkMJ9Rd2#KlMTr<ZDx**a@g<eOp?r{fa##%~CnEZU+DV!3bii#6g}T17a;F|y-7=YNy(_@@gpc(;ou^QR}^n=AH?b~)&ue8H3Z4Lr&H+C332S^%#nFoEqJLC(!21K_IQJQRrJ<k=W7cNxu&b3)iLiUE6JbYU$!tJ`6xpt>dAI1?u?v_SLFlj2RoY@{X6#q5ER037UJ4cq~9vp!+tm*mH&hMDWwUC+zf9%x<Tn9h_<R*j}cD3=oq2fD_CvN12dm`ZolXsGpMwOag$EIv}7rG00RHbcq%nXsseY``>|0Q9$GK`MQL*JsmwU)|N=7W#5^76K3J6$!ObJMu3T@5wjs*DNV)y3x5^-R#{jD__e3F`@sdOIHZ{-eL5l)#W(CyK(9K2mmz(Ex~5xbEslIjDcFCU%5ETe3TSf1N{v17Q7*yx1@>A@Z-OcqxIO07olKPPKMa@>PE+7Bjob)aS=_GrP|d$c+yn1gHmti5L>4wX+B#4^y8rGB;+sT-GqHW4<xH5X+Y~#pqjle!AcnT%pVLJ#5{?hjZ7;D)bHDp#Rkpr;aqMZ_R-I;=Fv5lBU;GK3IBAv_V_oPy)&|!vkt`ZRpT9MFcIUqNRlb-p{R|SpqG8*{ss$6PZNm3{r<CR$?hO=-sta%2ZkLT#2u#x3A_U>vvE?QsNB;gOA8L+c3Z&dDr<acKDAt*pgnsjQ|a^hyCB$sLX2MOm5<(#slD6F?~!b1KeW;2KFAa~2Lb=B-h!NYff?*CYcGPOVo$Gte#q+t_Qb;aEb7q)@$=!0xmE0-K)uwJh;-cgzb-ABy9HW6NV)FCHjU{GGTGfs8!7wX;Ra68LYS_ydtabXUWVG2azMFmO8`Gc5yg*y>*O<8J~657LtNj#!&=u4vF67J)J|$bANsDoMB?A4-SQ$+kZ!xcQip&ZmiqEH7?z{gf<NXg>SD$KNN)y3ds40L3Iz1x)&Q5tmgO2nPe>hITEUd`b#y*p-<XoMMWKNXrV8EU!*=eLqR~DF{Y2GyNcFo?(4cD`QSZJ^-wHEc@lF`CzSn>y4EP0*8AefXwAWmWf91DYFK27Nvtfeq9YQ3KhZc0JFfvG%E4cpyR3M~YQq4zc%;Fx^rM@8;attNL`QnK7^{@`Qr{@hT@0-|3b(3zjz33xbF{`{l$JTU+$o<FsPG`&&xyyUN%nfn8i3Wv`5(4ey?|f<qL6ZfMJ`6wMIPm3C)vMl;3@s$_w2f&f<9;@4M=^wDBc}17FeiTFIS)xK#?=h3XH$7EKi+4{;cp_qUgUW(Ks-I1+B>q3Y|1X!Fe0eVA7!9+!@yP+iT+h*HRScp1h$mjc#m{cL|}IUOQa`(Z&z)z6KcT9!)V0enS{v&FV%9ye1QQ_?Pdgi44f9Qww_oj!Jl5&ktjTlZ$I|wGvI1&#6x6=>N)<8B-~u>;+2)E*J7>?R7!w!>0Sz}$uEPT;;=kPLcHGeyboH~_32)mN^e<P^bSJ3i%?#ECQ5;ly%4389EIQxS(IgtIJ1*=4!>i8fJGN)N!Sa3=FqDLyi_-Iwwx~1JF!L1jHvq1g=fMBGKBN9uMd}$847})G&Z+Su8e{}m0h~M;s^L3S_PNl9(>~x(MQ_|Q!5VB9mmY#w>#BX3IFAnIT4Bz8p33>DtifMjgah;0yOXzdO;<C7L2}u!2ZUelffeRA6fl4*B4|Xl;9Sa<(@5VQ_MCO7de{to9m=-X?p$$`i~Gt7FVqRAPP(gcv1%3Rqk3sbf|#q7urr>=TlY})}kbwwkSWGztpmOtT_TP%G6)%&hgm-|8fFI5_tY!Yd2Hna0qwKX2`u%zr-x@Omi#YYPsHcgZ`YX;TT4FYqEpUa!$J`)E{6jM}tU^FRQ|cxDqjaOs#|05Pni3`8-%2R5JF<)wmpTZsMH=8nC$D-39+Hmt=f&L?~fvf-QR7<17GYmPU^;9_TUB<)`AooOq&#;JdQLngpOEJvdq)3^%E!&DpWfW#%vQCThByA96}${_Q?WuRsz7s%A^2mbvJ0o3=#Px#}krC|%CgS2gSuQxsuOD;6ZZ@tv-~;AB8L-g9XE2>qh*oYN<U2W~Jd2YRJ_gm)l^q`%0|;nhv0?T8b`GMOft^Q+r1XynphmOYe4aV#&_<!oj1lw<NQL&@F;46DqXPj`x!+RbzD`P=0sz_FSr3-sEr8#aV702ev0+G9<Ofjs$yBGNIljav#RP{|CjY)qqC%T6YKhCvGpM8p16sD(nxAWfyrG-4z^6n55j1K`Gqf{PZXHoCDzUy~hJ85D%QYWZ=4%H><+NBLu{<HiDrj2*geCQ8>B<N&PM%&{DZ)uwYyA7s2r>=_f%m3cgE@t$;TzAlrO5gm$L7DYt2f_pTavO_EzoO+Amo<FDt;u!?DTE75Ef5>A)>oD#prl9rRhm>%-wdJlYO6?LQBe54gmxVc$kvMUDB>ShFQeT>b(X(p0TiyuHCGX7c<6eoVKM=<fR}>p_rE0X0!e&9@Bt!@JmK5?bm57=#h#FV&EP7275?6ZUS$?H~&FMK3+DLp6S5oNhnIh#(w@9*}q~ZA<1q|CfF-@N-i!^xWYcytU=NY4nToj_;fXgX)mcWAM2Q<KdP1tyJJPZW$B<y*pfh_R4`xdUx`BfHy_XqWe&n)4JP66y_+7x`XpZ>N%C=~X*`v$v0;A=r(gj`NFP_CHkB8&9{kR$y30CFsQg+8@FgLH(xB%o2B)@v9CUwt*S(c-T>$mcDbq(gbrO6!efeD;&&a>-l7sjKgYC7#CBY#y|8v9fj)(a$E(Wf%Cki0a!~FL=L<+?Q~>9a3w>ebCh;(N<+BVd}H{kXZ^(H||DoBO#f9yP$g*ReZX#BbXQi2Pt`CW={%FB*B<Q8BPHA3k~NH6&J6si@oX+U`VVq?b$N+r!<V>H<&2eS(QQ$hAO!=0BiO;d3s~<ovJX=Q4GuoD>y3x#BKS;yYg&EY{KzfXn&od+T!eilnDk_E8W={lPm$&q=S*1#F%o&70vBBOaOC*Y}Wp0n3J;@KoOGJ;R*617&BQS_9F=5WnifcaJRe^%F?X=!*DaHB1!xuYr0>&ffzF)4$@4#Jnq*w-pt`ip;P+y2^V+*B8>-gI}coxG1A;};cIb86B)Ou{W6rJ90D0c=d!bEX`e8fKF?%Cw&DtDu>PmcxyNXXN;G4rChQhu(56}85O)iR?rc}!6XeogOzXdg;`o0@<3^GMFG>|Z!?N;mXA&|dzAGFuJ}9CNdft}y95ev__2dIDX%fUfCwO=F`>;isE1yV}R3W0ov)k24QmhS-KY)pUF-V9G6x#HO37!6%>f&Z+s!zsvtpjbdHbio|63SPzn@_1owwjL2Nl+z{n19*%drPUFM$g#osCEc%Y7yeS{(ZCIMbhllz2MLelVrW?YFB0zOC|VHVM(5>TFfkW6J<9x|4UFBXFt<v?CK_21OT`vb7@Z|95dkRcwi$~sRQsNq<=gKI~QfjeCwi2-zT34u4|`xoNStA@~4NYiy8B$_K9y2CXvwDCr2-ppVrP-{63D;g*L00F0+7Oki@*aQ6&CD?29=Z5|ku)0)6jUr~v=#fXYGf|8&RnA0Cba_O9au#D)iIgz;mbB9n_FjMREUxgRkQB)l_c7gihd&!Jk1)lUMhOlcs-Wy9vJUZH_qUHak+Y!0QhO$cqsmezP49v<sKcS8cfnTy{h!P^v;Xw2C!yb38g%ga<hDbkuUIJjKN6Ezc{9gww92epB(1Kk<;EX_dJ!WxlKiD2@e`4A^nKq@(m!60b(@%C3@v&M0mekOuNOXgOR{dn%?$_sWxjq7j<bIs(LYFA+CHbVDmmUEv$Oh&X}?Axb!BZvFt(QK2-`}AiKQy^Y6l07TFzQhgC<zT%z**idwSWnYJXR;fp`Qt=zqYp@P=FO^}e(Sa*<0+Q^s>2)|a^|Q@3~kVVQ+Vc#t{=~HQQ8GHvMm1T9$N7O!Ib3_X!c^~6|V)tvk?3Mdwp?%RxPfEv2N5q%Ry|ja6H!(L^hufpr?l1UF!9pLdS%K+Mcqm6gW{c1NHg+IZ@gkocOTq55A{zvCA;|zV#^`Sk;ofgsJm#WiLo#Dv%X$oyOun&2Cz`T-R2dAP#36?rk*X@;+y_in~?SQaM@jhva^oWH`6yqZaE9nMMoL19^QvdruZIjiN3q14|5g;O$RF^r6aK26{R%ohC~E98pO(=xSaGHhG5`VpV@i@S4?Wf+2w9@sueGVqscrjjRA(%lrCC<wxH({S4`YoR2O-$fd^}DRc~S<LhWK^g^OAiJBzcT^n++g#vNK708nntv%)Me$>`b=*S?#BD0i#s7qD-kf);?y}4SUdF4sb=g!m$J1V!ZW#|eoE;8>=p!QqR2~q@nIS>)c2Og#YNNV1WN|_|J^YuA+<}A-rtk^D=0vY)q0s8$+%5xMsaK!*8#zby?WS_LK(2Bz{X&reOP(nYu`b$hV8wG0`>6Am}kSzQD5l9*CD<!YE3PBH`s6CxQYF~)SztnEt{M2q8mTEVSSG5~4R=W+}YPV;9;SE_c^dXM*e|lf#&=jNZW67*tSmHyt(bDQ<UzSs`DILk$sb^C0){645!auWN-}N|5H>i!uT&ulO3wblCfZmQBuB0SYaJL0=-b~3;6iKdVK!&WzCk`J)wZ2DLPyIN<iSObc$CcFWB{RaF6^Ma5tByHtNSDU7#ga5e!vxjW*CNZ;8JG8v`P}a$e{AQ>ApKz7f>L`IG=HQ(*-en^t3U|>SkFLo6su4AIIET$op^0)San>40BkEC!fQmPFO)K9^3ZJVRWr_|R9X1AS;&;XbHM`aUp=ELgu&i(RTGw%;10FBX0Z-99I!9@Zpg_RE+2xxk%gz1%?X;%5cExier}m=y8(B1(UZyuO@+9XEphUyM6-#Rww!p`5THVxElg^_>jgsmb5w-CP?2~N0p<)ieT57URgS(OPBF=1%(Ch@Zc_{k)qbI_@U@wd*~`6uT8uI{xnK+W+RwxjJp(;C547ElbZ0Is!gog8{F2PvN2L0Lj&1;VpTMMED8xfItiaYcoJlR`P^Cs}d4L3@7R^~ppwlKt3<jGsC)tnIRnXX30CAS3rCHh+GmXY<`dIF?HMYQwHh0dnq;2Xaz%wIFt#as=Rnmxqt4?Y)%%L_AA-2BAtTy-!S7wq3X|*9I{ZVwt5GImojQNdyyDIE!kGY0;OZusj@z{g>@gN{i%YX&c?5=8)EZSTXh6B0pEg!^f!s@;f$g1*<HEVHh3RHJHE=8lwu$#y!4)Q494Wh|BoI1!tS_}p<_w#2wws(D<52W2^Px|`%9kKY6_+KzMNSB`7;>Kg6m-CDut{-&}KyxB09Y+A*H7|%u=F6dZhX>vn2dU4aunT;t9SNSm(GCDrqAW1*AZs6IrzJ-POUwZ<_@k_UlB+>KVf&M>^wqYGeRocelKpa?L~N{y)PrZ_n-(*g#k;ByoKbS%$<4m~JySQ943yUx*}p0)+t-{CR*^6Y3URw2@O6@Cuy#P_c~7j;lLq77>zyy;D5KT9=u2WnZpWBNS$SuQQr^c=l?@G5#-`e_rbv}y@JVq?h@vpAKes1en31H6n6kXXLw~$_M1~ZoYmqZ72T$Kdsk2q@v`RJ+eN0l%4q|ecKF7bJJgEnr+scrx(f_32B5EMafo5--Ia|j!6Q!)5<;+m8aJyrNfo_ZF=)}8|g{CwS8wi&b4X_oPXoT@nTHZib3d&iPUU}3)W*JfK!y}L!GEP9(VjCv<JoSP&&D9%l!X9D10#iU}G{9;nJ+5i?y%7abg~}L59Y5;~xCPa7>afpEn}n{dRC#}IP#A9DXO!$>9W({5V<ZZzajlY;b&#P9h0d=dircxqd-><J_=GZ$O)TOYLDU*jlF~Nj;X-*Ved7fjVIA?vz|{KrMH`}n(m^5e`}`o*I#3?v2S9>@+*Nxx+<I_0vYVW^f)2coAJXk?OLk7pleF}@S<DG2gr0)Se2Aat<wIE-nyH9;gu2rfZ~6IMNKd2VSu~7Y4})K7;J0Kty^Z|SWz?1XfQ{s~Y^<;{xJWux>K%1IB{1Jn#FTZ7tzWj69)VG~ly;>tUXqX_`Ov-SitZFXFk}&sj`1^s|Gxu7th83RhsDF>l~$4(qI5*`5_&vduDKHV(tZ%81~j974|tzpUzasr-oOT(GYyv_Uj!2^qcI!n9x)7<Bk0`dDtHy8e~Z6!c;62}MxbHhUS0N-s76Ameo*M2d@?X5$928oEsTY{&q7gXrva74CxlAkbA8WvOl!0&5HC+LP%5D<c~C@@c-7SudP`4pg>1#&6@CbFoXF^aZ0t^Y%3b56L-Pmx49otZ0N~Y;z$aO9wN|yZIjh;MuEiA)6$tsEU~H4&I51E>EMUM0#v;r<VyS7JSO;b>iYG8oGVM`Ht_A<8Aeaowh3e!COHgO|mv*=~p2AD>P(>no+xVbWSrN1R`ZCCf{qrV*^(I;uXib<Z#lq$n8MJp0JdJRqdIrtvFoPKQ8Nfb&PcgdlV~KnM7=?!wuh2{n!nzj<q92sn6*ErUvp;u!F9>dQern^}i0!GV`01h+^OVcQ#^ei@3@A<+%K!07GCLE2qI85>1PQ!FEz06r1jeL3p+);V`&%=2j9uL#-vK#taA3~BKf|W{r5A@*5g{2Vj%tDPLV^)!TH4zoT}5V?1w$}|4TdzIwd>tKfn8_3kpcNRtdM68RV?>C@#-j5hG%XfN`cdP#TIPT+y>gy1Ur2ae#ToEJBJSgFAuFr%ak}-7siyQ5rr39l;sOUdPQw4TpUnK*!OrAiZCD&Huh*$?sl?YKMPi#PNKn9F@yFnt5gqx=z+#Bm4^L^^s48R!XuF7LDjTmll#}r#N)k$3I)VKRD<*M%ds{QP##v6fmkl*6}^wY8Yh%Q0K%P%Y~?4^Ke3oSEew-K)!c+%|4<35LVS_xanhJYofZ9|0Ik%_Yt$G1c=&}75Q~m$3CoaA@oJ>u<B*OY5F7SFr0rWyV$)P2N1W0Ny!b0@$C1%aM?;ad7>Eh?0fZ4=7AUg=-HR$_Jn$Uad0f?0Ib<OHVN^Nm{qPWUH~wpk#4C<%%cPWakKn<(0<tlCnP5MhZ&zJbK8xvaxH`nvBvl$!sDu<KLBW>f&It{++-4>ps8SaJX(B@KK&g=*AfLyD$J`+l(_bB$m^y!EIol7wcO7<h%F3<S2W^5JD})(VmY89^Q@d&skJv<i_>DA^{oST-EYn9b@&#;J-*m42w|yhoi1zp6qiR>WB^gU4N&@>iOp`j6W+phTFEW5jlO^^Mn^i_8LN>1g|91v|H()_7RB|iaR-O9ksC_JVbL`KYpOtJQn_4fNZ~%-k`|8vFu?+v6NTLD~8V|@eag!Gld8A7nb^$GJ8$P`Vu4X0nPXYg?`*=cPD2-A~P^R%Ib52Ja;ow1F(C~eo#YCvL#keS{+X3_A|2&$g2z%%d6)XWGkMy$PG?f9K?a47}KC43Hc4#|1DF(rQVNy5%rlxR+VK;q<55>fTfLMsv%T*SV_&hZ&zTW_W05MX(Lje16mP-wg;shVyoyu|2<YnM4mk_heo9{}E*;g@IHaT=;=USN$b}+?Ba}0oq$z^64?L#I=8thyFCPn9Z{W2fQpv4P6WVb&_x&870Z;XBDuz3{i54j79-Swx5q9Z|}Z~#R?bAYD*!@4Ar$-4X!7#12kkqZ{#z_Arg`R+|e4vUnCh(481r?-d~N>Y{TWC2B%r#mv$p+Oku>>m_@C3Q=Lhm1%RYbiU)dcKuVhCZ~t-j-*(Ew|b*OLSP0{7@h9fWY7_c;-&N?N_y>nSG1L1KW05kX_gq-Q(L%(N6(tbIYidimMC9EQF+%+*@-rG<Dy&dMCyVFB-TM1`vnM<$=ojQddtAlX5Si0|@PIZhq~3F}pev>|G$e%;f;K@fn1+MoGhcBLS?kj*DixC(chm@sti&fDtd`2ReAumce+U?os`0L3Km`bzR+S*aU8qVDp){&q~tm$rl(h#Gs6LiAzhTqZWNuX&fxB(j#>4?QMYHh%slxNXrIM8ZG4}6Q#tl5#*I1&$x|MB#RLySd7wxShGjqlS4bbzr8m<1%x#X0Ew8y;OH&y?#I$v&M^2c54}X8*WBFm_Jr*)KXs>=Zl=gX^gtPHTM5NSY=VOV;ST$VFogu#F9yf)BX1aI`Ln`Hk@^#nh5RS;S|yXGQh1zRS5fOPDb=5U%SK;@=*^3<At8y7a+nb^yfUD1W=0Y;vql~VHl|F0NTSx>XT^&!YfpzT|EHq!XU0%`F0<0r^fMQV3MNRv$(h>R=_Q+OF^ZX>`%1TqF{4;0l}wpB79FAEz5d0ouBi~dV*BWiuN9rn$|l{?X@V*Xml&`Cw{pIU9<{3osXUS}EO%vZr?^?35b%v&*+c_aeKSH65OJI8XwyuRcv5<K?Qhg>G#*5L3;RH*ed&%u3ZAgYMm9`@NLsd9RUDWchL+{r%m20W*Hqk{q>9!;taH(>+y0b<ws>YK@v(m)%{xk%JA@qwb5AR4T|nqgrR5~|TrfTXG0<mZ9AR-S4zowoTL6+VSrvCphSa&K8Hy$E5<aHywjsB3tl`X@o2nwSpM6!xB^Q-7%U0u9H(>ZI!l36vGh7USxH14ITD;u?bvE3hs*2^{{S3cCA(*%rgORErr%=Z~q+J4r3<h-}NUG5D_56K7Di+75Rx%RYfQc?`_zWBW^x-gNE9ydMFr54`@sb~nV@JtYkD_UA*k_x8;W-0{OL(}jCdT^QpfL>P7VDp2q1<xd0hP;N*0w-62QKKU`=d90Q4z8e;tQ=X*u)=!FVd-<k~x3O6zsBd9rwI)R1CidZc5~lm1|f(J&iFa24i5spp+4@wQPtz*I(osZ^dS0tpTO{(gcBgBat9v;`Fd~N}_G06Hkp}S>S?V!^o}MhE6$d&wscNK1|Z9G@6*IM8n|jvmYW`SgSN-%yrD+&;ieNpzM*YV9WcHikjgWx}Lf?@{<-(&qVuatt1~NTyxH4Q+Uu)5F*1Ln`d=DcbT|D<J`Snpkrc9`u171D<>zfdLO(@)_pM5Wzf9bV|PgW6q{rRq!wGc5t-ZLIxyN%MYeHVOR$(^)i39!`#@P0Si+#^1T<Hr9b65hOUuvV*X#0k&#aVMmdbLt^Bf$8T+fsJEeYGD#Q~HzoQ+C5EV(1hak4JmN^t46?8tuUCvNfKxdUdBzqb9wl15re%O6Jx7u%~t%1R?fcws;#9F^0D#?nu6JYwlc^JxIMx$>^-$OH9XgA~7hf*w7I!#OsFQr%goPvQvJw8@zrd@WJ@4=wHC)3(q~Ei*YjoS5~_T4^`S$Y~9UIJ0>X^x%(o0&I`LKli=9Q4tK(1X?bsO*n$=+PqCM{X@4k?~_e#WEckx)b{;bH=E}t%Kt4QP}=4KPUYw>jzQ-vCGWrGJ3RDJBX>3#Sp({HT_^DsC0w}?_m4$WEZ_e_2S>oKyuwV${+7TU53wZf0Eca25v*d9=L(Tg(NA;%cAr|WuEX}q@}6rBtS6(|N8M`ZzTr%~Fb-3UUkWSsS&!Et+p$9b;1VR)I37X=t+Tuf_WXCyPn(198uq)GO&EmS-pa>}Go{`zf=hnPmC5f2H8bpkx4B9L5Y!Ewp0ZN?QsX#9V|({-X^YL3r6Jf9b0v84pGWW)y=3jgUfN>p>FZM{Q2h#B2r!E(w)}T7mH?gR8KvO??)2yZ$Qx6yt)7Js>t_;okQk)E5#?+7)ZvXyuc><=h(T^caMkTK{IjKG#gJ6xs%|;4^Pk>X_8HiN`At8Tawa8!vC36&FEhchFX?26=or$M#~L{97oE5%9K_~Z>hz+6td><q<0~8_JRmAtbvJKUx5k{-il_KV^J4Ia1^7|sQTihz3}|xhvEAO@2fxCaQOf#igQQmvW<Lso$IEMHOSE<H>Q~$1)L6>Gn!!oq9^S*THXI<!_ATt|LXs=tAPEi)Z#KTZ3q_N7C1DpGuQ=PPP=+S&CWmS)W5(T$$)wCAt&en&O+)TojCjm!^jOyi0p;=1Z5K9l9>wOzbVc(&R7tRUk$SHdAT?jZq>>gHStLx$3R#ENg=MVy&SwN<$YXr+__r37#szRo*K@VJrG1ca@OB%C=VGmsoYk{wxTFwFVWD+&656Rk!ui91Kw9&N@y1*Z#wV3u4*`CzpkS0<hTo}!?Blfx11%W9cZR?d^<v#XEqOUYq30bw{E`c(o}R%aA08K3pkh1+E-KR9&1tG4iJ&)P9(h|ulVA=ZZX?mcYSIQtl7~XE@P=$+B5{q)NGpV)Ht^p%dGP?=KMCNLG#Kfh)EGd(`^9P-Am3V$TxPf<%1cNl>C5hPc2QKn&a?kCXNqI5Fd~G~Mt~!Jw!fG7D0i$agMS5aKeWRWMnGy4ll448YRV`#rm>@zM^9_{fa<d91f1qVZk*?kA{8pHL8JdrIT{ULF7d5KV4HQM#ZVEXgvU@%OjW58=`ZX+lwT0v4faGL7B5l8Jo16&;C94{46(7oxjKlzwgdr2xPt?b0RvVYeibeyyPUD)84mrDaOLz$p<&0VqJaoqg5aCl;_F|)NhSon*rGA@mgL*;8K<7@O6$y{eITy8O~AwS7@9?dvY(le1WWkcq-8pgS4;_%TQ^`y{d3o&ulRvXJ@g<bRX)Q45M35h;yo`iLciJ$mJLnQkGXz%wei3CCpPFGPEfg8c_JXS_cDFaD5mjP<m1-pT$K1Ga>phQtKGD@QE;|=c0DU9`)kS;q^BK<kGoL<&Ac#Dr&8kh(@;p3aca1BL}?M4DbHe(^p6MWksuz~xe|Xy#-Y5*6&_YT-+g|<_Jkvx_CzDP=rHe(;$;_|{V&i+A+1LiGy_HRhlQl+7cS%OP+)R*Bs^RV00a3QSU>s-G+WH29Eg9nWB0eZ1&bd3hDNOL<t@x;g=^W#^_&>&VCU-1eD_v;CZOGo3xPl~YwyryzO-)ye9&PW_e$xJnw-@yi0x=E@T0-8m1Z;?ZaLdNo^b3*lw0b1)h^5RFqN_5r`!*<>2M~m;Y^Rga#at^<}?(JS4a7UU@F{}X85-PKdC-SPKT~_Dpu|RAy=+s45q6J9WP*J5_ssD_=`r|(+{-)nH&zE_4FUvjruFFQ;fK0Kt))9=8R_pbc_};K}=&Zk11naWUeC}sBxf!_v#6P6nxvwJZ*Ntb_~*Pi+Qg^%zxdD2eI4*o<&0Vu5B5ssLMnOn$DZ?K)+x`)4*plobd<+xpOLwGBfB|&t~D$7cidD9KT}D$#)EGhUr8#^$@O2c+yLeW&D}YXgpaxa0=L*I4hK^!mKvxW>NMJV67y-ya>U*`Gcsp3-J33cR22kG(#l1T%ZW}xX3UofIs{mOJXvBrRVOa2D%EW=cqW^8{HlP8zSM)zjU-&8G7VYSG{1OlC=Qr7n%j(f~clcAfIOzi&DM9S)9?$%T+a&7f;Me|FO~Lg*J%CTs+j>A5UrisA{>NT%jz!w$DU0sncfw;m_>;>b?gLAZO_?Ih}(2He0#zxoV69D&;^pfIW*QliX%vUig-x?Cv<(;d2x*<L^T8%qk}nkQ%vK@<_k*y*`=ealD?z*Cee`aJQwsAT4luv^2+q{SV_+<Fxi<s+T;X2!?=6rx<6LV4^9BdZ>6Teh_KFYGfHt!bf#9xceR+<iJK}bo?+YshHf9WtV880aj!2Zjh?6%d=eh%l~&NbZCTmW1n&wz>&V+n4*bT*dU%~jZSH_-1b4Vh)9<I8)N7Pfzs$bx@NPjVWp<<1+K}g>8Eac!lz~BrnPVvC9rY4qNN{YHgIw0p%G`P17&l5p~gAXZTm1Sv%@xev+qfgy6uvw!YX-~SeLFaPfpLNf@8j03dC+m(;&7nh!5%K1BW)xbomB!O4E=wa95`aR$xXnaUBX(7@(nT)hi_J?(twKyArWx1ObPBo-_Gxz3%UEu4Kyz>mBt}mE#G9nQb6_P2s$BKd{=I;X^-8*M;91AP&&FEd)EAx>YGxPxIY5m>cSv8ZlW_oEAOH1waM5eH#Y`sc-eAjCsB!M&`8NBizmr-`NQ@zN_tD=GTK>Q?Db9C4u_N#UbP*8z#Hx<lP=VN-c)o#gh&08Sv39(7S9`VJnxqplxeXoPpguFg(1-G#B8HHil^wvA0H)&Tg9Vu|VI5xEL-UF(RIx4nrAFNblqFgTY_=K}&~%(WSMeN;lOIx>1?!$!yo$i<(E?1_+pBy*^m--L9M^AMb)L^lpeP$?ZIs=NREuv+WWL{N&*4)<wv0N1~miAGIO{Qlv8!)jvhLRInD^O9j=`Xmi|DSq<w+@1qSQ#}|}Ovs0|d^&MbIFeTofwu#ztpQM*GH|RF@`02Iwn)+#Z!-G0QOhL8#oT`;*QS(FNVT<#c?2->vfzS&Fd3cPik~c`+AP+Er`(#^`Hw<G08*<<Y%T`GNUW=Orqgxu2PR#&c(DiD0F5e;^BD#_@?47<hT<2<Au2#mCslCICTL9Gf5Eo!3A%#q}M^0ClWf2k9XwDrfh9;U5SWChZNG|A5AaRsY3Yf480%Sp)t?}?fHF@HU7yO>CpTXIoGdZW43PaV<B!kc`pCs&XSffecDJ^-o5A_2^?6c!3jCS%z)A`+COO$#c;mdC<5fqLHpGn{cgJhoB;vT)g_74O=oJ8h%wKK-#Dt7T)z+@_2P^8JF*}GF{5k4S4Ndlj`MqZ?%BJ&?=i8j;e(KS1bb#{sde@9f!s$C}%N43Nn?btjyquUtI^J8B^USSEJ-W@IBYb6qQxhTVy>CeK^1P37Lt|X)A0^$F+)#~y{jNWn!9m{Yf)^@cMnF&D|G;E`bepG!Wh?<<dOv-qgxDi%vgjlF017bikm62Eh&r(!lMD|gy)z0>)k|?EGB@saalFI<R1#NBYo>X%#t8Zflb>A}?{*@Yd@Q=D2kYqe~z|njLI8|(#(*`{VWd=H>$E1#FtLouwBw|!EEaPEkDh-2`Q6tA>GPl-D{u;5{cPSz#*9q&c*GE141W$&m#k>-*HT!`99dq@E%&homv(yu(R+0-tW^qV)W#1>fN+ev&&9-n4X)b~7g}ehMA>xvsAXEp@s3I!Fuor4Ms0tPN{eYoQ7Tv6clhjb9OT?iyK)mE2rdBJu{IGyC;I&(50+;q~bhvHkC!56yRZ;_{6T3P1%<quX=uD}VYpa@fkaqIZGzajIVkf9^=f=*ag~AJeZ)Ol%Q_n~uCV<4v&`)2r$hWC(v1W`UU<gb6U~I%mXF4l~m`Wq;k+YbDiUVRlQt^K0?dG|a0MoVsx$U2Yg}60dZwJXNH2m55?@7A~lqWR(f`IQ2CprS=zKs=1j+0xgOhUXI86H>SSdpP4<J4^CjCa_JoW)Y7-gRZJYe=E>Jn3cxq8F<_+@=)irMTsWFjQ+`vagJ%7vjSqvLJt#+GY~Ou(Wd$y{9k%8E`#yNkwx(QjtKpS9%3Kx0Q)<tfAOK4&=SED~V1jYHyF)1O(nD8AN!Kq!AgZ(F^6ShDP2$E!&N%hMJ|&H0`tojU!m_M%SrDUOx&p!2p^)DnYtdtJOD;gtb#`Ds0r88sR*h;`VcAVY5PV-5`^WNHr4F4fb0!X41_F&>>Jjtx)acf<qk5HNiqV%CUPWNQvo;J>gFDV$5>14W>TKq>>i%N~;=4H6xcBAZz<!kJ?i@Yt6sWG1uGuCk@UKfMk>8<r%pQ>n<bKYqE2&LT0Fw2g1?X+>;jUou!^~M<;5w=9dy_^~|@;NWe%7Rta4>_E$CoXPcpp>tm9XrU0WsxGOy~S}vK~5LMAxUXte7jZ7DamoRF`nyqMk0Cj+C>W&R8loJY(+P8)4<)vZ;b+<JT-sHsuLQ5Wq!(^4r_0k2waI0W$+%OTxa7H~5_k7pYlnvMLW+rB29|`-An4LE+P4xqhQ5Z;^u2i6hjul)+bF4NawBhs$i)^z&RJEOhWW0Kleo06(dvLdhTqVUK2k!%rn|nlbU{GNH)O;^cM0bZuOCA<vK{4sjlDGfy_V?$lQNts`NpIsb33+1Un%BUdWq-}=6V{)odjjYt>Gtcs_<ks{`kq8q3s(v4>{@cSKZNLS_M{1n<A~-uP$3fHe?s4hvfMI?a-?2;vyW6kpcSyT05RI%a&2d$m7<%we=SbdtUFcq`PWBzOBTy8HmOlW5&x)xbs%j!0;eJww@ZUnZcoq!)yx>P1DwzVc*E^U#ZU9Z=4&{aG+w=pnx6XEIpfyFsXt@Wlp{1~r`8=%4U*~&MFAOYMw+7M8@M+6b3`N(RBT1azcz;Eq#&^rbX#C?8dw$=Z|<coIj*~=;Ph~aQbp*BT89E=2%Rhk+m$q+dsRhzhJCVT&_DoG0Xj_l&ilDCe69N_&?EnH>hCIdlohs4gwmy2)J0{qi4MCdJnw*?k<Ck`V+Hycg4D-mLEYY!U#_Wr4fIO_8t0K^{)&>q#jBnClw`0b#ceoXv9;5ck4DV9dCOlSpOR0JiOd>p>M|VlpFk>&Uy%}}BvBBl#wss}UHsr}M3|yY`$KKNXCIdYBx8y?Nt*!ISEt0_VHD*W7p*-JSy0;mr@EDzfF;GYQWCGENnEBy83@9;ofl~QiGDGc_k<f(7-j*1r@;DXb%ZAik#q)XWF=?9+ahpr0<;xy%^Fsl!g_fh4G_c(a2zyhAAwc((KIzxEaML!-Y|R@*^>|EL#rpj8<h+j70mi6NJ3jg!SHW4L_6tKXo4oOsrJue?zZE!GW&Y?Q{&Thw&gybSQLjeN>wWrSxFT^`_Zi6Ky*p0R!06L4<6mK(Feq><I#ir?$HKk-W7~Ne5Ap$TgAS|y}q0!lp611(RwN`Mnh9`6e)UR+wPjgShVDwvrx{YTk!sd9I8(<t#x6c!-gm@@1Us8QAESM>8xtd?*#|>cZc(I*T|=XqX!ZH?sRPa$xNtCUCkeje*l^8reu`1k2Au?skK66DYRBjt7+j*<0!|@=L81pkOAgvHU@wQ_gMAXnL-<?rG4Jp4O|Zo0g}%XkIn=q+COK6-*UC`EDDmE(*!VM?2K1epQ{cOYb*e;{e^3oH$iuFF@USFe_D<|pmf5Mir5Hc0Z4LY4<XHjP1xCMuy<0BO_2YSvDXku>oyrHoIq&hllc|~F#NwUR}PPZ)^6!k0EdkBf<sUX-lM1zvYkHxq^g{MiN^dX&6|O<^*8tQl7{3!KPszB=D`#(T@;i-@Bg}|j15`?ga*CiyF=1N#uHc(NK!RMD*B^Hed9+&dyF_!9?^g)>SDC<fIlbt75ux()P&{qxk;!OKMYR+N_x-~GXRsC1N=1rpbzu{02EcBkbG5jm;rSH3<4lbMGS>@6H#rkO-V^fZpogMydQw7iXw&wJ^?xbF#(Rn@-P+wCKjeC37`>DSwb!%0@zv}3zK0Hu{;dPg$xHBq>KpCBRgk1vfNgDIw%efD1@ni4Hbn#Y4EsM@j{K=8uJ!vZG19lU^Z(%A-2`J8x0ON14uaDXn06aGA7CgXQNP^l610aKFo7Y#@AjDuD1_}%u~gMJYS)lP^orIzuq&N+^(UJ$(h$w{wkF})MgY{$@Y?1O--6yO?@UNg^_r#H{z(TadPxAh4fnw8b&@`d?!RkF-1>G!fa~0@wc-T+VxCD4YkynTKyz-B}vbpoBI$eB(W-8d0i-IFTWrzNdT?2m>FHl=oXkojw=KM!%i~qY-s4p4Df_7tg4Tc18hTQeP)iNyyHaatEL#9GMbxNfgEx+QRHNkM^PeDQ<EA#?^@<D(nZ*YBA@Kk+HV;u+qQH+Y?msf_a2oUGM{?&dJQ7_VmMoRUFrQdspsmoYkT^PZC!CG<>>&S1072VW7zjNPIBp|v$+;Xud=#wDbXk(o}1;fAB*I>%b}fle|!HJZS*!wH2gcn>bx$%{K{*zA%THRH%vR<6BT6vb(TVEqaKq|ezvD;XL9?VJYPOi(61fhE%v(n(H%|h!0_dOW`nul(gsZuO&Ay3wf$@?5Yu9Zf$4*py8V0Y+3~Tk^Tqo@96&8eJvsZTVvOEcRVz(QUS4JhrQOAS&4i*zl3IF=D#q$jR?@^2M738{tMqkMa;USLX{6LLr$XN(*3y6U(rdRTyIiC=m$rXONRcz-QX|o&4TF)fVZ(+E%!m(?r4oUBe1Lp7NPxKl+4f<5bWob6(cpl9e0*RmkPi?Zt1sXMixd+xMNwKonhY~<VQ5dUno1^JwqhI?W^<ju&Zdiu$h*$eo4tINI=^zZP3khd7^pS#*iSJX&jxW~;c;^6s4#kq;Y;jUiej5P>1KaIRHLLxr>-W&SdAwn>@W}~9p>RQ+%S+P({Y?85j`5_p+RxPg{yfGWHFG19?i+gKFBc3OiCvAi?q<x;Z*uCoo9mB+Fbwb?Y`!=xY!7}roaETGh=Ri(LqMUVGU}XG)pf{v8UaVEWXX=2|+w*Oe}=3lMfQmBu%=_oFPL}o9EsvTVrM7zq@myV|TOXC0nO?U#DuxV)}f&470fz3S)-E`|jgw?NAA12;r9)4JKpgm{`b<I;!50<>Ic>xip>L#bj?krBDo)JCn>``pmw}cHazRGOwD=_YEmXKqsRfK8T2@z&Rr0#mMt4Mx(M^q*y_D3RGxLpcr8^2m~-Og0iB8ippbvWaL8z=JH5@Mm&r#8<po_Ml=vGU@p%FMuq1_Mk*{13o@9ikX$(A;{hqaXF&u83?#<%>1Y69!GVwt4(fq{JYBg^_0ltHw~3;nX`%KDB}<Jq9bB2c5ar)e!}Usdm9V{EY)>;YJ8`{rwQj7bhFnU|g^(qC=clrEAD%+Hed}OH+^jk!l)i|3jJUa(&EdxJHk1E$cd3arW)f@|6PfKq+~mZpCdMer+{+j`IPp>r{mmH00ZXivaVRJ(JTU8Nx6@%|FaQ!1GarMQ$n!|Znw_P$%#8KBhY72hLCILFMcdjrg;g^xwPCs#sXG_1xe*K~&9~jR+8;k>^Y4iKQaklIyAcLpldGF`7V@pLn2g}CF|7!P)4~YMS`Ic?cT`axj&H1VR$DqN5_BXJaR3kw4NAn(a6B55&$Ui_0FHY$BR_!qSt_48AH_sKpn-T?>)A3#v+UY`)z+r-!D@1@zPOi>Yat2&%;yNfom=;c)fdd}kpkOn6WqTrfn}hFCF`+jSqks0-0&!Ssiqv>3KNCHWXg_)n2-~jG+U2}I-&ULOn2Te?#}R};55P(7-1lo#)uI`97xIZ|118?$nkDGfd6ckoz@cgnPN?HYAqUsS?-XphPpQw>N<Ts*|xvxzqq0lb|N;gtsj09uG4f2%0qj^QY$v>%}*6a%;YMyM-7_p*;T((^|9sBR&i+uXE*TtTTTF9id^`t489^^w|}t=RYyxvo&7h!o5kTB!Y`sLlKNE5kH=V|+k&rKf$66{f-jJTl$D!TNRA@M(t^`grSvJ_a>8b8t-aQ%o_qwKL0DlD81IhkkT?>jItMN~gU<1mzwV+FH;KFX%)l6dEP6;DS+&>PKelsG*-P~~d`CHb=Jg7;g`2C!Nb4dkCjYXm%f&Kf0y{o~AX?G(f5CB>b4t}VrV^QTm9#(}F0x1ndh#o>KML%<&{T02><Uo(h2Y=pirp3*{<vwqX_7dzfV+{xkYH>Tv0<Pbb4fJ(eX`!$t&}$F3oe5pBJ~q@AtSRq{Bxl*VLoRZh#rhOTQ7L@0UWm4#g_8d4glcAzX;p+qq@Am&E-Y6b*_?fYK8Ed&HH{@?~NFO`;-OM`W7IS1|H{$I#rfJsIwC{`~r?$FmDV{`f=rj&mtm>LHE@WSiIREXUtaL@YB1?4uR?!tqDq<^6~Bo-n5Jxxy{(?k4}4UwWdLia@A4MW}`KmdcJYP>XnX7bGB1HJ4y5*VWsJjQKo=~*3|QVM`Lg=*4hpYmTuzcuQMG%N7>iW{DmKQ37a?V4RJGF=ioZiUZwN)EHwzama<~+`l_Z$EXc3Ot!h3Ua}fP+bP(Ahpzw9YR0khzXRo>^UD6>XCc$4@tSn0CR9&D)qtD^p%au9$WB|XhlPAP~ADMdug`}fKD@O=1kyECPbNGtAuM$0<)jq=>AR62%-0nnXGY}MFvPjQBP{fMv#mL1Y=T2l-c!P7g8gf#ufDxbpmRi*W^smP#v!Hf=sy%uXB8s*9NFh>mM~d!hO$frlus+nJP|BxPs3zhnoU~`+wjch;{ra;O*D%iZsCOk68*IIS55r!^*_6d=WB=$fhImjoLM*np6ufc-d@%2*&L1X5+Pi=+8dD)*fxSB6_bq)a?nb{+`{2Q8C@$h3V>Ut{(aKzQ{#P{VKh|SO19N8q7cBA=$laJi6>E5LP*CYSJ(938GM(E-F++kbU`UsU44MA|N6_j6XnwPYe$n2uj=U4Otp!bBT(c?F9HQ$~8C5s%dhloAODt;J|AoW$sRAJw4hxg0KXvoVcqJ^#A=_*9b<yg#wF`UgE0Fjo6-XUkP?-mX4(Y{K$g>;`l8g$W3_It;S)~RzkTE#Etq;VuzHKDrN#BU$jLE<{2o9RxT3@>>5QqNXc=HLn!176Rt;JJ`hvMem0IFQhm_;Xg177I&;Wv6X{%~+Ja5(n%n5mY#Ox>T0LSc7QZH3`R{ZYN4G=}A0fv|?07$*xD>v~<*@IPU<T}dzi;uhN1CNl2}l{0?+iL_s5$r=uz+GVIAFR_HR(uLk7Hs@Qmah#FpBfLpCb9BOp7uUM;WW{xvQDbQ*tF5(X0tp<L|LW#bB-so8nTl87`=Ob~>sowjX0;J6M@(=RZ6SMJY*|{6B_Yz5;rc!rmi5juR0u@mATc}t<zu-n8PV2$9CFN$<L<v66XR2abuEog8aw6v0^W-zf;qDnCsI|uINJ=jhB=T67)@z%;cIwSVrBG}k|E7x8>Zv^YJD+BYmc1SMq1~K2HToN#X3k(n3qAg!+f?a;CF`;gN`i{b4e-{&ah+bdu9qkZt~)5#X-Lvrw>+cYO!`Kek<%0Q%oS~b;vK%SPXR|Sf&NyYNTs)bm0v6f@Gip<McGbqYFY>ZWBXw2MSX38}?_EmyE{Z2D@OzO8xn2c?LAZUdA@AW^ESK3V98hWt6d1-+TU4Dqs5qkEc5vwfua(DcNd)C@baQH)41MT_S#;v|&w4%O>;n%ip5ND_2UxEsUCpD0l2I@X(s*ToJ*-Z_fXa`XpX)nfEnoJ-Ld-Itfxj6)X)3lcBPZqS34jf}3VMo*$^o28}x|y{0R%)AO4%LjL_;q3I<?#(5pO4=dQm9umf3Y3^Sod$%8)k|M@&ICGF*vXT3cPyskA{UNjXFYsipY1`*Yt`TxuUoM+!X6PieC3mii3Tkdg&9Vxa-^4O142s05zUSUS+0|g*Wp!rf_@~3pFkNeY*~;s`Et*#o5djoTDnib}UG^E{zOTF`(#SVZ+mtS%h~3zb+$HAZc&Z7k)8t?%l3c@^3<^xk95s=TfM*`^n$_!z5qZ;-%&ClEZ56D|gz_>esjio+%Iu<3*weQ8Oax0HK}w9odFXY!_2Cn2Y4v2zkR<<zxXTu7OtG?Fgp`J?Z1}kosEY)V8VdV1bD<2}XXYq978FRS4nH(wHdo1N2GdKgtDPP>`X^9<<+#~i<NdiY2x6%_+^b)C>$kWZ%3dE+6tdrj63*|Y3sscxP_6JNBM)hl%?Jph^m#u(C`w%kT1NcS6n(wT%KsB~UD|@aGx*f7(&N93k9=S{@wpZdG7N-sn+WjiX5EKn1kuP27En#ie<3~ArD!$gQ70T0`{~vK6mK7IXvQ$_|1iZx?S?tG^v#|N0Q(Dl9w%_kT<%O_{t8uqW*hQ}KqlN9l{0_!avetj*c7&vtEQ%uYmt$XRYsxq1k>8iUu)M}AkF<!>oId)nr$rwoi=eg=sP5>Bs6GivHiNbQ>cNx$=c_YlWqYx!UrpWfg?mf`12!ZBRkF0k}z?ME{HHvX0us8dsR4)Dj^~upc)a`@Je!hg+j|?4k2Lv26kMs&rs)_1j7~{T6TDVj;S8##3V$PDX6Sa6x5_c&Uy(6T^J6L$ocUuCL7k^0#;zHNCB$ce3_pBBZ>_5w7n8Fw4QH}%?X;GFn2NKm5N+pKvS2T?;%x<{0)7NM!<HX=m4R1zIGW1s8Fl^8~ZyaC&5(U-?pxGq$aOu3YE1m&_9q3r!QtJGP`Z)f2&84Z8DlD7tkVi6Qq}ZkAxIxGF0mpxd68%-Ro>W$l5ml3_!SZ1l#rt7_=<7E&i=6&c7sN>-S1ke+dhPq4e-V=Mc^UBk5yYm!n{5onUO;nB)wQZeIdWTO6p$%nvqb&$x&eJ305XJ+?u(2ro&0;`)Hw*{XSK@v7v40ZL8X?{*WJGmO6-?#rVUaud1p$<6xnQUvzLM5H~0>6G@df-qfr-5E0c4u+SC1yufY<an_a5-cC*|8-Xk;~l9<^75iH|1<_zKlrF%@kB;Y`@a&YsGl$Gy5DVZ!2UcImDlNM6Jrw-=bp>446mS}+18)GcuVyR8JO8H&Z1n-${|gB;oV^nzH1_I&8bXK0#krtc_Y9^!GU@(Afy3X`@+pB@CX@#i#qs7KEvp1aTM@rzdQfjV!uVkEFf4T0gC9JmaP(LnPU9MRT23YpE$Egvv<VQ$fqLM`lmm=a#lpXiBNh38Z2~HSR-}$5SyI-<;w3IEv-G=4u?xmKSQrm@QhiqQygwRN`9A$T%<^1)+y?Xb_8e{{I^0K_F4u5<y*G5FcYv|)+zL$UuM2&AwuU538kK{r_G_^0=jqF(DUk|&--h8$t(yqsc%$=4R_L&h_J{yWa9KaBPc(4WE^ip_^@_+tJS{DmOw%Bb^@dRwm=dnaktNR)XR!oK+w>de7|ixU0i<`h2D9*cO|LByp&Nu^KtR9@?8qNSDxQTN!tQ#zvN~V{TQRcRfzM5pu^Aknnj9RXQJXqU8Ebm3{Qds)Li332!5G3a$)M!YoZEo`6D&B{YYV>T(b*1#0VagfU-3VOc9r*8ipPg5yZV&Rn~IzbjS=nS?xyvOrXfyWC$=)`JY_<I{JIEoY`mU)LCL>p~<L7OF2#Kkbe8&v<oTP7I?Bh++WrJvNSyEn{C-{xk`AD{kAQCNb%%ni~;Cv?@4^YgU8@LQWUo-eoKogY8B#7J2J4ppHc#svvyl`o3f6NZm>gV8E$;s63n=B!+C@#LfA);OjoX0sC2}VZZuNNKJMc#drhcFY;m4J{2N|Cld8D^a)DjwW(5AACZsCdbXX;-YjdFwE~DWQBIkOMnI|WPjCG@P2YG3P?S}irUk^iHZ>hJs4IJqR+z8>-afFAcoVfAGG`!L1*25EVS;k`$vg@<>zv2-ZZS(MACJi0!2R4By77Pn))TxkqT`|T%o;=9KthMCj&N%KeI=|AWq)lz^*~Ik8yP~fASPX%>H^TU+k|`iIP&L<h0*-`b6_3m(x&?ha76=Lwp3ZdV53y<6o0)2Y$w)ZBllpvy0R&da3^@fUp#(L!W&K*rnFWG+9~K#tB?N<j-5P`0KhOqP)+OP-H}E%y3vz6L-0a|9DW;t9a2G0k=oL)1V&4!b0vUS(PAszd+j7&WnONSobvJ*bdddWjZVo8_AUkR(E|>b^cpBWYifF(<wgcUfFvvp$b&xlh2{4YW-%Ktwx5p<9dQP_Bm(g_<;#Coe4DRLwVU$$L{`6^>J#O%y>?yCDp1IL3XlSd42GzM~%2ZFe=CsChK{6L?ytihIS1Vch7OZsxx{or8$DEfqD(p2yJThD>=bmNmwH(3k=l!PgIr?^1cLUbnmY(e)i%RaM+i&XO{aL{H?#QQQ5nhBDSC7{B)yz+p1c-{80{*7GGegFXzjE~M-j@^heXCF`yY`2fnzJSkefM9%nZu+AjAteKKUB;|Av&vPlxS!o1J?;Ifg-=`dN)Ps`v@qZv>R;lVZ(9QG*5TkDsEm&@R;pjJzko@sHI1n)ow&@F_=rQ&$$!?{PHjuMk<Kah@E({u6s7)Jy9;*;cjM0&eeE+<2n*UaXp>$yN?kRVee!ynla3n%HKW~Eg^b<hZ-gCgso7X1~LJX5fExF)yZRz5mxI=Uw?2rGV$FxTi}1HZuKj`o8`gA1CqWZqyaU%XE+0H7~RX(!M@_(YDh6dA^GTdM?9LV#4`5EMjncufd9@UChqGu@@c>ajUAO45FEVGCK^r3HxUlOi{O8kir?QwIU^Wdacf(d%|VLRX*p6wUUq?7rd6VVsF?QiwNTVtLJC?m+yz2vVfeYW3Zf-o*L$#s;022PQpf|mo@+$LB0|pIX=nra5LFjk!Pv?zwlRX;A|rlrc<wmH06feJ>GIe8@>SR=XVUwe5zA}o<APXSWy|K4si}&8MeC!(?OGx(aJHAI{-rlDd28MQ{k)#%^2u6+aupl5#5bq4xJ!{jRS?`g8#3pM5|1og1^WoGqj|j>0Ei9k|0<^_d1+hCa^?q84%i;;54n8A_={@qAC~q`lKT@vW3qozt5-a)M=!&Ul<vA?F&g0!R=PRL?nF)0^?|eANwQA{SR3)A?wsqJV^|)vf&Sq<^n=5ctR=qvx4?xxG{-+nIhijv@3a-!EW40T+0+|MLlw6ZLuqU8o&2mXHI-Q%EVc(1SV?1?1u2bgFjowvRFm8-^0()bv&5IV^V-F11EM6r&QKuCu6oW@2$)*R769892jXl+&tY}qC9dnB@TklwdUecFsqUMOE+8;;HX|8d`;92T35OF!g!8uCb#N?QW2|5RCTHU*oopMfYrm^N4l+UXT}70jd}>;*a;Ox*Ob7<F!DQy{E@DGTXm8b)Ceu#kdgkWWx-xhD<Qs0r6$t){QvyB{pCN60A)^DrK27x}CxBzIN7Mw7*x{c~dcQ4&6L{UUvMdo-J^v?#DF?6kr=?{pw-(CzYCBmIqUJYuj$}1pjK&W}Z1FWQDLZKI`6y4?z&#`IEF5P{P@^eAoEd~>GbK?zE^%3l%64$#=}wUjWi4LQ7So7Vauw$uG;zpmZpXWwZ_^S^9hc!&w^GrY{z=OB-^-^Xm5ESX0f2RYW-1$zH|3j{_iQ`MJI$+Iz%qlY$K-8CJ^vi8K64jqtfaawMrORVyrr106nI2V<G1$by=8QsrkfjhmsNN#BtSlRm1ik2qF;lUVm2r26yu>^TEKzdfb`}5*$#LEB+#Y*(OQ7iklTs@68R&-F+<X<KilcOKEP!lX~GG{o>F7DOGkX9*Be$htSEWZZYEs`nAYLTHuh-hVHue&YYEw!u;SCdLXQSRaS|G`IywX;JdTPn@P+VRSO0MdyAT+yipw*mNMsAFZJ>R0#Xj#vr7`A3K_s3eixIk#LCBh^#PP}DsflWvbZv#OPG+nqj$}ap6JKMI;mDz*8mc#pqj;GyF<9`)IYVDO(qn9JMH{oP9e~xgz(9;MiiWJ3t2K5a_!B7?#ntixIMxff5KbvA<`=QmD4<bLI;g!tMK6RRRYunV9(}o~+Eyk%V0Dqw`{Yncg7}=`#FTzF|B4J0ItK^T#Nh(`s88DosYoU*PL;q%iq^?=*)AI>LOWM-3q1fC|B^G^6gICE$^u_l$Rws+lC;iHN4yFfXi`Q{44JZLL@}*RsZ)LleRCQNxU}6_u^~9RU%WlVC4CDRe%q0>v0IJQL`d#%57;mHpPMVGR90S6Y)92(2?ImbP@Qz?HP!+pgWT7c;#};W&_y2p1AcwU8nZq7Ep*`$E)#@NFp!Cx;s1P=FEx|BfgvF9ae)A@ym$c~(O-5FDvV)(?IrsmECMPElqt^LFTb{EP_Cf&wXxwgxO-uZ0yJQG6r4S<E|@7n@XM(HASvMb(I*|4D@_Ff(1umzZBh=Gq>qbLo#^N|OrK9F;`#OwbaWi3D9gosOJefNy2uR``YNr3x7OyLxN!_TG25LQ8D4P+lgu={2F<8=nJz1@>~~_P@5E#iVtO<ojZlf8X=Dmll{jMYlNX?AWs${bqv-nweC~pNRV`7o`skk~WTOlj+yUyKydpeQ(yD;bgnFHSs6;JXVh?-1o;M>wm?0qHBvlSI5YKQdxWWjd;lU6qSGv0~j9kyu;E-2<@}R^GidqplkKSHT4*-X>8cW<{%{jVx9DyOXYU^ufE^EZ#Ikt!1IjGO`K7gX{Ln#3XpEth9m68*5H*{S@hbn!<Fx9eEZwa28|DM~Mn<xAzUv<EUN`L0hcLt$EwE6jEpO#*&M!p^Bii6my4i(}NDfHE{f~2u&^Pz&t(VP@3`6AI|=@H3G5TKP@4eQwb&1{@iF6d?%_l1>z+|G150gFl@9HpkG&16t`nvd)o;m=F*`;_2v)cUK#O4};SMaGfCOZzqmFx4khB1gG1i}}<rlcLH~lrmeU_yk))sRJl64q$w(*&yI>t??7q=56Uf3S^M50jx)n${oN8VMtFU!1?%r<1~-bEWaiM=`3FxaE;+n#W3>Lc7*164Q1I{g1s{DVP)CyRo2Y_4>SX{Db%?|W#bKs0+A%IatH^sJwKqlsz4I{2~0E%f8MggxSxrvgMg(ok`^^@GRiM_7^(%HF;hJ#TPdbr9yy?0#-(vv<QJiUzHvJX6eQ`OTK<4B{5~Gt7;1}_#z`QLnYO#X*=Xow-k?;3_(J2w&eTtJSEgx7$f!HtV8J})EE+C1+7>i+1h!=R2CyGN&xyDd_KMhgNWJl+^vNZ!x;wD3&no6A;HP->H0&&WR%-*^lgdvs!>Yq**7|Og)@olEW~x=!T<sr#Sr{`;f2V@pJUs6doYrL+-jh1uh<sWfbNa1(R@6F%E{8mW8@f;?R(^s}5bKy>9o#*PP*K59-2Hd0UFxeBJ#Mx-7zwCcZd4Ddq(n^ZA3DvQ0#4X)ucDiy1J|4UcEE(wz?=4}MS>d(EVwGnxWZ_Epn3PHgaZ8AJQPzfqQse6s&vD9hh!^ROP?08XRbZ!+n8r$&i@!dTCIJ^sKdEyp(POBjhsYa1)z#5T4iVaA#B~jM8|4yR^4D`9t)T5s@$d~Cu<<VdYxMn<g6`P-kgxfNJ2DYFk!R^*mCs(I~(LO$6c87XrC&XERlHg>j>3j#i2{MppU`EySGON0d>A6OJOCK_Pf9Wxl2n!U3yHnF#J~nn|8T{y&ac6LRDpnf~0jqx~j&64*x?HVHd6JX;Y|mLM`j6P+rapA6E^NJ>9n|%;vGfNzbM2otaZtg6cms;P%i|3yfL(sb+h#CRiSasctXk8&K_i0DqYaVs%BdsxmetP7xO4PKtL&SRl!IwH&~TdIrH*3Dx#<YQ?5Is9+!vTCxg#kkufw8(e;T#_E*FXLjyG%F7+v6>rB=XHYzb{6^dv-n}J{#2k@u4hA11XPgT~;K*^P&&8}od>u32!qtad?-hX0mqdU{5lE=MU?-w8Cf4jkvTw*kE|7?gHpz@!K|3Y|-K(gG_dTW}q6kr{3I#d$`Kn|(M7|*Ta=-<j97bm*Ey6xHvV9%kl>N6u4S^a(azFz%*|&I1h177J>AC|%;%d}#(t!o?aq*3iLyh1#0OuuV+p5N0xrBfx@Gj09dcpI7$#%e7Clw0P8aZWT_vA#CssO`*3xD>O5y+Wz)c&yJ#Tlc}IHSf{@O2N$ppkjYO(-sY2Ll?F>X9Lswd70)iknc<fp70ZfFalMq{ks{lETT(WI;qyb;7{Shc667&*XAej<RBy5NLw^#Pf&Mywfb#OA!*hCWzGz%KQwW8!uzxE<ucVi)+hPvpE-OneP*1`qQncHqw9z=1;1QV{=Ewjjt8F)K@wkqEa-dhbYJJ`Y%=(lm`H(%9`c%R%dV<PL};qZ0$^%ed9rP^O}ytimZ0&HyKe!A<0k0!760MZDY*n$^nD2!~8q+nDs@A6(Z^#cYi~gw{SE*9Lw8LW59*^U+NcdWx${&jrj$qrig@C2&R?aDOyA$Q|52On9BqOoQj$hgiD(cf+GR~UPkf@G=enAR>S&%7dsbf21r?uB<K1H(>NTo*F}d=#v(_{7C1qOx+Bknjx?4W>9sLdT;Qz~r)W*Ic7d&JHz0AoDOVj<fz3vkx!=_1TfK4HVE{w5JLV0d?o&!Q7y#_likfzX&{xY)0tccSB|!tbSG(%^Tur1Mtf2WEd{5_WNOfk;#Vh-v;+dJR!<>X!_Ak5k5-Y&AeZS)?A}*n^Kygxpcx5+VHH8o9ZjVvr^?XQqB;T4BSpX{+)i;vemy<*$B^jM$fQFyN_-o^nppA@#Oai;cP+hG=4LrWKD7R-8_{#oWW*Dw8v@BW$&;k{mYyrUFL4)_wVFH3Xlr=+uJ4~v}d44<Gh;N4)*f=vrU$A0{yvZ2)hTd!{o7jflrPTuJA<kjrkA(vjn-CF{*1}u+5CIJ&;nwKnW*odgY6wrpQ!$FkXC@RN=y+gU;r{g({&a*J;K5MhvHw-`#$riJ#e<7E;7RRwA*R?@w7S8`M;7dQ9iq=i=4m$DHS<%>J%f4hc9}y)4Lf8Em53$T$<^e%aup%Krr4t|`)}mxM62OfpaCKr^(>*TssnDyKO3VzWD$n#xZEi#ATPqiUq%*jD@9kHNPJ{8ep)-Ls2h<$cM9~y!c>y<SmiERqr2vyudjEYBvLR|g)X@2oGX>lteI5DL*d6qWOd9rr8z8Au&*N9<5>MpcaI6$L|yw_VB6}XkeHuDXbs0Vs3CQcPv`}{JMfE&Gb@P7_qYNEMq%%=?X?MafXA#8%ap6$`%i$?nK+g7b!x~Oza{97Fv5v3fr&?$sA;Ra4NfqvzB(*{A8l5aHO?mOpIwF-EA>@~TJ}1+1)lbmseBm9(F7`qO2q0SYnq0NtWv+btj{@iQjcw3bFErSKdg*RB-IiSga-`1hW@iz`DeHn!mhmzFqL!!27(r5MDz~%5IWg40_%@QAMaWW<O{YKxevPfn6#QDOt&o4zN6RTs+1Al2#P<KL3oKf*-N^`WZt8P6nwWVvF@HLH5rPJw8m4%zFEf?Yn8jUOX>uo(vF4u^2z<K{Lk?=b-bAsoxbC5Qnj`ohlk;$ur#ln8aa>HTO<Sg14;<kvdG~v&IZ;jF&}iWqndNf*7^>XN*cGWf86fZ7c!2n<+?3yf>J>J0E=xD3pL{rSOYPaw(^Y{=BAHP%MD&qQ46`-CQ&nmRVK15UJ4hY20{f#i`D}*IOW!#0cv%7YKLZCYJBp-c8|lMmVl|?trfeeo@)IS6N{lJ=r;l>ZhwAGW_~e1a1m2hoxD5Okmss-pd-N4I#964m1+sCt_fz*in35}#Mc^$_KM*bOxJwP5UM($WM!rz^!|q*g*jv@=X(#uYGZmMPdbD~gN4c2VNz4ArFDHD6x%c}uG!;(RWMLF4(Q5j*MEL}uFzFL7Z|f?6@fn=7_bsfoaWF}{Lp3=b+qJxj94)*H77&(w;hd$x`O)t67fHJ+1&p;<Fcx^lA4l2*sT~07V|F|Aib&!vVqtRZuHxZg`)H=h~5Q@9<enEhUFSpsLaaP?OWmHP6qYRaP1FVR&0V$M3_dY^@4U01!GCp4E9Jw14dH)IQrD+ERqs58Py0N)IU#!qn{?_jFgQY7$;;;)!$+JB-b<CiYMJW&9a?EJ+g$lHgGeNJb+#pF862&0DX<^*S|CTZ-BpOY*(+{|4M@@QmOq#$BNkT>H{XtIBQVqqg$HAdd8QicLK>`9SWwdy*2ox0UXu#MH1$KrdAq-=xQ`s(kT%&CGT}>#{XuiaxbUyi|nOVT3O^ui#SCOA(wlpd!j~~eX3w=^t2z=9qOAvX3#kPN<}Q`gs-Z5o>6P&Whz}yz_4*E4PgqFM_Z!}6rAlEdl{a%`N9S(Tu_Vb`2)XN;+=2w9H!uVMn!-4&au#pgE3q6c1r10bN;m&=TuDOyXEJDU4IU86OYT#=*J@6?RzC0#K0;e8#6s<FC%ec_C=9)cf+Mt8Id0kkCc0KNYH!wiN<V_DRJ-R@I$iSa4@?g=j>GZy+ylyly3U7`q}orr6lZ^ZaOcnq6R$LtbMoSfM@E?=0&#Z(-N^7(s^+Ue<r4(=E##eBbQ|?A9xe?Y6e^Um&;c&Y9v+Ro{NmX`|9W_B)70MC^Elu;yr*oJjhBAzqLk!)u~jk@X91izDni0P6k8vU9q0As^>E+c)3npaoBh5j_l6w&`tAFFD}hn6PRf4@)|RbQQgbyhp2bTcX)ct?VF`(c<S;+YjEU*Ny=$(6tzJ7l@KyTzURYxioMTfbK5~U0189~#>oxio8rs&bbd??@Wl9Yl2pvCAHsW({%uVV@Gt=J$YgrGZY0GJQ}A~+#Dzuj?fxvHqF7P|a567dbTFT)CZW%-CBY(1<nUgg)pOf2>whD|Xg!_m)baR!$fQx$S1a!H$ITU5&o!l0>$*-1mZ0#<+&4>hYR~A980ZYPsYF*(<GEZ~83g&{D2sVh6~?|%Zp5m9lqZ}<QWmFi4mz#1ZzVLZA~ff-1KO`Bi?<pO7XG~1#_+EhBsD3Xq5RrKpF&OMYC-DAq8O8-BKc2~Voe8ZIe(0^y-5R&pmC-c9$+n*TGi8{XD9mW2I`czHdiOUsAg3^V!E`UFZyB@YXg{PAa(MO^2jo=z1<o6GTL!}?7*<LR4Pe^ldLBzN>@;T%h_mF8dyR-kZYuRvJe0nogjsKsky$4bUJlkaVU%y;q=lSaIfOxi7V%cW=A0~#lXvNfy5s=QHPb-OU?AHCLflx`*(V-Rl>&JBxHNo3SkNt<pLOVJ0l-p!1taJ6K#)|ZGAI%5K!WH1;`I?3%)6r21nY?umgR_PJE$?-IEl}UDdykC-``$z{#gNfnGZ)i*zIA-HOad`y39cLxXEbD&R=K%i?(7fqLApfDj^6X(D%!kU<+$q;FF6Maqbp&owSbCm(g($@Pbmqa+zYmA35E6cptdoc2vRP}qe4UZ<UYB>F&Hp;134JdFTtiUxej1d9cEESiQukn6;0?>4Gw0@T7!*3WdgH7#eOD2-;uQLx3`xbHl=RlX$>_S=b`R~!gPA^GNQQ1<SG=&Hy)g*~3@v#r9j7(NQr@QFZ&j8jZkov2;Mb^<UfUg0;BFS;@Q74Lvf<wn)YQXp+CF(qm|UE#@8nH%jPMs>!-c;Tp~uTFr_N(E_Fbj~<1?nL5PE<_|&{6a2l+VuVhE*U=^3Ne{exk5#l_y%v=^uxr+BETpG)CQhilYI0FHHmEbH^f{4=J&5OAd_<eSc^Y^dq`1u8GxX>1^|O^+veJD*>8_Tq)p|kx_J4z^(G-(?8~pAZj}@SIFt+so&cl(p#YAuPx8?<{G$}LpDcwaOf7^g1uA7#s=3i$Pu)>F796jz7kB>T-^x;YqOL=97KK}`-``)lfr11Ag0nt{ovtBC&Wj)P+Wl_~yPn6e&UY>r`B~dN{+b+Y*Pd5zlI!q$PR6W8MR5B2yFaU&%BJZ0QTpJ)Nz@6lxdi_?>qvAC;=vKTQ42uyAxqdo8gT+TUAjDQC`U;DTisp*ez`Yziqg**U-J5Ngva%nmILsM{hpp<WF>GMX*2^dLtRH7lHD5d>jx<z)rCH3_DJ^k=cBWJ^zT0$!XJE5%I?1Oybb`R#l{5nWo#eyC?{Y|bfi3kBN=qGMcY>^Ee~uXl7|`(l2o0kedI-sjkV{>-vGgn1^g(@cr^0sx?W8`QCw)~xsd;bFAJ10yZX-ehAFUqGVZ_ysWL>@NFL||vrki=-VIi((Or7C6}3cPt*XJwK8)^P>&HibRFR<se%}ZLz3$W=03xxXLJwl<vYZu7sxp?c*ri!RqLpfQbJ}i(F0k<Rf09}lmpPgF8AH1t=rFgVyEnAcj_#(ktIgl_VB4~ceelhc`cKc3WjWhEAf8tO$y{~~^X3XZ8*Rciuq(?7ZoXP}amLq$@tyO(<r1Q?oD$WlArf3qX(0F2rd-Q7So00zlt<ez)OXv1ZMiSbIC^?CPR<-{>k<75(P5l%fY#~HfcV$D06}(SYXjf%3;UJ7n`!@roi&yGdTAW5wzw~0&97Le1_@^vuA)`7$EzyKXslh^g=x$*TR%QVYd_G_A{Y)Jk{+lFa<-#)P>ZiSE9m;TM{aD2a+HmIWqRpdUe0`@u_?J(>Goi#lgTkt2t#|dPXUk0s1#fGYyfjG030|x9uG?70ck*(r14xIM4`q`h*5;d!Un;(7$}AD2vAWR#E3LRfstUOq)`FVKyibgrWP99z$9k|ER#RWth!#VmQ9(!%6)?h9;x^yBa94Wg0+hJnt+ww8wEgR%JfBD<J5up;opK|f8*IW_8<(<)vNxb-ZGnvO7qDmnrWE+s-9>)l6+V8T1@%jFV}ozf<ZfJ&-MS8V;nM}4Wj&QhE-6F*8|a`4V%`{*MhoHW+JX89c5YO6hBotJ=8Q@I%;;?T+D)>tAm{2Z(<(5rE*zcE9y7z%onv^1>I*eUmd$7a3boveB`b#wF!{<1unNkCAFTZnRoaz%-S}mhIb}%HJ*zjHQNkR`96hj@aGCu>&eE?jWp~4!A$dDX&At&Ha{iU4pvH>b-39%QxmYSf3H6(KsIuq^VLvNs=l#V5CVgYB{_Ggd3MxosEwdC%cM?&hK2R8h*?psb$p^`b$+Th1ZH-I-E-h2vV#z}pQk#7nb?5QBqRQc)L65saW=eo$2XJs6bU#8^hfLalI>3E5hf~-pt^CU&Cv#*#rfNW9E0hmgI55v;FpYgV(1%Ie{tY-9X4Esyjo4A%6hcmehh=^ak^;9RVLEMLAR_f)a1zPdu>3L&dyfuC~nD9Q+%zzI?;#T$~E=>aTOl?1eLKmg)AEA0-Q9^{+gXO0M5(vpLf0jYsZ>nAe6KE<Y=D6{wd^~cm(yWMFzT$Nk=BE3gY`9TBa2vt-JtN2`osVv&5tkXP3tNaW#cGueLSJcCiYnVMBhhAEfut$NIB1E_bZJ5r&0yuG0&@%PHMw403$g8jdFQ&<J2M-8ce1#}ABns04Nt@#P5x<*{Y1&n2Nj5qJc09$lToWkEOfHX<=qb3yCw1>Z^pfJjt<SRMCS=p|X+HE05p5nVn~=o5J7n!19s>WLG)!{~r)b)tbJ#m$S-Q3Z|c(%S8-73`p7m~J?`Olslls!rAs)3@z_D`#+1Ow;WPdfmg8mgKCg4@UPrqHV*nYLkf=I|u=AUIdp0sWaT)ESidUc@>Ry=sW|dh=S49P@W=qej~rn4`8VF#qF&T-}1I|@YgoeG9tq<0G(|S@@XE`W#P7ag>BgDuE}T(4m5%-k|W2jN$SNBFjtppl?qHffV(E!-2^v*$r4UunPwABnB*nzkG}F_JBjSzsDKpF8y+D>;Dh*nS3wFd)m3kb4M*7sNR-Kj!KksZ)u#Smb&I6Wg8C%stkKAj?GCQ`r;M?zL4J$K&|xO*VKA)(!~3XeM~crLH$UIa!D^T1k?n~zVbR%6gL<m7@PTpKfCDfy@ea`0I(eWX%_W)}#Kq+QcMxT7M#)LQf5tk8mSe2of<)jnjsgpmXSTcK4oy3VZg@y*!2O{{eVuJAbEE9>y7r66KJq;21Ds*oR9XgULj_#%UgD<ZD~1a5cQ6oV6z;jhWN%J37XA(l^|;5SWX+vDRo6do#5zO73Q?!>EFK`)_am&A6K*V0z)@2EO!5q1f>gIlY1X64K=o2>7-g8tHaK;q<IQOB6f#gN2D`(dX@tM2)U&SPKwdI`O#&u%WIoiKSZt3oW-N}7MJgOs-dq__+{Glc3-<SOC%~RvSQ(4Vr$%-tDVA-;YG-eS7&)*s(*gz|LHxlXpY@p0Tg9!EpAf>{_Y2i>e+921@!uGv=5WYQp|j5i))Cr$<GaAb*o_LR(<j*x1wl5Z_S^RrOqgnC4Ie~0Xl~<%Zow|og7s4`vqAG#;*Di^OL1g;g-Pv+Q=`~0&6S?RnSuyv?COh!gdQA8c5AV6k5OE>3(z|RD9M04TtFfu^37f*^WVE$!1EH=C#MhJ*5(niMb+ls{EeX|9#-cL=czeRJM7}%0t}zC1q?zAh?A6N&ToGj8nf3iRA9)jLSpX>XNmv&i6l0Ij|tY#w?gh{*Tyx~S&tn3(RB#vLLbA6Z?@9@T{H6Qr7+u|I(<SEFARj%Gt-_&O!#UWU}I*HM{B4TKB_MM<8G~jcP*mi89xM`%S-Bq%YPrR?IN<g3;P(>V)nfq=;uy=#vn7@;u6k8#`d{iiRsx1R|%Cc;DqURBaeGa9HxC31y?{?U5Yrij1!kyg!92^Ob9_>=LQIE^?2!C;^C1@GiY{kJ4o0)!7G77Il=wD#Q;osQEAXdBwwyRNp?B9BsP<QA|{+-B;jyq4?d*9WXM1;6^eJGKHkbu?42RQi!B%WwzTy2YjgU!ZDYO?SjB!WWRC}aY|=-E03xJT{2^xH8e{tf#Uxu%=hk<WZnt|99#!K0gudGQ+rz{QT<Y|vUu5{)69JNT$e*GxP_{I>MpG-SnrO9BG1SV7m+R~GEF0S!Yo4&3^9qTl`G<FXL#kCeV&>_VgN~6ouN$oXs}W=<7v$+PzOsAc=GE6p5f*^EFiUZGoP)q^*+N)(?DLALh>bvqT%Y~$Rge8x$yAYGdcK2mJD8S0Yg<UDTJ43WwN&!TkjW11CH#cHoGx(dvx1<r(zUL6?K<aD_5wOb3ae>?EQi-;@y~S^Mwl(smi^xuhMZ^LKFK;FD)KsZkre5Ly%jgj+e6QeRS4Td*UakM5zXHMLQODCHh0)&`HUJjiw#)yK=j-Xo%y_jEXjC*YIk4iDEhovAOO<L@vKu^=iugn^w)dE+{qpu&WJ7n+Id0t@~S79Qd`rQ%zcoenL}D{N~Y4@V1OulQcyLM^OP%FO5ohG``3jV@!;@i<jiQ>ufbeV$p-8TL)ea}9&3IXmw-1!V|sXB7n3>{(%&85zaBft*Bp2+A{iG|rI$hOOivtPnt+^UP~eZy%!M~)5~O`sz_^cVKdEqK)yLAL6P+W-;k+cF=E>b2V5Zt<pcH;79?$kyvw?)EvuFanrqL5(rT|k~(rI;3e4JV5rWQ&@1LpgGT0KzDbp3XX19Um0)wJDZzj8OeF;eLsu6?4Q$$ky4{X?Oy(wg7`hja<r3()0jK{=@~%}bfp98yo=5V+~pg8yMg-C$#vWKEli1lWm{+eDw>Vv%mKWyZHT&yHVGz6i+!v*0L!yXh(5p+x0=I(98YB3P{YgVuI*+e-_8@EwrxjX%)WIS}D)(G$|Oh8+@~?F@@BK-Z7Med7n7reUICF&lB&9O6LvmD|a((Fy>}=ISs}0~RsIae{3{5whzs7AgySjEZgPLKjgZ_fm&1KTF<$9i*~fvq5e7QOUaDm4ByJ8ye_>%#~Vzc1beXgFFK<^@qCdX9U03ffnf|*OTREiMtd4y}OCa>ckJ!5T%_j3IOy3AaoFo^5(Jv&~bHP&}<K#rI=ktPA%{26o4vk3EaCi485lbIqL*3f-z1uK?8F-c6;I2oE-TB5-?0A02!SV6?#rgcoQ%Nv|fk<<x?dY;TWJW7y?|;Uee6??nf?`V_h8><zmE6>5Say(ADtqAr;6)n5_z-0VDXgbn=peKPGahs7KOL=8y7U)Y*GDVl(%zGaTCEf91vflhjnWe`SlnB>AHutUP+zo~^Pnho2#53Tr6%RMmt=W@U4q2*C={u^#yW4G|D2x10zCXIb*{kHj8B6v2iLxpAYIZgE&z*mDjz?B|7vC6HL{U5bpjzB&KXFU$i7u$KN9{{t9p>a~soBYaQk`X^P}8b3w-V&#T)`^xt9SYTs3wCh~8AjCI}<bRJmry~sdng4K{XwIkj3?c4Z&C(*Ikgn!KEuo}Es<FhFBf32`!_!ks^!keo2vhCLwii5`26u+*4ye$THC^JTOGL7qsWx#^0?!flWyU@7_qScj&j^1J$HK)`N^+ja5p6tVGW$ALObF|p(bl+%;)$QgqNbBngbIG&@pzEXVx58re~x{8pg{Wd6=VzfKXHbx2EWv-?Yl}DDEDPL+6IaA8bO)_{FqF@r~11yG$|6piQ!8$*$e&FGX8>au#DZ*kdI^gj*}YD*!{gX5mIKJi5=6kRN;LNK!yF`cFOo)upD#7e?UiXf%#%Yy^5n?S)iBRzyrI5b=mPS@K$iS9~O+CFMt!H=45VG=9RhtP!q}TxAk-Ty!qQQIwoEXy&<y<e3B_DUu`%KahbZV`OPn8Box6F6L$Q71BV}W|NgP95>29aUqGCl8p92K2)yGdwD$I{U)-UEtIn`_!0m2*-!!-R4Yi?T;s(~25Pm~#SxmO+gFT4m7(z_%D0NpVJs|ddcoH0gF*lVSqd7<pIf=q)!85qVIFv>xGWmdbcIlf-3s4%Qax*tpJU27eRIWur7PgY9>I`~k>!HQDLnlx8I!DZAjfJeKZa7y<k5al7$4^J;7nxn8(mnR09QDZ2vELLtL>(LI$NT1eU^t~QvDDtA0&6EB*CgvlPtHc;Vo<ALS(>oWzgnjh<A#D_x>2&&>)FFI=?_%is8o1#?B_8WNQ?Omh5$5N_p*1+SygTo;^88Olr!ETUi~vd^Wqbac@8}cfB$eVtdk-`I**D5yE&goU4?Q!SArJF1g)yr9NeoAW?}4J<GHpt?pRW;WI9NNM^NrY3W>RJTmt}=J{Hi|yT<}k7-e*ah+PTJ^+Wm#H5z9`U=+9M0wB|Yv5VccFb3BfkH}iF>m~rk(6Y$W3KvJdOFDFae$OLr${0r;_fU8eesY|NWiT=&7on3a;7MYt6C-2Hr&EaL25cp*Muvb#y|kMAR)})F>>ee!X4yYfftUa>Fxz=yY&el|2zLlksrLgRdl_7zm@rb_v47#SMn8HinV9h7m}k;9(QfPDM16M5e}E|rAR7K#Ytf=^z!kg}7*hGD)P$mC4?Dij(%Bq8)4$E*2f+BomrcATwEzBVMQO);HcI74_M!{6!;~sNU413AnVL5b7BF{jdCWt=i}qwCg1#O#3=b;Xt0#-f+(PswvX2)|XuxXIQ89W-VW?33l%IVR0{b{1bB&Ty>q2|+fIUfrbudaOeMk(?Ct8^j{Ox-IGkxF?Ulf%ou%?`pcaOAYhRt{H2=^VNfH-H*)>9=aC~_S-+m2mV51K$_bG#c$BjchfA^iy|i~n#78Qafs<ZKHi?<R4Y?yChEuo1iSoV_LZvM)2qiX1=pIFD=y0`EsVzxvq_fijZ?$)nzq(&kttXsTYHKHMU9-3gL!Of&4E4&X6nzghFdIgr8-i-lGMSvV}X+*!0<cFyVDZ?Ozs*pJago(zIy8pS(rq6x6hYGS(QV%|dmThI{iD7Q=0PEJZb&}>AX5K4`D{<F!9JZ`>=cb#*_++G*qmB$2d4gnb37<6F+3nnx^41;D2H_FAEiL9_)yhJhhyc&*GMyNEx95(HXS<%fvo`)>5N(;s4Xq1MZ8R%gd+OadM?W&jNKeFN}^wpq=@a)k=_AwoZ!v@iK8fKDqnwY#JiH<lGT3Tg7GcRriD#0ZmG97RmWBLq*d4{X-!*|TI{=ad2%`l%|HBf_s9vJKce#~CqrBm3+fA?j*!F*lD37ib$?2|mwAf{*K@cP#bbWBO%EZu3T9pxW{@uA$A_OR+ip=@=w92D-!9+1Z3LckU&^+ymNIdm?BMo<J&Kl?V}A)@<vSa8S{ySu{N<iJ+AF8F~4ZxCwf3t!MH9~?wLMjRhuDicSC(T>|Kk=S|8j?xaFv}aGYhF&#!nd?tjl&P_j_Dbg0x>uL+s4>kuE1Py=6%GTb@L~>y6owvfvHN2jppSg$o;Zd66Qv0g*4uQ<#^eoHtNjVFG1-%?wOOq1FlL~BO@shg9BrGV#(P==xq~iNm<LKH$Oj3FxY##7z5f9XB`*>6N94B5Jt`_+C@CpHlk*^Os7B>yXe^6X!}oeEdx4%`o`l}|xDmb~jNhQyG5WFtO0(ER!sZ`H1<I*`sJx251punAGuXZTV^DeB8*!P^-{QU{M=C65%|~Jb+wr|2w}quFcFqQ^;0$mKsz8)fw<QmF0}Zzrh+nD<_}*1C2VvRI+%QO7&s>72PET3uXIRrZ1VamY3!kH*1-<Rm27#-R+mH?5#+Nac_{_+GiRv?3^3?HX7_JBgKRwl3G0?dy{tP1NT24K)jbBY+FLl=0<cp?4pt7&q2p`5~-vI_11jN|$IYR_g3F7>q6m>+dsRq`ta#<!~I#=Wy-CH0>;%9Ju)4Jzz*UY)!K<l~rlJ*9nCl7A=FmCs;%sKDktPK>X{OiqSp9d=OBSMM2Oz*!%eO>Hjx<58B|Iu0(ni9l(dUr&Ti@GihLk6(TTQ0OhS@*9zNk^&H^vj)hU;lRTpV})BW(Y#i!7-S`>HWps9K%NyqeRN><l&^xi=mz1Y-zZqh#n)kSS>;#G$Ap(oP+aaHPvp#7_k!(H_WX#VE4v8u)6kxT18j>!J&9(x`A<kzHxD@K-j0#4Mav&P&%2$QXIA;@AqKJ|BADqW6lo01l*%2pp`|wU-at=uywRkwii_SrNz3_yHp9>r28+!GZpwiiSuAVWEap$<#~_HoJ}Ga6mAWoUeVjbDA_)JT#^WdXEd0A;g-M}8tjkl_T|7hqy!^1_{g3VysZe#aNrd7?A3=paCFSIS!2zaW=ki26{gYdQPy9}^0=!EI(u^5?Au!AKA0Cy1_N5wFzRKY!v?sljFGK*ZI%rzgT|kLbZ}O;gmGe9T9R%sFYpI8MyiI3l$UJ*4#38La_c4BP>>eULu>TD|2FvKs3eC<#aI+hzRaW3FwZzI3?UiV!PWhZaD;6`O%(VXT6t+n;YNj%n6rr3GwlkSRX`$Hg6ejzM=P|e!bFGikthW^rEnAQddCZ6+q;qpD56yK&<}zMc$REca5VKIu}1R*O-MNmd_2nvqICuSrzF|7Rmw^%-*n|`4VPV6F5}`VrA_bJh?I(nG??Kc<@cg)tO(oXP#4J}#nY-!&v}!gic%ztLBwvwZADSeq6?hx5<{#h{abx5fy2t4z`@mK+<)9xi~XeUXaO2m`?);U-a*PpN2MxuRNkIwcjR3w<pN{5(FQ^yy`jP6;{6}XP)}&|he16_x9VnsxbF<AQK8Wjkx4oKtuckv7g`8hhY?>M?l`??L;487^7FKZ68$J}$Iv<OEqYMv4c!8+(j1xjh9|@$D8Qz#Q=@E7N>yzI0sK{j?p)_z9`OfTE!%;d04*X_8g76>V~>MV4C>-VMnOb6RucUA3%H8W7S&2^!oInKO3CVtA$%Wv+F(IFP!K($cKpy5kd1|5PW(aByZ@nn3IToyda)&)`LK4}pIS-!bO?m6Foh45^{KsFZi2I4ni;9uc75{{Eakp;MTQR3xLu-oUi)H)fw;o#{njphb>0t^?`2~e{Nz0@L28+h1Gnv6&HkkFkx>M4QJw;lj=x$%ab0r1^H4LkyZI*riU+cz#qur7hfmyLxyRa;sP%?QIJoi#Em3Fx>S&}F83Xn{IiHRD=x_>s2I}ggJ^-y&``@TRd)QV8HPFiA-i~nw_OSZaqh)AbU^;L`y(-*OF&8R;e6^s!cGa{Aw1L)Y@`1k`PiM$Zp!gHa`Yb@vry^sv{6Ce6`r}b2?1@q{KlQ{r?>Q>_c#B0lavc|>C{&YIb`qhrYjvws*q~wk>|dMI4kA|4^M-~U&lit9F^A3bO8Qc}B1Ux(A)?kc%8PyNz-Kr40wYYRr%`>}SC`X^fs?qTe*rlG9QGltJ!ZM2mVn3{IeFz0X$hL9xH;bnwRVZXi-^X_#a~L5i3#_ZOfUfR-pcXOT3yEe<U|j$D_sDxs#`S0?RLyNeQ?Vmd#mcpoZIm86Hn~W_<($NpeMK_KYAYAj7)?0Cv}ZZK7Y!>XBFV|$hG4BFWKCCss3xOIW~k`2Yk4R+@#@QWquW9uwfie_X!c#wo#x!?>8OpY^>f8oO@QVNty2X8xMQ4Ap7DCd){7?c8FU9jG(VC6zf+=*2?%o2QONk9P2i+MR{)v2BjYc2eYm=F0obgD<!?R<a~7LHLgO6V*zwYWH+C@DS1LxK!HzdT8&3rR3uj8+9OsG!98;sMk1@p)M%G!^%5v2^01ZliW&xjST1qKSHJAiAm(UGD#)>ejT>rNjN$ntEeF1u$(SC2S9@w3g;wzF2cb2Z-b%}vtv`W_-%YseWL!ljm$d8NfD#BN2mJJe!_Dw`cJMalR6DpZu1v9aJ#>Xa&Q!r7nu;EwpwR`+Qv61q&*4J6M+1tA3c|O{<>_0@><vUpZvPI>cDMv`7W&~ls`eMVSu<SsY|^#s9DuXh&Z~I=>Ls=!#gwh-DhxCJhbf{q;l84NYQIAt8;&A5prKK;2@kVO(0H{{?R@QEF$z%?p8D<L8J~qXm^TB`t_9NcC|#ioxG23AjKdIU0PUI-H17>8BnZenQV3iEe@o4u5l{ZPnpyhHALaEd;Cl20GMT_xnO;_>hg3AF!Dj8JaeW+k&J4mDwR9q%GZ=2qr?7ca-)h>#cJryP@m{vYZYL4_76(Ptp#$|$=IbdOm?Me|E4MS$)A+6TDz`_@3S+F+LqoK0n}H-v3R>JSJ&y-GHiy(ydl;4uV*CxOq1+K&VHRFMk-#iposFvN_{DYb+Kf(A9PEOmi3D$itc>)i<4ADLq5|WH)gJ(UMP>gW8Yc<k$2`&V!@U$VM9|QBl0%)8Q<Kk$hN?EqjBt_u?s!<E6;DlZk-ioD=edZW$#h1yiu(UfFCx>GTP!-96tIy!D}0C(fb%kqq$I&m<Dve&;Tcdr0pARD{`SWDmQD#wGRYWGxhMJp<iT<nKhV<fz?=?qNJ`bGt-^OBc)+K|sD`LEXzwk0rI{kzGrlIK0-PDy99}9anO=YnER?_~!VaorR%zVOa^Gr?HBL|0a$p)1Fv(3axK=)xi~C_<Gv#X!o0@bdiKKfZ8dVeS?@bg3sh7N?xaYe&^MA7M5W4ZHGPo$NSXe9CE-(_MpR$p8x%4)gYObN6JjK$DMCeOeb8u?mR-nq7$*wJ>r;r7Nfb<~kh7BKis*|5+v7ztKT#7}mSEnF#_MOlPbZ!1Y3;?2@9{I*t$5v;z;HwpnG}Fm{1*8TjXpG5$_Ch+G26t?l&7Kfs(VzX*b#F*RA{Y_xC>sxc5y!-pgFv1l0hUVV0i;hxDBVZF7gi0~Q9Y|DpCojE^;u#B4Lh6fk*)b+QdJLHOOmmW<C8-OhJjrX(yjPsi++f!V-0X9!1q3xph*>?U$eGDh@|#FKZh7oTPpBn>Oe?GR90DYdb{OaA|)Tsz6Ol3v=4T#G4h%FY9G)XA_dJt&&(8$cR0ED=hHCq-)49Df-)QC;sO`<5nwjPE8HZ%4G43<*5PX~oy9;CMgVMROMxI)ELeTW2);w>64C0q`l4HqW#)@}63~9Amak<oNTL6^rMe3`$5-veEKWu%;x?dlR~U8T_m_AagEaCnujT!S2b?px@i7uu_hQ^#=}x>ItI4SvSOm^=;!iiKkdI}j0CfRB>>2<ubVW}S%!Z-h{G$r<@Dj8D{FLC)=^$Lxmbd)O{A<i1G}e?fWZdNj8nbNTO^FT~?H^Z3?g@0Mt{rPnP;ra$Up{8y*d6z_`Fr+c_S+%ea7QrJ>>PHp%+`>BAIejxvcUer{ONBh_LdrSllMX(&kleAM3R;I@<L9VEelhOG9=+r^ES#$_r>_|GxlbBH~HFgRtrIXZ#+XjyywYE2+i%}?Cg7mDG|*}78*{VwR5z2(~<>pv7gU!pqV88)|c*YY^IQ)iBE!gBCrdNfFpaz>rQ6bL`q?gLxWQKdk)ip*yT?sDw}vcCcDI+Q*bSRD46=`oi6yNvy7M=@uz?2l6;K=C@Htfg2i9p2O{pA+Q!fD-@lMBqz-)X_bK-||K?{pEfNfxZR@`BU`fvIjg{g|J&ORw!W*kBk1kq~LU{6SN$ctEJ-$dfH@>fr-aEgJVikKfN9g4PM(KdTp&Xf(ksgqr9W=Pib)v=t?w=P1lhX9Y{d=2y$$}_u3Or*YBoa_e!26|>#qrT&8h0u*-`I)$%b!h;>bA6zX5svd>~LiX%9B+XzCPG6Pwgbn_)2cxGZIShadsgL!`}TqR-@M&EqF|)fF!23YrK_EaIY8pDycvFC{9iGtQ~kp`1x*RCk)xf49QZ0GggsWCIjGHV{VJAfy`3-N*uIc{kS`J{imbBKnds}qOzU1oB9$}3;0%S5fEtYP!J{GP(#R&)rq2sEmH_(5{xnLE}n8cE=I86asWTyRrJl<2;~f9jV08|;RT|F$d^H%3*48yHmoEU!a-L61Q<<%_*zIzQ`cj?VB<##@&lxVgHce@QTOp`(A?2LK=l$k?_Fe9*)eknMy4e`&4&p63|g|$IGv;MIOk0_3=%OiKRUN=Y3qch6(M?&Z=8DW2lQeBUe%)GA!a2&Ze_!|<U@TyL7phsf)FM;RLB0r<BR4WK?A9(hyzyo?y=lZSD3a?XqB74zxgzF(+V75@Eo|<PvqkJT&26Jh&3^!8v5rLAEcm!XP*U#`o`4AbvWXdl?t@J!nxJ9DMJgt`TjgN3<G#Ef)KFmiOEX=X!aD*Do*31tctd&R{M<&B69RBVd}_nwT!~SyiC-<=)p4fki*L$g*m7Rb5HVSobB->ZG#v$^(~I%Ai-07rD6YXwVe~!NsVWD$HNv>iF&+C-Ry@dL_B=zhx$h7TN+4aI6wh3aKy8N(2uwme&Np9CXP3U&vCaZ@8M>Fv@X9&#?D(vkK21u0ttlw5@qvgQsHZ68uHc4W&AIQhZ4@n1cL^!{01)ZX~@rq^YFYDG^gw->_Hkb!MC&JhXr*L*Sk$VvrCyMo#p=$<wN9Y-V*x_<1&>v(cA5dm3F;8*yv?~#h!ki={rA6*sJlMI`#Oln7_AS3hNwQ?3f#ai<@!#_M@by^IaGxk(L@wS(#3Zr_wZ$W|u}h6GMYt8&q5sslAtQ%3+wI{|+PN9>5Hd{Qa#kyOMNAd4AocW26qsmq=q7)C@JdpHN9HYNCesr0j`V05j)3X$VlB#o!cpo$~dh;-rkzUCK^5GteH^UK7D%oiJi5kP`#g0A6&`is>Ki$%XjqNfSz3b%a97gl=e~D*rd)cG0Il_)`TKARwZL9}8?`$drT9$5;)msz+TV5MZ?gSY?4V)|WNZ!g`wv=m8c$rlqhAXY3U&8XRtoW(XeZ#&A_tUDw4W$9iPtFkhd^4SG#`#25XribSwF2F%6&*xU|ux`Q(3kJ1YqjS{AcBRj>ej#%+JfA70OnSERc(>DW`e$1Rc*4NX7aRw*>!5)`C5kr&OqOW{THSC<*wTNcBszN;E`f%JYp?oxVzP5OKi{#kPAN*D89SsTpo^kvD@PVp9;;53;Vb!w-Y4Fh0#NYz5RF!)R1UwczWVfEPFS^Sk+lRr7hIh1ZnX4yD-%t1i0U=U6C!8&hi1fYJXB>Hb7RJ*E&(s>Nn!1f2EjUZU!>*7JB63KxMHH4h)}{Yu{+#$b(CLQ5G>k@9?k#peXNdglxd$#JO1C48-op8fescKL<0$Iccy<+e3AG(;15F3}VJJm@l0LG3NwAa|$Mquo;U{2p7rldp*Iv_W8KEbf@Cn-N^Ec5r8-U1t--&D)1q-`t?Z8XzLj)woGojt*@y$NTYFc(4LSQ>TDU472);}@PBHh38zy0e~zIbR!jAs8cq$7w^f9RjCs!@V3T_iQ|$Ez$bBD})<DTL*vE=k>1)W{tT*nMyzT-)kKSVY5dd~9tq=~0YR)J6|Bz5_FGQN{_#EC<YkXt2V*)uJ4sHeVyS09f`sfqZ?4Jt)yf1h{!4Hp9U>X5`5iqc`+C?1>q^(8+h77*dO)j5MxN<D{WZ;xF(#=8y;Wwo~z&Va&ZI+NYp>Q7zL?bG`()=?+53pJfSb_-+gQ36<;`JUBP2muC7-WhF2A+q8tiJc49Y#P5|{s8Qiu)*x_9tQ=gl1U*tJt~N7ux9GrnBoKk-yJa^7ZKbgk8MYdw4wPCd|3nMpoft;HB1(EUwZ0JIFksVv87K4i-uN>9_vTRrZI?br9o^rVZG=Ki&|~kn26g1b4qa{mw~z3LWUq%Dzyw%e%jp45@7+^oRC*J}OVjfOZaKGBEc;Pi6kno2XC=7K$*WUjtn=!PBTk@kb`9)ay&@nOokpbL5GAA%QiPv;cwVvKu$3nJ%BxcbrJg1ncS<RRe`|KCCg!jFdA)GeV(b06{;=p+IQ#6p6=CR*lYjI?sBgu3hvs?I$X=^HZBEqHgmgwqzGfqwxJ5VNk8(>Cw*D)k7KpH8Z7b475zg_&JjUk!*lOz4uEz>g6gtn}U7zMS@YLRVL993-5_HE&$`SdMR@8am&->HDCvBsuOS-rnJnp&|JBl2F*4Crxm_&rrv9^|<OC3j6m=$P3xCEV7YQrx->{xqRm-TN!m-3nH)zXto(1fFys(U&QSam0e0pNE9c_@iccqaEPiw-UYOo?!1^4djl*l#82B;l~f63{A&vMSIyh`c4(RyOBFxPDXq;P#>l!Ml}ZI3DwxY*2>;?)?YV>P-T03y&eLe>XTmiA9tV#_m;O6~^8oiAub)Yog`Bx$Pl-${L7Um0e8a*wW9Ef(-bl5NPAJQ=+@A?UP`IOnA{R?b&&mj_lgO;_!j%Bnqy&Y>m)*cQ4Z}>=w-kDsVig1(`;}RdfK849(N{JuL52?>Hz2-JE!^(*iZ7`QqaxP)7C>;*xBwIw++;EIz#v(-S$_i>OI%RN*c4{Z(hc=6$`K7~9WQX~UsuzjTs5{Dl6=&hS%_=ZW++c=|#&POb)x$ra%|;4qMr9rTXXZ%b1d2cJ2H5pmeWJT}X$G=Cm&*=bQsI=)^Fc=TP=6a7fv{*%~bx~QlG$5BAy<_7E?pM%^Bzm$KT`1|Z6hP9gS6VFRwmzZkyy%~|y-7%TWU-OjJ>I!R1PLK5n=Z@0}1vE8d8NC#sntSQqvoY#RIO^Alx#D+CrOlb5&MQmlE;sA}Ln+|nb=fvUtuOhrE^u`GICt8;OuVF!&44(+ZP57Z=}98+66azrf+rZ@z9?|My$Em2PuEZ*d9?$+S+<>goK`dN5J-JaIe6444oG}zBc~<;yhiy{&|oBcxYXjh%1pt9cmKx)EL4KtZpb0HMx%+yJIXCbI(hznLt5$G8y9#Mt!Qk`%%@wE%DJYhBhv}fMK#fNpro-q3uMaDq-ZjMRD?pJ-k`Up>yzOshDF$8;vW2ZJ%IsySV59~(ZYI+5J@*i&}Ws)&aVf_Wz&85(e8$v=v#`@3(mL4iqXjN%ZmDBWt!*Q_Pp)6u52`8p-#cIxRs|^w&n$un7R$0Sv};<Q$mB17)-P}NKJqgu`YiXC$e{7)jZx8dY2QZm&u6HR`K-r3?a*;3H(@(ct%8@(1RJsMvSsfu8krfN6Fx`{F7~_X(V<*Ct`&ncXMGp&XS5l6`@1A*@rsHXZm^ss(<W<(RL<1QZ=|W-_yvq;l+PI3|<VZ3c?5=H1HvUywD(<^5NtQOPrT3*m>ENih|#Qa~Ccg+aT8=ix4(|M>U<Sx5oiqZ8s3Y@bGCx=q$(`Q|(qOSoH)LF+`AWkZm(WJFj^w#n%z8eFKixF~(QAT8d)l778z#Ex_vLCpTT@p2w){(2<_;Z+pm!<Zb~<hF};!uoT&JLI({{NhX{*Jk0kGJxB$3UR_|pqtrZnXnhO>YzQ&=^vof?hRiZ#k}0K>l2D=_=NIhn?Ck8=!k;)$0fPZ(0k1?zl`W*rifQ2v%^oZSfyHQ3F#(NXXr2QeMpQ+W5D6fJMf5~0#6d#Zhrouzy>GU<<7J1*+t?0QbIJL+zyg~BU|>KGxYX}=Z2PX8I;-b4YjcbE?tI&k9c#MAcN_$V#uEZ1vwsnrHgE3PtxQ&SiLd;*kwYiuzH2`>cZ(Y?YpY}DZ(P?JdV5dS#n!xW*60->V#ApPm^?;&HbN;QyR3}fvNiX2jqzRjI``kscU`*Gu3<O3_3zg0XLYK-;V29%d@VZU^<ItNTXBEACbq_H&AZtaM>kH>!H1_q^8un`<-|mp9j9yFS`m{|+0lEqHAHsVjcxt%f8yh7swzA8&5izyoY>(oYgjNt2Z2ojo)1Xp^W3bOnT&3q-#O2GhyR<J%*(vFyfqy*cl+vXExTQJZr#;wE^XK6-qyciT<k0vHlSiGSl+3vslT)93DA0V*H)L!rEBflW@F1%cDmUO^yyf$Rb6sxtlX_}dBq(&=WfMR&1P0F5wW(+W~Yk(%{k3<naujEX`Lkx#{nRi$73I=mQshc-b)2MAvm7Tq+(j3s@SDw0M=M66BCr>QZ2ivIy9Pqs$x`?2?_RLH6>a8wZOn&uKoiGw6_Jvb?$ztalr%JrKzeI6}ne(Fmk%)#o`-x^S=?MjA>a^+=$vyqSC@}xM3l?z(WU!#{<$C5rUJ#Knep)goVA>vC-=&#q+3Y14L#TagIg{sR$qded4NWT&nE~HS-=%A(9E$fvVmkjTVV{RJlqq09=elZ)BR@N@0KWj11n@QZ<)uXL+&HX^A{vbXcfCM`9in4I!v70mQ+f8yp-0RSJyQtcltirVE&~(o?HyJx7(-3r(a^bND4wE|YFmolJ?-s!p^ta>7z&9;Fr@7A+Yn<{_p=S*V5L14*eG34sO>oh(liIRFTR0z?7=0D~m}&;wZn8m!BzIYE_G<5x5`IGsX-bQ1d9XvbwxU(Tm&-Z{UU_Ee4$tZZ#o1YM>oyb2K}TOC(!nrTC5)ivJL0Fy#$-e_-?b$$)!h!W~<UK9oz*f{v$l@!*JFnab-!HCMrNeD5A5=uy1LtH3e;14UirVv3ua*RSU#{j~Mu(*{P6&AMHigF^-o!n8?dBqAJN>p3}6A=?2o(={k$ij+e-sSmt^azC?kIzIBk@{U<m{fppqGiMzwlg95-?c)8h=$(z;`!KR{tP$;OK8QLx;%lCs~!7ixMEQiz_39n$v{yyP#_?v5KSYfq(1xdJN!n>T<6YnTiqKcdOH1V-pMYtc~!M_A6qNCxAO^5bE@s$Ju|me*VYji(Y0HqOIB^_h^?!XyY}B~Em1vrUtKDzxBNvpci+wJoEg&r*Ci!I=i1u1SHJyPU30Sg)vWvN+j8fUb3qRA-?gP%-`&*Il9S~ys2Q5fKyRBFSs^Dfim?VNY?(nN0WO(l`CLS7JrfS&V3@p+(2ziRsaCaMOkNhs3&ojWswf9mm60Gbl`Ip}L^3(6GM_iGk6fFk8qU6IuNAt}HKA11H+-92WzH8TTUB>$a<=5u&|ZfWM<lu+@djgpV!5DLEgP2Ay>X7VVbnm*Tdo_6^Ehn91;mn)q6HM9s1zFNLnJB@GOf&Fq$NUvKqMjp1NyKCLUeRc9~J{B1hHTV*J$boDxt}ECg6Nn70Jct0^=JaS)33SvT%VGU>S{t2gKf#6&q1+l~O><#A^)K>;fZY)7pODN1q3X#>IOpE1;F{v6MBv3<i7mnAaiE3DGDzvnS%?8K<$e?5C$veJt`lP{_%GS(q1nc_$~KlH1nVjTifybq;V$rdeEy$dV~*$u^vnCweCyKg+my7cSI^YQ>wmOw7e%xx5t0g9?e~kyM$vSowIoER$vCvrYmdkqAUxrS|tLW|h{659N!ZHfv-;vf-2{ilQhA1Ox{~#k>)pMf#XXq>xgN%cz8x`LQAr03Z<%B-2m;7#I!-i1KhSoJB#9D)IxwLW&d%&}7so9gIUTV;qsjD1!h20Kfo100aPZ8RfyLA`e3LfZpXS=Db`Rg3HLQ4(g8rea}ZIL$mDfL);)7NU8eXRrji1cHxb2p!yX2O{Omuu3HcNpk{$5)l%NXHrvj+3cSHtAwp-tKjQrO$*i<tp!N5<?@vxd^$>w@aD!fH!&pYTiwariqvT!RfFLMul+@`yUp2AeAA0YBIo$#+U!syI9VtlXj>KqmR1nh`m4vy7`qOQVS4F@*HLz08_mcVv_q^#zajs=8ZgZKmLP%7oD`~;(Vr7#-uAK!aSgGR#NDaUM!&l^{Kef018l*dF6oLJrTTcp%5wy=X49`ZHbB2sY=Dedq*e`~3OXI_%vJ+G=J<yKgRuaL@Z1dHYV)?ak$Q`1)Mj?FCsvP?}T8Dk9Ev~Je*o!y^>K4~+Pn_6P81!c6_JQR-vcmmFq9W<)Y9g!rv`Tuh#4AkhLuRQ>>Ps<{sOA5X(`WB;c4~}EdfQ&Xhy>J~)j~Hace0Y+p~QrwM!`xZK$i+pFe8C>FTB>v=s#HO8`GllRzMY)ggOSz!;?hq!Av4w3ym%%ig-pDrAAoan1^hbzU>7sd6iATs+Fv9u6nf$&4WVL5b46NT>oor6}Ay%-lxc{-@#ESI*qOu<Q?U$73Sm#_q!J?6t1<RO5M%+bN|8)o5hhzSRY)htI}J?CA3)g%4=bDCWe_4=o0>o)r0WdU!b27vGV;Cd6a1W0sv9l2*tU<x27?M*Ji}F5}xG6VE{)&{Rn+<`#F{%QV70V$v;agh9r}9pqhDDCq9mRF;6pawnSE~Zs$~k1!)yld%%veO0`hS(kuJ&z3#;HvgqXoFdsH<gcNTj9LPZ7m=%biv?2QZO<`VZlP9}?Ak2dp?+XaG36ODgHKtI0Vz}~T8Maz83Ug7^Kz3u0)CNJtPG@BAPm(7C+Y80cBmm&qtsHK>csH8Sroa+2z{-p~;M?r)G=B+?=X_Ga^bgNQ^ty{8jspBq3MvXokp+ST*>z3Jwu?`V7u3X?zzfPQ-9TWhK7!tbCfce9B4}DflKvf83q+%Y6yGa-z%R7hBrQjJuFq=T7}g@BgmO(h!@LSqMu{ZOtx6*nFvJUZ@pH6EaJVn;)t;IvZf&)AkQTK!n3AOQS$$ZS4}!-uiBr*08`w4>Ke)e^V=47bKto-i0(6)VF}}duz*c3HwSaWYkBYk&g4M0LO%dqToeV_03g0a@(-NfU2^2ix#-av5OJJ$(@4E<i%$#!30@^sPC}X-n_Q(}6>@a}fNZ?(p&;U{fe@zqos^mjLDwX_jJWhaW<P`ANDS+K$;L}?prcV*&m`Zu{gq6#PfNF0^+gFcJYBk(14+qWPbTIe9dMFYnBUuOpx0F)_=&`w~3;#Q-hP>EI&te1d+SgS0F0uRfIhNyJv$yfgI)l%HmZBJ}PO%1sFTMiN@EiA+%wL{%@r@JR^^6>N;JmmINkjR=sKmIj(A+)|N>pO8^vM?TG1`%pc-VslErkfcdL}W}{XVr$6^G<1rufn4n1sw;Fw#aG2JW^dz(?MuP0)RTsXAxYE#$wz3Y-vMm-&6PUWi|FiOp4VRxF5CZP2%mq@LKwKdl26YYbyH;~#EVib3visWj{T1J%-cE`l#$VgD^N-iDAm*f}EX!S0`LZ7YUaWTe!2@?y=XVTVdHBqbAb<fvQ>qJ@yZ_2v%@xj`!XkF5RmQ*5=uQ=GpdXuM5())}W+$b4l7(i!^lLt%MnU*hbhxhp4vdUk8FRivGiO2jZKOLC$<Lr4H+RXX?~PP`cfS=r*TmnTzcnhy^~Q<B*lZ|(+}6?fs4Rx%s>Cb2B39micy2tLBc^oSBi^D|C<!4Q&3RVfvC5tTJ3lyL4Ri5@K+j%J(yG1%##qiP{UdRlJ)rIFw@w;J7U^6azRaLDoWM-abY*mUVvGJ-LVsJ`@DORJ%+e)`su+Ub1cTwZIQ=qx3_&MY5sh_qtlfHsNW1aTP!`;OOR!#`rj%OKr>i0jntA+K0Tw7TSO;kUN^FCyD;`>ImmJ;CLMXy6*?MqsY8UNta^F`qoVc4jg^VG2d|{v$(nZIKS<z`2<VaU>}SLlGDXBy}46SJy~9UdJFqg*|@umWJ74Ho<U~vEj>1jc$9EAswK4_l@cZ&XwuR<WCOJ;Gt9tpbIJIT(uG<{>7|i4Q!Y`a2=(g#Ub$t(ww-+z(-zVn)+?UW?y1A#)NczvNU7X_ndjaU-S&yHGjV#5mceQX*NTSBmuP;lzb9bQmFA%Ax;d3yV00|Fs%zxk~nD)!oc0g^Cuq#HT1bSwZQ$81|PJV&UG4TF($Co+gyHZE$NozzQ_(dv3@op(vX|7Nra9K9Gi3BEnm=L+UngLtjrQYKc*Ux`pmDJL#^jsQQIZsTg(AeEocIEuTVd}z6G|0%bgnfWH%9~pb==%C+n5VGdCw|#yqeI8qGWp7xfD)=aP7PH*LXS@Jj)LQ*^8z1AS8_@K9qZAR_mwX!de4IkduAY1^3>B_(svbRt&jB)Ypn76?dlI0V}{-l)sxN;AWj!Z<iCnLvPUVhS601brJiJm{6!2(rtQByJEf(!##VHiX;>8t*Rn$YH3*@{v7@-%W<iETOjL=ANp2d^@9Pl)?e|mp<pl{b<HcnV8Yd9U9RMs(bft3oLMBL%CC7u%g~QY&&00zt<Jhx?C9%C25u$co@<mq`Jg-SBJlY<E8USWk6z~CjCuh9*BT}zM~L(OfTGBt#13)n^!M8mU1oDa>D<|gNHSfP!=x9j0+(jmQID&HUu1`QctpScouGoB7ervNXfTHc$o$LxlIULK4F7LGV>J~rtzh}Nbc`N&y<gDN9K-O3`u`!fQ*YCrBxk*w-aCfYSKp32-=Ph27celD*Lnvi=zd9qX@ijydY4op2&~)Fdwjp^f63=>I=-l9GW}+aT4<5srwf-+{bopiW2D(f5|KIF)7Dyixs8)L1;=Rxg5;mKdjps8!N_HGLPb1;O8L0;2Lij2Wu3Up-jxHwC-T~px8n-7N<(fXFJs(DUWsER$s`kM4@fX&1L1n%d+$ox5`GDbdeoANobquQOQb+-Za8x8I@Gv-6#uaoEG9dOu@J&kO?t10l%@MA^yKv#E)3m#2o&ytw1^&*GU?Z17bk<da}l0PEvw~zHC4w=2+({5d%M%_W+pq6Kfy6OlDD}WWyV_H5is>(BTjelHc4qy$Jb*L=WiMWZ`2t5Zx17xc5bI5)h<>NzM{S!oy+<@Aj2eFKmFQvr{p<*F~swhT6$(S2pN8Afq<N$e>%h+`!WtAt`1bh#`|ethXnPD2j{71nob6@KGTG=m`Haq=38Nh@N0b3`{)Tz_1?AZZGrI>`2q>QqHvo!7kj)OYx%11fmK!>Dd|P1WoWZrJ(aHvTEBq<t4t!c{uVtam3X6=)W!JjzMs5pd@%w+;u+~!jcSqHL;uNk64NleQU!eKs6V_;F6*W3CL?oJL?5me&aCrIN4~ZYC^Ho^9U!*HQ+ZI_Rm^TEpO(=VE%vHfP135f()~31_K2^uf@Hy97yt+C*$x)9KeX^_05o%%tS25y;bPF%duF_fb?-3A7$E|xpg`5C?vvHeN_qH#vl=*7|;igri{5`Xm(Amv<71rQK|JY5Et77>tDt(%2m2X+pAvlOklsvgr{YIY!_=TFC<f%fjH9dxb`gFY1kj`PNM83%r3+;fRF*qFqG8)Eq=g`?~Q!UWiR~RiYvWrRnE7OI*-U$oZ%=-lMt0j-(!F*T7vBb7VQtrrF5axWR_IgN+QrGIeHxgYfr*yHU%qKw~uj^gC9z59XSgnaXfP-jTx00FS<P|ngz>8t&G&Xu01XE>E%7`#uY1mGWSC@fVHhb_8dY~Y!)d#>1ie6jTbPmUFv~Z%5pfgqUQ?f7F+*M8vf*M2oR7>(eH3fuQkzkm@GvSj#nHv-fa$Ed*1R9je35E;y;B}$6W9#n4{#V;@BhEI4~JcbS>4=lAARnz1i$Ravk;n)URUMp2J*XGc~yA-uPn$n+G~?2?jVAKMX>^Azq0&;9Dnrt^y3+Ee%q`V#Vx?sn{OC)*=iYOz=b%#SaUU2ScI}STQM}Gy~KL-RA~V;2_-rj(@^5-hgoM@l!>Jz|Ca@x#L2)JItWjJx_@dLjzu_HV-6VnDCwywS2^ZS)T$n9-(ARXlesiEebXrek$Wcgts0LL|N11M7Sq<d#jBC68~PKY~PpsY8Y$IdR}e#-=m73$4%nu!U)31S0A#tzH>;drJ<dTqcKjwD<EEP?EdN5*$`5l3R8<aL{tPRmb64DKm!OdnWI;M4$<e}xgL6A5i4yQ;Yi8=e>$Y2rATx(P`C?uCN1LH>=`S}%U3t>o5~MTEOf7hWwnE4hTH{M>;#FI=v<Yo^U?RaEC9j^#7u%oP36K3n&`t(WaJ83O+Yp@l8Xy=%!2`(ogw2u6XBf{7f9xcwpSgZJ_MgJ8RF+X+&aSh_t9wjPd`|n6tH)yfrCv(9iR`Z-MUEt@YTt0k1Wjr>0|h9XU)RvdM&JetSi0-sC0Ii9JY%{1@0DTq-Q84xG2y%&{Io8r7)SaBW-q+og$r|-YbhlEG8^n&={_OD#m<860odAApYouwZ^u+<XgXoH~@E5bbt+n2X9^zutV$s^LiCKQ#+TF8Vys~6bf52vO_Zaz34Pz_F~^pEZ))XTY&(ZhCOR}Ko9OQ+4l<YAPo0dn}2)(%S2wNY6U9Kg2j=m9`70#Hhc}$<+I}-*F(c8gbmmMlYK)ev3y}t{)_UF^MRu8{uZiaQnX?((z-nfz^~OG{s6qCxC0GyWV3P=G%s$K0va3zyl_ADW@8k|=mpb5Gt~+W-O3JN|1w}x;B(J`UB+rG7{iWIE0UH#BHN)U1pR%4s;)J<uVnJISf9e)APJ_aJ1@AMSqRWWP}$(MHAslyd>MtFxm(;e5yy}BHhopB!E>SF$nEMms4wsZfI?oKT~|32Ntc$0!Oh!k8}#O)x#z_$LFTTVpn^EpF6|v+)M}Gh?yXGXfqXC@Vv8)0l8f}fP{#8N;2>)z#=u<A5*P#Nn)VS=%04aF>c)bemKdZX#DGD_ygG3AqpK15<8`a&To^m2fGa}TrJJ`6cn)72C)df3uBtdOT9#w;T5@i6l_I)|@v`|8OY6*hx~M){sZ9%W37~bbeb)zUn%#0{EL9Pb*^Vti(13sz$Prx;D+{zud4*fS9F&8iqdj3_jQ)z&<PJU@TBp^l(1J#gGv(kMb~dhJ(lHfDoGNW44@-$a1b`<~`z9n%la6u#azmq?Nl%4?F6dtT5@Jawh~}*m&6FssYDkGzzBWI0c^G5Ca>VXloQihe7xhXmQ>_;?m?1-^QCsgcAsA1qXTdBF>_Q)w*xTqw&+DY3SFO`eIQRU6Z_v1)u;nHoit#M&vhXl6pEE>iFKS;_jKcDpC|pS<I!iho32J4aTNpY@rmamyROPJz!nXUyy6a)hNK9(vRqX$(tjX&uN<_tCZ7t|j{ie2Se&nx2?fFny;xByu&EcQ}Hk4-n9I6CLau#snPM}tt8uSSD15ir~<UGPbVE>Eyb;nHea&2Dp^D#QTHGgFc-DBz;KHYuag`Wmv8vy#-WSJo<S-^Ne|DG?=1VWc|?Hq}%HeLY5yL$_DX{{ks`P_WONMi~d&Z5}Qb@6>y4ZSy1B)s5ObDB%_nZM{Ubo(Ao*S`A$?#E?j=Iguy*2sq(M?iRaJ`oRz8cJFa6+kTcG2pEWPC<j1Srs(2C>fS6Z9Pp-sReg5UBJ|2K#PMA+wfv@eQD`30WZe<kH`Q+pgPtIT8=RW7|GVC5=Xg}_`WJcDk-+-AU%{BD#52j4)ag?7q6JpBt@Za5Jc<F*;g@Fjl{RPd0Od=4KG5JtZStpLvy7qLd;1KW9fUAZPd<*nBHXqN8IU2NIR5W8K5gp3e)~I8Z|(HEZe)v^xbyamNfW0IS|pIvnMFBy(DZfAjQ)VDNA7H_P%HU1^m^4_*vLPM5jVfwAAqo>e~0%<Us6O#a<vjMWH7t?dAwKf4byBMwn<T!$vGgqvK*6Hz`97r-C<?<Ak~&_Q^@yJgo5lqfh96l6mxpPCw)phCv>po4i2XI!U7*bq)eciTo5CLILgdo&yk1v^)SILp>KnO{p+|e2>n_C~WBR5owZFl|L^=h7oY)CDC#_bc$94f=pkgf)K&X3KM5=>x+aDQSC{9`zo?WovOz@2TaUL0w}&f_zvv7&84>h&7+%}SL`@k`vczc_X=R9oNL$kee^DdHZFp`6Xk)B`%n4iB<VipS)*z4fQUrY%7`SsEH_MluHOVy@z0`t>La`O#)oaR`%a7;j^^1;5#t904+jy)_{&DaQR<;++yjgbg>55(U8^9-BIOt&0!v-sk_Wy(n6cU$5^*BY%43tlF!};M@Sw#iVUAw~`J!Q@P@%xkAc124!k&NzA)$1v@l<0XcYKN6BVw7a_f%4f{pctd!tH@}Ph|$Pe)<XV$cmljeE)hdyvB?KmmiQ>QBZB51%hJ_g^K1y*hkokDmJ>K8=yxoqwZETpelFpayw9sGIYC+HJuRyPhdwpN$1&jk(x>X-{HWyp!C}vE6DsYA?<k^S%qU|3rd+RIn)E=fGSrnZA{(N$~ekiD(p)X54zj_1Jv`!;F=-cYag`qVeHRyz1R;;Z<AWsL>eRhxXe>hx11~!e|sa=XBKJ-paY3tWfFp{Ne4`Qtg1r~U9pgw9Nj~<`z+n$uc<ib3~}obAy}8xfmie{<6a;W<laFSjj^s2lcgzgT;i;Y6KHZ-A^qbdIV3`Pz+z6LWAJ$71(ca{Qf%rXIcUrrdFO-HaJu5+(-a(XA5I?*8vc-)no{9kjrJdHuMSc9D$EwFPGv2%51<q1LU@LK%_j;1B0rL-sm+^_UVxsFic3(YKS%=x?Y>w}?M32Kfo9JOYhE~A$HB4YyroWSS3w-L1dNcp#sV5+ber>nWdE;{K)IfZ`S0PW_I;N{#X-mKX{*?}$--1M!ueiPd(ok{)HuJd@c*xM^ka_mg)YVwL-GOBC!ZxlZCH2QrgNkci1g-BeWJ0%IVpcro&r+_cd0C@Pr5-HMk{$P66$eL%m@W8zLjBgvI-C4N30~X;<}N>9ii%S67@UsrVd$87FZL(=n`?3NwG1RRyH;wS-?oUl%i8c_@@I_Tf{Z98J%n|OV?L<v*x!*K~=bwo{Tsw@^6z12yRu{KnMs>CN`uo^A;B(@-_auxJxiKgh8hda2aFutM}BVxhHk)P(}tz;W&qmF*fiykid;5#S)2>Y??z;0IhgAbwb|ONSu{`#``cZ-j7m)xgee0L8fBBayaKR^~pc}+)k=F(Y8$<J8n0#FVOfw7+X;Pd)!oqtFHgUg`EQlOx`uL&@O!1_=}*3`|u_!z%B&27hYaNQu1Iy+<^Pb8`Nsc@Q1t6a`VC>z2f~hu$~_vu<oEvGp}FH-9X2eXKM;J5&8Un9nxYQrcyCBQvrwai*TGV?98AmBVOk#S#s@J{Ap%-TN@V-PmW^)<zp-z!A&6VwtNG8?U$wn15-kV?nqQtZ-K!`R$W~N?QB9GH1*1lC~8A?+Fd8)7E21K2Se7ek@BUGhXm%#M~fMlZp@m-<Eo`1F{6M#ppDL03NVLP(H1<t&kO=_6yew?KIDjzTpZs2q)XB8uwJ1@H4%dnafL0r?QY*Yv4*cP8*FR-JDw-D(t-c5tX@z!G!E<uRipw9NcIFK>%4{1R`}4QAcRCiN2lA$S>2$hE)+w_RW7qygiv8<04`wCSq$>PxN?~fWbPxE5?lM{Yu@o+cw{2KlmT32V1va53+0GyUv-Iv7>L2=21k)?Bl9mtOgUS)c}W*tzfLEvlPSZV61-c&3H7YN%#q-Yk0?I86Eqe*NHwNx!x;-b__@vXq}JS9NHkO6ktF6Q(})YPBfH!w{2#+xttT3s*jo;+jv#F>M(mZgOU!IbNdza~aldX<MJePYU5*;>?ZxLZnGf|_ijdO>Xt|$DBU_fm^c6#Tv+TE+z_z$Ua^bfIrqxn>!CB7JXKLd<8g4`_1^(wzH1uU@i=HBv29!bn0F%jZ>cdScU1i}z!E8dD;@GmLG&I)djd;~WxRsF~8^4%eA|oG6->XacrQpann_S=W<EZ1B^wJXTrEK0vbo_&}LS)#CYZ+xFNK^CmF(vqjyttCi=*M!ZaS^67G=H|#kCA6Q<9Gi*c2bbh#;-@0S2);i`e5H8ioj|!wq%;r)zw``Oksw*)au54m&RGrwnNkGR57uZuaSD)cR)dWav+!-uf|ijnU!hn1EmEYQoVyNyn@Y^A!*o8cg9cs1VWnV1Y{5q(eoz(o#OBzN>1t7lI7w|+kASukEWO0+h2uSq?)3R4UOAew~?GYvjl=0#Q`sW^xM=%f`I6&0~87k9n9knswF@3i4|mayCJjlDH2<DkTh7xr;CO&hcmL2vpGu#A?fSS(4~CNQ$fXG8%me^#GMLx?r|LaL)yRZG5QF>+&SITS^dq3?1V<{du8$9608L(v;*a(KV*Bl3Hn+*loGMFR=w&s`3qTfi2--dVs5~35^$U6fl_CnIe@5RL~y0*WAy!amENZT9m_Xqj{4u9et~^55IVZP<){KI#hHTcq+IbVXQ#TzxG*I(srfpfy%7+MZ3Tqb0I<Vun!d!9T{%{O2eUp%OJr-%=NZ6GbXXtg(aE5yGy&TOz>#%!4A@F^_E7K{Y@~o)$%7FBf(4b`G@s{%8Q5-WtD`qz8&tsM_072DG?11Kdt~>fpoOIKaTplZ$%4}JeBR@!imUZ@p2Iqdx@dvk@X~jQs~l8YPZzOKSUVZ?6<7Q}s+bzEgp^NjClPVGR8J(+NXwR{XAHf1l0aV|l%Ssz2t>y*p$q^0PPuhJzDZ#ekQ*eL>7J&oVuJ6{ZP3}$f3jidTI?(r>nj8eX!L$ee?kUO6zJ$X7*Y*Q0#yl9k7ePbvG7u`(Pk=>&*V{~d2ERHFn1m9jGC8>6^ozrm7uv!1n5c~$A1E@kYnV+-sxEJyZfC)ir+JD5qQ$2{&(ek0X#da8@w#03Rj~E(gT%<F|Dza1Tr<Hf(09W^R>C9F?^C-nO=CCOl0ZqEf-zIWV<|NQWFr=h#-#l#&P;Mv(1_+cMzn*+hXNX$ewHU<!BwUPY5e-;Bsj*{|-$%LbZh7!0QO;6my%em_y<IK>mVuuE9-WKgXr~+Kl?%-eVkf-|wR$YNh}-Ox(7<hmV)7S6qSndwTd__Dgztx}|2$+*ooiqEK(-Oc?N<63>FK4?HIaMFigj%dz1s)*}>r$tBhCsZ))SXjp-hQbsUYKo}GoO{G4vl+V?-0zR$}Jq&r9=RBhZaM(egdN^a`by;%t#O8hm)wOb}$){smV*#w`^ZfWx+v9OMPRd<3fB#E=qARpVCx%^?IZSYjQ^tDBlKe1^+OwlOQ7uB<;5#o_;g%lIPYIi>W^I%99>YSgzd7Z8C`~Gfcpa8?`9WrLkIXZ?*nu^ig<E2Vxt`R=tU&pt*u!hZ#A9B<A~70`W8Hw5K4BEtom|z~ab}&+*G0buCMoZKID+*Las-<{W{3FPGxlKXv~wf-s*gTF!y@Iu`h+{sk`8&dz{vW<@6v$S^An$os8FrpGW~gqIv>1qLAGW+O1Fy(XVA^X&ojPf4-c>T#p5vhHBbht?o6^ER07wWyz*}@I1dE=OK}dZ@o*Aafo;e8d3XORIfX&e3DRVt(5|;DyBeMpW_&hlN3*JvRs{4?x%8^{U{$zFtpanYB?xzkN>1mNSeK}b`hoR79PV^61CPL{meTc){p>B~gmigd7VECUAs?eD*EFWtcLD)7GLato75fJC-W-PZ`Ii{653+6NzhVLkgufkdINyt*f(~05uO1>>E<p6gRThnj6%hChfT&+aWL9@schBW7kmkL>_fxfjFRx`gVWbdryM>>et^^F&L_|ft59?#{E<I=U_+V0J*o36X2s`{Bg}JyZJP9gA=ucv!0Q8Y#^anG!VtT206U4_w=v$JGDh3a^{aGiwcgQJZj+~_YBhCopGZgvqn&gGXVQT8n6s#qSbHHe5|9Cll_C<OcBs<n;2G)I(qb<MrD(l7%N<Me@RVx*-UzEv@sl-eq{}Y2DN&9u*$Lpy`ObU4^@ktBI#5Ni<3a3U(PgymG2w<;~{rg@(ums!0BnGKrZcXyDlgco4q3l{1szbmw3eu=#2yWPp;X#>z^OL+4AUdeYQfCAX#347{W+y#T{-#oyjYtmcJF^>SglBoJF8T2KWXsumiIY89Dr45n!}8*2{PxBqWs7z*yz~4-d=OEmB;m)yODvjy%2-^lD$DH`=-)p84{RSmv?r~zqU}iJx;=Z;=eAipVZ#Pi{X|)>Hx8Y)oO@Iyk;py#bupwW+!w8W`fz1?5RHBNO>nmuK$k-B(Wrt%6SpbPR9CI~y@nFPX{xArxi!dL(Z_M%`iuf;BRG4!HG)?VP~yT6=?^PszHWz7WdPXC-hiUCGm~CgWAdku*Y&A}IyX^*&M)Q)>xavBxB%~bmCB3c!tl`W)KW%HZ=1@UYB2ivX>id_sGfCip{B{N!G3R=tCIdY9^>OQLQEFm`+x~3EQBnP#}qBcF97f`7lh<vCb*AeC`d)dO!<u7jTazss7acO`<%#a*NN<Am6s&EHBd2G4(bPbb+sdpd~!KvR8&IO5`z*lG9lB5&blo;<#w_-RzgUw4`Hcs-K};Y;0d!MXIVvY4et*{Yb_9uWsALyDVnXxx>)%<uC&=ia6Qm(DiK^0+}QaG`EI3Q)|E!{J+zr3JF%i4y1cj!Fev`D@bz;r&KfVoTps`~_m~C0m>xdiwkp({QWLZpVwOHS3$tIX25h2&?uniCC@9(?zzm4j*83IfcO+74o1ari*+mI8hxi`MFemCaM*4Katreu!5h*;a{Rjv}J-uH(eSfqEHP5S7S|p7d^8D)dKbe*knVYg}Jh!coq_pBb=w?Do74)(-5l2hCv$|NNyXk%jilcBdnRL6+Fn4e43xiLUy)_1eB@G1?J|L=RP9gTt6C;DZwd{~E&{P|X?7~q~ZEQ=(j#uGsyy3^xcSAB&{}=y-H7|RS7NFLPs0xa~6LgHJZ~k2>AXBB+Yo^LRXDSD^&s0F26VNXP&bW783vEO2mrBvXT_qlSgH<^d<L^iO*#zi7O_MWq_sS4k{_@>2aU-julya?F%+7bdh3H+h@NPA{!)L}iC*sz3J74Rwe*97x%KiB0CErp*9{m+D-RV&cq-vkcyV<9`zD4qBK)ga3i1aIEpCis(dkEZ?Da8VG4Ra_|$!~|{M9Xwr5_38s;=55Nb$++k1iu{jqRj-je%_-BmaWh-1Xwgg&i?S&NX`T-I+}W2d1;!Fvg8Xjj<{?#0*i;1UrMt)YFFB*{+Qducm!`|QSCWb$BsWrcoOJ?ZaaFA^Mk7Z;rqP;sz6r*-9_C~phI4uX;G%ErYD+>9QZ1yp(d@Pt&strcwM-}!y7dF6Do3_&m#prt(sm~7fSdj6(rD0?FKjupJ+in+#IApa*f>BGRz%Hrc~6Rkp8V@^ZhiE??-&-FL;o(PZ}31A<DG|5ysGSeeJOTuhJpIy8%|h+}Ywy0b$;Tib;k_T+F=w#{EP@5XK;NS@AgVS+eO@xfNaNlE%-VRPu-er;qdkh@45K&aBW!2|4(DDLdeeL9eK5zRN9^(m?YU&N#NL7Ax}Cy~Md4lAwQUtA7~iTf+oMfzw2bz=&}}Hohpx9FmM5b%^Ev^{zd<;Iq6?%whS=yxZ>X?aUW()%`v<%TGoZCqZa>?W>8Oj^wb;W8Bwosfvm&+_$P{+Wp&^wu7T%9HVY$9kvaja{F7?!WnNfczHXW-TCRRDN9BXiPSx2#47dxO8?Pz8h|*ToVF47=VeN>94px&eK~Mm*iMB%c@{`ln^N%9cwQu{45ZH8HIC|pWs^6NK<Oc(%!7#eNb-RX&|$9J*Y9Xfb9t10E(8<NXAC4v%sTc7hCZ(`?x`V7;A-m!7|NI18;J={1lF)#%AH{~OtQuTpL0>Mg5c$3moN~rhII6-5Xu#cud61*`25AMfC?J>F0UfXbB{J_8ElZ}TYZCFCG~=o&GONv+>b&kY=w9v<IH}tc1>MCa;7XR=LcyP6}NC00>^FUnW#TjnKfbxT9J0<Cj{D+Llq!gZZga!oE<QcaU%7R2QPVuv!P;AH8F^43B=j>@oMaUD5+6Gi9ey!E>ZL2EKqA<6yq3H7q@MB{U*+YP#utLuhXU_wi#Nz8Y$mwFoTNEq>qh^Oz<V9_wJFFpz#afyenBekLNz^KyryN<$|>S8^f&WT6R^`^fRO7032EZ(oZ%XW0R*8ee7pb#sEGEQmJ2vUVB>^lq+K3C1F32$C(Kg5Z?delZ!vijbak^0LdWFR0s`4;}#~OOV~$FH$^)Ri2TUA;J-^{CEi~3qm=1$aW?IvJ0ID+B8IF;5m;&_Nf@w8LV8vfBm+BBMiM&iD2eCy{(#p8DfE!b$kaZ;2l8BU=@}9^f8D-Xr<pRK-mZfY^st()PAT~@MPZY5@nuzH#55zHhx#4Wd$7F7<MPI2KR>=dqgX5`<{y5f#?nb8YZQsUUSr>nzEcq2)B=TTe;0^(bvLKdeDNm+NsG#pkv>DV{1%@OeP6FY-vrW@@Gc*(sYub(JhZ-539qNPoq*78_hscKU2!<1Iq5O}KGQVs)0n4~X(H3HtX1eE1<Q=xeYJ!ILe$!o5`3T$MrLbrj8(v!EW}XGUYlukJC>$yvRA`w7>;_6AfL7s<DRrXbXpo@Ly1XL$r=pS#1$M|2M+;$x+a>q*$smPh{rnk)7TS0k2(JuKblj?aT}VGjv>lLs$}r3tOTYqkmB|<vz5exC1eMTwe+%I{j(FYoxzFPR2n`fpJlc03RCZ*Zs(a#BI?*CAy|h64yv19N0ut26~ctiO<>WD+jUe&GuS9;#+Q%BOGQ$R9fKoksF*~A#)Q=dPNwe{X#6QLTax{x*j-$(m?}}GKQL%34PyXZBsaO`Z)sUtb^gN24b{FhFRUS$v9HZ*k6M@Bcvl3(Rs<?CwKql3Os2REKmZG4291_7K%rsPUJZ_aX9Z5>l8rEf{s8%m-obeE<LgfDc6IOf)ZkkTtjO-}osr+2gt|YHrtpHRnVP8rQv;I&UIPq#Wu%KEmvk|l>xWHmV8}bFsFWglbiq2?Px<288KL`z(|i0#W0Y3D=P<c2VhH0~9%*#TXJy3*yF0hm#YM$UsVq=(g>DMbwIY4aB2gFFt`Pkg`?Wf$KB*dK7xAgcqiyNl&W;p`{5Kg`=cc@_>V2f%+WJNg0ZWRpYZB5f1}TtIsn*h+DPD1=4H+ZLxW1_MgYOmm0EJ`c2cf^|&{cN_r;86-^=U_F<&zKXgRUcO#P8mnW^D%hdq`Ck6#N`>rfcv`M_IR}|ELdAJza8m38zO3MjRPRriI4d8X64eEFp`9;ynb_#@cM8dAUe#!)=7F`I^us>3BDr21|ZPg;E=v9T%QZCX!D0&q*vH^de7}$R~M+3g_4U>R4mwa<-fdDW&!&93h=Il_bO0{FZxqm^yT!xpOnW=!usOrlcrkY#FZ$uTiR=deK-O9Hnt2E;5h@A2A&r>a43TejDmiKFI74ICR&Go|O?b8Prn^6?6<w<8!|p0_&Dmzg=*%KGLZ=o$A_tvwVwem}{#t@93)EF7)lbgo$Jw)nB*sFH|T5p|#ZKPwDeT?@Hgaar&guy|$eGqO7k%3#t8gOXvGnD&^NGtDF=*`yiARdT4?!Cw%+W>$I3M!s!p%k90nlvQ9Qeuhn6k@=*%WWWtiQr0lvxP-9K#-aDCmLuTU2-n&ME=w7JT?JZp<6AL$_VWO|gq9`q8w6Hthyb}~8bRWHDo)1#*!-INIlQO2R%w<^=Wa(}d!O=Ji8y4#5kZwox8*ih2KN}$dWrBcdBXy0kQcvrPaKiq$mj~k~tv9d7B``s^EC{F@5`hOS3_#O-8JeQuip?F{@{X2`&e5vW72$twQ9Uh9ubN?M6|WDAX0b3ZwE}pOD3`E5vc7Q2%aeUr9~zd2Jsyt~JsvsX^sq(uf9=_CH7fq)xuo>*dOGp_`&GZ7#epOKgDkBK2Q}q2Yn<_BE{6lC%e|Qf-UyQhFenQZp^4_P?gk4E>~dfj1qLW^HIS&orI+77-`1`W{Pn7F*3P2oF}0ANrI`<phK$F=M9b`I8Q+cwo=g_dlLID+<0g{@M!Rluu@Ir75R4>1#`n}DDFuP|JRRXInhEVx1Xu(h&;+v$*Ac@=!?2|p>qs4Tj%R2fN&Aw4-~4O3w09fqZMaxQ2CJirt%heITqnX8U;H2*oU+pEV$%C)?Nv}jKvoCe`w69+&i!gJMu6PR<;Z02CTVO}gLAV;V%~IETtPui3BN)|f`mIsppT@#EE_67&Y=jx@HT`NJT%`0{m@q<`q>nhR$!S>X;*94Wp<0%0>#hGaA%#{+30LH#K}0aU{oPp(NROJ&>y`u-`fdgQ%?;R!{um=2?~7Cosi>nC^{bw5<FM{azhpt%>QvuGs6!kG&3MjC*$+!WEc8#;j^ov)5$0**R$zLh6Va;+H<)ePvvu6cMKnp#g#T9x51gt`@dE4;l^HFAAWDzCts9&eLgB^RhP?U_N2Wfq+bvO|AMsP7rw$^5G*V0TAoXUu{zWQ5f4>e>w~E(>yxQ46?TCx5d`(lAuh&M@dbjw;CHJTR+|ei^j~PdFz@H%U;NMI7`g~P)j!1tb3dO8p6H%!q#_tf0!cJmEEW%@^7MlUQ`ZC$s(K#jxI7f7(w|CuDmMasFb_O1=?BoKFX&=vup0-uZ{8YuLKrw6&!spJd)CFK{Pt$sSH;$aMO%d%gi}_Hg`%5!>JYrzH9@6;t_Kt|H<Ed%FuRKy4EA_D?0GbbE@xa^{B=>+b(UNA1H0}!7DwY~nv`|Enc_s93Gc^!9hq<|vQS$t$6{TBrfF2f9@eQSmu2j9B<8&TrWw1i&4=n(9r;y<vM%PhklxkJkK;+`w1~vL7)TeY2M?@{2M;<x(ltR*xE^?f)A>6F2{YH-NE{FXkf|b+^th5cy&7u~`f;`QhVEE>-Q@-<L;`^<uC@SKY@|ztG1l1CSjSaejhO+1Yk6E4gh*G#l+|H%SgdK$6OjeR96^GOs=khi56k2FT$qkl<~j_jP+?+%swmuT+qk;d2X=A90)3n%;uS81Ox2c@byzq{jTBlLomweh<#>E?uzb;0op(J9YKyBupZ2IY78X<2Rh-b1utI|inrKi_Xz(0kTpTS9b+M&xUZ{+JzrPh4^hATE&_H_2sVvRZ%v9ctdGf8!-0nv+E_brJ0dO!F1r(Nxy_2rx*V=JPkxu#U8-{U1B3BlS2aLC-Wh33D!8xaOwE6V+MmqM(yL4PGlD|uZykz_d@8)xL#tUVDz?Saa>G0(P3>DtvQr%f+?Aa!LfQhFK&ILxAnjJ>F{4kofb>v%sH2nH5qYj~S+jBZOAH~kMF4_tyeOcwK5Mmb(u*QDr&%KKtvG@(?#d3O?kM-lCfv_TVhqqErZ#|XVtF+WkZeQe(E2!`<Qj0=-KVdo~RO%NTi7Dy-JD6b<`Z}{ceQa{!0ps=R^bF@d*ktRF?`n<jAKK{uI?hgOJ*TCb3(AB4GfMaCRezO6kcilM(q_?v)@6PA{-I^?5%zn!;~WHg{B!;NPrsej#cjriiL=(?a88Pkx`fW95WT&n{YN#hkFuk_`c!T<3ubi}J<~wMuhMCJL$7#r>eaytH<}9#O@y2degp^Ig>`z{dZH{8S8GU_NC!&kt4J#EFnI_)Mo6Qa@a;eRoD*vuCX_mn4irg&Q9@aXl=$ewrxgh403nIcQ9BUoS~fjF1qysaJfzd1ZUse!74Svfd#{t2*}Vn{<We9MgoZ^BfDnqCVHAd8*v*KjTzoKa7^jnQ#4j1-xo9_ZK`30tkx5s@6jKitKrYAR9EFDC!V=;%_cBNr43D9&R(Veyb$UM@kV=$rpg@W*RVP6ElN?wMhC@ONC}2ZF;lKqX4T`j2T7Ur`2^lEB11U01lN5?Ct(`N<Xs2{qr+sloE8}}^pM2|Rv==182IHg;tMz~TCj9F0<;8^3C$+Rj`Sl-aHW>|PeQ;Vkp~L!qEnqa22oWR}CUE-RN?D<-HcIOstF*Sp=kooN)y7$$TicTbIDOVhYi1&8XF*X6QGCho)o{%iq(`eapRz7C*1LK=`S!UxeUcUsy|zO%dpBU}khfgj1qblXAJ^jMzN|-C5-P$lwKWjH#6h|t5*#!PV=#ZN`>7~~PxYCY;0I||y8~1tiQ7O2BG3T}P=HGLx=J{&==}0$q%8OsXS{?j%4k;UFw`M1V?XpQUWakgh2e$vgzhvH){GVP4&!qiW^%mi$)mjI@aWSik?lW}KszhPZ)+>HFZq9p+xp(ePq+TD<XSz>m&A&scG5p5wpQ5GA9R3kc7#9cd-buD)=sKJeXj8Ug|y*N`3j|6lY$zI_F{F-qI`UikkXEI(yy}LD^K!hOGt6(88xu_(Zz8%9EWk3iwV-FzvMj!^WgJ6JPG~pN1I0JEMtvigfHRsEG~Amk;AcA<nwpxRnFUK%acIipHNc%$$GElFPEpWI+XTdSIKU>ewEQuZ;t)q_4cbH8usU>VcX7Dx}=SPVI3p3h0CM*OU@pV_MVo(;e5qXViH;`;f2m`t;WLNkAd#skN%|2R*x4L&SWwfNkT!_YDZ`_O?w!xp|Wm+J4eEU!L6~p7#PJadVM*UbCKq^q^=^Gm|_l&l*!DCb1rs~(!U79YQ{BQkEX;Y`O3RS=w;F!ro)6K^~npC6pVkf=)v>w&i6$VC_EwrH{`*w@%2ZSAT6i85D*I_A|#ZSfPgUR2MZ)5fS^F)U{3g`jCM{)<qJjlXoOG3_;tDsh3K>{;hZ&6Xse{s-B#K^?a%jVUv03!0R$Lld~;HN=++;U^(~#1KCf?G&N|=L8T~7S)x!BxzK63yY2nisEsPR=wg0hFX`iIkMz2ocjQ^^oky`p2CSk2{L%3qgXvszVy9nN>jO1Qv%WN5Q?nVWL%dW;{E_zq9>8>nr&=L<05K%-U49Z&TaYJ521Ie>|A~ruAphJ|AcD?Ur81BK?*d&#Y%~^Z{&uUW{HWsh9%ELqAP}b{5!3ozzI{Z1AdJIVM?i3gp9iq^mK3U;(a{Alo+(AOKI#eVNlqD%@QHo-DBNSELj15b7SBirL5{U=>KmrNf075dsyghHr+wnHM8CZXNXu~iYJxw6jMNjDo4MSAceffG^NFmo<3X$0Q`)J}CqphIekO6K;6taDzdn<7Jf+MXHzI4`3N#CrSa|{59dcY=`&q+!zuhywUE{2izi&X=Y(%9|qQ7#|_x-Vpk!W=IBns~`oBsRF~%TxPRkxVIXdR9jHF~Uz7Q3DzbOd76n@)pYYK4KNkS${$p;f&G)Ch!wQ%8&h)KJDo}>0$k4Stj8ut5}I;sxu73k(ef~J`?TPA{|}X_3%fSqHyeU?_LV@@qq57800#DARz&vf&%15fFKcS42I%{Fy^)9NV=hrW{?eI3k-%*a3w?%y9ngM8e?R1kOh+k5ep``3G=5tJ-PmPHmad}55IYeG@&gd&W4LIOuV@v52FhyCh1OZ&~yl-IT0P&1H1vSe5f>7xh)z2005u`vp@hG91=+c@@O~~NuoH<lpiF5NzzIX1=LU_7!mOlgff&d${^wh3;=;(Gzb9Adb0GWr8@_Wx4O)O<{eo8C;28=vPb4r^_XjxLP}zxGKVJlE4fd{(8N;r@hKLgW7!4TyFqk({>fdz65cf`+C67jlX9^f347EB?_TFZD@YGmTMZO|xITAECmoP{9HSBRO~6g%q*b+h*8#DpuXvj-E-K)EGR7etnsUSG<YMvxdcY8+KfnWOiVPu7ofB$;nRm%0@&Rg~Q!~*K)iku{U8i!i$L<gS6_!%bfHHNbL1hB{jlMz->o}FQ$p<1iTzxosK%gmXtJjNHfdW;Bn%uu(Lj5@dH1O5AUIWEJ*D#az_@DByT?VC{T`E@I$sW3Lj&C9yUqnTEj=^Nn)(rS81vm8^n0q(>%{}R*diE+9iXS(LoRkgVxJXfQ3H{ALp(T@Gc3aI96en>J4>P%Fj093@G30Q`b73!04TgYG{JN@oS&0|8>Fr747Au!zgi04E5TJaUfG6ss@x+=Qibh)(0y_T=+>hlT4+^m5WA%=J)kEH08hcI-ISw)lVO1%$%LH;WGMoyAJ)XI?+BF@nh>7DHlM&w6lQIT+!K~8rHXig?6X@82*z<9Blh=`Xd0i`Yk~r>RhuRyVB2|&DLQ>G|{U(8O+J!?T@%zBsuR8gk$IR%4R)Y{0I)k6JB!UE8zWu)?0k2iD+Bs7+4OGI#WJxwf#t&f_QcGqYd;Z58H$`b;=BMJ!6ikrOT#K#>Ln3v{LQM7UhgKuuDi&*TW}?uw>WzjBIgPL~_jXop6|Q<Zk?5ZOsAmrR99FOYbmrYp1f6YPF6S-BYU=Iunxy*MraF2R$^EE4dL@;z>oRvDB4R#&*`R>r#QR7^E2+$yr46QW%pmPSJ%6tU5ma*B>oY>)22<a^LrB^yYs2ES$&b{lkrtV7AFdrGXD%lIjL!3IAmePZd3$okS0mLHfKAEY`UX7Dd#_}2w34`n6q9c`@(oAWVRt=9b;9U@Phk*v`1p5e6Q0XL|4eN~fd}>$S9B9aUA9uY0jtjC<ep~W^4|f&zy+`-j>=TisI*_3shWy-kk1ad{fx-q(DE^$j2=|i9yL)*g~KzX;z9+L>ZR-2c7KDF(#6w#WhA8X6vx@L)w-Q%ycaDkt1oD{9`TO3l=l5`f8#g6HN&73IEjVF>%pA_Bg@UKGGUa!QmUR7PucOlXVL3kZy5^-&%k0*MK_H>^=ljmx;geVss~MSW_$actt@Ajg8HNbvT8tmknnRx^6d|m%>Vsq1NnmyEu4ce|69zcef9E(uF$&>?A$to%i$IkCq_4aaAb|N*vvc=ng)dksN10o`0P0eUni`XrcYx+_AynVh(djeXxo~c?=mh;3H$38m-$~Y-?kTEB*0oA^evleILIgHO|Ql&CBk$__Q3<<NbRl?IqN=6{~xWQGCUB>E`uRnQVbmkE=DV5_uZ`%CR30y*LdJ>!v=r3l^!b$6!bSod+2vy8bC8=xKa1Tcg9><FRq{R(pVAktxS=gW%(nK2^WVo+2cadMxN7-Hlha+>eO9OI}YC07gKOAczh@HxSm#77(jS@zbr5KE$?XS8Q#HvjU#+_D-rzHJM|3O#=1R44h!|Wst+nxYvd?qblXS<DZ4Z<oF_vJSD-d{APNRlb?)9bt@z+3j`!3AlIzO~ogd@ReL33(9LZqm+O)OIs%B3ixR-(4!6+vblmRsUch!Kw_b44`<UNFCwAT!(%wo*o>bnJK7#g}C&M+`|q;V8)j%yEGDuNMuErAepB<9GnsI*2T8MtT@7zLK<du704VVSVEsUxtY2|+Pl{xx+5-JInZ)&GiQf3)g?45Xx44Giz-9!nyZ{_y)880DES>uvrEQ1brA_WOUQ*XvNM!%`RA*ZajiIHn1J=n<mDg^@1lG&GwbCi`nB;&y%|gt&@aKQ^f=>RvLuw*mKhMy^uYT;B7!0oCV<P@8(+*?e3rncMpO7>EU~(2W{kq)-Xmg+hQ#rh(}M;^#%rTQM`^=aM;QapX~f4NOHks!!zLKlv0pz#M$_OR>~A1c*F`<fcQonXdB>S1AYNX&-0@H;<r;U!$O2H)d*$uoAdg+kvf-WfAF|bEA3+r`#LSm#{YI!s@7EeY<?Q39oAhRQp6x;*;C~*AxebkO*!{_PJGsnFZut;xy+vMaJHgdJHV5CdZR`r<Qa-Z{qnzX!8`+tX8{zYa;MPN+Itx(@P~f<Ab{s!;=v6@fEQiFA4sOvKr^lhX$EM_x%*N)BB8WX$l*UaR1^Srfhkymb2@UyUu$DiQU(0#$Kg_r1lSlT1!(Dxh6sd;iXXYF${i~NxtquR_E!S;>+@ip$B-k7)7hg%tDJQ$bKHsy1St!9qGAJa}5#$atKg5^5ap?PN|q&#e1iC!Oq6f-F0wLeD+MjJ^qew4R(b3CMC}zBYg3Urr{p!Mo~$XWI<nH7yb$9Gt~i|2ykOAqMcUp)2G|i@j|)&!G)*Luaz4*h=ztQW6C9mJ*+WqZlw&UKePLv(hVmbNIoG8A8l};^>IGbR5bBLa!>UnK-w|5@^lebu1I})UA!<NN9&TIO^|__jtu?A2Mp*ZO^h7N)5N~%;F7mm7!j7JH&n@0^=3Z%HW^wzc}+W;tJhHNxM9CbU@%lWF0m<_jg<yk<#*!ud`I4Jvc<ZO6Ug+~7<@uWKXK)r_kWltyV{#j@))BLhA^e~xdq5|H&MAt+gSiCY2!hyOpM2D4u+M!<k>R31#RU7{Vd-A%K<n2xtm-q6m9UuD}x~}NDSv8h%B`fLaib%)95gn{BuM<Te&F*K3RlpX+v5OEld~n{FLouh_2kb<!DZ<#e^Fpbh*HOke72sbS-zdv)`g`ED!^cOt|nLlON>1sL=%s();<MQ+$1Wpigz~xmkNadj1}<dCMzcStKlp(k3Vz-_d-kcr{Dlkx*b8Nr3X=Nc$-%Y<G-DVWxn-ahNTf$Ik);<j98(J#7xd)a4&Y05DR)MH)&D95`36df*HX30xAEf!^&u7@97oUV%jT&cC{M#+*wAN4Z|fdnS}rMu?~iQpCNp!ww@dq=Q1*H>a<S!DUHcT;bk&lbVx(W&&12<W1iy<<jWx=G5L9V4<8%N<leQe~WS+@-WAPk%5XG0ih}9JNxx@upp|0@k@B|%OW*X8BDBT8;3YhvviMp8+%4^lxb2)O-~1T2r4yR@`cbc@m#0{DOYWXiwE+Kekx+2EUuPyew;tw1MJU1nw%g4dd74dlrLl75L}JmZ1*Qn@}j8f2h&X&0uSwJgP&uF5v*HcW(-IDvqBt6^p!C7%q2$rXIhSU5X*`Bj6#=>yLSj+U^L6Sr+kqU_P@87a1sTDPCC}7tInN5+DQ)*?=}kFGcxWIT71T?{ay%3ul;H%THONzvKlDL?loU5X1yCwDJhw}I5a=s7y4tC-dzq)^$mxhri&nql<wiBUCJBQo<n!id>F0tmV5f}HZ5=nl~r!0P0ZIN?rRA>?h&`NS(H7y<d!ez;eeXc&fWE;vGvFT%dS+vZq9remWh7D<bF9~cfBUKF^p^cZh`m8vg~s@{?Vua*58KY9H*oqvYMs6zM97;RO<;+>|&M5pTwXKO6N~Xdyr@eAz&!2<@fAxHwwLp5V=4D;SIb)PD_#Zsihh??Vmt^l`N?oyeC*be;R#MT%^e-oz$}w1P4}GMHUUzLc43BEWu4c3I-{vK=j1ZH4-lX6iL0+G6i&PeId|D@CX^QThD45R2SJ$xjLchAKdftwU%qjx#eE6nkflwO`YhL7Ve?%#hAi9Rp*5_8wZU{XL@aOhlMO>qu=CAo65|3uj~IDzi`8hLU_dRZAXG#jl50sLxD^_!xqJ})L8-XJgNN*vcD`C^c*mLfe;lHh2AUqI;8)7%%OV^cA-m%|G_P*Nis;ew%eCQ^3hTAH~aRQW^8UKP*ANJ1(MYsNr5PAdM`WbgS<naI$-)fOB=5o9UAL&jIyGnS2BC+w1qP4wU^Gml;;^Yuv>+a)QVYPT6^7%uqOqXtejeh=?q!|L1eW;w3sc$d?)*37ry!@FbH9jlSjNg<v^cb9t${JfZMM|TcAb0Rd|X&HGtb=fbnC{WTmU`o9j$gX7t4o_89Ls6R@tTdAfN&PX{O*qAZuLFluacw;P~N&^PSFpvf-ht_L&)rTSto>RJ8X{pUX-WSE^s<`;kKb0!$)19NMMgWNy^@VfIU@ho@tVP*$1z25$}TCGdd0uAf3SRTs#Vmhm4YSw-uRWp5Td+?)-Sa>tjBtNjJPY@Iy`Vq*X;odlON4A7@VLMx02FLi5r<t|hryJhr2XVO0LGy)eZ$84z#{LWD^~%lg-p+!iYWOqzKi0yHAN5E289vsdS;IAPVbnpEo~UR!!BaS(fv%ZGTE(IJ>(aLo+6hx#qk|f}_bBT@NOWP3vQ}z0!KbwE!82&fj=%v&_)sX2<f}rE88(raHe(Y5WpTQ{G_1iS%qv+6=LHE{owSQQbwRGsFo%L_b_(6-A{`jaX2=s3NR$12lbu@I_@ebRt$_`k|7y-${HxQN*0VEU?HvctqRNz7u_yqnzls}56Pe)EUQ2>l+nD^D&BeC7V@yz!e=y39DX2K&oNWRW5Wy|A8Ez;MgA<6qb<Gv+!O>>Qec}~R`RiEGh4%2#{(sWt{W{o?J~ohDZhr;PtZ6EL@XD~KjI3pP`}~ek-J+NkJTt8WvOrV_c60<J-kPIhehf+#LwUL*@?L?VeLQ1{(0zAYjIJJ6M9IqCffjLI{`L(AMTsqW)B`^?Jnt}ydAx1)jd|yYL#4nD$K3V%ulrd+IE#f(S%*fiTWlc~gn$_EBQ$xygNF4uu|eH%1v7x(duMJ@r@k<n_vxW&oAXU7G~~7-4-W$O+stgaiE<T`O+tl9`9W2SqvMkf{PlHsQcm(VR$>-4Oo8=wH_(|)f-_-NN*`<@z~p%rgNA0*F=$Rl)r3*48M@;@rWV_o<q4`05=yGCVF#lpjvY+sNE6a%(KQq0F|x-<qm<@&w<fO<C#)LO0(S_*l8Ki7c8qg5r}HOE9KpL`O_4WA1kD0+VikA?g&Q6~F0~13L_{t7M&`*er+wq4(6)0k_qWX=FRG2TwPie&`BK*#0Z27%GkKvtFnmoqG*ExbkWjvn+pEKgv$rLnUSdx)>n6Hz_*Ruc*zp{?4iQEL1;R#x`ihjARrxBiZY33`f&~&meH$Ti^s$=OOW`{`A9tj;G0RT>Xs~T<VZG!fo&MlBT67U-P^DFLLb<(on|@gc4^AP9q|hw^Cl~j=K24E#GW>8()TW;2w17R8({=IYF8T#55AmDWu?35MoCk;yQci;RgDk59_aL27PDpo}>`*}=A#lB41IxYJg0NjH;k=W(-a;7p7OJ<9kWDmE6N563w+;0Jh5^9i-c)50p!Jr)+$MDYE3HaecuKsAeHMPEEVy#~xyKig^B4LV$h8!fIiNN3P^H(OyQzUaMuJ{oNh`K)YDrUQJlzzwO$?d=RetiYeV)6p@T%{~t)^RT%i?w;e9Ac#1IH_90!H{zdB}GL-V74#nI7|gA3+Gb-=X&vG~GJ@t{qi-h|fU>2|r;Kd-oP48yY%ZEN&?0K=T#QBA`6-n%9DrHc4_0CoX{Nl&$*5ncS&u?(YSb3wp`V1AHs$yDBscB9_De29BSoQbtFipSQ0R^h75v`iSfg-3AImwZgo18o&PN`gz!0(_^e?y~NoFlIWO4*ixsu-E5l36AL-gv}*>tr-jqR0Uw9S6%^J%jF*h<v&w8Z8(A!2iQg?oh`R0REGc#ZK=0C10{@4-$&}M+{m#G!e{ht{QgX#i_?QISkXT(eO$f*3*jV+}vD9LSydW+{fiD&VUgn1LqtuWStVb`y)*P%#vk*kCo{S!>w!7iR`4Ws$(s9xo>QTM}<`bxHQ0xAcs6H4U@zSQ8vn)BgxGvA!PJ(TEbrOl2u}uy~zF<uK8EF#<yY-XE^@vVltS5=R7hN^skbbpIP4~R^^zELf(++QoSUm_}ls_5aBUlkz5mA_tKy%BALRsrj=mZ5q-HN7XPhFU;M);aE<<1Dk?VxfSA<2rE+ayS_Wu&ounc(pV!0<CESm@=`$UJDJS^E<dM`KS$X$FF*%dB!4jN2i0F}Etp#~C-5qdKDe-MB%yCGH7Q@&8o_DQIW~-P|~X@f3S*tzbfQST3A#E>oj(_oFyAA`*WXB(oBx3B{k9P{Nu}OtI8UGy?QHAVl1PUYtG$AgJj$nMTBf)@>k8FVVl&bqXYnAbF?X%nKP}SPst6owS<kmKs7|y2>7V;yWDA6!UGmbh4U4doO=7y~ynb0=LzKJ2MrN52dZ<RrAjLU_uvF1_zZ*hb}u#h$z@N1Q~*qXTFF{o~WIpTZ3<COE998MV`6;4cwL_Dx@zHf2Iqp*aEHD0&qd?U5&9W3d8)Ppf&Mj_7FiiK>CbxH`P>*R1m+K)e`mH|5gq!Kx1#$k7_PVN?Xy&o7Z_{igmR`YnSt3s-VLSmzGaN*g$S(8-<v_S@e})2TaUP4ombuF-b=Zd45tU-LGgl&+13268oCD#=q2^DhZ{s@)(;I?yz+}Un}wjLd)WUFA*KnCHH_{bkmV_UC=LnO&4V&<PiiXv`a*7(nK()1g=2Q+&Oxf$-ZIio?&BmZCT4$x02cnFx_(QsS!|%-s(Owm*AA5CtgzTY@+S<ux3>lJcDF--B4+mxd8M5P*MfjIZ~ip_33!i8DN4J@p^maF}Rsn>RGZfW@oHd8_QRwPmd7%TFQSWG<UMh=RZQl=#jEWsefeL{bLEYchsLtW0~SdsFjHxfiG_p60R5d+EIDTjg{i@*cK4ReUBIzN^+xworooD`QTnCcwboJ`}b0~Vj~tB?xPC4q)g$8;Z)$hZC9nI6l?dx=;;w`iH<edhCY(lL5v}Kl(UU@ZXREwL>9!!z?_W1Z@@HB0j9q@r2L=1W%ds1ke2iYNR<Em=x(wB#ewFDIQs+R1z;ZFD(`xNx%Pi{B@|`1V=r@voN`5<-YF23xQPaNr*OdA{((_idGso2YYng)9{>opjL<Acnds}EMFlexg)XJG-oanvZSC-JrL12{v-TS@a`cDn{H5~p9^z(~B3f)`l`hk8%#DPU>hnb+@c2X!#WW`bxVnz^sHgCVoHEru8`R#ZQZ$*Lr4?Sf_fSt|vS2vPZG$^;V@*H?m>B97Y<5!wcIIo{D2Zn^HHv=tyc^M%KAj%G5{&W)r~W=+y&R8xOSVUFY09!M%_P7IVLrtXA0x``Gx^KIpqn0mK;<?R7Mp?)6Q1&6of`ndST>u0zk&v5qVO#uj@2?w6luX~Jy#lKHN3&OQXWyLEeoM=RS^Q9&u(m2uRBIrX)#D0NPjEafK-Ph_(ug|*M57qHd^UFpS{(|`3+hlaeKajT6<~w1Sl}Y*|=mbutBkOJLnE*Uka0~i*ZoMgHYg&XoHx>2%xt`xBNlvcBri9Kv@JrJ*$ENo=lM4&?E?EP*zqD%KWq*I%j|zbo#!zf2J_n^!5XL3Wc*#;va#sPfzcKgC*r!z4kYcH-6%B;qYXBon(D9Zk?0u>?3({(rV^AC9>IFprXVcl?_&RUQGd6?~=LYO7mhv6NZs*1Rcfe8!$KQG+W;_`@c!YxZE`^6W|w^x;bCDglU_j5cwrE6I3e2OLG$T^FZzM-stw-xNMRYK(bU4L<rM=YlyIbh<Wk821)*;P8xeLQ4n6zrjft%peNFUp%O@tF<*RblN4sy%5F$p4B7wm1#Gz|A;n@YFg#c&H;3CK=0{wLhn*}j5j8ZI<T|^`xQcJCzL5vq1u=ZWul&C#75D?kETvk96@AD8U{aa4zYsBpOCYpn%WT=SnLje4Gzny3qSR>;05qwAkGn9FyLJAz_|ZcF@67i%h?2<c^b%z(wQA#}6hbW|E=5KD2$tQD-P=hDlP~$IPlE#}NA^k)Q*$LyMcZQ>XfMDLpTLFfP|ra=ER6^TUkLc-!w;xKU}b|S`Q~X7kB;conUlp==haXhHvI0<g;B~U!AXdYe4r<`&A+^H<n?QuN!y|`9u&@i#)R6Vm|06LMER>zkc<cz8nqiY**%*M%}F<F$QPHA5_qna&g`>9W1whTb?0z_HfeI&0xO?V%6cd5PoU_Gl)CzWjA2;#-Mjr-dPrG8U+gdAp*N;=qC~v=&*F3SjJV^JxP$s#A@M$ELu=$n9t;ToH4rVNu!=6*>>UmySaI=F9P;&@RdszK!2r=I_w;zQE{F-rNIm1$6UE>GW4q?7zJIB%^8752jbpV%nH41r!{=9lE~%)U?OoJIR=jP(;%_$n-~`Z4y?BGPeOdnklF7p>FyqvB(Z9tYwFfF{$2&gJ7UdUu78v0ew{_h=*I3RMOrwI{D1vBMOOz5{XK}$^79yIuy&39P@F`j1iV$+m(JQ|+hvMCEXo?_&5~-sN+{dxI^!<%UzuYY}h(g8>M+ZF*H5;z;a{rPr?;0x+D%wA*6+TVoIGtvP^k%bdMl3W?B}6L>8l2nE#}69x!2C_cR>wsT`QeurJRxj>e7|j(<k3HzQPN&&U53n!DsUW2tl_9sP!-illW!mHwy+Uw4{u42Coby-6kK_mh*M<p)#@CsNW+KK6glYCNZecgng7a`g2jYU2_-(<#=!Zf2RDhtF$e*lvnmm7)slQvJYa&L<$%LC(YE%3^<&wt1I?Wcby4|_&jv@8uWE9<Yi8zo%~`uXvge-Mg%cWkTo`NN{$E*p-0~-rt1D3FOZ9DBLi;mg!Qcdk_X&vP85r|)@^gmDHLf!R0U2oP-qx;<gH*33SrG?%b<Fqr^OEjxM7{qKcMwL3xk=j|pwo#|hhW={W?ltHa*c6p4lCazCe|r(dB-8j8K*j2?12%9w9qvGs)?x6pc)<dEbWjmjS@An6^_IdA7vf@?|%$(lYEA)>ux0Dmy|p?sk|TcA+893!@csFJfkJYYeub~<%Q@;eXQ>ETqoVRQVD$6-J%S!jB1o!sw7RU`^Wccoga5hO^v--7G(y=(7R91>wH4Y!3TXNl=UADJEadu24GN>S(9Eb&K`ji=MlJsVZ166oaE%~;pF*!UG~~&_RzCTAC!gddd%s3);t=}1SEEt7lAH*MPx7@peO>rLa-IDIxCE`L-0Il29RDlBJB{vMRCh*f5D|!yxMWa`4R323S-aWC;yVXjAa=L+>*7yH1=Ean()#Rz;f62PzUaW*4!Iq!#k6b!k$esN!9@9IcF{$7>PR8$_6kw429P#&59m>ML_f;nqSwK;2XPp52GMpV2{=bvf0ka_^^T^TxB^#z{I5E27=IoNBhD}N!N_wIgkc+H?f2`o{9&~QG4AYXoz;8bUp1qIOmQ`qDpsBc50>TJ^H`^=N1F1h^5;a9!N<V2-0m^<v*UxaIU8?&zoYn%{Q_U<8DbP>DS^eJ|s}EHsN(g@_-HcYKi>Gqs~m=PFp80n$Y%nM6Y$crDE6vNaJ7n&-gXm?KCsqX{QynJ3_F8J@sDf_#1O_wiG&%nkAC_W@u*~Tba8mlz_NZYTAL0dn^KMry$t6iA5MegV8F@4mW1U;elJUmC)OFB?)K00XAPjS#b&n_wH-uRMct>QVXdL#*l(Xg!$)6UFL&VlG%nVWa`Yh9{~=>$d=aO_Jeo7g0}*ov`5~zMFK4kij3<pZf9kGSK~)RY8|5%^&hzk)1XU>=*q)PZP9Q+jPSq32he=Lbs}!6?WKR8Rkq*y>=3gJY9-Z`a~(FP#_(1(N4@?fX2-qg!Jlyx;D}XXefBR%mwt5bB=w8{z!xCy>W+<Qavnr-Mao2QJI5G#!U*q}$3VJYh`-<+!Y$C=XB3c1WUXNYw#bumDeSc~shDsWR)ZhQT2pRgrQA2OAW{VJRtx`HdIB#F$KOGUC(2J3sGbZ%mEyL&71#|JpDdkP<e<)x9un@T0C+Az@Vz-lDYne+SrGYY?6TP(vp&>D1+~c6N!NoTCdn(JV^yTOq<YtPaewFaN&%gSFyf*kHwA>;u)$CaW+haw(hrqD<#aKV{9O;@>*TW}R#_UAeI8SJ=l%;1f<DvOiE(tO>0Ln%j2&`peg<ysO9=K&1ou{RW?aah03XgPoR=db?^{DHwni~X*}T~fT5wvb)V1TyE-dHRh}p*;8XP4`+!O@;X2=%p6XuUL-MA8g-v`~_%%ugFGo*zkY!1mR*oIaMfD`a+-lb~g>QUS5gY1N~AOSH0I6v1-TL*xV%5dop8CD-EpiRJtdPwL?S`_+0n-Qf}IcnxQ#lH$+5)nbpHlqT)IIG!4@zn|KNbW3!x#Y})<@2}pfVgOv%TdqX@GMx)18pZ6<|Tc14}|Fr@N!jo!KQOy3n4%<fJ8SdN}~`Kz~dd<5bfL;rl9J_SShq=m~sDF6w>7e%pn`@OqKMZ(NcKo0nc!xdxky{0wK(|T1}+v_kc(`(x{R&*AE7RMN?YgC#!YP`#uOn11Tl~iz|Ol&_E`aevt>A@PN`du`t^k@3M*U5NJ*m^}ibZYv78~Y#@IjX!6ThAr{o*TY#nBVbI={4l%yz3XS}8TGvkxpw@=rw*6U`Za*X5Tl)KN=;pxM1R*gS=(`TJ4*PBvs>5D5vGA(Z=<S<$b=Q-<0GK9fUhJA6RK}J#uL}h$3T@t#z@9`cI$nT*&_}GN^Xr5h_inOI4>ryW#~}yG*+mdPPCtX*W;y{u`wHNvqm^7~tu5r|%-jd4jeSJ%Md4NQibMh)N_fD<XIs0_*S8#SnK&SnlySP~!>Ah5yx+b1A=#-GmLjy*8(WT^@5_3y8j;h+8hspyr+@`RMV5s(-zpUM6O&m!RQOKb#=<0Hq&3MkA$pr1OG(#tD7Vj&CHWr~bR%uop=K#Hxm*>1Mjb-{)>t9G7lY4|mQb|D9*Xi2iL71=V+q=LPEGD9m8WuOetth-r&L;;4p3UNO8{kX<cPxp;a*S)VXA1mfYIvReuLUO2$`G1HLYcSLBrTR@-QeE@T@I>3LmaL{MZHTs99LF_{LI@0zJ(~+2qlX%bO6iYroPDU92!LRG6wzz1~O%E%B-xs?a;Oz3~)D%3JM(jX7`<h(NufB<Z(A3LA{3bD$nWpN#}hZQWkY8>LrG^X`4X-R?SB2vuS)aV=?di7s)~;a*}1t^jKM5vVIuQu!9^pMUv50H=N=mQ$Y{?&|)=+kZNg?R(+Z!#Sx@cRrRpr<luc!=&sQURPk8Z;TIxbvXfahuJ9|2mQYMh-rhgb-r|Y-}FKgxNOHCtW#;VblDHE3$(Snr6Lo_>!Zp{H6D%3B=Rqs^d>@<^a;4o-K=kh6!Z+76=(xJ)&!ECRd90#R{aJ=TxCO=L){sR`Z$<4M2F9!<<W^2o7C)UBM&tn2SgdmCDGJs#9wqD{CGyG(!h*_Lp9r1IB2d^GH1@azC}UK)2=@$yZJFF?P?Q2KK`KFK%MOeOYNYB;a<I7qHL9!CIgfz1;@y6#^1$BoXY9#>*OKhE0zH&d`YtC{WzSmw(FAW4boR`&X9tEZ@NQm^C73c<5nE@os&?{QsucOSXylSGZ{Qs=EeSSJ2Ct%TSzy2$)5-)`A7kx4N%5yP6$x2bUVN;nFJSHPa~#q7v~gS-$CS?x*r`=$|<f?-h7kfkxFeTv#O~_Otc5j7HvkbxN$_mBgLP97B&g6G{!yTL4(yI9Q`nHkDpW{Is@V+?q8f`wch^{A9%#BzoA;yKxb&rw`CbK3CLY2GH)s21@-stAmUi6a=9><U2w9gs&j!-oZRAiMbKWt>Aar@Ci=!9ce6Z9P60N;fJ;+_j$6g$NKcp}Urvn9kOeYf3U2MP+%(S?f5Pl>>(;i0%+r+<Z6SVnPdFPiR?OOPh#PvGn`(Qn{T=-J*sL(???5^a^x>fsGS=eYxX3$9{8|(lD0mZpps-at9aNWom<M9;TMYxQBJl5hl?DzX@0bLGp@us6wPw!-l}#xrEPlXY+mOYE25|C3kX#XGfnBKme2PdR{W!+a4we@Emz&uOit%hD<<{+W<yZjc#82k5DQb{On52puf+1J57>mpK8^)B7&cq%zqF`S0$UdC$&092h@hQM_PJ~32gJ?j$)YrZsaA1&0wv3|?WV8yg(+Ok7Q=_`&hLQ7*r4Sn^DRW^fv;4R8!9}@eg0=Yo@$r;bZnRM9f8WG*d{gbGt*UVd)#ZXdNvxLkc$BGSnj0H39j`?+k@A#?QV9ymdzob>SlIO+DiU<>F2%`2hlyXRBYr##d080w5}Pb=PAP#XY)O7e#u-b63Z`GKV*aTN_zsog?>3}`O{YMqSKyhB7J@+R>LSL1jT7lx2<O)7FXV>>GU!Sr_=it&M(nZNSvA%k^2Od6doQA5?`Kq_5w-E^EwhPzP$!Esy`}poH7zrQg+@8W<+Awem9|K5CtujHQn1nzGl-mJl?-SX`PR@?Q^!^o>l$hbm9Za$8mD|Y(3&x)SvHi($%KcxEXK{$e)1eU2PeR7&H_$4Fql4^p5)~!V(E7w_2gu>eZXukDIq!B{ZtA}J6D75r41m9Xb!=e`MbQ+P1D2xO)&wJhL6W>;fsigvK<^HV%RM@B3q+XVvXS;3W!_#Gu^yG&;`BE_A<-?G@PE6XmeV3+*imjf+O_qA!=UlF$@gM>9UNi2971dAajHCughmPlYDm5c31SFNXvcmCbVftT#_1jx@pn37E*MTZsnP>i85O^cim;lNXeHAATswTV>rN2_lqFsU0^Ty(e{Y$W1inWO3)Sv%_%uf4!k=!CZeSzFyg<zsFNAdEFjBWv<Crv0-{G(r1W#zu<GYAK(Pf>=Jha}gxo^5I_K4#UF1a){`?416qloPFOimxzIIX0@N?_F*HCpadyeD%Fo@{>zyQP*1;F7UsvwMk_Ox*iI_@U#kCa2Wo#{(FYR6#HO>?yU=tp8;6~naI-~&L`gG}>AE;cI&GnAGoge-)eaCrmB+k*23k`V;H$<hdb1Ran0M#1bIucjoWq$l+>Of<SW%fgPa$gvz?v-M((B1DET`P2292z));y!Xm%w(K91!c6~WK>(FzE?<$+9dOjla@%Y<E`u@yb>!!EzzavlVRe(6O4h&{9xW+thF2~Mp`sB@YZ|zBpWd)Qi+d-!i^O)kF@(A~Bvw66i$rz)bp$JY%TomTB+8|;2BYFPZp)Z=LR66LnPGr}!x8pT2wBB`Sg_5uCl6YQ*-|VNz>L78-FA4wBtj8^U14UH0Pc1;{@a|0{Da@VNIi;#icYX#15p!G5riMo$xTj=sRDQ*CT7Ne=be<|#a~_$AIkzjkg4ZPXuZS$+*ZK5_gyH{d;u9-7pJJU?TX|INI{>)%TAM4jG56FWn_QT%s(pBL7BDh^4ZKO@jc+0HBGN6Q{-eQE7<@6b07!ug5v0PoL@3b5I46TPy#2ADi70K*Kg#Tf!JSZ*l>t|1shiJeaY7wU|Gr21<kLWyD;=-$tf=@u*U<)?RE?5Xd?~5m!zUBK&hN$!W1I^81KY+5v7a2Pzbl{@v)TC?z+v6P_0RjaGz#4^MfA>E<W!E%t6Xkx~#=ak;a(xcPh*CNEKlGJ*MD{C{V=Syqj0ig_ZkO5n*naa0P~Qi!n^!1Aj4npy640|LaE%g~P_+>O%V8(69VS^*fAL_7+o54<t=bUd%R-e;vLX6Gw;%IQgG?Fdo2jtR$*WNeVJp3+J~gB0h0}r^U*Lqb}8XqQX-n^MleL^gU#1R4KH$Q1q^mAyxGoDKQ)JKQWogVgR;Kv`F}8=!kci{S(9gEa=3oDL7P3-ehsU5Ra)^I>*BBmPmvZ`cwlqzi!PxMoU6{!774PLGn~LUROlshlSQU${Z`QPM`s%C2r?Qg0DssEh~cL_Bq-(&t}GX_#H`16nJVl&&XAc!}Wi)AQWU7%@%k5Gs*scrO#aKQ>8;s6d)Hm?I<YHqxk?Ux#*ZDP|xC27ctv6vkY^bMdk3n070rsNmiq>ob`foxMgctp4lr}(V>~Jwxz5Fzj)t7&2{}8BE|C4b2)X{K;6IxGEeAg{`Gqdz0Bsz3)DA?=4?I#;NI@|irGKnRn9vrMi3n$2V%p52K2CfY0pxEW$|$T6WD#gH+$_?9yK0hBO|o*JOT``thvnX<cqwy@WdwUqo_12>ADt_{tag~X@WI%S%`^GYoNT54l=4O#ewv&47at$vtzvli|Ik+ggj}?k)%c34n7P=5)dY!C1rv!tZLP5H0TYXcA90Y_S-rc3{MF7V6PajE@6eQLQN1_aIW0(O|bS9Ek}4_F<TC}B8;j;dPy;@rD5PC6279}Hf8&%51HP6LP9uL8G_sX3v*#f_w#^7u#(wJXXrgGTFKH$?y@x>letBRE2q$`8|j^H+Bp02yw~!-p>Mtk5$M9{%vW?3@dSuf(2gP{DKSTwQE@9|-?h<3?C~T9She|>7n2!{XkO0+X5{@%-_FWEv-z@fvC8AwU*Ih*Omgy_i5xCW0RF|@@9E0_W^CHayJ+bEqGViL>~tAC?`{a>Vjw{7T_S-{EF!iB`|HfyXG9*F$)oALXA1Gg;vLHI2;r}q*~wUADx<WUh#j1W3(kUfK5w_`Zm>CunvK)1wD;=gDi~Kxk=&TsDIby)VzIyKcL23bu;uS<0Mp8PU0+SFF>E^U$$#uF@|TM8_|q@l0RCBN9s@?NiRa;oLz&dtfCH1-8=iy?_~}9;F6W>CFnCR5QK8C;RP!YsGtanmz3j$#t<2DVK=RVep_Cbl-4O`Zu1SP$1E?^RaHN#kr&ah+v^&$v1I{KlcBaL+E3|5#dXT;_eQA~d!%iqGpCPH1sA&~qnRyUT{Jtcyu5=@cqmB$Wtxy6&_oKh+gI177u^#9(lQ#+TS4tMcs4&GjU=kX5`qznBNRnQ)d*SM}S+C(kTy!~5Pzns2zi|K$+Fd=z9R+VnByrRjYPpdF5z-HE(N)jbN&;kor3%r~U4p+cab_R`kCisWV)UaaEp*9vCsY6sMq?ZUc4fi=k+AyAMgG)Gy+WrG^wCe`Px_il)QP~gbzJlb1<7r;ZWh0t*>z>FqNt!818^!r+9p>-*oFDI#F?`+V?)|RpB?f5zPXV@x_ud{ugX0X@SGq`e=!bwRSk%%+j9a+anBy{@r`Pj;2_}eTqP#mqBpRwC&+|eaJDVA_#YhNxBg?dNdUALD47gFhje-nt_$0PJG1`TYm=ZczXc!dv2~{*037FPkaPK~o?x{PQL;tQQm^ztT!+*CEX!*FwL;u38swhw1p+#p>FAMO_4#id)%_LTt)#J<mo~`4J?U5*eBw0fH{(H5BPCegja3;shy|fyCy?8`;e`39D&u-l6^0s+t5r8QGdR@GITj3DXO$7T{vtzI9U&M}bpEr$Imu=P99@yo*w^$7+cv?E$3{?D#+5;OD9!t=i6`y?u=8hDde)R?#6y)w_D-y*O3knpljtgt(${uQ8ckNM|J&O1d|C7<($)AM4dSQ_kG3vxB$1Hg#JEk3p6T|37H-m)*?xkqaJ}*y^Z7WhW@W_B^i3!WX^>h!G?mJ4h%boD!nc9Ve{We&v|5_Jkxr?~F^EDoJMT(0Rqe&Fz)~F8B%oVz&0)M<)e0fUB7zWNyFC8TBhD)%W5QY<KV0<lrN5It3xpsy8`Gu_%G6d6DU1E_bCxC43gM`NrT+jjWG>YpJCmGihQ$OI*&}XFk{B79_GiSkEx3@qyug4d%l1c*bt-5)11%A0cn`lp%AGPu<vmw5s^1_#(MkaA&Q(=npP14Sqs$g*FeHTC1dZO&z;=u!kbXuyh{Okg5xT1w&^BtqpH5FrrQ_$vOIfxhfl4zT|ECC11ddXBs_E3^Cx$2DFxf1AY3t2=DGp+aMOlhR<?oJ;^!^x+GURGBs<#@s1d>;`?{j`p1%pGap}{;XDm#W+jz;jY585=nOwR~Y;4C=B@~g#oujaD8BS)mCczc`-DZV_=Be+}lZ5hGiwA!-EDLi5oCcgS!=FRPuV_JCLPgcRhfpG8}RZVix4P-b^N_7{SWPp(_hQ`rzp=Nj!0|RnXv9kutx-O(yc&?~Z>K`Ut$q)C;Ch4D6OQg%%f}ZD{tGEH`$wLmCdRFL&r{VoL8nm*zzEnb^>^K@_1Z+ZqWM<@cn#uY!Wo)Y!Cm$9#0ebeKxAnnBbKc9=A1?Ze?tb8+;TSdbwF0PeWb~`zj`U{V(jtR6onlf-m~F~H(f_TDaEO%WVxFU<U?(G{-PiE!>;IhZf*j(3{dcMr$(tGPMdVtw*iGX5{mu<BJ{MBRe2*$$pK^aaLy+%fQd8IU7=*Lu3R5%`bi+$q=dyK;HIHgqPKyWv?7CJ!_p+R@#*&3Z5~io2ZdpQP2637qfEp);@Y@82l+!suk!UtgQ5qc3sSb^6b>1gMCXsCcN0txe0%-xi`^hgA$*%$ZLkuCbhKM=z;34>u0&Eq$^Ki4gSJV$JI%$`+I|>zP#bqR0RvV?&fDb!^C$KN-J}T%@1fM{b6#$*=vj%u4*fA`Qrx^SOp^8E1E`Dmi+l7qMacD-Rco0;5-p0OcM|2B`%@e=5<)DA*pWi-vsh!xteR}UVoWv^NqS<z0%9Vmg6|sZWy4^Riet0$s+XNj-=`^hpUuLye{Mf9&(m~C+`J!|k3RT%6n41z=Y-!`}t;+|xDr?0Yh7qz@Sk#V;Ej7m!Vk`GQ2}$6dOe1VH_v&ylJ>|d6E=D{KN8G^Yn5sOkn=fD(3@a*)rgh6xFzE~nO!LNX^;!GVf5656CDbI*gXJJW1|T0MuCe?^wrZ`7`S`<uLy)C<#uQjl3Pb73?6(!T3r8gJc16^%w1-pNroHhxasftXqw!0v_JG;+M;eDsCcZir4b_3{RS&4c*PAJfab>`4kQ`bZKQPek69SGY&xCDub)bB_5?)L6HrmX$wXI@3Fkbl6O31Eat~sPG0ilC~`Rk9bWPE@lptIZ`gBC*XJvmh(H+_rv*S!V+C!h9-;XxgN46!f%pE@)r%bEi5XP*>tva%-81!g@U#f`i5i&TR8>HCCBRyi%E6-;qhH{r#R^v#~=n@J)IsPY>seLjq_&z+^;NnOsr22Hpy#$@yyF=oESC(etff{iy}wPJCAsLOPlm@dhJUqBBoCh@8?Ik>t?Ry=gl5FnYyF9E+uq&H+T6X0Ep3w9k$*x9lbS_*GA#Z98gMRR+d1%q@YImGL+w|o4`YYI&-zVED;6ekh&kBAig6nl(BVDx2QeI(*Ctgi}JWeq0}KhnQg-;E9XVjB$|OU;G4a_+4>(Mzgz^shoC_qK!IEGmI|2RnL2Qlu7@5j!^VcjF8vlZWy}!N=+XqMUr<_6KIQ+eNa}!_~OteqFo@3>uUB1(+lG0*FG#9^_`h0OP!4HzR?7$t)?Eb)%5`0@W6rKWF_xTng5ZqC!UHwgEO(NX7?!g7v>j0-!DYs<I|O|1KV>eAyHiHv`<@%kT~91Q#^6d#`mws)2wKBNWCmP||i8*Bd_s(n80c@m2&-C)n|QhF<ce^@Qlu0D;thZ@#LSllr3g1iZqoK`hWcEGp?0E{)<}rBt)ZnwWkKwG@(S3GG(32DqqdN1`xunp9sLHJ|wR%~mt-d_53Znecnwt`7JTyDP0>@o++gz!*4bcn)m7%b{9rv+#2n$#RPkz{BO#c*%-ZPNK#vm+Za<WA?$%E+HfgdA4Q{AVh+vF|uP=)2L>+ri>nB=M+dgwGYu&4}5i$t7HuY(!zR@qUckdRs0wDOTSQ@?(=2r^pN}YC3WSK7)T}7hdJg^%DSa%pidt;xh#4hgUO}u?G?VQT9jkX2RSSyUoL;#u{wn>+Pbc+4~45vd$e^AlECw9Ilfk$XZF`%h|gmEtH!@^)!qVRYSykUO$u-0nx-r2W@80&W^h)t@XG=rD`?94^iuHgR-N>pWG~1G7d3_H?q>&75Q9>~@hotK%-(^f6?P}*X`Ygh4QWwtZP4#>Ae~?BnmVi5TU(QnBm5+$Q~~F;k1x<P$LA(C)$jRSwg0a~HTJRYwhE<ic2zrxC>5$*kBZ59+ycXPp%GiwS1u?c=Vc%wEBqGU%Y?1{J?5YJp@8+xg%s}!5EQ$^76jori#(Qrs4SHaepESvDAr%Z#mvVGV89GLl@T_3JJJcYjFd&d(hnpALJa&lK+k=hrPmssi9ktS3f$jPTEu0dlk#4nOvY~s&*v+^55wx1aB@0Gm_Ezgs{hujS8#IVoPiyrRV<NG^c6~9Jg-h&DtL?%HK1XDPT#WIq{5g=L*ALB6(0J`{e1Pz*r-E@DPNjjyam4*O<$qDde;2p&b{#~H*^w5-q(<m7CkE$^*?AnTJB$=-&b=_bra6@tovjhQI=VLg67AMDt8#__PxT?yTjHFlfdl1AN_=Zi`ZoB`xCsSFwoQo1Z5lG-Tl)pVVYrN+D~kU(ywD3qgk8f{gvf{Sk_c)U?y4B6?mf&ZI>ua1pK^a8Xt|z&iJ^{@mnrs^UT@u4%l2ot9CB-!^2%I2K2);Eo%<p=>$86X*o#uiFD9|?y&cwU;-8K9%<n;3B1Wp04q~L^zUM)xVWbLO5FpdO$TkYAU;aU(%Bu~dafM$)7HFH@GFS`&NnwA4ccI#DT~p(=c{XXQ}ruAi)D%g?O5doRSPiN#s*~}9;91=Vl1vQ4P~95Uu2s5oH+7GAn6fDl+;gr)Goeh!}#9lX3elon-m+Q4h^t2h$|Kk{3zEHOS+fFd08T($u>je_17issGf!8;{tWIsk8KxTwK+;5XYka6ebJqMlXr(E$TJmG>Z8g?WKe%fMg40$^?we)ML_1TEG4V`51J{P_&GJXA|x3KU~%I65ka^Obj<%aY)%&p^E3!h9U$qP@HPPf%yt4XbtI{#ukhVnthaj?0kU@$z{o$D^I~gN&<2en*RU&N81Z!E)G;uo~=*${-ES?zlnDWiL3}fpun?$r*r=Syalr8Vl+S-xYdCL<0u*~OJijTb{5<T=~428JT5r>UA`H30`Kd`&W&`yZu!e~1!KW0f+sG5WP@*X+nA~JlzL238dj0SCnKO}#Wg6!aIoL4DWMRtmfE=5jD-k-)-Y<~`qb1^_VHFDUTz3A+s+iY7lEXo{tf6l-N_jO46$~al!tW`s&Vn*C-e6Ch%+H<@fTx0axSA=`H05bvRaXIG&FZ6D0%BjCE}~Cl)&$y88l>Qf&EzuOp7QOuadj7huIFCgK2n<#(tmqwLk+qSwvrF`2p<{^)M!_Dz#lfBrlH|e5n{ojCx9X@;~hjY#dlCi^Lq`rf>I=)Tl8Bqlm2|3UJKO1VYCK-i6@8z}6N4ol)Rzx+6%W4Kq~0oVTF~cgK=P`mD}GDtetq9-;jx)?w&vmI#D;aTZKdO|Q5XgftEP#uzj_NLsHQ8sHyD^k~z*&}Bryvrc|548;GWLB~Sw<}LC4JYr=!8Scu}CPVKT-VrSx8$t4&K(5dxt;`$+IMy`<fphZ=7E^O>EXdz!O5b#*f(qiXxq6x^l1H5M6&wX9J1lBHfMI_hLm94*=i*R?u0XX$%ROlmhgMp<jHc{Vd^8|<PR_9^0(d*Ht6IP<(dvefQqX(?eQ6m2+)&PKW*O)FbT<dst6Yxkqb*4=joriCmsu{rSF0mi31hs!koetHWi4wNGPM=}lGZ1;<!~e8*n~O%!4@9-4D=>8MG2G)`K3;M_nOx*xD7l`8`GKMiD%vSz!I@7fJzsJaFS8L=AN%qEN>X%%ijVx#T8nA#BCA^_mw1~QJ5Ln4b8*a3-_?#Y#*@Yzh%BCk@OjR^AAYdYhXxPG@cmrOmBO~NjeaG-rPnAIj;2CYd}=kyEV><{?3pgLMUMQk*}$sGqoKyERrk<hM!p{_u1~nya~Kjb~|cQ%#t0bz-J7S?Sh8-ST(#S=H?;(IRmYXLC3#Gws?*aQ3YdL6>qlC<uD)@y`fO#qf;p|iZIToJcA=I(t+Xg4Em#n_IG#&`XQdd6(paB{!(6pLwN>gnFvSnWT3Q-(U`OVrpwWhSaW9r2csByGw2DJht6E)8ZITxhZR62A911$RYZITP*^XlpBIU}JtC88Lv*JapVoH7X*|OD>fN4x76ca!HNfoYk80yEYYSpRdyH;z3lLByi4+isyzJXx%IYQ{?viJF+1Y1n0+J6S1}fBDD`p-(F3jK%My}a3py&HXXnHnH5;kd8UXI(C+yB>J?f!|lJB0fDd|_O`yf%iN)8aK=#0-jqrhc`G{N@OZl*nuhdqz|q<+%~7;yXe0&soW5;t7>r8qtXbtA)xlV<W_BfSZUHEVuFI;DSD9$l9*cirA@QJn7s?#0fO;JLYwTv-alkh?Z~pwD(Oj(3dHyX!26z%XxzBFVneKzla6It7gPj%1Xk!*#T%;@hrJa=}ZfULWj$rSyvRpx?@Y>i)L>d%v~Vch$faW_yfP>M}H=dgS6#Rrf@MV(KQ+#oy4pK^Etj~3@uIPd?!<fPOrimt=x|bI<&;@*xl8j!l27sQwC_LO7TW{g`zOu5#NqaLw!BoB3+(}&iLa66n}6@^4)4_k<rAx6~Eq(8Rd-Kup)RP#GO(Ud(g$iQQ}5)s$+tJcEw2*)Br>$?y1n*@Wm$*`(17t@RiZ%&?=FIuB3@|LJy?Li0?R3Hgf>)&R!X!XMuvhO&d!*L{Z=G?r!=M=5SH)BIHmTEq3Uu&q5^#Dn5oYp;-T00075>uC^Up-=VIF^6=X^XB6pU@Vf^!bnBpipBzuCR8<ERxrujuK0T;;aIE>RW>gQXpmmKu`I-&W^tx+k*7jK9S}iYB%Pb;iHzAe*GKwwV5NwVq)LtreaGuyiu2j?3se}te;pL){z{oLS|Mk9Zbtje$$pI=mnPFoLV8}wziatV4&(hBBhGHI3j`~mt6rtFDY%N881eVq_-!%Eu^62@)C&(wtA4=BV<3vU*^lzSZ?ji>0AAa{5C+4WMH-{obW#OYtw_Z^r9!XWBc6#9a^fdTl<6F+$=?rhd;%ieOH%SRGpKk*WMvWN+6Apb6;lewY05=2i>x=bW(;k~`*78_39K`nRk_aaZ{dV%e6HxQi1|$hq1cp(?CTJ8)5Qd%!I>(GLX2}aAZ|$=Gd!((t@HebJGEFVxwd(z#eqw<{s4SZc6Q5KfQnM4)NEk{$HoI!pfh2)!T=*cSg6<Q{0C`Qrkd3LEMPP-1MgabsFhLcKgHEd8pBsq{E~Rb7TbS%kvp8?Lr4ZFe*)ZpgMw|uq;o`uT7#Nq>T`-&1P%~cmyYT~S^p+gh3NRo4I9Wy4;8MSazlggeCP}wE{x}jrdI^5O=mJltdtDLU^s;9SQIAk>%b(}M1ILLubSTiT$6_hGvVRM0%+y30w?Y^$hmfTc+)-vnbBeO*6wigOI-kwbjbEZvwwimTw2(5Ih)_=0JVfBhJN8!XAGBoR?qkVBd!*<R{R_U+5M<b#zfZzJa54W5OJSex&N&prRANAFtNqYja}=s4wIhWj*Jpqq;zGDJIgyU=Upw$P;PBjDxX^_EoMt7VxRm&i{?B2G_ViBFffG+@q;=Y$;M~o(*M`%E`#XBmhTaE++P{0Y+MrRuj3E0TrUJL*9<g<fK7%vXc?=wXsP`@D4ZxWnz<t!9pT=P()ryn?=tn^jFra^RVUz|E#8tlwrLTd!A1X3)bm6uRNEX@eE3RV&@n0=C>p?}k1Vk6On0<B3V>Ihh5am-pi@4##A;ho~iBZ8)(CY`jH|V_rzTte=;V09^4lX`WM~tpNaS@#<Kob|~2y{}|24y-P#@_)iHs?KDYoq|--07_!@N8<_XbPf73_4MZM4m>%4I;v)anJx2!&!;D%X9hXKqrF05{5yexMP-vwo1xi9C5SuB1eJ2Tk!b^zg!)NDdo%YyKNRQ1tDdm8=F!wE~lzXZefxkM#1<M3Fd`JmZNYgWzzsz4U8|xaGV+1C7uFZFx9(J%@3m37YBtAcvDmhsy0=XX2vZZKLfQGC@TP%9LIS!nU<XE=3Y(f7p2xhrLB8dV#&px%gcD7_LZ<4hRza$rJNETn6a)je{AyDSl+tqM}g%NZxAqV<G}8TOF>*nu9^)g3npuTgjjIt5<=kiae>62O+;d^rQI%3FCNR2sJ0wEv;`^BW~NT}^}5nKWh-kpCSAb^YH_HN!Bv4!np_<MqOSm%K3W4JraHuGJ;xWv{RtKqbw8xx89w)Cz_OtuKa*F<?}RRm(iS84{qy9!x|8^*ng~B^yRir;831b}=$`?SrgI*eJg}Kaw#+nuH;s4%-38Drn5#uL(OEf?G!I>RZ3JSveOcOzEyNysU$UGeql+8z0qFGuih>k)o+X|CCs0Ok-Mzz$lM~>Qk{3hX=Mv<3`NRMbEy$roku7(SWA#N8&~0#hHI*Vc^Sn*G3T+yn+GNVO@x~@UbP}?M1?lqlF|MZ8mgL-}>mJ{iqJeww{See$s9xa%*<p}qFG*83O;q9!PkQ!{KrfQe3=pzn)xjK_O>gnNB%YFR6s-R!Bc{iB7x(XTQhL4w9TdWJs`vtAvhJuwK>GLijVxn`S;q6mv<lECk`M78(z|`U<932kW76s+{!&?v@DHsYu0{i>(8uA5xGc-ypB<5U6@8*!hb<dyyvj?PX5nTdo^e^Psy;Sl5O@C`vSo}c75vInqH<H`FzL)4(+b<J&D<UWowC-W_F|4FsevwEfXq~{?^psRC1|W&#D6_vyB!h5(2$;(NOUHRw$mvnQKtzJTHksHa2}$>7hjB5-7g07h=6-)eW^1gAqj+q1|RzPq^8rl3*<k8>KhCqy>Dw#+6YZ3i6ypjZwF7ELEpc{lS;A6CjhJ%@_8IZz&12`gM#c;1(!-;LBRO*57!&>Yj7F#P=A`T1;Km^YZ5`BFB!dEMWwgIle|Q)cT7VXF~yG^a<Smb%wO{Uvyq`kvG9S=kkAjVA3FrK42t>?dz?!n9H>52)Cb_v9homXSmJZqPDp-6>@xAu7ah!igOk8K2dzbqT!-*Y(JXLo8Z4k|HZOU{*dc5Giq^yAN(o@tSekyALcB2D${2-50`$^YJ1FWV{Pmg=rKREMm==lOf0S1m>=ER==t#nG`jy@Mk#6OSXoBkM$kZ1a53b-Ou$9sKP?pim8j1)q8pu>mczrxq%c#Xlm(i|%8Lh>J)(*^Qr<4XVVSI81(zk^l%5W43@Ww=$1#;y%K0md{m%t!$cQM)=4{2<t-}(`ORKj9ZfC=g@1>n;*Jg0Q~f*;w7e06Tg*(HFc2ufEhg0t8CMgr!F;MP%SUl4*nx}|A^3_Ex~99r4*v1RQ`@1;kVKYjmze4(6<lUP3fC{nb92?K^{Qh#IUspOaPvMa29BI|TFF*o?H{^v!Zsfr&cWbLCg+NDxNwlGy|=MW_4dM4BfS9X4}7-p08qjJKDZ9&DukW*t1YqUF8fRZ(;4NWSE?Vh4<bxfH0m~7ON4!L9or?`4eR<-7-Jbr!ZCyv0Bm3rbbA=uUF+GaL=rYY7ZMv4)z32_4t+q2EOf<+vbUIp}sI$;%PFK%^OfB}^(Ry+X@dMSN;gCm`@vVsC9G(y%Ju5pv7hqV{NfA4y)y<^kxonP`|z^7sOL_0`tC6Th<6E(y}lA&}%Xf{172-_|32pFgbYLE|?hSoFpf%>%B$xQf^3-y7^uR4{2Hu2rM072S#XmjFYMM6QAIh|*W4VX<8Cqt}EA%ZtrciBWlX>goh!vuF|_K9m35oEzN8vMsCdS~V&lKs+-KSY-mW?^$U%sm75`Rd71hCxEQ>V<=bdGYOHHeZ;nw66_79AJ{~Y|g(BdFBhzUc`eVjULy^+x1`%RdF<;vJ_z6!=bhN&<nBJu7V_ldEO3f3^d>9y`J*{e5v@M0{^6q9|0caoWfR9&=i9Ew>m$3t3p0~C1+OF5N;wZ!XYul0Dm-!+kHL-0NoHTv|jXHey~X76+=YJ;se!e5>5;mk?>Va#9*yTx`#mlh-PWFDTs?3%Ky(oyV3I;J>=wEqAQ(!Rgj;>73_#Pk8sy)*=CuELJZ=aKDWPlNPb%RYZGx6l2bX-^h*tJHg*{sFQG>hW;&bx1}@`V5M{nj5Tnq8<dD|XS?RNE=w@t?TljHUW8dcCQPtIH?#J~=4@Ytj`^<H){~o;G403*}^q=kMffv}ISBGQSATc!}9kV{WO(js@-tnKooeKzeW;kT)l5ndDR-MHpkCS)Cl~Hu)`ReMx`q}y<p!1Fd1|FMp!h|fa8A;Cnk1{+?oFcDpvdE?&XHP<*kiM1gno^RH^7O#HoCL2gE&OZ>6F3CFcNLU514~YMnU}!S*Yx3o3&hJrHGTMig$Rm(;qKan{~aK{awLV4J!4A&X~$v|)b0DVf2*Y@d(l=DdLX+iMOJ_h4oaO^aB!>svHclIjD-_e6XT$b5N3ebv2=q5HIwbOVMcd&5icV3%MMW3@=f>Lv2XshCuK!DJfyx7p?~9^52Y``uA}<f={n$hTKj9%7%5mSVSZP4J{k^MavO-S{UB1>wFBLSY9qn(q~2b9rblFP^oR$fi^5BwS{tm;)W5JjHo=2+U$VX4@dq570dG7K{*NRr!ou|BQCub~B$kY`XMw&S`Uy~VJK-gzIjLupEo^|kL=UkkoJ@T<^-ms5lC?&M%ypATGUGCzD<t^81g4mqRPKD$K4AhE)>l1IM=v5>k<qrs=Xd(R`!(nJR|MmJ9Vh#2ovyt#&$G~0n#Uepi!y%q^VNHK3!T(IsK7xm4a(<|nWcNt;qh~!tU|S<C#&Z04xRTv6-?tIX6}VUmF-M#;GB<+VG4%Vs|!47!Zm5dJTSUY@q0)_fauL6Fd;6)vM$n~>zQixVpvu|6K@A3Jd_dIfE|Rg>(qp1fb7(djo7T*leL!!nPDprr&gdsOcPD*SmhwYBuu9-HG+mO$s_9-d9Ac5b`Z;Qnb!W)uW1l=UmpPVb$&z5Hd2iLL(HW)!<j#&Cqt#2@64S8Sfdjco?u>9t+cW#`hRDA!{8ci&?v-0JS2<ofjn8IY)fVf$ZL-ooKXUcvzwlAG5kQ6XYU|gD;kjgEn*oCN{L^S;+Ai9_q*Fou=jpz@?bT-S8aGXiG-TY0ye#pWC2KWDRF3_-5xDl`st{S1%VCvFOFUKOp$CcrpR=_I{`o(w*1JJb-=Id5GT}={QtistEwn|=4XTfZOMMY_2LRWWRr^5&_5nCfk=quX!k5aBH?k&A<B1IfJ8Qt!3vxeL7sN6<n%_Nk}YJ<7VbFZw(Bob1ki~dKgC(?B14?Kx}!=+#ls~cw3o^`$kqH75&8=M6@1lM)V-7|7oH@bWbZGFe<?_gEvsQTd*DK1+N!5d+uuMbHxC$utk}6la|U994Nw&eoJ%zCcd1UEIN>r9zCX}lH<Rl0wYA$KDH=j^h#-V_JTPqJSfrWoK}(ei3A!l9RMk4(zNLZ}7P7{~tB%a5*>bm(yL#Yl)9#(ryHq6KePeuZp8JQ#QGUZ%M~|<W32Er{&bnYz9)#Hw(Uf;x=>M2V;YV40$r3LvU&Skw^nDuI#nG}bYxeG}@;vTd>-x5y?5pxZZIbAdGP#|WFP3lHIFqx=!!Zc<vB3?gwzqTpZn#P$QT27_R-1Dr3=$#Ze0|g(kCkaUNWT$arougBGZ*yCw7Qu#ufoOvqHM;Ry|PtFZ(q&g3@asY$x@jRyU~YmP^lZpu_-K4-y;n@OxB#B!oO44>Kh^#Wp9k{pdwdP=9c7#W5;$?;+K^UHCkhGQWsVo6zM7*u<&VK4Jp_Zi%O)gCC+Zt`o^E?UU?32#R%3LUP(pJNcjmx@bv9wn@rr;%S#NZ6)tPlntZsn-Gd?1@q@_HZwtBO*@RWh-v#`Q6q5*K;rPdK_@VbOQ8)o%7*nECiyN#ezWrND&{uK*1kA~uspb1xK{C!-lN}rcP~Th}&nudNtur*xLb0Td$aq!5KMDHO{h)9S*!2ze=^ZNyb9bi=#x!tN!stRi$+nYxSe0oC0HYSeC6NEgTaiKDM-=T~G{1>9J`At@Q3%NGj(Ts(ax-H)OG;?lc_Hr#YX*~3Bf_J>3U=GEq+GxYKTBc(WurlWtIxRS+($3E#$nK@-Ub;f%fa{Q<WT?DRng1iPS^B@l^4xT-glc$yOowRMhW>JXj3O$Sl@+dJo{3=BX&Z{6Y2FHEazC0JQL{)3)=aka*iIx$sTZ>W^1CrL0M6SWg(BJhuU3f!DH#1K*_D$XW5glO6!?Fhu7<&)1%73u|dM$>{my1ar8GEU;j(s%u0czk@Q27jBhrA?$N;?d3h!ueiq+w@NlQ^fBZoG5%?8+JTmiGe+;CGfUKxZ%xxJSj|aBx?^<Yl(M|8(jlDujEQK7fV5{5ld_Y;2DWQYN*PNzG^q)D8T1w&zJD7HuOi9*?@g)JbAf!qRb<AKQBmvntaBucO9{sp8vgL>{lvm;?b3&BY97ch-&)eYV<X-m+Jwj$I8E%`>jqMP><AFB~!V6Xk`I+vn;TIHK4MA5UR?A<4Y3MHDGt9UnT&jXQnj+8v870z+$o+0GRB^Xg!!mg=n1u@<UezcQa$!C=4)YK&B3YzC;GQ{Eg9Y38NnZqjyzF9er)K$5di_@h`yL+FFTr3rGmK`dC_#&-5r#;YIeC&Si3V<esY>)dc0i?ksWttHI!C8%1fnxR&gG+F(%cm=ah84++8<{xT&d1m%pcy@bsAzV#3s1%_Ml8W;jhPUxw{U2iA<5ngXh|?Xde6)q7O4gcT$0x8<~-K_haZ|C@#VM^P%rwl!AJ2OKH`ExyLo2OwA^pak}APz6WHwB1ZN{?9X+rN8cAKKF%j=GqjNled5u~!b+#~ji#{FE{O?};YsGqajhH71pdzCyVVa65)4z&iuz+21Ihgmh6+=>F8;XM5O#tYLrUYfTy|W-_I(f64IzaIUN0tSv(Goa7Tt7EaJenIiOsZUAHPzo&;B!l$`o>#l)sh**wrQLiyk)l=V$#}VBtlTxenB(PHTT1$41B)t4$JXsT7bLG^WJQBME4**$oQbpau)q69&m=S91-wk2*eKINKhB(=O1bv_7I6uLI;qdkd`Cu3BHkkbXjmoPRnOBheJIzh_$s=-wDL0|SVtaOLrF-+Zawqdi}JLi}X>L@8!h(n7+Pg5r#Q9Pk8u*S~ap-AK(fU8*8`%5N2-A$-fms%b`om!a;pIA-wSPKzyluyW8x4dmxPNcZBt6$uSgGIn1=qXSQ%cgU|O+EN9xtDHL!*~PBvA3X8MZ^PH)WbcUe^<O<MTj|jn_^mr8=v$LEi*$7^jush$6ujzw+fV&y)y>ztA49p(4bm<I0TA|tE<AD)-NEWi20LuzwXx40f+`(_uocd>pY;Cu=XZ1=Bu+MJ8ED{14olnu5hS)$j9ZxsO0bHuVNUv!bL=CPr#8S?$Xk1=(Y|gx;$HkLM0j^=ZBvBNBB%L{6*j_r1yBrvSf&HjQ&2Iug=MPc&1G(Ntc=VFs&rCI{N%65x{PY3QAAOk{n>^V2{WHn?J+2#XhFn%OJMD#PH>WgJWPRs`77p|+X#=ATlG&n@>Ol{N5vm5Ja0fz&)D0Bv*z=yCo^nvg2AdUGFleZ({Ji$BSain@S^e&4_>EV-XgJm+!GO7%e_>r2_{SzRIzTXx1vL0Pq50bnjUmydr1=y?6@=^cltn*J8YkFCuU*vi&nN3Et!_IasACFfw!82UFC?+{3@1M_7+Pt#g^b0DWmNxdeQ*8QiMCSN~Fa<7?vB%R?f-@ycJCKaj@b#9fNd?3ByE~pV<OUl=)b)xf7sSxFbR&fWZZLV1obCXFQmGmb3=dH+O+Yv4D=QJL?@v{w51!atB4y4BtuX`?567Owp@hN|(}Ultcg_jNS;Jpmo3sq;PHsA<KX3{IyiBnB1CW24Dr@*+|DOD;Me)Ndv6FOkrp)yx)9Z0P%@aQqpWk&eZMdy%$`PXSdTO7?4`Ym8Od}fWF*}X?e9KR9d2EfeUUmS_+PMz>cHv?y(3C7k?hW+U~yVgO8Mz^d2Be4LT5`8F`c{i=LMWTZ{^W<3?!HJEvlx9VE`ndJpS+?Y2#*s!eJfDkc5kI=aOtpX-i)_Z?8HZ*ljl8_J_}gk5Y%Ix-xRL+bATXs-aQnni$S;(G{g76dXaX%<S@i$EfD&|0a_9h%9kGPSF;{Ti3Dz1+UdNZtsH_%W1;RoG~Vmf2(yBgt$>o6LvGUtD7vkugSp)9sK+7@pNn?;c7@Ib-hPZ3{SOF}kxc@K)8mf>UWc2qW=S@bS(eFi6GlNw)Lf6t)A0Z1H`S-bIw~gSGvLn(%(C*T{D|FqLE?py+1M6=v{`KWkUe29i@3rh-JY+uG7f#6~s{oi^@Xb`LBv+aq({v^PSSA=ts+_8PeH58KK{jr>5XM0kW4WWu8znhcO8v^LvAObD1IyD3$h<w;8{w$I<5fNxqEGKcy)vMRMYY-<Ia&I3Tu=owLCR&Ln_v}o><U&<2t1xBVTI%{-z8wp)xj`cP*)B&*TQ_qACTUZ^y418BtSt9(s%0{!<U3KNyjQ+Yrx7)ox&sfdITJ?_U66N%T=mAlHR_UKuIo+OFFIYaYhdHwQl+n7C@2n@^PJnb?P;E)R;0QnuGEmj!E7q(tRN`R|-GDit_I3nFkm-{6M=ZxZNSCipc}~9aW$x@9CHVAl!-b_z2G@?9AoGlD^Hob-g~1VW(bG}po~>`@i(=io@|?)EWkGaU_!?ydBFPyVyeA}RQ7$*GJ@d%K9(s1Yut6Ba`49K>k6iN~LvLhvw9uTQsRDq;-@14a@?Iin+8>y&Ga9zL$^iZ$Kn$l{M{%`J^=Xp8Xwrtb7I@D@B^$4whmyE*ZDr}^nTU#<CG@EJqaMRN|Cy?W{~U~)`wu=w`xW5R={d6Ga6AbNM&lgq4sdV2{uJNe0XcMaIeVE%1U-BSeu2uwCAVgnR9}-`w%X0ZI<4u<(Hjcj1d*d(?X$WCA4#eIM(jFZAW3mF45?ydd1i3Y3qIO^ObR^C0@AnXDfm&yzT70uSTP6TGPfAp=mP0J1X4wW<dGXNy3Hr~h`h4NOP~NL<#zGEW6Ig_`ovS*zcyrin-=c5pRFV67zytd=+;V%vJcQE?Dwx_Cd^?;#^woDGeA$}2XN)z<^=dhgjSG_nu)B?A+3Ft=!*;JN(@b$7wQm9K>)~D3y%%1mz=Bw#_b~3Vo<NwWx2oH8(OHIX8VrC^ZZKk=ZIiEDcSi@dkLVpP#SBdH6?*>(z6xvZom)XcOkm-o>MSbhLJ-b7G)F9158ya?2MG$HwFbA=Sn*S*2}Jr1%{N<V5F@o+1edBwz1mz1X=xzN+%`2R3fE~<=~t~y}AkJYav|kGaOoWT*L;3aas^@JR$eCfg5=P;i9n$0J(QfE*x)6qB%epj9AQgtEpQ#4ZVn?cp@v7%jVjXQ#jE@GfmvYFcK>Lar}UcsX|)EFl5jg?56>ojFw^{5i`JC@cT`N0_c#$;9ecWbIES9z!v3zseuqefWi!Ss6N6BN2`IhH2{ksaO)yBfn@k;D4@2l?NrABbWVPNXF!>vLVKLQ^TNx$_FQ`}$dHq?UQFyw_?7zTdu5v_%BsBTFVlGtlD`bp1hM%`4uo&dp;n@iADG>@b2B3fM4K4KQ>;G3x(^~o6}mB#3xPDH)m(9d334`N|A0A*9DWLRb?On-K6Br=!x6R9F!RtoT^OrzVHi1$>qV%V$z?UBHp`_9@?F>ptoP>u6+;o@`H6mm3HMC^tZT3#xpw-0MR^Lg7xv`VK|x=nkavFJ5=9Y>F05k4m+@|O%twZJwTl-y|0OL1@`#pMzXSBYozi8I7J+MB^Q{EG03?D|4?}Rx*eRc|DIiHsUE%ezwz<3AL4!R|>f|{3Yas+^W#aen<cO6ODpHVu#Vwhs1`9SakGe=>wdYJ*R{1Gk>yGfWO^Wah3Ah$8^5EZ+y@#4WRsPu69QG3+e_>(NJ*#tMah?(Bfw%JM2kSx<5=Dns3^_wM0;#%Ub?VTS#PSUAr>DA!KoD6#G7?JhYQB{uj(?ns9Ovj{NuqyG;z56Q^02LH9^C+eD!NQo$E6Wl;?ggnwyA09$0C?1LSvCSjxt94s-~gwaNsljn)is%?N){B!B_kLIgvC;NdUpEqpZuqzG+ts;yQNvjauK}=7G>zoVcAg;64bP!<w`CZ!Z!FvuA|PC9xG}pEozeO*TYo>k<pbU`vKieeXnOc!yG%+<0O77zIn(D+PE{r^F7%jn0z6r^>ve{ov?SB15q1Qz6dW0el6IXCy)p(`|~iLA=iSd!pRR>21ALP2xNPmRtf3q%Tk5w+y*=8&R(BRA%mOi__cS8Z)z0>wRT!NnvMDN|GZ^Hwn9eKu89ra-xtOQqaBYZV`qqRRjwBDXNK2S`)ed)@V0c(L)k}i|NuAkb;S3k%Hr^-!}u&`Zft}Bh2NcEz4R<+j@OXH_^$A$L6(uYsPcr1}n&jM+!$NJ52Kr3;Q<uYxxe3h%qdCul7%(ECPZ}j-4Zj)@1g>T>P5R!wxGD83HtCB}0#2M%4NCe*+u^E{Cck4p?(+b7?7IhM|NtNfI&ax$}5PK%AbHOfKK$qilPx-Xal_H))#O6CcHaGDT-t^NP={+cQY6rpowXk?uScL8Y0N(sD~y(Dg+X#^^-6pzs<YqE%e=a%Nu_=UrF`9*(LVgZf<&k|`AsEi#^;7%AD+%Q;3w3C7k-|4l2=A=A;P#dcFB!~xjd6bp09MoEMD>PTf+tC#OH`;)UhDd5Pr|0?a}`KW$Y2s6aTHPeehws&|%yt0r6g*&8ZIMJ9Dexfn%E{J!7i#Wq^TNWHV*_VPn<zA+liB(MC;AVA*%JT~naU$!yfNO9URhsYs#>x_kGOva++ji2%7UCmYT*Y!r@9ojBOd1<N^}&YokCu~XnT}newcoMcHzF^cldGst7WVHj*27ViAvG5hOX_@GssXdK=YWd`3fTpKiFCY!u?M(P9t8Dyjn`Lo;9TpMDOLE!bmj{GD%n#m;KZPV?zFGt@RjE(fyvFzJ)fz;W^~o0aX!(dt62Cw{w8xw_;QXYaV?-F@WdoK884)2<7*a9Pmfgst+t~%AC^@mO2<hs(e)8xvcAFuRBPmt*DKyYb3)kwpwhv2wx<~cGOv_F+Z}AKlMO`kk8>IVZ7X|V8M>5JnGjXXoe>N8k6HvamP`r3>CD#jJc13<96|$oM&V=7Tj<@a%9a$#=4Yk!o_!J_EcqXT1r1(aG2LFHp_laeM1xEDi&7j5O%X%UPn&5iC^4%Zz-p7xJLcf&Y^j@iZ!`R7J@rhFy^;?1O;M6nd5R9~F3NToI>E{ad90K)%=R&X22*{2cFB47yE?$dq5Er)IMsDHZ=@m6*}XC=q=fr>SxHF@Ocn8gR>q!x9N?*&{-Y0}mdA@lC2o7gOf>zdT3i7$B{)kd+((7R62GbO#f3kvP}-wODxiKTR!UmUgrW3AG0~z8#$^>C@(|sYeH4T#NNis-H0u{X_Zi)aeMA*UGR1y>8LOOfO9WS~RxGPcUcSVkZ0Ma5cJW<Ii*{)>@!XZ*YB-{nls8bsA(3h@1QClLjFF*#z@{7O#3U`@D)STa#|_WrM8Hac5ZYW=_QsAAXXIw%{{00dHqC-H);wYGzsLxxQfH@vA~k&UtrB+&>2V^bYv>w~5MnNf%SDPj>RdNnPxGZicme`SnMbUKKt%WFMV3nTw9Lg!9V=Jua^|q<EIM>JG9>ul-B!Pq<Xc9oASbtV+=NraLgeJ5ffsXEUkxR5L8^5t3l*1y1uO<znc=|9TBM_f&kTvo$(No^oQ!&gAUDZm5kx80c*yBMJY5$Q&Igalq$}ce{y~whZ{HE%uhs~-g9rVpPLOhAuHZIMsI0Y-j#%$NUoiY)px~a;E7v4zg10(WGl;of_v)dP`I=LyJnNOJU#me%!%SRQx~wDf^oKjpJ(LvuWBJVfhp(V=)dflWz7{OAj^|odgibN*9ldFi%9;)HF6(7MClc&%T-FhOKYespum8&GAFP+PJA{?tar=)?c`61-a#+y<6dl?<)m<jtp|vnmH@28JEL>){%e4?ruewo4PTp*cjQD{Fiy581|K7*LkHi1ebpd9v-6vOJa2QoL5Rwgr$n?oKd(YYzG0B4US?&y9j2$wuhh{Lwj*5`1CNT8+6GFDciq2HHOg@^JTDOJ`f##>1kcwd_u7*Ma-W`s7=RmQQ#pSpFv6USh!*}|7=$v0tx4<^X15{1w`={;qyd)rmI@Ep*oSRC`P`-bGPZfr>;A_XbFH}C(91qN(^FDd#XqQvK8Q$tWW=3(~hbVV6F5Vq)d95+%&m-#u4+6h{Gnn{#tsE|croH>weU_zp<Ca|?<}ey;>*7h}4Qj{xOk+RP!Q&Cdmy<!X-p=FO6MVYh!YiX00x)4J66J5#*X8i&qV1$7X?;K3@fumj9DCtJ1AGgLn?WyH#BL@3c*aVAsf?V;Imn##S+n8q=o%ujsSQS}r^PKc8xQ*V$yD8;&Q~Fvs|(bor-W}ac}nPQ&=w-b+E;<_GC+QFfyM7P4HhByDzUiKNZE)m?}9E(U;cT;!jkn<?tLfKPk<*Igmz%uH&m}ef90>1C$z2N%Qa%wua*F(Zu~cnZ}r`m<mvbC_5@JYUL8=9vf(nuPshxX6}vPH_ZCdJpNcsPOP}OVowtt%T$dU;`kv;d#eMS0EA-&n!E2{R7GiU|)5XyeM?TPp2d)ABXY(qVIhNId(BHnxY(PQzpRJzs9PD7CA2#1<YXrm9^jX<NVqN9?_3gsJbmNER1P2cgoxf~C9ll-l>6aOt_IWFAz?T$55?(O}*i(1Ye5>DS1+KgUSxCwvzGOpurA1xLX8<*s1`bLSvF`1*{-@;@tB?BO`{VW|et?|8WwuV6<3h@+I(>-*P(Pca^Ijv7O$uI<Q~d_yG_~a>;~-P9jpjh?JB<H>pjpBeQ7Px)&iyAT2KFlnq?1T+_oUGM<$5jLfq=X0{@(!~zt3Zd*o&XdL@7mvySEf<;GqhQii75e0$Vo}k84v5%^c);grT)c2i*(=0bpu`@U=WLFo2M(_Q6zGKtrP~{>OQRVO6%Gy2R=TS#M)5yy;AL+q-LF)Mh@Cl#QW_tHWBv<*XM)d?kpl@F`8anZCl#>IBHemvZmCC@EoO1N+36NRjG)M_4u9aTi*>)PbIb(7R8&!yvqEnb)@UF3BrY#i~REP3%(D3*}yf7!9NX8xBeH4L>-Y8A&kDed+Qs<F+5eT0}K%@uP?w@~gvf?ZCgfco0JZr%Re?PG1XU#nObyLUqOk|Ii&)Fn`D%K+DSs1O!TyDBz^ioMK|wz1xuC)I_dF4JDF(&P|JmjE+ji&4LXGIHw}2z4dX+JC}u81neP@6KW}DlyL3%fMc!b)&9#C^OlxPVYb^v=k+92e>a!ZhDTw4L7ZQNv#V*sB)3H!2T4H-P*{ut66XGWn#2}z5&YRt>2n;s(&ygi_&RbZ>~nj+ba%L{Q|xm}t(^WOo9O<F;L~2iWGf2P73rA@D)DJHHWC;f2OE6TJ6Lc`yV;IV_h<8OhAo+d&96zyNiNnJzSSgDg~~jLzv;;_(S2sfn5t)<@rB_-vss->sB~oNj1OU3L)=i)XjR2xCM;{yfZqoH1heStrXOG)rG?UiwTXQTW<)B<sQ8FS=ztr-p_QWRF_9)+SR}@saUd%DF6}od-N33;sGRvfei63HxzLPE-+*x0!yO?ms?iC!*+>y*FO8;hKCQ%7n~|XW>(&wU>WY{2xOpe)N}Eh)Mp&I8*f}LxFne<AN{V45a?ew*PiYex3G~}&cYz+d%6vyL4{g$tBkj1WF4l$u=ZuoBTtD62D?5sQu=friygq4G>k|Lim$~p|+tmr2?kBo|1|R>NbHInGV4#ThEH}-=O8}^B$t9p5_qQFG0t_Arm<9RWbeSrQW+XaKrY1_IKmK*gpXydEGfOQ4%+G-Th%IJ<c{A9n2^#{Ng}JQQqy7-;IfKkdf<*LH)T>S;vi+a>UV(hUX}7@@NJQIfX3WsyhH6QqU62KNc%n!raq*vi+#DD2s=9aT+Q@efj}6FWb?gQKuPEg}X=}xTWt5Jo;zwqmtNE&gO-0uj&(d?K9)}tHsM_BMDM%pu$BDF#aj$vzL`||~H#(@j@h^T1ccmu8*$ij6|6tCoD3ctb0D41Uddx>9@<YoN&js+usDC=$X)v)I@McRzPY+co?dZ<Nvnl|D9i7-r?fG;yI_mqG$0AfGk0!tWq+mUyt@K0Bi*Mqlhq=vbwiXua*IvpwY2hb700Qw6_5>E=BehNNnbj_xw7xek<J&3i))~?SusguNb;jSYj4ycz&AK$ByUC31Boa@o(#i63iM<m<BPfmj65aT(oUp=Lw+Wcxg6l6?{Rnst+M%9%4fyd2p2knQzvkn2chB+)>a{Dd{#~eiUi0AnnLYJ*2BQL^0Fn?rdD@=BKRPD>DrXu!IwDJ~mW5(XL==S1%5RXG^!TsHm~b?z+Fl|Szfv6n-B83Dm)JtkK*oH_^~5}aeYKj7P|KSm255%j;UkTZg)J3vk{7?s?wQq+p_je~HdUg^Z&kt&LlnQPd6t@kLJ5UVpjtLQka?V7l~y~USL`mk&(9%}tQug3Uv(^jryuse-elCB>ZlN#bIQzY5UYr5SG%Cx0C1^T2ZCZ?=%bL<zaozg$4BPHm^ZHxaERu0a4zpr0X}Qu*2(GHnNR@|>x+d12?~8mTzm*p?uz16NjtZIA=hNejaLAl4D7$YM_|*mjO0kNI5t`gcjO=kYdZKfb1oji_EaiyU@!Pn?i%j(N13!Pl|IRzgJc{F7<6{TdR`}6^(XA~sfce+spF*RnwCxQmIHpXmm`(Rh}ax=q>_TWFe9ErZO$R#okm33sIM3d!1M?6SH3r+t9g%$sUe<NLp%{W8&}AP6lY&_F?UhZ&eS{${|#WwMRCQpx_mP|N#!H9t7Tc4Y7gQIiBlWOhy5`tQg9H<HPaA|Sujx0ZHzI_bScrRLNTi5dihsG>ir+ozRk4Yj+G0V^tphxA$q`!M;oG!WT!<W;PEA_UE_I_Zu<>1pxd6aOs&f92*Z7=f@<2h{$#O|I>w_TMT?aPl5><iR=OZD<$1buoL+BmNBk+Kq>8RQtFP#%-J;%jxg4Xm5pAM<X`CBB|K=%$48S;?7s&G~T}Pi_rp=qNA5Gmgi2d|@D{8_pi@^ZABq+5(=|3kJLJoqZBX&$*anHKYsS|hJQ4r8wF07cal2{u8TFjflyllk{=zzSun-(;nhV1bD_5tqj#BLzL<)VSqhYVjx)P>iHBpDSL@tM}I=m>atge>LRT94r6veC5r>=Gk-=U!`t<QcQ!&#*~D?-8*3zQ9EwDMU~7q=bPC{(<BWQ&*Q=ICp2as^8#_16H`Dd7p69V}IuM0SSPWB3~^8_nWWKa#2KTCZhDLpD03%v;>nW95H`F7GcO-9hM~FuPS@rE^8qoN;rh@fy0Afg^_YdFAPSE+!Rd_9J9&vBhAObkMO)xp#|+=Tq@EiV!*!`0QK|nPN2As@9vZp$ClGHyh$({JJx{%{dV5l!g3wHf--18$%M}&T=D<MiCg87zY4CK=g(Nrue*(q4}=gnATajuY<4`0;}1NZjtz{Psjv(R3qN8*BhGTm$<OFDKfXv#1-M7NYJ3IH3_VW|S|jHMDOLh83|DZ<d-1Vth&gGN6+b<{G~qi6`$#eV<hoTbZ!Vb<0`v5NHZa1<P}p>ysfx{2I=Z8PUns2X>Z6(lz26ciOf75z-1{;!yPABO|Jv{tq}2SCoo#aJ+|XY(F%3s6xw}8cmxA;Vze^PkQ7-<8Kz0b;F#n939;)T^VyGVYMS!we6B!eM0(Mo*NNQc-Gn@Q#V0KB};X8ZK#Z(4~7EYB>gRK%UA@8l7UCNLqNmscMt+EaSfH47welII!oVK{aN5F+MT^(%CmYlAxM(d})9|ydbLowbFgiL3~f*Xv#(+QfAOITGFe3N_01?qbPpM>W8*(Y(}8Hz?SN0W|4iD6=AOws~uhEln>l&pSkT;Hb2CR@wg9ANb&niOB!Aemyy*@&_aIniP}ZOK3&&V4^9a_C7IBLX9SjtekA$bhr*G$t4wH@iI=auMpr2(y7FiclAoZV6Y9bfC#$<fNJ(1J)~a5M@Ir-SF%XM)XuLFQuBWgBAmW|H%1gl(u~0#XkTI2WCJz2kI+axvasM%QJzu`x_Ly?jPC({OA2r>V=(QcGQH??ZMoSZKFIb55MMWkRpJV=AciSp5?dQ_yEiLn!na)wN}%{a`R{moTG8{1_(R06v{hPNQhqCrM}9?{XAh@@4a*kT`eS{>WCE8hMVwJ)k238sE`CT6-N4uuv97uE;8cv=K-U%TZnaxX6#We6L!N<vif3D{rBMH4>PnhD~)bJ5{138&?}BIKDh+M!5XT@3@KGVycOb`Nt2R0JYC&3Y5mPTvEU^>^dlsMFMtRS4eST3cP_%{S??vS0IJhs2SQ63Gp&56Cz|Q(^SG1|fI%W;8Y%mdH>OeHS9rVw=Pm1Md`)5<7;6ulCD&@<#$Dk`vR~_|W2=(wQRF9`BTUYbBzE?<2JbZ_)OlFxlP_#iU6h{GK%+PTvr{g$R*lm>&J@;>zpBIiU)Rv(JvFgYnQw7tE9^mmE-ljNTO5{8PM1PKr>KpT694z|3xVER&bQ<78ZSzTZ%0d2a5^u9(+9f4j)$ATK(L@zp`Wx&tA6-)RDY9!Y?%S|tVrp%Q~N_TAs9|Ba0D^Rk0Yfz-<O%4MvBf@mdtW0k(zR?Q53K0^b8W8mOKJJ3KEI6M+QHizglC`;NKS4hc5PiQ~?_`d=YP6hif7)W&CcTz{>7~7}_~bM7G)eZzAgD^mDUNP=-N2%c##F1mkAl(GF+&=ZznlMB%7##+v1iN%x?e?Ihm=VnRj=woO?kOutm{OZ)IxNOw35Zr$doCB2x`F0+4U`6QNQF_1+tzkqp62FRnL3wp)VvqY@szXEk1XDa;!eiaanV1fKM^}X5?=Bc5urG)@x#R6EJE%zdg`)QWt1#|;$qqBe>#>9utTYl_B`BMT$uHO~G$+Ica{8fP^g1obXOtj$?mHISmH?Y_NsCiN8=h7x6ShDyc6`Y|~!1;)<o)MTL;yYuW+o%=0`Tv+PdMJTJZ;yC(%aSyeXv7d7#^>?cIKM1YAd61tty7Ip&uVmH_=P|mA<e#Cku&LP<~SKrjchG?a;+;AZh@+<H{E(6?}+ajYb<Q=T^${Fd0gG1*3EuO`mX|DFCt~4gu?NKHLTtrg0ZP1z_k9ibFw_&Dv`AH;MC1g-r-XnYBgu+crkIyBO$(E2;qoPm=ND_3Gtj2)rhB$DVBs>SnJ3s$JlW6$m^uA3*0B85FfQ5yCY>4XgnEN1ai|oL;SiuW0JSo2n`Ps>ZPFO;ZaB>t_tL?Q59y_>c~JIRqR!>&(wtT`lAPcXEt0Lt+$L*vn#BROOXt_mJp8B+Oa1)Zj?db0ugoU9iZY8t20qB-KlC5p1TyrONJ_zP<~b$F{LbSoAecdem&?!Eu=E)it~|qIiaH1USlqAZW?o%Yd+pxg{Z^#006Cnuw9W|RZXIxG0a~4YY%#y43>75iFXB_p3feQ+zM;27vvAjMuYG|zLXnspj3{RQKEZohBBY}lKgbf-#8k%is4czTotMsIfD|dC{y>x81h&qlfC*KAhOo{@@|oHPnMM!5p(rskw4lb<?V)QAp!{T&SPq^cYPiY`YHy$3`$^UD8jJT8~2$URM2y9e3ZNh4kI*6EF8TaA#<De1OV~R3Ga~WYd+t0_j)U2!H-7ka_(R3+{3YFBcr8CD#r#-Nyu5okp+KFbEo$15fkoTTZGZB+ogchc9ZwE=CcJnU&sV)nOs%ZpIKiL@@)`Kz1L;=i%Cp;`KAOQ^h3cOyDHYG&#mcytc^9zb~dCDbl!%>!F(lg3;wDGH!J?UaEj<HDw6AMTfstcD#70Khc&#9(tIeq-w0LaB3=5>Pp+nl&ehiazmYSbQ5I)_TPuId*BVMuzhYnFmM6@Cm-=X%z21}_lcU|PE_!jkj!=s%q5T-@k&wA$@oxmIfR${puSrB=jTClQvIsXd5zyYfE)Sr<u&MPwvFFR^xc}+#m-j8*o<+iU&`f!wO$b#*KMfJUsTkhInU=IBj52(Jk6mrJ$)M0o8(;D>rB#ydHDtOw2wK03fxqmDpNL6+aHNwj9szUFGIA!Np5-Z!t7M11as4>P;SRcLe&)`LjeBs#-oD9fdpn+D@fbvJZZ|$*=u*3rv;lnH>fz;YJ`Q2Vf@11v(+_4PNz3$hMAr*kglroRp=Q8tWL_rYo&Kopz+<F5Pjk$@U>{RG=U9^^vyEyUuc*6o!2S$~EHDg7Wk|fn!_`TMJ27QdGe?zL9EnF=fr&WzJ0Vg@t~&9sw03H6DZGWXBUG`hp-plIO<7`RE8Me+Fj6oUym)9Zl1zUDjfH=&tjIa!^d~(tO8+Ae=g&YJIEn-fWAj0P|EvRjWJe4*+=ng@fiJt@fd;q=QxaRtQR@{w07ts(oOzX>qwhIHOJz?8$`d{`EimGtE+TbVQnL6jNlk7~`h!2V!b|24P9F;p!5~5|7rpeS2vN7}Xs!#X3)w<i7jh4Pie73{nM2!N3w?MGlukHUI2&V}K-&=9nWv}ZmxqItdghj*KS`1cR6}$$Vd0Hc8-biK81d&usrad=Z7t4D9Jm+M9ZS%F4ov`j)4U^iUSd?&hMsHB5(Y<L!SVwsZgD_FM?EnUQYsW)m);4I8LWMX;DH17_dSctxC)N}{3UrYaJc{W18SAJH(XgpyqeNrcsggPlq*+LU=i2dMmU4Rvv0iYn<{LVc$`pAhF6l>;8?ILe+Rab@0Q^p$NjlWYUBREiH-f-a5>pTz`C`u_}1DZRC2`n&(#BFcWuD%i<}I<Ng6gR<QG3Wzrny`97$h_*h4$DXe5fhlou#cur75U_xBEDFq{gT5q1`MgkW~~TKmx=gTi`DP`X<p0wK)dFLAz`=5Bw~uWX$gmZeNB_&p`C_5m?@G}MZsjRDxdV}e3brkIOTbiV<UHf7&OEyDA8YRa^qAMBIe4!ld!9b>Z3>vbo>O?x#7sd?lhlVWLo19+ev%T0j_3RK>=5#+z)!-B~JBQ6b6l2BbBspLuPN~uEcS0E5Zf|FL{m@9cXOjIFp*DwR4LwvyEBz~%mrQd>kK_t91SFjF=I?cE_FlE)L#IWC{a#ZOo9c#7L*A~ET=Y_Qj3Ywr4P=Wv6=k0ozf8B&Pe^0@MZn6SoYXbwTVM@JilUK&%|JdS)yMMbN2TpIHP#;cVVz3Z_t;gt-i|YbgN|pTaYM@rb@QY}{+x@}e`-FxMgM-sUWWZl|6oT;p#wxA=c^`P?en`720P|T%*%zdR!|!Smk-YD;fw!^0a!l2h2f}!1PHm9H9j;)21E&OCGL2bA)U56sKNNI5XsH~|BTzG(0`Wg<;0suAJ<`4X^M;G5HYiYRUo47(@&o{fWU8Y&eZU=YRA>-xod8bhozJBd2TF8fHirpL;Yg#QohXdh#3FL8Re7s|GK&+_HHn~wz0<cJP3B3V$<nLB0V4or!+59zgP+l;OjPL13As{8(Ox{Y2@Ft7XcUbGrj4;5_(y)At`vZT<=k2S;hD9iyC`wt8`&r&XT;-$Ozn!`!s(7~pw}C>*-&7ofISAZP<*(bbob>krcg*X@QgA|g(;rH9vBd}!FzyhE9naK8tQl&iZdq)$MKTUIXn$_7LYWIg>m}q9L2|?4}^A9*vq2m1Dl_*cW=TfIKRK(w*prmr#Hx9NEi`#JFmA5v#J&!Xns+us^ecQ=Rl7&LC?yAZfFbJFRnWq4p-J=Hajj7-Hp#mBbQi<;U^iWGf>6kL<D%J3t%xyHUk=tl&j}}Q1G9Pl5h+1%o_Klk-QJvx#m@q<VWrN_$!h0CfJntfK!eHxS4pJpS7UG#orU12byOeDD}9KvgXC2xlrNF8iUKUWCL(bMW6~y!V5U_*B+!nmp9X|qI28IfL~8rMZLY)a`gdmkCDhv-oi(8k_yzKyiY+ZkViLk@afk+cr=bGCBp+Gi!q>XWtl|4v6p|?)#SDn6QUUQL{+^f1T*u{^5voBY8_DnGUhP`!Iqjv-vT!b8)#c=^JwAW5>^#hxyO=xPJ(s4$o3@Pg5_&e2VxZNX{<wLlJF2!{;76w>ryrxo7*#tKmhz=MJaST(xjZj_vijU7;q$R*)@K$V5W!XD5H{e!PQ%0m-}feS*|Ye%=Eb}z-V%^gskC%$wdH<opOhWHU=nop0s{iD$ePFe&d*PL}nXqaEiuGzc)Fd!i^|g`T1x-fIkX%%)cY3n_Pq78pge{lcK?Zx6e2jEGMxCLjnS6aBt9Mk07@vbar1#^0Q10kP@-jQsBfj4hM;zoTzf4IOSBzuHIZ`jj17zrvT<Q`nCyjEZzzcc$r_62u5z%whwM;Q%5_ZCffkIN2!*)1V0X$%DN<*Of?^g0notcm130AvCop^FO_47$+a>V(cn9O*&fB+)ZFK$6gh3|TtJxjCQPl15c481+^Z6Pv2%=?XJ<1|_9;C+q9}$l$`&AZ1woKz8c9*mn%KWqKs>k{w>(>Gnvn?iElNxPhTfFutci8<b*>*3F2H54sk>`EW9OkulnjUhVxBg%y*Y|#6>{ZMNUCJ4h4B*Xm6p2eeBh?|n2Z`&nlwv|p+zL170x@|xz=`k;ChzZysQO{<UHBlF$X+@Tzs?TPkN`nS}4+Y7A*1ua1#%(FlmqY=RFI^8oF}`V`o^0wtIv5FKAhAlw|kl<!Yr>wUz6fVD}cx{D!tNMY3lHH-O+OG&|JcVZT_#fPWMwq`#`57pVE5ouu>~V_Z-Tb48;7>{jQ$TvP&yP`U}o@EWtGOX(OuM8(R7a~c`az^g5}IXt4?Kfq|>M0Ne)V$d5@rJ_ikgTxX#P8njyLNabt=QDK!1xdCbf<asi7<hwF(MjngXC9Ee&5}=74g5y_ZKnL2?#{VN*#L0-o&lk%{gdk{7v)=}u4N9_t{c8R!E&ZR*WP6kb^qSVEJ8{=;nP@8;p4l@Po-2ZJi0YKNDTgQpoE)(_)!6)36RblKoPCVpdm3CYgb>;`NQZ`Z;l2CEM)!VSOR9odwrz68_O<sitPWv28p{Y6)zuweY`G75Lbwo_XQ!k%%gxdgA7zQ1eyuCFF^oHX4M9qtLppnf7b55w*Y`O$C>bP{q_G#Z@oS%8#LQYmQM>~Fz<CAV*1=nlPs<5osumjZAz(&@c;kP|0@CI0`&sp0-CC6;4HXov~J;8Eg1_Oq*_g^;>m*q0$|BuBz@sW86P~6WwiZm6X6(i2GiP?4cBqbzo^!V+ZeU&RPGi8K-#&CTUr(SB->xI!#W*#N$1;;&bD^C$ikN6H9+mpdL53vPbYU@Nl9T>yA^3#l0n$Dbqs2MPR=Uf^UK*%sb0jQ>eE;aF+~Q5MsIvYap(%Fcnh;oSSTvU!s~bv0m%&jQ)X(xI`=;(d)xGn$|(K2nxzplh^xcIL0bWF02u^8L2b|93D6%B%oW=5i>v!d|Ljh!hg3?dmqn&pu@3$p?`cWz>b8+@iO(_bZhQ+eH!=psgg^oYh+AI`DVt|S?FR*Iad$pr-zKJ%@<@7P38UjXzD6sIq<j@1nrD*sJKWYkC*!c;UG8vWx0yl?H>e-XNTh*iUO%jQ7ETf?V`J;JCgNB$Ug*5EITpW^$P@P26=g<thGJNXW5E(H#kymDP#hM+%luJ3cKIyznHGK;Q^;1f3c*v-rhYwUDZ`nv(KLvs)<^kAF)xJWO(;=N&{Q}`7DyOWZXMo;I+ISFIuoR=<5WEO)JKGf&+&nXL=DyPKBLVTu|%aG(64PD=8@YHXa5AfX40&D7iXN`<nSq9C^_|WN9L+g-N$RAubS?7U_LJ!yZpQtvZsnbf>a+x0!`ieVI6BLY2*5;y`iBWniQddBVaU$8ZaL<5E_c=e0UjBaL|VWK?(v%_%IQKw{hQap?3gxxmaqoSZtc7t6gTJi#!hFE-(<w(M_>QttX@yDav|by}VY$`|d7}&&`KV+xz7`oqF{=ct#PTy-5h81+lCXjCxj4jG^d1_bcuV?8$5cXEGU{S}`y(wPGP2XGP6ZF^6GK<t`vFp0^;K^MT<FQSVU@NTpUjkEjzA8mrDqj)<@<Iw8TJ0YZC&d=MlDB);w7XOszcO8V`+?{>mgQ5N4l$X4cB;X$Of99Rf1IRic0dY`eSq#wWi7al?{NhJ0J(lY*KJ^gDU6G+JgADwWzH|*~BQa%caObCtiL|#)O-)alSOJY$AB40`=eg2yg2<`9J@!NveoDsPYxh{yi)iU-1gi2`t6{-9vf&Dx}Nn?DGN017l(P2XfL*R=na701~ef4F93<MHc3)BSgXsXoiQ|)~E1~kkXW|lMzm#L?T>y)unwl($cvZ|>YA#JHC_vKhy*EU*=P48-1^X%}5RaX9654!j)#_ZyTXys!n*9(OcVS4LDJgX2z<9gm$NAVsMbxOcaG(S|4FM>vbL46care0fFZSI(>5*W7?P8A;ntEikJOdF}Uv4(RHa{$#RamR{^s_lENB8p|d^2a-GM~4V!d9gY~>}=oQ*fm2jL2E`*rzi?v81n@0goUD(QEvf{T@A%P*P&i65xy(I=NR+=IY1!Z#x6H=Fb)tFQgS%YDT+Oh;~OhYYo~cgJbVu8HBeV#fIHS50v@qW8-bTm4(P34VUKfS2h8TaX2;s8ou!zfAm<hU4T!+hc$T+Jz<u(lT%)^=g>uPjVTz*9Eh9_iM1VOJ%eK#h^yCkP1|EnCA-9yW3gqQV#epQ2dV+j0wJ5z<M$Cv>-?S4J6co(VV<?UV#nhue-!nWw;Zc|lFxBd6h3f%26*hIm6zl+_r_UAa_2eaO<fT2CnAejc)mFTlVO7fuMoYTLu>Q@kW9b-GKd$6DbW3StT)A)r?@Nw#OCiySF0rXH??ypO43ZjoR7PSt=)muNx@IIMXJKs>H&rl8Q!E$G8W&b2s$9=G*5h1MuNT{K7Njx<&I6g}j;%f|$Rz?mfYU<6E%1d2!h;3>0K~!@z_K4riUdi-x|zVgaDcr|7=VNY1`jkC0M&L%Fya4WerFqetwu$oqiNn}C4HSu-LTGc6Q`mXEpw<<VwntusSZ&?MW&&lZafmAY&?e`me<iT)j1YTbzcKR*w2GF@F1^J*;E;_s&y9uYuq{N!x<nPF&?8i9@7GZP9S?-@O?gS)Ttc=5}bZ^A>ZB$y#Ek>KA+EIiFB%kRn6Ec#MSP9_iOH5)el#6n{d_j-UR23<nu5)n~)%^6OkWkxT4Z}j{$S@-^(7gPZho9Ydm-FAyQAL6`%2TbYL1^ez~XGZEq{xQK%-Xc9~?%TU9ivs%XnDT(z!==EdV#<-7|0i)}OQ()PVu@hxLkleVhfO~0;x6{<`#K*gFQU4!yxqc5&N)yu5g+MH7g$12ykQ%*NIs>|i}t*U`C6tJ;KZZ)Sv*X~?v^x<ONg|25sF+JQyx08b6v5V1m9|d!vn)z%T0IkH!3!30kt@b@Cs<a};A?}Q6Kch7!+H4*JhDw8kMFI(n1Qevfdw-YnDJ*F{_xao<{QIj5Bm~${dRE@RdMfZ_#c1MJ5x5_g!jJDU9y#ZnVl{#LTIQxnA4>Y}7u63|RRz;)#?Ln$E|r(`H%-evtu#r~^!Z4bI@JXQJef?WeCa=1eZ{Zk!uNhv(sI9!QjlaxNwy}})wT<3^-v&H%A+tlWm2d34OCV=671hk4Xu?50x-4IPI(hvHWa7s0Jc>>8wwN4WLTAY&goH*B%-c7N^h)guC+RVG!g|5ZZ-@eG!RV!&I9kkWkF_PGO3fy6o3_*LW4=h|4g1FT^u~nSWp%u5#9|&t%#Vm?N<vg-FlUR$1;53>T;2uW!W3%fmu)&uunzuC;fq86>b)byGmb!SA+l7i*+57sX`liu$Yjja6)wiuPA%=&xTfnkW!8Xf5W~mIN_Ai-6!#9e~j%?dXy1JVMn^~k$+d@idRc$d~ZqNUq2_3M&hKe`7=gI`<n47?Y}0SNMu7Iv@HoFN}_zwde%Y&eqUCM5K22<6ZZs8t&Y&XAXc>GeCz3(ErIf(ye5#yw5<P&&i2_)%1I=`DKGldub)vuXFHrM#0!$(ngNx>w2tAPt!KcNL_*<_$6!9OU!~T=lmy{;BGVjyHF0tArVf1_Ztn4phqyh69vs92i#YObYwkEgwjsa+2FI$>rrSJ37!Q>Pkpyp|%EJSHY;1HM&lQ_%u~B2?E;c~101Ot&XL-D)__*A?=+{H{Ky~bfTTWClwFFgwDyE~~PfhK(wR_X~A_5lB)93Y^!+O^AJkQe0smBMew+vRYC9?LI%M)I#0zC^ivrE_ZKV9yak5F43F|1jU2tj-<RThcDSiyBPid?IO^7ME-^TCH_{;V4>F4&V2$eh<CvIOFwR!PD)p*hwsl~)-#;FaK|lA7R^$z(p;@e=LicFX#=VtguJx_5kWBh%}rbib&ypoG$z5ke@b_0sZdKhmu#SmS~5<t_Kf{~E?!&*MO=i`qi_99g;$4Tb1Z{^;=Xh6ecX@ZcAW(e6k0**>i}Bc$w0^#vvjWFP?>nKXJ6Kk&5DR%{&bNFa$LuL39v01gz%fua~hBrR2e2W(>&7)s6Xu#DGKJ*C=~L7`C9ORd&5im8PoN~?}f1BCaSqh?T+MW)Gsi75a9W(Ee&!-I)2OxRnlV~T?ef7LoFNsq!ln~Tq;N|dKi9A%l~G8A#Ylaj;Lwfa13wMwO0EHHyPM{p<~kAy!P0Wqpj>qg@+-*E96!(X}O>AN}1Zu7HGkkEQQ<F=@`3(vbrBlHO^Ij^4+I({e3_}*6B-;1=Q$EKLRV7$0EE-L0Ru+#uq?FK>*SPGPZ5bZn$1QIN6Lm?KTba>ygapeW+zFXeIvIP^RLI9!V+l~(3N`JS+348v}D4kipNTF{(Ri{%I9VXJY5ksNT=U|P0eX#>$V4jWr7$mTo%Vx9LY%-Y$%VrZJ<;x?wKf>d?bO=ByA>;G6-u$+Fv=3(m2JpxMJv-9Bgf0=nNNt!GEM(R75J+H1!KFk|D3G;mQGfL{R%86H(@St<i8d!DEC*k(8mxpkx~TyGAV{M?0305iN#yZpG?b)q94O)kuY6NubgiPdk6BUy%^cS!9slUi?RvAbM=41tS0Zn!?ngKf${^oOQtRCAS_K+$GiHn7kD4ek{22*hw?%5@-(V-%J~C_?FkmHUysN<+Uo&$3MdB>xFAjBI$V9^%#{H~QJ^MS06qi9UMMB}s|EC%j=jx`#E^}jb$;+~_EILlY+#7A9>xtPSx`hj%M#@m5xc5X$2g{oAK66z<ss|Uko>d3w72k1`#CuJYxJ48C(7*=*jOPGZ!t-B5WNbP)pE`Ww`Zn?F*}xU%tU(HnV_)w$v-cms!$Ye0GwRgrURm*v;d#@;Rk9U|=Dk(e0NWa>oj%8SFk%(ayL@6k_Au!4sqpce<BoEhS;L)nWaM$CYT1ZvQ?Jg?!SYDjG?pY-C|_HQ%Gl{16y<M@?L3FNJDw)gU9AmnSKgOO*wKJ=T^DqN;#-Uo6~nNpaga<@qyqzp=(A=A!975j4p7vN2(X1ajwW?LIhl466W%p93m2?r2zOPyfDA}wuU(egLK5Sri)b<wL!3;<no8s<5yh<b%t+F?JOzW$Dw}1xVHlwC`_UF?Z!#>=OkUW+e#<6%uS-fyr*IzGe{P^v@3yB_(a5Ebc}^S^bx5(~(3Xna^zmstyUta?yV32dHA>l4Uj+#g_7^?b`9GvM*9XR_);U6fW!fCCk$|C#LRnPA5F9tzQ=Z89c+qf~z*Eb=%9$-!xT+m?qqwWv)BPkb`7k*&j^4l|<cxAsn$M&Hwe;vNLJ_|Wd=MO2TNmLxB;yW7<LGyJtDmA_DG+(5t0!gWF*>|k5g*ZDm;v73&S^)6P#B&cc$p>wDqw@(LBx%%V1(ui*OU0RwLn&iQ;F(u>7}F!QPe8BlwTutqm!C6Eqt?Ad>|b}yW!QWei{zDoHhELvFf$s2fu3AJQkrx7--Ngf^_KZ>CX9M-0?AaGSEScFEVT}<M$fDhr-XCZIECoBqMQn@0_RydIQ%V!GDEDwAiAR$z#z*w;uLKNFXmw0j6EMhgs8%<2Ycap!#!ijkA+F6n@s>EEf6hL{5`FiGblDaKrHY;{fCAD$9z!gL|qlVfr#aqs)4e>SnHqX`q5?O7Ael)&Ft`B0ool8c9B4&HHRxGywblxSN#Ngznw=4#z@MHETO%*)K~s=yF4f;Wa~a{Ep+nvX=rT0b@FRZ*rP4ha*De)|-oPXdznXmBn(_-TIV}LKrXs%sRqLz`gSD1D`>VNRTKT%N_=o!!{72=iPCD+bj=4mz^B~cV_7;M_Z7I6FC!Hz6*#OWI;zef+X$X#QJGb8HCsIm}H%72Xl8iHAQ!EhEz@w8i<_QG?Y8VAprM{!^Cde%~l-P=D6bIvH}w2j}SIR7T|-6hf{?h6*4IC)rYqEfK&P)Z$>&2<ATDG^kz9tTt3`pW_pP{y}hTHD{Q5_nC<;V!ka3YY7JYcOYDMt92zQ47Xi5cvTLx}BuV5vAzFz)-3X09%jAS)l%;hsVJqvKi0=MB`*<mXxHFRfK<Q}R)#jq@&O|M(W=@FN%8XTyOhrtTh)Y^|hFHvfe_a>rMviN?qD3+=!h2y_Y|xqFTaqsEl>FaMUJf?SD#CGXAJC<qPyfMDig|l>#N*Pvn;~@8Gy;17YO0_bD?)F9JYz)G<u)5Zrq&|qj`heSt8-drCk^5b%3ZB0N~zy%35UF$umV8}HnNJk-N8m|KC58XizO3KGn#qjHcWzPIKyceEHJfl!eS<CzqLgd)`%G5KSY^~z;CgYPE3H>@BjdKIrc_ZWKva-Y(`MA&Afe6IzdLCG)hJoGg<70_hbjLW_-6@>oVi{y%FXMwc;YhKBYt+ASR51HTy1QeuWEw2`+UQt`TnmTal=9bRxH{*pmAM*zZtRh97ZJu@b%En5O7V9pB)hXLmV8pTT0pFh)|uooYfRa?IJX@_NGoC2`Hc;FC0`2{p%(79WX7LYvR}E#Rw*+t^0@<X_l;I*`;fZGLcKEh2_=a(yaWt;lhg;15QyIW@Cflq5K)T-@S`dDji{yOoUdp%X{qhE|%YPS8clDU4uS_`dh+v3ofsb{Y4<uNn`fOvV!CP7%{m+tSX|3+XIz<l8yl34Xu*Z>@RlnoV@QuF-=3`18tZmV=5d^;f3rZ-1%<+zBFAbG!>%9jL61mo)|c@M=+Z4?f3n2OwN_GYqnHww;`2A-%^!SpL9|Y~R#~KBX&p`xd5q6t3XVFg2RQ5_Ly5F?`i*rN};-?0NwB02ItKj)!Qh9tcwvHeTb2Sa&s50to|yU%NPuGKNM(A_36{WqpQstm0lA!x;hn2AWXZP4J7&9Ma2v7dmdV3Cg0TLl;0HeNet54|9od1iD1DgH&mi&f=t_AO+W|OFKgM0t}X$=z>9LDUv9ubbwmAswn6yVw{!0)2d1iZlJDYrv(pJ@<)fzrRz5Jj;)Nie8;1)MwzqT&dhn5Yqy?%Eg2NKXmt?ONGzYtD&9T3VqH%gv>fb@p_Y%ed4V5(ubZv{b%I)su{Rx!!XGU+Ilg3Jr0>#xu%6S}Y<g%7`Xc^R6zO_YC5k~yKvGMpnqA0}9uL^N1U9=O2^+D$Wo$!-9Q2hSJ^Cyu!)+CfQCu{$2%`Z$P?aYXP2M=Yh2ChI&)tCi^X8X|g9jf6Q?5rU!zx--<tSbf_DiR<+IOyzr{9$hFsgJ*Q`A4jE_scdwiQHupVJ$C4=4r6$0FKgRN%3f4C?;8dK2Zf+BtMh;yZc`!8O@8Cz>Gi5&=tw2HA>Wf8_}xrvkOVv%yT>P-!hOseyNFpyX(5NxdTD=2J;EpR7@59Ea2zl&oBrBnKx*GMuLrZpb_^-;tedfn%g0(`urE^QKrTA7jT(^8D=7@pmmc7eY7GL_i#L;}|<hL;<>*{^WQo(40*ek{l0<B$ED+T+KrS``H!w;k^gr3?X(VZUix&wiuxSI%=-tkn3Q)7E&TF=e~xtoo{Cttq?e6agAJzRu(ImF!?JBU*%w&_@Zl<@(f2XFomPe5iI4}TAj8q6+uQ?xqB{KY)Q)Bl;x3__Tqz9?UGJ_2<;9(@XN|$zDXsZFmTf`fcj>$)^KPJ0<+9#LVea4*a4SF6$>=b9*cimh|GdSTgb?;8!85tgYHbxV!KUQM;NvZ?^bhNq$`3%0DuAvcGyIPG>WYXuwqfb5A<XVXDwwUkXMo41CgdoY549aB71pyp1+*7RfY+Fiqts%i-XTQDHAs)WT^-SAyrh&Ov{boL|+MH4A4abL@WhL+ECEoy_N4Yh_aso^P0hH5GFB=50rpGWCxnk#8*_pjrfJOH|C{-5+J(A(?}ngJ$-Z1lrj7ZaGOft_yvJT`LMs8oRsadWgBL$J+)q9swjpW6eV!&j_a><lL@wdaY&6r^kD}4h6)4uhBf-?FoHqN?p4puRs*cD$S2}ySQW$d^^7?{K!N+DxKbBpsjZ4IV{m-{It$tpE*yaEaqUW{t>J)EX;6ZG(@cSjumqAk3nnNOLVdqHB!tGYxO37~6Mv%t1*gc1kfW}*o)RO<0z{rcd|n_@b}54{y+Zl^`RmV&XEb$tK&<&f-m1{yk6v;aPYkIO{eX9}t#ZMV9_66Jd#Dk$-iH@^etHz4LyhOd!}3RAam3+mj%xKEdoFC?ZdS38+#|jI$_`U16%<;gtRr%%hy^w((62dLhz6<7s?wu^)|{6z&N>j1SGVZ?EsG3;iM)wb_%fn#yk2-ZIA5xQ`|yd>IFP}yD%?luj@}zyTSYekxT~piZKmAM8PvM7CS#+7l)UTuXG1S=?IDR9pxebyoqFfOI@(2-UTJhUgdew7+2m7jiYpC|$$;hp;;=D-_vOjEthPVuWcV-dI03CFT;(yP51adjQ!`rmt*{?2aBpb{Y3L&OQBxuzhdZJ9e1_`%lUp)Zz^;)TkeB@fL=r7u$Xl$9ASaQ-6Ff>v$lo)40`8?@TEV&!un32gm!206(cFgMW&pmM1*TSd3DJ+N=hP<2usf+w*XNjo^N_vO!~k8<vx2d_Ju@!Tbt^wh=$2W(NJ9?LD7C_P(NV-UJ8$jxLk=((TN1|FV&+d4(r1^WBzAe<?8=nYmScBkFh#<oY$|#;sM4X>o#mtW8NjLdz~ZT_5eHe#TTasktlR3A`hY69*Vbg&RnDkdmLDOY@edQ{r5Ys_iyRe@-&f;6aA-OIj4P@vpbD?)?5BmLRxu28rrThU+LF`1z)AZIbej#ym>cMFayU$c$H`+%KBg%_k2v6Y9K^S9j?HWj(b}vYe8Z1cZ)qObttYhGc`-wm5o2yXMllDZ<V<IPV?v8VUq5S5cu9fre0MARU@PSkP06FZWdsyYZtkR|q>S^2G3ZV(%n!pXP#)daaj=^HgYy>b4a_<Y(qm%g^juTbLnZlo3dE+u-**6H9a9hfl^rX>(;3MXRG)`LMgrWNemk5T1nqM~R_L}*q#8GePeL0_1xG&&;u8bMHS&qiMG9mGBD&b!=3YUN-NDAkpZA!KeKtPWDagN(miA_sZiTZyMoKi3P*dwh-}Sc%@RH&J2P&n=J@&EtF^}hyXhYW>2%Ab0JKD%U^%tC5OqGouVA#cvZ-|zuiuAON12rQFiZV>nyp){IRiGZ+6!y_suy2Q$N;i~h9fJY{$l+#mN%;{7$K|E@@-7XM+?sQ?=;<S9f^#3Xh=RljYQA-$$paBaojUy`FD<+}mr5MjU`j|QaKA&gB$)}W9UIP6Vefbd9(NJo_(YVF?KWIj17wKj?5hCsx2kqV({}W`8Mxu_xYV$8e1>NQn(>`$%RtkyqLwMk8IQ;eu#Sx24Ttn`3^Miax0Lp2vN#dNQtf*r+Gg@yNl^MH0a;NpEM@7wO3p+ba`U596*0jn%#h&VZ}N=Rgy^JEKuzv|*@Zj=$RHqMk?xOKyas5YNLE5ph_QK%t>F~^0SkU)w-v)XCLLHdZS*;|e#@L?68E%gTqdd4JglWzC#FB&vv%3W8`4B~JA^@~RduJ8OI?;PE8$_nr{M22h)jsz(LA>}ICWc4ZIGQ}bma6*n?5TzR{SzX29t|JNdM=!kgw=Q;G`EhBxu}-PZ8|#i&7Hs4Pz&oIV>MUg1-Pt`z@J+DlJSOPLFsW2IE*Ow9ZZdQse3?;V=m1zQ#60AlHBq7p^vub74DuVE#In#}DjpC{S9axiAHQp0cV|ctpTXq9MDTfrOk;i;50>uCE9XHUzy2^<A8y8v@=%S`%cAFtdOwD>%z3nnH5Epvh_HY0OBN7sEbi;a0ufSI<T60>NO>%Jn56UcfVX(JLsY=-t|Ik}lN1FC{!!Y3UPLR*J;#Ej|(D3H{KP?H@+N$vHU1n=D;7i%W7w62v9U?@|3&N6%P$j}{c7MQD%V=(io%*T9-kMQmNs#>6nG0J+v6Gjvw%c@(Ha=4ovT23?KfNw*P<7bVmCU`aBRYFw7lhtmNh7~Se9lLy$$*Gby;N6f>m{%wQPP{8)eQi1dh)rp+Iwuz9Vz=T<|m^vfTL|<=4O{0cwQs12z-zOkeo!iKUufrm`kFzX@qk=1&V*_gaYASP#y70$WpgvH>3RCSPWa4VioC!(;{B{sDRy1^&jBIu@s1+!&PNORtd$Wm5`~ak8|LFv@bgiTV)>OLMIMyKV$~eUn1j@$$g2cu0kz*Gv41ie9=;T0pM~-IZVlzJjgj7AlG3!|fmjhd6zPCS>s;st*!h5O3QT0h!WhSf@2&kovjRjceg6yt(g^(ZKfbF;2&1k;$TQzbnk>$9&!h3Dr$&p<E7ns9TeclEtI0yT)xOd&H12^dBiHCh5`_#c}biPtiLL;GCh+-pGU^g*u>u&MUEl3RM1(M<)PHMxAQz2;ld+x|bfwP$)tFVf!FDewT(ji7ZAe9);h_JEUuso>(7QG8v@J#GjhV>j_ii&CkV;|5f?WfjMR~hos137gMqbJi3k~<~vVWq_gv`MWr$L^f6$^4tRSuR45SlN}ET`K&=aHNq%ilqxoP<Asod4I2Ph-o7_S>AdhQay1gVxf8W%Z$DRWM6i|k#ad-9M?u;W^7nceHGxYuFA+pBwJx<+X(Vzv{PcvIvj$Z+(W_-U-1UuX#^x_8=khPniQj<kk_vSC72#pyE$ULC}rC@!{TZ8`XeIgiygnzOTkyh45wLHwX;*Cy80A;bh>l@V%``7Q}|-13;a^QkMTkMTH1)!SeAmSNXUH<nM;GWzJbi;CDrcb2(TD+tgH82qI^zri}wa`YZoWcp^da~zI6FUduDY9r(LzX?H^_EKjm|wgJu%4`^vfcaQCy=xu>^Ht5OC?D=rpAqABF=NJm%1y|qaRU3AEOpnU;0e<ZK83#4JXCR9x5iE|Z8RFLzapp#L0BmaUUdSW#QiJX_%(*F~9GBI{>9x>i~6ubvMh;icrH@?=XjaNT=`3$!aD-MTkK!;JIApYLD+6}Cu#V?&tdHN<A1(^HV=1U!{02J)ZE|=>62{GVhniCnZKF<o-07_~<bo(%&Q>b3bsz3&|TL{&QejkPv$TYla>VzHE(T?3GP%a57a;-Amh%tCUp+0{GN!s$#*R#~q2m=grDofnSm>0oB2qxlw)#VKH?M`b9n$$0pY5$ABB)*pRmr*^6=V|`L31f6k*&RpPuB9(Spryad*s)BHCNl!9HI-odWx9o&3F7%z(1oCb1LC1%hm$j@C8uW`D}vaY)Sq;*upDnsNE4JIbx+J_DH+6G$}F1)#t&Bwlz!mu930iB8g|0b2#*XF`u+{VkDiV{2JEB($Ej)18!EapD>^t^OiV?7#B?HzrbcwGO=y3wffH4`H;H5b6E?-}<pwK2nz74>@OYN<57Tos*%xC!$~arj$S^-jXh~;855R~x>X@3|GU2#Mqm!m22PNK;%hOb;uUGhVVI^t2;0m{emly~_ZNaL|2lbvxvku?yvw}@b1NhkjZ;Z+*<R_*YGC>B^eSyx|Cn*if{cN4e4se_RZ$iuylQ|YfoD5%~to(`UWR5arPSIUiV>vVu2->=1C=zk}>kvTv#yb4JEz)ps$V%E7x`S!KTo<Vn1{k{o`Kbr?(vZtUv%5hBau(ihNS9l(QO+gQpaaF18}U1gCbEdTWlCkV6+%kdOBRz#cU-j_mz@E3omk~bneTm{1R=-k%v0@<Z~50I&Gx2fvi|)FpSSTxj*}or^G-Q!ETkb=`WGj-et9P$%?(1(=3P!3e@XY17&a%2BAZ`LLLD_2xcvUSu6Zkq$KpR!Kv+@A8*^dMs{m@t2j=qm8n`=hMYUUo5MzT~nCn};`nvx|tr21mov)HBU3M1<HHFdEu`M+adt=zhfuFeDKSenM7)S?%GFb}J@!dABpLOEyH!g+&VYjRTyisBRueIhG&_-3sM)NWr9MfdnS~rUc9|)Ygcvj}aHonmRA^TW&`qnZY2$sbGF7KgAy4(ak8)g*e2zsKJ>f4zOkQ6LbmucDPNX1mUiaE4J>#ATh&=M8L1zFbtA8xiIpPG0!J<OjsVSPc!r-3~o&}DF9?RY}VpJKWxaY!v@t90*=v&@K0vpp#{L@L|k5UTS0)7uuX*3mI@Br`0)U0fx6nmNe>${#RPDdJchlwp-}XWV2va=v8CSXJXsy~y&ifRwtFoV}@1?%4q%wW_#=%FG87krMn|$(MlICwN#Z0#plDkwmRss|f@fMJ>pO3Zl5x1P@4WPngD9HKrUWvPHk3FOglAZ2h6D7U1{o!j%WN!U~;<TZ?9&kg{8;J(|7ALJ8zaBt~6W8v{o;`u!_tK>R2+IQUS@3eCV6D-ENu8`v<F#+YAJ>lPV|O$qRy+-?%H4HFY`We=$uNhHK_jY*P3IiJTb<`G6z!)TNs;7UQ`27X1b92qi~L#ItQFYuo1ImJB)H0O{Khmmr^f-|A6n~o}pRa$Vo!mOAZv!vf`zwNR!g1l*kH9(Kq+0Of)pZR2{9wfjB=^CJV`<#HvxjLh`lVC%CXEgagW;wcaEgP1>C44&^*cZ~J>e%(X8-n1;8$NYY>gGQx!izv5@BO@hPDryd^H%NTvI9#1K;bS`;&YB;uV!w@_w?&1>vC|(HP{ddDCa0i_|^Fux`6=*J+Xf~`f+=4WuOol6%4b6LaXLrVxUqg_IJNgfh)#q{8RBsP4P*Hs3Slh<~AYe_gV`E5C!hu*aKXb!;_<8f_}==b3n+ncpT>ESdl(&%7q2A+(Vki7J|~~)dkMcc!oCU!oi@L+$lRRjH(F3p|^U(Y{*eoQzMt;wL&+@%frqL!&56ge3TUN&p=AD-ZAZ;FFfCAb!r_2lGdw(zr(V4z2$V6@PJeqOdt^(ucKw){f3a@DH!f>g&S~QjQqD6Hdvcw9B3h&x+GKG3&1c$)}3s}OHlC+?0Mp>VoAl+w?nbIY3{39?*O^ER~O5jvLiDIBx|6HzQA{-oumG{nxDVe@1MHbL-SA6hXYVouRxc=Q6f$K>KJAKpR9|_&KY-lN)R7Q%j(c6CUhZ_x9q4?7X~^uBF&D!Hr9e*=i7Fkj7n%aM<>3_!CP@+R(W4^`KjroLsxxK(SLKyhI6c{UBjPLV^-9zrobyx%13CqfbXsp!xP?8Ll-&=4sg<p)ZZ#YLIDl{v<}8e3IF4-SnwkX2qy#+IByP3EQuvPmtRf=_a3@y2!#f9=M=d3RR9<N1$#*6(znSdfCBF;Ek6}V47Hh*c58U?J|;B?Ezkzb#F&H~$8wc?UFEv;luiJt1X$Gq{IEvv@$y%?`4d9)z0#O<FI3eA1-ao!Aykt}x>peesfM~*+B*s!c)EC_PHf(paP#bk&wf6OnQPcVa;!l6m;lRrT#jDs@0esRVT`+qyib_vVj?<MPAAq<n4#s(S~I;<*?Pkq{BkE@><N`!(FbBR2b*Zc$yWiqi%$^@xU0<7#{o%!R3@|(79Jp|fLz6l$I!^Ud3<)g?ycRQ+>wrdYnx}+#b|V^#9r|nn^tA}s&kuMl(d=-#D*mtkWh70P&?Nt2ZNe|56izMxfLPZd)qVvavZjJn)HnZB*!t<xG|l)eqf$?!8#M6b{k7fSCr@{*BFT<8zZ3)+_9RE|1k5E+M$M)Jm&7}t}>%tC^R@Ig@6P>$zb9paRLlzSXP7Yg&J$eiS$mP{c9CQhHkPg*(}*}lw3j|xub>b(3Ut}MQr8==_V8Pw=bZ8DhNRVem)Cd7ZaoiJHdF0+%gp16wqI=-^x6|_N}ZMBd44eE$+3%sz}i>GpGw_T_wTc@9=>sRwmfSAa<TAnC>^)lTt+QsJobo!mG8&n<ZJVk}-IV$;FZgBoHu#-yT)Qv|Zi%`*+C>M2j<csj-RHRsmi@2U(zUs$bBqo9Z5n;^_&R!o6b=5KpaDr0ENmjy)KIgHLdXQBJSV=;IikXWwuuX`#>fljfq_*c$37!@8KwDrW5eD-wD1+Bh5>M{dwVoH@0#Jg}qiv&Nk8fQNJ8FmH#3js8Y;FmIQ>TtBgI``1FN){GY+zBlT1Ua7O=F=1iI3%X1^CJDIanOdX7!&w5RT$Lw|9mi!!&TJr7GSm0Ta*DOQO#2rY&x~mcKw{~p5C*C0ss=sEH8_8|E<cshL=$8=HgBcL{i>YsN5X{i=DsLK@F-b|$D;iFGUnYuIkd_^T^ZE0KyhJGObhV0K9EFtjP96jY}GUc>px<rQ9*RRV-nGr*oxK!Z?j$K({HPUW=}h@BMj%LOrB6W5`8ZJ))U>i60|`LuU0}GXSa4+S0&V;Q~2j>6G8n-XqJARcKV>m#t`~c>xTjA<HzGe%mrKJf0sPtpqoOFnIS|lDhF{K_Tr)T`CJnEFTLK3aW^|#xC?o>yx=!{hy2K*-W)p{VV3&1tk(oOcBZKg%gcmqeMAc4yNls)N2|^>0eIYdQDkHyTm;55h((PP9RW~cFS@i*E^{uB$fP*Tn3iRb$h4S`E+ZyzoBV^dM{Y8n+aprB_v_-)=2!xvpLx!O2+8cLgIQ`wF{1B$H20n~UT`gf1pdjt=HJ0N-lMH$5lHZwwSrpDtYH<k6^U3U>9j)zG}$Wg3DFhS+g)^iSI@Xv$za?9zALinQ<8e+%XQ<^hsm4bSNm1vH49(WA?og{z&DMUy~{B(c$e+ZM~DW_#{7Z6Q|N2c0~F=CENf<-)GyB3to|ZG-VrA98Bzd;n5nh064jnBt<DHpOAG&AvsoQJ$g^7kW`=zE3IUD;JQM7yqigiwRwUPW%7lJ0!z6rEELJz$uN^KB?IZs2?}|fq6<cFFd4_!t^J$^hKKKgh?l`1g(r3O*x=MnoBqEGwLQ(4TI6h<P+Myxj9@Ye*`*Bnh;m1_04c`8T40&x1axOh>CDZF-!1$gj($&*<4+hqAy8Ps$%O^_xn2o>^x%x^~fu`eJBlky{GuArJcX%$tNHGyp9n>G!^+9@Oaa=9W#5PrsPF!}+9RW#5KZk@IlU~g4#g_(;CNOr<AV5BJw`)Bu#VX@fiCTd3R<dzF0MhK}ZA><uzmKnYaczD;DYdgGdtB9kGk{m7MJ;&*S18kdl1%<PTpm5inZ=w0wUs|7;3B|GxDvvM#24bz@s@fy45uI#+@JcSMj*}6(GSx0bTr}W!;(96=C59vQ^y{+?tZ24H0YXnT^D(zL9wZUP^q%2_^1~>gL`AoN720G4)?9ZBSXpNnZyoMl`9O84k~yFlvDW<x<dq}IXY9(sVsw%jB%jF!XU^a99)6_N;ILKq&mp(V8jg%z%i<UsC>ax6De_?<NroQV^4caaJBgPBioYMIdeMVUL8i9m60GlKjb#fOh?Z@Wh+aKwwdlsZmM2m@CM13WXfK!2PukZ{71<R<5$s~MyNFX@8Jk&5Ki7uO6*G!(ycA?vW5tjk3vnzLW-k8Eh13pAc=U&v|X0fD4Q<1iSCOOBIGp)`Ve@d1ew|R`sBCWOcl(2=+`I!^*5mDt?^%*Rmlx%d;`p+YV`APHv}vpCci^t#iA`}YXyOVTT3fHrXB)zU8ElsT+Xr(nD+i0s^2A$ImAwCna{K&n~PV3b})3KCUyh>=(p%6Wsx8&M+fdN2GtJk)g4TbO`lMleE>Ml&2PYO(#)Vs7`@M^MoP$US+SRj9SXy#S8W5#n=bVAoy(Pvha|34g<(f4I2Gz$G5X=V?8gB;v1w`DN}TZvcvA|xH;PTqOYB)9q9&L+rw1|kzS7JPdS;Uln(=6_j5xkcKdp^oIQ~;1n_T?&1*-h5qAdCa@%|b!0iJ~$x%>|7ojglz#<$e9zhg?OgN(sq22x9T8L=-kQ>?Qt2Ct=Sp=;#oK?r#<EO@GN9>x4YmBn24$ETG>oLW(zf(}1S?%ClIf<{r=1evlncpX**y~G0c;7PvF>Cz<;YB~B`dA?!+5Xw5?Ea;@E!9N7pE1PSy6&zB`59kI3J1{Qh5nGltI)D))KUMW;K*Qr)1ezL-zT1>?Ep{L%H0$t?fO9EY=xGLN$=p53evHEk&fR{aT}Xdqh*EzfCKwr#Qt8)ufQmx*Kq!f2qXy?@)J5s6ueJA_V}jQDkQsDw2a;1eFsM^(RXX9Re!>xf7A@VjK6;z>te5ru6-w3Sg1N4(ksHWZKcCZVZ82wJ5raB_ElsBZ`}qw@m~>zL;;w?yO@87W7O<wROvq?MHCFzu)D*Ip<=vtF&_n&{L(NgYFt8#H88FPyHZrDvsny^T>v0c+(BUj$v_`VvgG2kCC{h&T(gfuvwFd7q>}>zVxyi7V%2@XgaUE`uUfB6KAjjoCR>nZ2NOQd;W{1_A3A%K3!REO9(U-NL2slE1=EqMSKm4|WxV7-PyN0Lq4#m{8s2DSAXS)cg+%?whB?j_jL_y&IWOy)Wx;hNSO97F0X|3m@TBhj4wc=yCW`sn9dW`Da58(#qj|KIFnzp6Q5JE#-;?r7j9FO6{vI74tmW3XCPovalvU^8k09}oIRP!}Au>$7~Zp!vVA>k}(%5}?MYP_qr*cyDRAY%p}aEh+fB7@Q6&rEfvbw~5gV?gV5Ujp0@SlNSh_LQ+|8L#+;_fA=fL9|71QR;(I8zQF`3un;19p54fozMf?>+&$6cpsT@R^*1CF)nOjK@NZ7p{gmF8d>b=M@1$I<9t*2Hi%58al~r>kWt_9;yer(E;Z#cB-wJ_2=<4O5)qUZuPfr0<FGV}=Ih^@3NW2{uJMTs4whg!N)?UJV?~Csp1g806#62mRI=mHfFRxiGxmGyI{+y5l@TCi-T_&Qn`9@2S3{fSOfQpru{ANoTZq%69`p_i642<E3jenu8q8ny1&ZTaV`Qw>D~^+mXQ)FvC9+?LviHeL1cMG@Roc6DipA%vPjIW;ds$Xt2|y&s7_M0e5gZ79)lr6JzaIm;Zww;4P$bu@0aE4z8Yze>%p~(9FE*?kVm)zh6a<XLDg=TVotQh>=W8DD=Oj=RB;++BtOM|A5E3j|=7hvIEzEtXX~vNl1=^U%69~j$ckZnFnF)Ua78oEA7fTlKuUKM%vBtkkoz^S;-3Owmv-}JHw|XO{t~Bgh+rpGn>dXkz&4?s-M6i6-O($^(rz>Y~fDc7kHbWCqjMkp0|5{=>&eytf)2NKlE>*`X08C_(JVr0+{^K|ov;-jFeT-oN`y+!n-F?(~U7ghL5X_gBmUVD98K%8eCCs}U*-Ch73kN@SW~ijs`J}k5TEX@yc0@lqrJQlOv5IjgdP_wx=T<ivtLMgEg>Qasq%c5uGWw5>+@6NxKkhe-OwtG)($<iXm}q5#y<=)|`vm$4c5K5F5()jd9F;1^AP`gwJ`!x;c`!88Xw1OT%V2~x+($6)Ac3UI&9pMu^Fm>Amb?bdii|WaeYNXn2k^P0Y%)>C^$83ITI((kE8>xBcj@g=714+Qz;V;?HF+kDjSo!P*PJbtlZ+|~oJ@gCz7(Q|nbIf8^(g`(n~=B|;k!VyrJe-e<5T)}FpoO9Vh)|`x2d(Z&bkz{QX}EB*1qqi^TeEIr%N#3$onXpgn|70`o@7h{G3}uVG&#!1y#Zy-46J}OIoN@Ey^PLD(FWrU?`6lwnASO%FK3BkCc{ndRnMI3TYj){jJk6>$W?2V5Sk=r~54X`%`Lm_Akf%JPVnm$a)^wbhS}bifx=IaJtC~<P@iW!T)Y-He2Gzw<UxzpKx7X#gPRli0j7Ga7hTnIo(wBN|49EWR}6b6W$8@<39$+4T~}kjuyRH@EMPdmH%8B)Yoc5PzGZ2Hz<OB7>y-$%GPf4CGyk@FsmQ=y+2FC-10HZz!KxN*kOZATb0UkuS#VH!_;IQ2FFoFcrPIa-OA0?PZWsB7tCILP}s>Em!*44_c1{Q9>(3U_qp$(g-zX5<Dgo6D8QW2-yI+IHKNw+O6s75Xt+0qoi$5#;M8P!Hl`4b@viJ2W?=7Cdm@*mwv+QEc|vI>U4CIyc~6a1{HMCAE{NEO@<5^O%!gTqmj`3x(JgJGGOKxpRLftzM*0cOA8<-2QaFqIIb@!c2U~<z8LXE{ORhUNlU2C&ayJ}(5iv$j{<&gzuX}+!9s(?_IBLtXcP)8dWn#(@^+X;&Do_)>uf)C)&Bg0c;U{Q|CW=7FXNGbcJk#&zK3eEFrP9sAkS)iI@aT;pD8p$0S`eAlW_*?_SWSza#UzQV{ciZyD7jfizz71IkCH~lD}Hzfp+xA^JSF%^ajkzL4C->Br+N}Z7cj^GL0u1?5==Zs;h@H>n_-A77Hk_!;jTfhRk)&vU`pB$plo30%T^xXw<ksdfUEzvV3?4|7UIz+Ad`qh?R`}2mb4wz0d&tPhlfUpL)^oj-7QIrb@8H>-R=J=nd|1qoM<{-)`C9;x4Mu*3PkcO`&w|Z!<lJFzQ^`G8i{>2y|#<A<6UnCA&87?$F|!Ffea8Z+0u0iU0RYgJ{nV*e}|30PXUg#iw(tmCy>gL4zHDxg2f3O<5UlJ$IJ1UMqJe#mIHP##a3TiNv|jM{9@RW;;F&0`M|?%>I|*<eeH1GCrR<E7`vF%JrKjeh<IaVtf9A9lrYbX4?J%vXvF_YDABi}i|LtpW=(LVeUbt2SL8g8<@O@PE>^|c)AsKZ-guf>Ne-Ufi|ZDyMhTYN3+l~7da8Gi1n_o*F?%dze>UHA5ok%XGht=ZJww+Frrl-2r9SY*sq_O9cIYNYatA`3G*S1~UICKl9?>HYz&6${)pC&LmnSf@C~q<Z&Q6f$5Rafx00pa83RSIPNVl|2a5Mp?>a_H$Tzuz=6mcraxDu|!oX^NL2YTv;PBTlY97Z+YFJNo;wL}yHqhN5x=O;I3kS|bBwW^&+21nGII1%E)NzrwN&u<a~p0D{Nq;&6?Y^{Y~EuU4NE?$s0w67O3Qime_<>A+os8(K!dU`)Z+{`-0B@m4raeKQc6IiWsE~*EQlN`}25Yzg4$~_t{T<RX}APnFX$n1Oxt5ShoyDrxm5>(lo$UT!%w+w?ykODXfkmd#5&YWc<1S$+kv7E;k)tNm2tZ-cN&9Wp8E@)&X@7L&s#q*Qw;`@nI37*H2lH<IUDQjgTwv(3_f6NTyl(!1!O9uQ8P(hnI%(ygV=&QJ@K$Yjo1Sk-WWMGG?NVWuQLLKT3f}SADql5O6L&m`5P|h`n$DjZaE#If~x!q|y5%HoYB2LsNBEDs7u!hSOixg@$b}a{^WbniDgGz;LiH_!s=?W;b58OuJAEg7speE=ceptX*R>GC*C2f%t+(SxmdXE^af>ZEHOEW;LRTlo7R1Re)z4#~MrHdWp;zGo>UxjIAkbhdzQTU}!q8@MvW5*aS!WxLhB%C4#9q6DP!cl+8XJ0rnal8<=FHj5cgy_w*lpcK(aWgD#-~l3wZpcRzh-hF=KB-zrx~OD>d5c3Au*fi=KZ59Y)p1Z96&NU&=h6OKsVwk-E(^-o+<WD-nRU|E0>|%8vZ@iR8jyM@J=DqldHKJ|)3S`W;S!uf`&M;0Rg5{T_^5CGL<SNI3>5d}?r^TQ@h4I>6u4EKvGEjfHl|rp8yH+rSEVp)1dub0?*Q07(=2@*e2iF*h&-Bf5RLwk;B*&F0X5bzOP;ZQSE=b_B;b&rnKW+Cl&9yf_35>b%|e~lVUXF`;RoDw5sgbIrOeMp?>xARwoO8K`;oqA;9rdDOW?N6qP7;V`qBu9tPCE?o~!DCCcr-F{)qxSQ5Q;dZKKAM1DbIHS0hjFZsy%F6xvuk1gJC}&3-gIkPa=l<>E_;{5Tl2?!^zpL{8JJ;G)y!<Bp!BY1Aqs3<sDLZ{AdH7^a+3kO#=)nQ#P(&c}7CPjg4w+{`;X;!n{-;Ro<-pgB=KlSwqd&g7-cg?I_1$`}*rmC$PKqIvAwBlPUD7~PdEsfGsFuB2kM)WSHQK!y{mJ=LgbfP8JyY403+i<!^T$Dkh7B02%)qGcnPXt^}x+&gLrgJE-$uxp4sOWLuTvvgTpTT<jR0Zypng&gH0p}6$LMIk0Wbf&OxVSV$_Y?<_f8_d>LbWZQ^26<p24zX{|SStL@q1u}Mu{*DsTVooa@+vY$Ge!Sw)Z45a7gp{n3dlAUmCjUR5M9!dS%q?2%rp`d?gclJ9VQrkR&{72YbM;oq-l@H=+|ZEH5F2nfg*nekfqeg63&%^SzCvo%JR;h>SuIO0dKK%U7V&)%z}qhy7viySUFck<zI`&ZzY)dMPTlqf72ModE|u}z91>9hBQ*sS2q9TjYf&xQLuTtRs}wxsq|)3Lf+20X5vgTb{*db!X1KwLf&b&2j({jqJi`sF(i_>msf(+6}TV2n46~DY2b?K16F&i3~6rO!B3<OMyw2UHfIrjHtT5b3DvalR72#8A8r-tM{{#>ddv%&r|Tf$4y!;&7xJ7pY+m`|x;7yJy~{XoV@y|t)G}Y<+nH52TQ$k+;NzX3%HJUVf>G3N+lZz3Bj+9tzMg5dT3`sxxCRrAp{CQ+k9O<uFUdd_)IP%6ZfsT8ke=V9tm(0tMH>#~Q6;2~;3rI3V+(9cxSQsFoYED|0DJnAxR)1+WVs=csti6^VUV%IiD-L_8%%Pvn?#7vBKy(gl0<l@S!kMFzxnRz!FX+<7@jgrz%QN${~Bm}Idw`(<ed@-{1G0(b95?9S@q+=AWxFKW(j)q#L+`|8bi+tTMBpcD2F5)ss>mAK+{uL%c*HPWxaRZ_2w3uf70Gj*vT#eY_%6oVyZDnBP$5@6V8DQf-|c)Rl^C`fnVc85J-ofhx8Zzy=01|wFyo43!9av`i=ag*V4k%YXBTxsl}gQ<wK3(Pqx5Hat)7Ec8nKqFW2`M>5c(nekC>v1&;k=TH)b67#2UhBU-9XdurgdMpLUUI+N7;r8Op2MWYt{@+$0D4^;4G#<<e?7)$hH<Peo#$zOcgU}?6gD4AC{<P$SHqy{5&J5JmCxm)1B<;Lh^#X+Fg*j+NpiIg7w3cUnBzKh674Th*cKWI`7k~iCDqyamTZ@e&N-`?G8qU<rCDO&+S(z`50i~Z0k=aLlEgtD<z?$5E}2fgJZh~VTe&(N72t@-GhKfz-Y9gc(H&lf>Kt^H0F{@z*p98f(G2^VN4I4TLJPR3m%*=GU%5d@eZz7G`*dZr&ZaLu?;h&wu&gCB{Oe>A8hz=wJxDHYq%h3#3_Vq$7&kGuCz!36<<`PYVS#O-(lNa6i@OtA1o6Quw$lRrHiRlGAQMN(&mFL?Vgk|8?LA&(d1xlZm=guj8lY{zF0y}^zND=vNj8|+;fGNQ<E?r|pswoS9gmuw|g#Xm3W)Mnd*CGmEQ_w2Zg3~LqJ5QJb4`9|+WtAU4ta*7%kM-a}fJYvDy`S#M)b$v@6My+D#a&o=>NL+#VbDdVZq9nO8G(HFD=$R8)CZzD*8~AzZ@>q^oqR0Uc^|>z7>UcM0Jawsr-hfZW)(UK9)NpMuznQ)%(AJvMNcv<|o<BzpPS7DO{Uz;pArwMR%HNT^T(+MYZN=tX8+0<xm~ymEJUB=*AOc&`>htXTVRRye*#^N>9cz^P!=xNNp3@4r0b}~m@zJC`F=zYN>hvP=2ZJcxj~Hg9V<#aohDQYh<%s_hnPK<Pps5^X@-1m*zTCc_nasjS)V~2reOA|hlxBu`!`Q*Un^$yd)gT4-aq<b2K*qK!abwz&%1%yWWi>GhV_BL`0v7FDnj0tp0#ZzSGZADH`PkDDlM+727lY<DDEq6>wTg@l_g>PMx&c01Wl*7}Q_-Wj9H*LeIAk6x(qPF$LEb!qx5({6p`3a;DJs6MUTlMf;-r3N?vWk;<^2|J{Q?cC@Q#=b08duh&Tna_TascZ=^53Z9*$%{{~x(=4U#3D5UcadJQpX%4YQGt@F8CQKfkpN+bxK#b$q&XMTMR$l_9TiOy9*>f`l1diY}{Ia$X#7jE#L2m`;Jf)DSovMYm6cfes6LgB{EaB(BVc6~V3r5<;i#^8%T$U@)3>n!HQ~?uLb2p}`)Nd(00ZH7H@IK95V}JWd`vnVw8+!-Q4JQ)-|?h_2Pf3R#P1_HS-G>|48|cB?dvH6m9PfUdw##9#)cxPCj<+Wn7GR0@d=JP>VU-I1PPXG%{`U%VzDCA-!MRM1qJ`gT<DD4^yR@I3)~{fd`a<({f=9WJ@a63M(93oiy2-n{%0m_eW+?){Syo%1uQ5f|F53N)N`{}1`PHU!vJitpQEuQH}3_0=vs=xt_-9z$1{u05*4|0Xe90*c2JI{e@;cjm#h-U3T|58fde%13G=2}niBc!JBC`$K|vDL&}ePUweK2nxit$P*f8x-EkhDcArE@ZFq3zGOK}mIqg6N2Q0+g_VanP;mpegHc3f(Z$bhXB;fG)Xv-_e(h?_wf&fDqxPlk27zvOBfn6M@@BzU!L)bQyCTPmGrwvi1>y5k12uf{P@m<iJ>+|W18#d%y{rTs8Mdv~CmRcx=Y5dVY`vc|-AGHm;e)9s$LUIdyqE;cR_-n={m;MhBGhJc-;vn+InDQ@(j7HF6a(>YP=LI%GDD`YC+DnUF04x7FvwvDa5%M6L+eI1-y%}XSPJFk0;U1(X6Kye-H>DC|8^6}17T=q_{AA><ZH1x^}`zf=OKUv`UcBBE&iy670=?k5T>a=cE);m9<yaWyf=oHS?@?F=4%AxNbgF7=HJ);uFXZbuyD@>j~4AJ{IEF6!Zb5HEafxSeiZm=;va)lU@1-M_$T|JsgDl~1hV+J-2EIGMwR$XE1^#$T8BZ^d1_$lZ^3+7q5e1j@59+7rL6xKtNX?8&~2Y7R_tkS11f*erywEebb{c#nC`|tuz9|kZ+dE<{&p}V{gEm`#OMm6X`+n)et*S3VRIt$FNl@28t!yBYSm8?lm~`=2x)#6W{pCNL(*r)UFUZopTGOH`*N2h21+b!jii4@y>Q7-K6{YJx?`vfEJ#?Yo~J$)8f5`fZWu0}|4Dy*Rs6*<#0HsM41XggZw5>OVV-4mw4Wr#yShf@kId!W&T;7sn%!H`8soQ&Jowg+0y_0U-Z{&SV1gQ47~9xKokaD-rz8koY#vCRNlOUc1OXfT+RzAi4ykV9pcae2A)IMecsys5^`yn5cgwdfp)((eA}3j5(O86i9kzrHco4x@5$Z2bz!7I5rVLs-s|lgj`A~0ADg4XfYsUWTo*$Iw_yJBdt3Q!+t8X>7=p_i=541>%iT~k?E!qN<j)<UAWgf!wT*gW#`IMzZeLJK0H3qyQP3g#?s=8|4Ph4k(p2e`@T8797<gqUL_CfI6G#<C{N)ui3DvDwjm-=5*3Qs_}c&+QnI%=hyd_?JXZr{RtZNR8csd}jY(J962kLD2$(r=``B$_^0)rpdgg0i0zN<vM<a|Itj#FOQv6sP+~ftcJ+a2l|9X(cE!KoPU7ep@5H1^$LIJY29W$;JC`3RunMqxW)4PGlKBQ~VSv9o}`%nx!1`SpoxMbLCOh4p9E}^9ZQQ4X-4VTicULEB9{y<W~B#NGP{Udq+Qt5-PwOJ)CvcJL`MIHrgyfY%YGDENq@o`%8CLHnl+@u+6bZW@`tUzLK2r66iHt_w0F6lrYCvB_9JFydgl@UN@NR%|zeimM7#gQuam<zOJRSaKtSpv{w`s_S;;Qsh7sa4y}an<7K*+i*A^71?v}vKmWIB<QIId`4xTY2s26BQc&)-fu*S-P)2}9#RSCYQhP^a3p7hdg6n!FpM3ni7WO)xu{G8)2)eQOT0yvH^?Q&YG~WZC6k6bXTh)sPyOQ%ozguXKBnrLj!2s?iVX$}EU__m}3lH;aVGfQkchE8)&$pT}URE`4tFVsniE{#IK+EvQAM5rA%sUF0{8d3fR<2X9XY9CyW*yj4;|$>Yg<6TTnyNkl=169CX4TT1%rJhj>mQ~W08Y}cMN5IyJsPpqG!-;#VPq{c(!ULPoLYZmMCN4}RI%hedu39ff?}UocDKfsC-P82#<Y^dB&7%QbMBMefg5-)Xb=1V(`(hVS0VCUdkeB7hpQa<d0Py%5_i;CiiFx7LuKvg+%KdDE*x~r$Q?+)(bG+9dqQ~__xekFOSey2KZUJNl6U*q_M9~!L^8mU<;?6FS-Cle^fS%lylRc<9^?wvLR)j7%k*Ac1l7n0sGnGGB(Juji^BtB0scDNH!ZPRja$pivJRU|hiE;Uj(LQt6r#>0FB3#|xi$?z6<tEV8MZ9Q@)9{ZfZMbN+jgeQr_g^KutPGqv{4@DC4gm8z#kuRJd{b;mbtUpu(bHVDXekZBj68PjO3ZixC}Py5fB}?2`7dNeYBrEgt}UNW1^>A&C;Zf^;^bC=;do#`G^~aX48dvFhoVWX%>%ToLn{;j)_aq?&Gt=x>ZzfV(Y=Q*Pao{za8eN=>+pK(Kpl2l&6^Pw+krv-ogNI#-Ci)vGKhe1hb+<U>kYI5yXm)sHBW(f-u&MMQy|6peZouX4w$j<mb|sjUg_ls}n*v#G92lUA1P7{J7aYcaL;xp~s!H1}5qR*F;C1?iV6LvWsfI27JL$i>ehNP?_VU-dhwEu=TD>F;JK5z$|p)z4_SjRn|o+_D)R7X1-CHFj!#pP!v~%L|JG_s!y|$aB`gBJK24*mP4ihV8O4K0RA7}3qXSDXnRb_)p?*EU`%ZLzKD?wH6cW-I2=39TY{fm&P)5#+GXxVa3j-^+cfc`I4<d#srE25rFmg-==sGka%|=H&LlLQYj&6N^p&XE=lSdBCtZ_N?@Qpwk6lcB3Gtqbiye^;H~t?J5FH|9<@|luazlF#lRC+EN(b?Lzb+_9m(*f`>GP}uTl5gH@!{*zfz#j*S%rj+rbfIj)F@fk9@y)TU)^_MB9^%;WZ}2M|K)J^9?eTcKUWgIeuy+X@LxK^1e)Glc3o4$p4YV%=%!y#K9*h=S{GJMX0D-iAOD(Qs3<4}^nlHehB9vzgcorc4t;udup$BdQHrCl!he<u*yvB+v_0vtAQD<=5u=^(s~<rjhop&>!PKQ-A#q^o$%^v{z2vu&p#+U925c0D2PIyY@8|JPywt7lN{cZy6#t`&*OZEPtpTRw9~0ObFhN@>L07S((t0qig031IiE=q4yrChvemW9f2z{9t%3mqV4rd}sHARF@ie-9W1s{lqDfHy5xQL?%y=l7+voAnsjcu+R!7)$yGv?+BQbd>kTWh-WT>9(0OjXR1v{pntam3fh%N<Vy03Q5Rk?+p2$5rC=g;r-fj7hb0fc2BX7NFgf626nU8sp}`1p(BI9kl05!hTa39t9u@#slrf(kdekwS^ZMKlD#%ji&AoSdh#gPDD%kR#-;ve**r{9<y?EPe07d38|7ow(qc6y>C;Wy~|tlByBT6@vCyqIl1~%RV;1??G5!L93mAHWZmdDRT|}at}H28{K~VTIU-M*FCwI+(`D86oj$vG-{NItL_bKomfW4S2X+;y-5^;i%qQ63g)dNktwHf!ui6Ihk5hIeDMa33FBoF|HcK)q?RpS3ZQ!RHNX33o>G89pd7|6pKOzH*YF*$ZRB^j(2t`N;iAY&l`3)uUU^F4WsGAZKE99{C#>3L0Do8*irW+;BHvcuwb{D+@&UpHKe1oLFoR^@$c_`EPb|_rN7QAmtKi6>|O<II|y3m=H;Rj~c-19WTltpxW(SFER3!Dmg#n2`ga2J^dzJKGT$fkuo{+yHHKb}3B7=;^NqWVr7A?_fB_I?gT?F)q*3kO7B<9sAvD0VB-b0voERhIRmIgR*DtTxgKw0mcQYIO!WCWWmIH7LxH)WeEu1BQd*6gvu36cTHswvkC4+{rHd-XOFwXHA<!qs5J2WOeUwg=soSd-A{}gWoO8zk({{fV@WhUwT^*b=-zR=M%pmJhB+nFM8~pcrt9A9zW8%DKf*=>O?p_-$=1dW)u{y`c{p>4!(AZ@k8ToLyhMmlE!%f1}Z9)bg32vYMD=3Z>pV<VehfTcypLZoc;=wE~ar!S?P^i6?A#I-{}gN_lOx$IS%uDE+L}ETTjx518lpB<6*Bxetsux75USDJark)0mlW)tn$Q$7SocDA<RjD(eWc^7oK~9oP)K>-su^IKkOoGRRGgQfX_YCiHhbO0m=?n5Q_i2AoGO3D9KMvl0BOKWCXM^BajF-0pUe}vSxGP38oNCRfYFn{WtQ92FG^>j*Qf@;M4imv)i>!>QO0r%l&sy08^zJKRk*Kb$-fYHk*|3QR+!mjgRbqBln<I0a!ku2e3;CB=`ni-vRRW)JBcgggDZLF60X!j@D`!v67tLr{NA46LFNiC;;^epUSG3P9)gcZe`A#9>5|;7YY9<nxZN)O<(QP3Mn8ty_=J!-OWS`?OYO=b7w2yFG)rqDW$X=5ss(W-iZbblYYMNf15LoTZ{0$9VmJh=@(@S@;SKqh9)o^DCE>ZaH~=%KSz5<(@<s|AY#)R#lw5EI?Z(j1Iy|IA}OB~=Az-GOEtKLE@wpqSkO6d!O%hd;^H1#AQ+>``e^!8Wms~ldSSMJ@h2L9$?`Fwg{i^~kRoxW{o4q0Y`3I{(sXS_>hgx6Oe3{5Fchg2VR5|)OpE8%K*;}6hW4^7-)S@@F<3&$nTKZo%y3<k<Afs~b2nz<^@Ds)+J?3NWQR?Z1UIe>=+KdzOXblj91U(>&mf4b#v<=5eP&6R2MkH5M`z;~&z0kfK7N%Is?(#248vgsQp{f!t;(v{yY%POyr=WRmG~GGmrVxigFpEhv})>??b+8yke8txKzt@ri1cXGAtqMqPC7c~8F3du<Qs&^KygYi{d20dgnKmoD*UMAs?~khM!z2SD|&%}omyIJ9LPfrX}TV&c!ux!(#Wl`;IRv<VyQR&kQf%p3)O2m`XCgtW`!i)C(BuEh{)N)N6S(u_H}bOEr#vE*hEk(dndA)0l1InN`<zCE_(tr`T?*-Uo^gBF)nBDi+Hgf9}|REKnUKc?7&}-Pmd7ATVA3MpVKSa3W3d3t{W@S54hC2&#Vs{gqO;Ff*3g4<}ucratL9Rmu%!sj_S*MKqlKN1TCvEE%gp@>>BbNZWSpl2$wLX&s5?Jstd?^uH+L~Dnt%W2WcOb9>Z!j7)`4<_7F+8XKA-V7^MT$IxX4*S(=P?-mH|aJQu>kgQ%+{nvUg7dZ9Mz!kkj__r1C0eK~eST~m))ZE(r4jgb)Cs4g-h`+nC;6KwrGh8xaZsbgMqGk;A7LI~9BdRAK3Y`k1&1=)zlvk>j`v`Y(ch$g7}K(cg7)))q+fk!tR6;OYwrm`w?7{&#QSRrFkH$O?ok>;66RDOKb;HC=xI{Q8HI%?SKPX3zpXlOakA@@xaFOMQrqjM<6Lhpu}krjOra(mpY#kS&{3llTS{Wy^9abK2y<w)FE-R&XAN^1*-`Y3%F-=@PCt(Dxsuw;$ipphB{ydTJpwHvRx$A7A-1@dJD(DEirWGL@A(EZT%1i7Q}0d+_4M0l=xLWw~-Ac~89%I0N?L+4w4G~VZ2@t9ZCii^+$U$RaW7Fs|N`lGfapccc96S^{-(R@y>(*V@=NUP?zU|Dpf1i3=f&09+r+;SKdlu{~ecO#TC!f{#(`a@L3Dh{jJ(sqCiXaIm^>o{Y~Etk>yaG|b$LI-!Ji-p?Npm-5)M%|;dyF~F^lsF`ZSVE9QmeneVX5=|3WV`O+St%OJ@c}BrzJntIGnezBHi0{5hioh2H@AF8Wl2N4SChl}Y111q&lEH48{_L6Jg40}^#t2G$^gvrj7w{J??*$D|4Dml5prd5rPTvo|7e$DW_En^B0tBve=l1vdFM+Lkix;WJ!#o@$~=nu@lHOfUIM~BA&)66Tr2OHraKjdFHB+50*yHg+T3hQw#TXRe@dVh4`rr&1(yetj*2%O78tD@rWAcA+^1g-I^V?J=;+pLWki9X>0c<m(H#<<sLEoP=z_VcDd!iROyPfYjb06YHmXrt$y3Op5PU}K4@RJ<d@U8-6nUGxIdc{0YCkmVTTiJ~`@Pcu24MSwJL?2(kDqm;rdrNU4CIr~>)$3t^GAY<^~mO6!ewq=96@dFGsFppY{ZN~ygxl(Mr%zxE&fEqQ&nt;=*qk93bE^bO$jBrx3U5zyV90pT0}P&>ge`eMiG2zNhstXSrrBway&``_ZWB9H4W|Z-j)o5Wg}O-E}&4@*3+BO1O5yX)|MW_&69PHG}W71nM&1ba4%6xRYP!}JE?r+Mol?IA1mL=DC!|9re#d|x}~^=>s<>|a61pYU7nlR`eGgG*-SFFCt3le06dI4LjlqDCcEyx>05Kw-+x0ZZ%z#|d^nT0Y=@ZflQ^?xLmI;vZJz?jwfHyfO_6lDC9J_()4%MgVpS<B>okGOCxtl@*#}+Pqr(KC)#^ILtHN6EtPo=$dX0mE-X3<U7Sn<$MQi!JPkN2}gx12TR;Fd|qv^lUXx+M$d;PVgf7p{=Y?p!%v3YUeR-kpCj6x79(x??1(tEmA9=w+Y%o+Ek$@OR~kQJDHejrwHQA-e!e<w5K5hT~=%(MuOmLuR7JUV0G-;%X2zYjOh)eX3=gK^GP+;GIhXh*Bc&nDcxjLt;gJhO&?d-x?%6o5Ct!{f(Ee?~A;7#d7xM)yKtZb<<`SCFb>P=yLw;S0B3sv~ZA)I<(0r(_JMfZ3|&tekbDoY~my-%1_-)M&3}?ZA-Lsp!cjrUwLCz`;5=vh5vCaUCu+d5Mj6-bOmI#my{m-iv@JVY(AMYH_GfEJ6JLa|Y=*^@+TV`#RFJY?s{BB1HEt%PPPu$-P`K#Ceq031I%p-;H4i9>o^pd};YCM|db1J7Mkw)Q#6XJmj>DL+e=~5{-2*nhj_ru}axo>7Mzm1vYG_={&vG^!5jfnoN50VtMREs@B91AvpqrAIPXSl@YB#!7#U*Jt1A^j3tiVKNv=5m%tAAw*RGzbXohhI+6__J?S>&VW-qk4Lr^YQ%t7ltRuy7#u+;y^!(k2nT6<?O16>uN|JVR1^0%&L^MQFz*iJiXl)^p3Tp+e-RX}!K(*L-b$mJC@Y$14bm&b}!l9{FRs;dS2VgNLk~7@6gLMbvi*MM>x|!k%ojCd5e955kOOq{Xr@SiB(A}5i@zshNWr#q|hrnPSR0Ng|SZ(*frGYwWexFEy5Z=O$^&5+WmJZ|<%3srLLa@Ow80KA%F1ps~;Z0t7ye^CgTo+F6gnU|fzL-WI1OdItFJt0&C@|+At)WrRoqe;O1Wv)ANy%8z-@iQv>iVVbfWU|1hVmMxbBU_e-Z3pi7*%InH!NAD&>(C*wX0+0W9q9i-4Kyr!P*QGHmLc#Z4mM9#>rd%-^7419beiwFs`<X#M|DeuzaJI;Soi*xwV|Vz%H=)3l;pIP+nV4$D;RQs_d)nJq&L*U%k9~bexcFY6Bf7fx3ofFu(vZ5=PiUk)xB1PrldY(>Wp@Lw*K5qv7EKNHpRPHU+a<B&KBq^B?zIPd#eYV{0@MS{t}WO+yuip}7H+vpTTYB_QkI6C)StyMXxp1K(+)bdjiMsFStw+p;LeKh4)hPwmeoh>DrJ&c0p7OXxQ5wIHXAt=eY2pB@xM;CFQ-Y^pevO!O`qq6w$0KagISJna$}6>Tu9Zyq=sR3cY3M1PC8D`;s%<{r$H?ZF74H~%f7(=5F8=ZUlxi1%Sd1+3j8(Du<QfZlyT2|?@4TbNCKWzEjwNP)4DCl1#0K;K${O#ZqNnOOqcfMYr~V+>1_(u(Z-8#ZG5sy?_M@%B!i0>Y573!xJl<Ew@E^QyAn-bI=9-q?2q+UjCs4?!%$!Q8i+{`m<W8xQi+(!+CrD)_Fsrmr3qu-@YR`N^p_?8Qsm_azY2>s~(zS`V>OS-y%4cP2VMh;nDR1Au8deKx2%EPKBnVtPD2;nhg@(Ap;jc#h~$biVPE2fPU#;^2~@?3o+6s+{&cEcbL%ca+0w?kYkE3Z|<_T3Du{9G-qcrUBT<;Bjw$iNv8JRpA6hGcqzI29IY#Oo^FERp}CO<Dk}ajaXIY507`H6p9}v*clEs(Hk_JBw=f!mVjs)vu2hcyPNm>jMGJ_gTV>M9j@#fdatYex#wjg)mxv7+kD-|F^(^t-smAA`iaWf(jR3=)$Q~f$i`)d<o3}z4T^42o^ZBAe*FOx6+i5JBy+jaz|>!k#503_%>7477O3=iMOebO1ld=8AtpqAS%7wU6}SRD@71~wF(&mP3n0MX@r8<djcZ!BpC8n-Px%)#zEZxGkTe<xd)}7;iUSy-$}+D+kyhw1d%U;&SAXeSx0@M9TK`5&A`GyED=NkPRwBxbf!W=>zU&}+jtRpJ7S79sP;7O@X((Zgk1y2IEd~kCrT|s}k$5)j-|J^d3~PMg>P>|{DXi;1h<eezBAEn$fs%VRuzGS)(e`ki9T+UoQ3RazrI^Ow4*dZP%R~py&vwm1EBi_72)rYSzppi@zf^oMIKKJkupf=n@AtRh6t5CN%mQ6TR%l0JjGFcJ8dwLm&V)Y#>_%c7rxZ2J;^$1rOy`_)-ge*<UGB(k?O%ukf)D-)#f#bvQdYo&ri@KdK&*&)d~F$DV}x6P^y+ROq6N_Wo1$6w$_8K5K(%ox1~;UlhZfx$ayuh@=Io`9L&{c3le3*Z_T_B!*?<^7W&q^Cx@+v^@{!3)v34dVC+C&res#dvdnS|IK4m#y?c&dy4<?0|N{6U?K#e~Egb(D_EpC6_w8sOZr290xt4CWge_Ckah%`9C3`^*e_en&J!r>ZE7{Z2N(lX{!RoEs$)Gd3gUxF1Jn5FWiNrla5*YWBUDeiO}lKY~JTwLFBAT;dm!`CIQ10RS~cqkCCMsN#(W6*Xx3gg!AMP^wtZI(SbH+a&Px-G1(1ZUK({MiLcS#is;L?UgTY>k+~mLvbpwMRorPwlDSROp&7i{Ilr5c`yu*cZKL@!^t+`3>pIp!De6E)>f#l-uYZB{6%}#Q9%cmha$Bx(#4H<w;!B;zb8ra3bL=3;u~+9P5ArJ-cCKM-)>;9oFLg;Ob_k2Tt8)!pSKkVv&%dAY$!GYMn)Hy5H<NzxN<6y}vNk&e#arP|hw;sY2oAeW^XF=E!(uOO;e#h3J`F$Ulw+Dom0)cHCIILKrNrrh*xmR?Zr9_B?CrwO=mYbTI36G!DCC64#-sP}lX{%59Gi+UuUv)96SmYbYw?z92J1D%!!Sj9UVv6Y?JhOnuAKilQ_Y@oK}VBV;b|ae;6Sch3&X@!^vIEyZr#Ev`pRuSKAEB?^6H2D29B(EHYeu~*kqaGs#DX&)AvIo);2;Tv=}cxkY!wYFXeoAyMTdv*ii_%4LekK~2XOb<>}g%y6Nb<WcDT80}$>cEq!R{%Cul?y^e*6aQ}!Vm`&$kTK?HnoUWCnpyhcW)QfeOZHS-8_S?%qpqKT<8E+WPpCfLd~o`e&(a3q%}Xsgdc61M*TAz!Os#JqdX;`q`LF+<17(mgVOB*C<Yiat)rQrN>4RsO--<+BSDHUGjHFu#Jc~woG#G-|K>G%`qY5P_r~(w{WIg802;JqY;d-s$H8YEV;aD+oRaxTkhhC;D$36aU5P(A7K)Lxup6h|Ak7|vKA?Ovg-<z*MEf4a8e-A3)odm-JLzHsh*h$#sk=x$#dAIcni3ZvG<FJ%X^?j!Vjxs^IyKX7%O!%I0hg{W$blZv`t9h;I$J#V7yv8K5dhxkk-$FLs!&i<adiRH8&p~eTQTki$g#GDO)vT(mTe!WkS3^Q%6~3K6Xh1Yt(%$EFdZ-zVXC6BD2(sG3L`@c+@Ty=-a0RGWHuB7kive;FcJcGA^9j)ze)|EuH1QY$3BsF$^>RzTN74neOCd2J%C=ykW9G7X>)mz3<5d?1Esy-t$&^L@~vJse$!MMz5$Iu%Qs0HN#57)^qVO9f)P9NMm53ZQjTPXj5JQ*<Kx4?C>M)nQa*1Bnx%(4zOu(Bt~%mUBoRLfU98>u*}o=W<`Mu7tkbKU$?2Cd0#U~XxHWWq1(>MG6xY;(z>fzk{PF@oDP2CqisW8rG)Mpsn)(#dXBCNO_-q6zzbOH$0Sd*1rZ(IojIP;5{yQY`vWiWki#fDC1hMmfh-d6v#uORHjL@(H!of&8@B_>T-kbR%it5tm`{9&Z#<6`P8=KWu0t_}kS;&NnoqMw<T0mkmb1cjTR&aH|D>l)O(d4_+&2f86j13^P|8b%)+&2OL-ks<H)bx~k<j#%U1&snEys9EYQ!!^S5^TfB*be9kpoyzLp#`Xdmp+>&iV~$QAdo;(9-Fxc-KV#OP{)P#C}C1LZ+@v-2soC8w&8JEps7$O)1!&a#yPf6ds~9lnHx!NKytHC!cDP9$A!2Wh8^$jMohr4e{}i!a1$c|MDeqlTUz4etWWrHHDlGw<Mc<oWnb&ei>T{Oa|3Wd=_8|-(-Lfi-;uP38Xzp^uhxED?T!5oVLvYDmt?qv@<nS|ovNM59krEbX=+7*S{8AKj_Z1<S($8eW$hJj=P59zSp>mn>$B0V!vk3l<nbqJHWlKtla5B_3m-iBg-9^h7F%k>&n;nc&OoeTwmDbL^HyUv-P2pide=H-JNRQF=(QQo148V@bEcht)v(AtVsPi#J*`(kuOi<%2qnFeNJL6FqpI?iif-Mic=!PI6@ST6GGmZsHN5HVa&TQ$OOonWp8U;aj<9@yt04^}hf?LNr|GhO23YG1(=d~;p^tTsb5Bd#g_nX|Tgh5YS_az15NJ6Upg)HfTY&VqnU*p1Zj>*E=Qalwcd=#*7<yv}Zt&;vN_pr4{61WQpDMrcZR=Ibt2c}lR#_RVh!q>>VM@f4m(o{M9@;5M%PDn_7@Q5_8-y@(ZIa6{S6>l;uPw~TsM|<ss64SUmKXJw7AGYMSH4!7q=Z?%f(8&YDZuT%U&Kb(i?I=S+*NQJhjdblTx_0O+5zU{jj+>I!Bzi}JE{OQ9S+G03ggpudK7ImjcB#jyUpO^-)o4GG%>1Rj$&7e*u)*Ta~8fRtnUjxbK*b_&$8mqg6Jqg<uxYw;xlNa9|e_pb7?a7lb=)={E|Qo$f*AexaLAjr$r;5XPHccG?&vJSyE5Kxs+Tx!wvF^X!gOEEBOv^(=BWhwmH&hklRLVdx0__K9N(**KJ-%d)&HR45XMflLl=JMgF5VcjviTqdy6Q2fa;L>E|Zek;U8+%~SF@GPU`Q+}(3oK(;YT*ZNVhVU%7#lX7T?vS+=+Vc12yEX;+feI*4}<5*a}TA-+yD)4CEQ-If#Ni_U8@AxIe0+&!Eb2pSPZwF2BjO_T=q9VVfJowfYSh8}|Pz+sYi^Tn>s?u_-A{+ot<m;G?_^H$VovBI=u#QGK7&1c`i}KZ{t3)ak=zgxHT`KQ3;nwtALhOlK^iz8*%~Sd0DQztQE*%>^6ByCy)wH)-V*z_;b`paN6C}=9y4fGR+QtDWZ<}rF@4gxr+-KTW5~T6ttwnj74AxCWE}dO4Wk67<Mmb-Z>zU3o0oY!WLt}=!G#QyY0qYkI<?p3AoXZZe)JUdfk&+bBb39_sDw1mPJ3wr}NKlFJO)sw9J5q)2kMR~A!aO+BKh+E;9~l<Xp*@qzqqT=wIaU~i*;fQ(UIuF68GHi@f~$OL@E_b+Kv&9Jx;!Svd0{C0;wz(+C+)d=W4I*YUW+2TX5{<gRuC&TaaalVwsI^-qomY$OnwNlp)j&EUDy`|o`~hHTMsUB#pR}q2VC4atLpxDQr`{z7$lxc0(;N8l+AJoa@TaErI6KuPl(bZ7e$O-C1JTJ!r4IZ+GET5TL$w}%Pn6`c`!fKfDGm&E)qZ^WD6_`U4UkMjfqB~-`8)kz5@Knizs8im=}T*w1JM;!4~pFyyCwJl1D~?NQ66OCjls#CQ$`;D@0;oJgcXH>yMqhQn;Q7q$J1;1uabzuQnd?SIfQ(ahc8RXWFsaL*QTw5OfF=oo=%_8nocad_ItQid9NUf=}gE)KM%IaZ8)<GSKI`*0<tRTt8=O1KCYu<B`JLbme={mN>0U%e-A8Vu@qrQ<fhJKE~r@&W&tZtorDGj-~>i7J14w0p@1wj_iFX?3shC?Gp(EU52DorR@c2RogOnbeghFE>P~-tTv*jHt}01pfjG$ew3J*tO5+*EuCl#Bt8N|3N@nG<R}q;3d7b3`Bux2LS;}C+)Eo@mpM9_aQn241Lxxj8pCN3DSZZ%q4{DMnNkC${7o79grwn4UWyb$Z$0X(eTlmZM2(NIAoZ;2(<Yf6)USY!De8WbcH~lJ)fsvSRI%g|HCNWf?jf+Q8b^(QwM6KK*GB59tR6FGKVH2=K@4-h^+9X_=_`esB8Z0sQha_gwjr~2lKFAki?2v|8KLCc^$tVYfc++M8P*&S#s?k&@`5TGRPumo_9PRdIVyfRT04oD23pJE%xunWqZbH)s~gnV4}?%)nT)Q6Lwf`>-SAgz^@hpCH8qP#R>jJ6lnfk{2I`NW&U&SU8AwBoQ{de+UYSLch!d6X)Rr?6V|fq71S7nVpYHDAqkj!?8DepPfA0%aZZqC*GcSO<B%ZquO?MHR#Hp%dVU@B>I_~jq$fX$^@oxglfZrPw1Ge!&gVQ=X>bJ_^-~eZ(B5_&SM*47djawHR;w7wCMKNQRV1;s%Bt>uEwW20_dEnMR^M7QhS<u|xsh+}t^L~})pR^wJbF{t3MQdQp#LCo}y$;Im8mQ-h0afOIjVBKHmMHvC)>KD^WGP{sT!rMtq1);-E+luaRDe@MEd<sAuT*hCq|vOeF#&pqoJtcvt5$I>FdL)6?Y8KXV-nW)e}@-pOO{akir?qY0F#!95PtlLmvs7UaLHq8n86-r(>#jIlr7TyI^&IDZ2{Mx#(R3W{(3Iv_urJ1B&2z{$}Joy;fFP|GeYT9=87bd4-|$uA<+i;_wzJ@8q(O*qqphftlqff=&-t=M7}%w7sdOb!3`PZo~09p&oE9Ss|W6SFbQL9d(b7Nes-7}MWV}wAa1LqRqo}Es`uM$iKtoF($`DCeanikd?^WQ0;ja1l-h?9Y2%xS$)equ86*;@P{M9-2;kN&#_@K(<*ev(AQk=J9|(16y_@Zg@w)eQ<e?pm<*-nj8y9Q?AP*4F4qOFYpmD9x@Oi{0?0HYwKs?J!8^yR}10Q8;@~Sb_Rzz@6J#<V7*#g8y13PY+1Ca1qzAAC4%^k%AZk38|EKlO%!vvJMLTU$JFqbl=2A)EPyF{fiR8pJVoiGuJB{L2=^Xec8wLktTS`n*Bq#ON*2wJy8pEmpPL#ThYt2<9e(g%lYq+{k|o`u6n^(?-LSbl>@0XmGsdAgPDOm@IZz|%BJIuX3kD^Qy>e6PCm^;IX;cp$uR+V&~>TRE$Xi#r*S@d;xu0F_Q1Nl+SMEA5K2*I=RE*aZW?jRRM^3BT74_|;`nN97iOF^LOEjC^TD<7fp;I#Ljzso6*yfn&IvC9y<bk$LRxxn-|5E2Sz6t;uw|o3pO*ZVjte?X$xe_y5Bozk}e+raz3~XM0G5*&xgwB)2aM<AZsI*y4dl;#nzhL%?2$Q(#OzoVqY-NgzJX4T^a5v7=Qpgqjfui9-#F;0gGG7g|l-+cnLz?*9T`A+Od#jwLMvqmgA&%hE@OD!NcadkCzy{B}aM1n8anNmbA)XKpV)Vv9buUxSUYN|Rlx_M8oYS4F$H2Bw8=c2}=$0|Y5Ve_|mpcLyu{Cn89}<oPCI&|GrD7^UGU&@YMK*o9HO--K$^jhk@Q|DZWS^+<!aA6DcQS*sDK`-_x#xIF5u8OBCHS<doONtjkd8=G%bIHmxQj?W?Z>J6Bg3Jk}0xRuu*f!6w63Xnj!vjj|+UJJ{!9;m3Fl8<oW3p>pm>zb`f$4)1zu*yYAgG4Q01Gw5C%Yuf&lF821F=Ckw4Pq1Mi+ecPLz^PO!Tw3&c-??jyqxtZzoxwu6G?ghh>5O>4--{j)gET+B~;L+w^!zLyp!h$Fy`nM&V$rpl|;)>#axtIxa52g(;skoc_qi3keZ5WjPNkyBDph{Nra0V6>_)5=kz@R7({D*+92>bo&c&HN)(n7MM{SRULMyhAjNzCCbZ4hwn>lt%SIk6UE0c9+uTv}t}Ji~A{JLhFXd=?c}ph>G^nT7T!jThInp?;<+9{!=pJPAc$0eV?ywzP5uGnFwa`HHWuR&vbC6os$9t^yk~EtrGn)v1r`gtoV*_ZxA5L91;g!;GuA!h@5`gIT4>^Zk9(8`Vn96gbWoaXBO?-S>aS5m~B`L1-%q!bZfPp3Uo<UgKPzTpY=)7~Tokj8`PX<zH;U6KF3X|R|yL3wW8_ZvwlmZ|Fmys_1DmJ$qlT!yFO%Re(O#XJH!?1b*W4xb6<z$p9FXBo>F~nqO)~*Gf0YZ@P2hwj<hP-?%6}zBaoDYvThM`ujChC4H)=?v-O_?%sF!$=JvRf*xijr(F3_J0ec8H@>8P=-T;Nw(EikkJ7^U-|{<QA{!2$&tl>3PYgE8>vS_*~L$*8vHt%b+|_Fs%;;bM#S)2JXhJRVo99NxL~2s48US7`o*FJ}^aN<fC(thMxkEmMctUxQ|Eo{8D7*&VXQKUyJ@^6#rwiQxRt=rVl|$?l9Rbg@?jphbh_Irz*^^&ZL3gDcagK7EH-6Y4|5wrP<2$oi$mE6>6Z#5*_!nF9I~h2}A$T7abJG>Jpw}e#qfcMsco^Arn$mBZ1GyW2b6_PkQhCTnWB`%b%znXOMGuMkPchTZ$13c{%nGrzer=dxe5Be8f1B_K7+<P+m5Dt(n?E$g~K82kGrCT=#d~<G2hKLDT6TlbB}O2~agm*qpNsjh2^vA?$6^CCal+GPDL|_-RlBJ#KFkS&BI_Y57#INkGPU7WqLaN`bQJ&{0sx7H+8!!rI!fWIB({(IXqaQEr(g3TS>zq5%w^a*+3!kUMe>L4JD|JY>O7g(nS5h%WT!ZmLL6CJ-i-0VC#^Uz*UC9<_iE<+RyA^2ZhE^{a0zQnP%g0MKkUM9~cd`=Re_=f$8-w=(l$oFNP1tbbHv7{_VRQbwwjn5uv85%ZZzDiQ4@@KkZYLX6!{vLk^UK_8bC(dpuAQSsO6ujXue@NIAbw$iW>pmHmpEpPZH3mgaQz&67v2biWVX#3$8h|%8tF7XljqBM(<0fmX~<y%ign=m3zh>OKD<Sj@VZhYlDC^dq<CkmvjY@=gt#p91a_jM?>r<NpJzt4?*T7|L;1N^5cuxbq9-*zpE?5yh)VZvu{b{|2QJ%c{mCa`vPNno6n9i6ZXMdo%rG+xah+AXNvfkxBg!sDAjnp+OnZFr5f-^8D?nh&4f!A}pNpv~ReswAL!N8&3pFBo@%#l@ivn(|EHZgcb{O|We{Tl6|_$ufAr;>jhDROph)t}yh(KA+C{YatMKF%H70o~G7V7=!mD$;&IO(VcB~Mx7Ic%q6b#eI8Ww>L0QJvU>TAa$otPhT0YIjd9#J-tx4wlbf;rSfp+1@adyIsvbXeJAsu=&D26id{UvUFemuNx>2F#585nSVfnYuSdeto`j=t>8P^1?>u+s|4z-P0vnLaY$?-;ui(%HXvk4dff3^6p**ZMCYkXA<|8$*fbWmdIr12YQ^;v+UXedU5T7#IHz)j@A1ZaW@<^>)PyOS-)jp(U18DCZLgYg|%<~Gy#*pjxk5FY4_O&kd3$Z;$c*z<Xv^m7pacy;>tgkPq`(^9~=KKHz}CAtJGveObR*WZbp$#~vIGkc_)(H42R9$&+%Aiw^aINBSd^AI`NkY?Y=tl376m3BE)0O)D*m=}W$dfK3Uw4eC|mRU)a+WX8YAUj;=Tr*KPp4_VNY$!bpuE&}CID-0s;yJWvT^U{)P>xDBO$W|^syl_VW;!Imuu|Coqi&(?3Q{W;+ahwQ3AdSE97k3sIIay=C$q4@j2p-fK(x1XT>ei4I2FKks3WG63sW0&GRg48R$tOlZvm%@XP6uN7g-V-I$N;u6~c~Qgy4qu_dv*v4A!AM@lFC9v_b7OK9Y5E`)Ne|5IG)PMO8DF!xk<^Q8A)FWVS$fDd=1aVGs@WNDE2M*H(|X-0Gk2k^gc^hA@r}q#%bM&YvpaQB{S3KQSkE?yP_t0F@M^5TekxZF19MLM5vB>-yBvv;RS609-O^4znS|+Qmq@)``UmH6f<ev`^A{2=hzrWgiBOb~a5H?ll{<f<ug6?_bYzdCg0!;ZV$a{K9}qN!0GZY_)D#@@B(79XznrL7@pt7a}H}#n283y$B@GTpCg=I2=#M*II-J-_{N8{18d9hXo`=Hp(ukFN#fQ5{brv4sn@In8B|I50gkS?20E0Eavy4w-WeIg3b6q{(-UUIGa}^MTf3K+CHstw<Y>P^f{Zdy&TmfJH5IWDRx2e=Y#-)lqw)eGq@~#jV>wSJ+L}l8j@tPY6NA9Nudf48Bg5B8RMV8goCdY2h_b<2q}C3?iPbFXr>F#WB6bT)qFfuM>KJDH}!)fW7>Jeu%I5X_l@8k1>}ZWWYc1~EE;+){L)UNH5rmBqKAo&<pmF}!#3<KTeD!rjkT`b;<XUhbb{Sp!B;3GD5BUVhS_{Ne%t`xRsKgBa9KOUk}6(~FB{G$GRNtO3++CBpm+y}X_C{$73BIV%&wiCCV*sNT+XkVBetJMN1W3q-oYCApLf|PRo6|jE)XxF;H7nq!&C8uUf*lG@lpJz3`wwT@s35(w0%8jhx(48(6(C6C%@e~zkLm*n0NJ7p&N`(!h{CRNa2v^t4eTr+=7>(AeJrT%$j0!fLuT$`Ku8TIOZeU5Rd~_fa&k(0CTt?XV4LLpA)Rp5xiBuGjM9BZ`KP%2s%fm*E)HrXU*WZR*;jN3g#yEb4s`h11CDGqqwW?O8d&u0U3i8pIbklfq`%g|8%qyO9YR2PZ;fhNGm5U-)3SY8J04fAxxY_UN+$s`hPUg8Cd1zJ3H$oQ}6otzO!9~!MvZgVFVrrs|a&0(F8S5@}g{M2St#)b9t>B$e!q;Uww_2EJ!Kd&=AxqHD0mv@JiJTQKG~UC{`XlBl=Dc)|6Q#medQunq)+r9#%Hcb&o1`uHWJziep!lbAZeUDOrIb!|j6t%C=FgLj0c#g9rk#m;9FTMr{lWw7xZ1L;Y1<ffWq!vs9e4UDRQ#QPCEFR@LS?hBjn6iiV*>?{E*|AUpI#Sux1k1Q+uzP8&Ue6Kn~hBA<QA_{LXW$Z4auBAoatMd6b36E&DLFk?koJh+f*T_H?0%fF2_Cu$-!D~Q+}PJU2lfet05awn}kDB}YOq(_}C`!Xrf;ew-jxrBm(4mcVJs`IUmQ*8npS8FB-re5R;R_)0|qh=vDV0_NNwGQ1k`%s<&fZm1Bq`hx(#G`e~v?jihVXHzJj>~C7Mpdbmz#D+7c*GQ>2|dwPaU9(}CgOf0?D=gaq-=;*2>S^XQ?WiW0@2J;$K3{rx_hCm8ir!E(&i92crFEz?2|VKJ5(|3VA3*3M!TFRs+y7R@8Y9~xdNi23G-)S0v#3*C6PIBx*twHF1pZ-l<*W~Yu!rkF@TMzImT?#i64j<(fr)9`#<*~NM~DDKZV=ftu)}Viga}aClY*}eshGw4YZ`PITV_3!eJ#s04A(f9YL4W-LNj<jVrT?y>K1x^X&K1u!e<nIu8T{*9jB_iL$F}F?$!0yoN@i>_irveup4;+PA<7&VO2{IDg21Jq>%W)##sNu^x~vwQ#K(YqHP&daq9t(H)S#AZ>uLOW2)CuNsNS<)s5$cgmkjya9+G^aH2dYow+3LEbUdh&tR*Z%+r)MtqocE<A_L_b7CUjbUIq@-^@ekm(#@2U9uA0<)1o)JTuX%@#gZ|7F*4V7tkkAY|zz4h?fZNT;a~)@;!T=^xG%A~zR}lmup~)9eY6(Gfng%LmQ_Z45*8QI%(0o##gPF3t1a5*U_DYy<xk7`tg55@2ZT$9vPUZ9{TrNCXPDP1L!=puG`YV_F6*Te|@kLF6nD+0KeaKrnTRD|ZxAT3=`>l0Ssj*=k#iu^Lf_wT;Jnx*oYfXquZ%X0|Z=Lg2KnYSd*BwFku1{ubU$OEpj6=J(M7LT~2o$)j!e-9f!WvdkmgUsJPqV-Z0g6_kgC%MMlqlsE&bM}VB9S&8K0i!A*8xZlkI?sg3*XiuZn1i~fkXV;t4WlhEL>OC$6%I!2gLdm-Z$RsPDD(;Z!P0C*Yu$j=`Po0IfMXfNIw@Fx%<i*6pa;~syqG23?8n`)Dlog6P*w>%b%pj&tL5$mYE|rIJjkszE&WmXMNhXa*HARX7xLg1GPjm1IfE+Ya!c5M8MSaonz)3cx3e|`zZ7SnD9uh4#t|5<rf}EqzqNsxa-a_-tH(UrQ#YtGEf_tRnE}9z_`u>aeOlYq<AG)N#*jhg!wA(j-Fa&!wbxY*Y4|g$CBc`w3{7jTe%tkk-vCm>^!nFtgWYzK^lIP#71rF7;yh+dYUl$=HEnE;W7^m|1>0E~*CrOu~DTqlaP#J5I<W|Z0*KjUI%)h(J&1UaR3#`<s9W=MJF%OApRWCTUCq4oIyWVFmGWSF%Lx1Oi%qx2j?*Vzxygo7p03|&bHMN$FX^P>+GglXy&2{+(j8WRi_IX5SAp<=N03&4TIvs93CV=ZTtZA}|bnOJjK4+VNZom%<g8=tMYGXLc*no-YABi4nfdKecG>YemI;F}EHX}G0!Y$uyFvE%jZ_)P%MipBF$KIM`S*7q|2;HlIZOF-73^*E{j+zkoOgw@d=anr0;tv@E@Q<g83z5A6Vyd*`KKz>LfQ>n<OntBR(a{8_nj#7>=OzQQn^uJV+ua!&g8_Opf5|Q(y)^iv+DP*0&|C8~z2Rsz9-4Z=wDK{DK8o5S(q+jVSG-;Cgi%;eTSzIK7Rl~+GV0xB!GAwU+z@JqqwFnGCw;C?PQ!?M(#Obm2IQEFlHCB{{NY#`hc9h7f9Gc-MD|Xwo_g}E_SXWn`k<;%dvQJgh_hOVq@s}Q9sp46<bR(kd2-cBcjNZ;P&bOxW?&_W9meL3h(UO9DUBlqp(Ht;0mkM1|3H559{^77cb9}qNVxx+W^D*e)HYmz4F58e17oZ^pNv@IxJJM;vk<XQfVestMc(-ZWiT9C3x4Ha#77<okbaJDvLx4zD{1WXy-vfy!-#dK@CWqN185>alWQ9uRV<Z#$Tx&9x@^p$xZ;V?9(j#d=O;{E_7T7v?DO(zu~;fa1RzLpBJ-@X_yKy1NE(S)-n&Sf^aE68B!ttIIpg-2d-Jp>M`C6kg)UMiI#G488K+J;?o|m69i+xf;W<<VQOU!OqEi`3mJG3X_~nt#^D4IC0=37b(j7l8WFyU8Jz$S8JAt-FE=bPt(C4cq_j!uGPXm>K#egP<tqM3aX9K-z0Z6zb_+AB??Th6t;fU9TGkTTjR~FqW+6RO7(1oNkb`pHH!LOebEXN3uflD`hf*81V<StrCJ@EGI<>G!XzbzE!i7q#~f#D^Bw70{^859M;&fIBXUO_}PTyPP^TRqbCskxOnb@b5mK2P8@G{^-BTo6yCVG+Y&{;nYx|67eZUM8Z1UtjymDMIGjj(T=`-PHAV4JXe(pnf=#d<KZrOVtR2@hKR}H?1yVZ!nX3A|TX>mM&a_sB#Mt*N96Lw*uZ4ZcCv@oId<4)h<0)G;1lI{KRF7Sl>Z!BWh$`cvWnbUjV6VX}c~x=2@&TQ=IrQfmXH6w#W-j_q$%OLna#l;Mkat4`%q)nnU4Rk{+%N^a#zA!-ajt11OiiPC{J4f9KKjH@N|eugd19*sg^&7*cmR3PB}~<cOd{SLj4hM(+a<AReyoS1SQ%*(YYJbsK5J*x6dl>+n|k?Y@@4(L!|HE9XdF*rnowuSDtdDft^`eu4(6?mGa8vf3J8QOIkAZdmZ;pTNSj2!+dX=}BoW4wH6kd!qo4aJhqJop%kfhO<l3%DrjRGzp&vb_dr-9<%NM_v)Y>A|zb9Cq8nEk!YXyFJ(&Nj-Wh}j+%0qkU@Kx4);gxm0l*Gnubkb0NB<#th}h9ks`9!e<|cg_E`}NENvF5!$CC&+q*g*%JU_7RZ3S*X3Tk2$izw)IZguDFm?U&8mZdAC`CA($BOVXENS4Q>f<cbI2eqI{u?4N-Zc9$w!{_(HGNaS8xwZx#wp;Z1PbRXt^lvA<~pettyCt|w?05L6@U%6OvASQss2kn>8Hqhh=5>%+9az<7VJk^(G^IGx+fs&{$9g3`bh9G)d21E&Y{mmNG{d2!i|6EXHB>NAudRc0E4!%%>=+<akL5(^bP4aYx)|~gVt!%jrPN?wG9H<C|3U2uQqag#2`#4C|_2ga}*O&LmDb(noU(Sec*?k2{1;jxHzq((8l=|F%zQwi=sv1%-C=+3KY`fk?T)zY?b5`Q^&`9;r()d1ae}AFTep2Mdxg>*G^n<-?5TibtTPWl`|GCS(0SOz*W<xMX`R9!o36@>eo`SD%(bqp_$-5x%$Zjij>NQE5n+!O~3(F<J(3JACL^(R@1Hd-O{DFn?uxiiXK*=fS%w_1lJHTK+>_POz~GiE@*T1TIfT3gFrY{f8oo3831I1$0axkpli&DpFj6Z-!aca-ax%ECm$dZo#Mc$H+;g}OT4TvwDq<`Zx^_)j^jfKhGh}7>2E0uous%fxX=y<+oazJS;xPJxnp_F3${RnhnWzj8JnRp-Qe062uh2pK<=Ca4mq({l>QhWS|>{}AX&~B0VE7}P{ufS8#IX54ixIUpO$6dk+TyPH+qrP2apdJw40{J9lBVZ#RLqo_C`zJVac&eWe?lv=H56mhn1Mg&Q=u)+i7R%fFi6%vF4RBtq>9$2#fg~HcX!9PMY-Pr+eTph}c)dM>64Au{8G*hh_#8{H)V({HF@64JmlP$vtG88SZnQr$>62Df$c*QTHQg$48(E#Ie*SdITeA=or6Jc(bg_2!K#2#2}Uwh)Dnh6I22n^dO%Mh!zB`8JOtU<FNaNp`4XGFE~xLjzrKch!tLNs?fid(u{FpF0X4dveo3!_k#w1(nv)&B2lznVjffQ&ItO2N%k+X8{_zs&geuNta961H!Y7oq5FmD6g%6DnTFn5)lWri%k#V{LJiq4`Epd3*6D$#AtR#~!ql-4w@Z%7%+EU`hS5Et2R=|DzP!@~d}q67p*GW8)d)a2x)3c<EKK_Md@KVryC@gd&Ve5{E%RTVtnS?Q2MNgHXbTahVl~tMjukbgO77I}k)2F<A~O=7l6sz-3&k~!*_z&`A$cA6junNJ6op9OS=D+^!NYKphTW}3j>N`xHVTdW0BTNd4sPl`^#rSK(%+L?zx-7R$jS5tg~!@!tYDmt7H=;BHe!fFzY{ry0K)Ea>gul6ZfRn^RA4|EmY^MMRSQE#4zoVjFyeZ1KD7Lx_v0+cV$u{k-S4w7yMP{HRd1#GYjjhq#OTkg-tVjJ_M7cVM%!x`+VP!ye9;OGwPZ=B8_Pb5PKiM5Rp}s)j5<+}btp-Ur(JkhAIT<WMy~z50bu}tLTpLQUJofk?UuyZ-_3S3#~_j)!p+0rTa10yk`=Mz$o<k07K=lw0ng|XB9z$kth0RaILWh+^sft$9%Y3qet5x<xpp`=_ELQH{dcDxTxZh_91}zOQH*E#eOX+<xw@xkcio>}y081|KkpYBWF9Pf`_@}hizN|BBVfADlLP(3d*YKGMLw}wN-gvJ11!SgnAMGlG3L4>A+XnMy@@g#zcNwZb2togEMd+NEz@~!K&Ah$wW>2YL>ZH20i1_V(n@s_dJ^-CP4#w|accmY;Na2Z@DdMQqY=G`^Re0vy$2+<=DVZvvu=U{Sq_mf!Y%{RBdrXu(#=nDAF{I)Mtl^yJgb+8wkwmx7+*=d;$|?cM?@R&St?lENsuRl(ZcBjiGgklb%V)8;NN7=E*rG-PsCM;V~H#JTB09m!BRQkse+^(Lnew%l(}FANookiN(Wrz4wB_9xv!B%`3ZX@8hn{ecDmg?$r;E*?8OG1J{0n3OCqWH)q{8*@W=$64Vf{m6b8)S)|Q!I`G1G{DrGvE4n<)xwX40eirn7dIe(4Cafn4N`9*wu>c=k;y<QO#H*tmTrL35_uog$6-2%?N;fb6Rf{}gf(^Bw7*V-Rdel9sI4xyh2TD+R~4@~1e=548tNDYp3IRs5WIbU!&6Zi|23W`E#H}_g!zmq)k7n4)M<N?VU4vn3dr;<fgLLTQCuG&~F93m|eZ+rv@iNXQi_p_0!Uj>AK^}VYxhI<7z*;Jp#(O@9J6N?K|o*mx-0v^plz`~Ajh`PCNnf17Z4dqAZD{t{Zzjaw-aeWM4Bu%?s1)IW|9{t>$u<tz`5GV=zD5JwWK~kflL*wi8Pl}*Sv|U35OnS7L?2vf`x8hAUM`@XUr{c=$;4$X@E{GQ$u%12>ypc1ewq(!%LjFx3Mopr3v(JqlIF=WIFC>@_$*hAO&1T1R@&mdgp)wKys8#-xt~)x7QQMTy&bSgQzpYN*56A6810CchS`VVD+?^iQR%NZ0s|hC}y`}{W?H=@Tn@q}*t?ZnWZh=X#`Sn)%PY`RblBh^DXi;r(J4XRiU=ZB{aGKs!?YwYpUYQX=j%x5_G1h|*8FDB<R{6-EzQTkXXzox0sv5t0k%TH6e<))RQm0*J5-7J6isB63@0?}O@EU2Vhypb=fG2~Mepui(<HW*TcH2%LECBv^(xo0*I|T^zxr<<a%7(5{e3wucovvMM-dLpyO%i;H%sdc$fnSHz?F;xv&Z{3yk;;oBYgCarGXmyJc9_)Da-3H#eh)3>?Of*Ikc0|_Fo*U<vchGPxjDwy3<N{^l2+B9*CQ^AC(SdI55YLT8JsB$h-SU-qB%f-Ume-T2x=tWXNhspry$M(h2b_P3%Ni?p*N9ufl4Sw!S0gCO2o3LRIo$+*);wT+Y(X|?wLyQvChoRZXH6+#~s7#APkA4fE`$YM4s%>bnRhBYWj|}CBT8CP7OPh^5O6?r-`IuH#1xza{)NdtZs#b{A!(#ELltM`Iof_{>`{}MIRtg5OzA~Tb|$G>lS!GvFm@%j%%Psx*6RUo)!eSNt9^xc>xMka<y;l#(;m69bx%KI^_f$>ZAK)_e{M&X1Ro{C`gg14nm@I#!C&BN(*Od&<<Xw4se;EXfy@H%K%3Du`VFbv;hDlh;E&rqx`#`Sg6`v0p(~TF4O7sy!qt~iR?`~Be-P<@rpel02CYsrU0h^p8)sX5_UJ7gqq6d-V%K!291eHm$Z_Ie6VDMgC!jvn-7r7n2Y3I79@9pHKx+NStX#9G2POtoBFJud2$+CYpMM>`*A;M)5y)K_Fk^VNd=he71&%d{H+n<;{WrW7LWZ{RzAy0gPr|Zcc6I2?p3r`=Z61}M*XXF)xA&cpUOUD9Zr_&S#6{oXa6}Dd~!Bp3IRbYFd#YE?shPtrn$qXZY8Y^64z1XdF^@K!Km%JiuTHP+eA$m$F$L8pFD(|*+mY$*WPf;{CRptWd<?X-cLu}N#ZV4X)tR@y;F+vUaFL3yqn=J6)Ui7>_k4L?hkZNmEtg-R<x{b<AiP7q9;TtFXH7D;ViUxG;IN%02nkBzP@;E8CfGyg=RkN*#%HDYlV~dwg-5TM4}H}96J>M<bFDtCMMHWa?q79lm=<`wHZLfU`YbcT^Plv?1OzC$dyXmfhSJ~fnWM;$I@$NN}8*rUENKlADdb_qp#${`5G7(qOgB;VMXTw4qejwVwl6GjkPSbyO7~d#&U+hC2AKeGjM)S1`~I3(x*QEWfRcYKr?>omK&0ph{AJK94RsnC52r*+s^5Hv2A0O)>8Tcn*2=lw*)Ugo@FE_DZR{$jFQTY>vD2tnezeHEFfLle=8Kmi>i@Es?FNZ+rAcOl?PGIwz9sp+||3gS#ynk_rrK4P?lz-G)m?4Xg9J~?sjS)jDLr5BAU#`Fc`~1=5aU`)5f&1P+TYT4lurMbT>#4ZnZIs_Fc)Smehpxs0xZpE0w82^2&6hvgZPT0bYbK1c1<6s1QK^mv^JgU3q~(PFl8hQfq<0CNA|b%{Ho;iZWxv3+JqBy_EaB$-{GxLhG6yh>g5-IO#bR0RfCBL{#UNOoc;HdPI?c+srI(Oz?=v2PONF(&;enKi9x#?N{ZI#zjPgB?>{TAeKG7`N|Lx85(W2O--@%?pp>C8*x4OCE~WNr{Vrlfp$N5c3zs0Au0_>Bg6>sq8y>=we=Dc+W#bTqr<#r@1!%Rwiqnny@7|TeFVYX+-ccW9J)==u0E94gMd}tbZcu(=LPW(RM70ne_G59T{sTLJY`^C1F&>9D$pQ-ry@F@gP37@!lig9Wz94pfYZXcNMGTMWE~pyDTrQ00OG8!%O$VAfa4K^`aPdw8w7-+jDoyFL!nxccvzR{I@%jB39`$*tJI00B0_xZ5zkC=B&i^}Z6Y|!Bd%N(nx?FarNV5iUj`A)Md&betyOvLpNS+Ox&+X?EUG5u@snHK=gw&nJ#$+*^~Vg=>R#xK)PWvGEQlmwRWLT4Nv08q?2!5nZClJ?^xmoi7`l?z45yT>-MEY3Q(r=1x21P|9%&Lh@O_HZ(KytA&1JNR!O2rIecpoBnSPMg^NEQHVERL$ueU+xlB9Oml)OUnAc>i@UI%~psLfuTflOtP;adj9ma)0LJStZ}!P+n`Mr`lrPs8orS#g=F+eaTH`js?xPec5sQ~4TIl5EEGaHTG+8Q!Vg1bVbh<1j;EUrS{P9~iO5a%;sNE$S#KgxH##sExjcg2=SV^=H!N1A*7Fd^7tLAV!@&^GP_5zOT8l{b@&Mbqk5Pf(p3D?FypqfaQCa$)E^1&=PZ%;c?SgkG4Wlo<csh1E#s)GsS1Ob|wsmlenP+W%U6fGug}vfv2IZLpR9@qO^ulzY-m9+Nr4-B@m9-$ejnOOs$+JJR7e9-~(MbBR0Cs^w5?-9N@-rAS4&AGxcPcSNA{<2yPLuJ@<trArWX%G0gH3A_FM`t}vYIa8xuS5esDXF-Uz|4)N!&mSurn<5W?X#gw05;_B72x(W199J5uk|6cnG|1+dsq7(5f2gVu2n`j!dtl;SvX~9anCnqc&h=V5drg@VOM{PkX#T7Z!t`M&EpbHXFAf!P_;H8hV4TX<Z#PpG<q9j3nA;afAg9ZBt6~60N&g}9!e=g&LiG+bdByI31Gie|fmT<{w65rTPwNpfSB@KDZFxPW*uI=ycXM>tXOGgOvyd6gF=Q6u0JJ=(c?^gh~LAZNvs^v&ZDyS}BPG!k`rb!uRQJc;y>O-jBOb2};*<?jGjI*Rqc|&fINON)#d${cim0WgEUcU+b*}Tx^beq_Rn)q$f>OuH5p9b^BpClh3+PK#YQzfQ1WdXh!M1$@QcJeTo@|(GRfIFUZ<ad)VC&3nWI}Gn@6Ezts>a=@JnS>}3@v^aD2*^s<T?_D58@w_F7fXpCr4DhETD&NrlGYJNK$%&UnEI@X8;n#U`;_%~1Zw84@;=hS>|G|^Z!PSVdE4v_0Pi}u6ff9D5KL~bt7;Y)Cq{Z{Cx2q{czlJxpOq*i8~RbQ<7#T!7TIM4PK$OkvqB7(DNaU7+t?AEPtjoN>v-HuolSTVP?-_QL#g-%iDo6FXgI`30Y774WI{cXkhBZ5`;%$KfLkAd@;K;a(tnw}@c&#n)%b~mKg)4@mYhU+pC}LOcxbP*q89*|X!`kl0T??dco<`0o#%=`1%Hid)1cejB;>bgZ$x6$+E9$I=DW-j=S^H8OC}vSGd)a{)KywsKJ>O^v1=y!4D%5c)7%pw;uonDrQjf;rW6kL<Sj;|f^(@UB>?9UlO-$qhC&;P!X0U)yB9=JScf$u5k%w9y$CoDkKhO)!_%|ylN(2rAqYTyRDcUcJF$sT9Ri5nxmcCAWlK1KmaO!g7{D=5#RUtizvm4~&x$m+v@Jw%NT$dlA11r!MN@QvK2kH(#F>6i1{nn*grHbG)&>ud*%G>f3`iuA$oNl~H!8XiP*cDs9hJt95XyYSIAL(wq52A5d_Sj+0^Q>=s!iS|oop#s{%wuilNDl#^I>6}KHcD5SS-mx0z#~ijT8@V$th3Xoz!?uEu@~)VL&5x8{i;Mp?fIx08Rxp+QZ+!Quf>`ThzRi@o$n|B=_nH#R^#px)ElK4hb<z$)c)Z2P_ZA>=ZJQAU9wp7o4NUd8M0YF#$mEa9EOR{pYiWVT(0(fq?WDd1#FM)U+7g!Kye4wdV?z7PMoQWR={DrY77?C1T0Xa(YGctb)TuxsA11T69xA9YNl0ZNz@z!<GOA`yivdix#VgCnL+if`J`pEooJdcm%mD9odfr!n49x)+tOu{!n~o^CM~1Q1F2&Sm^mXb3;rhE!2k<p{TsUlFJDes*XHJ0?VT#zJmIMs%G!@)}e2&9o_)zDi_Ui27q!Ldk-aoas!htZaUy??*UgD0+iEy7LbOagUjCZAjPJFUhshJ-*~{4rrnE`nei(Qpb3Vd@}%c0-1t;WI^d*$V{KhYSWm?t$P=}a;#1vp2_CGInS+rii!}Zo8XZLwMNa?Qa?5KhTIZtkcpY(IRUbZxwhlF5<4oB4RXU0vnY6-sn*n-(lQA7PT@n&cRyAB8l_Pn=VDtPt8JXoZTn3n~S2%d|zH}peRWZ+iJ2>cwY##X6>4`?4tEkD5R_sRuZK?x%WS=w{RlzDc(bv(srMs)_%LS%x2nrC_r+-C>5JCQD(HO0x6wvpJ&<6G$e|)50{h$J*UOCxI=D)nK*#6f+Jt4;Cip4#**95yg!~`=e6N#E3=`Y0394b#Y7Gs)6l&4<i_1VTisMEjWej40eij6cF0rv8xkBEB_s`ge0=-+@v;XF9B6%3UG9@<QTxTpt-1|JLT0$p`9>x;pJ4Fib#)lDA^<8D~-u6g64GN?NZ_4%mUb+lUR5_MwAOLZ*Ffz#xvVZHrhCf!42%63FfO9&FNPT;xoR;C@gG^V1*<ERx~@D(`rt8@mO!)YvvoUB=ZGhMqsJEzYMk=!nmn~%5YWO_K6uA#e3e$VDmqfw#B%XB}?%jB}`|GfXia*&*6rm5Q7bv=3UY1Ai=XPT%^sF{{6+^r8h<)y|Z_X)ZAfX+F$j~v_pt{1$0kc6%{=vzPv*`;#XRl(QVnNGh5ln_uiQgAX}?Ta0->UpqL*-JHy_YcYtvAJ?|o2D$ObnTbh?^qXRmE2w=7tL;SPwYQ)D(>rC>kNz)f5&<M%)G*Is&zphDb~-cFn<Q;%5x8)yvW$Jv$ScdWWWR$8#{2BNr$SftvU1cH%sbU_QVG<CMi#q8zC+;-7&+Gu$fon(!M|?57PXk7Aa79=D@U<zKXI#{A<)AOtX(T6rTLTOU@8deum7N!QX>v>sDH80l87`bPI9JmU9H$svS^l1x>AO0X-a(uPteOG~3b7{0Lx$dUplR54@9tTh<*%Xx^ljIO0*HB{U}O{VpS_HLfsxffGR;SrDVuh@98Cx^>$TwNhgoX+q{m?<(mtd?-Sn37a#N>K~>$D{^GbNBmN>3$vk<*iwT$oR*JT9@OBM*DH}lQ{30p5}$w&g{T=a`Ms@YoW~X3y=-`{^5^(p{$5d6R+L>4ov3&JY#mx0@bL?fomlVGKs-kRLhhiTLg6tyI6$3*h>xgl>3Kuw$iR(odo2>jZhT`&f=|Z~9l#??9q_7w<QupJcA(P8pz@)KzI<PzB#!d)=EfH^MpnDnff~C-GN>s1F?YIGC?%ldx&}6Jd`p#MFag9Js@U5S06);F*czTXrksNZD#x3=Jh!;uod<NvV^g}0?H$Mx(6OZ{O;%$pk9dlW-abb=GcjkB3Oe=0Sd&9YfOH}7>m4$@$I0q#e+wZ09O?EVkM7ypCyx&-KN+evH|5Fuar1?yluct+#s7qi8Z|3OEdA*(-ZX=xbW3}fOB*SST!jGf61WH}ekKVTFd=Jssc)bS<i;*qiUwYgNbW?qbplD-IKGB+GUZIC%0dVBf|(g7!uuKMirLaFQf<t|l7<I+q0B^fCrk=5p=9|D_RB&uq%VQ=z5CH7=$mTqSd`T|V2UrrF;IaT{M^`x=k5jEVtFEXBj%T5y`Te!HW)ck!I(7@|8XTIuULehq`EX}`L5Yj7kn;b7J-hOfhOQie_>?94A21ra&A$wl;7yM?AVE+gdE5V-Rtj$Sh#JgNK>%PN!nT`YGh~7FeIA@V!70TnxNL!ibkt&)BD_HDl(<tWuq}8gCpI%{#f$Ujk`&X?H}3Pr<KfnQss49Q!(eW=ZJvyL#h%&Z@H^eEHUzS?1*hz<ss8zGtJ8n19*WBNMUJ+&o|iAvj(5HI3u4OE>3YJ46+-{?D~dgy!kk)HWS|^%h#IK-cg!Kf(R3xjPwGJP0Q&W;q5?XTO!Rl*`@#$ScvK=GdPijg0O+wb;U{OgK>DGzEM0d?2k3)^yjL0oxCi|5E%1yji-D!H#lxQ$Lf}5=(^(=-B)>7X_3aS7;lz^^V`%baU5!&vO6`5_2@CYsLT+$Vm}lh_R*=F8^6wi+@qXhkPTx;%GnHsmOOK(s2VXh+6=m3XeR*zYfey-t*8bv7U3&UyH<98c<$&1vs-`$W3a0}$)0OwkawfiX;(Uo9%N}KlPyI_J(`HqAaZ9-qI^e*YVS#;E9;od<7n}!N@U?Wx{zLZh{kk^{?E}|CB;tf(@|X7iOtth^k*BRD9GdFlJ-#jJIe8f<QqK%vH*fO=lpFR`&62LTraP?n2OyGLTR-wg_!fAfi=cR7baY3(s8XIc62LVawv2Ov;EwmS1fzQOh`EqJn}$~=r&ZRO1(IEOg4Q|@RN53lSk}3&Z0GN{x*PAg~NjwE>)O|>odPj;h~`y2gKw1)D!3O#?R!)hJp&EcH>+c#$wMmc^BdPZ2iKIz7E!S0q92yjhc)db!g;IW=JGSt^la^sNuK7=_(v~5?xu;ZE5qOKJgC5FV~S%Ono>D4e~+w39-Q(|0;QOW0t>i(Hjpk$sVX81<lsQU?-TWY)L7VsHeyN?}x;!l@Wj=_}jmrK<xZicb~lRS1eY|8o8fkf*<kNUO;4tV!#y=GUlGBYyPe%L>W-$ZE3>Pygm6emZ5a>2KenQvPfZqsk!t<3S(wNn+~R3g)5_$&0<{U&BspqoU8&$+E2~B1DVEDWDId_Y0v2Sl{G2_L({YQLbPH5s+G=ztxEUAIwsOT@k0K6Y6PW^;oNO$c-u4AbW6L2wzMSLVgUwspgCi`5&t!KO6MA|O%I14+atDoeIEKdWlMU)fb;n77wD_*zDz2TjPFweRIL68)W2_PAq(Io<g`YD^9U%Cbe|4(t3WdO;AH(YPM;z63+QyGg+pKH0s2cDQZszWCh>Y&XpRc$b$R^u1iN{-k}v<Mc#-z}1O(QDn5aQiuLtDpX@&Rb_OA^{+|HmI(UA05nu4uzqNv;Ie>6oHyT$f<QNV-F04*81ga6z6MDIk0ALV}lfe91&(C0Jd+%i-{1E5F}9dxuygTdhrw@7Dl7G5}#hg;2UaH7SKxzL?)-rms@$$yi;VK`TD$NW%=A<cQe`b(dO2}a#hkEXzcgGSx6f=Hf-WWW@#V7t1N(TNv;DOz6rZ8lO0AW|Ilec;_FktrJU0F5>f*Ec3k1KY#Lq*0M6{hWoj>=>vNBiM(IW_gaOt)NGdQ`RLwli^HE^X0fVb@|}?L@hf7(^FWRNbI~vSA)-Ec8bzCSUi3f<Y*+;HNhZ&5M|`I<zQ7?u`Tv`r>D`;Qj=CPbJkM#{rF&4MStk7^6KRWZK^;tKy}1m(5kT0rG^wpGzxPAV3%><Xe0EEIz=^w7+RMOKda_AWu&jS2AZd-m>N*${S(AM%I&Zr1ps+MpdoN4d0_O~Pp)|Sd9%Ptj~I*>Ywe6k3oWRCCXNNJ9RT>8SZCxD;ixoShS1|Kyw`(TdraUhPHOsZ+32hx8NvJhCewJ9jnH8jg}I~#Rn*oab{2XV416A%YQSd^(cs*RffPvww-7V2dBl1@XVoY*O{PU&KM6!o(uhx$4C0HCb+n<+mlOs0f276Luc>e(=^fBSw=SC|nH~$kWbCg1ro2(7!7(IotG!1RTJ3_$0ANw993j}ih3Ci$Z@sF%TA-mNl^VYx{Kbye;UgLWGkny{4d-@>2(78}m_fEg|AAt>#eFehRcno+e4WS&8ma}Lt+L;QwctkSFfujTsXit+y^fsO^_wbZ125)ut_|mMVK=Wp0;Je3>b_g0%P2Jx5(dHpehU7~goiJ5Q%BJm1EY?#0OoE-{nA4t9ixa`TEHTSg~4F}iGJJue>NRz4`6c<uqj{Nze<KHy<hcKSGe7+Z$Cl=<h0_`VVmyX{kmRYnt}j4{Y)3VQoCC{(k~K(?or3S<?{>%=*aGqBwjVxx&w`wXs)Wp*WRx$Q$kB&HUJ{Wy$>#dIPf@T<=iTgKv;1{`dF#!v#h6h8mFjaY~7EsZS_$zY=91`J|-L<m4?rB=mDCAq-?>Zf1tdof-+&~)U`D^gABe19Y<^@R&|4%!h~uSkl)AWncNp4|Fv;=HT&sM$)Bz7Ko=eZUkjQCpg|0ec$*z!8qX&;Y|y8Cbi9bm;^7jv|A??3`Ao4mQM)%Mcq$3K`52@OR*%dQDVgOsazD(fnV<)zOa9w|AnMPlJdeFx>POufA&FI@YlQUM17GD>^Gem<uw!|WcdQw}%R4kMHIlN-5v4oG&Jp}|)-{5ROk0nFdD2%E3!;*y3MUqj3>rLR;0v^?YQOl%pOT7#IEC2wVc%OeGn)>s3?*xdOs<W)YI_xzO`J!sXNTg<lI1wNxlPu>SfW8>7O-4gEGdsrT7E(w539b6T8A2nSmd~Vz<IPFFjwH%p~ud|gNnWpm=%JWidm`_YNz)^iIT1*4;;zH>E=|#^2k-lj^h(DJ~&|5z>_Xd<E!?Y1qP1bodGjiv6X=}nD@*)fgP(CLZ_^JL3oG*X57RU`uf4i9m`ez!<5>QZ^dxnEwTcf8gD+Uo-p;!Q<OgV08LTali0XyghQQPFv$(&NMnW(qa2$@bJeS{03mxmN8Exd=_F_aX1fK$ggd2_^bmTw;WE-1v5|Q%We<t=6SQ+oIeIfrCoCFWfImwf3L=t+*^1+U!?Af2porp)f)_$vwKCqm4%e_!Eb54$zcLbWQz_n9gF7=pko1FD2eJ409N89~LnMv(DA&b*CEMOk;^SnG2}rG9vdr|h;ICUG7^wTWgSQgYdbaS!-p@e#sOD=?ivF_Fm(a9|2DfAl)0$YJ<T#|Wk)XbWw0akT@#f2vJzAXr{?ZDO7jVh@;O||Aa=m>mRzhkBL^s!X?ItrZJ2zRlPrv5*S8mu=IJ&r>3F+Pos{@xjD_w)ujd24zsd|;t1Eib(Kq@~%R8Rlw8UX#jTO>a7e>Oh-;N(4KZ<q<7n8ucmCW)<$$m-qwl3eEFz3J_^fO!oOI=vifOrAr<xzB$hO%odzYGRxR9}r>jJYC1x#7Ueq838<TXak*Qa?wLh1vrQ>bfUQVVq_xan&S5~<pmnc_XUy0l&6L*eF+8=uou!pY;yemfsYzUT2$Trn)(038cH==#8VW90qQpeCnf-QlI4(KoX+m9rolpfgg&N#MciR2WlBk=<RHCmQ|`<F|6d9rJpw8MB?2ZHIZA(axqKqBzS7F3rattIJzI_=Ra`UmvXaYzM#xx$XGjl*k2m6(VOJli8j4SHq~%?==D+u<k%K$Q6(cbTkKEt^{-r!TW0P1@XFBy1CDW2w!ZRLCXSFDV8fHzYvTEN*GUIHHCttY^g+MhWg7s)KF8W*^Mv_LYys9!prY;`K+BznDlgrUS24iRYQ7)bKS>7E|(J8NHxQaIIgHfYVjXL8AK}zI!6}9Rzk_S(MRq=yGG|&L2vzZxb7e37JK~yfE=1sRbtb54B^@^(S$1atIIBif32~AlJO3Y#h=~%CP?^(avO;p{Bn@JhvSjn7Xv(#!-(#eAkh6hBTEa!<9q!=!#Y8m;?>0d&mnrJJF6!BWkhBuk|r5jyJPJ3l4uL<q}4lry^h7LYb76;s+NXr!R9b<M>qBmM*XM945kL{i2qLOGa4=F=O_Axrr`$a-Eo+$b6tqx@ppUkQYS^DB8rXpqcE|IY%x}u0=NcGd0E<&@^xu!jlA-ixzCWeJ;Z4Z&or1F?2WNbdMDTczllz;>iR*Sf%9ev1W9>3jnnQ6)vE%p6-omvu4?Z^3QE#?Ca9STdZ0h0{T$()RDUx%4^n&9gT%DcBjw^(tal4Rx{*XV_;NU7=>UWmak{el=uXd)&{pGEpIu9-`xCcYqgsG?)4Sw@@4I9u4bQeqi1qUaH>V3jkfqV-V21z0kl?_j{7r>bAXg-+<8B&WlS)S~2kPgNa5K&Bo<#7S3FsUng{QCF_8qmw{_krKJ<Gez~;h}_e5QH@qnp_xf>6nb$q0lB2TpJ(QCi->f2K`KYIZKl}Su^>q|3Q34rGF4t#2FCuj`jSZM^=w=oiaq?hcI;^(hx|AmF-rr>GDCK06yj1#u@RcT$aE>)Bnq!QokUxC@l+Q<v>Al&Ywvu@HH9=Jd`%G~Y-i_i`dL^1B}nM?a=6Gcv$)Xwi?`rP{9qgAo%%P_A!%k@n`kqHiX!99ylSG(E}QC5OKRVzSn9~^L5FcINEwKzQ7M;XDe2C)zlrD2kf&QFME|^{sHf$^_hd&HBNH*WmYJzTir)C^nXg81YaK^ghWJF1EM>mRAGwHR;SVG1vP6=IvE8d^7Ed+BXJRz2*ROdwN)b-*0HIn}2v?3n;Di-xMd>vqIZ~RS%o#KEN+OwG7CAGk=S@B>`v^Tq|B3uTR-F{ph?r<4k~f5&IpwVo4{cGpf>H}xnKnkrw9287&(?DN@|H<0dBhge*ishm!Ol#C5Tsg9ran)rxQ@M=#cX%%ouZ-ikWZBBiC!v}OSzges%I!=B9bC;gT$I3&tWx^MPE@jEeIF$PbLMe`u!$<RH+A*?npBqx=_ZJQ!Llxge2l>Pm^b!sk$Z7=uGL=DTGx>$e;F^mtQMWDb!gxGzvT*ubISmB~B+p!?r!mjSwP>i{o-;6DvgNTAOdb`0C@>(A0(`Z-5juPgC<Lsf*>27@nqI*utoX%$WMAT8cS8BC5B>oiUMzBs4~Ap)12wkt7@9IZ#iJNKdu;y1agps>dmvNdBHiG`4BxMM>nIniw4yhEu#YjV=*dFil=F4UI`OzEsR&cIzFQ=~Xl%V~UDQrW|&a>gCB397>#>t7R<<KRhPV6U}pUQ<Ev(<JL?F`BLPG*hc!gGOf<Zs`m1gil{^qX&RnKCZ%O}465>E?#T!(L)OTI)cH^;E|pBH?LH)yQA{ITk70%_nv$K^;iD5(T4}a+DmY?K<u#Yb_!$rDm<NqEMaunHXF5(OWHV@5y>xzciQ092=7{-<WhA2N#4}Q5k2+Iq_%U=WXD)x8il)f+NO5F+M*oZ(yCR%f&)R0QLyB`>b*1^7sE5IEPKc1`^=??-6jg^%R<$mwLK~_&)1r<}cS-bbn-1%=WaT-mriV1jQ6k<ctB;0aRM+B(4{D7r_Ckt?ylAd`ChTk!;|-kJXQZxL5z1tgZ#*=tp>lZiSm^RhjEpFK>EUtwvY|mDBs$z~Dh6G8u?T6O%1f7xxJZ#IhHyG|*7sy7-&Ll~M8CQz`DEowVJdxuFj|#_v7RV64mOBxPOWq5*ZRf#E7{+a*YZe)Dn1f3rO4WiBV3I3AX$)lVmw{zD<&mVnM=nZ@}%W$bBpko;Y4w@?JM@3BV?kSVl3ETN)$`iWifu;GPiHijMR$aeX3Cs&!9s8&w@Myhr)x>AaI8eJlah}ha^@gCT1Pb#>0uN_T7iaeTW7Rp>QD;Du)gZJ#ZpiU;qv{;Najo!37~`Aw&oy9R3U_gAEvP06vhQV3@%I8CWVX0#;xI5GL?|2N5J30<eGq28Rt+^#uwOjRi6O;z87iPyjju#|R37EmZJ;h}H)RBA5VxPg;BDtU&}5s4<_CA%k$ZC;)?)Fowb5Z>gYw&*VVzNrZ(9JfN^}!2l|70RR*l+z7#sk4Jq>7(t~22qrjKAfW@|K?JiyM2HX}!bETgKn5l#7b0xUz~QjL2?9U>mq1|x2N*<1K?DvID#8K>97Ny%0R%W44i*rg!G#JHhUU>?HkL_SA+c4+ivkP+FkDQ6P!Xa)E>u8cJ>k%S!!A(hz+plMGPvL{K>-96fM6CVgy4Y!2ucbSkRULK5DN;dci}<1fdaYUfl#oRpbL!H;Vgxj3$ic^Bpf#2ZD9|J0t*fYab!?|f+Y@Bcpw472qXYtVFL*dRsjYeEHLmEK*9zesNg}=0%c$a69Wqyh@b+Z5S9=3q374b0uBcRBme>lI6wn5P=E#+XrKWHcGy9J!h<Nl2o3>=H^KxAmN~_g7y$_&U;zLfa9{%%XdnX+I6#X7LmMazMgz})F_3|TS~$!Elwdf>1QgUjpIDeMfdd8#DBv)4NqrtAVX~iLYxuJIlC?o%j)Kg_$f#a5&fcUvuPAGpRmSfO{Z^{}W7D}R<JB5pvt6gTEAd6ocvkv7(=<KNWgH196K98{;ii&_EG~V6-kH`ksE^SQV-?{)7S@BIq(XWO#~;hXAe~kfe)_OfeB5_aj}$Fc#1k@#CxOcIsvjdN+WvA?sUns$c27PsIwmm}<E)Ibq%|Yal{qyM=U1m|{(35oihNY}houR(>uOrK&dfD*L-N-3DG}+vI>|35k*{L7hDgy`j@s0Wuvm##Er?-47Pd7!5vSW;16_6UsrA%i{L+SG-U`u*B)HCAbt<pX%>$9asHBd~YNr7L^J4)J76(cqp>d#xNu`wG19U-%l^z<1=Akh#CPc(2lA;j^rx1_;5C8)J097*&z33=TFA7w?9rHKN7H>N-d3eF>oaQUg5*&;idakoUDSOrAnp}jLN0_mSmYK@9duI+vXwoG)7L5EfdMs`#<_dv%G0ll5M>06%ZEB@UG`nv##HZ^H0v9km|BsBD$EEb^2o=Lh^4}lyp?v<K#?_=!88wGw;52X`r<4F*d{x`3VhfZzel9g-NSHpAFeLr-{YZ5h`NrE&uwP(yGm^$RY<6i`C-pK9flJ(%0gWAj=5FxfPp`La!Ww=jTrY<xAnq*?e8Y+abv)1{9=I-SIS^JBmBGew$t<))KL$=MPH81FR&;GRlreAPgGIQW<T{uf@pqMB7Ikh5Pwf;j4I%&}&nBB4FiR22?iJT@h9&9S;44Xd*bfw@0>S$A=d%F3a}blzrdJ3Gvt3Dcod<4x*K%j_^j}6{FvY<l)3R^`)s@r{&vtU)w_(G-7e&kYdbXLV%Re1rMN2nU9Ob&qnw-~pcEBlj!(9-Z))nvbJIKSLtxcVKU<{uK5A~M%%BW2bkWk#swRPBHZk)?GAk$p!vhpNO)#Hqn`W69ruvr{O-oXljP{RaRs7VX3K}ktPf4{2zY{N$HTC3*%0ZBnOZc*H}+H&l4$0VXWz$QZC7%E03vk(?Z{}n*sY}wsClt`*`j0}?v2@^rKG4DB<AbH`y7r76O#0Pe2(uUY&DP}FA4SH#H2WdMZ4{_lt|NrqxhIfauxDyweWq8)%*=PLs70!P;3jcP*<BY0sC*yX@+9IGvEY5q&l2#dip7|=Uy{wkEft!)F8?;67)tcg^QWQbZM#Al{pMk&oFt(^&8vG1d&L=-E5B(kErD*Vxs+OUZ!``H;p2COc{ULAg`aZ*OTsCBMZ($^@ld=;mP&qKJKWrc76Y&e@-}wfBb&(_efJ@kG4z$8m<dm2P`Zp)vlz_vskC9T;_tI5$1((J1N?rtWY0s{lqVemwdu0CI;=x)Jtc=MBoD4R-PkN@nkn>)V5x|rp1@E{akvD=Hd!aKjqZ%~<f)5>}BoGCKXBB5)soa3)4pBv%DW${lL_;oMW^A2?r=R93s5KF{ENH{pl94d8<uWt(lFVG@V^99-J)_z+^cLrFQmF{5IpFMZtb>%epD;_%tN{<|++=#kOG(|kAs$j11*}7ir=y&C5&PrN(VweT>kqR3BLX1kdpFRv`hNBbm)BACs<Z-8*9*x>rtgSeoeD+8J&igkgjMQNbVoy0f41vk*gUIEllNs){Z)*CfX~2H`Gf>|a9#^Klf}xS;MX?E25^bT*am2<FfD3Zph~A$OxfHG^CAzj<`5Bsw*Ny=Rvd1>+yIH*lO^*%SX+q(WXxLLQU=qj_?rp!v*Z@|4tFrjFdoNgp|A{n<6~ds-(^fBf&xc-zty5+K|{d>&D`rt->6+vkBJ&sB#iCfO`R`AEi(L1{$7iY>Nv;;lq-9=A<!hc-KL<O%`-aWPDs$y`9Q+xn!4*fZ0)yX+YPm~Wn=!PX|oT&x$yKz85}kWlT#gLSs)L|6TyA<&x%_2KVKvaO+0E@UzdYAGJNvaZ@me5cCDJfY7wp2s%-6-A2D9Ig`5g*LU}HDfuYU(?y{1285^v}iaQCK4X%c|8no~8h?<(}UkHePMz48sg2UNQbmPfN8^nPvSSu%XS@nEqCyzUZeHi<@@0cDvG5=T-$1*%sbQ=%oCL3ej0=glTC{RPrG6}H8e5r7ct>sM?;<Hme^7helwLy~%uhBe9@p(^_5gDmy0<)QmALC(oP;tr(yA?xDG^%qe!Bf;eR8U~}4h#uUSBp1cV1CLlBx}2b6$?|28OCo5u3L50#e~3EM-IbJ4BwU!@ZUQK85cE)%(0aj^M@Pl7;^v*5fA1$Ac`A~_YM|y`81b=D(X$m+J-vsnVem+KwCIf0?2Vb3Y~anF-kC1Su^dkF6E!9ijd!EP=Z<^D&1VFfiif21)TI;(W^WOF>uHxo){91Pcp>j<egzeLO(9Ka}nwVVF;cB4^YkTVrp%bDe{LR+lOlYluVROxl_>UXQ!fh%@8?Nm949Z!tk<)g$A0&P+fsSzo723Mx@X8scTuHwOPDUe%sC)*3)6Emc2NNpnGN=_i9Cp@>|f5s^`&G$Q_#tdqd0Q;d31LW7$ajHVN!EiNGuvP7$0Cx=Y#R+R?q46j0#wf77bN5;gV;yc6zT4#_rMDRsDaC3dGPS*0!E0r#1F@@0&i@^Hl(av8JoY6nT9B<HQ!Y7B#m<Scz_#e03x(+G2d&!-}hNSTO&zE34Ng?j;~w}--$ppfB!-L`AZNY-i)Mf{Yz4P{MVqI7aTvMpc8P;H0}HS4CxCZUV5clw1VnMPq?Y>pK;sWh_I@O2fb51U!26YCUciWS-vtUHu3Mv(;Z|IbqL4@GEyB%BjefsXYDLx&qEbx);XR=xTd-mrx&Gj5$s{6KnH;vWQa&5JvB#}ktRn?OHZm>d%>el+1n<uxv&y{Pj_$qf}WrbKMyKsN{7=w%u|2u69-YJ;m>+TiNAYwF=^K$D<Ei~DT!C=a4cQsosv%|AV&6nt|{P&0w6gu7N~kHux41RWns%Fv>Cr$&g1$bF{q3Vxj^c{~}O=(Sw@IP(#YqG$az?zA69MI5jAD7M=q1V8PL{j=h7>KW%X0L5IwKg#Mc^_cs83$dkW@*^4UpV-@gDOrpyEC01Z50j+F3g8fs)F0@fcq;|ki~UUjMeyL`W0Q^rvV5Tsepzry7SvT%PY^^41^@_-{nURlEE2tb3n=0&Q8gQR1T<c7y_PZL=4VwXt-lAL@gges<p;dbNfa>!MkKVQP%_MF(bs1_#VhYW?a15ql^x~}%=rjj1Kvf@lVNA88;HrgkzV)9a~u2uO!hWyI6xwb%HG+e`y3<kSXf)3^10F+mF~B<iLVm+)j7@6qWE5j8+M5-=6oAFk#rwJ>K7j6iPvdR>PeX0b(9C?MGr(o$lqK)9O5aO5RYejK9px_leBmiDJ09=y)?APN{LaawHy7;!Y!aA;)I6E&Ivdr_FE7iC^ngMv(iDEHkFy>&z#$&D4LVm9ASn3j0VS3j08%DaGwAf$gJV`#CAN6@HK!iE#d>SrBW6H1#A2dX*FKvcnP9Jn$^;J7WrHQN>E98!^k)2Sj$XAA^+YC^Qe^^10hOTUGx`)J+HlPVAk}RDFH+RiS$u6u06`Ek{ab^{UsSy@Rh}W1fdFJ^og_$0O8HqWJ7{>MqW{!<-$P9!UM1Slgv4%Z?gK0#jHL}+vsITiUy(iVYiK4LA65TLjuH*vdMzKkN<Zc0C87L9@PrAxs<iiZGrM^67r8CFFc*5ta#FU2|YRxvXcy4kXg5zYKQUw!CIq`H~w(>i$8vIN0aXB5-2?bD!&)o;~WLA3wRIr9kVjFFlIUF!LnnmP5KzeNy@I(pOMZ-s`}xTS`mPG^RnWlI`&4F`Q(AJ+WO$I-|ySv2*-oRrrES)nTtuEN>9_z)b=lt2-^jRC*<@2`6cnqbAb~>g=5ZS!1w2Tx!3T_b=Si=1jsE<l{l4Dw1U0L%|klFEE(8(ychzlY;%FF2OG^q;9&M_&w=WIxg(STauhCi9f;i{I&dEZ99TAa&_3-p#|t|aQDhLtnnc4h;Ao)&<nOzAhyrx|Na_y*0Pyp!N*dcd)<2PYY^u&$8)dr!@n`*bltK1gJG(-OBH|%zj&;LvrNbG8_%D+6-Q6EVIxm(n*Eu%>ON*Z->Kw4ts((WexeL-%==pHTt=6rk<%q5O3fO|N5|+!hJ}K=i)}OexSbygFzH%+R0E+ZKQPJ+WrbIyXTL*A&k9_)E<aa7SaS$?S`S-XnobDmFmc0rw_{LaXNrLvB0{u&mizCtct6VoXaHDz@h1v#kX!BmSd+O`d25%D=nU<0+i5~J;B7W7>2rBn($9AoK*S+0oJYLXYiU*07UI$k+EM}|f%x6sczB(xHYR)7hB)n}-HEHxQ^sTlgGhIVHLmTqJzg)&>@bGh@I=6Eaf!x5Eh@{N$P63N#Bf~pYJ5U}su1tNHQLw_yo=9H*tiyggh@*m_al$PpKM?X>@(98;scfmCEr$Ui$*y}#0;Ik5)-UoMr6ytt879exWw9&^GTtJr|ITbM!>Y}Zq6Pky#j{UtGZb`l*z~06jZOscUwTnQ-eKTqA>K@~aHo_x(lQb+%vaE2h;kl*jb4nW?<5gg@L&?Dv)l}d)amyKn>Z+M#(pn-B>1HTTVV|&*C8~0!ge`GmjShX<3t1U2=W%oX1*X?+vjD_z}P)(+Pely{14h$Odj+Ua974f16y|o=1+t-1;BLqP~VzPU^O%8ej?Puzd>{c<_N*VILjb@c)cYt8u%GXGE4eOzk@l%wyt5BB8Z6zZM_E?0L@`#5aap(R@$I8OQ{60lN}h*x$qwSwZ7}$AKzCzo-QQ{$WRzi@&Xm)pJOPVKN~ac9|I!jg#x_Ed$~D6m`I_5L#h3j<0GbctYQ!T?8hN$M(H1)D>bLK1B`_RFUX&(kQ^S@qfWeHeCn8<fOJ4BEg49IWptF9@l8k$rwF~YJ_VA3fjZ1_T^Vjh_M;^N=+0!iUR>r#u~j8SmQNc5tgA&e3Q7_MtdlS@SsVHKK1;&$4;v1FiM~TrZ>HE*7eg7XU`#;(zQVyT0SLqyI#Zx&oaj6*pPqbv(Cb<Q%#3a`@<5>`Uu)VVWGDvnu@lD8L|Ed<fDM_?T=u|l=~w`nF?BqR(CbqA7;x<`V1S+NBk0TtCu4H9SzXNMB`m|w=~o$$hjqK3L47$0T3s1VL%$@2w=x>TNcQ9bQf5n6ZrJBNFfw4i)|;ZpC_XUkOQ{iC91SftX}*(a(SxuRZhEo>8;$X_KB1BdKG3JE#(?D>WC~>VGwen}22>fG-lbRPpT`((U|p48yP|ZXc{hRbJwtMh(uj6_a`W_rc;PumZ-BoIT_T>;GOa0KQV|Yqi<~?$G5RO(o8i_Npf*xRZy3m%F`y&qjqXp~$|o-;^ISx`9`lRpL@Xmeykl+!)Ie<K(%(26zK|6p_te=v@!@zO3@RQf(8RDpUBK>1rdc`@3XxHxUcX|fLH|1#TXo_-dL&Y{NsseBn@rMB-}z_Su%Gb6{Jf2e{A^8VsD_itgyDEKEA+&7j4K`Mx89@$g@8k=8f9;d)k+9?jZPa9K=;-lLmjWMZDWN0S^-__s0k)TPKNFFoX#)3zcJrHatXv{@r(g0MfyApEge!x)3fOf#rb#bx>PBGd5m62fIC-XaT1r{Z&rWtsC#ZHCw~?nhzWL_@^-w}p+4o;C<cYqn@g^*)}vbsfaNe$J$e8IW%}C);7m|Q8nNQ!!6i~1GoL!2L}OwfRsgmD2!3Mztq{YG0d#3TWdaGGVYPBPp&|m>*?gv;912<q4y|+pEjKvi;1Ysxer|wsUV!!29!*EQ8t8;<n0NY0jTVq_lqpfCF8f`Vb@vsawE$FpKFcQ|0(Lab1|Tz`?MCxtA;19I1?fX$#C!CJaaTBHXWedi#<uM2R1#?T+87`zPAGu{>(8^4g>}TNT(ztO_lxCLCV1H`l5PcXhvRqkUef{@6L#$}i_`i!L)1}5jDFU?+L&m4qRye<LVx(5PG7tB$&QnuE=pxKdc2d!jmvi;(U&9)zr+OM$zv!aR)i;^e7P|mbwM(lZsy2`jnf-EvP``GiDL<Cf6Oh{1t4REg4`Y0Fi_mP%}Mb2b7E*#!++0-iZ?iEM_4Pn6a*fA_9UN(aG0u)HxF4n#|~p17Qhlel>nOZk*LDR-X7UF{96Th>Z)|e`rR<1d2u0u)oOiJ@n*4M8J^_@Cc_+gE40wi@__Ywpgo7lcetL_4V|3WvyKu}OQRL|8AD>y{eM?NDAXsI8ee$vrxBJg7a$QffvCZfUoPW9c2#9CBJB=eDD0=f**~eG+*TOKCKg3Q1~BdK3O;+QVeGa(a;p~z#M}HP>XHy6t#;QJj)sQ3AL)`%nv^k+)w#$Eofc!=!PECrL5w2*(wiW0UU<I9^00-5_y}b&g0MGS37TUBq#;RQ-5e;^8y2CSYFT~5V~HG6gkcy+6`mnbPwA9@;DBa;9sod^D4)lWE{cvEwH-eNL=$QfH`poE0CW`Oc_|XsD$xX*d@8b%utR&_aC?RL_$L8xvEmcH$k<unzFS-pIxvM9La9Zk>_&;t!~QWVYyCxNsft?V0C4Kc&Tspuhok|56!@YBRHQB=PMtX@KH?oXCT3raKI5ddO%<cffB&YDG0-#;U_6m}vMA=QF2DWiAPeVdz6vFYQKKk*1QUSD5H5W4!|e0l50Mar<^oyys?`I!su2p>q#daVHP&c-m1%OikC^%$8kOtlqMXLet84@G=)jN%RQ#9qwCtK2gf6~d6vX9H4-3+>cvyG#r826X3*cADV#RwzpndcdJb0;mi->p!`Cps0R^}#<m&AV988#i_qw0zi8Ao9K=_fcB>T6%}Zit$XfC?#aY*#;*8aLK#R@1+mBmjeW06i$?<>jNtD=Pgeau4cz_)zJUYbBf4_~=f-L!0*2^uTEKJ?!Oj_2int8!Y_g5fFb#A=P~+>dX^C5TKEbRCOEa!E<6+89^%nv=G^>vTBwKNAPS^6i+oM<l&B>lqQAiNmi|%?kM(=rE2wjO@;@8w{GR`H-Nad7RE_hz{grFlk|fse)N?l|CY~N4jKOTU9D|!6i0j~iT7p?9bjp{bvlUXR3n}r5ipvZc~)ju7J)iKAQee#ptNKJ{HeTg&6CX@)-!cB&CYC(6w3gniVo7f#W37|q)sQOY6xz+J?D63VQorzpA_}lo)g1YY1Dp5UG`^n>nSCni?7r=Uc??U70#Qv7OhqqL9twSZ}Ut9%^+XLw!^yA1Qy}zRF8Pv29ZJkH6p`{LCfta1sd~x?#$NBf@V7l4%{!12u!%251_}{HaPj#7JlEJ68(zQ9OKQX_3K;b!^QYoz*RRN3C8i&xbd1rY~X4QIR*|ZDay#VX8M2#t{{t-i;It2=wPtt#V}FFIhHV*#ijhqyb-RFr}0=RJXjC#Wv~T-?Vd5{)24$^ZSg8o>ruEwrfHpCFE7f0pfA1!s>~dCBEput@}n+cX_7W*9(W}Y6>KEbc4mwP(4ej)rbSgR{2kTbHW~ymR_1$~4Nh!vbWnBdW`TJ?7tW<a=1=9IUp4B&MzeiBpnniN4~~BJPj^<6da%rVP1MJod-%4!P>iXI^(%5wie9?5>D^!gD3mF4b)Y$_ArMcUVAh)v`BzX+RYU8bR`M`j`%=a%Mw~rqoqt;J{A@Y(&p6_P^)X6_yw#{+S2<X9o_}4+g8z7_x7ij2FghHjvge4mf)TW>nOY;7$6s~$_`%gziDmj_QQi7ds_b%#hCOf4U5=C-$0GGYAHMzw2@p2@k1Zzx@)}mI^1;+>gZk+j89k`9`OfSYj7f)hO)Cepri6S6w+-t_Of&`z9B=KRW$dSe^<=6-!I^f1Do7jkYKnqIA++jV;K*pfhC@Qfh``x@{iBWgmcAmUL8pt8SUMNA^f0>f;v9w({yYgq-c--8N(-+9j&f<_E2&;HHOaV8ipf|%UbZKW`?hfZNMLibJ+jv&8!Vd6#kUwV6fT&=BD4g#Boxgn#(<p@JdZ!&daIfp&R<0n8D|Y2fayZ08kEiy>z~szRh%39D}qxkUU804;)TT1e5ph=l7gqCx*=<!#X_Y>79tVxIxYjJ1i+GX$CT0IH7@>(0k%YRu(0A}C6E{S9O0b54&dqsLy$cy+CO^C0>;gg-O|5<0xV|bhV{74g?I2BW2A2eJy5c-DPssI^iZFvX16n-LAut-v=Yy0B>}6<27ySYKBX5+o+pU)G3frkt{sVk^xSR@ASjU^{Sjym0Uf&mZAe715g2)BiE0W`MDBqB1E6~iKVl_T28wtGIl)LY6tnb0?7zJeW{<Bfhv10z7qW0X0ig$2sN91U6@H&po0+fGi|9anur;9{(I2a6k~JzGhGBskknq;~feJC!l0@*Q;sd}4L7-?gsvxB4g5&K4BK%}H<)Fp^0Nfye+H7z-!vqSkA`A>TxF~&h0mtk21XY-m1t3ka^?&+JpsTN)v1&X3qHEXZt-5s;9n^4)eS5o#^WR_gHDrPk`v!>2MB)OO!$8HfQ@cEu?I8o$_0}@59Jd7|KWGXL585+W$ODxG9<xwKem(}!N=Q&>XNNdll_NbHQ}RQh<@3ahp_59rD3Xg^C7Pc_jE<G$JG9$<ULv?9N0%{0^V}atrPpe(D%;cC8lf@*VDwF?cM;@sMpBer3jPWKCS6n?5@x0b(^H?yVmM6=+L?^feD<5_A<uT0F$gN>3`q2AOY)F9KTw8_u)5h}Z?obP5TAbw{dJijw%7wf!NpafSP)1mSn=O|pqGGaLmRfI>><Yg5aDLMnd@HjgkAMjO#y5Rz}dQV(iv|-EA*jP$fxdhe6R_(P84x93%^Ry-?_olJ^^=yi;fmHXjZO~!CpN9LWB=~8J+fH5Rr}v9RTP8g@St-3QZ6;>|P9Zf>YxDb=?<w;BF3g>%4mcqt)N`y0JrN9Ka27n&Bn}p$e?+wG0AveURRKKa5ncW`GL_xFdbC;#&Pt{J>#~*>Mfps1k`qp`A0fA@4Efq?WV_{T<I&&fCKVwsWjT&0K+K(9m3lvECdR^-hB4pT|MJ3Cnl!xD{)uIYR{230RXk#AR2z&I8;a;{r3^L2zKcul*c`IhTg2{aspVjR-F2l2HWAarc^|Q^dRWqrp5ywTm=v2(0L083t%P%*?pGh0MWl|7<XWjuVVgkXx7%w2S{qY{d`{<mrf1wWTEFoB9J4jH@4zYC$)_`0s^9?8>`c7VpasLSeI{SMV<^P)d(I@OC}Uc#QG4A~L0V?Kj{F370UCH|K#f0~BnG%DZ`%XYkqrqDa4g;F&DDgeCQ-egjsUKlcknB9Z|o0-z=k9R;&#^bHQU65+CI+7<g8%?<#k;Ad8&YRBaw9AiqygcMIIDFdM>nIrJ+Lcyo3BoLkKlC)?YGK);pa;DEO5^Y;a3l)yyt-#+-lzsr;XpZu0l%wuzmK5khh5nu6>7cEMQJOzoz}xO*p2;IitYQ;8^(FIlS@RfsWFq!$@Rf6H;{6NjBID6>!XZ_<I~Ww5uLg}~G2wSs(x!S8_@K*P;f~E0lVOVmOdw7UHIwrKMri>`(x$Bl@4-KSlXbvT$Z!z0i)4Ew{~7ojO*{tHVl0{5)PwH8N>ok^Z0T3%22n{^-Ehi;Pa{h#{VRX%(PIJ;#*CQxJ*e>J0;|vJycV+4k>(#vGx3J}B*#JvIUu+xM1o57w8*r?m${G;uG+sbnD`&Uq>%ioCxeJR%FGWYrCalC@Z0i1Wdn65F*iE9S~wA%?jLZvh$V&dS{ifjsJ1p%HwWvAGsRZP?Sv*6a#Os3xj-%;7j}{Um;JgxjZI|lqR^H4VfMZFy!qg~pZ>kEicbgSBmm7$sKa0BmgyuJlr4()<Em6BAdKNPyjQjR0kuxl)vbCBf=Rk_CKnswp36RB7ZWmc&tQJl34}ZW@uQBn%$#FG&lDfvMw4unyuiFs6>l<{#d>U|)1lHnzQ@#zuoE$&@#t}{<&DaX7!i0#=r)`LJyJQWoylu!v>Uf$);wF#V1LdBQN7Ls&Q2%m?og!pqH#Wy1FgG0cSN!1_rgtt0ipq1JOlgADKunN*eH~Lu-3NYWY#(NSsdVKI)P~=1NK&{!23K&j^3sC{q#^5BS_pkKo8f@-g)O`$aWedfNT66UU-~=m7a=M)*5R$y#X~|Kp-~(_-F%+_SyB43UD)JXtPf5CyTn1vE=CYk9gWowg+2lY55Ojznt4ACW3rQ{82WcrcYgTmf;mmV&?)w0c|#fY2_5|`hVR(j&eB;M$ah3-wDlYRgd<d4R>*1MfOI96F^@-sS`k)DTsx)(mdt{BXWA%)|2KH=s7Q~G^ibJl4p!d;%0b|0_Y9XDe%F6{oOTLg6L3Fhhxc_k3{7>cpbnXHD4!cl0ohLwq;7l%(yMI3lyU(aFqz|(AGEao_QA9u)nv!tj0Yw&v30;TAb>FKJCdvbwQ+@V=4Zvi$X!M6mY@Qltxz97?vX@*R%Z8o3I|n2H1;7=jv-&Y?D-@!MR_o`;EYw_+ZPoqV5YdQ!7e8RdmzdnH^SSZ<S4CJ)QYQ<+^sOAW6i=j!5S^$|J1cD7AQrZ2xQuAMdlDO=+KrQwrdf29g1lqIwP5t#EPN66W**4~7IO)AlV8ctd>)^wu0%Dsb;WespTRO{Xi8s&b;Ud*4avvwL&)7e^y^1miMCtUb*|Xm{xdF&BBvxP}C}8<e+A9RC;xSckWaq+h9zCt~xHTUstocAG=H^4+Bp6R&k^c>2kK_>qV{_!cpmkW}Jp0RC{{3q}m>M~9Ho8Wx+91UFyR0{IZ=M|aZQ84;{tuG5a{H-0JS-5z9VuYD)8Am!=9q{kGQCSq8t0vn9XG|?MmiiszcapvHX;he#mKTNEF*WjoTKmFnklc0yDsRB;!Li-VE9}5P5-_=D#YcOtkiyu}`c;O2HL@u>8yDw6JclX`)B(_P0mdUSzfEhweGa@J$-kP!FhE>B_B3W7i4(H-4#x_>y`kTYLciD{re<xD0$}u+}bj&&#*QpmkJVT{52c^H-m7`8mc5ajMcxdIGmybUsik^91WCL1DqxBX*MqX!tYQW68beFA;uoO88qD`YMV_0^0=#GDrqnb`KZ{rq6>Aqwl!DfBL8ria;y_W|BcrRxTI689X&|bi$-o!Kx2n;z3Q_2bUzUQvbEH8ql4w%{PP<rdkR@FG$(IRdrTAfK>OKGH;2==Y1PwAxlK6+3qV^d!AQyTooJ}t4oBm<+i!H~K1WSJ4KT88-mR2f1&iH_a>$9cY5(65TQ!oXTLO4@<s-MfzUI!-W-)Z>jR1KqWsS4k!=CFV#>l;@%zHK0`k!^T)jEnz-MCqZ+S7@~J|?!#iv)?)7S1HR6HYClB{gQzT2rVwht2BgzpN@GoK(+ZnCmO<qoMO&FE^#xWuOuMQt>m>j{h!pyU{sE&6Hh52){>K|`-zs0HD8FSPKi5Ds(iFfsHI52!M3DaBJyMp%mqjg*&;to3WO7+_k@*m9i5wB?8+8&X+IB8jtpXLRE$P!AR?e0#Oe}TVS*bv;m?y?Zw*3tyud2a1EV?zGi-Y#K>^p?=9qi~)996~<2<%ETje4evx3jFuEfL7|OJu^!z)zADeJAmfc-E3zT!eYN9g~|Nci#aZ2BMf8jJSv)**7gFe#Ck8O4`do>oRgT_Z6!T5uUN_oj`MwMmN4~{q;7Hw&<Ds&6qa=5)e5Hqd)+nEjdu?(jhWVPZd}$xj-6Ilw9CicD2T}fEg}mPZwCk6s~4WyScAu2S{#?TIEEgH5V`{W0H3Y-f7$sbV|5rfR632_H*Mj-jO+~81IhknQg$@n8n7&At&3^3Zt)i`N-kdz!E1`r`o0ypkGOn_5Bi2k`6*AVQUAf0!uKv1f7l%NP#CwRYvvzGgK;SQ$`82sKze~Y+s^sjS0O3jnbDDb}tUHdjXBKi*FY!=^&kwdpck!H{7OQ^ZO<I;!ME%I%s*6`l#S(H-T*(ZQ{VHA_kvLJIbSMG`jCidK5(T^}!(nalj%Vo~}sxvDLJsi9CAIQJ|mNUHI85TDOO1?(l5aPFY4WMqt8aC|Wf8O(T3({2ksAxr#Q@QeRb)Qx94P<hdobBf%t__F&pEDmBDi+@AeB+lT`i)e<9T4P0+63ois7hMR8AX2hjdSuGiz7O$UL+&X`2`O}4|TwhC$u~B<&3;}K8*47>{!%e|IcA_;Wjb#w8#GS%M6OX%F6PI0_q%Ck4<cDj44!F4pIb4H)eUM1C)`*Lupxy_g)}fmvv)7R9srV6c62P5F`OGnm6axhLeYHrj;|82!M_-*!A?@EHuf#&R5*Sg$%$i~b9W)S|_BE7M{GH-E;W?}I6H1oJwroB95<ovkOQfeZ5~@<mG{U9qGwjsZk4I@n_m&BlAob9+DXaWn--_*)g~dye$$AKPS>t6hneo7S&TQoUItU^JtV8ivKB<+~Sxxz3;-dnx2Vv`5^4YV<ETDqevRhRp1{N|aqI!0F+96Y+lz4chbYvk-+Y!H76PT(&j^(e9xOA!vB=5nz(t@+>Xgkx(p$xPe%EWqAPp?kz0O;r!la`ih{O-~$A3ul3{^q<dwR$H=1cx!?Lx2<|(%$TMcQn*`rz!-hpAa%k4@Fx;Qlxh!t`l#MwhS)zWdHfjrLAYC_HroV;h0R?9vR99d~3zn<O2)dHkfoBalcqwMyCG&AKG7aw?bIPD*A4<e^%A+=I|m#Jy?KDa!UZ_W`3+^hm__%26dZ?^-trB&&X9?qV`m)&03B2d5B~;Nl3}_>%`q|O{rA*b^ySDUb%aqAC7sutZjesi8*~AXwDR!7i%UKooR78eid1siemhLhkV8F+@kT<-O1sb7Xct7A|LjLTS4A&99@*AsXJqgPYO^N-UW18GI;=K=<;4T4Oq_=@9rViYI`xVtpOrvK7BnKZ~#_St?lwX*Ur#dCK30}ys8v$Eu!MntaYp#Ld<_mp!z8}tvv0tOF!*X?Z|mu_c0|ZXx>5q(H@n`+an`MjN0*6?9U;{QyO}uIH~gxQNNdPtofjl+Nj9rnu?#wr3tBAQE}@R5dw<pa^uPOAIT-#=&M7v#(@<oY1p+z$@v?Qg+I7R8ghe|0yoOlQo{;JwfxVXLlBzz&e%#4!QW?#DiJkBVC*i2zm@TcHtRkazsPjyMpPLhDL491AlnFkf*@;`mWKZSEQ068_w_dseF3}n1y<8kxgHg}#MFIc0#%L(GPk5V4{>||5j}?_06<l<F_#7u&j2b%WDF(HSZM<Qx6E9u?QE0-O=1$Rts(M_h%z&CiY6n6!9cEN(3$}pwg9~VrvPhW@ZB_!)h1)Un7%Z>>YcwvG%tO1J-e6RH8=SNHnflXd7pPdf%7<{(yka$JeOfR)rJ5d&!DsJ^~`kaA_(NcbSupLa?@@}?|skhy8RtDwk+ZAGUh1^K6X}i`za?7sj&2rz-dU}RB(VuTv%i}QU)>dz;_c!Nbp>XE8AZoGvQHGifdP9Ev8{0kaxZ1T2^m;)roe{U8ckT-}miL;d!?R=p?dMwr1eDf9=H^f%ESdtrofJvZ~AeuEBrDzOUgkmy@<*X2^Syk;%BPdztyt;Xefn5+iLtr_BYVg>36>=XCj(R#mN1>C-kU29>62qH1YVPZJS%a~e?;g?w-8<6e$^=PyaGD!?N!0hpdfHvlfo&EBzxEO+01FR!&>ty+1i(?&7XsjYO}PQM_V6%8q%vsRNhv`vBwu7ox#MD^}ElYtMWZufaxG%;bJ5Ho2?HcL$`Su^5vE!R{-E$_9KMn!cucU^z|1(9V}R{JE=<-svB#OToY)I1%F7293wdkbo_TPLQ~)z{tc&fsIO9VYW#_C6gybHxFNL7V;EFZWY@&lj%4rwfyz)8Dty9sBdA%kAgyzdv;o^8>o?vTxqpwXWCo>s<CXwW_ni1_Fo&RhGZ+yZjigc4k>UoAa*vbIg^fCAtu~+s@BTm&%->ZaTNE6&uj^?WXd}g--pUCNs=@&b|6S_|W@xjTGZ4OPUAUjW!C4CzG{}<E>Js<nMVT7Da}_U~m{BN(U1ykt4vFt;aGVu!E0})xpuKtSU@ZRmAm7J)pRnr$YgNK%o#@Yc2njMp71uku;L_!P<uiQ}IL(7mYPyp*3ROs04*hg~LL^hj|!7G<m9Aa1J_Q0eUhq|GD6aXT(H>tYz7it=22R45$cbBy_0AMwo0GUzRe<EXLC16ImyYblI{t@0LMW)Vs4wg}kbv%w1hCD}{0rLDZ)MT9@lIRD~IFj!FQYPsV_)SXQct;jHxb>9!jHGf@B(8ja2aLU}kI=NOhHf**X4te{XBCq2y4KdF1pRE6Ov>rl?$cDf^vP?46TVc@!xP;%g}q~S{YN6KF&GEczIc&;6M68MB2X6?Wac=DM12?Pw{<-NI>Nfc6!aw&?3t<QK9js?BS^)MpPU;<gsXz-IUsx#b{NvNk3|Dok2t|6LGz`vAvKV2$y8WGhAbzkaYL>fNHmV+-mK75k&(1$N}GyA>5{~~6ND{aWI*rH#$rv>%{tvI8;6=ntxK^2EJ<)`x)&u43wQ7gi>|9$EKiNi4jlFkeeSp*22!4Qai+^yP%q5Y(mHI7wn25w2vT~4%EZ7!PH-z;dZ0guUGl@2ruFgHX|&^hEoQw^g#2xoK11-kz@v=ht43}q#rf}y81?njmnF8${jH1=F_`<B(MV$p>?afSY4TsA}0g(@G#EQwv}jtRt!oTAvNbPQloL<MkB7#RzV0;B51P=O5)fXuR%)OIs?zTob%!5Wv6`?w@I&4@zo2^y{f8&ow686jiNC}mdSz8)BfVB7+Q1?QDNP?TcHC+};p)esQ23<Bc9|0ofZn3&Nf{w8BmIqe){X)<SLN0kya<}eV%;Xh-@{HBt`D7z?sxh@kaTJ-4`uy>d?a*$ToSe$$1rTLIkjx#evwH%gx(LM=x-<)6#{g@<e7A6yhxfCu*E48j9GD(_2Fzmn5ffnxa+_TTGFHB(B`>H##R!e%2w`z<pD6t`ggepx;%UZZrv|D{6q5y{J3V0SGN}&dL%DAQTN>#K=!{g6Jh;y=Tr6I5y$2{Tz8*uMykgDKYy>4#iWj-);Wvpl;dU+|_WK^}gP59W*vW5zV?<^OD!-VR#qv48fH4z5Mk_>c-jU$5Cb6uRT2>@6M-O;tIAPtHzL#`$b2V~osx}=JP2#;LkK;2CEFx{vER{8V2di>S@q+D%4ONx!*!Xo>9CI$WDixWU{p_6s}<V+cxuX{PHK0I6TBsEWu#<}b|lrCe^Eg8M<8%Ayb)a{ZO-KC{<iZ%b{ZeH6hibg5>Wy$;DM1FYsqjgNHadRT@sCi+)AXkI{gk9+{@~`guQ0aF8Xk+rXbI{<aTKaY}HwZM}W?ULd0lxN=;p`ib;n5{CA|RZ2wi!_;6fUS~ILEW_6CGLgEgo&KmQ&(VvzFhKV~H<`gPd=QKo70$X`HJy%ZuJkQLwq&o#(P{smv!5lU~kTZ|j~n!9<B7pmvM-7!FI5n_M$c^Zft3tvrG%0%+JgeuF7@&ldz43cJXpVUf5HjW@!Zu}V;&AW~>x;H2xR-~pGM3Bke3ke1irfwmjn3Xx9b8iJ|7dukyesZHEtJ#r}qZ{Rd`=V0Ir_VEZKm)368)gU4nB%59}B9Z#mk%wuRE!<D5crb<yY&CqaFqz~X6rs0C<L-^277Z(u(<9odP<mCpJ{0B~ga^iWpB`>-q5+>Cyzq&qgId4Uz#D7{$}!DvL?Z!ysWcC^2e>7wxynRHntilJw?CUl_UkC*KV_5sbqx@{^Z_)iy69#bq9EdUJ6z+A4Drd18ltg>PD(eD$Rb#_6{@x(dN|UWH!?yZCHb{2KEAV2dXx-_1*BPZTlpM$oRiE~vytVkj?_x3^3ya5Md=UIyf1?LQ?D^DBVMk{aY*c%z(5fuDio4Q3p1UWp}@jRR|=X)piVpAzGp4Rc!oi<PFNP$fkd*=gY0|yEVlm69$2nBZ#;-28<{^z9AU$FkqKz#`%sD*7P*VAx9DbwcGLR5*NaZ)Co`hl<Y+!Crb-bFYTlmcOeQ%<YTg+4T|3+~V)?=B!Tj(|tHNfd?j=Wftl4zQJ9D`;S0(-&<x!5FK)->p5zJONi!i_^WNS>B#0Y2->I5s-u7efnW?z{JJSf!ABD0-vfXa@cP~E6lvtc*TNg8rCzF*<o4#l)C7Uv|O#ZvOwT#Y<*|0jbp(UR*|9r%LB^$?>|`Nq?&#E36<E=bEWtTp0H{Q5WmDrX?WX$fa`Vf}`KjK%AcD*TAQke~sIk_YxfGsJ|jMB?8eR4j?!p=)Q|iWs8G%TxX1Ih*sC6W*0nN>erxLFHk$We^}rU;$0~D=aZ@{JaoF;gBhb2pXpIMMoLJE=Pl2W%uTAD}Z8ASQtT?LQpI8l$WIJEh3}WQB-dkN-@RK4GML{UXY(gr%I~p<MGVo+U(=PLZJL=*a{I51i~k_&|Fb{zlX7hbn)ebdV-^`B)8v*XT<ubIWWRrGO3%(+4PDdWX~9rJr5tRmfIsA>L)le;@$`p;2rWQ25v$WxTSzwmSAV(iU=Ob4-B%=8neDKfMb{Jnv!ot$jsCN0Vg(MdcqvBdu^f0c{B;sc~Nc~upF({Mv!8|Mxc?oN&7=Lc}}DcIs8pFB71+l5t-w+(N|srSehy~p%2IqTq@=O@VCWM^i9v)zySESqLwfVe&lvZXS{C+eqPXhNy1HqpS4B^?NBTIqP3%<AabX(H<m{x=nFx>h@o!rI_JuTMN6^ZbtTt>5tTpiLehI<IrlBk>2Pr6tT2+D@}>h?@l3xcMn8zOd)K;^XU3HlYaJMj_jRR_>CuO)883S^qgQ9fIpcpP3%>+R8H&u!fE7xX)RQqJ4^=i3c}R`8hNpW;npLX;B_9gEWL}rDi7;%`QL<syN4#4dom`?B&Ag4V(fpqBe=h1V(7NR&8N`xDZ7c-!{$>LzGkAAPG`;1rDO7QhC%lvfe~w9lj~-z1@Q@c9o{mFcBw<*@$jl{ck|o`;0ap0zz6SDvCsmBV?WW_QVcvpt#^G+^6}earNz`s&B7&B_&}3Pqw1p^6k@#wZuqCTY2~oGe_B&y$wgBvO*Xo~i<CfyQ9VU;0m1{!`u4(#pmIamxg4NV4c?6}ZvXTg-ftd0?0t|xamvE9>qNNMf#(1Mr4u@JFf?5DUUh?V#s$-WQSFv2!J(UM0Qra9=J>Q&%w8l|RqG!z;iJCB@t!)J)rQZH@pIow70PWKr#(fw+qbD0pO2@s8o3aKh;Fh{P%$ZG_P~Z}j@-;bXqkQ#bVuEvuH^2e+%!Ya+ynS^cJWQ5g`->DNm3>(AzjC)cvn{uX=MM`*ZE#iJ@Xm`T0qSd7B{_1jY>Yv`r3)KV8)G6V4CT?PjHn(2J2`R5vh;d-bm7Dl#()Fe_~|%-47dXB@MCs{5m3QE6RIXm6&LDCyNvh$6!2MfO?U6D7BQmIunSdM>k=fU##3TAqLmO}eJ%oHea?6U_H_`?2Hs#7*Fg5IHN<ZcV@@d$i<>S^&I5k6a*_<zDZfZu>oz^UMOc5(dpcP>S{EfQmOKz)j*e;^iouzxDa_MSh-Iue!X)#KoE^M22+)txD+qe@2S24#xF!m@>@3kk$f}|JkMY4rNd08SA-z}(QDOdpAVy7Lfb|TiBv+mjS^*=t2BAU@&HBfJckmKFKNCF&s+6G<;(;L^qOfc{g(I9@YFDX<yr2SB@mLDOtX0PuOc=`b2XwK4CiLQ}fdZ7G#1)bbC{WH3;2K#(P1FgMsvmccytPz}3K~R@K!1R^I2P6)ex#`|^a)K>8c}&?m)Lq@A@Fv`4>-7On>cxceUnNnO37}x=B|oKD|l4Y^;W*J9M($SR(YSg5a;)>6BHWPDDFV$7>XQ)VMcR)+F8jMJY^yZFv1V;vtcWy`{nK+VrAY_8`E9);gjQK;3f9E3K2xhGJoYkI+|&`Ssu6dQh;H~Grtaf%{&njMNf9A#?yr!h;smY&aMg_=<pXv!|)nwEl<Ej-Vf4~J?Lso2oC~Dv_74oi;r4_pRJ^IgUa9iYLn%_D#|AN$2R4n?1x{f$|>#nW&g681*ckqMO#CQoss$$s0{gEVjGcT;VN4+y9OfIOpYs#D(4Ssz^><Byv<D8VK2||I7DxX0n`=RAo4iOATl+h()jW>lAzuvPIIA|J@nq512Ku^08o-L3#-2Y2n-xsJvL_LPs*%u?*s`$D=4)HhU{hKaYBj1ff2TwxFDX=!c!WgtyyBXgf4Pyfmx`pzMV4W=UfwNE*2g#+vSQC#yK$zC}V^IA)k1wlCScEDvo?`9cUn*vgQ_(eDBBzo~JOKbloxtK_;w>^9v+YA;Bkb#f+8-joIFbpLep;Rl{i(fgh;sa@Q(TDLm3CEvUWXTB)L)ZCjf(SrivbyPM36m(6(Le;RCWX@)AwI7{u;*J+bdVShK^atec3J<ZWnjU{_@=E%py&`Qj^__S+n$SYPqLZ2I!qWnU+N+D&k6$4Zwtz8uwsPi_eY3~$l&~fs$H72F5o_lbe>d8<xSz;owRC`YeELMva3gFbNHM>htXE7+V=G#^rx|BGW<~l;)BP+KvTD~Ae-G=#Sf^VNiA9d=Q<r9M>aFId~T#^iX_Q5oIFe1bCr==s~+IJ7^>P(m|P}bkJ6Go-ep)z(M4^#Py)8Ny^N6c9zoxV{%W#flwq!l>l95I1bt7jzviGn!gov7eeB=@TL0CIG9))TNQH*8e{q8f&)Xjkb!YCzZ1C`DprpFcU}Yox?kX0K~P^!;aXRI;bbz+s#f{p2hd0X;#yeiDI>8(@3+@p}#vbirA(#|xf0dtvRy)h{Eax~dOFF8D>grYgB1umuj~XmRMJUUa{6iQN~nTi2lqQe`(EpOagRvdd@la3}sU=iRXnsmm)@@I4%W5j6$IG_3iW!VemxSIMM3nqH^Q2nFpM^}rhXM17-x(jYx?|HDp7Ku~o=M+)h&ePP(4Eh;!H5;qq=G&0e}VuyT=JsAxs8fQvTBSiiCcoamAodK7YC#a0JpmRlUt|LK2?mdoG@<h$HbM??kxN1j@prUPlC&)6J^MN+UH+sNVuk7WuGxL6qE73O6z?WQ^rs`VDUz0c;b%F+%L*QuFch)$evui4VCeho3!U92>0lZ++^~!(NQ%A4lHVOksk$)wSm9>)~t3t+P)#SpR;dH2LI|OW6&q|q55Kfc{s_Fp5@d|(s4t^jQbmYAnGXft~?Eqe*S2`Gz?6-0a*(-}q-F+*5nfs}=>TiBY*^Xg{heI7Kveg0AM#_`nP61&<>8~X9u`jwRSkav?dUjmqLI43dO0b1y5P}O{wm5Z$u*0w+&L|m0K4~m4aJN@Yo3R+Yd5(t%+QC+S*9EvQe0%ugryGdw-OXhprmg#*2*6Ci*0seRHxqIdMJJOSJvfX3hi6F@I2aGk_d9^JD~m0YI0S;K)f##bz=-Gll}tjE+~SIKAa7!*6o!nMvSlMGLUhItx^o;+RkX&Y>IAdt)hp`3DuZuBKee*a4IJ#i0z6Owd$53G+C%DA>JR!Yr>5S@#3Cr(8L%aU%W_lB7dM-3Ah_rVGYaM*Jl3Vx$&_~#&?uE1Ait7!|K5%uWf%=yuCl2L7sN`Z>)BzhmfEV;#;+KrGP3}by)+&s=G7_^z`6Fd0&_n0i`F<Afik!Zn3dQRf)TA|s&4B<?5`!Lsnlvy#o5+>n9tYLG`j!+W9`ix#&`}?wGe>il5B7kDZemJdJ>B}wGb;PZKvnta&`)Wfxn61Pndliy=LodiuG=6yrw5Fj0m!saA4aXW!ANlU>3j3c1Z8JO~d<3t|x56lf!w`&;NgCM;&->82b_WcQ)i{&cYE5Qd+0lT$^dQ)1n$7Y^Y9B7H;mK#iR*em3#qykP@*`I&SX1O^|&GKKWIy59`JQFa4ZAuiCE6Q=6v<wOPMU&LD65%nFI2u-#sSTgjmBY0*Qye*t)4OP7i%Q@}FV#Y0#7l&nqO504JQMEbHX!jD&sI0bIjieiXrRi14dVx7Wr)mKC!f~%~cufkympGWB7N8R*p={L0KObgp^G&P;h&erKL&9-=#=iupGKvi4+8AeA7LDL?7o*gy}UEO!jvOL`9apCU=i#-R;1p0u2=gNUcwGzn@yL(@8*G6@~@N-i!-LwdNIfSguy1_me9!xUq(%NI^epb*Q<<q2B0J_<CjDYdJ<{XEnd49ZX`i{pr?-VTFg#n}Ly0o$#_mg8PO6*4g-xHP~PgAG2avF}GQ+-}kC$H*4LhM|vTE+N*6{Z4xmWhxwC~)OsvH$UYh=^Uc^LK92s~YFmvyr02TOmYoJpp<cs@L_;qHTz*Ry8g-2iaTDB5u@4V907%l)bjA%l_E#KA=6xW3TVzwoHKV=n+<??T5@G{FueT+tHX<S%&<NmeVv!I@S#YyDk$@dM-E9ZOiDdn~~#w=ut!jtE|l3R`5hecQ*!Ob2(#1%3HR2GE#UvGRvu->k|M%YkO(M{P$cSyzdp+$EgSkP6~^%_m^40IXcxNwgj%50ME%+HKfu_jtVGI{<#N<{ylMx@_Y%*_50VJG^}G7Z#K2qpbq)kbN*YfSY?Urv4A01R-HNAbag0R1+sC$7gL-0R)+pNSvp%Nb*N@^yr6JN`7{*1|09*zwT#M#Xet8tRng1g3NjPiqtPa?)#N5s_SB8}EAA<Xv&$7!ES`CR_mNyt2E_Cpm2ap(^lh4g;&~qzhB27_N(UCZTz3XaCz}CKP;Qkk<~bE|#fLW6+0e&^aSyMrpQ-PcH`n=5k9s!r`Q|M3_R~uTZSX&*J<t;5EzHEJrAMSU<?}@gY^nf0+jmO17AJ9d=r}|mT>+`QnQenwi~Wao1^&9~4jcs>*eonH=&Zpc+cBw$!0HeuRw`VQG$kc;<=Kpd-5kT(C4F_xmG4d8ym%N~C|Eo$dzJi?O-~guec$cRH3ys$k*NQPLe=3nt}=6>#O&Xbp#5)*m^}c)D*e28K3(AJuD)~bk!qA6D?gy~+7_-4;D!1doHTX)AkO;3mGiMTBur%^sBCu+&rv^!ra@dB#l-<!<S~?8Su#k2nlR%-st~hVGLTaO9Cm$Nz2$xvffw0lLOR-0Z~RgP39Px>D<9WjLdPJ9SGn$7g^s$BSDJW##NESNZH?7FK+^lHEEW8Y|6-`Ji>ZbU&5se9>Ac!^XFgK_HqNS4F+q{A>^nwWYsnizw<)(@Hw&nK6o=?XX|mxB;&)&M(kI6N`BUe?4=I#FeSc4am|s-bcp#)-)1tOg3&V2Gik9vT%7|i=InQw)a<q(#o(foCEkH%uh)9Ea-viJiI2BfZsQi%<P$q!Qjuj}XAOKEIr{L526m9lZm|5pOz`ZCo3?tEzsJQ1$_-0uE-M`1N8F^nGfdRY(;n6>0-12_Aa?aOiDjTHr23&*YII7Q1-}pxl$6VQ`5y-B2&h0NYz0Sdwm$`|#x~31$_RCuZOz|>iIRMg7KSg*A_<gBt^4(eRVRYzn)C<}N7L;+dFe}#1&<QKP1H%-e%l&q^>%3o0%wPiMJn1-N=5etneCv=%P3gtx5U?CHdd23$78`&<J6jXdQ;?jq>7+LzL5DUP(}VKLc|{dLM@S0Z_`6N0mXrn8B#9$#Xo)eykbSx?^qW4o`T}ncC}q?)30}#eLCNl6pr8Gm_Kp>$iyO6hR_3}Cf339JAZq1`rLRCaRS`OiWbZN9g6-hMVO?_Ik=;@G8#3AeB`LdqJ4<f{Ez^Gia};rYH|qo3PC8fTWQIWV`DMXV9)S}Y<j4RPdafqmvh48o9hDG`bIzS2j=DC=LzFmg_Ksn{R3b@{{D@c#V+=zGFQ@>b0HFYpdc5?ajd|VG^#yzNm2&MmmTZT=t^@vM%&^FXmO16x%BjqGE}@K(NxC?pGl%XGL*_1!aN`fSut(D)SkFMfK%xF%fxyA4Ox-Ep7IE07F`-dK5ZGTeuZsRGC>i;GM3fXcRX{12l@qwZ<WsYn#*jF+Y19}2*kCvt%txGOVE3W?833RrM5ZPG!6Z+-ltWQV6KX>7`HE_Yq8_hiG;Qz(ZDj*ZsZ*RO@p-UXL2Wg$)2Qh+yBe5f^J`H1G^j!DPm;|O{2{OCag;KB+I0{u)2@l%uNp?dML@25&ghkAS8mzjHg9`=CxPcVC^JHF>u?jD4re-7hgpkc5$2!5O&*t`JEns%A+L9Br#swz*KsdC2ri|_TD`6tjEs!WsLxSGi-mJp0z6oHg;^{XO{98djXz_Samp*wc$7D>f*{w926EymCHtm>;|<~;Qc8c@Ho88k2()D%WsM-&H2K4@zO117F3sMj>i62)o(+aEA7hL>UAtnXb4BF{@<fK=GyFtep1sQ}(X5tfOqp>?5R_i@FVa4Z0rHftM8ojlzkmE55DNjpypb{?nxb}Wda3Nw4Qg84|4K$eA|m2iZIURRCJ9mrxKzGqB}RqWxA>qS5#h`atPpbOF{Rfa=LMll(gb_A<g-^Ezp+8_8y(Lysfnzn`>ewMAXe8+hM>wcr+A>M-^ft>1N?8Zw3l0QuMf<_c<k*uI|#PtGrFA2;S9qyeh+H+n-f<N2jVQ}7m}D2_LdB9<^oxNx2&&d@H99s0%|;bUZ42vYeIEgh!nj^nj-0%Br~ddx67rLu#2`AZK7pKo{ebJ8*PfF)K}a|Y6?j*kw%M?T_yvF;iyEI>0uiHvp@)tppaM`5D3H3D94aI&ipju$komarUWr1k5nv!Bw_{_k$?aM5Ck9q00zv1w?tq1wAxF)mvvpERMQ=cSz8Jq{UA)b10BR~>a3KO9p;v)D2QzVS_u#AYL9ksM_h%)^`nl_RUi-!Gr&Skae32?>j=7<HU=LZrS!g7T^j4IH!ZCk<jad2<tYeziH;lve_+?h*1yUPPS~ANO91B~{-E_k61j9Pq-3>VbZXGT#sk<;>Sy{{Om$c=SVQ7`5165t2)>Z5(!Cnv^^9Vm-eNS_@NzqUTkMl`?VRaw-IT3+Oae{4+uhw_iDf*rFcS9~edreF1z6Y|M@OD1mG{+WOgJ*P->dq&RkrWZ<lV4?FnXAT4w+VS(T!0~>Ap)LLVdqYu{*f~fLo<sG4PEmMBs50+Y^1@yP(V^7Hp(@^vW<os!L1c$HDy&a)9*Zkbfex@$+RE2{Vxjtvd+U<A_WW?;n#u|1l?EtYJdM`0Jx}IadAhK)7M>b?cKaplQK1KVn4*YGOeb0-q+V*S+C?Eh9~AEV3wB9P@{w4N!cbDN!BBsW&r27F*`z%BZI6Lq3_tJ$|ziuC|azHdI)&*?Te_Tq<(rGl0b-^b4Q_t-F)}H|nea1W?F?QtWd+m?XaJFholM)O#7acuyc-y=y~pq?TCrz6To5f}3N4PKhzEszuN9lz}Zex#uQxTz`x(&RO+7TzjwsERKlLj}$yhK<aO#P6oky?a2P2ca$e5n_o({W_Bl}=;2XU(F+tb(1S-<>%SkA7zkZVf)SFnguKkPg7ey<vGox^N3rB40;Nz-O--`*lVbpk?;uCdyR;=pr-4H6zt5XNOXOWI;zfku;<<Is^$rY2JsBi|IXwx5lmK_smt>hkOZ!5+$x(vdjA+9?wxU$n=cJK;&~|7z&JInwy>w~>+zg=m_@?RTctVl3n*9Qlqvkr_sah^r0FW}DO5rUQ>>e&*hnIQj08&N`Vt8p<&mwI?Oj}BHn|FsB>LQA{lex$0JvF=qOE6|bw{UYT&y3$(J?=#9GXig)F-j@51mYfijWm64a0-b@q6dm_B9+(4YVz7{UD46K%CfU1UeM&h^C!f6nu6oJU88Vp4gm?GyqY=>VGU2$JOdm@ZCYgT2;-Hg8qv!HvFLbzN{^%m1Y;2P)uopg)9VEir0r*`VYq)a9we~O1SJrJ_R7-e9*7)5<4MvVa%>G6XA*ukb_$ZssT=&ME#zL+k9zX%=}j@p1_mWaOeu^K(xV`7MX~XaK0m_bzZD@lb#M(j-I8lc{HvF$fG|x78%h-|@#-4CfqMPtfI!b$RSLmKzx+0I2-;1mDq*Bpk|Cn=MpnDOqbeXsR?{I>>9!04Vw5w}_UKkZnktjRP6kdVYJu5W7`p<7)!|vpPpA%ZQ6BNiG|+1@s!z`I05KJG<+x!|FmvE+VAB}G%&80cyt%7Mda!7?k%KS%oz76oy=4}J<@~Xe=NBw4q~WqYM&i6-A9wcB0~-Fn;R5-8yYYt(CWg9gD;<)bL`75)>Rb|r+JjDPIQmz(!F7#lC$l&woHCCcz|9~WM2&=`g!6uPV`&W@**3Z@TD1cklf>@yzUsS;m6BA-_{Pywp3}yt?#Q89?<g1-siwvuP7x7OL#tG2MGx%^)~&o$80sA*RlyVq?;S!tO(*3b3A-I8G1@SFXug9ENBmkQ&}6m3*>up2QXSluMrMUYEMWjKNPp`0it&<L!!J?}C)BqWiG5>EjvfIE7?q=j@CmidOvWk4E%S_!sG=i+kIIxRvb3=6*%N7ovbNN~;@@5N*Ym&C^TR0~?C2z(O-~4lfYA6Lo{0Ohk%ush`s<49#6d%9aflZO15DK#UB{;%ejd+C0(upa&aeEE@0j4J5q5ta@Xlu_a_;(fG2XtOWAg<1Nupe;L))5*W)5dSmi!ww>s2rq?Ec!0R^Xf#otdJ_pz-GJ=nrrFl1Q_F(8*cO8!B%JlUYl2RuTEUq>mF>F@-h`-s7S3jhD$l*>gGmHr(m5n3(?=oA##72ryTOA(xA5`usT06zlZ=RELm0BbZ8-h7vZ7b8lKRbmaL|y`ja<?$1wTL_F@hX;WpNdQj2*YeQ8M{Ud}KYrTYiM1?r|qa%Fx0PpVJ+9Vqf-3QYky9BS~M|swRs{K<)uUPOaH@u>lPz{I|u1iiArmw*#y~#K+&a5#%WVs}D3;9v*SKkL6MD{ysIicp9*%s8oOVs1trM+EzfDZV`6W+@?2Meppi2E<QX5lobEMO=y1W@?Iek_arqeUxynQP<MR=S|na@2W|-g|XNunGswq4&Nl{0U9yoVftZnSDc%Wl9progiK}Yx19-qPfF&NuS3a3DY=pr_Ya%AxL)$VY}d`C>@<~d`lsiuXC8*G#ky9FcD4tKmk{aL^xx&Co$io*K)W9QKp;}(AgoobK(#kU0$EXHt3(hpxH75A&}tq#ukKSLqQj6?(b|lkRejrK=QdQMPJSH1R<-_h6Nr~q$wHy)gJ@_7^H)e?m%2-QF{tT#RI|z_^9Zh%!ay3e3AvWG}PYrr=DnSSR-#OU(%c@u&tIbaMD_Q%62;m*MjNw+WjA|d$oxx=}$Bj4V&7R>@O=I<Hs9VcM=QY<cHN|*290ii8sn^Pjg>r_*@j&h_P?@of%~!mf<W)@y&7Z&E7qYVe$9P^`O?y%YgN2V$LU|cP^31F^f$rQS2e?fEgIs(KKC|g$?G&vr)mdc|*CZ4i!Q~Mx@q1fY?by@FdrKDkkB4CX-n+1Q$S;G%=DwI0RKEa3c6D(-aTPobRLQJZgl5wrk&dZ>Av$>&e?bRS6G~CEWXznUG@7NHZ-)!4u%bZw78}X+#mgB|*)ajE>Kjyh-12H@8UY*v#p}AUbu+kjFu(`fMk-u1S|@1ILcXpA*Dm)3}gE0Z=Fu$5q3d9MbLO+eT?e!l)!4wA`^RJcFPDBrzc6fc%p}=G_$ua^1dU^^p$0T1nifJWMN3><cu;bVM7>@VN_)*G*Y?4-Vy2r}EdGoM%HMuMn#%PkHx2Y8ho;-eIfL&=4{k!oiW9dU()q#TMDWT`E*%NhDQmoWH=Gl=d|j84fQOIfeJC4+1aLF9{(qNHV1GW3761@k{MXAudsQ|E;C)><?BT|FMyEYQnHmTI^_)Ny>$utezZlpU|j*;3*&;CB7(-Xb>yq&g}uRapB6^8$4BW9%&05CY?Fy&^SuKya5K=tS+{%h~yyo1`&QEh7xE}d3oN}!VX@u2-Lv^M7!$}r*gtcN3pE5AUzs%<$QR7;)+c+G#plqPj_}8-Xd{pY(0)iGn;jF(a--Jbf?+>vg|Lk$ZWNCW-8>I^u$SD^obIH3Z*K5O#HhuO%Cr3KZITdq0J`@6lVcELe$8)N|*8}(@zjc2Lg^l#oK>i50-!F)qy*ffh&(}_qKQS8=>fL$#%2gqRXTZ$|1zqOx&#?&S3|+EyJ&vdYU`256mL1t-Rt4$zh*7J&L)S8{V-ZLFfJ^c3YB;v~vJqu0dp_OA^w2Qg$@Px^}~wG{p^11n`O`$E%9xU`Mt%8!r`+<xGkSgV3E3MPdZpLDE+Zmrhm|0w8T-h7R-!>(d@YhE4U(#j_@I<4HaoE6LdJsceB*YGcq6zlP(V8V2CHi^u&?S8HOxBN@_dLJG%bLNI>_ofe9uW8-~3xKGHGCQ{vh=GA`)4bO2vI}^4J>&=+?KdqRVb1yl{OX2={j&-xj!f(LJHiRAHWpcu%z;j5Yw5mPORk3lQ`BD>F*TKu-))j$Fxw$M*mh>%=8x?Le=XcOQ5bfvBh&P#AxcTf{%3uf+TRubt66_A;OOJU1u*TRv#e4c#4(rztJ;Gq&|6|v#@Q?J$FD~*wBGPdrKNI2x#I}3ag-2rd+ak__fFVjh@yla!HaLy`no_?yj%V}n!u5_cc|g)?V(SRnE{#O0RiV5=xu5!jF=BDvEH0{|Y>IemD4Cswk!oVsHiUWz%Wi~0`8oK%#PpiJ6)q@qZpt==la{S}Rl%Z?PQ|Jt0`R<J$gNXdXikLiz0`h%0+wQO7YbL^PV|B{mCu-%QIf=7Y|@>hkD;U}MT>>ptw?FFSpUOVQDhU@&I6qR?Ed*}tyKG87!G5*ths&G;biL5`8?!?&>9*<##{*GFWv)KETA`M3aN<mBN63&gbipa1B4I6QobJ!)!MoqVT2NGe7E&MR!mIQb&Ny_rGS+p{wv<kBz}f2dVr%U;vr++Z}|fIpkkc=;aBl9=r~pgaab{elG-l409o))AK*_+!$PKs6i9Dy3*53~XCRNXuKpRo5OV|G6*)9tLPqTZ*&@vDPSUBf6jiACh7(+i^ZSW1BR5fti!yOS9pO}#_s|?$Z_V=C97|v&(%fuT_MV17@*I`pWq(&dYIk9xxDSAVRP#PE(eI>>o?z=RzWgi!_h=rCd(+<co6T$&Hc(^+%Z2gE{OR$P@QG&<4`$+twmI7lkvb20FyDJ5xKRFA>9aq*Sy0A$=w{(Z2t4h$9;oDmk~<Ae%AKnLE|KHsI<(9funIQmXjH4)*nFwDqWW=D!{N!H@_SXM$tiM?z>s%f<nm`gg!19~uif20!ptKFW=D@90%7>2waPUK;p9jDcYDqZra{nCEtu3`)z$ByS6ZTo#spHrB&bPZ5)=Y1-@)rylc1==(4y%)PJ*H$f~9HqQlb0^9cLB-+zEd084!4Ivc{%DD0_tMREF9ck(Xa~A{WqNr+zFU{}@oI0tHN?LHKd89~39Wkh>qc<w$2l0Q!6QgP`4_L>^XCNRlfrT9RM^aWzK517v&$SLiR5s?J0a-m)yvIvi5e1c2n2jSzxq-Rm*{(A7U;KyTQ*RA(!!Ug2n{wLv#0)a{C3G1cbj>tuFsT6pS0FBWn%y9zm~6L(Xl<r`h5<;ssHx&3q=yG@PR@F0-D#D%m;b3eh1z@r6#L2UsH3R0Wy;~QK8o*q=dxabP7j3BF(LOQirR&s<nMeIbFlTZA8E0!w{qM@fFHyz@px)`CIJXsexZUU#Rm%=3p-y^W|8P?G+sh3(uidzxTmoDg!_hK?-oqA3r6m#z9K-7zX+-II-Jy~;7ALlu^{_C`Ii^|aBM!et(@ss4y*(gB*x#{eoLh8Jl<I}A;I8zkj=sR-AdG_K6+(O3j&QuJ{Ol!7$PMoNOiBwBAQk%sOlop>o7ED6c1EAfR+`<(Oq;-I(S%<=@bz$juM29SMWHBn5RG-VovNBzpW@-_XknN{LrmBv9)7R$vM(89{-!{05^@lQ+AhnkqSRko(Wf<XNRm|lQRoRlvv}dH@P^kRI+t2}dDmC30E89f)Z$ASzy3pa;7!c$91W}Z>jeXEjJI%eg!3F6PO^C%1*#ZDv{7Ew#66g4NTcyH>XwrXRj?6NY)!5Jr-NiW8f3ARaA8A*2fx)yeZA2M{|BO6a$q+bkx{(x|_>f$JM3|xdjlOMrohC;wdN*c4!SMsDfd^tpPSQ=0nH|SH6CM}gobYKh>LY|6|E*48S}PEcX7Ek6xOUN7?wB+>P6v01rg~uv-}7eYe8wHs>PM>4aOs8W5Mgs@{yjTwrvdO@89)^>KmL!Q_)H4-LqslsOrG7h>(Fr)NA0^(X;JI>jCPvL&j+g$W^uG`zfo!ZgCrmx0bnom`+4cS<T`b_$cK9Y%aY{Bx}{sK?uB_NZ_K1T5K7$(CaD{kz&54P7i>k4OPAhH>j@dgX4S^;6e@As%|@67B1%YuP0v>IRq8TcTp6o$6)i(_66WC(x%w@QTi`|*svpn|IZl%nk0W@?MBxCK*3E@t!eSWIoaMY*>R?PtN7LB4=jMmRmB(FStfP#|!AOrocPng%#=Ij2aIdn5Y0OR9S{Zl7ocXzm^idpM`(Wvm^K6o;V*h)76L-Phmu=1of{p}J7sRoZrSg43h~%}tt1%K+Uh>CxMy%clYU^@nj(fI-wB)L(>ouqs(t()bWlytnFSS#ym79~L^E@WW?&FA9R!%=z6CotZnkE@cM^?7MN$!sdE=t<C0WhA0JF)NGJ5Dj_yAihGl0`)YmfU<0mk|<@knral@03NflEj7I^d$=9Gd#{$SDYgJ>FGH5)v`C0xRk-t)r+y(s@doN8RZ0X-*>t(ua<XO@L0t6R7E68<=)2g$SAFyGgpq@8@cKl@hBrek5{tyZ^BB$kO~8@%NAqSDJ1cFoYY3<pnKHYF5p&h*<^!a$)v)XKy+mSpmf<B2N56s0=3Cs0@4Za3cdZ4+|W8cCtVx|%QCcvxnPwrplY%;z$la4m7p^oUfMXE&xizai7r-dLgP!n#WJ4r6zjcET_%SOo5qNkDu$c<p@B)*15Z^3(TEzHsjHeVa+P8{KO3wY&)b~3Ajt}Kgc<WOvbId?llpc<4unL3;SKZpUons7#`{uuNVTni#SUD<gQz_H@=Dl;R#qykfQ5`^`OFElcInX;W~Z!GOnFNVmaF#{ssIpb<@TCAT+uEm&~!}X#vC#HSRDE_7u6E+Aw&r2$*sl|0T?nJ)U%WN3@azR5JHbN4weHEm0}HwE46aayAF%19t)*n0jRXak!seJb?=G(5oyeWla&E<4H=?*2aJ1{z(On+)8p2L^Kf*bP?Kt)UQhw0UYs+@VUX~xk?(>>POE}fM9z-obs7NVf+Mfjo_rSN7D4yQGOn6=%(Te5uM0_eo0DvhA%Ms$DGTA`micp`!$j+``#tO<MqKyF(6PKg-6f#VLlu;i=Vju4ISdofz^X1r9;+@=dt_P16#`$0_EAdO9W;nQ8iD#JO<8IlkYT}DY#XPYpK8=#S0R7mqs;t|d6K^{iB6a)q)9py;S9~J6(4R!A;eQT>Xk7LUD^ZUDlF8AHvr0@Jh%ZE|IxH=fTMt>VFJG!tn#@&2@6nd_*MtHmTc#*n6K0`XxL!Q7+Op3!N<Z2*RT|pOb2u3^I-}9bOgk8v)nltc)t$`L2)_5z^W!ZRp>-w&A&rqQd5|nym#;#HaMb*y`0QN+)Yuo$+e9%YfFG)+19~CqZmSt)9DHk&*9dAD4Wbr!p~Hvum4tFjqQxal;XF!4lt5_ByDkCSCB@<ZZC@Vt<u#QXmK-xng;Q%G(}j$v83d5);Qc+$XtU8Q8r=_ipfQ~yc%@gqwMT+CE(Z#q*WYC5XGpO-xf<CbW0bBSc0X62Xq{AGHV(+ylu-$3$0`0);vWZQv9HY`>exx6h&U|4WTV6lysUBa3v*TF5+_<#K@iP!)zAXVWLr*J^~ug95Iwj+zmSvK&dt?>{sCN)JAkOeiA`w-I}Ak;S@-;>fW!=bxoNnMz5kQCITPBa_nZ8+~16OPYR1n&N9;g3bK<|eL^!<Pe!i^mkr`##L{jxVr(Bo4YyDI=V=`PFx=?5s{=MnY5@vj7!o-Uk(&dMjh>vw!0@IqAOdzH*dzMCXthW1Ljkv!dJKwxuuR9Fg2c#@EoG82Q<IXLWTv62s#AdC1OX8N4FN4<h)2hEWDsgJm0p`o>e6;?)>b_<oK2o#mYVQ+EcHC{E<c8$xUrfn87aN`pNk~ut^Kcj-OG8^^Ix`k)7nQtYC`wPG+HuZDneO56mP6-Q}Ot)dh&hck+d^9Yq#f?+|zWXWb|jXOa3y7(%13*Z5b-Htp2z1rdC(m`;Q{jT|K#yJ7xKCw&{%9jt*@PWb?L-W-@ht&Q7@$F-7^wZ7Jp~!peyf$0vKXo1zj!9}jm=5y(X{DTz@n+4zb!`o2nA_hb&aNr`)Q#oMe~NlDE#tycK>Xj$Q64q`O7(RdmfE5gpTK6h@Gl8-?DJd<1W@@U%o$cTGSmh{)<Kmj67!pnz!xaWk?s*jK9vW}4&gRxY5Lg^-tx8*<ObX8p(3ORHqbZYg~lDc9xou+A=D*ugC*yAh68zUK?&>x6nED(%yOG&<dZMm0jJtz=k81}JVSnX^+?CL&4A5TSL6!uHgGz^8xbDB-`uFWp%JQ^e-q4N|dTqkqlk(RQKIH;*e6OX6!pnbg6lMt!KXlWslCnP$lQ>;*7ZYo~%TF<jiMCvjWMbV}Bu5u<!5mh;iD%8;db<~ulF8i0&WY&XK-Tj!`hti=Dt1MQlRk_AF3t~DwGt0a^y_F1izO<aXzPi>uf0b%lmq)#0jr6_uiz&!a+?)pq$ui4|E0^ehJbqGilQUQ8u6P3&hCytDSZ9L9%qS+FnqZ2go%|7JpG;fFwSwbyn@xo<5XKq73A45sECpCfOGjStbXGI=e2187=E{@_ASeKx{Pg`%lSPM5>aAul+a8iABC!H(|5P1<r!EH#Lf+f0bpBPOrpJwO2DpeIJa`rx0t^T^AfVzZKItcA_H&H%Bb(q4g$kerWB^@uIuB)>{MEXlAKQ2PWk&U<ZlKLai-+?$CDV_xJ5DKkhwUH;8yJK>AFIma_rLsUanY|?MP7&QG6lS$H2tHrl>d}LjJ|d9*;*@9FYKOpGUe%|PYJh5XtsMsHAfNwMCz59{Xv6GLlvsy*0gooZevy|31(@g0_1hp83Vvf5PvKjpD_naBT%r8Z30G|eh%miN+42;D)YdQa-x*Nu#g}?s8bj*(i0*j7{>cW%#hVYfKnG#M*JYD1y@ydK}`cR5Ql`sLnC@^3)vX7e?UtMok2yaFS<8S%3`LFK%sGPm|ReyNwLDx94eFjM@-U$2@6-z;?YD!M2YD`cn6B71`B)CGfLf)0&h;9Cac%Ra(^N&nv>MiIeJ1F+Z8j0HT<wfn@I<9Djd$Xd~q0P9Y!)*l>247Wps^(%E+C(GF32hMOA{6g7amhhtKP~tm8RpE*r$G!;E{3;RxTB!P_<;)^D#XK@Er@34~n$oFO+fJ|%o#L5JH~EGZJy(CAIGQ8hHHsWC!FdUB!@t)_;Ll*f;esm!p!1BB`)kItxM_{lXwPz1v;03aTahy&t)I2;gT5RDT*lmUknnw$%lhe{!d3dkS`NkEuEpg;gXAdoNs5_*^ne<$F*r{Pj@Y~kucrqR3tdh&H4Bn%WVza2$m<OAL>&co)m(PC@Zmq&b#)qwK{!!7inD3O3^s(OZ$IY>rd=TA4Y-N!8MziAF;V}25MP+*$hPb5O{HoPYuN~Xy)bqaZfAD*zWr(1Lwq~xDb5$9>(I}S9!sT$~;qSu3ju^<{W&mQw7O7q{eq{In|y>^I)1R)%@V&$BA^n<s-14TA&RXBN|5=m|Zu6<Wte#Sn+5_34egVaIy8rY3By^-5ei(6K8z;4ZbBx{MK?y@<WI~#u~=^am{o_T}9u(K1OXhFIvUx_oG#SRnnLHfSYX4Sjdo{wg6LbyHt$(X9=rt>S&EIl}Kv^#zOIjkC0GZzxU>RBdzJhp%#V?cpGxe}cCKx<#Qn*N0B>!pn|;Vq@F<Ku5R7wyrCdJp;ji3)+W5ixbRodM#L&#1$<R@Ch}fhF6vV=ZasQyhT!`^AuuQ9V=5Z&V1YkkoJ^Dx?V|$T{P6zyl6Ux*lKXKSGtv@aP!X5B$ePotE_(79(F4E^`Vf4&*Ia)I27-r858|e4in-+4rA_b6RgHhMh*IB*yJk98Al%QS5Ii(Pw*;W!Q38hqD4lJyp1IfTU|&OJ%sWtdah2OKJj-xa|@^Qrr_+Q{t&VS%PO+HX+~#dJT}7%p6$!YVrwv3w!X)#YT+|8BqM^x~#fM{6rOk8vJht%CO(-jNQ{N!MyO)s4Bwsot#$L%>W3(8lKxK4M;dYwAoOE!Qp_u^`pFxlSD+>0A#GB-IO3WLd|)UO6^p@I444zuI!c!<RJ-w^r7<=$n~n=Nq7w0C(_ylDS+P7_NYyWfIq2;+oVnT>2zIZd7yRwKyo<o#vO-@rFu)shhh(`?gx=Q$O;{4b-n|3@Z|V8pe!%o{d7BsZhoZWn}j5LL4jYBx!>R?nOzFrX&%_3FufC37Om}O>@fINfe(P?wEt=WHOq3I-qyfXJa)5V<e<#XoJ#x37@U&{X<MUx)<|f*sdqa+Hi5bpG{G9fPMz^hUMEl30aAB}2@VRtIV!EgsZG%wEF1osf<UMh`d>c#SI9_|prJ*DwlH`eZHT#@XdH%POZ>?WiINa74JN(Sb}Huvv4v_Z92Q~c|F>(+NbdRb76Z-A`UeeDG-uBI<DnHWQWXRdAr>B1aw^GtXSskUHFDSlYnah$&qXc1Xq+&|0zv6xO}UulT(kebaRI@zIDP~EDM*U5X%Z&1gp0P-dw0zUe55+0oUoECa;r7|m-9Q?qMK-xllc{3I;4edJ)lH>5LN7O-N`jDGOdb0)X3=@`Px*i@&D2#1+V+lXDSoyKb3>9`T>wv>ZW&xM*j@Rkr9@PSMyfrB0?tEIu>Tuayj4kqyNRly$N%7SnLibjW&=>*V`4jN?<S8PdSN$mbm}>E61qJRR_dh=_N&wT=Qj-FM!G_pgy{*7{++ghCZs{#kB<9E&sJk0z@vOV%5H|o6-<|MTBJC>lHm7u(Y9dNJw#*J)OzZ@u;z)bt$0?6L~a8L33@F@Z)|X^5jDA#?CukbzYBxO_$?^IRpU(m1OM(@WFPiVq`W%T)-wmjzvrWTNMbE;jK+uY4<Tpr7GMNAS0wdK03d&QCk>@3+oW0Yu+es1378fH}rQMjNm+n6#GMkO6D=CLS}RKnC0b;E(YK<20=+a9QUpEB7FOa>kCrh0jMk21-?gmreYdSD_KPV{osF`=_Tx#6QdAsYdjbk?ZqIKkLK^=6J=3?3E+9oZ@Lv9BljTPr!z+m%3=Lx+_2UVsTGn0yP?-#7mr+yQ6n~T!bO&W&61%sL^pmp_7CQvKu^^X?~k8*b7(U6jEE<?ynuJjQ{3(Fc^2f8-K25c9R80X(B1hbAS}|$V5)I)$f;u*!S{)>$EIT<cx{E&nPZ`l2Sg1R1II~}W6AEw*A`%P>4zYMqY)=eBPI8y_055Mk<<Rcu;JzvX~+@($v|5Wb(Z%AbR|76Kw@tjXw3Q$aXS^2!=EjHX!;29M;)|!Xw!mGVqwDEk0BrqOyM2v3&1{{efz39i%dcqZjV#U3neTJa|J3iDw7n=<ADI!ZmvjWLnvj(iIgvI^G|nMhDniP+Nk1jd_nix?DzBmV#cn`Pu90QRd}?TH#!|Pf-0snwKOahZ?%8in>I6VZeK(o(TNM_JQZ2w`ls39Q(C?Q7fBlK4M08F_)b%mEUtV~eeo7D&80Q(Oef*&zlOt@>J)&tyBy5*LI83`CC6ce41@v+`mOlMhc7xo3{fwI?*L`=67$&SmD)C#Jm7<OrOMaH?-D01y6bem>0%aLD<og(Oo3>2V}|JaRJCn66K}D7&`oSktAYW<g@u!;DYbm8=9^m}wmnWlR07QHFf4($$qlVN#o|U>yW1*-IB{+Fa1or=8L9k!4H+4WMW20kQ~AR*KCz=pI|O#ej*Z6u2}K@2!R)rn(G@DLk#q?Li{qg9b$SFu3@RcJ|IpbDz~l*TG>ac?e8GSBXWD3r^(1w1LDmYZ+V?FxlpzP52RdX7$>T!0x$}#VF>t8`h~gtxmsbYyL4$nZ5mqyc+NfM`uFjK<5>f4zNc!U%N<ZSk*<?i4ZcK@sjlK6|roDjXSOY`OE^2GQ09c2Iq_kg+n7)X_O1_czP@^3uIzzEzt&tIltY9jj#4!&@)J-8clXdf2*HkW%__DoHPdcC$a%!<?r5IX91NPR6@C7{iwjr|Bv?1f!@dvkLew(3uJ<{e{Q)L*dxL)40oVKu;y)YW*9F4yWD{)|n;(>{X{vZT%o9mC<whu(w!UqWS#}p|R1zdQr)-!QhL{1kqv&Q8>cY`?uRL#46btSNiT_YZ|7p1~&PU<OIofP-c-G^KBRbh#w=<q3P*q;ujmlB4Q`V+F;pPvrw<?r**0X|F|#z?v{O85j>%gQd8yrZO~?NM5ND^v6k^XRg_DDGON*HKYIgzH2k?8<t)oKdb$duLmFl_<XjJci?#rTBwgv#=L;@O5u6MvWP}W7Q}WC%*@+1L!b*7akUR$$AlFx*Qq-5h*EHDntW;ua@jvn12XYp9Cj)V%%FCsG^#}Uoc>frgylheMnMElA?L?ivcI=5do{{K|w=73jL%QH@5MEG4qZ4%EK<J+QV^MS=DxQMi@%njn!EJhRzCZage&C5L0U#kQp+Zt&Z1&w+avO6$w4cwY_~s<>AQ~$^TI$%2-Cx9?E%&RF*RA`-s#yGPPDcs`^G1|E%vJ`pyUbXrPG$#&;tedG9@NH%^udxjgay#J|_Fm9?h-5|l3+t@}-5*hEIukLM?dd83*+|0%f6n|cDwrx19sqgHrR$Q>#LYdL`JJ_Vgo`Ul!a`D$=%ez*TJD7G98Sr8C{Zc`7XzsyN;@vEMJOAakUZ)x%?bJS6CKg{A9%4xLc!WfzbCyNw!u2|RE=#do3ljWeM`UACeWlmNSLAV(6Ewe96O3aOshJB_Jnb;5I4?hSYlAt&w4g*go=cc-g70O)KdWyoajbDE8T>$B)xxMuG{oqk&$y1E8GX8q7(1|8j(YxE)z?}fHeTGP_>S`Kb3O$b3A{IG<qINg|6QWsZb{oVIa*ujvYJ*W?Z-U1e0P@)_TBd3P<A;g|A*>Y~e-qZ40&=hq2rHgPrqz~MAOm-(`i9W%z*(Oe8(#|a!!>g2=Yc4|gc+s>p#^WX@sno={2F&L6u0MZp~#7d?<NoKyU+pxCBw_^AcMo85$x$wP<hooH4}coR+w1A&o~5miyN{(Jyse4Zm{Awd5;&^zAAAe<?9&!ZB<WkO*`#3704Q;R2ULExCy}s)Tf{EClz-ngvzdY!ffV(Q?O_eXpmVHTQa43dD-X++p};xAWeHsFSo@P*b(5UsT-^d#$UaX7`K>*Pn_@ds55kv*-1~P;ug*TiYQezcdC9uZhh~&&|#TVL)PF2&r|?S536Rginu?P$sjkwv(X`x>(e2r+fcYjCJ%T=&>o?jPjgvKs!*m_ip~r!wR6l`igw7aZO<*OEkncG>9vq30+?x~AaIFf>5&Qq@;RZW$5j#%h|C1em4|J<xRO6ctya&}Bz&yqe#zUkS7LQ?zX1QQEglR{4oW1Kbav*)D5k&-c+rQSF@pZ!JZvx4=p&Bs;j9yV+OopDpee>BFCL@|f<2GT0n$W&R!XftOEGuON`VvcTAG$sEF>My7I(o4TT@H&l)5(mFt2Ek#<rLC)F|7ULs#VFr~ULj1u6iPH>Q6uw~x*mTfs<pjHcdqV6Sr!7jA@o&^!huRtGCI!}0Ob%~wR4SuwKIw|OH<ed=oKtk#^DFxtUej^?=YcqTR4w2;po%d|Yuw$<EKpVPnzhl^@et@WayoxC)sB0Nx%A(=9T{XlCDTa;3(rpfpG)iW;2rX{vnhXMm+mMXeKA7sYlg^rim1pwZi1$3b20QdsZ>#ntq8bRFLtx5*%7fvqRpwr>AcMTKneqh_5qidwf#osB$EIY9-7Z&{i>(-9dH`wyLK=1uI1oWBkSbB?oKk$lG&{RI96iBK+8`miM1fx%7QND;TrAl&6F)vMA3uxg4J3L(e9o{DjaVrICo#&C8Wet^HKJ6nXCn(B_V!?k9wq&;2fe|Arf|9$)$ctZ>j2WL=VyUY%5cyEKm~h(~W|DO03ImuO+!tn8P1`<Rk)p%-1@uP^fe#Z++yI!6oY{_Zfscf_nnlF``?W)kIdC)r6Udljh`H(Jm6DoEiGN&5kad?(xi3jGJARZ=UY|#U3$n&~$(GY`NrHVqCQSs$T(``2;Xz_P!p7hM<xRjsgb+xCv#VLyhu#PcE;eUO&S_@^c#~U4BUBKSA>GvYTJw-Xt0fkz_@M~+O2J~43+PoF9m$TzmW>e@!q;H$v&?obK(-vz4+;sbG>oxQFbm{JbLgD&Y$REs1swW0(@6Yg5A_1inSP%AWVx3Hah=t#SqdkQS(qs5n4TF+2Vv|!XK-!Cgb`xuW)1I1Ng4WH1>x>NPlRoO?D-K)>H)EPS2vteGp%qlfrI|9W997-c~KDNles6<;F#tOAu1ZVv`f&3#K{<Tisg-JtY@j%GHGfr*~4S})S>9ssD+J^-icN`Oupqz>l-d#6vVF^jh{1Rd>cV%Q+Wx<lG0y*W&{;si<+*e3ri+G-U0N@wX0UPS?T^U{KfDV(|e`f-)6qNP-Flg92#Q{#y?dOl21QO!DgGyVgo1!8|(jE#~zcgq1w3X$bOp9VS->O(T(ly!FxOkO~M)*X$23SD}X(-DGVQ3BW2#f+Ltgn&>tj$UdplyUTfGK*LoJwIB*9SiYM8NB0qgXlGD%ZD_b3pWbk)t^Pdw0=LfvSczI3&yC#nQUc40`ltIn2GuKc5V^L;E2QC0kR+a;l>PG(1rbNTU=50Z2GPV<Z2~Wh~4a8#<s*eOrgXxfZAV*fiAis@gYPPg(aU0tcE%V4(^-#5zgRLqk0w_%Zq+9EJpQ;D%=K&EANU1lZUA8$R;sq#B>~Bh*varU@!~0EW2Up3at7bsxZlI~#DH<+v>x6Q4j+!aIbGqAf-L2MIQ11vP|Ga1D<H$sk#-0{)=IW}Ia}vvF4i}9}RBm7daAHGf1Bhgl;k#P<wrs^;-(!?do}P59t!ShJAKno#^EKDVDU{SaZ1a33aB=L37_~(>oXHWxx%We|=os(-mPz!PRA$qhaV&s&+?GnZ`iOYvG!a#c6!iXt;^2DXm_G>8pX5sb+<dJ8z3FI{aZyw#*9k@25`)djFE5iVnucVn-+hD1=(jh}ZPrk{^OH>WtAOH%+?E(1QRuzyce#zL`8xmbLwrEBHIwi|%E@c9c^f>ysh5$4AW=oIUMP)%M|hw$<f15LgFU0S?=*#;M>Dal7pw@s$&Cv;gd-IQe6pxG1BgJfzzUx1mqAQ3Ha%?EXz5{XM-kw5bbA4Uk+LKh5hEzj92s6%-(t*b0L4V;bRBO|q&jI<(zGcllaINL@odt=Kr<oH^SWw0#LGV}-WnT!h*b#sc$mP4<0xVgALXhNFWM_?+eMB@)iG%iII8mQU)fN;T?_0G8t5)5RS_hq>4skh2XKqB0dXX=^AMX8tr;|rlR*tc);C0JomxfiD@hY9_}gs1Rtb6TGT&A{b&4=}vN%5NhS~e-ZFB>7J6D63>t7I_)M)7AYi%;Ob11CP60}3g1p~mDfE<c$fUiW|Nn#?KP4wvjQm#wQ^kzNZI6R8`pE|Te+ds}Y@FS>a=99oKCtGEr)MS?nfuPY%4~br)Vxc2euz~P_&QnLb3;>RVH2ZcrhtiFlo=LS4D{mCJr5)I0yaoumu!zq3REO9#Rpbtn8rt8K9DPQ>Ka;s+U#eDf1o2S$64S(wepuog2-C$_1X2x&Z@$ER<H5WSx=y*PNSPC6&X4cVqc}Zb`C`7sf^)~bh#yj{<vB=<Pr)5Ugi-`!mApwV-#3wRBWYvtD$!7fXA0729GG4%sgRqQ56$}rI`wIZp1)*%A4_83yazgprK4)=&j5|RKPT<E=+|D$$NVUr)dKq`Ub3D3oSjp#ZF0>=THJ2h&1)dqEJDr5fhJ>o?+wdzX+IsjZaPqcZqh3Cr*Z}Pt%1*qdyi5Vt3xQa-66SIP2@^PTHl4pkxc_FxAtF@zq*=tr<!;GCCb=W+f6s?maF+~enVtMf}g&&6G4=-L^odrGJE`_uw1m00j84?=$T~{p%;jp7hmHL=T>%lG)%f3jtClZXmBy%3IH{1Z-;lbq<fjqn&Bw^yf8@QZcH{qAhV$xGQx3f*JDHms(F<LK9*Vr;6^~FtPKsp`SVk(q0I-6_#|VtiuLS<@)MCwDEGXD8L%sY4`X+bVr-l*koQpJA}j<CQbb+`pLxy5PAA=A*YAZ!%~uEFN}k$F+&w_Gu1nlb1C4s|EE!aU(o0Y!8)1VICMCE&rVUq*H|S({M#5i`MNd{Th6FTnr_xOC^^+I!%Z}mB4jqvV5-Ie`rK_EgEcI!vkh~JebL@%a?n0HpU@TNie6?D+C9^>BXljD4BR^(d9Fi);dy6QLMW-~)Y-_?p#cuBJ_8XNLbtN)TM<FN^ubwBBKtiu}VU^J)Bn8J%AVwD1=Pc_bu8ezRH548Vjl;@N^!8s}_as2u-q<S%90$EVyG$f62QpBlD~wEexU9uLh2UMnTN5{XYl61-69Gl=c?8<>@~?}LBVhJ?LIE`kJ6|={S)-vgwG^gMQAD#Ul<Fp!+&dqqIey?R85rRwj|KyovF1xo&fB4<O&oHUplNvO3S9F``Hue0yg|b6whq>R#f>AddHAI9l}B@^QaLb+e6k2K<?h!xUZl8|-vN7>)w<6<Wf5Rn{K#2qvWiDHc6v4H=S4u+XKeD)>@{RvY=@2E%If1K?Op*EX>wvFK`?rqccJB3$>XyyEw)5sG^4UhhA+E8l8(U6@n=LJ4s3Om`Q&ZSnu`RS*_=@l9f5w_-3#x0ueRGaai1M_+K7(e|Avl6bf%Hk$JL`{M5lU@t#X~Bv$`U1icY=xm*`bZO#<9OpFit*Utou~{LPp}6&+7XiD<Fs;ev`b6n7N10t^n9f7???rOl6D)kf2RO+GvmZdcg+1<@&n*e{w>nLFvPIQKI8r$Q<(sK3i^7g(tpGH_lur0O6kLKj|!h;f!nyg4QjR66|UEkdTP%^|vA(4>)gM8~ocUh)EMdjU-JM;lkBJNkoLd;~EP11qGeJPDq2wy1JY@7ubXq{CxwewhY6s*5(--kmZg{^>*Na178f&-5^$#X~~n>q5PYN#X)T?2ojNvcO8i?Y3>88;y9cC>z~h=S<tLYW}{NQ_03>%rhDD4nN{hR@JGqwjAf>Ww1}1)@rPy#nE&$dFUBP8HRCg?`coPdDW-imc%i)TK>`O(!b^l4m?W@=&{I!L4p+?!h(eveUqlp2BikfHwFk5x1{02bhmod@BbwnJwv2#>cUxgyJuYO#CBY7wTtpzzw%6Dn>UGy5D+@GHKPHA0^7U~HWz6HbS2^j^Ri2K;!&h^J=6LIPrE0~%3w%ag>PTa6lU+xW90kaJ$+?I+xSLTZ&gaV1}Xa!@bO1EazUM+T@OWa=?qzng5$TNK0NzuZ~kxmf}T$l6$s{$LO;e?QR{>I>K<b@DhZcdWzfV*WN~AU6$DM-iBwxwh4tHMQv9yhpgb{nR~e(wRxF%BSy3#iwEP}vPx&oD>QSC=!Z^Q$IaQft%V%~HCRN42-$Xr!DGq$u$cp1@Prhv&k!C%g?s~f&B@ow*o+v&pCAND|+usv8$7$;O$4G7;Sqvci8W381!$oH41T3KUxA^!6SYpNk_ZAZz&w)uaTU1dyBKr^T3>%?2iLTg*I@o3?p1x!q*O8>w?y+^Nj>>_N|MS2rvh+>S!tHR@yz&+E>@h;D^jZNcvL%@FA!c|WKyo~#Pm;GsAA~!7XOH}y^(*pGCc{m23X+ltK53cm_B#vPpqxNyHO<R%25C3T6BHNcUNTkJsMaBlX|YwEV=>}#oQ0xDOPI_6#^M4b(C4*ss*XU$o&g1}>J_$91?$y5{+K4M-;7shaN4<s96rfI!K51id^~H^P1^_<wU2D2`ZvFLysM`K)993PEplPQVZ@kl7fnO+EglRrSBg0!&p1pLKgGC@tTRD7?#6o=lFoHkY@z@U|5x^OY#JIi;v?+ln8wu=iRBP+(${G%nXf~fIV8-e3Xoi(`Nj*<nJLhTXJ?*H0R5=<Mn_PwSpo{x$kX~BCHK;99__IyMF+l1)Tm!Yjo~@;iKNS^fsH<jw-KmfXq{ISp$)1=8Yc<$c$e1T8h}q)M4q0s?7fj%-$<MzE|s^&8IEoSB^Ly8LFR>_^NneRwtXW+P_%Enu-HsA#y5@;)ats!nO@(>Py0p|b1$WQhbW@A3>6KhF#hWc9EmFNebChF2H1e(=*!<Yv;vNdY9l-*6;Rc$F{_>*9HeO~8h73IR|BQw!~j9x@vU{1io7x_QnzKf16zRG)!D>Sl&$8DgvX=KG=n`cHjP2BDuE#|YmwEawq0w|HA_X!p#~!AB&0U8E4tVlvV&Ao#>bz)iP%seBF)xVNhsYj;#3B-Y{~M3#*hZagCKpukhe|7m8LIB@Ty5<V_eXd4hSNx(VuofFg*&7jDMX~rcXy`Y+)s^$Mk59p2`Xnq*YG5Lf}Wzq;A;PO)(GroRyJ^MEwtt=}|+LH$AHDqG$?XvFq9ZfO9Q~rb8*$IY}4n%ftol>_VOq)NTWg#jA{~gsX3>7@t5qIKv6t*!Vi52jsj4i|B_qwIKG>#V^c`_Qhuvt6G9P3GbZhPDZj4Zs+Q1CVjw;t5I!`zXahc7SJ=P?dP;A+<3LN=yxoI^j=i8Tv;w9@N7{uMo|jPv<}0cMG^-M#*3T7&i-{J{v`_f{#m~kJ;^n@B-3j4Dn`P1bRxSDE#7KbZ$|ww=P7Hn&V_@r4#qckf0dq0%7JT+?7%ttoqHahbZ~t#FROOJeJT6`@8<e9?{sS5<)nY=oqUf|wW!pKb|8g`EFrmgT8j;L4~|cmbXe_cZ%D5e_G*StlE!@yfWcz8hcg`OCNM`Q19rLz#?A*JpC&tIDw%9yd~88YYPXqs4>ubTjGTz9<i;LPK80|YEkPQv&5Gl3#An1c%nB6aGES_`A{3i7q+!-OD?aR73~f~ZOs&v~((JDtMGss={&FXQfZ66Iq#*&@ZWll;*ot*Q`D5&ip(U%b)X_;cu~2}Jm@(!CDFgt{v=}q~u25yT0rc`-qc7Qv16id7mAfJbjrab^bgRj_vq%gm{U@nLDa`H?-@<1#9cwVo7D1nqjW*XIPoD)+uc@GLeoqYVvyY?V<CikPkcIc7zzRMu(=7V~imDOhO&NERxumywXvzYHch7->OYW7@6h|nZS?;GRTi+6c;+0%mYx?DiP8*2y9|5w&DJESx@Mcr9J7WpKpQWsXWJ_^N@f6_k)+TFue}qd@r0*Ti#Iyssti9RcDq*e}2MIfAayx@Huu1Gf^)6A^*gC_wU?*%kx`H^#O9Uf6xFFQ-GRHn(F2Ww?m|Z0K`vSK_w(x_u6ePUDa}_gf+nc|7-KarWj@jFyEdh0)EFA;Z;V!XOgg(Wh`tyb$kFd-mY60Y<7{fn+H{qxrg#`OxO}*kHQt8c$>dPjKX?X$CgKh@7Kt2Uk_n6k_*fCSLGWhNYU{%opE4$lzC9c1jMkYTb>sOlm>d;S7z%$m~g$LAhEje>y+HHZPk9fzmEjN<V1j>6Do0XQL4dJV%*yt+QLGKO~$U#T)KSF6V;uokzF4|(lN|$8htCT*fM5%`2XO-I+Cx}K*l`j(*7=W~yPeAI=j|3twcUqVBA)Ngn>CITuUOIE}Bofg8!-@GOAuOnyg&M6|5Z2?WOX9uZ;=TWEtgp2Qu7>G{Ma>W<VS4rgv`Ml+qY`^u_&)Akn5!8KNj0rDV`0M6lPDH311a9XMDcD#^Z7*d>a|GGmUtu6wyhaE`t1EVU_MM0^ocFhtJi=<+5oM<(<*Z&zd))Ra@1y`u_gohs<?(rC0^nI-&_|jBPRG6^~rCM<>UqJN893#+QJJ<qS7)ovr~td;8mfugC9UZgWTZf<8VdsAR4-ZOGCM<Z3X0=$0BY+Z|v&Drbmy@6@QBMZsLJ;p@{~u%WAJEOag4wT#14Svdo5idjaT~_g|i#sQ(70rJRtJ_2nsKId(aA1bY9talQx|vI^pvIHwM{+&SPFRzmjYMzFY-jCvZgIS~~9G{LCajPSKT^(r)7*M8LQQ85=aDGo4H{pfm1keKWjgqpOF_S27@M)3sen#CYW6b2}o@GkD-(H6kS^V<E^(fkQPa@(YBMbGNHuW?og>(zq*0?@)|OYLXrEN1pk5Tn^p^V|R#;cdrTqZIM~f+9&g-e5e$WrbQX?{w`<&%Hh0hQOo7KJ4?fzgHS`5Ir_t>?J`dUQ)>rFF~p>@teK7c_0|=_kl5^6oEjiAT(_OSY+PR#)(&Wl4V&W6cB7WWenkqE`{YlQ+my1%71bvmy~k5)}kwr!y2J>LC1O}37Lln+Fu)9EIZ9PDA)X_uGMjwhq?`G9I3+5q=i}|W5tDr!REh%=>cc(z7<J@fzc!{$mo|CSrOta^z}U~J|ABZovl%e75s3{H*3pLG6S!M3$IALzYKuHjF{y%CA^XYDY#4l$#FS$2S<U^P|z{ENa~;BqCV_}P?*dapREZ#2`Cla{?+JSOdJ6|YCgN-J{eMr!PO-vIF?A8FuFDOm?AbbN$Gd~@p^`!R&tQa1$HhIP4yH&yd(k8nbir0D5UETz;2n1nmDWjdK+A%Vk=Pm6Lx`c3vqrF%44xW*#$j$=kx_o3eS?Ye;sW=!3GZB>pwNPxB9XFOyaho7lb9#PAjO3Zq1IGH`Hx#M)9|jMiL`vG+eU_F@zt2o!PKOx&JXRqw|t{pu^-Z_@ObRyR!tX;gdSjiavLWoNx={?{X(a_4gjPXSC=E8dOvRU-g^2aFQrl`G4rA15;V_D6R&8#{Ks0>nMYtiEYnnLzo|Q1Ll4!K5##asP&MRZfL+V!X~U(_&*8E?E;W$6`|mV@cyGQG#=TWhc@>OW<ChvHWZx#x7AtN;0>61g=+|HBA(;taNgsG=2_~Gjcg`%H>9+muc&ZGAa04lS_JnqxC%K4-&ma@E5|b=HftJ9N0T>oO>9z3kR{AI%)Iy}CS|R+Af0k(P(Yh0^tmmJIP$~3k>U#CHW7rkD+=N}nADSu7$0?3bR!qJ@<%!7WHnOt?yyg?O$un+;4XqwF14YHV*O3Xk3F?mI<|a1y8dPSX=95Ep*&<8XJ66i!0`8Xgv6JQn2&EXqqLrVz>lo`X?;l{&J)v&6H%b;lF_$S2!vfdBkhn~$l87M0sIMde%X2v8h!`xTE3;RoiQ|Be~T|Wo$K$ErC@<4zQ1DDiT5iMxJ(_AU#=;!2ZsW&#Bf>>!<FP`{4T^mR@`)uN&|C1EX%~aF&}{5p41of%_429Z0?0~tn;tU#Ml31h9p3ckmk?K(wJ{6Q*O>1R4Lh>HLF_fvhvu5DQwH4wFTD|cr$_~s(JEiF|}y0f*vQ8NIzX>?qUrr<f?vyX6h@;TAS)RdnDZaxGWOE${jKHG8PG~GTh8b&pk!orGE~^V5_UR(8o`ZOo{f(-bMY~gMehBhoH!z(@e0?m?xva3jLCTa0-cF4Ca1K<xom+4QNqmsPu5=U^~t72p7*o)g(_-rQ}KJvs%63Y|eG=Cd|pMeOXYx>}3?83rTj)8<TCeS4wlDsJBJr?dDddXVVK6+Q8w`p7RSI>!{K|MSB-Fw$hgfjw-W;FD}LiiP#(q*C~lA{{cJljNMV&oq7ck^(>3v&m*!j>wd;_A(Z>`0`IDnq3x0Z2r@5u+;eB6jsMaZEuC*cp(E@h!(9%?7jg_oBBb*!oVF^Y^M?ax19akqof_tC5EHWTFaGO5A3TK>gr_1KJnNJwPa?Ia2CZvLZ|d#%x9uTth6@$=?2yK&=OsDgP>aCh1I+0zPsT9BnCJa!s9Lg0@FLP2gZkM_kLSj^^6CVcquO3WitvJyT-=&z&ywfs2xL8T4OpuYE681LvjYUHp`A|2Ie<1txG#OqnxqAbH4=%lpv^2GS?m4q1+ciz7C+ArMg{@HYxhB?#JUdpI|n(50<fXy*9k>t5%i_u!=&Oss&P3r@c%yij^?J6zvNg;$3ds5Ev9lTOO}+8axwa0i+6qfPz%l|5((df(?3Y|GXzDVg|7c>g%oIxmNtFmd+G?kDThS%Ne3xbAe+fzH~?~lsVPuZY@8UH^<YzlY_GV4X;GWnS(Ys=%}Q7SA7d5c>)C3+37zgOfi;zx-(&KUOO5GPpKe3A!OAXCaBc_CIA=U4N<-jA@9+wOa#*pT+MI}G*&{2C!f-84Vg}q|i>$#U|5Lwb+N^Jw3#E^AB9o0@!t3*Nf}|?bMt46ao?T3+&m6-O)o2r_Yi@!-X3?q5&F|-1=+Z3nra;|>KPab;CB0dkNw@gY+*nPGSS~;gij0?h55nhM$BIPaBSH;H2o_RaH+UPIN&F^2m76&dKJ}~B=(FQ#1H!7&Bmf0XC)y*@N2+N&qGqqCTh<%zpoB$P{ySA%6vGsyYEMTf`Ch;>n?Jj2EeiaYB!7GSD1-|Dn($M<rd>3o+($wlD)n!P7V)1+?MHJPGInl>1DX^PGEUh)Xc^k$YRfG_^^<}rnx`AUl=VxhzGDR&#b3mlL<Du9=QRaPZmYR_ExL<>JnE8wK9|X|`?%lS77P=*`p?X$ZaEm~=e1v-qQ9cdbF8;+!IK31b_iLeqj7dX4>nH2CIX~}Y?r7Rm*3<wKtHENjCg08A+`oL1U<Tw5hG|yag$s1tVI{oV1TlS9dscEIx7Ll42Tu(c`FiMS(#T+Z#7Yfp<F2{P-Vuxr-=ykd;ymG#Wdhrbui50O5VA<KB;*_h6}n>I#QAxp|4UZkYyHDRzr1Ic6-Y$rIbmjEi##H3}cKjVnVh6ya28MPg=Tj&HmP3?^7h#xhbrf3aa(q=!{#Oj(R`3)^E9;=8qOfuk8qJ*#ycErF7Iaq<xg=)RqeldnbvF`p%9QS!OAe#&XB8a6+0XUA7KW+vVHe7%;||O)X}W@4S6i@!)o@3UH#aNP9RwUOci*;bhERZ6%$K9@Lqn8`}(r!8Hrrd5XW`NWJF&QGaTksAf<8ei?0HhQT%r!!~~9l3_RCBmMdHYnQNv4U2uP!oo{m{IJ&AZA<LGw@nqyB-Sie#@SCgsMAX7()4ZY<voKauBG){`qx$l6*7~77(oh+eZ?$xUR1=sWvX0gM_oMJ*fb8!aX4an-^%EKJU7l0MWir~J7+zinu+q?svUzlK!^wI`Ai<*(+nL3sNC#jY{bJg`OfyEE~glm#KSk=5!%uS9CCNxQ0G=3Yn_gl;Su8^<^;Hie)#%z&FS@SMW69;=du}H*HW5XZVsozlzR!fc|`OX{*#i=v;jGC*IYl3uV1FgZGDrzO6qN9@?u@RIUTmRw{OX;Sugk>+h^hA>k{)c`{Ur%)!G{*y8e2JeDsa$-5DxnT#}R!g_<P2+Dju5T7Av^x`yaPiI~(Z4;lzc#UBIJQ^{LTl9}}--<PAp*G7m|i_4tr#<qjwXfK_*-+u!dUaf&9?om+SyklnL^hpd9gfd$ye$(srj4{pxMCwTmeaoD+MZZmc`MVakKr_!dt(JR8t0K^ricX8JLWpP*&xh_*0IL&E5gBE&3zzu{0mCB0pcRV&tZ=@YBuKCb7?g%GLPBXRm5%cwB4ZZ9u<(HLI$Z+Skyz_q-NL{a2L-W~z(7UpOo^eqs?GSGUZZbyd2g9pw!KS|^zDk#+Yb*21_p<T504UCmi~V{{@$#b^?e^#7m1yxk63(U6w;Pe6Rc{*dLIz5W&j;oq58=w0YEFQ`N||3ZoTKQR#I=8`#8xrzI{6kk@Bci`_^he0dpV-KsX>6lZpp}!B~nIC7K`P;7QdB(<GL#6^}zWL>OQM2nGlMfDixx0Dezsf!eE02S%y215?{UtJ<(iH_j-M0nl$zfr$Tiib*Bc=gcjKP-aX^kS##vo`HhSnw=z)1Woap)aqaS`J`^N+HsaHw>?QUBX;Z?YZEjc%!=S|V;&7s0;{2**B0f28n_I;w-NM8ob9u@B&(*hFZAM@`p*#@JYi8wJRG37gDVG|h<pdg<@X&Asn2o#2173xj<6%)Bp!`3hV}uM&7I%=3*L8FOx7~gA&6v7u&U6&)1Iuzz-Lagq?kTQXkqJO(}cZrGm_Od9|j8<=>HAOqQs>OBB0ldJ7o|x(bKR*)wLk!-memXypT^I0#}+Ejm6Zqz}009w==FWJyylXig;N976wiqx{X`Z+~=NwLTepmy#q{b1k?|4q7LC4l8vWAL%odqSyg?!+K*I-Q{alM_CY3$ZLc}V1z4oA$Z_97r4K%gxIPxHAhUTEA9|w?F0#Fz3r$|R?6%-U=Y;9N@U^=N7U>Xv_04OEcaqXay^t$oO;#WYpBTFDpG{Q;^~TO{s*xL<DF>$nF4B~|_V|X7E}CMx1{RaK)c$0RYf0h<wzOruY%uiEcVti%#N?d0ouhWS0!QzZb!Z0oEGyOazP*($;65r>u5fUD=n-|1t69D!{9(a+xrz!h1qPdtBrB=i*I6Zyzl1cTOki!hk#A)?(U?#?r=z$baH3b?0^lGh2$C8)W{)XSX8@-`z>$;7c+Kbspo&${@Rwwotp{AfU}WAatF(=SWS<vwi25|AY!?&!2`ooWRA-eHv2V~#5MiTkUo@{*?0(6mR^EMTY*_ll&8c!A+JnH@y@xnQ(_xDVMGM-s0z+RP5?I2UGvU;?aCM+N2ZyOsqck{#_(SVL4G|>8dZM#4-iv!nk^f8fj5fHSqd>_Vj9B3=h}G4u8||kn%;POw#wzAEbVAZ|4_5VJFt1C9;eEWS8?tvFrL0m!S*!gt1CVfnXir9e7D5tFcYTkKQGMheI>!|?6KEpI7mf`MZVh5=aIj4zI9w6tjajcgw4`;vv1GcdJF|#|`BVx|83fy%*kKSPgK|P}(8)hk`wq6i>yk7W{>j*ZjCNS<Ly^O`UQGDpSfWA&dsJ8ijWG;!jBpI7%%Z0aHT5&MA^%;GZ1-d~4s;O47Sc9?azs}GX!vVt3F%(72SJKj(u;ox8MWujU>{De%BhjY+DtW_0n}mLm0IYvodh6@^8QU~@pA#Yw4)%Wgmpmy&N%du4!2YT)6bl0sCP@_c-X`sc0muqz><9$yR;#co!`uAzQK$%lD!4qqg+4%4rX|l)ldwT0iHm=&L}PiH#D(Q^QY+R?5ukY`xeTtX{XXVt=(##SR`HB8YW8kKuJa60b1$WenlvBW19+jP?Nh{ZRH^V$Iy5_7s<Mc`Tw91ajlqtIwYL*N1PH5nJnhq4u}}ph!_;$1GzoJiVBqbAh@p$)UlVCp^QmjcamI!%_C)x99HGuCLW<xO<zKlj_<Q*1bH*P944^?(DD<pf_jKCtjAL}9{No%H2GO#RaP+KgzXNSY}5S=B<9b1c(5T7{Re577fBGLG6FB!8;CE7K7NR?1<-bf@=Oj<psiSA{s;@pJ1^S)gwtYbRcUk}=&>|R``4t#jGAYaJRxb;r5_e~2lhqHfMbC<=<Ha#@-~n$a%;?aRmLRjW1L*61Z+L^>8CeWG@`H0P)8o<IjyN*lp<}O343LUP0cB0Xl<Qy@wKpKR|vBxgwGbwmxgCXZ2R+p;kLGpRo;mduaux5kR>WP9>Ex-7Js7mpXwR~e~BPq?A;1k`sUsn9&4?xBe7^tL6;G(q_tatK6-Pcx7-%^4~nJ;Q#9;`1Yeb&hF@F|@84p<n#K+o@Khb$DyA<4N*Arx!ICkCCO|M|qM!c^1+=9ksKHlSdG{(&{+uOgw64plJ{%8Qi+0od0m0;yo)Mb6*Uz(u;|D#wQ_7}<;Q*hvH%<ZAx7MT+_4pvbNN5^?*G?o`=hzF-PoctX@~J{sqxDc8Tqn%9bW(tim7fSb0BEJQW5;+~+FS7%8`gM}nH!WvC?JA7KU0L6F!ue9)=ANcqZ*N!)O6<3UT0Gy(dw+>nn%cKY^0uwLR@^wT&%!F$G*n9IctA>{{Fr_bjdqDMJChXK;*E(F}RC~e5tkI0)trxtu-6MrJc{{C0bDQi&O|R%<((Ss~tOLlJS8fsI$M*gh_&?NB;ub?BwTmz>KA=()iReJ(~<J$1eVeVmu@SvG{b8+yZ#YN(5J=y+?l_{?kxP8Hn;upjm$b0)!J%q)J>8#$p0AL;<IowZkqdS}gsyVzRth4_yQQ(_>&I#KBDIsu-VNJ_`|2Noh#ARXRTw#Ieia8dq-_g=x%c>6q;U*R%I8mmJlV0?nul)g;xvSb+vAfP5Sz#9jwbRvTp_6($nurbW@krg<t17^hMmBOj_<Ey#16woPn+%T9uoe>bAJiWbFY*ISr;OW$x1Rak%;ILnYb4mM*3^wB!RYxb>@2biq`M3${v-?Fvrx@^!uE$_ld3>rpa!srYkE>$1a_+EN(>cSY}-M)2gt9q!vR>0*NUa|ZyUZYKNR$-XlKJnH`k+{gtK6Pv=DrZS?{@w<Sv;;IXz<UyXY9ONv(Nei-dO^d{lE`7VVcW16gYdbJraplEX<eZj7m{p0$I+dD63gJ!N5nf3!_j*1&%_{2xKbKCmh6o`WxHZ9SF!oBUmw)Vq=WPS@!gU$#U6gQhuBXK1?%6pPLXX;$|9Cpjq&=B>y8qSAO;`D)_hJI-PgJF+;gtldnqGvTnmyzq4=bA%t7P*{V8z*1J&UxJBiy?c1X`4WIyF}`31b#R@ZMnbA`WRh!GL05GD2sk^gSgF8e|7?f|zb(hLI4G+`VkFLr<>*PP*6nS)C$xO44<oNf!TML`s0SeXsrEty1Rzp&*zFy8?}c6S(`hZ%_^rBTEzV0{pILvQwJ8=gb7K{~+y+l|WwI-D^k=XwzowWk&uB=>9z?G?EjaU*Ccd#Y(5q;efhOT7$&i2XQ{*P*@I4K<VdW3y!tz0dsZk3wXC!WYcv`BY!RF<c;Q!}Prga2+ifV`?+rGxVO7lP`5$p{1kkB0Ddkj*I?m**blM%Q}nAF)+Y@G2P0%n4H-{NQ`h!iGY*i<0_Bn`X%yBy^gl`g{@l-f_-+fgSc4(IFw%pp;zt&#?<|@A(_?Y$gZWRgt`Ieo`$FyHm=s4hFS1<E*HvpJSG5-7t=PwZ>dZ*YOf;`ldk<)YGdRfYmu`!!mgmvPQ9@5P!=QBOXY|T`Vno~#~nd^0krYY(nXv1>!0g;&A&I17{l{Ya{$2gXPRceo64A89GuxNf#Nm`5n|X40(oeMIl;&go_Y!U(J2hY*WnaRQ}bDey7OpNTE0M;wzz4uLbOxEPq6J`&Exa@{pc4PeYyMHm;{G1o96~!Shm2{>;oIrnC8IV+LK-HDU<A@k?WE?7@cVYd$AcnPX~TAIm78P@0wu%b*~AALG<A2JU-@;i5aT852FuOL~4!J+E4vc7c>A`jz%K=vTPxhYq|0%WbvLCm?Jo?s%#(!z}}7x)5f-?%vZR)Rn!`?yr`)k&<G1%C)!P|a#QIT0Gd#0+Hc4la!m)FYpf&k2)nSD`9rgKNka$|epB|+@#$suK(+NyYV`)5Kc4JLYQMzU#c+drlGv=xt=}mNGGX&duJozikzo+S?R2TFOJ2dE>KFx1^#Gkb8&$PnfeCfb8@lMAVx2zcR=4EZgZ82(FfXBq8`%HH&1xq?$gizEsb9ERBNPzv*;vE6kx&0H73-aM54Zr@fI4JnJZoV1e)D$&2ll0+i+Tz?e)!9IgX{>YH#h{_apVNDPR&RacTjd`He)kaMwn=h2`Z9Rev{O5WzZzN?M{dKkH(r}_bf(MwA8@^6tAC9i)N~hq2yviGVD(5Nn8!+7gx5aF6o=)6-)Aj3=tl|)yY<YePMg~%?JLa0pOV#xvLg`%mgzA&Ar??-2v}f`$IrEVOqkM@Uy5n)XXFe{l;PBcJZWci_gtS*BE!<wD%RcKUjjIr|V=HkFG#DB8?E9gDzvgS{+Y!^DwE`$<-F0?|a;I(*!m5(LwP=eVi*kjgSda57UQM3g+@mVv4FONQctb($jBuDSB*fvsXkBvi^w4SntIja;1`tIQRXac<!b~?zyE`>HytbEE@{WDsTe@SkUWrLUkxi!n$lchPW_5Mtc&<|EE$`z?A%XS6u00%54l^tnDTQ+3bw%yv3cnQIN}gl&?&%U{vpN)QuO_vXf6su_t(_+Uc>PvB8x|Sl5gNN`~&i(&TA_)1^by6knAXP)>i5$c!M5B<Sf+v;JRM35rBAK~Cr|{ST070;VyKb+vbVt}Yuo487~9qVJ9juw&rKmia3^$fW(x_Zi`$Kimq*!WZbCmX;8|SY*|DteqgH*8npK^puSV#!R>Yd5F7ViMT4brrpT!5R!IA)vv22-_}sy>!eYt0I(GtpFoGv_emZ_L&N>Ic{q%Tniml{0x{nh!(SJmg^$@v9_LDE58y{F?CAB4WZoMQFW%Cap1{6PnNsQu17A}@nBh8cP&k>Ez#bq(CcQ;@*;~b+RnDl6`@zJ;+c6-JEP-Y3Eb+|%7~RU16hJViamtEd!W4@}(ja?eQ<zHPvL1@G01>}MT+K3qZic}g;XAA}6PHFI&D|?Iws<@Sj5p^Ov?T$F$vSn8B;&semkwQerLaw(VKB5%gH+TTs1|UaBT+cLufYaOiV+T7K9m@AJ_KjpQEjI}L_qnsU@Hmp^iIqC6!SV*dpC0bog3dV8(qY=tBGvYZGtm7-Tbc;t9|mr7C;jvB`YP!Gb7|-+7a)EWks2ocCsYCf1-uj$(F9Le=w7T#!d09QmvGX^##gexY`E6(s>`G{yyO34W<5dg@$f(p2ix42>PFM`;(>fWM;TW*8N}yN}wWsI9%#STb3Y>KxLNF$>k@!d37rzkd&apqZGN~cA8v-_2CJXHG5p0(bO=#wh@T2^7oSc#w%a97^)qEI#iKx1Y!$ZWU-NgZZ%~8E|b0GGiSdJ=Ykttr<=GX>o#G?0A^G{y39_XN@3;PM=IP9maYs5(D_A{F&r|H=D96eTat?`K(R65uSvM@QS><Y_`h{AjFtFwh*2Z0H6tSTL*{XW;Tp>|vRfn+o;Y7mV&tx;WgeyOLf(5XFAft4Cz*weKxbwnM@^&bI&>gO{1paH!L}W4n3Yjjf(S*VhE`w~s-n1b+83!gTc`(5(%&ef+<9$7GGQ<UH&{V;(Xc{rutptyalq2RWS%dTOXOX<b2Ug?Ufi6+gr(8tZ{qc#N{+f3_Ur6n5uGU{s%84?IvORS=@?KxOc>lbOK3(8K7@bCL`(&n&GUiPiOL(iOixJhhUdQV5ve;5-#H@mqLv_7hSg8y1Ej>mc5!9D!B#Bw-?G9Ys;BY1X`=1fK^K-Vgb~Qg<XN$$v>+$X6oqtfOL5aD<(&(+z)_E`Lj|X&?`DBbC2%HgnZURCX-@MN=S%(b<n4w)&iidiydN&ppvkFRCe(C2nqUSp{u0;UlAQ?(k_TKl<85;Y<Y6+EajsIzid93upIjXCmRLt#%RM`G6(c`jXJ3Y`GOO`b#ym{z6ViypIZTZHenUS_;|RbcfZqn%Hnxu4J%2P26+m8%NEg1?QWx`asATK-g$0m2k$4}V^Lc64rFEVbZzZ56XxgOuwP@ixLUL(D9xlsy7JSf4Bul!}(RKx<q;a&I?H70kI}&>Gi}K>vwJDS)u|$#(wup=&gLO;U5ZE-3^O~r4AsodYq(J(d^xfkxq0Wiyb0phBm6YiCxP^Tl!;D|%jx$X#`4Ya-2pt)33uvcQuNlaBxB=~G4(U<fLfb$Ua*mEDbN0AdL%j@86PvK)T3M?g3<IOiOc<jZk>n&&wiF%#ZJ2T(Y5FBjcvkMb245U(rR&7s+X4UuEmJz;3a%}M%HfJ)K%_(y#Ln5m`1%5u9_@gOL0)hH{%Xf#qxJC34$U{~a6tSUxG(H8LfPOe^3H{PQ!=oA@O14ZODRNWn8X~O>zdw_$h2XBuN37FtNEyVomiGyK%X&GBCJ8OihK$K6NZ2^X3Gb0Vv?U`-;EZ@rBEl1|B&XqfUgmU9Ojr62|!kmg>2DnNLkjW)_hxwoxx{>#JQW@{ZRah*arKS!p4hg-9e3G_#`)!lI86qqR!at%BNV__Alz^ws-l1ten-`E8IqLG4CZ_q!nPo8XXO7jYYOLPf*{T2_lBrfgh;H9K&aY?o10NA4RwxWfp`flYTiyHm-!n6iqfIpY5nN{_&-Hso>i#X5#0u-Ad3{*9=!}z~Pa<YjdvRVH`Mtni|;gAzq5g@IR#F7BW9dc1`9d&ZlO12QnbMw<N!Ik_95t|8nW%0X%-Nz|2Pf8B`z9(nzPYilSJw@cX9K+AKbqyY~p+g_n9xU^pvh7%B8mRN*A#`)~mv)?lq(>q$2fORn?~MgOg#rn>*i>W{w95w9DHo*~ta8dPNr4|2Ckv8@MLtn)+UDP^Fh(qbp=#nXy_*&|=AUuw=a2Ao|+zHH6VOv;k}D9@+qtVP>cN-DmgB*`_>K|8dGdOJ@<^J&<mx(l!3Q`*zfI|gvhAoIqW3ynzW0<<cnr9pFWEqaqEqJM)W#2TKuoejDzvky(RM1v=hW6+Hfz~U!_j7avVIy%~1*tmq8O*Z)nq#k)0mv=cTHo~FM2*!$}*~i_Sx-EA3ZdS_TI0?y)b{3G%fz9D;RG?;Ku|G!YGa16ZMpdB91TiHkj=|((`CBc>v{~(j;1s(G+byRF-vDYKPx$uXs{GW69q~&kD=&!Lie#Hr*tpVe6&)aFitWi|twJ>&d6Mkrd#A5?5uAda383Xk_)RTH-==s{>k{&IN;11qHJO+db^w~biH1XDM5xJ<&MOE*=~m~q=H`Lc*fgVA_iDfb71qmzEEiL!mZLMK7PRnr=A5mtj9^e9+gA7-C9@<)Iq_b(FdXWY_B6y8ncg9x%ILQNh7s$f>kZ*`ckvLc88h1^J+te@#HX4TSoS{kDm1TQb5oqSkgI6j%ppZ^tQn}JwNN0AWUC>5q0e4Sdoh#RwSO)UrCG83?e#+xS<tq7ysupm0B^uNr`A(ga~hB~z(&9fpY_W9-yljBL-_xXT_}dDB(%6B0q#e{sPME8e5b|mXRc&1<RX)0>wd0kyP57lkofUQwBnn)%ldVg><lB|=8jRaYs^+sQG|H~Hg?bI4p54!Lhy<8{+@5|l*<z<sn+b9Ayg8z<t^5*u9;rmHg_@Of1hYFCDSSep8xsfR}~_}fbPy5>~vYkTTN%%Q^I9L0$o9{WEm_Id(t<n2V)SM^yY*^>cN(@!iH^5gy$#b0}E<QrlU-<n%uzQBh22#JeymdKe^g2>-GG24RYYxqqoG0Nuk^s>z<DRzyo&g?x+}XYqR-m`H6oVG7h+@_beM?8p4Zy@$u`$Q=TnF+upzORNUtb5U_l&;&||uWw_8pLJ5u*Cpc_cRILMTtzthKqkIj|qx-x?3tMFE;wq`#CAvioe`*!pSiHEHPj0T@F-Sc?H(HiaSCjw^n+f(qQkgB3QGZV-!2UNSe>=3>PS7$KwYU=VE>F84jVhlz8eHi>Iqz+&kR}&vIN3~Zu)#lYzV(h#U11y@H?FIjcL_LRwH%!Q#|bw=K}m`5O`0W1782F%`DAL|zfmuPh1mEW!)cm4g5_@O|4UyCC)7O6@=MK*(G64fB;w*cpJBJFqM?GsLR>Sq_VAN8e#cu{-nR{6*L>%?m5&KxRDac|Dtfhgh$ww6*4bAlI#r~n*c|pg57B@l1pJIXop22k>J~K=bjm^PEYk9Jb014IHdiha08uN>>t@2jK!Pj5)3s5A_{qN|27yv*p+0z<_m}$%J0Ir|3NmR%gxZ1<`P6f8m<b}305Fgos}Z%krbQE6{zd4@V=ff}<qj2Ln4Jrn*%qoy&Z$_3s<wGsq9Q|~M7?aGHkAp=TQ0A3UzyTo0^_@VR6o?f!<-aRWq8Hbkg+{)gRSOYwI6Ro^#4@1O(Zc%rhUB-EfsuLaPn9wal%<oGlWYyjt?G49fIax{dUb1dx>xlYvTtFtX*}<VYD{luNiStZ@wtVmUuvHS$AL+v&=hp%P9(yNw67}=hIquW(k*<*`P@`gxuUy=lTlY1T5s7RS~wM?}yz!8Z?1D^EyR%90eiJ-^p@6f+v16jrXHDM~KfykbEN_@=EN}$WYex`;vtb6_6Rd_AdoeQUP7R2FSDH?k@YZ*qchWNh{8+oVOlnycpxX8;UEn&><~~vx=!>vcHzpk<XZy?j4-UDUhdo-kk6N7Vjn6kC8`xSf#FArWk+2Y;ESz#hnrScSD-JX;eIdX;*L==&Gg=!<G_b8m3k#eas>zv%tWj`gDc1aYTUA(o<5Q^d_E&n+vakXb7fIH7I$W^*y~qhCO^vTr5_@c@nJF_RQ=-&<!U?ztYHa(z}B>i(TkN5l#H!6@iCnSi``V0IrDF%OdJT-piDCg|Yk3`}V$pbfRvnFFnwrp9f^TT=|e~<6~E;LBObvUo~!i!x4BlzD)NorhDChH(XR|_I_|Gh+uKVw(DZm%H(V4qB1rjm7VR**HS%sys9~A+KD6Wp4p!WiV9CLF5Cs@I5+`?q=4ac8rm!{q677AUzj#J@@v4?5s}UZOI|HLU<e=pvlf5_7LmqbN46z!K#A|L)$aOq*1P%t+RfVNBL>$(%0Zs^J+&_tA)OQ!Pj-t;r7HqN5Ox-0T40fwX)h@-y32?c?&Sgkv(@#Ms6VC%8l-HF8*WWb!b&}lmuB_lP)}E3G^7$@scW28g+`~rp{#FT%^cgxfoj&>g+}rI;&vpjRSC;no~n5l*$BvNf}PCo144A6o>Fi&*T%Jpc7TjSco5g8+zlxKh&z2w9U7LBv36vehz{GUU`4(#r2_(r(+Re898=jHMr)vu)mG{~IF2C?dNYn7O&f(7!^Q&-H^-YOeYHyIHo=Sw0We-@)|u?kOu9x|KbRz>+)}kEq{ve>v$hWDvXDdpV#`kV<9z~u{y0Nk{bu|2QscmIo6%Qv2h~jrLzuO+y+AlCOKQgLxW&2*#C?rl2Vn+t-NXS0%&K?cl02c-;-erLatW8`jf16590BNnF&#8JV@@6F;CF3iJ5vLZxYN?yuI-&S4KaRB)CaRJ9n(n@><l*uUi<k_l%ZjhNXUc9rC4cd_;^<S3q+BISvq=nW<;C$Yz$$qwG(hH8U9#6ROM&tUJHzbO_42ND1bCY7$=nLd9Y<d`88G5_jBEs%EhPu)F$CoF0v7K`ur&@__2)^HcK4&az_)WEGPUuy&^1)vPgMYhg=7j#cx*)JG|htiy6rKZFd!31ao(^q8xr9?2csn<dIy3h@N>|foaqrE+`r$#6{GN_{-F?pOp|O2sUrLL<LZ&WnEH;$UkLhl1qVU;Gb%+8P*;TxUey}$`4UnIk#5o*!th!x@0-45WE4`uGP;Rn#g;XX$0~#yd!fXWjP<1;}8e40kenm7KnjUty~(nd{5Dsw3|mDC^JqndCkfSW1+CS+{2%{b`}Ov3>iLYs#XzxAbQzH{RC@T-K-&!*>%V#VBe;MIs@?7zv)d~ktiQg_yV0aEuc*6?{^Fup$yT?zBt0{kk*>IF`EJVbBgmMFAjf{<i;MjlvTG5raXMB4k2FbHC9pu!VtCI=HRLzE<&xh;kw-GA(Q=(L0w`~GRcdHq_S<<PwQ9N)|{+y)W-JlS=y}-%_o7yyWP=V2z2xfpjW#QunO?S(fbG>FXne&=ezv#ASo0|B4xD}I=>V<Td{_jP5hL`Cm1|lK5>yokmsTuu7;qskm<=K=T$KzSMMz_1IhTZ7oOXL0b+UQ;&HDPmQT|?@pS>^KD81Q4e?{g8TCR+v7)g<RZ4lPRh*J%15@Cv7oZd|!?hB&16g)bg7FEUWd#^8cDz5Kv@(_}a$w-ZZu~GT10=@Ewg`|AEoIZOLQb17eh`@OuY&2$E`?7I9l$Abm8WZqrVYj{tPyPqFyK8z66qVsOLH1wzy<6h(W15Vwq4_YL69%wdICAb4CS6cMfGHt;DrSJ<RD0&Q8VL}XI<;K7fBP;r&PE=(Cuq6$B!K@`xL7E`Kn%+GS1pca_a>!?X8HDvcPI9QiUga#=&$Y)yeXZz8b9&KV?Ssj|Z!I2n_Ta&x)QF4*@2m$7c#Jf8y0_N{VAqI4_=<r^Q}zQXICXTgkNX0W`Ovhm_Gsp(oQqX3K9$^|@Cha$|ty;|p7)hsphx5TnTkAsB*GMVVyH_5E~d>@BMk2+sVz!+*NxX5*odXQD>S{}Hlp!GDJoQ}gnD=n)3gZ0sAFdvmSaSLkC`H!PevN!bD<6owPd#+{&@q;a&?F24FR%wx4#qd=dRvg>X`hOc;FCB<cV3Ut`DY8`{FPYrFElcM9DYuX09Xh{y%hoZ-VCSDhpN})lfUVMRJMtBvF)$oxQ<O&CixWVZq1|AHCqf(jvhWLsl^z7gMZG%>c2rBIcefgT_YFB^oF!*tSjaV4BXHDS@2mmf+@p+nfrAj&>Skn{flRKv*cxTafjZomn_FX5arYmX>N3kR6m@w;`4~Fj`Zo3o)U-%>d$;lPCI$AE_1ousd{_Ks7Q4BgP902OkE@@ut>>03JNS*RKdp2Yt;7Hk&JXN)MO{?OXpKC?Vmz{cIYA-uxmyXL-UL$)w6#=5S9lb?Y>$AW1?na@6T=|+GgH3ULUKGTVm}XvBs_(j;;;$px&gKv!MKJhOS%gzfUI6&58Ov1$rvE($pA8}-$X&gBE#Gi!eZH1bCv8?Dcx`Qz5qtlVw{{{32f52Qk1nWw?n-@q!&cLkCZt!d+~DY=qn{D9uC%`oa$u7m#Uz(@&{s?<7chdF%cP4H(U+v`)qNfHQ34>4jAJdL2Cb7E-tw=9YNAH{C{lEycQ62jT@yaG2}R$e8Ao<r!N^uYMh`7YPBowb%wTP|eqCN~I%OSQHWr~SSlwD)52tpOaX?Wxtepu?Y@q$08v)})EmKvNz+K+(6wTPal0%GjU|Xi0y9e<h_Bctq@R#kY(5c~FG3wLk1%hV6OLd%9HgHyW4k+Vb`A`=gwjLdceH}X0-|qtQG<a&LkYqbHisJKiT5R5Cv}man!Lm$~5bKs_H5f&>_$YxPd}X<gaY8yyeYc(F{X{M_ntnJ{q<L~lOo=fE<!_HKjQ)pBiFbC^?yT6MAzc<72b*@dUa&xMu|M{fnkEhr#P&hUC;lEQl&AVv8zsQ2H7V2b?1Z#~Pf#tYj*0xXE`Rnb-_s^J70REYUrbe6j@dBIMeZS~S$PoceGbKlvVO$m`|GWol75X5>g)<<jm0EEzh|7i4-5Vw3}JS8YvG^PymrW;ya}8L>iWo!6)iw(6BByrfxoraaf)Umq7ec`h0eVjO2=EID?#Dx9~NeSTGhHk2|yH+q(2O`(td*>A(@`dVmWgqmFjqywM|z_h{uSd=v1j(0cY{Hwg{a8k&fL#r6F$3hO2K{opIChrAiQXKy1)k9X7Se{l@CwRhe!@!4^JdapjRoL7lAv0|F}PwU3n^5Xq>=q8nKl9Z76d2uAW5eZ{z3vN)pD7D~F-nW-4L^%<H~umKU5==#b64iRN`>L<9_vuS#ehgYIlc^5C_Fajz1%SjJxgN9ECFW)$LZh};*vEH^%i+hxSJ>VAc+yw1{M}Z_UXvB%ZAuNnw(AbeoQo$W6%H{|1^^CHEc0(+rF`x<+wYcL9DsAMzXdH!L+-K?9Uatq`K{6vP(b+=hOrp(5b{@U1rAi<o+f9=PfO{+=f|?f?3Tms^tuYZ<^aNqx%}IY1ko)X&DIcR3e;Rpk;CQwE&v8^u;DJ-&xq15l<-;o?WXOo#aih}O%A&mc3}`%GFqjgI8@w*dMh<1~<w2D4Y<We>9|$E_)Odyrt{iK5e#ADc%Xgv7xvh+-v4M!<rK*Ix%a2GhyGn_!@qhA3yA!rVNnJ39UvhSmAp(ryY}^lCMN%5BQX2g?scwpAWSEAJCndaavw&?-9PASfx=%U~0<B~)g7U19(Zv`0F9kWUjMYNPaGd8+n*WHXVHooIJd?F7wcq~wxrYA@o-XM0=HOgXq!`tCZo%eaH@qLPQHtQ6uJ2o*x)N^&rcCpjB!RpJ>S8xvDhS=O;aJmWkAxiY1>b%l6~PFI!Jr{F<$tbK^pL|_Zb6+B>FpmcgvkWvw0VxS4?=AxtWMI&hh<D#@NdDGNXpRKPO}!yx68?Xc$v&21QZI1(Be{JyB;h)-9}7@zcA!LP)UkJIqJiJU^l;gK21J4@7sae081B<s;X5!vp+cb>XhnnQYaH`D73&S^wOH>?|BRzqa0d=c%&WdNYu<!r$sGj>zZodRG&ttFi8q}uhR-<1V3cvps`&Jm)2eq#sA=yx>$G|u+ezp8<onpZ5!hmpyfqX+qP;Qt)S%KZ6`~wI1M8uBz8t4lLMkG0~rPg;4C%6=ngmuPWsyfE-C$(S1C{zYp~)gP4*7$+<ZMagod+3wMU-9#DGyiUN!!|Jd(6eXL)geBq+5};31}}Xzsjla8f`nLL;e1ifm4J$3B4qB!Gs_s7#rK&zaDq=O<&z!u<=bn!yeS6PzXz$cAYSj(t=AG9`(=sg6&aublFjIX^#)8jyV|e9H>j=2CuM&7p*^zoTU$<za3X$)X}83dBQC;)_y9c?Iyn%HB(FoJC>L#F1<^Un)>kV7?>3I|oj`3TLFGsU1v`bPB7Jkg!OLS4^;d?gJoVJT&`dUHL^@#B-1MZ{!|2NC+$7jsQXRxksiJ>KEqNHhFxa!>xEpzXD#{Bq!0#upy=u{jNM~A2<c;T}_EtU9(-ES(|vwcwrqdjhH!$^LiR$*5FPElFhTDJPH5Pv2#QFZtMPpfa6Pr(MPsvD^cN#<)tPK(wF&8%9Krw!DkHe-Z>5Aqqx+J^w9!DYHKdo=tSJ(%*|Uhpy2?=Q{@S6%ZmEsRrDe$$PWN0U9W2<2I;(CWtG)NA0)N6R3y>8E`^7a5f{jf^5^w%_-Yvya*OE36{vAq|B}FYme@iD!CJELZ!Fla5VANmZTR6B%M^QHJx&IEzb>M%Up=K*JqXA#ARpF05FE&;Jm679!`EnWJ8sE_H;c~4SEGp*{S};-|2*}E2+2_hse>KzJU#@H(8+aPCYsMXXz-_#)=w_peyp=B`$Es1!VtqI1ns*LHd16fWk*EIQYuhnNx4dqYG#q8s4b*w1=;kr4`0;}U#&E2%aoeQ8LQOmFaN6qagcP$lL;fhOm$ki7(yWj^YSVLJAz1=JPyW`=`<ztT(TlFlnAJ-&%Qac9Wlz{cbkF1vm05}wQLh6h52#FqL#Tc8MrdlsVcPfm3UD>n|~~;JJ>8BlZ4i+7cyXmBOuawthWsw20!Hb?{6xAe=TE=e;#@!Kvrmy5W}7iSm0;L!@jg?ZL3*-@xL3@>knp=&!JqhN`<5)8v$LL7$%HG?U%z2Zhu3`w<OxAvW)WJ<V07u&$r^#8{V~2we7QF{54nG?z{EMpId?+NXcHOeiBQT62xL@r`KABR|G)gkNEo^Mciy8HIZcrc)<VP<oO`e9S+<zx?QzD?ke<6hjjnDu?iMXUiV`ns}vxSf>%Uc6q#)1+dE8u%Vz4)zituRB$oCq2tw{@hh0$(3UKiP0@n;brl~x|y)I;JhH$8Y>P<P_Q?rF@=8%ff(|cMj$ZGVNzMQiV*BDmj_5N*b<dv*4+s^`%u#Dk_qqL%=Hr=Ptc)+^d^pVG76q^M|pUCMQ4kd{A!<E=Sr}<Fwr8b2UyalG=_@ziN)WsUcbf|x*;A8zlpxRzXZCgRpm3`<!Wj9KHZp_Y7k&+aotw+u!&7kZ92LrM$AcC)b=#tz>kx{rLu0I!Ru>Mh+`KC@uAHa`+V(1=I$!~%$&m7-mW5S*Aw>MTnNSV}7;Nx`AkP;9YRnn)~XGnHcJD%8S+FAuIB4A7q&N|BSrIOVHUlyLOHIcHwE~E9@$eyF8rfh+H5IS_2gp`~FJSI~VzD?Ljd2&^MS5f-ZzKMU?5J2MSHJ`9auOL!he;mt3d{R^wsjibunrw73#i})AQfgOCVU>i(T5O~=lddXFNr9=(GN|bV7Y33?uq8Vm4geO0eJ_)h)6)|Z%Y~oLds6-o)U_bfP>_%i9zlM1j)ibMf`3w^mmgfBd^)3~;LJ$&%l}DNxHFwrM&LM&j9(BlOUITS8E#7%Thl<PXGGNWHQX7&>RhB2FC#Aq+NgVSXU61^!=1im6IyYYwMcx2uYnO$V6c@B;dT}95gui(C0;YHm;Hg>WbB`%ev$f}dNLhT<aHR`Db{W(HHlru;f<kUH~-@Wl3tpVG>%x2jT`qQWl#kw@_3-+ud(1bYi8#XryHy9{v8`<DlRVVg;1A(ys_l&UlVaC4M-nk6&mLc2bDc;n;QfQxZD$t+moOf35v5JHd9meR+nHhF&qXMzs%lO{m{Rks@}Zr7@H~eexSR`TQqAB7&UJTH?6(uDb6)DeX~p_z+r$pGKaZ2^5+&uM6x{FgbiPTR|M9c3p-1sg%4%!*Tbh$my1{xEosCbG{74cEQPv|F1R4KJQ)4TOzTpLj?&&c-e)UQD7#b|p(e9T0iY5g9FqYmQTz@#5RW(q07OFtSQ<$`WKjWV!+%$~R{Z-zA$^C^AO=Gx9@nx<4Yr5LEoG7^@_Vy?1D6E=fC>N{<pALT-vFG)VTopncz<-+={3w-`G1|F?`9Fr+@_Mmel~5i6gY6#V=GMx12%=hn_kwr<;SRKlQJU39+p{J=qHq7;mSpN3f8eJ`}IRQmYy&yr{OME;&48yA)gRs3iJEHtb0mR%erJZk6BHUexHJ&X_i$mjgm|;zp;{Sw(RlAsEWtO<0GKs_#KCqk(}GjX0urvEDy~~7|iA4FRwaHn%)18PSirMSAujrp6^>p*;>si8X8~PYube-g;v{`c%P5u<Kgdd|Hf9};AfQG@5O!2PsVn@UrCe3&gea`q}bE;68|P~*+NG5^{N@hjhiGhADM*8UYqxP7k@2#%Bjwn?OfBlHEt$OWC)|i2ifDw&DYf7*_cc;>q0%N9gRJb*ODiKEWtA@i;TUUrp#VXqtT7(MnN_e>W@Ftm7sU^#FU@Zw9RPr)8#D}isa7YgH`*O65W#EEpGLPWMD+t*s#`ec@T=K<0-Ab{N*KSNoX31M&IMeayhVB_S1i~90uEeKB{q+!mWl@MZdedpb~l&iG8i=V$@(T6AEHi<Z6E14Fh1aaqGF*)qPyO_omNap4wP8(7#fCY~nl_Ni1&#-Y-@rDvuPX!ipF%!g`G<C-HPs9ic$0^V;SKj8M+5ChG(`vy*Z0Dcjv4_XX)e&F0A{Po|Nmq#54QJHs<wC|m){XO)TuT1J{e+OKo(9%QqR-2x1voV2Z?6b)9YNYkrgbay|SwA;3A2yWZk^7fy}5<>6oDH<%c=0TUMkNbLaPLPvT2q!J_F4!(n3ckQXz7tBWQ!U+`R33|nyku{mO=?Y>=f*}gsqUcE(;2O=Cu+iIQ5NqEx#Lsq)T9$gGEXUqsGKl9$RhIM1_9i+4Az_bigGS%j1_kfG#k$3sB<pXtwx_z5aCz5gzTWEo$lTdvdkQMQ?n_}13mh!Wrk}lxc5BHEo8uZ^ZA?+hsmm(AskNKq%FI`JoS_q&oAi!GORam^ozYa>SXD=y_~qcTF1z9Z8M=|b?;TD%A!!GSV{s&DABo0Ns={fR}V_q0jj5%w<Q}VZ%-lbeC@&9x;6_M;7PBnKp@sg_qCK<#e{;Y_ZO_%I}u1D6e7e%Ky+|c<O78T$=Nv&QsKUN=*wY{%+Ni?=)Q?`-3eO*W;ymroX5w4Z^<!R`9;ZGIbo6WsPws;Z#DpPKmaf_NFt91!~uyoOoAj+{WPJ6lN6tb7X{5Ai4>DzETb92j3EX<1O^1cCInHaMT~_jq8s&y4Dfiwx4^V$*iC{r8uO?FLrH??c>`rLPsAQ|JC`h1Cp!(>ys%i*Q1^({iOP?3u_G$K=tWveEp#ufDGKZYyFcr!)_vqxMe6Z-Np*{9*%9Xsq??aI&I`}X69?^-yd6U}<rzSNcSNk3Tj@Rx%74i5GBr|DG5k<srrUr`<0auf3hkD(pxfo%)2hQPc(_|!%J{znwE0BdM3Ozg!Pwb6goZ2Sfi$K#XO-i^6S{W<hb~WIw%8W4T$xoFL_hC?;(mN}(m#?IB7FeUT=|<)rONer%ZOB0K4`aVVj&X(_)9ghmRGt^?I9vbGnEo=60-;^SN<m8zQEJd;p`4YqF0ZH&o${HvOWxlRTjh)BmhQMQM|z@l@p&kc57E?wzHGWoLGsI*5#s`q0A9O7ZB9!&J|~9D8<=445ILbs1i5_$)=nITajcMl;L5vt^<UZq2b8}vZOT1NZ2-J?4_pPvRgC*mgZpof@dnp!kI>PXOD}(X<+gtlk`v%zV3{cXl9bMg$;G$HtM6_h)grYY|gos*mbF%e?VZ+Rx?xt$S1IhbO{+<7WY*vc_PQ?>l9k#vFyRT+5xip{nD86ezItwiah!QM~@`RF?ziYe;yE<>c1C?Ta<PFJ`rEmoc9wCiNCAa#<9(^sy@IX*>A?pc*~C6NtY$79tK<OB{m4h^(isM?5<EK&Z@yRVQ;%o&O>A>aOQgriiug4)&8X9^-gh?eg;!!XRFv_vuGHHvm!I9ZaO>RD&a_6Q!t7)IBu0@xJH2@LV03O-BqK<Ga6_R9!WlfejRQdB44xVqkRxW(;cvj=Z&;12HWVD0QzRr=+^RbAYv@}DFTOmk;g@}ygyvR2d>yIV*-Pd6*8)K6^GncOGeBfdtw9XLWI(pSX2)Q+IVA{{uu1}^squguXP5!5g51VlfFaygEY)1DceIf$@TlXO%C}05*bS$F!KDr9dU|C>max>Dyb&A^Eor|fVMVm57{izA`B{BO(rBjVx=04+hS%tkDK75C8=?b7#-ep_?e7<WE&I;gdusth2`$dtauEn>FAg%JRAJanc;xLKa-Zr;x=I9Bh#aZ*hZE5kp<fKLXs!Ab_k%RM2iqzK%j4p0lX5vA|g@2NDK>(Z{N%3@C^r;8M>J?XTi<<ccCaG4iC{lJ#02K%~Vs6?B2=Al&C%2iiQvIa(-bP$h?P#Gjp>?wAd91{KGNpUeQ7*9eb?X_VDGTKN=Ew4I~Z53#qDroSglPxmem0@rv0JC}eo_Bw^Yu4i21%`qMGx@2X67@<GksWuVBhhPt4J?wV)Y=OZ(6o-!9YaIAN~f#(%FrU_#KiPf9tf>7pw2Fj$Y)b<tJquCa3p9wVk$dFz5Zb<bov}(I-8r$}+_m!1`rEc5Z(d0j{ujf)CO{z-x<VO*)6e`(OEB0*?d8oZx(hYSLe^j@=MSpMrIR@q{NcEdaB~Igck)skQ@YeG+;}#kuYY0+dn~_rE--XwA2&thfE9*z{ESW}UffoCHLJq|?OZul*e-uXWieH=Yx#W^X+4mSew$Zq8j>v24w!OKgo?Tv3pG2NSrLxuv(JF=#+@p6cL?}w)MNimRYNZkmP)#8C1OlB+c$;cRzO!8P&0kZ!G-ihI=VeU!68Syx2ciKr@%O{@(a4rWSzanbdQ6ZWr(4we7$geMm0-8?Nfy{`t|O`U>R35BU2NotJCTn*Y_sxEebUfGwLzLi+<At0fJWOE-QFkxL!8$Ize^c-bPy0%*Yb4!M7R(yE9sb6H|hxu)w7OkLu5YLfilLQwZvJ(E%KB36aM@q*XQ?=QJ`;7ULD>H&-ow(;7KnwBL;(ajK*4?Pdksa4AHA%9<gWZ7#2CMMz|LYoxef(6AX$59)H&yfi$R*@Sr(zoRlwlX~5$_C2~-QOR|fK`?eYB5rUHlp_INip>lMA(woMHXz=HQ9hLI(cKn~G!|Jrf1s7iB^925eq-KNP$9DzHvD11repWFOq>M*JjY|l)-Nd*H<esGkWx4x<RcWuBWXJW?dR3szyx?&TdUL@BVy6p9y^!e|Lcxry1_q5vdl2uD?b3_WMk9Rd9clHjric7Hu#yslg#ZW(InC&}#9L0eOO2@z20s=3u?m=T7YX{D-UT+-oz)-9vy-Kscrh$QR9rH!Hm-pm8oiuHE3$SP4a({UXw{RRm@YL@cEJr6qS9R$YnnQ04Q}(IKkNO)8f59FBTZu;A5;cPVxLCuqZAtH(icg}8ah5M_s#a&A3tsEpJo3ILZc-+o=QfmBo$}s@kn>anVLsfkY|>E&Q$lIPqObkF!o#1D%@kg42Dx79%Bq|pqvsZB^PI_`ARBqt@a-#_*wEW2(#R}966)dcNFMXsE2sjd+itq{#DUVfSSz)GYueP7%h6hv{E%tmSdzLeEocjG=M(a(x-DSsc4kd#$D+)Elasdvzz4QLzY&$M`_5A@k10Hm5j9Wj*ar@XJ9ufclvcl7Nm&~jZ7t=0(*mU4p1=LX~A_lCQoo}B)l{IT-?n$L=Z<6#%>bpmiRyh#=BrRe}jmn<Q*mmJd8k@2W}B9WGT`QDV8CSi5JjTQ{sBJC<Gg<I)yT86<jEEqu{t3BbG4E?x9db#)p6x=)w2D(~Qg{d>nZ)FC@7x1fdSEdaLt*3cpJ6L8UIid#w*5lS{fmO=X82R?KzWR0!%wf=?nscTHnFsn(UvwUmKoXcBt|jzKks^PK~_<H8WfO?sM}RHK7(=K_Cs%(Xq{59tTW6=2w_?`7|}lszz1ty>h)xJP{m09;VyNJxasSNJEi-{DZ~=D86P-7nundSi2zdF%Eb)7ByppL13k-jZ5nW$2<WZqOI2%KXo8zd#%DoG8mFR&4G!BRvpMo8fqy=I|)K=aJ+QJf20?K3Ug^$z<s*Y4`?SU(5$_zKbitCmTGZc;2bXx4!|zT48{n(NqobC4z<KwA@k8^obx6jv?>t#P*0r$BCi<?w;w|LLSnCAG?bo<Zp-PaE?pOt1j+l%3~EBnE44N0c=X_h3dgoefei?4TQAz2}(#Ap3(d+p1BUV0!eJ*p>($a8A(_lHyWhkO!9W)`n^akaa08XU4)a8-g^ariF%d-1Jgo#WnjQj7l^ueFzAUG#?c}VB3G+}1Gn+7T@l#vE*GKTXRI8IJH5&q8!OGLDb!f5-!a2B>Q*#^goPr}I(^2%Yi_w|UGgD|Ms%<LyvGUJ(@yTmKJu(s#n}IFl=KymKb6r=kQRt8Kq${VQPT4~z(L`xBM|$8lm)Mef#HZ#U`Rp`R+RW(XWzEmj4h7MO<qLl!`URV>@zzSXE7(Ogdf<+;boq7H`9A}WxYpabK!|}N8K)5UNor$mlx^^ZS4b8v)32Gkk9?zUFD>v5l{s5X)2pP!W`zX3<S{drhhYKXKPCvgKc{oKON8lm-lwaA7aDCo+=Czqd9J3B0GPKjw{Ruh6PseI%~YxNs?<Tnexs~Z0IFN9zXETHiWJ{2-w5t)b)=yP^}!N5Y!R>Llx~>+dR@(O8|(|T(})Z+L-cW5&P`9OitB+yv;hAHMKqZIMB%!hLWHeMc-)%1*P<A+x1UV{2Cau7g<Yhul62cPOM}dFK*@PYtx^P6zeR@4`N};)C8u%LCuEly^G6q&Gep52!6(#miwU%Q3M}3^B0`dmRuBN&~4yN#cxF2zNyy5bLWSsbyO*I&^b_J*=y4V0w-;`hW%u60c1aJ!WZ5ky{%n{Oqy5Q5ZYw&;#|vqTFEf-Wc|WX6`=BMzE7fH?aPO+;6uTng{?izH_L2(X-~-3gq4ME%{|~zKO59g%ItY2Fp!j<K>~wEClA6$o}Mw^cY)b#BmjqD6J(%11dBYp0&hQ-e~W;><ts9}9SL|GAY?+a@PJnjHJ$AtdJ%?i3UWn&mVP_E<?2TlzGeLovkof005B)yx3F*hxu4`~-Go{XRL_#yo?EH@E)aTxTfHcw?6%A~k)U3dt<S=N@$vG~5YfmK?IdJZA}9@NTY-Q_@T7w8=e*DnDAR|GaI=Vb<R!|f9++Q_^aE+s4k{u{i^rGl(ZQBhi<6|+(VgcMOxaLV#@}Bv<LU`w$G)=L@<JiCsB5ygm|>B$P+A9C-ey~i=LYBv!x!J9n#r7gxY^ZlQ^;EZATvt?Sc@~ncktg}Nd&wJx$O1`0TXLSg8{4Gez-?l>k?wu4DDy4bv3|d!Rtv>1V0lHLZYCd?*s-en>!8Rboha+ZRBNznPuJRIUkaVi2q=25jtS6>xOYzmxv}``SoR8AIis;1*-{LEs#h7%t~GRR<P})kAS{;^~EHgSKli8u<Z}QcF81g;sjwFF!RC7U#5dY{>O3#_>7_n(?Ld;4NdM7iYR@+zEshkAS5OO$h4&|yCEl{3i-m^^8E!Kn5auV+WDL&;}qamAqF6b6!;K*Qf5IpTjV0p(~~NNKGTT{vc0I21Xip5Oo<;qE_-$sy+^owfP3rEYqtVzF40m(=DOK^S_3+iP+MV&tYocVl*M+mrq0?5Xa<>W1-JGdj1g;C;vlU$TR}R?v8G>u^Uwu|mtMpO7Ys3GrpvW~Kz$q7Z5>=8xUxC27+m0NFBc^jyVr$a3t-#2&*}PhvW#ZN>%T2^S!RN<iAhel)iyH3TJLyrpT&fN6LfxlD<Z`;K_zV}<qYV0Db(tY%cVs*^FSXx4&<je)3g=gF|EeGgvYG|gY$#Mg{aa5i8L;C_(Pewqhn#=MCwwwes<mT#YIGgGoqrYwg)Y-y|w;#N&{ptG#D+Mal5T4gebigmqMEwRIi4s6R--5qXy;#r>Yw$VUg%V<Mlape6oV#hsCh6=>$v_c})DOC(EEQ2t4-k+Av2nue?QcQLTd+F^*IYX-iIa&YpAgAP6oe<BVP@H84B_VA*Ltgw4a5sEk^w;@BL_Yw5Cy-|<4x92_*c`nj}3GykS3r%7#W6wn%&ws+Mr#;JRWGvK_P?@bEKg6Q;4nQe+yfyo1O80ARUprs)OVii3!brDfOVi#twEFx-lg>;X}eOYJ$LcyJ%s?EG%*DXpkMG02&eXHhAH@^vyrcPk5fnT#jms-IlOC|$cs;C$i<V)s4>?fy}!)vxivvSs*5(N!vBpGZ-p!J(2nlS586i!9Q$-PY2{1heSu+k>`+pY^sqZ1_R3Ug(lGqdDcxr2cm*?vhd6$UwutACzb->}z7;c{gM!&0TNRPDB=e7l@e@G!?h2Jgw^=UVS?fl>>&P=9@kg>=ds|4bY;V;W5hHHLZ&;;dY-7Qn2Kdk_AmrPHD3q(%)9lIzIHGbCifuusb>&ZCnb2<9<ZO$jT*FKVs^O3=QS_W4bf;xQ;t2_Kga_BXO)+^wZJeCl9{wMTJz;XQ&#a;kPfw2Ny(XI8eJZvoQnMqEt{?F+8Jr@)m}09>C(1m{_nT{y@SD%G#}HL2G)1f^Wez9_DKkjF|EOOrjb_c1OL0Oflb>UIsp2fCF0N{+VRbOY-%NISE(!HFfLh<Lpw41>@xdDX@tF(>=og|C7C?CZ9ubgd1eB=zE0M%=~d>}c@kVDAb9`?!ko^dt)G>jDnayIL`30Mgkf;l(Cwxe*?y9T$;2%8Rck)o^pInDvJz^jc7VC~(CWFjRk~B8juf-4;Cd;T-ON!EoW~5)rOcUYNo$8zj;HAv8}vJO4s-Dxy|8#@4Q5k@7AEz|QAY-odmS@sa$P(2;EyPBd$I`YQdLqyY$CUztp9jsE~N1;(EL1H*jpEnD|%2?*PN`p)NTB<$d@!OkLx*FgB}9ONAVZGS5^*Q#i%k6~f{JC+gX<JYx@897-Z-#r%J6i!@k$o#z!{t~w&DCjl20L<M7c>zXSo&s#o)udAK5rIZ-2-Q-C{@x<frM2)Z#7|8pYl>*-{8<wHD%4$4QDtCVf%Z%-Sc>AGUT+lRqHr#j^xc?{Ih<p5p4`!p_rpA#JAIal)Y58jUQKs`7ZGo<6|Uj7@iTss4K`fUw>cNxD<g&doir*(nIzqj^6W^O1R-+=5xZ;vCN9g>I6nzUUSgJFw_#5UEZ69G1PMzH96uS{jDvy}4ht&6rNUS00j~-NIG#H}X!C$!x-i}*4$GtCA=cYBz$bQhpHbz5*Hwlhohco{!sT;LfIN_wNa8*n$u?zOkaDG=#WyMtiHT6W7Gn&GFQbWGp=|-jtJ^!6i7gm|W71bYAJB9Rorn-=aNw+I)k;{{@HwB4S@P!mPn9m>Xq;C{S|2fQ40p``^;P}U5S;issd5R5j(S0)B?gVJ!n44uk!l7Ra58Nr@~Tv#jy<{WBY%_1fU6cX+Fg1JKb|)1`(#6=tNoJ&SC0H8M*zimj}A0w=oa=(1&p@3G92K<iy%EV`=HH{a3U0AIYt?w5T`F4@e`6m@!GgXZgk)0@BO}w3R{3+TW;`B-kZ|;Z@U7p!ZB*B&Uy8XV!zd!5s3M15;(0|@5<wv6dSeGh`O4sx#Q&f4QhFGDVbWZHH+^Zwrlzm!~j-I)JD>HgOlOUwrsy#PDu*`<QHl)&g|cb9noXjN!JcMxqaCDXh@v4K5>ke=t3}!iU_>bu{2xiF+kDU5moKze2>K*!s6nkSyy-tp`j#%9X<?Ap`~2}(9OQ_0@b>f>DRNenv*s<D+&o=`8nMF$W*bg0=@7_-h%PK-}SIk1qjctKcltw$8XP=yudHZGJ@iOVp4ZS61}im+>adz(FS};pKS)WLz7B~?jGWw=t~HQa^YudAqXKXFX|K0|G!)?gC%gRSqf@hn2fwYmZKc~4hPclh3v|^kiew7nZX-ZYrB0iP%~g$PPRwcGJrhq17)}t@sXYBzgoD~tE|dlwDygG#W&Vhp}yl|@9;VU^}lWcE<1?Csz?ZCU4Hynla*2!(&Gcm72+-h`EI2?t^+O5Y5$-1LoP(ljokkn=8>sR5C_zPQ9}nF(2_mJh$D)hOL}LVw0xO+7CsLOGBuOvTt+s$g<E=&e4N(jGas^0H>dcN=em#XgU8Dj15REgroGFmm=D$_`gUAX{m0JNmgc|-xzIHC)>^2vy^OVWM5Y$1C>#R2!^Il$yM*qBPpo2RFNhPl=#yY~U8B9mlWwUrub=BWeh>`{$H;M64M4Aewynk|n`uEu)9xNAl<<lHNd1dV{|mmI(Ze9N1*AkqdygOJd`lw9F~@-P=So?!jWO3Q-7Q6X&8LYpg|IZCD8a!&h=F9{iM<HDj$?{%M1QJD5Xc=ZZ^nk$fhRq{um1{$1Z)g8m)#Etp;siEnXHz%bb)cfs;!5YL|%3(x51N#8Jwak8VXMDTLIT#KA#rYGhjXqmVbA2zYL(oZ>n*rBZwUU?d*3Zr6dEOgffG2K<wTE`5X(VUI!@|L~ZT!cf6fF+PxiB`{BL$d3uXymAEq<xA$bH%$1w-Tn2H@<P*V{OJ*_VfVR5e4nH>@zJ%Km6ErgLT=F57h-erfPONfm)L`^)56xCWdM;*15gV}es3PTVeWMIlH`8q}9q#obc%t<o74p^}LQ~_kI{agMOR&3*3~nx|^WbPq$<SQpAy1#S=sYZkA)iVkEw_q^!z1n(4;jpU70_HQZn=C`{8e59srenEwJdImVlaZ;b_7`U!#5Aq=z6iMKu`_{nfm-v^Sb6-mBJJIV!d19O7tUvko9i5a*zaab4JvJeq<dGJ!YbS$V{<^slA=Ai5+uy*@3v5pl`QI?@CPRUk`T!e?RUPN^-YcmklJ)uJ5PPkKNVrCcFC$&BonypVUXdg$Z8h5t(I}d1LYc%I4&R2y5#dRRN%Z*t4Ag3>!A0(25gnHGix+MRMZzqfhDz;D>#-m_m)J#54LrR*LZ89^!4lc9>s7-faJ4a%Y-7#T;W*5V$lPiDj@B@WbJCsZc70KdS1mUXfS%iX&^s@Gyiu3a=>^NYr%8d4P<;Rd0`)67-Nlp1pP;GIyIW({YJkZ(fz+HDE@K33uyt#PX9nC?DLI^P{uuAZ5>VfWVK<ujVFnZg6%dH%n<-=f)EWB>A9e5JATnnPgp8XAOjZ;jC=S#egL@6x3STZF_JR2bL)6`&%oWiqhQ4`1+MtSDRp0{0n}b2!TpP1NE_Q@Mpw_9G5nz*q*@mpj<n2CnX`F5Xc!qb&}GwFu~e1q)T2{G54;{fo6z(=edb5;%Az5ZJ|?K+h;@ycL95<tk*db(46kUKoJ-;1Y!a@{Q_El`H~n4`_U}@ZS*O8F5}<yfba-L!ULBFf;4D!gQk5IoVk}zn+JxG(UB|<e-^Z^1L;S$V3<`}#^I2RCc&!8G8uFeb@@>v5q!y+^G<dpz*(VJqNDEX4vUc8WXgRLK@^H^%BXI(bXF7>-rc_xK$_z$$lr4uXVr;0gNA`P&l_-_InKTeBL=9$C>+CT6b`Gq!~pep{f$~Hv^f?I#3~>svhg%5msA+dxXCGAamLLatC)=i^l<SgB!Fm9HqGHM+WPkZ&56>gp;?<s@=j_1h>i>>HVAO-F5-enDky$NNQ#G!m~MkOWy-crvHr*mQ9&G+D_L2Eo_NFS%LjO%Ql3JQN?~6xQmG2748HP1LX0wrh1gG+FR+qsNiM?5=@hu~=xqsKIEweAw}&k@Iy=oLY0y00Wb?v_;l@QJnN_a=Y=xjyOy!lHEr5Ei?|90+?7e0=sB(R|Bn}xazMcpIoW`QrqwiNV(8X+Ab7U8G#4yrBl${594>`x7S#4-eGr0_DY4tEcVsnh4e?5}ZiLr5veU!hi_3CA671;tt_pTYpEdzslKXwKbtLWGTNlpDia8=w%dv$x!Al1Q#q2wSGKCwICWD?J8*KTmkFFP!LMi9H0fy<ub|KE<fW+5h*nk`tCF!F%Uos!Z2uz)H+6E`01VAmIYh0k{?cwc$$LUHemfdf~OFuJ`5O5svL`?&)ra-Q5a;v+T0wQ-%0O)&KXn5ic?0Z_{u)JLA7z8C}$7Jd%cG5&&wOaz~Pb{>3L!s_Ah5Hn5ucVgK%AXP(Yx<T$q;0<d;`nw}+zBpXn-(60iSIyZ&gtGn%W4y~0LCA+8<9$zp^yZOOxU*gsiI0FWW=cf4&bh*y>uW-xWR(Y05b@vYXsx(?Y~r1asNQ=gAt}~u-Vf|Q3i(QtEJJdR8?$U!>q1V++Yc2`?tiPBkWB)n^M>-*;#<KWGb;I!0|*cYJ)**Ut4-xGK>0=RJt4sB8CZ|hgiRAnmH%W(f#MO!DactvKV4S5=!{(`VBjV8+{7qN=_PTO8YXYYo`*dlIse;t+5lKFyeU|h<Z92dI18<ozSvC~P|8&TrOe!qrr|q;LRD>%2vK%w(9{Eq_q8OE)`VAlzqD?vQ~7z~;2;1*L0a&r91dLbF%xP!r3?tByiIT?6jC+xYDJh2nsTHYhI0eM^J|hS%BSQ5zyLw>3v-S!N`?qa0l(NJ%9;DiG~n_ELHK?+4^w96fDgqAbf>rI+!1qYp1nLG%p^t9v`Po~7Uo0SAn3;g*U*<k$dmZ3N=E7@Af6g10G;GJ$?-+s-t`#ChmIKP&rN^#Wrn<1wM?&pLNx?cD~G_mK_9YJelS<)KidscaPe!C?v*~yI8`9zs`BNH33nH0y2oW>nr;-$N@)0i`MZA2Or0_73rha4d%G7%`gSy$Zo@ehG#aSea9K-m49bxJoYpS?_4qP(pMlQMGR*nS8ce0sy*INj$~EBaP!dF~ob><*_TUk<6&*q=tRaJd{ozBp`>cQsA(DRX$P;Dqd>o93;S}cRv$SZ0&oILI|5&psNEUc-9(3Q>@Av0i&4Y+{7i%;U8fS`VsPsVR9PjNx`9o{f#$TU#;);Geui;~ZU*wjtY(QW?LLGOj(VLWnmJYF0>@S}Rj@`YZT**fCE;M0N(SU{k?%$J!klv@_+XKxyH^r}wmDqy27cD}a@5gLMygpjgNm)H`^pSWH#oB>uu5?4xRhud!%qct+dR!=WqLVJ^Jwt&;N)u48-tnT7cm6;L!?7FAm+JH=BPF5nIQglI8<sbfT?T^Kq|3<UON!?Cy$2fX9Q^;xq^cs5;~?ZpSV2ovT`isR;^x&BY6-Yn<l4rQ%CyNm9E5Zcy1WC$H7GICwn~RT8dy{fa?I`3pW$o;HYF7eXI_x!m*$4uHyb6t(S(Z1WH3D#<%&9lxC}PqbGU;DmRjV0-+vK6q`!legMl$2Va`u4L>`sm06%c{01gW;CrefTJ8>qfFT7YG$M+wnp!NWfK+lc91>!*jVaoyf=eb>%R=&3^UnV)o*2enuDN#4pWcg&T9YJEy3Q3=e`f{el(`LuBk1DT;OH13{GIen>|AZ9a4nFcntmqqGqGLN08)1Ku-o^Bi;swy1@WXN^EENc;4;`hH_#SpqP7gyc`ciB(av9fGwITe)zr2Y`Gy}S-8L{v&suSE{vHt4_Ml+=!URJiq3@C)*wA}rcJ-2hxZZgddikN;+nQOOL_**|dY0Ko&7{6U%$j{2Nxo9o}EQQr?HVR2A-l!HC-icSv^4Y@ks4{;;O^WCi!RNs|pkxiec+}5>KQ4@ba(zR^1Dfskd=N{2<_N&w!>iQE%s%g28e^Ylz3f$uzN-9R=?sGE!PJ%9Sm|{v3R+mzZh#ppvz<3jWpxzZk{e?lZnG4H@cvA{I)pL{vY<QC?K3`9HKfjrOw+z|zbB2@bt1;TTOGgzcg5cuPdnzEJ63)xgE?0Ua&H2gJ4fIOd;s)Swj~M&O=G11$oYg#=G+mChP;~fG6R}s-A}MW@edWa43i9Ll^FY@K7LIQ2h{>SKdX$&NDF0k(pRe}6FzKh6etO*s1~w&Gg!t!h~2OHileG+_lEyBnL=Fcco>I6=tq4%pyaTVUrM2Sz2Sea(U~ieIR?sIs>jF>XeevR!|~LR0zB6gDE0$Ac=0<>$A8;PVy_!&B(?6ha%%;CTn08S1hNG0)|pLIA~A7NWhKtGdJKMkUSHTK%?Aa)Q-ZSST`N4LPXZ-nMM2Emro=+WDQOSJR=vR}EcqWTp|<zfX5<%l1W{KQ8*0y+7r@tDs;i+;*cg_I*|D`-RW8_&rEuk~DEa&bdC60)$6)iCAxL98b<}OI0dHjYFjjpqWX^5yR#&zphRe-wJtxoncdp#YAqvvU3A}i*X@2nk@?@LGQnPI0nngN6n*Uo$FD+0PfBC$tO@_e+m{S(Gz?C{p0g5poe!W**y-c^FXn`H|8HV}w8YbryH-{E{Hs-RVk!#mHOZ8~C;%Y5ZdaCeB=e1^?_YA7r1(+C#q)wvJmxFKi!Q~uRuauoKCu6y)0zP;uj>}r(bDDF7;#unPM6gO98@fp9;V_vP;`8WnJ-fj}oRt`X`o_E__7KS|3o2U9_B6r~L3@Jh%XzCE24QIWHWn($L5udUM5fOwPv-w)r1E)b(oLU_)b^kR-HItr-*doG)s=8m#gT>K-4io%=-abwTpw}fc?J_}T`d?ahZ4kh0oj$)mI_UAA@8s)Z1h?^g9rg$QJ<S(<M*d<{;DJiD2aQo8!vtCSTipAWU{YDaqa$Uh?31ulnR8xbP<BA8p&fFAg$^h5!`#xGULqUFRKzw8sqOxpT+%c(;V>0OM@US8M3b%e9-zFv87KhP7*<RAO~)B(8WtrvaSXlC508zrUB#d7!4o_f_nzQPGcGo;FSU+1Efl)*>VR9OT^UCs&EfcYnSl1X@=c2Z$^yrr?cDu?ui)DpGgkJ<QJksDbXBsg7NUx!+AQ_(cu(ZXT%NusfgA>M*Rjj{tlP~5)D+OjoK$ZcXBq@AJwMGHB67?EWBEJ3*?hmDfAI9%zx>kN6%GSFESR?&fxX*;*g}PcB_u^zusPh0iWw-0#@3P?nlyzP`K$McLZv_j*~M`I14Z3*r{hHp`f>98l;7w6G1Ro=qtTANT^0dcc)h)w&ix75N7@#8sf19rNb!{Cz@231<#k~+62~H1}|cOjx%PV`ej@g48?1i^0wSrms54sZItUfzijG>ix*iQjF;9Wm-&>x@5ELwSFfiWO~zMHPBE}8Wy*E%`5FqX5Ln!(owH8n{lQTY?E*s?I#So;%vm1VM?S=BZ>7iM9`#bG4WGEPC##nqsAqFpj*`f=#&UmEeALI%h+@3(;n=J!-*m)RnKQeKP?F-i#B5Gv|C;s8+Er&v9x=&zw1|FVC0W*u$NN*z{5PNvdW_uy7R&<KOf;G(XxW1ios{wj#;XxcskVzjpTD1uBj%oG8dzIn9=CSX*&BpyGd}n&#?jJPu2*j<Ev+FL1tbc<+h8csn$Q>AUddLgB;@dJuAzrOFJQw!yune$RG0{di+g<r-cU2zTm$HO&m*geV2hc*=pa<SO%Bn;1Cjenj*WzB7OwmW@?M)<OA|7Rss8=7nm(F3l)JqzG`^M9V?b#_D6`hhuvJ81;)+X-rG*7B1u?Zp48`4f1z@k=05Q=K1YYB{yz<G7eG%K`&F4JOkLxPZ@fDL^Mcy1Tk~y|EtX9xC4?SDv9z)Ym#nQ!cOl8ZnvEy>W%eSAf>(^%D<zQt8F%EIC2DROIQjg)HA-H|p6Vt{8A;)bIj1jR1V2@>ZKe_V@Fn~*USXP7n5$z?|eIc4B^$6Z0ikUj^bvGtZRAI`sR>pZRK-l+oJxB-1e$*gwX(<r17=Mcn%iX<Xu0jNtWZ3Kn**bN_kAAkfD5{1g_sMOf8d#45YG~sCrWz?`h!`&%cq^+4^8x;t7UR&tHmHt8#SGPBQ$1)u>_+;X2pqhkA;bmQO1bJ$tx70h-7e|f-|RJX|LfC~01s;C?WPr1VI4!Lt;C9fKp%~moDv~nXxoYz+FB*;6b;2LZrcmpeM~eBXSe7v(}&e04gl4HV5+0AZtZ<AhoH*%aX7^&)G+VlVM{YOr$@o-cjqDE1!Z6iCx*Yof}AAh7$*0Uk?*|+x*lF}c;;ayutX05Jz)3(Awv=8fk7P*DC3AT(R}Jk9=$_|n2Hk}<9n1+ttYq^1vS8yJHgn?kv%9Ol=*9E_0`QvxO28?YKQ>$0){=zb_xqWN7E**X9!z~O0rqtSFvBX%(atS*@to49()TNB@5U9lPFx|(FBku{B8Zn4fa~8(!zU?Q74HHM9Vu>G)IV}i!A$zeF55ty`^PY(P*~QQuZAOpvFThGq0v$5=2Q!6VyTC7X?ng`Y|OOO_Sn7w;2)hF*k$oB0CI(6`WJLftTNrn&9$Yg69$yuWNwZ_^GXm@C)G7YeFe9eo}Z|K1~SGp5`1U3#Db5MB9Jw{BOK!{M*%zJXyJ5V7NKx*&A&fKFqYKT-#6_X#0d4adez(!6eE>;o%)CFa}*;o>P_w9`PttDd#ERO?9v)kJr;|#{^$_8JQ%CQNA7SO_a<@dWTYZR~(i3k|dYDIBLzi%SxXp!I8RqQ19`3&BU_-IQdoDk_*;<bR_~+otKUNI-C?Vg}YX+f&AmT7MWL|q<;Du_wo;`xyFNIL#{ZXS1hPJ#MCV~su$jM%hMI3DKFREdeY>kx977~N}3G3Z0S@B%LWe)Wo<ru)mP-~*sR}Gbwi>NP)+<^xnZ&9P5x1dY5Ko=HT2vDD(V(?3Ou89P2ilVXpZd!<0;`C3_;}*#irads$6PLNVF(o8XbMxr+~MW>jpC7)hM`&{H!odcsdE->nX744TA6@8^%drdW~~HsXG(N^lUE;!O*Wi-TPCw->SbtB0?^y2Pq3H1ZpjFBTw)J)r;CoJ~9(>Nh~Pct98)Kf?3gJT@W4e1l&PWt+s8GSUm$>s|<RN!Ce#C%F$3ug3#CNi}tz=E&?_vc_S<EYZm-R&aR4R?X`AS%^>fH)xe{!J-doT<6uUTnizHKB$6L7>^pO_iNDYcT2($r56AwaG$fH|4fC$}^@^inCSaqChu;TeSK*YSH%5>n*f{>BO_+w!z!*~m><RJell7U|Y-JMfra?w*G)4d+WTfC2e3yxY;OiINv80@niSP7!9_*u9#efmu+>M8Q4=4oe?$(MSCO<5F|K%wLLgXH3@&uvQ^Z6u7K<io@V>OTP*au2*6M{Lzcd=y^Oia<?eYCxnmkSN~AWBHd-yQ@#04p>!bVyIwVKrK!tX~||xoiF(z!54`sB8YZkl@h}QEk%W*<^a5=)}whL754QF1Dis9E&u<N0Na2E%W-6nI|g$y`6%bq2w`J7Qw4M%YB4yjC{r*KQvB&!9?7m;BuHJ0w}V8o)t(`IJTIrCX{JD06(I(_0X4rA}qFxrGoW_pG<%bF;L0Gsm`-l0-`U}UuIQ!IQqdojs3@tc1DQvDq!;xc~j9pU#A7;%q7MN0s)m;as-V!1@c@#r-VdT;$oZ=E)o^SI48(z(K*t+x$#1$&@49SV53-*C2&9`Face_MB6PpAt}TFkWX-LWG}*skW#QeFe6Eneco?#{W>BM9NzsZ#i~zrXH?zGkSQ6KwGUNpzZT}h%*{Gl5`v321hMXKjA<Vxw7PCA^yxy^uLpuu;kpkR3s<_F==d^evqL%6GpiNhb@=kZp?PB4WnlG4U^@2d$CoMX&5OkCh73-O#0{~GiEx6Z+?A-LL$Gn~NAijy0#bty79pb$p~+NSH}Dy;B}Bvb*R*=aw8t}KTKTVRV-ppMB#tEU>V+7~g5K+}A=QcNS_Ezu8BJ{^U8c(=v?@qE1PTfxTXE_XvgYtzCNKqD*1rfYc1(Xgo{6L!I?U8k8OyHc5oBztjU?$jECSHQB682$gExFwesRGIUNGsKT*y5{43AurX;O4W@hW_64cBM_9R0X%eaZr}VdOof%i6A`c#sFnCXJ3+9>_vkcs0##o8EgeT(bCpnLF8P(VGg&>WwuQB5r6BaOHx##%_^yEW*<!st>55pXj=5)E0;VQtx*&EPoyVCRBnBDE!QqfF(mDL;=1;nwBrYA<*?n!d!KJ3FZnx@uOdY^lA26RUe`xySk$|G$4niEuNqo$3i+Z33jGuh{y%~2rl@Zpy5aY<X=6)6sauon0LPxx;DVuCy<4yqCi#HD65q831`#{(-M^@&3Q!K8Ji&+u<7pEbxz;AwLojN%FUX4&Clo4jBQAZ($=m<#4R<~1-wb|66w{oz?))c1v(i-)0>R6q(ob=d5SbC!o7+$Z)!UFJNFG<x%9sB1eyH|_V^A3JLRuk+MYjkJPHy?2LA8b6g?+7;zU9qN>@zFC5vGp4Cu~vg@oU11sizv6MfjZ4^gwl48>MDJ5$}ZEGvzoo3~(Ia){;Hfu+wt&<|(G>QTdU+zpX-aRoHS3UAR0k<Yd6;;H5r{M2~+u*5=#$)J>-Ggk3Y?TonsTcFeB4bks_xb9|gb;0BN78rnRo?2}AdLAgr4SahLJD5ZRMJIwJhfz3h1}N?jdc5DE^jU2yuE*0gr<tACxeF|K>H+;n1KOJ497phQxH-(gGw=*LKQ5Hxx*U$?U{X4cWsZ-66mh2gglmlH7)C1-zIAF1=w4!aH0r1wUJ|a{Nv4z{zc+USNWDwquxJ^02$})L0m=cs9X0ola5dIm{CDdwxKq;}M}FRtq03&_%8?cBV>wlNv1X1xn@nxce9&-X8z$(`HTpp#VO(^;{$2KH`1>;J#r7J3@9&*i+kmo)ZCYT?%~JNJl8F#LKq?;}>D}kHS@5_zfl{CIR?-9;a)j9PFbLU~sn4IuFf;s?OorX(EXWl9{$4dLoHH3BwaJ9ousV9N^!&7oAGQj=(l)J9Q;+af-s1fvNu_MkNYg=nawW4{d_@jGfCBqB!x2_l_^7XO)r7>Xys}Eb`FA_H@SV3NnU$lA4PQo!<aQ^s3a4qBrfL7Rf{6km2b=~HUSbMMA)}B?6mH0_8SLuAZT5{A{=cLg|KGCAeDa`E?k%WPPzF2Y(eltgO4v+6#-g$d3`oCpSA=dUCCi-i@-F7%tVH6&NWnXd>$2TFDemvjl2yfyx2vFm7`R_M!xvU~z~iGw$d5Dr-J#@Yf+92QxKif9U^zRW$08jHzV~o@I~D~8&Wf^<mt>D_N|I!G+sfPqbl$5-Cq{R<uG^+b%F+0lwHA@75DQ6U0LVU32G9lwfkt42JTg(m0q1FIp}bHAN?$g&cy;_KG&u|{)-)|fc1_c?i%Yp28SaObReU}li%h3yo|NeDGs7{u@Ao!zt9Nn?pDH1dU|2TJp2%i1T2%EvQGh@knkFMMo{V!31Ok{0CltL~##eb+^FwF!*Y1P50$JF}*Pc@)v^C4Ss7uo<+SDjU9&=g(oA*7C#hYTUp29#Q8sfHUs%+N1PDm&O1k_=IR8<{lc9<Wp!;BQ}q8UZ@SR$p(RZ1>gW_=l_nxYCyN2nC47kDGpWHCn~_*nENPsIif=gHTUjPlyb<UKC&6w3A-*X0Kfk*>@+LOOvnNy>32;wIvFaJEjynHe?@s&@1;H<_e-GHgC>r2q$4JhCj?A{V*LSsGHQS0yQO(uCK(#=X#HEnh8yt5t`WH{iOEE-%X&7?{^25|3lHFnerXE1Z<6X!+=y@ZzbWGoyd&YK}?(kS64kk`j{WDEcN5vsy-HnV47}U9zHEh+|Py`_rNV`V@a5bc;$;+@c6lG#v-j?59g%anAya3?h_%`0U{Dv2BTq-gbfVJrsRT0gnxg?^j~_Fb@GBK2j(&QC#&(^gVZCot#Y53W=%Pg#(Ai<zz-A`Zf+I(mCgxAgmS*>=#GKe!-ZWrDY+ZPpZf(jQ_fwyF<r&xUm7Pgd&p60UA3lRtW}%1`U=C3&ab}5NEPLKsr8p#;BsPfw^$Ft_-mVFNXf=*@QxI)jKc;ME-u4>MAqruk!l6_L;=1Q7kBy3&M-7c+HPL3q$MMqNq$J3KNUx{jx$DtyPXKL*szQBbKFrB6@{nWur2sj}J@-M@D0V#>0mKmy698a=1GnIvJM12EiPc?^1nz8%B=Y;mj|OGNe1-@r~QzL{5gi!_G^NB;(<zs7wSd9S+g6RJEfV861?OL!;3jW5-t6HZ(FCm+fOC0S<TV+04wkyCKku;Bj;XYE$8akR3Z0&yOT!6WVCjBg96dSxVNGd3D6131ulEbTvh%rX)Jt$r382;uo)9&AKX6v$bwW0fv7TEZ{&=;6Mn`A#4e*$RKo_U{#2GMW`Quunyu!dBMkG)C@N0VE-*%2AoRpCHw?Z+cA(;jB!U`oj?QU%UTgku=g`VDA&1Fks$eF^5tU}f49rnP{NlVIwaVOMfmWN^2)$y*w8Rw(;tobbVb{yg}V2q=s8aoRiJEAc#?HuN&z`hf<%FZbl;9G9m-w*Zst{%3uTNE>q}zZPr8hcTVcfA6$-$Xu^*JoQQhGS@cBFuneN!2kpgfhIN+Qb=1ERIg*!u-3y8raM)jKVF)vz{5+JFPgmgYhBh1r~enN`zWSMBXIUj~XCz)7SCegDn59Gp0YJ!^;sH74I&P19gE&yp%x%nB9u|%HpBO;)K28V=79S$N&w2Gc9p&c|vY%`=63B=-)(($H;^q7U)3aR6nlyy-}ohvI!fizVKlvyf;M2ZKAO-4ut2kXK*A<@|Yfmjy;ysE;w;K{-9p>k#*fayr!V#7lQggZ4CmzcppWvT}yyf;bfWt>fCq#ku49#Hf`LY~g8gaUzd(okN?6HQODtcvBQX^ryXy%P~4PSkbqri@k22s}yC(@<ze(d@V|_U?1s?^Wzlxpq5hOWhPo70AAucgJP(h~6H&E%)Z_9M%1=-ZqYHUXLs<MY(pLT`GvTnK{Fj;U$-atNYU%6~2DP53(8}dl-E7$%*Fko+~=32j4>-6^S;{V;9>!x7CCt(e_MO8gZJl0;Q^`boy3r00;;GlP~}j7Lv&1;dnS0jizxDM}8zh$IwWSM2bS^P<a%YqF4rJj5CNp03<*_7;FLnieYP`3&mz^Y!@F{uVZqNJ7vwrfV{6~Z6!pgS7cvl8uUC6%4D2Cp5DS}ZRP#lCrsu0D$#RV_<6!*LpLH=R-Y{*E;6GV!htzIzbx)YkaWS=|4YrPzCyFpk`t@CII<`{9moytQGI5V#29Euo~U6cmOJ3@&aY<H@r5l2rLhnHEm8eLB9+g7YKb+ZwX0nHBV%XTHK}Gu##C#3B*lorV=<KHRn!X=C}WnD)`h2Oi^)dxHWtkh0?G;{xV0L*pSF0+YTCC@?iCXR2;b=8Z3x(uqMgc4tn2juh1tyf@1Hd*<^ZT=(cKse+PHYUC7nb`I3=A2-r^YeR5I)s4BWA(<ihjPfn-TO0YcaWKScT5WLG}*YkZoeSsVosUVb`{<%L#r!~qe~Qis!fksHv0r;^7ZR^f#@ielD(=_b$ByUy_}@KQelQtme<#l5Ij^hJp$VPZy(V3vxm^4G<2DnF_In#`?Bm}BMKl(Kfo;-PKoei#s*t-%wGi!_*mx-koi4rP%Tw5xv*?M`*INSRMVUY~9>8ezoELMWZEYB(8k(;8p_=x+LIoTne{RSm--Qm(~4iyuAIoe|C4a+{?!DBl#4)in53CSLE?UW#_!kAIn|mM}B%Kd_Kb++H3(_9|u0>R>B`B$A_fQRFO!+}oOZ`ttmMq}cq4M8VHQ)`xx|l5$Ky&YO+)Bu3m?>a6s>c=yFzqBi!HSLh+CFGU5XbgK@KhUJvSqEl?vgLNx)RU8Cd353;ImXyX4r+5AZXO`uMNX|HDYE0ebTzZ<68_wyE$Q2o|c27KhL%xc%j)`zE6yYn<(Oc|dpPrGj_*IlfxWu*V?2Ij1r563B=+{A|X(g_#vsq5UJ}@o=Ah9jK=%A8HuA%LD*U{y5%9ft6bP6G8oVn_H+f`1*HF0WW_Y0(6_3KYx^6XY^Q8>8({tC$FOo7Vvxd{dK`+1+!nuxD8<`eU^<5Wg%$6$zF7<{pcq9LL<CZGftW>Xu*6`R3etLV$GZlXVy;xk8Oj8#$0S_zZ^bJ;V@vPU~ej%PHdeUWE9NVWG;-N06C0~mp-5=H3inS#7<mY}j=X6m(G%c(?^zEW66HZR}=Da##8Cl%rnOc9fng^?{|$waEUBCVhsuodAGx?vY<;K%n@<024KELJeC^_qO}=K0^n0ML~p*kX4lTlzHgX1CH6&5DgT;$L$_v{HIgRg8^Bo*}e0S_bLUZ;8#ZxDK8m1NFNw|KUj(w>Vo`Bmy8<C*%xCx#SmG0f#l;l-x>>`)^K`c>%qYcP$pB=+~MN(U6|MSCC4Y!_xclKuj3I5YJI?XT#(m1>)!4T_BEY`_$rpALn()SQQB|kb`02HlJV?F;NZMwv_PFMYp*af+FLM!Gud|{Rk@UaTSqe6F@pb%1EoB&CSm*7L~Hwfz^8AO!=3=vFVn@sOfoO^4}*K&-Rd!tv6{<#pAgu&FQI^kr@Z?hr5M0a6?7Pn;heAz){~Urws#DWK<eXCbP0-1NwH;VRqY-YwPM~+wLNGX_hFmQZbK<>q|jM+7H?qRz2qWvM{A4>Aa6X%yoPF)D8Vz{pibtt611PfVB&#qTB#=hmRJ0{l%S|EH2v*BIx3AyTeS4q`VAHPdWTj<#5B$WdK0(Z0e`wzjtzLliZO-)M}^Xfos);^JKrp5|2-WPO;oi9#5#&mxAz>3E(3Sf#7Bzn3j;8ITv|>DH%c>Wo>E*9??W8HhY`BlJXfeS>n{R0@opvXHYRc5nt3iDyD{r1~areOY9SUri{X<%RZyG#!2@yPJA=N3e#q?#MEy{4yGO;t`A(x#Kfl1-JZ(T#6R0%|5kM<Lu^dU12WSQ!>+1;h;nY>AQ;Lm=z-*Wk%k8_B%winU^fBC*NTp(E(mwkGsxR-Vl4(cd7m1X2IMZgA{kXKQx+>kc;>v};gsAe1$)9=7S;t8#@U4&3o4}Z2?;<cV+2$x#N+Z{w{q)u48x}@VOq)3gh8lfPiGB@&Lr|8ik0!_Z}2CAzg8;#)w#XMfzD^DL%7~(t$wieDafh)G~JVYYU8537(4f~6Dmi{OMmc2+bPmVaqy{EZ5*|2f966dwNu@!r)vOJLANoNyTH8MG2KCvpFa98{8-(Gzs8}083Maa`!|4b%>zIR9A{mfJAmqiknX(IdQ)FDJRIlBZ9Lp)+qxfNkOO=tpUm(H?zVk&d_m)_l=#|N_3}q}w0DSGv~!?T##Tsxz57(f*vsw-&xIKZ55RD1429WcrIO&YFc4^oA+1y}rTc%9;)i-x3yrr=p7A-CMM?`TvGI`*F+~0P7jK~WJu$?L$wsCyqHK%RvrPdhw!$EGA5nH@+4euqtOe<->m_z#6{hE4&Qf{I%0!EC6H1O4?}pyh#H?#hc7ac6;8F*F8p))(bn~NTEb6lxw`0!&3~o3%6V_q`_TIt!#2yhfHD-%88J1zE!G3O_3BicpTP?18+KJ6axU(pKyD5smyHaYX*a`2lHx70x^b#gmt!eb;Q=`x&rqcJsSfyPbP^gA%#a(6cDV6Z3T6KZtCpoBp5Qd3xsHquEn+`7P0F7UZQV5D!Sv!+5iY@dK!GL@;)l`+5rK_@s5EftIkpkvUWTq{2D&&NatKsF5!Mjv$0td-os9QG&r$9mOfG9khOa`BZZ4{=V{2qesPiTxGWtiDc1Jme4fBkUsGFRbCary`}_JK_$l*1`s8lZoo@4uNR>kcZ5cc~`mRA9{xV!?#sP=8O*b8$cPT>H2Zm0B{d^b<L^HkSad%Crw=*-DNLX`DE?Ywd~UzZNoi_34l$TTgUUPxqp$ibRYrPdqwRedWg-t8HqUFE?P(s4?0^rk6|%cw>9DX;>q60(#GG;Q&#~fqykL6{2-W15H<yun)u+{C{x)I_us$xv>t;`JBKR3O0%HrXx%WC{v8H!XZ)jaaSV0nl8A>JVtTd{P@UmCp1vljU(z10bk0NOt$y{l!G#$Kz|{?Jgkz4zxLBSFC;-));elTvTUrPAh9xw4*8a7i%I^7NpI*n#wsX%X$QflQrgx;0`BW7aTZy<H)5U>-(lt<KHd1$z+v7sg?zm|>?$`BrY^!vVn+tXKgh7_K3m3{AtM?fpMzYzffOYXGl#p;*9n&&VbR!<%CpJgh$3#jQSm##UsjoRnPgZZKzhtD))+49%y*R<qh7ng)1;enueeufFA5~O<IFi!EWyO}E4fts#a94&$}e5|+|WlhKNjniFJ#a|Iw|D6sAw%r{}5#%!%Ut$CRpvRG~uCFF^*cjRtYu@F;_Y$BtWqu^0OS=dp3ccMy3j!1F%k*Fd8rpgj?Wox}nD4&6$6&KZM<C$reO+4n=5ji*wvpvt2}Q=tV6#&MZ;l!HCW9gI?orVq_q9??U%h?c$mi(O_azI>&&5a~Aim<VjJLyg+9zEmUYo5?}oe0jqE{P{Zx%01dq1W&m;3rKi+bcyhC7akH|{-c{-=LTQf6@RWj)i0&2Y?lyvpS~4JfaL40d+u=dhrBAXRPOijb6CZC9w6^)lY$RwY-I&AF9IqNaoxti?fr|P{zJA6}2rk0d&jvnW;s))wd)Qae;)C)1$>SYHw<pr}lBR5xPcRN+bl}T>g`x`mh*i-8A)49oW@Tr(HujsFy_=kUFm1NY%Y4|*YW(w9qyzp3MjAPe1P|wF=1~C}fV&WxImQgEHs3o-A&7My1?{}9tSB@;zfhvuK(V(G?l2&7r$>F#e+;EtR>7DnoMPUu<Ns7d^uVh<<Z%(q&iKCcv^qVP?Kh8K$|XmuIF8n}kn5=3qdq$MqpUysc#YUgPoR0yb=|_72jKF>r^Eq0vzFeaRz6Nor4k?2>!l*4cgPIu4k2Tli`S8Cc2can>;*Seg|<#(Ta0L25zXXrz_`a!%0Gw^3JB|5PO)*lN-#?jb*Gf<WNN3(uLAM_>Zr*zo|s|sHF7zs<JUi8AP?dh>g%e=YV=XWSV}+1t52hzk?-@}C?DL<%!5T}<Jdz|nbVJ}x2SCaf!!H`6E}Ioi?eq)wh{2XYm!qFo>bV_5`@6uz_40N*b2hK1YSU@l$MCq2|52e){wuK0*OlXem3+Nfw4#^M`%`5<R2|bb^$s%<yq)bECzZ)+>63(VGKz`Asl>JwL*}{XbY{F{MmyC0BK5~1u~4DZh*OxvT|gq+DaO+6_%ElXvO;xA*M4rRLcoN^azPh|4<N3?a(EfYO#-!&q0*z5CLyR$qAyTW33YBp5f&Y)a%!|NuXwDP&;k&s^YS|t02W!XF8(+5`?Q+1|}Fx85_c>Xe<n<57ORQJzF7c@vcrSMCOZWxq@Mcs$0wt^Afd(@55YdH^E=?E*akQt1#R6i7>7XEix8~o>K=b>n$oKDNYeqRNJAlMwe?d;Xi_wR*xVpJMbh#IqC6Od4)JS9q4om&K}V<QtS)Vy|eaWf+U({$;*{wVc>OG!6?r(Jy%Zt^+I7THwMk8dRo;^gC%JGOL7^zi8uws$NOhw8jS7o0}R`K1cDeVJt>ANsHJs|A9CrTYJ6f#-NG<3T1aT6@+8j#a{a_^gmS3+0IB2i?!Au!9~?L-D6akZpm*Z-;q=}mixp?DdNxIM{&En!zN}m6m+eCHU7TSg`TxRy2GJz!e#)3;<uFJ=$3wB8SzJ{e>n0O?ah1jL+aQTNKnI0DJI3<Be^Rh;KnoY5jl<Ro&`W`X1!EnDjeV1V#hv#YY6A;B4x5XSfnlC(1yI+Di`6CYQtJ1Sf@IO$_lja>kbz#f>T=LtJrO`PTy-auJ|czjdE<F1#t+Gl)PG@>=23vjo{<+?7H<=&ipxc}ghtkc>2|?;dh{9nxEIxBI<qo^Swv6Tcw+g186=RIotv76qX<UJY{uzSLBm-FqdG0`!IPvKkn$P}g<<Mt>iH(q>mvtQWs%=@=&Pj5Xc?<%2eVRQz^dCshIxMLZx-TFJZ2Zm^Y0UJ*!j0JvU+XZSUKq`uVD~hWj*B?Zrq>i3$w4wlqUTksvbMa`P*46qI*c}nFubN$dNA+E3(&FU1*WdJ#uE+m-RUL+cGB8P^EoS5JeYlEq3RlFB53c!&VRVCkO;r!*XJ7<%{SL2fWeWUwib^6LTT%@K~!8=X+8zM=(tbfoD_@sqqeIE+1Lv<+R*!=}E1WWDh*e=9*NcN(2Qxml*OW3Qo{<_insB{h!Ovn9~<ziAaD|LlIAZmd7mcHFwSawnipEqk4^l0+opGkGlF8_dFfF?)2O<qS#mPJ~Q@-6$A8dR><r&tQ`|^Ht2-$cSblAgbiq=jrx`D%ofeKVx)!P6m{gyQTr1-MwE+y9^>JN(bbtrKyi39hAV!lM1rdT9tiCU0-Z#4fnqXhe6i^0AsR3xC?|CADAa@!;J8sW*SA`PlNMd3dL7PuiEE$~0|iVZIH5Ut`kYm8YO9FvcAJ<`JbVrm#Q1u1S!4jlPit0QS7!&5ZQxl@!;XX_{F}iEVYq3q?Yg<E1(HM1#UH+dxiR54B7@MPSJn=Y7%*=jz!a3U;Sc4pJTB-w?RII-vKzIi2Lj_Kjm327LO<np;)Ev*9G|3js;@#Pwfv4xNF`Pw4bZD(-u#X@5idYps&)f!wOqX8;r}pVJS)%cV%Uq0Uai%~IO?Y*{;jIzoW1RDj8WTW*EMx<UfSz{5^>Qf8=kGS>_Ge(<I{3Z-Jd{7yHfU4!Hcsik>I#^(}@vaJ1S{GrB|~UewNSNVTSlvUEJAhh(sg^9$8Ypy66Lh;pKMisbkM+s3w7yEO)dMC%#LKh1^m+@Ir%u127cph)Y=l<+Pr^z=CbF-E|8=D<X;VbN2*T^G%EI6N@E&&XQOc2-N$%X3`l__fG+}WGzL8(egGNX!(br-B{Rbsc52DnSZ=9Re2URXwgV#V54XS$N-K;z;vPBNoYLlqbGo}m616$ey*|7Lfm7u8U}0PzcWN;Z>+(Bk!3FA9#vc1^7G)K=68Cm0$5EY><M|x%9xE{VHKqVO=LOLt383v+?gLd2bV+<D=aH{U#&Iv-S_>f&~&s3+R}pLT}=jlVw>j>1zs{Kt$*WpwBt;XOcn2v=D$fby(~Cb&_nkw_lI?A1;a_D>vR$p$@T}Ll9FH%WKJ0Kz(1t}L5a7t*r9Jw*dCI!eJGAmJAIEf2ZslzP2V+#S4uNJrdt<rerH3ERLMx)fWYrZsz1_TC}C_0yL4BUe$$TAMxQ7#&{Orp!`*o;Fsl(lSlj<j$YE6kCD9PNmRy$NaWcmWwA_STO`1Dh3y;YTlh#{)v>#(uYFKcUZCeP<?J-i|%|iPk9g1Zufs7^V0*cCj6aBR+uMj#LaP>cp!UP7;ul#2x*Wq;ZyAp7MGoQXw4_I+5E$sPa;*s<N0jJPV!Erg!YErZj3$8~yBUgMt;aCv#p*pp!HExl(PbpK<W1^~teaEJ{I&#8;{`somvo0HiAbsW)2OUYP@QJ$Wbm9_X;TjLi$Ej4CE0gl0=7;y$Waa2?CgOxc)FA@ChFTWctFRkFc=a+9Daa1MREI>Ycw^|Y@KmvK-toWjub)kdc`L}X4QZI64iqHbKp>Mv#k8B6@{bI!0e4TQ%C|r9o)0-#CqA0EOsCY;B&*Ipz*j<IAYAt<6ianH1RzuXH-RoKs7xq%Ua+I^=`EeQ4Buz5R7>2@S~pRXk)(|xw7~m3x@wkJ@og|i!8nw=_zjJGHRA__iBGVaKZ2?>u2T+;0<Y%Mt3I;tCzYZCay}G)G<%sH(2*p6!AyU}6nvfNI{#Z%sk81+?MeaW8%JewE=(?1FYif*)NF@oz)`W1g3|gyxZ<USY1B|V=c5mn#H@Tz9L08iZ5y;8t3U;*l#K#cJ+ZxnZqgibR*3Ls_g6nID1$(e#iP0mMvd)^S%G1vKVN()Pq6xNlr@loLG@B~DHiX66RYbCe~<Z9F>0Iz|7jffB|N_p$dnGLwaH>kmZOa(v6rwL5Bkm(86`7&0<f(Lyovp`=HTtAgr&2@1D%l-9cZ+X^1dR@gq^<d5v)^FjPkUAC`h>G_7|ag%H9d`mJo#jt?N%#OK*)cl1RvC0)@-{o*nS{p4`J){EQeeWli)<3j?G!jwmUR87xx%g)QtEJ7Zwd&ID6LQFRD_R)UpblR;yxrh=(Ws}}s=^Mf3#`Y~ex7D&u+jgNXO$#X)Bxo4QObU7NZ{<0p=FrYT!EJTPlvv$q|OvY<Mf5EAK`Z>!&{+Xp#nzos(1wTKnBCrjM-TJ9f6AV#+5*R`QKpv3N7$-esRn}RJA-$~pFgw`tJ`JGXs^_zk0XHYD+9e?V`uR}P-nFRb2o-4*COEfrq5x~0AC0G)jMbbd2o%XnfZL`uSRA5zGsh)(>?e9GUfG5qa?f3o6VNw}O~Z^P5ZbhYR`6owouq1<$y}{o>Kd$l0T<>1i#-HJm#{@+uCh3e0bI~#Cce^IH}d$OKs_zkt8}2W%rm$z_1=O+eh-}iMr0>jh6mZIe$U;mU9FVh*+_2)0Jx?}LG6Hxpfi9q7S4<iaT_G7=w&UAW&9V#K!!AbaCE0}<%l2+d_{dd5tCa(`y!euL-rf7#2MZxu;o==g>V7X`Jw?Rf-c64j4!u<4z&;pBthf=uQn<+4+JoB9bKCz;qAj%ZD90(rU~PZbO+Cl9JlAlnF_|eEAQZB>3z7-`7rp&ztVMA@@V&oj>$K!XP_d|Wc4cEJzCPa;tiI)Pg7`37>_SGONnaEpgFG4o2}Ie$4TBv)ybvo_%J-~nqfFcK%w7C)t!!8l;LqRWw##|{012h?(1s;$qLd5Zn-Hvz{lbF`@z}4Qj6iFGyn<(=XaL!ON=?@`XwG?HruWeCAx=sVWylAduDJjW0QVG#<0!hpVl2Uoy3?MMao1h(^lQp<j3>to4}%?^GV~2IrdOYV`sosh3v~!-91%02VWsk7nK{|JnX31f^yZ?`J+Zly~@dgWvi)%zu>AfE<VjM^IuF$o$%SPFqh&9ei+qLP+7LqOtqj9QiimiJ#e<6eAImZAte8jC_@d=ZynUC)s4pJj0AH_)uS=2sHV!YlV=sJoMC)pt~<(AEPe3gR+R@=iUVEMHXs>6pxdUe(^-h#Q}QRAhT6L!EHZbR&G8%Sjt-9n!Z#B{^Mfjn-TJCwMCQ-Xbo*Aa8<^UPg)Lv`IE%Jnfh58){z|IYifPu37CXu56ax-waNe;xxwD$;tyH?~brY_R>Y&mdfCRh~xuZRiSQRJm4({13Nih_<{P(mASbu}qtX~Z;D)&662)RfTrt881`$S)!h!j?q?6g2+B&?MZfZhO*05EL^L9vI99ME2n(Jn;fCEEc&Afur#{V**1?)RsJ;AO@J&4m77s-Lj2mAxz)@NMZWpPdSj*|B8YNg{f(q~B}B)8j(H{wgH_?;l^dxnt0Jz)yU;)k}0_iDaVkWZdiiQX!SBzZF4kgW@J_%Lx2ijHDuo{1D(EqVI`J{lI8;0<F_O_)8$Pts9Ra-5@lQOxyvfAQ{j_>bUgg;s5Z1^q4N*D>3L@G^@Ij19m1XX?GHc3)t?>BbM3@ar+Y+mH?f7Gxe=G(mt9Guld5z#{9jNjdI3yDnuW_{#WqW)dxfEmPsrT)Xl3J;i;Puor{D7zOp$V``v~>V4LV_T8}Xbq>DPHVdExeWF_!Q7SkBEvCLCo3f<PYBI^MSyE+3n7h-44MKBt%0fO9UKBGiKE}sBlEAW-){PIJYS6}B@m|t~~FoaY97)j(-vpFZzy8uJ%Z=GM86_RV3%qONn`U)D{#EC6+YuB}l{Z_jd%z^Vk&vAXW*9zP5Qj)UvhRNw`H?;crrD<LJGmwgx)7BY~gSPtbW}zI{SC$7tvWcV&g?<#8H<OWC;`rcjp|Zdf+cJZL=&{+FP#BVA#*L<<2h~f81K7miD%x!kF<WW3qVnIx<&y8w=q`Z;^&bbUCBk11gU+121-Ckh>r2glNU8Fv{qjPg2!QGK@~5;4+19*w$w;J?1E4FO!<V(f4kr#~viFt8BfJ+w(ZUk$4K0nm**zenwGmowmgNyAM?$fk7gF!<lCE|^Seg8#TP8qujms!pRy0t8QcxQF>GAy(+n3aCH>lO!Ek&UB@FO~du!U#22rsE8V={o}X_$0}lQz1kmM$sL>*6R!NqdO<c9+3dur3?2m3I+2<=zy#)To;=GoTL|ABKo=E&jrVQaGB>m3o>h*c<B{a!R<75AGNN4sDWpn*&?lUu3LjqM>=mP(hW@sj<J6oUUI6hezd$lOOMQ#ikQ$BBvU9k=69nmLA3TYI}A1LQNgY5WH^I(6`HQ=7!5T#8`+ys{RE-LMPEq4;eTB-HV6TEC=O9l7pY$cU{d9<1Ycn;2R<R64LKS=j1SveCdJD5YHY;JB24q#L8A=_5nPGo4u_v%)*)^vP^oa@GGFh7G$;u1(|gGdF4+|2bP~Fm7NWLU7sXK&}?7<HD8tiGh6SH9nrvkPzg>8VOg^u7v?J9-6NGMjaq1Oje_~~%#uQW?wf~o1P$DY8>sk#1OR2Tm48c!<F3v<FkVxOZU<Si5c*E()`np+>8&lKWCmOtq@+NLz;RX<rW6C1lLIE{J93@W)Y_48_`MSW<z>NUS4PlQ<XUE95Z|dmq<Ne}T`1jOP1B`I5qv>1po;zB)P$J}-UvQ7s+NV2vwC-EnNVWStVSn2HP9lkc#&DIGnp)!rjdCd$K&5kK=Hpj-A!)8iu&VI(+?8aHhtU_>F!-b-kFvxC>Ogn^f^Ts(J*3;1Dfk<RNHfz6rd*bY^8=MNszN!@6ZK0>WY&;CLcwd(GFGB-L1)IPI8+&(uL1>D41CMn{r6cD4y(+)|lJb!J7R=fwZdw>MBR$$4QK?M$%?!Ceovdv;kj*=<ZWQonTn?>U-xw;-<wPr3`pBx1qD#bZtazpB%@eY^zZi4rJ=rk-aVdnH4VfVW+*Dg4MuC#|$h-uH1VJ;XJkR1oNd<qfh0Wfz&B_rF3`yobEFzp)0a5{2qet5&(Tf5;kT=F1q5I$T0R*+SH_gML$4#tw2CN;~RecqXC>nLb+xyySy^hO^IM`^as@lSUOcFl+_vs4n~u%wlCem411Mw35HZtMxAVN^Fw58QJnMB<f*1}H4jo$&N@7<INq5WKXIKPBF2P@;Gi&RO_aKNx+~buXt76<Zi>S=5S?NQo=G)$hlNgw56;nw1x&4@#TlWWQF3QS|7S81K1M$LqTV<q4#)BhC!yz9Iq!!WN~pXtKG`EM@FHeqV=mfZQwLR&=Dor$ZB3!FpgO`6pFr@*RA_=y_<0gqtp5c%$nioC2pJedDU5~$7mx~P1sZabrvItFBU6wVy<OXR6!)ErG)XV8kGK*1g&`yz(N8)m`UhGR&6Wb?LnZk#hNhoHWA4JT{+D-s1i)CeMkqjzW@1r9ycC<mv7nrUfTY>>BwU)wriPEm$4(um#oC+J_q5)BIKgWKwY~RAm_OHuQ@@Dg*h_~$&Ke(|Y4XdaMcdf<YTS{dkIn6n-bzqJQQRxkCc;WYq<%Xh>~XNjr0$FxGhF6h?<i#Su^Hrv6@h#4Yu~&X9xi8Qxi(uozCPh*=b|0oxpoSiY~&$L*sZZ4k#i;2n!bY7cv(SzIDZug|BOH>>@O41o<7<uA9Wq=cW`vdh5WUCUvf6pZq0wmIVC*|Z_WkWIF~2-Xh!fT?nf*7ipEX!Qku>10hf*GNJ{YmT`pG%mV=3;zcSlkK>yyoST+n?))IE&^sn|jL?xKXEsiwc$)~$+gM_<owvkNyRM6yqW(72_z(JDVIr^<<tASDhnp0H?f7&2Ir_Ku`BBJ~SkTi5}*MK(8HZhM=Yj%c}j^=hYc;pAf|E&T1<^er%D;^;>T=(BeBq3!_IUt&I8k}OZ8AybMHYb)hwHJEdG`BlBQ*Fe<I>5?=X1kTou2e%&xrK?^!v@o2L>U~1`Yl3F22xRKf)dwBly)rNcqbGgpvwg9m+0lXSv*MqTT;RkmbhnxP=_1fIo9n`;}%PRlI4zCF|eK~q}vskGt<Lrt*{Ru@GfzaW0W4TpQ}DL!X<-;ZqyJQ!$Bt4Ia_a3uC6bj89Y+QRlm#0e1&==LjmdAbFZWvk$Da{8P-jXo}N*{k19=p^I1+o;v6Ph(sE8`Urs5%yq-`1(?eL7id*7=9z&ZZH*+@xipYSkVUN0rmQ4jZ1yYz!keE2CBNi~Oq=J4Q$*fb<yPFi63Bf{=yw*yTUUr~G0gA@Rcjl?M!zrpK!YuNly-`IY<08V413kLoy)feaWb-ldo|d3sE$zPaS&9m!AF6{3W1`d$xEL%!dm&7fUG-lrz8VBJM7iI3EbxX1r5{mA&&ZXsmZ{<1;&dit#$QsF`&-j)>et4VJcpin`N-LQ0ZOWGN$`QmUfz@q>pY^kZelKsIR%jeJR~Vwp_r*hjc`YS4tz}qVC^yjOSmgmJqjX3DY!J+`9^=VAc*PW*pIMCG>LIRm{NuDZUs<i?o50ksgFov4z_KVB(X<X)ZmzHn2P3!RMkmjF`-&1dy~W<y#eQt%CXp*c!l|$G96vWF=Q=`)nZVw*yVo{hr^Ab{<IH713pvsp}~9S6Y)1XnEzR$BU-&T>?OFgRqmcXDMlB}n%s0#(kZA3(x9R<96-=xP&QB4z8!-<7BZh))Y&YH@(4U~0KAI_)o%&#Yz3VG)v4!v4wY#ys;Y)0+2b#L<m;{#m|G>6Dj_-J5p(5U`C053KPe(+_a`g<NVgfMt|(MnNM)%hBD=7O07&FIWj70<I%4)IgeC)nj#K`#EfR6rYi=@5OERZf&k%3lfUAZS^~EwA49;B}Wwv!|mQWL2Ytx(Pp!Gp`!JJmNkjaCAa;Za8box&VF=TtW6(jaAZ?eLZPRC|?0d@rhuG=Sl6Auyn-6A&4cdB1|%UG`Hqmd4hISOGrhw>&saBl=_Ak8KpjHui5wjg_A6qHedoPSa_D2lFFRb<^O?25HYFO{xEZv+2){I5K#CT<*J+dwODcC_>q5p&zr+JkJho>sbqF7zhwh@~*xN#1F;@}VMhv<p2>g?1xPB4}0{TN2AXH!QM+pLULQZXA$pe17AV+JA|A7_i)e6_ClmD<t6Q`_bl5c4H1c_k*F^r%$4lZIA}e3gJ%2aPU3A|486AlM(7Mffcb5{=9ogccZ?yHu#COKX#C;)qq85^McWi0$E>YgQ%+l&_w99Cxo_t?6Tld>Ajq4uMWCNS9%RkfePB|{f*gTgXyPmdbPAK%TL1@6Rs+b_jBtCo^-WU5ZbkW(z%$T1+~|183H`2#8XLUc5hfRUH};D#qX!N3W}s(&39vDE$7Q%hjUd7pljRqN`Bq|U7)WK_~AKHtUSA>BmJUb5Ep=L#j7zrZ{D-v8)!$0ksE87eht)^v*5)Edn6Xqib1F@a2n;Hz7E1KS{To#e&OGS>oT1DfCeLzYk;%H93qoAeQlv=NU-RA_j~<HRVO5rvh#)m0#*yclIobr`7{K}f_I7*+H+I)9J1^p*SbrJmCaJbhk=IU$scqyh=-JCJ>sbp1@RJ-V5KgxGoKk}wf~aC8f2zd<bPKV9Ru9L=Xv+7;HoY@kq+E7=3Vv<r49ctpFx3VwolL@je2+pG>YkZ$;QeZhpi(q?DN`5mOYoLv4~Uc%p~e(IRw$2uk!NJRkU8cDjW-^`T0W(L^wcV(ODUzx>-R!O#Qm&IA^z?Ff)GzIch`lU{x2Vs&l~9a_Jq}4qN2l+C-d|1r<3SCD8Ff8j3XKZAo6(=Wc|cwoK)O!Hg*(wUL=CP-rfGhwvJ$%VmV(B6WO&-Fa_Gv8<MsHLHqRC~$)fz*+|4vYdYgbG^!YTjnn<nEd(@zSW1&r6moh5B3l>Qx0dLIdRZ;n1o~-d@_qIXKuzFjVlf=&}f_*3IFAC%kfGD)~@cJ4$Yi7%k??>qE!tGMPI0-KxJ!k$c2i5rh)dY?78ks_Y`+K=drCM3q}rdDZc2tu_w9|rE3I<55?II;1z{D<fjp(h`)N6RBEE}=E$p|RA!<H27!!VW|hDqzhSXd0Z+sIxW5_0*Ab`RACVLlHROf8#=0!o7T?xDgW2|>k&6zs(bJ3NajTHS4f^|Gm5y>n(B}n&WQgQ1bTP(37)iUnniVxq1ckF-&9kxBHg^KS$&R0-xyS|J)3~TBZLDc8WmJPy>v7r#L<!mwFAA@801SD&uFJ>>=?b8mk2e{Z+tx5QUhFcxrnoh?{XyF%<a<I-#uMgOGl9L*2nYXq$#{kAyT$ta?7f5?oe^kr<aBS@)PEIggs@9YN@1FF81Q<Wr#tGYN(<J<yWjfCa9fe6gqA^RO*!DNG;EXk=`AUp0WT;!vl`t;Uu00F>LA*@G@`(%b3oi`y??wV$w5|!$3yl$D9}q^@Iq2BqF}eEBtl<f)+E$EYSkXN`;MZf_L%Ub=G*0!nI14;Eb0NJH325cK~&HK1=GVIci|6=1y|yzJnf$16qp$SrCE!Zto5lhT1~5;it>`BKI>c3BO%nm3Xr8a@#S*vQ0qqVToPm6?s@TVAt9U>SntG!q!|xuGH-z_o#-w!yO0Glv6yv7nF>uWAZ?-gzn2&zR=k;*S3qHic6;+%Tg<nVa^_M^JI%D(w)~r%*O>_FR3k2^I-#-@(@(j4ldwXn{|%v$+Wbu}Ygs{WSQJNg#&bN@4r(7x>yD+6f!sHNm1wG_7<T6@I`4TN)-?A*%g+f2)2aDm{5LBkuh@;NL~o$Epx)>b#6dn_dNyWt)H+c-6AI>o6pr4E2jOh_DB<G*4S{^KM8B%A;PT5wMhqCX<LLS?E^;1{YppN~_9GXfd0L`gJXAkXfkQ)rIPEB4R<5Eek=Kz)w2`u*-N=PJ`sbk?%D+-(#1-vz6szJoze#OPF=4HBzi`4iukBN>YqP|?XN8$WC+(1zh{V)q_13BtdS<~Yf6=YRCTn0HusX@(mc?Ju>79vuoa{Hsf(Uf@kid*Z1f0T4lF+r-e&}<a$bmo3^Ry<or0HW_Vm6#t$uuY5evcbOPBB?irULnb)d0lH_Mis+0||!@T=dn_xpAIOR96v8O(ZxCTWy39oB=(mrH*1<X`%M8iAU|cu}K2bXMGHb$BI|BX9ZioZ#~O$%nk|n$8#^%hAg-+N-ItfaH1b4?@uymH3%fx>-PfGabCYNNaIm<62I=I5cfRbZ3$&kH{LKj!orh0b?UYg6&+AApYVlGvwDt5p3kt%Oc#9p0Nfvs_#9IqcRdQ$FQLbXA6&CMW}T60J@*FlJZr(p6#f!}OD*qWH@<4JUwmV${~S6ENrthNC{NnDAY6!M6L)G}ia;lse9+d296i(~zJ`=mHv-I*hbcrro@9pNgALf#D+mb9H5Pp%0^l^QLJ({ugQ7q{u$?K#5dPM(&uZhqsgx04uT*OaweA6c_jH0u3@4o?w9|9?7K$;Q+|yaLmRnb#X)R`r66<nW;oDGI;nW~<KCID7wXTR78(T-U<iOwXoMOMR+QLz*%f&X3sgGR5IO4@lOSAM8v{@or3M*5qyWeL_5?C-k^aa0zFG5jf9~4XE&u%neQlNq40~2ilh>n(;>T&o#0-5}ndJE#rQd4@``E1IE0afVdhMs_`A2s306&Qm``IQt6SPL~}(SE7osU#P!zTgt@)0k4xY1aFXW!k&5yoN#LT-BS<UaZwDM@2J_54W+HVmIFcDNYrOPd7{#@97O*m%%cAgn`_E%n|z!88ZCz$HiSU%1KZ83j}BOYz{MW)r!(FGk1n3T7g$ZyE;)yxC`grAXoi2f0%mAuBf&9WAwUGT&LXV#n`Qb*$r|4?Ex;3Z7-2xluPK8GR8vQkxsqyX+2Uj3c4SUDMe{iI7r-Al<1#`*!gqXxJ%VOY8(P)A-PQw7A!+#=b>m*hoP3sYbR9|?mFh_1t~13a`3x<9)QS<_-gaL1GLWqw-ys*14@j0(9(Lc(XSwiANvVkjxvZDJY_;6YSc@@?fkx(lFzoR$>shSyJ=LCn@ID~AIFr5odOIaa%O=}-yZIfHG%8+<_{|NTEK#%xfCTaO0dUV@q=}Y2J$miF*F&(3U^ox-E9^_;pT+BKv>MPj;G)>pv(s-X)bobHj^``CBb?u=Hn0(<+!dOz}$egp$M_xFJF#NiUPibE#z&_hnFTVP`jQrKFNU%;y*GNVTHUUfai(ndAMK{XiH#`BHT=$n>_f^b;4yBs*#jrKs&3d5yeSs555`$f9y^oG~*H-M?kFg$1pl)kiIotcua)Xti2Wdj=tW$Fbq3V{*)i(L=UqPiNbMec-cb1-*{7uOnj&)y3-`bYS;`p9>(5~+mA^otua|%X4EuoEX3qock=uir9#x35f1|z+xi{!OpOD;q72PfK&C4vdJ7{iXDOchx6Fbe2_r}bRFpgw)v)rCQ@8swKi=Xajh+!7e|Umwbgo3SghvS$R2^o&%a>rg#C$;rohy7r+Y;@MbRdRq7`rwy{kQ6LPz+b{lbc0!+6w)g;YdPGKp=rAQ2$+0AoI{?Sc0G5QW%Zm$sNCcT8KHbo#RMN*p+QSCg<dx1VVyWZwX)yym9Hs%DXb77mDn@H)J8U*yxWhxE*WUF4$c|upo2_fm6V7HCLDfNne_8Y>Wi+g$&Eh5fl74boC^9ZsCMbv2UC|Kk7V1q8wCHdT4Y`D`QkR>{QgabNF}Gmq&J{@6ac)3sx>Xp8o46Hd9U0%9x3Ds8GMde{AI;C=X1xnXkAccWp)<GRYK%Lqy3_s_UZT!5w%ahPgjRTx}vMktpc^q~|I*BnyL4c_*evG7QXE01!oThig(e6+v(!xfo#a?XhbA1jzL@48oxraLySow=HYzK{4tUSC?b)EC)k}C$HKQQ+oh-JGzFNEk97i>Lqb?^BOIyisk|1Ry>Bl+`PmFA0t<u1Fo}J?0zFZ5587<Tm~aUD7x5SR_R2=;Q0l|z;?sP8#+hU=tIoVODlO~<j>Q_&SfgGSeW~wr&rJ(X5IJMrtGvVGtt6FoMuyX!N&%19BSPuMbrGsnj1r&cPJxml^U$+(#=N+DPT%^Qb7=yg#LUTrV-uU&paARm&Hs8#2ivs(ylu;s4Va4>Y6)90{Cgqb$C8S+fC*ii81FnBc5<C2<4TC7ogS*<G4Gi4aD>H>3S36A3o%dSy4ic!=yRXtv&Sg+>zr&?2Ul)d0?2F5<{vNp~viJ&McwiE=Zup#krD3yVV>DtphA2SsspqEl{nKx10vuZehqJWUJ@e2cxW3{b;;;n<EAq-rwh!`XwAxoq&vGF4e$A4j9BI4q;(1`sCDcZ40q6m09Ps^7$d?!@~E^U;2T^bTUEMS4yu9k%ulYYOs%y-U8r^mWDyS-Mvjrq_(WtzP?oQ)euGGiCSilObaOv14zBVbim&Dh~YQmnnb~#$r}-`uQI&`_&|Sr&$6-e!U%=EwsfqPASyn|xYgx-zD%d9?!bO}eQ}IJNVQOi*q64nZ9i~L;HviFzU}zr_AXX@vBeRe@Q53U2PlZpo4OM@0))?&RhU@f?CVIP%}U4zHA3R$5UrU!CY4HS=0D-{3oHZ7;tkb`EK>=9sHS1_M$0T!5h&HbbeQh*9Ee++5+5l7FRu!3YKtiLvwV@Rl>u1moKc|X9PFI6kd)@Tt5JCU6tb6h|BY?qd=zLj^Ku?v3;Gm)>gCYvQGOS1A*u}YfO0L)MYj84C$Lu2^dGEK)zk+OA)vt+7SD<aX<qw0!@bN_a|xk2L+-NakX*C-qHow0=U5tjlNpkvhd~E0CA4k;A2|f=!k`(YzL06q(?Qv;;diDN<d!5X&dae37~_92Zrn&V6daCj?*2&Kx;d=(vn6~qpJXnJWEd%8onL>R##z$eC%#fp2iyLH%L(@SA272U5bTXy1bkKX*zoe}QD^bcBRa8AMD|cn^a6f7Y^aSMAfyipOat$z=TD{pAPjvr+I>xwfaFtb8{d;7YXtAamAo}1A)PS;^jNf1<8KAa-)&{H#%ED{&pYv;R6}sh6-l_}PHqiFgxM#EU~*L>I;%jXUn1BhQQ+?)j0Dud(2_vS(aymiK85`@wFoTZ_q!N|_?FXy6rS5Uho$FH1BcCK*uA_5Vy2XKwutS#+JEt-pp)|6S!XcSrItgdg5qovQ+2q})KN^<_&PCvYKy3Ytjv`K{stI2q~)_kOUCT~)BuV@QgRa#;ixra)3xh-D8BXRB$1)+yz>RUhOJkmb5?A##_Sapk#O}4g>dl2Q}8h!9kVqI6QJ@2!%&e(cUn{^G%fX*Be5g@VV2KLg%%~C66W;&EgrUNk@hM>Z<^14sTTaES>9^?2(~JqBM^?+k>U3Ew<i%VV#lLqu1}~9guaDDK+i*$s7j%;qnRq9_C_3`YA00xc21RYc5M4ex?iG#WX^9hm{jRY)TE?H+)9n>6#-(u35}JkL;h}4yT86o_h)GUHS!fXM%tpdt?(3&X5lQsR#~(@bvTJ;e8l?j&@O2!y4GRr$%<^Hk0y~!`8A~^?~-uiyhpMA>`PW92BKpD2ch^{3e(3+HMV)ufObl%grS+!XaqoD6nz@e`kFa_F`j=mf{x!w`I9FX$zW+mcQ4$kIrn(f=+uDp5bv8U#9`rBB$75A{pyeE7-2a6IRg7bnbSg=Z$~zX7;rb2WiF(`s0M+I>YY_P2nn>n(<>C@Y<xi=&OUU*gbM5G0TRzwg*2%(fkwJINNE)e`75&byl>tx(N5PxBB=uomi0g}n8*!vX&mAc<$uVJj9eKlRZxT4O3wv*{Axk}?K_%unycX(aZ$^8FW;d7^G$v13iEKAH^H9uE4(t0A9tBmw!te+gwk*jP&5@a<Qm!6E(mMKAFL~00^rCrB0P=d9Ccwh(jkZ?!jgfFsg&Rs6Gd&qVH*-Y*TRJd_Z|=cAhh?j^x`cilrQ7`gB2UD6K^8*Edwn=redC{mj0BtbdSqXN%O1{mKUpiW7nR4D<>^I6Jcui6{T=UEe8=hN&2zVR#-jf?%^5tZ;aS-l_pR13|&D>uCH$yzLgr0V&AS<TfL6(9z-<Mfui|c=?)wJgdpFPscTvMbH_>E^wjip<E0M#PK{iDL|l=UR6mepcrFH8qXL;;NG~Xi!N>-Nb1lSudE_QLse`YKq26T_)GcPG4J50#N+#6bqeC4N;W$WK2OP>fsKQf;bQhvz=qf6Y;eGL50-wHwiGWHD`C@MNoR9+@8oR@>guk)cv(dU4o_E{1PP%clg(92BAzCHGZd_1K!N3+R-RQzf*+{NWTJDt#UB)ft<gkO?a0deaB*uiSYqyyq>v@1Wq)okn=KpV?rscMPNN)v^KaVi95D-e87|G%}iTW(DS6<qMRwY+%heB$M1n}im9tIyI*Qh<Cw%5H%4K^>zk8b&pk*bW?EbN*85w-LN3mgl9vjGSf$q$qFR$>%k=x8h@q-_&qEO!aOQP?Az+!6YZahw9j>#%B9t{T;T!s6I6D@m2XsAagS1W-JvR&k5y<<=WA*3K_Xv+mGK33xca^(eT8J(CB}hj!Pkg-yKFc~)=BUx;3?TiugF#-k!2H$?gnLroY25;G~Ns9QnZM0Q6Er-cB3&oWY-ZF5n<beZd!+aF~rRNqKY%=9d6oGmQ^@t}caR#1LYbPODpF#NAf4{anu8)%GmIqNQf{caQ=42pOz>Uw_iU2~k3@YAj_D#<==MP6wzJ3|eP2TnwVFVL<$aR^oA&)Q!L_Pc}6AVQ$~l5%=_jEf*M-uT^+pdvJ|?Q1gIC<V4SAmUcsadD{IG_yZheX;<Q4JwWU)x*>OSe?$w7PCt$m*x$is8}AV$?6MrggMta`dsP}43<rPT$bu-hr`jg#WNPBh#%%t7yc!v;Dju}BdAbv3*G?IL;bxVL_4J0IOE2Bpa3)svF1>S%;LQ|VxQkEK`t6*-Br7-p!3w2zH4ga$hOBo+)Mds6i+YSvqkv3H}(Jr;a8_^Vd-0_{tf%LP|$$Cta;kpyq?!c=d2f(fPw24OIg?AQ@Z0<C{0g3AJ7{gy0e<7fpj+0EpCw5ZP-~0^NaBi*#@q62}OmEc~E#rTq*kS&b+0N4SVu$ho7GxlQEv}=DBxowNg5grbr6I)Vj7`%TW|5tXkK=jU^e!uZ|jGhF!{HD@C?EZ*k$~>$E=M3A!Yx>%M>by4;AkzRujNNMuPi*;HS5J|xVq;~OXS>%{#7VdseD-9AuJ`B%HBRpoU4zWcmSwz-eU%q6|R=^)IaNN<Y|Z&gTGyasRi;^AxXA{sEr02;h5Rjz+$@HG9V!87+MK7(a8OCp4eO^zfBiNMx6lO=EPY>wY96fSGA2>Z&7EO^!B_io`?Gu^@?Mok~~k%Fb7YfbQ)ZsFByL&$o#w(u^eEj&)3uHcDAsafzW#Lq+_Q=7s7lJ5~w61go+b&_+2Si;~r93uRMd7vhr`r*CAa6TJ}q(j{NrZoSg<F^O%*P(EC1~2kPDr<?_r?cOhmqQ}FU0NZBrSd@MdPrOeNk{eggZCf><nH|sUVqyQ#K-y7oDy&8#ZUM8U+qk>&B`FKRsy^08!oCdx~gcj?v>-%1QIJ*;HvYCHW<_&B*XJZaR8CbFXFRPjaP;31`Q-%V!-T1NToJ$ZF&xYR#Yr5&A7xng__8;mOR}~k&IDqYa<U*Jp5KR`)|eujQDlo)eQzv)nvIlCe%_$49_ZvqcyKo7O#Sjo@uoiG+Mf00tw8#^}~k*F0rm*q6xmX$$9|(bq5_+x_}NsK}R9Z;wl=I#h(19X1K(G;TeT)8c|xj67)$(k)fv36kcuL&Zp1k^6i@PlQWr-g2Cm}mBe_DbW4;{QH){E+ZvrciD{jzAb*M<f_gsLK+~rer>w>!ian_}q$YS|0#BrMZ_kbBuz3BFVC27G^DjCHkY#I-E>04A)1rxjX!Ff8&j+{m2gg%wtYcBy%iTE}LQ*)u!*OWA<-{B2c~0Vr%egmifTal>weqodifPNp1FZvf*B~p4ec)FT*&qu9@#l1mOV?pFYL7AP`5J)0=jj$H{2foA&uH*?Hop(LkhcJkg+CxNCyVcB7Hfnm^&mVh!I%<a#}Mxh;->dWmQ8rU_W9_lMWh@zxhwfb%&|*W$`c~OfTSZnxJRdA3KmL}5;yArNoL0_3)}XRU>72LX2=A-;sgjqc@m%s8Z;gtEm>!oL*Va4S5p|#U$d?W9usG>)jE&q)4U-G4cRl;QRv1uva-Teu`orBJAS6t+@tbVDUbxvW<nnr94X;B_8O3uNVNMhniC5;P&gWs(S!YX$A5)6?$~eJwuTPK(O&6A!+N;0oPw(17?Vt3nsxzU#_BaC3}4M{jrGb&2JDNT5m9RjIuy<BhiB`0uyT+ZW#p_J2-ND0S;}E`fsxV1Ngm^Bz}Y@N<8AGMV-12$t)tg%;tErdn!IY;I{`aGA_A3RRq+(9XNM*oFlp(*5^<gAp?)<-)!u{v)Rc*MGS>DoL4-Cb#C&1(WG7;Ps~0REy#|zQe=8nuMvGH1R_>b+nHH|UcEPn(Xk)YRJFReczzq%Za}~2P<|$(D{XwxIl8skNeUS0phmI)Pd*)KVzVihiwcOWv&M#8?=<y+>(u$oS^27+axFKmr5w&uOR4`{>-LThy52Z8u3xuR$uPi0=!;cENB5-D(a^qZVVhsTS02fiHN}3^`6Qc*avrp<^3UujRKJ^s?ABkIKNrEnn7B3UhaIZyhSy<Z-0P2I@IEGz^ga9r6pa2*A0K1y|vvZSwRG9gY8=MPFSdQ|Lz?OpXQ=EbWC&_<(v?Kz^0Ff*7yii-G`*&B~w-DId5g(v$=Lrnesw46{Id7GFQL`Q%Z$h<8AX)s1`{BAmYmA>P1Qp%FH$eS*?xzmQmZ3ywT&`a+A39M%&3VNeB#vuXC%3es{%|uBtpmAGpGtV#A|Gd5iYU|%L`^zc7?)Tt`gs?{*a`CW)g8`%ci0RZ^XXrxr2iS|sjB5m-~ugAkOd(xU`WOlFPt|atwjZR&lTy%O?Dn8d2XQ7g<lwT_{Mjr=u=c<XyFR%M)4rTyxoSF%soy`76XXx0&sx5*!;S~^Xv{ar~wwtMUgy3?nTL=M|d<;H{roezPP{>&5wDq#cn2K=+mO4%CMtq5e%@|b3KeH5RRjpzZrREN99GQd&uwCJnakk(N>HMOzWa=Xg?5XezGjb&^PN69ig(sV|E${_FlD~6HzVZp>-WYo*WC2##3#Ml^0SH3>yddM+#c*!Hzn5{tA;(Xh!d_Q(vCzC3ODi23?s(oIQyY3tgp(OauZ6qN}IEvGpkXDxl-7?2+YoU!H+Rgh#@zqcz0Fq<#MZi@&<HitwCzN%Sks<%?PC9Zo}90wXaVpJ&<t44{(;+6kZJ#hIZv-rwZkM*A2LffWo5XU7@YTg{LwJcK`@F@y<D6jWRdZh_+2{xWv^L;lwt+;|x`)xFW1#~>U&S~f~wkG2J$6={A)ceEiuSq}Z4Z7@=qXaMCG5^^>^biTe4Mp+SSao41T*hrxL{g*P`GWV1^?)L(s|1>-{`-7!e#kLdWkc*hyZB3@9dT+96Hb{*m=|SBq_s0m}6>PUG1J!MU$8p-D*-E(dJfIx=HtKXqLtNdiTwy4PDE!8>o3C-y(E213!o&*_(Yemqs6sGa@NCbImNAhi>6s@FYws?x2G}xCTOGhvPIZ7SMuf1iE~NN}r;k1wE%n{kPnna5h$niZ@Gu8ozCe^8LAcCKAwRA3S>8j=qM&2(@%(DYMeLxLo>}=pu|2ECBC-&T#tpm)i3~gWbm#bR6)Oq9P%K4;?gZ2!s5>aprkOhq*5fQ?qQG-)g$;dyykcIo=NURhjy9B1l)Fy@r}&}#WYdk0wwbiHDxl9Gp(g_<5RmQnV7`#pPsg9d3OwZk?bsuC2O-u+Q1Q<3XT;9L|B-o*tkw=VO{Fbw$W?FQb}orjESySiHwJh{)h+5BXi+U~kR($ULx8645F1VwU{SR)0xOmGB1;cS#t{@L4&Klf)MD=nCOv%#DyI4e3xB!{Kg9xiqaBPr`O|4&X}FCBc};EjwCEF$DeFW_yMeeP#E}EZbQ*?9W?c%o^=#NE3q>#qh|jmKjx^)H#^Q;tqW~2G_E9ZnHSMC@PFMjBuf6|{vN|0NU1`_JPI~|`TDRs~U|fxE<nhrF;-$x)eP*37ZZ$^Fc<8o8uDHcAmx2OLP@=-}dYFR-h?~p3nsSA|q3GTP%!&0_xg58j7J|jVtPhYPNdm#e*Gk9}0UYgV|2&lMon5t?$q`bVF$YF=;wh`2Q?RWavDw-1r6y@LcV&F-#6tlnZN&%=wswpi87969T(6RyK+^L*DJ0f-0+jLxM)|%Y4d<k&f3x2)Pmv(6$~mL@k+<cHA?5e=Ya(s`gQ>L_7b`1>{LYnals6|Z`WekB;eVRxDo9Dsc|KPDhjnD_x2r!?Sx<=#_o>Y(UA-X!>qKO3%iK+7Vcc;XPg*zH-iK)1Gj(U-xAn?#t<LI0x7-iROLC*mSUTU|wvR#kr>JFXG|QuSRHUz26+DqdiBd|^<QYTOM?9uc_=q?BFQ(KMCT2Jr8EMSkK30IGLI+{-$bb?Ze07m+8S27)a!(^BZZg{WVgZ##B)B5^DGbfJdQBH8D=*P~d}uYt)y*{%b)*-?2#86&eT(^488j9%<A9~59W~jOE;NX_aa@7VF5?lo_&5`!Xl3jn_p7u5Xf*N#%^&?iA}YNlB9Iv<^8DRqm!60<?+yUhVO)Y68S?gVAY)e3BL)D`_pi|*sfjFP4!5+KKRt$tUau|3muooMH4OP_c?(31WU+{Y<&#qvrEkP?7C_{bZ4}SD>{(_CPw1JcHI+gwgWYDx;S|^wV05z1=#UarBC5w2V_i7?R+7g>r<TC^<D4>(zDl##^>@=vIvNrWr$Wnzi!t?y`5*GS;?>*8L$Q^Ool(^?prRxz5Oy8pz6Rz_CS!N9F0Okcudk>aQOFrlwcssm*ioSVz4_|Yr*W++E^O523v~Fh|1iU1qX{xqo``(oy-o`70gY(2F*(-ZH^RXC2%p!JA;5o5PSI9aokw=`@>ZptcUL2b55t;W3^C*#!YJ^i%yzsJ8MIL>3%+#%<ZyRBKZ#0l2V1Q@$m4T9=6jxv^;dTNC6o@}T|nH+q9_gyoxWL$$!Mi3W}UZ@j*5M#4rg@c#jXZ)6dew9#0;)xU>lbMz@qR@Tjx{9FcCtpb1K8<EN3&*LuStxmXvbuQ?MV>;(fHBW*3|^UZKki8@oPhO}mfTV~Y;t?B;rcdlb&AzKotmev=b(n>sN)ecEX}iHO1NR`K_8(kolbKg?&*DmnDP=Sg?!S+b<B`_V30fLs%~1Qx~I(HsqoH;w!xYo%R_nmU%bka6I|3?)m~FscVMI#z)3zaJ{^r_^F|3uGiKTYn$AV&YM0(~q4x_~-F*k?M;Hn;8%fv+|6`ctl{@KODr)9M;gb2lnTnydQ#ulYHU-nlmAQkBWeiczzS@i@f9%lt%$+`#&0d;o{hY){+00ydgwXiirZY|AQ=FV6Axce+NSrS9oRt+;P1W@qbCoEK~Wvv&v}Hs9+cZ-h2TvSy=NSgSk8GrZ*xh>Y|FgkT6`Z3?2>_1^<M))q-dL9YZ?)*S~d5E<VRjyhtmq<~4&@UoXv*2fp;dqCs?}3p})Q<5Lsh?;*EccY0|+&h}{B#}u<9e&VCUVvUG2R~Knrki|^c9VvaF?u19H5I|kpdIz|R9)L9jEbs>_A8jtb?CjXJVCwLx`Yl6`7mhDgB%pz-)142!>&QxfeFSTWoBRYgg1c$XJC+7R5(lTR(+E`I5p~=xuF_1$FYL24f^;Huag{~n-YHKp0yF;`g#%mA3%uE)6ZAxeI+EN@j0vY9sjQLc0x~eZ+FMn4z#1oF;H<#YnP1F1INL_c!x+}2fxJO926S$J0)3NyCcj9sVf9Av13SY8AL__Jk$|0HV(7*+awQ*S!Bp{Vuq9omea*AsB}7YIG?G8pS$ZX~@dVZ)OQ#JzbPlWCE*>pC1-AvxTW7d=#&N!7c{vYBD09XZ><q-f0YT$D6#7xu0CXzXjlOjxyu^0}GG0;+rO*pvy{IAyOWgvB34k9r%UG@1l*)<+Sjbq0q(UZPGU)f?VwjU0u3CuDA|X1uoh9FUg*Ymy=O4mIj0@++o1su_EkaI~`SQf(kjFM8^aIcRUut66$4Wl9M?MM&v)+^*w)GEz!nv8iWI8M@Y7~uzOp8K4!5^CKc`+{0zAj`Uno_+c=7lzP5-M2n2^AMlS&F-b*=mMd<Rfwg_DB4*Syv1nAR``ByhJ7h(w?KMkH5EE$><ERbo}nW7yC0fn}le!`DnZHJ2^#$CR4UdJWidsz74MBP#YU>^MEgFqOsx_ge%#vDgGml6A!FYmL3xVWq)xf2Tr|CuqVC6YM??udjcC08S};?ZTl@WT^3s|g}E65NwBtG0)^E!c$e#(!NH#|0ivGKkT-$F3U1tAYRO-J(^{key9m1CF5L2bG-D*xB$9Xb55+ORKgwSC;62{?rrZ;(mW!Mt((NNMkWL0O>H0{U?@BFjq;t@QR9D~QgE|MY?^ybsNFr9piz?E@;e7VMnoH035riAFInp2Zx|#sR!kw0Tb~M&|W!&69%32SV-ed2@0QF4hGc*-xHxiobfc5NjgcR?ikhU<O=xgR*M?d@zw0*87;8_Hm%}9?z=s75dxtLUO$22ZD92E1(1A)Gig<NRB?W2e6Ya)-vLiG)$hW4+42RCySIrAgK;K=Re5!-Cux<pS8z}cGc0STj&MZV8y+*=6ADN9-!Is)TGaF^zJOn_cHm!UcTu7rH_Q9*X`F&82hWMOoh-pd0`+m6~;ee(n;O<=1?YNyR4fB>*ULudbp*+1VTHByQ=r<>@j>B=)Rr(ildsja6qyqODGJ3*CcBfUv-UEoH9>P7P7@#~r6-E)SDJ6<rwt>5JeCHR7<Z+^N?YDQr*Mx$HB)fbF9?h;^mzW8Wb=M`l<kLk0Vw#zaP08kcQGJ^^+`=u9PVkJx!(tHBj&0iS8jaCuNtQYg%IxdWT0~eDd=gD4E{b~{tQJD(lu|6+qRP&dhpLcf_8K5gP)bi6Sy^qS7qB`Go5YsKWlm}c4KKZ{0c&ZCu#x(?`&EU!1*7En-hy-4%GcJM{LP@T=K?*9aW>>C5ekC8;(lm5b@|};4ru9<T<k{p|Tzhesd5ZWd1qqhRrYFLT=|vF~t@^7UI^^~Y1=j2SOp73bU314Yw6$rIMceGid;~Y~A(BB!X5U6wxLrqDI-Wlt)yn`3v>jmwH~}vD)(l?1<7Tuu0K-z_OKO6&E$il{aS`QMh{8G1-$CewLV3|TO%SLTTBMPi#Ib44Yzc>Oq54f0H5JrXsu5k)(GB;_bapXqk1VWv+TI<sgTAW*k}WOU2heifqXh>a$_uG@8|Q{9&xNXz3Jj+Dn>aN=H)LXMm{{AMme{cy<VpByB<M>!sBgKU>ghD{%+j<`YflVZj39z@3{bnfGB{|?z2asyD=n$S3&ryh1|Sue!U_HBGheZV)K1~GFK@etQc@`meJ%E%_(09Zz<T$RIScAp5~y|(4ltT?7KlV;ZsI#Pe>@2X;|0-Q|EVFF$IAPI0^102QH4#TsxP7AG8mR$75hNr2aEcXjXBg<a@5EeurCBo4(WxtZ*iSz(Bu;5hOEFzEFxZr=QJgj6E(EfVtpUHg43vZb~XjM;2?MwMoih{GXe=kwCV)UNpuOxlux0b>ncl*O`<H*>ucO*F|+4m0!!t)AZkFBe3$rbfBC`>V%*%QoS-xxYICh0n9A?H(0GY7S#mfnN>(H#ueC|0qCeSHzDj+=t--^IyUQctrT06=Z<8+l;qw+Qz!`APP;ogw=Z@_69SiSAB!h0)4Bt}XkKV|GhkyNi;c@q|^%4}YDsYWC+Du157`*qUVz)9Wypgx6z*q97&~Sn3uQLX!L4`RA1)xAfya&2N&;m|XqD2ZOSI~;FK>f5l0f~oNk}U8X<_l+r`gi1Y6Rqx+lybo8FYc+x?}M(s*wG`gj_`ugh;HWHx<qM`_)5WG12ZnmOzwIPaPzHobNj#6K=C_kHyTshfyIl1X%&zEdgd`icJgJ@Xiggn7}9!&yM072yexx|gMtlG4TYq9zA4WR;d0p?4(9&nnTtRS#{bCflNdio9?#fB0%D%WIu;3B2w0vOcs_RPLkoN=#!$ksl7JszzAKnCy;Pi(4k<46)*eJs=x!uX$={~x$~ZGL(i35Uh*(7P4oK&Hiv(dEN9{Joaygf5;}q%r$ov|p+BsBQHAQ%17O~9zT*lM{X3|6fFy{@s0g(}#*Xs2nBANmU#cX2%BUfAnSeGIPg)?3v0fQMtvU+{Ein4^W725wAUo0Pl*>UOjVxz(}))*|h%*;@v5jAqL=5}&1aF5mqF8PXBl8(mNOZ<H)7qQQgrkMz)89Q(`MVz6QaF#xzLU#bJ&0(gEIP{iiV}tpcb<pdZ0)qDcpAN(h4Z?^#djU|d_{LRoHas0_1j8}tE~FZ1%Cm6tLP~<4jQn{|;lsH23A^uba2{U-$6SYrt@8L-j_&;)JXXAhq8UtSB^NW|^*GB;gC71c&ilq6J=RtrH>Q#th{LLOGp|<7>f~D4a7AQ`wwjy!)0A=h9z&=Umr;}gQspzWNAXq7rb+{_k9;_X3Jbv3L^iNFcbB#cWw*{(RXYn3`z62tgFR-GZ^ZN1_p6jFzB$;v>JFKJSPQxFvSWM3$9k$=t`&>F`UXLo8G%QQix2qXk0OvRQsJv2XmD?LU>XU^xK}LFn(qC|c$bm`HJA<^6iiAA3a!$!WY%7G6JjSL?MBF|f<S~jGs#+rYTYqmZ&5?E;m~8P9vcF0K;_s?_<>;<aWrM*!PccN@s!=3^%j-H1+KSovm{oJ7+I1=8p?Vr3_NZ)!n|FVBvE4<hDLNPCdl+NC7&MiA0}YsRhJMQo|_n5#FEC1q$i)?wXScsAka~l$}A$*U!_l&-w@9GJ=tr1{y_<k=n=UekO(I-wbA7p!LnX_1OU8yQYxS<?~<h$UT9~y50ioXHWZl&M!%nWq0Z(DP?CDD82r4>(5bQQgT8-5J09v;$X)%rmM@=unS+_B1gI03%4nEpR5qP4DT$sikzGq`4Dnvt8xze?i%YY;lMfRfq?F1e@VEX31)BC%&Fq~D9{ym~hwd_bivkO8#LwVTjnq2nFJMkc$(TNMiAW8MetQbrLC^@49C>*RMc9j$9JFZHSzAcVu7IaAiJrVnduC@+yE^Hd2IzCqFgv*c9+IW|%v7MN5MJvVmSV{Co5|VLQ{vsfU?`a$2}c@mRlbk{K)K7&zN4wZ$kb#S_(5ba?%@oaw~&ihD6lmW`9TYT_3Ax|#Nc%04Scty)+PbekPFn7--^k~7UbVMhe~#?+1@a<>8K@#>y|}DA`Cu!_E8?RH|Ce|q;p3m?2{NghrDjm5o*;2Tk4~UF9-~6^g}XRaqKsSpl4L4g#FsLA%%p56*_j2*0Z<sr5e3U6ADAm=*z|}fMFPu{M?y4o}1laLrl$XlSMgT{^Oj%#4cY)yzJNUv0CZ36-~gSIhe`{^cBwCK~F1u&N7=judFsgqQkN!03UnzU3hE@F}WQ3z>E$gE*?<)<C65dR?S#l&(q^*YVkPQGmf`l^SYKav8~Lz3z9N*ZlDi1o5ajZ=Tb4wVUY@+M@pG=G$}$<P=!05g|OY8`<<)G&V}eXUDy7@7SD7w>Nb6axz)uKX1WA-&h`(Xh!DcPWP{wYn9ZZIt*@{H91o9jRpxRrZY5nulmQ<f_F`J|w}bfLKPSNH5gc5Mhs4F)C}rwYjhT(gHl&u4dT6os49sG^3;<U|LjDvUBz4Kj!~EP3RSV8shWrtWadlrJs{fhaJw6TfLHcyU<|do+tLT%Ny(P<g&?!AP{NqD%`#H&}{fCcve_PyZGVK&Xcd|}Umpd}KLP+WiL-SQPw}iaDG+txQh|L6Hp=pes<_tNX6pXnd6f&S_!LfAme#baF!JZ;p6*ZsGLGNo>nVOjvd#Ud>ajBtJchF8I=v^Ubvb8sg(kUlK-}<9$uO}S`Q<9U3l6PzZ+Bx=)vkLU+*7cGck9>z-wXAP0*pcecM<&$x?i5F8I~TJOAT}_oSB@{yc=Tk349|Zn)MtkLhEs=`W64~7(MEsl6Q4zKlBw;|u+_2RaM7OS4Ce&`Ihdkra&|hHquao3hLdib3BRn;MfBNXYAS>cHY@O4+Abjy%m=SwY2hi;<{8!H%abUa{0APE#`!vxN0dQxFhryPs;Q|vJN%%aWTinRz<^|li`OauinlU6@=z;wP+B;64nP16`&qTp4mI~rx`|Xk^@2$_LRHypPVj_$+vR1!5qfBSXy`*1J6i`3Rr4gGK#Bl1#QN9Tw8^P2H4sF`3QE2e6CJP#fZI0_yH;`R)?EDf^dgr*`-6{b!c~tMU1F|+MAHr9dtje@OAH_s9l*HAey_k<RVL(|(C3mJBtplW*2&z^4R_mDr*4y#`)U>mHhd0;Z67Tg7ZbU}Qa&Zzpo^vME{DSUb((vP){g(!%&>V0`m2lmn^E-Jcpz}xP<EP$I9~W-b~}4<phRDda(0=^x?7JLA#%C<DP_rAM4%r51ZK~Htt^J#BzhABlEG<D+#7K+Yo>a|DN1zuyh}eqyX4q<)T$Jt|N2o#2&xl)0PRS(dwwaewo;bB91OK<+E%qa{3tolQTQzw9BZcA-PD#yEGGrlc}J$O6pOo&uZ*`z!cR_YK=Sjx?Fnkw6F<WHGhB-0`K+Gy0V8cE8W(3ztWUhPXT%%NsERwzGiFSsJ`fNq-XDt$8`GhSJ;a0+z(}sZbGrvK?{q$m4d(Q&DSkRSfM_2VErVHNi&oY-*{^aKj5Zp&uP%i@X?#AsPLFe|TaZzBFRVSs)(B`f#>B@fk${}Z4MD_wU18<{p3ECRUL2rUgFai)h-@Z36}}8G`4ge<c#d~dy$FbGI48%G(UHc*u7PYR_???b>2@UcA%^GOPf6!iIzQ|)6J84Q0`5ZPwuC-dep5={{R874gYCt#0RW($yv3{b{Nl`5bo8SzFp3t_&g~dQ(q780nD-YO<*eWH@+dV~s0HVGIxfTNl@-^~)N88`*YFq<3lS7!A$bUP!V%q=Gq<xvIxntUplXIi6>!XjTZGamF#+ZfPB0l)Yh^lmX*5Gc&;4KNhz&BG#?fM1@zZnWQtpR%5`)y;@GRmC!br9}C*%|+ufvBRa{z6vO`duw0l&e0MN(}U!IggGhkz#=O+^2NGKFLg%*wyuIC~tS+_s0Q7F`wFf`dD{E@*~7gWL0GfE18|($s!95L#0YXZpN}7W{&jO;KJ&vY2A>ZUf<xMaUfZSmBhc<>!Iru>ermh<o(xkzf-*EqdQpA{$BU{rC+@ZgQi4xf8^V+WI=A**ycr)|AOKBne!Uy~al(9hl`ZA&o71j5}WZEg=L=G_<u>Tmb@Ck2UIvy0?dtSB&Mvl}91I6%*t<1yNq?blRL{onLE(vX0HR>*0JbQKKRpSh004+)758AW!-`ct`o@A)BNvOOekwN+ChjEz;wqUh5CBJKkb8ejw~MM4_31LGj;6<uM$+uVCNNXFs~N)q-K_GlM^HG=6-B$cQ9Qo%(U&J%|7}T@mGS$PRd<4mp`i3|!7RO&dA86=B)K__#N-5|DRDx|)bh=2M8JDIwSh&=$xtrH-%XjK+$@l$;F9=o}EbGded0wWh%>eS{5q3m#GPLS^X6^LAKz{LYq`tnDmpG2xK0z2d42PH2mIhCv9hIibnl@bqd}O`So)-+L4tpM^i!>Ama}y<>?S<r1W<?pUf|KwQueo{@u^5#l{^K<4{$Il2OvigrLLwOVIekCiA-@zsZEFb||6#*W#l#M^&6;c;OP;>cp?sA!%HD?-uS+$1HlfjfgHdRalx6HJP;{_0z|kVF&5_WV6sWz0_`E_lq1ba)tb;U%nUZwx)#O!NH2>x39_>L{yfn|{-2N`PgpP(L2FR22FBig$L#ambVqtCRT#Lm)d%n75(^`*WSlh_D^1<9=`Fr!W^X`-RY&%@?)9^FlJ5YIxz-ut5f!C)bd^p)p@`(gM97{J|Pw`j#Yv*2MTzWz!<MYu$RH8~xT1X+U=kR+zpS%a=f@2pK97eaY=uISL+zFcYd)tc_LUihvsdWS;FQvwn%mXe>X%U5dQaQ6O=dtiZaX4MK*Ug%lKj2M$CI6}=(9xyi~tnNTQL#g80(Y0k5iJIUYVQ#N~nxK1zbCrdxD{-90kr?D{0Xu*iEr4cKT){<2IStvF=fdS@W)xu^HRY$xz@5I@G(O67d7hnyOfVIP}xKK_FgEx0$ND2LPiQ+srlv4=aK;8NW36x~kkI(kv!okV8<T<cM-Y=a$4RL5y1yd)BMa^+qohHfkLtV;gcKvF5lqmrJCiHC7=c^_WS1O3d;(ZdE_5V^4ug7Af-EGtZ@;CSh^O1$gRwo2a8_6eOT*h(*(bg$R7KlPEy#jtp4l&N|ojXaF3SQ1tXKNkv8E|o8qB*4f<vIw-GQ%$6nbpZifuUG(|3I(ZqDzZ3GZ@X%tmNl+7Ug&-fVoLVoXHjAZ%ca~SPWLB;_=|mSV~zFAmAkByom)!eS!=zrLqtgAMghtrP6-FS^o`b#sNAHjVJ)vv@`q(jUrM$$8C}G6QZuh=;P#G{Z0^{Dd2emDMQC(&L8vRhwT!ePa8)-e>o3$HA<_apmT2A!$ba2eA#3GfV~-a6EoIeNu)By^u4mcXP=Ru7YEt1!Nv*MUt4vV{iLJ+Us(_!<Xc+B{%{HDE|Gcv9{`NX0X}XptU^W;^VFyUm5;efvTJ&ZN7T&`PdFZQVRgVIs=7aKuj6?gdIU+KlWdZP=A&5=-4<d{@~<Ub4<7#M!{Ilt7i2eH?Gk+}6lay%wr_@}A)O6H!r!e`XDtgc2-axJ_V9r%q^2nW#OlR9MP=;%d=}`t=}ONnI#6C+zDu2I0IfCWU>Nd%LBtey%`if?o@0J9Kg}GCu=^G{7(`BElLDPHFE7}$UV3mKYsed=Mr*^SN#08ayq7}UYu8GER4HQY5s7>Ea{hUu9}o`P@uL`5&f-i?`ZXxe6F6AxdT1BSiJ7NcUHaunT#_PuS}{#PVNPjvq}h(DaH0}ZVHG<@#K5Dx4&*i~VqsPzMo_9Te)^wDk?oVn&_4Bq0~GVs!UK7ki@z<ebcyiLDAav=xxr>v&b-ZRjzbNA0X_$4D(Cfv58NS#d|Q)-2QNb51<n2^iD*lBwXKJ=RwSM)yYo#h*gbEoQJtWVh7~Ff8IIo!JLbyh;b5Z35u^$qiCEd@Fv_q{LZko{u2@T4b9>L>L-}|e<?DX#d@uP{(!iPMwF{}R2Ds+`v<X_nZ84InyyDdGskh*Jpzsx4F6bX}S2);c6FRyiYe0C-1@2CNbLA=MH}*@{ii8AlVni(l*~sa^v_`NIBM)8ya>96Q-TP_!8{vWQ1@Gnd?^Y!hc>`b<(DG*#V$S_bSG{A{%ViG#wd2Ea-&cdu^s}HW#{2jT3wV}B>7nw6yyDT4);`P;xKH2&2Ml}xQa6;HPmL-kB?{XVdJ?8o0_6RX5N7hjmcZN<<N<<n8jHQaONT{ctt?0jNg_pSMUS5wNPf|TIY9U?lk^duTr7tb1(Wb52ah_fEn;bdj1HNAkkncWVgq_Pj^1(6v(fg4Cie-Y;h#Jh{bOq|JlhSYsGcDq_H7_ZTi5VFmmsRe9SmR@vWE(OYX;V}Z<K{o7?0-Yi#4cQ(cud7oOw)GqgRbTg*6uI!}5*)u?4w`&y^8`>V110!Y?s-$FPqtCT)nF^qZ>ty=>XQP9j06E$*P@$)6APD{Mn=TC3kiv5-8)lcZQC+tIMwPv%OCv84EctI{MQ*?}V2AAKEqWn+z@<jL4T!$QT~qkdu|ECpK+H^>EZL`^&lz-U{X!{<p^_VW6yIG*A%K~MsIkNv2}Sy8+>XwY*e9%9+;l%5i#WjY+Py|j$2i#Aw$kS)WWDm%C4fz-*3^U?1!Y#Wa{GCfed$jFTG!9)k<fv6qQqeXO}b!9F9g$igfy6_duK4(L7GQqd<Fjx3|k09P)z$Q+Wt${mclH@4(Q<u(ibs~c2Us3HYwHG63{tWP_icZoCXi0GPoYP!ssaGLD6#_-Qb9_mv9+5RRY4k>pF-~m*8zH-lyar*bFOLGZmgYcdBxhm)Md7Yqc9l2iFAPi@XNBiEP_`@V9vR)uLY9^y",501920),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88392},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13307},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
SRV(footRemote):Connect(function(p,op,arg,car0,how)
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
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0,how)else Atelier.hustle.drop(p)end end
if how=="police"then Wanted.add(p,1,"police_car")end
elseif op=="alarm"and typeof(arg)=="Vector3"then 
if not p:GetAttribute("OnFoot")or not root or(root.Position-arg).Magnitude>30 then return end
Atelier.alarmAt=Atelier.alarmAt or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.alarmAt[p]or -99)<20 then return end
Atelier.alarmAt[p]=os.clock()
if stars(p)==0 then setStars(p,1)end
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
rig=Cars.build(G,spec,spec.police and spec.paint or palette[paint],Shell,module("CoachMesh"),garage)
if spec.police and G.badge then G.safe("police rig",G.badge)end 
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
elseif key=="hop"then if spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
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
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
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
local pick=G.kindOf(obj,a.id)
flow:take(a)
street.seize({x=a.x,y=a.y,z=a.z,yaw=a.yaw},obj,pick)
end
function G.kindOf(obj,id)
local kind=obj:GetAttribute("Kit")or ""
return hijackMap[kind]or hijackMap[kind:gsub("_lod$","")]or((id or 1)%4+1)
end
function street.seize(at,obj,pick,how)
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
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
ui:message((how=="quiet"and "УГНАНО ТИХО"or "УГНАНО").."  •  "..((Motors[pick].title or Motors[pick].name).." "..Motors[pick].series),2.6,now)
end
function G.badge()
local kit=rig.kit if not kit or not kit.name then return end
for _,k in ipairs(rig.skin and rig.skin.parts or{})do
if spec.doors and k.e.side and k.e.cat=="P"then k.part.Color=Color3.fromRGB(236,238,240)
elseif spec.army and k.e.cat=="C"then k.part.Color=Color3.fromRGB(52,56,42)k.part.Reflectance=.02 end
end
rig.bar=module("Chase").bar(rig.body,kit.name,rig.body.PrimaryPart.CFrame)
rig.barLit=nil
if G.glideForget then G.glideForget(rig.body)end
end
function street.sirenTick()
local on=G.sirenOn==true and rig~=nil and rig.bar~=nil and not street.on and not garage
if rig and rig.bar then
local Chase=module("Chase")local p=on and Chase.beat(now)or 0
if rig.barLit~=p then rig.barLit=p Chase.flash(rig.bar,p)end
end
local s=street.wail
if on then
if not s or not s.Parent then s=sound(1,8,.75,rig.body.PrimaryPart,true)s.Name="Siren"street.wail=s end
local me=street.me or{}street.me=me me.v=v
local list=flow.sirens if not list then list=street.alone or{}street.alone=list table.clear(list)flow.sirens=list end
list[#list+1]=me
elseif s then s:Destroy()street.wail=nil end
end
function street.copDoors(x,z)
local best,bd
local lists={street.cops,chase.block and chase.block.cars or nil}
for n,list in pairs(lists)do for _,q in ipairs(list)do
local k=n==1 and q or q.cop
local ok,far=chase.takable(k,x,z)
if ok and street.copCar(k)and(not bd or far<bd)then best,bd=k,far end
end end
local pr=street.copPrompt
if not best then if pr and pr.Enabled then pr.Enabled=false end street.copBest=nil return end
if not pr or not pr.Parent then
pr=Instance.new("ProximityPrompt")pr.Name="HijackPolice"pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=.8
pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.ActionText="Угнать"pr.Enabled=false
pr.Triggered:Connect(function()if street.copBest then street.takeCop(street.copBest)end end)
street.copPrompt=pr
end
if pr.Parent~=best.model.PrimaryPart then pr.Parent=best.model.PrimaryPart end
pr.ObjectText=best.unit=="army"and "Машина армии"or "Полицейская машина"
street.copBest=best
if not pr.Enabled then pr.Enabled=true end
end
function street.copCar(k)
local kit=k.model:GetAttribute("Kit")or ""
local want=k.unit=="army"and "street_garmy"or kit:find("^gclass")and "street_gpolice"or kit=="police97_t3"and "street_police97"or kit=="police_t3"and "street_police"or nil
if not want then return end
for i,m in ipairs(Motors)do if m.id==want then return i end end
end
function street.takeCop(k)
local _,hrp=character()
if not street.on or street.menu or not hrp then return end
local ok,far=chase.takable(k,hrp.Position.X,hrp.Position.Z)
local pick=ok and far<16^2 and street.copCar(k)
if not pick then return end
local model=k.model
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local at=chase.steal(k)if not at then return end
G.sirenOn=true
street.seize(at,model,pick,"police")
ui:message((input.TouchEnabled and "УГНАНО  •  СИРЕНА: КНОПКА СПРАВА"or "УГНАНО  •  СИРЕНА: КЛАВИША H").."  •  ВСЕ УСТУПАЮТ",4,now)
end
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
G.lock.open({level=G.lockOf(module("Life").value(m)),title=(m.title or m.name).." "..(m.series or ""),
there=function()
local _,r=character()local bx,by,bz=flow:bay(p)
return street.on and p.car==obj and r~=nil and(r.Position-Vector3.new(bx,by,bz)).Magnitude<20
end,
done=function(what)
if p.car~=obj then return end
local bx,by,bz,yaw=flow:bay(p)
if what=="open"then
street.seize({x=bx,y=by,z=bz,yaw=yaw},obj,pick,"quiet")flow:emptied(p)
elseif what=="lost"then
flow:hoot(p)footRemote:FireServer("alarm",Vector3.new(bx,by,bz))ui:message("СРАБОТАЛА СИГНАЛИЗАЦИЯ  •  УХОДИТЕ",3,now)
end
end})
end
do local Lock=module("Lock")G.lock=Lock.client({G=G,player=player,street=street,input=input,run=run})G.lockOf=Lock.of end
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
street.sirenTick()
if outside then if now>(street.doorAt or 0)then street.doorAt=now+.2 street.copDoors(tx,tz)end
elseif street.copPrompt and street.copPrompt.Enabled then street.copPrompt.Enabled=false end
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
ui:hopButton(spec.police or G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0,spec.police and(G.sirenOn and "СИРЕНА: ВКЛЮЧЕНА"or "СИРЕНА")or nil)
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
guard("lock83",function() 
local Lock=module("Lock")
for level=1,3 do local won,sum,picks,worst=0,0,0,0
for n=1,200 do local rnd=Random.new(n*7+level)local L=Lock.new(level,function()return rnd:NextNumber()end)local t=0
while not L.over and t<120 do
local best,free=0,-1
local function try(a)for _=1,12 do L.step(1/60,a,false)end local rest=(L.stage-1)*90/L.q.stages local st=L.stage local br=L.broken for _=1,40 do L.step(1/60,a,true)if L.over or L.stage~=st or L.strain or L.broken~=br then break end end t+=.87 local f=(L.turn-rest)/(90/L.q.stages)for _=1,9 do if not L.over then L.step(1/60,a,false)end end t+=.15 return f,L.over~=nil or L.stage~=st end
local done=false for a=-75,75,25 do local f,ok=try(a)if ok then done=true break end if f>free then best,free=a,f end if free>.35 and f<free then break end end
if not done and not L.over then local step=12 while step>=2 and not L.over do local moved=false for _,d in ipairs({step,-step})do local a=math.clamp(best+d+(rnd:NextNumber()-.5)*2,-90,90)local f,ok=try(a)if ok then moved=true step=0 break end if f>free+.01 then best,free=a,f moved=true break end end if not moved then step/=2 end end end
end
if L.over=="open"then won+=1 sum+=t end picks+=L.broken worst=math.max(worst,t)end
report("LOCK83 level",level,"opened",won/2 .."%","seconds",string.format("%.0f",sum/math.max(1,won)),"picks broken",picks/200,"longest",math.floor(worst))assert(won>=120,"too hard")end
local bay for _=1,3 do for _,g in ipairs(R.greens)do local i=table.find(R.greens,g)if R.greenUse(i)=="parking"then local at=Vector3.new(R.origin+(g[1]+g[3])/2,.2,(g[2]+g[4])/2)onFoot(at+Vector3.new(0,3,0))flow.fill=flow.time+6 frames(40)wait_(2)local best=1e9
for _,o in ipairs(workspace:GetDescendants())do if o.Name=="Hijack"and o:IsA("ProximityPrompt")and o.ActionText=="Вскрыть замок"and o.Parent and o.Parent.Position.Y>-50 then local d=(o.Parent.Position-at).Magnitude if d<best then best,bay=d,o end end end
if bay then break end end end if bay then break end end
assert(bay,"no parked car to open")local obj=bay.Parent.Parent near(bay.Parent.Position+Vector3.new(5,0,0))player:SetAttribute("Wanted",0)frames(10)wait_(.4)report("LOCK83 car",obj:GetAttribute("Kit"),"prompt",bay.Enabled,bay.ActionText,bay.ObjectText)
assert(bay.Enabled,"prompt is off")
local P_ flow.onPick_=flow.onPick flow.onPick=function(p,o)P_=p flow.onPick_(p,o)end bay:InputHoldBegin()task.wait(.7)bay:InputHoldEnd()frames(4)
report("LOCK83 opened by the prompt",G.lock.game~=nil)
if not G.lock.game then flow:pickFor(obj)frames(3)end 
local g=G.lock.game assert(g,"no lock on the screen")report("LOCK83 level",g.L.q.name,"gui",pg:FindFirstChild("NYDLock")~=nil,"menu",street.menu)
for _,s in ipairs({{844,390},{1180,820},{390,844}})do VIEW=Vector2.new(s[1],s[2])g.place()local a,b=g.turnButton.AbsolutePosition,g.turnButton.AbsoluteSize local c_,d=g.lock.AbsolutePosition,g.lock.AbsoluteSize report("LOCK83 screen",s[1],s[2],string.format("button %.0f %.0f %.0f lock %.0f %.0f %.0f",a.X,a.Y,b.X,c_.X,c_.Y,d.X))end VIEW=Vector2.new(1180,820)
local cars0=index for _=1,400 do if not G.lock.game then break end g.want=g.L.goal if math.abs(g.L.pick-g.L.goal)<2 then g.force=true g.hold=true else g.force=false end G.lock.tick(1/30)end frames(6)wait_(1)
report("LOCK83 stolen",Motors[index].name,Motors[index].id,"on foot",street.on,"stars",player:GetAttribute("Wanted"),"hot",G.life and G.life.hot~=nil,"bay empty",P_ and P_.car==nil,"menu",street.menu)
assert(not G.lock.game and Motors[index].id and(player:GetAttribute("Wanted")or 0)==0,"not quiet")
flow.time+=500 local P2 onFoot(Vector3.new(P_.x,3.2,P_.z))flow.fill=flow.time+6 frames(60)wait_(1)local o2 for _,o in ipairs(workspace:GetDescendants())do if o.Name=="Hijack"and o:IsA("ProximityPrompt")and o.Enabled and o.ActionText=="Вскрыть замок"then o2=o.Parent.Parent end end
if not o2 then for _,o in ipairs(workspace:GetDescendants())do if o.Name=="Hijack"and o:IsA("ProximityPrompt")and o.ActionText=="Вскрыть замок"and o.Parent.Position.Y>-50 then o2=o.Parent.Parent end end end
assert(o2,"no second car")near(o2:GetPivot().Position+Vector3.new(5,0,0))frames(6)flow:pickFor(o2)g=G.lock.game assert(g,"no second lock")for _=1,900 do if not G.lock.game then break end g.want=g.L.goal>0 and -88 or 88 g.force=math.abs(g.L.pick-g.want)<2 g.hold=g.force and true or nil G.lock.tick(1/30)end frames(12)wait_(1.2)
local p2=P_ report("LOCK83 alarm: broken",g.L.broken,"stars",player:GetAttribute("Wanted"),"hoots",p2.hoot~=nil,"blinks",p2.blink~=nil)assert(g.L.over=="lost"and(player:GetAttribute("Wanted")or 0)>=1 and p2.hoot,"no alarm")
flow.onPick=flow.onPick_ player:SetAttribute("Wanted",0)report("LOCK83 PASS")
end)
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
