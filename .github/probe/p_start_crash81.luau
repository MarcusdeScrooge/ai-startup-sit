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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpm%8-0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCL7`0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-V&QRSb<-grEWQPyiqtk;y}1iAW%a`Q!tYp$yyD6^v|xqQ+CAH3N(QC$K<T_6~M5{MZtGAD#<ip6Ogr048r9#C<`X5xkqC(;ab1l~6i`V4Gw&jiIe$-w!}MN&KR^c&Gf|?Iz%@y|Bl%WGm36DWi;Wvrv*Fxx3}V4%`l)?2Zp;Ul_aI<NVfGu9E6sQ?UrXro?+Gw17*}O38Z}w5UB$k*buRuy}c9cIi;>To?-1tG~?P1rS-40^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX{Lug^hyWQt5NoJ906-A{z}-0Xl)rigg%hSl5N4VUW86+LP>H-zII|@zZs+6lLU(t!iOp3enNmtA<u(=Lu*d=cKm?o$WC3OYb^)jNv;l}qM1|yv<zJ?2^K<TN`_A3JoDZP~_oE~<oCyjFnRsbN=(1veultal*}3w+_sa;0_Eo)<1Wm@*_p1N*!pwg4e5?u*fiPIKqLIk53j|kD47xww?e2H{&AC_IXJrnZP9c&zq$0+_L`{VX8jfGE@(tgebLjp(Uv-sQBB;v5g)<SAEy)%4r!Teb%a)rBe$#&6tgian)UAo2y7`j9G!dJaO3`-P^r?HQ+k~&*>0CP)oe_I<4Izk>$Qz&czkbj2`T0}c%J&zv{Gh|cFtOrN?#G&yoxkUU-R>6lS5W^;aWoY%yKE>lmtq)vE?q+if1A5|yH==s0rUxto@Pain4mD1iHm}!GMTt!Sq9>QWmtt~A`<z~O6B^?8*J*}>TBobR=-<6J8sbL^SSU~T&EVmAcIxFDi}oDCSg^i4HzsoNRS%nqrrzu-^_hy?bO^&Z~Oey-v_<Wz5c-12z^MTQHE0c(17s1B6Ht)`Uv=Vh6Qa9^{9tE7SdrXln9Vb^J56N_1|@0qAGhlBMa*;JDt*8SL)@GeZ4o|J-MI#J4&uvDpH6NShk_iy($z)N%&m5K4<mMd<>m|fU$G+hcFp_{5o~tZO!d$Tw=t(kFdhk#QCXn?9aK@&?rjqfKwUvaVrq(YVsKJ^JCZQ`0ZoY{m-MrQ2~X4pemRsfkKpk6IO-k>D-;&X@^S(E?K;=P3#CQsp_k`%L`xg{Xz{Ojn3tnizQ~*Ki_?Ie(wt(5p+%lgTN?B$)%(&tLLw#EBA{P=kcF1e7(*N{r$nz32K5O(?~>2`{jg=VQa2~&vW%%k}`BO0;-xIgUTtysOMm?iVTZ<X{G%kD_nPH=UrA0kuo_G6&OUO;bdaPS14~`*LMBf+qL`3z3<m&1~8y9F}uX5x=(p-;q%q!4X!G$y9=O=80P;$tsogn7#uDFLqU<yT+fW^)D@w!Yo{wm$D=TbO^o1e@0}F7@X-((OH2ld7mfx3%e3ojUM7JqNWtQ|Nd@PUc?Th^oGR#2w@rD+#7is8cHfq^B==)~Poc*~hp5B>X_%+4LMmdDQAp@Ih1(-g2=wt`J^^#lU@ouS>(4D47g8MOoBAB;D67+d6h;#py62$3K7c7qZ74PniU=7E{0P^3t||0>jBDL$KgAQ6LPbO2^iv>oo$P<PN;#|uH1ks#4Mdb6!Jl2aCuM*%)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)Y7gO1T-XHcA`u}p?K#7RAyMh$5k3l6N>QkADi}?~1Pw*`b=57s6Veq##sB(xhXVO3sSGATfq_)G!I#d|Md7F{R;xLNX*CBmt+X&etcbN%NVIIF<v~>vA8WO>MpyicwG%G8><N{Kbj|!vhP^N9bYC_T6h$4SD>rfO(z)tG*d3q^0XCXtjWVnUPzQ`mGAF(cmUU_-4Tp)<T3VyZ<78Q;Y5=P_j}ypRj~3CBgN9{_OdKSeAz?{RB-)ucNJx^d9v(PVO8}6=gNQ1|#KF>hurivbQLCj56P1)E0D#uAFpM%Hjl^*ZNlu{$Q%GXk&`6U~<g=mrNJ<mar}L914b7yXH3Lo$rcR6en?y_w9{?<>41<M0#KYrcoif@3lV!^INKOwXiRpBzFeau8rw2*Ic|I@&FliW~&<G>ugMZQi#6l94+yHH(Wn>N&(I-Pkg96Q=gCZM^GGTTwj4bMc3n+kK0*D2Z1gtD#4S>lq43$|bADKQP4OT}-?65iwHk*qKW1%TU5QQEx9F!bPSXd}Ih+JSYi;K)+;UJ*^%X3NVp@BwbDyv;saBy&Bd_Fibk%ktrJRlK8<#7OsMx9Pahqw3JVe{U0>hIfb0AVsTOq>bKgioo1aX8h-0(&-iNTj@Y7k=^WE?m24k4xrWx9j_x4H9N^&uKO1FRk`zrPZvKfWyUlJQ|V?es=>dpoPcNur;^m>w_1JX4Cmdp1&Ym6clFRLRGhye#`=h-mFCNPRB8X0{{d7<B|X<7z+pEGO17%VoN;)xL`CGVlXf{)Jz!nSEy<F={d~35>dzU<W0+dmwa=$A}JR(L7r<>(B}Ecvz9*qEB{J?f{X97rc2OF5fG+on6+{%F&UWu2BiO{PkWtbWY~KK0e@)l2#T44ajRdr1LOA`^I#U3E$k=xJYGPrdUYlO(u*$d^kVTm+T3hoCPaa<htk!MJDyi`w~3rSTiRX;=zV#-0|=N((@jmu&c%5`h6vl;iu{6}7w8!0$d7E}-c)&|j^HzSw>_C@%Lkb@VzZL#|5dii6Zvx}hzgJ>5j1lIT^wAhYgJb~$2X)Po7>4IZ-I)MEIj2ZJKPIfjTgWo-&>)w^37f>_Sd*oDg!fn_$_~4q0^!!(o_%yoXOj2LjEys;m(lToD^dO$4NDT0{lf(Y+PtLLg^p7q%oB*)s62+nvo%exQ{SHXF>?uP1_jJ`p<6SDeK?_Wernca}m@UxJz5xRVDE$VG4neTD8v`uZ-l|Zn26hL2fDqkPr}H>Jx;Oe0(Mvq<c%pfdD$DhV1qA1*hdmThjmK6fjH~)5kraYPpKFGhnmu+w|h+3H0oFr!UyW*czrd12Y=RF#_lRRB@GCrEWRrG(sNFIIeCk#LpE=XoS|h;`x&j5rE2G){Lb~1NK-X5fIG9Lp-KVhR-pVeqNc7;#h~9A3pObyr;?bz5~n~$mO*`#8s^%V%??dcvT@6Q&djlU4SbHb@vxEMi!KH_`d2mfrpKe`X0AupjiC1$}2{!HYrG753_Vw?8ykC8v%o+GJOYdo<ILfr1Q@EI`%-%P<R=uqstW}@xP!|YXk+TwaiKS-!zh?h-$3&%~!8<yA(gd7AhpyzDOA~t3(cRtqdTXV=VX$sv=<_R)Rq5iDS2kj=r^l!r^2OPDRPgu%Mf**F2Zfk`jrLamjL;m{Z1rr`q&|H~6W5nyVNWMcBii@PYwK-m-j^%S3S%##Bn0<{9+|`j=4&HGxd5mn#)OQ1=(F0<>YZ`3|~O0v6Wu1=knaeF;+8`(VOugvD1tnKfNX(g9O$*xP70*F3vvCAyR6>C1_EcK*Cb4nW-~t_wzzuV0Q(B?8rOKr$lrdNaiF?=}9(yHAEYtf(|BzCxNKxET73$(3vfR$yDnePMrmo!&5@TAM2+dU{k9Z(>?f!D7PzqlB(B)fu~Nd#3ym@IyBJYF%WJQYpcs%pacLiB?O(gnap~64v^-S<JR&>c8+Tt_06d1YwfY-o;8-9}GX_8>NgDPsFHNDD&@J532JXF!e@#eMA<5=vJtPPpv#wX}RcV%G-Xw9i(9vX=<MYd3tz`K)yFy93JLzxX25OHcJP@Sw}deO^s|~92o`K+nhw|DEF{eRD*F`pSBtzF!9DbZ5;s3!z6MuGY10!t*ctt#GtKL+pOudyA+n5s9PoxRkSjRD`5ZCyH)EAI>kl`SIU68{BB1ti?aB%TMQ}#nTIFSc`C*~bygY~kVUj?0m=a@{Fsp;8RRxtC_iE^uCx6l4T!6H=bY$PU$ki(j^i=qvfd_PT#LoY=VhI&8SpJ$=MVQrh_;IZq@EhL6BuQS9kFzj^0@-wre~+jTw5!*-6Lc{lF=TeAlVU0zQyoosY9k4DC=H`<-hnZhKHe@mpo(v0M6&-lg*GrWaqW>DF!JtF>&;QT-h^rR>#)c_87=;mP<*+)du=^-T%|?l3=?s6?Qr0D_1uj(c~)Fw1yqa9~QeUWR4&wdy@0Hv<VdA50;Ea{pS0cXlgGd-ZLbxWtHXm@me+}O!%pmYN1M)^z<l}OUyl7mvkx-fr`%rjBaEbg48aRiOscIQFf!Zl-iRkyaSE;uq=6lm3V@qRSDRe(OFwXiEEfzwGeR1Ozp-L`MRYp*!)3?GT)p}B+rpr*Fh9-QIoM%US=U#j$9;LFo|oAC~lZ4{5&G;y*N40Ps;wwB{D{`*RXpmu!qUQ8HhZ<04Bi1V3nmFE;&tUR@zGT=H2OnQ;Et4Fz2&NhM9&EFDr`tdT<=PvuUN4)>&U8|Ji{{uD3=Vj(%3znp*ULpa9uyemq>=3c9b_;pvBYi?k9Fdz~fcL~*^XYdpNsLEKdXNT4uRtAtxLST!oS#5s`YONMuOEZ(75c(ZU=WF!XpzygL5-sH#Jq(lht?TYY=bNO@eWQn<|58acg?Slk_kr)ip{-2}ZD`(Ry9L(#?${;Zu>T{%ixiFfyFqJgW^Z}NFy!CZxcgjYK5T{TQ>1U(3A85#^!-rKEqFp#QKE$K~Z83nP8D&GRnYLY<?MzT;C-yyu-LE7da?xN$v_Z9RlX}M#C`v?QxDbR@N{ZELkp^GDHIpvM-Ih<7WaU7OU1aDWwfl&_)O<7%P{v~XDK)$Z(=3p+>rfx8`UnDezna?vMIx|6kQPRS#<xOgVJW^rt<@vuse&%mn|oraI#1M8U#SM%U8I)2VGCZ3@{iZ+f}3pu<jt0(T-M%e7$58SH=m|Rpfo`cbHbHf@W4HcjF6kH3-hgi(J{5xw^on9<F9XoUBee=OXgd9J*q7&ohqN3g7vbDdJQ-H?f`uPq8s5pELu9RcSHe|ttb;ds(EJxr`_UBy+u9)*uZ{RR~MU-8Fi;=DXZW|cmaz@<yi|R_ea$@c(_hT%r6${B40YG;CKWrfw%V@jrJd8FY(phakE~TZ3??K?81VK_=mOW2Q$+g0sHG<3Wo4wc9nB5;$YE10j2GZlG6=s{!^sX`u7EtJxLpQ?F(t)^NB7deN>idBgZeEAY>CO`#61rHY7BvMoTcNH?DG{lVN243uXZ~qu*~%c_;;4s~f3h0_(aUgoX+i$U@mFLHL~9B@Zs@|0#~2>frOnboX4N3<n{-kqZ8#aUer5BZc=fD}+B<-k0DnSyGvN6wqX0D<-Zpu-_!M#K3E}<D1t$1(=0oJ;fL_tJgg`A5yVGXQ1{6tK{rvqk?cc(MwRsWk;gOI>}5g>1xiqYyZv6pxgpFH|SfcyF%{&tJb~0PsjOdhfC!@$iw0~I13L|AKk2N#IJ!C-vht6fi>XV!TqUZrv*mUT%LAI7nCUA79EA#Md;;kKqNuh<r*50LWTI^t$QgeQ3`9K{iuBNh`Ef2*lI<T8jAAW)m(HsfPQ>^g*1?!<FH2+V$Xe~06<Nvg`h9(5d8DOZ<T>5Ou3}1p3wx%lhqxPz1Vu$fPRNjN?lozGGYNezVQN+eIQ|o7jFhxu6r$>&nO)pbKK+DB~eQHtd{bQv`QK#CRbcbSb_Twy`xy4B)XF&O&Lj{jR3`db*mfaCwxE9V%c^hwwNz6;vStK82_9Mx5a?dWh%)4x}DnI<Z)X;BD8@edmig=2_8flHq+ZY|GSF*8%m)kSEyS?J3Kr;+s_9xi<#Wb?LlBv^V7hK%_t*H8RmcK?_<yxcrk=Oo~@U@l-mMAb>a=$bD&bLqYRnIY{|=f^U0r9rLN-GZGS<T6Psd6Bs1a!EGjV(d*q}C%yR0HdkkVd$yrE%J5ah75SIfaPN5NRk0wL)ntwq-D7JhcLdx(arKVaLcZ}Q7?)kmXc`gviF(vC=6@j4Dozg_!shX<oy9<&8fixim_-3zdhN}wZbRqhY5yM0U&!Jron1Z(Q?3y}{WHMM?0#dW1kkeXWaOj_)B-P7|p%<Sl3Od9oGniCK<<^tA$>D;ezJ_t;ll_<-E%x}Qky8N^N<f`k6~7XP5NPlu{HQ9?Zq<a{!Vik;ernukQ%i4v0}<SD{`>6Tx$^hRD?1HohC6CJMzGuWOHX7%w*!yqVR&bA_JT>D>&jtBel4uG9{F_~4L-oZT&0fEi^wp<S3|P>0&csrW>|5lgApZLD}{9@HN5qM1FF5&Eh;chdM=$J)rjr|BJ*{5u1(sVo!}y3QacNd9*nI0VWP4%+~a5OqT_ky3x3?_TSeoDmT6O=9F%X^65%oq`JOJmf)dVv`tV7p5|WNNk?=Z*x+B}}mHFd~&=G|EVxes&7bR2QIy@oNB$rd9f_H9uv2f-Ug8o5j>*v>rMV$kp+Lb<9R+p}aBCApTJ_~l%kg6h^28<Giaz%R#@ze>nh2Q&^^08&IQWPkDJ@UqqFXvd=VF*Fak-6}EeeO?$D;$B3v`!^MyiG9<2OQPzX9Ff|A9Dx&=e;T=HUON$gi`OF1VQet;jX`b8V|rdQ%b>%@mo^N^WP!q+wQc!H>USmV74V$EuCJ0MLu(~pgVx4Am^c(=+4x_p8zAm+g5DHX}?C9a0-hutJD+BDyK80M-a(PvSYSf`VML?qb^`qY`)6FK+%t}?~KEiMVheis4x3OWyH8`xY~Poo&ss5EiU*8f^MdRnEofiwhq=+_Y!QAF34;~k=W=zKk@HRqu|e}OVU$fumbqIhB8kZZLE)&(JXJkTd<OF;^ac10SN=syfo@uAWo&0{WUaf&-VZP6~G?l%r}lYk)f~He(JYS*m&TS{tFK%Xr`tn<?p^2g%C&c@b0J}VV2h-GSfOqX>Je7DP9z;xirJi277VV%F5pXM29#T(wyTDkHVaXdzm7FW(gs!66O!}-(_UnLB?K52V(JdX#aORPCFtufY;@4#n38#9Q*3GQ+Z{K+`!*x5Wyqm`Bg*M=$jc&(@9Wc;I>PSr+M7VrIj$2x4^hi${**Xw@gwqEI4XNePv2{H7V9MtdBiK4NBTce1Qxh)Wf!;6F|55yIOv|JQR2*zgSORWr(5Q8(yOyVk2$&L<#k>R!m_pT{N7*gkyT-tm30Pf7$A4UWT@bdL0$Sr)A9>2C)pGVXr0!hHYm(mfq-QlW9E}_LXB}7?|*`fUss1uRp*N#WP%t7hx1`R1MAbZBl3;FT!g=v$23zH$Ajf1l~6?QT%I2+2jn8bi1u0dDLrO%!5zP>5PCU=*2Ho<3DWVWVZYTcAK5jI=i%rS;uXM{%Eg6?4l%gERYeox))w&8*3bYAyu@l@sh2PNk8BOl25q8Gd=5J2t{U~4hY>nLiIMzV!1HABf>(%%iKXNYDH=`UXuQUxWPkiK2D?pQa55m1`A=itZPh{P-KBYKsQ`XEroT~^_E&VNu3j&d<#^%!SM|#TZYruOmu%l9ymNiw=S~{@_0b&LNa%=R0ABtOkx;?_e8VM^RI7ylip#PQ!eY*eC!dRj0=aLSP6ZBOL9NMo7&1m3T@LgL1%V0L2@6di|8%=hZc4hMf~K2x+Q}k<|Nq?{b&IuZtL{5p$rrE`sYe!%M*^ne<I`V=_H@ws8=^2GM88!2*{X^>_0#GtKnO)qscB+#=gY4_@~V+2ml96bx97oX=cdGR5mz+4z`BF;;CHwQM!Is*bfDO!c~ZYg*1Eds=Njs(#7Uj<+}{B23~sm{;m~FJ5QxlT7rBj#X+%*T>jCnFPu`pQ2+`26;y!vpW$5UGQCoL)AQ!xw6uNJOL>*?*4C94o5Vm`$9{#f5nBywS=i*_p?6$ry^7W{?W?phz#2l-S4|S^u!bwvs#YX~sDh$(S{C@Tp~KPyU|=sRF7#R(+9Sl{s`**M4vru(akURUPJPf;*SQGTI)$lVW48QJx^iFV+xdWu{Gd^xggSk-B3ycl3@{btbOd+>K|L-d>N&XlU$&MT)oQ}F!s9luiY&2U6~vOV;}t6hAGAfz9&YdEx((n#NcOuey_v$qy0e1TrKoJJ0R3uZ*3Cl!YyzNKh@9W~;;)W`P;OUPS*s8N=*E3Gff3~(QBL|+a^1w*AKX0IsWf7JdyuLj?Q&tP!$@rA=mASzMdkz0ZG7-u0dz^Ys9r^B>e+|Ss*T_m5Rlfy)<ol~DZC^{Lf(}EB3JwBR;F#XOtzx#sM>$44p|xU6DPeOLAT8YE{XgmZu7zr2OuX`m0P^%@T+GtEBPXlc!Bs2(OJ)xS3p89IsgN$BXd%uQvsDOLO3h2{Ss7}=1R*zdy)zPyx?cjJD`M9)jVh!@~;jo1Ay*=(q!=%7dG~2Z9J*>(mo0Tr%x-~f2U}!ZvPi6!h7|r51r_##53BtozT;XaoF{l|2rEaG%9K<w-dTWLpLh$n0b!6IW+$))6ZKy07_mlksh?E+{vFKO{oH5FHN*iWKmrpK>IR}qRsVmhjUGaQE&q)RxR*AUh#M=Vh-XL#Jwx&g$HYl<`N`tyvAl<#{^wk(6Y4>9;B{`t|$hXx*aSuTFIhacuc_QI$U-lWcj=lfGyq>4g$lWcObWJ7C7zttCo%(;suteQyZqhSEqvGDEG7ol!`#)KXcljD0QtvG#az5n*Jg-OD2)X$#<J~sYPG>h^eaReZx1dWw)}=O|%v6-2VQREFLw>whx_zM<*bxNh0OkqH3G3TZ7xrXB3sXVgu^LZ}|8ABKb!{M|!UdvqRfswzam5&mk6?FMgOBLcOF&#h(7Er`@RPa6svdClPxhx3%*r^6{`J3Szjk?spf)!G80Nx}Re2pm@x(3c5+qpq0aG(jKEwBKqqarj@`Re~vC560UL+x6VT|r@l_4NTEB$2~iJrEV~-2Ij#oc<4`1P_bD>S2?%1lAKUSDp{O0t){1E{g{(emQ@NZf_ePsAGD=A$iCy@DN*3_MHR&)Oq7X1`P|;i1-JY|kAVEsNhD_5{ab#z>0bHyw0H&N*Bv4rgXk-#m2~1&yk|YM`Nq`_&UK}B%lrp7MgnX>mc2vok8c6_C09F9-B{TiF@TsqC%Dex}lTwG29YzUg=1JLOdwbBGy<5&np+_l~A>{6k93lMH?o+S6YR3&+E<qRa1Ot~V_2E(l&a2gcB9KOdQ?pgszfy6lPQ~qR8R;0UabY;tE!w1#nA;}P(6o#<V7pkf{)@r^i3+WvU@&WzFCsy-Yu?h?xh|CgbtM8-_}fVc*|UMo%Dax&mdW3zgv|k7OZ9Ma!zr*+8bW~%O7GOtI}PA^cj7``7dmy@td0jV*evE7pOek8ciZO6C_YIAF#?HZ&yBTSz6oUUzEwU9WdU)(kHc6z5|Xb~QE@abb8{#@NDN#4LmEG_FYO7N?u@>3#{bBYy?MszlX+Ku^EXFG=m|Sg@7^h&o9^5hcR#Loj1RvhZJzy8E`>kg!jA?Ck^_P_?BXy4gJKv3Ij9&@M-Q0>tpl{{W}tB`sUvNnZu2F%f|KP7Pjur71Rqk05p~N2FDHnWn?Wg+$n)$kNFZ`kgL^!8QhJ4%b8UM_ftIv;8WI4yh0utB!wJ`Ep(wp(jXj03<QEx+AN(%_`ZsUv%{nC5_cFa&O+h@tBI_0vrY;ml-xo07ryI_3X~XqBb_wWdrB9p<6*ktTeSHv-OO>9UFCRa##bK-Fkh0_9jHfzDWiy+02$&X?wCP?mjhNrg=UTOW2WZ~{#Mv!lShrYaP?vqvF2$aKo^IQd=X!8@oV;)|gW6ye=>zgkZqnqkRC~7_Z+DkQBt<H1jxz@tu%qMx`cMk0stby|6b|oPdb1fmP*{m4!K6Nv%Dc5~)RRCE4O?o3JqWz(tlW)jl&ggniS-D68`zO@&AX$)>PuK*4Cpv~^}2Ib372%Aml77kqF)?A0TPYhhLX{uazN3igiN2fk2F9{F;)ILrNu9sbmdRjn=U(06H|(U+_|o<Th})W-o2abIDU-%JwMgi+6E~wjRsy!Hvu8hv=%*(4UNru=F_JQIz%H1Sr+SQB)^aqJC^V;(L&WSOb}=3oTyAJUd4*fJzQk6_*4@9CovWqZt2C9kis$_zd=Kf?Sdh~+e*7h>QV$4SE}$GxHl%M(`hNdx7vC~irK4=|Av<1qcsgkg|aR_s6$-Vhj+SrQunHX=Iw$Kw^xGv<;30gUODMRNdkGc_kpD1|Eyk}T@3NJLslQiW4K4G*QC*IHc7SI@41f96M!jl1`pP`Qq*OCI)rPHipWEoA;?Kj9$&k(;!NFt3u=whMQLZ6WslWbG7vLDVKzte)BO!IT4W0|nI6ZQ1mA7$N$zw9c6)>Np7n;}=PK0ggf&>S0l+FE<W&~^)IqtM>(VA6t+gOUM8>_SfNodPAp2W@998)XO4npX9>QG!jd6;R2Vw_mh*ONX_<MhQU<k4<7*_ZFKKm`ICAnWL;EaRUsQZcz-9~7uyKMo<+MDI|-0CQq3{+sy)5Fp8J;YgYA{0*t*0f2Ua>6jy27|CccfA!+MQ=uy{&HNB0id;T%^QL&N%L0~pf7qN7c48AJb;&5B%Qk8^}zU1jj9UXJL?29Zw>9HcluD4zOg2ZX|W2U2H11xKwC`5IRxL4eAgztP~-LlWW$x1xK-*3N}S4w0KGZFpj>R&`u@J)Isgf+i1`B&=n=CEs^A3`pNBW3kxg{HdMCFXBVd&7cDGT|$g~ii81kk{WOI+759%d&<HQi&mYI28k+J5oqtrk_oV}$&0hP7T=yt4mm(5NFA_3KC#9UUN2hy?QM4>8(Q^+V|6cSxF5x7&l+V&tX(vxC5!YpkNK=2x<{^K@5i3317As7ND%wJN2Pbm!(Mt3lBpVDTn3+a!k9Xc7o>8`<ISD_{zlELg-@j<xWaS{BHF{n1c*3!wUqTbRms;HSImby2FVF~vP-VLSXFPGzeiW87+Oc_?gJ7KJEYU-`SnPsRCagBIPo*|VEZcM4Hlpga+b|jt9FHRIMMD>H~0`Pa|K%=S$F5%(sJV6vA0A|r43$PV-p=D&7%}Lw|9snHx9RQZQmW6dA<#jK4IkXX;y)RTS6{s|rp2jKY5dLohfng?X$=lL4&go-fPA)9BhqO|(?efjtXPjz0@uRQ09P*?px)9{WHMjOz=`o~fo+V?gD5DC&_%q_ReGEN8cbqV*Vf5Ybgj@@Yx(rX=@PuD3HWr<NIH<Cnj~mi30t8W_DWtSC9fJ5k1y!n&8xH6&fj#n5UfsxIQ3-aISU$)DHDO6J?eq@XA@2GbP+MxRax3TlrdtUzq`f%XoJc1^ZZ)_zI*#d*@yr!xFLOONIiNH*2A=AsvTfRC$j!#|v5hn+SdAJC6ZO$}H-h;0#9$e*>Z(Y7g_=oeoc)P0nnX-$nPG6elZ_J!GBNX=z_10UpS?sWi$G0GiU+XX;{vo<;RiZAY{uKZ+$16!gK#+2%zi!YDxB&nlHlPS&;VLCB$HQs(^E}V*9tU6hX7K+e`@yj*y38fSO6-#krnfF-1j(L>7c<=4jP2ZL}mshY%Bb^B_2HU#9q4P##Fw%^at9i8t*xia<LT5QJY%%V0Sb0;9QQ!TB}i2@Hpl}{?11vo%uUBKzDdqEgbUARJ~Y9m})#5MK~V(#mo{yR&gie^=Y-|(K;k-alfmO>4~q#VPx3cb&h~^J7#QBXt|#bfyzXb<z+_D``^j?27~ajiV*e;njJ(SEw-E+;Z8QJuDE;z>AgoHf+odXJ{!eS@+z7?`&=xNvVo3E`)btv<_RC)D>|LnuuMd-&o!7oV6cJv0YcU64J}TmcXxS9NTI83Dt1dogZ4UG-TF#%42OVQ3IQL1sTc~|YHCNxMM+P3F3EEKbT<tLv`~5nN6_duEKps6@Y=tcBHTj|FDt=M@1arPUCx}+0W4G^3{}<Tu0YNr0$LDnxqY_yO`IF|Z%Vlmw=m<4w1BaMq+^AO0<narPTy$l@TqQKo!$oai(&0l!#2<OFV^A~KLiL%V?esM%-k71{i4@#$YNW)%A<Ov!(W>PTJ~nlmax}*lL2932IV@mtT7vbOtQ~LYrT!Xw;B~^*8Pj0;ejP2R-mcMG#7Z5vw^4ptCkR5oOSGtR>f;L{7E60@)=-YX_3w+<WJGGnpKC(mN@z<^7TH_RhWf9-TO1zqG4FBpRFD>4cyJ38(je~Rwi`dnDz76t$UMJt3a2cpr2j_%FvcwPG#!`<1G<7P|dlycH1=5M4-H{HEeKzFh|hDJlJ~Q3(ip&i3bNs=Cu$)>S}b-9+wR)+=LGZD?JBbZpjEPaK~nXGJ#b0(Oc%;@i@-!bXWRDju^^A4x=&C2G6GmwinwG2o0E24qI$kv<OK_pIC&)c|!u^?+fhMCq3&_-v;U-2(+jy*q1vNP{@G&UNbL18=JxO(T7K?u6Z}85Jp-Bf09AKv14>FnvL1&`@ZF7f(AX}B@{{-X|Mv00rHf7nh2cjq_6=zMF8gDItsA01K~<~nND(CHvl&PH2^!qaDJhDjagyjLrB5e3_t5lT?~tOlr&}b8#p}0`4vufjzeCE5N}f3Eu!rq>ZOfYS@{N<b@f!?Nh$5iM$`6K(9D<u#a2TmbG^&Go#C`OG1FHddD-_<!fnEkD51|k#t#MqTA)JugvW!Zn~O%I+}q^dIm>p;E|C_0beLPq!V9mcNh9-f%~q(J@22M&+giD0SC(QqVP|PqwYiEm5qs2pJyQftnU^Gj3!24enw<#ET_anNf-jLXgoIc&fikxoXT!57SRBItw(g^k>G9uj%iX3Lgm9?C8+Jak!U$lPeK1hNL<?6sgWy71C>f4OLyCxqNCrt-45Q8j%?|8ZeFZ7VBP_(FkPs-gz+vmXw?rz4I?W!0H%i01I#fLX3%$QH0E@&`)Q@a*_T;bf5N*%T{;14ie6pYq;0f&{AUW+1WXO~Ti=FpSy_GF_cp(Q&3!;>pke&&{^9hhh$)TF^j&8Y{-N@~g%G((W$Uhuf4NeJX>Ah(N!n>Wz(18`8J%;V7EfQj%RX^+ls&p8!TQ^K{jTJ$%d*KSXi99%jUN~<CgS~*jpQ6t5<tZab;g<l?-#2&>OHe4HeJc^$Sw_S-Eszee!nbP|**^u5|K!&Gb05P0utWa;2w-yp^`q{t$ek~UXB4bT5ytZ$Jbr+&OOlTSKYu!M6puhR5l_C)OTZoUykkQzCW~H`mKCjxbEc~3xdj7Z9ci(;^_w^W{3as=_l-L;eIxcN--J`h4x%%1{BG|!sKbRfXdMf)!9XlxX-ZX=nfu?A^_H^r{sVD6K!N>w8!lJIxi1dcJ^+4epJHm^Wb;!GrCo#t8W9Q`eio%Pn`eZ#KBO9N{sg+7YS;&B{Q*yFi$HSLxjmt*0r%Dg<dVRYZ!?({x~0{DuBo6cP5lDQ)<VtM;v;3dF!h!`E*+Df>R1rRQqFb3FNW%*ZQW*hlqUWA*(;fU-AaTpT|^ea=F2@K>9Cg#@_IcPammxyv}Xpty|XA?0hD>`p`|lp$M9ZIv=9kQ4db4$^3!=<J?nqPf^OX~s*=AhZvm1i)-Wo3g@n_^Ml3o~xAopaVHOV8kIG(RVV6t7xn(bAw*!8(LgUcEcG@3Kxzo=)bAWFDSe!5}b`;a|EWra0VZc6GCvzZJ-)p4sf{deMKA&eM|KhZ=#H<2pQ-LkSYH`Wek<hvzl%v;dyB)6UurQR!MG-hraYB*Y3!aP?%76ribfZB8`#+_Db#Kfnr{XbVcX6I{34rmvNEYG9Mp_pL|CmE?1^FeV80D~ugpS)RvEmQpGB2@*HRZQHVUYPq(g_fH2fs#T&S8_ucSqXUikrb5z_H2}@I_@hBS9?aUrqB<(ESh)>V8gx%?p^yhpS*siQzV3*~^EJPhZ?sGvy#egPKF@9O+`o4D7Zf$*^_AmI~!K6wW95GYl^qla%#>-FNFD?KdSpDq|Mqw=j{>F`1nA;iXv66(;*m%))O*>S5Ma(JK{X;*#7sNA$H?)SN<=EanZ$?RV9f6_W{YX0p{m);dHKrXhB=wi6@?Bt7H=gnYO3kSaUa{Hm&5j#p78D1Fw@o0fog9SHwT;J>$S3N>gI<$4A%xC9Y>2M;>LkB^#>9BSWQl5~eal5=!ZnRlGytKcet@#!&w7mrR)rF14>SkfAQDbyH6XP&Xxs^olKJH;vBx5uyl`F^Kq57BV7-~KRi`&Gf$Dwkkm3pntXP`g!F_)@BS=4fCCxe78%-Le^w9*gIbR*0u>h$DygZ>+n*?D-xfB?Fq&=fIw<HGG7UKC+u2G6R*!*XmK)BfF4wuraEP(3;0HGLpUUT~al*O{gUxqlEE<AM5+W60+#a{RY%38gOk0e;A)1QPAO1x+jx@qJ09qT9nafUy*`m^>P^E3j~_ky0zWziV({1;wG^>4KbT}<>UBUjYqZ~hGM^We%lHNzK!gax(n3i`>deS)IW(A>lJi^6{j9=>M`0XJRt8pp|Es6+~m|(Z?`(;xlFzwZ(rN1v8PAm6aX{s&InZ+7OUiq<zkgbD9;74)-8DjLhr2*J(Z%4ALohrubfNFd(B>y)%rMJ5O3X=Iok`$4G0aQn@R5opL($cf!;E9vH!l@v6}5GHD1myby&+)mQ(mQVbEa{#;Qx5>YhPAsdGr&MFM>=IRsj`Qy1(kY^9r#C#IidgDB_X-0L7``nHv|tY+z-rp<0Su!L<MESLUGe2q^_ccnPQqW!RJ*L1m6<14i!ErM40U%fym_cedazGs=|S@$$(z*9Tnh<2{XGiUz`g)AxaR`uo9A${Oi4{F;AM24HCYY0l;B&8>MS=Pgky<Up?IHKts;8s2XyJV*X?NcyV$DCp>RrA~vm;r2i<u37`|2Zcm#LaspO?8+>{9bKxYLPTsaC%n}=Nd#4-PifrPI}jPzm&?`X$K~H;rRk*t<NxITy$=7)%~W+P{RJ`&GA+S!1QTo=$T=4+fx#cwQs=?&s6VE3y`z%3#?Dh7^*RkkQjZEAFECr1cuj}#t=t8uDTOytgL^b44Bpxd-cpmpQ9NX4vjeUD)*)Hb1aOAcaVhi*MJ0rqhMR_^hn|MD+nnqq@h6WI=OTKw$dF3c+<kqz53$|^Uq5J8mbAFtk{$8qY&P-EXnmTaFC|gt;@u$Hq_0KiIvB7P3!wP^B=`G;g11wEs8Q5D#GU{9xZF`U+f}kh;r%QIc90yA1XD+C=!pUTK<*znx#%{Bs{i`nLs-p(T0n@jnXAda@;Ic<M&DhSjSn7zPPjB6jjRPrt}T-+=XlEurKQf>G{YkTMB<+n)Bux^CY23HP{#dFY`ehI^NpSASSvFE}~rcxA+xcuNuyf0eqDJ`f<<<44|bQBw=J5wF3a>1k3=)0LK7y)F$6WHmTkup_PgteHlqTa>sreUgia=dLU_pBFZ59G8NKGo1qJsh<l9$qD@AEGLkSfVx~zvRZ7x^kHz!*Gg)d30k%VE6w0K^h4O<$BASt3gcRBcItY+pC`pHypz<5!Riq#_lFck>Ej%IitbLrudLs)tM&i%%#=!ANA9id4zv~+vqljuOisk00=m-jZsuFJhfzqfcOll%iQfY#a0$>w@W`1x(u~ya9iejOoj=ySX8>YH(0?EVv@E3U`h5GdDfKo}64L6}O6FNzGJS;yoTPO0`gjKzw2&+_{MP9<16XfG=Tpu$fLxLts%7{|cGo3jP@^%>8C!4$ENC-OlLP4sR=|uk6<{%7943&_3yd2po8dl@O2q)%eQ>|KgbwYAbnP#&U{OjjvmBi%0F`GPMavL)PJc4Mrp?h2#qf<m9V++?X?KO_90P{485(&@bf~Tg6Lz2e+XRo6IOp$r5e>~4;Q?XwrGim2MYeL~>biUI(p`&24W)Md+EY&Qh;Xk)iGWKwlZ)PDZO-l&Xi%v3=sq=8D5i!a<Z%7#}cL@=ykS3=|XijxW9)2aEj*6)Cm~uWWaYbBESbJ;48_yVq)a{jrcmj6I_J8$!K?fzLDjGLChkbD-$|u)Q4P|$bMug^<meeB)R_jGYqwN1QjOg2x6eV{?$RuZU1(`t@mtFz|I~R*MtHy+;93hQGGR54ZJ5HBP!()+@o-{-abKIzQ6Nlk;Xj4#OvX|;dUWd_6N}E}N$mxha<Y+2K#f&Ati6JJpNd-j1cNQNKs&!mU*nXy>-Ae?~%ql5J8m~@bRB1!L0`Hqp)lkNV(8^+tJE>q<a-_OHC2J(dpmS1^YlbDim^z^sUG9ibx=ob4DPlPm9oJjVSJCCM`;2cgC{guT9lCUg<J$l?v;t@W;uS{Y;ury?ZawKzYM4y1UPyY+vWHgSB3`^^5iDzZ+Ke(CujTi{nMsi`;5`UDOTw(P*JBifNH4CN%IXqkW=ksed;yN*<XK#4{&N|jxkgI#$o%1VLcj`Whm)w|$3ye!bAk{IDhrCGGuo<`ode?#1CziKsbEY=<D85r$*>t9f1~fv3+#tJtYMRp#AwR!udH5>2!iHI`)N`r!2~o!f^)Cl&BOme7%((%+iTxpa;}r%meDKLZ?ni{9rkY9Y@oN;C0q_%Ghh?MZ{&!G%73CS%B-U@^&(BDJc=z4V(<Z2-*!oJ#52ZYwcqq#iC@H!+D<-r)5=LSzpLmH+f*!OycFhP5`OW-D^{C)3-lnsUn(mSSemK<2Vp8*E-JoDUi8uCO2FQM?z8IJ6mHnX0?X^xkzs@SVOE|b8)X`DEbO5W0S|cAzYdI(T<A?IT}86diN5Q{^N&CqTHv1rj!4xz&Ln=`8Gr;W5yr3gf5_HU?iil?`DrvqLlq?RLjU-<3DvxU8jzE%cRj;N>AM&S+*EGDTP3#U3>N}bBG_h$`yg@1<pM>o3lKcE`vcQJs#AOPixiuJFtmoQ(i}06F*jy0-#JuQt7SyFH_0@8|G>WBHsoWyt)(X-Xc9=y=el|)UEd#~A=}~}nvOjb(8@rjBmzA$9e4MM1+_&$%vJ>@J+;@%VmRY_$o%7gW{>-gY7^Wrsug>2Xl{6#L$h{o%IjpxvwVp&P#=#U<>Etnqme-)36l1)h>5wpn+UY?0((myf-wnrb36`P><3uC0#Klptz*?6<x&?G3AIcqWgQ2l-BXU~s#vii8twWN|8;}N0$iL$qFlF9KMVfZYIV@eksO4eY1fBBoX&*cTpw@n+L`jq#lNf59L;f-{hotc*~$Rw`datj)&tRC>jgJB(A25q1>SRL{Tmnw|BGIaS>;IN?nZNK^Uw-&zKar2y<I~zqhdK>gkKey(0Kb0g(}NebwiS%`IbABX(|ngMZlQaA;H+kN0Ky<%_7Q=x@It9%C07Vt#Nv^6+9UF%DaRVMoJSqATjdb7gnU2Nu|Q3U)KsO2FTZBeWt}mE@O|eZ6xvDd0G$RNt{-{4<eV1PlvlL5CIc!JWS&eNDBli&cO_=ybxHgYpJ^>7M=_gu6-Yxi}gmibTxs4+HCy>zckGAg_QHDhXryl3NVt+CX($g!1g9sjLmulte^h?ohY=uEDfH0IZ6hu9oigC87nrT%}0bbrgK+KYz9p^PpZn9Ni_~5&1Wf*5I8|n47M7BJqiZN<)^T13pJ92;1hT_AZdMbwuT(6fVD=5eXyJoQ~TwOUjWSrg445H*5(86ToL7baV`%e^b@g=#`6nOm}E5~UPA9u-_gEtk={RZXg@%)2MS*tS7@qz`A^|FDe#O)GpMUin=jtKT}emLk_cASV}Vus%_vAGS-o3IBS)b$HTk^F*-dscglwDJx*yVT8`8H*%>VSkMPGk=6kF7vY!yY*R{h*5))3l?-n&Gs>EY3PU8kpZ1ZF+wI$f4-To+3e`lthkCeav#hvw3Pny3@5vD=aRltcN-s+;>(5SkZ-0uq7#l!4bLi)R&NG6OAHU`7DWgM5}k3t()6Qx$QjTCj%;)8Ikn9z4snav=o*d!9{;IG45iVwo*_aCOzx%v5c=9X&Mz1!V9WGv7|c@<pAMt1S4SxEZFB`W^|!6e}W=hUv_kadGem8K3L;d6HoMjpZTHrT}Xj%1xq-L%MkH2y+?z5JnpEd&PgiRsLMx)MSd2N8p+(?rAEY-hpTp_kChT+v5gUd-a)X@JcG{f}9OLSWU9B-(8+<&$Vv<&RPY>Iay1=mttMc?OZQ1p29{JF+xZy{bm#P*!{JY;2&wOlGC>J*7bETcH^hcozf=)I(-LBUP%o7+42yx%;P9MkA~k1Ro?Ix#?{2&<i-`Lrm3H~z2dB;03pIpZ>`qzHj0FNO@j`2OKDaj=SOcFIrU2=G?ZRvu)<<j83vPwj@aq`h?e|!GE#@h(bd+@86{ez_g)-H5h(MXVH&M+v+(1}X67YdNHUsg!v3nCLTBQ71nh}|%?*ATU3lJx>Q{92`V)HG&huXtIrQImm`98Kk8u-D%hN4G9s}aH@DDtHv$#mbu)rcJPe9L^qpZXCLTR}`KJB=fk<Q)3wDSJdV-3;LEfi}~O3Ae>eN%DC28av(z5mTyjTgUc`yLMah)C%Ogvq$cri(-f^Q0RC-^7h1V4^XlOH%tyVPu1fz{zj)tHvX@l~_oBS+md?Sa^@5Y<>R?>EVthD8VZXP?5CXeeBq($ver1V^NVAE`-hJw=M|8-|L$VZa2nI!_pm<m=Lqftqms@`$T2Xl7CdDA%<^W$IEP<LBHW#LMt)gSD6p!JCh|i9cr)Jz2gST0B13td3j7S|INl4D%x;3ko{)U358;{YrviZ`4)6+2+kf{9KVfrH>yd^!bPQXl>s-qZCy=o|JxZMp%zhJ2YAsr=p6a+VZsL(E>8R%IVC=WgqluBxvCz+eW?1U08L*kb7?qw{XCLkSQst00q`2b{MQWk2LdhHtG`vy0hl0>c@aQ+l92Tma~RjE95&!~^V8FK!3(zsk5_Xh|Ff?+b9^c&7xklF&@jbon&wxEVcT}vmW?J=(-rtn3Ya&@3=d0k!gFV<E4bqET;R$CkZ_Pj6be~9c`;4Z3$d(I&LKxq8;7bnAmXxOjqEizVWuGs*n3MN0kPjE%~vuZ-#Htu6$JKWJvu=YEb~PzjC0T(MbYiFzO2(~S?V$>{+`;wzzlcSXeJ2DOy$;90${}mg~7vpUWKM0tK>$EBu8>K2iR2vG3B6cKvoQ?#O>Ts*ioucs7NgvdNtgX7yTPo0_ylALj-x@iBT2MLslT%tARTrcq4iEm$EIe=1??BNTUabER8Lr=hF|uFPdjk8m6oQNfhk4lgkXm(s1231%5x#rGmNM=J%_`5XnH<<sgSzyNMf798^O&7_SnY17L#=5BYnK>ML`0Y?RM~R`OR({g|J<oeeQlbs!=|P+_Ep$W9H2R||pa?@tZn-pYp|X676B20aR{{RH+b!H$o)knVoKTi=AO#5Z33NvgN5l=M3A<O1p^Ff!d_gu#8mvvXD!`VhP;l&+CoFXiZZqf~BR`#@%=$VaIT=r;je;voA~!LYWlV7}?N3wZJ`CWgYj8{=Z!+Xw(*qsJC$C_1jo865Va+#8CA6eYyW)2yH|7Jbl&qed`rJm3)LP~s}XZk?TIn@wsNDVUW=gXr*HPq9Ex9{_xS0c(+mhYeIj#JhgCQAHK-=vi)BtRjr!1TE_p7HxX7VYn@)0Ri0N{U5Hz3HFFv{`Q^<3aNT~-TxR+(gOI}HaZ+H(#9N6_#-^)@el7iQEVQUfUB?+faZ8*B9v;H`~s(9JdgmJNvOa3LyL83e&JUfJE;!@JY+y^C2+enTpH3}aQ4fMeFpqPTcz?=ETX(^d{6vO`^;;gH!oYjgLRQ|Lp;_)i>+VUqn(u>f(~CEMRr_G+XPsG4I3mMy1!dEMGziG9}tcMgX2wG)<k3}e#9!kDQ=$PA^bvMaHyVKI{Cf_(@1*ti;fT2zaFJ}36&YShL%jOcSQ^^G|<(v7yp3Ze8c6;=H)9Jea3QF995TbBFVrVD|={>;yG0)v(!;y%I;K_WR;2`?>I|{WV}ZCa<@@FmP+7Qf}ioSN~HTFitk6BPQTWSq+L^=5LaZtvKyIdIriQCB}G>l#JAl(SuKPpQWIfq(1<eVg1TgBZhgUxRWs%%QD%F-D)MRebB!a~lX7rEu*pO*SWx~B{wp69HRY1W$<TpUpgGz$?^hjH_$G~-ynaI#Y|lC~jKP`^SS}I<SxUxQ-|)*y?~F##{`&r?3TSb;`$E~4IBj$DFlN=yV9Rzk@(ja4PpU}#9T7ww;1qDQP=I$Le06Jl1i%|V1(UMSQ~D#`rb0-KGw82-0*OU-f*gKQoDoSx?dCe7E-x_ilMRmPHjb4Mho8$Mx$CA@NwbewTlXvU20?$;f^m~1jUp7;))U%S+FYR({>_zrf5B`3^=|<p@zH5wAsKZF%ZU7d%vr9nF!`VW>-C#U>dVa5c;trT=7Xts@U>?(*zio@f0MQ4O+Yl=^=^@%@P2j~AH|U6JvhTCr5@gxZa-A5!~_fP_2*aglNYAoXW-Y46bg|!v5)dveiZwWMV`3jc?bo*{?`4uc;t(!HD0oj=`;ZM`l5~`8AR7J1W8FHO$K%F*2F|s?4P~$X=hNS*x*1E7IjJt>g<ovD1mU^UUC&M`Ue3!K3%~U@+iH&Pr_l2bzhiA(A?(l&I*6UCoWeN=y1xn_-+)>%^E(cI|b^4e7Lye!EsH0Ad4S0c8rZ?d=y+{>1vrO7Ece&!MX^)@nz<ThwR+EgjQov=ZKO7!N>AiRLkH+x0mk+8GulMeZSFJ7%r{ZCA9|Wn^{>bbHPD1yk+j9xN!P1C!Y9=lG#6OAUX|O*997|D|02_obp~Ts|TLWYyBrSHduiSHY2ndwf8z3q{wsdWx!NG&4UANT!)%V0o1OBw2C;C`F2F2D~bo?ciQ|ty37}mJgB*4L2QuJk}g&7?b{po_gEoNAmMKc608TE(i^)uo_Y1}2FzgtGuMN+p*TnsAvZj1Xe6iX$yJ7ksf}lH77%|pmnZ*9pa#V|cmZf6WH;8u9||2IL-(NvK#e2|w5b>qA}A`l7@Zxlz}jG)D2GGlRd4HdISN}!dJO0ByUbR*xv{rsd^;+l)Tp8yp<mroP)dOPhKa$~@!=G&-BMZ$QBP2(y9vMdeR;~nfL#<Q#T(RcyQ@x<<oU!8f>JFs_;9%nCVwJAe}WtfBZGq2J5h}$pV+c@s(i(F2{O0`Isq_i<PT~dfP>un&k#LX0wrYzV&;B3OqEkZDJgrI#gVE5KK2<mq*hQn%KuBe4EUJu{3%fe)gTAX9V1KgzznbLs^z*pHwP3k!$Cs(OO&EZ2Ze$A|NbVlGW?M%*5s>Nw?Y7C^p>d8L@{^gSbIRedmBqn{PxI|@i4eS%Cb@eE~aFASA9P%geL1mKbQT2S2fQ1^pFK7mrIbw_$FN$<1DF;{S6mOb@<G_%?dnzvt7wb&|H-=`!&1S<NB7Ky5j)m;dh;J9FW2?UI^SUr>BJ#5=Z`&7a=w#PZPbK4ALH)%y`@k`SszU+?lY3Cy9>GF6$P0YI3q=%Cb%ygoLZV8op>?c=ODJHRj-S6&?X}8v<(dTrEK0j>c_t;Ze*G7nue*fC9YUTcregqJcoPKn+AZ@WsK1*vJ*q54r)I3Y`XEk2I0U?(X)MT>0919K#p`VT2d=0<r?60`s|y$ltgB_=Q_5u?RPLMfevVDBkpwad3){osnuuj_Wv+<6JxvfN)<Mv99dmOX+-VX{~C7=cALU*oq8jAC@hMwcw?1{eymjkQc69C?1}pC=Z*+Vv$suLIsIRA|X)$Kr6nhou8ExxTh=u0mVdxNwO(mu(yVg3R_ncH7iU=B&^pFTmS_Y_&|b5#<%0n>P9|oEVaErK{5gD15foc$7G>QQptJcE~YCha$6}ulA}~+Xo4n3@yeAz*hNP#7b~@vGgH_nN^{-TT4jn>+ACf61ce3S$<|$6J<)qJ1;qsln_8PIzBmx;>f&1St`7<c4i_*Ld@sJYYP(_DRlOD!G+@XSNXK-&LNp8@!NEcvj}U*c7`c1s|Np=44GM8Q<RHvnC_++oML`S6W5QwpiVq+%XrMr{rKW6Ui1*6}fs6-osRsyjVy#oS5m=%trb<s_3Yx;T7(ilzg2Ke)l1Y*!6&)lL5(`z<nyQ!}KoapNpl0e?3R9X20fc0OZ(Y5@t+E6G6eJcDw$>wdHBI(`50VN?;az!kB{Gh{Fu|e11BBa4RlYZsE$)DVgJfRExaz8MKm)a>O5sV$7lOfqh77)M<|q0}5Fi+j|9>kdM9+I*2t|nZo)^y@UrnA+C!$^tDC`ImOgt`78^XXQxnwHrn>Bb$Ox2whM9{HtZv&Q!hlR}~Tqqne!ovd#DjppOnUl^Sxp4h|hf@rDATmUmfvJ@evIEUW&HHYBCmBXI9}vBrd=9y2NbiiTy&baW3WS7$suo}E*JjXQVX+730P(C|o$I7GASorHi;ixO50vwfgl|w&w_;DVz>ICB_th0&y(z!2Vy{FPGf-DosvN}A**pL5tWIyiJGnXIE1r3(aln{_5k#Os0tznZV4~t-kwHTN80x*(gAy{>-~tT=JU&cpkX-A5JZP-|JOr44g9{?yAbC)qt5VnANn4DsuIkMdZz|tQ)x2}AaHaINdz$hMaDwsLj5^ckb+Zr%oa)qjT9+xa%X+EQyUI)9i7}O_cQo-%AEziYo%<cl&AH}KhUH=CNV(cd5L@dKT^>_T1X5E^A*v<=sva#w$Hr6f`rg?rmOe*@aU!pt;b0N8R9cFoXA9%TRjpLoiQ-CM+Lut{7`-?I%oN@>0PV_PUY%y1@>C)ex{=IrHAm#8Xh>7;b<bYViIzF)h*Kougd>QNVD=;%r8OV1@+6J);>S*ng!V;AF$+qX_aC1bt@r~IWo9Le<AoFce^MuQK-YyjtS)_!ikHY$nnvKIQdY8&<>DMA{)1xAQprv<R!?Tpt+Zc^A3A)rBM|0ny{mJjJ7M0K8{cSH3AL5+itDuL#d<r;IwC74{AN=)JG9lM_eE`KSjsEyJd?M?b>361*M=&1|AuS)g3UM4a7xkej7D=xhmRNtArcfGK4S|nj``U+$rDU*eWza>r_MOS_v8a&xaq5&??f|2XO3Xvhpx483t`jJIp2~|=+00Akv8+cRzsLKJ^n{1ZECw3{m;z@Lfm1@n99AWjgi8Y%DjPsap;yWeY&b>L^|~86O(cK+z56())WVt9Y~{m2a=Hk$&a7}C#kb;C604=v#k7X=g3^DXD2mEq&TFiwf)d`!43rKxD6R0+-!V1l#e~{EFa-4v$Hs-Ij#}?HmQauq^RK8OpV8psZ?9-wo$ri7`JR1PRCi@7P~FN5EjBDw=`2zOH;ux40E4;$<Lb}jk3{Rlp4KrMP&%<K+b_2Y81z4pRB?I%&tx3+W0p}GE`6x7}jYjC57pH5PtzLe%ve*ImW_lxDnxuFzijrk*@AZE(1Oci$JO^c5?IMTPHuXqnyb(=YjYznOqEw^Ej9VayZ`M6Ani7l#fP6b`|L%F1ifQJ^_2bpM1Kfo6llp9?xpc(gtQja!YsKkTG%<h^>v&1Z&ABk33EoU&MR_6Q!;CW^8em6Q(g@TFJ>uxG}8Lwemq*y*Ry`->U9YJQX$VM~kgk)u~M{TMbWkMyzG!o@8KX+Js2P&nU_}W*FX0-;-JcCt5A^>6~R+jWaJ7Oq5Sj(r<KKY3;>WEwr@{vz@5F7$fLAlF`=q;dqF*V=3X2^!@!i-hc9)PF*}vQ`WDp?4;?78KkcCWM#9=#t7m{BeARegf~LpQ^aWhfSzp!vBUS7fSo4*tOvaM6SY=`4-A^35fBJd%Y%PY)XF}SSLmIl&c%yKGp5$I^SOqE$S@P?31_yJloNUfi4OsRnBvKSwzW7Do&41;+4r7{OJ{^24v4xbyH9|Fa03K3A?!K{A?Dl0gE)`;0(*a-(L5-6GcZVL?y&NFE%hBSe<5bRN82`;5Sxt)?78nakG^7%gE^er)<v8xTI8kI<K1&x$D39};^)(xqO>B*cwjf9%VS+Ly>v!EFENp#)lZ1oG;dsgb^L|}x^R3vx7xOfhNCgr3Izi*F%t8zEMIK1TgyGmcue^>Jo5CGsuM!$#8#^Ip+9R%Nvp$Eo_`@xITR-OIh)DlrZ9Z72$3zWECdj@_Eyw01*zacr$aRMdhgYA@KV*r(4`(%kvVD#=W{oPx=2|#Uj-{o<)!F{V2t}xi7Bb0r?b|hg}8{RtI0H-o9bSiU`=ILR7YJS9Vl}ej7m&)%X{ra?~GGK(H!NCFyoi&%~D@$arKt2^z=`0ij|?>)V_a6-D}^H7Sk6cb(xpSQi})8Urm4VBt}KTtH!m65HRwKU;ba)ODk<9)!I@`!D_;^%GBz>RgKf77$`Z>n6Xc`o;a{$LMg-of>E&=esD4_QG_c+(ab+%0)|IddSU6VRH%?~@vBmy%t^TrI&?16vCyOV7uPpZ9|dBYr~Kx#{bo@xNP*b(Ajc?9!QA5%c(afFYhoDZ$RbE}=$3MP_8jnCqR6wKfbq|vfI-XDveMGmq69J=@hFNQ7XCLJO2=JlGkX^o*=v6C*k@QY!6sl}|Im=TsySx<Av*|ERko1`h{%Pc7BW$!fmQt3W#ql(w$hJSuv%(WH}Wcy^sZ$)Qh7Y>KLK2MI06+0Y+Ra_VG9xFX*%A5gxlJ2n+*%m{RZNjBO*wxgqix@Y_cw!V!jfLH$rGB`Z9{O*-)k?L5;FKhQTLUKBD6#(etnIGY$fIM=#fPT~KFC<0arl4vu$a9E*?<5fKsOE}-r*xyyX_?jkjyYeX$#nl?Y5&qwp?^Vp|@c_QYKnadL|PlRM82bD<nMJVli4eWaCUg=V~KeCbBW^$bDx=SLl2-;}GcM+3HW`s)~=AH}pKncSIX(Lr@+qUR-nY^5o93=uNQ<ITS=XSH>+=U~M$q$df#{FS^<l`PYW35;<+RCgI3D(Mt&sL_beEq!Lwr$(C%V7uQwkpxZ{4g)qT~WIz8^;#4+xg|(uWQ@fFW>yFN(FWr$!Q{pVHif4n&y&FyJGi|lq+%(bV*#rD^gdPSjI5rnyy{#`j2y;ie`4NyXG}H47)JbFsEFuSuo6UNz3J+k1)%Hy$<IRDYEkmoPVLX_PADp7%trC;lg`=3Bab7m**3$Tou16^E>YPNxw41kKuxQxPYm~-ysr_pRW6WqBbFySyGopq%J}`vqMQy{NknUYet~?@ec@exwhct@f%+NP-2Xcm;A`yOwIQfweeOo!oA<EvXt-AS}RPg#Ma(QpGzsLjdM>CI#o@bO1_Pgq9U9y>zDti^fZh`vnGH7(?9?yA`?zUBB4A^lQ5GX<f97}$`J*m&@@Ryk{M+f7yu9u00BTi0022&6hdl>Sca!R-A#h>uT)`vw6f8mGF6IrfP5T2i|(9>U4gz%k64RJV`1QRK9Xu2nZ5SwjKQkQSWBRLJU*b`<}KtS2u%~-#u{npI7ZDWAEcV3DFEzj?t7;zN4YM6CHaxao@s+Uu6%p_BsChxlR0|Ik1*=I`D7liLWH&sS*VtWq1z}qn}vJpjJC;iz2YXLP47UEv5Orj5--@d&qM_5{HXPi>plIb(!FR!e@CLSUGpd;yo&=A%)=}u;tUyU^*-!5$b^wfMrX00NKJa?RUj{9yk@6_w0~Il&&N|`l}Uj#>X@6MJgs&ixDaa<&uz+nZp@^M=UDTxK;5ja>c@YHGo$y5WC=F5nW_vS_*x1ncNa%zuQ!4@M^!HdPO||Bh28KtwDEr_7S<Spws4-|=?%%2z-Ze+rX|!Ib3+~ousUG*Th!MEYfYjf)<(i)X2J%TV|48nw?YM84#1r95C<$>L-SgsTxj5?w|R7zr-rEEr8zTpwjG*%$Zv#+2H!YQ(Uj);;fzV3v<EmjY-vP2LU=aDlXMvcL};!JC5^&o@Og<PO$dMynw`h!-S{t@@Q(&5p(tQy7QFX!s+<_s<<lZQj<NIV4&8x((jI1Z*%m~dCGxF!V3EvVC|CqeztZ9hC=Ls4vD70JFgg&skg|9}3~X?TX1Wz+B#;#T^ZPNow+1W;EwsA$W;Qqz9)>bb4q8M$<9cDs%6JOHEyMS0WxQTkfwS~n9S}L8#f?y%HmD3adZk_T90j?Kuea@sOR=vmE@5PCeX(#dV!J?TA%Luy4{!D!*a{tK5x$1tWvr}$+5;`S_K)N4))xDTuyF7cTkV3R8Cg@~u4Kc#Z1NTl|4zJ>j~qg#sEOCpht@kLtqxjZe?xYxv8SGUK@Rw^1D*hiu&U9T+@o--QIPNK%>x_typxEb+Fk^YDxkqG7DFH3L=|l%W!R~J)xcNwBUWfLphW3XMUFQNgia!d0!6<jgN{+=7NYz)-FhHb)n5?AEH_VVyDMUG?E}L+!#e|JuZ6V2+>=$u74$iVIdP82o^?<Nl>)a}+L;e&5%leb?Nd~XWEz=Xdv$+LD(JkA)@tAt%vmA2<*PO#F&aW*gkc&)TX4kUi(4aqYH}bR77pu0My8+P*^K`g4YFNh{GhReFnyNr{q$&cfW*65t0S1sp@wk*{t)y-B}pz5-4R<ROH+PT8pG6xj5xRA(tQat>;Msoi*2-%gu&LDOke5BMPu4EX`%5+ChzhHW5mGPk*L+P!PIOg0e(EM`Mxsq#?)n9CJzjb;34%gBI%+|yp>^NTP3AePjnt0LW9Ew2)9NdT&sf!_j&^H<RZo;9JGc6YcFIY)q}YZvSW!&dw19Z@v4~GNb&h*sr&<3Cr&CnL6o}!u|J6Crnz|+6z9ttpmDRK@n4P-sJ@6-j!4Hjo*}7wR;s};*_5B^iQu<}tz}gAN389Pg9Ij5K?SA)4sN-J-WF%dTd1qO5YvRvg9C97!29GndP-{sL{{h`!63gg$u`JiVl=*=9-SUX1e1Iv>Perrl(VHei#q^9coE+JU*6n_$^}pQ2T$!Y!=zgO%U}=C$SGgJ*tX(4RAWn;3QOUHX`7k2D_?hI0hXn|llj)06$krwd<Pzs`)g9quutgi32duc?3^p1>oI@?x`gBKP2Ng*8xe+aZ8rK(%kAhk3XIExk`=oGlJCEAthV@4K<3_-B&s+K13=Wzp4cT2VdA<lCkm(@P<}K&Rrat-eln8v%VP3(>Pe(RH7#`7<ng6t$e-@oKbw5q3~2{za;@u3DA)DrxvY1Om@_P*$c}_H|AY_M_RSKeo6kj~6ES}ztDbp;m{~ead|-M_fTCCzpAcEY2aKP}7Ea4oiASfDCS&n|TFSj|V^v({lX1T{XTAI&V}%AZi%JD2Z0u@!#7xR85ey?TEn*%s+NW&pfG6|WZQAu_(=C*}HFg?aj}MV_p|#9`#8bmgp+*G)7%Eg(6xBh!V%vMjwrP0VCNU{PYM54+DKJT4lNX=Zg8W6)bg;T;m@+z)fFjVBAN1CVzzxjuhDH+`^+ed>5scjSfkH+6e~G#rpt6EZ;|22~hcj1bN0gWc#81DO!s{sQUZb`=U`4#(({~0TH+mex*%}(UX0H;2t(3Ck-RZ6y?dU2^s(h1?Dorp>eyzqb<1=iv7@<05{1aoz;H1V|*epBr^CCz<xW{#TI8YuJi;~6$0v8uo)El@sNIpL2_P$ReWPCV;jN1tr4a*|q{@&`Y=l)h=C^XY`8zG7`DyTR$agqr>SOJ1N8I=-gz+2<Y?VG_qU7OEJ4Z{sBuoPw=$|eI&qW;4bd2V_#-zMP``tC_aNw=y~(EB*>;ObIlnfeU*b6=J7l_7{)x*m$qHHj|RA6(uCDg1LY;g4jYEZyncV#x?x52o0(i(4->;)POmQxrOFBIpNHp1yOFl2r(K>d8J3IU%*1ktscEa?rZpHmGBAPVwEP>s@i$*H3P2C{g#YJHF*p60JTM)axB@2tf7i@tRx#Bkuj0iFP6qw}`$ll~fp$J0tWNz_j6KdPPX8zAnS9B1DEA8xy7#ll2vIEm1X*A$n4s+r9+jhKS90u`tymP}*D2FU~cN@$i*CO_xFrXeaI$+@TtR;jl{p)hSCESEg;BGLf$*{L${vzgOcsjn;?Cf8=h?>(wu5_Lr=_6tV2jWxgWtFoo4?ez$901ZOb|hEQ&ys9w;+sPE?hqS1q>opr_rZ@BYJLno5KS47eNFooWX0GtltdQ(2JUm6+&6cP&Cohkc_Y*&7@K-ZY(?2Q|}T(z-|r#S}>==u1Mv7+_g73tRFCt!Y#qn5$T>QoHgefzKyU5|%WC;i-enG8wzw=L-_<IyBreyF@4jPU>5RS)u>5Eti^KvP@I6M!&q1c`YlwR$QpnF8`NOo=h_`9Sy!zb1SpZrK``_>x+A*amrd|3nLvS|krSCzB)9Nf_tP+Tb$L4Xe0!Dtk)G|7SJaKwR4eouK#6`RS)^sw;(Tt~{gAJ&{g)8pR*4VH<NpKth_RAnOTNr+o9Est#zR1IMi=2$)Y*d3$dH!)0h_1g0?8Y&h(9w6qZ2o8~s=(;s+`D}~VuS_$;FofsqEVP10&S<2^;bp>L|aeX%6sC~6mM6QU+OB}t%7LT1*t}PZ6`g$2?^^zZoryFa7<>@3H=-hzzE+VWiT~>@4CEHHxzL@QX!Rx-=wfKCD=EOxT1rk^3EcqHa%Gz&e42Dw+a_P6RH?e%JPR)iA{cPm}`%EP>206Hq)Zv=%rQzUXsd!NTdH-|uJ*snI+vi7rBv4r6NSRYALuw*Ntxwl&6`CoK_BlQEd`~LU$fX+PjRvYm-SH#LnD$DUIB7OeS@I(Fiae`swKTZ@dGX}{3~eTaM{GpP^on*R1=DSq-Y&{6u@lwWuX17G5|xq~?7Y$W`}q-YcH$?86!Os%(1SZI?RwQpZ?M&V@%RSJ89Gkda2Z=Y2MfaOK4sgwW0J?w58ueKRq=(wVy9*IM<m~0zrI^J+thm9p9ON|&ZL>sg&iDgKKyyu7r{3YfQQmlBjEg2`OEDkaPhCgMfZ&y%<+6xA)C`zPmFo*IaqW~JUJ5<PDvc_2s4AjGB#7iBAS(J-V&_{-#9`*QG$3dZ8T+g`MsM)R2>C~PFj_en$nICo_(WOT2AQ;@?nB;8ndCYYeN?D@RS}ZgxMk}%*TR74<2HCaE=5~$XL!zal50Hvu>gJvk(K`wa8HsEtwvR#YN<+&S^Kt%KR2oY}Sn1BFmrK%08`R10ZHa*q`D8k+4(YPzY+D;ys|N^X04rxySRs3%(#@?<xGZomlrrY07Va4&opz$hDRBmo{|$ptuY{SXfO18q-MNECZV`ZP6hiBK3pwQuNgGVjKgv^~FNR4spp>KnGWdNWtYCL4He_e>Zyr+eL;@i_eli&&cd0f%0)IsoJ9*Di}eMBJilcsEFkbXg^Dyk(u^?Qfiye_?6e+PFZZw)9`gZ{@4>2nWiOoG>Ct=Z7{ZUq*;-}6T_X%zc)D_YJRVcnNJ&7Oy^A9r%*x5KcxEpRVja1$ye20Q_lF@QxwTg#p=5|9`*|jkuz&)(F<q@2@`^$Vwm>n-3tQVPp}1FP@)c-7%u(?Tj{i?s35MaL@X;sPkZWRA=c3qmmq04o-}M}T+k<!f6CZqN*wjqzuwp#toED#8je<cqanCrL*nJcrf-e)`xfGuE`xo%(m|ibsGbDshFrOkg~qltUc4DJRMn}@`#+!e7-7yxc6QEdE_0DeWSc@oEn~bHsBu<A_%vW|Hn6hy!JZ?lb+L2f1SyY6M1hDdq#B4`hsC0kz>>ZjvX%z)CNi)1L0M3*K#&a4%@#Z>Tk-Ba$fH2oe77d&?ykBGCNNK}oC%f}l<%+6chsx+%}r;~RLenEU(V06#d5CUIV`1CU>XpQxNFt{N*f6pf#)-h7FilJ1gy#ep14v^ICD_%k3mM`+b4zGz$9Ye0F_t+F139=>{3us6>{Trj29_C7@RKV7iH2m{`r3t4-O+lO70?k?q1$86wc*fwkjYTnsr;hEx_>3EKQ{5GaU!bGiG4IS%(B}m3?9e_)IuJyU0&#sMQ#(xBVziM;PhL%bG$FyPwh|v$}+tk>Ze+y~xXY6|~J*3<sQ&xdtWxQ6CtbkaS~%COgh-wZON8T!HAYM?pdBa4wsGPK^3nB<v=Aw$nXL@%pX@|4)C_vaZGhx`nxhR%pr4RhO`#n3%+WSJHGLat;0}$Mc^$^$P$~q-m~vA?4jh%1;Z$`~cweNrorKrbtsOESR0z*^2c<tgr*wkpe2s)fn@ksHLDiZE}A0$;xg6h(x~OmKqhkli3<jybF&QsMf>uo;q$W`7UYeAl)IE6FwR?9B9w+3lv}WiSs+0PjuNmSH<8r&FL|S+pU(l+suHj&Lns-d3_R*_f*6!)<RBFOnE>`Y=yB1#vS!;lS3;AlR&*&07&s6=$kyg@z8w}S6kl%sY32BL+YpCeo?V(7f?&O5pD%4`j#!Yb#-Hp6)eSaC~9<dSCr%+1XEQf0f~Co>;=vaDOs!0F6xQ*af~%BsXngBFL_&)%;|B!PL*n`qLs*7RA4Zq5+ey5HE;~thrbqn+NdVf@K}{?SN{24(>@&r9&a#D&&x_g?U^KdlUF9NlH-k7Sf(hgp@f;fRYEg<vGmSu0hh|k3&z2JXxKv<Z|=ESabKDu3yS>?_$=Kf48+8#j)aioh6=|Uvve(R)E*pp>}}Akm(K*wN_f?Nxm#8gQ!fBC=gC64N{|QuH|sQdA!A-IkC2|dW~9?=QD8!BWa<NF2{%13Q*yYA`ec<87-lZoj~0lPdsvO>v2|B!M&2pF?E$?>9Gu+61=gwn(E6Zej@3;^!#GZ~3rhSzj~iBjfu^Ttg=EQCLJJ6XcVj2q_Bo|eAc(c14z4!MU=z;aVWS=b9N%^+jEjT<_#iU^Twke~Xr+fu5Vu1J+1IefBkl>Q@q;?uTdYh_)FzS@9^P`x(M>nR0<$STw0W65d9r$!9!Q(i-nzL>J_NYNok2K`4n#Lu&lY{K;1ec6S^)$6No(<9<l9y{>Vq*RND4q<3*$JPbgKf9pm``!_1#t-Of5dqs01C&0g&dUuMHyp=gU(C04N-`AcX94-VvODX5EBTlAvkHU!rzuY~|Xgmd$=&UKql7W&`eTMhCJIK`;QL%pMEi)j$hWg9<iPj=oLk_yG!uPxD}&HuCBp9C*1PWu%YbYOsXW&k*arlC?ZtmsZceUZEte$N7^T`M70^j*lS0RW75gj`o>x^TB8%<xHtubhSa+4#qA%AyQZlW!sp+uxUUAsdUu8)q7e26@RN31OFi9{eq%#6>Xw?&&=SXM<j!uz#%JNo0_FZu)q>f@OWyA6;d9E>C{*XE_QEqTogTmaXqy>_<-j-jzIFq`wJNn!6~W9hQ!bC2y=m8FfbJ2EqZw4l|nSE9Xl7V@T%&}Hbj-d0}gHht-59|u{f$56tV!cv&S#SK-E6D@bzonW{0|yNNRK;vxu32aj`T(JROeT&cEo~GvKV;W3=M{o;}zQHEI3W(m^`o81YYP!wFW85Lzgj72Swp^FG@R0U(ZfX?;*iyi9Upz!%YHV7x9q1Qv2&7nYnpolb0StKl_fnl(Y_*V9Yp#F+Lf^GuCqVVO#D3>^T03g>)l?z!S)zr}PNHxw2Z+|pVgOt1_+#@wG#!U-M_)2hfGjU&CMRjQCGRp5OeZ|WmKNBrttb)hF{4enM$$9>bYcs(ZXME>q4t3Cic)fDn_EM9HV1;{;x1FC_*{JaEj$XQWqH&rxfyn&tS5?v_1q%7=sJ;bnJ3zQ=wva?ojK31A3gaDfDO2jSVdcmU~xf2&r0_%6@@GGY<2%}RFaIK13vPd>HjfCI(E63#xk`by(;AVAagE}TuDSq}iFsTz}`y;m{aI+j?dkwkrJjuQch;=mhVKBD0GMl{Me7zZKdTA}7D6oTPAYDob-B=xxRnoIFQ9&8E(R4u(TfooLWY)RTSv>jWa{-WXnm6sJ-%NzE&-o18mK5m~dikJL^`Pch_ZTe;L3?4{ft(PVJ{IA7gBEw0Cl%z5>1WkdX)%ynN5U%*Vspv;IrX{HE6@Hx+O;ij%|u~P#cG40p;U*4J}P{eus9ZScJyI)|6EY>u#0DRW(BG<IG_Cl`%{Xymv-_}`ncLiFs^LK?I?KGRGsj0!I-e4eTmGyplZ+0&j1J8z;Lr5HY~EWGA^NkdvI$09#;(B(AbcQY`Z0F>>`eiV|nRaI=6;#jwGr~Px3II1C}4XcPsccCBAy#TBP(DwcKjTiSBj~ybT7ANu`J<8_X`&f+rad#>(e5TwOTv$d9<JV=<B1<3I0tzF0D!DlC~NA*P{>?+Hygj!)C2Rd6XpC|`v+mlm$Db$rnqR9e|MPO7t>O-1mqSzyk!i;59KOkppM6Z<(+i@Pz~%!~6hHTyNQiCwKQgG{LcXrgdZe|6sN$%FW>69|VP#iXgBro?k_+4*V1m#5oJYvCgvDlM;d@EN`gQCd?2dv88t8O%8#<^(H;7Xfy#Lz#ZK{ztE|r87-00*4C|<owwg1gaJxX)jB4!FdCigzUOIk~fUi(tJU&BE7CRTy1c-7<-nvM)XF*f1fJv`Szw6eI~CF1`ccE(r4U}10lZNZP*-^;#0kP%Ma*V5pT(~!0>=!loD-0t#RJzP{%)@P#w_&0xaO>%D+m`>M<MZYGMfnx!rg+7eKA<t7SNoEOF%ZvO1zSAkSro`hsT`N{keXizdKcKr2TqQ|u$DiKoya5)=A#s5SiEY1@MG3&(A_PS*PmF<>zVO+8~lT5{{dQxX<&*Qy%aS(Cnz5B>E;04|M*9iwFv@ax}GrNHOeawC$F@N~=%s!>24#VEr9?t!@NOFma~zFci|H>RE*yO>pXD_34^T$4;PtK9?*{Q)sFin@V0)r~paQf88=maQ+r_htY_DFagbkeh*r7gvPrP}*>N&zE9U(f;W+$CRHA$dSIpc!A*NI3sAk!(`BDHp>5Qj)*H7x4Af7HQLQO6T*CbikdRpd*I<oH<6XHU}YFyDk(_@DD;76cU=W35C~f+bL9-q*hgOX%=#LK3X6lu1>UEKABy2XS8QzNz*j@$dAyZ0w`{M5;^HrI{<!TBVKH7G`i2phC$G5T{a2jfW`q;D%MoSaC4~3+;4wC24E9)Dc{q4KFg-gUcCZ|A>$^i$&6<Q%IGk}nzc|D->KnHEwT&=T-3%dt{2?kPQ|-QcUwVVM9)#6VFvN-h4@kx@flDVGfLdlzg_1GqYD}($8N1#L78rYVr|gNa=b3M~;l43Ul6qB81%md$L1piZ6?s&FY~qHKOwY~6@O6K_cu#7Qqd6^tsgOlD94!b%1z*N1ty3-l?3e1YX*gZ$g0&{aDZLyBz%X@gh{dT_KZ{woTNWY9ih|R(z^$Pg8k3>okcph{Tr9h}^if8)AO^Z&>;ms&b|lROB+T%6cD=<6iN)u}W8)<j$eh<v>k>WH*G~X~AunDt@}%^G+I>dF?wZb-c17)XP9|Q@JwU;gUhLgEDSowlMLq2Mk$?+<Y<8CXZ;*kjdz=Uw9K=lJyJ%?(``<EEZPYO9O}KRVI>TX=hjU#s*#r`mm8y@a9;x`ia+TP!s{cY;9C8i-;|;OuyDSrK$2o4==-JcEFjXoR)A+81ZHB}6Z@-0rl6uVt<_V^K@tNWH#hvjwXme=J)5?LwvYO+;Z*KcC`krXrz_DtNx3p5)3(2>h)bO;ETPOo36E%Q$A})y4u_%s^VtTV!wxq-X98Z3ho227dDu-oIlP)<Os`6~oHNB2&c1)_f_rSWR7Ckp3+_OMhZzEPf5Uhe2nWNtt2#?mk!WrMT))ZFc86CN`lHe@O&ya<EKGHFy7CiaBr>@n-;qV+$qDAf;?G#X1*h1Pfxei2K6JPEB{3i{yjoT{{1TDC4kaTdB3VvQYpKBSzM9||5?hCX*)6Slz>bD+UJAYwb=qXC|Kbcg$Jj&vuRy;dnrs%2G<rqISQBIh<9TXqHnr~}a=Tb7GG_l06-_1QHf|%8Q{2`mY(x?bhi}=YyNPt3whr6Xb&&3C+W?$ezJruPRqA}N44(50VZMl(G%Mkgu5dctMi?(TVlv{2j#T8SK*5mHWG*9plwjM;SeQP5G3n~kKSX_-+XQH7L6Qsj}S~u_|<(~cFdjRn2IY{&?T3@6$>V~o`bCQ-M^eXPVanDtTbSbT2cFry}l99WYvB}9gErKx7dg7kO{vp8YsF7*yvtd5tF1k4Pr?u)nytcdSDfj^wEj6uG$<(AWqrt2%Q1j4`$bDdIEW`zQcudwwD<n#4K>`&;tZcfO1pm(heFJJ;do}R!X%+YU644qov+WKWy@PYcip75zuGznF?r8pZP^?()<|+UwCBr0v`*RAp27{5-1fa%iTVsQ=g{tSLhowY>HJ{+emyMIBVH6zJ7hE6aL}5QHP&6v1RVA|d*`MTe-p<$;Eofn`Xs6Xu0*N?Q+MpU@_l@E_<qW%PT`82BZ%kz!o=hY`@h{;S<@dqQZ|W=ze@QI=<^st`w4t~4>$+6d?Pld9?kWxN@i1acS`t{q>vrU%W{(drjM51F&MpBesd1oRBj6!uk1HXfsZ3`P4PnM%imByi5jDfxx`Q2|SFw#RX9zD%1&&H0sNIOKvjGd?mt4542Kr=>)s$>jvPi?sjUELBarVGJ_yODw0R(whyU1!K-N$IRA3-A`Tttg5)oY?VaTJAS=A&RreD#A&z5OUSj6BA6@^oGB28C6DQ}y}gA^W6$`#o$qB&AyP&x2Y?z{=rzKp{FE%Y%PE1%oMdfDh~TGEu_lU~EdxKCyZa@Icr!w~nnQ{4`rf-ntnt6}c0G&t?4~j~b(z)`^SJ%-;5NN6}&;yxMfE)Zr@QsgH70*)sc+JBs}%q=%D~5Znmm%^tWK?JTlB2ow|wGjH84l{SKY#png?p}nxtLY8Bahe9n;^BsCXV|v!OIQK6!FtJ1C_iYx3VdFxP8W<#8mexdo<k~gB2aI!1G73SAO0iDD68+k&bSkP)S95~>EZKcUaD-lR^CTSBrmF#7>2sZN%aMzy(^Un9#y)c_<mR%PSRxM!GBplHZf0elTAF$bM;E=e8&fpmg^g=}Jw)#;le?EKt|%^_GdFMvh1ZrTh3_*oa|v>7n4X~XX(AuG+t|(l*~FvRu=JgZ7E<FYXQ0s;$H5P@CiM0y3{+GWU^||nNC3XH_bSh07>J|%uZq@4mk`ZxGr#PgiCKO}?!m&A`K7{{<U=X!tV-i(cp`@o1`{s#G8J8cEALW;OD*ow)<(WU(ah4~b`kA8vQqVaE!v_qxG>wJUIaDBF^=XdexNv^dDub7?DX?_Nsvl3N+O?LAKL>RZer`mFq`_!2`^6N7R@EDCcLD~9h;{Ru|C9RzB1yaWO)TSDCoYW?w`f=UAHWB*ApI$v>TyLlR}nVTj<F~7wZEs-+7)tDht<}LjK=n0`%ZTyt+e`v_rp?GdwUt^cvqk-&(+mKtRGOqYy)e${-cRzBQN`GPh15e7hU;rTA;K!oU36NmmT|A%;}U=`}DwLsbfjg9iYU^54PeR(TSY-t_24(N+33+vc%DJalc?xxEYd1cmOP)6g@{jdBw(0-lIdd2Xzccl@MSu-TaHP1cyyUy%V*3Ac2wl9?4UTuyK@fC<lGQ)y<=aUkQZ-P>5f$EAf9uUn?Cc&u;n2c@tSg;GJ68=-WMzovDHyQ&tqC*B;9z64KAr@$YJ7#7(3E(^&Kic^TZ-o&jIbuop=T!eObe)C4`Y|z=YFY!G;_itdwCU#s;KG%IVE6<Rz->zLz+_!)k+<4aa=T|R?31Vtw^ne<^!fF}m_zw;#DK=M?71a%k^8n5}7pwyt4{pI&Lok2jhm9jDET~o+jg!RBP9f`3mJx_57>fweADv(<yu(x>pkp6<|4zY3Gb3?3lV~4)5FI_ZxcpIRN_4jM)7caolF%uEm7asK;DnD8^t&j1#k&u)iALNC^@AnRwS-DR3xE;Pg)JRPUJf2~+za^2CO%6zSpcy{6#p`bjN!QwmpHvd=K;c4ayvgyv_lK<tgHD97Rr>giG*Ckj4*dx;|}PYl?nP{_tnQn+jZ7lrgK3NHWou`=#fKLbaPZmwH-EW-y;69c-pVgeLhZKB0P%O2&U|=AZN+opG0o}){Zxu?){*b{7rQ{dl-}%DQ8p=#BmV4;RPJFoNEU6RYtyY&AR*YOK2i+`Un&qVzBsHAoz(@XjsV+25=}KdN>zsH;fZzfl@plW9~}9o%V15ZSVeZ$nR<y6VfPlGaZ`t5H`Kdi(>;J$OT}P3@UGXJ?1$%>I?YcrHqRMUxNGAW$rqH!5qbL#GC_Mv-8a{g1UXu2BhhK^*K<;=0HSPOyMX9%qs&bNZ#c+$rnCcd!%fpR|y>2Zh;SqVmrIi&`EF;DnH_x9hkh(5JVvhg7tc(1V1j_el`Dz0QmcG@`RV(9zb27F4!snZ*Nk1r1Uhlp6a<4xsP}@%T@^_){bl>+Qs2X!*7LB7*@Y_h%($aiN+|xxpO>9fA+WOfcuzlqVIGW{1525xFKN6G`ED?y5?WQL=QP)r*{N$s@73CG0k_|Me)wU3eR5Q25zjq3}?jmlwgqiHHEL8bV<M4g@~E<lLQ}P5k+;M=CBJn)k4ntlE+I#eX#|{Xxk&1(bmSmPGpQx7w(TA6r#Ph^AM^9S<^{2o=^~?JJ`a;ntog1sD-1zWqkq&X!Fheb&>tuOO|T}6{-(4NV2Agfs{z+iMXlr<H!e<uVE+yc!6Tv#&!T18uV)=W?8@Z12F)R!Dz))S@m*+{q1&>J3XG1K(X6Msq9J9ZMYXqGJyh(Xx)(pp0qU%;=LcslCS)%op!~Mf54uN0`XusfN_{C#y>m>CX2_(5`Yy@91NtF`)C;Y4l_NfSd)&fgx`<Ks6{M*LUI$sH_s7+C|#aM%xXw=6HSiYlHfo-p}k2k+oTOuJ6=O39}4G=bE!G1?~7Wti8->Q`$A1?1W7u0rE<D}>0c0SwXIucE;<o)OlE3|l}rslT79MBlC)_K{sIX(($z;d07HV&<TVEPGp0P=!=JPuxS-#h<0oPg<wm|QG0QVBdzR^-d)W|bnC@vAbht~E0ik9JkoC;C-?yd4;17H0IJhurz>ztG^D?~{c(^}~cpFn}I+_hi0XS7*e{2Borz$4a?3pk1Ppdir;LMn6Rc959-UTJ0I>P98Z&o4bTJ#F+zQ=G9WDl%v?xE`bi~-Tej3l6mSU658Kv0lGr<|pIm0qGmQ_&u0jCw1_P9nxdZfuaQM<Vm##HK~AfE@=VIKA#{d5AJtd%mVj!0k80*hs?l>`-R51;BYi`S@RLLlsbs**nS+A%N7OW7nBL4y0}r(6;iBlm7i^XdBd-gwRjI^q(CkcEy)kC?9Yjo2);)-EF*!Tk_E-iCat+(JTJArb$x`1*@57CintjKfI`YVk#qFI^AHIrAyH6fKGdp5iv#0Xn4tTX?@I6LkT&c%8aXLnA6?o`il_bT)-JNKb9QB`+PN4HV%=Ctw;ZA;wS5s2+%Xzqq#JIMw&sk=%nd(i4);%l*xIYrMNP{YFAQ%wnt-1V1Y+fno%ca9aq@mLKinEZEuOO6t8zZy*>f&zgDLt0KjKVvT#4vN0-YMj#R^V-&jd&K~qEteY?30yt!`Uz=cgq4#f!$nJr45Iu9woX{P$J+TekVBO{Ay4u%|bSXQ(o6BELO4a4)m7L6#gY^@cxSxaZOIl38N<6Zd8K-`IO_X+4L>;pf%3xQRE%`~uZH0_7a3(aLSIj;JT!0%jS@gxfw@F+`>k`k2-eG7_>hrttp!mBb4P$;22rXG(PluXY7Dana>Vw!Q48GrR6`W@s26UT28PlE&q>Dx2$Pvj!KMxEo<`#TmO<oCuu->iRJ$np7+;`7U|qyzuCAf*|>?fD%DO2+zJQ7K1D#mj9lPIj!+-SEI>m^UK$xQr|Wn<YUZ%!GBOiQZ%qXTy+vD2(flgUd>$-!m|mo~|ckr@;Gkzvi3{!@wl@;~D`CpQqMLMF2MtD|;N?sO=3@7_RjVMC@~3CW1*9QFY`o>v*$Ff+3n!Z&QGm^>#%*%6Qh+tX1%DR`Wn*P%bbw_Z0(k%uYb|RNm<uMoVb?DmwOTi5v@#@<62S*y-_Ry3Aw70JB35S2Di{;W%cf0-el+%Bi0!5CBgR0}i3oc9XLPyKD7vd6=A*UE@x?el5`fZnCc$Vp2*7R=bY6R#7xwXHg9Bq0p5u<*#M;_;rjdmyl+z0RaZc$vhJ0373R&)#KmMURm+ZdnlJhFjAbZSGF>OWP%eB0M4J&N`=Xqdr=6zG~)ZoqjQXSjZdL%I)FlirmELx9U12UIYwAqEn>fR*@je9H*R&fgK+2>4VqB;cXAlMa^Hi+<C%vmX-~2t+qe{a@q=LG{&|DPhbJ5kQILxa(jhABM9_tuoj)=AW#WQ(*?gpJ@lUT`=OgkGGv%q=l4+#v5U`cbf6TuoOMYKoY(>D8eu3?FSUj_sTtj!xaA))e1kMmk(5M<Y(D*jGVFC8Gl*l(a3M3=i!ICv(h!V!3Gyr}(M!-jf5I~TXFGs;TLd*eN$RnHdg@Ra?dUjN@kFx1c8KaibzLuj(=paIhK?ubNv<x{_3qI==Q>W%4?3!K}pR<mwmx<@wttmm85aia~)WAx{NKk6mNy4jzV`<G+>p-Z2oo}Y(Ye8B->E(&a55W?+ruO_a*Gw;9Do2E9E55*<a&O=qyM1sG37>z<?6;NeZv|cU{BNKqSnLEN|E9<2x!O2VuJ<uFPA(gg$$kZ{K#l>0{hoZh6H=@O$wp~XFmvU05nv-$R$t^hFK-bk6ff8-ArPAKs#=`iYVY~>(TE$s0*>hf3&%oJmxm;=C8l1J8vk(Tc3;ODwKrpRynD779{BFih_{P{cRI)OR1LT^V}OcDsj5#-($H6eG;uZRZaw7MS3FyRehklS_FOg;7j+SX$8rPIgcI|c6}7rrl$f(e7`P{pcIXpH^H_A3H4G|8__T`bsa=;uew+yL84Ma|NiJ4%p##zy6WV9Fbp?Sm{=X$pp(~uh>`#oq_1VA|9D`q{h2aoHP<6xhNY%q0S-jIzA;<?1QOZlqONl+<OolumUd4$dlC7mC85k&N9^ft!yK4N}yU+C)BLIpU*g#&!9>Dol8ngR5$-rg-T?b2(1gacfGTwL%TvTK}s6+#MHh_abq{0KvsHOUxU^>l=r&}zBdU)K+t;S#?k0!%#yd)EaalV5ya2>Dbk6MEcIZ#ZjeIJsWx@BGrgR*N-?&8y_RmoJq30^m&k3XfE+{K-BgCVjuwl2dEKMzFMeX$)e;7FS@bf8iZrXJN%)on*Y?G6-1h77@^SvfRE<&O`~Gf-1Z%Xf@cV)#kl2EPTj8m!IR6(k6~OvowbAS?-(4mATwBu`j{V}S`d$P-WyXZ7nL;$yu`%8nag2EY<AEybChz6?S*I7XE@xW~D6lcN{V&{7Q=3??ea1Dj7u&)$cN>lO+h!F|~A8gygkW;6hcbi1s@@6Oj8qWMjiqZAgEF$W#@vYhUp1hNMO*|OFT1qb$DDL1y}c8Mf4NvdJ@DL;kP$WQY-#=2Z@ZEXvBaGhpM3aVQ#Gud`(umy}7DNa#)8psS@iA3*MrMrRjL)~j2>p>>?FNS9JdB*JIr#84<6QM$mH>k;OSL4encP*qxSZ}lZ6FCJbcx}GBm&$;_xY|v~Zh2rt9zY6dDdE#c!l^gmviy}7S15OkH^?14^l+)h%RgP<0J;NQ_C6vo;4e)<Qml4(@s~oyO8z>`ne4B%gum=8&WDMu8z;^L_*Fp-rsH#)V5<V9f~BrvO(+_O@_2G~G-#PMq<8GOLDCvprOTcd9W>BS2yTI0@=1*=5#K-6lpDf2Ljxey7+Q%q)O{u_i^zCHvnAsUMXFIaj8>JlxKld53=iPEf(q!TXy6q-bXbb$Ziu~G-hlC4y@3wifOiVG_LGiT>Wx?I@5qN=1P#PVBHE;7^py*l2uP|7PL<)9<pwuHL;)j{=uL=KpaC%-0N*l1py5{}kj=yfWQhV?W~xw1eOz``Sy?N?pYr^U6V>e8(vCkBn8IG#^$~fjN`t_$mUMM{<MRGMU8AY9e3dnrJV`{>)kTx;=w=tRaMV=B$OJ^64v%!&ArSk@EkM_t(zl7I!AHA7WqJ;MNlU(<jV9=FzKXbKB<hxKOc>EQXb|D>3(ahzpKD?DJQ+$;2Eoe67`DQ|nmsvYgrhQXMJlT*2Ru;Ptf}5xc}6|gIN&(`k+D1LU?GPPjSd_A$zgC2v^s$%MM=Lt#{HFYfoFjLckAyle6fB>G`Dga`9L^xlDz&$IDbDEyTbgOa<*nujyGF`pDdPscGrHU=_Vh7w%}gwnVe0YVWEY1xgYGc@FGK>P6f=#4(sD0aLH$~$`D;Jlx>I`W=o7+vuKHARXy>Y6xnvjrW@a(@Mme6>nTh-<3nKrF}92^&B<hW!7g*uAq}c<<Sq>@%Z5iQsB9_x_mLb=)ZFwrC&2cE^3S6Zs!?Qih(zntBSwS}Cdy-CXeBmMcu=JSwD%3eFPF0t(Zf`<Sq=%ZEhXW^t<vMm1z{3iMPsg)1#6jsX(kpe5m#O32hUC*D88SQ6^)8#d16LBd5LaCHj$p9y%@?`s8M@e4TIL)4yJF!fUOV9pdoqF&hU`w>X5gsO)Z0Ibb#hxAMn+1X&alXXo+i79y~zb4g{c=dntp)IcS3^Of8#Ollz!+1^VTO#~yr~K$7SJDNSopz*n1|-usR@wM;INUxF(HNwNiG9iYHK!D0G4mm_dxKx2Li5cJ~Z;D>?s{9F|EeCc9wfE@SpTO{eeU^?zENvwFlpO(bP6Jg(9wMXkQ)k3IYTNtm!8X}HR=>LckU`Z=3nW$5WRcI^?FVjyt38}WCFX|c4^BsF~9c<S0n~5QB24#Ppi```onN}jEUd<!_`W;sJHQpMv8YV9qCJsk{u-rC$FLV152<ck3)L%(psCpxe0+2?&<D}?3nM-69x*&iH<VLxJ$(I@D`&FXqe6yl42I}VYeGQ>xUU(TaL}BNekPE4%<TJkOTn34=vtrFwKMny^kYf#NkwNg?f-(I4zJJ27KcO8UZ|U3-tZnMfAK-Qg|0Wh9a3N|&cIf(j|BvXv-a3)Ds<tmBp?n6XRhe%>(-cxKd6?pvJ*7^h!$ehjWMlQZTiL}Co2nj+)JtSZ?4Q?(G(GKkMu7%sx*E$y3tXvF!9S*9AG_o7WCV19kwy#yw7$bMEYB|430&JCqglxU7x`_nyk>Q4S#k3NtuQO{Pk_Cj^(}A^zq)uwxR#k?N!+Y`s&-vYJ>Z2TF3_|$pnTbOrAIr&S{3F%{iQC~J}CvSa)hK=!IWk;etb1fmMjcmEL;~wD{)m?ye*5)R`Jia^mvFOySp-PR~*Bp_ARMsbgzS+8ra)~{`SVW(2s#Eu!@%s@{I`gtZE_KDvVocG*b;SV>8|Evh<<|YID}}IyM;4z5~+cyEz}U2sCFds<@;(auHHrRStIgFcoN!0mfr6o4~1f_N)8z-k)1+phljy?e;bpPlAYS(;-a^B9>j={P?3#C;iVYaFRt-B(fncqdeWRnY3<=A~<A{g{9l|paSs#3eJspR8f`u@2x0GxK#hT(IL|r|LH|Ud35DMUJOIdX_Kr2*a4~5F)(CzPD6NraD_lfKqSMH`kfjP-_6tNo_r@7EU497NFo`)3`dpRDKwX<rPsd%0UOiEADs57O5m_~nLW4!xjV;s2lMC3Y8${&Y~R``f*WSJ?~03LYGSL#p;|U5pmwT^V=3V!vk({(yii&T%hM&^F17i|#2;~1wx2j?n(kd>$1$#ixWMx_LMro#-`epv0QP?(aBz6&YH5GCC^QW!n%tV<Xtz7q-A2IZ8FUs*XC9m}0)eGQs?^*AV<Z&Mu5_rHSV}TP2o97XFlRDx;-8|=YM0myVs@d9s^7m)bDz5Zip~B2XlzC+1P1*~t1p2eBKBT<rKhQKW|B5oAm*!?l%?&w=AqZCl7TX3!j;uYUWqo!v?%8z*rz3--m2f=fP_Z5jP(!!kdlDY(B@=Lg+6+M6)fy=fmq11ovc$TrY_Zl=H^a3&=M7a(j#$P=^=&4PzD_=odgulHFOo!j}ZUy*e|dzOaI%|gm$I;-vX}GSiMfNb)s_XB`7O2wQIjpykoa(tVLX5y@m|S>_&WNPhvPf2nKZQK0%bM5A#`)XWdM@wm`GMQp(6t%JMATk}!t`U;Iw<xY;vwxWpufCy>;16*~YSvCxOz6HqrrccXwvc^Zrj+sj!|gjsNAsE@%aJ2<cP5AFmtGiBF<7CEG&DT(|OGx##2){HRx=rowDE7!zwIF@I4)MU)`9Pd9*0aC)Sy-(8y)qi-ZW10>`DKb@t?g;w>ttWm7al%d|W#PF)L<GhlHAHE=p89J)$(C7NUkhh_#bBFs-*1YDX<vSn{}9gj%s#4e&?winlj_I+q5-GE8VXO65quo7O?iQ1MpAC$*s5>!id%{*$+`P2!baIxnULRtV~`n&gKL^-b{a9dfCsSs6=tSun@y1hl$sRZ!qg~@;$%C949U5hqOZ@zV|^SlKQE@=m+yakFd@aSll%s$;0gj$sYPk$Q;7@JaYv1C<|IaR#Kw9n(tpVA&QDab@G1V7#e_{@<c=hZM**A1>^*5rWb-S-;O4A#)&+M6)VSXxbdD9K#py3xo@(Nt2{O!oXjdA+oe5gBRe3LFTO&`#RD;efo_tBugJQ`&qxEbJFad1pVH!V*Zw?+15b*~~RXy<ay_3M>#R_?8f*(UE3#u^kVF7db4T=&7^Uu^~3gOHQf4T^rIq;Ph2iOq2?BcaJmMIG81dPieKA@1rzSI$>gn-CJi=>X3Lz)BuCV}IL{gy243oHTjbUzItR5Fb+FWv{jI$P*CtylD-cj{-F#x~C*D?IBr5diyFi%(#oo*0M7n`4}fRz7E3$qlx#t7TtD<svCo-ur(?*GpwMdx@oO$g?GtOm{}|hs!MmtivtBfFr(BU}&@;^(j=TVRnDjkwcknS0E&%T@i7dz^fs{{~3zgwV{_}>Ex>^_frV@to>Xqo^G#r2+wJUQ=^DKZ%T<{m&6B_K)C2w9vPL(UzKGidI^||Irj`uRnn9=bZrt>-Fu9gjeQhn0CMtlgW$8z+BQp@5h%#s4&Ce45zlFHnDa)lh7N&RX)^mhgk}Kd*J(ond-qyZlpP5+gZysIOolkq7{o#5aGpMQBr{yug3lYHdq21xN{Ah+VXTPBZ;%Fh)FRzP%7~+29PXv~hL;j1T0@U&R|7@{{JlPkUQv}t)^l(eVmk2&fS@l42V25U$OjW8_1wLvbT>Y~%Lzx~58A8}D*mOTdBd_e{Lu@v^;e7IetG=WO;q=tbLDx=b~h{o+WP;=i1ZHlnrO=u*7+I1W8!!^6ytgKW2EN>DqgBv>jZwZOt@FH)N(YfpWHt!EyvfX(3|WF;;wV}Ni&AmC~Rmn`9!BDjy^qQ{jj@YYNlAn!*{O8scnkyxA4y-Y*@>o_{h0<7yBZDVd?rtKYLzpW2odSW{7Af{Wi3UA6Lo?ciN&d1dbH;j*5Yia;H3CnSO(q1|u$Nt`)A<ES^&w{=CTf6Y&)o?8qU$rc9jn;NQEHP>q1?OWEEfO^ru=otB9H%1pctR4skNW<%skGtqO^I`~9~?3di|I2&`-#EsLbtFS%dv7p}y_684hS)MPO6j&~8THxW3>#2T?CUq<s=t9y9m5o~%7u4o|pHowM4ohrHz(VuYiMHSk3(AP(^PHYD5If<|O$;wAE%~kc%40Ik%DMsX4nRmA?_y+_8uPz%{E`H13X1s7Kts;Aj?R96oEOg#lzVjn<QM|l?Mx{vz$~c^^M6y*h}pLnJxX<3Dzb8kS_6?~Xm>?KM2UqwI@NrW>naKuiUJUN0=WXt0^J%SbT}Awo6eg%cF*acfWpBsB$^`7<c8Gd(1Cz(X(E~BakL*A1L@)maX@O@pd4}0fcU|Pc>@4oFhq!{z^nqJ2<jxjge_`>B`?#`=}<s)ARb1@lr052R7!v;f=D!_w7AA>+dtj5H+PL75s+`sn7+0?|FYIxV~#yro1JYl_nl7JvDVE}zd3E@p8b(|+mZ1uS9Ptc+~1A+^)*E#D7VGh+}^Uk_4%FZYyQ46vc{OXW8chrSL(JqTg|QZyHnQKuf~h9dt=INdnGf6%d&T~C3B{>rq3ZwcQMp#$`X}%<pv$=UcSNIU(Z&)*Hh895*xGSBZ*Fg#6*N@G6ViGJO<Atb2Ssg8;LY*jlIjJN1~J$s;0S$3UfmZP&Jt0VbU=Pp$y2lrRiL6w>8r;8T}YM+khRQ_(GBZGC=vtP>m>n^cY1uZAK!Id@D~zMn)zn!7jVp-e=y=+*A=*L`b0EAwfih{nlEa+c)<*w)@N+^1e4iZ@<p<zp>UJK_?(68_1Gzws3-GH=*el6bqm{;~eisv>Np#n5jS?8eYnlLe;BAxFs3onLf>6!Y%`el05RdZ(Q-`Gn`M<IMeYOyFb{iBclru75*!Qs95&M$<xT_$VlkOXtW0JW=Ou{wQ6zx-_DG`|3fK|N5<(i%CL+EfB+y5jb=P-Ai<FLcdkLK^K`wixyBkA!dqtnZnp25t7|@UuDiW@xA%3;T65ri&N6rGSv$Bl_I8f>!M)k)0<67bcE`;bhu!xtkdx8nfoSN<P#zr`5fDU4h2ujsO`qw4HTWDV1}iBm4pdS!Ry8jLcN0S30eT2cb;DGnQTQ4Y&#sl)s#1=tsmtRj)-Y@w446C_WkB>Pqv=Uy8iADe=kv+UE^HRF)dMG8GC6HLrqAbdQHnDfi>Q?Alv%)Dn2OJbHTaFPg+)>eg&2joIO*W15dz4lpwce9%ab&4l}U-{qy=}ufus;c^C+-n+w|x2;lLn^B$8Ot$Q!|o`uIrv_;~7pZZ>bgXf)D13LYR&6VO9kiEyx4A1Gbc2o;W|krNB`z}Mseg0ns{>!YQ!qdi4|mWhi323Q`1Lql>*yDBJ<C@vxqPKb0u;<50UkWdOSnNqV`D&fSl8dizPY8+8=F>#S09vuYEB^{iPT80gc1dT7q21-DQ35@kVdQsDeg4PSX8?>TfV6Y6Ot2Tu{2$Uc4kTXATx3-$Rpu+8{cQV$i6W!jw%2qjyJ#T<KPF+LIlUuWY+~>V{89#7%RkeMcgMsl)krSG2*&7-_pO5=!bLdAm6qKLcT)k8EIlO7|*@~vVz2KcXP~&Xvnu4|CG&EDj@yy|Dv-ef~hYfaCw#pa{m`@Ilb-wA%I^o@)eplx>Ru0EEO(JXyIrS{#=;n3T&G`=bx@Jwm_8%HrayT5sfc(R&+Bh3yU|>98JY-@lQ&?P_xtk|FA@}*46^+?8G)SFJXQFfA(d-8`4#uph>nl@L5a*_51OyWl5DhNR7#0`h1>V^Tb@?e_acO@@j>W{pMF9hyiVBJePQ`=-r?a49f<vL;k`fmT4n(k2RPcnv=Wd*IFkK<JaniYH)+mMu50*ek2sjgF1oH|=jO4C&357DANQLq(z<v^#?*aoSun{~C%S-U^V88<7;X)+}M6j@Epojo5__yFmpb^l>193!w1C<reV@Pp;Z^gs$xzMJK?RPWhY=CoNk^ia8^V79u7~S;Tes{(K8MT?7Mp{70lsH&#Q5H~kBVABL(<nXiU8biYlAZ_z#52+@lJqnHfQ&el2fhd5c_kwr6bmIGF@eYhqJ)fWG9>SDNFf}flZs0y1eKcLQ8EHT_Jk0yrJ4upfkgwgE;0;sfrPYGGHU}-)&^!n0m!(7P(XAbI*6g@Kp>_=0l_k@iw=f_WMyOsM1UZ2X;~K`A^1WrMvtLn@>u`b>Db)rwpu=~_DY698LfUR_{*OP%VTZnqBC8p*u0Bz)h);J5c3V$u;1E)gY?jv^Wfkda$j^3;mW%25OU%mvAh=5xIqkAPzrJLz`=v}Fc1pjc}TK4qz;lrlJQ7JuVbWCre*;xBoY#mjM_{YX@NrO!2<^l5MzDdE<8yjz@tMU5I~~v;}LqJ(5{5HA%YNzM4~q$`dBC^Ei5=%_<tYz*@&1Z$=4=1u&u>ioaqOSkG$~n(Wp&{VN;b7Lp~6VjJEXi`Fwt1f1FJW8X3Hwi5WJZ_3_c3Tne<2*;TU1k$?meifXjdHmYTW*jb@WsKTRTW8`^87y}+AqZ4Kd%4FoBFd!$FQA<dOB_y=qL9i};7ll#_ZakI^-K?mjfHnghSXsdp6%|xTSt%AKAKs~4OFT5a-X+y$=hCRo_Bcjl+J@QC6+=w-N-||O%Zq_SO%!m!rFls$8?2Eq50Zm=pUjtt7*Zn^4j>Ve5DY3Vw#kc35g_dicnNT%<<d6mCLMsmU73yg>5X(e6VFiGZ3Cvq;BGyJNqXyz+S;Wq6oHv)6NaboqfkO0O2e*2&#I^0@~dOI%k8*1Z6&JY#6g6j%tm*>$J3Osnx1B)1V>QmgY1|(*2jAbMI$4kM8%{nZb;u0CMC^c3n~kKM4pJqr71^h!=Oh=s=>%3r9lN*qZP~K0pZ0*D8FI5rMr~17b+&pBQw6_lDEZ7Ns>(XQK`<|zB=2?^k(YqJYT;<?X;PD|7C6NPF|+Tv>PhtvRr5By4=~_mZP$EyXpAZ_N&W&cKysPm0g?qt2cG5z0Z2tw)5<Fj<sve>b=?0ozou~b-P=yTh^4@*)y}$-*3L$w7t{YGiR+iWiGd=yGv%zpUKbmTe+2OTi3QV#@ei&zw3}OW8S>i-8xRT?%9~LrS|&dcFzCYn#<<7>DYB^Yn%VhZJFIVGq*p}{cT=;ZqAv%J*WP%{7=Vh<K9`>XD+AeYRkP%wOK#=Z=B2CvVFQ^x}Gc>XR347_^X`>?9}W`NefOWm%A}`$<N(9pPSRM=2q9=`KxZZThn*Xj9uR`fB(jqx%KneyKHao?2I{U?O1g+opa9VH|JPtJO0nc(j{ZPOjVoaI?Z<r8-D(?b<Ny79_QiUaE|5Z_iVV9%z~{h$42Nw-Wg$$-rwBZdDFeQw%U)*{eN3;UhZG_?rqjqWyae5vh%iQ<@N1m|NfTF^4s#dZQ7ETb+hL0ch;DFs%~ee<M3!|+vtF_hBDM5XbHOS0^2oVTr?S-csf!-&eG|pC|NSg`>;6s#@?AQ_SSaSwf4`fvt8@B#ZOgGRolv!D!7?XSJ3V23Myk1uKk%hUCB)u)8}`&{J$+@uFjM~1ZFTo1R0FQv=(NBPvNxj`X#nrnOm$dN7x`zfGDb=L!l6Z!N{l)so6s&kw{Gs#08iDs6=%Oy^II|03ZM(au^^QkcUJ<i8v0UJPkiY;|meU&x5o0Fcisf6v80Q7=wrb1ZIF_G(iFa(tQ3b@G{MtD%!*o{5OV98i%2}A`uLi_QyeA^bm}u-sdTR54TC#eWK{sgarvVxZ<4g2l0nDq7$>O#vS)Z<P-rpHhj|iU5QNPSmwIi%UT?sFf|l?YvvUmAnY)Ji;xcBZdDOr7{z^@(i3IoR>BkcAuYF$Xac@kN54ZC@R*kx%()=HVHju&(Wov0SV8@gJq(}VtbX{d+J|A2%YHI4;tK+&sv%9o0QOuoD^>z04g5hA-uOnhesky!=^1dz^-V-JzL9M9#FFHWeFYq~Is;rfS%MO%n6HJ#4bVtaTgXI9G-mkI_*O5GKn)^5cLmHMSOeznasiT2<fo=__cs6Kt#n`=H{loMiCJ`ivIfXFBH;b4HQ(9*oDUugtgz&~jfH@HPl{3*Zx+FK(}S2JQ1!F2Nvbs=XTIjoJ|=8Y8!dUy5ute)bIFd%gkXW{(o6@i#v^zmU{U7NT_BW7P<3iN2LS2bdN%-o=K4>*RKT`~F2$YaBw*0ze}L&XUdq0~Q7rx6GFoociZ*M3XVks?0N{Y9l#X)1h<bFVox1l+cFVm&i#b6yeUt7?5+|EOxhbZYR($(+B|ERgV*Mm}tpX1)^#5o(QfFa*6R3s65+}KlT1Nnc*p3wYuO2w`8Hw4b2~M=mzpA4DOm1unwu#Mwfs}&&|B?R{`eCrokiWd;VMB4I%*vBFQoxe3I5P&ZSfM2HZ3n*(!=YR%LKee0jt)Ef&z%;3w?vZ>PKBhu>3$@MlGVRT%Yc>BotDp(@9qyfS3{eZ?H%5Bw!&48Qrfvu`9&b!?A1Wf2J*1iw>niks6;Miqc*Em(x$Uy9^EerAJ}V~U(R}FPMQk>F&F4oG)}6#mjXyl*(Q^mIDG^8`jn6_VxGl}Egiy<MjCI%wq_0z(4<%NVE1h;q5A1KT9QS=ex+)KYRe>Y1WiRwI9HYC6~4078;a|t7~t30$%z27`4G*A1?v)Sc=9*cThgKFWc?frjDQeuwWiENGQ>&tFzYl3U}{ki1uVR71*yeb8<u7ZHkD8Tl#xwvu77`4daHo+4G6WF<he%>L=l8RECkqULZkWw{ud_VED-7j{ki8s3L(!T0o=x7u%K3UR>fZgiEI}i!Qr+lotTb&evLuPqplDC(gDBU4i=$OS{?3tINXsN?)_?9h=Xo|vC`aRI`WF|y55W$&|khg@^n~yuK|%!5(`><di^Zbds@R(gP|{2KMQeCMdSw!w$iIo#mP7q(+%+z`~CR<+XeiTu<U?hl{DIyl1G%LL|(k`@bVN%P72oQG)0DR9`Mne2Du3`=wK64?OQUcCc$w*5n$7JA2zQRM|QNz;2_k#T^b0plj{^dl<Ns40LwN>R`d^KRJrTqaD(vhFI!7d=8gpW1>VEwzHun1hzew;z^rU3$E^~TMF#6M6g5h|1?Z`o(P)#GS*X@QX!JhBO-cPa#s8v{IoXNzw#YE|OG_ruwjXv6Wx`<3OYW7xL;Hj^)(Q&s!Cm8I-w38ihPayfpX($VbS2iC;GgU*{LWY<rOz`0*FsWTzt-6Fbmf*l9EE8AO>K$zDQR!j{9RnG(M80-jMGAp?alHFV1{bOdM-F8#9zA<XXcXAMu_{WQ7$DAnAG^twt4ml{^>4@*Z~0~wAD35<VXyY$?fS;4DIBR04_Bq1P)nn4xb>xy@P6$^mq~EQmRr8Lo2+(tt>*{P@>f-kJS9_<3=mw%aGvvkJjro@6AZ7dqc}oRkoMMb%W`*#6i@PPMwM0{21G-kyr|$gvbI9{dgzsWHUQT6MG13#<P6jQ8kz%;4H(2ldvdGDL*I+g1&%P5c*SY)e;0@*Sw4TVwS^%u$5jPvH4f)OJ}7t&&DM){LnK#2O0^ch*wijIn<ML9EgMpNsLKFu<ajcQWzFWHjsD9DZ(;}IoiOEfHF#jV<7{{n3*(j7kSwgOc>&<uJb<**ngBci$WkjXkj^nQSAS_@wYi^W0g_O=95+WHH!jduTDS5!kU7HJ&r4Asi~~$vR6qG0bOq}snSsK<sXQF3o1uZjWofAf-}*|V@G5YLT##sl1Ol^H@0QgRwRTl#q*A?NAsCLln;X4l@ga7kk`XUqJ$-Va}FM>Z_z|gknW=$9irz9hZd2$zAUM>H`LGzP^tLPKeYbW*-+XfF%l`mLUB^CxMx-?$@rG*;=?P=8P`l0FiO;r<J6Zzw8B);$4jn}%5VfTk5QuZI~7q62W%N?BJnJy7=gJWD6ynry4Z0zcsHD~EUC}N__QTGSg-46^3|v%&#-CfuiXw2L%hu2NhUxOSpK9(Oqw`HRz=N8ho2$BceWyt3nVdb8XX*iJ4Uo2=eb4I3~1g4Vv-(Zm3@ICybZf_L7`<;$U<H<yfW!>x<mx<f~>qW`_USx4SFULRW-s`GtR;U&W_~$Fd}5EdQj0}!AFuWaLUAtT|m>}2q~*CW4x6zFAE{?$iEtIU_{8<sh$_v($+T5GK;OrXf)!jh5%7@|KT;2NT78-8nB)^jg$1k(I(1#3wG_40FMg9wMG01kDj1WmTaY#s)e#)q2XA<T=!QY?&t(@LD2ic867aSqL6*o@XtP;oPvJpw7EKI;%k_<SvL(O9P!huZW}4P9NT-@v84bTh}_3T`ZIYQYMZS9C`OuFu5jTOQridx6qe!UqHhxH#a_znK_QuE^m@HEso=};&>>(nRf`e(IoMxB%CZ4Yc<lx#-C)NE56!jwl8I0mYom;Y?f`4n^}By+X`_*Ij$-u|@T-(Ut{>#gaY@>ecah&?gIzNE7-ms7g1J+*f;fWa;zi7!oy^BsR6zq$WhNXIqw<$-`w-GT`B*vd2rNGXH>kX}&-ak1wc)isCog9bv{-5?WK;0}_(qBz-c_}>Jxd5f>}-*?ZEeOwd<(rAQ1@&n^<&QBPZIjRbDVrl8w?*)30A{Sokzk#<D6k=$fLA^wGXh-Fe2m5ImND+aK1xVp{`<-^1g^}h*AsXg)dqK@k5=s|MMR6K~69WBnwkY++F-h3@51q)Lp?M+C`aLhcR=y6}mg6X5KHw=YJGHs6msd+He-gMvxZZ4ljqJX!&aPtJIXF_C8kapA^$SuJ`>@G^HhR+dr*cTO5N}kcD&tW5wOGo%*a3_Kf!Xq4Jg7sefBL%X~Qwi&fGw(rWVF82d88<0><rV};qYf2BmVbR*SyXa<E-#YA6I*ELUPpMix;=83l|K_}jL1|}|_xpk_5?ky1*8hVC=Y$TfUf{J<?)>uK9s{dE_!t#7?f5eEE!R>-oEyFl8K8|ZO_=1Py;~GbiB&W0iW)AezhtW3BUUar)-`7b;N{Yg}-%~G5cKZwNPcdAwmrk_xmpg~QCZmLa9<dhz#u)V@`0T2c;sssKCL&YNzh6T0`ysrYn^bY2yJ;X)7HO)IU{uhJ1#5@8hh+L8-c;yXbIB7#9#gwc<Y9=3)!YG+&i~;tlBxTkxM<^ul)b?dUZpj$@ex*Lh<rCt#+R6?s9>SaNXah?&_0@p-7lQR?@@+yl6tm1qIOt>(eb40g-sFWN;QwZbpBLC4`VKKi>yhBCE+?6!>dWo8Ck3-mT7Y_msg<6Xkw-xSHNS;ur2B#(u=<wdcszw>pn7%7+L_b5En~j+U(~!qx@>_4@#Q_TLui)c?6K{S8$5Y)D>jcsSHg!ZZPq|=F(oQ>0;qH)pp1?ZC(a`$u`L3d;V0~7#Jv-5d0A*MKy|7WGWdD$o*R~XuY?GCm_5`2GXJ|9ElPnt{yn45wN(Djpz|712I}BhI}+cWj*pd2-lvn0p!daAcyLHeNOU%koGe$3WGyM`-`b8F`T=|ooP51I9G+vt<{Zvs8walg3P~k$}{wp4tBvSFR#xow{HXSI&5&}sWPOdsA|84{#JF68OZ^pm{+73S>1f{WnWY*6>e(iN9NZFf~1TJ(fuzzy|k(dJH7_jolFNpoGI;O%ia~9n-Y+jZbyUsXDG#7Qb#-u0U|uxyCG?V4VM0zin_p;k<p$rO!eSVqe8o>0N6x-=7~-vAQ=bH%uF{qA?-3-PXfXVkw2ZXR~;8G<7B0IaQkaX{i428xLZ7=1Th}Ya7(2N|AHFp+Os(jcH=CaG0>4nR55?nKAk>%2QCrpT1#%xPzJm~BQR>C)wS=Lv6j~>q7=a5>_8vJMc5tMe#|zpj_CYJTlngySIGk*wf1ySSwMoC&r5B8V*Nz<<khg9?z;j%$MUS4KXYj#*wCtmx>zoXG#UsQN;fXiE5J{es*P?>L!zQOtL&okM1hvq(FY);6=>p$y6Gg;*<o8_7$eY04G>8v-_<sl7$~t_wfdSLV9->fl&?=6EoE6W*r(2?-t_(ES+YAdrewF`Xqw#1Su3tMPtDjKbeO(tyF6c{$6MwBuP0~CMgw4VJNjsTT<QZbW9v!j)jScORC0l%9P0@exQeN@yX?-K`p%_cg_0_GpAQ-{=QGtbylJS05Rka)=t09AN>)$KTWr$|OV`nCjMp!`BmuFNlu<wx<Vi2P6{NCydxoxM6pR-4Abj83?%N*mUoNW17Hc$CmC84gjZBc1IiLUP`Tcv5UgYlt)eU$H8q2B5#v~yQ6LRo(-XITYi|uhcWWJ5nzc>Xt#Au8_F$o9}Lku?A-mz;_wZzj6k=;Ynn9)}g=|g)$FRIYq9Vqyr&W8A~6O9p9d}3bwKke=m*U1L;tnsgm%KI8-$H<*lj4+LJM_A5IUQ)-p<fp<;G)AD)j=0uV4-AUrLpm@GPSF;{fhU>{6T_#V^t4(AMYzSC;B~~iu|;hw<Rz|$0hpOxl$evM+WgHmc;L|A+SzpYITelw8RW&D<-?g=CyD(0(OpSYawY9c0xd8b4oJ~Q?57dxxD+*yX%|ABpt*|dR-N024nYYhm;^Vm+<R-)22kDmOG^rr%U8Ec@B;W2a}uH3;I!fg=}P&D@hP^!d!TyR=qoCvL@7VAB0}nS3Vz#|d3@AF7~dvXII7hM*u_DB0xT&s8-IOTz7Gy_mGkB_*&cEKgjG{q>@EVHB`WO=lL8k?@N#%re!E!?M%?onMJcQ1clY>;6h30cREB3d+L0<lRQGd|!FBy==^;~Y?g8cG0RFmk?%?=_Bs$POE}pXgoU*E>kSe79AyO$R{Or1HyNYI=58oA`LO|zk5+s6bwU^`>cB8nZ8Op{0eqM02qLp6IVY8y~h=c|kJ}BhmujxUn>s?Mbx}A{!uc0WBkQ?l|15H+(&U>Mg(6P|Qz0LMVfz6L1bzuhkebxvJgi#+*$ugWt5(fL#2#kEk`Azrx!9#P|1tEXD5p{HQ+`5|5tl`WL(3uDjFUq>!vO8dpi^R1pTHLa18iJ)&x=l~Fz5)^JGhFVTSsJi7lE0Gd9a1AL?U(a8_=ziwUu=M)_qoZ>svQVG0XiW!SblHVV#MYM!vIHDa>3as(wQ{<s~w8@WJr6O>fUfMJYsP;<U66otmggJ{SDMU+wuJjdLn$rIaa^T=Q^Mvo6NQmeZMn-FyE_xl(2m>4&zs3@TR6H1*qs=i<*i9;DA*6njBLVS0PIb-?Mh+`0Ik?wV9H#m)IQM>qpzCY`iH7<V~VWfln2&t|(tg7C=&9ARrI_B2TGuFiI51LI}O%k<A3kTuj8Z`F^P$^ONMo2jSDZBhPRW@4Orna&oQX&J~jf6QA~_6w;eVf}#bWsB01JQ5(HZDa0<OsJ8&N(}}<qAlMXqy_|YUTj`F&C7{8VVk}UsxW51Wpg5z(vFW~t&>T^w2W;@1Ro-R7SZKhG7($HL*?KPlA!nJ$(26^mr(j50MyPqdKe$$(8B}<IaGP77&h5C$FwmbPdN;ROK39<N7^qHGJfuSBd4QAh%U)c&VP0+cok%g?Ir)#8uphsE(jZ<Gy%RjB#xy3bV6FIk$~T$YBN>%G*u|6Lgn0~#sQ9W|nvt-zo@!c-@Mopk;6de*F@g|g;a14xW%^Z=BZsHcF{^s|^SRAPtt<C|S(yqS3={}vAyMxj^dTBeOzkt?XFK$$Wy>-S%3vm?5<bGEFf0rOyYz(p>s?M*U1jj_`MVsmrJ`FUraXdef^;IQ{C4;V8FSb?JRfk}N&-qOol%;-I@g;m4g5VFItE;EhM}q(+gB_WjRwYNfqK60YV@B7<VnJ%p})L;*T<q{lL=%nkN!Yq2hNg4ul&Hcp9SRR+WV=1>!$*1H|qZ*0FWM-c&b~J@pxDtaw;at?o@NpZ2P#aFjDMEqRfbM9T~Y+1sM)G7H`PP+gH0pSh9QzO!JgMvM%Z@ME>s59~L#I#O~a#3fJ<9iaLbc(E;~CiGwS&76sOH#F+Gm7JK9wX_?+ZB?CU*3xQajDNVQpVFUR;C5lSRbWBgm2?+7fz$M=Nge+a=LCcWP<AsLB57(9LqAV_s2L5G*YEE?%r4cgrOBx6gbG{p#GSbHZSHqemQ~thVuVYP>jD8Kq;QbMd7Av-gAvL;_3H^8)toKxM4CDvu^3#5?ou8H2yh|(4nG=>BYMBx*NMI2qdN!uHgvtilW&s$CGrLcRhNhoA)_9(J2DA}9<xtA293aiXqHeP?4r(_{Nn)4a9lofifXm<RkVG{)(t!S($iG4fd~D({ilYczd4@iCgo_o3QQ+F009?d1Z2$1uNFMcMOC&eolI>)3^hf()QF^;Ys)X5uwvsZ3Y#}Wy>1Ot{vS$S-nd}_!l~Vvd>B(8}Hi-q18MpkwiUqSAxaXD%7=8f_0D$~Y^+S*LqYSJ>SN=cP#m$_sH2}e>2K(qlV4gEPLhJpt;(=yNPq&E&6&JX(R;MH=R9Qm}vTB&2#HgqbAboM=Mj)0LNSfS=OE>zm;Cb&U*5R&3^Z+#e!%D&d$*q&N+%7eMzu49S3Rlzf=UJ@%rOOk`gqr`AhBaC0`Z`iE6n~h#RSExP{lTixN`H4kJ<uBwK(3<zD7yZ&MwsxM18QFJp;4!wx1H2fChB|?Kp!(vZ-qU*&K9uhvl&|z!fuS521)qvCqjJvhGLw^5jy1PLPWd(5S5o=^%kJVCo7=@U4d|29#{Zs&lzzgmHDm!l*vabVRa;X*FrsJdpH2^9K*HMzv!ohEAloc=weeCFnF^FDntHS)e+Lc&9@l?3r0?=MJOUoWa0d8&4UhWNoqc_LtDjYbReb`e`zCN%{=NBm;L{2bgiDJcib_}e`PY%o?7w~9%rB?40r?8uqDj6kcJ1VKm@8>sm61XH;*yU!U3Vb<i;UMfIIN>(zc+rsDn+sPjS#Y?&BzjKS~HzHSWz}a-?KFHAf3gz2)m%+<Hu!0+|UpdBjnT*Ac^WR5LwA-}5s4Wk|0E=p|<`0zwkA+ZVqUZ<1*curn@Q5Y~0<&yLwq8J&8Tz-Vtl%}?<fqCx2DFHXW}qB>(4nrM0~gyMD5;cg8%X=S<$Cy&Fq3JLWmZyG<wY1ba>M<QOYf(z%P&_#~&%oe)BGYyQbPB;q2#g`Y#V5{H#0y_dpTQv^Y+#SLmJLObGMOTsH8oK&jm*s$N;JwNyw{SPnBt*|$$a<3Q*P%`jlOm2I5E&7tBVi!n#B}@@zm-LTet!yut!hF~7*8SuOULM_f+$K0`M8jsZICzvCqk1fzL`Z~Z!)_O881h9;$%Wiy#bo>FLDuTjNbxKDMxG3FWc;+m;GnePu2kTWdwlGaF_ZyfW3h*&+pFI?1LUqUQ4xokZT$=>L+X4;LFyKNk5e(d2llH&rdamoh??I8*_9=a8S>_48G6$sdsojo-lKMb?$l)xF<-u4m&BZrmnl0uJ_Wq&L9Z`BNqj2Uv%rT(V1JpTCd9WXY(YTR<yp-=8ij_9d`-9h;@1e8`~x(dWFc1F3z}Y>8PqQlN#~(F;&j+>x)f#GX{^}OF2=P1^6zJ8q4Hl1B%V$wm|yo{diMMmIx4Mtk<hX9}o(EQ+AZ%w27E>C{Jk@K9bq)a)l#156<wV5<}1pw2)rnFYn0yFwo(;7E~{1p=6vGHh!VA+m7=yr?m9J)Y1S@lbERFTq4aId=>t0(P=a1-`|tU%95r1CCL4$NfihV%vsoDh1Z~Ii4P#uU(}dtzQa#C{{)EC>f%^D_w0OH_E)TP-H5ZG+f7E7n_W-GhZrdFJS`1!8iJF(EN-!H2|b@ZzIsy41AcWw20&FW$nuCr8%0qn3%qhLwxJJdjeIzQNyXQJ@XEF46iWPB8zkxAOa9_do94C@G87Qo0`)IxpoFCqJnCy}k)R*mfXBfuiV!*|5iJF%i82R>ZS%}1;AEbqVr4Ar<S^*|#Z|6eQDe`_cT=8!^!TSimFwf2Em@~S3#x^fqbFuTdhECy2e#GYX-D{7{1NOZa(jJsEtm-w$d(lm5n{jHH9vJi?V*Cn#|l)jwiEzEBvXEoT{qyY&Y&iEP!hakM8k$jc|?=QTjf$;m#lTX(DqqIGaBsJJuK)oa`9hZ8z2BmL2ksdD5NNQJLZE;)D^XYoA|lX=MpC(ADTa#%u6X64nJ`f9;==ea!fW;fX3luq1wEVT?z~?-J`I)HjE`L6UCBsxhVM6?UOC^&G>wCfk`(eim?U9{O}J48p%w<@6L6Sm6gWa?Ug}K8vv95--G9UC$&20#*u=L0z5NXMlCLxaYoXpI}T}ZYP*#>e-4Upg1LET`y`o@5T|{HcM(oEr!ycO$T)YjHzNoZh3Aqm<kTW`Px;)i*6nsaf_OsiuC5LYup;!3P?o-V@-03)tKRDLNx7cgTC#)S|AI<))W<a`lu9Lm&NN1$xcI#gjC1H0V$-}p6Lax2(*NZJaO3jhh`cG;_0#2A^#;@2jUIrut(RO&`fH(Mf)vZ)z-!uW%|WCq<$oJDPX4|yY04VMvLgk$d9395kN(7=Q9Dk>fQw@EL3<w}o@C>r8fB00vWUzY9VyOJA%1D3$>OG6zh5>{>wUi3>-Vcy8rl%0hgGqW6%wby*$A~)>@WKO5|?S8rCvXM3#Td*Z%yfqhLDz|(-9Ow_Ow*os=wW6$Eh}Irs__U^r|gJOOvjq@tchG4>a$ZrIz^}+7nh9Z&v2=Ir5M$Z+}%Z0&)$8TuTBq52v>%Hb_i&<!wq+p+B`%Dpeikvak(36Oa-Yc*5l&#wLl@N=ei27<(9h$q-Cq(QFmrz;vYRYR#w+9E0m~L*o_>O%97S9uNR&p2)S>63zI_HnPaw5;?%ydAQmEV(0;=>`b9i&w&KE-G#5fm)u49Ey~1#=>|znCXBVK96I;9E@F!Id*lNB!D=q*Xwdeow@1x}ht=w~+HK+P!BP{I3ra%9w*6xGSQh1@AByT`pL^vaMiY~qZ=lm*kQms(RcbuE>ZK1-nv*o+p{oiD=_(rNHOSh4bs|sc6aZ9$)J8P#{ip;e82-)wghK2`?oUkPRtcm9@<gQ2Hq-a`5IH{i&Bhf+$J6-+1us8h06Bm!f?%FH-54>`6KFsjgc!@qfvYulfB>-Lr8&N*1LFS*#(5H_GmY9RL7!zRI=ToAv@zHQ;^V6WjRMc4_+K+KHz*I_X*<Vc2irq|KElMZQ#x_DEu4S^tqSU^pDfv+U)fvdfZg#QVjaLDftVoBEQ{)kAtG>_=VV<ITUj7fc-RX);PUZ+@r9f>5R83a1qyOZZ8n_LWQ`OW;R6W0e~b^Uy7OkHdOHU93cTbgj1@6y@*!O4thb_WazfSYP(`37E1J9<Uv};6T6CGxi%|<d$5zFdzHwu;N<fGdepJ&}%3YZR^-~m2BR_toUEWFrhvt&_0`c;&Qd0hxDgL|ly$yx`Q`SjW9U$t366p6cB)kSN{fD|^q(5p2+wa)Rk<GG^-Ntj5oZ;zA43S6XJ0RHX!{6H_DJJ>wH9Hl%yjRLi#$FuPzbk|V6Dbc<Oo`%mT;&jAW92B^Xyxz$rj(tPBaOB$k3*n8kE58|!#AQ@#9}vA3ndq$rvY+QZ1*3BwOQmK8BF{p9rhoYwL+6@$5EodihEb2k2n~zF;j68V>TvEh45Qv)en?Aavry_Xd^zXc;E!H>ZMx^+Ynr`a<RE_tNc9LCDSuWq}Ykqf5U+=i1YUyIqd!RrXcWr=%ujnxnCQsx8a!NxXVxu^U?hD@o`t2o}D`xF5*8B_I)FMjVh*devb3B%Mv9DY&+j7e14WutRnAgyV+~509nhS8KUfYowXPpw#C7B5tmb+jcEb|fD%lpe|gcY;i;M!)qs3aJW(v&?e|!dK5xr3hp*cg43>v=XRu~+cEz|Js5X)2)WjmrIKv+6ABV=^8QEy478$@kl1a^m)<m+Ol*GFm2iPkw(Tt8H&*9s(hZbTHcuAXf=}&Zl7bw#!fG+B+o}p`>7E^=87L?pI%^4%uEt)A#EPD^)#m12shmXYzQI$V?U@EUi1r1f$GAeHF5`pGXh|-du+Br~@T_31TQTMaiAW_#dZOJQhGV?`6JsEAcO?pPU_&M3>tc_t;6bl-pt1e2ba=415)m#qZy^kihu;3ycj}#ALM#8Jf=@M@r$=isbX-4w+LVgq^YO*?luZEtJlHvh#!JKY7328gCWSx~__QwQgd+v>AlNDpvCLQ1$TYe5*>-QW&q>~0rQYH{dY$=v1(sKbFDl(l&`4xFv5z3$=hmhv(b7|-5&9KsRcLl|Py%+~d>fu#-;AuTG4{_Cx*sMn<4u|2bBhlty67&I^lR-mcloJ4>O8Tf<&EHRce!gw9`V7&Wo%ecV-f)V35uuD5MNY1g^6f%mT_pfC6rwn?9c=AjCg&0|8{c1zaWjfc#vFr6zD&J>uL9Rz;n4ta^Di2aEXJ2f-5_!A-az%=N&E&%_XulxD+qgL(aaRyKZOv@G><0Kn1u=F1>VMEPEf`hjvZw-$6$H@_8Xop;<&$RFC7T|(W(@%2m`SBtRhVl3MwZU$yAII`DMYOYiWh~U%@<dO;BNZb6?lsp=spOZ%A~#>6$6UDmkpzISL9*ivn}@HX3WuD*=ir_Ae34uGUB&G3RlSjAQ?cJWPES(Uh@ou<igvsF|Uay$sj{6*xb#H5nk4Lms=lLj7)fLAs&*oN2j>%Y&EX|KZuv4Q=pAsw?<?EG|5WJrXpC*@8p*K=0_DB`oaJ`J12Oz4rK+SP$;90ffuwMM3%Xj*xy1`MiYdrAzfoH2Xw(DZkCeAVUpv$7+Foi-dtp)16m-rrHJlkZ2sbkP(*LSZj+Oa1>{{_AhF@0M@i=K~zN0hy}F7wG&G1tgFO@p1am6vA9zu^cPh59H0MhZASd&{7?tgx8T!ejNDbrvG^K$Nh@lq-duqpFLa!U<@X39)m^b=C|8SqZEA2btG}cHPNjC%gxTgyZiz!SVws;bY<8qJzm)9UyrTy!iC(&JGAUnxD*lC#<3DAt*y=OCaW*Xt@QU+cyHeS|=#||fRm{T{PMmHvqsrJBPIdU%!BAlkhUpu1=~SxSWV&h5u>&w?A^Hhs{4K7Y1#&;5a_!I$FrvceIA_2VDM?X0om#{=(94cO?1D!s&vgrHNGLnQ$WA8=56j?KFrkS4MXG`lEI`V-KuAQ_l&5e#e4m_Pj<m9ohhTeU9^wj8F&Yw1=F2~%Cpdsi4klCCZEKPQTvB%dTPjM!C(3QE9rz`u$?$={vCHg4DS#ncYg^z6ZI-E{RKFJ?iZT<9^|r2#Lq4WG^48dVM{OHgmN=suXW1uG_m1Tj9=(}c93b#bSpr5GyG9dtB$F9D4zbAFIHIHumqh;W5+SRim_BkCxj>1N^rmLR8X0=oHQyFHH=gGn9Z-CWwWs}OMoQ#M6xk$z)GLv6T-X8R5ZRTAq#?wD3vvR_R2hyToj?+*Mg|8H_qD0dFYsbgy)kT*f0yZH{U-9X-+qWA|LBeg*A5&-h^}o4jEnt@;M&pTK8Uu~{4Uo;bHYap)1~zADF`tR)F$PQ;8x#MDWh|uKmc~0Ng76appN8b>T^5A4*Nx*Zq*@Mou+SVv;O`S)bL%uV?igIiMV-sJG!puJq#N3xWvzPN}~wz{h&>e@WWFo!%k^Zx=RK%&B36hB?^Vs#t+A8rpqNaYl;@dX(^tF9qNB~)U^Y)NT$=?H5b9SzLkeQTF8Kl-NS@>_$%+gw}!xS(_v!Pd}P!*(Pi2qa}a~_e|!1dbcIR71*x@%?uECk!eL4$A}SV-tVsVwc;{_e!Ci<-!+wqmyfwo^X!Yb0Oy=>=m<6YF`8%T<Y-)it7@YCVjO_K`u>;A6*g3dd;>sGPHKm`>RY{cVXF$Ut1=+VkY+hH{e(}uT{GT09^bk`CN)b&VER-i;8(Brgb$IlSfB|Jf?-B-iyYe;t?~5hvh(^#zgBn5}sms2B<(L!LNQR|?Uk&bHOSM9ket4pTu*sq$AHbkBl#a0LBeb2XoqfR6$8GrC>JDb*Uo0PUaj1Ywv&?-sKpkEcg01QfL~i}@k@1|ne7X?K(J~F0XPm$yS+L>M^sv|@OS>by3q;Cvi6S>o6rB&OtC5*gDU{ZAfmqw!Ji2iC`HCdC;!z^`0#GV~3hvH&Ok{4%n#3_vjpDiIw4)##??5wJ7jauM+%D)n-#C&kwa8=m7nGRSPTpLscH(_FZm~e6{!?g78Je<Yc7|haZ_6cb)AFRqCgt9hbIXMI<=o{Qh)rL0i&b;j(4=2849?||BLO+rs-BLZr`+IdD3>iU8#*r$%HPEs14>b#Z5bx+Q38v5vM(78=H_Ed=uQd;pCz-r1+wN~GAC(@0a3=EqMqYhYGXo`10^^J4Bv|;am{&z83wJy>D8j=8xtue1gty24iRq;Ivg#F_r_bVIKF4FnSC`bpj0yPh_*p(e`oM0iH$tP^tSQ<I&$S9Fm;@eJXAT##Czrq;zTNS@v{5NLRDH_o_=j8MEr5rpkrRy#4)jAJt?zJ5u5?bANjhDk<mbtGC_Hqq6Fp0TZ-C<sndZFLd}Hv_u3|*D42qVXpCO${TJS!6!nfBbp)~cVn(+y^%NQ`W_4_e6z1vE5{<sY$pbRosvUy40Q%@<)**(dCH5KltMKifyTtzk6`(e_z86rK@SN`eWdo`KedyUcZ;;cH@a7$N?01IOv7Gt7zXmp1p0;P@SMP|_GwDaMBV^B=doB{znF}C+;KS&PF|j|hO|Xw`Tf9)Y63$PW$Tc#T9i`wvhZ;gmZtQ|QOxez|V2sopg{D0dEJznnc7^HiHV4*CF#gaKs}j&O8o&a~JS!07N*@+h>G*G8usceHJ|VOHM*Tj(1)F1Q=I8jrVQ$IOOYVy3$}iMPG82=QMlAJ_=g6p9C<aftZ@dYr*MENM`(L_7_{F3!YvAMsjVqg{A1rtJ5r^1p?=LVDOnlYe&K}ndNL^(fjqh-o^G<L9STLK=-{^|StbU6vZc{aTfs`vOl9Tc~tEqC~4_r<&w#UM<c7U(nqGgAuz-)5CAQDB20z9pj3eKRFv1zz0@t^Hst0`03?(d5YL1t@Z&N;YcLW<Cyn8&NyvR=kCK<(dF2y)VZwQk#asgEj-q7jto;F)8UUhb{+7+gK4N;(KyJvu81bJsF73oh}qQgO6tdt<eo^@}awf!q<s9Q-C@kcm$~J~e7T+qr=@TJuJ!SY_d1=q}`}6!x#T+!~=Clf&}qrjNHcQJ8D*V{nO?2rq!Hs3zMKC)wvtc(LLXZ6!{5>BKnMg$1_G%BIurc*-$_rwj#M5bubzR76R+<`HFQBdncl7I%^_<n@hTqx^yR6-f6@0NRtzL*l>qra`Loz8l}ujvYBxPlSFm18K`fd>^kGT`PJ}#8S3jhkn^oF;0Y}O1UqHOFNj#f>U+D{Pcf-2Mil*=V-+aFaE&V$>`W$q8b|0GbzJ-we6p4KO{W&)V<^9IsoBhp@M@CfMLMyg<K-YZcs#}+2wcM{cXY4x*$O%`i@IWsahGVeYXx|oO~#pk~7kW3eobWDd+d0e^4QkF~4B)+dfl?Twy~x0So7fhXH?KsP!VGr!)ySS6x(<f$G#qpDwo`#rN<7MqLq<>wCwS?vY@gQvkTDZ>WwxsQ&^@6a)gGze+I!0xqG73DyQ&M>yW%BD24eU8H?7Am-}#_c%HY4DC<4G<%+q*}T2qx&oMPkUN<-%$CT3(wj~%c<daiB2#`KKQ4eR3M|XVBco!SyB!g@HM%Mf*5y4*oLMrK(v}WPt;MfPk8!Jvk?_{6aXSy%^qv!64f?F5DEfc-(q!Y^O6b;{NU!HjoHZ+hxR>0)TZ@S?nFlSTm^Yr73g9<Sw1a5@w3GsF2Oc<KfHQ!g9?(W0P6pCO;*Ypg`6l5(BBTYXPOg=+Y8WpzQJKz$>({xo6;fX}SkD2lOW+4aZZTc;C3?JB1=d5+X(ZdTkqlb#yibk@4GhWpP})QX{I*$+!*nfFza3|=`<`q{-FcLrc&orB;OP}3s9T=^tb~FL?cLl@bz;YSTXnc4{F>FU{92Rd7*~B7<rAM%c#ks-jXBDIrgqlxh;=O<O%NPbtUlpL8I;_Jx)6zD<u|*hHug#VPsxUf;h`^cLMaw`J=!}dO4GtfRt|HVmnaT--R=FKz@k%QyqPK?Y6;my;=7B$77}Z6@*{Cow+SwwoSXG#0aKsUZ_auL0opp89QFeO??rwZ$vUnQ(MdJQ`$rBM;XYMeU>778mUNHtE*l-;<Dt>HW%E5UoKFtmv9fJOP<bN<*HD&(iI^aYL@DuK!sL&+g#AN0nNb8r5@@mb^m|=#q~M7+=I=5F?BuFUn1~K)_+Y*p;#TDA083X>JTh7}$j(YG?c`}xb{t<cRVw5}2sgVzB0?vK<Xwv+&xL}6M9n-foy0Dq1N?}kk%N|a?7Ou(l^xN%^?d;1VzVQz!!!ct4Ur*~O!E>Kx~w>WMC}!Z5xdw*8rmu8eLmpXI8<zT#-%u_Z>1Q{4VM00`&d3p^nyb^fcZ<1dz!AAJv~63hjuERE>px^RRcRDU}7=}xDK-BKtDj@TqSFEvdVQ73|ou{*HY*x-ik*b7qLV7_z4pLBnc=($q1SBu6OOJ(>T37O@>GTj!jXY2~Ai=wzxN0HwHUI7MB2WS$~Te#@0Bo@=63OPB6>h-=q|!Rzm?c;sXlwA7Yo3`n4!cz98r8@plLK;?0@Ep|njY2)xXi6VI|<$BH2HZP{lh_&J?L+YnMFlmz5}z4cLak`5n>rE<i29m0-qj51F&S-EXMVJMV#?VjYNc{E`{$y<}tBW6|+meAvLpYwA;GqjFDPA*w7O;Lp(BzMJ-T`H~arDYJG38c0c`up*3>hf&qnKb+(9d=kPekQR*Em%Y1c}63)*1e0V1O*;V;9%*tqrGrGIS^VREm*)gNS_@oZKT8s@feT98a~7m550B$6u#bu%KekfPe1~yB7I9M*LJy&wTg0otoH<H=U;pC3ZE<Ue3~j{6Cd@`6xQFq?jTpPMuEi$_;iDe27U^ok@Ey3`g9kCSW1<Ls$x+L)pznnZLc5Z;86T!$?p2GYz2Odg%rceS}SyFQ*cNY?M^vC#DEed)|_YK+UU>3@Yx32`>0W<qluqL9j|#F>liF?!Z-7A{WOchu#8PHSFLc8S>8<rg{#2q&Q3hJ3G^epAQ{RqFCd3LfO}AB^6AO=)4<D0gLhIzZeW$LZ9KgmXiiy^togICty<%l`lf+E1_T<xPSEG5uW7I)qPSsf?t}pEGg&6&`Xjl(#t*C5k0x}=-C}Lf6bPKF2zqu>jSs6VnpeO5ZFw40HWbFMK!#5*UgO|}wj?*I(TQ(W-~m=s8Rc9kjCE~aB;K0O)25%{lOH9iPS%p&;IpolI_6QeSW~CZ4*b)ZFwCU4Cqui@Y|lN+uN}Z@YJ<8)&ijw!H64T#7xqZh=?<09W+T);Xm9)(+{gK4eoEwN`Ep8S?}^B4*&ST?Vk_!uJY^nGF#gcHFfd$vn{?}EH=7@tGHBD6Dt`+2bpbX2;1f`w?}3<zzS&>V=XkWfu|WzU88uCi?aj>LUX#=Nh7E=P0Q8d}viT!6QC;IzoXDdl^XW_?<gY(~!t@V2xuBS6xUDz(-zGZ#O(B4FUUwu^3#X6qKF*U=LB2!OYFb)?33VpO&AjdhEzm&e^9J5bIDLR?k&}+VAsHI>{9x&tl=%Rn;n~a}YCev?#^owd&02ZEU8|0y#xd@Zrys$Sgjh3<g5AX?N*6rN(nYTgQ(uHc(n15k=Q37Z;KC3cz?6y8Th~0@TqA`l7B*%AftlUpP=Foh2C%W^n14u|=fO$eE`-$XJ2D|DeIGA~YY3U&RF$hMIjZhx8aKGI(@vY`c+f@6av?)3JFaQocH9OdyZ)VO%LEg^@Wy*K<U=faGw%2wfP9D269Qe<>L58QN(+G{1nDyN*=-nqeA_pjQj6T_oS<1@pm5@1COsylImduckr$`pK#Y*H6`NK893^Q)AG(7!2U+ih{tCGgJyk`O?fh8z+$H0k22Kx%IL}Zk5>7KBnZ?bxlR1mAMn{989i`xUvI`+7($q4UG-`MDe1IoYefd1&skX8{fPL8B#;TdFT>wku&Q$aDR>_UDk0K+2qdWi3z|fKuvsb$zj8y56fS0ZMBY=cdzei)A&nxsS0_rBwM7#i&lKeopqU7YES%}HKlZ{&ASR_GQfW~_t^AsAmW2kJw6915f0Vlw4$q8U#84G$C2H(~$`msZqv}OD1uOZ=d$F-@#Df=2A)6{_26nHJ}jW3XeJ#)EILz)d^gy}B{RT$G(ibL-|D)P89H^cUPvFKq<J|EFSOJyi@vKPDVW196VUP%7<UK?qJ+8V7y&;)R&cc~!*hPhFjBvXwM_nM`EGf*)bOml}%C7w|bWWSj0wfb?$X?Z3F`$8VcHhw(gyMAJ&3&a}^Z1hcO9323kYOM<&Df{>YQY!q4HkN?b45)hrqVNWUf?g|VSXG+5*jehO<!P`KBTk<Q_`<!)H3IeNk9s~au4xGfD8sxV%18s&C{qtG_)^u<S4lRit-UGrEtf&#X}>9}Mf;^G^@iW-r;@>VJe;)Pvc{AP?GI}vN3X?E!)pUFhmQ6$MdBopy#lQOPA(w3%#hFOMi5zlJFD8~svD2(BSCyp@Q&cUO~(w*0(L&m&uc^zBAS<r`Uo7LA7#9h4&AJPB$Rr<J_Z$>?|-1*p!SV%wR@1tQ3pe(h7a}jMZYomHYJF<U;F`45sNqr%74Yd=F>zX;vUX`V#^sVL=#lQf6HGhrJE6}%VKIld%m-crZF6+jb7xCP}S@z2DGoErvTks5LfAhwWV+*N{6rzDzAo`#Qy!!`EZA2XRCJrHb@-SieX4~HATc=t!_b?!e@3~1YI3kuI6YYP``|WNHyj@ZH`e)MWmYeoIy8yo-M7m+pP1F*d$(h75wRa4Q`g-<1y1Y;^b&eZa`KA0%O&N1j-E-#Rf^buy0doZzOigRZyKbS-_Z;^ShMwLXft$$Hj;SfJcW8zFpF?-I-*-E!0(>WoBivs2yv&)VM6z=)5yL?0g9WXZc(`!MG{ne-gc^%7R~XYpWS&yhlPZmWO1e0C~0+Tye+{p!i51h$0vdf_w+Szs4T?7RY?fxtS(E3`QQPtulGl#D)0Xf@stdYPUAbF3RPo@j*ybD*i*k6K}>^op|&EXcq=NizG5T<tgevslqRc^4YjHT(Q=nEtswV;>vSd$*+s1Rz30>0NO%6210oV(yNL6y6^heXvw78fJ{VmV6gLZ(JJc=gA!*96>e2Bke){y9r+^CFKKnfsoU6a2j}v0t2!~(_`AAGrHl)cj&&<8h}!{!z?$4C1)m7QVpv~DbmhU^rg0QJ77@Z7d_VM}WuMIXA-5r%T#B(5neKE!2IabDN-d>H`&j(5LUV9{CrkMnl@6ZJ*kuJp{}8IfJ09-7x578znCW{stLN51oq9*hB@KZK?&<VuZqncZ5ssO5J@=j(NO^ZJ4sAt)<jD7z%1gh~1(n~SJUjDB;kP_TU}i%7be)0bipr|{aSy_H&*xUpJ)&2xG4Ce*86aPxaH@Kavs;4%Q}$CQeNtwkbCcf2(dk7HL_Iy3mgL}g$+>Y#VtIR&aM}Qm+lV4b;jv}Z3k~q<o=%O&Zov0L5=<%xnhTM*O5eNGRgdyVyR0qYz-o|8L;v#@HHhzp1g5R*(|e{(qnAf})|KAMRRh#X6@1=RrfL`<{=&&JnTmPI&4nSVFvlPuUDePU6i^0Nl;{NvtrtKu)TP8tfbwyKk{X)YEgS7UqZVabwqbYmubjzzF2Han<co|DtLntH*a>SAWN8U-_f(_Uo?e0tn<_T)i)NF1kpi75vt#r=7ce7#qA2_@5`*LyXi=x)^E3xqMvU34NnoY2ugBzOv(z<Ah0fJ)n~OYMWWX)EE;NMh{GnyiSZZ$uQ(`T|$xB3p#1I?)D_N|7BIulZz$zkUR*-R6Y|9r3T?=&6j2@XJP4giyVJY`}V<tV<_rG#CJ;nfR8qF9;=^k-8=5ZsyAlOujYT8}fm7T_QQ5FQUH_%cIlwuWp<8C9BH#f3#ZM;x@nsH_F3+yp2qQcV%Tn!k0co4RW#);-BugZhF4U*TNl|0_tQo?xY=RS$Q{nt~N;Fx;PGHLFqCR*_8TM#?)7B}gOtIOZohEXbBBhwA&G^=Sk32lh;k#;1yyD9<-=LYI~di&O_FYtt#USX~%)QvF))1Dd03h3de-=kcqc0MU$aNmm(%<CpO8iW6hY_vlzb~0k1WN?Rciwt4Zt#hwd4r$4weSFc+?1Ds^Q}IQO>Djm>EX+)E$G%T+n098bun=Pt^uhPzrHH2$tN;S!umHNOU=tXCsU$hrNhv-b&^pL)!QK@Sk%%n@W=aDz0W1M40f7Sh;3Di$D#BdZS1u;S30cVW(D~(I<2(c8T%cU+tFywk9*U$v4QCL)iBJh6A60H1%7V2RODNTL5faX8DB&7WG&|S6CUV6e{PH36Dp^@K?h>x{2tyggDPb+9e~3!W&CI9V3O1{56aUx`^DI%oa8w~-v^MBKt1#uOd;GT0#X>HW<Y6>HSHQ`(E-}x@BJ2(o(?C`NumBJ+z%?o$6hIT`0n{W6mL*hpJ#;?kQ)tuIV>`y?0^;^huw(BO4R0>@R>{L;WVA=4A@M2nbCD5+zFnB{9Tz+FGaPu}527FmB7_kw`C^aRxI*`y=KfS{H`h+FgZLu7c{CgtCHN5B{6H-@RMtmW7V&+?n_L2k&^8o2!&%`MgA5;Gib;E!MwlVypme573Bhe10inSuMg8oDcQ>0V$24Mst!IkLbZyZZp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xoE*82$hU5(k8t7OiMU=l+tOGpX^{OR48J1L_)aN$lnN@bVA5thtn?l%=u=HJ2=d?;53nk(0E6}*wEA?ZSF5jOnf6Mb4IRL!y8UFyUqGxwhdO7S)q;+mQ|LsRY8!(=&>+os7I7F5>XD(*!UvInh~0I3PEug7RHHPzxZn(8_hM6P@E(LEg_U%K~NGXhWQ^97S3EGc2IEJ#~lQ6rcR;;Mrm7Qz0ZIGo_B;Y2VS8v8_ollwZAP5Hz-pdPG~M8h6TGQ8zN!)4hSu>_4=ndDhtizWrd><#^UZS-f&<DN16|WJQnu&;kOWv7>5jLZH0&*MEbEUPMii#5|yFykERbDi#b$=<MF`pE8*Fb2caILtk2|d*tk*%ff1pFvm^T-A`G_>97;U|tq(m;a9~XgVW)D4OTHs0v-@1>j3V(LNX6X8M1rMK&V&#Z+8`0f1euYTG^re$D8}{}F(JZe@tPNDk`Q8HO~}XzVdaIgQ0M3wUWQx2_edWXA^s9nThmzZ)6hZP3@ta5K~CW}A#Og+Vvb?Li-+n#geF7MD-^+H9g2vCdwn>{>Jmz8!jz+s7L?&boC;Iej=`V?%U{GxSEO;%)1W+P^tTB!3pdD(phy#e%!T8-97Ry(y!ba3W-FI47abQ@Uc^NrdQ!{~5e?Hk>ZQG@JOu^Y!7WDeCFnO7(&Zz)F!29mirkxs1QOFYx~s9Z2VyqT;}0_;lx@MQ5sL7z2N@kB+=NU-R&EW7@w9GC)>?xxRAz73MB{+`aLE~>q%9Lc#KnZru2~H+p4li&!<u(k3WkZ$0!K%LMc_RNck%WhOz1aA<wR^ezTyJO=R)%oN%$?_2t?%y<#`TzxtIpz;oXD@|HGNsY!jME8^y@=X5I9JVHfyaBpUM(!<UFc4G(-!(Li$c;jOuHLsZO;%rrD41cN5u%pGGj5uy!p_WAzv?MNg-n2Ec27=a<eT9AGIsXt*S9SWud#VMoImbcqxJ1hic;Y;|O=@1K1&m4CVP5sA@1);5xu--u`>;#7oABA|Zq4!PMguRUDb7m^xilw=enEmY|4$g%^mLr$#{{)FOsI+VjE^jl22{2F~h~jCY%5qgYG{cS3$O~oDh!hMC0wW~}K?DFW1V8`=hzJY>1OcwL=i|3^!fb-e9|F-+oRyM|!MI9!-BacAlem0UN{JJ4YOyGDYkcX(C)j(yRWf3huHX}eoSwNHS`xTr<rF*|BppH$WpdR4)Nn<~8E1eF3<j0u)J*GWkUeJKh(p5yEn9RZnX+oSfLP6t)_crrROILKyJwppQH9E#aBt`<@5`bw!$p7F8eckiqG?Tmb?2W`KA!^?=y~ovUMkyie#6no8z-SFX8c%85o?L;wge=Eu?3xfW}d>?+C_-HSvpNV9b_?2k|*bHUJ<$Y9Aq@25OFi&i#Dc+&}n#zgzz9o)YRqE&G8~h=7C@zMXWm(KzXb^g-1uFo$q7eSV!IScX}*82Y?ZB5mh7f)lBC>JR|`5k5XxCCtD_x$UApbbnE8n;y=-yv4NkvS|J>ks2S^zO_;97OJu8_${ec8Z?kYseyW;YYO_2<qsrUW?ZA{wW6cg<5;}NP3oAA^t^f-dXH>2t*Ep6sI-HGSoWoiYO!31y%~(jh%dqWoH={Kql=9&DibkMtH$fiW$*ENU7MWnGc4EwA7-ov{UTT+i!@=?qVEG=HpE)^NjbSv*9GI)-SqKKK-3;l$JW|5Y`$%(cn3qzst?b<Sc7kFb&e6dy_IgCbYhWZj)8p{k1lY3Y-gUO7w|@!FSz%5M9z4CkOOe8L1uQkMvhr$1^P!E*{Y-T&U^|^wouI>ayT2WT^*Nrcj~}PzgGib~^DEbvFIORensbsaos=Hr>6kuUC^gu%>En55a%R7}weyOGSXNmcuGMaqo4g&=GbPQV{c)JyWWk4G#4aauIVnK7%mJ?W5|9kKC^&(xH6WOyBn*ouyyY+B1~;YNOD|b`fAlF!TMyGQIMF4vlpM`XUFn8GBq=-D6kvp&D&?pif82Jd(EYS5M@w5>gOefQbFb4ykN27!OCZ?lA)4(E;@rU0azIH9shu9ogai=GnuTCSggSYpEWYV^ffV4#D9BM0NGq|t^qdrLZT9qgEZq%cyXs`WVsc4GY9;@+s0V3L2_ytNF2*kGa4<|Acgt&Vke-d)Cf!UU!s^0K3ux0}Eh7qcxs_TdDhVSgXkv#0A|xoo8mHo81yIJa8j7Z%@BTZW%|R!B0b_L{XRJMcMWqQlPR1O};;eVbqGELpB?gqfQ=~sB{c7^JS>O#^0g&+EM>*!RlK{bGXA$JLHUCN1jjSko8AK2(@(o%4Ry$=HIxCb5n7XR8ag1wH_%Gyd2o^$~jXrf>1$GhqakI{*8N9GFCbz?$FRwE{n(kflgpdx1UbZ=4SoBojcE}!Fo!oMwlHHj+n`o85<p)b`oRU@n#`}jg&keW)yR<@eMg&p3`*^ZcI%lAl+NQAq2=c2CT<dJE5rEv7P{vy<pF5Xx>Gl415GzTjg!;^Mf%ce{arB8zp>g%4{S86mUt30;PU|-c*RQ5`HTt#vdFI=B&(rTm@rWM@v|Y!kTZ@rXmy^igse8JbT;Wr~oNjd?X}pvEWdk_%FrS4=d3F*%urFe9LAD%oWAR~aeZiE`{+)9f@MShU4Y<Cnd<RMVSaM|e@b1${EZd_Egg{#X27nQWgj8Lcf`no8x9onHX}GTNm21fWIKpn@3?8{t<C{r8e8EugW|!2yO)lagK;+|UC-sN2Ysx>Fs-k~t>-n#7OH0m%3Ye~*D%?&n=8Ly;ySW<AKD5pL3gkB-w>DwCH$=H@A0LHKUCRAaE8;dp1Pif0g1GnJkhPHk+^<47COETy<Ig)zg;AmHZ@LJ)yf_E~4xV~bq1XvEmT_h{nml7DxfHlQh1hBT4|?;WKE#wnTkUyuQ$|v8O_5dq)&mN8jO&ojy-i^2S)eTLVX&U9(kzRa6N{IWl44W9Q){-A$UBw}iT5S6`=(T>e;1{?EvNrs1sh_>qcpPS&|n1cDKDlD(yqLpgcQ0mOU)TVzHePIoKN(f%D<z7vXr)z@+LgaXU;minYTe4#y&5(>5Dp;0NeTq11EO`q?I)W)zs+~WOZ>S;Furrx3kxc{uiLk|6O8@vmT4tPb(@B9e(7aJ02{wmGEa$4P98o4oN^7!^7Wa;jD7ltdmNWsW+fdG!lMo__BrWQC_v~cK-gFhwCv3qThOWtk7WNlg=~im)gvK0X{WMKhxTx2N@}1bZ>2hBJAi@{cR4Z__y1tm<sy+0T4&>s6HlD;iC$YVHJr<Q35I2zO(=h<czzk0b+sl=Ut(hab9bs_sWj*H4t`WAA?n2*5`S}Xu7U9P~fQkRIq>HjMAMkjGt3Yw-%Aial!1{iW47UU@-Xa0_#%KrozYPj&)NI{h-bNW>ZDZ_;r;CeMprY&)^HJ{)c-X>3fbZC5y5$lU-`?PqY!={#jkzl}njS6dCKON#I`@w(zYs{=WC3cMfKosg|PWUv<Cp@U!=%Fkr|5?N=}fIaNg1Br(&UL?{`!Coo_bAXk-1x(BXnzp?`Aehbgufo4bAtus*BLy+F3#J^Q2nP!PbYHdLOZ-;O-NyZdV_P09P87AONP&CG^!}@*aiKn*`!n`Ip)N12T2gB0@yxh;LT@<6>XXJv%xA+vB|GB*Ccv}F!D~=Za4QzbnrGCuU{0-qRWG#6xa7Y))B?kdWL#7rw)>%J+2wD)zkdj^*vbe6?k?*hKWV|g)of%hXs<iGL?L>F<x=!2f#2DZSFx&fhUx+Fc*OlA9ELO3B`6E3bG77DxP}(P$F$b3zo$qU$8325><~G<9dc!~s?YkKuU+w^Z;XteK4seZc={E<`s(~zyU5kX&ffq`|`iU#+lL#)lT3rKt>TauzA)qrHxA2h_#eu=enrQ<3iBF21(H}gcPyXPufGy=@mh?PL?rVtw%k1?xVRm8mJc!xG60^5qs7l0!T{PgcE8<;=@p}C_b*>J^KQCCMc7PgzRIC^r1U1n2d<WZjl_Bxq^b=}No2G$OeTkqTw@wM-(*-Pfn(gSM!4Uqd#S(}8zZ(3P|2BA8F2WjJs0s7GPMfnUAfBS-vr~6Q!!w|}P5L%Cev-7nn3moJWjBE_y#y4OGx<X05Pp~VQ!~0Me0S|Bz+X5yE9^$bFt!%zpg^_ED(gt~1s1I<m`ycl!vxgh!E6Uy_)4eEJ1tG$lHk0zXyQ{Y6ZZfgQ6ciOOwqkl8)<pS4*!59*+LxPJ1_laC&?{oiE~SHJUIVNK2+3T4WZJ~6+NDrtxUHF9$h1+*Tt9%jr&DRM5?yN8;iGvL|CUkM*%)X@3H>Y6N^D-td5jos~Sbgaa%~16CK|(9ObQ!x<KNI-$pslW!gJS>gIFr#{Dp(Zx5GO0eBZZ@Fb<Fl-4btsMNh!O`r0}A(w<zWm(vhF}X_IQHRZ$vUDnQ4%0@KzHBW1_}~fNezpn$yd6HtnJmrj1sD`Y@W|fpBwI&v;#tq>y>a?xF{Ll7n1}_*&_yN$9J4HdY-9sC9Z!=T?O0i2x^^v_{(7m)R4sgsS=z&$OVq<+t_XbTD{Muid{5PxjO>A(b0%`y$no;=mKRQDD741PfC$M4H#de^h%>{{9tSC6CXk^+ZoK*hg^TCG=W3k(L{?Q0o-MN%jh0<zq`t?A2XqV^&7191@^pmS5ubN^Sd2Us$1D~uOEcGNx<)@*3dKQ|-K%CEGu|~KCOX0pzF;0qK2<Z<|8UFU;pFtlG5;SMbGp0sFS19#yl8bmk<lN<HJHhO1(OAMowjbUist;RA~qt=S?DXzvOf91N8V#G<YWY5<rj6pDxPg}CR1i+aj%C-Jb+<j%-n=+caI;~1~ltB+yr+<K})7*ayH<jre}A>iEOd|TW?Lrvd8^O$(wOT{&UjF1~c_|(nPI&utb7pGgRtnCT1x@Q?q(GrJDfAY|<j9sXf?e0FHU1_QBk_9v>D!fn4?n8OXcSM?!tAPf1L7{F5O;P3oZZ2vQ`vo_5PFqZqO&96qkzY31MRtjT(Ud)U^24PBZLJVa#d8>u~6RO9V}Y3wJU%VFVHRuSvS%B4ANU%ai0zY*p&crr_~Q@Pao)8tqYf^IqGv*|mLC+3GuZay6G18`(PdS)4TMct|k<=YzArgBvgS_EBM{P!b@i3aR);No_n1#*-H?KnPX^P*_>!(VmZU9Zx_X37$%m7JVf&XSsJscV@jj_8|EPyAjckCLnyS-nNY`2$iU*o)K{jWl?Y*WrAl>wM`4|B{o<Rm3G+!o`Yn68f^$<~;!UCYJv1I`Kp<&Ez9CP13aO6qk@-i<3gJTP!Ww`Zy^tsyE&0%GhN&4l~VtiFn^Z=hy0fP7VOA-PoYeoaBj$@YNVfF}Qqduat|P;XDbrX0fJs=w)+M^q*aMLQ*SFR=WI<p3u?GC$RiOk~9txfmWUq4RUWwtKz-0_(g{k<P{2IX3%&zrESdg%`=CAIQy1P!OdvY945A2L!7BuD`uM;HUhUu^0Vy#wcHnArT9!QtT;<T1)^nb>1NdKy)4iYDBd@!bmc7?DPrECDN;A>$_%(51zjf{;H`^hc87?IIb&zn*bID~&D|%PDN7Qz=VUrXxy$*K|NJ>)Y~PH90~g#$|N7w6muT6I65Z@2X87bf1FZ#U3OAh2fWw8{D$(ttT84Ma0|qmA)->M&+Jf;+NGn-`|Aso8L+wVD$PE!XO?up-T^d=@_ONnDTiXyeS2PevrI8?w`R_WgSkq2aeZo7Hswmf1{){J4;i6=r^)^X67;Nc3<mp>df(U@7OJT>TE_LWbmzQqEZ5JO`qY@)ml*c3wr4f@Rqg_?{17*4(bVQ^zzl#(}pVR04ZMv6u_q&(L`nn;tb9+z!ydOZG#M<6jJW^{u-OW*xk?+J3_2~#=rEj&r_v=(Fp=04Qojv^K3wf^HU>dYYaK`<abY}BUWatcIAuG*?1rLBEj>={(&+=M)Hz!}>)?s_}w-S6YBjlQ0q<`Xg-a9ynZ%<XeT;+E|7i{d1y$@`4R}Xwfmc(B91Df`ivh@>&){&GgMMiUS%(hTncMWf^mUthsIy*B0VMV}9_W(i2GQeb|b`DDx`q>+Rs}t6}JGS~6b+-g6FeC#3HqA}fRNf{PNB8Ov+qMmGyYw3Xs+T8~0(g;Ro(<0mzasK97`xi4mtTbr1A@(qk|A8KvBT3C3udb#tXC83y7z3062xqXN>_5=lLHXOzuji2yo0?@m4eAuYNZU43;f?o{uIyww0?A32JYRocOI&0On>f#q%9V($<~58F_?KMaPGYb#LD)56si*<$m+CejTtq!ck;v{hyV8~%*@9y99z=F(34It5`r~t5a3J_@@T);Gww2EqN`*w9~iI}ae;cxlI1&F626ch`TBF2NI?E!M_D#c!v4I=E-iKvK*EN2bPhibgQc}t14fmp;K7Hl{Sj(o4lEX~QR(qb)bd6<^`kWHpSughQvBT9zAuMJEjyR8(39(t31uan5uL|BVEPAd+F%HO4SYhD{mv%uxFRuslBZ9ketI2Cp1y124ax)iUTUa6itz-8|5*GK1K9-YZ_r>hh|yv<Or&zO26a}`oX;IU)bFO(d1%Hjple^kv>_xnB3>m4S@QTk@%F$&6v3_I$q_%8p%`uJkF)gAxr?l5C7xrs7$nhqzl54g{E91D)Ls2ytH6W1SCxa@Z=K|N7f(J`QGZ@F=<|^V?bB(}9H))=KekN5pdd_n1L`?VH#ZPxjM@Mc0RR9^=-&)BH<vF4#<QU-{fDa@M&4Wx@2&;@zl(w0-8-d>j7<^|GX^aL000ma2%!Tu133ek4y*OD!TGqTYCQrJI1KhG7D*qS0%KH+<xmzC6`{?bFc}r5ZpKQyks4hj3)j^|t0G*6izEmV2nm(ldPyLFJ5YClr9xdc5`us3^&)v}=)GtHfhSZRD3;=C5e^EVcx^2Sf%qUfixM>O=o)4D*K&S;%MH0~*V2)ZdQ}CjO>}1>Lcv7DVz}wL9n~Mr#jPyfE@FbPRwUv1XnQlA?#(Po*Q8&HBoUg31Map_ZGqD@f7JQy<j69Ct5>E{cDvhgMQ|I@vxUb478^vCoEBk&?o*#A=8aPokpZpqh!QGNrPO7nZE<ded`I~^INO5~HV7XdWnc_fr9A3IJ(j*ki2d>L5!;t9zOGAp?dP^%(RFntQ4m2VKSDIaBh_-TGEBG-VME-zpED8>Q?U(fr$V?cr|F3jf%Cab={zr=H|_ZJr87&IBlJk8WXRM21e2YJXzzIfyL<A3yr3<d%-F<7pYHl+ORx6+OWwG!CFz~~j{F9g&5i@UkM(Ah)AwC!-M!4Bh64-}?xTQ@Dv|7REI0^MZ2PdNs8}YWZpAi>ib&#qmylr9!lJ4b)xtT@d%1Ezb-)3P;v67x0B-|jNK}k^pieI(d>CY@WN09&2NM!<0RgcXn=WU;P#YD?h0>^4EQm^75$0lnJiAfx30aK_QY}}T1r3LA7GkSAu+j#kF_=6T1I8focs!oUpss>vYF}lTc`%#@^l_I81cZXd+5kxN(THd+tyw^t3h1*H5a{y}(MYvpVF9YB_-yTfw)5GJh$f-ZLNFB*c^Vc1fi6_DG<#ha8{n!S3yX@1x`3%X+CplgFxM5e-PrxCRWXB=(DpK*a2d!<NSv$7iWVj!Sf$|LSPTq0WvrJ>txzZ!Mf2cKXc90*NfycCAc0B(wMw4KdZNZYKxzcQL`0J;7=TI3>Q+=V7p`7!JL@6N7x;rrsr1*9EwP^?g;Pe_Z>iAt7*c)_&KVz!F}?@sbQopDGUt=;z1h#bA6G2U`I{%Vl>N<>iG%^$5ruX$5p6<+I%l9}1p^fwFIZ3<siH<852OYbRYHxxl}g|;9TE<405|MmDMFfyDI@fF@AQQqC=y7KP6=gCrte7y0UR7i@ZcbVV#3$g8>tQ+A}B(bX-(-D_WsLWX0s+@VnR+|_I?7u_Y7YSC>)J~Nd$z02TBHljQw?HfNvkrE1@<U=9x}K2-5$_ks-6ku^syaK&IvgGD!uETsb=+A6JCz{`u>74ffg1Jm*zW)<lv2)yw($*?Ak~!J8}0Zujik9VIyvk9I9tPBd<gQd0MauMs1Cc4uz-_+ec5+#0!0#@O4ioxV5Z_u4-;kBupnkaC36<ujD+9iPJ&-6gD;#`#S}Abj}va`L2-db6|S7<qfy;puzr)>Rr46({93HW2?e=@q}fNng~mv1$?3Wfu?ynf8y6y@jeBnOxf27B!|c*v=YjlTb{_Fm`13*dp}?hlz6%?|zOx`^DJMC4Fz$AiKNDDV?!7vitnWKI#99@o}5dDSWRD8imxSM~p1pZJazC`dleLaQ-HEPqOd*p>vJW@$BXk&N&y-_x3Gy=^~5zi5;h=?OMavGe-Enza@kVFi=6`^KuBC<#bzjV;RT0>Be)ttOJdSqSGVO{v9TeHviM-@f%O*{B-(l9iZ(fKmvk)$84`1aZ=~j{%@gUSv`?{m;qXT-}QYmK<|~mRq-dqn!~v88MO341<lkbbj!@$;`BE4dbbH(#i9^|x}n_&sX%xOpoOrtHc9*FFlUUpgi8I`PEBYW`qtGbRBQWiE#x)ou(pb9J{)_wmLl?F%KIswhWnc|nm-Th*0726-DZTdC6(>?Y2;?gq@i&){rRN7vrpO=+o+TiItbH+G;wf;3B?<}XTt;nz8NWGNRgCB$uy{-F*SR2oyicq?Yq6n*#DH})9KP7&iFGf-Jt(0U3z41r!<{YZftDWP*RhQ-7VsLae)#(_Q~9hzIN5VHuZ{N>c#9AU8lZFhInvr;K<HY()kp3kNv>(+2PU4a(pnKm0FW{SO@Aq*CIQn+O3A~7@>Q3RF8~|<=6vkqxP27$ZB%gKe`pkwET~B{3>P?2sBybiY!t`M<}6gXTPexUfEK9PVe|*WZPvuJh<2hu#7@M{qQKDP#|4kTDIpcnM9b%qBj+0qfJwgi*RgVLr~m(T&PTKdQ5qgsnR)2$KBge#5>#hd?y=>yc9~Ol$omBRR+mKR9Qv@!rj6~1R<=w$CUvDq=JA<AoW9`J;3mEqWZ6L8rHF@bqF4R-?h7L@0z_M+9v5>%W>Ht@?axCgrJ)Tn@od^4;qJ^@NZ=LqObR4W|3#PB+(1)NQ>IC1_lB2`or$cFH_B0&GgGAh$j+p4~!KRG@ANZNFTe5u#VMP#*CWHTS2bmM?-cQr^E)R|K^^k*b^n0olYO=%<>Jq0g*P)K2&>;1{LCwbr|2ZGRl>iV3G+|HC%zJz-FrAFcL6o6zbH80}~AlBtDkI2Zc9doU1sutb>_w{Z-R7weJ;GRiir10J^TuekRI)U9eqa-WW&f^h!l{mGVgIkseQLF<R_fPgFJM@kC6u85yW!VBpC@6Fu=f5ntDcecg568$pEiLitiMod;9ax~X-;{%x7tXl@6mXUFkVMT>GmH&Jbxj7=GesqI9)>x))_t~Z&XS&XWzZq5a(jT5pf)kvxvQKRNIkBS4*AbZt-n%ckm>FB7}OUWqdYi7D!tw1%5s5uOVp;?e2F>NGT^QoGoW!44#_vYD;skZ$rzTIh4S8RgN*?U`<+5k9>!*yc-*M-dkN$;bW<3icpk#*j@Vwns_L(7ic-_cbYDnn5i2-V8i&4vTg!GY0K8y&S!A=Sp&Cbf09T8-d1{r&VER@@xB`88)6d%{Qkqb_6IIo;o%eBM2ur<9ZaTsful=a$~Gb!@nlI^~QA`6FW+jsB)*CT{W94rMoRGe5*gDV!YL-HfhUc8`?jgfPnQrjcQMO+C(b_%hCp9Un$2A$80i(0a^mFgiuP{qLX9<NuU%%8t$yN`F1ur}K=k!Pm2O7B+18QIeAWliOUf<BI26Gh#0A;p8Zv%8qr)=Z^-{Nuy5+qipym>A&WO@pX%DLjI@GoYb}0KHRw_b;=aGn=TZMZeqy|+l5h(g3>D-j)kfH?QPi-0>U9e`7hG;$PVA1NBAP>EqYai%K09Z{2X;*E>`OaJ5rxA#^}^}(r^0jv89xfJ#wT?ogK#M)TyNH-Be?8$UGUo_L07PraxhKd&lm5>Vkex9v&V)P8p+o{ml;>zJi8P{%?x@n)z8FZrtCN4Chw{k$P7!bc`S)<#MX#LgRz{+CgsV&{ZC-wXNcdvS&rjX|Yz5k<kItp~0veTQOkNgVSi8X**L>7;DASX7SNYH13|{oT%#YE=9eastSV9OjJ)5wOno03RvyRjZMt57Kw8ejp|vaA+?FM$MZ2*^})ret7#UF<xMZDo@RL*r%^R5jT<w&+No716XKObQD`~Qdy=P07T)IZFvEw{+1TJ<I@sfd3udkQtmVrk>L8#az=bc*s(jgZ*~->FOA0Y#Fw4x@`YNwdS$YXV(yI|%2Gf`x#%V+vEEGvLw2}}db2-4Q3KCitsu|T%I~SD&U_}vXgAE~5o{(EVn^?R)t2zdvaZLh%U9}p)S+!a!?g57b8@_ba>t~L?*HOoQhTTnq9Z%_;yU;#MxdHK5f0Ad%2fN0eQhGMJ3$dgC8pY8da2cA2Q$HRuqUcF4YBWL_n$V+s|Gdr9Jx)3u_Vntm)<XOue|Oy75jSUpk41;*c8C7Y6AVO6BI!sRiNoPU2$IG3-+MHAlq`f#IC*fNbc5t+zx?@<hq#paBm{(wq(PpL%sHb=82EGT!HH8EBNNf#am5LxSQ;5=G0m!6WUktrMB{jba99)~E(1e>@qof}RR%U})6s-<GCq@xjOKD7=yXCeHqbaF1u~>GK#D(q!-Eq_e+MWTcE}w*oY5zf31uJrA)PZiOovGuFrrRI!kLO%rV}m3CNLFQ)oPf_0tBQMx{NIAU@mL1G#bqU1VTVUSjDl}wy#Mf$u7oTIB1uJh08W8Vh0@_4>V1pfYg}Ujod{71FIO%sVI`VL4Hsl6GgSuREyKGFl1=|4Wp#&?x;rNU(9w3&D){<Cv(yVx>*hS=7xeVVoj_7`YJw3mu{G<tr>%50V%p*BbBd_#+oThW%Z&0xeIGC&5@|uD#mEFSe4}hf*`3Y(6sHJ6IH%YVYL>)a{26G6;oVjHUu=<juMF%d+F&Pe&xB^Cl7_DJWVnVkL8;ZnWV2}(KPj`))}_`1vQs0x(HX!B9p&QpMUDC>EmQ^RIZ<-I}4*4Yh1Ot(Voc@9WxfANaex7YUP3+3pgtWV=vmaeGRHs;TnK!2uMi1T&#v%6^7ze7mIiNi+a!dDNi?j1y>BB?29lOs;8=2Ac~@%2!kv@5q~N^kwx)mpT&JtE-o%uznl)TYj-iuUI;0CDd$7D0O>T@q=U}|r=qCDb}GV}0RR91<1hdm9uo;f0(n3lhjBjnRKm*92@Yh$I5irT;!y~LutCNEA_Fo&5C{?k03B*lSb+)p-Q%ev-E?8&t3ROl@5VQ}laa+>e7tbxNQl{4xjD}4;mJ=GL~hJ>Hc7XBFm!B<az(rXqeRB^dDczUn^ni^Z_NS5oHHnHT=ndWJnFv3yio4E+!vDn0KVLR(sr<lv|MeIfC-9WBf(bQ6yrtr<k1<t{aCn7g%=@3hf>|AfI7txm@C$Rw@*!4?#@^6t-j7GN}`AX1M-cYZ6~5D0hH~RraLX6cN^3y&4AsdbSHvv%aFNfy_m*w5iG$UhcOCe|Bd1Msm}>bnbEO>ox&HRX1s7LN*9O$Gz9pq{<>OlM)7)Pn8=vEU+Mh_Z1{F0l~Bj_A;=fj+atY{4Z5bcR?x)tuJ9wnTTvE#peN7$iAK>F(8pE78KRQr_08i&I+xcjv8BClk=<~a6x{@y9noV-Mm#YVupR+!EjEM4W^ua4OOuNF6t0pxCUw@#t~jViz+p|lmZ}6fE5e#WxOC#UE~mHy7=^mA0J@u_J=bx_#9_=Xd9*V@Es|(dsbB+$3N~D|G45oe7-{zMALo&4bWzW?;P`_FV$=}^Li&fr<y`%`#Xth0y^{ximn0S_#?*%ptVVZN;_Hs8%9>n2w8Vn{BMTr@X70EajOInA01*%0!Znv(3B_RZ0yY~zC)Xbp(tl`c@*)ecC(!@{lfDd;eZ*s`>DperRuJ+Jhq9;QZDNV+F0PnTCKJWySByfgpDEkk)J?xi^H0ta0@;En&~H8J&LtzM<^LFUeVPdd%QvounM$+gnGpd0gkaT$*LL_==Sst&x5X*jl4BQTx6s%12?XA7{FVyj+#q_fd;zpDg^^hd;9{!eaT7xM+*_{ry{>sM{F9lZgy82E$4DS>H;JnPm4c9>VXf$(zZ!<qTwI`OAZ1psENf8H9d45>tC2#fN3QvS;UIE1fDH<8LbfT>{1?KWV+*8>2=vakq}g2Zk3w>w{e2*nL}vUNyNh;Pc9a|;n-48$IvWn&c!%dw=1OZSu^^mG5^2dt2lX@tK59amH~;v|UBGTbw)*?+fCEiF;VM1OF|I?C71(1I;F;H{jW?S%_*luzt);aM*e*yg+R?a~7gfIHy+ENzG-IOE94J>d6rpE}q7YX$L+*f}WvI*S?xq5$X8FEp=qiFrbSvto`JnT39BZ^r*k<32)+?Bj++8NbBb~P^frk$L4ytXE$;cCOmSEoba`}=<jGBW2TGZv8;FFaSY0XsSe{fhN9gcP_8dy#wfSG$?CDvRN{h0`2-Vt*QRDmfd`%bcPCsYciN(fesV62=YDhlZea77P~I7^_ASWA8*TAy}NV~f~ocmuq;V{U7>7Z7Tj60wR^ZC;FGF>}AZc%H;XBRqj(h2jfKvFBa=m0G$8eT)>gPTvtwz~zzK5C1}eLCnQipRzudUXzOcZJNbXs@;7q=%}^CSK2DI3Y)e0w|bjx1fi!_p}{%<`SQ_Jgs+%ATQN92-nqVZyOnL|Y7a?L+k*iMX&UUMc)TUsAsxgQ8JA9JNw2=!h}X0$S^TYmrO;H8!zSfBMDKlXdnD;7VES{ucKnUthPe?5rei(>>;rjERgT;Po#x~|n$MqNMc-3ndG6AED#}Mv0Gdq;fmK)8oZo9?j3G?qzqMp3b83`L(n;_*Ma6q=pn){z+zyHX_`N`q^*Pybt`O)6gwIyw7#X6320|LjUoNjrx*y@q<>2_02}kIT)e;;PXgv_o1taFuP2GTXseErbZMRqkd+xhRy#iEj=fg!@Q~ArqH4jj6!kiNUb3@zlD7X-_by)6hgOF|dX|xfKY{i0H%gd2tWBT4ehr@TGg6hy%!UA}cR_Ye{SiDB)D26&R^FK|QU{!$XhLBHo59~OWI~2LqAdEOf>R8Y4G!bgrx@z-`SNvV~vD7qrOp)7K7CM`nIFsGg8<f4{cw|k|-8JC>$yVFki`DPpkhw4Ie&vumRPMSw`?F0}z>=sKu>o2SI7YHr=>YN!`c>YXRCD)H67l{Emx{(HF$mfrUeeKtD^Y3#Ij#ReI*2JKqA<%XQIqF6pLUEDHku_W4<lT7hTA+^Uq0uh&+Sj*5)|sBdG`lPU?VXG3tkUgZPM){nxJ2;RhnhGn6tMIJ}!Eo-yz%=0^#ouG8*GHT&q%n?ZuOBz$N670J%6KLxLJbFp%)}uT0TMK6(LO=44kpGF<qTOB3to8-(E0&j-a^&E0Mhj|rkKn}uCqE0jiQJ1?y<9>5`Und}ILn>OCWdMwmBhO(x>uhPR6E*s&nO6*lpt3}h?BabT?B=i{|v=gA&=DVmybIjV<5`k)KewS9|KV2B6454GVws<qoX!S0@?93OXCA4K=6@rrOm4TFcE=|5-BOOlYY_ny@vu!ui8pZ1Ka4pZ&7xqhBSkK)s2W!d}2(xvw1)5SRFLEa#T!##%3BR7G9z|rID=Ajy-)be{`u=BftGSh9661L}fmAS5rmL7>SJ-&3-RuEBr6aQ}a5c$$53i3~z+pEqA~d?S5xr2i;?f=>F+WQ!^qCI}GVDg#U}5XV;!J*#dpx<6Jx$ls!@+)O+v-`Rlkd)x5*E)Y$lHchr$OR-&pb0$*lI7mx^0EwRm`hmt4avi)XV4{SFWQ9DxZ%10Qas+9WVX(6*=xotywohLI>8O0E>`-GFWe=IZx$o%4ks6sFW_MXG`s7obK&5IQFgUc8w7&zh7cYPOQZ8WCA76`lZl1?W?x>tK`*dPgEX`%7?8PdGW0mV4Vs=b-0INS&-P{x`Pf75kcLt8(vu2EM5~rQ@*QMO+u3VB9SD?SIt}-+8zU{pW@+cb=P92!@|8qL4=EoXGuBcG@X!wTE4Q$SRcBj=>mYDg>Tqg?_il9pG%svxZOp6ZIKoei@z9LbtZV%HG>lViwQ7i&ekR|HXQFdKcql)q@8Ukc|{Ita#=z*ws-RV(`#x2t&F1h?x#b&f4-c+*WK(tprzf98(-DzA0P#^uS!eXp_KII?0xi;+IDG{Yh_%)>4~gc)5a$2v22lY9VT`jCh4EQ!dWAcNN{Bcu{aU|ZBet{vWJqJyQ{L|8Z6C=+9WSgsZ8~2EI|cC>NB(uKo_|Y2@#GCt^9s$3S2F3^`>*{MyvupmAZ-6F@<7~I$gwp{AZ-*`VoC~Hs+k?>z8=A0m6^V_wgOcd#SUi&EfWXCjLbuMo#$q)!DhWmAoE^q)E4HmX?D)a2bP%b%F@|R$`sLNLp~H^LeQ_`-&oj8AAw{E^96acrvisDM{@g(v3^vN7Xwk9jboVeDc$LV>#B{XFHsgfuC`4bi1m=qAk(^4Wvk?-U<h%@($H$CWehkd-gIe%@~31K^elc$lyA+qHQe{55siaD&0G_)BF!ejou5pAR4lqWwUEmlGGXE$zXX>-9eB)cg(2D6wHGdVw?{k8cWA!kQthvPay8nLK9G@wi(Cjh3$}ZM&2FRkwtm~lb2}s0uTs_g7o(a4G_fF>2P=HNop@oR();HGhVRKq>o$4mw^iJ#KzaKWUp)*w@;6OFP4QZ*%H<l7t!{Os=TAFTwp|FH$tMY@9pzab&9pPLT>r}FC{F=3Sw!uvTILB^0@2J+L<e=ZXr&BLF@-2$ffsqr3rUG`AE+8`<wEU&(Bc5CN$X2BgDlXurBJ5a5A?-21*BeATTG5EdG{3sZy-Cypwy|PhVG&$j@aLT9<<2PlmGm+0aM+It9Qw&gMOr;rn=;2v5z2sa_5Vowu#(zhJpN@I-bRAv5*>=mX72-9v44BZE#2|DK3l1&5dmcoI(pFsu(jm^T^XRNC7}oggnC0IP+mv~{9-ctLnF8X2c}0hI1mRB64cnq3bfBLdQfdqE5`+0scD37c3!L1#;2UAgbJDb!LnCDF=;YZU-*7)9~<^uBjE>+}F?tjJ6b&dr<)0~;B>Mr<<8k+y0jj<*%4Q<-v}pNQI6M?2~UA*f@%e9xtw-KSWUIK~rIJQSvBm3YOm*H!G(?vWc)^uk!QD6D#<667(}06{?kxF~<~P3^Wu*5`}r?)fhSzeUxEQpX7jKalGL46<=e*U1efP+ncKS}uq&8qKh#;9uRt@rDoxmh)m_MoAT~3u0DqgZi?Tzb8AG&%(qd8?l#udP9O+-gMdg`mKl;j63Z%ZJ6A+6JRxQYhb0#l((I326;M^#scqvreX9_)OiV^>{SAVIqoB@G}K|aKm2_2`j2GD*8d=G7xnzjZ%8VhtF&gz$>ReYw7=pA)o2B)Ej-mynHql7^d-$VQ6TNb0qTU@R0kMqr?`DMB$u*JSiaXY=TAaq4hQV+hr(X(u^(t2MFlF1%+jb|ERb8s-Frt=Z!oxzF`)!a94PEl`Cfi~PrKJy2MLkRJX`;FCxU5S8MG6&B>|RMa`ft*=W>PiOXA0uVX^ud&91}+q1;}V#zCm+TQu5bKXA2umUT)YkAKcC0mDBlugb=-8ufY+nPytq$cnNVHd~qI>n$io6VVLX-djh3rRC5zx_os@i^9v(e2z|Pt8cktwN=$=lJA+#OvUn<**3Z%-MaarNDE~-OYLHQqt6USa)FZ>bcDEUv@_}=Zdj8@_u{p1=oVI36ZYilyW)7?SrS7$2JC8XdZ<;U=&OBdS0|a<u`*~PlSF-sFM?`T!K5V2g1k?fbX_Z$$5X+J4*jtY{0gpHv)H&?4T0vAs=^8AXb;+haH5{*ekoovB;p%cljhtvpP4(VB-taM7~qmNnlH*2(A6c)#(vlfyRNvTZtJGS_)21rXt+4OA(VnHh6jG0y3XXvEy$KGSx*i09YOX!NLs|oUQ)s5pH0?A_e{Juf9a9&0E4AToe-tiUkSU-KZiU8<n{Ctb?`QdzCuTGL>A5T9+(+vh-@zwj9J=MK&h1nGm1Z-+=?`6p@{V&BwZB`C=^|@fWkxcLF8msJLGF_AOOz(K^hw&h%uYaOUu+$@0H;5xECz#?T@oY?EWoH%#biK;wcRCW}x>8{X2re_KK(^w&#(P5uuPV7$BHS6Oi@k`C*7CvVN+9vs^0iXbJcNzi#7V|BLiZXax@Ng1pFnE@1=Hw2uuCSuzr`b)gy1ldJxzP*zYjFb{wch^&cPUG=)!WtA})b%lsKrPFAf($kLp#@C?w&JWvUZj&Vd#1M)x__dqBlC*V*^|S+p3TvMg1y+~0DLFCb;I>RE|D(EoADR@b&z}1Ph0daDR4hZUtpduJ&e}_rf{dw=d2AUVBTbbZ$^=4$Xbb!VH*zL5Eij^YlT7pG^<3RsGa41ROmbVcmgoRm@%+n2AAEG@CTz(70Gb}rTWx=ya9l%WE<pkSQ=1vc5>Kn>Xr35z!n1Ey{m?gDXnSUYo3`v^Y9Fn8y}_n7-p|QQ;UfpPWy%|mQ-mzE7;Zg%Y@0Dn<K%;y>cv7zg49?;r3n5|P>_52m52ZHCXCx&E3p$y<OboDyYVgZq~>{4XL;v|T9zJF)5Hy3wznR0&$U8URz$z*Mff6kBW4v*&0{<~(Wrj76?7~ax-0&z=y7D0x`m95JldHL62`<uYT%7b!j%89E;Wctt#AcOrQ0psks!ZK>xHQgE4;O~l!5paVuwUuVDZ{_9}*>i2`|3<ZiDo}E9J*WJ-DwCQ!Xb!4WWi(EQYm^_DWxhZ48J(x#`j7u%aMJ{20p~Q|%g;+AiEwx7b%gV+lNq=XZu+e3c^X7g^z{IA#=~o-PAY@TK+dg#E2@v1P#0rdFUG9A9q=gA7T`ivr~Mn_S|l{4ARrv#P;Z%K5aSRx@JIT8RCMD=)R=(|#pkJbF$=ud-NHA>SAk#UM(giAEPdGEhjIepR<8N)X3!AGq_M0wBI;Tsm?N?ehLa^yQ!s*(qoiGHA8iCKF&j>^!{iZtI``3ZZ>h@dRLJ;Y+Y_Grr;Aq6t@7Qbt+H+QYj_i{vX$4w(cOFc9>=HH5&!pPXqZ6~O$hnVX*3O)^@wZ!NDSrQntd%M=FGrQn&Vwqr(_X9-gVd*{Pfvq0yi6GKH1=3qOo4C@`frflpWNyQmuL}K+#Ul<RpV6X6A#~@b{M0b$(OFpQ<&`140<qYZUwpv!iAxUI+mjs-hG|k*9Ebz-P^ywQaxg3GiNaC>hA6N{<Q;-SU8Ot}RyU|4}w#=n!iwc$q38F@5zdTt)1kjM_R61SD@F{Q2u;2S2=4`%vwkUMIEJ0DrsHZ>^1t{BJIWW!<NNDpUYHXR>5R8NKLS3qzqIZ81g*hy*6Ib!|hP>D@B!i_Ye2D+%G-brX3o)ESaq8?5t@nj>unuzJ!w?sD=_tM{8z=X_LbROP(*68ZPSqcZQ`;Myms6sIIRP^$k)Nkd-iX3~3@Kv6h^kmJ)5n9Mm`Cwk-5($=DkD}ORKnw>qaP1c%}?1|P)dPhspr0GgPcex8KJg?u|StTq>&$C-jEpIc!Fft?U9WA+xGN<XiH8<k*LB*Wb#^V+WpKuiig3;EL|+A+$3~=Ek84vqmg<u%rQ(s6i-CiaOX)QREf~<7ojaBDVMKwU>UayJHK>>LfIsK^kLc}Xp}U_<SW6J?SCvrT|stOdbR0NjT;5gYBO}URf7gSz+khbDb>fGYCkWQ&9K?77s&=`kva1VGnsKhZ@C#2iJ4iDV!9=YGZHP30SN4C6dZ(i!+PU$_zuTTx061P%KiDE;#(>^ze$Xl@H_<h6M-(Rb+Bf<TBA5C)gFB7o_DL?IUGExP^)d+J>cMOwTJ{6^2Rl|U}<!iAf3=!f2rg!Nm0}+0ApBl-*`ZhXBBq{;+7D9YP5juQv*uu|HcqT9b&md4fQiduC0pq*|t$2E*KzO(MD{;BDnKuU!c5Uycz*oK0o?=-S{n0(E7ZI_zM9_kS9De>ns_DN7~ODAt&aMK=lOueZ)fj4rqzR|0zwAB;TUqx0c+okRhzlg(Dk}`rlx^7G=y^h#e)haMu%}XI3s>OkZuk|ErajDf&?UM+&a~W|7V#qyR407{?A3u``S-c2>Qs|L%l<{V0#(cChp`=Nw=E{h|Gqp&j~Vnc5a~9O@{=iMnP}u0$p*lAJWP=9T*lpZ3yFl?!E3+2-h*?EQbqnJ?gj^VJOzbS5@-JBLizDpf|F6I{rJLaX1r2b-scTa;ZlLoDS0&X5>zpp)HFkODGV&&BZ4SnjyQZE0VvH^m#&J)hQtEq9ais2gCmPFnf0oFl2+xW_hp*Ogem{`w2w3NHp5LnYmWwnbW5VjsAnN_{EoYwhey6RceJ!Q}tC=R8O)Bh^aOmp46|*kY!z7y2Ey!~)WruR|Pb@=eXRmX2y(OooTLA9r0*+V~u=iv=Knm4`14g0!HPK57t(5To@E7sj9jftYo!qZ6V*`>Vok85muQjW}Nx4mXzVZT#?V5!6kyf4-!H98!`K4*j2%)4P&-#Ul2xbPY~=^h1Huifq*yz{w{@1?cdS0pWA-)x3Am(u}BZyQdtQ4$gY?Bz22?PzsUAD9oSu&q7>cFd7PX#gHrmCnu+EkX4qKO4VqsrjjCwb<Pdi3af$c!Grk(UJ>gXAxKOn^eD#n?K)XNTloM~j*?>XA>cMbC&=$&tY9p|aPHo>yqI&8vroIkrk|6eKunR~|5XrV(*IbfbA(Ajo)j>uD0j>A?${DDNcx}@h;52BFh_auQi=e|9PYeaKZ6)1LZrNi7$o+rqqzfnmmR@JHmZlfSlh9YGdaneB99C?G$Bu?<g4U0GV2;nyTGzG3sE(RRIIKxtvc9$m8$)6G!3igCnW{#5jWWHnF<GFlo-E(u`%)N2e+P%#WmQ^fFiBAemjuxQ`r)(a<61a);HW>UeTbEDJ_HjWvqeyv>)45_3&mDP{Z|wowmSWG)k!aikU@+c#ZWhMmdYCNHDuVr&2xyD=JbUzr&tD!eZIeS|Wt{`NZ4dJXEh)94vuH8Th8z2db++8FsmX)dU3ATwx?v(s<3|+=Ssi`A8QKN7CV3Z2|O5-9ftx%^wrvL%!zn7c24dor^?1K6OCVcpj)}diexZE1%K>W^G~9C+XuT`~xlWr8y_xv)>Cu+5F)oE%1_<y(y5+{9;=J2D=O0jOukMlUN;=GT0vZG3^#lDG1^uGYG613p(g`N{x`ZK`tr1ZB_kt)mD_{$;`nJJ<Cu$vkt<gnPn>XKgHAp&s6B2)j{tg4s$E?|Ki{zpp$XWFgg$WbTj?GVWbZ=jS?@U)>$%hvS1AIn$`wpp7?Aq1k947l;B56?}U4E(m+?pL*tMHG{7nZJwVF?&H4}t&cX|PEGR|sT{)O^JkACLW>21@OEF~L90MEkP)N9tQ5I>`8?n}B3p#qNq0ngKz|m6d8Dm3J+}xmDBNMcWCGc~V#UGqobAbRb=ewS<`B2frKxr%-txwK<^0M#9sipDzgSOsANi_O`_;?(E>co4=;Z%-~I`U77eX8_P=v9mj-{M8(w55U5#*`Pn-a(dx7BTaRBH_#x&p<%5ACOnRws|y!S5Hv1GR{QG5Xm6Uq;P4103!hgB3Z$k2{2?#c3pB<)lEOIv+U?^dADgjz?-3EBdxrp%7BwN;fSQ4CC@4Y1mt(fWu&Le&6I8D(*irm-fj+yoxADKh*TK~<77x>pTjRMC=fu%@@vI6&2@c(#$3^i>2Q6<@^q(S{gwL$5m`bWr5m@9E^h}R5vX=vCRc3fgR$%TVg2XX7(US3l^~bL(cLyw^9@A7ZOK^XhA<4desY?y`%}FvTqTgrZFl~Y*-@{(kBj&^^HQ>`q*!)@ai(0^AL~;a_V{z`ZOFcb-;o4dr=7;V656zr(pO!Gq+dC4OUCQM6kTNlqFa}|rgkt5U3N0%l<MQG0s2zVDQMI#HwXdI4#f$`HRS&M%#Sp&t<C?vLc4YksSAxn#mqe<vKOi(8dRCsSDC&E`Nk;4U;A2Ru)J42SwvB%_xH&_eM+*<^-L`D$B)4@bsi)vMQ|hs`t@oqqa-!xJoI*Pi~EvKSF}Ire?%QSxc-PT_-$*4iI<)R#nin4msX|a#<l`3ue{Q2@j!sXFBMyQBY1q>jzqXm(DNohL>koq)317k%J%lMIG)`)49(4SP89xRzBT3m-I9Cz9?OFRc;MqGIIx4&rY=G^wOW-|G$Sr@FwHcdE!M5yf-mW)wQ~qQi<`s+w5w669Y<L*eKK}O1x{umTaZ)QNmL3m${DzJ65wI!?f=~Y_c=h~5gF3UN1H)oAiFK>H5Jqh$40w+{fVY@LbwQLQWybT%mzovB=200`bM{WTof<*qK<i`v!p&aKZ!;(L(x^n*`Tfsp=BahwRQG8#k5(7C1*=skuICC-=0hdb*1yn9@5S_P=o6Qvj4US;SuUv^KSO$XJ%~KBtX*fK~*BZna(je#eXcn4rdtdU!vrcZ+2Lfl%L^R=cb0HYq&&-P9C468L@^E5p=7SAvC+^^cylA;R*h(`pPPyAcu&Mt_m7e3+_}j#6-+^wSc&?;S?Ny|5apz%OO&Hv}yVU8YtFfctMxIpPwue^Uea{rNaTLe6_0GOL!MFDv7a9xnTF9WKB;iKzS%E>jID=&{}4#>!9HSy$`aKnVI0aAa5#4BpiUl*LW2I?gCjD#6<ol=nmf*1j`IdyfBAF{?`LnAxIeOn(g!A{}%=a&<w;<B3Ur;hNRX4O*iLUj$7vzak-H-<cYZl(#oZ0ynoys&U|FX-%R*|6+B(WKZ^z~%J|HKha}@K_aSgfhpNX1+{VAY%94Y^=F%v-tLl2hsy!Scgk+ks>rlX%&@c6?u5sYMkp-3JdiQO>n(jL*9GSPg7P`fw&buvrM6bLJYKUR(|6EZ*1r<cru1P#0hQ0uM+Duy-$?JJHssM_@j46(<Ky@R``uw#3st+&vPp*}Pmy&F#cULU=ko*=r?EJZhE>bF4PW!;Ydu46qp=hd>CUW3bS*l(1TM&3lW0|W89l?)XPZn(k)(Mw;Bd_F(!FPr?2)J1bx5uo{>2Dx~8d~SoQFprs5nLg!h`nI<Bgu9<Yxg1@z|doxjnpv6duFU&8Dpq8dC2yG3PVJzmM-hoKxG<#_97z6tQHa}rE|TW&}MAq^C;XxJ%>&v#P>Sy07aF$YS7HeQ8cryF%r|+AEwt%7kc`LT}k8wk(S!R1}8KF9CpM0GOn=8^F(vu_@!py+f8?AwN^4?DoK`DNGcyB%j7wXx%g3T9{wk{@O#>;MBXrpT-NfwiU+j1P%sVi)QgvrYdSWQ?->xPh%vN0j@tLo+!1jI>UkfOdp<dbv=$0~A2?Ql0$bWK14k!Wxnp9VOC<9<;Nx@HE&Ujxv|;L0dSi+(pt7`##U@>sazSrem|N{271A*V6ecDHfuG7bU}}VZ1Zjjf&O4v9;T4J=JFVZ7)8eb1!n8$YWf4t4ZMzTu@Qbx+;SmBt$n?&a&cvMT0u6ebFF}TYwshlmZHK<jb<t8%v=q9{Nk|SGcdE)(`EVeSNdd#+1w%D)0k!AbXRPOKL{{usaLrWN_?@jQ+h9(!DKRn!gz1e?H|^Gx6=!l;57an!7bdC$f|OH0g<GQ;{hWu>-Yk2ufnuH_JtyB6NM#>651H}a0Spd$L!_{>BgsC7xtvo0HJ<3z_gn>P)Kngdr1v>h-f2SF!<rA)2hJyZ*O}o|mz&2tDAT5sN8HKC0jy6}<F9sWfMUL=*l1M)2ZYXQ#sC8qwwPdKNp^kW=~Swwt75eWF0O}!a^(YHV}1KfZ8F@7$nohNhQ2Q&mE3(g3A9C`;^r%9O;XgFYOr^jMwr0z0r0<XT+=LXt$?f+DI5mv!)4527M6(~zn`A1XDT67rMt3&e|J7(sBNTf>KUrI15PxD9nkG_+4_{igD%h`;s$sCfIB$E2N)?mr^?}+=E6B-VL}#&LfI#lNeC^X&A=g;52z5qA4jh7*^-!D+X822G|QOyDa$b0nF}%aXRaVIv{!|B;Y~{p>FVgYmUc4emwbXCN$U-g%pvJPB6YqcWM0w`NN7*U0zmCu?IG$n7}{GpA2acmFgY^bMIo0~Z5@tPRtn|}4`!KM9Qu^!hIg2K7t42fc$hxMU+j6Qjr+eg#}MHV)pgx<ESlppax)l0uowf;XM9F0>Ppg-jretdIaXVLBrR$hkGW<RT95L3YbFeKYQSR<-w~BTnLZ^mQ(=T>(RZ+iu^(lj1;EUpJuByucx0l!ywg(91queSBa-{i0M-V67mq+LIysijBM_8_wvaj~308-VDBdTc1<77$_#TBizmx)a@1^2%@$KpXG^G~o`rRhVgNsp_jdU((6G7m*t|D=Kd3=bmt&t4+SJ*PUDf1pn%i@iAu}_y`rV6U){vVJ>#DebXYFC*Q@|{==KnQfB`v>9dE2lSYzun*wRy3q4$De%LL8hxHN~$awtQf;MV5lie;*RHq4qe3)F`OjP2$LZ6r_VsLj5<ZofTb@E3fP^eQ*F}_k}de*OY8v#D~<S%ZNyZRCN*gdL|n#U4V$RXWuk_bTi9<lMyAmo0U0n&5q0~+?*qUu%iMpy*_6MGvFc;S%WCN|q8KcrDHE=4E^ak>Jx!1Qj5k4(wA2R01GiIpwL8E-NcZ9WI!V+0Ha>RdNJ^EqnAQJ}@TqxeZn*KTEt#0If$HSOt}wP^Fp4Y`j+hyoQy1yR*#tXK-J2Rc27HOrJ~X<7lQe~;k4K<*UFOo*Bpu&zi4Cx?jy^dPACB##Tjz}>^ae3weq=5Mz=3n!(H=M49BivAPNzpU%_4&^+SdYGBC3_pJ8i}WKu8uH1IHnrvlT9(O^oOc#AfNde0>-M#rNYRU4eX-s3)!<9II;&3INUdl4go+O>PL`Egm4_Nr?Be5Pbr<0L8uDI1`)06+LyU)Ttc_N6>OZHr!Ul+Gat|2cqS^X_jXpIMAnH;x82+C$;Azw~QCUy39bY$uho7Moa-hrl?cP#Kl!#l~g2#N}b7Wil);ikw;`J1SOJ2Q%$o+Yq4djYhBR+zoS}XdiXTT_2jAq6PH}5gFFoJW8^viIaY*U+iU}Z>ftjP5NccIm7da|Vnzn(kPGA<aHKiU+O}!1U?IoOqoZL8$2XQ2`60A=UT(m`J{7k@2GuiJeCt<p<()q0rxqJ3FuvxD5M`+gYXxX+Y40_{?@zaw3U_5H#YgHCY5mA05rZkD9}AN7IBb@LjL)woRuLLKX;6CUVQdm&<$wdeAUX_aedo_Vro_&;V?(Dga>ZBP+)jqnFAGH6x+0^6>!jyKI6C*8V7#gRGD9J&!<t9$vn_Y7tJwHFcX;9K*z^vrHz#R>KO<dD91PR6!V4@FVag=10Q_WwjItt=!Vi=O$AVyl<!`mzeWnuuj@^bWE5rHn7Go6)HqUXwU~;0laSso?dmi|+(VU2HJHvd_;A>Ypm2aAOFg&KPh~JH%ol&0H<k!e3S6)-N!w{DL^|Z31nue;&l2gN#ZwiK1qaoa~KGV6aZCfi|OAOTU>i_7Z>UE@Fdc;oBUcWz`v@xuaMW@&FO8A}aXa(e<*f_<Z@1~pr>!xQJyh6Hfp&^!PCK|o;FR9Z(o!12A%1VX;f$TT619V7QI@(@3c``k=PIKU&bbittzI-YPvoy@_<0uS_I*)dnF1R8V!{B1hRUQ7cB8_6OQAV+pC7WbMiT8t8M$!#na?f=9`ZHz(v26rI(LA~+A1Imw)K^SzdcOf^;!QFI7CP+j{n9H=UWWK&U}sqniJ3%DUghOftemaGM-co72x}RiQ`O0T42}uUP$R$a!w_J;oERiri+dJ!b`;5)1M5&@O|KAiSXUSTR8aU@VEYUN^Gu(k1D+8h2}lLGBFZ{zfuKgKUEUrOZifVWo$Tah?yWCbN!v2NV9T0O6F$jVx}o?p;Md_eGIj#mL9n6=XJ)JkW|8+|N5Xq<tNv-2Pskt@3l%MH@u;;k<x18!J>Y%)@?x|O$=ZN$3VL03jY;xz9iLh<SR>Ko81L{fV;IrMN6N<AAwQPTkab0NKU=eK0wsO7%eJ(OUB(O~0%ppLXH_~XQ#389kmdQe6`%QBwL|e;WiI(P{Jt?tO^ooVrU%<j-@G?%?=zbyTQIoSYcvTX4f|w;u`N2g<kgJ6d(u?i+R^6SvFTDRusj?*&iI1OZPQcjGqR?dgCtJl8k0*u*7)ym^f+ASY|{0O(0$3*;mB1HcgP6i14rs^&0;yDmCk*-Zr(^qBwpXxs&JG${^Hp#l^ItHLjYeZ1~H?LLR|Ir4$qb$SPH${fW#$B51wl}a5#ZWD;C@OH%!0K!7|E5lr5}a0Ue*6Y^I1(r+mM?&w;Nef1j4-4_+vpkD-6zpM)2x1+wF^h((^Lp_f{IrTP6GliV2e=MPcd_E)?G{*1YMNzjYhN`s$uCW1O0u$OfN)rm}$V_@tM1u%HD5dtFHijqe?I=L{=NC^R%jhYoG2;qX?ncV(|uYujlQ7$IcOG~MSkIj6AtT-S&5<RH-b~|NLV++J-Xif%Z;gst{KVh}7vLjwe`@vDGX|A;*bj?;#zHL?H5LCf+t}G5Px39KSw^Sz5hjGaY_Y=DUrXSx-=u?jkX158jyzEZYKPXm3tq7du{q7Y}UyGgbdiS4y6?d6z?0l^wGg8hU%SoX*vh{U0UqL#hsvPA*k4)$z*YEc7297|)iB+0_DmgohSjuNIq1z7`O|NwPtg6&T+m*FZiF-+UtvD#`Id>DuoHhiKt}0~3$#Nn7K5paL$;jHs7B$E+vr$(#kX`u%yz5DO7JTQL$BZ>u#Rl<baz5bYA*|!4-gj7c=7m6Pv&1E%fET)}3M-5{=qWhR7?wxhufhjqTqhnBMA^eagi0Kq1&{VpYZ*?{#l!B5uRd@kLZ~_5{qyx3P7lI=$z1$bmT+WHfzDAo8qj<!<*?7P-b0K499~!OE7fKXL28L~T;86n)W72a;N*;-1i6MuXj?&15V`uTzQJM7qX#RlL(f>BpSnfM$t>;N7SIdf>j|!nB7mxC03b}jZ9U(vW72^1>eZ1sqZQ(Vs?^N(!yt^p6AS+qbqC{SJFh&_u-O1ol=-1pp!w&c0p1QpgF?em{QE+9z)62ao(Z&I&&Ba<n+4lJ5iQSBYjJvhev}3Cv9pe0;8~HTNy~;izjvOX&U2>jQa07IBPjYUU}!22k5Vrf{1?@M^grG!Ca8jGl1xR>JCL%qMJE;O-am*#Fm-6ealcOM5yz<?>VQK0^=AST9(5OaXQNhHb`6L$K0zT!aH<dYQ=7Crqrqm>D6)3GHCa6uvpD%y6n<sS0yGS%Cj;Rs>&8nZf@sA#KDX$qQ#Em7j{>$l@ZnDYO7zN2Si>e6ua<TLQP^i^A5R7b@+>@gzKuO5r~w(t()eK1L(2Np;-~9Vy)3YhA^e6wbF0~!d9`hG$b<5(!ooANZD3F)+vEctB%elMkl(;eSu9Yk2;CgveM6%=!w@=RC7a>F52T3&dd(rZ%nRnc(lAI~0)Xk03NYgkFIUG%B*!wDG+SS#BNrZ()+$SpvUT3?M(zbRk0sEG6d43JG6z$Am0?+wYDF)qsMu%Ag_14K43W~)WgY=~FPEV}9=9GfIR7f_UKyXA%EJoakQ@>Z$fPa;6NPjTX7Pi88yIE1IQVr@20H8oR+NYO7`Cu#{iCb0=bki<%2O5<8ke5^;+O%iz4t)&L^PupN1<MbM=HD$B?1}!b>7<=N_I3YjWtT7@HGpijBf^X$T)Nxh-Se6eeSlXN*#Gr%{~FSk*U4^V&$xX*V@>(KrGt@kCxxxu)pm*;LOD1&HYnvh*1SRTh#&9H)KHlQ~LuW%nS6}c=162JQMi7oJoV!1@#|HZIj-UgKrNn==INNW+rLc1-9tz)klG*6tbOrNK4d#xZgSRLC~@yYiw*%iHDo_EiU!;g;@u`f{@MDQL@ugo{85}JDcQS9~Y9A0!N0^IJ=%~3>Ef%elo>+ysgJVO~ySjqb4I)a7s9NCgj9w<|=Dh1qX|!tnJD)^|i>M)-2yCeXyU~)?y|DtYc4N!$SHhY-U3_HOnK<VguM`dLzdAFb@lxgn`TX0r?uKDZ3utD!GK!X<D&&tCfH*+S8WAnOHn+1opO2tiJ@B@3RuPK!OR#H}I|*i}AGZTNg@_PaE&DflDSp%%|6Cd|}=dQMV`==c3_JmA9e3b^_Zcpsw0h(%m5cUI>W48Lzkzn?;R%H}^usK+_0-uVniqj<#3HCb-cR?b|gXKG@U_J^j}uNALV0=OIT&in0O8AA-&kFFj~>I<iY%#VwulG~5eA!lsPv`MYO~j@n|0*hQK9V5B*T^9AV|7{pf*<8y~E;MWJ8Du%kOfT~W^uk%4Kdk45!lLBx`CY^05u|cdI<%M7T5|wr^l9;FiW2a7UU&kO9Zd4uqy2a-{X9r^{s<60Q8!cRxsBtdNoj)3hOya=h%h!Hxbucf-$)%c5b0oSWi;`tlMN>ici?=K72+Ces21@PG&(C!R0&@*Sh!*WYi3Dg-;O#*jjUem2cP}Z}@!79(WW3|cOjWcSE~%=3YHEdK#j*D?vJdtQUmz;0E`xUIy!GQ;W#2|5Co(S;*SV(OZj@>v`dmK%UPcSs_I{nz&gS#MwY#?TJ-<@=<&3A;%vaRAtwg-LGPr<?5S1(m^?x7B2gi2V*bce|s0<0Qd8NXU#Y{if{2{h6VM&Gd9JPu1dX?f)tGO44R>h6Dld3MGD(5J>Q=2#hso7LE<EH(5Z$nh!ZMX}jV>a;B7^Vi&h`Bv!WF1+~^2EtW2C%B&2FOChH*GB)=V-XpQ8bn#qDux4Gg@+eQ(G6OwCd{jMyhh*Zl-NT{K@N*>Zom+bYx-*mB<^9q_0*e93GH-%Ii?ds#CF5ZD1LFjcX1O_UouS`?T$dq>)AT!eaRVN07|&uGCo`xR{87B!=4ri2EKxM@>PX(^XDab#cgKM!tOu#Aclc{K9BI+PD4d8ir`nfxj*_m&eJ!+d|pE44qiSZ$5wg&z>A-KILJI3?~G<q;}m<5dW7xP_{$(JwJuQ^3hIHTijapbP4=c9mdMl2Cv$3KI!iOn8!5^Ld)na5;^P66li8Bd4E!o;g&&F%Zkim1+_MKX^Mts$^9$}t>ld5QtWXi?duU1tfel>QOR8DPIe#|WGkb@%-Sn1$)m=PZ_+JAwLX*mm>469EjgI<-@z;2B&lDr1S6V2Frb7ipW@&{3u2N1qcGrWnTfW<1NH2}x?AG=YwOZf&XEIX=}9M^eS~<A!(bm&dyrbc{8Bo+D4gY2?&JIa6s!C&Itf{DxX|3Fo`T};<nVq&*X63pN@c{Rk0z1?zDFP&<CdW4%OBAL2%xbnC&-eeQvu<@2$KTiJbbZjKW>VK!T$abVv`ibX^l;ZyzZ3@^PVenfJZVt<-J-U*T*n#N^^fmv<IG?psxj?TTjE{_<EL>W+(m%SB!V@e4n~)kp!6oxLK(4;xQf%$u#teFVnR}HWD+=;pB~eRq+_je(hWWM5|5XOpj<qkX{ir4g|_}(rf;6z6q@co1I(^$!9u6I6(JDu+0l?B{ao}smMi?KQ-6QH?;tW=59aVn2t~Xu0_4m<YyB}&FMS|s<}C*QdyhA<Kia63w&9~yK`n_Npyhhu^aB>Srd_Rf`fD7UV`d3#2tiSK>&;*k9`Ff3ILYVQ62lP-`<(wKsI7iJ{LJWRf`fAO8BoJH<)mGd0s*mS(bp2I$cTCPPf{X?%t07UPejSfQ>3AN?j6*)!N$zojnM0v1+GL>-8o8=sDUpB4&Q`rEKC$EVanz2$n*1a?2vFyfZYt^eOAp_sSaT*z{z4{cv^&)MtlVyXP~tmzQ~$dE+rPeY3p5^N<0K<N8}};;=STPy&KFzFv52&cQxVqBgBpCW98@XxDhAji_B*Oj1&+A_GL;m&8CENeEi1<E&dZvINw0Hl7Lw(PpH=ZRYf^>s)Le)dRK;2_a?EmE+{!-Txo}*&E+=V&AXcLE5zk^+P1z)>}eIjw$KJv8a5m&H*C{8?o(CmkU#L2E-8Ou+Yn)DApBxZY=8eU?tA64>y;AT=uopCoTd{Ds;ItBAw~bAaI&zIIO`7{3Sm&7s|C(=zmFwSLY8Hp_I!2Z<`^M&pz-I9Uv#>DBh;MpA|DCRy4(+11%sEUok0BQ7{(5@s-wcQo18x*!^7cRc3V)xq^$?Rr@NB4BupBx||36Z`)-Z)OEdZyzM5Dy=(V|q;N?p5bJd|mtg%riMPEq6*Zg+4~L=OvgVVfDd};TG#(UIrtPl*Nvs|UR!ax^-$yySQBu5yaB0ijTav#gQ8!1r>E<h<eOyyL7H3ur+^K8Yk82DfhDgp@0DmyYPby-0%2@~apUv9~6@+?%nXa)isTb@d4Fn00`!BDl*Sn<kyIL>8XT;#ltw*xxeKEjIHiH>RG0v=&pk78yqqQZGi7Y}Fmt~}RjLt2$n$DG=1+LOq(MV;McuWvsX?2M%Vs?w=y(YX)khgWn3H|++Q43p`7>yMfWp(N0_2q3;KM8M!Mn0b~ajRW?qwBSzM?7pR;?aY##Cnb4H80}YDbh=jTV0QKU8&K8Zh`z@MxZNKa$<2yt$T`s>H8%E&sGKag{Yr;@oOn4KVts+PIYY`E_}YUdsr&eg|*MB$PFQYkwu(=@B1#b$CO?9_c>*wHNG!xPy|DIlZBT#u|xpOn`#MQ3KX1tMEX?SdNz2>cEluL?$SM^JfqjE6GMuapIg9IR@=y9_|`lxf=1X5xugP`x=#e!@WC$#i}bthE-W?+2x3A<0#ZXNTc9`M#zJLmQN?dm0=gZ_Gr=6EwAgUAGwIVo@|+;zL_}neuQrBGRE}>0UMBYEM^k~P`-PD(U0B}XDZEDzK|6b7FncZ7Rl-Yn^l{*NqvLQKi^-iruGG%*{HxfdU&*(>)i7Nv#JTF|w^{aNt$@nXRL*vp%xTq|soo|45s@x-Yf`Z_UOHoMZQ0ghys@B~c-uaW<Lu%l%RzC3(|~KNb?l(ALpLb??#k%{P6!Q_^c#=0Y<z5F<d3C2(2Zz!pdsS7Y5-0Bygis{c~93?V_^J$o0g~h=>_(Y_Y2S!@@UB4VoDj6U?yc_HVuLzHb6w}d`a|-L>Q%>vUpYVRCW7wh&T+REf^;Gqe;Z$_=fhOT(tg9Cznd<6v#W?g1jq|_+B_~LqnPJjG)wPpI<D_(!l`aX;h(y#e2>6uwu6rn4Q)KljaEMF=PjJ{K>GNnakVIL$z#xYL}#A9G3~yeSk431I;>JLQ_f64hM$a(8j!&)=cc83sxp2lDPC#u;;Bf|FuCmCXnwC2$hD5;WYyGaa;ggQLKH@0cHYz^eOQ`QKULUQ3$#|8cPD5yBVxFrH9HKJnuGsR!}OT;1QYw%(~seA?2h`W&7g1C+EI%_@LSNOm?Q`;{Kigb++|s1DOru<87|PEe8N_Q(SX7icm%w4hL|tcYgM|0I}zS`OT5K_-0UO74SR%#}yN}G#Tz7wE@8V(=_g;*=F>Nu=;3kTJDB7U~$%k_R+_CR0V!+%0;Vk_QGJjbyQn_YC^}mU;wX8deAk<FDim-#JOpXDu1*nXyeW1QQX*u?dp@L4c14n4V3|(M69lWkfDYlkbZ&bM1QyFN@@H4d^3EcrX6`NoG1&hKd+^RFaR>B|NdH`D%*!+n}VxLz_L77bB=cj$T;N37U@&v5Axm<wC{pUGeZ1}s;<6-h2iWkO&});LKR`bxBbPlU>|;h?Hhd}l9~UZu)dI4(qea=fYwp<$zi9MyH;YNf|l?`M?zW%&p&_)znb8VbyG@GaCLehUc||R%j_l&!2!xzgDpCcFMf_X5)&S9ZOfoFDX)w{^(TNHbC33CVekV;G+nM(GOs&H)4)lwe3j&W;(E5j(}23^VL-L83MI1Tz#=S6H~S|N(n{f^jnt?I3HNr58Y<n$4dbP32|lxPRy(L3Sc;B6F7CUo0{Iq4Qg>8i?<|V6m^3=_CDkc1P=8k7L`$x7@rqAR^`QFE7+E!FZsApduUY57Mttku(N3mPl7V2GbI6EHGQR>Y=^>T{O{K_Ub+vP;Re@|HIc_T|4aA2jL5OYY*=WV<BRbH@;5wB;dT`EJW2|=BPFWZkE1CQpjbHrry)@GTpV`aiH~}Z#p9oY;mR#V{Cr}IbD|R$%Gc=siQ_miT8RXprTY0C+UYz=BJZ-tqFt{Q^7XH)ioU6FfX0Jx&I^6zgwKqLmHt$M3Y{TL6=u}@1d&;5bjwES7I|#)kwFdul7e$GpWv2!9MjwMFN+}dQ^H-CEpXUn6x0nfopIHj>;$Nv(eL8)t$T1bWFSD6mMJRRw+m@DaQdR-l-Jlr#Ft8(d*u*e>;HCziNuFSZrx7S=4ARlDd}8)$RniHFINw2Dq+hB@H5P3do-5QFye-UV3XMcwPAVg2#0E#qhVagINQkWrG0%nS49R5?GAtF*SUyag_#EPv9HyfsfL!T69yp}X+8_`jN7RHp5!_8ERh{YkZ7XRja;t{XZi1tU#>yU%i}O_3h}G<q{vpP~fP_wP2~738+bZbrGR<7eEYKwhAp#mMhf*_J=|-V0{Fg8j<(^TNDdF!qbjr+$kfD%~3Kw)m0L65BgQ`7&HW0cI|KnAu*ecV19Dd;IuDkxM(u7V@JcCjk{7@)VM6GS#kl=#?jUq#`L`Mb1t*C?{2^R~)e|$E9##{`FW>CJT(cJ-B%(T}TbRl--h5$y)Z3ZeGd<qJs+M_ne?}x&HCX+jjT#^uHcfEIi@n7JyD<}NUPJeS?)^MSne~3`UE?CYjA~qJ1j`6sDkCcpm?v5v1ZhV3{rnr4yU#TTc+jx4@#0S^eA<I}zwd%g~(3FXy@u0uMS7hxG8W0o=|DJ24p%Hw$d<d8gplZuo2wj?;W>cP7F;00c^KM8kzWS0x$~@A;{)J(J4=sYy?BR*FIQj-4QpVpjy}~dM)Q?nZ=sizlSrws?MfIT_5>j$7d3cY#e;VO{jOrLXl$=%8i-WV23zAg*6tbb4Za{^=5=w60>jeA#^&IqY!qt}ET)_8<<0#X?wako0FzV#m|FmI{$N4m!*<$D0XI<5qn#<{9^f8jl#?b7GKZ5f+|5v<I<&#OIhXYlNwwH>RT-id>H+`@dBzCuF(#VQb2|E+Y%noFzkjpeWS{MKSB9}}4NpP#o2VlT$ZP8_WTn70k_L&EeA$*cjryemlNQdZj@b!>fo<{5pnn<D`$G#Z&6i4^<AY_#e{InkSPi~hwT%IVJrP^RNfq|L2VllFp7l3%`N<DVXL;6>xM-(EWgnyd4O4p$ICb{O`vBg@wFU`k!IWq1c!=DbQqCo+lMtgh<tZ7C77{qVF(W*=h84QEXsn4gy%t7oDxZ1*UmVXSKe4zly!WHDvz6F6(!FUAYlYb_NS`K&`7H7{LXZ+r4J*cioXeH^Fkve?+yG|~wxNuzMlQ0eKJ5exlSgpmJRQ=S-j+N9H2=jeudV5T2#?z!!+$6>|kAgop6ykm~Y$nyV1Rr}vl;w*;`~ylte%#=SbqtEq{;W$x)_89wM$jt<`C-Q}OZ7wK(!mq?(cF0?gyU;|`?NRyhnMedPW0k$S#5hT&}5RtZ`AF)4MY%|wO9(UaW*c#cSl2&<N!T8&xOLMy#HNA1j>2__6yBKKq4c(S%9{yGlFhoa7LPNq}oO%Y0>kfd4c%x?XlUXp_Za_hZ@+4hxY<EkG2cyA33GyAH<s}Ae<PY;vkA#eKO5e{H#stDFqG9-vZPmIBn4SON8t^skx}YdPIm;ZK()c6KKeOjT@zUP4-DdW0aC^>Bk!($q)n63XyW~^4q<)<9pklnINE?w|Uy3;5xIFh#BPEtK7~rM3S8u7^p~^BP1zwVkt=~z$OW<KxVjChVq3RCm@z-v~Ie>5b%XPk<yxSI8umzg(MV<T%42nLg`oHoVk8|)yVedWW(=Ev2!!6wK*Au@ZLmm<P$zWEni^%VfqG=%t;a>cWN5I!ema`x(4YCq`8>@8=V>w<HM2v4L*G658>-x@9DvSWzesOE{+&rAIPaVA74Jo?lYkHs5J?RH`>7SpdPBXk@H;&ak8)I!KZ1_F>=n*A~Pmv5H<z=*~HrOvPKjTDYQc3&qS=8^H6|GVGrKbA+#MA&@zUwSjD!e9%Y!H7<gtR#izYj>eHj7MA)yn+K_|Yj7>aQj7$_Y<*dNg9xhz5g0RfexT*oUIH?3TRjS9$V@xE*MkAC6&R_I))K8XS^weGhjwhIOf&dDt#>2#)eozc4{zwH>E;AY)f6-e38d1pBTAjx<i9`(>JsE*D0v!MUm*~l#Zr}m@lyDY0(|80hWoD=^ptJPH{~FWG<Y73KSFgCRLVsCLb?ZG&3}VpA62i!m(heoiBIDn=N6*DLI-ug5|02q#XPVSPmh>fXc8dT=`LLu2&oBhme#H;89Pz>^P60Cyqq{BbWv9g<G~9i>kb~6HFjQYWe9}r*zE&XRT1lB46hp@F7nXc1h=EGxV<@$o1>(g)7lF7;N<gV5qyJN}kUt7!j*Vk%38o;~E8}1rsfmJT%7Opzts1>!6HPY@3_`;+C!3=@YZUqcno7_Ejxx~_Ux6sc0fAyC#Ru^n)6Wbx?Wwhq@!rKc&(hAtMr0%f7p+kP-F1}N#dA@lB4v#RO9J0c^m<+bZ?Mt2S@2Pg(z;oY-i-R2LQoEYFu{@r{@&z3lTT9V0<^)vr0t$iVyHb)5;T-jc1f)nL=%Y*jar(6O>CA^WPlTdJ~lNK$}g5NZJ81Xk6}zZ`k7d}GsVoxmYN7~8*YA*2C*RRCm&=?!WG^~4yU=nqe?yn?tf6x?qb*g2gX>zC0t0xuwHz!%surgZ`r4ClZLdKpRlC;*fw=k@Ou?M5in1yh^@4^jHQBoWs|DCWiekepd#+XBTH0_o^58d=Vm~_=F|JH$gNWPe@;Ogb(arLpoF*|G%uRTNi!a)z5>o9@)#LlU8b6t;3MI*50McKi9BS#45Ol6GRz36eVAxT*m3EAjJ^o;d=U*~9$Q)(=b-Kt2~r<Zt9eu*G}0WlF%di;CSrj~3+o`b<sO&oF@rixGgA#@&6Hl1{-7(e&wWGoUxmmL3o35?yc9Z&`3+~d6w>U*42^=#)JFP@oyG6EW7eVDCRPLevHhi(Ct|XM#hp)snoik@t($3QHn#Fl#r{oVZZp*4lHyAM*oNZK#ZwTM5o=f`4#+7b9<D#~_(9rOPHb}qbPu>gNb8G#rWlCvqUU)Rv>{_8BvJ**3s3>NzYI?#l2=jzknyw@WHS!SFN<p*;uFW+jbYxBQ`*qHU&cdf<{gYFzp9ino}I7WBGf32el45z8HX=Bd<UB19?W37@ld9zIwc~HcQeztTk_7BfeEx(RFvS&6+bW2c(dSWyy=%kwXNBUf=|;s5SXI_ESnyavuKV264ID2^4H%y(QNf5TwQXDDTXm8A3DcQ5bzofvtmfGkVS1$xA@G)q^TQ7bUX>l>N3M0R|tN5vUL8GSh%9uHH*R`RByVQuONZxLbWZJFEqopoWhM>0yp?(QLjPOXbqiV=UtGa2Jg3oBB`vrM?S6{$qF{LpM`+3yo1vk53-U5hd+cW7LOz%V1IO=gycTt%X-<d+GuvV(~$9hZ#97v%IvRIdAld^+L9e?6%K~{2)zIDtuPOvUL`APr!M?Mr<B+k5=Do-BRs1>{Dwv)(<D3}gPSG*(H|d+y*y<Rs*+86Dbd1qxRU&7RN4Xy8v>c%B`uP<3_-4+*$;nF=t&(Cym^X1d~Nq<UFx1fat#mx!?fTjB3@6f9hiL^<z-I=?J;IDofUW+C%o5u?oBXD%xeF;h^C^u*p>=5={wb_+ZqgTP$PY0@mNjq%*rdU<F4e$NLQ<EPGmqXP!7tG<R|v6F_BhV66A2))@{Hsnlrrww0F*>exi8y&|)Xsdt!?cn&jb}lt``_-jE4=^p)!-ptYCpp*RMfJ6nLrNbuCN);s`;pWktzU+d=7W*ccHoLd|9;EVpFLKK!e%hDWa&gfjFZHLKa;oBJ2P4p!&ew?eY76N@z!(hEQ%Kkv#FF+*4VWk{fHlVOqfbdmO2243ZO?yzajJJHHL3$%9NS-G_8dQeefkIQtn_knjEmWL&wokw@zI-JJ;!}pcKKvJVR0*H3K4rUQm5m2fS_v}vWmv)lOH!h7BsLbsXQ4Q2|E3_sgGb0Pp-z|*hJYb2QJ(J*#w1{;k@_*_OeOJ^mpx&8{wu(elG;jnFfg(hV2~D|8`750*M>JwE<qm$V}2^o)jw7vo$yCEL)gq)ur%vtfe04r1yfGiqz6F6C@BCoM<*-x3OWRFz$sK~IPLZw6Rv4M@6^533$}w=hrSHFkY*?pA`$5!+FiD7daJV9QEfR2YTX$uRI->Pd0CCCF`W2F^}ElEVNKJ%w=3{O2ynm;mUW%~(CaVZ1Lr6KVCe()N)IH1N#T<zP>7PB#AMT~$cJt`NW@GSpEo{CMVT(Ncf)~22YChz@8l|@Aqs$omsn7lNm!)Ij}w6|xFzAVZVg`0k^#6xD9u<!JkBR?kfvO6cmHX5G<$J>6N$+^!Xbcc9sdk68>iB0kHiLNaV@Jr@Hu-fxM(ol`Ol)JJ@78>v>YRJwhg4HKoNt&M2@gf0ofy;{CdEFHc#<KZRQY9z`29qq5?!$_L(=ZsMeVOT+WrZW?0~X{u1F$a4R)-?N840c+_!+pcItf`XIgm4zTo^cKi(#f#xFaj0SxdZyW`iS0Wv>sJbH4$nHT&(H;8XY#7+X4d2~OiXO1TcrOM)1vMo#4Y9A4qZ$rIF)6tST(pbF{p7SFl0{C~OR2ZeB2er0M{VfPd47Dl1JG=Z6M!6ij<;aurSFo0+g%&KjLCxcR&vd6Xk*<NC!n?+>q0(ipf##Kl)zJ2G|xnKwS($u`KYJH+;IJKX2iy)-*TQ*_9y8$wRH*@>4lX|WQ1ELmk@G|=8=zkA{^ia&MTQ$x%wJ1eh{7KmSF-;Of(1?!W=G=SKv(QNmP#iuFEkLFHpq8v>xx5Z)p_JO?E(DW#ilA-!}_8{ri&S7Xtg`I&BGS+xu@|zBGGkn6KS)5qp&S^`G)0V}rTM2;=0Ev`2#rz7pzP=m2L{$^B8rJ=!IW@HiK;7Y{{JIZqaTLISz!;N#nLBjQi@_E#JQ_&5<uNEW(0(8CJs1W{{ZCqgIw&0mEhY``%rj92D$(>uGjlJ(UK4>+`0&K=31$-4QO>YJ;7JnD{H?IPAtk$Q-Tv}&`g3s)6|l*0%}p_BezRgt(JPbY8|*4!HDwT^2a@fse-zK2nQA<7?=EouR&O)*l;##i2h-(A47^Y{^$mw<>9TINzM(-4;1Jpk8v(Q&1r)(l7Y2?=NJv!GA%n&w0?@{TQW$~2q~KQHaa^Dl)EVtZzILA?H6a~stYe3<LE9u%hlB#E7gT+rV=<R%wOh8sZD-f9#D28&?l7Hv|Ox<-QWVt1t59NDJ*VE!R~1)bc@j3!`m>E@Xz$JXQU9xAoj6Q2?#6l0i3Nz9~q0Fzr}Jt~T*MM_+SO^?cHKO`-Tqa-<;q{zA{tF#pKK@fBTo7f%VQm+{$ti&dfJ?E%d^1Vq047?DknMUT!MGq=xSUG~U5xfes01efGDUNV+2&TuhQhDs8T=WSyTkX9wM%i6s+vgDT;K~?<;3A*@NP2LG`+(`D$U-O=`AFe1-3V@|9tB&j3@<wflbU^PG(oVM33hSDTV&WmQwz7ia!QcWNZ9}v*=!Ep>@Q6w9H~GYA<x(qw-g62zBqMV3Vj<HCVxzE5ss{T7}XuC9i;X}su7C~MC0TxI8+?E3^)t8m1{zzz=8`|&Nh^cN6hQd*>!jjC?bj^^AKg$lqgRC6LdJSfX;d&NmoEie<}=Tq68oU(wp_JO<aS85yzo#iKwmVGJUY$%4{M_xQ0|-@!TfmyQJG8qW2D&Vw{PPkk9@P5A!;0H9q;igXD=(QXuURb#J!*O$|hAxitRih#%rZ_ZuK$ViJOHV|${o-Kd~B!uFONB2h3R>KgJ;Hp_$o4*+Ww&v`b(!q$Q2=HF+-vV165Y5c(`lG_aaRufjUrq?uJE48=6xwn1Od@lt%t7txApQnL-y#S*;A69G<6;=Sg?xqsUPiCf@3vc_L8bME;+X&^aE(Tt9&8&iZ6@8cRWzj}^?>sgcPFs#Ntc0KdAvKET8d)HU4@;3H6~{f=QB46mUIA~~c_T~I;es<8E)W~eU!%lRgALsXkFLr_n6j?FeOveNo#>^k%)u%Zz!EY1q#6-Dai=J1-QyZpWA41RIUC)bcxxBV1m$3XQ*vK_Y4s1SOG%a=jox)J==y5tO_?bmfo*+r?@L%#N%aGgc!(ntg*_uHpf%-S{$1O)OTWg-Q<j$x4H>fiVUcjB9k`$My)}ETqm8A?7M?6N$bemwDk0PX?93K)Fov%2W9sYBfhs%3o-^ml&DWR_p=?ZQ2X11ZdQ1||32wn^h4A|9(RtK?wOrU-Mm{CSpRJH3dZ)Q2r+*MT&|-9Kb`gD?hQ%8Q=Ufa+F;;vnc^de&+k_Yjt(jNsE+`n7Z+LoarQ#xQ&x*_2O5*<C`9F2MAOO&k+`ZK*RK0^j5-%5`6r)OE^@vYyo=dgKUWhRCsN_etZXD9DI9Bt2>)*@_LSP;3C#!C5R3dqGCnu~FfZPX>by-lMQ<V%y?u^0g!IV2liJU}*QCa1?WO*CU$Xd;;DLhx%4x(KVgSrVvJ`LtzY(8!b7NrgC4BB-K3LIs-)bevKV}Qgz?Xjdpndeq^9+WxXMw{4mcCnKfk_}9*`QH44d@Oxrn2VPqA8ubCuv?s?`h9(Ll*>f!@gy^Erg(%Zd7e8))R=O-VyFYj^oE4?!3U*`^bGWM`!Ro!aeid@&KzpRon>F(0@jJapS@Q$!&I^1bVl2H1!!LC6gd(X3RHIkE1oP*@+Oae@Ceo?HN4(|_ZQwLK*&XOFd!*i!SW#-4D#Xmn}WemNki8f2+D+o5}B$pMjSSQfaF_@B}uYrw1~44s9inS1q!>{YU>8uh^1|cAR|RAXoV=i*(H^MD6ksG0hL9+usElys0%O#|8r_jaqn|1(z-TUQpf%mf6+p*DTq@qf<O!sL$i5-7O;ZAF1(dFDkkfeB6U^-FJ20#YiKm$ej5UzKX5p@6eG|bhksO5Dl%XP0+YfF*{qiyr1B!*Ln5iOkS6<TUq3UH)%Aid;kA3(+p;5D3qzXXZqL<-;(SW^?GXGG5SQ^-j>}~j$>T1R;s%CM<&dh=1BjIcamdmVS{40AwFd;PR>@mRN(RFav{IVZPsGXO0+AfAlHE|_rR{Yf4SvNgi2&p~gbZlcEeGEt1u7W{#kFh|id9~jf-v2dt6#6b?|FbOkucw2kF~>kb~$$`NzAEJgOWSOtPsm!PYMm3IHZpfR5JL%Qz&|)cx0NJ1-1<?zlcJg9RnXnq>GMkoI-YNHErv|)|({y=C&>Cwwf6v<MrBLe%F3m0Dki5C}4TbvDX?zwYxRvcxRLaXjFnsQFgc_W|-{skeLd<m{$ixI{dDCA2hPZn5E6CI?|h^n{!R%u?&QiB0aucI{+LIhK2mZMfd^9i0;1YO*e9W(n0+8>!WGkU`Aur{Ts4Tg$kpiPOuJDqX%kOEb9(F<zDUvbws;QJPWL6NxNnU2_fp@8o>oEu@6f$L+D^=?lGIH6arcBo_`bP5aAe>uDA}yQ6#o1jAe#cn_qDeBu=u}PFO^?Dju<Fy;EQ2f6FgbO$82tO@RY5!ya=4@~p2OAap5Wzz(XCV0xqVWRmTW$%3MJ>*<jD_}`l<*hxMBU^Xtilu2{YGC*bw1Q9UePyVGIiOxQp$>J?~LzV>%yn7lf>`o%;Av3zJL0^PJ5ODa+R4R#Dpz@ufJxJM9YZk`0P-L=1Lg7CX*cL&CoVXIAfFvjO=uu8=A9G?QXI&@g`*bA|7<m)%Yjii!OheXsprI>{bf08IMo6~W6vQUq>YRY^Ej~;neaOhKc2q(Hmm-3Sy<2f5DY{X|x`Z@cNVIZ(rlk*|hU83X;4D*0CzN8ko=8!0MQ?=}NK{cuZr;rRiAU@|sQ;*n*F|2+BMz!PXXpzo>bfbHMX7^Nfao}eJ=A2x*qE>J*ntr^Kn(%qR(xPB9?jIPZcKk+7J&44G<PdnM%45YWZei6{FK%Q*DZ-;uz-@>fl8bAG#Lv4>a#SdPt@n`pRXAXHw_ll`6P2Sbq^#Bw=*>QUFfg{G(yK(USLODAWK-N%qm~xe}E!qwh`o~NA=tJ$MKdKS$Zc0x$6*Z2Y#GnB`Gp8=C!@;WHV{Py5b8<CA{`$QHi=+CLEQi1bUA+RKZTK;(uSIRpEYZo_lZf+4w~Wi+lEV7iD`(YjA*7YhFlC<(AOg**(f6Expcx5MW@E9bj=XPuOWu-;oDA8-`d1cz#W>FvS?9%+((MlfNr0Gj3XDO5Ql>cL(+EvG|T;J54y$6jvEG=T00rEv>MJtPZvdg`&EvgJQiXo;KHuozk^ykPtYvu1twr!csw1S~Qk=a-&}0zG&~MVAaoEX*nebUCPfDb;d)%fiPY1SQe>fZ<2W9+gI^e&?dwaE9;>%#44n_tkYu^evXsv1?=beG0%MpF1+3B;jpBp=EK}7pyjr<rrc%|(Q<#`Xi*u)yGZI1s<$LIsCX(_PLW(tQqc5BT0n0%cY4ABW$?MdiAZ+@N7j%;n)gu==|V*d)TSb3|38XHvoVaD`8XGiXw|go1v@x!YX;dMczNFV(u5T2iKdULs+iQJ^wO6^07cYbz)Zv(RhqDNFu(r$|Fo4Kvp$xIpDH^wtrKTIQ9<Z}n{?<^8B`;p#?VhdvY`Y(dl{ix#ta;?;eoD(HL^SQ4wjFFirvnPp!8>CPRHj4s0}yW#Gc6)lVqD(khySGB4F>jnlMlo-hb$akhrDio6ufV>BKyhPPg&sL7(|mfGyeoyl<_eq@B6F1t?Wx;;8qD*}ksrdA^I|I`{#9nSF>9S!kq0i!xxxH8rw!fe-U-Lgs6l+dRL5_NolLA_FXSw~=5<XMu&CLL~PZQ|n+KSQW}oK35sOjeyX3@g6%Y8qCg@mcmTG9p=x+FvEsTMEQXa3^7vUsyx`zsOZl6=r~#Vc-?QdptlmsSCSUd_Ba{1Z6(D;8)SatRQ(=8_~SqC9$b98`$l|)Z=0EUHE_Yw!QRY;dTwYyKl8kg>Te~m6kcIFJ^*xkx)u!v8vAQ=%mk8O(9=;k?lh>xKMHnTPjObnsDFaLR=QsDP*Efc_7|<KWGKasx=4Crw+)Wn1>vw|Wb$}$6d6AB-v9uYEsf*Rn)6e25zhmnhEAjG3O|50p4FbuiZ8}G9ExZ7XH5(btakKYK=;Xc&`4X>t@L=y92^LTB4tLRGFumz1+s%OJ!P8Yc5;NnOdRZ{%bqu%+dJ(FLh#2jhX^;s_b%(V{F@QNrhQK8ghLFno;)W%{M`aJ1J*}GUY9b3=b(=iw*UndMv&?*$o_tfeC*B(Kam`^9Ah+{-`!HI4iP32#?jQr#3K?-rpUFojm#XP21c-zCmob}9O1=N;ZbL**D3HXgn9iNAtLvB7?eYcK)NG9%OA62rNkag)$IV5kx9g;9t7;OG7f%040+x&BzEB6Rsn6e@M)C;CF0vH_8k;JHAH5drmtM3vJf;-|IP@?``0=qF6G@lL25<geSC*w$$QqgO()CNn9KRsXt$05MK=|eiNiphbjLySsHF|l%Q2aFjz#~-m$U0DWDa8vukQK8y4Elg?K;n4y9Nrk?vP;AT3J#{ss_amGC^w#;JL9NAi0Vh>KofCRo+(3e%oGxLtuEy?NK_~#{M0UEdb>8Ap&Uuv^}+>7gBt@n3cEs%3U33Z+o|TkM65;rIpF`3Yq&kH|1Z?L`DT0Xz8h6INXd<E5Uuz5R`Q$Bb+6Zk0Al1n+bIovyFs#c$}Y0nDbI-r{;W9<H3_#d(TOKEYlCliABX>#p8hhPPOeQ$}K$$t7jt1#I%^XClY=zy5yu!)$Q`tOwrs4`YS-%o8sIrb~q6usHMz%3Q&zY0?Cf?&IRq9YeX47fl0{uWb0^<h;8lQSB^=EiggL)PGQpq0%LFzq;sSVVD_(GIYcXIu^xLn>GLAtH)Oss`1kGpUyo*vXh7~f8sh=6h}GO0<YOnv@+#&o9TO_dx9ys%q{*x7k-xiL!>`#I<^vQ1TbZI;@vjGCXpzCm%^*<=B=>gX*iE;N{NW2>@H{ItM%s+piG9bnP)PG(AV=N2#8~pe8_A-CLS}8;OR6eZ+uO@V-cr>0)LA1Rn`fub>5wLY7Si~pHBjTL4ik#!h>Uj@%b?vot(T6yggVu_f8(^x^l&c98ATkoHjLvxcs<7SFu0YY*YAwkGs7J_9O}!!|N2xM6IMP48RCtU6=X%OL2~tHEn0i1-Yrg)zq)Fc5yaaUO-~dDbAH9I2T=U7f&CIPGmVL8T)B(;ELe_@ukdn1MWP-ZEAk_$!-WWNcuJzJZE~y?5-fQ2&;geV0Rx5Q)t&0j|GY*sX<L-S>+wHb8kOjE?2I>sU2LB=)7yKD7|?a8pFYVU8gLHh5{eptRoL1G+USlMq3oaryIHTJE+@MQt1Jpb<O5LxfmPm8T^8ihcB;Z*n+B9|zjO+3oi+p;Ej5PyOuew6kN+;<=ghZt(0qVl{$pJO2`MkQ2ay7B&vhfJjG_)}29`R1>QWrsnuw|Zq{jO9e|zi59CH4@atv)pprdldHVi!kESw3S@e#GVi!ek0(I+pEbmK%rlklG@cSr6LhNJ0z<jnzen7j32gpnyq;O@xOT6w{>d*Qb@4|NW@cTbi1Ae56q(b<2&{WmbxEzCC@Yc7zy+o5DYb(*m5mh`z>T4mOxS#eqK=qVt;JGlX}GV3&%7Y5{L%9J@x8`RWyhxMS7N@+)PYbS1xh4M;<-L;9#sWLtCVBKx`svg_v?U`O)QO8z5`lV&6y^Y=aCTgE%@!kfOApCC8Mn0GXv75y1o7$;jY1LZcG}NnMV0-Xh)3j}S@?1bBnh$2_u~B<n@c2Zi5;dyq;-(sP0(ARCC&zsZ8Qj9aZ*s35^-a6^ZNpGG3Nzj%9)Z`jbi*OooLs4<2z>0|Rx!UZ=%96|)1bqtC=V@&(6`?ZLc$KcJm2jY6&9E_>rDPB6Z2nTux_5l1Zgc<rHf)T^t2y|yo5*(jnKrN@XB{IhZO?{$xX2n^9?YI40o6HpL(Hax>uI1`Mb_~nj^X|R?1`6<!n)A$_SgUMT~q=PE*n5R+&LYAwc5Z%^=)YK`A7nM{clMw9?frl;I?69{u*|<~g24fAdteovc7{6>M;`gGgZJXdAiCNj@Z<-HkL4yKC@babF91%Y5GUru*>`PB0e>XVkdLFnU7-uLR_;+!?k+#+5$dbIbx%(z=6^+-M8KI<U8QwV5Jr)aCC{Ju@&A$+&-P0ZAo^BmEUFM`0~ToG8w#Iv%hah4{b@t@`k$F~`1A{;`dmB`L^kM((t0!~qM3&_U#hYX!k@jOrnfFyOJxVQWMV8SOljMsxlo+K}u{WiPZu_GTlPK|E9%UcCshL2#so8#^IRh9ekAvMDQVx}py+zy#k=&&_<7DU<P(A=C1}HhQFoRie}?iTF~kM9FFZh0yg%s0Wm+5Cd}ciz`Fl(99rMd#U#yP|^(h!A6gTir+q_d#`eNN<~<@x>t91D-NQlko75ttfYN~aEy%g#L;xL$yjb`p!$%zArx>1Lp=fhFO}-VovDtVt4UxXPXF`dnUuG19|?)>iqx1GG^p_SdX?4)D`ELpqkY0g{F>AXJJ;WPV2S<E#iEn5^_q+??72S8hxFrYVsv_87)Qill`(Z9#?~Qxex2=KTLnA*oep}^k)jSl>#PcuDIMF3caQ7TFi4ICCrHV2vYfcUp3=Xbf@18+-Ux9akoSL_hrNJA|M|2aGEXKtgv;h`_HimU^LcOPQ4^F{#04^lFFq3MN%RYEGUs)*W=y1%JCH+o8r|O6WHMJp{HVnG>JlN{nCyU9q-$Va<9p|o2t+y=Cp8sA9S#i)O1c~SQt4-$y$PJsbQ4HO<-s5qv5R5eZPSOv?xw4Y269SXvMXj58^n@$P-IY>O!<UMRuhm`v3O~B5=XUl%l>*9IQ|54KsXK%K|9`mFYO5<mM#2AlWN|CM|mi1Xgey3NCdi}ikO>%h&?=}#hT26Kjz{5o6!9%>9e2Z6<NsBM2$@58)fYVoT{7|M$Ct_pPIUn@^k=lw1LDZeZUM<mu7@7Y5gDy?1yjsR9PFm1k<D1;Ok$5gg@MbXfrZ=BfHlSq*wOp)6<}2?zu<hIiXveg-zYKn#=K@Mbi*Mbpi*p8A4}dV^ko9QBABJPShQtwVdnQ5tiFgXyPNjqbFm@40(>b2-NMi;opOQZrE8<cm1~$W4BXS<DIafKJV7?H&)dI{9jESk=R6#lInL?)wc_Mde~mB%udun_3?TE907$GiLF>bp=kSTMr)W58Rh29hP9p$BLfI)q){?PlrO7*kI|{+QKe64EA^wJqK~VGg5p{}46?xO<iltgoRbyEsm(GqGld_7a{aR(yV!Ufu*_gMP{E6TcDbj186pe>UghC%<j=_=$y)62R*Nd-JLw+MjA88w3S!g|pzZwICC5<F&EMoHJ=Dg4g5FVF<US!;z_g*3t$RaJhXg&-d<U>2Y{+pY!5W=IvRdaX-y<<L@}dX(?P5h$)(9MuIts{V_93zL&A)E|whtEe9-%B;WNilRdN8@eAY_y{*>i^h2L#Y;GL=S5VsNGFt8t!*tN+}Fi{W{*jbil~g)fy(kjPd~Gu>J_f9`T4Ma?|9fll6OlM|1GxdE9S`Lzqs57)^|BOjA5l8agWO~}0t0)m&yxR0J>`xUc$n}TYB_I;;u2p~RuHS1^-2N+pbQ}fCN!-8yAf|B(hbNVIzV>ZhF4J&^Glo-iuBR*5KD4ugL-@TOs->61vlt;U$xXlWCa+_mXT?^(rX{p3iBPXWS2;A@m_3FNt<3kW)4(YDNLn`ZWO0a3f(n3B{WzK!!AV}5`SY#+_q}l84EZegD?vUHSVJT*%3nU7Aowc~&Csoe4-pkzM>_h*H$fOEFKNu7-Rosh`LXhQZ@1m+6i$UX{2KwOXJSS8KLuJ~fTJc!~=Xi&g!ywaeWplei4yQOrMu!?LhyKJmYVRf|XKtil1j*=AQ#3y)YZ)Z90g8uE7&|a;(+0r6z`*Ppr3FQm%Rmd_@%m>Q-v7a$Jxpsm(SgQ}7P#+W#&1aLvb#6!Olg~vr0B0V2m>`zRE7b80b&6bktkdGbWid<IGdYst+gV7rqG3n!3L^`h%lhPvty;Y7-3s(-z$~%p58GSr9x3<(-LC)y-*5G?z!WFyKEl4QPMVTQU-@@k>J!4e+<3KPVTXL82gfkc|I!k*p|dPf*2VrfH-h4Wvjwk<4=r^T_hzf3Vmp>;ECX;Ie2hTAYJ<OfPRJGL+vOu+4P4{)E_>f34cDHk82g4Ii)}cLqsc8X$W!b+IV)GWP~InV?qlFi9G5^w4UgKg>}5WRpkzx+JO1=FPju$*u^Hc(zy!SSe|=B*s7yl@}z08$g`E&4cB#Ni|U}^piT6tZoN7D*0CMD>v=EZLx@);!RF0hHV_p=Gv+36Fh_OS+7hZ!H6ejNn>XaibL-u@ZcB>m$Yxz=M3rOqX3CL&CQv{Ep`@0SaFupZD2^$e16^6yX)m5hiN&te*6q!jaQLVNB3wQyx>*|m%duQ&)abznUubM#k`Z<=P8?`3&~;-$LyeYMLZ(*J#3rmEyGlJe4(yywGAg?&2dg2D%|p$L*HIL9QQR`7NmRAt5J&@8zR;-DZibtt%1(<bTtk*=K_~?r8z2qlTxdZ52cv9~Q}|f^@S@b2I$xW*lKgSQ5$D}KRqx7TtE`B~WIxpDYhD0_*xb;l9hEY>EfDH~@;;i6HC&wJr%1}$aFC2>Fkr<A6aW}NBqCCwVt@w=lujG14Z9O#Y}d0ltW?gXW;E{9g#q&<THI^2SZ75tnxjZELPj!ma^Yku*O6NB@cKyF2?TPrLB~@|7-;xUEMWu0#3kU#G6#e|p-l~OKDB;4wR%{HNXX=P@Zs=h!=1^6M*V114}02$M%{I`R`jTBPs>$Le6JnGTUqyRfsF#K$Ds(CX7i8w-<nxgLY+dErK;ZFnR7T3h<{^i!>7OJ?cW~V`}$g|93t+ErDYu}6WOj;U2>0QnRAp9X$CgZjb`%s&-t7>gY<nB>FJ)Iri9yGL%M582z39TbNVyN_kQo~{QcD`vTBJ4?G8>cn#^>D4hckVxv%{`XV53SQ0ZA395eLfk@{h*XRVj8+h;W1ja^O`+x0T5m~&p)roRu8cZqYtn7OokiTQ^G+`AYlCgVTn1Y!!%##}IOj*w7I%+RU9j8waEPG{)uCC`dYzVzVlHtFR;F&a9fCO-KdM%t-1aBQg9Gc!#)iXf%%%h=Ab&G}3}#LN`>;#An;`+u_CCC$*+62h0wO$hnL_xc-^KchQ*Z@%dhoDJQbsXqs$OBf&XbB0Y?iUI-*7F43g^#3w7{f$0Lmfo*lbaoFnUR*wm&py39Hb>{gG}p8F1kzvG`3!^u-vl4yR2w&==o2cEf5(faGY&&X6@l84IIYUQ8Pjc?D4po8#eBcBD}jAQu+5#%Oy5Eop-!fCm2#c2B23rQhihtC{-^&&r_S={4f%GZ17q8WxGt{<bs>ga48m>;rQB+Zg{!ntx2ILPmN@DX`=Wi*xkycDwL-K8YJiFofJ-dJT~8MuyXpEt3KQ@tEPhTA<*FsaA@g+M!dCnoL@}6_tINY=U9F(byXL_yXR-~dV+<S`*poNwa`p*4Cu+|2dmde^ChG}to!xx*CFYyOW?S}wix>hrRK-wzi@2KGnPzYFwsd4qpk+|qEE2A~(p=S52N=|GGeSth7qnr6JE4S|k?%s_dDHgs7y=r|>#x1|R4zB<eiu?Z1j6=QH|gYyF5BJvtP)^P+QB@YKlj*+9{pr<k2|C|r9*F&x;uQdw|%}p!}u9ZCgU;gFMDNrikWa~<imOK3+6Imq_RQxb<CVF_WQ+PE(E@Hzt?#5Zi+jJ5G|s+Xci#29Ed3Xq{nY+O1b~d*gg_v@qL4`SISF9V!B2Ak>-DYvq$B<&u1|RDdx3H_q5UH>^z}tue-ZJ*-<v{*8a^s48G}d_QZgAo-3>3UO`^1JbHU?G?Rp=1bBHqn*eh#02mx7lSyO}c{ohNFpv+#!3kALk3_^sH6B*+AOi^o#uzCO5C9ng01yDlm;W%)^p0YMugqV}s&{F9JF;CCJf?2oxyA=tUkjPX!^xZ^qe|lO2?*Ch1CUwDkXl6}yl_ixf@!5Ml5--cQul`E#5Yl89^R{?vp3;Heif~Jxy>6v3*Jlx@2K%Ng94I^8;$ZhWWqY`^!Fe?`fMvHkWB%Bv#@(f^tZ*r-j_bjAt-LQj<z}Tbdd2v=N*XL0q{O--bekJ0~m-YAcAQw@YRixo`xM|1^wt7nm3RrXV(!;{0=ge#&**ZDxL+z_J+u#xvyrvSGX1=gTt`zO(Y`_a=%j_jDuyobLSLOJEXlfp5P~?l2xe4aDofEP1)$a<d39>lVOl_z5X%`Xi7k*g}@?e44LI>XRbS=c@<=UitL(!#7*N6jd+_KRh`f{rqA3WA>?`@UnY#?PNJ>TQz++c-uxNn`)qFwntp*=(%6i@6_tMqf?%aWP?mtM4=rqUn}Jp<JBu3ZraufN=x>3S!TFhva7ZbGa1=5NR7o_M{TU6MhwpcSIR<!8o`H^}BHA%Ag(VePP+0sQjE`pycc|N6-7se_QOw>V)@lgt;4o184tNG{$CPM)-ZEOr%i}dMlg&i@X;&&_4al>l-v|=6l$Z|Ej*OfWt{3lySbYo3{s2v`GKYcnMa`?nO3(@l_f8?s;j)*!P&AYUk-H^@uL`0JtRLqyjaKK?40?RlO2dnrh7-kAcPT)%75~~U#<3lD1pJyR?9R3miAncK#X17W@y2_wAWWWFy2#JuPccbT5gs=Q?<!Wt9_TKjuLs?T!%`ptegL`I>nG1{dmLm}-X=UqaQeX!UcHy6vrNIdR99wNMw_p>KKSOU!~~hS4Q(Q1xL&PQ#^QltutY{lY#Z`k`Qnc?1K>Iwl3VYz*6S^p;#B-b&F-dQ$jSE#B*s~xVy(23G6l<oCNA65fP8z54^uZB@;M$iXAzujGj3g2#vG;tgZzhB*EB#*r%dx@=;K90ex&Fb)`r><UtWhvr9XcZ^b0t0eIRx@8H6bsq#)@M3?e&&2H>Z=PN9{lO<kYlcWs|V_j~@-wJW)4>POlynd5G^2Xuh;qdmn!)NaMTdc`vHS2Qb8e1)YN3QQfLqyKf!FF;pFvN}nAau`lEuYs@=6@;3es|r@nc7?R)K}p<%9Cn%b0<(YMq>;NkC{?X`R{|XU6jczZhaMA<pG-3WAuz~*&yL0zMP1T(3sm!KY^>*A0<A_`LkgcxUU@}ZD~T|YJq!Rbb=sWVE)GO@-_EopRk@3*roWK86(R`Cji>Jd-gM@h<n!m~fGt<<7e81xM;Ei2{N)*JQngU>!bb@#&)SWY_z*GJ_xd&0kb>3ulo&EDxK#SozL+Q3=E%3KMbe+Qv@t)1uX|_>z_EfV>{koHy<R^7RQXV{WPcw<J3LTIqYf5td6>QohJVI^7Lx;IMn8K?=ht3}&C+Q*zp@D6-~bJc?vIp07za{<vK7R<DIX|1|6_9(b`50I2nO_$EW@MuhR+XFsdVZh_~>wU#lu!a(Zfg&wQB~{+a@Gp=V84ArzRiP_guAUPyew+JF%05VQ1O!*fI(TgVqHVUt8FYydIX3z|e1z8pFZeO50n|%%fOaj~aU%i0L!?U=B95c_I7a(~oTsKk#iksWE#Sa6dfyHh5ZHcTh&DHcB8^;3g!KgapZg`x@I*wlD_D%pKMW3<16@TYH+?0vh?JdP)JEzd<?ORj7Td<={P2f#aZfx-jZk`=>ADarJW{k(>oSb`R?Zo+b+RS7l8_1tA{Hlz9>7-_Q*X$K2+htik%$$sd?gyTT0FF7>Tu3;yrG5IkSC*%cPdXL|s;P7r7@hPr^<ZoRx0XhJatbFKt)T|f73xNzjPMocwBRRE&FIB9n0r<1R^N^R0;TtjuuZLu{L&Il_xcy{=(PxQaD-1YONZI|x134cOI@2wO>A@q$I)?WkwG;_q6wqct9k4iDyq`kPubt?$A!Ab(%fkvCKy67iIvo0L`R_fYR^cvbZ0%Zj!@J~rgi?iTp5>F4@9hkIn!M^6OBgM_BaNT>3FGQ#}&s8jyT;HcB^h`_+PBe+@-jj3y0U04)PmAxZQdC{4J{W9M_?B*XeKPDO+uQ`Xk<_D@GCpug7W(8(J7w=jfjR2i7RZYSJgrS#woJW^4;g7F9qhNPGeTBfoDyW2g&Zi$Q(+3OySaeV04A~xM=&X{ZH8m28{$)vUhXfrEYozu@%`&x6lZX*SkuFGi{lz;THKo83Mqsqrj_I~CH>3LE)s$Za;7UGZ5&qSv?r?|MB|F{ViFbR*y`xHtW)I`msc{Tkh@*lc905#AJp^nAE(K|Ze=D4B8vV<BEt7PeWt?Bdk)Gjfl68aq}AsHY8zLKYke<CjWKpD1$Upygu~Jw+{VSbxIOh{fn6o)j<a!&bIUFgl~q$71GS5+bt4@0@7QG}4cI^3fwtnQZe<C@^0g^oIvv!zx1~5v!*bc+l29uGA498Jsst42R)tZqaNnF&PcGWt*+;_jzS?hkBqsgUm~a+gH!Sr{3zAJ4CUn$69s<!snt~^_REq;YI*5PW5%ud3Om@FnzQ)U<^x*{bv8dGw=YQU0H*WA@*m{O5rHrX57)iQ9wi1$hyTUHgPxnct#O1L&gB>~w9^m6!p%gOpTMKzue-qMOvEKRnio4p9EkX_ZVxk3wDK-kJ8aK-sbtDn}iODqW83tgs2@9}k4WO&$Q*x^fPryanX(Gmc;KvBUsKsPCU&p0}mFqo_x04JA<St~A?g?ewqc@Br1{h59QbD`nEn)S7PM<&~4Iw48XC@|tLC9Z3=9Km!0tVBziF`NV{zj1hqZ?&{dr)yl3wOf@u9eybUy{onp3FcSf#?o0ivR~wPJ!V{L}I#V0Z@%JdcnkC{8gi>nHJU6G<Z24TzhL*MV&V8`^+6gX@tbxI-;-Ok$RM+-w1nv1=!DzV!JFw;11TxfXjMZOwW^&JK46g9x>rhvV%b&VaiMsw~e{H2b_!{u})y|NW8`V8ctuMOYi;+q5hg~glw;$`KOyS;1QXo4=!QeodG}Qfc?Lv#1<k!^>a@LLpPA924?~3jDXxRxI&=aI3jb5{vyIk@*pT7V~@qRZL+T4+LG_j(0Npsh-;Zcz2Az?<nD0YO+<Q>Sk`2agv)8ioa(Z{4FlG&5apG?X|2pJ?lq$YPE9h|M~AJbmE=be<G0CNgjUMnmqYr7*yB4cq<G1ybCU`p2xMU+OXw<jBptEaF@1r(woejrjm!quN%#@&x`oRVfs&>zA)LaFXlGa!J=OGOZf5pq9bHJ|kn*+fTy@84DLg?b&w6j@)#bDmD8ED_0Ze{wp9a@P@D_>uy1DJBaXc@)KM2G#vS{}`VuZR;r<ISygkc%`36Hp4&AOu62=VVsIC*(6JIk!^Hv|1&T1z${5-_BkxSq<tE2V1B9FCr%%qrg;bb{Tn$towo<V_hmosCMo_9UVBHo3#RP<Ld70YPXjx@G)?D*plff#9nFe94mB-c2-KKP*OkmQ&oyl4Y=i(JDrUyEb~%f}mfpV#+4`!*~7v_G`UVCaSM`Hg}<Yq$Hlu(|zj6Wg5JMw98~`m1svWa{@x!R~8B*IdzR;e6|(PRdAM!V+N+J<u6STFRn#HrhyHy(Y{)Plc*(i4USwsVtEuDQ!WZc5h`hx1G5gqkQjk7)WWv<6b|471#()<PP{k5P||qloZKK>055O$;#{I%v@Ua5hj)xQ2S*vPcn}7fNm4)vlgA>FN=~sd1u6Z9;Um0hho_~U5x91<yu>oPO|^|R4I*z{gV?BjmcjIO>m59()p|%$M3Dluh?cgr2^2fCtXL0$6r<BBv563XGe|6ZNv&!a*cwgp*~@^^Ua?ueh*jJ~b;FC}AqF4g_WVN#CX1W)If^J=2m`lV(qJ&}@TkilW}K{4?w8TBATx`~U6dvK7xj)rcRJpJWAkQjT3RFdfQvGGlc7y4II#3@<@&j<N?*`c3}-WV6n}x5D2KR|a)c6aKFN@K9kHu>Uwb1IYq4{!zX0Z<PJlKC-_b<>Q}#-o9zLBuD10i~ZkYW%rBUBe!5R>~K(y1LzduY?BJi_c)={R<?ZEj`kOE2eEDrb>&Uy$ffxfNpDm|-{YoJbkh`Nq>skGl%0;DsPU_Cm&N-&ishd3lC1kNU{{paqjgAb~t3~(NjW@qn`iK7fV#-tV$`T4jC*MvG`uipN+oE^>f@eJ{Hy_GC#!!`7p@o59mh_AZ+)*w5z3dG8Dw|phF$4t?N91oY#h1L(8uT~@<ZAQRX-?w!^WKr49_`i9s;FnL?))2KGdZspohi5F8>hQ=&htCgm-ss+#e=^e~by7x&AH2Ol1!ZEDFln074M>oKzffkxAP|VlFT0l^>(j>GNhK$?(|n|0DHZJr+%B4W*w?MEhqhH;EoGmKWPvnjiBr!Go#eHgOKmX*wQb)NwY{PM0f-4K@d~T@D)<&@z%{2O1BeC(e#viD(1vFEWNx`3wuLd<^l1-%>Q$hcRcsGIZ^50+vNCUUedQB8lIeBoSL^!sm2|H;xAtktzHkJ8Xr_Lo^%4nP;G<fs!Q0DEbE?NSKF^tn$JT75i;rs^8Qg+RK_PSAS59c;3x5qDk<KCSo(0$KA$L|5u%G>+zWZ=InMv*fRWOnkRR_b>m&J{9KY;>!urrKH-TP~jMqjvT^wk$c0&&Ve<)?WXQtd&X=9>^lkdij<ruoh?8pK}*KnxM!5UIzg7cNK_B8oFfu>8f#L)>9KL3y=KxHvP-8LcQgI7wqLTgC~iXh;R$)A$K=>D920{VhE+S_=_`QXLd4O>!Fo1!<6>l|K6qgNq#kkFwn)c@OIDKa`;WACJR;2X_+aX@E97)AQ^FD3m65pu+ww&>BA}!0xmC;$~#?5+ko!@-dpMI~KUxp=KUZtUBYKv6!+0NGP7!JbZMCk2LWYS7{ItXkaEcAT&@)z|qLo5B{+Gq*7eN?hKb{mMZP{HajX9E6GiZhM)825!Gl^_@C8D#df7Y13AVVu}*qQB?QxyAIj#O8+%Nt3bWiq(dodJu<RV_ZO8*`KwF+Y%n7)2iG$EFH)J$gzzNgxu5bNmay<h@d#CBmO-7s3CqvkywUDztjyE%*Lthpw1l=t$$DyUmNa#tUYPFIrfRwM9C!5>OF$~$7dEcRZ6P&E8D>3poF5<z=t<}$OxqM3Ta~-xLJEx4;HW}*2Jb?v#qxxKn{4**+bVn(bW>R?Zm>O!qbI&ye2%H1579$f6xC*}T9(j3!{xf67L^tmE!z*UJ_#i`xV=@%S<6KvMD~^ZeP{KQG9`@Vq0T?nw5e<gb2A5Vr(ne*;Ouq2h$_(fV8rvNfI>U_*`)LnYhS~V%?10bO;;Zf6e!26RB_DEW>plxcU$ve8SWnISS}LaTuR5F;1`z3$5j+s#A{ix323UIV@iMa@;&@EzU=+Hl8kbw+G)B(%0C!>ooQ&R2`)^I4DY7yE>xTZ|V(Is{=$r=s4#k7-hS9~uGhiF4N2b+oT}i<lILMG${WzE~c&H5aut2FO-`}}?V~p{44;!VRRK9=D1Q?{U6p??m+Ug&fgDeF0#Ahl%QSFK_Js86W%I>Ihq#j^cZG(abt9GImL!5==IvxD|ks{e_3>)d~4ni3?qq4;w!mjvDyQ9R2VU13G@CF{6C?lB`l#KTZDMOtF<s*oJWF@=w+AQ-|aIXJqsEw|C=@bw4Kz9>Y_0V^*o#o26euHs*`pT^PI}1x<Okwg4JBE)>p`n-^>P=(F^a`8EmtIaSf&*G3sb~D+!%r*PZkZiF;o{?qfnOE^jDM)^<CKUv0ayQGh}b{L9ZR3gOX!>65}6M$uZ9~Mw8HLNVVt=@{&k&RyPl}VQ(s!{4=;U-hPE%zn@7_u;r+#bE{B_-{kR(Sp#m6~#kHd{)zk<$l8d7U)LM5WDIIJnsm~P&yjNNKBF~MH#=bI)?Q08w8Eogkmddlo<e1UU4YFA$H4$|U7d3Mp*>6!;B0NRm(oML1xfpI6VtJ2Es?arXBxah27ndLI<~~GOoe~x4Tc0$Zlx6FE{lTs|Xhr)9K}k>`n2-U4j3AACE97`zp@SjuVuFW2J$((UlIYk<ZLB=R&u|`qa7=p2)3+$A1Zw_k8Eu^@Jt6;a$IAjHF(g-*dxR6TFYyCXN0*-J@|X1RCcLOswnanY*Pw=p4lh=W3;F|M_biJ!%7rN`H@;2MUK{S*KEYD1m^R0r!Y>(VBBXo{ctu!qfJ)8@T$lndgfk6U1L9`&b5hQ#&>E4<9%zWA(?J*L55CR)_FvLo7-H{`PGcbYLzE2=aTcy+L@Dv>4r;%MpK_)u)LTqNP(vy(R}jrRYLFTp{E3t&D~V6{n_Uq@3*E4oLmBS82DMbA5JQ8G94@=!Pm$(Qbguw>na$rqU%CJlI)n+uP;L}T<7q=DoHdOWIj0Ix{zY|W;p>o+J@lx%OJ!8vu%iU+eln&LT<|dAS2L*iD3<caKYjsiHJ)S_0h6-6uxN1Be2R{K&DYK|5~X4>Xg>-=0N|wZoSt1Zo%zQZ;`hwCcu2-22*a;LQbY>u47=<F7ew8REiP5b;3D7x9hO-N$?dQ~-_mHB8*w+{``D9`{cx0|TB^ZDl7dSO6Y^h=#A8ar`VXh2Bn>O<{RZYNDXRW`4tCzogWKPErlkOplBO>*cNqc<#*F)$En0&5HsOpJRuc0GG(R}64~h>dinT7cEnl(+VG}~$sQR`#WXp5^I&`e@LBb59mgmW!;lN1R<MnQvi-oZ~Q+p(z+$+^Zg@cZSTXnrFj=c3qsMhZb%;Mtk%?P;(Z?%t_y&)VJSN(v&S`YSeuNLNAOc0Fd?NX>t(Pz%pE%Olp#i#-$i*Sqgcz@?Es0pu!1p<nW^D`gu%L(c!MiRfggLxCjK6I3>i8HyB6$$FTo!-!r-yTCvzq@KWMVre>u$Zr<p5Do}y{*^19l|o@2!z-Mis*}si=`JI2SK!)S||z_=0YuzSv$}gzNalwQjvYi#_mV`2qQqrYNo~s+SMCNM4n~X1GG-??wUDc6C_O_X9-5H0#kP(e`>|R?;U1$?)5pz6>3==dfS+I)c0|wMK4+dZ0+tAcRP0}j&$=Jg(?IUQ=kj}$fML^RWZ++=;#sH5d<)C*!}X|=-+TkL6ibI8&#W#DXpz3x22l5+u^CXHu1VVC17tzHM#*UaSZs3NnyF(<<iP=;DW6H9%%>Vn-<vNOF9z5(Rg^8b@qV_+Pw53N?W@?sY!pnetwSn;gJn1n-}!ZlEsWl0|s+7cBH#CSYmA#e;0i5>-Ir3vEUGG+GXjXYC8dpBuiqsZrrr*optK%Z5BkbCdbn;_VC?V8Md5N$w!6STW(_IGEQ?B07|SoWE3#d7iij(;8CX-B?J;`rz-n<aw!DsdfaOL^8=BIcL-+21!}c;92pEaz1|yk)Zjrd(m)xMUJ;0y`GukF4(&8lD<!yG(~JHiT5*oKb2TZDeia6qbL^WPWNJ<w-wun-<UaTgn>qvMXxUQRWv+t3vH<YPad~3Bd!lCJzEpm=3D<dwN^yCrIHpN5L#O=j7r4?Ot@M$eY>2A>jmT)3@J?$nqLAWQ5Fl~RL9ow5In2n+7@vSo0o-xi|HfT(Sv*+XKRtz1WXGl8QY@div0{5MS|WpftF|@-Nem?zl@AGVv9!S}x5pmo9Mh=4xZ#SmAiEc&7$B-KUVHQBnmjdwS=BCo<Tw}QIeA3fS5<J`&S0V$rp_6Bz;G#UkJ6bo8>Nx=je7oAzS89R>AoaUJm!0X;2rk%yf87cP?*TnIe+_I-?fTLJE*1l(kE17mW;;C9FBf?P8<zEofridk)`JXUi1v}wLMcsy7$BIR~wd~j}F{$7NGMxVR>T7sg@-2X_+c$2>M4c+zv^k9k<Ez@@0w>uRv}E<n`cdJKm78ZlM&rY9dRrewrc~P<}Wu3wy&FiY8pJ3WM?gmS69y`*+-}#-H|vmR{?ga)aztLe{*y7HnIMx2@k6iK!raE_he~UqUXlg9OgAaJ$og5=iT*3auy8UsL^#3bt0sSGGYB0Gu^fnhXVnm)y(0S>3SkyVR)MieV@AlKNAIs;P3MG@yEdiRAeeTV4j5JwnOvJ;15hMH7DUM&2{F89IYvgi7~p9s=dUNj3h$(D)fD*MlC~h2zq^JJ*OJPi7{UXsJc4sv6a_=Eh``5tv5N=!V~Lk(RXKl!lSgJvPqJut4x6;nT7Y=VE64m^x!nB!zX$`nI#e43cq>XH+2HKPQz-E1JJPp#QGGtO_QyQk=+iiY{;X0#~WX#IpZ?1l})7>!8cq9sgfu^?I95$Sox)R`ARY5MF;Znn&4>;bv(}48!*X&moOCyG+zO)AkZu#X_-zoMVIDbf+;MLq}o^WJh+P1t`3Wit@`K2spw}>-eJ|i2ZE<!3r^>63zj@S-_1mR=e;|X@?%vC|WywI#ISC(8G_*9wa^*N%7OTS@O8H{&Ws^QkUr4i$Jl)w<n_h^F%SlLwlGHBg8`l{3M{@4;&TL2Q){?S9VOLd>uDXU8N-vBfMm@b@`N*nXZr2w?O!hF22|MbPlV<r?5sRtg*1(z=}Pn`8wD!D9ccfBMPYxp-dD;9DzC@{*s+sXuyK7;9vk_5SO<W=HB@>%x>d@^gU=)1_mZ*K)?k$0g%u=J?p-AuypzR*Md~vy++^#JCS%Kb2Mz@23|t({b!xtoIJjUEG(cZ+Ir{c@8V<_nsf5l;SgGn@|F6a7HPNfYs(IGrc@{uiblty{W8s!O3y|lNHf&YxkrAdv)W5feRK6HNCPc?Id!^do`Y<$K0SWZHYg?tQ<a+EVvgk^132-VVOd5~cBXSMQ!G1d+y<>DVLL*S(x+=2AGA_6{C%>+dQgU7fkETW^&2qmCjda(HEWn9=gA-2hmW7S(RtG04uE=(baeqmo{i`R#qnK9Yjm~0fkpnt%Ka|D)uVYZe!U3;`C^hQ=)D7m3d<E_Ls5)ziXMdrge=U1!a74e!A6r$_(0PcrCmh2SP6{za#-c?N`p_cQ4vWbJN%ZQbtxIxgF@F5@#M2P8<^fr<$S9k_}<vAH-cu}#mv8G^<NanBMS3Wtf(#rh}z29sBwZ?{HP&>V-&BNB~eaF)d!-r$y{-Y0J?G*%jhw<j#Y^5YScGR<al#2qt8gBM4g@YRS`g}Va<r|&;wM!R)w|F)lP)B%^YctPyx1clHE6<U9&vF#wmDHp`6aB^pKw9SFygGKtEHQ@w?*IEHQYZ4`AOWqKN3dOPJD~>vhZOhHI+f?h9f2Sr$P_7su^|i{Fzeg1-H&PJL1nGQ*v81Gr*v$}JCyjWYOmKG}0y{;(A2DJA=etY(ruZLc;21zSJa72hgGiLN0GJ|cQ8h1&KL3vmjADQ-iThFuXXku-_Boz7i&rjF<PQ3ND=l@8O&O;As|BG3wdwgcrp3>>$~(L6z_QiHRaKg){|;bdkn{H5L#^}N7cNa^yFMX+yKzt6nEW%H1NB=;|O5{dd>jl}R*?<JzI6nn;j0y#D_Vr@MEH2JaFF9Rn3=BT5#vtdjxhUuOjPy9n8eyA=b%4U&G%*si4s3M50>|;w0RHWf@F<og`HA5!sGqXwy;>F?NaR1|-+A`tX<)i_Aa>S!zIgW;a%&euQ=3#{$nGfK(6fKjec_RcmA=x0$b_y1e8;LR>*A*KAyimo}iZFORf%q=Y{2$9r*SByb&)<(xJHNwDT|NX=!_DBJ&-+*aarjL^Z7poME0Rw<cPzH`n**^_WVj_ATreIgMO`73kn$(+$yzV_ESU8+9*+FTVB#koiPmuH`M_tXS<`kz#T1W%Xoijw%>Iyw;3^FN2ql#Kgz_6(%aAf=v~~GX=nc*(Z{5>9ZOAD)s!K{`Wdck{OG~7ptbq%^lC9)=0ahmc9|sI$8-x+dYjHq5b?x0r`P3`KAoiE`BKrnnJE*o-8U4{=9Z}y0rDZD{;@twCFT$;glR6!`m>#iS`^)jzU469HQr*5vdSTK5K(4Cd;P3>jgV0WP6X|&c8f3gU=V>XZUV_e@tv1qufxyD;jUZJ21m0G&sG<h#e38(Dk*Q<Ts*>*lBNoI=vA_y(SH2gA_>2VdczM7Q(_=&{TnYt$pYf&0<ejRXDkNY-TmWHr!EB`7I9+*^OE)HjqnniNd4qMXbXXFC=~}G!{1tC?<yIhX4h!+d?Iu7PO$6t$zX3oTGItD$NG2>2(5r%CFks@*ZtPewSqB@RYc)7|bO$(Xnlr41R6?_j*3GV`b947AA2J^&q|<_wry|}?9oKs~3^ztnu9Gpoi8ScPI+N$_##RgjT`P+Uty?13dYY6)HjbFRJ6BWj6L~b4?xcqLk5_-*xg{qffT2a9;r`*(<Omyeny5t*ORg5$IjBtZfwE=dSmjoB_oR{lOgq-TvkXAssJ2t=bd7KhipNintu^u2Dy3B+Jk`GiyGhhT!fW#AEL?R}@HBAH^r%0GJO@yxiV;6<;6bhJ2*YVaP_fJ$Lo*%`d&N|sezaJLniK=cQ@cJJ?CnAtZVjf^ez>dJeS{&W$=l(Qa@O`@`^RAts1Y~HSNy_y>V02iH}-Txw(d)+-#WCCMdij{*#tbSSOAX?{TO8MVJWCjShtHT8XOH~0T-y?pUeXL|3#>Uz!c~acrQIjSWZ4Lpa`tR!#}t&bULh@XY&dUsAXr>TP!o1CFYE_A%!hnHslTrK!1}A_<j->5rs&jI~44;oeDpk#RkE`!G$y__f-IKgUMrq#uKx4j-wII(T25n(TM0pdPI8oj10Q9E%!r3^B8Bx@>~+R)(xV=<XgD4*%+L6qNiR3JT$Ux54QJY<^k9agM?)>-X^eMEL&+0@3MN6L{3;(N)8?6uqAeSp8eYnovtDk(A!SO(fxne8Avy6e}(3$cp~_?x9!K?U%G*?Bin=mp1|ivQL(4_fuKM7Y3L0B6TynO=X6U|rHJ}$#&>V3%Y@0wp*gVnjC}M7r5HSi8Vky<t;9Sb6j9*hn{OSW+2*O+uq;JtDr#gEO=mD1o+0$#HT;*gZRj;CLJYj@jta&hf8LYnhOtt>ZGFZJz`{V1^ehxCfc#mz5&)=EH#lsfK%ml2!V6-q5jW^?p|N;iuz>L47DT`PWb{<#X0Hy7rdtZd>pJqk^qt-0Sgol*_<r|92vkFloBlmf)$EWyGp0X;<eWh@I_I5^UEjH>E(o;8<`IOQDcONVU4!E6)9x_re><b^&yn^|${U1$i9E@h;#?~@?N!#k2xF586Th>8ONQm0gz!3-Xu3Lq^csX*rEm?G5HxD&D6#NE4(pm2NG^RkJMr0>p>w>9v`<iZFkTXJrAdgY-KZ?{XR3D(KLpc^N2NZcC4mxO)ZtWSbf<kj#g2(VdN<$<2p72_Ao3v|z~2YyB;7nK{3$BD;%1YV$~~uad#D!$B?mKd7j!OBUSQP2u$m=bQD#jq5^yJ-0y`@>Y&a#+z=>jz;@U4CzbgkCHazJCF_m|IK!`+4rc6T&S|l%@GKsik`9V71P(Y_5@C391$K&2Eb<8i$MPy)_MM$E`h0A|%Ed@O3k?~Kx>5^E8JqyjslZ(tCf&=*c2HG$6;JbF<c$zt|bPyl~P)g(4scD%Udr5uYJJ&UCE7NgV2=_AZ${m_L$8Jad*U7SFtR;>=(JLcfSSTO_Tp?+zDn;b$l+==Au&;42_T<QrcpQmG;6Yo8vW&G?<+0<pO0C2d^T!1mOL|~v6b|_7fcvN<z=5LG`mLXekPWnW{RAu>@8so5^+$ZXhx*cU9#<$FF}qxXGU%1WoCxsGZR^8??3(QvLc9p;GKZiluk|6T;&>1}p0_I38)<@wBF`)d1P?eN8;|;|<?GebcqaTNi#F+Ge~QJ;18^S00n)1o=oBP00?ct;oYA8@U9AgkD;j>$;*1e(7S7LM8cUN{S-p!GWJehMl~41rSa0|bN{50(y+HDOHFVGtPM#B4chnhW8c!Wt%TYV+-n`Cg^QsLPtO}qT?R-j@@w3@6fFzlt{NqU6UwQBGVA@taj||5DOX~GU@9&-IRpg$^)dxkQeW@ln;<BCs5&J@(##_X=p84-UYvC^382JKDfIBS0PeY%v@3C=8!IbowD{Enfad1JN1@PLmBg2z0kYsdhZK^Tq0kL4^x7gZ?mWMa!!=x8>;TYoU0y9EQegMq3qb1Sk*ZdUil<Whxz$!O&U1I_Rc*b?^N1%3^ICeGvwE!Y%&U(>}dQJ&NR)cOHc)=$0s8QrHPm?^&m#%navcQDr!Y8zQCx2|iksqc0w=*5fM0nBUG!WJYreJTBP1mEtvNO}x06YXw`c;gzq!KuTy@WBP6Sn~PAM?&Qh<xYgf4ZwgK_@7Ay>(x+ik;IDS?(NH+>`D14#C7_t*`;nH=WYu3j8UAVmO(CrPc&VeIpJ0u9-%^#{^t`yvPx@qjIa$Vg7L1v_5;w8mEp9Q<lK_PVhWkT;k&dpdCJ(Fx3z4;`Lo}WmxeD_ku{i)`avTy{HzNW8;i;YtVbVGkai<FELCaY{eo-9!BzOUJ>_ck01B6=8Tfjh@^f8RTVni=c>-Rkb>{JQQD^2vZj8#HOsdO<khwUF#8}dA7Lv5;B5CJ0)A%jR!fCGy;P#2pthSFrrSOxZIxxwt^KObW|js|B4&ZHd7Ess_@|FxMmGEoGiH-Pcn1yaw!E-V)AJKwunE1};IaAa=gev$gMA41gX&HZtlBhYXt@?<PCI&z(rfEIJuI29Q-&ud->9xa(|}T9<7x9Z1`PzLFgM#xE2I;^qyeIAnw@JJ42wsYs|HBfX&)A@ndg$lkL_IakHEK$E*aR|r>&ED9pg7Vzika`b?Ku5Yr+V4&^IY9sWEBv$FeUR6A$TS;_U;DNZtwXsKmbc!6|G2E+WQ0xW6!3BQ83jUeSFB<>`ugWuRE)+_X9N8A46#i8h6WV_T`$e!#{y_$CdfYG<V2--wVaF}S6?oB0rWC#q~S`SSmrd2db52=hVVvO47Pb@P8#VF;Npv}W=3L1t7zPv<=(U-$k+Jml(la4rqm*c(Bb`L2P*J(MnJuEzCf?NVu8?rZf``kl_4rcYwOG`2|N7C8XZJyYa3-fu1>Q_d4oqOg?RzrHHR7Odihj`ZZdE7X0hnIvfSm|0;J(e1A`do%Z4ke5m1tGBDa9{QeDEmM-5PO7%NCHZjmS)r%CAIo1!4*OXx;)V@m+Q6nr>k!?YC0q}49q(J>^*#=3*D}p5xc$p8=6jGgpma_{oGDR+uh70$f<47&%6eGd%SzG9C9-wy%A8gIcQUZm$js|6n*ThQW2E^{8d8xAdcpzN{Jv(0{MKhY)n0Q~0DvE7cTr){bP6%_dwvn#=O2ZZI?TMOqYG%IsUAYP&xNaE%vc4aGbp4s@R=(hO+B9B?<FTv$;dL<P5l08$P5>Du(+Y6t0d^g6dcS<7h3Vw9`XHRiO5u`{x7Xp|2|=Nk2{tFMRur?G4!D2S{oJ*V(1XwAuQR#ZL#saC}Op69+p_0LB2Trc0|F~Xez|*ooLC7#k^TM2h17a&2*4*VdUL~kp4xzjvgl?W+~5S5s;B%Nia2~UJAk0Ur4b4o2LBgIzRa&#8F}VgP#B+a7pe@SYbr|!RV)VdQsKI@BmZixi0vkG%hz)lz!vQsyhRKA@>9}t@Cq=9dc#<DoL);^r5GAUyh9IvsB@bFHEqCdcuS73>qHHJ2>FS*7?3;c^y3p=C_eVK06}~YSZ*%0^EivvT+Cc>RS`cvx-1)&YUp}5%TC(=;+H1?aXm0NRK$cW-v#Pg{vDRNmG25`68;HG^S8v<zfWEH)qAQRk-j0Nu9&T_M#Tk443jcKuLgsS%e3PK;4!}QFZU~pbuFNW$pC>NpapshMtOMJ|v2|7@d(0ATnhU6fln_dsdF%f#`ta33i5dyVnrNJ$jegSMD98jQ8;6QtvwyGCy5-AbN$u+hw+<Lg<zL`$auenE8M|%c2Lsg9~Cpe}r(!?iXPqJ&8caV>hB88$*yNFKD|c%;hNuFDgH#iKk_Z8bO>cYFh;r;870QppCP*cd97ZyNZWO&+TABoX=jK*riG^U~Gsvj*1{I6d*?yh+HPP^^LZWLmFh9o=bxL01rrw*?o#t)3HNNqaq3Jz`87wSh@j{cNpMSL<dIJ8&YyIyg-k0tA;#}qp@8*0h@%JSq8T1)Etl;esdn?{vzGPg8Thyc#Gl89vIy9-LWx=+Uue4eu_rVOh9U4!hbagcq0SC_%rMMCp%yWnt~PMq<rWYsbS27XA)c-CKDME#6=55e8N-yRlnNsDxd5W#aD<HVm@VT!K|lmWJZw^3`$=&M$_Ch?D_hBVNAzLab;5x5((h$hmg@uch9FN82HFTC9y>C*<@w=d|p81rUVVVK|;Ce70$a6-1nv$_h4uPIep_@l0t{Gwyw_IxyVcdeQmw@{p@~X_E+g66JGCTo@W_cVqjL^%O%L?m%C=UeNrxa`ynyQfW!qC|7%oDuM4`>c#<$QkI-1RK?>Jv03K$$&Wkj;Mh9YDRt-S)@>Lj8&nUf?kL!A2aG={TDmwm}ME#zrhd$@B`~dN>v0rB!#exy^QcO2wy+zg1#JkJ@=dZ~muxEp6jm!t`JY9Ma@Shi}j3NxdIJHJ|P)P;AmXL%OV0GQGPe5~0lAvs+kTShy;a@gMwhg6Ma(qs1@+WRH=yU&tV{K#D#t_rfZqdUWa;vv$ZJe~+l>ZdBYJ3xqxmoC#`(Z4o)hd_LWS*=zN7ZI}Rt96Xto%D0)S9-Uh)C#FEwQDQ=&oAIXcOV9i#0z@;#^HtZma8~Vhg!Q-$&7-l;3R8<OorWtLMC=gwB)(gy)A|vrMfsXG}&0A2Mg{AGU7;3^;{z(gjdqds;l{3l=b{6XxRz10P6}14`@tv>DaJS%(j{E@@mh{)A@?0#JqqCEo<Xn*j5$E8Yt_f2)4|LD`3pajeu>%L8V%uOb+mnkE(XbDJf2>Qv#c9pwq-tYGk8xm`qx5{k^^WECi!4g2Iu<)<F(O`6UN46%*JT8*C&D9(opwHK$}VyrTKJc*5IG!|u=u4S5A2_QZ=n?({(ObNf!2tBM>q!aEk7-a?fk!G<5`O>A10{e;=(Bh!s0l~;GU<wxdzO>07QGL9U-e;vLnn6N?)2~{0UF}-YOtaj?#&x2T=5{_H71a<NX(fD!><(=R0pF}HqNw^<>Rx)<;mqw7P#S-F_4L_UeV<n)qa!xSAToUxi$lSC<dDSuCV2JuMuTw$W681(_)BR-s%(Rl7!)Gek2CY{4j+A=Ad7CwT>Fmh?mcE{a=(knbJ8=4gU`V%`7fgz2z4Y<X|3*l6y-1>lH1wE<4~&8sdO#a2x}@#mhZ~%7LOhQcq5*EZ>dj<z7kBI=C9Ksj?LTj(ATh#iq%aJLA4+P2N<+WOLPd9G>O~zwu7aKqpnF2TX6d|s@UeQ1;n$dtdk&FD~=i+_SBxC$e1_++W9(1(r!3$4FLTv(DdH-akQQ&*3P%tr@=32PN?5!3I#k&FCz6IoS|fD;1P(h!);*SLya}VU;H-+<m+<4$1U{LcDnqg=%MAuUG`a?&HF>$#^Ov~iv>WCq!Z=QaSa&-W&%Jz-IgedfvAXMn}KU}F-bu=H@3)km^pJ@kS)}KmsW<aN<+DO$%)rVMLt*c7*hM)BT3O5Mkxpmt#g=4T2#y1;k#E&I}$~?AY`^FvhW2$qJ$S@8LKVsr_wvumLlS`84G4cA9+x~F!>NLeHR(7uG3c;s=|rV(1*nxm=n>Q^ZBqB9}pr>p!Tm6Af(X7uLAr@b9=(|eH=z<@~!=e4dbbr31VpUfCo-jK}~ZgWAj({wr%8G6DWyM9-tZ=gX!s@vu*pd&&z=3fWwElywWc(?sb(|9v9Ll*aAU&R~53^rb=rhqyhP<<L4VS9xtXdyy78TSxFF0gl=?#^#j7DH99-ll7O3?PL7n!PPm0&2J|5VdXJ$%Js@Xlk^{j=2tWux2m-```0KTP)vA~NemABg#;$#+OI2B@{Fr!JYmEqIWJ*d(%G`E|BxHYd7yxjwP!Svi6a>Zt6pg>~)FDZv5^QcMkxq1SYw_}7vZcn6K8X%%k5&o~SBvd3zk0AMUU8DyxHO$=BORl@+$!R!*7EN6T_xWh_x?2{(zCdTmV_mkk%4OIGBWfjZ&8Pmn%Me{ZEGbEmfn5*PoH)+>ytB0`pVCVwel!17+lya*2m*L?`?HV)hB+L2pyX<7|x?1qg8j)_}MV=egC!I(HGh`Wo1!f^5tPK&j&CdW>&`*|1lU5s}L8}aW~HgTZg6NVH+UH!YueqJRv~vF0XS%Fu_5vHk8`n;6TJvQ9+UH@;DS0&beHg=Q1(Dt}LL1$2Kk?h7b@%#O2B&ow{e~s*MPc6_HRi4u!izkYO#zPApzlT$myFKHbIa+kPAr04*>Hm6Yr9EX-b5a@;YRZxAhXMS6%lxCAvPRH+t=0}X_*CqsgYXJhyA`ZP*hpO<#ou7b-0ZEi{5af;iu#H?;%L}K2aNO+bsjEty31A{zxcqSwV7<~@#;Nh77aR9;fa_z)zS62}!!3Lvy@UYC~YodEts=0`0;-ekRHWYZ}g<ruoEk;_aINR`=H@sU^g-O?zs>QLkj!dXjMbwiG*?iHGYb%B7*5#>F^{70UMN}rycs8qeVFd<bbxns{CQ%z*Y-{{bw7oO^%yp=c9k4@0bAmzzOxeM(gIx!+u&}U58lf6auCDU!R3`nk>SQvSOjO>?N8^7LC|CoxfQE+WsgNKdK?Ds3Ktxiykmz96CWOhTI6iQMi1eCi^dvSyTw?)2SS;lR!@;a^mItb1=};P+$ay&FqB)Pq@<8Wep>si@&4kCZ;gK|+r$dJa&jV%_LR?rfAVEb$2oTA`1@hj62n(Kz<Z(g60p_bz95jHT5Lf`&*htv>Bn2Q;n4=}b1ct>E;_2wHw3Hh$n}v5P-}w-+j}HvXhl}Pdz~cdoi^b0el_DDjgy6j1LtpgMc2_^W{6)Nl>b~sxR^syY&vQpy>#+ZNap@nQrr)mrYF%^Q^k?^#ikWz+-n_IK{|>*?ePKQ>d*0gRzxesw8P~31E_SLezpG>CFYRBQsENG}m7iB*raNALy8k+6bMv*QE?(-ViFt^QoQJD_@h&62FDBw&-sPohJ9Fwv_4GqVJaq3@WL(>v$GdhVzvs$!G+gM3zI&<P|E!ML$(Y=ym#qKFp4iBqcz1_>>WGZV=xez*bz#tWV1ok|1|pycMc3rjcM+Bl<Z7$l>PEgN0>n8^g6BzKp;7}DwqeNR#IpNZblqFp8wfTYR5&s=7{JibK|;ZZ0ub?h^b(z%e){u7Sn8<2z=LQbBGILoMkNoC3mQ<}^Hgxf_fXKlFknFh1`QZg3P71a5~!jmG>Cxuj#8oQu3rlVFi>a^*RQ@V^>Rb$dTS?o#>;C@>#5$vW3h(=@>nn*7LnDnRE{O$qXP5mCQu?RyKDB)_Skt@?l{xJ!q;^(&oZfBre<kaZXvn)Ix-0=5Hx@w0C513U;qU&k$}J~H1A_U^(sI_lA0>M5RQtdSUF87DOkZ|?8Dr2MhI0oP`u(wNlt5Q98V8Hh7Ty+?w+M%o+8EJoH+u!h|^p|9$Xe%5AI_Z5qA}5p+dofC&BYjSn?8Q_Jvfv!pplCdsLA~6k3r(-xNpa{-VWMNeV-~&r6b#LQYZ2?kA{NofAv(v2X$s(f;kvPl{}$$7lkj-ya2XiS0sD^KWt$lV{Vmq36togBP5zT(yTP6A^9IcJ)$RcqW7p0Kun3!as@hP`1o$?D&trx=|(Fd`lIQ=-if$m`ZhZeOh*5G+E{SMJqj%Z^Fsg0Do><$kb>TRWZudC{c<^FjC`LVaYHlMU+Vfn~X#fDqA>(njlC4$?2<PeH2KAAfzO;uWA+b8di{U7fMVt7|M6*B->nJ#b{XCR;&_|>;qbDjv&^^U$PUYEVMb{5FsFcXd?*}Q5Lg5e&t)z3;HM_2~!|u=u<1bD*LX{zc&O$8R;sWJk92!iP*1Pc1+i6c+);nFTTHZ)m&4f?_zVodhX;i{yC26u8iF47iO`gx99vHBD=Z<gmL^SOYf8K>=1o?uwbM_TSw2ic<$Mluuyz6$$8mDQYu8c{zUh6mA}1v5!Dw+8Zf9(B1jk%z#sxdp+JZL0Rkn0gn<MI5EeXGATdA!0sw(PlnD$LNFYE0aNr<nKnVZ@0SW*D1`8qxpaBC25QxD92!#m@BtU>DNT3A|ARs`IFn}hI0T7A=I{*S2FlYe5frH2Z38Vmuav*^K009JH5CH-~C=wbh&|jt9%D>%_S<RxRs!%C&S)8o+ZI>(D`kea=#+}<`yPi4Ux^A;dq{W<i9ldMNfovl`AM`<YR^RPe;&rz-=H^2`L1gDFIZ57ijpu1EW-7OYiyk~Ywp{Xi=E3?J*g#LN%DW@S)!)k)!?{D|B`_k6;^U!owOJ{dEZ7X6V+)d!ZczMajhxuMAxdZGcdls#>0(5Q`Xb+AF3<A1)4S!3sJD7e18Rlc6zYf)y<WuUn*JTXpXQ_SA|jGw$+Y(aIxcmAS&PgG4hsPe%ry|R#i$fsZY*TmJJq(7a#a(NJ^fkZ*e56JuQM5&5=I^k6%8b%GPz4S;c)}kCa2O?tuj?(s%77fTgiMxPJ}2C>UAm$8EO_bDnf8~Bo7{HcX=S}7Y2(98e+Hk*(a3=O4fCf7zIEWSO8O6dK=FXb6&Hb=A}VCyHjv!4lUuebAL(tYMSw!u>i-q=A6V0r;2^wY`3HPbJUxX$vCyD$B`5lo8(oCB7zex)y~Od#~OK^G3Gf45E0L+S@XT)WK&ah%no_sccaQN08yp~$yN7+DiO5oXkK6}AkO-l-tc10SD>@S=KjJ3<6smU4koe0pK?6HXmcDak-<GdJ74#0HS6{s#ry?%TY1OH6(}VxVf|&u4e!#J{kRh)p01`5W2fydXjxhxf99TJyEmk#oXJS*U!u`Tju8Un00;$w7=Xau?zx@C&TS%w^GSUd26Njuy87SYqCa#>*Sq}#Gb*O9HdZ~}RjV{H!e@nWof*1?D=!xF61g<2k_xWGT${N077Yi?EsVU$**l^mqVae<Jh}-t7F&$3Ko(;zmL?>bOc<4(L?M+V=W{;vcI><gJeml0zOKi=yH6x-$V>5b*bgI?V7f|_a8@<vXry*FBAz-gY;_Gyq9zrS?muWa7Y<E^sYECFXz6q}N#QsbnbLBIaNuB<^b6fzQjbi~CcWE_^&0bYVWN}m&{i}%oYUdLD3L^*kInf)_?ZmH9pbBemJJ6l2T#*!GJ=tsUDu#QvZWNx;c#3~Ohh<zFOr0FM#se?gvrbSeffEsD_!QYdmK4SQ=f$S%EQH}AB_eK*vH5md6fOTY8j6U)9*8fCgPe@T#Ed8nd$$|Ijfpdv-7cc6Cd*SyzhCbFFXhH7NRF}lX-i#t25Uczrs|>Bb2O}?9mSSJ|nSd(%v1mr=2)Uwaz+)d4CdJu00f_OU>nd554AM%kj`I-Pm99E~;~37ip57Dbvk0j>>Sb^*7JUSPi+gF>j+QAJuIS(;_O>q{m4SCj(A66dxAzkm&Ho0SQT0<!(+?=!L5vUDuW0;&!u8GA6oXt=vkTT_1fhC3iCKVD^%6F)`A6K3MpYBVMhxm^S&oy(Q_)!^7FV#v{^>s>SU1s@E&#>t)zI<EiY7h@CZSpZymhCSJ&#b`t$WDatSLQD7O`)jj=QS;1^nkE&j`F*Q>+ok~q~#&X$7rY<JLQ!mc1vpv`37K~}A_v}7zOZdXL^{#WJcfHn07p9Ld9~;QMeYkwsW^Puk++R~_t7kB`ed^q)YZs)G-cHwbJS}A1Ro-@wbi#fZX|MGc_xtdoKhG|WjlKBYTsx9+jf#j#BN(*RA!6_|O}CHF1E0|QDa^Z*ctbxl!(e)?xvZzXxVze^4QgzJ#r*w&#OJ3rY&&ae$eg-#4b^>SV5-HQ48Dk6+IBmsHZ-R;s13*@Xzt+vahwGfND$hKeSC-Ouz*&8vCGV+&X=gFx4C=EZk{mKTBS&r8g>yvv8aj@w~cmFfg3;t7N+^oAu+VA2YdpOpCC6h$inrgC6PoKI$fzyA`-dW(>xPT25XbJU@j>yLF;PK`c^G=wYqC}*HN35uRJLt7L}`87tW`|y4`0RQ-&u)0*MQgdYKV+^5JFU;^8?a+27sNrTz%1V#w=XHX5a-ga+oqH6TU8#Zh#XROKYb^>yc9K2OKvr3=cUIfcwF#{nS4MAO0HeE48Kd|Xh9Pu@nJ3yTX8=0o%0(ReT()<i5;hb^y(OFFsJNw=(;w(~=!=%M2y>**w&S05~1x~AS4-onkvzJg2R7ic4jL%*O5YuDFvEE42guCCA}*Z669!G}=e?jn#lIKc3Db#EX2&|Z}yuCvWbVzXk`M%xAHV$5?Vbv_R?9c#D4F2<o6BN`g%A`D*R`F*L1`y9zao9p+vuZxXwqe&wo!DyI<^JGv7S(jmEkV~paUKx!4#YB)-G{e%V#A_bYp}U9lSR+7sAqXJY3yF%xm<|_H(7lo>Q)E3K6%mRFlDGF8rkgLLciOIGA!3S}04=0M{kh|$w$NQ2`C4zSSGOP&6nD#=K3bo+=IZczZo>YS%s6SvKR+wH$m650JNLQUoM);!%{w#PTPgh$YO^LYsw<{Tv(mHoTSoJ1#N^D*2$zOmwqw@z8k&6^n6CQl(9lxiU>XlTsX)W*BE4!X|Hf-R8VqH2Am4|*>zDM}*FQTH4!OLP*P+QiO$E7joKi<HBDvn#yP7vAcYYp5VCUy6XVQJirB;AI4;DZqTw8jDB>!uyPB+ar9l918B#^|{d225(jHe@F?dKx{$J!@GJWp)x!^5?BYQ5&SfpKkCZ-cWTigGf!v;6LBWqoz-d<%2TXURp~?8dNQZw~b~?1nx<i6tXc<m1)W3Ro!XIKnj&kf4zOMI(U;8VNAaNFd|cP)hb`F6tSxt0kVJ5;Fj|<xIL{Hi9of#U*7ZVBs{M<^=N$*Mv{Pl!^ay^h;4)&db);T{=N#1ujft^Ej^9Nlw#F-YqDCTA6DqW_QH%<Eu#4sdkHO*qYKq#_2I-oAo|*EzF-K@imrokyTkb9xkRKUq1{iat4#voZ>UHG(Qq5udC+)mPi^=7zs9#6DO$PMG3>(1`{rVX8guRPu{g0j((3wC{zq^-~a+?;J^U{3JV@kDip9lLUcd@5(q>95e}G0hyX!=Kp@F24Az(sCsZbl#(p}{1`G^<Od2Im`E?E(?v;v40(n~|8nZgSdf9fH!N7P&2)z*<Svy*cp>e2$l!~=AEC2`yK#%~_KmZsRlS#z!cr+kVBsr}Q<N?Z-OV8t@KqZ=scobrW5@V2z3;+NC0005*)>U8)lSmhDBIPWecnQh}QuSqI0c2{O$niJ6)uoD6<Tl;}TQzgor-xtrb=lMwc~4Zqy6QpHg*U?&yN{TL4=j})q6p(;D|)gbW(;u1H0DuZv0;QS$gf4rN&&W7p%DN|V}v+J;I3k)u~tww&ZH$1N?2MRQt_8OaSN;Fuv!`h#A84e{Ku#-nE+jx{bcSLmsAJ`pt&v_pY+XHvEFO5&hmTrdUO2&fyy3Oz^zxdh}9c<9YGY`@jjRrwp)~G&}LGQ59wuKD$GDXo}1bB&YnzhwOkd?Ony{MW8t_)*>><lSt6i)_w}!bnjBQobeCqyRY3t=E>0{^RwA9GhBYgprtDID`T&U8hyk)G24mnn*xM0GHM7@e33eGfscu6EEy8zN2XPB#Sh1ai-PwbyrzAoACtDwFh`qbXqimK=u%P#_PsIZh3zCvjR=sGJAhbF_f0+1G9D9TGl&Vf^etZbbl$t`0G@Ru;QECm4{oXH;@3!+RJM4jn>iiirA-qN9grihor`xjP8CECQ091}hfOT<Lssrh3s;2Ttjzzxs7%4kONv337|B4!5vCtGTfc}rUg0x@E<-WImM*bfT5upsu_WfpK>t(Mc6xU#pi>SQy0Aj!3>`<bwdpHbr^)1?IeW#fU6(r<|<;Y!uMf2gchvB*vO1osb=l!zcBtEgLz{BT9kos?D;C49>s&<(IGh9=YHr+8x*ln6JDWRp3Q_0;scd0x%xV0e#?hzoG9&$q?wIoC(c01HjqFmRr4G6hFf;Wc!&Y&PK6g&Wei2wGglnuoMQHd^U{O{5#$TJr&)X&|@XAX)krlJe(<d}=e>t+TAF(7F@hO<-ZSIM$lY3QKzA@kvD^pkML*p8eFWpHp@G)7u39KJCQez9g<Sp>~T4WU>j6%)2_nj?gTbo@I;MuZ`ul?57K45l8Ad=HC3!?y3BgGr$~K2|Ml5#cyWAO&T0*LS~5&G#&fT;+b{WB-wk%!?-%1&mfy+(->q2MoLV6E1;X(zdr1<1(=cCoABG68c+}2GwiSG@VmmgNEiKWnu5Ul1ZwxY<<UM{E3rVU3NkI7#vDhAGO$ZzN&ab{F-5?ye#R7JqyG_qqKTK8*s<0!mO5U1K?9eW*1^6Vuzl8Q&)7I(9c&>rRc0_=ZA?Smc!&18V4iv`4!Qr)-bQ?!!JH_upiZ&0zjG@f*&Z==AJf*rMKi!Mbp%dl~YH>98hMb9dqXxy>K6G@X7~i)*Lyy2f9-LzYxR@OU<rjVkiYd@0nA~S?2c!%($jTrbi?22@M5L6C@EgRL9V29pU`u>DIwrmuyY~7|*m5YbPM9oK8Smx+r@~{l>&tZWDBic^Y(XLU93j50RF5uz(2P5~*h_S^Pt%txo756e7JRIuzOU3xz{1s;%wZ{pAqZ1lUOJ5+(7^6gb8h`3R0hAf~}o*KBYfbpQXm*q{flSPCy!W~>Bk2A4e|csD8Y6v!G8lG1X!L)2d@g$NKyfd~QU)G;E5U|d|mGIgn`L7=9c1`wFw9|Ige#dv8^REdQUGL2>>GZFbE0^(N%4s7M)aiunCjK7C}|5A3!o4o&M0X!Wg9=3kId-9m}``Y5r@<!R9lz95Y8TqBEckx&Xy`#uC(-~z0{oxra%F#hP0!y~7o-i@*0UWpiv8^qxdq-^s2tYOsrA>5!Rn5l7^^k3*tDTUO#>Dwa3=SR+N2ZKxK`xcW>~D0NfbhiG70mi?M+K(5uFOB>n5l@k%i7cSbVu-akbMG5X(Yc|HC>X*-q0_|>W?35k%upBT93h!E}}{nMIv&JQ_(Y^m9cgQDP@!3b>{(irqhiNm1}gZLM|YC@e$Vg9-GW7YeZ7zrQO&v&kf$U^|~eKNdb{7468OV)~+b7M{9XDE1&Ak4KA?aN=+_&_=8`AMJVIgG$`&SL*23_zr`G5sseY4nyy34X#9m*XCbz;jkuFIxe*qf5ooOZ;dSKy65`iO(5kj@^}M&I8~4VoJiEWMXoUmaC4MXA_pESu9h1((%nHX}yy7MP>ny!j`DKK}5aDm715vk@%yX~Da{M;^dpTseAg~Z`T^20lHYS1od=bp0QbKdK2pnM906u#y6zhSVeCAZcb^K6Jm)~@FFKKk$d?xIhjl|C`HmE&IpxN{(RvaaO;Zi+-urXgc;-v_dGUd~8I-UY<$*N;1t&*!B$|YXgjq~2l;m4!){KGUU?p~^KO|<k=`AK$8$Il{oJ`Ek4N=zR?clo7^@V^%W6E5HtMJ!aQiK_RDi${V5(xFj$t0e|SG(~6?GwEUP8rf#vLB0&MQ%733oKjHW4qoQvf4VJ;Dbkx*EU5Uy`9x4Ps%1qHfu_3PK-&;@<Tm8igXprdA-obq4zq*EefL(zcCknko0R(!PPWajsv|2~fD^S?HvE*hoIeIV#ZKk+a7;z$S=RJcS#5UQzta^nRAIT4i|{j~kunKuXQ=lO(mQxri~@?{ZzRsZyONp>gAQp_2Dfhy#M)X#V^OQC1%d`>i-7n1OS}551&}gW8BnjG319pj@4d|mL75M7a?-SmFdfjRnsC0{bnD|Y3SNALJ|Qe^VYA_bKr$;0V#MCU-99yyHfnw0@EVNl?(a(F99<CxPn6i}s=tx!$3k2(rqHc1C2gMzGBqZ(I+4hSt$3>DXxz_|g>_8DEi6MV86IWIqXRV<ndw6c*62ZEw<GGNi{vD%Tjb_Xs5!U(RYC2`sSLO$eZO0}oUxx&7vpiSSPLCsy@eE60KS^gRUnR77m_47=0Z0ROb7kNg98Ar8h}l0v-any{&RQT>0VH+_Sf60y_v_s5NZHteOZB%B)@KSp#>Wcx@1jB{AQ$_+B`pw4wu4Tsfn#()&{|H&00m`HR);GReCvkWh#9^X>(jCYj2H_S3kcfo{gp#fHsZ%q$wJz`99*>{QS@@{S5j0e`^Qjf2b1vp$-*3z6A@4EC&v!@PPLH$!zBdnb7gpl&9>q$@;MO5koW1EAZj3IFlM9DpxVi@rc&MTl_B#WD@-&Zu@`!^cze8gG}k}mW{-CzP~9_Si}sHk|XvlrmD*Kz9Wzx(lVVsKdgcQhvAdxRyuG(;I`qpSa-D+-+MQG0+R+at@V+fRtdn|Z}TmRE3p{M41=3t{X(^rAd|3S3}a3KSe?uvV?Izmetw-$)pcz2U4`jBsuJbq`dHwhBb#CEZ6L}83J!CHWvXbpF5;jL!UQ`CXFx3v1g3FXMFIuRU(U*NMKfrG^2DARE#RRxDhiGAR=F(nPYtW+hEq%aDk6#;ij6?UJy`caCxy2YPOrN9u+Y_F{B2-=Nv?*La}zz){O5&LlZPx-nmVB-jPy{_ieib)aX=={OEy1|fi6WgSQZ6ZnPLGxlnqH3H<zm329c(?ZAYt+j^~>m2>VwwUiV~V9}J2jK6nu<Z6s<4R0GJ#XzfxZP`V;)z8Lh2MK0TcwEAPYAzX{OJueyHjJVu~I_!<-DC~HuvTS<3s(*SX)1y0apIvnR&Q%(vp}?0yYJuX41j8D7`nt~aCM}vB-L|M85v0XG4221~($4$Qkb*3~oZ4-9hwKQI&#Ov3ljntWRfKCpLKEk#4n0rKQAGo%XDxdzO5*YSUzjx@^jVi%ux|B<g63O%o-#HG)nhfTvea;vuF4d<S`*H=?=ad+OG$|VuZqzXCF<r(fhQ1b(FAKlZZWNjmhhb8VET>u(QsVEML2A+w8I93hTpv-A6f#ozo70$v&&p>ak$eL;tqzzsu8V!dpVrm>i4XjJ@y$UKS+l+J5}SVXmCnl<k@RbmOr1rpKYhExG~T@m!LM;f=}lKITsjV?~&LPEt|2qLQ#-tjlNYU_6J9LRPD3pg^&*QFTB11e71B%bpF;U0#Jqk0{ToBdIH2)3e0LFWR^Uzyc~7ho(Hw0L2c6H!j+7K1C4X3bH}WqA@_DopnsbutZYj6)mNW^XT*{2jz3K65=mQzN2$J#3z`^-00H_Ck&R7mh5I}67;GufU@1nX&bxrWK2sC_N5PdVi3NcD@hU=&o+~?l4AeN%KwyH~TIL~K<|drMvFQ8s+I^-T5tnoM%1Ht%=cS~qnO>-DXzmiKv^IXrZJr-fr1I_03JCll2UtjTv1Gp|U^*xFAXx?9s()Rc7o6skVD_=8e%)7J92&$(P8s)>b)KPKTu>Gvd55929E>W6FajgylslSrpauaq6RC<T5R6g8%Tdl0)sx(5*e8$XYs~=<Q%>!&tER^kSY?$AH2@28+-EClhg`YF+Og)+w5{E#5u7NAYY%9p>V$Dq{vpGq`J(L7G|ZfH-IYjF-S{v^al5nI2zg;QogkMmj?m2%@j9xjtg#D#6ELieW>`bO*gNB;$p*z;``b#dT!``ow9n;iR+9P{_`-;TC?OFq3<*D9*}Bt$428G7>42962-itaq531V@T$B;+qr&f27m`mHfy3L^aZAh7@gp?B`?z+=|0WpiwC5ImhUi?(pY|@61@i8h;0a6c1{BJ`kiJ<!&MHxV!liE*IqrER%FZ+BZXwK>k!XFcc-qad_V>W^kAI2WT?<B+f3Rugh1a@2x>Meb%_!Oy>9qSS;wmf`C3jLS`9X<zzbPyhqB!9o1%nq#d$^a7TRAGge1cntb^uoO)aUN-3PjS^Ox3-M4_L!=B?0Lt|y=4#$AS+kPrkxb^jWLcpV`dYmoHokmAo)z4wlgLa-j;TZni;XsfdFQAM_uo-W{OV*NEspb^H1U!YhZQh4wwL*m>E-W{@vz<!wvF9aC)mQKU~j0g-eJt2u?f_7p4M`2?a0;L97JN$dFOwQ1~4`Aa<i~ln73+u$30U>(_=4t#J7_iQUx66LqhA)$Cx&VK-Ore7q*h@4iLtyzvmEMa;$RiJW<<M0T_&ykudjL=|iB)hnko6v<sBwa>Doz3mN!GlPw2}r0lw#=jTeY#tu38P!EVGS7#Be~f7s`ZV457~H{h^2i-j{kU4s&Z9ILEwQ<^eM*L>AFZH{&n>4l4uTnxB4S&)~lX)Ajx@KelaIUpo01zK3LSi_ie5D)j#o@xU(d6v6j3BG9BQgo7FrVwC3eqVda?{7X9kE$8?XZ3rWy>Y>K%5;cf?`T!NN;xDpa_%!7hvJRw$R4j`7uaTSEI0JIaR|6>5Q=X;lPgQjRxlnL)w9DC4n{RJL3H*Ww%I{a<$Gi~c<ccw{bGf4RKCHZJm5jJ7TZ@sE4+cK`a3x_DqEbRWRxBuz7D(}jZNwjisvz*>+9Uud&+yd7Qnz-bKi@3|EF(>~4_oX(z2XBH;k_053?9I5pW<E)P@61--pXcB#l+X5HB~&qF*?lZ;0a(Kbs!_az0Hh}2jRzgweE#TrCqS*Jket}(+N%VT|iRmF+D|u<1stSuYAn3Uv4Ksx~1SikW^>7p%K?PPY#%*l|zT`#Y^U4`AL+Eo2vn+KRt9sWwHOQAy%>4GBBs7di^Sdg+U30O}!v?^ZVj<sqz5+FWxnBPRoz)DZn(}CvWjJKkz`c@|$C}%JuaGcYvCLuG__&rA2?Ae(c=v+0exoPK2ImK(&e}*W9qJif^3LOrb$AZs_q+Y6SmyadLdIgA8yz268;%=`q}~9YKG1)O<vh4V6PaR?$f|Mhlt&9qwVx(A8;CNPQlv_P*B(xZExut1eOJI|V4tgTyRk+w$N_)R_6_ntRI(Co=wW0uTCo!IS4r>MxGw70=O2D<!Xk8$ZjM&&Gq>f{Cd2*B7IAktN~KFsI`9bjAlM4A}5Q;Ew}V&0%(4Z?0G&-eCiUIPY|wfn0dI5n74^|FRW-j)cYGhP?|N<Pw>?mb{givRF{tIDfjIn<}&{rEP!=l0)-%qW%OJ*Ua%eWCA7yu|0lk6<UJTpq>c!8y3HYar!z2DzFT}mS7{uQtwL?rVcssdsY*}#Y3~c?O@F89s32XvOWmyfP2UBnYnrwRa-1fcG*oefJnm;=$d&%(F;He<mCth06puF;$-r|o}F3~B59ryn6AMO`{b3C+SVjZ^0Bla8M*JeLlxmtxz15$kqTzl<Vj+a1F0m5lucjr5p1wucG+^X9G&>FTojan9n2u5wkanSC;BHMypz<)$%m{!a|PY}eRHXUIbrma+fuyKGI#?;S?cRAwEp2D<S`05rtI?3_-?Sr0QW~5{0zEABB7R5u>CFt98}}NFY%()Z>#h`ltTZx0BM<GcLK%?ty;oI%%H!g<-{hammEYZ3{Q_CgxA4ZYN!n~Z%J1?ioAW#NkDG3$M0yX9jYy#3k69anjLtSqie8nbtV?<bj59kZ#T9IGQ4X8qC+gA|CaOSv(|pJM$iUM*sBT>BV{!fk>qZJEH>19X`L(q;U}6FM&2fHkhDg+|4fYF6Pzs((SJVBW{!P|T+?O^Hg)5TTAIs2YvTI!p4hUwy5h)}%<+-VXH07)O-*uB+s+$%IWZ4%9EJ!1?E&d@0%o<uMc^~ylvyJd4U!0qz$m0wi5ygyZ!-!?=7p!4P(%JAB=i?T?J(nTO`UzZ(+*vmv$Xt4DEqu}y;3y9Me}xyqcz&{u`f6`qYm!<1HLrof|90Y`o1DmV$SH&N*okDAHE)rL<oLJ)!Zv5av74$udPq1Xp-G}t_HHDQlVbeJRC!%+BrPeq_EJ8=J9Nt?nqInK9gnzF~L46!%jAHZPktL{mBl<%~@&?9%wo|o$X`jsy(qW>|fj1|8H_B$EANUL~XeP!%oyN*lmsD5;0<dMcyt<?N?xyBd@hvi85glA=dQrI}NUEJZJ`GXaSTt46{ZgcgRR!xemnX1P&VhQAbRy8%L(j64Zdz12a=O_wsp2#<Jw)mfu8M7oFd9`HT(Z)d>8EC_Hn7w~=9f(N+s!+klu0NrQ<z=5QWYI-r!tC{ds3?d<C?Q>9!uyL2H{HHDcEBy;D#1`X5I3TPSY!US<+x>o)Bf21)~_XkC`zv_+vjZijEv5&g|68CAzr(PyI({QmE+~^bG;$5JU;{*U9D`$Jr@_7JtNb;J-c8K!-`v<uLIw>>TCX+Dgi&9j1E0JL`cdNX0<r#et5g;Kv!x>cCkaJlxshj|irm{b=p6~*?!#6A&{|kWVW)g1vFrD`jpb{fsHM%+Y<{YQXdsOll>2MK~XIVJ@2Tg|x3oR<4yQ+2cKQ4LMCj*bD>L!lOmVz#fitZ-RqfErL)f^26ms2JA5D^q}Quzxr-k52=yn1VX9CLuGQHSb?&<(y6fwS~@@%%vHY$&3^Y!v`<vL`-S=X)~A-|Y{F+$T5<+6F*DYm~xmwB40&Q#*fi)c%_8ucL$H;>IYH>5LRZ>j_$894PpwyW&thVVSqjj{~TBl_ER%JZ^w2pqO_IH*&bF$KC;&#gAwm!b2e$)8+S;_USX40dA1U2~=^u7bk~43yQZoZk2)4FtqSTp3pq`#2PuU$<F|C`&11()b3Jz0z(Sg^+zrs>^NcBl{*>jEwW;6m~J0nM3NGC()k)>r{hM$);C8<oQE)iIIqNw(_X}K6Cmp81UOw95&Qt7_<+rb(g~x8WuQOz!FM=QXm-$yc$P>C#7ImiwKijeQmmI<A?9Bp%;3ZLBX(^=j7dE45vp_KCIT7i?(q$DhGz*y6_1Wa;v<Zuu?d}a{LLHAvSxg77<S4;V3+5a5b~#dCR7na1ff~oj)>Cp=oZbW5T=>q90ZT=D05UN$IJ~kEv)(nka=Hl))3nyHJHO#$2}6k&llz9uB&}uHoB?>TU76Z;?LNMpS}=*D9da5N=5NqAoKo)9DJ~NV;g~Gy@71o`f6wk<XR{PSC!&?&~6ZDhmjL}tl+LZG@~r9>kvVD#sC{+d=NB1{+<t5ezeAr$A8Mq0h{{~V~xKBOOu@uDaa4a90`RRN!si<MZaj_x<F|fxHU@>EX*ma-={9x6IH)MN)orC{X$5%4f7HQEmCw|pH!*Tfu<+x`PO!g=?)(8k2zfaDU}SzS;C9t(UCPw5=$GeWb!ZD5rym(CL%lu$OFBqCmEZ#baR2D5pFBnOtcHNeY_~x&q+1P=r_JwzfjX%f)RoPY6In<M4KK5r^*wSFh=&l#}C+!p;pg?TGA9CaLB<KVI!M<b_Guyg!t;zWfyA<eaS5ES1vT`14c`xieQ1|M{9#P2^VQGyFm8!QFj3uJ*r2FO(nO}`v45rOl$Sjabd~Lqw-vQa-tw+$DMjC`<*+|anbA|DBu(85wEZ8J`QLb=M6x{?~*(K3NxfSrsLCZ-B6~+;#RDM5wyq`MZ#F_sh&f`4Pqa!$$JSZK(^PaqjlbpO>|e{_bBkaGF@)em;#t|@PBg4q&SnYaNsQ`)A+nk(V><aGV`(x8rf(rso6B8WK6k|8IXLA8Hx`f74Q@&M{+i_hhpwRwSLJvr$9CMBy-XFWnoJuDCK*pGj~eTmwsS?*d|CG1l9TR?>euB8nSHF&Gt|CR5<g8P?<U?kOW}FNk?;Tb&NQp7OeGqJ!+;2wsjx^O~$Gq@z_j`>!)plS4fvVDmKkUNfA`D{FA{c3&UD)LlTb@(AbWn2Ln0a>gO3i6bWfPc3UJJ;SB=-F)-V=KYcGY=KSuBOH%8hAuO&i_Uk4<kF{0cp){OIb!NhzHb+^{fv7tnO_teqs7rfh8WP=xK%<n?*stio8A6DX502a1#*2BrJz+#X08nZQsijh*AL}Xr%rZ<(xMOBT6<U?4SYk0&Xa4V<@W3$6(7!+MVB=0BNWas0GejAq6G?_zPagv-E#lDJIo-1u88_yHfhd7&Q8;x>D6OritpBZc^b(ZeYORN9XzH6ZI61wu;;ho3a0pjuQ<E~39qXc-fzleMokA+*A43agSuNRPwqnzs4Yp%>MM~wBuN=m-;@3DTZ&RALOit4kNPA{_=+No&l&}79$k<}RH%=9@`jdN;@QC&v;(LOY!}ox0AxK^cx9L1k_(Xb=K5r&w;Yb~Tzdst<>jk@%d~)CY<lPKw*#KA$vrCY{mIOpHd}2tPhFrZ3HFa5J2WR@=A3>ic-SNQ%ZfsqPpx4x&4H&(*ayBblG;NK5Ce_ba(f<Vq2J0nnn#d2`oih8r4#Nom9!0p?ji|QoF~ctja`sDCXE8MBgE41b!RvZc4J}UK%Phh9Jz~tWj0D~VCbUC}0oYcVVOBP~=$=O5lX6`EOwIALrOStNR6X>}i`myJ;cZMeD~$7#bHfk8&qF=v>$mEcz3)GPNP~bp|4$%AHUs*UTu{*?oA>S8$?>vV0^)otL$aWm>Enic5(Jerm=t>M{vx=k2~`SNwgKUU;`N}6p1(uwV-h=9Sef%EP@Fu>M9aTJ3bS@lX$H4`zXq+=Bx>faQg6p`$4QpLc@{R<h*@qRm>x|2xDyF(`k?%3ETI3-y+1YCa{2t5G$eK+*sUO>&jhTx9FCM^G}8-UDlQfAsLiE!bWv*5WBjKm|4BA?tWWV@o)ussN_)El4b%j9uJKB-a`({m?8<!+XC77w3-Kc^UQIsk!P8ICN$h}QJYB!0Cp@yAen?m?Bo@Q#X4+r=BS9D;GwtjNImxbXqj6Z|GOeA4tBG8Ez)VjF*u83wrF-}Q$v~u)3$qVe+H+TTPoso&J_S~aKx&LLO@?ItXKNt>`hddshUFlaek+>v`c0n`E=FP_4y|V=AB~E2#-1QBMkvaMP1s5gfxNg7hpVyRj^&bF1)X21Y-Xwp{1XLEwgukNtG-x`2pS=m`Y-d%MyM;fcrIaPzCJROl}mp~%1y3ahK>_T(e`P$a7grTgjdX$DA@6oQla28;I$!Kvhl^-W~M^^P9iC2n9$~gL-A-w)?Ok7lI4j#Aq8XoLWT~{9%y*=J}&Ogf>LQw8(2C73gfhqa6qDipt5~b%n^m!YCFIOxsJ}IzL#GycZ-orExWI87&WUx7BP4M3djRIUkG?A3%&j{V*TCNNA66TP5D1j5t^$|MIqVZ75{KjO_Mq_2;jNgk{@D?0jJ)f{!5agWZ$UQbI@lM5HdzBJqS#u^TluI1CD&O!~$gf$iG0GRT}7qaKj23ewX;0FTnw0r|U0m;*A|^yG?u_LXl^bFl%hQ=)cf{lS0CY^Ga~VGz^S&Q8_T1F{H%et5u~s9jIjr6?>JQn&iE7Lz=upk?6e2I4&B7^WV~-6IKID7aXl3B{kfIkz6&9E_kxKkz34~A(c9oP^<G1Q&gM`GC?u4g>`PokOj*uEM}k5A<|oO+rXR8Z+xiSs@iPFz((Q!{5Pss^n?=nl18e>fscF<jSOw{JkE=t5|GFFh!}KB-y+QKY0P8z|4TlXlb1v|$!#@l)g(RDe7WhvbS(#1@d)3f2xpz%oFruBPWu(q91brvzAs*`QMPjmyw<1z^&EudGA5qd-;q5>{J?#^+b~K5#@pi)eb&fqt4yvAD9ZiQW$K-$OxJ<uWL+UGT&Wc{!YSKbD32C6RA!Wp7B%Z+rZNEuny<taDr?4O_~9P7W%4J^gAKr39e4tef^o81^AjcS4o!Yf%pe764|kBm1#UKO8&@@g2^t2m<|&GT@cc{9CYnRZwroykP6@GWnx0k~8uy#DUo>OK9M)|z8>|(yOJi+PuJfz3eS!pG1bOZG+R(pJf@D_={gB)dK50ag+LlL6)$8*(ImAVS0fJtY=a<ra6FB(bAFaCO85?@RkS*6z)_Gh?oHUM%B#G%|rzZ6~+yO_&?!bw(m)+l>T2BF;tJ-;WAEHT)7RQ<$Km;!hLXyB&AgO{D!W3=HHpQgnkYTm^=oSlXif#r*4r+Gi<-Y(5>p9RS#|o1^ltNDtM710Uj?^Q%N;S1>;ehCHB1$u%c|>l5dk!tLfV+DKBaHrN%D_L>4SayK70DL4D_nwkO5eM?EA+@^Dw3nKn#L_T4EnpTT~2Ij@G<l^f{;7VSf}a||3Y7jz3$*Gf9?hrZdlrYT!#HoIwjN-Q1}5rTN9J05!?tio3L^PEBKNymff5Xf#r~Frf;chIqYY$Bh8u(F36PUgyVfHG`|RP7l@+69!N`-XsPRD@mx5V+@{yfq|$E_Q;3#>7ptMNS$Nd|_xdlLg+^IW`DV_V%6yS%(GFPM%}B5ZoK1r%%YcaBy9ekCVzvMo3_lUtHFP&Z#KV~Z+7=w_*)yv}!>O}2E;X;q4fn}1t|W^A>Js>xAY`NvC`T~DUP+m?MxYW+0zUngoornU#;Q^@dpNFFW5Y(^jfVp&n~57x`;7_5AFs|xvz74ne3O(+3Q?6B1*~RsrA!U$+g;9kj()<+?+KrXR!#_1ibCF##)0@Mr&fm7>#A{IMj=ZiB{#*7Mm}!lj4Y9ElSRW{Sv(>Mhqq<nB2YMSIu(}65A0UqCijD7wbUT|M#GKwx0_ICkw%R7jg$jGv|RLYC2-D>Da15CFrBtRZ6WQ}#!+1UaVsKi-|>vY;aw#Em_E_rv)c+Ql;7EzOp&bh3TcNUZ9J#~;LvH4To#LIsgxG&{|kji>saNv--k}Z%*v*?n9-k}Sd`m*<s88+5=G)>EO1JT6;g5B@)4+&<wR$qKZSxGc}^%vg9iWN7J@ZP@u80wsy~3>Ai+1}7(k@@)Zo&ce-j3M{e<oK?g|p`()hHzxLEb7dW6jAE>2e=oW!*iifAZ(aS25us&nxd>(pQ?<t)anl9N9;PQoiiEB}khSo3!&-n$Y61nw^204Kh}?IXfbRq}$dgA4EvUO*MNuy$6HF&|^;+h61e<@Ar?eon=P1NUX=h58VADQ_*vjNHM`u9Qvi{V4M2qA?iR^m|Mwwe_9k3a=-}O~;+1sL{ocd8#Dg&%ZDV>%P&wm88Hl{nM+)pwRYmX_`{_E(3>M^WN9*Hf=GYA)ry$*TFGzmyQ5?Pv~(+)>M*?>EhE3k1e#v9Vs)K8`*1^SdTw3ZR34ta~di{YRN(=%l0J2>*^I-tWslR>^|<%A=dGLCRC6m))(-+G@)aw(@<APaMqcDz$jmJfj`7?ZUm7YTvW|bSsGGQKQNkdF{Eivz|7?l8FgPB6t2FW8wJn>{p30tU<k%t3RW%Ttwi1a6%Y)V;>0QxO#q1*U~Yh}Q#fj^RMdqB>*#;CLk>z41!@(5i84Y<tsD0u$%btL4teV1N1n&zCwb~cWABG(rAAg^_4{VwuF>h9sN&%%hoi$Iit<gx3{e^0;0_%J@5iKl+a%Ii>+kR9aon>=jamC-CK)0A07Vm}Zyf~&q<w#b)Pq8|V5A~a3mrj&d>l@PB(I1i{1UQ>L-SV^8O}ln`A6D&L%SKkA+uhfVed)=bKp5sgJUKqEtB0UqkajJc>nTdSSJ@Twv69ma~hV9(TZaTHMPdxClrt?K*zkh#qcV4qSaRGcZJvNF5K@UkzpGdMN7(xeFfVS@pi31DT40{HG%5T6NN{U#t*v;jhX~|w#qVWUV6`7%*Z#%jW>}ZlFvl>+*`L#+{l<{^7O8b6SgaeKj@z9`Zus_L8>LD0+K#f*Dio2#Hxs2G%gZ{NI}${Dddbbwc+7tpXZ;G;_mLNqs|8-987BltC3eUGfvI2ridbB$Hz0CFbtuZo{wU&-gB`)C|z{v%b}F<+g4;ckC%bEopMDRGxz+xNj=EPOWRnVr04jK9++8ZfW7HI28UJrQ?E2=1QjrZl0(_HR1Xi=YT0NX%5;Z26iKcS86a;^ZG2|XmHX5miBM1=$}%89stv1qiArR4#2SMTrL%B<_q`?5LTbLK9ntL}RM{R{0IyB8a(13NDVCFe#OqB}dyaMkq(2AA204nihiEUt(AXrgw44NIXj{)}<I>|R?EFGqO~*OwD>I8G)VSnej9A84_5tI^ZYq3C(?=mNcsqPBxR+C)6q>MkP~um553`|3o5d<MNpN2%fjy)qc|H~Z7071&UAK9bFGk1sCD@m+CT4{#Xjk&mhi^4_uU1{^Y(I~tFZsWN*^T*M74ZV%CKC&NPmNA7fP%d$aOtBh%Hw7<3ou?Nf@OI5waEXCJMX$$C<WwjulnAuj|RNcJQ56e%zCd?bwZN80dZ;VSqFz)M@iv5nqE#cln3;cKOu7EB4|uQ!=zh@PR`fJcrLOZJctn#)c9to3JPb{ybsu=Q8e+RUYw%MZ#9RyCIHfI?^F-+X>f4cKab{rm0U|*kAfT)k$po(5afx}%J*f6CP+Zsgf<koU}$JFR^>u$IzoG2Xkskh?2*_DtDtq&`MaYrv)2tuyl0^6(*IPY6~*bDW2Dp;gTH-2S?w44CY$JV5J~D$nK}1TT#I$5q@P?&0n*h{A63NarF7LsuymEl2$cF@ifQq<i1c56P4t;)hbY5?34k4hD2$F8bxIESXkKcQjbATcaeZuZY-6<^28s-Fmn5L%spM61ypm{8^_CYEaK^^koP4+u^c>W)C;!>pNpYQPf^j)7T9wu|#m+MCFs2UkduU6LiJ=Tm%Km@w%bnkIH<P;GHnRpeqJwL+NBlPT$FBAQyA3Gazx0x2{<ISGe##jDU6v3B#hFMqA)JbpG(HbB&c4_YF}O4f%AQ1VsAN)<k^AUgWTSb?1fm-Fa%|$^V2>q5)o*bJ4|PHS42#up`dG~|n7???NtX0sD06PR61kT!s2cFZ@dT<<mo*Nm1R@O{I(vXo4N12}1+NebuswjOtN&xGsjiFCY%2X~;c#eU9x?dFE<+x8taS)QdtIXY4@i|6Y}9<+k?uMf8Xo!FuyfB5o<IP<TU09^EsG&?kcOCv_3=A!Ccf>Up?<M!qQ<Oqj!24!YU0p3rzp+5|L^IWpfRFu4KKo`VClOgXL*l%a9E34_)wj5HdDSb1%KL7=)F^QcB~`MUKBwSL`grdZ_@F%joWu&g?K!nzV9M?p*UL~%JdDuffZ`HBjkx4OSW;v0m+{ECHip~>u!`nft<Gr5c8af&N|qQFLiMDp{hI??f!zJ%N5~81JKn-Jq8g_qP@lq3XgESa`}_%v31G%mO)u*eOn#YpI$Iig0R72NtCMKTC!L9S=?w$&OZ3}^A3FOdJie2>5LQ@OE>2HY;ES-GPWHQnB(=6)0{1FRdv<Q`HU+w>syWn1#U6TUk_6QqJz^pccOqt*@i`{UH!#8u7p|(Q%*`2t27ZJ7~7aB_4`=0dyj1urZ@ThW2nX?HZAPc8yxyIg8!$Rv!nAM+LVij3Dyqkb}H#USovK5a{#cAr>h)(SNX#R@1^A1ub*6jjbsIjxZcibdYfjx?gWm4k}XetCu4N-D#V0x4C&58X{aH-g!k7i`eLOrDb?0TF%iP}($+JM#A(LeG+~1<3{8cw`2T@)T!E1cEM3G$4I$u%k_e8WjVJoYv`KPNy-#~qRHZtdIsw1CS$y8cGt+<pO(P5hfs@${H$xyeY)ro#DEUS0c5j~{wP%3F9W0{16blb`F!SRxRqF)^2nYZiDGq@yhb8&~+qPORn#|roaw6z9jpq0X<#}i-RdKh#^cM13;PM;0QJ!J*L<A4z=J|c8bPDdL#K@!%{2v5ixk`_t2Q7RIODO;MP(}<Dm-Cji&+raKOaOfGYCzYB*<>a6;Dn9r?(GO>Zd4eEmTI6Z8JF{_Gh$tHJhL1T=C?z2RTn|(c*LXONpNPZ4ekD|^b`>S2_RUaN8JzRD2$}}rX-Akf%M)mp?W$vCi8v8u4K*}x1TgR(mrl)6yfg8TH^mea`C7|rmukK$TaTx&itdpsK&9TBwdQ~Ty`TbI#xG}+F8Eb4S^;Uhjc^7v1A3@yGR;Z+B0l8+sqzjz~LQ2FI64Mxsd1^DBloOnL}sd1m_OMISDEzmfP-+S6Wb=kqi<91La0&_i#@JrArYC4H|dQqt!5hLytJ@JtiC(yi`dC+J-tKWF3R*sI&+UWWo>=>!PWTN~fg#8>M1EwbwciSM^9u1(_vb0gCDm!H_m1rQ%<k(=2lujd$N~z`;?d)ysxL&<|r%RGBU$UczTBE$4b*B##atPcW3#o+nnX((tC}lyn7IRyn|j^=FWRw1Y+wgjcmpCe%||z4F#d9cU0WWMEPe#?LOLy-OMK`=O?yplkYvTMYE_*M=dXzBbUuVSYUPA*BBgq1-WZQc@!cD_bYi(_9|q!)O-l^>RXjjAflmBJF_ibyK;S7ybQuoLZ?{98aq?Vyu&eb|uaOOpQf+<R3C8euw}@F^?2>VNl$#(CUC=i<UHdPO!~}UY&lega2_b9bXdwNrYo02VC<9Y<Ej7Qcac)5U<hC6pj}WFSvzgKrJv$8c4C<(vTbb-UouEp&r{bp2SYcUicDVF$Th^W;eob9IuE+w#k2=QSPpn5(O_`uyY<^B2cOGg9b<ji&~bugg{4O9rPz`9C9N$5vyf=zYs<IlXrqSu0|+Q6i3jOqwCs)^`Qcm$;arN1}-yPas{$GV1fJnaP8MPBtq<wK0|5I0`@x`F={6jA%-bSz(|UccKXN}WUELBe{vw0+;6DS<tN?(upfk8vW&sa(8fULjV`qRP>79nM)NDOSN3AsG_Wk9Ll}#XvqU%=y9VL99q$Xm6kqZ`)INlsrjJ`bP8+*m()ca<HkU?%xM~^^1hzZGFi1Q?fK<hkvO*!z^wu*MU9k>je-T+6NqcuR2`dZ6Egc<E?z6m$dWRm!1HLth^W;e>=4ByU{@KqEP?iuE(e##MMi9(`I%?88ixHK6l)HgbqsC5>sHsGo{>AZcl#kxy=otyioh{*GBIJy>04lu42j8ZCd6FJWtz~i1+id|h8;XCt>O1x+lrvz5W9PE)nf5_J=n-78T^I6sXc&lWepjG`*t$Jbbn>FBDM*ln{Q5pm9;xKQ_r9)^WZD9VIU)74f_S3)bb@*aWTNWRB%|d>Q7XSp4&Ueqb{8*F9UBS+<DMTLxO;}TsdJp5E+AZfYzMUnyM)0%ndt-%_n>HAP0x0hH(~#kayl^V^~r>3W$~%R4boGA3t=}x-yBN{E!i1^O(njXM8X}&MmDYqX93f;%2sL;bk}^wirqZ=0urBNO=-8D`a=;P$NwJs*8rOY=^TrK7nBhMO~?guxDtV;SVyC7VS|r{N|ot}7qGKvncy3jOSwn70|dr?p#J_1E1=FtTuDM%p|N39gR?oq<hM$3zN==<)o(`cON@_VwhgrT_0Vi{6sNly_+``JJddOXoouG|w!OXTG|)EaP9H~kpDk90AUC(=;o~Y#ty*zLo&9TMGs0oB6nPJ)EYqt=iFFck@nZ2k%kcWBqExIVak`{W;}n5TVYUiGhdAN~r-EkSd?S`MWUGSNCK-TglgSnZW%-tKeb*CU56t=2z8g>L>6`F(3*sA=C?*b_bbwfw=4Mcv@cs)>V-3)&BZsUp7>X-Qq<I4oK9^)_F$cnR55(Zv{ewz9HgW-8o1*g%@;>I}o;aF@2D)&8WQua5(oT%==e2qCHAW-ir6;?nUvN<+vYiP(B@5|x?na5aP>%l;@o^xk(w)bn^L)Dv+M^#tM3T|_DnG;O(Mf70=_5ZA=+*V-+w5#@-j9UkmzV}6lkJTTax^pf=uXlLC<=DQ&m{3NhAfOIA?Aj7Jhelit<%6FY(DK1aONP5!sY{yprDZ?mWf_Wpx#h^=wT?t#D$1G5b3Uk-9pmF$#J%*tdssNAN*ce$PNa;L*Va`THEa}H-(+MJH{{^BcqQQc_RtMa0P0m!Aooe%>`oCXYY-)@YS7fsEWzEY0@2GG9{p<lDCVzb4UU@^dChX$E>RY=K7r~hO;9hAd!R5F-CP`RBnFP^Z<HMw4<Jh2@^i_BEmuL^a%iN(ica>pRj=m7$h*(HYf*j&7uL#5swXR-bGkxQJz9?hAS?~eaI)AZ$$Ac8l)?IcDvqqN^Ls-joJ>=5S`JF^0$i+Sh^cEo37p$yB>QC^u@Aw^TL++iCvadqXFH$S<Kj1gEq?^-klxItZexzxDoQNk<+o=ZG5hie#}H)ZFvGmQk7Uw<pJp@&|NLo2S<`<O|5ISPU18<(LK(H>Z`9F(xSf)O#kc}%&Nm`>dLe^=L5y5rK2cQuPdb191KkGy!!-y0qOH9mP>3AxPNgBlc#!<$piW)W-3FWNU%PCa~v{!&B9o7wS?~FY}F%KCZhr318gnexh-P5&TkHME4{sTpq>~~9>~DYD&<@9=g>)2TUGAlp#VvPDHS>hX7mA2Zi&~J#z;&WQBxUaHv(DCl9JGP+T{>8<zLZ8_{#DtrNo>`f)i1?{}jXP9nFv-D=KK%?%;gak-4DJEr}i8#F3IZ+^@`0OTvLX<wSp;GSCB&5eFc^EtaFm(P40XfC7qxA08(#Kw<PU4#!RW{4&rsZG9wa_bmqS<-OXYfI{#|c&b5SS3aJ2<>ywu7F>AMmDiOs3Qi>617au?f!4-4M8JDjwcQnt3@>h^HS`IZrP?mb=55^|c&~nrk<PuYKwMH)^^NHpI*Sb#Piik=qk-Kb1YX;+ZKtRXqo_z_;z+{q8p|V9dM2mmk~^Y9zS(%K;c#XADo0c?k<Yt=YeB=~VcOw^f5{&}^0Lyd8}pK_SYcX_``#66eTXLHu^9lJ#sN6Dsyi7TJX~J^#YId!jE8a>6P@!}ZD|lbl~D;mXc=SdKN@!bW#azl2ti8QOl152K!s{|88BU5s00*v0jAq=f@}3`Yj`Fa18~08A%?2OTQ_53cdSY`f3PJl?D(q!ja#4NTJ%auC17T59CR*VOPDI5Z2r+H!e_$iR-l3JNlBVU{%^wWFW>Pi-|(YT&oz-DkUH}eD7F>t4QcyfP^Pb=uZ5M|P<m4TmbnpIDomOddz}_wLiemNX}mK=+)>ZdLRj<OwEbP($H=^Z^@0dnl9D+kmw-T+WhJY8g(aVjvzC&ki^V0w$p9D{ldOrFlSb2%hAu?m3@~G^3_0WWoS=TeMofHP<e)(;#we}#G^K4eu&^vpshZA-j*WMJT#&7;<aDfr;Bha&n8E1?fu~==qPLKMY-OD|Yx-IrpzE*tRddCx7BY1?Dmmc6Kqv_KI<XPGV+l67{IxBA{_MD#kAa-mA?EE3YqWMv5+N+F^rZq;eRsDT7zsRr8;l|>wBy4rSpJ0C<1@$}1MF2o!1EHQ27fK@jhc)hInNbxWJ2cohr1-2!tx6@aSEd(!vn3Vl+}Z*RArd^M-7uYi)!#^{|qGQSZ&KaG={A`W{IvMES_nroZF;TMt`lXX)}X^BnO9x9CuWKl5K!wW?<mP72&kx`*I)|axm^ma0$j<A*@jZ`c#&JUa$rhhjYa`$)Sxwth(AcDsj|Xe4H}Xd=y^)i`?-2q;E78(aWJAzh}lJo*Ak#^&n?8Ysn5HQeIaUm@dWP6$=y7qv`lITf|*{dPyyoPIH3#{$UL%P`y|?U;|VeA4o88n>FhKs?a5}n5XAd_CV+`3^-7PsG5k^@A9-nbd9W%M?Ep(w?lNQ2&c9)Sd&hFMUj%H0(}Y{Re+b#oM5$qI^N#hyfR2`>{i+RlSRigw3=G4ZCCZ5190Pe_~64(eb5V<<>k;IEZ$`v2WYK;tF2MZ@=j6cKclR+fd08a-h>9(e6-7?pQB6MO$5AB;H^LR8+5-BTgzEl7Z5=25zbQm1W=OT4>k*5n}=8$sH$G2^ALHsN0o*Qh=Sz(quP+uC-@0X=sdXsA>mQuF<vK!@Q7vyX%!-WT%0BC>hfc{#9x|MKnBu{YjaKpS%%R@aHlMNUq*e7ZGb+D5$n-2D!?1nU=o$Z&8kE1*8(JaGe0E1KL@YTZQ+3u<YIF~jLL1!2H9Uw(-5<DnX;B_n?T1S)mRu%aPjTtzm+o{d~pi?-ocv}hb~Kyw)}d41$k(<E<Lp3UikzZ@0f+(=VGgiO&?wn+}8n5;yT86#;ANB%-~y;00Gg*ScA#phv<DU<u@s(x`tNto3-bXWC+CA&=*a?ei;4IPq>pH@SX6(Gc&|BYa3KLWM1G(QzqSWwHBO%w=XqolpOdGme(DT)E}UC5;F20FwIXRmfa;;Sw)}|AACl$nvH;nQusr{l6=wS_1M1S5By9c5?r~2OANq)1uM1Rc5T2Hc7-K&CPR?g4&CF+nV@$)aBYJh@6OAJgz`qo0-aSVb7Os^DP+2>ox7Mu{$D3TbD_G*_*am(638ZK2$Bk$p&~Ye0+uqJ{KIoS3A(h|s#%qLwH?qhYa%5`f}@Was<TK%GMf6mtyPtzM5#7Suf3g2?LYxTa|W%2Ef*hcn>*<#dZ-7vdLE5q6d4V6HV+gO;*tG#U?@1PEkAf`71Sf3NliID!3CAK7E~tHP9!+eh;GM0OHHg}{UH6#0V4%W=#um+4u!P{WlxhDw^=qW`jD!&TZ)nxO<*VNSWQIZxOl85?@Pz*cij*C)9!u$weYpN*Q}s4{x8{BZxwoJ-CxvQ7bYI_xaCqnuCp?BTBIOJaiW|2xl9%lteqh)fVtSK2f;O`Tm<mIhHopXltO3nmiwoSB^wD5@R%XJyMWjyVC9bC<xx9phyRc@#_<z}peXgWdUGulWc|Ki8MzlravS>lAL6oky^7P#$V^^>ICcllB&rlNANP4aSK$u#E1TZK>BTTLf#c2pPTd4(bbMbJe!n!u0DwD!W2IbN4$kclMS<<=dO}aHFI8ClXeX2GB1D43s9pAh-x5psA<DO}mL@A)caF3e<{<()tg&X3^EaC~tC{7WStxE3##;oGtVDSBZL{GXC^ni?+cp5Xq+w$InWrV72M#wCIIa%w^9-W`fhUh!3UBK}pGBEpO7dAZCN)HJ@<*Y({ky_3k8qZ3NcVi4Z97lB00Ell@&ul`3r1?kul}Ra5BgzyfV4oK$pb?wXw9ir(k~-}K;}&?KK`m!n#Nm{5-xM`rU2Sl@J>1;6ebm5`pgB!ei{TDFgVdY;o&>;0QzBlv9HX1WW|sEl>lY^92ydfIS`XI#60{|?|hrB{c}7Ex}>lCW@=e3D%2sp7?Ugg(@=ad4GA-w%p=u1IFut6x6|rc(^Fiz5SnHU7<23W-jxU{;M1W(L4_dv0wTc!voBQo@W$S8np9Yh<zmJfTZMFNK7yo~>|f)uCYBjGAzHeyFY!?HO|nEX2BQ4gn<P@BFg@=hX0B1C5|t%l=gkB07B<z$%_){8lnev2*|~fPw0i~^kg^FR_!})R_S1NfG&N~z&L5V=DGOyPQ3nf!@!n?w(Xme*jKS+}B-W<}b|55=weRA^r=sPLvgJuVx6J(u%IJ(Ij0RR#4q-Yd2DC6ir`1TgWHP(MXAlIt7rH8{ZY38;LJ+sq0oKY-xy%eeSOSFd(Gu79Cm*&B-ThQTmsdFYnXg3JgXV=S9+H<hb(8_31X~lcX&?~N)?DK)isc#56qT=Pz_u#EAJ1Y$Kb>2Yka(PQlU8KqtIZ~6q-`2^^mi_1$9b}7zHhdkcRYoQg0>a$PNqS!=ppJ(7s<904-Tyc<WrdwK?^~VqCmKgnWwKH#aZ*W2e3WS*iH=Tl2d*NSi933uqR>1&V<xZ<CJ%2ne8@t!J^jNy))a9Lbu(=OM=1(F+_tHugXnc(P|fh@LSN65K0G)d!alW2&fq7@@zrFRoed^6DdHi=?$R7&`5fMq(-V^A;wVk$bXeG=#2URcvZh4?MWVhCTayqC<o{2*8_L`k5ey*sG$4x&Ul4z(?cEYnTwl85<xgmz9|VDdEj=BD}xjvM}KObm^pEqAn&xOnQ%a0OLlG)zTbn0j?eiFkV_wO&I|+mi6C|JKh{*&y=_!<#w&tf<K=TqC|*<vcfJH2YoY_L{!&uQ8<0)a=0;#vAR<X2g!kWpuy>UbH|WF6`(d(P$iZX;2W1u(-7oLc8k)Z$_Cx(^h7Bgqn3&{SBTB;|@)36SC41XH?V>X{A{y|UQoQ{yoRg~%c&yv|ikJUiuoI0tRbaCCQ=$=E3WbNp|Ei=b$W3oNitYACvoSM)rT7^$d33?`7*A$k=z|t(CVQ2RJEcyA4;8waW`meH^lTEx#J$e^2-E$H(<9{=>Xz5a<kYsA9z+wZSp<$7U8?mU8dH_=XrQ2p;ymwysp<L@`qw3Im;of+0aIEjp0W~cC;)lvJ<=tWtOFyo+nMv1W?F4(f0*5xX3Jb==qwDS8C&o+zf3%nE5mW^)8S@4>B=kn%7_o|c1p(Z2Fv?wXG%KZIwjK==%_Tt2`M4;1r$W@mG*Xuu8uTpDcPX?a9aA7Q7)yU#ts9q2p#(9Ci~byLBrbDA9vLc&=C*oX(OqAItWI}S3q>=I>8_dA%$_KR21A8dtKDxIq7av0~ba)M3ArHQ{Qyr>gV!7PqOrzn*;!*1!!BvMOI~oZqSkxGN4E|?HRp#rX!nA1)djMV(k1`h1Ha$n9cdPX!1;FsY2dc)hA<GY<uBqTL-<+QbCdHEK+IS@#^GDgq!#rS0}lN4lqWfBr(sDyIQTa+8EM>BD!EZB%M+CBdZlxf}82J8o}6!w>i2xv{b7&9x6XZ$l}Tj83@J>6+u?jPFU$5o<?M?Z!#uW)FIB}kL!GvVMVj~1a<P*RmQ~jh}EN3Rv~TMhuFYmthpZN!*6A^{acXbDDylmVpCiASM+>oBJxIUh;ny!XltkaVUAi+^;X3P%ub=NQG%0=3e>B4$@(iB(_og;ZB0ee=b)4!1i7K3&p-E$hmJOsOU|rujvPj42;`!FG%Xe$%3uA#d6v;eCqF|aQuvf)DxFPKUz6S@cZKgmFU?tzt$_7FIV&&!L<e<uKw+_A!PfSr^qQ8g`@qtyf~mORmS6_pA!^H{VQz#0RZ35iTO#P2et#3}6C!j=l!*Eir*TO~C>Zn<nnhJ5QQ`=@r03~rXqR20vxPSkq^QP3-Ua5C-2K$f(&fKTTDS2kn_xsZL;xx|n_h545E*q`%tt<QTp%|;1z{}}PPl<b2~rZR$N}wotDCsGJ+XvI=S~6T37@m2%B@Yru{T(bZ8wLaj^q)yeiIC!<qjDO0LQ5L)+?1tP#5KATEZ)>H(MJc;TeNnIGttDjm)_)Q06OD;VhdbXg?glDa3DoBZ_`HLS?Tf<z@uXS2oAW@kgvxu{Y+?YQHOt#3bZde5tZl$4KhAN>aZn%|_oiZ6h<hI8e5qT3XHMzNnGnc6Yzt*Z>%*^su|wbUpZvd09((KQ+!sMTysEc7PDh2>tpmyMre)dN+k;lb^)RDVoCGv)$Odtg#zCFV=CxT%aGeDs{-f$i71R3L@lY>VB!clB3T20}ZOtkv;nkAIX7;EfiT}mX49Eb4l}$MnhQi&yqO5Ybr*DQ>|bsoK@WQ(R@qF9|sGym+mk6;}k{UrT;Dzjt6I)a&(Az&f8RrNkQ!6t5_Dw|Hwcwab#dLN|0y29A_NNc`Ex(`Vq~|oki$(kT+y3DS7C9XvE*?_MnJmYQ@|{yK!<99gVk@fT`%x8oliRweDdw*^U(bf~f-E`}&#a`ya&el`);mO=`IRky68sS`!cG2UB=hTIm+A$2S8$W&a*q>7zx=PDKel!0>HD9s~Wthrlmpjl#GAU$;Vl!0HCrBVL#R_$E^{1SdTytH|Aj4GWrrcSUs27czM45P@OeAb`SmS#%vD`>|9FlY8>~o~lJ?XeLDSK_qAYCNcy=oNvxP_mZJ<Kf!tH)22DPU<D_-cSUd?$qg+_`DYa5uUc~8%M`hu2OgCre0A2#CZ!4Uwj$Nz;dE44e%;^4g8)rFShKvK@Az$Yd)~vL1jSAO^gCl|kHpJe7~1};1>}*13ua^_V4*i;>AXd+EkA0IGssjhG>u*oyYKPauc3-J4w&Oq(<aco1eN@yye2~guuYTO&cKIFe-+6v&z=Jsi|8pF%-x+UUT|IGEAQo!;CU_n1ag5CLSw9kXFoTVYI-k4r*r{4vLl3GrqHCaS_*VQhyd4)D(aefAqfE_`*rpJvlv^Kef{1}3$VXuxyh7F5OOPBSXaVw^#GnL3(sLDsTC;&IX!P+XhZE=NJ(Qc9;(S7VDr3YN1gEmqvn0`8P(iT=^%pp3Kil6z)osjDbCNfwn0rB-UWx<YoSS2b`z~aV69c&M=PI&9`!52zYCkrg_~J6sh99idC0P;3LHvUN*jrq2%&_j!&WvNK0~SyF$f+FC;OpM<V{EL!A0H?rm+4U44H&~R5b{ogFE2Pa3Rh4OINMkre01`>wi=jvg22gLVP-zZ!?~Q{(dn0{^9wJ&1m(!7`oOy&|dYHgwvz{(T-6tWsh7mVJX|q&@cjt)>cBfgh}jf;Q3_=SkL=V^=kIA5wmF2uQ&9!PJaHc2CPoNx&Qh$FWywveM4@`!->ht=;?fGG%{Q?nE69jfRxn>7v1728z1AV+7~b4-BsUg0z4VA4LzIw7pQyS*0a)LPEF=^BDWN!W8yo_f#SY+(!}LiQDqgQ^=wV%<{;Nqj+eW(Za~gMq&U~zb;P?DY3IIubdqXjmTf)7&=l0S9ZttoN7gt3ChO1{$3)%OYD|9QExqv~i&(`+tq<;%%jfj|x#W3#KhoIFW0F>^zP?3B9RrWE^fw-GL4koKA~KpF{NGujpKvGc_>;^0XNLx^l~dnYaH9aw3oB^=h$E9Ayy!b|js-###YI%o#6?W5u8>>@W@ehRWt+TYL#IJJx0p*GtrdvQ8Xc*YzNnIED4JYsH8y6D*1cu2TAdfC!a&b4Vr7Dmp$}9(5*4$1f3H2G*3IyirK1`dH)-Qm>}e>7ln5PItT=_wp*BGjJ*HdgcwAD*EjjP$d^^1j14cz+iB~gJqC;duI}*=g$pbk=GI^}6V%8D!`Ssck^>wVMe}nw|sd8Ls5`#N7xRMCJek!Dpm*}F{vH3D<8$BKz{oi)wh*QUiFcOIQYkkM%if|=t2j_#Vs>y5Z9`X(Q>HxFRUI?gpqKX>NGkWV>3f(3n+5_1mG~!mnLjXBj$7(||mgdK~+y}Jo>=2{d{4YYuAb~iYZnyR3mxT(h_rR$%7WUnX*cC_oLJ!(k9v8ggpXuG`d|aRJukofwN8R_ezFzco9czhgVZdHD3_$W>0G(Q7KxAdc$j;{b(SN{5dhha-ctnBkav5OP!r)F;Apru{8+0Q`E>4a@pohyN>!fs{kDb9j2O{cT8JG<Iq}E<b4!Em$K#JM@xg)fbl3XO$g*RF#qGBvML)EF?2)_9wl`_I^&8E<IJGrbUJ{Ht(kT)6IkyH%YPVdZmGV3*_n>B&$5a@;bJb3fcjP~xfGoLqwS-xsCV}HO=ZbimuSMm%Y+E)il8%RoJa{g_uLjh797+^)J^dv%E*4H+{I+SmSjJ~_NIY?@{kD3bYD3dij4T-ElWS`t>Z);rGHl-g9ueYN!IQ)6CU)#sL%dhRDCe$QBVsf~BS_sEPHZ=4IS~y1w0K8(bp3x5{@n!T(<ygYrWxcEb;4;YK(4W52Z#vM;U9Ur5YC6IZMhMJ#Nog!RNIWavvh3@xF+KW*=Pw(C8mr#rG3DDgPpQ~x&1i-$I;<<Ra+@LKW(4|}y7(O>VCIUPNIRn#US0n>x>VyVV{IWql@%xk`exqpNSdF4xSoy!7niW4+B-U3uEwD)&cAnCbh@xmoeOvfP2m-G6>|15F~iz$i-hG)G6iu<#G5!XV2uyJ^s3eGhIDk!DvSNa<-ck`Lxebv5ifv>#IlhH$2t~W#L@jBY_7jl-3P^jUNovWbGq6n1tCj|Ox>y0N@0g3Vv;XfG$CvENE<G9BzbjRhNTqA76hDYfgw2q|K3uk#@}RR{jH1Sgx(1&_iD09O2xlMrVOrtz9G&++?*YO?g-=>B{#piD5-bjWyMVaRhB$<N&5{k$4?#KLC!FzFlCvxz|WscOQL$-Q33<AIGbBKZ~wZNq5D>^Qv=q9MsrG9biR5!CPrm${G8bVL1IZQ_1jHyL)BhTqPg2DC&6l_H4yG3(Y9OIGk?y2H)*A_BR$z9K}GWz%>`bSsTUT)`(Ach{z+LeqJxQ9VN^~AuqhtABBX}cgH+G){-6BK$mS4s3=|&Yb7v+A*urw0&qyKhc6Owsm!c>TV`cZW(8@q=HVQtEGL1;1?dbVs(bu0G9lyw58KwJ3*iolslcoVKDL{G$JrCBugfAj$Sl0-yOPA^;ws5@LN&=p2%ESL`lQiVA!Jut?*PI;fV%%Pe-D)O6aN-o|&`3G7KzFkdas@Bk1r_v0SR|PGp0b0;9CZ$2D5`zN-~cz_&7%&HM8EUF0zw{bSo<?4BAY<rxvQ#DNu}k1#|QO*O#wiHQ;c5cf~KwM0dfn#O|pogff}*kFAqnA23p_OYau&k9L-dnbRO(~9Dl3xuMpw;CHSFFUAUSqK<!uaOG8QuyL2aW+Hqp04sTe!u>~y5>jCu<KRXNPKbMDaQ9cV;Oka}QuI-<)Nu{ftAhz{V<6l8mYd1jVsW)}j+YDU>CA5vmtj56%^RGJs_+?P9X$KoEGBQsM4`rN0t=iHiNSR02!Q}qv4N;t~0#N7O(X}HBtTqVJSy`kHH$uz$4@os{!sFF-<6+Ze{O$q6%#fh)5FgUtLyHp|IS3l%q{Ge;TAK(`Wl4NetMHBTho$)d>I#QYc;HkeoRQ4od4<)mK`~3au7s4YP|j>vV`-76&k-a#X}ODgGA=XHvrWuWiEqj@mB`AZ5{a!>G3~B#DW<JdjSnH?;`drvj0M07!?HFARK&X88dPPcT6%7x+Kml-wCGbVc%q2s*!;m%#UoP&CN=u;3hom$e#ux%|2MbXvw_B2EmSRx7op+=!Dqu4FGcXqv2tYZ7laNuy|_*N)d~g9@LG!>(kej+5ybkxr65j8JDuqCjGm$w4d_Ivv01d|9~7_!+o9x4{Iaz$DQO{&TMmKVk3xlDa@L0sCMn^eANd0hA1%xeOgU7ZW3jq%$FNAO7ksidJ<4GNgVowId8BwZm%w|H(S5uY2S}>)u!JMfKMQsX9v%&Xm=TX&7^&ugGh?^u_~)XNpgqOJ86;x-4%j%v`DYx9AZ3iSTzSQlIcT4V%n7ujIy7<7hi;d+B`gjp?$bGY_5rM`+f~q?fSEM_9x7JoZA1}H6V&?-rb$o|${RGl9gb0&R38x`=0%cB5J+}v-+`4F8Eh$mVF$7{WV=Jig(}d~9EU=YxEAr^hd%Q(X_6cUc+sg$+z2;M1?FTGP)86TiQ~6x@ZU&zsou>uxch=2)sm63pSnCMao7~}zDR*eqW_h3C|AI(w_RtDS38V~;Qjp_3Y`DZ@cle2XX|2Ycj02ZTr?*bB<Rk6@__BRY)BC!JQy(Q3@244HibPMs9pKLMsWyax#s5O?0rUc(65dd?73pkgo(yYt0ugz@RBNjb(0LR8HnQ{-Er2enMkMJ4~yRMy4+dh8GDgpkDe8`P~54ZMg{y%Ftjtk4kS{2#b2FCLI%+m?nj3ZW;qLiS$qv)!FlrsVxY!N2?7?REt12f%0Vy3va8Cr-#eF<QOc+583M_dPVAgz)AZoXvU|=&><=q;F3cQ|UNvNs3H|GF9<B-58Anea(~1Mk5*-uVAA}aHdcOuRtA)Rtk4MNco*7W|u^!8DYD4<tSu&ZM{(TjN0!T-2ST!+w9a+l}dK1#E|IJ$kNWB(9Y)KUyWdn;T;g?}ajJD<t=C-@pWj)B8e%v>3rcA-Q62m<?Ke+xM<ps&^u;4eq#wg|k9h96>U!YA4R!ihD<SvUi1%pRDnZ3CaLy^Gp?6#EnHnE(+unzB3L0k*4AO|loHmqKZE`u2Gb$rIc4s77NR62_2Z3XPmplH)52D{xIWB-_^M<^vcdK)BL#oada@SJ+6kV7tm{FMgwC7_ITvv+Slc!jR-9Mb1b*7>1KW}efd#UAT#**x?EZfn&KHj`3TyTX_mdachTitf+y0`K^<d=l!g$^HET684H-ig#ohJPBLoaRF`h&{WODeTaw)2r9+bOq*GUpaSb4?XDwNz+>+vhug$gM3I*&_rSuKWRdU+1Nck_5E#shg-8(xg7q}*z2GT?Wq#vc8023f86(B$y$sm>B1Gd^hShtNt4cpnOlE*L1cNBh+jNRtaMNwm)va=a)^_n_s23MsQdb+AxU!q^49K}5i5U)z&ds2L5!^?h+!xQ#hfa+dUaDvo#>A)gjJ`-V;~A81Obv!~TtsqgB9MPOjg1DtkMnC1kbeHe$OEN6iMt_WOyL)ib#jN|o8I{G;ulS$j{~k85UJ1IwIX16Mz8+n_QYFo85Q99y6>zbGm)LfT^w#uI{Z+u;iM<ir2&sK6?v!?M2vVC%tI=3DA0P=i-4FD(yiT&0H-CQU0<V@bt)1CY`dO*>|Y=^)heQ~`%U%{QJpNemaeFi84Q9pyk+XJ6H=C5!NB7!=RC;+?+ADzz!ilnKfe5f4pcx=QHzSkTCZTus!TKxQSw(y;MU=f?OjQ<PLzYiLVY9k7J6h21>#B{64zmMSr5N|g;R3d<u?4;sFMPAg8<jX2ZT90z8*(&fJ@!z^@VDX$1Sq&-eVZQ#MR9S9_bSdc1jX9)rQ?xCFKgulA)-ql=*?2qn4dn4Bp^@4Sj%>%{(=eXCXCv7y+AbSz5@}+X!!X9jp?1tYeD_``ly1y<JglfO%oGfYk}hLv}O#n<3%TLd4~Qp%JTciSac1Q4)c{n5X|rl@NkcQ%KkDL^xiWda@%{q@@*rA)1z#wg8SWZYzU%dbf%nEDrR#8iloxzN6C#S~@_L177<xQ8v*$Qo(vjYzXwcv-;Db@TEhm5Z*C`1%@-Tqu9R43J9r4A+h}1f;3$SBIY$v^3Rdi0{NzYcgC)Pe*p!upltJ}$L*VO>Eq6cS_|!V&$E{9OW?P;9(PB0e_-m{x$|6*)V^{lU^@Tf(_r<pp>CP-Jqoz@MFw171WH`7JU1XqL~Q^J5D*MNfb9#Y2Iv=wZoq3n{njvV0^^l<o@a_@D0)uz)$Z=@osr+0Hr1ci0DudD!n^~Q1K<OjO`JTb^|(+GbJUHRGW1{ZaIH-1tCc$Ug9|?)i;t0OMrW6@T=Yo0`P-i%79fsuv2_&kE1!lHqakMTacsfn(8`Dju@|u{80M9Ck;Ws&K$O7+xx14qbX$>?N+m(_8mgK7Gs2FVuCCEgd=T;Y)<)<nIDKGO^7UUng*^1ia7rYfAe}ckBL|(p)xC2cXh=&USYQkWv!ZVg50{HUx$oZ6ou~YslsCPp{h3Hmr0Z4Q*Aq+x>~Eh$c{>t@)HA+(|0tOUcgbu<@L^GXy8Pxm@Vc4SAhbuC04BhnfYz)d57fX-Ko6IN<4Oc{<Vx42yXn10NFVe`noNcTp)6BN7d$OywRJHIum0YpAc7-n+aAA~zmJN#?N}?5c3MfF2qFJT>vBxD!bg~ph*hW(haQ1H@$QH3qvQZW;o#!X&-3t_CioAfp<}6VrvamHL*M$GGns~gA{L_}j)1htjp!%BAh#n8skF7!r2y{bHVwZolL`FI^GMwHB$`uAqA5;jsWBS!!0v=HHA|Q_J=O#Fc@P@(fukYbivSOI?j2x7IN=x>BnZNRF>f}TX=0jK9TCwE(bk2SmV>M1@YAFn&`%HrMZ;wo(U5XuiH1a5|4T^{%auMMEoj^{nOuIcC(A<f=EKtbp2ZhqeV-?Kq6hqYAJOFUm|kg<{3#`U`XDeo?Jm#&;#d7~Z*(PIjkAGfD{n<ikbgC8v9$^xB@y`YK0v%b99#C;`5xT};i;s1zj>OP8{B-KbuW8VkC=jD2<$+BzT6h{(>!$=f#GsbH{$8WkX<g1N|GumgRyEc^O9Ul6GH=m0g8~KN9EC@;jh7qpgHYTJ7-OoQ#CuPel8JH#WLmJjGN&!5YuXaa^L_4G#st`_wwPtKbX3@eKivK`TjHECzMeFYoyK(pY40~HIM|aa=Q6kzO@e}q)sIU@-RL+pE`W9LK@%23v`DpKsaUpe9_V%v4;p7O`u=jK4(i8YHhp_iBzu^()kqDSvf*SG0H_}oyk4`;`~oL-D~}FMt9WTqhpBam%uk+q_wA!IT<^Er)-Y4YvZmB-&;`vAy|-{2mAqjD-iUJEM|pNNsSW%k&uM<7$Fc@qm1x$GuHOjWQ7sKDu&65Lq_3*b3!6?DlH3CI$vc%K4Lk#1^DQl{?mT^Ii+=7Iac?t?mZHr61Nh%ckuE{rIpTBX%3IaA#$kEwdcYv*2P3t2=xiAQwfC?N}pA}ue5&rT3tH*=+Qs$8^%eU)BbMj&XG0XCwPq2{XHZhI>f(f=j>sW4^e<Gp^Ox|m8K!@53%l4QeXIo_Py=+PkntXV|36`e<UF2uCX<{w%GcmlXJppt9!RLKFWPU_tu!epF9RTbWOrocWlNu-Fy%K-L`HR938@svc?!?1z))<eo9B_b9FN@E0_D;N4$Ut4jh0eK)1I8*Nit}*?KeX9bnCPAV~nSFx|)Le1HTLs2Eq$`27(!wN(O2{kN4)JCV-tL|G^J78-YkgM&MH3<?S{;tO!$t%O40j1<NwNstK&koOYWSe?QbWqtGc<CP`XBuO-v>D|XzecI=sg-?F1&Znf$Ib3QSzz-4*e!AOA=UX`I^MgwOgqvJqWY2#Od)BWJLhp|a;j}$31?Q8}8wkASGs=Gh6rhmMI6wi(1=b;*?$kc5vH@#_Uwt+irKK{ulqf`=gztR1j`Zb%{A<@q9lLZjR*$V^lyXA1n3a|?vwdjp&<W?X5<((G!boLpe)tIGgWk=rN*P~LTDQg~CZ4rDC-}kW4$ZynfP}K`Pqwmc$J!6&LVQ%#Isf6y_^hjp&Ph3~RPcjF291tgTVgSm_PJ=jNTTgex+D^9rGwHmVf!@EQdLl33M&>gp94k*v~<Dedz&Dk5-9&Z%;^#msU0U{KlwrEcRAIbT95^+@9y(c%&AGbPqkCe{T~gcewv!rIp0PYy-`_NM`u)Pv=BB+XJg3J+UZi7woNG^0exgOex=^hJt{0%3!{Aa3UEFt!4lf8poa$*VU5^@1#kOSwym&5>##zY1t0dzG)Yi>&g^shU}PNs8&39a#wpLqRz|3W(7}i3kNUI=wLZ>^&mLZl(B+@IbL$=59UeM39wHRtu=-2q4&<$s&<Kn;gkOCOV$C7a3Zs-C<I@To()ZA#qt>w*p-aR7oWbwZ$fPnx1siRworDBmkZ{%r<S9TT3YAJbrN^IkLP(??>!Y-D@b18Y0ulKdF6)~%I+XoZ(yo@eNBACT|Aer@R-vqQO31R(mJ~{U(Sw!z{7nfxKnH$;=>!U=bUNd-ayp|vsYlyGrH6_B=Ug)U-VwHkj^FwMO&EcIu<%`^EUA@H&ToEb4y*J3|DKRUv(Q@uIc!Z=#0ha5-DHuWF>0N@mD>q_H5zHdAT88950x*U#4fxA`*v0vp(W$q>(<~SORyebmeaL28w(X>(oD>3u?d-`Aqu6n=Duu7^g0!eLP^~ebtw-;QB>=y!l_ILacAOG6%2b|*Rm-(co7()dnx%HMSIob@Li2F?%ryGHCQ~{%nj|bpy}WMy?ZHEGez_JP!vTy7TxcU$pQC(>86`x)Ue!)kB?3C37jBRq^DCa)3C~B16|9=*0qM^q>oDD=p55ojgGF6+kHbeA}39}>IaUwM(9D-i<0rdE6Q*^HCTjmLT}YY4)uytMfj*lh}%=g`F@o5-jmnWM@2!gc|e&sU3aT-7Gv*egDfa|0-N#FG7~km+9)QAqn^gQozAXHUBv9ZqmSw#s<>%oESUU}2N*n!hC@b!p<jIQ(GzyZ*gj{{f8D300|C6T2z5W!^E@$9XBYG7sC+j&P8gmAp8MR}H-k0=xfCKXG9lI~_<~o<02D4*+wj|*-3A>2goOI*t{|i3M~jM6;rvGNnT2IFzz0tQVsn{Lr1Kgdll3)MRAI5LAAQe0e!>V0H?|Dmax?dHTj>^W#R0>i-pHL*sL7A)h~OuP50N+u)j7l%j;HF}M|D)~Har{-MoTy>HlGemGo~-lQT2O=D$0rYO0TGBC}VXnEPQYsczV;D)(m<zvdHV=A|vI4KQViAtIefVb8H27LXWXV9Eq0bS5**aF-|+ULGjQy3PQsvC@%K~KoP(Mf#Jd|><R0pk5Y%$?{g_15YL9?fkD~U=SAis^Z1_&1jS}GnEkocUgR3(Hb!X+rEP9R!7Jk|m>|Has;Y(@2u|!d&`-=ckWbK?p0C<h6+dI=w0{Phf(-<l0#5x?^Xd-FrJ(w|U=Xs$sTzEo2I0C6aI@LKi-uLh%U*jIkHxsTWgHl&q3?7sh-MRvvjBlRw>1@OxNLax3@wNuG%b`+gmOL9!uO%Lmg~1oC@c{XuOk{3v;de!vnJme3pP?q5{(1#<ydqqx+A1@?wByVb9Wg!|JEMWMGfY#)vhL@-D^R`0g~Ia#!|%zK+_Fo`erBoTQt_YQXCdEr&$0|8WlsxMX)w?{51l@y^_U}aqr&y*6nAy;nViUXxMPZ(YEH`UIc~<A5c^r(S>TNC5@&ot(m2XCuy;FHi_RH&Le4MaCYK1UJRZ0!+>xzF3V6&b#+kG@K{yFjk*)&vWn-zdAjdc4gQ^T@2#q;-SM1uPG9(W^d2{(suqtf%Nu-q1n*uDAmB}x^a7EI1TybE7I&>b+(6u#B%|)7TlKtGO6ndBfuSP+fRl<10|f`YE<;3wW`HZHbOc0W>81hH8YLtsN}?$Go!id(Vhnx2eZYO-Hf*sf4HpxaqJSP9l?HUo^>|)H!JA$ah6`^7<Q(6OMMZVN@FtC_^U8&yUsnw-B!J$P-aIiuv2@XJ(U3HB_hVskaZy!_8z%sYT?^`h*_~9@_<XI}^ZWI^8NY7kfxMXIBl7z^52I(jR}`zNiekLJ+K;|&qrwY$^VW|<on20KkaP}3_xxWUY7RZxnB{#B$hPLDKAl{TCwiiFqv3o1x(xlSb<Wm|q4#hGnvMR=L@lZ!8mB&M-?G+=(<7>>Nm1_eZuJ(JFx+<dkfd7=<wgp^a~m(Ar3yOFPYDSLse(WDd-`-Ru0%^$;ywEyY`33^=^ib;M}Z_g+7%Rvbca;&usdfO@pRF8o~N>5F<!Ts#@n65?pl&6lzRFaolns_Rma9tH>6o_Xn5rFepc&)?uhXrv9*4`yhrK8haxVd%B+a0a$uZxfG$TEq4#Y0gQ7GPh8Pras^dq3)=z8D`r(7_G;p*(>6!4+x1@BPF(AVYZiAa?cWJ$Mt9LmpG2_cF+Qpm`6B8Ahn0Q7(?NO+$%Q~T<FE?iD33I25?qFJKJlEc)p?i0}xsh8CSsZM^#UZi);t`vLlDHP{cYV`u<5*i@bO*wsVN6qp(j<_isx_z0HLd%uPV*yfGe!+KYtm3mF~nm055Bm7z+hl*2Bw2)U@(~H*P}BXs+%trMKL!B2K)2Ik{fzcsKb>yDA8cbp|dDp$(pvFkJ2=aqMY{xRdLsQnuGBU$AThl%-B)fpe<OshFjgoqOV0iTvZM0ax#+)ML+*MU!5B7?Z+psX)FCXL+D^IjpxOKgI>_O{(#P##uB>L{J_(1`lTEm{%$Zsk5BdZ{PEHA>O=WGhYvf~!`->Zm7?|f(SLL;dRm1~jE+9|=X<=j?*HnZIZGMMYXJdO(#SR*<OUqq4&!wG?a_EHKML`K?*VaJ5cN8JJ}9G?(_QqGrc_{>ep}FVY}SW#+L&4PbH{A8SRGL7sxlLJT2sdJuw4zs>JQz)EVJ{8PR1D7ch>D5PZf#|&Kmn6eXy(#Zf&tg1ykedq(5J+av=&RKW~PVF(C@&KGXSnj~K37*K&8VEjpX@0ewZt9vS8-S>`r0{0BFx2Ik@A;5E@K59L>c(w%huMvoenhQ${yGX2)QGFC_udyk~`GVD=NhNV#fBdYdC#F9WvKOHuY#E}Z1=e8;;p!;1Tj-GVpj9Eew?^S<jIJ$^?M$t`<r-?0yRa0%<rm@ke^jG;k+khUUFaRJPl8NNucr+Z16FpLQlwk<dN)W}z@lrT2g`*72SYr?ZWdsC(00;m8vz$jgDqjA%P}zsMvx5CCDEP`Zhug;dgF7X;qu#DOhqKlV1oc9-Y1$8ao6%W}*$b%{sIW3Lj|Fwc(xiq<@5Lf<t%(wcicXGu{VH=~&+*Hd%FxX#^vql`;woq~M7K5tfGMpc6!(SLAJi(#$$XP?hM9T<c1{R?W&=Ml2G2gS`TU}ZV*`T0lmr~Y;MI_-uqrQ|rDHRFjw0{Rp@8b*&Rk+wRD>2^@?`6zyyV?F$%lNy6j`y}ZU_*lkQIo&H}-HKVTN%IvKl*xPWHyaMy=STt64!AuQJ_zH_lW0?*>K-5^INCz@b@^Wpx6@zY<T1*1u*_F(NKmCJz(4^U-MK&%#Z(bS0hN^l`t%LK}HnCSQ8q(&_*>KZ857{3_~TD9Ajq#PW~XH|B-HXLubR2RO07Mk7iC04IZh8n1>w^+8mR=b-MX!O1}cfLa(kS87V>_s?PBm9}B&$qXoyf#6nR%_%bMo=B#7j;ly8mEhn76>@pXI;>x-VqKmob%U^qoi+?92UydDZ!$la!(vO*oK&m`qJUy1u=DXO&NEkFmF?C-3-^oP`DM81Q<1pJx8)&2`g-r_ct^0(qVoJZZ%2ajp^tm1WeGad<SF_?RLNU2yLsp$Vk#2zH1*xvY)R}SsG{Fs0oZ3CB#+~ve#mwhbg+NQhNfdwtUU!_T5kT4^iE&2)+3!V<c0<0igo}v>B{?>rtqLx_@#Vd%`_=*?dBIAvO8(->R}CO4mGiN{vGMN{v6{`0fVm$zlc-NNlpc4!Pm#MilF;-Sx73O;gbx)GGm8JER9HOk{jCt*zprVoS~$jql%T11{6gV3ALt#0W;&=Rfp`cCOs=R)Dxc$U~LdxU9dXC3>_lEi=q3{Ut}iae$$Rm;UaTR#STw;%L0&79&+EGI2eW&9ux#~`Ft21@fPQteE_(vdZ~#i=bVPtIey}Dkq8^5USBPB9Z_4FVq^M9Q5>^_p(Azf5$BUykS%fQ#meJ!>{FX!Yen!4MXS$~(Q1yfZJd1-;@~)ZGyEMCd*CbUt5cF&(AkVYnyBXLba8Wyz!NeA)Z`Zxvhn!tJXhvYiz~ZULPC$^WTGG++HWX~;xCZ+o-|W%^jK-Z2S+|)rB(G5`YJUnE454PIW&L`$>WItvz59oghV4+*|!e%JR^>;5W=99CJO8kEIj1k?=8M!=4{zQHU)9YTsS9}+Rpu!6$c;9SVxta&3<2g+Otl3t{AG$-8dv9LJag?hiM`e!V~5ed8X``c|R8)DQf$+=}5NI*?OMfY1W5B#8b7BH+H3p)yT2G>`3}l9LHr!Ko6!QP;MW0EwBYh3ur}@KuXFT(;@<fsCLfod%G=vg6#};s&!sO$j2+WLrjD<yHaZe)8j@{0_EJD4IAtMrymQ{Q(+vG!qK)Adryvf^yGl~q`(GIs%F^!p^9Y$e!Kv<KqUxCHM7R0H1P6u;t_8$Ac~HKkN2U#F%L*6(8Jx(o}WJ=(30}w?utc`)V_^RhgEs_j3^R3DL8|qxCQ_FV>gM4_vRrC7KkAdqijI+F<L&{#%nz?CKjHSFGfu+oXbgsQ|Gw3xG0TTSPA%hP@7h!=;<;cd6tPuw)EntMf)|J_fr8|J@ppXUGB~RTek~Oe@)uh6%TN~x7#3*O6`Dk*D9aJpvHAJX|QLr%mtX{jdKD0;(c%5M1}_$Bhj5+S`!)&D(!13gYNVL%km*e1D*EBPQI_#tBN0)Ayo2~{dP+bP{OnlG%EPXo>qt19#3J5On=L0r}dCM0fg%5D<<r2S5K$YEBQK9PnZj-Jn+TobsPWBvQY>B{zria)+KLQlyu(jZ}Ea`Z8nwr0r)4#EF&Sl;#+`k<Wd?ITzX#sM6hi+jYZ<0Yzqtnq45A3Rn)a3sA#fuK~{Wv)Ii8ihz|857WXSI#x^%<9bf2(Dl$aatVz>63L3)Zg6f;X68OgE_nPv<OwUmUdxE$XZ~V`KYGf2n@rS_iQo3#J4(_gQ=oJ%fGpQNCj%5fCfl`jM#hp~&9ZH0NYwU5Zpnx?q?n=?;4zhp$%nz7;VJUiXq1a@fc8ZuT0(#ONnyGc)%@=n>F0_%_%tyoXKgxl~2<08C<$SJi&iblaDlKYv_H+>tec2YW)dZ}^g4Q&w$*K#uzDxNSZ%JW$=BdRo7q3z32z%V&po{8g)AF4jA;^p#6Oo}8&Op05i+rq<OcR?l0LY^$gX>BR96Z*};Cu$ybkBh7%XidZlYv4l>O39AfJN>dQR0;r)<S>e!%Pa!vAs@tHE>8*hU~CdJuBoUwygGI@q~H#5GheQri>XFs0a~bSj*kVnN$$Dj#Pch%{N0hnb$QoOHaU6g}Y0yTGw+c9xrs4wu|WdHlU4wj$-Xh$k2|EbbAmMm7^1^Jh!H^+RJHp0CM*K1l%ArnIq+fBgRn_bwoMBcSyDI4+b1%ymE<-z7B$z@#nQX@h|{F8Q_R#-en}1cZ){Ygl^sP+j4J|rCQf()PanZ+0;=(7@A#IUtHM{qs)@s0{SDuIIb7|O_HYzgdlwecM-e9Ks43}cca`JQam)kQdo(0k0vwgE(sZ+Ln3a+t_}b<8Mgspfe<gW3+|(6nmL)OZ@t!+D^YL=7(kOz8zr3b;i4^ky2q6hbV`J%6pYHojSBW=dfS|-7C`1}4)CtvFe#QuBO<U&+v{OLf^-_(Q>*1^&0KTA&-Qv7WAHH=T1J^zKB{HEIN$svqyW+4`AdEr(>yRLZJ5)3)QQaX>%{pciD<jTvjg6Q+^@I<{_5uviT1Ib2XV)<sh_=Z(@n3A8eZh<hMw+*+u^Q;i(J=|HfINb&l$f2Jb&5&2ssPYK=-u*riSI6V^jLlE+gqeT3BN><?O&gL=;%c{_8gZY|M(f3dlnOLeDpuJG6@!Y|MRBjuory>RUG7mmplIAFcpSB#bt^JZRmC8Ntb0g&3~;Xq{PWWL59BV6@$XNYZT244&}bxoyr~OX<8TWJL~l7~U5?KTa;JE@Sx#+=8qutMc(WIu~8B`1NQ%gs$`iWZ|M-4vP2khVGteWhbyUjb^Pt?e#|$1Z4q9&<f*4&4|%~E2vX@k)ZlwS_T*kjyZmE&2Tc<5jxa5tg_R89c3*1hX_awy}>dy3^#4)RQRl)r_NZm6#&>gbg{e#`Q-!5-ZkF5yW9yfq<Otm_+2nmHN$Ew^af0t#e(&1==HvNKyh5gyqg9_dS2kgojUEDLM6<83FPke#Bvh>65Gsx*uxPU8jBLq2vJ3axd0zDi5me^KfnhJgY&Uc(ltpGS0|ea^1oU?l3k98&-oxV%%Pfi6R)~8h9leKQI2<_U5VD?RT-9DL}TY^TG=SJw>o`MN!oKhXc^PN>rps_^y4b=)NwUkA*mSW4ubqyGVqiys#^M>#rJX&9~f9H*SH2P;H9G=(CG})p6$Um1N~?F^qh_eMKRkRv9k8A0Mk3;_~o?D3;*YWBK)3-XH+P76Z&3F1T715v6TKjEJPKb9J4Wx4z#aNmqE6z0%P>jE+s$Ee=-@0j3k0dSiP5>&tDxsU=LjltB^x^nEp~z_+sJcFLm?niY@qRePMatQAOPma$=d{eVKbm-8(WC6lr#7(t`SBC#l=`W={1#YCg$MCs0Y83xklQY?~c463f~d8D>`2>}12W*!tyNSnFv=Gd+2{<gttKWnZS^`5xD#JlvixP0KCzc~eJ%IpeeGZxV*szW&jBCeo2ollY`tTtCuatWs2-w8l>@n``0->pPBu%|fpDF{iH0?<`za(M13DY(H~I95m&SiDI|x9Q@Cm2&xQQO-GeGDb|fDN#&kOO*(XlUXU)Z4m)&a%@9in)N(~SWKB-d)P+8)PP!ohY1^oBqvwzYY9t6D$uzP*aHBnMJlBK3=i%v*jv_SHsP~DWcCd@>R-&vgQ4!#ROP78O^lf>V4I6os*Q{%%yuUda>#}k90|QwhT8wgSFL&QtwdbR#9foSbhT=B8a^~*@M$r-KHE}wkT4EO0l9%d)#JHo%YgkN&=F{)gpE8j4JKdHk60SxdC;9@a6x<sYRf+HsK+!%kr#c}10wC!w=SO3VOh~2iBajP7NFZY_nm**Mea0q|p7*QB^@|f{GqHkLOe`otz`#pazC~lk@;6)nH~x<(Dn%=hQEmFY`c3<@KUPwPg45{E3F;9`|4Jn5YB#3ab3bx)5Q5d72~~ZP*QyJ;jg4O<c?E0gz)l3a7hnNL)m*R2cm`1;vo|VDzbY0r=Pw&gUxSv}U+rP)qF9efY_YG`FwV4NBK^#Cv}e728b5hgVY=xz6?;Z&SW!4IzWgZ|OMo>+;&3K-Gj78Ud4X7fdRIsNm82#UU(n7aoB3L~eSzqo=iVc&>yd()iYpc0HKtY)ed*jYV8a)p)HXWtMr2VII?z(ZG60>Say~~n*i}Gh?4xK|<mNGFeA;4rii!hrPbw4|bPciozW~de_tP^YX&BXm6$&*@-GN{(R=wm^ac;Of<k7t@*@DkbMTW(7_%&6$>Lfl1ReTcA8Wq3|G=LyUU_=>%m4*LD?$Efx$LT20b@%r~>cManfiPH<c$Xij%~29HbuQ>^5X31?*2SjC8V+)Fvfu0Rx6&)3pH*a!EZ#E6@S+)jd(lJ-o`Nl+j%6OYp9iFN`RQzw>|YpEm0^^*gBpRt+EIkD!f0@@mQznmu{JYxQQWoL@Zz}ZYK11BM^^sm63vq<|8s|iZDpJG#5OaE?PI{t35Hgs@~im@bRe-nI+5A7>pCTr?PqeV)y07ZUH2n4oS#wBrsZ$RVmjT5p0sBQ=?M(GbGzY%LA(!(%6E(QuKea%jfR+P&=6<^MO)XvZrY-)@*o3S@8o*|d;bN_D?iG8DA^CDjU=lfm#yV*L9la-bQlmQgS9MZw*-4*GiJ4*pi*hI6(rcC%t2inCw|}I#yzC_K8{AMsmg2HL(aP3>CJkr@k1)%{WQRLC`kUi;Oy}&cTU3GLvnu^b+#(|0eu?KteC>_vl2;*sn1u4^WepZdvsTG#D^j74GN03=4Cr0<_eh`EK6q{P?p@|Er5y=Udksklpe+W{glsMQ2gfHv0F(^ydpS9nV^F9C7SMbRxc=Amxl}79eomBMhcxncq41;)127kxj@xv$PE;i4V5-LVR{DOVOx0i6>37egcLUanRtcvYSzLqCp}?<_8df?Xgqi7l%}^MtORdOvYP;W?}(u2>xyASapd0ssf}c0?XTC+)BYv|(a`?-@FMA0%LIm8I-eOc&EVgjqxgv2YYudWg}8MO$<lI3JTYXKmU@}D`_<J~9Xb9>u~re)KJ($UFt0#y@Gq$n`P$vf%i!5^!*QJ!Xk`Q@N|0Zg^<Hz^Q7~dPn24+ye=TqN0+yI8X$5y|E6aKkdY%0BD2Fc45BkHnsx+T*Q2G6Kpcj7p^-kz-_t1=`f54Ay*2iJ-uu-Y$1dzL=5B9&V0C3^3-vVHMHg*I&kHerQ->4v~0RT7$-a=QhjXFzp<H0oazfT=Iom+o;49{^?zBV|^SLpr@kC6Z)E88RJUIduskY3E*`iTy5DBA7^cS>NQlEFAi;M$s3&q?5dw(hI5W1MV<VGc6Ptvogs{m1)53vTA0{*;ERNg>Vs|1JT<StL<$s;p(x5;BvRC=p)pNd_=f^IT~@2ApQE6$OT~^vnZR&`4N_n*b%mBLW?jLS)m{(({1_kopSgJS~@DS~3Gj=zAm)5FeP@{p+&2Wlv^MqtMsds6OP^=4Cnq%!G6bKX4_1f-ecij}DU)8TR;((YjfWF1cSMva}}FJgzHho(>>Vv_i4!Gf>JbhLAxPntd6?gjvIfV@QFJunGGzOw1vqv<BEeLE?`Z>a}h9+6W9dk1Gojxi>~@93F{x==7)6_hR|>nwT>rBHi#2cULBDn9LQ=2g4Hl=74$-3r#e_<-AJqp5y{GNG0yUP8tE>yTlz;b(yfF^#ZBm3&5a#y!4{tTBLB&nsi2kEWAryHcB0fHsNT{RTD)a#(YbV>e0%5!|5#$xB6`lAP=e2#ju{`^#4;RJ5gHibBaaRAuo4w;X9)`PBVym@ql||VS-OUCIqA7YfQt1_L=^~=1_`WtY-q=ydhhYI-moYlYW-M2_rB}6<fRs4@BEi9nt7wbK_#v9vnYZNuC(g^5{Se%u@*s3-pj`1!tWRwm-c^MzOs(R^0%T6x^4><ksd{3@R)l$Gj}8kW_4fi?QAJF#OdM;d7NM!AVi6CpHsIx1o5g=|+B-p(x>KQn*XvljhqL|Gf|YL=>i3t({36JU@u~b!+8ss%Q#%<GLjr3bdGjT9K%BcFc2OW2;*PKzLW4wjxz{V}+nHTVs`K8>eXOC=)ITp<58Xs6#f5)Kp*f{vySyZPGsV#nj4k<9Q{)sEex8lO1~0({{Ngc*1UC7WX}_7%!G35B(SC24O8J6OH#X2-DK$O!+}xN|ZkP9mpzp-rb5J4j4$&^#1cokmza!66Oh*Kz=X>h>H!bYC|ZH9JZ-qTvRg<en@hyDazlcSYnsn^v^w`knYn<HiSzoFbncEvF<-{iy5qy7c}wEkya*VPL6{`?ev*9k5wC$OETe}p8UrkpXPyMh<@H%G~n6KRuEp6LtVN;;}ctI_K2$E0F>O2I9$h0DhZ$=&hk0Vvg~_;m3@65H<=3M>3(rCG_YlX04QuXMz0I(rO3UwAV*b&Ieoe)<-!nVXHex}_LeVSH3@jEY%PdpH1Q&=BTd^FWhJqHXC6qT3&sTGMknh5=*nckhha};sEw~CQHVsvWu={kA=vhM;G1tNICrgu0CcqJ?4VvE-qWfIw@#*Jd<kHTAbX{RDgY>cvQY5X%Lz052NNW_-@=ow=b`3sU%T#$gTH`Q6P5x|XGXj|5^iiaGpc=GG7WLTg4@S#2)Ws+v1mig2iJ{zU2*)~tH~te37yFZujEI*BC~4~hr#jdb4vZ`_o%FBx0)wt{U3}~XtO)&j#%Qv%R%iLx3JsU0?4#Kil$B~vaGRU;H7m8Y7=jCS|gBVVMkW2iJlI{Ly|n58h#AhcS<2i6lK=38}{94-Gqozp4&NyF1$!V<8(=8hI`U~<oKGDzYw^w5zG5Ny$Eso45=qTJ5<Wz=7FoJi5Y7E!eBTA<rpE*7<7AhYUJ?@zF`OHwXOB)_GS?s%{vc)+d^XfMjGqs3k-9FfL|ETWJJ#EdbMM%ApvomKJW-bDaz3%F~hT&LnnH-*q|a$3Qydq$B9(T2yw=-pA|=<|3mFecHks{sO4UVe3Q(9F62qf7`V#OuH;%4?@|MAAp|eqZ~Op}nge2PlNB8%`5E9kW`u93cL2azJ=iBI_ob|;n&o$*p5@xp@vrwCu?dR^H#0PQ(pJg5@QQx$!P+yUCGtHN27D<XLZ@&R+CsC5&A3%j1U#U)JRqFOk_>V}?B9ix|Hr?3Y{m$|M5O#E+V48!{(*(R<X-9=7VH+7i?V`QGeV7Gj1}Gv_V7vQ(A~KRQ~i$dijr7*0VL#2@buV+KqfvTLpIh{xxr!5)9vT#rU}Pq_@O|_`aNT8gKbzRUn8f{QIH?Z2m||Tjt8gwNah?)&ekb5Th%5TYoqJ&<>N;B!RkiR!u?*ol{Z#=3SAt9{K+<qGJVrsmBi%ck<MJ>xM9eU;8pwUHv?VXfq@0O#kx9gH}>YwQX9E1>?s|P1;kS_l@#U^2#-)*Km^Z-gW+mQd79Z!x*pfJOshm?q}V<fj3qyC@~U)Z!g<+!$QrrK;Z46v-_ICsJVoRRAr$<{=R8O@5R12_lT)iD1sdCcsmd(FM_U}|%DTal>&gt6GnQDT*yS!fmR{Jp;vdyfVmY(ZG4xWW!Dulhj<mnG%ymT0KjjF$g<w3QprjTmhaCUquON>9qSrFFlOv)y^&tO#KD-iSL-PQrtwLuIEoBO&0svK%Q`N_(N!{4r^AlUAd#!#lro$~C8HhIrGtEqMQ-57KaF=bcT%aFFA4s@J*>tvrUs_VsZ~Dkss)F^!=ZY0IMyw+z^fA9HcVUQ!lmY%U!6YC;ebltSJ2WpX97MsZ@di)<{9R?duX0`hU3^7uIBbR{^(n&HIWK#+4a{Xl+g+D<5?Pe@O_e>P^sr4#-h9RYLdWExe0?=$PUH}tC6WtrnB&DCXvoMFm<HK-1g%@J{-Afg&H`<0wt;#YX6j_Wl_|FJ&Cd2C+Oza#zRxy&kyaZOGP+8&Z+CTZ4FwYo$n|5&2gq|;{En;D>x&hhqHUN2vg(!2cRQJc(i>D&R5r+JhkcCzDNz4VM+l273N(yKlcXB7ibjc))5+yu{K@&e3NF9NQX7FJm>Pdzmd504y#KF#0S%ToC)xT(tyHV7F|hZSvlK6Og_i?vE*V5}@|v3PQ#<pb<Ekty=g_d*&c7TMq3ix~E{}+`WO=qTOb|6$cuV~<mOwHB3*Kx1xCJ%C2xMCwh<)cEJ$=_tQ7jcmJR)=nIJeR1nIaxkw2}yssQs2iaQAr>ZEHMgRVRAr1rI4P9n7Q1A#po>;AF4?Q+)??yJFKRD}U%isyCQ_LOng=&(;S#qLs6<&2>nZ2BnJ5&5miM{Gk4|CUNKOTzsL9zT(q7=EQi~l5%E-)2&Wkq%6icE{|IF!WpqQ#yGXWIx^R9;oYq1gh}yR`1pZJomC7s%w=vz({k&*scbajyN9yG)Am&*Aw{ED<2sY2!mX_s5Mt$~`i^G$v9G_wj>dvh{%tz*q7P$^{0r;0Pnoe0Xzs8#!=O<0?vGkk8B)!U*wXL=BhpnQ?SLDa%IGv9cIk)KnvIE(ZRMAHF}ECQcw1oR%*y>;X95D}1l`N_REXgu97s9ef3f+J8utciH9vx^pTx)kb;9_?2k4!NwFdg3ulq0GaG?+t{66X^N>m4c%YNQ<_%Oh7-{s=?v7kom3;aRt%jVQV&(3RRG!eTDcXZ`G&3L6-H!;rzNdw)Cs*Q6m!p=oUe!RC3Z08+lW&k-NH(MihEm`l_8g}|2O!#PL(u1h51_AYQOkH;4<PAwFOos&Abt^A6pe%B)^gz9R0#nYtCnDGn*SR$pcx$Pj8*k?88r+6go+k{iY_4V^Q+G<ZARevoHw&m<G<QpTDVLd!=CpOvu8C^7Qi&KQ#_J&>OS@s2nlND<3wH)$ksRbc;RL(Sy!p&j*9*xJ-7p#bA=%0+glGdU=v8uL<pCi!(<gq<F9yMeKF-x_M?hBggySE;Hau8a@<jyNCF(H0Xblz*^`$NiQsFeu;VA}dp^&?Z>gg}lgRYhM%99TYCtLvYT4@NknvHvuhPiDt=J^ZlMBGWCt~O^);aFMJ8?U3HjbJl&W-U^t%$dCnM1PQzW=&C(j)H0r1e3S|!qIBdmhXyKTrMD67lym+SEl}<^G7BU)qSDMcw6Kci7<4lx$_Pmo9D$jgcF+)Cp_X^oWvA4J9wpoG!0RW%kMTsJ`n-$s!~Sr;_Ubk8JdcQxFLs06B>kPhH(yy+6(#F(1C@D-z<xaJ1j#IFv;iqP_rk%vmjlGZBbvO2e^A-Vw9Y8?)w^dgrsO%w^dqzy-2TIp3D@S58cK-+jnMjPqWk<?}cdN>5;hey?oMRTW@n|JXnwCsuF2yl4&i)R0@2!Ea)!0a8ruid$!HZwWVX}SQ@e9y1mk)jMf*)+J`x%fhr4ey$*rfF-eLOk4i-TpDGN5|FrGvEN4qstQs7G>Q?@3VLpyF866<z`L1-tw6`YrMgJ)h<XaUpWsLMeiHfN~_?Jol!AS3Y*#G~xzCwzi6+RJCeQb&u2^4DVbToQz!ao3EV~Fo6lS+Gvl7Y#@$yitj?WA~Af`N|^(<{cef2ktg-lsC)rxcehngKQ6Cu(Cn0#-NdnX)A-afnnvPIq<$H7exfLuLWm??5F(0)87Cobhk+5;bnTBZBbQP<>VDd+o6$V3QRUA$>koM-H=L46?!Cj5|OkYI%xcd++d<mYF5%2Nf6%?;;7)IaH$|_V#^A#&Z*?lyz6ypLwHr(B@M-K^yLZfUZryMrDyxA~|~OCS_;3oDu(G<+n29y<8B&+vg+0M%z93MS*(Kgcz)T#i^zfka5gr`Ad&I4HBamf(ZTR@Y2&eg(-{kb_SO`<osafC}_6lVNA=`JD_ucR%5nH4273)%R*3`ItwbRRY?G@WWQ&Grv;}h1H2UkV0-zmo+bEgx{#fOCH{}CcFu%@EmFZ;Yc?!a43c|?waSyl3?!m*li%Q=TaS#od<p>_z-8#6KB9t4pN3oAeLTEhyf}DS5BMHt0)uM%G>9U07WSfHk%7H=0hzd=T1cECczaQr_Bg%&r-vnj99{=4y6FuUxY{<yI!Six3h~?wbCa0=21V^j8RZ8!?^iHrA-)y_{)!7!(3s7hh`?M4_<21*`h^p?@Ad)pdA?vBn+C7UNix>t>2?>;#ZRa^4GNB&H3`m`;u8pFiAuw<{YA;74t%ufAP{hD;WY0@iRY0@-Pf{Wfq`WMh}NfjJ)wsGRMs9cyM9LcS*m4{SSvOecn5ayJ_a~uh36E@&)1+_qKe4M+nQJ(IIO5bk)wxTd>g1;NPDqS66TZzXBk!;q&YwM8J454sF0if3&{*MA<cQYkgei=w6@ec=2^!Su}%Q<$iW1sia{zOH~a^Otm?g`?Qpmn(|@vgWavV>%)lx8%b|V_j1q;Yzalyk$9R<Po4GW&%|={3TH}bB>2*@JnkFGI(%LZ?w4jNSb^u=;XohKV-VfPfBa`05oyqfpu^U+Tk1O3Z7U>yE8BO;PNUn7cssZ-1We9lR->U_yqP^{T+3S|3Gqr?Y&$a=+?Qc4HW7a|rhw*c*0mtSm4FBWxzqVg_UDh(CVLG)KtMxd=ieu(es-$shb)yGRwI$tpYaB?gS|jq$rLs=utn5TyQUe&IAsfk)1l4hpDvtB*rdB95P8dO(<)ci80B&s%dufH?mhLSy+74C0H0DambfD-)+pip^Rp7VwKOJlE23;{Z1FOM@2!of6x+5ZcrqcD(LbTGOXV|jSd=OGj$#NI-ZP!_p#ctcxEL9Za?}_oNgpuD$aIB_L7BrYXTr~!}LwMskMWOSoEJZ0V6)|D~r)Cx8*fyAYBiv=(F9q~L$&i2TxX?x#n#nLZ!Fi)w%Ro~{ngskfR|x+a98HQ{qY)f>C%>iQ_bhc-2M{M%s7=B>job>?5ody?fsG5Ov!PS_QyUbqlC%{3hlf3I2(lt2laM+IdHWsIml)0y`lFB)$D$k63s>UwSw%~G0lEFx%KJyr+U;`>H1QVjfZ$3em2j~}CRX(rPFYs-J~Dp-VxFuuHbyo9lSnf<`|1dJ6YbcjqcIS~@Fpsk8oY~Z%O3A8^|!HoIBJ_5GI_?2RF(dK8IiV@Z(4$}{E`z8GlvET^!jiuqnDGLZ1_x(?^Qx%C6p<!V@kY`qbl5;_VSaIV$%(OQ?GQBP}7^RCv(~rPcRM70mxE`Za~7(6c1+**797+N&3(4lF)a^VG(Zk8FwWwwa`%Ac|~iDXbG@Z6z0LgbsqcVj<%qap`jZ?pOj&HC4o>uh`j?`f04+{)Yu^nwnMvBF_f4n@_cX@WgmBiVMR&~A|4<Z7r-1Nu`MOKSs0~JezeBmDtewIooy+Jn`w|HE{TX<kf}>Y_`x|;_D>MEDVYisr^B>_0PufsA{1D(xA&{P(}9B?TwWs4Vt^QmMsztO`r@D4<R>6Z=rJW|M$*;xIog6+!$+C^1g%+DO(h(5h6fQ#x-sPJuu5Dv6?jXr<U#0ppVR%0d_~85r=cM>Mp{o7(2>;i<$Z8+HR~OH;V4&w;}6|pNzn2m%<6gBzIt^}=cXDlP`Q6^L>W|UOc|6FK(6Ycs^D5FrnDioYcn9bFmV{jxp+m@)8vUAK|ZKd%s}-Dx^_5ha{bi&+>xLVE60CtvD_s;G}WY=dgYH9`74!7T#ZA>WSs`Q^pPhI6H4GlMS%MQ1Aa4=ffB>C$=6sRs#ZB%6HE{EGbitWgZL>8!jKi46o(8!>pXq5l#?TrUkRco^J@L#-t6!2&T`Rqge;I?E8H?*$O%xfX7<1|K7;ioNfc1cpSwFBB|i7wVMt_PDWe$4S_|sQ<wz6F7h<~Cf>|$i$nXKoS!KeiqnmGlLT5-b6hv@55YS_QAh^)~M?%WyrNwulRnzP4Ggx7(A<EI)5YU`p+9N|Hqx>^a$kZ3mnArw72{4zD`Zu~<{-i-#&Ec@!byGaZ;|}0(N1@*sL0DX44RXI#m&j!(c5z$*EH!syBbv@1N@nrUY5I=}mZuyNUyhtLqMigcSLoFPi?=TW3JKN*)D6HiD=MP3QH|DnnAxF5wg#=hpkhT)P$@WXg2<iFfcQ+ta1Mi&%xxLxy%P=eK^gxedecl3oOLsX-y->%JFHsDp+-<y?z@vduxi8^jJj0O6u6%JDwTCU=@oIQ>!G7lrKUGl^^c)obNF1ucWy>D+uchz_h0e{gcAV)_n)zE%Ue=DZWXJogc&k3h)AJj*IRY8lDcF0qd==nQ*eTpL3xcx?_0B-13k*D@yKlbFdt)TsmsEy<7dXsF8Qrdo_I(xK=?C$u}*MDP^r@`JATtZ%=!ZD&)n47AR7T54V#6k!gWoMyy;cKFDTEuv4wYBM+7<1TDy<Mq}*Ia$UGk?7BeKNJvyt#L|lA(fuBMZFXQBq=jNQax&Ck&r=r<tlj(#QcwRO9w-bSETi|HCCIUZu)7_Fv<_Ql?x!=nTIU)W|Uz2BnmHp~<cotiG*rt66(l1VY>9GSwj;2fuT6Gg?O}-q3N{XwR%$r`G(N;4TFZs8+$!%Cfv1uCb4zwwjc!FtiAZzrXHb*GX^Ikc=Fhi41bO`bIsqlndsqWk~470JsXmlPMXmfzFMw!GR<_{IanZu}O{_VGoX<AQltJl9NFB&lhg5&|EAI44fOX?kS;AgM80#KpAKX$MGtTz0S(wbr3!sx?f0WExNLM^aykoWju8uMLsApR2y{>=(2MJg8bdOuo`Ius76x|$N)q@O}@S3{$A#o+F0WWZIHjtSaLb$<qo;yO(rfB>O8xto&+B!pd=9yFNqqQ-g-PVSU>0BA|=<lKcO*`*YfSeemvmplU~_7TT0ICNJzw7X#p)D|pMg=S5f6uMbZX~^ehp@cCp;G#c1(Kvk=U{iYFq}(gSMGi5#))vKUCQR(q5{()sg6v>`r#nTCi<j+2GxfyraVe<8IGe7V@%_1JcAZUw49^K%X0AunO!;25@hk`opju{b^BLM9w6f2V-Ib8#E`1##LcK4l(^I<dtx00fOLRF=>alg>yk-<r`s0ZDR?%ocz)*474R43vXI@az{O}abQD)%OGNx$mR;)Oc+VV>di-z^e7^gBVzMJTS=Z;RAc~g?cBNr-0rP=<ptj}oNd6pH}B%Tu)N&r+H3_C9<*HAA8$G2;zIgG8AMMahSB3qBk3iEQLBtLlXeQrYt9n-JVM3CXl*HS={<T$b4ac|5%Co=EY%c6+@wBYH43r{@T8UEc6&_8Pd`d;KrXR#BdpcuK?Glv*8EMor8)LHHnfDC)v(QlNGmE8NR!QqouwO84|h(I<jA}?WXcJf(!QjZ_Rd^#!vmuAIRQ}tL)o~f7{Wt5}62lu>6x#r^|c>H$v&|lSLYi9K6T8e*bWt2o3@Ai^iS>PWGzisPcvO<dLcR{zkAjiN6zTxOB4;M*L*l*#A=aW(0hZ&_K8^(waOm*vz^34IJXF~ud<iJH#a%@H<j7wp6PHs(HVk+^E({7A!Mju=fWXXkZ;Tuc7n@iYd>D=@M6N?j&^>k);Q7B%;EjXpDc;xUB2#Cc}6yf{SgYrZ4hfB}d=*SMm9(*wK$kzn9Ze_=r6k;aOCe<Zq7%o1tAvyMX#9wV#>6&Q~*Q{+mJ1AQepR&&K+Q5e+^&W@gOXdpbdqhqLZ)}wjCx<vm&pX$7%f;M1nOhue+_xR5h_x%#lh;NxUu1T%K9%O?%4(IfqKW)<9|T40K|BB^coFu}w1(w0k<wHeYHC80ozzI4r(&oEoz%fip4l1pJ?L*no3jc1fo5bxj_34{oF0@S>SkTTRW^;Cy~Boo+5)~7V&UZdG!{ufxsGYm3cE%KovHJ9G9}&p%R+(Fd7yXUhVS>GLs#;~l8(&?#gP8nWNkShfV0WO(r)@Kc7L-Q6cK?>{1FsqyVuG;+&)b~BTU-b{~*Un71Mmb5)qd$*mQ;{uyDJh+fYfDGQ=AK#sp{+apxwCI4?+s(^sbr9ockHpOmBkSHzx^1V?kBt`*1GgGtuEl3GS8Rp2U^=Zfje^N*QnfiFg~1@wlF42Q~Kns;AeU&*nY30*;?Cl`6Z&?Zy-xx8DFwH&RcwNv5180qi5b5PY5@P#TKtvPX_(cI;I_G99#TqpZVm}h{WGWQ;9X#e|Tz{yr4)5CjwTjbC6=U{_c>5}Z#gID`sop2)^g4nw_bknTZNCo<YvX5Ds()wcik3a}=d?h?I`^4|{0c9bTEIUUE=5cqA;h!s=|4ISI8t`|D1kZ8v8=Jb2lLi)3&WJ3pnMj~~K_~nGq4RM>Ge`I-z=Dro5-89g-9@#!iWzKx8RB$+XxE4>Kp?Q1P;)8peu1njs*43S@vuvdBLVnDg?l1-LQNE0P=KW5(;RgYhsKgG!fWHrxvJA2MIzSr&Mxb7D2ygARw_}_*&o+)Vib4qk`}(#wtI&Uz$v+(KmFf?r!rpvntniHhObB<?q?0=lEk$=PDPiml`^C_6VqQ9yQvF`RaFiH0OlFFn9)@{vA*#A=$L5L76Er*#~=wl5K*D0J?x`&?#l0jqW&qk7hR|IEXWCE+8-iWF{Lex2m9!wOn5m(g|?R0=-E2$59P$yAN6lA*Ixq&`CPCdz@T!h364A@hGmq0+kjhG4@SGP>#f)S(fe_cdis?`5ik{I8@IPmU3;|nT*z!2e0PGmP{K%WrcMRLONU+dsS-n<Mdf#t^iVn`#DyV|35;O>tu68$rz3lhy=t3A5P*x$fjF+@OH}p>JIU<%tz?r8nHIz2HR@drTvkc|QvA8?>?CdgFO{*W+`&}n<4^w^eKkyKrgv3(<)+arH1<QZ_pV0BF>^IVS`(f^&U9tDa9pN;6{Kh;P#`5vS=?PJKKU20Bk6Du4*h`I?<MjA8qOv=7eOdNOGD7IZCmOh6YDv%hRCKW5sejt!O8(ZmcfuN1SRgChNl^E^SQG8ZeG4r7pSCCSf#A==q_=N43?Fsa{1w|hZ+Mg>PAz9VW#Tjq42ZkZyv<ZwCvC=TN+z*d{kW}@yxp9M_T2ZbX~t()dLSRme#=CB5*zz9=(Ix^(TxjMIN16uG;;jI*fv8Lk{XFjY5fj-;_(n!0EoeryusY(2`2WISe&)?vq+#O}_|!1A};^DqYShZ7`u+VNb<;3obFGo>hZFu%C#tt+c$tgkYli=n<Dk1k<YgkDox_0}Az2yIL<z2LQI*Tc-TtV1DJF``9!vJZ4}0#HS@9=ha#HJe^4bDO#8gH)6D=H_58-?Gts4*&t@eB3snX*GCJ`w1$QAXZ|U;saiInHGD7^O<h)PHuN1t(=kpp$#0pf`Y+=txYILNdLY4V8ES6{Vk~7~d^kcTC}Kvi>Tg<aY7q>nKa77|$JF5wWZZpq7i#}&pVs>sncYQK=-1d?=!wN0Q}F;;yCv4w-UTggVwH#n^lxHLmct?U%}P`#=G1x^=qJcAJ7<}MRV@TNf+;#t2O@GK42T|<xHDc&m;NJIDcDLFV7WE}bCXzYk}KhR^y%(WzX&4?Mo=@e%x*2OI>};??ubBPrUGgKyjDLw+K*1&P$m}LFM0kW_1Ui7QL~P}P!Qwb6<zkWm+;nKa+?2GwpMR}b@jS^EL`ld<ua%PI%0CVZJ>T$k)0FjeI?U(l2d`ajJ8!Ga#pqrs&+8mIK%X22c(%a!z?(^gI|i0XUF-%8uvCI{4(USrmQ=3pFE=)WPfuVZ2+wT8U^896ZB&*!9PDj-c)Z@Rd-%=CrDoUc=k3&og{ze=P!_caxnOAO_v1e&zzC#*&TSxa#{5zhwvg{uwhR;7ja~{*-l46`b6r|u%?>vv@bmRv3v(Om^u%U3ZsF#6ai9^2tDpZ>oZX86Q;jM-KFYX>1Qc+jg}gOso-#Oa6~xj*aRGfs!u}Mm@Ev~I6hdk>T(Re*!mBIGl>Yfr6>T4NscJ}r8NS|l5R5Oh^Zh^mOkjf^wKd09#zQ{NpgeM;It6NC4OSeS0Ioq`kIl7j;N3V@)~kx%Jh!$$rLVGP9Qpg{&Rk(lpyZ6y|Mn}159{ouniy_R<SMTDU3uBgk=qKJrRI(+OwAeyeURs*}?!eTCjSV|JAIQSHl1Q)u>`gY3nm5z+gy^_K|LZluVeQ&)WOZk<#|AW8wi2Ko&yC9Iko{G)^9`r}xaN{WL8W?CSwxGgWJ2KqIG7gDt&SJoaIk_>`}GR$_`k*-D8it@pR_le~d3=qMKAh}<EM%YI=1X!!xai6{h7*+$ifg1NRW2Cav{b#aqh3?0Aj!TqzY;c8UDO~I`OG^-UNaeJCv6U|m(+<^(BG;@tAWv4COb`~q(shrsrjex897-}qV&|=iTZX&egx(UV?gjW=aq2yQt3(V~;nhEL0bQ#|6(QdY}KTlD@TDisi_w8i3EbgBh#Ij%<n;BwOr$rNN+0;IoPH=F;>ihaZ5jqog5l6~Y@K6|QT$0kFyq~+Nqia54G@G|LSgK!=X*myFlVq#}VJpcTaLbA4$SjmQaZeZ_>t}4olY<@BqJMrb6j`uH>vOGK(}dI%u(WNgSnm6Kf-Qlf#3O0?oZVOC#<h$ok_%2kDN+*g{V9fJMDLjn{H{uU4x2n(QC7E5-h?~ZA?ob%G`l@q?TV(5ywQx|Q{rDPs_7idiVGB|#eN+0Y*Ye+)CkDwlQ3&AaAuFGOi7R~zO+<DA$CfsZ~mxo8h+;%9BPzF<Mt`BmZ>co^ekMC$6Lb+$@|N4hNcH&pX%EXp{@5DfkpGrC$4%CWMn`K!TgPZ%Tdb?lBdlCvzgSDO90o4M1&+6kXAexVx;HH(ENpDTs|mbhMCV5jcLg|EAnihT!f65sw*TYT?`zgYN_{|TvXa`H+;=F#fkG@6LX8M;+aD+Jfz@GK&6rSVZ%Gkg7U**<oEt{<jOM<8Xdm|bwo7n*JItR()Uy3FbgRip(EBiF*lnj)IDR6!e?fBWS;RA>v$3HYdfK4W&jo)&+4OIo`;TFpyw}gQ0fndyYHg<v1Axc5b0SWKl&T!iEJNvpPE&XQj?pn?U2-<<|=*mj{Bqe=vj0rO&lfGpG&fjYehPr6^2^g8Hk{PBHAY5*YI%fvlgrP*v~-JAMl$Cx_(&gz{;s0i9#!-J(M17)}SXUUPzcCOm&1CNXo=5W3k?4GWFjI({oTi4ph4JeUDz?_-W3;6n$S8Hx}K|&1m#X3&6B&O4*}%-038BuPdD`!EMHYDvp0Yp=;NO)(q1Y4##@T=e^c~07+68+D=MWvJ9pblQO%K>tCz&{6l|`7g3Y9A&oZ`rw%x@RrxzM>S>c6X>o5|zv2n0N#_f5EE#T_w&y2<u0e#P1-2i5+_4m<)Fw+dC<3`vp`UV8MFy$+=P#o47W4A)5#-kz#xf(3;8T{He@d1-lIs>?tJaZJ64Wa6?@;QfAVZnq=X7a6b^@=b`V~MT5^H{oKon$ngu^I%N&yt};H{^ktZ&Ppn?s;dg3&k*%)$B+hLNnZTRD9Li15TFA|H6L^Ex}LP>J%K*6inE*yw^Fj2OduXrxBhOAcOzj3l+6T+m6!kX3io5Wq(p%m2H^?sED%8L{3T4m^m`6GdYofgWeY0g3Ox<ux?44%ehT@gO^#_h1?`*yoi89)jUp9%E+e<lC?9kB8hoB{bM`Vk|#-jQrcp%CQ_mhQtb-mhX+1>%+iD4VpS+W&3DI=%tq2sazxyR_|iJ`?3JOF!Y6wp%s0RbXSC`40knsp2Co;k>?-5L{+Tn#qJJWh1V5=d|e$A0>8i44yWr%{~ur60NrA&4KQ9XvgUjx!E7MpD$tqcJpuaaSc2X-V%beIvOI-+kX<rh0p=C`R;rFnogfktS)kbZFmPS{MUV2Cj$%Uf1b4I{G|CWbsxZ>6NP~o{;<BW%Vw$$1CNSY2@*A?JMfUjcEz;y(TF3X8C<AQnxYkRRIx~c>sF)}K&A*rkj?g3O7Q6<!aH0lXEl5HbNGcyBzw8Sd1UohGz+sx|(nFX5HMY4P|L0F<HDZ?}6K}7qgd?O>G+*dn`8|KRj#}Xt%16zv&k!>kDr`i<aUE+UAc3M;vRi1-t`G%(7V3%0dInA_svhukk|;OUaIYhBK{|5_mWRX`!CFDytEY4-<f(X3^o#i{rPvNlM{dvCq{THcB-dK~%Mr9Dr2{iyq8y?3KFe`aK=Zh6cwiD|RzfKC$@f7yPJFQ2v2}1>Tlm|Fj2BSb2tL3Qdug5;fbn1pF(xXk{T|6dp02j2oJZeT(VT`&&&)-=tyK6I=k!aWb3wB-{a(Dl@U2}if6{4r(32oD>LZ30YZojKMw?YEuj3G!5K<}(2B3L4OxxL*0*cCUd6s+7SwAS%^;6IDkS3}_o$%<sxV4w_*{xxQSJQJ9G&Tb7pIQ5KNbW*Fnl`e4C5d{2#M}1i)VL({Y2F224Ws2j1a)gEkkiQpkjWV#9@=z>q1V5?Blwc57fmJXF&4}g0jB@nfz_`YgLoMN8DbG&Dq10HlpY~!xrBW&efbGYz`CZPn_M(Ua;f@}F*=#v0Q9PeNY;wl88S|cGbAtu$H;^baYOOv;(@**Kx`;}7Q5D@_=uG_B$AD@{2XdLRgTjkd0<3}cVvo#BK4&rbT=*UveGaJHFVnOhsDrU^#*Bcy6}R05d?!8k0k#!50~p4BZ5_#W@j5IMV(HFhDI^;i6^AMwhPNz7o&|4-H7+Nu%|=ntt<%y3Aw)k3H!oDQu$E(hpS2s7w#c?RK~6~W_<-*&<7KcnRo$bJ#H#AiB|$SZI<IViZr#>TM>Dl1sbV6;_CmG!D(9Xs_E`s1Fx?9ZdYc*6Hdy(s$VQg3U<BSl3DYYC?Q_n8h|#6$x|Xu3d6c6Di9TJiSSZ`{}1~R67cbeCBdiRlh|F<jRU2|Y^<RSZ8?I57hF+}?u_*sk0j82-Klhr5caD=2{6i8(K*@$k@(|_1NzG4m}aMzdQ(tUwLKj$(Zf$hO9GCXyVKESJ#!5`HKL5PsdZ4V7;&JJ|7H+8JK<eot~Y2jy)=_QyP-~sz)1VP#IRt|QLC!B2Njm>GdL){&wf<RGVOCGQkZ#OCWn7dtuDuW--;Y7m1h_aj<Dx2`)hP%q(JlR4{Nu3Xuo<2&rYsx6kpsAACl7=N*!H|T-k)*>O^}Yh6RkuY#jac(YOJa4-P9T)tpLbPGHaYQp|zNLm7wC?$B}I+h#vs=o6n;&yX@`!BKB;-CUFG07`Z3iaV3wj!X;@d?Bhwg2B9fbB!K7dz}aBg`NXjsBiN?ON(@BX2$>-c?_losblt$=+kCmT%&xS6hqv%mf=ynDdv*IM5e&;L*&U!gUXx1{W=3}(Pq$YCFIU{k?as+MdOXs(>h6j8T=@R+^*LyXGnsQRal~<h&S7z_}1P^keY)<60=}IF<RzZ;b&n@Rq+Rc1=#ekIZ*7ztOn3SZvbj-tehqfCtqi(EsXrZO1@RkP9ho&!>QaDs7Ik>A<t=H@PxIwq}T+Pl&?t}GR2bfytI~p0`MTQOz^Mh6npet2IG=FgaZVs&r96#BxzA)y8vWMw^{w>JLtxyEW}=G0XI@=ULNU(j|}P{T1-dmYa|el%FbRIM`D6_$-b=jPXOA05mWJJYfqr+%EGmRahjk&kaI3n^YR?9r1YA-yzxrPcV<6G0pG|9e<QcEH*C_LXWu$u2l~EUd|{f7WeTKI2LcAra8HqoT&eKQn47ZFc|`*STpeA_CMu955)53-qlTWmL3)n-GRICHDCR>H$x4S_d=dGZ>9(Av)ceO%tXEC8rK%~|qq#1B++&TB$N@k{gEBiUsr1nkz(4K_AWS-4S^z6ku{Epu42x{Cb2gnfyA9~-cMybQst!~oPvAjb@3X)ZO6zf#*C^#d7h5z9K&20gF`%YcbAe7omz$ewW>jwfNMPYmow)0xhn)+itQaH)`!N%z=C6Io$fU*}??3|E)RlU3$QqE6Dn<Ywa8|glg77EHQE*6x#%igw=Q9?bj6&YYOW6OV3?ryeB8jI{=YmFvOE7XUgrPAB*Wj5=mpGX1w05IWFp`k%Ks*qT_=PY<U7#W~ktZo1yG22uf()o?^7*@i=E+yrO9>i(eU6&Qb7OG$l%qam(vaGw0ItfG3$>e6_H<zs0`_{0mb$~Zt0SC07-@q7*va+p#!keesD}^k@8}>BVW+;-J7(-#oBm?;>;?8w?<%^q9{@do$@r5zNIz=*1N#MFR47uT;a!CYElm>`MXGS+)I!&i@T8xV{dz&)wE4mkW;GrylCE!&`d#2iC5x43@q^wc@kp;dA$i&)_<P<nmxvtx?V{TRCsuh-fXMwpGM%jOdvBC?szs&#lxB#vMAa49tI#>dE!NL<VbGP(FS6U{S?hj#Ukxk<s`lh7DGa6(DGTG$Fp_pea1&?Cmj9UZ-zb~y@JBJxfHREC*BHD>Hjs(8;o|N`fp|^|-i~klHw1&nnsAn*7|YII8cl?}AhV#L{D1vBLmHKYVN%eLC^>C-P+;^7;@$hR&?CF}KpK~$pdZ0HiGdCl`A0Q$6ocrSp+LLJbjutvF^=YrgOw~h+VTPwDB8!ro2_HX({LA$6x8yf+Z$0&sxEi`Ok>e9G*7oKZeA5}Pe~4~7l#8Mv8hY{37D3J2a5EON()uO!e}M%{UWdGwI?Vf4GVx7h>4b}`c}XiEu_e$cCU)?#A;8mCG*{NB`wcfr{N&P<u<!%t8)B?+z96Zh1@Y7#qD<9$RQ9t3^t+yc{>#E4B*<`2ywJ?cS8ajZ{fwU^0HemI1kpQN*k+N89uCEGiU>*@Yyh0_)FcP{tqm@2$W6f`iV)RV|@E$#Ua#bH0`MhNMnSwX9w(L@Cpk+2{46CR5{vM8LN1-`k<WV--j9KbhkjyZ(|dbft!zOW{xv%R0$#Zf1YZxLYsL6=y$UXl^x%*+E<SWzKHUQ4IdfFxZ4;84H&YEK8{5QCRb&yN02*g$=%|O#@Z)hnd9p+-@2|DanJ~n!%WMr@PBagkSaNLrpY)#CD>(NlkQhA!l;|Da&{9KjdhAb5FLl1Z&p7lASc>RHE96of)2QM;2E_EVPUCGgYZR3_g^s(_4C$`@ez4#FySvRo!Tks>lB5qiPV`-^+*;4b!<c^%{bT@14fHKE!6&*WwO*trVC=ORFlv<|K<c6<Y8(jU4$S2G@7kU`k?9cfG31&D&EQrL9BgXJ<k`siGLOrUer|49vc;Z=`g)FT7a1RF;@;xVY`F#rvm|mpwT#dDYyWoUtB5;bhRKrdOCP<69j1m?E}l)i`Y!{?6X1D{69rQ@p0;DM?sX8mqg8ogrq8n&J3)Ay|IxTb^}!MS9eF#>$*Cb!@GmA*U4Ual~pVNHcOZM%5K{OY-nQ(5eIT~V09g4`a^D{2Ik*QrZoC{G$LS)j#Y}s22+L-U!Ju$_n`5Eo`7VKdqjRpimp-I?u>*p+*0&eqvI^1K+};>w=nT=!2*4vai}5t`8jh=G~k9(4h$O+!(kT`bg*b#(TgmGgZgSW9D)p}u;=6IszzhF5kZx4sV@1x?|LBbesZU}DJD=4IClzg4bo1?JCDT_0devys@|Vwxx79^7RA6!$#)w}M_3~7_*ADaE4jR?;b$!mM(3;R4UBt^O$wszwMr8GMOP1R>2iUbDgWGu5Qvh6k2Yyn)~*2AP>0>@=oNfWgSk+%<zGnLXtHYFZCeeAb&Dk53&JduR7v!s1YABJOYi!i;z8{+WH}5b<QAXH=6$Qa)WeJwNtyaXQK8B*<mf_1JSm2m@>UYtuB^9hAlD0}&alY3_*i60?^*${S1ebT<NbEo;Ms0iXDT@ZPl^~BhQyfCwC$cYl)ZcU%iZuKrm=0E@x<x!2CQPzw*LrVfI|MU>pJW>DT36Txt66<MhGAB1jWT`w582Xg~mj>5Ge`4W!-207*r6OuMs?6YjYoy<;>L@&f$?V)Bw-WBkc3uW01Ak{OZL7L<mPczV$j+8fxE*5_u$)+)N%y_BD?BiXdF7ILce!&RT1piddF$GE3{rlz0&55dA*MKvUk;j~uR32F2y&v;Zndt2<S?P%7E>bWojPg{jnf(UbZGxk%<Sh{E__sV{euCpIA`VgJlSd^v%SXZAj5vxML_{FsesG%M}`(Vt>rp(i&JkhU}pp0~OflXXgYH%E9a5S(HZdwzGq%rX@DGbsFzrhX?CBvw9;0_?jAv+DGUBjj=cJ`tk7t5*G9K|)GB)WJmPae%7$`DEK)08{6)>TgQn;`<msY;Rix#6q2`glUEWbEpsn4Z))fc;OP58Q?RVU>|47?AZ_mgJGzk=+~H!QnW-v%2&Q-PC)&mLs&%?aydAmhc!aw^%9k|?y?!1D$?8S7DquN7p56bJ3;%U>!Gjru~ulPNdq<00=&nD@hR~3U?WDe2sbC@pBj2?!Zpw$SZ-aNnU#1l4bk8luC*gszg8kD9&6pTqU25SEsukj=7|`q5f^$Okav~l!dJ+F5^>JyXljr!S7$cY*+^7yh>PvxfyO3dvrGz?A!i+^X@L^_Xh=s6rA+XLhUD6=x0fn;dxMZkxF>`fK(5(<<-#0p3f>8M18<Bsz`-P5%5I5uuZ<i6uS?-Eace^5PfS`G!sc6wH!!I~aC%IkHZQKlpO}CtQ9;mG)1wIb_I9E|a2z|^8~kvJy3dAcD8T45u8oUipua}^Rd};m%oxOkv{Bg&p(hi@;S=F64lp%AF~|w*{6H?U3y4k-seeqJz2gW_-89%Ue1vt%e0aDzTgK>>UY`S`;NTHZ9tCn5HCCV5&MGV-iLj}_K8z(=R&hE{lj()@QRCGpoxtTlt6^mSE<PoL*}gn%6w%&z3YvoDZ=X?%=nh3k!=tFJ{-X&63W_GcQQrCDk0}wzRMcZ-13)2uaqo;4wml!J=jF(NqOvr#941;AMv;%<n#KH6tn~JM6~kXz!K~}!#vTMz9vkf?-Y`849pANg%4TKj8cXQZYmRhq0EszRqFSLmK*od-{j=E7gCrXa7V@w#=i)wc)yI`>1S2(*QJ_A~8l+mZZH%mqAQVy^%Sm^~geif&K<K3s0_A3Lz%P8ZSER~~`x>2XoH-($k~3ZC)Z66BpmMF2SEAAsErUu@2<J9wk4bgDX%qD%03UssfA}9WQ1ADxtKoBOx^ACW`zf}X?=*y+8DRTUT^fUZvNLvz#gD;n!aP5<+R4EioWttI%iXy;e{r{{ah{+WTj_Tv9#(+V^pWr{I|^4g%j_A+E<Hx~KafUn3;n*0wBEY51XWulb6qD0Kqakt?DR<q9%(lRf|Fj_A7-#-2)`?wqkAEI?~kpC!p>jYUBF!dUX<_@sElzB`5$?#@Y37`e_IMo<eDzm<+>+TaflhsB;8fY1W{x+^UBNJbFo@>M7$4DwQ{3?fd|y+$Eqe!LqszHs39}gu+LzHCZM<+3xl5h_A@0HfE5eTVH)bu+)Z!*J!=!YM<hYbaJO1f2p<=U14<YUs6a%u-CRR>X^Ef8Fbydg8mECdmdCnOZcT$Bd@A1G;Gt+4v=eF(TrH{Bc}~?d*|0???{QeasmP9LvUwmg8cLmqpO(iVQ8X46NJ34TAm=5Y+i|n;kL~Nh+<+G2rx_(Asfw`l(Ej@?>vD*mM-;7@q~Fpgc;t9j{e$p>A})piy;Q|1vR;ddN=ILzDLJ794%7EqFt#Zw8<;7N;w4mSWfL6r->51Ine;~ytH%)5!Mu{ECOJ1~w%b*cN&GzMKVRT?BsWTKg#OYM*lOcy#V)W7=AeLQ5f}M`n7QF}{uWjv_AuhqJH(kd4VD1t*<){@T-eBAK{|XL?xa?#VlwQ$lumPYDg!GN<KbtT0Ol@EepO!cSbvx!rU6H4U~+v6vH;nJ{-BWCNm9+*8+5v^iri}5e@?Zs;^cnN%X7pE2OSNg=rZg({|sULkPPwbFQp5*gK2di|I8j&07d{F`YW2r$ZFsB#7RQ;-;H=#LefcMz)>@A^%7Mi?1_jteZnTPm!-;QNlraQ{v>YJXS1Hy`0YG+CnU`NF)7Hx;UvW#C8aqu{aV1KefhrZW0N>*Das{mSOIKjPZDj7&tPUl1f#)d8_FN#R?N;JaL*ah4XIOjEuIaaq$T`$^aNgPi{1bMmjXTZJNKoEnelkb%hD|xWrzTb&JB=^B4sQ(>pZ|7c#kQLHTG-9CQ#ppp@i+h*YvTY?<W`(&%^<T)WG4{@2VM#jH15XTV10HwG)~v9bN)_LbkpRB=%oI)}-lMeT~q&+*kxP)CT(Hnb;@YztL|Y@y7BT^+Oy|27GmSbMAH~8UaYAuQ(;ASWS7%@X6__f0>+^VF^;JQ~@ISzQN?j`lV&MP*m#vG;4on8B%)F-&kbg20)kPr}3OsnWpeVHQ^_zCTPA8@cnaCBrPAG`m6>GXoD|bnr=JCX^5dR5fHfh%DrOEPLASr5n;3saG@}WDjL#*s?9n@ZKQj*rwRtEGf$%b-_f0|Uht(T2Dg;pXtn6^3y)byo_*<(Zm)()5HEc@D7^ku_Ywhn&H!hkhy(JIN`*m<6!Lp@8)S&Sd<6yMhN=DMlW2#5XhcR`N>pKmIc@~SGeVfq70$Ahs8n%#YiKENDli}`CNy<~nlC}c`LEM<%A;KvLg@|&AKN~A9qMz9lwUd9pE<gk#Hxl1oY52!L+F%3Py?JR=mDJkT)e`*{z(iWOmo<f@){QKpM?lOn+9kBTc-#2dPbhJh+X#IU2+O{S@(7fRoBw&E=4ClW6g-*mE24}5_>6y0a;5{0XUzmI3Q8e)JJKjk`gFU^@ViRkcrpbIy<eQ37H|{vHyo5U#4H9PQF}j(pNMs*KGuPe0nhDl=sgq+0QkqPM0Ol9W~n&Sw}PXNtnFRi65~;?iMgxY1B1;J=i0j^$|sk9M(C)pUL>?><KV*97_?R>=oXeYs%K$C@?1~S+cpBG+_xMDjJx$i8Of6xx?Pain#xR6j_@!8;^7Y^k}<jhS^9r&ex=sYDmS2gL5XZGdmdSNA#tmgG-nhWk`egTIDVIT9Pl8q-&%}*++h|jep<|%NgT679i1qqJKy^2ky)c7_p*Ix^W;I$Qk51ee7yCbFpbc(eJ+Y>ZM;GK#aMf$!!W@rYX@}XQC=%lc`_c`cq@yvVMlL&EK6=L!8^d6sPbSfF<3rG-Sih0R>gR3Al+&uQb{8h_KDAlsaB)3j$2U>4PQ*)N7#OpWwj7?6=ni)1cFp@SZ4;-JDP&?(^jn$$S9%2rT6wL)&|n*U1Ii<|0@&xnb%NRHA8g?S0fLJX+u-_i6xr>}hR)ENC{=!jxK-4cBJ;da#*cU;HLe(K?{hLsyML8jQ1c+D6CDz->TAmJi>ruZUj&7H}dsL|l1$F6rM%jkX_%r^oriK&&m+YKzo`DH0Av{6+8<jiXymPIE3SOL`X<U{_$^IbZl@Z4<B#EMxc!#e~vMM$G4(Qmw=NgXbNyBuD0PzL5;1H3~{J@3vAU7bu?sDTYQwy13meMP|+_KymZ~QHHj$;OldumK_QYs%=dGBcB&{0jyR7@lqH{;{mJ<gl%WJch9xsw{7l39TzX@wv5clMw$zbe@(T5KBF(DPa(q_BiP7%@CA(h@&<fluRiq=Y(;HBfIRzZXjy<GOVd5M;QdK_KK^8Nr9Eu76Z!laeQ~u|(7pibxBzAq;i<^sYAx@I^~PYV_{OLyLrOKOD!UmzR1S%!Xt>Trel9iSHVvqI!G_<5jZC@?izKJiic~&L!;9i5S)d2!Hl2e($C9`lkO>;^LjYunHHm7-7fNTF$<bRJolTo5z`<yZSK(?IgVJt|gOFW8uGsudWyZWxxibF<{<P%|#MlKnl=fbGrQR~cYgNS6Sb-1of->@fypQY&*(Sgr=wR+7Dd@%9e`4;ShBpSCFMChj06(jf1xsP2h!U5;i@Rz@#b>FPVEBNxFTY?!>3C%~6)~ZQWIzre53Gj&fm1;BC&d~uQbM-#n9;H(N#r-YjT40nAC%q@Fn}s&;jxU6kX=X*w;|rs%zA|TFEz<^4<BdorMBena<nP_Vi(sQ?u_F}T7?(I_3MG+y~u1g;#6=93M4yhMAr*~F^PH;<ZOw9#)<qL_SV3oyHyiE+Dp1JpkmoRJ>+c$zS@G4Cr6a-%(PM4FAmDWe<H&H`%pq~Dzo>Grumrh@Ih=cs?FNe>$#r;pVxbrKyM7~jtP(8$7MA&xYYI*-EvwEZD8lA$%hT8k5*SvE~v{svx|qm6uJosStfQuQU<gP46R1Fn;3y3ws~IopDf&iXX$rt2u7<Q<Z^;!<@Es0TAKn;!d_a$rK{V{X`{keZ(rPM@bO3Quhjn2hE74F%Zy=3VZry{jhdc?*Mf><B5WAyBc7zW98@!OXTtS!?$7Q+dpM7MoAB@hdl5oy4c|3;4^>HNS38fAN<851GkssP1GR_BEcx5%;X%}y(p%sFY0e?rhO5b>=N>!rpa&`KJwp*HZFD9@PjUoE6NqEM;n^cr4F9ATJyb07*f<mNqzfuKizir@<+TtYiHA7lE{lf{@OlP@Ob9_h<l{od#MWI;Ij*YbQ&iXrL3GIL0w3yjm#uh$gBc#pBC%7g*^SKS=ZI~}bgY(ZKwSoEE^P>~fj7G!bE%3^gT6Dc5qv#7PdZQCsVpaJqvP=p6*MA*qX0a`7tN6vQb}LzHbW|bt|LG&=;>}aG%A}!v7JHL;-I_O9DHiW(A<yolO$~yB}F268B*^hM3CJ*Jvz<0LD7;fC-gekuX<87a9x#nU_7@$;9ILW?c_QkYDxskwG-Z*VY7i*c2AERxgi`mj>?tk&eZXG9}Jc)*vdmR-6BjgY`XkN(HR=L8Xj%ct*uhL?V*k}finaMJBB1Gqm9(nXTwLKDXTxexJu49?|tSCjUuvUI4jvM(|<L1ydYe<;Zm;HGMalCQ+?u7y)KN#(}T0SG@S?(kpB>3m&Or~s+V_SpB&#`(I1eyrQbVd4<ghDs>Q|=I+iyR8(?{{Od-b<XE$IZGOG}4mI6#=0%k(Rb0<d0niy+TBoEUd(bD=$>jGrV_{ijBMvct-8uX0w^2nqyB_Ezdk>_Dq;=GCHYICLkswGK1w!|Cx{CSAYLOMfe9-Hs9rI4-B79uK5&4bbS@cn4kgjlay7DhalJJ>30zIgzhYtZDI^(HCc;bp0f=m}jaD^cnFT~WyD!kW0EmK<}GZd&v~XJZbd12cc*g{vcHO|{dm7mY2SSL)5`?yhka3%nnp=~;&q1zH6RP5<1@VE5_2BMm?^5(O1a(;J}nbi*^;P%J+_mZkFtw{(y3wDb&&_)%`mONOMH;02BK!-(cr)ySfce5^4qbcY~4o9OR<e1k<u>7G`Q&HceaE*IiHh{uBooj$1$-0x3hi8hiv{q9N;bWsgMTXBJOvu8$@5JcP3MPHb8vNU0IXIl6hV$#sEL8FgCtVVqm6z8`GTEDSs*CI0MUNwls7e3GX4@xAALb*WI+8lz=K)`W_M;GIG=>hnYnW4E2SSRnhKG5YF;3w$@O^hqFTxOjA%MGD^++U6>ku1r)wVg>%C9s?<ScIWn;_F1ideJ+bx{YDrC5J||J%Kq!cZ9_wH?ux>;A7xHXI|h^0vK%AT*5x6WhjDCAp*JKoJ#ox7-z8?YQ#A$5V;DDi>H+#t$_>^Xk3-a#fy|ko?POeHS(<7oc4kAxNzv}L{1^VAK@g~2;R|xPkZ;|6Jrc4?A}i~EBdnJnQ9d#StJie=y0*u>}_V2M&x{jHn=K4)=YV6w=^qKT*vxbTxqYjBWe2|cenm4jo>VH6V9^cR@^r7vjNx4DLL9f`TfKPNyk9BZrjcgmxz_8xlVCb2Lfsa*^A_p@y$nl!r{?Cb`cXl0KKGc(6qnu4~n^hA41>2ACc_P*P<~y1sE3z!6OjP>o?MbMR_d8$Q3=nV>55XK#9`WoqB>2{X$g6>DH9TQoCr2Ty6}U>u_@E(1Z|jEbA)*XAnJ=86MD6&>U==_2cb{FkAu1abxB-C~mPRe|DZ6QgFrzcQbT3+;xk9^Y%{^(Kr3&YI^vVV}M$uO%wo87y&YNb<A&6fgT_BvxApEh2jxs?w*o&@>H`aQ_|<O!)B;ON6Wh?^20mh3VffaU>CTD+mk#wkVqECfRn^N{)CKpKC`BQBYUzMar`jRzNc$-Nds}VYo|5;>vWgR0ntPl2<dRjct(X?fiPXwdo)2xH9-N2U5J>LA0dd;uLn%Ld)P{PMVd-n{U?Y)#yhBg{CC2o*L~4R#iftH(CY=-1hQvIWkPs9Ba|=VAmtQ?RU}cN8O9Vvx2?h`%Qud|F~|vy<-uBMU677l&v#{_ide-5@mEj}UVT=Q4pz&nApa-Bz>ME*FrSV^U_iasygkz{$h#Z9F%C$+uW1^PH5Nb4F1a)Ul^VRNMTk>ysbVi@_%rmcC|Sb4jhdy&bbAxba%aRPM`ejz-aQexO(u5)Iw>P63^3nkaJo*2F_;@6|LB$}P~9RXFT&tA?HC&e<wmcLc6M;#y}=j)h#$AqXaj~o{j-CVmvjz-#76{kT;H?EK={mZPwMaBW5Re+qvkJ-Xj3elTPZu)zAAOmTq=F;z5ou3===DR+P(iAhC9tLSKceRvE-U#EAdhnugN_SaBCes4{HKfToss<)ro?sla)5xb)wWShtF6<+pmLeJ$&FLHd#>UVcsQL3z`2V9Swqp#jON>fx=UF^EiMR(mysjwFQJ}zdUeakwul<vxZ^Dh}k);ZO=0^O$|aesGdon*3wOD`N|%rq@KfO3GpQsbZx>kj^GR}>*YL^XI<jggMpKT5o}voFoi5WFSUs{I<kz^w)2c`F1IGj$2)Lc!pyl&xI}(zvuKfC=6KH<4Aq|#zpY}DYCPz3My#zlFf?ebm{hPVLox+qX#v?qwJhe%TUo>!2<Zq<YPk5C5l&Bq4Siq#=Mea;EF3&8C<!EJz<a-hp1@UgirOZ9IBxa6AcLtkzA{I{hH2=9zD=mhsbLoifbsN0;sb9ruLht4Vt?!1oG#k!t4_*D0$xxv=k>{8snLo?Js8lj2DYvUFGUqNeHvRE><koVN-)n64=PC+SOf!zMGw~hoi765s+jc<|0FMFq&63sN|3IAPJ@J(nSqkv-vG_m(IWQ*%Yzo+4oK-`ivXkQ%~)W}C+*|Zcw@<}0ED_Ve=EIn=xnMj0xIW>nhL^u1n^luZN456bgIy%KRN^fe|wvX8?d34U;}iMd17mf=&0xsp0?hP8iG9k{4uNzpoDqZd<(a9;O8;UR%oL(O1PMz{Ro|>_wjDAK@o#qr6#e#^jXXLjyUqJ`KFWFTx-9^p7DjXkaV{gW~<RC<%VquKBYR5I{B{Xkl5}(LB4=j9tEe!dvMz+@$$nkj??^;L1*JI>gy!$uT)02hiT||KP=A4OxdU+*HHh4IS0h_ITI0jJfUQl<P)RA396ToMHRec0%RWi5uv}wN48*5iI)q(ddl!M=a50~>W{h_J_+H4E?wZ^dpJL)B_NI#^hB@Rm@t1LT$bIY=f~~Ov;o6&i7Q10B7F0c-hkjHxdKBN09k;AWLb3z8INp0urAm~nb+0SsU^3U_w1dpR7W(h#k`Ki7~HZ<B<!|Wv874?br5mNuEoVV_~2O>ZI?N>hG6#>%oE!+?e9m^cfd)LOY70h##lq+6<tjxSyHxv^w`%k7#;i#i7<`Ck&6SK1)gPJbh@4B+pq>3iJ0;73pW@d*D!;sn<xKiUE>n2PuadJ{lj7jJ19d0W;DzK`zote`vkn=P%1KTn(jw9QlOYNTt>Wd8@-_gz+cr<=&oC!A}CU&I&p2`i_4?q8SgBF{0kpt0ph#@Cp{j;CcHnG+3uF-w1F}OM0QKJO16NXA>I&MyU-q6DXP(DR>Wd*5;J!(8}fRZH()F1F^J2pr2&EuTS7qbDF)^ti~K{zBhMBcu~wx{Xl*#^j~bR-+pNF_xl2zp210u7%N)+vd-(}_t~U9^)b?+v`t3TX4E@#>z1i<cFNg+tl=v(#(fBh5<)&iiR>b1FKPPL8k1QB(u#RF)yAksg`o2CyUS>m{leGA6dK&T&=2>8<D>%6rRRjbliPL=|uPD60>4m`Sh+I(0j$7k!ZrKDHR?;(F)tkb{G@9sK1+XC6Db@Yy$qd~ZYlxZvTL2CcUugigNx6Cg6w)N|nAEiiqgue2NsFZ~-HFIXGHJI)OIHEp@DA{-u=sDM^?oRX{U*rZDJGUb{&LJ-=}?(4h_$GuZ4z@X?SsBdl)&jFxNI*EGCu>Gnt>=}`#GU^u}F_0vIiBTQC8bwx-dS@OPsp?(T(wsrW(8V=s)RiH3Ig0I!c=WxWL$NM&S52rePqZfqZYbpb4PY;DK{1gazHDEq@+4lNhY`3_@KH%c)=FsA{ACAj%1l`o=VgTJtPRZVF2sgk!9f7p0h$fN(~84hF)boX|T68rBbOY_<K}f6$zAb%!04L#+);)2eFlGG~jx2S)cjD+&I7AhoKQ4zKG9aq}#(kvR57c@RQzZmOG6zxygt{*<y3t`eVD9GTI?7kP(_qUw&^iw0aMgrIy&BT;k=(Wa!O8t*Y>+dI}2fr}BO!4jJVS`J|TDAT>cBvL&1Kjqe!A@$2_j?BXy?cT8YjffO}8mh?v4HQ4+MS&E8abDk|#Gg8!aBAeS&z3BgJAP;l_rzu)Tk_cyJF{M<tf=}vl^Y1rkB`f0K8=U7+yH3@I5FDurA;VSq2%<Q<tH==-m5(gbT1We2RclnxCIp85*&R|cefcBkJC<aDEmNAmPSw8K($OW?v&*+Y(8a(q8osG0@uxkM8|9RX>ByZ4*zrtSxZ8kYT_0ZV1Y1*qQq&4R%6!szbuZslOt_#tUT5C^D47{hj~}(^B-odGTl)cCP8hLOWU>G4-kNL!Ap}prh}8A1Q#FjpaYqRAZOTmIfQ?|(gr9%rHb*?r~N<c#OKx8wjW#NPQm@zT&cmE^5vW1q}XaJzs{KYy}Mw6orq?Z8I9VS4Dh>cAq}u-<hVn$2ByDp`KEES?dlnHI5^n=7u_Ghxv3>FK9gBn73K9<cg44-Zd%nY9uevVN`ryph}ktK#t|3QasXM!t+htAhMP1e>sqV9H9+5h2l#N1SPleC0>HDZ+iap-BiHUO@SU(vhA4N27y6I`@uE*~F}sO$=UNQv3f&jtA?WAba2v*6W$Hh5JxjgS;{$nZkXU(LB-aiA15_0Yd5v?j?2`K?Zz?y0oJ~(HP-X6^LD#dI@ww`<a6nEcGjGvff!oBrFr`nx5yjpnsyHgP8w{Qa+GF1LpnhBXVm^{%8Y$^v0w-iClg66GmD-Tf7d}#AGdPkLPJb?wiv^(f<Vw9Q*G#9ArJvM**aKq0P%KF;y$xRmF@<eeQ;l+6?O?<_JNBg_7=^eXc7N7-k?*`o<uAtnGE!5@r&_o&Lni0U9kiQH78f8Gp|l7>^2>5WmR?J5igQe4w|_I5;KgOcq0((aZ-wB|90P(-^JF#%&QE5U#*Ajh@zIVP|Bk*~Wgw11K1}~Hp}=K<_BFY<sW5QlateT(dCOQ4#Y3<@M3wFv+6P6pn#??ln$w65(StB8bYZ0G&3yD>!k+^e%DIUq&``8Lz(lFTMA;Y`1u5UsHi#LZ3_XEjC=477?4ifmXN*TzL8%l{nA*aFNNa2IPw0n9+lO@}qW`=taHC8GgsWZ?rL5`EjzQ+wi17;{Q}qpd&xf|NNlKiOM&en3+bcWPHctgBdcM8mqSkn*TCEdlv7a|-R!fc{5ugJXzrk9~!M!YQpfn@xH>BK)b4P2hP+g1=?$AG1!+G33`#jado3buDS9$1CIj!J`K`5Rzb=!3nU-zziYHXfm3J+PJ`{4S{wu1if6ZTbg@iBb1K_cC#!`H1jL|EVmnOlN~JHKH1o(xA|HX=N{0t4Cv`4?zUukA+*nV;z^)xoOU_8+RyEgl5zdK^#}q3jK`!SP@=$~_bC0|`QP2!#n)DqtDRAc}~Hqr&q}02qtLXrr^EZGe?iE_@i9E=}$u0-7)rky0g?<s%q4ueuW2195;XBF|!ueu@|2{lABM&lM1i@(HrQa<1iWE$-O8j*9B~p!^_4Ls-G`p(hfkqWIqdWM9v`l_b2APAA|hj&K37E%~xXg~a}_vN1^y-w4yj-I$8;m@iO<hU?|mb;pDFvn<$C2xYexNgE~!O8SvCeQ0)Jn-GoftykZ0i6ILWo@QR)**TD`Uf6AMz_4Ceu>hg<@z3>vCb;s#7Js=hQV}sCj;|3jRfl;jDhaqfm8Y^QQ<`b$#Fjiq;o~;L0&)#j-}m}K)c;A*49KCW%>VXkBY+rf89ieSAuy9#9k#4tc-5@fBVx|iqL1^9$SNQ&U;+i>o7J)Sgz5T{Uv#o7W3lghQ{Mkz6~)w6ZZgbdY=i;F<7=fZa`&O3bXR+@8CD+4xM2?XX9#Y^W-UMCa32@*;_5p!=60ig>{3+$E`|h5?R5GsM%#)b{JzoP_+ahDIQ_1(rU^!jwSrjs3S(Xm!<aeAVHi3$qaEZaN!NuN?~TZ4J88t&LO!kLk^G@F_ac8WvrY1r(P}o>^@)Kb3g2dW-qzb>wd#4W6n|mz8^3K`4Ts;z2<~}RWre_Fbl)y8gZs6G$+Hv99|sB7mH7au7EdE<H!T+(9&NQvIcse(-!N9KQ*?PN#G$Kr`kC&PgUTrFx!ZTuA{UZFV1MW$B_~O~lgG}&PTEyvgfXlYzK-$D#U6gWXuc)yBh1u$7ocCfeCN$`Yb=bwbjnrZ)fdwXfY%5*mM$j+=$(=!{Zww+k%cWXU)$Xj0I?%S8ZX%s0fHJCX@O0VLIwg|8-{{+JN6ssxK2T%v+9mst9E|31wJ<devA?$_4f`)Dawgiyqcu9Nef#eC{(S_+Pp13RUP9l4WgK-Ja4R3RtI+l=m<GluD>5!U6F$Jh&lDVGAh^Dj|rjhq;MQ}2j{9qz~jn7D81<iJWqT*{Qk>nS{DykDArhM5U1@pJeS>x8^7aSj|5p3JV6BdUg&L|x+}t=+TD!-Dr8UPKJk{PMYY7#-$Lifa+f~3(?JmV!)8+k<;q4OA%kcudghBje@7%8AKy*4j(3Z}^LXfgf*d){4`xRt)jH2tnza8zcXP8qyl2YG6<uQ5d5D*~vBGh(T)P(ElfZaztjJi3*SjR_1;a!1%J@1f!9+h+am#b(Chgp}Fql(*-cqRTQ~gjiq&?gdgF{$hfG#|XyJILfIU!=6oI-nyFl3D&DSl$z_@{)!+{2>GLU8PV0Zt{tL)H4xl0ls=ogb`E-h%ua(+Xo>^&94!jthx3sIc^<Cn<&YjAUR@W`&LaWq=9CLzQ*QcWp?pJJ>UeQZ?wxihJYYpE*mm7@aO$J#%C;U$6?Z+Z{Man+}UWbX(%!Ivi+PC-zD0hDS_9gWgIUdJ~;l3%87VB2p;ocs!`y`!YRjQ!J;XOSu5XsOb5f`t$k*K)SFtx>wWf4E$n6lFni&Wg7{@Doy)sc3V@ThOnLDr_)cC77U9RC7@zaWoKjRq>sx)#a0s|<Rp8c!lc&4HdB8Z)WYM>pISO3shK&2T^MHEow5#2$5IPX<MoscUu2-+EcgPQ_TC!X@~nLih-bZ*UoBBb0z2I2I$VI@GjKKu7GVg%k~!O)=vicPn1&2W)Cnn~Pcd_hmXsmKP=Jm|pWx|rHWf!|Bx9aUN6YH}MYj-%7uor&PNBh@E6aTsL`C!<NC}d}__=DAFekOIZBo%&!ph1$kIX$g%XZw;q=uGfB7z%%_k{K4NW5F@1ARgTtm}?;*Y$EOPh<q@#8t`Z$dg5qOrfjv&phawB-`VDcoP&OTokajgrk9iVL^KyPs*>ZRNUj+0f!7`;?(V;B83A{3|9yV81QOJipc~^YnEr>9=7vnmhjkx941>9(yM17x&5**KRQYI)g;Q~y$wZF4-*ul#RdiH2aV#FFwVIw3)*duR6)P~13PPqa>T%_lBY<&ngm75SOh!JER_wa`V~q@nC>P_%#G_)gmh4#gJCcm)hmc7DS=+q5ziq4^se>%<v4(lsMbIcR6%p*OATymq@^cq^r2Df{kxZPP>Z7FFI|09vqMa#Y(~dmfzb~aY+nQBW+o8uOH;vdZ7;)dZnZcwceoX)sc3B2&5)Vs#YJ5eay0oPshHQH_Y?{i%o1x;3?x1C+^S_AD?MKfr|z)_<%%wPAj7XWhb<D_SesIb>(~U?rSajh<RGnhj5o#sZV0DRGPzcVgJ4o9v6Qb_Kff%uq9^t)?H4ajBAjU^raNyg&xp<L6miHMwu?v~^*&E_C-J?A0XjVnk3<1S<)tMGeoe5-^An81T1*E%$m>W#u&8{%Zm^z9Q7dz;s1<?|T&O_N4TyO`JEv7baYWAUs51rMOWaWxN{9O*(*ca16|z9y2~QTM<jz=hsE;u97L8on=A?z*VwP^as@3w5Q#4=K9>ijf^d%vNa;0G<LrO77gTXOu{&gB0oaP5im8a`gP1pC?|K8guX2w?^nMJF5Z{lp)sSXKNRCH0;95KvVn&tqiIEVaF3?{@;JS#IwdzKuZ>tdl+s&?LY8xexoHb||v?4c)u^5leM)$@GxMB5h%KVyd5!%#sohJq9s3dS-NJPM(2CLETGa_1%g*+}U)UmZg^4ISnn^#Pgb^==meg)HGNQ;Ye9q)auR_G+_lqbhpDxlAqXv-RA`GTk7RO#pm(-m%h*h==x-mx34Grsfq3(>JF%sm!4tzOGiP2@rqwZOS~&9nKR3t(uVWh(b$ggvS{EGcOy2Xg2)Wz(esdSL-O8ftczjzYF?k%w-*!$##WL+X`Ya98hbxCXp*;{&}TYxlOcy;+;eshn3jxxI{%;dt*)viqCxJjy{f!z<(lohw>4nmS<YHg0@3!sHgTf$SpZ^bRz;~myl?Ld8;L<O5_Jcs{Q;DIvA$Ihz*XE-WmDU^e`Hkb7V+xB*QYN)bYJ%tmw!*AqCcJiM+=E$bcd2w59@+iL65(9!p)RdWl9J>6CxR=D~5{L<z87VkZMGE>){r0z#{6Wb?&1H>j^vUTg4QgTaDO*N_y+xt}8fWNaIub7Ykzl)tV!;LwKhtbU3E2~te`(+RVM7q4QNJtbT;kFvCJNuUdBXCN>7+8b|vshfQ4GNCM(srSN<^dyFp20-k$n2g|7PbX}!Fb)|u*+F9f6*L`hF8i|aGeJ;rS(7Wq(Wkgi$IafNk>ge6L0vpjqog$=QJx4eZos=DykQL&(x<RvOd-;a{lJyM*G!4}s7CeCU#@_w6ZDaPfv0B0?S2jWb2QGiuSG}$;lsPMDnd(~vqCRz)-r@y22j3AfLBnFo3C)5fI2*w%`l4sB>E-<Zk0zqJo<1rC<XPX@K1r0mQyp=%WCvDSvjcg>@T=uBZn{nR!=MD%yOs_abK3;C`dx+?z4qofuKmhj@h^>nMmzVxtFwU>!GuRh3fy*UhC4-{}&Uc>)GGFaVW=y&Z_RNc6uo9x8e}(9C`eW@v^aMD$ZXnp5*(kPPOILLL*_=-e^RD_XyZDl6g|@i5XHz=}BmHQ-3L5af;TkbNZ4~coJdbM@*H@=g}pCN=ebi0}PufZhocV|A6L6aGj=fr{ZccG3wDgU&;zcXt+sp|B35d>?Gg&_#yK3Sn10)d)&+M<;(k`XKOP4GziVCw`E4c$miw}#>uK;EL#SWwHdf&P=FdBHv=b7AiGm%)<}8OiRk2<2C~E2ZB0o543acvd$_oK**?XK6E|Z7D#C=ehCp>_*6gqKwvTOS#xRy`h=4|x4;DUk`nHYERK$I+3AqVIh6Y5>8)rbQjg_wgIc&~90F_br?=Zt3Biy2V1&&tUX{8dqk+AZ;yJavG98GxZ_b@+nAUM@2<+Qzf(ZOAIZy@7ujNu45pGYazzL<~@D}o&V@)+YVmWWlqVKK)?5k$(zifk*a{1LEZ;`H%m#e!8+7H+qd#j2BP3D&0e?VWJf(~-^WG0KbkDT?@8BuJw!+U%<ju|K8JRn{7#mg5mAn|l(A=!njRQUV!O#d)e6yD};<-I<FFeWJyT!Dy(u=roG3^~h6Zu5p6PZV(Gzzp!jIIysQ#K&@5(%l_v2{2eT`00L%6BR~?6HZlW$x^g6C&vKw{J!VeR-JyiK|A_eyr%Mzxi(}(&wC1ahX0iEFmj>X+^!Eayfh6p`**VW-@CS>=U`q3N;(Lad)5Gs#aUv6>Q6YQwOUsFHJ*#np+m~3gThpmPE!@j&_2<}Y=oRwZ1%f5BEnRI6e)M=^7$JuP=>!=OAsjNJmw~Z42@lK~vKmy&)86;m!}e#%esIno3W{4j0M*as>TY-{dFHF7s%u4fCZ6jz<bSys)gD>zsxd(Z;1gEU{c(j2jpbGr6fX};u(oH`)zvfJg@$Iz7o8QAEXf+$S9oy;jCU!p0er{Gz;RDPP2AFDe4(O%-G@pWU8gTlG^szTZ;zi9(<hQ^)BIRhOSL07%c8>v3N|_()4&)|2kdeGDEnd!4mZZ&Foc$&po9%?NBn3JdL1<A$IDN)Bj)N}B9!Tu@x!w(9zI^BX|-YaptJ5Nor^?vOz<fXhL-rUy}(<<wI<PA*!Gg5^_Sl~EF@(u&pJ;+^G^cNI(H_5tH;wt4nc1eg6VBiQcasT>62CHp!?xUjttSX0l%IBgxfi{b}onuo{nbw=@08Qsc4KlP;AGF?N`>ag8mT~ma7;=G!9O7?7x@%2068iNYc0Xs)}j@co7)YlN{Pyv8a#>agQV*3!`_563tNS)LJb9GbSHsgJY8ZR_xZx1b_fO7pWkr3Qp64e~|Q=&=V<EIwyv#!A-5Be}E~{lYN2Drq7|1h3Uw3N!N8ouBajJNOaYhR^fFK#-1a>Aq@ssEcmbWwBO-j%U?Bqr&l*nRi<G5*}bkZKn?SQ+3e&1IC#Smv_Dl?O>y5>kU0*7{88ZL*PdP7mpMNCM^A~Ok;=CM58X3Cw`kNZ$npzBUHx`vV!z<hiAlzV{&?g*tq&BcO2v4hqplWS3_dh6Bri0=iW89G6us?C7RK#x9{vnB0TOiZ=ji=NL;3=-mI>WuK0-q{AUeqN!xLSeLF}~I5loPom{=Z{?a7cfbW5>*I2URGK~dvtqbCe$b*qBP$GD3ow9|21I3QU)KR2J`R-mIV%fiFVfWvM<jmeTWP4Xo|vR9*b!4Ja|*Y0amM|?iU=EtPO#x{*-e^Kd4`enKdRhF($pSU3a(I%GJNdEBfzC<^r>TpIVki3pF18z8DVo#6-3~|MBgRXAY#d%7RKT#wOFP~Icw4k>VhxPf25a-Bph0sU512>O>IH60ck?^p}Avnj0Q>eAj%P}>NKmsH<m^dP~3=~1sI96&`+9xh|R>P*F0}#a1!>!tLT`s|66>6YPPVV=rm|u_#8^N=J(|aMMfSjRQQ29Z-x~?FS65Ic~;f)M+V05?}1u_GNU4oaCV*ziV1PGFDtav<((}|1SR$(OH;#jv#z0R0OAHcdoxMFHNh9*@ZoEzDP%&yaU#)ZseLo~$odJJY>Gm*kA)C;J04jyo73ep=$x;v({-eK-KDv=Kbxd<x|Qr7g9(!H@^w<_<(5IBV(#SuuzBN&jcRa+QcRh?sHL`*JwrXCKl_yO}jcKX^+=*ixrl^~%{BDhgZkm+EBe<1y-tjA}K-HG4^XqOOK151-r5G{`jhJ-i|Ize+T7dTn_yY`f;SKViGa9j?WaT6aJXa#30F4;gyfn}LF#gGJ(r1LROCi)V<9(DM%Nrde}B`8QsriW~qZhql;?B+8D2a|Chn06ygTOssGp8CELpB{Y^E;1an`poo*t7G#us?7;4+$fpwQY~Jj^ljZ-#f)#6Urm72JlTRt0<Dbr*2los!3UaRnesW0%6u9CUMEqSgob2eYlwxhOc47^;hq+S5WrbtLWFyVbIV+Cny%Y6(|2BY;N=CHq&z!xr&uG@uBo5m#^EoSSb3P)H+R*qr@c?NzuH8V4VGDaQ%gM?3PB>wa!UiS_OH^|wxw2}3B)7K5c}Duw_Kl=snKSKx?nX6TiE?X93*+@9ZFZ=k=<qL&@4kGG{*D4bh5XR>ut)%ym?FDVHE@vna9RnbPXZSvUqsJPNa{Bn>2yg#%Rr)L)(#jFiaY!=5n5fx&IQ!_Z*1mU;VH%8Kyt#|5srb$*QVe8d$=gB22ib0j|iJ_mfhPwEq;T3Sti7i5)nih2W_ec@6387YN8@C1oV}t&ql{cG1G3w!+H}Nx5`hQW_|8X(8@<In!<sY0F5wlgS-dGn5nj87D%4#-Ujrq5Afwhy8bghXZFp$gxZ`pTV5r<-kfZ)bY&Bkz|b=lpE8&SVjqVNqaDvTA~4rXF_g(h0~KQgO^e;wv%$ZSFAd!wL4TZIJ%+^xFEG7fKksvC@^jX$#vwr)7U643USPA`^#7WUP|Kh;G#TNu|tWm?XJ8)9ZX0_7v5(!V%L>hldtd-;Z|E{$wr-J%S!2#GfvM^a+68Q(frd1ZNnjwyr)ZL%S$-|m~KDjOJs^AwqcTBG#9k+Z$D^tvQ&q!8A&aKrS71><xSOc0H5a2vuQ@fphzTPW+v7a902gHwTJx^{INVy=LLcDSg1V>ZLGr?YX_0@v8@;jPNo2vqQk@0A&*-LL%2|kD$JBQO=+|XR+NccwV2qxfE>k3z$)kxD~TGi=|iuNGO;xPGM-Au%e2$jP{ky*Pd~aNLOsO)m#DaK(iMUIj5wo?4?pZC)Ef|2K0))nw)(H>ND57hg5WXAcc~G~V#wp#uCZr`-dKQo=hQo!EkZ&Eo*20A?;YkDba5|nkCYfT`5q(!IL~m?R2o1!cKqeXd4!8sw;kT?UBZNDl^TiS*l}rMk4+y?UM|27KoCe;W)($4*9X^ucPPfPr=*Lisps32tEagC+@pQ(pns#yYz(m9yMO2jg={@|`Njv}VX^@aB)csc<EdZ)Zse#B38>MAwOo#hOsUZB#67@6zB}-XK{&L)v|DC+=LQ9>TTN=yUSA^5J%05};yD#r4sv>PGy+&MT`+?-sYCJ>Mm8pv`J^1^&ya4<ahjk65d_Dj%=56mE+fpDsww2$TSqsIa0Q){2%${xhc>wpM$)1EFS35kt6GD{U$6V4lvuza%tni&U>TYZoOP;ssWn3Jxo?PLj~Wue<^AowD+Wq!YrC0y9eWlB9>y6af<vFsjm5<!Zewr`uD%3UlwW!8{Adgb`MV%6`-Q+;FEY>q#`sMy&z~)2)qyj3po!G5BQx$54eTMxv>G&$=9nA`L<2VJ{wRA5W~ePGB=3_lQ@0}kv(ErA%EcdL=f7ThBx`kvDC5PZ<elVuvq0?y@<NBB7&8N%vU}RvvAQ&!k9YJ-Ia`f~c&q%QfA7hm6%&20ECZG8gYHZ20UZ7^{O0O1IbRnukVPi6pU%l*j>aH>C5K&S9TJ@h#11^3joH$E;Fn1J$wI7bCY+)JOx+JnG!T|6(tNg<_M5`Bi=m?+_DDyYoEVt~Q8a2>wD87B;Ee-IiiT(|A$&X)s-qrDBsqqh1)-FPVn6rcq~j;k=(rUs*)g@@V$UiqA?7*)d;1h$-8A1|SMNpfac-`QO`FIbBko=PvZ_vG1@#TW_V0`?Jamz>71>S6yfthS)e184FO|iv;=Q+B_;gYHgi+Zv?IxuHgruZj7F?GIyMX-kHDEYJ1cw%23m4gDVhdrZ$R=0VF)&vM$OPW&@TqF)w|<LPWCpmn?Fr0HCGdYh%Y1_a1)@^!@T-vHQ`x-4Q|W4pD5Lq(5QFJop3<<bq(>;K6tCSq-L(uUVzd%BUDpb6DqwCezo!xeDfgV5gK~-%ZMK?Q5oqm0$yMJp7RgU*aR{+D{I=E3daFK7LP%D*0bKr>TW<7ELQ&2Q58p?;@vJ*Kq?8DX0IJDDXnjuk7)CVi-QogHh|?U-g+V5@xrmTl_(dBekySs~*`U;+bzPb$K>KJUlMmL|fYy`jfw&b<b%_;$NY=E}tHuG=i}0r2a2n1Gfjp=Ow#U-|q>1^Vk3}uLKpY7IKT*3<6|yFT|NDv=a^U{-oFklzxS0Ah6`VsyU`AWBnQ@rRW~s|FWVadUA6^~BrD!f`!=2H5cHIoQz6R4?^H+qnZXyz}!!cO6mKQ=~b=cGu#tCH~&vk=<VVAUGK=X30YTKxsL8oe4IdqUH6vhZePX3a=2=s*T^*LHJoRn(kEAYkCKh<E|lz3KYKL52Zfi1Fp;29-C-*T}H5CV*a83$*3%d~HWxKUw~OfGt*!zq&#dmbM|Q}L4UW0$SX1KI}l322Xnta=$Tc(~G=KgY`I7T$^_SVV^}Jw4c+lI$EKsL;u4rU9s2L0$TEYE7>^7QJYyic~i)2O)%94JpH(pm9Q-AY_rkY|w&smV04q#=IlniQJN;BSgu<u``6TV=D^Z5!E_yRNz&>^midFQ%1Tj?>*q|lV1tkX`j))9bPN}RtlkBKG`rV=qe58Q{tG6J3YWyL-d&Mwtaw@9~x35I+VSTWF`Y5g-Dbix{lYdz<rMc?jK6_Vx1?<QQr_zBsy#mZf&t>>{X%K`N>+J&@lt(nPs--^{V&hvQnV7HQIAM&A-U!#_CdEJ<yFJtj~Fz!4ZNh2$;2l{{>j~-n`F?J6>5CdR%tc72@)LZ|INs<8{d7@B#U{wp7V|&Z|3zxdXVQ*>Io5^69F1oKO2==}Kd;nvG-{tBuAR1<a3h$D>}E3LSK;FT|cl-(V5EavzF`cI8F3R!E1+B&0(ga*|1XcB&Zm-}fbxXDOt^3`mUAhj7LVHu?y&wA6=2u&4-#*OV+J6#=K%dO})u+T6p1QD(HylyM7od`;hId2Xf#;CmiPV*=6DblqihC#)iiL+WN`3%~R+k#)PehcOw&GJDNU8)f>+PJ7V5<Fsa#t(QRA9b-Ko-jaaU*=^2-qvt#_(t%!n$(Etd<F=OTdwx2%PeRW#Zz`Rg@$#W@p3{i-2?5&*lywAZS;ak2@J^<t1I)lT@C-aBw-m2|QyUuqj)<v;?g1C8H!=wzF>5_~7Kz3t=GvCc4Jqs4jW9YI$A&i`U9UoDDWyy)rIbYOw6_t#+Zz^#_e@R$lLPw$xC3$9#7!S#lxo1G9yL`1h}!Ml&4`a+%A)8Ga(l_l{u)*F{`AHd*cu0G{8~L#7Y}aLd-2I=V!ANPW0I;(gvWX`4Ty}1@%U+aFb$rOh0PBiK1^$>W+WMOs@t?Mw)tUNh#ZB)gq_u7a?KAF6ihT=#+;7Yptw!ZL}e`MVdVQ^-C&c2R+_hs3<>9iif!LE3tBr_PfeA^TT9~^Q`MvxhhrR(85vfWhbu;zOpSgzI(#OFg$?Nq%|r37H4lelW256)7CK`dV^b5Vy;Ye>V$nEA(?ilM85lIMRt^r1XhW^^jbrmHBmDR`?(@c6w#KF|!u=jsU%%w&S@V+WR`~~vq!-&c2-6Yf`T4R@-LgskSc}KJd}ienrZtF+5|fB&GBwbUYVgFOGIjh+qFZSu6nfk+a;rnwWJmbi;L7J@H<!%YZ(p_u|FzeRx83_DqibJ&51mJzWos*Q!*r6wG$3?SR5j!zcS+prc%6*i4>}j!{X5GC9qPKnDC2Hql`o-l_IQE!rGxHLBYX|t+m#d-FbKhCm;by`pM?9K`*#nrYr}ueoi~)YpwMt|Gz=D(8v%{1XtaClVVhD)yRd9plQc3uYkhohH1KFynzv;ozqrf}<#SSlYZ*xJq-@a8ieAhJ6J;Hq44RDzM1}~42pk-$7nTM`RH$%K$V@a2P!yVTmUPUi*;trxQexrhP_a0f7k2SX9~_ZLH?!JA?1ade>Y3O(uA)!QLCSs9O9FFC01Mfstso#kXs|dLY*&WIwc^LwJhp%B-WXdg-pj?RbN414(shI;`_A3-x7qj38tRTDzYqDh<?;W!W#hIzIUAvUv8lyk@l8YlL;s8Kxnt-0xs}@L#t^(dLYK`y_rJAAUiQWt+J9{r<AeLs-@@hQk5IQ+uKPv-i9`wYSw{VS?k)S{$IjB<$M@uRzjZG{UXzvFPQ9axy6xPxgYUtYk=@@rukYJ1zccjLmCXM<vPXAsqjQiUJJ=6Ol+6Vp^S=M~-p|R0|MoctpWR)?=TD=I^1I)<_SRm14zfE|7#}*b#|M|4%Y{y|yV%<y<Lk<m+hWU(zwI%%TVIC|MqLQot*AeYuzUMG<amKrCP(l0xVOU^T#*QC=xLB4#LX{yZ?}HQv8{%pPmf6=NleJ*XW7xYWlIS@_|Lo9bzC@6HkmnfS}BuW=7|bu3a&HR#UxP<2t-CnXyu}k>|R@sE9ODnySv0(gwo`qrD-q^JV;0uk_R*p8Q}60qz<GHcr&UDfWXp#38Z8+7=m;A5rRK{jcw-Ka3T_F<C>U6%A)@l4Z#PN0JK9$jJZfLi#=<)SZZkyAUL<0D&hbGGv!jXATbV~%~*>hWAmWcMH|sPBBp_LjHpT(rlH^}FjTmhASu8F!Q^s&!5S=70RsydSh!r&q9KEXxm!)mgu?kqT*`8)QaTYSDHTcwr86-o9#W>t1H|K!qLakr&+LD@9hB?XV@vz(>>M+uEn6X5fGja7S-<YHHDMr~%eFu+vt!Ste2l@k&vG|W9UNrHFUob&atuDSfL%u#F^yisw+j;AC1PsCoFFH2o@_Evi}r13HEpzV#i*0W7(|Au_Qqu(%;Vzz;FOk=lBvKZCZvT$0SoAWSx5?C(U6WnKQ<E(Fo7fh<|b@3Goo^V6p(m2EC4|YI7nW<Je&X>94RNHbg<w82_YjRAP^KzCUa>>I2%$nAV6|}XGA_Y8<&RSf(As>BA^M)Bu0@A(1WCCKJePDbQ=>6$3}_>NF@`pL5Rr7$Fm`l@q~0-$aFxR42E-ZgcIWN(121<G9a4@9iPnx4|+V@KS*YzBZNZ&+I&(%J{$~@3Kb5=2xmir%BL+uOM)^Wzu91;yLr=b!mgqt<fE}fYH1uuO;QtRgc3Lk3W<4`kSHi7$u%F5P#}>&0nv(wm!but(fO%=V7J$?1Odrg)xF8N^`1oo9HGq!C#r76mpSV8Q^)yWQKZq4b5@J{)7J|(wxt7wdIGr1{#8oO8(gi6LK`cclnsvPHE}&1+}f`ZM%c{j3wz-!uYBA3e3|>nXi4|B)%|%#Y$~a*de<^LOMI*rRv0(1ZsGTyMvj<7Z}bipFB_>0S<a0V6!||f8(mrTW>V3)njak+_9D1%yI*Wg1A9p}tL$Vv?&Sfg0}<$E=p2`~zdw5G!;c>Qdk?BsEZon<lG#Nv@D>WrMF}>y=W|J3*iJE~SVKBa8t(d9D9}-^biN;-D@l?-^G3|_b|1FIfw<cMx67*UU2?zy$P0a+zrN;nlFx)n3IR!@bLk>+z^+iHSS)Z6<FK@P>s(j&6q6U{PD#B&%7J;@mhif9yL;7nt(52^3&CgI?{#OWQbJ`*-?`Pj$)Q3TfOH{YkUU6|)WM?L>W}qV<kDAFuVV1MN{tS^t&4hL#5f9<ty8&3K5Qe-N0r0jm^hqH#3C0(7xY3WGzu6%a1R1&DJZHNE?|%_;Sc>SDkv%@CL~Dc2Svl!CK(DCp!{2Gik#%$2<IX%=4$;L&Qv3}6GR%3?Y&W>PsWKX7Psv9nw^Q6c7B*2l%tUH#uLih))6zs+vA<4N`zr*sxlMCelk?0{hq0}m2$TT6}DA;4U@vwQbC!T<*&VkP;xOdoAlcpiI{0D^oUIvbB?g5t2(ujkPL3CQn#YG({IG6i80W8tkksB!!#q1#V{<kSOb9`zX)cfKx9}LDk+N6Tm*qUOteCkV!Dl;!*!0*JN_7i%~`*hMi+J7<MyvPj83<0i%i*dU!(hz%ie28eb6$pmxkuYb`4=%=N>|h{<Swy#FTYF(nojtBJ;=HfYCe0@fwMAddbK1mPaJLF2=8qZOq<KW{EN+lerQzQMe{1?AavJsXFIGp)D0c{nuek|1WOXVdKMNQFbv=MAD2d=2X4VjEj9h45XkL(#SGFlPAl}XzDX#6Xr9WYCaj3;49Rs5i=`&icQQJo0x?Wv6ofkP*p0K^OtU?q{}?~TMWvzdrh(FqcVCn64RPM^t(lq>xo)0pgHNZBB*L+ARXo({AfIsI_EhvlZSd04JWhF$&mc6HLZy<F(~Tb(|^q#!!S@>b3oH{4>6dIhzUhK9o1A*BV%F|q%-2diK;TnGFAh%3luUjtpb5Sjdj{YO%}#y#N@P}%CK5Ix|`W5T2qsmuGg_7^TfkKx}p}BQx#DhE)zq4;(+n6GD%P#1p!g3v!Wdnma<{VSRsw1TdNa+L}_+*RvL1SMW563nJQiLvhWmjOwmghGL5uGgNK@`Xny#q@=Vw&jGNT7m*2M<>UpCYu}Pyk*(PG37NQYTjz`0}=qqC{bm#J)i&64Ie^UNS=jd^zY7ifMyvyG&Mk(Jqe!CS6xq0Hb_wEwxpv6-32QJ|yep|xZWA9J6bBcfeT7pZsOtHLnD70Ysz0ISR#-r7g(b#9Uk9uav!!k1@qcsvw#x#{Aa`+yE3|B_pl^HES1Q9s+$<kZC$F?xW4H6wRNUkq-gfIF(sO|DG<c<!$#&EZ_CBMg!+qVq=HP<{Zosq`at`<ontfjFf($Gr8LcNaRvP<^nCKBoE%5MBFs%r;*CA5xr>IU1q&3Ai&KAszpI@OOb;ot&k0tZQ|&>+!aLdrneK)HxTcFuzv+kob2FaeA+V=5{iDf(nw(r@K&MldHS_K{-4$D(0k-CjVljR^{`kWr#y-2}S?cLhg>4TIwTLRrWVu?rjV(N09K$54jR>Btx{sT@h4*-RSgm^!UZXd|0lW$BjImJKk#1Lzuf00$m$KnDx3kRS~p0Sm0)S*!&`0w$mW>S9$^h_a9i1a@f@TABPPF44HeUDwowv62!9Ar-d41{da`sV<0(iqvt1R7@(yJ}9>r5tGYF$%zQ)f&yY7kVvN_<fKx*R2mY2$Y3k%9@PtWiYJQ1swxPZ45twOV(+srZ;TsvH57vD9xKo1xk19ptgx`ipy8(n4-yv{G+11yb6&yQ!X-qE*-#Tz%@0!*_kV6WFN%oF8M_UwsKTjnWIAS!B_}0jaZ)w2B009Ax#_qF+rt?9%jeH|J)C=}c%;x<(Ez~jHeZXcA8ft(?+3M_!ajFf{(lJD#z&~moBnI2QLcOqdyBkN!=A6d=H2#KM=cT=+${r;E=UsE@mD2FKnNGY4Jy`M|Fpj<#4(lespzZxC-G!OKW)&XFGIO1_wjZF`!PAmCp|iLk<~f%&Qj$@ce~2JF((K2xjnk#rG$JbQPGkllfuEVk+>#ZQPp7QzUt$?y~NpXtU$BqYJmpGWRR;(2-^p-+}<+utZo#CR-!SThVfhMtj`i6BR1I}i@y6-`CA|SkYs2YJ}ersiTTDCDI2Tc7#^@si<o1|@`2<52V$gF#AM0hRx{dBWivEIl4MO4hQ^Bg%yn63>V`+l(2<TwV))HskUw&pqX`KsQ(LoSuq%>25|;+M0;4|smFW60#4FDA$`wH~F_*t&HYUbgJ|E3gdCZ9&x<Y=|%9P*`T8(STR~X@oyL*A)s?@jpp6A9>0|pl`Oi<V$k%2-&i`<4z#08;oK|tt7onCD9;>TDPj7btn5MwcEvdiURNyJL#WYh(3r5~(q&y{hQmE-o?I#DD^jzJ_Wd8t|-Rqb%tw{=sJs@9@dY+mmek;D&;R9=0|ga7Xw!Hu8Bh>4hbSWIrK;<t&4Q}myai@|(z%Q17y%x@F@=Q5#<wk3JoeO$1Uz8H+eV9a?%n!)v%=0q{w6>>AP5!EvF&t$4eWrD#l+(e;VDkxWk8Xa!yPDgT@3|tLXcar65WJn{>3Yg#k09dKG(2_1GnXIZL;>E_+iNu&^HE|e*voJIi%OG;9QPs38O;@PndPVP_gD=~)i_qP6{Qi#345j<sxV@{Zzs%ZMWlWHU2Kr0~y+C4RN)lr#Dib5$ZhK7`hGFK0$t?D)OFy8?GkH86N$ONbL^`bXwOd2$QOv1#1{hE~9|;oegfg;Wlqs9k!Ys_~boq<MRI^#(*jy<f86rfcC<+lK+gRXyBih*5<&9o;^Vi?&tf6EMvSz3x*yyzy0RR91lRy9%9w-zE#PMi2nk8AB>H`GA2$jpv1k_L|8md?jf*EKKGK6LT00x2}0RWs6ovj7?$#_jWBaL8mg>Fp%%cr!qLMZ<%dPac2!5A!;^wcxB1Ek4tpB&vf)471&M+zZA89FDaIxDkHxsKHc(gS5Ef;ve?ks=jsC2Vl-$a+AHaP5;7fh>D+a`*HwmVp!2Z~Iuk55L8H*D9Rp<o}*v9a6R-S*UYlfa=xe>*2!|F#;gsu=(kwjV|Nu;Ncj8S5r75OG3?N$PcVx7x6)RhkZiGZGSS<$%OQGeM)P2(ed`SSCF4;wOh>G<r`sS&OoY8hEpA&&bnaX<X15Ufra{qAuTxa?QOqmXg_NB$^*Zhp)>de2Eg*4<E9C$G8mxZgZj$%k%;8lh%D(lsAl8*sfumT<CYF+-0|mvkP)%v(Ewx2ZG%>uzfHMt3%vX>Wv<}K^X<}uNCb5rNc!F(>OxYp8b7eRaXI&OxV9d{tv=uwVWf7_9N$e8F;$L^;>VT3<3cFBmuAX`08O##h`2x4Qd?a3KoD^AHBuxhToMJwhm(}aaLzVc4h;BB$^gk`A_5f91*GaF@x*d@M)-nZB7718v;vpCjJjOxQGjh20Y=rlGIH*)E*P<j=9mcKQ*-g0PL*`{^KMBzZ}D<8&7kXHk=Rtt0}d#2Nl(WX+1aASk2=EDMs%4}sU-<6Tc&q*xj&mqd_EDE?Y!a5=ZmOI`r!wRPrlvf44_jjt%2c{of_uOP`MLC_$oHAorS){A_ovAvi5RR<z8BN6aurAG{l>f#u>7(IRJvm_xZbRD57B=7AoOC4r+|CaO0DwV3>YA&2yvzDKS^}aVS8UQmU}>dU3B{V@RSj6HA&L5CNqu*NIPcB2pdtnPS1D8!1*LgI|W{{mRkpan?uY5a2JkpUC7mxj7J5u5imSW}b?{%Eg3iKS5k0D8dRKTF|nj<+?SZn|F<C*7|XXgB|feg18fq3p<n(El~vk>J2L~-h+uqKdvJn!m#LeUb(?tBYRNW6j}~!Szorywd|QBKlI!y7{vaxC=n)2K_oV6VM%%uN!kC`h251-jo%2IIDtGX#dwNge(3zKiwy8;pP@lNZcHiudGv}m7eyGsY;C@;3|E&+hjc2TJ0*#8ISYK56>G}HMJw^mG9U}Le_uNNpejM^Bm~S(Kt$c&(uaIRjq;$CTaRb~_ZjRKxYtUVg#a>VRw+ICa?lGAnNMbrxk*ZCtA47>EzU-+WshFk%2%!fy8T;!^DiI3T=|${Z$1-QYje@uXvk|Pqu2gsWD#>S-OPe5tbY=ibZaF70h9n&G{q3bH7pXu9>nmpCQe72G@Y1vAhkI2ND327U<Eaq>5=Lt43(sI-sFcmKE;6Kzzzy1JCm&T()S-&Vs%ihGpMvZNnj$}0e||#c#)Jm;CEc^E1<O=^fKi*%W!?;%_%f7sj!bqKq!mf(@YBney4y3HB1?j_4R=azv`))QN{7vnM=l%mo8Guk@p@_^5BOxicMEMRu&UD$mvEOdoX~=%Gxe@Yb|tXp<jDW(+ka+4q3A(tvCAnFO=y%8AFOIWRH%JIbuCTy+^NHA(<a*q@afr(Dq+$6rg}Q0fPPToH(Q5hKz#i48P*HO&*k(111q?`n$KRDaSH}mt??pqr!Eis?q|UEVxnJtE7O<f?>3|B`TE~>P@J!k7Ga_Bg4m`bp*HNVzCLE=K1ua(sn%8;i0>Z4KaWqdH5KvsRUGB>q+_>9;24&Qut&_Y^lzAc{!5;ggG`@uc!&b!0vwj^@F?Z>ZzfJPC9XUSIW~l@k11Gu*MWe@5Nz+7wOhE>#87BpjVQ&;121}TXWO5d4_OnYyj|>wHdwfjsHzVoDkMfKEeMzbqfiv`4~Rq1&`^<%1EoliLb22inSE5h}m!Vla94X<1*33QD?2E&}wAS`d=Qt%YvF>ifb1wmS#heMq}kV<A0e=N23c{&6<&e8n<}xD+{=Ps`BC#umwINe8Q%<pZIIC1Z)wE>6u`xc6HEQ5D2=qvK_|<>7GPwN83=-$PuLP9&C?^$gRi4Qw>$wC-}z={vhmjXl>0SuRG57*Xk942?lUYDQyT&L1gjXL?gfuGfzlH#xUeaK&5%SpAv5?q&ZT<GRA+cSqm#~EJn?GsplZ*bA$D;AjBQI^(9;JHjJQ}o&*&Gd31hS0}dU&_eI9l5R&PM!%$jKMds%kCQY7jy5xgd0e=0^Kc1JdKJh64vMc@A%2r9C?Apq548|^-F>Si;^QL(1)+MygAygWhb;}O?)$R+A&29$6Axbep<4qagJ}K}EV<ho1pODkjSf}ph^wF~^qVw=oX5y!PuYSejR+=cq8oLgz-wen8dVf_u0D44Gc4|?>N`b3e+V#JMFon8SoOVeK>>-5mS4|@ML0lr40YBC{)q#{kF_Pf9<Tk{?o$-+=phFm$^i!_}D0eJddE}C~Q#+ld1=0j;fxSq(8cs~6(vvn~Up>)Zae`SrwZ3;D3^=$QO_5@7@L7?{<tE9tn`w1<SevkZTQ*Zg%E<>5z0QpR@@w^)1E){s8kxiqTrgR#XoM5^<OELBG83G=t87tk+HD+fmM)Zf_8<-dqoIy>rlWmxu_Y9j_4{12&EX;SU15m9Qp$|<g(k|7MG;lA3dalszQb+klMKy;(|unOb8_qH!8cx0PBTDvV_C%NP*IN`V+<*ZU20T^GD1_!tmqmlTiCFDZG?ZXTJMpB!ApiT3e;xTgGSPMtC~j-CR)p-fk`d92Gg=PZJnD}HHWs*JxUa=-w%;OH!FFx)hn()>Gsy*qDmT=6*idQI<3+X9~%7<5FGHZu)Q%q%{2)RhH_q=N~v{-OwfGMFHcY3d5DtOD4eDIkWZ+7fHCcH!vriET0MdFri0}hNM8L`#$UM7t6TrssE#*h3J0=ZETQ>Ixw0v6hG+%YpM(W5#)n5kl2fko9)I$B_jNe%a@j|uPv_-W;ZN8_;hE}aVQoT6M3Mrw9Bo<IpV6xXO8vwIAy8`cmlTt721b+y+=HxM1RWSSh6zbHa59{PdH}*eRfilM0m0;lSwj`kwPO@prOSF!fhKTY*47M}+*;8YSBB=`Rh|4J1S(oU?ZubkH0+FsD&8(4v^qzZRN_p)J$bZ4>|-6R@=hS5E>i4#>Y|8s;iu$V0G-RjR`w0`RmebDqDRhF%*Pd53aFIx()%fWX_gj04%JdXdkwTMn@_7~PDEoSvzd)yMyxwQAVNy50Mb+ei)y$|k4NOw6!}SkClTd_$yD|P3g#u?O@qUb6`w!LXl5)3XQo9+Wv}O0Z_(pA6*$o1KTSX+G}ipIg`f?(T%kvYDhkEAfbD-OJd@%zZ;bX<brYdI2v2_NcPra~bMCZbct?h&tD@!|tNTp;9F1)hI>maU546iRS}ZBLz20Ws+}<X+rA7=YTK{hM(413s$BK+k93$r+ScTy+NSWQct8wt4W)**xkS{WUA6mUoBCg&>vmF39hyP0l;YV6}^;J?&gq>v1*w+1zU@EGIGEyPq0AtHR>15njpzd|rvxmR9a%Vt?QR3p5y<8x_x6f-2o=U-4V0c;+Dc<UI#wYxt^s?P5j_vqLpY*7@!%rMfdc$OY=#i=%0ayl!-zh3h`Z|}?dz)sD8ih0^-j7d=SRhR0low$)`y~KAUb&F-|B?n&?MNEkWq9R;g*HFWOG?duwhB^fZped<dce7Bu}`pzF-K@EUw!fqOlA5^9#fv~xpmRZWGn$I2Z_#4*QWGvQLQZs$VpmC#3;1lN>il}Nk~<L{HCj75xJzor8kBBm0VQvw0Sy+XTe0BsD#~_T`0(Yt`{Z#oVUq*L=~!wo(#YL81~8yXPC1Kl^~k&n5$P=b|YJ3z8!zw$`VWwwLDotf3|>u*)(x6)5|#11JGC&VIqm%9R;m6)y9sm=1ILUe6=Pq_3zbUV<igW6zgH%A2@{%mhh_;fij|5HJmViiqegx{!P!gXjO2+;|<`9)>cH!U}WGFE;gef`$5x3##JwERC8hB{_c&>bslRx9LAMLEt>T-&(nH-Ta^+5E(9nNE%8u%R4Cmhyc!C>!9|38lYk0$TQ3oH3L*`P$Q6<3)`25YsrhcbjY4@C^hZB+J}>NqN;A@%N__HA=6kycnC`%s@r?|nG?k5XpVa5w{+Zmg=d`@hb#?DwY~{)8Lr-DFXSH%cn2*)1J4gbax_^`%JQVD1^oc)84Y^*r+NcjbTlttlbaGk?v(2_s{i;1s>N^U(S)Yy17}_A6G1bV@W>>YrFB%LYKwVugK9T^(#4eudLtIG+1c6AAHo}y0(w<FSd>t~M!%nB<CvH4S7?*`uXa$8sVfR0M;u^Izb#hUy(2HH*5yWq>45nvMP%V*n=$a;-4NPW0(t+L4^W2%T=B37K<?V;cciIdj{VD>>USg8(68Mi+{B`}@5uX=|R-r>uv6xm8*z%d>M>s5o%3qR$4oR&<kt`mR*<d!WK^kr#8sqc8EQvCUor@iw%6U(g$4S&!rI9JNxwl&1a|a=s?4L=?hG|tv%^2j_H8H@GG|H(7L0X!V=A;~O7QGez>J?f#ag$fxf<45!bFINO85fCKW*ApyeosMSn;>@f8CvS^KiqP*0T{+aaAH)U^r>E2wpV3lD?-XnP{1n-NlmusL2=dsKwCB*Al0%rd9TpLQ~+UB5&fj?mZfSfhVqsZjG9%~V(}4+uwp5}Tgj&J^NJH3aD=qP@(#P3;=rnU93i^gKe)5~;!>PlU4f2R(C&I{rZFszqPB4drcCdA!{5@+&rf3DqlKG$Or(>6@`7g0ZcjqXS<;mqd+BD1z0=T!r$=@mlW>;kg-D9_x&iKj{K0#3izEXy9D+&DCwbkZ0q9wIfCEKPwdydk-V39y6hrM}&YLjBdvY#Afk%Y|OMF#QiF=p$K<CY|@$v!LVwC1mPH6lbwx}psw)@<?>bN^tldvAg3_}!iWsWK_u0PUXx?W>F`%JgRjoM3$^&IsGrouJ&GCyN$Pkx{&esyM^`WQ~vW+B!qRPSdF6P^7f;3qg2DyG$@Og;MVzu|$Ykw96t?f9i+5yCT{C|HuW0H{Fmp)VWK-EkkAX`61Wq=CE%qR1-75a9&;p)gsmTK~bq|0k2DOTY6o=YsUFyqv4QP%xMEg@d$DHiH#QF=(phDK;A~X~g&oUxO!@8YOd5r>eY(ZvVD~b@nnE!dtyb!ElZioxW;MRHc4VYh0+BWx}m%W_D?Ev+Z`Yb*^s`)LqRSB;I?rhZ~g-Mq|lGhmbD=*z0J^+O9j}Cek&Fs3h$2oh+B7j?8Y|Ye`Ieau&u4V*&rB!E06@4dc3rAZZa1P17km^7TUwOO(^m9J(HZ*VT9=?356j>*bh=K3ah8<jNnU1YB=c#uaBqM_E`O8AlLSDPgG*jGAp%M<FZ0F&6do{0MCQ7nSNpvu9oCR1*pF3yn&1UvFepJ`k^A^WN<ldmD7>KeW%sa;3`AwGAx_z(Tl1SW~VN61ajeff#Bfhs&^Niu8ChO;H%^GED?bS_6ZKwejjfGMVOWkd4L+wJMl~<Fkt57}%b0<J1SAD6_=^9+p@K3SY*hNP4$msRe`NA`p>*VD!DL03;L)1X#p)93tHCcQiLAG#+Vxr1`E7A?*V#QI1o1Z3$G9-%*VQSBcV(IE(Ex189xTzzIy!QLcl}OIJLthEKI}Hk8$F{D|iVOOQQ^+%n|W$6DM3ciQegiLm%%ytg%Orbx5{kCMX&9I2q;9V$y8Ve6?Ag<CO8yNoWd4i&X0ci5UE&*?xCcG#b)@JlSEJo-(m17KYPZy01Q9ORRLO&(qOJD(>Csndh(s_mIm@tTHpr3))tE_S0p@e_cP4G<DeA{o;1u3-K6o}*q}V!S$3&X=bJNBEdI&IzF@Nvikoi>`AQzgSRFZEq%*sSjm<>ac*VRY{yAI!!AB@#0@#4n3?3Zp;5EBO?tkIm4YJvJX($Fy{CWB{^w~1QXA7ee4hjZ@+U=@FZ5`7|qd<Frc6`(h1FVJNo$IxzVx_6*<|W?7NmZLbUrU>=D3tQ4B|Z)ypB!@Ogk&ogEvH3#0TyYUPqWA~h7Rloeh&oegOy6@tgpL8lI-b?I7q&jW29v`e@ql(|OM$*S)5^g7mkplfNBJH8@ptexn1Ms6ni;TVc~DwE;ID@J7;P#E=W_B4=ZuPRxXZ~UIwyO$8-t7DJ#)Y1f&vj$OD9L@yc>6<-UX_}w=;%cQsoVnS6_zZw#Yb1})vJ6RlK=eUt^#`xDU%C=+mU6KDF>4)4KUM4Pn<aa9Cc1SLp+#Hi`s8Pt>Ue>0rUbgYOD%azQb2J=%Koc>#CWsZR?9XvJ|Y)!CzhgBF+`FG=y=3*!!X$Tt~8x1%W#=kZ${!`*_Hj|wemQAsDN#ZK6jemAiBeanOA~gYja^AWs&3e_0AlY*00;3PCWWpA79jL$9yT*lIa;VJ!B`Tu79iWmi$}AcVElS<>fDwoPen6BRZ+Q(5_&NYw+7NplFo7vgE#jQvAUU^5c4Tm9H;k3L<USk-EKkXpT`kqF9<EUOOUs&V<SgDT*C+Q%H*<lO54DCJ^Gsj>vpKb~B#X5d}cQQ{)IfTM6m(Oj3&4dWIfNH5sonk@aNy*3V5a2B2<l$@PQ--mSJ+if+bHQXWp%#oDpd(zxpmM*3c5NBakox77IQ4=q2?rPIgzaMzr=FJcMMSoy42Tr6B$sWRyZlvggkAs_Sn#XEBZ2fKb;fmm$=<W;X@sk6dDM;{(Im?Y~6!;z{_Ch5H0iZg;fu}?mb&Z|%c;aa63x5EZLp5P#MBCh~IrZxASfQXZwZJr9HR1edMuBzirggC;C&d`ZuP^NiMT0<juaEeqf(|LLci))r|tA9hTBu49nV#}T{N5pzwSua|)TxC#zz{*@Ni4^(~Wm~(Uv0E9Km)q5H8_BA|$JVELELJrv!?S~CZI(ST(Je}=#8&C|+@F4xpC&{{V_gflm2+c0m$yQM3Wbzs6)<&6LTLRvqx7UjoEtadpnLkd-p~==QsSgH7gzMJ1)ABM0|0~;hSU%b=tev@JUjP0{q7C)au-v7Le$Mb>`}!uN8Fn({J`KNudSk{oA@v+R&yLK4#($`s)pKx2mCKG+P!4R@q|ts8XOG@-gE_9-tFpVNm$3^kn1P^LcI_Lug~Ct#)g5UZ5dt~a7bzs4K#$7QB}@Yti|$oK8$<8uEZ@HdjpBelB;(Tmy1#p{o*pnRmVG&=&Hw~ResEZ#k%nI4)Hh}QkR6_8xg|l5I3u>^0IwFJ2Q$R2iV>PZS0I;3HtS@j*Az~Ke9dx1A_w&fWs$ltfIJ1ISR7+cLZc0L}Rp;_K^RYvx=c<mEnIcf-Wh}&ELgY89rli^4S1i<4MyPn)d>9y!gH4z7N!1(rP4onVr_EgT0y+e`IUBog1LnRUjzOqH!zz(jW*YjUkKnVpCd)of%Gl?l$2AcXMftU?XHy(ENra@K@GVhHS}V!h>@h6OnJO$wqGOtq_+1)CW|tmf1d>U(obJDEyQXFx_{BaP3q}IY!755g%96`0#bJ)refAJ^Noex$0a+uU3`=h9VXRD)0vW$S+{g^uJ?gkLi)B+MKK`k@^nkaR_zY@5kH(RH=`uLtn*wQK0liz5^M@ZrWoa3(vCLq&5wJt*tx1*Dc}u17gX%0pi9o(Sb%T)fs|Q&Ym<9#@7=^I`w;i=@xYCOxqmM<Q<m|PYf9lDzx0r&r2kRb<dzTOBLlRjWFbqRSx7~?_sli<m0?7f}cn7)po$L)R9ZEGAPh%G_wg(tEl8=RsEBR(Zx;;^PXPi52OJyCDd-1)|<#SD_`rdDTE<S?2AlDZJ^2P1=q2w!J@U{{GLxmBLoyV8BmwU=++a=2(8I1N$f+y71F(A*#(8uBr!&fo(12P9Ir48A>WF4BX~l{X%w%*1|WniC6kM@N=~H2qh&1cV))r5p3?9+Rf;c<RAo?_5pp-q&gT)~uUex_ZMSA%ZBt&!QUFs|Xm%B?`SV;rX^`^GutQvxH`GeUqWD{5RJcWG4Lu&IMUj&8!I*Qvfwg=>O+pa`S>P|Jq_#GjK7AWqJ35Q0^Ew;XziYH6VGwfl1Y1R;+e{{AHL*^iF>-SNe^mzimrqkL??A8*>k&LAQAQZcH5!(Xx;WcJF;fFqQ$DUuhbEu+cd@$U_$y7{E{L!Lgtlly)dB=ZxzZEDA~SYU1d1d{2`!OY;~I_+&}m@tUNn?wnv`v)4?L%9NDnas|IhlZ`qEY_ulsbONCuZb2zqo15`kY%gK=-mdXQ$pa?IPDkZrVX5Qv9Am!)NB^xxNr1~D@sRH7M)hx^UHkb~`LOv`BAj3H)@Ne-yvUtD;kg@_Fv(3SEaD)zic+hQ>qk__42k|7s+=+qA{AIfxw?t}1_5t`w~JPqVzizzF)iYeO%$3`R_zbqzIdXk{3Cnh72d|Ds?If>-MC$jj)!9FUAS`H>kVAkp2I<9n|YpGc#Y;=X9`3q8gX~+VbF`WvRjvrjO$UdABkS0Z3rxa4qJ+>WMBD{fE<eI#Hs&mU>%1N^<3`!`91X_vE*4AhwdfZXpR*R4T(y3NMzkc1C=*@R3lTJ2R<$SSdOuTg!dBP)2N@}b|#ZHQ6Wj3`LKJC+zE&2pCMF3c1jJm3tbxaN${WCM)t<viV&Zt|WR9q7yu()#yG*Zi>IYGALZzZq*(;*d%L5I;y2U-PUI;LzMm;sW|w6JZ+lcLIh^EpAq#v`361Z{?GeViREpZx-m7&uoc)yL?_)ETyhT|k?pXK9Sn&_<0<9kTBvnV|Nny@e+@t%iWwRqsQ~i|v|y49p4&zD%clLe+>?g&w`4><>Y_h#)JGA-0Z&@QibHD2tY#ezJ5Q4b!)PtO^E-qr<9Now)EcIK30a8woDbJ2(eOueMeJ!ppzZ8S(-|ARi?_a#4#4OZbTiORH}B-b5p`ONSjueBChsQI*H#CX{w8u{4E8QR{C>HX}t!_w>4k)(;4?JT^!kdty#g7*c^~FZ9Xmq09*rbH<?{N1a)&(CM5eJeX)SsBKE=gp=cxdi5}V@Ab8w^%_5m-xI-lOJVII$>g`fZD)Godp57OKZW0jtafxLRECSmmcku8r4)-kQCUOov+uhj^D*NI&h7h77mZjvenkzQYOrwu-Whf)4TqO``qiL{E4lzyoASzE7Y~c&HIRkb9l~BzO<iVx!C+UNy{OE+10OYj+yUu}B?*^4NUMIQs)e*p9_`xthWeY&Ugj5@2n>c8SUj2@`Kjznn}Skn@37>Soicd=Id>D*u)O5og>qM_LdLTM_-o^go`PGG<^rINCiUO3UrTMiH-XH^qs<RO!ZkcT4!dyI$k{`-(=4^e*-8=2$1klydo++)dZaVDANg}FW}{xCZy0-wix$QOM+b$jN9}~uz-_*U(CHg{#C%n&QJ(t*Q{QvtgMjPeqVsi+El4b!WZ|bC^(IgZJ(9z3Gxq_OU|}vFnDr9Z$R<6mOZ68XnE@y*%);=OsG=%NY{Ui!O*H#a0_^~>9kFR4)sLp5YlbApms20J<?j1Lq4KAG%pC<MM}>#MnoQC;xWSmz#y5R2=+E)2_)iFLLpNAL^9Lh95+3ZkasKCumn^bLb(hDu)BL1#5f8U{mwRoQ?u5E?YuqT}$e$fk9V{*SifOfJd}_TAqoFFxNto@0{`4%#fDDp?A(7rJyNlyx&31d6-o<i7O;j$43R%(U^?8_;cUf)JMsHg=L${wrYI>ff5{S44pu$5r#-*aYL4h5nxu3M#M@BU9q6%4gZTK8*{_DsW@@Y`kJ<>4Hg=vQWNPu%d;})C|COf`KhJf7LMSXz*5t@{4)O4rUq10zBMXUr{`>TAIJa`f+$V=Tt)}SFMtq}Fb7`R(Bd=(_^MHBM;B;q`?$ECaexT#P*;67osNihM)>@@Ym8XS;GfK0BR+905D(L4)|M_j%@4bbP3CoB2x@a_HDTUO}#){{?wOE}P+6U2Ria>a+hHe}+1mn%#JYtWI`o101kGJTK^w<j3wIl<h_+#rwyWK9%!@#)myc5+oQhF~0z1~3E!F6@X`A|?%77tA(49g{S;x?*s@EH=q|HUS84-abG8fOfw8Fbh}_W}FVm-r1Z1nHBvfzqex9`WpvHt!83HQ?rd+CN@!~4OH9<x80B0A+ASHhHuV>NKGNq{1{>rcQWEt6KN-D|1m}FWy_->3^~sCcI&eigmY5dVi6m3*y%FR`i$U7HVorcOC_I_GyjH>a=fV{`&Wb6XaI1$aI2?SRFwz%h4G1l#_&4#{x%QnVEB_*^bcXJjwJKKd6iIXGMz(Q2h6ntJh_H}_~YHDaA-KTM^iaKIj~dSfj_^M#JjK0{%hODJu(JT#g<`{;SN9mbqFSgqa@$Y&HS4|3D=78Nx=&Ks2=w!97@5n*uaX|fQ8o}cdXGoVGTGMz`v`@gqsT2+XHD6+5H#Ir4n0A^Ndy?c=?-Q;JrPHfPqTIa2psDQ#qT1WWD)06ozrJvLp((D-fU!Z_PMOde3}SfIzHp*s9OmOrqG}08EGs7_kmtCOq>)Lu8K_NMDGL`o^uD8&C0^6bfE%+NLU{tWH^n7Dv;0yrUmu)r|(W@P=U7OeY3*s@zv$@geN=cO3U66U!b)VU93}CrWmL>hL74b8l7)fTxQ(JE#cgyp!IQ&cq;jlIYbsyZfq}fFkFL(Qn3Jd9WAFaCOWu_MPjGYkdYV1};w|2Lg#9&+OawALyd_FdG(5=%Oo)B3e*K;K?hsLIA*`e}2cZTS@U;V5eWLz5Ho|M8VcmrwSTWa^bh0g*RK+jpSpcze<FZrm(dKG-`>`8yzaxp|6x^MOus_F87<V4G%y74~mv*U4ZGa!w6l(mIOzxCY%5S6eN916FNxPmE`tg(ugIDf03MvG^;=mXrH`f#mphh1KTlzu2}<Y7sOwsxksRn0#Y>k#S_88_JAb1-A!Ng65iB7B$Z}X5kZd=ay^pL^FaIj_hfrnRK1K0SeePjyAwuz<P}MXi&O&%Sf2@WMA1-J3`26IQ#9-fOVDM|fvpLVv$4)FAgQCH8n-M8Ana)GVxb>PGu;}KM;{jE)H85HZNgU7`B#BtN~GV>#Ty_G5gEE_q#gvJ?HZf|9BEqU=``*~q~DPq&4=;yddYlLoGd?|T)JRjoqSVQMZ{8R-BAAG<2@qOo<0&z`oH`R+Um)G-UbU!`49>2<klPS(r_7bC{U-oOzZg-FJ#40U42{IM0t+<o68%EhKfTlM~v!b>1-+Dx-4$x-AU9GEiEPtb&=6V>9cMdicB#!v>~dr`HO<jHvK`5q)(i-ODsRshBX&*lX|ZvD}QJk)OtYDUHp5Lg)?~sNr%C{`N+7#_=N<4WGfvX<9d97jW!Y*sC`-smQCqM7lCXj2&_LfPgEy!#X!nu`dScfkXEl2zU?<MlXj#4k=RT&BlE!p&V-SH+?&EjRRSYmH{f55L}HdZKpLhIMr|;FKaZHCgPIMM!i)vA({1J<<&W#x{Nbju-tN-ieZ2j8xm11kd;P_+1k`j%$=I|6Tqru~Ym`)>opl9|w=cr)EP1C9o*-{)VZ!{gGq7qc08EJ+N?-?xscTK-5O<0Cbu5?Z%cKYV<75mXkQ=r~8MfzExg+4m6@itlr9oQJ?iGZ<kT;GW<SM(JztbT+{sc(u#}1mh@CT&m6h39~OMrFj$m?mHA`_9k>v-nd?t4raDt0VjGYK3JgrtEd<gW!su*D4*q2Dn0d@{lK7a6jd8;#RUi@xMcunA?<J-zeh-K(>pJ}+ISN1Mq4TQU$(PgdA5aI)wT?Fu|SGrs$&R=Ic*#u~j^>dVDQ{@PsA|7tigz7j;e2K<f1z?7%#Aqm!z`{E<oU)juP<rUG_SM+Tk9jqVHs^22t-!yRfTb<3S3K^({LPb8=Qz$CYo^QEu76i4PYu<a0`^4jS>_SowMohUwHkyTG)l=23*Fr8NMv!V5Kn>y8v6!bE2EX(5F@?Y{nW}#<UStCrzwKBJ6z!BE&I-d)0B$T^-jfcwVou&Fz?U&<`%AJIOHkxgat9lLoYUW}q-Fy(t^{Fi=}CK!uhA6iVn-{^dEw77iX2tKYNM6h!Ky~q?i}*V!6<rPmB_H5?r<*>;%!!H%F2lz-S>B3)IG$*sMtez7`3+U6Ofu@P^#o&$i~#vZHk#;reNs?F^Y~5qsW=_q#}gX%VPAl0~_tt1Qh{hs!fRg8-rvko4Btr#@yzGLRMKc9$$sLQ=1DiBAWU=j&IK&F~G%|%n9w}=CMQ3m3r8tDu$(yXN=qP|Az&yAmW(oRM&J(BlUAat-T%bw!Y!=&>Sv{wg*gCCZla8+Io1!OY^{k+TWm(Tu2&7NyEp`;SgGQYtN7=s+*6VmxnUGMT!S1_VCVXf8In@#Y;8{5nSW#nfKNzmIc9jsmO5mG+xh$?RMthJV!Sw1}|tL23t43Vo4a%Lz*X?(&ir(Om{m)QEI;3fYc8OyC_;K<sP|NP=<qIbmf>*8#_)F0jX8K9*H5#TNzFdfC;=*@R?wxFEdP&a6ZBQO6rghms0ZfQgRMKzk$X7qeJ!^D~tYMsQVaaIBqYr>vnOMegcAR+SOG&bX3JgB{1Ls-rajPD2K9&hjLeJr5ZJ<B0@FJM25(NXQJ0tUyx|nB__lu+@cAjhVCMp$@cpSJ`MAWecp7p(SN7>7W~U|sIyatsoSb#QFKt>9(#KM)?F}<xrc7&yMM}L8g<NMV)=^-fhK*;>@X7{5`7P$MH%A1lJe4mPenUa843ZrglIz0r4>Q<|CgKqAn^>4R7AxxwOQ!UEyDv)neEPM&UH)yfY?W0Y2Le>^G}{zSe_^J-WopJd5os<{tFEI$JqT()xEYe8bO^sd4b95s6JnS)_-JZs1_bJyqU|L1~}@Il5RK7K+RgCs%glO-=I8v-cq3<(nFWta#BY}9Aakl;NZa%t);Q<OwRzhiaOv*CCt$bOTOvMCSb^@vk|MCsp9Y+3<S{WNF2+eC%4|DWtw9&P?$|XQ%f{uy`2eY)!qp~ziG&)yok5R84-{H%!NdVs;|1H5Ig?YY}6H5vC7vle$@il;m;R<#XgGwws_oV>mim~zz`$oX7fvA3$7uMB+pCpRUVqp28R&aEH(^*zC00QdBOeJ@Dr*iT8Gr)Y166zxJoCfx(XyvOXJQm9B3v_DBagq_-IVYKDVS_@ywR%vN*_M#l3{LxM8JIlZqwr<;l8-8kmk~5C3^{RkfL`^jb~{haAX!O>Z_TN!!ZlsI-{}QP`dm#*~PKR9f_MiMy@21bBxgl@{~PHLuSR0m)0G8<G<7xvZ!JzLsBNxd1$(YbquFrV^J5!Qxz-2<w18zU7|5oahrCy{{|3n?oZUPoyOvED5d|@J=nY*^M0wv%k3p#VSq!xdS2ye=etqiYcDF_5l;~0Ut&+J<H6p`rw3ivr2lNgRi(Rk_}EExyjJdw0c>YS<y{XA6?xp5{*8L*D_Q>FPEdloSxkEqfsF!J()+)n6W@t)HrR&)23snpaQAjp2JPpHPYr5B#`lPiUxZyf@`)+0?5pZWByjpe|$wl{lPUoYXJTIf&eE8sn{(TGo3CwA9>7f7=W>u;xS%!>-VmxtQS-Yj`<A(1(1Va^M+XS2fVQU>v)*LDtKbxGpe~Dt~32<cJ`9F5G_O|;9$E5DG0ka8yX?p&yqhG7=|l8=8#5cSHFf~8(k^&*0Sv!O-J{!w%E3&&LD%I+E_@U`WqJK@zdIcfhKaVA_!0jlGld^!{lM&xzmV;{A+}*<xi(ivXg(noDqJ)aY$j$tZKsH?xoqqaS}G;*c%{qoet)PM)aTyrv{*c&JQ(tN2rd%G$M*YoP4-!La`{|!1Tk?%6o~rpUjjCfn>uS2^1cS;jk&A&|-h_Ybq@?;vi{vNI^(qw-&NquIQNU;)6tb=t)nyg=4Ts5;()N^l{G)CRrzMU=WLqDB2>Kv=uA^hYCp+<+ENu>1-VB@vvl-Lk;27&Js}t!l1W%UW8Puz@Od<iJRPuLpe0gi{t53rDH}&E=6GFnVx`MfoPCi#XAN@aZjNY$-+`#t)P%!LmKkcf$`WcV5%No;g_foX!VRCu=zoZO3<%K>E33m6xq><?rPPtmgy$|y@^hB^kaL=!MG=1eHuM7;ETEO@Y>9)wa`YV4uhsGm4$MbLr606%gw=F`ie(pUm9YIu3kkiJHhYgVB|ejCTUVx#fR~sKd9j3wAYfs>xwj3y<I!YHKFRfHl`1w{BJELlM-R^q(UZlU77^M{~qlm%L!$zA(NKa!`%qmYUh$%H9rN@?jP;$O@goGqV0t2waRh{_2(3V(X)F=n?%;bRWc*Gp`*bY8!y;Gu1LDa-s4u~vTG>k!%-Q+ABO5^b|wt9f173s_q-Xlv|q%n0a^edn2~tP+i!fQia^^}#qWvNZ<_8(8gRJY4_};xL}CQe;BQ7mBsgfBQ4K#_xBB7C29iZ%`c+33JzEd%Q6mfZQk<yF;>kzI!Ma#i3=6oC(E;ej2WVg+267^7>d1n58>;y_`Z7W#vGTWS+q)z&B)rXky76P@+3f>@)_IP^@l!j+fMuAGM?r;);{yiQwhEFgKF2H{wU4h1+1QQ^?qTi|Cw|Ng-BYL8NXWE-qMJg2x23qLuvynP-2@p;3&!N50A?Esx(jO@ww8)HE+sRmnMfz}LGBM;7N=Oy3#c#{r`H~U5=u(3gKldoN00bWd}GBp#elIlYL29Egkiq}Abff58u?VKK3z)c0fHgjUsf<YXtehP-4pJq5Tc<1#9wL&zSxzOTcvA^lw&SZeUYsbF!QM3;kU>ZH;?jJOC1$z-Yq$7NwEKRKSSmy4TlH3K}+P{*kL=<ALohCKXC>Pj&-K3&yB7$0;_yy+wT&HHb1xt9G|0B-UM_O%=fopdI8Od{AVSA_jXYGWi)C~RV1-;Rg0651_o3Nl0um4rfmv#$Y1|~;1xcQUImjpDGs0w-n&>5m%{Z^CWC4V7fAux&6mn50c-#kLF@rQyS&sdvbn*d`6=Ga*QHcD(4!q?*Tk=Nv;F0#x%`3iA0LaQ#FhEUKk$t>w~~kw5vO{uTO8P_{1_SoK2q>@=KRYnI#~KCw|BY<seeHvt92BC(vgfNqIU6)<PgSighM(;(B41Sq~LM4K-LD*<r2-LNV8l4&f#m>pq5{Oz<u_lHs_vDzn`=o%07v>)kFm1sdjILQnMwLNFaD|py(ppkm(OUmq$2hSsIs@nI=Llx_hV{GeEr5E_0nWGzP*JY!tz}!VS~>?nhe%Nzspk-em>Gg;JM2bB1!ce6e`#L6jHR$1v^rLP<O))oE3@Ul_ddC#PcNRSMLeZs#qZB0t~0;qjH#(;+B9_3`~{mZFh977U7^6gnd}<R&fPsHhwkSV?@UHKcT9kU&JG+7>|=ln>xJo@N09Ly=CwW=D=lC@ssM>`21|U7h-@0tJoen(vboyeekdgdkGHw~NC0wPi&*QtLzIJUH?$9>7BV>Vq&_m>to)Z%C_T5i13vrdU-6Q<sO-qQAO180ko8*8#ev=yVwPp<c_-`8zZ(lQb-1O}O)5uE)HT|A243y|jlU)>UnF%=env=C6gzO(gu-%1;0J_CALkfV~;dykU*{<m*BXY##BCd16&)&eBc;(8;2b<3B?(A+rVpAdg^|^}E>8bB%JQktItRNG|EbKWVy2H6CPk9cilioNIUOqKM;l?n^K)urkJPkX@%u@@NYyNL&6UjrQYl{lqZEE~FqerV;(d;{^)~5nsf<d}Fas7jH6gfbEP(d~yu96+i%6L|6W*mUxUS@)7995SE>)r|ak#NPyq*kmzg`S(as%6x`@F=vFW^heBaWpFskT_GXcjK;i!BQwRy%ff<@dcA9xKt|HbrbrZtw;?KkolL29fnmB=Mmmg|HC7~yd$aY1(77@L_2pTf0&A1^G%oW{!nPEy&KutRwG3Df_;Z=JZWE_V$F{G6t3TbyNou^;;FNH%OG;?aGjs~z&vdsBk;Fr8p_61Rdw}VPJ=dpP`xx1@mUK!gR4E%9b-SvnYVgA>GDlNxt#@p#PqR<`0LwZT&(Q<24-E$^D7Kw(A5dJf!J4$UirN$8Z5i*?837~;2<Fb+qGnt*FcUy|D`ZqqY^7F;?m}reEBXlP<yYrcM5A@I2T(mFskr+hPk$;)lwJn=Ip2@E%%Si_CPXQz{<+WTnRh+s(m|^5!1L&a)1wQsnpi|kcqELqdW}p|f>VzeBlYM{JJ1>TgREr<6^KDJG<g3dPaTqAH*|i>H-+i&`YKBePzLOH2#4u@*=a)CHG}*jogutgx8Yc>r@9Tq31u~tM+K2X7AlWB9ly(!l!d^PqzxS2u><}r?9$(RmXY6EKIcvZ&w_du58gP)=qt$g+g>~&{gtHWcVikDoBl)OV*XuA!P9b0*_T)&+8c^BOe@N{JRNtlbDgaJ3e5Nou=Tmn1lwR!QO}bfvA1k^^+Q>aXY#Z|<gH|utfJwX+mw{7q=zN$wMi3Y#tLrdzQjp4eYHKxhO{iOKj1caXVQD|1sS|G7%*)#*;4iO<$&oC)<uTl>`}$5rlaTAkVhAB&sRoAm7IRyuGg2#@mQh!oGA6_5Pug7^Q$&aXffw=o$<@+3lkV-d*`aL%<xlQ5`jhMhmp`J$ov|cHVB(gHJJCI88I=oG=$W}SqQW~#b)^c`8z~DB6lbQ<9&XWsbjGA+|2rY-#7csp5tt@--er3A<sxNDhe`$;7sC?8Z5e3poO}M&YlZai2JX&K*`81ZE#PKB4a2J1uBU-^#mZxh@x~@PsoSDEA2B|P&e~LTQV4jO;k!h-9^f~l?~;M<AEvWf=wyi9p1@c^?~arL;XC~?^^@qoRR%6cOZ9wXVH=)m?Y348`0Gm(!rVEWrk)Lpfsfw9up4}s?*Q)AUpLVa4IO8dNCf*8f#+|1s<k~SYULY4qfn~nUkuLBNfrrF3iuMxnzWjeYb!@+Y)(Ypb4AkBX>CPzG=ER%C>#RGn1uok6AVR05fMg%#;F@o!uF?2xO86cmm9)eEkomNNgMn7JBL&z%8oQ+{-|~XBas+V!D2o(6tmEh0(?3akH?)K;vhUqn(nyTVZ^g<DYbUWlr*@K={&zr|HMG@>lKv2lXvb{+4++jvG_++F6`7*qa1)3B+y>%uGQHd$h4ka8TVFkbeakbyu;*w4oPzm9N3@=6%@w&;08YUmlvJrHzUmohZ*nRT$bHH1x@UJz}Y}Vr-(piHD`6x#E2J8gA3E9{Np&w7b|I|ah+AG6s0L=GcVV+YF!f+JFV)r=lY39(tv6w#dt5~9l2Q@oY37tS(X-XUYerP1I48;jwtTz8HldFgb;#?+obX59n*r?lB#7<c)|g9rhB}(=q?RN1<%MlY4@>YS{{?2#tg4QSbecau@H7irAAmr4O*xWLnW@%N9^4Zw{#9Kndj=+iQ?YzqzI%?^`v@LV2YIQFLPh&+d8eh;TL9hrE~?)idC4@c?_(7T0FEOTM#ld=u<mP@rj)Ll?(`8+HLCl7J*L79vL#uytSGFx;Rtc^Ha48jmMF2tf4fwux}>RUWdJjNT}vr=->~^Oa9g)D=0{WI*KjXLC6xS^laqst{TSFfSB@~maaB`Ie%R+>Dw;wJ3vm7GEweT$kVM-ey0b&n#Ppp!Mz-B2!~5zO>q34Dswjl`iw-WfcYy!LyiIocJr#?3i};rx@`QAM06r(r(58GpYoS8tr!W7jI5)Ps95m{NVMKI>MNLTQJ!s$iIPj;R%ZhksXB`DB4q@D;P^J_4mUwXL@i<|P+%%5oC)=`6mJz@f<K!;*`~`X*;ugnsT-MslmVMhibu{53LnNZSFu|W5j4Y+x^|bI18qmU{Ee|Kn^3LmPhTv!7jld(7<-9$D%HJ*vWn~39dpU5oqCa(GL7zF>aJJ>z@??|K*Oc<4iUQ~EF!gc+y(n#Ks)%=6l&SQVAX>kVug2|B?0S$6h_jo$lagV+#pk6H4pKxEQ5v)zt#Ls8o#Coy8@(I6gQpbk&hEkOoIvjr!+V!!w3o@{@!WrF~VyeIP2HpjA`c!fhbN84QRI<SjN`~f~TG%EMv`A0D|h@EQ^sJi6N@F_r_iRtJNG3-NFRQ1bDQFQTcz6W!43j-g;&f{^_B|8<wt^F&XjJK_RQPc(DV6b0)%s%he-5B}}uM!;4#|zWG-Z{^>g<tEOEYeRq#z-1Zd&^BhF2)DK>%*F{ocu8I6_>PbC_XP%e{G~lrlCXt==6ySi!mq;o2Vlqh1M1x_JMHhmn8lLURW@k)EfsK?t*f>x=8;9(aUud#K0_up)Rnn}FMC<6&=ve+*B}4?CjVq)N+p5#I&LDL9PEW{^VgDRtMY$#i^pSh&i#?&3ro1ww&|uTPbcxNEl+eQ<_*Qyp2LX);o#DXwH({mAwcM2&l}#ceJk~#rc<q4HBevO$Bl#XvPG`mnkMozB6?Vw4NeTJ;+Rt9yRg_{>NCwetw%Gj#;+1UGFvbjy>ZfX$2e<j%bc~>6L=GEg`+a1?;e!W=&nBt#vb@>d?w*>VjGGeGo!X%b9dvi7$!NT8MQT|Q@8<KW;St;qOdzYXg+V+`rJDMc+wC|D)RUA=GnbU&nOLh5wQy|{kE0<uFn35Hz1@0v-KMhZeG<)q5*JFf@r7GM>Qo&@5=D4JNcm=W&}g20et=5u4)8QTWJXv&7!A0hFk1z@W3d=nOmQ|^Xffnk7TIf<{ua(}zty;+2b|jf=1{(_&EoK*0Jrh`PfdD%<*%9Fk97kv=z<O>&?nK9X-*t1e{fo<)^Zw)_+jFaT%V&@c#0;Ys&IGlGD(nh?nK3F)iZam0@CR3LkDkaKuqSWDd7fX#uo6_P6i6NeHG~zL`Llz`amFDMxQ=?R?D$5VS@iZ3F5Zkr(hUsEiK6Dd?@IBRvxK-nh~oWl5aYaT2;IWw%Wqz_!1=}RP~!0y?M9A%9_ZDP?qOMqv!q688(2VEBPj-m!>8Ao6sgrgQJf=9$uUe1i#+P$VCfxpbs)pJ^PK0k_wNJ{u(tY53vE;(<`y!a(@&Fs3dOL@53xw_6u(eMr3U`|B_k*jP19B&eq-Ri%fUxUsg9+G_g+^U|bzsa!bAmOSkcZ`r>nZN*lVKR2T@@2pWQXhndP^gjd092|YU3A}+<@z77F$B18Q5|Me^aD{_hx$~gAYpO(Q>!`6h{SSj!lG_keFL%PIunti{oW5l|7DUcu#awyx2;@!EMQVWBs=Z>QUsX&uwN*W({PgDg!xI<VoPxIsotTo2he+a_w_04No{iY4M5@L|BB2Npop)yIKO^Blg6VJB~CH@Oq2ZH1?{msNQ|Du{GS?&TiCE_HX*>MHoP(3IVK}lw7EsVxqVYC;*e{vf+3y}zIszAfl<CiCTDj(%tF>)YU3kB}YA1=V>Rb;1Ul2{dHJn5kXQOcLv1x~u9DlZ2|S?=AsApW&x@kr7nWUS>elmiOc*-i)aG6`SC6muohH9<tZqm_|mPtto3$6U678VG23jL*rpD9RD1A3^YUgXEI-#n~h#Ks=L8>D@LJZp>;I{D@4Bj*lXA1J=$dPVo^hirM?(<&H;)Y8NxtBfJR#q4qNE{WXz#zJpFYz+FX*(Kk!9Sws1<HD|psQ+M+v@}y@HK!RdA4wqS`B5+N>;DZ{d%lQ=QMgYnt$rSp8g}CN%b|W2HODynAG3`(eW_79t#ffEUHf0YW*F?QQJ%5d<%3G!?cTu|$sGEh6Z`;(x&`qqxW+rivf=RsgDH^S=4pgv5qCqdvJpvlY4H!%cjW{bGlL%gXi#a=HrE|REOw(r4*Qj8f5ETydZwUuDvs-b&oFFV}0c2b~>fQluzrF!mka;6JbdnqR^{%6e`6KRO(0MiI-o+V1IP_d%h~(?2y%5CHv{Vx*c}ZZG*1B*?wC)jv_*Kb-1bqfe!}}Y;A=yLWpJa`x079#!sGh_ctP%`Bca}y4J_&u@3RqBP3V_)m7N;;oPHOJf5OUeuZVI1$hA&A%+v#qpGDw*&@RXkhA>mC?@VO@8kP85V)CP=gLJ+;F&cC}GIsGk9$RfVCrw+E^7mxc+MnBPR7`spjhG8;*9f01^B8_nv<tbCRi>U5lTH=93<tYZFtNf)v)vjiS^!i~>D!A<!-3Y&!jarn0S|i%%eedwCTfp^0j9?+X_kb0VC$=GLy(o!ositVjvoAb_CuWd6+ETnQiDVc<%Bz2Z%iP%NX2@b1w&12GP#`TCL~<J@gYlSD1WE{7;2>_+n5_T)@NloTHb0?zH8ur|8w!-OVfNpxo%_<f9kBuSdRJnUXC|hL&roMW<SbRLpnE#s@#)8#a#YZ<P`nFGlN$<=@BQxZXdaMjR)W^h!(qh*otdeu@z&4Ys=5~qhYxVuLeh?c(oA(kq@HkMXh0iiO5-4o4sn|axuy9_aKzDIAs%CA3+p-S`We9@e7WBMBCah&WFXQ3H!Rgb6FnE05pa?HTH;MU@V=-1uyM_?P>t5O7RL1Sl<pt?>HZ68r)!jv&8ZIm!q3)D#Ypx0aaDknzHL{hcE&o+Xt}N)JXM{o-EzUR=56?DChtpl=Pc5gFGy7Hl3|%hGCQ{is3PBiAVhDRc<XyOW%40(+v31LTvd8`L|NgRnw5l2qqMI!!?xYs>Ku!*;dv&DB8dhdE68-cLm<rab`d{nu4@qS>(ODi*sk)@$uwd}rGY!mBByxjt%tnCZt)<hM*+IrA$tTzoI~3JZW}6=lMH)&xjEN%>8q3vz)u^(>=#2%mwIF!1D+E5Frub{%C(+I$Z*y`JYfe#-l>WuA)}RQ6u$KkZ1)B}mP#Q(3K|N78?HQr8v>+yjlJ8!Y5fQh)H_c;A=T;YRyUl^Rks(?E~^YP=4i~7HN<YbdGhsme<jv6#bFV=dNgXSw5VEz!f!g^PNaVv2SO-&RamOI4y=A~72nfXR`z4D!H6t${CmIkQ{RPF0x;OZM126(O;&qCsp%PO8;!Sw@59DtaLV)f@DB=_6=lb3kB1H!vZjUXwJ`*M;XRT4%1EUhe~{62ai^ew(>bcKf&gJuZ^w-2(l{w(80h#OBX)tu$WA<Nw?XYa_lhY9<mjDLSsxcNKEjy|I0~7Q|0s3>6+p`66hvACrH<jGb&WQu665%<yL4;(@;zN*bL$?$E`PGyz#~eI(@$?^B1OO!$?O@@{X!$GQSMl|g~$gCde*BxstrW!$-4SVz<X|(;6+a$p0=_-N|E@hbQ1_W0#KC;TP?(*rA5Y?>KutIoogqPewkOgrqZM^{K<{lH>_PgRyM9i2QS%8#_}338z;ZTFk<nu(=HRDVRv-6ENZu<$8E!&!A_UpvE0gj@?1&5<`FL)+j6{e7)-P}n78%NC5T^#hQR0_AZg&MD3N3|zU`6uV8G9^>0_1niGr-ZO^!e4WqxeQs|RI-b&%K0dUmkk`Z{vk<1f<0t%strl;s`ct%EL@!?O+#Wnpp?T1`iK8+_PuYrxcyZrki~l97AELfi#aC|a=C1kDr-*J%(>sMj@I{&HpJ&HL$R4Z9w&T6w2H>Da04B@74YI1sTf0zQ1&`7a&!Z<AqS0nHN+>f#f;`gGdzuPC9BfNa3}g1wI4?+x9+@&sg|HwP0SLVo_9i=UaFu4P98`L8{cZHvmQ&p-HTeQ~pR1)2(3?E1>o(FtFY1pxbLq?5jMv{Oq9W+WbxHNgE-H>DkMeTM&hvec97%Xo>uq6C{>EoVdNI}Ny4*t!;r2$EHgSTcm}i6c%n*HJ3hue3eD^74e7>vt0(`)UzOsDEKcf_<Dfu3sda?KjbBSP=m!z7|jflMw=pzZh3NLh5t=WeC|fq{wJNG)3kDSL!0YaRGY5Px3^w3>?yv3$s|PRMs;UksV2j7@zWy)nAZ8(&H?3G^C|bbJ^E_j`6i|E$Ul{^qjgG1D$dQ>B$eynpC9x4Lb+8gFv%OPV9Zqz-(eK`WOlv%L^<RSzRi6ruwDRiFn(=YfCmZhI!Rhm?@WxIwD-ouc7C53WqZLB#3Aah!I{v0Y`Y#&meSi!~pc0rZE@=+JPrc6XFOI=ZjGb4(e8*jEK@n#HHDrkFLGa6Sg;Jn46IBXY(CB*T*U{lHn(TKE`@oQbqrpeW@`!Z*RuxMDZJS2vCk%G=lvrP55g^^CSj0J!+Pw5cplF(E}0X;ARj}B@(e`yOp@hy^_GK_uXC>BcF{L-Tulia^y)3=*)78OT1{Bxo>W84KwTR`pY!Gp{d~yz8-NH23a(>SYzMiv4(QVf|9<PX2EI4|A(`~R$DuaGhh#D1-k&yx;-X0IL}1$3|G)dzq_vT99!#z^Rx9gmLQ*FdTfd7<}B2MssEK-g2>?A1r2~^_`;s7W7kYW{`3eQ+eS@Cj$1ekw`o#qNDxsI*?|(Yx7&oGrV;H1hj9KrIiP7bbH?Y4AK!IdXiRuU)FklTkpNZtq`TwSyu`*TTtyrx>=fjM9)nZY=jN`1`$yr%l#jgFkY%~Qc5Xp(xWP;lq)LgAdE%57HqUrxfWQ?raOzWSs;L%I0JaPVG)6H-k;nN)g{YNWp*olF1hToN_?%&9j)W#OB;IHa6t@3i`V9lUh}Va%-S|dCjzP~>%I!QT<c9KDcwzqzzUN`=XB8-`k-7T7O9|hqUTa(t+e**^+WqmalI$L3<h0_1gM~I)XLI7q7!mm;%D|G5BbXU#Q%I`VYw+ZU-L^U89vA0z@cti(+de85lyJfLe6*|}d2Q^u7zTt$9ccn*+&`hmFCO-(H@%PEkY2H`5LDD@ah3**REPmV`5>gzz)RzuWD7}YheOaZQ(&UjjOqMOtjsrL>m_L~xxHjnm{gT82-;m5zXX`<lZb>p<X(n62tkl>Ws1vZvKd1qyi#|i?#RWLoQyz{Iv$H^FNo`8+DrA8B`y)w+7~pV+yZtJ1J7ue*aGXu6`LrFiBJtT<%SJ<I-~a;p&DJ)r!c^?K*s4cIy8v(@}5dT;$^i--1YaEJ_}G0u|~rzY($sV#f}Bb*A>MD)7}LHrAVFD#TC#)5A!OqxUEetXfBtt`W-voV?NrS!b_8woTKkhOtm<suo%d~ohVNe$ZTOXCUVA(0|lrTXuffkVO`hbLcc@1eaB_dJW<wZgpKJcgJC<gp=@@9fk`nc#IEucuk6vy>-mTh&2Kp&#zHg_5B|5yBVT?!6yMD9(k;N$aO@4|U@oAk*q>{MX)(e|?9FIh(i+M<nU^w-)yyDP_D!A-L0i85Tq36SI=UNi>-+7JK=BVumkz9XJUFG?H9Zxp7=ds`KOmlfpL7v_uapqd9zi^<xouvhb&WKrW$iNmo`NNeKz}~BCZDu%sYizO;00c1XE^gW{I;!PkI0kbrOE6b1IhL=Ku7&6pS<O%7$w2*ENwL0pxce*?~`Hi8*NFCO^YlnLT(5jrcC$(V((q%6eD;T_!(skYOYGSj#GKG<Yuc>AfezH3O3AS3;^J%2RT4WC%dF34MA1}O=vxqJyzUZFR*v&s~iA}*92-o3Aj~WA2Fr4Q@mHFzF8;{S?*{th*3drDdY_%TFeRId<9FMY1;Zn>`9rA;V&;A!Sh11fsX?xtUv%yJ%@`Ca7UJ!g$_s}kV(%U@|2kL2aaZhuf$kJiUK64+a6tj_B;CIfT;m&N-#<;x@C(2%SI}iO|xn`C*c1~lWzx2J>#!00B{plohib>w!uTRZBw>DLK8bdn%x1}8<&m-M(N#=?&0E~H({+QT1$Wr&6jOw=tGG<DA#3Y92x<L)16{^L{65(p0zk}+wPj=(VD*xrNISR^Bif^+*o8&v^XNvyVDclIo>w+(W*yZsDIA0a*0L7n?UPay(_?ARohwzvT%o4e@sE<8?eFH+9A@w9W;Y)SRM};jx|q4ffTEwpjysb`ODc=GZX|9lx1_jc6QszU1INn)W!S!e`R*X=4`(ZF&`DGsqw``;QL5hm_IDP11%mo@~+i5+!rjOXz*lTpf}?G*u3m6X>@`SL91hnF!QS9wp8(1c4LYH&e`t>dOsZdg>IQ`5#rG=g2o7gN*!A$^fg92<*XFKmO88!Q6zvxunDIGXERf*{8<n+^zSuH&oYr)PlYVHmB$~3ND8b!H6vo%GO@tTy0cK`PKl{JkbV%*--9cKmiVA5QX`j2O~+Xcd-lH`XCRpl>W^<IQ84r_>#RtbQaW<*)i4R2bcB2nAi00q2f%HUIkTU|y{B(ct|BbOJDmSU#x?3VFp<+KcQ2cGzVa`{s?Re`fW-3KWHEzo;72mW(kgrj%2*5rQt_^z2LxA8Nu(6s<?|Gt5Px#1{{k?l_N;{kTE~=5Mt0-rhT?ACtWj=(nr3EcL)0M@GMgCFhgqLmq)d$+YhOzlb)|0ictXuYWThr81{_l(%;+yG@<p@Q3Mv2;6g;-5;_C)y+s-`*p6JA<EgIf?=xOwrO5}XG`%oUJO&SK&Cw)88p(2O^QXnQ9a@5b^&rXpUr{Le4zq#7iuoHlshmyc;Z}&(JEDP`#ZnpysW}^=n`n}IIu_xwyJ|=+bInRhcyYBWi*kEWjIi2ewf9TUq8*Ri7Go9jR%htNlX7j59?6vV3|7LpqeYA<C?u`85q7Oq(kL5dYB7>1Q3V?G3VpHDO_XmtUYOh6btz3e*NxB5gsW)r{CVMbvN#ID>tm!}bU*@#Gi)H#&olH%&$eI*T#^Sr^pT2?0_}fLy27z&gJ(x*4+L>IfwK>$k@s0cFM>>w~(;5DS4?vy_0k0_VI5=BwP#*}vIyt%!YyIN#a>36^!68ksJjEzGN<sITmsVpKBBvQdLR}KyF-lFV{}(k0R|8<u)1nl_ZSd(Q$_lQeNzk?f`6}i8KSrudezV(t;3Hl0xsJeRIZm_+^Xa0xa~$f@-s7rs9jAY4l?p-Kk8?&PCJnk7)l3HnAWgkR7xA5WUB2L8&5Bw3_=3I$_#smF9Mff&{Kx^^4@q&d&U6lfXVZ)M1Xgp_q1JhUyxW}kJrMn?Og;}<$Yx_dw*JiVkqh1q6N+K3n(nfH$%g{9^44{VC+Ze$hX2q#a4>`opnX~pPsyW-S-zD$7S_MmbZyc6XH5(Xi<Tk_R{|1JyZWV|=hE*<2D)*a_KD!;gvnN=gn2EnVW^4RGWn#EL~oXa`NBfj;o(T0g2WOlHQ%dC_h|WXz@EmD+P2`poq1?SjT-1cTfJYNt60jkmgu>{sTO4`deW>AQ_g{a!3$gc3wb+R*bW!?%e=Bzo6O0Yq4B!jb|Rq^CG!%=sk%aCcJbF<q$xTRNM2%ZtdJa#;Kz`;Q-QJ*W_CAmi+U*uxuW=03)AogKjO}QGOW|BXV2soEcrQ@3k_>lgMm??6xJckBh}~sDqCFPn9WfEPJeb|sgR+-JQ<PBzwFFq`qnM&F)Iff^nEZ<>p0|UXlnIsEawzIllFDHV?RMkhD2H0JmZf56$64lUt7IJwl16Oh^gzO=2#HLFc_PVe{<T3qisRi^p1=7OF@Ck7;cHEVX&*Q$#nT^T8La4Wfejxx3zq|3~oltt8yO2U_z6GtikBn<ADK%NtaVBV+B_!Bqu6%LZ3Eyu-PY>*kV1A+3RYTj4ZGM9iPJ^hIrV?7$o^`Zz8F?f5nSYrM%4x2g+3uYAG87iS^>|)EB*u6AB@lp<)l82P>$u*|Pl^&W-gPF(XjP(2(F@Qjoh^Cf0mH<q+k)A3MMaDNXXZk;vDeL5COL0%$0BdS+o@QnfyVAL^Dpl-<Q`)<_7Xg=u$*3~&o9J+C%v3T~~Z12dET|1E3VtG3mpE#yR?EBQc=DGJJyGhhLi5LzO!p(Qkj4RD-d8oguHN48^%ukzfdet1D0YzF{l3vsz+)1R?UUyv}f7P;l`hOe^|j2J45igXJAh{d(-Q$%o#v_tUZrx>sBFZ8d2WaYW~`rohI=7XUl_CTjh@!fWo@btc)DDqj}<6=@JfRRGHgEibJ|8N$$k>d*;+o33rS|&k{a>g7V5;&SA7J{1(3SO%}4FE!24xg$l4**zO@SVI#JaKs+s1)nRZ<+<AAK36Vd{ZCWtqvg-88?2kMHqcCxg8x9KufPVGD#IU{ilA(bmuP6pb{AFp@8oP4+vC<nydzg#p$DvYS6Z0EKeJ*Tr`*<1zCS`&4}XQHEA!wgr}lx?*I%U2OI(&dO_#LVGuU^rXZqR7?$P9Aba7U8~~U<rHbMyd|6m)fdAE!2Wvm{4fmr$NFEfjZdg5Zi0Bq;f?mkC{Z?Zg98N=k;9GGGl93(o0Bmq)Rvo}OS6oZsW?8@uU2)}54$?G*tgvEFSI8mD#1}ON5;(xw{TczV&j{X&`uiE;92%ewIiKOEyw!T-7{lr(m-`@?fIe0p$QoLu_sdZQ2e_7Mev*~<fCm=5g-hc>U_h<dza@muQd?>hqWF<I4{d`)abwhlC3Pn;46Kg%9c~$Rf+NBv9?8h>@$7{_;C8D1CQT!X^ui=@e84@L#DI!m%qfLZdUP5r<N%gpi`Q%H?(g6KE+rJR^_m1#391<c9!4c#hoKYdp`!<v_74i|$0}AeF9TkVd~)lWd4D)ckQ|^SL(wxR3w4bHGN4?YL?ryy<NR`wMu2Qlul=KvNYA5H=*3eedY-A&+MYwI^;O+wuWEf>7>|&r^KiSusU+`NU2{3WV$(p@XAW9A%BMM@uII~6A%5j8IgmiX(bqyi!jb{B1C2l<O_~e|I4l>4<-J$#JM($O%sg{Gj*hdEV)OSEUZF?ok{~<(<w27t2ckp>i8D%{J!%8h7<ntKkq$*r{F8=fBU>s{A0yso1lQD3CUdS7+~oRZo0(g8v?ca+$%ug*r9AiaUk{ldHAh`V@QaZw@_j5Wfznh;I{%`0itEb^H*c?0G?^)Xwf~xLhidsH3E2!N8@neTEaS_W=ow9oP-jZtv00>ftLyt%59>_;q__Wyb-5miQ)BV#F_{+|KXd3PMyGX-6pt3agm(Wf`>y*(HC*WM>O&nZRbZ*9_$Uj1aZuDlXoq8eg_4?#AnklLV6)~9neS-0@iu%YjJ!tfG~wEN#>_nrWgM+7p<$dEm}BttU64X7<}%O=M=!E?bUC^fQ<OBv=S?FU1$)^ZmidTda+U}V!S*;2UH+wZB|z0vXOFpsN6I`t6=rU;oyyQU=7P0!sfIj~Udf5~=cyw70)Bd4Yh6O$z(7+%X4+6OzMoAOq6@R)QIu-C5LN*ZYrprY|H*F4kgY=0NM@P~MOjQm0WtQI)R+W|B;f|RmuM?!zm-J@fCYzvTc1t~MnBb4s>Sf<f>X_CQshyxr1<M7JXJAsM_D}uBf1rb5*q$T50u|0Gq}u7lnRan{Qyem*KpsR+`U+ka0!j565(o1e1Vi%1FU6?8J7j9M6yr3qVTXgUT1cK9c9*YEaY^g4}zn2pwL{bGA*D-tEZzj`U4)S6@EH@N6+ecQR#uos>MD8nT)wDdO{xv>v<7`pcMVb1|13mIdqARM0{J2#RO~TH4oY+^Hc&VRb^j$|5?(=-D2c`IB7XGru~H0K&vI++^sKo;5E<8MCG%~owU}^so_)@i=g*79l|Wqs>*Z>>6w$0RD>PU(KfE%t*4~0SHL#JDjOpWvr<!d*<&*{90qaC%=<oOA=CDuQ_0}~W_%x;#IqUg$Gc_dh!BbrXC8$y0Q``?!j*GluG_FF$?m0dwryMsL)uR^a+LyatQ5*l<X}BKDVdw<Gj&sDaL6NCfDf@kHsy$b><0R!%+B44kGa*C32zIFtmw2XS*hK2utg4IT4n$7i?{ZCy3+SLEdY#1s`2F<Au8Zxyaz}0%ZYYhOSSlpTf46o4f+tVXL9IY9-;yQiJSMRS}Zg^&nKA1p#w}2!5T?Guy=x#DOC*Wdt~F(eez9c(FC9m@-}y%c;cHmJN;C>;jMjH#q!CWv@)>Jtd0cjjHDn`NC<LB7NRT2!CQ$cLp0Lgj?3u^FA~o6m)OHhQZAwjXSri_c71|;-rKs##Q1=}likE_Hdjb$BMLtTmrHIWo%BQU$XY6O_vnF<k^u;(2+3$Bkm4|14zl&@N|u69I||dfi^K3E?d3{B3&Rq}*z7lZzZKC>zT)q-ok7bt_<hkKNpfG-CKRCgH2VSHjP_FB6Li41y3*o7X&wjuO`;DblO_D<17hY^&~tykp;64I5lBNOz8rRh<%KZ(ypVQmirJSrh8E&@;3f`2zh6k*q?QMYx@-+|gV5e19$WZXip;DySalGr30m7b#RCu`jb()!*-2|RHJa5;-cT|dm&KyeW5#e(<dFm_@)z#cbTH6lutG=V_Y?D}zgf>N>FHWf6Xs3`_Km)+=&kNPBWR1}u+wEaQMr_dTQ~pwf09(40KQB+?ZNmMrI%MVG>p4_gkw$minWDd&K+lcsVkq;t_U7PQrd46SLd8%X6VTR^2$ta(bAQS6rcxks%8=P_PL_~jyDSp?1`hOM4KXFP?oK0jGRYSeT*vF-{h4MVPj1e;fBze8+))iJoAJKGZjp8s^V70e7(~TX5pzM|LaSroBqOn`;<9mp|x~mREfP0&>tuFtw<6<ko-R+A)U^YG2V<rfIup$VK{lI<(tU+Y0k~toF9V5nken*2a!Wr|010W8jXs_h`E%q0;f`ux33ZelZmlnF8u63QEfsk#=S(0%}hc@Fgh<=0z?k#z2Z4^4#e|ko9uE3k1UR{O>bz-$zdimPetj1fI?&*%hVa0Z9lN2r9u#)SVOV4Q=HHw^=;DeFB(bVkj+B<S>%M8Y^Kl)&CI3;QQh|x8~Tr?{!vv5Xq^7e&jM#PDHLpto3Vi?S^D>u;f~K7`>Z1xu6TL(3iSU^_P6<NVZs|sZyf$0g33<fM9>(cZHP?li2FGg0RLa~$pULP3u#1P9XLO1+ik}jB(YEjSgd69FD0Nwk?!|kk@S-YXsl2$b$wOYPZmP&o*)t6yXjRI$Pifwb$<90=&x5&oYX8OGYUbL1n0wqERG=@7%{ZKIr(6%p8zuL{-P!DrPkwE!7HJ06n}e7&l@`ZhmlK&1;cCXe)8h|@sW&`;*&DT^niTw5BF1FN_m1K{|e}vk4qk-o<4RK_Z<e6yCh%#A(02WGC<9<o^5*MA;0JIIoEf2Zf|XG0rCpJCqCO|%2uA`VbAG$Edx3zkLmWyoNZYPf~28dCzJlClQY7%Eq>meDV!1(l8Va0=YB3;$=mFIkan|{n_hDXk>E!~s%p4rjdnTXZZ}XSNbLg?0E<+SfDBSUcAK~!4-r0EL%{iLy`cAoD5c(@F!@bs9SOZq*?hh9$PJA(!7MSj0dYp_-`qnqc_fN4@G5@LlZ(KC>@}naA6-8Sr9;ay+EP51=xn@_RmOFx8Qw`t4!frwX#aym$1nRMYMw=2ED^AI%$gDE`krzubmYV%^Vx1Oja2{=B6^F5QmELq2>9J#@5)DJohx0NOcH_kbW3w?X2pCZI#ue@05V`^!u2Ym*Mzj`x*+6=j@e66SjyJG=Zn$)GcvX>t2*1B2odhwgF`RKDe?B{pPOB#^gn*MK%<NX0ffLzX+Krsi`uq>0HkM7oI5UWQp+Kq1I!mZ(GeP6H~ZP`ZGdx_^zQrvAjNIbH<jgc9y}ITb+kh!CD^?I^~BhCr2e{5iIkeQ1;F2f%gL$wkH`NywEv&;8vIvYUICYNql9;+2`rd@xzfZ~q1xLVH^j*?A~zJ_Yi(E>@(4^@3@c`GzL<GC5jFLf8GK{Q8J1)~IJxCq0@)Y^Fv)7ZHJh>v4ZteKz*H!=fBykdly04_EuAelT*;Mod&}GaB$p(6i$w*l2v{(N<K~fW_;KQz55N^I_eTPC2$8APjsRf543Qzh=zRA+Y>1?m4jTxc;J7<;`PsiBW~a2nVj*pN6hi5+5zF=5rgtLXd0dVG7Z{U17_r=>JP<4ig@L=x2i49Ltn`T@L`?#-p!uWfjL4QpPei_1fk|zom>7kp*X(+sVj}oAl5&@xM9A<yD=0)(>D1v-g)<#NOd05r9OqoZ;Slf#n#@>1T+5C+U}qT2BuuK0KY-poUi2O}sVz38IW&?Hbv`fs0wf@0Ifg+ojwYr|46K%sTGn$&0Fmwpj3E_r=~V*J1o7qo_YMPQDc-ZtUA|pXO5|Kg6OQx}>s$rNbU6}fi+z7c2$^~b%0NO~WuQmo#LdMC7L4V{f(C5TryOc32n4X!AQze1!GP4_fZ0<Wnfk7pHZ~<kjWjs?g1KEDc!1+|3(tmreEaK8C)iBBKu>ja_2e&Ac|gu&Vau2CbH&9GC_4A$ty7VK@tspD&uQmG++!YfJ>hKJ1v70R;y=ZM>L=m=L#Z8=#o^Nt31WVVhj)Nn22fJ*jZQV;DEIod=H4_Ln@kgI7URV}5kBVl-RU&y<Hp9c{kJjorRV%`aoi3<0haedwj)J~?Y63de;aWkZ7tOpD)0n^EBtp-CC)5R>E+ijdcof(UAAQdnR0-dsB|@h3&Gcg&)lNZZXn5EBv?pi%P=ttO7%Uqwzl;iW?Dj?#6V2~=R|{6Xj+`R>ckz<=s1c{sn{quV)A1@!@OJWwn`^RsyDL_6ENHOU5Z!jrvA|R%4kbTQK@=x%kQNJ0^3H1dV&w)+;+$OBvLTBUkAh1a1hcCHLnK5Rrx87EI)0Bi8_Ghx4-^-I60;n(_r9g50`!TMCr5H3ETWjoB`jkitFDkg9T|N%F1tHq^?@Ss|u{q^^Tps6tS<pZrJRs9R90wu+eg9G5sOyp728TGo$HuNM;IH3ZhyZ%5^Yb@mUnx9wYzpznWbTZe}#2q{ucHW>i^>y~K1gu%J+O6za1$(+R8gM|vy|J2fL$x}i`di28`zeqV;#ICb|uOiVnlsQwV)d$UB<qI>-nXTrO7f>lk*)lr=}T5(r;*K|}$?Q2mG5l>@M@#3x-T4R#%O6O!>YyC@hk}38)x`}X4124qhF*E#n4asAQ-mo&n?zE97Eh^-i3@g83@D++1wgXOBaREbW=IKwn4v)pMx@y`Wisd5_cQ9S_*{x;pt}Z>g_Jz1=Ul6I=i4KQXyOlLW?xffGbWllZAfGDX*qjO`SP)oG!v;KX;dgY2tZB&`YSoD(^np*{nGF@Mqg%^KUdh%xwi1*LcMR`M28c#M>B(ib4ZvYT=cWUkbeDhEGl!-okO6U^>~ZV|90%?=zjiJ~3*G~g4g=Sqkc^1VxaSogmT~mCJ2%XpFPO`*j2=*h!W0m1K9)?k0Asi-MyAhbc&+4`g|RC{Juy0T9=vPU763$^z@ue?zD*iLlpgt?Nz#AFUpQftDZFV9Jom@teHHYqDpwz@e89Und~%Esl-&Ekf*r&mQ?Z-V`aAN(d#PIzIFcl4dl<mvS6iG1i)Rw`+Ir!Ttx}2jc+FiRx&q)_F)&2W58WgMKqSyrE3rq4YPq)oR>#<hq)0PY#lV;d$i~7;?}gD!GYX31qY7pyez~XE#pfX<W`Z_HYw_)No^RZ{o-;Mk>VKQeo@^#1mm^ifK_>#?v})RGwn|v_vFa-(b+tL7A#P2c5F)wh-OM!DKZ}AAOEk<wP%g~Jt(Cy1t&gg&PdlVSKktOewKYy5UR8jVVnJv%xbGEwlrwVqkzdZpf>B56^uAZ%@S00lKX9SpXB!1nv>YbuGr<6$D3(rL&e%-Bq~^F~QzM?b4Yuha9y>EQqjz&P@I-dMZ8cX%W$V~VQ`!*i+S92&Q3rBjpuX}svRuZphsIV~{o4@4&d4JHN?x=TE2!~Qg`H;>>}XKwYXboEA`UzlYBF{z5FW^$QUDP&3C7P?i;Ecr+_B-C8-;3{Pw|Xx5@}2ssOr}qd0;T;cgp;)wFMhfR~Bjtly?vPL3DMDYNw}3T)`_S;0VZLm4G8S<IGjCF!CT#QUX8bFU}fcRCIl{k$DoRi%Y*_{tW*Y1%tsy6pLgdwGgs~H%lhDeHZuqY;C-L=pN2ye!yqP;kuApL5g@H$~x5CyHzj^)2&j2;@Ez35)fHAhOnDy<EqJ<uR_t@yGn;JxMbZq)nJYmbaCK`+XyI4$VI?wg%>vg%d^a^l?pN<@xlcv9<6{B;^WBW51Lew9&6j}P(GE$xs({H2kR*E6JZS$MFgQzW}m3~Q`ud*gtj0K^OJfeJ8x*B!S`I3KVzz;)Y!X+Xip_56yw}qy||nQdQ2}<_9RM;!odPg<=bQ6e3e`EAn7QyxxN{OTKPo!OJ&`c&MAvHTwCaI?zj%87!0_JPHxlz=1$|h<h$vD&3vVjRnn(f#kypgrHl8iK)3<R*|$6CuSE={ZORFCGg7p#GC>-6?u>DgnGPbx@oSN3cNi^nfc*F+lp@+|i<mFV9D9d$_V~bT$Ve^xKC$?Dgt*KwN||4XKP~vtm*$&Wu2~UMqt!-*qCsNVANuw61+^zD!8^F_sf5wfL_;}b9#NNj^)35_e#w=;7WDILmvN{&jd}ad7la0dY6_X-n{(k7j%08kdfrgf8CTjTJYXFy9}{Xi6zP(|fFrUFQj5wm3N_8GOU&*Y%$`HDhU@D*%x@uw9=s~TwlFme!PruLG=+4t-x0|rLY$LGH$)XuA!(qg%)63?v9{Xar96)PodW=ksx9Lygz6Y&oj2nK^A3=~6=Pe@LuwkD<f$V(BZ#IuB~WLB%v5M7@k$24fKb%BmV_NOzs+P|#$zMOF4F}1?zuO&eX(ENOU+|g*kQQwB=aIute9N)r#Bg}kRI6qp{J^~>KE52-~m^BuL*9u3NsNmr!}ys%|RXTeX#0c+WCPItxYiZ#_*}mX<m2SxLAY55H+u1vo8kskYiPO2@RwU6beHS`K=M1Wo#Em`~?%`ai<|l$M0T1SfLJGk@sii2C2dKVf{9;rUc&#8qJ=%saEMg<)&+3EE}-oe(Jt!j~x~x1Q16GN}_@&LF4RaRDON@5`!NSdCH2*ByNHkWyPZDS30uwO*BF(65j{M^7@!nW!Ofw0MQKpq2Qat2p3Y1o^O}xjcbv4ONYfRaWrI!7p(YU7&O83S*@_QIqdo14se=CAvb$|&g_NoXN|T$SfZ-v$PN?{<xf4mK?e_J&W^WE_eUlRps3F7jyBHRk&blr(Zq{N3_#+4OrlBak4-d;oR*iXUBn!oQ`va7qu`f#qYoR#d&)K<^)s@;hng?yWVdmi7MGK+>Yo^yybi@%mYQ7SM+0RX)Lty`^%o^Cy(yTheuIsqeg-nvk6aP#M}QjGoE-`v$>wHbfpCQZlU}J_@oIA8+Ap=x=hQ)N@)A)x1BKKj786oDq5$#16*1E$(~<9fhM>({e?wH46B@Po@#^q98YK{%^4E`!L|+SFN$zAKRz!c%NrU}%jd%LuA(BS4|6o^bR?OJd+C>;WKi>f9y*6J9Mu#$o-Vg$PPt2M;f6V5Iv-`&nauQcox_};ymHnr8e9RQFNq()NHM$4#5teH{@>QFVnWJ@-boB8+3@{CXCLOkpZ$Jp&(%u~(9I{ha><wF}ZEDD+oP88bnKAt-v{c&!?Yq#wmOspnYCWl)BcGP1R6NVB3GW7b-y*z`A;=>|hCRS~O|fbu)gVE_h%m;_PR#w?Xpti;ggpah2yWYh5pA|85|&s2L!k(LLR{qK5Qr;a+<<yz>sSzNe#CW0=jwneV+Vz_!Az6QhkI+Do27l-B@iDSH$<e<h@{n#nqvj#F7}GM+E4@EqF5R5U?0o625FAAX9%hTox!meo<!1FA0^oKpTK+S&I>st9qif;Lei-b*4lU|{2oZ9OKmY^X(un~SV_8%nncQG83>gat|ig274$ip0PL=C(X0p;;Z@)`!nt<wKNCHHx=a<ppS4rRLr<8YS8=cvivAVD+OKcCr62MAD}`#|v}fy1LKxEWKa4`j?-Lnui_#$cn|JzMY%1N67Ps|CW7m<cM?r2$2c5?P1<ih&G$HCU4vkw7(&2<vovvx5y>ojOSln~_RAsa19zSJ@&Oj27ekPPuiC!i6oSG^tW}O=X>ZmteJT)N(S%+CQf1{q;Ss%r%*5o!mG^QL*z}B$&FZ{KdH{D97E`d|LEn8`YSGNTLO}t<$QWCWLAlquM0kO|p-tngY8}_lDS241c=RFlijhOdDd44iQP46RQ)bk9h)hmd6Y*0D^n*)!GoX0Wws_l4CQAR-T!5)wpJC@tOSYr)@4p$B(avf+sogZg4<#|;L!TG=b=lPmW;VslHUAGeN5!fwGY3|-6$k&<}tzAkH2I6wiV?J?^{~E^1RxQ0zX<a<Sa9_)Dw$E#(^JEYezmm#D0>||HhA)@kJ$O*|dMkqPNXJ<&=hq<)=8yK4{muYY!Du{1jBkumh|C;PHSpqfCcG()hUEvN=BjKtn+ZvJ)`90c+VSc>F&G1mTscC46dJH<+T(D_<aiy26eGDMaqP6ncA^#9N?fn54k-=38eO6mvLo^Vj_b9_B$J|{{8K%%=;o`x&fS9HEHu<lyU@xr7xE?QK&+e&&CvfoBe>Mc)>&XD0Rj(hpiZaVh9+_cRx`cKc`(M~x|OGCQ}1F=5AVS_g^5ox!dE5<^}a_a^$6|bZ<f0uY(6gmt`3JV>WnN%tiTv8h)<*FI>}#Ha;K$~L?y_)1<GQOZ3DoD7f8K!#7JndR#-Vy4ii5Sc_x?}(<P@bv5^o7<xLS|8bb`=hY(>G-8n9LcL&~3S6GPhRsQnVbiKmxjXTx)(j{AK9#49R0|}a)>a}|vQqS@&S*umsJ9rfMt_VyN`X)aMr46Ws<*it7Z+JK|eO`!f<}}^7&L9Ds?{e>ITvyf9a~eiHHirgLYn6Wk<s3VBD)d8f=+-IX^M${M*p|d|A1%?yS;IMDh)jn+w}55~xMyWnC}1IbvZo+*R=Ol4oMcBkd)Qv(wt9!q4fJi$$4NIU>I7l6^E@hfkb;~A`qm8yqbc(NuK#!C-#@buT4A*q0|{^BTL;KpSGq}sUNkPyW`m}Vot-l_(<LY}3jcThdZu5X>rGZ2KRq$D`#_=*;7(hy!q>-SI{b*OYC!3w;*DGoc~wB^nl_I;hVN2O+1<uF!Om0BLpQ4RUYO(4marn#f;ha}L!a+;jNbGp{G}h?21Y5q5r()fZTwaNXDMFPhK<Ayoj8niH71Eh?cD*?pgSB+1@YBesL0_bPa6NQo`2=q>;WSo7*G7uqVo{LjUS>esDk)TdjsFheUy$Ra^!lj0yM+D`n#p2Q9YeSY9N9cucL`mS&49M1f{@%J?z08;VC>L8iDhMKU7!r7HoMiHADi)(K|vvSNr)ho0Yf?B{RA1fQW$ebWhU}o!dM=D7T^m)xfJ7n<p^YJ{!cICmU_W^<J#G#*#foZcC11c#o||T&dgl4+<wWxS|h407PLT55Ns?3p`ESl+9F+gkD$Ap7GwhLV&lPK{_IS2^&zp>>ssxl<l2=rX{QOG$sYs@Dn0%9PCx<Z4Jvnb6q9Yxx5TAgO1#@Iz()1%E8GEC#|ToAk(~4>j>;?l;!I^E*|m5qdo%^93C*e0V*0gaJpkS_Y@oR6Gf3s(eC#tl4ydp7}~GDHZH_qln^7H$bw#%>;aAh9zZT#ZT|WAT-p|gs*?Lj-$HgSM@)8BUL96wuhf?Z6v~YH89tOdJLe)poWukuU?9G*V@cn{Zg0B|eD{CTQRhVe((vN@W0LL?yn|a;O_YQXHUaHcoF3OMc)K=@`r(~Boe;NEM(qLQKp|yi%^7ENvVy!ORvx(B&;bc`2E=Je4mxjvh&U~5?1&<JWj)Syvf*u}&tC11(_?!CbodSl&*fSuRwZ%B5Io#OKxejt9{Wx!L6AVHlE)D=BxgmdxdAG1eDnrC@VB6?<Je#CSqW`Tlb<%FCS@)+P=&3WAu^a#kXG3e%|BwB-B{zqooN{QrV_aI@c03Zw3)I4JiYC|Bz2tg0pbtK1Qrlxd-|Vq<z~%wm=lhQ2rrMfsK&AEt>KKsXcbROYfc?E7tb)h5Me1v-8fBbF47TYo%SGF!5sjXY1O&}4*NTpl>up$ep!!>rWNY(VW&uNchxrJ?a^))HF>TYHQ(d<%n<#Eh$#&e&b70_$vUrI$-0L^e5578>n<!DhhW`oGAoVf4jaqstg;eU2_Fc+Ygp}cDZ?=02_K`jfw7QSo|ZVkG6gIg0Y!()^wfo&Y98h8Ml-{}nf%@;51OC+nmPgSOb)T=dgiggR7-Q1_!M!+eqBmusbvbJG$lfR>+Cpoc6g-7x{PA)(XsVROCG3S!|({HOCP&Tw&}$^HH^vsVNbJ6#malmktE5bPrTKhj&fS0VMwEQ%+vTW5sD!hLG*Oo?#lg1B8MPneFhDfDIBpY&7_orSz}yO6xUA1;ZIq_PLqR6lQ>??vVQ9_t-l-ntMro9j=!YgO~$&|s*4@kK|C%l<h|rDTQhC88qn4PGK^0J&aDK>vt_#=C9g0n6;$m&ZyBKky1ZPIoCh?!tzC-i0REuQYRKJe_Z9ohaSM@cVC#U9RaKQ}Wu10&1SXyACjVdw)K6awlwUYh78dX<!z_mb5olL!MxAI>5Rxuk%$hDfKn5U8hrk1$n>lquEXjbg17`#3v<DgvnLTfG=)TsaBL`KN;=QG^rT9l?S)n7pnC|y@fIptw-7d!RWZoSJEZ!EvI8T7Av&96En65Wg_&N*f)RMH3VZRJILAeiZ2uaO`Bj~a>KHeZE3F3AG7?p=@MJ>1=s&=Z%>aZE)qmQU7i-2Y((O(G?Cd2WZdV+3Z!B@|oqadO^4{EH;G~HvEV9!9(wzZfUFC!}@Ryup>h>Wg8=@KfhtFI6R9Bzf@esCJwu#Ed-%{8Ew4N;H>^(IGQwFII<=_iL8C7U>nuaVpltEjRW_$xmqG@MiX?+mCl(tfEKrWrFy;#IWPkcIK+_eqi+l~nD7BC0(Jr5Ng^DY%d~x*?M2xxmg>1=q9iMHAbwQVNB6$3u^!;7YuFxi81259zmK?pI`yXAq>+{YFF2?e*+{1KzU7(k-W92kVaxvBH2j;#s1WHi=Z@A3P~6i%>QGqRq2Y>2BXnxH1_kJZE=d?e=!3$(JlY?*<?3-S(-hjp`3|ih({Al*B1C%iRMZx&=x3%MussoR4z#i`2?V+WI%q0@z$#K0fg=y*)DifU0)_uixNSbqJsP(h`Q=tTA|_%{WCu;|z8)Rs$5^(BvFJ$<YG~m`{3v;LW(wJt7zl_vp-a6vZH;Vw5c4&}1sq;2W{#heyPgWNqby6axD51+>W4L<czn!GQ6Aen0{#Mjv+221H~Eau^%m5<@m%A<DRjq_|^1Nbe$4g#_Ua@{f_XAe@Oh^&laD+d9|Tji-rBR1~P2Ot$u73V^wk7SYga+cTfB=voI?koC5{UhKx)8y@Uu&dp0$ir|M~{|xS=B|+1iZq@rjRluJkC88I@DQG|fCvI*Mz!ckAyXOeCLM-4DnvMwklu$dCrA}ZwMM~@rqF)G;^-Ck6ucwarYz1sr(~eLt>}sD8PDX;tAk}=jx)kVcV`FYybvKau<`}$4=p#)Hhy@UM_veu!e1}lHsB$6!`s4w;2?7nEcx-Ya%n2^WN3+4TZc_;p1Pyb@0hl2HO7OozQ17gM>F%d&|9%yH-xOO=*Wp^h4;ohKQ&F~JT1&g$$Jq!~@>_E$WhH)V?x;A$G2FBs1D7jJO1!5`C9HK-M|dZuL}}JE%kn?La1~g3hV2qfw|pn;4`GsZ^_&NOc_7IS+zUaJH;#5g_=dFC6<C$Gjv(Vp4lG|pR47IaM$|7j)+Wd@?sn)qPdJ`^F6F0tpUtSUnNN~V1d!uiDY6KcX~tMJ=c*dV<wv#SKO-*CtnEyrHLT~#w}6k5fP?IHR|3fB&t6vh-fPqYF@nSD<zbxUs;}$)xNXZiEF{4>NAUgLMn%uZ5AK9VFIEt1h{;7<(6$6T)Y`<dp9debrwd~Hsoad5{6SLyCgKptsn_j1wR|qGF4Oiu!I5pzZx64i&NK%Jco4nB+B5;!Zm-nxA7DmDV~ja@%0*S{U@TVObVWP5pt)5PcaVYWRc0s0@u)dMhFM&+QL^D`p#V0t!aiT6Spt~NOHOCAIa2xHQqAqDD|G^^d^9Xu<<6|yl@oxcIl;)>o;!iD+%VmeS*CXMc*Mkfil?;wA-3qnrBW2iEf{DdUJHcX@w7d%=~?E^Qap4bBvGWOvYvuJ!wUF$aO{sZQG9UvJ(L#zoX*dI$`y$1(mA|q*E1bq?cVLJPVHh55vSd-M}_N~%{lt&<M)Iy;sHA!tMH-dG6b79dmYqlMv<^EJGq-p0GrvdUb=Tb#$%kazL1yyP=2D%YB9%BJ~?17u%^mfqU~${9K=Ra3?E*IAG!ckP<MKwerdeT3Q!K6rh35!iEPA^WB}fr!7^R4%I3H$a}5*aoWC9i*!S2gi~<RSt{L#LaLkH@5ryL@m`eb3vGEod-FBF!5wQY}>rhH<@L)wfoW$CrJjFPQfMEo!=<OEk;<l62oQy+S6A*Zrw`9HImOQcP53z&m4ljp^4&_aoumbzLvqZ0Jr?IS_IZLsW0*+Bg%~{0dHlVT_%?#HUcJHS@u+YYYU!#Q%LBR-NlC$D8II!tFpYCQs0rm-{$H<ABw4iZAGpf`=0yrj-<-{up4~l^y3*4<FmX*<iZ*eB%PS6E80l|UtLx)9c`xDXmoxU;CCH5SbO{Hq%pRPfGcN>1%;c@Hr-%RbXBdZ_GQHql{1hRYKZy|qqmOW}dVOzCU8RTz8=XYtM<w?X4(PpVU8o9@MO-}+S^XP77(+m=>bE<xA{WghxYbEIR)|n&Cj`OjMeKzx$$@wi<)Q!mO@UCVwO2y&&+gc~#lg_4$Klr$Jh4u88|A47FwlR_CHqHaU0G!yt`)&_a>ILD|8KsG#JTOn~Bu5%8rm*I`zL#`!T6X>gc(_+a7ac_rDx%q-K2uP~P6;^a3neX-Nfw_LL+`vEd88{w=k-K5b#WK1xep|Bq8|ZZy0(XIf{s0V<ffmew&Ty<W8D6v;}qtj#|#5Us)G5>8LP%Jlxa@lIRD9bvlH+=p0Ct%k8K=${BKK6?%l=dAdmZu%3)-T?%w1_R{|Z9PFz6uOeUDH_x^prsxVj%P_~wTh`Dl_*s1DZG$lu;f|cW%PC-IDH&jP>_aXLrBm2FxJB)f7g+vE6%k#V(ibyYI;`jk+;Z4;=o)^$q)6BtO2<<iQOZGnHqe~p%FqP|<<#s|>m0`Yu1@wzo4{_(c+nee;p-~|#wsogs9J0g%`#Z_5A!C=jTrq`=zUBWoE!;JAQVpV`1*Rgy8mCW0&aaZQU1zYO8=rjt@xo{i>Gw$Vg8kV%TA1FP^d&-NQ!p$xQzA?S&OCb7zarRbEAS)xF?Y26%9wG1Av?5CLgOc79J9Ez>%BJXUs%KR2$?`Rnnn8ftAs~EHHbTHMUoJ^`KLVf-~nh=tFY!(W!U-asCIV4)6CiLVt#BQVDTxtpP<|TaGP9}2P?hseO%^Q1P0<pm_{ELw1SmPTf5d4o;2fL(%Cu5J%J4lc{>=EDxmcdblU&w7q50C1Eg}<xq48Z+NU02l;kQ?n$&m^d_u<R(Dm#1qz-~DCn7-xOgS9FbmDf8KD6x6Lc_Dk;~_SHgliDA)Mw80eSS$_6J*ey;Nl1eXGjlS)E1sHlaJUhn(t((tm{_S(noS9xx!Lsg5@%K*2&^`E2B~iR5K>&$7e41Q3Wg>tllUhtoEZbf{l!`6)mi3Ivv=P4+@a5WTt<<=yGp8OFK{s<(v)Qm2#mu;<HY=R_U!P8WmDQq-u@`9m_|odf<v|=NU(AvW3C4h1KmYfE!9#n>D&ISHPbUVYkoq>@kaF<z5XHwt!81ISXVcS}@M&7crxeev&#;Y)Kx#enrk|$Re<8a9x`lRC%*-!y{WJPxiYS0^TG<=grHf^@(AX?3mSsS!D}urW&aSG^SiVq?n5C$|K^MIyzOn#Fp)$Pz1d#yeEQ8L~<^2Q!Uymal=tjdV74oMMUl}VQ=H?kVl!dL8h!isd-n@gN^_x+Q?%+W?tQ?!G-C&s5HhBuW@!rT7mN-yleY~9$q`*5+3yt8q))7{LF_gZjf>8B7e2FlbTy%)q}n8(G6}D_Wp$~2)uu0h!!c)#NMLwKZ)pcl2Ud(8LFz{U657-d&U>7L+i^iev&rb(Sr$=I-I_=-h#Vnz$16v6e8u$he>m7;G?1dD8HgOfvTNq35i;#Q2RO^>BU8U=x^x{j4c+8?mo%57Z!&*z&=%<;zk`l>nk6mnT9Kqf=_mPybY<~fel&LO-(TdgfXi&q?J)zWp;)=t5Ey(>?Glg7oytu6~f~Y4d0{kGNug(aUPg_H|JpYct04LkX9SfLLdM7y$&68jglkytGo^%$8a^BOGCwF5=&#`4{C4IFq7ATri;SEC=*1n%&|->62MHbR03gC$s~m&=Uh*5`%EQ{7Z=D0;#w6zq6IhUwOLS|a)HB1LY0i*@4SjEjel^{2P3&VC;R*(la3u|-~KPR_J-<?LZO)0Du?3PNH>02e4qkN)xk0!6r~ph3A{e|egva1o9&KX)s(+m3JBdGl_L|-)D9cNUacJN+3*^pfj#vD>?&&<?^vhrypv9P!#4Ka0@qm<Zv&W>QYQO21}gXoH@KxZp6q^&>~x`&*;s0vPJC1qa_f#%@*+7xzArpW)j1+}MB_DnLwZ?o;JLtv<mqH5CM=hxRGa3ol{9)?&G(@69vqP@RI@t(5F5D&cutbE?K=MxBRBzQc2x~W(-v1Svxy|!X-Pk4*V&5W^`UNs%x;ssczGV66Ut~*yB&$+XDg4Oe%C{f5?xvn!Wa%j^(E`Ucfx_%iaX47=BWm0s)QYw;sYGSJ%l)B52uK{BT}{1&QhEHVTgqtQ0XDqV4|l3fPM&0iOTiR!_exU#lVd^`Y}PNIKid%<QnTSVGshO4k!x6-1%9=(v#_ya9AqJ3ZPZXa=26frK@PrJm47mhz>exSyTy=Z|O8~0bV9)Rvx-|T3&`gii$Oh*`X&7al?6MYcUtFMGT47<>jMF)R!}I*YPN&eP*N}&GI>qXYimmMWG*ve4&<s1xDQx!9nt&w{}R{SX&rGZ0hQ+A~$~b(BH%lqObYC7n`zi7@(K39*?g~o7)lH*1ao1hRIBa4Q?z{Ij$rmsr$;f%m>O<BYVE?gux9*QB=TdZpg%@4X!TjdTsH<f9>m_SP97I1{W+{LXLm>S!Y55;`uh?GRyz5pX(lyDa$p+1VUcue%@loD3<gmM-r75AlJXYH-DV@XsIU@4vZf-MZ}s7by6ApLvtA~!KFMbjf;&Ep2{Uw%$kz}4=}U`w{$El9W7*8+(f`bO0-I#10aq_WruQr{QWgVv~<s^SIdHzfvQ;}gHBo0(N04@U^KFU-)i1sNuzeX_I3M&r(Dw5d9F35Tp|J?AtQcoVL^FdBIZvt1Cl(r$gGh!L?wTk_I2Qu6c|rID@CAt3qgU#G^$xbr>t=c&FL&-<-Y>-s14~JaQ{M=0@?f<%mCo4x(F;ip6OZs-|=YS%+EvlC=j2}o|>XI(3|mHr95-rbL!DaK*{J_kk6AKjQTsrFn4^d3Ep$4-pjRIVtXjj5NcJCqxhAGoU-ZbCCqGC<Pc}F*a}7kQ3<(z`{oETe@%+7Y;srbXGLACz}d;Q)cL{Y))<%v`uzQ(+cn|`vZD7zYqwQ!tk}kde$@EVR98P3uYJ;4e5}yTpd1SHfIyMt2k1}>IZT5|ObZ7j_L+_~O4i`&zuhB{J!iZv8u98%e<00?xa*}7XSKB8*Ns`tOfw1hpdAZymQqYl8KDAQ#X__e*)BL?Yzuwu3j;Nl9({l!&sN_{ESVvbQ4uMTS{^9m|Ep<8tA7x6uoR+qy}L$hz_Dmhg}_aV68+pZf+<5k$<oU-xeZpxH8}+3tFTsx2;srjMGCZo!7bWrk6pjNd!%aoNeTR2adVIGMl8q!&bWAKESHe@NU-?BP~)C#=s_@*Rm!M2XjL09G`XBWdbP`zNodigVpiS4+aWR*RhtDg5aJjf+hAg6LX&z_25IACu^jxI`}09WUnGn(OaNd`4{T=wT9Bw4LEsjr4KU0w!<>a#8VfGI!7Q%G6LubXY_8(4{WrAP_SzHf8I8=bi3?!(Q9Pz+iO|a4T(P|q5miP$#u#HF%)GY&p8=@>KA}c2u8KTo#|g79lsBCLON0*~%26ur*e1!5wAYHYK!ie_Jj87$`G&6csbKYTRxx$z2BcyOQ@PxIyYI{07i<acDtjxyx!$#bzMGZ@c=6?ezr9zdn38tRm~uFx#S)0IHnbVJ#22~er(_2ftJSjcnCqJ2XNxty9^JQk%sA7^VZ@><mw&1tc>ns>t=n~4ZKWUmx!eLn|M*87geLzm`@g-{Dd}C(b(KmtS83A=Ph3=D^*IZ`0&c=_oYm@7vp*cLq3WQ$$O+nrav!bcU)Nhpr~9HcZDToQtf`sN!~Q>aE606(2?N`WmElxF><|fZPi#`dCy`aT=rIM<ifcXKTe+$|_PSBm7Cw6a<*Xg+_>Vah{v);ieJ!FNk=bI4?Q=9>JbC;&1w40MTUd{`x}$N<e#rJYtazgqh}PJM63;-Ph$0S)7!lnlvNkQ11Q1qEHeF#$gO!#?0RPt(7ao?lG-&YC>edl|GZrzB1jBG_krSyJnrhDyj<dWYMO+9h!D}V553^N!<(&fzpQM~ntwQgZupo3?2{?S>p~OWog5pDhe6pc<K~Dmjrpni~NrL;j<+?h~mdfW&T4J}hTHkQY`cvLSS6uJC`0+<epEatMeuq;RHD-cQtPOFS$!2mtn!Nj={{;2pl~(W2(7D=@YB-!g|F-Q5_TG#VN;$#WKBp^Zb;NYmldV>NuhC8JtsTbA&oDP*>g{{RzdibeXU_J_cC|n8z0|H>X+}T4uU@W|Qx%6n*NLZANm-s6mahX_F>>18_@cYgO)Dwed#?@QkgoKj##A$~lX0+u8Dj2?JBQP!P|h^bd6WIsXqCB;Z7DOCYZk3sZJ6*PUu-tS&SskS1`RmA=<P!@#-P8TOFHKduFDlJPKr+=#faajC0!NMDLLzv2FF)vluyYh&q0&Zz{C$XAP#m_$5-whSMx)&Lzrj2JKSj4zoxN(K>%3q96M=z<T4Zm=h(WV)As3;g+tSFr@5lTTwf)nS&Z1ehgwavqVV2?5&_I<dhf`Ji|!N<YM^<}^9w){U`A7AtNQ+|`28_{24rjlXnql6k!KA2{7o8H#}4r@<A<1dZ&qmEdZ|>(+IqzA#T%j*T@|$r`qZjFJRNMKoNnJLe*7MNXVy`S-(q`4ze?ilcqwjRpBw?|)>!-H2es?W`$KK@Y;Ehj3)-k0KMYhFUAhck>;D_vHS%j0^T=)xZmB4(i9&fxONxujm9k;UELfeqg>&kTGj{1}yYCYY#n_Xv3RxDjC*A=amSMU86i$wX-m1l-j|H}%*8Rivyy<uASmz(xh3?!-p}%3v>Bmm*i-ioVRgH?f%I@F@JKSk8!rLgubVf#SPLYif%;@5HKY!MYSQm>mEot;0|2_BjQaklt3<E8Ew2%?gBEA*4f)7W858%%I$7XzHqdcatRC@)D9q@<7nRWmG_;FnuzJ2{W1`L<WC>_b_?L2PR&x=7tht#^qAqkD+J~2+sV?mrs{EA^5o`x4O$U+CS0^9kyU@y20_xN7A{oAJ*TT1gtav+WH<L4}AB7HPvisgcP>3vhSH+zm*zvK{a#adGAtLFE9wy*E!lE;1TowK{G+OWVS=up-sSkGIxiM_^clO8jTGl8VgPdy{8S1V&3?~vV0^2~qpRJ&gFiNgVYHx>waZU-wXDk&|yWnS;@7E*jor4rSxZIy;hgN79dTR8&G#2!TL=l8#St@*jlowI4hFtg)~c_`hot@FsR9K)+M`gS?GBaD+^NGBN5&pe+p(=5v}5v~xUrnAga0A-N&Ru8tl+b*N*I*(Y|fWGcl=QB9>W1@9t#+0$mT;`~&QPIy8<g5BVqq#IYXN(+3&Q;b*h3v{PY;|Ua);&XtSwea*DPLnOEw-<nZobL)YjeIW4^~)OAZK&U+`aTM{w?GW6kyrCxw<0F%c>d(N1ArnZRX?^^F!KwiHrHs#@$-|wS7{l^nSD1jg<dqsbphH8-!iW^=+*cUYJWNarVxPf0F(mroySa%g#9SuAhmySX%Cwj7sJ!XxeO>N2>>C`~oD(H#ax(y0RMpD*%+XoTbvfTJNP#%r~X8v%KNNoiF$4@T?GDG75F8zXiRW(|R1=>ciK9IvG<Nl-i)Uvhm{lrIh<4cTCOF+ZagR4}~bI)_OiWXVa84&HiBUi1lNN^`ldo_YR8_G$^M3Vfpa-Sw)XDx(AyMs08_XB@HMNlRy9%8jlFX(SR@(4X245=m(_1$P|jsgb3q>aBK+XAeOO!GKeT6Fd!rY0w4iRctDiJi#tJ(j_nGhG8~n$Ws6w!Me?iEB^8{k$^`7fuu@TVb|EqO*x&F5)ruxap>yksQ?(h7;@@Ug6M^q)s#dvl)@e_N#|wwXfW=F{I}2c%A`7B%pt9G}3Gl}%^$2FPQ3QGz2%O!7Nta6g&4y<Ud8xtgZ&KX9_63>FZMi&get&O%X$`V4z2Eju4XqDWbjfi@qeXc#5Ro8>dAT$11nt~o3_((=xn24moy_nAS(I`!&T#K2$&7m>Mes{;INS1R2!4)_!kX(lcNUcW%m)LNF2bZo!x8CU{6HYS=Q1%Hj}}yu2_Ol7X$5p8C;Hl-P|_Co2$&v&h?S|ff3zLUxa0cT$&L_;8cYGwA9!Z&GKjw?xsqB@xwToChFi!1CHuZroA4~~Xiga5mOx&10+7uR%lcxZ6X(P;a5X#&BkVPy1#Fmlt(c~4#?Ak$HZ-!}A6!I=<!q=Wxds+|q>JrB?1f6=ad|ca+PLE5+E<$0pWK@iokrB8E`Hf5CwU5Vj1mRqE=0pxFlhq$10QIJwU|vAF~a5%HBRONnQN@LU|bZpL64}J4~`?!MP}W#P1m8&6V_Lx;Y+6FI!}8qh*-pOdeulLxmM&OwWO6_Pu%ct3^_(515iZWqgu`#92;#gdV=S^-f6lr>RXHf3Av!#4HPs|3J8n2XPIQr{c2>+jp~D`>Zzi3@Tr$~#Fq}Vuwa;9<AGj)xo7ciu-Byf>?|M99|qPm*RAQqEuW&7W_}#cryO{5G(9|;6a~SnCN|LE-ZER36rwdc>>d&+tRPJejv91(<Rys&C<-%0nT&*Om^Qx~T}rhs)R<7XR;Bs;OX7<ri^@5w`Z{RkL#UF%fnL@w4L3@WF{r$$`@J6F%l$?)&st4yF2SLG3{ZHtJ*BD}m=|$-Ifb-qR+7C4E`H9p5yw2jAsB^J``jBNtn6`?@R_)IdEyA;|1CilAqqDGU4gv{GqZ`=djbzVao`H3gL3<%G}0!&s5cLl2Xs$W9bII5L4nXYGD-|6VK}ID#OU#db-P09WW=CBjM&u2qX%GIekr8(LeXZDm(3Eh3L|S3^20EGX#l2$0Wd{5hQU<|&x}`d2i#I-W{H2Q3;ApuX8{moW3iT>;I6QEuT8WwG`l^~lGTt#3NhuV88D51hM~6JikV^x(9O#Si3PTzKBNznM)7gbt}ux1Ew?!8UrG_(MSpKaQv>bXO@PD68zSbCj0MCBHAS(&%qS44(HCPw0dcXZJB1Rdu{?Ji=ixy}#2`&;TvzOhz#1RfE*)xsZBqgZC<7L-u9SMlU~vXa1lX!7<W=#M?3yj8-AZjiB;}CL9T<dceCgJz?-|3#;KdTF6ou9rPgUs%_qPh3wNC8QQLi0%#`TJlhdBKN$+J|SOl9Yng7{cQ14_=akWWx_vo}Jo=)+Dbx(R8$F4Ehy$Dk#5DwGx~!0L5CU}Kc^rAV$zx5jI$4)B#UGzGhRvb3NM*h-Z*k(ubNcJN3yT7F+%*d(w1Zm<$L>B006Jce#&7WQTp^^U>9e*8+DNeB2P>!!uvx4oWsQVIg+zoV9C?gcoP!2SU{NgzT>LfA5EXZrZUshyVe7InC0Z1YHVzq0e=IJJ^>%}yE*pf7gZ@tY9OO*r0-v3%WW>2Toc><YO)lZlL<zSj#U^!$e({{Z46-#PwYJ|ZhN4Q>_rph}V$Yejvq*_MFLkDus?QEQwqlePRa>Vo11o|o5_UPB9w^DTrTKpcU;JY=4prReY=mV6ObiwYO$zw*JTEz~WcGbrU?hD0(5(4rwckfSW)bcrId1tr~(WFE$5*+`W)^Q=iJ%3xA(EcJSz%+OqmX4w4#-G~*1!(HR08tM$<@uyO?Ma3{O<0=d}RU0fXM)<nMXg3M-LYpYKxv+>y)eMt}WoKD1qA(S%3|}IkyF|*hs7Ec*eT2eI*3`3cQdAVQ(O|}n@on2NqPesY9y*rnlQXD-s@x{*O!wHV2$xe2Ye1G7O}WEf6c5=%f5nBcKmqx8cRT-oigsk6*@(Fm`*ceejMzY`*%i67PeH{%W`%cmef;~EK^>U5{D(>TVVhTm0NzoB$I}1#OVZUGA|rwQd*lui_!#_%;4_E<)F_-S0Qk{_#^)Qoh==M(m;QY`$F~SfPHum%%dYQ)Q6%*yCCUrj_3?igeIexfPHSeQzdqM5uFQa}%o}uOQcU9AdNiP))V$5(A4=oqDG1mGrmG5%0`jf~D@}#*qJ2W2)3f8^sd^H?+H0p0KT~D=ECHwYOCsBbhU}ho6v5~bI&zGhaqYGAsOuZV*RVtTzcM<Hh}>!wiDz{?H+9AcA01^OcH)@B-gY|blXN{DoJr^<pXIWH_{flOVKlEF;;?Y6Y-r48tw(AJ4AKPwy7Tgo?bm$U``I@LRA+Yi0o4IPjo2C%@S>N=P56R%SNH}I%-DVBdY3CM{qz@duLz!fG!X1UZ~dKE-0MssHx$IeB`RH_p5kq$-5CM8G^=H7{B0<fEKuNUESN)4!jr|w;{?W<sdiG!Ihyw9T~poP#~HUE(~8u*c`Ee?)kY1I$A-yjiIN2j*;XVgn2n(8GfbYX0tb4~)IQ@rSI{Gha}_71sxJ<$YV1aENRBWy>ml9FGscJRP6^P9`lINz9i#Wq2zQ+DLj556lR)a6;5hxhK)7j&Vzqpbk4TA~R>(dGi$_wlVZpb?Ctd>_5Vbm%a-ez<-cl|OOkBl-wShCqf=HGPU`>K{7G=_@rWc#p^ZKJsDO7W@KgE0pE%b<W%(`?mByNiVq@gEvPfw{|!cc1v(gKLq^{9D^NUGH{6%?A3It--iY`LS{vTSI693BX{Y2flfD9+cat#IK0LN@I<Z<hW=iI1Ad__k``W3a1z5cC(mcqySW2vGZz8C7`tvn|-vo^Y@vQPJxnnqAkP4RpwXsC-!LA4=rEXMQ7Z>~|b!>tPi+FXjkZxIyS!j!k40D@X$TPzbCJt_rnZ+2q-J2`ex+@CrcRe+4-gXY^;z<W(Pqa9td9{4Dp5E9yZL6*k|~$NeQ251J4j!c-Dx(Dd*kt`XZ9;;#Gnj3FhgJ|YW`R9F2SSV#BQesdj7zHm+HGZO!RyD12YE+T(!Qai=`HoE5A_LClM3my>VX&Y9*;yM(f>BQ_XHihL-5Eex&=iE(u2%cE8h&o>xELpl6qfJI<W~?GLB2cg@jAM@I!Ov3hGFi|WEow|M1qZN;dTyh627<-L&qY61&j*~D0-mGeiY_xo3V#54I6<2SIQyB+e<SU1=g)usWR$BuMH`DTWMkFrDA*<?ItON)0sh|!Zhu;xg%bR1LOOdG1Q^`c+|`1<^GJ_dn4xhkv&)VRZXOVLL0@7(>mY<sQcUgN16F@$j%;o;ri~^9asiG@cm`<DC6JSS3Oihg^*BmYB9@4*Tu1TvEbW?uwSrU!%78G9(gvc#R~`o5af1M>`o?cVYqt8*q8|%`K}Buc<4VAGifYA^kYVc42NqhhhA_rD%w__L0Qe~=tm7<>g^xP1dEc)4T1IcW4l+^<ArtS*h^*PXKCAFzS;AjSY&JQ)P+9z;<GkYzIj95iWTRCy+2NDDEo8xE`+0OURw(D&9HF%9jyKuEF$2zAR{#8hR>+T#cc)2NJy_!ae)b0XYjpA0m1Rwt013u#3|H7ODD_t))k51Rg#sf)X^Jm(yv>RI?bR^n-*8^~%HgcI@Bcpuk-VfLCkq|2Z&rZWJJms*&#FeGa7cB!>8BNjv_`0`T(RY;_W1i&kgA$Jloa~2C%1oSH$NY)1~hBm?tWVc@UW~oUfQH9GnG`_aD)is=S9li6rw($NeDapAN>YmJ5DgysqZk~?Cp4VtE=25TXfzqpn8x$;6q9ZK`X+astfcp{1>a-vg==dMmO<U4-zPINyt0AD&69DeEZhdJJ31VbxEgt?`pcm$pIbXz$zfs_k}@{v5K<yVxt0&C$&2vmM(u8F$%#0J{GqsSxVVyBZLVv=SPsMN>v@;vdJU!E<|&fK*BV5kPLMZMO6aoTHeD!@gG#SFQSO49tZmMPAQ7xC=EIvN|oat^j5-|%I``STkP<=%iw-eb`LkiC7e%pf`@tGo@c^4;0*BEo2CKQby{_FtduDp92F|7>lMAKRnjD$*Gw=8@u7i}1%HH_+V=LEvHMX)DmPavCZv%nL08{n3waa|ZymWa7t&b_D>>KBR*xoZP%yv0wZU;bhg!eS+lgO;5ndg@f4esW(i3d|<j0DjdF5DcZW6RacrrR`cF~#&(B(FX{rM|N0?9cW47bY%&ergdOX^`X83nto5bbUVHHp$4+u}Eb+}8|h&fi}JQJmrFqmc@5*l-W)q8o@W$L`X_F(ptyZ31_}2qH2It(4JQv?J*}u@OndEs}Zx=@r%vM9xyKXU-Uxvl=J&H;7RxIwMD+^gy*Mi)<NJCoAX>`p|p^3cQ6<w>&k~){$bMHDz+ogheEz9`e7oNXLcQ6JpjJF9=Gw)0+2hkg$b~4vWnLZ6xLo^!$2KxGPBxefSAf&2bNQ0jk@Cx^v&z$U)Zj%8|ljDA(5mZl*-9GWO<bLA}vHsSwE`aD^Wxzv+U7sqIt$bxwpmJOvhzk_F8;vzzjV`tzs#3Q{!d;ky34i#gc-I*#y^JRTbku72(AnSM%+Zyn*p2*Ed@db^E}|HZnOd*W0#quK9jYq2XdFO%~cN+}}_ph_3ImC%!diyGvxb$~9FB93dma#yoZy10dqh1o;&tnczwZkv_>a)J_jK0s%-0g^CUacY;zZu@ok2D;_^W!sLb?H6%_#E%_>*MGR?Br}dUP+<<4@@acx5O$`7g<D23vJAOLtpD-M{q=^rX0a4>h1yr)VUaY@LyDno2onQMfw*#WG!Oyj&{W<_^IGG&%tXKwGaUQqc~1|pij0J_(X<{Kj!4LgVk>5ym7!7;3oAxnrLhTk^9P-=3I8D>ihq+pN})3w+D+5=ahZDXi$h)QY$CFobF;Xe-~%Oph$8_iMHf9G8;CQ7+wI2Cvdy%XmX+g12*!CPv7HWE@GZzA()sgGDAT{D``sCpU{s?2A`LOoG@v?~wNrtl3hDT`)r8h}yqS_?j=;*@z94&*?@TrM!UDIw^5(;|%14Dp3E`u8^7OFPxxl$Z;4Kt;*0rG-DbWaAwW8anEY}^j9MrgBVT-=>W`Usqwgnpcq!ZZ&dK<A-;pw6syD8go|LM5Ic5)+cV&54<$f%6eDveWQ=tTg`y}5)cU8ER>12IV50hkxH?-n@h=w70^KJMW=Q))L(o(ywc$QDeM(va-Pdy*g^IaY&>&^ms0!&fX7x;>Q;BpsBA`r4CRXF*?R$B=SidiAZO>U1eBJp&$E)*Ztv{Gy9)O7+Ja^0k7U_bW(GcH82!@HBz=25!>_fVNX2G&OKhzcSJhGtbQgVhPmJzWq^MR?Su)uGA<XsP6v8-SHI~0-$VTg7X?;C3rhbpeHfxtR)uDH*%{YUriL>CT)i4nUgJjW1mzkWZU5I>Y(wZR((DiJpGys$OJ1Hx>LLegCII6UAwk}Dbyvqxo~rd(DM(#6RpwxxH#8al%g)KL{7O7pAs#+GL*JqGC>D@zvxR?R1et{5|jBqtBm3haz#(JdEO)l7JisL-bD-7jW!6z>?KVJrj+mO|K`6?X3jTv>)p>RhyycjTU~i}%z0<T?G^grl(gHd+e=&}BGm%muHcZO!a4}5n#Ji}hrd(3K}9pdHrQO4?3@xA`$_&b0?_@mdL*R+b<u~ht9DraBdbPfSES^AE+qu0J(}oLMt7V|na#H^QvNvL=5ce%(;1YEswYX$FkXiBXnG7lIb9sj#>D{B>Y);R3o^smfTE0fnTta#M@WeN1#b3XL1c286UP9c2^4ez4jJqM+yLM&&fbr3-(!R8AtCRlH6vL4<5}y%17AWIG4g}F)qHN=Lo#-YK(2cBD5tnGJs@2}B%Ibk>E3ZgBCc^Egfwg6(aUi3<kzQT*05AR+Inf<xD9X=O);FGBZU-l&W`G9sHJoAOrT?XiJuWFXv2|PvsrU&cMAy;OwqGQ2O%~mg)b3(!$re1hapyu@Sxr;JTS;<ZyFI<u9&kpBZ<2HbY!%64*s`T0q8_j+yd71;H^<>|KD@@cM7tj-p=|*uk2x+AKP@{j`_eBxO;&&k)ob7A{|oM^g}hO-6ZOo;0p#_eQWK9EE3T*pQTBp8%|g>tDATwv;D>)`_@kIClu^kkC1=vjPQN44vV~xpMLb@=zrxSJq6;G(3_0f!=+IbzJ8~PxB<D&-}>4$bE~*kB!uJ6AlW2rMxCQ`_QF&~dR}`{XwOUoq;maRaC3;B`PCeP%n;lS+rrb1!Q+IQW2w@Gz?5Sv#9)Q01P&ntDr^tlH>#&71dcVKkZ7g`STJpZwcKxA)2OnLwZ9$gqwm0A@Uf@xVn}`DUL85H5oma2gy+H*Gb_+;dadk&&rXqP#8HcrV8jzNheA96!r~_*AnMLJ(^ZexG35OIp&yoj1S+2R+1d2?m)H#O{Th!z(w+UwEITu8!W0*YmY)fK)}(LO)VCVQpXf;nZ}WyUsSXD;X47w=y$+8PG6Yj$>`o)p5hc)mvGwodz8Mi<ps(%H(Xy$RUx7Kt9Vgbu(&St@LYC*GY3%76-Kwg~;yGU)7UFR0G^*|u5B#$AeC<^r)4+v!h?!Sm3U-XbvLH^Dl}!>0vG}+oFb|JtYwz?t*)YEg^!N{AjEU->%227B?lO~x$SG00anmD8zFvSCu>?7nPhFf024l>xWYMiFZ6wPMq?pt+n$vxS<?sc<b@?ncwL){O_Z*lXaY&aEILj}4m4PF9kv<<nk5w6-<;a(en@a};Im%Ms=2lYp$ebz8t>>6n=%JDUAS+@KA-qbRAvV8*k!6D)srDp^)i?48cW4T2rG1mWz>8yoM#_I1)oAv2XT(Kzdoj%z^p5~I7BCdxq1i{0cIZopR*8Xf^3Y@&BF1!#j)3=!YZcGK#DKVdw4G@((tnqGo!#L>6~!XcbwMCZi0scDW|GA>;aJf~OJuhIkmRI-1Xabds9g(bS}WDVS2HFs=QFhq|N1(lW!VKGqUCORaE-GB)$vL{RwY*bJiwy)m%L7-ukr06P0k8*0lHftir=R;9b!W@Ly}MAedR#vSYtM5it*rJ1tOMg-+*WKN70TU&b2OA!5TLs>0aX_X;oo?U{8E2PUQ^WY)nR|0;;l~m8i^?Dw|M_5819XVdO6xx>^T1W79zDWA`+r2CQ%{43V>>p4=#D#NuHh)}`3>K5{V?oVNu943$fjdj!u4#8Jd(?C{vdcNJO@8In2s8%w8CU4`g9H&wDv7x=>XH7wgk<5O)_*en>WuC+Ul_lSjAqEkgO5en6yV}HbXzfP!R-$`g@x@uYHX9eT>Vb2Tb)v5T=XVeZFWh&@ld6H%>NJtQDj>Cam`wZg$4)w^pHXpW~a7;n<%MameUp8d!^oBpecol4Rf*_=@b9$3Fr8hfFD}Ll>(t2PhRDek?Mt0PrW&6KyK%#?|16(pP3T$<dQRBLxc0f+#HeKF?8C1)QmmYwd6izG2-*<tXAX(l48ehetV8Ln3)Q5vLN{ta+I+WGqaAZ?s>pl~2NYde|qa}&PkU)q)KwEZJK)T`c1jkgPF)r$+!V22Y^FbN%Z}$rBjP`pI3D%gi@Xwvp1ag65$r>qOT*6f2!Fyu7y!@&0a!bpe9UO<~!F5k@34Qb*8Mo~#b@t~v^h5EHE9#6D$NfyiecyRJ?JyObwg6e**iGKJ16K{bzJzB(l<d(UZ$asFVV=zXGVkh{TV5Zn6M1!Md7?yYB*6d!IXW`gj3}7jU@le}3lRj;5$}$WfibNB0}g2xRkrp3PLYlLrl?zib@)r9QTRWx*%k5C1Z_K`+TL=~!SqiKR}DUK9Gz&amS{kqtuW(?8YEo>fiTlXh+X*)J^a&SK$ySfTr<)8TjtngbS7!!FV$)rO=dafw3DzF^htmnVV)O`O5=bj)I;o=G=A;NB!&UVOrfb<dIrDF@oLSuK~FoU#04IhncuatF2-mhaEE<NL(>QtZ>rS6SJ6GLELP0_Xg(OEt2jG^syplFG-j_C>J~79;B0h0RHk>UyfIp^W`*a5*7Wa9-PWR~0_{m-bN@jHXGwr_^o%@UZ14v;$|#-#G@-wRMUQTD@aPv)2D#rDG}|>3TgiIBzlrEqN${AX1DE72=A_ZMr-e{MPMU(gr#9oTD50#N=kCKr@Gv1E4CeJ}2FS2MVU+X(`czxBiflPZQx5Vz9E734e1tItdg6IM874CANar2oDc_U&Cnx9weQWldCp#4{e6F#wO8Fr6DSgK4@ZhLSfkWqN@vvjE>)J}e8f4a5U`KeT+j_$ul*FJ@b4b*+rtI_My*XX8ewi{Vh+)<I?}dBoirK97pz@Db5?N<BtD0g&9L8yI(;v_*pgeuMI(x26!DlwtqK9l4?)(~!{6z~!-ZiKU$PM`|?IC^g>L@Vr(@~q~x_&=6Jqz<{3IoTekwqrbYt(p1N>6qL>?I2de6{P#{S(R1D9sVS<l@-uix@X|kn&O3WyxXrO5Rh<bCr?K0g!(*zat#hwLbeYLQIGGnOg*hLYTnn?NYRgnVE%UHeOa`!F(V(Icss2<C|jnFTU4*E)AIKha6_n$_28aK4dXoXezaOy7&_t9pX>w%g`h)K!lxeH~ZDZ3~8Fe22($b)c@+sTz6ZfU%!p{k9^O`1FJ>it_^p7uX7azg!sLy{QnwGFyq$GII0|*ko{<p=sPj&?~_`Kd#GIF#dccz-Y`#u3%a16WvqT$*!FuzaTY>6$-D<a>4g@?XVP<7lt*PJtK9&=c<tzUAe$#E0~@T}S3P1X)ALUFA+Fg0XM&j{T2Ujkz6ST&An&)62l0WXcp=?!t;4f@wT}2nam)NXZf0Anskq3eaFmg=3|}j&^oq=^d>+N5k4<FM6Hr0`)Fx|nXhxayk2N@`&K<z&fkf5G=CRI1z&2Hfo$*I*8}QS%F*9v-rj<A2CR>3b@-Ajz39Ooxt4kC-QDf^zpg5N%rLd1ff*yz)+mG`Xa1v)gvDGsuBd-Y6Y~9IO3Ul~uU4w5FxG+xIroAz6Ol4G*&s9y5=^avpXvioATl+m;lfX@U;?H4akT||4rbatq0xhpPNo#gQfR<0g4$`bD-5v#;(x3?FD?u@O@&2l~DU1)=H=#K`f-S@Q^ti=n+ftDPZTWoU+7q5ikscmtpl!}n{&F{`#oD({C;2agP_Rp?Dr|YHA`m<${n_fNJ%o`zWIq1-+0q6Lefq1maRh2RSsEJY7cQmpa_C!&L8kprK0f3wvVjLwgmJ3MgKeM!6N;kl6^)*Bt9nzG>pez3Y%ptD@{I1kvaP~9Y`2E0R7We6fyTN2<p%zS$ZiA)@dti`S{M{G93e*0KA^hGWWk*8UO4(%z}S}_V1`MayDTXp#VYgIZOgt;At)ed3@*sH4WUeYZsmJqYS}3Ri&wKB`K%7pM;~E>n}M<z7mRz2TOH;dmWF14%7`{oL|Mb=7(tm(7s3(@yZrW%$VgEcKMmZHl#~p`0hl<ev~4e1qrnJ$Lrxx}h_LaZt1@yZRME8DdBSen%BzAbn)L813{Df-i+4eIVp~9O_^@XGxFcw1m>NS)JZQEi=^DanW;gYMEc_W&hENqjaZg}^J1li(39JvnualcayqR78!R#L(o}pzj8o^OcG?Ke=80yfL_IUj1Rjqph*qrE@2Uz*3jmtS-T50o2r_P_n34`%KZ(hxJz1&Ijs@G{INxi~a73eE7R&37b*fM3?>$IAGAT7aC3(`hBIGJVRu_0KJAEGFsUCm{rzL<>b2)7cppwU#Z_m>eT*qH0S*1JgfSZrnF_>mD89-by&Wu^?ExyW*zqKN28FxC#lSC1QHr(2Rlbqj0wfQfmZNXWP*m2FGTm2k=>suG{n&~j>wL<KnHPJ;<8_k*#SFtFBNOkq|d#ngXuME>GRp-1;&&{Z79Wm2aa`Z;k*)_Qux(TvZMpEoE`e=?%~43F^iM@l-?L?kMDO7!ebs_PhAkeDD~Y-_h(8+osA{B3*as@SPN@1frmDbjYe(UxP*W?Xqt8;Faq(ujIZ4Y!}jX5xAwkM8S<@96PE4ZwL*FNu(BNvh}ZmLsiH^uenO_C<$SX;Zkmspj>j#YE=nj1AS@T$2k(<SjC?6L$Ms*kvC`kaVG@@IL<SMS{62g}1mDyZ8ziz<_0RlQARQQs6dj`?^*0O8$XMd#1(T34RoP(CAKTX;+)?I~mq6+)~PbyWu{VjEA^zR~uiNtSwHKgQ+5^3K<E&^&VnhOyX~$UMMFxsd!mynLur!Ye9r!WuL!(IWUU6q(8bsltGJS{bj08Sb#9*XT4nz$mFJ>-yz#=7km|Zm@;ssn$&z$7oyc4yCkpGWnNQ(&Y)3kzrgG4zbQ@c_END;Y=aiARB>&9Uo1cs{32t6E{sL&&2S#yLZi_&2o^jy3zxCB#nU&Co<T>;h0YYuepJa`;ZZ&=#*QLFd1z<6ROEk1ziy>Ko9sb`iEq#gV5I~1;%%06l{=W+wD*w;iXz)?5R~phi^Ud|luuhgBK?30z<B#Sg_fS4mHW%uoxDW{_QB-j3@g;CKTQ(<Ot|z<JC*xGSA}Nep1Mt%hCh{sreZ4VdKxQ7>D*{d2-5p)<|f&)avW4o()c*RlnKGlQ_nu%@6z${=~+^t@!R9<_Tna3it2+&l4z0x>c{L9vL{7GV#nK(`UTJOoW|zJ_axJkSd9f$XsqZ_yIt657n27eD^?AR>ze)ni#Sf$9EP|Er?>+zazyBh#sy<S5kSHIXd8(+(Nm8lmW}oMrieG_-K{#LBBfdH^xVMdqsitY7WJa7iuP`oj__*}gmE+GiUBo@v3DDE_E(&I33(tT!uS~B#?gAxN;3dnkIYtE>BAD2Vr9MJ6fH?tY|f=HmoY91YmXmt_cUx1z{n-d)Pj49n7ZqH51;cBV$Bf3X9y^|rjy3cjz`Jv^W!M$RI6iwt#&4CLbrRjeHa|7U~nNt^Ymj3!0jsMHIFPue03ZR{~lzl1=CE5P#J5n*gUACkEiGxGhw(-#EY(Ao9+wy4pZp=sJO*>u!M{D0a=6?dZ1#9Qi^kT_SUx)Z;&cpJCwI|ZL9bdW$BO<CpZ*mlQes6cglTZ<o@P8*;vhFsQP7?Eqrq(KWwI=3iz-L0$|oHwNL6)=)Vz{FvPs;0mF4Wux#q8wPU%ObhIjTq}H}(-ypE<?8CGnjMRg%^g;_NH?mGcYDbZ2P%?p7S+|vY;*O@eQ8(o_h`R-GcBb^@P=cK_KTfk&DDnYk5O5e^Nhk~q#O$7Ox(vK)QgC$%F23!&3G@Q4`p~-uB$VRBCs|Y*f9c%NSDJu9((l==ikOxG_T@G8Bc-_yp^%*DrzM1JR3giax|kL!Xs6JCso&d6_Dk}xjPA&%>?Sh+U!H0zqm#?FgZ)2~_`FXSHahKB+vh0^c652Q+{>lu3jsr34EpVc9hTj>e+Hs_PIt75R5O})UVwaOX@YBf4;*^ahvgsN9j)heDufWOibeHC0)x$NkL_v<#c^$lK1f++<xA6=t1yDyT-E&}6;HaMyww|v;!6&53oSf0ICyt81ILDvw5b6u`ohlV^2L5dpDh)=K%~pbOml@)oIc%yo#s<qD>d({_W);j(u<1vhZ@pxdLeFTd_g7W5fSJ;3sKaPky&n7<wwfY=G%+7^lR5rVUydr|CW#CwQo~E`9p?xQ?<5a4+V_8%-(@-iKg~1U}h-dT^jMLZA;wr@e3vhD9{@%Do*kzVnl|akcSayWgaPexZ}<2hn+ZsZuWA!c#6F7P+;zB__fpMx^fh<JhPt;V(>vGkO~8gxjDf;Sf9UZ4kRADWfVy$tG;okm=9s0wGG!+Lc3+K2#K;}zmG{35#kVlgEijL7(28<>zS&Q3Jy4`_xDznq<m7yHg+`0HhY<L;6W6fB&Ke=^NSHj5NPu6lWEw<FiSPO2nrX793UZtCe{L9a5=F*GRbVPS=8Fo@p9sC4Q@BVo@c-M<4~0`3}N|v0}qcuBe<hvTZGGt*WoH_x?Eb|9ExkdKB-r>#UJX&h$wHxKGK|YT`C6qz>N<O-00uKk&rF*ELId?zCwkTek~LTkrY<agPu`(!BZ~PL~CumjjG2Yl5{HvzEN}F7A3~%T112cg;Xtig-_=~8;8Cq#}9N)D`Tq}W3=XT!H!h$A@R*+UzZR5T4>>_w)0;;-?dL}tPzA`K?m3=x8%@8O-_-{MqUTd<a&&)5<gi$LxrYFGj4?>k;UkYA0i3Y-I#ct6;a5Xl%Oj6VkRF+{AUJ-vt;n2Ph><&ZvUA9A=cLrLYQwcx&`hB*cFg&q&SZ%mfCE1kl<_v&)w}?5oH1zZhz}QQjoFK*aNdisO|oSUw8_X>OZ6pbI@9nv3=qMRn#*~3*cr{hlW*KM3#27yrkZD^YOqw*;9Pc(~c_p5{&I~PG0HRm27(_^l{fC4Jpgk^~-cl)$O{$0hc%<tqcs-A=CC&lgBND7}DC69xfkF<k0Zj&@C)ph5=K%N6m&aH3K|XcF*E~6(w(X6)}!sX5$b1c7E|mGio;D{Mx?g_?QVIre)8-j27@3+Ffb-h9ZrXJeL#PpJ_{|j(|uomU1ZPd;N<6&IfX*>(}<xFh}tutiPnIAoORm0iXHZ28cXeS0V08;?e0&CM-gljU(rFxz*l588IkUrENjJvC`P{g=DdYsP(Rf89<l_Dd}A<fTDO$z91-OvW3-*0T#CccLp$hYOWsVD(^~f0!b3;W1@HF5sS+auh;}sStAZe@x;6uYR1cka;&3W644i#`!RDz-PIf<bUC~hjsy#LCrZiy-cHy*q>DfD^g}Zm(fj?co+EWcqaQyYu~dpDrSpQQ2_eK!L!7dWUQ6waKl6KtFOk>bjoK~%(ncHe=vGB&343NF_?9sWnOP+k<ixKqp^W?uWu%sP19{lM@P}QUIJ4PO2-CKDTE#zGvp9x#9mQ<;bes>%49=0v^O9%iK7hxKhLg^A1r#Gvy~$e)3Z--iRNmr8?@3ucNl%G5V;<}X2+M96{Ezt|W*xM~o%V_IgRG$JPr6**7EJmn0$Jg3*=jP#&E)rHc?UCIT!G#S2oAiiSgc#_;ke@6_GAI8nVS%h!^m%4iMvd((_yHtHp4I8jUTuRxk^7OMpeXIznKGvc{jF2>N21epB;n!uV}c$5B?8S|1Skruk1WVE|H%~Pz2?2bZG=}k=`4OmAfS#h<2AE&^~WonkIAT<Zxz<)z@8C5FvxkL1rLlRzM;gjS7VQAeg_Jx`#0o{W8s}HP2XZ|4FX%1ai_F@)K%JCm?$<D_RlyHm-X`9-Ya$R^{bq6i1c!HR67(5B;@wjBh@m_Jdj%Y~1S0#$5`WU{V+lbHqbD%E8qYwKOTvLu0D8$G582$Eg(E0ng;xf7Ot2f4e4=OVC^AYhJ~JIV!k4w6IKl9-qvki9bh>nzX?YtB)&UT7Z&+1({<GmS+2;BT5|5Y;PtiK!IDS|F&mKsK20256DU&!Y~s+QhuVLXhD#VI-#6?efPwo1}MD0AMHZFsCa{6ooKTKCS6qoMLrfsz8h0#*Pa0t86wcIWQd{av3_K#8hJ=lt@T0i9od%Gz4xBVau{IaDC!L)!vs)Gm#Rj{TjP$$meE_RR6beW98Bd3l9L8bhXceqp-WZUT*#L=gAzx)$D3@1%)&I2p*t^-ov5~?xJoTB-yDtcA|DbEh6vx51UQIS8W<iOm&Hz=-Onpw#RcnGnq4<%aWKw1T>EwpxUg>0mE-8ewn;mW5|mNK@M-E=5X4m+(0!V*L>;w%6w1u_LXOeb3D7kIMmcvg`4&IzeS^z3`VK7^@hA<{NyGEQC7?>H=^-W-Ys11p78{PeX=txgUKJhpx=`DAC#j5O%;H0$E;<Hu9q}bqCRTz_E-*RKo#?-V6V^V?0Ggl{e}09$(Sj~`bD<*>FO#PDP>yW=72UxzY~EBXEQC{Jr|68-2={fS_cQ_k(z_~mFbFkSc+QYF=^{^{OoU*8X_TgKPdODBUPKL9CLHYma<YI*CeyG_O`z!=JiqW@4MGAPs2kV}Be(M}Zi6Nk6zV8%pkfUGp~D#>^Zq;r^=*rOYlho{A`&@OfXjHqZe~zT^<Lg<M><yk+bMtva~NyfF~c<ur-9p~_N>7fM<29y9(8%ahS9y%L9F2JgnyfxIR-%EZWPSHope)EmlCGtbo?PuQ>u9iVma_x|2F)~KsBquLCF;V_Zm1EfoL?_x-asm(0M2q8ne2Fy?9J(E$`DE__w%>v%d2(P}dM}?3Ig@fk>~E2K0I5-;{8*fce$D%+ugrowg`aK$V0KuR_PNuEh(bTYrR8gulBxgckhU?5$Uu9iczfNC%SDovA{{D*p_Hv?tJ2|NeAT+YH0Wzcb9R-sZQ-mMzH<qOw1Av+nZcM|daD`ifyUd64wHkU_q6GnFq<ySoBygcf6TOlz!s9>x+gwI?c>aUeg>1tl665DTE&X@E>>%OQF$gY_wFG^O{o^=g}hAqBvZ|A@s<>MTZ3EJpC9;fed}vYlnkWM7s557sRv3%vw6y!uGzL|_L79}J!6(_U=tX-|a?vgctd8s%y6(U=H}#J{_HY{S+z#4mqrG&<f}*eF%BP1YR;2}wVr@YZP-zcW*=&WZVDXXRD<;J>;hBv5bKK4H#6>^mmv5grd>o1L^7=ymZfv>A_t+H&^650_^(aO4nX+I^5|(ZBVawk_w{&i6IZF4+vv+I@1HO1G=%B6{V|gbZ4w7@I7>r;XF`rkJ=(b@?f2-&xDsTPE@<GaWEzQW<)~u~A-h6IDvN$HvJk7l#srIELs~UCWTv#aItaCZKc4Ox6yDtHcFL*4fLWF&^z`n578(olU6xU2+FNRhg=3OjP?F==SvR^TM@IsS-i<3ule?um-R6{$%v70wV@}XXp@}iH-qh<o?sb(t0`T=O<!ffCFQsVY@^D)54m3@KI7_lsY~64SpWw|L+fS1HZ3-`NhI@2&cBAkMS}`ukHpG%}YW+gD4?h*^gE}@9Mn9?~;$0T8k=QoI3@(NGl{%@>m9Nb{ZMF)#eWZK=rV0L`&simt5j353wn|)F~Y{Q9a79I*GzC`v-v#=ULi_Re>ADl%9)js_LU=dXIWymCsqCQsIu{Djz5ndqKnVkM4^#z^vGILY^b|K?upi%ZD#_{nh$^qpY(}s!Nq1=u~Cdj1DC=sv0~1_7WaNUU&(HPgDivYxhTXz6Ruj_-SB8T!6!kcC6+l;qe<i!6D}y;ZruLAS*5ecbCfVo`inLZr#Z3I|<gAsl=O>+=ihTn(myW;N$vDc<HxbS9v#N+9|}$CB$NZQX;xlllCUG@rQ<dRBod*vj1ME17HGxj2d2*ljIAm0*I**^^son?8<T=n1zOn`wRc7+a0}A!DWeli<N;{cuY+vNL5VD)W#_dg2&YugWr4$xibPG-zWpBi%n?lY2YZbrb+EhALvmfZOJ*C(mjnWvh#Cuvg$Jinc`IQR6)R@F)(3%A>)OW0hle{y@r-e|2Z~D|7vZkX%(R71y$_#L5!A2p;kvgari(wr<J1(PWcfUUw^Gp=jz){Hltbtl3_mH`X`{|MTH>5{XzZs&bj9HC`y|~C^g+z_5~Aj!#dWWC^Q&l(lbwWpHIid1;EqGTEoF}aUm9j`{0mw7l;~3Z0Ys&+O0F+Jf_O&F!|%598IFbDonVX4|7)WH5S|khf*g%3WTcm%>|VHoKhN0ijCA?DdXF>;e6VYMRz-?Z?i9F9q~^*lWGI9NtVb7rnf}H<Kjf;pG=S`2XLx1^{c|NsM;sgf#60lm|~Rq96>%IWRgl%5{ob?G52Stj&8~~3WYKriwdwoLzv_y%$yY~S`0CqrU)HkW<Xa#wo7>c{<|2Hljp0Pad{_!F{MpNHP(9`Xr5hT5%W7C*doPQr>TDDk>@0OQgQm%#y`|7lt5=CX(@~0I#|@sh8TIF8r&n>?_Dvy>W7N|0!smsE^B`_el4hE07k_SYe^fZ3TpGLek_k+_QDysx(07~dJz%ywVrfI7j7FoF%K1L`0FiF?EA#9rKR+$4(9r7oGipWiv+F&pn-K(rcw)3l;^SpR8;#3yXlg!aT#E6w%3bwq$vx7g~!Z*49>f@v8OeW+RHo^EmzNua~U|_f-<AG^S}Y#a^N@QdqzV350nT8iTk!{EQY=j_K2E#HwPwT-oBj8d3gio=*%3PoOd(@uJ=*gq;4EKX1Iu`mTEhUOBI;i5CWtlA6x+1hjP76QjE*l=hozRrlndXNZ?O9dW1ITh{9K@x**UZTpO*!Qqn9c9e}BnWX*VY=Ozv=#Np511f>e9JjMlO)I4Tq#C-9bDXTJ&XfoN7c-T3%f^vt61jm*HK7uzm-Bjqk!Yop2pA25x9w9`QUM}+-&yhAi6bT<%aGf1k96&-SO8sD8=AUd9i~6T7o93T&@}$)Shpy9xuh(^zXAL4NgNd@ps6kj;E~DgX+DL7OujI#Pd7SI>=0{uHDvi88MyqA|iSyDak(PD>_8#z+3Zdp_qbZUe*OjKFMfVOcO|aKy+hAi1m%U0o>U>Qf^C}vJ@z?EsgDawZ0=hP4BWGuMo4{}M4{1~=2B85eVo!@BD96j-^O^UJ^-~bg#4ab3I4qfJ^=Eto;O+OqUDDi)HvcfJmIyFn10=&8d~d8ZhoVH2miE>rvCG1nN2Z<#+KH#s66pLAK;I{qo_dBsk{xd1o3OA<c7W@COf{oRTHZK7xz_Gw8e^(?ivv|f(K<@~m?zsa>;SX`(cH{KNs7gK%q;<x@)kRrv=T~aU2xjjCF9*Y^6V-Y90Mb~7K=hJWe{j=a28n_pLtt2G}9<gF+;yM>P_$d_WLm=GAPo#hi~6yXu`pS0rTBw>m0+s>7ZYb1|UZ@jaR}<mK_DQCw#LqdOnQZCyU*g%k7mf8KRYZdBnnRgx&h@w;j%xt2n_Zw;V`_e0!I6r+9$^1bb1Y3O7fpa>p6+hDzpZtgy*yxxG31?#)Q!Mo7R=|E`|WBkJG*Fc!Mq*r&k3RC9(6M$dX_nQtrxx+N@73Wo4ws5S-@i1ev&o`9k4q;*Zr>#3#dO*#qk60M_5op%O8GAa~uR1wg~r*SD@$e1ORU0OwHrRw^kK>EFi_s+SFH5zwlB%M%KLVhmjhjmO<$|hkcEo`t)U$e}}tydZb$FARdb?b|+qZwm*eO{gH$%KluB(&~;lMNVY_8PsZF?&Emw%W=PpXWDE$V{wS@J;KMlcMx;Z|AN!%s1*_xL}!~y^mw}vg;H9t&7sSUr+2u(iV1oKXgFX>cfs_tl7S6qwX3d82hT><`E`)j+me5z_75KUzqya>Os+2+?$dHhv&pwFo`s~X@IG;Qu5#r4s3^XkV@~HR=$8~h%A?T4%{t@c(?-OD~1yd_Hv1cL<@vN>@!E2y6XeaI4@rYsg3w)i(C`}REIsjZ$oI@Sy)lEF)o7&${;9XYI2nZ^v9Y*J`~#+{iUi~Ox53C456@r+7-Yb&?uBb_?m?X*(AI(V+ZW%td?JGPaCO;U<VYDAu?*R3c;hm9lgX=NO&(0O=?KPEM*=$eg6|F_HNeEFHicWB1vW2qIX3|fwP50v#e`kMI{YH@$n|0OPMV8OfD?nC;Z;yw}d{!EO09O8JD@0u1!eL)}2&dekH=Af$UF5T8Zhu=a$g~`0TQ`ka6c?7*7EKL2==m^C2Oj)j}J(X)yODhSQZfhCM>Fj6L?10NP>7n1zp&Vk+?C%_uPV*bdf^eHS!Aw;N0+@&Yix)`QWKlaB&Re64H+JH__|offc@xYFwKW5j!M@GjuOF+K`!syTq#ut;O4^J`PfdUv#eJPFAiEHkh3g$ayW$MAEaQ9kv^R*jPlsWCKKUngACO|#q``QWG9!n{@q^FP{1DNkj#WUFA)AroDaL>LW8*r}>%8O6X44H_EdLUnpE6dy42E%#1KI4tpR%JkeB`RjV}gQM&oGmdHmtcY?_BpINH)h=W;Ei6|xqoExPh{((XKmO-yyBO_9OTddh*{nOQVOUeUnn>a$lOhcYq||%y|E$*zV=DtT&k7Alj;F>a_le{?kp2CRbD>_SAT!ZDGHd#j+%nWi0NhyUN?9ESd3vT&sdT0TQYYBGB@0p_-Hc+%$X=Z>m`XV!0tOP~u<}Xh=?s1ZZ0E;7Pg1cIhtn$MFV+-Ow3-1`lmb!zu2G`eQ}%~9q(mw6$5~7WFZy{s9F!K0Ie)99YUbg44*9O~BN-$eLCwN|pIu3X(XT6|Gs3Q<6<{wQCY|m`fg0fLRqeWkR(YaL8wnectof5^a<bvnrNgP(AsNjS&T^yq-R0q6J{77yG84j_e0gJ~pFhX3b;tmQp*7|HkA5^Yr(^?mMaC;quysP%iS0Q6#x7bwqmM6S@;rS~HdXRXQU|`01l1ZYhr$My`q1d|iyJr2yJ8p$!deS@HkfML5f5s}M5!69(#A~3hDoK-tCQa4D&bD^Mctsl_gxGJZ4M4SzV4W4foqy|j~GU=$r^a!j_Grc&YSL-rH6|0N(dbXLa1%plQk=DbI`jf<r;q6GIkRLpWWH(^W9Sd_<`Xq*1o-k2d0rvS$?5z1j$rH*Oy#W@1BL>kWmo{lggP<8y%xu5|}Q+vQq!`(}N<mT8d>*Cq^u%h9}56J^|I)Lz3Y^GbrWaTa`>!mq2;W-Y~g|b5+B}n9I5GjlB#Z;C|n2Ubm)+v+M>v-edI*>URR8z{_W1rK#dGxk0qLd7C<7Fp9(*Y1ShxyPRJ%8uMX2n?X$anWq-zZ^k=>RH-$6C+_9D@$D@BBN}yzBwa(u3AWMf*OX}LCf-8Pw7PF%mz==p%gQHz(2K^YL9G)2vU=b!wC`?5aJ?-95QO9RNYb=GhU1jv>0OiWL5v>ea)ioxZS7pn5DFRZ1mH{6k;YVEKT*x`>HY3SD*-G({TQIZK3X?urK`q2xoy{&hKdiQI@o-Dg9mk#n;=J?tHJjpGo$7!ev30k`e)uFCn?=gIzrrqFsLrY<0RAhr`0U5GlBx%DCLB(@S+Zl8Ik_ovqE^3@{Wfh0m+vKmR@+QLO#F1ag`znhs>xw`iIdPio_XfHUR@2Pmd5|>%m)u)-t}Y{!99aAiVmLe6?6YUCwT}kX0o!Wmq$K@X^yUOOV7gB}%gGvcnAi2k;8P$OdZo$Es4CP<$t|{Evx$1m12?VmspvJaPsShslIU(9bA}5ck33_v|gThE@d>cw>et@eurplE<q#b@fpt4uhRFKxgUJQfk)J?wxu>BoHVfz-YJ9PheD%S0Fs({gzypA<rDqDPBwcDd6oh62p+TT$sj)?@ajI?rTb~t&Bhv0%A}ixb%Bw#+Gi<6H;~Bk1Wj!oHw^zk>_^6Jh$rid$<&I@H}^Nea7b!S45+QwzBb!3~epRfc4K1Cnz8nv4ACjig|AH^7i!s_BegTXH5%eopz2SS+cx1$xk4OHlCqM^~1LkoNs-PnMprO0H6qNImpE%?kRHiA=pw{<ZKRzk>VYZ$`gO=sqd65@p2JJ!52Py=N)RIfUFHwj`fHeBVe}`XJF+W46K<2OxHd4u{$Y;Jg+xyK1ARlX2?0PAi5^h9<J1(THp|~)Fa{;L+q(GIN}SzCVlT&6<G-GSEsNF^=V|cu(r&zYud&wUM|R-RNnsA@@CIXCoa$r?HLTy#}jeSBg$CVtWlVmBq#!os>H@cIBx#bA?|mC$tEbOZ(P`%Dr~AQ6{wRI&TTxmz1FJ44mObSGV6rpvDC!;i4d#1O^D&4e$_MAK~P>3T{gIuKD~|gjCe>YieYFRgt^BBmNnNFd5e{65yKc_FN5<C3Wc^w&w@UVTMyS)RRYuTu|NGYC~ey<`{p+UQm>i`EFHI)J)4;hybGC~sb!fn_~(=lPOWH#O#%M{=cl<u&C&ElWn)nEC}ef_lt>I}>?>47QmD^i4_OxrrE~+6KcXYBs)JlEHO)i|h8*<BXGuPtGvkCD_-#T?bFNH1uo807fj|-(8H+{8NdtpsOEtz8`8-ElQQh4aLT;x<-lu9Uf5<IXF!><>bvLSI_A<y#ulO8%A3_H;L#e5hr)7|veaKN?t)IqRTCJ!rlF`rzBkZM;bl?ti2rC5%vulE*LF5JtB|dh?)|Ay2ilcS!JKvs->dIPMBpEwWX!_<Y8M`UoDK*A!CUL}$mJ8`jdt-OpSuaTD(W!On+vu#SL(^r`D;t`GfzzYEwFz;$*cET&hpTmy9#mXv-CGxxGpV>P#<uZL%siRChHcUTQuO#LaL4QTy1bCqM6~e6S2&3|vIy%Y%U_W}wJQ)BU$a>A`Mcr>K<%Dh=064!Uh0t3@{v#jOpo8Atl^&Ai98t-jC*tSL0FI2!HDRrfyg3LY$Q}P({;(#Rc|D-hOsmjGx2fke!wFOxDD<xWtIy)(*tx}as}w+KXV&7<04+7RXpJ(X23^;qM{u9>L#O7O0a9osvH!9JsNOvDe`1h=XX-Ty~|@D3U*nW$wHVRCGTupOO=xaT_8xW)f7XjkcJ^LkvF?IoSt0h6%J<JGeb)CNgUR(jH`+L$iRQqpeJ~n7Y%{i(C=eX;EP4sBfYand_SwT9YMkcsPJp}GYIIQeXRVC3{_eB#kpZzSYP;;#?C)Z_J9pIfQ^)c>qW6-23}65;<k^fC-2Tp(OCwi`b-ouUgHan^t|MRol4tAA%8P{n$z(d2zkL9z_uB!$|^iM-9-o!woHJf7`%?8BD&5tA|pZs?9CKy#J=G6r6A6t!5*Z5$YqL9i5t|Gvgc-=2F3xf25n)k$q{gMjpX0gIJ4Ve8ZC8n6u)_|k%5th-M!uq)wiMf+#lxZ0`or;AWakjI1uY8EiqdN6A+X-(WQgyVx0BEBPGE!cj*jdA#uoRqie{+k{gtu;5@`f-oOfIB$WA${Gu?Bf{CDN1(j=P2N6;FA`<W;-D2)hwQE01C~rkU*0P#ypwL(~$91NL_4ULeEbv}qWJD#SZTlA)P^bx>L;ng@h0?=`j)bP*kwho}GiV|twEJ;z((zNYVr=x~iHs5DYz#EmH~7lz3Gp>g!<XJ>7NyaKHueMr3!<|nXnaR<%I^hR@4(Jtd~eU0*Fq#iR;~vO#!@{0s)-V)Pd+;zO;D|)Oa-#MB?43|eU)&$Alez^RH>_575tf{!5k}36;-j`Zb6!90lja7Kseb3N>ZK`H*i0fG>|oZ!8==tc74KY(HD#%?^HbqfIMiqT^Sepl(+|u0n?5;?YoJ8!3-2Ia-Y%KHgg*)hG!ypzJzYnjbxg5M{m~{H^Frsq+$4ELO)xj;GTfurz#6CZe-feC3oEmMvY<M0FW=PGGuQ=z)X@Gvzdc>+4ieJLZ)hB9P=qbi}HTa)rrCe^QO)`mw1XPI`=rLj7wYf*H~s=YZGrgiy4+bYMRvZ0J6pkxffu(dsRG8M+FcCM{@}@Qt!#jPj@W{dtNT{p1GZ`i3K{MA5u8iK0wojZu&r({hy&OMY>-Dgo!aS!w^>%p(e4@VhyjDRGA523O(k-Nm%-^sM(#t7cB=YFEFXX+L+qjeBtDpwAnyIf|-fx$FrCiIG7A}oK`WxVTl!fizwN^Dt(WsqUGX}+_``w(U|`)njq#R!hY3lt*Jd*Ax#Y}i34Py!731PA=-OP#xg`O1MuPLF<FaUc+(QJ*elFGcBH%@WIMMD=~k4YO}6VW%a__UWQ&w{2sIW~)psOM`%Ez*vICs?lMI{L?h>I;V@JO{CL5TtY3z}f<*oa$v^hi<pRD*{kKW9gTVU|J*90f&eGrJM&t*$jf>NEU=794Px_?=uw_>woOQfv7dS$}UYcympbQN1fi|)}-yIyNrKzkxH2i+>=zc4C5w4&rt9T%%2&*5g^y9XTzWnpP6#uM0gq*6c}gz4wH&W6N6j!K4!WdUiWewEkxcmnkrSMhD6OTuYfP1LE}fSLjKfaDn0%XPk_k~4HK*4S&6nq3qehD+U869v&jGk*9<Q>gy;jobLsLX$)Y)g&KuXq%hesPs9!vnXRl5P+@u(P#;Ll`-lS8V%c1{gd)>{twyG`bcW{V8V6s=gQxoOAtvmwQ?%t|Fcs9Mv@l5CQcZd?*30$=PHcT!MjpYZvbKEnfJdFhL}{Q%mqq?-8s}_q)KI>F~^|o@!HJ`$!C-SGt89n_5nHJ%?>h%2y{=44^BT;lWIK7;GHF-gP4ru@s~hwL5^JwTN*~lLY6b6oj?#OY(nF$VYInpfLPnIYWKEfctiu_E54IA_4f;yc`f8=Tf_pXW#L4N){3dbp;ItfXg6rZAx}52Vt=c_9*!|4eLol56oTxFnzFE!*d@w{T&0n`CN&AdJ7MxFMTV?)zwIdvT}8U+Ui_#uZZ?k^5oT~pv`=`W<+?x1fucB3n?+UHOlc|zoldSheJuzTBbrhh@x!5BDuS|H#%J!&88S^c$dsnsxlq&Cja+HvJAL;U3SLVoB_%Z)L2ze8TsQGi8I|kKH8W@a^E{S#i+v~crRvYs#@%js9u2JsI@QD#x|b@~|D>cf^Y7bEN-`5gS#t1jG}i#B%&qyFiP8r(9wZZVz^kRsz=^d9L)(Z&l@b#@Dc|*$l#=MC&5Lmx-4B?@0qxom)Bmu6CQO4*tzB<>*GWSr?;Lcnw)m#yVfW-#K8_=IRV`^$Gjcx7nU4Jq>4-*j@~jO+t8{i0m2OR>{dhF?v`ccW-EgRe$mq~;f)@xYs+la(x4(KFpvy&_jv(02%S1!PM>K^<uBLInt^+eT(JZ$DBR)%|STr9DHzJ^IMwj0J4@8#y_pG?`Mug%ubY82g>sVD;fG@lfe_0^;ycAVqrof!raY>S*GcQjuBz-OnftbIxo<>Dk%%j?j_oVwnm|ewKKiZ<HVIsrE+m1pPFpe?=P#!Sg-`<bKt2Y@G$Qk+ZBRd&d$r_40Bp5U)!PGAeIU@i#EKo-_M=3l*o~FvMbLhz-<cFdU!azUw+KDwH%3;1a!C<2$l^&iA0(AWWy2%V8IY4Qg4zsHo(h_^Nrwu|9M*yD?rBf@uuwSb#_&g}j#}En!ZQ2`Z5K1XiN-0JDB(q=baaraxfeRf16ao|i4;E3F^p8>&R8<Q{1~m|*!C+i9Pxd*BgrkU#X*P%eWbQqFt+Q~?dXVLZj-R!jUq`)r`5B57rF27-sW~U{eXmp$buLtz3%qa+c&NLwRL@5tz6Lia9QUtr7f6-ri-m;P!vO+eG+5E_CeQ$~c)%VYJK&K_0+N83ghG9%{QP+Rk@OaslcIt#0EJfN0Qu8(`ad(?)O39KU!WhIHyh(A^UdOJs*2XVvy06`24qMH1;GOnsNBS+Nk8-wCTZ@d3E64?+OGTkz^q$;B^N2-P<42!MCan>S-Hoa>^7gmfZ$TryfXPjG;FR03`f<0cO5*}fmOMFm&@r^|8lK+?s<4DI19?1+`h>acj{|n@88q@XUxpE>3hqXYoV2&)_yd<rMqZ*-J7=W=^wWlzJ4zCi3AwX>dQTpJ%!Nh{#;ev_dWbg(`@?oIi~O3+?9XZM)87Zg=@CP>iVe)+%&}p9YAe<a{sP2egUQZ$M_dE&jkZnm!&}dXdqTv1EMrECZNW1S#VjbBlA!m(4ufqWf-vNU!(5l&1M%G7YhSH)eaX=V=g9eI0XmH%I6bm8BM$_8pL2Q7PV=K7FJ=Fr4<WQIlzL<f)K2L3WBIEYr+YHh`@-3jup|6v1Cf51f~EMQh;YJHD6_smL$_YZ~!4d1c4Hq96(GG0X#HC!w3ky9U6_Mb358H;I+Vl5s(F)uAj^iZmMnVV|!~SudIzBW-8(Jqmh71!ctf>hgO4*wN-sDMP4*vhs<*Q!}dmLfHjcsHiD6}=6W@AH?Zn6M1f+*ngaE>xB56^Ja$zykmhMnYAIFG?E2;Kk5Udb9A(|JP!<-y78dQ6vGk3ioI{kyaxe~W$DF;*-5?^IF?^q{?KIEZe<32;Q>EPcs7L9QNj!O^MHAmufzi7T8w=AAhLd6g-P!*3I2pa$)Lxl@3@pO{K?>;wl(<w{KfUnzCy*k0@K6?k5}|j!J?okDJC}g|{8YifcB=b&eSf1}CP|-fIe%QaiA&oi_pJhXn5LnE0hH0~&6=&CRxm<@irxtmlqy~*Az_MkukYa$FQ8bvo!)m^-myiMqjnM2sN1aH@=)Kptx{LxhKG9>wWI1X)o#u*+hXfBK3*=ph)3Gw*YR5gH9;u!uRi;0&y}bsAel&$#@b>MiKJD%42uVQU6^y#SfFMu_!Mx%0+)yF!}fVMW!?JOv0ZoW`uX0DcHKqMZ+NFe8_|p0rSCta@jP+lr2YmBwPAqa64%r@RKr%V05UK^gRJ5l%`oK#ed*L&4+fdv#lV0}DNfZwfXqy&!um^Rcurs2tB7dBh3JFtT77R*^$+G^Dauh43<fC|isC}kOM`(Z7+eR;#nN0L#f2^n)aT-W6K2d~N*87o!_D~)CY54Am<$XS6f!X5k{3t<ih#0!K@i77IdvSi&;#z<)(35Pw3o9%ff)=lpbQ3;_28*22OFNt(mZNqE-sW>NC6PntE~i@xbS#Lf{%$!dv9!By#VF3(O~rH4ob6w5F&(8bmpemnV0?abiKP7lU%<$R;Ayn-2T38Blq$;m)y`nwmR7KpTxOmt#%L#^qWsSzuD=Irz-yB5?$MYdvjOeGQmPck+p{LGOezq#KQJJj3H0Y>eK1Qb*CM(R7W*;E+T11r9LnJN&DQa8x#~EfJG+ntCu&S(@EO8-R{&FlP3P1_>X&UW}9DK9c|xy6^wFx&eAo<ItMc{KzQfY1z0f&h0}A%;TXG2xQfrWO7*d!p`m=kVq5Blh3bS&%%QF_$1kc>(>r?gHDK3AHNhIF;Al(OHQ%RV3mj`NA3Nt)pXp<%CXgop;5+N;k1ZX?+E{YB=KN3_k5#%iHeNMj-<`sO?42*!b~;#E8>U4>cskbVcp%NNOl1OqdlSiV1sU+2G5F&R?WHT{@?sjDC%cY&lj83x-0Mqotw^nmKTU4+AqF;k^V!9?!d!5rK!&w&si44RgW|D3kJa&Eov!(h%g4FSr~lonAr044_a(Rc<itizH+4^@A1DF>53m=jXw+6*u5#wAY6bI@qI6JX7DZ(!Iv%u;c_<mk0g4Pn=|D;bDPCQ<%!W-Z(FHggL}YMRjO^Md&LT}Qf`#(6%B=?o<EBFqm`)}x!mgm7HfQJV5ot4hRdSP`m?kUU-mOF}YMx>BWs(+&tm-6r(o^S+t(>zBgFUdirulu#X3DG|ayyQV$RmlQT`GIC;>M$qPy6=QRkI~`T0OIkI97D6HvbyqDU!Sdv0aVY!n<|#;z@Yg^Z4%S9C2%3c1Qf)k~U{cj_fmA?#<^N@dLk|ds%b4(e|{v_<3Q+qc7j1=@;EbuDM6{?y=|Xe0xo3Gv%gH^fcB3L{j|-|3<rj^;ZL@@@%?x6~?SV!)a&xI$f-bw{<#5fyIa3(G;BboZZ<=7_xPrw00|D+so>0TQWmk28hBdX2dq5=Hdd>w+x&x=!WS85@5!&?tHA!M0ygtw`)LA<2F4<{<`p6wbY#`h^uq$FkSuqh_mh{alYD^StZ)&Pa80hG*Em{p8M?cJg5x>hOiMhu?`d5Am||@AS4iBF<}SMBtf)jvTS#v&0pJ|bmD%B{1o*oYqLo|lBNbPVK+^h-no<B=<>2;okUuW+VZs0Hh)L1ano#a+tSn|O=_F>UO)Q_kVd*Pxr))=@6?tnZ7xTHK2!zw-F8{w&qq;9>`lhb#m#d=gMx!o&!wpwFMk~fk~DyDARYoj0zx%xz8M$i@uC<imSGW=Kd2<N4VAY+0pm~r7!nbXBm$90BB)W2fgdzNiWQ0vMU*%pNJS(Dk&Hyh7{H7H0w|0I0RWJVwM$&G$i+OBG^KCk2#qZuMc1p5bOWc+d~}+{<c(ic5l)#YLl?CR9AxcvcVJ_)&C$PR0L!FR6Etc2ccDh*YQ8NB3dQ6IllG_4M$JfRuYQa(QYH-o0s5ID>;p{orq)Rc0ob7%b^D*PjSccx3sn2EUxFKK_C-a^a&5pZ1C^EjQJ6S-xE?lVy`wvq3Y3?~mYGIiu*fb$MU?^tmd--TQufB>9pA{U-+&t+@12d>kyN4iG6HMYy+EsmYMP3q1H!#_6i>)?p2iR^1g4nq@?Ox9hYrSJ2iQx8^ev=EleFiu)AzDUM6frlV=pE`nD&ZtG??q{jPZa0x;=XeEuUMqpM=2^F=^)tIUl_(_|_c{PB}Zz0}&)3zA(l7v_#LXDkpq8enAw-;!|~kUhz>DX(c{vMV!8USad>%hPIHjyF>zj7H8O`$&y`|A(TNmi90hVgF4Vi-&1r&%Jyq>m1SQfLI-c|E++XJzQ|T`v*QXyG>j33Hz~5Pr|ll6RsLZ5Ji9`Zc20mZf{q*w{L2JS3-TAOMj*gHg!@()tJDN1l_RrhhT59k2?M=qrUwNH+)2mI*A+aqMDM?U)W_lj0qK`-^g*Y3i$iy?AIhgPPklB};f)9%3i`f!pk3+|>#WX~T_?*0Ad1)X74D1v^uKC(TeGGsvrGs?Vu>?RANBN}Zj~u(&+e#0b^^!7fWCCKJ%JRIM$ydyJ@GCQf#m`kV#NrQ3n81j|KUR8>Y;9vLMnG1l2YGNZQDnf7~u*Hb%w`3Dr@3LuTqnIY`H0TpkXC0R=FXX{gy&2R*KRtZ(fz(LA7$Alt^Fnq#xk`mQ4BYK!~#vUxT!5DnOvZDM%PpK}LGm@UY$mC_OB#BSQO;0X5Hi+g_4|gq@zkH*Eu+euL^&>bl~Z0<^J^f$O|7)F*r~jBvA>>UlzoC1~<p|Ng)(R+E$!cy;aVvabsqWHP<RAuwLq(>FeIdH=j~sTS9};ab15p2D9$Kvem4seiMU1}Cv6*pyuhG4@!T8iyhPFGiQSqf-N~cTkjO(o~B{S#Rp1zf}z5_g1oRG#Qd=H5(0sXxK;nVzao`SJAsT2yy(=_ujHe=vhGq-gLvueE$bbri#YVt8ess4?G#o<4KOG-IE>BBK3xVF|^#`Z}Ch_z>9-(I3*HyWP=pjWH@r%2k<KtOX~^H-?mJi3(r1<Fzd)srb{ohH1W`Y<Aub)a(Uz$UVu?U$+a5|YK}RUU!lZL!n>4*Vdk;B;^pL4x99k(PL(Ftgkw!LmraH%6l+)7&MvNfq`Ql5XvQQ`_xX`!@=a-_Db8RwL)r8hji@XmU~XO%`x{A!)op<`nk>D2DyYt4=)cyvmfwlTQY(nwi@6kA6~u0DeMw-Znbzv+<YxZjZ-{wz2|ZSw5LA@=q0xMHsN+rE9jf!=0pvYsd3EL<w|dX%8)}Uf1+6W+17otrPaoT5{@h%hq<N$9qi*809unh4EuK&_fogf_x#Pq0(#jrmDWuBuwX3m4_f*A$5{~9LtrJGoo%#Suw~Mu_kvYQZCh!OJ*jY7dgFc4>$Ly^HZW7=#3I=_xCMZn3MdK6%w)fS;u|WWMcoMgudnE9$Vn{VB5Y5O9s~;Wm_E?4w+)Y^zSpbpo*X$hzn273Wn`AQYq1<wjK>0*W{{%&oizW!6eE)6Iz&=6Zz)1c<umZ<J&-lqY(;zWdN_Ca{9vaf_A-ru9d%BwD9vXoe=DYjM-h3)g{C|hqJ6JsE<%^+cTgZa@arqg^p7zH>8w-|9?#4kN+^XE((bG{;UuNABEJS-ei{wM55@-_(-SfCdL+$6socUJDL4|gy8zbnr_4&Hglgt7jAnsfrpQf?RAW`29oHVxYJ=_?W8GPwqhI)Jn$;(h?Pz@-m+v&isppcy(!D!5vbUmS9@k317KYFwVN5t)q^H4j|nk)0s`VzWxpY|IFHIw^swI8o3J<M!I=zUnyz9n>UF9Q9H!AO5n#d#c2n+imIWNSd>vQ@N3*b^8>7gosDdG53ihzF+ZWpQetY^8E4$grL0r5<dbUcOMBES$PnL2A&?kH~OeIcSB^)B-0AHs5O`B@B`Um~@(8bhKq?c3+59THk1E=eSh@;}L=+ko)dqD?J~_{0a#4g9RX@Bw2=mB#v?INwwG>3<0~WuGn0YJw})Ly?OFSO_iho(X46_{bbfcs*u^?H6J3Jzhgco2XHNHiXIGcLwH%5K|Q2G;01YHBs4(MBx8h6cT2Pq*rK+IDL_ei3r}vUMzfT?hm}<w3So{Bnem`cC0_E}xTH1^6GPdDt9*-p>~lEq2OBVd<RKc24DEZGM6xwEpD$q;QK$1P$&B`1tfw=iEut?L^73Z>hJ)SuXig$0uz13_$g+Uv$~Kh=Be_-8&`9Q)3@IXPzGWDLDhzmlst6NPbXsF+Juwx6KRsSY33&Y0{<6=20gtx1<clF#&v!p^5A0t*hykf3ds#EAC??Ux_DB|=Uq(QkF|<oUJKgjREa<*#@!lRPJrHP77lis4ai_JC=!FUPJxwVuh?ENVhFy*^vXd;_{nCGb#VyW>*@J+l`Mm~p^=WuI+PxFf<ggRfOD;SeP$0&)K12FQlk!D@qL4Zw268-F!Ak2Yy#&XXsL#uZ1IHO}+*^9j8)qZMWV&;MSSEWEh9d#4{9>9H_=zEmeJ-t!a9oGTWhsE&HqiW60@z^s8$QNu(YMSD0RN?X4reJLw$Kp~96GtdOWPqcq{T-Z1N-e516nR-{{#9b#Q()rp9T=sOjCJM#_uY?ISblC;NllrLvZC&o&jqiRZm+?j|2Fsb%8af6jPS?SKJOgTdZG32PtgVzYL^yLxi5r1Vk_WkA<Y=U`Qi`Z3r86P_273kA^E=Y*S;jOldcq=K|l!yC6!CLq!=8^0Co%p=En*)(=3~n#szG{oMSLCoX}U*XErv{4PEVcR|WFvXE&snh0TQgRS+r<}9%b=xhdI7^A1WSDU(mIXgo9zY?;=2pvE{dCp%StQDzNk+VVk!_0r6Po#@CVdvDf)3w}?w32+hr{6X{6>Z5Q6;vW8>Z;0ApoBTMU)30;xKM=GR;()h-9w@JvV>F7BhMl5L+gwB>{2F%D{pX54pgOW45xz0NE39=VJAI#(9t4{eVL}K!kPm&Xx!Hzvqn&ALf2iNma`?{Dc+B7n3KI17?!4Cm7J+9go>vzwVMM<fCDumwZ%oOzjQxQ3U2zKwgyck0WQ)+Eo-B|<*YEM0m<|j^O)6oFn*GRzygQ{HZ5#|@@2?UnRcoe6%8ufaD5fHhSR0dqP}x(tkKrwNmhm_*eiiPZXj0aR?H!KjOpLli;=OO*R4408gm+ed%_%phq%`|$FxDlVMdv8fdZb#<v}A|n=VS^MW;hqVMR!Knb4l9gFES4fvLJEPSOYA<9o)Et?tr9LR{=`$RhEM!T?*OJ`CdMZX~zHB8slfa}RUWXSy)3<_%Bqjij~5h7_{UuVTvqr;x-mZ*tak4qwnK>F1}!p2ODzo@OVHuB1?!0Y4#Q08FM_k*R5NmH8(pC8Tpn$`~&aQ73s^lBxwY32hHwfPy;b?Vh41rrSP7PXzSP8U;Y!JheuS$xm<PcGw7;J>m(Cl2JS<KM6O}FJHidNjH?;fsMAg<9HaT!#U<LSHme_b=TTWmos`MQr{0(6dqZx7jX-q<Fu)MtUTdhvjQzxtsTT`5dg1<zzD#c%DFI+AI|4B-QbKPyzcPwiVUlJ0XFF<D2f23KDS;N^SSyk+fF6+S3=<N{!S8T9%-eF#ws`aWx8Ba4Qa}~_5-*Ez75A1+wWSrjymC>2>EUnJ|<Y<1#STAL`LdM)|(kp^^1o<_sOu9G^<-W)qS+2w193b6mTP{G?A4ke5YxFNm3_7pBPw1d_<u7QM-~fD2>u19^5x<1V^lOk;%IFkWv7L97@p7DB+c#yZ~R)2}MAfgJ5izHL!hF2=MBLCHtTfRihJZj3O9j1Oi?1AiMZ%r>r^0cg{VTj@dmZ<YozOs9riM^SMlcH>6dC9EtJ5jw_uzby(|bff)JyacDAUA%IrNriX9dk3=w8V(rHtq+vi84RDG$sr-hhGl%I<8wwTtEiOoxF{vQ%Z_Ad;<9mGL%MKSQG;9!_=D;&G4m}3ldFXi=!ve_5lvY|bkyswp+ZVseVUQ6zmnJJ1N>de6-I;M@JDZS}+5gl?s}#Rip&LVi?9|dFZJG{;Pd4}Ge(nmOhrkdFUj6q_hCZ9IxRKZ(0f~01D>uBCnMRI@xuU-3dJ(mi!E3nZ(3;_2p(JXYCc&(8LKAnV4k(Iy<wF_i^1(zrwvLSiXl;J{VNHB@1N-N`&}K>G>1981msZA3B`o792Fhn`7YXS~?jPW8L{5Q<SLR1mCSv}v;`S|tdlt-HwbObbJf+2ud%c~T_4iBD1J}aGcBbO=xf?c#^^-pFbp`VXIaO(lavChVQITPSa$2e{=i{0!G8(?%o`k18891iqh$PvMU|JG@CzU<p$=O`g@ZMLa(|ev!5v{JBxY^gl5kQ}=Ls$){KQvFmk1nAZWuAmyOnSncukg9xH_>Ucp)|$<^`&BR$Yv1ut74BjOc_7Y&%N&n&vw)5Uw|2e;x6ch>3=XdChVVq;==?UR3rRKp87iujs%u;;cY*cAV{rdU>6D<%U&b(wkzbgS0T6ojmxSFM|c(bR%IzMUuZk@1uj8sQ?=yKGk8E?104<#C}(25O%3l(?BJN|6Rf%XIy1{uFDN2AVsA3I+9g^|a%XL!>{P8NhuWyed7d2jw8?O5Cd#N-tYA`&p5a`|RVBgi_k(ym-QI~O_SI(C?*-RT(Ht(m34djxUa$_XW))1P-9fynb~_fZK2>94b@o}^%<hb0fB6*QbK(CU%QX?-$MUE!3BcHO=vRH)pVQU3e2SNa(pTpm>npN2%q}%g&vByKQ!;X#R3vHB3~Wn|Q9^miI*i##!`yvTKu6ne6oNSu>c^^|Pj;zBcb0c{7bJY-hO(@q@$B~ofFXJ8Obb7Zud=f6REeo^*H@{_&Wh`(oRNBh?2YLIb~?A++;RD91GK?|wkI;m0P4=j_!GK^LAS2|hM30gC-p72wa72U-1)jkntGk}VM=_NmDiV;dU&3AR*ia$vn&>Zi$|+@3%J;=8NZX8)Y5Tf`Oz;GkoA*P|B%YZZNt^^TsKnf2z6E9jS1;RcY$KNY2Y!rUs(7Nzs~3Jp`{e=tTac5nj)gtpJVFM11^-ZW;fSp^?_=pRNSnJOsWFK9+o*Kh-nKTsZmu&w~U@d(|sIm70%Fw;&QBugDctl{cJ-JXAQYo``2;M8x%ZZ=y->4?rJ_-Ed?4xH7gsMx}CKv9s(BRI6o|R4RkpMEZix$h&ETgo3QjE_S`Lxz@EzeY=2sy%kV*R)3knzq0mdf=L{kOec-S({jtP{BkROWwpt!XaiPLjW@yc-C1DT0{Q%K3k9r?PFkB(U0h#c#gzS>e6svMrh|kx70onOaudG8eux*HzQB*l(KtvfLPe7`%ty1oaqj&VI%hz)_`uc+Sq3r9mp784);Qab!YQJtg=C2zj|GJ%e3vb4jp{F2q|JREZs8N!$heu}h+5a6hlZ);L>k_X%NzF*!&Oi3iTPsas4X%)Nc{%ANZQ8av`%{hfCf%7-Cf;W(S5n%B2wNc)Z>F3oihx^mSni_<6-SREZQmoNAzn1YoOg+*aTRqBlNlAy<}bj`VjCJa$wp5Nf|!lb_JZlyYTYJ9#$^!vd)xNR`PjHOf4(y1KvmcUhd)9P@+Jt-D#=0!+%p?Gs^yd2W~Jt4M7-_^tSUW1eYb55Sy>`m548+5IW(DjVKW^mH9vf0HZkp7U$9u)U~fmA!(j1~t_cg3;7qjpld(==INax~ZAj`)l;zcLGY?Xa&doEw8qj|d=Qy5jj|LFjZL(C3HkCoGbmB;>`pqUxTE^lfrvUx5Qaq@tuPG5($BiSnMb*TY2{16g=&Lk5aC1@x>BTEbF*8_4+h(y?R{JbnvANAwf%pEsZZV#~NwguMFO-b$=xNFmR$z|ZUw1jea<>!g=HZ^>4kVQx$hqYD^E7!1<!7jm3VyxeV9s*Usvv~qC-h9}Tkc%KDXPECFr3UB#0FgbgNL&pgb+&;el`qcnv(gv@X~3TwtxZcb54t-z5Y)yT1NC+Wzk!hN@opTc4|e&p`Q_i*zLD}!Zn;EhqS8A>0K1_GM5ZrE@Bm9zd#k1LVsByZuL_!^O$n{7Mf9>ya6j1r(L>D@@eK;9Q)$bTecuB7glQ&5vzLRXm&<0X_xMPEqNB51Dr_ZILOfcZe}K!;Lspg(LxvJxeq>L+1}Ct9-HjmcJ?c@I9~1-<$wJkeO&r<Ye*gw9!@ecblr1{04OJ-<e>t9pLwRZjISJ>cf8SQ4%~5`F1S!j@sach?C}{B6158kAZI^U?6h{&=V9W2U3!$olkB?uM2MdZOMkXC*msucZ?ZS%mxvphr<(bUOle`pe!Tznb9AzKCvA4+?-1S0$lSZeiv8a-wH?_Rsf>W}Ziu{s;DVC`!JY$LZ#!32I044e>yIzwma)}@Z%cARZaHH*TzUT$g}9GvD|_}-IZd_mO}i+?0Fq)R5vt9&l0n|kfq(=s#MJoh3@YXoJLy1xjzu0WI(VQnO2|>Y^OnRRf}EtSBe~?^dW{i9nV=q2N>&D2MSqY2edr+ofmYe-xeurE6D4e<<tkAFL%S=D0VoShq{izU{H2dz8VH7!6tJJ0yo5<m8qGjvn8u%!zGcutCK^$^h37YN2#5ehi)oo?<kT)S&3!Z=$9`>Yf)Bzy8nC%juNX2jZ<vF7p)#=paGrIL-O>acY6s^IE>-N>iglqFd=CHy#Jao`xEzyJSdnW(DC=s05FwrA9Z`VDRojc4#NmC&KTydc3WZjMlO{Ud14TtFjq#Nw$2y>#YpD?PYayZ`%R#RBT>MaO9X^l3i3T8$AM$-T9ws=N7zu7iK_|TN4mk*&B}<|b+xUl5!jc(AansW*;2^9#=Ny`8XgKSeqs2ROuI1b0!eS;zqR~*j9)@`7#&0RU=xsdDtWkgI2JFc_#~96JRFZT))Js)-O4xm;Gc1c9Tc&w07y(~^PIKilUTfiN^hRE0hpqx&Xt9#*lQ((B{@*CT|41u>d$>H*UTN;q5G5m`4$!m7<*t{=7VRHDmA7RSV28r5z}JNZhnvuF_AGHJ)y479vIJ&V$`NmmCj=LbuJu>^{I}UVdo=C+Vi%ntg4RW?OVtRR>Ss~^Ymk7S{<t0%o?%>sTW0D+b^)kbKABWXKcU2oC$UDD05PaZflhf%xkD(TWS>-0M2z&zEA%T<SHdB5j5ALM2<vlJm)w?<8k@i87emY+LIFn|`D~KKt~TtlU0D}q?OR;WsBe&41iNjrTGs<Lg!LaVaxDVi=PEUkCmxXfqAvt$GroJ1($@-nY9S^Za>1CIH5fDiK1t7x%yu9?81LN>9ko43O;(^<1^cpr5$E(K{|)=OF*7Df1jXiJ85t`0gr4Sfk@=)%t*{`*C*#`ZjHQ^;{Lm2G0Osvsky5#=gFqaj5XK!8hDhU1v_x?3c3Z05fQStZ4Q0TV*6eb)5Q|tk;9}#C^-kXhD9$&^ZzaZ;Wk(E1I(ktA9loX(tGGM@>!=#g;y<<et+qObS!a^3mmEACIOOnOyb~|gi>tM{kTmMEYFWGx+6ac0zwB^?q8=t^2;^e@q{k29rTfgZu39fl0P-`xkcb@WSjIoi;P9aEW^T)+a_~09C2Ygow%H37c82KHIj$T`gb#1GJcQMR=@Akj22;LX6d<->#V?G4SE*QucR(|-@1`eITYyN>u-BrJ+R5U(AXvq9A_RxAEZPHFrTRxD0v?-IqFx^^RTd<mhY-1AsoBX8_h*?&B4K$O29EVrLqc~#af=g5Jh{uL2eELgQJ!T5N=S};!z7e{RY`y!Q~{WP9!Npe^n^<P@DQeAKgr<ebTFa;W#rH}6Q<x0_4OY#|C#`TO6yvrWeBK{weZ+7pc57#zD0;+@hw5I(PoijUV05v@D<nN=y#_h4bfVR@zQ;OG6Y5!e%X!g{eomW63#^)SIMfZCy@PNw3{{a>=3tZ5E`Qt3KZLN?djAA0KE1g8}!R4m7)2u*RlRA?t-taL!u^aGounEB)}klX;9=X<<SZ@AF~u6=%ou<X&NSom{WgqfC`BV2D^z+%of*ba^TlFiw(e17`tkD<*wNTHbHci!h}TzGnaREqL$nT|FIE%3C;f|ZbusC$)JJe0*0z@oh#pN->VR&LI3f%x$A66W>M>sfZ<HmY|e;m_oDSJ1+X<4aUVgtN`L%e?$z4=9%0r7Yzrif&zff(pr2Ot%e=xtI`^$rFE@qCd*Lhxz`(Jtkfr9?+21UZuiLLKyV)Jn-lIxOUI7K%HqgHa9L<p9TY(0q`tU@OLlO!|Q1%g6%)N{@NrI0SrQvg(vz*YeV;~fzXTbd2zd<wsXzbw=gRs;>9u2eMIxzTK=*bMIc~J$yb`b9{5wBm3!bH5Gmc+xM8QN5cJ}ahY0<l$JguM;^{X8&QOkUqX0K^f0Y{19kw3QlwS@1jMooe67(~IdoSJG#(a=woeGfJ{&WO?Xp;aV|z?7(!3Mmqp(E%%ef?qDzJ&!F7`%t9S0^~(St0{}1l6uY(MY><sq%o$~Wy=H>1`z!r#VY&SGpePqmNF1OlxFyg8f9Pms*}pDVJIRG+N=(4MJTSYWjb2vMd14XUG1aHC(~&W;X32_DMHYy&)|hYI8fOsA1nnO#!AIOW#p8}hSZLi2k}G^SLWzFZpWd-&rvRrKRwFoInLJ3p?0`Td7`$XxN%ku>Bh1dlqxF^zEo2sQ`|j~zr%0qg%-ka)CBN#MF)Ns^kYj4r8Je;*uJeL1u@rr6)hCFP?aV%eS*a^BbgJACC@4a&CN~e+ugk4o2l*3^>PQ@|HA$5S+}Af8-EqE^tn;OrY6ai7Rsl*U?LS0Pl7>#<w54`D(|gps(N7N|fZ$iR$u@yLlK`!b<tIscN$>?iio{Vyo1~zn@lwl87E_MAs&qJP@7~6)&Qgv!x<?uah%#%Tn}Mi)91Bcd(e=z!tkP@&_&voaK#MgzxH)^;dH=O}o>Tf*^VRVGVj9rD@;=B=R?7_r8}gASQGlB}=)9wDJ7TZgVN>NW@Q}%SBW55w@gXaEkXE>H4lzt2!PlpOP5g*=8Asu>>LawmMRt_`c<-;U<Eg+NpX)Za{xwKo=3lqy&lCOo1Wu5sD@ZNYKvl0JXvx?mKd2U_jI==|hu~b)3;8JU63j&65M=qOG!>zknV*}kw7uTa<*W_>4iK3sZ*|Jb!!JcDmGf=swidgIWmaC0sf^H>b9T^2{uRxd=PQwd3aC|RY(|w%N#2K<QPO6>L3b<oRrD`D0g%p7hXJ^&);qP4&xD7QcJHZTzyPR;@gSDl)K{B$lEgFRB)MygewVfh`912x<n+=>3&5?MA{+S3154Agf>m+a=&%~5bFYD4JK#pGNF`FX7VhJ1be)w`a_Ty`Ux_pRRU>~_!YCl@0NE-mN$X09D;2$C)^jcM3Gl!llFWscwLnZG&Gv!_joGU}HPfO^&Wr>oc`w0j@otNOU2_#<=JTnlnEf2A0-ZIxFI1`+M~#7D-y&RiKB)n`58^JR5tJ57H)kUj3aAJI`?*Jif?K>`s2w%U#2}vYpA`<euVGQ(Pg#3DQ|K?a#s02Jl)VHfFyBcXok8`#{BS1O%F{UrxZ{6xa-)q5P?7}d(KC%D`=41Cyx;(>437ZQ#K@N$ZHb`-$NJb`D4)=Cmf_x{ASsYwaN(ogUrW<h+=Xmj`GRs7P~{`=i*$+83c(*sV3(T$(dUaqwfgsxrW{v>65RF2)DVIqHcV+SFgK#dwYXTH70!ekGifuj*MN}x!m%2>Kao(JIJ8*fMWW52_NNw<25x0y69}K%yrLZ6&*>lsvc<+l5=~4qqTk`p^&i&EiA4@%8hXra(gCY=P~4H#uvhz|qnqJ1swTU!^CJ-9*m^r;tw<gQ$>!e2q_EXZAc(t-ZfAwl@iI^Ey?OF>AIC&hmF(MUw@*&0TGPB<n)_JQWo<cH#-xxKA#A)J4rf-`!4H?fHK?^?k8I;ufMC&|RRo;p_o1IF04#&dYqTe+9gZ4E&*IN8iBs8up5>L=4V4AG^QZ)XeAA8l$phPk?*N)Nl!WR&Slbb-5t1(2qMUSF<Hf!)8fwAnwV)6=tZhuOM7);AMV_O9E$-TuqFDdX>lsjZC%n_|yYzdDMPz_ce8>T^nA;;L>LB#j1n9(0$fK8tB#JGgRBj91CT0Zo+hoXvb72jFANnSTm)P2s+B>;CtTapg3#1sU$;q0HIA!l3h}r*iYCV3@cJ;lwLE-vS1~QkfB>Esb0&hDWPuy)_?URx0j1brR<N5vDIh(2{s%1Guz9h{BCXu1Dm_f+1#A@uUdf{O}YH~CkV`5N0Z=H9?G~vvTNc@;s*ZYntw>|>TsU2o2_HQNKvCO@=8y}XsL#`rC$~#1Qq92!q!@i?lR)_0m+(nkyIRGU_O-B(mbb{xZfMFcgF~$@&<}r`g5EZL+eSX%tat-_tbcmVd5wLgfptsswJZAa6FJwXyBK%lk&&VYQ24l`^ZOK6L+zDQ;WXd!dDO^DY3%_it{vbG-z&O!877cJV)i<J3;6d<kVvisVz2+^;UW#MHdi@J*3d2SJ=u`k(6o-nx|A;Cf-8>@}^x<ZY06yl8;j!x(nzwFVBgBZ$hT{;v0-iR!Y0+y&HH*05HoPXx-iME&l+-W8RDV$`J!Jn+&)<DU_k2Iv!cu5+a4;r*tL*C`IJ_je4C@%<|MF`CE}wv7D@FEfgeApp!ysd!P_eSYSzo|NrB$yB)wkAgE3Fs<Ke1d4&SJsAl<7==K!Nc|&NsHRx%XXFbQ$(p*CCKB-b3b$VCXD$TW-nd4$SS%_O<wzR%6IsxAg|Y4EHfZ>lHF?$05~lXa|RtH}70mZ*K`a#IQ@KS3}yW4u-~PoiMZ{$=+7nQPFfp(qVe=rqO!NLaf4UVyp*1AW5tAwi^u{1hE;EtnmJa+y)OXw7J!iVoj<s8>EF+MoZH&XVsxa6%{*Q@{Gtd<UpSs$y@tphX!z?D^?(HaRo{WxNHOaTyAxeb~Y#)=wSY8SO!NVc|VGflYh`{khTzF#E4lAfusXY3DyIQ9GGBYl>YTa)Iney8)SlA%LGHeoxul0J>wFPWa=hfIN#wakM5$-r|MYadO{QcM*HUgg36(jou>RqDNm2oMb4UNiXn&0w)9oR)OZ}3Ng;ypvf7+7mIgdjC>&8+^WWFJ040iS4PY*8aM9<D{gHq@%#fBNeI+2-l;J-rW}r&4&aP#)w4}b!-cM!DV16$G6rtJN^%*q01WTr3BnChENr~h$PwfNAXe9S}WX+VxZY*v`Tn~!Y{)g(Ox4jK%A#2aC)7=y!ueYQ40B*gIZ<VmFMi3acp>3!LHlcW^R0mNKfb@+h5Lt8C!@!J4l*;U4H%ERzo3~M2=|ZfY0H%Xzu`OUt7{S~lGe<7MB?m8mO!5?5zieDNVWkAdHeG3?K-UwTG;I<6x^dz#ftId7d0k6z+VI7ws<=qU!F_unYVIrGqV(X%YNh<285V#g%0Iz66t$}2Y{AVLkV)*@1<*J2xJ>?eC+H|&KS4m3l@a1?i;Sh8R5@7oG))<EbqaZ7;C^sollH@ee$ntG8jpI3*_Wi)*M&tWv>s=S62FjJ_k}-IOv612$A>?^BSU2uaHz4VBunl(6X^Y7u{@PV$M=WAaAvKk^5LZcZ>E$TN?JCAdajIkh{2VxHFE#W>#^|Yk^G$cb*DjadWS|xpu@s>6wtfa*MG@Ex``Agj%M#PXWK$re*qbxhk`!4le33T0F{~EAnL1C7Of?4O2K<_>*GG8gI~yD5up)4{B<=m`rbJu$u__ADme24TaeuzXM(@GAqfOk6X}j)<;#T@p^kkR|3FQ82sLMl1w%U8$NYFCXm^2vE5wP~bIzrD!l;}lwGpEIOr=QigY-kRH=3t1nu%nvFjd9JTx^Wn?s0rTJNI`$1M*V%MjGxDH%ZqfJnr>?+p822>rhmMLbt;V*cj)n@n;)B(LQGbQ1VW%TJ_(o8zZ5ygA(pJu|>E}b2?=MQHvFKLY*Qqc_CwUEv?2bsCiEZ_A(X(q5LwNF=#G?tq8IxZfPGQX4n6%olfrRr};e)-j1dzbP<OWDA1>N%8IB^4|o6*sCF)?<qX$ta~C|He~0kwNz;yL#}ef3JXoU+@*E;>e<`jppFJhBGEkdPC=FYQh~Bqbi4-!63cF$&FGpP!WX*q5MOgbvHW*zYz(ifQaHc0@A7xRI97Q?+0cMQ=R?hE564MseHy0fhrOT$Oj<#se;(rs^AP{2svczO$sFzdaItj}sYxO4|=rIT*@=ht;j6JbfgZ4sp;-uZY>Qwhg;G_hbj*C`*oX$RY&7<k^xCM}}Ol$wh#fO119}}gk)Zbj}HtY6RMKGQw$R<rfFfY*AHsi*As}T(7%mb-g=UMccWVd5?fLn@*xZ-jhT2aJ{zbU;ht2kK(%}L!ALOP`H)VVx4ul959GXrE!To)!S4jvp>Jlua=ympY%PGe(C9-8Kmj&v5q8HuG*+Vu4q@38qn8eW3DyMs_$Z3n-&bO!ERp{HCLX1N4F&A#l0wz@qvIbN;m7kfO_Z@v0|Q9_5^^9%N&Oalwh_sTffLq#svagON3soHKXMnJ?G{O@u>o?+z0!(W}5Mlw!VX%v1ItuN<(YSf-k{F=61+U5m3Hr{fp(BxzS@pbx>EK%xYT$h*3IA6$bpWS74RT;dO9Z=fUT@tD=B_8D9$}P<K**;a%&F{g12!S-~vo7}hkTX8WHQY?UZ@`{mjZej0MNF*PV?d_!3IjyimQ96Z`u-1wh*w(F00?mC>Gh{ztwjF4zEG>gUoT2eP&h_$hwPcCs|(KM_k-PLtl%%byN-yQrQ4tPRql)Mx<w6N@tf}?*vU^Db!KT&k2_yk0D$4a+S->fs<RcBGRa`8+{>uy7P0V;Sm(T{r_L?9yzRoAsa|)TMIMOCheI9}2<J?Z_AUy(ZxHLbG9bf>0(Q|`^DgXSu=G&Zv~4?zJ=*OC42745(*e+8qhT7o`w2t^vfFTcMD>j;Uf;{BjjGeTolfRS89rbCVM+IeA0#R$j9u}z#B@=HE*<rC-j|&Zs_1oa*+4N#uJ4mB|8j{@g4az@@b5b8UZ0r<%f%CYCn;s6$~S$&@Kxm^g!H}P7;}!UNI{=p%oBA|k+tNS_18-pHk`C+t7VK=d)0RW&YYNqDe7r(ihV&}*$c_FeEL()&^iT6dRT*FEk-v#{n3%_r*;+`ATmT!zTE*TVe&=q7}|JR{5qMz_fBn(UKcQ}G1i16$FD)2Ab|UdyNF&ci}z5F8#72YDTQGz>lX~Xqz$e*kfhKWrQ?mgbWOZnQ-{QB+#B}DYTrFoMwc0d@QVUhRCtI>S9_g8-tWl)b!@SfghOj$SKiqqb^@r#S0C;FjRXj<5MglniW9--r>5}`E$x_&A@Y;)&W0qdnQ;c6jX}Fa5&ID|c3_VgO4>FFga74wtPO<OU;FhSY1p3~24wuFY5i{6l9Niv-1dz(hkrx(j_EiY@Pj{zgkyGK)dM2%iWmf)+QAmNbYn4ZcbAfhGtzfy+;{%GTRaGllG5E1B$B8o$Ui~tc&(I3wPY<{mA$FKRidfD-PVM~JB`^H-Jg3fjzq>Azb$7b(KQ5&_e2Z(6@bK)F3KUB_Gba8TrpRhTIL>Iu8{xTY9T|wCfc3QxiGG5?5OjgnP^sq?hv?|dM;L?Qe)(Jqjb?E1+el6oTipmiqSvfOvyZW%upFZsV}~21(qiqp_8gA<&SYcuETH(WNRBb=@xnHWE%`r)@OR^J44`kk~(sr^yuILjHVLci?In`8($xj4(K;=Op;35wqddC5l^~dxQAg`IS*c;)SUInaIRw7)F{FJr$~exEUWpchw!KsJdhU|^YX<C`ST=7*8jf{^LJ_DwKElVL+Nt(yj+&=KVMA<XKG_v2q`t=QG4;}fDI9`PsWdafyi4#H!=JcwG1vnM9@Egkok=6)ddA=Tj};2nhpY&qc*i}&hY~T`~mOT)C&gWA0y3bgIaV*2#=|XhsJW*EaVV*(Hp5TCvciaB31ZXWx&9HGLlL-m15Ke<-yy%XED>QiMmNLBs}x>Le74+0^j?VVhtvWfF1Vxfo}|^(|%UHJ1DdHwb;x<1wtZtsbXLHc1bo&!6a?muh+3AHb{%r+cg@Qz1?*CjkIiA@SF)7NaE4a#C63N+W|o^J`Rt97h*y_c7#MY3acE3L5G8U{KZ}ttdcl|#g%=P8O4#)r1%l2{HXjCq*4T(gozgt+9LtyyfR-eci-)${5?ChWs%-sOTi*~9#G0ZM0x6@^t?r|LKV_oPAT-JE1lTa&~iWxRu&mk$dyQP87;Up@82fIT>sWfBPPP&<@pW@mRFxv@<vxf?JHDIyXistqp0u(*32TG|Ax)42EtCt@M6*WeMDmwV5o*4HZz$RRZiz@`*~%7Kp{)khY^NI{tpxk+BY_))PV#PhYRCJVfjNO;Oy8IJB8RmF)C8p+*fd684so<#|2d%hGRyGQ{@qhqYaS@2-xV1VUOnNoVE5-UznTqei8!#hd;})={lZV=x~?XyCkVUSjkF~Br*~fM;nVf3pQnF2R@lW7A^^V4By^IzyNnz3B6SLtD6DX8llL3Or%9>3ebY&Io{C60H`(3aLF`}X);7{7);cfHJh=nzo|pL__rztA;)BM1l6NLaXON2LnFMU#h@gd_!ocDoXoY-6^h}t5!~o7Nmzo5&_LSnuBR^utt}_M%LqRbHtQ~XXn>zdNgIPOP(Ha*`4YlWa1V`GZ6mbdY+1=~Y1y(ibCAwJZ}U%zTGxVh^pHflBX)X=Ga54_L=A&NM%KxSfnv+1W+o5FKuDw<itg?8%Km^g8Ydcyi9B;oJ{q5skdck=SOZmA9&1{j@DCyGaOh>q)T{eVuZOaw?QOe#+eN7&*JOKrTzKBaNE7td>&lf$9TLKSKivtp-0q5UpxM5#OR6Bal)HxS@S5K;_^`2*;-0I#Hs`=BPjhSYpGO%=@XLrb)lrlXf4u?vBe$J-PZ5lp$E;XxN9Tb+X8)l4Bxo|c;oYQSbUblR4WA~B)ZRvCq<xT_aSyYl56v{@2rX~L>cXmglZrt7fjYe?$#X78`Da7jtLfDJOfm9rgF15)l!fxu3|JHZNP8KWtJWp!b=8!zUIikT2s5mYgOCK(CM%m?8VOKe6(1Z&L~=|E03XmA@xKl8QhevdDc~LZ687AwFx0qcn=Z;_Ygm`G7@dte*YF4cD1*UE2QBl53rgr?QN-6Sk6S{d_K?giAtlC(W&SZsYKm7C`HhmnCq>b?msxddSDX!zCvtU*%3j315hfGtxNwvb1(IuWiZq0FL?y{%^~lg(w1-=eIt7Y$VA@vCcN}HNTP1a}`=G1My&pETJ84{v^91GMbT3U|tf>SD7F&}VT&d<g{z4qL^Ye`#(M{%po@~QP!R#`q5blhAK-jZTJb&I6MM@-?F5J{w?t=a@25THpUGD8bJs9u~ppcK4Q}t0|HBG7UcOD`DYhUfj2G-N6Z@w9ag^UESeWr|<y{Hd)J<Y2fB=rY@F?J95H>OL{802Sm4eqPa@48m$-bsnXu^VOV%|A|9gCdADP;mHxGt5s$3ya+Y{FB!QI?wO|`F*$7#+362rbQfZg9}<;saS7c_>n*~#`dB&^;lf92`23nRljW=OpO)HF@;!<A<<!Yr6J7bdzr*8n2=#s+A>d_DA_AQp}=%WWsr8>gOR%f@Q7$+t%Ku2MAd}DpO^`?-KqW8!UK|_V2Y`<^gb9AgTOLhmM*9Ar~VacbOz<eSt8(=4w=*pWrYL?ocmH&4p(dxOXq!e48AHoM0W;?D!PkLnEqY}8_WNc*D)v{r+rMxvC14qvtJ5i#nb~?^@Wl!=ZDta5TIH#cAMpgNmulUA;xhV&{_`O>d(*^0n@(*WXB<}iJB)g_Us}J-=<>-CNeww2tK0#?B?I)N`xcWT7izZa|nK~Zbq?y@wAw(x6>9tb-(&BXjt7B-Z(g{8?Z~8=aFL*6r3*638oS3qM7D*nbRm|tczg*6ycrbj#d`|7~=OpBCPSxB|0X{+ZfUCF+WUOkN~sl(rE*!pNH6x>RM!G0(Z(pr!mYTEs7*VnB~Q=`wZO2!;!z8VOoV<MChe9=NCr;;#`1#4btpf^u%sqn(V5p9lNw%;jp7~kp<9|c9<MVeO(P=0A2SRs5&T(2K%UOoY;@z#LUgveeE{)Jl3N-%^%r*#^o2f@!BY4)}j_PkEnQsst53>RjuYYH>-;><$7t9U|hyVFxM&wqj@I+#qD@>FwyYo?wHdC`ei&gL7v4yyy79XMivHOb^PQxP^tcG2WUuVDyf49m51{C6L>o@ZU|5jp9CS1jyYki_X3Pzwpz-j5MZkuWuWi!-5`m+w)0o3ZeobV+L4P#voJ*kH!}vRkJvR?!yF)R4kCm>5;_?Q0^u6E94WAqS}6cWqN9yO1;f{(V>32!V?uIQZZU$`E?Q68&jVw`+KI0)jaOq*BjLkKnAwKfUA%4zeJ9zCdlxXbFII9-(%iv=A(s^&$PAvOU1y#_zZ#?|mpCL<0|T^Q->gI>KQ?`=9E9UZ;*A2V4>H=ekGCapz|xYZw~8uUVCJc<U6fhbi&9-uRrM+%v+fLk#Rd*HO<q4*<U-jXW`SFg@Pe#9QhI$g)6CZwz1S$|BMDsqQy_+T4oPn8hO|V|JhJN|gL7HA)TFR&yE(K(CFKQ{-0ul8hRZdFDZN*7Ew(hSxT{)Hn+lEO2*gPPfD`3IC=eq?2$c*(Q5G`HXR-x+IKvx>Bm;0cHZqbPD_fKaP%8qtDZ=pAocag1c@mD%KyeJgH0NR6KByQQSrQJN{oi(z4d6JMbSup$NFA5HwGv}i;9MqUOh_)MSUP5EkR!0b@ygN#4!-6uAstn6*{+-!Pm_X6*O!%+;(yiTU|~9JozDeB#I-cSRYxf_k;ZO*MLrx9NuiPcdm9{KF;m<o`Er2Lr4?2dPP6)5L73d-pUY-Qeo{7<CzZ6QA?Yb<$3KOOM*?B#fjecLX*elO;PufO6P@(*@gpFT#zyQHqD95e)dIk6YUlg3YrVFGb9#20i^~nnU%#BW3V2TkcgMDl4-D9=uj`sA8xS9Or<VDv-oSBqW+5AGlK8LV??%%wR>`X~M3-!>pP$WY?K<B6#ShT&>f@o>w!nhD&v``$IL|@s6U-R#5*}XWyt=#azR6MoxMBQek&YD-5A=a2D6k{X(k)TmU3h(ekUTff1+8hMM+&6kAjS=CGBJuA;{ZMxE#E6i4Fb*Fl&+!_ns}GKvW7WRGol1<wVSaz4qZI-!zu&~2b8A!{J9DJt4bt<-H8bk1!V?l%+(9%$%$LXlf`_OOy(-T2^-F?@Xc(LGNvNAny8NM$9N+4qbu3>=`F>Kuw>MJqVnEG@4W13h_KQ#j1%Q4!im<N-`DL`la*>9^QkL&wlBr+1z+JNig^aX;dsfEaX$IiZaGpKlm-C+ekPwERst$yKpHoa7=;JjJaX6jEPm03(p9A{#Jgq8#C(<VqJqFN+k+yX?ue2g?8BYaFa{)b=X|>6qh_(vdk|m+Ev6H*9~W-S!m~}lNB2}=14+*o4`?PKqi1`Ej+B5<@74V@JL7R^&l+(Nk8}?aqO&4b2u|3EgV7TP!emg8eGX@$K#=c6cYcwACDu82inYVLAt83?e9y!11yZ!GEaWz7e%%six<mo!8zFmBPBM#oc&-5t7)`Gi4hT1AHOxh^x{%_VhE-yRTvb~stk?%4#7|5aVW9?!&Y5G#C({-EGx_YY|82t|7aw0|Wqk~_?xmJvacNY|Zgzua4QH-c^qq%oTF1{|%5K;eSU_NFCBfZW>4FdKZZg^K283Qw)?h;Ga55qfoe?(oCpG<dz7FQFKN;D?7zObw&%sp4Ft=PN=53$LKSo;tSRy8T$j&+X0;{ss2FAR%%pz|~=j<EZDvpKA2Fj(PYF!=b{b8fH>nP%TEpz-z0jhKy6f`h%(g8pLoE$`>4uim9tRpnl{q8@&=*v`fxm{2D_ugCPXO~i@lu}BvB$buHi5C&9EHFL+AOR`??#mC1kb4M13xpv5zje8-k}u;3of44c`SYMi!i<;Fpm5;8frA<W0>WG@ARiwfA8oaO5^$eDI)Y#y9nD%xLjwW%_|RY=A0iJt*k8~KuM7h<48~Cy0VWu=N&-|uCQL|Xg8<hU2csyM4H!p}T%b7c08t`9Q2qJ-Q@8!BPKU(7@q|1M(`Ia%rUBH}$@_Wz_`2E8^Q)7gqWdnwNHwzfzce&m14y*DG&m$0O4NM#MoGDqY}@HQb@TbULjD$cob8D0CbRbQ7V@)^vJ_K2<b;aXV=fB2zMJa;^KyZy{EC&8^fw6>*<>wy3GQyTZlfUY{I<B|Gx~CTI)#1NA2f`B$h?kJo#a^GN|5eL{jacppPy#XCCfh#{Vq>1f_{P^=x}=*KF$y1rhV)zBR!pg?D3KWPe<BJEG)FVWr9!LwsyB)#@oJI*WbV7MsmvDQ|lgt;O=fr_{wz^WZw6LQ7K5!wiefnx%p10>{8v6-vl|Asy?QCAA-#GJ<N#THfKzxI(9O2jr~{|H;xAg9ojG@PWkKPI9bMUTW@0?&I|iXrbKK+phpbccQDZF?hgOl8}`Fgyf`;ZDi3}L_M2ZoLAJSgk<d`}OMQbMNtP|Zttl+Oa;k+E?!SHfyZ*0Fpyxtu^kq!dWDYWWP+#M956W`~tPPb>#!F3BO<b94*6(aEk%+m(;Mmb!?uVTb`cntv&ol2c#KH3r^wD#0nw;y4&dd|9uD7@QqfmEiL*9KX76^I>@&ujpv+M*#E<Mt}X^Im=Zie3T`|sGoQU|^Z!nOgn)X`__jxa#ivR~bpda}frjOeftu?VRV(+G+&2OI9+GD$CTmn4a&hu7(DG7SIrO)ss3GCettjOt}5^fz*=t9tiy{8r~e=oe1U^;&M_Og+!L=`UHgy?v1r3$1O`aZ#MiDTJKUlH|4{?tQqA6eTF)=%<J^UQbB8Igqx^d9>xrfvnxu+FDhQ<vc3QQ)SAQqae(IF!fj`C+(<G?MzCd_cBmFQAfLc>NY2O9P8}|`};rNV{7Z{^LQV8u>YTPU$3>P+R(frv6IC(^OAF7HVO0WT~3JV$uhAJ;!ZwDJP{Oezk7xZEA{4k@AfNfS0T*!-t*O`|L<>eUAOo?f0;{|W9a$qbl+b!t{GMn{-<Y*sk}-cLx`8Fv2>jad11_eg^LLQ5*!g1A}=r}*h6WU28;%aB0_}XI3|>072gq*86%FvROP~Cs9@1J1u85QDMnO<KmZdX8Wu5DTpR-=BOo%Uj3eP0`7ok3E{>x{DhL>;jI*Ip!O4-43hcuIipmQ~ro%cOj{<cTL}0)Ga*myj1`rk;2<hOE9vIl<?Pr1zbmfncBw3<<BJ5|~vZc2v+x>o|2jf;ACv#TfIw5l#$-BG1+V7dgkM5;^9<*=!QMdkn;j;68YVy;~Z1uC7zQx~}qkZ<Zs=I1$@5biqY4)ze?CzE#7u`v8xvr}IRc&A0DRQo1_iyL4Y2=JMJbb5I2Q9%EC7Tu>+&THbd0-R=KmzM7)Nr@KaUgZ?jd8ZSa}VE#2@QEE4TZ62=@|1#I=za^%P~{X|F-7J5e%C5>~9;NEW&gcj#jMHwmLp55_BXJVE_;i4T|L9a6A^0PsLDs0I`bkGZIV^L1Lk%M^==##gjdN*VSr#l?fay`eIV73o{)*XLbrlB7JqTX@*TrZ_|^sPEI<ax5WSABZBxK;a-ps|MrJG9ll(zHj-DU@xlT8<i}|*13!u6$ETc*Z%6@hFtw4Y#lx#B-wzG3$-)D*IK9fVCTv>Bdx1Svf&^~Mp{|8pLgQ&ojtiVTNxC6GzjfzL%~<H8n)Vnz-S?EXYnFGURM?iS>4}a3>}Gp_+_N;xe@mca#F?T(gencCPduyWhM*V|HSg*X3rP4}0ZAiJurNBt?{vH3`f_sF2(_vlU)+ZY?fNrkWiFN63;O$<j!|~>vfAcaxgt5c)9-dIb+gnN%gWSyF>s8Q>>>+J{@0E28TVn!eHw6mlIa~*ZJPoFL1LNdUB8ee8Vt=J`(&0PfyOsk>(MIW{k~(q+f9M^@rVhJILqi%8%SYmWvA8;EI^F{gU|0zwtqXFS6qPDSz)@>`~Z)uwhH+b!Dl&Uzw0R5+t(vj|857PeOdIiYH%%kACjMD$^LC(NXo##Kpz6%h8jeGq%?@Ue2sb8|8Q{6PWY?jikPRIGtC9uZQullWj{86hIVwaY>y{+CpH7h3jR*oQ%MLpk6IyG!MTd~0tO=dH{9CVQPVXqLf&+#Xy4$vb@1BesJ%qZ{ViNpxf_-h&CV@d{$6>g>}Zgv?cX4R22jGeQu+PvN1!~=jGKvod2ZPqSP4*u2D59&RhwAu8eDDDyd;iuR<WTEV4OPz7w3bnP^U1VM~b1c6}W%66No|&+qlQnauAYSxrv~x(@pX9B0&KSn=&FAZjefhZB~j&YcKHLGyS?@#Gc`CkJAOSbcfku8siaaI~d3WSEzfwsBvIu_%2K=u5u+%VRo7%I9!~Bv#<kTC%Nn>)a5ka*N4BVziLlOIaF)_*KZ>e8V10{!m&JZQY*Ih);<W1$>dRLPYoi~^LXj}H1cT8-b2BT*iDiB6&rUw19B&C`S{jc+3~j@pQeZ$oVss@HjCprV_rl_&;~zU?lHE|@Vno0Ve<t_Y(L_~h?N^DP#1uMR#L+5q4a4f8R338(O%4@u7}(MGOV!p(!D%8WZcT0776#x;OBV5J9ZjGw`aR7Fj%<2q@H0?K;1Uin%CS(daU{^*_E6=BSS%Sg2c)@(%#WUqqpo`94tvuV0SZ!bSqQ+86F3YrpmX8ERh^Y$inu%lHB0u8dk8yCcyi`q#Rl77ohgI;Geq{J2>2i_*Sjy4V-cA{;L2;f@>y4U4R#JOf($x*yAl=Rgu*IF6kkn(dm~&l`%g2b(5Gp30K@83q%Fimpx)IhQ+$rvHmsbfWr6hrs@90uI?}9@+LNq%c8|9EYx`03ue4yEfcnFR~e^kp|9@jHb2$LEEJt{mR7TGTG)Y!)c}PL4=&j4Gr|n2Tiq~)o7eG<+sp<gdSuZCAj*J);K(%zAI&373&O}%je}}c!76E%h~+3Ha%JoxH(`tBn{ME{GUC!sque){L?;hdLMbW=@JHw_e~FPR2F_wkq0#6+6%K^mokQR#e~$>?@qITfbJH%H6{{}?^;R#6+|^=Amk`GC*5O^}%`^e_{EF+Xnu*H=%Ea{=&{{kQG_9D-L7wfLQ{7B2X<UgzHJAYeho3{I)P5ahKZWexP3FYQ0M<pCJb|Fc<wlSb)E%`>ABJZli<!3ml_$Ee8{<@V93xGDP{-_TpNR~kK(gYtBF(u_#8BkLh>OSmPEIB8iZcx9-((hekwk-zR&_g}<;Fc`fd~Ip`x`_eiq-B)L!{b0E#1``_OU@%AO1+8WT%#{Ch|aV)X2n*y!@H_?6Z26Oprv~C$K9~W3crLK0IF?=YYkYWaxd#P2oW^Laf{(Ab8ghaIL(Bncr`1iC2U#Sf;wLKmk5sxwn8@T*-bzVMEpsQ!u>&tHBZi*``N%?Z58PQ@1Wi8f<?SK;|NUE#H{v%vj^0A;Io0(Ib&v$RKSS$;=zNNF{SUGS*oIj&SMiKY|AB9GZLc9X)5b_6q2HrNyRub3oKlK4Hhe1HmtvCm*S`Jku@Ir$T^WD%i}T!tdtL2_KmFLq=Ka>+{tw4;Av-6Dj$SE)W@BC_5WM2Lg+&=2ImyN=6EyQ)|wLtx|Itk};6K?dFMXvu)&wudiF;j7I=|5WFF8#X0K=jD!BV0dHtb2R*vtq55@rcW;U+HwMh2fBypi#=GzvZEB`)+sx%%f^Xon%RMCbCQvBBK)fJp!p*uTb)htN;&;VsMtWilMz7VUTh=+w*xRlPj1l6t6u2Cjc}t`DelRj^O_q!m^iDP~?$tHyM_P%TT*K7zZR9v^Ez#FZu42|5KP;(m*qv&{K$-3{v=hHuYjFVK2QbgVX6dCr9?fS@W4up<rj5Hb=2UI9ZZ6d)xX!jP)DAYY7DSW~!OGZuAIi(R*dJ5UB65m2`~Gs=98<WoLO+h+$d6NQzb*%i&#0wq**<Ci%DbC?FYE|*pI)3r7=3ZReDMdXAQugq(&F@gu<&4H^vUExbJQR_vG*%F;egiu>ukc(iaIoy+9WmB8RpWwjO3u;BbX<WJ96=0*fKWPhEn0+9b??{QV<@X7vBiz_tiLkfbw;VM`Ph<VV6rW5v8Bwzf6-g9BXWu_K5U}-iWi%T0oUekjw=8Qgz`$Zy|ks69e9L2Pw*T?b*Q>WMkQbIWJ+Q#e6kPOqj)A#<IK}+A2hY_=(3N$wH^T5BsT<Q}?9eo`yN9#`A$|h84w|s5FG%xZ@FageK+5irrE6WbpI@bWvJFt`yMPikhJ*cYHQ*%$oSP;);cP&c922vSV?f_GM{30g1(0BcuewurvjqjM)ph0f5OM;BLl4;Xzq8XuRWcdp8_Ah2ESv<e&Q$TJ)8I&52Mp6yeS5sIv&$%>C^W@b=d!$H<AZ%faYLCf?sB1mKd9t!}C4?=TtckLEYmr8B5)vvP@gh{0RjmD~|t(r3kcnZpKToQc7xFuk-zeXq8IV^_mmsp`V6>!-sa!;F`mu|!^f-3UCbECWukS_C<Zxop6UpI=4TMI%|aY;$5~5$~`esz}QXl+?`^r#HbsQ?cqc8J)$J!8t^}hG*6pL5o&o5%{JD%c;DHwLGlN^71k{c%3IERqVnj;-)k9O%W`6GI_-y=Yg)ryRwhm$O@A=hYR_OiW|gZ<1#1<3Q~H=$}-RWf(q*p$)YenGbm;8!7az@v7|wTIh>)H&#90#p6J~hPE;yyvz>4jj3tNd=H$yYM~D<LLq+{)TE8M*pX;TkSb_;+Ja7wcx*_C&i`5EqCNgH)wHY@-6o&VMI{Bmt+%jm4cA0>XwaMdh{n!Hd7#u!Kx)WZ?2OOAY__+iKCjp3Vga~lvPjRbe5YaddHd|5iV5^>Erf7BMQ4fYiqja<PMB7bWU}nJk<;<pt=_uq5xHk|0;g<QxARL;}+*u8N2UUP&8+wT}C+HuQ+jMmU5JNH0w7NHmR-(+4B_rV~sX{Ftz}bSo){3Wq7MP2F9_@M6Z_5#oYw^nIHXsc|=-z3b{J!fhs)3O(lh3G=_6Ok22`iw%v1>qxdzvRJ2F}y`JzKmkh)dnBp{<{BDx^GB0(3w?Jw&+S&CPWcoRIfDgpm1&+i^mlX^%RIa$E3b+2H^eQ@GNJ`Vb>iV6{RcsM(~CdI{l280?XF^y4*84&T59Max<X1!#R!PW}WV>@d8v)r}}E_cyp{dd67I9h0t0B_&}%4ldd00Sk>>eY&@X0JTvr0pTBB;tcpD$Le)9nV1>LepH~ahiP!922?a}u)YZNKV`tR^K3;%v<>|~_b8Gjj3&4lS|nnF^j7cDCW8S7%5D+lrmem=pZ(zRwb^F?AxBKSfEkoo8(7{nhnvGJ?ApDu?I&3wfkCGi5D#-+U_^#O{Br@5&?#cGjhko7a{I{1TKPbxC4Rb?_VgF=#9*SnZKLfFZrDW99}EhB+hNtbT69)&OhD2r@Y%b?&2@}F7sv3y7jkO9^I^sMD^LsU&yt`$=-l1tnT0D|dLsmK<{qJ!N=~Z$t>-@5zz7yt=dXFKT;m<Snb~C?GyhEtu&w;4G|a}1LF@mrzM%dk>2?34MEug~v526?hds<ml;b^@lNeqgL-kv~1o0MVPulN{VThw#1|)~*4T|my!E1m7!ZlTPG?0kjhW<u?e}dfV0UMJ8wu-v1r@-&X5U#u9Q!)_dUdvTLTjkwqhpWgfvb945t3G*&4$q%dlz}-11!rAB{ueCHY_#iWF_{vp2tl1?#;$2Anny$^n-??yY}0F<y8Mex4J>ixJ{>LTJ#^s?7X$qaP^WNY%o?OLsYNRJ^d)kMD<ozz7`tfopk<?TCp0P7G70hDvZjUE-u1H1L2CMC-VbIIn?GDyoiy{*WcDoN=(JhQt6ZOV*Y-KH;C@nN+*a2R>1P#T@%50&?t21Im@=kuq$J^ccl#MlV3|V&oyF}0s``9D61m5niSI~)73+bZ(AVS&+jw!}_}xt!@_1J7%bO+Rs(^-&i)r!)k>}EReo_v%7K#00n^BEoY=J8!&LfVKbk5^hgx5N=Fh9D22&$JA_ZoO&*Ek%5f76XyWXOz$QbI3(JqpktIX}0Wnt_%WH9#xSj;#snhPXU`7&=Ep0`_K=vX=ML;d9oAwGiPsp?GiQMu_L-pE5p@W9wx32@%qltb%@_MW_fzWca^N_S?{BeqK2wlc)S`{wo2nN{BH}wk@MdZ__eFpl!<{Qv7R&39zH>RU==;8R~7p8O4Qy-;(npEv!DfBMdtBQx4~H(cRWEQr0Z#;nmQ&of}`6gb||H_8lRT5IPbh*|ibIM@OvjjiQQ~`})XH4M9c1QI5nLzhQhZyEQlP6&r=lMv%}o3q*yH!}>;bH3)oAd~^gM<kTWE|K!AwG2tX@9<I-=;wVst>pAYjKJ{J`1M?l>f*khhknpI;5;va_ku@UGtuoW_myAa|WLMGH{grc~QBV)BB|_5CnzF$}vBq9t=uUj<pNcV_JjlcG!&>V)r@*Mop!5H*IBkl)$L{Iptxr}@ep@oYbRRzBgODj0Tc9dk<DVbNlT}=TPjm&;c2Ex!j4;i&vpm`WtDpHAhOrzES0HskX3PTe#3UU!XSt*dUSl#<>}8igz2nF{B)JWfF1M#(_5j}iCa)ws;SG2*bV2IzN6nVhD}7oR&-e+tKbdmLyx1oQin_6PuZcxAzV$Y(+ayH*Tgd!XRR|{k=!lw14?csjc)7@nbCbOm8jgXBY=_s8Gov&F-#{psSyY^P-eA)1Um4HSFwIQxUPofA*sh9y%V5eG2>ql|vZv3c*)O60mY$N#>De9aA`NZ9sLMN74KUR+uQ|PVKAp_r8}D-(V}T(Q-x9X?L-%oD@v7t{rs9pJh(Ly`-su_NUMmy$jlJIjK1ctYRoH+f6z61fN~rkbLtk8+hfh_2@#qnrWt~tNU&>?g(fTFz<RH8^zoM=Y1owU-&S1wETr+ns+8O)4RA`pn{zFW*=aUZoaxc(~nN#!{#Z&a|R;)DwG%lm;*^-n;^;<gJD;aU?U6owlBY*{^P2<T2L5`z2Ufva)xR#bM+iV5%p3;mjZ3=BuyRo%xVlE~=iBS-saC$*TDsZeNoffXIdqm?FQZ9SL<jhjc)wpxx+Bb7yY8{`8#}qBHtcJ{;t~5;Bw@-giq6a3Z(Q_1QXyR#*50K1&xVcnB9y5$^vd(n(2M=I)7l%qg_!F+RuK+2Q2a^s&`gxEBJAQA&24p<li`T)eW!l<EG1(#cQm6YndfPAw@XD5m(2RgHXA*Pp>v#GzV1JlS$QTeD-)I?)_Rn`|IRqEN|E(1NV2N^FF>1z5=f!BoDO!Q)$Taq{3ly0xsR^PJq|R4EQ9BMPc+zkeoX84;kGWOsdGGq*!{LJ$zWQZ;9_(?hnH!5-mc3im#;EgFadt7Fm7{O-Qp_^8{OCM%4$R5JFzcB|{=<v>6Kk@4{$Wv9^l>3c&GjvtUu&xNP|*haaDkR!6YT9JUjKI^B>$hcL3wiLd7)&DbFPBEmhjzaQyD2z1qES655VSp3*?c#D*`>5C)KU}2Vm*BdTHg0l5y=;LS%lf%DIlOeqhN@w7+Ns?;pIqtCf31&@i+!)DjV%SLnX58%}rKPGpN6LhRifZg)ye)K|k<7bKmY0UjRl$ROt;&k-gE?X-VbaLd_~N-W|k-!0Q23C$73QjU`=&yDsOHp>TuMmEKQ>2SqW$xw2)cmDlcTWSKcI)rS`E3hGB^Z_aJ-XN+N{!>l+Tl7QEg*!_Gw!M3lnc$r7k#?$pFuV0NS7Bq+KDJJ5KQ0i7HGd9kieGSDQJjxjPPOWom;P{rYji=dp;P*}*xqhLDNfRAJ%mEN<*tLAa*a_E1JHUK&*$`!$!e`$B~ucOLUdUPVo=RZA`_%O1}7Mh8zx)5#Uj>ARs2h}X`1b1*K^JN9x8J&7<R+00fWqEcZ&Qo{nMo_0Oob<cI+gF9B&DWC2$`^$%g8EaQkf~POx^<!m~sc_3Sx`EC)~GhD(cbc`1}rn%jx^h%&Ocb7rftWQrbK02E)fNm)Sq>W|LQ_1d$*s)fsm363*`24|+wY)g{4ay#6hMdi~T@Eov6lC@?yP2)5Xm0a+-W|%l6XKr^Ily8#_r@qD<NjWJnn|_na_koj7(pEmCxFUvahGt?2kuKz$c<<Q}mpA0AZGjWo)l((8)4tygBG0_UGAL0>PI*hV^|?@(Z#4Lm)397KEK<+t9qX2$mhWo$-FOL*X8hz?QXA3xAO<v>qx{I;1(%i_bvGbAa{sg=$pa+Q#s3JL07=MM!2yz42`xQClHXBuntUEo8Aw{f5f@8IRk;5mKGM~jA19$G6|1dAR~lrkZx=WA$oHE+8Ml-PS>?*=$bQjBh@>JN8cKA|1Tl|0(s0oN(q4z~7!SKpht`yr=TRi83ZjH`T`Ser+zX;H){15%rfwEnx{^_)n(0A&*667?nkJUF0%j)@z91s?(Yg?3BXfo$;a^!;f{Y_snI{-5(vb=F#h-1A*HtuJHq)WCXgQmRansZgNzB#8JN*81JP+b(9RLoF7t)cJ5+h~@u~8~um!NRyrwK+c6u2s*OMqt@T=XpKCch_j)BW+}EhX{yIU&SUr9HETWF0y+4#?uL0wCN69TUaKY+8_)purTmMv_tn8%QgfQB_;$tTp~I!MeHEywa4tePNL#&37jtx@w5>3O10MFoH8=CO;!OvofUwQo8$17+`?fb_Ns!0qFMZ%_g4Qm!I^Te$uw5%|NTT@s86=zoc;vyQH#I-pQ~XIbjlp^HoCt)eSJJ5Rx_AhICUG30)50U!cE0))>EM(n2y^t}{V8MbM3xteL8l0z}P}&7d~mRk=W__bgs=M~N>x0Tsp?C>W;>9Tua>0$nZ65wD?X(Q;Q1v$eo*Kiof}kOHJ;A3e?`tc#nJ7yQ2z07wCF9nwiKOeYN!0g&ib<&i6g_qdOLR1M?kn2b56g5qiZ@?Uo7DO$?K)0RX>%evAHb#sE%B`v>QVlN>L%+Y5^uM95`ypBvYytJUIc=g?t7kohMkf?%8gP7_`G<Z~k>yVgjsS?sJeytAB1lb~Ev{APIv8&nwTU8@ivwAnIE6}72Id_1rDWwRHJ!ytBDxpqUVJ9PRiKn5kug@usplZk?cA}V}24Wf34A&H47d#jyy3z^yhLL+wuMWuyD0NQU_)tqO=e6wxSpl|7196G7!JM-wk27G%HE$iunF|^-c&=I4-BA8{{tZx;lhC$2;q&y0*eFRsH>SEqboJ7M3=@p$Dvh9ae&6${iT&N)lULn&qS9vkKqnnHLvcSp3)Mmat5J#rorE*1s`~=*Q3}7etc3komwd>>WXnnMX~ZC@b3LM+83cNhtMxc`3$qlM>E1aaL+%T<|G@5dIzfy|A)!*!?Ts=OJ2N}7D}$}8|NE@t(wFs@!Ab+F#)TqBj<kJ-D6q5-R*Agf&cyPmb*efKpCTZ&WeQGkXp}lli7_I^MVgI>1jHFb!kUPd&b)$GIWTSXTPZ-p*Q|#Gfdo_wUX8%yQ5rgKVl18IBLjdmJp349Z@6E-4A!<Rn;<9<^&Uzs^~YSr4>tCTprgVEw>KN5vRDww->R8#4fpN`8mo$Bks;jBK>1(g3iEp=hEBb;&`8?Q!pii&p!2+i=VHF?PsCCaOCIs5T{fr@+RGO~guZn<ixOn%z;g0HVt$lg2uz&eq<Im>zDRq5Z_znB*;5e}0c)jsu|l;Ux-0L@ln_(*!C=)q{a7?0W3&li?Cf&MCItZZdOYi>6?R6RFc02xjuNPnICuXRB8F9^Qy}kKHm9(&n>JO`G+Oi~&7gQEMl<kz4g0B47>=!0^}lL=0E%SvAU&H^DDkj%r%YSjW2hvHL#6V`(%9*LL=KVG9oh}~8m@PtptbT_p`g1b#d>Y0DMHHyhJ4}Q1MOH|z3RBK-67EZlAA<5;TMIci2CJb?0h$2W0{J!7xvvYjkN=go(2TkO^B@hEKuxK!A1&0;E$d6$5trF-sW(Wg7F^?jVhg*@Eu=KY+8ziVkvX&)mJi489DjO_wbhNLzvat-3u*32;fB|^a{4FViX6Qq(_t0s|l|a?5s+_XgusL+||$?FQ;lCq2(G`6IiW%E!&(>^Q9)@8WfEi?tNB4;9`SN!MM``ou?C~NR|oR<afm4p5e_UY|)!#<1Ov+L_nSIWXU$kCD<;odhQYvP#5T=#6SPvgTZ)-UBCTB7l5jY5H%z!0k0~RLxp{li?Cx>@(YykVzLqIsxmLdWs9p4h~mLpRkV4l!zp@JdZRR<6U=KL8@lxPS0eyQ{HajBR}y4Ff~n;F=NpK;_hd7bmHBm1sjA8v(i;GaiHSv*L0I95vs#9tqrfMUqC%CSG1jWi3(@`)d|EP8Dsa*uNE`ViDJl>sk)!O;qK4NS?pvlKxXwTiL%uPN4exA|M+7O1fMWxzKSi<&rHODkl;#SzMO;BtPIlEG*8-4fd<g)k`~X_m1#5LHN~~g!k`0Hv$(9!wYa6fSjx>rn9Jq>dOYX^9B5DPvs;XLHpT~g+hIk-I_^dH?o(=LD0TnS!9EnW@oZ4}15PPpiJBHZ<NLnE-qe49#o9W^KA|(dQoPz)=)3)4M<=mMCYlE&RXY01rH@B>1PP$vI44%^G!$5ZdRV7`A(;8h)TI}(LDpgS&=PdjQSVm80lCN3e2#Mpan04fh)Aw~3l;N*=8=p{se+Mr#sx3r@Pu9w=5Y*yeq;tNp3&EdU$BFoat&`L*Ba=0pNa{tdt#|mE5&U`9=H!%-goyzI*blRHSlFHR?|R`AamNN?HO8{e2)D~Hq;|nZb+;OJirUg!n)XSX9#c8pMro0bIX<qbniHFFGQPfUz$N%4?~pg-K7~b5Iaj|s!;|6nmsR#Jb6N+2+gK&{liS)iX>JG)c{O8lo1rm2#S>>l50E5C#kC6Q{e~cBHgbUR?XZaoJ?4G!r$W?v2b!<4z$;9Q*j#mc1Gg!l#Ajw&mr->!X}M8X8X3l2$#cpi46&WYAenzSBagiW2nP+}_nyq9dJzZyEn|5P)zu~?Ye?p97Png)-+1U;ze1gL2(`KB*qfK-X!!(=86phjd90DflAg}kc*`Yer4b8bqLg!EL3gw5;mv}?u4p&YW(HbA-{$pJt^R@rRnWBiL*u8EgmC~+0dj>lge=D-lllSzCQ3pgGS0ezu2>1z#cN>mxk*ol&X6Kz&i__+a-lmDqW?J=x$KARj`Av{&3za37$KUUuyn%-1M#xoJR~LU$lD$rmdK|anKMl-8M*$H%j}zHcI5(Prb_rbW&al<#UQ%HD=GvGs*C`36_6P1O-*uq^$w9`I()JCoi+?cNDw|&Vb(%U2irH2sDOa6<%k(JH|%3oG&f|at2#0_+!D+U^^|vHkp5D|5_4^{55{e?{fryS<Y{q%c!)Exl8@O2l9++TwNN;R89?(u7(Ei-?12PFB1#(gFb2hcFH;r1zYuvU7W)1Iwj6-~b^w&fDLa+F{czTJXOM4peS-6gX~=LYKK4Blu<QH~-BF~6HXE#m-!1OwNaOw9_Ad(U{flLZSk>MaP0q@w2;o}d=X|?QWHGUd<`jSi{_{$61vL^4w<Z5XaqiGXnCxx0Go4zx4x9CuB9)vp?}F6&qGsagV{D~v<R!N!`h~?P<Vu;k9WWxhx*)H|yRHON5bE|4Fz|^g1UaOUSI0^G=@3caLZ@l_3C!@-G(}TQf7aD(Z#AZCPnZZ_`W0GF#&D!D3=K^(3vwuZhwldbqCH{*0r?lPU63lADLZiO(9T6^Wa6A)DtRAE?1=;-lJBKDsAWHL?#+vnKtN#8p~P%$LD}G>uCG<Edhhjd%}~q4uKqhSD08~6g0WTW=y~vzTc(o2&|x4@g;kN8CbDK}=&?$*?6NNBxK=&pdd=i&E%~qxHjz?Gz$H8YfHm~qW`z%i8yY%$b+43sV~jlE$4u;<=|gC{YjCYUk{jMdTA(Y!|KpT(YmZ&Ansv^Me{D@#&R9@L8S7g7aAny5YwYD|F*);qPzr`1N8CeZN{7OA9}U*k(V8c6AYZvtyV9OKD|;*)CY$8x${!pwv&NfKsNFjlCRGmWH+c9@3Yo}Udf(}uy)_tt9=XC@%LrltL%M$DfJFUY236Y(vUQ<@RaA3pwU1j!eL?!7wM?%8O3;4PFY^``DREUq2iBV7(x|*qd(<9c)L=q;RMdX%^(1PVugPN8#Y+hgwKo-F&^vOV21mK^6hLkFo+6|jOIDb=$nQyTsO2!7U0NlZ%8(9wx$xTs1qqNqy4{~&kPp5<0~Y<ts-e2C8n&)l7w7?)iOx8SeyN(#Y9cYea43UN5r@@CxL+|rf^-=+!^YGBK!gseSnm*i+&l;JJl_o?)<J%Wd{INF8LTBZQv<>EQMy@;0nkj#;hH@c1Of)i<Pfi<bxq>e$R%{%>LSi;S|ae$zX4(cil*fR1h2B0PqvgiNReLWr9EW`+u~%z&=tF1o<RPi6o9IYX9z^%)$&@P1iBS9gO?cj0I{fsmJLK&%8f7Ex$9fs0{kv0(jyKf2&+x_w=xU7k-CqZ-SnW&@@OA$24)uuMcQj=S>G9pC_R*<-#U#=;UCiUhcp(8ww9DYmBB!;s!DLG!6+G_Ph?rp12qHLBj;mbAI$X()8g6o4k@-%k#{A9()QGh<Qpw63@%@^9E-jd?$_%WsM+oPlG*MU`MR|ib=^{Xi;k>gN2(7vHRJF`sfVg)mhKrBqFxoKi*+2EHuskFNvUwuwi3ya1KP$kijG&`vEGwk)Rf5UR^pFlDUX*^-A2Bq2B8q+N~@dl^N_o~RCc14jMWNV!57*<%wI1@R&Ok?iV-|fd^gedpMhlN<|#nWGL*RCBQRy@(fHFEV9t6?y$nBYfANeJM%1En{J;xKobhQqi4+{qhSHzjX)NSGALgunNhwgmoZt4=?0^V-a^id7F}LbU;u#vMRG>(OZSU8?>8Uck@mmx1GMW&x6b-K<H$rpe()^f><b<Ilg5FymBjzql>30vp558r7*VrAjWsl0YAllrXY99LiV~^TtDVZnI%{7Xv2{uT@w~%F?scf4Eew0s3&uWM!i(A%+VisMFtlIOot-yb*H(|3cmPLZxRH&T}sY;$uU=-|qqOQ`|GD~C6{D+Cl@W$gqmT36xeqg71LiH3^W)_t%AEjB|%W~hL>zU>C9PNU))v1rrzH4{PJHN9%&6r*?H1Gc(qLj;P`8<vM%cI?BCC0?zX+$hHD`y>8oHVT!;OW@F&=3{WQ}gF7#}nz~TelqRJsY*lro(}y(Mg%i<QHwz7$mauYiz(irks-)V;#*QWCNybqjn$Yp#^!~X5@8014GPD{@f53ChT|fW}QSJ;49uIqXwl7<{n@Pd37n7Jm`?aii0+!x4e@3ix9RZ9ddog6Q9B*Z?nFp;x5r^tVpO<X;vCnkz$Ysg=KS(uo|aH3p*03GZKbM+#u*9gw+CS!UQBmz|<6VEQ+G`9*F`H8Z$YN?A15<=pEjQsHN~mwl-O&mSO0ahZz_dz9z?+`o^aGz@(HiC7B{aGAR0*vMt-DD9&*mgiQhx0uuuJdf$WCV+FO3k0+~UFJgGImQ5|`xSYza6eR7iGq*~)Q=6Ne97XH+Bm$w8N0&L3YULbAG~3FF^)O<2G@9n$ZLAgrbN%?rG#=e+#Zptg!7F90tk$SSSsu^xeEUiqbiiN-5?Y&(Gzu*YseClgM%G4G8(r3@E(Z#=+O@VdH`0<?6e{CDxscUv%`%m$sj}2Zi3kMxh&-K9OYtz0%19z1snT;BH*#SktV;e$wUR4`31UgsI@jeomuWwU0JRFTFh|4Mz(I?8)qr*CMhC82?QQ{WF_hLChPBLnZCQtu{*X35hHbq()BRo220SGV{N^{pZ5s_WX(4C=pSy;iqjPujb=BIk7N@~4jbvGh6y{Y7+qYZ5mN2Y-_p=^NdGvA{56itgswXQJkIjbU(}Ht}wCr<Pt>uB`?O>sjRg$ZHtX3OnSIbgY3#zK+Y!z8nhpXlBbUds$K?e;;pl?@6m9!WZ15iqfV#CqFTClb#RQwJ3Az4$3Dk3>`LTw*t!CE!gywN6GwTVQa5<nRC{rPMbs@Dn?Fp;_u+4`DUG#)xsZO?2fi86|UH(29@A|<ks#G_G{<SNOoc4dvU9k~)CrjiH|SAtY>r_*K9YBp*p*~J9L9^kkyb+onRTP({n(m_d~Se6pIZqw@4t=4jcAOQlzveY+ST4u5??y6BE*V-WDSs}dC3-?OBvbHIeLm;kY?RrgGn`Q!4jE62_Dbclc>uzOf4YOK_mVq#=iaJKk!)hCkt=E;gPii-u+i(MYo%Xe#=@%aMeNvZ4QSJkqp#v5nbUHekqr*L&b^r;?UKq6Dioj9Jk-N2>nQq_exlpIicxA^_SHsps7r$$ps8=MSRLd&X)`xYHVJvm^9$z|zZ3+m`s*!j)8Y9t;BBNl9PA8=U>HvU|3ZPRvR#jl6@d*mEEGO>a{lj@stP`gBhIAO0dg8+gYnTF`07g=yI&z*45DHcUFdcM8$lsAVbo$ugzo%~{W#`EVAb=TQWu?Oa<(@y|lW@|P9layN_m&jCHzSSk<8$iGQ8PC&M8^e0gbDLc_?~PTC7n)}+1n|<**=*A2Mx&cV>n~~bQ$Toe9-%wdi41ZQYl}QGqN{)@*NXh^H4+tleq-AK1gslJR}kbz5PWvd0DcQF-|J|P0A5cI_J{}A!WKx<@<LE<NR;<)0=irOr~FG5f?uC9L8ViGk!lfcQ!xy56X84S#G8=^m0K6h{q))gojBKYIo{PWt89Vv2%NT@gbD*J*WKt<WA^w@|$lqcehhI-~Yww&-raK?ivVW*cgB*0m2!v;Y@$;W@djBPM?%U=1Je2kel71JLHYuOrMMt&W>`SQwSraFvg~kw?Fpuhw>-JAAFmQp#qG>a-vPmTxp|YbX?h8no&X$h}(qnJ)XwxC+(UM;~yi+_Q9;H)r`~W{=SHpMmJKGw`o9F7pujM+7cdH#RvsOy##iLVT1We(dA1i<sg5Xh(-;s7+-hv7ASxyDMboG9~2`%HWGwh3N5BPToBI3lVFeY!MRW))X&&1Tr4(7aY7R1dl~}G3AY6c5&7b?3P=cq?sEcHk@A?LY|11+kl}sm=5(*cVh_B4F<HfcVKrbQHefNjR+PA>N9dEj`R_498fj$s9iw!9k!eqs@!2W&JM8XnIG_CX7(aT7j-=gBC!OvtVN(g?d+@#3FPSNOx9s@dH*74@j}x+#{5rD3*_7KmN}h|+`0aH5`_t(D_yqluRX-a0Tl&MEAE!5cXQy-D8%{apMoQTkcIbO^#+FQBgb;Fbmxz|W_}o%<oY7;a=<Mtm`<t?)OyyGv`Jd!(rw#dKXEOEX@22chdi%?N&`ps#jsD+{yZPNamW;e5^E>T+b4p5^nKHZg^ox96fpioQ!hKW+qMfWf?AFQ$fQZO|a4r@X3avTii-upU4TVfr)u6j*9+xh0QDxnY(OSra1F^C}&?mGoFx*=|Tp>Of{lD^sg$y3t=I+L5kJi@V&pBRHtSSB9XI*h+Tx&J|_u8YRbmDHXVV{fOgU1LEkP#aaA~K`|NC~)W->*}5ntdXHRIG7?$gY#~>9h}P0Hrhe!S0Ky!Edj#TK)2%LU<mqRx9eXDEHBLS1bTroKBVGy6TcV&KEN>9IoVU4xUy5av^l?6w!KKrpLJ^3wupc*dCQ3Rmw&v#e|7{Q%#v#MG<M4%!<WCz^;<ZV4spybs3TqA#1H*h6eAiGwfwn!h8HW<H8v)O2`@9p7V2<a|^U5IRoPjRrZdnYUH+tGA@G=QZaEcVWQHu?Mg^xO;oT<%hj+G>p*suEQ;#_UD36SQ!f|7i;=B~ZZ<i)y-0g6lh&quRpZ@YI~q5`-`#K_J4<%f^uvc`Mi-zcS3)VPO4$=kYX32@Lt^}CUZ&RO*i3aMl8Td#2g6icu#nM6fst#ob*TNIP)486N{8bb5aHp0aaJh;u-8ew)!WncwWGi#18K>C*ao`bTwqM;K${tHBm1_4fXglxNXONSn>%5rU6DGAqCN(FcY#5|e9H+dr|ZWE%|)#yQ)jtWN7}1q7;eVMQa2_xBbR>BT@?wLE+gGSH?LZ19E)r1jEHsxuBfz16^T463gz=lhwtaRO#$(-yTG^oo@3WevcqIZqft#!eY%W`dZEHn#CNL8sjO95RwZE{N+6I5YMfn|LaIZ@?3j7FO^MS;<h|b2$2#e<>}pAHu(%k8*;5FF$*eF8!!T?_hz<;6sU$dy3b|0Ik(I_9dS6KB_SQ_3h9mPTJ}8lAGNv~%hK?{ZNthWk6JkDccX&7?yxn4;2Mt}HFj<TqyWPZg*~~R~U`NfQG^~(N?;Ib$1fx$4jnBmM|Gt<6nkOv?agzxPKR8YQ@Bm54B=Wq60|+G`D&O0b7o6iApX8|Y7<wfd0RSKo5G0d802~?*$Yk<xG#t*7C?V_v6hetn%Fl#|u{ta+1yc}<unZ)MFk=7#F&Ge_2>_G)Bf?iz2bjs)9<cyxlf=c9_Jg+#6bogfk-hDOu>ioqnUH#rluVic+yDQ+%)k^>meJxTXES|gSCT5J0jjRXLa~L`D1YwoyJHx(fa}M|8n=!IUKbr6d$~ifd-iXBp4LAt9+US58W~6H5gB-HFj-?wzITk!C|yoy;OE9Rf;~_4!Hf%WO33j6Od;GBo%aR<+&<R9;5-3*Fmxdh*!>xEHZQrI;OO2=f@GQe|0H<EmSP>(I4_A-p6K=hP|AUo%u_8RUZ%E?ngHNt^NoZLV-*!5CN5r4Ty{a()=S*d!;XlGn&^OYk5c7v2|h8H%Bm%sHZ_$;`@1o0B6|{ZTqQ;Brx+_`Tr1Md_WydJygZ?A{<gVB#s3a24^Y+J5mPs1e_RR7233s5<Lojh*Ut@<1C<^$DC(yT$f%IJHW3_6MWrafjo7ym;C)<<TAn?v%}9v*Etn?b0&h~b+%Yxv_^4Z}<bcb&0u1W_J>|Vglma4Mu$#<ez&$+CuA-&rf~%F>)MG8de6U@2djl7MkA{d8IFd-zYFg|9XaP7zq*k@P6;VIMHgAxkk-|>)7S_OXIpCXi{iIs|zl9RAb4n3o0&cPe3lq>|om*FbXryxp$tVeM&}A&(w4kNGQB&tAceS#E+RB0_*nmQGypnBYg>bn}I(P#!SoX-dJFq$~6KFbJLMBudm>xd<ri*m4V@!mw!6z8?Tz=_|jfZNG_|Q#|f7X~`HiC}fO(<BoRZZg~cVDgDoA8KA{F#g;PGr#^z5_{SfcNnTP9bSaM-7Bn&`3sN%KQ^H&_3D1E)3!Y!N3lo0;YsZhA|-V155t8HBhkeM>2}a(++{F=mJ1+^$aYl+RyGx$^{Q!skfMo+9(~kR4wOvl~0$+fnWwM^&&(G7%PlXlr-O67?o0$;rNy=4>1s8K%Z_(VSxg6b%0b>F-0Vku`V%T*F;~4@Q3jwy@0j^ugj|HSc?uBulY#v@Ri4Q?Ahn<T@kI6QTR6k@uBH-LA?3CDlP~wf^pO!wW@r>OP!_O7c3{fA{&A<<hjQ5_D6Cviy$S<_kRNsVK7D-<awvHSKYHGo-_l+r=T@4y;NA-#J|^j`8%1M=k|1RJHE%?#ZR^%x?oNbZBL)+()t2bveWIBWgXRn8+!c)YY;XJGorbtNOZj=-|!8nUU_59-s@GXiS7R|dB1hD2GHqC%qp;PAm`fw7>#aTvb1s~2sfgC>ss4I1#nIc)X_?M$;6sHlQ~i-eFiKVxJ+yz^d0KxS}?pwvdKmNU&IK?(s8n%0zeAG*ZQPS|E(Xxh7B6Upg;W1lcHh;?cfak&BpT_YeqHZ$f^)w4?`BDQHoD{jzA6Zf_8M@3J~1wiQnBCS>f33$XOyz&Gqo{SLFb3wEpR(YH=;)#8y^vU}kX*y`9A2!fI8W?w*m{ON7z+jt?YD8(*^8ep<vV=)_NEvSCR?k&aWWH);jG3_9&y>UJv8B{kTqZ$y&3Gfe2Z;#ya7F_M@_Y7{qR0>On41z!<pBZFwY;Qzrw+|$BJD<E`*d^U#q;gf@Wpc@gZ1!*qzfOt|fs8X6|j59+_Kzo5QujnV{sw7r)&|FD$37w^at4YI!A7cGyZ57x??75w|?7yK=IQnOF3duXtTQlC^Y23SR77E{5aFm+M`t$Ntgv|Pr0-z5rrmIBixH!i;)EORDmyFR_EnPV+WOWHoz*l_hCn0f%mq(EvJ+uo2j!>{0oI8zizP2Ph8c|GMd<H0DdvK5gozF2BA_cg+wJ=jy+$EXDM``7$F!6!@Vk?cH*@EAU-_8jF31W-<b-nGdlG{`kZi(t__3U%e%OZ;lQm<yngY<Wm;6N@IY`M_~N*j{I2oUD|Hp&)U2W@j2QWDoe+k|%sT&^pGl@$Ij%Z26IjO@o0jF4S)NRYef)z^jW^(A>TZgKJII|2(ii|yD}FCaKR(IziU0(Qtq@BW?tj$U=(c=jv^o8IbZB(!%i2MvJjo+?pD@UvG)kR}#kIkEUO`vOqB2}Mt_rW=Udv4qfxtfToUfq-TUE(~`&>gdoY!C`w>IiQ7Jo1{DhaP;RUjgi8T5_{c|SfN#FMv2ilmo+5Jzwj;u@kg~uJlX}n#6~#{_j5hEGeTYWS~gMVDI=td0z%C+34rL32e!G)uiM`pmQwly8ZZRV5O!Ji@ddsPY!#uF71Hs=QMYIy01bxKuGi8YF7Yb5TWnY)mf{H%nMuCl1OQFIQp5LM7JM?N+^rxYDpy2I7t~`A7O*=EsJJ+J7t7{=QJ}95*=*JR@ko_Qq8zX(L>b=({H?UuZmMu}tJPc~LP$(i9u<b^<t2o*f|M=j5lX~7evu92wA<;$<D5o9ZXzwoLLQ;>cvpaaXnYUEvGyOCvN*A@Xf{CH+Se3)mk|FL#m<c^mo>Cz(cdb7*WV-5OlVL@yHh}7ym3wP;V(oNUkj{my*P>(=s`w`V4(UiYG~YOhO|#~6V<BxYeI)|Mtgt~KlWfDL?J9#&%}##AE(wyVUXM@2mTD336RMzA1Ox)d^?4yx{qwqqLO#OZUrkpFyv=k0sb{sS44Vf(X>42q&8Q7Sh4Wt5(9nskxwa&ywFay*x>1*Nzb`xLQ-JmUPq;gZf2m7=X0JpO%`@$Iqot9yMtXh!oInFN?}{mBq-Og05%x!V6k@T*R@d$&BDZ#NEE%pb0NI$Xj8-wH@wTjBdYE?jjeh;1(jC{y3?lfdg9XTxYgJ}X+2&3DXh!yOa5*K)QLh+5w{lGyIGD@J|m~7BnR>s5(CO_>7ep1e>37*hs9$zAE?swfrn00;+lXrX+dV}UGSAwlt=s~-Io;YxMLFnFY%KepZ7#O;|P`uiEr-9Q-Q*$)OJG2!=I?cS21<y-k9O9M}$osq!9Tu-+-|O0$?6!^s`Rqm2&4rj@Tc)zAosMEDewmWb+Y~SLa3)XjD{B6Smkvl1Im-49yelPtmQz;j<T!$m5N)8N-{hR#Aq%|NA~HAr11{i87$Ka_HWv^(upQP2MQ{+J5|LvX#<T)sgS7%1wreLAo8zeCPcoAkknw0bUDcG8SQGjO;~<n6Q;y@|a^`D;IGFObn(AFdImnMzXavpU25(oP!Vq<Sfqxucez!HwkQf`1FjXJy)y=P&9JJ9SBaxbZ&6h#%CU(BnAr0$>o8y5*zu&dQu8(G(2#j(~#m&{zMatxF+EB*M>;@cA(i;voWSAs!!);jEd(B`uAnbu<hgTi^iaQ@}_MIH!|4NtfAzS@51VgW)-_EOfutI3?_sfh?WqsdT@he#)N-_T{=U_7aSKj1IXNCK+9Q-ftFx_Md;h`S*oCmLi7+Suyg&Ki4%@T&DIpUTW)Gj>(?}(y9rotFjz?<AM@zMM$Q?(E{8PD7?JUg{kJ;zftnivc0W-6jll)u!<C!Lak4v$Q!FCTFee|s-PuFy08z|>Gzk<B7w834Q%OV%GmULB;X42^Ry0g)0Ue=i<^iw<JRIY7TQuAl<cbQXMJq5bD#Cp>(}}m#$@!r`4iT_A34t|usZg$G$os%XV;syM;(>pxv!pO75zZDUJa9-11=)Qk38^H;X`xZ272-H98ma&0xJ?MaqAW{|Kb!Vsvy|-0ubZeuyq(D!rPzS{<8pH~@iEknG9IFo?FivI@bT;o3XIzZigKf2Fsg!jSawcc%j^DybtwXnbD>vG@~EaoKzDfybIR%_uw0byBS2zpOnOc*SD-5zv_~NZY`ky>z@#m_a$cQmN%UE)h2Otd51OyJ#I9jap1TkpaXKzMUI;24!MribVaI#pG4ewi`XG6#=q^g8G(Q1dyN>4@6EHUau^Ae!hp>ne@Em<~6E)qqY!G0kj7UMivs$1Lyczt#Qj-Nyqcrb1s4=$|G1~7L3?8lfkNA6Dyf8wEyB~fqha~_8K+BL%n6KFDxHI)T#w4V^Q>QHnd_f073=M^a-h>GGSdQZ<#U@MVCuibJ->a8Be3*_jEGWFQ<c!)_;FrZo!w=jd2GpajUN}6fv>;&Gr`Q@c#;Vc^A3OEElqd6Tg^K(l7Vpc+Tb%8?xkyeCR<;k)Iqcv7p-re~TvniZN7k7&DN<3iHP6pH1du6W8pbu3CYD&E@SFby__I>LFAke)Gyd___j4gGl0qM+V*ug5WKDitr1woY`3fRw#5(0N5%4e{1%PLfsj2t2E{kFW7m}>`l_3;!j%ncY{HBa2@}bs{=%qhHTKG)qIPt`m`AJVi4IU|+^;PNKZ(y;7{Bg>|3)>>p8MByOYZ722qgSSFat!*z&<q<nK~MmlDd5J&04eeh#9&VF-rJWVkfg0!0`+Ykd=`z`H|9`w6tEYZ4HFEdns}0#Qbq9Wws<c0x)es^{UmifI&k4!istRc&s1)uS03gRmWZC502=n#**;<E58LGKUE^nQRDXRGkSyo6M`fQ-Qgf25i&C)qk`nqZ&Th7UT)9j5SU->eX`~R2ODee%sE#y^z8B`+iTAnFtwkfN3G1B*Abjs6f%s@BI%|?z_?cV1>Hn1koD*3F6q&Ou*lGabn%28S0KkiR>V}iWL4yOYWDW_cJ+gG^QUMUO<E@0*-;Cq<Fp-bTi;3YLg$iGhp-ON!2I3GEfj+ovA+F4vvs}55Y9L%2OX-h~xVUD;{yG&XS9TV(d+kMK0;6Omidg7~(iz_JR3D@%2+sW&RbSx)8T!MWZhTw`v%+|D(8dxooR9?n))%b!UT%+#-wU!(=sI1xlJQMZ=Ye4~&AqPD6Iwkr_n4Dk%e1Wqi*jTbVPK(*X5v&=CfGoAa`_zsc#sB+BO{ct20X?A4Plic9XUs&y^+tQP|O%)^wsT|wi%XBF7{v*TbPJ>BvavDt#QQ!H+g!fHfHS)$Q~C&#j;T1YP%`18N2{i?3xE?UzVfTO4BPO4q6|b-1{ln5OB%XRAz9W*HjTRSR+M({f;<~wVS-Db_6cs>ZnJvw?|RT7r%1~63oJQNzv~Zy5Th$+LL(I5-C$~MrO0Afut4ofV4TobicsdLSuGtkY?kJ54LLR3?;b5!sua0)&{Y~Gly$;!bd8=@14lt94yMr&QOSH0oeG*u)+`p<CeEDY<WzEMVJ;ZL|~Z-G|^?;*b0Q!9e()-PNR(rhdO>FauMjRL6BRIY&-c3rtZ0VoI13ClC{|a5N6pbi<qOy2?u^klLFzhL1>T$N~=~FcmSykAYr#5vOStL{U-K*Vz9TEiv#1|E@k(=Q{J#q%&D%VP58c=aJXYT5p|tHWB^4unO!$FBMv3m&N!k-B;6}uC9X9VXxXh3QcrKx@>LKj2a2VgM9337_=pH*5SsBsi$2nNcfBXRawTb_Pf1zcr_;F5ni72rh58|6_QtElzp+B4ynnNRsk~d-M2~HWQyW{3%UwlJk$|vnt@@jf{RVGAQmgC;3`{C&cZ@-k;yH>;u8!3NkshYAXnD9|{}g8wVwj2L4h#>7@k9Vu9R<Au+fIgHa*A#p^=5q449e4I_UQ)pPPOJQ64U|rusXn<1W<NyoN{0(O@I@_PdfG}yjIj9wMI>G0^nY@VU$27N^fvTIFm+FO2DC;s)3f422-JZ(%!R0McD>vH1w$DLd0T7!+;XIj}j0guu*_%m4L`cFLRH!VTaz})Di#tDms1!Ko8z@lj{&WjA459O-VbjlN#Jp4|^e7U$U_U|Dx`p!Te*#9?9PE-4`OmIvQ@IWr{x2P<9_9APiyL$K&Mi^;+is%f$-pKlTtuSb7XTeo^;&SC<)&e;N%9?~4uE04er{>NE3TPygNd$T1VwH-T`fa#FOc{=j-Yi8&+d@8keFa<?^tc>%Ig4QO0Uln!a^invAp6vW0T6zq>nPpT=Ruyxya0B5aXwgrz(Dv&W33vldsj}^N5pGaG1cHniNma6xj@2dv+^3}hvRwUtI>fi~k`PKi`pfd8-mLeg9r)E@4<`QJ*GTt38CVtg#kh-XQ^85Nm^_{~3&>?+x*Ov~q(ht)ycolYt2J^X)?%ln6OU|v;QmLKCrEN6C1fnEI-{Y7hLK4q>+80?A3MFYH8C9I;MP9gWVszlbEtz26T}nQ(rCi<sOWHW;X+4T;ix}93%yEJ6KiZqg5!D+w=N)&Y2D}I*i%#AL0D2JS(COm(XiO?~Y#{^PJnA_Qb%%nk3irx=B8BT`I=-12S(Lh1$Y`K}!CoyN`ZRkkZP<>o*V)D^f}p`L8;~QVA^-@qzvOi)1yk?@l@RS4X+8QU9+DgUz-1k}X6Xg(@{A(~BiNa{3Z;%HqxjTZ)P0yCLSYX0WV$z0k{W9iY~h5CXd*3yH%LMI;ueS{t|0R^1sYSzt@0oxukx{ot!rY8CD0Cg_t7X?UA?h)fIPL%6k{2*2%*)6LLCS}x1vvBb^}|_m6gFJIw)|H>gCt!@K2OV?NKq<alvQXwXKZJ&A3;EkDB@05cR#;eW^2A2;D?WAt2FNmUOr~d<HrQ;o~3L#mK#9UV9vm{kQYc^-U`hBQ=)__6V&~a!f_TxLCXvG@Y85*}kpcxmO}I?mjj4`n%(x|29av{)6BWA&*(W$SK8HaNgR(r@vhdj6=@-@&V>WqJHKW$-Gy)w>~dAFt+A$&jR;$MsdIDK9AvtZbBIV;&sWum!@Wbf`bIjS(%uCo=XmOj+C^Gr&5<}-56xww7yP7>gFRO4Hdy>7Uea=+{?WU^yo#vn1X&qpv0j=#akzanZAckEB7Oy`#hPMqn%%q5AZdNBVZ~|KH@=KLy8u}0mMQz*Zq9KDccV-ae#IOC8O@8&8BIFT7Z`k0vIV7eQ^ZE3@<kD1Z{<E$BU@{MzS~^l0NCND2Izt%pYrW$yIsGam%Ve1Shg?j(*6jDS?*92uDplmsL^GWDl)y5aCt}XMDxN885#%@pN$$Hf9k(<N+&~3@J~V3}O_C7`HuVm8eTjXnR{AaXHhIRN8uW#b{IsCrCTQXvzV6WTjsPt**8XwLE}Fkn<T`ANI5-dtSow0#Y`uL7B%H-TShE1YlO3jWvrQBA6ADw3f=-iXOWslo$xRh1fg!Q%ZW?rSXsK_|pv>FN26$8>V9kly)rUa9J~i^fY`^c}R$CaV@k-nTL`7-{KRVe`G=bIQ&0;h0eCW+Ra~}t|w`*No@zAFr8`&(xHU#I?eGJXR|sGA~W<n$RDX>7{<Mk6HwWF7jL9lncEw`xC)IRWfVwS+M$1FMH*!DGnFCq@|Vk-uU#KV34*2FB1GSuJvLMEs+R-S`YHgNuPnajd%bf>TcFD`n7b9D92WEkANf5BR!q4Qji2?gwIeo_L@c!g>%hnSyIg<LLl3jbVETEeQ@J#9q$B_=4@+Mg%NHQ89~EtGzq+gH4HmM)+DXnq&N~w?1zs)acW`lJA{V`hQcNLnW0BWjA^W9HwG#mXDfb~_VBdwZ8Pym4D)xLstCC1*rEZg-GFl2BYENSIF+Z+?Xpapjd@0;Dz(V!^I-+WW=_VY9d2FBP-M`G~(OJ`KY<8eSHmGA|h;<KCD~(x}Z1JCPne4QaY={30M)A@;py@|urg*3(eSzTTzK6=i#jW2PMk**&NByA3;6v@yYXBellWgo7)#*X6ddH9kg}`kfNkTp^%x_WDNwnSJ&oj0%GqTk!^4Nql&nEIeCzq9!Lb{Z&9`l&MaG$v4HTOkj31ycF`y&*u8ehK*wd}_r%t(B#9Q5{C*_|_|LO)Dz0om8wY()9f$|R6_(_C5P?WeK+u~;O2_7J|F6OLiY9GLO}pn7=df`;VIQJ_OJs0My=xv4%hVnEs<bXd2|hN;jm^SeGa$QWVal*Z8~DHbr1puD+PoUF;fi|J=nLO2o>J^I$u{B-~VI`GSkXd-M%XbdzFIbi2Qd3~fp%O}h)$n9`QL!8|ovKO$x88GwsH@aMrqbR5^J3g_LX3DK!rD@6cKQGHg5f|bkW=X5885hK_Ge%bkQr;hg!k`gz%C*QcydcaBaWR~P)8{%kyv`fqv{nYhK}5Xh#AjUiH#=u?P7}HJt0STO@do;LCe=o|i#lf?NB+52?0Hjy#c$*1&yMPq9jh{9H@^b<zcQg7>&*YYwxSp`2TV^Y>=^1op5qQWgOyN<t7A1u#!%;c@}kTxnC4bW34%v7DfWxN$+LZ^IU$$@It2V_h5%<30ExiEO4t+v?VaHficE$~y@T04MusNWwM1{AG5Bgy3?hvv8?#92bL3shwHc$))1j%Y!D+RkfmxJo>qg!z9V}7;6>eKkb_9p4+~f~Lze?K`qGBYIv1@Si1{ZMQv{AQKmj<5@cDm<qWz0Wc9#0XPseIOz$~$0Icz{7|6C02<2%noFh3#9Zu4&B2!{v>at4^4<<^?1u;J3U0!240ENnZ3ib_WC1jwOgZ_>h0|`_EPR$+zFOEn|Z1rr3*|el!bPF#j7R5;kvL--RzbKO1^um*l=i^l!(%G{o0R->m|i!}7h5v`|A-4>p*5W)ErBGWJ)hak6!Rjb0JS8-T4Wpe~(l9dJv&(`7A`ewo{)s1lN@-^+&3Y;9>&%4S}~(2Wr`)tGw!o~skT9V>}<Jy{oOn00DJyQKGoZ1%sryV5<}hMBrZh5!;8PuHpd69Ek+y_hV41@e_x)p9v*Cz;{kuf2HafEiL!W7n<Ox}e~tU<}$^DP=1Jj=&Sm&#VXY8)u?va)qlp9HSI*;0zK1g#ZD5_mPF)^=TtujAH*Xn@_Ye6DKJ2zwa`4c(9+8S4xC#iRxwRrk&6Sr^>2`rD7Pg-un(r?`3r+{Q$1ErNC)elZ#bhG9>8MQCVU!xln`41n`u&A;EAJnC%3Xdnh_ZVqCQuH+wCnsuaCuyKnYbs;R)M56`mH-2V+YKmzpowL1bPg>2NnH2^&ZHU`Fp4LhRfS)F=;w1}y54Ph?ZjO;CZ7-B3p&6jn>S?Kh~x_oDLt}E2Kq!XDlHg-i-u|kOb?`|^3JlB_|m5m}}!9M)_hj`K?diNIXeBg)l+XB(_bEqS5IWO}U1wLV=lR>M!z3$aGT;Gz!KE4giqHL;!10|=v&eq6$QbamQpwyn;54<ij@!@!j`pf$bsJQ3S<du;Y_BP~A=3H+D!5`p&JE(7uG!;=IkD%e;YXwyh{VWooxB_@iG@R=lvqWd72?L79zh#8=4%xdc{cya6!^JWQaq?QroYLS@LNnrl@n=geI`*xQzt<%$7;_J#rbo>~QV&oK=quMfb*HBU$D<&<k*fK(q(DfF^VD5ns6y}d`MBNrfV}i0)ZG^%s<9B}V$A$5Qnb7sbRRzl{ck5FqnBJhx@ciEx9J}HR&juRXc~~cR99CgMN9~W>r?8c`0j$UNZaA##!}a}wylvm{e2LFm_NP~S`QIVj9Hdxk$}=sK`Dw*0lX5$*pT#^;*p@kRsvxTorEzH5#9Gm051-QOzMdi9#Ia3g&I%8ln6cZ-tH^h!fc9JHk6>b201zL@e<Y>1r2W|IcH-AlLFC`17sf!9iE5h)zZJ>#0eRn-QencUd9&bOoMfwE;==n#F2#*)huB{30fADFJ-Eyf?J+8ja~exITdByc^sc1y|^203=DorA-Rb9`;a8r>0iP-#^Mnp3<U7i4h*Fa&Gx(peOVt01Tno<H>x)I-?M`90nP=)-2d|@;Qj*uQl+6ea`XD6H&P?baQ{F_Ag)0Th;*urI)32$huz633E%bGQH`w<ZvZ_nxuOpw8?ljb1>%jQs3`#)yWT)+gL#M86k-p%vO~WJVBK`0=^w4>&gOB(PQ+a}H`iPcCyIc(&82xb6a(gHvK{J8_8JmkjX0<&APdF!#mVO*VJ6j0l{y;Z%3uX9x9!6%M+iwc>v8org$iuUcEbRkS!UPi`QFD<g;wjK&*3owS<q743DdW?O-{A#TeoNw+fD|r;!35DD)<e(c8m`QNw$Pt+Y?Efk+Nv-nFly%M4&rJmF42Iszn!<&}#pFmfs{GuPF>cFUS%35*z9PERgmUA8#M#4!XUxp2!$lgw8tRjS4vpxg=JseL~i46z=F-deR6@R#c&cM&V0tUc+m|MwCG1bPj<Uha}hcsdFbl=PDzT(Yg4E;40y-6PmhGQT$hcXGxu06PS$cknV1oU-@^yD;An`S!QmWM*wGM_2;EvT;COS{MlS(!kp^B$N@Q<a$-U7mKU`}+!)#<xlAuiO(wQEd#gnk56P~qOt}YwHZg~i-Rn+Y7TK%S%`Fen))E`>lJzu;FP{QseRf#6F_-)1(0e`EQQpmaYpunAMj+h0%Cw35F@KKpn3`p>>pAd>%rh#5y?ber{>G!iZRRg*Q0-dxkB__7U!B0+GyNyg`L3#nepEA0HZ!tzAk=f@)#Ba$L$jd!!O7`E-6=1DJ+YY;D+mg{Etj@*qyraA4cGS)2zh0mftC>8Xdf-8d0el38&tyl_;6RRn>{lYfI|uT^yc8mm$2g!5u3;>*t8Ww&4Y%vcFRQ5JNEC>k;da<ACEh>ei<Y``694~EQY0)`Ltlb>HGC65&W2n*h5cu7S^DTV>WlKa3KHZ!FSGtJ}$A}SsE@l^_$h)0~|>;6ORpKt1rj|+}-pUiq)_Tdg11lArI2zN3W218U66m8(qwzut-{?A=XVCLiT!sn38KZHy$vj`*l&qA?42wgd&Iojv@g4XLd&Ko>2!|S83m|NM-j4pe?R=FgH;KqNK?nVKp&6V|N)I^!&%KAu9K4ge5-%PvsMJW}GeFM@jzh;JoNz_`t@JoPP3JK{Sryug%L+)g34+vr5(z#wu&hU3ehUzEtASvd|m|n}f~V`~0?j#hSvP!~>`-6vpD|dW42I!wk9HvN>0Ez7%mSb+TTqh^%_oLaUQUeO(2U=wj>bW0yomBN(>xALGvT4Zdg0oS;;F+I}I6>q5GO%R=5N9JMwYG{e~azIhFBfr)h7&#-UUYUYHTN58X}KS-CDzrI;55Q6i2ZE(Pdig}+6d;}W%i`jW7%4mjZg*!G0K>YuJ%=+ZIK)Jjcnui6VcuFqpB|)weWy(PJ?fFmQN)XnzFzUri;Z00@u+h9W`AJ?3U4|qBVVC?MwRY?@Pa+nw_)6FqbH}(y{ox^N(@RBcLOU*EyycRp;^r3joOBN47SHmDafb3gIU_L3c=7t~jGK+aG&4EV#Y!l805PQ<!^@ha?^>xr?Qz>=V7nJN<T}d_Y=a+H<np~fjZ$&=D~bG&l$h<qKan8xTEB;L9F7^pq}TrypS;{5x6xiv7%4P(2&pEn4fb|0K))A!|EnLFgg7<qt4&`JvH4LX$!?M%iv(OjLALk?!5Z@gytlZQ=j06&(J3^BdXVjQ;}6NVp3~*|c@(xyUvAWMmNK?OXOMPTa_AN17Vz_uAa`U@7*k~yEbS)axEPPqQ9{M=<NQP$;I2*y$PY`)aVh^SZWX;MTCRNo68=ECy8Fn{{^W;>P(#9IFV`)l&^}2M76GUlpfy?B2r_N8>!dnCx_PMcc_B|i0oUIzgkQH~6HF{`v=tTr>Qc-TjcQ3Wzm_yJG_2AcYd_VODisGnZehTf@j2|KmPvsNC~$pU8lhEDr^LVTXj7|XNj&xt$ZvgjjM>givuTZdPal%&(Hi7#0?8J?dn;s)mSwrX8o2}$$5ml?T|BjX$Z2#<g`yf1d;$nA$Pub_a64U}GC;ylL}N+L|KKoUjYfEG0j>O&GKFo(($|<cb^HR2&T<pN9vI;GC8Hx%GB)Lo>2*9ViDe+@P?5@s+@d<l-F#k2teYb$Fc$sUKoM6Q@>nWIYF3L11ucn^j|Hzx!*MDR^E5D##KAa(H2+phZDqG&Mkp9&=Yj<i#L=KXv}!F`9^<dgjV0Qbqqr!v@TpkuL~z~XYe@s&1~+~w>%Dvw%+J52ym&5CS|3*Poh!z55Fwwhan#OfP(M5`1NZ>&+F~yD!yNyF0aciu(s<YGKrOv&c3{7ajMwx9trlzQ(NEb_fIX(vT2>dV03^~;+mur%#EbHsoV2``Nj6b_uW_#$Zmk@6w>i;i>=EoJ^@(Be)MxQ=7(K7TGjnL3hEKpA{P*eLBW~_ob=9{569tXCM(+M3HKBy8he1hQW__{EaVvibj!+muhUgajY}}oBVU?>gvc{ld(@>`HF|2exC8Co;xfeQK%a?|KrBYnv8bC`GE0&N4-^RG_&Qt0#N2QMIEr2rf@*HWwK6Z$baoIPey_72SzrcJ-wccr^c0aDv3URO0qNoQrhJPav$Xyq0L%181cp%z?>-4UonCjuzOyO(-Z}`37O8px!#I?VCH%Q!|R#8$oo0fw)`(BFlKU#Pz8uYOuLzd0s)^)?Y(YJnlQE-g=F}o!Pr*blyH45&;qBy1fKJA;+CnH@!B4I#yq1`}=leN!I8@P5O2n^}OVYCc$HKzhNDCGMibX$#AeJO%<)VXm^&uc(09QIl>O|FZyPi4GW#Bv1|8-im$>dZ;T1ROdB=vDlZ=t;^9N~lmopJrEJF-XDXxu92a>y1ilESq9N?na4fF9NG57sy*8fiBQ(ctLK}Tm>t<F*HCGx*G6KnI8civVcfS)Lqj=Fx80FR~dDvhuhdRY3noC)wETRK^uQwYxz(-YVfW#(-o~NSyhy7)gw#61svvI!HVAc>QPg<n%x>P%>QbgR0Y^a{=%iX_4Mbh5C{7UAgJ!s0mMq<?X4zcF^@S}dn~Ef^pK&~0Bd4yMe!gQfV<F<*gmN$&%ATvO|l~hVF2k=xVU__V*2F|i!N#^jnMcid5{9}M;bWV*rd`rpY~B`2X6@F=CFLR0Y+csi>3Gp+#=tGmNPNMKe(50?jQ+bxwa|?i(U$p-BAS|gM$~r+!Z(%^)RiGs-uXn`)}PX;RU6V3H1&PpP|3)ltp2iP_9q*n6G@bw9v_S7Hi+D`1(lVwb^3uPde?s#NZYDXr}Y0%=DP>>Wew**8Z>s7s~CZb#3!_i?8MF0K2o!Mp2dwKvax-%zY&G0HOY|?Q*iH_DPY5d(X?HS;P`!5KS1EVI`-!o}Bc9D@qM_dY`t*DtqPt`QfK_Eydr&Ey}_uNj$h<jbvQ-Kp;d263^YRNv^3B;9_wv<h+Hj4cnN>5^|=Ymy@f^--f9jz|NO~GYtCATu{S0iFJmRcOYw;;Y}}U7DU6GXoP|CuVFLn6#{&*++5X3;&YL|0^rcds<bK~9}#H=Gy5jQS2*~xD)|DY&4TQvB;8LGe1>?Wj!$s1_Dq>UR%@2EcaY{<aTSFj*10zMLfYfBf9**5U!*<w#XyZTjC^eQ3!Q38{x(Ga2-JrMZ_(jZ(~Au<Fi@=n@TzIbtB)O##5$4uo>!-}Px1>Z;MKwy#*L|Vv~79y{fFsG5hl(KtWCYx6NbF1aB|fY0xDP|kNpe7FHX$wkw==MI|6PVl;|k?bDy?{oDe7KqD$>J#mVGa!)xB@M>CekA6j73D9?&v(qhzAyjC-A0Dlmq#TO!_w`~G)Asu)+ohNcKF`<^Z_rLSxa>KCEJiZ(dgZQPO)eLCsQTQiG{>bq#WG59$j67EQ_NXx8{XRdcO865{N$I-taGO_vA!~ECM$?mo1U3#R&z>L`W{U!mgiwcncgbIt@57Kn)pALz?Gqq@JOlA~{-JWeZhEboKh>SAUPnzqPc*zIq|pID6TAELF04wCm<h@cFILeYNyw=^E>@e&C><ZqE-4x~CUp2k>N#(hbRTtm{2!`*sF{NMrqrgW^k?fmxw_a;>K1?EZlov%FG9s{mtXi<2yov}O+OoHtLs~y(NiD_;hbXiG?XCqH0=c7=5jC5<WU=8LDI-t$-ba=X-uFl;~5ViGE^}|iZRRB-Kzy@$#&5yAk{a_2p+3d)Q#n{n|{$pLE+f(xJeqC!V#vY*RjE;ZMD>!(A;!z8hTrLOj2qk7*dX<cyJED|0n4jqiNT>5|H@!7@2><{*0lIRs1#2ZcZ)0Hcp3(iFgbVb-TUgQ!-SEkaG5vvz2fK)x}QP3+OYy`Ueik<o$^F=J)5*V71)!TcFhWW80AqvQBnn3%2knB&1)xtUd8l*&V4qqPdsAycfpqc&cdn6gnDe`N+9aZ2Z{48ECCwtVBsM=qJOFY5hXheu{?{x_+{%x20c&6eyRz_4BH2_OHmZkQw+Z6{A&KysyT%uGe>8okPxgv!c+ZPYF&3C#dqHr_})Z!6rKcTHwvns)U#8@*^g4xi4{XU=@x`13N*sSc|OI#1D$RZU7OztuJaDPe-Z-f8itd#$$5qaU6fESJ|Xg@|rwKPp|+pL(^NLEl*zp>wkS5Q%?BHHAcvuitpH=<gapUN)sxu(SMsR52`_3k@LL+Y-5t_MN#Ounl6-;{W+536+MYnadb}5wRsFa->9SaFz<alPRitfR0ZgPx-;J#KPYG`Y{pH16?rpB?pldUFNsZ;%rEshGbESoEQ^v`|NM+Zfj>Jl;~nwvj-%P8kwxiK3W12<Pr(}(|2K{>@^P7s28*RpR)UqJjM>4GfHN6xQqI)O-^g$H`4YB|0B3yrE3SB(#q59(26;@H(LxQ~k8eYLV!JGpBwGq7Sq~4A?KGQ{4>PmlOz&qL><;$Mnn_^%9Inq(4TYHqq0AyH|Nd!|scJwuya2*ATj3PR)XCGwb-R*Now^cTRHz2OK`)VyHgB2X3r+|hoSAxm1=tqDl2Jp9r49SFIBIYmQZD)4R!zyrc#Oaon=!uW5D8}Y$62|ow%OzW>r!n%2In{<cPzS+y|c=(UM5N(DpIbs{*N>D;MJmtbqK}n0-f{m0*$}sk{TZ8#jc+ha0O<G634(QXZ_-4o`v2izGuP_$Xd%&=x!3f9w#chc0sTR|7zU#1y>suSEjSFrD^Bb!@1i`;h$F<XLNRN^}B`*F=Vx$2ihLqk5yDIPYdHhL#o@#%djK9*eCF`hFCRD$Md!hf_$ntC_aY)WpAKF&eQN1qJxrJ+pS+mW?%*$8=Xf&-|+aL+j$!i2&%aTb*%;eNbetDUx8dXuCUMzUtU^p3MQkzz*6Y0@D5ArM#rk&CYadMf~@lR{`3?k7bQLwG*C(uYG7810o=n_hcoX`3%ahp%sL)@D-2?C1`-uhnZ1{;P*`s1jFtaj^xebWHpy1)t^&XgN`Ov9q*6V3xb+Q&sd)QW0k#gcTmr>XtkxQ;r3k*v$a6C+emqj(_FTjlJsxYA(sI)>+`}<$oZaL7tvdY5p3UwB%v`IkFlcV%sRUbW4r6{zriwj~TV3j@6bOF^cZ~+S$%sX0?>LL)p(&bx=Ou$5_sWmc5;>ZqVqc_g$c`9_2E13I5}2Q-;e6A0IO-4~QD++laE)!eHdQneX7Swzo@>c5MKWxH%#oXakcpN_&F>`u`qYrw3`VkH_}*0Q@Z0CMb)7YHFlKo+vsEK4BRcA7=tz|cXE{z|P|Z54?7#*W1rIdST+X<`_uAlp2eb2JR8O=0&rGVC9N7k^tq2V3sBe&?pxyNENY6n6j0{N>Fdpbs&)KG8Zv4C#w_nQkkwPRNC>S<FB@sk2%wQGX%lfqJdYMA`n~0#%8O49yVNf&o9t;1PjvZceDH-R^D^&yEM0w&Q7pbK(?>s_o?nmq;0osmB0h^(6jnx@6B|f=b9#|h9iKJiFhNBF#)COc+>A)NsD25DVhyev~C=krw%;{Mzb0Fh1Y)nKXb`8&woap-=V>Y)qPAq&xlpO40K;jw3(JrjMgK*}C)urCzs4vWiGUutHZDQIGSA_Kjlx9I73lb|om@m2CagRj0_3<ZQaQ9AdNyg8FstCb1=Fb=|{uXmbgO7FBG-?|QOk{T-g9d$0ykx<~t8C+a^rwR%^GxsuQmWxr8M~%-b&abk{-J^7ThaQ+W}f2YcykujQz;MGFi>Hf<Dnq^8r$MOfiRAZAgoAPv5isW4GXXt2t+0WKCpl|B=XHYD(1gsodPf=(43r#`hl89ct!1-qwzNq!62-TdB3Sap>FNT;C_6cGxzI3V#o(6Ip(83B^5#ADE1Bc|047b;CSG#c%r>*@VUUchPirM+r8V1T=f;vm3MxS^Xp?QxR|x%pA{p+RthVwhw}`gtiz}<1_;o&F$LR}r!CSV7<LFH^%heyUt045CJZ^k58zL$BuY3k`+y=Bjd>TWG|cbzD?LzKcS64gzi+c0{)3EFbKfegT;I4#_{M;fF|S*2oK5c<UBxJP0ja(y;sJLFoB~B99z;eNgtx8@|AonTy6QyO6i1KJ>>?9FXkmg)f{Myn`hAOQxdTuDJ2)cw3+jXS^yoiaCJ;s6(88!;=Vv5E(!DY|5ReM^K1?q@RQU1sg_a9QT>w=}6K>GX>FL_s=M8~2?C1LY@xXXYn#G~}lJsL-na8WOgfv*647eUt4>FGZ$|THq1i49L@3Q|8Og!N-u0O=YVRBEvOxm13MHQT^q|tg!Eg@^7EvV2?*Lv|PNMFxNV0-Jf_-eY{AUSJpxSE{E3zg0~^XMoC{f{`y8?5zRBk)fusNl1`vXY|amED}k`=8yme>RrqAYeARLO6M>U5ZIE^l*?HKiq#WO`~zjco9L>@h-^i5Jmbdqma-~IWlZjQiu7F%?y!C6ce5jH{Pzk0;kj5wH%b$W$j1yK=no*tW@+RgP^le@z$j`3?D_u{@v?t=bv{i$wJac-X(`)5$)fD%1v2%c;!eC$#Q5gGx|itUbdz2U*4)oucV#%jD<9S!Ba6qHn|_GdEDVu#&=a|b{D;aOB}p=ut#XDORj;Dyo2hmw-R&n?zwhG9Ek1B3c|{3B$<2O24m!J{zbFI622+nP6UH-rR=$8^+3w=adseqdu=zjXYBx`WQU$-=5xLVwu;L1qZ|w87<^YO<w9FE7l?xM?#=@zVlCI7z}mlXw!W{qy|;Jtf+D7uf%Tc5C4ybA**|*lM+iy$HdVx4-xZ<MeQfr`(8{V9OOwu8-%o{mB7}O&cN=w%vS&f*vZPtV$T*NtZ(vi?AhDK>fIwOR(mYW%=XvL;7Br&)1(%RWAE+~}-pX-+;Doe2p|k9Z?*`Tw8P&u1Pn5see~It<OSG%bCP=;?RYC3qnCi8+4Jt7AQm!|L<RBPABfT2T>@Tx!xj{v;o?Su<?8F({q)QqQ)D&B6ATcM=%SpDcHr^Er?(A-GdP)F10_>L$*)4@c1B*58nDr$oy#)8MH%M%6fB?RbSP6Hl<YbJbDd@4?d;SEd5f7Me%}_#)WrhVP#JRh%1*9(A>@FK$0f2%K87h;;7bZ8@d~1`IQ9Z_TMFsX4=-d857aB(zrH;+`EGhkEkVKf^&7)d=9wj&Y{X2%*kaQPRQBn(@m&Gd{1T_#-{J85*NARsR%!0_|MlV0(GRpo`cN3Y_G!E48)8Tgjte^kx2hkYlHT|C*{4J=3<D5$|8&5ekW&r8GGF%9j8-@!_4*|LU1VAsvZFhnuRB-HuosG>&=?_RtJ?EcZ=Y-^*6GF>m+yK1?;<$ch!RovLv?&PS7Ht8|3~K+#@mwrlrMfZ)r#mAjJ#;lCQc1;Xsj(g*G~-A$8#-|xs9_=}Ow=<BDPuv{e|NSJ9g&Cta1IW+<bR$t09Y&|3;@EHN}tY8z@_r2bPMxf<s3f~$vo2#h<BNGTEwMnwl1Q+HgFWAqriv@;K>&fG2U4^Ap9Y*herh8jv;4v0!;J>q!piI0>}Hcuw;?~tKy3k5U00e00CJ_fzZ`L`7MArLYvk`N8bperX)?16x%qjMcte-zjFC<@>RLOh8k!td1{x(H$0O!AKkhmR?yAt;xyFUR(WH1zVmTz5Fy2Pk%wA6l0`SPo|bvtLoq|#6N>1{i-xyR?aMX~QZ%=*GkktPq`If8rAxY`Se6a-N)smdi?EL@>>*WuH>DbkXqE#kly#LQ&dtxSjMpSDtYgQ7Sl<U|6O@`*;0IKQ=~xvlLDEwg1d^s$I{;ANh=+xe0<1SuTZr$Gj!-qZrT8)Fs!;=#Sm05FNaEME(j=&3xHT!Yu{#-)Vhe||ib6BE0I8M%q9A$(>#elT<6qy=Rs#-nU)d%kpmSy9$F`Q#c%K!R%Kk8OLh-+li#OXn&!a<uNj5G#0V5KbcP_oMff<i=ar1BmvVse-utxfvL_BtaZMPj6g;by&EfTl?(<foPxltL0L05*BArl|cQWgQKHb@7v4ArhVfnV%G)WC|8buhcbi65qMKWz08O?6>RKks+7kRK-m-qR5ydwJI5>2L&8LDrmiN0GeuG=b?2_Ruj511m>ceplMEY~;CeMWID<h>ocNLn9?7wwydqB54`BA>t6tQu4?t1W(2qT*U+6q{C{Od@MYOV%}!u7Y&-s3=(UYnTcZx*?<BGTP6ZK42>oANKVv{-Y5L*5fe7S!o*bR$khNqN;kssF;Ei3B1Ke%$3DPg51PZbN8b!CY$Snd#`uve&0^vg!$}3_-jfiIu#TR{9l|A|mF>?ND>%2xisS`fc*Nu?S-R-rW6Jdh%9{mhP(0D*kp$+$`+hh0*}L&?m<L;>H5u`c&5-q^XhgDpjIa^$!Nl$%@36=}WQTQ0$jpL21+U|gPo{D+IsZRF0%Za$s@NU1tB7U6;33{~eK~wsMqEigkh>l4?H(91d*M+Ayll?cqX)(wi+#cXKzG3M)l6JJ$XTZGZA5GaN;53f*e%RoOiUXN_ZyGA&Nlbj(2N^J9!19&r|4pN;*cvuBg)1F96|1(oMraNog$QR&wd$`PM*~!SvY+dW@A=2)n{%%O3*e=20Z@t*5n&PjGu=c@(DJ!?9ZwKR{+DPqchxiRpRC$+<C1^upfq8<kw0S!X)sHXz#EE=@A}FCKi5t>zS)2nj;-dSYPVkAAkpg{D=Q%wMa<A;tGPr2r1>-XVP+z=bpaKk|u5+$mQJaqur7tVG~d7RQ|t}qG4%1`6O~4xJB2P`#)9u^{lKS+KT-ekTkDn-Q>Q3mil7Z!*h-r9uJJ|!SKd2Hwk`I!;0@pX!O)BX<~E?$WRg0sZRUbthX}2f4wIs0u43g@ja=x)>)BI{2}q1Pjnuop;+!{7yyBz{Gtd+%{IML{s(EN8Fs(>23%w&1>m+3J0q&Z5k*0v<LR+X)uT(W$KLj!!pN9^O6VR5fW&`JMU1M)xOKJ>rn_pKfZA0HHDCw!o;G>A|FTDL4i$NlcT7NUm^5B%yTkfM5}{>AH6%UtGD-rDm5ovLsQT7!wd>xIV^Eny4|P7=Y~450L|(vRVGafw`c#O)v9_rzUhB?Qw&zp^@217*QqBbrDUHH_FY!EB*ETWv=i<IYf#8D?si=4tr#_C851^7GdhT-?Iib&TH&Q<PT>#IVGv@X@M0f?801hEQ*ES-&@Py!*oklBY%Mgoj0d69#wF~JL<5T#-Ta*#*j(`J~Ch)8nW1txc?OTyH42BPbv^Zw4%$5NbH&eCa>7*r$e4PTK8r|?6GJt!npaTaFH)Igksl?gg<=KPZj{ZvFS|y=mi!}qRH>C?q@w-Nlf4pLb&MD5}J8-n}O~Or^p%eT<LV_)}U{DEQ+VsC(&14-@@0isa?=M<7=~O`+;z*vcp`K^uczPKMbbU(dy;h{9G89V)6dysIX}wi56y~i?1i;`L?CMCY_6TT43hWV7BZsdS!WR?)sGsOI(Tb?7I4p3@71y0(-tu6SU|r4wFMlN1>*ajp8tyD$){H<tHmR&ihY?I}_vF;`ISi_u09g-OnlN-q$@6VLz~Y9D<)%Vhf8|=8>rn&0-lcEA#3V4BP$A3-19BRA7-si?aosu0w4OM)22T}Y<@7eVcs8CLYdJr4Y>fP*)i%qaJIp1h5Az@q-_dqSYUrOHmlLLoHOVhJh2eHF|B8E~TJo6&om}v&Ysi9_PZIUKg`^(Z=#ufHIPg`|7lfKcG=^EIik<>pTAsw&`k)fJ6>-m?skvGyo3GItMp5{C5`T*l2%s_VZlqCt$BxI#a?BIL<8@S~gtfSBYdj(>Da}XN`0wVbF}b37-;?tJYV$(KZcG^2i0(N4@8s6G;w*ldVngz7)*y%z{pAdS==^e;#8_&_wtv*1y*-a7P%O4#kSEY%r(O%tsT|sXY%F*|jD;;S3Spw4C0kPHcy$=o35Gzz*}G~{?S5Eam4Q-bZf9Qmu2R7^Z8=Mb8CoH3nQXUFo}baa!vWMQAai%FGnT=l5a%a<rqx6~)%Xf3cZh-5IRyErn;eo#ybo3yUzb`k4Waj2(E8WDB%`S5<v=%6FeBHo=5k0y5!x$(pdWR2dS+MlM+9SiMfBg>`kFl)bYE;h@t+k`Xg<*f)B84*d(@p#@EMRbk1~N3mO91Gv*Ceios_ww**E)p#iuY0h#4)!6a2+gOyw;mszX^sv2E+6PM0<L^^#~PILl#MQZNsqxl${Vh#28CysE*OVQQ$o+StK~NH#FHY;@{X|9S4(6x0lz_ZNrsp6SM=0n7o+Ry*PL%{I^)t@}X-xJZhiJMw-OZb9MDXB-iBlTwz40Kg`TPCn6$)xyKj-WdU?L`jP*ryHpfpvmf%VK54O5b>Q~5cvlPYE8Z=bI+#s^#lxqXw4+>7$v*RhKpo`!V(FlGd%Hx!&BX{R!>gdg_Px~Ap+YIr+++w1v_Bu-(v&9Wl%YEG+7T?)XPUFd==uE>_Jjn%2L%|2+prmGE+S%E69dOr^f(J?ig1QiLbO)*22gGWj6CIMR6#B-8!6+EmlZsvrk?dxR;>-jbD{_p=g)8V9;NWjRs~i)D;{!+@y#ei*B_0Hs;e(NswwBMRH(*WuCQ;$ydBEXHHlHC;Ha}w{N>a0ukpBy<_{e8yZ|T<P0%R%9TYh|A@1MayxHJz$aHgawqkXBMJ$c!VSR_gbT}2=jtF3YCLvy1KX*4mV{JrjPW9io^>LLklHbDcFQoR&=m-rV$ik@2`jEJ&y8Jc^H_~9V+1Ote7&0yp&}EBqwE$Be`0kLBdo>o9g1Zjsz9xBsF^6ei!!TxkepUr4HV_R;{GPt6J(97y{S#*Z=hG_Z;-wjXDsfM#yZXSF1*~SUYW=J=_EAiXjBpPWu|xCc}8k=?s_(jwEYrk{2EM%TK`x7I9f9OeO(%GZph6j;=WI))q?6zMDFMO9mW(@373VyNgVM}43|Uim?7OTz_Mto7#ieJNRFZR;I|y=Z1{9bSCke#GY|3PHh(N^u6t#qvdI>yt=hrGf6(`L_!kj>Xs4px+zAjXgv#aTO>*t=O34#lB$*c|KxZQfzL5ohi#Zj2@ZithX*ZQ>)tefS92CF7>Kv*PH6d~Q=qT1k(P6}SGN$+YJo}UvtOlTI{i{+UTB|qv_B@sjp>>7a^5Hyv0&p(FaCQ~V44<*RxWWsTs;^B2@(+W(T^n)!^M@VAbA>+d&r{s1bKjvgdfB=M|1OeCxUmeM2O_qTs{TpkjiZR<a#0FMbNj0}6ug^dohKOA?V_K|Q#_6y&GnTI+bmvC$Pd;yCDD5-;lFDdw1{bbQp3M=>c+rapOnoyQaNxF%^g(CwE6F4wf;9c(H>NVQ3e{$IFQ4Vfu*eacA8-*d|+(2BC_h-FK#aIfW%}!q2Q)j9>4}VD{c;a=JC|8vJ>J;t8DlM@czkU4B`I|Z=!0@QQfnrGM@S3t=@V6nE2!EV%m?_aW<e&MFVAbC$zS&?$h`hK(2n)=}p21#J;2lr-qg0FSz%_R_~Yx^fgUexzmma5zDrlKjYfroh{@GA}P;*Pka<C#rDFAF0U^vpkE)H+T`;A(IU6pR?Enfxh{FRM5+ne4si?LR#w_2MPEczu3WfAshGgH=iDy^7-(HN6_)B^^CxHWLH4LCfYnK;rZnB2g^>>xa>$l0<)z+jT*(tG(w)I91=m2&=16v2G`KM`4ff~E8l5j}NoS8Lh3Sz?75C51=5FPgTywWT9Rvd~!0BeQh?mO<R+O;_qcH*}yf-b43d*;C(;yul(;EW4c?6q;>7LW#VYe6LwcoH|k!w=kG#&v{GO-0w|0bdqM=x}&;MK|Vy^X$5hNcArvmYQGUw01?buIo%TE|Y#w=TUv?)?dE;JJ(@m`_+G&jt#pW>0IJz@fz|kvt9FBQ}&cAeqxJ5;9GGqg_7eQUF!t(P`F7*D%n5<*wDB`A-)*p&o5{h#Vr=xRCZQG2Ex56|ZLUwID5G9gjVo8>NQOnGWGxmfQ-rGh1Z>NBf*`u_IzNQ7%hY1l}aAogCnCaemw5aeI(!%W3K0G9ig#OV?o)5P6FVwrIucp<NoypbSO)6htQhp&t!s3lYReWG-;qa>d@jL2}b)Fx=tpFtYG9d34)f$C`DIu6sN6QacA?memv1ya4W26^X@WF_npNroK6GBEmg`d0*v?`Veyk$$=;hg(pH6W%e1g)+XmW0-L4~Wx`WWxOk+F0EcHAAWf)10?8;T(FO2I`@+T<vJyN?3MuZ+4Ione5f3+3m#*K!{4@E3cU;5tKEo%0o{6|YJ$+^am=)M#t7XWVrq#Es{%KrSM$_>{sO&Axp3e~tw|^*Xsob|UZ4z(!p7-Kv_w6vNkf|0IChE9&c1V~ntZ+0V3O1?S&ZTF!x1iTmyXV+2+Qn^%L8~@Zu-uar$A!Vucu;<G#I=NnXH+r9i~%u}0D%?$F7nd|0EXy{S<l0-3&3l+L7>9tE~xG__s(Et2(U6n6lfN;7&xeIFaT`2lco<W<HTy8SCc)?wwG9j2%?O>;#MW)EaVf?kQ*C@8(d_?FrKQ><2To@sML)9mmcNLvo7y8oBluAiwNnG<z5e!YBjQpz{eg1AaDwhM-wS)$_UWz_6FEb0F_abe`Qj=<1;r*GO-;|`H30}$eTM1A1HZvXHH3okKC*Et)|;==K&TPlOUE!KzsA|mChtKZ~GbyAj&+t-Vg}+V>d8#VVSBcf@UBTBgdkKDE3yjt6_<|mPk!A3?{%MfjgHElQ;Vy*i6$>I;J`0Bp-zS2zJMWd%{gP4>C?(E8Meg!uCJdX$aj{6d9zuGc06_ws&^TWaqLGNV!}b?LF5xtUSx<M$r9hy5=Cwg{wgIaVGL@ed_Haum$8Y9W!+H5xh$GiEuacab_;15%8+!(#*0FF9N*~pd&_1@|GGoy0K<kDuk8SNi=d!C$9^n8dOD#Cr923-{CZ!v5_@9AsnE;_E+&(K!XA-4d<vs9{j~32&bFJW|C}xT4va%PwFY%Kg4yc8g64ai%vc(o&f7b6C-DT^(aO*O)Dm7>dD~<GMbk81QZ%&xGw75V$NH!hd9DmV=f9XsvjzdUKM?z*0z2`stCMqgn<~Pr9#cH;gOyqro8sg7b$rTbO>pTC48{47$eWvk2eF&<x&9__E(t_c7@Y|KVs3;{AC!fn!g!<Hf#q@_(wofi~?};nzbMH2e!3$&Hq{Kz=Y`n+fWHx$W<MzBng81Pm7Xhi(O05Eud)rw7>(<`%ule%e2wZ{)3mQUC>-|)gqI8Gdcom19IFIRyHyEB?`x&+;U9y<f+92gko}Kg^_^JFUH?hvJ`LBXmT3<h@hWNbE8ID`q-dS5E#Hu=^7sV>5Bd#*x;dHZ%qnr&r9$G@DqZk-GlHFx4inyVLqEqAkjFWq#^&YG0<+7S>K}3VcIZw#j__MPIcE}Z3DnSQNG#7L~88X03CkM;LD|U9&hl_ziZY~k7{Pn4}8!4DGcp||3cZ@ZhXB@2HpAVg}|HLm9ZdT1z__+r;U+26#)(Bx4PYWdC^l$QT(JE8ZS7wl1zSUR2q;U6rO1~ycZW-gf2TdXX$%+DUl523LYoWws2a!X}bV&$h1|Tf!-w1*)QGVqLBiDCO*m1M4l%!f`II;U(BRwzNQp>I5ftqv}cmWLoPjxsD$+EvDip{Qh`<Qhrii4J(z_Pb_OISqv15SUGih&faz4IvT^ac;A<k1z1qg?=kG7T4XGHucKDQwZ~il$kpuPwg5K5+>d<BR?$#<bA@ytnsKOJaGCw-R>XstMW2IJ|E^w?u(E)y6-}2mvBWAC9HV|kJ1IlB<zE^lKje6KYelchuXRhaiIN)Y}(KnSky}5qxL|+<`8BKwXxCl}Kiy63nxw6`r9$3azBF)tz4=3(td(lIecHlCRXM`Poc`BSvg~97n!vLR>ll+_BW0w|q$7I|&!|->58LRbZ<6dP_s-y|+y82u}1wFmkoJRJ^Id@VvVAz^55Sj1ZbWUaGHAHC%pkZTd(+>77;4@IBm6@fj0sy7m$94sV{|t8?G!SQpQ)-97ty~1uXkR^BhYPfti9yL*9t5LfbfPvpNd{pdlpW)%E1Y(ew|p@~C6_$#vqdHUym&y4WY$$=>pKY!6)e6MXmOez$e=|e=_4F#3$Pi@lrgRa+v&}!hC#J`V&Fa_{~1mPC6%fV$_6RktpeJYe0uNNbd|Yd&c=MO^i$%2sQU~v**Z9dqp?KLrdyIRi|hjnTR*-zfoZGyU34{04o;8oaFofkfPaW>3&h$Wq$__U<|eom6D$ZZnLtJDUp)Trz5)8HmmyT}?sJcYe72%>!J$f1{(jRib<?5^I_{(9S2xVXceZe(D^EQ&5F7e)7an*3C)=O#<9E)h5j!}-*GhH4z9JqahAD#%hrdt84Z~Z!5`sOjOvkc4{F8NxY^nmlNy`-xkJ>c1c0%JsEg{zd>}m=3X*_Qy^P&(-3qx{<E(uFh>GIqpdZ5y4LbMIw7WGk^$d`t9_-?}fnMAufmr>-m_^qRsY>AZaPWA2!<sI=<^bl$jWW&lJzGwiSi-F}g4xH{^4-#72Rhu}l6M9bRtE}m*0BQa1>masdA>CT3A}VAPW;n|9t4Y)kGewoJ&J=~dU>-_uMW&ZC*6<n_z=ACm<Sjh>*M(N8P2Qt9CR-~Td{~y7cxShIo;fP>rsK{}Vn>xc%v*B0VT7h8{^)%~Uc*s`K3L9gf{l6l`8{rW7^qhc?5VuR17vQs4b$aj%{7i!7#g@GGd?cLVoKOmw#_IUqbbc%ycnz+ol%cvpEta~Qb|LrCp1dxI!b9|TjZ6UM)?U|&Pe{QGMt?xa*k^Ly23(@e$9kO;h575*&KgdQc=`K5%UDY6O%I&6Xs~Rm_<Jgygs0oqk@2L>2@KpzpjzTbsu!VBPn&n)b)vY*pLD0q@AVyX!$2`_BwnLT=nE2Z8$STsO<F{3wC|bXBb)qO&}oP!@~q>{FClTipN-1t%j7kW>bKj4KO$scxj!Xgj%LobMd`^zeJirHeDTi84Z1gNux{#uVBS+qpG~%qJ!ICWZjzYo2iOOP&2@T|FH5zFLi9$7kl33f*7aKC=>lr^1#1P;-PBE$YQrDwp5+B>^r7xKkl7*QidZwW}b@Q!_&6m9IfQl1YE953_+TrsLolp#mTwFh-l)qQ;7H63df}&v_kXy_XKY@htBo+vtM(4e^6EPEKTCS1KON~BS%uFqh}t3dVZpY3>WWL)yjonZxQd1c|0dxG}}_3j|yh`-qG$f=T7!oPiXn@AXD+o;tW4>r`$XR#c}4d@;puDna4(3rk3nSY-|(}w<`#R2z|)mLIjqx*QMWNp1Ap&^wO2#gPg}z)U6GGup#n_*PgF}ApMTyW$l}1<uh@AIkrzdYtpU;UdElxra)8Peo(axoJ;A$uoeVKWF>H&Ie!F`!PNZ?f`$LC>4S`@t2p8JB}Fy{CZhWWAkx-%;<s#$MaDJnKvLN^1xT=taXWPJwNKB?%8Y#sct1!8d#oz{6Z2aF(=~W6U5UBs0pJ+T7|xJdAY=NW2`)7$DV}tZbAvxMV37!3RiTeTSXb(TAySF~kkUZhhnfiXT5W`#Qs<lAtud39X|_l|cv13UFe3~dUeK>nz~n>&QQ4n~lu6Lg&lDSfa6C^NUk8l9B;?0cHyAuI=5qHiyyFY#^*yh9I}AAr?bU~XJi|{m%&YiSG>Ag@WuHvM!(bHJ54#E27H9(e<k}a<0`zGbM*y%YhLGv2Ovw%3O~QWKN=5>;aI(77OvkD4v7$PrpH1T<Bvm1vKysm~B6+N!!7=e?*>4iGklKx#GwbLU_p#nC_@kNovu8mEaW*;)d!5wDRa=~YYDw>A=#n2AWOs<Hzv43t8nj=?N%DI8wusNGAW;I%RzCJRqIhB3KoLdX*y6!yKr=opLCGv28_aul_WGIuXqefxnKtS44s3s=^5#H1h@K{3G-t&XL4Q;i-99$(#n{#{d3At{bzD85CJZ#BuR)|&bAqnf1sSISBuZmQm>B)>0`rQi!&Vh?r!3HF(9{#oaZ<`%cr<5EyBJuLKVKbVdC+-({xWDCi%y@-6JJPo_{TSWBEA2K)j-Yjfnj^C?$hSzu8^UVw9IKX%E>!-(>Z{0YY~S1MZgV+kz+Z;*QOE%_{D7X=DuY$wKt1jBdH1T=X0u0IPPU)@46sXe;o<v4U*i6&~`1F@NnI{KeRj@G)i=sBc8@1UG%!%A-fr^EeFz3E9QpM+FH9Sb^JC#)*y@`5cIfG+cI-7AKKF)tA2-msg?z<9^5HmBtL$=?sVpJ5>5~p0Q#=NZ;0UeOg?Qha&AdD<-wKVsnSH@<{~j52~H0apw(^Glt9-JvL%=&C3ifqp3U<C<xUBH|C0_J!_pf-kd*{Q#e)!a-h<X6!w?UD2V6D|Cs+O?KUMgZ2V4(?YQMiVV#<R>wuksSYew3r)GcLdt3Rt9vYpRcpbpngX@PC@Pl7r!;Ju2p1kb>AGz=CjZtk{8Y_Fsl3PKfkFJwCGwyXl|?fqE-rqO;C9dBkpqt*DmAz`9Yw<q&m?0A6B0BzN*@y$S>ii{J|Q*p`=_h%_)7E+#w>t7;vc?u3Qib1c=KB!aLMz;7@SnJPL7^9(;w<kd#O-Y}~6n0UG<%yT5cbcFFCs(V+@<o`JGGUNYD{B~|ge{FHUPizcfJ7rh@~gzxz1+Eh&PJfxG5@zB;plr|PY^-+MmUMZq|0R`xST=}H+SFOak<@sjxFFg9?*Qf!7O~A&o32BV#+i39`#W=5+;*)^-gPCSBf7}y1hp~GfIb>;ik_bqqzpCB3DW!wqVmMa1sbaR0O&-{Wn73N~X9C#Eruc5fS<rY|sWq0Ep%QPUVt~FoXWU6Fjw|X^iKerCxUJcX>KE%F?jAyL)HkcPF8y&!!M#jL{<>4pRe^19}5*&B{i)O~he1r**XX^!G+OcFVJDSS*r13x&L7{0Z;obM?gwU3kEj?%nCI<rVnKNEbsc>0X@chRX(qyeTT3h#pz6&h}Hj_;$LtjL?0<={<g=F-j}nW0+hRF@*6gk2JdFv$7(D-JM&@!lL4)R23*WLU%-Ttw^7%NYp{LD@0@L*R(pRKB*dK7V)XbqiyNl&W;p`{5Ku2&P{n;6;p3*eIsvxWu+LqCL!%&kOC={YAxMmL#FtGGi}J1EaUnjzgtIX{owm_Pr(dKIChrKdJy`X4qbJ3aJu-QRiAc*RzCUAKIl5qM*QyGY1Uq_zlT&sF~QF<XSz23O-EU`rSGT@QaxQ_cnPOR3q~9nN@j(|-WZyTbCpn~GV#8FYGZ9S(zIA4m*Fx(5ydrM6WSyl?`Feb$uC);)W+t9g(sAWq!a#g5<>_*$<rnBNuHs?`L(|~))=~+Ehj@tsr?B*Nasx@$?!G5<(?X*4q0d}IXCl*o@m)%N{Uj(mhlRCjZ*bgi>A`xD2)SQk$E)uh}q~+XI*{q+fbMCL1u5jp}Su6tc$3*pgvMTr|>jB_sbiwZfO;x|8~L6dPt}0bSmGj?KjIe$cDMLD)Wx6`t3sB?n@X*wo(0cJKsWuLJ(R@eg2d_U-Yi@O&h0A8r^Hl=`YIqDzuQ=f46kLf2C4>jk3x~;j<4yS)qp}=yJlhU%k$XDI=Wzp#4bab1Ca&WAs`b#wj0-V1RJZWWtiQr0lXpP-9K#-aDCmBqMQU?_KjibS>2D_LeM@iG=$Rx%#>+iqcX>3%m2pD-j`~`{*_Ee2|J1)TE55D|1;E1zEaVJ#aKm!iI%5Hl(`|ea6eE-_JfgK$#$5+DKiatkl!`BAl>0?&ZPwN$XANdfWjMbjxahx*rW-K*9ht%~zp4B3Eqg*p_#+Y;=pGRjCWY|J<T_R+?Tl!_+EX9ThEBEDCf2c#<fWusgE8aLUV*byyu3mWMqaj}$!~+0(-n-T$>`ztyPtm*<kw$Ls0D_wQHzf)xgh_z$wQG8)vB*Q{~Io4Fbbpe*-h8h9T}7PwFnqzgr8qIs-4QlWuOR|CT)C;)-0c|;p7z5M>!(E}5ZFes9ODFFq1AXK0L4J61kO_TW2+Bu_)c1ovp+81ZEGQQ{b$+wP9Yp+M-aUX0jPWrG~|F>_#uO45%=oVe2Pikq6^6Nj;Y%Utk`rx#7LWlMJO2B9q9z2jph`{N4D`kbU+9<7mtkT*VpUd}8RvTx1Zf#Ez;PhE1t(S?UCz-2}$=prC*e(X=W|73a*|3;mf|?S3gboA<calIKNq<>JC_v7k=)v$tLJAt1uYzvqixK_o2}>uaKu~E{SK4)%-D0*t@pCiWS?6{#I@=9#GL9;j>Z2(-io^)r(OdJqolrLQ6tNVpMq@}sutj%5j?<awbTB;7K!L{%Ra7wl$34vqKcLXefIyv#&!>}3=+A`DE{aYkn^?G>O)p$npwFf~mJ9MMe6H(G;RC9;QU>Hkoawy(TO}WE?A7(*_ojXFMakEvqk>jtu~=qL+8aXp1wrs9NEtriD-7nqveK^Qu|ycFLq!1bP}Q|Qn5wcqnF>>37swJhQ19H~UapESki&)Ft!7wlE}YOmp?$)<pN@a=KbK?Z1n{Z;Cq9__`AqOc_iQ5t!B7$iqPbG3crcZx8$g)4B7jiUbI8W!p+F1$S!mC~jX)m^0}M>M0rcq$vQ#2=<3RV#TSL!>0>|UI6bE9@y4aN8-fa7-*t)Q2t8jyGO02O^bW=wzHw3SCMNny=>jA~gg=88QnB7Iqg*_e*dmfFV%NG_Fe_hmdo#oc;z^?m_#nCvLCS~7DaiY$Ix8uHsKyWFtP**OeVqHYjsEEafbt=kb89N<HlbG}Vn`Z37HXo{Eb>vqa%DPy?LV8y>KaD4$(;yJ{azL6;HE3XMG-$9PT@qBp)xaa1&fh6Wn7Qso(r^%fOa-AN$Ccda)mVejj;p;#x?}Zq9HBlW5UAqn3Q)yHvQ!vjja`jxT-DW>9dO`U92N&Yq^n}e+ORe%)~slWr~+et@IXdY--bko#c_QuOh+qo9R@{+AR$q41XV@cZQHoIR|j@6!~%U>1>zARoW_l)+LE%33RkI-LMx+FE9I*ik1q|DFWRc}u7^QgaW&}E92KX+V(Pkz6M7OxSa3lS3#y0(&++BrXmO~EEp^jEW&Hd7jj*647Iee{=`Bavs!B68GnF?}73Rs#-0nv&E_brJ0dO#wPB2lq*gNT3eyts+6zP=jzG0X95xH_{xCA%5xaX1~S?JhY#YcEno2sy>c)e8|9G9|QKMF!{S){|Clc~SJiFcp4TslOdKYg;o>E!gc(LF*_LRT3UBn^}$D-^XTMX|gPimB>eWK_DlQWz+ZKs4wE4?ySz4w4Aw?Ri_?j<?~x!1~)m8-~f~Y4W%(dP+mkFhphDmoEo{#m9A*J|qpc{yv(x#%L)fIAnnP5ru5u=-vq2w%|zXgfE@7Q_?r<<{Se+q8PAA=5y5YYMuJyiVP#|7pny(rLo)JqgX%)bYI96g*9CICGnCgNQ}7aD<Mzq*Mek9c@j50E2Dh);HQgd0SyHv4c9n%3uSyAv5MxbKOu~8Mu`Cr_=zH=y-$03PfBoDe_57EILopHE3r&<hG94m)5O(BqCFd=qbs`}eh5<(j(zUkOMyNf5Opub9+!aw2nYuh6CU@01Bg&#FcX;j!I;-Ll5Xgu*<-^PgP{^!2<{`Yu*R78WONS&69o?nAaIjUdwO#H@oZE>_a1)p6lp?RoRNzuOuV@t52FhwCX72hqUn%FYd8-ZS_8Za5uW2xRCm@Hd$vg*VB#r*V}X&TW{1%(Ka8er9r+a=4dK^!8FdJq+n&?O`6zb2b<tKx>B}l-g%Go7fHn3@f9_rMh{bP6FP78Ge5@9YgB7VWyp?i#>#5{krKNUq`yz)tL4<#iS`qR6gxP>lsatR$rlkMxV1`lX>&*7_v55r-v}_pS_3HEs=RVkE+t|o=wZ``kZS;Q~XQ#EE(^8EE<-z`+QMzBD`d;-{>6_0*kB8WK(q_?v)@6PA{-Jf?BkX@qcbs!zkAJSe|LM20y132QFmcve8qP`aQE#seA$ogD`;SJsQD1#3HyZ`Bx{ID^9O75$FutKLcy#L3!3sAT3k=PJoDTj22i=8rdfR%UDic?0NSR0mO6gmWEIh;HA@mp_jdH@b-|%xztYw%`>O|fQ4F-y&z$l?yh?Mx~!>0=llEFdpprdvk)U9kff(Q|OKm4Q9p)SS5!o8e;FX~G7I*FMx?nNYzOL<TZ8YX}MV4ZzT+zg{I48!h%MTY~NP8RV?26-&n4PB4xGL1~SDyAZ)8YFmJjmfzQjfO?#!)fkSkS<T5ueR`>I_mU(JRS=Xf<Xc)zEqt6?N4H0IT#HIC6Is&4dns>7xG<94|vKpI%>{fzq%t25}3O`N=IEbo;Hc$W_5*-VrgAVPg!4e>$)TF2hPTlX!p8@cT+c8DicN-78?x-3=RwoZd;w^d^!!CD|IA^#aE^QVY`uNiB4gYd_EFa!EGV_2(<=#5$Kk!jq=#966gEL@tX}xXZymP<nU`>CMmt|7rQISy*9sAb=7o*NM?J<+~3?GpL7|RkPuy$MI6$zUIky2#j--|SI;G0g%w4R=m;Q*k3{C9Wiw5kt+}CvZxaWs92^rH^@(tt>mirNO?cPkQn|OX!Fes&cU^Gwk9K9Qj*NvnUQ)Co>rGfQQIxlXzO?*le!r|ocg=@it#|8hdiASSXrX9%Zgs3KA&gYAF!dHf*V1p^PmG@EKlw3tiPkPyqAxB!G|<J>V2jK6V`&w2Wm>DQ4ogOR3hSJaOtWWlZjwmu#FB@>(mCd0Jk(fqST+VjX~obmh<Gj`T|@-I;QSo?jB<e|tpEJ+Up%2zRVx1FBz(KChm%B)GK5x6>C<1r^gRdD;PW*+3H|Q}`y-9gS;iX42w%eMRb1?7BZm_!75V&~dX@8bTBGtHQ1~a5lz+0`TX~D+X{-*Veb`m9+pb?_wA7npzj(d<YKVsY`SJ9&?QAd7CGE?_`X#o6i=+BW&K!~U_-PlC!}*G(#3Xc!CA`r2t<_Zc`!P%rp)>fSKdH0TV|^ITWHK2^LP6JRM`$%odzV*PH{#BL@LaexmiK~D?4s9~b2%0%nwVk@j+Dtvi*qh!krwG+GQSAJYQ{BQj;6#X`Gt3k(95JVOoj<d>XQ~MDH#7|QG=)9o$u2inBa&F+z<!H#@8QRdbFJOIyfkRXbGhu92`u#fdYsJ93+r1m=iuKqn#5{`9cvs8sU>Mew}V9%!KH)F5#RtQfRBB(%n|tKkd(VN~ufv>H-A}9Kbl^o0IxOxBj54Z|SV`d4210*7>&1=wBhM7S5mYJ)9Lv3!lCyJxci1{>MtCeUeriy*h<6{;QToYUytn))@DLDYlE2+{3?n;El>i?v=L8mNDmMP)xY&YFy@`cQu>t1qBQmqJhC7qS1x2*4_xm{df-xB(L&$*!*OG3{l2^iAUP?zOZwsB$%l!8UO$Q&;p}C02~|=2?X+RJQj+QJkGQqBtnVN$`1w9P$?D^!ZC<tB%=%?&KMv7f&obo00uH-T^tRmc6z(|3&7S)z?&cRLPMg8GMcxITUvQBE{u)CtX`MSD9{(&l!?N(#TLx#@0#X-%%&jLY@A*d!S_dOHKg}Nw1*|8Bho$5x&jzO|I>9B>xT(B*nouDlk1^fsQbX#H_r-1iYiPj0~bcT5lGimnkPea(V5B!B4ly$_slmh)Re+Wcu)hifIc@E>L0C66b2?VWjzJDl>&~meumJtZ}!1ZaCO?9kl%IRg^os=UrnW%2uo6o=xn2E7RwQ?6htljCWj(<cuc@>NQss=)!Dv@A|M0gNShd}U3uITuEU0tw8<=jYN?q~85=}$U1fU_^3fGY?k=z{viAXHaRym6L#eT~%;@1}7Pkk8?HRlPAoVTDDT2_;w|Vw&hj*4v)VKW)ntn!}0Z^YwpsLmfFwGJi+w-^36jzrf#~48&<X*IN77p~+0WfUS!^&e0Fj2Hlg*Ay`)T$?>^r_n<8HBehJOVg52`9rb9z!QAe(rNnegdcj*}p9S+`zPVu#w_K+PUTJ<M^%6s4bF4fLzNpP}w^#W8#ySi=5N~xQJXLi-CvGspylt1^JVs&%Ejd5OqKPyNpvkXe>ko13Xq~$Nk1h1DzXl+~t0IHjj=gPU%O4s*cJd8Qp3{gxznf61xKTXx>J<JQnIH9i_BDlDIeYeR$(CaB23}m{mS0@uPcFU=}NUz2g1KO<3D?y=9kK)q*NFq*6>)s{rCoyw}IgIOx70^{P1P1aO$XCtpc_O;KpMs1yZ&JwF`5;qWC4=i>~>5fHK{ORGLJ+rX>9T6F<cs3y~f1oVfwp`o}6tCIH1f`WrbKS{|-s!pIeRCzi5pg6mRwSZ%XiM+WOgeZ8$PXsMfcwA;Qx^#ahU?5NgfbZ{jNt7B$!2dNnMF@K;D5wA%!&7zSFfcbDnO5RxgMe;kAwwt7tv}_2cZIjL!nsc^Y?n90*CG&hzXC6qKG)tWne+6uq2VVnf<mVd1ls%oDUry@_2jQoELEHnzdAr?9!*6a*HX1@70eGL91@BAYyCQ*NO9KsI=9FZV5X(fDH5c|17^?<O2KSKUyF-e{|W9u4o(+#j#!&v)M?kQ#Na;R?8eYP!s>!L2s@4E^|AI7NR=$lFf<~fFUEAXtp2Jj?chMj2yR1o5LdzlAm&18Bwj3Zgfw@r5Kw0~4oXcf*h*r`6V<YTpCa?2fs9}|Mw8>HqFM#pz)rP>5+DN~zRJF@aS1rWF`)}(gc7G;Fx>`iK?>TlA0(X$JVU2&nR}&Aot$8|DB<uCI|%L2J7_od0NwGii>8kS5)=n$9h+eTqK%!hk%>fm8?}@1?nK3+u0|WsxI4wW^q<@a5d&Gae9i)%Cp#H5I3#5nKVGyj9D|oJ<u7jjSM@lSrc4LrZz<{u2#*VTB-@R;5p?=n=sE`m2NV-R^O$VvVKnt%ybDIuhsX`%vw>abzf7H+FY*=#h2(E}i+&PCe}EBBuS4gtA?t`th;k3;TVNE&KXs<$>CfpUV~xuT4~VUX&UotDkzHqw`7ES!uswn?(AE3JU16l@;@42zk=`J@Jc^c#>QG;;4^-R<XjJk8ox+IXaPyyB0B$CU6oF9i?=^Vvty7igt782ZzyldH7{*LFYC9!vuti`*H}EjZ0^b)KQXZ7v?@s|>yHD)pbtm=B-_lx)LSk1M2FdN6ZvklCt#foj9HN`XpM3enZ2OB0c0H?VC%xOs*s_L*DR_(!r!3fUCWs^NP+THsD}-}zVI9TwjtKvbH+6uj^HL@<z?njtM{gCZR-n(Db$~jNhio}!r}WN;*%I)7q7E#^1N&2dP#}rYf^sHZSIV&$g9Z`~2%M1p2$=w955_D4@YW)+dPHX}-4z)jOY}$WS&;=UZIe_V$jl)2Mx2}y^%BrqV!|U2n`KN{#t2H?pHS#0xGVX2R#dUlJawa9y1K1G1DAZXG0v(qzLtRyh)B@%rsEG@mRNjHr*zifC&dnxoi#?K`_AXL0yf<z#?s9fChSr_&qAZAUf6(XX_%Rx$`r^2eTvw#-}IcRC09*)v7g6^RA}Cx=@Nf7O8~dYM<a<j9O~vw4;>aE45~jAvi>O$)+z?5P($)D47#)Y%oHTUk*WN*pJ(Dgv&-QR2!%e~GCurT`T;rh#ohl|V6!e^hGMcov5;zYhl3yvq^4L;k5{9s+q<>@ybD!?8`ElhPE?%&hzwBYzgCMOqcZU_L+Ihw%kcrHAzt9kFll`ZF7NLKs+)@0WdRr>oK!Gzbksc2zGD-<>Kb*iuq?aPwj?E~a?C-C>iQ;`_7a$@Uq+PexG|FGW^x(H)u0KiD`9N|440%}?1zfRy`_fl-^X#SCnU`;PF;#@6C6Naat92kk}LjcO4om8*@M_r9sK26u2l!VmRt~%AP76vBJRuZH9)MPPC!a7$j5WqJgx07*HVRN$^-RZvaBOnr+OHpXV`0oo2Xe|V5)+o3;x>$r|#2;6O525lK=Z#0$3*?*TrXOhY<<wjfCqwt`c)BrKKTt!>PnuV3N&TjMI$NeFvwcsNSf+fAGC?DO(vI8%T4_@)M+<4U1DS?s?U)pxq#c3ax?Sdlz9K4D53j5Aqzjh&})@;er+G7V3zG+9hyueAm1O1m~Vco}ZeX^D-Wj#>yRj&W;7BN)om+^fJ&Jx0V+K@(`d1S$anWLol^G&v@44_=4`?a7$d866-+BgPG;hOB|{VQ%JgA(Cfdd1w%@J5Ag8)y_DL|dGdTZ(q5PnMubz;9|5L50*p{8mO6kQ0V1l;7|WB_*RC>xI;wJOpDx@q0T5tI2?L;qMPl$UBTmZ5H^d%fHl@H&UJ9)!oi3g|9dArx!bhF)9uNfQGC_fj<7Mtq^l~3t%>NUd$I3A`X5{@kkDcx7gZ`#uKNfalnLjZuI+5499@(?#@(}O3ziCd<6%kp6>b)KQTemF%vS)<3W|9i09L^tqUOkl<8TgcOzB$D0lDso>OCM@vTErnDP=EoGclJHLV>Hh~lxtI8yHGV+L|bQSP3`G>ERBXrMHkjAgI^k#`FERqI5)gO1~Q`@VaFh3;3OBfqE=I~!)6(Vz#gwC3F1SrXH#>j;DU}8Wm+22H4s)Oo<cIbLfrDW`3^ROyEVzi?qu;hI0ej$3?t8!jmG>H5fr3(!78=Z#JIKPS1nl(OveJlWdjL;$!rX|y+Iq<ozN>pj(-3#5M12T)kcpd=8y(?U}JLH;ahzKvht}TSs*sw=jLOSKa+lF)a=sL5ly_p){2<}l<ioTDsqf&)Ky~endbc8LP38#o8(0+gi&}bI3F);8$o#~>9R&>AH?Y?z&tcN06Ej-==86E#Aa;$_VgprsG5mtwOp<+VE$N#WZYgAC>QNOPizxMy8Zhdk}$%c!XPEaqR!TpsN*CP1EGSCLj*zRSQMTsz^CQ2aB+KbvuxAH7}$19N-kuN$B;>eX0~x~ebaleQy+%Tn*>KNY;W}9;k@4#Cwy1;H`rbGCztkBfBH}Qh1SexK@X#KBHFg_HA8^$c1aFo2lpmK;LNlbWNbMPfD(3K@@_O5qi6$i=haYUL@D8qP1F%Nj!SM=Sad}`YAJwV4^C_S)|vQyCiB0b^22AoB&lVQ9jwzOh#e;Tiv1+j;W3FmtC0=9^!jnHKU+;nE&lA)6tQRjVp|R%Nlh_nk`Gxyu$pf&=OpG&Y?z>FPXM-hBCg9mWnZ0<cD<T~Q;!@tAaqEBJP>hBraIoIO{q6bJaP@^<n|cM#Fjl{XCM~B4n(<SJ^JFCwm|UQOg|(=!-qRs8WH`~PG`f7Lsh!O&W(j2Uc_D(XU(LH=aOa~eS(kl$<AfRCOP|7ZCNdlOCO*-fN4q5BbJWxLYN~Bn|@~2R`O`MFF<C7z1$){CZ;aUp4y1XVt`irF(HyPk)!+zkipC7g;OpTAHU1-%d>>82;EIHLKkE#*>S8TJAq^Y*H6PUGiO8oa&Fw}_gDwgjw)kWG8q3%*D$j}noiSbm|mD6e+fYDVPU`5YUpyl9BCRF=;Q||Ap|$pt!KH=?d%g9>ivH(=k8z}s9!;HpkT;@xDF1Oth<-!AaB%9UHz2DwC85FU;RQQ&}ug-j4>Sy-{QXcy6<`f^h6dfhB0%iAwWYZ1o}^tJf6C_Nd?2`!LI#bcs6L^WJX+><-q<C+^f_TY{5wsbDgjgGLJ4X@^$E}Tk}Ahp`s&+uTy6U?@doc2L#KKKnHIhKqF0wZ{<1negeCQxYP^f^8QrNZ*;?2@=SoI915}}pDA!4^Pq2gAkauUxU}6}UL<-u@;eq-Zzg1}o1yQYTS){S62V8+uob#ai}jO6QwG8K5Uf<*PId^#@<XBysuM*BqQ~bo3fQp;T`lJd&a<4DxI;P|?c>lXuq9*Y70v~L(a+`@i+v6r-LPDfMaD~=7tt0(e;{xIrI9e$qajV0M90DAmNAxcGzQ}sgW<A7tz!tXlHix=+b$7SqqYnr#`yTdBt&`nf>s7akMEdcf%3k9C3()2=3as7$)!jv6yDcROd4U5$HFi(E|x~O+rb)Y0XRmRU(jbrA|}6n-iqoe8{npI-wr1dFX6GGv9=UCkovE=2B8rcJT9bS9K7|O&~`M7bg<k>qb{<I5fq(s#H3+L0`uB}cnZN4(`@?SAS>B6bDOwmU~sLF1&pmwXcSoADpkD`JsxK9paI(Q3B>VF!NsB$+0WV)!10*Nw(@LX;HcmQkdTLqA6!9EfDiJulsq<dzPu&}9nUbXlJJkNm8d!V)UQ$krgs03UKKcB0p-xLSihXdyxMTeZB4eqKr;QHfKRM(L@@2ppWF04+F_hdQWxVmoh5cO?^{tZ_BLxFjbLy^B6>%>=6WzB&uayK7u#B>=cjE!{+kKepZ8GWg2j7Kc04`<tSlq~82$4H?ZyKI(yY;x@G$>&Zl#1k8dq=QmQ#12YtXRs(+Y=`_Z|bTzoLIP<Dj+j;``+q@?fk;26n)Yx}2AyPnSxxsQEY$=AeHHGE*irPA$iLXvC@IgJ?k3QHE2})gxKx%(41k_LD-(M58i+PAHJ<coc%^E{4{3EQ^k@D~a%Vx54-5u%(wSm3W?$SbO{|?LwHK*(OLcZwI8kS_=kNf;h%C|Eax4{>PZseM@&G-<6u}9tc3R#994Im-N9j^6jf(h9(noEh=tbzzwV=$>{(wscA()estduP8;^`Bx-l!;1YZ!Lz8LD-fK=ZLQjH2gjMnlrLIro34>PPf>Dxidb;#QV*wWa(e%SL04bNF4dSo&6bjBe<TZ+3N%wadpcOwm*J$7!bS0*jpkFc%qsu_FyZ%M?U1OBxjx;{B?IRGBo~x7)+Zwd2WQe9^5A*Kx-@2#4Ovri#gQD~zEt9+e{3j_=l)TMHXRr)EKv(!O1(PI}z>k$9D-B2$jFH=UnG2&5A^E~!{rslX!qgXN3`(fI7IwgBgWfLYCxC30fbZ)ej)_T+5sjX7yP<y>zI|D^<*qT8`vpDqi=wC%P0tQXX#G}^VSAP8A&Sj6n%M#?j!2=9jYGWP<5xO<`^H?GCncs#{a-Lz$-LEsK86I4Zh_={tf&_RhPw_z^(>4IOrYLID9WlRlG&v@*J_NAXjIXa1_UgKT2w9N6GZ`kLm$P{Rv*)66<ZTPQcsgtB*bg==QmvjAtTn|9wqiT<y(N-2&qWsYJ1}2rJcUhwB#r1b~tszXdG_0gVGW7U5LGWchwOSA%;b3GO3bi4XY{u87LZ2W^QKQy$a2|iX(BUNXlRCW&I=Fe;(p3PTaKZ74E@i(P~Q242huWawg-*#u63#Kdl`pN2YR74{2z4Qre-rYPG)jgX*blNqbIR?GZP^hA#g80#>9l4VVNt#{H+7rE^feSCsRJ84(NYtp+Xv;lo}dnHgNpt?Qh{x%n5VtMoYxKp(`{NVWxt6z5f*E1c!-FJ8KKNwg=$1mpX3#w?6L3)O|rVe|;4PD{&qhm_m5^0F|HjJcwEA<H6T+=<<8T*=>{-|{okOv&(y&1qiX;#!ePWn^jl+MS(`qDLZE&U4&)Mqp)Ne2Z5khEO)GrmoU|xFYFNq#RseN|a%s6TqL{iljYIkdgGsQ{U$!S<xJhlGAHx)_{gf_dVQVDT%!O@oT~&iH_dW#URsLV>Zi(o|*L@tShi2($g|^ZnW)b>vhFj+#%rr-mJC=5*>sKBoLtYkaO$;$^yEpl;*7&D~sYd+kvetfbvHIktjKf4<Up9nzRvc0*V%vLAcK?n&^-ArE*s&P>B58PoLNUDtnX(&%a=VLfS-5hb8`B1x1W1Nf`w0EOK9eQbeXt{#PbZT~Lsg`i8V2*%s26u=f)8S2NZ6PadS9*9oe)1+qR$Q-cOC1U<`WWN{JuXyU^>1Z}HWu0c!j75jvTIH|^m^y~r#Uz1YoIKZ!@)R^LyqI{7cDO{6*-!?ON$<}xbG60F6Ia;GX!<t-2&H$sXVNZy+K(6LL)P;04x0018Jqxc#V%j$2voOb4X?h+qWZuUqL~&BzQX%+8tS^BBpX-q1w)YINYRi^kuJoX-v=dS+zNH(#tvSj)a~XVIBf^(%^@2~mW4D9YtSGFM-Kf8V^g(T6ksSdU(;LaWN(y?<4q?PWB{VmFMw4M`y4l~Rg*0A76F+Dcw&JtGlsxG7WSY(UT)zG%FBR>$>ax|4!^K4I_zdOnrtc6%dQ<5mXph=~hM%GZL&7pVWfR4WAyfSK4UOLVzARikMqaBHP69LYNMG#9Jm~n32UD75@`BhC6Wsu#kEQZm@mV@p-P9Lo5tL3QJj<6u?j8Hb#`>lGtiyqb&JlrBba&K$YdpBe63AUMuEHFQn&at+wQ&J5)d${PJrj%)T6!;<5xuak)tre6XkXkwsWXB(fOfP2vDYeTuDr2zvyB{>2A9?+gzh#GqElT>bc+M;HURdY4S1?4*knLvdVx$S)a1QqHj2kY#hZs8yJxK`un|)5_61*ep%@Uy6|uZG2AR}Hth@vbaw*5yHPxy~#Ha`<8*rK6uRd_yp#EF^GFTE0(-Be$q|YIXncMj%>HqN0n)I3fUef%S``^o0M$^G?+8oK5-PVDqQBx9$-MI~=YAxIwqA#(wbkC|`MW(<=f(ftG0~z}Sy2Ou;9oMf6Q-TmcO4iLf;lyRK{$j5DI%R)v6Y%kyz*fV_v7lBLKUe5ENh>orwOI?|eP|*Dc0mJ6FE+72_|8LWNdh4u65vbOQjVcT@MeRKTpvxIVz}e$Q~x9FT+t4qcWdl4f3GZvj>qiKPi3>Qj+mp?tLGUH%Tn<U1fQjlwWk-5*6_kz^m$zW2>dJOUaEh5@9}4Tk)#EZ+vK7p{l&<p>9hp}6#MNz)_xFNX(t=;R{4-gI-~o*tfo};Kj>RsRPtv7^3D6Ai1_xX#3Rzj_u}85xQx<E$OP2-rL}le%0{uJiX#c92%oZ;=i7K5ePOVEA7h6`aS@<sRXKekrZzLm$>Wmrg+8WS_W?~c?^@1La`;s@j?Gn{!TOnX2|H(zfx)Yp=tYu4gniIUol()@3WGNis#d*+4RLcKzFm<I(5pr`8d~dC6VKp=nv#s0?VF8yZxbt&<%xNP5AWdeh6FnkMY;>D<#<DweLQ+4`n<MoXGE6@9sb~k`px3iuu10Ae?*u&sTw{V)?W)ftZspV<2W+G0U|Ha%P3rhlJbY-&JIFK#+%*>0=%(|7=tm<0j|2LZ=2|gy@)($xrqjt^})og9_-@K8oya7Rjs6wT^6R+4=$7Al#zoj{uzkq*_?jh!f@fK2Dyi;py7>@Gp1#qW9qXgp8EI0Q&@e!lA=X@eagN~A4raofHUL)X93UEftZ0RC$(s_hv)*DO^x1}L!pF;_P5Co0LHRW92BkB2X<~8!K7WMf&AsUSwJ@Bez_WQNLXDAM#8`ayskndb9Y7Rf?^$P0^40O-4^HQr?CPrK};0$Y<?ECY^93=O9VJ)U$hv}juxn#O9BHBX3B8F+@&QW`x;%}&Xb0*rP2*&K*%x6bSCxC+N(R*T&+6K49YsNRgDT*q+GEC@)ZPu_ol9Wq_9Xw^2(oqEIEo|@-}}Yh}&m!yTDmnnS#w{yIrCxe&90!fHPN3(QGO$MXUawqN(d)E{zeP#7;UPO7GJ8pKmOkRWjoXCia(7HoA<BS-}^F0Fe*rK5*$<`0<SyEpUQ*ee2|x0NwJ%rlD#?RGx&~O=$P**6Of}IEAv@uIbuj`R~E>9>ZA_GD2h3xRF!7cHgE|*(YMujcaiEsH<hGXW;0gVSxBcK|&@~^+jWeCqEg~HjDnW4Lau15I=D(M_j~$wEjyEhplBI&O~byQzw=pFJo-!yG#jWT(-%W`bgI+=X&k-Z%GA{ft3u5{S>V%CfDQtIit|_>tK@%qg~%r>nW=F>#-F~4)=c*z+>`4=QN-%^@pcvpy~uZmrRx2mYQ&jGHI7uLtg5(EGS)AjrM{b>-fIQyZA<VgTiQe?szK{!r*OW0ve#KVd%sZ!NxtR&i7Vh>$^dMf~{%KYz_*`wCgo{z8t9=Uj=#%qwmdk4K%T|KX3Ve6z)d4xslG%2Q@EN%(Y2Z#qeohoxmuVo47g<pX*!d{7Lf&Jl7HRGAk253_D!ZHS4<h9X&SBo-_LrJ>928fuK)62K8f;mnwKq$A3Pu`lt{{nNRw-m52ilEWluthpI(!_pvNtYaj)n)dgk;QR1~4&tCxIsa|P-0+zLb64AW#2+6SP$Z8@{2i8>}tB~~%zN+}NvNfQ-HC(3aV-A!}9b!8mBq1@2LFksK-O+|QNKKQT`Rd_Lv&<0$N;}wcQIk15Y5r^3e-atB@r+SumjZIr1!is_HMwJkHQpY7B5>-msls<(|4*2jIZCN60H9TeP_Hm_D8UslXP6TDLiErM1Ugo$U6OKO<y8blMd$B75<F6zF`uCTPnD1rJ7jwV@=qdjICAb?vP(vtfcQo2$y*pPz#nf%%#0MO@`vxdfig5BOQ%`P_l#q}iIkHxW^?6TyW@=zlCqKjt%#<22G<FZt6xF3>U=QYor0ukr2Z=gQRt8P;}lO-{Ug%>gO7(<)EJeXZ{gGBKT}wx3uRz1sD*QLLc8w?aVB#q`uc|QdkIYhLRjm!qhVQgdJ2byCUi%lN_v*tB~T~W7t=T^K#2FOhnj-Ue=%X4aA#c+B>y4%@!&n(D+gEX6g1WZCUqe1WYZfEJ@+@vjAL0F6$E1S8vb?JVxT^k*q`~Jp0`KD@hQGK%(50KozHB)!bl5{5$25ZX}uh?geYo@lYWMD&by;?T7QOJ5$}G0bT%<7h_93-^dx?trPC9tU+^UO!j8i}gtDOji!l4=OzSq+fc9zlZL!tm!aGtLmv1=8=LuPBYl3CcU~5lm<b#1+#w0&#CX`kg(Ou?}pxA1P?4ahw*zxdmwP8psiSKAv74o5~^qOIlN;64N1XA$P6^I*$Go0T6$Q0KbFNCY&M2?py91paf#0>3);n`a*HFlt3yF!bSl9*Nd;<ULPI@L(z5~F{}{)-zWtLWoFiZ;<282HVNJUH_<vguPa-QdU#bLgzlo}v$TBP)s<oO<$Im&*<sBNCMgoj}{2K~1FI)IY8XTr7^hoq};PXV48uZSG3M@iqq4!3cAYC`{)*t-^6cQvOaVo<)qx*W{lYVDd!Xk7lrrE{7t;mzJBPru0Z>aWm|Rk-aT_pWjidwkYnRVWxGQtS1V=s!o8^+wMrkBSLScLjuIRMa5WTNj3>b+4DT1ztJZ|Hw7A=-YHdz*RI%Wv6w4wOLsBt^qbPM)8L#5%K10dKs?9u3dI(S&|o8|r(LF8ZUyG+=3rFqpgj!A2qQ;$xxD=fbWqZ;#<j!4-oE>J9~I>8VS0HFIJIW#tQl2G#dd6arQl{)Nh#cM<s_xzNrva-^=MBD1Z-3~N;1E=8z(S})XZw;)>)G}AG=JxX`!<r-1G1bzjm<22;ng7cNjfR#tYBrAPMuY4Zn~{8qQ0&aYw_W2i@HW#3a$9ZJy!e(in0_MZ@?5?h;LK7ISZ&pX!02%*(`;P9CVfXjw8KrU$OwfS$}3>x70wkyvv+6}`AgD=&y{-Uixw`5)$ad#8QAQaIJ<>hlB}>u`j6Gp@UIsVP?IZ5sd%^pXb=tRmJWy@wDCtJ$a%Biai*^S_^AgJAT3Tl-9jI^xH&fUxN`y)6+&3k5>*gx~^|>Z){la*H;7viPb^2v%u1q-cx3YXVzz>4CBMMeL<ghzF*<mU=;!?!ZGXc)ET047)O!jw>I^d=k}*ih6J5l<)LPMEl(f?nul_rhYiPAv_P;u^pg4=pee5i}^Sr$0jETR#y=XCszao9=bqOAjj%avW&SYhqB9@Hua$}vL)Apr6pI=9-F|$cRHmbXdY#Nyyp587$Qx66O<*>lx+)QRlxIVt!5?w{15}=CPdNutem+#hP(>qEqsPpm_;+^dwIN5UUv*aIpCE*H?@2cM2|=h2iyUSJH0|_Ew&ETWD%x5!!fr_ufSnLTS$67Xx`DQ-A5c-RlTxgBr!!8(9(D^#h_LO7@nju9zTF`^YLhEP#CtJnkqWJiw3S5rfrf*0Z_%-xJg8WQjdl2cp{jyJ{Sj+++d(R&ENWusD7|w#;#AAGG!KXyta}iRh&qZHpEoO<kxcuvBZypx1n{HRSxzlIAP=UY`#5g3+&^GA2gltIi(3j<n)cB44pnS=-n0uiN105eS$ATzr%ONWZbT7bQI~f)M;;mW-NQ+6%_8{CWHN4$2FvY&)sna$aGNd5@Gp2pgf*UF1slRuM{J4ZFi1C37;6yQF;u3G$9UWiu&}hSNTKs8TzyIgkrKhrtkYkRt1TgQ8FuSRDHXcy%;{1XUL9hDZ5C1Ghp{KT0|rIX@GdEb8%xv$lz5tMv=@(t*C|*O#UV5<D_&d)AlS3E!eWU1~>3S{T@Eb`KEl~mYj9+%@@^EP8O)pM!F;xPjq*Q{!a9D5n72R(!(bm&?5rq3UkjmPpDR3`rEBU<;y!Vd?4(fS*J3DAF<0KKpuYL#VDgFw_-8419x+ayhE4ZIm7}5Ze!V}U#U_gq(*RRHY{WWgY7VX8xg{a2$OQM7$O0*S94k)0TOaBoz_j+6qzelim6g@pfvVm5)H|SI)<txPu`B7>wHTrOYA5Jk_d_lCYuJ?q~=z;it4Z8r=Ss!byHmu;yLy1_C{sUVOc%nJWLIH0C;e0L|8!agrY=D6N67pjAu=Zr+A<w8X^4?)VdXdUh76CNOzpro@6K<TR;#JE3C5c1yT!;jM!g$Lw*?Y0>j}S7iB*|eRu+0y^I~K?73o#`H(J8tSX>A;!j#Edb$CCIo=#!no7>0f>io$VSBE_|D}82jq=*DSOgQP?i)WYL(uoko3Yug2%9T#ypWp>#qnhpoZ*H8cV5!Tdr)H7bYamJ0DRU2Uaw_^Qlp=3m<p-bm_yO(KdcsxLvr^1weFV+yQ>1UioZKY%&`P$RK2bi$e*Mn5>2~#U6zbcmogOWshFb;w1rz*E%H;}-&58h#O!d<{lGt%TGJmm`cK6rK#>B+v$s{U@yk`XO^B1&rBDGDOGT?Lm8!^NU$jtxtuxt{$Y+NZv<sdiI{4MyHXTk{p_RD~Zv4t#9iUnw2u`$nL?xt&WbVAG+R=P6dK!hKapTo$vAd~UE2&!%Z9+v267bCrsK}1PKH`;dO;&<~scxG<x!JB+T%-ME8qqf@6EhbyKQJaqK#21VNMAg<_E=0A+lxeR=XwlYZ|r(jQpVBI&hf%9m+9RTTYF1io#Cr#h<^Vqqc<9*tS0>}Z}A1B+}_$&>R{IwZK>bqlMMKjHa4-fNo+K|JKw9ciU&~v>f$G=f?>cn%K1bn!cu}e&4S;WBfcIN=lZZQ>b=*I+6GvIv*Zt#D}JF$oYt)k#%TL@B@<0+>KU46X`cWg8py+9%FPr9N1MD*U^dM#roRD$fi$qPcZl1zN+0qaE+MDs+OsHy!v9-*jSQ$?@J?K+KW0(@78+dn)7_uL7imhsqGCIFnQrZc6~Z8zaZ&xu&owkt4R$;aCP=GY0%hBinYjG|Q{>Wbd1(nm5r6&*vMUr4ojPMLSb1Nj0qx>&O(~rALNrw9?~4hqvgMg$PWU4_ZO<xECdhF!2~EOO;iKzDB3ePQYFgJ?yYJk|coYtUT;5r<H&B-d^^?3}lDna~Z85294uIZJkq<>Nkl!e*u!CKlWw9dont<GG!3L@briEi}P*^`&4;l&n;t{nzx3707O6=@=1k|6>>NIBtH41YAK~%SJxsAOa>nq)S1qj7(sk_)jXQ)<~um9X03PaC)1%3w&*Ajtw5jnE_E2=sMD>J-W3a)o{&}C{weXu0CaG8-hLZ3t05nT6<vrIAi97t?sQ$XT`%lsqT*fp`ZTZ2Kx`(bY#FdGI415BsFKz~OAhWyh=c$J^i#+-86>)X-#5|gZlaZ|{Y*^WlE&KNuhpj5Ssm8j;96f=21jtBsERy7tpS;#$TGQBXU)C$g!pRh#-jcS9gU*Y!8dW`lcec-C5JUwt+0u$`h`@L|oq}8hzS<Q2HlN?JXco_foTp#InpA!AxxJphVQQI0vb}J=^2k~|3J?`#jyMgb@^-gZ!TgWNl=%#Ld9ft7ddY7r7vQZ=Z?@33;+WU#M2Ry}YUdv$)?B)cM{MyfG#inV9rXDWKs|eJC0d|Nr$$pS*KRJOl-hVelxIw^rWLkqnd{VFTy6EU6AZePFlT{ZgGlV9BxbWgrwNhWBap8tk#85h^A}aE?YE|0V1ziCPP3E*sf|`gM->`EKe{600$z12E{8?e;3N3knTac=&$DR#F1h1c-nGz6x3ANU444C>%{||^L=Molb-!dm}YWxS6U{{=9IHl=zeF6Fg6dPSSlS@v8XZjJcfcyF@18u2tBJk1yOOn_O1X^%fK)e)%g%PaXG@Z}k5e8UtXkYCfCfDRC#iAN{K{#zM%YhjNV)suJ)hzqRA!aqjFx*0b{Z)RT9h6u$)aY=LX|HgKiod)ypDk07g51FGid|(>`UEG}cc6wIv_vTC%>A$NF-~3<EotBZ9SfWxx5u($)57MjU?|B_R0F^hqCPe<YPD&2tH_>cdW|GY?(ELYTar8{$fc@hT~p`up5&TnW9ceY11*<T>EuXN`*OrE8T>>5d=GMHYd+2?FSD38vQB}4rF%OKD*h}mq}AaD=P!}?bkkCx<Vrk*68~K?h*weePfj-8x*No=ICEUUESjjFyIf-gH}PBI9BV_CgssTajDvuPFeZTw+*f6G>ki}@l-O4b)uuHo?+z(JUp0BsQp>D&X^*(0J0ta<>H2^Sl_&7PsjV+~1Kz$G5f-VpPFMWK34&$o>L{bI8t>{w>nLC-m0<)8xN`P*wpv^Yp)r;u*W@@@3zTMIenN66HuHd7<ui3AYwVCE;}OQwnJCr<;4ON!dqq_n!$8$*wf7~vL%g4oG+0;#WE2T0@1&2WG7U9ky0X|T1$I@DqVedc3fvb3uBO`1v;)|Bsj(C|Lnz>#6u8@Pn^FoKz#P#`lSFj^`5`wAk#}}ozT$tfQp9s~wz+~pJsT49O>Q#omgGB~L#K#HT777T=QLX2uz467ri_;|Q5fYnO*6`suNCJ7Me0MX8T2)}2Xfx>cf?0`oqa)I_^nAE33N-fU1SA;P^;%PXQn}C#qT?0v>*co4W_b2TiXwog2ku~D43SA#{OsM;-6los~Sk$1~|W%IO{YXS^Y9N(H9zCu#M^B+%F5IZ{?DoD?O+fml~xWe8sKd11VwZ*MX`b1M_*+4GgmM28gylq_Nclo*Z}_l%7_ejCO2~$zlh4h&CLKI`&_K50;1<om4h+Ny}&9zp{V!CaB{`@fgSKuy!JGjZOoC9VQMILvrhSS^feQO>YdpR$*O((i&xL)q&46%HPDvaKs;c<oN)MC3&KC>bq4myHQ7=B3yG)wWh-!E_Z-6dNMVc^yS;N8C{s~2tC@emCXFuxH8vr8IXCWOR~ixZAfwrC8);E-$dWGGd1AU*tw3)tiApPp^cu}a#K;2`CwQ$#FQO03(G?%N3#&o5L1PD^Z&V<`=5go(zR@IA2s*F1oCj-+<Fb7bMFUQ_ht*JTThVuG^G!bSxM8dfrFHVOs;-9c!|#ZL#WhpHTH~ify*r|^2J)Y^4tekaCJ)eRSuQ@<5d;R$lIpV5j<h*9ij#Ji^W;#>T<80Ob`8@hYw1T0QS2w43!xt6oE_ZdZ0&iA4+_{h;)re&)!OWAR$*AD>5j`(Gt$@G%HIpk`U22)^-PEPFL)HHjG9E2EtqoW6Aai?F%|M<hn~lGLAu8HFHIY(Hc5t0&N9qkTY`znv*HwoGJ!&j_hkD!6V{uXya*LBl!X`^hF!I3XGwx^dP)tRa<-`tVi3WaOlqZrw9`a>K_x#c=0)v=NT*9L;V-d>(+OEv1ohY!{dcMiGDXG2c~Ji8~rzr3Ot!a+O_>Un+8arL#>l;DpD?PS^N@jcDLbqq?vwftyW`qfJ&Qc2C3t3&reFsGEZybusx8BG(v;7uGetEW$YRt=`EMkf~6LCtS~5vc-|Y+5X=tR7}%clypW3{1=yo4=eV^tUjz$+2KvclCzCWp_%-1c>Jpgz3R@J-hbfvpw~>(9>=?P#e=xQ$AN*HEhvAbM=s1zBUQ(JxCfPkmEGJG*o1SJMvp<FB7jzl?F~(YdFCH-Clj9!UboXgMhRXxO;4XfNz-QKT@2S$${=1@Vll2=T7Kzk;M6c$WY<|J?7#s0^owLl2y{X5zaU%hK)g<|9DMELeQNaYq7&Z=1f!yitECJ>aRPqWF1me1hvF3>{Ua5}}w_lBSV0i*Ju*qk!MOY(Tg9xC=duAy}$zv#(kayOnBgp%}F=L>dEV;nt8eFV}SaRz+y!_e^4KH4;pH?fxXhjuf+jC@L|1Ca)JE-uW>+-uqqX4l5cmScD_n;l6w@k(?==tgEGMY*L1VeTRww8N#xCciEl9&0$DqCHbRi<yPf2Zq8Q_@Blwdx4Ef}7X#-e5OaksFJXfZfdJCsdLjdzed`5KDQTC7u?sxYfBu#-3wQP^=a|oyd)rpLTSO-n`Tt%`d=j*Y@QLmkMmHAm#Voha(n;?_8uOMbLl|g&bYRDJ{fd2q7gAJ8-f~EyLd8*P?XKGHx}xSuRx8CdHP~gp;F9emsT1ii5{*gxH45`Jz%Z`@w~BYQ#3SzzNvMyR=#ZJMoNt_&q>Xu@V{a<Oi`4$+K9p-)<$1Kv!9R24OgA8?BK28uABp;Zd<hjAs^>8I*OCfP=*Cvwp^$b>v$M85DTvIb``*zh<fJxnnIL!)$)^m9$aN_0hZ<jp(f(1HJA6OfO?Faih-&k}*LDk!B`HY`|E2hwB^h(tmze7Oj|oO-=P3c4iA5qVAJhbUQQ9ab@j)Al>$2LjBXJhw`MA_6$FUure3I+6Y~{p-oBGsYYSwc`%x)P_!C9#&DxfU3`=cq<hdcO5npn<0+Z^MHXnrvx*MZJ+u9z^NiR-YG$v@|J8tA2iHE$W->nAw4Yf8pFoOl!70R~WqExajmy-QFtK0?H#Kr(Z}WfxS02~A<NSR)q$zk_vje#j%(QbdAUV_msOyVtpG7#O;*zWc+c%+CwkK{uvbxqHuWRLiz{YT13ks4MGapXElSE}X)*S;OidYvj!iB8&__K}_R8)o&Er)t``TdV`=0X2S=d$2r1#s1o$6YOJ|NdKox4yMsm(wdDa{)ljd%#0?4|wtU6nQ4#mZR$^^u?F{aF7bFS7Xin_1e*{0<*9>zP8WU0`){)tOx&@%7xe{pM-cHtOPJQEcu#gWdB#yIGIs|a29VYLQ+w#JRS*A?kr?~d|eSFnUwTGHDQ?dj*S=0`qhfd`zw^lY{E>EL3NUfYVBMFT#oIOX~<olzLw3vH5ZLaK`4%;=A!u#lkjcxYuBX!Wn>qO>B$co3=5rlAxr5+vUKrSxqy=e)O;gkZUEQD!TrP)hV$twFbD7;nE=usCLcQ5MP+pKvD*rbWlnJz8wq~$OqpEqB3r)q>>2gT2Pk7^M^U$u1fo6>(n9RWky-G>hRr?n0rTt`Zg8!Ll)qx#X>o*Lxq#IlEJvfwjZ~l(-b#9l`zisRWgkGcN2k_M>+LPB9gPXmB_^TpYTA@5*glq!^$ICrzs0)Li~enZhAtB7srSQedx~+#K4H#UgIIJ&$#vA_TuLuWjQi(^m)(Aghvn8Am$6wqEKHm+DbSgqe{TF>vq6|T?@6L=8lejKmdFy(P-%-oVZUid=swDa^d*wZj4B3@nDfmSoL`^mb4i@^LI9w<O<(nVFcLj0kOd>nzR8IGaG?fezro)dt2^LncJ`s<mAP_mXOy7-a{^BR9=P$WWaCWdRMx2^0+nVoF9&ZZX9(0;on2(qg}!1Y@!||}U>XkwQVE*h!Nn3F-+|h=&ftC0FX#-GvnUbrVE-OY)9cwPPtxV&7JukRO|~-58z%`{9XOZX0CGdH3|(T+;@~o4D~08^;^BR_zToE2YPtf_9k5-1JNgcpLSx^t2Ku4GKuvCF-56;y+_G%J{s1~EcnfSHrj`2o_>qRKw61uR%FYSe<uSM)PMce_>w6kHhr8?7Lm>?E$<*a_v>~w)q6W`ursK(+f*m2bc_c`_5eGkCuLZ)X32XH_xE@0@9aJNjMuw0OE%9bogc<d8U7=_Ee-l}L+Rw)xAVVKI4a)UWj$Nl8x>Z~7Md&9$4f+_==N6R!KRGhsTxu;o(0a;8n^t#kqL?Q%wh?MC=0L>rV>zq*pe5~VeW>%EFkocDIMQy?n*^@N5!$Dp=Vs^jnS$Z2gk{~~<UE*uz_%@kBGCI$mfZg@#>w6SZH&nr1|Hz-manT3<HLe7AFat8dst9S3gG-E$~7Xs(N_AU8tPQ)dbeJ_5`=<Ut_rQUO(hTI2k%<wnE`aAzpD{L*U?RkDbSKtxQ^}4Zl!y;rPTZZQ2Vbq2h+N1$uYSHw@14Q1(HA~`6W8}-yw$_km*$V0*;>GuXJ91qeW{zaXY%)%%gcLX`)!WEyM-Jgz$K*zxim60GZQ=4HHN?Sa9^$bgJeHi6Q1{!4c`S_(OKilZ&;lcph7diNmZOan+4OEIhH_aB75N`RKCqu|)oXl3j9bSe<_>9>Ty5MX<sS(E6#0n6?y3Medu~E^aEKX=X9{LN#!zu1JiAFo7~vbW~PFawobRO=n@#4uqhBb}t*%n^HD!y&<B@pNq)#?flX~1=)}7Sk0rt(K}YIObRUQg*o>+gCl5lb4A{lAX#5C3Ezudl<6P&9g&6ezbGReBI2RgFhv}4-d5K4wN9t5zl<MjWPlS&C^sjmbM~O`j2w#&!LWCFzXw;bk~+&GXlk?eEs1G|r~`_i-mqPr>}g=cSR<6hMR>u&E3j<QT3Fbh5+r37vlBT_N_SwF5!dj1-HPdh<Gx%sa{=JM`721_U2BR-WtmV$0GbWz(j5blv8y}YISItBoCWT!#Ifk{2pvJLAL}g_ho^mpu@C4C^Jrk?+ka|c@^dw(mk<CEq9G7$0NaVJeMl1s&`c3fFnrG23RnValx=b_<lGzPU?8zGN;=Y&l>oS<gW2sBa4yJHZD(Yhs@^AL`N~NH$4x?pagG?PM@Dn#nPB{ZRhK1RrTOa*gWN{Y|CP_sO!LgGwwF+MB@KJc({B?yaTGPv)=jZ*9kSc)36vKp6XgakORGzXk&Y~vD`cvpPH=!tZy6d@E3L2fBT9(E$1Ffv2*6n&fcHC~IIut9;8IJ`ebB#|q;AaKOG!3eR;U8n2X0xANO9vdckP;ow+J@pW$m%73AtysA#`LQ%iOyOp9i5)7MEK(FNwa6UU%`5)2fHvt9w#23ln#681Cq=z=$rn`5bT|7l<%06Ah~?4)^q8G(dv{tzbG6_iERp>8ta$J@Gr-t%a?(S>yv&wX;v-zAc@7gxRb{HIOV+kuW}Y^C{ZA4U-fyAmva!SgwjYLkE6+`M4>8OyJzHwp>W}v#jMY#WB_;S=)sTxP*v|F)?+A6=!f}^Y`X3BdaYV7MRlCY?P&*+~HYdyBi)gHEeq%M?;kTt7BW-Cb+og8wxhLoWyOSA;*$zXT*0=?i8VJY)B(@_v;M|s0()jT0~+800B|=L&C=6{*i#@FOC?#-BK6(o*-h`BN)tNA+SvMP8Q{DA2Xw<ah}nb!9q6JkE6E*_BBHN=v`VvLCSnifDpD%E<{-W<|kn09mb$dnE&q++CO^QN15l4sgNma<TPq%l~VO%UT*2iBxe9YfMZ!b;$LYg1kUo7r;{WQ1RgQ4T*fPi$SHH)ecXivf*Cm6dJ4s~O)V0|M+%l=@Av69;_8O>Rn{-bGf!usw97cYi$&<CVD!Lec0awWPLW!n9AtwT=IAl_lGjnO7P92b1hKjF00`g%9_l_eq9h<{R&DvI6PC2BTIkHR)eq<_w)9f*&-q@{eDiRm#Wd*RW_1s@6<HN#K|RTY$xy0HGVo%%C3ZSdDg<D0K?(rLYao_#R9#rMqaxP$5`NGYWm53N+G~~j(Evy_lzp`ZOr$B3`kjFM)M*23I8Ozgk@yOcHYZAHm7#Kz+oj4j{8CZi^>_@wDzs!6AEKG8yi4qn?8V(Z_XPSg>>L+O+$wOW?Cl`No@Po*&j6+akb;QB*<EZg4dBL~)IoUwk7J$a9VHSbmg=bX^u%ka@|r;Mp}$L2omSzgDcF$+3VmOhsznMpTnMB$`%Tr9ySEKhrKIM&jLiesb@)0Ry(PqZq5W%IQ>aDAy>(6Lw}fXa#QPJ&%U~kxq-Fno*;C<{Xd1XWp~&DO@29yAmD9h^Xn4O`agM^eK=jz$A$F-R##aL_K`8BR9~vR5CSs_XWk-xUI>~yf3C-GQ_}QRdgn~?Sw*;B~?Bi^M0@D;CTczVQQ;6&|cIFhx)GV4+UwqpW^5gbYS<Lgze}w|`tO})H*!^uvh9wn9WuifG%-Kqo$6n1TE+|8|P$@SM@S2~l>?3O6QDQA<$bWDzf?9=-@<P)69}s?Bh$eP5dBMAJF1Ld-nxxP6q>MW!-gn-E409roq)}`TUV*M`Xmtp}w6RU~<!GDmP55-Bn6lxE*#tyMQRZ?u*Gciv26nB*K9|oeQY(O1cSF~@0i!IsU8qkR3wv3=8*W~QQ;jMt4wIh!;wjCsrCu*#;eF6qeJzg}O39~Nm!+u75Mf+p>Y^D_LxACh&TeAVG~+y-aJw?j079e=B#R-{^GGEsq;*}1x1Gy&0s&7CCXz<)-fSs%#wcebmo{qOHtbF&#Tz9TF6M9hQ1tbNb^IQjcz8;%Fbo#IA9^f`la+;5&<xiE+rHe4yY1&zE4K8x<rG?Ehe*n9Dq})WI`OPtdSV4AGV04!K32>D0kF=QaGjkmOHEKuO>Xzxb6x1@kQSd<1Fhjt_C+%1hynOQ?~FQMh3tt$U?N*a7s%jce+~15)&Ga2dh)#<8cz@ilgr=FDps7^fIVhwIP~^NNs@TOi2!l79uSkiiFA{lpo{=rQ0__#pyRvy5QR1wv;mVf1^4#h1wrH;=|-xr>Tx+k{B{T8Kb@?JOMnNVm`=x2*tJJfuWwA=cOU5;!z)pnbe7Hu4*|Zhgsz~t^4go)Qf_;$(SmG;ii@zMm_G2Ngt+dnEz$gt+rYf%0~UNX`{$vl%y$$6qiixkR4>6>VdM=8+?6Tr{sEh>aV@%tP@%QJAang<%eK40Mp5Ce*sWDnB7$>tbB)ee@?dM696A31K^PkxE~RLAsvIhAKP~})(wo$6PNC~DuQmc9iW2e_Jn?LF<0FAd5U9m>AA%Mz<i`KL8)%q&)QBb5(KiWC8uqn?{og{jMSbwSp~}*iI#h=ky*4AQMF~$$wH}<c961ey^<VOTHvSv(k5%(6^ffLm(Z!}LToIzs^wC$b!JXuy;<fgENbTmmS?gGa(>#EAtZMBsTnoF6io}D`$7vr?Yk(SyX5rl3H>HF;JKNHP%V|*)RD`}49`GI$`z}>D!ZQlXqMTOdPc<wSzl=_NLQz*vke}y+++w4R3J`nCB<6U;8i-+L=nRMXUqF>-J>7wu`o}^zfc@=LFs~!Ss&}aiKDh?!=k5%p)46%`--K-R)HCU^91o&{Q3F{sut*pwT2=Jaj)XGJLVeq>?tjBMe(N#o1ZY<MpefAuqT=2}K%;i6RDY(_N=i9-`?huTmMv6WW4Kt<aXb(lp5%#4qrb&dO9APsxLv4lg0<TM(nAtl^prbSeE@!)yC07E_uq*n3|on?8?v!@FWr$<Z>y+GAmPT;WyOPI@kqXuZ;dm=Ko?hXCye_%IAL%Yzi~NHE$lRat5ur2$fe9sZD(O!2Qs>G{vwO8${}V^i25g2JP)XP^2vq(Q2^<m-5l5Nz%r=VqSt>2sm5J=y$*NfYy26_p4GoFqT<v$DieID3Y~|84l4YmCiUu5gUzevzxJRCDNp?UP4@&f#x+Yy?h}bCk1ZW%h}#(UQn%wj7$XTG?ztZwqxP7;#xUc?zuQbrhe=2SR?m@9DgB1Q3l2BDMMg4Lyx`C&*T7G73sIOswNk>pSE{YD2@S<e?+}uJON$$k<$f9#;vOFf8igJ6_o)(b8c>6o*uMDnqQo!JUGJ$Pn33_aJ5`kylYazSSv!TEEPLk>0hmTr1E?X9u^QR&b}lU}2Dp$DQf4B=kkFu>>1pRY1Jk(%1H>%;MF1u$ux2o>*zU%|S(*x;4Lo@>RqpCL<g*wFC=Xlwq5rV+kSen$O;W;Nn;?L}4eUX~wQVy@!#F;49P7K#!vZAW;dF^^7Lc#FNNSWV_$aOF)=xl-N;wK-q&gu<KMjMrp~<-6%UCy4e!oXT7F(=G)^9kD3_;l)7!va|>ZXz?UeZJP1ItcSMOAJ4U@Tf2VRXUJoDmqlx-yW0r0~T0Qwk+)uJlI^Gu+B|Mi5C5&yC?Hg(d|64tLVurbYResll?}|0sz4tIV2P{n4<nde>|5W)I=vH(Rym#w(X|mEX1rG|6A%2^cbxo^@KoP45wuXS}jyE9lywEBxFE5g$LAxrJ-)ojVyXsrw{_WzAo}I``NBet;!LH<i)QMN$ntPa8B6zGMy4=+PYQISLEZ6IL(MV|n6{vNV~hMeY>W$W{L-^1`c|aJTmu>*v2<<jte8i&|BsRo6L?MVa1I+=!p#TfQ<M5Or}y^W#29io;tN%ZgNGcOgHMiX%BH^+^pTqVIb>MM^=$=zB?Rv`diiE-<|{(k>{z`vX^^2XZlQM*e(R-=i<;F@mVk0SacCLIj;h?>=bO>TLC0&B}Iw;TqLQPLALLY`da>AhQf%<?$LE<Ph;`SX*uRr^sych!DUl8HkwMq~@=-j{$0w4-64G=w?pU9}8s&#7ZS{%cVzhSD34fqsji=cfa7;pn~u(APJz%P?F<W&u~<tN3~2I-jT3XsE3`i+HN5{=^(Ck%WIG`mc;D2oA(S<06VS61o243>x7xqU`DrJQkcA`0bx-;W1C0>$HPyS^vM~+)X1)r54PaEq4cHP59AnmL`E`jN&JZ5trh~9;JfD8IFV}+?gP|mkPDLN4DHfLsIWR=ffd_>Y0eGKiUnvNA^B)@Xa#bth1~MCz2nDt{H0wg-SVY{yUjgmC+u{Y%4df)m$w9PLT><oAT1*_im(eiQZE%7L)=E=KWI|DluXvxzwhku|A<NdYVAI=@iel8Ll{;#*r0w)!CWu_2JeTLjik`8>k>4WQ+xr<<(Ec`3I122W=*54&h{i|{)$s0QV}>UW3t)-w$e+$kRL`;0IDoj88ci;4)e>$5n_%#qNNtFJ{9Mwa4&qxL;2XhG>h#p5H)=l(fQ!+r|klOV9>t0aIL6vD+wPahM4D73Y|++!#Qz>M&<ITF{G|mwUQU>@=)xc!$fOMkXV;wjJU8816ruZp|TR@PdH4XKWScutDHKk%jFq6eLV*-#SrM)6Zr;jAl8J}Dr8WqXVMkkmgyfl4s+Syg}42GJ4G~M@WQ^`3&B;ehwrvq6+-pJ;^z30!ULN|zUq+CA^%&f%d^<4)#nefJ1^Eu-&UbLy?LbS$FM`kPu`ZvM!UZ)gjqgOU2tu5dIz%$i`jw1<Y4x!T011bd{)#5;nLJ`ZQ@i6_Cg*RIKKX|W%%fNgN-%k<;9lURb#@%mS1XFn&PY|QSo}T_JkD75~~0qKV*-c<6t8#81wX?$AdYc5Z@EIy=-%+zvTA#_fD3{{m<jpQ!X48e$Nxmh>u&R4`U)&5)_w;)IpB1ygtFNRB20Hc#YgE9YzmnfvhZxfhZyPyt*!tBko3@2O?KyLMpxn8dq6J$doZ3?i7-_s}|b~B)R4@%6Al&tW>!GhRgjWIc8Rm&F+JDIhCbCw-r{JSTYD6EAs^&)zFTRHTN1MFd7z>fL;dPU1zl&U+IQF0Uj4X;Nv|;H@TjH+*^74<n#6j+=Va2H>r~(sEx~#Z6Pb#sT7i*GcHVtfXmyxWi`MyJAtD);z*5sOY<2zH_cVc<|jZF(!;!@s?)LrcjFT|)&d7H`8(DA>dK16<a|+FWf(L;Lp6k^0MvythBc{OqLPm0h8Jg2E*yP(w%(DBS?YJejIyHB9jUweA#)*AO3HaTi*!Jf;a4^u%T@nY<<-t&<Vhd8ClWI}`5cR27{t#NF$VdWCFu2#KBU;OWd@Y;rp+|z5`ycH3nZ0DYdTd;^gaI0^&(d_TGGk-_);w+_!3&BWfrPv3#ZCgF-J|5Dye>Y$QQr?gKjXn*3(W-KK1wZh=tgs(!7U?1)opIp?BP9X1PvZRkR2%60(m0uF)!0lFM+rR*})!itS!m9S<WkuP11A<{WQdaw0Mtz=vlVnZYIbd+j+;mE{yDb=bsaX&+vnzL{2&xg#=2n@jF$R$Te<*alBJl6&^Xd_se=3^Ze%PeqzSUTM;*4=!cdyoG~%(!M7Mg+l^TFq}shQZtusQ66^uK3u}EDPL$jC$N*&6jUaO?!()MsH|%^2JVkE>ITWvALVoc5(7_Tq<KTAz(~t4J(Hvz?C0v|Iy=UD*3xra{$<x0I+MI<l0zeCs?pRC!q?wx{yYpH)PoeLxFmrTZ53Nu4(gJnu;fk!Q}rk6$wo2vBK}Oa92o;H)SDxkr<=g)g@TWTfGN<Z#s3@#$uAm*;E1vcKx7xkJ&aaB7$(w$>$Q%+=;PvXa8>`|z&H^yoM%Fx&o1sp6<<-$8R)w^Sl0kU7Jx0>3x<;`+yqxEDRywgjQu+V91cWt?lqYJ5v{%sNW>32-3Higo~w?YW?CsfRnM6-f%1R~D2EplK<Ubpm=)lho~;C9YEx^)_$4!Z3ohqT3B3SiJ-3-z&LXA(c?UBNKMMX?sMnuLSxCp<M|?H4W)kn=(jAnEh-T!yC_^CnqGg4DXNp0>(2)Y&!lx2icrMmM;=M>h{eh57D;>Pzth|ONARk4(5or3k<|z+$m+iVAQHD(T2~kLDsuT{ytL`6*0ROk;jq(_XS4QS`PzAtg<ca<7(>pGswBeWiouPTmzf_E|{0HF^tDy!FbcZk`e$_8LSB`+Ma)_ztXG_X!JMdDxSvc8<%}9$g715<kVxr&&TQ9{@!J$(rWr`Yr$=e-NER0{&Zy4s&qgpuYMHy0{8dARSJ5wj$I0Q_VpldFO5$g!@V?(Y130Gp2)|vUZcTD^EnC?XGZtc6sW`|ooGcjwGJ#gkR28_JgQV5zZNYs82%;53Nrij{Bkl(3H8M1i2x7x(CA(~JUI|%Du51u**xLE{GhQzp@@Va9E=NBtptv`Ar4`WsI?UbBBz!qm8W{m92aAMR1dm?cQ<9s(lL;^*vkGwAxl!u&;xkO%$oCY)5$4@+bW5GPkKlA?MVUS09;sbby@dvK|7XmAD<LL>zbW1%PFm*Vj4>aixkIW9McxTfI;mu3^j*j^u$BsDoi)ZJ+{;kMg6Tab}1u`6RrIJALIPLKH-u5gPZzY{8L1&GF=)V`j+38kMlO6e_m)#OT*fyD|S0JJ^-=iZ>BVIoZUg~B?P*b8K3D@diM&ifYifC2^QmCt|&z&l)4JX7fL@%=$q5(BzV}mGIrFc^MY+f3oDa{R0uI3Oe0{F%x9imf8`x&RbAlAUg^&i!os1d-BNu+&qgXj3DLxC@^BJ%EqAspSLft_~imw?po;@r^`2wgrsPF`4)0_?wefG_W;bIVDW2Wk;0kun0y#_qE!OpL&lQ8>0B1%Gr$N5mUu+<<HNq>cxXwUNG;?j?Wy{lk%jG8a$E@!7vfXX6l};)}V?wa@`ECv}@w9Q;Ib+1-Tbz<)Ci9%`a05Th{EL#ePXoiC^=Oocrm5FXc@P{&o-M=e@d?X$1Si7&RrtCWQnyR#zEa;~n#NHn%tRN_`ys@AHL<nV>sAov~5PxYLF^_a|LF{*+*y`^VWk%Q&<#5rZp)ndhDBYasGi=UZdWDbP2Zid1TavgF0g>zj6c|M=80*#AXofbR*I*Y?5;D}!G$|~>%&)K^8gcI$ML5*zO{`w>Bg^2InU;A`yB793oM;`ETCoPn{sI5k&!qGwzsoxmH2Xhw9pn<|}a~7}Qq)15p0ps4hJ|C2wHiM=tC%jNn+kJtq+Vd{{`2|eT+JT?%j{pcL4w<t$k36ruRh<1`WcuImD7~W+5t)SJOA#h-2-{;@n?sO|bfa~DLgbw@l1Pk8+wpi)R(Q6XgDI!Gm9MfCN|cKP@YVYi=kSud3*Px|wi0_n`0E;za*=iGggpaJNMgJ@D$?kS%$N}iil~PMBOqM?i2W0*ziPtNQB}EnU}D=bh{56;&U3+hh&3vgG6D8IV>@6+D5S8B%`>qq{+-SbU$KzSSlJj1HFcXvH$@@}H6S-!(WZe<HNnr_*=Y~*oeV1u8>7(tjP{<*27#i`R>YnGW5Mb(!F(Qzq&8z`7@=F-K-|mX*CjO%Qo2o3C9GA{*M{{l8)QTLLkMJ;EXzg$Kv+X`>T@Hl56K-@ifkfrCpkjXVIQ&sXS12Hk#;?rT7lX0T4yb&1FKHsq%d_FBFFb(&W8YHzaV2{{F=wGAA7owqKar;>8`DJdT2zY<I~phd4BSKx=8&k7Jjy+yIDMg@ElIAK@~eQ>d^Y+8<oIq2;?VSIpuieod1z^`P@~AAx@31$0@pw$f!HKwz`63MNag_fSPv&>=L#z(l{u*u!H$Wf6U4@LxfS^l)<J54O#>yVQAmlrJy1M<I@vp<({~#G`oTrtmSU7+D%dB1$Nb>Wy%Aq7vYQf4oHQG<#6ycmQCFK9h7Sq{$zhnlT)`Rwwo=5I))We(6>u`{#2W3c6_a<mmbzkdRdsh`O|c<+h79PV{0>#01JnyBBqhH9H#y{v2@`oYNnyvK=JP2P`pQ?*{)pJ!lE0yh`mY8H0d*r-ASmDl751G&tzYMH6s*j)KS9crS_8%87cfM#muhm{5Bl4#%<s+_AQYK*XNlFmPZ)R^M|`wK0V^h(c>Fn&*yH3S8R^DseX`N(Bv0}`RIEM*B_|#d^>R@JUb+5G~2;Py0}4*11vSloQ3cHHqRfp-nq+6^U4rScK8f^k@jIz1es|<UI|GyN%j&YYMYu&8X|G`)*-=O2~5;fDT~ch#T63>`#e>y4qaGd1*C1NsqLbj_ZvXZ4;>Z<8k|&J3tQ9{Fwds8(t0m&8I<^iL2xdbN;u{5K^@o1H0YvBCaTCoTe?S!t7>Rho-74+*Kyv%1E%rr6UlYMtahf!BhQrw*f!mvbPdj#a7Nml;X~bTIS)Mu&<&UbnB_tU>OH;edhTIXTvo$u;%!lLCqF_|U}vEoc<^A01|8~Yx-ls4;o3_K8q_w0>v1ptWr-j=78ge_X^_*GZmR~|sR(!$!&9A|F+Qy1(#nn6JzXBV=?s4wc;2SQkQDA;GUj|Xb>`yfNt_DBcfRv9)|}OaCm}Cuq^ul9+h09@4%iVONuRig2V)*g_HnCJ&`jN$W2mK#V8l=k`_S(-fqdfS8zDz~tplt-dcE<f9P{g^)bm<J^)7c4a#e4_JXnqOswG-YBHlYuXh*ALNI;gxNHn0;qZYd6<mt#;f`D7G6MGMgC}vU&K?hHpP8htymWgbe6_obFq+5BS_<xjWfjM9`!|LIg%!Dtv0l1kSvak|1bh%^pT@c0ktaBEzNcaR!2wflspn*1#uN<OEIXt=r<@C0;j1*cU#zszbJLH!U7${PYiQ;hW*F|h2-P=gW-oq3NT}tH)WH-Oo3oV7`41Co^)IFe#+-y=Izwr0PzaIX?f@qK&EV#5Wg{i03+cm9JKQ#<xd~!ZO6O))73@F<L&T4DsOINo^-1gE7ZwV+%dr255(i(mliwxd5>}Khc7?`X%wk4Tppv9%S16{~5-R&f#W%z=S7Wc@+0}sfpLBIR4jvm%)(~6WrT|H9KYGM%}4)uqpQGQ`CTW_+NEj090VdV!<9{zG82zIWnc7IHquuoPNYVhtN{Y;{h^?f=Xfzf^`Yq~tEf0?@%t8$w}wpn=r2T25~Os@RpOR#R+NFZ26-UFv74cbep`6!qkk|dIPba?GftF2%OkAKK0u8;pW$SO1d<glMB^Q0&2d=ofkT7OCWPiUh9scOYiSt49XLPgA0^ED#4T$T}sx{ZoGqlBJ5vHL4h{gK8VCf1x6L7@{W^^qfoWp8Ng0HiB&cN1rhQ%?1&%XgPP);9wvDgL5P({#`s7|VBw21D2sIVzIHlGd8b8s)#~R%kCcPy{-OT%;0jq@W4G{q%7JLCnxV&#ePMm6pY6%|2Fl?!ipaph0Bt*CNH@4iaL*;7av<QWERMZuTFS_G9bemT<U}ALfaU47Wab{PS-qA8%mV0Z1{GX=&BfiA2n`RCiYh^0*lt&x?iwBxlI}isE4Rj%TU?`{?=c(?EfSp!JQ{{T&mAx#vvV98+diDCxR$k}Y-nptpAv*{#K(5)@A1mTWNA8_JIu%{8Hoj}%n?TZq?g2T>BTS8KJMHz#!Nf%`k3B7!rt`=IG{1~%R!@haeizb3I@qh5h>_2->T_y3DNAP@e;*+Iq#?9f*@J+v(LF}?7(<(mG`qy=*m+wNLv^FK|5xhDTnf<edv)^-&Z-<+@1L7c!Ol?2*<%cYu0I`Qj$L)tmNU_o%;2o8!*_l+U2gpsI%MEi_moX1>?!DBn8)a07?S;C)JCGMHSj#n9>+Y7>o<#*v<>Q{%@Uo_0dr}!oCuAt<M>G&~{y_?-Ymkjyvo^Fy)En5v1cwncje|R7;4ZH#0?94pwA3IV-Kz6hRa|?vVXN-OL=NhJ8QPZ&1#TF;UlM)K-^>yUnIM6Z6aIrz8C!OuWn{6IQEmiiW9eou__*Bt4d<5VY$yA9qdLi%|9YCH~bGLI)K7L%V*m4dGzf|D}d=T5i6h?;R<!lJ#46hvwJvCum0q2IA-gdmL@jxgJhUXdu=vk_6>lc)<8my5wwZ(G)uhCtC%rKOXL@C_OXacJLRxL!ky7Id-Q~-OuhRD&tbS&>LJg%cm>Rz;a9G!;Oh@b)uXm-pA4W+5FpLIFF*JT&=PR)elY}z+^$nZ#gDGakA*wtD^8Tc8E8Y0lc$s@lc)7bJ$Mq-H<1E}z)S<}~0YUs2>AiBM67EL2O#S#6kkl=UL{tUa=clF98)4O|9(hxgo*F2QBi_%0V*7cB^yGtQXWRi{s4%C2!`r&V5a+Q&>JElFlt+-}42tyxnB?X3gK6L0+AFhE>s=WrrPK$izXtwH%u=NZ2ctFm`8}d9-eg=znNWNH6fZAuxQ$;S(5RWMfD<q{ihr*Jp5hX+{*d*=7)?AZZ>_Ld%s(#?U*aSrzh#QxQ4(`uJ1``z5c^eak@Vzi0Y)GG72J$KCV-_~INGDW(y*@wFUQ;?)5VM0K<*=wzY+oIHU`ox{`ESI7s{m<Ij#d0#e^jhbdSJ4izu9jAq+1fiovTgFsa;~UL_W(sn;NO3lF@Roxa>TQBHCcK85E2`7#6Na29adv;#zNCo@<0NwlM}LUZBrmeMYxd2f>cE3-}7A+AhUVL531^`>6-6N0iZho&_Y$yD$m_QWQ%;{_$10dJ{jq(0a*n=-c>-`erY;Ie-BRiZS*+AOoPMr}`tcMkTRw6Y}F3zA}h95>pnVRK1A14C-Ey&Q=~*S|I6z6~OnTfq(u$x~b(mcCbK&$L@4AdGLg<FT9FqT&p>|;7sFs%eD?ape>Kp>UV*UWJml_KP!2&OJ2qBs^-`$Z%vjG=~<uGtOCS3IDKTd*YKk;E?eJ8V<bACKdTJ^toDE?_%`kCpvq1LOKh~YNzfjnf3FbEn1YUvY=&FL{EqC)^HHLc2bz9zV{tDKF-icB5r0!@8p5JeOpliFjqRlJ-~<<Id0-zT3do5E(+ftx!>%!5X<{(6&S^{IppDQwfPQ)q3vsCP6ovlUA~I%Eart`IDo181>TSa^CDSRmT|AX#L{Zdbe=4Ar!c<R^0wI(mbPEE|5}5E}7rff3752d(@nrWBYn9EWP`!kX91C834EaNu)C`L0nReN5rsjJ(WX4R+H(1Am0gE%$bcudKhKNN;8B~0+f{WdyS%y!Gn=4}LlW~ZN#DqKQA?}WSVO%TrG`9RIqd^y9FB$oPond|4N%p_!Yp0i`+|gYaQ$#DnD0GZk>c0Nwkib;U%D%n?yxb}Wr11**O+i9%?nuot6iaCUtrVplIw#WfA5`ZmXG`}8*QQ|V-mZyDDHYOT&=|(NwKAWY2=qP2@J(%H;$HW#1@aeQ`kMRCW;C9D1h?j5-<-CJLV=E=Zs8r$`zI89L-u5LhL3%dyRp(}pO-hf6E1Dnz(jzbunPp8;MH0a6hUJIp?3cp^tG}{FgTi}fYt>4vl)t8_7Un=y|gA6*$P9-Pf?-b6XIb-Z2u<e4(h!FToMHrwM+0qIE`~EUX9b2JF%9hWIhG8^x$jNtyW8sOjTHa2-1E8|AH&W2bOK2OljzmrIMcfUwr}LWh}rmX%2<&7IRvrdf+&9srNoX3~YtO8KU=2!=~Mi3Z@Djkp@=l9JoeXTw&_mnD4T~4E7rXymFg3DoK)-97)HwLxzw#`j2lbfL?PZ7-s06lxFQQM=AHvoV@rT-ltUy`MlV~nN?J|3W>YM`PxI-w;BD$Sa^%=O(xk0j+R-<B*yxjjb1c=Qd?XHANiQO{~Zi6VTK3)z`7VErHKo5DN_K4T8w^b49r+{U&d+Xk0lu^6?Um|Qm2M^H|5^-i}7s0B}{xTrgvk>;L+R@!%XCSt=90l4%ClIR6sN)=#vJ!70((wXzQ7n+ewf&JziU>irAza#IlX4%kBoPU2_+kH`yD}Q3%)hYp{lz_=k|#(jq@Rs_KtG%b76Tcy0g8IMUwQ>JZ?kgs!k^Qj4=)##Zv}v-#%6C=cPpuQN~|s&iYb)9J7Q9uqyGA!eN~yLXFdw^x*`onPRXbVa90hx=&tB1^fq$$%l+bG`FR7-Fcs5`f94f+mX>IhriF5na;=V?DT@8z;L_^XCXF43Seg86Gi7Uz!^%1(=ckP5YHwG6%uJlVX@tk<SDgpIVh=gt=*}%?cWn;~!pW-yy?Emr})AJNp_BU(f~3`A}~;&|)2~p?<t_)m?JO>J;VV^T*v*=_vkBX*S1HDxly>6KC2yPTM3qnA<KeLd$x(Xt_u9x_fvmCSHcKmNq?v7Zy~bh(hEx!(R3Th*{LI#I?j6ndF9^UHomp*4g!IhyJP4^`ngV*jR0!Q(!BA!T4JgPe&W*2bcDT-|KY7{F^aVAOwg{9OLLr)M*<|65ng1aobY6O!T?^_4DKvrko?ATosc`A!P~vsQo~|Fu#(C)Zsq?<LCY)2aSFPIGOrZo<0^Qfz1)>tLzHGQ~`dQJCHC;$Ytm3^pQ+>_v-z^V<zrl%}Y|P4_Dc7rw0q7q~D6}BcK})s~QlV)}&P1=YWI}6$c)YK0F6QZRE@~XN;(Yr`fNb>~5$6$;@;c{@=1TH)Szaa7d_(v&QkcIIa(YBo`q{q-=4n`EN{-7o_kKs6a}5qvl7L0&7j5sv8%j{p8=)1&`deVnZrRf>U|iIEm4T0}@gIZ|yP@2`tI$dFo#?03>QBJixp;r2oCpV5C3(jt!>~t)NO^F$TJRnI?!iHUvlhUk|K>V}j1oDl0*)O2eu$*fw@7D2kR1a%EPV-*Ylfj>-CSqF_skH2Bn>1?+e!sWs}dW&p8YSuXbO!gu5M6zB5^CvRAWhjR>z{U_b0LRGl!Y)x*r2R$3-P!$5~%C2VV7&RR7W-Tb#vLqPmt9D-3R)1cllL;M^IBD`YIH%mWIuY}=cTwCj#9G!Aup42D5PmtH*n3;Tjl4l|QE|C@M79WS?i-V!IY8Pp9PE9osg2=`K8vGDMEcF8V6-O-GIa$LO(ZZ<5Sspg_HZ95dw+I>ZptYk({m|S@B-wQ2)Ng9C@L9BySa-mG}j1C5?N5_Irs-UvQC%b95qCj;bt??Y9AN?S~Mss_q&Kc+0xtgHS+WuthU4l4a`(<4X|F~$C({-abRix#cCS)_yGFc>X`~CvJa$`gN)fP)_G#}c^QS{Uo8vw2n7$BR+1(^u<aw`?v9LzHgv{Q<vzqZ4k9K@C|?>0fE1TVToGFXa@KJF2y-?czS!*i>oL{dKIYp#vY68_&`_GV3$KT5iJT_#MUc#)vKlT=;SvUUImn8v`}Y7~LoeX9#5`jM=USk$@-V=}_FJD$<tcbX(BybB!tV&k(UXPnDeQ&gv=vidhUqHBj}Gx#FJ7eaA?+H(6Dtt!jEl2!o@oH>R*SY`S~dJUNZ|PzEbfB2Q#k^*v?TR)DchykLc2$fkZah?+Q%!r2*hI+CU_4ITC6O9Aq25f+^U^ruwY4fl(qD6d(JmymA~?}A4{2SD#YQC1X8>R?(YJC?cx6k-Y3T9^uDkA0oK;^teRsTJ6KHKnw9S(ycpz&qe81~kRybnV3`{%r%s^KJ_h+kOPRYW1d$i8J$j2*19wTX`s1LqCufolB?|0GIL>9)_1TKbqdOCm0N07vxQ3||5ccgEHk^Zf3WGAqXDiAqfy^m??<!Pi25za}9~lu6w^bo?@YV6ZBqUMiia->AB#T!%=Gn<0){IXafp%_6@s@N0CcK#YZ{h{cF>*Fb+v{N*Hj=%#+qJ?|=;rjd(ZvJpq|^YY*P-yKMx4lu?ocY}jTdkqvjQhu&VWZO>&d{}=qwq3s>W=1m5*8tr_o2^i1JbJwIk2S|InI*7HfN@9qxNzyGg@q@n$xOb1cAVc|H&hgJL%vL-h%<-R6MVEjqnt*5EfwIY0H&zwA=D8I<zLspcny8NelSi>VCwQWqkq`ctjGp-&V{Za%2#_zzdvtZpk-1lA%gbD+<3hX_(I@?3(&@s;2knQ46;d$tmq?k+KFJ)~{Djg}j^WQt?+RKHbpHFAd)<m7|Gc?V_5pTolD#R+@f0U|T|+R^LhHj{iHc*nth1a+Sff9L>f8JM=i8bc}p&523E(i!9Wtg+jiM64UCPBwtv9vcHo$>)wq3kjZ>QN@nSp?f`ib%I=;!jG~;T8)zAjW>`hnHD#R<0G}kkna^Qr~`M9jphLH(?801EkdO+vUSw9RLSa#>cb2Zv7j(1A#^Kf^(5FM%i@i<z`h-)ouv9Bh+Oysa4V{pU`d^ZNJ=*GzDM>bT~s@uqNe3+$n=w_bcIQTuxPULGpDwfD4}6~B0?_7_wsCJUrjc92OP-ut%<z+iRwoKVMh2kYfWw<dnT@gS2l1Ur!#mY@oZ2g<JsEdg7AKDeP@D?uGEl%ZP>R{Cd!DJ$i)Pz=$1~cJoZ620kHZ_we4|5wN_>SQLCVANyW4wTXouaMQLLmuh?*ry^R@`1Y@1_{43diw4Qv^=^P|kdJJ87v&hoQt|Bm><5!27J<uu_ay>D5q}F)~stl;nV1sKONlOb)CIsN^P5-TRKM3?E%UlY(&(Bp~X04(bqkiuD*H{{51&2`%3Y<0_{ZwY|1dKa7r*NiqC1GZhkY$QoUX6-emZ?JcGDH;V7f^k9B8E;*7PM`AWeTSnuxb=7(d)?fB331?=Sgy#Wf5XBU*QBCHS&?yYqB77>pbt@*@65lCs#%7F4e)d9TwNM!jt)DG!27#mOWq#9e4F;5~cPE5@z|sv_3YL#|6Qu*bJmR92;E@p{(|dO7Nhu&{DySofOGt8x+!qFbR+@d5^$?;-n=QFDMhv7k2VQm6wtgrAULO7)FH;#Y8D;VjJvV7Sq^!-2rxX1=#cG8Pn?G+?k#L#rf_{TuD~b3A^2m=h_7G1nU=S6pUP$jal3Z-1>m->iO<(>Y!9Y?xY!UE!4rJ!NwWRu4lanB)jc>9tjxf-wTO&A$UL>XtVyXZ$37*JYIA$zU><`nVv@(?22x3z!9Yo8wP|W<VanC*8Ra{mL5%j1=UP#ZqlMA>Yyj=9*O)X$J!8+C&sq&qqx5yan72LSH1{XbaYtwh+Q1bDfXOYv~<dqK~wd@)mX9N@M4GJ)teJ`^qB`sq|(yl*<{a}Or)=V2cm5ukw0M-B2b5e$-;GjwHvC6Hd&Y|*B~V7TW-T-0t^D~xm<#HO$C$u$c-%h`z1?k22T>!z2oqY$(~jv&eDm}H+)nwC94Z*!$eN~=##KA#M~sxMax&d+?cLl^QA332l7$&@<f9h(G&6_>m++7!&nEy=2^hn@!9EQ3?0T9Zl29<sP{_p84FDaEw?o~;q*8H<fLgdg}Ezx4e4d{)l;=UFD`ovOc-oU0-ag&Hb=}(41t1xE)0n!80Gzd3@#=_5Dyr`5hq>nbag~HpJ<Rt*T(CR2SvKd{f>YKwPDd6Y+r8m05<uO3id$(K262|V!bwfVG8dBK=;_aa*ezu_}8%tLd?~$w=$(Dt~m+iSzX+(l@7}xHy-djUGkGLkqS2GJoJL`4<EoQ9WtQO4hoWH|GKu!`loAIDR;%JF?s`CDr*4ByR4TAI!Q2&<FbbDesSoo2L6@xtynKB?IElI<JKBJ<waq5!(l~#fzY8-c~&YZ4rhd!r<g+CaB<8oVYATXD%&=sHr}i<B7W8kgHJ_1XzQ_qt|RuWbpaZ7yLSl=B^w`ZAY@2JLiYWhHBrQ*&-y0rj6kG?DbWy`DJ}by;#o~N?&?<)rNjvnt6n)!ZDP@>$eOa|H$g(GJ>02Y+V_VIdwYkV*s8(hh!3$fo#n}Q>b-Z)PpI37n+r6iwW40SdULJ`pp*`^nZBll8yW8SFG#im2QAB*p$rOU-_<Ysy61dPp7`hJR4%YuZ9|n&I<QI<!d5{paVXkJ6#03+K0#H$FLe4+q(qjxHNW&`ezulHCU2RNYkjVQK5g2bDJemHUd(A8KXlsjNZ)b-j@IGc9&RX~E|w#jz6)i_4hjPK1MiD$fDE3U?1?%2Cmwl?OlYn>;ampaU&Bqh%UYCHa9^FiRU4`>r&5F+=M=vgMl%0bR5lMffAx{w>>%i>U;mdXb2;ehgLCx^HLCKrUnbxedd5s4g;{$F5MFQP=NCwvToYt5uU>I2nHuIB5m5Z!a{gtUaaVvp0SUPsb?GVkWK+;-m}yVav*_2b(cXqO;ns4Eo?WAr#Hm-ckh5Ctw`h6Fd3yZ-kZrFP6g&F+C+I`Ra>?>63FcQjE~29$&hkYF|B*hskF>Ar<P5#Aa1)$;nzSoa5zD})F(3=Txm|T}B<Zg;*uewqfdA=wl}s4RDhuXrCp9IoL3vSjC6x=do#-E*D!Lkk=4zS(dP6R+e3r315tnWZk(|<X|7YwkN*IKts_y(sKw`c2iW`wN3`p{Ym^1T-+?2G{DP_V2NNBX*HWTv$4WW~RqLt4Ww7{w;f84sW+xqxQS5UwC;`hhxrTYLf6SHKU^y8A0eRX=!1wcId+d0tj%_h~MA=bZn6HQHeZXD!Re4#nu3-;O{4lGM}B~-DwrgL^k3N62~x;KY}(VndLFOTbb$9CAsPUPtI#d#h`;$G=%Q%m_Yd_zgWf(;ey%9}791tx8n71x$AG&A_;2n;RC9F$NH6ptwv0_g8!#Q-_J5T&UFY=(}f{ha0%e^np**;T3|)O;ILqtYocE$>c!uAuqk0oh0RxVqLNW@Nlj{a4=j3g_;`ThNC-t3yp(R2@g*MV!Q38`vISVy`#%cb(99n7+`vqz*hPgeLj4O$KqWmWlRt?-Gb2U99qm;K3{vB=Guih@n3kzMh>PPmGG87nTH<mahLFWW}lXEzCvCk}fzv#3){MFNhmN$Gt;dN%(R{ljYRpTC7Jfa#j$@wvdRfm!;4r{b9E};^zOSTFKtHq$!H0Fdc5AlbGoNJw%nr<NPfxA|;v(86_-00C6o9R7IRMcUSNW3*H_gXfG^=juP$|1R|{!J(k(o_}YOrpv!T)=ro?By&8#S%g!$0uZoj@*yJHPm&+cYTO3yCafQWI)Lgc%mbt6k)*75WWGy$wE6_fDO%mT5y;p1t_C5|hodfjE)Rj|hl})0y5qvt{FbP9}hDQ1&gGy+bJt5)34`z7hZU+v>l$z~$ny<e8_CS(RkNi?7hg7jm@r{Za8-V^zj7bRzpCMCOJyS0i))cyDHLEJ;I#M-0<ZPsPL!^U~&<axH*ETYIn*b-6%UCzFBbldoD~WoEeF-xHi&0a4#Utd1>R?=zqG>oL(`#5HpcUbqq*SxK{|szHC51wc%KkYVVXKXWlxKPYq{MK+4H4;?IDou9O5UL)EuBibG=g+3)M<EiHGp|!UNY%Q8@e+{dBL-kG?j9XtMK`&k=CByTV~THWEjvZ&~Ey52y^+4>KxiaMvkE4k~&$b8ZD3Nmy&(jCQ$1!uD#B^g75~=?21dsu`kJjF7v*VHMdPd!wXjWPUiw2@B}j=+T+@^ikEH!6i-1;eA|I=ux~P8wgTThW%?4DO?C1~Cz9aL=SLIDs9P1xY^)4eKM7|E0|pb!fWhJ>xEI(1rl5eo^E6|r7mAS<Nl~FP4?3ce?ZMU8B;*T=xeY&)Q0&#6F#+PwrFj^tU|y2IfFh#A&wu~8BVBk`72SDd!*DqEZH(54Gm?WsP+%O@1g<>Hb`z%3Xxe%lHS<hZ5^!524GqI%IO_4ES@}t%zWvx=eq^vbJ;pl^O2Blx(OLAxkAq|6>gIS}D;$yir&Vr!bK(Hy(Hp{WHJ^}|pUqt1wora|{nM#F<dV`UFRT=i_0U9WN3u4)Q~^CIa1!TR&!-&F;i|uU073;dnw)kD0{ajyT88`^+!S&T{5G%BTiDpIeJS_etlx0}Bur=N7g>eR-ZsItAzgpbbhqV<Zz!vrL#GM&IpZ_u^zm$Y=iDW<x)hv7f~nR?3r`TzYvbpmaSyagP%;>u(AX6ldYwF(Aab}g`x{a}T7}~|wCG-A<AC;iI6C%k=J-hWKd=5a#R^D#7MjZj9=xNp2LjH8Y(W$lCEl2ZHidYP&dq|Yh@x&s<bcAl2C#y8{IHGE0{lo;{|h=6E*ebh6@hRojX^brB2~l27IM-f%pI;LdPJ}1E9JxiyiM5vT@Vd?WD7ZN3lS%5k<aY@Qnl<{$^%e5RY>)1Mr2}}LKJJBS(j+r;Lr)sWq1e7#|b=X0uA&2bXi#Z$fT83*EzgkzY=(MWB=2cjN##%zN{ht)MSPXK|pi03*jc(rF04a<(#3{i9dgJH1H2No0mHu+#3ORG|j<*>_=JltNFI;(x*9&0oK-!9FoVO@RgzB43TnS6jz@SR1(09I+M{^0?^KQS9R4$G)>bm`bdjoh{Z5CIY3yS!UpQ{)DiNd^$~jPHP(cCN1wm0Bk6ro)Q)ek6tR*Bt8-Y-dU95O<e5w5pP?m*?PrcF9l&n2|K0>YvJZ?1g+u?ZnQ#!U)^pS5fF>N1h{znu6W;)s`%r%N_f6^g+BLAu5Sc7z?qRMd1Z0B7>yy72U{KSxH>~>DYZ*BHt*pM880qv_?bNcEw5;FY3rQ(`;7>Ei^7Az)!Zp)`V|E>=%(h@K!FnEXOTi|t#P#x6H1z$a)xH*~uzj_ab>{iO->?+GoCGF}PN>f!0b$~PSi3IsDC%+BXGD8;XPGP%-38Ts$TR9txHMw0av8WrFFb?Q1AlV*IIJ*;C}q@6<%(NxU>MC9CLxP1%;+lm!)~!SE+DJa)liyf=L2TO(|#jL;o&g^&fo8U$=0<`5YOW6yQ5{DkHVkWD#f%LW?2|$GYM2%PrmE~Vu(GE^s^lg68B6SbcWl$yZfFVsD%?;EX&q<!NGYE%u90IfUU|qv$}yca@ZQafIn%%_eVodm%9$IJ|sVoatoC9fCL_4OugxUQOBPE4rC?IZt+lBPK~CG59;vpop;kzo=gleY@p4xUb2%N^nx1zDTh4Sk`{~!Xvc%U!e8un^_-njQqu>k54iP~s&8vik5gE{1Id1qqOIZuOEe843Sg1Qm{s1L&J@BEb!DIVzs2};O@tx4CjLoHucl_7bk;&7BsMUik%yO|gAu$)Sa=yRC{PR_sC(1yN1EY+1kU&Z<)zACbyTE{H=ZvDfQqN>wxHa`mw3tq$Cm1iGA|gxs_MWoIx^m`5YgfuJQNb3WWZ;#^jP_4KhDmBvDW_-pCd!DM0Xo6ISN9cL4ep$ne1k*{2F*jKQ^c~!=coZ`>%-)dUoSf89y`PZGDkg13bKxng(hNC7Hfpug<0hng(<juHBOMeqq``E-7;>ih4dvLTgm^MiBy%=mvtO<&jZ5@Kyx0*@cz4Zqs?ADq1AzXt%a`(Xm!gzBIYH?AD1>n$4kp*>a&Lf*%>XUB$pbM|}9(+3ae&#@({%|8O+o$ow(J6>i0|oi)*rHesJUYcatabj08^57pJ*BdQcv5;$3YBD-s#?0<O~&(;+geP{oOn6gCa(5C(9V#);){W1MWv!!C6eRe%%m(pF6gwbw9FRsH;F(#xq=cQB`=NkRr@gUFHt`5AImYgWAhGJT2udKM2Ghn=%3z;gY1veOfrvsWWm&2A;+#KCSNpjB(wxKy^@JZ<58305Eb2xWM2{el_jLQHvw^DOlN}xXnE!xxMU|XB)53~BxJBrWa224{SJu|tbc4jTuN@-CL$LxfP9E~K*9)J;-j3fI|t%JXLED((D89yFzIU@DJsL0S5MF<$bFG9m3osP6fax$$S139EHfJ@N5*`z7xA_ytci<GvpMQvk*Kk)o5nn}KAWDNi^1>V4Aqt^vmMb==V%5$72_X{g_{qM*{`9l5OrTW_CprjE7=D`pj+gcCgohb9f1i}E&qJE=O2*dW<dJ5rE<>aqvek|MsXl->U_3`uYGJ}e`wV;LjblGL`^%}3-Q46Q~ZS_XRBtqhXhO3R3NLBTfZF?yP1U11D_%!ZxN><AhX-gFDB7Bb#>llCRsUs7%*io`4;Zcoxu!WakRcKv7YH=!{zHP88RRb-FXTrfUDyYKlsvqes;+tWTlK4MeT@Yz~%V*-XOqA|NZ0=o%5g;0v1>SwR2>EAS^MnahXKLH}7XfC<;_NrkJf5lH{GwWc9>%hn<crU9Vbmo+smr=8Ta)aHNESWRv!#u`iOb|l5?JdcjxB~-<;8s}N0FQ(N&M`O4a;gwsB?GH$9Zj1@RuH}L6~s@0#Ys`l^U!+C{)-@UI>lwue722aB3p(KFOlP^VvgxUAAbcWI-+88!epFQ6X<BrPbs6*Moi@xUR>mYP_K(K9830Vbrb%r+;(@j;Bt6Iau&{m|v~fsLrnKS>7haESSRSG7!?wruGVzgrq$AbOe#id?G>WC|-^@&5@mHo{ZL1v^Aw0QItRG<OjJ%%bzmli57|RQt%$>uOI&j?_i5dTo+sR4-4cC;=UiR<Lk)N3LwNOy-Rj_f_5e*A~Y)dA6^oA`Wb!{ggih$1JGq)iE$Huo_psz<%gfG^6y!2h8Ob3d~DF|Yj5uX9VTPMwoRs$?w3UT(pG$V&>bWLuxtG4>n<VEh4FW0Gl|_R29guZuP~jG0raS7f?jR<A<?bQufYCsJxD%5R0UQ}umCqxccwaud88EPpAZmii~jy*%Z)<g9?jNX0O$a8H46aCn2>Sa61<(Ff69vx>yc34xT_+aTzN1*$O~G|M9WQ4nWn}S_pZcXN{C8*OVdyS%HmC_=%Z!l_6VZA{}^Q7Gh-obVg;J5+4DCsk{S;Y!Qc0NxRGp?qLu#+;Id;E<NRNyKwzCt@~OtjQqeq%5rn#qN3l^|$N}m~{y2#cnt&~O`dTOy5`ku`Hywr9>-&BdYf#xRJa0Pga=qoE!_15P>mv)b=AZ*!-2~+YdBD9tWN0@-05JW7b5h;-5aLGBjdL~oKfa$iRDe#w;2YwOaq7EZh_7*Pr20NBs_)#W?Y=iG2iAL>uifN)U~FhQCb0g*T_4s}-wA^04b#C~l+5eRNR%;YGt<_0uXBAoO<ONv;2@#C)N3A(3%TgJDcNZyr#hdGq{>6U-tYgcAwjM`E$uo=cd-$xb9ns}!vVe`xv=Bu;;~{LZ89WBy@@;!(QDoUsJv(&ze3oZ$}^G5AYlSZr%oi4f3Q(v%0ic<uRQe2jZU;NDzvUR?#s#%62&f>WB77`HK$AN?e1Ztj!7vVQ#I&Gi0hKJ+XYQz_W8=-p!Z}@vspgh6#`63Y^B6jSgu~+t_XI6#|u7FZU~2}I5w}0+WHS=KJ$g?sgu8Pw{nMer4mgkMm}<=Bx<5eU58rO0e7t61N)CqE%tS$Am=ScRa%6;iI=7Hq$k<i4eo`=H1UoC?8V+#EiUqJ2G~-DfE@z~yjt(p$8J!8&^kVMF7s}MW>s*G9+^OHGJGoFGu!jN=K2Rc-U@v^7_w@Qwj|p1&fcyksAplLU6abegXcWaD=NmVKC@kFyLZIo<JbJcSWX8gz@6RVdRv2R0S8}Lg4QATd~MDQLJ5O32a69&W%=Y#&b@Gx3`pWbfrMRkS=7ga&R@ntntD5l(wO>hLz*04DY&tJorjbaXPz)cbd;*Z^{EzVqBt_J_k2*p^HEY2dLJ3l%-qwZ6#6-1D(Sh}+W$8|13p>aEH(3mO?lqXhuaJ2K}71D1YV)++w8y}c-%y^WkkSh;p_NbWcj|wP>eXpCAZvWP~WM>2Rlz9QX^DY&B><0MK}uB>mm^fO*UZ#E_;TOj*pt2+wulM#}S$LA~Y-S?G9m-uM;?Wb}9zHarzQ$ljRIo>Elo$w>l{F^hV!%Or^>6y~3I9sw1@jW#DgR;-@U>fk#@&3z&ag28<jeGG++^vLV^mVq9wuINSkpjffm>b>YH2kvGqru^j|Y`8~FFjqLzW7#(U+BPza6Q^#I0P1E7bFj(ZU<9XC<dr~Fo9u>P*MH$=ZA&m?;0-2X_yrY@notTn|j|UX9E`)KaXPYXrp0-ho^NNOL1~?CDBTpS2xs}9AJwQ|v5(q3=5X4!i87c8vr?7|zeriN2$F5Umi%Ol^-$=KxyoAb^O0-Gn(=1uwVPE|p@kP*#1t%WxrlR!IN~6G3q!evHPM6ceObI{5;KS@B<5!75KP;6dAbX|&D`F1@uY1y?5%@kAt3Xq%JPKHAIe~iT9)K5YFn?ABNI82eq7dH`{rGwJO<Rm2t&5mZ)(I`HBs~8%13=!fuC6=$dFkWjAt)r|a@sG6C~Ve6jkxtnQx}|cMX+^1eHJ*c!O?B6Ek3+w*iMKnTn-sZAg{x1gwr$gr|E+f0dt_D=QeTw#1?&@qMXeb90_m@*5p&FR6P9D7EH%h^4tr?LLvB?V<iBJS^^_bUy4K5YtOZ$B*{5p!7>MnHX`AteVlFyK();OtJ7uAfcOxZ3iH`Z_blf4{#zyfZr@_?bN?U-NJ{GSaHWoT*R|O2HiAwW4pB{^MxMKk>P(Vn*paetDzI(vcs@NDNh4@iV>WL5_n4bfS}7GJ9Ct>Sl$3yclNkHA;bQ+ZVrpwa;j1<CRly18FQx-*>)HU{7n$&Fldo+!!|#6lvu6Pf8Pb~-vFK!KPfBokDKF5ppkMxWNB195FaHV{BcQAAjKB<!u=dq1!@b=wLNvEjDu6HoUSjaw#B#gXxv(WVEPX+e_#W@FeY!|q3Tn}0<F+l`N22J__;Imby<QFh#*}@Uv`DJZ)DqJ`b+FrU`+wJxJ4SY&R}h^jBJF1RBj&|MCek$z#{Ydgh~EMj3e2vian@VMhlP&?PPGW+^ucs*Sf!Pul?su_zf~Y0<4f4cIfCg@Ii^Cgu3^23PW$n~NqnjZ@cjb!l1upCTzMRd<Ya=xp#IezhZ%UY&5_Dk>6gM<A6x+Q&I`E{6n%o?q5|Z-x4mhvvTl-li#dTl-8=-ymII&FREB!{EU%2K__5hWA3uFj4J3_)0yCU~!!TcgtzGETP}iASASwCj6@pX^LuwI9jE@eEPgyNK3^aBe%nN^kOArj)7OUX^M40fJ_Ct?^04#VVMY|vi>wMH#L{Rrm1KtMs<6)_?cu0#E-)eJA#o;Od_sJ0VC9~5qSvIwI_@OZOTuLqDJe)qmnGgQE0lsJf>l=3VwQRV!vO%%!sl_5-iW^WpBwrn6<^S!$QGsD_=L9=SX1<Z8AVH#wlpJI@>GOMrbwDy=5sNrotCpw=1|&{H)#NcH@eap!^f6BgAMP3|V=)4N8^-K9?(2-w%1DJSvoLBv)O%T}pum8}8;u%BVA?izf`25M)RiTuLk`9AA1+|{>@G4DzO)!|<D~m|gM(WeI+E_N3kbdZHs=ZKz_Od63P}w2=jI+}#uTTh2Iix>sQ}6om<MLYHfT~{+a+Ciui*$!!xCenTRKFtu&bltrqh5HZ($SSvjfKm;szB$X;F;n&A;7OZ0Z%xr&Zva{#4gbZ@}ZnOS!kZTz?AJt`=`JkE~SjU|TrRpy>@kk;+4d&;n~B5_;B6MIy0e)-n>ElDtXyOKixHCmCoOSjm(~dU%A3aM@8d0}35M(DozXHrcp?TP$wYh#`%jewg|*uEH)qitW5NLDH{4)x?L8ehxs-#8dV->q&Y3o;^&!IHNbEev_0n>o1yu;oHR6IEE!%bTI`Vs^$w?Kt8{?K_Ys2WBU#{HyWq<MzzKj*=x%M^LKmh@$)1voJ3w!z%t74lz;*qrRxUme$~_J!cR>wJXi~bw~%YZVgOpUykcE1w+52v*P*niD)^*5Gxs*1uqxc~o}<$D5Nxv3;2Wj|VdZUWZyqmrJ|LgOIAaOo@5=wT^)B=)1S$mmE<)f;hN=zl5Mo$CBUeOhQ8aT9p*fMcLfg8ob;7jk;NrTzxIAJ$mwNR|6{c9%6)Up4duOD#q)pAdL?FyCV}uc2=K|CM)&j3(9u^NB19cHxmi=0afHSbS1U%xMSVHrnCh+)Dp3)xY)DxJmpPesW&gF1Z6~q9L00yQDI9%l`8gQ39Zr|vQQ=wcoSDK=#^UA1lHyG#*rNZpvAaC}EqJgKvg;3*K7X>yqh0;J$OK*a0yV6>1%ZeJi&Wd~8#1|GYFuJL~P#X(WQ?CAWPvIyg1Wfm~OX-UMj^>UUV<BMl)%gOpPFjg$OD?8$QlzSySM{WYkxChu^`0@VQ9aj{<agM(R>o4UrdYb7`K87f7LMrBnr=617Cb59;YJ*Vv6u}?v~!<#F&1;f@G?r9I;-*~l?-2wN<^{FH`Hx1uHOviGzz&(Vlx58IRjsx801m`Ai$|1(jdHn022fU5I;eM1~&j+@1r@9Ad7f468ISp+AoCxOlV**L4yHMjHh>)@c%KN!x5M|su~#>%j!6qt67{jZ77)$FNu34jI}Tr>T(%G5jvO%SEGsWOo-C)9jd_13=DHyYteMsMQ8~8agYZN;wTi&m6@Aq&?w|JVy|?(l?@09=~mOKTH?S#04+(3q%-^|qXQ?ZjQE+RqAlnQCgqoo_TrqMQ8A6|7%}El-XH=X@#NJ{(yD!u?5*T14o6zqoFA<7QJyZUG-Y`1sN-~e{B`p7m6R2}ikTu!Di@?1V@h9IgPyx4=ata8^{!B=7qzJRuysR?u>q>l9bZi(-UW5OvMLxAj0>tXx0Xaek^|69L9q9G*W_b1y{j@x@9b-7)D7w@A#o6QAQHd`0bo%4<}(H84~y;#k9vlE&q@F7Ug^UsC4Iai)9tW?|L09A*~c{UE77%P=J*scIktwzq+o&usM)g)DPPadeGiPvBJ=#Uo=sg>tv!;?T1JL{(Xo1AB;ADy40<MspVN>2Z!i*?W^PV9m|s`8=?3?6*)+yTl&Qcx-p{%ohLZ)$$Qn||m}p~xHA8Q%Z)4$EGl@-sfAMP@WfF;`%9sAb)mQDFWa!>)C24zZwSpunCCQkCkK1L;@H5@&u|RT@Zl6f*6hDHyuE%1%`{_Z-azOy5_k7|ev}h(?T>|*%{b(qrg~2R0p}5kUb8-~YgNWiLPeb49d#?m2^RU1{jfO!*29j~uOyC??ATSLQ$(3NJDF7NDMT1Gk|45u9StM|fu`p?Ph%{?3Zl_{mX8cvdOQ)_{;1;GWU0E!Wt8hEJJT4FyVtpu*JL!+hqBN^i{8q=HW$>T6c-b$QD#W1)3l|m?McIVz2-+y$d_Nzg5yDzG7WyB2*1`#=l<qExKi}6FpG)acMqq_6)`pL~vk@EZd#LgK$qL{8l*k&1l4s}77-fBS#;^6gomKK6A0$#C@gYhFsiO@M_|MW9A+^3}CGHMh>5J57Av97spMG`oJwW+TS_vdFDgC!~KA+D?DTzclrL8~R{);@wj1P4_hmwY9Ar5xF`RMzMPs;l7pMS$cs(pyWCxJW}-_oydCDK7YSm^46)BVBso_i@>g+wN#MxI34`5>P@3Zs3Xl|tl8DW%VM^8r%dKlkE43hkT`*$}Z7;!dB8uK`jY>U$e0WLEj{0Y2vu${M4KJ%U_NjSe4#Gz7XxLq{ZpRCixqz(5=%!X3B{=+Sg3=BHls=_AN=XS!R;L|CTjO?{^guJY08G4r~a%MsQmz1q*V#ket!bgk*H;`MrRdbB7k|EYs5I=Xt<c8FO1<@U8qHWH>6^{he|4(r^(4Z}S!?&Q!-G(SX<PC~|l!KDykuI0Nf^S0WxxHP70s^}`Ls>(^iq>&!8<!BCC5}@lE2teX~vD2v-zuzmGRQM}@yf?onQPC<cUWp2xY$Cm*<GUD)i+VA#Iz>&|(tXi<QK2Yal!L&7IYV_n_sJ61VySSJplc0!fEYlaW(RY>i$nzrQf@ZRDXKkg;~c9D3v6RTQC-WexG}0JhNB6)44()PoNEksW5O#k&8atFf$oS1&xC`?*@}>~Kgq2p5^OlP+9Wqw>!Zo|Xs$H*$)ruVJ90x&zi(1*`Zji*$3;*^q1;LZZY;0ZOg^56{%}Qw(S>_8nRa<ci{F?2s&W5g?ZW--mcj(~=C6LVI?M2Un>9k8kjiO)PS|?J86S=OY>`xYeD(4yj2RY&jC*krEk%Iqz6e4UuuvU>P<0UsCR7@SLMt@kG=GI7zlD|GD{g`p#5AcCKzP#eiw+%2f3L&|--Ob;WvtNoJ$0wo7TYCO#_>YIs$*D=ch9!OS{{ziMPz_87L7)u(O@tY6^$mwuF@;s`wEZm(k%e1g^bRhy7`a#h#$@i5$Mqb-h8pXC1i;ZMoQBS!Eja9DVWfZ!lgt_C=lhQ)!lV$-5CGx^cEf4g3XHy+Mtuwz03+a<Bj1y+=4<8HC}@;Jf;Rnl|a~9=sq7e;#`h`30^<UkbnLfn*SmEd_Gep!l@WmcY~`?SML8k$J}3aKizrkqE*(pi;Wve=jrx!AwhUAVn57uRV8(f!D{o}%L<G4ysCCOhx6tpBK39B_^bIvh6`)!);$&TbH>seMKxE&yyWWUs>7tJ!+2%1iW?KnjK{C4c@=sW8Dp4*v3sY{@miEgTvgwuTl?-pg<%J%7L#OSQ2um0+ZCvC7;b!7^NP{d?K^qO*(Qd{VjDkYAPfd%Es|W#>99R-jj{S@@iN2qW`!|58pp;H1LMK0!I&M!YN3nyXdZy1=4KEDmu{!xc`23XN-SC(>bEi7jmy8m*b-?pjzI(^f`tVK3kwbuq=9>Xm-8{Gq|SXh_X+>*F2q9tG?O<gkAOWKaPnR<@hb`aCb+_n?k^rW=bU0ip`Yc|rdc1#`tFu`k5%0T)9=PlHyv`7R=S%eZl741q-pwmq|2Rd!-5VJ9SsT1B{YYyW_3Dx^}=?&GaG){jO?!{mha~0kk^*h{M~8T$Cl3~WD}L9Mah#r6kn%d9itFxo{*!p5a+{0?TUEP=n48Gs)J(%<DCDk!smLZgI7!GNs>m>6OBgmBv_`SRYW*daCHv})<$q11rs8sYyN5e$VeH?MTCsbr7v(1l0NFH)-)71Z7|U?_45}!{~k}L>U1U!JLaqm>n4lTTLET*MBVEs`f}FYVCW(kDx-Tjvo&WzM5i~KyBSd!Xh2gOP(V`)V1R=LINWZ4P!|$`x)C~}!?~9+0Du$eT+YaSzN8iDVcWIVSu0#C9Od-++NlS$);qm@ayoR=>)-$q>F5_I5Zk+aNT?O5!uA+l=<jd!58!y#+%Ej-H-#80c7CLgDaV&KHjPSQ5FW6QOIqK2z%|APpZ0KNJtrpSMMHB1SZN@nv-aP`$s<^6Wihd9v~T(hnm#;Wxa2RFPkioDELCWIfnlw`y2!|I6Q?>(Gxs>hL(L{c6RpBTi#j$lW8ON#r76IKM#qZ6X45=G8WWTW(FA8A%EUx}bZ~4QkBzLc=(w@+79F5y00s=DqaN)PAJ&_TZXdP@>c!`9+C-h{Nl*vWnXUeNYI?2NbANTZm;ea8>C?K#KpmYP=izF-dUVh_X27y5ak0nbp3tre<SPAoz03ZsGt5Wm(HAeBVUb8dbS_mDslwRlI~v8lw^Dn0Jf7*`gAdRAc{yfeEGHizb6QF42Z#jsN)kGWF|b=Gjxv&<*`m2hYJwJn!F>2dE8^MDDgCE0ew8oXUv!aUSNl`C+bSuPP|_J8gtF3?9jRNcTy>UXVzq_3$9~5y%{q@ntuihP@po+5LNyesT>GO#>k%TriHQlfXpERYy3gm6#u;H{>V04WK?pn$g2@3KmjrQBPxQnRYaVzckkqmH0TcxQiHQV7Er>{BiUZ7+h0Ek_cv?m~RX?dXuV$>IIJ&6;03b-CKmZ&b6G_D3XfPB><2cXMJq+ryw3e;_w_h4%K---lP;k@v86HW8{tPjFhCoD^k#u=M;<nXuR-{#m8ENf}z(N^pr)DH=T{DvI)&HaY(uspaYi1hK-o7uGC^eA!ZjLBv4Kz8@l7-&-z)N{2b8Ld7Wj;Lk%xWV?@4S08#ST{JY7DL8QpgdT%dP>x;g5uLB2XkJSqDVHAp+YlX^@rXL7NIi`pbyij0`c#%hBzwf>nF#l-zzB$hZ{!_G-S|yUnIYfJWzf_omR3ZvQZ%6fV;GoocBT4SK3scT(XkADkP)t=;nQgbl#ZQPOXNAq0muIvV`1d5y}9`|nd~$-?(4Aec#0DmRvLjI^1|AT7_*U|7$8y<G1T8k9N;_U?E4(Zf5o958o{kLZN-!$j05b^7QsA!TRCta!DXUTM&zrA`NsSRpSYqHH;#`Bv3{C2Y`C+ZWiw3zF}sjiZZ<yXOf3%MQ5)ASLjoC=Alv@kd*o6eA-)!pO9x<h{=|=0&bDON9G?;((19?fJ<W`-5AFIvzl`<u>k*?h>L&-@S*X_nGKqL#h5D*ICU*)PE$#`+Iqm-hq}HUgFR^Y9*isOI}ZjEIJ1~5v?%2fG(tV$maIAIMvoJD&?)fbES#1Ax180)LB4hZC@MpwDLAUit8=y&tDDQ6$7!8gmd|B1_&ty;lVL?61p~J4N~$AA=wN!!rv<rC$SIaBKw|>y)^`npgO=T2bu;j7S`cPqeSH+==RIvL><;fkt}32iq~R?)OJ>BsDyVJ?if{}G&FP!)bJzDx>Q+#$&F;8%Bov30hDK>=%tR?Z}DKp@$M>59xj0G0l7%wlB2Y}12T2(eSUf})hPVbC9c)H+F@=i@{(HEUUe~Ca>ySL7zDB+Uxe2kX1zyl;_(~*n5&GWt|IPhZ^(bussd{}eZ8BSuQ#QrAG4bICmH0_MnhsDNPqc}>5KwZHbXJmNUMvh)(m5aiLko|3L5wW)^ZngY*9!e7ruWDb&$x4iDWu~(xXu)2l>iA)1_J{g6+u+-_u<Mbh0*By0v<HQBu+%VK0K2NZ!q!f-q`hyD)tB=>7R6khFI{&_tY5=Kfe!QD<}01;20&bni8~j;QEfz+zayh+@Re<yfmK!k|V+ZhPrcQT&j(TpWf)sGT$fLhJL&uBPF`PCw*v<b<F6JO5QD8>UAQ5Rj6Lg-T9d4`s(rgqA=+8R%Y3H^k{Jjv~o|Wv;Zf&g*gWK{6x}*yq^MS(Tux2kX$P@ZHS$#-U^khvG)RQ>W8<?mak}8ib_pJ>Ougp*b+<u}3$rOMtMMy_rP??qRis9SS61I%Qvo>ffSiGlGY-urV5zALj9bQIMdeA?h!!?`I9(xGQCT!`zi^CA0C;CUmVv0{+<AN{bKjc#mm~q=~d-qMT$C+O~6fj!m3R1K|vyhf_4oDtS}z{%$m#pBWWp;mxq2kUQLY{lVC<TDu$%z3o5E`Q0NA7!4qceh7TT@j@n{vnQFe0!3re8(Q_yqC4)RHd@tq0qSIu`1}^f<w`@FPFtp$vS@n@l`G2#U4aW-V;`VD7uKr0qQqG;BPG+;1#mWx(V}I_DXRK&!-+u|hHNE3^1=zyW{PT)G)Ox5$ZMth2cB?hqIKFQ7(<-u^TWgb#XTD-U3R6z(!rI6YH`yItv(2p-OwB28|Aw=RC~m`tt#$r{>|c5!8y9Y8IE500;3ACv4JyzCb&*k!3lkD+@yoE{Y*z~25ea00DOBboSW^Cd{b=#!zKt~{J}TE#e^H&?sD9*3732TmX8Ypka8Y1u!R`u!hkCrIxK~dn?;R%z}4YFc2m}wFMF5mQaQ1VJh0vCHpE|(yQn`V;CzV7gh>MzBUdE;&<>=Z5r(ayEib-E`pm_PbLPgPLtKJH;Sf_Llqz}SIjxx?P+<h6#vz7r4fQ}fC1SU&U;7YqV;(QKaI_H4lF8|8ODli!Ln86H0x;X7=;$ep!zA@ZZl%=Uk>`o}#5owhEoWe-z72UXo8y7f;H|-&a&|8QN6b>@1ofiT?R1VwLGJJK+%!#4gs6hZ_47#!=tE+lX9UO{{*H9`MmKov)PZS##Q>#Q<4<&n;3FRUcUxqME_>qFdj3%1<=++MI|iwElS!C!vnR!4v0yjPrQZf2%Q;N60F_q+#qDG^3`c3_YGn=bM-0_@6C(<|{87ax?GAG%fII;e4K~pmtY_GKiMy4E;TE#_B3ZGZua!<vT75gQkW<J%`9ePKBq60Aa_p--dXh7~>NaT&569JfX8|0LOAFq3GwB+H!q?1i&VW-Put#j{`aF2(WGuabg!hHy#_zvLvM5;OiDn?pk+13~zJD*P<OuN6h-u+~^Gs<m>9QWkldmfz!<A0;ihzNAi&ScBtwdjlEXuwO6EA#DB=L$^yp9UhITi&Qrww6pWk1(b@rv@e1Q@6hIDtYG=pLB21Ftr$1CWBAK^vkWmAo{^V6lvDx7~j<br`$r`kKSQgCPSG3%di6@TgtyL=->pDFSsnj!3}Una&tRDSiMkF5xac+C{_gu;8^>j?65GbUugMGjLWciy?yt^vWtJ_`=VT>>@Z<i1Q?Dj8V)s0>SId7hs7S)y30X=Aha2gBz=!l?(y|q}fhfkvj2~*JR7Vukw;qZKBC>^$Qvs$(iCEk4U2p9{sFMSrE)}-U)h{(%UVBWd}kj#fa;ic9pZwRx<jcDN3IJls`l*x`oEQ;p}65iTR`vc2}^B6Lwx*S*)LE?39B(SZr_><jEz<P1nXD=so1O=SX-AUP->wQ<T#Z`jt$|p|g`R>9-*jwIE25S1;pTP9+%)c#Ikb6|`}b)L*eylg^OV22+%hP98$vtQ1vn_DSlE)G;A&GmP}j*Fe8x3Ri=z#uvK5B0vopDS+KmLBxeG;o(7le$W=LpCh~6YgB2RWb!ToK{PuFeBs#Ec6R_48AG8qQ9y>=>e1Nqj&sgGW%RcjTiz1#%Z6eNNeSKuHkr#=w#*5~C=9CFFwoJ}qc#gh8O%QqT~aM8v9iFqt_LY@?9x*Sv3bP*o&$JMe=b)e<mpKup-FQZRWin}Q^r}#X=70f`Tvc@74lfE%pr*biC{_Ui$aG5xY+nTCQ#mH(BM`Q4$|J!W3Fi)V+DLXPL2?3;KE0vFno8t{vJSCOD!F~X><`gI>)kTq+a|kvuB*!l^R-8PqNI}p5+IMhvw%+17B$^jB;i=hj1n>VE@Z;IxO8IBm804F%9jQVC%KZon6!NBzqr-1YzB1Tn^d>I5=>Mg+blRS8=?gScmpm+`~^PC^JL*y>1g;bmkpuLl-!A!__ZgXr#lGT_`Q!PS_Y6#3IdXQ@lea4w?l>K{X*O<EZ~gh6byQlpFhSyHdg9tcHNx4WAB3Y5)GSc&1c<fVQft3Zbjr@0pCNr=wxEvv2gAbOUq@K6?VKc`f&~u$aozp7?tB+nEy56=u8M6kRpO(H+M}qgHcRAq|9$cBG4>y0(4jg1mH!a&lgb99JKxE+QsHdHvY%sDneFtqQPfBxOUYZT+#U3MvFcrLnDf4p<=~HtPUtMr{XajtNmnd_69A=67NwemdzjM*LqIb=mq`*yS;xtJiAH?{ug$WwQfPa`xAr2l_O)kBYebKU|*oKN<Ev3C)KpYPWW}Kb5x9h(QWcjFG}xMvA6w`eC7YvaL5=mhBD%;Zu~8v?)iC9^>A)$)#LZ9@6w2KuTZpqO?~5#Pavvu??JXugwPQogtZ{7W3@NPHrLVx|JM3o=it?ck`sGirtW)`tjfrgbYa{{jaU>kk;2dqC*m!mj^#KRw1|(cY7m^Vixe?DdtVNt9lu+;DXxd0qwBQEUhChjw)C6!XfC0Bqk?>HcB*>XZdoxUQi&DXmfPHaUaJu0*upw-<0zj$0&B@KUCzzVmvg|RQdyBrk&&8!2UXrB>I$dBj!{Hmw{EFyu+><UU1Z5yC=Pt#w7J)7C3O^!o02UvJHE#v7l!uP3_CmQ1HyKScRAOwn8U7+y0q-&wm#-5b4xs`8$RKJdw;Ym36?ZY5-sE=tgN>e~C2Gro`CghrG5^klEj`99d`>kCoOJ(4=}BB~F8Ezz<8pWTj*qY}m~(+I#6zQYk*~3r8Z26=ex))ZW82!*4dSR*4tuNn=VUd5{1>4M!32x@^Rtz%6Cow4V<=BiIXXR;@NAsA)Bvoprny=r5B*X^`OAw81S+Ly^F6-C67>e3rFEfH4|cy84k#esh~?w{+m`k%N>onIE`BvBSfP#C~@FP<N(6NshcTfASgl>WYX6I~y%4<q11g{-Y(!gfY1A<D-pFjYP^xPDovpa;F{{)Cf&3e>Lly7c|QIuHc<d2rG6NCOJ*CQOAC`b$p<=r{gJ3;@2|x-8UR091%M+|GR*d)g+w%RHi5EKD|vjYSDUluGA4062?v>ea>Gr0-(>Vnbe$>EidR`M>XY_#smUP{MJYJ#QH_n{Dn@<%bAxbPvf2d%1~{ip&oRb+n{dK`5*FMx!?jZFSx1)p9NSA9*<L@P*OCsncF`o)zH5=(fAPe!k9oXI_~|6kV`)UEAM8bUz6_8Uw3NAJ>#-j$6{dDUcr%YeEh}&K6-0A7%2aZdH+`)kP3GOX*C*9v$mUS7G%I_1pMHB*Z|OZJ!Rb(GHFoX{`|w;j|3sKLOzhB%5wXu#nwY<vaaE>dLkA0(-*>h%VfLX;jqLB0<$2H#i=kxO?}}!X65!OVmf%kF{NuE1`U50XUBe|Q{R~!pACxHc8ZU`oS8F?;WaJrgbLjf?ukv6D8SO9eC#xGo_@PBUY_itus(>p0(1)wEMrD^283cun5)Y2_y%fL2j@o;=($kdDmbBnO#BnMHT|??%deAQ$fk1cU3{YIF~hGnl-r@R2F`?zjh1RWFh??qfobT8arJa8MemjM_}GXyy-^BJQyO{b-fke6xCrxhuLmP~am&sJ#A6SyH9*~Cjyber)y5#W^Ny`N%rq^#7EW^2v3M-R60q&k7Ch87aV~UJ=c6F(Hsmq6Q{dMUp$%(%FcsMC0O3jl;dS{qDF~NiYvF5Af{xpy#dS@zOAx8eN)aq?-SViY9oxm?J$O&jDf27LIcM<vJPRgRy;ANF@s?bGQ(pJdwG2G-d9~r%P*CxK8f#*fcQ`5JwjWC**l4Q<RCXd8^LzbJfC))XFu<=Ch}c(aqsmqLDjpXKtDkMT$jvj8ta~*+6GbT(RAz0$aMU3j9o-F6_14Tk;Q)Fn1c`iN2U;sj5&9}zt@&3@?eqUCaqa+&^HX+ed@9##y|ZL0Qii3Q5))OsuZH#H%a@6Uq70te|IyD_xJkyek<Gu|r#d|+w)N+Su5k*=@>k<rPH8@s3V0`S_b#EDB=Erl>9T-G@Q|!2IESMr@>Yn2r80a;cwKF2ZvJGmZ{;#oEI0um<eL40heH-TKY9vFGHTBPwX=vDIWPGfK6MF84`-Fc?4J}@k?l(vt~MdmFx$Y_|6Ss6CQTFF>;*Xc-&2yW@~Ya4k0Q{O6$hZ&g#6%(6gw|VXoJ0$XP;1v$JN}iZ{>*o;$32CKsbGPD>AhKlol{PbIC)3#gj~mgD-J^T`bz8Kf+4vP%R_K9xGcpCAv|}U*H+hU`pcsyD*BIX4EenO>pVY8EhP|M@re@4XC^h95NQoIwkwl9cT6lTIPSw%~ci>hJ$<jY{C?2fXE3mj|pj%KXW*C)>OqXWOdx?CXv!khJsE$9REIkEP{x*A9qv|v_kj#II?5Wq&D7^epw4$n5J?<`(?!-X97R*INOVNCNp9>AaBZ=!tf)~sOQavJX#3*c%@&|bZ{!$Q`j9$0DO*M5)iu|Yfv}@6b1mtMDk*AIY0q<W5yjSa7*DK_e9?D@$Rgd&Ji6l8IZ#U0dYYZgCgi~f}pHDe7WXP76nWwwX#sR&|+@3PEE93TpPkt_`eg!Ha+A?aS4c1QYvG#!Hz>_tAq|2@hi|$?D52=Xa<{miD;}4K)BLkANox_znG*C^0ud%6c^Oiq_-vk64NS)WZPKm^v0MHst8`nWNhyU6GAIrG|<b1kn#Y8wFk|KT?7gLm!a!sqgjygNqw91q)4bNTE7!=qL%iM3EQNffr@<K@x)7U?#_EVt+T|)wvM%YM%1*|_7_lV5;3a|HVYD%99Tr)$#C)Uwx-@_H*&z*3fkcU1F9Eg%><SI02XZ|-q?{R?d5>yS%nYRh5|r2^m3H}r393)!>7E+sxpM#nnvK@%|!)mKjm;X(y-DFgtl1&GQt}bG1enD!>a7WPFe`NC=a#5C^CMxc{uKU!iEYILS+E3a{vahdEJ9dCrYNAX4LS?NjzGo)N80zkLH%*heb?aQQwpUtf@T2)7<h^h~Gl+MjLguR2Ty|<RTj(&m>nt<Tb*^s^)#0@+ppZw~;wv%tc~1;JR#zH9K|NK&Q+&jR$El_^ocGK%^Wh50Z(WWtpbsC0*ez#LX>1!y;mkd+8B=ChD^<iY-d-Z2;>%<H`^jyE=rSKOC#Como*2mA$OI7vekcws^#uLdJf)!%NOdYxkq+_Rj!n;cHSi4P|_vB!+Y?{sbZ;H|^PHK<pQ{mNw<1$VlPiSE<*u_~67+gacC6^r<klBE5p*-5rVJso5V<($Jui=Qhjpt~c_#Tu$f1NF9ld8u-+ipwCruKX4m;--iCdeG(*giy4k~xQ5mMs%qb<*fsGAeYtCa*WHToorEE*f1ZBRmCgMd!4JC1C4h+^?wn{jnEsbmf?NIRq+0l6K&Y7G`LGE=<+E~*(WkOo$|FGDcG4Yi9^RSE1SJP`?bM1wbzFvWlgAkTQW+7YdhgbgIzd-|1q2Om&8eENyQRsnv}WT;<|E3k2N=$Wf&s^I8e<Cp!q|-&JaY~2X3I3tvVz9@?mMCqr1uUX8+&1c!j2=Cu@%al5#LW62is+wSO+}N&F^BP8!e4wmDK2>7f?HC9HmZKgT|_?K?A2MbfmL>I?9YARrISabbmP7yKhLoQb&lNQ6pSf+se8Et~hbl>rYFQ<j|$*t|+h&;e!8Q2;B5TQ|}|WaTV+H7R5J}W_D&yfmR7<_&<}BAWkV)P~D3IcCXekUzrozC^hItw<7}a=7k83`LG+h%EF^k&~;y~;1++h+@!Lo%Sa1fD*<s__{mVq58!eqwKDGiKw2oXHSuCcw>7%}lOD9}jR!Wfe#w_%e``j{7G<=O;NDr2lwlne%?U0V7J$*nc&I8bjhMXg8w<UeT>n`=`{&J%Ru8%%?TC%GBc>H#RG*mo;L4>_4DttS(Q0>9Por9-v`P7&%1atBSn*MPui>T_SV!&aUXm-eXf@NmUdC6(2iYzctZKbOL`vUL0TN}h*PQBuU`S&0GfiA_obMQO0#5~uzq3uyng^6vew4;L6;n15`KYMKp7W`!;#ayd^|y)6+nSTsBhm#O!b>-Kh1&zKphBNDqu~o)%cRbO(Z-9_(#I&>NpwT5Hfy_<Lxf-%dJ#Yhr2zfPo+$3FvYw3B$~EU1Aqn}zB9oy%<f?hFqJO(054`7ooB^PniB=%C!4@NIfQA|aIL`ZY0Y}MpS<BZ@u(Ry2)d>Zs@UO76)d?As2@{G|xJ1yarz?%R1!g!(=i&W+dszy~J~MT~j|4C4Wbe(K04FJ5E6Yb>T5}ItcuhJ%(KI#ZK`iUZd{e`h^5>m{W@?n}aLUg4D=Nw_($r_Tf%b7*N?lMd0(IGm%XBj)?I@JytUuk%_8<T$8g9oq3l+Y#QM(}uil^i)aM518MTfnAr~x}wQWOvcIzUOqK$vm_1M*Jt+awez#~SfGeHY7N#;$JB0{b-lKSeLe=Bl9Roh5CJ5w=ux0*PPWNMcPR2Hd{yMkBJ*z%C_KvaAoy+H2?K0!a(hbgvmwgI|hV`=8&ol+i~tqA1U(#7_`VE5^LvC;^H(qy254l{bp(gOety;eXZIWPrREnvx(s-$CbUY?s#?vd;A<g%bMZGs;kOP#v*@D_O0$1X~q3!AcMQetuG<sNh;ds&qjZXg~$t!<wDNFj!8RArNT8h@dD!FS>B5;C(_+w9G<>t=uqU{5%Mc1r0fjYCtLxZp5y%c)(fXB;wyR6v5w_c{!6M`xXi--Y)<W!k=s0uIy}YWA=q8i$qCtEA);iF>)<((lZFlh(*fQ!Jvz!kZ=F_`XkM{g&2^5CB6_Z!RppsUoOKB%M{TMV&3Z}7vA|z7dXj=8j*v)H6TLun_A36-Qf=l(iMvj4o}=wD-Q^>VB!5{Wwm8JhWW1O8k3Jgc%WTZy-QWVW?z7NgXe)8q|(aj`~p_P?UZrgz`R$N0d0>70)tt0458-RlG7fLFFZNKK!s2~d?H{RNFQ1VVB#jxoqDeuLNsaU)s)1WseoQ2XqMr{a--@D-gVKlLEjL>$G{R;+V!licxTQU0n>WbHLY-kcb-;ljz5L?F&RL&We*Opyx7lI5yk_eCZlEfRu3eMlGOK;zQp|DJ+;HaZ;SnSb!AIKRRfrC-%`fT;lJ(g^-Syg?^+jE0QE;@kxPHmZ;04&_?oWK!jt)-4jy2t>LfGp0(DRWu;4G1ya*>yUNg?`=+h*qn|A!T5*SJ;61ZOu9d|30KxVBDT^FPzjYCA#bWpkjXN9r&dr?%=;;vpSkt!tu@7N|d@xu!JMNjB#3fyMj59jEeW=V+9o}$+Pmp*5*lBv|7`H5u8>H+NTbelqNaw8SD4Fl>>TC=(-IR<8A_UvD3w2FhE<jqcLgW7&~uYW)(Y@Rh&>?`G4E%Id{psADI#=L4LCG$CAHoud^;V}BFU1D5zDNdb5<ZR;#8@E18(K6leL2C2T)B^LHdTiCr(CKsQ1n^Rv2=6d429If~x{pY3-Y?=?oBSQw9-T->r?&9Z)wOyaZ1NKZ-zhZ%uo0zcez+1WAZ0q8AqEpv99r{R3ldHJ*z?_}EGRAx*fgD6t6DCgY398W&66d$F^or@iyb+Fd+<SYAM{`y*N*ll{x`Hd2RUj2xk(Tk!RVm^Pdx>`s1E24(7KN4c>F7t6&ur8!xdB*4~dPGXwGgfO3{e8+ecQ)yBiEzEW;<|<tzjT5be~q(fu)4AD@dT$PSO_g30C{ZuF10&9UFGm<WCLHaH;_!gq4*&5Le6&Zb5#ZSu6x+DsgKm<i?piYc7dbcm1_>KHqe&dIVQTE(?10;$TvjurDg<brY;Id9Pe0`~Xg+u5@GBd}a!K%8E(v4G7qFaAs|DcA=$R`VKh^>QIVDGj|k>YxDlMb0E{QuKi^^}IAJpo{;Kk!ILVH$5UvZ2QqRLL{MqHq^SNZ}I^(rH(j<mNr)BQ;BCJ<Z$c+n%%Zr5|@I4j?I$Vt;zY6#%(Zg#3D+`Tzk(Z05X6%*(-qLU)9XfG&_Ii8gA$km-sZa*7<a##qXQ8%!^jwYMI&{IuIEi=*Wz=;UpW!EUA-lP;P4~3kOlH(waxYY$lhb0ZIQ{Lsn$NQWV^$<oscWPkt`dxJ__)40py1O73Y*Tuv4@sD&H@5b|x1xqt{<=-{%t8jwUypoEkp!r&2GL-_sy_WF^{Ervr(MZgl>=u>C?!gLmS+|jO`%(?~4C<kDFjK#`Ik4TL-L|b?H3TdQkpHHh+U7p9Q+At&owdIs+S&iSJd2XoSl)0diAv=geh%m0!G+#>@yseE4O2i?=^w04#Uok|$OfN7<FlHlIA^=;t(ImJUMhMZ&4txL!eg=l@_im<TSRwmxc*px-<^5KwIy)^$4dqRTE<yZ#sktHYT*FXY655=dORUpzK-~i#zfrqMV8!?Dk}v?wDl4?Y6aoUEjncpwo8km@R5;q5`-<?SLvV18LFzNUPr$WED@s|TJKN00>BL`C>ss#fb}1b^mDptSKG-L+c&z?{tFMu}aN=`O)OxHUUfjvw=+(>W^}g7E7B^~8DTOCMsmT-gD}-g2t32uA6aR0^`yc8F%dDJ>TeM#C;lgr~yJCzl_o$q#BU7x6Erbj_B3v380^5#WHn2Wa5wosngIHB6jIJ*jIiZw(9);Rn<7r4Wl39(ymUj;9MaR`Ka5o)dnYpCdeE=^57rq8d=NQB&$k!=Lev8k!)yUZ)$T_m}kx4an5lG+elxn!%CUuUo7e?1&fR02WDtR+98vC{x#h6;6@dQZks7@$+ZHnk_YakiA3$9-r!>D=H2=^F0;X|oFk3fBhMXg*)#F=dh0{jjm+o95`)6gLZWV7b6gfCZ}27ff>VyqH5+bTx#R|sh7T$ctc(sigajE~%yaf%ES!_EQn-^=R+y1=PRe4$Dnrobx2bgE3u&qzqBzE{i&62f)eW*E(HRZMl?F4>nJx*Am<YpYDCT7fTQa!|9T>)e*^DyZ?~4I8k?y6s;b*n?HW&m|2WmnL+z&7)T$E#PAONUYEMkqVAG2*v6B_oT!P{^_^FzGCSbJW$S895`fAUQ<72!3}ov;pBrpI$8pW(7iS(e)y!a-S88FbneNu`6$RZ`6pGP$cmss_aYqH!w2M}@r+`^-E*EL*MMT|!e|U~I+me5k-8}7%k*9k5Pa;XSW#CQO6l=$ckZPzb~1HM(whPwD_(>F^3<*7uJ`|e9}1I4Mnj?`R&WinoP@u+<!+tiOP;kC4_*ceyA{`M#3m3$Eq}q|PUbj@SggJLWu{&N^`(q8449cw9I%GY%%@l`aTsr;7h*y@a;1Zn<<tsPv|r$J>kkCu>>)uRk1zq?#esb_kEQsl-o+vpvd7;+snlb^PPwcWrR?cuSnS(9hDWe+u>&IYsvSy#d{xXg{8s9(%a+2iMYrrPP8?&ofLbdp;g<s2N)L(G(xt5S#3kri2sv$(gc2Dl&H}z9b%9F|U@g?KPWid9^f~`5-b1@v<2s4;8mZ)bnc`_0kLV7PaZF?GZ|VI%CC>$Dn@PL)%HbsTa0gv;&vKi#{V|89xR^Uchm_xu4jDgPTPJ;9bTB#j_c1)eNDdMgXpiYSqGG%fr*ACLD(B&;P6qN8_65gT4;T0n@mwVRFUe&xA?)G|xqMV35(|9Lu>Apa)L4lsUlH!*gEv~zErxA-4kP4^!RA^u-G(Z4FP%S`zOjHRN$M~g7F`D}1axMPQ<vq@28SX>Br<|N&#F2@6}3OK{g=W^`hH@CLI$K<s4a+o1G7Vj%WXdm>J3ZmI|)Y%(PHWoc##@n49-rd#OcKpoe~I|kn=oQPzl~HiaYu|*{TiT#sq7-vz1u9CJb;~FHzR_v;=R`f&}ogyrW3Ns5L|xBb83N2$Xa!9Y%!_{pqpe0=*70BLdcxpaU9dLCBes2|4O7BpAl%WQ3&uHjaBa3yk1;G{^y-wS?;S6k4GtrhBUUmb`-4OPQhb!1OIJV%kjZ;IXatspk(@Mlrb|LFI4o;;~!&p_$zRa2zg!=jXt&#i<&9AyBTpH;S4pF+Mu8Hj(x{H~f}#Z|bhCrsW&R#VS_<fcGvl!xu2mKh@`IwiaXPD4<Xs3+EGA@C}_&{(upd)WJl0YnS83n~vkjhb4W>`ON7{ZOzZCg)J$^?LK!kv;4QBw#*Wr0M%HfS;N%?*289iZ30ul8=H?Gv!iK4hTs8JJVa;UTX3F54wvm(=^Muu;El<=!ziAt#Dv3Fu*-f>E?L{i%k;O)6wqz^5ZUX<UnC-0<xt5Yev=&UZwt+kIV>az2fAafV4@3(3ws&6Y56w}?A{?4zZbaiC&<}P-4GAgXrq@)xJ38Kmz%)vut#KB;K@$Ph!sK{&`TbYN_VsBKNdTg@0Q5MGqGmWeG-C<*8%$CpSI=oG-*OQ5W>_5T>I_uhlG=aYrK~%E(b_MboMX)B=2&akVfC7GapMGFraarl+F-&a*0=|IY`9R;C#yOqw8o^7R{t3WR~Cox*$J^>N^}@0T6z6=r!<RP*|F>4DrSO5Am}m_v*v{zgCS9(&cX<S9aO;lGU_OTX<V46rIKJx1*}#X{nWn&P8w?5NTNoQLj)3sh_<?!LL%>CWK|J1$dX8kzV`1W-uSMCtDRSW6$wcF2RMVOfW%|+#|ipvToxW4REsz)}^3K&_JmF#8Hh7wcCXw=!rC|z9YRSqA4QWlt4*AK@rB+zTuIID!S@N=w#Lv0Hbv#Dq0@Mn%sQ2BN0WlLAqwa-2E1|FQ}%9etTH9W4TrEA>QRACdW5bH>BRUuF|HQi;R*r{Yf8~9RU*$F#0LiHIh7vNIFO;Wgh`5%N}58Moka+K44I$>m^qhS8X-lQvF3P2)=BUpsJ*u%8liefXwLfRrY3=)lW_kK8DloGBOcO#PVHigGxf}mf&@({-Ih(MHlLOeY+rp7xf}uD$vEp@Oaoa_5^6u$^lC|jV;23k(q3>WP1k&Ur>WdejmN>3EM;_MlG%d9mGwgrB24JEG}UR#9`EewU%)|M88_WyK!+G!W<8^Ks5Jb{3eWs65%{3I>!;`Pq&cRObQc%SYQ+8878uFW$dMbf|K^5HP(jovj(l3zK9!C!v*x9$syLY#9)Nf>wn|Y5C#JI-Q5v+Vr>=8WDl;K)rU+&3FCJPKxaaey^Sg%@Y<<LJ-^D9h2ZbDx&1g0t-tx68ZZ`1wegi>OiAt-7#t#NdK~H+`)Dx9k~$*-37YSFXXN}JBbD*^_*#^~L3fXUO*i1$?11%|8=Ay&&ydy4Yc~Jo3I33TYc(THbv1~UDYXh*F4GFdJQtT$$=qixcP+Ug393cmth?uu`C&uLt6f9KVbR<*^Z`b)@*!dD=-1kh8v}(vs+O2FlUg+n9GethHNFdo3Y0D1;FwBGrif4fq;#BuWLY+;9b#28heR5FWA}!Q?XmNvhgB-C<NyfTYUnwWK_h)`l}8-$<t)gd%-Hg&^s%~nLbB$6Qwbg-EXgfp$04YUFf3H9x0wxbKz^Fb7j!E$!Iv#8Pj5H3(yKyA$4@7uB<>yG{Cr{UMO>Y&<AR1vZTvgz$K!#X*^Dhnu)zfx3tne#0P7oq+*43*VuaA(yd-8bg>mtu-yHaUoH`g&U2|az;?|w4@e&NV1I>TOS$Ih}sh@L<W25alZ;8KnTkWp6f5aad$Z%DIm3u!A2yGC~W~F_0ZNJYeMGuvJS3kT$T}2L3^tKYU^?PNI0p>T6KRc(@h$(`iJ}rKxAE3=^SFvRWt}g6uH%&1GF>Y=i1iNWluh5a7J30^icwIgM$*l5kvB@W*2_MFFGG*(V(CF7js+SCZXUFlW&_M$C(XRh+a|cePQgDHbOyLEx9zKr^BkwyUA)yLK2wLv?N$E?nG@0=h^DJNWQJFw$KQv94)H}qz(i7Y}0ADs;G{`-t!NM;D<l@i59;jxL&K&_V;C%!;3JTnYZ6+n#%9(VGTaCdNTM7o;>SPyPZa`j8UMz&{tRj_T6I!4SSN0w*e`A}!a75p=8smV4%v3<Zi9PbSHK|wc)v;i~Sy$~Q)&ZiQe%f*nr8|eZ35EfLr$}P(4<UXWYXp7l=EyJSH;8lsrrXQba!RV~Q)l%m7D5kK(sdCnm9K5l1b|e=BBnxr-!CGC+MMa@8O!7>iHUJi>GrqqX^>9EGFK0O3C<vBdC1@V=+HV!+#`w8_w{Bvch0W=Nx0$o9%<?^Q=M>zpg-Myj}5+992cB%VHXI1Cb5Y+csgZb5-OvrG#EJ@GYC7Fx%|5>;qi%ZZ}(=nM$s)?tNFy9OFU<dKgaKlCwXJveWWApw#JxlC{b`Ha-aZ34!;KINDYhsFl<U)Q$z6|FzlaK=4cTO4a$@Q0U1*FKX4PdfxU;0WcgH}Pbe^v{-=oex`OFqjZ7`&FClQuy@b8q(He1Rl{8t!ZBCGM6L|aHm#c=P2|=wtn}v@YholG%LJlu-t12H;sQp8JE61?hxAM^_=`{&a^vx1(B`Z;`v|g`H8`sC*-~+EP7>LDS)<o<t!wfCKQm9|XyQmt)H4V`j$G0l&crXg$YO{zp5Ws>b4DE2*uBO=dcb5n1m@`8r>_$5)3?Fg=+eLY*#~v93SG$jb#{~W0X|xEvQ4AGPREr~WPj2HNItVe!<?$K$IPuR5+1ZVp=>Pp`+XNNEp}&UVM-68cL-c?4ME1QlS`lAe=qe4Jsa%3@U)R_<Fnuz>!(~hQ8n;=Xe~~Ww>NuRY<LKM1{i2y6h0@OVvAdR6bauT=n2aF}k9^N0vDb-JQHYp4OVEz%$g|u8U8fRkx#U7G^pplJI3|zGKKO}ev6{d4Z#-%FFg#^Upi#N10@f<vrzo2Wi^JBFPjn6DT(Og(FmD_`5LyZzCG<zvgoa(lE;`^)*_)?R*EbW?6$+f0pxFAbisL0(A%&5eOH(DUA~%jN%<#7+5w?f7VoW###yQ+NUBy4(({CJh3_wb$Y9v_yshV~Bs3+b>)RFEmq$(lN(XHLAs}lZjn%?oe$%0qHRb~{UcKUqeV2HM?^+Tfiz0dfVase!6OjR~Xq`VsH?rG$X%8(qBy+f$Ixlc#StydRy3}xGpSBVz|jPi!(Av0{$A<iB(P#(L_Yj30_Vh-O1ZG6+Rb)(BzgC#iJG9vSu86FqfIGsqxN??2wFC0>vWS+;1u1l2f@A<kBZ`lrsufc8zH6LBT1#nxl4|Wf^2`sX1C>()SS(VdTNzy`{C)bv8IgF(1CKX%yQN<~CPYNWsm4XC+@-FkQ5~9zcq-6&dbxkbsR$P{+de{0ytbTG5!w^kF<N&ssvTgdSxcr9BPN5}()-(9}&t~vQTqTz4iVPBy7q(w*QsuQBUmZkT=&LYq^q44Y+!=JA)B>Nk4TNCx9)h*dhnGH}BxlRmi4>jsv6M~I9|g!i!hk&353FPwGF4i{tmg|>$aI-YH~rp@$QC2GvRl__hN}Fn0~|7*X@%H>i??Cvk<U;{b$_xuynom>?mpMA0T77V!kF*+OLOZgR=1t}!I0ntFhP}la08OwS&{o>q{YB=b-I^IH<QMXW7Ji0eDY*-u!_%dN&|fNDXge@iy;}&J-0s?SXy>+_IUnD=FR&6BV4Kw>PVM97!dfR=u?su&y@R7ia=3vg+Wz;6~_5lMw!ZX(>i(Y@b?XD#gt98{6EIbWakISadLPNoht6xJKF0V0inH`AwrIaKPLO~B`C|@doE-L2-@#yi?KxzbFEdPPmouY#1zQ9l-=Wv$$j!Z_^fWPFZ3#siA5P6T>%^jc>FA?=L>0}+`=0&n(y>05#pf`8o|~^y<NaXQSP3GVMO@s8ErO7y~0$A42buq6~B`QDLQPvN+%IbIDYu29rj?yRmrIjZ~NV^EGQqi$vRyvvbUJsB!Qf3NF_7kssVt@b9uGNYPln`s03w1JW-#-9je3%s^)YJ{11@Awj*~Wtj7yGt?}z6p(J)VkV9dRk_ZRZz<-8!VJcD`Cp<<E-v^*F0YFrSjtW?3bsq7*ev?xmQ3<*|t=>#v{$w+;yTOXF+k0Mth}CZ^Vd8~YeU-1RZY>b#Opcshqu}OIsg&8VAPvfq(YTL#8=zpY_!r->j(?hVU`8SjW=h;~Kjlc%R+&bG5T-WG@R>A_^m52Ev?htR%bd=xm!lzAy-3q|tD*cFj7OVop#+-Qh*o(!;n&cv5c<3du$3Fou+|j0Wv1lzHJ|j!uUhf^cf&VG`pWNVB(bs!+WGv25G!`&$MQpRq<r>yO28_Fl5_bduA0yUT7jsfc3D>pLbZ4$1r9<qULxI9so0=xQUOWOO5VU>!m!2w4|N|sUrLg7W`6{0-2A41PBebN#a`+;3WE|NHc;$E4TnNR*O6uc*PAAsHJopi4~ISsS8G5A2iU5_yCUn$zU<FyST9{7XY|>SJ$LE~8piM?6qDk_5dkWg`mEEE7^%|G5bCf&AG-7CvXqb&OwZdAZHytPkafwwC%0mKtExd@Dg3|GnV=i`3YXu+F$u$<cGilz1dDt)$xse1%=DD3F9X~OO^fxAi`li*Yc!Tz;{bvph=uD_?m#gSsG=Ci-|KFz0&iNBr!YB4#(8$MzMuhJ%daVGkgs@Ey_XEY8dN9z1RRtklJX)u^8<-5EX>1NCqC$;23HH4k62ugFA_vC@2>B}X!Kjm2lxXmkhra~OETymmIw#Eb@#NGR@-=`S5jg~&h6GVJA@_3>uLV%IaW3G-fF-Ku2RRU-I70Hl&(MFx*Go%l7vUp55a(Iy>aJF3UQpfDlstkDqfHZTpVltJq|7Q4y5535vVLS|2W~X{S0HrdYi^Y`NL5!<VyPfDoGWRFL>4LkLQV&to<}Qr<n6&4C33TC>5WOtw6G5z@v*S89W~7vq_ZM2Y-$&;=T<Sl-N>^Po#0MF8>Z4ogO;051mZ*{w(M*6s}<gE^=1}4RQfQtjBsFgmyAXNQYz{ehO`S@`s`riWG-Cv(1YYvL=8RXOv-UDq|hcC;yR<T(IjUK!(G7Ec~ua(C&JP;O@!I09|gIp5{QD#6zV~R0vV}9O4fP9=5hbP3%O6`epY^pQCuC))tS<u-Wc1l{QTPdkHea`EXNc2IoC!AYEaH;@{vG${lkuVv6ZMJxv%bOFSex)c**zwFKVr_*h_1sClcUdm5D}K|E1)#nos2D1AWRP`y!=Uo0d9W*ip_sdTljqnc>8iAgzX;<l70iX|6XPf;p0&-QAcu<`P(f{YoMPbjJnTSLOZkD0cn^9<#kibE@D$(-LGtab1>CVQ+9dpSLby;cfv@0JfP0#Ao#<`O(8EVJe9sEa82Gd&C)g2IIO`_PPZL@B+*x^_E)@m&#*YF$Q7=zK3>if}Ge@lET+F_B2)`BxiKbQ~a2^3;nM)5>K?xtuBrP~TLMi14y_Z4spG)~3XIzEZ;200+$T1|R64VW}IVQepAosxpj~<CSqU<VQ#zj5dx48sf$9Zl4;=6hJY%-D@0dr?^4xM0#O$6zrC}F!oK1*g{SXodtmo9PA?y)9+6_n$`fAyvhZz;-VvA_CC>=Ob1`{ptapA+xm~P>N#lyjRCPoRk(Jt_49Q|ut+)aTC7JYfY2(kl~Rrw90>L*Qp0lju?Sr6Rv=-}aM!B=XwU~Vi6wTDNoF4GZrBmTnyKEn2^hSv+!Gj`x;??qeIAhDL(MFQk84CO4w`AujGR)Kgv1qEz}&LV%#mno^%heStDextbk_aDX^jUKm`frq2B&Z-G{6F5jDMH9the;1I*Fog@@bH3NR60(X*h1Jo@mfWTWj~)o}=4DQjk(Not@*C)4M@f*FxDSBn%HgYo$R$h1C9Rq^_JpD;B0K$e$|!xtm-bV_MRqGlHWpK@5mzj1z$MvHNVab><vb7w>0gm@zD^go#I;AGuXVm>;)=04?t*W8FCuSy|}RNW)fJu)SUEN?$uwoHx7X5F?)P#2jJHRcA72&Mzv?=2C5(I6%mZ0uFDE-T>l1-A5RiZzjCMp|K!w)XK&QW1{H`m$R>M>^Bo4DRgcsw2VXp<Wq|^2{w>D=#)&O(SW0OXdBhpS7T1W8<x1Pyd|ycrGz)x1so@0g3-wAt7kj|VdbC1lZoOc10hgot&=|tP<|@fuy}J-rbdKw#|?j2UY9jCnxK@w(E?J5lUR_~Ch+HSZ{aUXQUHZ6FCd73L?ZV9!v(@B%OvSJUZP_M7f_j3oI&e-A!-HFSq<nmy8UIP6!yGyUCh7l)DZL9d2e?oq15MLce4e9g*hdZScIU_M-^@qRq;N%euqkk6|IQFf_`=aFH-Zu=&Cni8H`R&@jcOSk5ILQEmtf5hn$*3*v6T39064d^_1HukVXid#mupZM`R}K^2-B<T@BTjNLJF{<NqTOk)q@;xYx$xW}!w|b+xb&=-9?qRa-QJxCu}EaU5ZA?lbsStaixl(-9nZzD!|%y{2G9H^FGZIH2JRd(N!kno&7|Gm9y<K2SM-v!=7F(Ms~p%qu?U8n4ZOOM44U7|8dNql{sy2e?g+9hS;ut9n?z*3?O7NCVfRa2)0iG=_XySyaG$qCnHXuyW-?A&=g)EUjD6nW0_ypl$-aPpv)jqUMGr$mILSQj9hw?=aH@Zd1*!uny8EJ$A;hrN?IHUQP99?-C*x-<ADhCNQ{BRIvJ~ZC^g`pf*oQmla3ai%|th|BO0Rw@Ez6dxoq^Apwfde9;6|S&DY-Jw)ph)AFeIN=jEFhZq}*TxZdK0vTr{<1R$2sP-n(Fze9G%qaW|CloHe?PF)tblR}LS6(1GWWd(HM7(<0JeEbSvgKvMrzVbjDh3k8Pr~j!E%fZDP(qECZJ~+Me2$gN#xpYV6sm<TQzYFSM%ggY)LOqWf@%cWR6B`ZvBhUW1!r2S7IizoC}vRUSRmPzzCb^)!1<JolveTQ-8CgL(&wBDPl|32NV)3Wr!fL0b#$2!Jp@R!xu{wUJEGQL{i!jW%I{^{>=qse;n|~Blyp3$y#z3ubw2r5?f>(P6hIjLVFm0cNXLeFyaVPU_^Q34VmklmKwto)^C9tw8+nM@u+#LXu3dufQ&HJ_y}^O$8ZkFF<y=_gol3E4qXrZR!9(P0iT99HT=+hX>P0o8e3p5<kbuFvy#aDZ870u31yikOZ7G}5*05cEEjN6;W5>P&c!(OA?K(uHzT7oZSq6@8iV0ZK7T8R_o*2h4;xV}S;h8Q6=si5UxTYz)$26ibaz|*Y3@ZWxg*$aSnwnVM4!`*%InLFe5R;k*F`Af4F;?EV=mg(oeD;1g(TTP3X)!1pa@(hvUI*Au*_DQ}X#O!H&^&>)#}H#$6+X|{e;*phE3EZ+GwfzwXT^dcN$W;vJH3AngXf0)RW5{P&n+25OnsRL+RsK^Kp5smtZN2L$hqLw2X5;Ggn%}CpcJa_vq5Mn&>|WE2)@^XQGsFL!lVbdds;3}+uYE5(h%jIZwLuNSQJ2$-^0YS^zE1?NO4=gxPq1|Cs`aDBd<g>Qwya94kn@mg<M9Ao~%drz*6^)T*DU!@Vfh&tI9wX00(08gAQjf5P%kT6NM#%wY8X>D5wGUs2Bg|_ZvZ^^?cIny5nEA=Ebjn{U3e!K*&)B^oVFB=TKn2bp0|C)d*UY@9qaeybHCUYv<SWF>_g_ELMERbtc%?g<DM%F4#@GdotPgA?EY7ObW9CJg##(vurBLuFc9}h6EcnC-2@?Sy;wu#YVx0GLJ;zw@LXV0Y+hH)XaITSO>5Nauv3h+APb%k)lQh!hJMWc=>+f-S}N=vEcR;UNX41GNpA0uA_{it^Y+=CKld-@+FOe(}%>gIt->Xy)~6wFQ5wH4;g;HAQ|WYmJr-KoRNk68gYi~>Yblw$)O6H9O7Edp{o`KBpOtx<ZsjassasL6?n?LDhOJ#@2#jrVS?#mL+|DP1O_FAA6OzhulSS7D5C1J=P}w4{4=p=_;1TL#QzQc5T=-Ad;MB*3D!$FnQZ5>RP>1nCLf%kW|ak;0mDN2U0<aX@q%Ja7f-TW!n=x%iRB-lbVP9CDBuB4j!c)>G1`DcOhN{7$cGL&fpE;ac?1E4iR15z1i{I~D7P!-YI>$X#LaN{fgeN`U0@$!Bcg#gb>Je2n-3+0fNU(`i;9~ud<M~As)oRG3_zf~I0N^$v9NUy%nMdxh~6$=bgh%DEU<ldvIQD}#(-4s=|NJiA)fr!sVFSVM#12m-3e67S^a_ORlv!*qZudz;z9<u7lLHlI8jrmXoy#w6&Mt8#?cmjd#1FgoiG^1430g$A=>f|7$}B4*%?(BNqn1Ud5N8-5QHSsYaLN`$`H8~CzN!uZy;ZSTDf;OpZimm`eRoS%1o0u3^FS_ydO~g>}Qou3JeP9{|xv#F-rhn2UoC@)#pny=y5kw%2t1_r1S{ck^unO%Vi$JCD_9}9#Mc^)Z!TZHIHjbY?J(IH6ry6XG1o)Sc;QJ36-{@GBG{Qf&&w7nT{!x-!*2NU$Kgq#oK|5Lup-lvh-rB(y_)EHocX|`5K1X)0DFn%)4?j8qP~;(MFxBpfQkkq<M#kdIS++CSiyiTPl>VwrLoE1@hAP!qx<j@r;Skl?*gOs2Tfi9Btw+(7++~sx1hdx*)NwRL^){AhR=I3}aO^K+@Lfv~$Xy#>{8wt5J%*SoM2e=6A({lIJ6YWAb`gH7tva&9;|7kv`9Pr!E!Mc8b(F@IY9+aD!w#)RVqw_V-{9?I~N$w=?|3Et56j28{?6-Ua#2d=E_iOoUSrORVcX)3v52wr900&=?n?5{ayIG9^uI<^)-p3LDE+c91b3Du$_KA-brM(GJBz%*+xry_bC?$CO}Jtvby{R!ukqlf^x#QM=0%(o}L-W_0?VC@$qDi*%-x6m5|mRYE(XP(MpX#VKM5nRS{}h(%1K;@U#u7*?ECNi5d_x^KlPeu0?VDjhQ>tm*Qy0bihUg907F_bZ#P;YO6i?jdYIvzE9|#x0eiDaN<+5!;P`O?6Zal#L95Or7EMoImr^1(8Vls7ESL(8E*0?*$x-Uj&*U-8tZr(ub_pEg5-St@1qmYM@w2(%F0k_*u`<o@#20|AP$(FMiMp=zrE_eZvP4=}1=z2?C@CZd>@wyePRc60RdaF6#iyjvGVzS5o)&CA3`(jmL$;y$=2lxu^U+^DiR4e#PHd%8Rt_y6~@0->~z%4{FLF+V4%7RkF4_$Hr0-WZC=qYHKcQQCm8-V}hplW+LsNXFv;~cXggH)Eg^cE6Lj4@>91C3qvQTr4)E6I*(-$iNyZ!&@zMk4A(<Np+n6hCa4ie16qU|^>M<t8KmqA<a)clWFAbfEws5>k{)`cYtSSOq*(6ZOVm+ngbn@iGf=0(l=(S;2|_H%^OL{|*JeE~@79wM+7f&>2SenP^Kh6U9F2IDQ$KpjhAwKiH@7?ggs7u%=)@nE$z^mDhGx`22#i(udW&B$6Gti}C)St`*vhY-K^nN*Uc|yn<<n*A@Tx{lryXowz1BDCtFoZ3#kpECUWowyu&ZQHg~4nQ<0J!lq~pdo$&X}u04%v<eh61$P9cyhDQyg!9Vr7V)z4^?q}85Iyw-#i=!I?*Lj98Lip|rgYvdf+a2cK-8?HQW6dhw0@fbHE(pT^oEBgxpQYLClhjVe-^8G)-6y3(59^dTq|95UbnPZg3HoO50LvK^6fnQB8!6hdfGG#*`Y9oX^h%_2)oOd9tp3}P-gehC$DVMF;#emps1wjNKvJ}gpm5nm@yKB*yQfZny<HU!V%d!)K%{ON706A;7>KZUXyCxc>gW<{<<(m?JhkBkyg}m2RPjG@L&@PTjI;no}UCi&7;P3MGuYym8iXMv8jsS4`+~^>@b1Z|uUdt!gc}d2nu}4w?xzK}cqf5nL)bJ+`w>gCaff{o^44vBT0Ch-V?+U%haW6K*0qFEZxRqfol960Kr{|BIful7sBA6Y|$;Qnd{`Tw3R(BTG8_eOp_hkIQ8`$FwC*)@S?h!y*w?MdOosk1U#6LLeRI8JKNa1azzGnQAVW!A!=tu{J+@iOLYQV+(TBQglE&;t&ey_ko=5~A4hkYvmqc&sH%Nl$8@vT7Sb5~ixPNi~XZ2m9MF~2q7dyyLZ-qiBso98oPjamzM;NZHfuXsMgc#0nmiCKPrTPxMqY0<O6JU4woGtbpX6X}y|27ea2aDa|)OCR~T%Zox(Qf&SCPu9&P->q0^w~P*-<4bX`djlcTOxyR|f!!$f)nd+~!`mQtypzP{R8y*!9M7<VYrvRF>B_h?({+=4d!7FzWq4_2SOmhXnt@S#_NXwZ>-%4S99+XT+y&0a-C48jS;3Lwl&w>gw_CYZI+ZM=o-<qq2CjTHCq*X=8?}IrC-0@DNvJl4X5>@Gchcg3UtL!|HM=I7p`h%Z@PYzdXliM1W+Gb-Q~^4YOKM5J7${ulVaB@8Dl%2vd)zNIXH|yP<UkZm`7K|L-!!2*qz5Z{vQ#JxZ63kYH8<YeR6;nawOkk3rx^fs20k-^D1bkPevqtwp*8-ntL+O+nIzVSC9NWImBgL&3`}Umen8IdvOE{xlX`@rc991k#)(aVRmc}iAzpGAM#Zv7CS2Jd7rT^7g&&g2Sdegx-Njj>;8$GB+_dmfX0!H>oxYNgPJtvf6x1f&W<bz@70Y6Sovk15S@<Pems8J)oVgQJ5uR93Gnze5-aZ4ff(4w^V9ko#<cD}Sh-S$DwwH*1oC9_eabmL#dFWiE(m>}AT|46ffqWIW{hR11;J0;2zg7B`Grq1$z{lC*98`}|8$Ku2TIXA;6z9(dmWhJ16}Zb-lO|42cAh_L8Qp$@7l_<Uy&R?LDDa0nSC9Z@nQ0XW{3z88UT<!CT$u-E<1(aroBuAWQ{DX<HDKvJo)S~JxzGl^yB~dixuxr(LuhE>xjto}GD>*YJ@v=-9QqVJ(yp*|y;XQ8TgyOgR=guYTi)TVhb~d;TRPhNfQd?IeOMdJKsV|}FL>4nf2Gi_-4XrG1=qy*hz2HG2aq`|EsHAX?cV^n%3)+lHZshZxn#mv4}*$Bs&k-t5D4>{oci&FpY@(`YGkSHVv~EB)tUqLW3J6ul=hGI*$v^uSt!qIFruHf;C=_dVGHx;xL@NtUz7kf!dTTO`f3l(o<2diW9En}y~2|1(LzWmBJ(gG&^U+p??Y5YePH-J-7l*X{vyxnfW^q&wN9TXs$e^{S>Ih04m`f|*InsOnqP`Jy+h+g>!_>%BkVUl(=rq$r*a6%kp^I%=3GOX$1k?FVjih)@?<{hN~S3K4iq`U7~-@^0M?h6Nzv}Mio?Yvnj{-oXND(xK3D+O?{P2F;16n8cOE_wzo2@dGA7FVSZed$dsA$=^KOr2zGgs%^e9DW{{8LU+BB*QqVKr!XwANYM`o0E#@4<;C~q?Cufgv${${;w08ti@HHO8{#2S1x?G3=bwvjs0_)CN}u}L76&@r@aJtd=IJQg<q?e{M>Np{vR35B!O_w5#Bie+usqMpUs^hJGeI>S$JO#!zoD~7yK&9_xCh$Q*Qtvf6$F=C81$+R3dvESqHF${Bnc}B%O85zPfHdYnC<s4FC-L{H+MhMfug@)XJ;hpG_60v%BR`<ajNepCtl(eM&NA+SQoIJK5xuI~i2qcoAxE|B8qY>ax!a0b2egB_6d`aZlVFU9tDI9OX3dXX2+58*&D3RU2F+PxD9#8f}Nzc>z-by*c+gPOU4Ki+dw)MrQNfLz&IA)`0r`K_Gv=pD}Lw1Hwe@0!YMLPLIL|pmX=26a9sRV%8mN*@2lj!g)&&Jbvd$QK=wyq6lzF$T`yo)O)hJ6X@h}Y7s48=W4ZkK>_2rEAP$NkC-1e&tP-6#$x*b^Bs{_8dl%94o~Ynj#mPo}Gn8h2fVy7nycwU`(`jJ(28fYJvDE>-3fUh-w^yOH-VC9<073H0fU7<5-hL{!~W4fHr|0Qa$2)wmX;jKF-XtG<2U;hTokZCq(8oZL%sy}Km;YQpDfVi%)z@T^m&)XQqh*S4-(l6p<V{MU6-=r7o{KJ=A5L!s|YpqGFKFNi6UkgGyW$O)xU69X&)E<g>*lDjoyO{_ruqb0!~&|ZcT0;E8ZCTKse6dP|sD;`G|=#=EjH1Gi?=G@VH+bZ+D#(S*$z;g`mLT1gnjzS7mgTAD41#Cx_d;ED2tNxgvC31WAywb|_HVrfpH`X+YV?)^WQWD}4;BgqveCnNfj2N?RmhH`jOhN#pNvL<F8%SG>Dmd6=EP}wb1JR<g#Zdv|9$fZJ4Gv|=b}wG%t|(_ZplojuY$US*--gc{a7JYJM*l_E@?KcPEq>W6d=7j5?5@<yAH@!S68-T2#uY_3)E^4^3qxOBFnRff0N4DhifBSa+O}4xEI&uwAL7OxQrl~`<dFkah)zKpS2$gsDNUw_8-ri2<30{{3?kilTT2%17X6L~5D4!9Duq2bUz+R1pU{$6iGJK^kW>n3xWNFUmoWI(r<T7NQMbMex<;ZT4w5ikXek;GvzlPMvTE9^ur%OExW1s!68CtQx=;#itO9QN%72i_)G3%Vc09qk4&Kdirl<}-x5HUg)h8@IB6rX1u{19Vf?s|m!gs+6lO$`=NC4D5UaZD93@8?=qGd<_#^G@=>$@tImrJR_gA0k3IirF)+*oRKjg3j<ftQRa4i3{T?egdBNCH9Kvy1qCW&xJo)O4(d2$yFI0zmOs0piepFu8Eu0dgsmYUhTEI!A6_kRAx$;Ups$OCp<|?qb{AlLz94U)thy+iL4Guw5m&V;}3~%-VV6K1+>%_jj(Icgy`Roag*%4d7WaLNlR78PH|oUR;FhWCU(50)Wt0+tCA>{#?Kh4nMd|pV#5mc7is5xOAA!u+up}=nyFC4mmX*RV>$<0OYqz2tC74g77SXrQ`3L)*Q#nh&{#L$4PcbhLEP`fm!~y1f#s;1IH6A3HdS|woEL+?`R?}Zbl9iEz8f`RhgENC1u@`i<@v-T*Ak|y^BwrSA&>1l=o9)I<J0fDGI%)Pw_CJ8keuCpu`L<+G}R^$K1MzAsl&^td^yjuXWX?edaBAOsU=CxJ2bJil&p1m&w-neHOg5=>DpJ0{0eziZedo;vAc0<RBgurTE)OSsX#`=m>{SWU8Y+X%c4PTm$Q(k#0uh;3h*ZPvm@RbzS8q1URpb%o{~(R!AWnPHpu#PmQGsW27)qb?g~B>a$<yClKjUQfUC=_kgr(WREr<o&~B!Q5{+DrWAwlxsJoaCas%Kyf29^62JG=q&(ys*$zEW2teC9#+{Y1#mL~jE6JxEr|agsPttdk$^rC{>m?98fHV}JVmh)OQ+;$E6bl$b%)XCm*b72}=qL`2{*9GTf%EazzO;53JrNX_=`ffkSb(oXD6{N54Ap_Lu!#Ep^^-bem`LX|O>eYyUw-;3gBrXRt)KU^$f*u4L5ClE<G8Okd#+2?Aav-dYh@NXM6{c={;m<H4OzLvkp^)_PFx?`yGy-x$!r8B_h%hDkz4^=2(mHy8aoP;JD=Dn2=O99jsB|gz}6pX<B^4>VwwLy7LYnB4*;|7(Wr^Y46A_c^Q>nFzom0+&g~2lbe$A-=PsnpZi)v9*HHP8bxGi|=m4nn-&ReLtK?CL05JS$AbDFV91sVbKA;1G72MFDPjqG#iLg{v)Srsx>r3B)GAL|p>?G`0i$t*pl5STRP?w~HQGs0yRvd$2R?q1MOy>so`xS12e}C=w)A%=T>cWs{0?!=!{|Lit3t*Z0fGYWuCAZ>5aT1lK>)H9%s~Ae}`cz7{=O`O5fQFD2v`9D#A)LmL9F;<FILt{ZZ%ufS3)6!!_?-RDSi{BQB6du#(r-EpwWEevY(hB#<UA7$V@_6(0*Lm1tIA8{(l;P4Ll?7rtrblZ_w~`)@<+`-fQ9&PNg95w;S!X6Va`c9KZvsqHl1Qn4TyV4dC$q*b5nodl>kbi+S)IYa27Ck&jSWrctCkWx0VEmn$(L-1O1a&LqPZES4f#Z79>vkMq9?%=Lz@&0ORG<KmFL76Nsxsxl02{b^lF#_DXL_i?q#fprAs|xl8KDuUPaC#y12(INVH34Z6`vdNkVoxzeJfkE{qmBN915DO5t*7M+0De%j|k-sdrLOzki0u7z4OaLs&0>ia57?RgRbctr%te;gD@^D4>Uy*Xu7E*;!4Yykt-FJ<{;rL!8u$u#ies>og;sATeVu2v<v@|PMyaikeuW)<BoTVG)b86#e=_VQH{>5V4e5Ow6m#7_~mj&N8;Qk4#f#C3y;rsl7siQh&0fu=E^4{<u_bmoOzfEuznJ}Z1`#^x0_r9O2SMi;H)p0w*sAMgWBntK`orj!GYtJ)77)&gG!ynbnehUi?38$R%Rh-cG29e;gf=sb=KO>BnSkk)-CY!h9c0%-mM!mdt)91R9UdLyMsj3{;!>G=SLj#!p)(H!3Mn-n%KB$#HhrD}C|I!4J>hdrpokra@M<^v2vF(5mN^(Z!LB>nyjrM#1^dvBQKm<!G3gtbV*5O})XBVm#Yq`ez3$>ewM^sk5xIWSPH^-EI}^p6{B=-mCk!ub|m{i41dS6)A^Q`ZErYa?^Gx-zZUzpWp0oQ;B-=x?<c?7$>v7lvqZ+Ys@xN>Wo^08|zg8!mC={VkbJ>j24P;px+sIlVa$I)1(yY75idR1x#W5pp2b@0WE2ygYh_QQ_>C(9Q9dGRfC5m965KVZ5NJK-ad4G#C`BajSFS<iN`$kK_W0Y5fpA=H$-N@r|=5&ppxn(OPw@)6@SS0ulCzgJ}%nb8)B3K;tYzfkFBo1*+d4CuXXQ3aRa$N7Jc{fJ$csaJI>g7Xejlo6Aj@ay8+m$~$hPk@GH0Mld*^6=Row7Nn2s5uKF8r06Q+?Vt#zN`?OL++Q$wmaWKsc-`ZZ(~}w}5N2H?>!(&xPCh_5U?wF1<9B;IKo@pno#$%WAL(waHx@v@X*F=MGC#d%&9xm6qz+>)pwp}Rl~tchaM)gMPboC{L8_s9gwrV|P*oC5@^!SS$e^SyK6~=h%SN2KiF7b$gH*sdk_b^!m}@zxGk+*wRA3ny28Sp7K0PLLL34|XyoHPOi7p3f%2u1eUc8mjh2R8GC^?P<OrJW=1}3t#M%jkrS-q=vB?gwA6e3nWjks)a(miT$jRTH=0xbLp*n%;tS|omtK0q*NRDHM`<E!72x9Ww51t`6706i9`Szee{Z2%e^{~gu@nB$R`R0f?fRV0N!3>#@AjzPCbm3j=9TeDic>khp6W16&&#qzbLDdPZ}D)^Q%6M`9uNKz(V_GHN-<M1D(JZa0dmL$9+jv?@K82}L<oX}Lgt>V_KB=oVnv1mae?#E~5!aV(uU^$(QTF-jy&Ca&0tL%QA*NQA|hgI#EE!9d@v`KI4XQ_#v&YCM>eu&^Uxl`XESY`xO!CqmXwZ5pa3}nFKCow|(!c&LoSdqej!#2;l<Y++RwvTaHU{LR$foojuS?tU6>z=DF`OY34qqy(D?EaS2(yvjj<2TauTh>JjZWW>kx5EODm9L6`T;nLomBLe@`X>7a_&}D{@Pd1?p2e6DIUVp}pcLVK)1VozV0$>7(085hWcOxZ>7&P8IgRPE27<z3;3%Tq!|!gqqDNf8QA{cvzY_<9?Dv!%yy`K^BM7jT7x%*l7)9F!;G5EQhq7w>%dg>}`nw*xnNUdt1e0uLX5m8)0inDWjRe|%oRtUk1Kb|5Wi^&aK15#E5ai*8NZC_3MwxupJx-%qzpV5d?fVy?oN*eI=TYU6u$mV}ODgI;#3gOA9Dkt&tpLBMMO8p#$fyRUBp%Mr{d8;q(7`b`l3qZgzA!iHyt>|j9DTW|5hVkjS&du?VjD9jKv`Y96UY7TT23Il%NQ;W7fxU1k(>EaIuNixz0zhB#Qx&tT2|2A!x?UApQpWY0eFGII~-hKMof)iC&ezhL5>2dTQvns-%Qnomkp>k0(A#WSR5I5X4ap#xQg54EI<g|_sa?uT-`NZhCcvsw}K?7*2dk71Oua6rWh;ENjZ@9dJ&?0tZJccC3b90Og4A-KrZgS#QzH*u3{B*3o=$ZEYPc?qd@G;KYVel<k*FE&@u<@87fmiz&6%SxX?ddL*>+vzar$yn_Xm=cP<ciQ0Dn|NB>YYB#XuIP4#5%gY;)9F1}N?ev?6(Jp@TssdGj7ykcYUCvTo58E~=Csfy6XKxpwe8Rmxsl;Nb$N4L%kpiV`G>gS3fr7}B^S0GgL*AdbwZ#)d4Q(*}hp+f$ZIhr_fi+&(goXVMMptN0OLl^+Ww$`6Vb1jz926*YvKTXly8A?L!M-)5C?Q@JM?Kd0Gh0h^@D@+O`DMGdKuNm2&LYC+=wKEFEb9~Z@i1N^1V1^ak=^`k6>K(Em?L1^MnIIY7d^Mvv-!#3G7pd=M-^h!;`FOxh;f-KxN8!(0kb!DV@BK(58Qft{?ITxuskGVw>1Q|->Dvw&y@9`KbcdCir^I||mIX$aq9>~u{veEcX)B5Z-b-3`(SAjO09>fSH(izc!b@B*(1*r&25m@GwzK!2qQyc4LM%mq@}M(R*G6GEOdAg?1;z<w>BEBNYht@@ofkvdC{Qqs44rIMdN)o<-PaztX!mL``5i#6ei)sxNf*9#R8tW0)b2%<(IamrW-M-B3!*;t-AuHA7ZuPCC>TFn7qzNc@4^V04}suXI&imhYQs*bR`v)3`OW9`4++~z{C$uUx$0mlJ~vs9V9>W4sap4qvM^}>pG;m!hcKRQqE5`M)i+%9gI{#5v$0!Hgwo$z*#KI-v=%o_wEIR~xgWX|L19`B?}`qq`m*rPIuvA&X|trbp)<5`5;9nEh?TjcXKVAG2JLLb0ZcHWJRuWLq5ab&<s4WQz1HA({?gut$~{V{R0MZT_}ZQ67%Zh9qGWBxbm%uu;H%!1FcogsQ!g~&>1$)GW1r1B-FRdvpp(Jdv`>I=9B<ML9cZpK&r%&|&dOiZ=o&~g#aK4VK0iVp)_h2_Dn|3CBzY$OMR<!?#p?RCFE_c#j-@D8in5jVete3WBlx6L*~|BMP+GLN+ItjcdRJ8Dmk9YVe6{B`gpJ=KFq7#2^nFA(+DCL*6uk|lXi&=4m>TL`cl&Rz7g}dOVx-&K$?I4$f~RAJoGwvO*olf{@r9&4Pmf>yuw4O~;NDP%%M1&n3aUKQ>kwx|31FhcN%bCKXmvr-ntH8s1pP|jiNy6SMfQd1;pTF>0a@ztLr@W=o_KND_seQ$$1~S$()s1eGhGvqf$s`Ma<c6Il<S!32M!~=p>ugMw9RTaofIIuf=wOsPzs=x!f>NxHgO}64WVk6Bx9TrFa~YzCKz(%W|d@i)LQbdqCLCUft!L(H4wCE8VyG14k%a$Nw&R*2Oe!*r(?6Ra0{MtZE>wL{FNXe;^pLeK`kyBG1kNO&k5{)Q$wO+n4mBkms^jeM+aHhk4Z-lp1cmVhB)r>7%4{1-n+RB0aHu?I6EjGK?o0=f_<7hDeBx@Z_T@9hq3oa6ONLY?7PFZl59`8S0FOe4G7(A7yi5l+1gT$e9fME&&KjxL`$_M<_t07dR*``X+dQ_n#Jc%Y>4Na8x*>iD$PO;Z#Ff@gb(c+m))de;MIXhL*0$=I1kjY7d){Vax6`<w9W{pW}h4J(${DpFTUs^mDt1Xmy_QC%j_31iSncZd|i~U<qF~p-dIQ3)cmWM{=KHx!+e?aAURtobaW@0T6Ci?E0O_Kn6Mip);lP?J^+zLKi`74wr+SFUZZJQ2N}Z&E)L_~PR%OO+#Smb`;Ci;IlsJ{2i6d<f_eN8_Ki!=kxA|LyH1!N^ol&VI#m2UJ`Q{dLcY`xs0WZ?G!SBrBU&y*J*675X0D}ZnQI#+qW=k>FVaVSdR!`{^pvFi0H(~(@8&A!x^I<pxXUqU!8lfO_HQnPy8UOTPXW+3NnTU+Tw)A`5G-?85anmwOD#+{Xgb;YmZ{oA$K0+0eNP0y242%a$Zq4Ozu4owyUur%*TsO@9ffF<VQhS_3mt-^!hFYUw$@ga<3qWeuwsPzZoEj{2Grng1E{oHy6QGdSbW1H)bB4G&MhN^n@DZTNJt!-B?C-JM)DDh=e`<=k18~(y>!m^<D1lMlb-2KCO{L6pj^nNi^RGpWEp$UkC8;z)@~DK;-D{k)Z{RQL}aFtpzUajo$zEmUt;8uzTLy`qvJbos#lcX3md_y57xLva)fx6xi=tHE?ddM`5L=6pbF4Ly%rYAsH!dC@r{us0!7Q~gp~>AlB*5|AwM}I*7S;sl|kIT#zY(1NGiREi7=+BL1k|dI0auDGUppLQN9r~_vRZ#WH5`(exAOz+Sou&b^zj2GUS&n{0||>kQuZd-M)INPOjNyTo8b4sL7DA8YaYqAK~*&%G_+x|KStS;@x}*r8%89x}3bo190ct{0Km-_C^3hp0Vv|W?SDN<iR(~e&vpK){DnRB+%v`qkX(B-xKD3B(=<l@h0-su1TAi1N4Ww4&}dk24HrJ=j0Ek-ljWV1mBm;px$K>Nz^%Tln&#o8o0AT<0FteTO3fBqgONk+hMr}7bMf;(NvC~Fww7LP_667s^pt2+t8YYM~5WGCBuLZemFuo$-(!QxhZSPA(FcoP6!`pD=aMpSVeh<z2VYL*(AI8K1qp+(vh&>1Wy0~$&~(iW~i95CatR6oE?IGN?pOcs<aW0$DEv}u&3`ChM4FDh&eoAOqB})8eOGkjwHKV_gThilBR<((xc0O%+R^qYMe@V+eqb{fiNsnYk#Z8OK)I-n?TO*`lA9ATf_VYQQJ!(4v&%3sX-8xF|{Sys9&I^3kzxUbuJjo<SK}rxBwr-Kej3nrYnLg4Hx)RC;ikHq8N~MEYk|kvASXp;Z@=}Vu<x2IUo>d$I6P@H?Ilp2B}`pt>n9Dd;~^&+SB-4G;&b}S6pC(w#Q&^M6}Y_?D1|HOnDcgv>;-Zq4JFgj1Y&VB3Z!Iu~L~YM$6mHi)0DOad*t~VmSYoLgn17R;bDrCtoxE#}ss)1OTkCE%D^4f3GmERv-CwR@Id78!YMa$v>{W%0)S2t<qh0mh6FZ@OjLJTof$8lM0x@iO8tm-Ue{eS6u<-v1pH=FArPxCP5;CUR!!b>#rlTUuH1>$UBEEHBMu{zr!g26G1M!>@>hdf`l<bu<I$a4hGIdrU|6Qv(b9b*N{Q^e8Wpu%J*!!@>x+mWEW6&Xj~YE>?w>pcVl8!a0-N>Em%veXg|Ii45~2#Zb9t}I0*^^XzoPO#DbKaS=1P0T;zhAZ+lzz2<3orI~PAH8mf+u%gIaTb6V`$0(t6?ZR}lScynN@^Z^<CVn#_io?b7~5$SRxFD1Gp*}G$3BQ>(D!#b{%%IjqjH+=zU##_i+Y%Wy=?bdCYV=;?;n(piouYi8=Kv9Y7rG%^{bZO9;M2*7{N3X^JJwg&Z=F(cG=YhyAJBy9s(nQE!W|rj3X4K_)wZuRjb-v`bB_k?M-#ULAX)32zN&WCHCJP?Q1Y9j#hSsyEk?Mff`n!>VELEGupd8>hX<s+aE5G@8Go$VnU5f+k#8-};aB1^aXru!+>aj^S01Y!e^`K%%OmB3!cx~dqsjP@dyr?`&Cb^^@c^L*gSg~-km1LKrEVua|oxzN+N!35H48*}b+wEh%%oARyg+m9kp`FC7B>fM1;=1-J(9jHObVM3e|1@7--cRUS$p#D>sgELPknzkSFPt~Ao=IwFTyD-}b|-8I9j(8cnCe-aAKD+!Zj(|dc5^*6ewPA~uWY^os;^)zG}bjp;0}eQ?4BJLT33W8i<@SQox3uJ8~s{eTL-=icvHnzVsyog)F^E=5gcBHcCQ^(Zs&f`dGwr-Mr>)Ijk_{w2&+QmtVPmPYc@QqApemHd<{xt7p3Qm13O-ilqN8Lf){fSdp6x6>-hvocy_B~akVww)n_eGg=$Lz5N&oVc56aJ$0^|)YLM{M!C}1mGl<+}OW8R*NHZoo4mIt2ZEjCSfMWp&!;NHn(9A5IC?6}lqt)5cz3&Xcfmnbi=V<6-`j=lq53E<4a}8k*vLf))scjm`jF|UH%tzl{yG3;!nj#yFpeN<L>{VBtX+&37XndtsGlLLS^L~b;Rh+Iz0?nI7H#4i`XM4C&z5pl-?!4h=xd5S2>Gm0Ah{{ZRWafEkE6th33G8x2ks=!A9(OG(`|mN+aX`gW&KgB~Dv^lA%JRAUXQO>8GzhG*!M6{O1OD)=ge$OQkU36}ch~PkF8>p9r+nTUY>`ai${N>TkBJM4Z&@t`-%c2~w)RkK$o*+dP#CDg8yV&&)bg(7W;}MsbDRPlwQKH;i-K+%IhP!{5UMN0`qyT?6JeYILR~EoL4DBL@nmAV)NbzSE-#NCK#kFkU}<uufPC}IH4ZIn{@OyJL(iVcGr=CQPK}R_eI7^n4-`8XX9A<?;a+sN?5_m?7zsg`N)(F<@f}EoMz8}VmBaV9t}=>|;dSJbk<uF;7{IQTeyxaAs=eaf;TH!Yi@dDNymjI=VMk+D@d(@n6i!CUgn^s}1)=XKM9%~k(C2Qw(u`Y@X$5SbCi3tyG{Q{23G`skfHLaO9O&!$`3G=n0@z4-2+ar7EsBrdT^Di8EsjVVzvXrQHu88-kIP(jQ&3$5`&Zbc?AG@}_U$}g+y0aA>@^}V1#SZ6*nl`Gbi82LrZT>|VT0g$g0y}~96)jRRkZ?*nh6yN3?)tdhxA|4p9!#ySmkF)tPW7jE;QMEnE;D}5K`#5SO_I;8oN1VRmw9zgNQ8c8eA^p7m8!H*KFGFOs=&{oTjnV&Abq=cj<xvt|(+)S>sc4H&yl^cl2i6&rAh!Z+^Z74s`w1!8TxppB-?!6tEY%_nnURc?U%VVPNlnOmK$#m%#sfHH<iIeNdm$QX^AAqdW*kRZ(mzWDLenwqZNB`-&7d0q;-D0*WO~l3^2lBJuVGBoN#s8TStA>HX^KxELR&wngPt0=F8;Slz`GfXgC|LZPf4%<TM<+&%?&M7sg(@^{aGvyk+hRRDD%?%Xgem#k|57?w;MdqX$jB0Lm-RywW&gPQdKoY@GIUe?Gz0*LoDx{(P68q+yuWJ?meW#)2cBizlUaIpcx&b%h=SITVU?-2auf>tEMFsPT_mNs6sxZr4PQ+v`pDnd%<_W!rR{%Fj_v94^6{04`VVSJBY$l0EG2kb*g)dQt|oSMBQK4}oiLJsG_LtluTTP*~a8aKJ%OwQGwp%s-=tu<~nu}vRi8%^)Jj<T)(xCXrzjJN^W;KDsa>wgWf$TeV~4&DjV14Il6-)a&{dX*y)5_3dVJu5+Z>-O&O59(VnCqBe1zHI++euq#_QB@+w;C_cD|K8?c%4e?{sf{G0XW!-YC5t@)mY88MHf1&jkN3s7zE5-JRiW3OdW|>9|7<}7S<Z6e58}^an4AT{T-f7o^rNz7h=WRdy_&5nH1Q$M2+iY?cBnIe9WGG|rx<kBtMRQ%5VBAbt9%s|E}GYo;_jE~y{O{eDa5r)j^Cr2**d;K?ij62UYqLb8v?+n1<M+B?>;?jFTITAr*`UPq$JDC*9|E{Sfo(funY)=6yEJ9OcZk1+h)VVoRW4|bzh+7Tn8@);|*-bmn{1fZ=#27_!`!e*5U9)P-fA=loLh%TuMkQhXl9!fT9=&k`|*1)Ny}O6yVc)PnY<ku)b2b&6D@#05~fyrjJfAM1{kE{XdEV^ieMUr-H)V6Yc>|LXMY?(tl*x44=x9&Q==XHLC)*c`B}YSf!2+p`~bdhTsqtqS+x`F5tT_n_jR@IOdZEYi<i~+xx))Xvk0(Rd2Hd?f+(Z7xcy~Xf)zw>eq{2@*fAy`fQdK2<lzP3N&sagDf0NfSeKrysga5VC|5ALP&c+na&^xBDUHKR4KBC2==5g*~m>G&%(#366rv&I)sILrNu{Of`=#ip5A#g5((hP|G-a9Y>J2SiQORlgVXUz|4sF;_36yXZaJ;JeRzW#faIAuZ~+4US*Ftb83IX%lL2+iNgUU9ztIGE1Ge)Kt5h4pjL$0!@D-dcAfYMH#9vk5qV}nRTbo>(*b^_M`3Hwda^(l*+FH(BdUf>75u!8lrs+i}4v0k4S?^H(FX&u&%j_46w##i-uV91vJGX{I_ZMyJA5B5u+eCRl8cP#J0G*u{We`!w7a6)T%QZ#j8nC@ZhsGFp={_>|540{EDsRc=sFV;AQjw$<T1s+F58z>fDC|+mefMNT*F==K+^fd52$?!i`KV}7Pt1e1{$EUba#6#O9hfs|?`W(}cWZ@#B>M_ag0ciX{)fJm0Ir&0!o6`?NV*ci>sS<V$qNnaWulDI-b(Fq$=1)py_urDW@LkY_T{Zue-jCI_bRElMv2dR1pf;$K{AqJI_4K^JQ49NxgI<|jJ`vR(~}9?2~+Y7Q(qct7$kU3I(W}cb6cVW#i1UgC7!AS2M~qxZcPebCt<26-;Drvx|3V$yXf>&k%up^uU1sY-1u!Dn;wSxIJr=+*bit%qG8bi5IT`>aY>%5m=HzO!ONkUKu7Fh2YDb~spQZ!A_MVBgs*&m6re0k@=-QufJCZ+?REgyTRD00aJ}56B<$v>mQDaWHYFciicXol<yzzo$J+O4NE3y0NUEmO!qhTaaY+b3y+LaA!CMB&qtt2y30RMW;Z1lfs#)LqR%|r4O^i)x;5qHn?V&!K?zc5IC1xv0wznIJ4Jkw?s}-I=?;$uLWYaM8+5I^><pQehsUik&3LZ86_>`-=0mW#afE;wuNQuC^<L)Xt*Z6Ha9}xyCV}VIGx>K7dM+uY8&*>dgZx-eN<I}+?><)}F=G}{sN3%L#@O=8PCI7ij%fR(=k2LpE<gIEPTiJIPYKv$BqMF9|Yd4XS?e(KM>m#$ffMMirgp*I2y2;B6#Sqvd!M!gbx)7-G{|rDc={{|ma8REK!aHQ){X6|h|LQ#SAne7G4{FXi7rU5XT|Le;0#@gAL!5`yRYZ!f9{jR<iQIoGyj=KAN!?2x#wJJEFA*KT9@{`z$YdU(+de#`yaKZl8@<!XEFz_IUk1^_fbsE|0I`=<S}OS=KNH?ZSQ1wAMi8BZodm(kiOFm<_e3xFfeQfc*w-at-B5-4h8i9bjh+~|O8nk&#o=sX<aHJ3NF-h-d?m~d<3Hgeq~a?LDNX^nY5c_mnnaRR9;jB6eKX?fq3D256_JU*r;p}qNKS|)6@HAqKnELsh%?Cp?wWk=ur%HEY7!adI^Ha064P-nM?+zS9k>5cU>V|gBXGc07qKg$BTW6WtFI6sut+4Xo^3=mT-78)(KcT4fAthImJ61KHwh_v`wN&Ys*%TO{dWC@43GvS_D)R^oSb(tK>ro$QMZT7yT@E<RDepuzV_lIbJq~^9JtwR{I`!W-9(}QU|B;P8D68XEGOpx-?Znk&B<lS_sZ<$PjDjebg+jyF1chweYpZWHfBfI#0%A`H3cw6G~jG=v2-#t^~m30XKLvZYCCpv{8<y-%HY6{H+5c~k5%3v_Rtma%Td*{_RDz-oI^3-N6Rgs+mnO7kLJFf%0#5QB&CQn2QofO#!C1hv^JwwIxTudEEGLMDo%*?Am4+hQQ?|imb|!aI-G4FV{)Fc7X;e73uV4`3fg`lqf!tY#ST4^9GOu-$%D}|=3AU!IPtHNxv>YA`169P4JaXlW)FJrj_f`mzaY}r_XGF*ik-Y<2}%NUv`{EWtTUgg-y+6Fz-<1jNzw%G&Z7|e)-4Y0S9~Hf81JV9)UV(I;VCUpGyNFHa2Fi8aLuulEKYF4wrya;)418@n@^YaE}V=!iz4v5#?uoJYgy4Pv9?J%g5G8{Y}S~cNabJ;x~2#Fc5QfolGE-`B%e4NO_tPhkC36Dm3*RVC9Vqkz{>`eOz;I~DF$mqP3QtIQB8+R!O7XAfQiI2!{5p797*~A?Vst2aGG%3!2U#|TdPJaU_S~GYECUzkI<!m)_zB1z`np|;4D+zOE<BW8zYVmUE|1}c;!7)1~3fa35-?;c~|`iDoxDvR^560>Pj{42#?_Gjw$Y1=c^+Mwv4FNJnH%YpS~t3M7qMH0OOr2Mj;Yfdq;p<RN`69yxUc{(zeu5Zo9fjIK$38JS7ENFbeKEx)z|xYq$-HW6zuznNp;ZZ1wFq)ZTr-0L!E+67svN$R2rD2~W<@XVI8U{|B1BL*#CL-!K$k)VsN#-jwV?v3=G!KDcKH91nOTUeg1r1tx-T1-;77)BU4X0TIp_uE>Nw7E=8PUL*q^nriP!0sU**1P5<{1HXgP0J`pn0S-tHO|jf0^al(wE2Nf!ZzQTv<|3-flS=a2ecxozQVvPaXQ*;(y8@Bj^ifCll(1EL+NB>*vkbiE<y|u{fiM6((;I9!5(~G_5nko)*uup`H-bbwI`_GolO&8`0#B8DNyva9cEJ@+?xK&lxvn|@4$MFw=^trYpbZjT8_T=oNr}Qsu|Bvq%yZVJYUKz!>6|1T>XDm8M)n-$w;s<;$zYm!2&VFSZ)&X+g#?R*JF9{z3mH{phmNW3C(I+9oWjm2&AOOe;BXLg)h%9qXps9AM7TYHk|jiqU=OE`b-de!M0VfAh{e5y?5<S`lGv|cnjD3ME=$23T_U`j-~?H<R;`8`a?{inn7<#n{ho?bEu?Ry`FQ8y5wI#Fh?s%^$11hZ90^^NBX9)nAm$Bpz1t+m>W~`J7mQHNYr<YecS#h$4PwNa#b^4SRv5~Tx6&Z)bUg5?`%q8e5)NRh5_oM~t3aan?33hXR)4__xfc<6<aClOqG`ILuL~XG9hR_o-;)tdPnQR{gl<7S<>e|0)YZjlqJNhqTUsg&#qovpiWg)dZhm0L=rqBFNM-{i_~xW*r5p9w@5cSiFzT5>>e@%S3{@Kt`uuY;XNH(7{c^1%#)Y;y9dgLds??P8yXzDI*^{pu;%T<%pBzgmA5&UFO3$mZ)&y84BFUiB(q7y8hM=>-$=vtJ7xSb_bpUn_xfy`MKg{Y=Ql%j<qoErBIaNk#=lQx(drVHLADM|OIo0{wQPhY#bQt6G>B2Hf?BXd|JCH1oBC*QauEqZ!KDl6k{ta%p$j7T<SK7tl@W`VKh3O%uy0KzSntd3H(;|*OUg0XiAvacG$)2Bplb#62)4Gnn%6VO8uG67_W<ANG)A)+~=9N7HdIyg_MN+z&8j^7Yk97ADg17ZDASL>Zw*bRjAEK)9yD4H-WZs=DXW0gQ3Jy6&n`~H1Q{S^TRUoPP@vrH!-&A4%MSRvT$IM*z63m|L3Q`6;LM+3vIA<PvN*Bq^C>ynTn@M|QEST%RI*RQ~jRwBtl#d1wr}+^CKNc7E`X;xrB8yF-hLT*OlWBQ?*HS&A(?2wC8}(>?!c(pqa_D2Jhq*+=t;mBZ@M-thi8tX>Ih`M!AQ0I46Iq=RKJE^!LWDtXA%`K{+iuAkg>dFqYoU-5Tdoo~8Oj|SnN6>prq%=keS&~W(SwQJ{%)Eu$1sJ|ce;xtrr``}Z_6k)XHp;0((%5~n)h<v@@z{Etw9-n8q|!(UEU<T!US--Z0R*1lK~D}t`G64iEcXds&~=aEfqx8z6?vL=P}zpvKbo<*J%Pn6Sc`O#bDau@SZ#EVXk4~>APTl7hI_@6|-trOa1|yimAy2j!MOi!6@dVO?pf74{wC2=nZ69<ACgpBb^_S?ClhO{pF-6_@J~O3LIQs(yEiIw2a2FS5`Z|mjnz$iAGY&TctJ@zQ4ob7s{mtuuhfNVFTufcIB;`;N?iayCnbAxcHS%bKUQrX}s|5Z2@+C*!W{}8)nN}ev1Xi-Adl9U**`Hsa&;hr~^Um>u!4bq2W(|SX%&xh+j7PRkR5Xd9qt9j5ME6N^{AhsfPsL1217nFQVZhNGQo30d>}4B6`iB$iGjGO-r@V3j;b=Q+8|2LH*L}FJtHQRJYq_P{t7k;-L(1u}ui?$iVL%)jr>`eg<<ps~azaaI#x?+-`z)*2@bk`)H6jT+it}YFZN?P5Vr$ot&S3i-2}~Z_Sh5<kkeRGJ%1(LoNIZie6J=VSgFVFGhkX!vX>5q+XFNfn<gmf$pVCMM_wZV)3bU`eRD`dT}iiBA(xL%suXqCx04xcw%?Ph<0QjYq~?C%J+Lv^{Wr)29VJ5>Bs%7iW-z(K)t5<yQyyf&Q2Xiw9#5m<Fqe$Z|Q*Jzd2+rjs`omnkPOo%n%F&A6uIbsQ)l&G6V<ub_!c5#;SaJ8(eEl0PFlMS~VaNmE!oymY4`$nBux^Edfj5GEN}s)N5YOvqxwoOY2Fl60AT6iAWOGZ=hhd=BfNti$ZGv&6<FU$O4EneiV3&H9Gqmw!8$b(~rrBRGU9s%8@CO25^%l5%@wlmp9Zs+>zvzU%8~^b4G7+K_(d4+4j{!HRGvvfJq);zp5nrC|ktFNhE>4li)Pg^QdNan{NJym~neD+1L=sPup#l_IU3+WK1aA?BkF%qYX4#2TYy0ktT1qYGKf08nh45Lk$6J1(MM9h$*UdIAK$wK;fA4rlY1o3^BML3+7``>;s19ul_Ycc#MGp(AzXJa3)mU@th^Hkotj2VQvWx@aqxUwm7y~$dsm+xScpPEeI$auPn%0VFSsTo*j4<*=#QOyJ&eTU_KG#TE}263@e$uae!MZy3rT`{1(r=L0c|Z5@N`xF!(BRlPW^s_7L_R$`JV;LRmha_Y5yaowN^^LG=G^Fne3bBPi{zW*nPcyN!A=BBEthPUum1Tx-f8`tNZMcAxJ~4`18rpVfQ6A~q@3Xi2!@^1>WhtG-87!?EE0J-NASSvsjP&mo~ip#ii(2C`c2Qw;e?u1oVD$jmwy2{nOt$>7jp#Jg_5VwEVw+&6=pOMc*3@pRe#=tnLJrk8WgW-QI2MlbrGhfSGzDL=G{SD(05Fk7;Xi>HB742AzA+kzubKOz*?v$P~a?b#b8J)uXzyw-;S13@4S)ho3uq1@X#RTq7T{Na0ujL1&hd*X`*geLQ&QR7+O<&GJ36d^H*`^A*X2_tQOL-SAC$Pch-2Y~%x-*xh(tC@`^W*?-(wsy~w0zou%o0c4o#tb`Y<0l#R*ErXS%v`uSXD8?$nG)^e4)z!g+U*LvKY=0xQv!zSsj`=hi}SAp(P+mMD2|%T@EZ_5<^&9TW;A62?LmWw-?Wd1;)uShJW?_63r2SC1q<8R-Zu_Q{MT-9C7WoW`=G_<^h!G#t7Ak~s2=17ND5T08R?O#NYO0AjO>_h286o?Gf35izY=M9Ba*f-O!DXYcL_c{6Ema+_8J&grh*QrM}zuA>^RMQq3GkRiWe3!+MVvvZ!L#%r=Rt<QUFO-aWOyaZlI=qTVV%A0fQ-WXUd~nss2xuE_hlJ%s+k}z?*naDi-Kj`B4;|6-bb?y<M|JB&qBNt4{<Y7KK=7`^e<cDV#~rrDATb#|hnlmS;RTwpm?9QcgP=J_qP{i3P#fe4N%Vh6?HcMaU5vk#U>P<Uz`ZTl6<+&!Vr$(PW@=`}<6)J*fu!_pF$9X4VoNG|bZ~rwtNejs_HXs{{!~rvlZBy(oP*g+V6cykF`*zBpg-qhjGem<g(zuW&Vfi}qjLTuX#Qn>C_&4Cx7=)@!*LN#>-;)@2NAAoGUe{J%%L5d~H$^_|LXX438_zG6LAXs~iGoG{XewS_h2)Y_b+!17|hDTFvk6?3Wj+axW~8DHJQUp~cf&EFAJiy9u-ZFmXO3>@XOxS^xUXrjB$@LP4cC-%eZ<F${d*c|#a6p2!YGM5u_icvNX8ysYbKusbrxVi+U(2wPY_Yfc>d)*iiFU)UYZ}!FzV{1S&Bx+Hahj+swmZAf#dmRB#O+*L1$4%_#d|SceR<udgwrzV*f!x*8e8oW4x!fst6yl|!Qn01pi+so!p}uY7QjtE6TS?<9O$-;&VU9z_lbPSka%~~8u|2KJS~1eaXIRGX9n^2j?+F0f`@oc{&s*IAg3l!&KT2*(oH4zn2*0^3mvCY9sH4GBoj>_;s@bt&Y>qr`Q(>I#fYIfOS_7e&LHpd++O)6Ni($;Xd~JlL@m3cHp4NG5%JPl(D`;v2<fn=}txC&)_v@_4#il<~_`^-b9Y*O1iO-FE&sizmydk>OjxnG~<@%%xOEVG$*ds`^cTd^W22k8f;~WkX;5h?e{_MfU-{hV0!V@iZKEA6{e5KDAMKKa+08L27>1WbdK&*_89&<nB`#b=V3Y9dZ64AQwy+?Z8HZSL!ia{QTSg7K;fp)F#L*|a2u|EZ%i&q-(WEH9Np$%v%Mt%c|!)a&<yK{ye(1;!j0R*kBR_UOF)!oJ}CVh9^DD1okecjT<O*14qH4BRy@8blDq9fVWv}nJJ?6hq;A1|W?CcmS92P_F;zRe~^f1JMpz)$nab8YI+y$BCTv33frno_c<9`%Yc`r&=ZQ;;Qayi53-%8eR{3Pv)tT(>@?7aSQ7cltT1PHUvI_m13Pnu$7$(t=6{yh$?Yr%HG~(A^c#B{zn#h7#+^Kagnx;R~j+I$w<QvsTl7roK^G{cF1}8RpjA389uMaVR$TzZWV7m1|dRNFVAkFVMPMv7*y0XzNY#_d#$wI~>3vPl}AFepUIb)_DQw=u$cF{j8zezZCbNsN79BQSDG;1B^F)NSoT7VI)Y}NRytigZ56l4zLW|weGpg<yb9e+5QUZNXN98E0sJqERro<Txl?a36H+)N5}JQ4^!55n%p3n8Y7SyDj0tHaaxBOb*cZQOCC($1sm3EZVvn-;^@#S^k!gnQ*_5+NlNc1sKQ9iIDG`>l7z1Z0D|z{1SF#0c29sDq*>$N=`k_LYuqQ91o#eZE~pHR)(yhN?q?0@v`Rt6eXNjN6RQhh*$99)BNZ2%B><C6B^*vea2^Q|7<7a$of|%lNXnbS>GWCljL*GJ`F;eWlkq|WTc-2)k>2-1TPFB^8~Q<a9Msy--UyL~5UDL<2gtLK#RkBCJp-to=gSzOOXj06S;zU0Yk>@d00~#49|D*ov?iBQenYC)M`5jVzUW|KjL?r&5@F>T+c2CHA|vp@2{)#Rp=6BzfxR8z!}?L8*k6I0{KnXk*B*I*v`cgl7U=*1R~dm)mTgA5vP_il-?~t2ltx8Fm&f`_P9mpREVFR1-}fNXYXl5$`tiO1iXWuB1&w8$XDsT1zn|Ke)NLmdGQI)VSYd0mahYn=Q2geRo6`1;7X6q(%_95MRTP&W=C&m8k%>MHrx9NUa&K5iMbxN`f(7I_DYfhoT7+B0-qlXYxEw+BDp^q_DI}!m-AMy<cY@3Tnpzn)!PEScCNK8Z!W<c7=kzT2#c}y7ViLxX{U(t$-P+8QmI~b6S#N>26-JbWmL%O#9#BW15*5-?{bfnl8C=NL+N^zVh9Z#`@i19dFpUZe*wD#vE6#-87<yC45dxoAbuJuu<sc=Bv`r|w=~usE9%@lRUO@qWoqtUnX_T=@VMvr<p!z5-ay0c1Ga2f2gsNUZZGu?`mn1)UKMW{{^9q5ZK3(fB>>!~tFQ7VvI>qM{<Q$Q&Kx*X43o`F?eV}0@WY&<UoO_hM2hOz`4g1@$5=d^bTGZT>F&oM_s7-uzMX<V+7COT5U57;P=Tz;9G(he{UFwxcS|B%6rZYyXagOBXSr`EbM@yEZbN|=LVsf!6R|Sv~C(kmZKu3$wG)yw5P&HSGPLpOe;JX@zlH?DsSLs3dStuMV?yKOa=(I&QOXb`cSKd$GIxhB0xObx)4pA~z_v4~<p-^n3b<S<MwwSCk9>FLJP9kFhA)LYotT#{LeJEPL1XI*36#Sej*!TP$IbA}iPS%HQp;){@IRCam$*(ygALnfH8CM{os@L+?A$7vXmaagEIsUoKYg>84R2J6}%s6_fO@cOYT+z~T6&PZKlX+H{hCu;H-_T>rredngapjpgu5#0^u+^oZg%fPk3m5XF7Z+{_OiLi=q;vC<T8Y`5iksz$2~0|?E43w4h^_$3b*aASl{&!?10g8Led#m_psn*d*A~BKoHwW%YY=-5I@B;5PZ#+X^eC<|X}ak)18X7tGi`)%Lb02*`%Z8$!iG{w_=fX$S~J~hZIPwx6$FpYYUQ8S*QqqPKRB3-GY=1~+i8ua#=?|?XKV`%;skG&;voqpiVUmBSsk1?%dw2#qQPdM2r?!ygK)c!kh46_;vV3A0%L9*mVqU@KOP~AZ!`iq0|N+TF;4kyZU@z%#s<k?VPDVfREVLoiL;-s&)0sre-S@N`1~2TS3S+^?03l4=e2N|$pLkNXxVouIy6}35C_s(bX1s0ADR4{CvMS_y1yF*Gga9TA|jXeay;^BX3mYgtDesBF}VO?Kx)53=d<T^H+25HH%_ORcc->|KE1h)wgcXqz?gDK$AW=#nm%jba*B=QJ=AY+M?~X7A(2=MKs)Ekw8cw-)m0j=0hA{ILyafyZQsu59^Jc_j5<XjJ13M;{;Lk4kN&H)6$>%GdljaVz8V@H5hCru1BQ-+j)RATAw(L)YKjV%Gk0U-oQC>(*ys!*`UqJ_F@qtaIU|h@!=|71+@LMtqhNyjSQY~XmWZLjphAq0$Qi~LP8BLJ?ANu*SsxRt;!s-=nha$c4*A@Dn58SV5La47Y22ohCi#saozWSrvMQ|t2Z5Ws0b^~}zASJ{s0G|bmZL)g+X|Csd>K=x!<_DSKDoLnZ<g_AAcEhF1kgeAfW%XKyPJc*I;_v9FWl9&ZkPJJ;0+FYni2K{9w=7Fv8X|*W;T8?XJ0@&a+X>lI(sD^lZud(t1Jyq9$&g}j#4nHR<h2^?E|?ki!Z#oj>BTipPWrq=<8CH4T7mC<IOR_l#qdtHtUk`lFo%lmK>r(%r^NdLO*|-KxXPA2^;Fzrfz2ma^<j)ag<rG{GLAUN|@;83a$T4KnXD{Bc(&=M*xk^jFh0v+SuwQWlmxKZQF|0Q!yM7^a#$o4!UzJcYS+0SeC0pCM-bVkc!3PwwPe_GF9hL=!w^Q_BmH%j=Ln_@?-z}c~PKA_>D4Dq`D$e2W(BzBF&KQq=C!V?<4(yeG?cGGQbes$3BgCW0SD%07!YoFH_pfj9%YA{0i~@g|bYs*{xd!VQ1(yXFNO40-f6ATr}C<<DUj>KCLC0YOs%PP4tj%?6ZcTM~LMMYr?y4DalR<o8fJ=3y$R49NtTC@@q}A+~gG)3ZzWM(aO-0k{Mg&Q?Jpt8bmcAI`4lSzK?EMS!Pz!J~O9ukCeoxt!ZvdlCEj9ihYRHkOc0NNI_J01TupA1X+kZ(4M)<8r)F1p1h$b+ru6#3e&{NCyGz7W?2{pz_`!jSzG<M**2%+cCUQabvN?zAuJA6sXY%dxRzQNT?DBXa>_wg+k-hz06RMghvCr?)j|ksRaVOo1(<Q1J(A1L&3Zh<(LLAfL~jLZ&;90#hX^#ZV#R)H6hYPKq0*9lK=Ptz8h!&G;PY~#f<NDl?(h$UQ{~YXQxb93-gwluMx~|%?zC~=TKnXHVfu=u(qYzfjML2<T^e)w;Cm_35}Ni+#h*NI2Q6-x=1YDNwFvcqE<ULBB;I7b3*w*KL8By~jUZZi*vaaqy2N5L7v>iz@TpYBPAQu@zJDSzzo_n%WBXt@VW6Ot+t{2j&a=)EmY>ALy|%OY6s<&w93HcbI1PEU{kiP9m>kAKhia;4_gK)mOwqX={*jEG6hM6-JbVn*93xLkV44QR`sO~=Nqw^1B&vw|K;4@m)lU&N+1CZ*Y{Fpcco*V4C0)g^8pWUkW!Fy;TGdYpy?si=z&?~Nk&EITge~(K)$esQ@|uXoLHJss#B>$>KhW^dRdek55)UaX?70KXy-9O^7xIG<EY@zMab!irIS>0Z4OLU<c}l^~rZ1F1y9v9?1Q4rh5}CAO?IK7S#V|>&(TX(MCE^%X8pujaFx!#AM=Jftinn3(G;=@PKD;m+Ba;p&2_4mWB-lDFf2L8Ys%-=Zll!VvH4REt3BCjhSd|fuujKG25Cv6+!j~+o+M5D-w~T1Dh!|#;#vKr`Vw99an;`O(E~|<n1O{Dax#i=Hp#C(Pi*J}JANH4p;z;nQ^_?u>0Gitf868kfK?*sGuo9Ky*F@<bV0N{4MMNZW>^pQbGqVPm0fzyC0VD$quxKbEf~|rF5ql6Bk1w*KQVdi*Q1pDlOz^|*CT+-~4Kg7N65TkAArv%VwOZYKhkA`}k*PjYh+X(tnz#gyMl!7UAOpby1JHoqMFuzv?qq5PuP^!!Wm1bs-AqFGs9u95#{8@#9A5M?%1?x8fdB{;7r_J`>?Q$jjO=(6pAHJIlFBU241M9^7#_BDkw-cag-T#Na0CtNT4=EMM<^4HF#K<624kTw-ppzCGewA!WA`3XYh^rPL>QC#B`hcBRVq)kmn~4|G-6pWr;hYMHpKEl7Pp|dXiEqQ-uVCrG(a`!dUogoAF_7oo>P|SIy2|`^|`b{N9~92Go6k+n4mH40SFLT7$O%>9EA3EAj>Wh_PN6N>aEP3O}I!WjJU(2S%I33Gg`0$1%l`YC>V-JZ=Ju{e1<3DY)phJ$Q&}EVHueciPS;^3YSAOylvzmc*3R&$&9Fj3J9=aJg$M@0KH88kqxu~6R7Yqh~Ov;zxOiJumBkIcOpD|98zGCPH+$aftD~TGEht!1mg@yW04ky(dj}0A5zEj^BqrGanPnEY>qiStPvuo0H?JWb2&OQHEfMEM1_#<pf_d$dEg_A>j*td^XybFBz43%77>on4U<g-aSSvPD)bXLw+wI!oRNR=B#5ThZ}BDNJV@ti67i68)Y`>tTx;Tl^tApwK^$_#)E%;+5tWYzQb47!+b?>=#~+QQqcqgT903LJBd?Rasw^so#M<^EHw229o`t)REh}ZLT6-_qYZ4fPc{nH}MzM(zFbSfDC6qXHeu$??sxMn96%+H2OY7IhG)+p6EIl>+hyw|3K@Ix?I}kjqpd(_{JUA1hw*}kXbvyCj`i#V3`ot3=gkTVZgBK`Zf5!($*c+^t%9qL~%tgcKP-bw1HOn_036ut}9;chp<&lvl3{CdJ;x(Q@6_9!iVYNgN9??Am8)(9Y(O5Ix1afmaOtp20;9J~<0T!TDmeRp~7*{^~8|x07&={*;@Qf(hhlP<yM$*te1y~V>&q!xZZ5vn&n+XpNpPO;}o`fcyFuN}!A``2Taz-ZPNHv~dhYEs2-t&l&c}ODeXM1EMnovrFIMXPfX%G;1qW5w{T<(Z$9xF_`Q6wlSVpiEfVZzGOC=B$5F=KTjSkT{2--&Quhr;97>DXVjT0e7(?OHhKb%Ko<A){T91iI2nP*CC@v7D8ABEjk|pNQ0*j;VqfWFiT;_al1aF|Nl+2=`h-5H`Lx^u?kNRr8-gD4&mmN6ZL?Q{<o4fXncKEr@qwe#H!>u}MU@w#;6j%*e1JKD9_gr(zn?;plqI-l^0KJ;)$D0~~=!rJ>_a%whGt{Vn@KV!PZFW&U?_q@Q{2{np?@P^7>$Bccu*dBa~vT%*yQfwW+IS)ec5#2oK4zQiL!1wR&o-Bl(GL2LDyd9zC`;SoU+p4XrFICSJ9Y@oojp1^4wuE4}iP}d2SPjp+bLPZ$k3lS0+%<4oaznd-OO}|_GnR-wjCjVvofSQUU6Qo5{k-dR)#K(669U_I!69OH(T96rwaf`v3u}x5%G#=8?m0@(+DukvaL_=^Lf{1k_sIT!*PDPcFTH(TuC_iyNXpf*RSsmg*B#PO1Kd2Ga#8K>pSv0SF*PNktJ(m~sUYeSSOhrd<#+Fo`kf7K@P_2tN|GA9B_+mRa(>4#uADY50xd`<eN%k6(@adYWB7YI)LE!L32y!BySF!q*Fm>Rl8IG#Ll(S%_5gn=Ia(6QSwq>A3hZ@H~wLGw49EPIxQFBc&3sZG=*@JX6&w6eo`4PE%h-*j^v<oIi4^66R$x+mJg+pQ!G7i=p<~)uFLCM%x9vluoRZ&d95EvShZkYu+dzzf+QND62=-J4b1um*J)c0bJ?-`3^nLkwwFRFVbSnA3(1tgjZ7u1V{g~J*|?!~Ba>DBtP`>NPijMcG(F*4yX43+_Pq*`ggDM%iK1FR!xpGW-!aTsNs)k4H#$CBc|$^DE8F2YPB>6-PGLtuo?9bnADfGq{^7-pU4R0s!(gQ#>YZOrQd0JFpa2o{CP!Pq!a)Di%QJp_SB6(O3)#!)dSGDYJskm3=FqZtVZ0RRF30niP3WRt}^XKiv=c&u>^1FqmOKn|l0JY=}cTNQWYs-gn&yW!uw>vVy&QeCRz`9H6!csLT6r0TI=5iN#3tqDqaa0(BTXeXZ4APYIEllT?f6^&&1L3zX^wlZab0@ML~t}nR%{v-NbnLY%(WHrUPXyw;nbKxK%2Og}NMB1&4p@<aIL(f?*Z|j@BNSc=#-48bgZzYT!(noFqM*v48$45j@gp#A&bKzb?Pc9WJE7(y`ddVv7QGRyNSPAg-y_ktnc>LQ)kVh9P7_#R#VW6*B+7NWvUQQ6|C?L%xnYKL8W|q)UPsv%uo@3`OQiK_XR2@JPsAn}U9yow|f*yP_(&S|(1_V}ckkxjU={=f=ef4`=2cxhWxKv<x#s;BDjec0c2ikIgyA>eAKQUhuT=69YF!q+SmnJG79SEF}(njg9(&+H!Q5^u+p9n3@yjH0QP8E&u3sXI`d#b&_Gh2LB`|V`K93&g_4&}PWzecSu>EJ`k=*6V(u7$_BCZN#}h+9;yTYP_e!ULv%72PU-8Ka+&m;$2$6%kIT%|G8~w)v=Fi)Mgd`8u}(b)@nTv`f3HS-M8;t3pABzS-1wxXgn?7o}!ro}~ZkMa#ekv{hol!JN;ygqD?HM4!ud56k}4w9w@2>r7ZZ^>=V37>M_@pB;mnyKg`u8V*uXH)~VOjae@#Tj(%tx;{eHwcF1qXyj=OoZIMY^~gJQ4yM3})N98;Ket;U%8g7@MN1<9w@J3%@p$=RIt)mq6JhrNj?N2;UP%yS^Om0zk~N`fZvm0G<?rFQ<EzIg4Bl{ui$_2Y-EgY+i4qb?9rf`5RGlyMW_nLDpy1vBl8Fo%S%o#iD7a~~nx5(q<g0g3iiyMZw3f%c`yxI{0$MYm!n|@IOIz9hMLq{!HqIW}9IM19)(`6UBiyvxZzZ|q_~nS-RYelD9Crjsym39$!Cp7ET0=_ubM5{}&FHrBtfh_V1V_4nbXi)bY5)pUrhbDf<(j=MwRK)JJ8%EfQ2?h=ElAm3{;UTmu98+YT0C8msC;$HL{Q#a@XD;O;;)P*<B+<5;_5Of!$kMEv!#C!7V4(BD9n|HM|TD+Hx-_;&;+;v1%!2Ye{%w&)5QMc4zD;od12>&Abi<VygT@=<ILjdw_+>{E>1j1gi+bQ91vcy4HR>UlD_EFhF^uxvHBS$dVT3^P{J1k-23>5P;i__);OvlkcQBHIDRdXluYQ`+3+oaqLAN`3+2b}Pq(KIz;J<%2~5HWx1|9s^D$fna391{_(+8G1<``$-aSk3vEs^H-Cm`h^r&8-*Yw?&&acM_`Qqb2)yA=-M3{}aJnA^xlxGEKwIm`Erny?08)LH@)XBs=6b6K+&oJ9Y0U)c#d`J7iiBd&}gpb>-t$j?Amkuw3!Ulp?BS&o%>hrB<pI!}k^h5mA(&{EplrvX|mf!j1YWT}<ryl5k^P&`ws_EOit)4XFJ#&@f9K8WT_4nv(HshT0IStlLNqfe{FKBN#F4%Jw{wXQ)v)I(Bn<FIOAG2+cJXy@otDIpr&zVumQkZ_J>qIgGHnsg!H*-Yr@6<DInHs=Lp;sY2!LWO#nBakrdf6XT<#hPm?D<3Ja+ujkY85LZ{Ea|Jn_z2nmXIS@adP&mY@<EOH9{VgJ^S%GnvZ54;!CS{QiEeYiFYlOJqZ)J2Wv|#LqQeRW($)6DRy*3kg6baqsOXC<ETf24cUaO9f7m&^+ZSUnBI9&H|e6JK6MOmJah+J$C1i@p-n}8z0@D4)oKE|a(VdmKd(G6KQ7{E(n7x{w#TC|;p`ttXSN1M_P!*YMbl}`)Ni@cXyAfj^T}m$HLpt4VNT9MGX~VGCOKTw6-~&{CEI<Hfgw|=X}fxZ8_ZwGV_(Lmu>?3Q#A5H0x$RjJ-}PS^vGE6TwwiIt%q*znHY|v*UGSyiNs#i?Gdq+6C1&=sIM)(JgE7^ae88whfu%u9zyW-~!JvfCO80LU)-Dk;c@=8tLE-n3al=$W_TUu|rGWHJrVk}LY)<Vs2F>d;X}^zvj>zd^T&9)D!$=#X+#!9+RxDM`Jbmm!|8vw%^&p{d7cmed<&X3TG#7!6TnCBhA2dc!CM6i8_1|NK_S5|u2O{~50`t|te?di_Qp_9<5m{PcuzFlPP8nA2VSgE40z$N~(B@#p7+xS%-}d!?^J^ehs}A~KJXX3u*4Xov@TS-Z|4`D<Kn1`OCK2f4@d2zQhz_@Q6og{C;HWyX$VUvPgd2s#Zw6s~XM@9b?ii?sY{GJIo6i&ib+1u7RAKlFzz$+-QAwOY5cy{@KOl;#{<X>ID(9u){5fWK6>KE`$oG*6GU#XWD#g|XD%?P^`Gyx>p4*TC)?R8Arg&v5+owkXK7lrUl|0aWvqK$}nHZo=`p3Z6q>`v2pl1`vtPBwJ$pd3Vm(t`#>c*}T=4T`Bj<xq4>i8TIxtkm{!qf;v{u5Fnv0&x&irgBpSPqCQP3bnK_Y$0J*g_#du}dZ)X<}-7TlFa`MbR`e&g4k9*s)%vdzN~aS*(arAelu<ax`_G67x}TFWARwLQo8bd~~a5yUZrG=eUo7|Er?bAP|Y$Un-KRxjfLuHtX?^l>ppZjd9J_bnT#t0btdag1ht$3U@(^{GqE3e@bBut9<K(j;Orw%W*VDVV}TG;rM7-eqf>7_U(mgNXQGzFLWMF#o2U>4UjevI6t^$?G6I|VQUp044Nfw1lP?fJ#ZNd_lCK|00*li;gwxN180CE;gx}57zA}#s~tv1)t|JhpA02a2}N)LI4{!Cn76_YsDXoSxG|SAb+yEZVjx{G=AM#@)RO6<dwsrAM;<n-of8=lhbx$DEVMgZ@8-zW`-B1ic^$&OfMzegr;=rw1Ha8+z&JV0x$I)jJb+FaSK;-;V+I-B`aKMWU79BPd&z5X3RjJBieM*kc@+Q};-miVFb{7tB(Kfrz*f;^2$0Y?WUwyeHy9o@%no%<zqXOL5DMBAmE?6b1hAft2vtibVfnH9t>C?RKpMK?3(CBY2C>(FyW&N&okbqYG@}9kN)(tL3);6qftelhZzI;4wF0C8OD*(MKpxHrKnCcsF(cRtEix$o0@CasG)GbwE_tnpp*J8qV$d#-<dS)b2S7PU5QSo=8GjwnSX_FkV$`TaLj(Y*|1&FS7=5{_C`@UYkm3s}$&F{(5t-Rd%#)QYb>;GC1u}~wQ%L9Fi76P>N}5qOmY5&-@<wT7G9I5|(5NF{l7bMD@;*H7B6wVn($w+-iQBt%JeE1YV$)8Jk@(51DWo2WpC`H4uE(Zd(2r6Wf1Xo&J-Pe%Kv6!j$wktHr?-;E)GF}1_+EnhDnLAeh*`k-;ABe^oQGhO7QifRibJNyzm$@2G?YL&h*^pR@kknK{N*P7fYs$Blg)e3kLsh+bio7kyZB#9X18vLc3x*?iD7@`Y5tjLqc4c!)Z7D@HJ62j%%HKLIehATd9-M@^w%8=YKjBcq!6O0(L>#|C9XtpBRm_wW3W4W2v{Li6HGpD8)fF;uhM*A_NQm;!$TZ(#|IBPyDJ=MpKeg#Sj#fXiM}%2yTjIB>TnLuAW@_!#Qb)#ScbSeV3r<)UHb8|$sski2jnt?$f=vuEh>E6{CC~~_<Dhg)Wf^xMzdKV`^EO{{yr%iXzwOu8!#Y5!E4A@Mau%}Te8|MQ1MS*`OM@8mfXv24$ND^;qE3OpS%+&L2B`C8&AcY89+}`{F*&vXY#whQF?kZTKIY#k4}UN7!gQkCOY9#d%T9lu8p`4yg77>@<We^l-7P1w1wJ@nPGOCtq9rvytB9Js}$f$-B}ka0G!_w>Nh!1NUxy~#mbt%O}O}?0cZMS_XlKXG^JuDKc9KNgpe7olkHP{rKyBq29%6+XJ1VS?fQuME!?3vCLz3cd>>*%*XJEXkS)j>0H6OINqBsXl??LAkp7ijHe=@nv|kf|A`aj^&h&0qxPZRo)~U{u^@UFMo1^Q1P(GjRI*IhM)<c<zGk=L08oGmhl(FeQQUQ?VCq<i}&V`ovvl*IcZDNpg_v?8$iX(B5CZkyTPAJUcOtizRQ}(&+X%IYx`;+7Utb@-n1%J&^nuxS#uGL!|FliE}*9?qSsGayEwfvR@MT9pG((~q12*Pjl-IH2!M4%?8YRRLIgpmKhLSw+G*)h>Q+~3)<xX4nuWginL(S@>3wa=PBVUA@RHu)`pX?M?^8Rk{{{((W@nzm}aAkfHj?Eb%5QMgGg_3ee^_L$Ydw#gBs>RF<wm~aGRbJgoc9m2LJ<?Aj|@de*69!V3p3GY^TP1bzQ*1wJ>6Bjs;y(0AoeEf)XtKF^7u-rpC+Nq3`N1&#cuJH1to!i65AIznlfzu&Eb``;>fT`5pBU6LDK^L+N0-oy!Da=|Q020I12PnndTPnO@c8z{y{I;sCNVk`JX7_4;<+CH_<`aaZDdgeO8tV>o$oQk2LK-K}7dZ`}JN6%KBB-BpW|qZYK&Nm!P?{;ZbeF?-;<Aih`Fc_L=aux?+OhJ#M2V=xyoeKwRPk#i_}dnr&4^;drS%lEB?BD3R->9FD1mZPY8Y|3rvy?a)nE9fsJm5gmez54F^j?{7mnVc%QVHxTAyg}pb}Vn#}N}X{I2-im`OVJH=1=7G??A!yDjcI7@rxN7qH_g?Z>t~oG{qxt`ZT|Wy;X{>!eBM`C_(60;@Upg;Qhg?nq2+P<|(|ISCZi!BN4mjWlTkVY9GSNtR6zkaMAuaWbsX<(C}RoQhV|{Rwep6jN^e=$QO6?nkd~@$hP+&TIb4WBx-;(Z3CXN1o39C0-@sikex9tN{eSuk{w(MD}K2Y@%d+966<sS5wo8qPAm87N*eJ*T{SF3F%zec35$op=%B7qrjvR9x?#tAR!8p%e?@Ie4IJ*3b?cnwelVSKhC22jevm<bz_nYL@>tzXRUWBtuiwJR1eK%$5^6#!lD^_X*SD5P%q0q5t9D+mSZY@_z~0U)0293A{W|5Is4L4Wd?SScoPDUDMBrS4u9qkmU5o{1&L;M442AGc35yC`e6N}QW}){fUU5<ZSC8MY&u=aj|7Pj6TnehRkbu5r<htqLSdD>cQwd}KHcGo#Ws`|-6tNtw}R^3swjbtFO=~z#>0l=r=LW;M)Ia@Z>II2Fhg-V$zb~8R6Jk1RK09TfWQ$cdHa(i=zui%925HdCAUjmKBFkV6(avXplUHKJQLAT9#5I*i|sj!vXChlk^DaZ!TdIr#jVO9v|Zqc*Yhz*q{e=?D@F#m(Y6|be};W!uZDFCwgM2n21$g-mhe!JRar*>7O0!SX~4N(_Umx71HODz9+lg=Z?o2m;bcUIeD<c4+eOqblnI{zd6WG9@}rH?T5I08ct!9QuH2r~d<!6&^%OL)xIU8niaps+NL($3D-t5vNp3KG#HtZNY0!l;z%c2GOr;9Frf%*(>q!t%B7*5xkn#aUAd*p*fsm6-j=E%s>gh??un0gPyj%bXgbup~ahaDJ7>)dIA!1V4-=g%~^Jux1yJf7t*{I&A7zIcF(T9<<a1E_m$@lkSyIdbuOgK-fQpM&{YO{3$f-y5IKh`Lkr@S!=Z9v^Bc>`=GCQHKhLXS#1NraY5L^V3tOFE*qNrgZAr=7rlLI4tDabd;CGQ+ki74z`f0H?08NOt;5<U&99JU~!smteEaLF6LxN&dmRt6SP6J&k)qE2DSj4gEFbc!~Tu6ZTsHt=!p{9*Kg_wH0#H_^iTj@oi~G%zfL*7aTRnRi~kyA>fVyE{Qn}Dz&6#V6X0U^!6tK7k$=-7Wm=XG(6kAQ$TNCMZndTA+-1DSJ3cTzdI;IGKv-qXZ=t}U^dViO+K<@3X+hbQCdd~Vf{&$-EmES|B|Y8i>V8o!&(cy2YeQ8jI6Z7i8_=`0%O_~cyDo&khis8Es|yWnx3nTKtwcvwh$Kqd#(<57lJQ~Rx7X`(&@%Ez(ye7zT2OWJqkz`xYUfpB~Ea5ZeY^803shKLJv#Ow_bo!<BVDcDoZ2gdTLQp7gA(!T^TS*K^nmV1l{~<6QQX8MA}ikPhXKXk}MIa!CXyr*lA{$%pn_|R~xa<Ru<+-hI0YNIV3Y+E>pZLZuv6+HAfO_B@Mo;5@MS|y!-OzIQC(b&hE})B=j)Hmq=xm|BLPIt`V&D+ey~F-(}yGC4Bn-wTM|l^YC;aZkLI1v|_B9b8=Q=^IrLgw(V=!f|)4!>}Jbdz(Co+36}usW;v~5sBBvE5<k@Aczr`bNMDt{Y+5^BuR&<V9~~dlR4L0!Kwd3|>w{?N-fPm<Y!vKNFH`j9g#rM1KiAS4RUvXm0QlsHVa@-%D{8%yVA~ub$=uk>-;lJOc@Km}T5pq(KotX_{^{jt3y?6xcqN9~j&S)W-_Litwtq8m{a%lSS>CUoXv?wQ09dy+U~~fjjoYG<wk__6wQVU@1HeL?SlxOdOcW+Qlc$A#-(nunGQuA~^``81-EW_MyG5mMYCa`c#=qkZoamdAb-k|e`-1eXhqb0n8f2z!8KiOXOlh0H=uCb<7agDWmu)}Zi>c&!GG~F#!#k6ForUN$u!=%X-SWksN&b)Re5>Q@`dIPb^6?pv7?_%`CS~(BK+8LaiJ3bqb9x0t>=XhqIVphUx6#c6C;S(jn~7W+M%*@-WV-;G(TuXr^Pd*%H?{Pa?;lCi+SMB&MQGu>;&zLzK7|s9H32Q^R}lE-n7n~EPFw#ebc%gWd1M;<sN6_G{ov4&`s?{jghVa$v-76~R;iFp1t#??`mz5+)>})m%HpChp{{8c;=Lvy%TiBJ@A`0mRD$Elk%QZOVxvZlg;5cd2`#ou(wf2c-w6PXlN2CP&VFX)QTs3hlwSV)g#&oWyfPf2kkj9l`0daQCR41(C%pj469=;H)BB6%#&s4mI8DfsK8&)h_x}X_tTjy^QurDJIM<2a;nee9G2P)<S>TiQ#<o+TLV&WPG83U~UoyLb;^*9F)T{wWS7nfY1+lJkdz$`J2<x~^)Hcwp+cARIz{bheBVjdO6T=JKqz%0Ogjp0l1uRjYz*~S_7PB|hk^}L@(X;28>eh4K(%+cYQ~WYXMw8d+9egV3+gSG-C#D1V*9R;*07krS55N_2|9>YUBIVvm)1l%UX#i*dX#ftp+uT?Ld4{WI2?~h-paZozWS_BMj^SgjJFz>?LnFkdQ+3Sz-A?DAnV5cIyL?LMHArOwMX^hwjer4$7}1WPd0tRd@~O;qdOII)?uN#MnW#BTb(JE&EDl4yEsI!Og~h`2jK~CX(FFd20mOJC(mM&XR1q<!0J5JREv=8xQI2{lrOv9CvE!Z~p$32Y3k5~lm;Gp$uM;YC#R%I-5Urksp7bS$QW&;Ry;D1T6^}!LE>IlMUqnO{W(`=Bg+<ou;yFC&xfW8H_K;#xEyO{xX4Wtvvl!6hue`<(_8mcfzpR-J?MVnOh9MHvc_tA;8j>LS=<Nh4Lgtgc6DW*R_L5pP3z}hs&#@vmObUheu#r$36F^Z9rJeoEh>X)iaefUw!+5BK!gMot=nD_&q;I#G3Z99>*rHFkyc7QThr|{!-Sd?X63q=wM+HEPkT0^EDRD{Q^$<R`osKDF;brX_GP#({6>UyPctoawqKXKB^CxB^a6|=DtzHF-AzVv{hcGe-LIJ=>BW9>{4EZWSOvg3CiedA>PE>-Rr~>1z>M;Ui0)#?H#9+udDlO_#h%ix87(*dO5=96ijEIy>AR>_j5=5Ki0Sus4O`R71W@?T}uX{d^mw7xAqNVlVie!NK)|VMDiSbs)G2gJ66r@p2dIid$iW=%O_iC>sJVBn)Ws52{jsLQz{DGqgx(#TF$O0H&_YftnBXhl83zUV&J#OE^Bu)snr&J9_gzH}{#kVt%U%1!Yzee7p1WC!Gf?mpO5=;q6)`}#_a(nBZ7x_A+THU3AC0%BEEE9K?SOl;09q|z~Ge_78teqC`d?t}lgPWV@lVZ_MgqR;2MOFJCBCHlz*bI?yPvvL5jPD#gXo2wMJUbiZ_fCc<LJReQEyXjp1`txc9kQ9Yt2eXLOEU_dszexgNI-K4u1naqV#FgT&~Lrapx7wa+XERRR@^mm-k<@0J#64V5c2@|xX<<u`*(5Ie$fDWNNxDjH9!P_p7Hrc(@Fkj77M-XwD7=CRblR!Jj}NY`U39@F&a>zxDp#7CC(MPv{gOJ1Y883(2*@@KnO6702CtC*1Mv%qf&c-opq8C<<r;t3Vvu2qGIS>>KHEH20{tKUi*zJpg7AnW)_nUz!?jLFKtD!C_GH=4HE;G<8PU+$*SnVgB%Xg`pP%Vl|owEGsnVaSYnYHWp;q+>mN)apt849kdA`1W(1Aemnap}gsRaDQcSV5LIF~(9Q%&9ZR8iUxR*N<C+>wK4<+&|NofHZ8n8~t(R2?pUWWvR=&cPFJ)=<Jc}U@q-=axV^hh#_{}0Mhe3_Dys=^yg0>sIN&b?B=$>Z7Oph&=q_6I7@=yrE`M5>8K#NBogG=;gViS^NBqo+n72l+?K9uNn|LUG1y;17&>f$B5hDHkx*Q<V|)uDXOHXN!(vem+@|k#xUF9QX>@<sd^AkS=ZWoD`}cG=@|5NGR5+mv`?0$-#V3n?NGP2R_Wm3E>Fyh>5UY8Xv^fJzB%iniQA{J|OlCMW9rV*98>sXNatJ5zb|dvP(nc=P`-~tWWbR!z<mEpSGaudxyV9Tcll=xH&<H_xF$9C_~ls5R|`*R<w=s7^?AtoWL{(`je-b;pqrK-A<!7s)#!g4xSzUlhJ(gs23)y&~zouqB?e#k)J>6wnC6K?}z+C(eRZOHfid-t@!cJSHPBsT6SWrfLyOqa`QX(Ok=3=;vEbggv5OYM4Y!WcYUACNt!RtKYs5R1Ih`SH-E?vZwU?d<KziRj8|QScK`Z9d5*QAv8G?4FIm;#k2SV%3gp#}DV7J6uZj#+z!l#Jlq&NN&{1@oB2_)32LM(cM&~&Nk{v^A@eKe#Cz2M1DtRO);%(+G<rhPt>l#ZD{-CwUq~~gk?VlEOmeno5-}i7Sg#U!oeG8OumQ8rmp}pBLx1f=|xsdAnH@Zt0WDi4ji+5EJ2|thl;F+K;CsxpW&%mrmjyd{NeaAjn0=_tepGN<dV#AOC@Q{aM$dh7TtvGH1`Um?9!WGnt8nPe+|NLWegDU8>pa$o9Q{TM+R(lFTqlgD8x+fbJIp_RIJ2CoVnVh-<vfWdw6SM&4c_WL@-sXrmX0JuZ>lFWa05E`JTzjD>vinK}e=AUZ=G8aQ`829eVFf-6GzRD*<rOH5wb{uxVKwTkmKn%`6N@Ed3SPuRlCEe)iTti&#?-0fyqWU8`SEm|Lb<cgmj4Z{c#dLqWc;|1yibrrTXtWDsy%S*LaqR^!@d*4T#|_V5*!eL9)Fx{H?2rUN%{l{b-I;4AHdR^|D8g-2)Z;2S}NvNSx%F&>x0~az$Rc4RcWoY+<3cCHaX(G2o(==-o#(7>{t#w%=RBXQI*hPQ~_)u07A_v8BloxXbl|?KWENZAqGp^w7K$w2?v>Jf+pEo#1?KEl;T{wfylU0Ctf@N#17YC>-D~fpf?nC=LEAf-wOf5AxSE}JJZk9|Gsq!QQA0?!$jZnec#7fYQ^G;L{Ui^)OV#4GS;6|?a7^}1_4fP(=tqAd~-V4wx+Yk^3{nOp|-pN#iQv$^1349$O+a%wdalZ>#rNve6{}Tul4n<@B7{U8(R;7P^ghQqhSt#2q8=%q!b~9kaAWxvVc6yQyhsI<OGJ0A`*;@j07o2Qcy`_3+!;JKrIdv0Zc@&mNoa#oH<lI8kMKD&OHwS2H#E;i27B)jc8tBV9ki6CXBN9$Nqa0W8220YyXb(5ts*fIYC>FC6o;`CuX8rRmI%kw?VR`7Y|fHQ8~aSJ--+c->{y9xVh4gN(#PnPj7s>wD3~2YP&d?f?e`EbF^e4=}sXj@F?|fn)AFTMVd5J&OlUPRy`wKGQOu;9zJj%*2Ro-<5|pC^Q>wld^J-c*?{kBQV&*`4AUaI(dx<J1}CHjqfHK-+S}K^iEzWCk<=q!9<{BcD1EX6VT*-187s*ezN-d7nC_r-2up=c0~u#dSL}=T(f@(N7V%DYvYH!(u_}K&R)5U#lqr!oTEMf&0y9A+)%{X73^B#}<1PL@?s~^f@1Uj^Sy|<Wu;<0A?vlynnMp?k2tR%F{@SB8{_o~M{iWm-e823+CNEe?T9JmcjkKyi*<iOBdF2a~T*N|up{M;x$H}yttkAcZ71D&mUWSJTq1D5njkgZ1*pDzw%rCB7ckU&_LV!TZerQ{FxRf<z3pA%q<v)tosnL{mB|X~EsF)Sp&VvRrD}-bCM>XKPwdwG2XSuT<zj$fVlZ-&gV=BMO&GI?3_bKN7jtMB56*jY+l(ocXZIX|Wc{-=PR(~HVet5qZn`!g1g0^EXco{ekl)?2uf&9m!jBq?MHcfPy)Wzf`(ABm2QvaBsQo%7F&bocipTxX~Au=WyKpv92=xE-!hSwKQUZZMR(5rTuW@4ZA(87m4O=EW$ku}q!80MykG8O9rik8Sbq?2s}2sMA5oquyj%*rwXvC-(j%_3m?T;PKCcUZ>@yR=;EODiEI7kCQrsS42jJ=}a0P_B=pPy}1~Y!Z|9z`6U0bfXn!t##Q|Eq~V9dxPvTx+znLq>m`QE4RsekXp`vp{c(5oy7J#y`fD<;P7!?Y>3c+dwO3*(C3}Fr~1w4ye40%<;dMvP=3cs{8T$x9(EQBwAL02^z7~jZQTIj0s4B~agidxl1QI&k36awZAiYvLCAQ;fBa_nGstf<gYO-2uXMhWczvg;{}EXv679@Ye#L=)n1bn0%bXngY>)|T%A$id?QIhohqg}A<uwR40Tlcm0AdRx8E|<6Oorq^6;?&fwVJBlv@>Zd5;gh%<po_a5N+?Tc0a`dhtw9cn%Y%sX?>PeE#+Y5;&|xqqi-@>_H3ARB4fvY3M1_P=#Ioi2m~Zbp9Y06uKOEi`%8=;Zh+Z`u_s~}TWOHG*oj!_=MEWcDtzk{`A7Uy>;53PGH(AI%4Wprw)7WY7Z*DLfl;`jx|;*ifMlSCn8ApUjF5;V87)X^4F_l^wqw{@?C;^29-%V7vqlli*o6qyLoz0_$2!B*8|W9^yjmtfU|3*}6KsJ83Gp$P$MwF!)fQ<PMrjCA>b%F?iHw*SnC<D0K!yiAlO4uxX3`m|!6z|T)Jx?lNbDg0Z&*`)Pq3QU=BFAYA#Rt#oJC|i3@<EvcbG>NLSSj_KxBe~7Fxev_ky-TO`=&5W|AMidg{ep<T02**O!{=E@e@dDY<B%NPC+*Z~gTElA;~b;gP=qVqZQioRnF}zOEBhqywu4Zcbi7-{{U|TO&y~Hmz|l9858+oXZ$3HTt>-=ElV!Q<?{jjR)RYkmK}QNbYQ*Ui=Kf20Q?VU&MM-a)lceV;ER{qXxgECL30D`t|V|Fg)x;=KAKsw-kgK48u7E3b%{7qXp@6N$S8qxK8Pqd+59|&|&1V7qJa=LmmWHs}+>~p(!f*cXJ^Kc=o?NnLO|~@Puq629v<C&1ShSe$XQ!!jKY(+UY&OD5C<-_iy%E1KFfY(?-VkSWE`ewWlK<X>>-pN}b6d93%d`59f?)PV+Hy72Y!I`A$P*<J!zSv4JwU__2Dc=`D8=1c6O(;o-hWY=TYd_`OW>iuQxk3qb+T!eP%e%^|QT&}OWc`U&(`vQku+Fl^E$hRXmY!<NAwYSwT_U`()gZtU}_pTl6+Tqt;zM#UOVcc=B?L4rZ{GSF1+HU({l&T6TPKKZ{CDJ?%mmdhiXS=>Xnq2SKpE~C0@8fKijk9b1`Lnyeep2?p6B+~th)kIKtH-*##o2^oxl_ttm09!?Xe=b4t>EuyThd3Pb6Z06zIiR7ZOb;K7WlJqvxeDpZMFPtyeGSv3glMrmLXYBB%}e1$Pzlu*xL{D%WMcwnn2UM!q4F1yIXPHjftIHCGIAtGpXreC-uLA3tN;P6#}BY09&w&ORO3cup(C7Ed_K0)3Bi|k?CXY?Q{Hhn1u%n4_@b??&@hNtPrM4&i6qJTUw>=G#9Yjt-~S`J&yo|dw9Zht^y~k?z!m?qx<<@=1PkXTjYv;72y8?8T3nByt{v*hKy<ltt)BZ?YvKcq*A-_0Jb3`da*HGImUC37UVKDu#O7yN<z(r^w`TRGq@*Neb1lLC;u*MU5nhD=cmRL^9M5v!v`xsufkK|Mq~&7MYeA_66;VJylV<_2OeQ7CS;KD6-=65Gtuamo+8dKbianAIK&`c8=tMph&t)l{-<2&QpT_w9tcsh_@>R%Su3~1EJF}jGf9`7Qxf8=^j$r~UFqLD}OpV&nzq7I9hvKz3SWu#p)p+rsG+iQ}3#Vyv4vt`f=!x?=J<HvKR)(~y&G2-yIXx4CU+PC}$=!9aId?;7&Aib;vT=tDUD|tNDa{DJog1<?bwxdP_h;*y#)G(Jq`5eb%=w7?s!e$tK0Zpz@7KpnDLuWHqhl{*)P?7(o2&bH7s}$LKVb|yoz7~h!f=>3!kw<&lv<KEb-^ma3EPBykZU%h-v(;fn%a%by55Nqwu@@CE&HmkDj<k_^rp$vs4MYjvQ)|NCG}#~M#SH5628fL*Ja5k*sRT$pSk^)EnO(N>RLUrq_(}emRBDMX~2{|3<n7d2MG}s84nW@7M=zQrfDzEOaLW<_G~)j4*t2Sy3dD$MI{9lR54C<$uh$@1kE1eOdJho<!sCM%NbogSTie)fT~ap%BX^}i>-@!`Rgv1exa(rv+iAlS!F7cC;=)GhQEx&H6t>CIsq1U+*yrsM>@$w6P;#&RrNtGxDdw5SM^mkfq*QHW>L^bbV)5-X!CjZETMtBJE$a66;%U;La1XZ)6%2^6LJt76b}l-aiL6*GDO3ed*dMDve_t25)nr;$`E7}L8OF4L`0J$=?XMb!mAQM6*GIZv|x-)&lTQ@)0?hM5U|l@R%C>Nl#T2n?IaKkcmO_2@$)!XK}%FS5O}Z(H<lcd(t*FQMbxz<x-1IYeQP0^`w6<XJN@SUZP<aJLoxozZo0fEayDTpbbTmMBUntea_4<4tpMC!+D>M^L9j&)Y@uNYY4A=eC|%?+uu%PHl+fgpyf|rlYAU+<h_HooX?S1>Y=v=M5YyN>hhjqP?Ua2tcNeiz_rG0$Sr8wtT~OMQ=v7f9H*%n|Fb1f_lB$<19`NjUc-pSi(I+=#g@-B_ig=#CWISTTGJ3EBOnRAMFLOi$7~wwA88qt7F;-O<Fdb??Ft=B4eGjr+y)9ufFrzkn$$>@FqylQ#0W4Gq52;VoAK;cl{5=mIBL3c6*m&B?!qfW~hh}adyg$;`ir+m(Zgtg3f>CpRCrJGpV^mVE>2qPE%tPHBt3;}L<FWGQI!!~Nnq{@O@k>*wno<ComqrT{0Gay)W3GL{n<F2sXro0VFso$1HL*7dxLVD0zpYdIuSxXNqW#T}v#q<A9%%UCUcb#Kx0zp2JqM&&z+t&h4PlYOEX)D0^Z`gECsrUkrsw38?zEJF_XqrXvyWb`*``gGdpAn1Ny!VXM^rCH*Y-!4@zOA{LE2;Or%l60Pp*e>1Kx0+y9cX~W2X*0zl|M61vzHcnqNZVrbZs&YBCYXVyA^lA?zu7k;2U*6mD(rHkhlz2Q`q&qdVH}w*=X@j-2<D@Wb9cuxD2F=dFOsq!2a*>1x(jlZ?w-Ewi@7#%;Ghghdrm@t^3m*1tYH2Bqua3?yJ9>~x`vk(As_-c*kc@FHEyz6cbrB*H1wtwqETswIqUA#j0gxM#N2@soJ+6vC$vxLzG;=m7@m2BpO!S`BEQ#ffbB)O4adyRy%ro}ziY5l`<rR5cKup*`9d6zWkzIt;k~$9ZAg9}n701MtVI#S=l(4SnF`d0=4D#)`!8?nfM%+vp1nemDaOik(=dK!#V=&6mOO5|Xp4k0%y4>VkfQkfufg(8kwMMUPi^^B5>)vX7+b`(@60lxS}k8y1<mgpQkRQLg1EF%<;7marUyrq1rc?Tw!k(!MAkzmSDi2`<J$F+Kw;AOgEAC(_d*xN=wY1-$MN?`{*^<1DWea(;0&QUGWxhX^+M<iiV&)1RT(A+pvTE=ZRrO|C?Z(FLB3hQ00elrEf(%YC8tw5PAva4$;0?C6=lOg}>w0e+B#6Ya9|8OTcYzllrJDAt)XkQLiKnZ>_InQpuP{(2obwnEoVM5nTc?@GxNi7tp=-p%##XENMv=$WK&$(zgkK6e28H@dgI+TM1a!X*+2Z^nvL;>1BA4u#e2&3QHoM-Sh*<=MK)p-y{h8RgF|P(hL?|HvTGl_#zT=Um#_p8Bh1lkFJrX73gmicC&@&S(o}D^_BI1wsZ$buNYtuOs?JI~#YpGN_<$DW+?Y#oXef*9oH|uo5l=MME|EFQqav2TSJ=Q?jG}M|&)igEmD8(zc1KVsG-Low`x2)ZKtMYETg))$<ZJ6~(#^2=zTNX=t6IN1D=s>x~PRF)aMbQ3q!&>I@i8x;dcGZ`T*&b6|JHVaRpP;Hkqf!tM1leI!PVDL?8NY(u0rCnSrX%L&>_=H$4nO3lzN-SrHKEG<WP6Ok)222*wQS@%F$m3k7_^idNB3O#h^_b--EYqbk*w<)}8tRzSWLJ?*jG&A9tMqIiG6o(9elUda%D81}@o<&(DhEHRBqzYX#q9f_j#p3|Rj8f@xiIac2>KP`CU3W8%M=+O0qV1n3lbs<3CatjwK!!d9ZNeBal10QP5~qXtq@jnNg~ui*vOPk43yhy#wrzG+pz{6g;BQ^~!nx3JUr{EO!l;-Dm2J(pCKE8o{}30)?&^Xv(sS#kE)8ZU@c^+tRn2_ipHtHg6uLgRzGWgs;6=81x^3E+H>j~0MD-l73i(~2EY9$T7hC6`LPxCrpL7}kK8KH5wN@+#M$@#cM4)^Kf1lR`RVJ*)o&PGKo%1S$`|g?Av4B<sF>jJEmWnf_?SMp$&_4Clui=-3rsT5El$_XT)FT{DYy^^viTvsJU<?&XNdVf9c-P0l(ik`<vYJ2Wi2=itIV&yp@1&s!l)=MBV*PQ7Pjc{JWwrpd-rT|LBp#0fz4f%Y{^(@27)&w&h8#DOih`^;Ib{Te)n^J-V=XP6n@G}==z((r>F~kSrY1ls3vlc2QN6wGm-A)-HF#`+(ICd(_xqQbv`wb6iPOve8jJx)p%Q&BKIXW0vM)yvQS+SoFE+c*msws5ZsUrYKAY_*zDI9Y8SW1NGSp33Lj!=T`sKSb4gfAoB}a~4uVGt<MX58~`V61^^$tE1QfltEq3i2?gD|7V0}$)T*oQ8;*=dcZDI?Yx9jC~_zE=nYY;bu4+@vL>8RXHk>7f}RbO`MZtFFvOR1G_#HZ|kRl2FPi8y_hEM--+d(hDOMdtH`m`k*xe?={fuQAY`mlS89G*YoISS*K0Rg7e}AGoD>`D@Abot8Ea}?TY=aKyd;lyeg6WG3YWoIBTp=gRsSR#L!fdHt0-=nYW!kXa-~7d82#`sjZvl2OLbgqjTgHq5=G3#vd+1{~j6iVs6aUBuwGa@uDdv4*8KNry{hJGazKq(fdK#U{J3bOjG?ZI)sE%kv1=FqwLHaDI;AXF3IShl4}Sfey*72#rcnj9|81`clRgVPV8<v5bx&>!nR>}FcS>GJnn*ACqWD!<-gtkP;Bu~(@iS1J4y`#ID4+LL231RwTs2=7(Ri5*3acC7)URX>5Czd()U7s8b-eUHe~e$rr!vck!W@a+Mo(1NV)u7W-)fq;%=}Ip8k|?f~;Q&^OQrBJ?_U4Qo|xaH9f>s@c<`b4R5DHd1Wwkm(JT#m|}+%HZ5h5pNTd$jH1qcGk`@XPnwZQ7nw5LD!N?rp9)2i0wO@<*^b)Dd*;r!7a7PI;@M;1tM+^^2Vc`i07-w>1z;lK{(0T-@E4p!e^z(vX)R%s6aQ@s1Buf~Ch5zlqjpl;7dsp9SuFhbY-lN8&&injjA*0Q(ydXGK5bzi$}3)IofP1hEQt5I;!(bX%!~q?=kx&R6XCFXOX$pKsxXK&yIIznEzWqyyXdH&jP<G^V(K4b-ERQ`4{sMY<PF{-;BrhDMa^#^JA_<Psv9x<r-O}@Jgtg51}PRm1{pQ3S;$TmrbI+fng~z7R%}jXV-|q^iqattqpMt#q5^~@Lpl)uB*-T7O-yE{7jC}5^@gVS&`C8h#L(54$ZHF<6!n2EfqXO(<p00qN$kHv0*Xo#p088KXZ3Av+i(xNbgDz?n3@^6+R2D(Q?r4tq3rXP8LqM?MvJY@LRQPk!;RCB;_dc<GXZyReWkQbac2-YqSze+h}<HUboh)gr}!EdxY&-_7LhwrY#D9+))$Q{p&35K9;yR>eiBNQ-cYnRy)-B%rVXMK3X=L$grqK+A3Vw6UEKsAdgO2eF4?b%sg<@loy6DoE7VQ?9F|oht!2{-UFG%4cq{h<%3u0%S58q#J^Cv1{4CzoA{)n;+&Glj96FtuT*!IdGAf(0LLn4xcp_&Nsm{@i650g$J}gV|lLi!2b<$qGZ{u2yKf+L@bWNU;=0ZudTiD2gnX3UgyQkuL^sPc8q0FK!&agX}*L>5@0o9|8YG?EW@__q_EX)Ci*wKL`cLejaHY|dmS1`Tfb{^yrkcTQ1_}0YOj`Bf8$n>GOWg9b7{jA+>EjSW=tOnK!>QnKO+L}?%i8U&I1xkeT#-aGA%M`<1nn6h6I%#Tjcn}&T&RQAxQoT&>&!%x&ffE7#08}CD5j^1fDwa_zWj#q~d)x+ai5|AKjCC=H*Z-rP0;QG>ZJ4h4RMnn{m9*`v{647w-<Q<{ESAaqinaafLB{msR$7=8>^HbJEt9X6w?nQBr7<3t7K$vTZEj;dHFQHstC(;U4&Jq{%WEYko4M;g5Xr2Kg0W4X(TA};eUsWtE=6kp<jOTKsBREalw&ZG`&Q(%8~xhZ;b*4IM}jH;Xx-?VuyqI9(JjXCg4$vs5F@MJSYO~s5|1L*3LB_@hZ!djh(Z}LjhCF3v9N(Z=0(DI;<aQ|l!H~+O%|Vimtul)RRt^{Pyg!w3B-E1wod&`q*X2|kWm<1R`xC<fVElNPEZ}V>K`>|M@zsQ(8WDO(&99$`R9U=?Bcn(WD^B(ux~G^^0Mm9Qy>J~0lJB_7%kAS$PEC+41J=0YUqc(Dxpa4b1+w(4Z8^_xGb&gosuji#JWpq2e}#!;P(P>0h9rU0hEjk-rbFt#aWz$on*orsA{pHuoY))#hB<E2?7-q4-y!VV2TgaOzaI23PeB&1C;89NZCsdP?d~xv7bGM$975(XhQ%B5*1G63ewJNhxNw~%iJ4`siIc?{Lfv4?qR?>GR7CR)AvrnIYy7*KX)h&Mg`@g{^)^JudC~U(G|dB83(Lp&tV-#v#-T-RILYUP2ir!Q56uj!WcoHbE(4@?dAP_LI`DyOeaqmX><JNDLZ=dy$2Bm4mf;KM)Dt=?sLYcAL;a`{b=O!=hGOyD4*=8zbBk=N(p6qt1Y21{<DPd`}ZUG5uC99MVW!_@i|2RL7~8%TfU6{Z$A1CAO3l47vI0f8F6$uyAh*@E&Dra=lH14?<jic4=T|3^S}Mgej0g{)cZZ!J)=l^l#@yt;e^m3^!w)B|3w)&DrNNIPe>(iG!CQp9(^BS!ox$1AI<Kb9jTlIAXscYoRPcD<SyR9hf(Ak13V$eiCkAUt);4_2&-jx$|RD<S~g+R(=u+@^Trn3!6hg&u`IT#RaK8kGD#M7>or9#CX;N^+CS76f4e5jbV6k)r!EZO)D82Y2ckG892{KXkT{qph{RFo#A}_C$ms`lQ#deX!<&(oqj7LmD~`@UHOtnTeq9!xY1c)AhDO!6DnkxYP+%kq03GZtBNP-A7Rc2XPh2I;4!ujxlCk&#U0KFgWkFVk*OIIj$y8F+GH}a!S$tI$Lo5elRRd6~Ly`z2!zAe`?S;7*<5X-Mg1{$XHqE^04rs%ZipPfH3ZR19!D@ikiHM0AYXJoj59q~K_rxeSiBKCB8`3>l!{kdC4a<n`x^{5!xsC(ofR`Q71Yo~qElmSNN2rYpf;?O(7>98LZ0yPp57z<6Q?E|M8S=({TzgUc2Xd;6?TOK~d<Qj5JzF2U&Z<?@mIi0R4>4Rd8vD+|-0M+Sam6_qtb+$fLV*JdA{um53jpHdo!oT*M@S@l!GgmY!yp*;psr-6D3#)@qbi&SC9z%{9F?+IYKIIN`c-V=c5<A=;#3oDVq!Pgxz^^+%@6W^z?MZW$w+3gK*wO5#_e%5tZO|s{azHQO}%o<j;hgIR1F6QevDjx_sdPi9<*JTN`#b5eE}iLs;OMm`cUgOek(Qgl{!Q+lnn1Scb2tGKh*w=VF`sV2&<Wev4<=j=D{qc?sMT~q*7FPD-~Uv(u%<#voV=KvWwnS-j4d46vYPZ<3SntpnDR8cqiLZQor^hlGQTKT_}ZcH15(a6LkNY1TB2cdLSy01<{FD5_ia#JNJddgsDf@O<$H(DT=bTKSCZ#QX#+GLjs>`-E6Mv^0{iiZ|lfbGc7|o7Yb7<1VIp|T@7Qs8RKFoV~ff}t*`^}@;CMgUI@!hl8NU-?^)&<s4+KT)5N1%)<RU43D0U)YhzqHB5Z^R%nQwr&@Qe9HLF5moz}8xg0@zP%7qIRDo8uQXIT)whXjBM3Cyi)kYH{Kf`H&cg=U7p2sXUwc+a$Kl4;n)v8<jQ)n=kVnnUrl$WjpNWR}MU1`VW8BG`)&WBR>{aoh#+He{KmHNGmQ0o8xWqVZ%J4_2e^0AcR=5gFO6N!UhRemoDIYGFjrr0$;j$jEqP)Q-9nVj;v{E;gHJcf-lq#zCWzKkZbjME&A8l9OmUUM%x=)b_F42%iLLWS!;>LZbxHr1#gCtwE3QbR6CD>|ahLlUe3RnK~q)bK?d*d`@J_fpk;eey>r<*o;e+k)>kflCE00Fcmo^*%@7{>}>wL%kc60bQ=;$@1=}1Y|aBcptKM|VBLu0v?FX()uOa*x*45&Wckv2c)ojeGr5we3gQnPZLdM<547<eX)nnAxTEMi-+PnVA#c=_vh_o6*M)@oQ3#iMOR4GAAbh@?wzrSFW4SR^_4fPYY8t9`RhP)pxjFlE=;0~3y=x~k^{!eESsppt?kORDY@$a41hj$UpUQD@<aw^i1}k)RN1nXvLENz^UjdZ{s5Cg4IuiiXKmZ&f5Q-xbaXcPQG9XR!J=8(S6AsPANpfN|7_ksUGL#tO2m!zV41@s!09l%iIW0qH$-;#9epPy?|A5@`J(oe5Qcw%u*#=IdgcFT|;zfV|_P+R27*k$emIyQ_A+yYRNI{LbWaO`<gGwk4oL2q5QE;%u>XT=}maekXqg53se@^R(4M`Z<#Y~R>JW1c!MIIJ?+SHF%(f_F{oZ?fBKth%v9OLfRE4Rtj_aExY;gthmg*y<aX~TVwunLx&_fFAc6fE+*X6)n~9bY5>y(Fq|M`VQ!@1Yr?{t`{ud?vQ}aS>dw_^>0{4mM%|tBzR9sJ&&mPJY@|#=^1StV}y8^VVZzo)v7#Yi7%s&4+$=LFjcPiM)gCy#*i|8_x#t@eF`*q@fG})re6&=Cb<7P4IZef@}}Lv<^D2(4yR}YZDYX&V4Xd=VR_e{7j6aECc4a#KaaQA4N6THOAHxwEqv*ze0`xW3LOYu6RfD#E134ei|Sq;dh(e0~iv=<f6yn*BlB7yIG14zlMq4#`URzXM@>CL&}@InG$$H(;~iI@>e<1Feb;L346PFu$0TA0wVde=OJNl5&ZCdNHf3zlp{lmTsw-r+wkERWiPw)FC|k9Vk!V)R9sHbq@t?&g4J@PbtD-ggjse1h^Y{L14q)o+}Y{vGh+x~GWHd8lwP21oG%(VOdn8LSkmSJs@SyGAxSYc)NfNmRE{dtJe#b4%RjnqT1A}F>xRUupvD-+n?g@-b0klOT^&{@F<l*E?JmmIVgHVpSN<u^XxprW)Dy@<8#_g+4$YQ@unq}h0j$F<F?IQ1>JTYVK4}8C+tndGunrri*L1-cP>tSVew<%R{Qb@jZzoZD;I7A<><~DmI_!dY9d;P9!(K9rj++XGfEz;fray-(#9TBklaH!RlxoBPVc#y7Xkg3=V#WWuujCGhhvTmPBxb?VnCMBa12p)wE7W8n2a!<%Ljzh_xr~4NjTU6e3dNvH?CD1cl)$ejv<E>4$)_wo%|z4kP$(i{$HVu3Cl=!h7Fsr0{CANgypNLfG}5<)k3}|8XyQ;zT>-klP!u2tw8oUQi;E#(cNhJ2)*EmVU*8s1I%k@NS@TrrVZw_>!#PARlKA>DVa}lI#pm1=sSxYij7?AP=yIJ(bt%G#hjh4JX8`3VJs7=8*P;RrYyydsPW7_q6c%qwLg-cRpt3P+tI{WMEI85$G|TvEMh}RC4i<ocX^J4)+QvV~jv~dUl8?iK#s{wy>PklPB&xk!V-|Zbs~V%<ApZ$MpjdEp($CMIQ#e<(8}xUQg1A>qRX(QhQz`tIfF>{tJ76W7i-W)KAT<k5kn2h&N_6u*UIAJ_7*X=!(yBB!NX-f3mWfY{x4^U}M+V5pyPIPwaV5<#=l(OQgF8M!N(wX|avOa}nET70yl{P%l2wF`B>%ravU`2mckVK9GV7m+PA$iAY6;2yZ&_iQq}qY@yM%^>PYc!66cFcXua#DV&&J3slJwjLfe{w+jqD2oQt>7^1AgeH*^U5?ogy7GzC79{_(TWF#AL>sJE=1!Skoy#s~mbYc`XPBu%u_om$5p|gO=gUQ7h;>EmA^qv$U|fBaMJ5N}*?>wp;+%<5U=68_)LvR5xc95fZt-g|N0cJg4CZ+v>4@qOY+sjq-}{4Cp2Ewo(g_u|%kE-Ok7O4k>5@tV|j1Wo}`P;ci#nl$svD6hSthBKw>GN3T2_@H~3Dztzg`@P!5({|l<I3AbG$KKzd+ng(;S#V^U7vCI=f_7#*785#1-_kwdjU1BZ4{}Ki0vy46}XTj^5TxGwZ_$I-4YI{UUQQF;;q^xy#e-G@h<b0IgI57E6_b7eH+LgE~ej#Wc(<xcnzyn4r3fa<)iEC=q@s}^hnN|o!SSlriP>OuTQzIfTbFyaG+F<dgBfkH<P3zESP0wN<9B;93aF|$=37o9aO_CEzYDtrf(G25PGRdr`G4PU?CVF{Ogvi`wX}#kPg(oRrYmrvo7tKq4ksiDbq1qKet`e{W47*se`Rz>fEo+e!E0Vrrz)j>Ol|`th8KQm_T`}?(kIVw7>;@R#FgxMfdlW?XfdT5SkH{r&J}Hrud~DB~GS0ZW5T%PxbX6tOI$`X6`f3PYLQd8+I>6U%06gpU=lh<dB2SzfdAcqz5x)Rjt$HgjC?&NF<hVQBqWCD}de?pieSi+Chaf##xwfGhp_mN)iXFXfow*Nm6!?z}nGvkaG9xBvCPPSoWRyUq4@sgL3FH4u8>6>4+EitP39tm9<d~14^=CAJVv#%FLi?1c{UF(^#?trtnJbfkrYa2Q=$q=Wpkx+08!ZN*ks^*h*_I2L{@GZm4kBtA`_~jT8zX_~={J;8hjfK#*&~R<;m*P=$sp%k(*!fkQaoi41qw8f))jCRJq+h_6G7Q)I~S*TN2h{t3?+W{<;mWB=qz;bj?JK6121a>%%)EfPRvM3Ad#%cvM84a2E1Kye=b!Wa1C#BlsgQyK;GDpAEZAGb-f>A3r!^cR9FW%kA+F3j^*JM*sADn*l>c<2IpgK#W@y@pMlnhx$CV$+|EjLwE-LRys@<(A3nYh_)vgUdiQr=NmbFDEz9L$G!6Me#jM1=H_g0n)1J@s{%a1nDLtBJN~Y6KW4K#deH4-9mqGSJ7%8Pj+){!OD#-tdGdbXbzOWIu5}?H#lEl5RiWQleL=gX>2}Y;a1iuq}J>hk^?+<$~hiSl)O_157*p)q#C1!A%QWq><_gjRgY5WD}pT!NF9ERQ|yf`k&(a{jm)8^)WEFww~1|(NAZE1NHhXKd;AqZ1p1PJ(xU2=m81fJjTFPe{QUR)>$&m+8kO2q$c6y5S$V%%Ah9cs-?=xf;;sly8dh$3q0(_#nEy?|gH(R+4Wa}%^`Nj-P>vbPGedxLie0K(Na4;?e&6rZ#JLuLbk)gTC!KwM|bZ7h1kG~mG6I&nm3oJ%2fKmcB`+wynM-%GBX<+aKS6ck7Bl6P3NNj39Sg1Vi^Ma^lB#$WePx}L`c5bA^0-ae72Ngb-CVl4(;z4@QVBoGYx&bW9ls#|CyFYE*nCKt~R*S`<T_US94wlzv|0cdx>S)*|f^OAbC;4U%zG7u+2$jsl+_X^EYuusVz?PaSDP7};U2Q3y(?jI^5Z^Zu42}8o=iL2uCpuz2{z-RY#lO+H|&D+`X(vDh$!^`F3SW-5S>U_4tQlOD4CElWy+%r6}5?!4O!?}#sz$uu%gA|~p&xx35cgi_{Z<&CaO}vhUZ(xYj7H?`G{D`~?ReoK{DY5K*m)Lnn`~qTG&$4Cm5@n2IuO7PVzcazMdb%G<g1mvU#SXL^KGZdKP5Y!xZj(1l2zk6Gg$OvpA9F+`xer)<de}OY(XKZmB*}+~wlYz_CM*2G;YVBYX^ym#k-aqybS}F%sQD@(PLJw`ee|qZeh7;#KetfosxOi^cqn!%)5J$dDGl5ft-EQS#y<2sZ9`V8!+flwUHhi^0X_>w>(S_In;aaqXnVz)k7!d7BTdH&IN(Xn;=&j<pV#U!Yfx!njk3RO?y8<c-K-kCHnV&_hqyN4$<8$(Fpu8u<`9Nle%bET2k(4SBI1rFZowB4a`&^Gqa69~Sin&U?F`t?00+2#a_+<@+E6&i5`G;?yqJl(v<40f)^0(dfap}!+)f_eRJqj?gW4`BxJ`fztR#B)WmBp1@A6Ue73DpV(+bM3%yt1g^`7cUY)C;<t_nqU$`ji^k+A<i`3HGdnJJd964#H-pmy1`@ZnL{aQupt3C1&`jyzv#Wxl)7>{8q8Cwx@WAK};(nw(f<OpXGFEEzlSD}f;JGm7uvLV&BJ;pCst@(bWaMygzZqZA&dbhb?MdUU+*E3fa#=J#qlan`!<rmbIz#${6;z+y+qKR7Cgh5z>=LZL$Ii6bL)viQ?ca04aVT-unh;^KfFtkoCb6-L@L8r?^KtV>>-Jzp`&3|EgK0X3c(m@!S2o09Ro0cFXq(u!)ea^)c^s4z|z`75$(FRT$^XW7ohT4PZqX!<_YT%Wr9?t=VdsH^Nin&~M^<$2ZF?2*$%8M{c)6%Li{eL9j;<=z>}o?A!0cYhj)L04IE;f78yjYR)tKSvWfeXnJrtE9+b?j~T@jDAoIk6u{}LX47A$9>P06xf95n=WI3S>AmtZTx+T@Ux1<wfEpx_hr&4q;x*8m~X_Kb8%@QKiSilRrJg3ifZ8ecv=#hhO-@isn$8|8b{s`8OYRPdXEV$aJa&hei@1N&i$BpapSfsn-{^Q%BTJ!ZVc+r=J{EWX4L5)K=x<Rm1^77w9ZJLWwvrQ3Yf|Nnbw8M575uOODZSZ1qljdbh_NPvgPB#(#R|w`OtJrXnVuG4(AcH8cs_{f{ntNnF0raBLO<$!H(VJZRmuY``v-;Ob!m~(}hQbf+yNjhnh%#41~?Kp=G@xvB)kIPDa#$*9mE|GFy@_4mF7-KChU^Wqf=f20w>=pp!JKq*0NU1xk3%bX_t2mCs3#WvTfa(k(4G8pYjTN*HIXjL03HYqOvlN59}@GCL;NN0u^cXY92Z#eG?F_H_%ssF8fXp+y=<CdW2y=~*0#7Ps3H2CfIgOZP#qiM7YI3<v2v0YK98F%XKWBS@_A!lH8DxAfH$x_|F}m$0+QUv{iXLhWsQi((nh!Yd^Ta<TcaZ114@r53MKOe(a80z!@NvxkZXjIW=w$C6?gT1NT`{Ham=7AF&#Kr~4tk-+RI!=d7+&xWE}wK2}nBnj(elKU^Nm0NNe9p7N9RkV^=K*o60c;U5%0in~pC2$mTL)GOK?nPLP?-DTtJ2=^u3z}Q@lIx@%K_x+OV{kYe*O;mNU~Q}k**wT{QVrzScK#J=MWr}U&E7NcHMju!h8Qi0%oYa<Z|a}rttgtH)HX@bx>l%9Mj(=!FZKU7H<T%N3QLp5_kFrZm1)2?Q7<LP+&sEG02G-*w0QR;tKT!0W60sy@nYX|=M*4kP^9=or2Z0d0$Hk?a~qM9yrd5*_i-fjtADFkL9?ehm&h3F2$XL+NkI5LR;Gy>H47OHCt-OHKbhR}lc;hphJPuwg%q^W*D{uFTneLZ6%Tk!?7w}8WWsF#lKR81B`>;|<0BhIrGi^x8%dpvf8M8t``%k-1&vUGey{t-|09<pwFr)&s>pMS;?m95l(lsn!D(i%GGD_>CHk=Mqnl_9+%|Goo7Rc&JoZ2WZc|M&3ANv3J+y=!j{Yk>&>X5Vc|G5-ugdX6{1PO$puzI@IKQOh-`U|k(4B@v1ZbL#xTu`V@94*mes~fQ0b`p9V+A+1UZiFS2~e@Z%hUF}O%<d1u~D23Dj$OwCD><{b%pG^mCCQ|EUR#+rt>??C4mamD`ROU>z2>rE{O)4Z%O@g)b=|6m?QVX#XX3B+^I+EHxMgMvIE`5i{k6H^u-bacrHsjZ${jJtR@rZcLgkurhd5JZd_hI<F1Hq{EUH)4lQN5=!-Ax`V%FlL!Nzcz(j>FFX15P$RAEC*|*M}hm%mJc9QqnMpooLkx;O_Zc&OaSh}*lurvcdX!<AB8O=p89vmQ1Vs7LqGUSkU4R?tm^LiV>lCI~Deu3p$uDjRb>*M_D<$9~z_!^;Pggy7p92vLqXv8SV*V0=wq%S35lVmh`#x|VgSId%n?J#?*tS|2!U^g{-{NUz7R79U?H+wvRB^h<orMRQIe$<RO?-qiaPunmhhi({Q%VBo^GxzTWGA<=-l3;7`hRNusVj`_NuV>4FEicEhq*I3Dkpe8ugi_Y-K)F^8itypjAs4VdwuRU7OvDc8KHS43bvBEJ3JhQ!b9zuuOLOyj*P7OQYq2qKN5VzVIgHUVL|k)85ybyo+1$4QnhZV_LV9a5h-wHa%WbcWiIx2XoN3AYMkQDCA&2D6sAjSg$x^t~9&ELYk9OZWKsM~92q^B|&&m_QLIPVv%lQEM0JA_(f26!++tvN>6!}V!ZTMlDnM5e~7vXX+FNUSy<!aB8=pCHWdBm9V*HTH=A79Lgj?WFNm+E3Mv^0t=;>Pn(NR?XbgfH~0hxTP?UwJaHx1(gBYxgQa4?Vz(+My5)J*K5g5C2p3`0ZvIjgV4HoYg%l8Lu82MN>C30G1rCPE7RYx>N~+VhCV}=5h9tr|qmZQ5SlXIB)sBB=39C)glCW&vmY@f!iR}n?iCMHI4G5@a9fb$=^J&oD_=kSvu$ih*^&ZiltC_BwYpx1w(H_WI+12u>;6&xdXcUSdCctM-^!`XCsumIetzwN?&BfGGSgTqhsu@3-mBLud#GM<59Iiyqa4-Cu1Q_E*X>#a1VPm2oae=*FN_4-Ef&vxvb6og`Y5&lga{_kGJ361e@+n)Lu%t8|g+!*d*PZoO&@SwXzBHqPpv|Vy^8%cG799{VZ1E19GjDd<XJhQ&2<^E|JaVFdq;LyT2t|q)q5DHf(bAs77YjKv^l3O;l46`$SBR(9`s20$;-IsM8#j>1%;F0kEVtisl45m;|O;rzP-h+tR0}P(7SMXq;|H!A-Iq0Gbi^S>-IRKc$4(n)*Pf&7H9=?+$9x0xw;JPNfvnXhuJ(QMO2|Jt)-BsQf>PKBunVpm9k+=6ZR1sLlGC3ZLh#L5ago9pFV09L89HVu^aT=YGkRb)PgNnugITt71-y8HdQ!xowu0S5@-7ZB~v|MLR<X!ch*V(Wj$?n^nEsAc>pqrCDcFVeE1Y%Y;mk!>LxekV{O<T-%ErH=S(o1~A?m_b@PFFowhdY}9CknbU^j`%D{ULYHGfP3AjO=olY^twhTR2myJJaQ-D{L(;Pb#2RPPIdZFf9jw6>Anxk}ac4Y$<KbU%5i{qcVu&h+1e!*>WoIw~CX<K%%f`NoS2Z$AX_}NtZe`s}kN;{0Fz^fc?+%s&P=IaIT&ze{voSArFVc?NVQhv{n6tw;XRb_XUg|!EYI%LB&`fn6M`Vi9k{+!^N{ivtC2KAsNEx!;f*ep$MH4M+Yh&r80Hm3qwz4ZzTq%I!TtTS!BtVpLqmZUKGSrega?8uq3S?aQkQlHA*ZY4%q{;Ayma7Rh-b2KG+9x-u%LkQ;q9HmIEoR=}6mZLClaN}D5<pAkZ5HVRw(0LNF>9`8H4yP{ntcTMZ8iFE7#lmP8qYybz^R66a3UVaefi<p$BcSeMfgo*0T~Y97d^lkTE_ML^uPz>t42UQYM~`op2}Z#FEP#TrYzoh4Qb7t{ao?wLkVmy&^QlS7aQ$8W?{379*}VVJ{$FHn=HG30qhiTZjS0t8LVkK`#TPWD}J$vS*Ylwh{W?NTR0|^OQ^yvH@l?8`p6c#vNyiVgU}>#Vz-wl4ZPu<#k&ahzhJ!K>y9A6Kb0c67fH$B2<FN<#h(g!TZO00J{GElJ-*jR!5O*-ezH~4RB!Iv&mNI4?#s5R>eqWvto|WDRs0?#M8fuuPXDJ*997W~mhkDv-o0y*kyZJD;lTYxr85UG!=UQ@8dI-R_|*un1gvB8CpfNOrc2VVagtu~P9BTxYZ#dW0lM1XjY5m;BM1>Zd}_tL=D1i4^});PW0M!Qc^vQ^2$2)t1JAt_tJ}m~Eh+P^OsEWR-pE~0%*4!CKJhsw^Z)u4;}Mv;IM~wFF_qqn)!9&422)@7Y73nt+5w!*zkQPzp;%>`kL1h^mot?7nNLUEwM(HN0j$hoJVK}N<1<7-Higu7{c0QE&W1szurV*TruSK%W(1gMO&di4ONz5$M{dn0zV&wC<yy23bJ8)TptVRi_~jUxvfzsSJ2$%NDNsd*gle8g(Xz?Vg-+mV6b`pQQx-wQlT1lp(6a+ej^?cizFt|R<aE~<2tqGd4<>yjHD+?~l#Oz7NkxE11?plojH^dILaj?{)0aP;iQWv$!&`hWi}mdnn2!>i55`;B4ihtbFh6~=|H0R(9wIC05Ox<kYu8uZFDi(|M;l0T(zVpd^1fICmVa(jz(m@pe&0y==yS(-jn2$5NJN~*yK^;^m10s>ZsW1T4?`>a4DME*A+U&!<ys%-9Zn=(-<d>5@dKf2paBh!CTErfY+)DPcOri8fy)JV{36LdVsh0V4;^`mCoz<XIunkOiE36u&IEMP2H8r4oY)14p6CZbO!&dj`I;<KJ>!q4Wo!+R?=8x~x<h>}4M%pfFr^VBQ$$i8nc?sRI60r0w8zJU9B}UgmCUCTF4(Iq@1*!=Mc%l6^uR!$$dz#k2~wCd32=m@2WUs#j>kc}$T`%OP>=#}7!fa1jfXizS;NkIn<ELRqH$nTtE)ctbe4-^uu@uo(6cRXos3?q?BBRRlI>PLOb*3^`F!GSytrjq-1ihqGe&FuTnQ+{2c?=wAG=pQhLQRTVf^yY%(*Cwb=s46_||cx&xJX$9!#1KwBG*QtoYxK6g^dyp;Vk>2<&OHwQt-VwXmO#i1?wmi@jJ)=(A;zhDotw9Zh>te|ryMi>TXoTT~e9=PZzQY!w|5N}&`HRv!g(G9e>w8igM+kK`si<&-GFKoK7e?M3d&4?iBu@T?1|j4`|-erN~MzDoCi*?`F#o4yQN#g0W}oB*Q(CAsub0w$D~8rwOHwpNRaI@m^ecjwFrWui1mnw6Fi3UgiAD27B4W)lN9th+{Mc6N}^iZ1BdI<f~~WMR78N1K(2;MuUC0S)5>L6P{7I^?fBk)qkUQHhWW5daf^BH@tBw%)!UZttW^j$=0zo()XzK=nG~nd%2|I#s|G6^H!03b5{suLf}mIEGS~rP20+z6lCo;o0OCtoWI{RyiR}&7@-mu?+T*{n~xSQ)f_&eJDxR8o;afq5Jy))0Lnz-Oe5BB^}Y)O@0Rv4(mrCb`?afbRmI$m9p+JvVuDVSylY;5}aIUay(N}4?9Zstn(3F7~G_2JqfuI4vIYDP8+_}z$$HJHnDAzUC_Z$SPJb+VJ!ABD~@X#Tc)J*k;Tt(dyrL$g(zlC{FdPUup`6R#3;WZB6&>XOp;7S&C#UmNXA5HA7#}Yb7FSO-f|5eMeP>!h5>n@eURtax7|8hFJW%YT!pim`Q8J3_=`OGW|DXFJ>RY79zq|@hpC)l)8L7!QU+#EWp(7AHZlEh3T}G2w+UUSDOoRH$&&POW=nO?^z)fOo`LpH%s?@jv-&)3K)XZ=M<p{Ef-Gu>=GFDQE(v3zPl4y+nIr!7KwnL;H<z63o8xhn^3R$4@)9{8o#VxuftYZAx^SqjJIUuv{}}>n5YO&RUIKHwui5&)<hVN@p0G9pkf6L%|2_j1W&gLx=Oqdlw29O|pHClfI*cc_zEMy*wUf0u7DlHx+i^ZA{OHLras3tlflNdukBOUk;HG5-c0#f>rRrl?((A42BBNt!1&uHdl;0!N7&x`Vv_em@n1&XD7LpX^DJe%(7a3I$q%Y{^XwOh|z++`ZPUnZE*;or?ph8XABUyTw0`q^q&TZ=E*B!?v^-;##1-$X}S=|(J&M6>`^Qsrb{5R-fE*4yc3p>1`HYDOSH{}Da%HXI>NObl9UR$*e=8fS{IpgimV8Mx%ggTPR;Shh75VID02QxjTD^$c$jJTdd*)57I5cEXK40P*CMB1R;NF|Y-G1y8jmWY6N_&*jvx)|YTat&0FZ@v~pXT`z5@kz7#x$r0_8}Z84u-Z-E1*I})&z+={dWszC`Gz_~s#ADPy5#UQ1*eQ&!j4e-oHXh3=`vNO2e2+tfsCKbz7mR=f6{cs7u0?mbD=?C!tMzm25WrN$h5yxdOe}MpD5hV(#V5(cdVXPdcR6$(T@jZ87z_KE8~F2-@@fF`R$P#N3Hi?J2L9%)jhHtn&IN~fTe4GmkSMP(_=iW_{j9rFUL4qgf_Tj*s<KIWOt$#Xs(c@jzL$jLUj+yu*R^93gu)!^fmmB91j6lNoi8?Cjx^wxI%%z0d=#Yt|MOFIiqfQa=MuZ#Dq+#eoIQB!25~*qj>ZT77(^ttuSbCv;AFwtJgb-6{-67>X8e4^+bXX|G^c>ub%Tbv=>(RUp=QNhXtDZ(j$+~C37+WMZv+R1++G+)W@l~$qK{=^5NwP9xo$_TP07qQ-1@Ke{AhkZIVGFBK-0{<KuXLjix`^LZoXV>bj+pHa51Z#1+=AR3{K#fF;U=!5|4q4zL6wT%>`j#Bt^c{lukk>JU$U6R8rO`G&BOmU~@e2s$#NS0RbAhvnP4t}BFrT7QJgK4QEO%wFX_E&B@Abef*J0_}qy&5meVhQwodT0!gev>KY9f!sKNATz2)FqM~wl(aotm+iPNkLdH|xIO5Q+jB%MD(oAp3>^L-GDcsZ7c~I?X7r=GNZoT9PlcGPFjpT+vML9MGBFLM(A+!<H#jhIUJ$TT^110bZMdXiDwK~LPMwDftUSE%A>cbrJ;CWhUvf_+lR9P}Bo(l~4AO&esdM|MIbK64l*FEMS~Y-nk7|cpD$z@Hnt}Xig~d>%<{$|=5~$xJq6GT%Qfmyf`7w5Qks@98E(-l2Lq#VKz%mo?2dT9@vD}H6E@{h?NxPSK>k3yi&^o68erR+1Q}WW*ImtSr1NYW3iO``t(XtH;QW01EW#+7cUiY#wRxsqhl6c6gTIL<5kmxnUu_bAo8FM92lmtW-{K+8;Bx^hqBrL5;UGT$tu8J`BEKjT^TF;D)UY&XZ6oO&nqVj*dIRR#@GMjcm7e^+1aRZilx4TVjC*E~Gxnh?+Nj)$^G#n?ZPidxsB<@ddeP0N*Fj+VNT88?3l`~XD->?Q{pm0F42hlPM)DY>I(nxwJ@nieUdP|_+d=B|>@OU}vSrK3_G!CWq7)msO0d%M}XUv9QE?6Rx96FO1n!MMalck$(3^78@m%aN`65#7Z)5?V>${vNQHr0-EQ6Ec=81kUAi=1>AZ0{pzfWTyPwXzoEz`IbdJFG1~7p^dE_uBw?)F*u((j*eDb~q8lXgoZxaOLIlBdGBBk|Q=poX)6z{TLzP=x3Bw9%kieFL)Ac9>mPRI{_kI7~;P!AEP>HH{?Toj0wsawyvtJb7y2;>l^Po55#1A3--|ksjwZq^gG2Q_%^*KN_=5E#Br<yA}>i0KyVgdgEy<B39Fz5<!jQa-roG1%rIOw_!4qMhAzUgO&x?MoM=<%c5<vr>+O5q=Y90%H))(!sjz(v9?^52H1?Qg>TzR`c4$4?66)w~H3}nAB{F~zY-~X(9#fYZKtz>w@2i1GRemik%iqx*qtBu!a_c)|JcmtOmF^#)N^KNM#&8QkLlB7ETV)=NWyGw@&r~(rvEs7M%7{^7W0J^Tfj7e(`n_k?hdSD7uQgWFcybVG>d`US;Y6)`s>*xX>ZK->Wb)Wg`U>CTt0{t;ua6|d*n2HCzZI5I&_|sbe*mt45T7{l-W#HrPks)ta2dte1a`1K=m9D85GPdUyI0PKw2C5d@bsBEG#l*F77<io8SY(=+cCQvlPE07bOT8anRvrq_8Gnj&*ZxtC2v!^?6E`gRgHW2rVYMX=j6H0q%+q;KsXAQr`jZdz~(U8TYloNV)zIr7-s9<SEmyHdlcaf3~l=$`Yx^8Y5mkf$P_)&*&39rB|y7!kLU=xlZBcEKtZmfX$<uql;_iV+^aGsytsPXY6FoWRU!6t4Js~rtxEhJFS|Mp^^fXZE^uQ(rP5gU2T?|9XTrLYnfgU<)>-f`v$E68ecV)iP~e(n;D~gJ<C$55kX_;D^RE#()A7|Q?ns*Aky>Csui;~I`<#4*kz)j(K4;5x{NeA?LV49o+v>J3O9zbmR>0<fnD^)faq|yRuxqUvRtd3+WkbK>rWZ6WekwrW=cjnG-0mPR$+4ho;yA18MJQ}yBdY=|*gZ%Jzm8dCfkd^Y{O}<{K|YabDiJUp4?5UMbj!MjY!QXPjlilTa_Nk-p0rgDD-o$~EHcP6jez<$f?};-*Z4@ft4xbwRw?&`m&sJDDPXC=(v{pUTt8si$wLlDVFyeHdwCnDk~ZXKhrQkLY?g}GwR09KvbjG^ukZ2Z!iZkyVL&E*jfHgR89&yIsI2i)WK#_IwiARezk$??h-07RF7vq%r5!ezg$FH>5#)X<q04K6^Z;tTplAs6?y9_Y&))>8V)#^$@$AG-P1`^2hGDKGMoSY6;?B;`qrHD98>Vhvnd_nRDyo*d+M^C`^}3iCG&wu5dBE*17?mWTqauPrlqvjsg*hP+S@;Xs5p}`QO!0j&!@4^I4m1q}A5NgrF?z>w;P9~NSFrvFOM#a{ss@N#$ImF;VhW0UNgpGlG<2IYHY_cVN<XyHGWaIarK%bBse<Z~lt5TdBHs*F|L<=CkGOeoVHpVNZFI`-IWw{`lSyc&9ZdMeFw`PU3-)9vYiJbP1HO%}dy59e8Vq3~<rqGm(_tI2=lwdyM6|hGIqIp&@xhs1g?C-$N}(v)4rr?ZkM}^YFq{sF-Qy4@4-sP-b<p|R_@<Fx+TX(=-cr&Kaat^xip80yR!SSFVj5>#Uidr|q71Hc0Gfn?WKGopRO{Lno74eLb2ZOT2k0=YlR=lii+sw)j*F2dG-F+H#+4|d*hdT&G{X&&BZHi5u(!T%0As0+nuIaq(*}-_6rhbsoTtXy^BcARq|JF>YS-C#Z;YU@I5<i;|Ka3x6#XwlIJO{(lKTKs9hAibiGWJ|xdpXty(KgQ#V^oVd-DDjS``rpF06bIlW}Y_YdYyGvh?(&p#n@6UX=*pT1|mopDF{#h4RusC*qa_y@cCO`_6OyZdrKf*=cu?&v#;$+u{EIg>~yBRY5s=BB1O)_eAhR1g&t9FawtdXi`ysd4{WRL?p9mk2wSW@J)7b$GIn_blpTh2MV_J6D3DU<<W6xZ)(Ps$5I9a`HVVZnMWB;GUE^kKT|#)1{{3ofh5?rNa&m5utJcdGmXH%g93KLr8>z{$vIXCW~iG{7ct7<GqO4Og%jbk6GD+c$jw=53M-fG&`k9Xb4`X{UavCR%1@kWw=#0SHjQwwmi{D|Pd;O~vbY;;nQ$jAaIb6&1Rz0zQ1<*-Bsk`;Hdrg|Xh@P?SnJ!Cn<-javif6YE&->X5g(VW$6RIYm(1cpInaG=Zn;5}A!Z%Ke;GnW7t?<_N?`gz`NO58wMognrOL8T$2?<dZRTU&A00MtE~SQXU_Z|EGSw{jZePo6yrsAc5Z7}X5v;rRhXE|Dr~YnT!qY*u!24OS&4CRFpu|~nbRuCPHFpHpszY@#f{&fW!9y&$pVM&pp`haC{Y{Z&CcF4{6bT}sCB(Dfl|W?U4jCtjWAJ{Ji)_S@vy2$fpmP$r|5T~;-tW_DyOjs$OTMVVvMRC3k0ByNjh~DmH<9;kQELBK3Oh`-*|E(0B}^AE6L4T=u5A(ThAxWL4KY*S5>laklqqWNFekw~weg^x0GBW}q{`jYKY7<<uU1*OV8;h)uoie3cl+k&dK2Kutu%%#E~KjRR>Jr*+Zt>%(v$Qw3u2pu8|jM?HDX{@z$Xo%3N_Kw3%9hd28&*4(f8TnxsB*n={n6mgqJ!Pr2Qb?IP&g|OT{D?m>L!;2Lm_2>sj#4epTkpgrbHF3r0bI-f|*!n25S>YP2Uvr5}7mmknRTtC7la^eZSRT4aEu1gtRYe6V6cjp>X*mzm5F%t5n9y2#*VX5ac;D@s=DvUiAntV*x0HGYAcjzvpa(Zha&Kks;Pfkdtrm2Pe34Ch`~QUEJQ&F0G_QBNz{`8wCB6**}LfOcOoMohT}I$(=iR?jBIvPN^PorT72qErgm_{yy$W@zcHLPbWvhFjYH*>zj*YG69>R!Yq&Aq#YeyubVyTlyE~SQ79SxBc(tBuT@?C;$P`W+;Ue7^@-R&8`^9E@0L_p@7Y0Gi;ntrT(lzEg#51bijpzuJ7WsY~+oSRa$hECWb*Yz^rlsWok|23V)HzrhTVU6>Kqc$+^NVTv!NF`%0Dd(&bbkDkTTNkliJ2wyr1JBnks@*}ucorvG)&Md0%+CuT<n{BIGK*vy>)E(VN-fRNO&|8)$Cp&3|k?Dd}OW(`W?Y&>ACxAu9}5{4D18ralNOhG=&4q~Pj_-5f>C8XNG+UO!MbmnT^5F_u0-C(Ik1MvjX>g6Kx6W%Vw%@VqWbKxoj^Yeclgu@I$k*&k|JI9^Dy&A59Fd=k45=-Kh#rp6;cJ2u<Odf0D!mbh_u5bYfzNE#_g?9{i!Ol+=O$#&P|9n4+tZ&5sC8_3m&VXn8qhqms`txA_AD(_7O6Jvu82U3E(68z~xy=)YD3tAIYd;dCOgBVlN6(FJ+F-ZWOf{l79t3T)`T8MFf~~B}Syvr*!S3<*L3(%JfbB&#vdAnastMjWC|<6{RJmErzyka(1NbVK%rqQxAcntPj-$~%5P=eyu`0ydeU5a)$|E<qmVX4Wk?3VkzUT{Z7{B5DtNND(g(fktc96+|!c=1iyA5%jpu~$Vgd#(jrj39iUTg{I*!!fs*j~8HU2rgwu&~jhgs&T==JP3L7>&`Qs*7zQWEb(wl-0+`0buN++P5ZDGlBpHE*b<F=+pAGalurSr?;$HtC?rkC#I*q9vu&n(TliOrfeye6~5mT5|kt>ZkbdBcmm0)l;!9lg@Z=MmC5Q*y^q~(PxPkAwjvyB1a4%um@tzp)L#7j_%b;9qi9VXCy`5);xx(?hsm9w5NPehyT1GQy?GT0$20OW<PUqnmHPF^axi3d_KjnGfX}kb*5Cd?YP9Hv;R;4$lg@!7;tNZBS0$0u59&2cB&P_@HZtk7+43?Cv=5@el7~eruW7=@O87epicw@DS@ZsBmeqR>2|B5eW?CuK@Z+r~nbSo<ag?TZIUMvVZ10p?sf>l}!Z<Y+b?PrqdEST1j}oYiLkzS(G_1MN1k0k-t_}V4TvbY39~a?a-aISgIYZ%j7dZo>z+ioA(YlrH{$+SuTD+*ix!{q+N$0jt-C!?jj&s;Y*@bT?HoXF5QVZJNzf7~0Z-QG>i)TVN^dABR8jk9D2Vt8TgyEqi@IW<BrUqG({|>U%FlH7Yz-NwTmCU!ovS(ciC4k<*eZm|~y|zM?U@T&FCs^s+WT2HEdqZ#094_eS4BJO_hEZ%UjP-xg8)W`zz9Dw}GW$w*0LvGS5%K`91b-PEupG2FQn%kvk~|52OI?N6=S(gli6Q&qLY^0_zoZOOnU8uEBV@N$x+Ggh6-N}0PU%>1COPus_czo#Nawt|a7dK|;zHu%Mo^12oagk9Wu{wR>d9%Uu|ibd^X5_7EwtW1qjfaWV0UK+G2>#3tG)}K{dZ~jzZQ57Fdlh;HLiP+oRQfVm!%&$a*yqfEEgnDGf-tnPP4L^<odgzex9C}l$N>@XenrhCG!BG1hqJ@I<$Wlckv-HdhoVL4689VU2h2WWwd&1cHOdc8nOLY+00|gy&zu!3ESK%@P^HUrB$u;Y@{^kG$z&G2O`)!Auk$V$&eZ;7Y;Gj=92Me$ssmy3Fz9_KbC7!6$!wajx!DOl&LdJuCuTr`{fYo+wD&dXZCSuQC6v;Ac+%-FK1sK{o+Q5n)<ij=doI`gHCs0^e0=qWhUf+!=un}Z4sKhOtd6}8LWgb&Nho#SfnbA*o$-*Qy37))7V?tBgw@&JY5^b#@ifzSh)zikQ%la*kw2DE>;*fQ;MVBZh3w(s9|$A^>{?=AuYP)<dIqPJXPV_QUN3&N$_oi(z<DC2()!CGT~1Ad>7p<$3NQEy<`n5pbpx1EicU-Gwo=Si-aMx6Y+vfJ()5=j3Q<<K{(Pw&V#ql+!x-W<f41pVS=*{`~H;=^JDgXD~ndC<l)7P>H`4U4>iCZ$FWf4MIZ^HpII|0K#tnlvOj}io>?_HMF5c^2g%tFhr2Faxb%hl-RAWYBX8Wtf%E!#rT8N#IKqh132Egh!C;qB<4+|1DMc!}4MD_+T>)0?(OP$Yxlq@@Xn<C}ij4^d7;7=((Q;lF`)r^ayR!>^lhA=2xcU4<rdYguajMDH$TXXwX!!&oVXYiJ6$8TXQp=*tdM0sk+(UG7;Jijs24@ZN_7+3E%GksVewWKXIOVB>X8d#&BZ#0L^hZ0#*F<QG#Hv#W*{hv59v>fy^o~x9qI2fgAnJYOVX}OFb@tLFSI`!{&=TDBP)UYhfFum?<?*#@dV3H^w3rFo;O&cL;Pb+68@4h1Hga^%PJz`XR>^4Af}xNJ^An9<gAJ0<YjU`LUny}#YH$4{Wd_?|EutqXHA;Pc0vw5J?M4(dtsWtH0IK5H!Txk3V+H6FMO9@*UXwj)OQ9if(!~!-zHJS24iokoDy`^98?{<p$-Mx0lvQ<SaU~d!RMu9xQx^s~E!bHY4Xlbg?rDryhlXL2S#=tZWUQ&6G64pt4=~l0d9M<Axm)gDnO&)kpTWq-g5$lwTgzSL%h)oUzw$MTkSsKok>tI})=U|X*P-Z{C#R_B?_DaMF2oG63a~MSgGZr<FWoe)$j;VecP{j{L0PiX@YM(vpg^*=Zm4v<qLv@48j@-a1@`?PC2^r?mo0D<AXy((gXBE#CEDcqi+@>)gF`?F7Sb|8+!=3AT0TRrG1S<H#-hAz@tbXeUM3g!NA>;Th_LJJJjb1a{<Uu9oqdOR9i^i;RRac5#U3FdtVt?8EO`hLtX^>n6oMTd;Ijuxn1G^<4Z6Wce>OniXEEEw#${7m&dP3{ux3Dm;voX!KS@{ulo&9K@an{cfRGkKr@>yDr5+Ia0ALHMuUaVxQpOz-CTUZ#FnijM#jh}SG;%yG3<{Lg;@2f#j|RaW31}U0khT4q8}|6l-x$HWg+Qe1jzOs80&V2*A%{>EvOQn~$(Ct}5gmwMPi7q9&`e`1_)%s|buFHj{o|6-GTOtY6)L*L&8w4oi<V~TCYWbtm$iL;e)er|&x2wSjAo2DdY$Sh1%+>y%V`&}A~yHa`A+t@@KA+`L75-#GNxV80I&FWgoPVKMERs#g&k$;#9;nNo52;%lX8=+PqhY9!w~Sb5hkTJ&%L9+Mo1x>Ju#sP75Ll)?sI6OP)?0>Z6XOOD@NlPyW`RW6ow5H07q!pIN&x0{(?vq5i)TEKa+`WE#g&QS$BM54}|?v2u(_=t?CPFBUXkkkP=&(H^nKO&2=^>OhL-%Z*8NSM%~+I7s@Jde9hfuZM13DgU&dVG28e#wVnm>`A1K_u5r06`68NiyyF$z%IjX0=|SS<&ZEIwrK16viz+giM;q(^M-9b#X_WF=*=IvJ6Uqq9SzE7bf>rcC3vZL%PzJUY#O#82!3^&S?$)beh-<9Rt8c#n_H+x2nuA{kgW2+$Ib6TAoa$VAz&3X~pKHf|@91YJB?N29Tk6^QoxO!mh`fP7AQFXdK1ru|Vq_6%wl8j+KyUl(c89Uf8?X%AcJ&e73CQA5^HGE!G*yoW5_{JerO}cADH8R*YRDt?jSO*@bguiKZ=@<m&68s)=RAVKl0%K6s3nm%7e60z=k+nYd=5DoyoE$C_0tFm@jjllp<hRU3&T^i6DP5W*}v=`gHrFYTjf|SW>bYuC%KDqOrfI5GBpSC(&>fEk8kupOTDtcgdK<YVr1agiAuKQP?_pfWtNKIbi|K+DJ8k19Rk)kMrX^YyU8AkFyVRxaRx+z-WgTqGx_caE4h<+RD9t8M*hM%;B?#uR0@>KfSFgPsuoP)dS4SYc+?v=&8<L$`i@d~v0-hG{#Dxu64~85C0};v?EnpoF@|%DajO8a0J8wz(3&pade&v_z>P`{lhM6XKiFM)GUY0x&j>B_ce_SuwmYR<1$qEf^UKWc2uNDGa4T+(d)4bIWKI{PJ<7Qt`JH!u0LY<GHIPxpYvV@Tvuap`2(|KDvs&BOx;<g^i=~{Xr!fy^@lfcY*o01B*N)cmomp`l=ee-DFS5KUOgthn$RQOtKA~R{T;q_SId`<;)mL*=GJ2|KK_v0EZSt?>dfj!qAxxc7hkF&@3l+ag!su7$UJ{baQTg^tnxr{{m@spX1NFf%QX=ggu*iU<6Pw@i=}+kr+h)E@IRkQXKO_@bWy|k6%?>ZCKeq!rRYplEiYWXfJ*jO=St+U3V;cWfAQ|dPYe_Hx!361Dy;!lzCH8juzyBE^qbyKxT|znpbPVX2Z2YR<=N;+kjZQ`?$#X`g|5Sd3EqFv>0eFE2AOWuLF%*&}s(QCfjGsfVI3EE{>G@Xoe840oSJ$}~5)P-#D$-NhyvCR{?pVT0`ILm9XYzPHk1LfXJ%^O|9M-+^y5oD-Sx$V_r;0%fax9c<!D->VIF^K$->dQ}p0%rdp!OWH#t*L#-0%l(K2yRg`&rOKVhCFB9su6Nkj`g>m&BmM&!eal3wn6;rwh3rU3Z^B$hu;sm16UQeCsd&nMM!N$%w>>4<JUsJKDAlZg2}Z;5cR$l~}k0s`VyI3I`L@Stl!9gf&c1_Kd;Y!Nv<2aN?f-VqzHAgz9{Ki!oti%q+8+%&f#rOk+1P1^xLHW3eprK(o;=84Qi`Gr7@BOkE+`AbcEXzRHQ|4b42gU>Q0iniwmkR&$9bBv7}Sf9hh>NY8!~v6`Va!!~as(hEq#Ff6kb(@7o>XvE|F_9eE4w#0PA&>Q=<vu+U7UgpUOPDG@H#)cZ*j2k7W4lzx3xuV7v6k|{Mx0qD0s1k*P5Mg<Kpg4)8yhK>aX=y<N?p==B$bZQ`Vy{YxDyf5Gq)5hQ;&TuJm0%wJN{C*dkoaYwF6WI!WFRh~<V2#n;V~?)eOJ#xvY&^|WQb6~5U0SaXT0BgRitg-uo-gsl(2ox>ot<c4g?Z3io;rB;3wwQ<{?X})=p_*0@M>CoJHueC3bWLX?Qf4RPqNaALd$Dc7+}nM#JH;=&X+XKRGBoJZ_S_K{E214B-8zH{F^qW(-3kuNL1ip00@sjY>ySj_O80rzj?(pYSpUvf()mm0FG~WctH^7aZ!Vn^~b@u`+^9R?!*>P>oGhg5+InI0jA|Br3r=FQ1OYHs^#25ybq(CM5)Wt79UA>Jk^U0Q6m!FLK%fAbM`NYOE*94^Sb1Ni2EOddTp!e=QLW0F>FljerJ2^Hs)Vc!!X%^>RW@BVJ8++i(B~nLE0;FxNz&!MsDXl`w4NI5gsLkGXT2<GH0B24-;za*TB5bIeai_%3q^plw_Af(K?Tf?&iY8!4_H1oJaRZXMyQ1e=>eWzNEuajHzPD>1qqNh`}q!j3S)dKy}t@NHO#s0@!(o2;ssYj!+ps|ETb-uXE$lG8)&J*oimrHUU+xlYIzxSOvNlpLuOj`osn#u%_w-$!}0gm5vkD6R=&>tU!qb<m1v4Q2qmfN0r}6uo{GdU;?K`g*+kGFb<I@I9<ODG*hvl>MxypKC(ekxTW!tRGK?0{6}nd?3h+B?Hk=KCJ2SUS@`e22|v2Wlo$*C#=&+PN&YP58#isozO60dKbwcv)kwY2If_)o0M&ORrttBDA08&Jc7{uz(<oB{^OPr^qJBAtySTMLl3W!^h2`j5Oh5au|o-%kd$<cK+3y|`Hiw(_SpUoa;j3Kj>sw9Bo~3n)b4lnP2Dl!@IXIm@K&*~rZzVTfGPM-PZuiwz%`pgdfrDoNKqPpmQ#z9f5Uf_i@g$HTC>UM{2r7gLg5oQ%ahZGa$~OmP*$FU&dVs))DYh_tb;0eh*jIM3;{u=nH3zXqLj8kFev&gD1c{f!Gp~OwD#T_12%I066{t>t+lsjXb)C3k6fp>JN`4S;wR%xxp~8-rkoa<0U}$bjHuh2j(bnra=s?0^598~Z@N>XLX)89>ovIF58n`#$7}&IX$uWgjwdZHffBpc73o+Xj<r%krw2x$R4A(ZSfFOUB&_9@8V;EOk>N8~aUufI<5MTO14L$9itdCGZ@fs4u4*h=jJEgMH2wjdM(B*#cW`p!=#T!>ptF+2ja3O2wurv#pbMwiA7b7RG~`B~hV!mT6Be+zV8rH(4JE)inBahu_8&<f$As#9!_4%krSAvy_cEL-FbJM3pDaXhB98#PS!$ZY<+(L60JdObVMOWXm~cnTZWzPkgiIkuu=gGu^SYPBSTL6FK^oQ7Dy2@bHiv&|g*V=6aaAvUW18*-P?0#??bI=o##CBWYM?irtX@jm3W<suT05D>UF7k~>zxHO&|7wOWEN>w_l=qior}RUh^4FGR+A7URCf3)@;qGR5xeg$ODn@cP-)BcL(*oe4H5a!T)Wcle-D7wZNO;ilT{%Z)w(nDt}6e>96(s3%-QIK$<2}b#qSJn-S$Vwbl6RS_86oDKMlL<><7N4`-B^V-&~tHN8@<t@~KZMbizx=#CxJ;Q7O&qbe-hYQfPk7+yUu+Ocet9PRbPpPL#7b$2rH68A_4<FL>^VOiDy*f(J(m5x$9{CgX2{L(ch2I+q%oqWvJavs_1efRZK69@i6O-AxX&+y{jX7ZbBiSsA=qg1vA9GqS98&K$A}+rb(pq2gjPAvMNiIRb~wIJ(ieVG8sZIg!M8GxX(w+b;L993baeGB)S`ay0w`LuHG+|HSdt^$XdU3=cl*l}rv?3s89gOO|*XHWG?PxE8#kO6VQOs}h&SWjSRFcHhsuSFFq;&~&YIxzH|1`g-_-se7c2zt||y+^ks0@H@yP%>xXD3&sFB4s+N-R3!{;ORp_)!bOY$Y_Q?%BZW+a9xqy>z$yull7qK$LP@wr34JLrk<MUx6#gg31tnk7<-ig>)u^BDb_h(Rs#6NEqAEg6m-m44&$g>g0HMjm7JMDPAB#UwqH;qbUGM{A0s8bLMS#Gtwob^`QFXSx1N4`5;LlMe61cTYbzXC$#dP8H)PW&{DIw>TZfNl4z58D#6wo=~?&=!jt}QXWx~P6#2e`xDDJdbf-U{iipWy8R>rF!-4NO{q{i*#NEHQ5)Kt*jsF8~Obk3*S#LjrI}5{llF#1<{Hv7HH=1O#JI)Y=~fh>VctKJWu%HjF&AR-|gM!p9?4t%?5>&+BeZ^*?0}NoZUr5-yMr&i*3eZdD2Qgc!&LLBM6Bw@!L7uVJhr-&hMr+6yJu2?9l6Td0^k3<0SX3m=1G+gEY`SGlyej>fc0VA%Kto(jehR&D;6+!UAPT(>Jz7}EVVK-e%&$DzN|cn@ySKDraHH%mgT@BAaGO0y>DmE*k)pmrn9P&D&EO>>1md*-h0VzU2IcT+$vo0M021)Rp*uk&|7Z+fyrEm>HCI>B1Fv>KnR4|ZRnx4y+Z#3`%2hkoUqe^a2!sLm7r^M?762Y<ye1G7Su=U1-ta30HfjsQ(S#;}VI?F$HjRh!6-mhb5kd6o`nGyrtKT?VeFX$_1Ld^4wJfbBYwZoBPyj?<5nvE@%m?g9N!7)9f+a`nwSF_%q&JIWSJ_bD0J0Aplh7qGTgsD0@=)a>xzhEF+zTd}-B+d7pSCIW*oM(6|o>G&pJ%m91}z#c+?o71IeIf;)9Lf+Xp-w9{D(-;6LHWOxpoBzp?NfJi%R-zEA*c_ssO#7?7^HEJ!DEeW5e!<GDOy;RswOj9o0yx*A?`Ae57t;tnYt7sv-~Op3rSY63F|va?>1sj%Suso2sX3HN?TpV}Qw*3@+_Wt>xRbip&QkkyE8r0oQZU@5v<QmXfuUXhraUFFwY;tTi)Ka4_i%<0(U{L)G$WD0{3K^V=YL+ugPZ0}tSpu=Q+^2|m^Txd;!xL*DWGTPPu0r&mlpxLKSV7`S%ku~XKp22mVgW_kS0c=Q$kS=fke2^eesjgI(fEJ=5Y;nhFF@guDp4rV9A9|$?3SKe~bP6#b%eY(N^mX9<E&$NXLTPKKVVV(2jW)HaQ9qPhoj9igSaKkDttDZo-D(&Zr`Jw!UJU0YAef8MKEgp@!d0C3zWep@uqvtD@zlB``jfP+w#613$)xNW{Ipj!B}sE2D!NHC`}~50)v5JTbGUk?8H7T^?;TG0|b%vYlCYWeNa&yuw`~kcfjjy@QpV2~zU;Vb&H`YR&plQW;NXNBGvNpQCQWq$Q7V9MhO$VEQbV0_O4$PZAOd*oJ_hxMJ6Q)Eqv5At2<qYA#0`N@b#*^FZ`5?ud}l{$t2a5S4lrZi(h@73`!F3&WDCCR~!4TaoyE(KeZR515UF_BD<xTVihHOZ-4xci8wo%Mo%mN<p%~h=M}13~ZQ}v}h3LrBu^NTsOi+>zI#tJ|VH+LOjO{Y75T5OX*oF>uE!=L`Vh~EPONik)EdKlcvWvfR=a0n66EW0$%JWXlYqnL@0^FIbg2%*j1-kEUu8TLwQl`ReK%mr4<`qj>Fl>?gAlwex`NyQd8Y3K7w#1dm#pLU=;(fId8hyJn3+0eZ<ys&%vWXMI%(a3R3=zW*aFu4G@@EQNmT#q%37*g2_dqj`GF~2R&q%uw|{I7F13!3dZ@nO8j4eC50I%m=`V%qU<Be3xqtju1U8_Y+6zN;<p<rL#;nk5l_jYv^Y|naW2`i>4Hu-l=j19Gob4A{uY_&|3WOfmEV@u2-Pi&IqiXSurjl5xAe{ERBpa*`0m1kDAwQ1Q$w(_3)|xa-7}#z*FAO%?C2dpI=<48SqGiT;E7Bjf`21KG$*Yur-hX>BGx|nxK>#kWf#R2?dDRY?G=@AGsITUltQDqF+iJk=ZkSi4r5Z$bbQ@`$#6Z&@(fB3E7LkrHBNY(=USJ?apMOng&Dq9X<%+sJRmYphwopKL!&|*D-DgNxUq*Bsfn?@(lzo*7q)?r8)p8u%TN03^qQx>nj_yc8f74;fM)EYNXtNRGEHT_?&qOiVzwkTTLvh#87sizKmRW<&mL7&DH=Uo4dtDtIr{vz9j2EbFBAh~RX~n0N`{2>KoIo1LrGmHuFfGSFEgfZD6`m(&xOYs7Fd77s401>wE8x+I+mTzMU%?Z$~ZJNVD)4pIVNiqkL_>3J`E>&ezh*c4PN7`=Am<L4^+Tzg5FLH_|SGPGiw^2h`og$m>%Pik9$zd5@CwS6-l&!jHqiR@ho0_W-3aeKh$cLIqf}mIV;Jp%w`Xu1A5j6C9j}Vy;tOJwGuC$R6XAFXud86o1ihK!zaSYBwG;|q+2QePE5S23H`_q&}Q?2#P81O1^1~EGv9i%pfpHBooKj|dE#FMm{!DZdU-Fh5QT4?v1B*9A3g++4R*5O7?*#(L-bFU6ofuOG$R1>*{E%kt>A(N0*?5s7QVQS+rsq0e+ZCkye!!QYy+I{;CsbAe|CIxiCBI}!=gF=P5;E7>j!}i))}mN9vg9@SL&~cCG#EJ*X>6LH)4e)xvupRGSI-_>_FBcXp+=0PN^#;uBdCU)QNqD;nJU~0dCGTT@s9kmAq7D-3%g+y)P7%NOzNiaLrN#;CW?{x1dYH-T~@dUA^DQoT@wU#@DGwCCj2$RVJDa77cB&Ac)vts*DJ&(K;2bWgRA9Jo|>N6D`_%9r-p8QMITp&_g>$Pc7vXgNC)aDZIrXmKHueg{j6|vXiho=M`G00OfHnRXk;(UefdH|HDt5>)jB@Dvo%n0#e-W{@}Z6th<Wr!mZWN-Ep}3*QvCg$m-=#aZmxdy5fEWkfPs*Te@{kizpofK{_Qd?6h3A0JL2wSr9?Abi^K^C)hacC51Zw)Ou@A!<x04mUy+S&R$Ublg#adZg2f4IEUj*y60CF^M36mx+po>GX04*nDwctv<x)(=Ws2-`c65v4iNT;-oL_lLvjdbxpm06jvRuZtI=}OAX-z9(nQ|jjcfI}Bw#vec@n0eoD13dV|KZ<^^nk{3w7!q**hQTA~qn!j9d_nG{zA0cK5jQtG;?#Lkyp3XMZHJ8O5km`lO&)^1{#O$junyE!gfGzq1!H%`&2z+l4~HAm$)2!97`M&V*qjLYg<za6dM#onw~7uSlG57eHGyQ%V%L<uP&22XMK%$!vQx2LxNkN`YmoXLM)8?+gE#LX)f-q!^q(v4Ur>S0a<APhbpjJ6TUrcdL4>HK`>oh%Ci!6N_^#?_ko(lbebNA216i@XJ-VWrZKgCzZ23TA(Ln$Wit=Nx8gpMS_(ti?-;)fogd2?1I&hB!M_pDl-@heu*2NX5rffo68o(UW0FVGDHQ7%ufkKK-FTS87#<DGHGC{(_j0;<DUoLIAfiPs2-ph=pFiJDiX`fMIU&72A(ei_^=_X9g1r2Ag%nC(j>d@^%PY5GK5%z&(==dHh?zwlgui%UhL@NB0(QEZri28*2C#qo?n91z^%~pbz7_qcAGi6Ri5Mgwx1nI$T2E=Au4ZV1d^FRC_7g7Rd!y}{?RI50WXGsC8i$D_Yy;zi`hA7msqB>{f}%^!wF3TW|fa#$c1agbe_~BV^TEyHo^xdjU>7iT}%Aku)UM69^_LS$|QH>9<KF@zLZKHb>{ZepA^$U&0i&Q2Q$wE8bSW++G5A%OmkupIpAx0q4B(AZ!D*>l3XN{UDj(BN#B3ym|r~aELW4jb$N4;<UShc`r^?5Aq~nkhnjxwA3i}GWpH6`GAH>g;<NRlFBHx-tF<j%P1bRONj*%$9ve93p|W2PbXOfpfLOAc0n=^FRI{vY9Jke<te;9vqlbi9tG1p80-TcqMlde_6e<vSUmaK(ff%;}@GGzT7Bc@Hupg*z$YO{u-{m#tC1^f_OqrqE-i@AG;u(lepKwkVE1*&;b?T*VstI+W+}0rgSt4Mc-iD(|nHI%?_5>_^X(=J%745Va8tS!Qtu^?(jvWV|HMam8wcnepn7{P7luz3FFBi^upbYWRk05b*uHeQra)^|;+q?lauoQ6v+J`MS#cDY4{VMlz3A|_jaM1~ysIAK+q?EI7IZE>BBd&WWRjQ^m4EN(P%0lCqDn6#~f)73nzCD|nG_mFmMUlpJ_R}_UAdiv+n12eNNml9c+Te>?*q#Pm1jG0P+G&Is)GHSvEX7s{!CW<A&CPf|es#5H&IdHDbm|$G0+*69u3ZBKMh>mk1}%bixos343QcF8!IUUvIW`ND!6a14Gw4LCU-^8rvuLmw9~5wv;3V0M2?(ePR&W@8p=C6L^KAibW$GLS%YA_0rs<M7lb|C;{N7yDdV%{^XM}A^C=pQo_><y*shGm14Xrh_JHxOJI4$*|DtbN-+KbztYXNM734}y-(CZmP1CM_ndLIQ0^svF}Cu~3>C(cCNXb>jU4n<No2tEi#dLVILpN--Q$)#!2yRmPaeec0r<bMfEZifTl1yL;^MpmRK+#!Df|4t*6*fnr*<{AhanR59!oUPL9bjOucplevBP?=`ww`|z5R!PmqGS^XtIi6YhyI{){gKZk`^>WX-0^W-zYU!jXw&b;df|T@HmfAC=gS_BHF~>RMTbf6ZOE(6ZltWLQ?+plYn28ANafuDqm=d$gJ)}>$Fbj#Eh<c%SM;wgtbEB<{i7)dtA*A`VD?0QwoXiz+Mi-2A;{JGSEzKj`xq{2R%%lR->V?wSVSTfdH~#1+DE^7em0?Yh6^Wn&m0!Sr?ov!?(SUJEh{Yl&h8Smf#oY98z^T-!6_w#Q<;$sJs?mX;?jVcHXA{i0%M>BIgIv)7tw{f?880+NBvr|L^7fGsdPbfyYgBj*1pisXNQ?)RjMW@6GxPh&^nzuU)8yDUlA*^O49a2~jp)+|VEt;K%6D^O=A4MJtO}Rj{Kw^4+1QVvY?(u8=(_dCCcCVzMP+-RF=Ekv5$56BSPu*{YDUAx-J}NDO~V4BI<4ToCRhID2;GTU#VB+&q7AO?{@%hx-gFF(l62{YYQvCHeQu-kPpPqSnhC3WYr}yCS<6hV8NqP$n@%T2Yn@d4sf?~k(6LolBlke@Xp)m-i@h15|0T9gpI85IN4-!$uCW?aC83jTO`wC<5G^<&oM1|*l-*PlkzKdPl;H&M!D~w7Wd36r@$ovi9OlCcUC`YNCIcM{`l##Nes8ibq6j=P&JRej3xs?09r2*T)>EO*j}A>^=#hm9gjeK`m3N?fY-KNy^`Yn{L9(1-M6xG0sznvIavY3v{Zav6O@jm~VOo2VEd%_4BNK<F0h8j%`gjgaZAfz5s{P;c^9SjV*M^z1106y)@UY}_+ULgtkIjMSDLqSDw@0_A>A#*qYv)JH23|LAk5>n}A$b8Nz#I5j4dgh#n(5v+gptQwDIL%+@0-s-k2{&sP<T4l-GV%-2kiG)fN7~W%shi>x5cI{)dfLl_=7YK(MMr+%~1;KQ&h4;FPX$pf>GjF5^dx@^VGB-iCDq+bb$njQh@fY6~k0phCx_I4$ut(VEJbG0aoD#cnNMov8;iuR(yEWdh+GtZfIP%8w+1{d;}QzFl&qQA^V;qhYM<y^dzE@A)&VhdZ_w^LMEPOcM8r)s-8Plf*sV2>&Lb^>bWWm;q#8*nO7zrw4bR-kMgx>J=_%=g!G+ElB$T=$b@Kcjcst4Z{Ff&b1XXSI5W_Zcu=IJ0iB`;yTVap(APe1+PhZZ1LneD)1{xB0q^@4Dx?O{wH<fbG#iSo!I}r-*7Fu(L+*bP^Br94aT}0b*UuD#@X9GdTQ3>5W~}>)uk#F>AN`hHSeHqL-)z*O5TWXuW+ua|ahBb*??!0yNw~oaTNcJf3qxnU7j7I04Q$=%c?YleVpHeX%G8TZv;}5kdi%WC==Mz?Gq17n?rXZnMr2KuBx<XE0TE%4$5qH@ys+YR<xor;o3cm|ovn?4LrDrT>sfUJLt)Vq>kLw}87Zv-yRgY-Zs>h+P)zuFblx715DiqmqW4x_Xbi1XtIBWHl8?4m#bdM+$Y|T9a_pAST$8x~Ga$ybq(sD8ec-)C?yfQZU}dPRktDR2qaey;UE1IT6s!UdWMGyEdhVoqV|}4Y(F2&&m-RlB_=q9NQN76!4$GDD6_9>mcgRxdQR}X4J=GHZ=9Oaf*Q&PFWRorwoJSTGyl=DnS7j%2eOQ3IGO{LH5E?ZAa0;zJbn5_VVBz>VnNx-1zQ$&%4H3LIva8WYoJld`RhFV*eytS-YV7zN_7@l}P$>a~xd949_zgAC9JK)eUyvRaO-g2{7ljQB3>YmvB`QlzlFXKUaklgf1U(87p_Sczw=KeCQc>z*lrpLp+5pY~%mDi8R7-UL5K~moiNuL|8JfO;2cPWeOvJSNq7|r_@ZXzxhs2bz#<&nA8ub58J{z5S^XBoGGHfjgznXvqq3gT5))-pT)4BSWr$q@e^taB$1^eu5mV8vCo;3RH_->LDX|HG}*E)Ooz7^kjq=fXmC#PzDYQ-~K=aeU-9?!1zrs$O9yrQqWnOf1L%MXh;6N0uA&iwsc@#&Q!EAww2g=R8CT>m@QZVD!gr|q-o_;@W8<<XWD(&}%ny$|B-iXIGjA$m1?G&_H_lC^Uod9_ufn)D|Pzi-7tPoL+CZ+uBQk0K+#sV$1t;;C`88<YI*nBV+mal33GA0;*4ma3d8>f|7idSmfA)qokxRGUYwE6=vZVZ@bqmtUP8AKp8P%smT>-PdR`Kd+d3q{x&C=1YF%uXEm!d|+KsW8=}<At)~1@fM}L?V-Ka)>>}I{Fn0;P)dt=yIeZ!&(-G7D(=yV=O1zTGjkp7>+!EHEWm(~47^$<^K~(3uTqBbx}5|csAwiI?I`t;)JOBg*Shd<W**1tH(Bnkr1gNR777QmSVlpAy#T_jF&A41b~a0JA~U3))JmB|2JP0s08z3~K1Hs$SI2nwS)LgXyt=>u#;Y`Wl`K@NUpKGiY0h1=?O{=z;I%~8cGw~s8XhV-Y-6^reeccma&E0lXP@Jn>w~<?@^LX;BHFR;R#<D^+@NJa0cu*Iey*edm=({eF^s|iS6upP6*q^$HzUz&ul4zeyy|*2z5Bwp$nA5{sfwGETEv-Gu@5iX-L~9bE9$McOC{f%?RC*;+;V5tf3s8*-ql(x^$WNO0|*f+f{d2B&JZ5ZY^*l>!SCC{enMxo+rpsW41E0r0m+47?j*DYw*EQWgT0^(DXn#YblaD6_U{K6Whj%y5JGJr3vK;%O!l(3x16jXcFWyzA)xKxM%e*^|MBsGqeRrBPn)eK(rY~oTP=_O-bF%msl)fTNzF5~^utgVo0V29`>UL~FEtoyE=SAVa;^6E*LT9AbG`4aRe#O4Zhb9gYxW$VUeKv8u20)PdjG%mTMuSGnSF*gp^3CJi$H)d_a+nulRfOil+vhV+vaKn1!EuxK!BiVOeP?V1yd!26o@|5Ac_==6vUO770g8>g&2{9KoJ4}5C{PP00L9EIU76PYKbm;P}wTNQlWW10Z1~OnGB^kDRRGXTH?^!!zXjX|B4Y>8l3Hz>g8dpK`&H?=OFJtj4x&NcpU_ww$^%qvo%pRxniZQGur`7{&2w&L+JC?0ekBP42Vu9Xpl{bFMr(FHsg5Zd~S<=jjK3iSL}Kf)#s2E%yA4@{YK+{a<+PZGs9KHR=U`aspfB7d~`Y7lRsCt>!aobxPvthqJrWG2k2m72?4tpmj4CN65Jix#)@1=2u2=0^F5Fd$mj6y!vKix@K@XL(UcYJy`izEIReCy@j_j9%A$u&B2c^)_=5{5e$92KJ3^Ze=jt@%kVB1Hm6jSH1`BR6gnA3To=-Ub>j=aIzqWbXDc@m1<uFDKo%_-iN|o3`7Szz7_pQ|Zk$LB)n&{FtdD9)y4`pExs@?8YmXR|9o`OY(_O%p(H;8b&Hn7AlsI8SxLDBCelx5xG@-DMs66Ajs{j5hqJ$AcA(k8mc{17UE>OerQNn8wxSr}?tX~;&a5O~@Sh4YTp3w-m08n9=#jjl`*)<BTHyi1PD9(B*RAH`PtZpU-wEee<Iy!nPLWZ|46d7W-3%^<T-hPh#ifmbmmCy5?I#kgdo$9s>hH=!Chy|pexM~|bu2*JvG%dM^J`^Nflf~9tcXQlS%M-LH0I)k8qZ+SAco_#Hn)BtPUWxlF={Xt@4QAsyzb9{Fw+P}yRVGR-XuLon)T5?GVvks<7rY{30nUY*DTbJgSSgMqZn}VOXT`<T190~)h)FkQ_nQ3n1iMTBv0mIOiWod;6c|8g7r0U+Oe2xggC6U=j<^@zR3r{Or(YDlR3EU11VDLQ2@}i~$l1pu(32u=7Z^kwPXpwOazG?NL3yg@aF}DL@$vz~X)5Iw)Um%c5YjE0flIAy}a$N)O{U;iAPy)Y3#S>j*EL<Vi@mUi3J*Cjw2ETeKf-nD*^F#3Y__szkbh7eTV7TfqeQ#s-a}L0!cCAoki{=D2aY)sOxZIU+h3-~Y;2s>O50>x`_CrXgs+`QPmsY<=N3*C|!k92AuhNr*Mh&6iCTfvuae7`!5ROqAB44tSB^f0M?}86OiUa1#szIgWOSEXu1iH>IaJLr><>-0_mO8bKW+R*m(R}V&;eixTgDeoQ$ZZ@mRPJT0xgg8HjFA6){*?;VS315$QN3svlc#wE53fJBUQloYPV?LE9Iy?%q-Km)vJHpHVk&T&tH1T^_||1*v|(#RF4{(yY&ax@$L@wtnT4nMR2eui;96IAdS^zRHH>3LZBB84TS|m?MJYxQ&COCH&k;nRj{(Ce7(HdajQ~K#U5-pLev1~IZ0kGY92wdqG;l&dB@OBGT&|I?r$eM;3Mh*+kTjuJL_<>0)1Ka)#%>?bUl^}X4F)JJUC!Oku$Gx1DEOk<i}sSQg9&z$bYWQmOQQ09;IP)R9b(FL(44FFw^UX|QX2J7$6)($YD{Ph?j;HMFQMDLIOQ!$&Y-!(VAY{JXg@NnmgJsZ12T#TbwHh3HK__*B*`B~aj(lRO?GxoyLh>RFScrQdM50YbtOX+j%}1MM(RW)54d{O=cQt|{cI9HfEWy};sPdT#1+Qd2E-UIF#;M<FpQ0(KhXrXqffRz^TDQqJb!GEVKN%qFMyC?y-l&hOP)Y*tJ9quKuk&GhhN_r*j}sHcEkZz;ukMHf8BC(pI}g0j6;<u(8~t`xo2zty{kJ7DhLkXy0*90%$=I^a@Xt&Aa3H=Q>_?>iPbxNPE*<n0kNQZ;HeGV!(KO8Zv7hiJB$;0phkaXw`?Vx+ZW$g7gV9@1lJZpf?S8V`agENm?RYNN+>oeWhOH`Y*!8-Od?Sx2+c<xp({vIIl0TP-zi}@C;yRW1XtR#a)dLDEFL-cIXF=V6Q!c~13*s>Q5XS@i@GIXLZhpiZN^{x{Go$c9Y3W=EXAeZpJ3hMlTbiQqe#djlVeeAL}*|1o1GJ$Vr+pgmGmk5znMs<VHN1r!5fH1d>u(KflCD^&FpQKAfPb<jhZ0?pjMz&(_F9kYe2$ks>WX<{%Ua_d7AM6R#cxKCexz(k7^|of!iyo0ay!YZ7SHQP*npcr>(9>-WyU0sdPvdP?NN>ukv<Is{-^*M`1rnF}N=fUs81$$|P4v?YqjgV&N6$Z`Ng}GW`9<YOMT?cajC3mQXMU0$p_7otomxAlUb0A)t{bKIf54n_dklo>{FhQSuiB!0Ud7GwjRa;P2Qom_BBWURvt612RG*5N8h6Hxc5})*TuuX$LSGxL1r-AcArRFDNWHgH>`4(W$&99LrW%ZedqZg(}Q>$4E=|RE_tH2{98#C$3!ao8^brWj44vLBt}oei9+!vPCVb<rFRAq5G<U{jM;^5a*miZ4A09^0a`9`ciPo-`JZg^)ZNLhuP%!j6)sLJ`z!@wzUKTfluMwcLEeAesQpC7R9(g!ybt3O=2|mXDA{U+S&$k3;in0RaKl_Rq0jT-P$P<*Ck}onO`GacWeNV2pf`S53?nSc7TXV5j$<_=`aKphXS9=Jyr_}vxk?tc49IJ@gBlg0>NFtZk2Ve!BYu#5o!F%smtDUNuWo}wX1WLPX_V_B*Xv;kcQoY(@G79CU+^y^}2<YK(4Qi5!vs$%UhrouSjN?w*Y<`Ds?h9#7cH%Kw?V&{aRa&foq(M66+*5-Zh@1n%zezT)rnPO!~lu58DP3Bt=9r@9|pb9%Q)uCMQ)D1xs8T<t^`g_&)_qVFzi$)7vwEx)p9E-trRB;?RE_fd#7H8}$XK5~yz-g>Lb@MUmtKYw)F{b={Q>BI;wEo9OMlsXLq8iO3_lQn8PPyxym-WQzt%UFFG}Dja(5OL8b{av$Z!A)gIKzeAm!>SH|Y`kzX<QXszVw@20#j+5{>Nf|^ti%oa^F&sic_AR>M;lozkkoM>m8!>lF)G(aIsT#t<;HVw-Xb4O<X(JL5Wh~W!A)kTI9@8QH3*y3YH&sTP8lzcud#wutPD>g(u>R^7o9kI!x5Qxz5~eaRo;@fZoIgV!KL^Jey&(oTD(LPw0y|)Qmjlyz$d!t<fLH>v!VTaa>kJdrkL0kBWHE=h+yMUr4F2i65I<|o!XNLHw+vEsaqrTIO~3}Ip|DAbVfFc+dmS8W!74p{FUHLA`kh6fod3moW^2nTi%a>SOIhh(3ed!7Y|&7&&IGnWqhEtqtu%f+zl~Nqtfc|lP+4toZFNO#;*cj=F;g4O0~;alK@#k7QTU*fWboxuC%58k%gqg0HBI?YUo^SDkC279PpSk%fCC*EU!X*&cK}_|zQf3*0A`p3?H{}^*I*?c-WXH!NkZ>NWB;V0@3dIhGSEN}WKLA=7a?zKbWq^uVB~uEaWIqOzHARn07UizQMK{`TcP1FzCY3r(q2Gh=$eC?)I-wo2$5G+3kYcTR~10E(2)nfrY!BH#p!L=>Sv9#GoTZRtBAX6nk?GIgM&us%%>>!6C?xc9TO<LZCQ&PWEs}bq3wRd%hWd1?=*jH@`am2r0%%#uKXt-%!bu_)*!c*YFK!}%b5yLQ@gx35Eu(;s=GjDCXQwxflpnnyN;6E66Z{Ln~C&E;XWPOtpc8936BcavE9g6C@EdAmNgveZ~vMX+4n=O%GAw<Fti`JL8cs9gBf_mav_O&bS(iVM8RVX+J^vb2gtF9fbQHwf=)>P?=;$xSz-AWGnu!G%5??FGzpVIpTKyun6h|#d}_c3sN`3~K*v9h)!ih9yjdON03gbh{H)lE^bpZLe9XC7=22|OGNdGBwK}kGcNLF_SU*{#K(l}0or0vWB9H}nXf(10Q{@J5i7`ECpMq=8?5b%@I0|?#B-2_AVp)v+>Rj45Sr|@aXm1qU``mLmxhxCt2X0}LTa_T%9lU@MXm#kD*$vN_mjdcXiUB<g_sq3vUJe8HY>jZt!_FT`Y)znS1kK6c4ycb0-Yz4pxb*v)I^UY5CE_)*1e?%0{8VQl3`s#xl=;%hb8HZWdUA!t{|B}xIL;X(R!9;E?}Jggp4q@Wdv$v*Je%#s^$q%Ar)(3L=9+aFmUoE9Sev4x^WC0ocvNEiDMrSuWMr@qO1$k1d%!exTAxk~M<;n88YGS4?nGd?fX7DaXjCD|)rNW@<D^3KaT40_mA5c7S<XuxP<cwS*eJOK2^*xiHY14{bqkK*#x1=rC;vbStNLFvPtd*^Z(CYXOiziFKtES?fDbWCPcdWk(SW^P+(WS>%BY4dXF-;F*UM89z8+RdcZ7Xb6J2D(v5qA=(@!|!lifTtLhdD4QAJ10eGp|mKnNy>M6*LR-am4`41xRG0QgYTxx^=dgTPyjl)`(8LLl?x+w(Z*)pJ4bH=ql=e4TGQtW#_ufQb@9$+)->4M|huHseeJ3^LV=u=xJ>AQua>d<yoQD!g(TZ7{(6W%S6$0PLflc7DIpU(hR{KcLY^zs;=Acb?)1b5djkHsZnsco)e6Y)ix7D?(uw+i}5k$bM2~yB+}gjMN{xaOzd|e}Jk|E|q`$B;0e%s{?;}%@%w44-#dgqc3<><jk#s-GVLT-~xCsj)lh0BnUBb1&Io3RBaDGE5z3vJaLm49z9e}1EXZ{DisZ;Ox=B>yolmJ@bM__bCxkhZd;2+tY903VGS2-x3Y;l-ASiB{OF|qLL#ZsowmaYcAgXom@)V7xP;1wB`)3(EykZOJWV3e$o{sUSage0!sNvMvxTq91P9{XI^#i&42sEAGpTw|kY<c&p!)B?X2s^|NH^S=?biNk1M?f;teU%<l3BxXl$DAIYu2Z6y<MBoeC`Z8^4}e?OZufMsrH$pA}V-Z8QYV{xa-RaMVi$@0^6$_HX9WfdPc=IiqEfRYr|_5G1j~(777Z31b3vPX@hU#?<gB{d+ne&or2&3S23e&uH_dl#k?`%5$$52A7RZlce@tjJndIoC-V9#V52fR>~5J)Be{lJt`KZmEH%y80Rx7rgRbJ{bCOmulT#?_XXpk9B(n1IpQk{jl$5HA#0}nsCCZz#w2hX_?!Tq^a2~c6%46QY3#L<ghG_X-Po6yvKX~qLDOn^84fxufJ_W9QE3BHRs)OK(gf0%e;cX}{VlN$isZzL2zLC(CR1dNSmjb2)os{UK(@wIKu}KL($Bu66=FSiMHn`wT04{feP>2a~?M%6|eQf+4rYA*1IvTUbq$YYUEzmSIV_4G%u7P7RmmStcQ5cFZSrn_=(IM7&V$NTP&sp#J!*jfifVt$g`;&w{t>D`kGLP&B7b*B`MK`+{{=ld&mpbooJ+wmQ6{9M@)3Mq?V<t9cbHozj`}H!ICTWM5v8J0uxIHRk=~P-FwJc>5v4I>{j-8B$F21-Bn<DU(sXqAdEAHN-9f&Q`P?|7~TxyuEzrX|#2BSy;x^#k_1t=N<PU^ebI10B|9xT>md1bxiiS&2o-^jp&%Li8LzxzGQ5mGU1Jh@d;BAM2(BzJXHmCl@MOt*&oj{{u(WzSrr<cCVmQ5l$tmA!EV8dXTvF*!_oJ)o>+%9$#xk?^P%BG^qU;Bdc1<+9576uI0X&#{7#r~#y%u}r;nfshPeUC`q(SxdHG)mK;wHDG?oG9npvMmZ4o`juk)&B#(V`}8QAWk|{#qLVUcUWUU{)v|sMST~|v=qoCRODC+GM$j=9I=jbzn^b>9PbbQ_2q`MkH!HR&4+r|?;!o5%0}~t5YE!qy#g+~cF`pwcwL{=5m2;=$O34>gS|Cj-yq^fH%?<(PyfKigC1N~e_EDjO$^D!+SHR&3z`Y&Vx1&TjoGMz^5j5MJH}hE7rlUWkrT&t=3g$Ztf>PDPr0Vg_UhEyb|E%vOY(4u4!QxTun(00KzK1Dp%{B^mNJ|MyZ{xstLq4!a($#v71(qk6zPfD{37>1^MWh6B{LcPJHI{?XciV&de)|u`<DN`269F)F&q%qrRs1?f6f#^GW4wymDkkngG#DxP3ru+!mx-YNk1&vsBq3Dt71IPjm!2y9mTThn)?uGQbEQ-{{42)yV86k}_B$J>9zm)#@`@=iVDV&x+`q$YJY1VdQbiFe0qX%#OZ28f+N_)hQ%c8Y-D+`QK}YE#!CKqN=HcZjY>-@u6xzw*E^_XAqry}ZoUk8tFq!Fj4pIK&NnV%s8Z48nR05k(f|5RW+o32#6(|g1?xChyiJxP0l3k|fCOFg4=@&?{{ymk-n}mFbxhwK?$}UEDdFr_9&#+r3CltYEu_wmjDUhNAaAX4MFD=A4x#x5_CMi5_KB5*&*qfF-Qt!iBrx^t6><k4DW{q|zVI3Soe4+v=@w1x-9Zj8GbWw2^8@qc-P`k>wpgTim!Sy6uXzgJp`aRxOQA&%IWh$=igaVM{_IIX@^9SGJ*y7mQp~RNtzK|qY%v0@z!)=exO4HuzDDnj{jlVdzeM?)9zoG;BUiHNEo|nr3j4iZj3izE|e&oejn4Jj}p)ABOhAk1ur*=J}hux4-U)+yaAuT?PQ#hO2#ADX+j&x~RLpkGv@B9mSrZzYM`Q(_7&z!ehxXH-nuGPlmJQM-XU9YeRz}AT0GYDrjC;Dn4yGEys+J~2nJ?@{j4fT;?T7d5du_g1&-eo4&Oqx^oQW(kUVQoCV$GnNOqk5XrheslSjUKgkBHk(iz`h)?Bb{bhYf95{$E1+ddqMzBaGI(zg<JqzJ2p%+jg|tuqI_hqIIOnrWNwgG7+<%wn}y0Hp<_bOv<{@Ledbwf8tq(K9m7X>h4C}*VZe(SLQO66v`RePgjYjRTZlqi?*sn0Gt4e4Bn~2m>(^7R>^N=7oL-Ri@?kX*r%H}YZak#Ymx&#f(41tjQ7_d8+V*Tks|5olQo3jK62r(b)-zf?AlG=buQy@(5?XD5`6I}BwU1x>wzpq6UE=^GX|xq)UB=UEwx{~6woP;h+HR7L<2(yIe3bGO0|)aZ+l4n99z`V=A0<0x>H&uzC?~!k=2Mg8Dn6A(nx`<~%C;pIWA2JHmwztxB>137HdIpnqoMGhyQ1eAEhV}IrTjyyMM>3>BDsW-B=1i5Bzr^4#YO1fs>o(V#rpg}*0M)Pe#I-0QnP*KWJ7joz|NUJ?rV#S%xoBgw_bjqk^sc5eMP{!Fg4*T*;2(K)H3OVe%dev!mPA_#s3O3XSD9Z5skWSj##DW^>xFH$50r$Nb`p$?n~@PtL4*OC`@VVw6H~E9%<VGXacc&z=~?=A4e7+9b__A4=bVd7-q{%0$uww5Qoxzi8fs4JgRE$=pssE5y6@XGns;4NFg^WNgn6H9cVT(i3fahw30e63yF#+g}UnAz!=l^3S>eA3Ujc|8BY>%)sVq`66f8^dQpCq&bwGk1JkcDER<|FCdi629OkW-+zkb}<`aKJ0u)p5E?nJ|sOmfU%v5+umI~^vTG5$%GO*5B0if>CU09l(HbE|(cSVY+5+H@^T0q7PS|k-_f7<syJp5QxtuMCg5#a!<Cg>V-5tc3b?S+A2|6i`q5`A}M8#}vCCd*&FgCgzcZJ(L@WX-EEEUca9a)gA1mr2&P2N(&8@ESdnVxB@E0-lL5AOzx0EXi&l)nYed9-`CEzF4nn5RnaU_bxFaEWlv?w=(FU_7S>AF>AOjo5zS^;`5625ukiIM$WomQ25kVwwx=5d$J!$Pe+k%WNq)LcsZ5E(geQ5&Xm%@aPS%tVMeY41ce)J3Ge{sWYQyApFLG9zRD5nxGqdWyp1jbt|hdqof){<gV9^AumS{j$0@8WI7|aHq6KnXj>7yB%zD5|iyVm-?`pmhbejxf2p`8vGp96xF?Pmj7sUH9jCun<99x1QV_4Vb$h{l>0yC|Sv`K7tBM5vfRDUWe9Xtg*ci1Q#?d!ThbZ5RdmtPR8&+p-kJH*?mmIze*ySIhFyxKW4zlOX{p}jx3f8~b%SnU#~_jvKFTI(0Y>DbMUI&sryX}Be5LaeY5l%K%L%@7o(b8&ZAm>7&QBugIq7g=OGZ|N5M8%L7XaY4RLs(4AIzGPV}?5Z`Kw+ZTR7JRxv1bfvPyF|g1p+`^jvp}CTmd+WOK{3MnAqOb&AMw?2tDj+6T5$y4S(Z-DIqBxrSV4`X)C)dJ$O+$0QTRyxPj6Ya2Lz11#>cyjP#J5q7tR~wfR3;?U=h^T6!(1i5L@daeH+oU)v$_pdF-V;b9xmx{Xe7{{!5MowF$lQBaiuK3wDB3nw4`rX0`Zl+m&ws?k}>8(M5LSw<^=xJGp!UlpAw+n$*IR8U0}I@|KKYaEafBI5g7LMDM&GG>-`qc}u5}Os=l)?BsZc-flY>j4z5*NXdJo<2*#dKC`?LNMSaug%+M94<3_*N?{QdY_-F+StSY=MDR~)L;|0oV#B4MzQ{jW?X;1#9R)CoGCws`BTO#1jum4U1ABynrSj2#4y+`Y_W7K-<e+QMuKcvM;g)-th#EbwCTeSC^hMReI0+5*(3!wQ1&c9NMIItDcg)Jim+{Y8-OWhj5Al|ae)S2fcLK1&s2ssd_k={=_S`o<#=7UmKStC>)RKX9BdSmT*i!s1l&S1**ovoKx~!g}`X$d=O{YDZ=)(Lr5;m9lj4U2<r~8E|dZz!<p|@Bvwdfs2ek!CFxExAxP<n6LY%&37_$?FI%?~u@P)%ROzvl&Lh;@3T?Yq26H5Zzk7t7_Eo=OwcK=xix{q@_KLP2T)XU%xi{2h7xrt-<{loGY->Q^Ecqi^xjp=uFg2UY?9;>N=w$X-{eT1e*Mz&<gGNF2)r96V#93LWZQ0j3vz1!(HAGWPcQ-9*d+C^cg2Cc>S%h{i!BOTw=MK>9=s`{3rYhFurvJl(yOh?-0jC)IP%LhA^*R%3s-Cg<Ed{ca+;(nVH#4w!|;$Z|5j<qQfW(3C%v$E<6pN&~3Y;D?kExj{y{TULc`lO<PaBHV?1i$fvwjIfA_M^c<R$7D|>k%f|!MD~%Mr5(f3Uv3@gOi+C5zEK9f8*euzTu{yns)e{!z|jwBU*Ax+fhc5Cw<@zWTWrR?%t1}avE;3?fC2;qhR*U73Zq7nmqE%IJc4YP^+4qGZ`@U^RR5Y9H#hZ|5`XOfeG_Mr!warJgHq@Lw;2PHN>mfOoGsMX|J(}E4p<D*gB$QrS`izthvV{KS+jxyf_j5_;b6vqP3o@IeJSRNIDPY6Y<r0>eFP4Zo5NCc?%5WZ9oBK-T@EENALR>f`CtKQUdISw4UiSfrx=*!8yKEb<}&&emDBv)7$7+bb=vW<%n6mD3ZVcXClfPrLsZRu7i3IRb|K?b5`;8WvN=0K$aA;X{Y3n#Z7K6b!}3Lo-AO<|DUCYSFD~y!^{Kr?3$MiJFS>L4%KQPT%+qTj+-65HcZebE6kxArb~n*VFK;GKQ0m;-mA_=G53r88q+<l(rcq8xMK~kMIT4eJesKh9rU`1OnQXql*ii@lBVqN*<Hs&KF%;fz%ur$1JXcM_;myBEa-QNLI&fE$8q%?vdjPfb;uoR9^B?tg0rL~lQ@3+VWMJO&y)9j1fz{>l+%Mz-EkBrHX4jv}>%1R54}zPlhjUBVRd7osG@iD~-3{`WrI&h5U<#F47`69LUcw#ZOXmU%*6~`6))S@)kGaf+Qn^yorn+=jhB*51)I%4I=6+i{!l7I*Z;7muJ5SlmV#->#AxaQ64U1i8FAB00#uoX`$Z)p{k*Z{szYI<^0aDKVqiE6OZwa(brKIl-Y&$?=0kjK~rc3iA%@@E1vMYC7o~b1qjmHq=jF>lyTv$Z9C9oKG+S`ArYr&aBCwgzNV5~X(+Y!($G5a`F^UBI1HwJer0T%wkfQn?_KLDqi%LvH8cvHijc&bM*oAKbGs-hQ)x=v;=yzy9@^J9y?VEfXtcwNF1M+=*-bAWRgjtUytkJ!ISEB!LmE$uj;H{q<52Sb4PLM1Q*FtM!Kq1=LH>C)|{>Ac4>&a>RCQk6edW=G6Ya^)SuO(ofN6%nrNw~8>3D`L|LJ#PreCbQ^tXqxL{%7;nelsPxeBJE}rq)qCwDDM)Q?bMiEl4^{Z6(%=B-z3A4Wwh7a$>tSQp=_b9v{3V){#1|UqUwla40XPj!d!~bgsC=CFy-;LESt4;Dhb(9$WkksqxP(?ja7K74j2x3<rWPMM)sQ~R1x%ZKrAA%=)R$vy8C(P`qitPLcsB|Qu=N!wN@d0%F2P~;kgzkBgm~-xA2f6G}gYim1-$az-MN-zp$LWzdh6>-L+RPh~Dfie=7R%C$f-jJX|B|*@uo94FA@<uy9?D7=0a?{owV={ci%L4ThR8V&5np`s=Y|*M}MLh{!06+6&(s80eX^uNZ>JRHnL1tGc6^1t6r*_@r5hM9pMLahT+F4Ys-fk%Zer&r(s0mGdCklF|&&S5@gd$nkj3clUA08!K*WoXv2Q#Lx1|%x?~nUT&Lh%*=n!W`+^tivq0w{6bI_(gjptPCHG;Iw4Om9U73#;FBVJe^pXVwy2x;?Fj%h#D?j=(2VVm9r42en_nMxDO`ktH70{7Q&Np=0NR8?cCkor%EJav(SY1stAI9)Tg7J$AuK5b48U6RY*`RswltB79ve2>wAO>Xf6e6P!~|~h=1F0A4H8ju3}TujJ6RLjPo5U_T?j~s=N`)D6J%~bKpT?p(DVvkneYkIzg)z;EL?XhL7roqtsQ>Opj{qpiIvdA2SAn?r3050Rkq+(yf@j-vh<*fePkLU|I4)Awu!0GpaknnI`#KZ)A`##yBIsEl2MC_$lG<>MSfH(x+9J&eNyh%b{A&gVo4{<&kbf{fZxb71M3PSwo78T-MkQ>i<O-ezZfU#2?Zi0?wc={B!^kly+@JRd0$06e(b#Q6B*8M@*!Bbt$$t|aMzA+L44fHN{r$&Wh)U1=gAX}b|DSpNa)1*xiu?ZSD<$cq~+qf5Q`f>ti|&25##Y^8gJ1<t6dSrYvwxZG7(gzdP3)r>@$M49wE%h=*tqJ)h}u~hk}M2)D7a57J+OIU>U|Hl}imkaK$m*>>3S_e5Gmnev~49;%|vfWNP0~^PKGc60c{mghN7sfisBUR{%r4m>K*;ZV31T3;-5sytaF|U=iE@B1CvRmujPOyW<}wH$iJ}t5Oy^h1J=qZPS)k<P<2)R&G(7gb8MB=`$DCOtG2W_)c?F$JhYIoIb14vO?65w>{6PthQ0z9ls3$>{P!dqB2QT`*fkb7ecUblF+3}gwU@I0+n)XGnkWB2x_@{^EGqmVa2uA#^X6~Sbn{&Ge?1p8P}xYeAywJAJ1nicX*02%?o=A0tJ~8=UrLa^PO9_&H|NZt3mS`n%#s{GxfF61R`@GQxT^V@5lH)0BOR1=2D7Qjuz*uN{HWnwkPhH#;-qd4Tuk;K~f@nR5_4KW1-OH`=|)B*CR77?T=}GqB31O3~+A8-(B{!INemgNp%ml3PK=qHR9lL8mg5bq?1gI6U9_F*<DK($P1X4`VJU!%9iIcZ-wxBi}ez_jZsM-(o=UQ(}us1Z0-3dx`g}GcI(Zi(WsVSYES?V=uu5!!WL}=u}v+cG?GOw6a_sN&!;=FDNclj7I8|RlHTb=$a4`Y)C|cKsud;Mvzn&g%P^wReFdD=NSZ`c8!|I5>2DU1L(1h`zKqx5@Wl$~MMQJs0u_O^W>}Mhn}Dc@*UJ($Ccu}ie_;^);eDID0X-^a*B5u7Bb8^!csPCVcf^MvX)VEc*IsqUJcKiN2fmC(M~rp-FUD6gYBv4pDxAtwV7GOls};~|VDb60zt4;H=d0tm?p9S(y4v}L#GlhYVHE8)@mInHcXn_Eg|q<U>GZdm7122fY2TnWjPgi)!%{FJ!w;rkt-i*1fB=nH6brl~9YTB19>Re<-?2J>hXi-#;`nPfJEji=s1#D0{LAnCzLXa!WQkJ24e@QChETJxQ(|(!qBj$)L}aIn4=;eNw|&^^N|tC2rX;$gte)Fib6z4!J;jT&nsYEm7J)Rl1u<k*RhDy2R)bxTGt<qEws{9i!=(rf+WmcYdv&%X<hU%L^UjF}<RTO7LuKuE=psF($JzXdYai`48RzK1s;{|!BjnfKk$38S*h0qhBTyph^}Yg`+{ctO2oI+{*z)Dr%JvwA!*|v~scA0P#80gpytJ?~W!quqsqx{V&aq0{t8ppaCI-g!1NsY<S?YFZ2E8Uh-;o5FS`y!6EAph8fm?@i9Eg5^e#_46>7N`vE1#iMzX%U_pX0!Kn<b8Yo7CmPSQV8tb1lWXN^0V^+cGXg=6%zz<D^o%t|4G7W_>QKlGmtJ@F-$Kw?y_l!GP9@YJiRdrtPwm1GY-4vBFHOdxXR_ZOrZY-n;Mz&*vomz~EAvw=2OM;ZEQc&1Ymd_&f;?dFUe%6;eYZ&uStB+-Vpb5P;zJOYFhM4|@`Hf|!y)jG2g1AGtWQ0Abi9Y{dl%2`i>Kp)EZZTb7jXPzAZ4ar=@JUj0XE@{h{1jUc8EO<^xTG--k1#BnQkIe~uVRQL2H!akALmP7d+tXH+)lr>!P;@d91%KP6gIJ_dtvLK^e|3VyjB-N9RW)KnG$m70PLfbfx!dHicXgA`9snKR(oe-#Qfp|F~yUx_QL?O8UqX8tBhG|56s?uhAAsS$3WBIB%1dX(Eb<{CuQ}HUw;;gE9Gh16%zm?F8y>m<hmgnLfJU5@^aD%yvID`@~U^xFH%8SL5svyMegT_a=c?N>YaYExd)xyrw*LQ)0zm|403`!V+eE(Dn>;K^NG7tUoa`04bLmzu{=sbI!I{`D0_NaeTA3TX9A6@wBoq#M{=J)T{9yHesF}}YDyx3vZn%`sgNnST%)k#YnrYKLw9{H4hw-?qi*%O2iU*z+W0)QFv(rfqTkez}A2t{o}-f|a1M)^ZHb-F&qBQFzy%8HASmi~FGRI9hO8k=bLWZ8v?zaup2mXY>K&`}&z(5ysQp>MjQ9udG(%wJ!(yIgYkHWU<BQnmAHXXmM5*dZ}U8+?-C@%T{;qF^K!(OgUfk3yCg+3Goquc~_eH#rY+zLFh1182m7&E-BSPaz+TUGT{S%tAp!Rb2<?%%JtWC@pF^lV9l|i>D_Zz#L3tS^q>SV}`pW?CZAd!USW1KIsO~Y3%0yvcrf7S6IL>FZS|-SrteG=&d$DLRpHsW4WC6ZoCFCQC-FB3NAgI9y$OMbGv%o%Aq+%M3k0T2{+)~+=!?V$%tGu;_3yQBfz3{`E5z#z=9xK7Cb}l1vAq<OB7YXt{N5+=_iID*&9DB!5Z!Y-#UbfOTba#{ya7$Qo*%%IOS7B?@w8E60D4rTJBkoD<GZa*z4A+dZr3Y(T39{NUGvvB%N&hBQlkhs=o}D^bk|mZvs{>tw#bRCOvXl*!_tsv*}g5N1<(TaxMp3u|{!<nr@-8#sFwo!3-is+3$K}EwELig=$w`!H{nNdvmC1RcM%Clf+n0Y6mEcA&x43(qpbePB*o=S+xZGw)P$Wr(<3p4-|P8HRAmroqa`f7|b>`h3^VIY@kN5hmILEkK}%#pX|!b!!IXgLO?oUILF!T2~v{Oqt$!y);|*-t!C{g6F4{9?h;0f31afFy~|S^lMScV7|wL6&=!<*k9Y5;<uFjI0Ok}$*zFQ{5nZZ;R#3g<Thp-mD(E}#hWtT39MZ=PIvKC;ASN7ZW$qhA4!^L*EIDkWxF*nzp&bRzt1nmZ>I)AyKMFRI4kI{gF(<Xk{WjVXr=3>{<_XI*J<79{Ly-hv7A1THm+RD?by8}&N_$xU*wmgK!l(J{zO&)>rWpCcA_4eJhJlu&M+tj4goJQsyW4_dSY!hOn2*2HoLpzJfaM`|v;MblNYwa5#!bOg3C%mYN~h*IuX1YM!Bc|VWq-UhxLna|P_MTm_KG{FcX2hE{pQ{h6q+rsuhVO=CfB>wP-}@v;DuW3U9nRDkO6JfakP^<G<a_oZqRZ+0{q>KYyySptDIV7I~npIfoR1Ax4i2|DAn0!{zTT+myBHd$MEtyu}8)m=|chEa$WYbYH_|@n#H}<WM#<@x1ZD?a`k_o<d8}JE+tLcF}7k~F2EEux=D{f!X8P<<4_ERp#*XPhGX+X4em}zZ>0dPZSafQt1CrhE$mcD7tpifV=AE#+9Uj4TFYxV2~zu^?Q_Z)=71sA=JeI_5>2(&(PWbpYD89t%WF<*BM=`EYJ=aI{)7_R`*~}eMnk!AWzF5?9iGw*`oarDLk40p81AZwC)2Y?%7i5ub6S-bG-ddpjV?1N74C3q1hGL|!SDeI4(bn$@F43kk{H?Xp?+Q$=uX3`p_?SCZ2M7GCsf4tXU(CDrd&zFItkGx4l6lb4EZSMVM`YoU%p3KvW}ha=Fs%>v`?XN5ywy@TtTf#(2M~o|JTg^M;5^nm)V)SE3v!L$&2DRKdoQmTMHCn|HEskfvLV6*FNHWBHF`=^3EOQ+E68{YfVdJCkI8kn`(i2Ozzuq`C0$-o+-(ZP-coI!Bo{bqlXbDGOS1)#(`*!b1sbF^&?F_j^2tWiPzYpuCK7$7)%n-J;N9}?WI3NCXAD}BL0LL&@LOwFoCDgT1Wn)NR(rn#QY~cwr;CB8h4=3ZG@vmoe+M4H14f^C4^M-#KNX?K)L(7ErCNZHu@`2iyN*i$#$BtMr?Ji&8<Ej2e+Uj`pn5#sB)?xR}f#kZ>vV9BI08w`e>pDF2NOTgR%Lmc&R!F6B#Eut!_tcbWg?V>Z(t_QxQO2FO|<-cr$-B!vG64bJ@qb2ILpD*y%=Y>kB>FE(G!U%vmvX2nN?uO8H1ynGF*i7Z?O@RUpjsB_dD4&wwb#PVW=coKV?HSi*BDcDM_ba9HCNUE`#X%ACUXrN;4wgDafz91T)dWA!cutFlo-d4XHHxlF#vdIh8hL&ymchZtaQ0D4CllG5CvsjM1Esk7{sw1bMpp8<1{VfD?N5v8RcScoH;z}nc7w&eBbcwoi&N#bnrp8;Y8lHo?LTFNXygca#Ke0YzK-4#LOpB{c~;djd{BFZf=dslM~U!`$hBbOp#v`l26NHK6-0sWtD;G(;knqU!!1y|NqM<Pg&(0T`>lC}k+?D}j&fOvH<D;Q&^U1pd$l-bKbyw_Wdin~7`lvLb!JQ>V1cJ~&<VzkB=rObRT2$jYOqA$2j2D=N7NH1*#Bzoh0@>y|5LWz>Si04lCl%$Xd)S*+Qmo*oOJZwT|tKYiauby!NntXgpLc-YwRD+rYF3pU|E1CslN|zugsoM`iM-+dT^5Z09Oz2+II5LFsn~6#cL-s9WM~k=iA-<jiZ~uab0akA=A(uF*syZ`U(AoD(c>-*?BKW3D1{SQYSrGKd-dYoYUaNz;dYje=!uHwd|FAJGp+;=jcNbEhjz9zyvw|rns}Dg5xj1nP@aCSe?a4rc#1>>U;Yjg8(CoD744nvD8)bAG;1nnw(HPq7RQ$q`939xPX@S*+ltLJfSyxI5*CWR#w=onTtcdIsq>?gHk9xI`-OUHzr=QW~R6CT}pKwa4f>YMC{u3vwGHn7UX)#nkAT>DgmjI&cxf~dIX|>AvjMyJLrkWc??79MOhniqc=+lT4sFEyyg^9u>;V$=#XpEO*!qk<Q@&ETq0xUKUIB?u_k$O^S7i7lb+dx*i$fxz>5btm+n9vIT*Js3)k6M*#w94WocnKU$MFya+Q&pA0X~#SH?u1<qmrFmxlM6J>8nab}fe{R?GhhA*pvzeV-$$|}LL3HiD;f`3W|2J5xl#p?<fU$h8$?y*aMdq*y9RRSysVO+JSRqAKY=n5Oo`4bHd3|x%=vnVSh%Endw#!Wd_*Kl#9RV0W&-5cOX_o2Bsp&?`Scnq**vPw!HiKH<O7G-LLu8+#SdNED<R{LTuG&#(ZgISi<yo>#2p`x=Oj9mqLx?I0IVX9m)e$T30pHhLpyG_KyBt@4)vpQ1nW49Mj9M2Nup0-b0Q`zXi*cpoXuU6M{I)jURIx<T5EXj3IF}?p#upa>a!v=7#b|lB};9hVJ)Cn44=rH5w4V1&TG$>^<KS{h+KV+ig>d|n;pQ)!%O~^Bv$D|YBR-GYo`2`!Bxthpkkgc-kZA+U?J?Ne6PNA?9Wiy-F07s{;euM;V4^nZkc9cd#edx>|@oFASEp&36i0_cas4U?T4BuT^E3WdY-Wp(jt!TOXSM9?gwp#Nnr}UzZDT0?DQHb<%dR;3a^zTrhHy`Wu<5v4%oG|{3LC`TEehoM9gGI`9t*}d@ZA*+Ty#pmU)}$PZt266{eHb0=!h5Z;<Q*R*J*Yrab&uX2k=m$7;ZoF-Xt7#8a@<_!BIm!{05hN9%*)WKxnUK1$YW-|hO<ga%Iiaisaq-^6)bmfIFpWF2LeI#-aV@u84KopkU)VtuxVRO%JdPI0N4h+j{2Txi8zFRhMtg5Os|8vIKDJJDqh<yDjlH&-x11Eo|Z+d68<-m2c*`H*6~I;5Gj#HrQNSS%mH{w4m)usBX7LgkviD?n514)uoYle24EBLNpdxJ<qW2<lKxt3G<Elo=vgZz_M^pIMEVz#`g)V}LDHD$2ET*sS!J$6wwpO_^_hximtVXyKL6QEhc2RoY!+Ezpw0qgfAuX9gM|B6#fHz#nrzUPh}Q3z)x__I`VK`0M~j=24-1jTf-fGvKfUr@E-OO#kK9HrzUZ0fuiPRt!16N;4a=uJ(>>&q>CmW`~HsD&&C#GSN8JfB64n+wC-4P}IvjG}O}0?qEjMnKAqFUxD>wy?CT7FGc_Tkwa!;#kQ3*yyOZ-p0H>3{a^Dk+T}y3kOdq@$2IhB{VMW=4IZ65wP|AqWH(b8IN7KoMUB%EHi^Jk7SL`(>yX+Vu-Jfa_pt7!iwGjUUDRhCLX(#ekSwQ*Cns$z+2!d993<$mO{Ms{cI;$g6&JOh-rm!LngG~^O!%0T-bWiHRiw`<Le3&v`yU`j`n&fq&bP|VerB2MVT|L6GX4^?uU`#ZA2lwY@_5-Pv6>lqAsxyTp#c}Ozg#n*1ew|wp4-mT!x3l(h1fT6dgY{FB;g018<7eumDu+#Qvv+b0a{>i5j_x*n*#s<000H*d#kWK9MGTBwZrCCT<4h-X?^2bt&RTpx(CaCatFY}I(_9%GRc(Eo04>5C<_1pQRO!h0S5sA0e@0qGeNVK<}F{xUw_M&>TI$omh^6o9|?;LVbu5_Z?4>2ZI)EBMYyi43ejy*GTtz+qs;<&f^Q;c-b&KR$y)n7o{#EBRSbMU)E`fa?(+jZ>p6+cD8J9LJyFY)I+N4ch}=;~$x!?L#ps*_ljBv-l@SpM5u%l9r^<$^WBJwW%+8Fy;>bK39(|83oX*E?HdC6@vKRwxrle?w?E$wCGRiV{cNb_vPs6dVRb7l86O(I#8S7#-PhHJK<MVO5h3x7+rrvwfJTaNmhx36xDdm}wu=f@WXI9w57~_$=r=_#f^f0ex&Z$!L-OWWe84;&x#IbWDZLAbLaMsLhBqtHrlL%|tS?88#X0im{mhQXWbtP<*CBZlf6&B2X64}ZxV&uMr-p`|^gYr0mHtY)-GAbA|<H=#R?x`;mXjNL<e8C7`Hg&BJK#?dr(sB9i?vNWq^q{tFrfuWFXrv>V_j`|QQs;p4n9$L1=0*eJAUlbqP&U`O>88qVD(rfAxcCY(O{1HGjWm%oRZVuaXf<s^P}|m)wV6^?k{?2EZEkonu{{s^uRd<;Neh3iLMZvOU^_-9hh##&*YxXCzmpfWHMqR>ouWmp%`!p+N={ue?eo?nt*@m?!dOiWrZeP@b84R?l|audA9K-{SDc^*mlr<>;J;<C-rQDvxo>fd6n9*1@X>vpYL?Mkivle+h<x<;TD#-l{mHh>Y%Px6FT%)f(-F{eax(1_)qf0`Q(;I%Rg{#pWP6;>xr;J<0v!D<;l$`J**6rz+-k7?ZVZ!{Iu^2SqhA|dxYf?_C6lz$-8(}5jYIEA_LObVEmP|kVQmNZo=2&z1b9zAm(o(=`d@vyLgLg(+TR*xspX42x85~GsHm(rZ*+^jJF4XO?T%R7-mK&0dA6Z-sP0WwiK-5$Py84F4>2m2rzonVZR){?4S<>x^EPIqWbG;Bm9MvqSC&>m0(^DkeF_9(wdijBkpt<_H!awXVgW%2wb%=b6Rx_f$grT7C?6{z?plhrT!?3e?y(0tGnY4PDPd@x2NNTiQyKBNcNd{ep**?j&6JZKjIZOnw9^nI95DC$KQ!h?|K&r2S)=MT=HFGRneqP6h*QW1$%2ZrR=d6ADrU7_yzeP21g^x^<9n6AI8^7>Z6pP5Mz2+}?DncHiv|uV+8_2q;o{@|MqUrDdz&ToAo7PWlKeh$h{^8lC?k9?<3%>~NNzST48yR6Z&@@%1>QBL+Sl8Jxix(4JA!%tF>Gf`zyEjJ@&7N}-6;Bea(}UMvyS%3<K^E+`Cw01+=g*My0y$FApDfgCi3QH_V_rdlK3xvcz=;yLibLJ`}?=6sK{{`fxs}MA@qJR0+iCI^trd`AOV9g02CAv2&4gVNFtIaVUEat^x()33XsDJ0|(*Y5D#J~!x;q_U_d|w2nK@<0AYrUuE;6J9R0n@uN)YaLS!m-RL|G17PHk6qiUABfBrKgEEsE|4ZdbkVMrJ6U`i3N@9pM_Rmg^W^>?hK@s9_0x#U18l|zR%j)fCasy=pgUCAygcDmB;<&f_45bmr<){d!lNy6U8A^Lsw5+b_-f?hzivYQ}X!!R+?)YDV8?tP*fyFGkbRD#|}z0JZhv6{fhk|km%>($O^w*e65Rd$^uYQL?Cc)i7hFMp==l^)Bjr<kZNIgm+KP}#=(#*NpLQsTAJx-E2%)MX$G#BYd<5hkGs=l@0aPyhd*@d$bmrUA)zBAG^rtpx+>4IhqbKK1UAD*z(zpp|BL!K&fjE(51!C}s#o{ht~XaHkYVlDfYbtd(aN)SC85(7yqUhss<Cq0MFmDxarn4pvJg9z3!tV;6`DdHxyWZj*jj+rmg_#(T97^=SMSmysO>8>K3wgy|&cTL~2gnr~IjSDfme{C?IXo%VDOa|iE`Z{kvE)B@`-Rqvo=^q;!0z3FSeJ!#`0$PW}80T4Kd&<n2&+OW7;&5)Q~z}GX0n7lXj6k}3abV|Mrpbtf3dvaq>BrEo_A_&}Di%1|_4CTIAC^J7L2IU1q$wXQ>I!FIrE(N4=mwPy8rv?L?NlS}EYq0xC9C&OY_r2O-YYpM^3*pPv3m1vYC-N4w^&#yfv1oi3wc)V#wX)HSi-zozeN4hOV-F7L$dO<eG%#T@z;|q{Kc`Z9eM}vWV3syWm!re$CfrdQ_%tTOHDSs5z>I#(<<nz%hN0XU)y?3F>N3bkLU@HPk)(Cq(74h^pVCAYp=TJraf{wC%nN_+tiI>=I_z$YlHIArW`SuN=SCpl{K?{F|3<S_LceXB;6nQ06mGEWP#Em2qv3P%ZWejv6C<R1mH`U*n1=6i!?rl(a`Oi!IuN+{dgzY>(C<tw6V|n-9yeTwcfp>~wOz>ThG`OD8OQ~4nHplCp`A_s=5^&#`leEa3Qm#I6FT|{(J9nr$73QqyXQo?YB%CSHb>XVdtABHKD2I2EX>huU{=|JgkLp007DoWE*}hY<6}0j%Er8cbB;&6;Huzy+qdSfBfbD1>by_Mm=yRb0tsIAt)D%`xa}#m=#)AMvzHa2h17hg2Zpt*pCne^05BRR<W2X=qpQ9Gb8CB5p@O-b34c^s>fUx#X)`}ld>U>Cxu9Shk`3#|iBH^V$u4+!rbc)6C6?TB?z$R3`1psv?W-nVnL-$ttlQK>Ad|BQN%4k<T&KAu{nwYzYs}@bnWrr@HLIuTLW;nk$SJmbAe$8&Nly<6ZvR4wEV9K`rxQBSd|l_puHe{9tZp+Y0)2PzgqolsK^(HRkH}4@K+SB+C~9{-2{_m#IkA~Aix;4uj%G1Yd5UhmI?4UIS;TLdX}QFY`iK4}mA&t0#Oc_&!K^gId>{3y_$AVuZH2~b`&U|=g@)UtZO|S|U(pwh6NYeRHuO_6tzX%-`qrLQw7-n)dEq3!7oM1U_dRo#0Nh@ObYq%`OAKAaKU-X*LXXdv1;K}bONfs4xC2aZc&f8Kqg%dsh+@sJc(6N8+^I~U44#I<NSVK;Dz_|Qfr4JCt||d9B(5LaD*j4rWe}f-%Cdu}g}^!30YdEOcV*;j?ytHDA&062lPn8W-P)XJ8LHV#mHpQDz+f{!r@E}!Iu?}0Ne}@q1B@o?Uyjq3)V^v-s4;a#@ajw|z!ncTKq981Lf#FI8Sr!>m;LUKYS#p($501}xse;DyY($Sm3&J)K<ICWwmAJ>cd)7`B7@<-OFm0P9Z5{>+-n<!+rZAb%|mWqvq-1m5wo@}xNNmdq*+V(^kRc<sP5v1V)QF-wF;G-P~x{?BMI`?nEktH4_YLF!0T`34-s*&`0l(L^u>WDwQtmIGS{YCUxbJx;i~_A9VPeWjSN8G^_=`=L3@+bi?BiNbv?1)h*Pc^>MKq>(P{B66{^A|C;X!}Q_SLZydfcL9X=QBWVY8l3Q4x6n>3m0v`^d0Rj6pjW`I@rt&EX1E7;w3>nqEZ7OeEnrCX}Uxr48CS-Zmzf3d~M53h{`YA`H*=>Hiyu`D{nZS5l_VToq(**ouNt@g0F=FqF+rp3mL(a{IAl!~{#lWe8|O=1t7Py;S%7iuZpgYT!wr;SeziwKTy2<|uUzM|p6S}VfJI!gLg9RnRkJEW19OOsam;XU-gX=%Y#?>%AdZGeL>W>8LiVEn=N)*6j^norLS0$*_6B;v)t$}YsCqV?KlvV!zwlK-E`uj_EU**Fb8{lod$ZiZeOcUFvF%J3_L#%OEjQW3*v-cN5~HY#-3#~~~ZvlDmax$RaT%-58P1pa~%%Rs#tI)DT8i?>*7-_4R43AZ1;fiYW51#VwGNjDI*Q@(?Z&RahOc~q9b*Tr`|9oDmYCyCSySPhKNT3YP??wyg0-x*mFAB1Cq=_wNpuh))MO#Mm%p@XD-SyIxdr%s1)R<K`Jr)BEmE;d6xo|XR!hN_I(LmVyqia*Gi*Ki{&p<HMk$BH{V)GY4D39-gB;_!tZ<h_P<$Wt%(0NU0N_iEPKGC*Ah#HxT(H=0P^rgTSgGiGgGaPWE@q2It3vyO6ASQZ>&({;fk{25Nq9~ESDkrYh<){cQS^?T{ZHPb;q7@DFEW}`?JqVz4PV;DNy=O8;~lRq%EV8%BmRuVt8wfo4kXu>8;Uv#pq06UVH`Ee1Fv~nZp@TS6z8o@dQ`niHDLyZt`NRC`2U4y0Rqxa&hLc=rV5<7n3TOw4NsGv2ZvGd`s9un%6b1yO_WmwU~{w4Yj0TT_7WVjIQ^fBj#o!_VOk!xp<>S6!Tq^5?@O~KWfSsk%0GFo^CgK4ytUf9USQ)ns9EKrI8O1H?u$I28&Sy4QLpn&15RZx3nMh6|=Sml;YgRjuK<8I%&wef<N$_qXiWhP)8YK#CUrZU0s3Lha2r!PcFIb;JrdRmUDB}#&Gn^W8t)lir{oQZo4Rfzo#WtSMSQ8PjmQuD!P-PafrO0irH+Z!wX<|q-AQ??jQhgw!dNlhDmeDM`}E>74s&n&~o&pW|#(4QtH=9PNDs@+F}^%d|UIAN0DSq(zobAm2@V@9fLS9Ng`fY60d`PhFVp5tY$c!yxH5Cce%=Se8A*NoAHHtzOKn-MU4<ODKz%RONw{}kH6E;YH%LXTZrc}m%5?ZG@x6)`K6EeO}|ii9@{JrGC4prf4S$p|A9F>eu+I|^=@F@c;PQk<|<92LnoSE1NUT={vOt2a;YlX>U*iK6T8>Guax!@U7`_SWW^tk>O6<w!#ORU#!x7mxt|KtxY?m`i{tHVW_L8^^NmAsWa$6?w=`JLXM<d)KR;L<DG5s2}$)ouAgY0M;)QqZxluGEZ(YIgWmm`UUc2JfCC%Y5pCvZBFW-H?wtA-KKdl$sqp;?+V!rM0bI1{TW8z8Ii8(B5j3lo3Y#y2)SfvfMi0h;_4&-bY11MtFR2K?hLhq09MFGi#BWUVg^k2_v2=!kSmxHcU}fv=cmC8a%CaKz~4xVKu1Md$glk0xFyrv7o=hf2aCoMW~ofdH~T-YvYxJ)#VKS(N5>z8w*ET{BaQZ7WN;;Y73{3Jd1Q}h@%s~aViv0=9VS5%@#wq@WeG)NZ8ha@3@DaR0E>3vmKw%w?got$x|jTY8R^iRLf`-=)<06PAuB(Quoo8xPrBr}o{PC(&VCw#&}w&6Cz(YZa$1Qd`2oASR1Ldcv;fK!k$)e1HYDy8bGIuMzhe=e#761A${XjxSVYjYsg(SU`D3Z*!jxR~&8Ck<AR8}(R>@$hQ#2zGFG`C+j~{@LWFK;;))GQ}n|^U^AwI+79J9!#_j)l-Q&_6dOVIw|dF#M5mJ>Ee>U9~5Oqyjll>{jHG96`3kOBa5vIJ*hSYw4#Gfz;;jW)&OIhZk8SyMz14*u#53qXD(hCEVPxWW5{6JRy%*^>1=41XL*D!&L9hE1{BKoF!zMKo?V&X20PH-^~Ta``ke)~3koG6t4)TsgnLjvp+SfCVk<6aCg6@B$?*oI$5l+=E3vx3N_t0Dxs{x5kX&d90B?Oyzr>;xmZM&wB^i+rY+A_A%~jXJ0t_Cs0GC%Y5slc)b>3#3kCmeJ4|+9p7FUZgDtrVE#HFs_YOBH}tHnxTH!pgrVd3@>g%W6fty(2Ar4I@jf7Fbdu@(yY4W@vgJdZP5%7WbsT1!z9)Y3Awj^!tA$`+&1A@^g^PAa6%tXVQBm&t(pf7Z1|5vH^p7d9MYWp}+^t@8rKq^M&tZX8Hyvs$MC<qJh+AH#0pW7M_6&v+Fv}$Hjp9V8+&PA#%;UviH2KyD00_F?9y)~}XWqH6C+qhhR-_;PbU4h*DwjNY<RdR<qw@AiT&ohuv?Ee~_m2Nu$qxwM+mTX?CyY3g#`-l}#1p6$v=0=8d1DlT$n3<PKomfcSgTkuP>@nu5P|ojK2MacDyCu~gqY2h*D2m+MYc^SVxp)S1LHjwb!43hhe4^A59pH7X&Q)}i+P(or3>7dDAXO;Hb={@%zoi)PPQ5la5RSuYR1OmL(1e3+T>E$;E7f0L-Smc>{|l!UmuwBibTe;`>|PI>|PRUcnP9k;}x2s*73ezW8aJxPj3|Y5HZD#hZ<~Pqx&ob-$x2?B&?A;{tq@;VRZCbQz%{%sp5bS>Gg)xkpy7B@E8UeBfpqVsb8^T_|fgSL`k2DfD0NicMVfh(KbhSu_zG6)<lb>w_LXrT#RY9dD4?$OpI8<NOdb8OlyP|LEQZmU>4(nuX|q${r@@|UvSIZK254-k(UFIfHokb@L-`|PQW8TFK2r5*Mh(yy9EXX5)Qu^{IVNv0inO?l0qjgSa!%+9^LNJ20h&U4JZ9!;Qc}>yUb5#LD^E`!mZaQv2mK00Y@&)<_1X*^J9>QP+ZSg><~~K)EMhrkQOP41k?&JKL_pnqUSkK%6kTH!dAsp8_*m~f*TlcxUsgR(T0_D$N~r*^=|+dklk_4iI@6|c3Wt`PrC_!e*)4so{~z!c0)MTGXnvq=kk9Whv6|x5PKp%22L0bPr(lsfOXqpb}djC&p8%f%n69mZ-jZ#-s{FrSNm(bG2d}P$@RZl0O1v-%ixmM`SwWkkeJa~*hfS-Y>1eCgMQ&%w>AI^vPZnem27AEb1r=0+Rz_ub@V7VQY-BDNjtj5b|LKM&s<(H)+~SFN5h2v7|3Gz&==p+3~NA=hhP9;1EIU$hnEbqv~K;{00`!578-nXkH$HNwh-Y(zCPQJ=VhuO0)QxEFX(A1in9j#`m#a;G`oQ%Kyuklo*{b?En~1~uh$;K%CJRcH`RP!Rkm^K*>w`W@wh;y7RA$yD#lMu7Jw9x-f8yH!VGD5!IW5=La7*?X$8;ESzad-_EzY=`!uQQEe8YInH#b<a5$43m4bu3bhF(VQat}F9%iX6j-Usi0on~_Q>cK&gF}tUVvLqz709JbzTM@3mx$EES7Q_FE!0>j#4@-QGTU$q1gyeB0aB$|6KN!ui3Q=ponLklHvqgF3&))0&Ne{dtTT6{yPLIEYN|+A#4hTE4e&_9r!i6;5)}@)EkCXg&?SjF$P7rWdQ$8WhZrrp;uvkG6?w5jLM;(%4Jr}oT=pUU=W}UkQ)tw!k$ua4($8AIHvf24T6-7~n@~}gouTe0&tCXeA~?6rIOwtDJ+!hZX9^M=Sp?hM2I)({K23ev1QQ~e6#A>qo}v$%X!=K^E3_tPLD|sW5^Ell=x`OdboBp6X!E9h6A3pzgX*(6h=wZV;cg7-vC388DPFsqyDZ;rwme?TEmkK5PKWcsOn$tn2)vyb);oZyw2TtrmICscWh7A-R49#wwon%W=RFtY^D#JJd<g3;lQiIsDKU=P@D~GN3mn-F!<ICotND1$T@#VWTwpjZWWmI}`W&*L<1I_6dkod#jD9igI`&-Vv>@tLj}T=OWiSlP3ys+wUHq+3DtSFj{Al%|n;cusq?{qVBH=U`DMt%kItV#JBdyOl^d~l9Flmf^sW0ToTQuCi+~B<n!l;CRW#Kq$7jz+3q^M67T2mo>0~xJXGbm~A8+~(>NV|U{0%oX264;1m*UbfopmV$H;83xiPr!+Ekv6)f_a(|a>yLfvlzk+xOmSXi7uj{c?8m%c8BKeT$9awG{9(di)+=#}lf>5f??CZ}vd*%zh_CCL_Y#hrzH`pTdCby~KL8*0>!tYW>ahnk40+-(7(3=fqdD%@37os?Gi5!iW_dQB#q*GcNKi2K@C(XZQ^!_|Imi2x^HK8(%$dD9bz@_xFb!ZfxK<5uc5+pKahj%{q5LY{3b<UkKrw?zgc*)aQt86;zW|P;Y85fALJZMfD8@Vdp#Ia%uS!P>q(b95p3&$#SOc%++d#w<X#6h$bjKtYktcb$9QRjj&KNPy$$p3Z?H6mHpClv5hxxrhs}M1F_7*k$L^^NG7aw!Je7PeeZdoUe*Qbz)Tf}#6e`JT$NhW)!-kLkNwaLlMkK;T*35<CE?T<KbmRAU>4~3X{=zLC1JkYJp#KRT5Mme!J7Pirl-?~zj#BCpwc4<oRg(s<(N8k~@`<s-c*glyB3xou~fQpmu3=z;2`KF^QS2!j3Z#KgkO$H{D%Mux|herTR64L32D(?59F;6IRh@qy?myo*J!&`$9-e+H#Co1*CiopZ*%DlXMCxEfPF9yv$N|~Q46pCcdAriul<_(jX*c9A8cSK)G%nz3+@ZBN;KQHDo@8SN;Nc@P<HZXc{jFdtj{X$67&mNXS-|@v+P{V70X76oKJ34=?vm-G#NgxJYtt|nqi7E#lrmf`QaQUde-BTW}N+~@sioLG16g}2pG}Z9ed|UTBL`GbavcZ7HF`ue)UD0FOJi`HNK)s1HTY?qQz)||fZ(mtkG#m34?m)A7hWEnvV#&qAs#)0dP22hO%8sxQzp}fM$zQyO!KEclfUuh>Qetb@2&$Tm--a46)cuykLtW#K`mM8ae{_NzAGnoKy$78T(>Now2{8|k<JZ2mblb%MrX$itO${2QZT`k6)GmzH>&#hd8VSgwaQlSd5gQ%<Pj7t`F5ndfHe-V1u#1xRG296Qwh0==t@3kw7Bx3$TX~+OhQcH-tr^y68LH*(>Tn?}l&ljyfv408J=jG}Ht-1$4ENmsXNJ|{$Edwu2EE)lgI5h0XD5Mrp!kEm8JNWTVem+6OQKL<o*{*lAjO!pS@GEJ%8->DjrrUN6P&9=>b<JwPID(1Y0H-J+4b7cJaBz#&?LbiT@`n<ARb7fPenr;4v;VB<%oA8?GFh9BK0p2&T9Y_s!~23H%uY>x<P;DHZ23jiES%mJX`xZi}FP)@wh;MU-SCJm#zxh20gUd9oqPwFM$g{rj|!s;gR=mhL4cG+jC{$A%ZMI+6pij>aK?MV^fX5?{csmu-SLbI7q{>nde}tW|8t}mj)m-rsD}};w0NnaSxrb9&vWmJ?BL1M=D20pky8zv?7|!Y9-3^wH~D)9IZ|sE_hB<#}Tu`F|=-y0S^I~z$#y2uBc)>Ksg*W#JUL<F$CSjunUGMpzE@@x}PSQEtYGg%6fjTiUpNKAUMa?)ZT>a!4)BjVBQ)oaoJU492#If$V@eFtHtT}*t<w=tiX9L2VC<=rz_#Wii89EW)xiFo>K-wj0tOiUx-FliJw!71eFo*0^~dEok>Ri-qxj_2*UXwVlEkO8<Wq2Ji(Fs7TKAW0cCpw{`7PZ<CQ8^w%P_kR5}8ToHkUgf^BY0JagPOf6+1PlVu=OmbnED<<nR<XMrEOG(nQkg^t^ov#PxoP(RIXH)ei=;%L#w3zE^4M06%^Jdze~&x{EaR+;sZGoATR#3Hx{7~R*jbD#K^!RJ)bV2sfXl;=f?#W=L+8=Y>i)w(GPuUik1GRtn4s-;i_2OtfB<cJV+uTLBUU)A$8Y|a;SrVb=%DKQr-hg;|+I3`GhFNtrFTF|mEUf~V;7i72Eth?-mvZksuv(Y#cWN8i7Ah8iLHAPXyQkC|PV{3eU66}=W8N80d+B8vLp;SU2SZ!nrJ}7Wn9w1!Ks3)*XE!<jb7N^8H1Q7EoX*YazOC`w2yKxqRe?!Mos1FE4_4feH<2HyEO%#EP6bA^v`U0S8>bRcpLx4^x8L(=t94<W13ea;Sg4GkDyK0I>_=tLe+Is)9#Yi~L%mFTQ0c+gw3*qI;e4>2c_Tv;4R2Crk6&FGhI)ZKR)?k!w3z#W(>SRD)<jFUs#(cGKGt3p1`J&Jq{0~IKdWOT313^b(=;{_a%`~b}yCKosNjO*qWWvP<0TtycEvq%y3yQeV!@#&Ss!)t}<IZs+_`5Wy_?t+Iudq*Ol(mDv&T|L39>080sk`DUTNtP3L^@MJJH}V=R>v8Xl{r?FxZzsVq|6hC`U35O$4yxtT5+V`0<Kqp+MUNS3V_EfL`O0sc+3!4JFBh}j|BfM*%l&PR2&9xeHSFb4;ws^URj5gnBM^6T1CE&NUgM}-<dP3_3o%+;_RR_!1({27%zg+acfh6%*k~vzWssDkJQCo>f6zHI7h4IoQFDB<ssZF!`gyr0%J<%)UiMJ|FmCggM_rn|HI&|RNEaoa}nbTkZ6sEV7KKNNv4md1F29ac~dpQyPcFcvV!0_;UIX&y#l{PJx)Q2jluLal5sSVuZ<rJ_;Pxu%xeY5)rK?!;2)N^pZeqXeKI&Q!zdKV!|TSTi1KPsEyj^)t{9C?m|Za7FQ$FQP2lj_JO|5aya{0efyw{8WrEhGlWTh)X)ab#!j^WDzV0P_iXts=E|~T#b$v<CHjJQ_Jqvj82e}!%whM-{?BlP3uA3yYJFaHm(l|DXOna<^sLWQ|W%1~&PSn{{FmUm~Ne=rwUERzdJl@sRu$EU(UO3=Z;<Da52bg=BpCHk?yfkZl-vVUg->VaY)Gf*pz&g#b`4gGL3~M03i8tlUUpMsq(HJz-n|UOBXt;a}_PFtG*aTH!43V_{WK9aiv(o79@Rq|&rpq1VFEWzMvNgpqkZTRS=$OaP+Sz8i_E-dji=IYV4kBoT<FpBNL`0;a0T_|1Gx7;QXSxNq*a$0AIg7T=em`<}L-DuCqODR+#{591Ui|xGCM)_9ARJ1>)mLC)CjCKROxVTEyk&03#^jQUHu&tGs^2G_gNURF@%Yyr0x%I64B4(+46LV9W^;$#x!4H~mGQ3|%#0#VVGvJqQ(F402YZY_+{~MUiu8~ZSNE6R0oM<eFa$VxmR)Y`28P?I<s$bpYy%$8)d(PL=6Le73&D@2RVjpah`e~vvcLBSgSOavCRM?YZ}V8Fz*1lSnF{^^4BEr?F!X-f^ig`-Y#m-%IBISm9{CnQpA&3{*l>L|=@~gN2p{s8&B&8ytbP~Nkqv-d7@&O1(@L;s!@TTtWARTR+#=g7BLT1wPCpt1;GK(bnvf5T0&NULeE2?)D?ee{jzVww`cVoyvu?|mgBkxeFzSv8?gM&k5An4hLZ%1G$(S|&R`OI6hXB_iJ7-bU1(df#m|XLu=YamuF>SJN-N;714G63RXc~JMaj1`mvVw2WxX%%JJx>+B3~;l3M=nD-R6QwDXb>-TGht$OeEJaoLs%(^pL)XX+~p|RIz=Yx{zlu8-5IpnC%QdR=L1{R8x~g)EK&`Yrr`BGTZqI>fa!{OrGMU;P?9|tiICca{5-77u+YGAadM6SS7J01p-w=Kc#k}PB;=@2oFX?pZ%}Ew)Yz4Z?%Kl&GcXCEdLk?O&wohY+>Rl#ANn+m$)({Q`~Zn9fU@GnZrSJuuaU`*=PYKA;le7amvPZai%wFw<=5#z%g>Rpu}1rcU{APt?-y8vI0dg8ejW#5Z1h&CBm8=;XqU5a4^s^z?3pCP-;Oyr06NxEdB9}EL;T-Y*=Xgyiim1p_Eik+6(}(kfwAgrdEa3k0~0~OEWb;dfe8RXoMFvr;z<Djw*_B}6r>~i64HVdI--k^+V^xR`%pd_kRaJgMtn{7C!PF|&vlqc?Dc47w{bAn34P;WV+PSQH;kTG=QIi(NsMvOPXdwR&?0Nuk+WyWIE*vi%Q&=N+uxPgPU8ja6&MH9fykTZ1U~^kXqX6u(DMk4x43i|#OxR_fH#xb4g-TLo6?rzqMvWMIB_wBu8Cex+sKJEfi$Ar^$gU%ZtLP%1nKka2x(hw?xtPWy>nl~91bD#^!g(LHwiMqbklCFfboceCaFnGOKNJws#2478OnoOiA+c;HRQLp+qWY4hgyiDolutHTerC7U^(Xu61_o_eB|dsw^qW0*|;~jc%NM>#P-Jh-&ByA*pGAGE2ffWY3_(JSaHE&Q(>}NFggML4{cLYFyxdt!BLP``p$XD?i3#rLC|4QrtEjVLKznFBFB?C<m(~SR$d!+Dl5nBP%(4;4~}t8V;RlCsdM(Ul?$Lms%sX}3;7YeBt|WL^PYvC;7MYt<tSJki8|cAns`?Z3{k;#z^<NMEi}`GWy!ciI64DS{v+O9m>3Z^w$vyhDCc{V4znP5I#&ioStKxt@n{K0A`Q;#HH@ochNeNHJIKt{6>5jxCDxQPmSWviDnL-&fK2U{6s=Z^+SFhH^7t5Yfx~*wfbxh7WYq*iF#~ul5_Jv7Lt7hEOt*XqaQJ0V+ToC{*&1SMm3w0bnZrct*bw&C<+NadY@nq`MI~7RDVlZp1LX)z>)_nv^f2J-B4V!vu570n{#@&8u8)B2O@!hRPt6GR->&Ez7V1*`8p%N|G?}Qy+rCq%qGJtX%(3jja%<lFVtWty@O=;8clRK;v0MYsyr>y0(X<U)rizg3>4Kg3+EcFHK#o{CJUwR@%|$-0u#?-Gkf!^SQt)d6Y^gtjM?0mLM3kWpLFN*K@q1A}zaUX$o~5^g(&b~i!8FEY?bip)aID$_ZCb0z(-+lFXb!BtxH393`udoKiT)XJ)n&Mg;MyO!at`1HxNe3BLV;zWo7wu~Kd6Kcu|qfx1vSV$!L2sS(=`&x0DI#1uUsYr%J{O7-~970>B!T(4Hd!3@F|b>MS+5<qEpnLqg2{TH0}?Vm6GV5{dVCc*&iI(S#)@c0iC3%XJ^D2M{TPmoiNyIKvEywP$~`H76{$ig7g-;)tfM#Qct|jBpHC#ff~pnW=HAbb2TdM-Tg-e!js?^)Y8M97zBKya;V=kS`2N$dj7@X{g!nOTon!6IMfnTN?`+s&OH9Qc};D#g=m}xTDR9qYl{WS3ml-ipTCR&?#3Wub%Wqs!hbPVEv8uM^H$~r0M~O{KG|v)E&xyg81MVfkm9+(m#Q<!0*(3$C+q)&*uIwiL(W0Y5o;TI);S6CcK*^15TJXgwAG<um;U=`1dyJP-|SP3vgZ4>-Wsek&I+0EaJo_AW;XI0cUAs$_bctUOI4S^+H)$sq2q}0Bgc|zZ$sptocYsWs~kFmrX@|qHAkP_I$(KsTZ<N9fB`|PQ&%jN)Ua1X3h|+57dg6FnTiXXKRQoqgn>mcGY*)((279FI5<V7NPX6joM!{rD?dwQM9<bn3)igM454YmprFQh?3J^JbcZhh0VQivw|qvBadGn~afw+i_mcqh)mmVyRJ>YGZW_n8k;u;hLd<@Zy$f);AYnu}J(eVPQC+0Dj>p3P)!M@VoQt<@|3?<GG5UKsVupYA4$D7)Q|x#g=I9W3KHqo()T7%1_4n*Z_R4vFE_{BJR?&RQGS*&|SYjx2Ov`A#$r3Oe%`yWsUu^0Zw>YYASDs;gK0~PO13*o)RYI$c2)Jb<|KH51)37c!6WA3==Zcn7(2n?XfTDa;7%lW2E7%Fw9mVBj19hlLpGnwhgd274Ny(#;1}czHzg5=x^P4>BuqlB@*@j$#@uxLyH{)k;eFu_2=?L9Qa!4dUF9VrL=$4m7195SxE&xM_Th51TgOaZ^Aew+%EspsXlMTI@>HUY1;Mes=4i~kK5Bk1`fFJwkZ_7l)r!V_fXdG9RK=F0w^xcGS15?_S)*m^xU^)rby0^zaveIX5cPN|HgdHT$?a%Ykg=#AYwubwp!*|VSg2=>*C&GxvX6^~Nq^sIC$F@|B1^()+DJxU-#B|7u=hV<hT(kXL9x-g4Hj_BIUlb6CFb)XW>bQXI|A*rbtV4vFFTN^v6&CwgYN2qt;$fjgUi)+yrX7VHNg(`zb{AT7E!KR_uIDhqGBVS!#p^DEG_<ZwZCHJ-^huQdV1brksTDPbXQIE=+9Vn@*SJ;?t^wlw!&TI=dqE#LAzoA~3p1lO<7=lC`>hkrl@U%;y8h5o9!8XfCtnLgh-2A7-;+boko=;LM61OSaL&SG<R^Fx!R)oh<0L~pi*%S6t7tavSCd-mTHc46k@wAG+gGpsbNc~MlGpZqWElJ%lD6ury>f8nohby$!Z|~z>oHq9q(Qg(-~+KsUlHXS{D;LaUw(?75~r*t`+&7}JkX~FZpl75ULF7I?BMuA4C2p5!+(Hyblw2O9bJg7-#`R<V&rhgh{9k=?CeQeD08}`jSh9(+#}&csCEXptBxe?Q$Fd)^E?X%Q`zLf{Kwb9)r-Z@9W7GGo@SM!vxkXP`+4*K$B5S+R=6V7pefnAGcbugjz@DjIJMAHIGXJ`7nj6uGQ@_tRK=7RJS;NxE_zdSPrU|Hzy?(VNf;k;#IPh}a*xC6F}*?|ZMV2vFwe=D;&w@)ghvJt&p!$JF-p@14?5TuZY2)(rinP^MDaj+&gA`fBV#r)6ZyN!9D&u6Tgh`NH%$idaRb?CL=Fp)?PsQC09kw)J#J0HD&DXFeIew%(CN*+{VPyDP=9om`1{Zp@+2&~!qp^87q*uvS99{HsKZQflp6`5z!AB*p#0Hqg^$MKgPT0QCO;*x&~rwbPXdhVqJ~~#0}{h3jroA2&YSn#_VW=pLb*GM(J?AdXO&Vw-0Pji&c^ND&*-`A-ez>Vflp|s$2<1fR7sI4Zu}u*@Wv!{m@SnoKIUw+QeFN&<Ccyi|5l6j=RV;i_;rBBG(gO2G1};r{U2&AI6_JjE*U~3j5?r95?&vTu?p6uTbK@z#E{j_xlkWz(H*lX`+Rixv-Vv-&W1a9K8?3P(u$I!a9Myn`LVJ?8}3bBjl`Kj6@%d!a5gkzn!?=|dNa+~b&M$N`hp+x2goX9ni-0Xh|@5Qw@@dX*MXXs9nu92x)lLT3q5e^P%&qahvzl}!11!hE`~n!urr9>8TzEpM=@AAr0~goESkV-ra_9Sc!czW7WUn>9RzY{m(HHOR{!1pkkc9TS5Rlr4|N6(GXDIkwFzU@tvXPfTy^MG<EJy3PtNB<VWQsS*u(~7`kkQ$9p2>`Wqn9l@1R&Vu#?^G1lUxd-G!EnXsb4W)RIUoT{qH$rl@{+XN#$mm<rSxKd{38eC(o>E%!|AgX0<J|2yjRhNBl1s{;Abz<;cAu}L4yp3^38owenUVb({-7Cg%E>xQ(j-q5pT9vVJjfXkB(+7wHN&*51p*1IPRc}m?-P!v&^!BnT{cn!xW2Aj?vAF;RGx%}FSVXO&khj*@Q=x0)`M%?9N^z2pl8?G$F<Yr+>B@`s3t&h!Nx-E|ouW2AWvM-`n7X!*lvEM2;XPKiLu$~3izX$iSax0cP1@D~&#>xn9wo};0(qO3Mo#K5VK`&b$a$mGZ#lY=9+jBtB^&$x+Lirg&$u3EJP8<Pinrk~+p6}*P#DP*{e~e>iudFkzjfmftz7{2xv!%-S^kf}#B<h?#a!3n29|G}!4km!+xO};XLTb=zew#%KuNL0E>Fa}_hlJ+<5A(8V*aA)4WWU6doxX8e1M!foU+~#PT`TS9!~zGTrLb!SSZRXY%kt2~Ma_)s^Ki<Z4Ggr>-;9V;Ax@SAgW9)hOvJVsK~#O+l*fFaEfyQ@N&b2L95q3HaIA`HO}JN>xF0IG|9rM8h7N(_e!us80Vba>vwC~nxB7xHaV32;2LTzP$hOUf-OE(bTP=1kn*vRZsPQ*aG(-kK<}V#UvwaX*3Xeq}e8BAV5N3s@TYZ*pO*!g6Mv@mYbX~ihUjB)ewF*K*!*fGSafA3W<y052KWai#5U1iw9S737BjI)M18ZXqRpJI&V!r4>mTXp0dG&#W0cG-S%bsu-z)IYjT&OOyhA(+!Zy8rO^7<5K4P-U4I+YUVPnEn0#)K2|jjKwD{HFm{91)F|QYqAg1H^M><|*ori#H3g%6{cKDl&XIFBsv8bV_r%??V?z-%z|c@`W8~AF2DriiV3xjNfco)iftLxodK>N=)dm%#5hNUd-vJu`!t-svp;y{YBPkXvCmzuS4Y)!NKh@HKqWoyqERp+zdka`uR!e>y~KH;^4DVS|)@{EFW+-6OX~JuyPD#CRW164ZExZm;T56M@QXY@srEV7J`@X&opqS<o6pxkjX*2j7Kcn>*M|XaUMqJE9qU-#tsiSc2gvH+fk>QT@uB94$FzmVK55u@B2y>mpTC^5cPxb6Ros)3FQrZa9_kOh9QKF%>fe&`p&I{aHF3*4|=gsaHwYpSrh-eIq4KI)sT>G05WWN0~V3&dxSKsice^}+Xm{S**Zi@?7s@*g&sr@(k$e^&muvNd1P;Qbd|;05mt<S2qvSVW$M-S^`KDQ;S5j_F~JIXSaFirG@Xp7-uq7K6x8m!`&kPL!<A+yV-1ezRn;&n>tHS09<EHeQLM@#yJ*PH_gT#W7%ILbxD5|D>Vb&wBs|=Llf<-t?*Z+HLL{~;I9hSh&zb8~j-zA;75reJXR(Geu&hbZ*<w*{)DU#s7K4z|%YHeOAk7SV{`Wx={_k>G|C@MfHNY3urfsu(Zs@ICu$xT%N;$V*Nf>T0!SAo8GX;sPiL%>43l6L|Kud*mCa-!!FI}NJ(Im~AJqUPc^`tlz=D-(!&k%;=mVs8vGzJgQolS->nb7$#OGpwlI6vYszcN)(dR{UB1NVtrB1DWaG9V3?^kT7dET+jceC+9fsD2QKVPR)#=(WgRV2AG9exuJkOT2wFCV6&Nr3>N~HhgKrR&3#8ry@kzXe9WdUJFP}2?bCfxt|12&2}UDx#UYBPjSaiuuEmjU63y|8ceT-ds^Y?GjGHP(w8lmEAzLTdH-7k7lCcCdOc#L4RzvnVP2s^x`74K>oK>O<~3$n3C9n3o$J?xX%(`*f@JNwH*A5?w=+a@7|xktIzipJWi5qc@UjDt;i}@Bh_72`2BbqPZO-c!pQfMNQ=EGtAj)ThhQOq$qZD6QnI}U%<t6Hb1z^MnD_yGvnU|{}X3*8QC6StGA0M)opLn*?lvXk;2o{@*k0l~<qSgYFu6bj7U!Of|)J5#-xlrlI37{bHmES4n5b=8?jhUJm{PlAaC&$N;hfRF{^=_5J;so~a<@Z=MqVKFg(V;@57Ur|YF@Zlna@-wPaR!?v0t5rV)}9JPExe||8Th)nse0Kj5i0~2!b6|)HPm**3d4i>lcQi8OwpAn_Ag&^wO&ydXR4&a&R2N!sxrhxOS)tWmO;8M*B2DuuyspAb3lo@XMCuY=Ju?NlyMcD?Wal$W*)xmG6bF_T~w356iqVMA81l?sQ+gO4NeT2gU=~ph%8a1X*#*&ma#27Ol$Ln+BPubSr%zD627P;e+|WQl=x^{h{IPOl&e0vv90-M*n!$MMT&-?TarggOTw<Lj8e#G0vpvkm|7TxkqkZr9GizYoSTD%MgA$4Q7ni|ez1LEs7{Ey5|Sc=DWx35H)BU~K_buTP}P!7%;fax94l=2E`U>@JYXWeWd)3ZWDz0R@*s+bO%L}4GnSBL${AVeQILW*fH7X8|CPu*KM=GLAxJZ?CQ=<vYw>bQvNuuA(w{k^tvi*+fB@i&kJuyBe`97WW+=ps-Y?d>n6U6qKmvev6L*dEvXB9+QR*pvU9oVQY=kLW2|^<m?NUawkTU!S4NXXEK%bhC9vGA`iKRXCUyuiy3H&KLMMmaaLo}!5J-LADic%Gmd4CX9&K~4@+5^Df`sB%8CbOpWsTYQ@{KzISNn9}_uzuH3$g|>owdj^YoY5?{)s3?=Gz#u1;!?wo59Yy`MH>js9`_>eEMyE51se}R+fRDTDE$;fu>OA*>C8+l?@Sb%pJy7`O3eHw?ysC5{l$58<s?>69YZ1!a8eqG&dRKE?C?@520bAw;zOjbj}>zBOxrtz`GOGA?#j>pZh;bUh6Es+f6VW}PPkimS^riXli*J3y~Wp#uyY5RsT3UNNEBc#vbj4_md}TiuQHve;+n?21%R04V<@MBz;N=aj+g0ans3O?Y5o6x;Ie<R$(6-eh4bm}@@T7aNQGJGI2f(K>im1HI9YYD^-=UEQ6(;f@@81ap&{}2$`@z9wv`O?Pkw|9x!;in4>2J18M+d?lQ)zud!>OU*L0tYXg@~UehDR`r&lHi$-A6Vfq*-*G0@pynic#YsMK)#2`Q$V%Se{&?|G{g{<HGfPc2wtck3`EDiNa5(CCS?ZN+9@&Fk~2K)N#pwWz(bNMAFavR5`LWpqI#Yg3Bco-N5Oj7|E9Z7JwKEzq7kHotkS9Z66cW9wVJd1tFO%CZ`Eg-sgOa%fHut7?M{Q$d&n-K?JXZ*8@z^@!(?ZGyD>snhZinc#*Z2Vvy{EtI;PI=o9Q46K+RFr0kVonO9fLB>Uw6D9FV)Wq)pw3ls%B?&{B`Y6W-CDFIErZiby!tBvoXfhhlkbp42T-7(z>QDpe3F^J-`b()*g9{9<&kge!)G)?K@gm&x-DG!3;;TR-xWu2fs;h-**B9xgKwneah^lSWXu-IV;B4`rd=@CfzFLlPUANJZVWfOFmHFmVc|}?4Ij>Nz7&+4&hU`(O6>uO#0;81>1A49<s^&OV@`4hhOFI$Atz5z^%eDu@*Iwrx5$XfNYUYj9L0lzhUDA_EP|e-0lAd+(I4XSzBYpfOPnm2JKT`5j6ND;0oCvnFs3_7fDhfUU{2XPoTZ6tl3+wvqvwCJA!txNMA0kRnvkT+XMj;uKiwNBgM1_rp{eJ(xfG-rwDxjr=InMQ_)dUpbUhXCieLdFpK9DB%1-6aV=!R^vb=3`lP`sQuf=o~{jt7W;?te&mPp-@)bK#e!`7MpH^$zahoXsNS0QfIm=(JG4eXf;*h3C>WiUeXm5jGA1aAgHv^f!v@YW7i5>*8S=U<hfV0agIJXTX`HrV&Lln=dv%suJyzJD{*bPHm~2&uF%m9Q&Ilp!erC!7%)E5NwCL1`%DjsJY~Ma1}~K_n=4g1~__zq4S$5n4EOx%3hzxp`CGjzjfjT_d9Vx1NpR}FH4{MaJK7*l5293ghi<>GL4qR5CGJkrs<(&Hg(O>)0?&p0R*`-x;(%5fTVjpaSGst-WovRU4A-&A#L>Si%tef%ZL{%2x=60f)!AQU_T4F0+B@9LhL^(<|ktEV4+H>T(|)tD#PP))OfYV^^8~2_q3<tRIZsu7o0#LJhwcWY%Og9T`zd9cYws1F#-P47Y0z}wM+%JT-3{Hp@K4$OaJ^ae3{KnB;k_0)KEbAl8ksK-1UapK5Eefd@aiE%sge)a^0BXn4xrm!Hm{<*0VGXp$U5zz`Blcyq<gxFESqzhL+Vz57s?a#e^nvp>76Fjys?pTwuK^8i$Q5uQz#9KMErZP~l6nS*$lBm2f{n=q^Yp-S5)3H!}XE>zCSH4x8LHV|exvS;t$M#K$A;DcJrW(2><V9)p`_t!!>Jl0;521(Q2D>=AfZLz_}7iMboUzo>?{`eflSvfh-D;wWpFm-cgfkPk-u{;6oHUPtX$LvIN*Dln$OMrfJj?Q3O4Q?15S0Dp6do<+L=6!)S{R}~ZcdbEmP9s!gB6}JLPdN3D4;EsrM2(ttyAmc+m(hxVW2gdY1o2P-J#TNfCzghI4X1_B!3;wPIG?PU=1(F<+L`o@BlFH3~+rN+kGt9^{gb-N)XaQUS%*@m%<X#TMxHMu?(?tIxp;vdEFYE3947m-nCW(tXu8~U~06Q>i;&yb^CTM*mEViv5gBHrmQkyv@g77`mOXRChecBBS6PNDoP*DKFW>FxhX4*E}*WtE1K?9pvQkG~WG(i)hN(5Z0OB;^kzKNPBj*9GYC7r8kqN>}OR}A$<|4e>7<~*BH3&<vRT8e)KMWs@e$LD{efs)&5m+)Uy65`w0TN0gVcC9g!KY;+KZa)arl06>Q=@j8AqFR)eilRsqHxg9h&)Z@I=JifU^t5R8?kVBQqI835x*=4E>q_Vm5(+{vF@eLylrwMUg7Z0un&3xi3!w-@D#J$86jrwyLk+`pNxL~KZSTH=wALAG)_%JVK7BZ){hn5OOMd#?4&PdsW1Kw)^_9DSSztCWFEtCRXHN`oU@D49re$^ijr3|c>6&L<yG~f=f2SF7Ul|5y%*pb~|9^IOPe%pd#v@!GY1?31($1tl^cc~28jNo?XfT}w6ylTroh2BL8`;2qF(5kI-!^NcnZ3_UK0E1RKFJm#lu#=P5QMN@A4ot0IvL2Q$VUc}esB>apr6rZ3`Uv-v{IXO)fV6hDzLz7jqj8L2vE#G^`L&RET;q(qm()a{DFe`S@aDW_}Nz0|8DElj93TNteUO1x|Ufj`zqzMRJQGEH!@XA*J#(ytj#Ja6*4Xbd^|z_@>Cos^v^3op`+l9I#75U%Y=p4V8>D9;`>QjE$?pM@w=}3*>zn<nbta_-_D7gL?{%R;6i*q7sLZby_TnRPOs8s&nVrZzU$?|*((nU$@k7(8ZWF?D`GTy?}|EDJ{C&Dg^GnvDJ`wsS-c#+Q_bADjwCjcJY{Q#d0^Q|V0L9)C+Th%(NQ%D)bbs|kz~s2Csr?Q)WII=!!AkV9goL(I7S$E6mmZ0Icp}rPs8Q=q;E48$=vHt%gv*AP5%7nH2==5laNUnl1{mDU!AYFfrFLS_2=ED3#Ys#z8CB|y$*AjG!uM^N=P}@w?WefMPGGL9Thc%JnxE77z8nd6i5UCv8+<ay(RuA7aAAJofv-GXySYCy&TVy3O}=_{gXmr&9_k!!l8203Z<OT_Dc^&2G-8dj7r|*VX?q8Lx~^?iV77Z8BqiDuD4l{gCoO{mr~LtqcWN8lfO0E+4rnWooA+Efqs>BTApkzKP%g;dgf3>Gbthwk!0Q3N1ENxtTSRz@*S&;5tzt|s56Tm)99@6Ra`8<?~r&z%aTV)L%J1*Q^{ypE*2OJoD7u7H@&x)9St2$<63I?ZQ435PoFNEKK;&fGn>?UWT$qfQ}1ka<Fq=vQ!C2D^4UnFdx6rqm|$e)4r^3guto-Rk(E+OCF#q!ST2;06QRq6T<X3%!4!nn1V7xQ2?16SgayKb>VXM6r%NjBZ0kO&l;7|C*4t7_HJMp$N@%C0@Fn;3Qc7fKX{m&5|7lkNLLvBJkr@k26#xZ7qwno1u%b8%xxF&!ie@X!*|l{7X^cET#q8nng%wYbJq~$X`EZu$Qujg%ZmJSZR3e7@1Y-qqOsI-Kpe|QjiK+`Cf)P&`bweF268iUYrU5W6TL@R3iw_WE6Qn#a#-+n|J*HF~6QPmJrmETm<q}orbFVnTF5gm#uTjTbjVykRgp6!LG@go!IEf%3os1Dj-#8HfViIxkS3`rt_Eub|WDJ;OV5sQ!i<wYp#Rci|1s*_X**HON<2&((DbHs#L67HN$oB(XqY+yde!o7G1*;gNMD>SVCq*_O1o`*?Vaft%RXA@Pyj59{J?~D_mDHO`_xg0ht8~^fQsyoxOUoa(CG}7Lru;T^%FTcN@|yvlIIN`FHg5n32mpgH02CM`kx9hyU@R1j(=1Q?bQ)`()J(iJw7UQ*YkWfvou+iu7>wdehnm*u<?Z!0k_H_Q^u@Tfi>9|Ql9M_=3nol`y-EnS9Qfov*x-mLrX}{8#~j(!WpXf&#b3TVhnt=hd{fov)(dC~ErVEB5*HO`(_(JaG^*bs&V(@A^NB#BSdqm)nKHaMfG=z`ScpFS5JI^hl&Rny$CQwUBwghg7?JKQQjA*=(wGX`Be4O|I2MBmzKWbR1;#+Kl3bX<+68k)Z}U%cas&ZG0C#k~=~pZsG&Oa!Sl=sDgk5Jd&4mj3%if-!o$$2zzw|uW<avKh?5#1Vv*-qFL0c~#v6g;SvQxvyg149k8YSaT3@~?~UUEU+&@rLJ(U}=S7|@Ak<tC%<X#d(giteMLBnvM_=aIaSXijxNfY|MLcrrs8T9CMYI0OR`7|z95s#`OVbM^F6H0K=J$AlE!#>4|Z$(#8})+1p$BaQMbRZHd17RRZIR3Dgh*wt{(%JqyW9m?Vnt~A^zfIX|1C(3Qi-4s-rEGWJ!i}4_b_{UfG`m04z`xJ7eyUEtLBhEI2NK&ccw8UD)0NbLw+w0+ZDqd_fe;mH0Ox$h#kPqFt#~3ZoFRd9iYZwVFMxzS&-F(`FXeY!wm&+=i@8WD7$mA2ttss63QRw52c(y{4L_)|5^kQF4TN0b8`BVfrsY|iugH|Dv31bKQEu=6^kPR*!?b(gOTIn8ejrs2DC{e3<{vFnUs;}TOr*z*Akn}E1>RB%aSPxdD)U`4^T?tgCv&<=tP2D@U%9-WyLllcSC?Zq+a&B;%lpC(}2U-;w&vqnuW<!Q@(z>6Z7|O_J1r+`amuR4j9#drzNJpsd`@7cN8CyN2-ujzkpbkn%X}Ge!KPor&ft8Ka#JYari~29Q0=6f?!;cG7=5@l7Pz*yyo2$XwTzPa{!>W;r79e^RRQ&YacD9QF@F!#7uh{vV(Oua-_mRLpBhPDFQ<OE%T(EqTxZtCfH$tKpV!qfmkQY(>2Pi1=(Ktr&MB^yMs(CdytLJJ<S%ssX!O|dREi2RwGs$zuQiFDO98V9OT#;uhl1lGkyAUl{gD8qoa~7e=4qv2nilDMt%<1*m(moO8HHFZT?FqPkW%<UsNHs1csb5rKw`9vy{0n`kNEQSIY@vOo+^`juWFz4#{Gzt$oytDfdX7GL#rog10O+S;+tPNYeEKv%Ww(lmW+lQK0jXCgc<T2iOpL8q{@KxF3e4!~+fa=~9nGVNZrQ$lg`R|jk>k*%r6r)mcMehcRx&~%2(VupCK|0Eg`fT8giB{BU;S84?$_lJ%n;+hP>ssq!*lnwKyDU>VES>;T;Y2#EAewlu0kB@`(P3fxAy}Ula@FHt}qsa@d;KCL;K*;3ql>#82zr6aLV}4u}Ql^s$i}LzRE&Y)sT*PbiD$!xsm2&Po?aiu-%`i#{Y6?w5n(^`g>mB^x28VL|`)FW-Xcx7;X-wALrd07M3BZ?`m*^W~V1{?~mLKM(UfTYQyl71dE2Uey-v(2^%_~n-1+JesVo^80(A~xhkb47u+w#r{uj9JfxkX4M8-}rpJYeYmyEgWX`5@|3{qA=&K)#6;Oo)+Y_)hA5}y)z^3q#O<$9h)QttZ@;wlAL2uWB`8`A}2&czAeoHvOqReEJAdO@8VL*J$<aPTO?2e)8M5o;B9$`p-O=%S#SqYuzIF6*45Ylsn=eGmkt2DvrCOZ8U@pI-bQYh161knJlQX>&@k5c?{vAu%aGe{w7bVz~CFOy%OV&X=8fh>?M8U!#fX?2TM2kK6l6Gk0OLhi7Ww8a`V28IEq?QI-=Q4pbw_<tt<*&!2$r+~zsDyxYjw@3fL#!Lm_V`3&DGqi_HPH`HINqq!m%SD_zBr}UE2vGt?VEq~J^4|a}y1%R5s~yikr`WYH_#DNAm{(N+CehOaRm=$hslyj$tO+<J7nk3j-j@YnL2HdO^5e5b!5#KPvK@{{WlC^bDF$0^y%~f4q)(Xkfi$5CtJ>2YO!Ky=Oa=weXrfYfDKdmss`~|QEq$QFm8q~XYco+wq_&xXX)i1OXvEc!&va{*o2XPyX3CF#R2XfCLmvtNNW*9&r)_%|7m9eP>b81#_V;Met;XeES}%9t4!VlfN6UoQboEonF2^)fFw?M`jCk$OO0n)Q862k^j=6uk7m7C1cD!VQ)$l;x>f3m@(YAopOn^1%jzV++q=*G_NWcY+KR0}9XTI-`aB;mu0ivDLr7{|1{GYl{17|N6CvO+#Q|PQwsR$J2YN)m(h{c%1xCeGY1(9&^G0HvE546ze_sL&>>as;?SltsJLlG|2{r?#TzTabp%!0rm3nLP2fqNm*sHCFb!K_4-y)2v0k4v>6)2e$J#!6=;98_|Wx~wqiewR*35<~nD*lH&3nuA`TFAdD=v_8IMaxcBrnTr<H%*LhnYJvC~W@q}i&;@(5K+A;3h!Txi&Gv$&ifgdv3{*~3;W_I(7ntqh77#)cNMCCzG?$e*HT=+aS=Il_;)h-;333Z0T4!pssl*iXW*MuW^#N$AC7a$gARn@lgsJGdu*pwUsegnXCS6F1rMEQw5K#r{`?Z*amScu!XH%!*yIN2%D06BOtE#inRlgy$7QXUK3K;hyzqT;AkV7G=$d?CXy8P2b`@~+7eci}Tfr+{UL_G7k3}T0U14&q;A0qy~j$A=bWVUl@mk(_a@LK39<%=kEy8UQZ=mKYvq#~#Mm4SXw-%lXVkUR3lu~;=B0|2{o5D+Hh1f2^eT-EXmSEV0E@fpcs$2Sq@cCtD$a!UTC@CtS;nZ^keyMmuMHL4xCs~;I@wiP|1`nuobbV|gS^2AFs+}D{Hl+%}p^5q6BHtK-cM9D=o2J~6$Ru0yfoIvRLMp#DlaNwUBq(aq;NI<ZP0h|U|!G8-}EMndBISG1#^G6rZy;+2UZghOdfP7X+3M6#MI&C87r;#J43YQ_uO&uTo>Tm<a;5fn*BC?mP-(<Hh&T`D<3)qlGEK;3B%Buyf`9cEHMb^>Mq--jkw9Nh(-A2fody~w`gcU;<F``j=k{yKV3U6C23B;}om$N8yZ{$i(Jjqxqh|YgOEew;Irpp&s2&~#i!VwF=WOSr4`-2R+4zvY*GeC*fwD>8k)(aHn9YfV_G<m}1hahPX$=;N8`yyt$Y*hRn0B6~u?GFerilE1}V@2SS&U{7FFY2``JjJ!i_iC_8b0SvqB+lsL!s3;xU^V4YJx&E?PZ6Z^&hmX;8)Pw1`9eTE)JQ$wi*DCm`WRs~8Ri&oEXisgR%;-7m9D6@WECIKoO2C?0t5sqT0feC`>~Gf?qtdZl#hvF0vj+EgzbF;k9*QfH?fi62eifpF9>R#z0htKC*^Ox>>}F02(^d1q(l|ZAf|#$X^?$WnV}{24sYJ79co%+vBaiC>JF8`xFpmHkxeBF@m*q)@K_=U>e02Ue#jYcDxMCIdE2m)FyCwCZtC#N?enEZ3fVh$p06Nx5+4Cm(pAh8La55OQ8>g9f!BO23X}=_&2jB)O3yg@H1sWSMs1-KWxm*Fp_JcU39JT~)5X(C=hjKuscEt0>-24a7oNuia)6Izk`D5`ufmJx9^Wu{ypwCdBW**{lofr#b6iZvB=N0DSduI2c>0n#NN(OtHUnW3xP9BZxs+!pMQ+yQ$ETz7pQ|P-;ZGO|$Z?R>5(g!ZsHknaqmh||I<VD>y?f3ODqRFqJL)SnivD{nuv8n;dq81`Kr%}Gj1xLRFuG=y2j=Ewi1(Odsm5Sk^bmM^(B<KWwQULV(QtZ7+e99=VT-$0aRjZal}&2uQR+zk=w?6i*aNE=XU!Au29~yN5K?T}#qpc-QwO(}6R8!y)05-^#L`Noe7%nmVcmh*(sUD{s7+R<_%2-#D+%_tj(uw&8rO$rl1RX~?^4Up!U)wj<V`ZDY`w}fOH$o9;%L^?*M(mN-~nt=6QwIHo9Al`IVzT~FEQ{%#1pKqhtVTdoRX@AG|4N8M*WNLzjmX%yPwyC#qY*TX<0~9KN{Vl48r^LXb9rC$$BjK{NUIgf$wj3VA}D<^Kz;N0gH!WF9uST2yY`i>IqL;OUnwreKcb2S2Y9anQHS)5p*9~BSu-KVFK|j`a#Ms09neGki<bKrw)gT0^l;ndW=W3QCT;eB2n1VEtUAgiv9m-qNA(JVtVF)=997-Y00`)8sw@;7gt=>vt99^GHR^`41;5l7f=1E5D|Cb(pB}=C;u6a3Oz*e+nMA9@ab5Zg)`>x!GYR!@;o^eqD!F`>5rLo<m*&Fg;wX4Q3grbt3bOF6NVeXpDAi=0q_n2yBRZ^QLOY`QnU~?6_dYm;4f20F}v{Vv^|MAJhEK`Pt8Fx`Ex*6YPWfSsZI)HAQPce2TFPa2a|C_fNxb^s0{FZ+x+mauBFjqk#+$f5>mO8<gMIC)=P_~(~+HKt7W9AFHl1#)e8!mXs{(qSCNJN*DnPlJ#%`hPmBO^ouSMU^N#v7s-3ht%%~yq(cLDRcMc}*&nQYT_GJ$+rs@q87O|D8>zFW3)?qF@f?Aoyk2)%}!GP0_sl~U_W#tyjLX{yIk?Jc+L7#Ve*8>*l06Yq?80Z7riTmB@?Ut-&z(8R=vHnQG8or_IuO>GCs`@VcFhqV3;lFZV5WqVvt(ia=oS}oF0BDA;qK=8pTAx*s#rUl*i71;6?i>ws?{neU!9ur%B}0&7wJ2Z`6%Q6vl4H&O&;zT+8)#~S!B38ryU5_4B3sd`YXxv;l*#ku@<@S8)!fa>0U7)`j%@}pX4Sgzzp*#Uo|GbS()eog*rf8N-z)W~FhcVP#AL&VD|S+8GhAY-z$woov!*zc_?|u$oDeySf-r$u8Il%3E#Izs`LP5LmTGqLvX=91Ew=bd<*A91hYY6VzRZVl5I4R(+F|lCi*)^jt1X(Gg3j$|1ra@Mw%3NsSsQBw2XkCvG~~u88}okK-y6oOqLqn3H2owq4%^<&hwS=gVzsF&5`-0rI;yf~8)LLoUEWMvu9|unLerB?X@(`$Mhu4so(algKeEF2$1?RglNEx?yCWm6eWjk44)?yvH1zX6Dj*rlt5@vF{XM}5B)j^4f6_qJ8uBFO!M{9)K=VfT{%WJ2K|Fx$22WSLnBgnY7zH#;#LSd*Dm6;7l0VXB>R88?q3g`02OH}wn_W`<RAL+%C~v`(V%tHn-Mi<s<ln1B#M2kV4lx)OLnzNea*V;_MK|&OCQxLeMzzmT0Cg^=r-bnV=^n-XH+Cam;$AkV?M<@(TfJZ!t00Zrg?3HM*`RZdaT)bc*)~2aC2O9#lPGv_g~WVtqRXnAGxrnx9)$-3n&;w=<LR&ZWTq(D7;g2_i4;&ndcxb&3A8141bUMps}m)ur))rypbF@~&xd&>7t6vF(-o88u{v3;dRjR1W>-fn28d&#M)HxXrej80l<Jh@jg7_x(r7eLAm;0(%Qyo7KP$5ubannv_IV}&N_I?U*`6#(?1h_F37i^jEtm)bmpI=={d$O*5uNARR4IrYSX82nhvudzq-TG|TX{&PlPaJZutF+!vmOdUKWY{`o{9X^Z377`pgEREb=t4)lZbz#Pe>B0H2d+wFh^iP&xk=FDOCZ*o75K(c%&mxK)c4WZ5Z};Q7gtqG0yVS#b?J5eQ$N`zfeXUo_VgRlX#rh%S4<WGv?u^B_G$T5{y4iO-(ZKfp!i0U5OW$r+%<-M&_gj<CT(seW+In+?llv;9-vT7oCaN0)q``Bv~mvyC?yK=jATsVP33I9;PQ|vfRc%eq_5E`xOhgAWIhmM=8CeNFYZ=mea!C%96!kyKBt#CO1LZyi4pS`Cb6bBM5Dt=vq?n^vLios_W~Z3#H&%SqrAb=)4U_W{xrE=U$ksR0c|&Vj)}^={!p@KKKzQuyKk4jE*lO;Kt+rBQu|Mq7wkpv=0&-f8FuMLS3+0E*3k;e`iH?@4&&jCBt0SA5~x6(md8f?cQ=2?ng<_?5TCCBg6lMVkrumyN2|yZh<o0Ggm&(>FwCF7IlQ-ubCPr_Z~lB%1_OPZJ8hiR+C9i()e%t!z5}-!*Be44!wAP{ctR4M#G(pjDiV*HNm{&0%V=<r8L6Zbuw7Du{XdZr6gEJa3d345033Xyu`Yc?N~Jw%(UdieJ_q`_WqC78iz4%(+Awt70;!;9@FMU9lq0cqswIYZ6E{}Vvav{gVAGb1|8i5D*eWXlYv2YXzAQK9pNsiMaF8Rch~k06Y|apdOkG7x+T{ut`uyYgccym)s(r<wTx=A$)q*Mk37X#Dz#=cs`e8i!}gdxFxx`?MO9O5GXydvSr?!v{5}d?d-XQzS))twX%OrOA7oW}8@j^@u)dK^gst4jo#H?Z$C7=|Cn5bnBN=d#3Kaoxq5*my)gTh6sc5aL3^IeG50%y0lD{5^+80`|$b+cZ!#c-ibH#H4m;Ez>f56-}P%C}byf|oRc|#5h%8{l^h#qG(>t0_a*j(W)KMH^Hj~Xh0l{68L&dfN(_-hVjakffsh{ro7si*vR04N=z$I1=E1BE9@bqrGfjj!iKQp~M}g4^_J-C2SX;{)~+buOl{v88#`eNDgJ6PxJr&)@U%{^&S~(!SDpItj}P`cLGQutN~8hZKq{>v#xo{P^E#rL;B#qJ-N51_mH$^$0NqR~B@&d<JZl95vY>DPjBwyd5Gd@P<Jxpr69v1*iB8#JVxm1Mft6u~2`krqX~+ISLe5HSvj6AM5wPQB+WSK1`tKVF?`&KS@qu_UUyM_+HU<zHeE{&ibRZ>oAxruAS33pIm#%))9$_NsJhNJ-CuK(%*A(#T5$!s-b+&z#pWDIeeaU5Zheq>4`#C5lrV0tOLJ3sUyE!t~%s^h;ViHTYp@FK|m&p=U6<(7;1%af%@omFDf%n<oc0g4Qgj#d<j<yCgFM6*qWSYwf_x9-CbZu3MZXM@2^BLr4xu(Yj|WqHeP5n53BgR?^|^h%CIZIYEywPu{M%d+*84Bh6nYXVGs=o(nk9EidqR7J;g^_r>=~5(;}v%xauAqftewBk;q$OA_nwdf2tL|F>G}{7Iw+zQ5h=%4d0XguojL16K1$YZ%$YzwWfMSs52uZ=1PNsd{B(-DL<25#s8|q3nU3vHku5Q5^lAxmRT(@IiK(4c<skN23RmW!*zUQu8kBRv^d)OJFCqd1TL;j>Ldfg38!d;iZgX*T)@Zr6Z+7ON>0O(WySKuf?-KuW@}H*2PiDqZjv?lZBW$=Jz&uc1p^Zg9#Z9p8t1s?RAYXZl`!VmK>k7lQA7w7c}I{tlve!{6o378NV0d`1apK01hZdTOG2ySnl;zsseJpZ#)&|8c?meVr7>7!pum|c?%<I~^sjhprMJVI+axD+Zb_TXDN11H3nL@&aMyo?(m0}&q$$nTSbGLs@CNZ(060{jZDmfq_zeME2w$Xqr0bXY`1gwX7}!gcQ3#o594+<O0H{C=ok5D|&T58#yVd#KaJ&Aq+u-?w-VkpjpD;n80oSR{zH92v4BY-UxU4GDT8td{QxwA<;`HDspmAjn5ifpXzDmc0DrhxGw@T`G<4rpyWCF)uWxWt?T{>Sz0Y$8-TuJys+Ms|CLea8Brs*0;FL@Jy5#Q*V=p_7d80#XY)$VB^{z!lDT*+}OJaWs`xa;l?PHdk%7Zp7b&&v<Gw>uiDJ}D`AcABsfF=?xkqHMIp_A0DL^42AifnY<0Ys|!gDi>uwP2$%28OMo>lj`VFp7lj`+!a72M*u<E-UeC5Z*kf2c~A7Zx(YT(OC&+fPat+dI&p)NCkAL8WIqa=oi24AUZMe@5N_HK>8wQlV@_PeV_7qc%HoAN;uj{<gm`A&2QvVGIkA#%toq4))T@)-xnZG9peo0rucN&2o(?duSm%5U95Kf)#rVJsNTQECO4F;vTXmB|6|#P!bm~#+g0lauQ#ejb13B4f+3MTymt)m=Tfq@C@5ra6ML%}D!}5`Au<>7oETlqHQx^^)oHyrmj?fx5qTad09EVGybSQXk&HzoUI?cvt#dL6wn9wTp!$hq}rjQ_pL9@9IyE8#r!IR@En^uVeysE7rQv=mnVNZWqjowq@C!A)~-4K2-cY=WP1M6-9k8$A}1%dIyEIzKbYP@6Lv)$clmGl5sTL;6I0AZX(PsBvr;22<~R&4DxC`Z6fa(a*ehdP{rqT)tS;PO&DV~Cmnat&V}=AfdwkxMhPeMdVINTDt7q2IGHzAzNXp*tn#W?h2V)E@^g&UIu?k!X}A;+1vZc9pPsB5GL?uw&(#ktkFu0D28T;^I6Q1XTtn70-4Ppnx;rJz7kKK*mGgP2!>KyVswvS(pJfXxH9HftZAytsI<9sIMb;{p<{bbdM#<PVVT*651_5M`U7@_7^S*WdHc(*5&=G5`JRYt-eM_)@-JWyT0W2$FlW8LyA+^7A<a=<r9H!izgMyj8=#6Q6#2d>aRrauRHtv;4c$tTPx+sX`@0S3~+}w1%g2rY2o&bX8i02=P}*OR|2KCXLZMSkh~U<6t|PGMY44_n~>x!#EnU-ASuzUsghq{M1AcUG})^yt^0qx5_0QNQ6biA;31n~^Ai(4>WE`O-9^=iF2AAboD69ggOraPtNqc#6A3BiVy8g5AS`NVOPi4=RLRl3=Hl6sC-PA2XpMn&?lMEp)XXkXTh=DQ=-in6YO_3hWP=hfAaXmomFEv961f&I0<v={;~N4vFh@bY4Q+0Jnsf5J3+y3ujh_0hBAA|$VBlFC9GR?bO>8}4{fxWV|AL{PA5?NZ2J_kS1FPIFi(Y5S1eKgsJEtxKO~cx00;#ab=b3EY$V9we4#;s@WjPCy?L)ewM4RaqnaFeLVk5bs)k39%DcHyiPSO3@lR<n*k}FiXj3}*_oCLs$fsUish$OQacz+^ix#WK|3y(MO6|1Xz5o~!8WkgpyP>U?jmMia`T$D9R*Pdn&EkGN{z|nCbu2tb(@)r3x2QC1v*}(-vk1-dJnZB=FYb*!7n(xnCa%n7{-FI=YwP)0gstvU<IgjtW2q1qKa%vYZWwIA^OCQMa5G@e1e;OzcQBW4T*<mfk)-rVqh|FSiq(mUzLx1G=Ofm#qbe0U3Vlp7k)4j99&sB6_m|&1n)WxA_1MIxJ=ZP77nClW;aQ6ohsq9VB@r}B?lQGFc@2Aw*6VnM|ls3`&p4D>*x!nYFc_}GJKDc}Y7+M+DBL-=GZIQ9AOhfwxQSvHzMPPrToIbydkbrhiH~f2ag)i^b<fmHM0jH>`mR^I-ZT4{bLg5~zhCLU7*Kf<<y@fY94Oys?z`T;(<a9vnbiacQKzMQ0{lA`0NSN}meV{9_^IeeQ3`{}OzKOJQv_VE9lFypYMDeUhc@by|N0Dr0)TZO1-NdMsB`=mHm1H8P&R!E1r#8M-r63dT&j$#A*+l%^mdMp|>-yM1w$64R;OygASjOY5Sd0eterQrubF~=#wlJ5E@b0f<etCn?6j2n+9jG0b(QBjhH+SesMzV|wRfubO+Iq~USO+|J?&<TA%Oa~mO5PHWab|1hEiGqjF(sbQ)?SM!dHtNuLZOTXf5l{oNzpSb6PnT)8GriDB%{1mf~<s{&Inu>o`%6QNhagR2U-NB*-5o5YX6q$z<yZhk5f0G&d=((b`fUoh>O;py8x2RGpm;Z`Wm##iFCLW-^YYs!%8DFD>=^NDZvH!{+L(T%YQT~9|uBL8RRWnb-{+2HV-XR%W~jiB?d}NcJmM^+O^SKK_#svmq}b|b!Tf=h`It_yN!m`p_9X#?&(x!I7G*ys-1bIdpIrH+;Y;?WI@5G^KbGcJxlOp#KT(Xng0~oW5B_#4#=lA-?x((&8!YDX)}>lxZ%Ze-Hl@#73&1MeOJ}(JXodYu<$ek&u(iel$%bFh@~F!S1KEkL;7_x1=vyGwxn1AH})jYwl2^e7{SMEI!E6Bdur1jsqsYkOKnx3SXlyPSEPYP=Waihlzfa3+=BWCvbY2c9We_w!b~pB_RVoHwjL`=o`S6-1PVuBig)1&(fL(J3?DjOvu9ae9a$F|Np40bX#`+8t%-_SBWoDxa!8`~iwzRaPB*T^km^j-w=8ZrupBFla~7NSRa27YK`P2Qg2yk#J13zs{-Ysc>UM14scd>*R5MF<o92B0Z3d+j`InL4D6OuUYzD7E;7I*o6Rkmbrw;ITAGC9xecVTxFbaxc<mX+~n@tH#c$(l_^c<)2VfCQIEUwt!1&BOeg-g3o$1H407dp^*TG-8{36?B?72ySCVtmq@#8Bw)yfD?Qs|FpH*l!1<o>VE6Spx+`pt#vh=N(`xGm7!Z)E1+YIyxqZd+va))JvVCGlCZxV$l&zM+XW0+pJ`pR((udaz2vb?S#OvApk$=^1g|pIP=yF1;}GdvPSksCEziPm1h%>9HS;A3^U>M570mgs^uo3R>`}FI^)BC-I+#h?*qh4%ibvF)-VWrk+;*tc*SRWQOI!gHb!DgJLD)=G3&sEK>?8OWCI#LtS7{NG#r~A2a0*wA#h{NWiFhp#iKsnBCnt#icNe3H=oDDM@?AXX0*rn5-FFd9Olh#P6D#7jTXOMHzql9hV$CJ7h-Sjl;MA4R)Jkq3aHXno@?6^OL68==bXF_H=Xj4f7Tatlb@h8nJ}e>5)8x5xrU7zn<qLvB5}m;mnr)4;e@q(?6R|P6Qiq0#`y-9lQRV5<73cPnWY%8dB07nnz8380Xf0&uOW?)wJiCHasoS6)m?w7aMuhsu8g;fSozmo{o`GDkd&<q{n_(rsHp%2R?`Wj%rC;&*Q+N{O8yd7Qo1u+JXLh-pjEWM=EMp{&5#Wa{Q;N%qyg|PZ<@H(WDB7+?k*)>Du}R2yt5Z*$>dOJpkNDqGc?1WqG&E}@cUfAF+0Et$GpCj4>_q}vfPM?O2USj-UR}z2kn#4bH%1Yi=cdMp+e%9<d_r67f?w-S>l=%X4Osy@E<AaAt?HrLfHWvc#d@csBy%ami4ayS8NzenxY=?g5O)7U1|GxALLLYk=Y=~4%^$+XF|ToyFynw1lMqa2^2i)JX|j27pTq_gySl8%UOLt3IypO3R}bbCnph)c$`dflcT5BDE$SeMVJ`@rwBTS1K4SatvQy{<Q-PsC;_ghOJm(~^9dD0n<mHJEeI!(K`g(WO%n}s2J-=y67kEGe5)fW7y+G%b|2|Wr*NO#q--XZ1xeeHB_FwKXwgE^9R7D_RJ7m}$`kDtvFPTix8Yz>+>!$hUF#$m5$g$+V{}|vLaMdAanWTdbA%*RUH8L8i6J;KSe^DF;|hwB{?hvjFR2p1M{|(}&n!57mOHyCQ^-1I8;+VdfeC-|*RAEmtbsOZ#A9sF9Zd|4R?ry9R7zgxmXtmw-Mpz_V73uGckyyyCZ{uD_S6Z=hAVg~^CMg<pfEQ|0a!~$1tc7bRaby0WC|u24T_^5Q_{rLZS2!JXETXOMp&B);~5B`x49z%WSpLn6fx0tJuzZ^vUFYI)n#hvE}TkBVvMQNN)AjKfpqLIs~}(5iuy35a>~?o0n1QA8VFI?!Yb+um+f%)849PpKt<(eY#&zJvYh3zLS@a@BPl>S_l8lE0IqV3r*(=he%FO;IxK=bC?_I>N&rqZ;LLNy9_+`C859dQPfpTFaTXN|JWv7jy7W^Y`_bqooq1f}=Hm}_+J+~Jz93}}H!HT5lbLZ&Vy*)n_{xj9WIeu7>P37qbHrFqHuOQ+rX1>^p!zqJ=dy%MZQB5o<XYL??uOcx*@-<(TF?LU+v{2+re&{JWbBb-{=ea2uYG6T2N7E@rpmzq+SM(yz1HL3XA}--AJRi?e9KpkGUvj|J_TsZ9Xwj^7~TEprlqXsZ-pIuxmMTn04Kj>+5&rhPyt(p_#c-GOYGNSmsjKItEgZ^Lgk8!(PR=*u6qbA^x7jJc=SV5&k3Lj;S+074i*IBNm-%jcNbAH>|TqbXXP!vvAB-z|NQz*0!*_|=qF2qQrBlw)5CObSq(v3ZFTqo9IO7qWlky<5a3RVo!53876PV;kbEk%G<t}rvf7kI((f^_Bo^-2pw?M-7~AD5dzSe<51KJIK(AXs@<0bj@Ync5@1W*}a`@aIL*SoIqO8sba_`3xuD=Yot_N6qg6;DdVKx(+0Zxh<mHer=2lnnYEKp7TJ~Xo$<|)ld3?X=owe@Ux?&<@s5q-*pi2sR+V60BPmlONS0hOdRuOSwwhX(%sR<|H0fl2mpR^!X|Q`y1{Q#Hg=Zl%g7y0+Tu-L<|G%Wzs?dUuw6z;-1yl-y*6hGX%dz-(?We_C27A-&o30sE}#FK^Nkt1Pux(*u-*&#c9wMHQfUrsyJ+7yru-elmQy9@|zLH8$m$e$Miu@1QH`o>lADppGvJh)(t+uVQK#ROmdWq4sC%Z8{(5<JtDh+q98gNaP2H70mq5?)6|l<14>u3j>Dyjd*_@um4xYL4FW@zZsQJvGP`{ZVSGH`mJkd2f^=JE_pEF8UbT*rS;S`yoe`*k@5BqS{=mW<C#u?c|=W4$ph<OHjd9{lI&Gp!4=Gx$;$p`lta%0Uqk14URw&NzIu@qxe?E0gAjp$e@8x02CK3?b=L4B$b+9zG+aqGkVSFWWhAbc*H*|fbQxhS;sD4(X!ltT4!V{!CX>pp-PFKvT5+0%J$OltYae1*RoALM2)!{!YZ2kx)cYyU{4E(ELX@?tg-@y6Q<z24lE@0%lY=7=ai)hNQZ6h6!k^zq9!f<-^76Q(W(UeLCr=nZ46e;LAh+v4GYK^KPUagHn@6wVNbhCi>m<dFb&dyY6%prOV-7(3+hP65-xs-BMS1s0OcTyryeyOSAvDoa3Dh=dhY*#k=IA2P4Gh?Xg9IxYQpeXD&5qVB4sH<&PmL_{a_Li*jwcSXpLuUV1=Q8=#oW~Au%^6eTMS`kDtJhC$HCj)0jLA*c4M!0KMq0L>72*nHA%=hT9>TV!W%yk^dhPoCvptVHu-Hxy=W*@6I}d_z$+=C8b6LUb4r&-77#fy0*TFk1dik40uSUtU;K<RO-7n6r(u#f4`#>oQ+~(sC~by0K?ra0(c7XOb6?2?F*Q0-uvh&3{7P2>NYGCL9NR|<5z3y}-)o<$x?L#hg5aN^SJyae)q^{NX0CWAsRyzQT@NfBv)X!(jV+>sN2nOp)<Awzt2P5e-?TnVS9KX49japK2Hd98-Lw`Jv`Vg_)w>8!-d7~o3esJ`Tfqdxt6^dIMk-;r41O6Q@!fx)feBMEE;6c$AH6uc0xq+WoE5stl+v}F!|<D!I9*RqRoY{HK=)gt^c3(0a%cfcgOsDlO5d1dEcy<`Gr*)76?1~<y1vJu_Ic?TT14TMxCMJZv}Y>%%Sg=wGQj3lI7Vqt5c3P#ckH?vVM$b_F^juR9vZ+NSWv?dC#M}aq$YP<!n_kALNJ4Pgk8YF$Ad%p5UwOL>u|M>W~2$(2`*b^YSh;<Ub+NolneVbC0g~kpS~oMMJD$x#K9OZ05Om;IKAYW9%>(>K3!5SZ&SH=4-D|#5X9YyHLUjCYO+^U8^vrF+RKmye6d)$qs)Nra|iLO#(%=$QNfYKywuXl<MQSpL1~LSmNGrLG{8<bRr{v@Cg(h^VeQtumMa))Q!$Mbkl%1tRt=~N+GRnV@mlL`(3^>J$j*AeW2HnTbfnAm6n>EJCX5$_Dh|We&R60+nL#CeBf4Omu$!*xZ^VC&1?knp7?v~)H0kOMmGCeq2@qssHb-p<#j`#z@1Y3yz#bF1Aw)=@4>$s1l2cr38WKJ)7bjpq7SaT6{k@X&Q(udMX2FUib>Ps_YC=2<9~B<@qrvD|QB}EGpab5=ik@Gof!bX}Mx$^Nr5Q-)#GWjrwJua^c(w&ZlF(bx>TbY%SHHC-bE;Jp3L5ndxjR{DjStbJKAW%Awa^m>E7iTax-~HcI|M6*4_)2=dPnaY<R4`JBnu9ugVq<!^g+PIlSp#CTJ3jzvL=++hq9T}+bi)n)?Lgd@X9IV<TsY%(c{-6YQ)r3E_epS4^H<s7&0N(!4V*RKIv>dk25M%st^Mqn(VA1iJaZPTkB-Rm@HMw9yamjofj2BJcT)pJ@F8LSfW)<thE8HDjrfHoft9ROR6D!Q!=m`2vV4I$C(AH0<7FZ6Zw2GfCs|#s|;G4XD{!njz2=VfqjjTcdG3dU_6WgNkFG=gm5WUig%Y&$W;|6_S6*tNoL32@rtxRJn$VAg*x>R>;r`!7msmGK2&8#3iY0G7H3s1=U(v}j+d+)i<NiNMFLW2E1%#PW_XciD^F3%R7E^P)SZlh;E@A3Tay`6A%E~tA{e%TRWw@Fdj=~}K%<H8pI<g$p<WOGO?cS-R!@!|R`)R9cns!;(2*!oVRodnO3JYGZc;RWd;e7TbF6H6iR^s>j2HsEBWb5=^$*xPD|^F>qLrhr3J|U8&7?>u_43Sus$BXLNeLPfEvr~ywiYxjt0EvJElNFajPMq+;w~c^NE#7VBaT?b(-JMCFKHtP<Kh|e;ZVRCll~2gjelOgaUwyJS(^qPL02<K@@CKwB)p#V8yxXf8sVYmI~15>SQ>)HT%~~SAd<8OrI#wSf<%rGEgvOuP6Ap%eZSVBQERnK8J}Nyo=%eB_L77kl^HbtRvM%`Lq~@u<i@(n$@03+*0BP=q!rnG1YE~r5Um{+Xqpr=b!|O+r9XL46B#VXClB87Gb5=t;&AchAH|zu)Q=waR{?hKIa}+-F{=T&t~>_Ya{3Mw?TQ^5tw^1F&r{uR`_bp{x~$gpT;)!K)uue@MgLoLGpxsZ9fB`p-L4^8w4|?fT4s)B2b>+8GwYEZCsKYi3D~5-XdfC=5u;xW8+Vw4$RTz4s8dKIOX#3TSnLgPI*+3fcqnPP6gy>e_?9qFq{(K2!hzot&4VbZjeBE$azyr7-mT+EZGwn#0a|ggHbWN#OO8G4wZVW8V_un1PL=ean4eEd5OQzdOxEs?>DpB#4HGGx{#e1A1mMgZWLsyx)#S7dP39?1s_r9!S)Z5eXcY1}#wUC1V!W)_M;J4ZBX??bI(0+Io$_CDr*=*5lmv_M))5Hj54>LJwA>^j*k>aK9UQRxy^R5J797bHjGyB~+YAEfkLH{AT|Qt<*uus3F#SS|1;W>pz%y7Doy8-L5me-OU}uHMCw1rggCYjjPSncuRnCKpTvt*?i}^rF0z|U9;nz#1_V71j;AeHfqZeFaRds-4_c4ge(D}C}8;{}P7<EU*(1NFvQ22r!wVmnBFrWjk;G%Fyi)f&We1b0Cr~8n}(CxHb#DK1G5;2U&%Hi}W$uBLc@VK+79oksnK4aOC<@b2bpi!1gO~T@iN7m!w`4S`|Fk{T-SToUEa9tkKLON|32(uxKmJZ}9*>tb2ITfQy^AG%ZP!<T88@__MDwpsMj%dLri3_VJ%s%yBj9+KXniS_Uc?y#gA1TJ*L6JCBK>173k3cW3<h<OB186Iqv}$&9EbSXcPZTI6T~geThl3~qKYv}JA=1S(dIEBbxn26^Op>mgwM9SDApm@PF?RL-zPlkB69!7zsUDhHCT{6Nc|n60Z;IP-EXi~fy`%0&m?jy4;G9Y?ycsec=#DW8w=uo)GZY3PZQwsH0X2uBEi^zIQ{zb&cBCT1Au^<i?ZL>pHpZBQr&N$|<HO!iByL2}cNnJyD}QgPQYFA|<JsI3#U9dm!UBKC6R?%vS03JEo5R!$&TNKkp25ck&Rvo(SJ!=r2WRbxh<Sf(yyy*4iD1%!DP$wANWfXC+;OHyW*E@72p2FI!y&G4dPCezu9s$^+M{m&<iMq`J>mQYG;%bT;}E>;Uzxs$HiA#$L7Rn+Q(k3{sWAe0?nr;s>3;si>V>#cRQ0M$70sG4B_1-MVjg@$D<c=g;MW0P?1pgBR6x7#vymPWb13|*(vyYhkbGvyUfh6!QzdI0AZDP^N`8#q^7QTWQA|7sQC|?!`x)`J@9Sh!rF3iAuBun;sqY5$UCwN5FK*)OQ#5I>9Mi>c{|;fKBU6L5G2JYakm6j@lM@8tBGmW>FO?8&#y_Ew#ry>^=N7hoC)C8F8u#=s=1!LPdb+g^pG^X7+wD$bEPLjOr5oFedd1|G*O~!xyF&~t9>qS%nwZG&O0GLA1FOF~qeI>8p;*;B6h7tsh6<ktFz1wrxn9It)4h54!VXaowOSJA3RId25h1h=lv!X=KCqRJ_M{pGptRfbVC?Tz>|UGI5q~s>ZF9u>hJgG0V!xz=su7T5nNS+&B&7<Gi@oqN82NDuy7r$yPi1;Dsf^}l`ha-i<L~}~mOAaBPE|_ZhR7=fMnSz#aNbYwx3|0IQr*UZCQMt_slL9yd^PVPHbp`MxDtNyh#^V+VGdavqGI?zMoif1$#Nt5^i^)(KnwI2H%bzZy`Vy2cb6DW&Dm*_d|X`t52S*-##6n~gNsA!kxDJ<1Hy*3wC#YP7f9!r+S)HuU=RbW_-1$W<~`z8dH^WM$LPua5&@wfB4c-5f_Yi!h{p+t5bBNL%OTP7k&Z#HDw{up^9zAgU&B_%Y>ZF|h^jWSc>^0tOt}<4Fg>AfK$asGQ@TU0z$0pfin4W@jp{HJfQok3(CGVN*3~WCp!sfS6kb1t=;hsfV`F(A1rW`=T*TJ`*#AbS9EvuH&&4e(M>!A!NQ<M%c023@)@l*{!*XVtah)3N^9RG?;W5FTJC5Zyl38lrb#$?UopW1`D(g1-Mt9&Gqwec~q0o9527xKjodfuwA!uR-y+M6Jw?W?nZB+@rFcl%Yldy<=v8BKm^NT5QBiS*0IjY|M0hR0KM&8d#^3nVQvsWamld{-BZNb!JN%uXwrA!Ynysq27SK%W1up6SryDtL3R6Vfa<<g^u;-M!IL15$Y5LCoh0@i6@s!U(39+pYyMN-p81Uij|{^aPrRwYpKl2M@c=nP+XzgJiCauFCh(hSgzXeo)`3P-=&qCb9ZsI+xK;z3CbK^zoGSlm6z8ma(t4+X)iUqX|2K|u>5jzn_h)*=jGK)U6DK+Vk^&p%WW_WQ!B@yzdc8-|#i(*t*(+pfcs^Qd7OW;}N<umY1RrK~M;l~wIueDmoTxp>wYT6HDKl-Z&<nW2E{5(Z&Ij7wwdL2Z4KpDNnXdGFQt%@U9DQp=d@pBlt@NUHeN3>0^K2O{tCT{9ii;EMc{&``EpPg&|!$LKP2EvAguR6~2cg+hpa@v1+@m5$l|2NSTaxm~14q>hwyI5e%b3XYVuU+O+sAkMGo+_p)~CE(m;eP|}iKVA}%fJu7ZeZE%|kh;(wwzGe`%p^$!<?C0>H1;W0077IF1!&;O7Lbd`V=OO@yWXJd#gRMm0ZFQK=wq8kDtiGH)bS6S!EM#KOs3t3QeUPq4YVGrn+ayfI*jKu9-I0$PoBvGD9BeNu-+}oZS_;EFAH}bu(Z)SNwY;Hy|?TS<{=D}wn|z@DEgccO+K2{B+3t$(#h-Pc+-v|#bGCHC0>XQky+XKdTyr=Nqw`uJpt{=pv1y7=VKE8ClY-cjq(|G!5A$541@MtiTue8i&Vw5V=vDw!S{t&Bcf<PD~$Jp^(jb|ED|s_jePA#vyCt_{u}}PA@sfbsnt+zFKVnC>@rtLVHD%&5X`|9-C#ru$<_S-^F8SX1r#S^e?vEJs4!X<9%%bj-IO{UXqby^DWkk6f3q#XH}T?9#5p|F2Z8FMxGvd#qVVE|F0>BBI*VO!*&5X$OXH~lqDntR*qeXGe(^PRly6z9>1?nh&Uv1`L*x0Pw~0|eEvk!8tn|<l6-bObgi4n7ZUeE8<{;eHOaftq$PW5p!m;APBQY0%U>+Tz22Saym1P_GK}c$HMqo^35@Pj$S8X^7A)&8YnAR~VqIUs4;Hlq;Dc-?En@r}P($9wJ5pS$I+Ek^h=RwSt6<QW5bPpwbra$L^)JOzG6TMmRkLXQwCo=WGm97wZo-lM|_tRO+RQI3!G9Cc_uLxwf2~UIJ>r{i1<DBhS_8oi>0@0A@u8>pc90ncg0Hi*ia2ea)d`NFfEt`A%qb)~Ui|eY*c&Vq(ZbY;n5xtO>;ysZ6@FD^`X^AK{@ree@hA1)USr@jyGftNc2%Jf%%-pbvQ7>i}4#`@|`Ofy}tHQz?9E__@GnNi@^E8rfttdQnm9-h(!Z$jA>LW}5Dp<%ca}(n<>SnOFdzhu{n@f8(UYjRarwQ1VZP9?GktrlvMvkh-1y(8QyO_}GOjK<t?-|{4k3)6C{x}A}y6px=VEL0T6D?J_VrL-D!l^?xe*dO!`fnm9)YUKbRv>@%5b8oeUh2e67O%+c*zg5i=s8+>U%9OU(4tZRpH+Eyeb8YrrfC_d>y?Sw7NdB5dmfpf%BU}4@B7!<(q}rujPy7wfKVd&J9`gYjKs#G#<E7*SZv19djQsfJ-}f@CLTBiujxJZMqkQRCPS?+F-P1<J^iMM4z8M<%l1h$)Sfx1WnjVCAqKj7cEGdt9q=vk1)LQNUIJ*`%UN#vXMTL*u-?mGsC!toGAGTK@iaUXh`JE#DPdq16+(HEYVS&SdASso2M*xBsz8x4BI|=sUM^=Y-Gikm;IB@QZgAaLoOl4R&1}Ldf#^luSJIN8Qkt;zOVQpTA;E?&cZF5s?t=gcQJT;>Kl-jYoF+C=+$rQA<|*=(hIKX6;E_*-tMP^6eE@?4mv<_zzTngY{6;B`>NZ;>*yUOTIj#8jNl?)6hdH<9GC2=y&w@x?ap#h`IZn#&2)vOwaWY{v`b#bvDnL+pJvi?sTxVF;EcN@Fr{xa-N#K*os5#xW=``3Ih9R5yxD2R8PJ{boN{16nh_BVhDEu2xp$fI)BZxvtl}GsKU%fj3R2%*ily97F=0pvPaJ?u*X4D?D@txl&7T^pgah~=^L3wFixz6y2kxg|m7~A}(QEIK)J2K&|`vmE-ys<);V2o{{LN=`3P*6jES=DKicp<4FfwNw*1S=6A++<y80+t260yGQrxsUhXnLDfXhVk1>6A&OVl|f+5y{$zRvdvQO;)>26n?vEXZ&*;wJJU-c-0jJ;4uRnLBM9T6Y@T!WR*9tnG=VrU!HJ{u*IJ@@v7EROs*?oXx3xw?uGs}%Yz3gL6#Ux=!8qQlkQF`z>bmH2FpfSp!Z<O!^BY=(B#UBvFwPDjL5!<jXA<Lv-u8?WRRRvw2_h2-4Ps@Q&NJ#hi>NMZBJ4)8)*pi~+8t}HVffU(s%Qzm-@qfFbV)pCAz;I;!gGsN+2AESC%tZXF1qz6!!I!{X$a3W`m^FB0{YTfa*XG4u0#1xqAYL`JpQOL%ByY;r9Q_3NqvrTUwc3!1*sy~y5()8K6j)IX@m2p&#Aqq&!K%tckX=9?aq}EKQ9o<QHkNBNi1=sTlXn<5fx>O%>2$3Iz&tf^K2vQwbAzljy0)?TPbdS)6c2^4y$P4;<>_K!gJF%(ojphJDqpd#->cq*}Ii|EUo|XZ34xWP<PxJah?;_xQZd2=SZ}zRUD)H6-VeO+v}iaZ_Q@rZZ?d7qnzJe!*C8A%j#9M)GHTF0)*MHG*!tQayY1XNHo+9qGWAeC*%{UqPW6|4--9TUsHUgY>3)6alt!zh9;D<II1n7qY15M3do*b$7e(*wzZ?u6c@e$q4XBhEcR?&2zF6DRP{&H8&WNW)nMbmv@@7@+GDKXW=;Gu6BBA$7k5bfF>}}SkO+x&0+S8sv;RHQyRQ@Bsa7JFHDnq@ZBaL@$oHPKiz--bywCAthmR<|K<UG*bI2#U|0zA&Gt<e$#_CDsZ>eX2;x>xw13F&J?ww>F&}TtgLF3{*HLxbhmZz8CVo*;RnP<y-)yPTpJZ?`x4Jk#82zhoI>dD=Rj*3^VA7N?gEeFuaw@g^Wz85E{(xP{&RuJ{MDf;<f*ZsjG)x42Qi1ce{;)ake2YA>H6{H&Yr@Wwi1@&1CR9EQ{-Yy@*ti-fI-Ex2mv{%l+_sP91ypt(iAex`k9ha}XTc|z8AI)n3zP?fI??XSjUHK9I=(7DEbm3^&fNJ;yKN%L&$zE{Ap63I^ic6|Tg2@zN^@wVEyJXpu2)1)ojaDFb!df{aZ^Q&($x09<NDO!g`-403%t|q%6f1dR9Y|nyA{BJCDQW6L#6RG<kStD6Mv+R`^ce%|0j-jJ<`Dv4Kvzp;wqe<<0}CDpXA-NoEW_6uvWy|o6g%$S2m)CtxT=Y!v~dSz+OK<@-iR89=xdtp18k8J_zRtu(vs8AN@4iqPVEa4+(YanzAp7&p@uu+zhs-04v5fZ|DNAr+x1RMv}^$A7RZct`e4Qr`s{;zZH2}<FpJAKN$(<L%+Z>TEu4MN77MY{CQns`?HX7wK*4wcUq}0h+Bh+dadqMFA7b&gT8m?47zM8b=r)p7jN+P9)wbUWGBPB6Dnp{m|60#WH@h;_I@qj2eJvdjqheF_Kq2}XR1srqt%)iyflNxqFRY{NL{W70LfF68i*f9`<J<Cb1?Uu_?%N8PhTcD^;MQedLL_9d?gLF-LX7=6y`nBuebt@eK{XJ`9BdM3gZQrEVFn95psC-1c!VFde`{u<EVBB{zK5f4RjncV#0X$+N!m>jr8zW(pK~}Ecwf*J>elG*6(oON%OxcnJ}%_==1iP&lO^?Vr9xx&t6>hv_knCDV{}(jP8P~kKC!c;>MOE8icuu#0lMHEc_$rmuUe!RNK*@7?f_3GK+oYje3g^YtOeI`kS_fxz^K2PVLjlD+QIUXMHd75N8uGPW&dby2YiH<>X$S?oE1tD)Ryc1O_uklYp;cB3(v~)1UI&jL6j_*Ld#_+0*~(zAK&<XP{I+b0lEU606ub2#i#Hspk8cAkU`s`mk6Ce(sSv|tuN@RuXv=ad;aKTMC(=`o-@&=BRA?(-@(~@q0DX(#Yw<)GoJ!uLGNOmw=IHZf;`)0_c4b#_-((&*$*a&5sX9zw>Bm422vy#{cl%0z+GzhVwxC?J*jWNE0jP<m_0s|lr>AbaD`=&b}KtnFK^=a^tAW0uoylz)@=ApW?9Y_00VG#0SHDzh?C<CjFL0R)BuH_iy{t1hMtn;k1#pd^w3F@yuZK?ihsG-ib*E4)Td`sg%L;9#~EM%v$@DuAQZC%_swu)cJv*cF7DCpW~cItA9ZA8prbC@oA!&7=6T6-u#?U#2S;e{;xXjP^OB@m&lI*5sGiv*L*70Mfp(cP<=QSOG0z~g-*p!Z@8pgPx?qJl4k|;AN1mI(GrcQi&}}B->@b{G&?+1*kmt+nR6EvVYY1tZG#_uVk1X~5;{D>C=bzoLW}hhX(fI~(wRdYvhNlEh4!_Xo0kd}2DuQ_eQMoj-w=;AN@+5+Nh0h?;$Qa5A?oeN!4TPJ(dc1~6(}+@$Dp*Zh!eX`DnK;q(w5MWIu&C@iC);;!|8;gZUc5{YH|NbJsL)57j4todZewC`$&cWU)^I4>_E)owqRWggAMvS&Y-R(Ep^<1Qq@z;2{jdNwa@2Q`q)ac#Xo<`H-mtGX%uNdm`L*l5?bIH2KMO8U(}7}+fN>@lgiDe-R{6*^$q1&i+7+!p^=!~>@;D^JPGmVHlpo$kb1rEN!MB86VI$H^V$^&M>>65XbX$OUu`u$jZ#H-Yn=og4_Gl3%f=<u0pjgxHrq{rhL8$6(T;)OBTzM11T3J03S~K2^(rDt|y%uv)szdxzJW(YIkIca<2ckw0gdw>p2-jj~c^A2n67&uq7g1$gLH6XDo)tecS%zvPCJXV>iolx~1v!#WHpYiVvERZsigje@eybfwo=37zoVhcXek4*%izBy7*Z@ieG(6tDy24$NSBBn-66-UeA$(5%yy=0DiY8pZ{16NPdeQ?0EvQ}SLSBIFhxyOq_@=z49i!E3APegdSC&)wm~c<5IN07}I%iLurqFT)qBpTnDgckg1g8q@#xR~yNgnn7T2y_F9?4|KKSNU`!-jKHRAof3>r#OguDu{h55D8v4UvC6?{ZFc(+6@-xC9m7{R19<`fxt)fu6U68_!_UX_z$hj|P*ZHV7Hy*~CC`qBY(4-Qg$pKr(lFVUkgoTGkNjFqFk6n4m;5A-6-C@vgCGqMN-i628T22C<s)DA78sAcoh$|9n}wID%N(Wn*f$fuUsFyeu$yMz=KcfmygvPS1Y1?y~AFZFw6bZ4n}F@$yT-vJ<qRG+hr9jR8`^<&GhU!XJ8cPk?F_QiLYCYT7K8@2vj~UXnzY%gENnVE`Q6(d#_;Tb2`TvB(griID=2>`2zk&N-#p+7ZbAh71(5Zmh)y91M*#gJd=mVY{_MJVyqYyFlSZ*ojU(FKc#G;$FbHKjxJ0O=vEIpf#EOG%P`m-<<PzMZ2lFnL^6%>qj6G;b1WJ?M1=LLV^71o+W=}Hf{av?92@OG@PoqAB!b@tke&+$Qq`r;i)n_r3}wln}c#S3lX3ek)@WoM~01YXFmQ!8*TN5Xi`hlon6-y$#ko;ieFO#B<4lCac3-L?{DK{&=Sm13%!vyFXXXId@L3|1`>rWg{I^gcC3$998~z=Xp&!Ks~jd~BpX>!XK$^tTBGg>!crsyx&VJFO-?h^bA9%s5%YTF&+~-?l{OtVB7;*HqID0`MaqVk?tXtr!7=>ixlSEfq6>gMrcR<oI8~s=!hQR2m7(3Bw1pHJJY57=fFE$;J{+q!v)#cl?ZM?L4*@hp&f?}ovm9y5zeF^2-Dml_)ZK(n#QN?IMCh<=zztR7FmRnEe=$A88zK6xHN#37TLw9d(jb3${`8!FZA^Sg;b_F*c>|d(5NOF_3kORer!M??BgT<F4Kmv(G2UemWu_WJPm)@jDb(8Rb|@WA{9okZ9_uWauU-+N5JxW7<$UI5t_{&>J?%e)BYk}gH2b>#l1ZI$`r)KFEYV{SQb5e#mSZC>r6Hdo3%+4zrj?)+a}o)`=^(FR(C|b&!kl=D>jm<<gjCL9jbN%4-@^V11-8~&Pq9iH*FR8QWOAVo?aQLT%<x9zOmG~ET#9=>83qP49w=M1RflLPhVBz$R*4L|iGdM7Z9&C#6oTe)WJT%S<yL$+#O%_GAtxa$jxV~f9rrxN>^JHF0GTWu?t4XkQrzMW(Mfxt5Mf>QExAEDRkm6c5?bIj=DEwXi0BJpzLA2l@Q7j-k{d4_CHqi~pV6}yyJ67LbvO_fGt`@bsCGHfxff1sI?q1lh0q`#Ya+i{&gpB-qJF;pT*`HE!3s$${Ah-?68yNjLZ)GEEb>fiDnfvP9;~afn_C9%p`bX(CapJWV<p5~L)T5}b}KQNh@O645t#vO)X2W5g}jPh1yRC?2-i+p(P!;VU)yTsu>sjcw*knADFz+hlQ_VR7ELjkYLbHPC5dW4Sp+iLm<3demKDRoz%K}u_fvwgS=u}mVM_g8sbzlX{pd$^y`6$|h&Z#=iV?Dq)bsnGo?t34y{;X>|B7Sg+K136WbWH(3$mK{kG>aB@_j)@#WZ9)*l}LoaRuch$QT|Hr89KjSu*a4%ox+xCSNF85m{tLMgO=xeuLq;V%mrZU<THhnE@A`AV}Gv@P&tr2nGPvAwx4P3Ao8mHJ_%sc2|3+i>$DU%7aoN5@iVS%?~~`G2tvK&%PFfWGH?1Voxp{?OA&juhb{`VgBI3p?MgcLGT$>`p{7)wm*j7UOtrzZwNWtxi3gNbJ|6td`$7{=kv-3Vm>QBR92ivq~7khsL%DzGg>AEaI3+0M%d%Ht{IH=d>FZYx1J}89U2QnfB{wG6d`*HM_UzfZxE&}z=b>ZAt5O?LNw%2u>jg9-32%0Na5Unkzw)@??!)wmL3{Tu<%pjaNP%WF6l&{i&e|LJ5hP+Helu7$gvbb6Jx!U_T2Iiwn%c{Dbpv1saPa(GyXiH)t;&{fhIqP{!u^&etyxmcDB_o`50EMfxJXCKImLx0$q}R^p>n*^6E|Q;jO4W`7(s7s7qOTNZ0d=_KF_*2Oo_)5eEmaOuup`(g5)TB>#;})yo#x_>i^eVR=Fb$-`>Mi$@JgJh9)nUCC_zP!822%jUtm%5;ksxHSNTF$}@(NXirq^rrGt0IWMR?YmVV%ad|yavVo)^R_zC0y3@*sna6avc)(-FqylM3#nzDRM-}o>Y^ShhI#Gb8b7osg~K+{En@Kvej(7RbiILuKDl5>Ap|YBm7@CaF{a+$g?LPW1V%I*hrge(Mh~FN-i?~pn^MCj_-Ii$w^NRcDTF<dXymJ~r$=0v4j^b2N<~98aH$5S<lAJW-#dyV)*wZ6SAeI6NVE0wZIJZHHSWLCZnN?jJ`hGcuy2Ws&!oL)7jCyTZ>bK#OP>qOxL2v2IGa0hwTaQlV{SpPOS<AMEsyh0k~5pqm(<3PWgJ^&jnMEo24zS#UX4j{Yu>+$veeZf(CL>zKrrZtka*G@tOiyJFeh+1Q4iR7%-Md}O_!jSOES&{fkdc@mq22^8Q$gUH#iu&+B*ejxYbGDvMq*YOrq7p+N>;s(1C+Kb8ol&8Y}h*Xacj#@`Wrh!G8SnwZI0vdr!INqGY>&txW$F6!e-5_EPE*?|QXdVBNWdhIE_Xhl7F&WRqALov=V`?ZtU{CQfzg0KJ#VKN6G<W;4;s*nXP^MCcCkIQl1+3F(s24SMZXsE@H-Vod4_$QhauX`eZi#Vm6LCn^%Twki9KF5X@-VBf9+hgCcu?BH$yXO)qLJ2oceUneF3xaOGs1;3a&mz-Oj`Mfi&m6m;GW^Uo-1+!4Sp|sNe)&9Xvv5I8q$Pn`6(1Dn2C@(6a&kq!%NnZfS2+tBw&q#VtGja+gt%l#ghzM@>#IOYDoG}T?t*;@Tt`?Q|Ca%SWs1}*uqNO>IREHqlq*dI<WL}^}&U`L)7We(1lAQg~WdCHvsnH=~I5$yK)0LW4N|`2^N0Xke;Em1#$!$O+4Z}^!vx@fDZtc}wix1D7;ykC1kL158XeFiHo?w-m2b_GiNNOUn`a|<uHPF?AyzHW}B)a&8vd+6F9LHmplXtcXdI0r>>&&1^V1+U`&Qt;u>V>}RcGiVWU4pB7nx!j|DJ}-a0S7p=7Re1S5B730xJ%y^j*vD%suA<l=$`lK>M3rkbf{(9E4>d|Xc9jUfiQONk{l2U>4g7c0wXr*bgd!CZcddXwT5O|HX_~De355B@QFj!janmM8BX}jT?y3Dou<JopbjOt8M{mMFMk>OdQ*Q3DtRhCot(pR71?7sV{!w6idOw?fesJ$42#`Sf2Iqd!Su62LUwHq%%Z($T`$Hx`bWz73JgH(LjISQcg(h;D4ycMdqMXJz_`p+b%0L71^7*c*VS(BG$&__YW!9vNaW%e-7_u(R4jyZPE70w^+FJT(aM{LkSG(RkrN4S%I%9sy$1(1GH{r&{VFuWx~jtx7Q1--!LN@j#?7o9xq<LSr3&b^^t7p=6|+aQ94;s?hD4sujWW)KA0@RIOz$@lHLTtc)=e#NHa-P#*bQ<_j?mZz4X0s@TIOxw19{fO!>Dz#&&!OUA?H+9yH{iaXeLxuNVKGcO^K7n^D!8tD()0cf>X|X;%^~?X}k6{K=47}5lRDCi-o-(OtLXlw&o#hiJm2+YLhq!fiY*{AC(CuzKX~n8>WTG6aA;6_&eTkGGowlk0Gv;!a%n6P1-h$+`aZ#v3){d@p!VuLd+;RWOAwYg_@JY!e~}ou+FSTa$)L*-0Gwe5&DZqGNt)MEwhSZ#U5}3XFbf_<^q3U89dpMT-i`R?g^Q(>KRv9>k=xKXP}=fFqX7S;ucfDYaBx{v#(=<OGUaMYw#uClK7>*T0-Kk>2zCPhC;Meo0t87esZp*&x@joaL#N|??oc?6i!xE^sl)atWr}^_p=IdSK0pgL&O&GPU#XtAGq!U9EnO2&@<;J2a&J7V=e56v!I*7RD~tJyJ=9ShcAA<sBri0iwVwTRbYxaV${sO@4WZbVs+;v1tBlr!`JURqCo`JQ!@tS0Zp-x2A}|g@t$V~gac0GQj3vfeL;&H1NGCvh1VSzD5@Cw#b0y`#e39dRJOVc&Z&VOQ{#>a!^Ia*h#fY<n1vUCMoi4SmnXm#F)Q>-Z7AYG^yGST2RGki?gpn!<ur@Lv)q^(mI;9#QZjN(W5Q!7fypnXL7ZmXx1;I~d%FfNeAa=GLn<32s}Lod89~mhtdKgei2L?G^_T!0di+oL(mnTc#D2ES2@cu?UP0UMfyJ_ufhQufzU$hw;)F>!z7gaBrcb3A&`a{2Wq$J<SZhJ>gsy$^2KlpzrsM^LMpz>(mxv|LSmDSp@q@ky;;2=I_F7}({UVY6?uc6xRYQl0a#N6N%u|+`#D%MxfKQqrfKh(K_#iUG&2@VHOA(DN0Ydg{fH5_$60b|~2Zf%Oyjp7FBpqF)T}5QcX6xGj1ipwpjNUQs_rl1~m@bSFUBUnh0C06MCtdX1x*GfwwKek6qez;hGe7$#zAu%Fd^2AUfxrY$2PaLDO=ti|;nQo56(ZRj{-Mx?o=F?41kutl`u|hGwEu_>f_dT#CyWfXRDk;0M^&kO`1m7uf<eC^dgDyqeNQCBIQ3Q9fx#447&nnp_Z?Qw;}USubr{?}KfVa0d)tGz6)%aD`<WbkeGKu6iVThaF8(n1rqdsx)ha+X*$MrB!V>Kgu2zms<&G@*ih_u?%9s21-3aA{;7{mM6GM~*l4577kJ2;ZGPMQ(Kn|BFf^In427~zK9yGJh;l}z^b;@E*yMx+5Ea&oX#4K5O0RR91",497333),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19811},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43813},{"Chase",48422},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local moved=0 for _,b in ipairs(rig.skin.bones)do if b.bone.Transform.Position.Magnitude>.2 then moved+=1 end end do local g=rig.skin.meta.grid local F=rig.skin.field local off=0 for k=1,#rig.skin.bones,37 do local b=rig.skin.bones[k]local rest=Vector3.new(g.x[b.ix],g.y[b.iy],g.z[b.iz])local at=rig.body:GetPivot():PointToObjectSpace(b.bone.TransformedWorldCFrame.Position)if at.Y>-40 then off=math.max(off,(at-rest-F[b.ix][b.iy][b.iz].d).Magnitude)end end assert(off<.03,"a joint stands beside its place by "..off)end assert(speed<60 or moved>20,"the sheet did not bend")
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
